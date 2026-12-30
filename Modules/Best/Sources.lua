-- Upgrades & Best In Slot: where a piece of gear comes from. All of it works with no feature on.
--
--   X.Sources(itemID)       what is known, the surest first: { kind, name, where, map, x, y (0 to 1), chance (percent),
--                           cost (copper), side ("A" or "H"), classic = true (only WoW Classic's data says so) }, and
--                             place     the dungeon or raid, an entry of X.Places()
--                             lord      a world boss: it takes a raid
--                             id, level, need, group   of a quest; for `group` it's one for several players
--                             standing  of a reputation, 4 friendly to 7 exalted; bg = true: a battleground's
--                             rank      of PvP, nil when only the item's name says it's a PvP reward
--                             line, spell, known       of a craft (K.Get(spell) has the rest)
--                             from, to  the levels of what a world drop comes from
--                             seen      how often you saw it drop there yourself
--                           {} when nobody knows. Don't change what you get: others use it too.
--   X.Drops(itemID)         only what our list says bosses and other enemies drop, without the bosses you saw drop it
--                           yourself. Nothing is kept: for going through every item
--   X.Recipe(itemID)        a recipe that drops in a dungeon or raid: { id, name, quality, line (skill line), skill, drops =
--                           its sources, pool = the pool of recipes it's one of }; nil for anything else. A source has
--                           `reported` = true when only players say so, and `about` when its chance is a rough one. For a
--                           recipe learned while playing, what isn't known is missing. X.RecipeDrops(recipe): all of its
--                           sources, with the bosses that draw from its pool (made anew each time)
--   X.EachRecipe(fn)        fn(itemID) for every one in our list (RecipeDrops.lua)
--   X.SourceText(source, short)   in words
--   X.SourceLine(itemID)    the first source in words, and how many more there are; nil when unknown
--   X.Places()              { name, map (the game's map ID), raid, size, min, max, order (raids: by the item level of what
--                           drops there), bosses = { name, ... } }
--   X.GoTo(source)          points the way: to whoever has it, or to the entrance. false when nobody knows where
--   X.GoToPlace(place)      to an entrance
--
-- Learned while playing, with the module on: blue and better gear, and recipes, a boss drops, when we didn't know.
-- Saved: db.drops[itemID] = { name, place = map ID, n, recipe = true for one }

local _, CF = ...
local X, Plain = CF.Best, CF.Plain
local M = CF.modules.best
local DATA = CF.BEST_SOURCES
local floor = math.floor

local KIND = { b = "boss", t = "trash", q = "quest", v = "vendor", r = "rep", p = "pvp", w = "world" }
local STANDING = { "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
local STANDS = { [3] = 3, [4] = 4, [5] = 5, [6] = 6, [7] = 7 }

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

---------------------------------------------------------------------------
-- The data, taken apart when it's asked for
---------------------------------------------------------------------------
local places, byMap, people, quests, factions
local cache = setmetatable({}, { __mode = "v" })     -- [itemID] = sources, for as long as somebody uses them

function X.Places()
    if places then return places end
    places, byMap = {}, {}
    for i, line in ipairs(DATA.PLACES) do
        local name, map, kind, size, min, max, order, bosses = strsplit("~", line)
        local p = { name = name, map = tonumber(map), raid = kind == "r" or nil, size = tonumber(size), min = tonumber(min), max = tonumber(max),
            order = tonumber(order), bosses = {} }
        for b in (bosses or ""):gmatch("[^+]+") do p.bosses[#p.bosses + 1] = b end
        places[i] = p
        byMap[p.map] = byMap[p.map] or {}
        table.insert(byMap[p.map], p)
    end
    return places
end

local function List(text)
    local out = {}
    for line in text:gmatch("[^;]+") do out[#out + 1] = line end
    return out
end
local function At(map, x, y)
    map = tonumber(map)
    if map then return map, (tonumber(x) or 0) / 1000, (tonumber(y) or 0) / 1000 end
end

-- { name, place, lord, map, x, y }
local function Person(n)
    people = people or List(DATA.PEOPLE)
    local p = people[n]
    if type(p) == "string" then
        local name, place, map, x, y = strsplit("~", p)
        p = { name = name, place = X.Places()[tonumber(place or "")], lord = place == "W" or nil }
        p.map, p.x, p.y = At(map, x, y)
        people[n] = p
    end
    return p
end

local function Quest(n)
    quests = quests or List(DATA.QUESTS)
    local q = quests[n]
    if type(q) == "string" then
        local name, id, side, level, need, who, place, group = strsplit("~", q)
        q = { name = name, id = tonumber(id), side = side ~= "" and side or nil, level = tonumber(level), need = tonumber(need),
            who = tonumber(who or ""), place = X.Places()[tonumber(place or "")], group = group == "g" or nil }
        quests[n] = q
    end
    return q
end

local function ZoneName(map)
    if not map then return nil end
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and Text(info.name)
end

local function From(s, p, named)
    if not p then return end
    if named then s.name = p.name else s.who = p.name end
    s.place, s.lord = s.place or p.place, p.lord
    s.map, s.x, s.y = p.map, p.x, p.y
end
local function Seller(s, list)
    local ids = list and { strsplit(",", list) } or {}
    From(s, Person(tonumber(ids[1] or "")))
    s.also = tonumber(ids[2] or "") and Person(tonumber(ids[2])).name or nil
end

local function Read(text)
    local kind = text:sub(1, 1)
    local new, rest = text:sub(2, 2) == "!", nil
    rest = text:sub(new and 3 or 2)
    local s = { kind = KIND[kind], classic = not new or nil }
    if kind == "b" then
        local who, chance = strsplit(":", rest)
        From(s, Person(tonumber(who)), true)
        s.chance = tonumber(chance)
    elseif kind == "t" then
        local place, chance, name = strsplit(":", rest)
        s.place, s.chance, s.name = X.Places()[tonumber(place)], tonumber(chance), name
    elseif kind == "w" then
        local from, to = strsplit("-", rest)
        s.from, s.to = tonumber(from), tonumber(to)
    elseif kind == "q" then
        local q = Quest(tonumber(rest))
        if not q then return nil end
        s.name, s.id, s.side, s.level, s.need, s.group, s.place = q.name, q.id, q.side, q.level, q.need, q.group, q.place
        From(s, Person(q.who))
        if not q.place then s.place = nil end
    elseif kind == "v" then
        local cost, who = strsplit("@", rest)
        s.cost = tonumber(cost)
        Seller(s, who)
        s.name = s.who
    elseif kind == "r" then
        local n, standing, side = strsplit(":", rest)
        local who
        side, who = strsplit("@", side or "")
        factions = factions or List(DATA.FACTIONS)
        local name, bg = strsplit("~", factions[tonumber(n)] or "?")
        s.name, s.bg, s.standing, s.side = name, bg == "p" or nil, STANDS[tonumber(standing)], side ~= "" and side or nil
        Seller(s, who)
    elseif kind == "p" then
        local rank, side = strsplit(":", rest)
        side = strsplit("@", side or "")
        s.rank, s.side = tonumber(rank), side ~= "" and side or nil
        if s.rank == 0 then s.rank = nil end
        s.name = s.rank and ("PvP rank %d"):format(s.rank) or "PvP reward"
    end
    s.where = s.place and s.place.name or ZoneName(s.map)
    return s.kind and s or nil
end

local function Row(itemID)
    local text = DATA.ITEMS[floor(itemID / 1000)]
    if not text then return nil end
    local key = itemID % 1000 .. "="
    if text:sub(1, #key) == key then return text:match("^[^;]+", #key + 1) end
    local _, at = text:find(";" .. key, 1, true)
    return at and text:match("^[^;]+", at + 1)
end

---------------------------------------------------------------------------
-- Recipes
---------------------------------------------------------------------------
local recipes
local POOL_CHANCE = 1       -- percent, roughly: of each recipe of a pool

local function LoadRecipes()
    if recipes then return end
    recipes = {}
    for _, p in ipairs(X.Places()) do
        for text in (CF.RECIPE_DROPS[p.name] or ""):gmatch("[^;]+") do
            local id, who, chance, line, skill, quality, mark, name = strsplit("~", text)
            id = tonumber(id)
            local r = recipes[id] or { id = id, name = name, quality = tonumber(quality), line = tonumber(line), skill = tonumber(skill), drops = {} }
            recipes[id] = r
            r.drops[#r.drops + 1] = { kind = "boss", name = who, place = p, where = p.name, chance = tonumber(chance),
                classic = mark == "c" or nil, reported = mark == "r" or nil }
        end
    end
    local places = {}
    for _, p in ipairs(X.Places()) do places[p.name] = p end
    for _, text in ipairs(CF.RECIPE_POOLS) do
        local pool = {}         -- { { who, place }, ... }
        for place, names in text.bosses:gmatch("([^;=]+)=([^;]+)") do
            for who in names:gmatch("[^,]+") do pool[#pool + 1] = { who, places[place] } end
        end
        for item in text.items:gmatch("[^;]+") do
            local id, line, skill, quality, name = strsplit("~", item)
            id = tonumber(id)
            recipes[id] = recipes[id] or { id = id, name = name, quality = tonumber(quality), line = tonumber(line), skill = tonumber(skill), drops = {} }
            recipes[id].pool = pool
        end
    end
end

function X.RecipeDrops(r)
    if not r.pool then return r.drops end
    local out = {}
    for n, s in ipairs(r.drops) do out[n] = s end
    for _, b in ipairs(r.pool) do
        out[#out + 1] = { kind = "boss", name = b[1], place = b[2], where = b[2].name, chance = POOL_CHANCE, about = true }
    end
    return out
end

function X.EachRecipe(fn)
    LoadRecipes()
    for id in pairs(recipes) do fn(id) end
end

function X.Recipe(itemID)
    LoadRecipes()
    if recipes[itemID] then return recipes[itemID] end
    local d = M.db and M.db.drops and M.db.drops[itemID]
    if type(d) ~= "table" or not d.recipe then return nil end
    local K = CF.Crafts
    local r = K and K.OfRecipe and K.OfRecipe(itemID)
    return { id = itemID, name = Text(C_Item.GetItemNameByID(itemID)), line = r and r.line, skill = r and not r.guess and r.learn or nil, drops = {} }
end

---------------------------------------------------------------------------
-- Everything about one item
---------------------------------------------------------------------------
local function Crafts(itemID, out)
    local K = CF.Crafts
    if not (K and K.ByItem) then return end
    for _, r in ipairs(K.ByItem(itemID) or {}) do
        out[#out + 1] = { kind = "craft", name = r.name or K.LineName(r.line), where = K.LineName(r.line), line = K.Base(r.line), spell = r.id }
    end
end

local function Learned(itemID, out)
    local d = M.db and M.db.drops and M.db.drops[itemID]
    if type(d) ~= "table" or type(d.name) ~= "string" then return end
    for _, s in ipairs(out) do if s.kind == "boss" and s.name == d.name then s.seen = d.n return end end
    X.Places()
    local list, place = byMap[d.place], nil
    for _, p in ipairs(list or {}) do
        if #list == 1 then place = p end
        for _, b in ipairs(p.bosses) do if b == d.name then place = p end end
    end
    table.insert(out, 1, { kind = "boss", name = d.name, place = place, where = place and place.name, seen = d.n })
end

function X.Sources(itemID)
    itemID = X.ItemID and X.ItemID(itemID) or itemID
    if type(itemID) ~= "number" then return {} end
    local out = cache[itemID]
    if out then return out end
    out = {}
    for part in (Row(itemID) or ""):gmatch("[^/]+") do out[#out + 1] = Read(part) end
    LoadRecipes()
    -- Copies: how often you saw it drop is written into them
    for _, s in ipairs(recipes[itemID] and X.RecipeDrops(recipes[itemID]) or {}) do out[#out + 1] = CopyTable(s, true) end
    Crafts(itemID, out)
    Learned(itemID, out)
    cache[itemID] = out
    return out
end

function X.Drops(itemID)
    local out, seen = {}, M.db and M.db.drops and M.db.drops[itemID]
    seen = type(seen) == "table" and seen.name or nil
    for part in (Row(itemID) or ""):gmatch("[^/]+") do
        local kind = part:sub(1, 1)
        if kind == "b" or kind == "t" then
            local s = Read(part)
            if s.kind ~= "boss" or s.name ~= seen then out[#out + 1] = s end
        end
    end
    LoadRecipes()
    for _, s in ipairs(recipes[itemID] and X.RecipeDrops(recipes[itemID]) or {}) do if s.name ~= seen then out[#out + 1] = s end end
    return out
end

function X.SourceText(s, short)
    local text
    if s.kind == "boss" then
        text = s.name
        if s.where then text = text .. ", " .. s.where end
    elseif s.kind == "trash" then text = (s.name or "Creatures") .. " in " .. (s.where or "?")
    elseif s.kind == "world" then text = "World drop" .. (short and "" or (", level %d to %d mobs"):format(s.from or 0, s.to or 0))
    elseif s.kind == "quest" then
        text = "Quest: " .. s.name
        if s.where then text = text .. ", " .. s.where end
    elseif s.kind == "vendor" then
        text = "Vendor: " .. (s.name or "?")
        if s.where then text = text .. ", " .. s.where end
    elseif s.kind == "rep" then text = s.name .. (s.standing and " - " .. (_G["FACTION_STANDING_LABEL" .. (s.standing + 1)] or STANDING[s.standing] or "") or "")
    elseif s.kind == "pvp" then text = s.name
    elseif s.kind == "craft" then text = "Crafted: " .. s.where
    else text = s.name or "?" end
    if short then return text end
    if s.chance then text = text .. (s.about and " (about %s%%)" or " (%s%%)"):format(s.chance) end
    if s.kind == "quest" and s.level then text = text .. (" (level %d%s)"):format(s.level, s.group and ", group" or "") end
    if s.cost and s.cost > 0 and CF.Loot and CF.Loot.Money then text = text .. " for " .. CF.Loot.Money(s.cost) end
    if s.side then text = text .. (s.side == "A" and ", Alliance" or ", Horde") end
    if s.lord then text = text .. ", world boss" end
    if s.seen then text = text .. (", seen %d time%s"):format(s.seen, s.seen == 1 and "" or "s") end
    if s.reported then text = text .. ", reported by players" end
    if s.classic then text = text .. " *" end
    return text
end

function X.SourceLine(itemID)
    local list = X.Sources(itemID)
    if not list[1] then return nil, 0 end
    return X.SourceText(list[1], true), #list - 1
end

---------------------------------------------------------------------------
-- The way there
---------------------------------------------------------------------------
-- Entrances are Map & Travel's, which calls some of them something else.
local ALIAS = { ["Temple of Ahn'Qiraj"] = "Ahn'Qiraj Temple", ["Lower Blackrock Spire"] = "Blackrock Spire", ["Upper Blackrock Spire"] = "Blackrock Spire",
    ["Stormwind Stockades"] = "Stormwind Stockade", ["Stratholme (Service Gate)"] = "Stratholme (service entrance)" }
local entrances = {}

local function Entrance(place)
    local P = CF.Map and CF.Map.Places
    if not (P and P.Find) then return nil end
    local e = entrances[place]
    if e == nil then
        e = false
        local name = ALIAS[place.name] or place.name:gsub(" %- .+$", ""):gsub(" %(.+%)$", "")
        for _, r in ipairs(P.Find((name:gsub("%(.+%)", ""))) or {}) do
            if r.row.kind == "dungeon" and r.row.name == name then e = r.row break end
        end
        entrances[place] = e
    end
    return e or nil
end

function X.GoToPlace(place)
    local e, T = place and Entrance(place), CF.Map
    if not e then
        CF.Print("The entrance to " .. (place and place.name or "it") .. " hasn't been found yet.", M.title)
        return false
    end
    return T.Places.Point(e) ~= false
end

function X.GoTo(s)
    local T = CF.Map
    if s.map and T and T.Go then
        if T.Go(s.map, s.x, s.y, s.who or s.name) == false then
            CF.Print("Can't set a waypoint there.", M.title)
            return false
        end
        return true
    end
    if s.place then return X.GoToPlace(s.place) end
    CF.Print("That location isn't known yet.", M.title)
    return false
end

---------------------------------------------------------------------------
-- Learning what bosses drop
---------------------------------------------------------------------------
local fight             -- the last one won: { name, map, t }
local bosses = {}       -- [npcID] = the fight it's part of, while in this instance
local engaged

local function MapID() return Num((select(8, GetInstanceInfo()))) end

local function Drop(itemID, name, map)
    itemID = Num(itemID)
    if not (M.running and M.db and itemID and name) then return end
    local it = X.Item and X.Item(itemID)
    local _, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(itemID)
    local recipe = class == 9 and sub ~= 0      -- 0: a book of spells
    if not it and not recipe and not ((class == 2 or class == 4) and Text(loc)) then return end
    local quality = it and it.quality or Num((select(3, C_Item.GetItemInfo(itemID))))
    if not recipe and (not quality or quality < 3) then return end
    M.db.drops = M.db.drops or {}
    local d = M.db.drops[itemID]
    -- What our list says already isn't kept again
    for _, s in ipairs(X.Sources(itemID)) do if s.kind == "boss" and s.name == name and not s.seen then return end end
    if type(d) ~= "table" or d.name ~= name then d = { name = name, place = map, n = 0, recipe = recipe or nil }; M.db.drops[itemID] = d end
    d.n = (Num(d.n) or 0) + 1
    cache[itemID] = nil
    if X.SourcesChanged then X.SourcesChanged() end
end
X.LearnDrop = Drop      -- for tests

local function NPC(guid)
    guid = Text(guid)
    if not guid then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    return kind, tonumber(id or "")
end

CF.On("ENCOUNTER_START", function(_, name)
    if not M.running then return end
    engaged = Text(name)
    for i = 1, 5 do
        local kind, id = NPC(UnitGUID("boss" .. i))
        if engaged and id and (kind == "Creature" or kind == "Vehicle") then bosses[id] = engaged end
    end
end)
CF.On("ENCOUNTER_END", function(_, name, _, _, won)
    engaged = nil
    name = Text(name)
    if M.running and name and Num(won) == 1 then fight = { name = name, map = MapID(), t = GetTime() } end
end)
CF.On("PLAYER_ENTERING_WORLD", function() fight = nil; wipe(bosses) end)

CF.On("LOOT_OPENED", function()
    if not (M.running and GetNumLootItems and GetLootSourceInfo) then return end
    local inside = Plain((IsInInstance()))
    if not inside then return end
    for slot = 1, Num(GetNumLootItems()) or 0 do
        local link = Text(GetLootSlotLink(slot))
        local kind, id = NPC((GetLootSourceInfo(slot)))
        -- Its own corpse, or a chest that came with the win
        local name = kind == "Creature" and bosses[id] or kind == "GameObject" and fight and GetTime() - fight.t < 180 and fight.name or nil
        if link and name then Drop(tonumber(link:match("item:(%d+)")), name, MapID()) end
    end
end)

-- With loot rolls nobody opens anything: the game's loot history names the fight.
local told = {}
CF.On("LOOT_HISTORY_UPDATE_DROP", function(enc, key)
    local H = C_LootHistory
    enc, key = Plain(enc), Plain(key)
    if not (M.running and enc and key and H and H.GetSortedInfoForDrop and H.GetInfoForEncounter) or told[enc .. ":" .. key] then return end
    local d, e = H.GetSortedInfoForDrop(enc, key), H.GetInfoForEncounter(enc)
    local link, name = d and Text(d.itemHyperlink), e and Text(e.encounterName)
    if not (link and name) then return end
    told[enc .. ":" .. key] = true
    Drop(tonumber(link:match("item:(%d+)")), name, MapID())
end)
