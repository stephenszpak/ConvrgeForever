-- Everyday: vendors and looting.

local _, CF = ...
local Q = CF.QoL
local W = CF.W

local function Money(copper)
    return GetCoinTextureString and GetCoinTextureString(copper) or (math.floor(copper / 10000) .. "g")
end

local function SkipOption(what)
    return { key = "skip", label = "Hold to skip", kind = "choice", choices = Q.SKIP_KEYS, default = "SHIFT",
        tip = "Hold this key as you open the vendor and " .. what .. "." }
end

-- Calls fn(info, bag, slot) for every stack in your bags.
local function EachStack(fn)
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then fn(info, bag, slot) end
        end
    end
end

-- Empty bag slots an item can go in (quivers and the like only take their own kind).
local function FreeSlots(itemID)
    local family = itemID and C_Item.GetItemFamily and C_Item.GetItemFamily(itemID) or 0
    local free = 0
    for bag = 0, NUM_BAG_SLOTS or 4 do
        local n, kind = C_Container.GetContainerNumFreeSlots(bag)
        kind = kind or 0
        if kind == 0 or (family > 0 and bit.band(family, kind) ~= 0) then free = free + (n or 0) end
    end
    return free
end

---------------------------------------------------------------------------
-- Repair
---------------------------------------------------------------------------
local function RepairCost()
    if not (CanMerchantRepair and GetRepairAllCost and RepairAllItems and CanMerchantRepair()) then return 0 end
    local cost, can = GetRepairAllCost()
    return can and cost or 0
end

local function GuildPays()
    if not (IsInGuild() and CanGuildBankRepair and CanGuildBankRepair()) then return false end
    return not GetGuildBankWithdrawMoney or GetGuildBankWithdrawMoney() ~= 0   -- -1 is no limit
end

-- last: junk has been sold already, so there's no more money coming.
local function PayMyself(f, last)
    local cost = RepairCost()
    f.short = nil
    if cost <= 0 then return end
    local have = GetMoney()
    if have >= cost then
        RepairAllItems()
        Q.Say("Repaired for " .. Money(cost) .. ".")
    elseif not last and CF:Feature("qol", "sellJunk").active then
        f.short = true
    else
        Q.Say(("Not enough money to repair: it costs %s and you have %s."):format(Money(cost), Money(have)))
    end
end

CF:NewFeature("qol", {
    key = "repair", label = "Repair at vendors", page = "vendors",
    tip = "Repairs everything when you open a vendor who can, and says what it cost.",
    options = {
        { key = "guild", label = "Use guild bank money first", default = false,
          tip = "When your guild lets you. Whatever the guild bank doesn't cover, you pay yourself." },
        SkipOption("nothing is repaired"),
    },
    events = {
        MERCHANT_SHOW = function(f)
            f.open, f.short = true, nil
            local cost = RepairCost()
            if cost <= 0 or Q.Held(f:Opt("skip")) then return end
            if not (f:Opt("guild") and GuildPays()) then return PayMyself(f) end
            RepairAllItems(true)
            -- The answer takes a moment. No change after a while means the guild didn't pay.
            local tries, visit = 0, {}
            f.visit = visit
            local function Check()
                if not f.open or f.visit ~= visit then return end
                tries = tries + 1
                local left = RepairCost()
                if left >= cost and tries < 4 then return f:After(0.5, Check) end
                if left < cost then Q.Say("Repaired for " .. Money(cost - left) .. " from the guild bank.") end
                PayMyself(f)
            end
            f:After(0.5, Check)
        end,
        MERCHANT_CLOSED = function(f) f.open, f.short = nil, nil end,
    },
    Disable = function(f) f.open, f.short = nil, nil end,
})

---------------------------------------------------------------------------
-- Sell junk: a few stacks at a time, each checked before the next lot goes
---------------------------------------------------------------------------
local BATCH, BUYBACK = 8, 12

-- Loot & Bags lets the player mark items for the bank or mail, or as no junk.
local function MarkedToStay(id)
    local marks = CF:IsModuleRunning("loot") and CF.Loot.Marks
    return marks and (marks.Get("bank", id) or marks.Get("mail", id) or marks.NotJunk(id)) or false
end

-- The one rule for grey items: the coin on junk in Bag Windows asks this too. Gives what one sells for, or nil.
function Q.IsJunk(info, bag, slot)
    if CF.IsSecret(info.quality) or info.quality ~= 0 or info.hasNoValue then return nil end
    local price = CF.Items.Vendor(info.itemID)
    if price and price > 0 and not MarkedToStay(info.itemID) and not CF.Protect.Why(info.itemID, bag, slot) then return price end
end

local function JunkList(limit)
    local list = {}
    EachStack(function(info, bag, slot)
        local price = not info.isLocked and #list < limit and Q.IsJunk(info, bag, slot)
        if price then
            local n = info.stackCount or 1
            list[#list + 1] = { bag = bag, slot = slot, id = info.itemID, n = n, value = price * n }
        end
    end)
    return list
end

local function StillThere(s)
    local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
    return info and info.itemID == s.id and (info.stackCount or 1) == s.n
end

-- Counts what has left the bags since last time.
local function Settle(job)
    local waiting = {}
    for _, s in ipairs(job.sent) do
        if StillThere(s) then waiting[#waiting + 1] = s
        else job.sold, job.total = job.sold + 1, job.total + s.value end
    end
    job.sent = waiting
end

local function JunkDone(f)
    local job = f.job
    f.job = nil
    if job then
        Settle(job)
        if job.sold > 0 and f:Opt("chat") then
            Q.Say(("Sold %d junk %s for %s."):format(job.sold, job.sold == 1 and "item" or "items", Money(job.total)))
        end
    end
    local repair = CF:Feature("qol", "repair")
    if f.open and repair.active and repair.short then
        repair:After(0.5, function() if repair.short then PayMyself(repair, true) end end)
    end
end

local function JunkStep(f)
    local job = f.job
    if not (job and f.open) then return end
    if InCombatLockdown() then return JunkDone(f) end
    Settle(job)
    if #job.sent > 0 then
        job.tries = job.tries + 1
        if job.tries >= 6 then
            if job.sold == 0 then return JunkDone(f) end   -- this vendor isn't buying
            job.sent, job.tries = {}, 0                    -- leave those, go on with the rest
        elseif job.tries == 3 then                         -- the game drops some when they come too fast
            for _, s in ipairs(job.sent) do
                if StillThere(s) then C_Container.UseContainerItem(s.bag, s.slot) end
            end
        end
    end
    if #job.sent == 0 then
        job.tries = 0
        -- The first goes alone: a vendor who doesn't buy then only says so once.
        for _ = 1, job.next == 1 and 1 or BATCH do
            local s = job.list[job.next]
            if not s then break end
            job.next = job.next + 1
            if StillThere(s) then
                job.sent[#job.sent + 1] = s
                C_Container.UseContainerItem(s.bag, s.slot)
            end
        end
        if #job.sent == 0 and not job.list[job.next] then return JunkDone(f) end
    end
    f:After(0.25, JunkStep)
end

CF:NewFeature("qol", {
    key = "sellJunk", label = "Sell junk at vendors", page = "vendors",
    tip = "Sells your grey items when you open a vendor.",
    options = {
        { key = "chat", label = "Say what it came to in chat", default = true },
        { key = "buyback", label = "Stop at 12, so you can buy it all back", default = false },
        SkipOption("your junk stays in your bags"),
    },
    events = {
        MERCHANT_SHOW = function(f)
            f.open, f.job = true, nil
            local skip = Q.Held(f:Opt("skip"))
            f.visit = (f.visit or 0) + 1
            local visit = f.visit
            f:After(0.2, function()
                if not f.open or f.visit ~= visit then return end
                local list = (skip or InCombatLockdown()) and {} or JunkList(f:Opt("buyback") and BUYBACK or math.huge)
                if #list == 0 then return JunkDone(f) end
                f.job = { list = list, next = 1, sent = {}, tries = 0, sold = 0, total = 0 }
                JunkStep(f)
            end)
        end,
        MERCHANT_CLOSED = function(f) f.open = nil; JunkDone(f) end,
    },
    Disable = function(f) f.open, f.job = nil, nil end,
})

---------------------------------------------------------------------------
-- Buy in bulk
---------------------------------------------------------------------------
-- What the vendor asks for item number `index`, or nil and why not. Amounts are
-- in lots: `per` items for `price` copper and `costs`.
local function Offer(index)
    local o = { index = index, costs = {} }
    local special
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local i = C_MerchantFrame.GetItemInfo(index)
        if not i then return nil end
        o.name, o.icon, o.price, o.per, o.stock, special = i.name, i.texture, i.price, i.stackCount, i.numAvailable, i.hasExtendedCost
        if i.isPurchasable == false then return nil, "The vendor won't sell you that yet." end
    elseif GetMerchantItemInfo then
        local canBuy
        o.name, o.icon, o.price, o.per, o.stock, canBuy, _, special = GetMerchantItemInfo(index)
        if canBuy == false then return nil, "The vendor won't sell you that yet." end
    end
    o.link = GetMerchantItemLink and GetMerchantItemLink(index)
    o.id = o.link and tonumber(o.link:match("item:(%d+)"))
    if not (o.name and o.id and BuyMerchantItem) then return nil end
    o.price, o.per = o.price or 0, math.max(1, o.per or 1)
    if o.stock and o.stock < 0 then o.stock = nil end   -- -1: never runs out
    o.stack = math.max(select(8, C_Item.GetItemInfo(o.id)) or 1, 1)
    o.most = math.max(o.per, GetMerchantItemMaxStack and GetMerchantItemMaxStack(index) or o.per)   -- in one purchase

    if special then
        for j = 1, math.max(GetMerchantItemCostInfo and GetMerchantItemCostInfo(index) or 0, MAX_ITEM_COST or 3) do
            local icon, need, link, currency = GetMerchantItemCostItem(index, j)
            if need and need > 0 then
                local have
                if currency then
                    local info = link and C_CurrencyInfo.GetCurrencyInfoFromLink and C_CurrencyInfo.GetCurrencyInfoFromLink(link)
                    have = info and info.quantity
                elseif link then
                    have = C_Item.GetItemCount(link)
                end
                if not have then return nil, "Can't tell what that costs, so buy it the normal way." end
                o.costs[#o.costs + 1] = { icon = icon, need = need, have = have, name = currency or link }
            end
        end
        if #o.costs == 0 then return nil, "Can't tell what that costs, so buy it the normal way." end
    end
    return o
end

local function Room(o)
    local room = FreeSlots(o.id) * o.stack
    EachStack(function(info) if info.itemID == o.id then room = room + math.max(0, o.stack - (info.stackCount or 1)) end end)
    return room
end

-- The most lots you can buy, and what stops you there.
local function MostLots(o)
    local lots, why = math.floor(Room(o) / o.per), "bag space"
    local function Cap(n, reason) if n < lots then lots, why = n, reason end end
    if o.price > 0 then Cap(math.floor(GetMoney() / o.price), "money") end
    for _, c in ipairs(o.costs) do Cap(math.floor(c.have / c.need), c.name) end
    if o.stock then Cap(o.stock, "what the vendor has left") end
    return lots, why
end

local function PriceText(o, lots)
    local t = {}
    if o.price > 0 or #o.costs == 0 then t[1] = Money(o.price * lots) end
    for _, c in ipairs(o.costs) do t[#t + 1] = c.need * lots .. " " .. c.name end
    return table.concat(t, " and ")
end

local function SameOffer(a, b)
    if not b or a.id ~= b.id or a.price ~= b.price or a.per ~= b.per or #a.costs ~= #b.costs then return false end
    for i, c in ipairs(a.costs) do
        if c.need ~= b.costs[i].need or c.name ~= b.costs[i].name then return false end
    end
    return true
end

local function BuyDone(f, note)
    local job = f.job
    f.job = nil
    if not job then return end
    if job.asked then job.got = job.got + math.max(0, C_Item.GetItemCount(job.offer.id) - job.before) end
    -- What came in tells what was paid.
    local lots = math.ceil(job.got / job.offer.per)
    local what = job.offer.link
    if note then
        Q.Say(("Bought %d of %d %s%s: %s."):format(job.got, job.want, what,
            lots > 0 and (" for " .. PriceText(job.offer, lots)) or "", note))
    else
        Q.Say(("Bought %d %s for %s."):format(job.got, what, PriceText(job.offer, lots)))
    end
end

-- One purchase at a time; the next waits until the last is in your bags.
local function BuyStep(f)
    local job = f.job
    if not job then return end
    local o = job.offer
    if job.asked then
        local came = C_Item.GetItemCount(o.id) - job.before
        if came < job.asked then
            job.waited = job.waited + 1
            if job.waited < 20 then return f:After(0.2, BuyStep) end
            return BuyDone(f, "the rest didn't arrive")
        end
        job.got, job.asked = job.got + came, nil
        if came > job.want then return BuyDone(f, "the vendor sent more than expected") end
    end
    if job.got >= job.want then return BuyDone(f) end
    local now = Offer(o.index)
    if not SameOffer(o, now) then return BuyDone(f, "the vendor's offer changed") end
    local lots, why = MostLots(now)
    if lots < 1 then return BuyDone(f, "stopped by " .. why) end
    local n = math.min(lots * o.per, job.want - job.got, math.max(1, math.floor(o.most / o.per)) * o.per)
    job.before, job.asked, job.waited = C_Item.GetItemCount(o.id), n, 0
    if n == o.per then BuyMerchantItem(o.index) else BuyMerchantItem(o.index, n) end
    f:After(0.2, BuyStep)
end

-- The little window beside the vendor's.
local function BuyWindow(f)
    if f.win then return f.win end
    local w = CreateFrame("Frame", "ConvrgeForeverBulkBuy", UIParent, "BackdropTemplate")
    f.win = w
    w:SetSize(290, 150)
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    W.Flat(w, 0.07, 0.07, 0.07, 0.97, 0.25, 0.25, 0.25, 1)
    w.icon = w:CreateTexture(nil, "ARTWORK")
    w.icon:SetSize(30, 30)
    w.icon:SetPoint("TOPLEFT", 10, -10)
    w.title = W.Text(w, 13, 1, 1, 1)
    w.title:SetPoint("TOPLEFT", 48, -11)
    w.title:SetPoint("TOPRIGHT", -30, -11)
    w.note = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.note:SetPoint("TOPLEFT", 48, -28)
    w.note:SetPoint("TOPRIGHT", -10, -28)
    W.Button(w, "x", 18, 18, function() w:Hide() end):SetPoint("TOPRIGHT", -6, -6)

    -- Whole lots only, and no more than you can have.
    local function SetLots(n)
        w.lots = math.max(0, math.min(n, w.most))
        w.Refresh()
    end
    w.SetLots = SetLots
    W.Button(w, "-", 24, 24, function() SetLots(w.lots - w.step) end):SetPoint("TOPLEFT", 10, -52)
    w.box = W.EditBox(w, 70, "", function(text)
        if w.filling then return end
        w.lots = math.max(0, math.min(math.ceil((tonumber(text) or 0) / w.offer.per), w.most))
        w.Refresh(true)
    end)
    w.box:SetNumeric(true)
    w.box:SetPoint("TOPLEFT", 38, -52)
    w.box:SetScript("OnEditFocusLost", function() w.Refresh() end)
    W.Button(w, "+", 24, 24, function() SetLots(w.lots + w.step) end):SetPoint("TOPLEFT", 112, -52)
    W.Button(w, "As many as I can", 130, 24, function() SetLots(w.most) end):SetPoint("TOPRIGHT", -10, -52)

    w.total = W.Text(w, 13, 1, 1, 1)
    w.total:SetPoint("TOPLEFT", 10, -88)
    w.total:SetPoint("TOPRIGHT", -10, -88)
    w.buy = W.Button(w, "Buy", 100, 24, function()
        if w.lots < 1 or f.job then return end
        local o, lots = w.offer, w.lots
        w.box:ClearFocus()
        f.asking = true
        W.Confirm(("Buy %d %s for %s?"):format(lots * o.per, o.link, PriceText(o, lots)), "Buy", function()
            f.asking = nil
            if not (f.active and f.open) or f.job then return end
            w:Hide()
            f.job = { offer = o, want = lots * o.per, got = 0 }
            BuyStep(f)
        end)
    end)
    w.buy:SetPoint("BOTTOMRIGHT", -10, 10)

    function w.Refresh(typing)
        local o, n = w.offer, w.lots * w.offer.per
        if not typing then
            w.filling = true
            w.box:SetText(tostring(n))
            w.filling = false
        end
        w.total:SetText(n > 0 and ("%d for %s"):format(n, PriceText(o, w.lots)) or "None")
        w.buy:SetAlpha(n > 0 and 1 or 0.4)
    end
    W.ApplySkin()
    return w
end

local function OpenBuy(f, index)
    if f.job then return Q.Say("Still buying, one moment.") end
    local o, why = Offer(index)
    if not o then return Q.Say(why or "That can't be bought in bulk.") end
    local w = BuyWindow(f)
    local most, limit = MostLots(o)
    w.offer, w.most = o, most
    w.step = math.max(1, math.floor(o.stack / o.per))   -- the buttons go a stack at a time
    w.icon:SetTexture(o.icon)
    w.title:SetText(o.link)
    w.note:SetText(("%sUp to %d (%s)"):format(o.per > 1 and ("Sold in %ds. "):format(o.per) or "", most * o.per, limit))
    w:ClearAllPoints()
    if MerchantFrame then w:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", 6, -20) else w:SetPoint("CENTER") end
    w.SetLots(math.min(w.step, most))
    w:Show()
end

local function CloseBuy(f)
    f.open = nil
    if f.win then f.win:Hide() end
    if f.asking then Q.HidePopup("CONVRGEFOREVER_CONFIRM") end
    f.asking = nil
end

CF:NewFeature("qol", {
    key = "bulkBuy", label = "Buy several stacks at once", page = "vendors",
    tip = "Alt-click an item at a vendor to choose how many you want. You see the total price and confirm it before anything is bought.",
    options = {
        { key = "hint", label = "Mention Alt-click on the vendor's tooltips", default = true },
    },
    events = {
        MERCHANT_SHOW = function(f) f.open = true end,
        MERCHANT_CLOSED = function(f)
            if f.open then CloseBuy(f) end
            BuyDone(f, "the vendor closed")
        end,
    },
    Enable = function(f)
        f:Hook(nil, "MerchantItemButton_OnModifiedClick", function(_, button)
            if not (f.open and IsAltKeyDown()) or IsShiftKeyDown() or IsControlKeyDown() then return end
            if MerchantFrame and MerchantFrame.selectedTab and MerchantFrame.selectedTab ~= 1 then return end   -- buyback
            OpenBuy(f, button:GetID())
        end)
        f:Hook(GameTooltip, "SetMerchantItem", function(_, tip)
            if not f:Opt("hint") then return end
            tip:AddLine("Alt-click to buy several stacks", W.AccentForText())
            tip:Show()
        end)
        f.open = MerchantFrame and MerchantFrame:IsShown() or nil
    end,
    Disable = function(f)
        if f.open then CloseBuy(f) end
        f.job = nil
    end,
})

---------------------------------------------------------------------------
-- Quest reward that sells for the most
---------------------------------------------------------------------------
local function RewardButton(i)
    local rewards = QuestInfoRewardsFrame and QuestInfoRewardsFrame.RewardButtons
    for _, b in ipairs(rewards or {}) do
        if b.type == "choice" and b:GetID() == i and b:IsShown() then return b end
    end
end

local function Unmark(f)
    if f.mark then f.mark:Hide() end
end

local function MarkReward(f, i)
    local b = RewardButton(i)
    if not b then return end
    if not f.mark then
        f.mark = CreateFrame("Frame", nil, b)
        f.mark:SetSize(18, 18)
        local t = f.mark:CreateTexture(nil, "OVERLAY")
        t:SetAllPoints()
        t:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    end
    f.mark:SetParent(b)
    f.mark:SetFrameLevel(b:GetFrameLevel() + 5)
    f.mark:ClearAllPoints()
    f.mark:SetPoint("TOPLEFT", b, "TOPLEFT", -4, 4)
    f.mark:Show()
end

local function BestReward(f, look, tries)
    if f.look ~= look then return end
    local best, bestValue, bestLink, loading = nil, 0, nil, false
    for i = 1, GetNumQuestChoices() or 0 do
        local link = GetQuestItemLink("choice", i)
        local _, _, count = GetQuestItemInfo("choice", i)
        local price = link and CF.Items.Vendor(link)
        if not price then
            loading = true
        elseif price * math.max(1, count or 1) > bestValue then
            best, bestValue, bestLink = i, price * math.max(1, count or 1), link
        end
    end
    -- The game may still be loading an item: naming a winner now could be wrong.
    if loading then
        if tries < 8 then f:After(0.4, function() BestReward(f, look, tries + 1) end) end
        return
    end
    if not best then return end
    MarkReward(f, best)
    if f:Opt("chat") then Q.Say(("The reward that sells for the most is %s: %s."):format(bestLink, Money(bestValue))) end
end

local function StopLooking(f) f.look = nil; Unmark(f) end

CF:NewFeature("qol", {
    key = "rewardValue", label = "Show the quest reward that sells for the most", page = "vendors",
    tip = "Puts a coin on the reward a vendor pays the most for. It never picks one for you.",
    options = {
        { key = "chat", label = "Say it in chat too", default = false },
    },
    events = {
        QUEST_COMPLETE = function(f)
            StopLooking(f)
            if (GetNumQuestChoices and GetNumQuestChoices() or 0) < 2 then return end
            local look = {}
            f.look = look
            f:After(0, function() BestReward(f, look, 0) end)   -- once the game has drawn the rewards
        end,
        QUEST_FINISHED = StopLooking,
        QUEST_DETAIL = StopLooking,
    },
    Disable = StopLooking,
})

---------------------------------------------------------------------------
-- Looting
---------------------------------------------------------------------------
-- "leave", "take", or nil when the bind on pickup feature is off.
local function BindMode()
    local f = CF:Feature("qol", "bindLoot")
    return f.active and f:Opt("mode") or nil
end

local function BindsOnPickup(link)
    return link and select(14, C_Item.GetItemInfo(link)) == 1 or false
end

local function AutoLooting(auto)
    if auto ~= nil then return auto end
    return GetCVarBool("autoLootDefault") ~= (IsModifiedClick and IsModifiedClick("AUTOLOOTTOGGLE") or false)
end

-- As master looter, items at the threshold open the hand-out list: that's yours to do.
local function MasterThreshold()
    local get = GetLootMethod or (C_PartyInfo and C_PartyInfo.GetLootMethod)
    if not (get and IsInGroup()) then return nil end
    local method, who = get()
    local master = Enum.LootMethod and Enum.LootMethod.Masterlooter or 2
    if (method == "master" or method == master) and who == 0 then return GetLootThreshold and GetLootThreshold() or 2 end
end

local function LootAll()
    local threshold, free, leave = MasterThreshold(), FreeSlots(), BindMode() == "leave"
    for i = GetNumLootItems(), 1, -1 do
        local kind = GetLootSlotType and GetLootSlotType(i)
        if kind and kind ~= (LOOT_SLOT_ITEM or 1) then
            LootSlot(i)   -- money and currency always fit
        else
            local _, _, count, _, quality, locked, quest = GetLootSlotInfo(i)
            local link = GetLootSlotLink(i)
            local id = link and tonumber(link:match("item:(%d+)"))
            local skip = locked or (threshold and (quality or 0) >= threshold) or (leave and not quest and BindsOnPickup(link))
            if not skip then
                -- With no empty slot, only what tops up a stack you have.
                local stack = id and select(8, C_Item.GetItemInfo(id)) or 1
                local extra = id and stack > 1 and C_Item.GetItemCount(id) % stack or 0
                if extra > 0 and extra + (count or 1) <= stack then
                    LootSlot(i)
                elseif free > 0 then
                    free = free - 1
                    LootSlot(i)
                end
            end
        end
    end
end

CF:NewFeature("qol", {
    key = "fastLoot", label = "Faster auto loot", page = "loot",
    tip = "When auto loot is on, takes everything at once instead of one item after another. "
        .. "Your auto loot setting and its key still decide whether anything is looted.",
    events = {
        LOOT_READY = function(f, auto)
            -- The game can say this twice for one window.
            if f.looted and GetTime() - f.looted < 1 then return end
            if not AutoLooting(auto) or GetNumLootItems() == 0 then return end
            -- Fishing keeps its own count of a catch, and it's one item anyway.
            if IsFishingLoot and IsFishingLoot() then return end
            f.looted = GetTime()
            LootAll()
        end,
        LOOT_CLOSED = function(f) f.looted = nil end,
    },
    Disable = function(f) f.looted = nil end,
})

local function Opened(f, auto) f.auto, f.at = AutoLooting(auto), GetTime() end

CF:NewFeature("qol", {
    key = "bindLoot", label = "Bind on pickup items", page = "loot",
    tip = "Items that bind when you pick them up: auto loot can leave them for you to click, or you can take them without the question. "
        .. "Loot rolls are never touched.",
    options = {
        { key = "mode", label = "When looting", kind = "choice", default = "leave",
          choices = { { "leave", "Auto loot leaves them" }, { "take", "Take without asking" } } },
        { key = "group", label = "Take without asking in a group too", default = false,
          tip = "Otherwise the question still comes up in a group, so you don't take something others may want.",
          when = function(f) return f:Opt("mode") == "take" end },
    },
    events = {
        LOOT_READY = Opened,
        LOOT_OPENED = Opened,
        LOOT_CLOSED = function(f) f.auto, f.at = nil, nil end,
        LOOT_BIND_CONFIRM = function(f, slot)
            if not slot then return end
            if f:Opt("mode") == "take" then
                if (IsInGroup() and not f:Opt("group")) or not ConfirmLootSlot then return end
                ConfirmLootSlot(slot)
            else
                -- A question right after the window opened is auto loot's; a later one is your own click.
                local quest = select(7, GetLootSlotInfo(slot))
                if quest or not (f.auto and f.at and GetTime() - f.at < 1) then return end
            end
            Q.HidePopup("LOOT_BIND")
            f:After(0, function() Q.HidePopup("LOOT_BIND") end)   -- the game may only show it after telling us
        end,
    },
    Disable = function(f) f.auto, f.at = nil, nil end,
})

local DELETE_POPUPS = { DELETE_GOOD_ITEM = true, DELETE_GOOD_QUEST_ITEM = true }

local function PopupBox(which)
    local d = Q.FindPopup(which)
    if not d then return nil end
    return d.GetEditBox and d:GetEditBox() or d.editBox or d.EditBox
        or (d.GetName and d:GetName() and _G[d:GetName() .. "EditBox"])
end

CF:NewFeature("qol", {
    key = "typeDelete", label = "Type DELETE for me", page = "loot",
    tip = "Fills in the word when you destroy a good item. You still click the button yourself.",
    Enable = function(f)
        f:Hook(nil, "StaticPopup_Show", function(_, which)
            if not DELETE_POPUPS[which] then return end
            local box = PopupBox(which)
            if not (box and box.SetText) then return end
            box:SetText(DELETE_ITEM_CONFIRM_STRING or "DELETE")
            box:ClearFocus()   -- so a stray Enter doesn't destroy it
        end)
    end,
    Disable = function()
        for which in pairs(DELETE_POPUPS) do
            local box = PopupBox(which)
            if box and box.SetText then box:SetText("") end
        end
    end,
})

---------------------------------------------------------------------------
-- Lockboxes
---------------------------------------------------------------------------
-- Lockpicking needed, for tooltips that only say "Locked". Checked on the Forever item database.
local LOCKS = {
    [4632] = 1, [6354] = 1, [6712] = 1, [7209] = 1, [16882] = 1,
    [4633] = 25,
    [4634] = 70, [6355] = 70, [7869] = 70, [16883] = 70,
    [4636] = 125,
    [4637] = 175, [13875] = 175, [16884] = 175,
    [4638] = 225, [5758] = 225, [5759] = 225, [5760] = 225,
    [13918] = 250, [16885] = 250,
    [12033] = 275,
}
local LOCKPICKING = 633        -- skill line
local LOCKPICKING_SPELL = 1809 -- the passive with the skill's name

local function LockpickingName()
    return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(LOCKPICKING_SPELL) or "Lockpicking"
end

-- Your lockpicking skill; nil when you're no rogue or it can't be read.
local function LockpickingSkill()
    if select(2, UnitClass("player")) ~= "ROGUE" then return nil end
    local name = LockpickingName()
    for i = 1, GetNumSkillLines and GetNumSkillLines() or 0 do
        local n, header, _, rank, _, bonus = GetSkillLineInfo(i)
        if n == name and not header then return (rank or 0) + (bonus or 0) end
    end
    local info = C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID
        and C_TradeSkillUI.GetProfessionInfoBySkillLineID(LOCKPICKING)
    if info and (info.skillLevel or 0) > 0 then return info.skillLevel + (info.skillModifier or 0) end
end

-- The skill an item's lock needs, or nil when it isn't locked (any more).
local function LockNeeds(data)
    local id = CF.Plain(data and data.id)
    local lines = data and CF.Plain(data.lines)
    if not (id and lines) then return nil end
    local name, locked, need = LockpickingName(), false, nil
    for _, line in ipairs(lines) do
        local text = CF.Plain(line.leftText)
        if type(text) == "string" then
            if text == (LOCKED or "Locked") then locked = true end
            if text:find(name, 1, true) then need = need or tonumber(text:match("%((%d+)%)")) end
        end
    end
    return locked and (need or LOCKS[id]) or nil
end

local function LockTooltip(tip, data)
    local need = LockNeeds(data)
    if not (need and tip.AddLine) then return end
    local mine = LockpickingSkill()
    if not mine then return tip:AddLine("Lockpicking needed: " .. need, 0.7, 0.7, 0.7) end
    if mine >= need then
        tip:AddLine(("Lockpicking needed: %d. You can open it."):format(need), 0.4, 1, 0.4)
    else
        tip:AddLine(("Lockpicking needed: %d. You have %d."):format(need, mine), 1, 0.4, 0.4)
    end
end

local lockHooked
CF:NewFeature("qol", {
    key = "lockboxes", label = "Lockpicking skill on lockboxes", page = "loot",
    tip = "Shows the lockpicking a locked box needs on its tooltip. On a rogue it's green when you can open it and red when you can't yet.",
    Enable = function(f)
        if lockHooked or not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType) then return end
        lockHooked = true
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data)
            if f.active then CF.Try(f.key, LockTooltip, tip, data) end
        end)
    end,
})
