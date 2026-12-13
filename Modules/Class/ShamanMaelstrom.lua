-- Shaman: Maelstrom Weapon proc overlay.
--
-- When Maelstrom Weapon (aura 408505) reaches the set number of stacks (5 by
-- default, an instant Lightning Bolt), two arcs of lightning frame your
-- character on the left and right, like the game's own spell alerts
-- ("SpellActivationOverlay"). The art is the client's own
-- textures/spellactivationoverlays/maelstrom_weapon.blp (file data ID 450927),
-- the same picture the right side mirrors, so the addon ships no images.
--
-- Reading the stacks: C_UnitAuras.GetPlayerAuraBySpellID. On this client auras
-- can be secret while combat (or encounter, PvP) addon restrictions are on;
-- that call then returns nothing instead of a secret. So:
--   * aura readable           -> its applications decide
--   * nothing, not restricted -> no stacks
--   * nothing, restricted     -> unknown: the overlay follows the game's own
--     SPELL_ACTIVATION_OVERLAY_SHOW/HIDE for 408505 if the client sends one,
--     and stays hidden otherwise (never a false alert)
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
        spread = 210,       -- pixels between the two arcs' inner edges
        y = 0,              -- up/down from the middle of the screen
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
-- The overlay
---------------------------------------------------------------------------
local frame = CreateFrame("Frame", "ConvrgeMaelstromOverlay", UIParent)
frame:SetFrameStrata("BACKGROUND")
frame:SetPoint("CENTER")
frame:SetSize(LONG, LONG)
frame:EnableMouse(false)
frame:Hide()

local left = frame:CreateTexture(nil, "ARTWORK")
local right = frame:CreateTexture(nil, "ARTWORK")
local artOK = left:SetTexture(ART) ~= false
right:SetTexture(ART)
left:SetTexCoord(0, 1, 0, 1)
right:SetTexCoord(1, 0, 0, 1)   -- mirrored, as Blizzard does for the right side

local fadeIn = frame:CreateAnimationGroup()
do
    local a = fadeIn:CreateAnimation("Alpha")
    a:SetFromAlpha(0)
    a:SetToAlpha(1)
    a:SetDuration(0.2)
end

local fadeOut = frame:CreateAnimationGroup()
do
    local a = fadeOut:CreateAnimation("Alpha")
    a:SetFromAlpha(1)
    a:SetToAlpha(0)
    a:SetDuration(0.15)
    fadeOut:SetScript("OnFinished", function() frame:Hide() end)
end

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
    local w, h = SHORT * s, LONG * s
    local half = db.spread / 2
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, db.y)
    frame:SetSize(db.spread + 2 * w, h)
    left:ClearAllPoints()
    left:SetSize(w, h)
    left:SetPoint("RIGHT", frame, "CENTER", -half, 0)
    right:ClearAllPoints()
    right:SetSize(w, h)
    right:SetPoint("LEFT", frame, "CENTER", half, 0)
    local t = db.tint
    for _, tex in ipairs({ left, right }) do
        tex:SetVertexColor(t[1], t[2], t[3])
        tex:SetAlpha(db.alpha / 100)
    end
    if frame:IsShown() and not fadeOut:IsPlaying() then
        if db.pulse then pulse:Play() else pulse:Stop() end
    end
end

local showing = false
local function SetShowing(on)
    if on == showing then return end
    showing = on
    if on then
        fadeOut:Stop()
        frame:SetAlpha(1)
        frame:Show()
        fadeIn:Play()
        if db.pulse then pulse:Play() end
        if db.sound and not preview then
            PlaySound(SOUNDKIT and SOUNDKIT.UI_POWER_AURA_GENERIC or 23287, "SFX")
        end
    else
        fadeIn:Stop()
        pulse:Stop()
        fadeOut:Play()
    end
end

-- What the page shows about the last read.
local last = { status = "unknown", stacks = nil, source = nil }

local function Update()
    if not db then return end
    local status, n = Read()
    last.status, last.stacks = status, n
    local want
    if status == "ok" then
        want, last.source = n >= db.stacks, "aura"
    else
        want, last.source = blizzard, blizzard and "blizzard" or nil
    end
    SetShowing(preview or (db.show and want))
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
function F:OnLogin()
    db = self.db
    if type(db.tint) ~= "table" then db.tint = { 1, 1, 1 } end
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
    Update()
end

local function SetPreview(v)
    preview = v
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
        CF.Print(format("Maelstrom Weapon (%d): %s. Aura secrecy: %s. Art: %s. Game alert seen: %s.",
            SPELL, now, secrecy, artOK and "loaded" or "missing", blizzard and "yes" or "no"))
    elseif msg == "reset" then
        local d = F.defaults
        db.size, db.spread, db.y, db.alpha = d.size, d.spread, d.y, d.alpha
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
    Add(W.Check(p, "Lightning around your character at full Maelstrom Weapon", function() return db.show end,
        function(v) db.show = v end,
        "Two arcs of lightning on either side of your character, like the game's spell alerts.", restyle), 0, -24)
    Add(W.Check(p, "Pulse", function() return db.pulse end, function(v) db.pulse = v end, nil, restyle), 0, -48)
    Add(W.Check(p, "Sound when it appears", function() return db.sound end,
        function(v) db.sound = v end, nil, restyle), 0, -72)
    Add(W.Stepper(p, "Stacks", 1, 10, 1, 1, function() return db.stacks end,
        function(v) db.stacks = v end, restyle), 0, -102)
    Add(W.Stepper(p, "Size %", 50, 200, 5, 25, function() return db.size end,
        function(v) db.size = v end, restyle), 0, -128)
    Add(W.Stepper(p, "Spread", 0, 800, 10, 50, function() return db.spread end,
        function(v) db.spread = v end, restyle), 0, -154)
    Add(W.Stepper(p, "Height", -400, 400, 10, 50, function() return db.y end,
        function(v) db.y = v end, restyle), 0, -180)
    Add(W.Stepper(p, "Opacity %", 10, 100, 5, 25, function() return db.alpha end,
        function(v) db.alpha = v end, restyle), 0, -206)
    Add(W.Swatch(p, "Tint", function() return db.tint[1], db.tint[2], db.tint[3] end,
        function(r, g, b) db.tint = { r, g, b } end, restyle), 0, -234)

    p.preview = W.Button(p, "Preview", 110, 24, function()
        SetPreview(not preview)
        CF.RefreshCurrent()
    end)
    p.preview:SetPoint("TOPLEFT", 0, -266)
    local reset = W.Button(p, "Reset look", 110, 24, function() F:slash("reset") end)
    reset:SetPoint("LEFT", p.preview, "RIGHT", 8, 0)

    W.Header(p, "Right now"):SetPoint("TOPLEFT", 0, -306)
    p.now = W.Text(p, 12)
    p.now:SetPoint("TOPLEFT", 0, -330)
    p.now:SetPoint("TOPRIGHT", -10, -330)
    p.secrecy = W.Text(p, 12)
    p.secrecy:SetPoint("TOPLEFT", 0, -350)
    p.secrecy:SetPoint("TOPRIGHT", -10, -350)

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 378, nil, 10)
    p.note:SetText("The art is the game's own Maelstrom Weapon spell alert, so nothing extra is installed. "
        .. "Spread is the gap left for your character; raise Height if your camera puts your character "
        .. "above or below the middle of the screen. In combat the game may hide your buffs from addons. "
        .. "If it hides this one, the alert can only follow the game's own spell alert for it, and stays "
        .. "hidden when there isn't one; \"Right now\" above says which applies. "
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
    p.secrecy:SetText(C(GREY, "In combat: ") .. C(scol, secrecy)
        .. (artOK and "" or C(RED, "   (the overlay art didn't load on this client)")))
end

CF.Class.Add("SHAMAN", F)
