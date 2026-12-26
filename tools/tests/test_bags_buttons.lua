-- before: ConvrgeForeverDB = { modules = { bags = true } }
-- The item buttons and grids every bag window is made of.
local CF, G = CF_NS, CF_NS.Bags
local items = { [1] = { "Cloth", 1, 7, 5, "", 20 }, [2] = { "Sword", 3, 2, 7, "INVTYPE_WEAPON", 1, 44, 2 }, [3] = { "Tooth", 0, 15, 0, "", 5 } }
T.Bags(items, { [0] = { size = 16, { 1, 5 }, { 2 }, [4] = { 3, 2 } }, [1] = { size = 4 } })
T.fire("PLAYER_LOGIN"); T.run(1)

-- Reading
local a = G.Item(0, 1)
assert(a.name == "Cloth" and a.count == 5 and a.class == 7 and a.stack == 20 and not a.equip)
assert(G.Item(0, 1) == a and G.Item(0, 3) == nil and G.Item(0, 4).junk and G.Item(0, 2).bind == 2 and G.Item(0, 2).level == 44)
T.bags[0][1][2] = 6
T.fire("BAG_UPDATE", 0)
assert(G.Item(0, 1) ~= a and G.Item(0, 1).count == 6)
local b2 = G.Item(0, 2)
T.fire("BAG_UPDATE", 0)
assert(G.Item(0, 2) == b2, "the same table while nothing changed")

-- A plain grid
local drawn, sized = 0, 0
G.OnDraw(function() drawn = drawn + 1 end)
local def = { bags = { 0, 1 }, columns = 5, size = 30, gap = 2, onSize = function() sized = sized + 1 end }
local grid = G.NewGrid(UIParent, def)
grid:Layout()
local function N() local n = 0; G.EachButton(function() n = n + 1 end); return n end
assert(N() == 20 and grid.items == 3 and grid.free == 17, N())
assert(grid:GetWidth() == 5 * 32 - 2 and grid:GetHeight() == 4 * 32)
local b = grid:Button(0, 1)
assert(b:GetID() == 1 and b:GetParent():GetID() == 0 and grid:Button(1, 2):GetParent():GetID() == 1)
assert(b.item == nil and b.bag == nil, "nothing of ours on the button")
local _, _, _, x, y = grid:Button(0, 7):GetPoint()
assert(x == 32 and y == -32)
T.run(1)
assert(drawn == 1, drawn)

-- Nothing changed: nothing is touched
local moved = 0
for bag = 0, 1 do for s = 1, G.Slots(bag) do
    local btn = grid:Button(bag, s)
    btn.SetPoint = function(...) moved = moved + 1; return UIParent.SetPoint(...) end
end end
T.fire("BAG_UPDATE", 0); T.run(1)
grid:Layout()
assert(moved == 0 and drawn == 1, moved)
T.Give(0, 3, { 1, 1 }); T.run(1)
assert(drawn == 2 and moved == 0 and grid.items == 4)

-- Search and one bag lit
grid:Search(function(i) return i.id == 1 end)
assert(grid:Button(0, 1):GetAlpha() == 1 and grid:Button(0, 2):GetAlpha() < 1 and grid:Button(0, 5):GetAlpha() < 1)
grid:Search(nil)
grid:Highlight(1)
assert(grid:Button(0, 1):GetAlpha() < 1 and grid:Button(1, 1):GetAlpha() == 1)
grid:Highlight(nil)
assert(grid:Button(0, 2):GetAlpha() == 1)

-- Sections, folded empties
def.section = function(_, _, item) return item and (item.equip and "gear" or "stuff") or "empty" end
def.order = function() return { { key = "gear", label = "Gear" }, { key = "stuff", label = "Stuff" }, { key = "empty", label = "Empty" } } end
def.foldEmpty, def.pack = true, true
grid:Layout()
assert(N() == 5, N())       -- a sword, three stacks and one slot for all empty ones
assert(grid:Button(0, 5):IsShown() and not grid:Button(0, 6):IsShown())

-- In combat everything stays where it is and what's new is added at the end
moved = 0
T.combat = true
T.Give(0, 2, nil)
T.Give(1, 1, { 2 }); T.run(1)
assert(grid:Button(1, 1):IsShown() and grid:Button(0, 2):IsShown() and grid.stale and moved >= 1, moved)
T.combat = false
T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(not grid.stale and grid:Button(0, 2):IsShown() and grid:Button(1, 1):IsShown() and N() == 5, "the first empty slot is 0:2 now")

-- The same while the mouse is there: a click meant for one item doesn't hit the next
grid.IsMouseOver = function() return true end
T.Give(0, 1, nil); T.run(2)
assert(grid.stale and grid:Button(0, 1):IsShown())
grid.IsMouseOver = function() return false end
T.run(1)
assert(not grid.stale)

-- From the bottom
def.bottom = true
grid:Layout()
assert((grid:Button(1, 1):GetPoint()) == "BOTTOMLEFT")

-- Something else than bags
local other = G.NewGrid(UIParent, { bags = { 1 }, other = true, slots = function() return 3 end, columns = 3,
    read = function(_, s) return s == 1 and b2 or nil end, make = function(h, s) local n = CreateFrame("Button", nil, h); n:SetID(s); return n end })
other:Layout()
assert(other.items == 1 and N() == 4, N())

-- 200 slots, redrawn often
T.Bags(items, { [0] = { size = 200 } })
for s = 1, 180 do T.bags[0][s] = { s % 3 + 1, 1 } end
local big = G.NewGrid(UIParent, { bags = { 0 }, columns = 20 })
G.Dirty(); big:Layout()
local t = os.clock()
for i = 1, 20 do T.bags[0][i][2] = i + 1; T.fire("BAG_UPDATE", 0); big:Refresh() end
t = (os.clock() - t) / 20 * 1000
assert(t < 40, ("a redraw took %.1f ms"):format(t))
