-- Healer mana: what a point of mana per 5 seconds, spirit, intellect and healing is worth in a fight of
-- your length, with your own spells, and (as an option) those numbers in your stat weights.
--
--   X.HealPlan()             { spell, cost, heal, every, seconds, casts, wanted, lasts, short, mp5, spi, int, crit } or nil
--                            the last four: healing that gives as much as one point of each
--   X.HealerWeights(w, s)    puts them in a healer's weights while the option is on
--
-- The sums: your mana, plus what comes back while casting, over the length of the fight, pays for so many
-- heals. When that's fewer than you want to cast, more mana is more heals; when it isn't, mana is worth
-- nothing and healing is what counts. Overhealing, potions and Innervate aren't in it.

local _, CF = ...
local X = CF.Best
local Plain = CF.Plain
local min, max = math.min, math.max
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

-- First ranks: the big heal and the quick one. By name the client gives the highest rank you know.
local HEALS = { PRIEST = { 2060, 2061, 2054, 2050 }, PALADIN = { 635, 19750 }, SHAMAN = { 331, 8004 }, DRUID = { 5185, 8936 } }
local QUICK = { PRIEST = 2061, PALADIN = 19750, SHAMAN = 8004, DRUID = 8936 }
local healer, plan

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end

local function Class() return (select(2, UnitClass("player"))) end

-- { name, id, cost, heal, coef }; nil when it can't be read (heals are told by the two numbers in their text)
local function Spell(id)
    local name = Plain(C_Spell.GetSpellName(id))
    local info = name and C_Spell.GetSpellInfo(name)
    local best = info and Plain(info.spellID)
    local cost = best and CF.Class and CF.Class.ManaCost and CF.Class.ManaCost(best)
    local text = best and C_Spell.GetSpellDescription and Plain(C_Spell.GetSpellDescription(best))
    if type(cost) ~= "number" or type(text) ~= "string" then return nil end
    text = text:gsub("(%d)[.,](%d%d%d)", "%1%2")
    local a, b = text:match("(%d+)%D+(%d+)")
    a, b = tonumber(a), tonumber(b)
    if not a or b < a or b > a * 2 then return nil end
    local cast = (Num(info.castTime) or 2500) / 1000
    -- Longer casts take more of your bonus healing: all of it at 3.5 seconds
    local coef = min(1, max(1.5, cast) / 3.5)
    if QUICK[Class()] == id and Class() == "DRUID" then coef = coef * 0.5 end      -- the rest is in the part over time
    return { name = name, id = best, cost = cost, heal = (a + b) / 2, coef = coef }
end

function X.HealPlan()
    if plan ~= nil then return plan or nil end
    if InCombatLockdown() then return nil end
    plan = false
    local ids = HEALS[Class()]
    if not ids or not healer.db then return nil end
    local spell = healer:Opt("spell") == "quick" and Spell(QUICK[Class()])
    for _, id in ipairs(ids) do spell = spell or Spell(id) end
    local mana = Num(UnitPowerMax("player", MANA))
    if not spell or not mana or mana <= 0 then return nil end
    local _, casting = GetManaRegen()
    casting = Num(casting) or 0
    local _, fromSpirit
    if GetManaRegenFromSpirit then _, fromSpirit = GetManaRegenFromSpirit() end
    local spirit = Num((select(2, UnitStat("player", 5))))
    local bonus = Num(GetSpellBonusHealing()) or 0

    local seconds, every = healer:Opt("minutes") * 60, healer:Opt("every")
    local have, wanted = mana + casting * seconds, seconds / every
    local casts = max(1, min(wanted, have / spell.cost))
    local heal = spell.heal + spell.coef * bonus
    local short = have / spell.cost < wanted
    local each = casts * spell.coef                      -- what one more healing gives over the fight
    local perMana = short and heal / spell.cost / each or 0
    local p = { spell = spell.name, cost = spell.cost, heal = heal, every = every, seconds = seconds, casts = casts, wanted = wanted, short = short }
    local drain = spell.cost / every - casting
    p.lasts = drain > 0 and min(seconds, mana / drain) or seconds
    p.mp5 = seconds / 5 * perMana
    local perCrit = 0.005 * heal / spell.coef             -- 1%, half as much again
    local fn = GetSpellCritChanceFromStat
    local crit = Num(fn and fn(4, 100))
    p.crit = perCrit
    p.int = 15 * perMana + (crit and crit > 0 and crit or 1 / 60) * perCrit      -- the client gives a share for 100 points: the same number as percent for one
    p.spi = spirit and spirit > 0 and Num(fromSpirit) and fromSpirit / spirit * 5 * p.mp5 or 0
    plan = p
    return p
end

function X.HealerWeights(w, s)
    if not (healer.active and healer:Opt("apply")) or s.class ~= Class() then return end
    local p = X.HealPlan()
    if not p then return end
    w.MP5, w.SPI, w.INT, w.CRIT = p.mp5, p.spi, p.int, p.crit
end

local function Clock(s) return ("%d:%02d"):format(math.floor(s / 60), math.floor(s % 60)) end
function X.HealWords()
    if not HEALS[Class()] then return "Your class has no heals to work with." end
    local p = X.HealPlan()
    if not p then return "Your heals can't be read right now." end
    return ("%s (%d mana, about %d healing) every %s seconds for %s: %s\nOne point is worth this much healing: mana per 5 sec %.1f, intellect %.2f, spirit %.2f, 1%% critical strike %.1f."):format(
        p.spell, p.cost, p.heal, tostring(p.every), Clock(p.seconds),
        p.short and ("your mana lasts about %s, or %d of the %d heals you'd like."):format(Clock(p.lasts), p.casts, p.wanted) or "your mana lasts to the end, so more of it adds nothing.",
        p.mp5, p.int, p.spi, p.crit)
end

healer = CF:NewFeature("best", {
    key = "healer", label = "Healer mana", page = "weights",
    tip = "Works out what mana is worth to you in a fight of your length, with your own heals. The answer is under Your weights below.",
    options = {
        { key = "minutes", label = "Length of the fight (minutes)", kind = "stepper", min = 1, max = 15, step = 1, big = 5, default = 5 },
        { key = "every", label = "A heal every (seconds)", kind = "stepper", min = 1.5, max = 10, step = 0.5, big = 1, default = 3 },
        { key = "spell", label = "Heal with", kind = "choice", default = "big", choices = { { "big", "The big heal" }, { "quick", "The quick heal" } } },
        { key = "apply", label = "Use it in my healing weights", default = true },
    },
    Enable = function() X.Changed() end, Disable = function() X.Changed() end, Changed = function() X.Changed() end,
})
function X.ForgetPlan() plan = nil end
