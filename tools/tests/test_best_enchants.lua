-- before: ConvrgeForeverDB = { modules = { best = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- Enchants by weight: what fits, what the class can use, what can't be weighed, and what's on already.
local CF = CF_NS
local X = CF.Best
local GEAR = { [1] = { "INVTYPE_HEAD", 4, 4 }, [2] = { "INVTYPE_CHEST", 4, 4 }, [3] = { "INVTYPE_WEAPON", 2, 7 }, [4] = { "INVTYPE_2HWEAPON", 2, 8 }, [5] = { "INVTYPE_RANGED", 2, 2 },
    [6] = { "INVTYPE_SHIELD", 4, 6 }, [7] = { "INVTYPE_HAND", 4, 4 }, [8] = { "INVTYPE_FINGER", 4, 0 } }
local function ID(l) return type(l) == "number" and l or tonumber(tostring(l):match("item:(%d+)")) end
C_Item.GetItemInfoInstant = function(l) local g = GEAR[ID(l)] or { "INVTYPE_CHEST", 4, 1 }; return ID(l), "", "", g[1], 134400, g[2], g[3] end
local weights = { STR = 2, STA = 0.5, AGI = 1, WDMG = 1, DEF = 0.1, armor = 0.01 }
X.Weights = function() return weights end
local worn = {}
GetInventoryItemLink = function(_, slot) return worn[slot] end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local SPEC = X.Specs("WARRIOR")[1].key
X.SetSpec(SPEC)
local function Best(slot, item, level) return X.Enchants(slot, "item:" .. item, SPEC, level or 60)[1] end
assert(Best(10, 7).name == "Superior Strength" and Best(10, 7).stats.STR == 15, Best(10, 7).name)
assert(Best(5, 2).name:find("Stats"), Best(5, 2).name)
assert(#X.Enchants(11, "item:8", SPEC, 60) == 0, "nothing for a ring")
for _, e in ipairs(X.Enchants(16, "item:3", SPEC, 60)) do assert(not e.name:find("2H"), e.name) end
local two = X.Enchants(16, "item:4", SPEC, 60)
assert(two[1].stats.STR == 25, two[1].name)
local seen
for _, e in ipairs(two) do if e.name == "Crusader" then seen = e end end
assert(seen and seen.more and seen.score == 0, "listed, not weighed")
for _, e in ipairs(X.Enchants(18, "item:5", SPEC, 60)) do assert(e.item, "only scopes on a bow: " .. e.name) end
-- One class's arcanum is no other's
for _, e in ipairs(X.Enchants(1, "item:1", SPEC, 60)) do assert(e.name ~= "Death's Embrace") end
seen = nil
for _, e in ipairs(X.Enchants(1, "item:1", SPEC, 60)) do if e.name == "Presence of Might" then seen = true end end
assert(seen)
for _, e in ipairs(X.Enchants(1, "item:1", SPEC, 30)) do assert(e.name ~= "Presence of Might", "not at 30") end

-- What you wear: nothing on it, the best on it, something else, something unknown
worn[10], worn[5], worn[16] = "|Hitem:7:2563|h[Gloves]|h", "|Hitem:2|h[Chest]|h", "|Hitem:4:999999|h[Axe]|h"
T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(1)
local by = {}
UnitLevel = function() return 60 end
for _, r in ipairs(X.EnchantPlan(SPEC)) do by[r.slot] = r end
assert(by[10].gain == 0 and by[5].now == 0 and by[5].gain > 0 and by[5].name == nil and by[16].now == nil and by[16].name)

-- Who can do it
local K = CF.Crafts
K.Get = function(id) return { id = id, line = 333, name = "x", reagents = { { 10940, 2 } }, sources = {} } end
K.Known = function() return false end
K.Crafters.Mine = function() return { { name = "Me", you = true, lines = {} }, { name = "Alt", lines = { [333] = { rank = 300, set = { [by[5].best.spell] = true } } } } } end
K.Crafters.Guild = function() return {} end
local how = X.EnchantSpell(by[5].best)
assert(how.known == false and how.who[1] == "Alt" and #how.who == 1)
-- The window's page
CF:Feature("best", "bisList"):Set(true); local f = CF:Feature("best", "plannedEnchants"); f:Set(true)
SlashCmdList.CONVRGEFOREVER("bis enchants"); T.run(2)
local rows = X.ListWindow().enchants.data
assert(#rows == 3, #rows)
for _, r in ipairs(rows) do T.try("tip", r.tip, GameTooltip); T.try("click", r.onClick) end
f:SetOpt("missing", true); T.run(1); assert(#X.ListWindow().enchants.data == 2)
f:Set(false); T.run(1); assert(#X.ListWindow().enchants.data == 0)
