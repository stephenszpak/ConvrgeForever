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
            if mine.failed > 0 then Say(("%d of your items couldn't be looked up."):format(mine.failed)) end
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
        Mine.trouble = "Something changed: look again before you click."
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
            going, Mine.trouble = nil, a.name .. " wasn't cancelled: the auction house didn't answer."
            Refresh()
            Draw()
        end)
        Draw()
    end
    if want.cost > 0 then
        W.Confirm(("Somebody bid on %s x%d. Cancelling it costs %s and the deposit."):format(a.name, a.qty, Coins(want.cost)), "Cancel it", Go)
    else
        Go()
    end
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local COLS = { { 90, "LEFT", flex = true }, { 88, "RIGHT" }, { 82, "LEFT" }, { 38, "RIGHT" } }
local BOTTOM = 112

local function Left(seconds)
    if not seconds then return "" end
    if seconds < 3600 then return math.max(1, math.ceil(seconds / 60)) .. "m" end
    if seconds < 172800 then return math.floor(seconds / 3600 + 0.5) .. "h" end
    return math.floor(seconds / 86400 + 0.5) .. "d"
end

local function StateText(a)
    if a.sold then return C(W.GREEN, "sold") end
    if a.state == "undercut" then return C(W.RED, a.ahead .. " ahead") end
    if a.state == "close" then return C(W.YELLOW, a.ahead .. " ahead") end
    if a.state == "matched" then return C(W.YELLOW, "matched") end
    if a.state == "lowest" then return C(W.GREEN, "lowest") end
    return C(W.GREY, a.each and "not checked" or "bids only")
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
    local rows = {}
    for _, a in ipairs(Mine.list) do
        rows[#rows + 1] = { cols = { a.name .. (a.qty > 1 and " x" .. a.qty or ""), a.each and Coins(a.each) or a.bid and Coins(a.bid) or "?", StateText(a), Left(a.left) },
            mark = Mine.picked[a.id],
            onClick = function()
                if a.sold or going then return end
                Mine.picked[a.id] = not Mine.picked[a.id] or nil
                Mine.trouble = nil
                Draw()
            end,
            tip = function(tt)
                if a.link and tt.SetHyperlink then tt:SetHyperlink(a.link) else tt:SetItemByID(A.ItemID(a.key)) end
                if a.sold then tt:AddLine("Sold: the money comes by mail" .. (a.left and " in " .. Left(a.left) or ""), 0.4, 0.87, 0.4) return end
                if a.qty > 1 and a.each then tt:AddLine(("%s for all %d"):format(Coins(a.each * a.qty), a.qty), 1, 1, 1) end
                if a.ahead and a.ahead > 0 then tt:AddLine(("%d for sale at a lower price"):format(a.ahead), 1, 0.8, 0.2) end
                if a.same and a.same > 0 then tt:AddLine(("%d from others at the same price"):format(a.same), 1, 1, 1) end
                if a.bidder then tt:AddLine("Somebody bid on it", 1, 0.8, 0.2) end
                tt:AddLine(Mine.picked[a.id] and "Click: don't cancel it" or "Click: pick it for the Cancel button", 0.6, 0.6, 0.6)
            end }
    end
    page.list:SetData(rows, Mine.known and "You have nothing up for sale." or A.Open() and "Asking the auction house..."
        or "You see your auctions here at the auction house.")
    local n, value, sold, coming = Mine.Totals()
    page.totals:SetText(("%d on sale for %s"):format(n, Coins(value)) .. (sold > 0 and ("   %d sold, about %s on its way"):format(sold, Coins(coming)) or ""))
    page.check.text:SetText(run and ("Checking %d of %d, click to stop"):format(run.at, #run.keys) or "Check prices")

    -- Cancelled ones that are back, or still in the mail
    local back, mail = 0, 0
    for _, b in pairs(A.Sell.Waiting()) do if b.back then back = back + 1 else mail = mail + 1 end end
    page.repost:SetShown(back > 0 and CF:Feature("market", "sell").active or false)
    page.repost.text:SetText(("Post again (%d)"):format(back))
    page.note:SetText(Mine.trouble and C(W.YELLOW, Mine.trouble) or mail > 0 and ("%d cancelled %s in the mail. Fetch %s to post again."):format(
        mail, mail == 1 and "item is" or "items are", mail == 1 and "it" or "them") or "")

    local a = not going and Mine.Next() or nil
    local before, at = shown, GetTime()
    shown = a and { id = a.id, qty = a.qty, each = a.each, cost = Cost(a) } or nil
    if shown then shown.at = before and before.id == a.id and before.cost == shown.cost and before.each == a.each and before.at or at end
    if a then
        local deposit = A.Sell.Deposit(a.id)
        page.cancel.text:SetText(("Cancel %s%s%s\n%s"):format(a.name, a.qty > 1 and " x" .. a.qty or "", a.each and " at " .. Coins(a.each) or "",
            (deposit and ("You lose the deposit, %s"):format(Coins(deposit)) or "You lose its deposit")
            .. (shown.cost > 0 and " and pay " .. Coins(shown.cost) or "")))
    else
        page.cancel.text:SetText(going and ("Cancelling %s..."):format(going.name) or "Nothing to cancel: check prices, or click one to pick it")
    end
    page.cancel:SetAlpha(a and 1 or 0.5)
end

-- As under Sell: not for something the button only just started to say.
local function Click()
    if shown and GetTime() - shown.at >= 0.3 then Mine.Cancel() end
end

local function Build(p)
    page = p
    p.check = W.Button(p, "Check prices", 200, 22, function() if run then StopCheck(); Draw() else Mine.Check() end end)
    p.check:SetPoint("TOPLEFT")
    W.Tooltip(p.check, "Looks up what others ask for each of your items, one after another")
    p.repost = W.Button(p, "Post again", 110, 22, function() A.Sell.Open() end)
    p.repost:SetPoint("TOPRIGHT")
    W.Tooltip(p.repost, "What you cancelled is back in your bags. It's at the top of the Sell tab.")
    p.head = W.ListHeader(p, COLS, { "Item", "Each", "", "Left" })
    p.head:SetPoint("TOPLEFT", 0, -28)
    p.head:SetPoint("TOPRIGHT", 0, -28)
    p.list = W.List(p, COLS, 18, 14)
    p.list:SetPoint("TOPLEFT", 0, -48)
    p.list:SetPoint("BOTTOMRIGHT", 0, BOTTOM)
    p.totals = W.Text(p, 12)
    W.Span(p.totals, p, 4, 78, "BOTTOM", 4)
    p.note = W.Text(p, 11, 0.7, 0.7, 0.7)
    W.Span(p.note, p, 4, 46, "BOTTOM", 4)
    p.cancel = W.Button(p, "", 200, 38, function() Click() end)
    p.cancel:SetPoint("BOTTOMLEFT")
    p.cancel:SetPoint("BOTTOMRIGHT")
    p.cancel.text:SetWordWrap(true)
end

A.Tab({ key = "mine", label = "My auctions", order = 20, build = Build,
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
    tip = "What you have up for sale, what sold, and where somebody asks less than you. One click cancels one auction, and what comes back waits at the top of the Sell tab. Needs the panel.",
    options = {
        { key = "autoCheck", label = "Check prices when the tab opens", kind = "check", default = false },
        { key = "allowed", label = "Cheaper ones allowed ahead of yours", kind = "stepper", min = 0, max = 1000, step = 1, big = 20, default = 0,
            tip = "Up to so many for sale at a lower price, yours doesn't count as undercut." },
        { kind = "note", label = "A key can press the Cancel button: Options, Keybindings, AddOns." },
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
_G["BINDING_NAME_CLICK ConvrgeForeverMarketCancel:LeftButton"] = "The market: cancel the auction shown under My auctions"
