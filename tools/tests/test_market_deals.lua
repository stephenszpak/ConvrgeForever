-- before: ConvrgeForeverDB = { modules = { market = true } }
-- The watch list, deals and upgrades: they find things and never buy.
local CF = CF_NS
rawset(Enum, "AuctionHouseFilter", { UsableOnly = 1 })
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local M, A = CF.modules.market, CF.Market
local ah, Watch = T.ah, A.Watch
local function F(k) return CF:Feature("market", k) end
F("panel"):Set(true)
local function Asked(name) local n = 0; for _, a in ipairs(ah.asked) do if a[1] == name then n = n + 1 end end return n end
local function Page(field) for _, fr in ipairs(T.frames) do if rawget(fr, field) then return fr end end end
local function Alert(key) for _, a in ipairs(CF.Alerts.Up()) do if a.key == key then return a end end end

-- Watching: by command, by click, with a price
SlashCmdList.CONVRGEFOREVER("watch 100"); assert(not Watch.Has(100))
F("watchList"):Set(true)
SlashCmdList.CONVRGEFOREVER("watch 100"); assert(Watch.Has(100))
Watch.Add(200, 50); Watch.Add("14102:523", 1000)
assert(#Watch.All() == 3 and M.db.watch[200].max == 50 and M.db.watch["14102:523"].max == 1000)
Watch.Add(200); assert(M.db.watch[200].max == 50)

-- Nothing is asked by itself unless you want it
ah.goods[100], ah.goods[200], ah.gear[14102] = { { 30, 5 } }, { { 45, 7 }, { 60, 1 } }, { { 5000, 523 } }
T.OpenAH(); T.run(3); assert(Asked("SearchForItemKeys") == 0)
assert(Watch.Check()); T.run(1)
local by = {}; for _, x in ipairs(Watch.All()) do by[x.key] = x end
assert(by[200].price == 45 and by[200].quantity == 8 and by["14102:523"].price == 5000)
local a = Alert("market.watch"); assert(a and a.text:find("Item 200") and not a.text:find("more"))
T.run(10); assert(not Alert("market.watch"))
Watch.Check(); T.run(1); assert(not Alert("market.watch"), "said twice")
ah.goods[200] = { { 40, 1 } }; Watch.Check(); T.run(1); assert(Alert("market.watch"))
ah.goods[200] = {}; Watch.Check(); T.run(1)
for _, x in ipairs(Watch.All()) do if x.key == 200 then assert(x.gone and not x.price) end end
T.ShutAH(); T.run(1); F("watchList"):SetOpt("onOpen", true); local n = Asked("SearchForItemKeys")
T.OpenAH(); T.run(3); assert(Asked("SearchForItemKeys") == n + 1)
assert(A.OpenTab("watch")); T.run(0.5)
local p = Page("edit"); assert(#p.list.data == 3); p.list.data[1].onClick(); p.most:SetText("2g"); T.run(0.2)
local set; for _, e in pairs(M.db.watch) do set = set or e.max == 20000 end; assert(set)
p.gone:Click(); assert(#Watch.All() == 2)

-- Deals
F("sniper"):Set(true)
local today = math.floor(time() / 86400)
for d = 5, 1, -1 do A.Saw(300, 1000, 10, 1000, "scan", (today - d) * 86400 + 60); A.Saw(301, 1000, 10, 1000, "scan", (today - d) * 86400 + 60) end
C_Item.GetItemInfo = function(id) id = type(id) == "number" and id or tonumber(tostring(id):match("item:(%d+)")); return "Item " .. id, "", 1, 10, 1, "", "", 1, "", 134400, id == 400 and 5000 or 1 end
ah.goods = { [300] = { { 500, 50 }, { 5000, 900 } }, [301] = { { 900, 50 } }, [400] = { { 100, 10 } }, [401] = { { 5, 5 } } }
A.OpenTab("deals"); T.run(0.5)
local q = Asked("SendBrowseQuery"); assert(q == 0)
local deals; for _, fr in ipairs(T.frames) do if rawget(fr, "start") then deals = fr end end
deals.start:Click(); T.run(3)
assert(#deals.list.data == 2 and deals.list.data[1].cols[1]:find("400") and deals.list.data[2].cols[1]:find("300"), #deals.list.data)
assert(deals.list.data[2].cols[3] == "50" and Alert("market.deal"))
ah.goods[400] = {}; T.run(6); assert(Asked("SendBrowseQuery") >= 2 and #deals.list.data == 1)
assert(#ah.did == 0, "it did something by itself")
-- A click looks at it in our window, and the search goes on
deals.list.data[1].onClick(); T.run(1); assert(ConvrgeForeverBuying:IsShown() and A.TabShown("deals") and deals.start.text:GetText() == "Stop"); ConvrgeForeverBuying:Hide()
-- It ends: after its time, with the tab, on another tab
T.run(11 * 60, 1); assert(deals.start.text:GetText() == "Start")
q = Asked("SendBrowseQuery"); T.run(20); assert(Asked("SendBrowseQuery") == q)
deals.start:Click(); T.run(1); A.OpenTab("watch"); q = Asked("SendBrowseQuery"); T.run(20); assert(Asked("SendBrowseQuery") == q)
F("sniper"):SetOpt("mode", "WATCH"); Watch.Add(300, 600); A.OpenTab("deals"); deals.start:Click(); T.run(3); assert(#deals.list.data == 1); deals.start:Click()
assert(#ah.did == 0)

-- Upgrades
F("upgrades"):Set(true); assert(F("upgrades"):Opt("by") == "WEIGHTS"); F("upgrades"):SetOpt("by", "STATS")
local LOC = { [500] = { "INVTYPE_HEAD", 4, 3 }, [501] = { "INVTYPE_HEAD", 4, 4 }, [502] = { "INVTYPE_FINGER", 4, 0 }, [503] = { "INVTYPE_HEAD", 4, 3 }, [504] = { "INVTYPE_HEAD", 4, 3 }, [600] = { "INVTYPE_HEAD", 4, 3 }, [601] = { "INVTYPE_FINGER", 4, 0 } }
local STAT = { [500] = 20, [501] = 90, [502] = 3, [503] = 99, [504] = 4, [600] = 10, [601] = 5 }
local function ID(l) return type(l) == "number" and l or tonumber(tostring(l):match("item:(%d+)")) end
C_Item.GetItemInfoInstant = function(l) local x = LOC[ID(l)] or { "", 0, 0 }; return ID(l), "", "", x[1], 134400, x[2], x[3] end
C_Item.GetItemStats = function(l) return { ITEM_MOD_INTELLECT_SHORT = STAT[ID(l)], ITEM_MOD_SPIRIT_SHORT = 100 } end
C_Item.GetDetailedItemLevelInfo = function(l) return ID(l) end
GetInventoryItemLink = function(_, slot) return slot == 1 and "|Hitem:600|h[x]|h" or slot == 11 and "|Hitem:601|h[x]|h" or nil end
ah.goods = {}
ah.gear = { [500] = { { 1000 } }, [501] = { { 1000 } }, [502] = { { 500 } }, [503] = { { 99999999 } }, [504] = { { 300 } } }
A.OpenTab("upgrades"); T.run(0.5)
local up = Page("checks"); up.go:Click(); T.run(3)
-- Mail for a shaman of 60: the plate one, the dear one and the worse one are out; the ring goes in the empty slot
assert(#up.list.data == 2 and up.list.data[1].cols[1]:find("500") and up.list.data[1].cols[3] == "+10" and up.list.data[2].cols[1]:find("502"), #up.list.data)
F("upgrades"):SetOpt("by", "LEVEL"); up.go:Click(); T.run(3)
assert(#up.list.data == 1 and up.list.data[1].cols[1]:find("502"), #up.list.data)
-- By the weights of your spec; without a spec it's the ticked stats again
local B = CF.Best
B.Spec, B.Usable = function() return "SHAMAN.elemental" end, function(l) return ID(l) ~= 502, "no" end
B.Compare = function(l) return { gain = STAT[ID(l)] - 10, percent = (STAT[ID(l)] - 10) / 4, slot = 1, over = "|Hitem:600|h[x]|h", unknown = true } end
F("upgrades"):SetOpt("by", "WEIGHTS"); up.go:Click(); T.run(3)
assert(#up.list.data == 1 and up.list.data[1].cols[1]:find("500") and up.list.data[1].cols[3] == "+2.5%", #up.list.data)
B.Spec = function() end; up.go:Click(); T.run(3); assert(#up.list.data == 2 and up.list.data[1].cols[3] == "+10")
assert(#ah.did == 0)
T.ShutAH(); T.run(1)
for _, k in ipairs({ "watchList", "sniper", "upgrades" }) do F(k):Set(false); assert(not F(k).active) end
T.run(2)
