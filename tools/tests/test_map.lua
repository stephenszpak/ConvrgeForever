-- Positions, and drawing over the world map and on the minimap.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, M = CF_NS, CF_NS.Map
local function near(a, b, what) assert(a and math.abs(a - b) < 0.01, (what or "") .. ": " .. tostring(a) .. " not " .. b) end

assert(M.Where() == nil, "nowhere")
T.map, T.pos = 1411, { 0.5, 0.25 }
local map, x, y = M.Where()
assert(map == 1411 and x == 0.5 and y == 0.25)
local c, n, w = M.ToWorld(1411, 0.5, 0.25)
near(n, 1800 - 0.25 * 3525); near(w, -1962.5 - 0.5 * 5287.5)
local bx, by = M.ToMap(1413, c, n, w)
near((M.ToMap(1411, c, n, w)), 0.5, "back again"); assert(bx > 0 and by > 0 and M.ToMap(1429, c, n, w) == nil, "another continent")
local yards, dn = M.Yards(1411, 0.5, 0.35)
near(yards, 352.5, "yards"); near(dn, -352.5, "it's south")

local drawn, press = 0, nil
local f = { key = "test", active = true }
local layer = M.Layer(f, function(l, m)
    drawn = drawn + 1
    local p = l:Pin(0.25, 0.5, 20)
    p.OnPress = function(_, b) press = b .. m end
    l:Texture(0, 0, 0.5, 0.5)
end)
assert(drawn == 0, "map shut")
T.OpenMap(1411)
assert(layer.frame:GetFrameLevel() > 2002, "over what's explored: " .. layer.frame:GetFrameLevel())
assert(drawn >= 1 and layer.used == 1 and layer.drawn == 1)
layer.pins[1]:GetScript("OnClick")(layer.pins[1], "LeftButton"); assert(press == "LeftButton1411")
T.zoom = 2; WorldMapFrame:OnCanvasScaleChanged(); near(layer.pins[1]:GetScale(), 0.5, "same size on screen")
f.active = false; layer:Refresh(); assert(layer.used == 0 and not layer.frame:IsShown())
f.active = true; T.ShutMap()

local mini = M.Mini(f)
mini:Set({ { c, n + 100, w }, { c, n + 500, w }, { c, n, w - 500, edge = true }, { 0, n, w } })
assert(mini.shown == 2, "near, too far, held at the rim, another continent: " .. mini.shown)
local _, _, _, px, py = mini.pins[2]:GetPoint()
near(px, 0.95 * 70, "east is right"); near(py, 0)
mini:Clear(); assert(mini.shown == 0)

-- A pin first needed in a fight shows at once, and lets the mouse through once it's over.
T.combat = true
mini:Set({ { c, n + 10, w }, { c, n + 20, w }, { c, n + 30, w } })
assert(mini.shown == 3 and mini.pins[2]._through and not mini.pins[3]._through)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(mini.pins[3]._through, "the late pin lets the mouse through")
mini:Clear()

assert(M.Go(1411, 0.1, 0.2) and T.userWaypoint.uiMapID == 1411 and T.superTracked)
