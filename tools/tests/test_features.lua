-- before: ConvrgeForeverDB = { modules = {}, demo = { features = { typed = { on = "yes", size = "big" } } } }
-- The feature registry and its cards.
local CF = CF_NS
local M = CF:NewModule("demo", { title = "Demo", defaults = {} })
local log = {}
local function L(s) log[#log + 1] = s end
CF:NewFeature("demo", {
    key = "one", label = "First thing", tip = "Does it.", page = "main", group = "Group A",
    options = {
        { key = "size", label = "Size", kind = "stepper", min = 1, max = 50, default = 10 },
        { key = "loud", label = "Loud", default = false },
        { key = "mode", label = "Mode", kind = "choice", choices = { { "a", "A much longer label" }, { "b", "B" } }, default = "a" },
        { key = "col", label = "Color", kind = "color", default = { 1, 0, 0 } },
        { key = "words", label = "Words", kind = "text", default = "inv", when = function(f) return f:Opt("loud") end },
        { label = "Press", kind = "button", click = function() L("press") end },
        { label = "Just so you know", kind = "note" },
    },
    events = { MAIL_SHOW = function(_, x) L("mail " .. tostring(x)) end },
    Enable = function(f) L("on"); f:Every(1, function() L("tick") end); f:After(2.5, function() L("after") end)
        f:Hook(nil, "DemoTarget", function(_, v) L("hook " .. v) end) end,
    Disable = function() L("off") end,
    Changed = function(f, k) L(k .. "=" .. tostring(f:Opt(k))) end,
})
CF:NewFeature("demo", { key = "typed", label = "Typed", page = "main", group = "Group B",
    options = { { key = "size", label = "Size", kind = "stepper", min = 1, max = 9, default = 4 } } })
CF:NewFeature("demo", { key = "bad", label = "Bad", page = "main", Enable = function() error("no") end,
    Disable = function() L("bad undone") end, events = { MAIL_SHOW = function() L("bad event") end } })
M.pages = { CF.FeaturePage("demo", { key = "main", label = "Main", note = "A note" }) }

assert(not pcall(CF.NewFeature, CF, "demo", { key = "x", label = "x", default = true }), "a feature may not start on")
assert(not pcall(CF.NewFeature, CF, "demo", { key = "one", label = "x" }), "no two with one key")

DemoTarget = function() end
T.fire("PLAYER_LOGIN")
local f, typed, bad = CF:Feature("demo", "one"), CF:Feature("demo", "typed"), CF:Feature("demo", "bad")
for _, x in ipairs({ f, typed, bad }) do assert(x.db.on == false and not x.active, x.key .. " started on") end
assert(typed:Opt("size") == 4, "a saved value of the wrong type goes back to the default")
T.fire("MAIL_SHOW", 0)
assert(#log == 0)

f:Set(true)
T.fire("MAIL_SHOW", 1)
DemoTarget("v")
f:SetOpt("size", 12)
T.run(3)
f:Set(false)
T.fire("MAIL_SHOW", 2)
DemoTarget("w")
T.run(3)
assert(table.concat(log, ",") == "on,mail 1,hook v,size=12,tick,tick,after,tick,off", table.concat(log, ","))
-- On again: one hook, not two, and no left-over timers.
log = {}
f:Set(true)
DemoTarget("x")
assert(table.concat(log, ",") == "on,hook x", table.concat(log, ","))
f:Set(false)
f:SetOpt("size", 10)
assert(#log == 3, "options of a switched-off feature don't call Changed")

log = {}
bad:Set(true)
assert(bad.failed and not bad.active and bad.db.on and table.concat(log, ",") == "bad undone")
T.fire("MAIL_SHOW", 3)
assert(#log == 1)
assert(CF.Report():find("bad (failed)", 1, true) and CF.Report():find("bad: ", 1, true))
T.errors = {}

-- Cards: the page opens, options appear when switched on, and the page gets longer.
CF.Open("demo", "main")
local page
for _, x in ipairs(T.frames) do if x.cards then page = x end end
assert(#page.cards == 3)
local short = page.scroll.body:GetHeight()
page.cards[1].switch:Click()
assert(f.db.on and #page.cards[1].options == 7)
assert(page.scroll.body:GetHeight() > short + 7 * 20)
page.cards[1].options[2].w:Click()
assert(f:Opt("loud") == true)
page.cards[1].options[6].w:Click()
-- Only the top bar opens and shuts a card; the rest of it takes no clicks
do
    local c = page.cards[1]
    assert(c.open and not c:GetScript("OnClick") and c.head:GetHeight() < c:GetHeight())
    assert(c.switch:GetFrameLevel() > c.head:GetFrameLevel(), "the switch is above the bar")
    c.head:Click(); assert(not c.open)
    c.head:Click(); assert(c.open)
end
assert(log[#log] == "press")
page.cards[1].switch:Click()
assert(not f.db.on and page.scroll.body:GetHeight() == short)

-- Switching one on from the General page works too.
CF.Open("general", "general")
-- Search finds a feature by name.
local hits = 0
for _, x in ipairs(CF.FeaturesOn(M, "main")) do if x.label == "First thing" then hits = hits + 1 end end
assert(hits == 1)

-- A new default reaches whoever still has the old one, once; a value somebody picked stays.
do
    local CF = CF_NS
    local m = { key = "x", db = { features = { a = { on = true, n = 5 }, b = { on = true, n = 7 } } }, features = {} }
    for _, k in ipairs({ "a", "b" }) do m.features[#m.features + 1] = { key = k, version = 2, options = { { key = "n", default = 9, was = 5 } } } end
    CF.LoadFeatures(m)
    assert(m.db.features.a.n == 9 and m.db.features.b.n == 7 and m.db.features.a.on)
    m.db.features.a.n = 5; CF.LoadFeatures(m); assert(m.db.features.a.n == 5, "picked again after the change: theirs")
end
