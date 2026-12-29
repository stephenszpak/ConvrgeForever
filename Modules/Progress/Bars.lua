-- Progress: the experience and reputation bars. Both are drawn by MakeBar below: a
-- stack of fills, each reaching as far as everything in front of it plus its own part,
-- with three texts on top. Nothing runs while nothing changes: a gain is lit up by an
-- animation the client plays by itself.
-- Names were checked against the 1.60.1 interface code.

local _, CF = ...
local P = CF.Progress
local W, D, Plain = CF.W, CF.Display, CF.Plain

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end

local function Call(t, name, ...)
    local fn = t and t[name]
    if type(fn) == "function" then return fn(...) end
end

local function Comma(n)
    local s = ("%d"):format(math.floor(n + 0.5))
    local k = 1
    while k > 0 do s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") end
    return s
end

local function Percent(now, need) return ("%.1f%%"):format(math.floor(now / need * 1000) / 10) end

local function Duration(s)
    local m = math.max(1, math.floor(s / 60 + 0.5))
    if m >= 6000 then return "100h+" end
    if m >= 60 then return ("%dh %02dm"):format(math.floor(m / 60), m % 60) end
    return m .. "m"
end

local function Line(tt, left, right, r, g, b) tt:AddDoubleLine(left, right, 0.7, 0.7, 0.7, r or 1, g or 1, b or 1) end
local function Hint(tt, text) tt:AddLine(text, 0.4, 0.8, 1) end

-- The chat box you're typing in, if one is open.
local function ChatBox()
    local get = ChatFrameUtil and ChatFrameUtil.GetActiveWindow or ChatEdit_GetActiveWindow
    return type(get) == "function" and get() or nil
end

---------------------------------------------------------------------------
-- The game's own bars. StatusTrackingBarManager holds two slots for experience,
-- reputation and so on, and keeps working out what goes in them and where the action
-- bars above them sit. So they're made see-through and deaf to the mouse and left alone
-- otherwise; Edit Mode shows them again while it's open.
---------------------------------------------------------------------------
local hiders = {}           -- [feature] = true
local gameHidden, editing, watchingEdit
local deaf, oldAlpha = {}, nil

local function GameBars()
    CF.AfterCombat("progress.gamebars", function()
        local manager = StatusTrackingBarManager
        local hide = next(hiders) ~= nil and not editing
        if not manager or hide == (gameHidden or false) then return end
        gameHidden = hide
        if not hide then
            manager:SetAlpha(oldAlpha or 1)
            for frame in pairs(deaf) do frame:EnableMouse(true) end
            wipe(deaf)
            return
        end
        oldAlpha = manager:GetAlpha()
        manager:SetAlpha(0)
        for _, slot in ipairs({ MainStatusTrackingBarContainer or false, SecondaryStatusTrackingBarContainer or false }) do
            for _, bar in pairs(slot and slot.bars or {}) do
                for _, frame in ipairs({ bar, bar.ExhaustionTick or nil }) do
                    if frame.IsMouseEnabled and frame:IsMouseEnabled() then
                        deaf[frame] = true
                        frame:EnableMouse(false)
                    end
                end
            end
        end
    end)
end

local function HideGameBars(f, on)
    hiders[f] = on or nil
    if on and not watchingEdit and EventRegistry and EventRegistry.RegisterCallback then
        watchingEdit = true
        EventRegistry:RegisterCallback("EditMode.Enter", function() editing = true; GameBars() end, hiders)
        EventRegistry:RegisterCallback("EditMode.Exit", function() editing = nil; GameBars() end, hiders)
    end
    GameBars()
end

---------------------------------------------------------------------------
-- A bar. def = { key, label, default (its place), layers (names, front first),
--                tip(tooltip, data), line(data), click(button, data),
--                host(f) = a frame it's drawn along instead of standing by itself, and the edge of the screen that's at }
---------------------------------------------------------------------------
local SPOTS = { "left", "middle", "right" }
local LINE = 7              -- how thick a bar is along the top bar

local function Fill(parent, level)
    local sb = CreateFrame("StatusBar", nil, parent)
    sb:SetPoint("TOPLEFT", 1, -1)
    sb:SetPoint("BOTTOMRIGHT", -1, 1)
    sb:SetFrameLevel(parent:GetFrameLevel() + level)
    sb:SetStatusBarTexture(W.WHITE)
    sb:SetMinMaxValues(0, 1)
    sb:EnableMouse(false)
    return sb
end

local function StyleFill(sb, look, color, vertical)
    sb:SetOrientation(vertical and "VERTICAL" or "HORIZONTAL")
    sb:SetRotatesTexture(vertical and true or false)
    D.Fill(sb, look)
    sb:SetStatusBarColor(color[1], color[2], color[3], 1)
end

-- With a stage it's a copy for the preview (Core/Preview.lua), without a place, a tooltip or a click of its own.
local function MakeBar(f, def, stage)
    local b = CreateFrame("Button", nil, stage or UIParent, "BackdropTemplate")
    if not stage then b:SetFrameStrata("LOW") end
    b:RegisterForClicks("AnyUp")
    b:Hide()
    b.fills, b.texts, b.ticks = {}, {}, {}
    for i, name in ipairs(def.layers) do b.fills[name] = Fill(b, #def.layers + 1 - i) end
    b.over = CreateFrame("Frame", nil, b)
    b.over:SetAllPoints()
    b.over:SetFrameLevel(b:GetFrameLevel() + #def.layers + 2)
    b.cap = b.over:CreateTexture(nil, "ARTWORK")
    b.cap:SetColorTexture(1, 1, 1, 0.9)
    b.cap:Hide()
    b.glow = b.over:CreateTexture(nil, "ARTWORK")
    b.glow:SetColorTexture(1, 1, 1, 1)
    b.glow:SetBlendMode("ADD")
    b.glow:SetAlpha(0)
    b.fade = b.glow:CreateAnimationGroup()
    b.fade:SetToFinalAlpha(true)
    b.fade.alpha = b.fade:CreateAnimation("Alpha")
    b.fade.alpha:SetToAlpha(0)
    for _, spot in ipairs(SPOTS) do
        local fs = b.over:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 11, "")
        fs:SetWordWrap(false)
        fs:SetShadowOffset(1, -1)
        fs:SetShadowColor(0, 0, 0, 1)
        b.texts[spot] = fs
    end

    local vertical, length, thick   -- length and thickness inside the border

    function b:PlaceTexts()
        local side = 1
        if vertical then    -- beside a standing bar, on the side with more room
            local x = self:GetCenter()
            if x and x * self:GetEffectiveScale() > UIParent:GetWidth() * UIParent:GetEffectiveScale() / 2 then side = -1 end
        end
        for i, spot in ipairs(SPOTS) do
            local fs = self.texts[spot]
            fs:ClearAllPoints()
            if vertical then
                local v = ({ "BOTTOM", "", "TOP" })[i]
                fs:SetPoint(v .. (side == 1 and "LEFT" or "RIGHT"), self, v .. (side == 1 and "RIGHT" or "LEFT"), 4 * side, 0)
            else
                local at = ({ "LEFT", "CENTER", "RIGHT" })[i]
                fs:SetPoint(at, self, at, ({ 5, 0, -5 })[i], 0)
            end
        end
    end

    function b:Restyle()
        local look = D.Look()
        self.host, self.edge = nil, nil
        if def.host and not stage then self.host, self.edge = def.host(f) end
        local host = self.host
        vertical = not host and f:Opt("vertical")
        length, thick = host and host:GetWidth() or f:Opt("length"), host and LINE or f:Opt("thick")
        if host and host.shade then look.bg, look.border = host.shade, { 0, 0, 0, host.shade[4] } end
        self:SetSize(vertical and thick or length, vertical and length or thick)
        length, thick = length - 2, thick - 2
        D.Paint(self, look)
        local colors = def.colors(look, f)
        for name, sb in pairs(self.fills) do StyleFill(sb, look, colors[name], vertical) end
        for _, fs in pairs(self.texts) do
            D.SetFont(fs, look, f:Opt("size"))
            fs:SetTextColor(look.text[1], look.text[2], look.text[3])
        end
        local parts = f:Opt("ticks")
        if host then parts = f:Opt("joinMarks") and 10 or 1 end
        for i = 1, math.max(parts - 1, #self.ticks) do
            local t = self.ticks[i]
            if i < parts then
                t = t or self.over:CreateTexture(nil, "BACKGROUND")
                self.ticks[i] = t
                if host then t:SetColorTexture(1, 1, 1, 0.28) else t:SetColorTexture(0, 0, 0, 0.6) end
                self:Span(t, i / parts, nil, 1)
            end
            if t then t:SetShown(i < parts) end
        end
        self:Span(self.cap, 1, nil, -3)
        self:PlaceTexts()
        if host then self:Attach()
        elseif self.away then       -- back to its own place
            self.away = nil
            self:SetHitRectInsets(0, 0, 0, 0)
            CF.Layout.Place(def.key)
        end
    end

    -- Along the edge of its host that looks at the middle of the screen. Easier to point at than it's high.
    function b:Attach()
        local top = self.edge == "TOP"
        self.away = true
        self:SetScale(self.host:GetScale())
        self:ClearAllPoints()
        self:SetPoint(top and "TOPLEFT" or "BOTTOMLEFT", self.host, top and "BOTTOMLEFT" or "TOPLEFT", 0, 0)
        self:SetHitRectInsets(0, 0, top and 0 or -5, top and -5 or 0)
    end

    -- Lays a texture across the bar from one fraction to another, or some pixels wide.
    function b:Span(tex, from, to, pixels)
        local x, wide = from * length, pixels or (to - from) * length
        if wide < 0 then x, wide = x + wide, -wide end
        tex:ClearAllPoints()
        if vertical then
            tex:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 1, 1 + x)
            tex:SetSize(thick, math.max(1, wide))
        else
            tex:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 1 + x, 1)
            tex:SetSize(math.max(1, wide), thick)
        end
    end

    -- Lights up a stretch of the bar and lets it fade.
    function b:Light(from, to, strength, seconds)
        if not f:Opt("effects") or not self:IsShown() then return end
        self:Span(self.glow, from, to)
        self.fade:Stop()
        self.fade.alpha:SetFromAlpha(strength)
        self.fade.alpha:SetDuration(seconds)
        self.fade:Play()
    end
    function b:Gained(from, to) self:Light(math.min(from, 0.99), math.max(to, from + 0.004), 0.8, 1) end
    function b:Flash() self:Light(0, 1, 0.9, 1.6) end

    function b:DrawTexts()
        local show = self.data and not self.host and (self.hover or f:Opt("text") == "ALWAYS")
        for _, spot in ipairs(SPOTS) do
            local make = show and def.texts[f:Opt(spot)]
            self.texts[spot]:SetText(make and make(self.data) or "")
        end
    end

    -- data: what the texts and the tooltip are made from. parts: how much of the bar
    -- each layer takes, by name (fractions). Without data the bar hides.
    function b:Draw(data, parts)
        self.data = data
        if data then
            local sum = 0
            for _, name in ipairs(def.layers) do
                local part = parts[name] or 0
                sum = sum + part
                self.fills[name]:SetShown(part > 0)
                self.fills[name]:SetValue(math.min(1, sum))
            end
            self:DrawTexts()
        end
        self:UpdateShown()
        if self.hover and data and not stage then self:Tip() end
    end

    b.Fill = b.Draw         -- a copy for the preview has a Draw of its own

    function b:UpdateShown()
        if stage then return self:SetShown(self.data ~= nil) end
        local away = f.fighting and f:Opt("hideCombat") and not self.preview
        if self.host and not self.host:IsShown() then away = true end
        self:SetShown(f.active and self.data ~= nil and not away or false)
    end

    function b:Tip()
        local _, y = self:GetCenter()
        local high = y and y * self:GetEffectiveScale() > UIParent:GetHeight() * UIParent:GetEffectiveScale() / 2
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint(high and "TOP" or "BOTTOM", self, high and "BOTTOM" or "TOP", 0, high and -6 or 6)
        CF.Try(def.key .. " tooltip", def.tip, GameTooltip, self.data)
        GameTooltip:AddLine(" ")
        Hint(GameTooltip, "With a chat box open, click to add this to it.")
        if def.hint then def.hint(GameTooltip, self.data) end
        GameTooltip:Show()
    end
    b:SetScript("OnEnter", function(self)
        if not self.data then return end
        self.hover = true
        self:DrawTexts()
        if not stage then self:Tip() end
    end)
    b:SetScript("OnLeave", function(self)
        self.hover = nil
        self:DrawTexts()
        GameTooltip:Hide()
    end)
    b:SetScript("OnClick", function(self, button)
        if not self.data or stage then return end
        local box = button == "LeftButton" and ChatBox()
        if box then return box:Insert(def.line(self.data)) end
        if def.click then def.click(button, self.data) end
    end)
    b:SetScript("OnHide", function(self)
        if not self.hover then return end
        self.hover = nil
        GameTooltip:Hide()
    end)

    if stage then
        b.frame = b
        -- Texts stand beside an upright bar.
        function b:Size() return f:Opt("vertical") and f:Opt("thick") + 180 or f:Opt("length"), f:Opt("vertical") and f:Opt("length") or f:Opt("thick") + 14 end
        -- Now and then it gains something.
        function b:Tick(now)
            if now < (self.nextGain or 0) then return end
            self.nextGain = now + 4
            if self.gain then self:Gained(self.gain[1], self.gain[2]) end
        end
        return b
    end
    CF.Layout.Register(def.key, {
        frame = b, label = def.label, default = def.default, place = true, fixedSize = true,
        active = function() return f.active and not b.host end,
        changed = function()
            if b.host then b:Attach() elseif length then b:PlaceTexts() end
        end,
        preview = function(on)
            b.preview = on or nil
            if not f.active then return end
            if not on and def.host then b:Restyle() end      -- it may have been moved to the top bar, or away from it
            def.redraw(f)
        end,
    })
    W.OnSkinChanged(function() if f.active then b:Restyle(); def.redraw(f) end end)
    return b
end

-- Events come in bursts, so a bar is drawn once, a moment later.
local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.2, function() f.soon = nil; f.draw(f) end)
end

local function StartBar(f)
    f.soon, f.fighting = nil, InCombatLockdown() and true or false
    f.bar:Restyle()
    f.draw(f)
    HideGameBars(f, f:Opt("hideGame"))
end

local function StopBar(f)
    HideGameBars(f, false)
    if f.bar then f.bar:Draw(nil) end
end

local function Fighting(on)
    return function(f)
        f.fighting = on     -- the lockdown itself only starts after the event
        f.bar:UpdateShown()
        if f.pet then f.pet:SetShown(f.pet.data ~= nil and not (on and f:Opt("hideCombat"))) end
    end
end

-- Options both bars have, before and after their own.
local function Options(own, spots, texts)
    local list = {
        { key = "length", label = "Length", kind = "stepper", min = 80, max = 2000, step = 10, big = 100, default = 500 },
        { key = "thick", label = "Thickness", kind = "stepper", min = 4, max = 60, step = 1, big = 5, default = 16 },
        { key = "vertical", label = "Stand it upright", default = false },
        { key = "ticks", label = "A mark every", kind = "choice", default = 1,
          choices = { { 4, "25%" }, { 5, "20%" }, { 10, "10%" }, { 20, "5%" }, { 1, "No marks" } } },
        { key = "text", label = "Show the text", kind = "choice", choices = { { "ALWAYS", "Always" }, { "HOVER", "On hover" } }, default = "ALWAYS" },
        { key = "size", label = "Text size", kind = "stepper", min = 7, max = 30, step = 1, big = 4, default = 11 },
    }
    for i, spot in ipairs(SPOTS) do
        list[#list + 1] = { key = spot, label = ({ "Text on the left", "Text in the middle", "Text on the right" })[i],
            kind = "choice", choices = texts, default = spots[i],
            tip = "On an upright bar the three go from the bottom to the top, beside it." }
    end
    for _, o in ipairs(own) do list[#list + 1] = o end
    list[#list + 1] = { key = "effects", label = "Light up what you gain", default = true, tip = "A short glow, and a longer one for a new level or standing." }
    list[#list + 1] = { key = "hideCombat", label = "Hide in combat", default = false }
    list[#list + 1] = { key = "hideGame", label = "Hide the game's own experience and reputation bars", default = false,
        tip = "Hides both of them, whichever of our bars you use. They come back when you switch this off." }
    list[#list + 1] = { kind = "note", label = "Move it with /cf move." }
    return list
end

local function Texts(list)
    local choices, make = { { "NONE", "Nothing" } }, {}
    for _, t in ipairs(list) do
        choices[#choices + 1] = { t[1], t[2] }
        make[t[1]] = t[3]
    end
    return choices, make
end

---------------------------------------------------------------------------
-- Experience
---------------------------------------------------------------------------
-- Experience waiting in the quest log: from quests ready to hand in and from the rest.
local quests = { ready = 0, open = 0, readyCount = 0, openCount = 0 }
local asked = {}        -- quests whose rewards we asked the server for

local function ReadQuests()
    local q = { ready = 0, open = 0, readyCount = 0, openCount = 0 }
    local log = C_QuestLog
    for i = 1, Num(Call(log, "GetNumQuestLogEntries")) or 0 do
        local info = Call(log, "GetInfo", i)
        local id = info and not info.isHeader and not info.isHidden and not info.isBounty and Num(info.questID)
        if id and id > 0 then
            if HaveQuestRewardData and not asked[id] and Plain(HaveQuestRewardData(id)) == false then
                asked[id] = true
                Call(log, "RequestLoadQuestByID", id)
            end
            local xp = Num(Call(_G, "GetQuestLogRewardXP", id)) or 0
            if xp > 0 then
                local done = Plain(Call(log, "ReadyForTurnIn", id)) or Plain(Call(log, "IsComplete", id))
                local kind = done and "ready" or "open"
                q[kind] = q[kind] + xp
                q[kind .. "Count"] = q[kind .. "Count"] + 1
            end
        end
    end
    quests = q
end

-- For Home: experience waiting in finished quests, and the bar's own colors for it all. Works with the bar off.
function P.WaitingXP() ReadQuests(); return quests.ready end
function P.XPColors()
    local f = CF:Feature("progress", "xpBar")
    return f:Opt("theme") and { W.Accent() } or f:Opt("color"), f:Opt("readyColor"), f:Opt("restedColor")
end

local XP_CHOICES, XP_TEXTS = Texts({
    { "LEVEL", "Level", function(d) return "Level " .. d.level end },
    { "NOW", "Now and needed", function(d) return Comma(d.now) .. " / " .. Comma(d.need) end },
    { "PERCENT", "Percent", function(d) return Percent(d.now, d.need) end },
    { "LEFT", "Still needed", function(d) return Comma(d.need - d.now) .. " to go" end },
    { "RESTED", "Rested", function(d) return d.rested > 0 and "Rested " .. Comma(d.rested) or nil end },
    { "QUESTS", "Waiting in quests", function(d)
        if d.ready + d.open <= 0 then return nil end
        return "Quests " .. Comma(d.ready + d.open) .. (d.levels and " (level up)" or "")
    end },
    { "RATE", "Experience per hour", function(d) local r = d.rate or P.Rate(); return r and Comma(r) .. " per hour" or nil end },
    { "TIME", "Time to the next level", function(d) local _, s = P.Rate(); s = d.time or s; return s and Duration(s) .. " to level" or nil end },
})

local function XPData(f)
    local now, need, rested = P.XP()
    if not now then
        if not f.bar.preview then return nil end
        return { level = 9, now = 4200, need = 6500, rested = 1500, ready = 900, open = 0, readyCount = 2, openCount = 0 }
    end
    local q, open = quests, f:Opt("open")
    return { level = Num(UnitLevel("player")) or 0, now = now, need = need, rested = rested, readyCount = q.readyCount, openCount = q.openCount,
        ready = f:Opt("quests") and q.ready or 0, open = f:Opt("quests") and open and q.open or 0,
        levels = f:Opt("quests") and q.ready > 0 and now + q.ready >= need }
end

local function PetData()
    if not (HasPetUI and GetPetExperience) then return nil end
    local has, hunter = HasPetUI()
    if not (Plain(has) and Plain(hunter)) then return nil end
    local level, mine = Num(UnitLevel("pet")), Num(UnitLevel("player"))
    local now, need = GetPetExperience()
    now, need = Num(now), Num(need)
    if not (level and mine and now and need) or need <= 0 or level >= mine then return nil end
    return { level = level, now = now, need = need }
end

local function MakePet(parent)
    local pet = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    pet.fill = Fill(pet, 1)
    return pet
end
local function PlacePet(f, pet, bar, part)
    local look, vertical = D.Look(), not bar.host and f:Opt("vertical")
    pet:ClearAllPoints()
    pet:SetScale(bar.host and bar:GetScale() or 1)
    if vertical then
        pet:SetPoint("BOTTOMLEFT", bar, "BOTTOMRIGHT", 1, 0)
        pet:SetSize(5, f:Opt("length"))
    else
        if bar.edge == "BOTTOM" then pet:SetPoint("BOTTOMLEFT", bar, "TOPLEFT", 0, 1) else pet:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -1) end
        pet:SetSize(bar.host and bar:GetWidth() or f:Opt("length"), 5)
    end
    D.Paint(pet, look)
    StyleFill(pet.fill, look, f:Opt("petColor"), vertical)
    pet.fill:SetValue(part)
end

-- A thin bar under the player's (beside it when upright), there on its own at the top level.
local function DrawPet(f)
    local d = f:Opt("pet") and f.active and PetData() or nil
    local pet = f.pet
    if d and not pet then
        pet = MakePet(UIParent)
        pet:SetFrameStrata("LOW")
        pet:EnableMouse(true)
        pet:SetScript("OnEnter", function(self)
            local p = self.data
            if not p then return end
            GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
            GameTooltip:SetText("Your pet, level " .. p.level, 1, 1, 1)
            Line(GameTooltip, "Experience", ("%s / %s (%s)"):format(Comma(p.now), Comma(p.need), Percent(p.now, p.need)))
            GameTooltip:Show()
        end)
        pet:SetScript("OnLeave", GameTooltip_Hide)
        f.pet = pet
    end
    if not pet then return end
    pet.data = d
    if d then PlacePet(f, pet, f.bar, d.now / d.need) end
    pet:SetShown(d ~= nil and not (f.fighting and f:Opt("hideCombat")))
end

local function DrawXP(f)
    local b = f.bar
    local function Guest() if CF.TopBar then CF.TopBar.Guest(b.host ~= nil and b.data ~= nil and f.active) end end
    if f.questsChanged then f.questsChanged = nil; ReadQuests() end
    DrawPet(f)
    -- Hidden for a moment: what's drawn is still the best we know.
    if b.data and UnitXP and CF.IsSecret((UnitXP("player"))) then return end
    local d = XPData(f)
    if not d then f.last = nil; b:Draw(nil); return Guest() end
    local n = d.need
    b:Draw(d, { fill = d.now / n, ready = d.ready / n, open = d.open / n, rested = f:Opt("rested") and d.rested / n or 0 })
    b.cap:SetShown(d.levels and true or false)
    Guest()
    if b.preview then return end
    local last = f.last
    f.last = { level = d.level, now = d.now }
    if last and d.level > last.level then b:Flash()
    elseif last and d.level == last.level and d.now > last.now then b:Gained(last.now / n, d.now / n) end
end

-- Only a text that shows the pace has to be written again as time passes.
local function PaceTexts(f)
    if f.pace then f.pace:Cancel(); f.pace = nil end
    for _, spot in ipairs(SPOTS) do
        local t = f:Opt(spot)
        if t == "RATE" or t == "TIME" then
            f.pace = f:Every(10, function() if f.bar:IsShown() then f.bar:DrawTexts() end end)
            return
        end
    end
end

local XP_BAR = {
    key = "progress.xp", label = "Experience bar", default = { "TOP", "TOP", 0, -24 },
    layers = { "fill", "ready", "open", "rested" }, texts = XP_TEXTS, redraw = DrawXP,
    -- The top bar, while both are at the same edge of the screen. Nothing changes while things are being moved.
    host = function(f)
        if not (f:Opt("join") and CF.TopBar and CF.TopBar.Frame) or f:Opt("vertical") then return nil end
        local top, edge = CF.TopBar.Frame()
        if not top then return nil end
        if CF.Layout.IsOpen() then
            if f.held then return top, f.held end
            return nil
        end
        local saved = CF.db.layout and CF.db.layout.points and CF.db.layout.points["progress.xp"]
        f.held = edge and CF.Layout.EdgeOf(saved or { "TOP", "TOP", 0, -24 }, 90) == edge and edge or nil
        if f.held then return top, edge end
    end,
    colors = function(look, f)
        return { fill = f:Opt("theme") and look.accent or f:Opt("color"), ready = f:Opt("readyColor"),
            open = f:Opt("openColor"), rested = f:Opt("restedColor") }
    end,
    tip = function(tt, d)
        tt:SetText("Level " .. d.level, 1, 1, 1)
        Line(tt, "Experience", ("%s / %s (%s)"):format(Comma(d.now), Comma(d.need), Percent(d.now, d.need)))
        Line(tt, "Still needed", Comma(d.need - d.now))
        if d.rested > 0 then Line(tt, "Rested", ("%s (%s of a level)"):format(Comma(d.rested), Percent(d.rested, d.need)), 0.5, 0.7, 1) end
        if d.ready > 0 then Line(tt, ("Quests to hand in (%d)"):format(d.readyCount), Comma(d.ready), 1, 0.82, 0.2) end
        if d.open > 0 then Line(tt, ("Quests not finished (%d)"):format(d.openCount), Comma(d.open)) end
        if d.levels then tt:AddLine("Handing in your finished quests gets you to level " .. (d.level + 1) .. ".", 0.4, 0.9, 0.4) end
        local rate, left = P.Rate()
        if rate then Line(tt, "Per hour", Comma(rate)) end
        if left then Line(tt, "Next level in about", Duration(left)) end
    end,
    line = function(d)
        return ("Level %d: %s of %s experience (%s), %s to go"):format(d.level, Comma(d.now), Comma(d.need), Percent(d.now, d.need), Comma(d.need - d.now))
    end,
}

local function Flat(f) return not f:Opt("vertical") end

-- The copy for the preview
local function SampleXP(f, stage)
    local b = MakeBar(f, XP_BAR, stage)
    local pet
    function b:Draw()
        self:Restyle()
        local quests, need = f:Opt("quests"), 6500
        local d = { level = 9, now = 2600, need = need, rested = 1500, ready = quests and 900 or 0, open = quests and f:Opt("open") and 600 or 0,
            readyCount = 2, openCount = 1, rate = 5200, time = 2700 }
        self:Fill(d, { fill = d.now / need, ready = d.ready / need, open = d.open / need, rested = f:Opt("rested") and d.rested / need or 0 })
        self.gain = { 0.34, 0.4 }
        if select(2, UnitClass("player")) ~= "HUNTER" then return end
        pet = pet or MakePet(self)
        pet:SetShown(f:Opt("pet"))
        PlacePet(f, pet, self, 0.6)
    end
    return b
end

local function QuestsOn(f) return f:Opt("quests") end
local function QuestsChanged(f)
    if not QuestsOn(f) then return end
    f.questsChanged = true
    Soon(f)
end

CF:NewFeature("progress", {
    key = "xpBar", label = "Experience bar", page = "bars", version = 3,
    tip = "How far you are into your level, with what's waiting in your finished quests and your rested experience drawn past it. It's gone at the top level.",
    options = Options({
        { key = "join", label = "Join it to the top bar", default = true, when = Flat,
          tip = "While the top bar is on and at the same edge of the screen, this one is a thin line along it, as wide as it is, and the numbers show when you point at it. Its own length, thickness and texts are for when it stands by itself." },
        { key = "joinMarks", label = "A mark every 10% on that line", default = true, when = function(f) return Flat(f) and f:Opt("join") end },
        { key = "theme", label = "Experience in the accent color", default = false, was = true },
        { key = "color", label = "Or in this color", kind = "color", default = { 0.27, 0.56, 0.93 }, was = { { 0.58, 0.38, 0.82 }, { 0.890, 0.710, 0.361 } }, when = function(f) return not f:Opt("theme") end },
        { key = "quests", label = "Show experience waiting in quests", default = true, tip = "Quests you've finished and still have to hand in. A bright end means they'd get you to the next level." },
        { key = "readyColor", label = "Color for finished quests", kind = "color", default = { 0.95, 0.75, 0.2 }, was = { 0.525, 0.827, 0.569 }, when = QuestsOn },
        { key = "open", label = "Unfinished quests too", default = false, when = QuestsOn },
        { key = "openColor", label = "Color for unfinished quests", kind = "color", default = { 0.5, 0.42, 0.22 }, was = { 0.27, 0.42, 0.30 },
          when = function(f) return f:Opt("quests") and f:Opt("open") end },
        { key = "rested", label = "Show rested experience", default = true },
        { key = "restedColor", label = "Color for rested", kind = "color", default = { 0.16, 0.3, 0.52 }, when = function(f) return f:Opt("rested") end },
        { key = "pet", label = "A thin bar for your pet", default = true, tip = "For hunters, while your pet is out and below your level." },
        { key = "petColor", label = "Color for your pet", kind = "color", default = { 0.4, 0.75, 0.35 }, when = function(f) return f:Opt("pet") end },
    }, { "LEVEL", "NOW", "PERCENT" }, XP_CHOICES),
    events = {
        PLAYER_ENTERING_WORLD = function(f) f.questsChanged = true; Soon(f) end,
        PLAYER_XP_UPDATE = Soon, UPDATE_EXHAUSTION = Soon, ENABLE_XP_GAIN = Soon, DISABLE_XP_GAIN = Soon, PLAYER_MAX_LEVEL_UPDATE = Soon,
        PLAYER_LEVEL_UP = function(f) f.questsChanged = true; Soon(f) end,     -- quests can be worth less now
        QUEST_LOG_UPDATE = QuestsChanged, QUEST_TURNED_IN = QuestsChanged, QUEST_REMOVED = QuestsChanged, QUEST_DATA_LOAD_RESULT = QuestsChanged,
        UNIT_PET_EXPERIENCE = Soon,
        UNIT_PET = function(f, unit) if Plain(unit) == "player" then Soon(f) end end,
        PLAYER_REGEN_DISABLED = Fighting(true), PLAYER_REGEN_ENABLED = Fighting(false),
    },
    Enable = function(f)
        f.draw, f.last, f.questsChanged = DrawXP, nil, true
        if not f.bar then
            f.bar = MakeBar(f, XP_BAR)
            local was
            if CF.TopBar then CF.TopBar.OnChange(function()
                if not f.active or f.settling then return end
                local top, edge = XP_BAR.host(f)
                local now = top and table.concat({ edge, top:GetWidth(), top:GetScale(), tostring(top:IsShown()), top.shade and top.shade[4] or 0 }, " ") or ""
                if now == was then return end
                was = now
                f.settling = true
                f.bar:Restyle()
                f.draw(f)
                f.settling = nil
            end) end
        end
        StartBar(f)
        PaceTexts(f)
    end,
    Changed = function(f)
        f.questsChanged = true
        StartBar(f)
        PaceTexts(f)
    end,
    Sample = SampleXP, SampleWide = Flat,
    Disable = function(f) StopBar(f); if CF.TopBar then CF.TopBar.Guest(false) end; if f.pet then f.pet.data = nil; f.pet:Hide() end end,
})

---------------------------------------------------------------------------
-- Reputation
---------------------------------------------------------------------------
local RENOWN, FRIEND = { 0, 0.6, 0.9 }, { 0.2, 0.7, 0.3 }
local STANDINGS = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }

local function StandingLabel(reaction)
    local key = "FACTION_STANDING_LABEL" .. reaction
    local text = GetText and Plain(GetText(key, UnitSex and Plain(UnitSex("player")))) or _G[key]
    return type(text) == "string" and text ~= "" and text or STANDINGS[reaction] or ""
end

-- What the bar needs to know about a faction, from the game's data for it, or nil:
-- { id, name, label, color, value, max, full, total }. total only ever goes up as you
-- gain, across standings and levels, so two of them can be compared.
local function Faction(data)
    if not data then return nil end
    local id, name, reaction, standing = Num(data.factionID), Plain(data.name), Num(data.reaction), Num(data.currentStanding)
    if not (id and id > 0 and name and name ~= "" and reaction and standing) then return nil end
    local r = { id = id, name = name, total = standing, label = StandingLabel(reaction) }
    local c = FACTION_BAR_COLORS and FACTION_BAR_COLORS[reaction]
    r.color = c and { c.r, c.g, c.b } or FRIEND

    if Plain(Call(C_Reputation, "IsMajorFaction", id)) then
        local m = Call(C_MajorFactions, "GetMajorFactionData", id)
        local level, earned, need = m and Num(m.renownLevel), m and Num(m.renownReputationEarned), m and Num(m.renownLevelThreshold)
        if not (level and earned and need) then return nil end
        r.label, r.color, r.value, r.max, r.total = "Renown " .. level, RENOWN, earned, need, level * need + earned
        local top = Num(m.maxLevel)
        r.full = top and top > 0 and level >= top
    else
        local friend = Call(C_GossipInfo, "GetFriendshipReputation", id)
        local from, to
        if friend and (Num(friend.friendshipFactionID) or 0) > 0 then
            r.label, r.color, r.total = Plain(friend.reaction) or r.label, FRIEND, Num(friend.standing)
            from, to = Num(friend.reactionThreshold), Num(friend.nextThreshold)
            if not (r.total and from) then return nil end
        else
            from, to = Num(data.currentReactionThreshold), Num(data.nextReactionThreshold)
            if not (from and to) then return nil end
        end
        r.value, r.max = r.total - from, (to or from) - from
    end

    -- Past the top some factions keep counting toward a reward, over and over.
    if Plain(Call(C_Reputation, "IsFactionParagonForCurrentPlayer", id)) then
        local count, need, _, waiting = Call(C_Reputation, "GetFactionParagonInfo", id)
        count, need = Num(count), Num(need)
        if count and need and need > 0 then
            r.reward = Plain(waiting) and true or false
            r.value, r.max, r.full, r.total = r.reward and need or count % need, need, nil, r.total + count
        end
    end
    if r.max <= 0 then r.full = true end
    if r.full then r.value, r.max = 1, 1 end
    return r
end

local began, known = {}, {}     -- [faction ID] = its total when first seen this session, and last

-- Compares a faction with what it was. Returns how much was gained, 0 if unknown.
local function Note(r)
    if not r then return 0 end
    local was = known[r.id]
    known[r.id] = r.total
    began[r.id] = began[r.id] or r.total
    return was and r.total - was or 0
end

-- What was gained with each faction since last time, and the one with the most. Ones
-- under a closed heading of the reputation window aren't in the list, so those come from
-- the event (f.changed), and count from the second time they change.
local function Gains(f)
    local gains, best = {}, nil
    local function Look(data)
        local r = Faction(data)
        local gain = Note(r)
        if gain <= 0 then return end
        gains[r.id] = gain
        if not best or gain > gains[best] then best = r.id end
    end
    for i = 1, Num(Call(C_Reputation, "GetNumFactions")) or 0 do
        local data = Call(C_Reputation, "GetFactionDataByIndex", i)
        if data and (not data.isHeader or data.isHeaderWithRep) then Look(data) end
    end
    for id in pairs(f.changed) do Look(Call(C_Reputation, "GetFactionDataByID", id)) end
    wipe(f.changed)
    return gains, best
end

local function Signed(n) return (n > 0 and "+" or "") .. Comma(n) end

local REP_CHOICES, REP_TEXTS = Texts({
    { "NAME", "Faction", function(d) return d.name end },
    { "STANDING", "Standing", function(d) return d.label end },
    { "BOTH", "Faction and standing", function(d) return d.name .. " (" .. d.label .. ")" end },
    { "NOW", "Now and needed", function(d) return not d.full and Comma(d.value) .. " / " .. Comma(d.max) or nil end },
    { "PERCENT", "Percent", function(d) return not d.full and Percent(d.value, d.max) or nil end },
    { "LEFT", "Still needed", function(d) return not d.full and Comma(d.max - d.value) .. " to go" or nil end },
    { "SESSION", "Gained this session", function(d) return d.gained ~= 0 and Signed(d.gained) .. " this session" or nil end },
})

local function RepData(f)
    local r
    if f.following then r = Faction(Call(C_Reputation, "GetFactionDataByID", f.following)) end
    local watched = Faction(Call(C_Reputation, "GetWatchedFactionData"))
    r = r or watched
    if not r then
        if not f.bar.preview then return nil end
        r = { id = 0, name = "A faction", label = StandingLabel(5), color = FRIEND, value = 2400, max = 6000, total = 2400 }
    end
    r.gained = r.total - (began[r.id] or r.total)
    r.watched = watched ~= nil and watched.id == r.id
    return r
end

local function DrawRep(f)
    local b = f.bar
    local gains, gainer = Gains(f)
    if gainer and f:Opt("follow") then
        f.following, f.followUntil = gainer, GetTime() + f:Opt("back")
        f:After(f:Opt("back") + 0.1, function()
            if f.following and GetTime() >= f.followUntil then f.following = nil; DrawRep(f) end
        end)
    end
    local d = RepData(f)
    if not d then f.last = nil; return b:Draw(nil) end
    b:Draw(d, { fill = d.value / d.max })
    local c = f:Opt("standing") and d.color or f:Opt("color")
    b.fills.fill:SetStatusBarColor(c[1], c[2], c[3], 1)
    if b.preview then return end
    local last, gain = f.last, gains[d.id]
    f.last = { id = d.id, label = d.label }
    if not gain then return end
    if last and last.id == d.id and last.label ~= d.label then b:Flash()
    else b:Gained(math.max(0, d.value - gain) / d.max, d.value / d.max) end
end

local REP_BAR = {
    key = "progress.rep", label = "Reputation bar", default = { "TOP", "TOP", 0, -50 },
    layers = { "fill" }, texts = REP_TEXTS, redraw = DrawRep,
    colors = function(_, f) return { fill = f:Opt("color") } end,
    tip = function(tt, d)
        tt:SetText(d.name, 1, 1, 1)
        Line(tt, "Standing", d.label, d.color[1], d.color[2], d.color[3])
        if not d.full then
            Line(tt, "Reputation", ("%s / %s (%s)"):format(Comma(d.value), Comma(d.max), Percent(d.value, d.max)))
            Line(tt, "Still needed", Comma(d.max - d.value))
        end
        if d.gained ~= 0 then Line(tt, "This session", Signed(d.gained), d.gained > 0 and 0.4 or 1, d.gained > 0 and 0.9 or 0.4, 0.4) end
        if d.reward then tt:AddLine("A reward is waiting for you.", 0.4, 0.9, 0.4) end
    end,
    hint = function(tt, d)
        Hint(tt, "Otherwise a click opens your reputations.")
        if not d.watched and d.id > 0 then Hint(tt, "Right-click to keep watching this faction.") end
    end,
    line = function(d)
        if d.full then return ("%s: %s"):format(d.name, d.label) end
        return ("%s: %s, %s of %s (%s)"):format(d.name, d.label, Comma(d.value), Comma(d.max), Percent(d.value, d.max))
    end,
    click = function(button, d)
        if button == "RightButton" then
            if not d.watched and d.id > 0 then Call(C_Reputation, "SetWatchedFactionByID", d.id) end
        elseif not InCombatLockdown() then
            CF.Try("reputation window", Call, _G, "ToggleCharacter", "ReputationFrame")
        end
    end,
}

CF:NewFeature("progress", {
    key = "repBar", label = "Reputation bar", page = "bars",
    tip = "Your standing with the faction you're watching, or the one you last gained with.",
    options = Options({
        { key = "follow", label = "Turn to the faction you gain with", default = true,
          tip = "It goes back by itself. The faction you picked in the reputation window stays picked." },
        { key = "back", label = "Seconds until it goes back", kind = "stepper", min = 10, max = 1800, step = 10, big = 60, default = 120,
          when = function(f) return f:Opt("follow") end },
        { key = "standing", label = "Color by standing", default = true },
        { key = "color", label = "Or in this color", kind = "color", default = { 0.2, 0.65, 0.6 }, when = function(f) return not f:Opt("standing") end },
    }, { "BOTH", "NONE", "NOW" }, REP_CHOICES),
    events = {
        PLAYER_ENTERING_WORLD = Soon, UPDATE_FACTION = Soon, MAJOR_FACTION_RENOWN_LEVEL_CHANGED = Soon,
        FACTION_STANDING_CHANGED = function(f, id)
            id = Num(id)
            if id then f.changed[id] = true end
            Soon(f)
        end,
        PLAYER_REGEN_DISABLED = Fighting(true), PLAYER_REGEN_ENABLED = Fighting(false),
    },
    Enable = function(f)
        f.draw, f.changed, f.last, f.following = DrawRep, {}, nil, nil
        wipe(known)     -- anything gained while this was off isn't news
        f.bar = f.bar or MakeBar(f, REP_BAR)
        StartBar(f)
    end,
    Changed = function(f, option)
        if option == "follow" then f.following = nil end
        StartBar(f)
    end,
    SampleWide = Flat,
    Sample = function(f, stage)
        local b = MakeBar(f, REP_BAR, stage)
        function b:Draw()
            self:Restyle()
            local d = { id = 0, name = "A faction", label = StandingLabel(5), color = FRIEND, value = 2400, max = 6000, total = 2400, gained = 350 }
            self:Fill(d, { fill = d.value / d.max })
            local c = f:Opt("standing") and d.color or f:Opt("color")
            self.fills.fill:SetStatusBarColor(c[1], c[2], c[3], 1)
            self.gain = { 0.34, 0.4 }
        end
        return b
    end,
    Disable = StopBar,
})
