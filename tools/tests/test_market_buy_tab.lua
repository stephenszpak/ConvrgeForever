-- before: ConvrgeForeverDB = { modules = { market = true, loot = true } }
-- The Buy tab: opens on what's needed, goes on to the next, and a click never buys what was only just shown.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M, A, ah = CF.modules.market, CF.Market, T.ah
local B = A.Buying
GetMoney = function() return 1000000 end
local function Did(name) local n, last = 0, nil; for _, d in ipairs(ah.did) do if d[1] == name then n, last = n + 1, d end end return n, last end
for _, k in ipairs({ "panel", "buy", "watchList" }) do CF:Feature("market", k):Set(true) end
CF:Feature("loot", "taskList"):Set(true)
CF.Loot.AddToShopping(2589, 12, "Linen Cloth"); CF.Loot.AddToShopping(14102, 1, "Cape"); CF.Loot.AddToShopping(4306, 30, "Silk Cloth")
ah.goods[2589] = { { 50, 5 }, { 60, 100 } }
ah.goods[4306] = { { 20, 100 } }
ah.gear[14102] = { { 700, 0 }, { 900, 0 } }

T.OpenAH(); T.run(1); assert(A.OpenTab("buy")); T.run(1)
local tab
for _, fr in ipairs(T.frames) do if rawget(fr, "offers") and rawget(fr, "many") then tab = fr end end
local function Label() return tab.buy.text:GetText() end
local first = Label()
assert(first:find("Buy 12 for"), first)
assert(#tab.left.data == 3 and tab.left.data[1].mark and tab.upNext:GetText():find("^3 to buy"), tab.upNext:GetText())
assert(not M.db.recentBuys or #M.db.recentBuys == 0)          -- it looked by itself: that's nothing you looked up
assert(tab.offersTitle:GetText() == "Listings (2)" and tab.of:GetText() == "of 105")

-- The quick amounts, and where your limit is
tab.one:Click(); assert(Label():find("Buy 1 ")); tab.twenty:Click(); assert(Label():find("Buy 20 ")); tab.needed:Click(); assert(Label():find("Buy 12 "))
tab.most:SetText("55c"); assert(Label():find("Buy 5 ") and tab.of:GetText() == "of 5" and tab.offers.data[2].rule == "Your limit")
tab.star:Click(); assert(A.Watch.Has(2589) and A.Watch.All()[1].max == 55); tab.star:Click(); assert(not A.Watch.Has(2589))
tab.most:SetText("")

-- Bought in two clicks, and on to the next, which a fast click doesn't buy
T.run(1); tab.buy:Click(); T.run(1); assert(B.State() == "ready"); ConvrgeForeverBuying.yes:Click(); T.run(0.2)
assert(B.Bought(2589) == 12 and tab.sum:GetText():find("^Bought 12 for"), tab.sum:GetText())
assert(tab.bar.part > 0 and tab.left.data[1].dim and tab.left.data[2].mark)
for _ = 1, 100 do if Label():find("Buy 1 for") then break end; T.run(0.05) end
assert(Label():find("Buy 1 for"))
tab.buy:Click(); assert(Did("PlaceBid") == 0, "bought before anybody could read it")
T.run(0.5); tab.buy:Click(); local n, d = Did("PlaceBid"); assert(n == 1 and d[3] == 700)
T.run(2); assert(Label():find("Buy 30 for"), Label())

-- Skip, and nothing left
tab.skip:Click(); T.run(0.5); assert(not tab.right:IsShown() and tab.hint:IsShown())
-- A search that finds no one thing says so, with nothing picked and with something
C_Item.GetItemInfoInstant = function(id) if type(id) == "number" then return id, "", "", "", 134400, 0, 0 end end
tab.box:SetText("cloth"); tab.go:Click(); T.run(1); assert(tab.hint:GetText():find("type the full name"), tab.hint:GetText())
B.Show(4306, 3); T.run(1); assert(Label():find("Buy 3 "))
tab.box:SetText("cloth"); tab.go:Click(); T.run(1); assert(tab.sum:GetText():find("type the full name"))

-- Another visit starts afresh, on what's still needed
T.ShutAH(); T.run(1); T.OpenAH(); T.run(2)
assert(A.TabShown("buy") and Label():find("Buy 30 for") and tab.bar.part == 0, Label())
