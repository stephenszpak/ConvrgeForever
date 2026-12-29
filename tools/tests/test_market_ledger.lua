-- before: ConvrgeForeverDB = { modules = { market = true, loot = false } }
-- The ledger: buying and posting at the auction house, sales from the mail, each once; and taking auction mail.
local CF = CF_NS
AUCTION_SOLD_MAIL_SUBJECT, AUCTION_EXPIRED_MAIL_SUBJECT, AUCTION_REMOVED_MAIL_SUBJECT = "Auction successful: %s", "Auction expired: %s", "Auction canceled: %s"
AUCTION_WON_MAIL_SUBJECT, AUCTION_OUTBID_MAIL_SUBJECT, AUCTION_INVOICE_MAIL_SUBJECT = "Auction won: %s", "Outbid on %s", "Sale Pending: %s"
local DAY = 86400
-- box = { { subject, money, days, items = { { id, n } }, bill = { type, name, bid, deposit, cut, count }, reply, cod } }
local box, hidden = {}, 0
function GetInboxNumItems() return #box, #box + hidden end
function GetInboxHeaderInfo(i) local m = box[i]; if m then return nil, nil, "Auction House", m[1], m[2], m.cod or 0, m[3], #(m.items or {}), false, false, true, m.reply or false, false end end
function GetInboxInvoiceInfo(i) local b = box[i] and box[i].bill; if b then return b[1], b[2], nil, b[3], b[3], b[4], b[5], 0, 0, 0, b[6], false end end
function GetInboxItem(i, a) local t = box[i] and box[i].items and box[i].items[a]; if t then return "Item " .. t[1], t[1], 1, t[2] end end
function GetInboxItemLink(i, a) local t = box[i] and box[i].items and box[i].items[a]; return t and (t[3] or ("|Hitem:%d::::::::60|h[Item %d]|h"):format(t[1], t[1])) end
MailFrame, InboxFrame = CreateFrame("Frame", nil, UIParent), CreateFrame("Frame", nil, UIParent)
MailFrame:Hide()
local taken = {}
local function Empty(i) local m = box[i]; if m[2] == 0 and #(m.items or {}) == 0 then table.remove(box, i) end T.fire("MAIL_INBOX_UPDATE") end
local pending = false
C_Mail = { IsCommandPending = function() return pending end }
function TakeInboxMoney(i)
    assert(not pending, "one at a time"); assert(not box[i].reply and not box[i].cod)
    taken[#taken + 1] = "money " .. box[i][2]; pending = true
    C_Timer.After(0.3, function() pending = false; box[i][2] = 0; Empty(i) end)
end
function TakeInboxItem(i, a)
    assert(not pending, "one at a time"); assert(not box[i].reply and not box[i].cod)
    taken[#taken + 1] = "item " .. box[i].items[a][1]; pending = true
    C_Timer.After(0.3, function() pending = false; table.remove(box[i].items, a); Empty(i) end)
end
local function Mailbox(on) MailFrame:SetShown(on); T.fire(on and "MAIL_SHOW" or "MAIL_CLOSED"); if on then T.fire("MAIL_INBOX_UPDATE") end T.run(0.5) end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local A, M = CF.Market, CF.modules.market
local L = A.Ledger
local f = CF:Feature("market", "ledger")
assert(L.Bought(2589) == nil and #L.Entries() == 0)
f:Set(true); assert(f.active and not f.failed)

-- Buying what stacks: 30 for 3100 in all. The mail for it isn't a second purchase, even in two parts.
T.ah.goods[2589] = { { 100, 20 }, { 110, 50 } }
T.OpenAH()
C_AuctionHouse.StartCommoditiesPurchase(2589, 30); T.run(1)
assert(#L.Entries() == 0, "asking the price is no purchase")
C_AuctionHouse.ConfirmCommoditiesPurchase(2589, 30); T.run(1)
local each, n, last = L.Bought(2589)
assert(n == 30 and math.abs(each - 3100 / 30) < 0.01 and last, tostring(each) .. " " .. tostring(n))
-- A buyout, and a bid that isn't one
C_AuctionHouse.GetAuctionInfoByID = function() return { itemKey = { itemID = 14102, itemSuffix = 523 }, itemLink = "|Hitem:14102::::::523::60|h[Dagger of the Bear]|h", buyoutAmount = 50000 } end
C_AuctionHouse.PlaceBid(77, 50000); T.run(1)
C_AuctionHouse.PlaceBid(78, 100); T.run(1)
assert(L.Bought("14102:523") == 50000 and #L.Entries({ kind = "bought" }) == 2)
-- Posting: written down once it's there, not while it's asking
C_Item.GetItemLink = function() return "|Hitem:2589::::::::60|h[Item 2589]|h" end
T.ah.deposit, T.ah.warn = 2, true
C_AuctionHouse.PostCommodity({ bagID = 0, slotIndex = 1 }, 1, 20, 150); T.run(1)
assert(#L.Entries({ kind = "posted" }) == 0)
C_AuctionHouse.ConfirmPostCommodity(1, 20, 150); T.run(1)
local e = L.Entries({ kind = "posted" })[1]
assert(e.n == 20 and e.copper == 3000 and e.deposit == 40 and e.key == 2589 and e.name == "Item 2589")
-- Gear three at a time is three auctions, one entry
T.ah.warn = false
C_Item.GetItemLink = function() return "|Hitem:14102::::::523::60|h[Dagger of the Bear]|h" end
C_AuctionHouse.PostItem({ bagID = 0, slotIndex = 1 }, 1, 3, nil, 60000); T.run(1)
T.fire("AUCTION_HOUSE_AUCTION_CREATED", 1); T.fire("AUCTION_HOUSE_AUCTION_CREATED", 2); T.fire("AUCTION_HOUSE_AUCTION_CREATED", 3)
e = L.Entries({ kind = "posted" })[1]
assert(#L.Entries({ kind = "posted" }) == 2 and e.n == 3 and e.copper == 180000, e.n)
T.ShutAH()

-- The mail
box = {
    { "Auction won: Item 2589 (20)", 0, 29.9, items = { { 2589, 20 } }, bill = { "buyer", "Item 2589", 2067, 0, 0, 20 } },
    { "Auction won: Item 2589 (10)", 0, 29.9, items = { { 2589, 10 } }, bill = { "buyer", "Item 2589", 1033, 0, 0, 10 } },
    { "Auction successful: Item 2589 (20)", 2890, 29.8, bill = { "seller", "Item 2589", 3000, 40, 150, 20 } },
    { "Auction successful: Dagger of the Bear", 57000, 28, bill = { "seller", "Dagger of the Bear", 60000, 0, 3000, 1 } },
    { "Auction successful: Dagger of the Bear", 57000, 28, bill = { "seller", "Dagger of the Bear", 60000, 0, 3000, 1 } },       -- two alike, the same second
    { "Auction expired: Dagger of the Bear", 0, 29.5, items = { { 14102, 1, "|Hitem:14102::::::523::60|h[Dagger of the Bear]|h" } } },
    { "Auction canceled: Item 2589 (5)", 0, 29.5, items = { { 2589, 5 } } },
    { "Sale Pending: Item 2589", 0, 30, bill = { "seller_temp_invoice", "Item 2589", 3000, 40, 150, 20 } },
    { "Outbid on Item 5", 700, 30 },
    { "Auction expired: Item 5", 0, 30, items = { { 5, 1 } }, reply = true },        -- a player's joke
    { "Hello", 500, 30, reply = true },
    { "Auction won: Thing", 0, 30, cod = 100, items = { { 6, 1 } } },
}
Mailbox(true)
assert(#L.Entries({ kind = "bought" }) == 2, "the mail counted a purchase again")
each, n = L.Sold(2589)
assert(n == 20 and each == 2850 / 20, tostring(each))
each, n = L.Sold("14102:523"); assert(n == 2 and each == 57000, "two alike are two")
local sold, expired = L.Rate("14102:523"); assert(sold == 2 and expired == 1)
assert(#L.Entries({ kind = "cancelled" }) == 1 and L.Entries({ kind = "cancelled" })[1].n == 5)
local all = #L.Entries()
assert(#L.Entries({ text = "dagger" }) == 5 and #L.Entries({ key = 5 }) == 0)
-- Read again, reopened, and by a client that starts over: nothing twice
T.fire("MAIL_INBOX_UPDATE"); T.run(5); Mailbox(false)
for _, m in ipairs(box) do m[3] = m[3] - 0.001 end      -- a minute and a half later
Mailbox(true); assert(#L.Entries() == all, #L.Entries() .. " " .. all)
-- Taken, then another one like it arrives
table.remove(box, 5); T.fire("MAIL_INBOX_UPDATE")
table.insert(box, { "Auction successful: Dagger of the Bear", 57000, 27.999, bill = { "seller", "Dagger of the Bear", 60000, 0, 3000, 1 } })
T.fire("MAIL_INBOX_UPDATE")
assert(select(2, L.Sold("14102:523")) == 3)
-- A sale without its bill: waited for, then the money counts
table.insert(box, { "Auction successful: Rare Thing", 900, 29.99 })
T.fire("MAIL_INBOX_UPDATE"); assert(L.Sold("Rare Thing") == nil)
T.run(4); local got = L.Entries({ text = "rare thing" })
assert(#got == 1 and got[1].copper == 900 and not got[1].key and got[1].cut == nil)
T.fire("MAIL_INBOX_UPDATE"); T.run(5); assert(#L.Entries({ text = "rare thing" }) == 1)
-- A mail read by another character with the same subject is another mail
local who = UnitName; UnitName = function(u) if u == "player" then return "Other" end end
Mailbox(false)
local mine = box; box = { { "Auction successful: Item 2589 (20)", 2890, 29.8, bill = { "seller", "Item 2589", 3000, 40, 150, 20 } } }
Mailbox(true); assert(select(2, L.Sold(2589)) == 40 and #L.Entries({ char = L.Entries({ key = 2589, kind = "sold" })[1].char }) > 0)
Mailbox(false); UnitName, box = who, mine
Mailbox(true)

-- Profit: sold 40 after the cut at 142.5, bought 30 at 103.3
local p
for _, x in ipairs(L.Profit()) do if x.key == 2589 then p = x end end
assert(p and p.sold == 40 and p.bought == 30 and p.profit == math.floor((142.5 - 3100 / 30) * 30 + 0.5), p and p.profit)
local days, sums = L.Days(), { spent = 0, sold = 0, nSold = 0 }
for _, d in pairs(days) do for k in pairs(sums) do sums[k] = sums[k] + d[k] end end
assert(sums.spent == 53100 and sums.nSold == 44, sums.spent .. " " .. sums.nSold)
-- What's saved can be read back
for _, line in ipairs(M.db.ledger.log) do assert(type(line) == "string" and line:match("^[pbsxc]~%d+~%d+~")) end

-- Taking it: only auction mail, money first, one at a time
local c = CF:Feature("market", "mailCollect")
c:Set(true); assert(c.active and not c.failed)
T.run(0.5)
assert(c.box and c.box.text:GetText():find("auction mail"), c.box.text:GetText())
c.box.go:Click(); T.run(20)
assert(taken[1] == "money 2890" and #box == 4, #box .. " " .. table.concat(taken, ", "))
for _, m in ipairs(box) do assert(m.reply or m.cod or m[1]:find("^Sale Pending"), m[1]) end
local items = 0
for i, t in ipairs(taken) do if t:find("^item") then items = items + 1 else assert(items == 0, "money first") end end
assert(items == 4 and T.printed[#T.printed]:find("4 stacks"), T.printed[#T.printed])
-- Full bags stop the items, never the money
C_Container.GetContainerNumSlots, C_Container.GetContainerNumFreeSlots = function() return 16 end, function() return 0, 0 end
taken = {}
box = { { "Auction expired: Item 9", 0, 30, items = { { 9, 1 } } }, { "Auction successful: Item 9", 50, 30, bill = { "seller", "Item 9", 50, 0, 0, 1 } } }
T.fire("MAIL_INBOX_UPDATE"); T.run(0.5); c.box.go:Click(); T.run(5)
assert(#taken == 1 and taken[1] == "money 50" and #box == 1 and T.printed[#T.printed]:find("bags are full"), T.printed[#T.printed])
-- One the game won't give is left, and it ends
C_Container.GetContainerNumFreeSlots = function() return 5, 0 end
TakeInboxItem = function() taken[#taken + 1] = "refused"; T.fire("MAIL_FAILED", 9) end
c.box.go:Click(); T.run(8)
assert(#taken == 2 and T.printed[#T.printed]:find("wouldn't release 1 thing"), T.printed[#T.printed])
Mailbox(false)

-- The page, in our window, every filter
SlashCmdList.CONVRGEFOREVER("ledger"); T.run(0.5)
local page
for _, x in ipairs(T.frames) do if x.picks and x.total and x.list then page = x end end
assert(page and page.summary:IsShown() and not page.details:IsShown() and page.total:GetText():find("Profit: "))
assert(page.cards[1].lines[1][2]:GetText():find("%d") and page.cards[1].lines[3][2]:GetText() ~= "-")
for _, b in ipairs(page.views.list) do if b.key == "all" then b:Click() end end; assert(page.details:IsShown() and #page.list.data > 0)
local whole = #page.list.data; local parts = 0
for _, k in ipairs({ "sold", "bought", "posted", "failed" }) do for _, b in ipairs(page.views.list) do if b.key == k then b:Click() end end; parts = parts + #page.list.data end
assert(parts == whole, parts .. " of " .. whole)
for _, kind in ipairs({ "bought", "profit", "posted", "all" }) do page.kind = kind; page.picks[1].Refresh(); page.search:SetText(kind and "" or "dagger"); T.run(0.2) end
for _, row in ipairs(page.list.rows) do if row:IsShown() then T.try("tip", row:GetScript("OnEnter"), row) end end
-- Older details go, the sums stay
for i, line in ipairs(M.db.ledger.log) do M.db.ledger.log[i] = line end
f:Set(false)
local now = time
time = function(t) return t and now(t) or now() + 100 * DAY end
f:Set(true)
assert(#L.Entries() == 0 and #M.db.ledger.log == 0 and next(L.Days()) and not next(M.db.ledger.seen))
time = now
f:Set(false); c:Set(false); assert(not c.box:IsShown())
