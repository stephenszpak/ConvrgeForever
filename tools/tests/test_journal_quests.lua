-- before: ConvrgeForeverDB = { modules = { journal = true }, journal = { learnedQuests = { [90001] = { name = "Old one", level = 9, zone = 1411, seen = 5, giver = { npc = 5, x = 7, y = 1, map = 1411 } }, [90002] = { name = "Bad|r" }, x = 1, [90003] = 4 } } }
-- Journal: the list of quests, how each stands, the log and what's learned.
local CF = CF_NS
local done, entries, level = {}, {}, 60
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_QuestLog.GetNumQuestLogEntries = function() return #entries, #entries end
C_QuestLog.GetInfo = function(i) return entries[i] end
C_QuestLog.GetQuestObjectives = function(id) for _, e in ipairs(entries) do if e.questID == id then return e.objectives end end end
C_QuestLog.ReadyForTurnIn = function(id) for _, e in ipairs(entries) do if e.questID == id then return e.ready or false end end return false end
UnitLevel = function() return level end
UnitQuestTrivialLevelRange = function() return 8 end
T.map, T.pos = 1411, { 0.5, 0.5 }
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local J = CF.Journal
assert(CF.Journal.Quest(1) == nil)      -- the first question checks what was saved
local learned = CF.modules.journal.db.learnedQuests
assert(learned[90001] and not learned[90002] and not learned.x and not learned[90003], "checked on load")
assert(learned[90001].giver.x == nil and learned[90001].giver.npc == 5, "a place that can't be is dropped")

-- One quest in full
local q = J.Quest(788)
assert(q.name == "Cutting Teeth" and q.level == 2 and q.need == 1 and q.side == "H" and q.zone == 1411 and q.classic)
assert(q.giver.npc == 3143 and q.giver.name and q.giver.map == 1411 and q.giver.x > 0 and q.giver.x < 1 and q.ender == q.enders[1])
assert(#q.needs == 1 and q.needs[1].kind == "kill" and q.needs[1].id == 3098 and q.needs[1].count == 10 and q.needs[1].name and q.needs[1].from[1] == "3098")
local after = {}
for _, id in ipairs(q.after) do after[id] = true end
assert(after[789] and after[2383], "what follows")
assert(J.Quest(789).before[1] == 788 and #J.Quest(788).rewards == 2)
assert(J.Quest(786).needs[1].name == "Attack Plan: Valley of Trials destroyed" and J.Quest(786).needs[1].kind == "object")
assert(J.Quest(1) == nil and J.Quest("x") == nil)
local item = J.Quest(789).needs[1]
assert(item.kind == "item" and item.name == "Item 4862" and #item.from > 0 and J.Who(item.from[1]).name)

-- Every one of them can be taken apart
local n = 0
J.QuestIDs(function(id, name, zone, line)
    n = n + 1
    local one = J.Quest(id)
    assert(one and one.name == name and one.zone == zone, id)
    for _, need in ipairs(one.needs) do assert(need.kind and need.count >= 1 and (need.name or need.kind == "event"), id .. " needs") end
    for _, path in ipairs(one.paths) do for _, b in ipairs(path) do assert(math.abs(b) ~= id, id .. " comes before itself") end end
    local s = J.QuestState(id)
    assert(s == "open" or s == "later" or s == "never" or s == "done", id)
end)
assert(n > 3300, n)
for _, zone in ipairs(J.QuestZones()) do assert(#J.QuestsIn(zone) > 0 and J.ZoneName(zone)) end
assert(J.ZoneName(1411) == "Durotar" and #J.QuestsIn("i36") > 3 and #J.QuestsIn(99999) == 0)

-- How they stand: an Orc shaman
local function Is(id, want, why)
    local s, w = J.QuestState(id)
    assert(s == want and (not why or w and w:find(why, 1, true)), id .. " is " .. s .. " " .. tostring(w))
end
Is(7, "never", "Alliance"); Is(1505, "never", "class"); Is(788, "open"); Is(789, "later", "Cutting Teeth")
done[788] = true
Is(788, "done"); Is(789, "open"); Is(2383, "never", "class"); Is(3065, "never")
Is(787, "never", "leads to")         -- only leads to what's done
level = 3; Is(812, "later", "Level 7"); level = 60
assert(J.IsGrey(20) and not J.IsGrey(55))

-- One of several: 1522, 1523, 2983 and 2984 all start the call of fire
Is(2983, "open"); done[1522] = true; Is(2983, "never", "instead"); done[1522] = nil

-- The log
local told = 0
J.OnQuests(function() told = told + 1 end)
entries = { { isHeader = true, title = "Durotar" }, { title = "Cutting Teeth", questID = 789, level = 3, objectives = { { text = "Item 4862: 4/10", type = "item", finished = false, numFulfilled = 4, numRequired = 10 } } } }
T.fire("QUEST_LOG_UPDATE"); T.run(2)
assert(told == 1)
Is(789, "active")
local have, count, fin = J.Progress(789, 1)
assert(have == 4 and count == 10 and not fin)
T.fire("QUEST_LOG_UPDATE"); T.run(2); assert(told == 1, "nothing changed, nobody told")
entries[2].ready = true; T.fire("QUEST_LOG_UPDATE"); T.run(2)
assert(told == 2); Is(789, "ready")
for _ = 1, 10 do T.fire("PLAYER_LEVEL_UP") end T.run(0.4); assert(told <= 3, "not more than twice a second")
T.run(2)

-- Who has what to do with them
local gar = J.QuestsFor(3143)
assert(gar.gives[1] and gar.takes[1])
local wanted = J.QuestsFor(3098).wanted
assert(wanted[1] == 788 and J.QuestsForItem(4862)[1] == 789 and #J.QuestsFor(1).gives == 0)
local given = {}
for _, id in ipairs(J.QuestsGivenOn(1411)) do given[id] = true end
assert(given[788] and not given[7])

-- A quest that's new, from a list, then taken and handed in; what's offered next follows it
UnitGUID = function(u) if u == "player" then return "Player-70-0000ABCD" end if u == "npc" then return "Creature-0-70-1-1-240001-0000" end end
UnitName = function(u) return u == "player" and "Tester" or "New Person" end
UnitIsPlayer = function() return false end
GetQuestID, GetTitleText = function() return 95000 end, function() return "Brand New" end
GetNumQuestRewards, GetNumQuestChoices = function() return 1 end, function() return 0 end
GetQuestItemLink = function() return "|Hitem:4915::|h[x]|h" end
C_GossipInfo = { GetAvailableQuests = function() return { { questID = 95000, title = "Brand New", questLevel = 12 }, { questID = 788, title = "Cutting Teeth" } } end, GetActiveQuests = function() return {} end }
level = 11
assert(J.QuestState(95000) == "later")
T.fire("GOSSIP_SHOW"); T.run(1)
local new = J.Quest(95000)
assert(new and new.learned and not new.classic and new.name == "Brand New" and new.level == 12 and new.need == 11 and new.side == "H")
assert(new.giver.npc == 240001 and new.giver.name == "New Person" and new.giver.map == 1411 and new.giver.x == 0.5 and new.zone == 1411)
assert(J.QuestState(95000) == "open")
assert(J.Quest(788).giver.npc == 240001 and J.Quest(788).giver.seen and J.Quest(788).classic, "somebody else has it now")
T.fire("QUEST_DETAIL", 0); assert(J.Quest(95000).rewards[1] == 4915)
C_QuestLog.IsRepeatableQuest = function() return false end
C_QuestLog.GetQuestTagInfo = function() return { tagID = 1 } end
entries = { { title = "Brand New", questID = 95000, level = 12, suggestedGroup = 0, objectives = { { text = "Boar slain: 0/8", type = "monster", finished = false, numFulfilled = 0, numRequired = 8 } } } }
T.fire("QUEST_ACCEPTED", 95000); T.run(3)
new = J.Quest(95000)
assert(new.group and new.needs[1].name == "Boar slain" and new.needs[1].count == 8 and J.QuestState(95000) == "active")
assert(select(2, J.Progress(95000, 1)) == 8)
T.fire("QUEST_COMPLETE")
assert(J.Quest(95000).ender.npc == 240001)
entries = {}; done[95000] = true
T.fire("QUEST_TURNED_IN", 95000, 10, 10)
assert(CF.modules.journal.char.questDates[95000])
GetQuestID, GetTitleText = function() return 95001 end, function() return "What Follows" end
T.fire("QUEST_DETAIL", 0); T.run(2)
assert(J.Quest(95001).before[1] == 95000 and J.Quest(95000).after[1] == 95001)
assert(J.QuestState(95000) == "done")
UnitIsPlayer = function() return true end
GetQuestID = function() return 95002 end
T.fire("QUEST_DETAIL", 0)
assert(J.Quest(95002).giver == nil, "a player who shares it isn't the giver")
CF.modules.journal.running = false
GetQuestID = function() return 95003 end
T.fire("QUEST_DETAIL", 0); assert(J.Quest(95003) == nil, "off: nothing is learned")
