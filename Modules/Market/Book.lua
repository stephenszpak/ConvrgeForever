-- Market's big window (/cf ledger, /cf chart, /cf worth, /cf materials): the pages that need room, with a row of
-- them at the bottom. The panel at the auction house has the same row.
--
--   A.Book{ key, label, order, build, show, hide, when, feature }   a page. build runs once, the first time it's opened.
--   A.OpenBook(key)      opens the window at it; returns the page. When its feature is off: the settings, and says so
--   A.Books()            the ones there are now
--   A.Plot(parent)       a line over time: :Set(points, form) with points = { { label, value }, ... }; form(value) is
--                        the text beside the scale and in the tooltip
--   A.Pen                what charts are drawn with: .Start(c), .Line, .Box, .Label on c.plot, used again each time

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W = CF.W
local floor, max, min, huge = math.floor, math.max, math.min, math.huge

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local Pen = {}
A.Pen = Pen

local MAKE = {
    lines = function(c) return c.plot:CreateLine(nil, "ARTWORK") end,
    bars = function(c) return c.plot:CreateTexture(nil, "BORDER") end,
    texts = function(c) return W.Text(c.plot, 10, 0.6, 0.63, 0.67) end,
}
function Pen.Ready(c) c.lines, c.bars, c.texts, c.hovers = { used = 0 }, { used = 0 }, { used = 0 }, {} end
function Pen.Start(c)
    for name in pairs(MAKE) do
        c[name].used = 0
        for _, o in ipairs(c[name]) do o:Hide() end
    end
    for _, h in ipairs(c.hovers) do h:Hide() end
end
local function Take(c, name)
    local pool = c[name]
    pool.used = pool.used + 1
    local o = pool[pool.used]
    if not o then o = MAKE[name](c); pool[pool.used] = o end
    o:Show()
    return o
end
function Pen.Line(c, x1, y1, x2, y2, thick, color, alpha)
    local l = Take(c, "lines")
    l:SetThickness(thick)
    l:SetColorTexture(color[1], color[2], color[3], alpha or 1)
    l:SetStartPoint("BOTTOMLEFT", c.plot, x1, y1)
    l:SetEndPoint("BOTTOMLEFT", c.plot, x2, y2)
end
function Pen.Box(c, x, y, w, h, color, alpha)
    local b = Take(c, "bars")
    b:SetColorTexture(color[1], color[2], color[3], alpha or 1)
    b:ClearAllPoints()
    b:SetPoint("BOTTOMLEFT", c.plot, "BOTTOMLEFT", x, y)
    b:SetSize(max(1, w), max(1, h))
end
function Pen.Label(c, text, point, x, y, color)
    local t = Take(c, "texts")
    t:ClearAllPoints()
    t:SetPoint(point, c.plot, "BOTTOMLEFT", x, y)
    t:SetText(text)
    t:SetTextColor(unpack(color or { 0.6, 0.63, 0.67 }))
end

local GOLD = { 1, 0.80, 0.22 }
local function DrawPlot(c)
    Pen.Start(c)
    local points = c.points or {}
    local width, height = c.plot:GetWidth(), c.plot:GetHeight()
    c.empty:SetShown(#points < 2)
    if #points < 2 or width < 40 or height < 30 then return end
    local lo, hi = huge, -huge
    for _, p in ipairs(points) do lo, hi = min(lo, p[2]), max(hi, p[2]) end
    local room = hi > lo and (hi - lo) * 0.08 or max(1, math.abs(hi) * 0.1)
    lo, hi = lo - room, hi + room
    local step = width / #points
    local function X(i) return (i - 0.5) * step end
    local function Y(v) return (v - lo) / (hi - lo) * height end
    for i = 0, 2 do
        local v = lo + (hi - lo) * i / 2
        Pen.Box(c, 0, Y(v), width, 1, { 1, 1, 1 }, 0.07)
        Pen.Label(c, c.form(v, true), "RIGHT", -6, Y(v))
    end
    Pen.Label(c, points[1][1], "TOPLEFT", 0, -4)
    Pen.Label(c, points[#points][1], "TOPRIGHT", width, -4)
    for i, p in ipairs(points) do
        if i > 1 then Pen.Line(c, X(i - 1), Y(points[i - 1][2]), X(i), Y(p[2]), 2, GOLD) end
        if step >= 7 then Pen.Box(c, X(i) - 2, Y(p[2]) - 2, 4, 4, GOLD) end
        local h = c.hovers[i]
        if not h then
            h = CreateFrame("Frame", nil, c.plot)
            h.light = h:CreateTexture(nil, "BACKGROUND")
            h.light:SetAllPoints()
            h.light:SetColorTexture(1, 1, 1, 0.07)
            h.light:Hide()
            h:EnableMouse(true)
            h:SetScript("OnEnter", function(self)
                self.light:Show()
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(self.point[1], 1, 1, 1)
                GameTooltip:AddLine(c.form(self.point[2]), 1, 0.82, 0.25)
                GameTooltip:Show()
            end)
            h:SetScript("OnLeave", function(self) self.light:Hide(); GameTooltip_Hide() end)
            c.hovers[i] = h
        end
        h.point = p
        h:ClearAllPoints()
        h:SetPoint("BOTTOMLEFT", (i - 1) * step, 0)
        h:SetSize(step, height)
        h:Show()
    end
end

function A.Plot(parent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    Pen.Ready(c)
    c.plot = CreateFrame("Frame", nil, c)
    c.plot:SetPoint("TOPLEFT", 74, -28)
    c.plot:SetPoint("BOTTOMRIGHT", -12, 20)
    c.title = W.Text(c, 11, 0.6, 0.63, 0.67)
    c.title:SetPoint("TOPLEFT", 10, -8)
    c.note = W.Text(c, 11, 0.6, 0.63, 0.67)
    c.note:SetPoint("TOPRIGHT", -10, -8)
    c.note:SetJustifyH("RIGHT")
    c.empty = W.Text(c, 12, 0.55, 0.58, 0.62)
    c.empty:SetPoint("CENTER")
    c.form = tostring
    function c:Set(points, form) self.points, self.form = points, form or self.form; DrawPlot(self) end
    c.plot:SetScript("OnSizeChanged", function() DrawPlot(c) end)
    return c
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local HEAD, W0, H0, LEAST_W, LEAST_H = 62, 1000, 630, 800, 500
local books, bookBy, win = {}, {}, nil

function A.Book(def)
    books[#books + 1], bookBy[def.key] = def, def
    table.sort(books, function(a, b) return a.order < b.order end)
end
function A.Books()
    local out = {}
    for _, b in ipairs(books) do if b.when() then out[#out + 1] = b end end
    return out
end

local function Status()
    local at, n = A.ScannedAt(), 0
    A.EachPrice(function() n = n + 1 end)
    win.status:SetText(n == 0 and W.C(W.YELLOW, "No prices yet: scan at the auction house")
        or ("%s  ·  %s items priced"):format(at and "Prices from " .. A.Age(at) .. " ago" or "Prices from searches", BreakUpLargeNumbers and BreakUpLargeNumbers(n) or n))
end

local function Turn(key)
    for _, b in ipairs(books) do
        local page, on = win.pages[b.key], b.key == key
        if on and not page then
            page = CreateFrame("Frame", nil, win.body)
            page:SetAllPoints()
            win.pages[b.key] = page
            b.build(page)
        end
        if page then
            if page:IsShown() and not on and b.hide and win.at == b.key then b.hide(page) end
            page:SetShown(on)
        end
    end
    win.at = key
    local defs = {}
    for _, b in ipairs(books) do if b.when() or b.key == key then defs[#defs + 1] = { b.key, b.label } end end
    win.tabs:SetDefs(defs)
    win.tabs:Select(key)
    win.tabs:Place(win:GetWidth() - 60)
    W.ApplySkin()
    if bookBy[key].show then CF.Try("market page " .. key, bookBy[key].show, win.pages[key]) end
end

local function Make()
    local size = M.db.book or {}
    win = CreateFrame("Frame", "ConvrgeForeverMarketBook", UIParent, "BackdropTemplate")
    win:SetSize(min(max(LEAST_W, size.w or W0), UIParent:GetWidth() - 20), min(max(LEAST_H, size.h or H0), UIParent:GetHeight() - 20))
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:SetResizable(true)
    if win.SetResizeBounds then win:SetResizeBounds(LEAST_W, LEAST_H) end
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    W.Flat(win, 0.067, 0.067, 0.067, 0.98, 0.2, 0.2, 0.2, 1)
    win:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverMarketBook")
    win.painted = CreateFrame("Frame", nil, win)
    win.painted:SetPoint("TOPRIGHT")
    win.painted:SetSize(HEAD * 5, HEAD)
    win.art = W.Art(win.painted, "left")
    local over = CreateFrame("Frame", nil, win)
    over:SetPoint("TOPLEFT")
    over:SetPoint("TOPRIGHT")
    over:SetHeight(HEAD)
    over:SetFrameLevel(win:GetFrameLevel() + 6)
    local sign = W.Icon(over, "gold", 32, 1, 0.76, 0.36)
    sign:SetPoint("LEFT", 14, 0)
    win.title = W.Text(over, 19, 1, 1, 1, "title")
    win.title:SetPoint("TOPLEFT", 58, -12)
    win.title:SetText(M.title)
    win.sub = W.Text(over, 11, 0.62, 0.65, 0.69)
    win.sub:SetPoint("TOPLEFT", 58, -37)
    win.sub:SetText("What you bought and sold, what things cost over time, and what's worth gathering or making")
    win.close = W.IconButton(over, "close", 26, function() win:Hide() end)
    win.close:SetPoint("RIGHT", -10, 0)
    local gear = W.IconButton(over, "general", 26, function() CF.Open("market", "ledger") end, "Settings")
    gear:SetPoint("RIGHT", win.close, "LEFT", -2, 0)
    win.status = W.Text(over, 11, 0.8, 0.83, 0.87)
    win.status:SetPoint("RIGHT", gear, "LEFT", -10, 0)
    win.status:SetShadowOffset(1, -1)
    local line = W.Divider(win)
    line:SetPoint("TOPLEFT", 1, -HEAD)
    line:SetPoint("TOPRIGHT", -1, -HEAD)
    win.tabs = W.Tabs(win, {}, function(key) Turn(key) end)
    win.tabs:SetPoint("BOTTOMLEFT", 14, 12)
    win.body = CreateFrame("Frame", nil, win)
    win.body:SetPoint("TOPLEFT", 14, -HEAD - 12)
    win.body:SetPoint("BOTTOMRIGHT", -14, 50)
    win.pages = {}
    local grip = CreateFrame("Button", nil, win)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function()
        win:StopMovingOrSizing()
        M.db.book = { w = floor(win:GetWidth() + 0.5), h = floor(win:GetHeight() + 0.5) }
    end)
    win:SetScript("OnShow", function()
        win.art:Set(W.Screen(7963781), HEAD * 5, HEAD, 0.4)
        Status()
    end)
    win:SetScript("OnHide", function(self)
        self.art:Set(nil)
        local b = bookBy[self.at]
        if b and b.hide and self.pages[self.at] then b.hide(self.pages[self.at]) end
    end)
end

function A.OpenBook(key)
    local def = bookBy[key]
    if not def then return end
    if def.feature and not def.when() then
        CF.Open("market", "ledger")
        return CF.Print(("switch %s on first, on this page."):format(def.feature.label), M.title)
    end
    if not win then Make() end
    win:Show()
    if win.Raise then win:Raise() end
    Turn(key)
    return win.pages[key]
end
-- The files with the prices come later.
CF.On("PLAYER_LOGIN", function() A.OnPrices(function() if win and win:IsShown() then Status() end end) end)
