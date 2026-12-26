-- before: ConvrgeForeverDB = { modules = { crafts = true, stash = false, loot = false, map = false, consumes = false, qol = false, progress = false } }
-- The craft queue: what it takes, in which order, counting down, the shopping list and buying at vendors.
local CF = CF_NS
-- 7001 bag = 2 bolts + 1 thread; 7002 bolt = 3 cloth; 7003 and 7004 turn into each other; 7005 is an enchant
local fake = { SOLD = "", [197] = "7001~9001~1~100~120~140~~~9002:2+9101:1~t!;7002~9002~1~50~60~80~~~9100:3~t!;"
    .. "7003~9003~1~1~2~3~~~9004:3~t!;7004~9004~3~1~2~3~~~9003:1~t!", [333] = "7005~~1~1~2~3~~~765:2~t!" }
wipe(CF.RECIPES)
for k, v in pairs(fake) do CF.RECIPES[k] = v end
local bags, bank, money, known = { [9100] = 10, [9101] = 5 }, {}, 100000, { [7001] = true, [7002] = true, [7003] = true, [7004] = true }
C_Item.GetItemCount = function(id, all) id = tonumber(id) or id; return (bags[id] or 0) + (all and bank[id] or 0) end
IsPlayerSpell = function(id) return known[id] or false end
GetMoney = function() return money end
GetMoneyString = function(c) return c .. "c" end
C_Container.GetContainerNumFreeSlots = function(b) return b == 0 and 10 or 0, 0 end
local line, made, opened = 0, {}, {}
C_TradeSkillUI = {
    GetBaseProfessionInfo = function() return { professionID = line } end, GetRemainingRecasts = function() return 0 end,
    OpenTradeSkill = function(l) opened[#opened + 1] = l; line = l; return true end, OpenRecipe = function(id) opened[#opened + 1] = id end,
    CraftRecipe = function(id, n) made[#made + 1] = id .. "x" .. n end,
}
function HandleModifiedItemClick() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local K, L = CF.Crafts, CF.Loot
local Q = K.Queue
local f = CF:Feature("crafts", "queue")
assert(Q.Add(7001, 2) == false, "saved, but nobody sees it")
f:Set(true); assert(f.active and not f.failed); T.run(1)
local function Plan()
    local out, steps, lacks = {}, Q.Plan()
    for _, s in ipairs(steps) do out[#out + 1] = (s.auto and "+" or "") .. s.r.id .. " " .. s.can .. "/" .. s.n end
    for _, x in ipairs(lacks) do out[#out + 1] = "-" .. x.item .. ":" .. x.n .. (x.bank > 0 and "b" .. x.bank or "") end
    return table.concat(out, " ")
end
local function Is(want) T.fire("BAG_UPDATE_DELAYED"); T.run(1); local got = Plan(); assert(got == want, "want " .. want .. "\ngot  " .. got) end
Is("+7002 3/4 7001 0/2 -9100:2")
bank[9100] = 1; Is("+7002 3/4 7001 0/2 -9100:1b1")
f:SetOpt("bank", false); Is("+7002 3/4 7001 0/2 -9100:2")
f:SetOpt("own", false); Is("7001 0/2 -9002:4")
f:SetOpt("own", true); f:SetOpt("bank", true)

-- The first click opens the profession, the next one crafts what the bags allow
f.craft:Click(); assert(opened[1] == 197 and #made == 0)
f.craft:Click(); assert(made[1] == "7002x3", tostring(made[1]))
Q.Add(7002, 5)
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7002)
assert(Q.List()[2].n == 5, "bolts for the bags aren't the ones asked for")
bags[9002], bags[9100] = 4, 0; T.fire("UPDATE_TRADESKILL_CAST_STOPPED", false); T.run(2)
Is("7001 2/2 7002 0/5 -9100:14b1")
f.craft:Click(); assert(made[2] == "7001x2")
T.fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "x", 7001); T.fire("UNIT_SPELLCAST_SUCCEEDED", SECRET, SECRET, SECRET)
assert(Q.List()[1].n == 2)
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7001); assert(Q.List()[1].n == 1)
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7001); assert(#Q.List() == 1 and Q.List()[1].id == 7002)
T.combat = true; f.craft:Click(); T.combat = false; assert(#made == 2)

-- Two recipes that make each other's reagent don't go round in circles
Q.Clear(); Q.Add(7003, 1); Is("7003 0/1 -9004:3")
-- An enchant is shown in the window, not started
Q.Clear(); Q.Add(7005, 1); known[7005] = true; bags[765] = 2; Is("7005 1/1")
f.craft:Click(); f.craft:Click(); assert(opened[#opened] == 7005 and #made == 2)

-- The shopping list: never asked for twice, never lowered
Q.Clear(); Q.Add(7001, 2); bags[9002] = 0; f:SetOpt("own", false); Is("7001 0/2 -9002:4")
f.small[2]:Click(); f.small[2]:Click()
local list = CF.modules.loot.char.tasks.list
assert(#list == 1 and list[1].item == 9002 and list[1].want == 4)
assert(L.AddToShopping(9002, 1) == 4 and #L.ShoppingMissing() == 0, "off")

-- At a vendor who sells bolts and thread, two at a time
local shopItems, bought = { { 9002, 50, 2 }, { 9101, 10, 1 } }, {}
C_Item.GetItemInfo = function(id) return "Item " .. id, "|Hitem:" .. id .. "|h[x]|h", 1, 1, 1, "", "", 20, "", 1, 1 end
GetMerchantNumItems = function() return #shopItems end
GetMerchantItemInfo = function(i) local x = shopItems[i]; return "x", 1, x[2], x[3], -1, true, true, false end
GetMerchantItemID = function(i) return shopItems[i][1] end
GetMerchantItemLink = function(i) return "|Hitem:" .. shopItems[i][1] .. "|h[x]|h" end
GetMerchantItemMaxStack = function() return 20 end
BuyMerchantItem = function(i, n)
    local x = shopItems[i]
    n = n or x[3]
    bought[#bought + 1] = x[1] .. "x" .. n
    money, bags[x[1]] = money - n / x[3] * x[2], (bags[x[1]] or 0) + n
end
local v = CF:Feature("crafts", "vendorBuy")
v:Set(true)
T.fire("MERCHANT_SHOW"); T.run(2)
assert(#bought == 0 and v.sheet:IsShown() and v.sheet.buy.text:GetText() == "Buy for 1s", v.sheet.buy.text:GetText())
shopItems[1][2] = 60; v.sheet.buy:Click(); T.run(1); assert(#bought == 0, "the price went up: ask again")
v.sheet.buy:Click(); T.run(3)
assert(#bought == 1 and bought[1] == "9002x4" and money == 100000 - 120 and not v.sheet:IsShown())
T.fire("MERCHANT_CLOSED")
-- By itself only when it's allowed to, and under the limit
v:SetOpt("auto", true); bags[9002] = 0; shopItems[1][2] = 6000
T.fire("MERCHANT_SHOW"); T.run(3); assert(#bought == 1, "over a gold"); T.fire("MERCHANT_CLOSED")
shopItems[1][2] = 50; T.shift = true; T.fire("MERCHANT_SHOW"); T.run(3); assert(#bought == 1); T.fire("MERCHANT_CLOSED"); T.shift = nil
T.fire("MERCHANT_SHOW"); T.run(3); assert(#bought == 2); T.fire("MERCHANT_CLOSED")

-- Where herbs grow, counted from the map's own list
local zones
CF.Map.ZONE_LEVELS = { [1411] = { 1, 10 }, [1413] = { 10, 25 } }
CF.Map.Nodes.Spots = function(map) return map == 1411 and { { nodes = { { name = "Silverleaf" } } } } or { { nodes = { { name = "Silverleaf" } } }, { nodes = { { name = "Silverleaf" } } } } end
K.Gather.Zones(765, function(l) zones = l end); assert(not zones); T.run(2)
assert(#zones == 2 and zones[1].map == 1413 and zones[1].n == 2)
UnitLevel = function() return 5 end
K.Gather.Zones(765, function(l) zones = l end); assert(zones[1].map == 1411, "zones above you come last")
local shown; C_Map.OpenWorldMap = function(m) shown = m end
K.ItemClick(765); assert(shown == 1411)
assert(not K.Gather.Node(9100))

-- The window, its tooltips and the command
SlashCmdList.CONVRGEFOREVER("crafts queue"); assert(f.list.frame:IsShown())
for _, r in ipairs(f.list.rows) do if r:IsShown() then r:GetScript("OnEnter")(r) end end
f.list.rows[2]:Click("RightButton"); assert(Q.List()[1].n == 1)
SlashCmdList.CONVRGEFOREVER("queue clear"); assert(#Q.List() == 0)
CF.Open("crafts", "window"); T.run(1)
f:Set(false); v:Set(false); assert(not f.list.frame:IsShown())
