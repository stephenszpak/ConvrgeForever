-- Druid: mana while shapeshifted, the five second rule and powershifting.
--
-- Mana may be hidden from addons, so the bar and its texts are handed the game's values without
-- looking at them. "Shifts left" and "mana short" are then curves the game itself runs your
-- mana through: they need only the cost and your maximum, last seen when it wasn't hidden.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local Class = CF.Class

if not Class.Page({ "DRUID" }, { key = "druid", label = "Druid", summary = "druid mana" }) then return end

local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
-- GetShapeshiftFormID: which switch it goes by, and the spell that takes you there
local FORMS = {
    [1] = { "cat", 768 }, [5] = { "bear", 5487 }, [8] = { "bear", 9634 }, [3] = { "travel", 783 },
    [4] = { "aquatic", 1066 }, [31] = { "moonkin", 24858 }, [35] = { "moonkin", 24858 },
}
local BY_POWER = { ENERGY = 1, RAGE = 5 }

local mana, shift, five
local bar, events
local previewing

-- The form you're in, nil out of one.
local function Form()
    if GetShapeshiftFormID then return FORMS[Plain(GetShapeshiftFormID()) or 0] end
    local _, token = UnitPowerType("player")
    return FORMS[BY_POWER[Plain(token) or ""] or 0]
end

---------------------------------------------------------------------------
-- Powershifting
---------------------------------------------------------------------------
local cost, most             -- mana for the next shift; your maximum when last seen
local curveCost, curveMost, shifts, short

local function ReadCost()
    local form = Form()
    local spell = form and form[2] or (Class.Known(768) and 768) or (Class.Known(9634) and 9634) or 5487
    local c = Class.ManaCost(spell)
    cost = type(c) == "number" and c or nil
end

-- Mana (as a part of the maximum) in, shifts or missing mana out.
local function Curves()
    if curveCost == cost and curveMost == most then return shifts ~= nil end
    curveCost, curveMost, shifts, short = cost, most, nil, nil
    if not (C_CurveUtil and C_CurveUtil.CreateCurve and UnitPowerPercent and most and most > 0 and cost) then return false end
    shifts, short = C_CurveUtil.CreateCurve(), C_CurveUtil.CreateCurve()
    shifts:SetType(Enum.LuaCurveType.Step)
    for n = 0, math.min(99, math.floor(most / cost)) do shifts:AddPoint(n * cost / most, n) end
    short:SetType(Enum.LuaCurveType.Linear)
    short:AddPoint(0, cost)
    if cost < most then
        short:AddPoint(cost / most, 0)
        short:AddPoint(1, 0)
    else
        short:AddPoint(1, cost - most)
    end
    return true
end

local function PaintShift(cur, top)
    local on = shift.active and cost ~= nil
    local mark = on and shift:Opt("mark")
    bar.mark:SetShown(mark and true or false)
    if mark then
        -- An invisible bar as full as the cost puts the line in the right spot, hidden maximum or not.
        bar.mark:SetMinMaxValues(0, top)
        bar.mark:SetValue(cost)
    end
    bar.label:SetText("")
    bar.short:SetText("")
    if not on then return end
    local n = Plain(cur)
    if n then
        if shift:Opt("left") then bar.label:SetFormattedText("Shifts: %d", math.floor(n / cost)) end
        if shift:Opt("short") and n < cost then bar.short:SetFormattedText("-%d", math.ceil(cost - n)) end
    elseif Curves() then
        if shift:Opt("left") then bar.label:SetFormattedText("Shifts: %d", UnitPowerPercent("player", MANA, false, shifts)) end
        local S = C_StringUtil
        if shift:Opt("short") and S and S.TruncateWhenZero and S.WrapString then
            bar.short:SetText(S.WrapString(S.TruncateWhenZero(UnitPowerPercent("player", MANA, false, short)), "-"))
        end
    end
end

---------------------------------------------------------------------------
-- The mana bar
---------------------------------------------------------------------------
local function Percent(cur, top)
    local a, b = Plain(cur), Plain(top)
    if a and b then return b > 0 and a / b * 100 or 0 end
    if UnitPowerPercent and CurveConstants and CurveConstants.ScaleTo100 then
        return UnitPowerPercent("player", MANA, false, CurveConstants.ScaleTo100)
    end
end

local TEXT = {
    none = function(v) v:SetText("") end,
    value = function(v, cur) v:SetFormattedText("%d", cur) end,
    max = function(v, cur, top) v:SetFormattedText("%d / %d", cur, top) end,
    percent = function(v, cur, top)
        local p = Percent(cur, top)
        if p == nil then v:SetText("") else v:SetFormattedText("%.0f%%", p) end
    end,
    both = function(v, cur, top)
        local p = Percent(cur, top)
        if p == nil then v:SetFormattedText("%d", cur) else v:SetFormattedText("%d  %.0f%%", cur, p) end
    end,
    missing = function(v, cur, top)
        local a, b = Plain(cur), Plain(top)
        if a and b then
            if b > a then v:SetFormattedText("-%d", b - a) else v:SetText("") end
        elseif UnitPowerMissing then
            v:SetFormattedText("-%d", UnitPowerMissing("player", MANA))
        else
            v:SetText("")
        end
    end,
}

local function Paint()
    local cur, top = UnitPower("player", MANA), UnitPowerMax("player", MANA)
    if cur == nil or top == nil then return end
    if Plain(top) then most = top end
    bar:SetRaw(0, top, cur)
    TEXT[mana:Opt("format")](bar.value, cur, top)
    PaintShift(cur, top)
end

local function Wanted()
    if not mana.active then return false end
    if previewing then return true end
    if mana:Opt("combat") and not InCombatLockdown() then return false end
    if Plain(UnitIsDeadOrGhost("player")) then return false end
    local form = Form()
    return mana:Opt(form and form[1] or "caster")
end

local function Refresh()
    if not bar then return end
    local show = Wanted()
    if show then
        events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
        events:RegisterUnitEvent("UNIT_MAXPOWER", "player")
        ReadCost()
        Paint()
    else
        events:UnregisterAllEvents()
    end
    bar:SetShown(show and true or false)
end

local function Restyle()
    bar:Style({ width = mana:Opt("width"), height = mana:Opt("height"), color = mana:Opt("color") })
    local look, h = D.Look(), mana:Opt("height")
    D.SetFont(bar.short, look, math.max(9, math.min(16, h - 6)), "OUTLINE")
    bar.line:SetHeight(math.max(2, h - 2))
    five.Restyle()
end

local function Make()
    bar = D.Bar(UIParent)
    bar:Hide()
    bar:EnableMouse(false)
    bar:Style({ icon = false })
    bar.mark = CreateFrame("StatusBar", nil, bar.sb)
    bar.mark:SetAllPoints()
    bar.mark:SetStatusBarTexture(W.WHITE)
    bar.mark:SetStatusBarColor(1, 1, 1, 0)
    bar.line = bar.mark:CreateTexture(nil, "OVERLAY")
    bar.line:SetColorTexture(1, 1, 1, 0.85)
    bar.line:SetWidth(2)
    bar.line:SetPoint("CENTER", bar.mark:GetStatusBarTexture() or bar.mark, "RIGHT")
    bar.short = bar.sb:CreateFontString(nil, "OVERLAY")
    bar.short:SetPoint("CENTER")
    bar.short:SetTextColor(1, 0.45, 0.35)
    events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, _, kind)
        if event == "UNIT_MAXPOWER" then ReadCost() end
        if Plain(kind) == "MANA" then Paint() end
    end)
    Class.druidBar = bar
    Restyle()
    W.OnSkinChanged(Restyle)
    CF.Layout.Register("class.druidMana", {
        frame = bar, label = "Druid mana", default = { "CENTER", "CENTER", 0, -180 }, place = true,
        active = function() return mana.active end,
        preview = function(on) previewing = on; Refresh() end,
    })
end

mana = CF:NewFeature("class", {
    key = "druidMana", label = "Mana bar in forms", page = "druid",
    tip = "Your mana on a bar of its own while a form shows energy or rage instead. Move it with /cf move.",
    options = {
        { key = "cat", label = "Cat Form", default = true },
        { key = "bear", label = "Bear Form", default = true },
        { key = "travel", label = "Travel Form", default = false },
        { key = "aquatic", label = "Aquatic Form", default = false },
        { key = "moonkin", label = "Moonkin Form", default = false },
        { key = "caster", label = "Out of a form", default = false },
        { key = "combat", label = "Only in combat", default = false },
        { key = "format", label = "Text", kind = "choice", default = "value", choices = { { "none", "None" }, { "value", "2400" },
            { "max", "2400 / 3000" }, { "percent", "80%" }, { "both", "2400  80%" }, { "missing", "-600" } } },
        { key = "width", label = "Width", kind = "stepper", min = 60, max = 500, step = 5, big = 20, default = 200 },
        { key = "height", label = "Height", kind = "stepper", min = 6, max = 40, step = 1, big = 4, default = 16 },
        { key = "color", label = "Color", kind = "color", default = { 0.2, 0.45, 0.95 } },
    },
    events = {
        UPDATE_SHAPESHIFT_FORM = Refresh, PLAYER_ENTERING_WORLD = Refresh, SPELLS_CHANGED = Refresh, PLAYER_LEVEL_UP = Refresh,
        PLAYER_REGEN_ENABLED = Refresh, PLAYER_DEAD = Refresh, PLAYER_ALIVE = Refresh, PLAYER_UNGHOST = Refresh,
        PLAYER_REGEN_DISABLED = function(f) Refresh(); if f:Opt("combat") then f:After(0.1, Refresh) end end,
    },
    Enable = function()
        if not bar then Make() end
        Restyle()
        five.Attach(bar.sb)
        Refresh()
    end,
    Disable = function()
        five.Attach(nil)
        Refresh()
    end,
    Changed = function() Restyle(); Refresh() end,
})

five = Class.FiveSeconds("druid")
Class.fiveSeconds = five

shift = CF:NewFeature("class", {
    key = "powershift", label = "Powershifting", page = "druid",
    tip = "What shifting into your form again costs, on the mana bar above (switch that on too). Out of a form it goes by Cat Form.",
    options = {
        { key = "mark", label = "Mark the cost on the bar", default = true },
        { key = "left", label = "Shifts left", default = true },
        { key = "short", label = "Mana you're short of a shift", default = true },
    },
    Enable = Refresh,
    Disable = Refresh,
    Changed = Refresh,
})
