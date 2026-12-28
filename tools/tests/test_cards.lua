-- before: ConvrgeForeverDB = { modules = { hud = true, progress = true, best = true } }
-- Setting cards: their groups, chips, sliders, and colors on a switch's line. That every option of every feature is
-- on its card exactly once is checked as three classes in run.py.
local CF, W, G = CF_NS, CF_NS.W, CF_NS.OptionGroups
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)

-- Sorting: groups in their order, a color with its switch, notes with what follows, buttons with what's before them
local function F(options) return { key = "threat", module = { key = "hud" }, options = options } end
local f = F({ { label = "Try", kind = "button" }, { key = "title" }, { label = "About pets", kind = "note" }, { key = "pets" }, { label = "Pick", kind = "button" },
    { key = "mineOn" }, { key = "mineColor", kind = "color" }, { key = "raids", chip = "Raids" }, { key = "brandnew" }, { label = "The end", kind = "note" } })
local b = G.Of(f)
assert(#b == 6 and b[1].title == nil and b[1].items[1].o.label == "Try")
assert(b[2].title == "Show It In" and #b[2].chips == 1 and #b[2].items == 0)
assert(b[3].title == "Rows" and b[3].items[1].o.key == "title" and b[3].items[2].o.label == "About pets" and b[3].items[3].o.key == "pets" and b[3].items[4].o.label == "Pick")
assert(b[4].title == "Color" and #b[4].items == 1 and b[4].items[1].with.key == "mineColor")
assert(b[5].title == "More" and b[5].items[1].o.key == "brandnew" and b[6].items[1].o.label == "The end")
assert(G.Check(f):find("brandnew"))
local few = G.Of({ key = "x", module = { key = "y" }, options = { { key = "a" }, { key = "world", chip = "World" } } })
assert(#few == 2 and few[1].title == "Show It In" and few[2].title == nil and few[2].items[1].o.key == "a")

-- A card
local function Card(key) for _, c in ipairs(T.frames) do if c.feature and c.feature.key == key and c.head and c:IsVisible() then return c end end end
CF.Open("hud", "threat"); T.run(1)
local c = Card("threat")
assert(c and not c.open and not c.blocks and c.more:IsShown(), "shut, and nothing made yet")
assert(c.tip:IsShown() and c.tip:GetText() == c.feature.tip, "the whole description also while it's shut")
c.more:Click(); assert(c.open and #c.blocks == 5 and not c.feature.active, "can be set up while it's off")
c.head:Click(); assert(not c.open and not c.blocks[1].chips[1]:IsShown())
c.switch:Click(); assert(c.open and c.feature.active and c.blocks[1].chips[1]:IsShown())

-- Chips
local f = c.feature
local raids, alone
for _, w in ipairs(c.blocks[1].chips) do if w.text._text == "Raids" then raids = w elseif w.text._text == "Alone" then alone = w end end
raids:Click(); alone:Click()
assert(f:Opt("raids") == false and f:Opt("solo") == true)

-- A color beside its switch, dimmed until it counts
local pair
for _, e in ipairs(c.blocks[4].items) do if e.o.key == "mineOn" then pair = e end end
assert(pair.swatch and pair.swatch:GetAlpha() < 1)
pair.w:Click(); CF.RefreshCurrent(); assert(f:Opt("mineOn") and pair.swatch:GetAlpha() == 1)

-- Sliders: dragged a few writes a second, the last one always counts
local width
for _, e in ipairs(c.blocks[5].items) do if e.o.key == "width" then width = e.w end end
local writes, set = 0, f.SetOpt
f.SetOpt = function(self, k, v) if k == "width" then writes = writes + 1 end return set(self, k, v) end
for v = 210, 300, 10 do width.slider:Drag(v) end
assert(width.box:GetText() == "300" and writes == 0 and f:Opt("width") == 200)
T.run(0.2); assert(writes == 1 and f:Opt("width") == 300)
width.slider:Drag(320); width.slider:GetScript("OnMouseUp")(width.slider); assert(f:Opt("width") == 320 and writes == 2)
T.run(0.2); assert(writes == 2)
width.slider:SetValue(100); T.run(0.2); assert(f:Opt("width") == 320, "only by hand")

-- Typed: any number there is between the ends
local box = width.box
local focus = false
box.HasFocus = function() return focus end
local function Type(text, escape)
    focus = true; box:GetScript("OnEditFocusGained")(box); box:SetText(text)
    if escape then box.ClearFocus = function() end; box:GetScript("OnEscapePressed")(box) end
    focus = false; box:GetScript("OnEditFocusLost")(box)
end
Type("237"); assert(f:Opt("width") == 237 and box:GetText() == "237", "between the steps too")
Type("9999"); assert(f:Opt("width") == 400 and box:GetText() == "400")
Type("-5"); assert(f:Opt("width") == 100)
Type("abc"); assert(f:Opt("width") == 100 and box:GetText() == "100")
Type("300", true); assert(f:Opt("width") == 100 and box:GetText() == "100", "Escape leaves it")
width:GetScript("OnMouseWheel")(width, 1); assert(f:Opt("width") == 110)
IsShiftKeyDown = function() return true end
width:GetScript("OnMouseWheel")(width, 1); assert(f:Opt("width") == 160); IsShiftKeyDown = function() return false end
box:GetScript("OnArrowPressed")(box, "DOWN"); assert(f:Opt("width") == 150)

-- A slider with parts of a whole
local v = 0.5
local p = W.Slider(UIParent, "Part", 0, 1, 0.05, 0.2, function() return v end, function(x) v = x end)
p.box:SetText("0.333"); p.box:GetScript("OnEditFocusLost")(p.box); assert(v == 0.33)

-- The search finds a heading
CF.Open("home")
local found = CF.Search.Find({ { title = "Combat", order = 1, phrases = G.Titles(CF:Feature("hud", "crosshair")) } }, "out of reach")
assert(#found == 1)
