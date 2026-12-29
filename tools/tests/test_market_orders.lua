-- before: ConvrgeForeverDB = { modules = { market = true, loot = true } }
-- Crates, writs and hand-ins: what they cost now, and what they give once seen.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M, A = CF.modules.market, CF.Market
local ah, have = T.ah, {}
C_Item.GetItemCount = function(id) return have[id] or 0 end
CF:Feature("market", "panel"):Set(true)
local f = CF:Feature("market", "crates"); f:Set(true)
SlashCmdList.CONVRGEFOREVER("orders"); T.run(1)
local p; for _, fr in ipairs(T.frames) do if rawget(fr, "gives") then p = fr end end
assert(#p.list.data == 30, #p.list.data)
local function Row(id) for _, r in ipairs(p.list.data) do if r.title:find(id, 1, true) then return r end end end

-- Prices are asked on a click, the cheapest bundle counts, and what you have
T.OpenAH(); T.run(2); assert(#ah.asked == 0)
ah.goods[2447], ah.goods[765], ah.goods[2449] = { { 10, 100 } }, { { 5, 100 } }, { { 30, 100 } }
local function Bare(t) return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function Say(r) return Bare(r.value .. " / " .. r.below) end
local Coins = CF.Loot.Money
assert(Say(Row("248682")) == "no price / " and Row("248682").sub == "5 ways to fill it")
p.prices:Click(); T.run(2)
assert(Say(Row("248682")) == Coins(100) .. " / " and Bare(Row("248682").sub) == "20 Item 765")
have[765] = 15; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Say(Row("248682")) == Coins(100) .. " / " .. Coins(25) .. " to buy", Say(Row("248682")))
-- One you could hand in now is said, but the cheapest stays the one that goes for less
have[2449] = 10; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Row("248682").tag[1] == "Ready" and Say(Row("248682")):find(Coins(25)))
-- Every bundle under the list, the cheapest marked, and another can be picked
Row("248682").onClick(); local w = p.ways.data
assert(#w == 5 and Bare(w[1].cols[1]) == "20 Item 765" and w[1].cols[3]:find("cheapest") and w[1].mark and not w[2].cols[3]:find("cheapest") and w[4].cols[4]:find("no price"))
w[3].onClick(); w = p.ways.data; assert(w[3].mark and not w[1].mark and Bare(w[3].cols[1]) == "10 Item 2449" and not p.buy:IsShown() and p.gives:GetText():find("You have everything"))
Row("248682").onClick(); assert(not p.pick:IsShown())
have[2449] = nil; T.fire("BAG_UPDATE_DELAYED"); T.run(1)
-- What's missing: to the list, or bought in our window
Row("248682").onClick(); assert(p.pick:IsShown() and p.buy.text:GetText():find("Buy 5"), p.buy.text:GetText())
p.shop:Click(); assert(CF.modules.loot.char.tasks.list[1].item == 765 and CF.modules.loot.char.tasks.list[1].want == 20)
p.buy:Click(); T.run(1); assert(ConvrgeForeverBuying:IsShown() and ConvrgeForeverBuying.yes.text:GetText():find("Buy 5") and #ah.did == 0); ConvrgeForeverBuying:Hide()
-- The crates and writs you hold
p.views.Refresh(); have[248683], have[264011] = 1, 2
local function View(i) local _; for _, fr in ipairs(T.frames) do if fr:GetParent() == p.views and fr.value == i then fr:Click() end end end
View("mine"); assert(#p.list.data == 2 and p.list.data[1].title:find("you have"), #p.list.data)
View("writs"); assert(#p.list.data == 172 or #p.list.data == 174, #p.list.data)
View("handins"); assert(#p.list.data > 20 and Row("Additional Runecloth"))
local cloth = 0; for _, r in ipairs(p.list.data) do if r.title == "Additional Runecloth" then cloth = cloth + 1 end end; assert(cloth == 4, cloth)
Row("Heavy Grinding Stone").onClick(); assert(p.gives:GetText():find("Classic reward") and p.gives:GetText():find("250"))

-- What a crate gives is learned from the hand-in
GetQuestID, GetTitleText = function() return 777 end, function() return "A crate" end
GetNumQuestItems, GetNumQuestRewards, GetRewardMoney = function() return 1 end, function() return 1 end, function() return 4200 end
GetQuestItemInfo = function(kind) if kind == "required" then return "Crate", 1, 1, 1, true, 248765 end return "Bag", 1, 2, 1, true, 5555 end
T.fire("QUEST_PROGRESS"); T.fire("QUEST_COMPLETE")
T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "Reputation with Durotar Supply and Logistics increased by 300.")
T.fire("QUEST_TURNED_IN", 777, 0, 4200); T.run(2)
local r = M.db.orderRewards.s248765; assert(r and r.money == 4200 and r.items[5555] == 2 and r.rep["Durotar Supply and Logistics"] == 300)
View("crates"); Row("248682").onClick(); assert(p.gives:GetText():find("300 Durotar") and p.gives:GetText():find("5555"), p.gives:GetText())
-- Other quests and hidden messages leave nothing behind
GetQuestItemInfo = function() return "x", 1, 1, 1, true, 5 end
T.fire("QUEST_PROGRESS"); T.fire("QUEST_COMPLETE"); T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", SECRET); T.fire("QUEST_TURNED_IN", 777, 0, 0); T.run(2)
local n = 0; for _ in pairs(M.db.orderRewards) do n = n + 1 end; assert(n == 1)
-- A writ, with the message after it
GetQuestID = function() return 94212 end; GetNumQuestRewards = function() return 0 end
T.fire("QUEST_PROGRESS"); T.fire("QUEST_COMPLETE"); T.fire("QUEST_TURNED_IN", 94212, 0, 0); T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "Reputation with Anvil increased by 25."); T.run(2)
assert(M.db.orderRewards.q94212.rep.Anvil == 25)
T.ShutAH(); f:Set(false); assert(not f.active)
