-- Market: one line for questions to the auction house. The game answers a limited number of
-- searches a minute and only one at a time, so every feature asks here and they take turns.
--
--   A.Open()              is the auction house open
--   A.Ask(def)            every auction of an item: def = { key, done = fn(results), failed = fn(why), first }
--                         first = true jumps the line. results = { { price (each), quantity, mine, id, others, left,
--                         link, bid }, ... }, the cheapest first; auctions with only a bid are left out.
--                         results.more = true: there were more than we read (def.pages, 10 by default).
--                         A key without a suffix finds only items without one; def.any = true finds every kind.
--                         def.itemKey: the game's own key of the item, when it's at hand (from the bags).
--                         An item that doesn't stack and gets no answer, or an empty one, is searched by name, which tells
--                         the key it's really listed under, and asked for again. If that fails too, def.summary = true
--                         takes what the search by name said: one row with the lowest price and how many there are in
--                         all (row.summary), else it's "no answer"
--                         why = "closed", "stopped", "unknown" (the game doesn't know the item) or "no answer"
--   A.AskMany(keys, done, failed)   { [key] = { price, quantity } } for those on sale. More than 100 are asked in parts
--   A.Browse(def)         a browse search with all its pages: def = { query, page = fn(results, full), done, failed };
--                         questions about single items go in between its pages
--   A.Stop(def)           takes a question back (what A.Ask, A.AskMany and A.Browse return)
--   A.Busy()              is anything asked or waiting
--   A.Hold(seconds)       ask nothing for so long, such as while a purchase is on its way
--   A.OnOpen(fn), A.OnClose(fn)
--   A.ItemKey(key, bare)  the game's item key; bare: without item level and suffix, as its sell search wants it
--   A.FromItemKey(k)      our key for one of the game's
--
-- The answers also land in the game's own lists, so a browse question changes what its Browse page shows.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local Plain = CF.Plain

local WAIT, TRIES = 8, 2            -- seconds for an answer, and how often it's asked
local SOON = 4                      -- seconds until what doesn't stack is searched by name instead
local FIND_PAGES = 5
local PER_MINUTE = 80               -- the game allows 100 searches a minute, for all addons together
local LEARN = 4                     -- seconds for the game to tell what an item is
local WEAPON, ARMOR = 2, 4

local isOpen = false
local line, now = {}, nil           -- waiting jobs; the one being answered
local sent = {}                     -- GetTime() of our searches in the last minute
local holdTill = 0
local onOpen, onClose = {}, {}
local Next

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end

function A.Open() return isOpen end
function A.OnOpen(fn) onOpen[#onOpen + 1] = fn end
function A.OnClose(fn) onClose[#onClose + 1] = fn end
function A.Busy() return now ~= nil or #line > 0 end
function A.Hold(seconds) holdTill = GetTime() + seconds; if isOpen then C_Timer.After(seconds + 0.05, function() Next() end) end end

---------------------------------------------------------------------------
-- Keys
---------------------------------------------------------------------------
local function IsGear(id)
    local class = select(6, C_Item.GetItemInfoInstant(id))
    return class == WEAPON or class == ARMOR
end

-- Some things that aren't gear (recipes) are listed under a level too, and only that key finds them.
-- No table tells it, so it's remembered from every key the game shows us.
local levels = {}
local function Learn(k)
    local id, level = Num(k.itemID), Num(k.itemLevel)
    if id and level and (level > 0 or levels[id]) and (Num(k.itemSuffix) or 0) == 0 and not IsGear(id) then levels[id] = level end
end

function A.ItemKey(key, bare)
    local id = A.ItemID(key)
    local level, suffix = 0, 0
    if not bare then
        suffix = type(key) == "string" and tonumber(key:match(":(%-?%d+)$")) or 0
        if IsGear(id) then level = Num((select(4, C_Item.GetItemInfo(id)))) or 0 else level = levels[id] or 0 end
    end
    return C_AuctionHouse.MakeItemKey(id, level, suffix, 0)
end

function A.FromItemKey(k)
    local id, suffix = k and Num(k.itemID), k and Num(k.itemSuffix)
    if not id then return nil end
    Learn(k)
    return suffix and suffix ~= 0 and id .. ":" .. suffix or id
end

---------------------------------------------------------------------------
-- Reading answers
---------------------------------------------------------------------------
local function Whose(r)
    local owners = Num(r.totalNumberOfOwners) or (type(r.owners) == "table" and #r.owners) or 1
    local own, account = Plain(r.containsOwnerItem) and 1 or 0, Plain(r.containsAccountItem) and 1 or 0
    if own + account == 0 then return false, true end
    return true, owners > own + account
end

local function ReadGoods(id)
    local out = {}
    for i = 1, C_AuctionHouse.GetNumCommoditySearchResults(id) or 0 do
        local r = C_AuctionHouse.GetCommoditySearchResultInfo(id, i)
        local price, n = r and Num(r.unitPrice), r and Num(r.quantity)
        if price and n and price > 0 and n > 0 then
            local mine, others = Whose(r)
            out[#out + 1] = { price = price, quantity = n, own = mine and math.min(n, Num(r.numOwnerItems) or 0) or 0, mine = mine, others = others, id = Num(r.auctionID), left = Num(r.timeLeftSeconds) }
        end
    end
    return out
end

local function ReadGear(job)
    local out, all = {}, {}
    for i = 1, C_AuctionHouse.GetNumItemSearchResults(job.itemKey) or 0 do
        local r = C_AuctionHouse.GetItemSearchResultInfo(job.itemKey, i)
        local price, n = r and Num(r.buyoutAmount), r and Num(r.quantity) or 1
        if price and price > 0 and n > 0 then
            local mine, others = Whose(r)
            local key = A.FromItemKey(r.itemKey)
            local row = { price = price, quantity = n, mine = mine, others = others, id = Num(r.auctionID), left = Num(r.timeLeftSeconds),
                link = Plain(r.itemLink), bid = Num(r.bidAmount) or Num(r.minBid), key = key }
            if key then all[key] = all[key] or {}; table.insert(all[key], row) end
            if job.def.any or key == job.key then out[#out + 1] = row end
        end
    end
    return out, all
end

local function ByPrice(a, b) return a.price < b.price end
local function Tell(key, rows)      -- what was seen goes into the prices
    if not rows[1] or not A.Saw then return end
    table.sort(rows, ByPrice)
    local n = 0
    for _, r in ipairs(rows) do n = n + r.quantity end
    A.Saw(key, rows[1].price, n, A.Usual and A.Usual(rows))
end

---------------------------------------------------------------------------
-- The line
---------------------------------------------------------------------------
local function End(job, how, ...)
    if job.over then return end
    job.over = true
    if now == job then now = nil end
    for i, j in ipairs(line) do if j == job then table.remove(line, i) break end end
    local fn = job.def[how]
    if fn then CF.Try("auction house question", fn, ...) end
    if isOpen then Next() end
end

local function Room()
    local t = GetTime()
    while sent[1] and t - sent[1] >= 60 do table.remove(sent, 1) end
    return #sent < PER_MINUTE
end

local ticker
local function Later()
    if ticker then return end
    ticker = C_Timer.NewTicker(0.5, function()
        if not isOpen or #line == 0 then ticker:Cancel(); ticker = nil return end
        Next()
    end)
end

-- Something went out: wait for the answer, and ask again when none comes.
local Find
local function Await(job)
    job.token = (job.token or 0) + 1
    local token = job.token
    C_Timer.After(job.kind == "item" and not job.goods and SOON or WAIT, function()
        if job.over or job.token ~= token or now ~= job then return end
        if Find(job) then return end
        now = nil
        if job.tries >= TRIES then return End(job, "failed", "no response") end
        job.sent = false
        table.insert(line, 1, job)
        Next()
    end)
end

local function CanSend()
    if GetTime() < holdTill then return false end
    local ready = C_AuctionHouse.IsThrottledMessageSystemReady
    return Room() and (not ready or ready() and true or false)
end

local SEND = {}

-- true: it stacks, false: it doesn't, nil: not known yet; and whether it's gear.
local function Kind(id, itemKey)
    local info = C_AuctionHouse.GetItemKeyInfo(itemKey or A.ItemKey(id, true))
    if type(info) == "table" and Plain(info.isCommodity) ~= nil then return info.isCommodity and true or false, Plain(info.isEquipment) == true end
    return nil
end

-- Returns false when it can't go out yet; the next in line gets a turn then.
function SEND.item(job)
    local id = job.itemID
    local theirs = job.def.itemKey
    if type(theirs) ~= "table" or Num(theirs.itemID) ~= id then theirs = nil end
    if theirs then Learn(theirs) end
    local goods, gear = Kind(id, job.real or theirs)
    if goods == nil then
        job.since = job.since or GetTime()
        if GetTime() - job.since < LEARN then
            if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
            return false
        end
        local stack = Num((select(8, C_Item.GetItemInfo(id))))      -- it never said: go by whether it stacks
        if not stack then End(job, "failed", "unknown") return nil end
        goods, gear = stack > 1, IsGear(id)
    end
    -- Gear is asked for without level and suffix, everything else by exactly the key it's listed under.
    job.goods, job.itemKey, job.pages = goods, job.real or not goods and not gear and (theirs or A.ItemKey(id)) or A.ItemKey(id, true), 1
    local O = Enum.AuctionHouseSortOrder
    if goods then C_AuctionHouse.SendSearchQuery(job.itemKey, { { sortOrder = O.Price, reverseSort = false } }, false)
    elseif not gear or job.real then C_AuctionHouse.SendSearchQuery(job.itemKey, { { sortOrder = O.Buyout, reverseSort = false } }, false)
    -- Only the sell search finds every level and suffix of a piece of gear at once.
    else C_AuctionHouse.SendSellSearchQuery(job.itemKey, { { sortOrder = O.Buyout, reverseSort = false } }, false) end
    return true
end

local ours = false      -- our own browse question is going out
local function OurBrowse(fn, ...) ours = true; local ok, e = pcall(fn, ...); ours = false; if not ok then error(e, 0) end end

function SEND.many(job)
    local keys = {}
    for i, key in ipairs(job.keys) do keys[i] = A.ItemKey(key) end
    OurBrowse(C_AuctionHouse.SearchForItemKeys, keys, { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } })
    return true
end

function SEND.find(job)
    OurBrowse(C_AuctionHouse.SendBrowseQuery, { searchString = job.name, filters = {}, itemClassFilters = {},
        sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Name, reverseSort = false }, { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } } })
    job.pages = 1
    return true
end

function SEND.browse(job)
    if job.started and not job.disturbed then OurBrowse(C_AuctionHouse.RequestMoreBrowseResults)
    else
        job.started, job.disturbed, job.at = true, nil, 0
        local q = CF.DeepCopy(job.def.query or {})
        q.searchString, q.filters, q.itemClassFilters = q.searchString or "", q.filters or {}, q.itemClassFilters or {}
        q.sorts = q.sorts or { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false }, { sortOrder = Enum.AuctionHouseSortOrder.Name, reverseSort = false } }
        OurBrowse(C_AuctionHouse.SendBrowseQuery, q)
    end
    return true
end

function Next()
    if now or not isOpen or #line == 0 then return end
    if not CanSend() then return Later() end
    -- Between its pages a browse search keeps the game's result list, so nothing else that browses may start.
    local browsing
    for _, j in ipairs(line) do if j.kind == "browse" and j.started then browsing = j end end
    for i = 1, #line do
        local job = line[i]
        if not job then break end
        if not (browsing and browsing ~= job and job.kind ~= "item") then
            local ok, out = CF.Try("auction house question", SEND[job.kind], job)
            if job.over then return end      -- given up; End went on with the line
            if not ok then return End(job, "failed", "no response") end
            if out then
                for k, j in ipairs(line) do if j == job then table.remove(line, k) break end end
                now, job.sent, job.tries = job, true, (job.tries or 0) + 1
                sent[#sent + 1] = GetTime()
                return Await(job)
            end
        end
    end
    Later()     -- everything waits for the game to say what the items are
end

-- An item that got no answer is searched by name. True when that was the last step or is on its way.
function Find(job)
    if job.kind ~= "item" or job.goods then return false end
    if job.found then       -- that was done already, and asking under the right key gave nothing either
        if not job.def.summary then return false end
        End(job, "done", { { price = job.found.price, quantity = job.found.quantity, mine = job.found.mine, others = true, key = job.key, summary = true } })
        return true
    end
    if job.looked then return false end
    for _, j in ipairs(line) do if j.kind == "browse" and j.started then return false end end    -- it would lose its place
    job.name = Plain((C_Item.GetItemInfo(job.itemID)))
    if type(job.name) ~= "string" or job.name == "" then return false end
    now, job.looked, job.kind, job.first, job.tries, job.token = nil, true, "find", true, 0, job.token + 1
    table.insert(line, 1, job)
    Next()
    return true
end

local function Add(job, first)
    if not isOpen then
        C_Timer.After(0, function() if not job.over then End(job, "failed", "closed") end end)
        return job.def
    end
    job.def.job = job
    local at = #line + 1
    if first then at = 1; while line[at] and line[at].first do at = at + 1 end else
        for i, j in ipairs(line) do if j.kind == "browse" then at = i break end end       -- long searches let others through
        if job.kind == "browse" then at = #line + 1 end
    end
    job.first = first
    table.insert(line, at, job)
    Next()
    return job.def
end

function A.Ask(def)
    local id = A.ItemID(def.key)
    assert(id, "a question needs an item")
    return Add({ kind = "item", def = def, key = A.Key(def.key), itemID = id }, def.first)
end

function A.AskMany(keys, done, failed)
    local out, def = {}, nil
    def = { failed = failed, parts = math.max(1, math.ceil(#keys / 100)) }
    local function Part(n)
        local part = {}
        for i = (n - 1) * 100 + 1, math.min(#keys, n * 100) do part[#part + 1] = A.Key(keys[i]) end
        def.done = function(found)
            for k, v in pairs(found) do out[k] = v end
            if n < def.parts then Part(n + 1) else done(out) end
        end
        if #part == 0 then return C_Timer.After(0, function() def.done({}) end) end
        Add({ kind = "many", def = def, keys = part, found = {} })
    end
    Part(1)
    return def
end

function A.Browse(def) return Add({ kind = "browse", def = def, at = 0 }, def.first) end

function A.Stop(def) if def and def.job then End(def.job, "failed", "stopped") end end

---------------------------------------------------------------------------
-- Answers
---------------------------------------------------------------------------
local function ItemAnswer(job)
    local full
    if job.goods then full = C_AuctionHouse.HasFullCommoditySearchResults(job.itemID)
    else full = C_AuctionHouse.HasFullItemSearchResults(job.itemKey) end
    if not Plain(full) and job.pages < (job.def.pages or 10) then
        job.pages = job.pages + 1
        local more = job.goods and C_AuctionHouse.RequestMoreCommoditySearchResults or C_AuctionHouse.RequestMoreItemSearchResults
        if not Plain(more(job.goods and job.itemID or job.itemKey)) then return Await(job) end
    end
    if not job.goods and (C_AuctionHouse.GetNumItemSearchResults(job.itemKey) or 0) == 0 and Find(job) then return end
    local rows, all
    if job.goods then
        rows = ReadGoods(job.itemID)
        table.sort(rows, ByPrice)
        Tell(job.itemID, rows)
    else
        rows, all = ReadGear(job)
        table.sort(rows, ByPrice)
        for key, list in pairs(all) do Tell(key, list) end
    end
    rows.more = not Plain(full) and job.pages >= (job.def.pages or 10) or nil
    End(job, "done", rows)
end

local function Goods(id)
    if now and now.kind == "item" and now.goods and now.itemID == Num(id) then ItemAnswer(now) end
end
local function Gear(key)
    local job = now
    if not job or type(key) ~= "table" or Num(key.itemID) ~= job.itemID then return end
    if job.kind == "find" and job.itemKey then       -- late, but here after all
        if IsGear(job.itemID) then return end
        job.kind = "item"
    elseif job.kind ~= "item" or job.goods then return end
    -- One kind of a piece of gear isn't the answer about all of them. Anything else has one key, whatever we asked with.
    if IsGear(job.itemID) then
        for _, k in ipairs({ "itemLevel", "itemSuffix" }) do if (Num(key[k]) or 0) ~= (Num(job.itemKey[k]) or 0) then return end end
    else
        Learn(key)
        job.itemKey = key
    end
    ItemAnswer(job)
end
CF.On("COMMODITY_SEARCH_RESULTS_UPDATED", Goods)
CF.On("COMMODITY_SEARCH_RESULTS_ADDED", Goods)
CF.On("ITEM_SEARCH_RESULTS_UPDATED", Gear)
CF.On("ITEM_SEARCH_RESULTS_ADDED", Gear)

local function Bucket(b)
    local key, price, n = A.FromItemKey(b.itemKey), Num(b.minPrice), Num(b.totalQuantity)
    if key and price and price > 0 and n and n > 0 then return key, price, n end
end

-- A browse search somebody else started took the place of ours: ours goes again, from the start.
local function Disturbed(job)
    if job.redone and job.redone >= 3 then return End(job, "failed", "no response") end
    job.redone, job.disturbed, job.stolen = (job.redone or 0) + 1, true, nil
    now = nil
    table.insert(line, 1, job)
    Later()
end

local function Browsed()
    local job = now
    if not job or job.kind == "item" then return end
    if job.stolen then return Disturbed(job) end
    local results = C_AuctionHouse.GetBrowseResults() or {}
    local full = Plain(C_AuctionHouse.HasFullBrowseResults())
    if job.kind == "many" then
        local want = {}
        for _, key in ipairs(job.keys) do want[key] = true end
        for _, b in ipairs(results) do
            local key, price, n = Bucket(b)
            if key and want[key] then
                local old = job.found[key]
                if not old or price < old.price then job.found[key] = { price = price, quantity = n } end
            end
        end
        if not full and #results > 0 then
            OurBrowse(C_AuctionHouse.RequestMoreBrowseResults)
            return Await(job)
        end
        for key, v in pairs(job.found) do if A.Saw then A.Saw(key, v.price, v.quantity) end end
        return End(job, "done", job.found)
    end
    if job.kind == "find" then
        for _, b in ipairs(results) do
            local key, price, n = Bucket(b)
            if key == job.key and (not job.found or price < job.found.price) then
                job.found = { price = price, quantity = n, mine = Plain(b.containsOwnerItem) == true }
                job.real = b.itemKey
            end
        end
        if not job.found and not full and #results > 0 and job.pages < FIND_PAGES then
            job.pages = job.pages + 1
            OurBrowse(C_AuctionHouse.RequestMoreBrowseResults)
            return Await(job)
        end
        if not job.found then
            if full then return End(job, "done", {}) end        -- really nobody
            return End(job, "failed", "no response")
        end
        if A.Saw then A.Saw(job.key, job.found.price, job.found.quantity) end
        now, job.kind, job.tries, job.token = nil, "item", TRIES - 1, job.token + 1
        table.insert(line, 1, job)
        return Next()
    end
    local new = {}
    for i = job.at + 1, #results do
        local key, price, n = Bucket(results[i])
        if key then new[#new + 1] = { key = key, price = price, quantity = n, itemKey = results[i].itemKey } end
    end
    job.at, job.tries = #results, 0
    if job.def.page then CF.Try("auction house question", job.def.page, new, full) end
    if job.over then return end
    if full then return End(job, "done") end
    job.token = job.token + 1       -- answered: the next page is asked when it's its turn again
    now = nil
    table.insert(line, 1, job)
    for i = 2, #line do if line[i].kind == "item" then line[1], line[i] = line[i], line[1] break end end
    Next()
end
CF.On("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", Browsed)
CF.On("AUCTION_HOUSE_BROWSE_RESULTS_ADDED", Browsed)
CF.On("AUCTION_HOUSE_BROWSE_FAILURE", function() if now and now.kind ~= "item" then End(now, "failed", "no response") end end)

-- Did the player or another addon browse meanwhile?
local watched
local function Watch()
    if watched then return end
    watched = true
    for _, name in ipairs({ "SendBrowseQuery", "SearchForItemKeys", "SearchForFavorites" }) do
        if type(C_AuctionHouse[name]) == "function" then
            hooksecurefunc(C_AuctionHouse, name, function()
                if ours then return end
                if now and now.kind ~= "item" then now.stolen = true end
                for _, j in ipairs(line) do if j.kind == "browse" and j.started then j.disturbed = true end end
            end)
        end
    end
end

CF.On("AUCTION_HOUSE_THROTTLED_SYSTEM_READY", function() Next() end)
CF.On("ITEM_KEY_ITEM_INFO_RECEIVED", function() Next() end)
-- The game threw a question away. It doesn't say whose, so ours goes again; an answer that comes after all is fine too.
CF.On("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED", function()
    local job = now
    if not job or (job.dropped or 0) >= 5 then return end
    job.dropped, job.tries, job.token = (job.dropped or 0) + 1, math.max(0, job.tries - 1), job.token + 1
    if job.kind == "browse" then job.disturbed = true end
    now = nil
    table.insert(line, 1, job)
    Later()
end)

CF.On("AUCTION_HOUSE_SHOW", function()
    if isOpen then return end
    isOpen = true
    Watch()
    for _, fn in ipairs(onOpen) do CF.Try("auction house", fn) end
end)
CF.On("AUCTION_HOUSE_CLOSED", function()
    if not isOpen then return end
    isOpen = false
    local jobs = line
    if now then table.insert(jobs, 1, now) end
    line, now = {}, nil
    for _, job in ipairs(jobs) do End(job, "failed", "closed") end
    for _, fn in ipairs(onClose) do CF.Try("auction house", fn) end
end)
