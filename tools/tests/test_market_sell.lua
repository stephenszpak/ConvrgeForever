-- before: ConvrgeForeverDB = { modules = { market = true } }
-- Selling: prices by the rules, one auction for one click, and asking before a bad one.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A = CF.Market
local function On(key, opts)
    local f = CF:Feature("market", key)
    f:Set(true)
    for k, v in pairs(opts or {}) do f:SetOpt(k, v) end
    assert(f.active and not f.failed, key)
    return f
end
local S = A.Sell

-- Money
assert(S.Money(12005) == "1g 20s 5c" and S.Money(0) == "0c" and S.Money(10000) == "1g")
for text, copper in pairs({ ["1g 20s 5c"] = 12005, ["1.5"] = 15000, ["1,5g"] = 15000, ["80s"] = 8000, ["7"] = 70000, ["3c"] = 3 }) do
    assert(S.ReadMoney(text) == copper, text)
end
for _, text in ipairs({ "", "abc", "5c 1g", "1g2g", "-5s", "." }) do assert(S.ReadMoney(text) == nil, text) end

-- The rules
local list = { { price = 100, quantity = 5 }, { price = 120, quantity = 50 } }
local function P(offers, o) return (S.Suggest(offers, o)) end
assert(P(list, { mode = "match" }) == 100)
assert(P(list, { mode = "percent", percent = 5 }) == 95 and P(list, { mode = "amount", amount = 7 }) == 93)
assert(P({ { price = 10, quantity = 1 } }, { mode = "percent", percent = 1 }) == 9)         -- always really below
assert(P({ { price = 1, quantity = 1 } }, { mode = "amount", amount = 5 }) == 1)            -- never nothing
assert(P({ { price = 1000, quantity = 1 } }, { mode = "percent", percent = 1, step = 100 }) == 900)
local own = { { price = 100, quantity = 5, mine = true }, { price = 120, quantity = 50 } }
assert(P(own, { mode = "percent", percent = 5, matchOwn = true }) == 100 and P(own, { mode = "percent", percent = 5, matchOwn = false }) == 95)
local lone = { { price = 10, quantity = 1 }, { price = 100, quantity = 200 }, { price = 101, quantity = 9 }, { price = 102, quantity = 9 } }
assert(P(lone, { mode = "match", skipLone = true, gap = 30 }) == 100 and P(lone, { mode = "match" }) == 10)
lone[1].quantity = 80; assert(P(lone, { mode = "match", skipLone = true, gap = 30 }) == 10)         -- too many to look past
assert(P({}, { usual = 77, last = 50 }) == 77 and P({}, { last = 50 }) == 50 and P({}, { seen = 40 }) == 40 and P({}, {}) == nil)
assert(P(list, { mode = "match", floor = 150 }) == 150)

-- The bags
local bag = {
    [1] = { itemID = 2589, n = 20 }, [2] = { itemID = 2589, n = 15 }, [3] = { itemID = 7005, n = 1 },
    [4] = { itemID = 500, n = 2, bound = true }, [5] = { itemID = 14102, n = 1, link = "|Hitem:14102::::::523::60|h[Cape of the Owl]|h" },
    [6] = { itemID = 4306, n = 10 },
}
C_Container.GetContainerNumSlots = function(b) return b == 0 and 8 or 0 end
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bag[s]
    return i and { itemID = i.itemID, stackCount = i.n, isBound = i.bound or false, isLocked = i.locked or false, quality = 1, iconFileID = 1,
        hyperlink = i.link or "|Hitem:" .. i.itemID .. "|h[Item]|h" } or nil
end
C_Container.GetContainerItemID = function(b, s) local i = b == 0 and bag[s]; return i and i.itemID end
ItemLocation = { CreateFromBagAndSlot = function(_, b, s) return { bagID = b, slotIndex = s } end }
C_AuctionHouse.GetAvailablePostCount = function(loc)
    local n = 0
    for _, i in pairs(bag) do if i.itemID == bag[loc.slotIndex].itemID then n = n + i.n end end
    return n
end
C_Item.GetItemInfo = function(id)
    local n = tonumber(id) or tonumber(tostring(id):match("item:(%d+)"))
    return "Item " .. n, "|Hitem:" .. n .. "|h[Item]|h", 1, 1, 1, "", "", 20, "", 134400, 25
end
T.ah.gear[14102] = { { 900, 523 }, { 700, 524 } }
T.ah.goods[2589] = { { 100, 5 }, { 120, 50 } }
T.ah.goods[4306] = { { 20, 5 } }        -- less than what a vendor leaves
T.ah.deposit = 1
A.Saw(2589, 110, 40)

On("panel")
local f = On("sell", { mode = "match" })
T.OpenAH(); T.run(1); assert(A.TabShown("sell") or A.OpenTab("sell"))
local function Did(name) local n, last = 0; for _, d in ipairs(T.ah.did) do if d[1] == name then n, last = n + 1, d end end return n, last end
assert(#S.list == 4, #S.list)           -- the bound one isn't there, two stacks are one line
assert(S.list[1].key == 2589 and S.list[1].n == 35 and S.list[#S.list].key == 7005 and S.list[#S.list].why)

-- It opens on the first one, with all there is of it, for 8 hours, and all stays all when more comes in
assert(S.form and S.form.e.key == 2589 and S.form.qty == 35 and S.form.times == 1 and S.form.dur == 2)
assert(S.page.bar.text:GetText():find("posted of") and S.page.offersTitle:GetText() == "Listings (2)" and S.page.offers.data[2].rule == "Your price")
bag[2].n = 18; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(S.form.qty == 38)
S.page.twenty:Click(); assert(S.form.qty == 20 and not S.page.times:IsShown()); S.page.one:Click(); assert(S.page.times:IsShown())
bag[2].n = 15; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(S.form.qty == 1); S.page.max:Click(); assert(S.form.qty == 35)

-- Pick one, see what others ask, post it: one click, one auction, and on to the next
S.Select(2589); assert(S.form.asking and S.form.price == nil)
S.Post(); assert(Did("PostCommodity") == 0)
T.run(1)
local box = A.Sell.page.price
assert(box:GetText() == "1s" and not S.form.typed)
for _, b in ipairs(box.boxes) do b._scripts.OnTextChanged(b, false) end; assert(not S.form.typed)       -- the game tells about our own text later
box:SetText("2s"); assert(S.form.typed and S.form.price == 200)
S.Select(2589); T.run(1); assert(not S.form.typed and box:GetText() == "1s")
assert(S.form.price == 100 and S.form.qty == 35 and #S.form.offers == 2)
f:SetOpt("mode", "amount"); f:SetOpt("amount", 1); assert(S.form.price == 99)
S.Post(); S.Post()
local n, d = Did("PostCommodity")
assert(n == 1 and d[4] == 35 and d[5] == 99 and d[3] == 2, n)        -- all of it, for 8 hours
bag[1], bag[2] = nil, nil
T.run(1)
assert(S.form and S.form.e.key ~= 2589 and CF.db.market.sold[2589].price == 99)
assert(S.Deposit(T.ah.nextID) == 35 * 2)
T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(#S.list == 3 and S.Has(2589) == 0)

-- Below what a vendor pays the rules stop at the vendor's price; lower only after a question
S.Select(4306); T.run(1)
assert(S.form.price == 27, S.form.price)        -- 25 after the auction house's 5%
S.form.price, S.form.typed = 20, true
T.popups = {}
S.Post(); assert(Did("PostCommodity") == 1 and #T.popups == 1)
-- Changed meanwhile: yes to something else isn't a yes
S.form.price = 19; T.popups[1].data(); assert(Did("PostCommodity") == 1)
S.form.price = 20; T.popups[1].data(); assert(Did("PostCommodity") == 2)
T.run(1)

-- Far below the usual price
A.Average = function() return 1000, 5 end
S.Select(4306); T.run(1); S.form.price, S.form.typed = 500, true
T.popups = {}; S.Post(); assert(#T.popups == 1)
f:SetOpt("askBad", false); T.popups = {}; T.ah.warn = true
n = Did("PostCommodity"); S.Post(); assert(#T.popups == 0 and Did("PostCommodity") == n + 1 and Did("ConfirmPostCommodity") == 0 and S.form.confirm)
S.Post(); assert(Did("ConfirmPostCommodity") == 1); T.ah.warn = nil; T.run(1)
f:SetOpt("askBad", true)
A.Average = function() end

-- Several auctions of it, one click each
S.Select(4306); T.run(1); S.form.qty, S.form.times, S.form.price, S.form.typed = 4, 2, 30, true
n = Did("PostCommodity")
S.Post(); T.run(1); assert(S.form.e.key == 4306 and S.form.times == 1 and S.form.price == 30)
S.Post(); T.run(1); assert(Did("PostCommodity") == n + 2)
assert(CF.db.market.sold[4306].times == 2 and CF.db.market.sold[4306].n == 4)

-- Skipped without a post; the three quick amounts; what went out on this visit
n = Did("PostCommodity"); S.Select(4306); T.run(1); S.page.one:Click(); assert(S.form.qty == 1 and S.form.times == S.form.e.n); S.page.max:Click(); assert(S.form.times == 1 and S.form.qty == S.form.e.n)
assert(S.form.dur == 2)
S.page.skip:Click(); T.run(1); assert(not (S.form and S.form.e.key == 4306) and Did("PostCommodity") == n and S.visit.n > 0)

-- Gear with a suffix goes by its own price, with a bid if you like
f:SetOpt("bid", true); f:SetOpt("mode", "match")
S.Select("14102:523"); T.run(1)
assert(S.form.price == 900 and S.form.bid == 720 and not S.form.e.commodity)
S.Post(); n, d = Did("PostItem"); assert(n == 1 and d[4] == 1 and d[5] == 720 and d[6] == 900); T.run(1)

-- Protected ones are asked about by name, gone ones aren't posted, kept ones aren't shown
S.Select(7005); T.run(1); S.form.price, S.form.typed = 5000, true
T.popups = {}; n = Did("PostCommodity"); S.Post(); assert(#T.popups == 1 and Did("PostCommodity") == n)
bag[3].locked = true; T.popups[1].data(); assert(Did("PostCommodity") == n and S.form.trouble)
bag[3].locked = nil
CF.Protect.Keep(4306, true); S.Read(); for _, e in ipairs(S.list) do assert(e.key ~= 4306) end
CF.Protect.Keep(4306, false); T.run(1)

-- Nobody answers the post: said so, and it can be tried again
S.Select(4306); T.run(1); S.form.price, S.form.typed = 40, true
local real = C_AuctionHouse.PostCommodity
C_AuctionHouse.PostCommodity = function() return false end
S.Post(); assert(S.form.posting); T.run(11); assert(not S.form.posting and S.form.trouble)
C_AuctionHouse.PostCommodity = real

-- The key only with its option; busy means nothing is sent
n = Did("PostCommodity"); ConvrgeForeverMarketPost:Click(); assert(Did("PostCommodity") == n)
f:SetOpt("postKey", true); T.run(1); T.ah.busy = true; ConvrgeForeverMarketPost:Click(); assert(Did("PostCommodity") == n)
T.ah.busy = nil
S.form.price = 41; ConvrgeForeverMarketPost:Click(); ConvrgeForeverMarketPost:Click(); assert(Did("PostCommodity") == n)     -- only just shown
T.run(1); ConvrgeForeverMarketPost:Click(); assert(Did("PostCommodity") == n + 1); T.run(1)

-- More than there is
S.Select(4306); T.run(1); S.form.price, S.form.qty = 40, 99
assert(S.Problem(S.form):find("only have"))
T.ShutAH(); assert(S.form == nil and not A.TabShown("sell"))
f:Set(false)
