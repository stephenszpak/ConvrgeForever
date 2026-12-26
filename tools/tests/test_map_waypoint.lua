-- before: ConvrgeForeverDB = { modules = { map = true }, map = { features = { rxpTheme = { on = true } } } }; ConvrgeForeverCharDB = { map = { way = { map = 1411, x = 0.5, y = 0.2, name = "Kept" } } }
-- The waypoint: arrow, arrival, the game's pin, /way, quests and guides.
T.fire("ADDON_LOADED", "ConvrgeForever")
assert(#RXPGuides_Themes == 1 and RXPGuides_Themes[1].tooltip == "|cFF3FADFF", RXPGuides_Themes[1].tooltip)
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

-- The game's marker, see-through only because its target counts as invalid
local state, far = Enum.NavigationState.Invalid, 200
C_Navigation = { GetTargetState = function() return state end, HasValidScreenPosition = function() return true end, GetDistance = function() return far end }
SuperTrackedFrame = CreateFrame("Frame"); SuperTrackedFrame.UpdateAlpha = function(self) self:SetAlpha(0) end
local marker = CF:Feature("map", "worldMarker")
local function alpha() SuperTrackedFrame:UpdateAlpha(); return SuperTrackedFrame:GetAlpha() end
marker:Set(true); assert(alpha() == 0.9)
far = 5; assert(alpha() == 0); far = SECRET; assert(alpha() == 0); far = 200; state = 99; assert(alpha() == 0, "the game's own say")
state = Enum.NavigationState.Invalid; marker:Set(false); assert(alpha() == 0)
