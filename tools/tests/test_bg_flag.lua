-- before: ConvrgeForeverDB = { modules = { bg = true, stash = false, gold = false, gear = false, lfg = false, turnin = false, played = false, consumes = false, carrot = false } }
-- The PvP flag button: what it says, one click one /pvp, nothing protected touched in combat.
local CF = CF_NS
-- The game's own rule for when a secure button acts (SecureTemplates.lua), with a macro as its action
local ran = {}
local function Press(b, name)
    if not b:IsShown() then return end
    for _, down in ipairs({ true, false }) do
        local wants = b.clicks[name .. (down and "Down" or "Up")] or b.clicks[down and "AnyDown" or "AnyUp"]
        if wants then
            local onDown = b:GetAttribute("useOnKeyDown")
            if onDown == nil then onDown = T.keyDown end
            if down == onDown and b:GetAttribute("type") == "macro" then ran[#ran + 1] = b:GetAttribute("macrotext") end
            local post = b:GetScript("PostClick"); if post then post(b, name, down) end
        end
    end
end
local index = getmetatable(UIParent).__index
getmetatable(UIParent).__index = function(t, k)
    if k == "RegisterForClicks" then return function(self, ...) self.clicks = {}; for _, c in ipairs({ ... }) do self.clicks[c] = true end end end
    local mine = rawget(t, "_name") == "ConvrgeForeverPvPFlag" or t == (CF:Feature("bg", "pvpFlag") or {}).holder
    if mine and T.combat and (k == "Show" or k == "Hide" or k == "SetShown" or k == "SetSize" or k == "SetPoint" or k == "ClearAllPoints") then
        error(k .. " on a protected frame in combat")
    end
    return index(t, k)
end
local driver
RegisterStateDriver = function(f, _, v) assert(not T.combat); driver = v end
UnregisterStateDriver = function() assert(not T.combat); driver = nil end
local lines = {}
GameTooltip.SetText = function(_, t) lines = { t } end
GameTooltip.AddLine = function(_, t) lines[#lines + 1] = t end
local function Tip(b) b:GetScript("OnEnter")(b); return table.concat(lines, "\n") end

T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(1)
local f = CF:Feature("bg", "pvpFlag")
assert(not f.active and not f.holder, "off makes nothing")

-- The client without any of the functions: it says so rather than guess
UnitIsPVP, UnitIsPVPFreeForAll, GetPVPDesired, IsPVPTimerRunning, GetPVPTimer = nil, nil, nil, nil, nil
f:Set(true); T.run(1)
assert(f.active and not f.failed and f.face.said == "?")
assert(Tip(f.button):find("unknown"))

local on, desired, ms = false, false, 301000
UnitIsPVP = function(u) assert(u == "player"); return on end
GetPVPDesired = function() return desired end
IsPVPTimerRunning = function() return ms <= 300000 end
GetPVPTimer = function() return ms end
C_PvP = C_PvP or {}
local zone
C_PvP.GetZonePVPInfo = function() return zone end
T.fire("UNIT_FACTION", "player")
assert(f.face.said == "Off" and f.button:IsShown() and Tip(f.button):find("turn PvP on"))
T.fire("UNIT_FACTION", SECRET); T.fire("UNIT_FACTION", "party1")

-- One click, one /pvp, whatever the player's setting for keys is
for _, down in ipairs({ true, false }) do
    T.keyDown, ran = down, {}
    Press(f.button, "LeftButton")
    assert(#ran == 1 and ran[1] == "/pvp", #ran)
    Press(f.button, "RightButton"); assert(#ran == 1)
end

on, desired = true, true; T.run(1)      -- read again a moment after the click, without an event
assert(f.face.said == "On" and Tip(f.button):find("You turned this on") and Tip(f.button):find("turn PvP off"))
-- Kept on by the place or the ruleset
desired = false; T.fire("PVP_TIMER_UPDATE", "player")
assert(f.face.said == "On" and Tip(f.button):find("recent actions flagged you"))
-- Counting down, by the second
ms = 272000; T.fire("PVP_TIMER_UPDATE", "player")
assert(f.face.said == "4:32", f.face.said)
T.run(12); assert(f.face.said == "4:20", f.face.said)
assert(Tip(f.button):find("4:20") and Tip(f.button):find("keep PvP on"))
on, ms = false, 301000; T.fire("UNIT_FACTION", "player")
assert(f.face.said == "Off" and not f.ticker, "no ticking without a time")
zone = "sanctuary"; assert(Tip(f.button):find("Sanctuary")); zone = nil

-- Hidden while not flagged. Flagged in combat: it shows, and its button follows after
f:SetOpt("hideOff", true)
assert(not f.button:IsShown() and not f.face:IsShown())
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
on = true; T.fire("UNIT_FACTION", "player")
assert(f.face:IsShown() and not f.button:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(f.button:IsShown())
-- The other way round: never a button nobody sees
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
on = false; T.fire("UNIT_FACTION", "player")
assert(f.button:IsShown() and f.face:IsShown())
f:SetOpt("size", 50)                     -- waits too
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(not f.button:IsShown() and not f.face:IsShown() and f.holder:GetWidth() == 50)
f:SetOpt("hideOff", false)

-- Away in combat: the game hides the button itself
f:SetOpt("hideCombat", true); assert(driver == "[combat] hide; show")
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true; assert(not f.face:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(f.face:IsShown())
f:SetOpt("hideCombat", false); assert(not driver)

-- Places
local kind = "party"
IsInInstance = function() return kind ~= "none", kind end
T.fire("PLAYER_ENTERING_WORLD"); assert(not f.button:IsShown() and not f.face:IsShown())
kind = "pvp"; T.fire("PLAYER_ENTERING_WORLD"); assert(not f.button:IsShown())
f:SetOpt("hideBattlegrounds", false); assert(f.button:IsShown())
kind = "none"; T.fire("PLAYER_ENTERING_WORLD"); assert(f.button:IsShown())
UnitIsPVPFreeForAll = function() return true end
T.fire("ZONE_CHANGED"); assert(f.face.said == "On" and Tip(f.button):find("You can be attacked"))

-- Switched off in combat it goes after the fight, and switched on in combat it comes after it
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
f:Set(false); f:Set(true); f:Set(false)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(not f.button:IsShown() and not f.face:IsShown()); T.run(3)
assert(#CF.log == 0, CF.log[1] and CF.log[1].text)
