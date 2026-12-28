-- Setting cards: a scrolling page with a card per feature. Shut, a card is one line: what it's
-- called, what it does and its switch. Open, the whole explanation and its options in two columns.
-- Switching one on opens it. A line says so when EllesmereUI does the same job (Overlaps.lua).
--
--   CF.FeaturePage(moduleKey, { key, label, note })
--       a page for def.pages holding every feature whose `page` is that key;
--       note is shown at the top

local _, CF = ...
local W = CF.W

local PAD, GAP, ROW = 14, 6, 32
local HEAD = 40            -- a shut card
local TWO = 560            -- from this width on, options go in two columns

---------------------------------------------------------------------------
-- Options
---------------------------------------------------------------------------
local MAKE = {}

function MAKE.check(p, f, o)
    return W.Check(p, o.label, function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end, o.tip)
end
function MAKE.choice(p, f, o)
    local c = W.Pick(p, o.label, o.choices, function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end)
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
    function row:Spread(width)
        self:SetWidth(width)
        self.box:ClearAllPoints()
        self.box:SetPoint("RIGHT")
        self.box:SetWidth(math.min(o.width or 220, width * 0.6))
    end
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
    local t = W.Text(row, 11, 0.55, 0.58, 0.62)
    W.Span(t, row, 0, 2)
    t:SetText(o.label)
    function row:Spread(width) self:SetWidth(width) end
    function row:High() return t:GetStringHeight() + 8 end
    row.Refresh = function() end
    return row
end
function MAKE.head(p, _, o)
    local row = W.Section(p, o.label)
    function row:Spread(width) self:SetWidth(width) end
    function row:High() return 28 end
    row.Refresh = function() end
    return row
end
-- These take a whole row of the card.
local WHOLE = { note = true, head = true }

---------------------------------------------------------------------------
-- A card
---------------------------------------------------------------------------
local function MakeCard(parent, f, relayout)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    c.feature = f
    c.bar = W.AccentTexture(c)
    c.bar:SetWidth(2)
    c.bar:SetPoint("TOPLEFT", 1, -1)
    c.bar:SetPoint("BOTTOMLEFT", 1, 1)
    -- Only the top bar opens and shuts a card: a click that misses an option does nothing.
    c.head = CreateFrame("Button", nil, c)
    c.head:SetPoint("TOPLEFT")
    c.head:SetPoint("TOPRIGHT")
    c.head:SetHeight(HEAD)
    local hl = c.head:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.03)
    local has = #(f.options or {}) > 0

    c.switch = W.Check(c, "", function() return f.db and f.db.on end, function(v)
        f:Set(v)
        c.open = v and has or nil
    end, nil, function() relayout() end)
    c.switch:SetPoint("TOPRIGHT", -PAD, -(HEAD - 20) / 2)
    c.switch:SetFrameLevel(c.head:GetFrameLevel() + 2)     -- it's on the bar and takes its own clicks
    W.Tooltip(c.switch, "On or off, at once")
    c.arrow = W.Icon(c, "right", 12, 0.6, 0.63, 0.67)
    c.arrow:SetPoint("TOPLEFT", PAD, -(HEAD - 12) / 2)
    c.label = W.Text(c, 13)
    c.label:SetPoint("LEFT", c, "TOPLEFT", PAD + 20, -HEAD / 2)
    c.label:SetText(f.label)
    W.Note(f.label)
    c.state = W.Text(c, 11, 0.55, 0.58, 0.62)
    c.state:SetPoint("LEFT", c.label, "RIGHT", 12, 0)
    c.state:SetPoint("RIGHT", c.switch, "LEFT", -12, 0)
    c.tip = W.Text(c, 11, 0.62, 0.65, 0.69)
    W.Span(c.tip, c, PAD + 20, HEAD - 4, nil, PAD + 60)
    c.tip:SetText(f.tip or "")
    if f.tip then W.Note(f.tip) end
    c.head:SetScript("OnClick", function() c.open = not c.open or nil; relayout() end)

    -- EllesmereUI may have a switch for the same job
    local pair = CF.Overlaps.For(f.module.key, f.key)
    if pair then c.notice = CF.Overlaps.Notice(c, pair, function() relayout() end) end
    for _, o in ipairs(f.options or {}) do W.Note(o.label) end

    local function MakeOptions()
        c.options = {}
        for _, o in ipairs(f.options or {}) do
            local make = assert(MAKE[o.kind or "check"], "no option kind " .. tostring(o.kind))
            c.options[#c.options + 1] = { w = make(c, f, o), o = o }
        end
        c.middle = c:CreateTexture(nil, "ARTWORK")
        c.middle:SetColorTexture(1, 1, 1, 0.05)
        c.middle:SetWidth(1)
        W.ApplySkin()
    end

    -- The options, a column at a time in turn, from y down. Returns where they end.
    local function PlaceOptions(self, y, width)
        local left, room = PAD + 20, width - 2 * PAD - 20
        local cols = room >= TWO and 2 or 1
        local cell = cols == 2 and math.floor((room - 32) / 2) or room
        local col, top = 0, y
        local middle = false
        for _, e in ipairs(self.options) do
            local whole = WHOLE[e.o.kind]
            if whole and col == 1 then y, col = y + ROW, 0 end
            e.w:ClearAllPoints()
            if e.w.Spread then e.w:Spread(whole and room or cell) end
            local high = e.w.High and e.w:High() or ROW
            e.w:SetPoint("TOPLEFT", left + col * (cell + 32), whole and -y or -(y + (ROW - e.w:GetHeight()) / 2))
            if whole then y = y + high
            elseif cols == 2 and col == 0 then col = 1
            else y, col = y + ROW, 0 end
            middle = middle or cols == 2 and not whole
        end
        if col == 1 then y = y + ROW end
        self.middle:SetShown(middle)
        self.middle:ClearAllPoints()
        self.middle:SetPoint("TOPLEFT", left + cell + 16, -top)
        self.middle:SetHeight(math.max(1, y - top))
        return y
    end

    -- Lays the card out for a width and returns its height.
    function c:Layout(width)
        self:SetWidth(width)
        local y = HEAD
        self.tip:SetShown(self.open and f.tip ~= nil or false)
        if self.open and f.tip then y = y - 4 + math.max(12, self.tip:GetStringHeight()) + 10 end
        if self.notice then
            local h = self.notice:Place(PAD + 20, y, width - PAD - 60)
            y = y + h
        end
        if self.open and not self.options then MakeOptions() end
        for _, e in ipairs(self.options or {}) do e.w:SetShown(self.open and true or false) end
        if self.options then self.middle:Hide() end
        if self.open and has then y = PlaceOptions(self, y, width) + 8 end
        self:SetHeight(y)
        return y
    end

    function c:Refresh()
        self.switch.Refresh()
        local on = f.db and f.db.on
        W.SetIcon(self.arrow, self.open and "down" or "right")
        self.bar:SetShown(on and true or false)
        local l = on and 1 or 0.78
        self.label:SetTextColor(l, l, l)
        self.state:SetText(f.failed and W.C(W.RED, "stopped by an error, see /cf report") or not self.open and f.tip or "")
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
                    p.heads[g] = p.heads[g] or W.Section(body, g)
                    if group then y = y + 8 end
                    p.heads[g]:ClearAllPoints()
                    p.heads[g]:SetPoint("TOPLEFT", 0, -y)
                    p.heads[g]:SetPoint("TOPRIGHT", 0, -y)
                    y = y + 28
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
