-- before: ConvrgeForeverDB = { modules = { best = true } }
-- Marks on the slots of both windows, and the facts about worn gear.
local CF = CF_NS
local X = CF.Best
-- [id] = { level, quality, equip location, class, subclass, set }
ITEMS = { [101] = { 60, 4, "INVTYPE_HEAD", 4, 1, 77 }, [102] = { 50, 3, "INVTYPE_CHEST", 4, 1, 77 }, [103] = { 55, 3, "INVTYPE_2HWEAPON", 2, 10 },
    [104] = { 45, 2, "INVTYPE_RANGEDRIGHT", 2, 19 }, [105] = { 52, 3, "INVTYPE_FINGER", 4, 0 }, [106] = { 70, 4, "INVTYPE_HEAD", 4, 1 } }
local function ID(i) return type(i) == "number" and i or tonumber(tostring(i):match("item:(%d+)")) end
function LINK(id, enchant) return ("|cffffffff|Hitem:%d:%s::::::|h[Thing %d]|h|r"):format(id, enchant or "", id) end
C_Item.GetItemInfoInstant = function(i) local x = ITEMS[ID(i)]; if x then return ID(i), "", "", x[3], 134400, x[4], x[5] end end
C_Item.GetDetailedItemLevelInfo = function(i) local x = ITEMS[ID(i)]; return x and x[1] end
C_Item.GetItemInfo = function(i) local x = ITEMS[ID(i)]
    if x then return "Thing " .. ID(i), LINK(ID(i)), x[2], x[1], 1, "", "", 1, x[3], 134400, 25, x[4], x[5], 1, 0, x[6] end end
C_Item.GetItemSetInfo = function(id) return "Old Set" end
C_TooltipInfo.GetHyperlink = function() return { lines = { { type = 0, leftText = "Thing" }, { type = 15, leftText = "|cff00ff00Enchanted: Strength +7|r" } } } end
rawset(Enum, "TooltipDataLineType", { ItemEnchantmentPermanent = 15 })
ENCHANTED_TOOLTIP_LINE = "Enchanted: %s"
GEAR = { player = { [1] = LINK(101), [5] = LINK(102, 41), [16] = LINK(103), [18] = LINK(104), [11] = LINK(105) }, target = {} }
function GetInventoryItemLink(u, s) return GEAR[u] and GEAR[u][s] end
function GetInventoryItemID(u, s) return ID(GetInventoryItemLink(u, s) or "") end
X.Set = function() return { name = "Old Set", pieces = { 1, 2, 3 }, bonus = { { n = 2, stats = { HIT = 1 } }, { n = 3, stats = {}, unknown = { "Glows" } } } } end
PaperDollItemsFrame = CreateFrame("Frame", "PaperDollItemsFrame", UIParent); PaperDollItemsFrame:Hide()
local B = { [1] = "HeadSlot", [5] = "ChestSlot", [16] = "MainHandSlot", [17] = "SecondaryHandSlot", [2] = "NeckSlot", [18] = "RangedSlot" }
for _, n in pairs(B) do CreateFrame("Button", "Character" .. n, PaperDollItemsFrame); _G["Character" .. n] = _G["Character" .. n] or T.frames[#T.frames] end
function GetInventoryItemDurability(s) if s == 1 then return 20, 100 elseif s == 5 then return 90, 100 end end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)

-- The facts, with nothing on
local mine = X.Worn("player")
local id, enchant = X.LinkID(mine[5]); assert(id == 102 and enchant == 41 and select(2, X.LinkID(mine[1])) == nil and not X.LinkID(nil))
assert(X.EnchantText(mine[5]) == "Strength +7" and X.EnchantText(mine[1]) == nil)
assert(math.abs(X.Average(mine) - (60 + 50 + 55 * 2 + 45 + 52) / 17) < 0.01, "a two-hander counts twice")
local bare = X.Unenchanted(mine, 60); assert(#bare == 2 and bare[1] == 1 and bare[2] == 16, "wand and ring can't, chest has one")
assert(#X.Unenchanted(mine, 20) == 1, "nothing for the head at 20")
local sets = X.WornSets(mine); assert(#sets == 1 and sets[1].have == 2 and sets[1].size == 3 and sets[1].on == 1 and sets[1].next == 3)
GetInventoryItemLink = function(u, s) return s == 1 and SECRET or nil end; GetInventoryItemID = function() return SECRET end; assert(not next((X.Worn("target"))))
GetInventoryItemLink = function(u, s) return GEAR[u] and GEAR[u][s] end
GetInventoryItemID = function(_, s) return s == 2 and 9 or nil end; assert(select(2, X.Worn("player")) == true, "still loading"); GetInventoryItemID = function() end

-- Off nothing is made; on the marks come with the window
local f = CF:Feature("best", "slotMarks"); assert(not next(X.SlotMarks))
f:Set(true); assert(f:Opt("enchant") == "text"); f:SetOpt("enchant", "dot"); PaperDollItemsFrame:Show(); X.SlotWindows.character.host:GetScript("OnShow")(); T.run(1)
local head, chest, main, off, neck = X.SlotMarks[CharacterHeadSlot], X.SlotMarks[CharacterChestSlot], X.SlotMarks[CharacterMainHandSlot], X.SlotMarks[CharacterSecondaryHandSlot], X.SlotMarks[CharacterNeckSlot]
assert(head.level:GetText() == "60" and head.worn:GetText() == "20%" and chest.worn:GetText() == "")
assert(head.dot:IsShown() and chest.dot:IsShown() and head.dot:GetWidth() > chest.dot:GetWidth(), "missing is the bigger one")
assert(neck.empty:IsShown() and not off.empty:IsShown() and not head.empty:IsShown())
f:SetOpt("enchant", "text"); assert(chest.text:GetText() == "Strength +7" and head.text:GetText() == "No enchant")
f:SetOpt("missing", false); assert(not head.dot:IsShown() and head.text:GetText() == "")
X.Place = function(item) return item == 101 and 1 or 5 end; X.Wanted = function(item) return item == 102 and "wanted" end
f:SetOpt("star", true); assert(head.star:IsShown() and chest.star:IsShown() and not main.star:IsShown())
f:SetOpt("itemLevel", false); assert(head.level:GetText() == "")
-- New gear, in a fight too
T.combat = true; GEAR.player[1] = LINK(106, 5); f:SetOpt("itemLevel", true); T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(1); assert(head.level:GetText() == "70"); T.combat = false
UnitLevel = function() return 30 end; f:SetOpt("empty", true); assert(not neck.empty:IsShown(), "not while leveling")

-- The inspect window is loaded later
InspectFrame = CreateFrame("Frame", "InspectFrame", UIParent); InspectFrame.unit = "target"
InspectPaperDollItemsFrame = CreateFrame("Frame", "InspectPaperDollItemsFrame", InspectFrame); InspectHeadSlot = CreateFrame("Button", "InspectHeadSlot", InspectPaperDollItemsFrame)
GEAR.target[1] = LINK(101); T.fire("ADDON_LOADED", "Blizzard_InspectUI"); T.run(1)
local theirs = X.SlotMarks[InspectHeadSlot]; assert(theirs.level:GetText() == "60" and theirs.worn:GetText() == "", "their wear isn't known")
InspectFrame.unit = nil; T.fire("INSPECT_READY", SECRET); T.run(1)
f:SetOpt("inspect", false); assert(not X.SlotWindows.inspect.host:IsShown())
f:Set(false); assert(not X.SlotWindows.character.host:IsShown())
