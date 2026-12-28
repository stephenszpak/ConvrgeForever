-- Combat: the swing timer.
--
-- Addons on this client can't have the combat log (registering it is refused), but the
-- game says when you swing: PLAYER_SWING(seconds, hand), whatever set the swing off, and
-- C_SwingTimer.IsTargetWithinSwingRange(hand). Its own timer (showSwingTimer) is made
-- from the same two. So:
--   sure      each swing's start and length, a weapon change (it starts over)
--   if shown  haste in mid-swing: UnitAttackSpeed may be hidden in combat, and then the
--             bar is right again from the next swing
--   checked   a parry bringing your next swing forward: UNIT_COMBAT tells of the parry,
--             the rule is Classic's, and it's dropped when your swings don't follow it
--   worked out   your target's swings: from the hits you take (UNIT_COMBAT), which don't
--             say who they came from
--
-- H.Listen(units, events, fn)   a frame hearing unit events for those units: :Start(), :Stop()
-- H.Hold(f, want)               holds game settings while f is on: want() -> { cvar = value }
-- H.Latency()                   seconds to the world server, nil when unknown
-- H.Tenths(seconds)             "1.4", without making a new text each time

local _, CF = ...
local H, M = CF.HUD, CF.modules.hud
local W, D, Plain, Number = CF.W, CF.Display, CF.Plain, H.Number
local _, CLASS = UnitClass("player")

---------------------------------------------------------------------------
-- Shared with the casts page
---------------------------------------------------------------------------
function H.Listen(units, events, fn)
    local l = CreateFrame("Frame")
    l:SetScript("OnEvent", function(_, event, ...) CF.Try(event, fn, event, ...) end)
    function l:Start() for _, e in ipairs(events) do pcall(self.RegisterUnitEvent, self, e, unpack(units)) end end
    function l:Stop() self:UnregisterAllEvents() end
    return l
end

-- What the player had is kept in db.cvars[feature], outside the feature's own settings,
-- and only while we hold it.
local held = { swing = true, spellQueue = true }
function H.Hold(f, want)
    CF.AfterCombat("hud.cvars." .. f.key, function()
        local all = M.db.cvars or {}
        local mine, w = all[f.key] or {}, f.active and want() or {}
        for cvar, value in pairs(w) do
            local now = GetCVar(cvar)
            if now ~= nil then      -- nil: this client has no such setting
                if mine[cvar] == nil then mine[cvar] = now end
                if tonumber(now) ~= tonumber(value) then SetCVar(cvar, value) end
            end
        end
        for cvar, value in pairs(mine) do
            if w[cvar] == nil then SetCVar(cvar, value); mine[cvar] = nil end
        end
        all[f.key] = next(mine) and mine or nil
        M.db.cvars = next(all) and all or nil
    end)
end

-- Switched off by a new profile, or with the whole module: nothing told the features.
CF.On("PLAYER_ENTERING_WORLD", function()
    for key in pairs(M.db and M.db.cvars or {}) do
        local f = held[key] and CF:Feature("hud", key)
        if f and not f.active then H.Hold(f) end
    end
end)

function H.Latency()
    if not GetNetStats then return nil end
    local ms = Number((select(4, GetNetStats())))
    return ms and ms > 0 and ms / 1000 or nil
end

local tenths = {}
function H.Tenths(s)
    local n = math.max(0, math.floor(s * 10 + 0.5))
    if n > 600 then return ("%.0f"):format(s) end
    if not tenths[n] then tenths[n] = ("%.1f"):format(n / 10) end
    return tenths[n]
end

---------------------------------------------------------------------------
-- The bars
---------------------------------------------------------------------------
local S = { speed = {} }
H.Swing = S
local swing                 -- the feature
local box, rows             -- made when it's first switched on
local KINDS = {
    { key = "main", label = "Main hand", short = "Main", kind = 0, enum = "MainHand" },
    { key = "off", label = "Off hand", short = "Off", kind = 1, enum = "OffHand" },
    { key = "ranged", label = "Ranged", short = "Ranged", kind = 2, enum = "Ranged" },
}
local LINGER = 1.5          -- how long a bar stays after a swing that no other follows

local function On(key) local f = CF:Feature("hud", key); return f and f.active and f or nil end

local function BaseColor(r)
    local by = swing:Opt("colorBy")
    if by == "own" then return swing:Opt(r.key .. "Color") end
    local c = by == "class" and RAID_CLASS_COLORS[CLASS]
    if c then return { c.r, c.g, c.b } end
    return D.Look().accent
end

-- Color and label: your own, unless a seal or a queued attack says otherwise.
local function Paint(r)
    local color, text = BaseColor(r), r.short
    if r.key ~= "ranged" and S.seal then color = S.seal end
    if r.key == "main" and S.queued then
        color = S.queued.color
        if S.queued.name then text = S.queued.name end
    end
    r.bar:Style({ color = color })
    r.bar.label:SetText(swing:Opt("label") and text or "")
end

-- Where a moment of the swing (0 its start, 1 its end) is along the bar.
local function At(r, part)
    part = math.max(0, math.min(1, part))
    return (swing:Opt("deplete") and 1 - part or part) * r.width
end
local function Stretch(r, tex, from, to, color, alpha)
    local a, b = At(r, from), At(r, to)
    if a > b then a, b = b, a end
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", r.bar.sb, "TOPLEFT", a, 0)
    tex:SetPoint("BOTTOMLEFT", r.bar.sb, "BOTTOMLEFT", a, 0)
    tex:SetWidth(math.max(1, b - a))
    tex:SetColorTexture(color[1], color[2], color[3], alpha)
    tex:Show()
end

-- The marks on a running bar. They stay put during a swing, so they're only drawn when
-- something about them changes.
local function Marks(r)
    local dur = r.finish and r.dur
    local f = dur and r.key ~= "ranged" and On("swingEnd")
    if f then
        local part = f:Opt("window") / 1000 + (f:Opt("latency") and H.Latency() or 0)
        Stretch(r, r.window, 1 - part / dur, 1, f:Opt("color"), 0.5)
    else r.window:Hide() end
    f = dur and r.key == "ranged" and On("autoShot")
    if f then
        Stretch(r, r.still, 1 - f:Opt("still") / 1000 / dur, 1, f:Opt("color"), S.moving and 0.9 or 0.45)
    else r.still:Hide() end
    f = dur and On("castClip")
    if f and S.castEnd and S.castEnd > r.start then
        local late = S.castEnd > r.finish + 0.05
        if late or f:Opt("always") then
            local part, w = math.min(1, (S.castEnd - r.start) / dur), 3 / r.width
            Stretch(r, r.clip, math.max(0, part - w), math.max(w, part), f:Opt(late and "clipColor" or "fitColor"), 1)
            return
        end
    end
    r.clip:Hide()
end

local function Draw(r, now)
    local part = (now - r.start) / r.dur
    r.bar:Set(swing:Opt("deplete") and 1 - part or part)
    if swing:Opt("time") then
        local text = H.Tenths(r.finish - now)
        if text ~= r.text then r.text = text; r.bar.value:SetText(text) end
    end
end

local function Rest(r)
    r.finish, r.text = nil, nil
    r.bar:Set(0)
    r.bar.value:SetText("")
    r.spark:Hide()
    Marks(r)
end

local function Tick()
    local now, running = GetTime(), false
    for _, r in ipairs(rows) do
        if r.finish then
            if now >= r.finish then Rest(r) else running = true; Draw(r, now) end
        end
    end
    if not running then
        box:SetScript("OnUpdate", nil)
        swing:After(LINGER, S.Show)
    end
end

-- The bars' colors, sizes and which of them are there.
local function Wanted(r, now)
    if not swing:Opt(r.key) then return false end
    if box.sample then return true end
    if r.finish or now - (r.start or -99) < (r.dur or 0) + LINGER then return true end
    local show = swing:Opt("show")
    if show == "swinging" then return false end
    if show == "combat" and not InCombatLockdown() then return false end
    -- A warrior's bow is only of interest while it's shooting.
    if r.key == "ranged" and CLASS ~= "HUNTER" then return false end
    return r.key == "main" or (S.speed[r.key] or 0) > 0
end

local function Range()
    local ask = C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange
    for _, r in ipairs(rows) do
        local far = false
        if ask and swing:Opt("range") and not box.sample and r.bar:IsShown() then
            local ok, near = pcall(ask, r.kind)
            far = ok and Plain(near) == false       -- nil: nothing to measure to
        end
        if far ~= r.far then
            r.far = far
            r.bar:SetAlpha(far and swing:Opt("farAlpha") / 100 or 1)
        end
    end
end

function S.Show()
    if not box then return end
    local now, y, h = GetTime(), 0, swing:Opt("height")
    for _, r in ipairs(rows) do
        local on = (swing.active or box.sample) and Wanted(r, now) or false
        r.bar:SetShown(on)
        if on then
            r.bar:ClearAllPoints()
            r.bar:SetPoint("TOPLEFT", 0, -y)
            y = y + h + swing:Opt("spacing")
        end
    end
    box:SetSize(swing:Opt("width"), math.max(h, y - swing:Opt("spacing")))
    box:SetShown(y > 0)
    if y > 0 and swing.active and not box.ranging then
        box.ranging = swing:Every(0.2, Range)       -- only asks while a bar is up
        Range()
    elseif y == 0 and box.ranging then
        box.ranging:Cancel()
        box.ranging = nil
    end
end

-- Something about the looks changed: ours, or one of the features below.
function S.Redraw()
    if not (box and swing.db) then return end
    for _, r in ipairs(rows) do
        r.width = swing:Opt("width") - 2
        r.bar:Style({ width = swing:Opt("width"), height = swing:Opt("height"), icon = false })
        r.spark:SetSize(2, swing:Opt("height") - 2)
        r.spark:SetShown(swing:Opt("spark") and (r.finish or box.sample) and true or false)
        r.text = nil
        if not r.finish and not box.sample then r.bar.value:SetText("") end
        r.far = nil
        Paint(r)
        Marks(r)
    end
    S.Show()
end

local function Preview(on)
    box.sample = on or nil
    for _, r in ipairs(rows) do
        if not r.finish then
            r.bar:Set(on and 0.6 or 0)
            r.bar.value:SetText(on and swing:Opt("time") and "1.2" or "")
        end
    end
    S.Redraw()
end

local function MakeRows(parent)
    local list = {}
    for i, k in ipairs(KINDS) do
        local r = { key = k.key, short = k.short, kind = k.kind, bar = D.Bar(parent) }
        local kinds = Enum and Enum.PlayerSwingType
        if kinds and kinds[k.enum] then r.kind = kinds[k.enum] end
        r.window = r.bar.sb:CreateTexture(nil, "ARTWORK", nil, 2)
        r.still = r.bar.sb:CreateTexture(nil, "ARTWORK", nil, 3)
        r.clip = r.bar.sb:CreateTexture(nil, "ARTWORK", nil, 5)
        r.spark = r.bar.sb:CreateTexture(nil, "ARTWORK", nil, 4)
        r.spark:SetColorTexture(1, 1, 1, 0.9)
        local fill = r.bar.sb:GetStatusBarTexture()
        if fill then r.spark:SetPoint("CENTER", fill, "RIGHT") end
        for _, t in ipairs({ r.window, r.still, r.clip, r.spark }) do t:Hide() end
        list[i] = r
    end
    return list
end

-- A copy for the preview, with a swing always under way.
local SPEED = { main = 2.6, off = 1.7, ranged = 3 }
local function Sample(f, stage)
    local copy = { frame = CreateFrame("Frame", nil, stage) }
    local list = MakeRows(copy.frame)
    copy.rows = list
    function copy:Draw()
        local y, wide, high = 0, f:Opt("width"), f:Opt("height")
        for _, r in ipairs(list) do
            r.width, r.text = wide - 2, nil
            r.bar:Style({ width = wide, height = high, icon = false })
            r.spark:SetSize(2, high - 2)
            r.spark:SetShown(f:Opt("spark"))
            r.bar.value:SetText("")
            Paint(r)
            r.bar:SetShown(f:Opt(r.key))
            if f:Opt(r.key) then
                r.bar:ClearAllPoints()
                r.bar:SetPoint("TOPLEFT", 0, -y)
                y = y + high + f:Opt("spacing")
            end
        end
        self.frame:SetSize(wide, math.max(1, y - f:Opt("spacing")))
        self:Tick(GetTime(), true)
    end
    function copy:Tick(now, fresh)
        for _, r in ipairs(list) do
            if not r.finish or now >= r.finish then
                r.dur = SPEED[r.key]
                r.start, r.finish = now, now + r.dur
                Marks(r)
            elseif fresh then Marks(r) end
            Draw(r, now)
        end
    end
    return copy
end

local function Build()
    box = CreateFrame("Frame", nil, UIParent)
    box:SetFrameStrata("MEDIUM")
    box:EnableMouse(false)
    box:Hide()
    rows = MakeRows(box)
    S.rows = rows
    CF.Layout.Register("hud.swing", {
        frame = box, label = "Swing timer", default = { "CENTER", "CENTER", 0, -200 }, place = true, edge = "TOP",
        active = function() return swing.active end, preview = Preview,
    })
    W.OnSkinChanged(S.Redraw)
end

---------------------------------------------------------------------------
-- Swings
---------------------------------------------------------------------------
-- Classic's rule: a parry takes 40% of your weapon's speed off the wait for your next
-- swing, though never below 20%. Nothing says it holds here, so each swing after a parry
-- is held against it, and two more misses than hits switch it off.
local PARRY, PARRY_LEAST = 0.4, 0.2
local votes = 0
S.Votes = function() return votes end

local function Parried(r, now)
    local left, least = r.finish - now, r.dur * PARRY_LEAST
    if left <= least then return end
    r.before = r.before or r.finish
    if votes > -2 then
        local new = now + math.max(least, left - r.dur * PARRY)
        r.start, r.finish = r.start - (r.finish - new), new
        return true
    end
end

local function Judge(r, now)
    if r.before and now < r.before + 0.4 then
        votes = math.max(-3, math.min(3, votes + (now < r.before - 0.15 and 1 or -1)))
    end
    r.before = nil
end

local function Speeds()
    local ok, main, off, ranged = pcall(UnitAttackSpeed, "player")
    if not ok or CF.IsSecret(main) then return end
    S.speed.main, S.speed.off, S.speed.ranged = Number(main), Number(off) or 0, Number(ranged) or 0
end

local function Start(r, dur, now)
    r.dur, r.start, r.finish = dur, now, now + dur
    r.spark:SetShown(swing:Opt("spark"))
    r.far = nil
    S.Show()
    Draw(r, now)
    Marks(r)
    box:SetScript("OnUpdate", Tick)
end

-- Haste went up or down: what's left of a swing shrinks or grows with it.
local function Hasted()
    local old = { main = S.speed.main, off = S.speed.off, ranged = S.speed.ranged }
    Speeds()
    local now = GetTime()
    for _, r in ipairs(rows) do
        local a, b = old[r.key], S.speed[r.key]
        if r.finish and a and b and a > 0 and b > 0 and a ~= b then
            local by = b / a
            r.finish = now + (r.finish - now) * by
            if r.before then r.before = now + (r.before - now) * by end
            r.dur = r.dur * by
            r.start = r.finish - r.dur
            Marks(r)
        end
    end
    S.Show()
end

local listen = H.Listen({ "player" }, { "UNIT_ATTACK_SPEED", "UNIT_INVENTORY_CHANGED", "UNIT_COMBAT" }, function(event, unit, what)
    unit, what = Plain(unit), Plain(what)
    if unit and unit ~= "player" then return end
    if event ~= "UNIT_COMBAT" then return Hasted() end
    local r = rows[1]
    if what == "PARRY" and r.finish and swing:Opt("parry") and Parried(r, GetTime()) then Marks(r) end
end)

local options = {
    { key = "main", label = "Main hand", default = true },
    { key = "off", label = "Off hand", default = true },
    { key = "ranged", label = "Ranged", default = true, tip = "Auto Shot, wands, and bows and guns in anyone's hands while they shoot." },
    { key = "show", label = "Show", kind = "choice", default = "swinging",
      choices = { { "swinging", "While swinging" }, { "combat", "In combat" }, { "always", "Always" } } },
    { key = "deplete", label = "Empty instead of filling up", default = false },
    { key = "time", label = "Show the time left", default = true },
    { key = "label", label = "Show the weapon's name", default = true, tip = "Main, Off or Ranged." },
    { key = "spark", label = "Mark the bar's edge", default = true },
    { key = "range", label = "Fade while your target is too far away", default = true },
    { key = "farAlpha", label = "How visible then, %", kind = "stepper", min = 0, max = 90, step = 5, big = 20, default = 40,
      when = function(f) return f:Opt("range") end },
    { key = "colorBy", label = "Colors", kind = "choice", default = "theme",
      choices = { { "theme", "Theme" }, { "class", "Class" }, { "own", "Your own" } } },
}
for i, c in ipairs({ { 0.85, 0.65, 0.2 }, { 0.6, 0.45, 0.85 }, { 0.3, 0.7, 0.4 } }) do
    options[#options + 1] = { key = KINDS[i].key .. "Color", label = KINDS[i].label, kind = "color", default = c,
        when = function(f) return f:Opt("colorBy") == "own" end }
end
for _, o in ipairs({
    { key = "width", label = "Width", kind = "stepper", min = 80, max = 500, step = 5, big = 50, default = 220 },
    { key = "height", label = "Height", kind = "stepper", min = 6, max = 40, step = 1, big = 5, default = 16 },
    { key = "spacing", label = "Space between bars", kind = "stepper", min = 0, max = 20, step = 1, big = 5, default = 3 },
    { key = "parry", label = "Parrying brings your next swing forward", default = true,
      tip = "As in Classic. If your swings turn out not to follow that rule, the bar stops using it by itself." },
    { key = "hideGame", label = "Hide the game's own swing timer", default = true,
      tip = "Your setting comes back when this is switched off." },
}) do options[#options + 1] = o end

local function GameTimer() return swing:Opt("hideGame") and { showSwingTimer = "0" } or {} end

swing = CF:NewFeature("hud", {
    key = "swing", label = "Swing timer", page = "swing", group = "Your swings",
    tip = "A bar for each weapon, from one swing to the next. The game itself says when each swing starts and how "
        .. "long it takes. Haste gained in the middle of a swing shows at once when the game lets addons see it, "
        .. "else from the next swing.",
    options = options, Sample = Sample,
    events = {
        PLAYER_SWING = function(_, dur, kind)
            dur, kind = Number(dur), Number(kind)
            if not dur or dur <= 0 then return end
            local now = GetTime()
            for _, r in ipairs(rows) do
                if r.kind == kind then
                    Judge(r, now)
                    Start(r, dur, now)
                end
            end
        end,
        -- The game's own timer starts a running swing over too.
        WEAPON_SLOT_CHANGED = function()
            Speeds()
            local now = GetTime()
            for _, r in ipairs(rows) do
                local dur = S.speed[r.key]
                if r.finish and dur then
                    r.before = nil
                    if dur > 0 then Start(r, dur, now) else Rest(r) end
                end
            end
            S.Show()
        end,
        PLAYER_REGEN_DISABLED = function() S.Show() end,
        PLAYER_REGEN_ENABLED = function() Speeds(); S.Show() end,
        PLAYER_ENTERING_WORLD = function() Speeds(); S.Show() end,
        PLAYER_TARGET_CHANGED = function() if box:IsShown() then Range() end end,
    },
    Enable = function(f)
        if not box then Build() end
        Speeds()
        listen:Start()
        H.Hold(f, GameTimer)
        S.Redraw()
    end,
    Disable = function(f)
        listen:Stop()
        if f.db then H.Hold(f, GameTimer) end
        if not box then return end
        box:SetScript("OnUpdate", nil)
        for _, r in ipairs(rows) do Rest(r); r.start, r.before = nil, nil end
        box.ranging = nil
        box:Hide()
    end,
    Changed = function(f, option)
        if option == "hideGame" then return H.Hold(f, GameTimer) end
        S.Redraw()
    end,
})

local function Redraw() S.Redraw() end

---------------------------------------------------------------------------
-- Attacks that wait for your next swing
---------------------------------------------------------------------------
local QUEUED = {
    WARRIOR = { { 78, "heroic", "Heroic Strike", { 1, 0.7, 0.2 } }, { 845, "cleave", "Cleave", { 0.95, 0.35, 0.25 } } },
    DRUID = { { 6807, "maul", "Maul", { 1, 0.7, 0.2 } } },
    HUNTER = { { 2973, "raptor", "Raptor Strike", { 1, 0.7, 0.2 } } },
}

if QUEUED[CLASS] then
    local function Look(f)
        local is, found = C_Spell and C_Spell.IsCurrentSpell, nil
        for _, q in ipairs(is and QUEUED[CLASS] or {}) do
            local name = C_Spell.GetSpellName(q[1])         -- by name, for the rank you know
            local ok, on = pcall(is, name or q[1])
            if ok and Plain(on) == true then found = q; f.info = { color = f:Opt(q[2]), name = f:Opt("name") and name or nil } break end
        end
        if found ~= f.found then
            f.found = found
            S.queued = found and f.info or nil
            if rows then Paint(rows[1]) end
        end
    end
    local function Again(f) f.found = false; Look(f) end
    local opts = { { key = "name", label = "Show the attack's name", default = true } }
    for _, q in ipairs(QUEUED[CLASS]) do opts[#opts + 1] = { key = q[2], label = q[3], kind = "color", default = q[4] } end
    CF:NewFeature("hud", {
        key = "swingQueue", label = "Queued attacks", page = "swing", group = "Your swings",
        tip = "While an attack is waiting for your next swing, the main hand bar takes its color. Needs the swing timer.",
        options = opts,
        events = { CURRENT_SPELL_CAST_CHANGED = Look, ACTIONBAR_UPDATE_STATE = Look, PLAYER_SWING = Look },
        Enable = Again, Changed = Again,
        Disable = function(f)
            f.found, S.queued = nil, nil
            Redraw()
        end,
    })
end

---------------------------------------------------------------------------
-- Seals. What's on you is hidden in combat, so the seal is the one you cast last.
---------------------------------------------------------------------------
local SEALS = {
    { 20154, "righteousness", "Seal of Righteousness", { 1, 0.85, 0.3 } },
    { 21082, "crusader", "Seal of the Crusader", { 0.95, 0.5, 0.2 } },
    { 20375, "command", "Seal of Command", { 0.9, 0.25, 0.25 } },
    { 20164, "justice", "Seal of Justice", { 0.8, 0.8, 0.8 } },
    { 20165, "light", "Seal of Light", { 0.35, 0.8, 0.35 } },
    { 20166, "wisdom", "Seal of Wisdom", { 0.3, 0.6, 1 } },
    { 20163, "fury", "Seal of Fury", { 0.7, 0.35, 0.9 } },
    { 407798, "martyrdom", "Seal of Martyrdom", { 0.75, 0.1, 0.35 } },
}
local SEAL_TIME = 30

if CLASS == "PALADIN" then
    local listenSeal
    local function Use(f, seal, seconds)
        f.seal, f.stamp = seal, (f.stamp or 0) + 1
        S.seal = seal and f:Opt(seal[2]) or nil
        if rows then for _, r in ipairs(rows) do Paint(r) end end
        local mine = f.stamp
        if seal then f:After(seconds, function() if f.stamp == mine then Use(f) end end) end
    end
    local function Read(f)
        local get = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
        if not get or not CF.AurasReadable() then return end
        for _, s in ipairs(SEALS) do
            local name = C_Spell.GetSpellName(s[1])
            local ok, aura = pcall(get, "player", name or s[3], "HELPFUL")
            if ok and Plain(aura) then
                local ends = Number(aura.expirationTime)
                return Use(f, s, ends and ends > GetTime() and ends - GetTime() or SEAL_TIME)
            end
        end
        Use(f)
    end
    local opts = {}
    for i, s in ipairs(SEALS) do opts[i] = { key = s[2], label = s[3], kind = "color", default = s[4] } end
    CF:NewFeature("hud", {
        key = "swingSeal", label = "Seal colors", page = "swing", group = "Your swings",
        tip = "Your melee bars take the color of your seal. Buffs are hidden from addons in combat, so there it's the seal you cast last, "
            .. "for its 30 seconds. Needs the swing timer.",
        options = opts,
        events = { PLAYER_REGEN_ENABLED = function(f) f:After(0.5, Read) end },
        Enable = function(f)
            listenSeal = listenSeal or H.Listen({ "player" }, { "UNIT_SPELLCAST_SUCCEEDED" }, function(_, unit, _, id)
                unit, id = Plain(unit), Number(id)
                if not id or unit and unit ~= "player" then return end
                local name = Plain(C_Spell.GetSpellName(id))
                for _, s in ipairs(SEALS) do
                    if name and name == Plain(C_Spell.GetSpellName(s[1])) then return Use(f, s, SEAL_TIME) end
                end
            end)
            listenSeal:Start()
            Read(f)
        end,
        Changed = function(f) S.seal = f.seal and f:Opt(f.seal[2]) or nil; Redraw() end,
        Disable = function(f)
            if listenSeal then listenSeal:Stop() end
            Use(f)
        end,
    })
end

---------------------------------------------------------------------------
-- Marks on the bars
---------------------------------------------------------------------------
CF:NewFeature("hud", {
    key = "swingEnd", label = "Swing end window", page = "swing", group = "Marks on the bars",
    tip = "Colors the last part of a melee swing: the time to press what should come right before or after it. Needs the swing timer.",
    options = {
        { key = "window", label = "Length, thousandths of a second", kind = "stepper", min = 50, max = 1500, step = 10, big = 100, default = 400 },
        { key = "latency", label = "Add your latency", default = true },
        { key = "color", label = "Color", kind = "color", default = { 0.3, 0.9, 0.4 } },
    },
    Enable = Redraw, Changed = Redraw, Disable = Redraw,
})

if CLASS == "HUNTER" or CLASS == "MAGE" or CLASS == "PRIEST" or CLASS == "WARLOCK" then
    local function Move(on) return function() S.moving = on; Redraw() end end
    CF:NewFeature("hud", {
        key = "autoShot", label = "Auto shot window", page = "swing", group = "Marks on the bars",
        tip = "Marks the end of the ranged bar, when moving or casting holds your shot back. The mark gets brighter while you're moving. "
            .. "Needs the swing timer.",
        options = {
            { key = "still", label = "Stand still for, thousandths of a second", kind = "stepper", min = 100, max = 1500, step = 10, big = 100, default = 500,
              tip = "Half a second is Classic's; change it if your shots say otherwise." },
            { key = "color", label = "Color", kind = "color", default = { 0.95, 0.3, 0.25 } },
        },
        events = { PLAYER_STARTED_MOVING = Move(true), PLAYER_STOPPED_MOVING = Move(nil) },
        Enable = Redraw, Changed = Redraw,
        Disable = function() S.moving = nil; Redraw() end,
    })
end

local listenCast
CF:NewFeature("hud", {
    key = "castClip", label = "Cast clip marker", page = "swing", group = "Marks on the bars",
    tip = "While you cast, a line on each running bar shows where the cast ends. A cast that ends after the swing was due "
        .. "turns the line red: it's holding the swing back. Needs the swing timer.",
    options = {
        { key = "always", label = "Also when the cast fits", default = true },
        { key = "fitColor", label = "When it fits", kind = "color", default = { 1, 1, 1 } },
        { key = "clipColor", label = "When it's too long", kind = "color", default = { 1, 0.2, 0.2 } },
    },
    Enable = function()
        local function Read()
            local ends
            for i, ask in ipairs({ UnitCastingInfo or false, UnitChannelInfo or false }) do
                if ask and not ends then
                    local ok, _, _, _, _, at = pcall(ask, "player")
                    ends = ok and Number(at) or nil
                end
            end
            S.castEnd = ends and ends / 1000 or nil
            if rows then for _, r in ipairs(rows) do Marks(r) end end
        end
        listenCast = listenCast or H.Listen({ "player" }, { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_DELAYED",
            "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP" }, Read)
        listenCast:Start()
        Read()
    end,
    Changed = Redraw,
    Disable = function()
        if listenCast then listenCast:Stop() end
        S.castEnd = nil
        Redraw()
    end,
})

---------------------------------------------------------------------------
-- Your target's swings
---------------------------------------------------------------------------
-- What UNIT_COMBAT calls a hit taken, or got away from. The amount is hidden, the rest isn't.
local SWUNG = { WOUND = true, MISS = true, DODGE = true, PARRY = true, BLOCK = true, DEFLECT = true, ABSORB = true, IMMUNE = true }
local MAX_SWING = 5
local target = {}       -- bar, start, speed (may be hidden), dur (nil when it is), finish
S.target = target

local function TargetStop()
    target.start, target.finish, target.dur, target.speed = nil, nil, nil, nil
    if target.bar and not target.sample then target.bar:Hide(); target.bar:SetScript("OnUpdate", nil) end
end

local function TargetTick(b)
    local now = GetTime()
    if now > target.finish + (target.dur and target.dur * 0.25 or 0) then return TargetStop() end
    -- The bar takes a hidden speed; the text can't be worked out from one.
    b:SetRaw(0, target.speed, math.max(0, now - target.start))
    if target.dur then b.value:SetText(H.Tenths(target.finish - now)) end
end

local function TargetSwung(f)
    local ok, foe = pcall(UnitCanAttack, "player", "target")
    if not ok or Plain(foe) ~= true then return end
    local same, me = pcall(UnitIsUnit, "targettarget", "player")
    if same and Plain(me) == false then return end      -- it's after someone else, so that wasn't its swing
    local got, speed = pcall(UnitAttackSpeed, "target")
    if not got or type(speed) ~= "number" then return end
    local now, dur = GetTime(), Number(speed)
    if dur and dur <= 0 then return end
    -- Too soon to be its next swing: another enemy's, or a special attack.
    if dur and target.dur and target.finish - now > dur * 0.3 then return end
    target.start, target.speed, target.dur = now, speed, dur
    target.finish = now + (dur or MAX_SWING)
    local b = target.bar
    b.label:SetText(f:Opt("label") and "Target" or "")
    b.value:SetText("")
    b:Show()
    b:SetScript("OnUpdate", TargetTick)
    TargetTick(b)
end

local listenTarget
local function TargetStyle(f)
    target.bar:Style({ width = f:Opt("width"), height = f:Opt("height"), icon = false, color = f:Opt("color") })
end
CF:NewFeature("hud", {
    key = "targetSwing", label = "Target swing timer", page = "swing", group = "Your target",
    tip = "When your target will hit you next, worked out from the hits you take: the game doesn't tell addons about an enemy's swings, or who a hit "
        .. "came from. It's good against one enemy that's on you, and a guess against several.",
    options = {
        { key = "label", label = "Show \"Target\" on it", default = true },
        { key = "color", label = "Color", kind = "color", default = { 0.8, 0.25, 0.25 } },
        { key = "width", label = "Width", kind = "stepper", min = 80, max = 500, step = 5, big = 50, default = 220 },
        { key = "height", label = "Height", kind = "stepper", min = 6, max = 40, step = 1, big = 5, default = 14 },
    },
    events = { PLAYER_TARGET_CHANGED = TargetStop, PLAYER_REGEN_ENABLED = TargetStop },
    Enable = function(f)
        if not target.bar then
            target.bar = D.Bar(UIParent)
            target.bar:SetFrameStrata("MEDIUM")
            target.bar:Hide()
            CF.Layout.Register("hud.targetSwing", {
                frame = target.bar, label = "Target swing timer", default = { "CENTER", "CENTER", 0, -170 }, place = true,
                active = function() return f.active end,
                preview = function(on)
                    target.sample = on or nil
                    if not on then if target.start then target.bar:SetScript("OnUpdate", TargetTick) else TargetStop() end return end
                    target.bar:SetScript("OnUpdate", nil)
                    target.bar:Set(0.4)
                    target.bar.label:SetText(f:Opt("label") and "Target" or "")
                    target.bar.value:SetText("1.2")
                    target.bar:Show()
                end,
            })
        end
        TargetStyle(f)
        listenTarget = listenTarget or H.Listen({ "player", "target" }, { "UNIT_COMBAT" }, function(_, unit, what, _, _, school)
            unit, what, school = Plain(unit), Plain(what), Number(school)
            if unit == "player" and SWUNG[what or ""] and (not school or school <= 1) then
                TargetSwung(f)
            elseif unit == "target" and what == "PARRY" and target.dur and target.finish > GetTime() then
                Parried(target, GetTime())      -- it parried you, so it hits back sooner
            end
        end)
        listenTarget:Start()
    end,
    Changed = TargetStyle,
    Disable = function()
        if listenTarget then listenTarget:Stop() end
        target.sample = nil
        TargetStop()
    end,
})
