-- Bag Windows: the sections items are shown in, and the player's own.
--
--   G.Sections()                  { { key, label, folded }, ... } in the player's order, without the hidden ones. The
--                                 same table until something changes: don't write into it
--   G.SectionOf(item)             the key of its section (an item from G.Item)
--   G.Folded(key), G.SetFolded(key, on)      also for keys that aren't sections, like "empty"
--   G.HeaderClick(key, button, header)       a click on a title: folds it, or its menu with the right button
--   G.DropOnSection(key, itemID)  one of the player's own: the item belongs there from now on; any other: it's
--                                 taken out of the player's own ones
--   G.NewSectionClick()           a new section, with what the cursor holds in it
--   G.ClearRecent()               nothing is recent any more
--   G.SectionGroup(item)          a number that puts the same kinds together, for sorting
--
-- Saved in db.sections = { order = { key, ... }, hidden = { [key] = true }, own = { { key, name, items = { [itemID] = true } }, ... } }
-- and char.folded[key] = true. An item in a hidden section goes to "other". Data, not settings: not part of a profile.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local W, Plain = CF.W, CF.Plain

local function Say(msg) CF.Print(msg, M.title) end

---------------------------------------------------------------------------
-- The built-in ones
---------------------------------------------------------------------------
local CONSUMABLE, CONTAINER, WEAPON, GEM, ARMOR, REAGENT, PROJECTILE, TRADE, RECIPE, QUIVER, QUEST, KEY = 0, 1, 2, 3, 4, 5, 6, 7, 9, 11, 12, 13
local FOOD = 5
local LAST = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4

-- Trade goods by the game's own subclasses.
local GOODS = { [1] = "engineering", [2] = "engineering", [3] = "engineering", [4] = "gems", [5] = "cloth", [6] = "leather", [7] = "metal",
    [8] = "cooking", [9] = "herbs", [12] = "enchanting", [16] = "inscription" }

-- In the order they start in
local BUILT = {
    { "recent", "New" }, { "quest", "Quest" }, { "sets", "Gear sets" }, { "boe", "Binds when equipped" }, { "gear", "Gear" },
    { "consumables", "Potions & consumables" }, { "food", "Food & drink" }, { "ammo", "Ammo" },
    { "cloth", "Cloth" }, { "leather", "Leather" }, { "metal", "Metal & stone" }, { "herbs", "Herbs" }, { "cooking", "Cooking" },
    { "enchanting", "Enchanting" }, { "engineering", "Engineering" }, { "gems", "Gems" }, { "inscription", "Inscription" },
    { "goods", "Other trade goods" }, { "recipes", "Recipes" }, { "keys", "Keys" }, { "bags", "Bags" }, { "other", "Other" }, { "junk", "Junk" },
}
local LABEL, RANK = {}, {}
for i, s in ipairs(BUILT) do LABEL[s[1]], RANK[s[1]] = s[2], i end

local feature
local recent = {}               -- [itemID] = true, this session

local function Kind(i)
    local class, sub = i.class, i.sub
    if i.quest or class == QUEST or i.bind == 4 then return "quest" end
    if i.junk or CF.Loot and CF.Loot.Marks and CF.modules.loot.running and CF.Loot.Marks.Get("junk", i.id) then return "junk" end
    if class == WEAPON or class == ARMOR then
        if i.set then return "sets" end
        if i.equip then return i.bind == 2 and not i.bound and "boe" or "gear" end
        return "other"
    elseif class == CONSUMABLE then return sub == FOOD and "food" or "consumables"
    elseif class == PROJECTILE then return "ammo"
    elseif class == RECIPE then return "recipes"
    elseif class == KEY then return "keys"
    elseif class == CONTAINER or class == QUIVER then return "bags"
    elseif class == TRADE then return GOODS[sub] or "goods"
    elseif class == GEM then return "gems"
    elseif class == REAGENT then return "goods" end
    return "other"
end

function G.SectionGroup(item) return RANK[Kind(item)] * 100 + (item.sub or 0) end

---------------------------------------------------------------------------
-- What the player made of them
---------------------------------------------------------------------------
local cached, ownOf             -- the list, and [itemID] = key of an own section

local function Data()
    local d = M.db.sections
    if type(d) ~= "table" then d = {}; M.db.sections = d end
    d.order, d.hidden, d.own = d.order or {}, d.hidden or {}, d.own or {}
    return d
end
local function Folds() M.char.folded = M.char.folded or {}; return M.char.folded end

local function Own(key)
    for i, s in ipairs(Data().own) do if s.key == key then return s, i end end
end
local function Label(key)
    local own = Own(key)
    return own and own.name or LABEL[key]
end

-- Every key once: the player's order, and what that doesn't know where it would be by default.
local function Order()
    local d, list, seen = Data(), {}, {}
    for _, key in ipairs(d.order) do
        if not seen[key] and Label(key) then list[#list + 1], seen[key] = key, true end
    end
    for i = #d.own, 1, -1 do
        local key = d.own[i].key
        if not seen[key] then table.insert(list, 1, key); seen[key] = true end
    end
    for i, s in ipairs(BUILT) do
        if not seen[s[1]] then
            local at = 1                        -- after the one that comes before it, which is in the list by now
            for n, key in ipairs(list) do if i > 1 and key == BUILT[i - 1][1] then at = n + 1 end end
            table.insert(list, at, s[1])
            seen[s[1]] = true
        end
    end
    return list
end

local function Changed()
    cached, ownOf = nil, nil
    if G.Redo then G.Redo() end
end

function G.Folded(key) return Folds()[key] == true or nil end
function G.SetFolded(key, on)
    Folds()[key] = on and true or nil
    Changed()
end

function G.Sections()
    if not cached then
        cached = {}
        local hidden = Data().hidden
        for _, key in ipairs(Order()) do
            local own = Own(key)
            -- An own section stays in sight while it's empty, so things can be dropped on it.
            if not hidden[key] or key == "other" then
                cached[#cached + 1] = { key = key, label = Label(key), folded = G.Folded(key), keep = own and true or nil }
            end
        end
    end
    return cached
end

function G.SectionOf(item)
    local d = Data()
    if not ownOf then
        ownOf = {}
        for _, s in ipairs(d.own) do for id in pairs(s.items) do ownOf[id] = s.key end end
    end
    local mine = feature.active and feature:Opt("recent") and item.bag and item.bag >= 0 and item.bag <= LAST       -- not what's in the bank
    if mine and item.new then recent[item.id] = true end
    if mine and recent[item.id] and not d.hidden.recent then return "recent" end
    local key = ownOf[item.id]
    if not key or d.hidden[key] then key = Kind(item) end
    return d.hidden[key] and "other" or key
end

function G.ClearRecent()
    local any = next(recent) ~= nil
    wipe(recent)
    if C_NewItems and C_NewItems.RemoveNewItem then
        for bag = 0, LAST do
            for slot = 1, G.Slots(bag) do
                local item = G.Item(bag, slot)
                if item and item.new then any = true; C_NewItems.RemoveNewItem(bag, slot); G.Dirty(bag, slot) end
            end
        end
    end
    if any then Changed() end
end
G.OnClose(function() if not feature.active or feature:Opt("clearOnClose") then G.ClearRecent() end end)

---------------------------------------------------------------------------
-- Changing them
---------------------------------------------------------------------------
local function Tidy(name) return strtrim(((name or ""):gsub("[%c|]+", " "))):sub(1, 40) end

local function Create(name, id)
    name = Tidy(name)
    if name == "" then return "It needs a name." end
    local d = Data()
    for _, s in ipairs(d.own) do if s.name:lower() == name:lower() then return "There's one called that already." end end
    d.nextOwn = (d.nextOwn or 0) + 1
    local key = "own" .. d.nextOwn
    d.order = Order()
    table.insert(d.order, 1, key)
    d.own[#d.own + 1] = { key = key, name = name, items = {} }
    if id then G.DropOnSection(key, id) else Changed() end
end

function G.DropOnSection(key, id)
    if type(id) ~= "number" then return end
    local to = Own(key)
    local name = W.ItemName(id)
    if key == "recent" or key == "empty" or key == "all" or key:find("^bag:") then return end
    local was
    for _, s in ipairs(Data().own) do if s.items[id] then was = s; s.items[id] = nil end end
    if to then
        to.items[id] = true
        recent[id] = nil
        if was ~= to then Say(("%s goes to %s."):format(name, to.name)) end
    elseif was then Say(("%s isn't in %s any more."):format(name, was.name))
    else Say(("%s is filled by the game's item types. Make a section of your own with + Section."):format(Label(key) or "That section")) end
    Changed()
end

local function AskName(title, text, onName)
    local box = W.TextBox(title, "Type a name.", text, onName)
    box.ok.text:SetText("OK")
end

function G.NewSectionClick()
    local kind, id = GetCursorInfo()
    id = kind == "item" and type(Plain(id)) == "number" and id or nil
    if id then ClearCursor() end
    AskName("New section", "", function(name) return Create(name, id) end)
end

local function Shift(key, by)
    local list = Order()
    local hidden = Data().hidden
    for i, k in ipairs(list) do
        if k == key then
            local j = i + by
            while list[j] and hidden[list[j]] do j = j + by end
            if list[j] then
                table.remove(list, i)
                table.insert(list, j, key)
                Data().order = list
                Changed()
            end
            return
        end
    end
end

local function Hide(key, on)
    if key == "other" then return Say("Other stays: it's where everything goes that has no other place.") end
    Data().hidden[key] = on and true or nil
    Changed()
end

local function Remove(key)
    local s = Own(key)
    if not s then return end
    W.Confirm(("Remove the section %s? Its items go back to their kinds."):format(s.name), "Remove", function()
        local _, i = Own(key)
        if i then table.remove(Data().own, i) end
        Data().hidden[key] = nil
        Changed()
    end)
end

local function Rename(key)
    local s = Own(key)
    AskName("Rename " .. s.name, s.name, function(name)
        name = Tidy(name)
        if name == "" then return "It needs a name." end
        s.name = name
        Changed()
    end)
end

function G.HeaderClick(key, button, header)
    if button ~= "RightButton" then
        if key == "recent" and not G.Folded(key) then return G.ClearRecent() end
        return G.SetFolded(key, not G.Folded(key))
    end
    if not LABEL[key] and not Own(key) or not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(header, function(_, root)
        root:CreateTitle(Label(key))
        root:CreateButton(G.Folded(key) and "Unfold" or "Fold", function() G.SetFolded(key, not G.Folded(key)) end)
        root:CreateButton("Move up", function() Shift(key, -1) end)
        root:CreateButton("Move down", function() Shift(key, 1) end)
        if key ~= "other" then root:CreateButton("Hide", function() Hide(key, true) end) end
        if Own(key) then
            root:CreateButton("Rename", function() Rename(key) end)
            root:CreateButton("Remove", function() Remove(key) end)
        end
    end)
end

---------------------------------------------------------------------------
-- A list to order and hide them in
---------------------------------------------------------------------------
local editor
local function OpenEditor()
    local f = editor
    if not f then
        f = CreateFrame("Frame", "ConvrgeForeverBagSections", UIParent, "BackdropTemplate")
        editor = f
        f:SetSize(420, 440)
        f:SetPoint("CENTER")
        f:SetFrameStrata("DIALOG")
        f:SetClampedToScreen(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
        f:Hide()
        tinsert(UISpecialFrames, "ConvrgeForeverBagSections")
        local title = W.Text(f, 16, 1, 1, 1, "title")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText("Sections")
        f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
        f.close:SetPoint("TOPRIGHT", -8, -8)
        f.list = W.List(f, { { 200, "LEFT", flex = true }, { 80, "LEFT" }, { 60, "RIGHT" } }, 20, 15)
        f.list:SetPoint("TOPLEFT", 14, -40)
        f.list:SetPoint("BOTTOMRIGHT", -14, 44)
        local x = 14
        local function Add(label, width, fn)
            local b = W.Button(f, label, width, 22, function() fn(); f:Refresh() end)
            b:SetPoint("BOTTOMLEFT", x, 12)
            x = x + width + 6
        end
        Add("Up", 40, function() if f.pick then Shift(f.pick, -1) end end)
        Add("Down", 50, function() if f.pick then Shift(f.pick, 1) end end)
        Add("Show / hide", 86, function() if f.pick then Hide(f.pick, not Data().hidden[f.pick]) end end)
        Add("Rename", 64, function() if Own(f.pick) then Rename(f.pick) end end)
        Add("Remove", 64, function() if Own(f.pick) then Remove(f.pick) end end)
        Add("New", 46, function() G.NewSectionClick() end)
        function f:Refresh()
            local rows = {}
            for _, key in ipairs(Order()) do
                local own, n = Own(key), 0
                for _ in pairs(own and own.items or {}) do n = n + 1 end
                rows[#rows + 1] = { mark = self.pick == key, onClick = function() self.pick = key; self:Refresh() end,
                    cols = { Label(key), own and n .. (n == 1 and " item" or " items") or "", Data().hidden[key] and W.C(W.GREY, "hidden") or "" } }
            end
            self.list:SetData(rows)
        end
        local change = Changed
        Changed = function() change(); if f:IsShown() then f:Refresh() end end
    end
    f:Refresh()
    f:Show()
    W.ApplySkin(f)
end
G.Command("sections", function() OpenEditor() end, "/cf bags sections")

feature = CF:NewFeature("bags", {
    key = "sections", page = "sections", group = "Sections", label = "What's new, in a section of its own",
    tip = "What you picked up lately stays together at the top until you close your bags or click the title. "
        .. "Click any title to fold it, right-click it to move, hide or rename it. Drop an item on + Section in the bag window for one of your own.",
    options = {
        { key = "recent", label = "Show new items on their own", default = true },
        { key = "clearOnClose", label = "Forget them when the bags close", default = true },
        { label = "Order and hide sections", kind = "button", width = 170, click = function() OpenEditor() end },
    },
    Enable = Changed,
    Changed = Changed,
    Disable = function() wipe(recent); Changed() end,
})
