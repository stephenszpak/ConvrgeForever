-- before: ConvrgeForeverDB = { modules = { hud = true, gold = false, stash = true } }; EllesmereUI = { RegisterSkin = function() end }
-- The Modules page: every module and feature once, lines that fit, counts, and what waits for a reload.
local CF, W = CF_NS, CF_NS.W
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
CF.Open("general", "general"); T.run(1)
local page
for _, f in ipairs(T.frames) do if f.rows and f.off and f.reload and f.Layout then page = f end end
page:SetSize(555, 440)

local rows, seen = {}, {}
for _, r in ipairs(page.rows) do assert(not rows[r.m.key], r.m.key .. " twice"); rows[r.m.key] = r end
for _, key in ipairs(CF.moduleOrder) do
    local m, r = CF.modules[key], rows[key]
    assert(r, key .. " isn't there")
    assert(m.short and #m.short <= 50, key .. ": a line of its own, at most 50 letters")
    assert(m.description and #m.description > #m.short, key)
    for _, c in ipairs(r.features) do assert(not seen[c.feature], c.feature.key .. " twice"); seen[c.feature] = true end
    for _, f in ipairs(m.features or {}) do assert(seen[f], key .. "/" .. f.key .. " isn't there") end
end

-- Many features stand under the names of the pages they're on, few in one go
local hud = rows.hud
assert(#hud.parts == 6 and hud.parts[1].title._text == "Threat" and hud.parts[1].switches[1].feature.page == "threat")
for _, p in ipairs(hud.parts) do for _, c in ipairs(p.switches) do assert(c.feature.page == p.switches[1].feature.page) end end
assert(#rows.gear.parts == 1 and not rows.gear.parts[1].title)

-- Opening one
assert(not hud.features[1]:IsShown())
hud.head:Click(); assert(hud.open and hud.features[1]:IsShown() and hud.go:IsShown() and hud:GetHeight() > 200)
hud.head:Click(); assert(not hud.open and not hud.go:IsShown() and hud:GetHeight() == 50)

-- Counts, and nothing waiting
assert(hud.status._text == "0 of " .. #hud.features .. " on", hud.status._text)
assert(rows.gold.status._text == "off" and rows.stash.status._text == "on")
assert(page.note._text == "No reload needed." and not page.reload:IsShown())
hud.head:Click(); hud.features[1]:Click()
assert(CF:Feature("hud", hud.features[1].feature.key).active and hud.status._text == "1 of " .. #hud.features .. " on")

-- A module switched waits for a reload, by name; switched back it doesn't
rows.gold.check:Click()
assert(rows.gold.status._text:find("reload to apply") and page.reload:IsShown() and page.note._text:find("Reload to apply: Gold|r"), page.note._text)
rows.gold.check:Click()
assert(rows.gold.status._text == "off" and not page.reload:IsShown())
-- A feature brings its module along
assert(CF.db.modules.market == false)
rows.market.features[1]:Click()
assert(CF.db.modules.market == true and page.note._text:find("Market"))
for _, key in ipairs({ "gear", "best", "bags" }) do rows[key].check:Click() end
assert(page.note._text:find("and 2 more"), page.note._text)

-- The switches of a row never run into each other
CF.RefreshCurrent()
for _, w in ipairs({ 520, 700, 900 }) do
    for _, r in pairs(rows) do
        r.open = true; r:Layout(w)
        for _, p in ipairs(r.parts) do
            local x, y = -99, nil
            for _, c in ipairs(p.switches) do
                local _, _, _, at, down = c:GetPoint(1)
                assert(at + c:GetWidth() <= w, r.m.key)
                if down == y then assert(at >= x + 20, c.feature.key .. " runs into the one before it") end
                x, y = at + c:GetWidth(), down
            end
        end
    end
end

-- A module without features opens its page; one with them has a way there
rows.stash.head:Click()
assert(not page:IsVisible())
CF.Open("general", "general")
hud.go:Click(); assert(not page:IsVisible())

-- EllesmereUI doing the same jobs: a choice for each, in a box that goes away
local clashes = {}
CF.Overlaps.Conflicts = function() return clashes end
CF.Overlaps.Label = function(e) return e.name end
CF.Open("general", "general")
assert(not page.pairBox:IsShown())
clashes = { { name = "XP Bar" }, { name = "Crosshair" } }
CF.RefreshCurrent(); assert(page.pairBox:IsShown() and page.pairs[2]:IsShown() and page.pairs[2].text._text == "Crosshair")
clashes = { clashes[1] }; CF.RefreshCurrent(); assert(page.pairs[1]:IsShown() and not page.pairs[2]:IsShown())
clashes = {}; CF.RefreshCurrent(); assert(not page.pairBox:IsShown())
