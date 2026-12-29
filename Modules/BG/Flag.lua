-- PvP & BG Timers: the World PvP page and the PvP flag button.
--
-- The button says whether you're flagged and how long until that drops, and a click is the game's own /pvp.
-- Switching PvP is protected, so the button is a secure one with that macro: it shows, hides and changes size only
-- out of combat. What you see is a plain frame in the same place, which can follow your flag at any time.
--
--   CF.BG.PlaceKind()    "world", "battleground" (arenas too) or "instance"

local _, CF = ...
local BG = CF.BG
local W, D, Plain = CF.W, CF.Display, CF.Plain
local M = CF.modules.bg

M.pages[#M.pages + 1] = CF.FeaturePage("bg", { key = "world", label = "World PvP" })

local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end

function BG.PlaceKind()
    local inside, kind = IsInInstance()
    kind = Plain(kind)
    if not Plain(inside) and (kind == nil or kind == "none") then return "world" end
    return (kind == "pvp" or kind == "arena") and "battleground" or "instance"
end

local KEY = "bg.pvpFlag"
local BANNER = { Horde = 132485, Alliance = 132486 }
local LONGEST = 300          -- seconds; the game answers with more than that when nothing is counting down
local RED, GOLD, GREY = { 0.9, 0.2, 0.15 }, W.GOLD or { 1, 0.8, 0.2 }, { 0.35, 0.35, 0.35 }

---------------------------------------------------------------------------
-- Your flag
---------------------------------------------------------------------------
-- on: true, false or nil when the game won't say; till: when it drops, if that's counting down;
-- wanted: did you switch it on yourself
local state = {}
local function Read()
    state.on, state.ffa = Ask(UnitIsPVP, "player"), Ask(UnitIsPVPFreeForAll, "player") or false
    if state.on ~= nil or state.ffa then state.on = (state.on or state.ffa) and true or false end
    state.wanted = Ask(GetPVPDesired)
    state.till = nil
    local ms = state.on and Ask(IsPVPTimerRunning) and Ask(GetPVPTimer)
    if type(ms) == "number" and ms > 0 and ms <= LONGEST * 1000 then state.till = GetTime() + ms / 1000 end
end

local function Clock(seconds)
    seconds = math.max(0, math.ceil(seconds))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

---------------------------------------------------------------------------
-- What you see: also the preview's
---------------------------------------------------------------------------
local TEXT = 16
local function Size(f) return f:Opt("size"), f:Opt("size") + (f:Opt("text") and TEXT or 0) end

local function MakeFace(f, parent)
    local face = CreateFrame("Frame", nil, parent)
    face.icon = D.Icon(face)
    face.icon:SetPoint("TOP")
    face.text = face:CreateFontString(nil, "OVERLAY")
    face.text:SetPoint("TOP", face.icon, "BOTTOM", 0, -2)
    face.text:SetShadowOffset(1, -1)
    face.text:SetShadowColor(0, 0, 0, 1)
    function face:Style()
        self:SetSize(Size(f))
        D.SetFont(self.text, D.Look(), 12, "OUTLINE")
        self.text:SetShown(f:Opt("text") and true or false)
    end
    function face:Draw(s)
        local color = not s.on and GREY or s.till and GOLD or RED
        self.icon:SetIcon(BANNER[Ask(UnitFactionGroup, "player")] or BANNER.Horde)
        self.icon.tex:SetDesaturated(not s.on)
        self.icon.tex:SetAlpha(s.on and 1 or 0.6)
        self.icon:Style(f:Opt("size"), { color[1], color[2], color[3], 1 })
        self:Tick(s)
    end
    function face:Tick(s)
        local text = s.on == nil and "?" or not s.on and "Off" or s.till and Clock(s.till - GetTime()) or "On"
        if text == self.said then return end
        self.said = text
        self.text:SetText(text)
        local c = not s.on and 0.75 or 1
        self.text:SetTextColor(c, s.on and (s.till and 0.82 or 0.45) or c, s.on and (s.till and 0.3 or 0.4) or c)
    end
    return face
end

local function Tip(self)
    local t = GameTooltip
    t:SetOwner(self, "ANCHOR_RIGHT")
    local s = state
    t:SetText(s.on == nil and "PvP: unknown" or s.on and "PvP: On" or "PvP: Off", 1, 1, 1)
    local function Say(text, r, g, b) t:AddLine(text, r or 0.8, g or 0.8, b or 0.8, true) end
    if s.ffa then Say("Anyone can attack you here, your own side too.", 1, 0.4, 0.3) end
    if s.till then
        Say("Drops in " .. Clock(s.till - GetTime()) .. ", as long as you stay out of PvP.", 1, 0.82, 0.3)
    elseif s.on and s.wanted then
        Say("You switched it on, so it stays on. After switching it off it takes a few minutes to drop.")
    elseif s.on and s.wanted == false then
        Say("You didn't switch it on yourself: this place, your ruleset or something you did keeps you flagged, and a click may not change that.")
    end
    if Ask(C_PvP and C_PvP.GetZonePVPInfo) == "sanctuary" then Say("This is a sanctuary: nobody can fight here.") end
    if s.wanted then Say("Click to switch it off", 0.4, 0.9, 0.4)
    elseif s.on then Say("Click to keep it on", 0.4, 0.9, 0.4)
    else Say("Click to switch it on", 0.4, 0.9, 0.4) end
    t:Show()
end

---------------------------------------------------------------------------
-- The button
---------------------------------------------------------------------------
local function Wanted(f)
    if not f.active then return false end
    if f.preview then return true end
    local here = BG.PlaceKind()
    if here == "instance" and f:Opt("hideInstances") or here == "battleground" and f:Opt("hideBattlegrounds") then return false end
    return state.on ~= false or not f:Opt("hideOff")
end

local function Count(f)       -- a tick a second, only while there's a time to show
    if f.ticker then f.ticker:Cancel(); f.ticker = nil end
    if not (state.till and f.holder and f.face:IsShown()) then return end
    f.ticker = f:Every(1, function()
        if state.till and state.till <= GetTime() then return f:Update() end
        f.face:Tick(state)
    end)
end

-- The face is there whenever the button is, so there's never a button nobody can see.
local function Face(f)
    if not f.holder then return end
    local away = f:Opt("hideCombat") and f.fighting and not f.preview
    f.face:SetShown((Wanted(f) or f.armed) and not away and true or false)
    f.face:Draw(state)
    Count(f)
end

local function Apply(f)       -- out of combat
    if not f.holder then
        if not f.active then return end
        local holder = CreateFrame("Frame", nil, UIParent)
        holder:SetFrameStrata("LOW")
        f.holder = holder
        f.face = MakeFace(f, holder)
        f.face:SetPoint("TOP")
        f.face:EnableMouse(true)
        f.face:SetScript("OnEnter", Tip)
        f.face:SetScript("OnLeave", GameTooltip_Hide)
        local b = CreateFrame("Button", "ConvrgeForeverPvPFlag", holder, "SecureActionButtonTemplate")
        f.button = b
        b:SetAllPoints(holder)
        b:SetFrameLevel(holder:GetFrameLevel() + 20)
        -- Up only, whatever the player's "cast on key down" says: a click that counted twice would undo itself.
        b:RegisterForClicks("LeftButtonUp")
        b:SetAttribute("useOnKeyDown", false)
        b:SetAttribute("type", "macro")
        b:SetAttribute("macrotext", SLASH_PVP1 or "/pvp")
        b:SetScript("OnEnter", Tip)
        b:SetScript("OnLeave", GameTooltip_Hide)
        b:HookScript("PostClick", function() if f.active then f:After(0.5, f.Update) end end)
        b:Hide()
        holder:SetSize(Size(f))
        CF.Layout.Register(KEY, {
            frame = holder, label = "PvP flag", default = { "CENTER", "CENTER", -260, -180 }, place = true, fixedSize = true,
            active = function() return f.active end,
            preview = function(on) f.preview = on and f.active or false; f:Update() end,
        })
        W.OnSkinChanged(function() if f.active then f.face:Style(); f.face:Draw(state) end end)
    end
    f.holder:SetSize(Size(f))
    f.face:Style()
    f.armed = Wanted(f)
    if f.armed and f:Opt("hideCombat") and not f.preview then
        RegisterStateDriver(f.button, "visibility", "[combat] hide; show")
    else
        UnregisterStateDriver(f.button, "visibility")
        f.button:SetShown(f.armed)
    end
    Face(f)
end

local function Update(f)
    Read()
    if not InCombatLockdown() then f.fighting = false end
    if not CF.AfterCombat(KEY, function() Apply(f) end) then Face(f) end
end

CF:NewFeature("bg", {
    key = "pvpFlag", label = "PvP Flag Button", page = "world",
    tip = "A small button that shows if you're flagged for PvP and how long until that drops. A click switches it, like /pvp. "
        .. "Red is on, gold is running out, grey is off. Where a place or your ruleset keeps you flagged, its tooltip says so.",
    options = {
        { key = "size", label = "Size", kind = "stepper", min = 18, max = 72, step = 2, big = 10, default = 32 },
        { key = "text", label = "Time, On or Off below it", default = true },
        { key = "hideOff", label = "Hide while you aren't flagged", default = false, tip = "Then it can only be used to switch PvP off, not on." },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "hideInstances", label = "Hide in dungeons and raids", default = true },
        { key = "hideBattlegrounds", label = "Hide in battlegrounds", default = true },
    },
    events = {
        UNIT_FACTION = function(f, unit) if Plain(unit) == "player" then Update(f) end end,
        PVP_TIMER_UPDATE = Update,
        PLAYER_ENTERING_WORLD = Update,
        ZONE_CHANGED_NEW_AREA = Update,
        ZONE_CHANGED = Update,
        PLAYER_REGEN_DISABLED = function(f) f.fighting = true; if f.holder then Face(f) end end,
        PLAYER_REGEN_ENABLED = function(f) f.fighting = false; Update(f) end,
    },
    Update = Update,
    Enable = function(f) f.fighting = InCombatLockdown() and true or false; Update(f) end,
    Disable = function(f) f.preview = nil; Update(f) end,
    Changed = Update,
    Sample = function(f, stage)
        local copy = { frame = MakeFace(f, stage) }
        local s = { on = true, till = 0 }
        function copy:Draw()
            s.till = GetTime() + 272
            self.frame.said = nil
            self.frame:Style()
            self.frame:Draw(s)
        end
        function copy:Tick()
            if s.till - GetTime() < 200 then s.till = GetTime() + 272 end
            self.frame:Tick(s)
        end
        return copy
    end,
})
