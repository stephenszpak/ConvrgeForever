-- Setting cards: a scrolling page with a card per feature: what it's called, its switch, what it does. "Its
-- settings", or a click on the top of the card, opens the options below that, in the groups of Groups.lua.
-- Switching one on opens it. A box says so when EllesmereUI does the same job (Overlaps.lua).
--
--   CF.FeaturePage(moduleKey, { key, label, note })
--       a page for def.pages holding every feature whose `page` is that key;
--       note is shown at the top

local _, CF = ...
local W = CF.W

local PAD, GAP, ROW = 16, 8, 30
local HEAD = 42            -- the name and the switch
local BESIDE = 660         -- from this width on, a page has room for a preview
local TWO = 520            -- from this width on, options go in two columns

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
    local c = W.Slider(p, o.label, o.min, o.max, o.step or 1, o.big or (o.step or 1) * 10,
        function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end)
    if o.tip then c:EnableMouse(true); W.Tooltip(c, o.tip) end
    return c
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

-- The widgets of one group: { title, chips = { w }, items = { { w, o, swatch } or { flow = { w } } } }, with `all`
-- getting every widget as { w, o }, to refresh.
local function MakeBlock(c, f, b, all)
    local out = { chips = {}, items = {} }
    out.line = W.Divider(c)
    if b.title then
        out.title = W.Text(c, 13, 1, 1, 1, "semibold")
        out.title:SetText(W.Title(b.title))
    end
    for _, o in ipairs(b.chips) do
        local w = W.Chip(c, o.chip, function() return f:Opt(o.key) end, function(v) f:SetOpt(o.key, v) end, o.tip and o.label .. ". " .. o.tip or o.label)
        out.chips[#out.chips + 1] = w
        all[#all + 1] = { w = w, o = o }
    end
    for _, e in ipairs(b.items) do
        local o = e.o
        local make = assert(MAKE[o.kind or "check"], "no option kind " .. tostring(o.kind))
        local w = make(c, f, o)
        all[#all + 1] = { w = w, o = o }
        local last = out.items[#out.items]
        if o.kind == "button" then              -- buttons stand beside each other
            if last and last.flow then last.flow[#last.flow + 1] = w else out.items[#out.items + 1] = { flow = { w } } end
        else
            local item = { w = w, o = o }
            if e.with then                      -- its color, on the same line
                item.swatch = MAKE.color(w, f, { key = e.with.key, label = "" })
                item.swatch:SetSize(18, 18)
                W.Tooltip(item.swatch, e.with.label)
                all[#all + 1] = { w = item.swatch, o = e.with }
            end
            out.items[#out.items + 1] = item
        end
    end
    return out
end

---------------------------------------------------------------------------
-- A card
---------------------------------------------------------------------------
local opened = 0            -- counts up, so that the preview knows which was opened last
local function MakeCard(parent, f, relayout)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    c.feature = f
    -- Only the top opens and shuts a card: a click that misses an option does nothing.
    c.head = CreateFrame("Button", nil, c)
    c.head:SetPoint("TOPLEFT")
    c.head:SetPoint("TOPRIGHT")
    c.head:SetHeight(HEAD)
    local hl = c.head:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.03)
    local has = #(f.options or {}) > 0
    local function Open(on)
        c.open = on or nil
        if on then opened = opened + 1; c.opened = opened end
    end
    local function Flip() Open(not c.open); relayout() end
    c.head:SetScript("OnClick", function() if has then Flip() end end)
    c.head:EnableMouse(has)

    c.switch = W.Check(c, "", function() return f.db and f.db.on end, function(v)
        f:Set(v)
        Open(v and has)
    end, nil, function() relayout() end)
    c.switch:SetPoint("TOPRIGHT", -PAD, -(HEAD - 20) / 2)
    c.switch:SetFrameLevel(c.head:GetFrameLevel() + 2)     -- it's on the top and takes its own clicks
    W.Tooltip(c.switch, "Turn on or off instantly")
    c.label = W.Text(c, 15, nil, nil, nil, "semibold")
    c.label:SetPoint("LEFT", c, "TOPLEFT", PAD, -HEAD / 2)
    c.label:SetText(W.Title(f.label))
    W.Note(f.label)
    if has then
        c.more = W.Button(c, "Settings", 100, 22, Flip)
        c.more:SetPoint("RIGHT", c.switch, "LEFT", -12, 0)
        c.more:SetFrameLevel(c.head:GetFrameLevel() + 2)
        c.more.text:ClearAllPoints()
        c.more.text:SetPoint("LEFT", 10, 0)
        c.more:SetWidth(math.ceil(c.more.text:GetUnboundedStringWidth()) + 32)
        c.arrow = W.Icon(c.more, "down", 10, unpack(W.TEXT2))
        c.arrow:SetPoint("RIGHT", -8, 0)
    end
    c.label:SetPoint("RIGHT", c.more or c.switch, "LEFT", -10, 0)
    c.tip = W.Text(c, 12, unpack(W.TEXT2))
    W.Span(c.tip, c, PAD, HEAD - 4, nil, PAD)
    if f.tip then W.Note(f.tip) end

    -- EllesmereUI may have a switch for the same job
    local pair = CF.Overlaps.For(f.module.key, f.key)
    if pair then c.notice = CF.Overlaps.Notice(c, pair, function() relayout() end) end
    for _, o in ipairs(f.options or {}) do W.Note(o.label) end
    for _, t in ipairs(CF.OptionGroups.Titles(f)) do W.Note(t) end

    local function MakeOptions()
        c.options, c.blocks = {}, {}
        for _, b in ipairs(CF.OptionGroups.Of(f)) do c.blocks[#c.blocks + 1] = MakeBlock(c, f, b, c.options) end
        W.ApplySkin()
    end

    -- Widgets beside each other, on as many lines as it takes. Returns where they end.
    local function Flow(list, y, room, high)
        local x = 0
        for _, w in ipairs(list) do
            local wide = w:GetWidth()
            if x > 0 and x + wide > room then x, y = 0, y + high + 6 end
            w:ClearAllPoints()
            w:SetPoint("TOPLEFT", PAD + x, -y)
            x = x + wide + 8
        end
        return y + high
    end

    -- A group, from y down: a line, its heading, its chips, then the rest a column at a time in turn.
    local function PlaceBlock(b, y, room)
        b.line:ClearAllPoints()
        b.line:SetPoint("TOPLEFT", PAD, -y)
        b.line:SetWidth(room)
        y = y + 10
        if b.title then
            b.title:ClearAllPoints()
            b.title:SetPoint("TOPLEFT", PAD, -(y + 2))
            y = y + 25
        end
        if #b.chips > 0 then y = Flow(b.chips, y, room, 26) + 8 end
        local cols = room >= TWO and 2 or 1
        local cell = cols == 2 and math.floor((room - 32) / 2) or room
        local col = 0
        for _, e in ipairs(b.items) do
            local note = e.o and WHOLE[e.o.kind]
            if e.flow then
                if col == 1 then y, col = y + ROW, 0 end
                y = Flow(e.flow, y + 4, room, 22) + 6
            else
                -- One whose label is too long for its column gets the row to itself.
                local need = not note and cols == 2 and rawget(e.w, "Need") and e.w:Need() + (e.swatch and 26 or 0) or 0
                local whole = note or need > cell
                if whole and col == 1 then y, col = y + ROW, 0 end
                e.w:ClearAllPoints()
                if e.w.Spread then e.w:Spread(whole and room or cell) end
                if e.swatch then
                    e.swatch:ClearAllPoints()
                    e.swatch:SetPoint("RIGHT", e.w.box or e.w.button, "LEFT", -8, 0)
                    e.w.label:SetPoint("RIGHT", e.swatch, "LEFT", -8, 0)
                end
                e.w:SetPoint("TOPLEFT", PAD + col * (cell + 32), note and -y or -(y + (ROW - e.w:GetHeight()) / 2))
                if note then y = y + (e.w.High and e.w:High() or ROW)
                elseif cols == 2 and col == 0 and not whole then col = 1
                else y, col = y + ROW, 0 end
            end
        end
        if col == 1 then y = y + ROW end
        return y
    end

    -- Lays the card out for a width and returns its height.
    function c:Layout(width)
        self:SetWidth(width)
        local room = width - 2 * PAD
        local y = HEAD - 4
        self.tip:SetText(f.failed and W.C(W.RED, "Disabled by an error, see /cf report.") .. " " .. (f.tip or "") or f.tip or "")
        self.tip:SetWidth(room)
        if self.tip:GetText() ~= "" then y = y + math.max(12, self.tip:GetStringHeight()) + 12 else y = HEAD end
        if self.notice then
            local h = self.notice:Place(PAD, y, room)
            if h > 0 then y = y + h + 12 end
        end
        if self.open and not self.blocks then MakeOptions() end
        for _, b in ipairs(self.blocks or {}) do
            local on = self.open and true or false
            b.line:SetShown(on)
            if b.title then b.title:SetShown(on) end
            for _, w in ipairs(b.chips) do w:SetShown(on) end
            for _, e in ipairs(b.items) do for _, w in ipairs(e.flow or { e.w }) do w:SetShown(on) end end
            if on then y = PlaceBlock(b, y, room) + 8 end
        end
        self:SetHeight(y)
        return y
    end

    function c:Refresh()
        self.switch.Refresh()
        local on = f.db and f.db.on
        if self.arrow then W.SetIcon(self.arrow, self.open and "fold" or "down") end
        self.label:SetTextColor(unpack(on and W.TEXT or W.TEXT2))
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
        s:SetPoint("TOPLEFT")
        s:SetPoint("BOTTOMRIGHT")
        p.scroll, p.cards, p.heads = s, {}, {}
        local body = s.body
        if def.note then
            p.note = W.Text(body, 11, 0.6, 0.6, 0.6)
            W.Span(p.note, body, 0, 0, nil, 6)
            p.note:SetText(def.note)
        end

        -- The feature opened last that has a preview: beside the cards when there's room, a long flat one above them.
        local function PlacePreview()
            local wide, high, show = p:GetWidth() or 0, p:GetHeight() or 0, nil
            local function Strip(f) return f.SampleWide and f:SampleWide() and true or false end
            for _, c in ipairs(p.cards) do
                local f = c.feature
                if c.open and f.Sample and (Strip(f) and high >= 360 or not Strip(f) and wide >= BESIDE)
                    and (not show or c.opened > show.opened) then show = c end
            end
            local strip = show and Strip(show.feature)
            local room = show and not strip and math.floor(math.max(236, math.min(300, wide * 0.32))) or 0
            local place = strip and "strip" or room
            if place ~= p.place then
                p.place = place
                s:SetPoint("TOPLEFT", 0, strip and -(CF.Preview.STRIP + 12) or 0)
                s:SetPoint("BOTTOMRIGHT", room > 0 and -(room + 12) or 0, 0)
            end
            if not show then
                if p.preview then p.preview.f = nil; p.preview:Hide() end
                return
            end
            p.preview = p.preview or CF.Preview.Pane(p)
            p.preview:ClearAllPoints()
            p.preview:SetPoint("TOPRIGHT")
            if strip then
                p.preview:SetPoint("TOPLEFT")
                p.preview:SetHeight(CF.Preview.STRIP)
            else
                p.preview:SetPoint("BOTTOMRIGHT")
                p.preview:SetWidth(room)
            end
            p.preview:Present(show.feature, high, strip)
        end

        function p.Layout()
            PlacePreview()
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
        p:HookScript("OnSizeChanged", function() if p.preview or p.place then p.Layout() end end)
        p.Layout()
    end

    function page.refresh(p)
        p.Layout()
        for _, c in ipairs(p.cards) do c:Refresh() end
    end
    return page
end
