-- The market: prices on tooltips, and what your bags and mail are worth.
--
--   priceTips       auction price for one and for the stack, the usual price, the vendor's price, and what
--                   the ledger knows (what you paid, how many sold)
--   soldByVendors   "Vendors sell it for ...": from the game's tables (Professions) and the vendors you opened
--   craftCost       what the reagents cost, and what's left of the auction price
--   bestWay         vendor, auction house after its cut, or disenchanting; and who takes it for a quest
--   bagWorth        a small text by the open bags or anywhere on the screen, and on the backpack's tooltip
--   mailWorth       the same for what's in the mailbox
--
--   A.Worth(key, bound)   what one brings: the better of the vendor and the auction house; nil: unknown
--   A.Money(copper)       as text, in the style picked for tooltips
--
-- All lines come from one hook, so they're always in this order. The game rebuilds tooltips of bag items a few
-- times a second, so holding Shift changes them on the spot.
--
-- Saved: db.vendorSells[itemID] = copper for one, from vendors that have any number of them

local _, CF = ...
local A, L = CF.Market, CF.Loot
local M = CF.modules.market
local W, D, Plain = CF.W, CF.Display, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local PAGE = "tooltips"
local ENCHANTING = 333
local WEEK = 7 * 86400
local LABEL = { 0.6, 0.8, 1 }

local price, vendors, craft, best, bags, mail       -- the features

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end

---------------------------------------------------------------------------
-- Money and worth
---------------------------------------------------------------------------
local function Rounded(copper)
    copper = floor(copper + 0.5)
    if copper >= 1000000 then return floor(copper / 10000 + 0.5) * 10000 end         -- from 100 gold, whole gold
    if copper >= 10000 then return floor(copper / 100 + 0.5) * 100 end
    return copper
end

function A.Money(copper)
    if price:Opt("round") then copper = Rounded(copper) else copper = floor(copper + 0.5) end
    if price:Opt("style") == "COINS" then return L.Money(copper) end
    local g, s, c, out = floor(copper / 10000), floor(copper / 100) % 100, copper % 100, {}
    if g > 0 then out[#out + 1] = (BreakUpLargeNumbers and BreakUpLargeNumbers(g) or g) .. "|cffffd700g|r" end
    if s > 0 then out[#out + 1] = s .. "|cffc7c7cfs|r" end
    if c > 0 or #out == 0 then out[#out + 1] = c .. "|cffeda55fc|r" end
    return table.concat(out, " ")
end

-- With a suffix only our own prices fit; the others go by item ID.
local function Auction(key)
    if type(key) == "number" then return CF.Items.Price(key) end
    local copper, at, source = A.Price(key)
    if copper then return copper, "Our scans", at, source end
end

function A.Worth(key, bound)
    local vendor = CF.Items.Vendor(A.ItemID(key))
    local market = not bound and Auction(key) or nil
    if not market and (not vendor or vendor == 0) then return bound and vendor or nil end
    return max(vendor or 0, market or 0)
end

local BOUND = { [1] = true, [4] = true }        -- binds when picked up, quest item
local function NeverSold(id) return BOUND[Num((select(14, C_Item.GetItemInfo(id))))] == true end

---------------------------------------------------------------------------
-- What the tooltip is about
---------------------------------------------------------------------------
-- How many are in the stack, and whether that one is bound, when the tooltip says where it came from.
local function Stack(tt)
    local info = tt.GetProcessingTooltipInfo and tt:GetProcessingTooltipInfo() or tt.GetPrimaryTooltipInfo and tt:GetPrimaryTooltipInfo()
    if type(info) ~= "table" or CF.IsSecret(info) then return 1 end
    local from, args = Plain(info.getterName), Plain(info.getterArgs)
    if type(args) ~= "table" then return 1 end
    local a, b = Num(args[1]), Num(args[2])
    if from == "GetBagItem" and a and b then
        local item = C_Container.GetContainerItemInfo(a, b)
        if item then return Num(item.stackCount) or 1, Plain(item.isBound) == true end
    elseif from == "GetInboxItem" and a and GetInboxItem then
        return Num((select(4, GetInboxItem(a, b or 1)))) or 1
    elseif from == "GetLootItem" and a and GetLootSlotInfo then
        return Num((select(3, GetLootSlotInfo(a)))) or 1
    end
    return 1
end

local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

-- The game already wrote its vendor price.
local function HasVendorLine(data)
    local kind = Enum.TooltipDataLineType and Enum.TooltipDataLineType.SellPrice
    local lines = Plain(data.lines)
    for _, line in ipairs(type(lines) == "table" and kind and lines or {}) do
        if type(line) == "table" and Plain(line.type) == kind then return true end
    end
    return false
end

local function OthersShow()
    return price:Opt("leave") and (CF.AddOnLoaded("Auctionator") or CF.AddOnLoaded("TradeSkillMaster")) and true or false
end

local function Line(tt, label, text, r, g, b)
    tt:AddDoubleLine(label, text, LABEL[1], LABEL[2], LABEL[3], r or 1, g or 1, b or 1)
end

---------------------------------------------------------------------------
-- The lines
---------------------------------------------------------------------------
local function PriceLines(tt, x)
    local f = price
    local stack = (f:Opt("stack") == "STACK") ~= (IsShiftKeyDown() and true or false)
    local n = stack and x.n or 1
    local function Say(copper)
        if x.n <= 1 then return A.Money(copper) end
        if f:Opt("stack") == "BOTH" then return ("%s  |cff999999x%d|r %s"):format(A.Money(copper), x.n, A.Money(copper * x.n)) end
        return (n > 1 and "|cff999999x" .. n .. "|r " or "") .. A.Money(copper * n)
    end
    if x.sellable and not x.others then
        if x.market then
            local label = "Auction house"
            if x.source == "guild" then label = label .. " |cff999999(guild)|r" end
            local old = x.at and time() - x.at or 0
            if x.at and f:Opt("age") and old >= 86400 then label = label .. " |cff999999(" .. A.Age(x.at) .. " old)|r" end
            local grey = old > WEEK and 0.7 or 1
            Line(tt, label, Say(x.market), grey, grey, grey)
        elseif f:Opt("unknown") then Line(tt, "Auction house", "not known", 0.6, 0.6, 0.6) end
        local usual, days = nil, nil
        if f:Opt("usual") then usual, days = A.Average(x.key) end
        if usual then
            local note = ""
            if x.market and usual > 0 then
                local off = floor((x.market / usual - 1) * 100 + 0.5)
                if off <= -10 then note = (" |cff66dd66(now %d%% less)|r"):format(-off) elseif off >= 10 then note = (" |cffff9966(now %d%% more)|r"):format(off) end
            end
            Line(tt, ("Usually, over %d days"):format(days) .. note, Say(usual), 0.85, 0.85, 0.85)
        end
    end
    if f:Opt("vendor") and x.vendor and x.vendor > 0 and not x.gameVendor and not x.others then Line(tt, "Vendor pays", Say(x.vendor)) end
    local B = A.Ledger
    if not B then return end
    if f:Opt("paid") and B.Bought then
        local each, count = B.Bought(x.key)
        if each then Line(tt, ("You paid, for %d"):format(count or 1), Say(each), 0.85, 0.85, 0.85) end
    end
    if f:Opt("rate") and B.Rate then
        local sold, expired = B.Rate(x.key)
        sold, expired = sold or 0, expired or 0
        if sold + expired > 0 then Line(tt, "Your auctions sold", ("%d of %d"):format(sold, sold + expired), 0.85, 0.85, 0.85) end
    end
end

local function VendorSells(id)
    local own = M.db.vendorSells and M.db.vendorSells[id]
    if own then return own end
    local K = CF.Crafts
    local seen = CF.modules.crafts and CF.modules.crafts.db and CF.modules.crafts.db.sold
    return seen and seen[id] or K and K.VendorPrice and K.VendorPrice(id) or nil
end
A.VendorSells = VendorSells

local function SoldLine(tt, x)
    local ask = VendorSells(x.id)
    if not ask then return end
    local dear = x.sellable and x.market and x.market > ask
    Line(tt, "Vendors sell it for", A.Money(ask) .. (dear and " |cffff9966(less than the auction house)|r" or ""))
end

local function CraftLine(tt, x)
    local K = CF.Crafts
    if not (K and K.ByItem and K.Cost) then return end
    local cost, missing
    for _, r in ipairs(K.ByItem(x.id) or {}) do
        if craft:Opt("who") == "ALL" or K.Known(r.id) then
            local sum, unknown = K.Cost(r, 1)
            local each = sum / max(1, r.makes or 1)
            local n = type(unknown) == "table" and #unknown or 0
            if n < #r.reagents and (not cost or n < missing or n == missing and each < cost) then cost, missing = each, n end
        end
    end
    if not cost then return end
    local text = A.Money(cost)
    if missing > 0 then text = text .. (" |cff999999and %d with no known price|r"):format(missing)
    elseif craft:Opt("profit") and x.sellable and x.market then
        local left = x.market * (1 - A.Cut()) - cost
        text = text .. (left >= 0 and " |cff66dd66(+%s)|r" or " |cffff9966(-%s)|r"):format(A.Money(math.abs(left)))
    end
    Line(tt, "Reagents cost", text)
end

-- What the game wants up front for a day at the auction house, for one; nil when it doesn't say.
local function Deposit(id)
    local ask = C_AuctionHouse and C_AuctionHouse.CalculateCommodityDeposit
    if not ask then return nil end
    local ok, copper = pcall(ask, id, 2, 1)
    return ok and Num(copper) or nil
end

local handIn
local function HandIn(id)
    if not handIn then
        handIn = {}
        local side = Plain((UnitFactionGroup("player")))
        for _, e in ipairs(CF.TURNIN and CF.TURNIN.TURNINS or {}) do
            if not e.faction or e.faction == side then
                for _, i in ipairs(e.items or {}) do handIn[i[1]] = handIn[i[1]] or e.group end
            end
        end
    end
    return handIn[id]
end

-- { { copper, name }, ... }, the best first; what isn't known is not in it.
function A.Ways(key, bound, link)
    local id, ways = A.ItemID(key), {}
    local vendor = CF.Items.Vendor(id)
    if vendor and vendor > 0 then ways[1] = { vendor, "vendor" } end
    local market = not bound and Auction(key)
    if market then ways[#ways + 1] = { max(0, market * (1 - A.Cut()) - (Deposit(id) or 0)), "auction house" } end
    local K = CF.Crafts
    local E = K and K.Disenchant
    if E and E.Of and (best:Opt("enchant") == "ALL" or K.Crafters and K.Crafters.Has and K.Crafters.Has(ENCHANTING)) then
        local of = E.Of(id, link)
        local worth, unknown = nil, nil
        if of then worth, unknown = E.Worth(of) end
        if worth and worth > 0 then ways[#ways + 1] = { worth, "disenchant" .. ((unknown or 0) > 0 and ", at least" or "") } end
    end
    table.sort(ways, function(a, b) return a[1] > b[1] end)
    return ways
end

local function BestLine(tt, x)
    local ways = A.Ways(x.key, not x.sellable, x.link)
    if #ways >= 2 or #ways == 1 and not x.sellable then
        local text = ("%s |cff66dd66%s|r"):format(A.Money(ways[1][1]), ways[1][2])
        if best:Opt("all") then
            for i = 2, #ways do text = text .. (" |cff999999%s|r %s"):format(ways[i][2], A.Money(ways[i][1])) end
        end
        Line(tt, "Best way to sell one", text)
    end
    local group = best:Opt("handIn") and HandIn(x.id)
    if group then Line(tt, "Can be handed in", group) end
end

local drawn = setmetatable({}, { __mode = "k" })
local hooked
local function Draw(tt, data)
    if not (price.active or vendors.active or craft.active or best.active) then return end
    if tt == ShoppingTooltip1 or tt == ShoppingTooltip2 then return end
    local id = Num(data.id)
    if not id or drawn[tt] == id then return end        -- some tooltips are run twice for one item
    if drawn[tt] == nil then tt:HookScript("OnTooltipCleared", function(self) drawn[self] = 0 end) end
    drawn[tt] = id
    local link = Text(data.hyperlink)
    local x = { id = id, key = link and A.Key(link) or id, link = link }
    x.n, x.bound = Stack(tt)
    x.sellable = not x.bound and not NeverSold(id)
    if x.sellable then
        local source
        x.market, source, x.at, x.source = Auction(x.key)
        if source == "Our scans" and not x.source then x.source = select(3, A.Price(x.key)) end
    end
    x.vendor, x.gameVendor, x.others = CF.Items.Vendor(id), HasVendorLine(data), OthersShow()
    if price.active then CF.Try("priceTips", PriceLines, tt, x) end
    if vendors.active then CF.Try("soldByVendors", SoldLine, tt, x) end
    if craft.active then CF.Try("craftCost", CraftLine, tt, x) end
    if best.active then CF.Try("bestWay", BestLine, tt, x) end
end
local function Hook()
    if hooked or not CF.Tips then return end
    hooked = true
    CF.Tips.On("Item", Draw)
end

price = CF:NewFeature("market", {
    key = "priceTips", label = "Prices on tooltips", page = PAGE, group = "Tooltips",
    tip = "What an item goes for at the auction house, what it usually goes for, and what a vendor pays. From your own scans, and from other "
        .. "addons that know prices.",
    options = {
        { key = "stack", label = "For a stack, show", kind = "choice", default = "EACH", tip = "Hold Shift to see the other one.",
          choices = { { "EACH", "One" }, { "STACK", "The stack" }, { "BOTH", "Both" } } },
        { key = "usual", label = "The usual price of the last 14 days", default = true },
        { key = "vendor", label = "What a vendor pays", default = true },
        { key = "age", label = "Say how old a price is after a day", default = true },
        { key = "unknown", label = "Say when there's no price", default = false },
        { key = "paid", label = "What I paid, from the ledger", default = true },
        { key = "rate", label = "How many of my auctions sold, from the ledger", default = false },
        { key = "style", label = "Money as", kind = "choice", default = "COINS", choices = { { "COINS", "Coins" }, { "TEXT", "Letters" } } },
        { key = "round", label = "Leave small change out of big sums", default = true },
        { key = "leave", label = "Leave price lines to Auctionator or TSM when they're on", default = true,
          tip = "They write the same lines themselves. The usual price and the vendor's then aren't shown by us either." },
    },
    Enable = Hook,
})

vendors = CF:NewFeature("market", {
    key = "soldByVendors", label = "Items vendors sell", page = PAGE, group = "Tooltips",
    tip = "Says so on the tooltip when vendors always have an item, and for how much. Learned from the vendors you visit, and for reagents "
        .. "from the game's tables.",
    events = {
        MERCHANT_SHOW = function()
            if not (C_MerchantFrame and C_MerchantFrame.GetItemInfo and GetMerchantNumItems and GetMerchantItemID) then return end
            for i = 1, Num(GetMerchantNumItems()) or 0 do
                local info, id = C_MerchantFrame.GetItemInfo(i), Num(GetMerchantItemID(i))
                local ask = type(info) == "table" and Num(info.price)
                if id and ask and ask > 0 and Num(info.numAvailable) == -1 and not Plain(info.hasExtendedCost) then
                    local each = ask / max(1, Num(info.stackCount) or 1)
                    M.db.vendorSells = M.db.vendorSells or {}
                    M.db.vendorSells[id] = VendorSells(id) ~= each and each or M.db.vendorSells[id]
                end
            end
        end,
    },
    Enable = Hook,
})

craft = CF:NewFeature("market", {
    key = "craftCost", label = "What it costs to make", page = PAGE, group = "Tooltips",
    tip = "The price of the reagents on the tooltip of anything that can be crafted.",
    options = {
        { key = "who", label = "For", kind = "choice", default = "ALL", choices = { { "ALL", "Every recipe" }, { "MINE", "Recipes I know" } } },
        { key = "profit", label = "With what's left after selling it", default = true },
    },
    Enable = Hook,
})

best = CF:NewFeature("market", {
    key = "bestWay", label = "The best way to sell", page = PAGE, group = "Tooltips",
    tip = "Compares a vendor, the auction house after its cut and deposit, and disenchanting. Disenchanting goes by what items gave in WoW "
        .. "Classic. The auction house may not sell it at all: that part is up to you.",
    options = {
        { key = "all", label = "Show the other ways too", default = false },
        { key = "enchant", label = "Count disenchanting", kind = "choice", default = "MINE",
          choices = { { "MINE", "If one of mine enchants" }, { "ALL", "Always" } } },
        { key = "handIn", label = "Say when it can be handed in for reputation", default = true },
    },
    Enable = Hook,
})

---------------------------------------------------------------------------
-- What your bags are worth
---------------------------------------------------------------------------
local text              -- the small text

-- Copper in the bags, and how many stacks nobody knows a price for.
local function BagWorth()
    local sum, unknown = 0, 0
    L.EachStack(function(info)
        local id, n = Num(info.itemID), Num(info.stackCount) or 1
        local link = Text(info.hyperlink)
        local bound = CF.IsSecret(info.isBound) or info.isBound == true or NeverSold(id)
        local each = A.Worth(link and A.Key(link) or id, bound)
        if each then sum = sum + each * n else unknown = unknown + 1 end
    end)
    return sum, unknown
end

-- The bank as Stash last saw it: it doesn't keep which stacks are bound, so only things that always bind are left out.
local function BankWorth()
    local S = CF.modules.stash
    local char = S and S.running and S.Current and S.Current()
    if not (char and type(char.bank) == "table") then return nil end
    local sum = 0
    for id, n in pairs(char.bank) do
        if type(id) == "number" and type(n) == "number" then sum = sum + (A.Worth(id, NeverSold(id)) or 0) * n end
    end
    return sum
end

local BAGS = { "ConvrgeForeverBagWindow", "ContainerFrameCombinedBags", "ContainerFrame1", "EUI_MainBagFrame" }     -- ours, the game's, EllesmereUI's
local function OpenBag()
    for _, name in ipairs(BAGS) do
        local f = _G[name]
        if f and f.IsVisible and f:IsVisible() then return f end      -- the game's count as shown while ours stands in for them
    end
end

local function DrawBags(f)
    if not text then return end
    local bag = OpenBag()
    local docked = f:Opt("where") == "BAGS"
    if not f.active or f:Opt("where") == "NONE" or docked and not bag then return text:Hide() end
    local sum = BagWorth()
    local bank = f:Opt("bank") and BankWorth()
    text.label:SetText("Bags " .. A.Money(sum) .. (bank and "   Bank " .. A.Money(bank) or ""))
    local look = D.Look()
    D.SetFont(text.label, look, f:Opt("size"))
    D.Paint(text, look)
    text:SetSize(text.label:GetStringWidth() + 16, f:Opt("size") + 10)
    if docked then
        text:SetScale(1)
        text:ClearAllPoints()
        text:SetPoint("BOTTOMRIGHT", bag, "TOPRIGHT", 0, 3)
    end
    text:Show()
end

-- Our own window is only made once it's switched on, so this is looked at again now and then.
local watched, Soon = {}, nil
local function Watch(f)
    for _, name in ipairs(BAGS) do
        local bag = _G[name]
        if bag and bag.HookScript and not watched[name] then
            watched[name] = true
            bag:HookScript("OnShow", function() if f.active then Soon(f) end end)
            bag:HookScript("OnHide", function() if f.active then DrawBags(f) end end)
        end
    end
end

function Soon(f)
    Watch(f)
    if f.soon then return end
    f.soon = true
    f:After(0.4, function() f.soon = nil; DrawBags(f) end)
end

local function Register(f)
    CF.Layout.Register("market.bagWorth", {
        frame = text, label = "Bag worth", default = { "BOTTOMRIGHT", "BOTTOMRIGHT", -20, 230 }, place = f:Opt("where") == "FREE", edge = "BOTTOM",
        active = function() return f.active and f:Opt("where") == "FREE" end,
    })
end

local function BackpackLines()
    if not bags.active or not bags:Opt("backpack") then return end
    local tt, button = GameTooltip, MainMenuBarBackpackButton
    if not (tt:IsShown() and tt.GetOwner and tt:GetOwner() == button) then return end
    local sum, unknown = BagWorth()
    tt:AddLine(" ")
    Line(tt, "Everything in your bags", A.Money(sum))
    local bank = bags:Opt("bank") and BankWorth()
    if bank then Line(tt, "Your bank, as last seen", A.Money(bank)) end
    if unknown > 0 then tt:AddLine(("%d stacks with no known price"):format(unknown), 0.6, 0.6, 0.6) end
    tt:Show()
end

local bagHooks
bags = CF:NewFeature("market", {
    key = "bagWorth", label = "What my bags are worth", page = PAGE, group = "Worth",
    tip = "The better of the auction house and a vendor for everything you carry; soulbound things count what a vendor pays.",
    options = {
        { key = "where", label = "Show it", kind = "choice", default = "BAGS",
          choices = { { "BAGS", "Over the open bags" }, { "FREE", "On the screen (/cf move)" }, { "NONE", "Only on the tooltip" } } },
        { key = "backpack", label = "On the backpack's tooltip", default = true },
        { key = "bank", label = "With the bank, as Stash last saw it", default = false },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 24, step = 1, big = 3, default = 12 },
    },
    events = { BAG_UPDATE_DELAYED = Soon, PLAYER_ENTERING_WORLD = Soon, BANKFRAME_CLOSED = Soon },
    Enable = function(f)
        f.soon = nil
        if not text then
            text = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
            text:SetFrameStrata("HIGH")
            text.label = W.Text(text, 12, 1, 1, 1)
            text.label:SetPoint("CENTER")
            text:Hide()
        end
        if not bagHooks then
            bagHooks = true
            local button = MainMenuBarBackpackButton
            -- The game writes that tooltip again and again while the mouse is on it, always through this.
            if button and not (type(button.OnEnterInternal) == "function" and f:Hook(button, "OnEnterInternal", BackpackLines)) and button.HookScript then
                button:HookScript("OnEnter", BackpackLines)
            end
            A.OnPrices(function() if f.active and text:IsShown() then Soon(f) end end)
        end
        Register(f)
        Soon(f)
    end,
    Changed = function(f, option)
        if option == "where" then Register(f) end
        DrawBags(f)
    end,
    Disable = function() if text then text:Hide() end end,
})

---------------------------------------------------------------------------
-- What's in the mailbox
---------------------------------------------------------------------------
local note
local function MailWorth()
    local items, coins, pay = 0, 0, 0
    for i = 1, Num((GetInboxNumItems())) or 0 do
        local _, _, _, _, money, cod, _, has = GetInboxHeaderInfo(i)
        coins, cod = coins + (Num(money) or 0), Num(cod) or 0
        if cod > 0 then pay = pay + 1
        elseif (Num(has) or 0) > 0 then
            for a = 1, ATTACHMENTS_MAX_RECEIVE or 16 do
                local _, id, _, n = GetInboxItem(i, a)
                id = Num(id)
                if id then
                    local link = GetInboxItemLink and Text(GetInboxItemLink(i, a))
                    items = items + (A.Worth(link and A.Key(link) or id, NeverSold(id)) or 0) * (Num(n) or 1)
                end
            end
        end
    end
    return items, coins, pay
end

local function DrawMail(f)
    if not (MailFrame and MailFrame:IsShown() and GetInboxNumItems and GetInboxHeaderInfo and GetInboxItem) then if note then note:Hide() end return end
    local items, coins, pay = MailWorth()
    if items + coins == 0 then if note then note:Hide() end return end
    if not note then
        note = CreateFrame("Frame", nil, MailFrame, "BackdropTemplate")
        note:SetPoint("TOPRIGHT", MailFrame, "BOTTOMRIGHT", 0, -2)
        note.label = W.Text(note, 12, 1, 1, 1)
        note.label:SetPoint("CENTER")
        W.Flat(note, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    end
    local parts = {}
    if items > 0 then parts[1] = "Items " .. A.Money(items) end
    if coins > 0 then parts[#parts + 1] = "Money " .. A.Money(coins) end
    if pay > 0 then parts[#parts + 1] = ("without %d to pay for"):format(pay) end
    note.label:SetText(table.concat(parts, "   "))
    note:SetSize(note.label:GetStringWidth() + 16, 22)
    note:Show()
end
local function MailSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; DrawMail(f) end)
end
mail = CF:NewFeature("market", {
    key = "mailWorth", label = "What my mail is worth", page = PAGE, group = "Worth",
    tip = "Under the mailbox: what the items in it would bring, and the money waiting. What has to be paid for isn't counted.",
    events = { MAIL_SHOW = MailSoon, MAIL_INBOX_UPDATE = MailSoon },
    Enable = function(f) f.soon = nil; DrawMail(f) end,
    Disable = function() if note then note:Hide() end end,
})
