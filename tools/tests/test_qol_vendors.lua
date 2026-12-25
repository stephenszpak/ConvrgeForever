-- before: ConvrgeForeverDB = { modules = { qol = true, turnin = false, fishing = false } }
-- Vendors and loot in the Everyday module.
local CF = CF_NS
local function F(k) return CF:Feature("qol", k) end
local function Said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
    return false
end
local function Clear() T.printed = {} end

-- Bags: one bag of 16 slots, { id, count, quality }
local bags, used, buys = {}, {}, true
local money = 1000
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerNumFreeSlots = function(b)
    if b ~= 0 then return 0, 0 end
    local n = 16
    for _ in pairs(bags) do n = n - 1 end
    return n, 0
end
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bags[s]
    return i and { itemID = i[1], stackCount = i[2], quality = i[3], hasNoValue = i.noValue, isLocked = i.locked }
end
C_Container.UseContainerItem = function(_, s)
    used[#used + 1] = s
    if buys then money = money + 25 * bags[s][2]; bags[s] = nil end
end
C_Item.GetItemCount = function(id)
    id = tonumber(id) or tonumber(tostring(id):match("item:(%d+)"))
    local n = 0
    for _, i in pairs(bags) do if i[1] == id then n = n + i[2] end end
    return n
end
C_Item.GetItemInfo = function(id)
    local n = tonumber(id) or tonumber(tostring(id):match("item:(%d+)"))
    return "Item " .. n, "|Hitem:" .. n .. "|h[Item " .. n .. "]|h", 1, 1, 1, "", "", n == 77 and 1 or 20, "", 1,
        n == 501 and 90 or 25, 0, 0, n == 700 and 1 or 0
end
function GetMoney() return money end

local cost, guildPays, guildRepairs = 300, 0, 0
function CanMerchantRepair() return true end
function GetRepairAllCost() return cost, cost > 0 end
function RepairAllItems(guild)
    if guild then guildRepairs = guildRepairs + 1; cost = cost - guildPays
    else assert(money >= cost); money = money - cost; cost = 0 end
end
MerchantItemButton_OnModifiedClick = function() end
GameTooltip.SetMerchantItem = function() end
StaticPopup_Show = function(which, text, _, data)
    T.popups[#T.popups + 1] = { which = which, text = text, data = data }
end

T.fire("PLAYER_LOGIN")
CF.Open("qol", "vendors")
CF.Open("qol", "loot")

-- Everything off: a vendor visit changes nothing.
bags = { { 10, 2, 0 }, { 11, 1, 1 } }
T.fire("MERCHANT_SHOW"); T.run(3); T.fire("MERCHANT_CLOSED")
assert(cost == 300 and #used == 0)

-- Repair
local rep = F("repair")
rep:Set(true)
T.shift = true
T.fire("MERCHANT_SHOW"); T.run(1); T.fire("MERCHANT_CLOSED")
assert(cost == 300, "Shift skips it")
T.shift = false
T.fire("MERCHANT_SHOW")
assert(cost == 0 and money == 700 and Said("Repaired for 300c."))
T.fire("MERCHANT_CLOSED")
cost, money = 300, 200
Clear(); T.fire("MERCHANT_SHOW"); T.fire("MERCHANT_CLOSED")
assert(cost == 300 and Said("Not enough money"))
-- Guild pays part, you pay the rest.
function IsInGuild() return true end
function CanGuildBankRepair() return true end
rep:SetOpt("guild", true)
money, guildPays = 1000, 200
Clear(); T.fire("MERCHANT_SHOW"); T.run(3)
assert(cost == 0 and money == 900 and Said("200c from the guild bank") and Said("Repaired for 100c."), "guild first")
T.fire("MERCHANT_CLOSED")
-- The guild pays nothing after all.
cost, money, guildPays = 300, 1000, 0
Clear(); T.fire("MERCHANT_SHOW"); T.run(3)
assert(cost == 0 and money == 700 and not Said("guild bank"))
T.fire("MERCHANT_CLOSED")
-- Closed before the guild's answer: no paying from afar.
cost = 300
T.fire("MERCHANT_SHOW"); T.fire("MERCHANT_CLOSED"); T.run(3)
assert(cost == 300)
rep:SetOpt("guild", false)

-- Junk; and its money pays for the repair.
local junk = F("sellJunk")
junk:Set(true)
bags = {}
for i = 1, 14 do bags[i] = { 10, 1, 0 } end
bags[15], bags[16] = { 11, 1, 1 }, { 12, 1, 0, noValue = true }
used, money, cost = {}, 0, 300
Clear(); T.fire("MERCHANT_SHOW"); T.run(6)
assert(#used == 14 and bags[15] and bags[16] and Said("Sold 14 junk items for 350c."), table.concat(T.printed, "\n"))
assert(cost == 0 and money == 50 and not Said("Not enough"), "sold first, then repaired")
T.fire("MERCHANT_CLOSED")
-- A vendor who doesn't buy: one item offered (twice), then it stops.
buys, bags, used, cost = false, { { 10, 1, 0 }, { 10, 1, 0 }, { 10, 1, 0 } }, {}, 300
Clear(); T.fire("MERCHANT_SHOW"); T.run(6)
assert(#used == 2 and used[1] == used[2] and not Said("Sold") and Said("Not enough money"), #used)
T.fire("MERCHANT_CLOSED")
-- The vendor closes part way.
buys, used, cost = true, {}, 0
Clear(); T.fire("MERCHANT_SHOW"); T.run(0.25); T.fire("MERCHANT_CLOSED"); T.run(3)
assert(#used == 1 and Said("Sold 1 junk item for 25c."))
-- Never in combat, and never more than 12 with that option.
T.combat, used = true, {}
T.fire("MERCHANT_SHOW"); T.run(2); T.fire("MERCHANT_CLOSED")
assert(#used == 0)
T.combat = false
junk:SetOpt("buyback", true)
for i = 1, 14 do bags[i] = { 10, 1, 0 } end
T.fire("MERCHANT_SHOW"); T.run(4); T.fire("MERCHANT_CLOSED")
assert(#used == 12)
junk:Set(false); rep:Set(false)
used = {}
T.fire("MERCHANT_SHOW"); T.run(2); T.fire("MERCHANT_CLOSED")
assert(#used == 0)

-- Buying in bulk: sold in fives for 10, at most 20 in one purchase.
local sale = { name = "Item 50", price = 10, per = 5, stock = -1 }
local bought, delivers = {}, true
function GetMerchantItemInfo() return sale.name, 1, sale.price, sale.per, sale.stock, true, true, sale.special end
function GetMerchantItemLink() return "|Hitem:50|h[Item 50]|h" end
function GetMerchantItemMaxStack() return 20 end
function BuyMerchantItem(_, n)
    n = n or sale.per
    bought[#bought + 1] = n
    if not delivers then return end
    money = money - sale.price * n / sale.per
    if sale.stock > 0 then sale.stock = sale.stock - n / sale.per end
    local left = n
    for s = 1, 16 do
        local i = bags[s]
        if left > 0 and (not i or (i[1] == 50 and i[2] < 20)) then
            local put = math.min(left, 20 - (i and i[2] or 0))
            bags[s] = { 50, (i and i[2] or 0) + put, 1 }
            left = left - put
        end
    end
    assert(left == 0, "bought more than fits")
end
local slot = { GetID = function() return 3 end }
local bulk = F("bulkBuy")
T.fire("MERCHANT_SHOW")
T.alt = true
MerchantItemButton_OnModifiedClick(slot, "LeftButton")
assert(not bulk.win, "off: Alt-click does nothing")
T.fire("MERCHANT_CLOSED")
bulk:Set(true)
bags, money = {}, 1000
T.fire("MERCHANT_SHOW")
MerchantItemButton_OnModifiedClick(slot, "LeftButton")
local w = bulk.win
assert(w:IsShown() and w.most == 64 and w.lots == 4, "sixteen empty slots of 20")
w.box:SetText("48")
assert(w.lots == 10 and w.total:GetText() == "50 for 100c", w.total:GetText())
T.popups = {}
w.buy:Click()
assert(#bought == 0 and T.popups[1].text:find("Buy 50") and T.popups[1].text:find("100c"), "asks first")
Clear(); T.popups[1].data(); T.run(4)
assert(table.concat(bought, ",") == "20,20,10" and money == 900 and Said("Bought 50 |Hitem:50|h[Item 50]|h for 100c."))
-- Money, limited stock and a full bag cap it.
money = 35
MerchantItemButton_OnModifiedClick(slot); assert(w.most == 3)
money, sale.stock = 1000, 2
MerchantItemButton_OnModifiedClick(slot); assert(w.most == 2)
sale.stock = -1
for s = 1, 16 do bags[s] = bags[s] or { 9, 1, 1 } end
MerchantItemButton_OnModifiedClick(slot); assert(w.most == 2, "ten more fit in the last stack")
bags = {}
-- Nothing arrives: it stops asking.
bought, delivers = {}, false
MerchantItemButton_OnModifiedClick(slot); w.SetLots(20); w.buy:Click()
Clear(); T.popups[#T.popups].data(); T.run(10)
assert(#bought == 1 and Said("didn't arrive") and not bulk.job)
delivers = true
-- The price changes after you agreed.
bought = {}
MerchantItemButton_OnModifiedClick(slot); w.buy:Click()
sale.price = 11
T.popups[#T.popups].data(); T.run(2)
assert(#bought == 0 and Said("offer changed"))
sale.price = 10
-- The vendor closes: no more is bought, and an old question does nothing.
MerchantItemButton_OnModifiedClick(slot); w.SetLots(12); w.buy:Click()
T.popups[#T.popups].data()
T.fire("MERCHANT_CLOSED"); T.run(3)
assert(#bought == 1 and not w:IsShown() and Said("the vendor closed"))
T.popups[#T.popups].data(); T.run(2)
assert(#bought == 1)
-- Things that cost items: only as many as you can pay for; a cost we can't read is refused.
T.fire("MERCHANT_SHOW")
sale.special, sale.price, bags = true, 0, { { 60, 7, 1 } }
function GetMerchantItemCostInfo() return 1 end
function GetMerchantItemCostItem(_, j) if j == 1 then return 1, 3, "|Hitem:60|h[Item 60]|h" end end
MerchantItemButton_OnModifiedClick(slot)
assert(w.most == 2 and w.total:GetText() == "10 for 6 |Hitem:60|h[Item 60]|h", w.total:GetText())
function GetMerchantItemCostItem(_, j) if j == 1 then return 1, 3, "|Hcurrency:1|h[C]|h", "Badges" end end
w:Hide(); MerchantItemButton_OnModifiedClick(slot)
assert(not w:IsShown() and Said("Can't tell what that costs"))
sale.special, sale.price = nil, 10
MerchantItemButton_OnModifiedClick(slot)
bulk:Set(false)
assert(not w:IsShown())
T.fire("MERCHANT_CLOSED")
T.alt = false

-- Quest reward
local rewards = CreateFrame("Frame", "QuestInfoRewardsFrame", UIParent)
rewards.RewardButtons = {}
for i = 1, 3 do
    local b = CreateFrame("Button", nil, rewards)
    b.type = i < 3 and "choice" or "reward"
    b.GetID = function() return i < 3 and i or 1 end
    rewards.RewardButtons[i] = b
end
function GetNumQuestChoices() return 2 end
function GetQuestItemLink(_, i) return "|Hitem:" .. 499 + i .. "|h[x]|h" end
function GetQuestItemInfo() return "x", 1, 1 end
GetQuestReward = function() error("a reward was taken") end
local rv = F("rewardValue")
T.fire("QUEST_COMPLETE"); T.run(1); assert(not rv.mark)
rv:Set(true); rv:SetOpt("chat", true)
Clear(); T.fire("QUEST_COMPLETE"); T.run(1)
assert(rv.mark:IsShown() and rv.mark:GetParent() == rewards.RewardButtons[2] and Said("90c"))
T.fire("QUEST_FINISHED"); assert(not rv.mark:IsShown())
T.fire("QUEST_COMPLETE"); T.run(1); rv:Set(false); assert(not rv.mark:IsShown())

-- Looting
local loot, looted = {}, {}
function GetNumLootItems() return #loot end
function GetLootSlotType(i) return loot[i].money and 2 or 1 end
function GetLootSlotInfo(i) local l = loot[i]; return 1, "x", l.n or 1, nil, l.q or 1, l.locked, l.quest end
function GetLootSlotLink(i) return loot[i].id and "|Hitem:" .. loot[i].id .. "|h[x]|h" end
function LootSlot(i) looted[#looted + 1] = i end
local function Loot(auto)
    looted = {}
    T.fire("LOOT_READY", auto); T.fire("LOOT_OPENED", auto); T.fire("LOOT_READY", auto)
    table.sort(looted)
    return table.concat(looted, ",")
end
local fast, bind = F("fastLoot"), F("bindLoot")
bags = {}
loot = { { money = true }, { id = 10 }, { id = 700 }, { id = 11, locked = true } }
assert(Loot(true) == "")
fast:Set(true)
assert(Loot(false) == "", "auto loot is off")
assert(Loot(true) == "1,2,3", "once each")
T.fire("LOOT_CLOSED")
function GetCVarBool() return true end
function IsModifiedClick() return true end
assert(Loot(nil) == "", "the key turns auto loot off")
function IsModifiedClick() return false end
assert(Loot(nil) == "1,2,3")
T.fire("LOOT_CLOSED")
-- Full bags: money, and what tops up a stack.
for s = 1, 16 do bags[s] = { 11, 1, 1 } end
bags[1] = { 10, 19, 1 }
assert(Loot(true) == "1,2")
T.fire("LOOT_CLOSED")
bags[1] = { 10, 20, 1 }
assert(Loot(true) == "1")
T.fire("LOOT_CLOSED")
bags = {}
-- As master looter, the good items are left.
function IsInGroup() return true end
function GetLootMethod() return "master", 0 end
function GetLootThreshold() return 2 end
loot[2].q = 3
assert(Loot(true) == "1,3")
T.fire("LOOT_CLOSED")
loot[2].q = 1
function IsInGroup() return false end

-- Bind on pickup: left by auto loot, asked about when you click it yourself.
local hidden, confirmed = 0, {}
StaticPopup_Hide = function(which) if which == "LOOT_BIND" then hidden = hidden + 1 end end
function ConfirmLootSlot(i) confirmed[#confirmed + 1] = i end
T.fire("LOOT_BIND_CONFIRM", 3); assert(hidden == 0)
bind:Set(true)
assert(Loot(true) == "1,2", "left alone")
T.fire("LOOT_BIND_CONFIRM", 3); T.run(0.25)
assert(hidden == 2 and #confirmed == 0)
T.run(2); hidden = 0
T.fire("LOOT_BIND_CONFIRM", 3); assert(hidden == 0, "your own click still asks")
T.fire("LOOT_CLOSED")
Loot(false); T.fire("LOOT_BIND_CONFIRM", 3); assert(hidden == 0)
T.fire("LOOT_CLOSED")
bind:SetOpt("mode", "take")
assert(Loot(true) == "1,2,3")
T.fire("LOOT_BIND_CONFIRM", 3); assert(confirmed[1] == 3 and hidden == 1)
function IsInGroup() return true end
T.fire("LOOT_BIND_CONFIRM", 3); assert(#confirmed == 1, "a group is asked")
bind:SetOpt("group", true)
T.fire("LOOT_BIND_CONFIRM", 3); assert(#confirmed == 2)
bind:Set(false)
T.fire("LOOT_BIND_CONFIRM", 3); assert(#confirmed == 2)
T.fire("LOOT_CLOSED")

-- DELETE
local popup = CreateFrame("Frame")
popup.EditBox = CreateFrame("EditBox", nil, popup)
local open
StaticPopup_FindVisible = function(which) return which == open and popup or nil end
local del = F("typeDelete")
open = "DELETE_GOOD_ITEM"
StaticPopup_Show(open); assert(popup.EditBox:GetText() == "")
del:Set(true)
StaticPopup_Show(open); assert(popup.EditBox:GetText() == "DELETE")
del:Set(false); assert(popup.EditBox:GetText() == "")
StaticPopup_Show(open); assert(popup.EditBox:GetText() == "")

-- Lockboxes
local post
TooltipDataProcessor.AddTooltipPostCall = function(_, fn) post = fn end
C_Spell.GetSpellName = function(id) return id == 1809 and "Lockpicking" or "Spell " .. id end
local lines = {}
local tip = { AddLine = function(_, text, r, g) lines[#lines + 1] = { text, r, g } end }
local function Tip(id, ...)
    lines = {}
    local d = { id = id, lines = {} }
    for i, t in ipairs({ ... }) do d.lines[i] = { leftText = t } end
    post(tip, d)
    return lines[1]
end
local box = F("lockboxes")
box:Set(true)
assert(Tip(4637, "Steel Lockbox", "Locked")[1] == "Lockpicking needed: 175")
assert(not Tip(4637, "Steel Lockbox", "<Right Click to Open>"), "opened already")
assert(not Tip(SECRET, SECRET, "Locked") and Tip(4637, SECRET, "Locked"))
T.class = "ROGUE"
function GetNumSkillLines() return 2 end
function GetSkillLineInfo(i) if i == 1 then return "Class Skills", true end return "Lockpicking", nil, nil, 180, 0, 0, 300 end
assert(Tip(4637, "Locked")[2] == 0.4 and Tip(5760, "Locked")[2] == 1)
assert(Tip(99999, "Locked", "Requires Lockpicking (200)")[1] == "Lockpicking needed: 200. You have 180.")
box:Set(false)
assert(not Tip(4637, "Locked"))
