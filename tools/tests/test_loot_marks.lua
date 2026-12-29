-- before: ConvrgeForeverDB = { modules = { loot = true, qol = true, stash = false, consumes = false, turnin = false } }; HandleModifiedItemClick = function() return false end
-- Marks, selling junk and putting things in the bank.
local CF, Marks = CF_NS, CF_NS.Loot.Marks
local function F(k) return CF:Feature("loot", k) end
local function Said(text)
    for _, l in ipairs(T.printed) do if l:find(text, 1, true) then return true end end
    return false
end

-- { name, quality, vendor price, class, subclass, equip, required level, stack size }
local items = {
    [10] = { "Fang", 0, 5, 15, 0, "", 0, 20 }, [11] = { "Cloth", 1, 13, 7, 5, "", 0, 20 }, [12] = { "Bread", 1, 1, 0, 5, "", 5, 20 },
    [13] = { "Axe", 2, 900, 2, 0, "INVTYPE_WEAPON", 20, 1 }, [14] = { "Letter", 1, 1, 12, 0, "", 0, 1 },
    [15] = { "Epic", 4, 9000, 2, 0, "INVTYPE_WEAPON", 60, 1 }, [16] = { "Wand", 1, 40, 2, 19, "INVTYPE_RANGED", 55, 1 },
}
C_Item.GetItemInfo = function(id)
    local i = items[id]
    if i then return i[1], "[" .. i[1] .. "]", i[2], i[7], i[7], "", "", i[8], i[6], 1, i[3], i[4], i[5] end
end
C_Item.GetItemInfoInstant = function(id) local i = items[id]; if i then return id, "", "", i[6], 1, i[4], i[5] end end

-- Bag 0 is the backpack, 6 the bank, 15 the Warband bank
local world, used, money, mode = { [0] = {}, [6] = {}, [15] = {} }, {}, 0, "ok"
local SIZE = { [0] = 16, [6] = 4, [15] = 4 }
Enum.BankType = { Character = 0, Account = 2 }
C_Bank = { CanUseBank = function(t) return t == 0 end, FetchBankLockedReason = function() end,
    FetchPurchasedBankTabIDs = function(t) return { t == 0 and 6 or 15 } end }
C_Container.GetContainerNumSlots = function(b) return SIZE[b] or 0 end
C_Container.GetContainerNumFreeSlots = function(b)
    local n = SIZE[b] or 0
    for _ in pairs(world[b] or {}) do n = n - 1 end
    return n, 0
end
C_Container.GetContainerItemInfo = function(b, s)
    local i = world[b] and world[b][s]
    return i and { itemID = i[1], stackCount = i[2] or 1, quality = i.quality or items[i[1]][2], isBound = false, isLocked = i.locked or false,
        hasNoValue = false, hasLoot = false, hyperlink = "[" .. items[i[1]][1] .. "]" }
end
C_Container.GetContainerItemID = function(b, s) local i = world[b] and world[b][s]; return i and i[1] end
C_Container.UseContainerItem = function(b, s, unit, kind)
    local i = assert(world[b][s], "used an empty slot")
    assert(b == 0 and not T.combat and not unit)
    used[#used + 1] = i[1]
    if mode == "stuck" then return end
    local slot = {}
    slot.done = function()
        world[b][s] = nil
        if mode == "lost" then return end
        if kind == nil then money = money + items[i[1]][3] * (i[2] or 1); return end
        local bag = world[kind == 0 and 6 or 15]
        for n = 1, 4 do if not bag[n] then bag[n] = i; return end end
    end
    i.locked = true
    C_Timer.After(0.3, function() i.locked = nil; slot.done() end)
end
function GetMoney() return money end
local function Reset(bags, bank)
    world[0], world[6], world[15], used, mode, T.printed = bags, bank or {}, {}, {}, "ok", {}
end

T.fire("PLAYER_LOGIN")
CF.Open("loot", "bags"); CF.Open("loot", "bank")
local junk, bank = F("junkMarks"), F("bankMarks")
local function Vendor(sec) T.fire("MERCHANT_SHOW"); T.run(sec or 8); T.fire("MERCHANT_CLOSED") end
local function Banker(sec) T.fire("BANKFRAME_OPENED"); T.run(sec or 8); T.fire("BANKFRAME_CLOSED") end

---------------------------------------------------------------------------
-- The marks themselves
---------------------------------------------------------------------------
local heard = 0
Marks.OnChange(function() heard = heard + 1 end)
Marks.Set("mail", 11, true)
assert(Marks.Get("mail", 11) and Marks.List("mail")[11] and heard == 1)
Marks.Set("junk", 11, true)
assert(Marks.Get("junk", 11) and not Marks.Get("mail", 11), "one mark at a time")
Marks.Set("junk", 11, false)
assert(not Marks.Get("junk", 11) and next(Marks.List("junk")) == nil)
assert(not Marks.Get("junk", nil) and not Marks.Get("junk", SECRET) and not Marks.Get("nope", 11))

-- Off: a mark does nothing
Marks.Set("junk", 11, true); Marks.Set("bank", 12, true)
Reset({ { 11, 5 }, { 12, 3 } })
Vendor(); Banker()
assert(#used == 0)

---------------------------------------------------------------------------
-- Alt-click
---------------------------------------------------------------------------
Marks.Clear("junk"); Marks.Clear("bank")
junk:Set(true); bank:Set(true); F("mailMarks"):Set(true)
Reset({ { 11, 5 }, { 14 } })
local button = "LeftButton"
GetMouseButtonClicked = function() return button end
local function Click(slot, bag) HandleModifiedItemClick("link", { GetBagAndSlot = function() return bag or 0, slot end }) end
Click(1); assert(not Marks.Get("junk", 11), "no Alt")
T.alt, T.shift = true, true
Click(1); assert(not Marks.Get("junk", 11), "Shift is the game's")
T.shift = false
Click(1, 6); HandleModifiedItemClick("link"); assert(not next(Marks.List("junk")), "only the bags")
Click(1); assert(Marks.Get("junk", 11) and Said("[Cloth] is marked for selling."))
Click(1); assert(not Marks.Get("junk", 11))
Click(2); assert(Said("won't be moved: a quest item"))
Click(2)
button = "RightButton"      -- bank and mail share it and take turns
Click(1); assert(Marks.Get("bank", 11))
Click(1); assert(Marks.Get("mail", 11) and not Marks.Get("bank", 11))
Click(1); assert(not Marks.Get("mail", 11))
T.alt = false

---------------------------------------------------------------------------
-- Selling
---------------------------------------------------------------------------
Marks.Set("junk", 11, true); Marks.Set("junk", 13, true); Marks.Set("junk", 14, true); Marks.Set("junk", 15, true)
Reset({ { 11, 5 }, { 12, 1 }, { 13 }, { 14 }, { 15 }, { 11, 2 } })
Vendor()
assert(#used == 0, "it waits for the button")
T.fire("MERCHANT_SHOW")
assert(junk.button:IsShown())
junk.button:Click(); T.run(0.2, 0.1)
assert(#used == 1, "one at a time")
T.run(8)
assert(table.concat(used, ",") == "11,13,11" and Said("Sold [Cloth] x5, [Axe], [Cloth] x2 for") and Said("[Letter] (a quest item)")
    and Said("[Epic] (above your quality limit"))
T.fire("MERCHANT_CLOSED")
assert(not junk.button:IsShown())
junk:SetOpt("how", "AUTO")

-- Protected, moved, changed, locked, hidden or unmarked while it's under way
for name, change in pairs({
    keep = function() CF.db.keepItems = { [13] = true } end,
    moved = function() world[0][2], world[0][3] = nil, { 12, 1 } end,
    count = function() world[0][2][2] = 2 end,
    locked = function() world[0][2].locked = true end,
    hidden = function() world[0][2].quality = SECRET end,
    unmarked = function() Marks.Set("junk", 13, false) end,
}) do
    Reset({ { 11, 5 }, { 13 } })
    T.fire("MERCHANT_SHOW"); T.run(0.75)
    assert(#used == 1, name)
    change()
    T.run(5); T.fire("MERCHANT_CLOSED")
    assert(#used == 1, name .. ": sold anyway")
    CF.db.keepItems = {}
    Marks.Set("junk", 13, true)
end

-- The window closes halfway, or combat starts
Reset({ { 11, 5 }, { 13 } })
Vendor(0.75); T.run(5)
assert(#used == 1 and not junk.job)
Reset({ { 11, 5 }, { 13 } })
C_PlayerInteractionManager = { IsInteractingWithNpcOfType = function() return false end }
Vendor()
assert(#used == 0, "the game says nobody is there")
C_PlayerInteractionManager = nil
Reset({ { 11, 5 }, { 13 } })
T.fire("MERCHANT_SHOW"); T.run(0.75); T.combat = true; T.run(5); T.combat = false; T.run(5)
T.fire("MERCHANT_CLOSED")
assert(#used == 1 and not junk.job and Said("combat started"))

-- A vendor who doesn't buy, and one stack that just vanished
Reset({ { 11, 5 }, { 13 }, { 11, 1 } }); mode = "stuck"
Vendor(20); assert(#used == 2 and Said("they were rejected") and not Said("Sold"))
Reset({ { 11, 5 }, { 13 } }); mode = "lost"
Vendor(20); assert(#used == 1 and Said("didn't move") and not Said("Sold"))

-- Everyday's seller goes first, even when our button is quicker
local grey = CF:Feature("qol", "sellJunk")
grey:Set(true)
junk:SetOpt("how", "BUTTON")
Reset({ { 11, 5 }, { 10, 3 }, { 10, 2 } })
T.fire("MERCHANT_SHOW"); junk.button:Click()
local both
for _ = 1, 40 do T.run(0.1, 0.1); both = both or (grey.job and junk.job and junk.job.now) end
T.fire("MERCHANT_CLOSED")
assert(not both and table.concat(used, ",") == "10,10,11", table.concat(used, ","))
-- It leaves alone what you marked for the bank or took off the junk rules
Marks.Set("bank", 10, true)
Reset({ { 10, 3 } }); T.fire("MERCHANT_SHOW"); T.run(3, 0.1); T.fire("MERCHANT_CLOSED")
assert(#used == 0, "marked for the bank, not sold")
Marks.Clear("bank")
junk:SetOpt("grey", true); Marks.Set("junk", 10, false)
Reset({ { 10, 3 } }); T.fire("MERCHANT_SHOW"); T.run(3, 0.1); T.fire("MERCHANT_CLOSED")
assert(#used == 0, "an exception, not sold")
Marks.Clear("junk"); junk:SetOpt("grey", false)
Reset({ { 10, 3 } }); T.fire("MERCHANT_SHOW"); T.run(3, 0.1); T.fire("MERCHANT_CLOSED")
assert(#used == 1, "plain grey still sells")
grey:Set(false)
junk:SetOpt("how", "AUTO")

-- Rules, each off until ticked, and exceptions
Marks.Clear("junk")
assert(not Marks.Get("junk", 10) and not Marks.Get("junk", 16) and not Marks.Get("junk", 13))
junk:SetOpt("grey", true); assert(Marks.Get("junk", 10) and select(2, Marks.Get("junk", 10)) == "grey")
Marks.Set("junk", 10, false); assert(not Marks.Get("junk", 10), "an exception")
Marks.Clear("junk"); assert(Marks.Get("junk", 10))
Marks.Set("bank", 10, true); assert(not Marks.Get("junk", 10), "your own mark wins"); Marks.Clear("bank")
junk:SetOpt("grey", false)
junk:SetOpt("cantWear", true); assert(Marks.Get("junk", 16) and not Marks.Get("junk", 13), "a shaman can't use a wand")
junk:SetOpt("cantWear", false)
items[13][2] = 1
junk:SetOpt("old", true); assert(Marks.Get("junk", 13) and not Marks.Get("junk", 16) and not Marks.Get("junk", 11))
junk:SetOpt("old", false); items[13][2] = 2

-- Twelve at most, so it can all be bought back
Marks.Set("junk", 11, true)
local many = {}
for i = 1, 15 do many[i] = { 11, i } end
Reset(many); Vendor(20); assert(#used == 12)
Marks.Clear("junk")

---------------------------------------------------------------------------
-- The bank
---------------------------------------------------------------------------
Marks.Set("bank", 11, true); Marks.Set("bank", 13, true); Marks.Set("bank", 14, true)
Reset({ { 11, 5 }, { 12, 1 }, { 13 }, { 14 } })
Banker(); assert(#used == 0)
T.fire("BANKFRAME_OPENED"); T.run(0.5)
bank.button:Click(); T.run(0.2)
assert(#used == 1, "one at a time")
T.run(5); T.fire("BANKFRAME_CLOSED")
assert(#used == 2 and world[6][1][1] == 11 and world[6][2][1] == 13 and world[0][4] and Said("Deposited in the bank: [Cloth] x5, [Axe]."))
bank:SetOpt("how", "AUTO")

-- Protected meanwhile, closed halfway, moved meanwhile, no room, never arrived
Reset({ { 11, 5 }, { 13 } })
T.fire("BANKFRAME_OPENED"); T.run(1.1); assert(#used == 1); CF.Protect.Keep(13, true); T.run(5); T.fire("BANKFRAME_CLOSED")
assert(#used == 1); CF.Protect.Keep(13, false)
Reset({ { 11, 5 }, { 13 } }); Banker(1.1); T.run(5); assert(#used == 1 and not bank.job and Said("the window closed"))
Reset({ { 11, 5 }, { 13 } })
T.fire("BANKFRAME_OPENED"); T.run(1.1); world[0][2] = { 12, 1 }; T.run(5); T.fire("BANKFRAME_CLOSED"); assert(#used == 1)
Reset({ { 11, 18 }, { 13 } }, { { 11, 10 }, { 12 }, { 12 }, { 12 } })
Banker(); assert(#used == 0 and Said("the bank is full"))
Reset({ { 11, 5 }, { 13 } }); mode = "lost"
Banker(10); assert(#used == 1 and Said("didn't move") and not Said("Deposit"))

-- The Warband bank isn't open to you: nothing goes anywhere, then it is
bank:SetOpt("where", "ACCOUNT")
Reset({ { 11, 5 } }); Banker(); assert(#used == 0)
C_Bank.CanUseBank = function() return true end
C_Bank.IsItemAllowedInBankType = function(_, at) return at.slot ~= 2 end
ItemLocation = { CreateFromBagAndSlot = function(_, b, s) return { bag = b, slot = s } end }
Reset({ { 11, 5 }, { 13 } }); Banker()
assert(#used == 1 and world[15][1][1] == 11 and Said("can't go in the Warband bank"))
bank:SetOpt("where", "CHARACTER")

-- By group
Marks.Clear("bank")
bank:SetOpt("goods", true)
assert(Marks.Get("bank", 11) and not Marks.Get("bank", 12) and not Marks.Get("bank", 14))
Marks.Set("junk", 11, true); assert(not Marks.Get("bank", 11)); Marks.Clear("junk")

---------------------------------------------------------------------------
-- The mark on the slot, in the game's bags and EllesmereUI's
---------------------------------------------------------------------------
Reset({ { 11, 5 }, { 12, 1 } })
local slots, painted = {}, {}
for i = 1, 2 do
    local b = CreateFrame("Button")
    b.GetBagID, b.GetID = function() return 0 end, function() return i end
    b.CreateTexture = function() local t = CreateFrame("Frame"); painted[i] = t; return t end
    slots[i] = b
end
ContainerFrameCombinedBags = CreateFrame("Frame")
ContainerFrameCombinedBags.EnumerateValidItems = function() return ipairs(slots) end
ContainerFrameCombinedBags.UpdateItems = function() end
local painter
EUI_Bags = { RegisterItemOverlayIcon = function(_, fn) painter = fn end, UnregisterItemOverlayIcon = function() painter = nil end }
Marks.Repaint()
assert(painted[1] and painted[1]:IsShown() and not painted[2])
Marks.Set("bank", 11, false); assert(not painted[1]:IsShown())
Marks.Set("junk", 12, true); ContainerFrameCombinedBags:UpdateItems(); assert(painted[2]:IsShown())
painted[2] = nil
local theirs = CreateFrame("Button")
theirs._textOverlay = slots[2]
painter(theirs, { bag = 0, slot = 2 }); assert(painted[2]:IsShown())
painter(theirs, { bag = 0, slot = 0 }); assert(not painted[2]:IsShown())
EUI_Bags.IsItemProtected = function(id) return id == 12 end
assert(CF.Protect.Why(12) and not CF.Protect.Why(11))
junk:Set(false); bank:Set(false); F("mailMarks"):Set(false)
assert(not painter and not painted[1]:IsShown())
