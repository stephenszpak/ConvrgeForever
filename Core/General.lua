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
local TALL = 46         -- a module's card while it's shut

-- Every module once, in the sidebar's order, then what's in none of its groups: { key, group }
local function Ordered()
    local out, seen = {}, {}
    for _, e in ipairs(CF.NavModules()) do out[#out + 1], seen[e.key] = e, true end
    for _, key in ipairs(CF.moduleOrder) do if not seen[key] then out[#out + 1] = { key = key, group = "Other" } end end
    return out
end

local function BuildModules(p)
    local db = CF.db
    local s = W.Scroll(p)
    s:SetPoint("TOPLEFT")
    s:SetPoint("BOTTOMRIGHT", 0, 40)
    local body = s.body

    p.intro = W.Text(body, 12, 0.75, 0.75, 0.75)
    W.Span(p.intro, body, 0, 0, nil, 6)
    p.intro:SetText(CF.fresh and "Welcome! Nothing is switched on yet. Switch on what you want, then press Reload UI. "
        .. "You can come back here any time." or "Everything ConvrgeForever can do. Click a line for the switches in it.")

    -- Jobs EllesmereUI is doing too, with a choice for each. Filled in as they turn up.
    p.pairs = {}
    if EllesmereUI then
        p.pairHead = W.Text(body, 12, 1, 0.8, 0.2)
        W.Span(p.pairHead, body, 0, 0, nil, 6)
        p.pairHead:SetText("EllesmereUI is doing these too. Pick one of each:")
    end
    function p.Pair(i)
        local r = p.pairs[i]
        if r then return r end
        r = CreateFrame("Frame", nil, body)
        r:SetHeight(24)
        r:EnableMouse(true)
        r:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(("EllesmereUI: %s"):format(self.e.name), 1, 1, 1, 1, true)
            GameTooltip:AddLine((self.e.both or "") .. (self.e.slow and " Using ours takes a reload to finish." or " No reload needed."),
                0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        r.theirs = W.Button(r, "Use EllesmereUI's", 130, 20, function() CF.Overlaps.UseTheirs(r.e); Refresh() end)
        r.theirs:SetPoint("RIGHT", -6, 0)
        r.ours = W.Button(r, "Use ours", 90, 20, function() CF.Overlaps.UseOurs(r.e); Refresh() end)
        r.ours:SetPoint("RIGHT", r.theirs, "LEFT", -6, 0)
        r.text = W.Text(r, 12)
        r.text:SetPoint("LEFT", 22, 0)
        r.text:SetPoint("RIGHT", r.ours, "LEFT", -8, 0)
        p.pairs[i] = r
        p.newPairs = true
        return r
    end

    -- A card per module: its switch, and its features when it's opened
    p.rows = {}
    for _, item in ipairs(Ordered()) do
        local key = item.key
        local m = CF.modules[key]
        local row = CreateFrame("Frame", nil, body, "BackdropTemplate")
        row.m, row.group, row.features = m, item.group, {}
        W.Flat(row, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
        row.icon = W.Icon(row, CF.ICONS[key] and key or "puzzle", 20)
        row.icon:SetPoint("TOPLEFT", 14, -13)
        row.check = W.Check(row, "", function() return db.modules[key] ~= false end,
            function(v) db.modules[key] = v; if v then row.open = true end end, nil, Refresh)
        row.check:SetPoint("TOPRIGHT", -14, -13)
        row.title = W.Text(row, 13, 1, 1, 1)
        row.title:SetPoint("TOPLEFT", 46, -8)
        row.title:SetText(m.title)
        W.Note(m.title)
        row.status = W.Text(row, 11)
        row.status:SetPoint("LEFT", row.title, "RIGHT", 10, 0)
        row.desc = W.Text(row, 11, 0.58, 0.61, 0.65)
        row.desc:SetPoint("TOPLEFT", 46, -26)
        row.desc:SetPoint("TOPRIGHT", -114, -26)
        row.desc:SetText(m.description or "")
        row.arrow = W.Icon(row, "right", 12, 0.6, 0.63, 0.67)
        row.arrow:SetPoint("RIGHT", row.check, "LEFT", -12, 0)
        row.arrow:SetShown(m.features ~= nil)
        -- Only the top bar opens and shuts it: a click that misses a switch does nothing.
        row.head = CreateFrame("Button", nil, row)
        row.head:SetPoint("TOPLEFT")
        row.head:SetPoint("TOPRIGHT")
        row.head:SetHeight(TALL)
        row.check:SetFrameLevel(row.head:GetFrameLevel() + 2)       -- it's on the bar and takes its own clicks
        local hl = row.head:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.03)
        row.head:SetScript("OnClick", function()
            if m.features then row.open = not row.open; Refresh() elseif m.running then CF.ShowSection(key) end
        end)
        row.head:SetScript("OnEnter", function() W.ShowTruncated(row, { row.desc }) end)
        row.head:SetScript("OnLeave", GameTooltip_Hide)
        for _, f in ipairs(m.features or {}) do
            local c = W.Check(row, f.label, function() return f.db.on end, function(v)
                if v and db.modules[key] == false then db.modules[key] = true end   -- a feature needs its module
                f:Set(v)
            end, f.tip, Refresh)
            c.feature, c.pair = f, CF.Overlaps.For(key, f.key)
            row.features[#row.features + 1] = c
        end
        p.rows[#p.rows + 1] = row
    end
    p.heads = {}

    function p.Layout()
        local w = body:GetWidth()
        if not w or w <= 0 then return end
        local y = p.intro:GetStringHeight() + 14
        local pairsOn = CF.Overlaps.Conflicts()
        if p.pairHead then p.pairHead:SetShown(#pairsOn > 0) end
        if #pairsOn > 0 then
            W.Span(p.pairHead, body, 0, y, nil, 6)
            y = y + 20
        end
        for i, e in ipairs(pairsOn) do
            local r = p.Pair(i)
            r.e = e
            r.text:SetText(CF.Overlaps.Label(e))
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -y)
            r:SetPoint("TOPRIGHT", 0, -y)
            r:Show()
            y = y + 24
        end
        for i = #pairsOn + 1, #p.pairs do p.pairs[i]:Hide() end
        if #pairsOn > 0 then y = y + 12 end
        if p.newPairs then p.newPairs = nil; W.ApplySkin() end
        local group
        for _, row in ipairs(p.rows) do
            if row.group and row.group ~= group then
                group = row.group
                p.heads[group] = p.heads[group] or W.Section(body, group)
                if y > 40 then y = y + 8 end
                p.heads[group]:ClearAllPoints()
                p.heads[group]:SetPoint("TOPLEFT", 0, -y)
                p.heads[group]:SetPoint("TOPRIGHT", 0, -y)
                y = y + 28
            end
            local h, room = TALL, w - 60
            local cols = math.max(1, math.floor((room + 28) / 290))
            local cell = math.floor((room - (cols - 1) * 28) / cols)
            for i, c in ipairs(row.features) do
                c:SetShown(row.open and true or false)
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", 46 + ((i - 1) % cols) * (cell + 28), -(TALL + 5 + math.floor((i - 1) / cols) * 28))
                c:Spread(cell)
            end
            if row.open and #row.features > 0 then h = TALL + math.ceil(#row.features / cols) * 28 + 10 end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:SetSize(w, h)
            y = y + h + 6
        end
        s:SetContentHeight(y)
    end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; p.Layout() end end)

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.note:SetPoint("BOTTOMLEFT", 0, 10)
    local off = W.Button(p, "Switch everything off", 150, 24, CF.AskAllOff)
    off:SetPoint("BOTTOMRIGHT", 0, 4)
end

local function RefreshModules(p)
    p.Layout()
    local reload = false
    for _, row in ipairs(p.rows) do
        local m = row.m
        row.check.Refresh()
        W.SetIcon(row.arrow, row.open and "down" or "right")
        if m.running then row.icon:SetVertexColor(unpack(W.TEXT2)) else row.icon:SetVertexColor(0.5, 0.53, 0.57) end
        local on = 0
        for _, c in ipairs(row.features) do if c.feature.db.on then on = on + 1 end end
        for _, c in ipairs(row.features) do
            local both = c.pair and not c.pair.shared and CF.Overlaps.State(c.pair) == "both"
            c.label:SetText(c.feature.label .. (both and C(YELLOW, "  EllesmereUI too") or ""))
            c.Refresh()
        end
        local wanted = CF.db.modules[m.key] ~= false
        if m.blockedByLegacy then
            row.status:SetText(C(YELLOW, "paused: disable " .. m.legacyAddon .. " and reload"))
        elseif wanted ~= (m.running and true or false) then
            row.status:SetText(C(YELLOW, "reload to apply"))
            reload = true
        elseif m.failed then
            row.status:SetText(C(RED, "stopped by an error, see /cf report"))
        elseif m.running then
            row.status:SetText(#row.features > 0 and C(on > 0 and GREEN or GREY, ("%d of %d on"):format(on, #row.features)) or C(GREEN, "on"))
        else
            row.status:SetText(C(GREY, "off"))
        end
    end
    p.note:SetText(reload and C(YELLOW, "Reload to apply what you changed.") or "Modules need a reload. Features switch at once.")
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
    { key = "general", label = "Modules", about = "What runs. A module takes a reload, the switches in it work at once.", build = BuildModules, refresh = RefreshModules },
    { key = "look", label = "Look", about = "Colors and fonts.", build = BuildLook, refresh = RefreshLook },
    { key = "layout", label = "Layout", about = "Where things are on your screen.", build = BuildLayout, refresh = RefreshLayout },
    { key = "profiles", label = "Profiles", about = "A set of all your settings, per character if you like.", build = BuildProfiles, refresh = RefreshProfiles },
}
