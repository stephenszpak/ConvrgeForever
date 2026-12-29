-- BG Timers module: timer bars in battlegrounds.
--
--   Node captures   a bar per assaulted graveyard/tower/base, colored for the side taking it
--                   (from the map icons, C_AreaPoiInfo; AREA_POIS_UPDATED)
--   Final score     who wins, when, and the losing side's final score (score widget ticks)
--   AV NPC buffs    20-minute WoW Forever buff timer, with stacks = enemy towers still up
--   AV boss health  Drek'Thar, Vanndar and lieutenants, read from any unit that can see them
--                   and shared with other ConvrgeForever users in the battleground
--   Queues          estimated wait per queue (then time waited past it), time left to enter
--                   once it pops, and the countdown before the gates open
--   Flag carriers   who holds each flag in Warsong Gulch (click to target), plus the
--                   flag respawn timer after a capture
--
-- Account settings (CF.db.bg): size, growth, colors, position, and an on/off per feature.

local _, CF = ...
local W = CF.W
local D = CF.BG
local B = D.Bars
local T = D.TEXT
local C, GREEN, YELLOW, GREY = W.C, W.GREEN, W.YELLOW, W.GREY

local M = CF:NewModule("bg", {
    title = "PvP & BG Timers",
    short = "Battlegrounds, enemies nearby and kill on sight",
    description = "Timer bars in battlegrounds: node captures, final score, Alterac Valley bosses and buffs, Warsong flag carriers. Also your battleground results, the enemy team, enemies nearby and a kill on sight list.",
    settings = { point = "point", flagPoint = "point" },
    defaults = {
        style = "auto",   -- "auto" | "eui" | "plain"
        width = 220,
        height = 18,
        growUp = false,
        icons = true,
        colors = {
            alliance = { 0.15, 0.40, 1.00 },
            horde    = { 0.90, 0.15, 0.15 },
            other    = { 1.00, 0.75, 0.15 },
            queue    = { 0.60, 0.60, 0.60 },
        },
        -- point = { p, rp, x, y }, flagPoint = { p, rp, x, y }
        nodes = true,
        score = true,
        avBuffs = true,
        bosses = true,
        flags = true,
        respawn = true,
        queue = true,
        start = true,
        hideGameStart = false,
    },
})

local floor, max, min, abs, format = math.floor, math.max, math.min, math.abs, string.format
local GetTime = GetTime
local IsSecret = CF.IsSecret
local function Plain(v)
    if v ~= nil and IsSecret(v) then return nil end
    return v
end

local db
local zone          -- instance ID while inside a battleground, else nil
local unlocked = false
local events = CreateFrame("Frame")
local handlers = {}

local function On(event, fn)
    handlers[event] = fn
    events:RegisterEvent(event)
end
local function Off(event)
    handlers[event] = nil
    events:UnregisterEvent(event)
end
events:SetScript("OnEvent", function(_, event, ...)
    local fn = handlers[event]
    if fn then fn(...) end
end)

local function PoiIcon(index)
    if C_Minimap and C_Minimap.GetPOITextureCoords then
        local l, r, t, b = C_Minimap.GetPOITextureCoords(index)
        if l then return { D.POI_TEXTURE, l, r, t, b } end
    end
    return 134400
end

local function MySide()
    return UnitFactionGroup("player") == "Horde" and "horde" or "alliance"
end

---------------------------------------------------------------------------
-- Node captures
---------------------------------------------------------------------------
local nodeIcons, seeded = {}, false

-- Some clients report how long a timed map icon has left; use it when it makes sense.
local function SecondsLeft(poiID, cap)
    local fn = C_AreaPoiInfo.GetAreaPOISecondsLeft
    local left = fn and Plain(fn(poiID))
    if type(left) == "number" and left > 0 and left <= cap + 5 then return left end
end

local function ScanNodes()
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return end
    local cap = D.CAPTURE[zone] or D.DEFAULT_CAPTURE
    local first = not seeded
    seeded = true
    for _, poiID in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(map) or {}) do
        local info = C_AreaPoiInfo.GetAreaPOIInfo(map, poiID)
        local name, icon = info and Plain(info.name), info and Plain(info.textureIndex)
        -- A node gets a new POI ID when it changes hands, so it's tracked by name.
        if name and icon and nodeIcons[name] ~= icon then
            nodeIcons[name] = icon
            local side = D.CONTESTED[icon]
            if side then
                local left = SecondsLeft(poiID, cap)
                -- Assaults already running when we arrive only get a bar if the game says how long is left.
                if left or not first then
                    B.Start("node:" .. name, name, left or cap, PoiIcon(icon), side, cap)
                end
            else
                B.Stop("node:" .. name)
            end
        end
    end
end

local function StartNodes()
    nodeIcons, seeded = {}, false
    C_Timer.After(1, function() if zone and db.nodes then ScanNodes() end end)
end

---------------------------------------------------------------------------
-- Final score estimate
---------------------------------------------------------------------------
local score

local function ResetScore()
    score = { max = 0, alliance = {}, horde = {} }
end

-- Generic: learn each side's points per second from its last regular tick.
local function TrackTicks(s, value, now)
    if s.value == nil then s.value, s.t = value, now; return end
    if value == s.value then return end
    local gain, dt = value - s.value, now - s.t
    s.value, s.t = value, now
    if gain > 0 and gain <= D.FLAG_CAP_JUMP and dt >= 0.5 and dt <= 30 then
        s.interval = max(1, floor(dt + 0.5))
        s.rate = gain / s.interval
    elseif gain < 0 then
        s.rate = nil
    end
end

local function Rate(s, now)
    if not s.rate or not s.t then return 0 end
    if s.interval and now - s.t > s.interval * 2 + 1 then return 0 end   -- stopped ticking
    return s.rate
end

local function UpdateEstimate()
    local now = GetTime()
    local a, h, top = score.alliance, score.horde, score.max
    if not a.value or not h.value or top <= 0 then return end
    local ra, rh = Rate(a, now), Rate(h, now)
    local ta = ra > 0 and max(0, (top - a.value) / ra - (now - a.t)) or nil
    local th = rh > 0 and max(0, (top - h.value) / rh - (now - h.t)) or nil
    if not ta and not th then B.Stop("score"); return end

    local side, left, loser, loserRate
    if ta and (not th or ta < th - 0.5) then
        side, left, loser, loserRate = "alliance", ta, h, rh
    elseif th and (not ta or th < ta - 0.5) then
        side, left, loser, loserRate = "horde", th, a, ra
    else
        side, left = "other", ta
    end

    local label
    if side == "other" then
        label = format(T.finalScore, top, top)
    else
        local final = loser.value + loserRate * (left + now - loser.t)
        if score.step then final = score.step * floor(final / score.step) end
        final = max(0, min(floor(final), top - 1))
        label = side == "alliance" and format(T.finalScore, top, final) or format(T.finalScore, final, top)
    end

    local bar = B.Get("score")
    if bar and bar.labelText == label and bar.side == side and abs(B.Remaining(bar) - left) < 3 then return end
    local icon = side == "alliance" and 132486 or side == "horde" and 132485 or 136001
    if left > 0 then
        B.Start("score", label, left, icon, side)
    else
        B.Stop("score")
    end
end

-- Returns max, Alliance score, Horde score from a double status bar widget.
local function Score(widgetID)
    local get = C_UIWidgetManager.GetDoubleStatusBarWidgetVisualizationInfo
    local info = get and get(widgetID)
    if not info then return end
    local top, av, hv = Plain(info.leftBarMax), Plain(info.leftBarValue), Plain(info.rightBarValue)
    if type(top) ~= "number" or top <= 0 or type(av) ~= "number" or type(hv) ~= "number" then return end
    return top, av, hv
end

local function OnScoreWidget(info)
    local id = info and Plain(info.widgetID)
    if not id or not D.SCORE_WIDGETS[id] then return end
    local top, av, hv = Score(id)
    if not top then return end
    score.max = top
    local now = GetTime()
    TrackTicks(score.alliance, av, now)
    TrackTicks(score.horde, hv, now)
    UpdateEstimate()
end

-- Arathi Basin on WoW Forever: the rate comes from how many bases each side holds.
local function HeldBases(icons)
    local n = 0
    for _, icon in ipairs(icons or {}) do
        if Plain(icon.iconState) == 2 then n = n + 1 end
    end
    return n
end

local function OnABWidget(info)
    local id = info and Plain(info.widgetID)
    if id ~= D.AB_SCORE_WIDGET and id ~= D.AB_BASES_WIDGET then return end
    local top, av, hv = Score(D.AB_SCORE_WIDGET)
    local GetRow = C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo
    local row = GetRow and GetRow(D.AB_BASES_WIDGET)
    if not top or not row then return end
    score.max, score.step = top, D.AB_STEP
    local now = GetTime()
    local changed = false
    local function Side(s, value, bases)
        if value ~= s.value then
            s.t = now               -- it just ticked
            changed = true
        elseif bases ~= s.bases then
            s.t = now               -- the new rate counts from here
        end
        if bases ~= s.bases then changed = true end
        s.value, s.bases, s.rate, s.interval = value, bases, D.AB_RATE[bases], nil
        s.t = s.t or now
    end
    Side(score.alliance, av, HeldBases(row.leftIcons))
    Side(score.horde, hv, HeldBases(row.rightIcons))
    if changed or not B.Get("score") then UpdateEstimate() end
end

local function StartScore()
    ResetScore()
    if D.AB[zone] then
        On("UPDATE_UI_WIDGET", OnABWidget)
    else
        On("UPDATE_UI_WIDGET", OnScoreWidget)
    end
end

---------------------------------------------------------------------------
-- Alterac Valley: NPC buff timer
---------------------------------------------------------------------------
local buffStarted, buffEnemy

local function StandingEnemyTowers()
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return 4 end
    local destroyed = 0
    for _, poiID in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(map) or {}) do
        if D.AV_TOWERS[buffEnemy][poiID] then destroyed = destroyed + 1 end
    end
    return max(0, 4 - destroyed)
end

local function UpdateBuffStacks()
    local bar = B.Get("avbuff")
    if not bar then return end
    local stacks = StandingEnemyTowers()
    if stacks == 0 then
        B.Stop("avbuff")
    else
        local label = format(T.npcBuffs, stacks)
        if bar.labelText ~= label then
            bar.labelText = label
            bar.label:SetText(label)
        end
    end
end

local function CheckMatchState()
    local state = C_PvP.GetActiveMatchState and Plain(C_PvP.GetActiveMatchState())
    if state == 3 then   -- Enum.PvPMatchState.Engaged
        if buffStarted then return end
        buffStarted = true
        local elapsed = Plain(C_PvP.GetActiveMatchDuration and C_PvP.GetActiveMatchDuration()) or 0
        local left = D.AV_BUFF_TIME - elapsed
        local stacks = StandingEnemyTowers()
        if left > 0 and stacks > 0 then
            local icon = C_Spell.GetSpellTexture(D.AV_BUFF_SPELL[buffEnemy])
            B.Start("avbuff", format(T.npcBuffs, stacks), left, icon, buffEnemy, D.AV_BUFF_TIME)
        end
    elseif state == 0 or (state and state >= 4) then   -- inactive, post-round, complete
        B.Stop("avbuff")
    end
end

local function StartAVBuffs()
    if not (C_PvP and C_PvP.GetActiveMatchState) then return end
    buffStarted = false
    buffEnemy = MySide() == "horde" and "alliance" or "horde"
    On("PVP_MATCH_STATE_CHANGED", CheckMatchState)
    CheckMatchState()
end

---------------------------------------------------------------------------
-- Alterac Valley: boss health
---------------------------------------------------------------------------
local bossSeen, bossSent = {}, {}
local scanUnits

local function BuildUnits()
    scanUnits = { "target", "targettarget", "mouseover", "focus", "focustarget" }
    for i = 1, 40 do scanUnits[#scanUnits + 1] = "nameplate" .. i end
    for i = 1, 40 do scanUnits[#scanUnits + 1] = "raid" .. i .. "target" end
end

local function ShowBoss(npc, hp)
    local boss = D.AV_BOSSES[npc]
    if not boss then return end
    if hp <= 0 or hp >= 100 then
        B.Stop("boss:" .. npc)
        bossSeen[npc] = nil
        return
    end
    bossSeen[npc] = GetTime()
    B.Static("boss:" .. npc, boss.name, hp, boss.icon, boss.side)
end

local function ScanBosses()
    local now = GetTime()
    local seen = {}
    for _, unit in ipairs(scanUnits) do
        local guid = Plain(UnitGUID(unit))
        if guid then
            local npc = select(6, strsplit("-", guid))
            if npc and D.AV_BOSSES[npc] and not seen[npc] then
                local cur, top = Plain(UnitHealth(unit)), Plain(UnitHealthMax(unit))
                if type(cur) == "number" and type(top) == "number" and top > 0 then
                    seen[npc] = true
                    local hp = cur / top * 100
                    ShowBoss(npc, hp)
                    if (bossSent[npc] or 0) + 2 <= now and IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) then
                        bossSent[npc] = now
                        pcall(C_ChatInfo.SendAddonMessage, D.BOSS_PREFIX, format("%s:%.1f", npc, hp), "INSTANCE_CHAT")
                    end
                end
            end
        end
    end
    for npc, t in pairs(bossSeen) do
        if now - t > D.BOSS_TIMEOUT then
            bossSeen[npc] = nil
            B.Stop("boss:" .. npc)
        end
    end
end

local function OnBossMessage(prefix, msg, channel)
    if Plain(prefix) ~= D.BOSS_PREFIX or Plain(channel) ~= "INSTANCE_CHAT" then return end
    msg = Plain(msg)
    if type(msg) ~= "string" then return end
    local npc, hp = msg:match("^(%d+):([%d%.]+)$")
    hp = tonumber(hp)
    if npc and hp and hp >= 0 and hp <= 100 then ShowBoss(npc, hp) end
end

local bossTicker
local function StartBosses()
    if not scanUnits then BuildUnits() end
    bossSeen, bossSent = {}, {}
    C_ChatInfo.RegisterAddonMessagePrefix(D.BOSS_PREFIX)
    On("CHAT_MSG_ADDON", OnBossMessage)
    bossTicker = C_Timer.NewTicker(1, ScanBosses)
end

local function StopBosses()
    if bossTicker then bossTicker:Cancel(); bossTicker = nil end
end

---------------------------------------------------------------------------
-- Flag carriers (Warsong Gulch) and flag respawn
---------------------------------------------------------------------------
local carriers = {}     -- [flag side] = player name holding that flag
local classes = {}      -- [name] = class token, from the scoreboard
local pendingSecure = false

local flagFrame = CreateFrame("Frame", "ConvrgeBGFlags", UIParent, "BackdropTemplate")
flagFrame:SetSize(220, 40)
flagFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 260)
flagFrame:SetMovable(true)
flagFrame:SetClampedToScreen(true)
flagFrame:RegisterForDrag("LeftButton")
flagFrame:Hide()
flagFrame:SetScript("OnDragStart", function(self)
    if unlocked and not InCombatLockdown() then self:StartMoving() end
end)
flagFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    db.flagPoint = { p, rp, x, y }
end)

-- One clickable row per flag: clicking targets whoever carries it.
local flagRows = {}
for i, flag in ipairs({ "alliance", "horde" }) do
    local row = CreateFrame("Button", "ConvrgeBGFlag" .. i, flagFrame, "SecureActionButtonTemplate")
    row:RegisterForClicks("AnyUp", "AnyDown")
    row:SetAttribute("type", "macro")
    row.text = B.Font(row, 12)
    row.text:SetPoint("LEFT", 6, 0)
    row.text:SetPoint("RIGHT", -6, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    row:SetScript("OnDragStart", function() flagFrame:GetScript("OnDragStart")(flagFrame) end)
    row:SetScript("OnDragStop", function() flagFrame:GetScript("OnDragStop")(flagFrame) end)
    row:RegisterForDrag("LeftButton")
    row.flag = flag
    flagRows[i] = row
end

local function ShortName(name) return name and (name:match("^([^%-]+)") or name) end

local function ClassHex(name)
    local token = classes[name] or classes[ShortName(name)]
    local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    return c and c.colorStr and c.colorStr:sub(3) or "ffffff"
end

local function SideHex(side)
    local r, g, b = B.Color(side)
    return format("%02x%02x%02x", floor(r * 255), floor(g * 255), floor(b * 255))
end

-- Secure attributes can't change in combat; those wait for PLAYER_REGEN_ENABLED.
local function UpdateSecure()
    if InCombatLockdown() then pendingSecure = true; return end
    pendingSecure = false
    local show = unlocked or (zone and D.WSG[zone] and db.flags)
    for _, row in ipairs(flagRows) do
        local name = carriers[row.flag]
        row:SetAttribute("macrotext", name and ("/targetexact " .. name) or "")
    end
    if show then
        flagFrame:ClearAllPoints()
        local pt = db.flagPoint
        if pt then
            flagFrame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
        else
            flagFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 260)
        end
        local h = db.height + 2
        flagFrame:SetSize(db.width, h * 2 + 4)
        for i, row in ipairs(flagRows) do
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 2, -2 - (i - 1) * h)
            row:SetSize(db.width - 4, h)
        end
        flagFrame:EnableMouse(unlocked)
        flagFrame:Show()
    else
        flagFrame:Hide()
    end
end

local function UpdateFlagText()
    local look = B.Look()
    B.Paint(flagFrame, look)
    for _, row in ipairs(flagRows) do
        B.SetFont(row.text, look, math.max(9, math.min(16, db.height - 6)))
        local flag = row.flag
        local title = flag == "alliance" and T.allianceFlag or T.hordeFlag
        local name = carriers[flag]
        local who = name and C(ClassHex(name), ShortName(name)) or C(GREY, T.atBase)
        row.text:SetText(C(SideHex(flag), title) .. ": " .. who)
    end
end

local function SetCarrier(flag, name)
    carriers[flag] = name
    UpdateFlagText()
    UpdateSecure()
end

local function ReadScoreboard()
    if not (C_PvP and C_PvP.GetScoreInfo) then return end
    local n = Plain(GetNumBattlefieldScores and GetNumBattlefieldScores()) or 0
    for i = 1, n do
        local ok, info = pcall(C_PvP.GetScoreInfo, i)
        local name = ok and info and Plain(info.name)
        local token = ok and info and Plain(info.classToken)
        if name and token then
            classes[name] = token
            classes[ShortName(name)] = token
        end
    end
    UpdateFlagText()
end

-- "The Horde flag was picked up by Name!", "...dropped by Name!", "Name captured the Horde flag!",
-- "The Alliance Flag was returned to its base by Name!", "The flags are now placed at their bases."
local function OnBGMessage(msg)
    msg = Plain(msg)
    if type(msg) ~= "string" then return end
    local lower = msg:lower()
    local flag = lower:find("alliance flag", 1, true) and "alliance" or lower:find("horde flag", 1, true) and "horde"

    if lower:find("captured the", 1, true) then
        if db.respawn then
            B.Start("respawn", T.flagRespawn, D.FLAG_RESPAWN[zone], PoiIcon(D.FLAG_POI), "other")
        end
        carriers = {}
        UpdateFlagText()
        UpdateSecure()
        return
    end
    if not D.WSG[zone] then return end
    if lower:find("placed at their bases", 1, true) then
        carriers = {}
        UpdateFlagText()
        UpdateSecure()
        return
    end
    if not flag then return end
    local _, e = lower:find("picked up by ", 1, true)
    if e then
        local name = strtrim((msg:sub(e + 1):gsub("[!%.]+$", "")))
        if name ~= "" then SetCarrier(flag, name) end
    elseif lower:find("dropped by", 1, true) or lower:find("returned", 1, true) then
        SetCarrier(flag, nil)
    end
end

local function StartFlags()
    carriers, classes = {}, {}
    if not D.FLAG_RESPAWN[zone] then return end
    On("CHAT_MSG_BG_SYSTEM_ALLIANCE", OnBGMessage)
    On("CHAT_MSG_BG_SYSTEM_HORDE", OnBGMessage)
    On("CHAT_MSG_BG_SYSTEM_NEUTRAL", OnBGMessage)
    if D.WSG[zone] and db.flags then
        On("UPDATE_BATTLEFIELD_SCORE", ReadScoreboard)
        if RequestBattlefieldScoreData then RequestBattlefieldScoreData() end
    end
    UpdateFlagText()
    UpdateSecure()
end

---------------------------------------------------------------------------
-- Queues and the start countdown (these run everywhere, not only in battlegrounds)
---------------------------------------------------------------------------
local queueIcons   -- [battleground name] = icon, built on first use

local function QueueIcon(name)
    if not queueIcons then
        queueIcons = {}
        for id, icon in pairs(D.QUEUE_ICONS) do
            local zoneName = GetRealZoneText and Plain(GetRealZoneText(id))
            if zoneName and zoneName ~= "" then queueIcons[zoneName] = icon end
        end
        local get = C_PvP and C_PvP.GetBattlegroundInfo
        for i = 1, (get and GetNumBattlegroundTypes and GetNumBattlegroundTypes() or 0) do
            local ok, info = pcall(get, i)
            local n, icon = ok and info and Plain(info.name), ok and info and Plain(info.icon)
            if n and icon and icon ~= 0 then queueIcons[n] = icon end
        end
    end
    return queueIcons[name] or D.QUEUE_ICON_DEFAULT
end

local function QueueName(i)
    local status, name, _, _, _, queueType, gameType = GetBattlefieldStatus(i)
    status, name, queueType, gameType = Plain(status), Plain(name), Plain(queueType), Plain(gameType)
    if queueType == "ARENASKIRMISH" then name = format("%s (%d)", ARENA or "Arena", i) end
    return status, name or gameType or T.random
end

local function UpdateQueue(i)
    local key = "queue:" .. i
    local status, name = QueueName(i)
    if status == "confirm" then
        local left = Plain(GetBattlefieldPortExpiration(i))
        if type(left) == "number" and left > 0 then
            B.Start(key, format(T.enter, name), left, D.PORT_ICON, "other")
        end
    elseif status == "queued" and db.queue then
        local est = floor((Plain(GetBattlefieldEstimatedWaitTime(i)) or 0) / 1000)
        local waited = floor((Plain(GetBattlefieldTimeWaited(i)) or 0) / 1000)
        local left = est - waited
        local bar = B.Get(key)
        local icon = QueueIcon(name)
        if est > 0 and left > 1 then
            -- Only restart for real changes; the estimate wobbles a few seconds on every update.
            if not bar or not bar.expires or bar.labelText ~= name or abs(B.Remaining(bar) - left) > 10 then
                B.Start(key, name, left, icon, "queue", est, function(b)
                    B.Elapsed(key, name, b.expires - est, icon, "queue")   -- past the estimate: time waited
                end)
            end
        elseif not bar or not bar.since or bar.labelText ~= name then
            B.Elapsed(key, name, GetTime() - waited, icon, "queue")   -- no estimate (paused) or past it: time waited
        end
    else   -- "none", "active", "error"
        B.Stop(key)
    end
end

local function UpdateQueues()
    for i = 1, (GetMaxBattlefieldID and GetMaxBattlefieldID() or 3) do UpdateQueue(i) end
end

local function OnStartTimer(timerType, seconds, total)
    timerType, seconds, total = Plain(timerType), Plain(seconds), Plain(total)
    if timerType ~= D.PVP_START_TIMER or type(seconds) ~= "number" then return end
    if db.hideGameStart and TimerTracker and TimerTracker.timerList then
        for _, timer in ipairs(TimerTracker.timerList) do
            if timer.type == D.PVP_START_TIMER and timer.bar then timer.bar:Hide() end
        end
    end
    if not db.start then return end
    if seconds <= 0 then B.Stop("start"); return end
    local bar = B.Get("start")
    if not bar or abs(B.Remaining(bar) - seconds) > 1 then
        B.Start("start", T.battleBegins, seconds, D.START_ICON, "other", total)
    end
end

---------------------------------------------------------------------------
-- Zones
---------------------------------------------------------------------------
local ZONE_EVENTS = {
    "AREA_POIS_UPDATED", "UPDATE_UI_WIDGET", "PVP_MATCH_STATE_CHANGED", "CHAT_MSG_ADDON",
    "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_BG_SYSTEM_NEUTRAL",
    "UPDATE_BATTLEFIELD_SCORE",
}

local function LeaveZone()
    if not zone then return end
    zone = nil
    for _, e in ipairs(ZONE_EVENTS) do Off(e) end
    StopBosses()
    carriers = {}
    B.StopAllExcept("queue:")
    UpdateSecure()
end

-- Map icons drive both node timers and the AV buff stacks.
local function OnPOIs()
    if db.nodes then ScanNodes() end
    if D.AV[zone] and db.avBuffs then UpdateBuffStacks() end
end

local function EnterZone(id)
    if unlocked then M.SetUnlocked(false) end
    zone = id
    On("AREA_POIS_UPDATED", OnPOIs)
    if db.nodes then StartNodes() end
    if db.score then StartScore() end
    if D.AV[id] and db.avBuffs then StartAVBuffs() end
    if D.AV[id] and db.bosses then StartBosses() end
    StartFlags()
end

local function CheckZone()
    local _, instanceType, _, _, _, _, _, id = GetInstanceInfo()
    if instanceType == "pvp" and id then
        if zone ~= id then
            LeaveZone()
            EnterZone(id)
        end
    else
        LeaveZone()
    end
end

-- Turns features on or off mid-battleground after a settings change.
local function Restart()
    UpdateQueues()
    if zone then
        local id = zone
        LeaveZone()
        EnterZone(id)
    end
end

---------------------------------------------------------------------------
-- Unlock / test bars
---------------------------------------------------------------------------
function M.ShowTest()
    local cap = 60
    B.Start("test:1", "Stables", 42, PoiIcon(37), "alliance", cap)
    B.Start("test:2", "Gold Mine", 18, PoiIcon(19), "horde", cap)
    B.Start("test:3", format(T.finalScore, 2000, 1430), 185, 132486, "alliance")
    B.Start("test:4", T.flagRespawn, 9, PoiIcon(D.FLAG_POI), "other", 12)
    B.Start("test:6", "Warsong Gulch", 95, D.QUEUE_ICONS[489], "queue", 180)
    B.Static("test:5", "Drek'Thar", 64.5, 236452, "horde")
    carriers = { alliance = UnitName("player"), horde = nil }
    UpdateFlagText()
end

function M.SetUnlocked(on)
    if on and zone then
        CF.Print("Leave the battleground to move the bars.", "BG Timers")
        on = false
    end
    if on and InCombatLockdown() then
        CF.Print("Can't move the bars in combat.", "BG Timers")
        on = false
    end
    unlocked = on and true or false
    B.anchor:SetShown(unlocked)
    if unlocked then
        M.ShowTest()
    else
        B.StopMatching("test:")
        if not zone then carriers = {} end
        UpdateFlagText()
    end
    UpdateSecure()
end

function M.IsUnlocked() return unlocked end

local function ApplyLook()
    B.Apply()
    UpdateFlagText()
    UpdateSecure()
end

function M.ResetPosition()
    db.point, db.flagPoint = nil, nil
    ApplyLook()
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------
function M:OnLogin()
    db = self.db
    B.Init(db)
    On("PLAYER_ENTERING_WORLD", CheckZone)
    On("ZONE_CHANGED_NEW_AREA", CheckZone)
    On("PLAYER_REGEN_ENABLED", function() if pendingSecure then UpdateSecure() end end)
    On("UPDATE_BATTLEFIELD_STATUS", function(i)
        i = Plain(i)
        if i then UpdateQueue(i) else UpdateQueues() end
    end)
    On("START_TIMER", OnStartTimer)
    CF.Layout.Register("bg.bars", {
        frame = B.anchor, label = "BG Timers", default = { "CENTER", "CENTER", 0, 200 }, fixedSize = true,
        get = function() return db.point end, set = function(pt) db.point = pt end,
        preview = M.SetUnlocked,
        active = function() return not zone end,   -- the test bars would cover the real ones
    })
    CF.Layout.Register("bg.flags", {
        frame = flagFrame, label = "Flag carriers", default = { "CENTER", "CENTER", 0, 260 },
        get = function() return db.flagPoint end, set = function(pt) db.flagPoint = pt end,
        active = function() return not zone and db.flags end,
    })
    UpdateQueues()   -- queues survive a /reload
    W.OnSkinChanged(ApplyLook)   -- EllesmereUI's skin arrives at login and can change live
    CheckZone()
end

-- For the other files here: CF.BG.commands[word] = fn(rest), CF.BG.usage[#CF.BG.usage + 1] = "word  - what it does"
D.commands, D.usage = {}, {}

function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.*)$")
    if D.commands[word:lower()] then return D.commands[word:lower()](rest) end
    msg = strtrim(msg or ""):lower()
    if msg == "unlock" or msg == "move" or msg == "test" then
        M.SetUnlocked(true)
    elseif msg == "lock" then
        M.SetUnlocked(false)
    elseif msg == "reset" then
        M.ResetPosition()
        CF.Print("bar positions reset", "BG Timers")
    elseif msg == "help" then
        CF.Print("commands:", "BG Timers")
        print("   /cf bg  - open the BG Timers page")
        print("   /cf bg unlock | lock  - show test bars and move them, or lock them again")
        print("   /cf bg reset  - put the bars back in the middle of the screen")
        for _, line in ipairs(D.usage) do print("   /cf bg " .. line) end
    else
        CF.Open("bg")
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local function BuildPage(p)
    local function look() ApplyLook(); CF.RefreshCurrent() end
    local function feature() Restart(); CF.RefreshCurrent() end

    -- Left column: bars
    W.Header(p, "Bars"):SetPoint("TOPLEFT", 0, 0)
    p.items = {}
    local function Add(w, x, y) w:SetPoint("TOPLEFT", x, y); p.items[#p.items + 1] = w; return w end

    Add(W.Stepper(p, "Width", 100, 500, 5, 25, function() return db.width end,
        function(v) db.width = v end, look), 0, -26)
    Add(W.Stepper(p, "Height", 12, 40, 1, 4, function() return db.height end,
        function(v) db.height = v end, look), 0, -52)
    Add(W.Check(p, "Bars grow upward", function() return db.growUp end,
        function(v) db.growUp = v end, nil, look), 0, -82)
    Add(W.Check(p, "Show icons", function() return db.icons end,
        function(v) db.icons = v end, nil, look), 0, -106)

    local function Color(side)
        return function() local c = db.colors[side]; return c[1], c[2], c[3] end,
            function(r, g, b) db.colors[side] = { r, g, b } end
    end
    local ag, as = Color("alliance")
    local hg, hs = Color("horde")
    local og, os = Color("other")
    local qg, qs = Color("queue")
    Add(W.Swatch(p, "Alliance", ag, as, look), 0, -136)
    Add(W.Swatch(p, "Horde", hg, hs, look), 78, -136)
    Add(W.Swatch(p, "Other", og, os, look), 156, -136)
    Add(W.Swatch(p, "Queue", qg, qs, look), 234, -136)

    Add(W.Choice(p, "Style", { { "auto", "Auto" }, { "eui", "EUI" }, { "plain", "Plain" } },
        function() return db.style end, function(v) db.style = v end, look), 0, -164)
    p.styleNote = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.styleNote:SetPoint("TOPLEFT", 0, -190)
    p.styleNote:SetWidth(310)

    p.move = W.Button(p, "Unlock to move", 130, 24, function()
        M.SetUnlocked(not unlocked)
        CF.RefreshCurrent()
    end)
    p.move:SetPoint("TOPLEFT", 0, -214)
    W.Tooltip(p.move, "Shows test bars and the flag carrier frame. Drag the blue handle "
        .. "(and the flag frame) where you want them, then lock again.")
    local reset = W.Button(p, "Reset position", 120, 24, function() M.ResetPosition() end)
    reset:SetPoint("LEFT", p.move, "RIGHT", 8, 0)

    -- Right column: what to track
    local x = 320
    W.Header(p, "Timers"):SetPoint("TOPLEFT", x, 0)
    local function Feature(label, key, tip, y)
        Add(W.Check(p, label, function() return db[key] end, function(v) db[key] = v end, tip, feature), x, y)
    end
    Feature("Node captures", "nodes", "A bar for every graveyard, tower or base being assaulted, "
        .. "in the color of the side taking it.", -26)
    Feature("Final score estimate", "score", "Who will win, when, and the losing side's final score.", -50)
    Feature("Alterac Valley: NPC buffs", "avBuffs", "Counts down 20 minutes from the start. The number is "
        .. "how many enemy towers still stand.", -74)
    Feature("Alterac Valley: boss health", "bosses", "Drek'Thar, Vanndar and the lieutenants. Read from your "
        .. "target, nameplates and raid targets, and shared with other ConvrgeForever users in the battleground.", -98)
    Feature("Warsong Gulch: flag carriers", "flags", "Who holds each flag. Click a name to target that player "
        .. "(the click updates out of combat).", -122)
    Feature("Flag respawn timer", "respawn", "After a flag capture, counts down until the flags are back.", -146)
    Feature("Queue timers", "queue", "A bar per battleground queue: the estimated wait, then how long you've "
        .. "waited once you're past it. When the queue pops, a bar for the time left to enter.", -170)
    Feature("Battle start countdown", "start", "Counts down until the gates open.", -194)
    Feature("Hide the game's countdown", "hideGameStart", "Hides the big countdown in the middle of the "
        .. "screen before the gates open, so only the bar shows.", -218)

    -- Status
    W.Header(p, "Status"):SetPoint("TOPLEFT", 0, -256)
    p.status = W.Text(p, 12)
    W.Span(p.status, p, 0, 282, nil, 10)
    p.status:SetJustifyH("LEFT")

    local note = W.Text(p, 11, 0.55, 0.55, 0.55)
    -- Follows the status line down if that wraps.
    note:SetPoint("TOPLEFT", p.status, "BOTTOMLEFT", 0, -12)
    note:SetPoint("TOPRIGHT", p.status, "BOTTOMRIGHT", 0, -12)
    note:SetWordWrap(true)
    note:SetJustifyV("TOP")
    note:SetText("Bars show up on their own in battlegrounds and go away when you leave. "
        .. "Alliance timers use the Alliance color, Horde timers the Horde color, everything else Other. "
        .. "Boss health only appears while someone can see the boss. "
        .. "Commands: /cf bg unlock, /cf bg lock, /cf bg reset.")
end

local function RefreshPage(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    p.move.text:SetText(unlocked and "Lock" or "Unlock to move")
    local names = { eui = "EllesmereUI", plain = "ConvrgeForever's own look" }
    local using = B.StyleInUse()
    local text = "Using " .. names[using] .. "."
    if db.style ~= "auto" and db.style ~= using then
        text = C(YELLOW, names[db.style] .. " isn't running (or its skinning is off for ConvrgeForever). ") .. text
    end
    p.styleNote:SetText(text)
    if zone then
        local name = GetInstanceInfo() or "a battleground"
        p.status:SetText(C(GREEN, "In " .. name) .. C(GREY, ("   ·   %d bar%s"):format(B.Count(), B.Count() == 1 and "" or "s")))
    elseif unlocked then
        p.status:SetText(C(YELLOW, "Unlocked: drag the bars, then press Lock."))
    else
        p.status:SetText(C(GREY, "Not in a battleground."))
    end
end

M.pages = {
    { key = "bg", label = "BG Timers", build = BuildPage, refresh = RefreshPage, live = true },
}
