-- Combat: your recent casts, your focus's cast bar and the spell queue window.
--
-- What another unit is casting is hidden from addons in combat. The focus cast bar never
-- reads it: names, icons and times go straight into texts and bars that take hidden
-- values, whether it can be interrupted only picks a color or an opacity, and where your
-- interrupt comes back is drawn by a second bar on top of the first. Whether a cast is
-- going on, and whether your interrupt is on cooldown, the game says openly.

local _, CF = ...
local H, M = CF.HUD, CF.modules.hud
local W, D, Plain, Number = CF.W, CF.Display, CF.Plain, H.Number
local _, CLASS = UnitClass("player")

---------------------------------------------------------------------------
-- The global cooldown: when it ends, or nil when you're not on it. When it's hidden
-- or the client doesn't say, a cast is taken to have started one.
---------------------------------------------------------------------------
local GCD_SPELLS = { 61304, 29515 }     -- spells with nothing but the global cooldown
local answers = {}                      -- the ones this client has given a cooldown for

local function GlobalEnds(now)
    local get = C_Spell and C_Spell.GetSpellCooldown
    for _, id in ipairs(get and GCD_SPELLS or {}) do
        local ok, info = pcall(get, id)
        info = ok and Plain(info) or nil
        local start, dur = info and Number(info.startTime), info and Number(info.duration)
        if start and dur then
            if dur > 0 and dur <= 3 then
                answers[id] = true
                if start + dur > now then return start + dur end
            end
            if answers[id] then return nil end
        end
    end
    return now + (CLASS == "ROGUE" and 1 or 1.5)
end

---------------------------------------------------------------------------
-- Recent casts
---------------------------------------------------------------------------
local gcd
local box, track                -- icons and stretches sit on the track, and only the track moves
local shown, blocks, icons, bars = {}, {}, {}, {}   -- on it now; and the ones to use again
local base = 0                  -- the time the track's near edge stood for when it started
local cur                       -- a cast going on: { from, block }
local sent, sentHidden = {}, 0  -- casts you asked for, by their ID
local fight                     -- { start, idle, longest }
local busyTo, stopped = 0, 0
local IGNORED = { [75] = true, [5019] = true, [6603] = true }   -- Auto Shot, Shoot, Attack
local MIN_FIGHT = 10

local function Speed() return gcd:Opt("width") / gcd:Opt("window") end      -- per second
local function Near() return gcd:Opt("direction") == "left" and "RIGHT" or "LEFT" end
local function Sign() return gcd:Opt("direction") == "left" and 1 or -1 end

local function MayShow()
    if gcd:Opt("combat") and not InCombatLockdown() then return false end
    return H.Where(gcd)
end

local function Drop(list, i, pool)
    local e = table.remove(list, i)
    e.piece:Hide()
    pool[#pool + 1] = e.piece
end
local function Clear()
    for i = #shown, 1, -1 do Drop(shown, i, icons) end
    for i = #blocks, 1, -1 do Drop(blocks, i, bars) end
    cur = nil
    if box then box:SetScript("OnUpdate", nil); box:Hide() end
end

local nextCare = 0
local function Move()
    local now, near = GetTime(), Near()
    track:SetPoint(near, box, near, -Sign() * (now - base) * Speed(), 0)
    if now < nextCare then return end
    nextCare = now + 0.05
    local window, from = gcd:Opt("window"), gcd:Opt("fade") / 100
    local late = window + gcd:Opt("size") / Speed()
    for i = #shown, 1, -1 do
        local age = now - shown[i].at
        if age > late then Drop(shown, i, icons)
        else
            local part = age / window
            shown[i].piece:SetAlpha(part <= from and 1 or math.max(0, 1 - (part - from) / math.max(0.01, 1 - from)))
        end
    end
    for i = #blocks, 1, -1 do if now - blocks[i].to > window and blocks[i] ~= (cur and cur.block) then Drop(blocks, i, bars) end end
    if #shown == 0 and #blocks == 0 then Clear() end
end

local function Wake(now)
    if #shown == 0 and #blocks == 0 then base = now end
    box:Show()
    nextCare = 0
    box:SetScript("OnUpdate", Move)
end

local function PlaceIcon(e)
    local near = Near()
    e.piece:Style(gcd:Opt("size"))
    e.piece:ClearAllPoints()
    e.piece:SetPoint("BOTTOM" .. near, track, "BOTTOM" .. near, Sign() * (e.at - base) * Speed(),
        (gcd:Opt("bar") and gcd:Opt("barHeight") + 2 or 0) + e.lane * (gcd:Opt("size") + 2))
end

local function AddIcon(now, id)
    if not gcd:Opt("icons") or not MayShow() then return end
    Wake(now)
    local last = shown[#shown]
    -- Two at nearly the same time would cover each other: the second goes above.
    local lane = gcd:Opt("stack") and last and (now - last.at) * Speed() < gcd:Opt("size") and (last.lane + 1) % 3 or 0
    local e = { at = now, lane = lane, piece = table.remove(icons) or D.Icon(track) }
    shown[#shown + 1] = e
    PlaceIcon(e)
    e.piece:SetAlpha(1)
    local ok, tex = pcall(C_Spell.GetSpellTexture, id)      -- fine with a hidden spell: the texture is hidden too
    e.piece.tex:SetTexture(134400)
    if ok then pcall(e.piece.tex.SetTexture, e.piece.tex, tex) end
    e.piece:Show()
end

local function PlaceBlock(e)
    local near = Near()
    e.piece:ClearAllPoints()
    e.piece:SetPoint("BOTTOM" .. near, track, "BOTTOM" .. near, Sign() * (e.to - base) * Speed(), 0)
    e.piece:SetSize(math.max(1, (e.to - e.from) * Speed()), gcd:Opt("barHeight"))
    local c = D.Look().accent
    e.piece:SetColorTexture(c[1], c[2], c[3], 0.9)
end

-- You're casting or on the global cooldown from one time to another.
local function Busy(from, to)
    if fight then
        local gap = from - math.max(busyTo, fight.start)
        if gap > 0 then
            fight.idle = fight.idle + gap
            fight.longest = math.max(fight.longest, gap)
        end
    end
    busyTo = math.max(busyTo, to)
    if not gcd:Opt("bar") or not MayShow() then return end
    Wake(GetTime())
    local e = { from = from, to = to, piece = table.remove(bars) or track:CreateTexture(nil, "ARTWORK") }
    blocks[#blocks + 1] = e
    PlaceBlock(e)
    e.piece:Show()
    return e
end

local function EndBusy(at)
    if not cur then return end
    local to = math.max(at, cur.gcd or 0)
    busyTo = math.max(cur.before, to)
    if cur.block then cur.block.to = to; PlaceBlock(cur.block) end
    cur = nil
end

local function Hidden(id)
    if not id then return false end
    if IGNORED[id] then return true end
    local ok, auto = pcall(C_Spell.IsAutoRepeatSpell, id)
    if ok and Plain(auto) == true then return true end
    local list = gcd:Opt("hidden")
    if list == "" then return false end
    local name = Plain(C_Spell.GetSpellName(id))
    name = name and name:lower()
    for word in list:gmatch("[^,]+") do
        word = strtrim(word):lower()
        if word ~= "" and (word == name or tonumber(word) == id) then return true end
    end
    return false
end

local function CastEnds(now)
    for _, ask in ipairs({ UnitCastingInfo or false, UnitChannelInfo or false }) do
        if ask then
            local ok, _, _, _, _, ends = pcall(ask, "player")
            ends = ok and Number(ends)
            if ends then return math.max(now, ends / 1000) end
        end
    end
    return now + 1.5        -- put right when it stops
end

local listen = H.Listen({ "player" }, { "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_SUCCEEDED" }, function(event, unit, a, b, c)
    unit = Plain(unit)
    if unit and unit ~= "player" then return end
    local now = GetTime()
    if event == "UNIT_SPELLCAST_SENT" then
        local cast = Plain(b)
        if cast then sent[cast] = now else sentHidden = now end
        -- Ones that never went off.
        for id, at in pairs(sent) do if now - at > 60 then sent[id] = nil end end
    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        EndBusy(now)
        local before, to = busyTo, CastEnds(now)
        cur = { from = now, before = math.min(before, now), gcd = GlobalEnds(now) }
        cur.block = Busy(now, to)
    elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
        if cur then
            busyTo = CastEnds(now)
            if cur.block then cur.block.to = busyTo; PlaceBlock(cur.block) end
        end
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        EndBusy(now)
        stopped = now
    else
        -- Effects that go off by themselves "succeed" too, but nobody asked for them.
        local cast, id = Plain(a), Number(b)
        local asked
        if cast then asked = sent[cast]; sent[cast] = nil
        else asked = now - sentHidden < 15; sentHidden = 0 end
        if not asked or Hidden(id) then return end
        AddIcon(now, id or b)
        if cur or now - stopped < 0.1 then return end       -- the end of a cast, which has been counted
        gcd:After(0, function()         -- the cooldown is there a moment after the cast
            local to = not cur and GlobalEnds(now)
            if to and to > now then Busy(now, to) end
        end)
    end
end)

local function Length(s) return s >= 60 and ("%d:%02d"):format(math.floor(s / 60), math.floor(s % 60)) or ("%d s"):format(math.floor(s + 0.5)) end

local function FightOver()
    local f = fight
    fight = nil
    if not f then return end
    local now = GetTime()
    local last = math.max(0, now - math.max(busyTo, f.start))
    local idle, longest, total = f.idle + last, math.max(f.longest, last), now - f.start
    if not gcd:Opt("summary") or total < MIN_FIGHT or not H.Where(gcd) then return end
    CF.Print(("casting or on the global cooldown for %d%% of %s. Idle for %s, the longest gap was %.1f s."):format(
        math.floor((1 - math.min(1, idle / total)) * 100 + 0.5), Length(total), Length(idle), longest), "Casts")
end

local function StyleTrack()
    local lanes = gcd:Opt("icons") and (gcd:Opt("stack") and 3 or 1) or 0
    local h = math.max(8, lanes * (gcd:Opt("size") + 2) + (gcd:Opt("bar") and gcd:Opt("barHeight") or 0))
    box:SetSize(gcd:Opt("width"), h)
    track:ClearAllPoints()
    track:SetPoint(Near(), box, Near(), 0, 0)
    track:SetSize(gcd:Opt("width"), h)
end

local function Sample(on)
    Clear()
    if not on then return end
    base = GetTime()
    for i, id in ipairs({ 133, 116, 2136, 122 }) do
        local at = base - gcd:Opt("window") * (0.1 + i * 0.18)
        if gcd:Opt("icons") then
            local e = { at = at, lane = 0, piece = table.remove(icons) or D.Icon(track) }
            shown[#shown + 1] = e
            PlaceIcon(e)
            e.piece:SetIcon(C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id))
            e.piece:SetAlpha(1)
            e.piece:Show()
        end
        if gcd:Opt("bar") then
            local e = { from = at, to = at + math.min(1.5, gcd:Opt("window") * 0.15), piece = table.remove(bars) or track:CreateTexture(nil, "ARTWORK") }
            blocks[#blocks + 1] = e
            PlaceBlock(e)
            e.piece:Show()
        end
    end
    box:Show()
end

gcd = CF:NewFeature("hud", {
    key = "gcd", label = "Recent casts", page = "casts", group = "Your casts",
    tip = "Your casts as icons moving along, so you see the gaps between them. The bar underneath is filled while you were casting or on the global cooldown.",
    options = H.WhereOptions({
        { key = "combat", label = "Only in combat", default = true },
        { key = "icons", label = "Show icons", default = true },
        { key = "size", label = "Icon size", kind = "stepper", min = 14, max = 60, step = 1, big = 5, default = 28, when = function(f) return f:Opt("icons") end },
        { key = "stack", label = "Lift an icon that would cover the last one", default = true, when = function(f) return f:Opt("icons") end },
        { key = "direction", label = "Icons move", kind = "choice", default = "left", choices = { { "left", "Left" }, { "right", "Right" } } },
        { key = "window", label = "Seconds shown", kind = "stepper", min = 3, max = 30, step = 1, big = 5, default = 8 },
        { key = "width", label = "Width", kind = "stepper", min = 100, max = 700, step = 10, big = 50, default = 280 },
        { key = "fade", label = "Fade from, % of the way", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 60 },
        { key = "bar", label = "Show the activity bar", default = true },
        { key = "barHeight", label = "Its height", kind = "stepper", min = 2, max = 20, step = 1, big = 5, default = 5, when = function(f) return f:Opt("bar") end },
        { key = "summary", label = "Say how much you did after a fight", default = false, tip = "One line in your chat, only for you, after fights of 10 seconds or more." },
        { key = "hidden", label = "Leave out", kind = "text", width = 260, default = "", placeholder = "Names or IDs, with commas" },
    }),
    events = {
        PLAYER_REGEN_DISABLED = function() fight = { start = GetTime(), idle = 0, longest = 0 } end,
        PLAYER_REGEN_ENABLED = FightOver,
        PLAYER_ENTERING_WORLD = function() fight = nil; busyTo = 0; wipe(sent); Clear() end,
    },
    Enable = function(f)
        if not box then
            box = CreateFrame("Frame", nil, UIParent)
            box:SetFrameStrata("LOW")
            box:EnableMouse(false)
            box:SetClipsChildren(true)
            box:Hide()
            track = CreateFrame("Frame", nil, box)
            CF.Layout.Register("hud.gcd", { frame = box, label = "Recent casts", default = { "CENTER", "CENTER", 0, -260 }, place = true,
                active = function() return f.active end, preview = Sample })
            W.OnSkinChanged(function() for _, e in ipairs(blocks) do PlaceBlock(e) end end)
        end
        StyleTrack()
        listen:Start()
    end,
    Disable = function()
        listen:Stop()
        fight, busyTo = nil, 0
        wipe(sent)
        Clear()
    end,
    Changed = function() Clear(); StyleTrack() end,
})

---------------------------------------------------------------------------
-- The focus's cast
---------------------------------------------------------------------------
-- Interrupts by class, the first one you know. Talents, runes and pets included.
local KICKS = {
    WARRIOR = { 6552, 72 }, ROGUE = { 1766 }, SHAMAN = { 8042 }, MAGE = { 2139 }, PRIEST = { 15487 },
    WARLOCK = { 19244 }, DRUID = { 410176, 16979 }, PALADIN = { 425609 },
}
local focus
local F = {}            -- box, body, bar..., and the cast: kind, start, stop, scaled (the mark can be placed)
local HOLD = 1          -- how long an interrupted cast stays

local function Known(id)
    local known = C_SpellBook and C_SpellBook.IsSpellKnown
    if known then
        local pet = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
        return known(id) or pet and known(id, pet) or false
    end
    return IsPlayerSpell and IsPlayerSpell(id) or false
end

local function FindKick()
    local own = strtrim(focus:Opt("kick"))
    F.kick = nil
    if not (C_Spell and C_Spell.GetSpellInfo) then return end
    if own ~= "" then
        local info = C_Spell.GetSpellInfo(tonumber(own) or own)
        F.kick = info and info.spellID
        return
    end
    for _, id in ipairs(KICKS[CLASS] or {}) do
        local name = C_Spell.GetSpellName(id)
        local info = name and C_Spell.GetSpellInfo(name)       -- by name, for the rank you know
        local rank = info and info.spellID or id
        if Known(rank) then F.kick = rank return end
    end
end

-- true, false, or nil when you have no interrupt or the game doesn't say.
local function KickReady()
    if not F.kick or not C_Spell.GetSpellCooldown then return nil end
    local ok, info = pcall(C_Spell.GetSpellCooldown, F.kick)
    info = ok and Plain(info)
    if not info then return nil end
    local active, global = Plain(info.isActive), Plain(info.isOnGCD)     -- these two are never hidden
    if active == nil then
        local dur = Number(info.duration)
        if not dur then return nil end
        return dur <= 1.5
    end
    return not active or global == true
end

-- fn(arg), or nil when it fails. What comes out may be hidden, so only its type is looked
-- at, here and wherever the answer is used.
local function Later(fn, arg)
    if not fn or type(arg) == "nil" then return nil end
    local ok, v = pcall(fn, arg)
    if ok then return v end
end
local function Remaining(d) return d:GetRemainingDuration() end
local function Total(d) return d:GetTotalDuration() end
local function Cooldown(id) return C_Spell.GetSpellCooldownDuration(id, true) end     -- without the global one
local function IsNumber(v) return type(v) == "number" end       -- true for a hidden number too

local function Fill(shield, base)
    local tex = F.bar.sb:GetStatusBarTexture()
    if CF.IsSecret(shield) then
        F.shield:SetAlphaFromBoolean(shield, focus:Opt("shield") and 1 or 0, 0)
        F.body:SetAlphaFromBoolean(shield, focus:Opt("hideShielded") and 0 or 1, 1)
        if tex and CreateColor then
            local g = focus:Opt("shieldColor")
            tex:SetVertexColorFromBoolean(shield, CreateColor(g[1], g[2], g[3], 1), CreateColor(base[1], base[2], base[3], 1))
        end
        return
    end
    F.shield:SetAlpha(shield and focus:Opt("shield") and 1 or 0)
    F.body:SetAlpha(shield and focus:Opt("hideShielded") and 0 or 1)
    if shield then base = focus:Opt("shieldColor") end
    F.bar.sb:SetStatusBarColor(base[1], base[2], base[3], 1)
    if tex then tex:SetVertexColor(base[1], base[2], base[3], 1) end
end

-- The color, and whether it shows at all, from what your interrupt is doing.
local function Care()
    F.ready = KickReady()
    F.box:SetAlpha(focus:Opt("hideNotReady") and F.ready == false and 0 or 1)
    Fill(F.uninterruptible, F.ready == false and focus:Opt("waitColor") or focus:Opt("color") or D.Look().accent)
    F.mark:SetShown(focus:Opt("mark") and F.ready == false and F.scaled or false)
    F.cooldown = nil
    if F.mark:IsShown() then F.cooldown = Later(Cooldown, F.kick) end
end

local nextCareful = 0
local function Animate()
    local now = GetTime()
    if F.held then
        local left = F.held - now
        if left <= 0 then F.box:SetScript("OnUpdate", nil); F.box:Hide(); F.held = nil return end
        F.box:SetAlpha(focus:Opt("fade") and math.min(1, left / (HOLD * 0.6)) or 1)
        return
    end
    if F.drive == "fill" then F.bar.sb:SetValue(now * 1000)
    elseif F.drive == "drain" then F.bar.sb:SetValue(F.stop - now * 1000) end
    if F.mark:IsShown() then
        local left = Later(Remaining, F.cooldown)
        if IsNumber(left) then F.mark:SetValue(left) else F.mark:Hide() end
    end
    if now < nextCareful then return end
    nextCareful = now + 0.1
    if (F.ready == false) ~= (KickReady() == false) then Care() end
    if not focus:Opt("time") then return end
    if Number(F.stop) then F.bar.value:SetText(H.Tenths(F.stop / 1000 - now))
    else
        local left = Later(Remaining, F.duration)
        if IsNumber(left) then F.bar.value:SetFormattedText("%.1f", left) end
    end
end

local function Hide()
    F.kind, F.held, F.duration, F.cooldown = nil, nil, nil, nil
    if F.box and not F.sample then F.box:SetScript("OnUpdate", nil); F.box:Hide() end
end

-- Asks what the focus is casting. Everything but "is there one" may be hidden.
local function Ask()
    if UnitCastingInfo then
        local ok, name, _, tex, start, stop, _, _, shield = pcall(UnitCastingInfo, "focus")
        if ok and type(name) ~= "nil" and IsNumber(start) and IsNumber(stop) then return "cast", name, tex, start, stop, shield end
    end
    if UnitChannelInfo then
        local ok, name, _, tex, start, stop, _, shield = pcall(UnitChannelInfo, "focus")
        if ok and type(name) ~= "nil" and IsNumber(start) and IsNumber(stop) then return "channel", name, tex, start, stop, shield end
    end
end

local function Show()
    if F.sample then return end
    local kind, name, tex, start, stop, shield = Ask()
    if not kind then return Hide() end
    local ok, foe = pcall(UnitCanAttack, "player", "focus")
    if focus:Opt("hideFriendly") and ok and Plain(foe) == false then return Hide() end
    local b = F.bar
    F.kind, F.held, F.start, F.stop, F.uninterruptible = kind, nil, start, stop, shield
    F.duration = Later(kind == "cast" and UnitCastingDuration or UnitChannelDuration, "focus")
    b.icon:SetTexture(tex)
    if focus:Opt("name") then b.label:SetText(name) else b.label:SetText("") end
    b.value:SetText("")

    -- A cast fills the bar and a channel empties it. Hidden times can't be subtracted, so
    -- then the client drives a channel's bar itself, or it fills like a cast.
    F.drive = "fill"
    if kind == "channel" and Number(start) and Number(stop) then
        F.drive = "drain"
        b.sb:SetMinMaxValues(0, stop - start)
    elseif kind == "channel" and type(F.duration) ~= "nil" and b.sb.SetTimerDuration and Enum.StatusBarTimerDirection
        and pcall(b.sb.SetTimerDuration, b.sb, F.duration, Enum.StatusBarInterpolation.Immediate, Enum.StatusBarTimerDirection.RemainingTime) then
        F.drive = "client"
    else
        b.sb:SetMinMaxValues(start, stop)
    end

    -- The mark's own bar goes on from the fill's edge, in the same scale: seconds.
    local drains = F.drive ~= "fill"
    local length
    if Number(start) and Number(stop) then length = (stop - start) / 1000 else length = Later(Total, F.duration) end
    local fill = b.sb:GetStatusBarTexture()
    F.scaled = fill and IsNumber(length) and true or false
    if F.scaled then
        F.mark:SetMinMaxValues(0, length)
        F.mark:SetReverseFill(drains)
        F.mark:ClearAllPoints()
        F.mark:SetPoint(drains and "RIGHT" or "LEFT", fill, "RIGHT")
        F.tick:ClearAllPoints()
        local edge = F.mark:GetStatusBarTexture()
        if edge then F.tick:SetPoint("CENTER", edge, drains and "LEFT" or "RIGHT") end
    end

    F.target:SetText("")
    if focus:Opt("target") and UnitSpellTargetName then
        local got, who = pcall(UnitSpellTargetName, "focus")
        if got and type(who) ~= "nil" then F.target:SetText(who) end
    end
    Care()
    nextCareful = 0
    F.box:Show()
    F.box:SetScript("OnUpdate", Animate)
    Animate()
end

local function Interrupted(guid)
    F.kind, F.duration, F.cooldown = nil, nil, nil
    F.held = GetTime() + HOLD
    F.mark:Hide()
    F.shield:SetAlpha(0)
    F.bar.sb:SetMinMaxValues(0, 1)
    F.bar.sb:SetValue(1)
    F.uninterruptible = nil
    Fill(false, { 0.75, 0.2, 0.2 })
    F.bar.value:SetText("")
    F.target:SetText("")
    F.box:Show()
    F.box:SetScript("OnUpdate", Animate)
    F.bar.label:SetText("Interrupted")
    if focus:Opt("who") and UnitNameFromGUID and type(guid) ~= "nil" then
        local ok, name = pcall(UnitNameFromGUID, guid)
        if ok and type(name) ~= "nil" and Plain(name) ~= "" then pcall(F.bar.label.SetFormattedText, F.bar.label, "Interrupted by %s", name) end
    end
end

local function Sound()
    local how = focus:Opt("sound")
    if how == "off" or not F.kind then return end
    if focus:Opt("soundReady") and F.ready ~= true then return end
    if Plain(F.uninterruptible) then return end         -- the game says it can't be stopped
    if how == "ping" then return PlaySound(SOUNDKIT.MAP_PING, "Master") end
    local voices = C_VoiceChat and C_VoiceChat.GetTtsVoices and C_VoiceChat.GetTtsVoices()
    local voice = voices and voices[1] and voices[1].voiceID
    if voice and C_VoiceChat.SpeakText then C_VoiceChat.SpeakText(voice, focus:Opt("speech"), 0, focus:Opt("volume"), true) end
end

local listenFocus = H.Listen({ "focus" }, { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" }, function(event, unit, _, _, guid)
    unit = Plain(unit)
    if unit and unit ~= "focus" or F.sample then return end
    -- A channel only stops. Whether somebody stopped it is known when the game openly says who.
    if event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" and (Plain(guid) or "") ~= "" then
        if F.kind or F.ended and GetTime() - F.ended < 0.2 then Interrupted(guid) end
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if F.kind then F.ended = GetTime(); Hide() end
    elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
        if F.kind then F.uninterruptible = event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE"; Care() end
    else
        Show()
        if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then Sound() end
    end
end)

local function StyleFocus()
    local w, h = focus:Opt("width"), focus:Opt("height")
    F.box:SetSize(w, h)
    F.bar:Style({ width = w, height = h, icon = focus:Opt("icon"), color = focus:Opt("color") })
    F.bar.label:SetPoint("LEFT", focus:Opt("shield") and h or 4, 0)
    F.mark:SetSize(w - (focus:Opt("icon") and h or 1) - 1, h - 2)
    F.mark:SetStatusBarColor(1, 1, 1, 0)
    local c = focus:Opt("markColor")
    F.tick:SetColorTexture(c[1], c[2], c[3], 1)
    F.tick:SetSize(2, h - 2)
    F.shield:SetSize(h - 4, h - 4)
    D.SetFont(F.target, D.Look(), math.max(9, math.min(14, h - 6)))
end

local function SampleFocus(on)
    F.sample = nil
    Hide()
    F.sample = on or nil
    if not on then return Show() end
    F.uninterruptible, F.scaled = nil, false
    F.bar.icon:SetTexture(136048)
    F.bar.label:SetText(focus:Opt("name") and "Focus cast" or "")
    F.bar.value:SetText(focus:Opt("time") and "1.2" or "")
    F.target:SetText(focus:Opt("target") and "Its target" or "")
    F.bar:Set(0.4)
    F.box:SetAlpha(1)
    F.mark:Hide()
    Fill(false, focus:Opt("color"))
    F.box:Show()
end

local function BuildFocus()
    F.box = CreateFrame("Frame", nil, UIParent)
    F.box:SetFrameStrata("MEDIUM")
    F.box:EnableMouse(false)
    F.box:Hide()
    F.body = CreateFrame("Frame", nil, F.box)       -- its opacity may be set from a hidden value, the box's never is
    F.body:SetAllPoints()
    F.bar = D.Bar(F.body)
    F.bar:SetPoint("CENTER")
    F.clip = CreateFrame("Frame", nil, F.bar.sb)
    F.clip:SetAllPoints()
    F.clip:SetClipsChildren(true)
    F.mark = CreateFrame("StatusBar", nil, F.clip)
    F.mark:SetStatusBarTexture(W.WHITE)
    F.tick = F.mark:CreateTexture(nil, "OVERLAY")
    F.mark:Hide()
    F.shield = F.bar.sb:CreateTexture(nil, "OVERLAY")
    F.shield:SetTexture("Interface\\PetBattles\\PetBattle-LockIcon")
    F.shield:SetPoint("LEFT", 2, 0)
    F.shield:SetAlpha(0)
    F.target = F.body:CreateFontString(nil, "OVERLAY")
    D.SetFont(F.target, D.Look(), 11)
    F.target:SetPoint("TOP", F.bar, "BOTTOM", 0, -2)
    CF.Layout.Register("hud.focusCast", { frame = F.box, label = "Focus cast bar", default = { "CENTER", "CENTER", 0, 160 }, place = true,
        active = function() return focus.active end, preview = SampleFocus })
    -- After the bar's own restyling, which gives the fill its plain color back.
    W.OnSkinChanged(function() if focus.active then StyleFocus(); if F.kind then Care() end end end)
end

local function WithSound(f) return f:Opt("sound") ~= "off" end
focus = CF:NewFeature("hud", {
    key = "focusCast", label = "Focus cast bar", page = "casts", group = "Your focus",
    tip = "What your focus is casting, with a line where your interrupt comes back: before the end, you can still stop it. "
        .. "Your interrupt counts as ready when it's off cooldown, whatever your range, stance or energy.",
    options = {
        { key = "icon", label = "Show the spell's icon", default = true },
        { key = "name", label = "Show its name", default = true },
        { key = "target", label = "Show who it's cast at", default = true },
        { key = "time", label = "Show the time left", default = true },
        { key = "shield", label = "Mark casts that can't be interrupted", default = true },
        { key = "who", label = "Show who interrupted it", default = true },
        { key = "fade", label = "Fade out after an interrupt", default = true },
        { key = "mark", label = "Mark when your interrupt is ready", default = true },
        { key = "kick", label = "Your interrupt", kind = "text", default = "", width = 180, placeholder = "Found by itself",
          tip = "A spell's name or ID, to use another one than your class's usual." },
        { key = "hideFriendly", label = "Hide friendly casts", default = true },
        { key = "hideShielded", label = "Hide casts that can't be interrupted", default = false },
        { key = "hideNotReady", label = "Hide while your interrupt is on cooldown", default = false },
        { key = "color", label = "Color", kind = "color", default = { 0.9, 0.65, 0.2 } },
        { key = "waitColor", label = "While your interrupt is on cooldown", kind = "color", default = { 0.45, 0.55, 0.75 } },
        { key = "shieldColor", label = "Can't be interrupted", kind = "color", default = { 0.5, 0.5, 0.5 } },
        { key = "markColor", label = "The interrupt mark", kind = "color", default = { 0.3, 1, 0.4 } },
        { key = "width", label = "Width", kind = "stepper", min = 100, max = 600, step = 5, big = 50, default = 260 },
        { key = "height", label = "Height", kind = "stepper", min = 12, max = 50, step = 1, big = 5, default = 22 },
        { key = "sound", label = "When it starts a cast", kind = "choice", default = "off",
          choices = { { "off", "Silent" }, { "ping", "Ping" }, { "speech", "Say it" } },
          tip = "Any cast: whether it can be interrupted is often hidden from addons in combat. Quiet when the game does say it can't be." },
        { key = "soundReady", label = "Only while your interrupt is ready", default = true, when = WithSound },
        { key = "speech", label = "Words to say", kind = "text", default = "Focus cast", width = 180, when = function(f) return f:Opt("sound") == "speech" end },
        { key = "volume", label = "Voice volume, %", kind = "stepper", min = 10, max = 100, step = 5, big = 20, default = 60,
          when = function(f) return f:Opt("sound") == "speech" end },
    },
    events = {
        PLAYER_FOCUS_CHANGED = function() Hide(); Show() end,
        SPELLS_CHANGED = function() FindKick(); if F.kind then Care() end end,
        SPELL_UPDATE_COOLDOWN = function() if F.kind then Care() end end,
        PLAYER_ENTERING_WORLD = Show,
    },
    Enable = function()
        if not F.box then BuildFocus() end
        FindKick()
        StyleFocus()
        listenFocus:Start()
        Show()
    end,
    Changed = function(_, option)
        if option == "kick" then FindKick() end
        StyleFocus()
        if F.sample then SampleFocus(true) else Show() end
    end,
    Disable = function()
        listenFocus:Stop()
        F.sample = nil
        Hide()
    end,
})
H.FocusCast = F

---------------------------------------------------------------------------
-- The spell queue window
---------------------------------------------------------------------------
-- How early a press counts for the next spell. The press has to reach the server before
-- the last spell is done, so the window needs your latency and some room for your fingers.
local QUEUE = "SpellQueueWindow"
local LEAST, MOST = 100, 400

local function Suggest(f)
    local latency = H.Latency()
    if not latency then return nil end
    return math.max(LEAST, math.min(MOST, math.floor((latency * 1000 + f:Opt("room")) / 10 + 0.5) * 10))
end

local function QueueWanted(f)
    local ms = f:Opt("ms")
    if f:Opt("mode") == "latency" then
        ms = Suggest(f)
        -- Latency wanders: small changes aren't worth following, and none is known right after login.
        if not ms or f.last and math.abs(ms - f.last) < 30 then ms = f.last end
    end
    f.last = ms
    return ms and { [QUEUE] = tostring(ms) } or {}
end
local function ApplyQueue(f) H.Hold(f, function() return QueueWanted(f) end) end

CF:NewFeature("hud", {
    key = "spellQueue", label = "Spell queue window", page = "casts", group = "Game settings",
    tip = "How long before a spell is done you can already press the next one. Longer leaves no gaps, shorter lets you change your mind later. "
        .. "Your own setting comes back when this is switched off.",
    options = {
        { key = "mode", label = "Set it", kind = "choice", default = "latency", choices = { { "latency", "From my latency" }, { "own", "Myself" } } },
        { key = "room", label = "Latency, plus thousandths of a second", kind = "stepper", min = 50, max = 300, step = 10, big = 50, default = 150,
          when = function(f) return f:Opt("mode") == "latency" end },
        { key = "ms", label = "Thousandths of a second", kind = "stepper", min = 0, max = MOST, step = 10, big = 50, default = 250,
          when = function(f) return f:Opt("mode") == "own" end },
        { key = "tell", label = "What fits me?", kind = "button", tip = "Your latency, what we'd suggest, and what it's set to now.",
          click = function(f)
              local latency, now = H.Latency(), tonumber(GetCVar(QUEUE))
              CF.Print(latency and ("your latency is %d, so %d fits. It's %s now."):format(latency * 1000 + 0.5, Suggest(f), now and ("%d"):format(now) or "unknown")
                  or "your latency isn't known yet. Try again in half a minute.", "Spell queue")
          end },
    },
    events = { PLAYER_ENTERING_WORLD = function(f) f:After(45, ApplyQueue) end },
    Enable = function(f)
        f.last = nil
        ApplyQueue(f)
        f:Every(300, function() if f:Opt("mode") == "latency" then ApplyQueue(f) end end)
    end,
    Changed = function(f) f.last = nil; ApplyQueue(f) end,
    Disable = function(f) f.last = nil; if f.db then ApplyQueue(f) end end,
})
