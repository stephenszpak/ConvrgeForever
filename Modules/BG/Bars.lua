-- BG Timers bars: a stack of countdown bars under a movable anchor.
--
--   B.Start(key, label, seconds, icon, side, maxSeconds)  timed bar (side = "alliance" | "horde" | "other")
--   B.Static(key, label, percent, icon, side)              bar that shows a percentage (boss health)
--   B.Get(key), B.Stop(key), B.StopMatching(prefix), B.StopAll()
--   B.Apply()                                              re-read size, colors, position from settings
--   B.Elapsed(key, label, since, icon, side)               bar that counts up from GetTime() value `since`
-- B.Start's optional 7th argument onDone(bar) runs instead of removing the bar when it runs out.
-- icon is a file ID/path, or { file, left, right, top, bottom } for a cropped texture.

local _, CF = ...
local W = CF.W
local D = CF.BG
local B = {}
D.Bars = B

local floor, format, GetTime = math.floor, string.format, GetTime
local db
local active, pool = {}, {}

---------------------------------------------------------------------------
-- Look: the bars borrow the skin of the UI you run.
--   eui    EllesmereUI's skin API: its bar texture (S.ApplyBarFill), font, panel color, accent
--   naowh  NaowhForever's theme (_G.NaowhForever.THEME), font and gradient bar texture
--   plain  ConvrgeForever's own flat look
-- db.style = "auto" picks EllesmereUI, then NaowhForever, then plain.
---------------------------------------------------------------------------
local function Naowh()
    local ns = _G.NaowhForever
    if type(ns) == "table" and type(ns.THEME) == "table" and type(ns.THEME.bg) == "table" then return ns end
end

function B.Available(style)
    if style == "eui" then return W.EUI() and true or false end
    if style == "naowh" then return Naowh() ~= nil end
    return true
end

function B.StyleInUse()
    local want = (db and db.style) or "auto"
    if want ~= "auto" then return B.Available(want) and want or "plain" end
    if B.Available("eui") then return "eui" end
    if B.Available("naowh") then return "naowh" end
    return "plain"
end

local function Call(fn, ...)
    if type(fn) ~= "function" then return end
    local res = { pcall(fn, ...) }
    if res[1] then return unpack(res, 2, 5) end   -- colors come back as r, g, b, a
end

-- { style, font, flags, bg = {r,g,b,a}, border = {r,g,b,a}, accent = {r,g,b}, text = {r,g,b}, texture }
function B.Look()
    local style = B.StyleInUse()
    local look = { style = style, border = { 0, 0, 0, 1 }, text = { 1, 1, 1 }, texture = W.WHITE }
    if style == "eui" then
        local S = W.skin
        look.font, look.flags = Call(S.GetFont)
        local r, g, b, a = Call(S.GetPanelColor)
        if r and g and b then look.bg = { r, g, b, math.min(a or 1, 0.85) } end
        look.accent = { Call(S.GetAccentColor) }
    elseif style == "naowh" then
        local ns = Naowh()
        local T = ns.THEME
        look.font = Call(ns.HeadingFontPath) or Call(ns.UIFontPath)
        look.bg = { T.bg.r, T.bg.g, T.bg.b, 0.85 }
        local a = T.accent or T.accentSoft
        if a then look.accent = { a.r, a.g, a.b } end
        if T.fg then look.text = { T.fg.r, T.fg.g, T.fg.b } end
        if type(ns.MEDIA) == "string" then look.texture = ns.MEDIA .. "NaowhGradient.tga" end
    end
    look.font = look.font or W.FontPath() or STANDARD_TEXT_FONT
    look.flags = look.flags or ""
    look.bg = look.bg or { 0.04, 0.04, 0.04, 0.75 }
    if not look.accent or not (look.accent[1] and look.accent[2] and look.accent[3]) then look.accent = { W.Accent() } end
    return look
end

-- Plain font strings (not W.Text) so window skinning never resizes the bars' text.
function B.Font(parent, size)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "")
    fs:SetTextColor(1, 1, 1)
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    return fs
end

function B.SetFont(fs, look, size)
    fs:SetFont(look.font, size, look.flags)
    if not fs:GetFont() then   -- the font file didn't load
        fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, look.flags)
    end
    fs:SetTextColor(look.text[1], look.text[2], look.text[3])
end

-- Panel background + 1px border on a BackdropTemplate frame, in the current look.
function B.Paint(frame, look, borderColor)
    local c, e = look.bg, borderColor or look.border
    W.Flat(frame, c[1], c[2], c[3], c[4], e[1], e[2], e[3], e[4] or 1)
end

local anchor = CreateFrame("Frame", "ConvrgeBGBars", UIParent, "BackdropTemplate")
anchor:SetSize(220, 18)
anchor:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
anchor:SetMovable(true)
anchor:SetClampedToScreen(true)
anchor:EnableMouse(true)
anchor:RegisterForDrag("LeftButton")
anchor:Hide()
anchor.text = B.Font(anchor, 11)
anchor.text:SetPoint("CENTER")
anchor.text:SetText("BG Timers: drag to move")
anchor:SetScript("OnDragStart", function(self) self:StartMoving() end)
anchor:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    db.point = { p, rp, x, y }
end)
B.anchor = anchor

function B.Color(side)
    local c = (db and db.colors[side]) or (db and db.colors.other) or { 1, 0.75, 0.15 }
    return c[1], c[2], c[3]
end

local function FormatTime(t)
    if t >= 60 then return format("%d:%02d", floor(t / 60), floor(t % 60)) end
    if t >= 10 then return format("%d", floor(t)) end
    return format("%.1f", t)
end

local function SetIcon(tex, icon)
    if type(icon) == "table" then
        tex:SetTexture(icon[1])
        tex:SetTexCoord(icon[2] or 0, icon[3] or 1, icon[4] or 0, icon[5] or 1)
    else
        tex:SetTexture(icon or 134400)
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
end

---------------------------------------------------------------------------
-- Bar frames
---------------------------------------------------------------------------
local function OnUpdate(bar)
    local left = bar.expires - GetTime()
    if left <= 0 then
        local done = bar.onDone
        bar.onDone = nil
        if done then done(bar) else B.Stop(bar.key) end
        return
    end
    bar.sb:SetValue(left)
    bar.time:SetText(FormatTime(left))
end

local look   -- resolved once per Apply, reused for every bar

local function Fill(bar)
    if look.style == "eui" and W.skin and W.skin.ApplyBarFill then
        pcall(W.skin.ApplyBarFill, bar.sb, true)   -- EUI's bar texture (it also sets its own color...)
    else
        bar.sb:SetStatusBarTexture(look.texture)
    end
    local r, g, b = B.Color(bar.side)            -- ...so the side color goes on after it
    bar.sb:SetStatusBarColor(r, g, b, 1)
end

local function Style(bar)
    look = look or B.Look()
    local h = db.height
    local size = math.max(9, math.min(16, h - 6))
    bar:SetSize(db.width, h)
    B.Paint(bar, look)
    bar.icon:ClearAllPoints()
    bar.icon:SetPoint("TOPLEFT", 1, -1)
    bar.icon:SetSize(h - 2, h - 2)
    bar.icon:SetShown(db.icons)
    bar.sb:ClearAllPoints()
    if db.icons then
        bar.sb:SetPoint("TOPLEFT", bar.icon, "TOPRIGHT", 1, 0)
    else
        bar.sb:SetPoint("TOPLEFT", 1, -1)
    end
    bar.sb:SetPoint("BOTTOMRIGHT", -1, 1)
    B.SetFont(bar.label, look, size)
    B.SetFont(bar.time, look, size)
    Fill(bar)
end

local function NewBar()
    local bar = tremove(pool)
    if bar then return bar end
    bar = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    bar:SetFrameStrata("MEDIUM")
    bar.icon = bar:CreateTexture(nil, "ARTWORK")
    bar.sb = CreateFrame("StatusBar", nil, bar)
    bar.sb:SetStatusBarTexture(W.WHITE)
    bar.label = B.Font(bar.sb, 12)
    bar.label:SetPoint("LEFT", 4, 0)
    bar.label:SetJustifyH("LEFT")
    bar.label:SetWordWrap(false)
    bar.time = B.Font(bar.sb, 12)
    bar.time:SetPoint("RIGHT", -4, 0)
    bar.label:SetPoint("RIGHT", bar.time, "LEFT", -4, 0)
    return bar
end

-- Timed bars by time left, then percentage bars.
local function Layout()
    local list = {}
    for _, bar in pairs(active) do list[#list + 1] = bar end
    table.sort(list, function(a, b)
        local ea, eb = a.expires or math.huge, b.expires or math.huge
        if ea ~= eb then return ea < eb end
        return a.key < b.key
    end)
    local gap = 2
    for i, bar in ipairs(list) do
        bar:ClearAllPoints()
        local off = (i - 1) * (db.height + gap) + gap
        if db.growUp then
            bar:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, off)
        else
            bar:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -off)
        end
    end
end

local function Acquire(key, label, icon, side)
    local bar = active[key]
    if not bar then
        bar = NewBar()
        bar.key = key
        active[key] = bar
    end
    bar.side, bar.labelText = side or "other", label
    SetIcon(bar.icon, icon)
    bar.label:SetText(label)
    Style(bar)
    bar:Show()
    return bar
end

local function OnElapsed(bar)
    local t = floor(GetTime() - bar.since)
    if t ~= bar.shownSecond then
        bar.shownSecond = t
        bar.time:SetText(format("+%d:%02d", floor(t / 60), t % 60))
    end
end

function B.Start(key, label, seconds, icon, side, maxSeconds, onDone)
    if not db or not seconds or seconds <= 0 then return end
    local bar = Acquire(key, label, icon, side)
    bar.onDone, bar.since = onDone, nil
    bar.expires = GetTime() + seconds
    bar.sb:SetMinMaxValues(0, math.max(maxSeconds or seconds, seconds))
    bar.sb:SetValue(seconds)
    bar.time:SetText(FormatTime(seconds))
    bar:SetScript("OnUpdate", OnUpdate)
    Layout()
    return bar
end

function B.Static(key, label, percent, icon, side)
    if not db then return end
    local isNew = not active[key]
    local bar = Acquire(key, label, icon, side)
    bar.expires, bar.onDone, bar.since = nil, nil, nil
    bar:SetScript("OnUpdate", nil)
    bar.sb:SetMinMaxValues(0, 100)
    bar.sb:SetValue(percent)
    bar.time:SetText(format("%.1f%%", percent))
    if isNew then Layout() end
    return bar
end

function B.Elapsed(key, label, since, icon, side)
    if not db then return end
    local bar = Acquire(key, label, icon, side)
    bar.expires, bar.onDone, bar.since, bar.shownSecond = nil, nil, since, nil
    bar.sb:SetMinMaxValues(0, 1)
    bar.sb:SetValue(1)
    bar:SetScript("OnUpdate", OnElapsed)
    OnElapsed(bar)
    Layout()
    return bar
end

function B.Remaining(bar)
    return bar and bar.expires and (bar.expires - GetTime()) or 0
end

function B.Get(key) return active[key] end

function B.Stop(key)
    local bar = active[key]
    if not bar then return end
    active[key] = nil
    bar:SetScript("OnUpdate", nil)
    bar:Hide()
    bar:ClearAllPoints()
    pool[#pool + 1] = bar
    Layout()
end

function B.StopMatching(prefix)
    for key in pairs(active) do
        if key:sub(1, #prefix) == prefix then B.Stop(key) end
    end
end

function B.StopAll()
    for key in pairs(active) do B.Stop(key) end
end

function B.StopAllExcept(prefix)
    for key in pairs(active) do
        if key:sub(1, #prefix) ~= prefix then B.Stop(key) end
    end
end

function B.Count()
    local n = 0
    for _ in pairs(active) do n = n + 1 end
    return n
end

function B.Apply()
    look = B.Look()
    anchor:SetSize(db.width, 18)
    local a = look.accent
    B.Paint(anchor, look, { a[1], a[2], a[3], 1 })
    B.SetFont(anchor.text, look, 11)
    anchor:ClearAllPoints()
    local pt = db.point
    if pt then
        anchor:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
    else
        anchor:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
    end
    for _, bar in pairs(active) do Style(bar) end
    Layout()
end

function B.Init(settings)
    db = settings
    B.Apply()
end
