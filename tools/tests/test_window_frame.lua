-- before: ConvrgeForeverDB = { modules = { hud = true, best = true, gold = true, lfg = false, progress = true }, progress = { features = { xpBar = { on = true, theme = true, color = { 0.58, 0.38, 0.82 }, readyColor = { 0.95, 0.75, 0.2 }, restedColor = { 1, 0, 0 } }, repBar = { on = false } } } }
-- The window's rail and column: every module can be reached, counts, what's off, reload, and the accent of every class.
local CF, W = CF_NS, CF_NS.W
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(1)

-- The experience bar: blue for whoever had an older default, and nothing else touched
local xp = CF:Feature("progress", "xpBar")
assert(xp:Opt("theme") == false and xp:Opt("color")[3] == 0.93 and xp:Opt("readyColor")[1] == 0.95, "colors take a new default too")
assert(xp:Opt("restedColor")[1] == 1, "your own stay")
xp.db.version, xp.db.color, xp.db.readyColor = 2, { 0.890, 0.710, 0.361 }, { 0.525, 0.827, 0.569 }
CF.LoadFeatures(CF.modules.progress)
assert(xp:Opt("color")[3] == 0.93 and xp:Opt("readyColor")[1] == 0.95, "also from the first try of the redesign")
xp.db.version, xp.db.color = 2, { 0.1, 0.2, 0.3 }
CF.LoadFeatures(CF.modules.progress)
assert(xp:Opt("color")[1] == 0.1, "not a color of your own")

CF.Open("home")
local win = ConvrgeForeverFrame
local rail, rows = {}, {}
for _, f in ipairs(T.frames) do if f.mark and f.group and f.icon then rail[f.group] = f end end
local function Rows()
    wipe(rows)
    local n = 0
    for _, f in ipairs(T.frames) do if f.count and f.bg and f.section and f:IsVisible() then rows[f.page or f.section] = f; n = n + 1 end end
    return n
end
assert(Rows() == 0 and rail.home.mark:IsShown(), "Home has no column")
assert(rail.setup and not rail.other, "Other is only there when something is in it")

-- Every module with pages is in the column of one of them
local seen = {}
for group, b in pairs(rail) do
    b:Click()
    assert(b.mark:IsShown(), group)
    Rows()
    for key in pairs(rows) do assert(not seen[key], key .. " twice"); seen[key] = group end
end
for _, key in ipairs(CF.moduleOrder) do assert(not CF.modules[key].pages or seen[key], key .. " can't be reached") end
for _, def in ipairs(CF.generalPages) do assert(seen[def.key] == "setup", def.key) end

-- Counts follow the switches at once; what's off says so and still opens
rail.combat:Click(); Rows()
assert(rows.hud.count._text == "0/" .. #CF.modules.hud.features, rows.hud.count._text)
CF:Feature("hud", "threat"):Set(true)
assert(rows.hud.count._text:find("^1/"))
assert(rows.lfg.count._text == "off")
rows.lfg:Click()
assert(rows.lfg.bg:IsShown() and not rows.hud.bg:IsShown())
rail.world:Click(); rail.combat:Click(); Rows()
assert(rows.lfg.bg:IsShown(), "back to where you were in it")

-- A module switched: it says a reload is needed
assert(not CF.NeedsReload())
CF.db.modules.lfg = true; CF.RefreshCurrent()
assert(rows.lfg.count._text:find("reload"))
CF.db.modules.lfg = false; CF.RefreshCurrent()
assert(rows.lfg.count._text == "off")

-- Text on the accent can be read, for every class
local function Lin(v) return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
local function L(r, g, b) return 0.2126 * Lin(r) + 0.7152 * Lin(g) + 0.0722 * Lin(b) end
local function Contrast(a, b) if a < b then a, b = b, a end return (a + 0.05) / (b + 0.05) end
local class = UnitClass
for _, c in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
    UnitClass = function() return c, c, 1 end
    W.ApplyTheme()
    local r, g, b = W.Accent()
    assert(r == RAID_CLASS_COLORS[c].r and b == RAID_CLASS_COLORS[c].b, c)
    assert(Contrast(L(r, g, b), L(W.OnAccentText())) >= 4.5, c .. ": text on the accent")
    assert(Contrast(L(W.AccentForText()), L(W.Shade(0.067))) >= 4.5, c .. ": the accent as text")
    assert((W.OnAccentText() == 1) == (c == "SHAMAN"), c)
end
UnitClass = class

-- A main button drops the colors in its words
local b = W.Primary(W.Button(UIParent, "x", 100))
b.text:SetText("Buy |cffffd100Linen|r")
assert(b.text._text == "Buy Linen")
