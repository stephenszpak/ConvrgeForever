-- Journal & Discovery: what's known of every quest, and how each stands for this character.
--
-- The list (QuestData.lua) is Classic's, as far as WoW Forever still has those quests; names and what a
-- quest asks for are WoW Forever's. New quests, and people who stand somewhere else now, are learned from the
-- quest log and from the windows of NPCs, for the whole account (db.learnedQuests), while the module is on.
-- Everything here also works with no feature on; it starts to listen when somebody first asks.
--
-- Besides what Journal.lua lists (J.Quest, J.QuestState, J.QuestsIn, J.QuestsFor, J.OnQuests):
--   q.givers, q.enders       everybody who gives or takes it; q.giver and q.ender are the first of them
--   q.paths                  what has to be done first: any one of these lists, all of its quests
--   q.instead                quests of which only one can be done
--   q.zone                   a map, "i<instance map>", or 0 for the odd ones
--   needs[i]                 { kind = "kill" | "object" | "item" | "name" | "event", id, name, count, from = { "npc", "o<object>" } }
--   J.Who(key)               { id, object, name, places = { { map, x, y, c, n, w, r } } }; key: a creature's ID or "o<object ID>"
--   J.Log()                  [id] = { title, level, ready, failed, group, objectives = { { text, kind, done, have, count } } }
--   J.Progress(id, i)        have, count, done of what it asks for (nil: not known); i: which of needs
--   J.ObjectiveAt(id, i)    which line of the log that is, and the line
--   J.QuestsForItem(itemID)  ids that ask for it
--   J.QuestsGivenOn(map)     ids that can be taken on that map, whatever zone they count as
--   J.QuestZones()           every key of J.QuestsIn, in order of name; J.ZoneName(key)
--   J.QuestIDs(fn)           fn(id, name, zone) for all of them
--   J.QuestZone(id)          the key of J.QuestsIn it's under; J.QuestName(id), J.QuestDone(id)
--   J.Carriers(itemID)       keys of who carries it
--   J.QuestIsRow(id)         is it in the list or learned
--   J.IsGrey(level)          too low to give experience
--   J.DungeonQuests(map, name)  ids that send you into an instance, wherever they're from; name: only that wing (Best's name)
--   q.new                    new in WoW Forever: who gives it and its side are only known once seen (DungeonQuests.lua)

local _, CF = ...
local J = CF.Journal
local T = setmetatable({}, { __index = function(_, k) return CF.Map[k] end })      -- Map & Travel loads after us
local M = CF.modules.journal
local Plain, D = CF.Plain, CF.QuestData
local MAX_LEARNED = 1500
local IN = CF.DUNGEON_QUESTS
for zone, text in pairs(IN.NEW) do D.QUESTS[zone] = (D.QUESTS[zone] or "") .. text end

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Ask(t, name, ...)
    local fn = t and t[name]
    if type(fn) ~= "function" then return nil end
    return Plain((fn(...)))
end
local Check, checked
local function Learned()
    if type(M.db.learnedQuests) ~= "table" then M.db.learnedQuests = {} end
    if checked ~= M.db.learnedQuests then checked = M.db.learnedQuests; Check(checked) end
    return M.db.learnedQuests
end

---------------------------------------------------------------------------
-- The people
---------------------------------------------------------------------------
local function Code(s, i)       -- one character, base 90 from "#" without the backslash
    local c = s:byte(i)
    return (c > 92 and c - 1 or c) - 35
end
local function Two(s, i) return Code(s, i) * 90 + Code(s, i + 1) end

local people, continents = {}, {}
local function Continent(map)
    if continents[map] == nil then continents[map] = T.ToWorld(map, 0, 0) or false end
    return continents[map] or nil
end

local whoAt                     -- where the line of a key ("123", "o123") starts
local function WhoLine(key)
    if not whoAt then
        whoAt = {}
        for id, at in D.NPCS:gmatch("\n(%d+)~()[^\n]*") do whoAt[id] = at end
        for id, at in D.OBJECTS:gmatch("\n(%d+)~()[^\n]*") do whoAt["o" .. id] = at end
    end
    if whoAt[key] then return (key:sub(1, 1) == "o" and D.OBJECTS or D.NPCS):match("^([^~\n]*)~([^\n]*)", whoAt[key]) end
end
local function FirstMap(key)
    local _, places = WhoLine(key)
    return places and places ~= "" and D.MAPS[Code(places, 1) + 1] or nil
end

function J.Who(key)
    key = tostring(key)
    if people[key] ~= nil then return people[key] or nil end
    local id = key:match("%d+")
    local name, places = WhoLine(key)
    if not name then people[key] = false return end
    local who = { id = tonumber(id), object = key:sub(1, 1) == "o" or nil, name = name, places = {} }
    for i = 1, #places, 6 do
        local map = D.MAPS[Code(places, i) + 1]
        local p = { map = map, r = Code(places, i + 5) * 4 }
        if type(map) == "number" then
            p.c, p.n, p.w = Continent(map), Two(places, i + 1) * 5 - 20000, Two(places, i + 3) * 5 - 20000
            if p.c then p.x, p.y = T.ToMap(map, p.c, p.n, p.w) end
        end
        who.places[#who.places + 1] = p
    end
    people[key] = who
    return who
end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local zoneOf, lineAt            -- [id] = its zone and where its line starts
local function Index()
    if zoneOf then return end
    zoneOf, lineAt = {}, {}
    for zone, text in pairs(D.QUESTS) do
        for at, id in text:gmatch("()(%d+)~[^\n]*") do
            id = tonumber(id)
            zoneOf[id], lineAt[id] = zone, at
        end
    end
end
local function Line(id)
    Index()
    local zone = zoneOf[id]
    if zone then return D.QUESTS[zone]:match("[^\n]*", lineAt[id]) end
end

local function IDs(text)
    local out = {}
    for n in (text or ""):gmatch("%-?%d+") do out[#out + 1] = tonumber(n) end
    return out
end

local CLASS = { [1] = "WARRIOR", [2] = "PALADIN", [4] = "HUNTER", [8] = "ROGUE", [16] = "PRIEST", [64] = "SHAMAN", [128] = "MAGE", [256] = "WARLOCK", [1024] = "DRUID" }
J.RACES = { "Human", "Orc", "Dwarf", "Night Elf", "Undead", "Tauren", "Gnome", "Troll" }
local function Classes(mask)
    local set, left = {}, mask
    for bit = 10, 0, -1 do
        local v = 2 ^ bit
        if left >= v then left = left - v; if CLASS[v] then set[CLASS[v]] = true end end
    end
    return set
end
local function Races(mask)
    local set, left = {}, mask
    for id = 8, 1, -1 do
        local v = 2 ^ (id - 1)
        if left >= v then left = left - v; set[id] = true end
    end
    return set
end

local carriers
local function Carriers(item)
    if not carriers then
        carriers = {}
        for id, who in D.ITEMS:gmatch("\n(%d+)~([^\n]*)") do carriers[tonumber(id)] = who end
    end
    local out = {}
    for key in (carriers[item] or ""):gmatch("[^,]+") do out[#out + 1] = key end
    return out
end

J.Carriers = Carriers

-- Items are called what the client calls them. One it hasn't looked up yet gets its name on a later call.
local function ItemName(id)
    local name = Text(C_Item.GetItemNameByID(id))
    if not name and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    return name
end
local function FillNames(q)
    for _, need in ipairs(q.needs) do
        if need.kind == "item" and not need.name then need.name = ItemName(need.id) end
    end
    if q.startItem and not q.giver.name then q.giver.name = ItemName(q.startItem) end
end

local KINDS = { k = "kill", o = "object", i = "item", t = "name", e = "event" }
local function Needs(text)
    local out = {}
    for part in (text or ""):gmatch("[^,]+") do
        local what, label = part:match("^([^=]*)=?(.*)$")
        local kind, id, count = what:match("^(%a)(%d*):?(%d*)$")
        -- A label can hold a comma itself: then this is the rest of it.
        if not kind or not KINDS[kind] or (id == "" and label == "" and kind ~= "e") then
            if #out > 0 then out[#out].name = (out[#out].name or "") .. "," .. part end
        else
            local need = { kind = KINDS[kind], id = tonumber(id), count = tonumber(count) or 1, name = label ~= "" and label or nil }
            if kind == "k" or kind == "o" then
                need.from = { (kind == "o" and "o" or "") .. id }
                need.name = need.name or (J.Who(need.from[1]) or {}).name
            elseif kind == "i" then
                need.from = Carriers(need.id)
            end
            out[#out + 1] = need
        end
    end
    return out
end

local function Person(key)
    local who = J.Who(key)
    local p = who and who.places[1] or {}
    return { name = who and who.name, npc = who and not who.object and who.id or nil, object = who and who.object and who.id or nil, map = p.map, x = p.x, y = p.y, key = key }
end
local function People(text)
    local out = {}
    for key in (text or ""):gmatch("[^,]+") do out[#out + 1] = Person(key) end
    return out
end

local cache, afterOf = {}, nil

local function Afters()
    if afterOf then return end
    afterOf = {}
    local function Add(from, to)
        local list = afterOf[from] or {}
        afterOf[from] = list
        for _, id in ipairs(list) do if id == to then return end end
        list[#list + 1] = to
    end
    J.QuestIDs(function(id, _, _, line)
        local rest = line and line:match("^[^~]*~[^~]*~[^~]*~[^~]*~[^~]*~[^~]*~[^~]*~(.*)$")
        if rest then
            for n in (rest:match("%f[%w]p([%d%+%-,]+)") or ""):gmatch("%d+") do Add(tonumber(n), id) end
            local n = rest:match("%f[%w]n(%d+)")
            if n then Add(id, tonumber(n)) end
        end
    end)
    for id, l in pairs(Learned()) do if l.before then Add(l.before, id) end end
    for _, list in pairs(afterOf) do table.sort(list) end
end

local function Parse(id, line)
    local f = { strsplit("~", line) }
    local q = { id = id, name = f[2], level = tonumber(f[3]), need = tonumber(f[4]), zone = zoneOf[id], givers = People(f[5]),
        needs = Needs(f[7]), before = {}, paths = {}, rewards = {}, classic = true, confirmed = true }
    q.enders = f[6] == "=" and q.givers or People(f[6])
    if q.level == 0 then q.level = nil end
    if q.need == 0 then q.need = nil end
    for word in (f[8] or ""):gmatch("%S+") do
        local k, v = word:sub(1, 1), word:sub(2)
        if k == "A" or k == "H" then q.side = k
        elseif k == "m" then q.races = Races(tonumber(v))
        elseif k == "c" then q.classes = Classes(tonumber(v))
        elseif k == "g" then q.group = true
        elseif k == "d" then q.dungeon = true
        elseif k == "j" then q.raid = true
        elseif k == "v" then q.pvp = true
        elseif k == "r" then q.repeatable = true
        elseif k == "s" then local a, b = v:match("(%d+):(%d+)"); q.skill = { tonumber(a), tonumber(b) }
        elseif k == "f" then local a, b = v:match("(%d+):(%d+)"); q.faction = { tonumber(a), tonumber(b) }
        elseif k == "b" then q.leads = tonumber(v)
        elseif k == "x" then q.instead = IDs(v)
        elseif k == "e" then q.event = true
        elseif k == "u" then q.sometimes = true
        elseif k == "i" then q.startItem = tonumber(v)
        elseif k == "w" then q.rewards = IDs(v)
        elseif k == "y" then q.changed = true
        elseif k == "z" then q.confirmed = nil
        elseif k == "N" then q.new, q.classic = true, nil
        elseif k == "p" then
            local seen = {}
            for path in v:gmatch("[^,]+") do
                local all = IDs((path:gsub("%+", " ")))
                q.paths[#q.paths + 1] = all
                for _, n in ipairs(all) do
                    n = math.abs(n)
                    if not seen[n] then seen[n] = true; q.before[#q.before + 1] = n end
                end
            end
        end
    end
    if type(q.zone) == "string" then q.dungeon = q.dungeon or not q.raid and not q.pvp or nil end
    q.giver = q.givers[1] or q.startItem and { item = q.startItem } or nil
    q.ender = q.enders[1]
    if q.new and not q.ender then
        local name, where = IN.WHO:match("%f[%d]" .. id .. "~([^~\n]*)~([^\n]*)")
        q.ender = name and { name = name, where = where ~= "" and where or nil } or nil
    end
    return q
end

-- What was seen while playing goes over what Classic says.
local function Seen(l)
    return l and { name = l.name, npc = l.npc, object = l.object, map = l.map, x = l.x, y = l.y, seen = true,
        key = l.object and "o" .. l.object or l.npc and tostring(l.npc) } or nil
end
local function Merge(q, l)
    local giver, ender = Seen(l.giver), Seen(l.ender)
    if giver then q.giver = giver; q.givers = { giver } end
    if ender then q.ender = ender; q.enders = { ender } end
    if q.new then
        q.level, q.need, q.group, q.repeatable = l.level or q.level, l.need or q.need, l.group, l.again
        if not q.side and l.side then q.side, q.sideSeen = l.side, true end
        if l.rewards and #l.rewards > 0 then q.rewards = l.rewards end
    end
end

function J.Quest(id)
    id = tonumber(id)
    if not id then return end
    local q = cache[id]
    if q == nil then
        local line, l = Line(id), Learned()[id]
        if line then
            q = Parse(id, line)
            if l then Merge(q, l) end
        elseif l then
            q = { id = id, name = l.name, level = l.level, need = l.need, side = l.side, zone = l.zone or 0, learned = true, group = l.group,
                dungeon = l.dungeon, raid = l.raid, repeatable = l.again, givers = {}, enders = {}, needs = {}, rewards = l.rewards or {}, before = { l.before }, paths = {} }
            Merge(q, l)
            for i, o in ipairs(l.needs or {}) do q.needs[i] = { kind = o.kind or "name", name = o.name, count = o.count or 1 } end
        else
            q = false
        end
        if q then
            Afters()
            q.after = afterOf[id] or {}
        end
        cache[id] = q
    end
    if q then FillNames(q) end
    return q or nil
end
function J.QuestZone(id) Index(); return zoneOf[id] or (Learned()[id] or {}).zone or 0 end
function J.QuestIsRow(id) Index(); return (zoneOf[id] or Learned()[id]) and true or false end

-- fn(id, name, zone, line): line only for the ones in the list.
function J.QuestIDs(fn)
    for zone, text in pairs(D.QUESTS) do
        for line, id, name in text:gmatch("((%d+)~([^~\n]*)[^\n]*)") do fn(tonumber(id), name, zone, line) end
    end
    Index()
    for id, l in pairs(Learned()) do if not zoneOf[id] then fn(id, l.name, l.zone or 0) end end
end

local inZone = {}
function J.QuestsIn(map)
    if not inZone[map] then
        local out, text = {}, D.QUESTS[map]
        for id in (text or ""):gmatch("(%d+)~[^\n]*") do out[#out + 1] = tonumber(id) end
        Index()
        for id, l in pairs(Learned()) do if not zoneOf[id] and (l.zone or 0) == map then out[#out + 1] = id end end
        table.sort(out)
        inZone[map] = out
    end
    return inZone[map]
end

function J.DungeonQuests(map, name)
    local out, seen, elsewhere = {}, {}, {}
    local function Add(id) if not seen[id] then seen[id] = true; out[#out + 1] = id end end
    for _, p in ipairs(CF.Best.Places()) do
        if p.map == map then
            for id in (IN.IN[p.name] or ""):gmatch("%d+") do
                if not name or p.name == name then Add(tonumber(id)) else elsewhere[tonumber(id)] = true end
            end
        end
    end
    -- What's filed under the instance and not known to be about another wing.
    for _, id in ipairs(J.QuestsIn("i" .. map)) do if not elsewhere[id] then Add(id) end end
    for id, l in pairs(Learned()) do if l.inside == map and not elsewhere[id] then Add(id) end end
    table.sort(out)
    return out
end

function J.ZoneName(key)
    if type(key) == "number" and key > 0 then return T.MapName(key) or "Map " .. key end
    local instance = type(key) == "string" and tonumber(key:match("^i(%d+)$"))
    if not instance then return "Elsewhere" end
    local name = GetRealZoneText and Text(GetRealZoneText(instance))
    for _, i in ipairs(not name and CF.Best and CF.Best.Places and CF.Best.Places() or {}) do if i.map == instance then return i.name end end
    return name or "Dungeon " .. instance
end
function J.QuestZones()
    local out, seen = {}, {}
    local function Add(key) if not seen[key] then seen[key] = true; out[#out + 1] = key end end
    for key in pairs(D.QUESTS) do Add(key) end
    for id, l in pairs(Learned()) do if not zoneOf or not zoneOf[id] then Add(l.zone or 0) end end
    local names = {}
    for _, key in ipairs(out) do names[key] = J.ZoneName(key) end
    table.sort(out, function(a, b)
        local x, y = type(a) == "string" and 1 or a == 0 and 2 or 0, type(b) == "string" and 1 or b == 0 and 2 or 0
        if x ~= y then return x < y end
        if names[a] ~= names[b] then return names[a] < names[b] end
        return tostring(a) < tostring(b)
    end)
    return out
end

---------------------------------------------------------------------------
-- Who has what to do with quests
---------------------------------------------------------------------------
local byWho, byItem, givenOn
local function Links()
    if byWho then return end
    byWho, byItem, givenOn = {}, {}, {}
    local function Row(key)
        local row = byWho[key]
        if not row then row = { gives = {}, takes = {}, wanted = {} }; byWho[key] = row end
        return row
    end
    local function Put(list, id) if list[#list] ~= id then list[#list + 1] = id end end
    local function On(map, id)
        if type(map) ~= "number" then return end
        givenOn[map] = givenOn[map] or {}
        givenOn[map][id] = true
    end
    local learned = Learned()
    J.QuestIDs(function(id, _, _, line)
        local l = learned[id]
        if line then
            local givers, enders, asks = line:match("^[^~]*~[^~]*~[^~]*~[^~]*~([^~]*)~?([^~]*)~?([^~]*)")
            if enders == "=" then enders = givers end
            if not (l and l.giver) then
                for key in (givers or ""):gmatch("[^,]+") do
                    Put(Row(key).gives, id)
                    On(FirstMap(key), id)
                end
            end
            if not (l and l.ender) then for key in (enders or ""):gmatch("[^,]+") do Put(Row(key).takes, id) end end
            for kind, n in ("," .. (asks or "")):gmatch(",([koi])(%d+)") do
                if kind == "i" then
                    n = tonumber(n)
                    byItem[n] = byItem[n] or {}
                    Put(byItem[n], id)
                    for _, key in ipairs(Carriers(n)) do Put(Row(key).wanted, id) end
                else
                    Put(Row((kind == "o" and "o" or "") .. n).wanted, id)
                end
            end
        end
        if l then
            for _, side in ipairs({ "giver", "ender" }) do
                local s = l[side]
                local key = s and (s.object and "o" .. s.object or s.npc and tostring(s.npc))
                if key then Put(side == "giver" and Row(key).gives or Row(key).takes, id) end
                if s and side == "giver" then On(s.map, id) end
            end
        end
    end)
end

local NONE = { gives = {}, takes = {}, wanted = {} }
function J.QuestsFor(key) Links(); return byWho[tostring(key)] or NONE end
function J.QuestsForItem(item) Links(); return byItem[item] or {} end
function J.QuestsGivenOn(map)
    Links()
    local out = {}
    for id in pairs(givenOn[map] or {}) do out[#out + 1] = id end
    table.sort(out)
    return out
end

---------------------------------------------------------------------------
-- The quest log
---------------------------------------------------------------------------
local log, listeners, listening = {}, {}, false
local waiting, told

local function Tell()
    told, waiting = GetTime(), nil
    for _, fn in ipairs(listeners) do CF.Try("quests changed", fn) end
end
local function Changed()
    if waiting then return end
    waiting = true
    C_Timer.After(math.max(0.1, 0.5 - (GetTime() - (told or 0))), Tell)
end

local function ReadLog()
    local new, same = {}, true
    for i = 1, Num((C_QuestLog.GetNumQuestLogEntries())) or 0 do
        local info = C_QuestLog.GetInfo(i)
        local id = info and not Plain(info.isHeader) and not Plain(info.isHidden) and Num(info.questID)
        if id and id > 0 then
            local e = { title = Text(info.title), level = Num(info.level), group = Num(info.suggestedGroup), objectives = {},
                ready = Ask(C_QuestLog, "ReadyForTurnIn", id) or Ask(C_QuestLog, "IsComplete", id) or false, failed = Ask(C_QuestLog, "IsFailed", id) or false }
            local sum = { tostring(e.ready), tostring(e.failed) }
            for n, o in ipairs(Ask(C_QuestLog, "GetQuestObjectives", id) or {}) do
                e.objectives[n] = { text = Text(o.text), kind = Text(o.type), done = Plain(o.finished) or false, have = Num(o.numFulfilled), count = Num(o.numRequired) }
                sum[#sum + 1] = (e.objectives[n].text or "") .. (e.objectives[n].have or "") .. tostring(e.objectives[n].done)
            end
            e.sum = table.concat(sum, "|")
            new[id] = e
            if not log[id] or log[id].sum ~= e.sum then same = false end
        end
    end
    for id in pairs(log) do if not new[id] then same = false end end
    log = new
    if not same then Changed() end
    return not same
end

local reading
local function ReadSoon()
    if reading then return end
    reading = true
    C_Timer.After(0.3, function() reading = nil; CF.Try("quest log", ReadLog) end)
end

local function Listen()
    if listening then return end
    listening = true
    for _, event in ipairs({ "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "PLAYER_ENTERING_WORLD" }) do CF.On(event, ReadSoon) end
    for _, event in ipairs({ "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "UPDATE_FACTION" }) do CF.On(event, Changed) end
    ReadLog()
end

function J.OnQuests(fn) Listen(); listeners[#listeners + 1] = fn end
function J.Log() Listen(); return log end

-- Which line of the log is one of the things a quest asks for: by name, else by place when there are as many.
function J.ObjectiveAt(id, i)
    local e = J.Log()[id]
    local q = e and J.Quest(id)
    if not q or not q.needs[i] then return end
    local name = q.needs[i].name
    for n, line in ipairs(e.objectives) do
        if name and line.text and line.text:lower():find(name:lower(), 1, true) then return n, line end
    end
    if #e.objectives == #q.needs then return i, e.objectives[i] end
end
function J.Progress(id, i)
    local _, o = J.ObjectiveAt(id, i)
    if o then return o.have or (o.done and 1 or 0), o.count or J.Quest(id).needs[i].count, o.done end
end

---------------------------------------------------------------------------
-- How a quest stands
---------------------------------------------------------------------------
local function Done(id) return Ask(C_QuestLog, "IsQuestFlaggedCompleted", id) == true end
J.QuestDone = Done

function J.QuestName(id)
    local line = Line(id)
    local l = Learned()[id]
    return line and line:match("^%d+~([^~]*)") or l and l.name or Text(Ask(C_QuestLog, "GetTitleForQuestID", id)) or "Quest " .. id
end

local function PathDone(path)
    for _, id in ipairs(path) do
        if id < 0 then if not log[-id] then return false, -id end
        elseif not Done(id) then return false, id end
    end
    return true
end

function J.QuestState(id)
    Listen()
    local q = J.Quest(id)
    local e = log[id]
    if e then return e.ready and "ready" or "active" end
    if Done(id) and not (q and q.repeatable) then return "done" end
    if not q then return "later", "No data available" end
    local faction = Plain(UnitFactionGroup("player"))
    if q.side and faction and faction:sub(1, 1) ~= q.side then
        if q.learned or q.sideSeen then return "later", ("Only seen by the %s so far"):format(q.side == "A" and "Alliance" or "Horde") end
        return "never", ("%s only"):format(q.side == "A" and "Alliance" or "Horde")
    end
    local class = select(2, UnitClass("player"))
    if q.classes and not q.classes[class] then return "never", "For another class" end
    if q.races and not q.races[Num((select(3, UnitRace("player")))) or 0] then return "never", "For other races" end
    for _, other in ipairs(q.instead or {}) do
        if Done(other) then return "never", ("You completed %s instead"):format(J.QuestName(other)) end
        if log[other] then return "later", ("You're on %s instead"):format(J.QuestName(other)) end
    end
    if q.leads and (Done(q.leads) or log[q.leads]) then return "never", ("Only leads to %s, which you already have"):format(J.QuestName(q.leads)) end
    if q.need and (Num(UnitLevel("player")) or 0) < q.need then return "later", ("Requires level %d"):format(q.need), q.need end
    if q.new and not q.giver then return "later", "New in WoW Forever. Its quest giver isn't known yet" end
    if #q.paths > 0 then
        local ok, missing
        for _, path in ipairs(q.paths) do
            local fine, first = PathDone(path)
            ok = ok or fine
            missing = missing or first
        end
        if not ok then return "later", ("Requires %s"):format(J.QuestName(missing)) end
    end
    if q.skill then
        local have = T.Skill(q.skill[1])
        if not have or have < q.skill[2] then return "later", ("Requires your profession at %d"):format(q.skill[2]) end
    end
    if q.faction then
        local d = Ask(C_Reputation, "GetFactionDataByID", q.faction[1])
        if not d or (Num(d.currentStanding) or -1) < q.faction[2] then
            return "later", ("Requires a higher standing with %s"):format(d and Text(d.name) or "a faction")
        end
    end
    if q.event then return "later", "Only available during an event" end
    if q.startItem and #q.givers == 0 and (Num(C_Item.GetItemCount(q.startItem)) or 0) == 0 then return "later", "Started "
        .. "by an item" end
    if q.sometimes then return "later", "Not always available" end
    return "open"
end

function J.IsGrey(level)
    local mine, range = Num(UnitLevel("player")) or 60, UnitQuestTrivialLevelRange and Num(UnitQuestTrivialLevelRange("player"))
    return level and range and mine - level > range or false
end

---------------------------------------------------------------------------
-- Learning: quests that aren't in the list, and people who stand elsewhere
---------------------------------------------------------------------------
local function Whole(v, most) return type(v) == "number" and v >= 1 and v <= most and v % 1 == 0 and v or nil end
local function Name(v) return type(v) == "string" and v ~= "" and #v <= 120 and not v:find("[|\n~]") and v or nil end
local function CleanPerson(p)
    if type(p) ~= "table" then return nil end
    local out = { name = Name(p.name), npc = Whole(p.npc, 1e7), object = Whole(p.object, 1e7) }
    if type(p.x) == "number" and type(p.y) == "number" and p.x >= 0 and p.x <= 1 and p.y >= 0 and p.y <= 1 then out.map, out.x, out.y = Whole(p.map, 1e6), p.x, p.y end
    if type(p.map) == "string" and p.map:match("^i%d+$") then out.map = p.map end
    return (out.npc or out.object) and out or nil
end

-- What's saved can come from an older version or a file somebody changed.
function Check(list)
    local order = {}
    for id, l in pairs(list) do
        if not Whole(id, 1e6) or type(l) ~= "table" or not Name(l.name) then
            list[id] = nil
        else
            l.level, l.need, l.before = Whole(l.level, 100), Whole(l.need, 100), Whole(l.before, 1e6)
            l.side = (l.side == "A" or l.side == "H") and l.side or nil
            l.giver, l.ender = CleanPerson(l.giver), CleanPerson(l.ender)
            l.seen = type(l.seen) == "number" and l.seen or 0
            if not (Whole(l.zone, 1e6) or type(l.zone) == "string" and l.zone:match("^i%d+$")) then l.zone = nil end
            l.inside = Whole(l.inside, 1e6)
            local needs = {}
            for i, o in ipairs(type(l.needs) == "table" and l.needs or {}) do
                if i > 12 then break end
                if type(o) == "table" and Name(o.name) then needs[#needs + 1] = { name = o.name, count = Whole(o.count, 1e5) or 1, kind = Name(o.kind) } end
            end
            l.needs = needs
            local rewards = {}
            for _, item in ipairs(type(l.rewards) == "table" and l.rewards or {}) do if Whole(item, 1e7) and #rewards < 12 then rewards[#rewards + 1] = item end end
            l.rewards = rewards
            order[#order + 1] = id
        end
    end
    if #order > MAX_LEARNED then
        table.sort(order, function(a, b) if list[a].seen ~= list[b].seen then return list[a].seen > list[b].seen end return a > b end)
        for i = MAX_LEARNED + 1, #order do list[order[i]] = nil end
    end
end

local function Forget()         -- worked out again with what's new
    byWho, byItem, givenOn, afterOf = nil, nil, nil, nil
    wipe(inZone)
    wipe(cache)
    Changed()
end

local function Here()
    local map, x, y = T.Where()
    if map and x then return map, math.floor(x * 1000 + 0.5) / 1000, math.floor(y * 1000 + 0.5) / 1000 end
    local _, kind, _, _, _, _, _, instance = GetInstanceInfo()
    if Plain(kind) and kind ~= "none" and Num(instance) then return "i" .. instance end
end

-- Whoever's window is open: { npc or object, name, map, x, y }, nil for a player who shares a quest.
local function Talking()
    for _, unit in ipairs({ "questnpc", "npc" }) do
        local guid = Text(UnitGUID(unit))
        if guid then
            if Plain(UnitIsPlayer(unit)) then return nil, true end
            local kind, _, _, _, _, id = strsplit("-", guid)
            id = tonumber(id)
            if id and (kind == "Creature" or kind == "Vehicle" or kind == "GameObject") then
                local p = { name = Text((UnitName(unit))) }
                p[kind == "GameObject" and "object" or "npc"] = id
                p.map, p.x, p.y = Here()
                return p
            end
        end
    end
end

-- Is this person where the list says already?
local function KnownPerson(people, p)
    for _, k in ipairs(people or {}) do
        if (p.npc and k.npc == p.npc) or (p.object and k.object == p.object) then
            if type(p.map) ~= "number" then return true end
            if k.map ~= p.map or not k.x then return false end
            local c, n, w = T.ToWorld(p.map, p.x, p.y)
            local c2, n2, w2 = T.ToWorld(k.map, k.x, k.y)
            return c and c == c2 and (n - n2) ^ 2 + (w - w2) ^ 2 < 150 ^ 2 or false
        end
    end
    return false
end

local function Entry(id, title)
    local list = Learned()
    local l = list[id]
    if not l then
        title = Name(title) or Name(Text(Ask(C_QuestLog, "GetTitleForQuestID", id)))
        if not title then return end
        l = { name = title, needs = {}, rewards = {} }
        list[id] = l
    end
    l.seen = GetServerTime()
    return l
end

-- Little is known of it before it's been seen: not in the list, or there as new in WoW Forever.
local function Fresh(id)
    Index()
    return not zoneOf[id] or Line(id):find(" N$") ~= nil
end
-- The instance whose name a quest stands under in the log.
local function HeaderPlace(id)
    local header
    for i = 1, Num((C_QuestLog.GetNumQuestLogEntries())) or 0 do
        local info = C_QuestLog.GetInfo(i)
        if info and Plain(info.isHeader) then header = Text(info.title)
        elseif info and header and Num(info.questID) == id then
            for _, p in ipairs(CF.Best.Places()) do if header == p.name or header == J.ZoneName("i" .. p.map) then return p.map end end
            return
        end
    end
end

local turned            -- the quest just handed in: { id, npc, at, had = { quests offered before } }
local function Offered(id, title, p, level)
    if not id or id <= 0 then return end
    Index()
    local new = Fresh(id)
    if not new and (not p or KnownPerson((J.Quest(id) or {}).givers, p)) then return end
    local had = Learned()[id]
    local l = Entry(id, title)
    if not l then return end
    if p then l.giver = p end
    if new then
        l.level = level or l.level
        local mine, side = Num(UnitLevel("player")), (Text((UnitFactionGroup("player"))) or ""):sub(1, 1)
        if mine then l.need = math.min(l.need or mine, mine) end
        if not had then l.side = (side == "A" or side == "H") and side or nil elseif l.side and l.side ~= side then l.side = nil end
        l.zone = l.zone or p and p.map or nil
        if turned and not had and p and p.npc == turned.npc and GetTime() - turned.at < 10 and not turned.had[id] and turned.id ~= id then l.before = turned.id end
    end
    Forget()
end
local function Taken(id, title, p)
    if not id or id <= 0 or not p then return end
    Index()
    if zoneOf[id] and KnownPerson((J.Quest(id) or {}).enders, p) then return end
    local l = Entry(id, title)
    if l and not (l.ender and l.ender.npc == p.npc and l.ender.object == p.object) then l.ender = p; Forget() end
end

local offeredNow = {}
local function OnList(quests, handIns)
    local p = Talking()
    if not p then return end
    wipe(offeredNow)
    for _, q in ipairs(quests) do offeredNow[q.id] = true end
    for _, q in ipairs(quests) do Offered(q.id, q.title, p, q.level) end
    for _, q in ipairs(handIns) do if q.done then Taken(q.id, q.title, p) end end
end

local function Rewards()
    local out = {}
    for _, kind in ipairs({ "reward", "choice" }) do
        for i = 1, Ask(_G, kind == "reward" and "GetNumQuestRewards" or "GetNumQuestChoices") or 0 do
            local link = Text(Ask(_G, "GetQuestItemLink", kind, i))
            local item = link and tonumber(link:match("item:(%d+)"))
            if item then out[#out + 1] = item end
        end
    end
    return out
end

local EVENTS = {
    GOSSIP_SHOW = function()
        local new, active = {}, {}
        for _, q in ipairs(Ask(C_GossipInfo, "GetAvailableQuests") or {}) do new[#new + 1] = { id = Num(q.questID), title = Text(q.title), level = Whole(Num(q.questLevel), 100) } end
        for _, q in ipairs(Ask(C_GossipInfo, "GetActiveQuests") or {}) do active[#active + 1] = { id = Num(q.questID), title = Text(q.title), done = Plain(q.isComplete) } end
        OnList(new, active)
    end,
    QUEST_GREETING = function()
        local new, active = {}, {}
        for i = 1, Ask(_G, "GetNumAvailableQuests") or 0 do
            local id = GetAvailableQuestInfo and Num((select(5, GetAvailableQuestInfo(i))))
            if id then new[#new + 1] = { id = id, title = Text(Ask(_G, "GetAvailableTitle", i)) } end
        end
        for i = 1, Ask(_G, "GetNumActiveQuests") or 0 do
            local id = Num(Ask(_G, "GetActiveQuestID", i))
            local title, done
            if GetActiveTitle then title, done = GetActiveTitle(i) end
            if id then active[#active + 1] = { id = id, title = Text(title), done = Plain(done) } end
        end
        OnList(new, active)
    end,
    QUEST_DETAIL = function(item)
        local id, title = Num(Ask(_G, "GetQuestID")), Text(Ask(_G, "GetTitleText"))
        local p, shared = Talking()
        if (Num(item) or 0) > 0 or shared then p = nil end
        Offered(id, title, p)
        local l = id and Learned()[id]
        if l and Fresh(id) then
            local got = Rewards()
            if #got > 0 then l.rewards = got end
        end
    end,
    QUEST_PROGRESS = function() Taken(Num(Ask(_G, "GetQuestID")), Text(Ask(_G, "GetTitleText")), (Talking())) end,
    QUEST_COMPLETE = function() Taken(Num(Ask(_G, "GetQuestID")), Text(Ask(_G, "GetTitleText")), (Talking())) end,
    QUEST_ACCEPTED = function(id)
        id = Num(id)
        if not id then return end
        C_Timer.After(1, function()
            Index()
            if not Fresh(id) or not M.running then return end
            ReadLog()
            local e = log[id]
            if not e then return end
            local l = Entry(id, e.title)
            if not l then return end
            l.level, l.group = Whole(e.level, 100) or l.level, (e.group or 0) > 1 or nil
            local tag = Ask(C_QuestLog, "GetQuestTagInfo", id)
            tag = tag and Num(tag.tagID)
            l.dungeon, l.raid, l.group = tag == 81 or nil, tag == 62 or nil, l.group or tag == 1 or nil
            l.inside = HeaderPlace(id) or l.inside
            l.again = Ask(C_QuestLog, "IsRepeatableQuest", id) or nil
            if #e.objectives > 0 then
                l.needs = {}
                for i, o in ipairs(e.objectives) do
                    -- The label without its count: "Boar slain: 0/8" and "0/8 Boar slain" both come up.
                    local label = o.text and strtrim((o.text:gsub("%s*:?%s*%d+%s*/%s*%d+%s*", " ")))
                    if i <= 12 and Name(label) then l.needs[#l.needs + 1] = { name = label, count = o.count, kind = o.kind == "item" and "item" or nil } end
                end
            end
            Forget()
        end)
    end,
    QUEST_TURNED_IN = function(id)
        id = Num(id)
        if not id then return end
        local p = Talking()
        local had = {}
        for other in pairs(offeredNow) do had[other] = true end
        turned = { id = id, npc = p and p.npc, at = GetTime(), had = had }
        M.char.questDates = M.char.questDates or {}
        M.char.questDates[id] = GetServerTime()
    end,
}
for event, fn in pairs(EVENTS) do CF.On(event, function(...) if M.running then fn(...) end end) end
