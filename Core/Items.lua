-- Items: how many you own and what they're worth, asked the same way everywhere.
--
--   CF.Items.Owned(itemID)       total across characters and the Warband bank, or nil when Stash is off
--   CF.Items.Vendor(itemID)      what a vendor pays for one, or nil while the game loads the item
--   CF.Items.Price(itemID)       auction price of one: copper, source name, time() it was read (if known)
--   CF.Items.BagSpace()          free slots, all slots (in bags that take anything), and { name, free, slots } per bag
--   CF.Items.Durability()        the most worn thing you wear in percent (nil: nothing wears), and { slot, pct } each, worst first
--   CF.Items.AddPrices(name, fn, place)   another source: fn(itemID) returns copper and maybe a time;
--                                place is where in the order it's asked (1 = first), else last
--
-- Counting is Stash's job; nothing else should scan bags for totals. Nothing here
-- starts an auction house scan: it reads what other addons and modules already know.

local _, CF = ...
local I = {}
CF.Items = I

function I.Owned(itemID)
    local S = CF.modules.stash
    if not (S and S.running and S.ForEachChar) then return nil end
    local n = S.Warband()[itemID] or 0
    S.ForEachChar(function(_, _, _, d)
        for _, where in ipairs({ "bags", "bank", "equipped" }) do n = n + (d[where] and d[where][itemID] or 0) end
    end)
    return n
end

function I.Vendor(itemID)
    local price = select(11, C_Item.GetItemInfo(itemID))
    return type(price) == "number" and price or nil
end

local sources = {}
function I.AddPrices(name, fn, place) table.insert(sources, place or #sources + 1, { name, fn }) end

function I.Price(itemID)
    for _, s in ipairs(sources) do
        local ok, copper, when = pcall(s[2], itemID)
        if ok and type(copper) == "number" and copper > 0 then return copper, s[1], when end
    end
end

-- Auctionator's public API, which other price addons answer too.
I.AddPrices("Auctionator", function(itemID)
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    return api and api.GetAuctionPriceByItemID("ConvrgeForever", itemID)
end)
-- What the Consumables shopping list read at the auction house.
I.AddPrices("Consumables", function(itemID)
    local m = CF.modules.consumes
    local p = m and m.db and m.db.prices[itemID]
    if p then return p.unit, p.t end
end)

---------------------------------------------------------------------------
-- What you carry and wear
---------------------------------------------------------------------------
local function Num(fn, ...)
    if type(fn) ~= "function" then return end
    local a, b = fn(...)
    a, b = CF.Plain(a), CF.Plain(b)
    return type(a) == "number" and a or nil, type(b) == "number" and b or nil
end

function I.BagSpace()
    local free, total, each = 0, 0, {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        local slots = Num(C_Container.GetContainerNumSlots, bag) or 0
        if slots > 0 then
            local left, family = Num(C_Container.GetContainerNumFreeSlots, bag)
            left = left or 0
            if (family or 0) == 0 then free, total = free + left, total + slots end    -- quivers and the like don't count
            each[#each + 1] = { name = C_Container.GetBagName and CF.Plain(C_Container.GetBagName(bag)) or "Bag " .. bag, free = left, slots = slots }
        end
    end
    return free, total, each
end

function I.Durability()
    local low, each = nil, {}
    for slot = 1, 19 do
        local now, full = Num(GetInventoryItemDurability, slot)
        if now and full and full > 0 then
            local pct = now / full * 100
            low = math.min(low or 100, pct)
            each[#each + 1] = { slot = slot, pct = pct }
        end
    end
    table.sort(each, function(a, b)
        if a.pct ~= b.pct then return a.pct < b.pct end
        return a.slot < b.slot
    end)
    return low, each
end
