-- before: ConvrgeForeverDB = { modules = { market = true } }
-- The line for questions to the auction house.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A = CF.Market
CF.modules.market.running = true
local ah = T.ah
local got, why = nil, nil
local function Ask(key, more)
    got, why = nil, nil
    local def = { key = key, done = function(r) got = r end, failed = function(w) why = w end }
    for k, v in pairs(more or {}) do def[k] = v end
    return A.Ask(def)
end
local function Asked(name) local n = 0; for _, a in ipairs(ah.asked) do if a[1] == name then n = n + 1 end end return n end

-- Closed
Ask(2589); T.run(0.5)
assert(why == "closed" and not A.Open() and not A.Busy())

-- What stacks: sorted, whose they are, and the price is remembered
T.OpenAH()
ah.goods[2589] = { { 50, 20 }, { 40, 5, true }, { 45, 10, true, true } }
Ask(2589); assert(A.Busy()); T.run(1)
assert(#got == 3 and got[1].price == 40 and got[1].mine and not got[1].others and got[2].mine and got[2].others and not got[3].mine and got[3].others and not A.Busy())
assert(A.Price(2589) == 40 and select(3, A.Price(2589)) == "search")

-- A recipe is listed under a level of its own. By the key from the bags, by an answer under another key than we
-- asked with, or found by name: all of its auctions come back every time
C_Item.GetItemInfo = function(id) return "Item " .. id end
local function Recipe(id) ah.leveled[id] = 47; ah.gear[id] = { { 1799, nil, 1 }, { 1850, nil, 1 } } end
for id = 8395, 8399 do Recipe(id) end
Ask(8395, { itemKey = { itemID = 8395, itemLevel = 47, itemSuffix = 0, battlePetSpeciesID = 0 } }); T.run(1)
assert(got and #got == 2 and got[1].price == 1799 and got[1].id and Asked("SendBrowseQuery") == 0)
Ask(8395); T.run(1); assert(got and #got == 2, "the level is remembered")
ah.lenient = true; Ask(8396); T.run(1); assert(got and #got == 2 and Asked("SendBrowseQuery") == 0); ah.lenient = nil
Ask(8397); T.run(6); assert(got and #got == 2 and got[1].id and Asked("SendBrowseQuery") == 1, why)
ah.silent[8398] = true
Ask(8398, { summary = true }); T.run(12); assert(got and #got == 1 and got[1].summary and got[1].price == 1799 and got[1].quantity == 2, why)
Ask(8398); T.run(25); assert(why == "no response" and not got, "one that buys needs the real auctions")
ah.gear[8399] = {}; Ask(8399); T.run(8); assert(got and #got == 0, "nobody sells it")
for id = 8395, 8399 do ah.leveled[id], ah.gear[id], ah.silent[id] = nil, nil, nil end

-- Several pages
ah.page = 10
ah.goods[100] = {}
for i = 1, 35 do ah.goods[100][i] = { 100 + i, 1 } end
Ask(100); T.run(2)
assert(#got == 35 and got[35].price == 135 and not got.more)
Ask(100, { pages = 2 }); T.run(2)
assert(#got == 20 and got.more)

-- Gear: only that suffix, bids left out, every suffix seen is remembered
ah.gear[14102] = { { 900, 523 }, { 700, 524 }, { nil, 523, 1, false, 20, 5 }, { 800, 523, 1, true }, { 1200 } }
Ask("14102:523"); T.run(1)
assert(#got == 2 and got[1].price == 800 and got[1].mine and got[1].link)
assert(A.Price("14102:524") == 700 and A.Price(14102) == 1200)
Ask(14102); T.run(1); assert(#got == 1)
Ask(14102, { any = true }); T.run(1); assert(#got == 4 and got[1].key == "14102:524")

-- Nothing on sale is an answer too
ah.goods[7] = {}
Ask(7); T.run(1); assert(got and #got == 0)

-- The game doesn't know the item yet; others go first meanwhile
ah.unknown[2589] = true
Ask(2589); T.run(1); assert(not got)
local other
A.Ask({ key = 100, done = function(r) other = r end }); T.run(2); assert(other and not got)
T.LearnItem(2589); T.run(1); assert(#got == 3)

-- No answer: asked twice, then given up, and the line goes on
ah.silent[8] = true; ah.goods[8] = { { 1, 1 } }
local before = Asked("SendSearchQuery")
Ask(8); other = nil
A.Ask({ key = 100, done = function(r) other = r end }); T.run(20)
assert(why == "no response" and other and Asked("SendSearchQuery") == before + 3)

-- The game takes no questions for a while
ah.busy = true; before = #ah.asked
Ask(100); T.run(3); assert(#ah.asked == before and not got)
ah.busy = nil; T.fire("AUCTION_HOUSE_THROTTLED_SYSTEM_READY"); T.run(1); assert(got)

-- Jumping the line, taking one back, holding
local order = {}
local function Note(key, first) return A.Ask({ key = key, first = first, done = function() order[#order + 1] = key end, failed = function(w) order[#order + 1] = w end }) end
Note(100); local b = Note(2589); Note(7); Note("14102:523", true); A.Stop(b); T.run(3)
assert(table.concat(order, " ") == "stopped 100 14102:523 7", table.concat(order, " "))
A.Hold(3); before = #ah.asked; Ask(7); T.run(2); assert(#ah.asked == before); T.run(3); assert(got)
A.Stop(nil)

-- A question for somebody else's item is not ours
ah.silent[2589] = true
Ask(2589); T.fire("COMMODITY_SEARCH_RESULTS_UPDATED", 100); T.run(0.5); assert(not got)
ah.silent[2589] = nil; T.run(10); assert(got)

-- A dropped question goes again
ah.silent[2589] = true; Ask(2589); T.run(1); ah.silent[2589] = nil
T.fire("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED"); T.run(2); assert(got)

-- Many at once, over 100, with an answer to another addon's browsing in between
T.run(61)
ah.page, order = 50, nil
local keys = { "14102:523" }
for i = 1, 150 do ah.goods[3000 + i] = { { 10 + i, 3 }, { 9 + i, 2 } }; keys[#keys + 1] = 3000 + i end
local many
A.AskMany(keys, function(r) many = r end)
C_AuctionHouse.SendBrowseQuery({ searchString = "x" }); T.run(8)
assert(many and many[3150].price == 159 and many[3150].quantity == 5 and many["14102:523"].price == 800 and not many[2589])
assert(A.Price(3001) == 10 and select(3, A.Price(3001)) == "search")
many = nil; A.AskMany({}, function(r) many = r end); T.run(0.5); assert(many)

-- Browsing page by page, with a single question let in between
local n, done, seenAt, pages = 0, nil, nil, 0
A.Browse({ page = function(new) n, pages = n + #new, pages + 1 end, done = function() done = true end })
A.Ask({ key = 100, done = function() seenAt = pages end }); T.run(5)
assert(done and n == 156 and pages == 4 and seenAt >= 1 and seenAt < 4, n .. " " .. pages .. " " .. tostring(seenAt))

-- Not more than the game allows in a minute
T.run(61); before = #ah.asked
local answered = 0
for _ = 1, 100 do A.Ask({ key = 7, done = function() answered = answered + 1 end }) end
T.run(40); assert(#ah.asked - before == 80, #ah.asked - before)
T.run(60); assert(answered == 100)

-- The player walks away
ah.silent[8] = true
Ask(8); why = nil; local why2
A.Ask({ key = 100, failed = function(w) why2 = w end }); T.ShutAH(); T.run(1)
assert(why == "closed" and why2 == "closed" and not A.Open() and not A.Busy())
