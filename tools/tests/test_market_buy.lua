-- before: ConvrgeForeverDB = { modules = { market = true, loot = true } }
-- Buying: two clicks for what stacks, one auction by its number for the rest, and never more than was shown.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M, A = CF.modules.market, CF.Market
local B, ah = A.Buying, T.ah
local gold = 1000000
GetMoney = function() return gold end
local function Did(name) local n, last = 0, nil; for _, d in ipairs(ah.did) do if d[1] == name then n, last = n + 1, d end end return n, last end

-- Money
assert(B.Parse("1g 20s") == 12000 and B.Parse("90s") == 9000 and B.Parse("2") == 20000 and B.Parse("1.5g") == 15000 and B.Parse("1,5") == 15000)
assert(not B.Parse("") and not B.Parse("abc") and not B.Parse("5x") and not B.Parse("0") and not B.Parse("-5"))
assert(B.Parse(B.Coins(123456)) == 123456 and B.Coins(0) == "0c")

-- The cheapest set
local rows = { { price = 5, quantity = 3 }, { price = 6, quantity = 4, mine = true }, { price = 7, quantity = 4, mine = true, others = true }, { price = 9, quantity = 10 } }
local used, n, sum = B.Cheapest(rows, 8, nil); assert(#used == 3 and n == 8 and sum == 15 + 28 + 9)
used, n, sum = B.Cheapest(rows, 100, 7); assert(n == 7 and sum == 43)
used, n, sum = B.Cheapest(rows, 5, nil, true); assert(#used == 2 and used[2].price == 9 and n == 5)

-- Closed: nothing starts
local ok, why = B.Start({ key = 2589, n = 1, total = 5 }); assert(not ok and why)
assert(not B.Look(2589, 1))
T.OpenAH(); T.run(1)
local win
ah.goods[2589] = { { 50, 20 }, { 60, 100 } }

-- Two clicks
local paid
assert(B.Look(2589, 30, nil, function(c, p) paid = { c, p } end)); T.run(1)
win = ConvrgeForeverBuying
assert(win:IsShown() and win.yes.text:GetText():find("Buy 30"), win.yes.text:GetText())
win.yes:Click()
assert(B.State() == "quote" and Did("StartCommoditiesPurchase") == 1 and Did("ConfirmCommoditiesPurchase") == 0)
win.yes:Click(); assert(Did("ConfirmCommoditiesPurchase") == 0)
T.run(0.25); assert(B.State() == "ready")
win.yes:Click(); assert(Did("ConfirmCommoditiesPurchase") == 0, "a double click paid")
T.run(1); win.yes:Click()
local c, last = Did("ConfirmCommoditiesPurchase"); assert(c == 1 and last[2] == 2589 and last[3] == 30)
T.run(0.5); assert(paid and paid[1] == 30 and paid[2] == 1600 and B.Bought(2589) == 30 and not B.State())
T.run(5); assert(not win:IsShown())
T.fire("MAIL_SHOW"); assert(B.Bought(2589) == 0)

-- The price went up between the look and the quote
B.Look(2589, 30); T.run(1)
ah.goods[2589] = { { 60, 120 } }
win.yes:Click(); T.run(1)
assert(not B.State() and Did("ConfirmCommoditiesPurchase") == 1 and win.note:GetText():find("went up"), win.note:GetText())
-- Fewer are left than asked
B.Look(2589, 100); T.run(1)
ah.goods[2589] = { { 60, 10 } }
win.yes:Click(); T.run(1); assert(not B.State() and win.note:GetText():find("faster"))
-- Closing the window takes it back
B.Look(2589, 5); T.run(1); win.yes:Click(); T.run(0.5); assert(B.State() == "ready")
c = Did("CancelCommoditiesPurchase"); win:Hide(); assert(not B.State() and Did("CancelCommoditiesPurchase") == c + 1)
-- So does running out of time
B.Look(2589, 5); T.run(1); ah.quote = 3; win.yes:Click(); T.run(0.5); assert(B.State() == "ready"); T.run(4); assert(not B.State())
ah.quote = nil
-- Another purchase in the game's window: ours is dropped, and its price isn't taken for ours
B.Look(2589, 5); T.run(1); win.yes:Click(); assert(B.State() == "quote")
C_AuctionHouse.StartCommoditiesPurchase(999, 1); assert(not B.State())
T.run(1); assert(Did("ConfirmCommoditiesPurchase") == 1)
-- No answer, a busy auction house, hidden values
B.Look(2589, 5); T.run(1); ah.busy = true; win.yes:Click(); assert(not B.State() and win.note:GetText():find("busy")); ah.busy = nil
B.Look(2589, 5); T.run(1); win.yes:Click(); T.fire("COMMODITY_PRICE_UPDATED", SECRET, SECRET); assert(not B.State())
-- A limit nobody sells under
B.Look(2589, 5, 30); T.run(1); assert(win.note:GetText():find("The cheapest is")); win.yes:Click(); assert(not B.State())
-- A purchase that failed
B.Look(2589, 5); T.run(1); win.yes:Click(); T.run(1); win.yes:Click(); T.fire("COMMODITY_PURCHASE_FAILED"); assert(not B.State() and B.Bought(2589) == 0)
T.run(1)

-- Gold kept back
local f = CF:Feature("market", "buy")
f:SetOpt("reserve", 99); gold = 990100
assert(B.Why(200) and not B.Why(100) and B.Why(990101)); f:SetOpt("reserve", 0)
gold = 100000000

-- One auction, by its number at its buyout; your own is never bought
ah.gear[14102] = { { 700, 523, 1, true }, { 800, 523 }, { 900, 523 } }
B.Look("14102:523", 2); T.run(1)
assert(win.yes.text:GetText():find("Buy 1 "))
win.yes:Click()
c, last = Did("PlaceBid"); assert(c == 1 and last[3] == 800 and last[2] == ah.gear[14102][2].id)
T.run(0.5); assert(B.Bought("14102:523") == 1 and win.yes.text:GetText():find("Buy 1 "))
T.run(0.5); win.yes:Click(); c, last = Did("PlaceBid"); assert(c == 2 and last[3] == 900); T.run(5)
-- Its price isn't what was shown
B.Look("14102:523", 1); T.run(1); ah.gear[14102][2][1] = 5000
win.yes:Click(); assert(Did("PlaceBid") == 2 and win.note:GetText():find("isn't the one shown")); T.run(1)
-- A dear one is asked about again
ah.gear[14102] = { { 60 * 10000, 523 } }
B.Look("14102:523", 1); T.run(1); win.yes:Click(); assert(B.State() == "sure" and Did("PlaceBid") == 2)
T.run(1); win.yes:Click(); assert(Did("PlaceBid") == 3); T.run(5)

-- Finding items
local key, name
local function Got(k, n) key, name = k, n end
B.Find("|Hitem:14102::::::523::60|h[x]|h", Got); assert(key == "14102:523")
B.Find("2589", Got); assert(key == 2589)
C_Item.GetItemInfoInstant = function(id) if type(id) == "number" then return id, "", "", "", 134400, 0, 0 end end
B.Find("item 2589", Got); T.run(1); assert(key == 2589, tostring(name))
B.Find("no such thing", Got); T.run(1); assert(not key and name)
B.Find("", Got); assert(not key and name)

-- The tab
CF:Feature("market", "panel"):Set(true)
assert(not B.Show(2589)); f:Set(true)
CF:Feature("loot", "taskList"):Set(true); CF.Loot.AddToShopping(2589, 12, "Linen Cloth")
ah.goods[2589] = { { 50, 5 }, { 60, 100 } }
assert(A.OpenTab("buy")); T.run(1)
SlashCmdList.CONVRGEFOREVER("buy 2589"); T.run(1)
assert(A.TabShown("buy") and M.db.recentBuys[1] == 2589)
local tab
for _, fr in ipairs(T.frames) do if rawget(fr, "offers") then tab = fr end end
assert(#tab.left.data == 1 and tab.left.data[1].cols[2] == "12"); tab.left.data[1].onClick(); T.run(1)
assert(tab.buy.text:GetText():find("Buy 12"), tab.buy.text:GetText())
tab.offers.data[1].onClick(); assert(tab.buy.text:GetText():find("Buy 5 "))
c = Did("ConfirmCommoditiesPurchase")
T.run(1); tab.buy:Click(); T.run(1); assert(win:IsShown() and B.State() == "ready"); win.yes:Click(); T.run(0.5)
assert(Did("ConfirmCommoditiesPurchase") == c + 1 and B.Bought(2589) == 5); T.run(2); assert(not win:IsShown())
tab.most:SetText("nonsense"); assert(tab.buy.text:GetText() == "Buy")
B.Show("14102:523", 1); T.run(1); assert(#tab.offers.data == 1); tab.offers.data[1].onClick()
-- Closing in the middle: nothing is paid
B.Show(2589, 3); T.run(1); c = Did("ConfirmCommoditiesPurchase"); tab.buy:Click(); T.run(1); T.ShutAH(); T.run(1)
assert(not B.State() and Did("ConfirmCommoditiesPurchase") == c)
f:Set(false); T.run(1)

-- A row shared with your own auctions: your units aren't there to buy.
do
    local used, n, sum = CF_NS.Market.Buying.Cheapest({ { price = 10, quantity = 5, own = 3, mine = true, others = true }, { price = 12, quantity = 9 },
        { price = 11, quantity = 4, own = 4, mine = true, others = true } }, 4)
    assert(n == 4 and sum == 2 * 10 + 2 * 12 and #used == 2, n .. " for " .. sum)
end
