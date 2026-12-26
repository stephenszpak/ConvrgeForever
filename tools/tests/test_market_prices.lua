-- before: ConvrgeForeverDB = { modules = { market = true } }
-- What's kept of prices, and how it's read back.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A, M = CF.Market, CF.modules.market
M.running = true
local now, DAY = os.time(), 86400
local clock = now - 30 * DAY
time = function() return clock end
local news = 0
A.OnPrices(function() news = news + 1 end)

assert(A.Price(1) == nil and A.Average(1) == nil and #A.History(1) == 0 and CF.Items.Price(1) == nil)
for i = 1, 30 do clock = now - (30 - i) * DAY; assert(A.Saw(1, 100 + i, 5, 200 + i, "scan")) end
local h = A.History(1)
assert(#h == 21 and h[21][1] == math.floor(now / DAY) and h[21][2] == 130 and h[21][3] == 230 and h[21][4] == 5 and h[1][2] == 110)
local price, at, from = A.Price(1)
assert(price == 130 and at == now and from == "scan")
local usual, days = A.Average(1); assert(usual == 224 and days == 14, usual)
assert(select(2, A.Average(1, 5)) == 5)

-- The same day again: the newest price, no extra day, and a search keeps the scan's usual price
assert(A.Saw(1, 90, 2)); h = A.History(1)
assert(#h == 21 and h[21][2] == 90 and h[21][3] == 230 and h[21][4] == 2 and select(3, A.Price(1)) == "search")
assert(not A.Saw(1, 5, 1, nil, "guild", now - 60) and A.Price(1) == 90)         -- older than ours
-- Nonsense isn't kept
assert(not A.Saw(1, 0, 1) and not A.Saw(1, SECRET, 1) and not A.Saw(nil, 5, 1) and not A.Saw(1, 2 ^ 60, 1) and A.Price(1) == 90)
-- Random suffixes and links
A.Saw("|Hitem:14102::::::523::60|h[x]|h", 777, 1)
assert(A.Price("14102:523") == 777 and A.Price(14102) == nil and A.Price("item:14102::::::523") == 777)
T.run(2); assert(news > 0 and news <= 4)

-- The usual price isn't moved by silly auctions
assert(A.Usual({ { price = 1, quantity = 1 }, { price = 100, quantity = 50 }, { price = 110, quantity = 100 }, { price = 99999, quantity = 1 } }) == 100)
assert(A.Usual({ { price = 100, quantity = 1 }, { price = 999999, quantity = 1 } }) == 100 and A.Usual({}) == nil)

-- For everything else in the addon: ours first, or theirs
Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function() return 5555 end } } }
assert(CF.Items.Price(1) == 90 and select(2, CF.Items.Price(1)) == "Our scans" and CF.Items.Price(2) == 5555)
CF:Feature("market", "scan"):SetOpt("first", "THEIRS")
assert(CF.Items.Price(1) == 5555)
Auctionator = nil; assert(CF.Items.Price(1) == 90)
TSM_API = { GetCustomPriceValue = function(source, item) assert(item == "i:1" or item == "i:2"); if source == "DBMarket" then return 4444 end return nil, "no" end }
assert(CF.Items.Price(2) == 4444 and CF.Items.Price(1) == 4444)
CF:Feature("market", "scan"):SetOpt("first", "OURS"); assert(CF.Items.Price(1) == 90)
TSM_API = nil
assert(ConvrgeForever_GetAuctionPrice(1) == 90 and ConvrgeForever_GetAuctionPrice("|Hitem:14102::::::523::60|h[x]|h") == 777 and ConvrgeForever_GetAuctionPrice("x") == nil)

-- A neutral auction house has prices and a cut of its own
UnitFactionGroup = function(u) if u == "player" then return "Horde", "Horde" end end
T.map = 1434; T.OpenAH()
assert(A.Side() == "Neutral" and A.Cut() == 0.15 and A.Price(1) == nil)
A.Saw(1, 1000, 1); T.ShutAH()
assert(A.Side() == "Horde" and A.Cut() == 0.05 and A.Price(1) == 90)
T.map = 1411

-- Long unseen items go
clock = now - 70 * DAY; A.Saw(50, 10, 1); clock = now
A.Prune(true); assert(A.Price(50) == nil and A.Price(1) == 90)

local function count() local n = 0; A.EachPrice(function() n = n + 1 end); return n end
assert(count() == 2)
-- Compact enough: a whole scan with weeks of history has to load at login
local size = 0
for _, text in pairs(M.db.prices["#70|Horde"]) do size = math.max(size, #text) end
assert(size < 21 * 18 + 12, size)
