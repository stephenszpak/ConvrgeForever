-- before: ConvrgeForeverDB = { modules = { best = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- Where gear comes from: the data, crafts, and what's learned from bosses.
local CF = CF_NS
local X = CF.Best
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M = CF.modules.best
-- WoW Forever's own word: Ragnaros, with a chance, in Molten Core
local s = X.Sources(18814)[1]
assert(s.kind == "boss" and s.name == "Ragnaros" and s.place.name == "Molten Core" and s.place.raid and s.chance > 5 and not s.classic)
assert(X.SourceText(s):find("Ragnaros, Molten Core %(") and X.SourceLine(18814) == "Ragnaros, Molten Core")
assert(#X.Sources(987654321) == 0 and X.SourceLine(987654321) == nil and #X.Sources("nonsense") == 0)
-- Every line of the data can be read, and says something
local kinds, n, noPlace = {}, 0, 0
for k, text in pairs(CF.BEST_SOURCES.ITEMS) do
    for id in text:gmatch("(%d+)=") do
        local list = X.Sources(k * 1000 + tonumber(id))
        assert(#list > 0, k * 1000 + id)
        for _, s in ipairs(list) do
            kinds[s.kind] = (kinds[s.kind] or 0) + 1
            assert(#X.SourceText(s) > 3, s.kind)
            if s.kind == "boss" and not s.where then noPlace = noPlace + 1 end
            if s.map then assert(s.x >= 0 and s.x <= 1 and s.y >= 0 and s.y <= 1) end
        end
        n = n + 1
    end
end
assert(n > 4000 and kinds.boss > 1500 and kinds.quest > 800 and kinds.rep > 100 and kinds.pvp > 100 and kinds.vendor > 20 and kinds.world > 100, n)
for _, p in ipairs(X.Places()) do
    assert(p.map and p.size >= 5 and p.min <= p.max and #p.bosses > 0, p.name)
    assert(not p.raid == not p.order, p.name)
end
-- Crafts are asked of Professions
CF.Crafts.ByItem = function(id) return id == 4242 and { { id = 7, line = 164, name = "A Hammer", item = 4242 } } or {} end
local c = X.Sources(4242)[1]
assert(c.kind == "craft" and c.line == 164 and c.spell == 7 and X.SourceText(c) == "Crafted: Blacksmithing", X.SourceText(c))

-- A boss drops something nobody knew
C_Item.GetItemInfoInstant = function(id) return id, "", "", "INVTYPE_HEAD", 134400, 4, 4 end
C_Item.GetItemInfo = function(id) return "Thing " .. id, "|Hitem:" .. id .. "|h[Thing]|h", 4, 60, 60, "", "", 1, "INVTYPE_HEAD", 134400, 25 end
local map, inside = 409, true
GetInstanceInfo = function() return "Molten Core", "raid", 1, "", 40, 0, false, map end
IsInInstance = function() return inside, "raid" end
UnitGUID = function(u) return u == "boss1" and "Creature-0-1-409-1-11502-0001" or u == "player" and "Player-1-1" or nil end
local loot = { { 900001, "Creature-0-1-409-1-11502-0001" }, { 900002, "Creature-0-1-409-1-555-0002" }, { 18814, "Creature-0-1-409-1-11502-0001" } }
GetNumLootItems = function() return #loot end
GetLootSlotLink = function(i) return "|Hitem:" .. loot[i][1] .. "|h[Thing]|h" end
GetLootSourceInfo = function(i) return loot[i][2], 1 end
IsFishingLoot = function() return false end; GetLootSlotInfo = function() end
T.fire("ENCOUNTER_START", 672, "Ragnaros", 9, 40); T.fire("ENCOUNTER_END", 672, "Ragnaros", 9, 40, 1)
T.fire("LOOT_OPENED")
assert(M.db.drops[900001].name == "Ragnaros" and M.db.drops[900001].n == 1 and not M.db.drops[900002], "trash isn't a boss")
assert(not M.db.drops[18814], "known already")
local l = X.Sources(900001)[1]
assert(l.place.name == "Molten Core" and X.SourceText(l):find("seen 1 time"))
T.fire("LOOT_OPENED"); assert(X.Sources(900001)[1].seen == 2)
-- The chest after a win; and not one opened much later
loot = { { 900003, "GameObject-0-1-409-1-777-0001" } }
T.fire("LOOT_OPENED"); assert(M.db.drops[900003].name == "Ragnaros")
T.run(200, 50); loot = { { 900004, "GameObject-0-1-409-1-777-0001" } }; T.fire("LOOT_OPENED"); assert(not M.db.drops[900004])
inside = false; loot = { { 900005, "Creature-0-1-409-1-11502-0001" } }; T.fire("LOOT_OPENED"); assert(not M.db.drops[900005])
-- Loot history names the fight
C_LootHistory = { GetInfoForEncounter = function() return { encounterName = "Garr" } end, GetSortedInfoForDrop = function() return { itemHyperlink = "|Hitem:900006|h[Thing]|h" } end }
T.fire("LOOT_HISTORY_UPDATE_DROP", 666, 1); T.fire("LOOT_HISTORY_UPDATE_DROP", 666, 1)
assert(M.db.drops[900006].name == "Garr" and M.db.drops[900006].n == 1)
-- Off: nothing is learned
M.running = false; loot = { { 900007, "GameObject-0-1-409-1-777-0001" } }; inside = true
T.fire("ENCOUNTER_END", 672, "Ragnaros", 9, 40, 1); T.fire("LOOT_OPENED"); assert(not M.db.drops[900007]); M.running = true

-- The way there
local pointed
CF.Map.Go = function(m, x, y, name) pointed = { m, x, y, name } return true end
assert(X.GoTo({ kind = "quest", map = 1429, x = 0.5, y = 0.4, who = "Marshal" }) and pointed[1] == 1429 and pointed[4] == "Marshal")
local missing = {}
for _, p in ipairs(X.Places()) do pointed = nil; X.GoToPlace(p); if not pointed then missing[#missing + 1] = p.name end end
assert(#missing <= 14, #missing .. " " .. table.concat(missing, ", "))
for _, p in ipairs(X.Places()) do if p.map < 600 and p.name ~= "Naxxramas" then pointed = nil; X.GoToPlace(p); assert(pointed, p.name) end end
assert(X.GoTo({ kind = "world" }) == false)
