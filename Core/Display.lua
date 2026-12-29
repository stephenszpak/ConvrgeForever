-- Pieces for things drawn on the game screen: the look they share, and the
-- texts, bars and icons features are built from.
--
--   D.Look(style)      the UI's look: { style, font, flags, bg, border, accent, text, texture, bar }
--   D.Fill(sb, look)   gives a StatusBar the bar style picked under General (color it after, as always)
--   D.Shade(sb, look)  only that style's shading, for a bar whose texture isn't ours; without a look it goes away
--   D.Text(key, def)   a movable line of text: :Say(msg, r, g, b, seconds), :Clear()
--   D.Bar(parent)      a status bar with icon, label and value: :Style(opts), :Set(fraction), :SetRaw(min, max, v)
--   D.Icon(parent)     an icon with border, count and cooldown: :Style(size), :SetIcon(id), :SetCooldown(start, dur)
--
-- Everything here restyles itself when our theme changes, or EllesmereUI's skin arrives or changes.
-- SetRaw and SetText may be given hidden values (see Client.lua). The game doesn't take those for
-- cooldowns: SetCooldown then shows none.

local _, CF = ...
local W = CF.W
local D = {}
CF.Display = D

---------------------------------------------------------------------------
-- Look: "eui" is EllesmereUI's font, panel color and (unless one is picked) accent,
-- "plain" our own flat style in the theme picked under General; "auto" takes EllesmereUI's when our windows have it too.
---------------------------------------------------------------------------
function D.Available(style)
    if style == "eui" then return W.EUIThere() and true or false end
    return style == "plain"
end

function D.StyleInUse(want)
    if want and want ~= "auto" then return D.Available(want) and want or "plain" end
    return W.EUI() and "eui" or "plain"
end

local function Call(fn, ...)
    if type(fn) ~= "function" then return end
    local res = { pcall(fn, ...) }
    if res[1] then return unpack(res, 2, 5) end   -- colors come back as r, g, b, a
end

function D.Look(want)
    local style = D.StyleInUse(want)
    local look = { style = style, border = { 0, 0, 0, 1 }, text = { 1, 1, 1 }, texture = W.WHITE }
    if style == "eui" then
        local S = W.skin
        look.font, look.flags = Call(S.GetFont)
        local r, g, b, a = Call(S.GetPanelColor)
        if r and g and b then look.bg = { r, g, b, math.min(a or 1, 0.85) } end
    end
    look.font = look.font or W.FontPath() or STANDARD_TEXT_FONT
    look.flags = look.flags or ""
    look.bar = D.BarStyle()
    if style == "eui" and want == "eui" then look.bar = "eui" end      -- asked for by name (BG Timers)
    if look.bar == "eui" and not (W.EUIThere() and W.skin.ApplyBarFill) then look.bar = D.BAR_STYLES[1][1] end
    if not look.bg then
        local r, g, b = W.Shade(0.04)
        look.bg = { r, g, b, 0.75 }
    end
    look.accent = { Call(style == "eui" and not W.EUI() and W.AccentFrom() ~= "color" and W.skin.GetAccentColor or W.Accent) }
    if not (look.accent[1] and look.accent[2] and look.accent[3]) then look.accent = CF.Themes.Get().accent end
    return look
end

---------------------------------------------------------------------------
-- Bar styles, saved as db.general.barStyle = key. The gradient is a layer of its own over
-- the fill, so the bar's color stays whatever it was given, hidden or not.
---------------------------------------------------------------------------
-- key, label, direction, then red, green, blue and strength at the start and at the end
D.BAR_STYLES = {
    { "fade", "Fade", "along", { 0, 0, 0, 0.62 }, { 0, 0, 0, 0 } },
    { "twotone", "Two-tone", "along", { 0.10, 0.05, 0.45, 0.70 }, { 0.10, 0.05, 0.45, 0 } },
    { "shade", "Soft gradient", "across", { 0, 0, 0, 0.42 }, { 0, 0, 0, 0 } },
    { "solid", "Solid" },
    { "eui", "Match EllesmereUI" },
}

local function StyleOf(key)
    for _, s in ipairs(D.BAR_STYLES) do if s[1] == key then return s end end
end

function D.BarStyle()
    local key = CF.db and CF.db.general.barStyle
    return StyleOf(key) and key or D.BAR_STYLES[1][1]
end

local shades = setmetatable({}, { __mode = "k" })    -- bar -> its gradient texture
function D.Shade(sb, look)
    local s, t = look and StyleOf(look.bar), shades[sb]
    if not (s and s[3] and CreateColor) then
        if t then t:Hide() end
        return
    end
    if not t then
        t = sb:CreateTexture(nil, "ARTWORK", nil, 1)
        t:SetTexture(W.WHITE)
        shades[sb] = t
    end
    t:ClearAllPoints()
    t:SetAllPoints(sb:GetStatusBarTexture() or sb)      -- only the filled part
    local standing = sb:GetOrientation() == "VERTICAL"
    local a, b = s[4], s[5]
    t:SetGradient((s[3] == "along") == standing and "VERTICAL" or "HORIZONTAL",
        CreateColor(a[1], a[2], a[3], a[4]), CreateColor(b[1], b[2], b[3], b[4]))
    t:Show()
end

function D.Fill(sb, look)
    if look.bar == "eui" then
        pcall(W.skin.ApplyBarFill, sb, true)     -- sets a color of its own too
    else
        sb:SetStatusBarTexture(look.texture)
    end
    D.Shade(sb, look)
end

function D.SetFont(fs, look, size, flags)
    flags = flags or look.flags
    fs:SetFont(look.font, size, flags)
    if not fs:GetFont() then   -- the font file didn't load
        fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, flags)
    end
end

-- Background and 1px border on a BackdropTemplate frame, in a look.
function D.Paint(frame, look, borderColor)
    local c, e = look.bg, borderColor or look.border
    W.Paint(frame, c[1], c[2], c[3], c[4], e[1], e[2], e[3], e[4] or 1)
end

-- Things to restyle when the look changes. Weak, so dropped pieces are forgotten.
local styled = setmetatable({}, { __mode = "k" })
W.OnSkinChanged(function() for o in pairs(styled) do o:Restyle() end end)

local function PlainString(parent, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
    fs:SetTextColor(1, 1, 1)
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    return fs
end

---------------------------------------------------------------------------
-- Text
---------------------------------------------------------------------------
-- def = { label = name in the layout editor, point = { point, relPoint, x, y },
--         size = font size, width, db = table the position is saved in (db[key]), active = fn }
local FLOAT = 60          -- how far above and below its place a floating text starts and ends
function D.Text(key, def)
    local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    f:SetFrameStrata("HIGH")
    f:EnableMouse(false)
    f.text = PlainString(f)
    f.text:SetPoint("CENTER")
    f:Hide()

    local token, size = 0, def.size or 22
    local showing          -- what to put back after a preview
    local previewing = false

    function f:Restyle()
        D.SetFont(self.text, D.Look(), size, "OUTLINE")
        self:SetSize(def.width or 260, size + 10)
    end
    function f:SetSizeOf(n) size = n; self:Restyle() end

    -- Where the text is on its way down, 0 to 1; nil: standing still in the middle.
    local function Place(done)
        local y, alpha = 0, 1
        if done then
            y = FLOAT * (1 - 2 * done)
            alpha = math.min(1, done / 0.12, (1 - done) / 0.3)
        end
        f.text:ClearAllPoints()
        f.text:SetPoint("CENTER", 0, y)
        f.text:SetAlpha(alpha)
    end
    local function Still()
        f:SetScript("OnUpdate", nil)
        Place()
    end

    -- Shows a message; with seconds it goes away after that long.
    function f:Say(msg, r, g, b, seconds)
        token = token + 1
        local mine = token
        showing = { msg, r, g, b }
        Still()
        if not previewing then
            self.text:SetText(msg)
            self.text:SetTextColor(r or 1, g or 1, b or 1)
            self:Show()
        end
        if seconds then C_Timer.After(seconds, function() if token == mine then self:Clear() end end) end
    end
    -- The same, floating from above its place to below it and fading out on the way.
    function f:SayFloating(msg, r, g, b, seconds)
        self:Say(msg, r, g, b, seconds)
        if previewing then return end
        local gone = 0
        Place(0)
        self:SetScript("OnUpdate", function(_, elapsed)
            gone = gone + elapsed
            Place(math.min(1, gone / seconds))
        end)
    end
    function f:Clear()
        token = token + 1
        showing = nil
        Still()
        if not previewing then self:Hide() end
    end
    function f:Preview(on)
        previewing = on
        Still()
        if on then
            self.text:SetText(def.label)
            self.text:SetTextColor(1, 1, 1)
            self:Show()
        elseif showing then
            self.text:SetText(showing[1])
            self.text:SetTextColor(showing[2] or 1, showing[3] or 1, showing[4] or 1)
        else
            self:Hide()
        end
    end

    styled[f] = true
    f:Restyle()
    local db = def.db
    CF.Layout.Register(key, {
        frame = f, label = def.label, default = def.point, place = true, active = def.active,
        get = db and function() return db[key] end, set = db and function(pt) db[key] = pt end,
        preview = function(on) f:Preview(on) end,
    })
    return f
end

---------------------------------------------------------------------------
-- Bar
---------------------------------------------------------------------------
function D.Bar(parent)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.sb = CreateFrame("StatusBar", nil, b)
    b.sb:SetStatusBarTexture(W.WHITE)
    b.sb:SetMinMaxValues(0, 1)
    b.value = PlainString(b.sb)
    b.value:SetPoint("RIGHT", -4, 0)
    b.value:SetJustifyH("RIGHT")
    b.label = PlainString(b.sb)
    b.label:SetPoint("LEFT", 4, 0)
    b.label:SetPoint("RIGHT", b.value, "LEFT", -4, 0)
    b.label:SetJustifyH("LEFT")
    b.label:SetWordWrap(false)

    local o = { width = 200, height = 18, icon = true, color = nil, style = "auto" }
    function b:Restyle()
        local look, h = D.Look(o.style), o.height
        self:SetSize(o.width, h)
        D.Paint(self, look)
        self.icon:SetShown(o.icon)
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", 1, -1)
        self.icon:SetSize(h - 2, h - 2)
        self.sb:ClearAllPoints()
        self.sb:SetPoint("TOPLEFT", o.icon and h or 1, -1)
        self.sb:SetPoint("BOTTOMRIGHT", -1, 1)
        D.Fill(self.sb, look)
        local c = o.color or look.accent
        self.sb:SetStatusBarColor(c[1], c[2], c[3], 1)   -- after Fill, which may set its own
        local size = o.textSize or math.max(9, math.min(16, h - 6))
        D.SetFont(self.label, look, size)
        D.SetFont(self.value, look, size)
    end
    -- opts: any of width, height, icon (bool), color { r, g, b }, style, textSize (else it goes by the height)
    function b:Style(opts)
        for k, v in pairs(opts) do o[k] = v end
        self:Restyle()
    end
    function b:Set(fraction)
        self.sb:SetMinMaxValues(0, 1)
        self.sb:SetValue(math.max(0, math.min(1, fraction)))
    end
    function b:SetRaw(lo, hi, v)
        self.sb:SetMinMaxValues(lo, hi)
        self.sb:SetValue(v)
    end
    styled[b] = true
    b:Restyle()
    return b
end

---------------------------------------------------------------------------
-- Icon
---------------------------------------------------------------------------
function D.Icon(parent)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.tex:SetPoint("TOPLEFT", 1, -1)
    f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    f.cd:SetAllPoints(f.tex)
    f.over = CreateFrame("Frame", nil, f)   -- above the cooldown's swipe
    f.over:SetAllPoints()
    f.over:SetFrameLevel(f.cd:GetFrameLevel() + 2)
    f.count = PlainString(f.over)
    f.count:SetPoint("BOTTOMRIGHT", -2, 2)

    local size, border = 32, nil
    function f:Restyle()
        local look = D.Look()
        self:SetSize(size, size)
        D.Paint(self, look, border)
        D.SetFont(self.count, look, math.max(9, math.floor(size * 0.38)), "OUTLINE")
    end
    function f:Style(newSize, borderColor) size, border = newSize or size, borderColor; self:Restyle() end
    function f:SetIcon(id) self.tex:SetTexture(id or 134400) end
    function f:SetCooldown(start, duration) self.cd:SetCooldown(CF.Plain(start) or 0, CF.Plain(start) and CF.Plain(duration) or 0) end
    styled[f] = true
    f:Restyle()
    return f
end
