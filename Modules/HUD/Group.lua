-- Combat: the other tank, healers' mana and the game's damage meter.
--
-- Health is always a hidden value on this client, and others' mana and debuffs can be. They go
-- straight into bars, texts and icons here and are never read.

local _, CF = ...
local H = CF.HUD
local W, D, Plain, IsSecret = CF.W, CF.Display, CF.Plain, CF.IsSecret

local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end

-- The curve that turns a fraction into a percentage, even a hidden one.
local function To100() return CurveConstants and CurveConstants.ScaleTo100 end

-- What pcall gave for a percentage, as a text; empty when the client can't say.
local function Percent(fs, ok, v)
    if not (ok and To100() and pcall(fs.SetFormattedText, fs, "%.0f%%", v)) then fs:SetText("") end
end

local GONE = { 0.45, 0.45, 0.45 }
local function State(unit)
    if Ask(UnitIsConnected, unit) == false then return "Offline" end
    if Ask(UnitIsDeadOrGhost, unit) then return "Dead" end
end

---------------------------------------------------------------------------
-- The other tank
---------------------------------------------------------------------------
-- The frame is a secure button (click to target), so which unit it's for, where it is and
-- whether it shows only change out of combat. What's drawn on it is on b.inner, which isn't protected.
local KEY = "hud.coTank"
local ICONS = 10
local UNKNOWN_ICON = 134400
local FILTER = { all = "HARMFUL", remove = "HARMFUL|RAID_PLAYER_DISPELLABLE" }

local function Lower(s) return type(s) == "string" and s:lower() or nil end

local function FindTank(f)
    local units = H.Units()
    local want = strtrim(f:Opt("name") or ""):lower()
    if want ~= "" then
        for i = 2, #units do
            if Lower(Plain(H.Name(units[i], true))) == want or Lower(Plain(H.Name(units[i]))) == want then return units[i] end
        end
        return nil
    end
    if #units < 2 or (f:Opt("onlyTank") and not H.IsTank()) then return nil end
    for i = 2, #units do
        if Ask(UnitGroupRolesAssigned, units[i]) == "TANK" then return units[i] end
    end
    for i = 2, #units do
        if Ask(GetPartyAssignment, "MAINTANK", units[i]) then return units[i] end
    end
end

local function DrawHealth(f)
    local b, unit = f.button, f.unit
    if not unit or f.preview then return end
    local bar, gone = b.bar, State(unit)
    local color = f:Opt("classBar") and H.ClassColor(unit) or { 0.25, 0.6, 0.3 }
    if gone then color = GONE end
    bar.sb:SetStatusBarColor(color[1], color[2], color[3], 1)
    bar:SetRaw(0, UnitHealthMax(unit), UnitHealth(unit))
    if gone then bar.value:SetText(gone) else Percent(bar.value, pcall(UnitHealthPercent, unit, true, To100())) end
end

local function DrawName(f)
    local b, unit = f.button, f.unit
    if not unit or f.preview then return end
    b.bar.label:SetText(f:Opt("showName") and H.Name(unit) or "")
    local c = f:Opt("classText") and H.ClassColor(unit) or { 1, 1, 1 }
    b.bar.label:SetTextColor(c[1], c[2], c[3])
end

local function DebuffIcon(f, i)
    local b = f.button
    local ic = b.icons[i]
    if ic then return ic end
    ic = D.Icon(b.inner)
    ic:SetScript("OnEnter", function(self)
        if not self.id then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if GameTooltip.SetUnitDebuffByAuraInstanceID then
            pcall(GameTooltip.SetUnitDebuffByAuraInstanceID, GameTooltip, self.unit, self.id, self.filter)
        end
        GameTooltip:Show()
    end)
    ic:SetScript("OnLeave", GameTooltip_Hide)
    b.icons[i] = ic
    return ic
end

local function PlaceIcons(f)
    local size = f:Opt("iconSize")
    for i, ic in ipairs(f.button.icons) do
        ic:Style(size)
        ic:EnableMouse(f:Opt("tips") and true or false)
        if ic.cd.SetHideCountdownNumbers then ic.cd:SetHideCountdownNumbers(not f:Opt("time")) end
        ic.count:SetShown(f:Opt("stacks") and true or false)
        ic:ClearAllPoints()
        local x = (i - 1) * (size + 2)
        if f:Opt("side") == "above" then ic:SetPoint("BOTTOMLEFT", f.button.inner, "TOPLEFT", x, 3)
        else ic:SetPoint("TOPLEFT", f.button.inner, "BOTTOMLEFT", x, -3) end
    end
end

-- One debuff. Its picture, stacks and time may all be hidden values.
local function FillIcon(ic, unit, id, filter)
    ic.unit, ic.id, ic.filter = unit, id, filter
    local ok, aura = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, unit, id)
    if not (ok and not IsSecret(aura) and type(aura) == "table" and pcall(ic.tex.SetTexture, ic.tex, aura.icon)) then
        ic.tex:SetTexture(UNKNOWN_ICON)
    end
    local counted, count = pcall(C_UnitAuras.GetAuraApplicationDisplayCount or error, unit, id, 2)
    if not (counted and pcall(ic.count.SetText, ic.count, count)) then ic.count:SetText("") end
    local timed, left = pcall(C_UnitAuras.GetAuraDuration or error, unit, id)
    if not (timed and left ~= nil and ic.cd.SetCooldownFromDurationObject and pcall(ic.cd.SetCooldownFromDurationObject, ic.cd, left)) then
        ic.cd:Clear()
    end
    ic:Show()
end

local function DrawDebuffs(f)
    local b, unit = f.button, f.unit
    if f.preview then return end
    local n = 0
    if unit and f:Opt("debuffs") and C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs then
        local filter, max = FILTER[f:Opt("filter")] or "HARMFUL", f:Opt("maxIcons")
        local ok, ids = pcall(C_UnitAuras.GetUnitAuraInstanceIDs, unit, filter, max)
        if ok and not IsSecret(ids) and type(ids) == "table" then
            for i = 1, math.min(#ids, max) do
                if IsSecret(ids[i]) then ok = false break end
                n = i
                FillIcon(DebuffIcon(f, i), unit, ids[i], filter)
            end
        else ok = false end
        if not ok and n < max then         -- can't be known: say so rather than show nothing
            n = n + 1
            local ic = DebuffIcon(f, n)
            ic.id = nil
            ic.tex:SetTexture(UNKNOWN_ICON)
            ic.count:SetText("")
            ic.cd:Clear()
            ic:Show()
        end
    end
    for i = n + 1, #b.icons do b.icons[i]:Hide(); b.icons[i].id = nil end
end

local function Style(f)
    local b = f.button
    b.bar:Style({ width = f:Opt("width"), height = f:Opt("height"), icon = false })
    for i = 1, f:Opt("maxIcons") do DebuffIcon(f, i):Hide() end
    PlaceIcons(f)
end

local function DrawAll(f) DrawHealth(f); DrawName(f); DrawDebuffs(f) end

local function Sample(f)
    local b = f.button
    b.bar.sb:SetStatusBarColor(0.78, 0.61, 0.43, 1)
    b.bar:Set(0.72)
    b.bar.value:SetText("72%")
    b.bar.label:SetText(f:Opt("showName") and "Bram" or "")
    b.bar.label:SetTextColor(1, 1, 1)
    for i, ic in ipairs(b.icons) do
        ic.id = nil
        ic:SetShown(f:Opt("debuffs") and i <= 3)
        ic.tex:SetTexture(136118)
        ic.count:SetText(i == 1 and "3" or "")
    end
end

-- Out of combat only.
local function ApplyTank(f)
    local b = f.button
    if not b then return end
    f.unit = f.active and H.Where(f) and FindTank(f) or nil
    f.watch:UnregisterAllEvents()
    b:SetSize(f:Opt("width"), f:Opt("height"))
    if f.unit then
        b:SetAttribute("unit", f.unit)
        for _, event in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_AURA", "UNIT_CONNECTION", "UNIT_NAME_UPDATE" }) do
            pcall(f.watch.RegisterUnitEvent, f.watch, event, f.unit)
        end
    end
    b.inner:SetShown(f.active and (f.unit ~= nil or f.preview) or false)
    if f.preview then
        UnregisterStateDriver(b, "visibility")
        b:Show()
        Sample(f)
    elseif f.unit then
        RegisterStateDriver(b, "visibility", ("[@%s,exists] show; hide"):format(f.unit))
        DrawAll(f)
    else
        UnregisterStateDriver(b, "visibility")
        b:Hide()
    end
end
local function Tank(f) CF.AfterCombat(KEY, function() ApplyTank(f) end) end
-- Several of these arrive together.
local function TankSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.2, function()
        f.soon = nil
        if f.unit and InCombatLockdown() then DrawAll(f) end      -- the same unit may be someone else now
        Tank(f)
    end)
end

local function MakeTank(f)
    local b = CreateFrame("Button", "ConvrgeForeverCoTank", UIParent, "SecureUnitButtonTemplate")
    f.button = b
    b:SetFrameStrata("LOW")
    b:RegisterForClicks("AnyUp")
    b:SetAttribute("type1", "target")
    b:SetAttribute("type2", "togglemenu")
    b:Hide()
    b.icons = {}
    b.inner = CreateFrame("Frame", nil, b)
    b.inner:SetAllPoints()
    b.bar = D.Bar(b.inner)
    b.bar:SetPoint("TOPLEFT")
    f.watch = CreateFrame("Frame")
    f.watch:SetScript("OnEvent", function(_, event)
        if not f.active then return end
        local Fn = event == "UNIT_AURA" and DrawDebuffs or event == "UNIT_NAME_UPDATE" and DrawName or DrawHealth
        CF.Try(f.key, Fn, f)
    end)
    CF.Layout.Register(KEY, {
        frame = b, label = "Co-tank", default = { "CENTER", "CENTER", -320, -60 }, place = true, fixedSize = true,
        active = function() return f.active end,
        preview = function(on) f.preview = on and f.active or false; Tank(f) end,
    })
    W.OnSkinChanged(function() if f.active then PlaceIcons(f); DrawAll(f) end end)
end

local function Has(key) return function(f) return f:Opt(key) end end

CF:NewFeature("hud", {
    key = "coTank", label = "Co-Tank Frame", page = "group",
    tip = "The other tank's health and debuffs. Click it to target them. Who it shows is picked by role or main tank, out of combat, "
        .. "so someone who becomes a tank mid-fight shows after it. A question mark means the game hides their debuffs.",
    options = H.WhereOptions({
        { key = "onlyTank", label = "Only when you're a tank too", default = true, when = function(f) return (f:Opt("name") or "") == "" end },
        { key = "name", label = "Always this player", kind = "text", default = "", placeholder = "leave empty for the other tank" },
        { key = "showName", label = "Show the name", default = true },
        { key = "classBar", label = "Health in class color", default = true },
        { key = "classText", label = "Name in class color", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 80, max = 400, step = 10, big = 50, default = 170 },
        { key = "height", label = "Height", kind = "stepper", min = 14, max = 60, step = 2, big = 10, default = 26 },
        { key = "debuffs", label = "Show debuffs", default = true },
        { key = "filter", label = "Which debuffs", kind = "choice", default = "all", when = Has("debuffs"),
            choices = { { "all", "All" }, { "remove", "Ones your group can remove" } } },
        { key = "maxIcons", label = "Debuffs at most", kind = "stepper", min = 1, max = ICONS, step = 1, big = 3, default = 5, when = Has("debuffs") },
        { key = "iconSize", label = "Debuff size", kind = "stepper", min = 14, max = 48, step = 2, big = 8, default = 24, when = Has("debuffs") },
        { key = "side", label = "Debuffs go", kind = "choice", default = "below", when = Has("debuffs"),
            choices = { { "below", "Below" }, { "above", "Above" } } },
        { key = "stacks", label = "Show stacks", default = true, when = Has("debuffs") },
        { key = "time", label = "Show time left", default = true, when = Has("debuffs") },
        { key = "tips", label = "Tooltips on debuffs", default = true, when = Has("debuffs") },
    }),
    events = {
        GROUP_ROSTER_UPDATE = TankSoon,
        PLAYER_ROLES_ASSIGNED = TankSoon,
        ROLE_CHANGED_INFORM = TankSoon,
        PLAYER_ENTERING_WORLD = TankSoon,
        ZONE_CHANGED_NEW_AREA = TankSoon,
        UPDATE_SHAPESHIFT_FORM = TankSoon,
        PLAYER_REGEN_ENABLED = TankSoon,
    },
    Enable = function(f)
        f.soon = nil
        CF.AfterCombat(KEY .. ".make", function()
            if not f.active then return end
            if not f.button then MakeTank(f) end
            Style(f)
            Tank(f)
        end)
    end,
    Changed = function(f) CF.AfterCombat(KEY .. ".style", function() if f.button then Style(f); Tank(f) end end) end,
    Disable = function(f)
        f.preview = false
        if not f.button then return end
        f.watch:UnregisterAllEvents()
        f.button.inner:Hide()       -- at once, even in combat; the button itself follows
        Tank(f)
    end,
})

---------------------------------------------------------------------------
-- Healers' mana
---------------------------------------------------------------------------
local HEALS = { PRIEST = true, DRUID = true, PALADIN = true, SHAMAN = true }
local MANA, DRINK, DRINK_ICON = 0, 430, 132794      -- the spell only gives us the buff's name

local function FindHealers(f)
    local list, classes = {}, {}
    local units = H.Units()
    if #units < 2 then return list end
    for i, unit in ipairs(units) do
        if i > 1 or f:Opt("self") then
            local color, class = H.ClassColor(unit)
            local e = { unit = unit, color = color }
            if Ask(UnitGroupRolesAssigned, unit) == "HEALER" then list[#list + 1] = e end
            if class and HEALS[class] then classes[#classes + 1] = e end
        end
    end
    if f:Opt("who") == "classes" or #list == 0 then
        -- No healer role: is that because nobody has a role?
        if f:Opt("who") ~= "classes" then
            for _, unit in ipairs(units) do
                local role = Ask(UnitGroupRolesAssigned, unit)
                if role and role ~= "NONE" then return list end
            end
        end
        return classes
    end
    return list
end

local function Drinking(f, unit)
    if not (f.drink and C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName) then return false end
    local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, f.drink, "HELPFUL")
    return ok and not IsSecret(aura) and aura ~= nil
end

local function DrawHealers(s)
    local f = s.f
    if not H.Where(f) then return s:Fit(0) end
    local n = math.min(#f.healers, f:Opt("max"))
    for i = 1, n do
        local e, r = f.healers[i], s:Row(i)
        local gone = State(e.unit)
        local c = gone and GONE or { 0.2, 0.45, 0.9 }
        r.sb:SetStatusBarColor(c[1], c[2], c[3], 1)
        r:SetRaw(0, UnitPowerMax(e.unit, MANA), UnitPower(e.unit, MANA))
        if gone then r.value:SetText(gone) else Percent(r.value, pcall(UnitPowerPercent, e.unit, MANA, false, To100())) end
        r.label:SetText(H.Name(e.unit))
        local t = f:Opt("classText") and e.color or { 1, 1, 1 }
        r.label:SetTextColor(t[1], t[2], t[3])
        r.icon:SetTexture(DRINK_ICON)
        r.icon:SetAlpha(not gone and f:Opt("icons") and Drinking(f, e.unit) and 1 or 0)
    end
    s:Fit(n)
end

local HEALER_SAMPLE = { { "Anna", 0.86, { 1, 1, 1 } }, { "Doran", 0.41, { 1, 0.49, 0.04 }, true }, { "Mira", 0.63, { 0.96, 0.55, 0.73 } } }

-- Twice a second while there's a healer to show.
local function Healers(f)
    f.healers = FindHealers(f)
    if #f.healers > 0 and not f.ticker then
        f.ticker = f:Every(0.5, function() f.stack:Update() end)
    elseif #f.healers == 0 and f.ticker then
        f.ticker:Cancel()
        f.ticker = nil
    end
    f.stack:Update()
end

CF:NewFeature("hud", {
    key = "healerMana", label = "Healer Mana", page = "group",
    tip = "Your healers' mana in a small list. A cup marks who is drinking, when the game lets us see it: in some fights it doesn't, so no cup doesn't always mean "
        .. "they're not. When nobody in the group has a role, everyone whose class can heal is listed.",
    options = H.StackOptions({
        { key = "who", label = "List", kind = "choice", default = "roles",
            choices = { { "roles", "Healers" }, { "classes", "Every class that can heal" } } },
        { key = "self", label = "Show yourself", default = false },
        { key = "icons", label = "Mark who's drinking", default = true },
        { key = "classText", label = "Names in class color", default = true },
    }, { max = 6, width = 150 }),
    events = {
        GROUP_ROSTER_UPDATE = Healers,
        PLAYER_ROLES_ASSIGNED = Healers,
        ROLE_CHANGED_INFORM = Healers,
        PLAYER_ENTERING_WORLD = Healers,
    },
    Enable = function(f)
        f.ticker = nil
        f.drink = Ask(C_Spell and C_Spell.GetSpellName, DRINK)
        if not f.stack then
            f.stack = H.Stack(f, "hud.healerMana", {
                label = "Healer mana", default = { "LEFT", "LEFT", 260, 60 }, draw = DrawHealers,
                sample = function(s)
                    local n = math.min(#HEALER_SAMPLE, f:Opt("max"))
                    for i = 1, n do
                        local e, r = HEALER_SAMPLE[i], s:Row(i)
                        r.sb:SetStatusBarColor(0.2, 0.45, 0.9, 1)
                        r:Set(e[2])
                        r.label:SetText(e[1])
                        local t = f:Opt("classText") and e[3] or { 1, 1, 1 }
                        r.label:SetTextColor(t[1], t[2], t[3])
                        r.value:SetText(("%d%%"):format(e[2] * 100))
                        r.icon:SetTexture(DRINK_ICON)
                        r.icon:SetAlpha(e[4] and f:Opt("icons") and 1 or 0)
                    end
                    s:Fit(n)
                end,
            })
        end
        f.healers = {}
        f.stack:Style()
        Healers(f)
    end,
    Changed = function(f) f.healers = FindHealers(f); f.stack:Style(); Healers(f) end,
    Disable = function(f) f.ticker = nil; if f.stack then f.stack.preview = false; f.stack:Fit(0) end end,
})

---------------------------------------------------------------------------
-- The game's damage meter (Blizzard_DamageMeter)
---------------------------------------------------------------------------
-- Only fonts, textures and see-through-ness of its pieces change, and what they were is kept.
-- Its numbers are hidden values in combat and its code works with them, so nothing is ever
-- written into its frames' fields: what we need to remember about a piece is in `dressed`.
local dressed = setmetatable({}, { __mode = "k" })     -- piece -> what puts it back
local look

local function Font(fs, size)
    if not fs then return end
    local d = dressed[fs]
    if not d then
        local old = fs.GetFontObject and fs:GetFontObject()
        local path, h, flags = fs:GetFont()
        d = { size = h or size, undo = function()
            if old then fs:SetFontObject(old) elseif path then fs:SetFont(path, h, flags) end
        end }
        dressed[fs] = d
    end
    if d.look == look then return end
    d.look = look
    D.SetFont(fs, look, d.size)
end

-- Makes a piece of theirs see-through. They set these again themselves, so it's done after each time.
local function Fade(tex, back)
    if not tex then return end
    if not dressed[tex] then dressed[tex] = { undo = function() tex:SetAlpha(back and back() or 1) end } end
    tex:SetAlpha(0)
end

-- A texture of ours on one of their frames.
local function Ours(parent, key, layer, sub)
    local d = dressed[parent]
    if not d then d = { undo = function(self) for _, t in pairs(self.own) do t:Hide() end end, own = {} }; dressed[parent] = d end
    local t = d.own[key]
    if not t then t = parent:CreateTexture(nil, layer, nil, sub); d.own[key] = t end
    t:Show()
    return t
end

local function DressEntry(entry)
    local sb = entry and entry.StatusBar
    if not (sb and look) then return end
    Fade(sb.Background)
    Fade(sb.BackgroundEdge)
    local back = Ours(sb, "back", "BACKGROUND", -8)
    back:SetAllPoints()
    back:SetColorTexture(1, 1, 1, 0.06)
    Font(sb.Name, 12)
    Font(sb.Value, 12)
    local d = dressed[entry]
    if not d then
        local tex = sb:GetStatusBarTexture()
        local atlas, file = tex and tex.GetAtlas and tex:GetAtlas(), tex and tex:GetTexture()
        d = { undo = function()
            local t = sb:GetStatusBarTexture()
            if not t then return end
            local r, g, b = t:GetVertexColor()
            if atlas then t:SetAtlas(atlas) elseif file then t:SetTexture(file) end
            if r ~= nil then t:SetVertexColor(r, g, b) end
            D.Shade(sb)
        end }
        dressed[entry] = d
    end
    if d.look == look then return end
    d.look = look
    local tex = sb:GetStatusBarTexture()
    if not tex then return end
    local r, g, b = tex:GetVertexColor()       -- the color stays theirs
    sb:SetStatusBarTexture(look.fill)
    tex = sb:GetStatusBarTexture()
    if tex and r ~= nil then tex:SetVertexColor(r, g, b) end
    D.Shade(sb, look)
end

local function Entries(box)
    if box and box.ForEachFrame then pcall(box.ForEachFrame, box, DressEntry) end
end

local function Panel(frame)
    local bg, e = look.bg, look.border
    local t = Ours(frame, "bg", "BACKGROUND", -8)
    t:SetAllPoints()
    t:SetColorTexture(bg[1], bg[2], bg[3], bg[4])
    for i, p in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local line = Ours(frame, "edge" .. i, "BORDER")
        line:SetPoint(p[1])
        line:SetPoint(p[2])
        if i <= 2 then line:SetHeight(1) else line:SetWidth(1) end
        line:SetColorTexture(e[1], e[2], e[3], e[4] or 1)
    end
end

local function DressDetails(source)
    if not (source and look) then return end
    Fade(source.Background)
    Panel(source)
    Entries(source.ScrollBox)
end

local function DressWindow(f, win)
    local box = win.MinimizeContainer
    if not box then return end
    local function Theirs() return win.GetBackgroundAlpha and win:GetBackgroundAlpha() or 1 end
    Fade(win.Header)
    Fade(box.Background, Theirs)
    Panel(box)
    if win.Header then
        local r, g, b = W.Shade(0.11)
        local head = Ours(win, "head", "BACKGROUND", -7)
        head:SetAllPoints(win.Header)
        head:SetColorTexture(r, g, b, 0.9)
        local a, line = look.accent, Ours(win, "line", "BORDER")
        line:SetPoint("BOTTOMLEFT", win.Header)
        line:SetPoint("BOTTOMRIGHT", win.Header)
        line:SetHeight(1)
        line:SetColorTexture(a[1], a[2], a[3], 0.8)
    end
    Font(win.SessionTimer, 13)
    Font(win.SessionDropdown and win.SessionDropdown.SessionName, 13)
    Font(win.DamageMeterTypeDropdown and win.DamageMeterTypeDropdown.TypeName, 13)
    Font(box.NotActive, 13)
    Entries(box.ScrollBox)
    DressEntry(box.LocalPlayerEntry)
    f:Hook(win, "InitEntry", function(_, _, entry) DressEntry(entry) end)
    f:Hook(win, "SetupEntry", function(_, _, entry) DressEntry(entry) end)
    f:Hook(win, "UpdateBackground", function() Fade(box.Background, Theirs) end)
    local source = box.SourceWindow
    if source then
        DressDetails(source)
        for _, name in ipairs({ "Refresh", "SetBackgroundAlpha", "SetStyle" }) do f:Hook(source, name, function() DressDetails(source) end) end
        if source.ScrollBox then f:Hook(source.ScrollBox, "Update", function() Entries(source.ScrollBox) end) end
    end
end

local function DressMeter(f)
    local meter = _G.DamageMeter
    if not (meter and meter.ForEachSessionWindow) then return end
    look = D.Look()
    look.fill = look.texture
    if look.bar == "eui" then     -- which texture is it? Ask a bar of our own.
        f.probe = f.probe or CreateFrame("StatusBar", nil, UIParent)
        f.probe:Hide()
        pcall(W.skin.ApplyBarFill, f.probe, true)
        local t = f.probe:GetStatusBarTexture()
        look.fill = t and Plain(t:GetTexture()) or look.fill
    end
    meter:ForEachSessionWindow(function(win) DressWindow(f, win) end)
    f:Hook(meter, "SetupSessionWindow", function() meter:ForEachSessionWindow(function(win) DressWindow(f, win) end) end)
end

CF:NewFeature("hud", {
    key = "damageMeter", label = "Default Damage Meter", page = "group",
    tip = "The game's own damage meter in this addon's look. Size, rows and numbers stay as you set them in Edit Mode. "
        .. "It needs the damage meter switched on in the game's options.",
    events = {
        PLAYER_ENTERING_WORLD = DressMeter,
        ADDON_LOADED = function(f, name) if Plain(name) == "Blizzard_DamageMeter" then DressMeter(f) end end,
    },
    Enable = function(f)
        if not f.listening then
            f.listening = true
            W.OnSkinChanged(function() if f.active then DressMeter(f) end end)
        end
        DressMeter(f)
    end,
    Disable = function()
        look = nil
        for piece, d in pairs(dressed) do
            CF.Try("damageMeter", d.undo, d)
            if not d.own then dressed[piece] = nil end      -- our own textures are kept, hidden, for next time
        end
    end,
})
