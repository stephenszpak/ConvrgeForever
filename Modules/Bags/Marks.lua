-- Bag windows: item level, "BoE", a coin and a padlock on items in the bags, and what the padlock does.
--
--   G.Locked(bag, slot)            the player wants this item to stay in this slot (sorting leaves it there)
--   G.SetLocked(bag, slot, on)     the same as a click in the padlock's menu
--   G.WouldSell(bag, slot)         one of our junk sellers would sell it; they are asked, there are no rules here
--
-- Two things can be locked, and they're not the same: an item (never sold, mailed, banked or destroyed by us) is
-- CF.Protect's keep list, for every copy on every character; a slot is saved per character in
-- char.locked["bag:slot"] = itemID and forgotten once something else is in it.
--
-- The marks are frames of ours on the buttons of our windows, the game's bags and EllesmereUI's, kept in our own table:
-- nothing is written into a button that isn't ours.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local W, D, Plain = CF.W, CF.Display, CF.Plain

local OVERLAY = "ConvrgeForeverBagMarks"
local COIN, LOCK = "Interface\\MoneyFrame\\UI-GoldIcon", "bankslot-icon-lock"
local WEAPON, ARMOR = 2, 4
local ON_EQUIP = 2                          -- G.Item's bind for bind on equip

local level, boe, coin, padlock             -- the features
local marks = setmetatable({}, { __mode = "k" })        -- [button] = { place, bag, slot, over, mark = our frame }
local hooked = {}
local style = 0

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end
local function Name(id, link)
    link = Plain(link)
    return type(link) == "string" and link ~= "" and link or W.ItemName(id)
end

---------------------------------------------------------------------------
-- Slots that stay as they are
---------------------------------------------------------------------------
local LAST_BAG = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
local function Locks()
    M.char.locked = M.char.locked or {}
    return M.char.locked
end

function G.Locked(bag, slot)
    if not padlock.active then return false end
    local id = Locks()[bag .. ":" .. slot]
    return id ~= nil and id == Num(C_Container.GetContainerItemID(bag, slot))
end

local Repaint
function G.SetLocked(bag, slot, on)
    local id = Num(C_Container.GetContainerItemID(bag, slot))
    if not id then return end
    Locks()[bag .. ":" .. slot] = on and id or nil
    Repaint()
end

-- Only slots that can be read right now: bags right after login and the bank away from it look empty.
local bankOpen, readable
local function Forget()
    if not readable then return end
    local list = Locks()
    for at, id in pairs(list) do
        local bag, slot = at:match("^(%-?%d+):(%d+)$")
        bag, slot = tonumber(bag), tonumber(slot)
        if not bag then list[at] = nil
        elseif bag <= LAST_BAG or bankOpen then
            local size = C_Container.GetContainerNumSlots(bag) or 0
            local now = C_Container.GetContainerItemID(bag, slot)
            if size > 0 and not CF.IsSecret(now) and now ~= id then list[at] = nil end
        end
    end
end

---------------------------------------------------------------------------
-- What to show
---------------------------------------------------------------------------
function G.WouldSell(bag, slot)
    local marked, junk = CF.Loot and CF.Loot.Marks, CF.QoL and CF.QoL.IsJunk
    if marked and marked.Sells and marked.Sells(bag, slot) then return true end
    local info = junk and C_Container.GetContainerItemInfo(bag, slot)
    return info and junk(info, bag, slot) or false
end

-- Which worn slots an item could go in. A second weapon only counts while there is one.
local WORN = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
    INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
    INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
    INVTYPE_WEAPON = { 16, 17, true }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 },
    INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local worn = {}         -- [equip type] = the lowest item level worn there, false = can't be read; wiped when gear changes
local function Worn(equip)
    if worn[equip] ~= nil then return worn[equip] end
    local slots, low = WORN[equip], nil
    if not slots then return false end
    for i, slot in ipairs(slots) do
        if type(slot) == "number" then
            local link = Plain(GetInventoryItemLink("player", slot))
            local its = link and Num((C_Item.GetDetailedItemLevelInfo(link)))
            if link and not its then return false end               -- still loading: asked again next time
            if not link and slots[3] and i == 2 then its = nil else its = its or 0 end
            if its and (not low or its < low) then low = its end
        end
    end
    worn[equip] = low
    return low
end

local function LevelColor(item)
    local how = level:Opt("color")
    if how == "QUALITY" and C_Item.GetItemQualityColor then
        local r, g, b = C_Item.GetItemQualityColor(item.quality or 1)
        if r then return r, g, b end
    elseif how == "WORN" then
        local mine = Worn(item.equip)
        if mine and item.level > mine then return 0.4, 1, 0.4 end
        if mine and item.level < mine then return 1, 0.45, 0.45 end
    end
    return 1, 1, 1
end

-- Mark junk of Loot & Bags puts its own coin on what's marked: one is enough.
local function CoinThere(id)
    local f = CF:Feature("loot", "junkMarks")
    return f and f.active and f:Opt("icon") and CF.Loot.Marks.Get("junk", id) or false
end

---------------------------------------------------------------------------
-- The marks
---------------------------------------------------------------------------
local function On(f, place) return f.active and (place == "ours" or f:Opt(place)) or false end
local function Any(place)
    for _, f in ipairs({ level, boe, coin, padlock }) do if On(f, place) then return true end end
    return false
end

local function NewMark(over)
    local m = CreateFrame("Frame", nil, over)
    m:SetAllPoints(over)
    m:EnableMouse(false)
    m.level = m:CreateFontString(nil, "OVERLAY")
    m.boe = m:CreateFontString(nil, "OVERLAY")
    m.boe:SetTextColor(0.5, 0.9, 1)
    m.coin = m:CreateTexture(nil, "OVERLAY")
    m.coin:SetTexture(COIN)
    m.coin:SetSize(12, 12)
    m.lock = m:CreateTexture(nil, "OVERLAY")
    m.lock:SetAtlas(LOCK)
    m.lock:SetSize(14, 14)
    return m
end

local CORNERS = { BOTTOMRIGHT = { -2, 2 }, TOPLEFT = { 2, -2 }, BOTTOM = { 0, 2 } }
local function Place(m)
    local look = D.Look()
    D.SetFont(m.level, look, level:Opt("size") or 12, "OUTLINE")
    D.SetFont(m.boe, look, 10, "OUTLINE")
    for _, k in ipairs({ "level", "boe", "coin", "lock" }) do m[k]:ClearAllPoints() end
    local at = CORNERS[level:Opt("corner")] and level:Opt("corner") or "BOTTOMRIGHT"
    m.level:SetPoint(at, m, at, CORNERS[at][1], CORNERS[at][2])
    m.boe:SetPoint("LEFT", m, "LEFT", 2, 0)
    m.coin:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", 2, 2)
    local lockAt = at == "TOPLEFT" and "TOP" or "TOPLEFT"
    m.lock:SetPoint(lockAt, m, lockAt, 0, 0)
end

local function Paint(button, bag, slot, place, over)
    local e = marks[button]
    local item = bag and slot and slot > 0 and Any(place) and G.Item(bag, slot)
    local id = item and Num(item.id)
    if not id then
        if e then e.bag = nil; if e.mark then e.mark:Hide() end end
        return
    end
    if not e then e = {}; marks[button] = e end
    e.bag, e.slot, e.place, e.over = bag, slot, place, over or button

    local class = Num(item.class)
    local gear = (class == WEAPON or class == ARMOR) and WORN[item.equip] ~= nil
    local its, quality = Num(item.level), Num(item.quality) or 0
    local showLevel = gear and its and its > 1 and On(level, place) and quality >= level:Opt("quality")
    local showBoe = gear and On(boe, place) and quality >= boe:Opt("quality") and item.bind == ON_EQUIP and not item.bound
    local kept = On(padlock, place) and CF.Protect.Kept(id)
    local stays = On(padlock, place) and G.Locked(bag, slot)
    local showCoin = On(coin, place) and not CoinThere(id) and G.WouldSell(bag, slot)
    if not (showLevel or showBoe or kept or stays or showCoin) then if e.mark then e.mark:Hide() end return end

    if not e.mark then e.mark = NewMark(e.over); e.style = nil end
    local m = e.mark
    if e.style ~= style then e.style = style; Place(m) end
    m:SetFrameLevel(e.over:GetFrameLevel() + 6)
    m.level:SetShown(showLevel or false)
    if showLevel then
        m.level:SetText(its)
        m.level:SetTextColor(LevelColor(item))
    end
    m.boe:SetShown(showBoe or false)
    if showBoe then m.boe:SetText("BoE") end
    m.coin:SetShown(showCoin or false)
    m.lock:SetShown(kept or stays or false)
    -- Gold: never sold. Blue: only held in its slot.
    if kept then m.lock:SetVertexColor(1, 1, 1) elseif stays then m.lock:SetVertexColor(0.45, 0.75, 1) end
    m:Show()
end

local function PaintOurs()
    G.EachButton(function(button, bag, slot) Paint(button, bag, slot, "ours") end)
end

local function PaintFrame(frame)
    if not (frame.IsShown and frame:IsShown() and frame.EnumerateValidItems) then return end
    for _, button in frame:EnumerateValidItems() do Paint(button, button:GetBagID(), button:GetID(), "game") end
end

local function GameBags()
    local list = { ContainerFrameCombinedBags }
    for i = 1, NUM_CONTAINER_FRAMES or 13 do list[#list + 1] = _G["ContainerFrame" .. i] end
    return list
end

local function Theirs()
    local bags = _G.EUI_Bags
    if type(bags) ~= "table" or not (bags.RegisterItemOverlayIcon and bags.UnregisterItemOverlayIcon) then return end
    local on = Any("eui")
    if on and not hooked.eui then
        hooked.eui = true
        bags.RegisterItemOverlayIcon(OVERLAY, function(button, data)
            CF.Try("bag marks", Paint, button, Num(data.bag), Num(data.slot), "eui", button._textOverlay or button)
        end)
        if bags.RefreshInventory and bags.IsVisible and bags:IsVisible() and not InCombatLockdown() then bags:RefreshInventory() end
    elseif not on and hooked.eui then
        hooked.eui = nil
        bags.UnregisterItemOverlayIcon(OVERLAY)
    end
end

-- Everything at once. Several things ask for it in a row, so it's done once, a moment later.
local soon
function Repaint()
    if soon then return end
    soon = true
    C_Timer.After(0.05, function()
        soon = nil
        local game = Any("game")
        for _, frame in pairs(GameBags()) do
            if game and not hooked[frame] and type(frame.UpdateItems) == "function" then
                hooked[frame] = true
                hooksecurefunc(frame, "UpdateItems", function(self) if Any("game") then CF.Try("bag marks", PaintFrame, self) end end)
            end
            if game then CF.Try("bag marks", PaintFrame, frame) end
        end
        CF.Try("bag marks", Theirs)
        if Any("ours") then CF.Try("bag marks", PaintOurs) end
        for button, e in pairs(marks) do
            if e.bag and (e.place ~= "ours" and button:IsVisible() or not Any(e.place)) then
                CF.Try("bag marks", Paint, button, e.bag, e.slot, e.place, e.over)
            end
        end
    end)
end
G.OnDraw(function() if Any("ours") then CF.Try("bag marks", PaintOurs) end end)

local ready
local function Setup()
    style = style + 1
    if not ready then
        ready = true
        W.OnSkinChanged(function() style = style + 1; Repaint() end)
        CF.Protect.OnChange(function() if padlock.active or coin.active then Repaint() end end)
        if CF.Loot and CF.Loot.Marks then CF.Loot.Marks.OnChange(function() if coin.active then Repaint() end end) end
    end
    Repaint()
end

local QUALITY = { { 0, "Poor" }, { 1, "Common" }, { 2, "Uncommon" }, { 3, "Rare" }, { 4, "Epic" } }
local function Places(list, eui)
    list[#list + 1] = { label = "Always in our own windows, and also in:", kind = "note" }
    list[#list + 1] = { key = "game", label = "The game's bags", default = true }
    list[#list + 1] = { key = "eui", label = "EllesmereUI's bags and bank", default = eui }
    return list
end

level = CF:NewFeature("bags", {
    key = "itemLevel", label = "Item level", page = "marks",
    tip = "The item level as a number on weapons and armor.",
    options = Places({
        { key = "color", label = "Color", kind = "choice", default = "QUALITY",
          choices = { { "QUALITY", "By quality" }, { "WORN", "Against what you wear" }, { "WHITE", "White" } },
          tip = "Against what you wear: green is higher than what's in that slot now, red is lower. It's only the number, not whether the item is better for you." },
        { key = "quality", label = "From quality", kind = "choice", choices = QUALITY, default = 1 },
        { key = "corner", label = "Where", kind = "choice", default = "BOTTOMRIGHT",
          choices = { { "BOTTOMRIGHT", "Bottom right" }, { "BOTTOM", "Bottom" }, { "TOPLEFT", "Top left" } } },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 18, step = 1, big = 2, default = 12 },
    }, false),
    events = {
        PLAYER_EQUIPMENT_CHANGED = function(f) wipe(worn); if f:Opt("color") == "WORN" then Repaint() end end,
        GET_ITEM_INFO_RECEIVED = function() Repaint() end,
    },
    Enable = function() wipe(worn); Setup() end,
    Changed = Setup,
    Disable = function() Repaint() end,
})

boe = CF:NewFeature("bags", {
    key = "boeMark", label = "Not bound yet", page = "marks",
    tip = "\"BoE\" on gear that binds when you put it on and still can be sold or given away.",
    options = Places({
        { key = "quality", label = "From quality", kind = "choice", choices = QUALITY, default = 2 },
    }, true),
    events = { GET_ITEM_INFO_RECEIVED = function() Repaint() end },
    Enable = Setup, Changed = Setup, Disable = function() Repaint() end,
})

coin = CF:NewFeature("bags", {
    key = "junkCoin", label = "Coin on junk", page = "marks",
    tip = "A small coin on what would be sold as junk: grey items as Sell junk at vendors (Everyday) does it, and what you marked with Mark junk (Loot & Bags) "
        .. "while that's on. What's protected never carries one. Selling is up to those two; this only shows it.",
    options = Places({}, true),
    events = {
        GET_ITEM_INFO_RECEIVED = function() Repaint() end,
        QUEST_LOG_UPDATE = function(f)              -- fires a lot; what a quest asks for is protected
            if f.quests then return end
            f.quests = true
            f:After(2, function() f.quests = nil; Repaint() end)
        end,
    },
    Enable = function(f) f.quests = nil; Setup() end, Changed = Setup, Disable = function() Repaint() end,
})

---------------------------------------------------------------------------
-- The padlock
---------------------------------------------------------------------------
local function Keep(id, link, on)
    CF.Protect.Keep(id, on)
    Say(on and Name(id, link) .. " is locked: we never sell, mail, bank or destroy it, on any character."
        or Name(id, link) .. " isn't locked any more.")
end

local function Menu(bag, slot, id, link)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return Keep(id, link, not CF.Protect.Kept(id)) end
    MenuUtil.CreateContextMenu(UIParent, function(_, root)
        root:CreateTitle(Name(id, link))
        root:CreateCheckbox("Never sell, mail, bank or destroy it", function() return CF.Protect.Kept(id) end,
            function() Keep(id, link, not CF.Protect.Kept(id)) end)
        root:CreateCheckbox("Stays in this slot when sorting", function() return G.Locked(bag, slot) end,
            function()
                if Num(C_Container.GetContainerItemID(bag, slot)) == id then G.SetLocked(bag, slot, not G.Locked(bag, slot)) end
            end)
    end)
end

-- The game's bags do nothing with a right-click while only Ctrl is held. Alt is taken by Loot & Bags' marks,
-- Shift by the game, Ctrl and Alt together by The market.
local function HookClicks()
    if hooked.clicks or type(HandleModifiedItemClick) ~= "function" then return end
    hooked.clicks = true
    hooksecurefunc("HandleModifiedItemClick", function(_, where)
        local does = padlock.active and padlock:Opt("click")
        if not does or does == "NONE" or not IsControlKeyDown() or IsAltKeyDown() or IsShiftKeyDown() or CursorHasItem() then return end
        if (GetMouseButtonClicked and GetMouseButtonClicked()) ~= "RightButton" then return end
        if type(where) ~= "table" or not where.GetBagAndSlot then return end
        local bag, slot = where:GetBagAndSlot()
        if not (bag and slot) then return end
        local info = C_Container.GetContainerItemInfo(bag, slot)
        local id = info and Num(info.itemID)
        if not id then return end
        if does == "KEEP" then CF.Try("padlock", Keep, id, info.hyperlink, not CF.Protect.Kept(id))
        elseif does == "STAY" then CF.Try("padlock", G.SetLocked, bag, slot, not G.Locked(bag, slot))
        else CF.Try("padlock", Menu, bag, slot, id, info.hyperlink) end
    end)
end

padlock = CF:NewFeature("bags", {
    key = "padlock", label = "Padlock", page = "marks",
    tip = "Ctrl-right-click an item in your bags to lock it. A gold padlock: our own tools never sell, mail, bank or destroy it, whatever they're set to. "
        .. "A blue one: it stays in its slot when we sort.",
    options = Places({
        { key = "click", label = "Ctrl-right-click", kind = "choice", default = "MENU",
          choices = { { "MENU", "Asks which" }, { "KEEP", "Gold: never sold" }, { "STAY", "Blue: stays put" }, { "NONE", "Off" } } },
        { key = "stopDelete", label = "Stop me from throwing locked items away", default = true,
          tip = "When the game asks whether to destroy a gold-locked item, it goes back to its slot instead." },
        { label = "It can't stop what you do by hand: a right-click at a vendor still sells a locked item, and the game's own \"sell all junk\" and other addons "
            .. "don't know the padlock.", kind = "note" },
        { label = "Unlock every slot (blue)", kind = "button", width = 170, click = function()
            wipe(Locks()); Repaint(); Say("No slot is locked any more.")
        end },
    }, true),
    events = {
        BAG_UPDATE_DELAYED = Forget,
        BANKFRAME_OPENED = function(f)
            -- The bank's contents arrive a moment later.
            f:After(3, function() bankOpen = not f.shut end)
            f.shut = nil
        end,
        BANKFRAME_CLOSED = function(f) bankOpen, f.shut = nil, true end,
        PLAYER_ENTERING_WORLD = function(f)
            readable = nil
            f:After(5, function() readable = true end)
        end,
        DELETE_ITEM_CONFIRM = function(f, _, _, _, _, guid)
            if not f:Opt("stopDelete") then return end
            local kind, id, link = GetCursorInfo()
            guid = Plain(guid)
            if kind ~= "item" then id, link = guid and C_Item.GetItemIDByGUID and C_Item.GetItemIDByGUID(guid), nil end
            id = Num(id)
            if not id or not CF.Protect.Kept(id) then return end
            ClearCursor()       -- the game's question goes away by itself once nothing is on the cursor
            Say(Name(id, link) .. " is locked. Ctrl-right-click it first if you really want to throw it away.")
        end,
    },
    Enable = function(f)
        bankOpen, readable = nil, nil
        f:After(5, function() readable = true end)
        HookClicks()
        Setup()
    end,
    Changed = Setup,
    Disable = function() Repaint() end,
})
