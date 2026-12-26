-- before: ConvrgeForeverDB = { modules = { bags = true, stash = false, gold = false, lfg = false, bg = false, turnin = false, gear = false, consumes = false, played = false, carrot = false, class = false, fishing = false } }; BankFrame = CreateFrame("Frame", "BankFrame", UIParent); BankFrame:Hide()
-- Bag windows with every other module off: they use parts of Loot, Everyday and Stash.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M = CF.modules.bags
assert(M.running)
for key, m in pairs(CF.modules) do assert(key == "bags" or not m.running, key .. " is on") end
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemInfo = function(b, s) if b == 0 and s < 5 then return { itemID = 100 + s, stackCount = s, quality = 0, hyperlink = "|Hitem:" .. 100 + s .. "|h[x]|h", iconFileID = 1 } end end
C_Container.GetContainerItemID = function(b, s) if b == 0 and s < 5 then return 100 + s end end
for _, f in ipairs(M.features) do f:Set(true); assert(f.active and not f.failed, f.key) end
T.run(8)
CF.Bags.OpenBags(); T.run(2)
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYER_MONEY", "PLAYER_EQUIPMENT_CHANGED", "MERCHANT_SHOW", "MERCHANT_CLOSED", "GUILDBANKFRAME_OPENED",
    "GUILDBANKFRAME_CLOSED", "QUEST_LOG_UPDATE" }) do T.fire(e); T.run(1) end
T.fire("BAG_UPDATE", 0); T.run(1)
for _, word in ipairs({ "bags", "bank", "bags nonsense" }) do SlashCmdList.CONVRGEFOREVER(word); T.run(1) end
for _, p in ipairs(M.pages) do CF.Open("bags", p.key); T.run(0.2) end
for _, f in ipairs(M.features) do
    for _, o in ipairs(f.options or {}) do if o.kind == "button" then T.try(f.key .. " " .. o.label, o.click, f) end end
end
T.run(2)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.fire("BAG_UPDATE", 0); T.run(1); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
for _, f in ipairs(M.features) do f:Set(false); assert(not f.active, f.key) end
T.run(3)
