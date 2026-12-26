-- Interface: creature info on tooltips, and an alert for the dangerous ones.
--
-- The client is told little about creatures, so nothing here comes from a list:
--   * armor and resistances are asked of the client, which often answers 0 for a
--     creature. 0 can mean "none" or "not telling", so it's never shown.
--   * what a creature can do and what it's immune to is learned from what you see:
--     its casts, the damage meter after a fight, and hits on your target that did nothing.
--     Learned by name in db.creatures[name] = { spells = { [id] = true },
--     immune = { [school mask] = { times, last } } }: data, so it's in no profile.
--   * pet families and what they learn are Class's (CF.HUNTER).

local _, CF = ...
local W, Tips = CF.W, CF.Tips
local M = CF.modules.ui
local Plain = CF.Plain

local PAGE = "creatures"
local GREY = { 0.55, 0.55, 0.55 }

-- Would this unit's name be ours to use? nil for players, pets and hidden names.
local function Creature(unit)
    if not (unit and Plain(UnitExists(unit))) or Plain(UnitIsPlayer(unit)) ~= false then return nil end
    if UnitPlayerControlled and Plain(UnitPlayerControlled(unit)) ~= false then return nil end
    local name = Plain((UnitName(unit)))
    if type(name) == "string" and name ~= "" and name ~= UNKNOWNOBJECT then return name end
end

---------------------------------------------------------------------------
-- What you've seen
---------------------------------------------------------------------------
local function Seen(name, make)
    local all = M.db.creatures
    if not all then
        if not make then return nil end
        all = {}
        M.db.creatures = all
    end
    if not all[name] and make then all[name] = {} end
    return all[name]
end

local MELEE = { [0] = true, [1] = true, [6603] = true }
local function LearnSpell(name, id)
    id = Plain(id)
    if type(id) ~= "number" or MELEE[id] then return end
    local s = Seen(name, true)
    s.spells = s.spells or {}
    s.spells[id] = true
end

local function OnCast(_, unit, _, id)
    unit = Plain(unit)
    if not Plain(id) or unit == "player" then return end
    local name = Creature(unit)
    if name and Plain(UnitCanAttack("player", unit)) then LearnSpell(name, id) end
end

-- After a fight the game's damage meter says who hit you, and with what.
local function FromMeter()
    local C, Type, Session = C_DamageMeter, Enum and Enum.DamageMeterType, Enum and Enum.DamageMeterSessionType
    if not (C and C.GetCombatSessionFromType and C.GetCombatSessionSourceFromType and Type and Session) or CF.Restricted() then return end
    local fight = Plain(C.GetCombatSessionFromType(Session.Current, Type.DamageTaken))
    for _, who in ipairs(fight and Plain(fight.combatSources) or {}) do
        local guid = Plain(who.sourceGUID)
        local hits = guid and Plain(C.GetCombatSessionSourceFromType(Session.Current, Type.DamageTaken, guid))
        for _, hit in ipairs(hits and Plain(hits.combatSpells) or {}) do
            local by = Plain(hit.combatSpellDetails)
            local name = by and Plain(by.isMob) and not Plain(by.isPet) and Plain(by.unitName)
            if name and name ~= "" then LearnSpell(name, hit.spellID) end
        end
    end
end

-- "Immune" can also be a shield that lasts a few seconds, so it takes three, spread
-- over more than one minute, before it's called the creature's own.
local function OnHit(_, unit, what, _, _, school)
    unit, what, school = Plain(unit), Plain(what), Plain(school)
    if what ~= "IMMUNE" or type(school) ~= "number" or school <= 0 or unit ~= "target" then return end
    local name = Creature(unit)
    if not name then return end
    local s = Seen(name, true)
    s.immune = s.immune or {}
    local i = s.immune[school] or { times = 0, last = 0 }
    s.immune[school] = i
    if GetServerTime() - i.last >= 60 then i.times, i.last = i.times + 1, GetServerTime() end
end
local ENOUGH = 3

---------------------------------------------------------------------------
-- The lines
---------------------------------------------------------------------------
local SCHOOLS = { [1] = "Physical", [2] = "Holy", [4] = "Fire", [8] = "Nature", [16] = "Frost", [32] = "Shadow", [64] = "Arcane" }
local function School(mask)
    if SCHOOLS[mask] then return SCHOOLS[mask] end
    return C_Spell and C_Spell.GetSchoolString and Plain(C_Spell.GetSchoolString(mask)) or nil
end

local function List(words, most)
    table.sort(words)
    local more = #words - most
    if more > 0 then
        for i = #words, most + 1, -1 do words[i] = nil end
        words[#words + 1] = more .. " more"
    end
    return table.concat(words, ", ")
end

local LINES = {}

function LINES.abilities(_, name)
    local s = name and Seen(name)
    local words, had = {}, {}
    for id in pairs(s and s.spells or {}) do
        local n = C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id))
        if n and n ~= "" and not had[n] then had[n] = true; words[#words + 1] = n end
    end
    if #words > 0 then return "Seen using", List(words, 8) end
end

function LINES.armor(unit)
    if not UnitArmor then return end
    local _, armor = UnitArmor(unit)
    armor = Plain(armor)
    if type(armor) ~= "number" or armor <= 0 then return end
    local C, level = C_PaperDollInfo, Plain(UnitLevel("player"))
    local less = C and C.GetArmorEffectiveness and level and Plain(C.GetArmorEffectiveness(armor, level))
    return "Armor", less and ("%d (your hits do %.0f%% less)"):format(armor, less * 100) or tostring(armor)
end

function LINES.resist(unit)
    if not UnitResistance then return end
    local words = {}
    for i = 1, 6 do
        local _, total = UnitResistance(unit, i)
        total = Plain(total)
        if type(total) == "number" and total > 0 then words[#words + 1] = SCHOOLS[2 ^ i] .. " " .. total end
    end
    if #words > 0 then return "Resists", List(words, 6) end
end

function LINES.immune(_, name)
    local s = name and Seen(name)
    local words = {}
    for mask, i in pairs(s and s.immune or {}) do
        if i.times >= ENOUGH then words[#words + 1] = School(mask) end
    end
    if #words > 0 then return "Seen immune to", List(words, 6) end
end

function LINES.family(unit)
    local H = CF.HUNTER
    local _, class = UnitClass("player")
    if class ~= "HUNTER" or not (H and H.FAMILIES) or not UnitCreatureFamily then return end
    local family = Plain((UnitCreatureFamily(unit)))
    local learns = family and H.FAMILIES[family]
    if not learns then return end
    local words = {}
    for i, a in ipairs(learns) do words[i] = a end
    return family, "learns " .. List(words, 8)
end

local ORDER = { "abilities", "armor", "resist", "immune", "family" }

local function Unit(data)
    local guid = Plain(data.guid)
    if guid and UnitTokenFromGUID then return Plain(UnitTokenFromGUID(guid)) end
    if Plain(UnitExists("mouseover")) then return "mouseover" end
end

local function OnUnit(f, tt, data)
    if tt ~= GameTooltip then return end
    local unit = Unit(data)
    if not unit or Plain(UnitIsPlayer(unit)) ~= false or (UnitPlayerControlled and Plain(UnitPlayerControlled(unit)) ~= false) then return end
    local name = Creature(unit)
    local lines = {}
    for _, key in ipairs(ORDER) do
        if f:Opt(key) then
            local left, right = LINES[key](unit, name)
            if left then lines[#lines + 1] = { left, right } end
        end
    end
    if #lines == 0 then return end      -- no key hint either, when there's nothing behind it
    Tips.Details(f, tt, "creature info", function(t)
        for _, l in ipairs(lines) do t:AddLine(l[1] .. ": " .. W.C("ffffff", l[2]), GREY[1], GREY[2], GREY[3], true) end
    end)
end

CF:NewFeature("ui", {
    key = "creatureInfo", label = "Creature info on tooltips", page = PAGE, group = "Tooltips",
    tip = "What's known about a creature. The game tells addons very little, so abilities and immunities are learned as you play "
        .. "while this is on, and a line only shows when there's something to say.",
    options = {
        { key = "abilities", label = "Abilities you've seen it use", default = true,
          tip = "From its casts where the game shows them, and from what hit you, read after each fight." },
        { key = "armor", label = "Armor, and how much less your hits do", default = true, tip = "Only when the game gives a number, which it seldom does." },
        { key = "resist", label = "Resistances", default = true, tip = "Only when the game gives a number, which it seldom does." },
        { key = "immune", label = "Immunities you've seen", default = true,
          tip = "After hits of that kind did nothing at three different times, so a short shield isn't mistaken for one." },
        { key = "family", label = "Pet family, for hunters", default = true, tip = "And which abilities that family can learn." },
        { key = "show", label = "Show", kind = "choice", choices = Tips.SHOW, default = "ALWAYS" },
        { key = "hint", label = "Mention the key on tooltips", default = true, when = function(f) return f:Opt("show") ~= "ALWAYS" end },
        { label = "Forget what I've seen", kind = "button", width = 170, click = function()
            W.Confirm("Forget every ability and immunity you've seen?", "Forget", function() M.db.creatures = nil end)
        end },
    },
    events = {
        UNIT_SPELLCAST_START = OnCast,
        UNIT_SPELLCAST_CHANNEL_START = OnCast,
        UNIT_SPELLCAST_SUCCEEDED = OnCast,
        UNIT_COMBAT = OnHit,
        PLAYER_REGEN_ENABLED = function(f) f:After(2, FromMeter) end,
    },
    Enable = function(f)
        if f.ready then return end
        f.ready = true
        Tips.On("Unit", function(tt, data) if f.active then OnUnit(f, tt, data) end end)
    end,
})

---------------------------------------------------------------------------
-- Dangerous creatures
---------------------------------------------------------------------------
local RANKS = {
    elite = { "elite", "Elite" }, rare = { "rare", "Rare" }, rareelite = { "rare", "Rare elite" }, worldboss = { "boss", "Boss" },
}
local AGAIN = 60      -- seconds before the same creature is called out again
local told = {}

local function Warn(rank, level, name)
    -- The client says -1 for a level too far above yours to show.
    local text = ("%s, level %s"):format(rank, level < 0 and "??" or level)
    CF.Alerts.Show({
        key = "ui.rank", text = name and (name .. ": " .. text:lower()) or text, color = { 1, 0.45, 0.25 }, seconds = 4,
        sound = CF:Feature("ui", "rankAlert"):Opt("sound") and (SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959) or nil,
    })
end

local function Look(f, unit)
    if not Plain(UnitExists(unit)) or Plain(UnitIsPlayer(unit)) ~= false then return end
    if UnitPlayerControlled and Plain(UnitPlayerControlled(unit)) ~= false then return end
    if not Plain(UnitCanAttack("player", unit)) or Plain(UnitIsDead(unit)) ~= false then return end
    if not f:Opt("instances") and Plain((IsInInstance())) then return end
    local r = RANKS[Plain(UnitClassification(unit)) or ""]
    local theirs = r and r[1] == "rare" and CF:Feature("journal", "rareAlert")
    if theirs and theirs.active then return end        -- Journal's own alert says it
    local level, mine = Plain(UnitLevel(unit)), Plain(UnitLevel("player"))
    if not r or not level or not mine or not f:Opt(r[1]) then return end
    if level >= 0 and level < mine + f:Opt("above") then return end
    local name = Creature(unit)
    -- Without a name, one alert a minute covers every creature like it.
    local id = Plain(UnitGUID(unit)) or name or (r[2] .. level)
    if told[id] and GetTime() - told[id] < AGAIN then return end
    told[id] = GetTime()
    Warn(r[2], level, name)
end

CF:NewFeature("ui", {
    key = "rankAlert", label = "Dangerous creature alert", page = PAGE, group = "Alerts",
    tip = "Tells you when what you target or point at is a rare, an elite or a boss well above your level. Move it with /cf move.",
    options = {
        { key = "above", label = "Levels above mine", kind = "stepper", min = 0, max = 10, step = 1, big = 5, default = 3 },
        { key = "elite", label = "Elites", default = true },
        { key = "rare", label = "Rares", default = true },
        { key = "boss", label = "Bosses", default = true },
        { key = "mouse", label = "When I point at one too", default = true },
        { key = "instances", label = "In dungeons and raids too", default = false },
        { key = "sound", label = "Play a sound", default = false },
        { label = "Try it", kind = "button", width = 80, click = function() Warn("Rare elite", -1, "Sample creature") end },
    },
    events = {
        PLAYER_TARGET_CHANGED = function(f) Look(f, "target") end,
        UPDATE_MOUSEOVER_UNIT = function(f) if f:Opt("mouse") then Look(f, "mouseover") end end,
        PLAYER_ENTERING_WORLD = function() told = {} end,
    },
})
