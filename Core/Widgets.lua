-- ConvrgeForever widget kit: flat dark style modeled on EllesmereUI, in the colors
-- of the theme in use (Themes.lua).
-- When EllesmereUI is installed and its look is picked on the Look page (db.general.euiLook),
-- everything made here is handed to its Skinning API so it follows your EUI theme, accent
-- color and font live. Otherwise our own look shows with EllesmereUI on too.

local _, CF = ...
local W = {}
CF.W = W

local WHITE = "Interface\\Buttons\\WHITE8x8"
local FALLBACK_FONT = "Fonts\\ARIALN.TTF"
W.WHITE = WHITE

W.ACCENT_PRESETS = {
    { 0.31, 0.76, 0.97, name = "Lake blue" },
    { 0.70, 0.13, 0.12, name = "Horde red" },
    { 0.05, 0.82, 0.62, name = "Teal" },
    { 0.98, 0.76, 0.18, name = "Gold" },
    { 0.95, 0.42, 0.30, name = "Coral" },
    { 0.67, 0.49, 0.98, name = "Violet" },
    { 0.55, 0.85, 0.35, name = "Green" },
}

W.skin = nil   -- EllesmereUI skin API (S), set at login if available
local fontStrings, buttons, editBoxes, accentTextures, accentTexts = {}, {}, {}, {}, {}
local accentHooks = {}   -- fn(r, g, b), for what follows the accent some other way

---------------------------------------------------------------------------
-- Theme
---------------------------------------------------------------------------
-- Is EllesmereUI there with a skin to follow, and does it have our windows? The second changes only
-- with a reload: what it has drawn can't be taken back.
function W.EUIThere() return W.skin and W.skin.IsEnabled and W.skin.IsEnabled() end
function W.EUI() return CF.db and CF.db.general.euiLook and W.EUIThere() end

-- What everything takes its accent from: a color picked on the Look page, else what's picked there:
-- your class's color ("class", and the default) or the theme's ("theme", which is EllesmereUI's in its look).
function W.AccentFrom()
    local g = CF.db and CF.db.general or {}
    if g.accent then return "color" end
    return g.accentFrom == "theme" and "theme" or g.accentFrom == "class" and "class" or W.EUI() and "theme" or "class"
end
function W.Accent()
    local from = W.AccentFrom()
    local a = from == "color" and CF.db.general.accent
    if from == "class" then
        local _, token = UnitClass("player")
        local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
        if c then return c.r, c.g, c.b end
    end
    if not a then
        if W.EUI() then return W.skin.GetAccentColor() end
        a = CF.Themes.Get().accent
    end
    return a[1], a[2], a[3]
end

-- The accent for text: a dark one is made brighter until it can be read on our backgrounds.
local READABLE = 0.26
local function Light(r, g, b) return 0.2126 * r ^ 2.2 + 0.7152 * g ^ 2.2 + 0.0722 * b ^ 2.2 end
function W.AccentForText() return W.Readable(W.Accent()) end
function W.Readable(r, g, b)
    local light, top = Light(r, g, b), math.max(r, g, b)
    if light >= READABLE then return r, g, b end
    if top <= 0 then return 0.5, 0.5, 0.5 end
    local up = math.min(1 / top, (READABLE / light) ^ (1 / 2.2))        -- the same color, only brighter
    r, g, b = r * up, g * up, b * up
    for _ = 1, 20 do                                                     -- not enough (blue): paler too
        if Light(r, g, b) >= READABLE - 0.001 then break end
        r, g, b = r + (1 - r) * 0.05, g + (1 - g) * 0.05, b + (1 - b) * 0.05
    end
    return r, g, b
end

-- Text on the accent: near-black, or white where that reads better (a shaman's blue).
function W.OnAccentText()
    if Light(W.Accent()) >= 0.18 then return 0.078, 0.067, 0.059 end
    return 1, 1, 1
end

-- Colors that mean something, whatever the class. They never stand alone: a count, a word or a sign goes with them.
W.TEXT, W.TEXT2, W.FAINT = { 0.937, 0.914, 0.863 }, { 0.706, 0.722, 0.729 }, { 0.576, 0.608, 0.639 }
W.GOLD = { 0.890, 0.710, 0.361 }      -- what's running out or waiting

-- The default is the game's own font: Friz Quadrata, or what the client has for languages it lacks the
-- letters of. By its file, since other addons change STANDARD_TEXT_FONT.
local LOCALE = GetLocale and GetLocale() or "enUS"
local NOT_LATIN = LOCALE == "koKR" or LOCALE == "zhCN" or LOCALE == "zhTW" or LOCALE == "ruRU"
local GAME_FONT = NOT_LATIN and STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
-- Barlow comes with us, to pick on the Look page. It has weights, by what a text is: nothing said is
-- Regular. It has Latin letters only.
local MEDIA = "Interface\\AddOns\\ConvrgeForever\\Media\\BarlowSemiCondensed-"
local BARLOW = "Barlow Semi Condensed"
local WEIGHTS = { regular = MEDIA .. "Regular.ttf", medium = MEDIA .. "Medium.ttf", semibold = MEDIA .. "SemiBold.ttf", title = MEDIA .. "SemiBold.ttf" }

-- Fonts to choose from: the default first, ours, the game's others, then what LibSharedMedia knows when another addon
-- has loaded it. { { name = , path = }, ... }; saved by name (db.general.font).
local function SharedMedia()
    local ok, lib = pcall(function() return LibStub and LibStub("LibSharedMedia-3.0", true) end)
    return ok and type(lib) == "table" and lib.List and lib.Fetch and lib or nil
end

function W.Fonts()
    local list, seen = {}, {}
    local function Add(name, path)
        if type(path) ~= "string" or seen[path:lower()] or seen["name:" .. name] then return end
        seen[path:lower()], seen["name:" .. name] = true, true
        list[#list + 1] = { name = name, path = path }
    end
    Add(NOT_LATIN and "The game's own" or "Friz Quadrata", GAME_FONT)
    if not NOT_LATIN then Add(BARLOW, WEIGHTS.regular) end
    Add("Arial Narrow", FALLBACK_FONT)
    Add("Friz Quadrata", "Fonts\\FRIZQT__.TTF")
    Add("Morpheus", "Fonts\\MORPHEUS.TTF")
    Add("Skurri", "Fonts\\SKURRI.TTF")
    local lib = SharedMedia()
    if lib then
        for _, name in ipairs(lib:List("font") or {}) do Add(name, lib:Fetch("font", name, true)) end
    end
    return list
end

-- A font file that can't be loaded is an error in the game, so each is tried once.
local probe, loads = nil, {}
local function Loads(path)
    if loads[path] == nil then
        probe = probe or UIParent:CreateFontString()
        local ok, set = pcall(probe.SetFont, probe, path, 12, "")
        loads[path] = ok and set ~= false
    end
    return loads[path]
end

local fontName, fontPath
local function ChosenFont(role)
    local want = CF.db and CF.db.general.font
    if not want then return GAME_FONT end
    if fontName ~= want then
        fontName, fontPath = nil, nil
        for _, f in ipairs(W.Fonts()) do
            if f.name == want and Loads(f.path) then fontName, fontPath = want, f.path; break end
        end
        if not fontName then return GAME_FONT end    -- from an addon that isn't loaded (yet)
    end
    local weight = want == BARLOW and WEIGHTS[role or "regular"]
    return weight and Loads(weight) and weight or fontPath
end

local function FontPath(role)
    if W.EUI() then
        local p, flags = W.skin.GetFont()
        return p or FALLBACK_FONT, flags or ""
    end
    return ChosenFont(role), ""
end

-- role: nil, "medium", "semibold" or "title"
function W.FontPath(role) return FontPath(role) end

-- Greys are written as in the Slate theme and become the same step of the theme in use:
-- Shade(0.067) is its bg, Shade(0.11) its panel, Shade(0.22) its border, others in between. In a theme
-- that has them Shade(0.04) is its well and Shade(0.12) its raised.
local function Between(a, b, part) return a + (b - a) * part end
local function CurrentTheme() return W.EUI() and CF.Themes.list[1] or CF.Themes.Get() end
function W.Shade(grey)
    local t = CurrentTheme()
    local out = {}
    for i = 1, 3 do
        local bg, panel, border = t.bg[i], t.panel[i], t.border[i]
        if t.well and grey <= 0.04 then out[i] = t.well[i] * grey / 0.04
        elseif t.well and grey <= 0.067 then out[i] = Between(t.well[i], bg, (grey - 0.04) / 0.027)
        elseif t.raised and grey > 0.11 and grey <= 0.12 then out[i] = Between(panel, t.raised[i], (grey - 0.11) / 0.01)
        elseif t.raised and grey > 0.12 and grey <= 0.22 then out[i] = Between(t.raised[i], border, (grey - 0.12) / 0.1)
        elseif grey <= 0.067 then out[i] = bg * grey / 0.067
        elseif grey <= 0.11 then out[i] = bg + (panel - bg) * (grey - 0.067) / 0.043
        elseif grey <= 0.22 then out[i] = panel + (border - panel) * (grey - 0.11) / 0.11
        else out[i] = math.min(1, border * grey / 0.22) end
    end
    return out[1], out[2], out[3]
end

-- Everything W.Flat drew with greys, to repaint when the theme changes.
local flats = setmetatable({}, { __mode = "k" })     -- frame -> { grey, alpha, border grey, alpha }
local skinned = setmetatable({}, { __mode = "k" })   -- frames EllesmereUI draws once it has them

local function Repaint(f, c)
    if W.EUI() and skinned[f] then return end
    if c[1] then
        local r, g, b = W.Shade(c[1])
        f:SetBackdropColor(r, g, b, c[2])
    end
    if c[3] then
        -- Cards and buttons of a theme with raised shades have no border to be seen.
        local bare = c[1] and c[1] >= 0.08 and c[3] <= 0.26 and CurrentTheme().raised
        local r, g, b = W.Shade(bare and c[1] or c[3])
        f:SetBackdropBorderColor(r, g, b, c[4])
    end
end

-- A plain texture in one of those shades, for what lights up behind a row or a button.
local shades = setmetatable({}, { __mode = "k" })    -- texture -> grey
function W.ShadeTexture(parent, grey)
    local t = parent:CreateTexture(nil, "BACKGROUND")
    t:SetColorTexture(W.Shade(grey))
    shades[t] = grey
    return t
end

-- Things drawn outside the window (bars, HUD frames) restyle themselves through this
-- when our theme changes, or EllesmereUI hands us its skin or its looks change live.
local skinHooks = {}
function W.OnSkinChanged(fn) skinHooks[#skinHooks + 1] = fn end
function W.FireSkinChanged()
    for f, c in pairs(flats) do Repaint(f, c) end
    for t, grey in pairs(shades) do t:SetColorTexture(W.Shade(grey)) end
    for _, fn in ipairs(skinHooks) do pcall(fn) end
end

-- The optional gradient: accent2 rising from the bottom of the window.
local shells = setmetatable({}, { __mode = "k" })    -- window -> its gradient texture, or false
local function Gradient(f)
    local on = CF.db and CF.db.general.gradient and CreateColor and not W.EUI()
    local t = shells[f]
    if on and not t then
        t = f:CreateTexture(nil, "BACKGROUND", nil, 2)
        t:SetTexture(WHITE)
        t:SetPoint("TOPLEFT", 1, -1)
        t:SetPoint("BOTTOMRIGHT", -1, 1)
        shells[f] = t
    end
    if not t then return end
    if on then
        local c = CF.Themes.Get().accent2
        t:SetGradient("VERTICAL", CreateColor(c[1], c[2], c[3], 0.32), CreateColor(c[1], c[2], c[3], 0))
    end
    t:SetShown(on and true or false)
end

-- After a change of theme, accent, font or gradient: repaints everything of ours.
local roles = setmetatable({}, { __mode = "k" })     -- font string -> what it is, for its font
function W.ApplyTheme()
    if not W.EUI() then
        for _, list in ipairs({ fontStrings, editBoxes }) do
            for _, fs in ipairs(list) do
                local path = FontPath(roles[fs])
                local now, size, flags = fs:GetFont()
                if now ~= path then fs:SetFont(path, math.floor((size or 12) + 0.5), flags or "") end
            end
        end
    end
    for f in pairs(shells) do Gradient(f) end
    W.ApplyAccent()
    W.FireSkinChanged()
end

-- Settings are there from login on; what was drawn before then catches up.
CF.On("PLAYER_LOGIN", function() C_Timer.After(0, W.ApplyTheme) end)

-- fn(r, g, b), now and whenever the accent color changes.
function W.OnAccent(fn)
    accentHooks[#accentHooks + 1] = fn
    fn(W.Accent())
end

function W.ApplyAccent()
    local r, g, b = W.Accent()
    for _, t in ipairs(accentTextures) do t:SetColorTexture(r, g, b) end
    for _, fs in ipairs(accentTexts) do fs:SetTextColor(W.AccentForText()) end
    for _, fn in ipairs(accentHooks) do fn(r, g, b) end
    if W.onAccent then W.onAccent() end
end

-- Hands everything created so far to EllesmereUI (each primitive is idempotent).
function W.ApplySkin(shell)
    if shell then
        shells[shell] = shells[shell] or false
        Gradient(shell)
    end
    if not W.EUI() then return end
    local S = W.skin
    if shell then
        skinned[shell] = true
        S.Shell(shell)
        if shell.close and S.CloseButton then S.CloseButton(shell.close) end
    end
    for _, b in ipairs(buttons) do
        if not b.primary then S.Button(b, { "bar" }); skinned[b] = true end   -- keep our accent underline
    end
    for _, e in ipairs(editBoxes) do S.EditBox(e, { padInput = true }); skinned[e] = true end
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
-- A flat background with a 1px border, in exactly these colors.
function W.Paint(f, r, g, b, a, br, bg, bb, ba)
    flats[f] = nil
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(r, g, b, a)
    f:SetBackdropBorderColor(br or 0, bg or 0, bb or 0, ba or 1)
end

local function Grey(r, g, b) return r and r > 0 and r <= 0.35 and r == g and g == b and r or nil end

-- The same, but dark greys follow the theme (W.Shade) and change with it. Black,
-- white and real colors stay as they are.
function W.Flat(f, r, g, b, a, br, bg, bb, ba)
    W.Paint(f, r, g, b, a, br, bg, bb, ba)
    local fill, edge = Grey(r, g, b), Grey(br, bg, bb)
    if fill or edge then
        flats[f] = { fill, a or 1, edge, ba or 1 }
        Repaint(f, flats[f])
    end
end

function W.Text(parent, size, r, g, b, role)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local path, flags = FontPath(role)
    roles[fs] = role
    fs:SetFont(path, size, flags)
    if not r or r == 1 and g == 1 and b == 1 then r, g, b = unpack(W.TEXT) end
    fs:SetTextColor(r, g, b)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    fontStrings[#fontStrings + 1] = fs
    if W.EUI() and W.skin.Font then W.skin.Font(fs) end      -- its weight and shadow too, not only the file
    return fs
end

-- A text of ours in another weight, in a font that has them: "medium", "semibold" or "title" (for names of windows).
function W.SetRole(fs, role)
    roles[fs] = role
    local _, size, flags = fs:GetFont()
    fs:SetFont(FontPath(role), math.floor((size or 12) + 0.5), flags or "")
    return fs
end

function W.AccentText(parent, size)
    local fs = W.Text(parent, size)
    fs:SetTextColor(W.AccentForText())
    accentTexts[#accentTexts + 1] = fs
    return fs
end

function W.AccentTexture(parent, layer)
    local t = parent:CreateTexture(nil, layer or "OVERLAY")
    t:SetColorTexture(W.Accent())
    accentTextures[#accentTextures + 1] = t
    return t
end

-- A title as titles are written here: every word with a capital, except and, or, but and nor.
-- For names of windows, pages, tabs and columns; not for sentences, switches and buttons.
local SMALL = { ["and"] = true, ["or"] = true, ["but"] = true, ["nor"] = true }
function W.Title(text)
    if type(text) ~= "string" then return text end
    local first = true
    return (text:gsub("%S+", function(word)
        local small = SMALL[word] and not first
        first = false
        if small then return end
        local color, rest = word:match("^(|c%x%x%x%x%x%x%x%x)(.*)$")
        return (color or "") .. (rest or word):gsub("^([%(\"']?)(%l)", function(mark, letter) return mark .. letter:upper() end)
    end))
end

function W.Header(parent, text)
    text = W.Title(text)
    local fs = W.Text(parent, 14, 1, 1, 1, "semibold")
    fs:SetText(text)
    W.Note(text)
    return fs
end

-- A small heading, with a line under it if it's anchored on both sides.
function W.Section(parent, text)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(20)
    f.text = W.Text(f, 13, 1, 1, 1, "semibold")
    f.text:SetPoint("LEFT")
    f.text:SetText(W.Title(text))
    W.Note(text)
    f.line = W.Divider(f)
    f.line:SetPoint("BOTTOMLEFT")
    f.line:SetPoint("BOTTOMRIGHT")
    return f
end

-- One of our line icons (Icons.lua), white until tinted with SetVertexColor.
local SHEET, CELLS = "Interface\\AddOns\\ConvrgeForever\\Media\\Icons", 8
-- half: only its right half.
function W.SetIcon(t, name, half)
    local n = CF.ICONS[name] or CF.ICONS.general
    local x, y = n % CELLS, math.floor(n / CELLS)
    t:SetTexture(SHEET)
    t:SetTexCoord((x + (half and 0.5 or 0)) / CELLS, (x + 1) / CELLS, y / CELLS, (y + 1) / CELLS)
end
function W.Icon(parent, name, size, r, g, b)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetSize(size, size)
    W.SetIcon(t, name)
    t:SetVertexColor(r or 0.75, g or 0.78, b or 0.82)
    return t
end
-- A button that is only an icon; lit while the mouse is over it.
function W.IconButton(parent, name, size, onClick, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.icon = W.Icon(b, name, size - 6, 0.6, 0.63, 0.67)
    b.icon:SetPoint("CENTER")
    b.r, b.g, b.b = 0.6, 0.63, 0.67
    function b:Tint(r, g, bl) self.r, self.g, self.b = r, g, bl; self.icon:SetVertexColor(r, g, bl) end
    b:SetScript("OnEnter", function(self) self.icon:SetVertexColor(1, 1, 1) end)
    b:SetScript("OnLeave", function(self) self.icon:SetVertexColor(self.r, self.g, self.b) end)
    b:SetScript("OnClick", onClick)
    if tip then W.Tooltip(b, tip) end
    return b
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

-- A button in the accent color, for the one thing a place is for. It's ours with EllesmereUI's skin too.
function W.Primary(b)
    b.primary = true
    W.SetRole(b.text, "medium")
    -- Colored words (coins, item names) can't be read on an accent: it's all in the one color that can.
    local set = b.text.SetText
    b.text.SetText = function(self, text)
        if type(text) == "string" and not CF.IsSecret(text) then text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
        return set(self, text)
    end
    W.OnAccent(function(r, g, bl)
        W.Paint(b, r, g, bl, 1, r, g, bl, 1)
        b.text:SetTextColor(W.OnAccentText())
    end)
    return b
end

-- The switch itself: :Show(on). Drawn by us, so it looks the same with EllesmereUI's skin.
local PILL, KNOB = "Interface\\AddOns\\ConvrgeForever\\Media\\Pill", "Interface\\AddOns\\ConvrgeForever\\Media\\Knob"
local SW, SH = 32, 16
local function Switch(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(SW, SH)
    local back = f:CreateTexture(nil, "ARTWORK")
    back:SetTexture(PILL)
    back:SetAllPoints()
    local knob = f:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(KNOB)
    knob:SetSize(SH - 4, SH - 4)
    local on
    local function Color(r, g, b)
        if on then back:SetVertexColor(r, g, b, 1) else back:SetVertexColor(0.235, 0.275, 0.325, 1) end
        if on then knob:SetVertexColor(W.OnAccentText()) else knob:SetVertexColor(0.62, 0.65, 0.68) end
    end
    function f:Set(v)
        on = v and true or false
        knob:ClearAllPoints()
        knob:SetPoint(on and "RIGHT" or "LEFT", on and -2 or 2, 0)
        Color(W.Accent())
    end
    W.OnAccent(Color)
    return f
end

-- Puts a control in a cell of a grid: its label on the left, the rest against the right edge.
local function Spread(self, width)
    self:SetWidth(width)
    self.spread = width
    if self.Refresh then self.Refresh() end
end

-- f:Need() is how wide its cell has to be for the whole label: the label, and `rest` beside it.
local function Needs(f, label, rest)
    function f:Need() return math.ceil(label:GetUnboundedStringWidth()) + (type(rest) == "function" and rest() or rest) + 10 end
end

-- A switch with its label: get() returns bool, set(v) stores it, onChange() after a click.
-- An empty label is only the switch.
function W.Check(parent, label, get, set, tip, onChange)
    local c = CreateFrame("Button", nil, parent)
    c:SetSize(260, 20)
    local box = Switch(c)
    box:SetPoint("LEFT")
    c.box = box
    c.label = W.Text(c, 12)
    c.label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    c.label:SetText(label)
    W.Note(label)
    if type(tip) == "string" then W.Note(tip) end
    function c:Spread(width)
        box:ClearAllPoints()
        box:SetPoint("RIGHT")
        self.label:ClearAllPoints()
        self.label:SetPoint("LEFT")
        self.label:SetPoint("RIGHT", box, "LEFT", -8, 0)
        Spread(self, width)
    end
    Needs(c, c.label, SW)
    -- The clickable area follows the label, so neighbouring widgets never overlap it.
    c.Refresh = function()
        local on = get() and true or false
        box:Set(on)
        if not c.spread then
            local text = c.label:GetText()
            c:SetWidth(SW + (text and text ~= "" and 8 + math.ceil(c.label:GetStringWidth()) or 0))
        end
    end
    c:SetScript("OnClick", function()
        set(not get())
        c.Refresh()
        if onChange then onChange() end
    end)
    c:SetScript("OnEnter", function() c.label:SetTextColor(1, 1, 1) end)
    c:SetScript("OnLeave", function() c.label:SetTextColor(unpack(W.TEXT)) end)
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
            b:SetWidth(math.max(64, math.ceil(b.text:GetStringWidth()) + 16))   -- the font can change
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

-- The same choice as one button that opens a menu, for lists too long for a row.
function W.Pick(parent, label, options, get, set, onChange)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(300, 22)
    local l = W.Text(f, 12)
    l:SetPoint("LEFT")
    l:SetText(label)
    W.Note(label)
    local function Choose(v)
        set(v)
        f.Refresh()
        if onChange then onChange() end
    end
    f.button = W.Button(f, "", 120, 20, function(self)
        if MenuUtil and MenuUtil.CreateContextMenu then
            MenuUtil.CreateContextMenu(self, function(_, root)
                for _, o in ipairs(options) do
                    root:CreateRadio(o[2], function() return get() == o[1] end, function() Choose(o[1]) end)
                end
            end)
            return
        end
        local at = 0        -- no menus here: go to the next one
        for i, o in ipairs(options) do if o[1] == get() then at = i end end
        Choose(options[at % #options + 1][1])
    end)
    f.button:SetPoint("LEFT", l, "RIGHT", 10, 0)
    f.label = l
    f.button.text:ClearAllPoints()
    f.button.text:SetPoint("LEFT", 8, 0)
    f.button.text:SetPoint("RIGHT", -20, 0)
    f.button.text:SetJustifyH("LEFT")
    local arrow = W.Icon(f.button, "down", 10, 0.65, 0.68, 0.72)
    arrow:SetPoint("RIGHT", -6, 0)
    function f:Spread(width)
        self.button:ClearAllPoints()
        self.button:SetPoint("RIGHT")
        l:SetPoint("RIGHT", self.button, "LEFT", -8, 0)
        Spread(self, width)
    end
    Needs(f, l, function() return f.want end)
    f.Refresh = function()
        local text = "?"
        for _, o in ipairs(options) do if o[1] == get() then text = o[2] end end
        f.button.text:SetText(text)
        local w = math.max(120, math.ceil(f.button.text:GetUnboundedStringWidth()) + 32)
        f.want = w
        f.button:SetWidth(f.spread and math.max(110, math.min(w, f.spread - math.ceil(l:GetUnboundedStringWidth()) - 10)) or w)
    end
    f.Refresh()
    return f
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
    function f:Spread(width)
        plus:ClearAllPoints()
        plus:SetPoint("RIGHT")
        value:ClearAllPoints()
        value:SetPoint("RIGHT", plus, "LEFT", -4, 0)
        minus:ClearAllPoints()
        minus:SetPoint("RIGHT", value, "LEFT", -4, 0)
        l:SetWidth(math.max(40, width - 100))
        Spread(self, width)
    end
    Needs(f, l, 92)
    f.Refresh = function() value:SetText(tostring(get())) end
    f.Refresh()
    return f
end

-- A number: its label, a line to drag and the number itself, which can be clicked and typed. While it's being typed
-- the mouse wheel and the arrow keys change it a step at a time (Shift: bigStep). The line only knows the steps;
-- what's typed may be anything between min and max. set(n) runs while dragging, a few times a second at most.
local KNOB_SIZE = 14
function W.Slider(parent, label, min, max, step, bigStep, get, set)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(300, 22)
    f.label = W.Text(f, 12)
    f.label:SetPoint("LEFT")
    f.label:SetText(label)
    W.Note(label)
    local whole = step % 1 == 0 and min % 1 == 0
    local function Fit(n)
        n = math.max(min, math.min(max, n))
        return whole and math.floor(n + 0.5) or math.floor(n * 100 + 0.5) / 100
    end

    local s = CreateFrame("Slider", nil, f)
    f.slider = s
    s:SetOrientation("HORIZONTAL")
    s:SetSize(110, 20)
    s:SetMinMaxValues(min, max)
    s:SetValueStep(step)
    s:SetObeyStepOnDrag(true)
    s:EnableMouse(true)
    -- The client's own thumb follows the mouse unseen; ours is drawn where the value is.
    local thumb = s:CreateTexture(nil, "ARTWORK")
    thumb:SetColorTexture(0, 0, 0, 0)
    thumb:SetSize(KNOB_SIZE, KNOB_SIZE)
    s:SetThumbTexture(thumb)
    local back = W.ShadeTexture(s, 0.22)
    back:SetHeight(4)
    back:SetPoint("LEFT")
    back:SetPoint("RIGHT")
    local fill = W.AccentTexture(s, "BORDER")
    fill:SetHeight(4)
    fill:SetPoint("LEFT")
    local knob = s:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(KNOB)
    knob:SetSize(KNOB_SIZE, KNOB_SIZE)
    knob:SetVertexColor(unpack(W.TEXT))
    local function Draw(n)
        local x = (math.max(min, math.min(max, n)) - min) / math.max(1e-6, max - min) * (s:GetWidth() - KNOB_SIZE)
        fill:SetWidth(math.max(1, x + KNOB_SIZE / 2))
        knob:ClearAllPoints()
        knob:SetPoint("LEFT", x, 0)
    end

    local box, cancel
    local want, waiting         -- what the drag is at; is the next write already on its way
    local function Write()
        waiting = nil
        if want ~= nil and want ~= get() then set(want) end
        want = nil
    end
    local function Show(n)
        Draw(n)
        if not box:HasFocus() then box:SetText(tostring(n)) end
    end
    local function Put(n)
        n = Fit(n)
        if n ~= get() then set(n) end
        want = nil
        Draw(n)
        box:SetText(tostring(n))
    end
    s:SetScript("OnValueChanged", function(_, v, byHand)
        if not byHand then return end
        v = Fit(v)
        if v == (want or get()) then return end
        want = v
        Show(v)
        if not waiting then waiting = true; C_Timer.After(0.07, Write) end
    end)
    s:HookScript("OnMouseUp", Write)
    s:SetScript("OnEnter", function() knob:SetVertexColor(1, 1, 1) end)
    s:SetScript("OnLeave", function() knob:SetVertexColor(unpack(W.TEXT)) end)

    box = W.EditBox(f, 48)
    f.box = box
    box:SetHeight(20)
    W.Flat(box, 0.04, 0.04, 0.04, 1, 0.04, 0.04, 0.04, 1)
    box:SetJustifyH("RIGHT")
    box:SetTextInsets(4, 6, 0, 0)
    box:SetPoint("RIGHT")
    s:SetPoint("RIGHT", box, "LEFT", -10, 0)
    W.Tooltip(box, ("Click to type a number from %s to %s."):format(tostring(min), tostring(max)))
    local function Step(dir)
        Put((tonumber((box:GetText():gsub(",", "."))) or get()) + dir * (IsShiftKeyDown() and bigStep or step))
    end
    box:SetScript("OnEscapePressed", function(self) cancel = true; self:ClearFocus() end)
    box:HookScript("OnEditFocusGained", function(self) cancel = nil; self:HighlightText(); f:EnableMouseWheel(true) end)
    box:HookScript("OnEditFocusLost", function(self)
        f:EnableMouseWheel(false)
        self:HighlightText(0, 0)
        local n = not cancel and tonumber((self:GetText():gsub(",", ".")))
        cancel = nil
        if n then Put(n) else self:SetText(tostring(get())) end
    end)
    box:SetAltArrowKeyMode(false)
    box:SetScript("OnArrowPressed", function(_, key) if key == "UP" then Step(1) elseif key == "DOWN" then Step(-1) end end)
    f:SetScript("OnMouseWheel", function(_, dir) Step(dir > 0 and 1 or -1) end)
    f:EnableMouseWheel(false)       -- only while typing, so that scrolling the page over it changes nothing

    function f:Spread(width)
        local left = width - 58 - 12 - math.ceil(self.label:GetUnboundedStringWidth())        -- a long label takes its room from the line
        s:SetWidth(math.max(80, math.min(width >= 420 and 170 or 110, left)))
        self.label:SetPoint("RIGHT", s, "LEFT", -8, 0)
        Spread(self, width)
    end
    function f:Need() return math.ceil(self.label:GetUnboundedStringWidth()) + 58 + 80 + 12 end
    f.Refresh = function()
        local n = want or get()
        s:SetValue(n)
        Show(n)
    end
    f.Refresh()
    return f
end

-- A switch as a chip, for a row of things that are on or off: lit with a diamond when it's on.
function W.Chip(parent, label, get, set, tip, onChange)
    local c = CreateFrame("Button", nil, parent, "BackdropTemplate")
    c:SetHeight(26)
    c.mark = W.Icon(c, "diamond", 11)
    c.mark:SetPoint("LEFT", 8, 0)
    c.text = W.Text(c, 12)
    c.text:SetPoint("LEFT", 23, 0)
    c.text:SetText(label)
    local hl = c:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.06)
    c.Refresh = function()
        local on = get() and true or false
        if on then
            local r, g, b = W.Accent()
            local x, y, z = W.Shade(0.11)
            r, g, b = x + (r - x) * 0.24, y + (g - y) * 0.24, z + (b - z) * 0.24
            W.Paint(c, r, g, b, 1, r, g, b, 1)
            c.mark:SetVertexColor(W.AccentForText())
        else
            W.Flat(c, 0.12, 0.12, 0.12, 1, 0.12, 0.12, 0.12, 1)
            c.mark:SetVertexColor(0.36, 0.40, 0.45)
        end
        c.text:SetTextColor(unpack(on and W.TEXT or W.TEXT2))
        c:SetWidth(math.ceil(c.text:GetUnboundedStringWidth()) + 34)
    end
    c:SetScript("OnClick", function() set(not get()); c.Refresh(); if onChange then onChange() end end)
    W.OnAccent(function() c.Refresh() end)
    if tip then W.Tooltip(c, tip) end
    return c
end

-- Gold, silver and copper in a box each. It answers to what an edit box does, in text like "1g 20s 5c" ("" when
-- all three are empty): SetText, GetText, HasFocus, ClearFocus, and onChange(text).
local COIN = { { "g", "Interface\\MoneyFrame\\UI-GoldIcon", 58 }, { "s", "Interface\\MoneyFrame\\UI-SilverIcon", 40 }, { "c", "Interface\\MoneyFrame\\UI-CopperIcon", 40 } }
function W.MoneyBox(parent, onChange)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(146, 24)
    f.boxes = {}
    local x, quiet = 0, false
    for i, c in ipairs(COIN) do
        local b = W.EditBox(f, c[3], "", function() if not quiet and f.boxes[3] and onChange then onChange(f:GetText()) end end)
        b:SetPoint("LEFT", x, 0)
        b:SetTextInsets(5, 17, 0, 0)
        b:SetJustifyH("RIGHT")
        local t = b:CreateTexture(nil, "OVERLAY")
        t:SetTexture(c[2])
        t:SetSize(11, 11)
        t:SetPoint("RIGHT", -4, 0)
        b:SetScript("OnTabPressed", function() f.boxes[i % 3 + 1]:SetFocus() end)
        b:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)      -- typing replaces the 0
        b:HookScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
        f.boxes[i], x = b, x + c[3] + 4
    end
    function f:GetText()
        local out = {}
        for i, c in ipairs(COIN) do
            local n = strtrim(self.boxes[i]:GetText() or "")
            if n ~= "" and n ~= "0" then out[#out + 1] = n .. c[1] end
        end
        return table.concat(out, " ")
    end
    function f:SetText(text)
        text = text or ""
        quiet = true
        for i, c in ipairs(COIN) do self.boxes[i]:SetText(text:match("(%d+)" .. c[1]) or text:find("%d+[gsc]") and "0" or "") end
        if text ~= "" and not text:find("%d+[gsc]") then self.boxes[1]:SetText(text) end    -- a number alone is gold
        quiet = false
        if onChange then onChange(self:GetText()) end
    end
    function f:HasFocus() for _, b in ipairs(self.boxes) do if b:HasFocus() then return true end end return false end
    function f:ClearFocus() for _, b in ipairs(self.boxes) do b:ClearFocus() end end
    function f:SetCursorPosition() end
    function f:OnBlur(fn) for _, b in ipairs(self.boxes) do b:HookScript("OnEditFocusLost", fn) end end
    return f
end

-- The strip at the top of a small window, in the accent color.
function W.Band(parent, height)
    local band = parent:CreateTexture(nil, "BACKGROUND", nil, 5)
    band:SetTexture(WHITE)
    band:SetPoint("TOPLEFT", 1, -1)
    band:SetPoint("TOPRIGHT", -1, -1)
    band:SetHeight(height)
    W.OnAccent(function(r, g, b)
        if CreateColor then band:SetGradient("HORIZONTAL", CreateColor(r * 0.45, g * 0.45, b * 0.45, 0.75), CreateColor(r * 0.2, g * 0.2, b * 0.2, 0.35))
        else band:SetColorTexture(r * 0.3, g * 0.3, b * 0.3, 0.6) end
    end)
    return band
end

-- The game's color picker. onPick(r, g, b) runs as you move about in it;
-- onCancel() has to put back what was there before.
function W.PickColor(r, g, b, onPick, onCancel)
    local CPF = ColorPickerFrame
    if not CPF then return end
    local function Picked() onPick(CPF:GetColorRGB()) end
    if CPF.SetupColorPickerAndShow then
        CPF:SetupColorPickerAndShow({ r = r, g = g, b = b, hasOpacity = false,
            swatchFunc = Picked, cancelFunc = onCancel })
    else
        CPF.hasOpacity, CPF.func, CPF.cancelFunc = false, Picked, onCancel
        CPF:SetColorRGB(r, g, b)
        CPF:Hide()
        CPF:Show()
    end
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
    function f:Spread(width)
        box:ClearAllPoints()
        box:SetPoint("RIGHT")
        l:ClearAllPoints()
        l:SetPoint("LEFT")
        l:SetPoint("RIGHT", box, "LEFT", -8, 0)
        Spread(self, width)
    end
    Needs(f, l, 18)
    f.Refresh = function() box:SetBackdropColor(get()) end
    local function Apply(r, g, b)
        set(r, g, b)
        f.Refresh()
        if onChange then onChange() end
    end
    f:SetScript("OnClick", function()
        local r, g, b = get()
        W.PickColor(r, g, b, Apply, function() Apply(r, g, b) end)
    end)
    f.Refresh()
    return f
end

---------------------------------------------------------------------------
-- A row of tabs, or several when they don't fit: defs = { { key, label }, ... } or { { key = , label = }, ... }.
-- t.tight = true makes them narrower. t:Select(key) lights one, t:Place(width) lays them out and returns how high they are.
---------------------------------------------------------------------------
function W.Tabs(parent, defs, onClick)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(10, 26)
    f.list = {}
    local picked
    local function Paint(b)
        local on = b.key == picked
        b.line:SetShown(on)
        b.text:SetTextColor(unpack((on or b.over) and W.TEXT or W.TEXT2))
    end
    local function Make()
        local b = CreateFrame("Button", nil, f)
        b:SetHeight(26)
        b.text = W.Text(b, 13, nil, nil, nil, "medium")
        b.text:SetPoint("CENTER")
        b.text:SetJustifyH("CENTER")
        b.line = W.AccentTexture(b)
        b.line:SetHeight(2)
        b.line:SetPoint("BOTTOM")
        b:SetScript("OnEnter", function(self) self.over = true; Paint(self) end)
        b:SetScript("OnLeave", function(self) self.over = nil; Paint(self) end)
        b:SetScript("OnClick", function(self) onClick(self.key) end)
        f.list[#f.list + 1] = b
        return b
    end
    -- Other tabs than before; the frames are used again.
    function f:SetDefs(new)
        for i, d in ipairs(new) do
            local b = self.list[i] or Make()
            b.key = d.key or d[1]
            b.text:SetText(W.Title(d.label or d[2]))
            b:Show()
            Paint(b)
        end
        for i = #new + 1, #self.list do self.list[i]:Hide() end
    end
    function f:Select(key)
        picked = key
        for _, b in ipairs(self.list) do Paint(b) end
    end
    function f:Place(width)
        local x, y = 0, 0
        for _, b in ipairs(self.list) do
            if b:IsShown() then
                local w = math.ceil(b.text:GetUnboundedStringWidth()) + (self.tight and 14 or 22)
                if x > 0 and x + w > width + 1 then x, y = 0, y + 30 end
                b:SetWidth(w)
                b.line:SetWidth(w - (self.tight and 14 or 22))
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", x, -y)
                x = x + w + (self.tight and 2 or 4)
            end
        end
        self.wide = x - 4
        self:SetSize(math.max(1, width), y + 26)
        return y + 26
    end
    f:SetDefs(defs)
    W.OnAccent(function() for _, b in ipairs(f.list) do Paint(b) end end)
    return f
end

---------------------------------------------------------------------------
-- Pictures from the game's own files, cut to fill a frame and faded into it
---------------------------------------------------------------------------
-- art = { file ID, left, right, top, bottom, wide }: the part of the file that is picture, and how wide that is for
-- its height. fade: "bottom" darkens the bottom for text, "left" lets it come out of the background.
-- A loading screen of the game's: the picture is a band across it. The old ones have the game's logo hanging into
-- its top, WoW Forever's own (from this file on) are wider.
local NEW_SCREENS = 7900000
function W.Screen(id)
    if id >= NEW_SCREENS then return { id, 0, 1, 0.162, 0.838, 2.6 } end
    return { id, 0, 1, 0.25, 0.795, 2.45 }
end

function W.Art(parent, fade)
    local a = { tex = parent:CreateTexture(nil, "BACKGROUND", nil, 3) }
    a.tex:SetPoint("TOPLEFT", 1, -1)
    a.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    if fade == "bottom" and CreateColor then
        a.shade = parent:CreateTexture(nil, "BACKGROUND", nil, 4)
        a.shade:SetTexture(WHITE)
        a.shade:SetAllPoints(a.tex)
        a.shade:SetGradient("VERTICAL", CreateColor(0.02, 0.03, 0.04, 0.95), CreateColor(0.02, 0.03, 0.04, 0.05))
    end
    -- Only while it's to be seen: these files are big, and the game keeps what's used.
    function a:Set(art, w, h, alpha)
        self.tex:SetShown(art and true or false)
        if self.shade then self.shade:SetShown(art and true or false) end
        if not art then self.tex:SetTexture(nil) return end
        local l, r, t, b = art[2], art[3], art[4], art[5]
        local wide = art[6]
        local want = w / math.max(1, h)
        if want < wide then
            local cut = (r - l) * (1 - want / wide) / 2
            l, r = l + cut, r - cut
        else
            local cut = (b - t) * (1 - wide / want) / 2
            t, b = t + cut, b - cut
        end
        self.tex:SetTexture(art[1])
        self.tex:SetTexCoord(l, r, t, b)
        if fade == "left" and CreateColor then
            self.tex:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, alpha or 0.5))
        else
            self.tex:SetAlpha(alpha or 1)
        end
    end
    return a
end

-- A creature's face in a ring: p:Set(display ID or nil, r, g, b). Without one it's a skull.
function W.Portrait(parent, size)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(size, size)
    local back = p:CreateTexture(nil, "BACKGROUND")
    back:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Mask")
    back:SetVertexColor(0.05, 0.06, 0.08)
    back:SetAllPoints()
    p.face = p:CreateTexture(nil, "ARTWORK")
    p.face:SetPoint("TOPLEFT", 2, -2)
    p.face:SetPoint("BOTTOMRIGHT", -2, 2)
    p.none = W.Icon(p, "skull", size * 0.6, 0.45, 0.49, 0.54)
    p.none:SetPoint("CENTER")
    p.ring = p:CreateTexture(nil, "OVERLAY")
    p.ring:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Ring")
    p.ring:SetAllPoints()
    function p:Set(display, r, g, b)
        local shown = false
        if display and SetPortraitTextureFromCreatureDisplayID then
            if self.display ~= display then
                SetPortraitTextureFromCreatureDisplayID(self.face, display)
                self.display = display
            end
            shown = true
        end
        self.face:SetShown(shown)
        self.none:SetShown(not shown)
        self.ring:SetVertexColor(r or 0.35, g or 0.39, b or 0.44)
    end
    return p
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
        if s.OnScroll then s:OnScroll(v, view) end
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
        f.title = W.Text(f, 16, 1, 1, 1, "title")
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
-- Items: { cols = { ... }, r, g, b, mark = bool, tint = { r, g, b, a } behind the row, onClick = fn, itemID = n,
-- tip = fn(tooltip) }, or
-- { cols = {}, rule = text } for a line across with a word in front
-- Rows with itemID show the item tooltip on hover; rows with tip fill the tooltip themselves;
-- other rows show the full text of any cell that's cut off.
--
-- One column stretches to take the width the others leave (the one marked flex,
-- else the widest left-aligned one), so lists grow with the window. nRows is the
-- starting height: anchor the list's bottom too and it shows as many rows as fit. size: of the text, 12 unless said.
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

-- What both kinds of list share: as many rows as fit, the wheel, the thumb and an empty text. make(f, i) gives a
-- row its pieces, fill(row, item) writes one, resize(row, width) is for when the width changes.
local function Lister(parent, rowH, nRows, make, fill, resize)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(rowH * nRows)
    f.rows, f.data, f.offset, f.visible = {}, {}, 0, nRows

    local function MakeRow(i)
        local row = CreateFrame("Button", nil, f)
        row:SetHeight(rowH)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * rowH)
        row:SetPoint("TOPRIGHT", -ROW_INSET, -(i - 1) * rowH)
        local stripe = row:CreateTexture(nil, "BACKGROUND")
        stripe:SetAllPoints()
        stripe:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.025 or 0)
        row.tint = row:CreateTexture(nil, "BACKGROUND", nil, 1)
        row.tint:SetAllPoints()
        row.tint:Hide()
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
        make(row)
        resize(row, f:GetWidth() - ROW_INSET)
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
                fill(row, item)
                local tint = item.tint
                row.tint:SetShown(tint ~= nil)
                if tint then row.tint:SetColorTexture(tint[1], tint[2], tint[3], tint[4]) end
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
            for _, row in ipairs(self.rows) do resize(row, w - ROW_INSET) end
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

function W.List(parent, columns, rowH, nRows, size)
    local flex = FlexColumn(columns)
    return Lister(parent, rowH, nRows, function(row)
        row.cols = {}
        for c, col in ipairs(columns) do
            local fs = W.Text(row, size or 12)
            fs:SetJustifyH(col[2] or "LEFT")
            row.cols[c] = fs
        end
        row.rule = W.Text(row, 11, 0.6, 0.63, 0.67)
        row.rule:SetPoint("LEFT", LIST_PAD, 0)
        row.ruleLine = row:CreateTexture(nil, "ARTWORK")
        row.ruleLine:SetColorTexture(1, 1, 1, 0.3)
        row.ruleLine:SetHeight(1)
        row.ruleLine:SetPoint("LEFT", row.rule, "RIGHT", 6, 0)
        row.ruleLine:SetPoint("RIGHT", -6, 0)
    end, function(row, item)
        row.rule:SetText(item.rule or "")
        row.ruleLine:SetShown(item.rule ~= nil)
        for c, fs in ipairs(row.cols) do
            fs:SetText(item.cols[c] or "")
            fs:SetTextColor(item.r or 0.9, item.g or 0.9, item.b or 0.9)
        end
    end, function(row, width) LayoutCells(row.cols, columns, flex, width) end)
end

-- The same list with a picture and two lines to a row, for things rather than numbers. An item may have cols too
-- (the first is its title then), and any of:
--   { icon, title, sub, value, below = under the value, tag = { text, r, g, b }, button = { text, fn, tip },
--     bar = 0 to 1 along the bottom, dim = true, and mark, onClick, tip, itemID as above }
function W.Rows(parent, rowH, nRows)
    local size = rowH - 12
    return Lister(parent, rowH, nRows, function(row)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.icon:SetSize(size, size)
        row.icon:SetPoint("LEFT", 8, 0)
        row.title = W.Text(row, 12)
        row.sub = W.Text(row, 11, 0.58, 0.61, 0.65)
        row.value = W.Text(row, 12, 1, 1, 1)
        row.value:SetJustifyH("RIGHT")
        row.below = W.Text(row, 11, 0.58, 0.61, 0.65)
        row.below:SetJustifyH("RIGHT")
        row.tag = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.tag:SetHeight(15)
        row.tag.text = W.Text(row.tag, 10)
        row.tag.text:SetPoint("CENTER")
        row.button = W.Button(row, "", 60, 22, function(self) if self.fn then self.fn() end end)
        row.button:SetPoint("RIGHT", -6, 0)
        row.button:HookScript("OnEnter", function(self)
            if not self.tip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        row.button:HookScript("OnLeave", GameTooltip_Hide)
        row.bar = W.AccentTexture(row, "OVERLAY")
        row.bar:SetHeight(2)
        row.bar:SetPoint("BOTTOMLEFT")
        row.cols = { row.title, row.sub }
    end, function(row, item)
        local cols = item.cols or {}
        local left = item.icon and size + 16 or 8
        row.icon:SetShown(item.icon ~= nil)
        row.icon:SetTexture(item.icon)
        row.icon:SetDesaturated(item.dim or false)
        local b = item.button
        row.button:SetShown(b ~= nil)
        if b then
            row.button.text:SetText(b[1])
            row.button.fn, row.button.tip = b[2], b[3]
            row.button:SetWidth(math.ceil(row.button.text:GetStringWidth()) + 18)
        end
        local right = b and row.button:GetWidth() + 14 or 8
        local two, twoRight = item.sub ~= nil and item.sub ~= "", item.below ~= nil and item.below ~= ""
        local up, down = 8, -8
        row.value:SetText(item.value or "")
        row.below:SetText(item.below or "")
        for fs, y in pairs({ [row.value] = twoRight and up or 0, [row.below] = down }) do
            fs:ClearAllPoints()
            fs:SetPoint("RIGHT", -right, y)
        end
        local t = item.tag
        row.tag:SetShown(t ~= nil)
        local tagged = 0
        if t then
            row.tag.text:SetText(t[1])
            row.tag.text:SetTextColor(t[2], t[3], t[4])
            row.tag:SetWidth(math.ceil(row.tag.text:GetStringWidth()) + 10)
            W.Paint(row.tag, t[2] * 0.2, t[3] * 0.2, t[4] * 0.2, 1, t[2] * 0.7, t[3] * 0.7, t[4] * 0.7, 1)
            tagged = row.tag:GetWidth() + 6
        end
        local width = row:GetWidth()
        local function Room(fs) return (fs:GetText() or "") ~= "" and math.ceil(fs:GetStringWidth()) + 10 or 0 end
        row.title:SetText(item.title or cols[1] or "")
        row.sub:SetText(item.sub or "")
        local room = math.max(30, width - left - right - Room(row.value) - tagged)
        for fs, y in pairs({ [row.title] = two and up or 0, [row.sub] = down }) do
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", left, y)
        end
        row.title:SetWidth(room)
        row.sub:SetWidth(math.max(30, width - left - right - Room(row.below)))
        if t then
            row.tag:ClearAllPoints()
            row.tag:SetPoint("LEFT", left + math.min(room, math.ceil(row.title:GetUnboundedStringWidth())) + 6, two and up or 0)
        end
        local c = item.dim and 0.55 or 0.92
        row.title:SetTextColor(item.r or c, item.g or c, item.b or c)
        row.bar:SetShown((item.bar or 0) > 0)
        if item.bar and item.bar > 0 then row.bar:SetWidth(math.max(1, width * math.min(1, item.bar))) end
    end, function() end)       -- written again anyway when the width changes
end

-- Column titles for a W.List. Anchor it with the same left and right edges as the list.
-- onSort(column) makes the names of the columns buttons; f:Sorted(column, up) then puts an arrow at one.
function W.ListHeader(parent, columns, labels, onSort)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(onSort and 24 or 18)
    local flex = FlexColumn(columns)
    local cells = {}
    for c, col in ipairs(columns) do
        local fs = onSort and W.Text(f, 12, unpack(W.TEXT2)) or W.Text(f, 11, 0.55, 0.55, 0.55)
        fs:SetJustifyH(col[2] or "LEFT")
        fs:SetText(W.Title(labels[c]))
        cells[c] = fs
        if onSort then
            local b = CreateFrame("Button", nil, f)
            b:SetPoint("LEFT", fs)
            b:SetPoint("RIGHT", fs)
            b:SetHeight(24)
            b:SetScript("OnEnter", function() fs:SetTextColor(unpack(W.TEXT)) end)
            b:SetScript("OnLeave", function() fs:SetTextColor(unpack(f.by == c and W.TEXT or W.TEXT2)) end)
            b:SetScript("OnClick", function() onSort(c) end)
            f.buttons = f.buttons or {}
            f.buttons[c] = b
        end
    end
    if onSort then
        local arrow = W.Icon(f, "down", 9, unpack(W.TEXT))
        arrow:Hide()
        function f:Sorted(by, up)
            self.by = by
            for c, fs in ipairs(cells) do fs:SetTextColor(unpack(c == by and W.TEXT or W.TEXT2)) end
            W.SetIcon(arrow, up and "fold" or "down")
            arrow:ClearAllPoints()
            local fs, away = cells[by], math.ceil(cells[by]:GetUnboundedStringWidth()) + 5
            if columns[by][2] == "RIGHT" then arrow:SetPoint("RIGHT", fs, "RIGHT", -away, 0) else arrow:SetPoint("LEFT", fs, "LEFT", away, 0) end
            arrow:Show()
        end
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
