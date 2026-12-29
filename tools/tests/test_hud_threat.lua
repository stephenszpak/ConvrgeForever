-- before: ConvrgeForeverDB = { modules = { hud = true } }
-- Threat meter: order, room left, hidden values, pets, the quiet timer; and the warning sound.
local CF = CF_NS
local meta = getmetatable(UIParent)
local index = meta.__index
meta.__index = function(t, k)       -- the real one takes hidden values
    if k == "SetFormattedText" then
        return function(self, f, ...) self:SetText((...) == SECRET and SECRET or f:format(...)) end
    end
    return index(t, k)
end
local threat, group, asked = {}, true, 0
local NAMES = { player = "Tester", party1 = "Bram", party2 = "Cora", partypet2 = "Rex", target = "Ragnaros", focus = "Golemagg" }
UnitExists = function(u) return NAMES[u] ~= nil end
UnitName = function(u) return NAMES[u] end
UnitClass = function(u) return "Warrior", "WARRIOR", 1 end
UnitCanAttack = function(_, u) return u == "target" or u == "focus" end
UnitIsUnit = function(a, b) return a == b end
IsInGroup = function() return group end
UnitDetailedThreatSituation = function(u, mob)
    asked = asked + 1
    local t = threat[u]
    if mob == "target" and t then return unpack(t) end
end
threat.player = { false, 0, 50, 55, 550000 }
threat.party1 = { true, 3, 100, 100, 1000000 }
threat.partypet2 = { false, 0, 20, 22, 220000 }

T.fire("PLAYER_LOGIN")
local f, snd = CF:Feature("hud", "threat"), CF:Feature("hud", "threatSound")
T.fire("PLAYER_TARGET_CHANGED"); T.run(1)
assert(asked == 0 and not f.active, "off does nothing")
f:Set(true); T.run(0.5)
local m, foc = f.meters[1], f.meters[2]
assert(m.panel:IsShown() and m.count == 3 and foc.count == 0)
local function Row(i) return m.rows[i].label:GetText(), m.rows[i].value:GetText() end
local a, b = Row(1); assert(a == "Bram" and b == "100%", b)
a, b = Row(2); assert(a == "Tester" and b == "50%" and m.rows[2].mark:IsShown())
assert(Row(3) == "Rex" and m.title:GetText() == "Ragnaros")
assert(m.status:GetText() == "Threat to spare: 50% (5.5k)", m.status:GetText())
assert(m.line:IsShown() and math.abs(m.rows[1].sb:GetValue() - 100 / 110) < 0.001, "the scale reaches the pull line")
f:SetOpt("percent", "tank"); f:SetOpt("amount", true)
a, b = Row(2); assert(b == "5.5k  55%", b)
f:SetOpt("rank", true); assert(Row(2) == "2. Tester")
f:SetOpt("rank", false); f:SetOpt("pets", false); assert(m.count == 2)
f:SetOpt("pets", true); f:SetOpt("percent", "pull"); f:SetOpt("amount", false)

-- You're always in it
f:SetOpt("max", 1); assert(m.count == 1 and Row(1) == "Tester")
f:SetOpt("max", 8)

-- You have it, and someone is close
threat.player = { true, 3, 100, 100, 1000000 }; threat.party1 = { false, 1, 95, 104, 1040000 }
T.run(0.5); assert(m.status:GetText() == "You have aggro, next at 95%", m.status:GetText())

-- Hidden: group order, bars still filled, no numbers read
threat.player = { SECRET, SECRET, SECRET, SECRET, SECRET }; threat.party1 = { SECRET, SECRET, SECRET, SECRET, SECRET }
T.combat = true; T.run(0.5)
assert(Row(1) == "Tester" and m.rows[1].sb:GetValue() == SECRET and m.rows[1].value:GetText() == SECRET)
assert(m.status:GetText():find("hidden") and not m.line:IsShown())
NAMES.party1 = SECRET; T.fire("GROUP_ROSTER_UPDATE"); T.run(0.5)
assert(m.rows[2].label:GetText() == SECRET)
NAMES.party1 = "Bram"; T.combat = false; T.fire("GROUP_ROSTER_UPDATE")

-- Nothing to show: hidden, and it stops looking until threat moves again
local was = threat; threat = {}
T.run(4); assert(not m.panel:IsShown() and not f.ticker)
local n = asked; T.run(3); assert(asked == n, "still looking")
threat = was; T.fire("UNIT_THREAT_LIST_UPDATE", "target"); T.run(0.5); assert(m.count == 3)

-- Alone, places
NAMES.party1, NAMES.party2, NAMES.partypet2, group = nil, nil, nil, false
T.fire("GROUP_ROSTER_UPDATE"); T.run(0.5); assert(m.count == 0)
f:SetOpt("solo", true); assert(m.count == 1)
f:SetOpt("world", false); assert(m.count == 0); f:SetOpt("world", true)

-- Moving it shows an example
CF.Layout.Open(); assert(m.count == 6 and Row(1) == "Bram"); CF.Layout.Close(); assert(m.count == 1)
f:Set(false); assert(not m.panel:IsShown())

-- The sound
group = true
local function Hear(scaled, tanking)
    T.sound = nil
    threat.player = scaled == SECRET and { SECRET, SECRET, SECRET, SECRET, SECRET } or { tanking or false, 0, scaled, scaled, 1000 }
    T.fire("UNIT_THREAT_LIST_UPDATE", "target"); T.run(1)
    return T.sound ~= nil
end
assert(not Hear(99), "off")
snd:Set(true)
assert(not Hear(60) and Hear(90) and not Hear(95), "once per climb")
assert(not Hear(80) and not Hear(90), "not when it only dipped a little")
T.run(5); assert(not Hear(60) and Hear(90))
assert(not Hear(SECRET) and not Hear(50) and not Hear(SECRET), "hidden never sounds")
assert(not Hear(100, true), "already has it")
UnitGroupRolesAssigned = function() return "TANK" end
T.fire("PLAYER_TARGET_CHANGED"); T.run(5); assert(not Hear(90), "a tank")
snd:SetOpt("skipTank", false); T.run(5); assert(Hear(90))
group = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(5); assert(not Hear(95), "alone")
