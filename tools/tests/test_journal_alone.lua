-- before: ConvrgeForeverDB = { modules = { journal = true, best = false, bags = false, market = false, crafts = false, training = false, qol = false, ui = false, progress = false, loot = false, hud = false, bars = false, map = false, turnin = false, stash = false, gold = false, lfg = false, bg = false, gear = false, consumes = false, played = false, carrot = false, class = false, fishing = false } }
-- Journal & discovery with every other module off: it uses parts of Best, Map, Loot, Progress and Crafts.
local CF = CF_NS
local inside = false
IsInInstance = function() return inside, inside and "party" or "none" end
local Outside = GetInstanceInfo
GetInstanceInfo = function() if inside then return "Deadmines", "party", 1, "", 5, 0, false, 36 end return Outside() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M = CF.modules.journal
for key, m in pairs(CF.modules) do assert((key == "journal") == (m.running and true or false), key) end
for _, f in ipairs(M.features) do f:Set(true); assert(f.active and not f.failed, f.key) end
T.run(8)
for _, p in ipairs(M.pages) do CF.Open("journal", p.key); T.run(0.2) end
for word in pairs(CF.Journal.commands) do SlashCmdList.CONVRGEFOREVER(word); T.run(0.5) end
SlashCmdList.CONVRGEFOREVER("journal")
for _, f in ipairs(M.features) do
    for _, o in ipairs(f.options or {}) do if o.kind == "button" then T.try(f.key .. " " .. o.label, o.click, f) end end
end
-- A dungeon, with a boss
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(5)
for _, e in ipairs({ "QUEST_LOG_UPDATE", "BAG_UPDATE_DELAYED", "GROUP_ROSTER_UPDATE", "ZONE_CHANGED", "UPDATE_INSTANCE_INFO", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT" }) do T.fire(e); T.run(1) end
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.fire("ENCOUNTER_START", 2741, "Rhahk'Zor", 1, 5); T.run(2)
T.fire("ENCOUNTER_END", 2741, "Rhahk'Zor", 1, 5, 1, {}); T.fire("BOSS_KILL", 2741, "Rhahk'Zor"); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(2)
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.fire("ZONE_CHANGED_NEW_AREA"); T.run(5)
for _, f in ipairs(M.features) do f:Set(false); assert(not f.active, f.key) end
T.run(3)
