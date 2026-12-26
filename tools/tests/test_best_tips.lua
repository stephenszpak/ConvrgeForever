-- before: ConvrgeForeverDB = { modules = { best = true, stash = false } } T_CLASS = "MAGE"; T.class = "MAGE"; TIPS = {}; TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) TIPS[#TIPS + 1] = { kind, fn } end }; rawset(Enum, "TooltipDataType", { Item = 0, Spell = 1, Unit = 2 }); ShoppingTooltip1 = CreateFrame("GameTooltip", "ShoppingTooltip1", UIParent)
-- What a piece of gear would do for you, on its tooltip, with made-up weights.
local CF = CF_NS
local X, worn = CF.Best, {}
local ITEMS = {         -- worth, kind, level needed, binds
    [1] = { 10, "INVTYPE_HEAD", 1, 2 }, [2] = { 15, "INVTYPE_HEAD", 1, 2 }, [3] = { 4, "INVTYPE_HEAD", 1, 1 }, [4] = { 90, "INVTYPE_CHEST", 1, 2 },
    [5] = { 5, "INVTYPE_FINGER", 1, 2 }, [6] = { 9, "INVTYPE_HEAD", 70, 2 }, [7] = { 30, "INVTYPE_2HWEAPON", 1, 2 }, [8] = { 12, "INVTYPE_WEAPON", 1, 2 },
    [9] = { 5, "INVTYPE_HOLDABLE", 1, 2 }, [10] = { 1, "", 1, 0 }, [11] = { 20, "INVTYPE_HEAD", 1, 2, no = "you can't wear plate" }, [12] = { 10, "INVTYPE_HEAD", 1, 2 } }
local function ID(i) return type(i) == "number" and i or tonumber(tostring(i):match("item:(%d+)")) end
local function Link(id, suffix) return ("|Hitem:%d:0:0:0:0:0:%s|h[Thing %d]|h"):format(id, suffix or 0, id) end
C_Item.GetItemInfoInstant = function(i) local x = ITEMS[ID(i)]; return ID(i), "", "", x and x[2] or "", 134400, 4, 0 end
C_Item.GetItemInfo = function(i) local id = ID(i); local x = ITEMS[id]; if not x or x.late then return end return "Thing " .. id, Link(id), 3, 10, x[3], "", "", 1, x[2], 134400, 25, 4, 0, x[4] end
function GetInventoryItemLink(u, slot) return u == "player" and worn[slot] and Link(worn[slot]) or nil end
function GetInventoryItemID(u, slot) return u == "player" and worn[slot] or nil end
local asked, changed = 0, {}
local spec = "MAGE.fire"
X.Spec = function() return spec end
X.Specs = function(class) return class == "MAGE" and { { key = "MAGE.fire", name = "Fire" }, { key = "MAGE.frost", name = "Frost" } } or { { key = "ROGUE.combat", name = "Combat" } } end
X.OnChange = function(fn) changed[#changed + 1] = fn end
X.Usable = function(i, s, level) local x = ITEMS[ID(i)]; if x.no then return false, x.no end if x[3] > (level or 60) then return false, "It needs a level", "level" end return true end
X.Score = function(i, s) return ITEMS[ID(i)][1] * (s == "MAGE.frost" and ID(i) == 3 and 10 or 1) end
X.Compare = function(i, s)
    asked = asked + 1
    local was = X.Score(worn[1] or 0 == 1 and 1 or 1, s)
    local gain = X.Score(i, s) - was
    return { gain = gain, percent = gain, slot = 1, over = worn[1] and Link(worn[1]) or nil, unknown = ID(i) == 2 or nil }
end
X.Place = function(id) return id == 2 and 3 or nil end
X.Wanted = function(id) return id == 2 and "On your list" or nil end
worn[1] = 1
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local lines
function GameTooltip:AddLine(t) lines[#lines + 1] = t end
function ShoppingTooltip1:AddLine(t) lines[#lines + 1] = t end
function GameTooltip:AddDoubleLine(a, b) lines[#lines + 1] = a .. b end
local from
function GameTooltip:GetPrimaryTooltipInfo() return from end
local function Show(id, tt, link)
    lines = {}
    tt = tt or GameTooltip
    if tt._scripts.OnTooltipCleared then tt._scripts.OnTooltipCleared(tt) end
    for _, t in ipairs(TIPS) do if t[1] == 0 then t[2](tt, { id = id, hyperlink = link or Link(id) }) end end
    return table.concat(lines, "\n")
end
local f = CF:Feature("best", "upgradeTips")
assert(not Show(2):find("Fire")); assert(asked == 0)
f:Set(true); T.run(3)
local s = Show(2)
assert(s:find("+5.0%% for Fire Mage %(over Thing 1%)"), s); assert(s:find("plus an effect we can't weigh"), s)
assert(s:find("Number 3 we know for this slot") and s:find("On your list"), s)
local n = asked; Show(2); Show(2); assert(asked == n, "not kept")
for _, fn in ipairs(changed) do fn() end; Show(2); assert(asked == n + 1)
assert(Show(3):find("%-6.0%% for Fire Mage")); assert(Show(12):find("About the same for Fire Mage"))
assert(Show(11):find("Fire Mage: you can't wear plate")); f:SetOpt("why", false); assert(Show(11) == "")
assert(Show(6):find("For Fire Mage at level 70")); assert(Show(10) == "" and Show(2, ShoppingTooltip1) == "")
s = Show(1); assert(s == "", s); from = { getterName = "GetInventoryItem", getterArgs = { "player", 1 } }; assert(not Show(2):find("Fire Mage")); from = nil
-- Still loading: nothing is said, and it's asked again later
ITEMS[4].late = true; assert(Show(4) == ""); ITEMS[4].late = nil; assert(Show(4):find("Fire"))
-- Other specs
f:SetOpt("specs", true); assert(Show(3):find("+30.0%% for Frost"), Show(3)); f:SetOpt("specs", false)
-- Other characters: saved while played
local key; for k, c in pairs(CF.modules.best.db.chars) do key = k; assert(c.spec == "MAGE.fire" and c.gear[1] == Link(1) and c.level == 60, k) end
assert(key and key:find("^Tester%-"))
CF.modules.best.db.chars = { ["Alt-x"] = { name = "Alt", class = "ROGUE", realm = CF.Ruleset(), side = "Horde", spec = "ROGUE.combat", level = 40, gear = { [1] = Link(3), [16] = Link(7), [11] = Link(5) } },
    ["Far-y"] = { name = "Far", class = "ROGUE", realm = "elsewhere", side = "Horde", spec = "ROGUE.combat", level = 60, gear = { [1] = Link(3) } } }
assert(not Show(2):find("Alt")); f:SetOpt("alts", true)
for _, fn in ipairs(changed) do fn() end
s = Show(2); assert(s:find("+28.2%% for Alt, Combat") and not s:find("Far"), s)
assert(not Show(3):find("Alt"), "it binds when picked up")
from = { getterName = "GetBagItem", getterArgs = { 0, 1 } }; C_Container.GetContainerItemInfo = function() return { isBound = true } end
assert(not Show(2):find("Alt"), "it's bound"); from = nil
assert(not Show(8):find("Alt"), "one hand against two"); assert(Show(5) and not Show(5):find("Alt"), "has it")
assert(not Show(6):find("Alt"))
-- With a key
f:SetOpt("show", "SHIFT"); f:SetOpt("hint", true); s = Show(2); assert(s:find("Hold Shift") and not s:find("Fire"), s)
GameTooltip:Show(); T.shift = true; T.fire("MODIFIER_STATE_CHANGED", "LSHIFT", 1); assert(table.concat(lines, " "):find("Fire Mage")); T.shift = nil
-- In a fight: only what's known
f:SetOpt("show", "ALWAYS"); Show(2); T.combat = true; assert(Show(2):find("Fire Mage") and not Show(9):find("Fire")); T.combat = false
f:Set(false); assert(Show(2) == "")
