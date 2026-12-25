-- before: ConvrgeForeverDB = { modules = { gold = false, stash = false, loot = false }, gold = { chars = { ["Alt-#70"] = { class = "MAGE", faction = "Horde", money = 25000, seen = 100 } } } }
-- The Characters page of Time Played: what it records, shows and forgets.
local CF = CF_NS
GetProfessions = function() return 1, nil, 3 end
GetProfessionInfo = function(i) return i == 1 and "Herbalism" or "First Aid", 1, i * 100, 300 end
C_Container.GetContainerNumSlots = function(b) return b <= 1 and 16 or 0 end
C_Container.GetContainerNumFreeSlots = function(b) return b == 0 and 7 or 5, b == 1 and 1 or 0 end      -- bag 1 is a quiver
GetInventoryItemDurability = function(s) if s == 5 then return 20, 80 elseif s == 6 then return 50, 50 end end
GetAverageItemLevel = function() return 60.4, 58.7 end
HasNewMail = function() return true end
RequestRaidInfo = function() T.asked = (T.asked or 0) + 1 end
GetNumSavedInstances = function() return 3 end
GetSavedInstanceInfo = function(i)
    if i == 1 then return "Molten Core", 42, 90000, 9, true, false, 0, true, 40, "40", 10, 4 end
    if i == 2 then return "Onyxia's Lair", 43, 90000, 9, false, false, 0, true, 40, "40", 1, 0 end      -- an old one
    return SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET
end
T.fire("PLAYER_LOGIN"); T.run(12)
local M = CF.modules.played
local f = CF:Feature("played", "characters")
local S = M.CharacterSheets
local function Get(key) for _, e in ipairs(S.All()) do if e.key == key then return e end end end

-- Off: nothing is recorded, and what others know is still listed.
T.fire("BAG_UPDATE_DELAYED"); T.run(3); T.fire("PLAYER_LOGOUT")
assert(not next(M.db.sheets or {}), "recorded while off")
local alt = Get("Alt-#70")
assert(alt and alt.money == 25000 and alt.class == "MAGE" and not alt.s)
CF.Open("played", "characters")

-- On
f:Set(true); T.run(4)
assert(T.asked == 1)
T.fire("UPDATE_INSTANCE_INFO")
local me = M.db.sheets["Tester-#70"]
assert(me and me.level == 60 and me.gear == 58 and me.wear == 25 and me.mail and me.rested == nil)
assert(me.free == 7 and me.slots == 16, "the quiver counted")
assert(#me.skills == 2 and me.skills[1].main and not me.skills[2].main and me.skills[2].rank == 300)
assert(#me.raids == 1 and me.raids[1].name == "Molten Core" and me.raids[1].done == 4)

-- Hidden values keep what was known.
local level, worn = UnitLevel, GetAverageItemLevel
UnitLevel = function() return SECRET end
GetAverageItemLevel = function() return SECRET, SECRET end
HasNewMail = function() return SECRET end
T.fire("PLAYER_EQUIPMENT_CHANGED"); T.run(3)
assert(me.level == 60 and me.gear == 58)
UnitLevel, GetAverageItemLevel = level, worn

-- Logging out doesn't wipe the bags, and rested is kept as a share of the level.
C_Container.GetContainerNumSlots = function() return 0 end
UnitLevel = function() return 20 end
GetMaxPlayerLevel = function() return 60 end
UnitXP, UnitXPMax = function() return 100 end, function() return 1000 end
GetXPExhaustion = function() return 750 end
T.fire("PLAYER_LOGOUT")
assert(me.free == 7 and me.rested == 0.75 and me.level == 20)

-- Forgetting: asks first, removes only this page's data, and playing it again brings it back.
M.db.sheets["Alt-#70"] = { name = "Alt", realm = "#70", class = "MAGE", faction = "Horde", seen = 200, skills = {} }
CF.Open("played", "characters")
S.Forget("Alt-#70")
assert(not M.db.sheets["Alt-#70"] and not Get("Alt-#70"))
assert(CF.db.gold.chars["Alt-#70"].money == 25000, "other data stays")
CF.db.gold.chars["Alt-#70"].seen = os.time() + 60
assert(Get("Alt-#70"), "back after it was played")
S.Forget("Tester-#70")
assert(Get("Tester-#70"), "the character you're on is always listed")
CF.Open("played", "characters")
f:Set(false)
M.db.sheets = {}
T.fire("BAG_UPDATE_DELAYED"); T.run(5)
assert(not next(M.db.sheets))
