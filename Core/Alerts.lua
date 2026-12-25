-- Alerts: short messages on screen from any feature, stacked in one place so they
-- never cover each other or pile up. Move them with /cf move.
--
--   CF.Alerts.Show({ key, text, icon, color = { r, g, b }, seconds = 4, sound = SOUNDKIT id })
--
-- An alert with the same key as one already up replaces it. Four show at once,
-- the rest wait their turn (a waiting one is dropped after 10 s: it's old news).

local _, CF = ...
local W = CF.W
local D = CF.Display
local A = {}
CF.Alerts = A

local MAX_UP, MAX_WAIT, H, GAP = 4, 10, 30, 4
local up, queue, pool = {}, {}, {}
local anchor
local lastSound = 0

local function NewRow()
    local r = CreateFrame("Frame", nil, anchor, "BackdropTemplate")
    r:SetSize(300, H)
    r.icon = D.Icon(r)
    r.icon:SetPoint("LEFT", 4, 0)
    r.icon:Style(H - 8)
    r.text = r:CreateFontString(nil, "OVERLAY")
    r.text:SetPoint("RIGHT", -8, 0)
    r.text:SetJustifyH("LEFT")
    r.text:SetWordWrap(false)
    return r
end

local function Layout()
    for i, a in ipairs(up) do
        a.row:ClearAllPoints()
        a.row:SetPoint("TOP", anchor, "TOP", 0, -(i - 1) * (H + GAP))
    end
end

local function Fill(a)
    local r, look = a.row, D.Look()
    D.SetFont(r.text, look, 14)
    D.Paint(r, look)
    r.icon:SetShown(a.icon and true or false)
    r.icon:SetIcon(a.icon)
    r.text:SetPoint("LEFT", a.icon and H + 4 or 10, 0)
    local c = a.color or { 1, 1, 1 }
    r.text:SetTextColor(c[1], c[2], c[3])
    r.text:SetText(a.text)
    r:Show()
end

local Next

local function Remove(a)
    for i, x in ipairs(up) do
        if x == a then
            table.remove(up, i)
            a.row:Hide()
            pool[#pool + 1] = a.row
            a.row = nil
            break
        end
    end
    Next()
    Layout()
end

local function Timer(a)
    a.token = (a.token or 0) + 1
    local token = a.token
    C_Timer.After(a.seconds or 4, function() if a.token == token and a.row then Remove(a) end end)
end

local function Put(a)
    a.row = table.remove(pool) or NewRow()
    up[#up + 1] = a
    Fill(a)
    Timer(a)
    if a.sound and GetTime() - lastSound > 0.5 then   -- several at once make one sound
        lastSound = GetTime()
        PlaySound(a.sound, "Master")
    end
    Layout()
end

function Next()
    while #queue > 0 and #up < MAX_UP do
        local a = table.remove(queue, 1)
        if GetTime() - a.at < MAX_WAIT then Put(a) end
    end
end

local function Init()
    if anchor then return end
    anchor = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    anchor:SetSize(300, H)
    anchor:SetFrameStrata("HIGH")
    CF.Layout.Register("alerts", {
        frame = anchor, label = "Alerts", default = { "TOP", "TOP", 0, -220 }, place = true, edge = "TOP",
    })
end

function A.Show(a)
    Init()
    a.at = GetTime()
    for _, x in ipairs(up) do
        if a.key and x.key == a.key then
            x.text, x.icon, x.color, x.seconds = a.text, a.icon, a.color, a.seconds
            Fill(x)
            Timer(x)
            return
        end
    end
    for i, x in ipairs(queue) do if a.key and x.key == a.key then queue[i] = a return end end
    if #up < MAX_UP then Put(a) else queue[#queue + 1] = a end
end

function A.Hide(key)
    for i = #queue, 1, -1 do if queue[i].key == key then table.remove(queue, i) end end
    for _, x in ipairs(up) do if x.key == key then Remove(x) return end end
end

function A.Up() return up end
