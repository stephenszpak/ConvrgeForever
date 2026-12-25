-- before: ConvrgeForeverDB = { modules = { ui = true }, qol = { features = { tooltipIDs = { on = false, item = false } } } }
-- Interface: creature info and the dangerous creature alert.
T.class = "HUNTER"
local CF = CF_NS
local post, lines = {}, {}
rawset(Enum, "TooltipDataType", { Item = 0, Spell = 1, Unit = 2, Quest = 23, UnitAura = 7 })
rawset(Enum, "DamageMeterType", { DamageTaken = 7 }); rawset(Enum, "DamageMeterSessionType", { Current = 1 })
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) post[kind] = post[kind] or {}; table.insert(post[kind], fn) end
GameTooltip.AddLine = function(_, l) lines[#lines + 1] = l end
GameTooltip.AddDoubleLine = function(_, l, r) lines[#lines + 1] = l .. " " .. r end

-- One creature, whichever way it's looked at
local c = { name = "Murk", guid = "Creature-0-1-2-3-7-1", level = 60, class = "normal", armor = 0, family = "Cat" }
local function Mob(u) return c and (u == "target" or u == "mouseover" or u == "nameplate1") end
local plain = { UnitName = UnitName, UnitGUID = UnitGUID, UnitLevel = UnitLevel }
UnitExists = function(u) return Mob(u) and true or u == "player" end
UnitIsPlayer = function(u) return Mob(u) and (c.player or false) or u == "player" end
UnitPlayerControlled = function(u) return Mob(u) and (c.pet or false) or u == "player" end
UnitCanAttack = function() return not c.friend end
UnitIsDead = function() return c.dead or false end
UnitName = function(u) if Mob(u) then return c.name end return plain.UnitName(u) end
UnitGUID = function(u) if Mob(u) then return c.guid end return plain.UnitGUID(u) end
UnitLevel = function(u) if Mob(u) then return c.level end return 60 end
UnitClassification = function() return c.class end
UnitCreatureFamily = function() return c.family end
UnitTokenFromGUID = function(g) return c and g == c.guid and "nameplate1" or nil end
UnitArmor = function() return c.armor, c.armor, c.armor, 0 end
UnitResistance = function(_, i) local n = i == 2 and c.fire or 0; return n, n, n, 0 end
C_PaperDollInfo = { GetArmorEffectiveness = function(a, level) return a / (a + 400 + 85 * level) end }

T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false)
local function Tip()
    local fn = GameTooltip:GetScript("OnTooltipCleared")
    if fn then fn(GameTooltip) end
    lines = {}
    GameTooltip:Show()
    for _, f in ipairs(post[2] or {}) do f(GameTooltip, { guid = c.guid }) end
    return (table.concat(lines, "\n"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end
local function Is(got, want) assert(got == want, tostring(got) .. "  instead of  " .. want) end

-- Taken over while off: the options move, nothing starts
local ids = CF:Feature("ui", "tooltipIDs")
assert(not ids.active and not ids:Opt("item") and not CF.db.qol.features.tooltipIDs)

local f = CF:Feature("ui", "creatureInfo")
T.fire("UNIT_SPELLCAST_START", "target", "x", 133)
assert(not CF.db.ui.creatures, "nothing is learned while it's off")
f:Set(true)
f:SetOpt("family", false)
Is(Tip(), "")

-- Abilities
T.fire("UNIT_SPELLCAST_START", "target", "x", 133); T.fire("UNIT_SPELLCAST_SUCCEEDED", "nameplate1", "x", 133)
T.fire("UNIT_SPELLCAST_CHANNEL_START", "target", "x", 10)
T.fire("UNIT_SPELLCAST_START", "target", "x", SECRET); T.fire("UNIT_SPELLCAST_START", "player", "x", 99)
Is(Tip(), "Seen using: Spell 10, Spell 133")
c.name = SECRET; T.fire("UNIT_SPELLCAST_START", "target", "x", 200); Is(Tip(), ""); c.name = "Murk"
c.friend = true; T.fire("UNIT_SPELLCAST_START", "target", "x", 200); c.friend = nil
c.pet = true; T.fire("UNIT_SPELLCAST_START", "target", "x", 200); Is(Tip(), ""); c.pet = nil
Is(Tip(), "Seen using: Spell 10, Spell 133")
-- What hit you, after the fight
local asked = 0
local function Hit(id, name, mob) return { spellID = id, combatSpellDetails = { unitName = name, isMob = mob, isPet = false } } end
C_DamageMeter = {
    GetCombatSessionFromType = function() asked = asked + 1; return { combatSources = { { sourceGUID = "Player-1" }, { sourceGUID = SECRET } } } end,
    GetCombatSessionSourceFromType = function() return { combatSpells = { Hit(300, "Murk", true), Hit(6603, "Murk", true), Hit(400, "Someone", false), Hit(500, SECRET, true) } } end,
}
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.run(3); assert(asked == 0)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(3); assert(asked == 1)
Is(Tip(), "Seen using: Spell 10, Spell 133, Spell 300")
assert(not CF.db.ui.creatures.Someone)
T.restricted = 0; T.fire("PLAYER_REGEN_ENABLED"); T.run(3); assert(asked == 1, "not while values are hidden"); T.restricted = nil
f:SetOpt("abilities", false)

-- Immunities need three sightings over time
local now = 5000
GetServerTime = function() return now end
for i = 1, 5 do T.fire("UNIT_COMBAT", "target", "IMMUNE", "", SECRET, 4) end
now = now + 100; T.fire("UNIT_COMBAT", "target", "IMMUNE", "", SECRET, 4)
T.fire("UNIT_COMBAT", "target", "WOUND", "", SECRET, 16); T.fire("UNIT_COMBAT", "target", SECRET, "", SECRET, SECRET)
Is(Tip(), "")
now = now + 100; T.fire("UNIT_COMBAT", "target", "IMMUNE", "", SECRET, 4)
Is(Tip(), "Seen immune to: Fire")
f:SetOpt("immune", false)

-- Armor and resistances, when the client gives them
c.armor, c.fire = 5500, 40
Is(Tip(), "Armor: 5500 (your hits do 50% less)\nResists: Fire 40")
c.armor, c.fire = SECRET, SECRET; Is(Tip(), "")
c.armor, c.fire = 0, 0

-- Pet family, for hunters
f:SetOpt("family", true)
Is(Tip(), "Cat: learns Bite, Claw, Dash, Prowl")
c.family = "Imp"; Is(Tip(), ""); c.family = SECRET; Is(Tip(), ""); c.family = "Cat"
c.player = true; Is(Tip(), ""); c.player = nil

-- Only with a key held
f:SetOpt("show", "ALT")
Is(Tip(), "Hold Alt for creature info")
T.alt = true; T.fire("MODIFIER_STATE_CHANGED", "LALT", 1); assert(#lines == 2); T.alt = nil
f:SetOpt("hint", false); Is(Tip(), "")
f:Set(false); f:SetOpt("show", "ALWAYS"); Is(Tip(), "")

-- Alert
local a = CF:Feature("ui", "rankAlert")
local shown = {}
CF.Alerts.Show = function(x) shown[#shown + 1] = x.text end
local function Target(class, level)
    c.class, c.level, c.guid = class, level, "Creature-0-1-2-3-7-" .. #shown .. tostring(class ~= SECRET and class) .. tostring(level ~= SECRET and level)
    T.fire("PLAYER_TARGET_CHANGED")
    return table.remove(shown)
end
assert(not Target("elite", 63))
a:Set(true)
T.fire("PLAYER_TARGET_CHANGED"); Is(table.remove(shown), "Murk: elite, level 63")
T.fire("PLAYER_TARGET_CHANGED"); T.fire("UPDATE_MOUSEOVER_UNIT"); assert(#shown == 0, "once a minute")
assert(not Target("elite", 62) and not Target("normal", 66))
Is(Target("worldboss", -1), "Murk: boss, level ??")
c.name = SECRET; Is(Target("rareelite", 64), "Rare elite, level 64"); c.name = "Murk"
a:SetOpt("rare", false); assert(not Target("rare", 65)); assert(not Target(SECRET, 66) and not Target("elite", SECRET))
c.dead = true; assert(not Target("elite", 67)); c.dead = nil
c.friend = true; assert(not Target("elite", 68)); c.friend = nil
IsInInstance = function() return true, "party" end
assert(not Target("elite", 69)); a:SetOpt("instances", true); assert(Target("elite", 70))
c.guid = "Creature-new"; T.fire("UPDATE_MOUSEOVER_UNIT"); assert(#shown == 1)
c.guid = "Creature-newer"; a:SetOpt("mouse", false); T.fire("UPDATE_MOUSEOVER_UNIT"); assert(#shown == 1)
c.guid = SECRET; T.fire("PLAYER_TARGET_CHANGED"); assert(#shown == 2)
shown = {}; a:Set(false); assert(not Target("elite", 71))
CF.Open("ui", "creatures"); T.run(0.2)
