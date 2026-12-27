-- The Market: prices on tooltips, and what your bags and mail are worth.
--
--   priceTips       auction price for one or for the stack and how old it is, the usual price, what a vendor pays
--   soldByVendors   "Vendor sells it for": from the game's tables (Professions) and the vendors you opened
--   craftCost       what the materials cost, and the profit or loss after the auction house's cut
--   crateTips       a crate's bundles with what each goes for, the cheapest first; a writ's items (A.Orders.Of)
--   handInTips      which faction takes an item for reputation (Turn-ins' list)
--   bagWorth        a small text by the open bags or anywhere on the screen, and on the backpack's tooltip
--   mailWorth       the same for what's in the mailbox
--
--   A.Worth(key, bound)   what one brings: the better of the vendor and the auction house; nil: unknown
--   A.Money(copper)       as text, in the style picked for tooltips
--
-- All lines come from one hook, so they're always in this order. A line's label says what the number is, and
-- "each" or "stack of 20" when the tooltip is about more than one. The game rebuilds tooltips of bag items a few
-- times a second, so holding Shift changes them on the spot.
--
-- Saved: db.vendorSells[itemID] = copper for one, from vendors that have any number of them

local _, CF = ...
local A, L = CF.Market, CF.Loot
local M = CF.modules.market
local W, D, Plain = CF.W, CF.Display, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local PAGE = "tooltips"
local WEEK = 7 * 86400
local LABEL = { 0.6, 0.8, 1 }

local price, vendors, craft, crates, handIns, bags, mail       -- the features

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
local function Ago(at)
    local s = time() - at
    return s < 60 and "just now" or A.Age(at) .. " ago"
end

local function PriceLines(tt, x)
    local f = price
    local how = f:Opt("stack")
    local whole = x.n > 1 and (how == "STACK") ~= (IsShiftKeyDown() and true or false)
    -- "Auction house", ", each" or ", stack of 20", and the note in brackets after it
    local function Say(label, note, copper, after, r, g, b)
        local both = x.n > 1 and how == "BOTH"
        if x.n > 1 and not both then label = label .. (whole and (", stack of %d"):format(x.n) or ", each") end
        local text = both and ("%s each, %s for %d"):format(A.Money(copper), A.Money(copper * x.n), x.n) or A.Money(whole and copper * x.n or copper)
        Line(tt, label .. (note and " |cff999999(" .. note .. ")|r" or ""), text .. (after or ""), r, g, b)
    end
    if x.sellable and not x.others then
        local usual = f:Opt("usual") and A.Average(x.key) or nil
        if x.market then
            local notes = {}
            if x.source == "guild" then notes[1] = "from your guild" end
            if x.at and f:Opt("age") then notes[#notes + 1] = Ago(x.at) end
            local off = usual and usual > 0 and floor((x.market / usual - 1) * 100 + 0.5) or 0
            local after = off <= -10 and (" |cff66dd66(%d%% below usual)|r"):format(-off) or off >= 10 and (" |cffff9966(%d%% above usual)|r"):format(off) or nil
            local grey = x.at and time() - x.at > WEEK and 0.7 or 1
            Say("Auction house", notes[1] and table.concat(notes, ", "), x.market, after, grey, grey, grey)
        elseif f:Opt("unknown") then Line(tt, "Auction house", "no price yet", 0.6, 0.6, 0.6) end
        if usual then Say("Usual price", nil, usual, nil, 0.85, 0.85, 0.85) end
    end
    if f:Opt("vendor") and x.vendor and x.vendor > 0 and not x.gameVendor and not x.others then Say("Vendor pays you", nil, x.vendor) end
    if f:Opt("rate") then
        local sold, expired = A.Ledger.Rate(x.key)
        if sold + expired > 0 then Line(tt, "Your auctions that sold", ("%d of %d"):format(sold, sold + expired), 0.85, 0.85, 0.85) end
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
    Line(tt, "Vendor sells it for" .. (x.n > 1 and ", each" or ""), A.Money(ask) .. (dear and " |cff66dd66(cheaper than the auction house)|r" or ""))
end

local function CraftLine(tt, x)
    local K = CF.Crafts
    if not (K and K.ByItem and K.Cost) then return end
    local cost, missing, makes
    for _, r in ipairs(K.ByItem(x.id) or {}) do
        if craft:Opt("who") == "ALL" or K.Known(r.id) then
            local sum, unknown = K.Cost(r, 1)
            local each = sum / max(1, r.makes or 1)
            local n = type(unknown) == "table" and #unknown or 0
            if n < #r.reagents and (not cost or n < missing or n == missing and each < cost) then cost, missing, makes = each, n, r.makes or 1 end
        end
    end
    if not cost then return end
    local each = (x.n > 1 or makes > 1) and ", each" or ""
    if missing > 0 then
        return Line(tt, "Materials cost" .. each, ("more than %s |cff999999(%d without a price)|r"):format(A.Money(cost), missing))
    end
    Line(tt, "Materials cost" .. each, A.Money(cost))
    if not (craft:Opt("profit") and x.sellable and x.market) then return end
    local left = x.market * (1 - A.Cut()) - cost
    if left >= 0 then Line(tt, "Profit if you make and sell it" .. each, A.Money(left), 0.4, 0.87, 0.4)
    else Line(tt, "Loss if you make and sell it" .. each, A.Money(-left), 1, 0.42, 0.36) end
end

-- A crate's options, the cheapest first, or what a writ asks for.
local function CrateLines(tt, x)
    local o = A.Orders.Of(x.id, x.data)
    if not o then return end
    tt:AddLine(" ")
    tt:AddLine((o.kind == "crates" and "Fill it with one of these" or "It asks for") .. (o.at and (" |cff999999(prices from %s)|r"):format(Ago(o.at)) or ""), LABEL[1], LABEL[2], LABEL[3])
    for _, b in ipairs(o.options) do
        for _, n in ipairs(b.needs) do
            local text = n.price and A.Money(n.price * n.n) or "|cff999999no price|r"
            Line(tt, ("|cffffffff%d|r %s%s"):format(n.n, n.name, n.have > 0 and (" |cff%s(have %d)|r"):format(n.have >= n.n and "66dd66" or "999999", n.have) or ""),
                text .. (b.cheapest and " |cff66dd66cheapest|r" or ""))
        end
    end
    local b = o.options[1]
    if #b.needs > 1 and b.whole then Line(tt, "All of it", A.Money(b.whole)) end
    if b.cost and b.whole and b.cost > 0 and b.cost < b.whole then
        local need = b.missing[1]
        Line(tt, #b.missing == 1 and ("Still to buy: %d %s"):format(need[2], W.ItemName(need[1])) or "Still to buy", A.Money(b.cost), 0.85, 0.85, 0.85)
    end
    if o.priced == 0 then tt:AddLine("Scan the auction house to see what these go for.", 0.6, 0.6, 0.6) end
end

local takers
local function HandInLine(tt, x)
    if not takers then
        takers = {}
        local side = Plain((UnitFactionGroup("player")))
        for _, e in ipairs(CF.TURNIN and CF.TURNIN.TURNINS or {}) do
            if not e.faction or e.faction == side then
                for _, i in ipairs(e.items or {}) do takers[i[1]] = takers[i[1]] or e.group end
            end
        end
    end
    if takers[x.id] then Line(tt, "Can be handed in", takers[x.id]) end
end

local drawn = setmetatable({}, { __mode = "k" })
local hooked
local function Draw(tt, data)
    if not (price.active or vendors.active or craft.active or crates.active or handIns.active) then return end
    if tt == ShoppingTooltip1 or tt == ShoppingTooltip2 then return end
    local id = Num(data.id)
    if not id or drawn[tt] == id then return end        -- some tooltips are run twice for one item
    if drawn[tt] == nil then tt:HookScript("OnTooltipCleared", function(self) drawn[self] = 0 end) end
    drawn[tt] = id
    local link = Text(data.hyperlink)
    local x = { id = id, key = link and A.Key(link) or id, data = data }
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
    if handIns.active then CF.Try("handInTips", HandInLine, tt, x) end
    if crates.active then CF.Try("crateTips", CrateLines, tt, x) end
end
local function Hook()
    if hooked or not CF.Tips then return end
    hooked = true
    CF.Tips.On("Item", Draw)
end

price = CF:NewFeature("market", {
    key = "priceTips", label = "Prices on tooltips", page = PAGE, group = "Tooltips",
    tip = "What an item goes for at the auction house and when that was seen, what it usually goes for, and what a vendor pays you. From your "
        .. "own scans, and from other addons that know prices.",
    options = {
        { key = "stack", label = "For a stack, show", kind = "choice", default = "EACH", tip = "Hold Shift to see the other one.",
          choices = { { "EACH", "Price for one" }, { "STACK", "Price for the stack" }, { "BOTH", "Both" } } },
        { key = "usual", label = "Usual price", tip = "The middle of the last 14 days you have prices for. The auction price also says when it's far from it.", default = true },
        { key = "vendor", label = "What a vendor pays you", default = true },
        { key = "age", label = "Say how old the auction price is", default = true },
        { key = "unknown", label = "Say when there's no price", default = false },
        { key = "rate", label = "How many of my auctions of it sold", tip = "Out of all that ran out or sold. Needs the ledger.", default = false },
        { key = "style", label = "Money as", kind = "choice", default = "COINS", choices = { { "COINS", "Coins" }, { "TEXT", "Letters" } } },
        { key = "round", label = "Round big sums", tip = "Whole silver from 1 gold, whole gold from 100.", default = true },
        { key = "leave", label = "Leave price lines to Auctionator or TSM when they're on", default = true,
          tip = "They write the same lines themselves. The usual price and the vendor's then aren't shown by us either." },
    },
    Enable = Hook,
})

vendors = CF:NewFeature("market", {
    key = "soldByVendors", label = "What vendors sell it for", page = PAGE, group = "Tooltips",
    tip = "When vendors always have an item, what they ask for it. Learned from the vendors you visit, and for materials from the game's tables.",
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
    key = "craftCost", label = "Materials cost and profit", page = PAGE, group = "Tooltips",
    tip = "On anything that can be crafted: what the materials for one cost at the auction house or a vendor, whichever is cheaper, and what you'd "
        .. "make or lose by selling it. The cheapest recipe counts.",
    options = {
        { key = "who", label = "Show it for", kind = "choice", default = "ALL", choices = { { "ALL", "Every recipe" }, { "MINE", "Recipes I know" } } },
        { key = "profit", label = "Profit or loss if I make and sell it", tip = "The auction price less the auction house's cut and the materials.", default = true },
    },
    Enable = Hook,
})

crates = CF:NewFeature("market", {
    key = "crateTips", label = "Cheapest way to fill a crate", page = PAGE, group = "Tooltips",
    tip = "On a waylaid crate: every bundle it takes, how many you have, and what the whole bundle goes for by the last prices seen, the cheapest first. "
        .. "What you have counts too, since you could sell it instead. On a craftsman's writ: what its item goes for.",
    Enable = Hook,
})

handIns = CF:NewFeature("market", {
    key = "handInTips", label = "Can be handed in for reputation", page = PAGE, group = "Tooltips",
    tip = "Names the faction or place that takes an item in a repeatable quest.",
    Enable = Hook,
})

-- Up to December 2026 hand-ins were an option of "The best way to sell", which is gone.
function M:Migrate()
    local all = self.db.features
    -- Prices on tooltips came before the crates': whoever has them gets those too, once.
    if not self.db.crateTipsGiven then
        self.db.crateTipsGiven = true
        if all.priceTips.on then all.crateTips.on = true end
    end
    local old = all.bestWay
    if type(old) ~= "table" then return end
    if old.on and old.handIn ~= false then all.handInTips.on = true end
    all.bestWay = nil
end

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
    text.label:SetText("Bags worth " .. A.Money(sum) .. (bank and "   Bank worth " .. A.Money(bank) or ""))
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
    Line(tt, "Your bags are worth", A.Money(sum))
    local bank = bags:Opt("bank") and BankWorth()
    if bank then Line(tt, "Your bank, as last seen, is worth", A.Money(bank)) end
    if unknown > 0 then tt:AddLine(("Without %d %s that %s no price yet"):format(unknown, unknown == 1 and "stack" or "stacks", unknown == 1 and "has" or "have"), 0.6, 0.6, 0.6) end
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
    if items > 0 then parts[1] = "Items worth " .. A.Money(items) end
    if coins > 0 then parts[#parts + 1] = "Money " .. A.Money(coins) end
    if pay > 0 then parts[#parts + 1] = ("%d to pay for, not counted"):format(pay) end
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
