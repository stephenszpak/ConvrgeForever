-- Combat: cursor, crosshair and cooldowns at the cursor.
--
-- The rings and the dot are drawn by tools/make_rings.py. What's hidden in a fight is
-- never read here: a cooldown that can't be read goes from the game straight into the
-- text or the sweep. Your own casts are never hidden on this client.

local _, CF = ...
local W, D, H = CF.W, CF.Display, CF.HUD
local M = CF.modules.hud
local Plain = CF.Plain
local MEDIA = "Interface\\AddOns\\ConvrgeForever\\Media\\"
local RING = { thin = MEDIA .. "Ring", thick = MEDIA .. "RingThick" }
local floor, max = math.floor, math.max

-- Puts a frame at the mouse. Only moves it when the mouse did; returns true then.
local function Follow(f, dx, dy)
    local x, y = GetCursorPosition()
    x, y = Plain(x), Plain(y)
    if not x or not y or (x == f.lastX and y == f.lastY) then return false end
    f.lastX, f.lastY = x, y
    local s = f:GetEffectiveScale()
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s + dx, y / s + dy)
    return true
end

local function ColorOf(f)
    local how = f:Opt("colorBy")
    if how == "class" then
        local _, class = UnitClass("player")
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if c then return c.r, c.g, c.b end
    elseif how == "own" then
        local c = f:Opt("color")
        return c[1], c[2], c[3]
    end
    return unpack(D.Look().accent)
end
local function ColorOptions(options)
    options[#options + 1] = { key = "colorBy", label = "Color", kind = "choice", default = "accent",
        choices = { { "accent", "Accent" }, { "class", "Class" }, { "own", "My own" } } }
    options[#options + 1] = { key = "color", label = "My own color", kind = "color", default = { 1, 1, 1 },
        when = function(f) return f:Opt("colorBy") == "own" end }
end

-- PLAYER_REGEN_DISABLED comes just before the game itself says you're in combat.
local fighting = false
CF.On("PLAYER_REGEN_DISABLED", function() fighting = true end)
CF.On("PLAYER_REGEN_ENABLED", function() fighting = false end)
local function Fighting() return fighting or InCombatLockdown() and true or false end

---------------------------------------------------------------------------
-- Cooldown at the cursor
---------------------------------------------------------------------------
local cd
local SHOW_ABOVE     -- a curve: 1 while there's time left, else 0

local function CooldownText(left)
    if left >= 60 then return ("%d:%02d"):format(floor(left / 60), floor(left % 60)) end
    return (left >= 10 and "%d" or "%.1f"):format(left)
end

local function MakeCooldown()
    cd = CreateFrame("Frame", nil, UIParent)
    cd:SetFrameStrata("TOOLTIP")
    cd:EnableMouse(false)
    cd:SetSize(10, 10)
    cd:Hide()
    cd.icon = D.Icon(cd)
    cd.icon:SetPoint("RIGHT", cd, "CENTER", -2, 0)
    cd.text = cd:CreateFontString(nil, "OVERLAY")
    cd.text:SetJustifyH("LEFT")
    cd:SetScript("OnUpdate", function(self, elapsed)
        if GetTime() > self.till then self:Hide() return end
        Follow(self, 0, 34)
        self.wait = self.wait - elapsed
        if self.wait > 0 then return end
        self.wait = 0.1
        if self.ends then
            local left = self.ends - GetTime()
            if left <= 0 then self:Hide() else self.text:SetText(CooldownText(left)) end
        else
            -- Hidden: the game writes the number, and fades it out when there's nothing left.
            self.text:SetFormattedText("%.1f", self.timer:GetRemainingDuration())
            if SHOW_ABOVE then self:SetAlpha(self.timer:EvaluateRemainingDuration(SHOW_ABOVE)) end
        end
    end)
end

local function StyleCooldown(f)
    if not cd then return end
    local size = f:Opt("size")
    D.SetFont(cd.text, D.Look(), size, "OUTLINE")
    cd.icon:Style(size + 4)
    cd.icon:SetShown(f:Opt("icon"))
    cd.text:ClearAllPoints()
    if f:Opt("icon") then cd.text:SetPoint("LEFT", cd, "CENTER", 2, 0) else cd.text:SetPoint("CENTER") end
end

local function Pressed(f, unit, _, spell)
    if Plain(unit) ~= "player" then return end
    spell = Plain(spell)
    local get = C_Spell and C_Spell.GetSpellCooldown
    local info = spell and get and get(spell)
    -- isActive is never hidden. The rest is, for most spells in a fight.
    if not info or info.isActive == false or info.isEnabled == false then return end
    local start, duration = H.Number(info.startTime), H.Number(info.duration)
    local ends, timer
    if start and duration then
        if duration <= 1.5 or start + duration <= GetTime() then return end     -- just the global cooldown
        ends = start + duration
    else
        timer = C_Spell.GetSpellCooldownDuration and C_Spell.GetSpellCooldownDuration(spell, true)
        if not timer or (timer.IsZero and Plain(timer:IsZero()) == true) then return end
        if not SHOW_ABOVE and C_CurveUtil and C_CurveUtil.CreateCurve then
            SHOW_ABOVE = C_CurveUtil.CreateCurve()
            SHOW_ABOVE:SetType(Enum.LuaCurveType.Step)
            SHOW_ABOVE:AddPoint(0, 0)
            SHOW_ABOVE:AddPoint(0.05, 1)
        end
    end
    if not cd then MakeCooldown(); StyleCooldown(f) end
    cd.ends, cd.timer, cd.wait, cd.till = ends, timer, 0, GetTime() + f:Opt("seconds")
    cd.icon:SetIcon(C_Spell.GetSpellTexture and Plain(C_Spell.GetSpellTexture(spell)))
    cd.text:SetTextColor(ColorOf(f))
    cd:SetAlpha(ends and 1 or 0)
    cd.lastX = nil
    cd:Show()
end

local options = {
    { key = "seconds", label = "Shown for (seconds)", kind = "stepper", min = 0.5, max = 5, step = 0.5, big = 1, default = 1.5 },
    { key = "size", label = "Size", kind = "stepper", min = 10, max = 40, step = 1, big = 4, default = 18 },
    { key = "icon", label = "Show the spell's icon", default = true },
}
ColorOptions(options)
CF:NewFeature("hud", {
    key = "cooldownCursor", label = "Cooldown at cursor", page = "cursor", group = "At the cursor",
    tip = "Press a spell that isn't ready and the time left shows at your mouse for a moment.",
    options = options,
    events = { UNIT_SPELLCAST_FAILED = Pressed, UNIT_SPELLCAST_FAILED_QUIET = Pressed },
    Changed = function(f) StyleCooldown(f) end,
    Enable = function(f) StyleCooldown(f) end,
    Disable = function() if cd then cd:Hide() end end,
})

---------------------------------------------------------------------------
-- Mouse ring
---------------------------------------------------------------------------
-- A spell with the global cooldown and none of its own (SpellCooldowns table), so its
-- cooldown is the global one.
local GCD_SPELL = 29515
local DOTS, DOT_LIFE = 14, 0.35
local ring, ringFeature

local function Sweep(parent)
    local s = CreateFrame("Cooldown", nil, parent, "CooldownFrameTemplate")
    s:SetPoint("CENTER")
    s:SetDrawEdge(false)
    s:SetDrawBling(false)
    s:SetHideCountdownNumbers(true)
    s:SetReverse(true)
    s:EnableMouse(false)
    return s
end

local function DropDot(self, now)
    self.dot = self.dot % DOTS + 1
    local d = self.dots[self.dot]
    local s = self.trail:GetEffectiveScale()
    d:ClearAllPoints()
    d:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.lastX / s, self.lastY / s)
    d.born = now
    d:Show()
end

-- The ring and what goes with it, in a frame; its trail is in one of its own.
local function RingParts(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:EnableMouse(false)
    r.circle = r:CreateTexture(nil, "ARTWORK")
    r.circle:SetAllPoints()
    r.point = r:CreateTexture(nil, "OVERLAY")
    r.point:SetTexture(MEDIA .. "Dot")
    r.point:SetPoint("CENTER")
    r.gcd, r.cast = Sweep(r), Sweep(r)
    r.trail = CreateFrame("Frame", nil, parent)
    r.trail:EnableMouse(false)
    r.dots, r.dot, r.dotX, r.dotY = {}, 0, 0, 0
    for i = 1, DOTS do
        local d = r.trail:CreateTexture(nil, "ARTWORK")
        d:SetTexture(MEDIA .. "Dot")
        d:Hide()
        r.dots[i] = d
    end
    return r
end

local function MakeRing()
    ring = RingParts(UIParent)
    ring:SetFrameStrata("TOOLTIP")
    ring.trail:SetFrameStrata("TOOLTIP")
    ring:Hide()
    ring:SetScript("OnUpdate", function(self)
        -- The mouse is out of sight while it turns the camera.
        local turning = IsMouselooking and IsMouselooking() or false
        if turning ~= self.turning then
            self.turning = turning
            self:SetAlpha(turning and 0 or self.opacity)
        end
        local moved = Follow(self, 0, 0)
        if not self.wantTrail then return end
        local now = GetTime()
        if moved and not turning then
            local dx, dy = self.lastX - self.dotX, self.lastY - self.dotY
            if dx * dx + dy * dy > 120 then
                self.dotX, self.dotY = self.lastX, self.lastY
                DropDot(self, now)
            end
        end
        for i = 1, DOTS do
            local d = self.dots[i]
            if d.born then
                local a = 1 - (now - d.born) / DOT_LIFE
                if a <= 0 then d.born = nil; d:Hide() else d:SetAlpha(a * self.opacity) end
            end
        end
    end)
    ring:SetScript("OnHide", function(self)
        for i = 1, DOTS do self.dots[i].born = nil; self.dots[i]:Hide() end
    end)
end

local function Gcd()
    if not (ring and ring:IsShown() and ringFeature:Opt("gcd")) or not C_Spell.GetSpellCooldown then return end
    local info = C_Spell.GetSpellCooldown(GCD_SPELL)
    if not info or info.isActive == false then return ring.gcd:Clear() end
    local start, duration = H.Number(info.startTime), H.Number(info.duration)
    if start and duration then
        ring.gcd:SetCooldown(start, duration)
    elseif C_Spell.GetSpellCooldownDuration and ring.gcd.SetCooldownFromDurationObject then
        local timer = C_Spell.GetSpellCooldownDuration(GCD_SPELL)
        if timer then ring.gcd:SetCooldownFromDurationObject(timer) end
    end
end

local function Cast()
    if not (ring and ring:IsShown() and UnitCastingInfo and UnitChannelInfo) then return end
    if not ringFeature:Opt("cast") then return ring.cast:Clear() end
    local _, _, _, from, to = UnitCastingInfo("player")
    local channel = false
    if from == nil then
        _, _, _, from, to = UnitChannelInfo("player")
        channel = true
    end
    from, to = H.Number(from), H.Number(to)
    if not from or not to or to <= from then return ring.cast:Clear() end
    ring.cast:SetReverse(not channel)       -- a cast fills up, a channel runs out
    ring.cast:SetCooldown(from / 1000, (to - from) / 1000)
end
local function MyCast(_, unit) if Plain(unit) == "player" then Cast() end end

local function PaintRing(f, ring)
    if not ring then return end
    local r, g, b = ColorOf(f)
    local size, file = f:Opt("size"), RING[f:Opt("thick") and "thick" or "thin"]
    ring:SetSize(size, size)
    ring.opacity, ring.turning = f:Opt("opacity") / 100, nil
    ring.circle:SetTexture(file)
    ring.circle:SetVertexColor(r, g, b, 1)
    ring.circle:SetShown(f:Opt("ring"))
    ring.point:SetSize(max(4, size / 5), max(4, size / 5))
    ring.point:SetVertexColor(r, g, b, 1)
    ring.point:SetShown(f:Opt("point"))
    -- Global cooldown inside the ring, casts outside it.
    ring.gcd:SetSize(size * 0.76, size * 0.76)
    ring.gcd:SetSwipeTexture(RING.thick, 1, 1, 1, 1)
    ring.gcd:SetSwipeColor(1, 1, 1, 0.9)
    ring.cast:SetSize(size * 1.28, size * 1.28)
    ring.cast:SetSwipeTexture(RING.thick, r, g, b, 1)
    ring.cast:SetSwipeColor(r, g, b, 1)
    ring.wantTrail = f:Opt("trail")
    for i = 1, DOTS do
        local d = ring.dots[i]
        d:SetSize(size / 3, size / 3)
        d:SetVertexColor(r, g, b, 1)
        if not ring.wantTrail then d.born = nil; d:Hide() end
    end
end

local function ShowRing(f)
    local on = f.active and H.Where(f) and (not f:Opt("combat") or Fighting()) or false
    if on and not ring then MakeRing(); PaintRing(f, ring) end
    if not ring then return end
    ring:SetShown(on)
    if on then Gcd(); Cast() else ring.gcd:Clear(); ring.cast:Clear() end
end

-- A copy for the preview: cooldowns and casts come around again and again, and the trail stands still.
local function SampleRing(f, stage)
    local r = RingParts(stage)
    local copy = { frame = r }
    function copy:Draw()
        PaintRing(f, r)
        r:SetAlpha(r.opacity)
        local step = f:Opt("size") * 0.2
        for i, d in ipairs(r.dots) do
            d:SetShown(r.wantTrail)
            d:ClearAllPoints()
            d:SetPoint("CENTER", r, "CENTER", -i * step, -i * step * 0.35)
            d:SetAlpha((1 - i / (DOTS + 1)) * r.opacity)
        end
        r.trail:SetScale(1)
        self.gcd, self.cast = nil, nil
        r.gcd:Clear(); r.cast:Clear()
    end
    function copy:Size()
        local all = f:Opt("size") * 1.3
        return r.wantTrail and all + 2 * DOTS * f:Opt("size") * 0.2 or all, all
    end
    function copy:Tick(now)
        for name, long in pairs({ gcd = 1.5, cast = 2.5 }) do
            if f:Opt(name) and now >= (self[name] or 0) then
                self[name] = now + long + 1
                r[name]:SetCooldown(now, long)
            end
        end
    end
    return copy
end

options = {
    { key = "ring", label = "Show the ring", default = true, tip = "Off, only the sweeps, dot and trail you pick show." },
    { key = "point", label = "Dot in the middle", default = false },
    { key = "gcd", label = "Sweep for the global cooldown", default = true },
    { key = "cast", label = "Sweep for casts and channels", default = true },
    { key = "trail", label = "Trail behind the mouse", default = false },
    { key = "thick", label = "Thick ring", default = false },
    { key = "size", label = "Size", kind = "stepper", min = 20, max = 120, step = 2, big = 10, default = 44 },
    { key = "opacity", label = "Opacity", kind = "stepper", min = 10, max = 100, step = 5, big = 10, default = 80 },
}
ColorOptions(options)
options[#options + 1] = { key = "combat", label = "Only in combat", default = false }
ringFeature = CF:NewFeature("hud", {
    key = "mouseRing", label = "Mouse ring", page = "cursor", group = "At the cursor",
    tip = "A ring around your mouse so you don't lose it, with your global cooldown and casts running around it.",
    options = H.WhereOptions(options),
    events = {
        SPELL_UPDATE_COOLDOWN = Gcd,
        UNIT_SPELLCAST_START = MyCast, UNIT_SPELLCAST_STOP = MyCast, UNIT_SPELLCAST_DELAYED = MyCast,
        UNIT_SPELLCAST_INTERRUPTED = MyCast, UNIT_SPELLCAST_CHANNEL_START = MyCast,
        UNIT_SPELLCAST_CHANNEL_STOP = MyCast, UNIT_SPELLCAST_CHANNEL_UPDATE = MyCast,
        PLAYER_REGEN_DISABLED = ShowRing, PLAYER_REGEN_ENABLED = ShowRing, PLAYER_ENTERING_WORLD = ShowRing,
    },
    Enable = function(f) PaintRing(f, ring); ShowRing(f) end,
    Changed = function(f) PaintRing(f, ring); ShowRing(f) end,
    Sample = SampleRing,
    Disable = ShowRing,
})

---------------------------------------------------------------------------
-- Crosshair
---------------------------------------------------------------------------
-- Attacks that reach as far as a melee swing (SpellRange 2), tried in turn: only ones you
-- know, in the form they need, answer.
local MELEE = {
    WARRIOR = { 78, 772, 1715 }, ROGUE = { 1752, 53 }, DRUID = { 1082, 5221, 6807 }, SHAMAN = { 17364 },
    HUNTER = { 2973, 2974 },
}
local ARMS = { { "top", 0, 1 }, { "right", 1, 0 }, { "bottom", 0, -1 }, { "left", -1, 0 } }
local cross, crossFeature
local previewing = false

local function MakeCross(parent)
    local cross = CreateFrame("Frame", nil, parent)
    cross:EnableMouse(false)
    for _, a in ipairs(ARMS) do
        cross[a[1]] = { line = cross:CreateTexture(nil, "ARTWORK"), edge = cross:CreateTexture(nil, "BACKGROUND") }
        cross[a[1]].edge:SetColorTexture(0, 0, 0, 1)
    end
    cross.dot, cross.dotEdge = cross:CreateTexture(nil, "ARTWORK"), cross:CreateTexture(nil, "BACKGROUND")
    cross.dotEdge:SetColorTexture(0, 0, 0, 1)
    cross.circle = cross:CreateTexture(nil, "ARTWORK")
    cross.circle:SetTexture(RING.thin)
    cross.circle:SetPoint("CENTER")
    return cross
end

local function Put(cross, tex, edge, shown, outline, w, h, x, y)
    tex:SetShown(shown)
    edge:SetShown(shown and outline > 0)
    tex:ClearAllPoints()
    tex:SetPoint("CENTER", cross, "CENTER", x, y)
    tex:SetSize(w, h)
    edge:ClearAllPoints()
    edge:SetPoint("CENTER", cross, "CENTER", x, y)
    edge:SetSize(w + outline * 2, h + outline * 2)
end

local function ColorCross(f, cross, far)
    if far == cross.far then return end
    cross.far = far
    local r, g, b = ColorOf(f)
    if far and f:Opt("recolor") then
        local c = f:Opt("farColor")
        r, g, b = c[1], c[2], c[3]
    end
    for _, a in ipairs(ARMS) do cross[a[1]].line:SetColorTexture(r, g, b, 1) end
    cross.dot:SetColorTexture(r, g, b, 1)
    cross.circle:SetVertexColor(r, g, b, 1)
end

local function PaintCross(f, cross)
    if not cross then return end
    local length, thick, gap, outline = f:Opt("length"), f:Opt("thickness"), f:Opt("gap"), f:Opt("outline")
    for _, a in ipairs(ARMS) do
        local away = gap + length / 2
        local across = a[2] ~= 0
        Put(cross, cross[a[1]].line, cross[a[1]].edge, f:Opt(a[1]), outline, across and length or thick, across and thick or length,
            a[2] * away, a[3] * away)
    end
    Put(cross, cross.dot, cross.dotEdge, f:Opt("dot"), outline, f:Opt("dotSize"), f:Opt("dotSize"), 0, 0)
    cross.circle:SetShown(f:Opt("circle"))
    cross.circle:SetSize(f:Opt("circleSize"), f:Opt("circleSize"))
    local all = max((gap + length + outline) * 2, f:Opt("circle") and f:Opt("circleSize") or 0)
    cross:SetSize(all, all)
    cross:SetAlpha(f:Opt("opacity") / 100)
    cross.far = nil
    ColorCross(f, cross, false)
end

-- A copy for the preview. With a color for out of reach, it goes back and forth.
local function SampleCross(f, stage)
    local c = MakeCross(stage)
    local copy = { frame = c }
    function copy:Draw() PaintCross(f, c) end
    function copy:Tick(now) ColorCross(f, c, f:Opt("recolor") and now % 4 >= 2) end
    return copy
end

-- true: out of reach, false: in reach, nil: no enemy, or the game can't say.
local function TooFar(f)
    if not UnitExists("target") or not UnitCanAttack or not Plain(UnitCanAttack("player", "target"))
        or Plain(UnitIsDeadOrGhost("target")) then return nil end
    local check = C_Spell and C_Spell.IsSpellInRange
    if not check then return nil end
    local own = strtrim(f:Opt("spell") or "")
    if own ~= "" then
        local ok, near = pcall(check, tonumber(own) or own, "target")
        near = Plain(near)
        if not ok or near == nil then return nil end
        return not near
    end
    local _, class = UnitClass("player")
    for _, id in ipairs(MELEE[class] or {}) do
        local name = Plain(C_Spell.GetSpellName(id))    -- by name, so any rank you know answers
        local near = name and Plain(check(name, "target"))
        if near ~= nil then return not near end
    end
end

local function Range(f)
    if not cross then return end
    local want = cross.wanted and (f:Opt("recolor") or f:Opt("onlyFar"))
    local far = want and TooFar(f)
    ColorCross(f, cross, far == true)
    cross:SetShown(previewing or cross.wanted and (not f:Opt("onlyFar") or far == true) or false)
    -- Asked again only while there's an enemy to be near to.
    if far == nil then
        if f.ticker then f.ticker:Cancel(); f.ticker = nil end
    elseif not f.ticker then
        f.ticker = f:Every(0.15, Range)
    end
end

local function ShowCross(f)
    if not cross then return end
    cross.wanted = f.active and H.Where(f) and (not f:Opt("combat") or Fighting())
        and not (f:Opt("hideMounted") and IsMounted()) or false
    Range(f)
end

options = {
    { key = "top", label = "Top arm", default = true }, { key = "right", label = "Right arm", default = true },
    { key = "bottom", label = "Bottom arm", default = true }, { key = "left", label = "Left arm", default = true },
    { key = "length", label = "Arm length", kind = "stepper", min = 2, max = 200, step = 1, big = 10, default = 12 },
    { key = "thickness", label = "Thickness", kind = "stepper", min = 1, max = 12, step = 1, big = 2, default = 2 },
    { key = "gap", label = "Gap", kind = "stepper", min = 0, max = 100, step = 1, big = 5, default = 6 },
    { key = "outline", label = "Outline", kind = "stepper", min = 0, max = 4, step = 1, big = 1, default = 1 },
    { key = "dot", label = "Dot in the middle", default = false },
    { key = "dotSize", label = "Dot size", kind = "stepper", min = 1, max = 20, step = 1, big = 2, default = 3, when = function(f) return f:Opt("dot") end },
    { key = "circle", label = "Circle", default = false },
    { key = "circleSize", label = "Circle size", kind = "stepper", min = 10, max = 300, step = 2, big = 10, default = 50, when = function(f) return f:Opt("circle") end },
    { key = "opacity", label = "Opacity", kind = "stepper", min = 10, max = 100, step = 5, big = 10, default = 80 },
}
ColorOptions(options)
for _, o in ipairs({
    { key = "recolor", label = "Another color when your target is out of reach", default = false },
    { key = "farColor", label = "Out of reach color", kind = "color", default = { 1, 0.2, 0.2 }, when = function(f) return f:Opt("recolor") end },
    { key = "onlyFar", label = "Only show it when your target is out of reach", default = false },
    { key = "spell", label = "Measure with this spell", kind = "text", width = 150, default = "",
        tip = "A spell you know, by name or ID. Empty: a melee attack of yours. Paladins, priests, mages and warlocks have to fill this in." },
    { key = "combat", label = "Only in combat", default = false },
    { key = "hideMounted", label = "Hide while mounted", default = true },
}) do options[#options + 1] = o end
crossFeature = CF:NewFeature("hud", {
    key = "crosshair", label = "Crosshair", page = "cursor", group = "On your character",
    tip = "A mark in the middle of the screen, so you can find yourself in a crowd. Move it with /cf move.",
    options = H.WhereOptions(options),
    events = {
        PLAYER_REGEN_DISABLED = ShowCross, PLAYER_REGEN_ENABLED = ShowCross, PLAYER_ENTERING_WORLD = ShowCross,
        PLAYER_MOUNT_DISPLAY_CHANGED = ShowCross, PLAYER_TARGET_CHANGED = Range, SPELLS_CHANGED = Range,
    },
    Enable = function(f)
        if not cross then
            cross = MakeCross(UIParent)
            cross:SetFrameStrata("LOW")
            cross:Hide()
            CF.Layout.Register("hud.crosshair", {
                frame = cross, label = "Crosshair", default = { "CENTER", "CENTER", 0, 0 }, place = true,
                active = function() return f.active end,
                preview = function(on) previewing = on; ShowCross(f) end,
            })
        end
        f.ticker = nil
        PaintCross(f, cross)
        ShowCross(f)
    end,
    Changed = function(f) PaintCross(f, cross); ShowCross(f) end,
    Sample = SampleCross,
    Disable = function(f)
        f.ticker = nil
        cross.wanted = false
        cross:Hide()
    end,
})

W.OnSkinChanged(function()
    PaintRing(ringFeature, ring)
    if cross then PaintCross(crossFeature, cross); ShowCross(crossFeature) end
    local f = CF:Feature("hud", "cooldownCursor")
    if f.db then StyleCooldown(f) end
end)

---------------------------------------------------------------------------
-- Keep the cursor in the window
---------------------------------------------------------------------------
-- The game's own setting, held only during a fight. What you had is kept in
-- db.cvars.keepCursor, outside the feature's options, like in Everyday.
local CLIP = "ClipCursor"
local function Release()
    local all = M.db and M.db.cvars
    local mine = all and all.keepCursor
    if not mine then return end
    SetCVar(CLIP, mine[CLIP])
    all.keepCursor = nil
end
local function Hold(f)
    if not (H.Where(f) and GetCVar) or SupportsClipCursor and not SupportsClipCursor() then return end
    local now = GetCVar(CLIP)
    if now == nil or now == "1" then return end
    M.db.cvars = M.db.cvars or {}
    M.db.cvars.keepCursor = { [CLIP] = now }
    SetCVar(CLIP, "1")
end

local keep = CF:NewFeature("hud", {
    key = "keepCursor", label = "Keep the cursor in the window", page = "cursor", group = "Game setting",
    tip = "So a click never lands on your other screen mid-fight. It's the game's own Lock Cursor to Window, switched on when a fight starts "
        .. "and put back when it ends. Does nothing if you keep that setting on all the time.",
    options = H.WhereOptions({}),
    events = { PLAYER_REGEN_DISABLED = Hold, PLAYER_REGEN_ENABLED = Release },
    Enable = function(f) if Fighting() then Hold(f) end end,
    Changed = function(f) if Fighting() then if H.Where(f) then Hold(f) else Release() end end end,
    Disable = Release,
})
-- Logged out in the middle of a fight, or switched off by a profile.
CF.On("PLAYER_ENTERING_WORLD", function()
    if not (keep.active and Fighting()) then Release() end
end)
