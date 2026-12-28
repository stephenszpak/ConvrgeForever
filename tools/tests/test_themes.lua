-- before: ConvrgeForeverDB = { modules = { qol = true }, general = { accent = { 0.9, 0.1, 0.2 } } }
-- Themes: repainted live, your own accent wins, fonts fall back, EllesmereUI's skin comes first.
local CF, W, Th = CF_NS, CF_NS.W, CF_NS.Themes
local old = CreateFrame
CreateFrame = function(...)
    local f = old(...)
    f.SetBackdropColor = function(self, ...) self.bg = { ... } end
    f.SetBackdropBorderColor = function(self, ...) self.edge = { ... } end
    return f
end
CreateColor = function(...) return { ... } end

local function Near(a, r, g, b) return math.abs(a[1] - r) < 0.002 and math.abs(a[2] - g) < 0.002 and math.abs(a[3] - b) < 0.002 end
local keys = {}
assert(Th.list[1].key == "charcoal" and Th.Get() == Th.list[1] and #Th.list >= 6)
for _, t in ipairs(Th.list) do
    assert(not keys[t.key], "two themes called " .. t.key); keys[t.key] = true
    for _, c in ipairs({ "bg", "panel", "border", "accent", "accent2" }) do assert(#t[c] == 3, t.key .. " " .. c) end
    for i = 1, 3 do assert(t.bg[i] <= t.panel[i] and t.panel[i] <= t.border[i], t.key .. " goes from dark to light") end
end
assert(Th.Get("nothing") == Th.list[1])

T.fire("PLAYER_LOGIN")
T.run(1)
local r = W.Accent()
assert(r == 0.9, "a saved accent color wins")
Th.Use("slate")
for _, grey in ipairs({ 0.04, 0.067, 0.09, 0.11, 0.18, 0.22, 0.3 }) do
    assert(Near({ W.Shade(grey) }, grey, grey, grey), "Slate is what it always was")
end

CF.Open("general", "look")
CF.Open("qol", "vendors")
local win = ConvrgeForeverFrame
assert(Near(win.bg, 0.067, 0.067, 0.067) and win.bg[4] == 0.97)
local red = CreateFrame("Frame"); W.Flat(red, 1, 0, 0, 1, 0, 0, 0, 1)
local bar = CF.Display.Bar(UIParent)
Th.Use("tidepool")
local t = Th.Get()
assert(t.key == "tidepool" and Near(win.bg, unpack(t.bg)) and win.bg[4] == 0.97, "the window follows at once")
assert(red.bg[1] == 1 and red.edge[1] == 0, "real colors and black stay")
assert(Near(bar.bg, W.Shade(0.04)) and bar.bg[4] == 0.75, "so do our bars")
assert(W.Accent() == 0.9, "still your own accent")
CF.db.general.accent = nil
assert(W.AccentFrom() == "class" and W.Accent() == RAID_CLASS_COLORS[select(2, UnitClass("player"))].r, "your class's by default")
CF.db.general.accentFrom = "theme"
assert(W.Accent() == t.accent[1], "or the theme's")

-- Gradient: made when wanted, hidden after.
CF.db.general.gradient = true
W.ApplyTheme()
CF.db.general.gradient = nil
W.ApplyTheme()

-- Fonts
local GAME, OURS = "Fonts\\FRIZQT__.TTF", "Interface\\AddOns\\ConvrgeForever\\Media\\BarlowSemiCondensed-"
assert(W.FontPath() == GAME and W.FontPath("title") == GAME and W.Fonts()[1].path == GAME)
STANDARD_TEXT_FONT = "eui.ttf"; assert(W.Fonts()[1].path == GAME, "whatever another addon makes of the game's"); STANDARD_TEXT_FONT = GAME
local head = W.Text(UIParent, 20, 1, 1, 1, "title")
assert(head:GetFont() == W.FontPath("title") and W.Text(UIParent, 12):GetFont() == W.FontPath())
LibStub = function(name) return name == "LibSharedMedia-3.0" and {
    List = function() return { "Morpheus", "Pretty", "Broken" } end,
    Fetch = function(_, _, n) return "Interface\\Fonts\\" .. n .. ".ttf" end } or nil end
local names = {}
for _, f in ipairs(W.Fonts()) do assert(not names[f.name], "twice: " .. f.name); names[f.name] = f.path end
assert(names.Pretty and names["Friz Quadrata"])
CF.db.general.font = "Barlow Semi Condensed"
W.ApplyTheme()
assert(W.FontPath() == OURS .. "Regular.ttf" and head:GetFont() == OURS .. "SemiBold.ttf" and bar.label:GetFont() == W.FontPath(), "ours has weights")
CF.db.general.font = "Pretty"
W.ApplyTheme()
assert(W.FontPath() == "Interface\\Fonts\\Pretty.ttf" and CF.Display.Look().font == W.FontPath())
assert(bar.label:GetFont() == W.FontPath() and head:GetFont() == W.FontPath(), "a font you picked is for everything")
CF.db.general.font = "From an addon that's gone"
W.ApplyTheme()
assert(W.FontPath() == GAME and head:GetFont() == W.FontPath("title"))
CF.Open("general", "look")

-- The picker: cancelling goes back to the theme's own, not a copy of it.
local given
ColorPickerFrame = { SetupColorPickerAndShow = function(_, info) given = info end, GetColorRGB = function() return 0.5, 0.6, 0.7 end }
for _, f in ipairs(T.frames) do if f.text and f.text._text == "Any color" then f:Click() end end
given.swatchFunc()
assert(CF.db.general.accent[2] == 0.6)
given.cancelFunc()
assert(CF.db.general.accent == nil)

-- Part of profiles
CF.db.general.gradient = true
CF.Profiles.New("Plain", {})
CF.Profiles.Use("Plain")
assert(CF.db.general.theme == nil and CF.db.general.gradient == nil and Th.Get().key == "charcoal" and CF.db.general.accentFrom == nil)
CF.Profiles.Use("Default")
assert(CF.db.general.theme == "tidepool" and CF.db.general.gradient == true and CF.db.general.accentFrom == "theme")

-- EllesmereUI's skin: its frames are left alone, the rest goes back to neutral greys.
W.skin = { IsEnabled = function() return true end, GetAccentColor = function() return 0.1, 0.2, 0.3 end,
    GetFont = function() return "eui.ttf", "" end, GetPanelColor = function() return 0.1, 0.1, 0.1, 1 end,
    Shell = function() end, Button = function() end, EditBox = function() end, Font = function() end }
CF.db.general.accentFrom = nil
local mine = W.Accent()
assert(W.EUIThere() and not W.EUI() and W.FontPath() ~= "eui.ttf" and CF.Display.Look().style == "plain", "our own look with EllesmereUI on")
assert(CF.Display.Look("eui").font == "eui.ttf" and CF.Display.Look("eui").accent[1] == 0.1, "unless a widget asks for theirs by name")
CF.Open("general", "look")
local ask
for _, f in ipairs(T.frames) do if f.label and f.label._text == "Use EllesmereUI's look" then ask = f end end
assert(ask:IsShown()); ask:Click(); assert(not W.EUI(), "asks first: it takes a reload")
CF.db.general.euiLook = true
assert(W.EUI() and W.Accent() == 0.1 and mine ~= 0.1)
CF.db.general.accentFrom = "class"; assert(W.Accent() == mine, "your class's can be picked there too")
CF.db.general.accentFrom = nil
local card = CreateFrame("Frame"); W.Flat(card, 0.11, 0.11, 0.11, 1, 0.22, 0.22, 0.22, 1)
W.ApplySkin(win)
win.bg = nil
W.FireSkinChanged()
assert(win.bg == nil, "theirs to paint")
local h = Th.list[1].panel; assert(Near(card.bg, h[1], h[2], h[3]) and W.Accent() == 0.1)
CF.Open("general", "look")

-- An accent of your own wins over EllesmereUI's too, and a dark one is brighter as text.
CF.db.general.accent = nil
assert(W.Accent() == 0.1 and CF.Display.Look().accent[1] == 0.1)
local picked
for _, f in ipairs(T.frames) do if f.color and f.color.name == "Horde red" then picked = f end end
picked:Click()
assert(W.Accent() == 0.70 and CF.Display.Look().accent[1] == 0.70)
local tr, tg = W.AccentForText(); assert(tr > 0.9 and tg < 0.35, "still red, only brighter")
CF.db.general.accent = { 0.31, 0.76, 0.97 }; assert(W.AccentForText() == 0.31, "bright ones stay as they are")
CF.db.general.accent = { 0, 0, 0.4 }; local dr, _, db = W.AccentForText(); assert(dr > 0.2 and db > 0.9)
CF.db.general.accent = { 0, 0, 0 }; assert(W.AccentForText() == 0.5)
CF.db.general.accent = nil
CF.Open("general", "look")

-- A choice as one button: a menu, or the next one without menus.
do
    local W, v = CF_NS.W, "b"
    local list = { { "a", "Alpha" }, { "b", "Beta" } }
    local p = W.Pick(UIParent, "Pick", list, function() return v end, function(x) v = x end)
    local menu, picked = MenuUtil, nil
    MenuUtil = nil
    p.button:GetScript("OnClick")(p.button)
    assert(v == "a" and p.button.text:GetText():find("Alpha"))
    MenuUtil = { CreateContextMenu = function(_, fill)
        fill(nil, { CreateRadio = function(_, text, is, choose) if text == "Beta" then assert(not is()); choose() end end })
    end }
    p.button:GetScript("OnClick")(p.button)
    assert(v == "b")
    MenuUtil = menu
end
