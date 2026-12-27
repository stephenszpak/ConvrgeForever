-- before: ConvrgeForeverDB = { modules = { map = true } }
-- The world map: unexplored areas, levels, coordinates, the quest area, the fade.
T.map, T.pos = 1411, { 0.5, 0.25 }
local cvars = { mapFade = "0" }
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) cvars[k] = v end
local pin = { SetFillAlpha = function(p, v) p.fill = v end, SetBorderAlpha = function(p, v) p.edge = v end }
function WorldMapFrame:EnumeratePinsByTemplate() local once; return function() if not once then once = true return pin end end end
local mx, my, over
function WorldMapFrame:IsCanvasMouseFocus() return mx ~= nil end
function WorldMapFrame:GetNormalizedCursorPosition() return mx, my end
C_Map.GetMapInfoAtPosition = function() return over and { mapID = over } end
UnitLevel = function() return 8 end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(3)
local CF, M = CF_NS, CF_NS.Map
local function F(key) return CF:Feature("map", key) end

-- Unexplored areas: every piece, then without the one that's been explored
local count, first, files = 0, nil, 0
for piece in M.OVERLAYS[2169]:gmatch("[^;]+") do
    count = count + 1
    local w, h, _, _, f = piece:match("(%d+),(%d+),(%d+),(%d+),(.+)")
    local _, n = f:gsub("%d+", "")
    files = files + n
    first = first or { w = tonumber(w), h = tonumber(h), file = tonumber(f:match("%d+")), n = n }
end
T.art[1411] = 2169
local reveal = F("reveal")
T.OpenMap(1411)
assert(reveal.layer.drawn == 0, "off")
reveal:Set(true)
assert(count > 5 and reveal.layer.drawn == files, reveal.layer.drawn .. " of " .. files)
local t = reveal.layer.textures[1]
assert(t:GetTexture() == first.file and math.abs(t:GetWidth() - math.min(256, first.w)) < 0.01, "full size on a 1002 wide canvas")
T.explored[1411] = { { fileDataIDs = { first.file } } }
T.fire("MAP_EXPLORATION_UPDATED")
assert(reveal.layer.drawn == files - first.n, "explored now")
T.shownMap = 1413; WorldMapFrame:OnMapChanged(); assert(reveal.layer.drawn == 0, "no art known")
reveal:Set(false)

-- Every map's pieces make sense
for art, all in pairs(M.OVERLAYS) do
    for piece in all:gmatch("[^;]+") do
        local w, h, x, y, f = piece:match("^(%d+),(%d+),(%d+),(%d+),([%d,]+)$")
        assert(w, art .. ": " .. piece)
        local _, n = f:gsub("%d+", "")
        assert(n == math.ceil(w / 256) * math.ceil(h / 256), art)
    end
end

-- Levels: ours, then the game's own when it has them
local lo, hi = M.Levels(1413); assert(lo == 10 and hi == 30)
assert(M.Levels(2652) == nil, "Shen'dralas isn't known")
assert(M.LevelText(1, 10):find("ffff00"), "yours")
F("levels"):Set(true)
T.shownMap = 1414; mx, my, over = 0.5, 0.5, 1413
T.run(1)
local front = M.Front("levels")
assert(front:IsShown() and front.level:GetText():find("10%-30") and not front.level:GetText():find("Barrens"), front.level:GetText())
assert(front.fishing:GetText():find("75"), front.fishing:GetText())
C_Map.GetMapLevels = function() return 5, 6 end
lo = M.Levels(1413); assert(lo == 5)
C_Map.GetMapLevels = function() return 0, 0 end
assert(M.Levels(1413) == 10)
mx = nil; T.shownMap = 1411; T.run(1)
assert(front.level:GetText():find("^Durotar: level"), front.level:GetText())
F("levels"):Set(false); assert(not front:IsShown())

-- Coordinates
F("coords"):Set(true); mx, my = 0.123, 0.456; T.run(1)
local text = M.Front("coords").text
assert(text:GetText():find("You  50.0, 25.0", 1, true) and text:GetText():find("Mouse  12.3, 45.6", 1, true), text:GetText())
F("coords"):SetOpt("digits", 0); mx = nil; T.run(1)
assert(text:GetText() == "You  50, 25", text:GetText())
T.shownMap = 1429; T.run(1); assert(text:GetText() == "", "another continent")
F("coords"):Set(false); T.ShutMap()

-- The quest area is given back as it was
F("questArea"):Set(true); assert(pin.fill == 64 and pin.edge == 255, pin.fill)
F("questArea"):Set(false); assert(pin.fill == 128 and pin.edge == 192)

-- So is the fade
F("mapFade"):Set(true); assert(cvars.mapFade == "1")
F("mapFade"):SetOpt("how", "keep"); assert(cvars.mapFade == "0")
F("mapFade"):SetOpt("how", "fade")
F("mapFade"):Set(false); assert(cvars.mapFade == "0" and CF.modules.map.db.cvars == nil)

-- What other features keep in there stays
F("mapFade"):Set(true); CF.modules.map.db.cvars.objects = { x = "1" }; F("mapFade"):Set(false)
assert(cvars.mapFade == "0" and CF.modules.map.db.cvars.objects.x == "1" and CF.modules.map.db.cvars.mapFade == nil)
