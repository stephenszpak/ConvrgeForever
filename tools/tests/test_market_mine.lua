-- before: ConvrgeForeverDB = { modules = { market = true } }
-- Your auctions: who is cheaper, and one click takes back one.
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
local Mine, S = A.Mine, A.Sell
-- Equal prices come lumped together: what's ours in there isn't counted
local me = { id = 1, key = 5, qty = 10, each = 100 }
local function State(offers, list, allowed) local s, ahead, same = Mine.State(me, offers, list, allowed); return s .. " " .. ahead .. " " .. same end
assert(State({ { price = 100, quantity = 10, mine = true } }) == "lowest 0 0")
assert(State({ { price = 100, quantity = 25, mine = true, others = true } }) == "matched 0 15")
assert(State({ { price = 90, quantity = 3 }, { price = 100, quantity = 10, mine = true } }) == "undercut 3 0")
assert(State({ { price = 90, quantity = 3 }, { price = 100, quantity = 10, mine = true } }, nil, 5) == "close 3 0")
assert(State({ { price = 90, quantity = 4, mine = true }, { price = 100, quantity = 10, mine = true } }, { me, { id = 2, key = 5, qty = 4, each = 90 } }) == "lowest 0 0")
assert(State({}) == "lowest 0 0")

On("panel")
local sell, f = On("sell"), On("myAuctions")
local function Own(id, item, n, price, more)
    local o = { auctionID = id, itemKey = { itemID = item, itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0 }, itemLink = "|Hitem:" .. item .. "|h[Item]|h",
        status = 0, quantity = n, timeLeftSeconds = 7200, buyoutAmount = price }
    for k, v in pairs(more or {}) do o[k] = v end
    T.ah.owned[#T.ah.owned + 1] = o
end
Own(11, 2589, 20, 100)
Own(12, 4306, 5, 200)
Own(13, 2592, 1, 300, { bidder = "Player-1", bidAmount = 250 })
Own(14, 2592, 2, 1000, { status = 1 })
T.ah.goods[2589] = { { 90, 7 }, { 100, 20, true } }
T.ah.goods[4306] = { { 200, 5, true }, { 210, 5 } }
T.ah.goods[2592] = { { 100, 1 }, { 300, 1, true } }
T.ah.goods[2589][2].id, T.ah.goods[4306][1].id = 11, 12

T.OpenAH(); T.run(1); assert(A.OpenTab("mine")); T.run(2)
assert(#Mine.list == 4 and Mine.known and Mine.list[4].sold)
local n, value, sold, coming = Mine.Totals()
assert(n == 3 and value == 2000 + 1000 + 300 and sold == 1 and coming == 1900)
assert(Mine.Next() == nil)
local function Did() local k = 0; for _, d in ipairs(T.ah.did) do if d[1] == "CancelAuction" then k = k + 1 end end return k end
Mine.Cancel(); assert(Did() == 0)

-- Nothing is asked before the click
local function Asked() local k = 0; for _, a in ipairs(T.ah.asked) do if a[1] == "SendSearchQuery" then k = k + 1 end end return k end
assert(Asked() == 0)
Mine.Check(); T.run(4); assert(Asked() == 3, Asked())
local by = {}
for _, a in ipairs(Mine.list) do by[a.id] = a end
assert(by[11].state == "undercut" and by[11].ahead == 7 and by[12].state == "lowest" and by[13].state == "undercut" and by[14].state == nil)
assert(Mine.Next().id == 11)            -- the one with a bid is left alone unless it's picked

-- Allowed ahead
f:SetOpt("allowed", 7); assert(Mine.Next() == nil); f:SetOpt("allowed", 0); assert(Mine.Next().id == 11)

-- It changed since the button was drawn: nothing happens
T.ah.owned[1].quantity = 19; Mine.Cancel(); assert(Did() == 0)
T.ah.owned[1].quantity = 20; Mine.Read(); f:SetOpt("allowed", 0)

-- One click, one auction
Mine.Cancel(); Mine.Cancel(); assert(Did() == 1); T.run(2)
assert(#Mine.list == 3 and S.Waiting()[2589].n == 20 and Mine.Next() == nil)

-- The button on a line takes back that one, as it stands there
Own(16, 777, 3, 50); Mine.Read(); f:SetOpt("allowed", 0); local rows, before16 = Mine.page.list.data, Did()
for _, r in ipairs(rows) do if r.title:find("777") then assert(r.button[1] == "Cancel"); r.button[2]() end end
assert(Did() == before16 + 1); T.run(2); for _, a in ipairs(Mine.list) do assert(a.id ~= 16) end; T.ah.did = { T.ah.did[1] }

-- One with a bid, picked: it costs money, so that's asked
C_AuctionHouse.GetCancelCost = function(id) return id == 13 and 12 or 0 end
Mine.picked[13] = true; f:SetOpt("allowed", 0)
T.popups = {}; Mine.Cancel(); assert(Did() == 1 and #T.popups == 1)
T.popups[1].data(); assert(Did() == 2); T.run(2); assert(#Mine.list == 2 and next(Mine.picked) == nil)

-- What came back is at the top of the Sell tab
local bag = { { 2589, 20 }, { 999, 1 } }
C_Container.GetContainerNumSlots = function(b) return b == 0 and 2 or 0 end
C_Container.GetContainerItemInfo = function(b, s) return b == 0 and bag[s] and { itemID = bag[s][1], stackCount = bag[s][2], isBound = false, isLocked = false, hyperlink = "|Hitem:" .. bag[s][1] .. "|h[Item]|h" } or nil end
C_Container.GetContainerItemID = function(b, s) return b == 0 and bag[s] and bag[s][1] end
ItemLocation = { CreateFromBagAndSlot = function(_, b, s) return { bagID = b, slotIndex = s } end }
A.Saw(999, 999999, 1)
A.OpenTab("sell"); T.run(1)
assert(S.list[1].key == 2589 and S.list[1].back and S.Waiting()[2589].back)
bag[1] = nil; assert(S.Waiting()[2589] == nil)      -- gone some other way

-- The key: not for what the button only just started to say
A.OpenTab("mine"); T.run(3)
Mine.picked[12] = true; Mine.Read(); f:SetOpt("allowed", 1); local before = Did()
ConvrgeForeverMarketCancel:Click(); assert(Did() == before)
T.run(0.5); ConvrgeForeverMarketCancel:Click(); assert(Did() == before + 1); T.run(2)
Own(15, 2592, 1, 300); A.OpenTab("sell")

-- Checked by itself on opening, and closing in the middle of a check
f:SetOpt("autoCheck", true); before = Asked()
A.OpenTab("mine"); T.run(3); assert(Asked() > before)
Mine.Check(); T.ShutAH(); T.run(1); assert(#Mine.list == 0 and not A.TabShown("mine"))
f:Set(false)
