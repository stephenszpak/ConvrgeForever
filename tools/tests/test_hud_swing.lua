-- before: ConvrgeForeverDB = { modules = { hud = true } }; T.class = "WARRIOR"
-- The swing timer: bars from the game's own swing event, haste, parries, queued attacks,
-- marks, the target's swings, and the game's timer put back.
local CF = CF_NS
local S = CF.HUD.Swing
local function Get(key) return assert(CF:Feature("hud", key), key) end
local function Near(a, b, what) assert(math.abs(a - b) < 0.02, ("%s: %s, not %s"):format(what, tostring(a), tostring(b))) end
local cvars, speeds, near = { showSwingTimer = "1" }, { 3, 2, 2.8 }, true
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) cvars[k] = v end
UnitAttackSpeed = function(u) if u == "target" then return T.foeSpeed end return unpack(speeds) end
C_SwingTimer = { IsTargetWithinSwingRange = function() return near end }
GetNetStats = function() return 0, 0, 20, 100 end
Enum.PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 }
local MAIN, OFF, RANGED = 0, 1, 2
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD")

local f = Get("swing")
T.fire("PLAYER_SWING", 3, MAIN)
assert(not S.rows, "nothing until it's switched on")
f:Set(true)
local main, off, ranged = unpack(S.rows)
assert(cvars.showSwingTimer == "0" and CF.db.hud.cvars.swing.showSwingTimer == "1", "the game's timer")
local box = main.bar:GetParent()
assert(not box:IsShown() and not box:GetScript("OnUpdate"), "idle")

T.fire("PLAYER_SWING", 3, MAIN)
assert(main.bar:IsShown() and not off.bar:IsShown() and not ranged.bar:IsShown())
T.run(1.5)
Near(main.bar.sb._value, 0.5, "half way"); assert(main.bar.value._text == "1.5", main.bar.value._text)
f:SetOpt("deplete", true); T.run(0.75)
Near(main.bar.sb._value, 0.25, "emptying"); f:SetOpt("deplete", false)
T.run(0.8)
assert(not box:GetScript("OnUpdate") and box:IsShown(), "waits a moment for the next swing")
T.run(2)
assert(not box:IsShown(), "gone")

-- Hidden, missing and silly values start nothing
T.fire("PLAYER_SWING", SECRET, MAIN); T.fire("PLAYER_SWING", 3, SECRET); T.fire("PLAYER_SWING"); T.fire("PLAYER_SWING", 0, MAIN)
assert(not box:IsShown())

-- Which bars
f:SetOpt("show", "always")
assert(main.bar:IsShown() and off.bar:IsShown() and not ranged.bar:IsShown(), "a warrior's bow only while it shoots")
speeds = { 3, nil, 2.8 }; T.fire("UNIT_INVENTORY_CHANGED", "player")
assert(not off.bar:IsShown(), "no off hand")
f:SetOpt("show", "combat"); assert(not box:IsShown())
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(main.bar:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not main.bar:IsShown())
f:SetOpt("show", "swinging")

-- Haste in mid-swing, when the speeds can be read
speeds = { 3, 0, 0 }; T.fire("UNIT_ATTACK_SPEED", "player")
T.fire("PLAYER_SWING", 3, MAIN); T.run(1)
speeds = { 1.5, 0, 0 }; T.fire("UNIT_ATTACK_SPEED", "player")
Near(main.finish - T.now, 1, "half of the two seconds left")
speeds = { SECRET, SECRET, SECRET }; T.fire("UNIT_ATTACK_SPEED", "player")
Near(main.finish - T.now, 1, "hidden: left alone")
speeds = { 2.6, 0, 0 }; T.fire("WEAPON_SLOT_CHANGED")
Near(main.finish - T.now, 2.6, "a new weapon starts over")
T.run(5)

-- Too far away: faded, but not when the game can't tell
f:SetOpt("show", "always"); near = false; T.run(0.5)
Near(main.bar:GetAlpha(), 0.4, "far"); near = nil; T.run(0.5); Near(main.bar:GetAlpha(), 1, "unknown")
near = SECRET; T.run(0.5); Near(main.bar:GetAlpha(), 1, "hidden"); near = true
f:SetOpt("show", "swinging")

-- A parry: 40% of the speed off, never below 20%
T.fire("PLAYER_SWING", 2, MAIN); T.fire("UNIT_COMBAT", "player", "PARRY", "", SECRET, 1)
Near(main.finish - T.now, 1.2, "parried"); T.fire("UNIT_COMBAT", "player", "PARRY", "", SECRET, 1); Near(main.finish - T.now, 0.4, "twice")
T.fire("UNIT_COMBAT", "player", "WOUND", "", SECRET, 1); Near(main.finish - T.now, 0.4, "a hit isn't a parry")
T.run(0.5); T.fire("PLAYER_SWING", 2, MAIN)
assert(S.Votes() == 1, "the swing came sooner")
for _ = 1, 3 do T.fire("UNIT_COMBAT", "player", "PARRY"); T.run(2); T.fire("PLAYER_SWING", 2, MAIN) end
assert(S.Votes() == -2, S.Votes())
T.fire("UNIT_COMBAT", "player", "PARRY"); Near(main.finish - T.now, 2, "dropped when swings don't follow it")
T.run(5)

-- Queued attacks
local queue, queued = Get("swingQueue"), nil
C_Spell.IsCurrentSpell = function(name) return name == queued end
queue:Set(true)
queued = "Spell 845"; T.fire("CURRENT_SPELL_CAST_CHANGED")
assert(S.queued and main.bar.label._text == "Spell 845" and off.bar.label._text == "Off")
queued = nil; T.fire("PLAYER_SWING", 2, MAIN)
assert(not S.queued and main.bar.label._text == "Main")
queued = "Spell 78"; T.fire("CURRENT_SPELL_CAST_CHANGED"); queue:Set(false)
assert(not S.queued and main.bar.label._text == "Main")
assert(not CF:Feature("hud", "swingSeal") and not CF:Feature("hud", "autoShot"), "only the classes that have them")

-- The end window: 400 ms and 100 ms of latency on a 2 second swing, and casts
T.run(5); f:SetOpt("width", 202)
Get("swingEnd"):Set(true)
assert(not main.window:IsShown())
T.fire("PLAYER_SWING", 2, MAIN)
assert(main.window:IsShown()); Near(main.window._w, 50, "window"); Near(main.window._points[1][4], 150, "at the end")
f:SetOpt("deplete", true); Near(main.window._points[1][4], 0, "where it empties"); f:SetOpt("deplete", false)
local clip, ends = Get("castClip"), nil
clip:Set(true)
UnitCastingInfo = function() if ends then return "Slam", "Slam", 1, 0, ends end end
ends = (T.now + 1) * 1000; T.fire("UNIT_SPELLCAST_START", "player")
assert(main.clip:IsShown()); Near(main.clip._points[1][4], 97, "the cast's end")
clip:SetOpt("always", false); assert(not main.clip:IsShown())
ends = (T.now + 2.5) * 1000; T.fire("UNIT_SPELLCAST_DELAYED", "player")
assert(main.clip:IsShown()); Near(main.clip._points[1][4], 197, "held at the bar's end")
ends = SECRET; T.fire("UNIT_SPELLCAST_DELAYED", "player"); assert(not main.clip:IsShown(), "hidden")
ends = nil; T.fire("UNIT_SPELLCAST_STOP", "player")
UnitCastingInfo = nil

-- The target's swings
local foe, bar = Get("targetSwing"), S.target
UnitCanAttack = function() return true end
local onMe = true
UnitIsUnit = function() return onMe end
T.foeSpeed = 2
foe:Set(true)
local b = bar.bar
assert(not b:IsShown())
local function Hit(what, school) T.fire("UNIT_COMBAT", "player", what or "WOUND", "", SECRET, school or 1) end
Hit("WOUND", 4); Hit("HEAL"); assert(not b:IsShown(), "spells and heals aren't swings")
onMe = false; Hit(); assert(not b:IsShown(), "it's on someone else")
onMe = SECRET; Hit(); assert(b:IsShown(), "can't tell: still likely"); T.run(1)
Near(b.sb._value, 1, "a second in"); assert(b.value._text == "1.0")
Hit(); Near(bar.finish - T.now, 1, "too soon to be its next swing")
T.run(1); Hit("DODGE"); Near(bar.finish - T.now, 2, "a dodge is a swing too")
T.run(1); T.fire("PLAYER_TARGET_CHANGED"); assert(not b:IsShown() and not b:GetScript("OnUpdate"))
Hit(); T.run(3); assert(not b:IsShown(), "no more swings")
foe:Set(false); Hit(); assert(not b:IsShown())

-- Moving it shows samples and cleans up after
CF.Layout.Open(); assert(ranged.bar:IsShown() and main.bar.value._text == "1.2"); CF.Layout.Close()
T.run(1); assert(not box:IsShown())

f:Set(false)
assert(cvars.showSwingTimer == "1" and not CF.db.hud.cvars, "the game's timer is back")
T.fire("PLAYER_SWING", 2, MAIN); assert(not box:IsShown())

-- EllesmereUI's swing timer
local theirs = { swingTimer = { enabled = true } }
EllesmereUI = { Lite = { GetAddon = function() return { db = { profile = theirs } } end } }
T.addons = { EllesmereUIResourceBars = true }
_ERB_Apply = function() T.applied = true end
local O = CF.Overlaps
f:Set(true); assert(O.State(O.For("hud", "swing")) == "both")
assert(O.UseOurs(O.For("hud", "swing")) and theirs.swingTimer.enabled == false and T.applied and f.active)
