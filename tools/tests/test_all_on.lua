-- before: ConvrgeForeverDB = { modules = { qol = true, ui = true, progress = true, loot = true, hud = true, raid = true, bars = true, map = true, training = true, crafts = true, market = true, best = true, bags = true, journal = true, turnin = false, stash = false, gold = false, lfg = false, bg = false, gear = true, consumes = true, played = true, carrot = false, class = true } }
-- Every feature on at once: the usual events, with plain, missing and hidden values,
-- in and out of combat, then all of them off again.
local CF = CF_NS
GetQuestID = function() return 0 end
IsFishingLoot = function() return false end
GetNumLootItems = function() return 0 end
GetLootSlotInfo = function() end
T.fire("PLAYER_LOGIN")
local all, events = {}, {}
for _, key in ipairs(CF.moduleOrder) do
    for _, f in ipairs(CF.modules[key].features or {}) do
        all[#all + 1] = f
        for e in pairs(f.events or {}) do events[e] = true end
    end
end
assert(#all > 30, "only " .. #all .. " features")

local function Round(...)
    for e in pairs(events) do
        if e ~= "PLAYER_REGEN_DISABLED" and e ~= "PLAYER_REGEN_ENABLED" then T.fire(e, ...) end
    end
    T.run(3)
end
local function Fight(...)
    T.combat = true
    T.fire("PLAYER_REGEN_DISABLED")
    Round(...)
    T.combat = false
    T.fire("PLAYER_REGEN_ENABLED")
    T.run(3)
end

for _, f in ipairs(all) do
    f:Set(true)
    assert(f.active and not f.failed, f.key .. " didn't start")
end
T.run(1)
Round()
Round(SECRET, SECRET, SECRET)
Fight()
Fight(SECRET, SECRET, SECRET)
for _, key in ipairs({ "qol", "fishing", "ui", "progress", "loot", "hud", "bars", "map", "training", "crafts", "market", "best", "bags", "journal", "gear", "consumes", "class" }) do
    for _, page in ipairs(CF.modules[key].pages) do CF.Open(key, page.key); T.run(0.1) end
end
CF.Layout.Open(); T.run(0.2); CF.Layout.Close()
for _, f in ipairs(all) do f:Set(false); assert(not f.active) end
T.run(5)
Round()
assert(not next(CF.db.qol.cvars or {}) and not next(CF.db.qol.muted or {}), "something was left changed")
