-- Progress: experience per hour and level history.
--
-- The session is this character's (M.char.rate), so it can go on after a reload:
--   { secs, xp, gains, quest, kill, explore, mins = { [minute] = { xp, quest } }, left }
-- secs is the time that counts; `left` is time() when we last looked.
-- Levels are for every character (M.db.levels[charKey], keyed like Time Played's):
--   { name, class, guid, ruleset, since, from, at = { [level] = { t, played, took, zone, est, tookEst } } }
-- at[15] is the moment level 15 was reached: `played` is /played then, `took` the
-- time spent on level 14; `est` and `tookEst` mark ones that aren't the server's.

local _, CF = ...
local W = CF.W
local P = CF.Progress
local M = CF.modules.progress
local Plain = CF.Plain

local CONTINUE = 10 * 60        -- a session goes on after a break of up to this long
local MIN_SECS, MIN_GAINS = 180, 3      -- before that a rate means nothing
local QUEST_SECS = 20 * 60      -- hand-ins count as earned over at least this long
local RECENT = 30               -- minutes

local rate, history             -- the two features

local function Say(msg) CF.Print(msg, "Progress") end

local function Number(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end

local function Level() return UnitLevel and Number(UnitLevel("player")) end

local function AtTop()
    if IsXPUserDisabled and Plain(IsXPUserDisabled()) then return true end
    local level, top = Level(), GetMaxPlayerLevel and Number(GetMaxPlayerLevel())
    return level and top and level >= top or false
end

---------------------------------------------------------------------------
-- Words
---------------------------------------------------------------------------
local function Time(secs)
    if secs < 60 then return "under 1m" end
    return CF.modules.played.Format(secs)
end

local function Count(n)
    local s = ("%d"):format(n + 0.5)
    local k
    repeat s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2") until k == 0
    return s
end

-- A clock time the way the game's own clock is set.
local function Clock(t, day)
    local h24 = not GetCVar or Plain(GetCVar("timeMgrUseMilitaryTime")) ~= "0"
    local s = h24 and date("%H:%M", t) or date("%I:%M %p", t):gsub("^0", ""):lower()
    return day and date("%a ", t) .. s or s
end

---------------------------------------------------------------------------
-- /played: the server's last answer, counted on. Shared by both features.
---------------------------------------------------------------------------
local played        -- { total, level, at = GetTime() }
local ding          -- the last level-up: { at = GetTime(), t = time(), level, total, took, zone }
local listening = 0

local function Played()
    if not played then return nil end
    local since = GetTime() - played.at
    return played.total + since, played.level and played.level + since
end

local function SetPlayed(total, level)
    total, level = Number(total), Number(level)
    if total then played = { total = total, level = level, at = GetTime() } end
end

local function OnPlayed(total, level)
    SetPlayed(total, level)
    CF.modules.played.Answered()
end

local function Listen(f)
    if listening == 0 then
        played = nil    -- nobody was listening: it may have missed a level
        SetPlayed(CF.modules.played.Current())
    end
    listening = listening + 1
    -- Time Played asks a few seconds after login. If it didn't, we do.
    f:After(10, function() if not played then CF.modules.played.Ask(false, true) end end)
end
local function StopListening() listening = math.max(0, listening - 1) end

-- Both features hear a level-up; the first one notes it. Returns nil to the second.
local function Ding(level)
    level = Number(level)
    local now = GetTime()
    if ding and ding.at == now and ding.level == level then return ding end
    local total, onLevel = Played()
    ding = { at = now, t = time(), level = level, total = total, took = onLevel, zone = GetRealZoneText and Plain(GetRealZoneText()) }
    if played then played = { total = total, level = 0, at = now } end
    return ding
end

---------------------------------------------------------------------------
-- The session
---------------------------------------------------------------------------
local S             -- M.char.rate
local base          -- { xp, max }: what the last reading was
local lastTick, away

local function NewSession()
    S = { secs = 0, xp = 0, gains = 0, quest = 0, kill = 0, explore = 0, mins = {}, left = time() }
    M.char.rate = S
end

local function Minute()
    local i = math.floor(S.secs / 60)
    local m = S.mins[i]
    if not m then
        m = { 0, 0 }
        S.mins[i] = m
        for old in pairs(S.mins) do if old <= i - RECENT then S.mins[old] = nil end end
    end
    return m
end

-- What was gained since the last reading. The bar starts over at a level-up, and
-- how long it is tells the levels apart.
local function Read()
    local now, need = P.XP()
    local gain
    if now then
        if base and need == base.max then gain = now - base.xp
        elseif base and need > base.max then gain = base.max - base.xp + now end
        base = { xp = now, max = need }
    elseif base and AtTop() and not (IsXPUserDisabled and Plain(IsXPUserDisabled())) then
        gain, base = base.max - base.xp, nil    -- the last level there is
    end
    if gain and gain > 0 then
        S.xp, S.gains = S.xp + gain, S.gains + 1
        local m = Minute()
        m[1] = m[1] + gain
    end
end

-- Level and experience don't change at the same moment, so it's read a little later.
local function ReadSoon(f)
    if f.reading then return end
    f.reading = true
    f:After(0.5, function() f.reading = nil; Read() end)
end

local function Tick(f)
    local now = GetTime()
    local afk = UnitIsAFK and UnitIsAFK("player")
    if not CF.IsSecret(afk) then away = afk and true or false end
    if not (away and f:Opt("skipAway")) then S.secs = S.secs + math.max(0, now - lastTick) end
    lastTick = now
    S.left = time()
end

-- Experience per hour and seconds to the next level, or nil until there's enough
-- to go on. A pile of quests handed in at once would look like a pace nobody
-- keeps, so quest rewards are spread over at least QUEST_SECS.
function P.Rate()
    if not (rate.active and S) then return nil end
    if S.secs < MIN_SECS or S.xp <= 0 or (S.gains < MIN_GAINS and S.secs < QUEST_SECS) then return nil end
    local xp, quest, secs = S.xp, S.quest, S.secs
    local first = math.floor(secs / 60) - RECENT + 1
    if rate:Opt("over") == "RECENT" and first > 0 then
        xp, quest, secs = 0, 0, secs - first * 60
        for i, m in pairs(S.mins) do
            if i >= first then xp, quest = xp + m[1], quest + m[2] end
        end
    end
    quest = math.min(quest, xp)
    local perHour = ((xp - quest) / secs + quest / math.max(secs, QUEST_SECS)) * 3600
    if perHour < 1 then return nil end
    local now, need = P.XP()
    return perHour, now and (need - now) / perHour * 3600 or nil
end

---------------------------------------------------------------------------
-- Where it came from
---------------------------------------------------------------------------
-- One of the game's messages as a pattern, and which capture its amount is: the
-- second value in it, wherever a language puts that.
local function MakePattern(text)
    local out, i, seq, caps, pick = { "^" }, 1, 0, 0, nil
    while i <= #text do
        local _, e, pos, kind = text:find("^%%(%d*)%$?([sd])", i)
        if e then
            seq = seq + 1
            if kind == "d" then
                caps = caps + 1
                out[#out + 1] = "(%d+)"
                if (tonumber(pos) or seq) == 2 then pick = caps end
            else
                out[#out + 1] = ".-"
            end
            i = e + 1
        else
            out[#out + 1] = text:sub(i, i):gsub("%p", "%%%0")
            i = i + 1
        end
    end
    return pick and { table.concat(out), pick }
end

local patterns = {}
local function Amount(msg, names)
    msg = Plain(msg)
    if type(msg) ~= "string" then return nil end
    for _, name in ipairs(names) do
        if patterns[name] == nil then
            patterns[name] = type(_G[name]) == "string" and MakePattern(_G[name]) or false
        end
        local p = patterns[name]
        local n = p and tonumber((select(p[2], msg:match(p[1]))))
        if n then return n end
    end
end

-- Only the ones that name what died: "You gain 50 experience" can be anything.
local KILLS = { "COMBATLOG_XPGAIN_FIRSTPERSON" }
for _, kind in ipairs({ "EXHAUSTION1", "EXHAUSTION2", "EXHAUSTION4", "EXHAUSTION5", "FIRSTPERSON" }) do
    for _, tail in ipairs({ "", "_GROUP", "_RAID" }) do KILLS[#KILLS + 1] = "COMBATLOG_XPGAIN_" .. kind .. tail end
end

local function Explored(f, msg)
    if AtTop() then return end
    local n = Amount(msg, { "ERR_ZONE_EXPLORED_XP" })
    -- It can come both as a line of chat and on screen.
    if not n or (f.explored == msg and GetTime() - f.exploredAt < 5) then return end
    f.explored, f.exploredAt = msg, GetTime()
    S.explore = S.explore + n
end

-- { label, amount }, biggest first. Whatever the game didn't put a name to is "other".
local function Sources()
    local list = { { "kills", S.kill }, { "quests", S.quest }, { "exploring", S.explore } }
    list[4] = { "other", math.max(0, S.xp - S.kill - S.quest - S.explore) }
    table.sort(list, function(a, b) return a[2] > b[2] end)
    while list[1] and list[#list][2] <= 0 do table.remove(list) end
    return list
end

local function SourceLine()
    local list, sum, words = Sources(), 0, {}
    for _, s in ipairs(list) do sum = sum + s[2] end
    for _, s in ipairs(list) do words[#words + 1] = ("%s %d%%"):format(s[1], s[2] / sum * 100 + 0.5) end
    return table.concat(words, ", ")
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
-- text(f) returns what goes on the right; nil shows a dash. top: still means
-- something at the highest level.
local LINES = {
    { key = "perHour", label = "XP per hour", default = true,
      text = function() local r = P.Rate(); return r and Count(r) end, sample = "12,400" },
    { key = "toLevel", label = "Next level in", default = true,
      text = function() local _, s = P.Rate(); return s and Time(s) end, sample = "1h 20m" },
    { key = "clock", label = "Level up around", default = true, tip = "The time of day you'd reach the next level at this pace.",
      text = function()
          local _, s = P.Rate()
          if s and s < 6 * 86400 then return Clock(time() + s, s > 86400 / 2) end
      end, sample = "21:40" },
    { key = "xp", label = "XP this session", default = true, top = true, text = function() return Count(S.xp) end, sample = "18,600" },
    { key = "length", label = "Session", optLabel = "Session length", default = true, top = true,
      text = function() return Time(S.secs) end, sample = "1h 30m" },
    { key = "sources", label = "From", optLabel = "Where the XP came from", default = false, top = true,
      tip = "How much was kills, quests and exploring.",
      text = function() return S.xp > 0 and SourceLine() or nil end, sample = "kills 70%, quests 30%" },
    { key = "levelTime", label = "Time on this level", default = false, top = true,
      text = function() local _, s = Played(); return s and Time(s) end, sample = "2h 5m" },
    { key = "played", label = "Time played", default = false, top = true,
      text = function() local s = Played(); return s and Time(s) end, sample = "3d 4h 10m" },
    { key = "now", label = "Time now", default = false, top = true, text = function() return Clock(time()) end, sample = "20:20" },
}

local win, preview, fighting

local function Draw(f)
    local top, size, y, left, right = AtTop(), f:Opt("size"), 6, 0, 0
    for i, l in ipairs(LINES) do
        local row = win.rows[i]
        local on = f:Opt(l.key) and (preview or l.top or not top)
        row.label:SetShown(on)
        row.value:SetShown(on)
        if on then
            row.label:SetText(l.label)
            row.value:SetText(preview and l.sample or l.text(f) or "-")
            row.label:SetPoint("TOPLEFT", 8, -y)
            row.value:SetPoint("TOPRIGHT", -8, -y)
            left = math.max(left, row.label:GetStringWidth())
            right = math.max(right, row.value:GetStringWidth())
            y = y + size + 4
        end
    end
    win.any = y > 6
    -- In steps, so it doesn't twitch with every digit.
    win:SetSize(math.ceil((left + right + 30) / 10) * 10, y + 4)
end

local function Visible(f)
    if not f.active then return false end
    if preview then return true end
    if not f:Opt("window") or not win.any then return false end
    if f:Opt("hideCombat") and fighting then return false end
    if f:Opt("hideRest") and IsResting and Plain(IsResting()) then return false end
    return not (f:Opt("hideTop") and AtTop())
end

local function Update(f)
    if not win then return end
    if f.active then Draw(f) end
    win:SetShown(Visible(f))
end

local function Restyle(f)
    local look, size = CF.Display.Look(), f:Opt("size")
    local a = f:Opt("opacity") / 100
    look.bg, look.border = { look.bg[1], look.bg[2], look.bg[3], a }, { 0, 0, 0, a }
    CF.Display.Paint(win, look)
    for _, row in ipairs(win.rows) do
        CF.Display.SetFont(row.label, look, size)
        CF.Display.SetFont(row.value, look, size)
        row.label:SetTextColor(0.7, 0.7, 0.7)
        row.value:SetTextColor(look.text[1], look.text[2], look.text[3])
    end
end

local function Reset(f)
    if not f.active then return end
    Read()      -- what came in just now belongs to the old one
    NewSession()
    Update(f)
end

local OpenHistory

local function Menu(f, owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then
        W.Confirm("Start the XP session over?", "Start over", function() Reset(f) end)
        return
    end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle("XP per hour")
        root:CreateButton("Start the session over", function() Reset(f) end)
        root:CreateButton("Level history", function() OpenHistory() end)
        root:CreateButton("Settings", function() CF.Open("progress", "rate") end)
        root:CreateButton("Hide this window", function()
            f:SetOpt("window", false)
            CF.RefreshCurrent()
            Say("still counting. Tick \"Show the window\" in /cf > Progress to bring it back.")
        end)
    end)
end

local function Tip(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("This session", 1, 1, 1)
    for _, s in ipairs(Sources()) do
        GameTooltip:AddDoubleLine(s[1]:sub(1, 1):upper() .. s[1]:sub(2), Count(s[2]) .. " XP", 0.8, 0.8, 0.8, 1, 1, 1)
    end
    if not P.Rate() and not AtTop() then
        GameTooltip:AddLine("The pace shows after a few minutes and a few gains.", 0.8, 0.8, 0.8, true)
    end
    GameTooltip:AddLine("Right-click to start over and more. Move it with /cf move.", 0.55, 0.55, 0.55, true)
    GameTooltip:Show()
end

local function MakeWindow(f)
    win = CreateFrame("Frame", "ConvrgeForeverXPRate", UIParent, "BackdropTemplate")
    win:SetFrameStrata("LOW")
    win:EnableMouse(true)
    win:SetScript("OnMouseUp", function(self, button)
        if button ~= "RightButton" then return end
        GameTooltip:Hide()
        Menu(f, self)
    end)
    win:SetScript("OnEnter", Tip)
    win:SetScript("OnLeave", GameTooltip_Hide)
    win.rows = {}
    for i in ipairs(LINES) do
        win.rows[i] = { label = W.Text(win, 12), value = W.Text(win, 12) }
        win.rows[i].value:SetJustifyH("RIGHT")
    end
    win:Hide()
    W.OnSkinChanged(function() if f.active then Restyle(f); Update(f) end end)
    Restyle(f)
    Draw(f)
    CF.Layout.Register("progress.rate", {
        frame = win, label = "XP per hour", default = { "TOPLEFT", "TOPLEFT", 20, -200 }, place = true, edge = "TOP",
        active = function() return f.active and f:Opt("window") end,
        preview = function(on) preview = on; Update(f) end,
    })
end

local options = {
    { key = "window", label = "Show the window", default = true,
      tip = "Without it, XP is still counted and the XP bar can show the pace." },
}
for _, l in ipairs(LINES) do
    options[#options + 1] = { key = l.key, label = l.optLabel or l.label, default = l.default, tip = l.tip }
end
for _, o in ipairs({
    { key = "over", label = "Pace over", kind = "choice", choices = { { "SESSION", "The whole session" }, { "RECENT", "The last 30 minutes" } },
      default = "SESSION" },
    { key = "skipAway", label = "Leave out time you're away", default = true, tip = "Time while you're marked as away doesn't count." },
    { key = "hideRest", label = "Hide while resting", default = false, tip = "In inns and cities." },
    { key = "hideCombat", label = "Hide in combat", default = false },
    { key = "hideTop", label = "Hide at the highest level", default = true },
    { key = "size", label = "Text size", kind = "stepper", min = 8, max = 30, step = 1, big = 4, default = 12 },
    { key = "opacity", label = "Background, %", kind = "stepper", min = 0, max = 100, step = 5, big = 25, default = 70 },
    { kind = "note", label = "A session goes on after a reload or a break of up to 10 minutes." },
    { label = "Start over", kind = "button", width = 100, click = Reset, when = function(f) return f.active end,
      tip = "Starts a new session. Right-clicking the window does it too." },
}) do options[#options + 1] = o end

rate = CF:NewFeature("progress", {
    key = "xpRate", label = "XP per hour", page = "rate",
    tip = "A small window with your pace this session and the time to your next level. It waits for a few minutes of play before it "
        .. "says anything, and one big quest hand-in won't throw it off.",
    options = options,
    events = {
        PLAYER_XP_UPDATE = ReadSoon,
        PLAYER_ENTERING_WORLD = ReadSoon,
        PLAYER_LEVEL_UP = function(f, level) Ding(level); ReadSoon(f) end,
        QUEST_TURNED_IN = function(_, _, xp)
            xp = Number(xp)
            if not xp or xp <= 0 or AtTop() then return end
            S.quest = S.quest + xp
            local m = Minute()
            m[2] = m[2] + xp
        end,
        CHAT_MSG_COMBAT_XP_GAIN = function(_, msg)
            S.kill = S.kill + (Amount(msg, KILLS) or 0)
        end,
        CHAT_MSG_SYSTEM = Explored,
        UI_INFO_MESSAGE = function(f, _, msg) Explored(f, msg) end,
        TIME_PLAYED_MSG = function(_, total, level) OnPlayed(total, level) end,
        PLAYER_REGEN_DISABLED = function(f) fighting = true; Update(f) end,
        PLAYER_REGEN_ENABLED = function(f) fighting = false; Update(f) end,
        PLAYER_UPDATE_RESTING = Update,
        PLAYER_LOGOUT = function(f) Read(); Tick(f) end,
    },
    Enable = function(f)
        S = M.char.rate
        local gap = type(S) == "table" and type(S.left) == "number" and time() - S.left
        if not gap or gap < 0 or gap > CONTINUE then NewSession() end
        base, f.reading, f.explored = nil, nil, nil
        lastTick, away, fighting = GetTime(), false, InCombatLockdown() and true or false
        Listen(f)
        ReadSoon(f)
        if win then Restyle(f) else MakeWindow(f) end
        Update(f)
        f:Every(1, function() Tick(f); Update(f) end)
    end,
    Changed = function(f) Restyle(f); Update(f) end,
    Disable = function(f)
        StopListening()
        Update(f)
    end,
})

---------------------------------------------------------------------------
-- Level history: recording
---------------------------------------------------------------------------
local function Levels()
    M.db.levels = M.db.levels or {}
    return M.db.levels
end

-- This character's record, made the first time.
local function Mine()
    local key = CF.modules.played.PlayerKey()
    if not key then return nil end
    local all = Levels()
    local guid = Plain(UnitGUID("player"))
    if not all[key] and guid then       -- renamed since
        for k, rec in pairs(all) do
            if rec.guid == guid then all[key], all[k] = rec, nil break end
        end
    end
    local rec = all[key]
    if not rec then
        rec = { since = time(), from = Level(), at = {} }
        all[key] = rec
    end
    local _, class = UnitClass("player")
    rec.name, rec.class = CF.PlayerName() or rec.name, Plain(class) or rec.class
    rec.guid, rec.ruleset = guid or rec.guid, CF.Ruleset() or rec.ruleset
    rec.from = rec.from or Level()
    return rec, key
end

local function UpdateHistory() end      -- filled in below

-- Works out what a level-up can say about itself; false while /played is still missing.
local function Settle(rec, d)
    local e, prev = rec.at[d.level], rec.at[d.level - 1]
    if d.total then
        e.played, e.took, e.est, e.tookEst = d.total, d.took, nil, nil
    else
        local now = Played()
        if now then     -- answered after the level-up: count back
            e.played, e.est, e.took, e.tookEst = now - (GetTime() - d.at), nil, nil, nil
        else
            -- Until then, what Time Played last saved for this character plus this session.
            local c = CF.modules.played.db.chars[CF.modules.played.PlayerKey() or ""]
            e.played = c and c.total and CF.modules.played.TimeOf(nil, c) + (d.at - history.started) or nil
            e.est = e.played and true or nil
        end
    end
    if not e.took and e.played and prev and prev.played and e.played >= prev.played then
        e.took = e.played - prev.played
        e.tookEst = (e.est or prev.est) and true or nil
    end
    return not e.est and e.played ~= nil
end

local function Announce(f, rec, level)
    local e = rec.at[level]
    if not (f:Opt("say") and e.took) then return end
    Say(("level %d took %s%s."):format(level - 1, e.tookEst and "about " or "", Time(e.took)))
end

local function Record(f, d)
    local rec = Mine()
    -- Only a level above the last one known: anything else isn't a level-up.
    if not rec or not d.level or (f.level and d.level <= f.level) then return end
    f.level = d.level
    local zone = d.zone ~= "" and d.zone or nil
    rec.at[d.level] = { t = d.t, zone = zone }
    f.pending = nil
    if Settle(rec, d) then
        Announce(f, rec, d.level)
    else
        f.pending = d
        CF.modules.played.Ask(false, true)
        f:After(8, function()
            if f.pending ~= d then return end   -- answered meanwhile
            f.pending = nil
            Announce(f, rec, d.level)
        end)
    end
    UpdateHistory()
end

---------------------------------------------------------------------------
-- Level history: the window
---------------------------------------------------------------------------
local MAX_SIDE = 4
local CHARS = { { 120, flex = true }, { 30, "RIGHT" } }
local ONE = { { 40, "RIGHT" }, { 120 }, { 110, "RIGHT" }, { 110, "RIGHT" }, { 120, flex = true } }
local SIDE = { { 40, "RIGHT" }, { 110, "RIGHT", flex = true }, { 110, "RIGHT" }, { 110, "RIGHT" }, { 110, "RIGHT" } }
local SHOWN = { { "ALL", "All" }, { "5", "Every 5" }, { "10", "Every 10" }, { "LAST", "Last 10" } }
local log

local function Colored(rec)
    local c = rec.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[rec.class]
    local name = rec.name or "?"
    return c and c.colorStr and "|c" .. c.colorStr .. name .. "|r" or name
end

local function About(secs, est) return secs and (est and "~" or "") .. Time(secs) or "-" end

-- Levels to list for some records, highest first.
local function Wanted(recs)
    local seen, list = {}, {}
    for _, rec in ipairs(recs) do
        for level in pairs(rec.at) do
            if not seen[level] then seen[level] = true; list[#list + 1] = level end
        end
    end
    table.sort(list, function(a, b) return a > b end)
    local how, out = history:Opt("shown"), {}
    local step = tonumber(how)
    for i, level in ipairs(list) do
        if step and level % step == 0 or how == "ALL" or how == "LAST" and i <= 10 then out[#out + 1] = level end
    end
    return out
end

local function Characters()
    local list = {}
    for key, rec in pairs(Levels()) do
        local top = rec.from or 0
        for level in pairs(rec.at) do top = math.max(top, level) end
        list[#list + 1] = { key = key, rec = rec, level = top }
    end
    table.sort(list, function(a, b)
        if a.level ~= b.level then return a.level > b.level end
        return a.key < b.key
    end)
    return list
end

local function LevelTip(level, rec)
    local e = rec.at[level]
    if not e then return end
    return function(tt)
        tt:SetText(("%s, level %d"):format(rec.name or "?", level), 1, 1, 1)
        tt:AddDoubleLine("Reached", date("%b %d %Y, ", e.t) .. Clock(e.t), 0.8, 0.8, 0.8, 1, 1, 1)
        tt:AddDoubleLine(("Level %d took"):format(level - 1), e.took and About(e.took, e.tookEst) or "not known", 0.8, 0.8, 0.8, 1, 1, 1)
        tt:AddDoubleLine("Time played then", e.played and About(e.played, e.est) or "not known", 0.8, 0.8, 0.8, 1, 1, 1)
        if e.zone then tt:AddDoubleLine("In", e.zone, 0.8, 0.8, 0.8, 1, 1, 1) end
        if e.est or e.tookEst then tt:AddLine("~ is worked out: the game hadn't told us /played then.", 0.6, 0.6, 0.6, true) end
    end
end

local function MakeLog()
    local w = CreateFrame("Frame", "ConvrgeForeverLevels", UIParent, "BackdropTemplate")
    w:SetSize(800, 440)
    w:SetPoint("CENTER")
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverLevels")
    w.side = {}         -- [charKey] = true: in the comparison

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Level History")
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 14, 34, nil, 14)

    w.view = W.Choice(w, "Show", { { "ONE", "One character" }, { "SIDE", "Side by side" } }, function() return w.mode or "ONE" end,
        function(v) w.mode = v end, function() w.Update() end)
    w.view:SetPoint("TOPLEFT", 14, -66)
    w.shown = W.Choice(w, "Levels", SHOWN, function() return history:Opt("shown") end, function(v) history:SetOpt("shown", v) end,
        function() w.Update(); CF.RefreshCurrent() end)
    w.shown:SetPoint("TOPLEFT", 330, -66)

    w.chars = W.List(w, CHARS, 20, 14)
    w.chars:SetPoint("TOPLEFT", 14, -118)
    w.chars:SetPoint("BOTTOMLEFT", 14, 44)
    w.chars:SetWidth(200)

    local function Right(frame, y, bottom)
        frame:SetPoint("TOPLEFT", 226, y)
        frame:SetPoint(bottom and "BOTTOMRIGHT" or "TOPRIGHT", -14, bottom or y)
    end
    w.oneHead = W.ListHeader(w, ONE, { "Level", "Reached", "Level before took", "Played then", "Zone" })
    Right(w.oneHead, -96)
    w.one = W.List(w, ONE, 20, 14)
    Right(w.one, -118, 44)
    w.sideHead = W.List(w, SIDE, 20, 1)     -- a list of one row, since the names in it change
    Right(w.sideHead, -96)
    w.sideList = W.List(w, SIDE, 20, 14)
    Right(w.sideList, -118, 44)

    w.forget = W.Button(w, "Forget this character", 160, 22, function()
        local key, rec = w.pick, w.pick and Levels()[w.pick]
        if not rec then return end
        W.Confirm(("Forget every level recorded for %s?"):format(rec.name or "?"), "Forget", function()
            Levels()[key] = nil
            w.pick, w.side[key] = nil, nil
            if history.active then Mine() end   -- the one you're on starts again from now
            w.Update()
        end)
    end)
    w.forget:SetPoint("BOTTOMLEFT", 14, 12)
    w.closing = W.Button(w, "Close", 90, 22, function() w:Hide() end)
    w.closing:SetPoint("BOTTOMRIGHT", -14, 12)

    local function UpdateOne(rec)
        local rows = {}
        for _, level in ipairs(rec and Wanted({ rec }) or {}) do
            local e = rec.at[level]
            rows[#rows + 1] = {
                cols = { level, date("%b %d, ", e.t) .. Clock(e.t), About(e.took, e.tookEst), About(e.played, e.est), e.zone or "-" },
                tip = LevelTip(level, rec),
            }
        end
        w.one:SetData(rows, rec and next(rec.at) and "None of the levels you chose to show." or "No level-ups recorded yet.")
    end

    local function UpdateSide(chars)
        local recs, names, rows = {}, { "Level" }, {}
        for _, c in ipairs(chars) do
            if w.side[c.key] then
                recs[#recs + 1] = c.rec
                names[#names + 1] = Colored(c.rec)
            end
        end
        for _, level in ipairs(Wanted(recs)) do
            local cols = { level }
            for i, rec in ipairs(recs) do
                local e = rec.at[level]
                cols[i + 1] = e and About(e.played, e.est) or "-"
            end
            rows[#rows + 1] = { cols = cols }
        end
        w.sideHead:SetData({ { cols = names, r = 0.55, g = 0.55, b = 0.55 } })
        w.sideList:SetData(rows, #recs == 0 and "Click characters on the left to compare them." or "No level-ups recorded yet.")
    end

    function w.Update()
        local chars, side = Characters(), w.mode == "SIDE"
        if not (w.pick and Levels()[w.pick]) then
            local mine = CF.modules.played.PlayerKey()
            w.pick = mine and Levels()[mine] and mine or chars[1] and chars[1].key
        end
        local n = 0
        for key in pairs(w.side) do if Levels()[key] then n = n + 1 else w.side[key] = nil end end
        if n == 0 and not w.chosen then
            for i = 1, math.min(MAX_SIDE, #chars) do w.side[chars[i].key] = true; n = n + 1 end
        end
        local rows = {}
        for i, c in ipairs(chars) do
            local key, rec = c.key, c.rec
            rows[i] = {
                cols = { Colored(rec), c.level > 0 and c.level or "-" },
                onClick = function()
                    if side then
                        w.chosen = true
                        if w.side[key] then w.side[key] = nil elseif n < MAX_SIDE then w.side[key] = true end
                    end
                    w.pick = key
                    w.Update()
                end,
                tip = function(tt)
                    tt:SetText(rec.name or "?", 1, 1, 1)
                    if rec.ruleset then tt:AddLine(CF.RulesetLabel(rec.ruleset), 0.8, 0.8, 0.8) end
                    tt:AddLine(("Recorded since %s, from level %s on."):format(date("%b %d %Y", rec.since), rec.from or "?"), 0.8, 0.8, 0.8, true)
                    if side then tt:AddLine(("Click to add or remove. Up to %d fit."):format(MAX_SIDE), 0.55, 0.55, 0.55) end
                end,
            }
            if side then rows[i].mark = w.side[key] else rows[i].mark = key == w.pick end
        end
        w.chars:SetData(rows, "Nobody yet.")

        local rec = w.pick and Levels()[w.pick]
        if side then
            w.hint:SetText("Time played when each level was reached. Only levels gained while this was on are listed. ~ is worked out.")
            UpdateSide(chars)
        else
            w.hint:SetText(not rec and "Switch Level history on to start recording. Levels you already have can't be looked up."
                or ("Recorded since %s, from level %s on. Levels from before that, or gained while this was off, can't be looked up. "
                    .. "~ is worked out."):format(date("%b %d %Y", rec.since), rec.from or "?"))
            UpdateOne(rec)
        end
        w.oneHead:SetShown(not side)
        w.one:SetShown(not side)
        w.sideHead:SetShown(side)
        w.sideList:SetShown(side)
        w.forget:SetShown(not side)
        w.forget:SetAlpha(rec and 1 or 0.4)
        w.view.Refresh()
        w.shown.Refresh()
    end
    return w
end

UpdateHistory = function() if log and log:IsShown() then log.Update() end end

function OpenHistory()
    if not log then
        log = MakeLog()
        P.levelWindow = log
    end
    W.ApplySkin(log)
    log:Show()
    log.Update()
end

history = CF:NewFeature("progress", {
    key = "levelHistory", label = "Level history", page = "rate",
    tip = "Remembers when and where each of your characters reached a level, and how long it took. It starts from when you switch it on: "
        .. "earlier levels can't be looked up.",
    options = {
        { key = "say", label = "Say how long a level took", default = true, tip = "In chat when you level up. Only you see it." },
        { key = "shown", label = "Levels shown", kind = "choice", choices = SHOWN, default = "ALL" },
        { label = "Open level history", kind = "button", width = 160, click = OpenHistory },
    },
    events = {
        PLAYER_LEVEL_UP = function(f, level)
            local d = Ding(level)
            if d.level then return Record(f, d) end
            f:After(1, function() d.level = Level(); Record(f, d) end)      -- it wouldn't say: look at the level itself
        end,
        TIME_PLAYED_MSG = function(f, total, level)
            OnPlayed(total, level)
            local d, rec = f.pending, Mine()
            if d and rec and rec.at[d.level] and Settle(rec, d) then
                f.pending = nil
                Announce(f, rec, d.level)
                UpdateHistory()
            end
        end,
        PLAYER_ENTERING_WORLD = function(f)     -- in case the name or level wasn't there at login
            Mine()
            f.level = f.level or Level()
        end,
    },
    Enable = function(f)
        f.started, f.pending, f.level = GetTime(), nil, Level()
        Listen(f)
        Mine()
        UpdateHistory()
    end,
    Changed = function() UpdateHistory() end,
    Disable = StopListening,
})
