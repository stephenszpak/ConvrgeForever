-- Market: buying. A.Buying is the one way anything here spends gold at the auction house,
-- and the Buy tab is the plain way to use it. For other lists too, with no feature on:
--
--   A.Buying.Look(key, n, max, done)   opens our window with the cheapest n of an item, none above max
--                                      copper each (nil: any price), and buys on the player's clicks.
--                                      done(n, copper) after each purchase. Returns false, why when it can't
--   A.Buying.Start(def)                the purchase itself, only from a click on a button that showed
--                                      what and for how much: def = { key, n, total, row = the auction (for
--                                      what doesn't stack), done(n, copper), failed(why) }
--   A.Buying.Cheapest(rows, n, max, gear)   { rows used }, how many, copper; gear: single auctions
--   A.Buying.Why(copper)               why that much can't be spent (gold, or the gold you keep), nil: it can
--   A.Buying.Stacks(key)               true for what stacks (commodities), false for gear, nil: not known yet
--   A.Buying.Bought(key)               how many were bought since the mail was last opened
--   A.Buying.Find(text, fn)            fn(key, name) or fn(nil, why) for a link, an ID or an exact name
--   A.Buying.Parse(text), .Coins(copper)   "1g 20s", "90s" or a number in gold as copper, and back
--
-- What stacks is bought in two clicks, as in the game's own window: the first asks the auction
-- house for its price, the second pays what was then shown. If the price came back higher than
-- the one on the button, nothing is bought. Anything else is one auction, bought at its buyout
-- by its number; the game can't sell another in its place, and a buyout never changes.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local W, Plain = CF.W, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local B = {}
A.Buying = B

local GOLD = 10000
local QUOTE_WAIT, PAY_WAIT, SETTLE = 10, 15, 0.4      -- seconds; SETTLE: a double click never pays
local MOST = 99999
local feature
local now               -- the purchase under way: { def, state = "sure"|"quote"|"ready"|"paying", stacks, ... }
local bought = {}
local spent = 0           -- copper, on this visit
local win, look         -- our window and what it shows
local Draw, TabDraw

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Coins(copper) return CF.Loot.Money(copper) end
local function Name(key) return W.ItemName(A.ItemID(key)) end
local function Say(text) CF.Print(text, "Buying") end

---------------------------------------------------------------------------
-- Numbers
---------------------------------------------------------------------------
function B.Parse(text)
    text = strtrim(text or ""):lower():gsub(",", ".")
    if text == "" then return nil end
    local plain = tonumber(text)
    if plain then return plain > 0 and floor(plain * GOLD + 0.5) or nil end
    local sum, rest = 0, text
    for unit, worth in pairs({ g = GOLD, s = 100, c = 1 }) do
        rest = rest:gsub("(%d+%.?%d*)%s*" .. unit, function(n) sum = sum + tonumber(n) * worth return "" end)
    end
    if strtrim(rest) ~= "" or sum <= 0 then return nil end
    return floor(sum + 0.5)
end
function B.Coins(copper)
    local out = {}
    for _, u in ipairs({ { "g", floor(copper / GOLD) }, { "s", floor(copper / 100) % 100 }, { "c", floor(copper) % 100 } }) do
        if u[2] > 0 then out[#out + 1] = u[2] .. u[1] end
    end
    return out[1] and table.concat(out, " ") or "0c"
end

function B.Stacks(key)
    if type(key) == "string" then return false end
    local info = C_AuctionHouse.GetItemKeyInfo(C_AuctionHouse.MakeItemKey(key, 0, 0, 0))
    local v = type(info) == "table" and Plain(info.isCommodity)
    if type(v) == "boolean" and type(info) == "table" then return v end
    return nil
end

function B.Cheapest(rows, n, most, gear)
    local used, count, sum = {}, 0, 0
    for _, r in ipairs(rows) do
        if count >= n or (most and r.price > most) then break end
        if not r.mine or (r.others and not gear) then
            local take = min(r.quantity - (r.own or 0), n - count)     -- your own aren't sold to you
            if take > 0 then
                used[#used + 1] = r
                count, sum = count + take, sum + take * r.price
            end
        end
    end
    return used, count, sum
end

function B.Why(copper)
    local have = Num(GetMoney()) or 0
    if copper > have then return "You don't have enough gold for that." end
    local keep = (feature and feature:Opt("reserve") or 0) * GOLD
    if have - copper < keep then return ("That would leave less than the %s you keep."):format(Coins(keep)) end
end

function B.Bought(key) return bought[A.Key(key)] or 0 end

---------------------------------------------------------------------------
-- A purchase
---------------------------------------------------------------------------
local EVENTS = {}
local function Listen(on)
    for event, fn in pairs(EVENTS) do CF.Off(event, fn); if on then CF.On(event, fn) end end
end

local function Finish(how, ...)
    local d = now and now.def
    now = nil
    Listen(false)
    A.Hold(0.5)
    if d and d[how] then CF.Try("buying", d[how], ...) end
    Draw()
end

local function Paid(copper)
    local d = now.def
    local key = A.Key(d.key)
    bought[key] = (bought[key] or 0) + d.n
    spent = spent + (copper or 0)
    Finish("done", d.n, copper)
end

-- Takes a purchase back that isn't paid for yet.
local function Drop(why)
    if not now or now.state == "paying" then return false end
    if now.stacks and C_AuctionHouse.CancelCommoditiesPurchase then
        now.ending = true
        C_AuctionHouse.CancelCommoditiesPurchase()
    end
    Finish("failed", why)
    return true
end
function B.Cancel() return Drop("stopped") end
function B.State() return now and now.state, now end

local function Set(state, wait, why)
    now.state, now.at = state, GetTime()
    now.token = (now.token or 0) + 1
    local mine, token = now, now.token
    if wait then
        C_Timer.After(wait, function()
            if now ~= mine or now.token ~= token then return end
            if state == "paying" then Finish("failed", why) else Drop(why) end
        end)
    end
    Draw()
end
local NO_ANSWER = "The auction house didn't answer. Look in your mailbox before you try again: it may have gone through."

function EVENTS.COMMODITY_PRICE_UPDATED(unit, total)
    if not (now and now.stacks and now.state == "quote") then return end
    unit, total = Num(unit), Num(total)
    if not total or total <= 0 then return Drop("The auction house gave no price.") end
    if total > now.def.total then
        return Drop(("The price went up to %s for %d, so nothing was bought."):format(Coins(total), now.def.n))
    end
    now.total = total
    local left = C_AuctionHouse.GetQuoteDurationRemaining and Num(C_AuctionHouse.GetQuoteDurationRemaining())
    Set("ready", max(1, min(left and left > 0 and left or 30, 60)), "The price ran out: look again for a new one.")
end
function EVENTS.COMMODITY_PRICE_UNAVAILABLE()
    if now and now.stacks and now.state == "quote" then Drop("Somebody was faster: there aren't that many at this price any more.") end
end
function EVENTS.COMMODITY_PURCHASE_SUCCEEDED()
    if now and now.stacks and now.state == "paying" then Paid(now.total) end
end
function EVENTS.COMMODITY_PURCHASE_FAILED()
    if now and now.stacks and now.state == "paying" then Finish("failed", "The purchase didn't go through: somebody was faster.") end
end
function EVENTS.AUCTION_HOUSE_PURCHASE_COMPLETED(id)
    if now and not now.stacks and now.state == "paying" and Num(id) == now.def.row.id then Paid(now.total) end
end
function EVENTS.AUCTION_HOUSE_SHOW_ERROR()
    if now and not now.stacks and now.state == "paying" then
        Finish("failed", "The auction house said no: that auction may be gone.")
    end
end
function EVENTS.AUCTION_HOUSE_CLOSED()
    if now then Drop("The auction house was closed.") end     -- one that's paid for waits for its answer
end

-- Only one price can be asked at a time in the whole game: if the game's window or another addon
-- asks for one, ours is gone, and what's answered next isn't about our item.
local watching
local function Watch()
    if watching then return end
    watching = true
    local function Theirs()
        if now and now.stacks and not now.ending and not now.calling and (now.state == "quote" or now.state == "ready") then
            Finish("failed", "Another purchase was started, so this one was dropped.")
        end
    end
    for _, name in ipairs({ "StartCommoditiesPurchase", "CancelCommoditiesPurchase" }) do
        if type(C_AuctionHouse[name]) == "function" then hooksecurefunc(C_AuctionHouse, name, Theirs) end
    end
end

local function Busy()
    local ready = C_AuctionHouse.IsThrottledMessageSystemReady
    if ready and not Plain(ready()) then return "The auction house is busy for a moment: click again." end
    local theirs = AuctionHouseFrame and AuctionHouseFrame.BuyDialog
    if type(theirs) == "table" and theirs:IsShown() then return "Finish or close the game's own purchase first." end
end

-- One auction: is it still there, and at that price?
local function RowWhy(d)
    local r = d.row
    if not (r and r.id) then return "That auction has no number: look again." end
    if r.mine then return "That's your own auction." end
    local fn = C_AuctionHouse.GetAuctionInfoByID
    local info = fn and fn(r.id)
    local buyout = type(info) == "table" and Num(info.buyoutAmount)
    if buyout and buyout ~= d.total then return "That auction's price isn't the one shown: look again." end
end

local function Bid()
    local d = now.def
    now.total = d.total
    A.Hold(2)
    C_AuctionHouse.PlaceBid(d.row.id, d.total)
    Set("paying", PAY_WAIT, NO_ANSWER)
end

function B.Start(d)
    if now and now.state == "paying" then return false, "The last purchase isn't through yet." end
    if now then Drop("stopped") end
    if not A.Open() then return false, "Go to the auction house first." end
    if not (d.n and d.n >= 1 and d.total and d.total > 0) then return false, "Nothing to buy." end
    local stacks = not d.row
    local why = Busy() or B.Why(d.total) or not stacks and RowWhy(d)
    if why then return false, why end
    Watch()
    now = { def = d, stacks = stacks, total = d.total }
    Listen(true)
    if stacks then
        A.Hold(3)
        now.state, now.calling = "quote", true
        C_AuctionHouse.StartCommoditiesPurchase(A.ItemID(d.key), d.n)
        if not now then return false, "The auction house gave no price." end
        now.calling = nil
        Set("quote", QUOTE_WAIT, "The auction house didn't answer. Nothing was bought.")
    elseif (feature:Opt("askOver") or 0) > 0 and d.total > feature:Opt("askOver") * GOLD then Set("sure", 60, "stopped")
    else Bid() end
    return true
end

-- The second click.
function B.Confirm()
    if not now or (now.state ~= "ready" and now.state ~= "sure") or GetTime() - now.at < SETTLE then return false end
    local d = now.def
    local why = not A.Open() and "The auction house was closed." or Busy() or B.Why(now.total) or not now.stacks and RowWhy(d)
    if not why and now.stacks and C_AuctionHouse.GetQuoteDurationRemaining then
        local left = Num(C_AuctionHouse.GetQuoteDurationRemaining())
        if left and left <= 0 then why = "The price ran out: look again for a new one." end
    end
    if why then Drop(why) return false, why end
    if not now.stacks then Bid() return true end
    A.Hold(2)
    C_AuctionHouse.ConfirmCommoditiesPurchase(A.ItemID(d.key), d.n)
    if now then Set("paying", PAY_WAIT, NO_ANSWER) end
    return true
end

CF.On("MAIL_SHOW", function() wipe(bought) end)

---------------------------------------------------------------------------
-- Our window: what, how many, for how much
---------------------------------------------------------------------------
local function Ask(l)
    l.rows, l.why = nil, nil
    l.asked = A.Ask({ key = l.key, first = true,
        done = function(rows)
            if look ~= l then return end
            l.rows, l.stacks = rows, B.Stacks(l.key)
            if l.stacks == nil then l.stacks = not (rows[1] and rows[1].link) end
            Draw()
        end,
        failed = function(why)
            if look ~= l then return end
            l.why = why == "closed" and "The auction house was closed." or why == "stopped" and "Stopped."
                or why == "unknown" and "The game doesn't know that item yet: try again." or "The auction house didn't answer: try again."
            Draw()
        end })
    Draw()
end

-- What the button would buy now: how many, copper, the auction.
local function Offer(l)
    if not l.rows then return 0, 0 end
    if l.stacks then
        local _, n, sum = B.Cheapest(l.rows, l.n, l.max)
        return n, sum
    end
    local used = B.Cheapest(l.rows, l.n, l.max, true)
    local r = used[1]
    if not r then return 0, 0 end
    return 1, r.price, r
end

-- One was bought from a row: a row can stand for several alike.
local function Taken(rows, row)
    row.quantity = row.quantity - 1
    for i = #(rows or {}), 1, -1 do if rows[i] == row and row.quantity < 1 then table.remove(rows, i) end end
end

local function Click()
    if now then B.Confirm() return Draw() end      -- also for one started from the tab
    local l = look
    if not l then return end
    if GetTime() - (l.at or 0) < SETTLE then return end
    l.at = GetTime()
    if l.why or not l.rows then return Ask(l) end
    local n, sum, row = Offer(l)
    if n == 0 then return Ask(l) end
    local ok, why = B.Start({ key = l.key, n = n, total = sum, row = row,
        done = function(count, copper)
            l.n = l.n - count
            l.at, l.last = GetTime(), ("Bought %d for %s."):format(count, Coins(copper))
            if row then Taken(l.rows, row) else l.rows = nil end
            if l.done then CF.Try("buying", l.done, count, copper) end
            if look == l and l.n > 0 and not row then C_Timer.After(1, function() if look == l and A.Open() and not now then Ask(l) end end) end
            if l.n <= 0 then C_Timer.After(3, function() if look == l and l.n <= 0 then win:Hide() end end) end
        end,
        failed = function(w) l.rows, l.why = nil, w ~= "stopped" and w or nil; if w == "stopped" and look == l then win:Hide() end end })
    if not ok then l.why = why end
    Draw()
end

local function MakeWindow()
    win = CreateFrame("Frame", "ConvrgeForeverBuying", UIParent, "BackdropTemplate")
    win:Hide()
    win:SetSize(330, 176)
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    W.Flat(win, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverBuying")
    win.icon = win:CreateTexture(nil, "ARTWORK")
    win.icon:SetSize(32, 32)
    win.icon:SetPoint("TOPLEFT", 12, -12)
    win.name = W.Text(win, 14, 1, 1, 1)
    win.name:SetPoint("TOPLEFT", 52, -12)
    win.name:SetPoint("TOPRIGHT", -12, -12)
    win.price = W.Text(win, 12)
    win.price:SetPoint("TOPLEFT", 52, -30)
    win.price:SetPoint("TOPRIGHT", -12, -30)
    win.many = W.Stepper(win, "How many", 1, MOST, 1, 10, function() return look and look.n or 1 end, function(v)
        if look and not now then look.n = v end
    end, function() Draw() end, 70)
    win.many:SetPoint("TOPLEFT", 12, -52)
    win.note = W.Text(win, 11, 0.7, 0.7, 0.7)
    W.Span(win.note, win, 12, 82, nil, 12)
    win.yes = W.Button(win, "", 196, 26, Click)
    win.yes:SetPoint("BOTTOMLEFT", 12, 12)
    win.no = W.Button(win, "Close", 100, 26, function() win:Hide() end)
    win.no:SetPoint("BOTTOMRIGHT", -12, 12)
    win:SetScript("OnHide", function()
        local l = look
        look = nil
        if l and l.asked then A.Stop(l.asked) end
        Drop("stopped")
    end)
    W.ApplySkin(win)
end

function Draw()
    TabDraw()
    if not (win and win:IsShown()) then return end
    local l = look
    -- A purchase from the tab shows here as well, for its second click.
    local d = now and now.def
    local key = d and d.key or l and l.key
    if not key then return win:Hide() end
    local id = A.ItemID(key)
    win.icon:SetTexture(Plain(C_Item.GetItemIconByID(id)) or 134400)
    win.name:SetText((d and d.n .. " x " or "") .. Name(key))
    win.many:SetShown(l ~= nil and not now)
    if l then win.many.Refresh() end
    local price, note, label = "", "", ""
    if now then
        price = ("%s in all, %s each"):format(Coins(now.total), Coins(floor(now.total / d.n + 0.5)))
        if now.state == "quote" then note, label = "Asking for the real price...", "..."
        elseif now.state == "ready" then note, label = "This is the auction house's price. Click to pay it.", "Pay " .. Coins(now.total)
        elseif now.state == "sure" then note, label = "This is over the amount you want to be asked about.", "Pay " .. Coins(now.total)
        else note, label = "Buying...", "..." end
    elseif l.why then note, label = l.why, "Look again"
    elseif l.n <= 0 then note, label = l.last or "", "Done"
    elseif not l.rows then price, note, label = "", (l.last and l.last .. " " or "") .. "Asking the auction house...", "..."
    else
        local n, sum = Offer(l)
        if n == 0 then
            local r = l.rows[1]
            note = (l.last and l.last .. " " or "") .. (r and l.max and r.price > l.max and ("The cheapest is %s, over your %s."):format(Coins(r.price), Coins(l.max))
                or r and "Only your own." or "None on sale.")
            label = "Look again"
        else
            price = ("%s in all, %s each"):format(Coins(sum), Coins(floor(sum / n + 0.5)))
            local parts = { l.last }
            if l.stacks and n < l.n then parts[#parts + 1] = ("Only %d%s."):format(n, l.max and " at or under " .. Coins(l.max) or " on sale") end
            if not l.stacks and l.n > n then parts[#parts + 1] = "These are bought one auction at a time." end
            local usual = A.Average(l.key)
            if usual then parts[#parts + 1] = ("Usual price %s each."):format(Coins(usual)) end
            local why = B.Why(sum)
            if why then parts[#parts + 1] = W.C(W.YELLOW, why) end
            note, label = table.concat(parts, " "), ("Buy %d for %s"):format(n, Coins(sum))
        end
    end
    win.price:SetText(price)
    win.note:SetText(note)
    win.yes.text:SetText(label)
    win.yes:SetAlpha((label == "..." or label == "Done") and 0.5 or 1)
end

local function OpenWindow()
    if not win then MakeWindow() end
    if not win:IsShown() then
        local at = _G.ConvrgeForeverMarketPanel
        win:ClearAllPoints()
        if at and at:IsVisible() then win:SetPoint("CENTER", at, "CENTER") else win:SetPoint("CENTER") end
        win:Show()
    end
    win:Raise()
end

function B.Look(key, n, most, done)
    key = A.Key(key)
    if not key then return false, "That's not an item." end
    if not A.Open() then return false, "Go to the auction house first." end
    if now and now.state == "paying" then return false, "The last purchase isn't through yet." end
    if now then Drop("stopped") end
    if look and look.asked then local old = look.asked; look = nil; A.Stop(old) end
    look = { key = key, n = max(1, min(MOST, floor(n or 1))), max = most, done = done }
    OpenWindow()
    Ask(look)
    return true
end
CF.On("AUCTION_HOUSE_CLOSED", function() if win and not (now and now.state == "paying") then win:Hide() end end)

---------------------------------------------------------------------------
-- An item from what was typed
---------------------------------------------------------------------------
local finding
function B.Find(text, fn)
    text = strtrim(text or "")
    if finding then A.Stop(finding); finding = nil end
    if text == "" then return fn(nil, "Type an item's name, or shift-click one while the box is active.") end
    if text:find("item:%d") or tonumber(text) then
        local key = A.Key(text)
        if key and C_Item.DoesItemExistByID and Plain(C_Item.DoesItemExistByID(A.ItemID(key))) == false then key = nil end
        if key then return fn(key, Name(key)) end
        return fn(nil, "There's no item with that ID.")
    end
    text = text:match("%[(.-)%]") or text
    local id = Num((C_Item.GetItemInfoInstant(text)))
    if id then return fn(id, text) end
    if not A.Open() then return fn(nil, "The game doesn't know that name yet. Shift-click the item, use its ID, or search at the auction house.") end
    -- The auction house searches parts of names: only the exact one counts, then the only one.
    local hits, only, only2 = {}, nil, nil
    local def
    def = A.Browse({ first = true, query = { searchString = text },
        page = function(results)
            for _, r in ipairs(results) do
                local info = C_AuctionHouse.GetItemKeyInfo(r.itemKey)
                local name = type(info) == "table" and Plain(info.itemName)
                if type(name) == "string" then
                    if name:lower() == text:lower() then hits[#hits + 1] = r.key end
                    if only and A.ItemID(only) ~= A.ItemID(r.key) then only2 = true end
                    only = only or r.key
                end
            end
        end,
        done = function()
            finding = nil
            local key = hits[1] or (not only2 and only) or nil
            if key then return fn(key, Name(key)) end
            fn(nil, only and "Several items have that in their name: type all of it." or "Nothing by that name is on sale.")
        end,
        failed = function(why)
            finding = nil
            if why ~= "stopped" then fn(nil, "The auction house didn't answer: try again.") end
        end })
    finding = def
end

-- Shift-click an item, or let go of one, over a box that takes items.
function B.ItemBox(box, fn)
    box:HookScript("OnReceiveDrag", function()
        local kind, _, link = GetCursorInfo()
        if kind == "item" and link then ClearCursor(); box:SetText(link); fn(link) end
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus(); fn(self:GetText()) end)
    if type(HandleModifiedItemClick) == "function" then
        hooksecurefunc("HandleModifiedItemClick", function(link)
            link = Plain(link)
            if type(link) == "string" and link:find("|Hitem:") and box:IsVisible() and box:HasFocus() and IsShiftKeyDown() then
                box:SetText(link)
                fn(link)
            end
        end)
    end
end

---------------------------------------------------------------------------
-- The Buy tab
---------------------------------------------------------------------------
local tab                   -- its page
local view                  -- which list is up next; nil until picked: the first with something in it
local found                 -- what a search has to say
local drawn, drawnAt        -- what the Buy button says, and since when
local pick                  -- { key, n, max, rows, stacks, row = the auction chosen, why, note }

local function Recent()
    M.db.recentBuys = M.db.recentBuys or {}
    return M.db.recentBuys
end
local function Remember(key)
    local list = Recent()
    for i = #list, 1, -1 do if list[i] == key then table.remove(list, i) end end
    table.insert(list, 1, key)
    while #list > 15 do table.remove(list) end
end

-- { { key, need, max } } of the list shown, and what to say when it's empty.
local SOURCES = {}
function SOURCES.shopping()
    local out = {}
    for _, x in ipairs(CF.Loot.ShoppingMissing()) do out[#out + 1] = { x[1], x[2] } end
    local tasks = CF:Feature("loot", "taskList")
    return out, tasks and tasks.active and "Nothing is missing from your shopping list."
        or "Your shopping list is off. It's the Task list in Loot & Bags > Tasks."
end
function SOURCES.reagents()
    local out, crafts, Q = {}, CF.modules.crafts, CF.Crafts and CF.Crafts.Queue
    if not (crafts and crafts.running and Q and Q.Missing) then return out, "This lists what your craft queue is missing. Professions is off." end
    local ok, missing = CF.Try("craft queue", Q.Missing)
    for _, x in ipairs(ok and missing or {}) do if x.n and x.n > 0 then out[#out + 1] = { x.item, x.n } end end
    return out, "Your craft queue isn't missing anything."
end
function SOURCES.watched()
    local out = {}
    for _, x in ipairs(A.Watch and A.Watch.All() or {}) do out[#out + 1] = { x.key, nil, x.max } end
    return out, "Nothing is on your watch list."
end
function SOURCES.recent()
    local out = {}
    for _, key in ipairs(Recent()) do out[#out + 1] = { key } end
    return out, "Nothing looked up yet."
end

local function Look(p)
    if pick and pick.asked then A.Stop(pick.asked) end
    p.rows, p.row, p.why, p.asked = nil, nil, nil, nil
    pick = p
    if not A.Open() then p.why = "Go to the auction house to see what's on sale." return TabDraw() end
    p.asked = A.Ask({ key = p.key, first = true,
        done = function(rows)
            p.asked = nil
            if pick ~= p then return end
            p.rows, p.stacks = rows, B.Stacks(p.key)
            if p.stacks == nil then p.stacks = not (rows[1] and rows[1].link) end
            TabDraw()
        end,
        failed = function(why)
            p.asked = nil
            if pick ~= p or why == "stopped" then return end
            p.why = why == "unknown" and "The game doesn't know that item yet: try again." or "The auction house didn't answer: try again."
            TabDraw()
        end })
    TabDraw()
end

local ORDER = { "shopping", "reagents", "watched", "recent" }
local function View()
    if view then return view end
    for _, v in ipairs(ORDER) do if #(SOURCES[v]()) > 0 then return v end end
    return ORDER[1]
end
local function Still(x) return x[2] and max(0, x[2] - B.Bought(x[1])) end      -- nil: the list doesn't say how many

local function Choose(key, n, most, note)
    local p = { key = key, n = n and n > 0 and min(MOST, n) or 1, max = most, note = note }
    found = nil
    tab.filling = true
    tab.many:SetText(tostring(p.n))
    tab.most:SetText(most and B.Coins(most) or "")
    tab.filling = nil
    Look(p)
end

-- The next one of the list after this. needed: only from lists that say how many.
local function Next(key, needed)
    local list, at = SOURCES[View()](), 0
    for i, x in ipairs(list) do if x[1] == key then at = i end end
    for i = at + 1, #list do
        local n = Still(list[i])
        if n and n > 0 or not n and not needed then return list[i][1], n, list[i][3] end
    end
end

-- The tab opens on the first thing you still need.
local skipFirst
local function Fresh()
    if skipFirst or not A.Open() or now then return end
    if pick then if pick.why then Look(pick) end return end
    local key, n, most = Next(nil, true)
    if key then Choose(key, n, most) end
end

-- Shows an item in the tab: how many you want, and the most to pay for one. False: the tab is off.
function B.Show(key, n, most)
    if not feature.active then return false end
    key = A.Key(key)
    if not key then return false end
    skipFirst = true
    local ok = A.OpenTab("buy")
    skipFirst = nil
    if not ok then return false end
    Remember(key)
    Choose(key, n, most)
    return true
end

local function Search(text)
    found = "Looking..."
    TabDraw()
    B.Find(text, function(key, name)
        if key then
            found = nil
            tab.box:SetText(name or "")
            B.Show(key)
        else
            found = name
            TabDraw()
        end
    end)
end

-- What the button would buy: how many, copper, the auction
local function Chosen()
    local p = pick
    if not (p and p.rows) then return 0, 0 end
    if p.stacks then
        local used, n, sum = B.Cheapest(p.rows, p.n, p.max)
        return n, sum, nil, used
    end
    local used, all, whole = B.Cheapest(p.rows, p.n, p.max, true)
    local r = p.row or used[1]
    if not r then return 0, 0 end
    return 1, r.price, r, used, all, whole
end

-- A click only counts for what the button has said for a moment, so a fast second one never
-- buys the next thing before anybody could read it.
local function Mark(p, n, sum, row) return table.concat({ tostring(p.key), n, sum, row and row.id or 0 }, " ") end

local function Buy()
    local p = pick
    if not p then return end
    if p.why then return Look(p) end
    local n, sum, row = Chosen()
    if n == 0 then return end
    if drawn ~= Mark(p, n, sum, row) or GetTime() - drawnAt < 0.3 then return TabDraw() end
    p.note = nil
    local ok, why = B.Start({ key = p.key, n = n, total = sum, row = row,
        done = function(count, copper)
            p.note = ("Bought %d for %s."):format(count, Coins(copper))
            p.n = max(0, p.n - count)
            if pick == p and p.n == 0 then
                -- More of the same if the list still wants it, else on to the next.
                for _, x in ipairs((SOURCES[View()]())) do if x[1] == p.key then p.n = Still(x) or 0 end end
                local key, need, most = Next(p.key, true)
                if p.n == 0 and key then return Choose(key, need, most, p.note) end
            end
            if pick == p then tab.filling = true; tab.many:SetText(tostring(p.n)); tab.filling = nil end
            if row then
                p.row = nil
                Taken(p.rows, row)
            else
                p.rows = nil
                C_Timer.After(1, function() if pick == p and tab and tab:IsVisible() and A.Open() and not now then Look(p) end end)
            end
            TabDraw()
        end,
        failed = function(w)
            if w == "stopped" then return TabDraw() end
            p.note = w
            if pick == p and A.Open() then Look(p) end
        end })
    if ok then
        if now and now.state ~= "paying" then look = nil; OpenWindow(); Draw() end
    else p.note = why end
    TabDraw()
end

local OFFERS = { { 92, "LEFT" }, { 46, "LEFT" }, { 60, "LEFT" }, { 60, "RIGHT", flex = true } }
local FORM_H = 270          -- when the list is below the form
local function Icon(key) return Plain(C_Item.GetItemIconByID(A.ItemID(key))) or 134400 end

local function Left(seconds)
    if not seconds then return "" end
    if seconds < 3600 then return ("%d min left"):format(max(1, seconds / 60)) end
    return ("%d h left"):format(seconds / 3600)
end

-- " +3%" after a piece of gear that's better for you, while Upgrades marked is on (Modules/Best/Marks.lua).
local function Better(key, link)
    local best = CF.Best
    if not (best and best.BuyText) then return "" end
    local id, suffix = tostring(key):match("^(%d+):?(%-?%d*)$")
    local text = id and best.BuyText(link or suffix ~= "" and ("item:%s::::::%s"):format(id, suffix) or "item:" .. id)
    return text and " " .. text or ""
end

local function OfferRows()
    local p, rows = pick, {}
    local _, _, row, used = Chosen()
    local taken = {}
    for _, r in ipairs(used or {}) do taken[r] = true end
    local usual, upTo = A.Average(p.key), 0
    local line = p.max and p.max > 0 and p.max
    local function Line() A.Rule(rows, "Your limit"); line = nil end
    for _, r in ipairs(p.rows) do
        if line and r.price > line then Line() end
        if not r.mine or r.others then upTo = upTo + r.quantity - (r.own or 0) end
        local till = upTo
        local color = usual and (r.price <= usual * 0.8 and { 0.4, 0.87, 0.4 } or r.price > usual * 1.2 and { 1, 0.5, 0.5 }) or { 0.9, 0.9, 0.9 }
        rows[#rows + 1] = {
            cols = { Coins(r.price), "x" .. r.quantity, Left(r.left), r.mine and (r.others and "partly yours" or "yours") or not p.stacks and Better(p.key, r.link) or "" },
            r = color[1], g = color[2], b = color[3], mark = p.row and p.row == r or not p.row and taken[r] or false,
            tip = function(tt)
                if r.link and tt.SetHyperlink then tt:SetHyperlink(r.link) else tt:SetItemByID(A.ItemID(p.key)) end
                tt:AddLine(p.stacks and "Click: as many as there are up to this price" or "Click: this auction", 0.4, 0.8, 1)
            end,
            onClick = function()
                if p.stacks then
                    p.n, p.max = max(1, till), r.price
                    tab.filling = true
                    tab.many:SetText(tostring(p.n)); tab.most:SetText(B.Coins(r.price))
                    tab.filling = nil
                elseif not r.mine then p.row = p.row ~= r and r or nil end
                TabDraw()
            end,
        }
    end
    if line and #rows > 0 then Line() end
    return rows
end

function TabDraw()
    if not (tab and tab:IsVisible()) then return end
    local list, empty = SOURCES[View()]()
    local rows, many, cost, need = {}, 0, 0, nil
    for _, x in ipairs(list) do
        local key, still = x[1], Still(x)
        local price, got = A.Price(key), B.Bought(key)
        if still and still > 0 then many, cost = many + 1, cost + (price or 0) * still end
        if pick and pick.key == key then need = still end
        local n = still and still > 0 and still or 1
        rows[#rows + 1] = {
            cols = { Name(key), x[2] and tostring(x[2]) or "" },
            title = Name(key) .. (n > 1 and " x" .. n or "") .. Better(key),
            icon = Icon(key), dim = still == 0,
            sub = still == 0 and ("Bought %d"):format(got) or (price and Coins(price) .. " each" or "No price yet")
                .. (got > 0 and W.C(W.GREEN, (", %d bought"):format(got)) or x[3] and ", up to " .. Coins(x[3]) or ""),
            value = still ~= 0 and price and Coins(price * n) or "",
            itemID = A.ItemID(key), mark = pick and pick.key == key or false,
            onClick = function() Remember(key); Choose(key, still, x[3]) end,
        }
    end
    tab.source.Refresh()
    tab.left:SetData(rows, empty)
    tab.upNext:SetText(many > 0 and ("%d to buy, about %s"):format(many, Coins(cost)) or #list > 0 and ("%d in this list"):format(#list) or "")
    tab.bar:Say(cost + spent > 0 and ("%s spent of %s"):format(Coins(spent), Coins(spent + cost)) or "Nothing spent yet", spent > 0 and spent / (spent + cost) or 0)

    local p = pick
    tab.right:SetShown(p ~= nil)
    tab.hint:SetShown(p == nil)
    tab.hint:SetText(found and W.C(W.YELLOW, found) or "Search for an item above, or click one in the list.")
    if not p then drawn = nil return end
    tab.icon:SetTexture(Icon(p.key))
    tab.name:SetText(Name(p.key) .. (need and need > 1 and " x" .. need or "") .. Better(p.key))
    local usual, days = A.Average(p.key)
    tab.usual:SetText(usual and ("Usual price: %s each, over %d days"):format(Coins(usual), days) or "No usual price yet: that takes 3 days")
    local listed = 0
    for _, o in ipairs(p.rows or {}) do listed = listed + (o.quantity or 1) end
    tab.listed:SetText(p.rows and listed .. " listed" or "")
    tab.star:Update()
    tab.offersTitle:SetText(p.rows and #p.rows > 0 and ("Listings (%d)"):format(#p.rows) or "Listings")
    tab.offers:SetData(p.rows and OfferRows() or {}, p.why or p.rows and "None on sale." or "Asking the auction house...")
    local _, there = B.Cheapest(p.rows or {}, math.huge, p.max, not p.stacks)
    tab.of:SetText(p.rows and "of " .. there or "")
    tab.needed:SetShown(need ~= nil and need > 0)
    tab.twenty:SetPoint("TOPRIGHT", tab.needed:IsShown() and -38 or 0, -110)

    local n, sum, row, used, all, whole = Chosen()
    local text, label = p.note and p.note .. " " or "", "Buy"
    local after = ""
    if p.why then label = "Look again"
    elseif not p.rows then text = text .. "Asking what's on sale..."
    elseif n == 0 then text = text .. (p.rows[1] and p.n > 0 and "Nothing you could buy at that price." or "")
    else
        label = ("Buy %d for %s"):format(n, Coins(sum))
        if p.stacks then
            text = text .. ("%s each%s."):format(Coins(floor(sum / n + 0.5)), #used > 1 and " on average, the cheapest first" or ", the cheapest listing")
            if n < p.n then text = text .. (" Only %d of the %d you want."):format(n, p.n) end
        elseif all > n and not p.row then text = text .. ("One auction at a time: %d for %s in all."):format(all, Coins(whole))
        else text = text .. (p.row and "The one you picked." or "The cheapest listing.") end
        local why, have = B.Why(sum), Num(GetMoney())
        after = why and W.C(W.YELLOW, why) or have and ("You have %s left after this."):format(Coins(have - sum)) or ""
    end
    tab.sum:SetText(found and W.C(W.YELLOW, found) or text)
    tab.info:SetShown((tab.sum:GetText() or "") ~= "")
    tab.note:SetText(after)
    local state = B.State()
    if state == "quote" or state == "paying" then label = "..." end
    tab.buy.text:SetText(label)
    tab.buy:SetAlpha((n > 0 or p.why) and label ~= "..." and 1 or 0.5)
    local mark = n > 0 and label ~= "..." and Mark(p, n, sum, row) or nil
    if drawn ~= mark then drawn, drawnAt = mark, GetTime() end
end

local function Build(p)
    tab = p
    -- What's next, from one of the lists
    local side = A.NextUp(p)
    p.source = W.Pick(side, "", { { "shopping", "Shopping" }, { "reagents", "Materials" }, { "watched", "Watched" }, { "recent", "Recent" } },
        View, function(v) view = v; TabDraw() end)
    p.source:SetSize(120, 20)
    p.source:SetPoint("TOPRIGHT", -6, -5)
    p.source.button:ClearAllPoints()
    p.source.button:SetPoint("RIGHT")
    p.left = W.Rows(side, 36, 3)
    A.Bar(p)

    -- The item
    p.form = CreateFrame("Frame", nil, p)
    p.box = W.EditBox(p.form, 200, "Search an item: name, ID or link")
    p.box:ClearAllPoints()
    p.box:SetPoint("TOPLEFT")
    p.box:SetPoint("TOPRIGHT", -72, 0)
    p.go = W.Button(p.form, "Search", 66, 24, function() p.box:ClearFocus(); Search(p.box:GetText()) end)
    p.go:SetPoint("TOPRIGHT")
    B.ItemBox(p.box, Search)
    p.hint = W.Text(p.form, 12, 0.6, 0.63, 0.67)
    W.Span(p.hint, p.form, 2, 40, nil, 2)
    local r = CreateFrame("Frame", nil, p.form)
    p.right = r
    r:SetAllPoints()
    p.icon = r:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(34, 34)
    p.icon:SetPoint("TOPLEFT", 0, -34)
    p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    p.name = W.Text(r, 14, 1, 1, 1)
    p.name:SetPoint("TOPLEFT", 43, -35)
    p.name:SetPoint("TOPRIGHT", -78, -35)
    p.usual = W.Text(r, 11, 0.6, 0.63, 0.67)
    p.usual:SetPoint("TOPLEFT", 43, -54)
    p.usual:SetPoint("TOPRIGHT", 0, -54)
    p.listed = W.Text(r, 11, 0.6, 0.63, 0.67)
    p.listed:SetPoint("TOPRIGHT", 0, -37)
    p.listed:SetJustifyH("RIGHT")
    local hover = CreateFrame("Frame", nil, r)
    hover:SetPoint("TOPLEFT", 0, -34)
    hover:SetPoint("BOTTOMRIGHT", r, "TOPRIGHT", -78, -70)
    hover:EnableMouse(true)
    hover:SetScript("OnEnter", function(self)
        if not pick then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(A.ItemID(pick.key))
        GameTooltip:Show()
    end)
    hover:SetScript("OnLeave", GameTooltip_Hide)
    p.info = W.Icon(r, "info", 16, W.AccentForText())
    p.info:SetPoint("TOPLEFT", 0, -77)
    W.OnAccent(function() p.info:SetVertexColor(W.AccentForText()) end)
    p.sum = W.Text(r, 12, 0.85, 0.88, 0.92)
    W.Span(p.sum, r, 21, 78, nil, 0)
    p.sum:SetHeight(28)
    local function Label(text, x)
        local l = W.Text(r, 11, 0.6, 0.63, 0.67)
        l:SetPoint("TOPLEFT", x, -113)
        l:SetText(text)
    end
    Label("Pay up to, each", 0)
    p.most = W.MoneyBox(r, function(text)
        if p.filling or not pick then return end
        pick.max, pick.row = B.Parse(text), nil
        -- Something that can't be read isn't "any price".
        if strtrim(text) ~= "" and not pick.max then pick.max = 0 end
        TabDraw()
    end)
    p.most:SetPoint("TOPLEFT", 0, -128)
    for _, b in ipairs(p.most.boxes) do W.Tooltip(b, "The most to pay for one. Empty: any price.") end
    Label("Quantity", 156)
    p.many = W.EditBox(r, 46, "", function(text)
        if p.filling or not pick then return end
        pick.n, pick.row = max(0, min(MOST, floor(tonumber(text) or 0))), nil
        TabDraw()
    end)
    p.many:SetPoint("TOPLEFT", 156, -128)
    p.of = W.Text(r, 12, 0.6, 0.63, 0.67)
    p.of:SetPoint("LEFT", p.many, "RIGHT", 6, 0)
    local function Many(label, w, n)
        local b = W.Button(r, label, w, 15, function()
            if not pick then return end
            local many = n
            if not many then for _, x in ipairs((SOURCES[View()]())) do if x[1] == pick.key then many = Still(x) end end end
            if many and many > 0 then p.many:ClearFocus(); p.many:SetText(tostring(many)) end
        end)
        b.text:SetFont(W.FontPath(), 10, "")
        return b
    end
    p.needed, p.twenty, p.one = Many("Need", 36), Many("20", 24, 20), Many("1", 24, 1)
    p.needed:SetPoint("TOPRIGHT", 0, -110)
    p.twenty:SetPoint("TOPRIGHT", 0, -110)
    p.one:SetPoint("RIGHT", p.twenty, "LEFT", -2, 0)
    W.Tooltip(p.needed, "As many as the list still says you need")
    p.skip = W.Button(r, "Skip", 66, 28, function()
        if now or not pick then return end
        local key, n, most = Next(pick.key)
        if key then return Choose(key, n, most) end
        if pick.asked then A.Stop(pick.asked) end
        pick = nil
        TabDraw()
    end)
    p.skip:SetPoint("TOPLEFT", 0, -161)
    W.Tooltip(p.skip, "On to the next one in the list, without buying this")
    p.buy = W.Primary(W.Button(r, "Buy", 190, 28, Buy), 0.85)
    p.buy:SetPoint("TOPLEFT", 74, -161)
    p.buy:SetPoint("TOPRIGHT", 0, -161)
    p.note = W.Text(r, 11, 0.6, 0.63, 0.67)
    W.Span(p.note, r, 0, 195, nil, 0)
    p.note:SetHeight(14)
    A.Listings(p, r, 214, OFFERS, function()
        if pick then return pick.key, pick.max and pick.max > 0 and pick.max or nil end
    end, function()
        if pick and not now then pick.note = nil; Look(pick) end
    end, "Looks again what's on sale")

    local function Layout()
        local top = A.Split(p, FORM_H)
        p.left:SetPoint("TOPLEFT", 1, -top)
        p.left:SetPoint("BOTTOMRIGHT", -1, 1)
    end
    p:SetScript("OnSizeChanged", Layout)
    Layout()
end

feature = CF:NewFeature("market", {
    key = "buy", page = "buying", label = "Buy tab",
    tip = "Search an item, or pick one from your shopping list, the materials your craft queue still needs or your watch list, and buy the cheapest up to a number and a price you set. What stacks takes two clicks: the first asks for the real price, the second pays it, and it's never more than the button said. The two amounts below count for every purchase made through Market, also while this is off.",
    options = {
        { key = "reserve", label = "Never go below (gold)", kind = "stepper", min = 0, max = 100000, step = 5, big = 100, default = 0,
            tip = "No purchase here may leave you with less." },
        { key = "askOver", label = "Ask again over (gold)", kind = "stepper", min = 0, max = 100000, step = 5, big = 100, default = 50,
            tip = "One more click for a single auction that costs more than this. 0: never." },
    },
    Enable = function() A.PanelChanged() end,
    Disable = function() pick = nil; A.PanelChanged() end,
    Changed = function() Draw() end,
})

A.Tab({ key = "buy", label = "Search", order = 10, group = "buy", wide = 690, when = function() return feature.active end,
    build = Build,
    show = function() Fresh(); TabDraw() end,
    hide = function() if pick and pick.asked then A.Stop(pick.asked); pick.asked = nil; pick.why = "Look again to see what's on sale." end end,
})
A.OnOpen(function() if feature.active and A.TabShown("buy") then Fresh() end end)
A.OnClose(function() pick, found, spent = nil, nil, 0; TabDraw() end)     -- what was on sale then says nothing about the next visit
---------------------------------------------------------------------------
-- The shopping list, and what the craft queue lacks
---------------------------------------------------------------------------
local shop
local function Wants()
    local out, seen = {}, {}
    for _, from in ipairs({ "shopping", "reagents" }) do
        for _, x in ipairs((SOURCES[from]())) do
            if not seen[x[1]] then seen[x[1]] = true; out[#out + 1] = { x[1], x[2], from } end
        end
    end
    return out
end
local function ShopDraw()
    if not (shop and shop:IsVisible()) then return end
    local rows, sum, unknown = {}, 0, 0
    for _, x in ipairs(Wants()) do
        local key, need = x[1], max(1, (x[2] or 1) - B.Bought(x[1]))
        local price = A.Price(key) or CF.Items.Price(A.ItemID(key))
        if price then sum = sum + price * need else unknown = unknown + 1 end
        rows[#rows + 1] = { title = Name(key), icon = Icon(key), itemID = A.ItemID(key), sub = ("Need %d%s"):format(need, price and ", " .. Coins(price) .. " each" or ""),
            value = price and Coins(price * need) or W.C(W.GREY, "no price"), tag = x[3] == "reagents" and { "Craft queue", 0.55, 0.75, 1 } or nil,
            button = { "Buy", function() B.Show(key, need) end, "Shows what's on sale, under Buy. Nothing is bought yet." }, onClick = function() B.Show(key, need) end }
    end
    local _, why = SOURCES.shopping()
    shop.list:SetData(rows, why)
    shop.total:SetText(#rows > 0 and ("%d to buy, about %s%s"):format(#rows, Coins(sum), unknown > 0 and (", %d without a price"):format(unknown) or "") or "")
end
local function AddWanted(text)
    B.Find(text, function(key, name)
        if key then
            local n = max(1, floor(tonumber(shop.many:GetText()) or 1))
            CF.Loot.AddToShopping(A.ItemID(key), n, name or Plain(C_Item.GetItemNameByID(A.ItemID(key))))
            shop.box:SetText("")
        end
        shop.found:SetText(key and "" or name)
        ShopDraw()
    end)
end
A.Tab({ key = "shopping", label = "Shopping list", order = 40, when = function() return feature.active end,
    count = function() return #Wants() end,
    build = function(p)
        shop = p
        p.box = W.EditBox(p, 200, "Add an item: name, ID or link")
        p.box:ClearAllPoints()
        p.box:SetPoint("TOPLEFT")
        p.box:SetPoint("TOPRIGHT", -112, 0)
        B.ItemBox(p.box, AddWanted)
        p.many = W.EditBox(p, 44, "1")
        p.many:SetPoint("TOPRIGHT", -62, 0)
        W.Tooltip(p.many, "How many")
        p.add = W.Button(p, "Add", 56, 24, function() p.box:ClearFocus(); AddWanted(p.box:GetText()) end)
        p.add:SetPoint("TOPRIGHT")
        p.found = W.Text(p, 11, 1, 0.8, 0.2)
        p.found:SetPoint("TOPLEFT", 0, -28)
        p.found:SetPoint("TOPRIGHT", 0, -28)
        p.list = W.Rows(p, 40, 8)
        p.list:SetPoint("TOPLEFT", 0, -44)
        p.list:SetPoint("BOTTOMRIGHT", 0, 22)
        p.total = W.Text(p, 11, 0.7, 0.73, 0.77)
        p.total:SetPoint("BOTTOMLEFT", 0, 3)
        p.total:SetPoint("BOTTOMRIGHT", 0, 3)
    end,
    show = function() ShopDraw() end,
})
A.OnPrices(function() TabDraw(); ShopDraw() end)
CF.On("BAG_UPDATE_DELAYED", function() if feature.active then TabDraw(); ShopDraw() end end)

A.Command("buy", function(text)
    if not feature.active then return Say("the Buy tab is off: switch it on in /cf > Market > Buying.") end
    if not A.OpenTab("buy") then return end
    if text ~= "" then tab.box:SetText(text); Search(text) end
end, "/cf buy <item>")
