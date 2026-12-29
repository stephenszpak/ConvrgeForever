-- before: ConvrgeForeverDB = { modules = { best = true } }
-- The panel beside the inspect window, and the players kept.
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
local G = "Player-70-1"
local uid = { player = "Player-70-0000ABCD", target = G }
UnitGUID = function(u) return uid[u] end
UnitName = function(u) if u == "target" then return "Anna", "Reed" elseif u == "player" then return "Tester" end end
UnitClass = function(u) return "Mage", "MAGE", 8 end
C_PaperDollInfo = { GetInspectItemLevel = function() return 58.25 end }
Constants = Constants or {}; Constants.TraitConsts = { INSPECT_TRAIT_CONFIG_ID = -1 }
local valid = true
C_Traits = { HasValidInspectData = function() return valid end, GetConfigInfo = function(c) return c == -1 and { treeIDs = { 9 } } or nil end,
    GetGroupDisplayInfoByTreeID = function() return { { groupID = 1, displayName = "Fire" }, { groupID = 2, displayName = "Arcane" } } end,
    GetTreeNodes = function() return { 1, 2, 3 } end,
    GetNodeInfo = function(_, id) return ({ { ID = 1, posX = 100, groupIDs = { 2 }, currentRank = 5 }, { ID = 2, posX = 900, groupIDs = { 1 }, currentRank = 3 }, { ID = 3, posX = 950, groupIDs = { 1 }, currentRank = 4 } })[id] end }
X.Specs = function() return { { key = "MAGE.arcane", name = "Arcane", tree = 1 }, { key = "MAGE.fire", name = "Fire", tree = 2 } } end
X.Spec = function() return "MAGE.fire" end
X.Compare = function() return { percent = 3 } end
NotifyInspect = function() ASKED = true end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)

local f = CF:Feature("best", "inspectPanel")
local PANEL
local Sheet = CF.Crafts.Sheet; CF.Crafts.Sheet = function(...) local s = Sheet(...); PANEL = PANEL or s; return s end
local function Value(text, p) for _, r in ipairs((p or PANEL).rows) do if r:IsShown() and tostring(r.text:GetText()):find(text, 1, true) then return tostring(r.value:GetText()), r end end return "" end
f:Set(true); T.fire("INSPECT_READY", G); T.run(3); assert(not PANEL and not CF.db.best.inspected, "only the player's own inspecting")

InspectFrame = CreateFrame("Frame", "InspectFrame", UIParent); InspectFrame:SetSize(300, 400); InspectFrame:SetPoint("TOPLEFT", 20, -100)
InspectFrame.ModeTabs = {}; InspectFrame.unit = "target"; GEAR.target = { [1] = LINK(106), [16] = LINK(103, 7) }
T.fire("ADDON_LOADED", "Blizzard_InspectUI"); T.fire("INSPECT_READY", G); T.run(0.5)
assert(PANEL:IsShown() and Value("Anna Reed") == "60" and Value("Item level") == "58.2" and Value("Fire") == "5/7", Value("Fire"))
assert(X.InspectSpec("target") == "MAGE.fire" and X.InspectSpec("player") == nil)
local levels; for _, r in ipairs(PANEL.rows) do if r:IsShown() and r.text:GetText() == "Head" then levels = r.value:GetText() end end
assert(Value("No Enchant") == "1" and levels:find("70 .*%+10") and Value("Main hand"):find("55 .*="), levels)
-- Gear that comes in later is added
GEAR.target[5] = LINK(102); GetInventoryItemID = function(u, s) return nil end
T.fire("INSPECT_READY", G); T.run(1); assert(CF.db.best.inspected[G].items[5]:find("^item:102") and not CF.db.best.inspected[G].items[5]:find("|"))
for _, r in ipairs(PANEL.rows) do if r:IsShown() and r:GetScript("OnEnter") then r:GetScript("OnEnter")(r) end end
local _, copy = Value("Copy as text"); copy:Click(); local text = ConvrgeForeverTextBox.edit:GetText()
assert(text:find("Anna Reed, level 60 Mage, Fire (5/7)", 1, true) and text:find("Thing 106 (70)", 1, true) and text:find("Strength +7", 1, true) and text:find("No enchant: ") and text:find("Old Set: 1 of 3"), text)

-- Somebody hidden; talents that can't be read; a fight
uid.target = SECRET; f:SetOpt("compare", true); assert(PANEL.rows[2].text:GetText():find("Unavailable"))
uid.target, valid = "Player-70-2", false; T.fire("INSPECT_READY", "Player-70-2"); T.run(1); assert(Value("Talents"):find("unavailable", 1, true))
uid.target, T.combat = "Player-70-3", true; T.fire("INSPECT_READY", "Player-70-3"); T.run(1); assert(PANEL.rows[2].text:GetText():find("after combat"))
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(CF.db.best.inspected["Player-70-3"]); T.fire("INSPECT_READY", SECRET); T.run(1)

-- The list: newest first, a hundred at most, sixty days
for i = 1, 120 do CF.db.best.inspected["x" .. i] = { name = "P" .. i, class = "MAGE", level = 60, items = {}, average = 1, t = time() - i } end
CF.db.best.inspected.old = { name = "Old", items = {}, t = time() - 61 * 86400 }; CF.db.best.inspected.bad = 5
local list = X.Inspected(); assert(#list == 100 and list[1].r.t >= list[2].r.t and not CF.db.best.inspected.old and not CF.db.best.inspected.bad)
SlashCmdList.CONVRGEFOREVER("inspected"); T.run(0.1); local w = ConvrgeForeverInspected; assert(w:IsShown() and #w.list.data == 100 and not w.sheet:IsShown())
for _, d in ipairs(w.list.data) do if d.cols[1]:find("Anna") then d.onClick() break end end
assert(w.sheet:IsShown() and Value("Anna Reed", w.sheet) == "60")
f:Set(false); assert(not PANEL:IsShown() and not ASKED)
