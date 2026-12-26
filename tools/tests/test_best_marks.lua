-- before: ConvrgeForeverDB = { modules = { best = true, market = true, loot = true } } IsFishingLoot = function() return false end; hooks = {}; MerchantFrame = CreateFrame("Frame", "MerchantFrame", UIParent); MerchantFrame.selectedTab, MerchantFrame.page = 1, 1; MerchantFrame:Hide(); function MerchantFrame_Update() end; function QuestInfo_Display() end
-- Arrows on what's better than what you wear: bags, quest rewards, vendors, loot, rolls, the auction house.
local CF = CF_NS
local X = CF.Best
local GAIN = { [2] = 5, [3] = -2, [4] = 0.4, [5] = 12, [7] = 3 }        -- 6: not gear
local function ID(i) return type(i) == "number" and i or tonumber(tostring(i):match("item:(%d+)")) end
local function Link(id) return ("|Hitem:%d|h[Thing %d]|h"):format(id, id) end
C_Item.GetItemInfoInstant = function(i) return ID(i), "", "", GAIN[ID(i)] and "INVTYPE_HEAD" or "", 134400, 4, 0 end
C_Item.GetItemInfo = function(i) return "Thing " .. ID(i), Link(ID(i)), 3, 10, 1, "", "", 1, "INVTYPE_HEAD", 134400, 25, 4, 0, 2 end
local late = {}
X.Spec, X.Usable = function() return "SHAMAN.elemental" end, function() return true end
X.Specs = function() return { { key = "SHAMAN.elemental", name = "Elemental" } } end
local asked = 0
X.Compare = function(i) asked = asked + 1; if late[ID(i)] then return nil end return { gain = GAIN[ID(i)], percent = GAIN[ID(i)], slot = 1 } end
local change; X.OnChange = function(fn) change = fn end
X.Place, X.Wanted = function(id) return id == 5 and 1 or 9 end, function() end
local function Button(id, parent) local b = CreateFrame("Button", nil, parent or UIParent); b:SetSize(37, 37); b.GetID = function() return id end; return b end
-- Our mark on a button: { arrow, text } showing, or nil
local function Mark(b)
    for _, fr in ipairs(T.frames) do if fr._parent == b and rawget(fr, "arrow") and rawget(fr, "star") and fr:IsShown() then return fr end end
end
local bag, here = {}, { 2, 3, 6, 4, 5 }
C_Container.GetContainerItemLink = function(b, s) return b == 0 and here[s] and Link(here[s]) or nil end
ContainerFrame1 = CreateFrame("Frame", "ContainerFrame1", UIParent)
for i = 1, 6 do bag[i] = Button(i, ContainerFrame1); bag[i].GetBagID = function() return 0 end end
function ContainerFrame1:EnumerateValidItems() return ipairs(bag) end
function ContainerFrame1:UpdateItems() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
ContainerFrame1:UpdateItems(); T.run(1); assert(asked == 0 and not Mark(bag[1]))
local f = CF:Feature("best", "upgradeMarks")
f:Set(true); T.run(1)
local m = Mark(bag[1]); assert(m and m.arrow:IsShown() and m.text:GetText() == "+5.0" and not m.star:IsShown())
assert(not Mark(bag[2]) and not Mark(bag[3]) and Mark(bag[4]) and Mark(bag[5]).text:GetText() == "+12" and not Mark(bag[6]))
for k in pairs(bag[1]) do assert(k:sub(1, 1) == "_" or k == "GetID" or k == "GetBagID", "wrote " .. k) end
-- Things move, options change
here[1], here[2] = 3, 2; ContainerFrame1:UpdateItems(); assert(not Mark(bag[1]) and Mark(bag[2]))
f:SetOpt("least", 1); T.run(1); assert(not Mark(bag[4]) and Mark(bag[5])); f:SetOpt("least", 0)
f:SetOpt("percent", false); T.run(1); assert(not Mark(bag[5]).text:IsShown() and Mark(bag[5]).arrow:IsShown()); f:SetOpt("percent", true)
f:SetOpt("star", true); T.run(1); assert(Mark(bag[5]).star:IsShown() and not Mark(bag[2]).star:IsShown())
C_EquipmentSet.GetEquipmentSetIDs = function() return { 1 } end; C_EquipmentSet.GetItemIDs = function() return { [1] = 3 } end
f:SetOpt("sets", true); T.fire("EQUIPMENT_SETS_CHANGED"); T.run(1); assert(Mark(bag[1]).set:IsShown() and not Mark(bag[1]).arrow:IsShown())
f:SetOpt("sets", false); f:SetOpt("star", false); T.run(1); assert(not Mark(bag[1]))
f:SetOpt("bags", false); assert(not Mark(bag[2])); ContainerFrame1:UpdateItems(); assert(not Mark(bag[2])); f:SetOpt("bags", true); T.run(1); assert(Mark(bag[2]))
-- Kept: painting again asks nothing; worn gear changes: it does. What's loading comes later
local n = asked; ContainerFrame1:UpdateItems(); assert(asked == n); change(); T.run(1); assert(asked > n)
here[6], late[7] = 7, true; ContainerFrame1:UpdateItems(); assert(not Mark(bag[6])); late[7] = nil; T.run(2); assert(Mark(bag[6]))
-- Combat: only what's known
T.combat = true; change(); here[1] = 5; ContainerFrame1:UpdateItems(); n = asked; assert(not Mark(bag[1])); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(Mark(bag[1]))

-- Quest rewards: all that's better, the best choice biggest
QuestInfoFrame = CreateFrame("Frame", "QuestInfoFrame", UIParent)
QuestInfoRewardsFrame = CreateFrame("Frame", "QuestInfoRewardsFrame", UIParent)
local R = {}
for i, id in ipairs({ 2, 5, 3 }) do R[i] = Button(i, QuestInfoRewardsFrame); R[i].type, R[i].objectType, R[i].Icon = "choice", "item", R[i]:CreateTexture() end
QuestInfoRewardsFrame.RewardButtons = R
function GetQuestItemLink(kind, i) return kind == "choice" and Link(({ 2, 5, 3 })[i]) or nil end
QuestInfo_Display(); T.run(0.5)
assert(Mark(R[1]) and Mark(R[2]) and not Mark(R[3]) and Mark(R[2]).arrow:GetWidth() > Mark(R[1]).arrow:GetWidth())
assert(Mark(R[2]).arrow:GetPoint() == "BOTTOMLEFT", "the vendor coin is at the top left")
-- Vendors
for i = 1, 12 do _G["MerchantItem" .. i .. "ItemButton"] = Button(i, MerchantFrame) end
function GetMerchantItemLink(i) return ({ Link(3), Link(2), [11] = Link(5) })[i] end
MerchantFrame:Show(); MerchantFrame_Update(); assert(not Mark(MerchantItem1ItemButton) and Mark(MerchantItem2ItemButton))
MerchantFrame.page = 2; MerchantFrame_Update(); assert(Mark(MerchantItem1ItemButton) and not Mark(MerchantItem2ItemButton))
MerchantFrame.selectedTab = 2; MerchantFrame_Update(); assert(not Mark(MerchantItem1ItemButton)); MerchantFrame:Hide()
-- The loot window
LootFrame = CreateFrame("Frame", "LootFrame", UIParent)
local row = CreateFrame("Frame", nil, LootFrame); row.Item = Button(1, row); local slot = 1; row.GetSlotIndex = function() return slot end
LootFrame.ScrollBox = { ForEachFrame = function(_, fn) fn(row) end }
function GetLootSlotLink(i) return i == 1 and Link(5) or nil end
T.fire("LOOT_OPENED"); assert(Mark(row.Item)); slot = 2; T.run(0.5); assert(not Mark(row.Item)); LootFrame:Hide(); T.run(1); assert(not f.looting)
-- Rolls, the game's window and our bar; the auction house's Buy tab
GroupLootFrame1 = CreateFrame("Frame", "GroupLootFrame1", UIParent); GroupLootFrame1.IconFrame = Button(1, GroupLootFrame1); GroupLootFrame1.rollID = 9
function GetLootRollItemLink() return Link(5) end
T.fire("START_LOOT_ROLL", 9, 60000); T.run(0.5); assert(Mark(GroupLootFrame1.IconFrame))
assert(X.RollText(Link(5)):find("+12%%") and not X.RollText(Link(3)) and X.BuyText("item:2"):find("+5.0%%") and not X.BuyText("item:6"))
f:SetOpt("market", false); assert(not X.BuyText("item:2")); f:SetOpt("market", true)
CF:Feature("market", "panel"):Set(true); CF:Feature("market", "buy"):Set(true)
T.ah.goods[2] = { { 100, 1 } }; T.OpenAH(); T.run(1); assert(CF.Market.Buying.Show(2)); T.run(1)
local found; for _, fr in ipairs(T.frames) do if rawget(fr, "usual") and rawget(fr, "offers") then found = fr.name:GetText() end end
assert(found and found:find("+5.0%%"), found); T.ShutAH()
-- EllesmereUI's bags, through their own way in; off: nothing is left
local paint, eb = nil, Button(1)
EUI_Bags = { RegisterItemOverlayIcon = function(_, fn) paint = fn end, UnregisterItemOverlayIcon = function() paint = nil end }
f:SetOpt("size", 14); T.run(1); paint(eb, { bag = 0, slot = 1, itemLink = Link(2) }); assert(Mark(eb)); paint(eb, { bag = 0, slot = 0 }); assert(not Mark(eb)); paint(eb, { bag = 0, slot = 1, itemLink = Link(2) })
f:Set(false); assert(not paint)
for _, b in ipairs({ bag[1], bag[2], R[1], R[2], eb, GroupLootFrame1.IconFrame }) do assert(not Mark(b)) end
ContainerFrame1:UpdateItems(); MerchantFrame:Show(); MerchantFrame_Update(); T.run(2); assert(not Mark(bag[1]) and not X.RollText(Link(5)))
