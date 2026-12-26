-- Pieces for things drawn on the game screen: the look they share, and the
-- texts, bars and icons features are built from.
--
--   D.Look(style)      the UI's look: { style, font, flags, bg, border, accent, text, texture }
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
-- Look: "eui" is EllesmereUI's font, panel and accent colors and bar texture,
-- "plain" our own flat style in the theme picked under General; "auto" takes EllesmereUI's when it's there.
---------------------------------------------------------------------------
function D.Available(style)
    if style == "eui" then return W.EUI() and true or false end
    return style == "plain"
end

function D.StyleInUse(want)
    if want and want ~= "auto" then return D.Available(want) and want or "plain" end
    return D.Available("eui") and "eui" or "plain"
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
        look.accent = { Call(S.GetAccentColor) }
    end
    look.font = look.font or W.FontPath() or STANDARD_TEXT_FONT
    look.flags = look.flags or ""
    if not look.bg then
        local r, g, b = W.Shade(0.04)
        look.bg = { r, g, b, 0.75 }
    end
    if not look.accent or not (look.accent[1] and look.accent[2] and look.accent[3]) then look.accent = { W.Accent() } end
    return look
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

    -- Shows a message; with seconds it goes away after that long.
    function f:Say(msg, r, g, b, seconds)
        token = token + 1
        local mine = token
        showing = { msg, r, g, b }
        if not previewing then
            self.text:SetText(msg)
            self.text:SetTextColor(r or 1, g or 1, b or 1)
            self:Show()
        end
        if seconds then C_Timer.After(seconds, function() if token == mine then self:Clear() end end) end
    end
    function f:Clear()
        token = token + 1
        showing = nil
        if not previewing then self:Hide() end
    end
    function f:Preview(on)
        previewing = on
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
        if look.style == "eui" and W.skin and W.skin.ApplyBarFill then
            pcall(W.skin.ApplyBarFill, self.sb, true)
        else
            self.sb:SetStatusBarTexture(look.texture)
        end
        local c = o.color or look.accent
        self.sb:SetStatusBarColor(c[1], c[2], c[3], 1)   -- after ApplyBarFill, which sets its own
        local size = math.max(9, math.min(16, h - 6))
        D.SetFont(self.label, look, size)
        D.SetFont(self.value, look, size)
    end
    -- opts: any of width, height, icon (bool), color { r, g, b }, style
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
