-- Your auctions: the panel's My auctions tab. What you have up, what sold, and whether somebody
-- asks less than you; one click takes back one auction.
--
--   A.Mine.Read()            { { id, key, name, link, qty, each, bid, bidder, sold, left, state, ahead, same }, ... }
--   A.Mine.State(a, offers, list, allowed)   "lowest" | "matched" | "close" | "undercut", how many are ahead,
--                            how many others ask the same; offers as A.Ask gives them
--   A.Mine.Check()           asks for each item what others ask, one after another
--   A.Mine.Next()            the auction the Cancel button is about
--
-- What comes back from a cancelled auction goes to the top of the Sell tab (A.Sell.CameBack).

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W, Plain = CF.W, CF.Plain
local C = W.C
local Mine = { list = {}, seen = {}, picked = {} }
A.Mine = Mine

local feature, page, Draw
local WAIT = 10
local STALE = 300           -- seconds what others ask is trusted

local function Say(msg) CF.Print(msg, M.title) end
local function Coins(copper) return CF.Loot.Money(copper) end
local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Ready()
    local ready = C_AuctionHouse.IsThrottledMessageSystemReady
    return not ready or Plain(ready()) ~= false
end

---------------------------------------------------------------------------
-- What's up
---------------------------------------------------------------------------
-- The game gives the price of one for what stacks. Where the auction itself was among the
-- answers, that one's price is taken instead.
local function Each(a, offers)
    for _, r in ipairs(offers or {}) do if r.id == a.id and r.mine then return r.price end end
    return a.asked
end

function Mine.State(a, offers, list, allowed)
    local own = {}          -- how many of ours there are at each price: the game lumps equal prices together
    for _, b in ipairs(list or { a }) do
        if b.key == a.key and not b.sold and b.each then own[b.each] = (own[b.each] or 0) + b.qty end
    end
    local ahead, same = 0, 0
    for _, r in ipairs(offers) do
        local n = r.quantity or 1
        if r.mine then
            n = r.others and math.max(0, n - (own[r.price] or 0)) or 0
            own[r.price] = r.others and math.max(0, (own[r.price] or 0) - (r.quantity or 1)) or own[r.price]
        end
        if a.each and r.price < a.each then ahead = ahead + n
        elseif r.price == a.each then same = same + n end
    end
    local state = ahead > (allowed or 0) and "undercut" or ahead > 0 and "close" or same > 0 and "matched" or "lowest"
    return state, ahead, same
end

local function Judge()
    for _, a in ipairs(Mine.list) do
        local seen = Mine.seen[a.key]
        a.state, a.ahead, a.same = nil, nil, nil
        if seen and GetTime() - seen.at > STALE then Mine.seen[a.key], seen = nil, nil end
        if seen and not a.sold then a.each = Each(a, seen.offers) end
    end
    for _, a in ipairs(Mine.list) do
        local seen = Mine.seen[a.key]
        if seen and not a.sold and a.each then
            a.state, a.ahead, a.same = Mine.State(a, seen.offers, Mine.list, feature:Opt("allowed"))
        end
    end
end

local RANK = { undercut = 1, close = 2, matched = 3, lowest = 4 }
function Mine.Read()
    local list, owned = {}, {}
    for _, o in ipairs(C_AuctionHouse.GetOwnedAuctions and C_AuctionHouse.GetOwnedAuctions() or {}) do
        local id, qty = Num(o.auctionID), Num(o.quantity)
        local link = Plain(o.itemLink)
        local key = A.Key(link) or A.FromItemKey(o.itemKey)
        if id and qty and key then
            local sold = Num(o.status) == 1        -- Enum.AuctionStatus.Sold
            local bid, buyout = Num(o.bidAmount), Num(o.buyoutAmount)
            if buyout == 0 then buyout = nil end
            owned[id] = true
            list[#list + 1] = { id = id, key = key, link = link, qty = qty, asked = buyout, each = sold and (buyout or bid) or buyout,
                bid = bid, bidder = not sold and Plain(o.bidder) ~= nil or nil, sold = sold, left = Num(o.timeLeftSeconds),
                name = Plain((C_Item.GetItemInfo(link or A.ItemID(key)))) or W.ItemName(A.ItemID(key)) }
        end
    end
    Mine.list = list
    Judge()
    table.sort(list, function(a, b)
        if a.sold ~= b.sold then return b.sold end
        local x, y = RANK[a.state] or 5, RANK[b.state] or 5
        if x ~= y then return x < y end
        if a.name ~= b.name then return a.name < b.name end
        if a.each ~= b.each then return (a.each or 0) < (b.each or 0) end
        return a.id < b.id
    end)
    for id in pairs(Mine.picked) do if not owned[id] then Mine.picked[id] = nil end end
    if Mine.known then A.Sell.Prune(owned) end
    return list
end

-- Asks the game for the list again, as soon as it takes questions.
local asking
local function Refresh()
    if asking then return end
    asking = true
    local function Try()
        if not (feature.active and A.Open()) then asking = nil return end
        if not Ready() then return feature:After(0.5, Try) end
        asking = nil
        C_AuctionHouse.QueryOwnedAuctions({ { sortOrder = Enum.AuctionHouseSortOrder.Name, reverseSort = false } })
    end
    Try()
end

---------------------------------------------------------------------------
-- What others ask
---------------------------------------------------------------------------
local run       -- { keys, at, def }
function Mine.Check()
    if run or not A.Open() then return end
    local keys, had = {}, {}
    for _, a in ipairs(Mine.list) do
        if not a.sold and not had[a.key] then had[a.key] = true; keys[#keys + 1] = a.key end
    end
    if #keys == 0 then return end
    local mine = { keys = keys, at = 0, failed = 0 }
    run = mine
    local function Go()
        if run ~= mine then return end
        mine.at = mine.at + 1
        local key = keys[mine.at]
        if not key then
            run = nil
            if mine.failed > 0 then Say(("couldn't check %d of your items."):format(mine.failed)) end
            Mine.Read()
            return Draw()
        end
        mine.def = A.Ask({ key = key,
            done = function(offers)
                if run ~= mine then return end
                Mine.seen[key] = { at = GetTime(), offers = offers }
                Mine.Read()
                Draw()
                Go()
            end,
            failed = function() if run == mine then mine.failed = mine.failed + 1; Go() end end })
        Draw()
    end
    Go()
end
local function StopCheck()
    local old = run
    run = nil
    if old and old.def then A.Stop(old.def) end
end

---------------------------------------------------------------------------
-- Taking one back: one click, one auction
---------------------------------------------------------------------------
local going         -- { id, key, name, qty }: cancelled, waiting for the auction house

local function May(a)
    return not a.sold and Plain(C_AuctionHouse.CanCancelAuction(a.id)) and true or false
end

-- What you picked comes first; else whatever is undercut and has no bid.
function Mine.Next()
    local any = next(Mine.picked) ~= nil
    for _, a in ipairs(Mine.list) do
        if (any and Mine.picked[a.id] or not any and a.state == "undercut" and not a.bidder) and May(a) then return a end
    end
end

local function Cost(a) return Num(C_AuctionHouse.GetCancelCost(a.id)) or 0 end

local function Gone()
    local g = going
    if not g then return end
    going = nil
    Mine.picked[g.id] = nil
    A.Sell.CameBack(g.key, g.name, g.qty)
    for i, a in ipairs(Mine.list) do if a.id == g.id then table.remove(Mine.list, i) break end end
    Refresh()
    Draw()
end

local shown         -- what the button says right now: { id, cost, each, qty }
function Mine.Cancel()
    if going or not shown then return end
    if not A.Open() then return end
    local want = shown
    Mine.Read()
    local a = Mine.Next()
    if not a or a.id ~= want.id or a.qty ~= want.qty or a.each ~= want.each or Cost(a) ~= want.cost then
        Mine.trouble = "Something changed: check again before you click."
        return Draw()
    end
    if not Ready() then
        Mine.trouble = "The auction house is busy, click again in a moment."
        return Draw()
    end
    local function Go()
        if going or not A.Open() or not May(a) or Cost(a) ~= want.cost then return end
        local mine = { id = a.id, key = a.key, name = a.name, qty = a.qty }
        going, Mine.trouble = mine, nil
        C_AuctionHouse.CancelAuction(a.id)
        feature:After(WAIT, function()
            if going ~= mine then return end
            going, Mine.trouble = nil, a.name .. " wasn't canceled: the auction house didn't respond."
            Refresh()
            Draw()
        end)
        Draw()
    end
    if want.cost > 0 then
        W.Confirm(("%s x%d has a bid. Canceling costs %s plus the deposit."):format(a.name, a.qty, Coins(want.cost)), "Cancel "
            .. "auction", Go)
    else
        Go()
    end
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local function Left(seconds)
    if not seconds then return "" end
    if seconds < 3600 then return math.max(1, math.ceil(seconds / 60)) .. "m" end
    if seconds < 172800 then return math.floor(seconds / 3600 + 0.5) .. "h" end
    return math.floor(seconds / 86400 + 0.5) .. "d"
end

local TAGS = { undercut = { "Undercut", 1, 0.42, 0.36 }, close = { "Near the lowest", 1, 0.76, 0.3 }, matched = { "Tied for "
    .. "lowest", 1, 0.62, 0.25 }, lowest = { "Lowest", 0.45, 0.85, 0.45 },
    sold = { "Sold", 0.45, 0.85, 0.45 } }

-- "You ask 10s, lowest 9s" and "26 cheaper"
local function Lines(a)
    if a.sold then return a.each and Coins(a.each * a.qty) .. " incoming" or "", a.left and "in " .. Left(a.left) or "" end
    local seen = Mine.seen[a.key]
    local low = seen and seen.offers and seen.offers[1]
    local first = a.each and "Your price " .. Coins(a.each) .. (low and ", lowest " .. Coins(low.price) or "") or a.bid and "Starting "
        .. "bid " .. Coins(a.bid) or "?"
    local rest = {}
    if a.ahead and a.ahead > 0 then rest[1] = a.ahead .. " cheaper" end
    if not a.state then rest[#rest + 1] = a.each and "price not checked" or "bid only" end
    return first, table.concat(rest, ", ")
end

-- What's up for sale, and what sold money is still on its way.
function Mine.Totals(list)
    local n, value, sold, coming = 0, 0, 0, 0
    for _, a in ipairs(list or Mine.list) do
        if a.sold then sold, coming = sold + 1, coming + (a.each or 0) * a.qty
        else n, value = n + 1, value + (a.each or a.bid or 0) * a.qty end
    end
    return n, value, sold, math.floor(coming * (1 - A.Cut()))
end

function Draw()
    if not page or not page:IsVisible() then return end
    local rows, want = {}, page.search:GetText():lower()
    for _, a in ipairs(Mine.list) do
        local first, rest = Lines(a)
        if want == "" or a.name:lower():find(want, 1, true) then rows[#rows + 1] = { title = a.name .. (a.qty > 1 and C(W.GREY, " x" .. a.qty) or "") .. (a.left and not a.sold and C(W.GREY, "  " .. Left(a.left) .. " left") or ""),
            icon = Plain(C_Item.GetItemIconByID(A.ItemID(a.key))) or 134400, sub = first .. (rest ~= "" and C(W.GREY, "  ·  ") .. rest or ""),
            tag = TAGS[a.sold and "sold" or a.state or ""], dim = a.sold,
            button = not a.sold and not going and May(a) and { "Cancel", function() Mine.CancelOne(a) end, "Cancels this "
                .. "auction. "
                .. (A.Sell.Deposit(a.id) and "You'll lose the deposit, " .. Coins(A.Sell.Deposit(a.id)) .. "." or "You'll "
                    .. "lose the deposit.") } or nil,
            mark = Mine.picked[a.id],
            onClick = function()
                if a.sold or going then return end
                Mine.picked[a.id] = not Mine.picked[a.id] or nil
                Mine.trouble = nil
                Draw()
            end,
            tip = function(tt)
                if a.link and tt.SetHyperlink then tt:SetHyperlink(a.link) else tt:SetItemByID(A.ItemID(a.key)) end
                if a.sold then tt:AddLine("Sold: gold arrives by mail" .. (a.left and " in " .. Left(a.left) or ""), 0.4, 0.87, 0.4) return end
                if a.qty > 1 and a.each then tt:AddLine(("Your price: %s each, %s for all %d"):format(Coins(a.each), Coins(a.each * a.qty), a.qty), 1, 1, 1) end
                if a.ahead and a.ahead > 0 then tt:AddLine(("%d listed for less"):format(a.ahead), 1, 0.8, 0.2) end
                if a.same and a.same > 0 then tt:AddLine(("%d from other sellers at the same price"):format(a.same), 1, 1, 1) end
                if a.bidder then tt:AddLine("Has a bid", 1, 0.8, 0.2) end
                tt:AddLine(Mine.picked[a.id] and "Click: deselect" or "Click: select for the button above", 0.6, 0.6, 0.6)
            end } end
    end
    page.list:SetData(rows, want ~= "" and "No matching auctions." or Mine.known and "You have no active "
        .. "auctions." or A.Open() and "Loading "
        .. "your auctions..."
        or "Visit the auction house to see your auctions.")
    local n, value, sold, coming = Mine.Totals()
    page.totals:SetText(("%d active, %s total"):format(n, Coins(value)) .. (sold > 0 and ("   %d sold, about %s incoming"):format(sold, Coins(coming)) or ""))
    page.check.text:SetText(run and ("Checking %d of %d, click to stop"):format(run.at, #run.keys) or "Check prices")

    -- Cancelled ones that are back, or still in the mail
    local back, mail = 0, 0
    for _, b in pairs(A.Sell.Waiting()) do if b.back then back = back + 1 else mail = mail + 1 end end
    page.repost:SetShown(back > 0 and CF:Feature("market", "sell").active or false)
    page.repost.text:SetText(("Repost (%d)"):format(back))
    page.note:SetText(Mine.trouble and C(W.YELLOW, Mine.trouble) or mail > 0 and ("%d canceled %s in the mail. Collect %s "
        .. "to repost."):format(
        mail, mail == 1 and "item is" or "items are", mail == 1 and "it" or "them") or "")

    local a = not going and Mine.Next() or nil
    local before, at = shown, GetTime()
    shown = a and { id = a.id, qty = a.qty, each = a.each, cost = Cost(a) } or nil
    if shown then shown.at = before and before.id == a.id and before.cost == shown.cost and before.each == a.each and before.at or at end
    if a then
        local deposit = A.Sell.Deposit(a.id)
        page.cancel.text:SetText(("Cancel %s%s%s\n%s"):format(a.name, a.qty > 1 and " x" .. a.qty or "", a.each and " at " .. Coins(a.each) or "",
            (deposit and ("You'll lose the deposit, %s"):format(Coins(deposit)) or "You'll lose the deposit")
            .. (shown.cost > 0 and " and pay " .. Coins(shown.cost) or "")))
    else
        page.cancel.text:SetText(going and ("Canceling %s..."):format(going.name) or "Nothing to cancel: check prices, or "
            .. "click an auction to select it")
    end
    page.cancel:SetAlpha(a and 1 or 0.5)
end

-- The button on a line: that auction, as it stood there.
function Mine.CancelOne(a)
    if going then return end
    wipe(Mine.picked)
    Mine.picked[a.id] = true
    shown = { id = a.id, qty = a.qty, each = a.each, cost = Cost(a), at = GetTime() }
    Mine.Cancel()
end

-- As under Sell: not for something the button only just started to say.
local function Click()
    if shown and GetTime() - shown.at >= 0.3 then Mine.Cancel() end
end

local function Build(p)
    page, Mine.page = p, p
    p.cancel = W.Primary(W.Button(p, "", 200, 38, function() Click() end))
    p.cancel:SetPoint("TOPLEFT")
    p.cancel:SetPoint("TOPRIGHT")
    p.cancel.text:SetWordWrap(true)
    p.totals = W.Text(p, 11, 0.7, 0.73, 0.77)
    p.totals:SetPoint("TOPLEFT", 0, -46)
    p.totals:SetPoint("TOPRIGHT", 0, -46)
    p.search = W.EditBox(p, 200, "Filter by name", function() if page and page.list then Draw() end end)
    p.search:SetPoint("TOPLEFT", 0, -64)
    p.search:SetPoint("TOPRIGHT", -170, -64)
    p.check = W.Button(p, "Check prices", 162, 24, function() if run then StopCheck(); Draw() else Mine.Check() end end)
    p.check:SetPoint("TOPRIGHT", 0, -64)
    W.Tooltip(p.check, "Checks current listings for each of your items")
    p.list = W.Rows(p, 44, 7)
    p.list:SetPoint("TOPLEFT", 0, -96)
    p.list:SetPoint("BOTTOMRIGHT", 0, 32)
    p.repost = W.Button(p, "Repost", 110, 24, function() A.Sell.Open() end)
    p.repost:SetPoint("BOTTOMRIGHT")
    W.Tooltip(p.repost, "Your canceled items are back in your bags, at the top of the Sell tab.")
    p.note = W.Text(p, 11, 0.6, 0.63, 0.67)
    p.note:SetPoint("BOTTOMLEFT", 0, 0)
    p.note:SetPoint("BOTTOMRIGHT", -118, 0)
    p.note:SetHeight(28)
    p.note:SetWordWrap(true)
end

A.Tab({ key = "mine", label = "My auctions", order = 30, build = Build,
    count = function()
        local n = 0
        for _, a in ipairs(Mine.list) do if a.state == "undercut" then n = n + 1 end end
        return n
    end,
    show = function()
        Mine.trouble = nil
        if A.Open() then
            Mine.auto = feature:Opt("autoCheck")
            Refresh()
        end
        Mine.Read()
        Draw()
    end,
    hide = StopCheck,
    when = function() return feature.active end })

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
feature = CF:NewFeature("market", {
    key = "myAuctions", page = "selling", label = "My auctions tab",
    tip = "Shows your active and sold auctions and flags undercuts. One click cancels one auction. Requires the panel.",
    options = {
        { key = "autoCheck", label = "Check prices when the tab opens", kind = "check", default = false },
        { key = "allowed", label = "Cheaper units allowed ahead of yours", kind = "stepper", min = 0, max = 1000, step = 1, big = 20, default = 0,
            tip = "You only count as undercut if more than this many are listed for less." },
        { kind = "note", label = "Set a Cancel keybind in Options > Keybindings > AddOns." },
    },
    events = {
        OWNED_AUCTIONS_UPDATED = function()
            Mine.known = true
            local g = going
            Mine.Read()
            if g then
                local there
                for _, a in ipairs(Mine.list) do there = there or a.id == g.id end
                if not there then return Gone() end
            end
            Draw()
            if Mine.auto and A.TabShown("mine") then Mine.auto = nil; Mine.Check() end
        end,
        AUCTION_CANCELED = function(_, id)
            id = Num(id)
            if going and (not id or id == 0 or id == going.id) then Gone() elseif A.TabShown("mine") then Refresh() end
        end,
        AUCTION_HOUSE_AUCTION_CREATED = function() if A.TabShown("mine") then Refresh() end end,
        AUCTION_HOUSE_AUCTIONS_EXPIRED = function() if A.TabShown("mine") then Refresh() end end,
        AUCTION_HOUSE_CLOSED = function()
            StopCheck()
            going, shown, Mine.known, Mine.auto = nil, nil, nil, nil
            wipe(Mine.seen); wipe(Mine.picked)
            Mine.list = {}
        end,
    },
    Disable = function()
        StopCheck()
        going, shown, asking = nil, nil, nil
    end,
    Changed = function() if A.TabShown("mine") then Mine.Read(); Draw() end end,
})

local key = CreateFrame("Button", "ConvrgeForeverMarketCancel", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", function() if feature.active and A.TabShown("mine") then Click() end end)
_G["BINDING_NAME_CLICK ConvrgeForeverMarketCancel:LeftButton"] = "Market: cancel the auction shown in My auctions"
