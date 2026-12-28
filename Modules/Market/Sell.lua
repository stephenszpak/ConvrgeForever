-- Selling: the panel's Sell tab. Pick something from your bags, see what others ask, and post it
-- with one click for one auction. A click posts what the button says and nothing else, after
-- everything has been looked at again; a price that looks wrong is asked about first.
--
--   A.Sell.Open(key)                 the Sell tab at an item (nil: just the tab)
--   A.Sell.Has(key)                  how many of it could be posted now
--   A.Sell.Suggest(offers, o)        price, note: what to ask for one, from the auctions there are.
--                                    o = { mode, percent, amount, matchOwn, skipLone, gap, usual, last, floor, step }
--   A.Sell.CameBack(key, name, n)    a cancelled auction is in the mail: the item goes to the top of the
--                                    list once it's back in the bags
--   A.Sell.Waiting()                 those: { [key] = { name, n, t, back = it's in the bags } }
--   A.Sell.Deposit(auctionID)        the deposit paid for an auction posted here, or nil
--   A.Sell.Money(copper), .ReadMoney(text)    "1g 20s 5c" and back
--
-- Saved: db.sold[key] = { price, n, times, dur, t }, what was asked last time; char.deposits[auctionID],
-- char.cameBack[key].

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W, Plain = CF.W, CF.Plain
local C = W.C
local S = { list = {}, form = nil }
A.Sell = S

local feature
local page                  -- the tab's page, once it's been opened
local WAIT = 10             -- seconds until a post nobody answered counts as failed
local SETTLE = 0.3          -- seconds a button shows something before a click on it counts
local BACK_DAYS = 31        -- mail doesn't keep longer

local function Say(msg) CF.Print(msg, M.title) end
local function Coins(copper) return CF.Loot.Money(copper) end

---------------------------------------------------------------------------
-- Money as text
---------------------------------------------------------------------------
function S.Money(copper)
    if type(copper) ~= "number" then return "" end
    copper = math.floor(copper + 0.5)
    local out = {}
    for _, p in ipairs({ { 10000, "g" }, { 100, "s" }, { 1, "c" } }) do
        local n = math.floor(copper / p[1])
        copper = copper - n * p[1]
        if n > 0 then out[#out + 1] = n .. p[2] end
    end
    return #out > 0 and table.concat(out, " ") or "0c"
end

-- "1g 20s", "1.5g", "80s"; a number alone is gold. nil when it isn't money.
function S.ReadMoney(text)
    text = type(text) == "string" and text:lower():gsub("%s+", ""):gsub(",", ".") or ""
    if text == "" then return nil end
    if text:match("^%d*%.?%d+$") or text:match("^%d+%.$") then text = text .. "g" end
    local sum, rest, last = 0, text, math.huge
    while rest ~= "" do
        local n, unit, more = rest:match("^(%d*%.?%d*)([gsc])(.*)$")
        n = tonumber(n)
        local worth = unit == "g" and 10000 or unit == "s" and 100 or unit == "c" and 1
        if not n or not worth or worth >= last then return nil end
        sum, rest, last = sum + n * worth, more, worth
    end
    return math.floor(sum + 0.5)
end

-- Prices go in steps of a silver on clients that don't take copper.
local function Step()
    local AH = C_AuctionHouse
    if AH.SupportsCopperValues and Plain(AH.SupportsCopperValues()) then return 1 end
    return 100
end

---------------------------------------------------------------------------
-- What to ask
---------------------------------------------------------------------------
local LONE_SHARE = 0.05      -- a lone cheap offer is at most this much of all there is

-- offers: as A.Ask gives them, the cheapest first.
function S.Suggest(offers, o)
    local step, floor = o.step or 1, o.floor
    local list, all = {}, 0
    for _, r in ipairs(offers or {}) do
        if type(r.price) == "number" and r.price > 0 then
            list[#list + 1] = r
            all = all + (r.quantity or 1)
        end
    end
    local price, note
    local at = 1
    if o.skipLone then
        -- One small offer far below everything after it: somebody's mistake, or bait. It'll be gone soon.
        while at <= 2 and #list - at >= 3 and not list[at].mine
            and list[at].price <= list[at + 1].price * (1 - (o.gap or 30) / 100)
            and ((list[at].quantity or 1) <= all * LONE_SHARE or #list - at >= 4 and (list[at].quantity or 1) == 1) do
            at = at + 1
        end
    end
    local first = list[at]
    if first then
        price = first.price
        local mine = first.mine
        for i = at, #list do
            if list[i].price ~= first.price then break end
            mine = mine or list[i].mine
        end
        if mine and o.matchOwn ~= false then
            note = "matches your own listing, " .. Coins(price)
        elseif o.mode == "percent" or o.mode == "amount" then
            local lower = o.mode == "percent" and price * (1 - (o.percent or 1) / 100) or price - (o.amount or 1)
            price = math.min(price - step, math.floor(lower / step) * step)     -- always really below it
            note = "just below the cheapest listing, " .. Coins(first.price)
        else
            note = "matches the cheapest listing, " .. Coins(price)
        end
        if at > 1 then note = note .. (at == 2 and ", leaving out one that's far too cheap" or ", leaving out two that are far too cheap") end
    elseif o.usual then
        price, note = o.usual, "nobody sells it now: the usual price"
    elseif o.last then
        price, note = o.last, "nobody sells it now: what you asked last time"
    elseif o.seen then
        price, note = o.seen, "nobody sells it now: the last price seen"
    else
        return nil, "nobody sells it now, and no price is known: type one"
    end
    if not first then price = math.floor(price / step) * step end
    if floor and price < floor then
        price, note = math.ceil(floor / step) * step, "a vendor pays more than others ask here"
    end
    return math.max(step, price), note
end

-- The least that leaves what a vendor pays, after the auction house took its share.
local function Floor(id)
    local vendor = CF.Items.Vendor(id)
    if not vendor or vendor <= 0 then return nil end
    return math.ceil(vendor / (1 - (A.Cut()))), vendor
end

---------------------------------------------------------------------------
-- What's in the bags
---------------------------------------------------------------------------
local function Location(bag, slot)
    return ItemLocation and ItemLocation:CreateFromBagAndSlot(bag, slot)
end

local COMMODITY, ITEM = 2, 1        -- Enum.ItemCommodityStatus; 0 while the game doesn't know yet
local function Kind(loc)
    return Plain(C_AuctionHouse.GetItemCommodityStatus(loc))
end

-- key -> { key, id, link, icon, n, commodity, bag, slot }; the second value: something is still loading
local function Scan()
    local found, loading = {}, false
    CF.Loot.EachStack(function(info, bag, slot)
        if CF.IsSecret(info.isBound) or info.isBound then return end
        local link, n = Plain(info.hyperlink), Plain(info.stackCount or 1)
        local key = A.Key(link or Plain(info.itemID))
        if not key or type(n) ~= "number" then return end
        local loc = Location(bag, slot)
        if not loc or not Plain(C_AuctionHouse.IsSellItemValid(loc, false)) then return end
        local e = found[key]
        if not e then
            local kind = Kind(loc)
            if kind ~= COMMODITY and kind ~= ITEM then loading = true return end
            e = { key = key, id = Plain(info.itemID), link = link, icon = Plain(info.iconFileID), n = 0, commodity = kind == COMMODITY,
                name = Plain((C_Item.GetItemInfo(link or info.itemID))) }
            if not e.name then e.name, loading = W.ItemName(e.id), true end
            found[key] = e
        end
        e.n = e.n + n
        if not e.bag then e.bag, e.slot = bag, slot end
    end)
    return found, loading
end

function S.Has(key)
    local e = Scan()[key]
    return e and e.n or 0
end

local function Back()
    M.char.cameBack = M.char.cameBack or {}
    return M.char.cameBack
end
-- back: it's in the bags again. Once it has been there and gone, it was dealt with some other way.
function S.Waiting(found)
    local list, now = Back(), time()
    if not next(list) then return list end
    found = found or Scan()
    for key, b in pairs(list) do
        b.back = (found[key] and found[key].n or 0) > (b.had or 0) or nil
        if now - (b.t or 0) > BACK_DAYS * 86400 or b.seen and not b.back then list[key] = nil end
        b.seen = b.seen or b.back
    end
    return list
end
function S.CameBack(key, name, n)
    local b = Back()[key]
    Back()[key] = { name = name, n = (b and b.n or 0) + n, t = time(), had = b and not b.seen and b.had or S.Has(key) }
end

local function Worth(e)
    local each = A.Price(e.key)
    return each and each * e.n
end

-- The list the tab shows. The order is made when the tab opens and kept after that, so the next
-- one down stays the next one down while you go through it.
local order = {}
function S.Read(fresh)
    local found, loading = Scan()
    if fresh then wipe(order) end
    local list, hidden, waiting = {}, 0, S.Waiting(not loading and found or nil)
    for _, e in pairs(found) do
        if CF.Protect.Kept(e.id) and not S.showKept then
            hidden = hidden + 1
        else
            e.why = CF.Protect.Why(e.id, e.bag, e.slot)
            e.kept = CF.Protect.Kept(e.id)
            e.worth = Worth(e)
            e.back = waiting[e.key] ~= nil and waiting[e.key].back or false
            list[#list + 1] = e
        end
    end
    local byName = feature:Opt("sort") == "name"
    table.sort(list, function(a, b)
        local x, y = order[a.key], order[b.key]
        if x and y then return x < y end
        if x or y then return x ~= nil end
        if a.back ~= b.back then return a.back end
        if (a.why ~= nil) ~= (b.why ~= nil) then return a.why == nil end     -- what's protected goes last
        if not byName and (a.worth or -1) ~= (b.worth or -1) then return (a.worth or -1) > (b.worth or -1) end
        if a.name ~= b.name then return a.name < b.name end
        return tostring(a.key) < tostring(b.key)
    end)
    local last = 0
    for _, n in pairs(order) do last = math.max(last, n) end
    for _, e in ipairs(list) do if not order[e.key] then last = last + 1; order[e.key] = last end end
    S.list, S.hidden, S.loading = list, hidden, loading
    return list
end

local function Entry(key)
    for i, e in ipairs(S.list) do if e.key == key then return e, i end end
end

---------------------------------------------------------------------------
-- The item being sold
---------------------------------------------------------------------------
local Draw          -- below: writes the form to the page

-- The hours this client's three choices stand for: 2, 8 and 24 on WoW Forever, by its own texts.
local function Hours(i)
    local text = ({ AUCTION_DURATION_ONE, AUCTION_DURATION_TWO, AUCTION_DURATION_THREE })[i]
    return tonumber(type(text) == "string" and text:match("%d+") or nil) or ({ 2, 8, 24 })[i]
end

local function Remembered(key)
    M.db.sold = M.db.sold or {}
    return M.db.sold[key]
end

local function Bid(form)
    if form.e.commodity or not form.bid or not form.price then return nil end
    return form.bid < form.price and form.bid or nil
end

-- Sets what the rules say, as long as the player hasn't typed a price of their own.
local function Price(form)
    local e = form.e
    form.usual = A.Average(e.key)
    form.floor, form.vendor = Floor(e.id)
    if form.typed then return end
    if form.asking then form.price, form.note = nil, nil return end
    local last = Remembered(e.key)
    form.price, form.note = S.Suggest(form.offers, {
        mode = feature:Opt("mode"), percent = feature:Opt("percent"), amount = feature:Opt("amount"),
        matchOwn = feature:Opt("matchOwn"), skipLone = feature:Opt("skipLone"), gap = feature:Opt("gap"),
        usual = form.usual, last = last and last.price, seen = A.Price(e.key), floor = form.floor, step = Step(),
    })
    if not form.offers then
        form.note = form.price and "the auction house didn't answer: " .. (form.usual and "the usual price" or last and last.price and "what you asked last time" or "the last price seen")
            or "the auction house didn't answer: ask again, or type a price"
    end
    if feature:Opt("bid") and form.price and not e.commodity then
        form.bid = math.max(Step(), math.floor(form.price * feature:Opt("bidPercent") / 100 / Step()) * Step())
    end
end

local function TakeBack(form)       -- first forgotten here, since stopping a question answers it too
    local def = form.def
    form.def = nil
    if def then A.Stop(def) end
end

local function Ask(form)
    TakeBack(form)
    if not A.Open() then form.asking = nil return Price(form) end
    form.asking, form.failed = true, nil
    local loc = form.e.bag and Location(form.e.bag, form.e.slot)
    local def = { key = form.e.key, first = true, summary = true }
    if loc and Plain(C_Container.GetContainerItemID(form.e.bag, form.e.slot)) == form.e.id then
        def.itemKey = C_AuctionHouse.GetItemKeyFromItem(loc)        -- as the game's own sell page asks
    end
    def.done = function(results)
        if S.form ~= form or form.def ~= def then return end
        form.def, form.asking, form.offers = nil, nil, results or {}
        Price(form)
        Draw()
    end
    def.failed = function(why)
        if S.form ~= form or form.def ~= def then return end
        form.def, form.asking, form.failed = nil, nil, type(why) == "string" and why or "no answer"
        Price(form)
        Draw()
    end
    form.def = def
    A.Ask(def)
end

local function Drop()
    local form = S.form
    if form then TakeBack(form) end
    S.form = nil
end

function S.Select(key)
    local e = Entry(key)
    if S.form and S.form.posting then return end          -- one thing at a time
    Drop()
    for _, box in ipairs(page and { page.price, page.bid, page.qty, page.times } or {}) do box:ClearFocus() end
    if e then
        local last = feature:Opt("remember") and Remembered(key) or nil
        local form = { e = e, dur = last and last.dur or feature:Opt("duration"), made = 0 }
        form.seen, form.seenAt = A.Price(key)       -- as it was before we ask again
        S.form = form
        if e.commodity then
            form.qty = last and math.min(last.n or e.n, e.n) or e.n
            form.times = last and math.max(1, math.min(last.times or 1, math.floor(e.n / form.qty))) or 1
            form.all = form.qty == e.n
        else
            form.qty, form.times = 1, e.n
        end
        Ask(form)
        if not form.asking then Price(form) end
    end
    Draw()
end

-- The next one in the list after this that nothing speaks against.
local function Next(key)
    local _, i = Entry(key)
    for n = (i or 0) + 1, #S.list do
        local e = S.list[n]
        if not e.why and e.n > 0 and e.key ~= key then return e.key end
    end
end

local function Total(form) return (form.price or 0) * (form.qty or 0) end

-- A stack of it that can go now.
local function Stack(form)
    local at, why
    CF.Loot.EachStack(function(info, bag, slot)
        if CF.IsSecret(info.isBound) or info.isBound or A.Key(Plain(info.hyperlink) or Plain(info.itemID)) ~= form.e.key then return end
        if info.isLocked then why = "it's still being moved" return end
        local loc = Location(bag, slot)
        if loc and Plain(C_AuctionHouse.IsSellItemValid(loc, false)) then at = { loc = loc, bag = bag, slot = slot } return true end
    end)
    return at, why or "it isn't in your bags any more"
end

local function DepositOf(form, loc)
    local AH = C_AuctionHouse
    if form.e.commodity then return Plain(AH.CalculateCommodityDeposit(form.e.id, form.dur, form.qty)) end
    return loc and Plain(AH.CalculateItemDeposit(loc, form.dur, 1)) or nil
end

-- Why this can't be posted, or nil and the stack to post from. Asked for the button, and again at the click.
function S.Problem(form)
    if not form then return "pick something to sell" end
    if not A.Open() then return "the auction house isn't open" end
    if form.posting then return "waiting for the auction house" end
    if not form.price or form.price <= 0 then return form.asking and "looking up what others ask" or "type a price" end
    if form.price % Step() ~= 0 then return "prices go in whole silver here" end
    if not form.qty or form.qty < 1 then return "how many?" end
    local at, why = Stack(form)
    if not at then return why end
    local can = Plain(C_AuctionHouse.GetAvailablePostCount(at.loc)) or S.Has(form.e.key)
    if form.qty > can then return ("you only have %d"):format(can) end
    local deposit, money = DepositOf(form, at.loc), Plain(GetMoney())
    if deposit and money and deposit > money then return ("the deposit is %s, more than you have"):format(Coins(deposit)) end
    return nil, at, deposit
end

-- What's worth asking about before it goes: a list of sentences.
function S.Doubts(form, at)
    local out = {}
    local why = CF.Protect.Why(form.e.id, at and at.bag, at and at.slot)
    if why then out[#out + 1] = ("It's protected: %s."):format(why) end
    if not feature:Opt("askBad") then return out end
    if form.vendor and form.floor and form.price < form.floor then
        out[#out + 1] = ("A vendor pays %s for one, and that's more than you'd be left with."):format(Coins(form.vendor))
    end
    if form.usual and form.price < form.usual * (1 - feature:Opt("badPercent") / 100) then
        out[#out + 1] = ("The usual price is %s: this is %d%% below it."):format(Coins(form.usual), math.floor((1 - form.price / form.usual) * 100 + 0.5))
    end
    return out
end

---------------------------------------------------------------------------
-- Posting: one auction for one click
---------------------------------------------------------------------------
-- What the button says, and what the click has to match.
local function Words(form)
    local e = form.e
    local more = form.times > 1 and (", %d of %d"):format(form.made + 1, form.made + form.times) or ""
    local what = ("%s x%d%s"):format(e.name, form.qty, more)
    local bid = Bid(form)
    local cost = form.price and (form.qty > 1 and ("%s each, %s in all"):format(Coins(form.price), Coins(Total(form))) or Coins(form.price)) or "?"
    if bid then cost = cost .. (", bids from %s"):format(Coins(bid)) end
    return what, cost
end
local function Mark(form)
    return table.concat({ tostring(form.e.key), form.qty, form.price or 0, form.dur, Bid(form) or 0 }, ":")
end

local function Failed(form, why)
    form.posting, form.confirm = nil, nil
    if S.form == form then form.note = nil; form.trouble = why end
    Say(("%s wasn't posted: %s."):format(form.e.name, why))
    Draw()
end

local function Posted(form, auctionID)
    local e = form.e
    local sent = form.posting
    form.posting = nil
    M.db.sold = M.db.sold or {}
    M.db.sold[e.key] = { price = sent.price, n = sent.qty, times = e.commodity and form.made + form.times or nil, dur = sent.dur, t = time() }
    if auctionID and auctionID > 0 and sent.deposit then
        M.char.deposits = M.char.deposits or {}
        M.char.deposits[auctionID] = sent.deposit
    end
    Back()[e.key] = nil
    form.made, form.times = form.made + 1, form.times - 1
    S.visit = S.visit or { n = 0, copper = 0 }
    S.visit.n, S.visit.copper = S.visit.n + 1, S.visit.copper + sent.price * sent.qty
    if S.form ~= form then return end
    local on = Next(e.key)
    local left = S.Has(e.key)
    if form.times > 0 and left >= form.qty then
        -- Ours is there now too: the next one asks the same.
        form.typed = true
        S.Read()
        form.e = Entry(e.key) or e
        Draw()
        return
    end
    S.Read()
    Drop()
    if on and Entry(on) then S.Select(on) else S.last = true; Draw() end
end

local function Send(form, at, deposit, confirmed)
    local AH, e = C_AuctionHouse, form.e
    form.trouble, S.last = nil, nil
    form.posting = { price = form.price, qty = form.qty, dur = form.dur, deposit = deposit, at = GetTime() }
    local asks
    if e.commodity then
        if confirmed then AH.ConfirmPostCommodity(at.loc, form.dur, form.qty, form.price)
        else asks = AH.PostCommodity(at.loc, form.dur, form.qty, form.price) end
    else
        if confirmed then AH.ConfirmPostItem(at.loc, form.dur, 1, Bid(form), form.price)
        else asks = AH.PostItem(at.loc, form.dur, 1, Bid(form), form.price) end
    end
    if Plain(asks) then
        form.posting, form.confirm = nil, Mark(form)       -- the next click says yes to it
    else
        form.confirm = nil
        local mine = form.posting
        feature:After(WAIT, function() if mine and form.posting == mine then Failed(form, "the auction house didn't answer") end end)
    end
    Draw()
end

-- The click. sure: the player just said yes to the doubts about exactly this.
function S.Post(sure)
    local form = S.form
    local why, at, deposit = S.Problem(form)
    if why then
        if form then form.trouble = why end
        return Draw()
    end
    if C_AuctionHouse.IsThrottledMessageSystemReady and Plain(C_AuctionHouse.IsThrottledMessageSystemReady()) == false then
        form.trouble = "the auction house is busy, click again in a moment"
        return Draw()
    end
    local mark = Mark(form)
    if sure ~= mark then
        local doubts = S.Doubts(form, at)
        if #doubts > 0 then
            local what, cost = Words(form)
            W.Confirm(("Post %s for %s?\n\n%s"):format(what, cost, table.concat(doubts, "\n")), "Post it", function()
                if S.form == form and Mark(form) == mark then S.Post(mark) end
            end)
            return
        end
    end
    Send(form, at, deposit, form.confirm == mark)
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local OFFER_COLS = { { 130, "LEFT" }, { 60, "LEFT", flex = true }, { 44, "RIGHT" } }
local WIDE, FORM_LEAST, FORM_MOST, FORM_H = 500, 304, 360, 276     -- from WIDE on the list is beside the form, else below it
local BAR = 24

-- The game tells about a changed text a moment later, ours too: what we wrote isn't typed by the player.
local function Fill(box, text)
    if box:HasFocus() or box:GetText() == text then return end
    box.filled = text
    box:SetText(text)
    box:SetCursorPosition(0)
end

-- The name with its suffix, in the color of its quality.
local function Named(e)
    local quality = select(3, C_Item.GetItemInfo(e.link or e.id))
    local hex = quality and C_Item.GetItemQualityColor and select(4, C_Item.GetItemQualityColor(quality))
    return hex and "|c" .. hex .. e.name .. "|r" or e.name
end

local function DrawList()
    local rows, want, n, sum = {}, page.search:GetText():lower(), 0, 0
    for _, e in ipairs(S.list) do
        local picked = S.form ~= nil and S.form.e.key == e.key
        local each = picked and S.form.price or A.Price(e.key)
        if not e.why then n, sum = n + 1, sum + (each or 0) * e.n end
        if want == "" or e.name:lower():find(want, 1, true) then
            local side = e.why and C(W.GREY, e.kept and "kept" or "protected") or each and Coins(each) or C(W.GREY, "no price")
            rows[#rows + 1] = { cols = { e.name, e.n, side }, icon = e.icon or 134400, dim = e.why ~= nil,
                title = (e.why and e.name or Named(e)) .. (e.n > 1 and " x" .. e.n or ""),
                sub = e.why and (e.kept and "Kept" or "Protected") or each and Coins(each) .. " each" or "No price yet",
                value = not e.why and each and Coins(each * e.n) or "", tag = e.back and { "Cancelled", 1, 0.8, 0.25 } or nil,
                mark = picked,
                onClick = function() S.Select(e.key) end,
                tip = function(tt)
                    if e.link and tt.SetHyperlink then tt:SetHyperlink(e.link) else tt:SetItemByID(e.id) end
                    if e.why then tt:AddLine("Protected: " .. e.why, 1, 0.8, 0.2) end
                    if e.back then tt:AddLine("Back in your bags from an auction you cancelled", 1, 0.8, 0.2) end
                end }
        end
    end
    page.list:SetData(rows, S.loading and "Reading your bags..." or want ~= "" and "Nothing in your bags is called that."
        or "Nothing in your bags can be sold here.")
    page.upNext:SetText(("%d to post, %s%s"):format(n, Coins(sum), page:GetWidth() >= WIDE and " at your prices" or ""))
    local posted = S.visit and S.visit.copper or 0
    page.bar.text:SetText(("%s posted of %s"):format(Coins(posted), Coins(posted + sum)))
    page.bar.part = posted > 0 and posted / (posted + sum) or 0
    page.bar:Fit()
    page.kept:SetShown(S.hidden > 0 or S.showKept or false)
    page.kept.text:SetText(S.showKept and "Hide kept" or ("Kept: %d"):format(S.hidden))
end

local function DrawOffers(form)
    local rows, line, n = {}, form and form.price, 0
    local function Line() rows[#rows + 1] = { cols = {}, rule = "Your price" }; line = nil end
    for i, r in ipairs(form and form.offers or {}) do
        if i > 100 then break end
        if type(r.price) == "number" and r.price > 0 then
            if line and r.price > line then Line() end
            n = n + 1
            rows[#rows + 1] = { cols = { Coins(r.price), "x" .. (r.quantity or 1), r.summary and C(W.GREY, "in all") or r.mine and C(W.GREEN, "yours") or "" },
                mark = form.price == r.price,
                onClick = function()
                    if form ~= S.form or form.posting then return end
                    form.price, form.typed, form.note, form.confirm = r.price, true, "matches the listing you picked", nil
                    Draw()
                end }
        end
    end
    if line and n > 0 then Line() end
    page.offersTitle:SetText(n > 0 and ("Listings (%d)"):format(n) or "Listings")
    page.offers:SetData(rows, not form and "" or form.asking and "Asking the auction house..."
        or form.failed and "Couldn't look: " .. form.failed or form.offers and "Nobody sells it right now." or "")
end

function Draw()
    if not page or not page:IsVisible() then return end
    local form = S.form
    DrawList()
    DrawOffers(form)
    page.needs:SetShown(form ~= nil)
    page.pick:SetShown(form == nil)
    if not form then
        page.pick:SetText(S.last and "That was the last one." or "Click something in the list" .. (feature:Opt("shiftClick") and ", Shift-click it in your bags" or "") .. " or drop it here.")
        return
    end
    local e = form.e
    page.icon:SetTexture(e.icon or 134400)
    page.name:SetText(Named(e) .. (e.n > 1 and " x" .. e.n or ""))
    if e.kept then page.never:Tint(1, 0.76, 0.3) else page.never:Tint(0.6, 0.63, 0.67) end
    local listed = 0
    for _, o in ipairs(form.offers or {}) do listed = listed + (o.quantity or 1) end
    page.listed:SetText(form.offers and listed .. " listed" or "")
    page.facts:SetText(form.seen and ("Last seen: %s each%s"):format(Coins(form.seen), form.seenAt and ", " .. A.Age(form.seenAt) .. " ago" or "")
        or form.usual and "Usual price " .. Coins(form.usual) or "No price seen before")
    page.star:SetShown(A.Watch ~= nil and A.Watch.On())
    local watched = page.star:IsShown() and A.Watch.Has(e.key)
    W.SetIcon(page.star.icon, watched and "starred" or "star")
    if watched then page.star:Tint(1, 0.76, 0.3) else page.star:Tint(0.6, 0.63, 0.67) end

    Fill(page.price, form.price and S.Money(form.price) or "")
    local bids = not e.commodity and feature:Opt("bid")
    page.bidLabel:SetShown(bids)
    page.bid:SetShown(bids)
    Fill(page.bid, form.bid and S.Money(form.bid) or "")
    -- How many auctions only shows when there can be more than one.
    local several = not bids and (e.commodity and e.n or 1) >= 1 and math.floor(e.n / math.max(1, form.qty or 1)) > 1
    for _, w in ipairs(page.stacks) do w:SetShown(e.commodity) end
    Fill(page.qty, tostring(form.qty or ""))
    page.of:SetShown(e.commodity)
    page.of:SetText("of " .. e.n .. (several and "  x" or ""))
    page.timesLabel:SetShown(several and not e.commodity)
    page.times:SetShown(several)
    page.times:ClearAllPoints()
    if e.commodity then page.times:SetPoint("LEFT", page.of, "RIGHT", 5, 0) else page.times:SetPoint("TOPLEFT", 156, -94) end
    Fill(page.times, tostring(form.times or ""))
    page.dur:Select(form.dur)

    local why, _, deposit = S.Problem(form)
    if not deposit then deposit = DepositOf(form, not e.commodity and (Stack(form) or {}).loc or nil) end
    local warn = form.price and form.floor and form.price < form.floor and C(W.RED, "Under what a vendor pays.")
        or form.usual and form.price and form.price < form.usual * (1 - feature:Opt("badPercent") / 100) and C(W.YELLOW, "Far below the usual price.")
        or form.bid and not e.commodity and form.price and form.bid >= form.price and C(W.YELLOW, "The starting bid has to be below the price, so it's left out.")
    page.why:SetText(form.trouble and C(W.YELLOW, form.trouble:gsub("^%l", string.upper) .. ".")
        or form.note and (form.note:gsub("^%l", string.upper)) .. "." or form.asking and "Asking what others want for it..." or "")
    page.info:SetShown((page.why:GetText() or "") ~= "")
    local all = form.price and Total(form) or 0
    page.note:SetText((all > 0 and ("You get %s after the %d%% cut. "):format(Coins(math.floor(all * (1 - A.Cut()))), A.Cut() * 100 + 0.5) or "")
        .. (deposit and "Deposit " .. Coins(deposit) .. ". " or "") .. (warn or ""))
    local more = form.times > 1 and (" (%d of %d)"):format(form.made + 1, form.made + form.times) or ""
    page.post.text:SetText(form.posting and "Posting..." or why and why:gsub("^%l", string.upper)
        or ("%s %s for %s%s%s"):format(form.confirm == Mark(form) and "Maintenance soon. Still post" or "Post", e.commodity and form.qty or "it", Coins(all),
            Bid(form) and ", bids from " .. Coins(Bid(form)) or "", more))
    page.post:SetAlpha(why and 0.5 or 1)
    local mark = Mark(form)
    if S.drawn ~= mark then S.drawn, S.drawnAt = mark, GetTime() end
end

-- A click only counts for what the button has said for a moment: a fast second click mustn't
-- post the next item before anybody could read it.
local function Click()
    local form = S.form
    if form and (S.drawn ~= Mark(form) or GetTime() - S.drawnAt < SETTLE) then return Draw() end
    S.Post()
end

local function Edit(name, fn)
    return function(text)
        local form, box = S.form, page and page[name]
        if not box or box.filled == text or not form or form.posting then return end
        box.filled = nil
        fn(form, text)
        form.trouble, form.confirm = nil, nil
        Draw()
    end
end

local function Skip()
    local form = S.form
    if form and not form.posting then S.Select(Next(form.e.key)) end
end

local function Layout()
    local width = page:GetWidth()
    local wide = width >= WIDE
    page.form:ClearAllPoints()
    page.side:ClearAllPoints()
    page.form:SetPoint("TOPLEFT")
    if wide then
        local w = math.max(FORM_LEAST, math.min(FORM_MOST, math.floor(width * 0.55)))
        page.form:SetPoint("BOTTOMLEFT", 0, BAR)
        page.form:SetWidth(w)
        page.side:SetPoint("TOPLEFT", w + 10, 0)
    else
        page.form:SetPoint("TOPRIGHT")
        page.form:SetHeight(FORM_H)
        page.side:SetPoint("TOPLEFT", 0, -FORM_H - 8)
    end
    page.side:SetPoint("BOTTOMRIGHT", 0, BAR)
    -- Below the form there's room for one line of heading only.
    local top = wide and 42 or 26
    page.upNext:ClearAllPoints()
    if wide then page.upNext:SetPoint("TOPLEFT", 10, -25) else page.upNext:SetPoint("LEFT", page.head, "RIGHT", 10, 0) end
    page.upNext:SetWidth(math.max(60, page.side:GetWidth() - (wide and 16 or 176)))
    page.search:SetPoint("TOPLEFT", 6, -top)
    page.search:SetPoint("TOPRIGHT", -6, -top)
    page.search:SetShown(page.searching or false)
    if page.searching then top = top + 28 end
    page.list:SetPoint("TOPLEFT", 1, -top)
    page.list:SetPoint("BOTTOMRIGHT", -1, 1)
    page.bar:Fit()
end

local function DropItem()
    local kind, id, link = GetCursorInfo()
    if kind ~= "item" then return end
    ClearCursor()
    S.Open(A.Key(Plain(link) or Plain(id)))
end

local function Build(p)
    page, S.page = p, p
    -- What's in the bags
    local side = CreateFrame("Frame", nil, p, "BackdropTemplate")
    p.side = side
    W.Flat(side, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    local head = W.Text(side, 13, 1, 1, 1)
    p.head = head
    head:SetPoint("TOPLEFT", 10, -8)
    head:SetText("Up Next")
    p.upNext = W.Text(side, 11, 0.6, 0.63, 0.67)
    p.find = W.IconButton(side, "search", 22, function()
        page.searching = not page.searching
        if not page.searching then page.search:SetText(""); page.search:ClearFocus() end
        Layout()
        if page.searching then page.search:SetFocus() end
        DrawList()
    end, "Search your bags")
    p.find:SetPoint("TOPRIGHT", -4, -4)
    p.kept = W.Button(side, "Kept", 72, 18, function() S.showKept = not S.showKept; S.Read(); Draw() end)
    p.kept:SetPoint("RIGHT", p.find, "LEFT", -2, 0)
    W.Tooltip(p.kept, "Things on your keep list, which are left out here")
    p.search = W.EditBox(side, 150, "Search your bags", function() if page and page.list then DrawList() end end)
    p.list = W.Rows(side, 36, 4)
    -- What went out on this visit, of all there is to post
    local bar = CreateFrame("Frame", nil, p)
    p.bar = bar
    bar:SetPoint("BOTTOMLEFT")
    bar:SetPoint("BOTTOMRIGHT")
    bar:SetHeight(BAR - 8)
    bar.text = W.Text(bar, 11, 0.9, 0.9, 0.9)
    bar.text:SetPoint("LEFT")
    bar.track = bar:CreateTexture(nil, "ARTWORK")
    bar.track:SetColorTexture(1, 1, 1, 0.12)
    bar.track:SetHeight(4)
    bar.track:SetPoint("LEFT", bar.text, "RIGHT", 8, 0)
    bar.track:SetPoint("RIGHT")
    bar.fill = W.AccentTexture(bar, "OVERLAY")
    bar.fill:SetHeight(4)
    bar.fill:SetPoint("LEFT", bar.track, "LEFT")
    function bar:Fit()
        local room = self:GetWidth() - self.text:GetStringWidth() - 8
        self.fill:SetShown((self.part or 0) > 0 and room > 0)
        self.fill:SetWidth(math.max(1, room * math.min(1, self.part or 0)))
    end
    p:EnableMouse(true)
    p:SetScript("OnReceiveDrag", DropItem)
    p:SetScript("OnMouseUp", function() if CursorHasItem() then DropItem() end end)

    p.form = CreateFrame("Frame", nil, p)
    p.pick = W.Text(p.form, 12, 0.6, 0.63, 0.67)
    W.Span(p.pick, p.form, 4, 30, nil, 4)
    local f = CreateFrame("Frame", nil, p.form)
    p.needs = f
    f:SetAllPoints()
    p.icon = f:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(34, 34)
    p.icon:SetPoint("TOPLEFT")
    p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    p.name = W.Text(f, 14, 1, 1, 1)
    p.name:SetPoint("TOPLEFT", 43, -1)
    p.name:SetPoint("TOPRIGHT", -78, -1)
    p.facts = W.Text(f, 11, 0.6, 0.63, 0.67)
    p.facts:SetPoint("TOPLEFT", 43, -20)
    p.facts:SetPoint("TOPRIGHT", -24, -20)
    local hover = CreateFrame("Frame", nil, f)
    hover:SetPoint("TOPLEFT")
    hover:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -78, -36)
    hover:EnableMouse(true)
    hover:SetScript("OnEnter", function(self)
        local form = S.form
        if not form then return end
        local e, last = form.e, Remembered(form.e.key)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if e.link and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink(e.link) else GameTooltip:SetItemByID(e.id) end
        if form.usual then GameTooltip:AddLine("Usual price: " .. Coins(form.usual), 1, 1, 1) end
        if form.vendor then GameTooltip:AddLine("A vendor pays " .. Coins(form.vendor), 1, 1, 1) end
        if last and last.price then GameTooltip:AddLine("You last asked " .. Coins(last.price), 1, 1, 1) end
        GameTooltip:Show()
    end)
    hover:SetScript("OnLeave", GameTooltip_Hide)
    hover:SetScript("OnReceiveDrag", DropItem)
    hover:SetScript("OnMouseUp", function() if CursorHasItem() then DropItem() end end)
    p.never = W.IconButton(f, "lock", 22, function()
        local form = S.form
        if not form or form.posting then return end
        local on = Next(form.e.key)
        CF.Protect.Keep(form.e.id, not form.e.kept)
        S.Read()
        if form.e.kept then S.Select(form.e.key) else S.Select(on) end
    end, "Never sell it: puts it on your keep list, or takes it off. Nothing here sells, mails or destroys what's on it.")
    p.never:SetPoint("TOPRIGHT", 3, -16)
    p.listed = W.Text(f, 11, 0.6, 0.63, 0.67)
    p.listed:SetPoint("TOPRIGHT", 0, -3)
    p.listed:SetJustifyH("RIGHT")
    p.why = W.Text(f, 12, 0.85, 0.88, 0.92)
    p.info = W.Icon(f, "info", 16, W.AccentForText())
    p.info:SetPoint("TOPLEFT", 0, -43)
    W.OnAccent(function() p.info:SetVertexColor(W.AccentForText()) end)
    W.Span(p.why, f, 21, 44, nil, 0)
    p.why:SetHeight(28)

    local function Label(text, x)
        local l = W.Text(f, 11, 0.6, 0.63, 0.67)
        l:SetPoint("TOPLEFT", x, -79)
        l:SetText(text)
        return l
    end
    local function Box(name, b, x, fn, tip)
        b:SetPoint("TOPLEFT", x, -94)
        if b.boxes then
            for _, one in ipairs(b.boxes) do W.Tooltip(one, tip) end
            b:OnBlur(function() Draw() end)
        else
            W.Tooltip(b, tip)
            b:HookScript("OnEditFocusLost", function() Draw() end)
        end
        return b
    end
    Label("Price each", 0)
    p.price = Box("price", W.MoneyBox(f, Edit("price", function(form, text)
        form.price, form.typed, form.note = S.ReadMoney(text), true, nil
    end)), 0, nil, "For one of them")
    p.bidLabel = Label("Bids from", 156)
    p.bid = Box("bid", W.MoneyBox(f, Edit("bid", function(form, text)
        form.bid = S.ReadMoney(text)
        if form.bid then form.bid = math.floor(form.bid / Step()) * Step() end
    end)), 156, nil, "Where bids start. Empty: it can only be bought outright.")
    p.qtyLabel = Label("Quantity", 156)
    p.qty = Box("qty", W.EditBox(f, 46, "", Edit("qty", function(form, text)
        form.qty = math.floor(tonumber(text) or 0)
        form.all = form.qty == form.e.n
        if form.qty > 0 then form.times = math.max(1, math.min(form.times, math.floor(form.e.n / form.qty))) end
    end)), 156, nil, "How many in one auction")
    local function Many(label, x, n)
        local b = W.Button(f, label, 24, 15, function()
            local form = S.form
            if not form or form.posting then return end
            form.qty = math.min(n or form.e.n, form.e.n)
            form.all = form.qty == form.e.n
            form.times, form.confirm = n and math.max(1, math.floor(form.e.n / form.qty)) or 1, nil
            Draw()
        end)
        b.text:SetFont(W.FontPath(), 10, "")
        b:SetPoint("TOPRIGHT", x, -76)
        return b
    end
    p.one, p.twenty, p.max = Many("1", -52, 1), Many("20", -26, 20), Many("All", 0)
    p.stacks = { p.qtyLabel, p.qty, p.one, p.twenty, p.max }
    p.of = W.Text(f, 12, 0.6, 0.63, 0.67)
    p.of:SetPoint("LEFT", p.qty, "RIGHT", 6, 0)
    p.timesLabel = Label("Auctions", 156)
    p.times = Box("times", W.EditBox(f, 38, "", Edit("times", function(form, text)
        local most = form.e.commodity and math.floor(form.e.n / math.max(1, form.qty or 1)) or form.e.n
        form.times = math.max(1, math.min(most, math.floor(tonumber(text) or 1)))
    end)), 156, nil, "How many auctions, one click for each")
    local l = W.Text(f, 11, 0.6, 0.63, 0.67)
    l:SetPoint("TOPLEFT", 0, -133)
    l:SetText("Duration")
    p.dur = W.Tabs(f, { { 1, Hours(1) .. " hours" }, { 2, Hours(2) .. " hours" }, { 3, Hours(3) .. " hours" } }, function(v)
        local form = S.form
        if form and not form.posting then form.dur, form.confirm = v, nil end
        Draw()
    end)
    p.dur:SetPoint("TOPRIGHT", 0, -126)
    p.dur:Place(400)
    p.dur:SetWidth(p.dur.wide)
    p.skip = W.Button(f, "Skip", 66, 28, Skip)
    p.skip:SetPoint("TOPLEFT", 0, -160)
    W.Tooltip(p.skip, "On to the next one, without posting this")
    p.post = W.Primary(W.Button(f, "Post", 200, 28, function() Click() end), 0.85)
    p.post:SetPoint("TOPLEFT", 74, -160)
    p.post:SetPoint("TOPRIGHT", 0, -160)
    p.post.text:SetWordWrap(true)
    p.note = W.Text(f, 11, 0.6, 0.63, 0.67)
    W.Span(p.note, f, 0, 194, nil, 0)
    p.note:SetHeight(28)
    -- What others ask
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    p.box = box
    W.Flat(box, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    box:SetPoint("TOPLEFT", 0, -226)
    box:SetPoint("TOPRIGHT", 0, -226)
    p.offersTitle = W.Text(box, 12, 0.75, 0.78, 0.82)
    p.offersTitle:SetPoint("TOPLEFT", 8, -5)
    p.star = W.IconButton(box, "star", 20, function()
        local form = S.form
        if not form or not A.Watch then return end
        if A.Watch.Has(form.e.key) then A.Watch.Remove(form.e.key) else A.Watch.Add(form.e.key) end
        Draw()
    end, "Puts it on your watch list, or takes it off")
    p.star:SetPoint("LEFT", p.offersTitle, "RIGHT", 4, 0)
    p.again = W.IconButton(box, "reload", 22, function()
        if S.form and not S.form.posting then S.form.typed, S.form.confirm, S.form.trouble = nil, nil, nil; Ask(S.form); Draw() end
    end, "Asks again what others sell it for, and suggests a price")
    p.again:SetPoint("RIGHT", box, "TOPRIGHT", -25, -12)
    p.offers = W.List(box, OFFER_COLS, 17, 4)
    p.offers:SetPoint("TOPLEFT", 1, -24)
    p.offers:SetPoint("BOTTOMRIGHT", -1, 1)
    local function Fold()
        local folded = M.db.panel and M.db.panel.noListings
        W.SetIcon(p.foldOffers.icon, folded and "right" or "down")
        p.offers:SetShown(not folded)
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", 0, -226)
        box:SetPoint("TOPRIGHT", 0, -226)
        if folded then box:SetHeight(24) else box:SetPoint("BOTTOMRIGHT") end
    end
    p.foldOffers = W.IconButton(box, "down", 20, function()
        M.db.panel = M.db.panel or {}
        M.db.panel.noListings = not M.db.panel.noListings or nil
        Fold()
    end, "Folds the listings away, or back")
    p.foldOffers:SetPoint("TOPRIGHT", -3, -2)
    Fold()
    p:SetScript("OnSizeChanged", Layout)
    Layout()
end

function S.Open(key)
    if not feature.active then return false end
    if not A.TabShown("sell") and not A.OpenTab("sell") then return false end
    if key then
        S.Read()
        if Entry(key) then
            page.search:SetText("")
            S.Select(key)
        else
            Say("that can't be sold here, or is on your keep list.")
        end
    end
    return true
end

-- The tab opens on the first one there is to post. The bags may not all be known yet when it does.
local function First()
    if not S.fresh or S.form or S.loading or not A.Open() then return end
    local key = Next()
    if not key then return end
    S.fresh = nil
    S.Select(key)
end

A.Tab({ key = "sell", label = "Sell", order = 20, wide = 690, build = Build,
    show = function()
        S.last = nil
        S.Read(true)
        if S.form and not Entry(S.form.e.key) then Drop() end
        S.fresh = S.form == nil
        First()
        Draw()
    end,
    hide = function() if S.form and not S.form.posting then Drop() end end,
    when = function() return feature.active end })

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function BagsChanged(f)
    if f.soon or not A.TabShown("sell") then return end
    f.soon = true
    f:After(0.3, function()
        f.soon = nil
        if not A.TabShown("sell") then return end
        S.Read()
        local form = S.form
        if form and not form.posting then
            local e = Entry(form.e.key)
            if e then
                form.e = e
                if form.all and e.commodity then form.qty = e.n end        -- all of it stays all of it
            else
                Drop()
            end
        end
        First()
        Draw()
    end)
end

feature = CF:NewFeature("market", {
    key = "sell", page = "selling", label = "Sell tab", version = 2,
    tip = "What's in your bags that can be sold, what others ask for it, and a price by your rules. Every click on Post makes one auction and goes on to the next item. Needs the panel.",
    options = {
        { key = "mode", label = "Price", kind = "choice", default = "match",
            choices = { { "match", "Same as the cheapest" }, { "percent", "Lower by %" }, { "amount", "Lower by copper" } } },
        { key = "percent", label = "Lower by (%)", kind = "stepper", min = 1, max = 50, step = 1, big = 5, default = 1,
            when = function(f) return f:Opt("mode") == "percent" end },
        { key = "amount", label = "Lower by (copper)", kind = "stepper", min = 1, max = 100000, step = 10, big = 100, default = 1,
            when = function(f) return f:Opt("mode") == "amount" end },
        { key = "matchOwn", label = "Don't undercut yourself", kind = "check", default = true,
            tip = "When the cheapest auction is yours, the next one asks the same." },
        { key = "skipLone", label = "Look past a tiny offer that's far too cheap", kind = "check", default = false,
            tip = "One small offer way below all the rest: it'll be sold before yours." },
        { key = "gap", label = "Far too cheap is below the next by (%)", kind = "stepper", min = 10, max = 90, step = 5, big = 10, default = 30,
            when = function(f) return f:Opt("skipLone") end },
        { key = "duration", label = "Duration", kind = "choice", default = 2, was = 3,
            choices = { { 1, Hours(1) .. " hours" }, { 2, Hours(2) .. " hours" }, { 3, Hours(3) .. " hours" } } },
        { key = "remember", label = "Remember how many and how long for each item", kind = "check", default = false, was = true,
            tip = "Off: everything you have, for the duration above." },
        { key = "bid", label = "Set a starting bid too", kind = "check", default = false, tip = "A box for it next to the price. Gear and other single items only: what stacks has no bids." },
        { key = "bidPercent", label = "Starting bid (% of the price)", kind = "stepper", min = 5, max = 95, step = 5, big = 10, default = 80,
            when = function(f) return f:Opt("bid") end },
        { key = "askBad", label = "Ask before a bad price", kind = "check", default = true,
            tip = "Far below the usual price, or less than a vendor would leave you with. Protected items are always asked about." },
        { key = "badPercent", label = "Far below the usual is (%)", kind = "stepper", min = 10, max = 90, step = 5, big = 10, default = 40 },
        { key = "sort", label = "List", kind = "choice", default = "value", choices = { { "value", "Most valuable first" }, { "name", "By name" } } },
        { key = "shiftClick", label = "Shift-click an item in your bags to pick it", kind = "check", default = true,
            tip = "While the Sell tab shows. Dropping it on the tab works too." },
        { key = "postKey", label = "Let a key press Post", kind = "check", default = false,
            tip = "Set the key under Options, Keybindings, AddOns. One press is one click on the button, only while the Sell tab shows." },
    },
    events = {
        BAG_UPDATE_DELAYED = BagsChanged, ITEM_LOCK_CHANGED = BagsChanged, GET_ITEM_INFO_RECEIVED = function(f) if S.loading then BagsChanged(f) end end,
        AUCTION_HOUSE_AUCTION_CREATED = function(_, id)
            local form = S.form
            if form and form.posting then Posted(form, Plain(id)) end
        end,
        AUCTION_HOUSE_SHOW_ERROR = function()
            local form = S.form
            if form and form.posting then Failed(form, "the auction house said no") end
        end,
        AUCTION_HOUSE_POST_ERROR = function()
            local form = S.form
            if form and (form.posting or form.confirm) then Failed(form, "nothing can be posted before the maintenance") end
        end,
        -- The game's own question would answer for its own Sell tab, not for ours: our button asks instead.
        AUCTION_HOUSE_POST_WARNING = function(f)
            f:After(0, function()
                local form = S.form
                if form and form.confirm then StaticPopup_Hide("AUCTION_HOUSE_POST_WARNING") end
            end)
        end,
        AUCTION_HOUSE_CLOSED = function(f) f.soon, S.visit, S.fresh = nil, nil, nil; Drop() end,
    },
    Enable = function(f)
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if not f:Opt("shiftClick") or type(link) ~= "string" or not IsShiftKeyDown() or not A.TabShown("sell") then return end
            S.Open(A.Key(link))
        end)
        if not S.listening then
            S.listening = true
            A.OnPrices(function() if feature.active and A.TabShown("sell") then DrawList() end end)
            CF.Protect.OnChange(function() if feature.active then BagsChanged(feature) end end)
        end
    end,
    Disable = function(f) f.soon = nil; Drop() end,
    Changed = function()
        if S.form and not S.form.typed and not S.form.posting then Price(S.form) end
        Draw()
    end,
})

-- Forgets the deposits of auctions that are gone. owned = { [auctionID] = true }
function S.Prune(owned)
    for id in pairs(M.char.deposits or {}) do if not owned[id] then M.char.deposits[id] = nil end end
end
function S.Deposit(id) return M.char and M.char.deposits and M.char.deposits[id] or nil end

local key = CreateFrame("Button", "ConvrgeForeverMarketPost", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", function()
    if feature.active and feature:Opt("postKey") and A.TabShown("sell") and S.form then Click() end
end)
_G["BINDING_NAME_CLICK ConvrgeForeverMarketPost:LeftButton"] = "Market: post what the Sell tab shows"
