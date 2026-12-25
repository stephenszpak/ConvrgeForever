-- before: ConvrgeForeverDB = { modules = { qol = true }, qol = { cvars = { hideTutorials = { showTutorials = "1" } }, muted = { wolf = true } } }
-- Everyday: the interface and on-screen features.
local CF = CF_NS

-- The bits of the client these features touch.
local cvars = { showTutorials = "0", showNPETutorials = "1", ffxGlow = "1" }      -- no hideHelptips here
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) cvars[k] = v end
local muted = {}
MuteSoundFile = function(id) muted[id] = true end
UnmuteSoundFile = function(id) muted[id] = nil end
muted[569026] = true
local played = {}
PlaySound = function(id) played[#played + 1] = id end

local function Listening(name, ...)
    local f = CreateFrame("Frame", name, UIParent)
    for _, e in ipairs({ ... }) do f:RegisterEvent(e) end
    return f
end
Listening("UIErrorsFrame", "UI_ERROR_MESSAGE", "UI_INFO_MESSAGE")
local errs = {}
UIErrorsFrame.AddMessage = function(_, m) errs[#errs + 1] = m end
ERR_INV_FULL = "Inventory is full."
local KINDS = { [1] = { "ERR_INV_FULL", 11 }, [2] = { "ERR_OUT_OF_RANGE", 22 } }
GetGameMessageInfo = function(k) return unpack(KINDS[k] or {}) end
Listening("AlertFrame", "ACHIEVEMENT_EARNED", "SHOW_LOOT_TOAST", "NEW_MOUNT_ADDED")
Listening("EventToastManagerFrame", "DISPLAY_EVENT_TOASTS")
local toasts = {}
C_EventToastManager = { GetNextToastToDisplay = function() return toasts[1] end, RemoveCurrentToast = function() table.remove(toasts, 1) end }
Listening("ActionStatus", "SCREENSHOT_SUCCEEDED", "SCREENSHOT_FAILED")
Listening("ZoneTextFrame"); Listening("SubZoneTextFrame")

local function Mouse(f) f.on = true; f.IsMouseEnabled = function(s) return s.on end; f.EnableMouse = function(s, v) s.on = v end return f end
local bag = Mouse(CreateFrame("Button", nil, UIParent))
local dead = Mouse(CreateFrame("Frame", nil, UIParent)); dead.on = false
Mouse(CreateFrame("Frame", "BagsBar", UIParent)).GetChildren = function() return bag, dead end

local post = {}
rawset(Enum, "TooltipDataType", { Item = 0, Spell = 1, Unit = 2, Quest = 23, UnitAura = 7 })
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) post[kind] = fn end
local logHover
EventRegistry = { RegisterCallback = function(_, _, fn, owner) logHover = function(...) fn(owner, ...) end end }
local lines = {}
GameTooltip.AddDoubleLine = function(_, l, r) lines[#lines + 1] = l .. " " .. r end

T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)
local function F(k) return assert(CF:Feature("qol", k), k) end
local function Combat(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED") end

-- Left over from a session where they were on: put back, since they're off now.
assert(cvars.showTutorials == "1" and not next(CF.db.qol.cvars), "tutorials come back after a profile change")
assert(not muted[569026] and not next(CF.db.qol.muted), "so does a muted sound")

-- Tooltips
local tip = F("tooltipIDs")
tip:Set(true)
post[0](GameTooltip, { id = 19019 }); post[0](GameTooltip, { id = 19019 })
post[2](GameTooltip, { guid = "Creature-0-1-2-3-1234-000" })
post[2](GameTooltip, { guid = "Player-1-000" })
post[1](GameTooltip, { id = SECRET }); post[1](GameTooltip, SECRET); post[2](GameTooltip, { guid = SECRET })
logHover(nil, 77)
assert(table.concat(lines, ",") == "Item ID 19019,NPC ID 1234,Quest ID 77", table.concat(lines, ","))
GameTooltip:GetScript("OnTooltipCleared")(GameTooltip)
tip:SetOpt("item", false)
post[0](GameTooltip, { id = 19019 })
tip:Set(false)
post[2](GameTooltip, { guid = "Creature-0-1-2-3-1234-000" }); logHover(nil, 78)
assert(#lines == 3, "nothing added by an unticked kind or while off")

-- Red errors
local e = F("hideErrors")
T.fire("UI_ERROR_MESSAGE", 1, "Inventory is full.")
assert(#errs == 0 and #played == 0)
e:Set(true)
assert(not UIErrorsFrame._events.UI_ERROR_MESSAGE and UIErrorsFrame._events.UI_INFO_MESSAGE)
T.fire("UI_ERROR_MESSAGE", 1, "Inventory is full.")
T.fire("UI_ERROR_MESSAGE", 2, "Out of range."); T.fire("UI_ERROR_MESSAGE", 2, "Out of range.")
T.fire("UI_ERROR_MESSAGE", 2, SECRET); T.fire("UI_ERROR_MESSAGE", SECRET, SECRET)
assert(#errs == 1 and table.concat(played, ",") == "11,22", "one kept, each sound once: " .. table.concat(played, ","))
e:SetOpt("important", false); e:SetOpt("sounds", false)
T.run(5)
T.fire("UI_ERROR_MESSAGE", 1, "Inventory is full.")
assert(#errs == 1 and #played == 2)
e:Set(false)
assert(UIErrorsFrame._events.UI_ERROR_MESSAGE)

-- Alert pop-ups
local a = F("hideAlerts")
a:Set(true)
assert(not next(AlertFrame._events))
a:SetOpt("keepAchievements", true)
assert(AlertFrame._events.ACHIEVEMENT_EARNED and not AlertFrame._events.SHOW_LOOT_TOAST)
a:Set(false)
assert(AlertFrame._events.SHOW_LOOT_TOAST and AlertFrame._events.NEW_MOUNT_ADDED)
assert(not AlertFrame._events.SHOW_LOOT_TOAST_UPGRADE, "only what it listened to before")

-- Event banners
local b = F("hideToasts")
b:Set(true)
toasts = { { title = "Level 12", subtitle = "" }, { title = SECRET, subtitle = "Crossroads" } }
local said = #T.printed
T.fire("DISPLAY_EVENT_TOASTS")
assert(#toasts == 0 and #T.printed == said)
b:SetOpt("chat", true)
toasts = { { title = "Level 13", subtitle = "Well done" } }
T.fire("DISPLAY_EVENT_TOASTS")
assert(T.printed[#T.printed]:find("Level 13: Well done", 1, true))
b:Set(false)
toasts = { { title = "x" } }
T.fire("DISPLAY_EVENT_TOASTS")
assert(#toasts == 1 and EventToastManagerFrame._events.DISPLAY_EVENT_TOASTS)

-- Zone names, screenshots
local z = F("hideZoneText")
z:Set(true); ZoneTextFrame:Show(); assert(not ZoneTextFrame:IsShown())
z:Set(false); ZoneTextFrame:Show(); assert(ZoneTextFrame:IsShown())
local s = F("hideScreenshot")
s:Set(true); assert(not ActionStatus._events.SCREENSHOT_SUCCEEDED and ActionStatus._events.SCREENSHOT_FAILED)
s:Set(false); assert(ActionStatus._events.SCREENSHOT_SUCCEEDED)

-- The bag bar waits for combat to end, both ways
local bar = F("hideBagBar")
Combat(true)
bar:Set(true); assert(BagsBar:GetAlpha() == 1 and bag.on)
Combat(false)
assert(BagsBar:GetAlpha() == 0 and not bag.on and not BagsBar.on)
T.fire("PLAYER_ENTERING_WORLD")
Combat(true); bar:Set(false); assert(not bag.on); Combat(false)
assert(BagsBar:GetAlpha() == 1 and bag.on and BagsBar.on and not dead.on, "only what had the mouse gets it back")

-- Game settings
local t, d = F("hideTutorials"), F("noDrunkBlur")
t:Set(true); d:Set(true)
assert(cvars.showTutorials == "0" and cvars.showNPETutorials == "0" and cvars.hideHelptips == nil and cvars.ffxGlow == "0")
assert(CF.db.qol.cvars.hideTutorials.showTutorials == "1" and CF.db.qol.cvars.noDrunkBlur.ffxGlow == "1")
cvars.ffxGlow = "1"      -- the game resets it
T.fire("PLAYER_ENTERING_WORLD")
assert(cvars.ffxGlow == "0")
d:Set(false); d:Set(true); d:Set(false); t:Set(false)
assert(cvars.ffxGlow == "1" and cvars.showTutorials == "1" and cvars.showNPETutorials == "1" and not next(CF.db.qol.cvars))

-- Cinematics
local stopped, cancelled, finished, scene = 0, 0, 0, false
StopCinematic = function() stopped = stopped + 1 end
IsInCinematicScene = function() return scene end
CanCancelScene = function() return true end
CancelScene = function() cancelled = cancelled + 1 end
VehicleExit = function() error("thrown out of the vehicle") end
CreateFrame("Frame", "MovieFrame").FinishMovie = function() finished = finished + 1 end
local c = F("skipCinematics")
T.fire("CINEMATIC_START", true); T.run(1)
assert(stopped == 0 and not CF.db.qol.seenMovies)
c:Set(true)
T.fire("CINEMATIC_START", true); T.run(1); assert(stopped == 0, "the first time plays")
T.fire("CINEMATIC_START", true); T.run(1); assert(stopped == 1, "then it's skipped")
T.fire("PLAY_MOVIE", 5); T.run(1); assert(finished == 0)
T.fire("PLAY_MOVIE", 5); T.run(1); assert(finished == 1)
c:SetOpt("onlySeen", false)
T.fire("PLAY_MOVIE", 6); T.run(1); assert(finished == 2)
T.shift = true; T.fire("PLAY_MOVIE", 6); T.run(1); T.shift = nil; assert(finished == 2, "held to watch")
T.combat = true; T.fire("PLAY_MOVIE", 6); T.run(1); T.combat = false; assert(finished == 2, "not in combat")
T.fire("CINEMATIC_START", false); T.run(1); assert(stopped == 1 and cancelled == 0, "a vehicle's camera is left alone")
scene = true; T.fire("CINEMATIC_START", false); T.run(1); assert(cancelled == 1)
c:Set(false)
T.fire("PLAY_MOVIE", 6); T.run(1); assert(finished == 2)

-- Sounds
local m = F("muteSounds")
m:Set(true); assert(muted[569772] and not muted[539805])
m:SetOpt("chicken", true); assert(muted[539805])
m:SetOpt("fizzle", false); assert(not muted[569772])
m:Set(false); assert(not next(muted) and not next(CF.db.qol.muted))

-- Combat alert
local function Text(f) return f.text:IsShown() and f.text.text:GetText() or nil end
local ca = F("combatAlert")
ca:Set(true)
ca:SetOpt("enterSound", "READY")
ca:SetOpt("size", 40); assert(select(2, ca.text.text:GetFont()) == 40)
played = {}
Combat(true); assert(Text(ca) == "Combat" and #played == 1)
T.run(3); assert(not Text(ca))
ca:SetOpt("leave", "")
Combat(false); assert(not Text(ca) and #played == 1)
Combat(true); ca:Set(false); assert(not Text(ca)); Combat(false)

-- Combat timer
local ti = F("combatTimer")
ti:Set(true)
ti:SetOpt("chat", true)
Combat(true); T.run(65); assert(Text(ti) == "Combat 1:05", Text(ti))
ti.text:Preview(true); T.run(1); assert(Text(ti) == "Combat timer")
ti.text:Preview(false); ti:SetOpt("onlyTime", true); T.run(1); assert(Text(ti) == "1:07", Text(ti))
Combat(false); assert(Text(ti) == "1:07" and T.printed[#T.printed]:find("lasted 1:07", 1, true))
T.run(3); Combat(true); T.run(4); assert(Text(ti) == "0:04", "a new fight takes over")
Combat(false); T.run(6); assert(not Text(ti))
ti:SetOpt("instances", true)
Combat(true); T.run(1); assert(not Text(ti)); Combat(false)
IsInInstance = function() return true, "party" end
Combat(true); T.run(1); assert(Text(ti)); ti:Set(false); T.run(1); assert(not Text(ti)); Combat(false)

-- Durability
local worn = { 100, 100 }
GetInventoryItemDurability = function(slot) if slot == 5 then return worn[1], worn[2] elseif slot == 6 then return 90, 100 end end
local du = F("durability")
du:Set(true); assert(not Text(du))
worn = { 24, 100 }; T.fire("UPDATE_INVENTORY_DURABILITY"); assert(Text(du) == "Durability 24%: time to repair", Text(du))
worn = { 0, 100 }; T.fire("UPDATE_INVENTORY_DURABILITY"); assert(Text(du) == "Broken gear: repair it")
Combat(true); assert(Text(du)); Combat(false)
du:SetOpt("quietCombat", true); Combat(true); T.fire("UPDATE_INVENTORY_DURABILITY"); assert(not Text(du)); Combat(false); assert(Text(du))
worn = { 100, 100 }; T.fire("UPDATE_INVENTORY_DURABILITY"); assert(not Text(du), "clears after a repair")
du:SetOpt("always", true); assert(Text(du) == "Durability 90%")
worn = { SECRET, SECRET }; T.fire("UPDATE_INVENTORY_DURABILITY"); assert(Text(du) == "Durability 90%")
du:Set(false); assert(not Text(du))

-- Points to spend
local talents, points = 0, { traitCurrencyID = 4225, quantity = 3, maxQuantity = 16, spent = 0 }
C_ClassTalents = { HasUnspentTalentPoints = function() return talents > 0, talents, 0 end }
C_Traits = { GetConfigIDByTreeID = function(id) return id == 1187 and 9 or nil end, GetTreeCurrencyInfo = function() return { points } end }
local p = F("unspentPoints")
p:Set(true); assert(not Text(p), "no legacy points on a client without them")
Constants = { LegacyConsts = { LEGACY_TREE_PROFESSIONS_ID = 1187, LEGACY_POINTS_TRAIT_CURRENCY_ID = 4225 } }
talents = 1
T.fire("PLAYER_LEVEL_UP", 12); T.fire("PLAYER_TALENT_UPDATE"); T.run(1)
assert(Text(p) == "1 talent point and 3 legacy points to spend", Text(p))
points.spent = 15; T.fire("TRAIT_CONFIG_UPDATED", 9); T.run(1)
assert(Text(p) == "1 talent point and 1 legacy point to spend", "no more than the season allows")
Combat(true); assert(not Text(p)); T.fire("TRAIT_CONFIG_UPDATED", 9); T.run(1); assert(not Text(p))
Combat(false); T.run(1); assert(Text(p))
p:SetOpt("talents", false); assert(Text(p) == "1 legacy point to spend")
points.quantity = SECRET; T.fire("TRAIT_CONFIG_UPDATED", 9); T.run(1); assert(not Text(p))
points.quantity = 1; p:Set(false); T.fire("PLAYER_LEVEL_UP", 13); T.run(1); assert(not Text(p))
