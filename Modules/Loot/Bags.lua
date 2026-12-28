-- Loot & Bags: free slots, the cheapest items, making room and the keep list.
--
-- For the other files here:
--   L.Stack(bag, slot)       { bag, slot, id, n, quality, bound, noValue, loot, icon, link }, or nil when
--                            the slot is empty or locked, or anything about it can't be read
--   L.Refundable(bag, slot)  the vendor who sold it would still take it back
--   L.Room()                 free slots, all slots: in bags that take anything
--   L.Worth(s)               what the stack is worth: the best price, the vendor's, the auction one;
--                            nil while the game is still loading the item
--   L.Name(id, link)         colored name or link, for chat and windows
--   L.ItemWindow(key, def)   a window with a list of items to drop things on:
--                            def = { title, hint, items = fn returning { [itemID] = true }, add = fn(id), remove = fn(id) }
--                            :Open(), :Refresh()
--   L.DockRow(frame)         puts the bag space row under a frame (our bag window) while it's on; nil: back to its
--                            own place
--
-- Destroying: one stack per click of the player's own mouse, straight from our button
-- (the game wants a real click for DeleteCursorItem), and everything is checked again in
-- that same click: Unfit(), L.Still() and what the cursor really holds.

local _, CF = ...
local L = CF.Loot
local M = CF.modules.loot
local W, D, Plain = CF.W, CF.Display, CF.Plain

local CONSUMABLE, WEAPON, ARMOR = 0, 2, 4
local POTION, FOOD = 1, 5
local OUTLEVELLED = 20          -- levels below you: a better kind has been around for a while
local QUALITY = { [0] = "Poor", "Common", "Uncommon", "Rare" }

local function Say(msg) CF.Print(msg, "Loot & Bags") end
local function Now() return GetTime() end

---------------------------------------------------------------------------
-- Reading the bags
---------------------------------------------------------------------------
function L.Stack(bag, slot)
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if not info then return nil end
    local s = { bag = bag, slot = slot, id = Plain(info.itemID), n = Plain(info.stackCount or 1), quality = Plain(info.quality),
        icon = Plain(info.iconFileID), link = Plain(info.hyperlink) }
    if type(s.id) ~= "number" or type(s.n) ~= "number" or type(s.quality) ~= "number" then return nil end
    for _, k in ipairs({ "isLocked", "isBound", "hasNoValue", "hasLoot" }) do
        if CF.IsSecret(info[k]) then return nil end
    end
    if info.isLocked then return nil end
    s.bound, s.noValue, s.loot = info.isBound and true or false, info.hasNoValue and true or false, info.hasLoot and true or false
    return s
end

function L.Refundable(bag, slot)
    if not C_Container.GetContainerItemPurchaseInfo then return false end
    local info = C_Container.GetContainerItemPurchaseInfo(bag, slot, false)
    local left = info and info.refundSeconds
    if CF.IsSecret(left) then return true end
    return left and left > 0 or false
end

function L.Room()
    local free, all = 0, 0
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        local n, family = C_Container.GetContainerNumFreeSlots(bag)
        if (family or 0) == 0 then
            local size = C_Container.GetContainerNumSlots(bag) or 0
            if size > 0 then free, all = free + (n or 0), all + size end
        end
    end
    return free, all
end
-- Not while the bags are still loading, when there are no slots at all.
local function Full()
    local free, all = L.Room()
    return all > 0 and free == 0
end

function L.Worth(s)
    local vendor = s.noValue and 0 or CF.Items.Vendor(s.id)
    if not vendor then return nil end
    local market = not s.bound and CF.Items.Price(s.id) or nil
    return math.max(vendor, market or 0) * s.n, vendor * s.n, market and market * s.n
end

function L.Name(id, link)
    if type(link) == "string" and link ~= "" then return link end
    local real = select(2, C_Item.GetItemInfo(id))
    return Plain(real) or W.ItemName(id)
end
local function Many(s) return L.Name(s.id, s.link) .. (s.n > 1 and " x" .. s.n or "") end

-- Food and potions far below your level.
local function Outlevelled(id)
    local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
    if class ~= CONSUMABLE or (sub ~= POTION and sub ~= FOOD) then return false end
    local need = select(5, C_Item.GetItemInfo(id))
    local level = Plain(UnitLevel("player"))
    return type(need) == "number" and need > 0 and type(level) == "number" and level - need >= OUTLEVELLED
end

local function Ignored()
    M.db.bagIgnore = M.db.bagIgnore or {}
    return M.db.bagIgnore
end

-- Why a stack must not be offered at all, whatever the options say.
local function OffLimits(s)
    if s.loot then return "something is inside" end
    if Ignored()[s.id] then return "you told us to leave it out" end
    for _, kind in ipairs({ "bank", "mail" }) do
        if L.Marks.Get(kind, s.id) then return "marked for the " .. kind end
    end
    if L.Refundable(s.bag, s.slot) then return "a vendor would still take it back" end
    return (CF.Protect.Why(s.id, s.bag, s.slot))
end

-- Every stack for which fit(s) says nothing, cheapest first. order(s) gives a lower
-- number to what goes before the rest; price(s) the value to compare.
local function Cheapest(fit, order, price)
    local list, loading = {}, false
    L.EachStack(function(_, bag, slot)
        local s = L.Stack(bag, slot)
        if not s then return end
        s.value, s.vendor, s.market = L.Worth(s)
        if not s.value then loading = true return end
        if not fit(s) and not OffLimits(s) then
            s.order, s.price = order(s), price(s)
            list[#list + 1] = s
        end
    end)
    table.sort(list, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        if a.price ~= b.price then return a.price < b.price end
        if a.bag ~= b.bag then return a.bag < b.bag end
        return a.slot < b.slot
    end)
    return list, loading
end

---------------------------------------------------------------------------
-- A window with a list of items
---------------------------------------------------------------------------
local windows = {}

local function ChatOpen()
    if ChatFrameUtil and ChatFrameUtil.GetActiveWindow then return ChatFrameUtil.GetActiveWindow() end
    return ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
end

-- Shift-clicking an item adds it while such a window is open, unless it went to chat.
local function HookShiftClick()
    if windows.hooked or type(HandleModifiedItemClick) ~= "function" then return end
    windows.hooked = true
    hooksecurefunc("HandleModifiedItemClick", function(link)
        link = Plain(link)
        if type(link) ~= "string" or not IsShiftKeyDown() or ChatOpen() then return end
        local id = tonumber(link:match("|Hitem:(%d+)"))
        for _, f in ipairs(windows) do
            if id and f:IsShown() then CF.Try("item list", f.Add, id) end
        end
    end)
end

function L.ItemWindow(key, def)
    if windows[key] then return windows[key] end
    local name = "ConvrgeForeverItems" .. key
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    windows[key], windows[#windows + 1] = f, f
    f:SetSize(380, 420)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    f:Hide()
    tinsert(UISpecialFrames, name)
    local title = W.Text(f, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText(W.Title(def.title))
    f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)
    f.list = W.List(f, { { 240, "LEFT", flex = true }, { 70, "RIGHT" } }, 20, 15)
    f.list:SetPoint("TOPLEFT", 14, -40)
    f.list:SetPoint("BOTTOMRIGHT", -14, 58)
    local hint = W.Text(f, 11, 0.6, 0.6, 0.6)
    W.Span(hint, f, 14, 12, "BOTTOM", 14)
    hint:SetText((def.hint and def.hint .. " " or "")
        .. (def.add and "Drop an item here or Shift-click one to add it. " or "") .. "Click a line to take it off.")

    function f.Add(id)
        if def.add and type(Plain(id)) == "number" then def.add(id); f:Refresh() end
    end
    local function Drop()
        local kind, id = GetCursorInfo()
        if kind ~= "item" or not def.add then return end
        ClearCursor()
        f.Add(id)
    end
    f.Drop = Drop
    f:SetScript("OnReceiveDrag", Drop)
    f:SetScript("OnMouseUp", function() if CursorHasItem() then Drop() end end)

    function f:Refresh()
        local rows = {}
        for id in pairs(def.items()) do
            local row = Plain((C_Item.GetItemInfo(id)))
            if not row and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
            rows[#rows + 1] = { sort = row or "~" .. id, id = id, itemID = id, cols = { W.ItemName(id), W.C(W.GREY, "take off") },
                onClick = function()
                    if CursorHasItem() then Drop() return end
                    def.remove(id)
                    f:Refresh()
                end }
        end
        table.sort(rows, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.id < b.id end)
        self.list:SetData(rows, "Nothing on it yet.")
    end
    function f:Open()
        self:Refresh()
        self:Show()
        W.ApplySkin(self)
    end
    HookShiftClick()
    return f
end
CF.On("GET_ITEM_INFO_RECEIVED", function()
    for _, f in ipairs(windows) do
        if f:IsShown() and not f.soon then
            f.soon = true
            C_Timer.After(0.5, function() f.soon = nil; if f:IsShown() then f:Refresh() end end)
        end
    end
end)

---------------------------------------------------------------------------
-- Destroy an item
---------------------------------------------------------------------------
local destroy, dialog

-- Why this stack can't be destroyed with these options.
local function Unfit(f, s)
    if s.quality > 3 or not f:Opt("q" .. s.quality) then return "you didn't tick its quality" end
    if s.noValue and not f:Opt("noValue") then return "vendors don't buy it" end
    local known, _, _, equip, _, class = C_Item.GetItemInfoInstant(s.id)
    if not known then return "not known to the game yet" end
    if class == CONSUMABLE and not f:Opt("consumables") then return "you can still use it" end
    if (class == WEAPON or class == ARMOR or (equip and equip ~= "" and equip ~= "INVTYPE_NON_EQUIP_IGNORE")) and s.bound
        and not f:Opt("boundGear") then return "soulbound gear" end
end

local function DestroyList(f)
    return Cheapest(function(s) return Unfit(f, s) end, function() return 0 end,
        function(s) return f:Opt("rank") == "VENDOR" and s.vendor or s.value end)
end

-- Asked twice: worth more than the player's limit, no price to go by, or a good item.
local function AskTwice(f, s)
    if s.quality >= 2 then return "It's better than common." end
    if s.value > f:Opt("limit") * 100 then return ("That's more than %s."):format(L.Money(f:Opt("limit") * 100)) end
    if s.value == 0 and s.quality > 0 then return "There's no price to go by." end
end

local function WorthText(s)
    if s.value == 0 then return "Vendors don't buy it." end
    if s.market and s.market > s.vendor then
        return ("Worth %s at the auction house, %s at a vendor."):format(L.Money(s.market), L.Money(s.vendor))
    end
    return ("Worth %s at a vendor."):format(L.Money(s.vendor))
end

local function HoldingSomething()
    return GetCursorInfo() ~= nil or CursorHasItem() or (SpellIsTargeting and SpellIsTargeting()) or false
end

-- Is what the cursor holds the stack we picked up?
local function OnCursor(s)
    local kind, id = GetCursorInfo()
    if kind ~= "item" or Plain(id) ~= s.id then return false end
    if C_Cursor and C_Cursor.GetCursorItem then
        local loc = C_Cursor.GetCursorItem()
        if not loc then return false end
        local bag, slot = loc:GetBagAndSlot()
        if bag ~= s.bag or slot ~= s.slot then return false end
    end
    return true
end

-- Fills the dialog with the cheapest item and the one after it. Returns false when there's none.
local function FillDialog(f, note)
    local list = DestroyList(f)
    local s = list[1]
    dialog.s, dialog.armed = s, nil
    if not s then dialog:Hide() return false end
    dialog.icon:SetTexture(s.icon or 134400)
    dialog.title:SetText("Destroy " .. Many(s) .. "?")
    dialog.worth:SetText(WorthText(s))
    dialog.next:SetText(list[2] and ("After that comes %s, %s."):format(Many(list[2]),
        list[2].value > 0 and L.Money(list[2].value) or "no price") or "Nothing else can go.")
    dialog.note:SetText(note and W.C(W.YELLOW, note) or "")
    dialog.go.text:SetText("Destroy")
    dialog.ready = Now() + 0.4      -- a click meant for the last item doesn't hit this one
    return true
end

-- Runs in the player's click and nowhere else.
local function DestroyClick(f)
    local s = dialog.s
    if not (f.active and s and dialog:IsShown()) or Now() < dialog.ready then return end
    if InCombatLockdown() then dialog:Hide() return end
    if HoldingSomething() then
        dialog.note:SetText(W.C(W.YELLOW, "Put down what you're holding first."))
        return
    end
    local now = L.Still(s.bag, s.slot, s.id, s.n) and L.Stack(s.bag, s.slot)
    if now then now.value, now.vendor, now.market = L.Worth(now) end
    if not now or not now.value or now.quality ~= s.quality or Unfit(f, now) or OffLimits(now) then
        FillDialog(f, "Your bags changed. This is the cheapest now.")
        return
    end
    local why = AskTwice(f, now)
    if why and not dialog.armed then
        dialog.armed = true
        dialog.ready = Now() + 0.6
        dialog.note:SetText(W.C(W.YELLOW, why .. " Click again to destroy it for good."))
        dialog.go.text:SetText("Really destroy")
        return
    end
    C_Container.PickupContainerItem(s.bag, s.slot)
    if not OnCursor(s) then
        ClearCursor()
        FillDialog(f, "That didn't pick up the right item, so nothing was destroyed.")
        return
    end
    DeleteCursorItem()
    dialog:Hide()
    f:After(1, function()
        local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
        if info and Plain(info.itemID) == s.id and Plain(info.stackCount or 1) == s.n then
            if OnCursor(s) then ClearCursor() end
            Say("The game kept " .. Many(s) .. ".")
        else
            Say("Destroyed " .. Many(s) .. ".")
        end
    end)
end

local function MakeDialog(f)
    local w = CreateFrame("Frame", "ConvrgeForeverDestroy", UIParent, "BackdropTemplate")
    dialog = w
    w:SetSize(400, 150)
    w:SetPoint("TOP", 0, -180)
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverDestroy")
    local spot = CreateFrame("Frame", nil, w)
    spot:SetSize(36, 36)
    spot:SetPoint("TOPLEFT", 12, -12)
    spot:EnableMouse(true)
    spot:SetScript("OnEnter", function(self)
        if not w.s then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetBagItem(w.s.bag, w.s.slot)
        GameTooltip:Show()
    end)
    spot:SetScript("OnLeave", GameTooltip_Hide)
    w.icon = spot:CreateTexture(nil, "ARTWORK")
    w.icon:SetAllPoints()
    w.title = W.Text(w, 13, 1, 1, 1)
    w.worth = W.Text(w, 12)
    w.next = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.note = W.Text(w, 11)
    for i, fs in ipairs({ w.title, w.worth, w.next, w.note }) do
        fs:SetPoint("TOPLEFT", 58, -(12 + (i - 1) * 20))
        fs:SetPoint("TOPRIGHT", -12, -(12 + (i - 1) * 20))
    end
    w.go = W.Button(w, "Destroy", 120, 24, function() DestroyClick(f) end)
    w.go:SetPoint("BOTTOMLEFT", 12, 12)
    w.keep = W.Button(w, "Always keep it", 120, 24, function()
        if w.s then CF.Protect.Keep(w.s.id, true); FillDialog(f) end
    end)
    w.keep:SetPoint("LEFT", w.go, "RIGHT", 8, 0)
    w.no = W.Button(w, "Not now", 100, 24, function() w:Hide() end)
    w.no:SetPoint("BOTTOMRIGHT", -12, 12)
    w:SetScript("OnHide", function() w.s, w.armed = nil, nil end)
end

local function Offer(f)
    if InCombatLockdown() then return false end
    if not dialog then MakeDialog(f) end
    if not FillDialog(f) then return false end
    dialog:Show()
    W.ApplySkin(dialog)
    return true
end

local function AskedFor(f)
    if InCombatLockdown() then Say("Not in combat.")
    elseif not Offer(f) then Say("There's nothing in your bags you'd allow to be destroyed.") end
end

-- Where there's a better way to get rid of things.
local function ElsewhereOpen()
    for _, name in ipairs({ "MerchantFrame", "BankFrame", "EUI_BankFrame", "MailFrame", "TradeFrame", "AuctionHouseFrame" }) do
        local frame = _G[name]
        if frame and frame.IsShown and frame:IsShown() then return true end
    end
end

local function DestroyCheck(f)
    if f.soon then return end
    f.soon = true
    f:After(0.4, function()
        f.soon = nil
        if dialog and dialog:IsShown() then
            local s = dialog.s
            if not (s and L.Still(s.bag, s.slot, s.id, s.n)) then FillDialog(f) end
        end
        if not Full() then f.offered = nil return end
        if f.offered or not f:Opt("auto") or InCombatLockdown() or ElsewhereOpen() then return end
        f.offered = true            -- once each time the bags fill up
        Offer(f)
    end)
end

local function LootButton(f)
    local on = f:Opt("loot") and Full() and LootFrame and LootFrame:IsShown() and not InCombatLockdown()
    if on and not f.lootButton then
        f.lootButton = W.Button(UIParent, "Make room", 100, 22, function() AskedFor(f) end)
        f.lootButton:SetFrameStrata("DIALOG")
        W.Tooltip(f.lootButton, "Offers the cheapest item in your bags to destroy. It asks first.")
        W.ApplySkin()
    end
    if not f.lootButton then return end
    if on then
        f.lootButton:ClearAllPoints()
        f.lootButton:SetPoint("BOTTOMLEFT", LootFrame, "TOPLEFT", 0, 4)
    end
    f.lootButton:SetShown(on and true or false)
end

---------------------------------------------------------------------------
-- Bag space
---------------------------------------------------------------------------
local row, space
local dock, Docked          -- the frame the row is under, remembered so a row switched on later goes there too
local ICON = 134400

local function Short(copper)
    if copper >= 10000 then return ("|cffffd700%dg|r"):format(copper / 10000) end
    if copper >= 100 then return ("|cffc7c7cf%ds|r"):format(copper / 100) end
    return ("|cffeda55f%dc|r"):format(copper)
end

-- Two part-full stacks of one thing, the smaller first, and how many slots stacking would free.
local function Split()
    local kinds, saved, from, to = {}, 0, nil, nil
    L.EachStack(function(_, bag, slot)
        local s = L.Stack(bag, slot)
        local most = s and select(8, C_Item.GetItemInfo(s.id))
        if type(most) == "number" and s.n < most then
            local key = s.id .. (s.bound and "b" or "")
            local k = kinds[key]
            if not k then k = { most = most, total = 0 }; kinds[key] = k end
            k[#k + 1] = s
            k.total = k.total + s.n
        end
    end)
    for _, k in pairs(kinds) do
        saved = saved + #k - math.ceil(k.total / k.most)
        if not from and #k > 1 then
            table.sort(k, function(a, b) return a.n < b.n end)
            from, to = k[1], k[#k]
        end
    end
    return saved, from, to
end

local Redraw

local function StackStep(f)
    local job = f.stacking
    if not job then return end
    local _, from, to = Split()
    local mark = from and table.concat({ from.id, from.bag, from.slot, from.n, to.bag, to.slot, to.n }, ":")
    if mark and mark == job.last then           -- the last move hasn't come through yet
        job.tries = job.tries + 1
    else
        job.tries = 0
    end
    -- Nothing readable may only mean that both slots are still locked.
    if not from then job.empty = (job.empty or 0) + 1 else job.empty = 0 end
    if InCombatLockdown() or job.tries > 8 or job.empty > 4 or job.moves > 60 or (from and HoldingSomething()) then
        f.stacking = nil
        return Redraw(f)
    end
    if from and job.tries == 0 then
        job.last, job.moves = mark, job.moves + 1
        C_Container.PickupContainerItem(from.bag, from.slot)
        if OnCursor(from) and L.Still(to.bag, to.slot, to.id, to.n) then
            C_Container.PickupContainerItem(to.bag, to.slot)
        end
        if CursorHasItem() then ClearCursor() end
    end
    f:After(0.3, StackStep)
end

local function RowFit(f, s)
    if s.quality > f:Opt("quality") then return "too good" end
    if s.value == 0 then return "no price" end
end
local function RowOrder(f, s)
    if f:Opt("greyFirst") and s.quality == 0 then return 0 end
    if f:Opt("foodFirst") and Outlevelled(s.id) then return 1 end
    return 2
end

local function MakeIcon(f)
    local b = CreateFrame("Frame", nil, row)
    b.icon = D.Icon(b)
    b.icon:SetPoint("TOP")
    b.price = b:CreateFontString(nil, "OVERLAY")
    D.SetFont(b.price, D.Look(), 10, "OUTLINE")
    b.price:SetPoint("BOTTOM")
    b:EnableMouse(true)
    b:SetScript("OnMouseUp", function(_, button)
        local s = b.s
        if not s then return end
        if button == "RightButton" then
            Ignored()[s.id] = true
            GameTooltip:Hide()
            Say(L.Name(s.id, s.link) .. " won't be shown here any more.")
            Redraw(f)
        elseif not HoldingSomething() and L.Still(s.bag, s.slot, s.id, s.n) then
            C_Container.PickupContainerItem(s.bag, s.slot)
        end
    end)
    b:SetScript("OnEnter", function(self)
        local s = b.s
        if not s then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetBagItem(s.bag, s.slot)
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine("Vendor", L.Money(s.vendor), 0.7, 0.7, 0.7, 1, 1, 1)
        if s.market then GameTooltip:AddDoubleLine("Auction house", L.Money(s.market), 0.7, 0.7, 0.7, 1, 1, 1) end
        GameTooltip:AddLine("Click: pick it up\nRight-click: don't show it here again", 0.4, 0.8, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    return b
end

local function MakeRow(f)
    row = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    row:SetFrameStrata("LOW")
    row:SetClampedToScreen(true)
    row:Hide()
    row.icons = {}
    row.count = CreateFrame("Frame", nil, row)
    row.count:EnableMouse(true)
    row.count.text = row.count:CreateFontString(nil, "OVERLAY")
    row.count.text:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
    row.count.text:SetPoint("CENTER")
    row.count:SetScript("OnEnter", function(self)
        local free, all = L.Room()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Bag space", 1, 1, 1)
        GameTooltip:AddDoubleLine("Free", free, 0.7, 0.7, 0.7, 1, 1, 1)
        GameTooltip:AddDoubleLine("Used", all - free, 0.7, 0.7, 0.7, 1, 1, 1)
        GameTooltip:Show()
    end)
    row.count:SetScript("OnLeave", GameTooltip_Hide)
    row.stack = W.Button(row, "Stack", 60, 22, function()
        if f.stacking or InCombatLockdown() then return end
        f.stacking = { moves = 0, tries = 0 }
        StackStep(f)
    end)
    W.Tooltip(row.stack, "Puts split stacks of the same thing together.")
    row.destroy = W.Button(row, "Destroy", 64, 22, function() AskedFor(destroy) end)
    W.Tooltip(row.destroy, "Offers the cheapest item in your bags to destroy. It asks first.")
    W.OnSkinChanged(function() if f.active then Redraw(f) end end)
    row.place = CF.Layout.Register("loot.bagspace", {
        frame = row, label = "Bag space", default = { "BOTTOMRIGHT", "BOTTOMRIGHT", -60, 160 }, place = true,
        active = function() return f.active end,
        preview = function(on) f.preview = on or nil; if f.active then Redraw(f) end end,
        changed = function() if dock then Docked() end end,         -- put in its place while it's under our bags
    })
    W.ApplySkin()
end

function Docked()
    if not row then return end
    if dock then
        row:ClearAllPoints()
        row:SetPoint("TOPRIGHT", dock, "BOTTOMRIGHT", 0, -4)
    else CF.Layout.Register("loot.bagspace", row.place) end
end
function L.DockRow(frame)
    if dock == frame then return end
    dock = frame
    Docked()
end

local ANCHOR = { RIGHT = "LEFT", LEFT = "RIGHT", DOWN = "TOP", UP = "BOTTOM" }

function Redraw(f)
    local free, all = L.Room()
    f.free = free
    local look = D.Look()
    local combat = f:Opt("hideCombat") and InCombatLockdown()
    row:SetShown(f.preview or (all > 0 and not combat) or false)
    if not row:IsShown() then return end
    D.Paint(row, look)

    local when, list = f:Opt("when"), {}
    if f:Opt("items") > 0 and (when == "ALWAYS" or (when == "FULL" and free == 0) or (when == "BELOW" and free < f:Opt("below"))) then
        local loading
        list, loading = Cheapest(function(s) return RowFit(f, s) end, function(s) return RowOrder(f, s) end,
            function(s) return f:Opt("auction") and s.value or s.vendor end)
        if loading and not f.waiting then       -- names and prices arrive a little later
            f.waiting = true
            f:After(2, function() Redraw(f) end)
            f:After(30, function() f.waiting = nil end)
        end
    end
    if f.preview and #list == 0 then
        for i = 1, f:Opt("items") do list[i] = { n = 1, icon = ICON, price = i * 250, sample = true } end
    end

    local dir = f:Opt("dir")
    local tall = dir == "UP" or dir == "DOWN"
    local at, across = 4, 0
    local function Put(w, width, height)
        w:SetSize(width, height)
        w:ClearAllPoints()
        local way = (dir == "LEFT" or dir == "DOWN") and -1 or 1
        w:SetPoint(ANCHOR[dir], row, ANCHOR[dir], tall and 0 or way * at, tall and way * at or 0)
        w:Show()
        at = at + (tall and height or width) + 4
        across = math.max(across, tall and width or height)
    end

    local size = f:Opt("size")
    local text = row.count.text
    D.SetFont(text, look, math.max(10, math.floor(size * 0.45)))
    text:SetText(f:Opt("text") == "USED" and ("%d/%d"):format(all - free, all) or free .. " free")
    if free == 0 then text:SetTextColor(1, 0.35, 0.35)
    elseif free <= 3 then text:SetTextColor(1, 0.8, 0.2)
    else text:SetTextColor(look.text[1], look.text[2], look.text[3]) end
    Put(row.count, math.ceil(text:GetStringWidth()) + 8, math.max(18, math.floor(size * 0.6)))

    local shown = math.min(#list, f:Opt("items"))
    for i = 1, shown do
        local s, b = list[i], row.icons[i]
        if not b then b = MakeIcon(f); row.icons[i] = b end
        b.s = not s.sample and s or nil
        local px = i == 1 and f:Opt("big") and math.floor(size * 1.35) or size
        local r, g, bl = 0, 0, 0
        if s.quality and C_Item.GetItemQualityColor then r, g, bl = C_Item.GetItemQualityColor(s.quality) end
        b.icon:Style(px, { r or 0, g or 0, bl or 0, 1 })
        b.icon:SetIcon(s.icon)
        b.icon.count:SetText(s.n > 1 and s.n or "")
        D.SetFont(b.price, look, 10, "OUTLINE")
        b.price:SetText(Short(s.price))
        Put(b, px, px + 13)
    end
    for i = shown + 1, #row.icons do row.icons[i].s = nil; row.icons[i]:Hide() end

    local saves = f:Opt("stacks") and not f.stacking and not InCombatLockdown() and Split() or 0
    if saves > 0 then
        row.stack.text:SetText(("Stack (%d)"):format(saves))
        Put(row.stack, 70, 22)
    else row.stack:Hide() end
    if destroy.active and destroy:Opt("row") and free == 0 and not InCombatLockdown() then Put(row.destroy, 64, 22) else row.destroy:Hide() end
    row:SetSize(tall and across + 8 or at, tall and at or across + 8)
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Redraw(f) end)
end

space = CF:NewFeature("loot", {
    key = "bagSpace", label = "Bag space", page = "bags",
    tip = "A small row on the screen with your free slots and the cheapest things in your bags. Click one to pick it up, "
        .. "right-click it to leave it out. Move the row with /cf move.",
    options = {
        { key = "text", label = "Show", kind = "choice", choices = { { "FREE", "Free slots" }, { "USED", "Used / all" } }, default = "FREE" },
        { key = "items", label = "Cheapest items shown", kind = "stepper", min = 0, max = 10, step = 1, big = 5, default = 3 },
        { key = "when", label = "Show items", kind = "choice", default = "BELOW",
          choices = { { "ALWAYS", "Always" }, { "BELOW", "When space is short" }, { "FULL", "When your bags are full" } } },
        { key = "below", label = "Short means fewer than", kind = "stepper", min = 1, max = 60, step = 1, big = 5, default = 8,
          when = function(f) return f:Opt("when") == "BELOW" end },
        { key = "quality", label = "Nothing better than", kind = "choice", default = 1,
          choices = { { 0, QUALITY[0] }, { 1, QUALITY[1] }, { 2, QUALITY[2] }, { 3, QUALITY[3] } } },
        { key = "greyFirst", label = "Grey items first", default = true },
        { key = "foodFirst", label = "Then food and potions you've outgrown", default = true },
        { key = "auction", label = "Count auction prices", default = true,
          tip = "Prices that Auctionator or our shopping list already know. An item is worth the better of the two." },
        { key = "stacks", label = "Offer to put split stacks together", default = true },
        { key = "dir", label = "Goes to the", kind = "choice", default = "RIGHT",
          choices = { { "RIGHT", "Right" }, { "LEFT", "Left" }, { "DOWN", "Down" }, { "UP", "Up" } } },
        { key = "size", label = "Icon size", kind = "stepper", min = 18, max = 60, step = 1, big = 6, default = 30 },
        { key = "big", label = "Make the cheapest one larger", default = true },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { label = "Items left out", kind = "button", width = 130, click = function(f)
            L.ItemWindow("Ignored", {
                title = "Left out of the bag row", hint = "These aren't offered for destroying either.", items = Ignored,
                add = function(id) Ignored()[id] = true; if f.active then Soon(f) end end,
                remove = function(id) Ignored()[id] = nil; if f.active then Soon(f) end end,
            }):Open()
        end },
    },
    events = {
        BAG_UPDATE_DELAYED = Soon,
        PLAYER_ENTERING_WORLD = Soon,
        PLAYER_LEVEL_UP = Soon,
        PLAYER_REGEN_DISABLED = function(f) Redraw(f) end,
        PLAYER_REGEN_ENABLED = Soon,
    },
    Enable = function(f)
        f.soon, f.waiting, f.stacking = nil, nil, nil
        if not row then MakeRow(f); if dock then Docked() end end
        Redraw(f)
    end,
    Changed = function(f) Redraw(f) end,
    Disable = function(f) f.stacking = nil; row:Hide() end,
})
local function SpaceChanged() if space.active then Soon(space) end end
CF.Protect.OnChange(SpaceChanged)

destroy = CF:NewFeature("loot", {
    key = "destroyItem", label = "Make room by destroying the cheapest item", page = "bags",
    tip = "When your bags are full, a small window names the cheapest item, what it's worth and what would come next. "
        .. "Nothing is ever destroyed without your click, and only one stack per click.",
    options = {
        { key = "auto", label = "Offer it when your bags fill up", default = true },
        { key = "loot", label = "Button beside the loot window when your bags are full", default = true },
        { key = "row", label = "Button on the bag space row when your bags are full", default = true },
        { label = "What may be offered:", kind = "note" },
        { key = "q0", label = "Poor items", default = true },
        { key = "q1", label = "Common items", default = false },
        { key = "q2", label = "Uncommon items", default = false },
        { key = "q3", label = "Rare items", default = false },
        { key = "consumables", label = "Food, potions and the like", default = false },
        { key = "noValue", label = "Items vendors don't buy", default = false },
        { key = "boundGear", label = "Soulbound gear", default = false },
        { key = "rank", label = "Cheapest by", kind = "choice", choices = { { "BEST", "Best price" }, { "VENDOR", "Vendor price" } }, default = "BEST" },
        { key = "limit", label = "Ask twice above (silver)", kind = "stepper", min = 0, max = 10000, step = 1, big = 50, default = 10 },
        { label = "Offer something now", kind = "button", width = 150, click = function(f) AskedFor(f) end, when = function(f) return f.active end },
    },
    events = {
        BAG_UPDATE_DELAYED = function(f) DestroyCheck(f); LootButton(f) end,
        LOOT_OPENED = function(f) f:After(0.1, LootButton) end,
        LOOT_CLOSED = function(f) if f.lootButton then f.lootButton:Hide() end end,
        PLAYER_REGEN_DISABLED = function(f)
            if dialog then dialog:Hide() end
            if f.lootButton then f.lootButton:Hide() end
        end,
    },
    Enable = function(f)
        f.soon = nil
        f.offered = Full() or nil       -- bags that are full already don't open a window by themselves
        SpaceChanged()
    end,
    Changed = function(f)
        if dialog and dialog:IsShown() then FillDialog(f) end
        SpaceChanged()
    end,
    Disable = function(f)
        if dialog then dialog:Hide() end
        if f.lootButton then f.lootButton:Hide() end
        SpaceChanged()
    end,
})
-- The items the player shuts out while the dialog names them.
CF.Protect.OnChange(function() if destroy.active and dialog and dialog:IsShown() then FillDialog(destroy) end end)

---------------------------------------------------------------------------
-- Keep list
---------------------------------------------------------------------------
local function KeepWindow()
    return L.ItemWindow("Keep", {
        title = "Keep list", hint = "Never sold, mailed, banked or destroyed by us, on any character.",
        items = CF.Protect.List,
        add = function(id) CF.Protect.Keep(id, true) end,
        remove = function(id) CF.Protect.Keep(id, false) end,
    })
end
CF.Protect.OnChange(function() if windows.Keep and windows.Keep:IsShown() then windows.Keep:Refresh() end end)

CF:NewFeature("loot", {
    key = "keepList", label = "Keep list", page = "bags",
    tip = "Your own list of items that we never sell, mail, put in the bank or destroy. The list counts even while this is off; "
        .. "this adds the line in tooltips.",
    options = {
        { label = "Open the list", kind = "button", width = 130, click = function() KeepWindow():Open() end },
        { key = "tooltip", label = "Say so in tooltips for", kind = "choice", default = "LIST",
          choices = { { "NONE", "Nothing" }, { "LIST", "Your list" }, { "ALL", "Everything we leave alone" } },
          tip = "The last one also names gear in your sets, quest items, tools and so on." },
    },
    Enable = function(f)
        if f.tips or not CF.Tips then return end
        f.tips = true
        CF.Tips.On("Item", function(tt, data)
            local id = f.active and Plain(data.id)
            if type(id) ~= "number" or f:Opt("tooltip") == "NONE" then return end
            local why = CF.Protect.Kept(id) and "on your keep list" or f:Opt("tooltip") == "ALL" and CF.Protect.Why(id)
            if why then tt:AddLine("Kept: " .. why, 0.4, 0.8, 1) end
        end)
    end,
    Disable = function() if windows.Keep then windows.Keep:Hide() end end,
})
