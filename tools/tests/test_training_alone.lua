-- before: ConvrgeForeverDB = { modules = { training = true, qol = false, ui = false, progress = false, loot = false, hud = false, bars = false, map = false, turnin = false, stash = false, gold = false, lfg = false, bg = false, gear = false, consumes = false, played = false, carrot = false, class = false, fishing = false } }
-- Training with every other module off: it uses parts of Bars, Combat, Loot, Gear and Map.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M = CF.modules.training
assert(M.running and not CF.modules.bars.running and not CF.modules.map.running)
for _, f in ipairs(M.features) do f:Set(true); assert(f.active and not f.failed, f.key) end
T.fire("LEARNED_SPELL_IN_SKILL_LINE", 403); T.fire("PLAYER_LEVEL_UP", 12); T.fire("TRAINER_SHOW"); T.fire("TRAINER_CLOSED"); T.run(6)
for _, word in ipairs({ "train", "learned", "weapons", "builds" }) do SlashCmdList.CONVRGEFOREVER(word); T.run(1) end
for _, p in ipairs(M.pages) do CF.Open("training", p.key); T.run(0.2) end
for _, f in ipairs(M.features) do
    for _, o in ipairs(f.options or {}) do if o.kind == "button" and not (o.label or ""):find("Reload") then T.try(f.key .. " " .. o.label, o.click, f) end end
end
T.run(2)
