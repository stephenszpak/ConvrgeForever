-- before: ConvrgeForeverDB = { modules = { loot = true } }
-- The food and drink bar: what it picks, and that nothing secure changes in combat.
local CF = CF_NS
local L = CF.Loot
local f = CF:Feature("loot", "foodBar")
local bags, level = {}, 60
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemInfo = function(b, s) local i = b == 0 and bags[s]; return i and { itemID = i[1], stackCount = i[2] } end
C_Item.GetItemCount = function(id)
    local n = 0
    for _, i in pairs(bags) do if i[1] == id then n = n + i[2] end end
    return n
end
function UnitLevel() return level end
local driver
function RegisterStateDriver(_, _, v) assert(not T.combat); driver = v end
function UnregisterStateDriver() assert(not T.combat); driver = nil end
local function Bar() return _G.ConvrgeForeverFoodBar end
local function B(kind) return _G["ConvrgeForeverFoodBar" .. kind] end
local function Item(kind) return B(kind):GetAttribute("item") end
local function Bags(t) bags = t; T.fire("BAG_UPDATE_DELAYED"); T.run(1) end

-- The facts
assert(L.FoodFacts(8952).food == 2585 and L.FoodFacts(8952).needs == 45 and not L.FoodFacts(8952).conjured)
assert(L.FoodFacts(8079).conjured and L.FoodFacts(13928).buff and not L.FoodFacts(6948))
assert(L.FoodBest("food", 60) == 2585 and L.FoodBest("food", 5) == 295 and L.FoodBest("mana", 60) == 1800 and L.FoodBest("food", 1) == 0)

T.fire("PLAYER_LOGIN"); T.run(1)
assert(not Bar(), "off: no bar")
-- Turned on during a fight: made once it ends.
T.combat = true
f:Set(true); T.run(1)
assert(f.active and not Bar())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(Bar() and not Bar():IsShown(), "nothing to show yet")

Bags({ { 8952, 5 }, { 4540, 20 }, { 13928, 3 }, { 8766, 4 }, { 8079, 10 }, { 14530, 6 }, { 13446, 2 }, { 929, 9 }, { 13444, 1 }, { 19013, 1 } })
assert(Bar():IsShown())
assert(Item("food") == "item:8952", "the best one that isn't buff food")
assert(Item("water") == "item:8079", "conjured first")
assert(Item("bandage") == "item:14530" and B("bandage"):GetAttribute("unit1") == "player")
assert(Item("health") == "item:13446" and Item("mana") == "item:13444" and Item("stone") == "item:19013")
assert(B("food").icon.count:GetText() == "5" and Bar():GetWidth() == 6 * 35 - 3)
-- Conjured, but far weaker: the good one goes first. A level that's too low rules things out.
Bags({ { 8952, 5 }, { 5349, 20 } }); assert(Item("food") == "item:8952")
level = 20; Bags({ { 8952, 5 }, { 4541, 2 } }); assert(Item("food") == "item:4541")
level = 60
C_PlayerInfo = { CanUseItem = function(id) return id ~= 8952 end }
Bags({ { 8952, 5 }, { 4541, 2 } }); assert(Item("food") == "item:4541", "the client says no")
C_PlayerInfo = nil
Bags({ { 8952, 5 }, { 13928, 2 } })
f:SetOpt("buffs", true); assert(Item("food") == "item:8952")
Bags({ { 13928, 2 } }); assert(Item("food") == "item:13928")
f:SetOpt("buffs", false); assert(not B("food"):IsShown() and not Bar():IsShown())

-- In combat only the counts move.
Bags({ { 13446, 2 }, { 929, 9 } })
T.combat = true; T.fire("PLAYER_REGEN_DISABLED")
Bags({ { 929, 9 }, { 8952, 1 } })
assert(Item("health") == "item:13446" and B("health").icon.count:GetText() == "0" and B("health"):IsShown())
assert(not B("food"):IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(Item("health") == "item:929" and B("food"):IsShown())
-- Hidden counts and cooldowns don't break it.
local count = C_Item.GetItemCount
C_Item.GetItemCount = function() return SECRET end
C_Container.GetItemCooldown = function() return SECRET, SECRET, SECRET end
T.fire("BAG_UPDATE_COOLDOWN"); T.run(1)
C_Item.GetItemCount = count

-- Options
f:SetOpt("direction", "DOWN"); assert(Bar():GetHeight() == 2 * 35 - 3 and Bar():GetWidth() == 32)
f:SetOpt("combat", "OUT"); assert(driver and driver:find("combat"))
f:SetOpt("hideEmpty", false); assert(B("stone"):IsShown() and not Item("stone"))
f:SetOpt("stone", false); assert(not B("stone"):IsShown())
CF.Layout.Open(); T.run(0.5); CF.Layout.Close()

-- Off, also when that happens in a fight.
T.combat = true; f:Set(false); T.run(1)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(not Bar():IsShown() and not driver and not Item("health"))
Bags({ { 13446, 2 } }); assert(not Item("health"))
