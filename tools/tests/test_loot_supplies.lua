-- before: ConvrgeForeverDB = { modules = { loot = true, qol = true, consumes = true, turnin = false } }
-- Restocking, quest items, gear reminders and the currency limit.
local CF = CF_NS
local M = CF.modules.loot
local function F(k) return CF:Feature("loot", k) end
local function Said(text)
    for _, p in ipairs(T.printed) do if p:find(text, 1, true) then return true end end
    return false
end
local alerts = {}
local show = CF.Alerts.Show
CF.Alerts.Show = function(a) alerts[#alerts + 1] = a.text; show(a) end
local function Alerted(text)
    for _, a in ipairs(alerts) do if a:find(text, 1, true) then return true end end
    return false
end
local function Clear() T.printed, alerts = {}, {} end
local function Dump() return table.concat(T.printed, "\n") .. "\n" .. table.concat(alerts, "\n") end

-- A bag of 16. Items: name, class, subclass, stack, level needed
local ITEMS = {
    [17030] = { "Ankh", 0, 0, 5 }, [17057] = { "Shiny Fish Scales", 0, 0, 20 }, [8952] = { "Roasted Quail", 0, 5, 20 },
    [4540] = { "Tough Hunk of Bread", 0, 5, 20 }, [13446] = { "Major Healing Potion", 0, 1, 5 },
    [2512] = { "Rough Arrow", 6, 2, 200, 1 }, [11285] = { "Jagged Arrow", 6, 2, 200, 40 }, [11284] = { "Accurate Slugs", 6, 3, 200, 40 },
    [500] = { "Bow", 2, 2, 1 }, [6256] = { "Fishing Pole", 2, 20, 1 }, [501] = { "Sword", 2, 7, 1 },
    [600] = { "Wolf Paw", 12, 0, 20 }, [601] = { "Tough Wolf Paw", 12, 0, 20 }, [602] = { "Sealed Letter", 12, 0, 1 },
    [603] = { "Old Locket", 12, 0, 1 }, [604] = { "Silver Key", 12, 0, 1 }, [605] = { "Linen Cloth", 7, 0, 20 },
    [12846] = { "Argent Dawn Commission", 4, 0, 1 },
}
local bags, worn, money, level = {}, {}, 100000, 60
local function ID(x) return tonumber(x) or tonumber(tostring(x):match("item:(%d+)")) end
C_Item.GetItemInfoInstant = function(x)
    local i = ITEMS[ID(x)]
    return ID(x), "", "", "", 1, i and i[2] or 15, i and i[3] or 0
end
C_Item.GetItemInfo = function(x)
    local id = ID(x)
    local i = ITEMS[id] or { "Item " .. id, 15, 0, 20 }
    return i[1], "|Hitem:" .. id .. "|h[" .. i[1] .. "]|h", 1, i[5] or 1, i[5] or 1, "", "", i[4], "", 1, 25
end
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerNumFreeSlots = function(b)
    if b ~= 0 then return 0, 0 end
    local n = 16
    for _ in pairs(bags) do n = n - 1 end
    return n, 0
end
local questInfo = {}
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bags[s]
    return i and { itemID = i[1], stackCount = i[2], isLocked = i.locked }
end
C_Container.GetContainerItemQuestInfo = function(_, s) return questInfo[bags[s][1]] or {} end
local picked = {}
C_Container.PickupContainerItem = function(_, s) picked[#picked + 1] = bags[s][1] end
C_Item.GetItemCount = function(x)
    local n = 0
    for _, i in pairs(bags) do if i[1] == ID(x) then n = n + i[2] end end
    return n
end
function GetMoney() return money end
function UnitLevel() return level end
function GetInventoryItemID(_, slot) return worn[slot] end
function GetCoinTextureString(c) return c .. "c" end
GetMoneyString = function(c) return c .. "c" end

-- A vendor
local shop, bought, delivers = {}, {}, true
function GetMerchantNumItems() return #shop end
function GetMerchantItemInfo(i) local x = shop[i]; return ITEMS[x[1]][1], 1, x.price, x.per or 1, x.stock or -1, true, true, x.special end
function GetMerchantItemID(i) return shop[i][1] end
function GetMerchantItemLink(i) return "|Hitem:" .. shop[i][1] .. "|h[x]|h" end
function GetMerchantItemMaxStack(i) return ITEMS[shop[i][1]][4] end
function BuyMerchantItem(i, n)
    local x = shop[i]
    n = n or x.per or 1
    bought[#bought + 1] = x[1] .. "x" .. n
    if not delivers then return end
    money = money - x.price * n / (x.per or 1)
    assert(money >= 0, "paid more than there is")
    for s = 1, 16 do
        local b = bags[s]
        if n > 0 and (not b or b[1] == x[1] and b[2] < ITEMS[x[1]][4]) then
            local put = math.min(n, ITEMS[x[1]][4] - (b and b[2] or 0))
            bags[s] = { x[1], (b and b[2] or 0) + put }
            n = n - put
        end
    end
end
T.class = "SHAMAN"
T.fire("PLAYER_LOGIN"); T.run(5)

---------------------------------------------------------------------------
-- Restock
---------------------------------------------------------------------------
local f = F("restock")
local function Supplies(list) M.char.supplies = { list = list } end
local function Buys() return table.concat(bought, ",") end
local function Visit() bought = {}; T.fire("MERCHANT_SHOW"); T.run(1) end
local function Leave() T.fire("MERCHANT_CLOSED"); T.run(1) end
Supplies({ { id = 17030, want = 5 }, { kind = "food", want = 20 } })
shop = { { 17030, price = 2000 }, { 8952, price = 4000, per = 5 }, { 4540, price = 25, per = 5 } }
Visit(); assert(not f.button and #alerts == 0, "off: nothing"); Leave()

f:Set(true); T.run(1)
function IsResting() return true end
Clear(); T.fire("PLAYER_UPDATE_RESTING"); T.run(4)
assert(Alerted("Restock: Ankh and Food") and Said("5 Ankh and 20 Food"), Dump())
Clear(); T.fire("PLAYER_UPDATE_RESTING"); T.run(4); assert(#alerts == 0, "not again so soon")
T.run(21 * 60, 5); T.combat = true; T.fire("PLAYER_UPDATE_RESTING"); T.run(4); assert(#alerts == 0, "never in combat"); T.combat = false

-- The button shows the price and buys just that: the food for this level, not the cheap bread.
Visit()
assert(f.button:IsShown() and f.button.text:GetText() == "Buy what's missing: 26000c", f.button.text:GetText())
assert(#bought == 0, "nothing by itself")
Clear(); f.button:Click(); T.run(5)
assert(money == 74000 and C_Item.GetItemCount(17030) == 5 and C_Item.GetItemCount(8952) == 20, Buys())
assert(Said("for 26000c") and not f.job and not f.button:IsShown(), Dump())
Leave()

-- Low food for the level doesn't count, a full stock shows no button.
bags = { { 17030, 5 }, { 4540, 20 } }
Visit(); assert(f.button:IsShown()); Leave()
bags = { { 17030, 5 }, { 8952, 20 } }
Visit(); assert(not f.button:IsShown()); Leave()

-- Money, stock and room cap it.
bags, money = {}, 5000
Visit(); assert(f.button.text:GetText():find("4000c") and f.plan.poor); Leave()
money = 100000; shop[1].stock = 1
Visit(); assert(f.plan.buy[1].n == 1); Leave()
shop[1].stock = nil
for s = 1, 15 do bags[s] = { 605, 20 } end
Visit(); assert(#f.plan.buy == 1 and f.plan.cost == 10000, "one free slot: only the ankhs"); Leave()
-- Things that cost more than money are left alone.
bags = {}; shop[1].special = true
Visit(); assert(f.plan.cost == 16000); Leave()
shop[1].special = nil

-- The price moved since the button was drawn: nothing is bought, the button is redrawn.
Visit(); shop[1].price = 9000
Clear(); f.button:Click(); T.run(1)
assert(#bought == 0 and Said("has changed") and f.button.text:GetText():find("61000c"), Dump())
-- It changes halfway.
f.button:Click(); assert(#bought == 1); shop[2].price = 9999
Clear(); T.run(3)
assert(#bought == 1 and Said("offer changed"), Buys())
shop[1].price, shop[2].price = 2000, 4000
Leave()
-- The window closes halfway.
bags = {}; money = 100000
Visit(); f.button:Click(); Clear(); Leave(); T.run(3)
assert(#bought == 1 and Said("the vendor closed") and not f.button:IsShown())
f.button:Click(); T.run(1); assert(#bought == 1, "an old button does nothing")
-- Nothing arrives.
bags = {}; delivers = false
Visit(); f.button:Click(); Clear(); T.run(8)
assert(#bought == 1 and Said("didn't arrive") and Said("Nothing was bought"), Dump())
delivers = true; Leave()
-- Switched off while buying.
bags = {}; Visit(); f.button:Click(); f:Set(false); T.run(3); assert(#bought == 1 and not f.button:IsShown()); Leave()
f:Set(true)

-- Ammo goes by the bow in hand and your level.
T.class, worn[18], bags = "HUNTER", 500, { { 2512, 200 } }
Supplies({ { kind = "ammo", want = 1000 } })
shop = { { 2512, price = 10, per = 200 }, { 11285, price = 1000, per = 200 }, { 11284, price = 1000, per = 200 } }
Visit(); f.button:Click(); T.run(6)
assert(Buys() == "11285x200,11285x200,11285x200,11285x200", Buys()); Leave()
worn[18] = nil; bags = {}
Visit(); assert(not f.button:IsShown(), "no ranged weapon: nothing to say"); Leave()

-- The raid kit is only counted when asked, and never twice.
T.class = "SHAMAN"
local kit = CF.modules.consumes
assert(kit.running)
kit.char.kit = { items = { { ids = { 13446 }, want = 5 }, { ids = { 17030 }, want = 9 } } }
Supplies({ { id = 17030, want = 5 } })
shop = { { 13446, price = 100 }, { 17030, price = 2000 } }
Visit(); assert(f.plan.cost == 10000); Leave()
f:SetOpt("kit", true)
Visit(); assert(f.plan.cost == 10500, f.plan.cost); Leave()

-- The list: suggestions for the class, dropping an item on it.
Supplies({})
HandleModifiedItemClick = HandleModifiedItemClick or function() end
f.options[1].click(f)
local w = ConvrgeForeverSupplies
assert(w:IsShown() and w.more.data[1].cols[1]:find("Ankh"))
w.more.data[1].onClick()
assert(M.char.supplies.list[1].id == 17030 and M.char.supplies.list[1].want == 5)
GetCursorInfo = function() return "item", 605 end
w:GetScript("OnReceiveDrag")(w); w:GetScript("OnReceiveDrag")(w)
assert(#M.char.supplies.list == 2 and w.picked == 2)
w.want:SetText("40"); assert(M.char.supplies.list[2].want == 40)
w.want:SetText("0"); assert(M.char.supplies.list[2].want == 40)
GetCursorInfo = function() return SECRET, SECRET end
w:GetScript("OnReceiveDrag")(w)
f:Set(false); assert(not w:IsShown())

---------------------------------------------------------------------------
-- Quest items
---------------------------------------------------------------------------
local post = {}
TooltipDataProcessor.AddTooltipPostCall = function(_, fn) post[#post + 1] = fn end
local quests = {
    { title = "Wolves", questID = 10, objectives = { { type = "item", text = "Wolf Paw: 3/8", numFulfilled = 3, numRequired = 8 } } },
    { title = "The Letter", questID = 11, objectives = {}, story = "Bring the Sealed Letter to Orgrimmar." },
}
C_QuestLog.GetNumQuestLogEntries = function() return #quests, #quests end
C_QuestLog.GetInfo = function(i) return quests[i] end
C_QuestLog.GetQuestObjectives = function(id) for _, x in ipairs(quests) do if x.questID == id then return x.objectives end end end
GetQuestLogQuestText = function(i) return quests[i].story or "", "" end
local done = {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
local q = F("questItems")
local function Tip(id)
    local lines = {}
    for _, fn in ipairs(post) do fn({ AddLine = function(_, t) lines[#lines + 1] = t end }, { id = id }) end
    return table.concat(lines, "|")
end
q:Set(true)
bags = { { 600, 3 }, { 601, 1 }, { 602, 1 }, { 603, 1 }, { 604, 1 }, { 605, 5 } }
T.fire("QUEST_LOG_UPDATE"); T.run(4)
assert(Tip(600) == "Wanted for Wolves (3 of 8)", Tip(600))
assert(Tip(601):find("May be left over"), "not the same item: " .. Tip(601))
assert(Tip(602) == "Belongs to The Letter" and Tip(605) == "" and Tip(SECRET) == "")
-- The window: what's kept, starts a quest or is in use isn't listed.
questInfo[603] = { questID = 77 }
CF.Protect.Keep(604, true)
q.options[1].click(q)
local lw = ConvrgeForeverLeftovers
local function Left() local t = {}; for i, r in ipairs(lw.list.data) do t[i] = r.itemID .. "=" .. r.cols[3] end return table.concat(t, ",") end
assert(Left() == "601=quest not known", Left())
-- Quests handed in: remembered from when you had them.
quests, done[10], done[77] = {}, true, true
T.fire("QUEST_LOG_UPDATE"); T.fire("BAG_UPDATE_DELAYED"); T.run(3)
assert(Left() == "600=Wolves, done,601=quest not known,602=The Letter,603=quest not known", Left())
-- A click picks up that item, unless it has moved since or it's a fight. Nothing is destroyed.
DeleteCursorItem = function() error("destroyed something") end
local row = lw.list.data[1]
row.onClick(); assert(#picked == 1 and picked[1] == 600)
bags[1] = { 501, 1 }; row.onClick(); assert(#picked == 1, "something else is there now")
bags[1] = { 600, 3 }; T.combat = true; row.onClick(); T.combat = false; assert(#picked == 1)
T.shift = true; row.onClick(); T.shift = false; assert(#picked == 1)
-- An unreadable log says so.
quests = { { title = SECRET, questID = SECRET } }
T.fire("QUEST_LOG_UPDATE"); T.fire("BAG_UPDATE_DELAYED"); T.run(3)
assert(lw.hint:GetText():find("couldn't be read"))
-- What you're handed with a quest belongs to it.
quests = {}; bags = {}; T.fire("QUEST_LOG_UPDATE"); T.fire("BAG_UPDATE_DELAYED"); T.run(4)
quests = { { title = "Locket", questID = 12, objectives = {} } }
T.fire("QUEST_ACCEPTED", 12); bags = { { 603, 1 } }; questInfo = {}; T.run(3)
assert(Tip(603) == "Belongs to Locket", Tip(603))
q:Set(false); assert(Tip(603) == "" and not lw:IsShown())

---------------------------------------------------------------------------
-- Gear
---------------------------------------------------------------------------
local g = F("gearCheck")
local inside, kind, instance, durability = false, "none", 1, {}
function IsInInstance() return inside, kind end
function GetInstanceInfo() return "x", kind, 0, "", 0, 0, false, instance end
function GetInventoryItemDurability(slot) return durability[slot], durability[slot] and 100 end
local function Enter(i, k) inside, kind, instance = i ~= nil, k or "none", i or 1; Clear(); T.fire("PLAYER_ENTERING_WORLD"); T.run(5) end
worn, bags = { [16] = 6256 }, {}
Enter(329, "party"); assert(#alerts == 0, "off")
g:Set(true); T.run(5)
assert(Alerted("fishing pole"), Dump())
Enter(329, "party"); assert(#alerts == 0, "said already")
T.run(11 * 60, 5); Enter(); assert(not Alerted("fishing pole"), "fishing outside is fine")
T.combat = true; Enter(329, "party"); assert(#alerts == 0, "never in combat"); T.combat = false
T.fire("PLAYER_REGEN_ENABLED"); T.run(3); assert(Alerted("fishing pole"))
worn = {}; Clear(); T.fire("PLAYER_EQUIPMENT_CHANGED"); T.run(7); assert(Alerted("main hand is empty"))
-- Broken gear, unless Everyday already says it.
worn, durability = { [16] = 501 }, { [5] = 0 }
local dur = CF:Feature("qol", "durability"); dur:Set(true)
Enter(); assert(not Alerted("Broken"))
dur:Set(false); Enter(); assert(Alerted("Broken: chest"), Dump())
durability = {}
-- Argent Dawn: only if you have one with you.
Enter(329, "party"); assert(#alerts == 0)
bags = { { 12846, 1 } }
Enter(329, "party"); assert(Alerted("Put on your Argent Dawn Commission"), Dump())
bags, worn[13] = {}, 12846
T.run(11 * 60, 5)
Enter(533, "raid"); assert(#alerts == 0, "right where it belongs")
Enter(409, "raid"); assert(Alerted("Still wearing your Argent Dawn Commission"))
worn[13], bags = nil, { { 12846, 1 } }
T.run(11 * 60, 5)
C_Map.GetBestMapForUnit = function() return 2000 end
C_Map.GetMapInfo = function(m) return { parentMapID = m == 2000 and 1423 or nil } end
Enter(); assert(Alerted("Put on your"), "a town in the Plaguelands")
-- Ammo
T.class, worn[18], bags = "HUNTER", 500, { { 2512, 150 }, { 11284, 200 } }
Enter(); assert(Alerted("Only 150 shots left"), Dump())
g:SetOpt("ammo", false); T.run(11 * 60, 5); Enter(); assert(not Alerted("shots"))
function GetInventoryItemID() return SECRET end
Enter(); assert(#CF.log == 0)
g:Set(false)

---------------------------------------------------------------------------
-- Tarnished Undermine Real
---------------------------------------------------------------------------
local r, have = F("realLimit"), 100
C_CurrencyInfo.GetCurrencyInfo = function(id) assert(id == 3469); return { name = "Tarnished Undermine Real", quantity = have, maxQuantity = 165 } end
Clear(); r:Set(true); T.run(4); assert(#alerts == 0)
have = 155; T.fire("CURRENCY_DISPLAY_UPDATE", 3469, 155); T.run(4); assert(Alerted("155 of 165"))
Clear(); T.fire("CURRENCY_DISPLAY_UPDATE", 3469); T.run(4); assert(#alerts == 0)
have = 165; T.fire("CURRENCY_DISPLAY_UPDATE", 3469); T.run(4); assert(Alerted("is full"))
Clear(); have = SECRET; T.fire("CURRENCY_DISPLAY_UPDATE", 3469); T.run(4); assert(#alerts == 0)
r:Set(false)
