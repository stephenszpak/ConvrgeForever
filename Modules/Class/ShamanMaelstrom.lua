-- Shaman: Maelstrom Weapon proc overlay.
--
-- When Maelstrom Weapon (aura 408505) reaches the set number of stacks (5 by
-- default, an instant Lightning Bolt), a crown of lightning shows above your
-- character, like the game's own spell alerts ("SpellActivationOverlay"). The
-- art is the client's own textures/spellactivationoverlays/maelstrom_weapon.blp
-- (file data ID 450927, 256x128, drawn for the top position), so the addon
-- ships no images.
--
-- Reading the stacks: C_UnitAuras.GetPlayerAuraBySpellID. On this client auras
-- can be secret while combat (or encounter, PvP) addon restrictions are on;
-- that call then returns nothing instead of a secret. So:
--   * aura readable           -> its applications decide
--   * nothing, not restricted -> no stacks
--   * nothing, restricted     -> the Cooldown Manager's item for Maelstrom
--     Weapon, if the player tracks it there (see "In combat" below); else the
--     game's own SPELL_ACTIVATION_OVERLAY_SHOW/HIDE for 408505 if the client
--     sends one; else hidden (never a false alert)
-- Whether the aura is secret in combat is per spell (C_Secrets), so
-- "/cf class maelstrom status" prints what the game says about 408505.

local _, CF = ...
local W = CF.W
local C, GREEN, YELLOW, RED, GREY = W.C, W.GREEN, W.YELLOW, W.RED, W.GREY

local IsSecret = issecretvalue or function() return false end
local format = string.format

local SPELL = 408505            -- Maelstrom Weapon, the stacking buff (WoW Forever)
local ART = 450927              -- textures/spellactivationoverlays/maelstrom_weapon.blp
local LONG, SHORT = 256 * 0.8, 128 * 0.8   -- Blizzard's overlay sizes (SpellActivationOverlay.lua)

local F = {
    key = "maelstrom",
    label = "Maelstrom",
    summary = "Maelstrom Weapon alert",
    live = true,
    defaults = {
        show = true,
        stacks = 5,         -- show at this many stacks or more
        size = 100,         -- percent of Blizzard's overlay size
        top = 155,          -- the art's center, above the middle of the screen (Blizzard's top spot)
        alpha = 85,         -- percent
        tint = { 1, 1, 1 },
        pulse = true,
        sound = true,
    },
}

local db
local preview = false

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function SpellName()
    local get = C_Spell and C_Spell.GetSpellName
    local name = get and get(SPELL)
    if name == nil or IsSecret(name) then return "Maelstrom Weapon" end
    return name
end

-- true when an addon restriction is on (or about to be): auras may be hidden then.
local function Restricted()
    local RA = C_RestrictedActions
    if RA and RA.GetAddOnRestrictionState and Enum.AddOnRestrictionType then
        local inactive = Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive or 0
        for _, t in pairs(Enum.AddOnRestrictionType) do
            if t ~= Enum.AddOnRestrictionType.Chat then
                local ok, state = pcall(RA.GetAddOnRestrictionState, t)
                if ok and state ~= inactive then return true end
            end
        end
        return false
    end
    return InCombatLockdown()
end

-- What the game says about this aura's secrecy: "never", "always", "context" or nil (unknown).
local function Secrecy()
    local S = C_Secrets
    if not (S and S.GetSpellAuraSecrecy and Enum.SecrecyLevel) then return nil end
    local ok, level = pcall(S.GetSpellAuraSecrecy, SPELL)
    if not ok or level == nil or IsSecret(level) then return nil end
    if level == Enum.SecrecyLevel.NeverSecret then return "never" end
    if level == Enum.SecrecyLevel.AlwaysSecret then return "always" end
    return "context"
end

-- Could the aura be hidden from us right now?
local function MayBeHidden()
    local S = C_Secrets
    if S and S.ShouldSpellAuraBeSecret then
        local ok, v = pcall(S.ShouldSpellAuraBeSecret, SPELL)
        if ok and v ~= nil and not IsSecret(v) then return v end
    end
    local s = Secrecy()
    if s == "never" then return false end
    if s == "always" then return true end
    return Restricted()
end

local function Stacks(a)
    if a == nil or IsSecret(a) then return nil end
    local n = a.applications
    if n == nil or IsSecret(n) then return nil end
    return math.max(n, 1)   -- a single application can read as 0
end

-- "ok", stacks | "unknown"
local function Read()
    local UA = C_UnitAuras
    if not UA then return "unknown" end
    local found = false
    if UA.GetPlayerAuraBySpellID then
        local ok, a = pcall(UA.GetPlayerAuraBySpellID, SPELL)
        if not ok then return "unknown" end
        if a ~= nil then
            local n = Stacks(a)
            if n then return "ok", n end
            found = true
        end
    end
    if not found and UA.GetAuraDataBySpellName then
        -- In case Forever uses another ID for the same buff (a rank, a rune).
        local ok, a = pcall(UA.GetAuraDataBySpellName, "player", SpellName(), "HELPFUL")
        if ok and a ~= nil then
            local n = Stacks(a)
            if n then return "ok", n end
            found = true
        end
    end
    if found or MayBeHidden() then return "unknown" end
    return "ok", 0
end

-- The game's own spell alert for Maelstrom Weapon, if the client sends one.
local blizzard = false

---------------------------------------------------------------------------
-- In combat: the Cooldown Manager
--
-- Blizzard's Cooldown Manager reads auras with its own untainted code, so its
-- tracked-buff items keep the aura (secret fields and all) while ours can't
-- see it. An item tracking Maelstrom Weapon holds it in item.auraDataCached.
-- We can't compare a secret stack count, but a StatusBar takes one
-- (SetValue is AllowedWhenTainted): with min = stacks - 1 and max = stacks
-- the bar is empty below the threshold and full at it, and the bar's fill IS
-- the art. So the overlay shows at 5 stacks without us ever knowing it.
-- Needs Maelstrom Weapon in the Cooldown Manager's Tracked Buffs or Tracked
-- Bars (the icon can be anywhere; it doesn't have to be visible to you).
---------------------------------------------------------------------------
local VIEWERS = { "BuffIconCooldownViewer", "BuffBarCooldownViewer" }

local function Plain(v) return v ~= nil and not IsSecret(v) end

local function IsOurs(item)
    local ok, info = pcall(function() return item.GetCooldownInfo and item:GetCooldownInfo() end)
    if not ok or type(info) ~= "table" or IsSecret(info) then return false end
    local name = SpellName()
    local getName = C_Spell and C_Spell.GetSpellName
    local function Match(id)
        if not Plain(id) then return false end
        if id == SPELL then return true end
        local n = getName and getName(id)
        return Plain(n) and n == name
    end
    if Match(info.spellID) or Match(info.overrideSpellID) or Match(info.overrideTooltipSpellID) then return true end
    if type(info.linkedSpellIDs) == "table" and not IsSecret(info.linkedSpellIDs) then
        for _, id in ipairs(info.linkedSpellIDs) do
            if Match(id) then return true end
        end
    end
    return false
end

local cdmItem, cdmScanAt = nil, 0
local function FindItem()
    if cdmItem and IsOurs(cdmItem) then return cdmItem end
    cdmItem = nil
    local now = GetTime()
    if now < cdmScanAt then return nil end
    cdmScanAt = now + 1
    for _, name in ipairs(VIEWERS) do
        local v = _G[name]
        if v then
            local items = {}
            if v.itemFramePool and v.itemFramePool.EnumerateActive then
                for item in v.itemFramePool:EnumerateActive() do items[#items + 1] = item end
            elseif v.GetItemFrames then
                local ok, list = pcall(v.GetItemFrames, v)
                if ok and type(list) == "table" then items = list end
            end
            for _, item in ipairs(items) do
                if IsOurs(item) then
                    cdmItem = item
                    return item
                end
            end
        end
    end
    return nil
end

-- The stack count as the Cooldown Manager has it (may be secret), 0 when the
-- buff is off, or nil when no Cooldown Manager item tracks Maelstrom Weapon.
local function CDMStacks()
    local item = FindItem()
    if not item then return nil end
    local a = item.auraDataCached
    if a == nil then return 0 end
    if IsSecret(a) or type(a) ~= "table" then return nil end
    return a.applications
end

---------------------------------------------------------------------------
-- The overlay: a StatusBar whose fill is the art (see above).
---------------------------------------------------------------------------
local frame = CreateFrame("Frame", "ConvrgeMaelstromOverlay", UIParent)
frame:SetFrameStrata("BACKGROUND")
frame:SetPoint("CENTER")
frame:SetSize(LONG, SHORT)
frame:EnableMouse(false)
frame:Hide()

local bar = CreateFrame("StatusBar", nil, frame)
bar:SetAllPoints()
bar:EnableMouse(false)
bar:SetStatusBarTexture(ART)
bar:SetMinMaxValues(4, 5)
bar:SetValue(0)
local art = bar:GetStatusBarTexture()

local probe = frame:CreateTexture()   -- only to tell whether the client has the art
local artOK = probe:SetTexture(ART) ~= false
probe:Hide()

local pulse = frame:CreateAnimationGroup()
pulse:SetLooping("REPEAT")
do
    local up = pulse:CreateAnimation("Scale")
    up:SetScaleFrom(1, 1)
    up:SetScaleTo(1.08, 1.08)
    up:SetDuration(0.5)
    up:SetSmoothing("IN_OUT")
    up:SetOrder(1)
    local down = pulse:CreateAnimation("Scale")
    down:SetScaleFrom(1.08, 1.08)
    down:SetScaleTo(1, 1)
    down:SetDuration(0.5)
    down:SetSmoothing("IN_OUT")
    down:SetOrder(2)
end

local function Style()
    if not db then return end
    local s = db.size / 100
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, db.top)
    frame:SetSize(LONG * s, SHORT * s)
    bar:SetMinMaxValues(db.stacks - 1, db.stacks)
    if art then
        local t = db.tint
        art:SetVertexColor(t[1], t[2], t[3])
        art:SetAlpha(db.alpha / 100)
    end
    frame:SetShown(db.show or preview)
    if db.pulse and frame:IsShown() then pulse:Play() else pulse:Stop() end
end

local function SetBar(v)
    if not pcall(bar.SetValue, bar, v) then bar:SetValue(0) end
end

-- What the page shows about the last read.
local last = { status = "unknown", stacks = nil, source = nil }
local wasOn = false

local function Update()
    if not db then return end
    local status, n = Read()
    last.status, last.stacks, last.source = status, n, nil
    if not (db.show or preview) then
        if frame:IsShown() then frame:Hide(); pulse:Stop() end
        wasOn = false
        return
    end
    if not frame:IsShown() then
        frame:Show()
        if db.pulse then pulse:Play() end
    end
    if preview then
        SetBar(db.stacks)
        return
    end
    if status == "ok" then
        last.source = "aura"
        SetBar(n)
        local on = n >= db.stacks
        if on and not wasOn and db.sound then
            PlaySound(SOUNDKIT and SOUNDKIT.UI_POWER_AURA_GENERIC or 23287, "SFX")
        end
        wasOn = on
        return
    end
    wasOn = false
    local c = CDMStacks()
    if c ~= nil then
        last.source = "cdm"
        SetBar(c)
    elseif blizzard then
        last.source = "blizzard"
        SetBar(db.stacks)
    else
        SetBar(0)
    end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
function F:OnLogin()
    db = self.db
    if type(db.tint) ~= "table" then db.tint = { 1, 1, 1 } end
    db.spread, db.y = nil, nil   -- from the first version, which framed the character left and right
    Style()

    local ev = CreateFrame("Frame")
    local function Try(event) pcall(ev.RegisterEvent, ev, event) end
    ev:RegisterUnitEvent("UNIT_AURA", "player")
    Try("PLAYER_ENTERING_WORLD")
    Try("PLAYER_REGEN_ENABLED")
    Try("PLAYER_REGEN_DISABLED")
    Try("ADDON_RESTRICTION_STATE_CHANGED")
    Try("SPELL_ACTIVATION_OVERLAY_SHOW")
    Try("SPELL_ACTIVATION_OVERLAY_HIDE")
    ev:SetScript("OnEvent", function(_, event, spellID)
        if event == "SPELL_ACTIVATION_OVERLAY_SHOW" then
            if spellID ~= nil and not IsSecret(spellID) and spellID == SPELL then blizzard = true end
        elseif event == "SPELL_ACTIVATION_OVERLAY_HIDE" then
            if spellID == nil then
                blizzard = false
            elseif not IsSecret(spellID) and spellID == SPELL then
                blizzard = false
            end
        elseif event == "PLAYER_ENTERING_WORLD" then
            blizzard = false
        end
        Update()
    end)
    W.OnSkinChanged(Style)
    -- The Cooldown Manager handles UNIT_AURA on its own, possibly after us, so
    -- while auras are hidden we also look again a few times a second.
    local elapsed = 0
    ev:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 0.1 then return end
        elapsed = 0
        if last.status ~= "ok" or preview then Update() end
    end)
    Update()
end

local function SetPreview(v)
    preview = v
    Style()
    Update()
end

local function StatusText()
    local s = Secrecy()
    local secrecy = (s == "never" and "never hidden from addons")
        or (s == "always" and "always hidden from addons")
        or (s == "context" and "hidden from addons in combat, encounters and PvP")
        or "unknown"
    local now
    if last.status == "ok" then
        now = format("%d stack%s", last.stacks, last.stacks == 1 and "" or "s")
    elseif last.source == "cdm" then
        now = "hidden from addons; following the Cooldown Manager"
    elseif blizzard then
        now = "hidden, but the game's own alert is up"
    else
        now = "can't be read right now"
    end
    return now, secrecy
end

function F:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "preview" or msg == "test" then
        SetPreview(not preview)
        CF.Print(preview and "Maelstrom overlay preview on." or "Maelstrom overlay preview off.")
    elseif msg == "status" then
        Update()
        local now, secrecy = StatusText()
        CF.Print(format("Maelstrom Weapon (%d): %s. Aura secrecy: %s. Art: %s. Cooldown Manager item: %s. Game alert seen: %s.",
            SPELL, now, secrecy, artOK and "loaded" or "missing", FindItem() and "found" or "not found",
            blizzard and "yes" or "no"))
    elseif msg == "reset" then
        local d = F.defaults
        db.size, db.top, db.alpha = d.size, d.top, d.alpha
        db.tint = { 1, 1, 1 }
        Style()
        CF.RefreshCurrent()
    else
        CF.Open("class", "maelstrom")
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
function F.build(p)
    local function restyle() Style(); Update(); CF.RefreshCurrent() end
    p.items = {}
    local function Add(w, x, y) w:SetPoint("TOPLEFT", x, y); p.items[#p.items + 1] = w; return w end

    W.Header(p, "Maelstrom Weapon alert"):SetPoint("TOPLEFT", 0, 0)
    Add(W.Check(p, "Lightning above your character at full Maelstrom Weapon", function() return db.show end,
        function(v) db.show = v end,
        "A crown of lightning above your character, like the game's spell alerts.", restyle), 0, -24)
    Add(W.Check(p, "Pulse", function() return db.pulse end, function(v) db.pulse = v end, nil, restyle), 0, -48)
    Add(W.Check(p, "Sound when it appears", function() return db.sound end,
        function(v) db.sound = v end, nil, restyle), 0, -72)
    Add(W.Stepper(p, "Stacks", 1, 10, 1, 1, function() return db.stacks end,
        function(v) db.stacks = v end, restyle), 0, -102)
    Add(W.Stepper(p, "Size %", 50, 200, 5, 25, function() return db.size end,
        function(v) db.size = v end, restyle), 0, -128)
    Add(W.Stepper(p, "Height", -400, 600, 5, 50, function() return db.top end,
        function(v) db.top = v end, restyle), 0, -154)
    Add(W.Stepper(p, "Opacity %", 10, 100, 5, 25, function() return db.alpha end,
        function(v) db.alpha = v end, restyle), 0, -180)
    Add(W.Swatch(p, "Tint", function() return db.tint[1], db.tint[2], db.tint[3] end,
        function(r, g, b) db.tint = { r, g, b } end, restyle), 0, -208)

    p.preview = W.Button(p, "Preview", 110, 24, function()
        SetPreview(not preview)
        CF.RefreshCurrent()
    end)
    p.preview:SetPoint("TOPLEFT", 0, -240)
    local reset = W.Button(p, "Reset look", 110, 24, function() F:slash("reset") end)
    reset:SetPoint("LEFT", p.preview, "RIGHT", 8, 0)
    local cdm = W.Button(p, "Cooldown Manager", 140, 24, function()
        local s = _G.CooldownViewerSettings
        if not (s and s.TogglePanel and pcall(s.TogglePanel, s)) then
            CF.Print("Couldn't open the Cooldown Manager. Try Edit Mode, or Options > Gameplay.")
        end
    end)
    cdm:SetPoint("LEFT", reset, "RIGHT", 8, 0)
    W.Tooltip(cdm, "Put Maelstrom Weapon under Tracked Buffs or Tracked Bars so the alert works in combat.")

    W.Header(p, "Right now"):SetPoint("TOPLEFT", 0, -280)
    p.now = W.Text(p, 12)
    p.now:SetPoint("TOPLEFT", 0, -304)
    p.now:SetPoint("TOPRIGHT", -10, -304)
    p.secrecy = W.Text(p, 12)
    p.secrecy:SetPoint("TOPLEFT", 0, -324)
    p.secrecy:SetPoint("TOPRIGHT", -10, -324)
    p.cdm = W.Text(p, 12)
    p.cdm:SetPoint("TOPLEFT", 0, -344)
    p.cdm:SetPoint("TOPRIGHT", -10, -344)

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 372, nil, 10)
    p.note:SetText("The art is the game's own Maelstrom Weapon spell alert, so nothing extra is installed. "
        .. "Height is how far above the middle of the screen it sits; change it if your camera puts your "
        .. "character higher or lower. In combat the game hides your buffs from addons, but not from its own "
        .. "Cooldown Manager: open it (the button above) and put Maelstrom Weapon under Tracked Buffs or "
        .. "Tracked Bars, and the alert follows it in combat too. Its icon can be anywhere. In combat the "
        .. "sound can't play, because the addon never learns the stack count, only the game draws it. "
        .. "/cf class maelstrom preview | status | reset")
end

function F.refresh(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    p.preview.text:SetText(preview and "Stop preview" or "Preview")
    Update()
    local now, secrecy = StatusText()
    local col = (last.status == "ok" and last.stacks >= db.stacks and GREEN)
        or (last.status == "ok" and "ffffff") or (blizzard and YELLOW) or GREY
    p.now:SetText(C(GREY, "Maelstrom Weapon: ") .. C(col, now))
    local scol = (secrecy:find("^never") and GREEN) or (secrecy:find("^unknown") and GREY)
        or (secrecy:find("^always") and RED) or YELLOW
    p.secrecy:SetText(C(GREY, "Game says: ") .. C(scol, secrecy)
        .. (artOK and "" or C(RED, "   (the overlay art didn't load on this client)")))
    local found = FindItem()
    p.cdm:SetText(C(GREY, "In combat: ") .. (found and C(GREEN, "works, through the Cooldown Manager")
        or (secrecy:find("^never") and C(GREEN, "works"))
        or C(YELLOW, "add Maelstrom Weapon to the Cooldown Manager's Tracked Buffs (see below)")))
end

CF.Class.Add("SHAMAN", F)
