-- Map & Travel: sharing what you gathered, as text to paste or live with your guild and group.
--
--   T.Gather.Share (S)
--     S.Read(text)          a shared text: { by, set, count }, or nil and why not
--     S.Add(by, set, at)    takes spots in; returns how many were new and how many we had.
--     S.Count(by, set)      the same numbers and { [name] = { new, had } }, without adding any
--     S.Pick(scope, kinds)  your own spots: scope = "zone" | "continent" | "all"
--     S.Text(set)           them as text to share
--     S.Sync()              asks guild and group for theirs, only on a click
--     S.Clear(by)           forgets what somebody shared, or everybody without a name
--     S.People()            { { by, count }, ... }
--     S.Open(), S.AskClear()
--   T.Gather.Shared()       { c, n, w, name, node, kind, by, last (0: not known) }
--
-- A set is { [continent] = { [name] = { { north, west }, ... } } }, whole yards like the log's.
-- What others shared is kept apart from what you gathered, and never sent on:
--   db.sharedSpots[continent][name] = { "north:west:last:who", ... }
--   db.sharedSeen[who] = { at, [cell] = hash of the list we got }
--
-- Messages (Comms.lua), to guild or group only, never to one player:
--   gathnew    "1;<continent>;<spots>"          just gathered, a spot I didn't have
--   gathhave   "1;<cell>:<hash>;..."            what I have; "1?" asks the others for theirs
--   gathask    "1;<name>;<cell>,<cell>"         may I have these of yours
--   gathlist   "1;<cell>;<hash>;<spots>"
-- A cell is a kind on a square of 2000 yards: "<continent><h, o, p, c or f><column><row>". Spots
-- are "<name>=<three characters north><three west>...;<name>=...", and only names we know count.

local _, CF = ...
local T, W = CF.Map, CF.W
local M = CF.modules.map
local N, A = T.Nodes, T.Gather
local Plain = CF.Plain
local floor, max, min = math.floor, math.max, math.min
local S = {}
A.Share = S

local TAG = "CFGATHER1"
local SAME, SAME_POOL = 15, 30          -- yards that make it the same spot; pools are noted from where you stood
local MOST, MOST_EACH = 10000, 4000     -- shared spots kept, in all and from one player
local MOST_PEOPLE = 100
local KINDS = { { "herb", "Herbs" }, { "ore", "Ore" }, { "pool", "Fishing pools" }, { "chest", "Chests" }, { "crate", "Crates of food" } }
local LETTER = { herb = "h", ore = "o", pool = "p", chest = "c", crate = "f" }
local OF_LETTER = {}
for kind, l in pairs(LETTER) do OF_LETTER[l] = kind end
local live              -- the feature
local win

local function Has(list, v) for _, x in ipairs(list) do if x == v then return true end end end
local function Say(text) CF.Print(text, M.title) end
local function Refresh() if win and win:IsShown() then win:Refresh() end end

---------------------------------------------------------------------------
-- Spots as text
---------------------------------------------------------------------------
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local HALF, EDGE = 23328, 20000         -- three digits of base 36 hold twice HALF; no world is wider than EDGE
local function Three(v)
    v = v + HALF
    local a, b = floor(v / 1296), floor(v / 36) % 36
    return DIGITS:sub(a + 1, a + 1) .. DIGITS:sub(b + 1, b + 1) .. DIGITS:sub(v % 36 + 1, v % 36 + 1)
end

local function Pack(spots)
    local out = {}
    for i, s in ipairs(spots) do out[i] = Three(s[1]) .. Three(s[2]) end
    table.sort(out)
    return table.concat(out)
end

-- nil for anything that isn't a list of places a world has.
local function Unpack(text)
    if type(text) ~= "string" or #text == 0 or #text % 6 ~= 0 or text:find("[^0-9a-z]") then return nil end
    local out = {}
    for i = 1, #text, 6 do
        local n, w = tonumber(text:sub(i, i + 2), 36) - HALF, tonumber(text:sub(i + 3, i + 5), 36) - HALF
        if math.abs(n) >= EDGE or math.abs(w) >= EDGE then return nil end
        out[#out + 1] = { n, w }
    end
    return out
end

local function Node(name)
    local node = type(name) == "string" and N.Get(name)
    return node and node.name == name and node or nil
end
local function Continent(c)
    c = tonumber(c)
    return c and (CF.GatherData.SEEN[c] or CF.GatherData.CLASSIC[c]) and c or nil
end

-- "Peacebloom=...;Silverleaf=...", and back: { [name] = spots }
local function Write(names)
    local out = {}
    for name, spots in pairs(names) do out[#out + 1] = name .. "=" .. Pack(spots) end
    table.sort(out)
    return table.concat(out, ";")
end
local function Read(text)
    local out = {}
    for part in text:gmatch("[^;]+") do
        local name, packed = part:match("^([^=]+)=(.+)$")
        local spots = Node(name) and Unpack(packed)
        if not spots or out[name] then return nil end
        out[name] = spots
    end
    return next(out) and out or nil
end

local function Hash(text)
    local h = 7
    for i = 1, #text do h = (h * 31 + text:byte(i)) % 1073741789 end
    return ("%x"):format(h)
end

-- A name somebody else sent, safe to save and show.
local function Clean(name)
    if type(name) ~= "string" then return nil end
    name = strtrim((name:gsub("[%c|:;=]", "")))
    if #name > 40 then name = name:sub(1, 40):gsub("[\192-\255][\128-\191]*$", "") end
    return name ~= "" and name or nil
end
-- "Anna Reed", or "Anna-Reed" from the server: one spelling.
local function Name(sender)
    if Ambiguate then sender = Ambiguate(sender, "none") end
    return Clean((sender:gsub("%-", " ")))
end
local function IsMe(name)
    local me = CF.PlayerName()
    return me ~= nil and name ~= nil and Name(me):lower() == name:lower()
end

---------------------------------------------------------------------------
-- What others shared
---------------------------------------------------------------------------
local shared

function A.Shared()
    if shared then return shared end
    if not M.db then return {} end
    shared = {}
    for c, names in pairs(M.db.sharedSpots or {}) do
        for name, spots in pairs(names) do
            local node = Node(name)
            for _, text in ipairs(node and spots or {}) do
                local n, w, last, by = strsplit(":", text)
                n, w = tonumber(n), tonumber(w)
                if n and w and by then
                    shared[#shared + 1] = { c, n, w, name = name, node = node, kind = node.kind, last = tonumber(last) or 0, by = by }
                end
            end
        end
    end
    return shared
end

local function Save()
    local all = {}
    for _, s in ipairs(A.Shared()) do
        all[s[1]] = all[s[1]] or {}
        local names = all[s[1]]
        names[s.name] = names[s.name] or {}
        table.insert(names[s.name], ("%d:%d:%d:%s"):format(s[2], s[3], s.last, s.by))
    end
    M.db.sharedSpots = next(all) and all or nil
end

local function Keep(test)
    local list, gone = A.Shared(), 0
    for i = #list, 1, -1 do if not test(list[i]) then table.remove(list, i); gone = gone + 1 end end
    if gone > 0 then Save() end
    return gone
end

function S.Drop(set) return Keep(function(s) return not set[s] end) end

function S.Clear(by)
    Keep(function(s) return by ~= nil and s.by ~= by end)
    if M.db.sharedSeen then
        if by then M.db.sharedSeen[by:lower()] = nil else M.db.sharedSeen = nil end
    end
    A.Redraw()
    Refresh()
end

function S.People()
    local count, out = {}, {}
    for _, s in ipairs(A.Shared()) do count[s.by] = (count[s.by] or 0) + 1 end
    for by, n in pairs(count) do out[#out + 1] = { by = by, count = n } end
    table.sort(out, function(a, b) if a.count ~= b.count then return a.count > b.count end return a.by < b.by end)
    return out
end

-- Spots of these names by where they are, so a long list needn't look at each of them.
local function Index(set)
    local idx = {}
    local function Put(s)
        local key = s[1] .. s.name .. floor(s[2] / SAME_POOL) .. ":" .. floor(s[3] / SAME_POOL)
        idx[key] = idx[key] or {}
        table.insert(idx[key], s)
    end
    for _, list in ipairs({ A.Own(), A.Shared() }) do
        for _, s in ipairs(list) do if set[s[1]] and set[s[1]][s.name] then Put(s) end end
    end
    local function Find(c, node, n, w)
        local yards, x, y = node.kind == "pool" and SAME_POOL or SAME, floor(n / SAME_POOL), floor(w / SAME_POOL)
        for i = x - 1, x + 1 do
            for j = y - 1, y + 1 do
                for _, s in ipairs(idx[c .. node.name .. i .. ":" .. j] or {}) do
                    if (s[2] - n) ^ 2 + (s[3] - w) ^ 2 <= yards * yards then return s end
                end
            end
        end
    end
    return Find, Put
end

local function Take(by, set, at, dry)
    local Find, Put = Index(set)
    local all, theirs = #A.Shared(), 0
    for _, s in ipairs(shared or {}) do if s.by == by then theirs = theirs + 1 end end
    local new, had, full, names, changed = 0, 0, 0, {}, false
    for c, list in pairs(set) do
        for name, spots in pairs(list) do
            local node, t = Node(name), names[name] or { 0, 0 }
            names[name] = t
            for _, p in ipairs(spots) do
                local old = Find(c, node, p[1], p[2])
                if old then
                    had, t[2] = had + 1, t[2] + 1
                    if not dry and at and old.by and at > old.last then old.last, changed = at, true end
                elseif all + new >= MOST or theirs + new >= MOST_EACH then
                    full = full + 1
                else
                    new, t[1] = new + 1, t[1] + 1
                    local s = { c, p[1], p[2], name = name, node = node, kind = node.kind, last = at or 0, by = by }
                    Put(s)      -- two at the same place in one list count once
                    if not dry then shared[#shared + 1] = s end
                end
            end
        end
    end
    if not dry and (new > 0 or changed) then
        Save()
        A.Redraw()
        Refresh()
    end
    return new, had, names, full
end
function S.Add(by, set, at) return Take(by, set, at) end
function S.Count(by, set) return Take(by, set, nil, true) end

-- One you gather yourself is yours from then on.
A.On(function(name, kind, c, n, w, new)
    if not new then return end
    local yards = kind == "pool" and SAME_POOL or SAME
    if Keep(function(s) return s[1] ~= c or s.name ~= name or (s[2] - n) ^ 2 + (s[3] - w) ^ 2 > yards * yards end) > 0 then
        A.Redraw()
        Refresh()
    end
end)

---------------------------------------------------------------------------
-- As text
---------------------------------------------------------------------------
local function Put(set, s)
    set[s[1]] = set[s[1]] or {}
    set[s[1]][s.name] = set[s[1]][s.name] or {}
    table.insert(set[s[1]][s.name], { s[2], s[3] })
end
-- Only what others can know too: no "everything else I open", and nowhere that isn't a world.
local function CanShare(s) return s.node and s.name == s.node.name and Continent(s[1]) and math.abs(s[2]) < EDGE and math.abs(s[3]) < EDGE end

function S.Pick(scope, kinds)
    local set, count = {}, 0
    local map, here = T.Where(), T.WorldPos()
    for _, s in ipairs(A.Own()) do
        if kinds[s.kind] and CanShare(s) and (scope == "all" or scope == "continent" and s[1] == here
            or scope == "zone" and map and N.InZone(map, s[1], s[2], s[3])) then
            Put(set, s)
            count = count + 1
        end
    end
    return set, count
end

function S.Text(set)
    local spots = {}
    for c, names in pairs(set) do spots[c] = Write(names) end
    return CF.Profiles.Pack(TAG, { by = CF.PlayerName() or "?", spots = spots })
end

function S.Read(text)
    local t, why = CF.Profiles.Unpack(TAG, text)
    if why == "kind" then return nil, "These aren't gathering spots shared from ConvrgeForever." end
    local by = t and Clean(t.by)
    if not by or type(t.spots) ~= "table" then return nil, "The text is damaged or cut off. Copy all of it and try again." end
    local set, count, bad = {}, 0, 0
    for c, names in pairs(t.spots) do
        c = type(c) == "number" and Continent(c)
        for part in (type(names) == "string" and names or ""):gmatch("[^;]+") do
            -- A name we don't know (a newer version's) doesn't spoil the rest.
            local one = c and Read(part)
            for name, spots in pairs(one or {}) do
                set[c] = set[c] or {}
                if not set[c][name] then set[c][name] = spots; count = count + #spots end
            end
            if not one then bad = bad + 1 end
        end
    end
    if count == 0 then return nil, "There are no spots in it that this version knows." end
    return { by = by, set = set, count = count, bad = bad }
end

---------------------------------------------------------------------------
-- With guild and group
---------------------------------------------------------------------------
local NEW, HAVE, ASK, LIST = "gathnew", "gathhave", "gathask", "gathlist"
local SQUARE = 2000
local HAVE_EVERY, LIST_EVERY, SYNC_EVERY, SYNC_FOR = 60, 120, 30, 180      -- seconds
local PER_MINUTE = 60                   -- messages read from one player
local MOST_CELLS, MOST_ASKED = 300, 100
local MOST_TEXT = 7000                  -- Comms sends 40 parts of 200 at most

local pending, heard, owed, sentList, saidAt, asks, sync = {}, {}, {}, {}, {}, {}, nil
local talking, listening

local function Channels()
    local out = {}
    if live:Opt("guild") and Plain(IsInGuild()) then out[#out + 1] = "GUILD" end
    -- Your own group; one the game put together for a dungeon or battleground is left out.
    local home = LE_PARTY_CATEGORY_HOME or 1
    if live:Opt("group") and Plain(IsInGroup(home)) then out[#out + 1] = Plain(IsInRaid(home)) and "RAID" or "PARTY" end
    return out
end

local function CellOf(c, node, n, w)
    local x, y = floor((n + EDGE) / SQUARE) + 1, floor((w + EDGE) / SQUARE) + 1
    return c .. LETTER[node.kind] .. DIGITS:sub(x, x) .. DIGITS:sub(y, y)
end

-- { [cell] = text }, or only one cell's
local function MyCells(only)
    local sets, out = {}, {}
    for _, s in ipairs(A.Own()) do
        if CanShare(s) and live:Opt(s.kind) then
            local cell = CellOf(s[1], s.node, s[2], s[3])
            if not only or cell == only then
                sets[cell] = sets[cell] or {}
                sets[cell][s.name] = sets[cell][s.name] or {}
                table.insert(sets[cell][s.name], { s[2], s[3] })
            end
        end
    end
    for cell, names in pairs(sets) do
        local text = Write(names)
        while #text > MOST_TEXT do      -- more than a message holds: always the same ones stay out
            local longest
            for name, spots in pairs(names) do
                table.sort(spots, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
                if not longest or #spots > #names[longest] then longest = name end
            end
            for _ = 1, 50 do table.remove(names[longest]) end
            text = Write(names)
        end
        out[cell] = text
    end
    return out
end

-- What I have, to one channel. Everyone answers a question, so each waits a random while first.
local function Have(channel, asking)
    local parts = {}
    for cell, text in pairs(MyCells()) do parts[#parts + 1] = cell .. ":" .. Hash(text) end
    if #parts == 0 and not asking then return end
    table.sort(parts)
    while #parts > MOST_CELLS do table.remove(parts) end
    saidAt[channel] = GetTime()
    CF.Comms.Send(HAVE, (asking and "1?;" or "1;") .. table.concat(parts, ";"), channel)
end

local answering = {}
local function Answer(channel)
    if answering[channel] then return end
    answering[channel] = true
    local wait = max(2 + math.random() * 18, saidAt[channel] and saidAt[channel] + HAVE_EVERY - GetTime() or 0)
    live:After(wait, function()
        answering[channel] = nil
        if Has(Channels(), channel) then Have(channel) end
    end)
end

-- One list at a time, each given the seconds it takes to send, and questions of ours in between.
-- A message still waiting would be replaced by the next one on its topic.
local function Talk(wait)
    if talking then return end
    talking = true
    live:After(wait or 2, function()
        talking = nil
        local on, now, pause = Channels(), GetTime(), 3
        local q = table.remove(asks, 1)
        if q and Has(on, q.channel) then
            local text = ("1;%s;%s"):format(q.name, table.concat(q.cells, ","))
            CF.Comms.Send(ASK, text, q.channel)
            pause = max(pause, #text / 200 + 2)
        else
            local o = table.remove(owed, 1)
            local key = o and o.channel .. o.cell
            if o and Has(on, o.channel) and not (sentList[key] and now - sentList[key] < LIST_EVERY) then
                local body = MyCells(o.cell)[o.cell]
                if body then
                    sentList[key] = now
                    CF.Comms.Send(LIST, ("1;%s;%s;%s"):format(o.cell, Hash(body), body), o.channel)
                    pause = max(pause, #body / 200 + 3)
                end
            elseif o then
                pause = 0.1
            end
        end
        if #asks > 0 or #owed > 0 then Talk(pause) end
    end)
end

-- Who sent it, when it may be used: a channel that's on, not me, nobody I ignore, and no flood.
local function From(sender, channel)
    if not live.active or #sender > 60 or not Has(Channels(), channel) then return nil end
    local name = Name(sender)
    if not name or IsMe(name) then return nil end
    if C_FriendList and C_FriendList.IsIgnored then
        local ok, ignored = pcall(C_FriendList.IsIgnored, sender)
        if ok and Plain(ignored) then return nil end
    end
    local key, now = name:lower(), GetTime()
    local h = heard[key]
    if not h or now - h.at > 60 then h = { at = now, n = 0 }; heard[key] = h end
    h.n = h.n + 1
    if h.n > PER_MINUTE then return nil end
    return name, key
end

local function Seen(key)
    local all = M.db.sharedSeen or {}
    M.db.sharedSeen = all
    if not all[key] then
        local n, oldest = 0, nil
        for k, s in pairs(all) do
            n = n + 1
            if not oldest or (s.at or 0) < (all[oldest].at or 0) then oldest = k end
        end
        if n >= MOST_PEOPLE then all[oldest] = nil end
        all[key] = {}
    end
    all[key].at = GetServerTime()
    return all[key]
end

local function ReadCell(cell)
    local c, letter, x, y = cell:match("^(%d+)([hopcf])([0-9a-j])([0-9a-j])$")
    if c and #c <= 5 and Continent(c) then return tonumber(c), OF_LETTER[letter], tonumber(x, 36), tonumber(y, 36) end
end

-- Spots of kinds you don't want aren't kept.
local function Wanted(names, kind)
    local out = {}
    for name, spots in pairs(names) do
        local node = Node(name)
        if live:Opt(node.kind) and (not kind or node.kind == kind) then out[name] = spots end
    end
    return next(out) and out or nil
end

local function OnNew(text, sender, channel)
    local by = #text <= 1200 and From(sender, channel)
    local c, body = text:match("^1;(%d+);(.+)$")
    c = Continent(c)
    local names = by and c and Read(body)
    names = names and Wanted(names)
    if names then S.Add(by, { [c] = names }, GetServerTime()) end
end

local function OnHave(text, sender, channel)
    local by, key = From(sender, channel)
    local asking, rest = text:match("^1(%??);([%w:;]*)$")
    if not (by and rest) then return end
    if asking == "?" then Answer(channel) end
    if not (sync and GetTime() < sync.till) or sync.from[key] then return end
    sync.from[key] = true
    sync.people = sync.people + 1
    local got, cells = M.db.sharedSeen and M.db.sharedSeen[key] or {}, {}
    local here, n, w = T.WorldPos()
    for part in rest:gmatch("[^;]+") do
        local cell, hash = part:match("^(%w+):(%x+)$")
        local c, kind, x, y = ReadCell(cell or "")
        if c and #hash <= 8 and live:Opt(kind) and got[cell] ~= hash then
            -- What's around you comes first.
            local far = c == here and ((x + 0.5) * SQUARE - EDGE - n) ^ 2 + ((y + 0.5) * SQUARE - EDGE - w) ^ 2 or 1e12
            cells[#cells + 1] = { cell, far }
        end
    end
    table.sort(cells, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
    local ask = {}
    for i = 1, min(#cells, MOST_ASKED) do ask[i] = cells[i][1] end
    if #ask > 0 then
        asks[#asks + 1] = { name = by, cells = ask, channel = channel }
        Talk()
    end
    Refresh()
end

local function OnAsk(text, sender, channel)
    if not From(sender, channel) then return end
    local name, cells = text:match("^1;([^;]+);([%w,]+)$")
    if not name or not IsMe(name) then return end
    local waiting, n = {}, 0
    for _, o in ipairs(owed) do waiting[o.channel .. o.cell] = true end
    for cell in cells:gmatch("%w+") do
        n = n + 1
        if n > MOST_ASKED or #owed >= MOST_CELLS then break end
        if ReadCell(cell) and not waiting[channel .. cell] then
            waiting[channel .. cell] = true
            owed[#owed + 1] = { cell = cell, channel = channel }
        end
    end
    if #owed > 0 then Talk() end
end

local function OnList(text, sender, channel)
    local by, key = From(sender, channel)
    local cell, hash, body = text:match("^1;(%w+);(%x+);(.+)$")
    if not (by and cell) or Hash(body) ~= hash then return end
    local c, kind, x, y = ReadCell(cell)
    local names = c and live:Opt(kind) and Read(body)
    if not names then return end
    for name, spots in pairs(names) do
        if Node(name).kind ~= kind then return end
        for _, p in ipairs(spots) do
            if floor((p[1] + EDGE) / SQUARE) ~= x or floor((p[2] + EDGE) / SQUARE) ~= y then return end
        end
    end
    local new, _, _, full = S.Add(by, { [c] = names })
    if full == 0 then Seen(key)[cell] = hash end
    if sync and GetTime() < sync.till then sync.new = sync.new + new end
    Refresh()
end

function S.Sync()
    if not live.active then return Say("switch Share spots live on first, in /cf > Map & Travel > Herbs, Ore & Chests.") end
    local on = Channels()
    if #on == 0 then return Say("you're in no guild or group to share with.") end
    if sync and GetTime() - sync.at < SYNC_EVERY then return Say("already asked. Give them a moment.") end
    sync = { at = GetTime(), till = GetTime() + SYNC_FOR, from = {}, people = 0, new = 0 }
    for _, channel in ipairs(on) do Have(channel, true) end
    Say("asked for their spots. They come in over the next few minutes.")
    local this = sync
    live:After(SYNC_FOR, function()
        if sync ~= this then return end
        Say(this.people == 0 and "nobody answered. They need ConvrgeForever with Share spots live on."
            or ("%d new %s from %d %s."):format(this.new, this.new == 1 and "spot" or "spots", this.people, this.people == 1 and "player" or "players"))
        Refresh()
    end)
    Refresh()
end

local function SendNew()
    live.sending = nil
    local c = next(pending)
    if not c then return end
    local text = ("1;%d;%s"):format(c, Write(pending[c]))
    pending[c] = nil
    for _, channel in ipairs(Channels()) do CF.Comms.Send(NEW, text, channel) end
    if next(pending) then live.sending = true; live:After(5, SendNew) end
end

A.On(function(name, kind, c, n, w, new)
    if not (live and live.active and new and live:Opt(kind)) then return end
    if not CanShare({ c, n, w, name = name, node = Node(name) }) then return end
    Put(pending, { c, n, w, name = name })
    if not live.sending then live.sending = true; live:After(5, SendNew) end
end)

local options = {
    { label = "Get theirs now", kind = "button", width = 130, click = function() S.Sync() end, when = function(f) return f.active end,
      tip = "Asks who's online with this on for the spots they've gathered so far. Only what you don't have yet is sent." },
    { label = "Share or take in", kind = "button", width = 130, click = function() S.Open() end },
    { key = "guild", label = "With my guild", default = true },
    { key = "group", label = "With my party or raid", default = true, tip = "Not with groups the game puts together for you." },
}
for _, k in ipairs(KINDS) do
    options[#options + 1] = { key = k[1], label = k[2], default = k[1] ~= "crate", tip = "Both what you send and what you keep of theirs." }
end
live = CF:NewFeature("map", {
    key = "gatherShare", label = "Share spots live", page = "objects", group = "Sharing",
    tip = "New spots you gather go to guild and group members who have this on too, and theirs to you. Only the place and what grows "
        .. "there is sent, not how often you were there. While it's off nothing is sent or taken in. "
        .. "Needs Gathered on the map, which remembers your spots and shows theirs.",
    options = options,
    Enable = function(f)
        for _, t in ipairs({ pending, heard, owed, sentList, saidAt, asks, answering }) do wipe(t) end
        sync, talking, f.sending = nil, nil, nil
        if not listening then
            listening = true
            CF.Comms.On(NEW, function(...) if live.active then OnNew(...) end end)
            CF.Comms.On(HAVE, function(...) if live.active then OnHave(...) end end)
            CF.Comms.On(ASK, function(...) if live.active then OnAsk(...) end end)
            CF.Comms.On(LIST, function(...) if live.active then OnList(...) end end)
        end
        Refresh()
    end,
    Disable = function() sync = nil; Refresh() end,
})

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local scope, kinds = "zone", { herb = true, ore = true, pool = true, chest = true }
local offer             -- a text taken in, waiting for a yes

function S.AskClear()
    local n = #A.Shared()
    if n == 0 then return Say("nobody's spots are kept.") end
    W.Confirm(("Remove all %d spots others shared? Your own stay."):format(n), "Remove", function() S.Clear() end)
end

-- Ours don't grey out by themselves.
local function Allow(b, on) b:SetEnabled(on); b:SetAlpha(on and 1 or 0.4) end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverGatherShare", UIParent, "BackdropTemplate")
    w:SetSize(480, 510)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverGatherShare")
    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Share Gathering Spots")
    W.Button(w, "x", 22, 20, function() w:Hide() end):SetPoint("TOPRIGHT", -8, -8)

    local function Section(text, y)
        local s = W.Section(w, text)
        s:SetPoint("TOPLEFT", 14, -y)
        s:SetPoint("TOPRIGHT", -14, -y)
        return s
    end
    Section("Yours", 38)
    w.scope = W.Pick(w, "Share", { { "zone", "This zone" }, { "continent", "This continent" }, { "all", "Everything" } },
        function() return scope end, function(v) scope = v end, function() w:Refresh() end)
    w.scope:SetPoint("TOPLEFT", 14, -66)
    w.checks = {}
    for i, k in ipairs(KINDS) do
        local c = W.Check(w, k[2], function() return kinds[k[1]] or false end, function(v) kinds[k[1]] = v or nil end, nil, function() w:Refresh() end)
        c:SetPoint("TOPLEFT", 14 + (i - 1) % 3 * 150, -96 - floor((i - 1) / 3) * 24)
        w.checks[i] = c
    end
    w.make = W.Button(w, "Copy as text", 110, 22, function()
        local set, count = S.Pick(scope, kinds)
        if count > 0 then W.TextBox(("Share %d gathering spots"):format(count), "Press Ctrl-C to copy it, then send it to whoever you like.", S.Text(set)) end
    end)
    w.make:SetPoint("TOPLEFT", 14, -150)
    W.Primary(w.make)
    w.count = W.Text(w, 12, 0.7, 0.72, 0.76)
    w.count:SetPoint("LEFT", w.make, "RIGHT", 12, 0)

    Section("From others", 184)
    w.paste = W.Button(w, "Paste a text", 110, 22, function()
        W.TextBox("Take In Gathering Spots", "Paste the text you were given. You see what's in it before anything is added.", "", function(text)
            local t, why = S.Read(text)
            if not t then return why end
            offer = t
            w:Refresh()
        end)
    end)
    w.paste:SetPoint("TOPLEFT", 14, -212)
    w.sync = W.Button(w, "Get theirs now", 110, 22, function() S.Sync() end)
    w.sync:SetPoint("LEFT", w.paste, "RIGHT", 6, 0)
    W.Tooltip(w.sync, "Asks guild and group members who have Share spots live on.")
    w.clear = W.Button(w, "Remove all", 90, 22, S.AskClear)
    w.clear:SetPoint("TOPRIGHT", -14, -212)
    w.no = W.Button(w, "Don't add", 90, 22, function() offer = nil; w:Refresh() end)
    w.no:SetPoint("TOPRIGHT", -14, -212)
    w.add = W.Button(w, "Add", 110, 22, function()
        local t = offer
        if not t then return end
        offer = nil
        local new = S.Add(t.by, t.set)
        Say(("%d %s added, shared by %s."):format(new, new == 1 and "spot" or "spots", t.by))
        w:Refresh()
    end)
    w.add:SetPoint("RIGHT", w.no, "LEFT", -6, 0)
    W.Primary(w.add)
    w.hint = W.Text(w, 11, 0.6, 0.63, 0.67)
    W.Span(w.hint, w, 14, 242, nil, 14)
    w.list = W.Rows(w, 40, 5)
    w.list:SetPoint("TOPLEFT", 14, -278)
    w.list:SetPoint("BOTTOMRIGHT", -14, 14)

    function w:Refresh()
        self.scope.Refresh()
        local _, mine = S.Pick(scope, kinds)
        self.count:SetText(mine == 0 and "None of these gathered yet" or ("%d %s you've gathered"):format(mine, mine == 1 and "spot" or "spots"))
        Allow(self.make, mine > 0)
        local rows, people = {}, S.People()
        self.add:SetShown(offer ~= nil)
        self.no:SetShown(offer ~= nil)
        self.paste:SetShown(offer == nil)
        self.sync:SetShown(offer == nil and live.active == true)
        self.clear:SetShown(offer == nil and #people > 0)
        if offer then
            local new, had, names, full = S.Count(offer.by, offer.set)
            self.add.text:SetText(("Add %d %s"):format(new, new == 1 and "spot" or "spots"))
            Allow(self.add, new > 0)
            self.hint:SetText(("From %s: %d new, %d you already have%s%s."):format(offer.by, new, had,
                full > 0 and (", %d too many to keep"):format(full) or "", offer.bad > 0 and ", and some this version doesn't know" or ""))
            for name, t in pairs(names) do
                local node = Node(name)
                rows[#rows + 1] = { icon = N.Icon(node), title = N.Title(node), number = node.number, sub = N.Needs(node),
                    value = t[1] .. " new", below = t[2] > 0 and t[2] .. " you have" or nil, dim = t[1] == 0 }
            end
            table.sort(rows, function(a, b) return a.number < b.number end)
        else
            self.hint:SetText(sync and (GetTime() < sync.till and "Asking... %d answered so far, %d new spots." or "Last time %d answered, with %d new spots.")
                :format(sync.people, sync.new) or live.active and "New spots from guild and group come in by themselves."
                or "Share spots live, in this page's settings, swaps them with guild and group by itself.")
            for _, p in ipairs(people) do
                rows[#rows + 1] = { title = p.by, sub = ("%d %s"):format(p.count, p.count == 1 and "spot" or "spots"),
                    button = { "Remove", function()
                        W.Confirm(("Remove the %d spots %s shared?"):format(p.count, p.by), "Remove", function() S.Clear(p.by) end)
                    end } }
            end
        end
        self.list:SetData(rows, "Nobody has shared spots with you yet.")
    end
    w:SetScript("OnShow", function() w:Refresh() end)
    return w
end

function S.Open()
    if not M.db then return end
    win = win or MakeWindow()
    win:Show()
    win:Refresh()
    W.ApplySkin(win)
end

T.Command("gather", function(rest)
    if strtrim(rest or ""):lower() == "sync" then S.Sync() else S.Open() end
end, "/cf gather (share spots), /cf gather sync")
