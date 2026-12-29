-- before: ConvrgeForeverDB = { modules = { loot = true, stash = false, consumes = false, turnin = false } }
-- Bag space, destroying an item and the keep list.
local CF = CF_NS
local function F(k) return CF:Feature("loot", k) end
local function Said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
    return false
end

-- { name, quality, vendor price, class, subclass, equip, required level, stack size }
local items = {
    [10] = { "Broken Fang", 0, 5, 15, 0, "", 0, 20 }, [11] = { "Linen Cloth", 1, 13, 7, 5, "", 0, 20 },
    [12] = { "Old Bread", 1, 1, 0, 5, "", 5, 20 }, [13] = { "Green Axe", 2, 900, 2, 0, "INVTYPE_WEAPON", 20, 1 },
    [14] = { "Letter", 1, 1, 12, 0, "", 0, 1 }, [15] = { "Trinket Box", 1, 0, 15, 0, "", 0, 1 }, [16] = { "Shiny Rock", 0, 5000, 15, 0, "", 0, 1 },
}
C_Item.GetItemInfo = function(id)
    local i = items[id]
    if i then return i[1], "[" .. i[1] .. "]", i[2], 10, i[7], "", "", i[8], i[6], 1, i[3], i[4], i[5] end
end
C_Item.GetItemInfoInstant = function(id) local i = items[id]; if i then return id, "", "", i[6], 1, i[4], i[5] end end

local SIZE = 4
local bags, cursor, deleted, grab = {}, nil, {}, nil
C_Container.GetContainerNumSlots = function(b) return b == 0 and SIZE or 0 end
C_Container.GetContainerNumFreeSlots = function(b)
    local n = b == 0 and SIZE or 0
    if b == 0 then for _ in pairs(bags) do n = n - 1 end end
    return n, 0
end
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bags[s]
    return i and { itemID = i[1], stackCount = i[2] or 1, quality = i.quality or items[i[1]][2], isBound = i.bound, isLocked = i.locked or false,
        hasNoValue = items[i[1]][3] == 0, hasLoot = false, hyperlink = "[" .. items[i[1]][1] .. "]" }
end
C_Container.PickupContainerItem = function(_, s)
    if cursor then
        local to, from = bags[s], bags[cursor.slot]
        if to and to ~= from and to[1] == from[1] then
            local move = math.min(from[2], items[to[1]][8] - to[2])
            to[2], from[2] = to[2] + move, from[2] - move
            if from[2] == 0 then bags[cursor.slot] = nil end
        end
        if from then from.locked = nil end
        cursor = nil
    else
        local at = grab or s
        cursor = { id = bags[at][1], slot = at }
        bags[at].locked = true
    end
end
function GetCursorInfo() if cursor then return "item", cursor.id, "" end end
function CursorHasItem() return cursor ~= nil end
function ClearCursor() if cursor then if bags[cursor.slot] then bags[cursor.slot].locked = nil end; cursor = nil end end
C_Cursor = { GetCursorItem = function() return cursor and { GetBagAndSlot = function() return 0, cursor.slot end } end }
function DeleteCursorItem()
    assert(cursor and not T.combat, "nothing on the cursor")
    deleted[#deleted + 1] = cursor.id
    bags[cursor.slot] = nil
    cursor = nil
end
local function Update() T.fire("BAG_UPDATE_DELAYED"); T.run(1) end

T.fire("PLAYER_LOGIN")
CF.Open("loot", "bags")
bags = { { 10, 3 }, { 11, 2 }, { 12, 1 } }
Update()
assert(#deleted == 0 and not ConvrgeForeverDestroy, "off does nothing")

-- The dialog opens by itself once the bags fill up, with only what's ticked
local d = F("destroyItem")
d:Set(true)
Update()
assert(not ConvrgeForeverDestroy, "there's a free slot")
bags[4] = { 14 }
Update()
local w = assert(ConvrgeForeverDestroy)
assert(w:IsShown() and w.s.id == 10 and w.s.n == 3 and #deleted == 0, "nothing goes without a click")
assert(w.title:GetText():find("Broken Fang", 1, true) and w.title:GetText():find("x3", 1, true) and w.worth:GetText():find("0s 15c", 1, true))
w.no:Click()
Update()
assert(not w:IsShown(), "once each time the bags fill up")

local function Offer() d.options[#d.options].click(d); T.run(0.5) end
Offer()
w.go:Click()
assert(#deleted == 1 and deleted[1] == 10 and not cursor and not w:IsShown())
w.go:Click()
assert(#deleted == 1, "one per click")
T.run(2)
assert(Said("Destroyed [Broken Fang] x3."))
Offer()
assert(not w:IsShown() and Said("Nothing in your bags matches"), "only poor items are ticked")

-- Too quick a click, combat, and something in the hand
bags = { { 10, 3 }, { 11, 2 }, { 12, 1 }, { 14 } }
d.options[#d.options].click(d)
w.go:Click()
assert(#deleted == 1, "the button waits a moment")
T.run(0.5)
cursor = { id = 11, slot = 2 }
w.go:Click()
assert(#deleted == 1 and cursor and w:IsShown())
cursor = nil
T.combat = true
w.go:Click()
assert(#deleted == 1 and not w:IsShown(), "never in combat")
Offer()
assert(not w:IsShown())
T.combat = false

-- The item moved, changed, was locked or got protected between the offer and the click
for _, change in ipairs({
    function() bags[1], bags[2] = bags[2], bags[1] end,
    function() bags[1][2] = 7 end,
    function() bags[1].locked = true end,
    function() bags[1].quality = SECRET end,
    function() C_Container.GetContainerItemQuestInfo = function() return { isQuestItem = true } end end,
    function() CF.db.keepItems = { [10] = true } end,
    function() CF.Loot.Marks.Set("bank", 10, true) end,
}) do
    bags = { { 10, 3 }, { 11, 2 }, { 12, 1 }, { 14 } }
    Offer()
    assert(w:IsShown())
    change()
    w.go:Click()
    assert(#deleted == 1 and not cursor)
    C_Container.GetContainerItemQuestInfo, CF.db.keepItems = nil, {}
    CF.Loot.Marks.Set("bank", 10, false)
    w:Hide()
end

-- The cursor ends up with something else: put it down again
bags = { { 10, 3 }, { 11, 2 }, { 12, 1 }, { 14 } }
Offer()
grab = 2
w.go:Click()
assert(#deleted == 1 and not cursor and bags[2] and not bags[2].locked)
grab = 3
bags[3] = { 10, 3 }     -- even the same item from another slot
T.run(1); w.go:Click()
assert(#deleted == 1 and not cursor)
grab = nil
w:Hide()

-- Worth more than the limit: asked twice
bags = { { 16 }, { 14 }, { 14 }, { 14 } }
Offer()
w.go:Click()
assert(#deleted == 1 and w:IsShown())
w.go:Click()
assert(#deleted == 1, "a double click isn't a second answer")
T.run(1); w.go:Click()
assert(#deleted == 2 and deleted[2] == 16)
T.run(2)

-- Other qualities, soulbound gear, food and things vendors don't buy each need their tick
bags = { { 13, 1, bound = true }, { 12, 1 }, { 15 }, { 14 } }
d:SetOpt("q0", false); d:SetOpt("q1", true); d:SetOpt("q2", true)
Offer(); assert(not w:IsShown())
d:SetOpt("consumables", true); Offer(); assert(w.s.id == 12)
d:SetOpt("consumables", false); d:SetOpt("noValue", true); Offer(); assert(w.s.id == 15)
d:SetOpt("noValue", false); d:SetOpt("boundGear", true); Offer(); assert(w.s.id == 13)
w.go:Click(); assert(w:IsShown() and #deleted == 2, "a good item is asked twice")
w.keep:Click()
assert(CF.Protect.Kept(13) and not w:IsShown())
CF.Protect.Keep(13, false)
d:Set(false)
assert(not w:IsShown())

-- The row
local row = F("bagSpace")
bags = { { 11, 2 }, { 10, 3 }, { 12, 5 } }
row:SetOpt("when", "ALWAYS")
row:Set(true)
local function Shown()
    local ids = {}
    for _, f in ipairs(T.frames) do if f.s and f.price and f:IsShown() then ids[#ids + 1] = f.s.id end end
    return table.concat(ids, ","), nil
end
assert(Shown() == "10,12,11", Shown())
row:SetOpt("foodFirst", false); row:SetOpt("greyFirst", false)
assert(Shown() == "12,10,11", Shown())
row:SetOpt("quality", 0); assert(Shown() == "10")
row:SetOpt("quality", 1)
row:SetOpt("when", "FULL"); assert(Shown() == "")
row:SetOpt("when", "ALWAYS")
CF.Protect.Keep(10, true); T.run(1); assert(Shown() == "12,11", Shown())
CF.Protect.Keep(10, false); T.run(1)
local first
for _, f in ipairs(T.frames) do if f.s and f.price and f.s.id == 12 then first = f end end
first._scripts.OnMouseUp(first, "LeftButton")
assert(cursor and cursor.id == 12); ClearCursor()
first._scripts.OnMouseUp(first, "RightButton")
assert(Shown() == "10,11" and CF.db.loot.bagIgnore[12])
for _, dir in ipairs({ "LEFT", "UP", "DOWN" }) do row:SetOpt("dir", dir) end

-- Split stacks
bags = { { 11, 2 }, { 11, 15 }, { 11, 4 }, { 10, 3 } }
Update()
local stack
for _, f in ipairs(T.frames) do if f.text and f.text:GetText() == "Stack (1)" then stack = f end end
stack:Click(); T.run(4)
local n, total = 0, 0
for _, i in pairs(bags) do if i[1] == 11 then n, total = n + 1, total + i[2] end end
assert(n == 2 and total == 21 and not cursor and not row.stacking)
row:Set(false)
assert(Shown() == "" or not row.active)

-- The keep list
local seen
GameTooltip.AddLine = function(_, t) seen = t end
local keep = F("keepList")
keep.options[1].click(keep)
local list = ConvrgeForeverItemsKeep
assert(list:IsShown())
cursor = { id = 11, slot = 1 }
list.Drop()
assert(CF.Protect.Kept(11) and not cursor and #list.list.data == 1)
list.list.data[1].onClick()
assert(not CF.Protect.Kept(11) and #list.list.data == 0)
keep:Set(true); keep:Set(false)
assert(not list:IsShown() and not seen)
