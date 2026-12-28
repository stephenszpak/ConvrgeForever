-- Market: prices from our own scans, on tooltips and for every other module, and a panel at
-- the auction house to sell, look after your auctions, buy and watch, with a ledger and charts.
-- This file is the module and its pages; the features are in the other files here, made with
-- CF:NewFeature("market", { page = ... }).
--
--   A.Command(word, fn, usage)   a word after "/cf market", and after "/cf" itself
--
-- An item is meant by its key: the item ID as a number for what stacks (commodities) and for gear
-- without a random suffix, else the text "itemID:suffix". A.Key(link or itemID) makes it.
--
-- Prices.lua (all of it works with no feature on):
--   A.Price(key)             copper for one, time() it was seen, where from ("scan", "guild", ...); nil: unknown
--   A.Average(key, days)     the usual price over the days we have (14), and how many days that is; nil: too few
--   A.History(key)           { { day, low, usual, quantity }, ... }, the oldest first; day = floor(time() / 86400)
--   A.Saw(key, copper, quantity)   a price seen at the auction house just now (any feature that searches calls it)
--   A.OnPrices(fn)           fn() when prices changed, not more than twice a second
-- Ask.lua: the one line for questions to the auction house, so features don't trip over the game's limits
--   A.Open()                 is the auction house open
--   A.Ask(def)               def = { key =, done = fn(results), failed = fn(why), first = true to jump the line }:
--                            every auction of an item; results = { { price (each), quantity, own (of those, yours), mine, id,
--                            others = there are others' at this price, left = seconds }, ... }, the cheapest first
--   A.AskMany(keys, done)    the lowest price and quantity of up to 100 items in one question: { [key] = { price, quantity } }
--   A.Stop(def), A.Busy(), A.Hold(seconds) (no questions for a moment), A.Browse(def), A.OnOpen(fn), A.OnClose(fn)
-- Panel.lua: the panel beside the auction house
--   A.Tab{ key, label, order, build = fn(page), show = fn(page), hide = fn(page), when = fn() }
--   A.OpenTab(key), A.TabShown(key), A.PanelChanged()
-- Book.lua: the big window: A.Book(def), A.OpenBook(key), A.Plot(parent)
-- Buy.lua: A.Buying (.Look, .Start, .Confirm, .Cheapest, .Find) is the only way anything here buys; A.Watch the watch list
-- Sell.lua: A.Sell; Mine.lua: A.Mine; Charts.lua: A.Chart(parent, key, days), A.OpenChart(key)
-- Ledger.lua:
--   A.Ledger.Bought(key), .Sold(key), .Rate(key)    see there
--
-- Money moves only on the player's own click, for what that click showed: posting, bidding, buying,
-- cancelling. Prices can be scanned on a click, or by itself when the player switched that on.

local _, CF = ...
local M = CF:NewModule("market", {
    title = "Market",
    short = "Auction prices, selling, buying and a ledger",
    description = "Auction prices from your own scans, selling, undercut auctions, a watch list, deals, and a ledger of what you bought and sold.",
    group = "account",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local A = {}
CF.Market = A

M.pages = {}
for _, t in ipairs({
    { "prices", "Prices" },
    { "tooltips", "Bags & tooltips" },
    { "selling", "Selling" },
    { "buying", "Buying" },
    { "ledger", "Ledger" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("market", { key = t[1], label = t[2], note = t[3] })
end

A.commands, A.usage = {}, {}
function A.Command(word, fn, usage)
    A.commands[word], CF.words[word] = fn, "market"
    A.usage[#A.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = A.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("market") else CF.Print(table.concat(A.usage, ", "), M.title) end
end

function A.Key(item)
    if type(item) == "number" then return item end
    if type(item) ~= "string" then return nil end
    -- item:ID:enchant:gem1:gem2:gem3:gem4:suffix:...
    local id, suffix = item:match("item:(%d+):[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d*)")
    id = tonumber(id or item:match("item:(%d+)") or item:match("^(%d+)"))
    suffix = tonumber(suffix ~= "" and suffix or item:match("^%d+:(%-?%d+)$"))
    if id and suffix and suffix ~= 0 then return id .. ":" .. suffix end
    return id
end
function A.ItemID(key) return type(key) == "number" and key or tonumber((tostring(key):match("^%d+"))) end
