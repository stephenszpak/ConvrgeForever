-- before: ConvrgeForeverDB = { modules = { journal = true, map = true } }
-- The list of dungeons and raids, their bosses, kills, lockouts, loot, and what's learned on the way.
local CF = CF_NS
local J, X = CF.Journal, CF.Best
CF_NS.Journal.LEFT_OUT = {}      -- these tests use Molten Core
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M = CF.modules.journal
-- Every place of Best's is there, in order of level, raids last, with its bosses' encounters
local list = J.Instances()
assert(#list == #X.Places() and #list == #CF.DUNGEONS.PLACES)
local raids, keys, npcs = false, {}, 0
for n, i in ipairs(list) do
    assert(i.key and not keys[i.key] and i.zone and #i.bosses > 0, i.name); keys[i.key] = true
    assert(i.raid or not raids, "a dungeon after the raids"); raids = raids or i.raid
    if n > 1 and not i.raid then assert(list[n - 1].min <= i.min) end
    assert(not i.raid or i.days == 7 or i.days == 3, i.name)
    for _, b in ipairs(i.bosses) do
        assert(type(b.encounter) == "number", b.name); npcs = npcs + (b.npc and 1 or 0)
        local boss, where = J.Boss(b.name)
        assert(boss == b and where == i, b.name); assert(J.Boss(b.encounter) == b)
        if b.npc then assert(J.Boss("npc:" .. b.npc) == b) end
    end
    for _, r in ipairs(i.reps) do assert(#r.from > 0 and r.standing and r.from[1].map and r.from[1].x <= 1, r.name) end
    for _, need in ipairs(i.needs) do assert(need.name and need.kind and need.id) end
end
assert(npcs > 150, npcs)
local sm = J.InstancesAt(189)
assert(#sm == 4 and sm[1].first and not sm[2].first and sm[1].wing == "Graveyard")
assert(J.FindInstance("mc").name == "Molten Core" and J.FindInstance("shaper").map == 3001 and J.FindInstance("Hall of").map == 3065 and not J.FindInstance("zzz"))
assert(J.FindInstance("The Drowned City").map == 2970 and J.Instance("moltencore").entrance.map == 1427)
assert(J.Boss("Emperor Vek'lor").name == "Twin Emperors" and J.Boss("ragnaros").npc == 11502 and not J.Boss("Hogger"))
local new = J.FindInstance("alcaz")
assert(not new.entrance and new.zone == 1445 and not new.bosses[1].npc)

-- Kills: one a fight, however the game says it; other characters count for the account
local f = CF:Feature("journal", "bossKills"); f:Set(true)
T.fire("ENCOUNTER_END", 672, "Ragnaros", 9, 40, 0); assert(J.Kills("Ragnaros") == 0, "a wipe")
T.fire("ENCOUNTER_END", 672, "Ragnaros", 9, 40, 1); T.fire("BOSS_KILL", 672, "Ragnaros")
local mine, all = J.Kills("Ragnaros"); assert(mine == 1 and all == 1, mine)
T.run(60); T.fire("BOSS_KILL", 672, "Ragnaros"); assert(J.Kills(672) == 2)
M.db.kills[672]["Bea Stone-9"] = 3; mine, all = J.Kills("ragnaros"); assert(mine == 2 and all == 5)
T.fire("BOSS_KILL", 99999, "Something New"); assert(J.Kills("something new") == 1)
T.fire("BOSS_KILL", SECRET, SECRET)
local mc = J.Instance("moltencore")
local done, n = J.Cleared(mc); assert(done and n == 1)
local been = J.BeenHere(mc); assert(#been == 2 and been[1].bosses == 1)
f:Set(false); T.run(60); T.fire("BOSS_KILL", 672, "Ragnaros"); assert(J.Kills(672) == 2, "off")

-- A new boss's NPC ID, from the win
T.fire("ENCOUNTER_END", new.bosses[1].encounter, new.bosses[1].name, 1, 5, 1, { { creatureID = 240001, creatureName = new.bosses[1].name }, { creatureID = 5, creatureName = "Rat" } })
local b = J.Boss("npc:240001"); assert(b and b.name == new.bosses[1].name)

-- An entrance nobody knew: where you stood right before
T.map, T.pos = 1411, { 0.25, 0.5 }
T.fire("PLAYER_LEAVING_WORLD")
GetInstanceInfo = function() return "Alcaz Prison", "party", 1, "", 5, 0, false, 2994 end
IsInInstance = function() return true, "party" end
T.fire("PLAYER_ENTERING_WORLD", false, false)
new = J.FindInstance("alcaz"); assert(new.entrance and new.entrance.learned and new.entrance.map == 1411 and new.zone == 1411 and new.entrance.x == 0.25)
-- Known ones aren't touched, and leaving isn't entering
T.fire("PLAYER_LEAVING_WORLD"); IsInInstance = function() return false, "none" end; T.fire("PLAYER_ENTERING_WORLD", false, false)
assert(not M.db.entrances[1])

-- Who is saved: this character by the game, others from their sheets
GetNumSavedInstances = function() return 2 end
GetSavedInstanceInfo = function(k) return k == 1 and "Molten Core" or "Zul'Gurub", 1, 3600, 9, k == 1, false, 0, true, 40, "", 10, 4 end
CF.modules.played.db.sheets = { x = { name = "Bea Stone", raids = { { name = "Molten Core", ends = time() + 50, done = 10, bosses = 10 }, { name = "Onyxia's Lair", ends = time() - 5 } } } }
local l = J.Lockouts(mc); assert(#l == 2 and l[1].mine and l[1].done == 4 and l[2].name == "Bea Stone")
assert(#J.Lockouts(J.Instance("onyxiaslair")) == 0 and #J.Lockouts(J.Instance("zulgurub")) == 0)

-- Loot, turned round
assert(J.Loot(mc) == nil)
local warm = 0; J.WarmLoot(function() warm = warm + 1 end); J.WarmLoot(function() warm = warm + 1 end); T.run(20, 0.05)
assert(warm == 2)
local rag; for _, row in ipairs(J.Loot(mc).Ragnaros) do rag = rag or row.id == 18814 and row end
assert(rag and rag.chance > 5)
CF.modules.best.db.drops = { [900001] = { name = "Ragnaros", place = 409, n = 2 } }
local rows = J.Loot(mc).Ragnaros; assert(rows[#rows].id == 900001 and rows[#rows].seen == 2)
CF.modules.best.db.drops = nil; for _, row in ipairs(J.Loot(mc).Ragnaros) do assert(row.id ~= 900001, "the kept list was changed") end
