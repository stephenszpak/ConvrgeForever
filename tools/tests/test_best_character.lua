-- before: ConvrgeForeverDB = { modules = { best = true } }
-- Our part of the character window: on the game's list of stats, or beside the window; and the flat look.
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
CharacterFrame = CreateFrame("Frame", "CharacterFrame", UIParent); CharacterFrame:SetSize(400, 400); CharacterFrame:SetPoint("TOPLEFT", 20, -100)
-- A side tab that sticks out: the panel goes past it
local tab = CreateFrame("Frame", nil, CharacterFrame); tab:SetSize(50, 50); tab:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", 0, -30); CharacterFrame.ModeTabs = { Tabs = { tab } }
PaperDollFrame = CreateFrame("Frame", "PaperDollFrame", CharacterFrame); PaperDollFrame:Hide()
CR_DEFAULT_HIT_CAP_TOOLTIP = "bosses 8.00%% melee 17.00%% spells, Lvl %d 5,00%% melee 4,00%% spells"
local hit = 7
GetHitModifier, GetRangedHitModifier, GetSpellHitModifier, GetExpertise = function() return hit end, function() return hit end, function() return hit end, function() return 7 end
UnitStat = function(_, i) if hit == SECRET then return SECRET, SECRET end return 100 + i, 100 + i end
UnitAttackPower = function() return 200, 30, -10 end
UnitDefenseSkill = function() return 300, 40 end
local role = "melee"
X.Specs = function() return { { key = "SHAMAN.a", name = "Alpha", role = role, tree = 1 } } end
X.Spec = function() return "SHAMAN.a" end
X.Weights = function() return { STR = 1, AP = 2, HIT = 9, swing = 50, AGI = 0 } end
local ranked = 0
X.Rank = function(slot) ranked = ranked + 1; return { { item = { id = slot == 1 and 101 or 200 + slot } }, { item = { id = 300 + slot } } } end
X.Compare = function(id) return { percent = id == 301 and 4.2 or id == 305 and 9 or -1 } end
X.Caps = function() return { HIT = { 8, 0 } } end
X.OpenSlot = function(slot) OPENED = slot end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)

local f = CF:Feature("best", "characterPanel")
local function Row(text) text = (text == "Caps" or text == "Biggest Upgrades" or text == "No Enchant" or text == "All Stats") and text:upper() or text; for _, r in ipairs(PANEL.rows) do if r:IsShown() and tostring(r.text:GetText()):find(text, 1, true) then return r, r.value:GetText() end end end
local function Value(text) local _, v = Row(text); return v or "" end
local Sheet = CF.Crafts.Sheet; CF.Crafts.Sheet = function(...) PANEL = Sheet(...) return PANEL end
f:SetOpt("place", "auto"); f:Set(true); assert(not PANEL, "nothing before the window opens")
PaperDollFrame:Show(); f.host:GetScript("OnShow")(); T.run(8)
local OUT = ConvrgeForeverGearPanel
assert(OUT:IsShown() and Row("BIS FOR ALPHA") and OUT.tabs.list[1].text:GetText() == "Alpha" and OUT.score:GetText() ~= "" and OUT.level:GetText():find("[Ii]tem level"))
assert(Row("Hit").item.bar and Row("Attack power").item.bar == 1, "the bar is what a stat does for you")
OUT.tabs.list[2]:Click(); assert(Row("Agility") and Value("Defense") == "340" and not Row("Caps")); OUT.tabs.list[1]:Click()
assert(Value("Attack power") == "220" and Value("Strength") == "101" and not Row("Agility") and not Row("swing"))
assert(Value("Hit"):find("7%", 1, true)); f:SetOpt("stats", false)
assert(Value("Hit"):find("7% of 8%", 1, true) and Value("Expertise"):find("7% of 6.5%", 1, true) and Value("Hit"):find("ffcc33") and Value("Expertise"):find("66dd66"), Value("Hit"))
-- What a stat is worth is said in the role's own measure, never as a bare number
f:SetOpt("stats", true)
local function Tip(text) local said, r, add = {}, Row(text), GameTooltip.AddLine
    GameTooltip.AddLine = function(_, t) said[#said + 1] = t end; r:GetScript("OnEnter")(r); GameTooltip.AddLine = add; return table.concat(said, "|") end
assert(Tip("Hit") == "Hit|1% hit is worth as much as 4.5 attack power, up to the cap.|Your 7% adds up to 31.5 attack power.", Tip("Hit"))
assert(Tip("Strength") == "Strength|1 strength is worth as much as 0.5 attack power.|Your 101 adds up to 50.5 attack power.", Tip("Strength"))
assert(Tip("Attack power") == "Attack power|The baseline for Alpha: your other stats are compared to it.", Tip("Attack power"))
hit = 12; f:SetOpt("stats", true); assert(not Tip("Hit"):find("adds up"), "past the cap"); hit = 7
local theirs = X.Weights; X.Weights = function() return { STR = 1, HIT = 9 } end; f:SetOpt("stats", true)
assert(Tip("Strength"):find("The baseline", 1, true) and Tip("Hit"):find("9 strength", 1, true), "their own weights leave the measure out")
X.Weights = theirs; f:SetOpt("stats", false)
f:SetOpt("against", "level"); assert(Value("Hit"):find("7% of 5%", 1, true)); f:SetOpt("against", "boss")
role = "tank"; f:SetOpt("caps", true); assert(Value("Defense"):find("340 of 440", 1, true), Value("Defense"))
role = "caster"; f:SetOpt("caps", true); assert(Value("Spell hit"):find("7% of 17%", 1, true) and not Row("Expertise"))
role = "healer"; f:SetOpt("caps", true); assert(not Row("Caps")); role = "melee"
CR_DEFAULT_HIT_CAP_TOOLTIP = "changed"; f:SetOpt("caps", true); assert(Value("Hit"):find("of 8%", 1, true), "our own numbers then")
assert(Value("Old Set") == "2 of 3" and Value("No Enchant") == "2")
-- Most to gain: what's worn already isn't offered, the biggest first
assert(Value("Chest"):find("+9%", 1, true) and ranked == 15); Row("Chest"):Click(); assert(OPENED == 5)
for _, r in ipairs(PANEL.rows) do if r:IsShown() and r:GetScript("OnEnter") then r:GetScript("OnEnter")(r) end end
X.OpenSlot = nil; Row("Chest"):Click(); T.run(0.1)

-- Hidden in a fight: what was there stays, and it says so
hit, T.combat = SECRET, true; T.fire("PLAYER_REGEN_DISABLED"); T.run(1)
assert(Row("In combat") and Value("Hit"):find("7% of 8%", 1, true)); local n = ranked; T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(3); assert(ranked == n)
hit, T.combat = 9, false; T.fire("PLAYER_REGEN_ENABLED"); T.run(8); assert(not Row("In combat") and Value("Hit"):find("9% of 8%", 1, true) and ranked > n)

-- Folding, and which side
OUT.fold:Click(); assert(X.Fold("character") and not OUT:IsShown() and OUT.back:IsShown() and CF.db.best.folded.character)
OUT.back:Click(); assert(OUT:IsShown() and not OUT.back:IsShown() and not X.Fold("character"))
local point, _, _, x = OUT:GetPoint(1); assert(point == "TOPLEFT" and x == 54, x); f:SetOpt("place", "left"); assert(OUT:GetPoint(1) == "TOPRIGHT"); f:SetOpt("place", "auto")
InspectFrame = CreateFrame("Frame", "InspectFrame", UIParent); InspectFrame:SetSize(300, 400); InspectFrame:SetPoint("TOPLEFT", 500, -100); InspectFrame.ModeTabs = {}
X.Dock(OUT, CharacterFrame, "auto"); assert(OUT:GetPoint(1) == "TOPLEFT", "no room on the left")
-- On the game's own list: a child of it, so it comes and goes with it
CharacterStatsPaneScrollBox = CreateFrame("Frame", "CharacterStatsPaneScrollBox", CharacterFrame); f:SetOpt("place", "inside")
assert(OUT:GetParent() == CharacterStatsPaneScrollBox and OUT:IsVisible()); CharacterStatsPaneScrollBox:Hide(); assert(not OUT:IsVisible()); CharacterStatsPaneScrollBox:Show()
assert(not OUT.best:IsShown()); CF:Feature("best", "bisList"):Set(true); f:Draw(); assert(OUT.best:IsShown())
f:Set(false); assert(not OUT:IsShown() and not OUT.best:IsShown())
-- The flat look: the window's art see-through and given back, and nothing while EllesmereUI's skin is on
CharacterFrame.NineSlice = CreateFrame("Frame", nil, CharacterFrame); CharacterFrame.NineSlice:SetAlpha(0.8)
CharacterHeadSlotFrame = CreateFrame("Frame"); local skin, old = CF:Feature("best", "characterSkin"), CF.W.EUIThere
skin:Set(true); assert(CharacterFrame.NineSlice:GetAlpha() == 0 and CharacterHeadSlotFrame:GetAlpha() == 0); skin:Set(false)
assert(CharacterFrame.NineSlice:GetAlpha() == 0.8 and CharacterHeadSlotFrame:GetAlpha() == 1)
CF.W.EUIThere = function() return true end; skin:Set(true); assert(CharacterFrame.NineSlice:GetAlpha() == 0.8); skin:Set(false); CF.W.EUIThere = old
