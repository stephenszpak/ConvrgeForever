-- Journal: every dungeon and raid of WoW Forever, their bosses, and how often you've killed them. The window is
-- DungeonWindow.lua, tooltips DungeonTips.lua. Names, levels, the order of the bosses and the loot are Best's
-- (X.Places, X.Sources), entrances Map & Travel's (T.Places); the rest is DungeonData.lua. Works with no feature on.
--
--   J.Instances()           in order of level, raids last; don't change what you get:
--                           { key, name, map (instance map), raid, size, min, max, wing, first (wings after it share its map),
--                             bosses = { { name, npc, encounter }, ... }, entrance = { map, x, y, learned } or nil,
--                             zone (the map it's on), entry (lowest level to go in), days (how long a raid lasts),
--                             reps = { { name, standing, from = { { name, map, x, y }, ... } }, ... },
--                             needs = { { kind = "item"|"quest", id, name, how }, ... }, place (Best's) }
--                           npc is nil until known: new bosses' are learned from the first kill
--   J.Instance(key)         one of them, by its key
--   J.InstancesAt(map)      all with that instance map (the wings of Scarlet Monastery share one)
--   J.FindInstance(text)    the one a name means best, or nil
--   J.Boss(what)            boss, instance: by name, encounter ID or "npc:<ID>"
--   J.Kills(name)           how often this character and this account have killed it (an encounter ID works too)
--   J.AddKill(id, name)     counts one: the feature bossKills calls it
--   J.Cleared(instance)     its last boss is dead by your hand; and how many of its bosses are
--   J.Lockouts(instance)    { { name, ends, done, bosses, mine }, ... }: which characters are saved to it
--   J.Art(instance)         the loading screen of the place, for W.Art
--   J.Face(boss)            the display ID of what a boss looks like, or nil: Classic's are known, the others learned from
--                           seeing them (db.looks[name]) while the journal or the run panel is on: J.LookAtBosses(key, on)
--   J.QuestCount(instance)  how many of its quests you've done, and how many there are for you
--   J.WarmLoot(fn)          works out who drops what, a little at a time out of combat, then fn()
--   J.Loot(instance)        nil before that, else { [boss name] = { { id, chance, about, classic, seen }, ... }, ... },
--                           "" being anybody in there; what isn't on the list of bosses is there by its own name
--
-- Saved: db.kills[encounter ID][charKey] = n; db.fights[encounter ID] = name, for ones our list lacks;
-- db.bossNPC[encounter ID] = NPC ID; db.entrances[instance map] = { map, x, y }

local _, CF = ...
local J, X, Plain, D = CF.Journal, CF.Best, CF.Plain, CF.DUNGEONS
local M = CF.modules.journal

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Saved(key) M.db[key] = M.db[key] or {}; return M.db[key] end

-- Who the loot data and the game's nameplates name another way than the list of encounters does.
local SAME = {
    ["emperor vek'nilash"] = "twin emperors", ["emperor vek'lor"] = "twin emperors", 
    ["lord kri"] = "silithid royalty", ["vem"] = "silithid royalty", ["princess yauj"] = "silithid royalty",
    ["grand crusader dathrohan"] = "balnazzar", ["gyth"] = "warchief rend blackhand", ["scarlet commander mograine"] = "high inquisitor whitemane",
    ["sneed's shredder"] = "sneed", ["baelog"] = "the lost dwarves", ["eric \"the swift\""] = "the lost dwarves", ["olaf"] = "the lost dwarves",
    ["kirtonos the herald"] = "kirtonos", ["jarien"] = "jarien and sothos", ["sothos"] = "jarien and sothos",
    ["overlord mugg"] = "overseer mugg", ["war handler ashka"] = "handler ashka", ["kathris"] = "kathris the haunted",
    ["sylvestris dusksong"] = "sylvestris and stormwraith", ["bandalar"] = "bandalar, summit guardian", ["highlord mograine"] = "the four horsemen",
    ["thane korth'azz"] = "the four horsemen", ["lady blaumeux"] = "the four horsemen", ["sir zeliek"] = "the four horsemen",
    ["ras frostwhisper"] = "ras frostwhisperer", ["chest of the seven"] = "the seven", ["cache of the firelord"] = "majordomo executus",
    ["four horsemen chest"] = "the four horsemen", ["arena spoils"] = "theldren", ["anub'shiah"] = "ring of law", ["eviscerator"] = "ring of law",
    ["gorosh the dervish"] = "ring of law", ["grizzle"] = "ring of law", ["hedrum the creeper"] = "ring of law", ["ok'thor the breaker"] = "ring of law",
    ["ravus"] = "torment of the sayaad", ["darlissa"] = "torment of the sayaad", ["elder minderel"] = "the restoration of ala'ro",
    ["anara chillwind"] = "priestess of the eclipse", ["lady starsong"] = "council of thorns", ["mave whisperwind"] = "council of thorns",
}

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local list, byKey, byMap, bosses
local NEED = { i = "item", q = "quest" }
local STANDINGS = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }

local function Reps(text)
    local out = {}
    for n, standing in (text or ""):gmatch("(%d+):(%d+)") do
        local p = { strsplit("~", D.FACTIONS[tonumber(n)] or "") }
        local r = { name = p[1], standing = _G["FACTION_STANDING_LABEL" .. (standing + 1)] or STANDINGS[standing + 1], from = {} }
        for i = 2, #p, 4 do
            r.from[#r.from + 1] = { name = p[i], map = tonumber(p[i + 1]), x = p[i + 2] and tonumber(p[i + 2]) / 1000, y = p[i + 3] and tonumber(p[i + 3]) / 1000 }
        end
        out[#out + 1] = r
    end
    return out
end
local function Needs(text)
    local out = {}
    for kind, id, how in (text or ""):gmatch("(%a)(%d+):(%a+)") do
        out[#out + 1] = { kind = NEED[kind], id = tonumber(id), how = how, name = D.NAMES[tonumber(id)] }
    end
    return out
end

-- Map & Travel calls some entrances something else.
local DOOR = { ["Temple of Ahn'Qiraj"] = "Ahn'Qiraj Temple", ["Lower Blackrock Spire"] = "Blackrock Spire", ["Upper Blackrock Spire"] = "Blackrock Spire",
    ["Stormwind Stockades"] = "Stormwind Stockade", ["Stratholme (Service Gate)"] = "Stratholme (service entrance)" }
local function Entrance(i)
    if i.door == nil and CF.Map and CF.Map.Places then
        i.door = false
        local name = DOOR[i.name] or i.name:gsub(" %- .+$", ""):gsub(" %(.+%)$", "")
        for _, r in ipairs(CF.Map.Places.Find((name:gsub("%(.+%)", ""))) or {}) do
            local row = r.row
            if row.kind == "dungeon" and row.name == name then i.door = { map = row.map, x = row.x, y = row.y } break end
        end
    end
    if i.door then return i.door end
    local e = M.db and M.db.entrances and M.db.entrances[i.map]
    if type(e) == "table" and type(e[1]) == "number" and type(e[2]) == "number" and type(e[3]) == "number" then
        return { map = e[1], x = e[2], y = e[3], learned = true }
    end
end

-- Raids of WoW Classic the journal leaves out, by instance map: Zul'Gurub, Molten Core, Blackwing Lair, the Ruins
-- and the Temple of Ahn'Qiraj, Naxxramas. Take one out of this list to have it back.
J.LEFT_OUT = { [309] = true, [409] = true, [469] = true, [509] = true, [531] = true, [533] = true }

local function Build()
    if list then return end
    list, byKey, byMap, bosses = {}, {}, {}, {}
    local more, ids = {}, {}
    for _, line in ipairs(D.PLACES) do
        local name, rest = line:match("^([^~]+)~?(.*)$")
        more[name] = rest
    end
    for map, text in pairs(D.BOSSES) do
        ids[map] = {}
        for name, enc, npc in text:gmatch("([^:;]+):(%d*):(%d*)") do ids[map][name] = { tonumber(enc), tonumber(npc) } end
    end
    local places = {}
    for _, p in ipairs(X.Places()) do if not J.LEFT_OUT[p.map] then places[#places + 1] = p end end
    for n, p in ipairs(places) do
        local entry, days, zone, reps, needs = strsplit("~", more[p.name] or "")
        local i = {
            key = p.name:lower():gsub("[^%w]", ""), name = p.name, map = p.map, raid = p.raid, size = p.size, min = p.min, max = p.max,
            wing = p.name:match(" %- (.+)$") or p.name:match("%((.+)%)$"), entry = tonumber(entry), days = tonumber(days or ""), at = tonumber(zone or ""),
            reps = Reps(reps), needs = Needs(needs), place = p, bosses = {}, n = n,
        }
        for b, name in ipairs(p.bosses) do
            local id = ids[p.map] and ids[p.map][name] or {}
            i.bosses[b] = { name = name, encounter = id[1], npc = id[2] }
        end
        list[n], byKey[i.key] = i, i
    end
    table.sort(list, function(a, b)
        if not a.raid ~= not b.raid then return not a.raid end
        if a.raid and a.place.order ~= b.place.order then return a.place.order < b.place.order end
        if a.min ~= b.min then return a.min < b.min end
        if a.max ~= b.max then return a.max < b.max end
        return a.name < b.name
    end)
    for _, i in ipairs(list) do
        byMap[i.map] = byMap[i.map] or {}
        i.first = #byMap[i.map] == 0
        table.insert(byMap[i.map], i)
        for _, b in ipairs(i.bosses) do
            local at = { b, i }
            bosses[b.name:lower()] = at
            if b.encounter then bosses[b.encounter] = at end
            if b.npc then bosses["npc:" .. b.npc] = at end
        end
    end
end

-- What may have been learned since: entrances, and NPC IDs.
local function Fresh()
    Build()
    local npcs = M.db and M.db.bossNPC
    for _, i in ipairs(list) do
        i.entrance = Entrance(i)
        i.zone = i.entrance and i.entrance.map or i.at
        for _, b in ipairs(npcs and i.bosses or {}) do
            local id = not b.npc and b.encounter and Num(npcs[b.encounter])
            if id then b.npc = id; bosses["npc:" .. id] = { b, i } end
        end
    end
end
local fresh
function J.Instances()
    if not fresh then
        fresh = M.db ~= nil        -- before logging in nothing learned can be read yet
        Fresh()
    end
    return list
end
function J.Instance(key) J.Instances(); return byKey[key] end
function J.InstancesAt(map) J.Instances(); return byMap[map] or {} end

function J.Boss(what)
    J.Instances()
    if type(what) == "string" and not what:find("^npc:") then
        what = what:lower()
        what = SAME[what] or what
    end
    local at = what and bosses[what]
    if at then return at[1], at[2] end
end

local SHORT = { rfc = "ragefirechasm", wc = "wailingcaverns", vc = "deadmines", dm = "deadmines", sfk = "shadowfangkeep", bfd = "blackfathomdeeps",
    stocks = "stormwindstockades", gnomer = "gnomeregan", rfk = "razorfenkraul", rfd = "razorfendowns", sm = "scarletmonasterygraveyard", zf = "zulfarrak",
    st = "sunkentemple", brd = "blackrockdepths", lbrs = "lowerblackrockspire", ubrs = "upperblackrockspire", scholo = "scholomance",
    strat = "stratholmemaingate", ony = "onyxiaslair", mc = "moltencore", bwl = "blackwinglair", zg = "zulgurub", aq20 = "ruinsofahnqiraj",
    aq40 = "templeofahnqiraj", naxx = "naxxramas", dme = "diremauleast", dmw = "diremaulwest", dmn = "diremaulnorth" }
function J.FindInstance(text)
    J.Instances()
    text = (text or ""):lower():gsub("^the ", ""):gsub("[^%w]", "")
    if text == "" then return nil end
    if byKey[SHORT[text] or text] then return byKey[SHORT[text] or text] end
    local best, at
    for _, i in ipairs(list) do
        local s = i.key:gsub("^the", ""):find(text, 1, true) or i.key:find(text, 1, true)
        if s and (not at or s < at) then best, at = i, s end
    end
    return best
end

---------------------------------------------------------------------------
-- Pictures
---------------------------------------------------------------------------
function J.Art(i) return i and D.ART[i.map] and CF.W.Screen(D.ART[i.map]) or nil end

local looks
function J.Face(b)
    if not looks then
        looks = {}
        for npc, display in D.LOOKS:gmatch("(%d+):(%d+)") do looks[tonumber(npc)] = tonumber(display) end
    end
    return b.npc and looks[b.npc] or M.db and M.db.looks and Num(M.db.looks[b.name]) or nil
end

-- A model of ours that nobody sees can say what the creature it was given looks like.
local model
local function Learn(unit)
    local boss = Plain(UnitExists(unit)) and not Plain(UnitIsPlayer(unit)) and Text((UnitName(unit)))
    boss = boss and J.Boss(boss)
    if not boss or J.Face(boss) then return end
    if not model then
        model = CreateFrame("PlayerModel", nil, UIParent)
        model:SetSize(1, 1)
        model:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT")
    end
    if not (model.SetUnit and model.GetDisplayInfo) then return end
    model:SetUnit(unit)
    C_Timer.After(0.5, function()
        local id = Num(model:GetDisplayInfo())
        if id and id > 0 then Saved("looks")[boss.name] = id end
    end)
end
local function Fight() for n = 1, 5 do Learn("boss" .. n) end end
local function Target() if Plain((IsInInstance())) then Learn("target") end end
local lookers = {}
function J.LookAtBosses(key, on)
    local was = next(lookers) ~= nil
    lookers[key] = on or nil
    local now = next(lookers) ~= nil
    if now == was then return end
    local Switch = now and CF.On or CF.Off
    Switch("INSTANCE_ENCOUNTER_ENGAGE_UNIT", Fight)
    Switch("PLAYER_TARGET_CHANGED", Target)
end

---------------------------------------------------------------------------
-- Quests in there
---------------------------------------------------------------------------
local questCount = {}
function J.QuestCount(i)
    if not (J.QuestsIn and J.QuestState) then return 0, 0 end
    if not questCount.watching then
        questCount.watching = true
        J.OnQuests(function() questCount = { watching = true } end)
    end
    local c = questCount[i.key]
    if not c then
        c = { 0, 0 }
        local twins = {}        -- new quests often come in two, one for each side, and which is whose isn't known at first
        for _, id in ipairs(J.DungeonQuests(i.map, i.name)) do
            local state, q = J.QuestState(id), J.Quest(id)
            local same
            if q and q.new and state ~= "never" then
                same = q.name
                if q.needs[1] then
                    same = ""
                    for _, need in ipairs(q.needs) do same = same .. (need.name or "") .. need.count .. "," end
                end
            end
            local was = same and twins[same]
            if state == "done" and was ~= "done" then c[1] = c[1] + 1 end
            if state and state ~= "never" and not was then c[2] = c[2] + 1 end
            if same and was ~= "done" then twins[same] = state end
        end
        questCount[i.key] = c
    end
    return c[1], c[2]
end

---------------------------------------------------------------------------
-- Kills
---------------------------------------------------------------------------
local function CharKey()
    local name, ruleset = CF.PlayerName(), CF.Ruleset()
    return name and ruleset and CF.KeyName(name) .. "-" .. ruleset or nil
end

function J.Kills(what)
    local boss = J.Boss(what)
    local id = boss and boss.encounter or type(what) == "number" and what or nil
    if not id and type(what) == "string" then
        for enc, name in pairs(M.db and M.db.fights or {}) do if type(name) == "string" and name:lower() == what:lower() then id = enc end end
    end
    local all, mine, account = id and M.db and M.db.kills and M.db.kills[id], CharKey(), 0
    if type(all) ~= "table" then return 0, 0 end
    for _, n in pairs(all) do account = account + (Num(n) or 0) end
    return mine and Num(all[mine]) or 0, account
end

local changed = {}
function J.OnKills(fn) changed[#changed + 1] = fn end
function J.AddKill(id, name)
    local key = CharKey()
    if not (id and key) then return end
    local kills = Saved("kills")
    kills[id] = type(kills[id]) == "table" and kills[id] or {}
    kills[id][key] = (Num(kills[id][key]) or 0) + 1
    if name and not J.Boss(id) then Saved("fights")[id] = name end
    for _, fn in ipairs(changed) do CF.Try("journal", fn) end
end

function J.Cleared(i)
    local n = 0
    for _, b in ipairs(i.bosses) do if J.Kills(b.name) > 0 then n = n + 1 end end
    return #i.bosses > 0 and J.Kills(i.bosses[#i.bosses].name) > 0, n
end

---------------------------------------------------------------------------
-- Who is saved where
---------------------------------------------------------------------------
-- What the client calls it, in the player's language, besides our own name for it.
local function Called(i, name)
    if type(name) ~= "string" then return false end
    if not i.names then
        i.names = { [i.name:lower()] = true }
        local bare = i.name:gsub(" %- .+$", ""):gsub(" %(.+%)$", "")
        i.names[bare:lower()] = true
        i.names[(DOOR[i.name] or bare):lower()] = true
        local own = GetRealZoneText and i.map and Text(GetRealZoneText(i.map))
        if own then i.names[own:lower()] = true end
    end
    return i.names[name:lower()] or false
end

function J.Lockouts(i)
    local out, now = {}, time()
    local me = CF.PlayerName()
    if GetNumSavedInstances and GetSavedInstanceInfo then
        for n = 1, Num(GetNumSavedInstances()) or 0 do
            local name, _, reset, _, locked, _, _, _, _, _, total, done = GetSavedInstanceInfo(n)
            reset = Num(reset)
            if Called(i, Text(name)) and reset and reset > 0 and Plain(locked) then
                out[#out + 1] = { name = me, ends = now + reset, done = Num(done), bosses = Num(total), mine = true }
            end
        end
    end
    local played = CF.modules.played
    for _, s in pairs(played and played.db and played.db.sheets or {}) do
        if type(s) == "table" and s.name ~= me then
            for _, r in ipairs(type(s.raids) == "table" and s.raids or {}) do
                if Called(i, r.name) and (r.ends or 0) > now then out[#out + 1] = { name = s.name, ends = r.ends, done = r.done, bosses = r.bosses } end
            end
        end
    end
    table.sort(out, function(a, b)
        if not a.mine ~= not b.mine then return a.mine or false end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end

-- Which characters have killed anything in there, the most first: { { name, bosses }, ... }
function J.BeenHere(i)
    local n, out = {}, {}
    for _, b in ipairs(i.bosses) do
        local by = b.encounter and M.db and M.db.kills and M.db.kills[b.encounter]
        for key in pairs(type(by) == "table" and by or {}) do n[key] = (n[key] or 0) + 1 end
    end
    for key, c in pairs(n) do out[#out + 1] = { name = key:match("^(.-)%-") or key, key = key, bosses = c } end
    table.sort(out, function(a, b) if a.bosses ~= b.bosses then return a.bosses > b.bosses end return a.key < b.key end)
    return out
end

---------------------------------------------------------------------------
-- Loot, turned round: from the item's sources to who drops it
---------------------------------------------------------------------------
local loot              -- [place] = { [boss name] = { { id, chance, classic }, ... } }
local waiting

local function Under(name)
    local boss = J.Boss(name)
    return boss and boss.name or name or ""
end
local function Better(a, b)
    if (a.chance or 0) ~= (b.chance or 0) then return (a.chance or 0) > (b.chance or 0) end
    return a.id < b.id
end

function J.WarmLoot(fn)
    if loot then if fn then fn() end return end
    if waiting then waiting[#waiting + 1] = fn return end
    waiting = { fn }
    X.Spread("journal.loot", function()
        local got, seen = {}, {}
        local function Item(id)
            if seen[id] then return end
            seen[id] = true
            X.Breathe()
            for _, s in ipairs(X.Drops(id)) do
                if s.place then
                    local at = got[s.place] or {}
                    got[s.place] = at
                    local who = s.kind == "boss" and Under(s.name) or ""
                    at[who] = at[who] or {}
                    local twice
                    for _, row in ipairs(at[who]) do twice = twice or row.id == id end
                    if not twice then table.insert(at[who], { id = id, chance = s.chance, about = s.about, classic = s.classic }) end
                end
            end
        end
        for slot = 1, 18 do
            if slot ~= 4 and slot ~= 12 and slot ~= 14 then X.EachID(slot, Item) end
        end
        X.EachRecipe(Item)
        for _, at in pairs(got) do for _, rows in pairs(at) do X.Breathe(); table.sort(rows, Better) end end
        return got
    end, function(got)
        loot = got
        local todo = waiting
        waiting = nil
        for i = 1, #todo do if todo[i] then CF.Try("journal", todo[i]) end end
    end)
end

function J.Loot(i)
    if not loot then return nil end
    local at = loot[i.place] or {}
    -- What was seen to drop in the meantime (Best keeps it)
    local drops = CF.modules.best and CF.modules.best.db and CF.modules.best.db.drops
    if not (type(drops) == "table" and next(drops)) then return at end
    local out
    for id, d in pairs(drops) do
        local boss, where = type(d) == "table" and type(d.name) == "string" and J.Boss(d.name) or nil, nil
        if boss then where = select(2, J.Boss(d.name)) end
        if where == i or not boss and type(d) == "table" and d.place == i.map and i.first then
            local who, known = boss and boss.name or d.name, false
            if type(who) == "string" then
                for _, row in ipairs(at[who] or {}) do known = known or row.id == id end
                if not known then
                    if not out then
                        out = {}
                        for k, rows in pairs(at) do out[k] = rows end
                    end
                    if out[who] == at[who] then
                        out[who] = {}
                        for n, row in ipairs(at[who] or {}) do out[who][n] = row end
                    end
                    table.insert(out[who], { id = id, seen = d.n })
                end
            end
        end
    end
    return out or at
end

---------------------------------------------------------------------------
-- What's learned on the way: where an unknown entrance is, and a new boss's NPC ID
---------------------------------------------------------------------------
local left              -- where you stood when the world went away: { map, x, y, t }
CF.On("PLAYER_LEAVING_WORLD", function()
    left = nil
    if not (M.running and CF.Map and CF.Map.Where) or Plain((IsInInstance())) then return end
    local map, x, y = CF.Map.Where()
    if x then left = { map, x, y, t = GetTime() } end
end)
CF.On("PLAYER_ENTERING_WORLD", function()
    local from = left
    left = nil
    if not (M.running and from) or GetTime() - from.t > 120 then return end
    local inside, kind = IsInInstance()
    if not Plain(inside) or Plain(kind) ~= "party" and Plain(kind) ~= "raid" then return end
    local map = Num((select(8, GetInstanceInfo())))
    local i = map and J.InstancesAt(map)[1]
    if not i or i.door then return end
    local function R(n) return math.floor(n * 1000 + 0.5) / 1000 end
    Saved("entrances")[map] = { from[1], R(from[2]), R(from[3]) }
    fresh = nil
end)

local function LearnNPC(id, name, units)
    local boss = J.Boss(id)
    if not boss or boss.npc or type(units) ~= "table" or CF.IsSecret(units) then return end
    local npc
    for _, u in ipairs(units) do
        local c = type(u) == "table" and not CF.IsSecret(u) and Num(u.creatureID)
        if c and (#units == 1 or Text(u.creatureName) == name) then npc = c end
    end
    if npc then
        Saved("bossNPC")[id] = npc
        fresh = nil
    end
end
CF.On("ENCOUNTER_END", function(id, name, _, _, won, units)
    if M.running and Num(id) and Num(won) == 1 then LearnNPC(Num(id), Text(name), units) end
end)

---------------------------------------------------------------------------
-- The feature that counts
---------------------------------------------------------------------------
-- The game says it twice (ENCOUNTER_END and BOSS_KILL), or only once for some: one kill either way.
local last = {}
local function Won(f, id, name)
    id = Num(id)
    if not id or last[id] and GetTime() - last[id] < 30 then return end
    last[id] = GetTime()
    J.AddKill(id, Text(name))
    if f:Opt("say") then
        local mine, all = J.Kills(id)
        CF.Print(("%s: killed %d time%s by this character, %d by all your characters."):format(Text(name) or "Boss", mine, mine == 1 and "" or "s", all), M.title)
    end
end

CF:NewFeature("journal", {
    key = "bossKills", label = "Count boss kills", page = "dungeons", group = "Bosses",
    tip = "Counts dungeon and raid boss kills on each character, starting when you turn this on. Shown in the dungeon window.",
    options = {
        { key = "say", label = "Announce the count in chat after a kill", default = false },
        { label = "Reset all counts", kind = "button", width = 130, click = function()
            CF.W.Confirm("Reset every boss kill count on all characters?", "Reset", function()
                M.db.kills, M.db.fights = nil, nil
                for _, fn in ipairs(changed) do CF.Try("journal", fn) end
            end)
        end },
    },
    events = {
        ENCOUNTER_END = function(f, id, name, _, _, won) if Num(won) == 1 then Won(f, id, name) end end,
        BOSS_KILL = function(f, id, name) Won(f, id, name) end,
    },
})
