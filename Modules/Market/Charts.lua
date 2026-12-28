-- Market: price charts, and the page that looks an item up.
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

local Pen = A.Pen
local Line, Box, Label = Pen.Line, Pen.Box, Pen.Label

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
        if d.low then Two("Lowest price", A.Copper(d.low)) end
        if d.usual then Two("Usual price", A.Copper(d.usual)) end
        if d.n then Two("How many on sale", BreakUpLargeNumbers and BreakUpLargeNumbers(d.n) or tostring(d.n)) end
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
    Pen.Start(c)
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
    c.legend:SetText(("%s   %s   bars: how many on sale   %s you bought   %s you sold"):format(
        W.C(("%02x%02x%02x"):format(accent[1] * 255, accent[2] * 255, accent[3] * 255), "lowest price"), W.C("9e9e9e", "usual price"), W.C("66bfff", "B"), W.C("ffcc33", "S")))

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
    W.Flat(c, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    c:SetSize(360, 180)
    Pen.Ready(c)
    c.points, c.marks = {}, {}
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
    Row("Auction house, each", A.Copper(price))
    if price and (from or when) then Row("Price seen", ("%s%s"):format(when and A.Age(when) .. " ago" or "", from and (when and ", " or "") .. (FROM[from] or from) or "")) end
    Row(usual and days and ("Usual price, over %d days"):format(days) or "Usual price", usual and A.Copper(usual) or W.C(W.GREY, "too few days seen"))
    if price and usual and usual > 0 then
        local p = floor(price / usual * 100 - 100 + 0.5)
        Row("Compared with the usual price", p == 0 and "the same" or W.C(p < 0 and W.GREEN or W.YELLOW, ("%d%% %s"):format(math.abs(p), p < 0 and "lower" or "higher")))
    end
    local vendor = CF.Items.Vendor(id)
    if vendor and vendor > 0 then Row("Vendor pays you", A.Copper(vendor)) end

    local L = A.Ledger
    local paid, nPaid = L.Bought(key)
    local got, nGot = L.Sold(key)
    local sold, expired = L.Rate(key)
    if paid or got or sold + expired > 0 then
        Head("Your ledger")
        if paid then Row(("You bought %d, for each"):format(nPaid), A.Copper(paid)) end
        if got then Row(("You sold %d, for each after the cut"):format(nGot), A.Copper(got)) end
        if sold + expired > 0 then Row("Your auctions that sold", ("%d%% (%d of %d)"):format(sold / (sold + expired) * 100 + 0.5, sold, sold + expired)) end
    end

    Head("Where to get it")
    local n = #rows
    local asks = K.VendorPrice(id)
    if asks then Row("Vendor sells it for", A.Copper(asks)) end
    for i, r in ipairs(K.ByItem(id) or {}) do
        if i > 6 then break end
        local cost, unknown = K.Cost(r, 1)
        Row(("Make it (%s): %s"):format(K.LineName(r.line), r.name), #unknown == #r.reagents and W.C(W.GREY, "materials: no prices") or (#unknown > 0 and "materials over " or "materials ") .. A.Copper(cost / max(1, r.makes or 1)),
            function(tt)
                tt:SetText(r.name, 1, 1, 1)
                for _, g in ipairs(r.reagents) do tt:AddDoubleLine(g[2] .. " " .. A.NameOf(g[1]), K.Unit(g[1]) and A.Copper(K.Unit(g[1]) * g[2]) or "no price", 0.9, 0.9, 0.9, 1, 1, 1) end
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

local function Icon(key) return Plain(C_Item.GetItemIconByID(A.ItemID(key))) or 134400 end

-- The lists on the left: { { key, name }, ... }
local LISTS = {}
function LISTS.bags()
    local out, seen = {}, {}
    CF.Loot.EachStack(function(info)
        if CF.IsSecret(info.isBound) or info.isBound then return end
        local key = A.Key(Plain(info.hyperlink) or Plain(info.itemID))
        if key and not seen[key] then seen[key] = true; out[#out + 1] = { key, A.NameOf(key) } end
    end)
    table.sort(out, function(a, b)
        local x, y = A.PriceOf(a[1]) or -1, A.PriceOf(b[1]) or -1
        if x ~= y then return x > y end
        return a[2] < b[2]
    end)
    return out, "Nothing in your bags can be sold."
end
function LISTS.watched()
    local out = {}
    for _, x in ipairs(A.Watch and A.Watch.All() or {}) do out[#out + 1] = { x.key, x.name } end
    return out, "Nothing on your watch list yet. Set a price for an item here and press Watch."
end
function LISTS.traded()
    local out, seen = {}, {}
    for _, e in ipairs(A.Ledger.Entries()) do
        if e.key and not seen[e.key] and #out < 80 then seen[e.key] = true; out[#out + 1] = { e.key, e.name } end
    end
    return out, "What you buy and sell is listed here."
end

local Show
local function DrawItems(p)
    local text = p.search:GetText()
    local list, why
    if text ~= "" then list, why = A.FindItems(text), #text < 2 and "Two letters at least." or "Nothing we know the name of. Try the item's link or number."
    else list, why = LISTS[p.from]() end
    local rows = {}
    for i, t in ipairs(list) do
        local price = A.PriceOf(t[1])
        rows[i] = { title = t[2], icon = Icon(t[1]), itemID = A.ItemID(t[1]), value = price and A.Copper(price) or "", mark = p.key == t[1],
            onClick = function() GameTooltip:Hide(); p.search:ClearFocus(); Show(p, t[1]) end }
    end
    p.items:SetData(rows, why)
    p.lists:Select(text == "" and p.from or nil)
end

function Show(p, key)
    local other = p.key ~= key
    p.key = key
    p.right:Show()
    p.pick:Hide()
    p.title:SetText(A.NameOf(key))
    p.icon:SetTexture(Icon(key))
    local price, when = A.PriceOf(key)
    local usual = A.Average and A.Average(key, DAYS)
    p.now:SetText(price and A.Copper(price) .. " each" .. (when and W.C(W.GREY, "  ·  seen " .. A.Age(when) .. " ago") or "") or "No price known yet")
    local off = price and usual and usual > 0 and floor(price / usual * 100 - 100 + 0.5)
    p.off:SetText(off and off ~= 0 and W.C(off < 0 and W.GREEN or W.RED, ("%d%% %s its usual price"):format(math.abs(off), off < 0 and "below" or "above")) or usual and "At its usual price" or "")
    p.chart:Set(key, DAYS)
    p.list:SetData(Facts(key))
    local on = A.Watch ~= nil and A.Watch.On()
    for _, w in ipairs(p.watching) do w:SetShown(on) end
    if on then
        local e
        for _, x in ipairs(A.Watch.All()) do if x.key == key then e = x end end
        p.watch.text:SetText(A.Watch.Has(key) and "Change" or "Watch")
        if other then p.most:SetText(e and e.max and A.Buying.Coins(e.max) or price and A.Buying.Coins(floor(price * 0.9)) or "") end
    end
    DrawItems(p)
end

local function Build(p)
    p.from = "bags"
    local side = CreateFrame("Frame", nil, p, "BackdropTemplate")
    side:SetPoint("TOPLEFT")
    side:SetPoint("BOTTOMLEFT")
    side:SetWidth(272)
    W.Flat(side, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    p.lists = W.Tabs(side, { { "bags", "Your bags" }, { "watched", "Watched" }, { "traded", "Bought or sold" } }, function(key)
        p.from = key
        p.search:SetText("")
        DrawItems(p)
    end)
    p.lists.tight = true
    p.lists:SetPoint("TOPLEFT", 7, -7)
    p.lists:Place(262)
    p.search = W.EditBox(side, 260, "Any item: name, link or number", function() if p.items then DrawItems(p) end end)
    p.search:SetPoint("TOPLEFT", 7, -40)
    p.search:SetPoint("TOPRIGHT", -7, -40)
    p.items = W.Rows(side, 32, 10)
    p.items:SetPoint("TOPLEFT", 1, -70)
    p.items:SetPoint("BOTTOMRIGHT", -1, 2)

    p.pick = W.Text(p, 13, 0.6, 0.63, 0.67)
    p.pick:SetPoint("TOPLEFT", 296, -12)
    p.pick:SetText("Pick an item on the left, or search any.")
    local f = CreateFrame("Frame", nil, p)
    p.right = f
    f:SetPoint("TOPLEFT", 284, 0)
    f:SetPoint("BOTTOMRIGHT")
    f:Hide()
    p.icon = f:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(38, 38)
    p.icon:SetPoint("TOPLEFT")
    p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    p.title = W.Text(f, 15, 1, 1, 1, "title")
    p.title:SetPoint("TOPLEFT", 48, 0)
    p.title:SetPoint("TOPRIGHT", -290, 0)
    p.now = W.Text(f, 12, 0.85, 0.88, 0.92)
    p.now:SetPoint("TOPLEFT", 48, -23)
    p.off = W.Text(f, 11, 0.6, 0.63, 0.67)
    p.off:SetPoint("TOPLEFT", 48, -40)
    local l = W.Text(f, 11, 0.6, 0.63, 0.67)
    l:SetPoint("TOPRIGHT", -78, -1)
    l:SetText("Tell me at this price or less")
    p.watch = W.Primary(W.Button(f, "Watch", 72, 24, function()
        if not p.key then return end
        A.Watch.Add(p.key, A.Buying.Parse(p.most:GetText()))
        Show(p, p.key)
    end))
    p.watch:SetPoint("TOPRIGHT", 0, -17)
    p.most = W.MoneyBox(f)
    p.most:SetPoint("RIGHT", p.watch, "LEFT", -6, 0)
    p.watching = { l, p.watch, p.most }
    p.chart = A.Chart(f, nil, DAYS)
    p.chart:ClearAllPoints()
    p.chart:SetPoint("TOPLEFT", 0, -60)
    p.chart:SetPoint("TOPRIGHT", 0, -60)
    p.list = W.List(f, COLUMNS, 20, 7)
    p.list:SetPoint("BOTTOMLEFT")
    p.list:SetPoint("BOTTOMRIGHT")
    local function Place() p.chart:SetHeight(max(150, (f:GetHeight() - 68) * 0.56)); p.list:SetHeight(max(80, f:GetHeight() - 68 - p.chart:GetHeight())) end
    f:SetScript("OnSizeChanged", Place)
    Place()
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
    tip = "A page with what's in your bags, what you watch and what you traded, and any item you look up: its lowest and usual price and how many there were over the last 14 days, how far it is from usual, "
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
        if p:IsVisible() then
            if p.key then CF.Try("prices page", Show, p, p.key) else DrawItems(p) end
        end
    end
end
CF.On("PLAYER_LOGIN", function() if A.OnPrices then A.OnPrices(Again) end end)

A.Book({ key = "chart", label = "Price graph", order = 80, feature = feature, when = function() return feature.active end, build = Build,
    show = function(p) shown[p] = true; index = nil
        if not p.key then local first = LISTS[p.from]()[1]; if first then return Show(p, first[1]) end end
        if p.key then Show(p, p.key) else DrawItems(p) end
    end, hide = function(p) shown[p] = nil end })
A.Command("chart", function(rest)
    local list = rest ~= "" and A.FindItems(rest) or {}
    if list[1] then return A.OpenChart(list[1][1]) end
    A.OpenBook("chart")
end, "/cf chart <item> (its price over the last 14 days)")
