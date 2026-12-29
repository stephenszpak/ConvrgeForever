-- What may never be sold, mailed or destroyed without asking.
T.fire("PLAYER_LOGIN")
local CF, P = CF_NS, CF_NS.Protect
local item = { [100] = { "Worn Axe", 2, 0, "INVTYPE_WEAPON" }, [101] = { "Wool Cloth", 7, 5, "" }, [102] = { "Old Letter", 12, 0, "" },
    [103] = { "Odd Pole", 2, 20, "INVTYPE_2HWEAPON" }, [104] = { "Iron Key", 13, 0, "" }, [6948] = { "Hearthstone", 15, 0, "" } }
C_Item.GetItemInfoInstant = function(id) local i = item[id]; if i then return id, "", "", i[4], 1, i[2], i[3] end end
C_Item.GetItemInfo = function(id) return item[id] and item[id][1] end
assert(P.Why(100) == nil and P.Why(101) == nil)
for _, id in ipairs({ 102, 103, 104, 6948, 999 }) do assert(P.Why(id), id) end
assert(P.Why(nil) and P.Why("100"))

-- the player's list
local heard
P.OnChange(function(id) heard = id end)
P.Keep(100, true)
assert(P.Why(100) == "on your keep list" and heard == 100 and P.Why(100, nil, nil, { kept = true }) == nil)
P.Keep(100, false)
assert(not P.Why(100) and next(P.List()) == nil)

-- quests: the marker in the bag, and what an objective asks for
C_Container.GetContainerItemQuestInfo = function(bag) return { isQuestItem = bag == 1 } end
assert(P.Why(101, 1, 1) and not P.Why(101, 2, 1))
C_QuestLog.GetNumQuestLogEntries = function() return 1 end
C_QuestLog.GetInfo = function() return { questID = 5 } end
C_QuestLog.GetQuestObjectives = function() return { { type = "item", text = "3/10 Wool Cloth" } } end
T.fire("QUEST_LOG_UPDATE")
assert(P.Why(101) == "needed for a quest" and not P.Why(100))
C_QuestLog.GetNumQuestLogEntries = function() return 0 end
T.fire("QUEST_LOG_UPDATE")
assert(not P.Why(101))

-- equipment sets; ones that can't be read protect all gear, and only gear
C_EquipmentSet.GetEquipmentSetIDs = function() return { 0 } end
C_EquipmentSet.GetEquipmentSetInfo = function() return "Tank" end
C_EquipmentSet.GetItemIDs = function() return { [16] = 100 } end
assert(P.Why(100) == "in your set Tank")
C_EquipmentSet.GetItemIDs = nil
assert(P.Why(100) and not P.Why(101))
C_EquipmentSet.GetEquipmentSetIDs = function() error("no") end
assert(P.Why(100) == "can't be checked right now")
C_EquipmentSet.GetEquipmentSetIDs = function() return {} end
assert(not P.Why(100))
