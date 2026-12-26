-- Loot & Bags: restocking, quest items, gear reminders and one currency's limit. The
-- food and drink bar, and the facts about food and potions, are in FoodBar.lua.
--
-- Saved per character: char.supplies.list = { { id = itemID } or { kind = "food" }, want = n }
-- Account-wide:        db.questItems[itemID] = { questID, title }, learned while you had the quest

local _, CF = ...
local L = CF.Loot
local W, Plain = CF.W, CF.Plain
local M = CF.modules.loot

local QUEST_ITEM, AMMO, WEAPON = 12, 6, 2                   -- item classes
local BOW, GUN, CROSSBOW, FISHING_POLE = 2, 3, 18, 20       -- weapon subclasses

local function Class(id) return select(6, C_Item.GetItemInfoInstant(id)) end
local function Name(id) return Plain((C_Item.GetItemInfo(id))) or Plain(C_Item.GetItemNameByID(id)) or "item " .. id end
local function Link(id) return Plain((select(2, C_Item.GetItemInfo(id)))) end
local function Level() return Plain(UnitLevel("player")) or 1 end
local function Worn(slot) return Plain(GetInventoryItemID("player", slot)) end

local function List(words)
    if #words < 2 then return words[1] or "" end
    return table.concat(words, ", ", 1, #words - 1) .. " and " .. words[#words]
end

-- "key" may be shown again only after `minutes`.
local shownAt = {}
local function Due(key, minutes)
    local now = GetTime()
    if shownAt[key] and now - shownAt[key] < minutes * 60 then return false end
    shownAt[key] = now
    return true
end

-- Events come in bursts: fn(f) once, a moment after the first.
local function Soon(f, key, seconds, fn)
    f.soon = f.soon or {}
    if f.soon[key] then return end
    f.soon[key] = true
    f:After(seconds, function() f.soon[key] = nil; fn(f) end)
end

---------------------------------------------------------------------------
-- Restocking: what you want to carry
---------------------------------------------------------------------------
-- Kinds count anything good enough for your level, so they needn't be changed as you go up.
local KINDS = {
    { "food", "Food" }, { "water", "Drinks" }, { "ammo", "Arrows or bullets" }, { "health", "Healing potions" },
    { "mana", "Mana potions" }, { "bandage", "Bandages" },
}
local KIND_NAME, KIND_WANT = {}, { ammo = 1000, health = 5, mana = 5 }
for _, k in ipairs(KINDS) do KIND_NAME[k[1]] = k[2] end

-- What a class's spells use up: { item, how many, from level, up to level }. Taken from the
-- client's spell reagents (1.60.1), every item checked in the Forever item database.
local REAGENTS = {
    PALADIN = { { 17033, 5, 30 }, { 21177, 100, 52 } },                                         -- Symbols of Divinity, of Kings
    ROGUE = { { 5140, 20, 22 }, { 5530, 20, 34 } },                                             -- Flash Powder, Blinding Powder
    PRIEST = { { 17028, 20, 48 }, { 17029, 20, 56 }, { 17056, 10, 34 } },                       -- Holy and Sacred Candle, Light Feather
    SHAMAN = { { 17030, 5, 30 }, { 17057, 10, 22 }, { 17058, 10, 28 } },                        -- Ankh, Shiny Fish Scales, Fish Oil
    MAGE = { { 17020, 20, 56 }, { 17031, 10, 20 }, { 17032, 10, 40 }, { 17056, 10, 12 } },      -- Arcane Powder, Runes, Light Feather
    WARLOCK = { { 5565, 1, 50 }, { 16583, 1, 60 } },                                            -- Infernal Stone, Demonic Figurine
    DRUID = { { 17034, 5, 20, 29 }, { 17035, 5, 30, 39 }, { 17036, 5, 40, 49 }, { 17037, 5, 50, 59 }, { 17038, 5, 60 },  -- Rebirth
        { 17021, 20, 50, 59 }, { 17026, 20, 60 } },                                             -- Wild Berries, Wild Thornroot
}
local NO_MANA = { WARRIOR = true, ROGUE = true }

local function Supplies()
    local s = M.char.supplies
    if not s then s = {}; M.char.supplies = s end
    s.list = s.list or {}
    return s.list
end

local function Find(list, id, kind)
    for i, e in ipairs(list) do if e.id == id and e.kind == kind then return i, e end end
end

local function Suggestions()
    local out, _, class = {}, UnitClass("player")
    local level = Level()
    for _, r in ipairs(REAGENTS[class] or {}) do
        if level >= r[3] and level <= (r[4] or 999) then out[#out + 1] = { id = r[1], want = r[2] } end
    end
    if class == "HUNTER" then out[#out + 1] = { kind = "ammo", want = KIND_WANT.ammo } end
    out[#out + 1] = { kind = "food", want = 20 }
    if not NO_MANA[class] then out[#out + 1] = { kind = "water", want = 20 } end
    return out
end

-- The ammo your ranged weapon takes (a subclass of ammo), or nil.
local function AmmoType()
    local id = Worn(18)
    if not id then return nil end
    local class, sub = select(6, C_Item.GetItemInfoInstant(id))
    if class ~= WEAPON then return nil end
    return (sub == BOW or sub == CROSSBOW) and 2 or sub == GUN and 3 or nil
end

local function IsAmmo(id, kind)
    local class, sub = select(6, C_Item.GetItemInfoInstant(id))
    return class == AMMO and sub == kind
end

-- Good enough: half of what the best of its kind for your level restores.
local function Fits(kind, id)
    local facts = L.FoodFacts(id)
    local amount = facts and facts[kind]
    if not amount then return false end
    if kind == "bandage" then return true end
    return facts.needs <= Level() and amount * 2 >= L.FoodBest(kind, Level())
end

-- How many you carry, or nil when that can't be told.
local function Have(e)
    if e.ids then
        local n = 0
        for _, id in ipairs(e.ids) do n = n + (Plain(C_Item.GetItemCount(id)) or 0) end
        return n
    end
    if e.id then return Plain(C_Item.GetItemCount(e.id)) end
    local ammo = e.kind == "ammo" and AmmoType()
    if e.kind == "ammo" and not ammo then return nil end
    local n = 0
    L.EachStack(function(info)
        local fits
        if ammo then fits = IsAmmo(info.itemID, ammo) else fits = Fits(e.kind, info.itemID) end
        if fits then n = n + (Plain(info.stackCount) or 1) end
    end)
    return n
end

local function Label(e) return e.kind and KIND_NAME[e.kind] or Name(e.id or e.ids[1]) end

-- What you're short of: { entry, missing }. With the option on, the raid kit counts too.
local function Short(f)
    local out, mine = {}, {}
    local function Check(e)
        local have = Have(e)
        if have and have < e.want then out[#out + 1] = { e = e, missing = e.want - have } end
    end
    for _, e in ipairs(Supplies()) do
        if e.id then mine[e.id] = true end
        Check(e)
    end
    local kit = CF.modules.consumes
    if f:Opt("kit") and kit and kit.running and kit.char and kit.char.kit then
        for _, k in ipairs(kit.char.kit.items or {}) do
            local listed = false
            for _, id in ipairs(k.ids or {}) do listed = listed or mine[id] end
            if not listed and k.ids and k.ids[1] and type(k.want) == "number" then Check({ ids = k.ids, want = k.want }) end
        end
    end
    return out
end

local function Say(msg) CF.Print(msg, "Restock") end

local function Remind(f)
    if InCombatLockdown() or not Due("restock", f:Opt("minutes")) then return end
    local short = Short(f)
    if #short == 0 then shownAt.restock = nil return end
    local names, full = {}, {}
    for i, s in ipairs(short) do
        if i <= 2 then names[i] = Label(s.e) end
        full[i] = s.missing .. " " .. Label(s.e)
    end
    if #short > 2 then names[#names + 1] = #short - 2 .. " more" end
    CF.Alerts.Show({ key = "loot.restock", text = "Restock: " .. List(names), color = { 1, 0.8, 0.3 }, seconds = 8,
        icon = "Interface\\Icons\\INV_Misc_Bag_10" })
    if f:Opt("chat") then Say("You're short of " .. List(full) .. ".") end
end

---------------------------------------------------------------------------
-- Restocking: buying what this vendor has of it
---------------------------------------------------------------------------
-- What the vendor asks for item number i. Things that cost anything but money are left alone.
local function Offer(i)
    local o, can, special = { index = i }, nil, nil
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local info = C_MerchantFrame.GetItemInfo(i)
        if not info then return nil end
        o.price, o.per, o.stock, can, special = info.price, info.stackCount, info.numAvailable, info.isPurchasable, info.hasExtendedCost
    elseif GetMerchantItemInfo then
        local _
        _, _, o.price, o.per, o.stock, can, _, special = GetMerchantItemInfo(i)
    end
    local link = GetMerchantItemLink and GetMerchantItemLink(i)
    o.id = Plain(GetMerchantItemID and GetMerchantItemID(i)) or link and tonumber(link:match("item:(%d+)"))
    if not (o.id and o.price and o.price > 0) or can == false or special then return nil end
    o.per = math.max(1, o.per or 1)
    if o.stock and o.stock < 0 then o.stock = nil end       -- -1: never runs out
    o.stack = select(8, C_Item.GetItemInfo(o.id))
    if not o.stack then return nil end                      -- still loading; the button is redrawn once it's there
    o.most = math.max(o.per, GetMerchantItemMaxStack and GetMerchantItemMaxStack(i) or o.per)
    return o
end

local function Offers()
    local out = {}
    for i = 1, GetMerchantNumItems and GetMerchantNumItems() or 0 do out[#out + 1] = Offer(i) end
    return out
end

-- How many of it still fit. `taken` slots are spoken for by other things on the list.
local function Room(o, taken)
    local family = C_Item.GetItemFamily and C_Item.GetItemFamily(o.id) or 0
    local free, room = 0, 0
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        local n, kind = C_Container.GetContainerNumFreeSlots(bag)
        kind = kind or 0
        if kind == 0 or (family > 0 and bit.band(family, kind) ~= 0) then free = free + (n or 0) end
    end
    L.EachStack(function(info)
        if info.itemID == o.id then room = room + math.max(0, o.stack - (info.stackCount or 1)) end
    end)
    return room, math.max(0, free - (taken or 0))
end

-- The best thing on offer for an entry.
local function Pick(e, offers)
    local best, value
    local ammo = e.kind == "ammo" and AmmoType()
    for _, o in ipairs(offers) do
        local v
        if e.id then
            v = o.id == e.id and 1
        elseif e.ids then
            for i, id in ipairs(e.ids) do if o.id == id then v = -i end end
        elseif not (C_PlayerInfo and C_PlayerInfo.CanUseItem and not C_PlayerInfo.CanUseItem(o.id)) then
            if ammo then
                local _, _, _, itemLevel, needs = C_Item.GetItemInfo(o.id)
                v = IsAmmo(o.id, ammo) and (needs or 0) <= Level() and (itemLevel or 0)
            elseif e.kind ~= "ammo" and Fits(e.kind, o.id) then
                local facts = L.FoodFacts(o.id)
                v = not facts.buff and facts[e.kind]
            end
        end
        if v and (not best or v > value) then best, value = o, v end
    end
    return best
end

-- { buy = { { o, n, cost } }, cost, poor = there's more, but not the money or the room }
-- short: what's missing, as Short() gives it.
local function Plan(short)
    local plan = { buy = {}, cost = 0 }
    local offers = Offers()
    if #offers == 0 then return plan end
    local money, taken, used = GetMoney(), 0, {}
    for _, s in ipairs(short) do
        local o = Pick(s.e, offers)
        if o and not used[o.index] then
            used[o.index] = true
            local want = math.ceil(s.missing / o.per)
            local partial, free = Room(o, taken)
            local lots = math.min(want, math.floor((partial + free * o.stack) / o.per), math.floor(money / o.price), o.stock or want)
            if lots < want then plan.poor = true end
            if lots > 0 then
                local n = lots * o.per
                taken = taken + math.max(0, math.ceil((n - partial) / o.stack))
                money = money - lots * o.price
                plan.cost = plan.cost + lots * o.price
                plan.buy[#plan.buy + 1] = { o = o, n = n, cost = lots * o.price }
            end
        end
    end
    return plan
end

local function SamePlan(a, b)
    if a.cost ~= b.cost or #a.buy ~= #b.buy then return false end
    for i, x in ipairs(a.buy) do
        local y = b.buy[i]
        if x.o.id ~= y.o.id or x.o.index ~= y.o.index or x.n ~= y.n or x.cost ~= y.cost then return false end
    end
    return true
end

local DrawBuy

-- f is the feature that buys: its purchase is f.job, f.says goes before the chat line, and f.Bought(f), if
-- it has one, is told at the end.
local function BuyDone(f, note)
    local job = f.job
    f.job = nil
    if not job then return end
    if job.asked then      -- what came in since tells what was paid
        local came = math.max(0, C_Item.GetItemCount(job.o.id) - job.before)
        job.got[job.o.id] = (job.got[job.o.id] or 0) + came
        job.paid = job.paid + math.ceil(came / job.o.per) * job.o.price
    end
    local words = {}
    for _, b in ipairs(job.plan.buy) do
        local n = job.got[b.o.id] or 0
        if n > 0 then words[#words + 1] = n .. " " .. (Link(b.o.id) or Name(b.o.id)) end
    end
    local said = #words > 0 and ("Bought %s for %s"):format(List(words), L.Money(job.paid)) or "Nothing was bought"
    CF.Print(said .. (note and ": " .. note or "") .. ".", f.says or "Restock")
    if f.Bought then f.Bought(f) elseif f.open then DrawBuy(f) end
end

-- One purchase at a time; the next one waits until the last is in your bags.
local function BuyStep(f)
    local job = f.job
    if not job then return end
    if job.asked then
        local came = C_Item.GetItemCount(job.o.id) - job.before
        if came < job.asked then
            job.waited = job.waited + 1
            if job.waited < 20 then return f:After(0.2, BuyStep) end
            return BuyDone(f, "the rest didn't arrive")
        end
        job.got[job.o.id] = (job.got[job.o.id] or 0) + came
        job.paid = job.paid + job.asked / job.o.per * job.o.price
        job.left, job.asked = job.left - job.asked, nil
    end
    if job.left <= 0 then
        job.at = job.at + 1
        local b = job.plan.buy[job.at]
        if not b then return BuyDone(f) end
        job.o, job.left = b.o, b.n
    end
    local o = job.o
    local now = Offer(o.index)
    if not now or now.id ~= o.id or now.price ~= o.price or now.per ~= o.per then return BuyDone(f, "the vendor's offer changed") end
    local n = math.min(job.left, math.max(1, math.floor(o.most / o.per)) * o.per, math.max(1, math.floor(o.stack / o.per)) * o.per)
    if now.stock and now.stock * o.per < n then return BuyDone(f, "the vendor ran out") end
    if GetMoney() < n / o.per * o.price then return BuyDone(f, "not enough money") end
    local partial, free = Room(o)
    if partial + free * o.stack < n then return BuyDone(f, "your bags are full") end
    job.before, job.asked, job.waited = C_Item.GetItemCount(o.id), n, 0
    if n == o.per then BuyMerchantItem(o.index) else BuyMerchantItem(o.index, n) end
    f:After(0.2, BuyStep)
end

-- The same buying for other modules, with everything above it: whole lots, bag space, money, one
-- purchase after another, and a line in chat about what came of it.
--   Plan(list)     list = { { e = { id = itemID }, missing = n } }: { buy = { { o, n, cost } }, cost, poor }
--   Same(a, b)     do two plans buy the same for the same price
--   Buy(f, plan)   for feature f, at the vendor that's open; Stop(f, why) when it closes
--   Busy()         is anything of ours being bought
local V = { Plan = Plan, Same = SamePlan, Stop = BuyDone }
L.Vendor = V
function V.Busy()
    for _, who in ipairs({ { "loot", "restock" }, { "qol", "bulkBuy" }, { "crafts", "vendorBuy" } }) do
        local f = CF:Feature(who[1], who[2])
        if f and f.job then return true end
    end
    return false
end
function V.Buy(f, plan)
    f.job = { plan = plan, at = 0, left = 0, got = {}, paid = 0 }
    BuyStep(f)
end

local function BuyClick(f)
    if not (f.active and f.open) or f.job or InCombatLockdown() then return end
    if V.Busy() then return Say("Something else is still being bought, one moment.") end
    local plan = Plan(Short(f))
    if not f.plan or not SamePlan(plan, f.plan) then      -- never pay anything but the price on the button
        DrawBuy(f)
        return Say("What you need or what it costs has changed. Look at the button again.")
    end
    if #plan.buy == 0 then return end
    f.button:Hide()
    V.Buy(f, plan)
end

local function BuyButton(f)
    if f.button then return f.button end
    local b = W.Button(UIParent, "", 200, 24, function() BuyClick(f) end)
    f.button = b
    b:SetFrameStrata("HIGH")
    b:SetClampedToScreen(true)
    b:HookScript("OnEnter", function(self)
        if not f.plan then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("One click buys", 1, 1, 1)
        for _, x in ipairs(f.plan.buy) do
            GameTooltip:AddDoubleLine(x.n .. " " .. Name(x.o.id), L.Money(x.cost), 0.9, 0.9, 0.9, 1, 1, 1)
        end
        if f.plan.poor then
            GameTooltip:AddLine("That's not all of it: money, bag space or the vendor's stock stops you there.", 1, 0.7, 0.3, true)
        end
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave", GameTooltip_Hide)
    W.ApplySkin()
    return b
end

function DrawBuy(f)
    if f.job then return end
    f.plan = f.open and f:Opt("buy") and Plan(Short(f)) or nil
    if not f.plan or #f.plan.buy == 0 then
        f.plan = nil
        if f.button then f.button:Hide() end
        return
    end
    local b = BuyButton(f)
    b.text:SetText("Buy what's missing: " .. L.Money(f.plan.cost))
    b:SetWidth(math.max(180, b.text:GetStringWidth() + 24))
    b:ClearAllPoints()
    if MerchantFrame then b:SetPoint("BOTTOMRIGHT", MerchantFrame, "TOPRIGHT", 0, 4) else b:SetPoint("TOP", 0, -80) end
    b:Show()
end
local function BuySoon(f) if f.open then Soon(f, "buy", 0.3, DrawBuy) end end

---------------------------------------------------------------------------
-- Restocking: the window with the list
---------------------------------------------------------------------------
local restock, editor

local function Changed()
    if editor and editor:IsShown() then editor:Refresh() end
    if restock.active then BuySoon(restock) end
end

local function AddSupply(id, kind, want)
    local list = Supplies()
    local i = Find(list, id, kind)
    if not i then
        local stack = id and select(8, C_Item.GetItemInfo(id)) or 20
        list[#list + 1] = { id = id, kind = kind, want = want or KIND_WANT[kind] or math.max(1, math.min(20, stack)) }
        i = #list
    end
    if editor then editor.picked = i end
    Changed()
end

-- A small movable window that closes with Escape.
local function Window(name, title, width, height)
    local w = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    w:SetSize(width, height)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, name)
    local t = W.Text(w, 14, 1, 1, 1)
    t:SetPoint("TOPLEFT", 14, -12)
    t:SetText(title)
    W.Button(w, "x", 22, 20, function() w:Hide() end):SetPoint("TOPRIGHT", -8, -8)
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 14, 12, "BOTTOM", 14)
    return w
end

local function MakeEditor()
    local w = Window("ConvrgeForeverSupplies", "What to keep in stock", 440, 470)
    local cols = { { 220, "LEFT", flex = true }, { 70, "RIGHT" }, { 70, "RIGHT" } }
    local function Full(frame, y)
        frame:SetPoint("TOPLEFT", 14, y)
        frame:SetPoint("TOPRIGHT", -14, y)
        return frame
    end
    Full(W.ListHeader(w, cols, { "This character", "You have", "You want" }), -38)
    w.list = Full(W.List(w, cols, 20, 8), -58)

    local edit = Full(CreateFrame("Frame", nil, w), -226)
    edit:SetHeight(24)
    w.edit = edit
    local label = W.Text(edit, 12)
    label:SetPoint("LEFT")
    label:SetText("How many you want")
    w.want = W.EditBox(edit, 70, "", function(text)
        local e, n = Supplies()[w.picked or 0], tonumber(text)
        if w.filling or not e or not n or n < 1 or n > 9999 then return end
        e.want = math.floor(n)
        w:RefreshList()
        if restock.active then BuySoon(restock) end
    end)
    w.want:SetNumeric(true)
    w.want:SetPoint("LEFT", label, "RIGHT", 10, 0)
    W.Button(edit, "Remove", 80, 22, function()
        if w.picked then table.remove(Supplies(), w.picked); w.picked = nil; Changed() end
    end):SetPoint("RIGHT")

    Full(W.ListHeader(w, cols, { "Add", "", "" }), -262)
    w.more = Full(W.List(w, cols, 20, 7), -282)
    w.hint:SetText("Drop an item on this window, or Shift-click one, to add it. Food, drinks, potions and ammo count anything "
        .. "good enough for your level.")

    function w:RefreshList()
        local rows = {}
        for i, e in ipairs(Supplies()) do
            local have = Have(e)
            rows[i] = { cols = { e.id and W.ItemName(e.id) or KIND_NAME[e.kind], have or "?", e.want }, mark = i == self.picked,
                itemID = e.id, onClick = function() self.picked = i; self:Refresh() end }
        end
        self.list:SetData(rows, "Nothing yet. Add something below.")
    end
    function w:Refresh()
        local list = Supplies()
        if not list[self.picked or 0] then self.picked = list[1] and 1 or nil end
        self:RefreshList()
        local e = list[self.picked or 0]
        self.edit:SetShown(e and true or false)
        if e and not self.want:HasFocus() then
            self.filling = true
            self.want:SetText(tostring(e.want))
            self.filling = false
        end
        local rows, seen = {}, {}
        local function Row(x, note)
            local key = x.id or x.kind
            if seen[key] or Find(list, x.id, x.kind) then return end
            seen[key] = true
            rows[#rows + 1] = { cols = { x.id and W.ItemName(x.id) or KIND_NAME[x.kind], "", W.C(W.GREY, note) }, itemID = x.id,
                onClick = function() AddSupply(x.id, x.kind, x.want) end }
        end
        for _, x in ipairs(Suggestions()) do Row(x, "suggested") end
        for _, k in ipairs(KINDS) do Row({ kind = k[1] }, "add") end
        self.more:SetData(rows, "Everything we'd suggest is on your list.")
    end

    local function Drop()
        local kind, id = GetCursorInfo()
        if Plain(kind) ~= "item" or type(Plain(id)) ~= "number" then return end
        ClearCursor()
        AddSupply(id)
    end
    w:SetScript("OnReceiveDrag", Drop)
    w:SetScript("OnMouseUp", function() if CursorHasItem() then Drop() end end)
    w:SetScript("OnShow", function(self) self:Refresh() end)
    w:SetScript("OnHide", function(self) self.want:ClearFocus() end)
    return w
end

local function OpenEditor()
    if not restock.active then return end
    editor = editor or MakeEditor()
    if editor:IsShown() then editor:Refresh() else editor:Show() end
    W.ApplySkin()
end

local function Arrive(f)
    if f:Opt("city") and Plain(IsResting()) then Soon(f, "city", 3, function() if Plain(IsResting()) then Remind(f) end end) end
end

restock = CF:NewFeature("loot", {
    key = "restock", label = "Restock reminder", page = "reminders",
    tip = "Keep a list of what this character should carry: reagents, ammo, food, drinks, potions. You're told when you run short, "
        .. "and a vendor who sells it gets a button with the price on it.",
    options = {
        { key = "edit", label = "Change the list", kind = "button", click = OpenEditor },
        { key = "city", label = "Remind me in cities and inns", default = true },
        { key = "vendor", label = "Remind me at a vendor", default = true },
        { key = "chat", label = "Say in chat what's missing", default = true },
        { key = "buy", label = "Show \"Buy what's missing\" at vendors", default = true,
          tip = "One click buys what's on your list and only what the button's price covers. Nothing is bought by itself." },
        { key = "kit", label = "Count my raid kit too", default = false, tip = "Adds what your kit under Consumables is missing." },
        { key = "minutes", label = "Minutes between reminders", kind = "stepper", min = 1, max = 120, step = 1, big = 10, default = 20 },
    },
    events = {
        PLAYER_UPDATE_RESTING = Arrive,
        PLAYER_ENTERING_WORLD = Arrive,
        MERCHANT_SHOW = function(f)
            f.open = true
            BuySoon(f)
            if f:Opt("vendor") then Soon(f, "vendor", 0.5, function() if f.open then Remind(f) end end) end
        end,
        MERCHANT_UPDATE = BuySoon,
        PLAYER_MONEY = BuySoon,
        GET_ITEM_INFO_RECEIVED = BuySoon,
        BAG_UPDATE_DELAYED = function(f)
            BuySoon(f)
            if editor and editor:IsShown() then Soon(f, "list", 0.3, function() editor:RefreshList() end) end
        end,
        MERCHANT_CLOSED = function(f)
            f.open = nil
            BuyDone(f, "the vendor closed")
            DrawBuy(f)
        end,
    },
    Enable = function(f)
        f.soon, f.job = nil, nil
        f.open = MerchantFrame and MerchantFrame:IsShown() or nil
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if not (editor and editor:IsShown()) or type(link) ~= "string" or not IsShiftKeyDown() then return end
            local id = tonumber(link:match("|Hitem:(%d+)"))
            if id then AddSupply(id) end
        end)
        BuySoon(f)
    end,
    Changed = function(f) DrawBuy(f) end,
    Disable = function(f)
        f.open, f.job, f.plan = nil, nil, nil
        if f.button then f.button:Hide() end
        if editor then editor:Hide() end
    end,
})

---------------------------------------------------------------------------
-- Quest items
---------------------------------------------------------------------------
local log           -- what the quest log asks for; nil = read again

-- "Wolf Paw: 3/8" or "3/8 Wolf Paw" -> "wolf paw"
local function Asked(text)
    local name = text:match("^%s*(.-)%s*[:：]%s*%d+%s*/%s*%d+") or text:match("^%s*%d+%s*/%s*%d+%s+(.-)%s*$") or text
    return name:lower()
end

-- { byName[item name] = { { title, quest, have, need } }, on[questID] = title, texts = { { text, title } }, whole }
local function ReadLog()
    if log then return log end
    local q = C_QuestLog
    local out = { byName = {}, on = {}, texts = {}, whole = true }
    local shown, quests = q.GetNumQuestLogEntries()
    shown, quests = Plain(shown), Plain(quests)
    if not shown then out.whole = false end
    local found = 0
    for i = 1, shown or 0 do
        local info = q.GetInfo(i)
        if info and not Plain(info.isHeader) then
            local quest, title = Plain(info.questID), Plain(info.title)
            if not (quest and title) then
                out.whole = false
            else
                found = found + 1
                out.on[quest] = title
                for _, o in ipairs(q.GetQuestObjectives and q.GetQuestObjectives(quest) or {}) do
                    local text = Plain(o.text)
                    if type(text) ~= "string" then
                        out.whole = false
                    elseif Plain(o.type) == "item" then
                        local name = Asked(text)
                        out.byName[name] = out.byName[name] or {}
                        table.insert(out.byName[name], { title = title, quest = quest, have = Plain(o.numFulfilled), need = Plain(o.numRequired) })
                    end
                end
                local story, short
                if GetQuestLogQuestText then story, short = GetQuestLogQuestText(i) end
                for _, text in pairs({ a = Plain(story), b = Plain(short) }) do
                    if type(text) == "string" then out.texts[#out.texts + 1] = { text = text:lower(), quest = quest, title = title } end
                end
                local tool = GetQuestLogSpecialItemInfo and Plain((GetQuestLogSpecialItemInfo(i)))
                tool = type(tool) == "string" and tool:match("item:(%d+)")
                if tool then out.texts[#out.texts + 1] = { id = tonumber(tool), quest = quest, title = title } end
            end
        end
    end
    if quests and found < quests then out.whole = false end     -- some are under a closed heading
    log = out
    return out
end

local function Learned()
    M.db.questItems = M.db.questItems or {}
    return M.db.questItems
end

local turnIns
local function ForTurnIn(id)
    if not turnIns then
        turnIns = {}
        for _, e in ipairs(CF.TURNIN and CF.TURNIN.TURNINS or {}) do
            for _, item in ipairs(e.items) do turnIns[item[1]] = e.name end
        end
    end
    return turnIns[id]
end

local function Done(quest) return C_QuestLog.IsQuestFlaggedCompleted and Plain(C_QuestLog.IsQuestFlaggedCompleted(quest)) end
local function Title(quest) return C_QuestLog.GetTitleForQuestID and Plain(C_QuestLog.GetTitleForQuestID(quest)) end

-- The quest in your log a quest item belongs to: title, questID.
local function UsedBy(id, name)
    local now = ReadLog()
    name = name:lower()
    local asked = now.byName[name]
    if asked then return asked[1].title, asked[1].quest end
    local known = Learned()[id]
    if known and now.on[known[1]] then return now.on[known[1]], known[1] end
    for _, t in ipairs(now.texts) do
        if t.id == id or (t.text and t.text:find(name, 1, true)) then return t.title, t.quest end
    end
end

-- Quest items in the bags that nothing in the log seems to want: { id, bag, slot, count, note }
local function Leftovers()
    local out, byID = {}, {}
    L.EachStack(function(info, bag, slot)
        local id = info.itemID
        if Class(id) ~= QUEST_ITEM then return end
        if byID[id] then byID[id].count = byID[id].count + (info.stackCount or 1) return end
        local name = Plain((C_Item.GetItemInfo(id)))
        if not name or UsedBy(id, name) or ForTurnIn(id) then return end
        if CF.Protect.Why(id, bag, slot, { quest = true }) then return end      -- a key, a tool, or you keep it
        local q = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
        local starts = q and Plain(q.questID)
        if starts and not Done(starts) then return end                          -- it still has a quest to give
        local known = Learned()[id]
        local quest = starts or known and known[1]
        local title = quest and Title(quest) or known and known[2]
        local note = "quest not known"
        if title then note = title .. (Done(quest) and ", done" or "") end
        local e = { id = id, bag = bag, slot = slot, count = info.stackCount or 1, note = note }
        byID[id] = e
        out[#out + 1] = e
    end)
    return out
end

local leftWindow

local function RowClick(e)
    if IsShiftKeyDown() then
        local link = Link(e.id)
        if not link then return end
        if HandleModifiedItemClick and HandleModifiedItemClick(link) then return end
        CF.Print("Open the chat line first, then Shift-click.", "Quest items")
    elseif not InCombatLockdown() and not CursorHasItem() and L.Still(e.bag, e.slot, e.id) then
        C_Container.PickupContainerItem(e.bag, e.slot)
    end
end

local function DrawLeftovers()
    local rows = {}
    for i, e in ipairs(Leftovers()) do
        rows[i] = { cols = { W.ItemName(e.id), e.count, e.note }, itemID = e.id, onClick = function() RowClick(e) end }
    end
    leftWindow.list:SetData(rows, "Nothing looks left over.")
    leftWindow.hint:SetText((ReadLog().whole and "" or W.C(W.YELLOW, "Some of your quests couldn't be read, so this may list too much. "))
        .. "These may be left over: no quest in your log mentions them. A few start a quest, open something or are needed later, so look "
        .. "before you throw one away. Click picks one up, Shift-click links it.")
end

local questItems
local function OpenLeftovers()
    if not questItems.active then return end
    if not leftWindow then
        leftWindow = Window("ConvrgeForeverLeftovers", "Quest items that may be left over", 460, 380)
        local cols = { { 190, "LEFT", flex = true }, { 40, "RIGHT" }, { 170, "LEFT" } }
        local head = W.ListHeader(leftWindow, cols, { "Item", "", "Quest" })
        head:SetPoint("TOPLEFT", 14, -38)
        head:SetPoint("TOPRIGHT", -14, -38)
        leftWindow.list = W.List(leftWindow, cols, 20, 11)
        leftWindow.list:SetPoint("TOPLEFT", 14, -58)
        leftWindow.list:SetPoint("BOTTOMRIGHT", -14, 74)
        leftWindow:SetScript("OnShow", DrawLeftovers)
    end
    if leftWindow:IsShown() then DrawLeftovers() else leftWindow:Show() end
    W.ApplySkin()
end

-- Remembers which quest an item belongs to while you're on it.
local function Learn()
    local known = Learned()
    L.EachStack(function(info)
        local id = info.itemID
        if Class(id) ~= QUEST_ITEM then return end
        local name = Plain((C_Item.GetItemInfo(id)))
        if not name then return end
        local title, quest = UsedBy(id, name)
        if quest then known[id] = { quest, title } end
    end)
end

local function BagQuestItems()
    local t = {}
    L.EachStack(function(info) if Class(info.itemID) == QUEST_ITEM then t[info.itemID] = true end end)
    return t
end

local function QuestTooltip(f, tip, data)
    local id = Plain(data and data.id)
    if type(id) ~= "number" or not tip.AddLine then return end
    local name = Plain((C_Item.GetItemInfo(id)))
    if not name then return end
    local asked = ReadLog().byName[name:lower()]
    if asked then
        for _, a in ipairs(asked) do
            local count = a.need and a.need > 0 and a.have and (" (%d of %d)"):format(a.have, a.need) or ""
            local done = a.need and a.have and a.have >= a.need
            tip:AddLine("Wanted for " .. a.title .. count, done and 0.4 or 1, done and 0.9 or 0.82, done and 0.4 or 0)
        end
        return
    end
    if Class(id) ~= QUEST_ITEM then return end
    local title = UsedBy(id, name)
    if title then return tip:AddLine("Belongs to " .. title, 1, 0.82, 0) end
    if not f:Opt("left") then return end
    for _, e in ipairs(Leftovers()) do
        if e.id == id then
            tip:AddLine("May be left over: no quest in your log mentions it.", 0.7, 0.7, 0.7)
            if e.note ~= "quest not known" then tip:AddLine("From " .. e.note, 0.7, 0.7, 0.7) end
        end
    end
end

local tipHooked
questItems = CF:NewFeature("loot", {
    key = "questItems", label = "Quest item info", page = "reminders",
    tip = "Item tooltips say which quest wants the item and how far along you are. A small window lists quest items that may be left over. "
        .. "Nothing is ever thrown away here.",
    options = {
        { key = "show", label = "Show what may be left over", kind = "button", width = 210, click = OpenLeftovers },
        { key = "left", label = "Say on tooltips when an item may be left over", default = true },
    },
    events = {
        QUEST_LOG_UPDATE = function(f)
            log = nil
            Soon(f, "learn", 2, Learn)
        end,
        -- What lands in your bags as you take a quest is part of it.
        QUEST_ACCEPTED = function(f, a, b)
            log = nil
            local quest = Plain(b) or Plain(a)
            if type(quest) ~= "number" then return end
            local before = f.had or BagQuestItems()
            f:After(2, function()
                local title = ReadLog().on[quest]
                if not title then return end
                for id in pairs(BagQuestItems()) do
                    if not before[id] and not Learned()[id] then Learned()[id] = { quest, title } end
                end
            end)
        end,
        BAG_UPDATE_DELAYED = function(f)
            Soon(f, "had", 3, function() f.had = BagQuestItems() end)
            if leftWindow and leftWindow:IsShown() then Soon(f, "window", 0.3, function() if leftWindow:IsShown() then DrawLeftovers() end end) end
        end,
    },
    Enable = function(f)
        log, f.soon, f.had = nil, nil, nil
        Soon(f, "learn", 3, Learn)
        Soon(f, "had", 3, function() f.had = BagQuestItems() end)
        if tipHooked or not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType) then return end
        tipHooked = true
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data)
            if f.active then CF.Try(f.key, QuestTooltip, f, tip, data) end
        end)
    end,
    Disable = function() if leftWindow then leftWindow:Hide() end end,
})

---------------------------------------------------------------------------
-- Gear reminders
---------------------------------------------------------------------------
-- The trinkets that make the undead drop Scourgestones for you: Argent Dawn Commission, Seal
-- of the Dawn, Rune of the Dawn. (The Mark of the Champion doesn't on this client.)
local DAWN = { 12846, 13209, 19812 }
local DAWN_MAPS = { [1422] = true, [1423] = true }                          -- Western and Eastern Plaguelands
local DAWN_INSTANCES = { [289] = true, [329] = true, [533] = true, [2921] = true }  -- Scholomance, Stratholme, Naxxramas
local SLOTS = { "head", "neck", "shoulders", "shirt", "chest", "belt", "legs", "boots", "bracers", "gloves", "ring", "ring", "trinket",
    "trinket", "cloak", "main hand", "off hand", "ranged weapon" }

local function WornDawn()
    for slot = 13, 14 do
        local worn = Worn(slot)
        for _, id in ipairs(DAWN) do if worn == id then return id end end
    end
end

local function OwnedDawn()
    for _, id in ipairs(DAWN) do if (Plain(C_Item.GetItemCount(id)) or 0) > 0 then return id end end
end

-- Each returns a text and maybe an icon's item when something's wrong.
local CHECKS = {
    { key = "pole", label = "Fishing pole still in hand", tip = "As you enter a dungeon, raid or battleground, or after a fight.",
        when = { arrive = true, fight = true }, fn = function(why)
            local id = Worn(16)
            if not id or select(7, C_Item.GetItemInfoInstant(id)) ~= FISHING_POLE or Class(id) ~= WEAPON then return end
            if why == "arrive" and not Plain((IsInInstance())) then return end
            return "You're still holding your fishing pole", id
        end },
    { key = "weapon", label = "Nothing in your main hand", when = { arrive = true, fight = true, gear = true }, fn = function()
        if not Worn(16) and Level() >= 5 then return "Your main hand is empty" end
    end },
    { key = "ammo", label = "Hunter: low on ammo", when = { arrive = true, fight = true, gear = true }, fn = function(_, f)
        local _, class = UnitClass("player")
        if class ~= "HUNTER" then return end
        if C_PaperDollInfo and C_PaperDollInfo.AmmoNeeded and Plain(C_PaperDollInfo.AmmoNeeded()) == false then return end
        local n = Have({ kind = "ammo" })
        if not n or n >= f:Opt("ammoBelow") then return end
        return n == 0 and "You're out of ammo" or ("Only %d shots left"):format(n), Worn(18)
    end },
    { key = "broken", label = "A broken piece of gear", tip = "Leaves this to Everyday's low durability warning while that's on.",
        when = { arrive = true, fight = true }, fn = function()
            local durability = CF:Feature("qol", "durability")
            if durability and durability.active then return end
            for slot, name in ipairs(SLOTS) do
                local now, full = GetInventoryItemDurability(slot)
                if Plain(now) == 0 and Plain(full) then return ("Broken: %s"):format(name), Worn(slot) end
            end
        end },
    { key = "dawnMissing", label = "Argent Dawn trinket not on", tip = "In the Plaguelands, Scholomance, Stratholme and Naxxramas, when you have one in your bags.",
        when = { arrive = true, gear = true }, fn = function(_, _, place)
            if not place.dawn or WornDawn() then return end
            local id = OwnedDawn()
            if id then return "Put on your " .. Name(id), id end
        end },
    { key = "dawnWorn", label = "Argent Dawn trinket still on in another raid", when = { arrive = true, gear = true }, fn = function(_, _, place)
        local id = not place.dawn and place.raid and WornDawn()
        if id then return "Still wearing your " .. Name(id), id end
    end },
}

local function Place()
    local inside, kind = IsInInstance()
    if Plain(inside) then
        return { dawn = DAWN_INSTANCES[Plain((select(8, GetInstanceInfo()))) or 0], raid = Plain(kind) == "raid" }
    end
    local map = Plain(C_Map.GetBestMapForUnit("player"))
    for _ = 1, 4 do         -- caves and towns have maps of their own
        if not map then break end
        if DAWN_MAPS[map] then return { dawn = true } end
        local info = C_Map.GetMapInfo(map)
        map = info and Plain(info.parentMapID)
    end
    return {}
end

local function CheckGear(f, why)
    if InCombatLockdown() or Plain(UnitIsDeadOrGhost("player")) then return end
    local place = Place()
    for _, c in ipairs(CHECKS) do
        if c.when[why] and f:Opt(c.key) then
            local text, id = c.fn(why, f, place)
            local key = "gear." .. c.key
            if text and Due(key, f:Opt("minutes")) then
                CF.Alerts.Show({ key = "loot." .. key, text = text, icon = id and Plain(C_Item.GetItemIconByID(id)) or nil,
                    color = { 1, 0.6, 0.3 }, seconds = 6 })
            end
        end
    end
end

local gearOptions = {}
for _, c in ipairs(CHECKS) do
    gearOptions[#gearOptions + 1] = { key = c.key, label = c.label, tip = c.tip, default = true }
    if c.key == "ammo" then
        gearOptions[#gearOptions + 1] = { key = "ammoBelow", label = "Ammo: warn below", kind = "stepper", min = 1, max = 2000, step = 50,
            big = 200, default = 200, when = function(f) return f:Opt("ammo") end }
    end
end
gearOptions[#gearOptions + 1] = { key = "minutes", label = "Minutes before saying it again", kind = "stepper", min = 1, max = 60, step = 1,
    big = 10, default = 10 }

local function Arrived(f) Soon(f, "arrive", 4, function() CheckGear(f, "arrive") end) end

CF:NewFeature("loot", {
    key = "gearCheck", label = "Gear reminders", page = "reminders",
    tip = "Tells you when something is wrong with what you're wearing. Never during a fight.",
    options = gearOptions,
    events = {
        PLAYER_ENTERING_WORLD = Arrived,
        ZONE_CHANGED_NEW_AREA = Arrived,
        PLAYER_REGEN_ENABLED = function(f) Soon(f, "fight", 2, function() CheckGear(f, "fight") end) end,
        -- Long enough for a swap to finish.
        PLAYER_EQUIPMENT_CHANGED = function(f) Soon(f, "gear", 6, function() CheckGear(f, "gear") end) end,
    },
    Enable = function(f) f.soon = nil; Arrived(f) end,
    Disable = function() for _, c in ipairs(CHECKS) do CF.Alerts.Hide("loot.gear." .. c.key) end end,
})

---------------------------------------------------------------------------
-- Tarnished Undermine Real: a currency with a limit
---------------------------------------------------------------------------
-- Currency 3469 in the client's own table: 165 at most, no weekly limit, no end date. Both
-- numbers are asked of the client, so a changed limit is followed.
local REAL = 3469

local function CheckReal(f)
    if InCombatLockdown() then return end
    local info = C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(REAL)
    local have, most = Plain(info and info.quantity), Plain(info and info.maxQuantity)
    if not have or not most or most <= 0 or most - have > f:Opt("left") then return end
    if not Due("real." .. have, f:Opt("minutes")) then return end
    local name = Plain(info.name) or "Tarnished Undermine Real"
    CF.Alerts.Show({ key = "loot.real", icon = Plain(info.iconFileID), color = { 1, 0.8, 0.3 }, seconds = 7,
        text = have >= most and name .. " is full" or ("%s: %d of %d"):format(name, have, most) })
end
local function RealSoon(f) Soon(f, "real", 3, CheckReal) end

CF:NewFeature("loot", {
    key = "realLimit", label = "Tarnished Undermine Real close to its limit", page = "reminders",
    tip = "This currency has a limit per character. You're told when you get close, so you can spend some first.",
    options = {
        { key = "left", label = "Tell me with this many to go", kind = "stepper", min = 0, max = 100, step = 1, big = 10, default = 15 },
        { key = "minutes", label = "Minutes before saying it again", kind = "stepper", min = 5, max = 240, step = 5, big = 30, default = 60 },
    },
    events = {
        PLAYER_ENTERING_WORLD = RealSoon,
        PLAYER_REGEN_ENABLED = RealSoon,
        CURRENCY_DISPLAY_UPDATE = function(f, id) if id == nil or Plain(id) == REAL then RealSoon(f) end end,
    },
    Enable = function(f) f.soon = nil; RealSoon(f) end,
    Disable = function() CF.Alerts.Hide("loot.real") end,
})
