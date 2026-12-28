-- before: ConvrgeForeverDB = { modules = { best = true, journal = true }, best = { learnedItems = {} }, market = { junk = {} } }
-- Working out who drops what goes through all gear: it mustn't keep all of it in memory.
local CF = CF_NS
local X, J = CF.Best, CF.Journal
T.fire("PLAYER_LOGIN")
T.run(3)
local function Used() collectgarbage(); collectgarbage(); return collectgarbage("count") end

local before, done = Used(), false
J.WarmLoot(function() done = true end)
T.run(5)
assert(done, "the loot was never worked out")
local took = Used() - before
assert(took < 5000, ("the loot lists keep %d KB"):format(took))

-- The IDs are the same before and after a slot is taken apart
local ids, n = {}, 0
X.EachID(1, function(id) ids[id] = true; n = n + 1 end)
assert(n > 100, "hardly any helms")
X.EachItem(1, function(it) assert(ids[it.id], "missing " .. it.id); n = n - 1 end)
assert(n == 0)
X.EachID(1, function(id) assert(ids[id]); n = n + 1 end)
assert(n > 100)

-- A drop on the list, until you saw that boss drop it yourself
local item, boss
for slot = 1, 18 do X.EachID(slot, function(id)
    for _, s in ipairs(not item and X.Drops(id) or {}) do if s.kind == "boss" then item, boss = id, s.name end end
end) end
local all = #X.Drops(item)
CF.modules.best.db.drops = { [item] = { name = boss, place = 1, n = 2 } }
assert(#X.Drops(item) == all - 1)

-- The report: big saved data by name, and no cleaning up in a fight
for i = 1, 5000 do ConvrgeForeverDB.market.junk[i] = "text number " .. i end
UpdateAddOnMemoryUsage = function() end
GetAddOnMemoryUsage = function(name) return name == "ConvrgeForever" and 2048 or 0 end
local r = CF.Report()
assert(r:find("Memory: 2.0 MB in use", 1, true), r)
assert(r:find("Saved data: about [%d.]+ MB %(.*market 0%.%d"), r)
T.combat = true
assert(not CF.Report():find("Memory:", 1, true))
