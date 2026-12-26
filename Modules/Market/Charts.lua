-- The market: price charts, and the page that looks an item up.
--
--   A.Chart(parent, key, days)   a chart of A.History: the lowest and the usual price of each day as lines, how
--                                many there were as bars below them, and marks where you bought or sold it.
--                                Anchor it any size you like. :Set(key, days) shows something else
--   A.OpenChart(key)             the Prices page with that item
--   A.FindItems(text)            { { key, name }, ... } out of the items we have names for, up to 60
--
-- It stands on its own numbers: prices use one scale, the bars another one, said in the corner. The exact
-- numbers of a day are in the tooltip, and lowest and usual are told apart by thickness as well as color.

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W, Plain = CF.W, CF.Plain
local floor, max, min, huge = math.floor, math.max, math.min, math.huge

local DAY, DAYS = 86400, 14
local LEFT, RIGHT, TOP, FOOT, BARS = 58, 10, 24, 18, 0.24      -- the edges, and the share of the height the bars get
local USUAL, WAS_BOUGHT, WAS_SOLD = { 0.62, 0.62, 0.62 }, { 0.4, 0.75, 1 }, { 1, 0.8, 0.2 }

local function Today() return floor(time() / DAY) end
local function DayName(day) return date("%b %d", day * DAY + DAY / 2) end
local function Short(copper) return CF.Crafts.Short(copper) end

---------------------------------------------------------------------------
-- The chart
---------------------------------------------------------------------------
local charts = setmetatable({}, { __mode = "k" })

local function Pool(c, name, make)
    local pool = c[name]
    pool.used = pool.used + 1
    local o = pool[pool.used]
    if not o then o = make(c); pool[pool.used] = o end
    o:Show()
    return o
end

local function MakeLine(c) return c.plot:CreateLine(nil, "ARTWORK") end
local function MakeBar(c) return c.plot:CreateTexture(nil, "BORDER") end
local function MakeText(c) return W.Text(c.plot, 10, 0.6, 0.6, 0.6) end

local function Line(c, x1, y1, x2, y2, thick, color, alpha)
    local l = Pool(c, "lines", MakeLine)
    l:SetThickness(thick)
    l:SetColorTexture(color[1], color[2], color[3], alpha or 1)
    l:SetStartPoint("BOTTOMLEFT", c.plot, x1, y1)
    l:SetEndPoint("BOTTOMLEFT", c.plot, x2, y2)
end
local function Box(c, x, y, w, h, color, alpha)
    local b = Pool(c, "bars", MakeBar)
    b:SetColorTexture(color[1], color[2], color[3], alpha or 1)
    b:ClearAllPoints()
    b:SetPoint("BOTTOMLEFT", c.plot, "BOTTOMLEFT", x, y)
    b:SetSize(max(1, w), max(1, h))
end
local function Label(c, text, point, x, y, color)
    local t = Pool(c, "texts", MakeText)
    t:ClearAllPoints()
    t:SetPoint(point, c.plot, "BOTTOMLEFT", x, y)
    t:SetText(text)
    t:SetTextColor(unpack(color or { 0.6, 0.6, 0.6 }))
end

local function DayTip(self)
    local c = self.chart
    local d = c.points[self.day]
    local marks = c.marks[self.day]
    if not (d or marks) then return end
    self.light:Show()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(DayName(self.day), 1, 1, 1)
    local function Two(a, b) GameTooltip:AddDoubleLine(a, b, 0.7, 0.7, 0.7, 1, 1, 1) end
    if d then
        if d.low then Two("Lowest", A.Copper(d.low)) end
        if d.usual then Two("Usual", A.Copper(d.usual)) end
        if d.n then Two("How many there were", BreakUpLargeNumbers and BreakUpLargeNumbers(d.n) or tostring(d.n)) end
    else GameTooltip:AddLine("No price seen that day.", 0.7, 0.7, 0.7) end
    if marks then
        if marks.bought then Two("You bought " .. marks.bought.n, "each " .. A.Copper(marks.bought.each)) end
        if marks.sold then Two("You sold " .. marks.sold.n, "each " .. A.Copper(marks.sold.each)) end
    end
    GameTooltip:Show()
end

-- What you bought and sold on each day: { [day] = { bought = { n, each }, sold = ... } }, before the cut.
local function Marks(key, from)
    local out = {}
    for _, e in ipairs(A.Ledger.Entries({ key = key })) do
        local day = floor(e.t / DAY)
        if day >= from and e.copper and (e.kind == "bought" or e.kind == "sold") then
            out[day] = out[day] or {}
            local m = out[day][e.kind] or { n = 0, sum = 0 }
            out[day][e.kind] = m
            m.n, m.sum = m.n + e.n, m.sum + e.copper
            m.each = m.sum / m.n
        end
    end
    return out
end

local function Draw(c)
    for _, name in ipairs({ "lines", "bars", "texts" }) do
        c[name].used = 0
        for _, o in ipairs(c[name]) do o:Hide() end
    end
    for _, h in ipairs(c.hovers) do h:Hide() end
    c.points, c.marks = {}, {}
    local width, height = c:GetWidth() - LEFT - RIGHT, c:GetHeight() - TOP - FOOT
    if width < 40 or height < 40 then return end
    local last = Today()
    local first = last - c.days + 1
    local lo, hi, most, count = huge, 0, 0, 0
    for _, d in ipairs(c.key and A.History and A.History(c.key) or {}) do
        local day, low, usual, n = Plain(d[1]), Plain(d[2]), Plain(d[3]), Plain(d[4])
        if type(day) == "number" and day >= first and day <= last then
            low, usual, n = type(low) == "number" and low or nil, type(usual) == "number" and usual or nil, type(n) == "number" and n or nil
            c.points[day] = { low = low, usual = usual, n = n }
            count = count + 1
            lo, hi, most = min(lo, low or huge, usual or huge), max(hi, low or 0, usual or 0), max(most, n or 0)
        end
    end
    c.empty:SetShown(count == 0)
    c.legend:SetShown(count > 0)
    if c.key then c.marks = Marks(c.key, first) end
    if count == 0 or lo == huge then return end
    for _, m in pairs(c.marks) do for _, x in pairs(m) do lo, hi = min(lo, x.each), max(hi, x.each) end end
    -- Lines don't start at 0: the scale's numbers are beside it, and changes are what it's for.
    local room = hi > lo and (hi - lo) * 0.1 or max(1, hi * 0.1)
    lo, hi = max(0, lo - room), hi + room
    local floorY = height * BARS + 6
    local step = width / c.days
    local function X(day) return (day - first + 0.5) * step end
    local function Y(v) return floorY + (v - lo) / (hi - lo) * (height - floorY) end

    local accent = { W.Accent() }
    for i = 0, 2 do
        local v = lo + (hi - lo) * i / 2
        Box(c, 0, Y(v), width, 1, { 1, 1, 1 }, 0.07)
        Label(c, Short(v), "RIGHT", -6, Y(v))
    end
    for i = 0, c.days - 1, max(1, math.ceil(c.days / max(2, floor(width / 52)))) do Label(c, DayName(last - i), "TOP", X(last - i), -4) end
    if most > 0 then
        for day, d in pairs(c.points) do
            if d.n then Box(c, X(day) - step * 0.35, 0, step * 0.7, d.n / most * height * BARS, { 1, 1, 1 }, 0.16) end
        end
        Label(c, "most " .. (most >= 10000 and floor(most / 1000 + 0.5) .. "k" or most), "TOPRIGHT", -6, height * BARS + 3)
    end
    local function Series(field, thick, color)
        local before
        for day = first, last do
            local v = c.points[day] and c.points[day][field]
            if v then
                Box(c, X(day) - thick, Y(v) - thick, thick * 2, thick * 2, color)
                -- Days nobody looked are bridged, but faintly.
                if before then Line(c, X(before), Y(c.points[before][field]), X(day), Y(v), thick, color, day - before > 1 and 0.35 or 1) end
                before = day
            end
        end
    end
    Series("usual", 1, USUAL)
    Series("low", 2, accent)
    for day, m in pairs(c.marks) do
        if m.bought then Label(c, "B", "CENTER", X(day), Y(m.bought.each), WAS_BOUGHT) end
        if m.sold then Label(c, "S", "CENTER", X(day), Y(m.sold.each), WAS_SOLD) end
    end
    c.legend:SetText(("%s   %s   bars: how many   %s bought   %s sold"):format(
        W.C(("%02x%02x%02x"):format(accent[1] * 255, accent[2] * 255, accent[3] * 255), "lowest"), W.C("9e9e9e", "usual"), W.C("66bfff", "B"), W.C("ffcc33", "S")))

    for i = 1, c.days do
        local h = c.hovers[i]
        if not h then
            h = CreateFrame("Frame", nil, c.plot)
            h.chart = c
            h.light = h:CreateTexture(nil, "BACKGROUND")
            h.light:SetAllPoints()
            h.light:SetColorTexture(1, 1, 1, 0.06)
            h.light:Hide()
            h:EnableMouse(true)
            h:SetScript("OnEnter", DayTip)
            h:SetScript("OnLeave", function(self) self.light:Hide(); GameTooltip_Hide() end)
            c.hovers[i] = h
        end
        h.day = first + i - 1
        h:ClearAllPoints()
        h:SetPoint("BOTTOMLEFT", (i - 1) * step, 0)
        h:SetSize(step, height)
        h:Show()
    end
end

function A.Chart(parent, key, days)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.04, 0.04, 0.04, 1, 0.2, 0.2, 0.2, 1)
    c:SetSize(360, 180)
    c.lines, c.bars, c.texts, c.hovers, c.points, c.marks = { used = 0 }, { used = 0 }, { used = 0 }, {}, {}, {}
    c.plot = CreateFrame("Frame", nil, c)
    c.plot:SetPoint("TOPLEFT", LEFT, -TOP)
    c.plot:SetPoint("BOTTOMRIGHT", -RIGHT, FOOT)
    c.legend = W.Text(c, 10, 0.6, 0.6, 0.6)
    c.legend:SetPoint("TOPLEFT", 8, -7)
    c.legend:SetPoint("TOPRIGHT", -8, -7)
    c.empty = W.Text(c, 12, 0.55, 0.55, 0.55)
    c.empty:SetPoint("CENTER")
    c.empty:SetText("No prices seen for this yet.")
    function c:Set(k, d) self.key, self.days = k, d or self.days or DAYS; Draw(self) end
    c:SetScript("OnSizeChanged", function(self) if self.days then Draw(self) end end)
    charts[c] = true
    c:Set(key, days)
    return c
end

local function Redraw() for c in pairs(charts) do if c:IsVisible() then CF.Try("price chart", Draw, c) end end end
W.OnSkinChanged(Redraw)

---------------------------------------------------------------------------
-- Finding an item by its name
---------------------------------------------------------------------------
local index         -- { { key, name, lower }, ... }

local function Index()
    if index then return index end
    index = {}
    local has = {}
    local function Take(key, name)
        if key and not has[key] and type(name) == "string" and name ~= "" then
            has[key] = true
            index[#index + 1] = { key, name, name:lower() }
        end
    end
    for _, e in ipairs(A.Ledger.Entries()) do Take(e.key, e.name) end
    for _, t in ipairs(CF.MARKET_FARM or {}) do Take(t[1], t[2]) end
    local K = CF.Crafts
    local function Item(id, name) if id and not has[id] then Take(id, Plain(C_Item.GetItemNameByID(id)) or name) end end
    if A.EachPrice then A.EachPrice(function(key) Take(key, Plain(C_Item.GetItemNameByID(A.ItemID(key)))) end) end
    for _, line in ipairs(K.LINES) do
        for _, r in ipairs(K.List(line) or {}) do
            Item(r.item, r.name)
            for _, g in ipairs(r.reagents) do Item(g[1]) end
        end
    end
    table.sort(index, function(a, b) return a[2] < b[2] end)
    return index
end

function A.FindItems(text)
    text = strtrim(text or "")
    local key = A.Key(text)
    if key then return { { key, A.NameOf(key) } } end
    text = text:lower()
    local out, starts = {}, {}
    if #text < 2 then return out end
    for _, t in ipairs(Index()) do
        local at = t[3]:find(text, 1, true)
        if at == 1 then starts[#starts + 1] = t elseif at then out[#out + 1] = t end
    end
    for _, t in ipairs(out) do starts[#starts + 1] = t end
    local known = A.FindKey(strtrim(text))
    if #starts == 0 and known then starts[1] = { known, A.NameOf(known) } end
    for i = #starts, 61, -1 do starts[i] = nil end
    return starts
end

---------------------------------------------------------------------------
-- The Prices page
---------------------------------------------------------------------------
local COLUMNS = { { 150, "LEFT", flex = true }, { 120, "RIGHT" } }
local shown = {}
local feature

local FROM = { scan = "your scan", search = "a search", guild = "your guild", vendor = "a vendor" }

-- { text, value, tip, click } per line.
local function Facts(key)
    local rows, id, K = {}, A.ItemID(key), CF.Crafts
    local function Row(a, b, tip, click) rows[#rows + 1] = { cols = { a, b or "" }, tip = tip, onClick = click } end
    local function Head(a) rows[#rows + 1] = { cols = { a, "" }, r = 1, g = 0.8, b = 0.2 } end
    local price, when, from = A.PriceOf(key)
    local usual, days
    if A.Average then usual, days = A.Average(key, DAYS) end
    Row("Price now", A.Copper(price))
    if price and (from or when) then Row("  seen", ("%s%s"):format(when and A.Age(when) .. " ago" or "", from and (when and ", " or "") .. (FROM[from] or from) or "")) end
    Row(usual and days and ("Usual over %d days"):format(days) or "Usual price", usual and A.Copper(usual) or W.C(W.GREY, "too few days seen"))
    if price and usual and usual > 0 then
        local p = floor(price / usual * 100 - 100 + 0.5)
        Row("Against the usual", p == 0 and "the same" or W.C(p < 0 and W.GREEN or W.YELLOW, ("%d%% %s"):format(math.abs(p), p < 0 and "less" or "more")))
    end
    local vendor = CF.Items.Vendor(id)
    if vendor and vendor > 0 then Row("A vendor pays", A.Copper(vendor)) end

    local L = A.Ledger
    local paid, nPaid = L.Bought(key)
    local got, nGot = L.Sold(key)
    local sold, expired = L.Rate(key)
    if paid or got or sold + expired > 0 then
        Head("Your ledger")
        if paid then Row(("Bought %d, each"):format(nPaid), A.Copper(paid)) end
        if got then Row(("Sold %d, each after the cut"):format(nGot), A.Copper(got)) end
        if sold + expired > 0 then Row("Of those posted, sold", ("%d%% (%d of %d)"):format(sold / (sold + expired) * 100 + 0.5, sold, sold + expired)) end
    end

    Head("Where to get it")
    local n = #rows
    local asks = K.VendorPrice(id)
    if asks then Row("Vendors sell it", A.Copper(asks)) end
    for i, r in ipairs(K.ByItem(id) or {}) do
        if i > 6 then break end
        local cost, unknown = K.Cost(r, 1)
        Row(("%s: %s"):format(K.LineName(r.line), r.name), #unknown == #r.reagents and W.C(W.GREY, "cost not known") or (#unknown > 0 and "over " or "") .. A.Copper(cost / max(1, r.makes or 1)),
            function(tt)
                tt:SetText(r.name, 1, 1, 1)
                for _, g in ipairs(r.reagents) do tt:AddDoubleLine(g[2] .. " " .. A.NameOf(g[1]), K.Unit(g[1]) and A.Copper(K.Unit(g[1]) * g[2]) or "not known", 0.9, 0.9, 0.9, 1, 1, 1) end
                if K.OpenRecipes then tt:AddLine("Click: look at the recipe", 0.4, 0.8, 1) end
            end, K.OpenRecipes and CF.modules.crafts.running and function() K.OpenRecipes(r.line, r.name) end or nil)
    end
    local G = A.Gathering
    local where = G and G.Where(id)
    if where then
        for i, z in ipairs(where) do
            if i > 5 then break end
            Row(z.name, z.text, G.ZoneTip(z), function() G.Show(z.map) end)
        end
    elseif G and G.Kind(id) then
        G.When(function() if not G.Where(id) then return end for p in pairs(shown) do if p:IsVisible() and p.key == key then p.list:SetData(Facts(key)) end end end)
        Row("Looking up where it grows...", "")
    end
    if #rows == n then Row(W.C(W.GREY, "Not made or sold as far as we know: a drop, or a quest."), "") end
    return rows
end

local function Show(p, key)
    p.key = key
    p.picking = false
    p.title:SetText(A.NameOf(key))
    p.icon:SetTexture(Plain(C_Item.GetItemIconByID(A.ItemID(key))) or 134400)
    p.icon:Show()
    p.chart:Show()
    p.chart:Set(key, DAYS)
    p.list:ClearAllPoints()
    p.list:SetPoint("TOPLEFT", 0, -246)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
    p.list:SetData(Facts(key))
end

local function Pick(p, text)
    if text == "" then
        if p.key then Show(p, p.key) end
        return
    end
    local rows = {}
    for i, t in ipairs(A.FindItems(text)) do
        local price = A.PriceOf(t[1])
        rows[i] = { cols = { t[2], price and A.Copper(price) or W.C(W.GREY, "not known") }, itemID = A.ItemID(t[1]),
            onClick = function() GameTooltip:Hide(); p.search:SetText(""); p.search:ClearFocus(); Show(p, t[1]) end }
    end
    p.picking = true
    p.chart:Hide()
    p.icon:Hide()
    p.title:SetText("Which one?")
    p.list:ClearAllPoints()
    p.list:SetPoint("TOPLEFT", 0, -56)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
    p.list:SetData(rows, #text < 2 and "Two letters at least." or "Nothing we know the name of. Try the item's link or number.")
end

local function Build(p)
    p.search = W.EditBox(p, 260, "Item name, link or number", function(text) if p.list then Pick(p, text) end end)
    p.search:SetPoint("TOPLEFT")
    p.icon = p:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(18, 18)
    p.icon:SetPoint("TOPLEFT", 0, -32)
    p.icon:Hide()
    p.title = W.Text(p, 13, 1, 1, 1)
    p.title:SetPoint("TOPLEFT", 24, -34)
    p.title:SetPoint("TOPRIGHT", 0, -34)
    p.title:SetText("Look an item up, or shift-click one while the box is active.")
    p.chart = A.Chart(p, nil, DAYS)
    p.chart:ClearAllPoints()
    p.chart:SetPoint("TOPLEFT", 0, -56)
    p.chart:SetPoint("TOPRIGHT", 0, -56)
    p.chart:SetHeight(182)
    p.chart:Hide()
    p.list = W.List(p, COLUMNS, 20, 10)
    p.list:SetPoint("TOPLEFT", 0, -56)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
end

local wanted
function A.OpenChart(key)
    if not key then return end
    wanted = key
    local p = A.OpenBook("chart")
    if p and wanted then Show(p, wanted) end
    wanted = nil
end

feature = CF:NewFeature("market", {
    key = "charts", label = "Price charts", page = "ledger",
    tip = "A page to look an item up: its lowest and usual price and how many there were over the last 14 days, today against the usual, "
        .. "what you paid and got for it, and where it comes from. It shows what your scans have seen and searches for nothing.",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() A.OpenBook("chart") end, when = function(f) return f.active end },
    },
    Enable = function(f)
        -- Shift-clicked items go into the box while it's being typed in.
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if type(link) ~= "string" or not IsShiftKeyDown() then return end
            for p in pairs(shown) do
                if p:IsVisible() and p.search:HasFocus() then
                    local key = A.Key(link)
                    if key then p.search:SetText(""); p.search:ClearFocus(); Show(p, key) end
                end
            end
        end)
    end,
    Disable = function() index = nil end,
})

local function Again()
    for p in pairs(shown) do
        if p:IsVisible() and p.key and not p.picking then CF.Try("prices page", Show, p, p.key) end
    end
end
CF.On("PLAYER_LOGIN", function() if A.OnPrices then A.OnPrices(Again) end end)

A.Book({ key = "chart", label = "Charts", order = 80, feature = feature, when = function() return feature.active end, build = Build,
    show = function(p) shown[p] = true; index = nil; if p.key and not p.picking then Show(p, p.key) end end, hide = function(p) shown[p] = nil end })
A.Command("chart", function(rest)
    local list = rest ~= "" and A.FindItems(rest) or {}
    if list[1] then return A.OpenChart(list[1][1]) end
    A.OpenBook("chart")
end, "/cf chart <item> (its price over the last 14 days)")
