-- The market: the prices themselves. Everything read at the auction house ends up here, per ruleset
-- and side, and other modules get it through CF.Items.Price. Works with no feature on.
--
--   A.Price(key)               copper for one, time() it was seen, "scan" | "search" | "guild"; nil: unknown
--   A.Average(key, days)       the usual price over the days we have, how many days that is; nil: too few (3)
--   A.History(key)             { { day, low, usual, quantity }, ... }, the oldest first
--   A.Saw(key, copper, quantity, usual, source, at)   the last three are for our own files
--   A.OnPrices(fn)
--   A.Usual(rows)              the usual price in a list { { price, quantity }, ... }, the cheapest first
--   A.Cut()                    the share the auction house keeps of a sale: 0.05, at a neutral one 0.15
--   A.Side()                   "Horde", "Alliance" or "Neutral": whose prices are used right now
--   A.EachPrice(fn)            fn(key) for all we have a price of
--   A.Age(at)                  "20 min", "3 h", "2 days"
--   A.ScannedAt(at)            when the last whole scan ended on this side; with a time: remembers it
--   ConvrgeForever_GetAuctionPrice(itemID or link)    for other addons: copper, time(), source; nil: unknown
--
-- Saved in db.prices["<ruleset>|<side>"][key] = "<when>~<source>~<day>.<low>.<usual>.<quantity>,...", numbers in
-- base 36, days counted from DAY0, the oldest day first. usual is empty when it's the same as low. Tens of thousands
-- of these load at login, so one is only read when it's asked for.
--
-- The client's auction house table still lists Alliance, Horde and neutral houses, the neutral ones (Booty Bay,
-- Gadgetzan, Everlook) with a 15% cut. Nothing in it says they share auctions, so each side has its own prices:
-- should they turn out to be shared, the worst of it is that each side wants its own scan.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local Plain = CF.Plain
local floor, max, min = math.floor, math.max, math.min

local DAY, DAY0 = 86400, 20000
local KEEP, MIN_DAYS, USUAL_DAYS = 21, 3, 14
local MAX_PRICE = 99999999999          -- far above what the game lets anybody ask
local SOURCE = { s = "scan", q = "search", g = "guild" }
local CODE = { scan = "s", search = "q", guild = "g" }
local NEUTRAL_MAPS = { [1434] = true, [1446] = true, [1452] = true }      -- Stranglethorn Vale, Tanaris, Winterspring

---------------------------------------------------------------------------
-- Numbers
---------------------------------------------------------------------------
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function Pack(n)
    n = floor(n)
    if n <= 0 then return "0" end
    local s = ""
    while n > 0 do
        local d = n % 36
        s = DIGITS:sub(d + 1, d + 1) .. s
        n = (n - d) / 36
    end
    return s
end
local function Unpack(s) return s and s ~= "" and tonumber(s, 36) or nil end
A.Pack36, A.Unpack36 = Pack, Unpack

---------------------------------------------------------------------------
-- Whose auction house
---------------------------------------------------------------------------
local neutral = false       -- standing at a neutral auction house

function A.Side()
    if neutral then return "Neutral" end
    local side = Plain((UnitFactionGroup("player")))
    return (side == "Alliance" or side == "Horde") and side or nil
end
function A.Cut() return neutral and 0.15 or 0.05 end

local function Where(at)
    local side, ruleset = A.Side(), CF.Ruleset()
    return side and ruleset and ruleset .. "|" .. side or nil
end

local function Store(make)
    local where = M.db and Where()
    if not where then return nil end
    if not M.db.prices then
        if not make then return nil end
        M.db.prices = {}
    end
    if not M.db.prices[where] and make then M.db.prices[where] = {} end
    return M.db.prices[where]
end

---------------------------------------------------------------------------
-- One item
---------------------------------------------------------------------------
local cache = {}        -- [saved text] = { day, low, usual, quantity } of its last day, a few thousand at most
local cached = 0

local function Last(text)
    local p = cache[text]
    if p then return p end
    local when, source, d, low, usual, n = text:match("^(%w+)~(%a)~.-(%w+)%.(%w+)%.(%w*)%.(%w+)$")
    if not when then return nil end
    low = Unpack(low)
    p = { day = Unpack(d) + DAY0, low = low, usual = Unpack(usual) or low, n = Unpack(n), t = Unpack(when), source = SOURCE[source] or "scan" }
    if cached > 4000 then cache, cached = {}, 0 end
    cache[text], cached = p, cached + 1
    return p
end

function A.Price(key)
    local store = Store()
    local text = store and store[A.Key(key)]
    local p = text and Last(text)
    if p then return p.low, p.t, p.source end
end

function A.History(key)
    local store = Store()
    local text = store and store[A.Key(key)]
    local out = {}
    for d, low, usual, n in (text and text:match("~%a~(.*)$") or ""):gmatch("(%w+)%.(%w+)%.(%w*)%.(%w+)") do
        low = Unpack(low)
        out[#out + 1] = { Unpack(d) + DAY0, low, Unpack(usual) or low, Unpack(n) }
    end
    return out
end

function A.Average(key, days)
    local from, list = floor(time() / DAY) - (days or USUAL_DAYS), {}
    for _, p in ipairs(A.History(key)) do if p[1] > from then list[#list + 1] = p[3] end end
    if #list < MIN_DAYS then return nil end
    table.sort(list)
    local mid = floor((#list + 1) / 2)
    return #list % 2 == 1 and list[mid] or floor((list[mid] + list[mid + 1]) / 2 + 0.5), #list
end

-- The middle of the cheapest third, by quantity: one silly auction at either end doesn't move it.
function A.Usual(rows)
    local all = 0
    for _, r in ipairs(rows) do all = all + (r.quantity or r[2] or 1) end
    if all == 0 then return nil end
    local half, seen = max(1, all / 3) / 2, 0
    for _, r in ipairs(rows) do
        seen = seen + (r.quantity or r[2] or 1)
        if seen >= half then return r.price or r[1] end
    end
end

---------------------------------------------------------------------------
-- News
---------------------------------------------------------------------------
local watchers, soon, last = {}, false, -1
function A.OnPrices(fn) watchers[#watchers + 1] = fn end
local function Changed()
    if soon then return end
    soon = true
    C_Timer.After(max(0.05, last + 0.5 - GetTime()), function()
        soon, last = false, GetTime()
        for _, fn in ipairs(watchers) do CF.Try("prices", fn) end
    end)
end

local function Whole(v, least) v = Plain(v); return type(v) == "number" and v >= least and v <= MAX_PRICE and floor(v) or nil end

function A.Saw(key, copper, quantity, usual, source, at)
    key, copper, quantity = A.Key(key), Whole(copper, 1), Whole(quantity, 0) or 0
    local store = M.running and key and copper and Store(true)
    if not store then return false end
    at = at or time()
    local day, text = floor(at / DAY) - DAY0, store[key]
    local old, points = text and Last(text), text and text:match("~%a~(.*)$")
    if old and at < old.t then return false end
    usual = Whole(usual, 1)
    if not usual then usual = old and old.day - DAY0 == day and old.usual or copper end
    if points and old.day - DAY0 == day then points = points:match("^(.*),[^,]*$") end      -- today's again
    local point = ("%s.%s.%s.%s"):format(Pack(day), Pack(copper), usual ~= copper and Pack(usual) or "", Pack(quantity))
    points = points and points .. "," .. point or point
    -- Days that are too old go; the first is the oldest.
    while true do
        local first, rest = points:match("^(%w+)%.[^,]*,(.*)$")
        if not first or Unpack(first) > day - KEEP then break end
        points = rest
    end
    store[key] = ("%s~%s~%s"):format(Pack(at), CODE[source or "search"] or "q", points)
    if A.Share and source ~= "guild" then A.Share(key) end      -- Scan.lua, while prices are shared
    Changed()
    return true
end

function A.EachPrice(fn)
    local store = Store()
    for key in pairs(store or {}) do fn(key) end
end

function A.ScannedAt(at)
    local where = M.db and Where()
    if not where then return nil end
    if at then M.db.scanned = M.db.scanned or {}; M.db.scanned[where] = at end
    return M.db.scanned and M.db.scanned[where]
end

function A.Age(at)
    local s = max(0, time() - at)
    if s < 60 then return "less than a minute" end
    if s < 3600 then return ("%d min"):format(s / 60) end
    if s < DAY then return ("%d h"):format(s / 3600) end
    local d = floor(s / DAY)
    return d == 1 and "1 day" or d .. " days"
end

---------------------------------------------------------------------------
-- Where we are, and tidying up
---------------------------------------------------------------------------
CF.On("AUCTION_HOUSE_SHOW", function()
    local map = Plain(C_Map.GetBestMapForUnit("player"))
    local npc = Plain((UnitFactionGroup("npc")))
    neutral = NEUTRAL_MAPS[map] and npc ~= "Alliance" and npc ~= "Horde" or false
end)
CF.On("AUCTION_HOUSE_CLOSED", function() neutral = false end)

-- Items not seen for a long time go, a few thousand looked at per second and only once a day.
function A.Prune(all)
    local stores, old = M.db and M.db.prices, time() - 60 * DAY
    if not stores then return end
    local list = {}
    for where, store in pairs(stores) do for key in pairs(store) do list[#list + 1] = { store, key } end end
    local at = 0
    local function Some()
        for _ = 1, all and #list or 500 do
            at = at + 1
            local e = list[at]
            if not e then return end
            local text = e[1][e[2]]
            local when = type(text) == "string" and Unpack(text:match("^(%w+)~%a~"))
            if not when or when < old then e[1][e[2]] = nil end
        end
        C_Timer.After(0.1, Some)
    end
    Some()
end
CF.On("PLAYER_LOGIN", function()
    C_Timer.After(25, function()
        if not M.running or InCombatLockdown() then return end
        local today = floor(time() / DAY)
        if M.db.pruned == today then return end
        M.db.pruned = today
        A.Prune()
    end)
end)

---------------------------------------------------------------------------
-- For the rest of the addon, and for other addons
---------------------------------------------------------------------------
-- Which source is asked first is an option on the scan's card (Scan.lua).
local function First() local f = CF:Feature("market", "scan"); return not f or f:Opt("first") ~= "THEIRS" end
local function Ours(want)
    return function(itemID)
        if M.running and First() == want then return A.Price(itemID) end
    end
end
CF.Items.AddPrices("Our scans", Ours(true), 1)
CF.Items.AddPrices("TSM", function(itemID)
    local api = TSM_API
    if not (api and api.GetCustomPriceValue) or type(itemID) ~= "number" then return nil end
    for _, source in ipairs({ "DBMinBuyout", "DBMarket" }) do
        local ok, copper = pcall(api.GetCustomPriceValue, source, "i:" .. itemID)
        if ok and type(copper) == "number" and copper > 0 then return floor(copper) end
    end
end, 3)
CF.Items.AddPrices("Our scans", Ours(false), 4)

function ConvrgeForever_GetAuctionPrice(item)
    local key = A.Key(item)
    if key and M.running then return A.Price(key) end
end
