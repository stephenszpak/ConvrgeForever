-- before: ConvrgeForeverDB = { modules = { hud = true } }; EllesmereUI = { GetCrosshairValue = function() return EUI_CROSS end }; _ECL_AceDB = { profile = { gcd = { enabled = true } } }
-- Cooldown at the cursor, mouse ring, crosshair and keeping the cursor in the window.
local CF = CF_NS
local M = CF.modules.hud
local cvars, calls = { ClipCursor = "0" }, 0
function GetCVar(k) return cvars[k] end
function SetCVar(k, v) cvars[k] = v end
function UnitCastingInfo() end
function UnitChannelInfo() end
local info
C_Spell.GetSpellCooldown = function() return info end
-- A timer whose numbers are hidden
local timer = { IsZero = function() return SECRET end, GetRemainingDuration = function() return SECRET end,
    EvaluateRemainingDuration = function() return SECRET end }
C_Spell.GetSpellCooldownDuration = function() return timer end
C_CurveUtil = { CreateCurve = function() return CreateFrame("Frame") end }

-- Finds what a feature drew: the frame made while it was switched on.
local function New(fn)
    local n = #T.frames
    fn()
    local t = {}
    for i = n + 1, #T.frames do t[#t + 1] = T.frames[i] end
    return t
end
T.fire("PLAYER_LOGIN"); T.run(1)
T.x, T.y = 500, 400

-- Cooldown at the cursor
local f = CF:Feature("hud", "cooldownCursor")
info = { startTime = T.now, duration = 30, isActive = true, isEnabled = true }
assert(#New(function() T.fire("UNIT_SPELLCAST_FAILED", "player", "x", 100) end) == 0, "off")
f:Set(true)
info = { startTime = T.now, duration = 1.5, isActive = true, isEnabled = true }
assert(#New(function() T.fire("UNIT_SPELLCAST_FAILED", "player", "x", 100) end) == 0, "the global cooldown isn't one")
info = { startTime = 0, duration = 0, isActive = false, isEnabled = true }
assert(#New(function() T.fire("UNIT_SPELLCAST_FAILED", "player", "x", 100) end) == 0, "ready: failed for another reason")
info = { startTime = T.now, duration = 30, isActive = true, isEnabled = true }
assert(#New(function() T.fire("UNIT_SPELLCAST_FAILED", "party1", "x", 100) end) == 0, "someone else's")
local cd = New(function() T.fire("UNIT_SPELLCAST_FAILED", "player", "x", 100) end)[1]
T.run(0.5)
assert(cd:IsShown() and cd.text:GetText() == "29" and cd:GetAlpha() == 1, cd.text:GetText())
local _, _, _, x, y = cd:GetPoint(1)
assert(x == 500 and y == 434)
T.run(2); assert(not cd:IsShown(), "gone after a moment")
-- Hidden: handed over, never looked at.
info = { startTime = SECRET, duration = SECRET, isActive = true, isEnabled = true }
cd.text.SetFormattedText = function(_, fmt, v) assert(fmt == "%.1f" and v == SECRET); calls = calls + 1 end
T.fire("UNIT_SPELLCAST_FAILED", "player", "x", 100); T.run(0.5)
assert(cd:IsShown() and calls > 0 and cd:GetAlpha() == SECRET)
f:Set(false); assert(not cd:IsShown())

-- Mouse ring
f = CF:Feature("hud", "mouseRing")
local ring = New(function() f:Set(true) end)[1]
assert(ring:IsShown())
T.run(0.5)
info = { startTime = T.now, duration = 1.5, isActive = true }
local set
ring.gcd.SetCooldown = function(_, a, b) set = { a, b } end
ring.gcd.SetCooldownFromDurationObject = function(_, t) set = t end
T.fire("SPELL_UPDATE_COOLDOWN"); assert(set[2] == 1.5)
info = { startTime = SECRET, duration = SECRET, isActive = true }
T.fire("SPELL_UPDATE_COOLDOWN"); assert(set == timer)
local cast
ring.cast.SetCooldown = function(_, a, b) cast = { a, b } end
ring.cast.Clear = function() cast = nil end
UnitCastingInfo = function() return "Bolt", "Bolt", 1, 10000, 12500 end
T.fire("UNIT_SPELLCAST_START", "player"); assert(cast[1] == 10 and cast[2] == 2.5)
UnitCastingInfo = function() return SECRET, SECRET, SECRET, SECRET, SECRET end
T.fire("UNIT_SPELLCAST_START", "player"); assert(not cast)
UnitCastingInfo = function() end
f:SetOpt("trail", true)
T.x = 700; T.run(0.25); assert(ring.dots[1]:IsShown())
T.run(1); assert(not ring.dots[1]:IsShown(), "faded")
function IsMouselooking() return true end
T.run(0.25); assert(ring:GetAlpha() == 0)
IsMouselooking = nil
f:SetOpt("combat", true); assert(not ring:IsShown())
T.fire("PLAYER_REGEN_DISABLED"); assert(ring:IsShown())
T.fire("PLAYER_REGEN_ENABLED"); assert(not ring:IsShown())
f:SetOpt("combat", false); f:Set(false); assert(not ring:IsShown())

-- Crosshair (a shaman: Stormstrike)
f = CF:Feature("hud", "crosshair")
local cross = New(function() f:Set(true) end)[1]
assert(cross:IsShown() and cross.top.line:IsShown() and not cross.dot:IsShown())
f:SetOpt("top", false); assert(not cross.top.line:IsShown() and not cross.top.edge:IsShown())
local near = true
local asked
C_Spell.IsSpellInRange = function(s) calls = calls + 1; asked = s; return near end
UnitExists = function(u) return u == "target" end
UnitCanAttack = function() return true end
local color
cross.dot.SetColorTexture = function(_, r, g, b) color = { r, g, b } end
f:SetOpt("recolor", true)
T.fire("PLAYER_TARGET_CHANGED"); assert(asked == "Spell 17364")
near = false; T.run(0.5); assert(color[1] == 1 and color[2] == 0.2)
near = nil; T.run(0.5); assert(color[2] ~= 0.2, "not known isn't out of reach")
calls = 0; T.run(2); assert(calls == 0, "stops asking")
f:SetOpt("spell", "Lightning Bolt"); near = true; T.fire("PLAYER_TARGET_CHANGED"); assert(asked == "Lightning Bolt")
f:SetOpt("onlyFar", true); assert(not cross:IsShown())
near = false; T.run(0.5); assert(cross:IsShown())
f:SetOpt("onlyFar", false)
IsMounted = function() return true end
T.fire("PLAYER_MOUNT_DISPLAY_CHANGED"); assert(not cross:IsShown())
CF.Layout.Open(); assert(cross:IsShown()); CF.Layout.Close(); assert(not cross:IsShown())
IsMounted = function() return false end
f:Set(false); T.fire("PLAYER_TARGET_CHANGED"); assert(not cross:IsShown())
calls = 0; T.run(1); assert(calls == 0)

-- The cursor stays in the window only during a fight, and what you had comes back.
f = CF:Feature("hud", "keepCursor")
T.fire("PLAYER_REGEN_DISABLED"); assert(cvars.ClipCursor == "0"); T.fire("PLAYER_REGEN_ENABLED")
f:Set(true); assert(cvars.ClipCursor == "0")
T.fire("PLAYER_REGEN_DISABLED"); assert(cvars.ClipCursor == "1" and M.db.cvars.keepCursor.ClipCursor == "0")
T.fire("PLAYER_REGEN_ENABLED"); assert(cvars.ClipCursor == "0" and not M.db.cvars.keepCursor)
T.fire("PLAYER_REGEN_DISABLED"); f:Set(false); assert(cvars.ClipCursor == "0"); T.fire("PLAYER_REGEN_ENABLED")
f:Set(true); cvars.ClipCursor = "1"
T.fire("PLAYER_REGEN_DISABLED"); T.fire("PLAYER_REGEN_ENABLED"); assert(cvars.ClipCursor == "1", "yours was already on")
M.db.cvars = { keepCursor = { ClipCursor = "0" } }     -- logged out mid-fight
T.fire("PLAYER_ENTERING_WORLD"); assert(cvars.ClipCursor == "0" and not M.db.cvars.keepCursor)

-- EllesmereUI's
local O = CF.Overlaps
T.addons = { EllesmereUIQoL = true }
local ringPair, crossPair = O.For("hud", "mouseRing"), O.For("hud", "crosshair")
assert(O.State(ringPair) == "theirs" and O.State(crossPair) == nil)
assert(O.UseOurs(ringPair) and _ECL_AceDB.profile.enabled == false and not _ECL_AceDB.profile.gcd.enabled)
EUI_CROSS = "Thin"
EllesmereUI._applyCrosshair = function() EUI_CROSS = _ECL_AceDB.profile.crosshairSize end
assert(O.State(crossPair) == "theirs" and O.UseOurs(crossPair) and O.State(crossPair) == "ours")
