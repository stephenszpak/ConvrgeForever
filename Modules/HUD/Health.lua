-- Combat: low health and campfires.
--
-- Your health is always hidden from addons on this client, in combat or not. What works is
-- asking the game for "health run through a curve" (UnitHealthPercent) and handing the answer
-- straight to SetAlpha: the game shows or fades the warning, and nothing here ever learns
-- which. So it can be seen but not acted on. The one thing an addon can notice is the game's
-- own red flash (LowHealthFrame, at 35%), which is what the sound goes by.
--
-- Camping on WoW Forever (spells and items checked in the client's tables): a campfire kit
-- burns for 15 minutes and puts Campfire Nearby on everyone within 100 yards. Sitting by it
-- for a minute gives Camp Benefits for an hour, with one bonus per thing built around it.

local _, CF = ...
local W, D, H, L = CF.W, CF.Display, CF.HUD, CF.Loot
local M = CF.modules.hud
local Plain = CF.Plain

local function SpellIcon(id) return C_Spell and C_Spell.GetSpellTexture and Plain(C_Spell.GetSpellTexture(id)) end

---------------------------------------------------------------------------
-- Low health
---------------------------------------------------------------------------
local KINDS = {
    { "stone", "Healthstone", "INV_Stone_04" },
    { "health", "Healing potion", "INV_Potion_54" },
    { "bandage", "Bandage", "INV_Misc_Bandage_12" },
}
local GAP = 4
local bar, warn, low        -- the buttons (protected), the text and red edges, the feature
local buttons = {}
local previewing = false
local curves = {}

-- A curve worth `under` below the line and `over` from it up.
local function Curve(key, line, under, over)
    if not (C_CurveUtil and C_CurveUtil.CreateCurve) then return nil end
    local c = curves[key]
    if not c then
        c = C_CurveUtil.CreateCurve()
        c:SetType(Enum.LuaCurveType.Step)
        curves[key] = c
    end
    c:ClearPoints()
    c:AddPoint(0, under)
    c:AddPoint(line, over)
    return c
end

local function Dead() return Plain(UnitIsDeadOrGhost("player")) and true or false end

-- What the game makes of your health and a curve. May be hidden: only for SetAlpha.
local function Through(curve, under, over)
    if curve and UnitHealthPercent then return UnitHealthPercent("player", true, curve) end
    local hp, full = H.Number(UnitHealth("player")), H.Number(UnitHealthMax("player"))
    if not hp or not full or full <= 0 then return over end
    return hp / full < low:Opt("below") / 100 and under or over
end

local function Paint()
    if not warn then return end
    local on = low.active and not Dead()
    if previewing then
        warn:SetAlpha(1); bar:SetAlpha(1)
        warn.text:SetText(low:Opt("text"))
        return
    end
    -- 0 when it isn't low, whatever the buttons do.
    warn:SetAlpha(on and Through(curves.text, 1, 0) or 0)
    bar:SetAlpha(on and Through(curves.bar, 1, bar.faint) or 0)
    if on and low:Opt("percent") and UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100 then
        warn.text:SetFormattedText("%s  %.0f%%", low:Opt("text"), UnitHealthPercent("player", true, CurveConstants.ScaleTo100))
    else
        warn.text:SetText(low:Opt("text"))
    end
end

-- The best of each kind in your bags.
local function Pick()
    local level, out, best = Plain(UnitLevel("player")) or 1, {}, {}
    if not (L and L.EachStack and L.FoodFacts) then return out end
    L.EachStack(function(info)
        local id = info.itemID
        local x = L.FoodFacts(id)
        if not x or (not x.bandage and x.needs > level) then return end
        -- For bandages this is what knows your First Aid.
        if C_PlayerInfo and C_PlayerInfo.CanUseItem and Plain(C_PlayerInfo.CanUseItem(id)) == false then return end
        for _, k in ipairs(KINDS) do
            local amount = x[k[1]]
            if amount and amount > (best[k[1]] or 0) then best[k[1]], out[k[1]] = amount, id end
        end
    end)
    return out
end

local function Update()
    for _, b in ipairs(buttons) do
        local n = b.item and Plain(C_Item.GetItemCount(b.item))
        b.icon.count:SetText(n and tostring(n) or "")
        b.icon.tex:SetDesaturated(not b.item or n == 0)
        local start, duration
        if b.item and C_Container.GetItemCooldown then start, duration = C_Container.GetItemCooldown(b.item) end
        start, duration = H.Number(start), H.Number(duration)
        b.icon:SetCooldown(start and duration and start or 0, start and duration or 0)
    end
end

-- Everything secure: which buttons there are, what they use, when the bar is up.
local function Apply()
    if not bar then return end
    local f, picks = low, low.active and Pick() or {}
    local size, n = f:Opt("size"), 0
    local hidden = f:Opt("idle") == "KEY"
    bar.faint = hidden and 0 or 0.3
    for _, b in ipairs(buttons) do
        local item = picks[b.kind]
        local show = f.active and f:Opt(b.kind) and (item or previewing or f:Opt("out")) and true or false
        b.item = item
        b:SetAttribute("item", item and "item:" .. item or nil)
        b.icon:SetIcon(item and Plain(C_Item.GetItemIconByID(item)) or b.fallback)
        b:EnableMouse(not hidden)       -- never a click on something you can't see
        b:SetShown(show)
        if show then
            b:SetSize(size, size)
            b.icon:Style(size)
            b:ClearAllPoints()
            b:SetPoint("LEFT", bar, "LEFT", n * (size + GAP), 0)
            n = n + 1
        end
    end
    bar:SetSize(math.max(size, n * (size + GAP) - GAP), size)
    if n > 0 and f:Opt("combat") and not previewing then
        RegisterStateDriver(bar, "visibility", "[combat] show; hide")
    else
        UnregisterStateDriver(bar, "visibility")
        bar:SetShown(n > 0)
    end
    Update()
    Paint()
end

local function Style()
    if not warn then return end
    local c, line = low:Opt("color"), low:Opt("below") / 100
    D.SetFont(warn.text, D.Look(), low:Opt("textSize"), "OUTLINE")
    warn.text:SetTextColor(c[1], c[2], c[3])
    warn.text:SetShown(low:Opt("warning"))
    warn.edges:SetShown(low:Opt("edges"))
    Curve("text", line, 1, 0)
    Curve("bar", line, 1, low:Opt("idle") == "KEY" and 0 or 0.3)
    Paint()
end
local function Refresh() CF.AfterCombat("hud.lowHealth", Apply) end
local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Update(); Refresh() end)
end

local function Tip(b)
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if b.item and GameTooltip.SetItemByID then GameTooltip:SetItemByID(b.item)
    else
        GameTooltip:SetText(b.label, 1, 1, 1)
        GameTooltip:AddLine("You have none in your bags.", 0.7, 0.7, 0.7)
    end
    GameTooltip:Show()
end

-- Health events for you alone, not the whole raid.
local watch = CreateFrame("Frame")
watch:SetScript("OnEvent", function() CF.Try("lowHealth", Paint) end)

local function MakeLow()
    bar = CreateFrame("Frame", "ConvrgeForeverLowHealth", UIParent)
    bar:SetFrameStrata("MEDIUM")
    bar:SetSize(44, 44)
    bar:Hide()
    bar.faint = 0.3
    for i, k in ipairs(KINDS) do
        local b = CreateFrame("Button", "ConvrgeForeverLowHealth" .. k[1], bar, "SecureActionButtonTemplate")
        b.kind, b.label, b.fallback = k[1], k[2], "Interface\\Icons\\" .. k[3]
        b:RegisterForClicks("AnyUp", "AnyDown")
        b:SetAttribute("type", "item")
        if b.kind == "bandage" then b:SetAttribute("unit", "player") end
        b.icon = D.Icon(b)
        b.icon:SetPoint("CENTER")
        b:SetScript("OnEnter", Tip)
        b:SetScript("OnLeave", GameTooltip_Hide)
        b:Hide()
        buttons[i] = b
    end
    -- The warning isn't part of the bar, so it can come and go in a fight.
    warn = CreateFrame("Frame", nil, UIParent)
    warn:SetFrameStrata("LOW")
    warn:EnableMouse(false)
    warn:SetAllPoints(UIParent)
    warn:SetAlpha(0)
    warn.text = warn:CreateFontString(nil, "OVERLAY")
    warn.text:SetPoint("BOTTOM", bar, "TOP", 0, 6)
    warn.edges = warn:CreateTexture(nil, "BACKGROUND")
    warn.edges:SetTexture("Interface\\FullScreenTextures\\LowHealth")
    warn.edges:SetBlendMode("ADD")
    warn.edges:SetAllPoints()
    CF.Layout.Register("hud.lowHealth", {
        frame = bar, label = "Low health", default = { "CENTER", "CENTER", 0, -110 }, place = true, fixedSize = true,
        active = function() return low.active end,
        preview = function(on) previewing = on; Refresh(); Paint() end,
    })
end

-- The game's own flash came up. It's also used when a full screen window is open in a fight.
local lastSound = -60
local function Flash()
    if not (low.active and low:Opt("sound")) or Dead() or GetTime() - lastSound < 8 then return end
    if GetUIPanel and GetUIPanel("fullscreen") then return end
    lastSound = GetTime()
    PlaySound(SOUNDKIT.RAID_WARNING, "Master")
end

local options = {
    { key = "below", label = "Low is below (%)", kind = "stepper", min = 5, max = 90, step = 5, big = 10, default = 35 },
    { key = "warning", label = "Show a warning", default = true },
    { key = "text", label = "Its text", kind = "text", width = 160, default = "Low health", when = function(f) return f:Opt("warning") end },
    { key = "percent", label = "Show how much is left", default = false, when = function(f) return f:Opt("warning") end },
    { key = "textSize", label = "Text size", kind = "stepper", min = 12, max = 60, step = 1, big = 4, default = 26, when = function(f) return f:Opt("warning") end },
    { key = "color", label = "Text color", kind = "color", default = { 1, 0.25, 0.2 }, when = function(f) return f:Opt("warning") end },
    { key = "edges", label = "Red edges on the screen", default = false },
    { key = "sound", label = "Sound", default = false,
        tip = "Plays with the game's own red flash, so always at 35% and only if that flash is on. The addon can't see your health itself." },
    { key = "stone", label = "Healthstone button", default = true },
    { key = "health", label = "Healing potion button", default = true },
    { key = "bandage", label = "Bandage button", default = false },
    { key = "out", label = "Show a button when you have none left", default = false },
    { key = "size", label = "Button size", kind = "stepper", min = 20, max = 80, step = 2, big = 8, default = 40 },
    { key = "idle", label = "Before you're low", kind = "choice", default = "FAINT",
        choices = { { "FAINT", "Buttons are faint" }, { "KEY", "Hidden, for keys only" } },
        tip = "Hidden buttons don't take clicks, even when they light up, since the game won't let that change in a fight. Use a key for them." },
    { key = "combat", label = "Buttons only in combat", default = true },
    { kind = "note", label = "What a button uses never changes during a fight. Keys: the game's key bindings, under AddOns." },
}
low = CF:NewFeature("hud", {
    key = "lowHealth", label = "Low health", page = "health", group = "Health",
    tip = "A warning when your health is low, and buttons for your healthstone and healing potion that light up with it.",
    options = options,
    events = {
        BAG_UPDATE_DELAYED = Soon, PLAYER_LEVEL_UP = Soon, PLAYER_ENTERING_WORLD = Soon, BAG_UPDATE_COOLDOWN = Update,
        PLAYER_DEAD = Paint, PLAYER_ALIVE = Paint, PLAYER_UNGHOST = Paint,
    },
    Enable = function(f)
        f.soon = nil
        if LowHealthFrame and not f.hooked then
            f.hooked = true
            LowHealthFrame:HookScript("OnShow", function() CF.Try("lowHealth", Flash) end)
        end
        CF.AfterCombat("hud.lowHealth", function()
            if not f.active then return end
            if not bar then MakeLow() end
            Style()
            Apply()
            watch:RegisterUnitEvent("UNIT_HEALTH", "player")
            watch:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
        end)
    end,
    Changed = function() Style(); Refresh() end,
    Disable = function()
        watch:UnregisterAllEvents()
        Paint()
        Refresh()
    end,
})
for _, k in ipairs(KINDS) do
    _G["BINDING_NAME_CLICK ConvrgeForeverLowHealth" .. k[1] .. ":LeftButton"] = "Low health: " .. k[2]:lower()
end

---------------------------------------------------------------------------
-- Camping: what's known
---------------------------------------------------------------------------
local BENEFITS, NEARBY, WELL_RESTED = 1229741, 1283391, 429959
local SITTING = { 1229739, 1289723 }                -- Welcoming Campfire: benefits when its minute is up
local FIRES = { [1307227] = true, [1307252] = true, [1307237] = true }     -- basic, journeyman, expert
local FIRE_TIME, BAG_ITEM, BAG_STACKS = 15 * 60, 211527, 3
-- { the hidden buff that is the bonus, the spell that builds the thing it's named after }
local BONUSES = {
    { 1230587, 1307259 }, { 1230172, 1307392 }, { 1230653, 1307234 }, { 1230124, 1307244 }, { 1230098, 1307245 },
    { 1229513, 1307251 }, { 1230164, 1307254 }, { 1229519, 1307229 }, { 1229718, 1307239 },
}

local camp = { bonuses = {} }       -- known (read at least once), ends, nearby, sitEnds, bonuses, wellEnds, wellStacks
local dirty = true

local function Aura(id) return C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID and C_UnitAuras.GetPlayerAuraBySpellID(id) end
local function Ends(aura) return aura and H.Number(aura.expirationTime) end

-- The bonuses in effect, as BONUSES entries: from their own buffs, else from the lines of
-- Camp Benefits' tooltip ("Mana Well: ...").
local function ReadBonuses(aura)
    wipe(camp.bonuses)
    if not aura then return end
    for _, b in ipairs(BONUSES) do if Aura(b[1]) then camp.bonuses[#camp.bonuses + 1] = b end end
    local get, id = C_TooltipInfo and C_TooltipInfo.GetUnitBuffByAuraInstanceID, H.Number(aura.auraInstanceID)
    if #camp.bonuses > 0 or not get or not id then return end
    local data, text = get("player", id), ""
    for _, line in ipairs(data and data.lines or {}) do text = text .. "\n" .. (Plain(line.leftText) or "") end
    for _, b in ipairs(BONUSES) do
        local name = Plain(C_Spell.GetSpellName(b[2]))
        if name and text:find(name .. ":", 1, true) then camp.bonuses[#camp.bonuses + 1] = b end
    end
end

-- In a fight nothing is read: the last known times simply run on.
local function ReadCamp()
    if not dirty or not CF.AurasReadable() then return end
    dirty = false
    local aura = Aura(BENEFITS)
    camp.known, camp.ends = true, Ends(aura)
    ReadBonuses(aura)
    camp.nearby = Aura(NEARBY) ~= nil
    camp.sitEnds = Ends(Aura(SITTING[1])) or Ends(Aura(SITTING[2]))
    local well = Aura(WELL_RESTED)
    camp.wellEnds, camp.wellStacks = Ends(well), well and H.Number(well.applications) or 0
end

local function Left(ends) return ends and math.max(0, ends - GetTime()) or 0 end

local campWatch = CreateFrame("Frame")
campWatch:SetScript("OnEvent", function() dirty = true end)
local function WatchCamp()
    dirty = true
    if CF:Feature("hud", "campfire").active or CF:Feature("hud", "campNearby").active then
        campWatch:RegisterUnitEvent("UNIT_AURA", "player")
        campWatch:RegisterEvent("PLAYER_REGEN_ENABLED")
        campWatch:RegisterEvent("PLAYER_ENTERING_WORLD")
        campWatch:RegisterEvent("PLAYER_DEAD")
    else
        campWatch:UnregisterAllEvents()
    end
end

---------------------------------------------------------------------------
-- Campfire
---------------------------------------------------------------------------
local fire, sleep, camping       -- the icon, the sleeping bag's secure button, the feature
local campPreview = false

local function Clock(s) return ("%d:%02d"):format(math.floor(s / 60), math.floor(s % 60)) end
local function Minutes(s) return s >= 90 and ("%dm"):format(math.floor(s / 60 + 0.5)) or ("%ds"):format(math.floor(s)) end

local function Sit()
    if InCombatLockdown() then return end
    if C_ChatInfo and C_ChatInfo.PerformEmote then C_ChatInfo.PerformEmote("SIT") elseif DoEmote then DoEmote("SIT") end
end

local function MakeFire()
    fire = CreateFrame("Button", nil, UIParent)
    fire:SetFrameStrata("MEDIUM")
    fire:SetSize(40, 40)
    fire:Hide()
    fire.icon = D.Icon(fire)
    fire.icon:SetPoint("CENTER")
    fire.icon:EnableMouse(false)
    fire.icon:SetIcon(SpellIcon(BENEFITS))
    fire.glow = fire:CreateTexture(nil, "BACKGROUND")
    fire.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    fire.glow:SetBlendMode("ADD")
    fire.glow:SetPoint("CENTER")
    fire.pulse = fire.glow:CreateAnimationGroup()
    fire.pulse:SetLooping("BOUNCE")
    local a = fire.pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(1); a:SetToAlpha(0.25); a:SetDuration(0.7)
    fire.text = fire:CreateFontString(nil, "OVERLAY")
    fire.text:SetPoint("TOP", fire, "BOTTOM", 0, -3)
    fire.small = {}
    for i, b in ipairs(BONUSES) do
        local s = D.Icon(fire)
        s:EnableMouse(false)
        s:SetPoint("BOTTOMLEFT", fire, "BOTTOMRIGHT", 4 + ((i - 1) % 5) * 20, i > 5 and 20 or 0)
        s:Style(18)
        s:SetIcon(SpellIcon(b[1]))
        s:Hide()
        fire.small[i] = s
    end
    fire:SetScript("OnClick", function() if camping:Opt("sit") then Sit() end end)
    fire:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        local left = Left(camp.ends)
        GameTooltip:SetText("Camp Benefits", 1, 1, 1)
        GameTooltip:AddLine(left > 0 and Clock(left) .. " left" or "You don't have them.", 0.7, 0.7, 0.7)
        for _, b in ipairs(camp.bonuses) do
            local name = Plain(C_Spell.GetSpellName(b[2]))
            if left > 0 and name then GameTooltip:AddLine(name, 0.4, 0.8, 1) end
        end
        if camping:Opt("sit") then GameTooltip:AddLine("Click to sit. A minute by the fire renews them.", 0.4, 0.8, 1, true) end
        GameTooltip:Show()
    end)
    fire:SetScript("OnLeave", GameTooltip_Hide)
end

-- The sleeping bag: secure, so all of this is out of combat, and it's never up in a fight.
local bagUp
local function ApplyBag()
    local f = camping
    local want = f.active and bagUp and true or false
    if not sleep then
        if not want and not (f.active and f:Opt("bag")) then return end
        sleep = CreateFrame("Button", "ConvrgeForeverSleepingBag", UIParent, "SecureActionButtonTemplate")
        sleep:RegisterForClicks("AnyUp", "AnyDown")
        sleep:SetAttribute("type", "item")
        sleep:SetAttribute("item", "item:" .. BAG_ITEM)
        sleep.icon = D.Icon(sleep)
        sleep.icon:SetPoint("CENTER")
        sleep.icon:EnableMouse(false)
        sleep.icon:SetIcon(Plain(C_Item.GetItemIconByID(BAG_ITEM)))
        sleep:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if GameTooltip.SetItemByID then GameTooltip:SetItemByID(BAG_ITEM) end
            GameTooltip:Show()
        end)
        sleep:SetScript("OnLeave", GameTooltip_Hide)
        sleep:Hide()
        CF.Layout.Register("hud.sleepingBag", {
            frame = sleep, label = "Sleeping bag", default = { "CENTER", "CENTER", -290, -60 }, place = true,
            active = function() return f.active and f:Opt("bag") end,
            preview = function(on) campPreview = on; CF.AfterCombat("hud.sleepingBag", ApplyBag) end,
        })
    end
    sleep:SetSize(f:Opt("size"), f:Opt("size"))
    sleep.icon:Style(f:Opt("size"))
    sleep.icon.count:SetText(camp.wellStacks and camp.wellStacks > 0 and tostring(camp.wellStacks) or "")
    if want and not campPreview then
        RegisterStateDriver(sleep, "visibility", "[combat] hide; show")
    else
        UnregisterStateDriver(sleep, "visibility")
        sleep:SetShown(campPreview and f.active and f:Opt("bag") or false)
    end
end

local function MaxLevel()
    local top = GetMaxLevelForPlayerExpansion and H.Number(GetMaxLevelForPlayerExpansion()) or 60
    return (H.Number(UnitLevel("player")) or 1) >= top
end

local function WantBag(f, here)
    if not (f:Opt("bag") and here and camp.known) or MaxLevel() or (H.Number(C_Item.GetItemCount(BAG_ITEM)) or 0) == 0 then return false end
    if C_Container.GetItemCooldown then
        local start, duration = C_Container.GetItemCooldown(BAG_ITEM)
        start, duration = H.Number(start), H.Number(duration)
        if start and duration and duration > 2 and start + duration > GetTime() then return false end
    end
    return (camp.wellStacks or 0) < BAG_STACKS or Left(camp.wellEnds) < 15 * 60
end

local function DrawCamp(f)
    ReadCamp()
    local here = H.Where(f)
    local left, sit = Left(camp.ends), Left(camp.sitEnds)
    local lowNow = left <= f:Opt("under") * 60
    local due = camp.known and lowNow and camp.nearby and not InCombatLockdown() or false       -- and a fire to do it at
    local burning = M.char.campfire and M.char.campfire - GetServerTime() or 0
    if burning <= 0 then M.char.campfire = nil end

    -- Unknown isn't missing: before the first look nothing shows.
    local when, show = f:Opt("show"), false
    if campPreview then show = true
    elseif camp.known and here then
        show = sit > 0 or due or when == "ALWAYS" or (when == "LOW" and left > 0 and lowNow)
            or (f:Opt("fire") and burning > 0 and camp.nearby)
    end
    fire:SetShown(show)
    if show then
        fire.icon.count:SetText(left > 0 and Minutes(left) or "")
        fire.icon.tex:SetDesaturated(left <= 0 and not campPreview)
        local text
        if sit > 0 then text = "Sit " .. Clock(sit)
        elseif due then text = "Sit by the fire"
        elseif f:Opt("fire") and burning > 0 and camp.nearby then text = "Your fire " .. Clock(burning)
        elseif campPreview then text = "Campfire" end
        fire.text:SetText(text or "")
        local glow = due and sit <= 0 and f:Opt("glow")
        fire.glow:SetShown(glow)
        if glow and not fire.pulse:IsPlaying() then fire.pulse:Play() elseif not glow then fire.pulse:Stop() end
        local n = f:Opt("bonuses") and left > 0 and #camp.bonuses or 0
        for i, s in ipairs(fire.small) do
            if i <= n then s:SetIcon(SpellIcon(camp.bonuses[i][1])) end
            s:SetShown(i <= n)
        end
    end
    -- Once each time it's due, not every second.
    if due and not f.wasDue and here and sit <= 0 and f:Opt("sound") then PlaySound(SOUNDKIT.READY_CHECK, "Master") end
    f.wasDue = due

    local up = WantBag(f, here)
    if up ~= bagUp then bagUp = up; CF.AfterCombat("hud.sleepingBag", ApplyBag) end
end

local function StyleFire(f)
    if not fire then return end
    local size = f:Opt("size")
    fire:SetSize(size, size)
    fire.icon:Style(size)
    fire.glow:SetSize(size * 1.7, size * 1.7)
    fire:EnableMouse(true)
    D.SetFont(fire.text, D.Look(), 13, "OUTLINE")
    fire.text:SetTextColor(1, 0.85, 0.5)
end

options = {
    { key = "show", label = "Show it", kind = "choice", default = "LOW",
        choices = { { "LOW", "When they run low" }, { "NEAR", "Only at a campfire" }, { "ALWAYS", "Always" } } },
    { key = "under", label = "Low is under (minutes)", kind = "stepper", min = 1, max = 60, step = 1, big = 5, default = 15 },
    { key = "sit", label = "Click it to sit down", default = true },
    { key = "glow", label = "Glow when there's a fire near and they need renewing", default = true },
    { key = "sound", label = "Sound when they need renewing", default = false },
    { key = "bonuses", label = "Icons for the bonuses you have", default = true, tip = "Such as the mana well's or the camp chair's: the game keeps these buffs out of sight." },
    { key = "fire", label = "How long your own fire still burns", default = true, tip = "Only for one you built yourself, while you're near it." },
    { key = "bag", label = "Remind you of the Cozy Sleeping Bag", default = false,
        tip = "A button for it when it's in your bags and ready, below the highest level, while Well-Rested isn't at three yet or is nearly over." },
    { key = "size", label = "Size", kind = "stepper", min = 20, max = 80, step = 2, big = 8, default = 40 },
}
camping = CF:NewFeature("hud", {
    key = "campfire", label = "Campfire", page = "health", group = "Camping",
    tip = "How long your Camp Benefits last, the minute you sit for them, and a nudge when they're nearly over and there's a fire to renew them at. "
        .. "In a fight it only counts on from what it saw before.",
    options = H.WhereOptions(options),
    events = {
        UNIT_SPELLCAST_SUCCEEDED = function(f, unit, _, spell)
            if Plain(unit) == "player" and FIRES[Plain(spell) or 0] then
                M.char.campfire = GetServerTime() + FIRE_TIME
                DrawCamp(f)
            end
        end,
    },
    Enable = function(f)
        if not fire then
            MakeFire()
            CF.Layout.Register("hud.campfire", {
                frame = fire, label = "Campfire", default = { "CENTER", "CENTER", -340, -60 }, place = true,
                active = function() return f.active end,
                preview = function(on) campPreview = on; DrawCamp(f) end,
            })
        end
        f.wasDue, bagUp = nil, nil
        WatchCamp()
        StyleFire(f)
        DrawCamp(f)
        f:Every(1, DrawCamp)
    end,
    Changed = function(f)
        StyleFire(f)
        DrawCamp(f)
        CF.AfterCombat("hud.sleepingBag", ApplyBag)
    end,
    Disable = function()
        WatchCamp()
        fire:Hide()
        bagUp = nil
        CF.AfterCombat("hud.sleepingBag", ApplyBag)
    end,
})

---------------------------------------------------------------------------
-- Camp nearby
---------------------------------------------------------------------------
CF:NewFeature("hud", {
    key = "campNearby", label = "Camp nearby", page = "health", group = "Camping",
    tip = "Tells you when there's a campfire within 100 yards and your Camp Benefits are missing or low.",
    options = {
        { key = "under", label = "Only when they last less than (minutes)", kind = "stepper", min = 1, max = 60, step = 1, big = 5, default = 15 },
        { key = "seconds", label = "Shown for (seconds)", kind = "stepper", min = 2, max = 20, step = 1, big = 5, default = 5 },
        { key = "sound", label = "Sound", default = false },
    },
    Enable = function(f)
        f.near, f.told = nil, nil
        WatchCamp()
        f:Every(1, function()
            ReadCamp()
            if not camp.known then return end
            local came = camp.nearby and not f.near
            f.near = camp.nearby
            -- Walking along the edge of its reach shouldn't say it again and again.
            if not came or Left(camp.sitEnds) > 0 or Left(camp.ends) > f:Opt("under") * 60 or f.told and GetTime() - f.told < 60 then return end
            f.told = GetTime()
            CF.Alerts.Show({
                key = "campNearby", text = "There's a campfire nearby", icon = SpellIcon(NEARBY), color = { 1, 0.85, 0.5 },
                seconds = f:Opt("seconds"), sound = f:Opt("sound") and SOUNDKIT.READY_CHECK or nil,
            })
        end)
    end,
    Disable = function() WatchCamp(); CF.Alerts.Hide("campNearby") end,
})

W.OnSkinChanged(function()
    if low.db then Style() end
    if camping.db then StyleFire(camping) end
end)
