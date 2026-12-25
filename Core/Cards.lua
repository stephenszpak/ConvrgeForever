-- Setting cards: a scrolling page with a card per feature. A card is the switch,
-- what it does, and its options, which open when it's switched on or by the arrow.
-- A line under it says so when EllesmereUI does the same job (Overlaps.lua).
--
--   CF.FeaturePage(moduleKey, { key, label, note, extra = fn(page, y) })
--       a page for def.pages holding every feature whose `page` is that key;
--       note is shown at the top

local _, CF = ...
local W = CF.W

local PAD, GAP, ROW = 10, 8, 26

---------------------------------------------------------------------------
-- Options
---------------------------------------------------------------------------
local MAKE = {}

function MAKE.check(p, f, o)
    return W.Check(p, o.label, function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end, o.tip)
end
function MAKE.choice(p, f, o)
    local Make = W.ChoiceFits(o.label, o.choices, 480) and W.Choice or W.Pick
    local c = Make(p, o.label, o.choices, function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end)
    if o.tip then c:EnableMouse(true); W.Tooltip(c, o.tip) end
    return c
end
function MAKE.stepper(p, f, o)
    return W.Stepper(p, o.label, o.min, o.max, o.step or 1, o.big or (o.step or 1) * 10,
        function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end, nil, 170)
end
function MAKE.color(p, f, o)
    return W.Swatch(p, o.label, function() local c = f:Opt(o.key); return c[1], c[2], c[3] end,
        function(r, g, b) f:SetOpt(o.key, { r, g, b }) end)
end
function MAKE.text(p, f, o)
    local row = CreateFrame("Frame", nil, p)
    row:SetSize(420, 24)
    local l = W.Text(row, 12)
    l:SetPoint("LEFT")
    l:SetText(o.label)
    W.Note(o.label)
    row.box = W.EditBox(row, o.width or 220, o.placeholder, function(text)
        if text ~= f:Opt(o.key) then f:SetOpt(o.key, text) end
    end)
    row.box:SetPoint("LEFT", l, "RIGHT", 10, 0)
    if o.tip then W.Tooltip(row.box, o.tip) end
    row.Refresh = function() if not row.box:HasFocus() then row.box:SetText(f:Opt(o.key) or "") end end
    return row
end
function MAKE.button(p, f, o)
    local b = W.Button(p, o.label, o.width or 140, 22, function() CF.Try(f.key, o.click, f) end)
    if o.tip then W.Tooltip(b, o.tip) end
    W.Note(o.label)
    b.Refresh = function() end
    return b
end
function MAKE.note(p, _, o)
    local row = CreateFrame("Frame", nil, p)
    row:SetSize(420, 16)
    local t = W.Text(row, 11, 0.55, 0.55, 0.55)
    t:SetPoint("LEFT")
    t:SetText(o.label)
    row.Refresh = function() end
    return row
end

---------------------------------------------------------------------------
-- A card
---------------------------------------------------------------------------
local function MakeCard(parent, f, relayout)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.22, 0.22, 0.22, 1)
    c.feature = f
    c.switch = W.Check(c, f.label, function() return f.db and f.db.on end, function(v)
        f:Set(v)
        c.open = v and #(f.options or {}) > 0 or nil
    end, nil, function() relayout() end)
    c.switch:SetPoint("TOPLEFT", PAD, -8)
    c.state = W.Text(c, 11)
    c.state:SetPoint("LEFT", c.switch, "RIGHT", 10, 0)
    c.tip = W.Text(c, 11, 0.55, 0.55, 0.55)
    W.Span(c.tip, c, PAD + 22, 30, nil, 34)
    c.tip:SetText(f.tip or "")
    if f.tip then W.Note(f.tip) end

    -- EllesmereUI may have a switch for the same job
    local pair = CF.Overlaps.For(f.module.key, f.key)
    if pair then c.notice = CF.Overlaps.Notice(c, pair, function() relayout() end) end

    if #(f.options or {}) > 0 then
        c.arrow = CreateFrame("Button", nil, c)
        c.arrow:SetSize(28, 28)
        c.arrow:SetPoint("TOPRIGHT", -4, -4)
        c.arrow.text = W.Text(c.arrow, 14, 0.7, 0.7, 0.7)
        c.arrow.text:SetPoint("CENTER")
        c.arrow:SetScript("OnClick", function() c.open = not c.open; relayout() end)
        W.Tooltip(c.arrow, "Options")
        for _, o in ipairs(f.options) do W.Note(o.label) end
    end

    local function MakeOptions()
        c.options = {}
        for _, o in ipairs(f.options) do
            local make = assert(MAKE[o.kind or "check"], "no option kind " .. tostring(o.kind))
            c.options[#c.options + 1] = { w = make(c, f, o), o = o }
        end
        W.ApplySkin()
    end

    -- Lays the card out for a width and returns its height.
    function c:Layout(width)
        self:SetWidth(width)
        local tip = f.tip and math.max(12, self.tip:GetStringHeight()) or 0
        local y = 30 + tip + (f.tip and 8 or 0)
        if self.notice then y = y + self.notice:Place(PAD + 22, y, width - PAD - 56) end
        if self.open and not self.options then MakeOptions() end
        for _, e in ipairs(self.options or {}) do
            e.w:SetShown(self.open and true or false)
            if self.open then
                e.w:ClearAllPoints()
                e.w:SetPoint("TOPLEFT", PAD + 22, -y)
                y = y + ROW
            end
        end
        if self.open then y = y + 6 end
        self:SetHeight(y)
        return y
    end

    function c:Refresh()
        self.switch.Refresh()
        self.state:SetText(f.failed and W.C(W.RED, "stopped by an error, see /cf report") or "")
        if self.arrow then self.arrow.text:SetText(self.open and "-" or "+") end
        for _, e in ipairs(self.options or {}) do
            e.w.Refresh()
            local usable = not e.o.when or e.o.when(f)
            e.w:SetAlpha(usable and 1 or 0.4)
        end
    end
    return c
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
function CF.FeaturesOn(m, pageKey)
    local list = {}
    for _, f in ipairs(m.features or {}) do if f.page == pageKey then list[#list + 1] = f end end
    return list
end

function CF.FeaturePage(moduleKey, def)
    local page = { key = def.key, label = def.label, live = def.live }

    function page.build(p)
        local s = W.Scroll(p)
        s:SetAllPoints(p)
        p.scroll, p.cards, p.heads = s, {}, {}
        local body = s.body
        if def.note then
            p.note = W.Text(body, 11, 0.6, 0.6, 0.6)
            W.Span(p.note, body, 0, 0, nil, 6)
            p.note:SetText(def.note)
        end

        function p.Layout()
            local width = body:GetWidth()
            if not width or width <= 0 then return end
            local y = p.note and (p.note:GetStringHeight() + 12) or 0
            local group
            for _, c in ipairs(p.cards) do
                local g = c.feature.group
                if g and g ~= group then
                    p.heads[g] = p.heads[g] or W.Header(body, g)
                    if group then y = y + 6 end
                    p.heads[g]:ClearAllPoints()
                    p.heads[g]:SetPoint("TOPLEFT", 0, -y)
                    y = y + 22
                end
                group = g
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", 0, -y)
                y = y + c:Layout(width) + GAP
            end
            s:SetContentHeight(y)
        end
        local function Relayout()
            p.Layout()
            for _, c in ipairs(p.cards) do c:Refresh() end
        end

        for _, f in ipairs(CF.FeaturesOn(CF.modules[moduleKey], def.key)) do
            p.cards[#p.cards + 1] = MakeCard(body, f, Relayout)
        end
        body:HookScript("OnSizeChanged", function(_, w)
            if w ~= p.width then p.width = w; p.Layout() end   -- only width changes matter: we set the height
        end)
        p.Layout()
    end

    function page.refresh(p)
        p.Layout()
        for _, c in ipairs(p.cards) do c:Refresh() end
    end
    return page
end
