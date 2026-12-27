-- before: ConvrgeForeverDB = { modules = { map = true } }
-- The trail: dots on the world map and the minimap, from you to what's followed.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN")
local CF, M = CF_NS, CF_NS.Map
local W = M.Way
local trail, arrow, routes = CF:Feature("map", "trail"), CF:Feature("map", "waypoint"), CF:Feature("map", "routes")
T.map, T.pos = 1411, { 0.5, 0.5 }           -- 5287.5 yards wide, 3525 high
local quest = { questID = 7, x = 0.5, y = 0.4 }
C_QuestLog.GetTitleForQuestID = function() return "Boars" end
C_QuestLog.GetQuestsOnMap = function(map) return map == 1411 and { quest } or {} end
GetQuestUiMapID = function() return 1411 end
C_QuestLog.GetNumQuestWatches = function() return 1 end
C_QuestLog.GetQuestIDForQuestWatchIndex = function() return 7 end

local function onMap()                      -- the dots on the world map: { x, y, alpha }, 0 to 1
    local l, out = W.trail.layer, {}
    for i = 1, l.used do out[i] = { l.pins[i].x, l.pins[i].y, l.pins[i]:GetAlpha() } end
    return out
end
local function onMini()                     -- on the minimap, in pixels from its middle
    local out = {}
    for _, d in ipairs(W.trail.dots) do
        if d:IsShown() then
            local _, _, _, x, y = d:GetPoint()
            out[#out + 1] = { x, y, d:GetAlpha() }
        end
    end
    return out
end
local function near(a, b, what) assert(math.abs(a - b) < 0.02, (what or "") .. ": " .. a .. " not " .. b) end

-- By itself: to the quest on your tracker, straight north
trail:Set(true); T.run(2)
assert(not arrow.active and W.Follow().name == "Boars")
assert(#onMap() == 0, "the map is shut")
local dots = onMini()                       -- 352 yards north, 200 to the rim of 70 pixels
assert(#dots >= 3 and #dots <= 5, #dots)
for _, d in ipairs(dots) do near(d[1], 0); assert(d[2] >= 12 and d[2] <= 70 * 0.93 + 0.01, d[2]) end
near(math.abs(dots[1][2] - dots[2][2]), 13, "evenly spaced")
-- they stand still in the world while you walk: 20 yards are 7 pixels
local was = dots[1][2]
T.pos = { 0.5, 0.5 - 20 / 3525 }; T.run(1); near(onMini()[1][2] % 13, (was - 7) % 13, "standing still")
T.pos = { 0.5, 0.5 }; T.run(1)
-- nothing is drawn again while nothing changes but the look every quarter of a second
local moved = 0
local set = W.trail.dots[1].SetPoint
W.trail.dots[1].SetPoint = function(...) moved = moved + 1; return set(...) end
T.run(1, 0.05); assert(moved <= 5, moved); W.trail.dots[1].SetPoint = nil

-- turned with you, square, zoomed out
local GetC = GetCVar
GetCVar = function(k) if k == "rotateMinimap" then return "1" end return GetC(k) end
GetPlayerFacing = function() return math.pi / 2 end         -- looking west: north is on the right
T.run(1); for _, d in ipairs(onMini()) do near(d[2], 0); assert(d[1] >= 12) end
GetCVar = GetC; T.run(1)
quest.x, quest.y = 0.4, 0.35; T.run(6)                        -- north-west, one side as far as the other
local round = #onMini()
GetMinimapShape = function() return "SQUARE" end; T.run(1)
assert(#onMini() > round, "into the corner")
for _, d in ipairs(onMini()) do assert(math.max(math.abs(d[1]), math.abs(d[2])) <= 70 * 0.93 + 0.01) end
GetMinimapShape = nil; quest.x, quest.y = 0.5, 0.4; T.run(6)

-- The world map
T.OpenMap(1411); T.run(1)
dots = onMap()
assert(#dots == 4, #dots)                   -- 66.8 pixels, 9 and 12 of them left free
for i, d in ipairs(dots) do near(d[1], 0.5); assert(d[2] > 0.4 and d[2] < 0.5); if i > 1 then near((d[2] - dots[i - 1][2]) * 668, 13) end end
assert(W.trail.layer.pins[1]._mouse == false, "no dot catches the mouse")
assert(W.trail.layer.frame:GetFrameLevel() == 2012, "under the pins")
T.zoom = 3; T.run(1); assert(#onMap() > 10, "as close together when zoomed in"); T.zoom = nil
quest.x, quest.y = 0.02, 0.02; T.zoom = 5; T.run(6); assert(#onMap() <= 52, "never too many"); T.zoom = nil
-- another zone's map: only what crosses it; another continent's: nothing
T.map, T.pos = 1413, { 0.6, 0.3 }; T.run(6); quest.x, quest.y = 0.5, 0.4; T.run(6)
assert(#onMap() > 0)
for _, d in ipairs(onMap()) do assert(d[1] >= 0 and d[1] <= 1 and d[2] >= 0 and d[2] <= 1) end
WorldMapFrame:SetMapID(1429); T.run(1); assert(#onMap() == 0, "another continent's map")
T.map, T.pos = 1429, { 0.5, 0.5 }; WorldMapFrame:SetMapID(1411); T.run(1); assert(#onMap() == 0 and #onMini() == 0, "you're elsewhere")
T.map = nil; T.run(1); assert(#onMap() == 0 and #onMini() == 0, "the game doesn't say where you are")
T.map, T.pos = 1411, { 0.5, 0.5 }; T.run(6); assert(#onMap() > 0 and #onMini() > 0)

-- The arrow's waypoint goes first, and a route goes on in paler dots
arrow:Set(true); routes:Set(true); T.run(1)
M.Route.Add({ { map = 1411, x = 0.6, y = 0.5 }, { map = 1411, x = 0.6, y = 0.7 }, { map = 1429, x = 0.5, y = 0.5 } }); M.Route.Go(1); T.run(1)
local full, pale = 0, 0
for _, d in ipairs(onMap()) do
    if d[3] == 1 then full = full + 1; near(d[2], 0.5) else pale = pale + 1; near(d[1], 0.6) end
end
assert(full > 3 and pale > 3, full .. " " .. pale)
trail:SetOpt("stops", false); T.run(1); for _, d in ipairs(onMap()) do assert(d[3] == 1) end
trail:SetOpt("mini", false); T.run(1); assert(#onMini() == 0 and #onMap() > 0)
trail:SetOpt("mini", true); trail:SetOpt("world", false); T.run(1); assert(#onMini() > 0 and #onMap() == 0)
trail:SetOpt("world", true); W.Clear(); T.run(1); assert(#onMap() > 0, "back to the quest: the arrow doesn't lead there itself")
CF:Feature("map", "questWaypoint"):Set(true); T.run(1); W.Clear(); T.run(1); assert(#onMap() == 0 and #onMini() == 0, "sent away")
-- Without the arrow, the game's own pin
arrow:Set(false); M.Go(1411, 0.7, 0.5); T.run(1); assert(W.Follow().x == 0.7 and #onMap() > 0)
trail:Set(false); assert(#onMap() == 0 and not W.trail.dots[1]:IsVisible())
