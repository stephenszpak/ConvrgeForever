-- before: ConvrgeForeverDB = { modules = { bags = true, loot = true, qol = true, best = false } }; HandleModifiedItemClick = function() return false end; ContainerFrame1 = CreateFrame("Frame"); ContainerFrame1.UpdateItems = function() end; EllesmereUI = {}; EUI_Bags = {}
-- Item level, BoE, coin and padlock on items; what the padlock protects.
local CF, G, Marks = CF_NS, CF_NS.Bags, CF_NS.Loot.Marks
local function F(k) return CF:Feature("bags", k) end
-- { name, quality, vendor, class, sub, equip, level, bind }
local items = {
    [10] = { "Fang", 0, 5, 15, 0, "", 1, 0 }, [11] = { "Cloth", 1, 13, 7, 5, "", 1, 0 },
    [12] = { "Axe", 2, 900, 2, 0, "INVTYPE_WEAPON", 20, 2 }, [13] = { "Ring", 3, 900, 4, 0, "INVTYPE_FINGER", 30, 1 },
}
C_Item.GetItemInfo = function(v)
    local id = tonumber(v) or tonumber(tostring(v):match("item:(%d+)"))
    local i = items[id]
    if i then return i[1], "|Hitem:" .. id .. "|h[" .. i[1] .. "]|h", i[2], i[7], i[7], "", "", 20, i[6], 1, i[3], i[4], i[5], i[8] end
end
C_Item.GetItemInfoInstant = function(v)
    local id = tonumber(v) or tonumber(tostring(v):match("item:(%d+)"))
    local i = items[id]; if i then return id, "", "", i[6], 1, i[4], i[5] end
end
C_Item.GetDetailedItemLevelInfo = function(l) local i = items[tonumber(l:match("item:(%d+)"))]; return i and i[7] end
local bag = { { 10 }, { 11 }, { 12 }, { 13 }, { 12, bound = true } }
C_Container.GetContainerNumSlots = function(b) return b == 0 and 8 or 0 end
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bag[s]
    return i and { itemID = i[1], stackCount = 1, quality = items[i[1]][2], isBound = i.bound or false, isLocked = false, hasNoValue = false, hasLoot = false,
        hyperlink = "|Hitem:" .. i[1] .. "|h[" .. items[i[1]][1] .. "]|h" }
end
C_Container.GetContainerItemID = function(b, s) local i = b == 0 and bag[s]; return i and i[1] end
C_Container.GetContainerItemLink = function(b, s) local i = C_Container.GetContainerItemInfo(b, s); return i and i.hyperlink end
GetInventoryItemLink = function(_, slot) return slot == 16 and "|Hitem:13|h[x]|h" or nil end

-- The game's own bag, and EllesmereUI's
local buttons = {}
for s = 1, 6 do
    buttons[s] = CreateFrame("Button", nil, ContainerFrame1)
    buttons[s].GetBagID = function() return 0 end
    buttons[s].GetID = function() return s end
end
ContainerFrame1.EnumerateValidItems = function() return ipairs(buttons) end
local overlays = {}
EUI_Bags.RegisterItemOverlayIcon = function(n, fn) overlays[n] = fn end
EUI_Bags.UnregisterItemOverlayIcon = function(n) overlays[n] = nil end

T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
CF.Open("bags", "marks")

-- Finds our mark on a button: the child frame with a level text
local function On(b)
    for _, f in ipairs(T.frames) do if f._parent == b and rawget(f, "level") and rawget(f, "coin") then return f end end
end
local function Shows(b, what) local m = On(b); return m ~= nil and m:IsShown() and m[what]:IsShown() or false end

assert(not On(buttons[1]), "off: nothing is made")
F("itemLevel"):Set(true); T.run(1)
assert(Shows(buttons[3], "level") and On(buttons[3]).level:GetText() == "20")
assert(not Shows(buttons[1], "level") and not Shows(buttons[2], "level") and not Shows(buttons[6], "level"))
assert(not overlays.ConvrgeForeverBagMarks, "EllesmereUI's own number stays alone unless asked")
F("itemLevel"):SetOpt("quality", 3); T.run(1)
assert(not Shows(buttons[3], "level") and Shows(buttons[4], "level"))
F("itemLevel"):SetOpt("quality", 1)
local color
F("itemLevel"):SetOpt("color", "WORN"); T.run(1)
On(buttons[3]).level.SetTextColor = function(_, r, g, b) color = { r, g, b } end
ContainerFrame1:UpdateItems()
assert(color and color[1] == 1 and color[2] < 1, "20 is below the 30 in the main hand")

F("boeMark"):Set(true); T.run(1)
assert(Shows(buttons[3], "boe") and not Shows(buttons[5], "boe") and not Shows(buttons[4], "boe"))
assert(overlays.ConvrgeForeverBagMarks)

-- The coin says what the sellers say
F("junkCoin"):Set(true); T.run(1)
assert(Shows(buttons[1], "coin") and not Shows(buttons[2], "coin"))
local junk = CF:Feature("loot", "junkMarks")
junk:Set(true); Marks.Set("junk", 11, true); T.run(1)
assert(G.WouldSell(0, 2) and not Shows(buttons[2], "coin"), "Mark junk's own coin is there")
junk:SetOpt("icon", false); T.run(1); F("junkCoin"):SetOpt("game", true); T.run(1)
assert(Shows(buttons[2], "coin"))
Marks.Set("bank", 10, true); T.run(1)
assert(not Shows(buttons[1], "coin"), "marked for the bank: not for sale")
Marks.Set("bank", 10, false); T.run(1)
CF.Protect.Keep(10, true); T.run(1)
assert(not Shows(buttons[1], "coin") and not G.WouldSell(0, 1), "protected things never carry one")
CF.Protect.Keep(10, false)

-- The padlock
local ctrl, clicked = false, "RightButton"
IsControlKeyDown = function() return ctrl end
IsAltKeyDown = function() return false end
IsShiftKeyDown = function() return false end
GetMouseButtonClicked = function() return clicked end
CursorHasItem = function() return false end
local function Click(slot) HandleModifiedItemClick("x", { GetBagAndSlot = function() return 0, slot end }) end
local lock = F("padlock")
assert(not G.Locked(0, 2))
G.SetLocked(0, 2, true)
assert(not G.Locked(0, 2), "nothing is held while it's off")
G.SetLocked(0, 2, false)
lock:Set(true); T.run(6)
Click(2); assert(not CF.Protect.Kept(11))
ctrl = true
lock:SetOpt("click", "KEEP"); Click(2)
assert(CF.Protect.Kept(11) and CF.db.keepItems[11] and CF.Protect.Why(11, 0, 2)); T.run(1)
assert(Shows(buttons[2], "lock") and not G.Locked(0, 2))
clicked = "LeftButton"; Click(2); assert(CF.Protect.Kept(11)); clicked = "RightButton"
lock:SetOpt("click", "STAY"); Click(3); T.run(1)
assert(G.Locked(0, 3) and not CF.Protect.Kept(12) and Shows(buttons[3], "lock"))
local menu
MenuUtil = { CreateContextMenu = function(_, fn)
    menu = {}
    fn(nil, { CreateTitle = function() end, CreateCheckbox = function(_, label, get, set) menu[#menu + 1] = { label, get, set } end })
end }
lock:SetOpt("click", "MENU"); Click(3)
assert(#menu == 2 and not menu[1][2]() and menu[2][2]())
menu[2][3](); assert(not G.Locked(0, 3)); menu[2][3](); assert(G.Locked(0, 3))
MenuUtil = nil

-- The slot is forgotten once its item is gone, but not while the bags can't be read
local size = C_Container.GetContainerNumSlots
C_Container.GetContainerNumSlots = function() return 0 end
T.fire("BAG_UPDATE_DELAYED"); C_Container.GetContainerNumSlots = size
assert(G.Locked(0, 3))
CF.modules.bags.char.locked["6:1"] = 12
bag[3] = { 13 }
T.fire("BAG_UPDATE_DELAYED")
bag[3] = { 12 }
assert(not G.Locked(0, 3), "forgotten")
assert(CF.modules.bags.char.locked["6:1"] == 12, "the bank isn't open")

-- Throwing a locked item away by hand
local cleared = 0
ClearCursor = function() cleared = cleared + 1 end
GetCursorInfo = function() return "item", 11, "[Cloth]" end
T.fire("DELETE_ITEM_CONFIRM", "Cloth", 1, 0, 0); assert(cleared == 1)
GetCursorInfo = function() return "item", 12, "[Axe]" end
T.fire("DELETE_ITEM_CONFIRM", "Axe", 1, 0, 0); assert(cleared == 1)
lock:SetOpt("stopDelete", false)
GetCursorInfo = function() return "item", 11, "[Cloth]" end
T.fire("DELETE_ITEM_CONFIRM", "Cloth", 1, 0, 0); assert(cleared == 1)

-- Loot's and Best's marks and ours reach our own buttons too
local ours = CreateFrame("Button", nil, UIParent)
G.EachButton = function(fn) fn(ours, 0, 2) end
junk:SetOpt("icon", true); Marks.Set("junk", 11, true); CF.Protect.Keep(11, false); T.run(2)
F("junkCoin"):Set(false)
CF.Protect.Keep(11, true); T.run(1)
assert(Shows(ours, "lock"))
for _, k in ipairs({ "itemLevel", "boeMark", "padlock" }) do F(k):Set(false) end
T.run(1)
assert(not overlays.ConvrgeForeverBagMarks and not (On(ours):IsShown()) and not On(buttons[3]):IsShown())
