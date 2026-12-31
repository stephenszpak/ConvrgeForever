-- before: ConvrgeForeverDB = { modules = { map = true }, map = { features = { rxpTheme = { on = true } } } }; ConvrgeForeverCharDB = { map = { way = { map = 1411, x = 0.5, y = 0.2, name = "Kept" } } }
-- The waypoint: arrow, arrival, the game's pin, /way, quests and guides.
T.fire("ADDON_LOADED", "ConvrgeForever")
assert(#RXPGuides_Themes == 1 and RXPGuides_Themes[1].tooltip == "|cFF77B7E5", RXPGuides_Themes[1].tooltip)
SlashCmdList.OTHER, SLASH_OTHER1, SLASH_OTHER2 = function() end, "/other", "/WAY"
T.fire("PLAYER_LOGIN")
local CF, M = CF_NS, CF_NS.Map
local W = M.Way
local f = CF:Feature("map", "waypoint")
local function near(a, b, what) assert(a and math.abs(a - b) < 0.02, (what or "") .. ": " .. tostring(a) .. " not " .. b) end
local facing, speed = 0, 7
GetPlayerFacing = function() return facing end
GetUnitSpeed = function() return speed end
T.map, T.pos = 1411, { 0.5, 0.4 }

-- Off: the game's pin and nothing else; on: ours, and what was kept
assert(M.Go(1411, 0.1, 0.1) and W.Get() == nil and T.userWaypoint.position.x == 0.1)
f:Set(true); T.run(2)
assert(not SLASH_CONVRGEFOREVERWAY1, "somebody has /way")
local card = W.card
local turned; card.arrow.SetRotation = function(_, r) turned = r end
assert(W.Get().name == "Kept" and T.userWaypoint.position.y == 0.2)
T.run(1)
assert(card:IsShown() and card.info:GetText() == "705 yd  1:40", card.info:GetText())
near(turned, 0, "north")
facing = math.pi / 2; T.run(0.5); near(turned, -math.pi / 2, "looking west, north is to the right")
facing = 0; assert(M.Go(1411, 0.4, 0.4, "|cffff0000West|r\n|T1:0|t")); T.run(0.5)
near(turned, math.pi / 2, "west is left"); assert(card.name:GetText() == "West", card.name:GetText())
speed = SECRET; T.run(0.5); assert(card.info:GetText() == "528 yd", card.info:GetText())
facing = nil; T.run(0.5); assert(not card.arrow:IsShown() and card:IsShown(), "distance alone")
facing = 0
T.combat = true; f:SetOpt("hideCombat", true); T.run(1); assert(not card:IsShown()); T.combat = false; T.run(1); assert(card:IsShown())
T.map = nil; T.run(1); assert(not card:IsShown(), "in an instance"); T.map = 1411

-- Another continent, places that aren't
assert(M.Go(1429, 0.5, 0.5, "Far")); T.run(1)
assert(card.info:GetText() == "On another continent: Eastern Kingdoms" and not card.arrow:IsShown())
assert(not M.Go(9999, 0.5, 0.5) and not M.Go(1411, 2, 0.5) and not M.Go(1411, SECRET, 0.5) and W.Get().name == "Far")

-- Arriving
local reached = 0
table.insert(W.arrived, function() reached = reached + 1 end)
M.Go(1411, 0.5, 0.41, "Close"); T.run(1)
T.sound = nil; T.pos = { 0.5, 0.409 }; T.run(1)
assert(reached == 1 and T.sound and W.Get() == nil and not card:IsShown() and T.userWaypoint == nil and CF.char.map.way == nil)
M.Go(1411, 0.5, 0.412, "Next to you"); T.run(1); assert(reached == 1, "not there the moment it's set")
UnitOnTaxi = function() return true end
M.Go(1411, 0.5, 0.45, "Below"); T.run(1); T.pos = { 0.5, 0.45 }; T.run(1); assert(reached == 1, "flying over it")
UnitOnTaxi = function() return false end; T.run(1); assert(reached == 2)

-- Somebody else's pin with the map shut, yours with it open
C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1411, 0.2, 0.2)); T.run(1); assert(W.Get() == nil)
T.OpenMap(1411)
C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1411, 0.3, 0.3)); T.run(1)
assert(W.Get().name == "Map pin" and W.Get().x == 0.3)
C_Map.ClearUserWaypoint(); T.run(1); assert(W.Get() == nil, "taken off the map")
f:SetOpt("game", false); M.Go(1411, 0.7, 0.7); assert(T.userWaypoint == nil and W.Get()); W.Clear()
f:SetOpt("game", true); T.ShutMap()

-- /way
C_Map.GetMapChildrenInfo = function(root) return root == 947 and { { mapID = 1411, name = "Durotar", mapType = 3 }, { mapID = 1413, name = "The Barrens", mapType = 3 } } or {} end
local function one(text, map, x, y, name)
    local l, wrong = W.Read(text)
    assert(#l == 1 and not wrong, text .. ": " .. tostring(wrong))
    assert(l[1].map == map and l[1].name == name, text .. ": " .. l[1].map .. " " .. tostring(l[1].name)); near(l[1].x, x); near(l[1].y, y)
end
one("52.3 41.8", 1411, 0.523, 0.418); one("/way 52.3, 41.8 Old Joe 2", 1411, 0.523, 0.418, "Old Joe 2")
one("Durotar 52 41 Thrall", 1411, 0.52, 0.41, "Thrall"); one("the barr 10,20", 1413, 0.1, 0.2)
one("/way #1413 10 20 X", 1413, 0.1, 0.2, "X"); one("/mappin 1413 10.5 20", 1413, 0.105, 0.2); one("52 41 5 boars", 1411, 0.52, 0.41, "5 boars")
one("Vendor place" and "The Barrens (10.1, 20.2)", 1413, 0.101, 0.202)
for _, bad in ipairs({ "hello", "Nowhere 10 20", "110 20", "#77 1 2" }) do local l, why = W.Read(bad); assert(#l == 0 and why, bad) end
assert(#W.Read("/way 1 2 a /way 3 4 b\n/way 5 6") == 3)
SlashCmdList.CONVRGEFOREVER("way Durotar 52 41 Thrall"); assert(W.Get().name == "Thrall")
SlashCmdList.CONVRGEFOREVER("way clear"); assert(W.Get() == nil)
SlashCmdList.CONVRGEFOREVER("map way 10 10"); assert(W.Get()); W.Clear()

-- The tracked quest, below anything picked by hand; and guides before quests
local quest = CF:Feature("map", "questWaypoint")
C_SuperTrack.GetSuperTrackedQuestID = function() return 7 end
C_QuestLog.GetNextWaypoint = function() end
C_QuestLog.GetQuestsOnMap = function(map) return map == 1411 and { { questID = 7, x = 0.6, y = 0.6 } } or nil end
C_QuestLog.GetTitleForQuestID = function() return "Boars" end
quest:Set(true); T.run(1)
assert(W.Get().name == "Boars" and T.userWaypoint == nil, "the game marks quests itself")
local guides = CF:Feature("map", "guides")
T.addons = { RXPGuides = true, Polestar = true }
RXPG_ARROW = CreateFrame("Frame"); RXPG_ARROW.element = { zone = 1411, x = 20, y = 30, title = "RXP_WARN_Go" }
guides:Set(true); assert(W.Get().name == "Go" and T.userWaypoint)
RXPG_ARROW:Hide(); T.run(1); assert(W.Get().name == "Boars" and T.userWaypoint == nil)
ZGV = { Pointer = { ArrowFrame = { waypoint = { type = "route", m = 1411, x = 0.1, y = 0.1 } }, DestinationWaypoint = { m = 1413, x = 0.2, y = 0.2, title = "Goal" } } }
T.run(1); assert(W.Get().name == "Goal"); ZGV = nil
Polestar = { Nav = { API = { version = 1, Target = function() return { map = 1411, x = 0.8, y = 0.8, title = "Star" } end } } }
T.run(1); assert(W.Get().name == "Star" and T.userWaypoint == nil)
W.Clear(); assert(W.Get().name == "Boars", "sent away until it moves on"); T.run(1); assert(W.Get().name == "Boars")
Polestar.Nav.API.Target = function() error("changed") end; T.run(1)
assert(#CF.log == 1 and #T.errors == 1); T.errors[1] = nil
M.Go(1411, 0.1, 0.1, "Mine"); assert(W.Get().name == "Mine"); W.Clear()
guides:Set(false); quest:Set(false); assert(W.Get() == nil)

CF.Layout.Open(); assert(card:IsShown()); CF.Layout.Close(); T.run(0.5); assert(not card:IsShown())
f:Set(false); assert(M.Go(1411, 0.1, 0.1) and W.Get() == nil)

-- Marker in the world: works by itself, for what the game tracks
local quests = { [7] = { 0.6, 0.6, "Boars" }, [8] = { 0.5, 0.5, "Crabs" } }
C_QuestLog.GetTitleForQuestID = function(id) return quests[id] and quests[id][3] end
C_QuestLog.IsOnQuest = function(id) return quests[id] ~= nil end
C_QuestLog.GetQuestsOnMap = function(map)
    local l = {}
    for id, q in pairs(map == 1411 and quests or {}) do l[#l + 1] = { questID = id, x = q[1], y = q[2] } end
    return l
end
local watched = { 7, 8 }
C_QuestLog.GetNumQuestWatches = function() return #watched end
C_QuestLog.GetQuestIDForQuestWatchIndex = function(i) return watched[i] end
C_SuperTrack.GetSuperTrackedQuestID = function() return T.trackedQuest end
T.ShutMap(); C_Map.ClearUserWaypoint(); T.pos = { 0.5, 0.4 }
Enum.NavigationState = { Invalid = 0, Occluded = 1, InRange = 2, Disabled = 3 }
Enum.SuperTrackingType = { Quest = 0, UserWaypoint = 1, Corpse = 2, Content = 4 }
local state, dist, valid, clamped, cvars = 0, 200, true, false, { showInGameNavigation = "0" }
local nav = CreateFrame("Frame", nil, UIParent); nav:SetSize(4, 4)
local function at(x, y) nav:ClearAllPoints(); nav:SetPoint("CENTER", UIParent, "CENTER", x, y) end
at(100, 50)
C_Navigation = { GetFrame = function() return (T.trackedQuest or T.superTracked) and nav end, GetTargetState = function() return state end,
    HasValidScreenPosition = function() return valid end, WasClampedToScreen = function() return clamped end, GetDistance = function() return dist end }
SuperTrackedFrame = CreateFrame("Frame"); SuperTrackedFrame.UpdateAlpha = function(self) self:SetAlpha(1) end
local GetC, SetC = GetCVar, SetCVar
GetCVar = function(k) if cvars[k] then return cvars[k] end return GetC(k) end
SetCVar = function(k, v) if cvars[k] then cvars[k] = tostring(v) else SetC(k, v) end end
local marker = CF:Feature("map", "worldMarker")
local function game() SuperTrackedFrame:UpdateAlpha(); return SuperTrackedFrame:GetAlpha() end
assert(game() == 1)
marker:Set(true); T.run(2)
local m = W.marker
assert(cvars.showInGameNavigation == "1", "the client's own switch")
assert(T.trackedQuest == 8 and CF.char.map.autoQuest == 8, "nothing picked: the nearest one")
assert(m:IsShown() and m.name:GetText() == "Crabs" and m.far:GetText() == "200 yd" and game() == 0, "one marker, ours")
near(m:GetCenter(), 960 + 100, "on the game's place"); assert(not m.arrow:IsShown() and m.name:IsShown())
-- walking to the other quest changes what we picked, never what you did
T.pos = { 0.6, 0.62 }; T.run(6); assert(T.trackedQuest == 7, T.trackedQuest)
C_SuperTrack.SetSuperTrackedQuestID(8); T.run(6); assert(T.trackedQuest == 8 and CF.char.map.autoQuest == nil and m.name:GetText() == "Crabs")
-- told to stop: left alone until the list changes
C_SuperTrack.SetSuperTrackedQuestID(0); T.run(6); assert(T.trackedQuest == 7)
C_SuperTrack.SetSuperTrackedQuestID(0); T.run(12); assert(T.trackedQuest == nil and not m:IsShown(), "you canceled it")
T.fire("QUEST_WATCH_LIST_CHANGED"); T.run(2); assert(T.trackedQuest == 7 and m:IsShown())
quests[7] = nil; watched = { 8 }; C_SuperTrack.SetSuperTrackedQuestID(0); T.run(2); assert(T.trackedQuest == 8, "handed in: on to the next")
-- a place you picked takes the quest's place, and gives it back
C_SuperTrack.SetSuperTrackedQuestID(8); CF.char.map.autoQuest = nil; T.run(2)
f:Set(true); T.run(1); assert(M.Go(1411, 0.1, 0.1, "Mine")); T.run(2)
assert(T.superTracked and not T.trackedQuest and m.name:GetText() == "Mine", m.name:GetText())
W.Clear(); T.run(2); assert(T.trackedQuest == 8 and m.name:GetText() == "Crabs", "back to your quest")
T.OpenMap(1411); C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1411, 0.3, 0.3)); T.run(1); T.ShutMap()
assert(T.superTracked and m.name:GetText() == "Map pin"); W.Clear(); T.run(1); assert(T.trackedQuest == 8, "after a pin of your own too")
f:Set(false)
-- out of sight: on the ring, with an arrow
clamped = true; at(900, 0); T.run(0.5)
near(m:GetCenter(), 960 + 0.4 * 1920); assert(m.arrow:IsShown() and not m.name:IsShown() and m.far:IsShown())
at(0, -500); T.run(0.5); local _, y = m:GetCenter(); near(y, 540 - 0.36 * 1080); assert(m.above, "words over it, clear of the arrow")
nav.GetCenter = function() return SECRET, SECRET end; T.run(0.5); assert(m:IsShown() and not m.arrow:IsShown()); nav.GetCenter = nil
marker:SetOpt("edge", false); T.run(0.5); assert(not m:IsShown()); marker:SetOpt("edge", true); clamped = false; at(100, 50)
-- nothing to go by: nothing shown, and the game's stays away as well
valid = false; T.run(0.5); assert(not m:IsShown() and game() == 0); valid = SECRET; T.run(0.5); assert(not m:IsShown()); valid = true
state = 3; T.run(0.5); assert(not m:IsShown()); state = SECRET; T.run(0.5); assert(not m:IsShown()); state = 0
dist = SECRET; T.run(0.5); assert(m:IsShown() and m.far:GetText() == "", "how far is hidden")
dist = 5; T.run(0.5); assert(not m:IsShown(), "you're there"); dist = 200
T.combat = true; T.run(0.5); assert(m:IsShown()); marker:SetOpt("hideCombat", true); T.run(0.5); assert(not m:IsShown()); T.combat = false; T.run(1); assert(m:IsShown())
m.IsMouseOver = function() return true end; T.run(1); near(m:GetAlpha(), 0.3, "under the mouse"); m.IsMouseOver = nil
-- another zone than yours: not shown, whatever the game would lead you to on the way
local home = { [8] = 1413 }
GetQuestUiMapID = function(id, whole) return whole and home[id] or 1411 end
T.run(1); assert(T.trackedQuest == 8 and not m:IsShown(), "the quest is in the Barrens")
marker:SetOpt("zone", false); T.run(1); assert(m:IsShown()); marker:SetOpt("zone", true); T.run(1); assert(not m:IsShown())
T.map = 1413; T.run(1); assert(m:IsShown(), "and now so are you"); T.map = nil; T.run(1); assert(not m:IsShown()); T.map = 1411
home[8] = 0; T.run(1); assert(m:IsShown(), "no zone given, but it's on this one's map")
T.map = 1413; T.run(1); assert(not m:IsShown()); T.map = 1411
T.mapNames[1500] = "Cave"; local Info = C_Map.GetMapInfo
C_Map.GetMapInfo = function(id) if id == 1500 then return { mapID = 1500, name = "Cave", mapType = 5, parentMapID = 1411 } end return Info(id) end
home[8] = 1411; T.map = 1500; T.run(1); assert(m:IsShown(), "a cave is part of its zone"); T.map = 1411
local function pin(map, x, y) C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map, x, y)); C_SuperTrack.SetSuperTrackedUserWaypoint(true); T.run(1) end
pin(1411, 0.3, 0.3); assert(m:IsShown()); pin(1429, 0.3, 0.3); assert(not m:IsShown(), "a pin on another continent"); pin(1413, 0.9, 0.9); assert(not m:IsShown())
T.rects[1414] = { 1, 12000, 17000, 24000, 36000 }
local _, n, w = M.ToWorld(1411, 0.5, 0.5); local cx, cy = M.ToMap(1414, 1, n, w)
pin(1414, cx, cy); assert(m:IsShown(), "put on the continent's map, in this zone"); pin(1414, 0.1, 0.1); assert(not m:IsShown())
C_Map.ClearUserWaypoint(); C_SuperTrack.SetSuperTrackedQuestID(8); T.run(1); T.rects[1414] = nil; C_Map.GetMapInfo, GetQuestUiMapID = Info, nil
-- off: the quest we had tracked is let go of, yours isn't
marker:Set(false); T.run(1); assert(not m:IsShown() and game() == 1 and cvars.showInGameNavigation == "0" and T.trackedQuest == 8)
C_SuperTrack.SetSuperTrackedQuestID(0); marker:Set(true); T.run(1); assert(T.trackedQuest == 8); marker:Set(false); assert(T.trackedQuest == nil)
marker:SetOpt("nearest", false); marker:Set(true); T.run(6); assert(T.trackedQuest == nil and not m:IsShown()); marker:Set(false)
