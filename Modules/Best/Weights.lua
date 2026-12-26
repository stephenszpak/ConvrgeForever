-- What a point of each stat is worth to a spec, and what that makes of an item.
--
--   X.Specs(class), X.Spec(), X.SetSpec(key), X.Weights(spec), X.Score, X.Compare, X.OnChange: see Best.lua
--   X.SpecInfo(key)               one entry of X.Specs
--   X.Defaults(spec, level)       our weights, without the player's changes
--   X.Weights(spec, level)        level: another than your own to judge by
--   X.Caps(spec, level)           { STAT = { most, after } }: from `most` on a point is worth `after` of it
--   X.Score(item, spec, level)    also takes a stats table
--   X.Worth(stats, spec, level, from)  a whole set of gear with caps counted; from = { STAT = n } had besides gear
--   X.GearStats(links)            the stats of { [slot] = link } added up with set bonuses, or nil while loading;
--                                 the second value lists effects that can't be weighed
--
-- The weights are our own estimates, worked out below from this client's rules rather than kept as a
-- list: what one more point adds to the damage, healing or survival of a typical character of that level.
-- One attack power is 1 for those who hit things, one spell damage for casters, one healing for
-- healers, one stamina for tanks. Rules read from the client's own code and strings (build 1.60.1):
--   * hit, critical strike and haste are percent, and count for weapons and spells alike;
--   * to never miss a raid boss takes 8% with weapons (27% with two of them), 17% with spells; for a target of
--     your level 5%, 24% and 4%; two levels up 5.4% and 6%;
--   * weapon criticals do double damage, spell and healing criticals half as much again, and most
--     damage over time can be critical too;
--   * bosses dodge 6.5% from behind; at 440 defense they can't land critical strikes, and each point takes
--     0.04% off being hit and adds 0.04% to dodge, parry and block;
--   * a priest's and an arcane mage's Meditation keeps half of their mana from spirit going; Careful Aim and Mental
--     Dexterity make a point of intellect one of attack power; cat and bear paws take the weapon's damage per second
--     (as public guides have it: not seen in the client's own text);
--   * 14 attack power are 1 damage per second; an agility is 2 armor; 20 strength are 1 block value.
-- How much critical strike or attack power a point of agility or intellect gives is asked of the client for
-- your own class; the numbers written here are WoW Classic's at level 60, used for other classes.

local _, CF = ...
local M, X = CF.modules.best, CF.Best
local Plain = CF.Plain
local floor, max, min = math.floor, math.max, math.min
local WP = X.WEAPONS

---------------------------------------------------------------------------
-- Specs
---------------------------------------------------------------------------
-- agi, int: points for 1% critical strike (Classic, level 60). ap: attack power from strength and agility.
local CLASS = {
    WARRIOR = { agi = 20, ap = { 2, 0 }, dodge = 20 }, PALADIN = { agi = 20, int = 54, ap = { 2, 0 }, dodge = 20 },
    HUNTER = { agi = 53, ap = { 1, 1 }, rap = 2, dodge = 26 }, ROGUE = { agi = 29, ap = { 1, 1 }, dodge = 14.5 },
    PRIEST = { int = 59, ap = { 1, 0 } }, SHAMAN = { agi = 20, int = 59, ap = { 2, 0 }, dodge = 20 },
    MAGE = { int = 59, ap = { 1, 0 } }, WARLOCK = { int = 61, ap = { 1, 0 } }, DRUID = { agi = 20, int = 60, ap = { 2, 1 }, dodge = 20 },
}

-- Weapon users: ap attack power and dps of the weapon at 60 in good dungeon gear, crit chance, hits the weapon's
-- damage per hit counts in abilities for (times a second), two one-handers, how much of the damage is from the weapon.
-- Casters: base damage, coefficient and spell damage of the main spell; bonus: what a critical adds (Shadow and most
-- damage over time half, talents double it); schools: the share of the damage each does; mana: how short it is.
-- Healers: per: healing per mana; cast: healing coefficient per cast; meditate: the share of Spirit's mana that comes
-- while casting. Those three are only a middle way: the calculator (Healer.lua) works them out from your own spells.
local SPECS = {
    WARRIOR = {
        { "arms", "Arms", "melee", 1, ap = 950, wd = 62, crit = 0.25, hits = 0.22, hand = "two", weapons = { [WP.AXE2] = 1, [WP.SWORD2] = 1, [WP.MACE2] = 1, [WP.POLE] = 1 } },
        { "fury", "Fury", "melee", 2, ap = 1050, wd = 62, crit = 0.28, hits = 0.1, dual = true },
        { "prot", "Protection", "tank", 3, block = true, str = 0.35 },
    },
    PALADIN = {
        { "holy", "Holy", "healer", 1, per = 4.6, heal = 750, cast = 0.55, bonus = 0.5, meditate = 0.05, refund = 0.6 },
        { "prot", "Protection", "tank", 2, block = true, str = 0.25, spell = 0.35 },
        { "ret", "Retribution", "melee", 3, ap = 850, wd = 62, crit = 0.22, hits = 0.12, hand = "two", spell = 0.8, brains = 1311084 },
    },
    HUNTER = {
        { "bm", "Beast Mastery", "ranged", 1, ap = 1050, wd = 42, crit = 0.2, hits = 0.17, pet = 0.35 },
        { "mm", "Marksmanship", "ranged", 2, ap = 1100, wd = 42, crit = 0.24, hits = 0.22, bonus = 1.3, brains = 1223984 },
        { "sv", "Survival", "ranged", 3, ap = 1000, wd = 42, crit = 0.26, hits = 0.17, agi = 1.15, brains = 1223984 },
    },
    ROGUE = {
        { "assassination", "Assassination", "melee", 1, ap = 850, wd = 58, crit = 0.32, hits = 0.17, dual = true, bonus = 1.25, weapons = { [WP.DAGGER] = 1 } },
        { "combat", "Combat", "melee", 2, ap = 850, wd = 62, crit = 0.27, hits = 0.25, dual = true, bonus = 1.05 },
        { "subtlety", "Subtlety", "melee", 3, ap = 850, wd = 58, crit = 0.3, hits = 0.2, dual = true, weapons = { [WP.DAGGER] = 1 } },
    },
    PRIEST = {
        { "disc", "Discipline", "healer", 1, per = 3.6, cast = 0.75, bonus = 0.5, meditate = 0.5 },
        { "holy", "Holy", "healer", 2, per = 3.8, cast = 0.78, bonus = 0.5, meditate = 0.5, spirit = 0.25 },
        { "shadow", "Shadow", "caster", 3, base = 420, coef = 0.75, sp = 260, bonus = 0.5, crit = 0.08, schools = { SHADOW = 1 }, mana = 1.2, spirit = 0.12 },
    },
    SHAMAN = {
        { "elemental", "Elemental", "caster", 1, base = 430, coef = 0.76, sp = 240, bonus = 1, crit = 0.12, schools = { NATURE = 0.85, FIRE = 0.1, FROST = 0.05 }, mana = 1.3, spirit = 0.02 },
        { "enhancement", "Enhancement", "melee", 2, ap = 850, wd = 58, crit = 0.24, hits = 0.2, spell = 0.25, brains = 415140 },
        { "resto", "Restoration", "healer", 3, per = 3.7, cast = 0.72, bonus = 0.5, meditate = 0.05, refund = 0.15 },
    },
    MAGE = {
        { "arcane", "Arcane", "caster", 1, base = 480, coef = 0.85, sp = 260, bonus = 0.6, crit = 0.12, schools = { ARCANE = 0.8, FROST = 0.1, FIRE = 0.1 }, mana = 1.3, spirit = 0.25 },
        { "fire", "Fire", "caster", 2, base = 600, coef = 1, sp = 260, bonus = 0.95, crit = 0.18, schools = { FIRE = 1 }, mana = 0.9, spirit = 0.06 },
        { "frost", "Frost", "caster", 3, base = 470, coef = 0.81, sp = 260, bonus = 1, crit = 0.12, schools = { FROST = 1 }, mana = 0.8, spirit = 0.06 },
    },
    WARLOCK = {
        { "affliction", "Affliction", "caster", 1, base = 520, coef = 0.95, sp = 270, bonus = 0.5, crit = 0.08, schools = { SHADOW = 1 }, mana = 0.4, spirit = 0.05 },
        { "demonology", "Demonology", "caster", 2, base = 500, coef = 0.86, sp = 260, bonus = 0.6, crit = 0.1, schools = { SHADOW = 0.8, FIRE = 0.2 }, mana = 0.4, spirit = 0.04 },
        { "destruction", "Destruction", "caster", 3, base = 510, coef = 0.86, sp = 260, bonus = 1, crit = 0.13, schools = { SHADOW = 0.8, FIRE = 0.2 }, mana = 0.4, spirit = 0.04 },
    },
    DRUID = {
        { "balance", "Balance", "caster", 1, base = 430, coef = 0.85, sp = 240, bonus = 0.9, crit = 0.1, schools = { NATURE = 0.4, ARCANE = 0.6 }, mana = 1.2, spirit = 0.1 },
        { "cat", "Feral (cat)", "melee", 2, ap = 1050, wd = 55, crit = 0.27, hits = 0, form = true },
        { "bear", "Feral (bear)", "tank", 2, form = true, str = 0.35 },
        { "resto", "Restoration", "healer", 3, per = 3.9, cast = 0.7, bonus = 0.4, meditate = 0.2 },
    },
}

local byClass, byKey = {}, {}
for class, list in pairs(SPECS) do
    byClass[class] = {}
    for i, s in ipairs(list) do
        s.key, s.class, s.name, s.role, s.tree = class .. "." .. s[1], class, s[2], s[3], s[4]
        byClass[class][i], byKey[s.key] = s, s
    end
end

local function MyClass() return Plain((select(2, UnitClass("player")))) or "WARRIOR" end
function X.Specs(class) return byClass[class or MyClass()] or {} end
function X.SpecInfo(key) return byKey[key] end

local weights       -- the feature: your own changes count while it's on
local function Own() return weights and weights.active end

-- The tree with the most points; nil without talents
local function ByTalents()
    local T = CF.Training and CF.Training.Talents
    local tree = T and T.Tree and T.Tree()
    local ranks = tree and T.Current and T.Current()
    if not ranks then return nil end
    local sum, best = {}, nil
    for id, r in pairs(ranks) do
        local t = tree.nodes[id] and tree.nodes[id].tree
        if t then sum[t] = (sum[t] or 0) + r end
    end
    for t = 1, 3 do if sum[t] and (not best or sum[t] > sum[best]) then best = t end end
    return best
end
-- Before talents say anything: what most level with
local START = { WARRIOR = "arms", PALADIN = "ret", HUNTER = "bm", ROGUE = "combat", PRIEST = "shadow", SHAMAN = "enhancement",
    MAGE = "frost", WARLOCK = "affliction", DRUID = "cat" }

local auto
function X.Spec()
    local class = MyClass()
    local mine = M.char and M.char.spec
    if mine and byKey[mine] and byKey[mine].class == class then return mine end
    if auto then return auto end
    local tree = ByTalents()
    if not tree then return class .. "." .. START[class] end
    local role = Plain(UnitGroupRolesAssigned and UnitGroupRolesAssigned("player"))
    for _, s in ipairs(X.Specs(class)) do
        if s.tree == tree and (not auto or role == "TANK" and s.role == "tank") then auto = s.key end
    end
    return auto
end

---------------------------------------------------------------------------
-- Our weights
---------------------------------------------------------------------------
-- Points of a stat for 1% critical strike, or attack power from a point: the client's own answer for your class.
local function Rate(fn, stat, class, level, fallback, per)
    -- It answers for your level only
    if class ~= MyClass() or level ~= Plain(UnitLevel("player")) or type(_G[fn]) ~= "function" or InCombatLockdown() then return fallback end
    local v = Plain(_G[fn](stat, 100))
    if type(v) ~= "number" or v <= 0 then return fallback end
    return per and v / 100 or 1 / v
end

-- How a level compares to 60, for what grows with it
local function Grown(at60, level, power) return at60 * (level / 60) ^ power end

local function Primary(w, s, level, critWorth, spellCrit)
    local c = CLASS[s.class]
    local str = Rate("GetAttackPowerForStat", 1, s.class, level, c.ap[1], true)
    local agi = Rate("GetAttackPowerForStat", 2, s.class, level, c.ap[2], true)
    -- Classic: a level's critical strike per point goes about with the inverse of the level
    local perAgi = Rate("GetCritChanceFromStat", 2, s.class, level, c.agi and max(4, c.agi * level / 60))
    local perInt = Rate("GetSpellCritChanceFromStat", 4, s.class, level, c.int and max(6, c.int * level / 60))
    return str, s.form and c.ap[2] or agi, perAgi and critWorth / perAgi or 0, perInt and (spellCrit or critWorth) / perInt or 0
end

-- Has your character this talent? nil when that can't be told, or it isn't your class.
local function Has(spell, class)
    local T = class == MyClass() and CF.Training and CF.Training.Talents
    local tree = T and T.Tree and T.Tree()
    local ranks = tree and T.Current and T.Current()
    if not ranks then return nil end
    for id, n in pairs(tree.nodes) do if n.spell == spell then return (ranks[id] or 0) > 0 end end
end
-- Careful Aim and Mental Dexterity: a point of intellect is a point of attack power too. Champion of the Light: of spell damage
local function Brains(w, s, level)
    if not s.brains then return end
    local has = Has(s.brains, s.class)
    if has or has == nil and level >= 50 or level ~= Plain(UnitLevel("player")) and level >= 50 then w.INT = w.INT + (s.class == "PALADIN" and w.DMG or 1) end
end

local MAKE = {}

-- Damage per second is (weapon + attack power / 14) x (1 + crit). One attack power is the measure.
function MAKE.melee(s, level)
    local ap, wd = Grown(s.ap, level, 1.5), Grown(s.wd, level, 1.25)
    local one = 1 / 14 / (wd + ap / 14)                 -- what 1 attack power adds, as a share
    local bonus = s.bonus or 1.1
    local w = { AP = 1 }
    w.CRIT = 0.01 * bonus / (1 + s.crit * bonus) / one
    -- A blow that lands brings rage, energy's worth and procs as well
    w.HIT = 0.0115 / one
    w.EXP = w.HIT * 0.9
    w.HASTE = 0.0075 / one
    local str, agi, crit = Primary(w, s, level, w.CRIT)
    w.STR, w.AGI = str, (agi + crit) * (s.agi or 1)
    if s.form then
        w.FAP, w.dps = 1, 14             -- paws take the weapon's damage per second on Forever, not its speed
    else
        w.dps = 14 * (s.dual and 0.95 or 1)
        w.odps = s.dual and 7.5 or 0
        w.swing = s.hits * 14
        w.WDMG = s.hits * 14 + 6
    end
    w.ARP = 0.09
    if s.spell then w.DMG, w.HOLY, w.NATURE = s.spell, s.class == "PALADIN" and s.spell or nil, s.class == "SHAMAN" and s.spell * 0.7 or nil end
    if s.class == "PALADIN" or s.class == "SHAMAN" then w.INT, w.MP5 = 0.3, 1; Brains(w, s, level) end
    w.STA, w.armor, w.DODGE, w.PARRY = 0.15, 0.002, 1, 1
    return w
end

function MAKE.ranged(s, level)
    local w = MAKE.melee(s, level)
    local c = CLASS.HUNTER
    local rap = Rate("GetRangedAttackPowerForStat", 2, "HUNTER", level, c.rap, true)
    local perAgi = Rate("GetCritChanceFromStat", 2, "HUNTER", level, max(6, c.agi * level / 60))
    w.AGI = (rap + w.CRIT / perAgi) * (s.agi or 1)
    w.STR, w.RAP, w.EXP = 0.05, 1, 0
    if s.pet then w.STA = 0.2 end                        -- a pet has a share of its master's stamina and armor
    -- Weapons in the hands are there for their stats
    w.rdps, w.rswing, w.dps, w.odps, w.swing, w.WDMG = 14, s.hits * 14, 0.3, 0.1, 0, 3
    w.INT, w.MP5, w.SPI = 0.15, 0.7, 0.02
    Brains(w, s, level)
    return w
end

-- A cast does (base + coefficient x spell damage) x chance to hit x (1 + crit x bonus). One spell damage is the measure.
function MAKE.caster(s, level)
    local base, sp = Grown(s.base, level, 1.6), Grown(s.sp, level, 2.2)
    local one = s.coef / (base + s.coef * sp)
    local w = { DMG = 1 }
    w.HIT = 0.0118 / one                                 -- from 83% against a boss
    w.CRIT = 0.01 * s.bonus / (1 + s.crit * s.bonus) / one
    w.HASTE = 0.0095 / one
    for school, share in pairs(s.schools) do w[school] = share end
    local _, _, _, crit = Primary(w, s, level, 0, w.CRIT)
    -- 15 mana each, over a fight of a few minutes
    w.INT = crit + 0.12 * s.mana
    w.MP5 = 1.1 * s.mana
    w.SPI = s.spirit
    -- By the client's own sum a point of resistance takes a quarter of a percent off a spell, but raids strip most of it
    w.PIERCE = 0.4
    w.STA, w.armor = s.class == "WARLOCK" and 0.2 or 0.1, 0.002
    w.rdps = s.class ~= "SHAMAN" and s.class ~= "DRUID" and 0.15 or nil      -- a wand now and then
    return w
end

-- One healing is the measure: `cast` more with every heal. In a fight of five minutes with a heal every 3.2
-- seconds that's about 95 heals, so a point of mana is worth per / (95 x cast).
function MAKE.healer(s, level)
    local w = { HEAL = 1 }
    local casts = 95
    local mana = s.per / (casts * s.cast)
    w.MP5 = mana * 60
    -- 1% critical: half a percent of a heal of about 1100, and Illumination's mana back
    w.CRIT = 0.01 * s.bonus * Grown(s.heal or 1100, level, 1.6) / s.cast + (s.refund and 0.01 * s.refund * casts * 130 * mana or 0)
    local _, _, _, crit = Primary(w, s, level, 0, w.CRIT)
    w.INT = 15 * mana + crit
    -- A priest's or druid's spirit: about 0.6 mana per 5 seconds while it runs; the rest pays less
    local full = (s.class == "PRIEST" or s.class == "DRUID") and 0.62 or 0.5
    w.SPI = full * min(1, s.meditate + 0.12) * w.MP5 + (s.spirit or 0)
    w.HASTE = 5
    w.STA, w.armor, w.DMG = 0.1, 0.002, 0.03
    return w
end

-- How much longer you live. One stamina is the measure: 10 health of about 6000 at 60.
function MAKE.tank(s, level)
    local health, armor = Grown(s.form and 7500 or 6000, level, 1.6), Grown(s.form and 9500 or 7500, level, 1.6)
    local one = 10 * (s.form and 1.25 or 1.05) / health
    local avoid = s.form and 0.25 or 0.35
    local w = { STA = 1 }
    w.HEALTH = 0.1
    -- Armor takes A / (A + K) off, K for an attacker of three levels more
    local K = 467.5 * (level + 3) - 22167.5
    if level < 60 then K = 85 * (level + 3) + 400 end
    w.armor = 1 / (K + armor) / one * (s.form and 3.2 or 1) * 0.8          -- Dire Bear Form multiplies what's on items; spells ignore it
    w.DODGE = 0.01 / (1 - avoid) / one * 0.8
    w.PARRY = not s.form and w.DODGE * 1.1 or 0
    w.BLOCK = s.block and w.DODGE * 0.25 or 0
    w.BLOCKVALUE = s.block and 0.08 or 0
    -- 0.04% each off being hit, to dodge and parry, and off criticals, which do double damage
    w.DEF = w.DODGE * 0.04 * (s.form and 2 or 3.2) + 0.0004 / one
    w.RALL = 0.35
    for _, r in ipairs({ "RFIRE", "RFROST", "RSHADOW", "RNATURE", "RARCANE" }) do w[r] = r == "RFIRE" and 0.12 or 0.06 end
    -- Threat
    w.HIT, w.EXP, w.CRIT, w.AP, w.HASTE = 6, 5, 3.5, 0.16, 2.5
    local c = CLASS[s.class]
    local str, agi, crit = Primary(w, s, level, w.CRIT)
    w.STR = str * w.AP + (s.block and 0.05 * w.BLOCKVALUE or 0)
    w.AGI = agi * w.AP + crit + 2 * w.armor + w.DODGE / max(4, c.dodge * level / 60)
    w.dps = 2.2
    if s.form then w.FAP = w.AP else w.swing = 0.25 end
    if s.spell then w.DMG, w.HOLY, w.INT, w.MP5 = s.spell, s.spell * 0.8, 0.25, 0.8 end
    return w
end

local function Stage(level)
    local how = Own() and weights:Opt("stage") or "auto"
    if how ~= "auto" and level >= 60 then return how end
    return level >= 60 and "raids" or "leveling"
end

-- On the way to 60 nobody heals you between fights, and nothing takes long.
local function Leveling(w, s, level)
    local measure = s.role == "healer" and 0.45 or 0.4
    if s.role ~= "tank" then w.STA = max(w.STA or 0, measure) end
    if s.role ~= "healer" and (s.role == "caster" or s.class == "PALADIN" or s.class == "SHAMAN" or s.class == "HUNTER") then
        w.SPI = max(w.SPI or 0, s.class == "MAGE" and 0.35 or 0.25)
        w.INT = max(w.INT or 0, 0.4)
    elseif s.role == "melee" then
        w.SPI = 0.1
    end
    if s.role == "caster" and s.class ~= "SHAMAN" and s.class ~= "DRUID" then w.rdps = 1.2 end      -- wands do a lot of the work
    if s.role == "tank" then w.DEF = (w.DEF or 0) * 0.6; w.AP = 0.3; w.STR = w.STR * 1.8; w.AGI = w.AGI * 1.2; if w.dps then w.dps = 5 end end
end

local function PvP(w, s)
    w.STA = max(w.STA or 0, s.role == "tank" and 1 or s.role == "melee" and 0.9 or 0.6)
    w.DEF, w.PIERCE = (w.DEF or 0) * 0.2, s.role == "caster" and 1 or w.PIERCE
    w.SPI, w.MP5 = (w.SPI or 0) * 0.5, (w.MP5 or 0) * 0.6
    w.armor, w.RALL = max(w.armor or 0, 0.015), 0.4
end

function X.Defaults(spec, level)
    local s = byKey[spec or X.Spec()]
    if not s then return {} end
    level = max(1, min(60, level or (s.class == MyClass() and Plain(UnitLevel("player"))) or 60))
    local w = MAKE[s.role](s, level)
    local stage = Stage(level)
    if stage == "leveling" then Leveling(w, s, level) elseif stage == "pvp" then PvP(w, s) end
    if s.role == "healer" and X.HealerWeights then X.HealerWeights(w, s) end
    for k, v in pairs(w) do w[k] = v ~= 0 and floor(v * 1000 + 0.5) / 1000 or nil end
    return w
end

---------------------------------------------------------------------------
-- The player's changes
---------------------------------------------------------------------------
local known = {}            -- [spec .. level] = weights
local function Mine(spec)
    M.db.own = M.db.own or {}
    if spec then return M.db.own[spec] end
    return M.db.own
end
function X.Weights(spec, level)
    spec = spec or X.Spec()
    local key = spec .. ":" .. (level or "")
    local w = known[key]
    if w then return w end
    w = X.Defaults(spec, level)
    if Own() then for k, v in pairs(Mine(spec) or {}) do w[k] = v end end
    if not InCombatLockdown() then known[key] = w end       -- in combat the client's numbers may have been hidden
    return w
end

-- v nil: back to ours
function X.SetWeight(spec, stat, v)
    local t = Mine(spec) or {}
    M.db.own[spec] = t
    t[stat] = v
    if next(t) == nil then M.db.own[spec] = nil end
    X.Changed()
end
function X.ResetWeights(spec) Mine(); M.db.own[spec] = nil; X.Changed() end
function X.IsOwn(spec, stat) local t = Mine(spec) return t ~= nil and (stat == nil or t[stat] ~= nil) end

---------------------------------------------------------------------------
-- Caps
---------------------------------------------------------------------------
function X.Caps(spec, level)
    local s = byKey[spec or X.Spec()]
    if not s then return {} end
    level = level or (s.class == MyClass() and Plain(UnitLevel("player"))) or 60
    local stage, c = Stage(level), {}
    local spells = s.role == "caster" or s.role == "healer"
    -- What it takes to never miss: a raid boss, somebody of your level, or two levels up
    if spells then c.HIT = { stage == "raids" and 17 or stage == "pvp" and 4 or 6, 0 }
    else
        -- With two weapons plain swings go on gaining, and an enhancement shaman's spells do
        c.HIT = { stage == "raids" and 8 or stage == "pvp" and 5 or 5.4, s.dual and 0.45 or s.key == "SHAMAN.enhancement" and 0.3 or 0 }
    end
    c.EXP = { stage == "raids" and 6.5 or 5, s.role == "tank" and 0.7 or 0 }
    -- 440 defense at 60: the critical strikes are gone, the rest goes on
    if s.role == "tank" and stage == "raids" then c.DEF = { s.form and 60 or 140, 0.55 } end
    return c
end

-- Hit from talents and buffs: what the client says you have, less what you wear.
local elsewhere
local function Elsewhere(gear, spec)
    local s = byKey[spec]
    if s.class ~= MyClass() then return nil end
    if elsewhere and elsewhere.spec == spec then return elsewhere end
    if InCombatLockdown() then return nil end
    local spells = s.role == "caster" or s.role == "healer"
    local index = spells and 8 or s.role == "ranged" and 7 or 6        -- CR_HIT_SPELL, CR_HIT_RANGED, CR_HIT_MELEE
    local fn = _G[spells and "GetSpellHitModifier" or s.role == "ranged" and "GetRangedHitModifier" or "GetHitModifier"]
    local a, b = Plain(fn and fn()), Plain(GetCombatRatingBonus and GetCombatRatingBonus(index))
    if type(a) ~= "number" then return nil end
    elsewhere = { spec = spec, HIT = max(0, a + (type(b) == "number" and b or 0) - (gear.HIT or 0)) }
    return elsewhere
end

---------------------------------------------------------------------------
-- Scores
---------------------------------------------------------------------------
local SKIP = { set = true, unknown = true, average = true, speed = true, dps = true }

-- Adds an item's stats to a sum; the weapon's own damage goes by the hand it's in.
local function Add(sum, s, slot, sign)
    for k, v in pairs(s) do
        if not SKIP[k] and type(v) == "number" then sum[k] = (sum[k] or 0) + v * sign end
    end
    if s.dps then
        local d, h = "dps", "swing"
        if slot == 17 then d, h = "odps", nil elseif slot == 18 then d, h = "rdps", "rswing" end
        sum[d] = (sum[d] or 0) + s.dps * sign
        if h then sum[h] = (sum[h] or 0) + s.dps * (s.speed or 0) * sign end
    end
end

function X.Worth(stats, spec, level, from)
    spec = spec or X.Spec()
    local w, caps, sum = X.Weights(spec, level), X.Caps(spec, level), 0
    for k, v in pairs(stats) do
        local each = not SKIP[k] and w[k] or k == "dps" and w.dps
        if each and type(v) == "number" then
            local cap = caps[k]
            if cap then
                local had = from and from[k] or 0
                local room = max(0, cap[1] - had)
                v = min(v, room) + max(0, v - room) * cap[2]
            end
            sum = sum + v * each
        end
    end
    return sum
end

-- Specs with a kind of weapon in mind: another counts for less
local function Fits(it, spec)
    local s = byKey[spec]
    if it.slot ~= 16 or not s then return 1 end
    if s.weapons and not s.weapons[it.type] and it.hand ~= "off" then return 0.8 end
    if s.hand == "two" and it.hand ~= "two" then return 0.8 end
    -- It takes both hands: a one-hander of the same kind leaves room for another or a shield
    if (s.dual or s.block) and it.hand == "two" then return 0.6 end
    return 1
end

function X.Score(item, spec, level)
    spec = spec or X.Spec()
    local s, it, slot = item, nil, nil
    if type(item) ~= "table" then
        s, it = X.Stats(item), X.Describe(item)
        slot = it and it.slot
        if not s or not it then return nil end
    end
    local sum = {}
    Add(sum, s, slot or 0, 1)
    local w, total = X.Weights(spec, level), 0
    local fit = it and Fits(it, spec) or 1
    for k, v in pairs(sum) do
        local each = w[k]
        if each then
            total = total + v * each
        end
    end
    return total * fit
end

---------------------------------------------------------------------------
-- A whole set of gear
---------------------------------------------------------------------------
function X.GearStats(links)
    local sum, sets, unknown = {}, {}, {}
    for slot, link in pairs(links) do
        local s = X.Stats(link)
        if not s then return nil end
        Add(sum, s, slot, 1)
        for _, text in ipairs(s.unknown or {}) do unknown[#unknown + 1] = text end
        local id = X.ItemID(link)
        if s.set then
            -- The same ring twice is one piece
            sets[s.set] = sets[s.set] or { n = 0 }
            if not sets[s.set][id] then sets[s.set][id] = true; sets[s.set].n = sets[s.set].n + 1 end
        end
    end
    for id, have in pairs(sets) do
        local set = X.Set(id)
        for _, b in ipairs(set and set.bonus or {}) do
            if have.n >= b.n then
                Add(sum, b.stats, 0, 1)
                for _, text in ipairs(b.unknown or {}) do unknown[#unknown + 1] = text end
            end
        end
    end
    return sum, unknown
end

---------------------------------------------------------------------------
-- An item against what's worn
---------------------------------------------------------------------------
local compared, base = {}, {}

local function Base(spec)
    if base[spec] then return base[spec] end
    local links = X.MyGear()
    local sum, unknown = X.GearStats(links)
    if not sum then return nil end
    local from = Elsewhere(sum, spec)
    base[spec] = { worth = X.Worth(sum, spec, nil, from), unknown = unknown, from = from }
    return base[spec]
end

-- What's in the bags for the other hand, for when a one-hander is up against a two-hander.
local partners = {}
local function Partner(spec, slot, not_id)
    local list = partners[spec .. slot]
    if not list then
        list = {}
        for bag = 0, NUM_BAG_SLOTS or 4 do
            for i = 1, Plain(C_Container.GetContainerNumSlots(bag)) or 0 do
                local link = Plain(C_Container.GetContainerItemLink(bag, i))
                local it = link and X.Describe(link)
                if it and (it.slot == 16 or it.slot == 17) and it.hand ~= "two" and X.Usable(link, spec) then
                    for _, at in ipairs(X.Slots(link, spec)) do if at == slot then list[#list + 1] = link end end
                end
            end
        end
        partners[spec .. slot] = list
    end
    local best, worth
    for _, link in ipairs(list) do
        if X.ItemID(link) ~= not_id then
            local s = X.Stats(link)
            local sum = {}
            if s then Add(sum, s, slot, 1) end
            local v = s and X.Worth(sum, spec)
            if v and (not worth or v > worth) then best, worth = link, v end
        end
    end
    return best
end

function X.Compare(item, spec)
    spec = spec or X.Spec()
    local key = spec .. (type(item) == "number" and "#" or "") .. tostring(item)
    if compared[key] then return compared[key] end
    local id, it = X.ItemID(item), X.Describe(item)
    if not it then return nil end
    local s, now = X.Stats(item), Base(spec)
    if not s or not now then return nil end
    local link = type(item) == "string" and item or "item:" .. id
    local worn = X.MyGear()
    local slots, hand = X.Slots(item, spec)
    local best
    local two = worn[16] and X.Describe(worn[16])
    two = two and two.hand == "two"

    local function Try(slot)
        local links, over, with = {}, worn[slot], nil
        for k, v in pairs(worn) do links[k] = v end
        links[slot] = link
        if hand == "two" then
            links[17], over = nil, worn[16] or worn[17]
        elseif two and (slot == 16 or slot == 17) then
            local other = 33 - slot
            with = Partner(spec, other, it.unique and id)
            links[other], over = with, worn[16]
        end
        local sum, unknown = X.GearStats(links)
        if not sum then return end
        local gain = X.Worth(sum, spec, nil, now.from) - now.worth
        -- A weapon the spec doesn't fight with
        if slot == 16 then gain = gain - (1 - Fits(it, spec)) * (X.Weights(spec).dps or 0) * (s.dps or 0) end
        if not best or gain > best.gain then
            -- Effects we can't weigh that come or go with it
            local have, diff = {}, false
            for _, t in ipairs(now.unknown) do have[t] = (have[t] or 0) + 1 end
            for _, t in ipairs(unknown) do have[t] = (have[t] or 0) - 1 end
            for _, n in pairs(have) do if n ~= 0 then diff = true end end
            best = { gain = gain, slot = slot, over = over, with = with, alone = two and not with and hand ~= "two" and (slot == 16 or slot == 17) or nil,
                unknown = diff or nil, percent = now.worth > 0 and gain / now.worth * 100 or gain > 0 and 100 or 0 }
        end
    end

    local at
    for _, slot in ipairs(slots) do if worn[slot] and X.ItemID(worn[slot]) == id then at = slot end end
    if at and (it.unique or worn[at] == item or type(item) == "number") then
        best = { gain = 0, percent = 0, slot = at, over = worn[at], worn = true }
    else
        for _, slot in ipairs(slots) do Try(slot) end
    end
    compared[key] = best
    return best
end

---------------------------------------------------------------------------
-- Changes
---------------------------------------------------------------------------
local listeners, waiting = {}, false
function X.OnChange(fn) listeners[#listeners + 1] = fn end

local function Forget() if X.ForgetPlan then X.ForgetPlan() end wipe(compared); wipe(base); wipe(partners); wipe(known); elsewhere = nil end
function X.Changed()
    Forget()
    if waiting then return end
    waiting = true
    C_Timer.After(0.5, function()
        waiting = false
        Forget()
        for _, fn in ipairs(listeners) do CF.Try("best.change", fn) end
    end)
end
function X.SetSpec(key)
    if not M.char then return end
    if key and not (byKey[key] and byKey[key].class == MyClass()) then return end
    M.char.spec = key
    X.Changed()
end

CF.On("PLAYER_EQUIPMENT_CHANGED", function() X.ForgetWorn(); X.Changed() end)
CF.On("BAG_UPDATE_DELAYED", function() wipe(partners); if next(compared) then wipe(compared) end end)
for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD", "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_ROLES_ASSIGNED" }) do
    CF.On(e, function() auto = nil; X.ForgetWorn(); X.Changed() end)
end

function X.UseWeights(f) weights = f end
