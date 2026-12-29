-- before: ConvrgeForeverDB = { modules = { raid = true } }
-- The marker bar: who sees which buttons, what a click does, and what waits for the end of a fight.
local CF = CF_NS
local meta = getmetatable(UIParent)
local index = meta.__index
-- The bar and its buttons are protected: nothing about them may change in combat, but the pictures on them may.
local guard = { SetPoint = true, SetShown = true, Show = true, Hide = true, SetSize = true, ClearAllPoints = true, SetParent = true }
meta.__index = function(t, k)
    if guard[k] and T.combat and ConvrgeForeverMarkerBar and (t == ConvrgeForeverMarkerBar or rawget(t, "kind") and rawget(t, "back")) then
        error(k .. " on a protected frame in combat")
    end
    return index(t, k)
end
local driver
RegisterStateDriver = function(f, k, v) assert(not T.combat); if f == ConvrgeForeverMarkerBar then driver = v end end
UnregisterStateDriver = function(f) assert(not T.combat); if f == ConvrgeForeverMarkerBar then driver = nil end end

T.fire("PLAYER_LOGIN")
local f = CF:Feature("raid", "markerBar")
local keys = {}
for _, o in ipairs(f.options) do assert(not keys[o.key], "two options called " .. o.key); keys[o.key] = true end
assert(not CF.modules.hud.running and not f.active)
T.run(1); assert(not ConvrgeForeverMarkerBar, "off makes nothing")

-- With none of the game's functions there: on, empty, no error. Made in a fight (a reload mid-way), it waits.
T.combat = true; f:Set(true); T.run(1); assert(not ConvrgeForeverMarkerBar)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
local bar = ConvrgeForeverMarkerBar
assert(bar and not bar:IsShown() and not driver, "nothing alone")

local party, raid, leader, assist, everyone, inside, active = false, false, false, false, false, "none", {}
IsInGroup = function() return party or raid end
IsInRaid = function() return raid end
UnitIsGroupLeader = function(u) assert(u == "player"); return leader end
UnitIsGroupAssistant = function() return assist end
IsEveryoneAssistant = function() return everyone end
IsInInstance = function() return inside ~= "none", inside end
IsRaidMarkerActive = function(i) if active == SECRET then return SECRET end return active[i] or false end

local function Shown(kind)
    local n, one = 0, nil
    for _, b in ipairs(bar.buttons) do if b:IsShown() and (not kind or b.kind == kind) then n, one = n + 1, one or b end end
    return n, one
end
local function Roster() T.fire("GROUP_ROSTER_UPDATE"); T.run(0.5) end

---------------------------------------------------------------------------
-- Who may do what
---------------------------------------------------------------------------
party = true; Roster()
assert(bar:IsShown() and driver == "[group] show; hide" and Shown() == 9 and Shown("clear") == 1, "a party member marks targets; no world markers on this client")
IsRaidMarkerSystemEnabled = function() return true end
Roster(); assert(Shown() == 10 and Shown("clearWorld") == 1)
leader = true; T.fire("PARTY_LEADER_CHANGED"); T.run(0.5); assert(Shown() == 12 and Shown("ready") == 1 and Shown("pull") == 1)
raid, leader = true, false; Roster(); assert(not bar:IsShown() and not driver, "a raid member may do nothing")
everyone = true; Roster(); assert(Shown() == 10 and bar:IsShown(), "everyone is assistant: markers")
everyone, assist = false, true; Roster(); assert(Shown() == 12)
inside = "raid"; f:SetOpt("raids", false); assert(not bar:IsShown()); f:SetOpt("raids", true); assert(bar:IsShown())
inside = "none"; f:SetOpt("world", false); assert(not bar:IsShown()); f:SetOpt("world", true); assert(Shown() == 12)     -- the place
f:SetOpt("ground", false); assert(Shown() == 11 and Shown("clearWorld") == 0); f:SetOpt("ground", true)                   -- the markers
inside = "raid"
UnitIsGroupAssistant = function() return SECRET end; Roster(); assert(not bar:IsShown(), "hidden is not a yes")
UnitIsGroupAssistant = function() return assist end; Roster(); assert(bar:IsShown())

---------------------------------------------------------------------------
-- What a click does
---------------------------------------------------------------------------
local function A(b, k) return b:GetAttribute(k) end
local _, skull = Shown("target")
assert(skull.mark == 8 and A(skull, "type1") == "raidtarget" and A(skull, "marker1") == 8 and A(skull, "action1") == "toggle" and A(skull, "unit1") == "target")
assert(A(skull, "type2") == "worldmarker" and A(skull, "marker2") == 8 and not A(skull, "unit2") and not A(skull, "unit"), "the ground needs no target")
local world = {}
for _, b in ipairs(bar.buttons) do
    assert(A(b, "useOnKeyDown") == false, "one click is one press")
    if b.kind == "target" then world[A(b, "marker1")] = A(b, "marker2") end
end
assert(table.concat(world, " ") == "5 6 3 2 7 1 4 8", table.concat(world, " "))
local _, clear = Shown("clear")
assert(A(clear, "action1") == "clear" and A(clear, "unit1") == "target" and A(clear, "action2") == "clear-all" and not A(clear, "unit2"))
local _, sweep = Shown("clearWorld")
assert(A(sweep, "type1") == "worldmarker" and A(sweep, "action1") == "clear" and A(sweep, "marker1") == nil)
local _, ready = Shown("ready"); local _, pull = Shown("pull")
assert(A(ready, "type1") == "macro" and A(ready, "macrotext1") == "/readycheck" and not A(ready, "type2"))
assert(A(pull, "macrotext1") == "/countdown 10" and A(pull, "macrotext2") == "/countdown 0")
SLASH_COUNTDOWN1 = "/anders"; f:SetOpt("seconds", 15); assert(A(pull, "macrotext1") == "/anders 15" and pull.text:GetText() == "15")

-- World markers in a row of their own: every button does one thing
f:SetOpt("split", true)
assert(Shown() == 20 and Shown("world") == 8 and Shown("clearWorld") == 1 and not A(skull, "type2") and not A(skull, "marker2"))
local _, ground = Shown("world"); assert(A(ground, "type1") == "worldmarker" and A(ground, "marker1") == 8)
f:SetOpt("split", false); f:SetOpt("target", false)
assert(Shown() == 11 and A(skull, "type1") == "worldmarker" and not A(skull, "unit1") and not A(skull, "type2"))
f:SetOpt("target", true)

-- Rows and size
f:SetOpt("size", 20); f:SetOpt("gap", 2); f:SetOpt("perRow", 5); assert(bar:GetWidth() == 108 and bar:GetHeight() == 64)
f:SetOpt("direction", "DOWN"); assert(bar:GetWidth() == 64 and bar:GetHeight() == 108)

---------------------------------------------------------------------------
-- What's hidden is only drawn, or left out
---------------------------------------------------------------------------
local cell
getmetatable(UIParent).__index = (function(old) return function(t, k)
    if k == "SetSpriteSheetCell" then return function(_, i) if i == nil then error("no cell") end cell = i end end
    return old(t, k)
end end)(meta.__index)
GetRaidTargetIndex = function() return SECRET end
T.fire("PLAYER_TARGET_CHANGED"); assert(clear.on:IsShown() and cell == SECRET)
GetRaidTargetIndex = function() return nil end; T.fire("RAID_TARGET_UPDATE"); assert(not clear.on:IsShown())
active = { [8] = true }; T.run(1.5); assert(skull.dot:IsShown())
active = SECRET; T.run(1.5); assert(not skull.dot:IsShown(), "not known: no dot")

---------------------------------------------------------------------------
-- In a fight
---------------------------------------------------------------------------
T.combat = true
assist = false; Roster(); f:SetOpt("size", 40)
assert(bar:IsShown() and Shown() == 12 and skull.back:GetAlpha() < 1 and skull.refused and skull:GetWidth() == 20, "dimmed now, gone later")
assist = true; Roster(); assert(skull.back:GetAlpha() == 1 and not skull.refused)
raid, party, assist = false, false, false; Roster()
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(0.5); assert(not bar:IsShown() and not driver, "the group is gone")
assert(not f.ticker, "and nothing is asked")

-- The editor shows all of it, also alone
CF.Layout.Open(); assert(bar:IsShown() and Shown() == 12 and not driver and skull.back:GetAlpha() == 1); CF.Layout.Close(); assert(not bar:IsShown())
-- Tooltips
party = true; Roster()
local lines = {}
GameTooltip.AddLine = function(_, t) lines[#lines + 1] = t end
skull._scripts.OnEnter(skull); assert(#lines == 2)
f:SetOpt("tips", false); skull._scripts.OnEnter(skull); assert(#lines == 2)

-- Off, also in a fight
T.combat = true; f:Set(false); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not bar:IsShown() and not driver)
