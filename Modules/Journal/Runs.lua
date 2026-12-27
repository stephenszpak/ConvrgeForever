-- Journal: dungeon and raid runs. This file follows the run you're on, keeps the log and the best
-- times, shares a run with the group, and has the window with all of them (/cf runs).
--
-- Following a run goes on while any feature asks for it (nothing listens otherwise):
--   J.RunUse(f), J.RunDrop(f)    feature f needs runs followed / no longer does
--   J.OnRun(key, fn)             fn(what, run, name): "start", "kill", "wipe", "end" (the last boss), "close" (it's over
--                                and gone), "change" (anything else)
-- Asking about them:
--   J.Run()                      the run you're on, nil once its last boss is down
--   J.RunNow()                   the same, but also after the last boss, until you're gone for good; second: are you inside
--   J.RunInstance(key)           its entry in J.Instances(), or nil
--   J.RunBosses(run)             { { name, at = seconds or nil, before = killed earlier in this lockout, wipes }, ... }
--   J.RunNext(run)               the first boss still up, by the list's order
--   J.RunLog(key)                finished and unfinished runs, newest first (all of them without a key)
--   J.RunBest(key)               { secs, t, bosses = { { name, seconds } }, parts = { ["<boss before>><boss>"] = seconds } }
--   J.RunClock(seconds, sign)    "1:02:03", "4:05", "+0:07"
--   J.RunValue(run)              what its items are worth: at the auction house if that's known, else to a vendor
--   J.RunEnd()                   it's over because you say so; the next one starts when you go in again
--   J.RunAdopt(state, from)      takes over the leader's start and kills
--   J.OpenRuns(key), J.ResetDungeons()
--
-- The run itself is this character's (char.run), so it survives a reload or a disconnect:
--   { instance (its key), name, map, game (what the game calls the place), raid, started (server time), bosses = { [name] = seconds },
--     order = { names }, wipes = { [name] = n }, before = { [name] = true }, deaths, xp, money, items = { [id] = n }, who = { [name] = true },
--     level, seen, left (server times), done (seconds, once it's finished), part = its start wasn't seen, uid, from }
-- Saved for the account in db.runs = { log = { text, ... } newest first, best = { [key] = ... }, count = { [key] = n }, entered = { times } }.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local J = CF.Journal
local M = CF.modules.journal

local LIMIT = 300               -- runs kept in the log
local RESPAWN = 30 * 60         -- an empty dungeon starts over after about this long (Classic's rule)
local PER_HOUR = 5              -- Classic's limit of new instances in an hour; this client only has the message for it

-- Encounters that end a dungeon or a wing of one. Where none is listed, a run ends with the last boss of all.
local FINAL = {}
for id in ("275 346 361 368 429 447 448 450 478 484 493 554 592 600 617 672 717 723 793 1084 1114 2747 2755 2767 2772 2778 2779 2785 "
    .. "2790 2801 2891 2910 2940 2959 3069 3584"):gmatch("%d+") do FINAL[tonumber(id)] = true end

local S                         -- the run (char.run)
local here                      -- where you are: { map, name, raid, difficulty, at, mid, uid }, only in a dungeon or raid
local users, listeners, on = {}, {}, false
local runLog

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end
local function Now() return Num(GetServerTime and GetServerTime()) or time() end
local function Say(msg) CF.Print(msg, "Runs") end

-- Names compared without spaces, signs or a leading "The".
local function Same(s)
    s = Text(s)
    return s and (s:lower():gsub("^the ", ""):gsub("[%s%p]", "")) or ""
end
J.RunSame = Same

function J.RunClock(secs, sign)
    local lead = sign and (secs < 0 and "-" or "+") or ""
    secs = math.floor(math.abs(secs))
    if secs >= 3600 then return ("%s%d:%02d:%02d"):format(lead, secs / 3600, secs / 60 % 60, secs % 60) end
    return ("%s%d:%02d"):format(lead, secs / 60, secs % 60)
end
local Clock = J.RunClock

function J.OnRun(key, fn) listeners[key] = fn end
local function Tell(what, run, name)
    for key, fn in pairs(listeners) do CF.Try("run " .. key, fn, what, run or S, name) end
end

---------------------------------------------------------------------------
-- What's saved
---------------------------------------------------------------------------
local function Store()
    local s = M.db.runs
    if type(s) ~= "table" then s = {}; M.db.runs = s end
    for _, k in ipairs({ "log", "best", "count", "entered" }) do if type(s[k]) ~= "table" then s[k] = {} end end
    return s
end

-- One run is one line of text: fields between ";", lists between "~", parts between ",".
local function Clean(s) return (tostring(s or ""):gsub("[;~,|%c]", " ")) end

local function Pack(run)
    local bosses, items, who = {}, {}, {}
    for _, name in ipairs(run.order) do
        bosses[#bosses + 1] = ("%s,%d,%d"):format(Clean(name), run.bosses[name] or 0, run.wipes[name] or 0)
    end
    for name, n in pairs(run.wipes) do
        if not run.bosses[name] then bosses[#bosses + 1] = ("%s,,%d"):format(Clean(name), n) end
    end
    for id, n in pairs(run.items) do items[#items + 1] = id .. "," .. n end
    for name in pairs(run.who) do who[#who + 1] = Clean(name) end
    table.sort(items); table.sort(who)
    local secs = run.done or math.max(0, (run.left or run.seen or run.started) - run.started)
    return table.concat({ 1, run.started, run.instance, Clean(run.name), secs, (run.done and "d" or "") .. (run.part and "p" or ""),
        run.deaths, run.xp, run.money, run.level or "", Clean(run.char), table.concat(bosses, "~"), table.concat(items, "~"), table.concat(who, "~") }, ";")
end

local read = setmetatable({}, { __mode = "v" })
local function Unpack(line)
    if type(line) ~= "string" then return nil end
    if read[line] then return read[line] end
    local v = { strsplit(";", line) }
    local t, secs = tonumber(v[2]), tonumber(v[5])
    if v[1] ~= "1" or #v ~= 14 or not (t and secs) then return nil end
    local r = { line = line, started = t, instance = v[3], name = v[4], secs = secs, done = v[6]:find("d") ~= nil, part = v[6]:find("p") ~= nil,
        deaths = tonumber(v[7]) or 0, xp = tonumber(v[8]) or 0, money = tonumber(v[9]) or 0, level = tonumber(v[10]), char = v[11],
        bosses = {}, items = {}, who = {}, wipes = 0 }
    for b in v[12]:gmatch("[^~]+") do
        local name, at, wipes = strsplit(",", b)
        r.bosses[#r.bosses + 1] = { name = name, at = tonumber(at), wipes = tonumber(wipes) or 0 }
        r.wipes = r.wipes + (tonumber(wipes) or 0)
    end
    for i in v[13]:gmatch("[^~]+") do
        local id, n = strsplit(",", i)
        if tonumber(id) then r.items[#r.items + 1] = { tonumber(id), tonumber(n) or 1 } end
    end
    for name in v[14]:gmatch("[^~]+") do r.who[#r.who + 1] = name end
    read[line] = r
    return r
end

function J.RunLog(key)
    local out = {}
    for _, line in ipairs(Store().log) do
        local r = Unpack(line)
        if r and (not key or r.instance == key) then out[#out + 1] = r end
    end
    return out
end

function J.RunBest(key) return Store().best[key] end

-- In the log at once when the last boss dies, and again when you leave with what the loot added.
local function Save()
    if not (S and runLog.active) then return end
    if not (S.done or next(S.bosses) or next(S.wipes)) then return end          -- only looked in
    local log, line = Store().log, Pack(S)
    for i, old in ipairs(log) do
        if old == S.line then log[i], S.line = line, line return end
    end
    table.insert(log, 1, line)
    S.line = line
    for i = #log, LIMIT + 1, -1 do log[i] = nil end
end

---------------------------------------------------------------------------
-- Which instance, which bosses
---------------------------------------------------------------------------
local function Wings(map)
    local out = {}
    for _, i in ipairs(map and J.Instances and J.Instances() or {}) do if i.map == map then out[#out + 1] = i end end
    return out
end

function J.RunInstance(key)
    for _, i in ipairs(key and J.Instances and J.Instances() or {}) do if i.key == key then return i end end
end

-- A boss by what the event said: the entry and the instance it's in, looking only on this map.
local function Boss(map, id, name)
    local found, at
    for _, i in ipairs(Wings(map)) do
        for _, b in ipairs(i.bosses or {}) do
            if id and b.encounter == id then return b, i end
            if not found and name and Same(b.name) == Same(name) then found, at = b, i end
        end
    end
    if not found and name and J.Boss then       -- one the journal knows by another name
        found, at = J.Boss(name)
        if at and at.map ~= map then found, at = nil, nil end
    end
    return found, at
end

local function Settle(run, i)
    if not i or run.instance == i.key then return end
    run.instance, run.name = i.key, i.name
    Tell("change")
end

-- Several wings behind one map: the name of the part you're in may say which.
local function Guess()
    if not (S and here) or J.RunInstance(S.instance) then return end
    local all = Wings(S.map)
    if #all == 1 then return Settle(S, all[1]) end
    for _, text in ipairs({ GetSubZoneText and GetSubZoneText() or false, GetMinimapZoneText and GetMinimapZoneText() or false }) do
        text = Same(text)
        if #text > 3 then
            for _, i in ipairs(all) do
                if i.wing and Same(i.wing) == text or Same(i.name) == text then return Settle(S, i) end
            end
        end
    end
end

function J.RunBosses(run)
    local out, seen = {}, {}
    local i = J.RunInstance(run.instance)
    for _, b in ipairs(i and i.bosses or {}) do
        seen[b.name] = true
        out[#out + 1] = { name = b.name, at = run.bosses[b.name], before = run.before[b.name], wipes = run.wipes[b.name] }
    end
    for _, list in ipairs({ run.order, false }) do
        for _, name in ipairs(list or {}) do
            if not seen[name] then seen[name] = true; out[#out + 1] = { name = name, at = run.bosses[name], wipes = run.wipes[name] } end
        end
    end
    for name, n in pairs(run.wipes) do if not seen[name] then out[#out + 1] = { name = name, wipes = n } end end
    return out
end

function J.RunNext(run)
    for _, b in ipairs(J.RunBosses(run)) do if not (b.at or b.before) then return b end end
end

-- Kills from earlier in this lockout, asked when a run starts. The first is this client's own; the
-- others aren't in its documentation and are only used when they're there.
local function Lockout()
    if not (S and here) or next(S.bosses) or S.done then return end
    local before = {}
    local complete = C_RaidLocks and C_RaidLocks.IsEncounterComplete
    for _, i in ipairs(complete and Wings(S.map) or {}) do
        for _, b in ipairs(i.bosses or {}) do
            local ok, dead = pcall(complete, S.map, b.encounter or 0, here.difficulty)
            if ok and b.encounter and Plain(dead) == true then before[b.name] = true end
        end
    end
    if GetNumSavedInstances and GetSavedInstanceInfo and GetSavedInstanceEncounterInfo then
        for n = 1, Num(GetNumSavedInstances()) or 0 do
            local name, _, reset, _, locked, _, _, _, _, _, bosses = GetSavedInstanceInfo(n)
            if Text(name) == S.game and Plain(locked) == true and (Num(reset) or 0) > 0 then
                for b = 1, Num(bosses) or 0 do
                    local ok, boss, _, dead = pcall(GetSavedInstanceEncounterInfo, n, b)
                    if ok and Text(boss) and Plain(dead) == true then
                        local known = Boss(S.map, nil, Text(boss))
                        before[known and known.name or Text(boss)] = true
                    end
                end
            end
        end
    end
    if next(before) then S.before = before; Tell("change") end
end

---------------------------------------------------------------------------
-- What you get on the way
---------------------------------------------------------------------------
local have, money, xp           -- what you had when we last looked

-- Bags are compared rather than loot lines read: those can be hidden from addons in here. An item
-- counts when you own more of it than at any time since you came in.
local function Items(first)
    if not (S and here) then have = nil return end
    if first then have = {} end
    if not have then return end
    local least, new = runLog.db and runLog:Opt("quality") or 2, false
    CF.Loot.EachStack(function(info)
        local id, quality = Num(info.itemID), Num(info.quality)
        local n = id and Num(C_Item.GetItemCount(id)) or 0
        if n > (have[id] or 0) then
            if not first and quality and quality >= least then
                S.items[id] = (S.items[id] or 0) + n - (have[id] or 0)
                new = true
            end
            if first or quality then have[id] = n end
        end
    end)
    if first then
        for slot = 1, 19 do
            local id = Num(GetInventoryItemID("player", slot))
            if id then have[id] = math.max(have[id] or 0, Num(C_Item.GetItemCount(id)) or 1) end
        end
    end
    if new then Tell("change") end
end

local waiting
local function ItemsSoon()
    if waiting or not have then return end
    waiting = true
    C_Timer.After(1, function() waiting = nil; if on then CF.Try("run items", Items) end end)
end

local function Coins()
    local now = Num(GetMoney())
    if S and here and now and money and now > money then S.money = S.money + now - money end
    money = now
end

local function Experience()
    local now, need = CF.Progress.XP()
    if S and here and xp then
        if not now then S.xp = S.xp + xp[2] - xp[1]             -- that was the last level
        elseif need == xp[2] then S.xp = S.xp + math.max(0, now - xp[1])
        else S.xp = S.xp + xp[2] - xp[1] + now end
    end
    xp = now and { now, need } or nil
end

local function Rebase()
    have, money = nil, Num(GetMoney())
    local now, need = CF.Progress.XP()
    xp = now and { now, need } or nil
    local place = here
    -- Bags may not be read yet right after a loading screen
    C_Timer.After(3, function() if on and here == place and S then CF.Try("run items", Items, true) end end)
end

local function People()
    if not (S and here) or S.done then return end
    if not runLog.active or not runLog:Opt("who") then return end
    local raid = IsInRaid()
    for i = 1, raid and Num(GetNumGroupMembers()) or IsInGroup() and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitExists(unit)) then
            local name = CF.Crafts.FullName(unit)
            if name and name ~= S.char then S.who[name] = true end
        end
    end
end

---------------------------------------------------------------------------
-- Start and end
---------------------------------------------------------------------------
local ticker

local function Close(at)
    if not S then return end
    S.left = at or S.left or S.seen
    Save()
    local old = S
    S, M.char.run = nil, nil
    Tell("close", old)
end

local function Begin(at, part)
    if S or not here or here.over then return end
    local i = Wings(here.map)
    i = #i == 1 and i[1] or nil
    S = { instance = i and i.key or "i" .. here.map, name = i and i.name or here.name, game = here.name, map = here.map, raid = here.raid,
        started = at or Now(), bosses = {}, order = {}, wipes = {}, before = {}, deaths = 0, xp = 0, money = 0, items = {}, who = {},
        level = Num(UnitLevel("player")), char = CF.PlayerName() or nil, seen = Now(), uid = here.uid, part = part or here.mid or nil }
    M.char.run = S
    here.mid = nil
    Guess()
    Lockout()
    if RequestRaidInfo then RequestRaidInfo() end
    People()
    Rebase()
    Tell("start")
end

local function BossTimes(run)
    local out = {}
    for _, name in ipairs(run.order) do out[#out + 1] = { name, run.bosses[name] } end
    return out
end

local function Finish(secs)
    if S.done then return end
    S.done, S.left = secs, nil
    local s, key = Store(), S.instance
    local best = s.best[key]
    local whole = not S.part and not next(S.before)
    s.count[key] = (s.count[key] or 0) + 1
    local note = ""
    if whole then
        if best and best.secs and best.secs <= secs then note = (", your best is %s"):format(Clock(best.secs))
        elseif best and best.secs then note = (", your best yet (it was %s)"):format(Clock(best.secs)) end
        if not (best and best.secs and best.secs <= secs) then
            best = best or {}
            best.secs, best.t, best.bosses, best.name = secs, S.started, BossTimes(S), S.name
            s.best[key] = best
            S.record = true
        end
    elseif next(S.before) then note = " for what was left"
    else note = " since we started counting" end
    Save()
    if runLog.active and runLog:Opt("say") then Say(("%s in %s%s."):format(S.name, Clock(secs), note)) end
    Tell("end")
end

-- Done, by the way it's set: the boss that ends the place, or every one.
local function CheckEnd(id, boss)
    if not S or S.done then return end
    local all, finals, left, finalsLeft = 0, 0, 0, 0
    local i = J.RunInstance(S.instance)
    for _, b in ipairs(i and i.bosses or {}) do
        local up = not (S.bosses[b.name] or S.before[b.name])
        all, left = all + 1, left + (up and 1 or 0)
        if FINAL[b.encounter] then finals, finalsLeft = finals + 1, finalsLeft + (up and 1 or 0) end
    end
    local over
    if all == 0 then over = FINAL[id] or false
    elseif finals == 0 or runLog.db and runLog:Opt("ends") == "all" then over = left == 0
    else over = finalsLeft == 0 or finals == 1 and (FINAL[id] or FINAL[boss and boss.encounter or 0]) end
    if over then Finish(S.bosses[S.order[#S.order]]) end
end

-- The time each part took, from the boss before it, is kept apart from the best whole run.
local function Part(name, secs)
    if S.part or next(S.before) then return end
    local prev = S.order[#S.order - 1]
    local key, took = (prev or "") .. ">" .. name, secs - (prev and S.bosses[prev] or 0)
    local s = Store()
    local best = s.best[S.instance] or {}
    best.parts = best.parts or {}
    S.parts = S.parts or {}
    S.parts[name] = took
    local old = best.parts[key]
    if not old or took < old then
        if old then S.gold = S.gold or {}; S.gold[name] = old end
        best.parts[key] = took
        s.best[S.instance] = best
    end
end

local function Kill(id, name)
    id, name = Num(id), Text(name)
    if not here or not (id or name) then return end
    if not S then Begin(nil, true) end
    if not S then return end
    local b, i = Boss(S.map, id, name)
    name = b and b.name or name or "Boss " .. id
    local now = Now()
    if S.bosses[name] then
        if now - S.started - S.bosses[name] < 60 then return end    -- two events tell of one kill
        Close()                                                     -- it can't die twice: another copy of the place
        Begin(here.at, true)
    elseif S.done and i and i.key ~= S.instance and J.RunInstance(S.instance) then
        -- On to the next wing without leaving
        local from = S.started + S.done
        Close()
        Begin(from)
    end
    Settle(S, i)
    local secs = math.max(0, now - S.started)
    S.bosses[name], S.before[name], S.fight = secs, nil, nil
    S.order[#S.order + 1] = name
    if not S.done then Part(name, secs) end
    Tell("kill", S, name)
    CheckEnd(id, b)
end

---------------------------------------------------------------------------
-- Coming and going
---------------------------------------------------------------------------
local function Away() return (runLog.db and runLog:Opt("away") or 30) * 60 end

-- New instances in the last hour, for the counter.
local function Entered(add)
    local s, now, out = Store(), Now(), {}
    for _, t in ipairs(s.entered) do if type(t) == "number" and now - t < 3600 and t <= now then out[#out + 1] = t end end
    if add then out[#out + 1] = now end
    s.entered = out
    return #out, out[1] and 3600 - (now - out[1]) or nil
end
J.RunsEntered = Entered

local function Place()
    local inside, kind = IsInInstance()
    inside, kind = Plain(inside), Plain(kind)
    if not (inside and (kind == "party" or kind == "raid")) then return nil end
    local name, _, difficulty, _, _, _, _, map = GetInstanceInfo()
    map = Num(map)
    return map and { map = map, name = Text(name) or "Map " .. map, raid = kind == "raid" or nil, difficulty = Num(difficulty), at = Now() }
end

local function Look(mid)
    local place, now = Place(), Now()
    if not place then
        if here then
            M.char.runWas = { map = here.map, uid = here.uid, t = now }
            here = nil
            if S and not S.left then S.left = now; S.seen = now; if S.done then Save() end; Tell("change") end
        end
        return
    end
    if here and here.map == place.map then return Guess() end
    here = place
    here.mid = mid and true or nil
    local was = M.char.runWas
    local back = S and S.map == here.map
    if back and S.done and S.left and #Wings(here.map) > 1 then back = false end     -- another wing, most likely
    if back and now - (S.left or S.seen or now) > Away() then back = false end
    if S and not back then Close() end
    if not back and not mid and not (was and was.map == here.map and now - (was.t or 0) < RESPAWN and #Wings(here.map) < 2) then Entered(true) end
    if S then
        S.left, S.seen = nil, now
        Guess()
        People()
        Rebase()
        Tell("change")
    elseif runLog.db and runLog:Opt("start") == "fight" then Tell("change")
    else Begin(here.at) end
end

-- A creature's GUID names the copy of the instance it's in. A different one than before means
-- the place was reset while you were out.
local function SeeUnit(unit)
    if not here or here.uid then return end
    local guid = Text(UnitGUID(unit))
    if not guid or Plain(UnitPlayerControlled and UnitPlayerControlled(unit)) then return end
    local kind, _, _, map, uid = strsplit("-", guid)
    if kind ~= "Creature" or tonumber(map) ~= here.map or not uid then return end
    here.uid = uid
    if not S then return end
    if S.uid and S.uid ~= uid then
        local mine = S
        Close(mine.seen < here.at and mine.seen or nil)
        Begin(here.at)
    end
    if S then S.uid = uid end
end

-- "%s has been reset."
local function WasReset(msg)
    msg = Text(msg)
    local form = msg and Text(INSTANCE_RESET_SUCCESS)
    if not form then return end
    local name = msg:match("^" .. form:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", "(.+)") .. "$")
    if not name then return end
    M.char.runWas = nil
    if S and not here and S.game == name then Close() end
end

local function Fight(id, name)
    if not here then return end
    if not S then Begin() end
    if id and S then
        local b = Boss(S.map, Num(id), Text(name))
        S.fight = b and b.name or Text(name) or Num(id) and "Boss " .. Num(id) or nil
    end
end

function J.RunEnd()
    if not S then return end
    if here then here.over = true end
    Close(Now())
end

function J.RunValue(run)
    local sum = 0
    for id, n in pairs(run.items) do sum = sum + (CF.Items.Price(id) or CF.Items.Vendor(id) or 0) * n end
    return sum
end

local EVENTS = {
    PLAYER_ENTERING_WORLD = function() Look() end,
    ZONE_CHANGED_NEW_AREA = function() Look() end,
    ZONE_CHANGED = Guess,
    ZONE_CHANGED_INDOORS = Guess,
    PLAYER_REGEN_DISABLED = function() if here and not S then Fight() end end,
    ENCOUNTER_START = Fight,
    ENCOUNTER_END = function(id, name, _, _, won)
        if not here then return end
        won = Num(won)
        if won == 1 then return Kill(id, name) end
        if won ~= 0 then return end
        if not S then Begin(nil, true) end
        if not S then return end
        local b = Boss(S.map, Num(id), Text(name))
        name = b and b.name or Text(name) or S.fight or "A boss"
        S.wipes[name], S.fight = (S.wipes[name] or 0) + 1, nil
        Tell("wipe", S, name)
    end,
    BOSS_KILL = Kill,
    PLAYER_DEAD = function()
        if not (S and here) or S.done or Plain(UnitIsFeignDeath and UnitIsFeignDeath("player")) then return end
        S.deaths = S.deaths + 1
        Tell("change")
    end,
    GROUP_ROSTER_UPDATE = People,
    PLAYER_XP_UPDATE = Experience,
    PLAYER_MONEY = Coins,
    BAG_UPDATE_DELAYED = ItemsSoon,
    UPDATE_INSTANCE_INFO = function() if S and here and Now() - S.started < 60 then Lockout() end end,
    CHAT_MSG_SYSTEM = WasReset,
    PLAYER_TARGET_CHANGED = function() SeeUnit("target") end,
    UPDATE_MOUSEOVER_UNIT = function() SeeUnit("mouseover") end,
    PLAYER_LOGOUT = function() if S then S.seen = here and Now() or S.seen; if S.done then Save() end end end,
}

local function Tick()
    if not S then return end
    if here then S.seen = Now()
    elseif Now() - (S.left or S.seen) > Away() then Close() end
end

-- Everything a run needs, so a saved one from another version can't break it.
local function Load()
    local r = M.char.run
    if type(r) ~= "table" or type(r.instance) ~= "string" or not Num(r.started) or not Num(r.map) or r.started > Now() + 60 then return nil end
    for _, k in ipairs({ "bosses", "order", "wipes", "before", "items", "who" }) do if type(r[k]) ~= "table" then r[k] = {} end end
    for _, k in ipairs({ "deaths", "xp", "money" }) do r[k] = Num(r[k]) or 0 end
    r.seen, r.name = Num(r.seen) or r.started, r.name or "A run"
    return r
end

function J.RunUse(f)
    users[f] = true
    if on then return end
    on = true
    S = Load()
    M.char.run = S
    here = nil
    if S then S.left = S.left or S.seen end
    for event, fn in pairs(EVENTS) do CF.On(event, fn) end
    ticker = C_Timer.NewTicker(10, function() CF.Try("run", Tick) end)
    Look(true)
    Tick()
end

function J.RunDrop(f)
    users[f] = nil
    if next(users) or not on then return end
    on = false
    for event, fn in pairs(EVENTS) do CF.Off(event, fn) end
    ticker:Cancel()
    if S then S.seen = here and Now() or S.seen end
    S, here, have = nil, nil, nil           -- it stays in char.run, for when it's switched on again in time
end

function J.RunNow() return S, here ~= nil end
function J.Run() if S and not S.done then return S end end
function J.RunSecs(run) return run.done or math.max(0, (run.left or Now()) - run.started) end

---------------------------------------------------------------------------
-- Following the group leader
---------------------------------------------------------------------------
-- d = { map, t, part, bosses = { { id, secs, name }, ... } }, checked where it came in (below).
function J.RunAdopt(d, from)
    if not here or here.map ~= d.map or S and S.done then return false end
    if not S then Begin(d.t) end
    local shift = S.started - d.t
    for name, secs in pairs(S.bosses) do S.bosses[name] = math.max(0, secs + shift) end
    S.started = d.t
    local known = #Wings(S.map) > 0
    for _, k in ipairs(d.bosses) do
        local b, i = Boss(S.map, k[1], k[3])
        if b or not known then
            local name = b and b.name or k[3]
            if not S.bosses[name] then S.order[#S.order + 1] = name end
            S.bosses[name], S.before[name] = k[2], nil
            Settle(S, i)
        end
    end
    table.sort(S.order, function(a, b) return S.bosses[a] < S.bosses[b] end)
    S.part, S.from = d.part or nil, from
    Tell("change")
    return true
end

local TOPIC = "run"
local PARTY = LE_PARTY_CATEGORY_INSTANCE or 2
local LONGEST = 12 * 3600
local share

local function Channel()
    if not IsInGroup() then return nil end
    return IsInGroup(PARTY) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY"
end

local function Leading() return Plain(UnitIsGroupLeader and UnitIsGroupLeader("player")) == true end

local function State()
    local list = {}
    for _, name in ipairs(S.order) do
        local b = Boss(S.map, nil, name)
        list[#list + 1] = ("%d,%d,%s"):format(b and b.encounter or 0, S.bosses[name], Clean(name):sub(1, 48))
    end
    return ("s:%d:%d:%s:%s"):format(S.map, S.started, S.part and "p" or "w", table.concat(list, ";"))
end

local function Read(text)
    if type(text) ~= "string" or #text > 4000 then return nil end
    local ask = text:match("^%?:(%d+)$")
    if ask then return nil, tonumber(ask) end
    local map, t, part, rest = text:match("^s:(%d+):(%d+):([pw]):([^|%c]*)$")
    map, t = tonumber(map), tonumber(t)
    local now = Now()
    if not (map and t) or t > now + 60 or t < now - LONGEST then return nil end
    t = math.min(t, now)
    local d = { map = map, t = t, part = part == "p" or nil, bosses = {} }
    for item in rest:gmatch("[^;]+") do
        local id, secs, name = item:match("^(%d+),(%d+),([^,;]+)$")
        id, secs = tonumber(id), tonumber(secs)
        if not id or #d.bosses >= 40 or secs > now - t + 60 or #name > 60 then return nil end
        d.bosses[#d.bosses + 1] = { id > 0 and id or nil, secs, name }
    end
    return d
end
J.RunRead = Read        -- for tests

-- The unit in your group a message came from. Half a name counts when it fits one person.
local function Sender(name)
    local function Tidy(s) return (s:gsub("%-", " "):lower()) end
    name = Tidy(name)
    local first, found = name:match("^%S+"), nil
    local raid = IsInRaid()
    for i = 1, raid and Num(GetNumGroupMembers()) or 4 do
        local unit = (raid and "raid" or "party") .. i
        local full = Plain(UnitExists(unit)) and CF.Crafts.FullName(unit)
        full = full and Tidy(full)
        if full == name then return unit end
        if full and full:match("^%S+") == first and not (full:find(" ", 1, true) and name:find(" ", 1, true)) then
            if found then return nil end
            found = unit
        end
    end
    return found
end

-- The leader's state goes out after a start, a kill, or a question, at most every 5 seconds.
local function Send(f)
    if f.sending then return end
    f.sending = true
    f:After(f.sentAt and math.max(1, 5 - (GetTime() - f.sentAt)) or 1, function()
        f.sending = nil
        local channel = Channel()
        if channel and S and here and not S.done and Leading() then
            f.sentAt = GetTime()
            CF.Comms.Send(TOPIC, State(), channel)
        end
    end)
end

local function Ask(f)
    local channel = Channel()
    if channel and here and not (S and S.done) and f:Opt("follow") and not Leading() then CF.Comms.Send(TOPIC, "?:" .. here.map, channel) end
end

local HEARD = { PARTY = true, RAID = true, INSTANCE_CHAT = true }
local function Heard(f, text, sender, channel)
    if not (HEARD[channel] and here) then return end
    local d, ask = Read(text)
    if ask then
        if ask == here.map and Sender(sender) then Send(f) end
        return
    end
    if not d or not f:Opt("follow") or Leading() then return end
    local unit = Sender(sender)
    if unit and Plain(UnitIsGroupLeader(unit)) == true then J.RunAdopt(d, sender) end
end

share = CF:NewFeature("journal", {
    key = "runShare", label = "Share runs with the group", page = "runs",
    tip = "In a dungeon or raid, the group leader's start time and the bosses done go to everyone in the group who has this on. So someone "
        .. "who comes in later, or was disconnected, has the right clock. While it's on, that much is sent to your group and nothing else.",
    options = {
        { key = "follow", label = "Follow the group leader's run", default = true, tip = "Takes over the leader's start time and kills. The leader needs this on too." },
    },
    events = {
        GROUP_ROSTER_UPDATE = function(f)
            local channel = Channel()
            if channel ~= f.channel then f.channel = channel; if channel then Ask(f) end end
        end,
    },
    Enable = function(f)
        f.sending, f.sentAt, f.place, f.channel = nil, nil, nil, Channel()
        if not f.told then
            f.told = true
            CF.Comms.On(TOPIC, function(...) if f.active then Heard(f, ...) end end)
        end
        J.OnRun("share", function(what)
            if not f.active then return end
            if what == "kill" or what == "start" then Send(f) end
            if here and f.place ~= here then
                f.place = here
                Ask(f)
                f:After(25, function() if f.place == here and not (S and S.from) then Ask(f) end end)
            end
        end)
        J.RunUse(f)
        if here then f.place = here; Ask(f) end
    end,
    Disable = function(f) J.RunDrop(f) end,
})

---------------------------------------------------------------------------
-- Starting dungeons over
---------------------------------------------------------------------------
function J.ResetDungeons()
    if not ResetInstances then return Say("this client doesn't let addons do that.") end
    if Plain((IsInInstance())) then return Say("leave the dungeon first.") end
    if IsInGroup() and not Leading() then return Say("only the group leader can reset dungeons.") end
    local n = Entered()
    W.Confirm(("Reset all of your dungeons?%s"):format(n > 0 and ("\n\nNew instances in the last hour that we saw: %d."):format(n) or ""), "Reset",
        function() ResetInstances() end)
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local win, alone
local LEFT = { { 150, flex = true }, { 34, "RIGHT" }, { 62, "RIGHT" } }
local RIGHT = { { 92 }, { 110, flex = true }, { 62, "RIGHT" }, { 60, "RIGHT" }, { 50, "RIGHT" }, { 50, "RIGHT" } }
local DROPS = { { 150, flex = true }, { 34, "RIGHT" } }

function J.RunText(r)
    local text = r.done and ("%s in %s"):format(r.name, Clock(r.secs)) or ("%s, not finished after %s"):format(r.name, Clock(r.secs))
    local killed = 0
    for _, b in ipairs(r.bosses) do if b.at then killed = killed + 1 end end
    text = text .. (": %d %s"):format(killed, killed == 1 and "boss" or "bosses")
    if r.wipes > 0 then text = text .. (", %d %s"):format(r.wipes, r.wipes == 1 and "wipe" or "wipes") end
    if r.deaths > 0 then text = text .. (", I died %s"):format(r.deaths == 1 and "once" or r.deaths .. " times") end
    local best = Store().best[r.instance]
    if r.done and not r.part and best and best.secs == r.secs and best.t == r.started then text = text .. ". My best so far" end
    return text .. "."
end

local function ShareRun(r)
    local open = ChatFrameUtil and ChatFrameUtil.OpenChat or ChatFrame_OpenChat
    if open then open(J.RunText(r)) end
end

local function RunTip(tt, r)
    tt:SetText(r.name, 1, 1, 1)
    tt:AddLine(date("%b %d %Y, %H:%M", r.started) .. (r.char ~= "" and ", " .. r.char or ""), 0.8, 0.8, 0.8)
    if r.part then tt:AddLine("Not from the start, so it doesn't count as a best time.", 0.6, 0.6, 0.6, true) end
    for _, b in ipairs(r.bosses) do
        tt:AddDoubleLine(b.name, (b.wipes > 0 and W.C(W.RED, b.wipes == 1 and "1 wipe  " or b.wipes .. " wipes  ") or "") .. (b.at and Clock(b.at) or "still up"), 1, 1, 1, 0.8, 0.8, 0.8)
    end
    if r.xp > 0 then tt:AddDoubleLine("Experience", BreakUpLargeNumbers and BreakUpLargeNumbers(r.xp) or r.xp, 0.7, 0.7, 0.7, 1, 1, 1) end
    if r.money > 0 then tt:AddDoubleLine("Money", CF.Loot.Money(r.money), 0.7, 0.7, 0.7, 1, 1, 1) end
    for i, it in ipairs(r.items) do
        if i > 12 then tt:AddLine(("and %d more"):format(#r.items - 12), 0.6, 0.6, 0.6) break end
        tt:AddLine(W.ItemName(it[1]) .. (it[2] > 1 and " x" .. it[2] or ""), 1, 1, 1)
    end
    if #r.who > 0 then tt:AddLine("With " .. table.concat(r.who, ", "), 0.6, 0.6, 0.6, true) end
end

-- The page: a tab of the dungeon window, or in a window of its own while that one is off.
local function MakePage()
    local w = CreateFrame("Frame", nil, UIParent)
    w.sum = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.sum, w, 14, 4, nil, 14)

    -- x from the left; a list with no width reaches to right from the right edge, one with no x hangs there.
    local function List(columns, labels, x, width, right)
        local head, list = W.ListHeader(w, columns, labels), W.List(w, columns, 20, 15)
        if x then
            head:SetPoint("TOPLEFT", x, -36)
            list:SetPoint("TOPLEFT", x, -58)
            list:SetPoint("BOTTOMLEFT", x, 44)
        end
        if right then
            head:SetPoint("TOPRIGHT", -right, -36)
            list:SetPoint("TOPRIGHT", -right, -58)
            list:SetPoint("BOTTOMRIGHT", -right, 44)
        end
        if width then
            head:SetWidth(width)
            list:SetWidth(width)
        end
        return list
    end
    w.places = List(LEFT, { "Dungeon or raid", "Runs", "Best" }, 14, 270)
    w.runs = List(RIGHT, { "When", "Character", "Time", "Bosses", "Wipes", "Deaths" }, 296, nil, 226)
    w.drops = List(DROPS, { "What you got there", "" }, nil, 198, 14)

    local prev
    local function Add(label, width, fn, tip)
        local b = W.Button(w, label, width, 22, fn)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("BOTTOMLEFT", 14, 12) end
        if tip then W.Tooltip(b, tip) end
        prev = b
        return b
    end
    w.chat = Add("Put in chat", 100, function() if w.run then ShareRun(w.run) end end, "Writes the picked run in your chat box. You choose where it goes and press Enter.")
    w.splits = Add("As text", 80, function() if w.run and J.SplitsText then W.TextBox("Splits", "Copy it with Ctrl-C.", J.SplitsText(w.run)) end end,
        "The picked run boss by boss, to copy.")
    w.delete = Add("Delete run", 100, function()
        if not w.run then return end
        local log = Store().log
        for i, line in ipairs(log) do if line == w.run.line then table.remove(log, i) break end end
        w.Update()
    end)
    w.clear = Add("Delete all here", 110, function()
        local key = w.key
        if not key then return end
        W.Confirm(("Delete every run of %s, with its best time?"):format(w.keyName or "this place"), "Delete", function()
            local s, keep = Store(), {}
            for _, line in ipairs(s.log) do
                local r = Unpack(line)
                if r and r.instance ~= key then keep[#keep + 1] = line end
            end
            s.log, s.best[key], s.count[key] = keep, nil, nil
            w.Update()
        end)
    end, "The runs and the best time of the place picked on the left.")
    w.reset = Add("Reset dungeons", 120, function() J.ResetDungeons() end, "Asks first. It resets every dungeon nobody is in, as the game's own menu does.")
    w.hour = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.hour:SetPoint("LEFT", prev, "RIGHT", 10, 0)

    function w.Update()
        local s, places, byKey = Store(), {}, {}
        local function Of(key, name)
            local p = byKey[key]
            if not p then p = { key = key, name = name, n = 0 }; byKey[key] = p; places[#places + 1] = p end
            p.name = p.name or name
            return p
        end
        for _, r in ipairs(J.RunLog()) do local p = Of(r.instance, r.name); p.n = p.n + 1 end
        for key, b in pairs(s.best) do if type(b) == "table" and b.secs then Of(key, b.name).best = b.secs end end
        table.sort(places, function(a, b) return (a.name or a.key) < (b.name or b.key) end)
        if not byKey[w.key or ""] then w.key = places[1] and places[1].key end
        local rows = {}
        for i, p in ipairs(places) do
            rows[i] = { cols = { p.name or p.key, p.n, p.best and Clock(p.best) or "-" }, mark = p.key == w.key,
                onClick = function() w.key, w.run = p.key, nil; w.Update() end }
        end
        w.places:SetData(rows, "Nothing yet.")
        w.keyName = w.key and byKey[w.key].name

        rows = {}
        local found, total, whole, got = nil, 0, 0, {}
        for i, r in ipairs(w.key and J.RunLog(w.key) or {}) do
            if w.run and r.line == w.run.line then found = r end
            if r.done and not r.part then total, whole = total + r.secs, whole + 1 end
            for _, it in ipairs(r.items) do got[it[1]] = (got[it[1]] or 0) + it[2] end
            local killed = 0
            for _, b in ipairs(r.bosses) do if b.at then killed = killed + 1 end end
            rows[i] = { cols = { date("%b %d, %H:%M", r.started), r.char, r.done and Clock(r.secs) or W.C(W.GREY, Clock(r.secs)), killed,
                r.wipes > 0 and r.wipes or "-", r.deaths > 0 and r.deaths or "-" }, mark = found == r, tip = function(tt) RunTip(tt, r) end,
                onClick = function() w.run = r; w.Update() end }
        end
        w.run = found
        w.runs:SetData(rows, runLog.active and "No runs in the log yet." or "The run log is off: only best times are kept.")
        local best = w.key and s.best[w.key]
        w.sum:SetText(w.key and ("%s: %d finished%s%s. A grey time is a run that wasn't finished. Hover over a run for its bosses and loot."):format(
            w.keyName or w.key, s.count[w.key] or 0, best and best.secs and ", best " .. Clock(best.secs) or "",
            whole > 0 and (", %s on average"):format(Clock(total / whole)) or "")
            or "Switch on Run log, and runs show here after your next dungeon.")
        local ids = {}
        for id in pairs(got) do ids[#ids + 1] = id end
        table.sort(ids, function(a, b) if got[a] ~= got[b] then return got[a] > got[b] end return a < b end)
        for i, id in ipairs(ids) do ids[i] = { cols = { W.ItemName(id), got[id] > 1 and got[id] or "" }, itemID = id } end
        w.drops:SetData(ids, "Nothing yet.")
        for _, b in ipairs({ w.chat, w.splits, w.delete }) do b:SetAlpha(w.run and 1 or 0.4) end
        local n, wait = Entered()
        w.hour:SetText(on and n > 0 and ("%d new this hour (Classic allows %d%s)"):format(n, PER_HOUR,
            n >= PER_HOUR and wait and ", next in " .. math.ceil(wait / 60) .. " min" or "") or "")
    end
    return w
end

function J.OpenRuns(key)
    if not win then
        win = MakePage()
        J.runsPage = win
    end
    if key then win.key, win.run = key, nil end
    local host = J.RunsTab()
    if host then
        if alone then alone:Hide() end
    else
        if not alone then
            alone = J.SmallWindow("ConvrgeForeverRuns", "Runs", 960, 460)
            alone:SetFrameStrata("DIALOG")
            alone.page = CreateFrame("Frame", nil, alone)
            alone.page:SetPoint("TOPLEFT", 0, -30)
            alone.page:SetPoint("BOTTOMRIGHT")
            function alone:Refresh() if win:GetParent() == self.page then win.Update() end end
        end
        host = alone.page
    end
    win:SetParent(host)
    win:ClearAllPoints()
    win:SetAllPoints(host)
    win:Show()
    if host == (alone and alone.page) then alone:Open() else W.ApplySkin() end
    win.Update()
end

J.OnRun("window", function(what) if win and win:IsVisible() and (what == "end" or what == "close") then win.Update() end end)

J.Command("runs", function(rest)
    rest = strtrim(rest or "")
    if rest:lower() == "reset" then return J.ResetDungeons() end
    local i = rest ~= "" and J.FindInstance and J.FindInstance(rest)
    J.OpenRuns(i and i.key)
end, "/cf runs <dungeon> (your runs and best times), /cf runs reset")

---------------------------------------------------------------------------
-- The log
---------------------------------------------------------------------------
runLog = CF:NewFeature("journal", {
    key = "runLog", label = "Run log", page = "runs",
    tip = "Times your dungeon and raid runs and keeps them: each boss, wipes, your deaths, who was there, experience, money and what you got. "
        .. "A run goes on after a reload, a disconnect or a trip to town. The last 300 are kept, and best times for good.",
    options = {
        { key = "start", label = "The clock starts", kind = "choice", default = "enter", choices = { { "enter", "When you go in" }, { "fight", "At the first fight" } } },
        { key = "ends", label = "It's finished with", kind = "choice", default = "last", choices = { { "last", "The end boss" }, { "all", "Every boss" } },
          tip = "Where we don't know which boss is the end, it takes every boss." },
        { key = "away", label = "Over after minutes outside", kind = "stepper", min = 1, max = 120, step = 1, big = 10, default = 30 },
        { key = "quality", label = "Items kept, from quality", kind = "choice", default = 2,
          choices = { { 1, "Common" }, { 2, "Uncommon" }, { 3, "Rare" }, { 4, "Epic" } } },
        { key = "who", label = "Keep who was in the group", default = true },
        { key = "say", label = "Say the time in chat at the end", default = true, tip = "Only you see it." },
        { label = "Open your runs", kind = "button", click = function() J.OpenRuns() end },
        { label = "Reset dungeons", kind = "button", click = function() J.ResetDungeons() end, tip = "Asks first. It resets every dungeon nobody is in, as the game's own menu does." },
        { label = "The start, the end and the time outside also count for the panel and the splits.", kind = "note" },
    },
    Enable = function(f) J.RunUse(f) end,
    Disable = function(f) J.RunDrop(f) end,
})
