-- ConvrgeForever widget kit: flat dark style modeled on EllesmereUI.
-- When EllesmereUI is installed, everything made here is handed to its
-- Skinning API so it follows your EUI theme, accent color and font live.

local _, CF = ...
local W = {}
CF.W = W

local WHITE = "Interface\\Buttons\\WHITE8x8"
local FALLBACK_FONT = "Fonts\\ARIALN.TTF"
W.WHITE = WHITE

W.ACCENT_PRESETS = {
    { 0.31, 0.76, 0.97 },  -- lake blue (default)
    { 0.05, 0.82, 0.62 },  -- teal
    { 0.98, 0.76, 0.18 },  -- gold
    { 0.95, 0.42, 0.30 },  -- coral
    { 0.67, 0.49, 0.98 },  -- violet
    { 0.55, 0.85, 0.35 },  -- green
}

W.skin = nil   -- EllesmereUI skin API (S), set at login if available
local fontStrings, buttons, editBoxes, accentTextures, accentTexts = {}, {}, {}, {}, {}

---------------------------------------------------------------------------
-- Theme
---------------------------------------------------------------------------
function W.EUI() return W.skin and W.skin.IsEnabled and W.skin.IsEnabled() end

function W.Accent()
    if W.EUI() then return W.skin.GetAccentColor() end
    local a = (CF.db and CF.db.general.accent) or W.ACCENT_PRESETS[1]
    return a[1], a[2], a[3]
end

local function FontPath()
    if W.EUI() then
        local p, flags = W.skin.GetFont()
        return p or FALLBACK_FONT, flags or ""
    end
    return FALLBACK_FONT, ""
end

function W.FontPath() return FontPath() end

-- Things drawn outside the window (bars, HUD frames) restyle themselves through this
-- when EllesmereUI hands us its skin or its looks change live.
local skinHooks = {}
function W.OnSkinChanged(fn) skinHooks[#skinHooks + 1] = fn end
function W.FireSkinChanged()
    for _, fn in ipairs(skinHooks) do pcall(fn) end
end

function W.ApplyAccent()
    local r, g, b = W.Accent()
    for _, t in ipairs(accentTextures) do t:SetColorTexture(r, g, b) end
    for _, fs in ipairs(accentTexts) do fs:SetTextColor(r, g, b) end
    if W.onAccent then W.onAccent() end
end

-- Hands everything created so far to EllesmereUI (each primitive is idempotent).
function W.ApplySkin(shell)
    if not W.EUI() then return end
    local S = W.skin
    if shell then
        S.Shell(shell)
        if shell.close and S.CloseButton then S.CloseButton(shell.close) end
    end
    for _, b in ipairs(buttons) do S.Button(b, { "bar" }) end   -- keep our accent underline
    for _, e in ipairs(editBoxes) do S.EditBox(e, { padInput = true }) end
    for _, fs in ipairs(fontStrings) do S.Font(fs) end
    W.ApplyAccent()
end

-- While the window builds a page, W.capture is a list and every labelled
-- control adds its label to it, so the sidebar search can find settings by name.
function W.Note(text)
    if W.capture and type(text) == "string" and text ~= "" then W.capture[#W.capture + 1] = text end
end

W.GREEN, W.YELLOW, W.RED, W.GREY = "66dd66", "ffcc33", "ff6666", "8a8a8a"
function W.C(hex, s) return "|cff" .. hex .. tostring(s) .. "|r" end

---------------------------------------------------------------------------
-- Basic pieces
---------------------------------------------------------------------------
function W.Flat(f, r, g, b, a, br, bg, bb, ba)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(r, g, b, a)
    f:SetBackdropBorderColor(br or 0, bg or 0, bb or 0, ba or 1)
end

function W.Text(parent, size, r, g, b)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local path, flags = FontPath()
    fs:SetFont(path, size, flags)
    fs:SetTextColor(r or 0.9, g or 0.9, b or 0.9)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    fontStrings[#fontStrings + 1] = fs
    return fs
end

function W.AccentText(parent, size)
    local fs = W.Text(parent, size)
    fs:SetTextColor(W.Accent())
    accentTexts[#accentTexts + 1] = fs
    return fs
end

function W.AccentTexture(parent, layer)
    local t = parent:CreateTexture(nil, layer or "OVERLAY")
    t:SetColorTexture(W.Accent())
    accentTextures[#accentTextures + 1] = t
    return t
end

function W.Header(parent, text)
    local fs = W.AccentText(parent, 13)
    fs:SetText(text)
    W.Note(text)
    return fs
end

function W.Divider(parent)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetColorTexture(1, 1, 1, 0.08)
    t:SetHeight(1)
    return t
end

-- Paragraph that spans from x to the parent's right edge and wraps, so it
-- grows with the window. anchor is "TOP" (default, y down from the top) or
-- "BOTTOM" (y up from the bottom).
function W.Span(fs, parent, x, y, anchor, rightInset)
    fs:ClearAllPoints()
    if anchor == "BOTTOM" then
        fs:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", x or 0, y or 0)
        fs:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -(rightInset or 0), y or 0)
    else
        fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, -(y or 0))
        fs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -(rightInset or 0), -(y or 0))
    end
    fs:SetWordWrap(true)
    fs:SetJustifyV("TOP")
    return fs
end

-- Spreads summary tiles evenly across the parent's width, keeping them in a row.
function W.StretchTiles(parent, tiles, gap)
    gap = gap or 9
    local function Layout()
        local w = parent:GetWidth()
        if not w or w <= 0 then return end
        local tw = math.floor((w - gap * (#tiles - 1)) / #tiles)
        for i, t in ipairs(tiles) do
            t:SetWidth(tw)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", parent, "TOPLEFT", (i - 1) * (tw + gap), 0)
        end
    end
    parent:HookScript("OnSizeChanged", Layout)
    Layout()
end

-- Shows the full text of any cut-off font strings in a tooltip. Returns true if it showed one.
function W.ShowTruncated(owner, strings)
    local lines = {}
    for _, fs in ipairs(strings) do
        if fs:IsShown() and fs:IsTruncated() then lines[#lines + 1] = fs:GetText() end
    end
    if #lines == 0 then return false end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    for i, line in ipairs(lines) do
        if i == 1 then GameTooltip:SetText(line, 1, 1, 1, 1, true) else GameTooltip:AddLine(line, 1, 1, 1, true) end
    end
    GameTooltip:Show()
    return true
end

function W.Tooltip(widget, text)
    widget:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    widget:HookScript("OnLeave", GameTooltip_Hide)
end

function W.ItemName(id)
    local name, _, quality = C_Item.GetItemInfo(id)
    name = name or C_Item.GetItemNameByID(id) or ("item " .. id)
    if quality and C_Item.GetItemQualityColor then
        local _, _, _, hex = C_Item.GetItemQualityColor(quality)
        if hex then return "|c" .. hex .. name .. "|r" end
    end
    return name
end

---------------------------------------------------------------------------
-- Controls
---------------------------------------------------------------------------
function W.Button(parent, label, w, h, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h or 22)
    W.Flat(b, 0.12, 0.12, 0.12, 1, 0.24, 0.24, 0.24, 1)
    b.text = W.Text(b, 12, 1, 1, 1)
    b.text:SetPoint("CENTER")
    b.text:SetJustifyH("CENTER")
    b.text:SetText(label)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    b:SetScript("OnClick", onClick)
    buttons[#buttons + 1] = b
    return b
end

-- Checkbox: get() returns bool, set(v) stores it, onChange() after a click
function W.Check(parent, label, get, set, tip, onChange)
    local c = CreateFrame("Button", nil, parent)
    c:SetSize(260, 20)
    local box = CreateFrame("Frame", nil, c, "BackdropTemplate")
    box:SetSize(14, 14)
    box:SetPoint("LEFT")
    W.Flat(box, 0.05, 0.05, 0.05, 1, 0.3, 0.3, 0.3, 1)
    local mark = W.AccentTexture(box)
    mark:SetPoint("TOPLEFT", 3, -3)
    mark:SetPoint("BOTTOMRIGHT", -3, 3)
    c.label = W.Text(c, 12)
    c.label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    c.label:SetText(label)
    W.Note(label)
    if type(tip) == "string" then W.Note(tip) end
    local hl = c:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", box, "TOPLEFT")
    hl:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT")
    hl:SetColorTexture(1, 1, 1, 0.1)
    -- The clickable area follows the label, so neighbouring widgets never overlap it.
    c.Refresh = function()
        mark:SetShown(get() and true or false)
        c:SetWidth(22 + math.ceil(c.label:GetStringWidth()))
    end
    c:SetScript("OnClick", function()
        set(not get())
        c.Refresh()
        if onChange then onChange() end
    end)
    if tip then W.Tooltip(c, tip) end
    c.Refresh()
    return c
end

-- Segmented choice: options = { { value, label }, ... }
function W.Choice(parent, label, options, get, set, onChange)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(300, 22)
    local l = W.Text(f, 12)
    l:SetPoint("LEFT")
    l:SetText(label)
    W.Note(label)
    local segs, prev = {}, nil
    for _, o in ipairs(options) do
        local b = W.Button(f, o[2], 64, 20, function()
            set(o[1])
            f.Refresh()
            if onChange then onChange() end
        end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("LEFT", l, "RIGHT", 10, 0) end
        b:SetWidth(math.max(64, math.ceil(b.text:GetStringWidth()) + 16))
        b.bar = W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        b.value = o[1]
        segs[#segs + 1] = b
        prev = b
    end
    f.Refresh = function()
        for _, b in ipairs(segs) do
            local on = (get() == b.value)
            b.bar:SetShown(on)
            local c = on and 1 or 0.55
            b.text:SetTextColor(c, c, c)
        end
    end
    f.Refresh()
    return f
end

function W.EditBox(parent, width, placeholder, onChange)
    local e = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
    e:SetSize(width, 24)
    e:SetAutoFocus(false)
    W.Flat(e, 0.04, 0.04, 0.04, 1, 0.26, 0.26, 0.26, 1)
    local path, flags = FontPath()
    e:SetFont(path, 13, flags)
    e:SetTextColor(1, 1, 1)
    e:SetTextInsets(8, 8, 0, 0)
    e.placeholder = W.Text(e, 12, 0.45, 0.45, 0.45)
    e.placeholder:SetPoint("LEFT", 8, 0)
    e.placeholder:SetText(placeholder or "")
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnEnterPressed", e.ClearFocus)
    e:SetScript("OnTextChanged", function(self)
        self.placeholder:SetShown(self:GetText() == "")
        if onChange then onChange(self:GetText()) end
    end)
    editBoxes[#editBoxes + 1] = e
    return e
end

-- Number stepper: [label] [-] value [+]. Shift-click steps by bigStep.
function W.Stepper(parent, label, min, max, step, bigStep, get, set, onChange, labelWidth)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(170 + (labelWidth or 90), 22)
    local l = W.Text(f, 12)
    l:SetPoint("LEFT")
    l:SetWidth(labelWidth or 90)
    l:SetText(label)
    W.Note(label)
    local value = W.Text(f, 12, 1, 1, 1)
    local function Bump(dir)
        local n = get() + dir * (IsShiftKeyDown() and bigStep or step)
        n = math.max(min, math.min(max, n))
        set(n)
        f.Refresh()
        if onChange then onChange() end
    end
    local minus = W.Button(f, "-", 22, 20, function() Bump(-1) end)
    minus:SetPoint("LEFT", l, "RIGHT", 4, 0)
    value:SetPoint("LEFT", minus, "RIGHT", 4, 0)
    value:SetWidth(40)
    value:SetJustifyH("CENTER")
    local plus = W.Button(f, "+", 22, 20, function() Bump(1) end)
    plus:SetPoint("LEFT", value, "RIGHT", 4, 0)
    W.Tooltip(minus, "Shift-click for steps of " .. bigStep .. ".")
    W.Tooltip(plus, "Shift-click for steps of " .. bigStep .. ".")
    f.Refresh = function() value:SetText(tostring(get())) end
    f.Refresh()
    return f
end

-- Color swatch: get() returns r, g, b; set(r, g, b) stores it. Click opens the color picker.
function W.Swatch(parent, label, get, set, onChange)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(120, 20)
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    box:SetSize(18, 18)
    box:SetPoint("LEFT")
    W.Flat(box, 1, 1, 1, 1, 0, 0, 0, 1)
    local l = W.Text(f, 12)
    l:SetPoint("LEFT", box, "RIGHT", 6, 0)
    l:SetText(label)
    W.Note(label)
    f.Refresh = function() box:SetBackdropColor(get()) end
    local function Apply(r, g, b)
        set(r, g, b)
        f.Refresh()
        if onChange then onChange() end
    end
    f:SetScript("OnClick", function()
        local CPF = ColorPickerFrame
        if not CPF then return end
        local r, g, b = get()
        local function Picked() Apply(CPF:GetColorRGB()) end
        local function Cancel() Apply(r, g, b) end
        if CPF.SetupColorPickerAndShow then
            CPF:SetupColorPickerAndShow({ r = r, g = g, b = b, hasOpacity = false,
                swatchFunc = Picked, cancelFunc = Cancel })
        else
            CPF.hasOpacity, CPF.func, CPF.cancelFunc = false, Picked, Cancel
            CPF:SetColorRGB(r, g, b)
            CPF:Hide()
            CPF:Show()
        end
    end)
    f.Refresh()
    return f
end

---------------------------------------------------------------------------
-- Scrolling area for pages longer than the window. Put things on s.body, whose
-- width follows the page, and say how tall they are with s:SetContentHeight(h).
---------------------------------------------------------------------------
function W.Scroll(parent)
    local s = CreateFrame("ScrollFrame", nil, parent)
    local body = CreateFrame("Frame", nil, s)
    body:SetSize(1, 1)
    s:SetScrollChild(body)
    s.body = body

    local track = CreateFrame("Frame", nil, s)
    track:SetPoint("TOPRIGHT")
    track:SetPoint("BOTTOMRIGHT")
    track:SetWidth(8)
    track:EnableMouse(true)
    local line = track:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPRIGHT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetWidth(3)
    line:SetColorTexture(1, 1, 1, 0.05)
    local thumb = track:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    thumb:SetColorTexture(1, 1, 1, 0.45)

    local content = 1
    local function Range() return math.max(0, content - s:GetHeight()) end
    local function To(v)
        local view, range = s:GetHeight(), Range()
        v = math.max(0, math.min(range, v))
        s:SetVerticalScroll(v)
        track:SetShown(range > 0)
        if range > 0 then
            local th = math.max(20, view * view / content)
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", 0, -(view - th) * v / range)
        end
    end

    function s:SetContentHeight(h)
        content = math.max(1, h)
        body:SetHeight(content)
        To(self:GetVerticalScroll())
    end
    function s:ScrollTo(v) To(v) end

    s:SetScript("OnSizeChanged", function(_, w)
        if w and w > 14 then body:SetWidth(w - 14) end
        To(s:GetVerticalScroll())
    end)
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(_, delta) To(s:GetVerticalScroll() - delta * 60) end)

    -- Click or drag the bar on the right
    local function Follow()
        local _, y = GetCursorPosition()
        local top, h = track:GetTop(), track:GetHeight()
        if top and h > 0 then To((top - y / track:GetEffectiveScale()) / h * content - s:GetHeight() / 2) end
    end
    track:SetScript("OnMouseDown", function(self) Follow(); self:SetScript("OnUpdate", Follow) end)
    track:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    track:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    return s
end

---------------------------------------------------------------------------
-- Small windows
---------------------------------------------------------------------------
-- "Are you sure?"
function W.Confirm(text, yes, onYes)
    StaticPopupDialogs.CONVRGEFOREVER_CONFIRM = {
        text = "%s", button1 = yes, button2 = CANCEL or "Cancel",
        OnAccept = function(_, data) data() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    StaticPopup_Show("CONVRGEFOREVER_CONFIRM", text, nil, onYes)
end

-- A box of text to copy out of the game (onAccept nil) or to paste into it:
-- onAccept(text) returns an error message to show, or nothing to close the box.
local copyBox
function W.TextBox(title, hint, text, onAccept)
    local f = copyBox
    if not f then
        f = CreateFrame("Frame", "ConvrgeForeverTextBox", UIParent, "BackdropTemplate")
        f:SetSize(520, 340)
        f:SetPoint("CENTER")
        f:SetFrameStrata("DIALOG")
        f:SetClampedToScreen(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
        tinsert(UISpecialFrames, "ConvrgeForeverTextBox")
        f.title = W.Text(f, 14, 1, 1, 1)
        f.title:SetPoint("TOPLEFT", 14, -12)
        f.hint = W.Text(f, 11, 0.6, 0.6, 0.6)
        W.Span(f.hint, f, 14, 34, nil, 14)
        local back = CreateFrame("Frame", nil, f, "BackdropTemplate")
        back:SetPoint("TOPLEFT", 14, -56)
        back:SetPoint("BOTTOMRIGHT", -14, 44)
        W.Flat(back, 0.03, 0.03, 0.03, 1, 0.2, 0.2, 0.2, 1)
        local s = CreateFrame("ScrollFrame", nil, back)
        s:SetPoint("TOPLEFT", 6, -6)
        s:SetPoint("BOTTOMRIGHT", -6, 6)
        local e = CreateFrame("EditBox", nil, s)
        e:SetMultiLine(true)
        e:SetAutoFocus(false)
        e:SetFont(FontPath(), 12, "")
        e:SetTextColor(0.9, 0.9, 0.9)
        e:SetWidth(470)
        e:SetScript("OnEscapePressed", function() f:Hide() end)
        s:SetScrollChild(e)
        s:EnableMouseWheel(true)
        s:SetScript("OnMouseWheel", function(self, delta)
            self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), self:GetVerticalScroll() - delta * 40)))
        end)
        back:EnableMouse(true)
        back:SetScript("OnMouseDown", function() e:SetFocus() end)
        f.scroll, f.edit = s, e
        f.ok = W.Button(f, "Close", 100, 22, function()
            local problem = f.onAccept and f.onAccept(f.edit:GetText())
            if problem then f.hint:SetText(W.C(W.YELLOW, problem)) else f:Hide() end
        end)
        f.ok:SetPoint("BOTTOMRIGHT", -14, 12)
        f.cancel = W.Button(f, "Cancel", 100, 22, function() f:Hide() end)
        f.cancel:SetPoint("RIGHT", f.ok, "LEFT", -8, 0)
        copyBox = f
    end
    f.onAccept = onAccept
    f.title:SetText(title)
    f.hint:SetText(hint or "")
    f.ok.text:SetText(onAccept and "Import" or "Close")
    f.cancel:SetShown(onAccept and true or false)
    f.edit:SetText(text or "")
    f.scroll:SetVerticalScroll(0)
    f:Show()
    f.edit:SetFocus()
    f.edit:HighlightText()
    W.ApplySkin()
    return f
end

---------------------------------------------------------------------------
-- Scrolling list with columns. columns = { { width, justify, flex = bool }, ... }
-- Items: { cols = { ... }, r, g, b, mark = bool, onClick = fn, itemID = n, tip = fn(tooltip) }
-- Rows with itemID show the item tooltip on hover; rows with tip fill the tooltip themselves;
-- other rows show the full text of any cell that's cut off.
--
-- One column stretches to take the width the others leave (the one marked flex,
-- else the widest left-aligned one), so lists grow with the window. nRows is the
-- starting height: anchor the list's bottom too and it shows as many rows as fit.
---------------------------------------------------------------------------
local LIST_PAD, COL_GAP, ROW_INSET = 8, 6, 8

local function FlexColumn(columns)
    local best
    for i, col in ipairs(columns) do
        if col.flex then return i end
        if (col[2] or "LEFT") == "LEFT" and (not best or col[1] >= columns[best][1]) then best = i end
    end
    return best
end

-- Positions one row's cells for a row of the given width.
local function LayoutCells(cells, columns, flex, width)
    local fixed = LIST_PAD
    for i, col in ipairs(columns) do
        if i ~= flex then fixed = fixed + col[1] end
        fixed = fixed + COL_GAP
    end
    local x = LIST_PAD
    for i, col in ipairs(columns) do
        local w = col[1]
        if i == flex and width and width > 0 then w = math.max(40, width - fixed) end
        local fs = cells[i]
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", x, 0)
        fs:SetWidth(w)
        x = x + w + COL_GAP
    end
end

function W.List(parent, columns, rowH, nRows)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(rowH * nRows)
    f.rows, f.data, f.offset, f.visible = {}, {}, 0, nRows
    local flex = FlexColumn(columns)

    local function MakeRow(i)
        local row = CreateFrame("Button", nil, f)
        row:SetHeight(rowH)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * rowH)
        row:SetPoint("TOPRIGHT", -ROW_INSET, -(i - 1) * rowH)
        local stripe = row:CreateTexture(nil, "BACKGROUND")
        stripe:SetAllPoints()
        stripe:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.025 or 0)
        row.mark = W.AccentTexture(row, "BACKGROUND")
        row.mark:SetAllPoints()
        row.mark:SetAlpha(0.18)
        row.markBar = W.AccentTexture(row, "ARTWORK")
        row.markBar:SetWidth(2)
        row.markBar:SetPoint("TOPLEFT")
        row.markBar:SetPoint("BOTTOMLEFT")
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.06)
        row.cols = {}
        for c, col in ipairs(columns) do
            local fs = W.Text(row, 12)
            fs:SetJustifyH(col[2] or "LEFT")
            row.cols[c] = fs
        end
        LayoutCells(row.cols, columns, flex, f:GetWidth() - ROW_INSET)
        row:SetScript("OnClick", function(self)
            if self.item and self.item.onClick then self.item.onClick() end
        end)
        row:SetScript("OnEnter", function(self)
            if self.item and self.item.itemID then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(self.item.itemID)
                GameTooltip:Show()
            elseif self.item and self.item.tip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                self.item.tip(GameTooltip)
                GameTooltip:Show()
            elseif self.item then
                W.ShowTruncated(self, self.cols)
            end
        end)
        row:SetScript("OnLeave", GameTooltip_Hide)
        f.rows[i] = row
        return row
    end
    for i = 1, nRows do MakeRow(i) end

    local track = f:CreateTexture(nil, "ARTWORK")
    track:SetPoint("TOPRIGHT")
    track:SetPoint("BOTTOMRIGHT")
    track:SetWidth(3)
    track:SetColorTexture(1, 1, 1, 0.05)
    local thumb = f:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    thumb:SetColorTexture(1, 1, 1, 0.45)

    f.empty = W.Text(f, 12, 0.55, 0.55, 0.55)
    f.empty:SetPoint("TOPLEFT", LIST_PAD, -20)
    f.empty:SetPoint("TOPRIGHT", -LIST_PAD, -20)
    f.empty:SetJustifyH("CENTER")
    f.empty:SetWordWrap(true)

    local function MaxOffset() return math.max(0, #f.data - f.visible) end

    function f:Refresh()
        local n = #self.data
        self.offset = math.max(0, math.min(self.offset, MaxOffset()))
        for i, row in ipairs(self.rows) do
            local item = i <= self.visible and self.data[i + self.offset]
            row.item = item or nil
            if item then
                for c, fs in ipairs(row.cols) do
                    fs:SetText(item.cols[c] or "")
                    fs:SetTextColor(item.r or 0.9, item.g or 0.9, item.b or 0.9)
                end
                row.mark:SetShown(item.mark and true or false)
                row.markBar:SetShown(item.mark and true or false)
                row:Show()
            else
                row:Hide()
            end
        end
        if n > self.visible then
            local h = self.visible * rowH
            local th = math.max(16, h * self.visible / n)
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", 0, -(h - th) * self.offset / (n - self.visible))
            thumb:Show(); track:Show()
        else
            thumb:Hide(); track:Hide()
        end
        self.empty:SetShown(n == 0)
    end

    function f:SetData(data, emptyText)
        self.data = data
        self.empty:SetText(emptyText or "")
        self:Refresh()
    end

    f:SetScript("OnSizeChanged", function(self, w, h)
        local want = math.max(1, math.floor((h or 0) / rowH + 0.01))
        if want ~= self.visible then
            local made = #self.rows
            for i = made + 1, want do MakeRow(i) end
            if want > made then W.ApplySkin() end   -- new rows' fonts follow the EUI theme
            self.visible = want
        end
        if w and w > 0 then
            for _, row in ipairs(self.rows) do LayoutCells(row.cols, columns, flex, w - ROW_INSET) end
        end
        self:Refresh()
    end)

    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(self, delta)
        self.offset = math.max(0, math.min(MaxOffset(), self.offset - delta * 3))
        self:Refresh()
    end)
    return f
end

-- Column titles for a W.List. Anchor it with the same left and right edges as the list.
function W.ListHeader(parent, columns, labels)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(18)
    local flex = FlexColumn(columns)
    local cells = {}
    for c, col in ipairs(columns) do
        local fs = W.Text(f, 11, 0.55, 0.55, 0.55)
        fs:SetJustifyH(col[2] or "LEFT")
        fs:SetText(labels[c])
        cells[c] = fs
    end
    LayoutCells(cells, columns, flex, nil)
    f:SetScript("OnSizeChanged", function(_, w)
        if w and w > 0 then LayoutCells(cells, columns, flex, w - ROW_INSET) end
    end)
    local line = W.Divider(f)
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    return f
end
