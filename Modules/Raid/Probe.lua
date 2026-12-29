-- The fight probe: a recorder for a raid night. The client hides much of what happens in a fight from addons, and
-- which values exactly differs by unit, spell and place. This writes down what could be read, so that later raid
-- features are built on what's really there. Recording is here; the text, what's kept and the pages are in ProbeText.lua.
--
-- It only counts: how often an event came, and per value whether it could be read, was hidden, was missing, or asking
-- for it was refused. Of what it reads it keeps numbers only: spell and creature IDs, times and lengths. Never chat,
-- names of players or their GUIDs. Nothing hidden is ever saved or compared; hidden values are only handed to frames
-- nobody sees, to learn whether the client would draw them. It hooks nothing and changes nothing of the game's.
--
--   P = CF.Raid.Probe
--   P.Start(kind, def), P.Finish(why)   kind = "boss" | "fight" (no encounter told us) | "bg" | "out" (just walked in) | "test"
--   P.Recording()                        the record being made, or nil
--   P.Store()                            the saved table (ProbeText.lua)
--
-- Saved while it's recording: ConvrgeForeverDB.raid.probe.open, the record itself (below), so a reload loses nothing.
--   ev[event][kind]  = { times, then value, hidden, missing for each field }
--   sm[kind][what]   = { value, hidden, missing, refused }      asked every two seconds
--   yn[question]     = { yes, no, hidden, no answer }
--   draw[what]       = "ok" or why not                          ids[kind][spell ID] = times

local _, CF = ...
local IsSecret = CF.IsSecret
local M, R = CF.modules.raid, CF.Raid

local P = {}
R.Probe = P

local PREFIX = "CVRGEPROBE"
local TICK, SHORT = 2, 15             -- seconds between looks; shorter fights aren't kept
local MAX_LIST, MAX_IDS = 40, 40

local f                               -- the feature
local r                               -- the record being made
local ticker, ears, dirty
local last = {}                       -- last[unit] = when that group member last finished a cast
local kinds, plates, group, turn = {}, {}, {}, 0
local floor = math.floor

local function Now() return floor((GetTime() - r.t0) * 10 + 0.5) / 10 end
local function Num(v) if not IsSecret(v) and type(v) == "number" then return v end end
local function Short(v) v = Num(v); return v and floor(v * 10 + 0.5) / 10 end
local function Push(list, v) if #list < MAX_LIST then list[#list + 1] = v; return v end end

-- 1 readable, 2 hidden, 3 missing
local function State(v)
    if IsSecret(v) then return 2 end
    return v == nil and 3 or 1
end
local function None(v) return not IsSecret(v) and v == nil end      -- a hidden value isn't even compared with nil

---------------------------------------------------------------------------
-- What went wrong, without anything that could be a name
---------------------------------------------------------------------------
local function HasName(text)
    for i = 0, #group do
        local ok, a, b = pcall(UnitName, i == 0 and "player" or group[i])
        for _, v in ipairs({ ok and CF.Plain(a) or false, ok and CF.Plain(b) or false }) do
            if type(v) == "string" and #v > 1 and text:find(v, 1, true) then return true end
        end
    end
end

local function Why(err)
    if IsSecret(err) or type(err) ~= "string" then return "hidden reason" end
    err = err:gsub("^[^\n]-:%d+: ", ""):gsub("\n.*", ""):gsub("|", "/")
    if not err:find("^attempt to") then err = err:gsub("'[^']*'", "'..'"):gsub('"[^"]*"', '".."') end      -- Lua's own quote our code
    if HasName(err) then return "reason left out" end
    return (err:sub(1, 80):gsub("[%c;]", " "))
end

local function Bad(where, err)
    local b = r and r.bad[where]
    if b then b[1] = b[1] + 1
    elseif r then r.bad[where] = { 1, Why(err) } end
end

---------------------------------------------------------------------------
-- Counting
---------------------------------------------------------------------------
-- nf fields, taken from the arguments one after another
local function Count(event, kind, nf, ...)
    local by = r.ev[event]
    if not by then by = {}; r.ev[event] = by end
    local c = by[kind]
    if not c then
        c = { 0 }
        for i = 2, nf * 3 + 1 do c[i] = 0 end
        by[kind] = c
    end
    c[1] = c[1] + 1
    for i = 1, nf do
        local at = (i - 1) * 3 + 1 + State((select(i, ...)))
        c[at] = c[at] + 1
    end
end

local function Cell(g, what)
    local c = g[what]
    if not c then c = { 0, 0, 0, 0 }; g[what] = c end
    return c
end
local function Mark(g, what, state) local c = Cell(g, what); c[state] = c[state] + 1 end

-- Asks once and counts what came of it. Returns the first value; it may be hidden.
local function Took(g, what, ok, v)
    Mark(g, what, ok and State(v) or 4)
    if ok then return v end
end
local function One(g, what, fn, ...)
    if type(fn) ~= "function" then return nil end
    return Took(g, what, pcall(fn, ...))
end

local function YesNo(what, fn, ...)
    if type(fn) ~= "function" then return end
    local ok, v = pcall(fn, ...)
    local c = r.yn[what]
    if not c then c = { 0, 0, 0, 0 }; r.yn[what] = c end
    local at = not ok and 4 or IsSecret(v) and 3 or v == nil and 4 or v and 1 or 2
    c[at] = c[at] + 1
end

local function KeepID(kind, id)
    id = Num(id)
    if not id then return end
    local t = r.ids[kind]
    if not t then t = { n = 0 }; r.ids[kind] = t end
    if t[id] then t[id] = t[id] + 1
    elseif t.n < MAX_IDS then t[id] = 1; t.n = t.n + 1 end
end

---------------------------------------------------------------------------
-- Would the client draw it: hidden values handed to frames nobody sees, once per kind of value and record
---------------------------------------------------------------------------
local stage
local function Stage()
    if stage then return stage end
    local s = CreateFrame("Frame", nil, UIParent)
    s:Hide()
    s:SetSize(10, 10)
    s.text = s:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    s.tex = s:CreateTexture(nil, "ARTWORK")
    s.bar = CreateFrame("StatusBar", nil, s)
    s.cd = CreateFrame("Cooldown", nil, s, "CooldownFrameTemplate")
    if C_CurveUtil and C_CurveUtil.CreateCurve then
        pcall(function()
            local c = C_CurveUtil.CreateCurve()
            c:AddPoint(0, 0); c:AddPoint(1, 1)
            s.curve = c
        end)
    end
    stage = s
    return s
end

local DRAW = {
    text = function(s, v) s.text:SetText(v) end,
    line = function(s, v) s.text:SetFormattedText("Next: %s", v) end,
    join = function(s, v) s.text:SetText("Next: " .. v) end,
    icon = function(s, v) s.tex:SetTexture(v) end,
    bar = function(s, v) s.bar:SetMinMaxValues(0, 100); s.bar:SetValue(v) end,
    full = function(s, v) s.bar:SetMinMaxValues(0, v) end,
    show = function(s, v) s.tex:SetAlphaFromBoolean(v, 1, 0.3) end,
    sweep = function(s, v) s.cd:SetCooldownFromDurationObject(v) end,
    timer = function(s, v) s.bar:SetTimerDuration(v) end,
    -- from a hidden spell ID
    spellIcon = function(s, v) s.tex:SetTexture((C_Spell.GetSpellTexture(v))) end,
    spellName = function(s, v) s.text:SetText((C_Spell.GetSpellName(v))) end,
    spellBig = function(s, v) s.tex:SetAlphaFromBoolean(C_Spell.IsSpellImportant(v), 1, 0.3) end,
    -- from a hidden GUID
    guidName = function(s, v) s.text:SetText((UnitNameFromGUID(v))) end,
    guidClass = function(s, v)
        local _, class = UnitClassFromGUID(v)
        s.tex:SetVertexColor(C_ClassColor.GetClassColor(class):GetRGB())
    end,
}
local function Draw(what, how, v)
    if None(v) then return end
    local key = DRAW[how .. "|" .. what]
    if not key then key = what .. ">" .. how; DRAW[how .. "|" .. what] = key end
    if r.draw[key] then return end
    local ok, err = pcall(DRAW[how], Stage(), v)
    r.draw[key] = ok and "ok" or Why(err)
end
-- hows: which ways to try when the value is hidden
local function Hidden(what, v, a, b, c)
    if not IsSecret(v) then return end
    Draw(what, a, v)
    if b then Draw(what, b, v) end
    if c then Draw(what, c, v) end
end

-- Duration objects: is there one, does it hold hidden times, would a sweep and a bar take it
local function Duration(g, what, fn, ...)
    local d = One(g, what, fn, ...)
    if IsSecret(d) or d == nil then return end
    Draw(what, "sweep", d)
    Draw(what, "timer", d)
    local keys = P.durations
    local key = keys[what]
    if not key then key = { what .. ".hides", what .. ".left" }; keys[what] = key end
    YesNo(key[1], d.HasSecretValues, d)
    One(g, key[2], d.GetRemainingDuration, d)
end
P.durations = {}

---------------------------------------------------------------------------
-- Who's who
---------------------------------------------------------------------------
local function Same(a, b)      -- by GUID: comparing unit tokens is restricted in instances
    local x, y = CF.Plain(UnitGUID(a)), CF.Plain(UnitGUID(b))
    return x ~= nil and x == y
end

local TARGET = {}              -- "boss1" -> "boss1target"
for i = 1, 8 do TARGET["boss" .. i] = "boss" .. i .. "target" end
for i = 1, 40 do TARGET["nameplate" .. i] = "nameplate" .. i .. "target" end
TARGET.target, TARGET.focus = "targettarget", "focustarget"

local PARTY, RAID, PLATE = {}, {}, {}
for i = 1, 4 do PARTY[i] = "party" .. i end
for i = 1, 40 do RAID[i], PLATE[i] = "raid" .. i, "nameplate" .. i end

-- Listens to a few units by name: does that work where the event itself hides who it's about?
local FILTERED = { UNIT_SPELLCAST_START = "start", UNIT_SPELLCAST_SUCCEEDED = "done", UNIT_SPELLCAST_INTERRUPTED = "stopped" }
local filters = {}
local function Filter(kind, a, b, c, d)
    local e = filters[kind]
    if not e then
        e = CreateFrame("Frame")
        e:SetScript("OnEvent", function(_, event)
            if not r then return end
            local t = r.filtered[kind]
            if not t then t = {}; r.filtered[kind] = t end
            local key = FILTERED[event]
            t[key] = (t[key] or 0) + 1
        end)
        filters[kind] = e
    end
    e:UnregisterAllEvents()
    if not a then return end
    for event in pairs(FILTERED) do
        local ok, err = pcall(e.RegisterUnitEvent, e, event, a, b, c, d)
        if not ok then Bad("RegisterUnitEvent", err) end
    end
end

local function Roster()
    dirty = nil
    wipe(group)
    for i = 1, 4 do kinds[PARTY[i]] = nil end
    for i = 1, 40 do kinds[RAID[i]] = nil end
    kinds.player, kinds.pet, kinds.vehicle = "me", "pet", "pet"
    local raid = R.Ask(IsInRaid)
    for i = 1, raid and 40 or 4 do
        local u = (raid and RAID or PARTY)[i]
        if R.Ask(UnitExists, u) then
            if Same(u, "player") then kinds[u] = "self"      -- the same casts again: not counted as someone else's
            else kinds[u] = "group"; group[#group + 1] = u end
        end
    end
    if raid then for i = 1, 4 do kinds[PARTY[i]] = "self" end end
    r.group = math.max(r.group or 0, #group)
    -- unpack stops at the first nil, and so does the game.
    Filter("group", group[1], group[2], group[3], group[4])
end

-- Friends as target, focus or nameplate would spoil the counts of what enemies let us see.
local function Enemies()
    kinds.target = R.Ask(UnitCanAttack, "player", "target") and "target" or "other"
    kinds.focus = R.Ask(UnitCanAttack, "player", "focus") and "focus" or "other"
end
local function Plate(u) kinds[u] = R.Ask(UnitCanAttack, "player", u) and "plate" or "other" end

for i = 1, 8 do kinds["boss" .. i] = "boss" end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local CAST = { "guid", "spell", "bar" }
local CUT = { "guid", "spell", "by", "bar" }
local ENEMY = { boss = true, target = true, focus = true, plate = true, hidden = true }
P.NEAR = 0.3

-- Something was interrupted: can we tell by whom, and if not, who of us finished a cast at that moment?
local function Interrupted(kind, by)
    local now, k = GetTime(), r.kick
    if None(by) or not ENEMY[kind] or P.kickAt == now then return end
    P.kickAt = now
    k.n = (k.n or 0) + 1
    Took(k.sm, "by", true, by)
    local unit = One(k.sm, "unit", UnitTokenFromGUID, by)
    One(k.sm, "class", UnitClassFromGUID, by)
    One(k.sm, "name", UnitNameFromGUID, by)
    One(k.sm, "inGroup", C_PartyInfo and C_PartyInfo.IsGUIDInGroup, by)
    if IsSecret(by) then Draw("by", "guidName", by); Draw("by", "guidClass", by) end
    if not IsSecret(unit) and unit ~= nil then
        local who = kinds[unit] == "self" and "me" or kinds[unit] or "other"
        k[who] = (k[who] or 0) + 1
    end
    local near = 0
    for _, at in pairs(last) do if now - at <= P.NEAR then near = near + 1 end end
    local key = near == 0 and "near0" or near == 1 and "near1" or "near2"
    k[key] = (k[key] or 0) + 1
    if last.player and now - last.player <= P.NEAR then k.mine = (k.mine or 0) + 1 end
end

local function Started(kind, unit, _, spell)
    KeepID(kind, spell)
    if kind == "boss" then
        Hidden("spell", spell, "spellIcon", "spellName", "spellBig")
        Push(r.casts, { Now(), Num(spell) or 0 })
    end
end
local function Done(kind, unit, _, spell)
    KeepID(kind, spell)
    if kind == "me" then
        P.mySpell = Num(spell) or P.mySpell
        last.player = GetTime()
    elseif kind == "group" then last[unit] = GetTime()
    elseif kind == "hidden" or kind == "boss" then Hidden("spell", spell, "spellIcon", "spellName", "spellBig") end
end
local function Cut(kind, unit, _, spell, by) KeepID(kind, spell); Interrupted(kind, by) end

local function Aura(kind, unit, info)
    if IsSecret(info) or type(info) ~= "table" then return end
    local full, added, gone, changed = info.isFullUpdate, info.addedAuras, info.removedAuraInstanceIDs, info.updatedAuraInstanceIDs
    Count("aura.info", kind, 4, full, added, gone, changed)
    if IsSecret(added) or type(added) ~= "table" then return end
    local a = added[1]
    if IsSecret(a) or type(a) ~= "table" then return end
    Count("aura.new", kind, 6, a.auraInstanceID, a.spellId, a.sourceUnit, a.duration, a.applications, a.isHarmful)
end

local lines = {}               -- the timeline's events by ID, while recording
local function TimelineFields(g, info)
    if IsSecret(info) or type(info) ~= "table" then return Mark(g, "info", State(info)) end
    for _, k in ipairs(P.TIMELINE) do Mark(g, k, State(info[k])) end
end
P.TIMELINE = { "id", "source", "duration", "maxQueueDuration", "spellName", "spellID", "iconFileID", "severity", "icons", "isApproximate" }

local function TimelineAdded(_, info)
    TimelineFields(r.timeline, info)
    if IsSecret(info) or type(info) ~= "table" then return end
    Hidden("tl.name", info.spellName, "text", "line")
    Hidden("tl.icon", info.iconFileID, "icon")
    Hidden("tl.spell", info.spellID, "spellIcon", "spellName")
    local e = Push(r.tl, { Now(), Short(info.duration) or -1, Num(info.source) or -1, Num(info.severity) or -1, Num(info.spellID) or 0 })
    local id, T = Num(info.id), C_EncounterTimeline
    if not (id and T) then return end
    lines[id] = e
    TimelineFields(r.timelineAsk, One(r.timelineAsk, "asked", T.GetEventInfo, id))
    One(r.timelineAsk, "timeRemaining", T.GetEventTimeRemaining, id)
    Duration(r.timelineAsk, "tl.timer", T.GetEventTimer, id)
end
local function TimelineState(_, id)
    local e, T = Num(id) and lines[id], C_EncounterTimeline
    if not (e and T) then return end
    local state = Num(One(r.timelineAsk, "state", T.GetEventState, id))
    if state and state >= 2 then e[6], e[7] = Now(), state end      -- finished or called off
end

local function Warning(_, w)
    if IsSecret(w) or type(w) ~= "table" then return Mark(r.warning, "info", State(w)) end
    for _, k in ipairs(P.WARNING) do Mark(r.warning, k, State(w[k])) end
    Hidden("warn.text", w.text, "text", "line")
    Hidden("warn.icon", w.iconFileID, "icon")
    Hidden("warn.target", w.targetName, "text")
    Hidden("warn.deadly", w.isDeadly, "show")
    Push(r.warn, { Now(), Short(w.duration) or -1, Num(w.severity) or -1 })
end
P.WARNING = { "text", "casterName", "targetName", "targetGUID", "iconFileID", "tooltipSpellID", "isDeadly", "duration", "severity", "shouldShowWarning" }

local function Yell(kind) Push(r.yells, Now()) end

local function Restriction(_, type, state) Push(r.res, { Now(), Num(type) or -1, Num(state) or -1 }) end

-- Addon messages: whose they are by prefix, never what they say or who sent them.
local function Message(_, prefix, text, channel, sender)
    local c = r.comm
    if IsSecret(prefix) or type(prefix) ~= "string" then c.hidden = (c.hidden or 0) + 1 return end
    local who = prefix == PREFIX and "probe" or prefix == "CVRGE" and "ours" or prefix:find("^BigWigs") and "bigwigs"
        or (prefix:find("^D%d") or prefix:find("^DBM")) and "dbm" or "others"
    Count("msg", who, 3, text, channel, sender)
    if who ~= "probe" or IsSecret(text) or type(text) ~= "string" then return end
    local form = tonumber(text:match("^s(%d):%d+$"))
    if form then
        P.back[form] = (P.back[form] or 0) + 1
        c.back = c.back or {}
        c.back[form] = (c.back[form] or 0) + 1
        return
    end
    local mark = text:match("^g(%d+):%d+$")
    if mark then
        local key = mark == P.mark and "echo" or "fromOthers"
        c[key] = (c[key] or 0) + 1
    end
end
P.back = {}

local function Blocked(_, addon, what)
    if CF.Plain(addon) ~= "ConvrgeForever" then return end
    what = CF.Plain(what)
    if type(what) == "string" then r.blocked[what:sub(1, 40)] = (r.blocked[what:sub(1, 40)] or 0) + 1 end
end

-- event = { short name, fields after the first (the unit, or for u = false none), what else to do with it }
local U, ALL = true, false
P.EVENTS = {
    UNIT_SPELLCAST_START = { "cast.start", U, CAST, Started },
    UNIT_SPELLCAST_SUCCEEDED = { "cast.done", U, CAST, Done },
    UNIT_SPELLCAST_STOP = { "cast.stop", U, CAST },
    UNIT_SPELLCAST_FAILED = { "cast.failed", U, CAST },
    UNIT_SPELLCAST_INTERRUPTED = { "cast.cut", U, CUT, Cut },
    UNIT_SPELLCAST_CHANNEL_START = { "chan.start", U, CAST, Started },
    UNIT_SPELLCAST_CHANNEL_STOP = { "chan.stop", U, CUT, Cut },
    UNIT_SPELLCAST_SENT = { "cast.sent", U, { "target", "guid", "spell" } },
    UNIT_SPELLCAST_INTERRUPTIBLE = { "kickable", U, {} },
    UNIT_SPELLCAST_NOT_INTERRUPTIBLE = { "unkickable", U, {} },
    UNIT_AURA = { "aura", U, { "info" }, Aura },
    UNIT_THREAT_LIST_UPDATE = { "threat.list", U, {} },
    UNIT_THREAT_SITUATION_UPDATE = { "threat.now", U, {} },
    UNIT_TARGET = { "target", U, {} },
    UNIT_POWER_UPDATE = { "power", U, { "type" } },
    UNIT_POWER_FREQUENT = { "power.often", U, { "type" } },
    UNIT_POWER_BAR_SHOW = { "powerbar.show", U, {} },
    UNIT_ABSORB_AMOUNT_CHANGED = { "absorb", U, {} },
    LOSS_OF_CONTROL_ADDED = { "control.lost", U, { "index" } },
    LOSS_OF_CONTROL_UPDATE = { "control.update", U, {} },
    READY_CHECK_CONFIRM = { "ready.answer", U, { "ready" } },

    SPELL_UPDATE_COOLDOWN = { "cooldown", ALL, { "spell", "base", "category" } },
    COOLDOWN_VIEWER_DATA_LOADED = { "cdviewer", ALL, {} },
    ENCOUNTER_STATE_CHANGED = { "enc.state", ALL, { "on" } },
    INSTANCE_ENCOUNTER_ENGAGE_UNIT = { "enc.units", ALL, {} },
    INSTANCE_ENCOUNTER_ADD_TIMER = { "enc.timer", ALL, { "left" } },
    INSTANCE_ENCOUNTER_OBJECTIVE_UPDATE = { "enc.goal", ALL, { "id", "progress" } },
    ENCOUNTER_TIMELINE_EVENT_ADDED = { "tl.added", ALL, { "info" }, TimelineAdded },
    ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED = { "tl.state", ALL, { "id" }, TimelineState },
    ENCOUNTER_TIMELINE_EVENT_REMOVED = { "tl.removed", ALL, { "id" } },
    ENCOUNTER_TIMELINE_EVENT_HIGHLIGHT = { "tl.soon", ALL, { "id" } },
    ENCOUNTER_TIMELINE_EVENT_BLOCK_STATE_CHANGED = { "tl.blocked", ALL, { "id" } },
    ENCOUNTER_TIMELINE_STATE_UPDATED = { "tl.shown", ALL, {} },
    ENCOUNTER_WARNING = { "warning", ALL, { "info" }, Warning },
    RAID_BOSS_EMOTE = { "boss.emote", ALL, { "text", "who", "time" } },
    RAID_BOSS_WHISPER = { "boss.whisper", ALL, { "text", "who", "time" } },
    CHAT_MSG_RAID_BOSS_EMOTE = { "chat.emote", ALL, { "text", "who" }, Yell },
    CHAT_MSG_RAID_BOSS_WHISPER = { "chat.whisper", ALL, { "text", "who" }, Yell },
    CHAT_MSG_MONSTER_YELL = { "chat.yell", ALL, { "text", "who" }, Yell },
    CHAT_MSG_MONSTER_EMOTE = { "chat.mobemote", ALL, { "text", "who" }, Yell },
    COMBAT_LOG_MESSAGE = { "combatlog", ALL, { "text" } },
    CHAT_MSG_ADDON = { "msg.all", ALL, { "prefix", "text", "channel", "sender" }, Message },
    READY_CHECK = { "ready", ALL, { "who", "left" } },
    START_PLAYER_COUNTDOWN = { "pull", ALL, { "who", "left", "total" } },
    CANCEL_PLAYER_COUNTDOWN = { "pull.off", ALL, { "who" } },
    ADDON_RESTRICTION_STATE_CHANGED = { "restriction", ALL, { "type", "state" }, Restriction },
    ADDON_ACTION_BLOCKED = { "blocked", ALL, {}, Blocked },
    ADDON_ACTION_FORBIDDEN = { "forbidden", ALL, {}, Blocked },
}
P.FIELDS = { ["aura.info"] = { "full", "added", "gone", "changed" }, ["aura.new"] = { "id", "spell", "source", "duration", "stacks", "harmful" },
    msg = { "text", "channel", "sender" }, ["mod.bar"] = { "text", "time", "spell" }, ["mod.message"] = { "text", "spell" },
    ["end.unit"] = { "creature", "name", "health" } }
for _, e in pairs(P.EVENTS) do P.FIELDS[e[1]] = e[3] end

local function Heard(event, ...)
    local e = P.EVENTS[event]
    if not e then
        if event == "GROUP_ROSTER_UPDATE" then dirty = true
        elseif event == "NAME_PLATE_UNIT_ADDED" then local u = CF.Plain((...)); if u then plates[u] = true; Plate(u) end
        elseif event == "NAME_PLATE_UNIT_REMOVED" then local u = CF.Plain((...)); if u then plates[u] = nil end
        else Enemies() end         -- another target or focus
        return
    end
    local kind = "all"
    if e[2] then
        local unit = ...
        if IsSecret(unit) then kind = "hidden" else kind = unit and kinds[unit] or "other" end
        if kind == "self" then return end
        Count(e[1], kind, #e[3], select(2, ...))
    else
        Count(e[1], kind, #e[3], ...)
    end
    if e[4] then e[4](kind, ...) end
end

local WHO = { "GROUP_ROSTER_UPDATE", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED" }

local function OnEvent(_, event, ...)
    if not r then return end
    local ok, err = pcall(Heard, event, ...)
    if not ok then Bad(event, err) end
end

---------------------------------------------------------------------------
-- What a boss mod tells other addons, by its public callbacks: DBM's and BigWigs'
---------------------------------------------------------------------------
local modToken, modsOn = {}, nil
local function ModBar(who, text, time, spell)
    if not r then return end
    Count("mod.bar", who, 3, text, time, spell)
    KeepID(who, spell)
    Push(r.bars, { Now(), Short(time) or -1, Num(spell) or 0 })
end
local function ModSaid(who, text, spell)
    if not r then return end
    Count("mod.message", who, 2, text, spell)
end
local MODS = {
    DBM_TimerStart = function(_, _, text, time, _, _, spell) pcall(ModBar, "dbm", text, time, spell) end,
    DBM_Announce = function(_, text, _, _, spell) pcall(ModSaid, "dbm", text, spell) end,
    BigWigs_StartBar = function(_, _, key, text, time) pcall(ModBar, "bigwigs", text, time, key) end,
    BigWigs_Message = function(_, _, key, text) pcall(ModSaid, "bigwigs", text, key) end,
}
local function Mods(on)
    if (modsOn or false) == on then return end
    modsOn = on
    local D, B = _G.DBM, _G.BigWigsLoader
    for event, fn in pairs(MODS) do
        if event:find("^DBM") then
            if type(D) == "table" and D.RegisterCallback and D.UnregisterCallback then
                pcall(on and D.RegisterCallback or D.UnregisterCallback, D, event, fn)
            end
        elseif type(B) == "table" and B.RegisterMessage and B.UnregisterMessage then
            if on then pcall(B.RegisterMessage, modToken, event, fn) else pcall(B.UnregisterMessage, modToken, event) end
        end
    end
end

---------------------------------------------------------------------------
-- Looking, every two seconds: units, auras, threat, cooldowns
---------------------------------------------------------------------------
local FILTERS = {
    enemy = { "HARMFUL|PLAYER", "HARMFUL", "HARMFUL|CROWD_CONTROL", "HELPFUL", "HELPFUL|DISPELLABLE", "HELPFUL|IMPORTANT" },
    group = { "HELPFUL", "HARMFUL", "HARMFUL|RAID_PLAYER_DISPELLABLE", "HELPFUL|EXTERNAL_DEFENSIVE", "HELPFUL|BIG_DEFENSIVE", "HARMFUL|CROWD_CONTROL" },
}
local AURA = { "spellId", "name", "icon", "applications", "duration", "expirationTime", "sourceUnit", "dispelName", "isStealable" }

local function Auras(g, u, filters)
    local A = C_UnitAuras
    if not (A and A.GetUnitAuraInstanceIDs) then return end
    for _, filter in ipairs(filters) do
        local ok, ids = pcall(A.GetUnitAuraInstanceIDs, u, filter, 6)
        local id
        if not ok then Mark(g, filter, 4)
        elseif IsSecret(ids) then Mark(g, filter, 2)
        elseif type(ids) ~= "table" then Mark(g, filter, 3)
        else
            id = ids[1]
            Mark(g, filter, State(id))         -- missing: no such aura on it right now
        end
        if not None(id) then
            local a = One(g, "aura", A.GetAuraDataByAuraInstanceID, u, id)
            if type(a) == "table" and not IsSecret(a) then
                for _, k in ipairs(AURA) do Mark(g, P.AURA[k], State(a[k])) end
                Hidden("aura.icon", a.icon, "icon")
                Hidden("aura.name", a.name, "text")
                Hidden("aura.stacks", a.applications, "text", "bar")
                Hidden("aura.stealable", a.isStealable, "show")
            end
            Hidden("aura.count", One(g, "aura.count", A.GetAuraApplicationDisplayCount, u, id), "text")
            Duration(g, "aura.timer", A.GetAuraDuration, u, id)
        end
    end
end
P.AURA = {}
for _, k in ipairs(AURA) do P.AURA[k] = "aura." .. k end

local function CastFields(g, ok, name, _, icon, starts, ends, _, id, locked, spell, bar)
    if not ok then return Mark(g, "cast", 4) end
    if None(name) then return end         -- not casting
    Mark(g, "cast", State(name)); Mark(g, "cast.icon", State(icon)); Mark(g, "cast.start", State(starts)); Mark(g, "cast.end", State(ends))
    Mark(g, "cast.id", State(id)); Mark(g, "cast.locked", State(locked)); Mark(g, "cast.spell", State(spell)); Mark(g, "cast.bar", State(bar))
    Hidden("cast.name", name, "text", "line", "join")
    Hidden("cast.icon", icon, "icon")
    Hidden("cast.locked", locked, "show")
    return true
end
local function ChannelFields(g, ok, name, _, icon, starts, ends, _, locked, spell, _, _, bar)
    if not ok then return Mark(g, "chan", 4) end
    if None(name) then return end
    Mark(g, "chan", State(name)); Mark(g, "chan.start", State(starts)); Mark(g, "chan.end", State(ends))
    Mark(g, "chan.locked", State(locked)); Mark(g, "chan.spell", State(spell)); Mark(g, "chan.bar", State(bar))
    return true
end
local function Casting(g, u)
    if CastFields(g, pcall(UnitCastingInfo, u)) then
        Duration(g, "cast.timer", UnitCastingDuration, u)
        Hidden("cast.at", One(g, "cast.at", UnitSpellTargetName, u), "text")
        One(g, "cast.atClass", UnitSpellTargetClass, u)
    elseif ChannelFields(g, pcall(UnitChannelInfo, u)) then
        Duration(g, "chan.timer", UnitChannelDuration, u)
    end
end

local function ThreatFields(g, a, b, c, ok, tanking, status, scaled, raw)
    if not ok then return Mark(g, a, 4) end
    Mark(g, a, State(tanking)); Mark(g, b, State(status)); Mark(g, c, State(scaled))
    Hidden("threat", scaled, "bar", "text")
end

local function Bars(g, u)
    local s = Stage()
    Hidden("health", One(g, "health%", UnitHealthPercent, u), "bar")
    if s.curve then Hidden("health.curve", One(g, "health%curve", UnitHealthPercent, u, true, s.curve), "bar") end
    One(g, "powerType", UnitPowerType, u)
    Hidden("power", One(g, "power", UnitPower, u), "bar", "text")
    Hidden("power.max", One(g, "power.max", UnitPowerMax, u), "full")
    One(g, "power%", UnitPowerPercent, u)
    One(g, "powerbar", UnitPowerBarID, u)
    Hidden("absorb", One(g, "absorb", UnitGetTotalAbsorbs, u), "bar", "text")
end

local function SM(kind)
    local g = r.sm[kind]
    if not g then g = {}; r.sm[kind] = g end
    r.looks[kind] = (r.looks[kind] or 0) + 1
    return g
end

local function LossOfControl(g, u)
    local L = C_LossOfControl
    if not L then return end
    local n = One(g, "control.count", L.GetActiveLossOfControlDataCountByUnit, u)
    if IsSecret(n) or not n or n < 1 then return end
    local d = One(g, "control", L.GetActiveLossOfControlDataByUnit, u, 1)
    if type(d) == "table" and not IsSecret(d) then
        Mark(g, "control.spell", State(d.spellID)); Mark(g, "control.type", State(d.locType)); Mark(g, "control.icon", State(d.iconTexture))
    end
    Duration(g, "control.timer", L.GetActiveLossOfControlDuration, u, 1)
end

local function Enemy(kind, u, mate)
    local g, its = SM(kind), TARGET[u]
    Hidden("unit.name", One(g, "name", UnitName, u), "text")
    One(g, "guid", UnitGUID, u)
    local creature = One(g, "creature", UnitCreatureID, u)
    if kind == "boss" then creature = Num(creature); if creature then r.creatures[creature] = true end end
    One(g, "class", UnitClassification, u)
    Bars(g, u)
    Casting(g, u)
    LossOfControl(g, u)
    One(g, "threat.me", UnitThreatSituation, "player", u)
    ThreatFields(g, "threat.me.tank", "threat.me.state", "threat.me.%", pcall(UnitDetailedThreatSituation, "player", u))
    if mate then
        One(g, "threat.mate", UnitThreatSituation, mate, u)
        ThreatFields(g, "threat.mate.tank", "threat.mate.state", "threat.mate.%", pcall(UnitDetailedThreatSituation, mate, u))
    end
    One(g, "its.exists", UnitExists, its)
    Hidden("its.name", One(g, "its.name", UnitName, its), "text")
    One(g, "its.class", UnitClass, its)
    Hidden("its.isMe", One(g, "its.isMe", UnitIsUnit, its, "player"), "show")
    if mate then One(g, "its.isMate", UnitIsUnit, its, mate) end
    if kind ~= "boss" then One(g, "isBoss1", UnitIsUnit, u, "boss1") end
    if kind == "plate" then One(g, "isTarget", UnitIsUnit, u, "target"); One(g, "frame", C_NamePlate and C_NamePlate.GetNamePlateForUnit, u) end
    Auras(g, u, FILTERS.enemy)
end

local function Mate(u)
    local g = SM("group")
    One(g, "name", UnitName, u)
    One(g, "guid", UnitGUID, u)
    One(g, "class", UnitClass, u)
    One(g, "role", UnitGroupRolesAssigned, u)
    One(g, "dead", UnitIsDeadOrGhost, u)
    One(g, "online", UnitIsConnected, u)
    One(g, "inRange", UnitInRange, u)
    One(g, "threat", UnitThreatSituation, u)
    Bars(g, u)
    Casting(g, u)
    LossOfControl(g, u)
    Auras(g, u, FILTERS.group)
end

-- Spells later features would be about: interrupts, taunts, what's asked for, what's shared, crowd control.
P.SPELLS = { 6552, 1766, 72, 2139, 8042, 15487, 19244, 16979, 5211,   355, 6795, 694, 1161, 5209, 20736, 407631,
    10060, 29166, 20484, 20707,   1022, 633, 19752, 6940, 1044, 6346,   871, 12975, 740, 16190, 724, 642,   118, 710, 6358, 6770 }

local mine                     -- what of those I know: read out of combat, or at the first look
local function Mine()
    mine = {}
    local known = C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell
    for _, id in ipairs(P.SPELLS) do if #mine < 5 and R.Ask(known, id) then mine[#mine + 1] = id end end
end
local function Cooldown(id)
    local S, g = C_Spell, SM("mySpell")
    local c = One(g, "cooldown", S.GetSpellCooldown, id)
    if type(c) == "table" and not IsSecret(c) then
        Mark(g, "start", State(c.startTime)); Mark(g, "length", State(c.duration)); Mark(g, "active", State(c.isActive)); Mark(g, "onGCD", State(c.isOnGCD))
    end
    Duration(g, "cd.timer", S.GetSpellCooldownDuration, id)
    One(g, "inRange", S.IsSpellInRange, id, "target")
end

-- The game's own damage meter counts interrupts and dispels, for everyone.
local function Meter(kind)
    local D, E = C_DamageMeter, Enum and Enum.DamageMeterType
    if not (D and D.GetCombatSessionFromType and E) then return end
    local g = SM(kind)
    for _, type_ in ipairs({ "Interrupts", "Dispels" }) do
        local s = E[type_] and One(g, type_, D.GetCombatSessionFromType, Enum.DamageMeterSessionType and Enum.DamageMeterSessionType.Current or 0, E[type_])
        local list = type(s) == "table" and not IsSecret(s) and s.combatSources
        if IsSecret(list) then Mark(g, type_ .. ".list", 2)
        elseif type(list) == "table" then
            local first = list[1]
            Mark(g, type_ .. ".list", State(first))
            if type(first) == "table" and not IsSecret(first) then
                Mark(g, type_ .. ".name", State(first.name)); Mark(g, type_ .. ".class", State(first.classFilename)); Mark(g, type_ .. ".total", State(first.totalAmount))
            end
        end
    end
end

local function Score()
    if not (C_PvP and C_PvP.GetScoreInfo) then return end
    local g = SM("score")
    local s = One(g, "row", C_PvP.GetScoreInfo, 1)
    if type(s) ~= "table" or IsSecret(s) then return end
    Mark(g, "name", State(s.name)); Mark(g, "guid", State(s.guid)); Mark(g, "class", State(s.classToken)); Mark(g, "faction", State(s.faction)); Mark(g, "kills", State(s.killingBlows))
end

-- What the client itself says it would hide
local function Questions(mate, boss)
    local S = C_Secrets
    if S then
        YesNo("auras", S.ShouldAurasBeSecret)
        YesNo("cooldowns", S.ShouldCooldownsBeSecret)
        if mine[1] then YesNo("cooldown.kick", S.ShouldSpellCooldownBeSecret, mine[1]) end
        if boss then
            YesNo("cast.boss", S.ShouldUnitSpellCastingBeSecret, "boss1")
            YesNo("identity.boss", S.ShouldUnitIdentityBeSecret, "boss1")
            YesNo("power.boss", S.ShouldUnitPowerBeSecret, "boss1")
            YesNo("healthmax.boss", S.ShouldUnitHealthMaxBeSecret, "boss1")
            YesNo("threat.me", S.ShouldUnitThreatValuesBeSecret, "player", "boss1")
            YesNo("bosstarget.me", S.ShouldUnitComparisonBeSecret, "boss1target", "player")
            YesNo("target.boss", S.ShouldUnitComparisonBeSecret, "target", "boss1")
        end
        if mate then
            YesNo("cast.group", S.ShouldUnitSpellCastingBeSecret, mate)
            YesNo("cast.group.infusion", S.ShouldUnitSpellCastBeSecret, mate, 10060)
            YesNo("cast.group.taunt", S.ShouldUnitSpellCastBeSecret, mate, 355)
            YesNo("cast.group.kick", S.ShouldUnitSpellCastBeSecret, mate, 6552)
            YesNo("identity.group", S.ShouldUnitIdentityBeSecret, mate)
            YesNo("power.group", S.ShouldUnitPowerBeSecret, mate)
            if boss then YesNo("threat.group", S.ShouldUnitThreatStateBeSecret, mate, "boss1") end
        end
    end
    YesNo("encounter.on", C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress)
    YesNo("timeline.shown", C_InstanceEncounter and C_InstanceEncounter.ShouldShowTimelineForEncounter)
    YesNo("timeline.any", C_EncounterTimeline and C_EncounterTimeline.HasAnyEvents)
    YesNo("combat", InCombatLockdown)
end

---------------------------------------------------------------------------
-- Addon messages: does one to myself get through? (and to the group, when that's switched on)
---------------------------------------------------------------------------
local forms                    -- ways to write my own name; only which one worked is saved
local tried = {}
local function Forms()
    forms = {}
    local seen = {}
    local function Add(v)
        v = CF.Plain(v)
        if type(v) == "string" and v ~= "" and not seen[v] then seen[v] = true; forms[#forms + 1] = v end
    end
    Add((CF.PlayerName()))
    if GetUnitName then local ok, v = pcall(GetUnitName, "player", true); if ok then Add(v) end end
    if UnitFullName then
        local ok, name, realm = pcall(UnitFullName, "player")
        name, realm = CF.Plain(name), CF.Plain(realm)
        if ok and name and realm and realm ~= "" then Add(name .. "-" .. realm) end
    end
end

local function Say(which, text, channel, target)
    local C = C_ChatInfo
    if not (C and C.SendAddonMessage) then return end
    local ok, code = pcall(C.SendAddonMessage, PREFIX, text, channel, target)
    local key = not ok and "refused" or IsSecret(code) and "hidden" or tostring(code)
    local t = r.comm[which]
    if not t then t = {}; r.comm[which] = t end
    t[key] = (t[key] or 0) + 1
    return key
end

local function Messages()
    r.said = (r.said or 0) + 1
    if r.said > 60 then return end
    if not forms then Forms() end
    -- The form that came back before; until one has, each gets two goes, so a wrong one can't fill the chat with "no such player".
    local pick
    for i in ipairs(forms) do if (P.back[i] or 0) > 0 then pick = i break end end
    if not pick then
        for i in ipairs(forms) do if (tried[i] or 0) < 2 then pick = i break end end
    end
    if pick then
        local key = Say("self", ("s%d:%d"):format(pick, r.said), "WHISPER", forms[pick])
        if key == "0" then tried[pick] = (tried[pick] or 0) + 1 end
    end
    if f:Opt("groupTest") and #group > 0 then
        P.mark = P.mark or tostring(math.random(1000, 9999))
        local instance = LE_PARTY_CATEGORY_INSTANCE and R.Ask(IsInGroup, LE_PARTY_CATEGORY_INSTANCE)
        Say("group", ("g%s:%d"):format(P.mark, r.said), instance and "INSTANCE_CHAT" or R.Ask(IsInRaid) and "RAID" or "PARTY")
    end
end

---------------------------------------------------------------------------
-- The two-second tick
---------------------------------------------------------------------------
local function Guard(where, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Bad(where, err) end
end

local function LockNow()
    local locked = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and R.Ask(C_ChatInfo.InChatMessagingLockdown)
    if locked == nil or locked == r.locked then return end
    r.locked = locked
    Push(r.lock, { Now(), locked and 1 or 0 })
end

local function Look()
    if dirty then Roster() end
    Enemies()
    LockNow()
    turn = turn + 1
    local mate = group[(turn - 1) % math.max(1, #group) + 1]
    local boss = R.Ask(UnitExists, "boss1")
    Guard("questions", Questions, mate, boss)
    for i = 1, 4 do
        local u = "boss" .. i
        if (i == 1 or (turn - 2) % 3 + 2 == i) and R.Ask(UnitExists, u) then Guard("look boss", Enemy, "boss", u, mate) end
    end
    if kinds.target == "target" then Guard("look target", Enemy, "target", "target", mate) end
    if kinds.focus == "focus" then Guard("look focus", Enemy, "focus", "focus", mate) end
    -- One nameplate at a time, taking turns
    local n, want, first, u = 0, turn, nil, nil
    for p in pairs(plates) do if kinds[p] == "plate" then n = n + 1; first = first or p end end
    if n > 0 then
        want = turn % n + 1
        for p in pairs(plates) do if kinds[p] == "plate" then want = want - 1; if want == 0 then u = p break end end end
        Guard("look plate", Enemy, "plate", u or first, mate)
    end
    if mate then Guard("look group", Mate, mate) end
    if not mine then Mine() end
    local spell = #mine > 0 and turn % 2 == 0 and mine[floor(turn / 2) % #mine + 1] or P.mySpell or mine[1]
    if spell and C_Spell then Guard("look cooldown", Cooldown, spell) end
    if r.kind == "bg" and turn % 5 == 0 then Guard("look score", Score) end
    if turn % 5 == 0 then Guard("look meter", Meter, "meter") end
    if turn % 10 == 1 or r.till and turn <= 6 then Guard("messages", Messages) end
end

local function Tick()
    if not r then return end
    r.last = Now()
    if InCombatLockdown() then r.combat = (r.combat or 0) + TICK end
    local from = debugprofilestop and CF.Plain(debugprofilestop())
    Guard("look", Look)
    local to = from and CF.Plain(debugprofilestop())
    if to then
        r.ms, r.msMax, r.ticks = (r.ms or 0) + (to - from), math.max(r.msMax or 0, to - from), (r.ticks or 0) + 1
    end
    if r.till and r.last >= r.till then return P.Finish() end
    -- A boss whose end was never told: over once the client says so and everyone's out of combat.
    if r.kind == "boss" and not InCombatLockdown() and C_InstanceEncounter and R.Ask(C_InstanceEncounter.IsEncounterInProgress) == false then
        r.idle = (r.idle or 0) + TICK
        if r.idle >= 30 then P.Finish("no end told") end
    else r.idle = nil end
end

---------------------------------------------------------------------------
-- Starting and stopping
---------------------------------------------------------------------------
P.unknown = {}                 -- events this client doesn't have
local function Listen(on)
    if not ears then
        ears = CreateFrame("Frame")
        ears:SetScript("OnEvent", OnEvent)
    end
    ears:UnregisterAllEvents()
    if on then
        for event in pairs(P.EVENTS) do
            local ok, had = pcall(ears.RegisterEvent, ears, event)
            if not ok or had == false then P.unknown[event] = true end
        end
        for _, event in ipairs(WHO) do pcall(ears.RegisterEvent, ears, event) end
        Filter("boss", "boss1", "boss2", "boss3", "boss4")
        Filter("target", "target", "focus")
        ticker = f:Every(TICK, Tick)
    else
        for kind in pairs(filters) do Filter(kind) end
        if ticker then ticker:Cancel(); ticker = nil end
    end
    Mods(on)
end

local function Begin()
    wipe(last); wipe(lines); wipe(plates)
    P.mySpell, P.kickAt, dirty, turn = nil, nil, nil, 0
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX) end
    Guard("roster", Roster)
    for _, u in ipairs(PLATE) do
        if R.Ask(UnitExists, u) then plates[u] = true; Plate(u) end
    end
    Listen(true)
    Tick()
    P.Changed()
end

local function States()
    local s, A = {}, C_RestrictedActions
    for i = 0, 5 do s[i + 1] = Num(R.Ask(A and A.GetAddOnRestrictionState, i)) or -1 end
    return s
end

function P.Start(kind, def)
    if not (f.active and P.Store()) then return end
    if r then P.Finish() end
    local name, _, _, _, _, _, _, id = GetInstanceInfo()
    r = { kind = kind, t0 = GetTime(), wall = time(), last = 0, zone = CF.Plain(name), inst = Num(id), states = States(),
        ev = {}, sm = {}, looks = {}, yn = {}, draw = {}, ids = {}, filtered = {}, bad = {}, blocked = {}, creatures = {},
        kick = { sm = {} }, comm = {}, timeline = {}, timelineAsk = {}, warning = {},
        tl = {}, warn = {}, casts = {}, yells = {}, bars = {}, res = {}, lock = {} }
    for k, v in pairs(def or {}) do r[k] = v end
    P.Store().open = r
    P.Session()
    Begin()
    return r
end

function P.Recording() return r end

-- Drops what's being recorded.
function P.Drop()
    if not r then return end
    Listen(false)
    r = nil
    P.Store().open = nil
    P.Changed()
end

-- length: given for a record found cut off, which can't be measured any more
function P.Finish(why, length)
    if not r then return end
    r.last, r.why = length or Now(), why or r.why
    Listen(false)
    if not length then Guard("meter after", Meter, "meterAfter") end
    local done = r
    r = nil
    P.Store().open = nil
    P.Keep(done)                -- ProbeText.lua: writes it out as text and files it
end

-- A record left open by a reload or a disconnect: goes on when the same thing is still going on.
local function Resume()
    local s = P.Store()
    local o = s and s.open
    if r or not o then return end
    local _, _, _, _, _, _, _, id = GetInstanceInfo()
    if type(o) ~= "table" or type(o.wall) ~= "number" or type(o.ev) ~= "table" then s.open = nil return end
    local still = o.inst == Num(id)
    if o.kind == "boss" then still = still and R.Ask(C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress)
    elseif o.kind == "fight" then still = still and InCombatLockdown()
    elseif o.kind ~= "bg" then still = false end
    r = o
    r.t0 = GetTime() - (time() - r.wall)        -- the client's clock starts over when the game does
    if still then
        r.reloads = (r.reloads or 0) + 1
        r.idle = nil
        P.resumed = GetTime()
        P.Session()
        Begin()
    else
        P.Finish("cut off by a reload", Num(r.last) or 0)
    end
end

---------------------------------------------------------------------------
-- When to record
---------------------------------------------------------------------------
local function Where()
    local ok, _, kind = pcall(GetInstanceInfo)
    kind = ok and CF.Plain(kind)
    if kind == "pvp" or kind == "arena" then return "pvp" end
    if kind == "party" or kind == "raid" then return kind end
end

local function Arrive()
    Resume()
    local place = Where()
    local _, _, _, _, _, _, _, id = GetInstanceInfo()
    if r and r.kind ~= "test" and r.inst ~= Num(id) then P.Finish("left") end
    if not place or r then return end
    if place == "pvp" then P.Start("bg")
    elseif InCombatLockdown() then P.Start("fight")
    elseif not P.SeenLately(Num(id)) then P.Start("out", { till = 9 }) end
end

function P.Try()
    if not f.active then return CF.Print("switch the fight probe on first.", "Raid Tools") end
    if r then return CF.Print("the fight probe is already recording.", "Raid Tools") end
    P.Start("test", { till = 20 })
    CF.Print("recording for 20 seconds. Hit something, or have someone cast.", "Raid Tools")
end

-- The probe must never get in the way: whatever goes wrong here ends the recording, quietly.
local function Safe(fn)
    return function(_, ...)
        local ok, err = pcall(fn, ...)
        if not ok then P.broken = Why(err) end
    end
end

f = CF:NewFeature("raid", {
    page = "probe", key = "fightProbe", label = "Fight probe",
    tip = "Records what the game lets an addon see in boss fights, dungeon fights and battlegrounds, to find out what more this addon "
        .. "can do there. Switch it on for a raid night, then copy the recordings as text. It saves counts and spell IDs, never chat or names of players.",
    options = {
        { key = "tell", label = "Say in chat when something was recorded", kind = "check", default = true,
            tip = "One line after each recording, only you see it." },
        { key = "groupTest", label = "Also test the group's addon channel", kind = "check", default = false,
            tip = "Sends your group a tiny addon message every 20 seconds in a fight, to see whether it arrives. Nobody sees it." },
        { kind = "button", label = "Try it for 20 seconds", tip = "Records right here and now, to see that it works before the raid.", click = function() P.Try() end },
    },
    events = {
        PLAYER_ENTERING_WORLD = Safe(function() f:After(2, Safe(Arrive)) end),
        ENCOUNTER_START = Safe(function(id, name, difficulty, size)
            id = Num(id)
            -- After a reload the game may tell it again.
            if r and r.kind == "boss" and r.id == id and P.resumed and GetTime() - P.resumed < 10 then return end
            if r and r.kind == "bg" then return end
            if r and r.kind == "fight" then P.Drop() end
            P.Start("boss", { id = id, name = CF.Plain(name), diff = Num(difficulty), size = Num(size) })
        end),
        ENCOUNTER_END = Safe(function(_, name, _, _, success, units)
            if not r or r.kind ~= "boss" then return end
            r.name = r.name or CF.Plain(name)
            r.ok = Num(success)
            if IsSecret(units) or type(units) ~= "table" then Count("end.units", "all", 0)
            else
                for i = 1, math.min(5, #units) do
                    local u = units[i]
                    if type(u) == "table" and not IsSecret(u) then
                        Count("end.unit", "all", 3, u.creatureID, u.creatureName, u.remainingHealthPercent)
                        local id = Num(u.creatureID)
                        if id then r.creatures[id] = true end
                    end
                end
            end
            P.Finish()
        end),
        BOSS_KILL = Safe(function(id, name)
            local e = P.Last()
            if r then r.kill = Num(id) or 0; r.name = r.name or CF.Plain(name)
            elseif e then e.kill = Num(id) or 0 end
        end),
        PLAYER_REGEN_DISABLED = Safe(function()
            if r and r.kind == "out" then P.Finish() end
            local place = Where()
            if not r and (place == "party" or place == "raid") then P.Start("fight") end
        end),
        PLAYER_REGEN_ENABLED = Safe(function()
            if not r or r.kind ~= "fight" then return end
            if Now() < SHORT then P.Drop() else P.Finish() end
        end),
        PVP_MATCH_COMPLETE = Safe(function(_, length)
            if not r or r.kind ~= "bg" then return end
            r.match = Num(length)
            P.Finish()
        end),
    },
    Enable = function() mine = nil; Safe(function() f:After(2, Safe(Arrive)) end)() end,
    Disable = function() Safe(function() P.Finish("switched off") end)() end,
})
P.feature = f
