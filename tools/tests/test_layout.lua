-- before: ConvrgeForeverDB = { modules = {} }
-- The layout editor: anchors, snapping, moving, scaling, undo, saved layouts.
local CF = CF_NS
local L = CF.Layout
local function eq(want, ...)
    local t = { ... }
    for i = 1, #t do t[i] = tostring(t[i]) end
    local got = table.concat(t, " ")
    assert(got == want, "wanted " .. want .. ", got " .. got)
end
eq("CENTER CENTER 0 0", L.Anchor(860, 490, 200, 100, 1920, 1080, 1))
eq("TOPLEFT TOPLEFT 10 -20", L.Anchor(10, 1030, 100, 30, 1920, 1080, 1))
eq("BOTTOMRIGHT BOTTOMRIGHT -5 5", L.Anchor(1815, 5, 100, 30, 1920, 1080, 1))
eq("BOTTOM BOTTOM 0 50", L.Anchor(910, 50, 100, 30, 1920, 1080, 1))
eq("TOP CENTER 0 50", L.Anchor(910, 560, 100, 30, 1920, 1080, 1, "TOP"))
eq("TOPLEFT TOPLEFT 5 -10", L.Anchor(10, 1030, 100, 30, 1920, 1080, 2))   -- offsets in a doubled frame's own units
assert(L.Snap({ 97, 147 }, { 100, 500 }, 6) == 3 and L.Snap({ 80 }, { 100 }, 6) == 0)
assert(L.Snap({ 97, 198 }, { 100, 200 }, 6) == 2, "the nearest line wins")

T.fire("PLAYER_LOGIN")
T.run(1)
L.Open()
T.run(0.5)
assert(L.IsOpen())
local function find(text)
    for _, f in ipairs(T.frames) do
        if f._kind == "Button" and f.text and f.text.GetText and f.text:GetText() == text and f:IsVisible() then return f end
    end
end
local gold = assert(find("Gold"), "no handle for the gold widget")
assert(find("Gear bar") and find("BG Timers") and find("Totem range") and find("Fishing info"))

-- Drag the gold widget 100 right and 50 down.
local x0, y0 = ConvrgeGoldWidget:GetLeft(), ConvrgeGoldWidget:GetTop()
T.alt = true   -- no snapping
T.x, T.y = 500, 500
gold._scripts.OnMouseDown(gold, "LeftButton")
gold._scripts.OnDragStart(gold)
T.x, T.y = 600, 450
T.run(0.25)
gold._scripts.OnDragStop(gold)
T.alt = nil
local function near(a, b) return math.abs(a - b) < 0.2 end
assert(near(ConvrgeGoldWidget:GetLeft(), x0 + 100) and near(ConvrgeGoldWidget:GetTop(), y0 - 50))
local p = CF.db.gold.widget.pos
assert(p and p[1]:find("TOP"), "keeps its top edge")

-- Bigger, still in the middle of where it was; then undo both.
local cx = ConvrgeGoldWidget:GetCenter()
L.Rescale(0.5)
assert(CF.db.layout.scale["gold.widget"] == 1.5)
assert(near(ConvrgeGoldWidget:GetCenter() * 1.5, cx), "scaled away from its middle")
L.Undo()
assert(CF.db.layout.scale["gold.widget"] == nil and near(ConvrgeGoldWidget:GetLeft(), x0 + 100))
L.SaveAs("raid")
L.Undo()
assert(CF.db.gold.widget.pos == nil and near(ConvrgeGoldWidget:GetLeft(), x0))
assert(L.Load("raid") and near(ConvrgeGoldWidget:GetLeft(), x0 + 100))
L.Reset()
assert(CF.db.gold.widget.pos == nil and near(ConvrgeGoldWidget:GetTop(), y0))

-- Combat closes it, and nothing moves until combat is over.
T.fire("PLAYER_REGEN_DISABLED")
T.combat = true
assert(not L.IsOpen())
L.Open()
assert(not L.IsOpen())
L.Load("raid")
assert(near(ConvrgeGoldWidget:GetLeft(), x0))
T.combat = false
T.fire("PLAYER_REGEN_ENABLED")
assert(near(ConvrgeGoldWidget:GetLeft(), x0 + 100))
