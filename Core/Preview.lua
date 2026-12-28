-- The preview beside a feature's settings: the feature drawn by its own code with made-up data, over a landscape.
-- It's a copy: what's on the game screen isn't touched, and it works while the feature is off.
--
--   A feature has one when it has
--       Sample = function(f, stage) return copy end
--   which makes the copy inside the frame `stage`, once, at the first look:
--       copy.frame        what is put in the middle, and made smaller when it doesn't fit
--       copy:Draw()       draws it by the options as they are now
--       copy:Size()       how much room it takes, when that's more than the frame (else the frame's size)
--       copy:Tick(now)    for what moves: every frame, only while it's looked at
--
--   SampleWide = function(f)   beside Sample: true while it's long and flat, like an experience bar. The preview is
--                             then a strip above the settings instead of a panel beside them.
--
--   CF.Preview.Pane(parent)   the panel: :Present(f, high, strip), :Hide(), :Draw(); P.STRIP is how high a strip is
--   CF.Preview.Changed(f)     an option of f changed (Features.lua says so)

local _, CF = ...
local W = CF.W
local P = {}
CF.Preview = P

local MARGIN, TALLEST = 14, 470
P.STRIP = 104
local copies = {}           -- feature -> its copy, or false when making it failed
local panes = {}

local function Copy(f, stage)
    if copies[f] == nil then
        local hold = CreateFrame("Frame", nil, stage)
        hold:SetAllPoints()
        local ok, copy = CF.Try("preview " .. f.key, f.Sample, f, hold)
        copies[f] = ok and copy or false
        if copies[f] then copies[f].hold = hold else hold:Hide() end
    end
    return copies[f]
end

function P.Pane(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:Hide()
    p.title = W.Header(p, "Preview")
    p.title:SetPoint("TOPLEFT", 0, -2)
    p.scaled = W.Text(p, 12, unpack(W.TEXT2))
    p.scaled:SetPoint("TOPRIGHT", 0, -3)
    local stage = CreateFrame("Frame", nil, p)
    p.stage = stage
    stage:SetPoint("TOPLEFT", 0, -26)
    stage:SetPoint("TOPRIGHT", 0, -26)
    stage:SetClipsChildren(true)
    stage.back = stage:CreateTexture(nil, "BACKGROUND")
    stage.back:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Scene")
    stage.back:SetAllPoints()
    p.note = W.Text(p, 12, unpack(W.TEXT2))
    p.note:SetWordWrap(true)

    function p:Draw()
        local f, wide, high = self.f, stage:GetWidth(), stage:GetHeight()
        if not f or not wide or wide <= 1 then return end
        for g, c in pairs(copies) do if c and g ~= f and c.hold:GetParent() == stage then c.hold:Hide() end end
        local copy = Copy(f, stage)
        self.note:SetText(not copy and "The preview was stopped by an error, see /cf report."
            or f.db.on and "Every change shows here at once." or "It's switched off. This is how it would look.")
        if not copy then self.scaled:SetText("") return end
        copy.hold:SetParent(stage)
        copy.hold:SetAllPoints(stage)
        copy.hold:Show()
        if not CF.Try("preview " .. f.key, copy.Draw, copy) then
            copy.hold:Hide()
            copies[f] = false
            return self:Draw()
        end
        local w, h
        if copy.Size then w, h = copy:Size() else w, h = copy.frame:GetSize() end
        local scale = math.min(1, (wide - 2 * MARGIN) / math.max(1, w), (high - 2 * MARGIN) / math.max(1, h))
        scale = math.max(0.05, scale)
        copy.frame:SetScale(scale)
        copy.frame:ClearAllPoints()
        copy.frame:SetPoint("CENTER", copy.hold, "CENTER")
        self.scaled:SetText(scale < 0.995 and ("Shown at %d%%"):format(scale * 100) or "")
    end

    -- high: how much room there is for all of it; strip: the wide, low one, with its line of text at the top
    function p:Present(f, high, strip)
        self.f = f
        stage:SetHeight(strip and P.STRIP - 26 or math.max(120, math.min(TALLEST, high - 26 - 44)))
        self.note:ClearAllPoints()
        if strip then
            self.note:SetPoint("TOPLEFT", self.title, "TOPRIGHT", 12, -1)
        else
            self.note:SetPoint("TOPLEFT", stage, "BOTTOMLEFT", 0, -10)
            self.note:SetPoint("TOPRIGHT", stage, "BOTTOMRIGHT", 0, -10)
        end
        self:Show()
        self:Draw()
    end

    -- OnUpdate only runs while the page is open.
    stage:SetScript("OnUpdate", function()
        local copy = p.f and copies[p.f]
        if copy and copy.Tick and not CF.Try("preview " .. p.f.key, copy.Tick, copy, GetTime()) then copy.Tick = nil end
    end)
    stage:SetScript("OnSizeChanged", function(_, w, h)
        -- As much of the picture as has the stage's shape; a strip has it squeezed, else it's all plain
        local shape = math.min(2.6, w and h and h > 0 and w / h * 2 or 1)
        if shape > 1 then stage.back:SetTexCoord(0, 1, 0.5 - 0.5 / shape, 0.5 + 0.5 / shape)
        else stage.back:SetTexCoord(0.5 - shape / 2, 0.5 + shape / 2, 0, 1) end
        if p:IsVisible() then p:Draw() end
    end)
    panes[#panes + 1] = p
    return p
end

function P.Changed(f)
    for _, p in ipairs(panes) do
        if p.f == f and p:IsVisible() then
            if f.SampleWide then p:GetParent().Layout() else p:Draw() end
        end
    end
end
W.OnSkinChanged(function() for _, p in ipairs(panes) do if p:IsVisible() then p:Draw() end end end)
