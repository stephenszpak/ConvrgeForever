-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Journal: quests that send you into a dungeon, wherever they're from, and the new ones of WoW Forever.
local CF = CF_NS
local done, entries = {}, {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_QuestLog.GetNumQuestLogEntries = function() return #entries, #entries end
C_QuestLog.GetInfo = function(i) return entries[i] end
C_QuestLog.GetQuestObjectives = function() return {} end
C_QuestLog.ReadyForTurnIn = function() return false end
UnitLevel = function() return 60 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local J = CF.Journal
local function Has(map, id, name)
    for _, q in ipairs(J.DungeonQuests(map, name)) do if q == id then return true end end
    return false
end
-- Every place we name is one, and every quest is known
for name, ids in pairs(CF.DUNGEON_QUESTS.IN) do
    local place
    for _, p in ipairs(CF.Best.Places()) do if p.name == name then place = p end end
    assert(place, name)
    for id in ids:gmatch("%d+") do id = tonumber(id); assert(J.Quest(id) and Has(place.map, id, name) and Has(place.map, id), id) end
end
for _, i in ipairs(J.Instances()) do assert(i.raid or #J.DungeonQuests(i.map, i.name) > 0, i.name .. " has quests") end
-- Classic's, given in a city or a zone
assert(J.QuestZone(4136) == 1428 and Has(230, 4136), "Ribbly Screwspigot")
assert(Has(90, 2929) and Has(209, 2770) and Has(47, 1101) and Has(36, 166))
-- Wings
assert(Has(189, 1050, "Scarlet Monastery - Library") and not Has(189, 1050, "Scarlet Monastery - Armory") and Has(189, 1050))
assert(Has(229, 5102, "Upper Blackrock Spire") and not Has(229, 5102, "Lower Blackrock Spire"))
-- New ones
local q = J.Quest(92422)
assert(q.new and not q.classic and q.level == 22 and not q.need and q.side == "H" and not q.giver and q.ender.name == "Deathguard Kristof" and q.ender.where == "Brill")
assert(q.needs[1].name == "Rath'mael" and Has(2999, 92422))
assert(J.Quest(92343).ender.npc == 5770 and J.Quest(92343).ender.map, "somebody Classic had, with a place")
local state, why = J.QuestState(92422)
assert(state == "later" and why:find("isn't known"))
assert(J.QuestState(92344) == "never", "the Alliance's")
-- Two of a kind count once
local krol
for _, i in ipairs(J.Instances()) do if i.map == 3039 then krol = i end end
assert(#J.DungeonQuests(3039) == 7 and select(2, J.QuestCount(krol)) == 5, select(2, J.QuestCount(krol)))
done[94982] = true; T.fire("QUEST_ACCEPTED", 1); T.fire("PLAYER_LEVEL_UP", 60); T.run(3)
assert(J.QuestCount(krol) == 1)
-- Taking one teaches the rest of it
GetQuestID = function() return 94968 end
GetTitleText = function() return "Eye of Mugg" end
UnitGUID = function(u) return u == "npc" and "Creature-0-1-1-1-254321-0000000001" or "Player-1-00000001" end
UnitName = function(u) return u == "npc" and "Krom'rosh" or "Tester" end
UnitExists = function() return true end
T.fire("QUEST_DETAIL", 0); T.run(2)
q = J.Quest(94968)
assert(q.new and q.giver and q.giver.npc == 254321 and q.side == "H" and q.sideSeen, "learned its giver")
assert(J.QuestState(94968) == "open", J.QuestState(94968))
-- One nobody listed goes by its header in the log
entries = { { title = "Hall of Thanes", isHeader = true }, { title = "Something New", questID = 99990, level = 16 } }
T.fire("QUEST_ACCEPTED", 99990); T.run(3)
assert(CF.modules.journal.db.learnedQuests[99990].inside == 3065 and Has(3065, 99990), "learned under its dungeon")
