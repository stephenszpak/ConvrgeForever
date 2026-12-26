-- before: ConvrgeForeverDB = { modules = { best = true } }
-- The panel beside the character window.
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
X.OpenSlot = function(slot) OPENED = slot end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)

local f = CF:Feature("best", "characterPanel")
local function Row(text) for _, r in ipairs(PANEL.rows) do if r:IsShown() and tostring(r.text:GetText()):find(text, 1, true) then return r, r.value:GetText() end end end
local function Value(text) local _, v = Row(text); return v or "" end
local Sheet = CF.Crafts.Sheet; CF.Crafts.Sheet = function(...) PANEL = Sheet(...) return PANEL end
f:Set(true); assert(not PANEL, "nothing before the window opens")
PaperDollFrame:Show(); f.host:GetScript("OnShow")(); T.run(8)
assert(PANEL:IsShown() and Value("Spec") == "Alpha" and Row("Gear score"))
assert(Value("Attack power") == "220" and Value("Strength") == "101" and not Row("Agility") and not Row("swing"))
assert(Value("Hit"):find("7%", 1, true)); f:SetOpt("stats", false)
assert(Value("Hit"):find("7% of 8%", 1, true) and Value("Expertise"):find("7% of 6.5%", 1, true) and Value("Hit"):find("ffcc33") and Value("Expertise"):find("66dd66"), Value("Hit"))
f:SetOpt("against", "level"); assert(Value("Hit"):find("7% of 5%", 1, true)); f:SetOpt("against", "boss")
role = "tank"; f:SetOpt("caps", true); assert(Value("Defense"):find("340 of 440", 1, true), Value("Defense"))
role = "caster"; f:SetOpt("caps", true); assert(Value("Spell hit"):find("7% of 17%", 1, true) and not Row("Expertise"))
role = "healer"; f:SetOpt("caps", true); assert(not Row("Caps")); role = "melee"
CR_DEFAULT_HIT_CAP_TOOLTIP = "changed"; f:SetOpt("caps", true); assert(Value("Hit"):find("of 8%", 1, true), "our own numbers then")
assert(Value("Old Set") == "2 of 3" and Value("No enchant") == "2")
-- Most to gain: what's worn already isn't offered, the biggest first
assert(Value("Chest"):find("+9%", 1, true) and ranked == 15); Row("Chest"):Click(); assert(OPENED == 5)
for _, r in ipairs(PANEL.rows) do if r:IsShown() and r:GetScript("OnEnter") then r:GetScript("OnEnter")(r) end end
X.OpenSlot = nil; Row("Chest"):Click(); T.run(0.1)

-- Hidden in a fight: what was there stays, and it says so
hit, T.combat = SECRET, true; T.fire("PLAYER_REGEN_DISABLED"); T.run(1)
assert(Row("In combat") and Value("Hit"):find("7% of 8%", 1, true)); local n = ranked; T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(3); assert(ranked == n)
hit, T.combat = 9, false; T.fire("PLAYER_REGEN_ENABLED"); T.run(8); assert(not Row("In combat") and Value("Hit"):find("9% of 8%", 1, true) and ranked > n)

-- Folding, and which side
PANEL.rows[1]:Click(); assert(X.Fold("character") and not Row("Spec") and CF.db.best.folded.character); PANEL.rows[1]:Click(); assert(Row("Spec") and not X.Fold("character"))
local point, _, _, x = PANEL:GetPoint(1); assert(point == "TOPLEFT" and x == 54, x); f:SetOpt("side", "left"); assert(PANEL:GetPoint(1) == "TOPRIGHT"); f:SetOpt("side", "auto")
InspectFrame = CreateFrame("Frame", "InspectFrame", UIParent); InspectFrame:SetSize(300, 400); InspectFrame:SetPoint("TOPLEFT", 500, -100); InspectFrame.ModeTabs = {}
X.Dock(PANEL, CharacterFrame, "auto"); assert(PANEL:GetPoint(1) == "TOPLEFT", "no room on the left")
f:Set(false); assert(not PANEL:IsShown())
