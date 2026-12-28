-- The General section: which modules and features are on, how things look, moving
-- things on screen, and profiles.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW, RED = W.C, W.GREY, W.GREEN, W.YELLOW, W.RED

local Refresh = function() CF.RefreshCurrent() end

function CF.AskAllOff()
    W.Confirm("Switch every module and feature off? Your settings and saved data are kept.", "Switch off", function()
        CF.Profiles.AllOff()
        ReloadUI()
    end)
end

---------------------------------------------------------------------------
-- Modules
---------------------------------------------------------------------------
local TALL, FOOT, INDENT = 50, 48, 48     -- a module's card while it's shut, the bar at the bottom, where names start

-- Every module once, in the window's order, then what's in none of its groups: { key, group }
local function Ordered()
    local out, seen = {}, {}
    for _, e in ipairs(CF.NavModules()) do out[#out + 1], seen[e.key] = e, true end
    for _, key in ipairs(CF.moduleOrder) do if not seen[key] then out[#out + 1] = { key = key, group = "Other" } end end
    return out
end

-- A module's features under the names of its pages, when it has many on more than one: { { title or nil, f, ... } }
local MANY = 8
local function ByPage(m)
    local all, out = m.features or {}, {}
    if #all > MANY then
        local rest = {}
        for _, f in ipairs(all) do rest[f] = true end
        for _, page in ipairs(m.pages or {}) do
            local list = { title = page.label }
            for _, f in ipairs(all) do if f.page == page.key and rest[f] then list[#list + 1] = f; rest[f] = nil end end
            if #list > 0 then out[#out + 1] = list end
        end
        local other = { title = "Other" }
        for _, f in ipairs(all) do if rest[f] then other[#other + 1] = f end end
        if #other > 0 then out[#out + 1] = other end
        if #out > 1 then return out end
    end
    local one = {}
    for _, f in ipairs(all) do one[#one + 1] = f end
    return #one > 0 and { one } or {}
end

-- What waits for a reload, by name
local function Waiting()
    local names = {}
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if not m.blockedByLegacy and (CF.db.modules[key] ~= false) ~= (m.running and true or false) then names[#names + 1] = m.title end
    end
    return names
end

-- A feature's switch in a row: the switch, then its label.
local function MakeSwitch(row, f)
    local m = row.m
    local c = W.Check(row, f.label, function() return f.db.on end, function(v)
        if v and CF.db.modules[m.key] == false then CF.db.modules[m.key] = true end   -- a feature needs its module
        f:Set(v)
    end, f.tip, Refresh)
    c.feature, c.pair = f, CF.Overlaps.For(m.key, f.key)
    c.label:SetPoint("RIGHT")
    return c
end

local function MakeModule(p, body, key, group)
    local m = CF.modules[key]
    local row = CreateFrame("Frame", nil, body, "BackdropTemplate")
    row.m, row.group, row.features, row.parts = m, group, {}, {}
    row.icon = W.Icon(row, CF.ICONS[key] and key or "puzzle", 20)
    row.icon:SetPoint("TOPLEFT", 15, -15)
    row.check = W.Check(row, "", function() return CF.db.modules[key] ~= false end,
        function(v) CF.db.modules[key] = v; if v and #row.features > 0 then row.open = true end end, nil, Refresh)
    row.check:SetPoint("TOPRIGHT", -14, -15)
    W.Tooltip(row.check, "The whole module, on or off. Takes a reload.")
    row.arrow = W.Icon(row, "right", 12, unpack(W.TEXT2))
    row.arrow:SetPoint("RIGHT", row.check, "LEFT", -14, 0)
    row.status = W.Text(row, 12, unpack(W.TEXT2))
    row.status:SetJustifyH("RIGHT")
    row.status:SetPoint("RIGHT", row.arrow, "LEFT", -12, 0)
    row.title = W.Text(row, 14, 1, 1, 1, "semibold")
    row.title:SetPoint("TOPLEFT", INDENT, -9)
    row.title:SetText(m.title)
    W.Note(m.title)
    row.desc = W.Text(row, 12, unpack(W.TEXT2))
    row.desc:SetPoint("TOPLEFT", INDENT, -28)
    row.desc:SetText(m.short or m.description or "")
    -- Only the top opens and shuts it: a click that misses a switch does nothing.
    row.head = CreateFrame("Button", nil, row)
    row.head:SetPoint("TOPLEFT")
    row.head:SetPoint("TOPRIGHT")
    row.head:SetHeight(TALL)
    row.check:SetFrameLevel(row.head:GetFrameLevel() + 2)       -- it's on the top and takes its own clicks
    local hl = row.head:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.03)
    row.head:SetScript("OnClick", function()
        if #row.features > 0 then row.open = not row.open; Refresh() else CF.ShowSection(key) end
    end)
    row.head:SetScript("OnEnter", function(self)
        if not m.description then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
        GameTooltip:SetText(m.title, 1, 1, 1)
        GameTooltip:AddLine(m.description, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    row.head:SetScript("OnLeave", GameTooltip_Hide)

    for _, list in ipairs(ByPage(m)) do
        local part = { switches = {} }
        if list.title then
            part.title = W.Text(row, 12, unpack(W.FAINT))
            part.title:SetText(W.Title(list.title))
        end
        for _, f in ipairs(list) do
            local c = MakeSwitch(row, f)
            part.switches[#part.switches + 1] = c
            row.features[#row.features + 1] = c
        end
        row.parts[#row.parts + 1] = part
    end
    if #row.features > 0 and m.pages then
        row.line = W.Divider(row)
        row.go = CreateFrame("Button", nil, row)
        row.go.text = W.Text(row.go, 12, unpack(W.TEXT2))
        row.go.text:SetPoint("LEFT")
        row.go.text:SetText("Open its pages")
        row.go.icon = W.Icon(row.go, "right", 11, unpack(W.TEXT2))
        row.go.icon:SetPoint("LEFT", row.go.text, "RIGHT", 6, 0)
        row.go:SetSize(math.ceil(row.go.text:GetUnboundedStringWidth()) + 20, 22)
        row.go:SetScript("OnEnter", function(self) self.text:SetTextColor(unpack(W.TEXT)); self.icon:SetVertexColor(unpack(W.TEXT)) end)
        row.go:SetScript("OnLeave", function(self) self.text:SetTextColor(unpack(W.TEXT2)); self.icon:SetVertexColor(unpack(W.TEXT2)) end)
        row.go:SetScript("OnClick", function() CF.ShowSection(key) end)
    end
    p.rows[#p.rows + 1] = row

    -- Lays it out for a width and returns its height.
    function row:Layout(w)
        self:SetWidth(w)
        local text = math.max(60, w - INDENT - 96 - math.ceil(self.status:GetUnboundedStringWidth()))
        self.title:SetWidth(text)
        self.desc:SetWidth(text)
        local on = self.open and self.line ~= nil
        if self.line then self.line:SetShown(on); self.go:SetShown(on) end
        for _, part in ipairs(self.parts) do
            if part.title then part.title:SetShown(on) end
            for _, c in ipairs(part.switches) do c:SetShown(on) end
        end
        if not on then self:SetHeight(TALL) return TALL end
        -- As many columns, up to four, as nine labels in ten leave room for; a longer one takes two places
        local room, needs = w - INDENT - 14, {}
        for _, c in ipairs(self.features) do
            c.need = math.ceil(c.label:GetUnboundedStringWidth()) + 42
            needs[#needs + 1] = c.need
        end
        table.sort(needs)
        local need = needs[math.ceil(#needs * 0.9)]
        local cols = math.max(1, math.min(4, math.floor((room + 20) / (need + 20))))
        local cell = math.floor((room - (cols - 1) * 20) / cols)
        local y = TALL
        self.line:SetPoint("TOPLEFT", INDENT, -y)
        self.line:SetWidth(room)
        y = y + 10
        for _, part in ipairs(self.parts) do
            if part.title then
                part.title:ClearAllPoints()
                part.title:SetPoint("TOPLEFT", INDENT, -(y + 3))
                y = y + 22
            end
            local col = 0
            for _, c in ipairs(part.switches) do
                local places = math.min(cols, math.max(1, math.ceil((c.need + 20) / (cell + 20))))
                if col + places > cols then col, y = 0, y + 28 end
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", INDENT + col * (cell + 20), -y)
                c.spread = places * (cell + 20) - 20
                c:SetWidth(c.spread)
                col = col + places
            end
            y = y + 28 + 6
        end
        self.go:ClearAllPoints()
        self.go:SetPoint("TOPLEFT", INDENT, -y)
        y = y + 32
        self:SetHeight(y)
        return y
    end
    return row
end

local function BuildModules(p)
    local s = W.Scroll(p)
    s:SetPoint("TOPLEFT")
    s:SetPoint("BOTTOMRIGHT", 0, FOOT)
    local body = s.body

    p.intro = W.Text(body, 13, unpack(W.TEXT))
    W.Span(p.intro, body, 0, 0, nil, 6)
    p.intro:SetText(CF.fresh and "Welcome! Nothing is switched on yet. Switch on what you want, then press Reload UI at the bottom. "
        .. "You can come back here any time." or "")

    -- Jobs EllesmereUI is doing too, with a choice for each. Filled in as they turn up.
    p.pairs = {}
    if EllesmereUI then
        p.pairBox = CreateFrame("Frame", nil, body, "BackdropTemplate")
        W.Flat(p.pairBox, 0.05, 0.05, 0.05, 1, 0.05, 0.05, 0.05, 1)
        local mark = W.Icon(p.pairBox, "info", 16)
        mark:SetPoint("TOPLEFT", 14, -12)
        W.OnAccent(function() mark:SetVertexColor(W.AccentForText()) end)
        local head = W.Text(p.pairBox, 13, unpack(W.TEXT))
        head:SetPoint("TOPLEFT", 40, -12)
        head:SetText("EllesmereUI is doing these too. Pick one of each:")
    end
    function p.Pair(i)
        local r = p.pairs[i]
        if r then return r end
        r = CreateFrame("Frame", nil, p.pairBox)
        r:SetHeight(24)
        r:EnableMouse(true)
        r:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(("EllesmereUI: %s"):format(self.e.name), 1, 1, 1, 1, true)
            GameTooltip:AddLine((self.e.both or "") .. (self.e.slow and " Using ours takes a reload to finish." or " No reload needed."),
                0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", GameTooltip_Hide)
        r.theirs = W.Button(r, "Use EllesmereUI's", 130, 20, function() CF.Overlaps.UseTheirs(r.e); Refresh() end)
        r.theirs:SetPoint("RIGHT", -10, 0)
        r.ours = W.Button(r, "Use ours", 90, 20, function() CF.Overlaps.UseOurs(r.e); Refresh() end)
        r.ours:SetPoint("RIGHT", r.theirs, "LEFT", -6, 0)
        r.text = W.Text(r, 12, unpack(W.TEXT2))
        r.text:SetPoint("LEFT", 40, 0)
        r.text:SetPoint("RIGHT", r.ours, "LEFT", -8, 0)
        p.pairs[i] = r
        p.newPairs = true
        return r
    end

    -- A card per module: its switch, and its features when it's opened
    p.rows, p.heads = {}, {}
    for _, item in ipairs(Ordered()) do MakeModule(p, body, item.key, item.group) end

    function p.Layout()
        local w = body:GetWidth()
        if not w or w <= 0 then return end
        local y = CF.fresh and p.intro:GetStringHeight() + 16 or 0
        local pairsOn = CF.Overlaps.Conflicts()
        if p.pairBox then
            p.pairBox:SetShown(#pairsOn > 0)
            for i, e in ipairs(pairsOn) do
                local r = p.Pair(i)
                r.e = e
                r.text:SetText(CF.Overlaps.Label(e))
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 0, -(34 + (i - 1) * 26))
                r:SetPoint("TOPRIGHT", 0, -(34 + (i - 1) * 26))
                r:Show()
            end
            for i = #pairsOn + 1, #p.pairs do p.pairs[i]:Hide() end
            if #pairsOn > 0 then
                local high = 34 + #pairsOn * 26 + 8
                p.pairBox:ClearAllPoints()
                p.pairBox:SetPoint("TOPLEFT", 0, -y)
                p.pairBox:SetSize(w, high)
                y = y + high + 16
            end
        end
        if p.newPairs then p.newPairs = nil; W.ApplySkin() end
        local group
        for _, row in ipairs(p.rows) do
            if row.group and row.group ~= group then
                if group then y = y + 12 end
                group = row.group
                p.heads[group] = p.heads[group] or W.Header(body, group)
                p.heads[group]:ClearAllPoints()
                p.heads[group]:SetPoint("TOPLEFT", 0, -y)
                y = y + 24
            end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            y = y + row:Layout(w) + 6
        end
        s:SetContentHeight(y)
    end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; p.Layout() end end)

    -- At the bottom, always in view: what waits for a reload
    local line = W.Divider(p)
    line:SetPoint("BOTTOMLEFT", 0, FOOT - 6)
    line:SetPoint("BOTTOMRIGHT", 0, FOOT - 6)
    p.off = W.Button(p, "Switch everything off", 150, 28, CF.AskAllOff)
    p.off:SetPoint("BOTTOMRIGHT", 0, 2)
    p.reload = W.Primary(W.Button(p, "Reload UI", 100, 28, function() ReloadUI() end))
    p.reload:SetPoint("RIGHT", p.off, "LEFT", -8, 0)
    p.note = W.Text(p, 13, unpack(W.TEXT2))
end

-- How a module stands: words, color, and whether that needs the player's eye.
local function Standing(row, on)
    local m = row.m
    local wanted = CF.db.modules[m.key] ~= false
    if m.blockedByLegacy then return C(YELLOW, "paused") end
    if wanted ~= (m.running and true or false) then return C(YELLOW, "reload to apply") end
    if m.failed then return C(RED, "stopped by an error") end
    if not m.running then return "off" end
    return #row.features > 0 and ("%d of %d on"):format(on, #row.features) or "on"
end

local function RefreshModules(p)
    for _, row in ipairs(p.rows) do
        local m = row.m
        local lit = CF.db.modules[m.key] ~= false
        row.check.Refresh()
        W.SetIcon(row.arrow, row.open and "down" or "right")
        -- One that's off is only an outline.
        if lit then W.Flat(row, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1) else W.Flat(row, 0.067, 0.067, 0.067, 1, 0.22, 0.22, 0.22, 1) end
        row.icon:SetVertexColor(unpack(lit and W.TEXT2 or W.FAINT))
        row.title:SetTextColor(unpack(lit and W.TEXT or W.TEXT2))
        local on = 0
        for _, c in ipairs(row.features) do
            if c.feature.db.on then on = on + 1 end
            local both = c.pair and not c.pair.shared and CF.Overlaps.State(c.pair) == "both"
            c.label:SetText(c.feature.label .. (both and C(YELLOW, "  EllesmereUI too") or ""))
            c.Refresh()
        end
        row.status:SetText(Standing(row, on))
        row.desc:SetText(m.blockedByLegacy and C(YELLOW, "Disable " .. m.legacyAddon .. " in your AddOns list, then reload")
            or m.failed and C(RED, "See /cf report") or m.short or m.description or "")
    end
    p.Layout()

    local names = Waiting()
    p.reload:SetShown(#names > 0)
    p.note:ClearAllPoints()
    p.note:SetPoint("LEFT", p, "BOTTOMLEFT", 0, 16)
    p.note:SetPoint("RIGHT", #names > 0 and p.reload or p.off, "LEFT", -12, 0)
    local more = #names > 3 and (" and %d more"):format(#names - 2) or ""
    p.note:SetText(#names == 0 and "No reload needed."
        or C(YELLOW, "Reload to apply: " .. table.concat(names, ", ", 1, #names > 3 and 2 or #names) .. more))
end

---------------------------------------------------------------------------
-- Look
---------------------------------------------------------------------------
local FONT_COLS = { { 200, "LEFT", flex = true }, { 60, "RIGHT" } }
local TILE_W, TILE_H = 150, 40

-- A theme drawn in its own colors.
local function ThemeTile(parent, t)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetHeight(TILE_H)
    b.theme = t
    b.text = W.Text(b, 12, 1, 1, 1)
    b.text:SetPoint("TOPLEFT", 9, -6)
    b.text:SetText(t.label)
    W.Note(t.label .. " theme")
    for i, c in ipairs({ t.panel, t.border, t.accent2, t.accent }) do
        local x = b:CreateTexture(nil, "ARTWORK")
        x:SetSize(24, 8)
        x:SetPoint("BOTTOMLEFT", 9 + (i - 1) * 26, 7)
        x:SetColorTexture(c[1], c[2], c[3])
    end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    b:SetScript("OnClick", function() CF.Themes.Use(t.key); Refresh() end)
    function b.Mark(on)
        local bg, e = t.bg, on and t.accent or t.border
        W.Paint(b, bg[1], bg[2], bg[3], 1, e[1], e[2], e[3], 1)
    end
    return b
end

-- c: a color, or nil for what `from` says: "class" or "theme"
local function SetAccent(c, from)
    CF.db.general.accent = c
    if not c then CF.db.general.accentFrom = from end
    W.ApplyAccent()
    W.FireSkinChanged()
end

local function Same(a, b)
    return a and b and math.abs(a[1] - b[1]) < 0.01 and math.abs(a[2] - b[2]) < 0.01 and math.abs(a[3] - b[3]) < 0.01
end

local function BuildLook(p)
    local g = CF.db.general
    local s = W.Scroll(p)
    s:SetAllPoints(p)
    local body = s.body
    W.Header(body, "Appearance"):SetPoint("TOPLEFT", 0, 0)
    p.minimapCheck = W.Check(body, "Show minimap button",
        function() return not g.minimap.hide end,
        function(v) g.minimap.hide = not v end,
        nil, function() CF.UpdateMinimapButton() end)
    p.minimapCheck:SetPoint("TOPLEFT", 0, -24)
    p.menuCheck = W.Check(body, "Button on the Escape menu",
        function() return not g.menuButton.hide end,
        function(v) g.menuButton.hide = not v end,
        nil, function() CF.UpdateMenuButton() end)
    p.menuCheck:SetPoint("LEFT", p.minimapCheck, "RIGHT", 28, 0)
    -- Only a reload gives back what EllesmereUI has drawn, so the choice is made with one.
    p.euiCheck = W.Check(body, "Use EllesmereUI's look", function() return g.euiLook end, function(v)
        W.Confirm(v and "Give our windows EllesmereUI's look? It takes a reload." or "Go back to our own look? It takes a reload.", "Reload", function()
            g.euiLook = v and true or nil
            ReloadUI()
        end)
    end, "Its font, buttons and colors on our windows and widgets, in place of our own.")
        local accent = CreateFrame("Frame", nil, body)
    accent:SetPoint("TOPLEFT", 0, -56)
    accent:SetPoint("TOPRIGHT", 0, -56)
    accent:SetHeight(20)
    W.Note("Accent color")
    local label = W.Text(accent, 12)
    label:SetPoint("TOPLEFT", 0, -3)
    label:SetText("Accent color")
    p.classAccent = W.Button(accent, "Your class's", 84, 20, function() SetAccent(nil, "class"); Refresh() end)
    p.classAccent:SetPoint("TOPLEFT", 84, 0)
    W.Tooltip(p.classAccent, "Each character has its own class's color.")
    p.themeAccent = W.Button(accent, "The theme's", 92, 20, function() SetAccent(nil, "theme"); Refresh() end)
    p.themeAccent:SetPoint("LEFT", p.classAccent, "RIGHT", 6, 0)
    p.swatches = {}
    for i, c in ipairs(W.ACCENT_PRESETS) do
        local b = CreateFrame("Button", nil, accent, "BackdropTemplate")
        b:SetSize(18, 18)
        b:SetPoint("LEFT", p.themeAccent, "RIGHT", 10 + (i - 1) * 24, 0)
        b.color = c
        W.Tooltip(b, c.name)
        W.Note(c.name .. " accent")
        b:SetScript("OnClick", function() SetAccent({ c[1], c[2], c[3] }); Refresh() end)
        p.swatches[i] = b
    end
    p.anyAccent = W.Button(accent, "Any color", 76, 20, function()
        local before, marked = g.accent, false
        local r, gr, b = W.Accent()
        W.PickColor(r, gr, b, function(...)
            SetAccent({ ... })
            if not marked then marked = true; Refresh() end      -- this runs all the time while dragging
        end, function() SetAccent(before, g.accentFrom); Refresh() end)
    end)
    p.anyAccent:SetPoint("LEFT", p.themeAccent, "RIGHT", 10 + #W.ACCENT_PRESETS * 24 + 4, 0)

    -- How every bar of ours on the game screen is filled, with two to look at
    p.barStyles = {}
    p.barStyle = W.Pick(body, "Bar style", p.barStyles, CF.Display.BarStyle,
        function(v) g.barStyle = v ~= CF.Display.BAR_STYLES[1][1] and v or nil end, W.FireSkinChanged)
    p.barStyle:SetPoint("TOPLEFT", 0, -88)
    p.euiCheck:SetPoint("LEFT", p.barStyle.button, "RIGHT", 28, 0)
    for i, s in ipairs({ { "78%", 0.78 }, { "45%", 0.45, { 0.95, 0.70, 0.20 } } }) do
        local b = CF.Display.Bar(body)
        b:Style({ width = 200, height = 18, icon = false, color = s[3] })
        b:SetPoint("TOPLEFT", (i - 1) * 208, -118)
        b:Set(s[2])
        b.label:SetText("Sample")
        b.value:SetText(s[1])
    end
    p.follow = W.Text(body, 12, 0.55, 0.55, 0.55)
    W.Span(p.follow, body, 0, 150, nil, 10)
    p.follow:SetText("The font and the other colors follow your EllesmereUI theme.")

    -- Everything EllesmereUI decides when its skin is on our window
    local own = CreateFrame("Frame", nil, body)
    p.own = own
    own:SetPoint("TOPLEFT", 0, -152)
    own:SetPoint("TOPRIGHT", 0, -152)

    W.Header(own, "Theme"):SetPoint("TOPLEFT", 0, 0)
    p.tiles = {}
    for i, t in ipairs(CF.Themes.list) do p.tiles[i] = ThemeTile(own, t) end

    local below = CreateFrame("Frame", nil, own)     -- moves down as the tiles need more rows
    below:SetHeight(220)
    p.gradient = W.Check(below, "Color the window's background with a gradient", function() return g.gradient end,
        function(v) g.gradient = v and true or nil end, "The theme's second color, rising from the bottom of this window.",
        W.ApplyTheme)
    p.gradient:SetPoint("TOPLEFT", 0, 0)

    W.Header(below, "Font"):SetPoint("TOPLEFT", 0, -34)
    p.fonts = W.List(below, FONT_COLS, 22, 7)
    p.fonts:SetPoint("TOPLEFT", 0, -56)
    p.fonts:SetPoint("TOPRIGHT", -6, -56)

    local about = CreateFrame("Frame", nil, body)
    about:SetHeight(76)
    W.Header(about, "About"):SetPoint("TOPLEFT", 0, 0)
    local text = W.Text(about, 12, 0.7, 0.7, 0.7)
    W.Span(text, about, 0, 24, nil, 10)
    text:SetText("ConvrgeForever " .. CF.version .. "   ·   /cf opens this window   ·   /cf help for commands")
    local report = W.Button(about, "Report", 100, 22, function()
        W.TextBox("Report", "Press Ctrl-C to copy it, then paste it where it's wanted.", CF.Report())
    end)
    report:SetPoint("TOPLEFT", 0, -50)
    W.Tooltip(report, "What's switched on and any errors, as text to copy.")

    function p.Layout()
        local w = body:GetWidth()
        if not w or w <= 0 then return end
        local y = 24
        local cols = math.max(1, math.floor((w - 6 + 8) / (TILE_W + 8)))
        local tw = math.floor((w - 6 - (cols - 1) * 8) / cols)
        for i, b in ipairs(p.tiles) do
            b:ClearAllPoints()
            b:SetWidth(tw)
            b:SetPoint("TOPLEFT", ((i - 1) % cols) * (tw + 8), -(y + math.floor((i - 1) / cols) * (TILE_H + 8)))
        end
        y = y + math.ceil(#p.tiles / cols) * (TILE_H + 8) + 6
        below:ClearAllPoints()
        below:SetPoint("TOPLEFT", 0, -y)
        below:SetPoint("TOPRIGHT", 0, -y)
        own:SetHeight(y + 220)
        local top = W.EUI() and 184 or 152 + y + 232
        about:ClearAllPoints()
        about:SetPoint("TOPLEFT", 0, -top)
        about:SetPoint("TOPRIGHT", 0, -top)
        s:SetContentHeight(top + 76)
    end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; p.Layout() end end)
end

local function RefreshLook(p)
    local g = CF.db.general
    local themed = W.EUI() and true or false
    p.minimapCheck.Refresh()
    p.menuCheck.Refresh()
    p.euiCheck:SetShown(W.EUIThere() and true or false)
    p.euiCheck.Refresh()
    wipe(p.barStyles)
    for _, s in ipairs(CF.Display.BAR_STYLES) do
        if s[1] ~= "eui" or W.EUIThere() or g.barStyle == "eui" then p.barStyles[#p.barStyles + 1] = s end
    end
    local preset
    for _, b in ipairs(p.swatches) do
        local on = Same(g.accent, b.color)
        preset = preset or on
        local c, e = b.color, on and 1 or 0
        W.Paint(b, c[1], c[2], c[3], 1, e, e, e, 1)
    end
    local dim = function(b, on) local c = on and 1 or 0.55; b.text:SetTextColor(c, c, c) end
    dim(p.classAccent, W.AccentFrom() == "class")
    dim(p.themeAccent, W.AccentFrom() == "theme")
    dim(p.anyAccent, g.accent and not preset)
    p.themeAccent:SetText(themed and "EllesmereUI's" or "The theme's")
    p.barStyle.Refresh()
    p.follow:SetShown(themed)
    p.own:SetShown(not themed)
    p.Layout()
    if themed then return end
    local now = CF.Themes.Get()
    for _, b in ipairs(p.tiles) do b.Mark(b.theme == now) end
    p.gradient.Refresh()

    local rows, fonts, inUse = {}, W.Fonts(), nil
    for _, f in ipairs(fonts) do if f.name == g.font then inUse = f.name end end
    inUse = inUse or fonts[1].name       -- none picked, or it came from an addon that's gone
    for i, f in ipairs(fonts) do
        local on = f.name == inUse
        rows[i] = { cols = { f.name, on and C(GREEN, "in use") or "" }, mark = on, onClick = function()
            g.font = i > 1 and f.name or nil
            W.ApplyTheme()
            if i > 1 and W.FontPath() ~= f.path then
                CF.Print("the game can't load that font.")
                g.font = nil
                W.ApplyTheme()
            end
            Refresh()
        end }
    end
    p.fonts:SetData(rows)
end

---------------------------------------------------------------------------
-- Layout
---------------------------------------------------------------------------
local NAME_COLS = { { 200, "LEFT", flex = true }, { 110, "RIGHT" } }

-- A name box with a button beside it: used for new layouts and new profiles.
local function NameRow(p, y, placeholder, button, onName)
    local box = W.EditBox(p, 220, placeholder)
    box:SetPoint("TOPLEFT", 0, -y)
    local function Go()
        onName(box:GetText(), function() box:SetText("") end)
        box:ClearFocus()
        CF.RefreshCurrent()
    end
    box:SetScript("OnEnterPressed", Go)
    W.Button(p, button, 100, 24, Go):SetPoint("LEFT", box, "RIGHT", 8, 0)
    return box
end

local function BuildLayout(p)
    W.Header(p, "Move things on screen"):SetPoint("TOPLEFT", 0, 0)
    local text = W.Text(p, 12, 0.7, 0.7, 0.7)
    W.Span(text, p, 0, 24, nil, 10)
    text:SetText("Shows everything ConvrgeForever draws, with samples where there's nothing to show. Drag to move, "
        .. "Shift-click to select several, arrow keys to nudge, mouse wheel to resize.")
    local open = W.Button(p, "Start moving", 130, 24, function() CF.ToggleUI(); CF.Layout.Open() end)
    open:SetPoint("TOPLEFT", 0, -64)
    local reset = W.Button(p, "Reset all positions", 140, 24, function()
        W.Confirm("Put everything back where it started?", "Reset", function() CF.Layout.Reset() end)
    end)
    reset:SetPoint("LEFT", open, "RIGHT", 8, 0)

    W.Header(p, "Saved layouts"):SetPoint("TOPLEFT", 0, -108)
    NameRow(p, 132, "Name", "Save current", function(name, clear)
        name = strtrim(name or "")
        if name == "" then CF.Print("give the layout a name first.") return end
        CF.Layout.SaveAs(name)
        clear()
    end)
    p.list = W.List(p, NAME_COLS, 24, 6)
    p.list:SetPoint("TOPLEFT", 0, -168)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
end

local function RefreshLayout(p)
    local rows = {}
    for _, name in ipairs(CF.Layout.Names()) do
        rows[#rows + 1] = {
            cols = { name, C(GREY, "click to load") },
            tip = function(tt)
                tt:SetText(name, 1, 1, 1)
                tt:AddLine("Click: use this layout", 0.8, 0.8, 0.8)
                tt:AddLine("Shift-click: delete it", 0.8, 0.8, 0.8)
            end,
            onClick = function()
                if IsShiftKeyDown() then CF.Layout.Delete(name) else CF.Layout.Load(name) end
                CF.RefreshCurrent()
            end,
        }
    end
    p.list:SetData(rows, "No saved layouts yet.")
end

---------------------------------------------------------------------------
-- Profiles
---------------------------------------------------------------------------
local PROFILE_COLS = { { 200, "LEFT", flex = true }, { 110, "RIGHT" }, { 80, "RIGHT" } }

local function BuildProfiles(p)
    local text = W.Text(p, 12, 0.7, 0.7, 0.7)
    W.Span(text, p, 0, 0, nil, 10)
    text:SetText("A profile is a set of all your settings. Characters start on the same one; pick another here to give "
        .. "this character its own. Gold history, item counts and other data aren't part of it.")

    NameRow(p, 42, "New profile name", "Create", function(name, clear)
        local made, why = CF.Profiles.New(name)
        if made then
            clear()
            CF.Print(("created %s from your current settings. Click it to use it."):format(made))
        else
            CF.Print(why)
        end
    end)
    p.head = W.ListHeader(p, PROFILE_COLS, { "Profile", "Characters", "" })
    p.head:SetPoint("TOPLEFT", 0, -78)
    p.head:SetPoint("TOPRIGHT", 0, -78)
    p.list = W.List(p, PROFILE_COLS, 24, 6)
    p.list:SetPoint("TOPLEFT", 0, -98)
    p.list:SetPoint("BOTTOMRIGHT", 0, 36)

    local import = W.Button(p, "Import", 100, 24, function()
        W.TextBox("Import A Profile", "Paste the text here. It's added to your list; nothing changes until you use it.", "", function(t)
            local name, more = CF.Profiles.Import(t)
            if not name then return more end
            CF.Print(("added the profile %s%s."):format(name,
                more > 0 and (", leaving out %d setting%s this version doesn't have"):format(more, more == 1 and "" or "s") or ""))
            CF.RefreshCurrent()
        end)
    end)
    import:SetPoint("BOTTOMLEFT", 0, 4)
    local export = W.Button(p, "Export current", 120, 24, function()
        W.TextBox("Export", "Press Ctrl-C to copy it.", CF.Profiles.Export(CF.Profiles.Active()))
    end)
    export:SetPoint("LEFT", import, "RIGHT", 8, 0)
end

local function RefreshProfiles(p)
    local rows, active = {}, CF.Profiles.Active()
    for _, name in ipairs(CF.Profiles.Names()) do
        local on = name == active
        rows[#rows + 1] = {
            cols = { name, tostring(CF.Profiles.UsedBy(name)), on and C(GREEN, "in use") or "" },
            mark = on,
            tip = function(tt)
                tt:SetText(name, 1, 1, 1)
                if on then
                    tt:AddLine("This character's settings.", 0.8, 0.8, 0.8)
                else
                    tt:AddLine("Click: use it on this character (reloads)", 0.8, 0.8, 0.8)
                    tt:AddLine("Shift-click: delete it", 0.8, 0.8, 0.8)
                end
            end,
            onClick = function()
                if on then return end
                if IsShiftKeyDown() then
                    W.Confirm("Delete the profile " .. name .. "? Characters using it go back to the active one.", "Delete", function()
                        CF.Profiles.Delete(name)
                        CF.RefreshCurrent()
                    end)
                else
                    W.Confirm("Use " .. name .. " on this character and reload?", "Use it", function()
                        CF.Profiles.Use(name)
                        ReloadUI()
                    end)
                end
            end,
        }
    end
    p.list:SetData(rows)
end

CF.generalPages = {
    { key = "general", label = "Modules", about = "A module takes a reload. The switches in it work at once.", build = BuildModules, refresh = RefreshModules },
    { key = "look", label = "Look", about = "Colors and fonts.", build = BuildLook, refresh = RefreshLook },
    { key = "layout", label = "Layout", about = "Where things are on your screen.", build = BuildLayout, refresh = RefreshLayout },
    { key = "profiles", label = "Profiles", about = "A set of all your settings, per character if you like.", build = BuildProfiles, refresh = RefreshProfiles },
}
