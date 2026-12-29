-- before: ConvrgeForeverDB = { modules = { hud = true, progress = true, training = true, class = true } }
-- The preview beside a feature's settings: a copy that follows the options, on or off, and leaves the real thing alone.
local CF, W, P = CF_NS, CF_NS.W, CF_NS.Preview
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)

-- Every feature with one can be drawn while it's off, with all its options turned about, and makes nothing of its own
local stage = CreateFrame("Frame", nil, UIParent); stage:SetSize(300, 400)
local n = 0
for _, key in ipairs(CF.moduleOrder) do
    for _, f in ipairs(CF.modules[key].features or {}) do
        if f.Sample then
            n = n + 1
            assert(not f.active)
            local before = CF.DeepCopy(f.db)
            local entries = {}
            local reg = CF.Layout.Register
            CF.Layout.Register = function(k) entries[#entries + 1] = k end
            local c = f:Sample(stage)
            local function Look(what)
                c:Draw()
                local w, h
                if c.Size then w, h = c:Size() else w, h = c.frame:GetSize() end
                assert(w > 0 and h > 0, f.key .. " has no size with " .. what)
                if c.Tick then for i = 0, 40 do c:Tick(100 + i * 0.4) end end
            end
            Look("its defaults")
            for _, o in ipairs(f.options) do
                local kind, was = o.kind or "check", f.db[o.key]
                if kind == "check" then f.db[o.key] = not was; Look(o.key)
                elseif kind == "stepper" then for _, v in ipairs({ o.min, o.max }) do f.db[o.key] = v; Look(o.key .. " " .. v) end
                elseif kind == "choice" then for _, v in ipairs(o.choices) do f.db[o.key] = v[1]; Look(o.key .. " " .. tostring(v[1])) end end
                if o.key then f.db[o.key] = was end
            end
            CF.Layout.Register = reg
            assert(#entries == 0, f.key .. ": a copy isn't something to move")
            for k, v in pairs(before) do assert(type(v) == "table" or f.db[k] == v, k) end
            assert(not f.active)
        end
    end
end
assert(n == 11, n)

-- On the page: beside the cards when there's room, of what was opened last
local function Card(key) for _, c in ipairs(T.frames) do if c.feature and c.feature.key == key and c.head and c:IsVisible() then return c end end end
CF.Open("hud", "cursor"); T.run(0.5)
local cross = Card("crosshair")
local page = cross:GetParent():GetParent():GetParent()
assert(page.cards)
page:SetSize(740, 600)
assert(not page.preview, "nothing open, nothing shown")
cross.head:Click()
assert(page.preview:IsShown() and page.preview.f.key == "crosshair")
Card("mouseRing").head:Click(); assert(page.preview.f.key == "mouseRing", "the one opened last")
Card("mouseRing").head:Click(); assert(page.preview.f.key == "crosshair", "and back")
page:SetSize(600, 600); page.Layout(); assert(not page.preview:IsShown(), "no room for it")
page:SetSize(740, 600); page.Layout(); assert(page.preview:IsShown())
cross.head:Click(); assert(not page.preview:IsShown())
cross.head:Click()

-- It follows a change at once, on or off, and only while it's looked at
local f, draws = cross.feature, 0
local draw = page.preview.Draw
page.preview.Draw = function(self) draws = draws + 1; return draw(self) end
f:SetOpt("length", 40); assert(draws == 1 and not f.active)
CF.Open("home"); f:SetOpt("length", 20); assert(draws == 1)
CF.Open("hud", "cursor"); page:SetSize(740, 600)

-- The real one stays where and as it is
CF:Feature("hud", "threat"):Set(true)
local m = CF:Feature("hud", "threat").meters[1]
CF.Open("hud", "threat"); T.run(0.5)
local c = Card("threat"); local q = c:GetParent():GetParent():GetParent(); q:SetSize(740, 600)
if not c.open then c.head:Click() else q.Layout() end
assert(q.preview:IsShown() and not m.preview and m.count == 0 and not m.panel:IsShown(), "no sample on the game screen")

-- A long flat bar is a strip above the settings, also in a small window; upright it goes beside them
CF.Open("progress", "bars"); T.run(0.5)
c = Card("xpBar"); q = c:GetParent():GetParent():GetParent(); q:SetSize(550, 440)
c.head:Click(); assert(q.preview:IsShown() and q.place == "strip")
c.feature:SetOpt("vertical", true); assert(q.place == 0 and not q.preview:IsShown())
q:SetSize(740, 440); q.Layout(); assert(type(q.place) == "number" and q.place > 200 and q.preview:IsShown())
c.feature:SetOpt("vertical", false); assert(q.place == "strip")
c.head:Click(); assert(q.place == 0 and not q.preview:IsShown())

-- One that errors says so and leaves the page alone
for i = #CF.log, 1, -1 do CF.log[i] = nil end
local bad = CF:Feature("progress", "groupXP")
bad.Sample = function() return { frame = CreateFrame("Frame"), Draw = function() error("on purpose") end } end
local handler = geterrorhandler
geterrorhandler = function() return function() end end
CF.Open("progress", "group"); T.run(0.2)
c = Card("groupXP"); q = c:GetParent():GetParent():GetParent(); q:SetSize(740, 600)
c.head:Click()
geterrorhandler = handler
assert(#CF.log == 1 and CF.log[1].text:find("on purpose") and q.preview.note._text:find("stopped by an error"))
wipe(T.errors)
