-- Loot & Bags: marks for the vendor, the bank and the mail, and what's done with the
-- first two (mail is in Mail.lua).
--
--   L.Marks.Get(kind, itemID)       is it marked; the second value says which rule did it,
--                                   nil when the player marked it. kind = "junk"|"bank"|"mail"
--   L.Marks.Set(kind, itemID, on)   the player's own mark. An item has one mark at a time, and
--                                   taking off a rule's mark makes the item an exception to it
--   L.Marks.List(kind)              what the player marked: { [itemID] = true }, a fresh table
--   L.Marks.NotJunk(itemID)         the player made it an exception to the junk rules
--   L.Marks.Clear(kind)             forgets the player's marks and exceptions
--   L.Marks.OnChange(fn)            fn(kind, itemID) after a change; itemID nil = many
--   L.Marks.Def(kind, def)          any of rule = fn(itemID) returning words or nil,
--                                   scope = fn returning "CHAR" or "ACCOUNT" (the default),
--                                   click = fn returning "LEFT" or "RIGHT": Alt-clicking an item
--                                   in the bags with that button marks it,
--                                   color = { r, g, b }, letter: the little mark on the bag slot
--   L.Marks.Sells(bag, slot)        marked as junk, and nothing would keep it from being sold
--
-- A mark only says what the player wants. Whoever acts on it still asks CF.Protect.Why.
-- Saved in db.marks[kind][itemID] and char.marks[kind][itemID]: true, or false = exception.

local _, CF = ...
local L = CF.Loot
local M = CF.modules.loot
local W, D, Plain = CF.W, CF.Display, CF.Plain

local KINDS = { "junk", "bank", "mail" }
local Marks = {}
L.Marks = Marks
local defs, watchers = { junk = {}, bank = {}, mail = {} }, {}

local function Store(root, kind)
    root.marks = root.marks or {}
    root.marks[kind] = root.marks[kind] or {}
    return root.marks[kind]
end

-- true, false (an exception) or nil. This character's own goes before the account's.
local function Own(kind, id)
    local v = Store(M.char, kind)[id]
    if v == nil then v = Store(M.db, kind)[id] end
    return v
end

function Marks.Get(kind, id)
    if type(Plain(id)) ~= "number" or not defs[kind] then return false end
    local own = Own(kind, id)
    if own ~= nil then return own end
    local rule = defs[kind].rule
    if not rule then return false end
    for _, k in ipairs(KINDS) do
        if k ~= kind and Own(k, id) then return false end       -- the player's own mark wins
    end
    local why = rule(id)
    return why and true or false, why or nil
end

-- The player took a rule's junk mark off this one.
function Marks.NotJunk(id) return Own("junk", id) == false end

local function Fire(kind, id)
    for _, fn in ipairs(watchers) do CF.Try("marks", fn, kind, id) end
end
function Marks.OnChange(fn) watchers[#watchers + 1] = fn end

function Marks.Set(kind, id, on)
    if type(Plain(id)) ~= "number" or not defs[kind] then return end
    for _, k in ipairs(KINDS) do
        if k == kind or on then
            for _, root in ipairs({ M.char, M.db }) do
                local s = Store(root, k)
                if k == kind or s[id] then s[id] = nil end
            end
        end
    end
    local scope = defs[kind].scope
    local s = Store(scope and scope() == "CHAR" and M.char or M.db, kind)
    if on then s[id] = true
    elseif Marks.Get(kind, id) then s[id] = false end
    Fire(kind, id)
end

function Marks.List(kind)
    local list = {}
    for _, root in ipairs({ M.db, M.char }) do
        for id, v in pairs(Store(root, kind)) do list[id] = v or nil end
    end
    return list
end

function Marks.Clear(kind)
    wipe(Store(M.char, kind))
    wipe(Store(M.db, kind))
    Fire(kind)
end

function Marks.Def(kind, def)
    for k, v in pairs(def) do defs[kind][k] = v end
end

-- What's protected in EllesmereUI's bags stays put for us too.
CF.Protect.Add("ellesmere", function(id)
    local bags = _G.EUI_Bags
    if type(bags) == "table" and bags.IsItemProtected and bags.IsItemProtected(id) then return "protected in EllesmereUI's bags" end
end)

local function Say(msg) CF.Print(msg, "Loot & Bags") end
local NAMES = { junk = "junk", bank = "the bank", mail = "the mail" }

---------------------------------------------------------------------------
-- The little mark on bag slots: the game's bags, our bag windows, and EllesmereUI's through its
-- public overlay hook. Kept in our own table, never on the button.
---------------------------------------------------------------------------
Marks.Def("junk", { icon = "Interface\\MoneyFrame\\UI-GoldIcon" })
Marks.Def("bank", { icon = "Interface\\Minimap\\Tracking\\Banker" })
Marks.Def("mail", { icon = "Interface\\Minimap\\Tracking\\Mailbox" })
local OVERLAY = "ConvrgeForeverMarks"
local badges = setmetatable({}, { __mode = "k" })       -- [button] = texture
local theirs = setmetatable({}, { __mode = "k" })       -- [EllesmereUI's button] = { bag, slot }
local hooked = {}

-- Junk that's going to stay anyway carries no mark: it would promise something else.
local function BadgeFor(id, bag, slot)
    for _, kind in ipairs(KINDS) do
        local def = defs[kind]
        if def.show and def.show() and Marks.Get(kind, id) and not CF.Protect.Why(id, bag, slot) then return def.icon end
    end
end

local function Paint(button, over, bag, slot)
    local mine = bag and slot and slot > 0 and bag <= (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4)
    local id = mine and Plain(C_Container.GetContainerItemID(bag, slot))
    local icon = type(id) == "number" and BadgeFor(id, bag, slot)
    local t = badges[button]
    if not icon then
        if t then t:Hide() end
        return
    end
    if not t then
        t = over:CreateTexture(nil, "OVERLAY", nil, 7)
        t:SetSize(14, 14)
        t:SetPoint("BOTTOMLEFT", over, "BOTTOMLEFT", 2, 2)
        badges[button] = t
    end
    t:SetTexture(icon)
    t:Show()
end

-- Our own bag windows
local function PaintOurs()
    CF.Bags.EachButton(function(button, bag, slot) Paint(button, button, bag, slot) end)
end

local function PaintFrame(frame)
    if not (frame.IsShown and frame:IsShown() and frame.EnumerateValidItems) then return end
    for _, button in frame:EnumerateValidItems() do Paint(button, button, button:GetBagID(), button:GetID()) end
end

local function GameBags()
    local list = { ContainerFrameCombinedBags }
    for i = 1, NUM_CONTAINER_FRAMES or 13 do list[#list + 1] = _G["ContainerFrame" .. i] end
    return list
end

local function Showing()
    for _, kind in ipairs(KINDS) do if defs[kind].show and defs[kind].show() then return true end end
    return false
end

-- Call after a feature with marks was switched or changed.
function Marks.Repaint()
    local on = Showing()
    local ours = CF.Bags
    if ours and ours.EachButton and (on or hooked.ours) then
        if not hooked.ours then
            hooked.ours = true
            ours.OnDraw(function() if Showing() then CF.Try("marks", PaintOurs) end end)
        end
        CF.Try("marks", PaintOurs)
    end
    for _, frame in pairs(GameBags()) do
        if on and not hooked[frame] and type(frame.UpdateItems) == "function" then
            hooked[frame] = true
            hooksecurefunc(frame, "UpdateItems", function(self) CF.Try("marks", PaintFrame, self) end)
        end
        if hooked[frame] then CF.Try("marks", PaintFrame, frame) end
    end
    local bags = _G.EUI_Bags
    if type(bags) == "table" and bags.RegisterItemOverlayIcon and bags.UnregisterItemOverlayIcon then
        if on and not hooked.eui then
            hooked.eui = true
            bags.RegisterItemOverlayIcon(OVERLAY, function(button, data)
                local at = theirs[button] or {}
                theirs[button], at[1], at[2] = at, data.bag, data.slot
                Paint(button, button._textOverlay or button, data.bag, data.slot)
            end)
            if bags.RefreshInventory and bags.IsVisible and bags:IsVisible() and not InCombatLockdown() then bags:RefreshInventory() end
        elseif not on and hooked.eui then
            hooked.eui = nil
            bags.UnregisterItemOverlayIcon(OVERLAY)
        end
        for button, at in pairs(theirs) do CF.Try("marks", Paint, button, button._textOverlay or button, at[1], at[2]) end
    end
end
Marks.OnChange(function() if Showing() then Marks.Repaint() end end)
CF.Protect.OnChange(function() if Showing() then Marks.Repaint() end end)

---------------------------------------------------------------------------
-- Alt-click in the bags. The game's own handler has already run and does nothing with
-- Alt alone; with Shift or Ctrl held too it does, so those are left to it.
---------------------------------------------------------------------------
local function MarkClick(bag, slot, button)
    local info = C_Container.GetContainerItemInfo(bag, slot)
    local id = info and Plain(info.itemID)
    if type(id) ~= "number" then return end
    local kinds, at = {}, 0
    for _, kind in ipairs(KINDS) do
        local click = defs[kind].click and defs[kind].click()
        if click and click == button then
            kinds[#kinds + 1] = kind
            if Marks.Get(kind, id) then at = #kinds end
        end
    end
    if #kinds == 0 then return end
    local name, to = L.Name(id, Plain(info.hyperlink)), kinds[at + 1]
    -- Several kinds on one click take turns, then no mark at all.
    if at > 0 then Marks.Set(kinds[at], id, false) end
    if not to then return Say(name .. " isn't marked any more.") end
    Marks.Set(to, id, true)
    local why = defs[to].stays and defs[to].stays(bag, slot) or CF.Protect.Why(id, bag, slot)
    Say(("%s is marked for %s%s."):format(name, NAMES[to] == "junk" and "selling" or NAMES[to],
        why and ", but stays where it is: " .. why or ""))
end

local function HookClicks()
    if hooked.clicks or type(HandleModifiedItemClick) ~= "function" then return end
    hooked.clicks = true
    hooksecurefunc("HandleModifiedItemClick", function(_, where)
        if not M.running or not IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() or CursorHasItem() then return end
        if type(where) ~= "table" or not where.GetBagAndSlot then return end
        local bag, slot = where:GetBagAndSlot()
        if not (bag and slot) or bag < 0 or bag > (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) then return end
        local button = GetMouseButtonClicked and GetMouseButtonClicked()
        CF.Try("marks", MarkClick, bag, slot, button == "RightButton" and "RIGHT" or "LEFT")
    end)
end

local function HookTips()
    if hooked.tips or not CF.Tips then return end
    hooked.tips = true
    CF.Tips.On("Item", function(tt, data)
        local id = Plain(data.id)
        if type(id) ~= "number" then return end
        for _, kind in ipairs(KINDS) do
            local def = defs[kind]
            if def.tip and def.tip() then
                local on, why = Marks.Get(kind, id)
                if on then tt:AddLine(("Marked for %s%s"):format(kind == "junk" and "selling" or NAMES[kind], why and ": " .. why or ""), 1, 0.8, 0.2) end
            end
        end
    end)
end

local CLICKS = { { "LEFT", "Alt-click" }, { "RIGHT", "Alt-right-click" }, { "NONE", "Off" } }
local SCOPES = { { "ACCOUNT", "Every character" }, { "CHAR", "This character" } }

-- What a feature with marks has in common.
local function Setup(f, kind)
    HookClicks()
    HookTips()
    Marks.Def(kind, {
        scope = function() return f:Opt("scope") end,
        click = function() return f.active and f:Opt("click") or nil end,
        show = function() return f.active and f:Opt("icon") end,
        tip = function() return f.active and f:Opt("tooltip") end,
    })
    Marks.Repaint()
end

local function ListWindow(kind, title)
    return L.ItemWindow("Marks" .. kind, {
        title = title, hint = "Items marked by a rule aren't listed.",
        items = function() return Marks.List(kind) end,
        add = function(id) Marks.Set(kind, id, true) end,
        remove = function(id) Marks.Set(kind, id, false) end,
    })
end

local function ClearButton(kind, what)
    return { label = "Clear all marks", kind = "button", width = 130, click = function()
        W.Confirm(("Take every %s mark off, on this character and the shared ones?"):format(what), "Clear", function() Marks.Clear(kind) end)
    end }
end

---------------------------------------------------------------------------
-- One item after another. The next only goes once the last one has arrived.
--
--   Run(f, { list = { stacks }, open = fn, check = fn(s) returning why not, act = fn(s),
--            came = fn(s): it turned up where it was going, wait = fn: not yet, done = fn(job, why) })
--
-- done's why is nil when it got to the end, else what stopped it.
---------------------------------------------------------------------------
local TICK, TRIES = 0.2, 15

-- Has the stack that was sent left its slot, and turned up where it was going?
local function Arrived(job, s)
    local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
    return not (info and Plain(info.itemID) == s.id) and job.came(s)
end

local function Finish(f, why)
    local job = f.job
    f.job = nil
    if not job then return end
    if job.now and Arrived(job, job.now) then job.moved[#job.moved + 1] = job.now; job.now = nil end
    job.done(job, why)
end

local function Step(f)
    local job = f.job
    if not job then return end
    if not job.open() then return Finish(f, "the window closed") end
    if InCombatLockdown() then return Finish(f, "combat started") end
    local s = job.now
    if s then
        if Arrived(job, s) then
            job.moved[#job.moved + 1] = s
            job.now, job.refused = nil, 0
        else
            job.tries = job.tries + 1
            if job.tries < TRIES then return f:After(TICK, Step) end
            local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
            if not (info and Plain(info.itemID) == s.id) then return Finish(f, "can't tell where the last item went") end
            if Plain(info.stackCount or 1) ~= s.n then return Finish(f, "there's no room for the rest") end
            -- It never left. One may be something they don't take; two in a row is a pattern.
            job.now, job.refused = nil, (job.refused or 0) + 1
            if job.refused >= 2 then return Finish(f, "they weren't taken") end
        end
    end
    if job.wait and job.wait() or CursorHasItem() or (SpellIsTargeting and SpellIsTargeting()) then
        job.waited = (job.waited or 0) + 1
        if job.waited > 150 then return Finish(f, "something else was in the way") end
        return f:After(TICK, Step)
    end
    job.waited = 0
    repeat
        s = table.remove(job.list, 1)
        if not s then return Finish(f) end
        local why = L.Still(s.bag, s.slot, s.id, s.n) and job.check(s) or nil
        if why == job.STOP then return Finish(f, job.stop) end
    until L.Still(s.bag, s.slot, s.id, s.n) and not why
    job.now, job.tries = s, 0
    job.act(s)
    f:After(TICK, Step)
end

local function Run(f, job)
    job.moved, job.STOP = {}, "stop"
    f.job = job
    Step(f)
end

-- Is the player still talking to one of these? true when the client can't say.
local function TalkingTo(...)
    local P, T = C_PlayerInteractionManager, Enum.PlayerInteractionType
    if not (P and P.IsInteractingWithNpcOfType and T) then return true end
    for i = 1, select("#", ...) do
        local kind = T[(select(i, ...))]
        if kind and P.IsInteractingWithNpcOfType(kind) then return true end
    end
    return false
end

-- "[Cloth] x20, [Ore] x3 and 4 more"
local function Names(list)
    local t = {}
    for i, s in ipairs(list) do
        if i > 5 then break end
        t[i] = L.Name(s.id, s.link) .. (s.n > 1 and " x" .. s.n or "")
    end
    return table.concat(t, ", ") .. (#list > 5 and (" and %d more"):format(#list - 5) or "")
end

-- The stacks marked as `kind` that can go. Says once per session why one of the
-- player's own marks stays.
local function Marked(f, kind, check, most)
    local list, kept = {}, {}
    f.told = f.told or {}
    L.EachStack(function(_, bag, slot)
        local s = L.Stack(bag, slot)
        if not s then return end
        local on, rule = Marks.Get(kind, s.id)
        if not on then return end
        local why = check(s)
        if not why then
            if #list < most then list[#list + 1] = s end
        elseif not rule and not f.told[s.id] then
            f.told[s.id] = true
            kept[#kept + 1] = ("%s (%s)"):format(L.Name(s.id, s.link), why)
        end
    end)
    if #kept > 0 then Say("Left alone: " .. table.concat(kept, ", ") .. ".") end
    return list
end

-- A button above one of the game's windows, or at the top of the screen when that isn't there.
local function Above(f, label, tip, click, ...)
    if not f.button then
        f.button = W.Button(UIParent, label, 150, 22, function() click(f) end)
        f.button:SetFrameStrata("DIALOG")
        W.Tooltip(f.button, tip)
        W.ApplySkin()
    end
    f.button:ClearAllPoints()
    f.button:SetPoint("TOP", UIParent, "TOP", 0, -120)
    for i = 1, select("#", ...) do
        local frame = _G[(select(i, ...))]
        if frame and frame.IsVisible and frame:IsVisible() then
            f.button:ClearAllPoints()
            f.button:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 60, 4)
            break
        end
    end
    f.button:Show()
end

---------------------------------------------------------------------------
-- Junk
---------------------------------------------------------------------------
-- Weapon and armor kinds each class can learn at any level (item subclass numbers), a bit on
-- the generous side: what isn't listed counts as "can't", so doubtful ones are in.
local SWORDS, DAGGER, STAFF, WAND = 7, 15, 10, 19
local function Set(...) local t = {}; for i = 1, select("#", ...) do t[(select(i, ...))] = true end return t end
local CAN = {        -- armor: 1 cloth, 2 leather, 3 mail, 4 plate, 6 shield, 7 libram, 8 idol, 9 totem
    WARRIOR = { Set(0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18), Set(1, 2, 3, 4, 6) },
    PALADIN = { Set(0, 1, 4, 5, 6, 7, 8), Set(1, 2, 3, 4, 6, 7) },
    HUNTER = { Set(0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18), Set(1, 2, 3) },
    ROGUE = { Set(0, 2, 3, 4, 7, 13, 15, 16, 18), Set(1, 2) },
    PRIEST = { Set(4, STAFF, DAGGER, WAND), Set(1) },
    SHAMAN = { Set(0, 1, 4, 5, 10, 13, 15), Set(1, 2, 3, 6, 9) },
    MAGE = { Set(SWORDS, STAFF, DAGGER, WAND), Set(1) },
    WARLOCK = { Set(SWORDS, STAFF, DAGGER, WAND), Set(1) },
    DRUID = { Set(4, 5, 6, 10, 13, 15), Set(1, 2, 8) },
}
local WEAPON, ARMOR = 2, 4
local MISC_WEAPON, POLE = 14, 20

local function CantWear(class, sub)
    local can = CAN[(select(2, UnitClass("player")))]
    if not can then return false end
    if class == WEAPON then return sub ~= MISC_WEAPON and sub ~= POLE and sub <= WAND and not can[1][sub] end
    if class == ARMOR then return sub >= 1 and sub <= 9 and sub ~= 5 and not can[2][sub] end
    return false
end

local junk
local function JunkRule(id)
    local f = junk
    if not f.active then return nil end
    local name, _, quality, level, need = C_Item.GetItemInfo(id)
    if not Plain(name) then return nil end
    if quality == 0 then return f:Opt("grey") and "grey" or nil end
    if type(quality) ~= "number" or quality > f:Opt("ruleMax") then return nil end
    local _, _, _, equip, _, class, sub = C_Item.GetItemInfoInstant(id)
    if class ~= WEAPON and class ~= ARMOR then return nil end
    if f:Opt("cantWear") and CantWear(class, sub) then return "your class can't use it" end
    if f:Opt("old") and quality == 1 and equip and equip ~= "" and equip ~= "INVTYPE_NON_EQUIP_IGNORE"
        and equip ~= "INVTYPE_BODY" and equip ~= "INVTYPE_TABARD" then
        local mine, its = Plain(UnitLevel("player")), math.max(need or 0, level or 0)
        if type(mine) == "number" and its > 0 and mine - its >= f:Opt("levels") then return "old gear" end
    end
end

-- Asked when the list is made and again right before each sale.
local function NoSale(f, s)
    if not Marks.Get("junk", s.id) then return "not marked" end
    if s.quality > f:Opt("most") then return "better than you allow under Mark junk" end
    local price = not s.noValue and CF.Items.Vendor(s.id)
    if not price or price <= 0 then return "vendors don't buy it" end
    if s.loot then return "something is inside" end
    if L.Refundable(s.bag, s.slot) then return "a vendor would still take it back" end
    return (CF.Protect.Why(s.id, s.bag, s.slot))
end
Marks.Def("junk", { rule = JunkRule, stays = function(bag, slot)
    local s = L.Stack(bag, slot)
    return s and NoSale(junk, s)
end })

-- Marked as junk, and the sale would go through: for the coin in Bag windows.
function Marks.Sells(bag, slot)
    local s = junk.active and L.Stack(bag, slot)
    return s and Marks.Get("junk", s.id) and not NoSale(junk, s) or false
end

local BUYBACK = 12

local function VendorOpen(f)
    return f.open and TalkingTo("Merchant") and (not MerchantFrame or MerchantFrame:IsShown())
end

-- The other sellers and buyers at this vendor go first: one at a time. Everyday's junk
-- seller starts a moment after the vendor opens, so nothing goes before that either.
local function VendorBusy(f)
    local seller = CF:Feature("qol", "sellJunk")
    if seller and seller.active and GetTime() < (f.since or 0) + 0.6 then return true end
    for _, key in ipairs({ "sellJunk", "bulkBuy" }) do
        local other = CF:Feature("qol", key)
        if other and other.active and other.job then return true end
    end
    local restock = CF:Feature("loot", "restock")
    if restock and restock.active and restock.job then return true end
    return false
end

local function Sell(f, byHand)
    if f.job or not VendorOpen(f) or InCombatLockdown() then return end
    if byHand then f.told = nil end
    local list = Marked(f, "junk", function(s) return NoSale(f, s) end, f:Opt("buyback") and BUYBACK or math.huge)
    if #list == 0 then
        if byHand then Say("There's nothing marked to sell.") end
        return
    end
    Run(f, {
        list = list,
        open = function() return VendorOpen(f) end,
        wait = function() return VendorBusy(f) end,
        check = function(s)
            local now = L.Stack(s.bag, s.slot)
            return not now and "can't be read" or NoSale(f, now)
        end,
        act = function(s)
            s.value, s.had = CF.Items.Vendor(s.id) * s.n, GetMoney()
            C_Container.UseContainerItem(s.bag, s.slot)
        end,
        came = function(s) return GetMoney() > s.had end,
        done = function(job, why)
            local total = 0
            for _, s in ipairs(job.moved) do total = total + s.value end
            if #job.moved > 0 then Say(("Sold %s for %s."):format(Names(job.moved), L.Money(total))) end
            if why and why ~= "the window closed" then Say("Stopped selling: " .. why .. ".") end
        end,
    })
end

local function VendorButton(f)
    if f.open and f:Opt("how") == "BUTTON" then
        Above(f, "Sell marked items", "Sells what you marked as junk, one stack after another.",
            function() Sell(f, true) end, "MerchantFrame")
    elseif f.button then f.button:Hide() end
end

local function VendorClosed(f)
    f.open = nil
    if f.job then Finish(f, "the window closed") end
    VendorButton(f)
end

junk = CF:NewFeature("loot", {
    key = "junkMarks", label = "Mark junk", page = "bags",
    tip = "Alt-click an item in your bags to mark it as junk, and sell what's marked at a vendor. "
        .. "Alt-click it again to take the mark off.",
    options = {
        { key = "how", label = "Sell it", kind = "choice", choices = { { "BUTTON", "With a button at the vendor" }, { "AUTO", "When you open a vendor" } },
          default = "BUTTON" },
        { key = "most", label = "Never sell better than", kind = "choice", choices = { { 1, "Common" }, { 2, "Uncommon" }, { 3, "Rare" }, { 4, "Epic" } }, default = 2 },
        { key = "buyback", label = "Stop at 12, so you can buy it all back", default = true },
        { key = "click", label = "Mark with", kind = "choice", choices = CLICKS, default = "LEFT" },
        { key = "scope", label = "New marks count for", kind = "choice", choices = SCOPES, default = "ACCOUNT" },
        { key = "icon", label = "Small coin on marked items in your bags", default = true },
        { key = "tooltip", label = "Say so in the tooltip", default = true },
        { label = "Marked by themselves (Alt-click makes an exception):", kind = "note" },
        { key = "grey", label = "Grey items", default = false },
        { key = "cantWear", label = "Gear your class can never use", default = false },
        { key = "old", label = "Common gear far below your level", default = false },
        { key = "levels", label = "Far means levels below", kind = "stepper", min = 5, max = 50, step = 1, big = 5, default = 15,
          when = function(f) return f:Opt("old") end },
        { key = "ruleMax", label = "Unusable gear up to", kind = "choice", choices = { { 1, "Common" }, { 2, "Uncommon" } }, default = 1,
          when = function(f) return f:Opt("cantWear") end },
        { label = "See what you marked", kind = "button", width = 150, click = function() ListWindow("junk", "Marked as junk"):Open() end },
        ClearButton("junk", "junk"),
    },
    events = {
        MERCHANT_SHOW = function(f)
            f.open, f.visit, f.since = true, {}, GetTime()
            local visit = f.visit
            VendorButton(f)
            f:After(0.6, function() if f.open and f.visit == visit and f:Opt("how") == "AUTO" then Sell(f) end end)
        end,
        MERCHANT_CLOSED = VendorClosed,
    },
    Enable = function(f) f.open, f.job, f.told = nil, nil, nil; Setup(f, "junk") end,
    Changed = function(f) VendorButton(f); Marks.Repaint() end,
    Disable = function(f)
        f.open, f.job = nil, nil
        if f.button then f.button:Hide() end
        Marks.Repaint()
    end,
})

---------------------------------------------------------------------------
-- The bank
---------------------------------------------------------------------------
local GROUPS = { [7] = "goods", [0] = "consumables", [9] = "recipes", [3] = "gems" }       -- by item class
local GROUP_NAMES = { goods = "trade goods", consumables = "consumables", recipes = "recipes", gems = "gems" }

local bank
local function BankRule(id)
    if not bank.active then return nil end
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(id)
    local group = GROUPS[class]
    if not (group and bank:Opt(group)) then return nil end
    if select(3, C_Item.GetItemInfo(id)) == 0 or Marks.Get("junk", id) then return nil end
    return GROUP_NAMES[group]
end

local function BankType(f) return Enum.BankType and Enum.BankType[f:Opt("where") == "ACCOUNT" and "Account" or "Character"] end
local function Place(f) return f:Opt("where") == "ACCOUNT" and "the Warband bank" or "the bank" end

-- The containers of the chosen bank, or nil when it can't be used right now.
local function Tabs(f)
    local kind, B = BankType(f), C_Bank
    if not (kind and B and B.FetchPurchasedBankTabIDs) then return nil end
    if B.CanUseBank and not B.CanUseBank(kind) then return nil end
    if B.FetchBankLockedReason and B.FetchBankLockedReason(kind) ~= nil then return nil end
    local ids = B.FetchPurchasedBankTabIDs(kind)
    return ids and #ids > 0 and ids or nil
end

-- How many are in there, and how many more fit.
local function InBank(tabs, id)
    local have, room = 0, 0
    local most = select(8, C_Item.GetItemInfo(id)) or 1
    local kind = C_Item.GetItemFamily and C_Item.GetItemFamily(id) or 0
    for _, bag in ipairs(tabs) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and Plain(info.itemID) == id then
                local n = Plain(info.stackCount or 1) or 0
                have, room = have + n, room + math.max(0, most - n)
            end
        end
        local free, family = C_Container.GetContainerNumFreeSlots(bag)
        family = family or 0
        if family == 0 or (kind > 0 and bit.band(kind, family) ~= 0) then room = room + (free or 0) * most end
    end
    return have, room
end

local function NoDeposit(f, s)
    if not Marks.Get("bank", s.id) then return "not marked" end
    if s.loot then return "something is inside" end
    if f:Opt("where") == "ACCOUNT" then
        if L.Refundable(s.bag, s.slot) then return "a vendor would still take it back" end
        if C_Bank.IsItemAllowedInBankType and ItemLocation and ItemLocation.CreateFromBagAndSlot then
            local where = ItemLocation:CreateFromBagAndSlot(s.bag, s.slot)
            if not C_Bank.IsItemAllowedInBankType(BankType(f), where) then return "it can't go in the Warband bank" end
        elseif s.bound then return "it can't go in the Warband bank" end
    end
    return (CF.Protect.Why(s.id, s.bag, s.slot))
end
Marks.Def("bank", { rule = BankRule })

local function BankOpen(f)
    return f.open and TalkingTo("Banker", "CharacterBanker", "AccountBanker") and Tabs(f) ~= nil
end

local function Deposit(f, byHand)
    if f.job or not f.open or InCombatLockdown() then return end
    if byHand then f.told = nil end
    if not BankOpen(f) then
        if byHand then Say(("You can't use %s here right now."):format(Place(f))) end
        return
    end
    local list = Marked(f, "bank", function(s) return NoDeposit(f, s) end, math.huge)
    if #list == 0 then
        if byHand then Say("There's nothing marked for the bank.") end
        return
    end
    Run(f, {
        list = list, stop = "there's no room left",
        open = function() return BankOpen(f) end,
        check = function(s)
            local now = L.Stack(s.bag, s.slot)
            local why = not now and "can't be read" or NoDeposit(f, now)
            if why then return why end
            local _, room = InBank(Tabs(f), s.id)
            if room < s.n then return f.job.STOP end
        end,
        act = function(s)
            s.had = InBank(Tabs(f), s.id)
            C_Container.UseContainerItem(s.bag, s.slot, nil, BankType(f), false)
        end,
        came = function(s)
            local tabs = Tabs(f)
            return tabs and InBank(tabs, s.id) >= s.had + s.n
        end,
        done = function(job, why)
            if #job.moved > 0 then Say(("Put in %s: %s."):format(Place(f), Names(job.moved))) end
            if why and (why ~= "the window closed" or job.now) then Say("Stopped putting things in the bank: " .. why .. ".") end
        end,
    })
end

local function BankButton(f)
    if f.open and f:Opt("how") == "BUTTON" then
        Above(f, "Put marked items away", "Puts what you marked for the bank in it, one stack after another.",
            function() Deposit(f, true) end, "ConvrgeForeverBank", "EUI_BankFrame", "BankFrame")
    elseif f.button then f.button:Hide() end
end

bank = CF:NewFeature("loot", {
    key = "bankMarks", label = "Mark for the bank", page = "bank",
    tip = "Alt-right-click an item in your bags to mark it for the bank, and put everything marked away when you're there. "
        .. "Quest items are always left in your bags.",
    options = {
        { key = "how", label = "Put it away", kind = "choice", choices = { { "BUTTON", "With a button at the bank" }, { "AUTO", "When you open the bank" } },
          default = "BUTTON" },
        { key = "where", label = "Goes in", kind = "choice", choices = { { "CHARACTER", "This character's bank" }, { "ACCOUNT", "Warband bank" } },
          default = "CHARACTER", tip = "The Warband bank only works where the game lets you use it." },
        { key = "click", label = "Mark with", kind = "choice", choices = CLICKS, default = "RIGHT",
          tip = "With the same click as Mark junk, an item goes from junk to bank to no mark." },
        { key = "scope", label = "New marks count for", kind = "choice", choices = SCOPES, default = "ACCOUNT" },
        { key = "icon", label = "Small mark on items in your bags", default = true },
        { key = "tooltip", label = "Say so in the tooltip", default = true },
        { label = "Marked by themselves (Alt-right-click makes an exception):", kind = "note" },
        { key = "goods", label = "Trade goods", default = false },
        { key = "consumables", label = "Food, potions and other consumables", default = false },
        { key = "recipes", label = "Recipes", default = false },
        { key = "gems", label = "Gems", default = false },
        { label = "See what you marked", kind = "button", width = 150, click = function() ListWindow("bank", "Marked for the bank"):Open() end },
        ClearButton("bank", "bank"),
    },
    events = {
        BANKFRAME_OPENED = function(f)
            f.open, f.visit = true, {}
            local visit = f.visit
            f:After(0.1, function() if f.visit == visit then BankButton(f) end end)     -- once the window is there
            f:After(1, function() if f.open and f.visit == visit and f:Opt("how") == "AUTO" then Deposit(f) end end)
        end,
        BANKFRAME_CLOSED = function(f)
            f.open = nil
            if f.job then Finish(f, "the window closed") end
            BankButton(f)
        end,
    },
    Enable = function(f) f.open, f.job, f.told = nil, nil, nil; Setup(f, "bank") end,
    Changed = function(f, key)
        if key == "where" and f.job then Finish(f, "you picked another bank") end
        BankButton(f)
        Marks.Repaint()
    end,
    Disable = function(f)
        f.open, f.job = nil, nil
        if f.button then f.button:Hide() end
        Marks.Repaint()
    end,
})

---------------------------------------------------------------------------
-- The mail: only the marks, Mail.lua does the sending
---------------------------------------------------------------------------
CF:NewFeature("loot", {
    key = "mailMarks", label = "Mark for the mail", page = "bank", group = "Mail",
    tip = "Alt-right-click an item in your bags to mark it for the mail, so it's easy to find when you send things. "
        .. "Marking sends nothing by itself.",
    options = {
        { key = "click", label = "Mark with", kind = "choice", choices = CLICKS, default = "RIGHT",
          tip = "Kinds of marks that share a click take turns: junk, bank, mail, no mark." },
        { key = "scope", label = "New marks count for", kind = "choice", choices = SCOPES, default = "ACCOUNT" },
        { key = "icon", label = "Small mark on items in your bags", default = true },
        { key = "tooltip", label = "Say so in the tooltip", default = true },
        { label = "See what you marked", kind = "button", width = 150, click = function() ListWindow("mail", "Marked for the mail"):Open() end },
        ClearButton("mail", "mail"),
    },
    Enable = function(f) Setup(f, "mail") end,
    Changed = Marks.Repaint,
    Disable = Marks.Repaint,
})
