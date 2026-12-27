-- The Market: the ledger (what you posted, bought and sold, what expired or was cancelled), and
-- taking the money and items out of auction mail.
--
--   A.Ledger (all of it works with the feature off, on what was written down before)
--     Bought(key)      average price paid for one, how many, time() of the last; nil when none
--     Sold(key)        average for one after the auction house's cut, how many, time() of the last
--     Rate(key)        how many sold, how many expired
--     Entries(filter)  the newest first: { kind = "posted"|"bought"|"sold"|"expired"|"cancelled", t, char, key,
--                      name, n, copper, deposit, cut }; copper is for all n, before the cut, nil when not known.
--                      filter = { kind, char, days, key, text }, each may be left out
--     Days()           { [day] = { spent, sold, cut, deposits, returned, fees, nBought, nSold, nExpired, nCancelled } }
--     Profit(filter)   { { key, name, sold, each, bought, paid, profit }, ... } for things both bought and sold
--     OnChange(fn)
--   A.PriceOf(key), A.Copper(copper or nil), A.NameOf(key), A.FindKey(name)
--
-- Saved, for all characters together, in ConvrgeForeverDB.market.ledger:
--   log = { "kind~time~character~item~count~copper~deposit~cut~to come", ... }   oldest first; the character is
--         a number in chars; the item is a key, or its name as long as that's all we know
--   chars = { "<name>-<ruleset>", ... }, names = { [item name] = key }
--   days[day] = { ten sums, in the order of Days() }, kept when the log is cut
--   seen[character][subject] = { time it runs out, ... }   auction mail that's been counted
--
-- Buying is written down when it happens, and the mail that brings it only takes away from "to come",
-- so it isn't counted again. Sales, expired and cancelled auctions come from the mail alone: that's the
-- only place that says what a sale brought. A mail has no number of its own: it's told apart by its
-- subject and the time it runs out, which never changes, so two alike are still two.
-- Nothing is written to Gold: it counts the money itself.

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W, Plain = CF.W, CF.Plain
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

local L = {}
A.Ledger = L

local DAY = 86400
local MAIL_LIFE = 30 * DAY      -- how long auction mail is kept
local SAME = 600                -- seconds between two readings of when one mail runs out
local KIND = { p = "posted", b = "bought", s = "sold", x = "expired", c = "cancelled" }
local LETTER = {}
for k, v in pairs(KIND) do LETTER[v] = k end
local SUMS = { "spent", "sold", "cut", "deposits", "returned", "fees", "nBought", "nSold", "nExpired", "nCancelled" }

local ledger, collect           -- the features

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Say(text) CF.Print(text, "Ledger") end
local function Plural(n, word) return ("%d %s%s"):format(n, word, n == 1 and "" or "s") end
function A.Copper(copper)
    if not copper then return W.C(W.GREY, "not known") end
    copper = floor(copper + 0.5)
    return copper < 0 and "-" .. CF.Loot.Money(-copper) or CF.Loot.Money(copper)
end

-- Price of one, time() it was seen (if known), where from: our scans first, else whatever else knows it.
function A.PriceOf(key)
    local price, when, from
    if A.Price then price, when, from = A.Price(key) end
    if not price and type(key) == "number" then price, from, when = CF.Items.Price(key) end
    return price, when, from
end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------
local function Data()
    local d = M.db.ledger
    if type(d) ~= "table" then d = {}; M.db.ledger = d end
    for _, k in ipairs({ "log", "chars", "names", "days", "seen" }) do d[k] = d[k] or {} end
    return d
end

local function Me()
    local name, ruleset = CF.PlayerName(), CF.Ruleset()
    return name and ruleset and CF.KeyName(name) .. "-" .. ruleset or nil
end

local function KeyOf(text) return tonumber(text) or text end
local function IsKey(v) return type(v) == "number" or type(v) == "string" and v:match("^%d+:%-?%d+$") ~= nil end

local entries, sums             -- the log as tables, and per item what it adds up to; made when first asked for
local watchers = {}
function L.OnChange(fn) watchers[#watchers + 1] = fn end
local function Changed()
    sums = nil
    for _, fn in ipairs(watchers) do CF.Try("ledger", fn) end
end

local function Write(e)
    local d = Data()
    local who
    for i, c in ipairs(d.chars) do if c == e.char then who = i end end
    if not who then who = #d.chars + 1; d.chars[who] = e.char end
    d.log[e.at] = table.concat({ LETTER[e.kind], e.t, who, tostring(e.item):gsub("~", "-"), e.n, e.copper or "", e.deposit or "", e.cut or "", e.wait or "" }, "~")
end

local function Log()
    if entries then return entries end
    entries = {}
    local d = Data()
    for i, text in ipairs(d.log) do
        local kind, t, who, item, n, copper, deposit, cut, wait = strsplit("~", text)
        entries[i] = { at = i, kind = KIND[kind] or "posted", t = tonumber(t) or 0, char = d.chars[tonumber(who)] or "?", item = KeyOf(item or "?"),
            n = tonumber(n) or 1, copper = tonumber(copper), deposit = tonumber(deposit), cut = tonumber(cut), wait = tonumber(wait) }
    end
    return entries
end

-- Names of items: sale mails only say the name.
local byName
local function FindKey(name)
    if not name then return nil end
    local known = Data().names[name]
    if known then return known end
    if not byName then
        byName = {}
        for _, t in ipairs(CF.MARKET_FARM or {}) do byName[t[2]] = t[1] end
    end
    if byName[name] then return byName[name] end
    -- By name the client only finds items it has already met. A random suffix isn't in the answer.
    local ok, id = pcall(C_Item.GetItemInfoInstant, name)
    id = ok and Num(id)
    return id and Text(C_Item.GetItemNameByID(id)) == name and id or nil
end

local function Learn(name, key)
    if not (name and key) or not IsKey(key) then return end
    local names = Data().names
    if names[name] == key then return end
    names[name] = key
    for _, e in ipairs(Log()) do if e.item == name then e.item = key; Write(e) end end
    Changed()
end

local function NameOf(item)
    if not IsKey(item) then return tostring(item) end
    for name, key in pairs(Data().names) do if key == item then return name end end
    return Text(C_Item.GetItemNameByID(A.ItemID(item))) or "Item " .. tostring(item)
end
A.NameOf = NameOf
A.FindKey = FindKey

local function LinkName(link) return Text(link) and link:match("|h%[(.-)%]|h") or nil end

local function Sum(t, what, n)
    if not n or n == 0 then return end
    local days, day = Data().days, floor(t / DAY)
    local d = days[day]
    if not d then
        d = {}
        for i = 1, #SUMS do d[i] = 0 end
        days[day] = d
    end
    for i, k in ipairs(SUMS) do if k == what then d[i] = (d[i] or 0) + n end end
end

local function Add(e)
    e.char = e.char or Me()
    if not e.char then return nil end
    local log = Log()
    e.at = #log + 1
    log[e.at] = e
    Write(e)
    if e.kind == "bought" then Sum(e.t, "spent", e.copper); Sum(e.t, "nBought", e.n)
    elseif e.kind == "sold" then Sum(e.t, "sold", e.copper); Sum(e.t, "cut", e.cut); Sum(e.t, "returned", e.deposit); Sum(e.t, "nSold", e.n)
    elseif e.kind == "expired" then Sum(e.t, "nExpired", e.n)
    elseif e.kind == "cancelled" then Sum(e.t, "nCancelled", e.n)
    else Sum(e.t, "deposits", e.deposit) end
    Changed()
    return e
end

-- Details older than the option go; the days' sums stay.
local function Prune(days)
    local d, before = Data(), time() - days * DAY
    local old = Log()
    local keep = {}
    for _, e in ipairs(old) do if e.t >= before then keep[#keep + 1] = e end end
    if #keep < #old then
        entries, d.log = keep, {}
        for i, e in ipairs(keep) do e.at = i; Write(e) end
        Changed()
    end
    for who, subjects in pairs(d.seen) do
        for subject, times in pairs(subjects) do
            for i = #times, 1, -1 do if times[i] < time() - DAY then table.remove(times, i) end end
            if #times == 0 then subjects[subject] = nil end
        end
        if not next(subjects) then d.seen[who] = nil end
    end
end

---------------------------------------------------------------------------
-- Asking it
---------------------------------------------------------------------------
local function Sums(key)
    if not sums then
        sums = {}
        for _, e in ipairs(Log()) do
            local s = sums[e.item]
            if not s then s = { bought = 0, paid = 0, nPaid = 0, sold = 0, got = 0, nGot = 0, expired = 0 }; sums[e.item] = s end
            if e.kind == "bought" then
                s.bought, s.lastBought = s.bought + e.n, max(s.lastBought or 0, e.t)
                if e.copper then s.paid, s.nPaid = s.paid + e.copper, s.nPaid + e.n end
            elseif e.kind == "sold" then
                s.sold, s.lastSold = s.sold + e.n, max(s.lastSold or 0, e.t)
                if e.copper then s.got, s.nGot = s.got + e.copper - (e.cut or 0), s.nGot + e.n end
            elseif e.kind == "expired" then s.expired = s.expired + e.n end
        end
    end
    return key ~= nil and sums[key] or nil
end

function L.Bought(key)
    local s = M.db and Sums(key)
    if s and s.nPaid > 0 then return s.paid / s.nPaid, s.nPaid, s.lastBought end
end
function L.Sold(key)
    local s = M.db and Sums(key)
    if s and s.nGot > 0 then return s.got / s.nGot, s.nGot, s.lastSold end
end
function L.Rate(key)
    local s = M.db and Sums(key)
    return s and s.sold or 0, s and s.expired or 0
end

function L.Entries(filter)
    filter = filter or {}
    local out, log = {}, M.db and Log() or {}
    local from = filter.days and time() - filter.days * DAY or 0
    local text = filter.text and strtrim(filter.text):lower() or ""
    local names = {}
    for i = #log, 1, -1 do
        local e = log[i]
        if e.t >= from and (not filter.kind or e.kind == filter.kind) and (not filter.char or e.char == filter.char)
            and (filter.key == nil or e.item == filter.key) then
            names[e.item] = names[e.item] or NameOf(e.item)
            if text == "" or names[e.item]:lower():find(text, 1, true) then
                e.key, e.name = IsKey(e.item) and e.item or nil, names[e.item]
                out[#out + 1] = e
            end
        end
    end
    table.sort(out, function(a, b) if a.t ~= b.t then return a.t > b.t end return a.at > b.at end)
    return out
end

function L.Days()
    local out = {}
    for day, d in pairs(M.db and Data().days or {}) do
        out[day] = {}
        for i, k in ipairs(SUMS) do out[day][k] = d[i] or 0 end
    end
    return out
end

-- For as many as were both bought and sold in the entries the filter lets through.
function L.Profit(filter)
    local by, out = {}, {}
    for _, e in ipairs(L.Entries(filter)) do
        if e.copper and (e.kind == "bought" or e.kind == "sold") then
            local s = by[e.item]
            if not s then s = { key = e.key, name = e.name, sold = 0, got = 0, bought = 0, spent = 0 }; by[e.item] = s; out[#out + 1] = s end
            if e.kind == "sold" then s.sold, s.got = s.sold + e.n, s.got + e.copper - (e.cut or 0)
            else s.bought, s.spent = s.bought + e.n, s.spent + e.copper end
        end
    end
    for i = #out, 1, -1 do
        local s = out[i]
        if s.sold == 0 or s.bought == 0 then table.remove(out, i)
        else
            s.each, s.paid = s.got / s.sold, s.spent / s.bought
            s.profit = floor((s.each - s.paid) * min(s.sold, s.bought) + 0.5)
        end
    end
    table.sort(out, function(a, b) if a.profit ~= b.profit then return a.profit > b.profit end return a.name < b.name end)
    return out
end

---------------------------------------------------------------------------
-- At the auction house
---------------------------------------------------------------------------
local post, quote, bids, cancels = nil, nil, {}, {}

-- What's being posted. The entry is made once the game says an auction was made: one with a warning to
-- confirm, or refused, never gets there. Gear posted several at a time makes an auction each.
local function Posting(stacks, loc, duration, n, each)
    post = nil
    n, each, duration = Num(n), Num(each), Num(duration)
    if not loc or C_Item.DoesItemExist and not C_Item.DoesItemExist(loc) then return end
    local link = C_Item.GetItemLink and Text(C_Item.GetItemLink(loc))
    if not link and C_Container.GetContainerItemLink and loc.bagID then link = Text(C_Container.GetContainerItemLink(loc.bagID, loc.slotIndex)) end
    local key = link and A.Key(link)
    if not (key and n and n > 0) then return end
    local H, deposit = C_AuctionHouse, nil
    if stacks then deposit = H.CalculateCommodityDeposit and H.CalculateCommodityDeposit(A.ItemID(key), duration, n)
    else deposit = H.CalculateItemDeposit and H.CalculateItemDeposit(loc, duration, n) end
    Learn(LinkName(link), key)
    post = { key = key, stacks = stacks, left = n, each = each, deposit = Num(deposit) and deposit / n or nil }
end

local function Posted()
    if not post or post.left <= 0 then return end
    local n = post.stacks and post.left or 1
    post.left = post.left - n
    local copper = post.each and post.each * n
    local deposit = post.deposit and floor(post.deposit * n + 0.5)
    local e = post.entry
    if e then
        e.n, e.copper, e.deposit = e.n + n, copper and (e.copper or 0) + copper, deposit and (e.deposit or 0) + deposit
        Write(e)
        Sum(e.t, "deposits", deposit)
        Changed()
    else
        post.entry = Add({ kind = "posted", t = time(), item = post.key, n = n, copper = copper, deposit = deposit })
    end
end

local function Bought(key, name, n, copper)
    Learn(name, key)
    Add({ kind = "bought", t = time(), item = key, n = n, copper = copper, wait = n })
end

local function Bidding(id, amount)
    id, amount = Num(id), Num(amount)
    if not (id and amount) then return end
    local info = C_AuctionHouse.GetAuctionInfoByID and C_AuctionHouse.GetAuctionInfoByID(id)
    if type(info) ~= "table" then bids[id] = nil return end
    local link = Text(info.itemLink)
    local k = info.itemKey
    local key = link and A.Key(link)
    if not key and k and Num(k.itemID) then key = (Num(k.itemSuffix) or 0) ~= 0 and k.itemID .. ":" .. k.itemSuffix or k.itemID end
    -- Only a buyout is bought now. A bid that wins later is counted from its mail.
    bids[id] = key and Num(info.buyoutAmount) and amount >= info.buyoutAmount and { key = key, name = LinkName(link), copper = amount } or nil
end

---------------------------------------------------------------------------
-- In the mail
---------------------------------------------------------------------------
local SUBJECTS = { { "sold", "AUCTION_SOLD_MAIL_SUBJECT" }, { "expired", "AUCTION_EXPIRED_MAIL_SUBJECT" }, { "cancelled", "AUCTION_REMOVED_MAIL_SUBJECT" },
    { "bought", "AUCTION_WON_MAIL_SUBJECT" }, { "outbid", "AUCTION_OUTBID_MAIL_SUBJECT" }, { "pending", "AUCTION_INVOICE_MAIL_SUBJECT" } }
local INVOICE = { seller = "sold", buyer = "bought", seller_temp_invoice = "pending" }

local function FromSubject(subject)
    for _, s in ipairs(SUBJECTS) do
        local form = _G[s[2]]
        if type(form) == "string" then
            s.pattern = s.pattern or "^" .. form:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", "(.+)") .. "$"
            local name = subject:match(s.pattern)
            if name then
                local bare, n = name:match("^(.+) %((%d+)%)$")
                return s[1], bare or name, tonumber(n)
            end
        end
    end
end

-- An auction mail, or nil: { kind, subject, name, n (from the subject), money, items, days, invoice = { ... } }.
-- Players' mail can have any subject, but can be answered.
local function AuctionMail(i)
    local _, _, _, subject, money, cod, days, items, _, _, _, canReply, isGM = GetInboxHeaderInfo(i)
    subject, days = Text(subject), Num(days)
    if not (subject and days) or (Num(cod) or 0) > 0 or Plain(canReply) or Plain(isGM) then return nil end
    local kind, name, n = FromSubject(subject)
    local sort, item, _, bid, _, deposit, cut, _, _, _, count = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
    if GetInboxInvoiceInfo then sort, item, _, bid, _, deposit, cut, _, _, _, count = GetInboxInvoiceInfo(i) end
    sort = Text(sort)
    kind = INVOICE[sort or ""] or kind
    if not kind then return nil end
    local m = { index = i, kind = kind, subject = subject, name = Text(item) or name, n = n, money = Num(money) or 0, items = Num(items) or 0, days = days }
    if INVOICE[sort or ""] and Num(bid) then
        m.invoice = { bid = Num(bid), deposit = Num(deposit) or 0, cut = Num(cut) or 0 }
        m.n = max(1, Num(count) or n or 1)
    end
    return m
end

local function Attached(i)
    local n, link = 0, nil
    for a = 1, ATTACHMENTS_MAX_RECEIVE or ATTACHMENTS_MAX or 16 do
        local name, _, _, count = GetInboxItem(i, a)
        if Plain(name) then
            n = n + (Num(count) or 1)
            link = link or GetInboxItemLink and Text(GetInboxItemLink(i, a))
        end
    end
    return n > 0 and n or nil, link
end

-- What a mail says, into the log.
local function Enter(m, runsOut)
    local count, link = nil, nil
    if m.kind ~= "sold" and GetInboxItem then count, link = Attached(m.index) end
    local key = link and A.Key(link) or nil
    if key then Learn(LinkName(link) or m.name, key) end
    key = key or FindKey(m.name)
    local t = min(time(), max(runsOut - MAIL_LIFE, time() - MAIL_LIFE))
    if m.kind == "bought" then
        local n = m.invoice and m.n or count or m.n or 1
        local copper = m.invoice and m.invoice.bid
        local left, id, me = n, key and A.ItemID(key), Me()
        for _, e in ipairs(Log()) do
            if left > 0 and e.kind == "bought" and (e.wait or 0) > 0 and e.char == me and (id and IsKey(e.item) and A.ItemID(e.item) == id or e.item == m.name) then
                local take = min(left, e.wait)
                left, e.wait = left - take, e.wait > take and e.wait - take or nil
                Write(e)
            end
        end
        if left > 0 then Add({ kind = "bought", t = t, item = key or m.name, n = left, copper = copper and floor(copper * left / n + 0.5) }) end
    elseif m.kind == "sold" then
        local v = m.invoice
        -- Without the sale's bill the money in the mail is all there is to go by.
        Add({ kind = "sold", t = t, item = key or m.name, n = m.n or 1, copper = v and v.bid or m.money > 0 and m.money or nil,
            deposit = v and v.deposit, cut = v and v.cut })
    else
        Add({ kind = m.kind, t = t, item = key or m.name, n = count or m.n or 1 })
    end
end

-- days left as the game last gave them, per mail we know: they may not count down while the box is open.
local raw, here, waiting = {}, {}, {}
local isOpen = false

-- final: don't wait any longer for bills that haven't come yet.
local function Read(f, final)
    local me = Me()
    if not (isOpen and me and GetInboxNumItems and GetInboxHeaderInfo) then return end
    local n, total = GetInboxNumItems()
    n, total = Num(n) or 0, Num(total) or 0
    if n == 0 then return end
    local all = Data().seen
    all[me] = all[me] or {}
    local seen, now, by, unread = all[me], time(), {}, false
    for i = 1, n do
        local m = AuctionMail(i)
        if m and KIND[LETTER[m.kind] or ""] then
            local id = me .. "|" .. m.subject
            if (m.kind == "sold" or m.kind == "bought") and not m.invoice and not final and GetTime() - (waiting[id] or GetTime()) < 3 then
                if not waiting[id] then
                    waiting[id] = GetTime()
                    f:After(3.5, Read)
                end
                unread = true
            else
                m.ends = now + floor(m.days * DAY + 0.5)
                by[m.subject] = by[m.subject] or {}
                table.insert(by[m.subject], m)
            end
        end
    end
    local gone = {}
    for subject, list in pairs(by) do
        seen[subject] = seen[subject] or {}
        local times, used, new = seen[subject], {}, {}
        for _, m in ipairs(list) do
            local best
            for _, t in ipairs(times) do
                local id = me .. "|" .. subject .. "|" .. t
                if not used[t] and (raw[id] == m.days or abs(t - m.ends) <= SAME) and (not best or abs(t - m.ends) < abs(best - m.ends)) then best = t end
            end
            if best then used[best] = true; raw[me .. "|" .. subject .. "|" .. best] = m.days else new[#new + 1] = m end
        end
        for _, m in ipairs(new) do
            local t = m.ends
            while used[t] do t = t + 1 end      -- two that arrived in the same second
            local taken = true
            while taken do
                taken = false
                for _, x in ipairs(times) do if x == t then t, taken = t + 1, true end end
            end
            times[#times + 1], used[t] = t, true
            raw[me .. "|" .. subject .. "|" .. t] = m.days
            Enter(m, m.ends)
        end
        for t in pairs(used) do here[subject .. "|" .. t] = { subject, t } end
        gone[subject] = used
    end
    -- One that was here and isn't any more was taken: the next one like it is a new one.
    if total <= n and not unread then
        for id, h in pairs(here) do
            if not (gone[h[1]] and gone[h[1]][h[2]]) then
                local times = seen[h[1]] or {}
                for i = #times, 1, -1 do if times[i] == h[2] then table.remove(times, i) end end
                if #times == 0 then seen[h[1]] = nil end
                here[id] = nil
            end
        end
    end
end

---------------------------------------------------------------------------
-- The ledger's page
---------------------------------------------------------------------------
local WORDS = { posted = "Posted", bought = "Bought", sold = "Sold", expired = "Expired", cancelled = "Cancelled" }
local VIEWS = { { "summary", "Summary" }, { "sold", "Sales" }, { "bought", "Purchases" }, { "failed", "Didn't sell" }, { "posted", "Posted" }, { "all", "Everything" }, { "profit", "Profit per item" } }
local TIMES = { { 1, "Last day" }, { 7, "7 days" }, { 30, "30 days" }, { 90, "90 days" }, { false, "All time" } }
local COLUMNS = { { 60 }, { 74 }, { 160, "LEFT", flex = true }, { 120 }, { 62, "RIGHT" }, { 130, "RIGHT" } }

local function CharName(key) return (key:gsub("%-[^%-]*$", "")) end

local function EntryTip(e)
    return function(tt)
        tt:SetText(e.name, 1, 1, 1)
        local function Line(a, b) tt:AddDoubleLine(a, b, 0.7, 0.7, 0.7, 1, 1, 1) end
        Line(WORDS[e.kind], date("%b %d %Y, %H:%M", e.t))
        Line("Character", CharName(e.char))
        Line("How many", tostring(e.n))
        if e.kind ~= "expired" and e.kind ~= "cancelled" then
            Line(e.kind == "posted" and "Asked for" or e.kind == "bought" and "Paid" or "Sold for", A.Copper(e.copper))
            if e.copper and e.n > 1 then Line("Each", A.Copper(e.copper / e.n)) end
        end
        if e.cut then Line("Auction house's cut", A.Copper(e.cut)) end
        if e.deposit then Line(e.kind == "sold" and "Deposit you got back" or "Deposit", A.Copper(e.deposit)) end
        if e.kind == "sold" and not e.cut then tt:AddLine("The mail had no bill: this is the money that was in it.", 0.7, 0.7, 0.7, true) end
        if e.key and A.OpenChart then tt:AddLine("Click: its price chart", 0.4, 0.8, 1) end
    end
end

local function ProfitRow(s)
    return { cols = { "", "", s.name, "", "x" .. min(s.sold, s.bought), W.C(s.profit < 0 and W.RED or W.GREEN, A.Copper(s.profit)) },
        tip = function(tt)
            tt:SetText(s.name, 1, 1, 1)
            tt:AddDoubleLine(("Sold %d, each after the cut"):format(s.sold), A.Copper(s.each), 0.7, 0.7, 0.7, 1, 1, 1)
            tt:AddDoubleLine(("Bought %d, each"):format(s.bought), A.Copper(s.paid), 0.7, 0.7, 0.7, 1, 1, 1)
            tt:AddLine("Deposits aren't in it.", 0.7, 0.7, 0.7)
        end,
        onClick = s.key and A.OpenChart and function() A.OpenChart(s.key) end or nil }
end

local function Totals(p)
    local t = { bought = 0, sold = 0, cut = 0, deposit = 0, back = 0, unknown = 0 }
    for _, e in ipairs(L.Entries({ char = p.char or nil, days = p.days or nil, text = p.text })) do
        if e.kind == "bought" or e.kind == "sold" then t[e.kind] = t[e.kind] + (e.copper or 0); if not e.copper then t.unknown = t.unknown + 1 end end
        t.cut = t.cut + (e.cut or 0)
        if e.kind == "posted" then t.deposit = t.deposit + (e.deposit or 0) elseif e.kind == "sold" then t.back = t.back + (e.deposit or 0) end
    end
    local all = t.sold - t.cut - t.bought - t.deposit + t.back
    return ("Sold %s, auction house cut %s, bought %s, deposits not returned %s. Profit: %s%s"):format(A.Copper(t.sold), A.Copper(t.cut), A.Copper(t.bought),
        A.Copper(max(0, t.deposit - t.back)), W.C(all < 0 and W.RED or W.GREEN, A.Copper(all)), t.unknown > 0 and (" (%d without a price)"):format(t.unknown) or "")
end

local function Pickers(p) return { char = p.char or nil, days = p.days or nil, text = p.text } end
local function List(p, kinds)
    local out = {}
    for _, kind in ipairs(kinds) do
        local f = Pickers(p)
        f.kind = kind
        for _, e in ipairs(L.Entries(f)) do out[#out + 1] = e end
    end
    table.sort(out, function(a, b) if a.t ~= b.t then return a.t > b.t end return a.at > b.at end)
    return out
end

---------------------------------------------------------------------------
-- The summary: gold over time, and what it came from
---------------------------------------------------------------------------
-- { { day's name, copper }, ... } and what it shows. Gold knows what you held; without it, it's what the auction house
-- left you, added up day by day.
local function Course(p)
    local G, points = CF.modules.gold, {}
    local days = p.days or 90
    if G and G.running and G.WealthSeries then
        local keys = G.RangeDays(max(2, days))
        for i, d in ipairs(G.WealthSeries(keys, p.char or "all")) do
            -- Days before anything was known only repeat the first balance.
            local known = false
            for _, c in ipairs(d.chars) do known = known or not c.est end
            if known then
                local y, m, n = keys[i]:match("(%d+)-(%d+)-(%d+)")
                points[#points + 1] = { date("%b %d", time({ year = y, month = m, day = n, hour = 12 })), d.total }
            end
        end
        return points, "Gold you had each day"
    end
    local all, sum, today = L.Days(), 0, floor(time() / DAY)
    for day = today - max(2, days) + 1, today do
        local d = all[day]
        if d then sum = sum + d.sold - d.cut + d.returned - d.spent - d.deposits - d.fees end
        if d or #points > 0 then points[#points + 1] = { date("%b %d", day * DAY + DAY / 2), sum } end
    end
    return points, "Profit at the auction house over time, all characters"
end

-- Totals of the entries: { sold, bought, cut, lost = deposits, n..., top = { sold = name, bought = name } }
local function Sum(p)
    local t = { sold = 0, bought = 0, cut = 0, posted = 0, back = 0, nSold = 0, nBought = 0, nFailed = 0, unknown = 0, by = { sold = {}, bought = {} }, top = {} }
    for _, e in ipairs(L.Entries(Pickers(p))) do
        if e.kind == "sold" or e.kind == "bought" then
            local n = e.kind == "sold" and "nSold" or "nBought"
            t[n] = t[n] + 1
            if e.copper then
                t[e.kind] = t[e.kind] + e.copper
                t.by[e.kind][e.name] = (t.by[e.kind][e.name] or 0) + e.copper
            else t.unknown = t.unknown + 1 end
        elseif e.kind == "expired" or e.kind == "cancelled" then t.nFailed = t.nFailed + 1 end
        t.cut = t.cut + (e.cut or 0)
        if e.kind == "posted" then t.posted = t.posted + (e.deposit or 0) elseif e.kind == "sold" then t.back = t.back + (e.deposit or 0) end
    end
    for kind, by in pairs(t.by) do
        local best
        for name, copper in pairs(by) do if not best or copper > by[best] or copper == by[best] and name < best then best = name end end
        t.top[kind] = best
    end
    t.lost = max(0, t.posted - t.back)
    t.left = t.sold - t.cut - t.bought - t.lost
    return t
end

local function MakeCard(parent, title)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    c.title = W.AccentText(c, 12)
    c.title:SetPoint("TOPLEFT", 10, -9)
    c.title:SetText(W.Title(title))
    c.lines = {}
    for i = 1, 3 do
        local v = W.Text(c, 12, 1, 1, 1)
        v:SetPoint("TOPRIGHT", -10, -13 - i * 18)
        v:SetJustifyH("RIGHT")
        local l = W.Text(c, 11, 0.6, 0.63, 0.67)
        l:SetPoint("TOPLEFT", 10, -14 - i * 18)
        c.lines[i] = { l, v }
    end
    function c:Say(list)
        for i, x in ipairs(self.lines) do
            local t = list[i]
            x[1]:SetText(t and t[1] or "")
            x[2]:SetText(t and t[2] or "")
            x[2]:SetWidth(max(20, self:GetWidth() - 28 - math.ceil(x[1]:GetStringWidth())))
        end
    end
    return c
end

local function PlaceCards(p)
    local w, h = p.summary:GetWidth(), p.summary:GetHeight()
    if not w or w <= 0 then return end
    local n = p.cards[5]:IsShown() and 5 or 4
    local cw = floor((w - (n - 1) * 8) / n)
    for i = 1, n do
        local c = p.cards[i]
        c:ClearAllPoints()
        c:SetPoint("BOTTOMLEFT", (i - 1) * (cw + 8), 0)
        c:SetSize(cw, 94)
    end
end

local function DrawSummary(p)
    local t, days = Sum(p), p.days or 90
    local points, what = Course(p)
    p.plot.title:SetText(what)
    p.plot.empty:SetText("The graph starts once there are two days to show.")
    local last = #points > 1 and points[#points][2] - points[#points - 1][2]
    p.plot.note:SetText(last and "Last day " .. W.C(last < 0 and W.RED or W.GREEN, (last < 0 and "" or "+") .. A.Copper(last)) or "")
    p.plot:Set(points, function(v, short) return short and (CF.Crafts.Short(v)) or A.Copper(v) end)
    local gold = what == "Gold you had each day" and #points > 0
    p.cards[5]:SetShown(gold)
    PlaceCards(p)
    local function Day(copper) return A.Copper(copper / days) end
    p.cards[1]:Say({ { "Total", A.Copper(t.sold) }, { "Per day", Day(t.sold) }, { "Most from", t.top.sold or "-" } })
    p.cards[2]:Say({ { "Total", A.Copper(t.bought) }, { "Per day", Day(t.bought) }, { "Most on", t.top.bought or "-" } })
    p.cards[3]:Say({ { "Auction cut", A.Copper(t.cut) }, { "Deposits", A.Copper(t.lost) }, { "Didn't sell", tostring(t.nFailed) } })
    local color = t.left < 0 and W.RED or W.GREEN
    p.cards[4]:Say({ { "Total", W.C(color, A.Copper(t.left)) }, { "Per day", W.C(color, Day(t.left)) }, t.unknown > 0 and { "Without a price", tostring(t.unknown) } or nil })
    if gold then
        local lo, hi = points[1][2], points[1][2]
        for _, x in ipairs(points) do lo, hi = min(lo, x[2]), max(hi, x[2]) end
        p.cards[5]:Say({ { "Now", A.Copper(points[#points][2]) }, { "Highest", A.Copper(hi) }, { "Lowest", A.Copper(lo) } })
    end
end

local FAILED = { expired = true, cancelled = true }
local ORDER = { "posted", "bought", "sold", "expired", "cancelled" }
local function Draw(p)
    local summary = p.kind == "summary"
    p.summary:SetShown(summary)
    p.details:SetShown(not summary)
    p.search:SetShown(not summary)
    p.views:Select(p.kind or "all")
    p.total:SetText(Totals(p))
    if summary then return DrawSummary(p) end
    local rows = {}
    if p.kind == "profit" then
        for _, s in ipairs(L.Profit(Pickers(p))) do rows[#rows + 1] = ProfitRow(s) end
        p.list:SetData(rows, "Nothing was both bought and sold in that time.")
    else
        local kinds = p.kind == "failed" and { "expired", "cancelled" } or p.kind and p.kind ~= "all" and { p.kind } or ORDER
        for _, e in ipairs(List(p, kinds)) do
            local money = not FAILED[e.kind]
            rows[#rows + 1] = { cols = { date("%b %d", e.t), WORDS[e.kind], e.name, CharName(e.char), tostring(e.n), money and A.Copper(e.copper) or "" }, tip = EntryTip(e),
                r = money and 0.9 or 0.6, g = money and 0.9 or 0.6, b = money and 0.9 or 0.6,
                onClick = e.key and A.OpenChart and function() A.OpenChart(e.key) end or nil }
        end
        p.list:SetData(rows, ledger.active and "Nothing yet. Buying and posting are written down as you do them, sales when you open a mailbox."
            or "The ledger is off: switch it on in /cf > The Market > Ledger.")
    end
end

local function Refresh(p)
    wipe(p.chars)
    p.chars[1] = { false, "All characters" }
    for _, c in ipairs(Data().chars) do p.chars[#p.chars + 1] = { c, CharName(c) } end
    for _, w in ipairs(p.picks) do w.Refresh() end
    -- The days' sums go back further than the details.
    local spent, sold, first = 0, 0, nil
    for day, d in pairs(L.Days()) do spent, sold, first = spent + d.spent + d.fees + d.deposits, sold + d.sold + d.returned - d.cut, min(first or day, day) end
    p.old:SetText(first and ("Since %s: %s earned, %s spent at the auction house."):format(date("%b %d %Y", first * DAY + DAY / 2), A.Copper(sold), A.Copper(spent)) or "")
    Draw(p)
end

local shown = {}        -- the page while it's on the screen, for changes
local function BuildLedger(p)
    p.kind, p.char, p.days, p.text, p.chars = "summary", false, 30, "", {}
    p.views = W.Tabs(p, VIEWS, function(key) p.kind = key; Draw(p) end)
    p.views.tight = true
    p.views:SetPoint("TOPLEFT")
    p.views:Place(600)
    local function Pick(options, field, x)
        local w = W.Pick(p, "", options, function() return p[field] end, function(v) p[field] = v; Draw(p) end)
        w:SetSize(150, 24)
        w:SetPoint("TOPRIGHT", x, -1)
        w.button:ClearAllPoints()
        w.button:SetPoint("RIGHT")
        return w
    end
    p.picks = { Pick(TIMES, "days", 0), Pick(p.chars, "char", -128) }

    p.summary = CreateFrame("Frame", nil, p)
    p.summary:SetPoint("TOPLEFT", 0, -36)
    p.summary:SetPoint("BOTTOMRIGHT", 0, 20)
    p.cards = {}
    for i, title in ipairs({ "Sales", "Purchases", "Costs", "Profit", "Gold" }) do p.cards[i] = MakeCard(p.summary, title) end
    p.plot = A.Plot(p.summary)
    p.plot:SetPoint("TOPLEFT")
    p.plot:SetPoint("BOTTOMRIGHT", 0, 102)
    p.summary:SetScript("OnSizeChanged", function() if p:IsVisible() and p.kind == "summary" then DrawSummary(p) end end)

    p.details = CreateFrame("Frame", nil, p)
    p.details:SetPoint("TOPLEFT", 0, -36)
    p.details:SetPoint("BOTTOMRIGHT", 0, 20)
    p.search = W.EditBox(p.details, 240, "Filter by name", function(text) p.text = text; if p.list then Draw(p) end end)
    p.search:SetPoint("TOPLEFT")
    p.head = W.ListHeader(p.details, COLUMNS, { "When", "What", "Item", "Character", "How many", "In all" })
    p.head:SetPoint("TOPLEFT", 0, -30)
    p.head:SetPoint("TOPRIGHT", 0, -30)
    p.list = W.List(p.details, COLUMNS, 22, 14)
    p.list:SetPoint("TOPLEFT", 0, -50)
    p.list:SetPoint("BOTTOMRIGHT", 0, 22)
    p.total = W.Text(p.details, 11, 0.8, 0.83, 0.87)
    p.total:SetPoint("BOTTOMLEFT", 0, 3)
    p.total:SetPoint("BOTTOMRIGHT", 0, 3)
    p.old = W.Text(p, 11, 0.55, 0.58, 0.62)
    p.old:SetPoint("BOTTOMLEFT")
    p.old:SetPoint("BOTTOMRIGHT")
end

local queued
L.OnChange(function()
    if queued or not next(shown) then return end
    queued = true
    C_Timer.After(0.2, function() queued = nil; for p in pairs(shown) do if p:IsVisible() then CF.Try("ledger page", Refresh, p) end end end)
end)

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
ledger = CF:NewFeature("market", {
    key = "ledger", label = "Ledger", page = "ledger",
    tip = "Writes down what you post, buy and sell at the auction house, and what expires or is cancelled, for all your characters. "
        .. "Sales are read from auction mail when you open a mailbox, before anything is taken out. Gold goes on counting the money by itself.",
    options = {
        { label = "Open the ledger", kind = "button", width = 140, click = function() A.OpenBook("ledger") end, when = function(f) return f.active end },
        { key = "days", label = "Keep the details for (days)", kind = "stepper", min = 14, max = 365, step = 1, big = 30, default = 90,
          tip = "What a whole day came to is kept for good." },
    },
    events = {
        AUCTION_HOUSE_AUCTION_CREATED = Posted,
        AUCTION_HOUSE_POST_ERROR = function() post = nil end,
        COMMODITY_PRICE_UPDATED = function(_, _, total) if quote then quote.copper = Num(total) end end,
        COMMODITY_PRICE_UNAVAILABLE = function() quote = nil end,
        COMMODITY_PURCHASE_FAILED = function() quote = nil end,
        COMMODITY_PURCHASE_SUCCEEDED = function()
            if quote and quote.go and quote.copper then Bought(quote.key, nil, quote.n, quote.copper) end
            quote = nil
        end,
        AUCTION_HOUSE_PURCHASE_COMPLETED = function(_, id)
            local b = bids[Num(id) or 0]
            if b then bids[id] = nil; Bought(b.key, b.name, 1, b.copper) end
        end,
        AUCTION_CANCELED = function(_, id)
            id = Num(id)
            if id and cancels[id] then Sum(time(), "fees", cancels[id]); cancels[id] = nil end
        end,
        AUCTION_HOUSE_CLOSED = function() post, quote = nil, nil; wipe(bids); wipe(cancels) end,
        MAIL_SHOW = function() isOpen = true; wipe(here); wipe(waiting) end,
        MAIL_INBOX_UPDATE = function(f) Read(f) end,
        MAIL_CLOSED = function() isOpen = false; wipe(here) end,
    },
    Enable = function(f)
        local H = C_AuctionHouse
        if H then
            f:Hook(H, "PostCommodity", function(_, loc, duration, n, each) Posting(true, loc, duration, n, each) end)
            f:Hook(H, "PostItem", function(_, loc, duration, n, bid, buyout) Posting(false, loc, duration, n, buyout or bid) end)
            f:Hook(H, "StartCommoditiesPurchase", function(_, id, n)
                id, n = Num(id), Num(n)
                quote = id and n and { key = id, n = n } or nil
            end)
            f:Hook(H, "ConfirmCommoditiesPurchase", function(_, id, n) if quote and quote.key == Num(id) and quote.n == Num(n) then quote.go = true end end)
            f:Hook(H, "PlaceBid", function(_, id, amount) Bidding(id, amount) end)
            f:Hook(H, "CancelAuction", function(_, id)
                id = Num(id)
                if id and H.GetCancelCost then cancels[id] = Num(H.GetCancelCost(id)) end
            end)
        end
        isOpen = MailFrame and MailFrame:IsShown() and true or false
        wipe(here)
        Prune(f:Opt("days"))
        if isOpen then Read(f) end
    end,
    Changed = function(f, option) if option == "days" then Prune(f:Opt("days")) end end,
    Disable = function() post, quote = nil, nil; wipe(bids); wipe(cancels) end,
})

A.Book({ key = "ledger", label = "Ledger", order = 70, feature = ledger, when = function() return ledger.active end, build = BuildLedger,
    show = function(p) shown[p] = true; Refresh(p) end, hide = function(p) shown[p] = nil end })
A.Command("ledger", function() A.OpenBook("ledger") end, "/cf ledger (what you bought and sold)")

---------------------------------------------------------------------------
-- Taking auction mail
---------------------------------------------------------------------------
-- One thing after another: money first, then items while there's room. Cash on delivery, mail from players
-- and game masters is never touched, and nothing is ever deleted by us (the game removes a mail it has
-- emptied). The next step waits until the game has done the last one.
local box, job

local function TellCollect(text) CF.Print(text, "Mail") end

local function Waiting()
    local money, items, mails = 0, 0, 0
    for i = 1, isOpen and GetInboxNumItems and Num((GetInboxNumItems())) or 0 do
        local m = AuctionMail(i)
        if m and (m.money > 0 or m.items > 0) then money, items, mails = money + m.money, items + m.items, mails + 1 end
    end
    return money, items, mails
end

local function DrawBox()
    if not box then return end
    local money, items, mails = Waiting()
    box.text:SetText(mails == 0 and "No auction mail with anything in it." or ("%s: %s%s"):format(Plural(mails, "auction mail"),
        money > 0 and A.Copper(money) or "", items > 0 and (money > 0 and ", " or "") .. Plural(items, "stack") or ""))
    box.go.text:SetText(job and "Stop" or "Take auction mail")
    box.go:SetAlpha((job or mails > 0) and 1 or 0.4)
    box:SetHeight(44 + box.text:GetStringHeight())
end

local function Finish(why)
    local j = job
    if not j then return end
    job = nil
    local text = (j.money > 0 or j.items > 0) and ("took %s%s."):format(j.money > 0 and A.Copper(j.money) or "",
        j.items > 0 and (j.money > 0 and " and " or "") .. Plural(j.items, "stack") or "") or "nothing was taken."
    if why then text = text .. " Stopped: " .. why .. "." end
    if j.failed > 0 then text = text .. (" The game wouldn't give %s."):format(Plural(j.failed, "thing")) end
    local n, total = GetInboxNumItems()
    n, total = Num(n) or 0, Num(total) or 0
    if total > n and not why then text = text .. (" %d more are waiting: open the mailbox again in a minute."):format(total - n) end
    TellCollect(text)
    DrawBox()
end

-- What a step was about; when any of it is different the step is done.
local function State(i)
    local n, total = GetInboxNumItems()
    local m = Num(n) and i <= n and AuctionMail(i)
    return ("%s|%s|%s"):format(tostring(n), tostring(total), m and ("%s|%d|%d"):format(m.subject, m.money, m.items) or "")
end
local function Tag(m, what) return ("%s|%d|%s"):format(m.subject, floor(m.days * 24), what) end

local Step
local function Poll(tries)
    local j = job
    if not j then return end
    if not isOpen then return Finish("the mailbox closed") end
    if C_Mail and C_Mail.IsCommandPending and C_Mail.IsCommandPending() then
        if tries <= 0 then return Finish("the mailbox is busy") end
        return collect:After(0.15, function() if job == j then Poll(tries - 1) end end)
    end
    if j.now then
        local now = j.now
        if State(now.i) == now.state and not now.refused then
            if tries > 0 then return collect:After(0.15, function() if job == j then Poll(tries - 1) end end) end
            now.refused = true
        end
        if now.refused then j.failed, j.bad[now.tag] = j.failed + 1, true
        else j.money, j.items = j.money + (now.money or 0), j.items + (now.money and 0 or 1) end
        j.now = nil
    end
    Step()
end

local function Free()
    local free, all = CF.Loot.Room()
    return all == 0 or free > 0
end

function Step()
    local j = job
    local n = Num((GetInboxNumItems())) or 0
    if collect:Opt("money") then
        for i = 1, n do
            local m = AuctionMail(i)
            if m and m.money > 0 and not j.bad[Tag(m, "money")] then
                j.now = { i = i, state = State(i), tag = Tag(m, "money"), money = m.money }
                TakeInboxMoney(i)
                return collect:After(0.15, function() if job == j then Poll(30) end end)
            end
        end
    end
    if collect:Opt("items") then
        for i = 1, n do
            local m = AuctionMail(i)
            if m and m.items > 0 then
                for a = 1, ATTACHMENTS_MAX_RECEIVE or ATTACHMENTS_MAX or 16 do
                    if Plain((GetInboxItem(i, a))) and not j.bad[Tag(m, a)] then
                        if not Free() then return Finish("your bags are full") end
                        j.now = { i = i, state = State(i), tag = Tag(m, a) }
                        TakeInboxItem(i, a)
                        return collect:After(0.15, function() if job == j then Poll(30) end end)
                    end
                end
            end
        end
    end
    Finish()
end

local function Collect()
    if job then return Finish("you stopped it") end
    if not (isOpen and TakeInboxMoney and TakeInboxItem and GetInboxItem) then return end
    local _, _, mails = Waiting()
    if mails == 0 then return end
    if ledger.active then Read(ledger, true) end        -- written down before it's gone
    job = { money = 0, items = 0, failed = 0, bad = {} }
    DrawBox()
    Poll(30)
end

local function MailOpened(f)
    isOpen = true
    if not box and InboxFrame and MailFrame then
        box = CreateFrame("Frame", nil, InboxFrame, "BackdropTemplate")
        box:SetSize(190, 60)
        box:SetPoint("TOPLEFT", MailFrame, "TOPRIGHT", 4, -28)
        W.Flat(box, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
        box.text = W.Text(box, 11, 0.8, 0.8, 0.8)
        W.Span(box.text, box, 8, 8, nil, 8)
        box.go = W.Button(box, "Take auction mail", 174, 22, Collect)
        box.go:SetPoint("BOTTOMLEFT", 8, 8)
        W.Tooltip(box.go, "Money first, then items while your bags have room. Only mail from the auction house.")
        f.box = box
        W.ApplySkin()
    end
    if box then box:Show(); DrawBox() end
end

collect = CF:NewFeature("market", {
    key = "mailCollect", label = "Take auction mail", page = "ledger",
    tip = "A button beside your inbox that says what's in your auction mail and takes it, one after another, until it's done or your bags are full. "
        .. "Other mail stays as it is.",
    options = {
        { key = "money", label = "Money", default = true },
        { key = "items", label = "Items", default = true },
    },
    events = {
        MAIL_SHOW = MailOpened,
        MAIL_INBOX_UPDATE = function(f) if not f.soon then f.soon = true; f:After(0.1, function() f.soon = nil; DrawBox() end) end end,
        MAIL_FAILED = function() if job and job.now then job.now.refused = true end end,
        MAIL_CLOSED = function() isOpen = false; if job then Finish("the mailbox closed") end end,
    },
    Enable = function(f) f.soon = nil; if MailFrame and MailFrame:IsShown() then MailOpened(f) end end,
    Disable = function() job = nil; if box then box:Hide() end end,
})
