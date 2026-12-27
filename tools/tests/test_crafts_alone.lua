-- before: ConvrgeForeverDB = { modules = { crafts = true, training = false, qol = false, ui = false, progress = false, loot = false, hud = false, bars = false, map = false, turnin = false, stash = false, gold = false, lfg = false, bg = false, gear = false, consumes = false, played = false, carrot = false, class = false, fishing = false } }
-- Professions with every other module off: it uses parts of Loot, Interface, Class, Map and Time Played.
local CF = CF_NS
rawset(Enum, "TooltipDataType", { Item = 0, MinimapMouseover = 21, Object = 9 })
local hooks = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) hooks[#hooks + 1] = fn end
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Enchanting", 1, 200, 225, 1, 1, 333, 0 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M = CF.modules.crafts
assert(M.running and not CF.modules.loot.running and not CF.modules.map.running)
assert(not CF:Feature("crafts", "workshop").db.on, "only for those who had the facts panel")
for _, f in ipairs(M.features) do f:Set(true); assert(f.active and not f.failed, f.key) end
T.run(8)
for _, e in ipairs({ "SKILL_LINES_CHANGED", "BAG_UPDATE_DELAYED", "TRADE_SHOW", "TRADE_UPDATE", "TRADE_CLOSED", "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE" }) do T.fire(e); T.run(1) end
T.fire("CHAT_MSG_WHISPER", "can you make |Hitem:100|h[x]|h?", "Anna Reed"); T.run(1)
local tt = CreateFrame("GameTooltip", "AloneTip", UIParent)
tt.NumLines = function() return 0 end
for _, fn in ipairs(hooks) do T.try("tooltip", fn, tt, { id = 100 }) end
for _, word in ipairs({ "crafts", "crafters", "crafters linen", "disenchant" }) do SlashCmdList.CONVRGEFOREVER(word); T.run(1) end
for _, p in ipairs(M.pages) do CF.Open("crafts", p.key); T.run(0.2) end
for _, f in ipairs(M.features) do
    for _, o in ipairs(f.options or {}) do if o.kind == "button" then T.try(f.key .. " " .. o.label, o.click, f) end end
end
T.run(2)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.run(1); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
for _, f in ipairs(M.features) do f:Set(false); assert(not f.active, f.key) end
T.run(3)
