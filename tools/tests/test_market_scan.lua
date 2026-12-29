-- before: ConvrgeForeverDB = { modules = { market = true } }
-- Reading the whole auction house, and prices from the guild.
local CF = CF_NS
IsInGuild = function() return true end
C_Item.GetItemInfoInstant = function(id) if id < 90000 then return id, "", "", "", 134400, id >= 14000 and id < 15000 and 4 or 7, 0 end end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A, M, ah = CF.Market, CF.modules.market, T.ah
local S, scan = A.Scan, CF:Feature("market", "scan")
local clock = os.time()
time = function() return clock end
local function Said(what) for _, p in ipairs(T.printed) do if p:find(what, 1, true) then return true end end end
local function Asked(name) local n = 0; for _, a in ipairs(ah.asked) do if a[1] == name then n = n + 1 end end return n end

-- Nothing by itself
T.OpenAH(); T.run(3); S.Start(); T.run(1); assert(#ah.asked == 0)
scan:Set(true); T.run(3); assert(#ah.asked == 0 and not S.Running())

-- A full scan: links that load late, bids left out, stacks counted by the piece
for i = 1, 1500 do ah.replica[i] = { 2000 + i % 10, 20, 2000 + 20 * (i % 7) } end
table.insert(ah.replica, { 14102, 1, 900, "|Hitem:14102::::::523::60|h[x]|h" })
table.insert(ah.replica, { 14102, 1, 0, "|Hitem:14102::::::524::60|h[x]|h" })
local late = { 14103, 1, 700, false }
table.insert(ah.replica, late)
table.insert(ah.replica, { 14104, 1, 700, false })
S.Start(); T.run(0.5); assert(S.Running() and Asked("ReplicateItems") == 1 and S.Wait() == 900)
T.run(2); late[4] = "|Hitem:14103|h[y]|h"; T.run(30)
assert(not S.Running() and Said("prices for 12 items") and Said("skipped 1 unidentified"))
assert(A.Price(2001) == 100 and select(3, A.Price(2001)) == "scan" and A.Price("14102:523") == 900 and A.Price("14102:524") == nil and A.Price(14103) == 700 and A.Price(14104) == nil)
assert(A.ScannedAt() == clock and A.History(2001)[1][4] == 3000)

-- Another one so soon: page by page
ah.goods[500] = { { 33, 4 } }
ah.gear[14200] = { { 44, 7 } }
S.Start(); T.run(1); assert(Asked("ReplicateItems") == 1); T.run(30)
assert(not S.Running() and A.Price(500) == 33 and A.Price("14200:7") == 44 and Asked("SendBrowseQuery") == 12)

-- Page by page only
clock = clock + 1000; assert(S.Wait() == 0)
scan:SetOpt("pages", true); S.Start(); T.run(0.5); assert(Asked("ReplicateItems") == 1 and S.Running())
S.Stop(); assert(not S.Running() and Said("scan stopped")); T.run(5)
scan:SetOpt("pages", false)

-- Another addon's full scan is read along, once
ah.replica = { { 2001, 1, 77 } }
C_AuctionHouse.ReplicateItems(); T.run(3)
assert(A.Price(2001) == 77 and S.Wait() == 900)
ah.replica = { { 2001, 1, 78 } }; T.fire("REPLICATE_ITEM_LIST_UPDATE"); T.run(3); assert(A.Price(2001) == 77)
clock = clock + 1000; scan:SetOpt("capture", false)
C_AuctionHouse.ReplicateItems(); T.run(3); assert(A.Price(2001) == 77)

-- Shut in the middle of it
clock = clock + 1000; T.ah.delay = 2; S.Start(); T.run(1); T.ShutAH(); T.run(5); assert(not S.Running() and A.Price(2001) == 77); T.ah.delay = 0.1
-- No answer: page by page after a while
clock = clock + 1000; T.OpenAH(); ah.noReplica = true; S.Start(); T.run(91.5); assert(Said("the full scan got no response") and S.Running()); T.run(40); assert(not S.Running())
T.ShutAH()

-- By itself, only when it's switched on and the last one is old
ah.noReplica = nil; clock = clock + 13 * 3600
T.OpenAH(); T.run(5); local n = Asked("ReplicateItems"); T.ShutAH()
scan:SetOpt("auto", true); T.OpenAH(); T.run(5); assert(Asked("ReplicateItems") == n + 1); T.ShutAH(); T.OpenAH(); T.run(5); assert(Asked("ReplicateItems") == n + 1); T.ShutAH()
CF.Open("market", "prices"); T.run(1)
scan:Set(false)

-- The guild: nothing is sent until somebody listens
local guild = CF:Feature("market", "guildPrices")
T.sent = {}
A.Saw(2001, 100, 50); assert(#T.sent == 0)
guild:Set(true); T.run(8); assert(#T.sent == 1 and T.sent[1][2]:find("prices", 1, true) and T.sent[1][2]:find("h~") and T.sent[1][3] == "GUILD")
A.Saw(2001, 100, 50); A.Saw("14102:523", 900, 1); T.run(30); assert(#T.sent == 1)
local id = 0
local function Get(text, sender, channel) id = id + 1; T.fire("CHAT_MSG_ADDON", "CVRGE", ("1:prices:%d:1:1:%s"):format(id, text), channel or "GUILD", sender or "Anna Reed") end
Get("h~5"); T.run(30)
assert(#T.sent >= 2, #T.sent)
local mine
for _, m in ipairs(T.sent) do if m[2]:find("p~", 1, true) then mine = m[2]:match("p~.*$") end end
assert(mine and mine:find("~H~", 1, true) and mine:find(A.Pack36(14102) .. ".523.", 1, true))
-- Our own words back change nothing
Get(mine); assert(select(3, A.Price(2001)) == "search")

local P = A.Pack36
local function Entry(item, low, usual, count, age, suffix) return ("%s.%s.%s.%s.%s.%s"):format(P(item), suffix or "", P(low), P(usual), P(count), P(age)) end
clock = clock + 3600
Get("p~5~H~" .. Entry(2001, 120, 130, 9, 1) .. ";" .. Entry(3000, 70, 70, 2, 5) .. ";" .. Entry(14102, 950, 950, 1, 0, 523))
assert(A.Price(2001) == 120 and select(3, A.Price(2001)) == "guild" and A.Price(3000) == 70 and A.Price("14102:523") == 950)
-- What doesn't fit, is old, isn't an item, is too much, is from elsewhere or is nonsense
Get("p~5~H~" .. Entry(2001, 1, 1, 9, 0)); Get("p~5~H~" .. Entry(2001, 9999, 9999, 9, 0)); Get("p~5~H~" .. Entry(2001, 110, 110, 9, 300))
Get("p~5~A~" .. Entry(2001, 110, 110, 9, 0)); Get("p~5~H~" .. Entry(2001, 110, 110, 9, 0), nil, "PARTY")
assert(A.Price(2001) == 120)
Get("p~5~H~" .. Entry(95000, 10, 10, 1, 0)); Get("p~5~H~" .. Entry(3001, 200000000, 200000000, 1, 0)); Get("p~5~H~;;.....;x"); Get("p~5~H~zzzzzzz..1.1.1.1"); Get("rubbish")
assert(A.Price(95000) == nil and A.Price(3001) == nil)
-- One player can't flood
for i = 1, 60 do local t = {}; for k = 1, 12 do t[k] = Entry(40000 + i * 12 + k, 10, 10, 1, 0) end Get("p~6~H~" .. table.concat(t, ";"), "Bob Reed") end
local got = 0; A.EachPrice(function(key) if type(key) == "number" and key > 40000 then got = got + 1 end end)
assert(got == 400, got)
guild:Set(false); T.sent = {}; A.Saw(2001, 121, 5); Get("h~5"); T.run(40); assert(#T.sent == 0)
