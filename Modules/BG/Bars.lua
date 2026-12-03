-- BG Timers bars: a stack of countdown bars under a movable anchor.
--
--   B.Start(key, label, seconds, icon, side, maxSeconds)  timed bar (side = "alliance" | "horde" | "other")
--   B.Static(key, label, percent, icon, side)              bar that shows a percentage (boss health)
--   B.Get(key), B.Stop(key), B.StopMatching(prefix), B.StopAll()
--   B.Apply()                                              re-read size, colors, position from settings
-- icon is a file ID/path, or { file, left, right, top, bottom } for a cropped texture.

local _, CF = ...
local W = CF.W
local D = CF.BG
local B = {}
D.Bars = B

local floor, format, GetTime = math.floor, string.format, GetTime
local db
local active, pool = {}, {}

-- Plain font strings (not W.Text) so window skinning never resizes the bars' text.
function B.Font(parent, size)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "")
    fs:SetTextColor(1, 1, 1)
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    return fs
end

local anchor = CreateFrame("Frame", "ConvrgeBGBars", UIParent, "BackdropTemplate")
anchor:SetSize(220, 18)
anchor:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
anchor:SetMovable(true)
anchor:SetClampedToScreen(true)
anchor:EnableMouse(true)
anchor:RegisterForDrag("LeftButton")
anchor:Hide()
W.Flat(anchor, 0.1, 0.1, 0.1, 0.85, 0.31, 0.76, 0.97, 1)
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
        B.Stop(bar.key)
        return
    end
    bar.sb:SetValue(left)
    bar.time:SetText(FormatTime(left))
end

local function Style(bar)
    local h = db.height
    local size = math.max(9, math.min(16, h - 6))
    bar:SetSize(db.width, h)
    bar.icon:SetSize(h, h)
    bar.icon:SetShown(db.icons)
    bar.sb:ClearAllPoints()
    if db.icons then
        bar.sb:SetPoint("TOPLEFT", bar.icon, "TOPRIGHT", 1, 0)
    else
        bar.sb:SetPoint("TOPLEFT")
    end
    bar.sb:SetPoint("BOTTOMRIGHT")
    local font, _, flags = bar.label:GetFont()
    bar.label:SetFont(font, size, flags)
    bar.time:SetFont(font, size, flags)
    local r, g, b = B.Color(bar.side)
    bar.sb:SetStatusBarColor(r, g, b, 1)
end

local function NewBar()
    local bar = tremove(pool)
    if bar then return bar end
    bar = CreateFrame("Frame", nil, UIParent)
    bar:SetFrameStrata("MEDIUM")
    bar.icon = bar:CreateTexture(nil, "ARTWORK")
    bar.icon:SetPoint("TOPLEFT")
    bar.sb = CreateFrame("StatusBar", nil, bar)
    bar.sb:SetStatusBarTexture(W.WHITE)
    local bg = bar.sb:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.6)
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

function B.Start(key, label, seconds, icon, side, maxSeconds)
    if not db or not seconds or seconds <= 0 then return end
    local bar = Acquire(key, label, icon, side)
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
    bar.expires = nil
    bar:SetScript("OnUpdate", nil)
    bar.sb:SetMinMaxValues(0, 100)
    bar.sb:SetValue(percent)
    bar.time:SetText(format("%.1f%%", percent))
    if isNew then Layout() end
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

function B.Count()
    local n = 0
    for _ in pairs(active) do n = n + 1 end
    return n
end

function B.Apply()
    anchor:SetSize(db.width, 18)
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
