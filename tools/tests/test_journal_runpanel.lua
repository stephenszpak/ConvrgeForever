-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- The run panel: when it shows, what it says, quests, and the quest tracker.
local CF = CF_NS
local J = CF.Journal
GetServerTime = function() return math.floor(1700000000 + T.now) end
J.Instances = function() return { { key = "mines", name = "The Mines", map = 36, bosses = { { name = "Rhahk", encounter = 2741 }, { name = "Sneed", encounter = 2742 }, { name = "Edwin", encounter = 2747 } } } } end
J.Boss = function() end
J.QuestsIn = function(map) return map == "i36" and { 71, 73, 99 } or {} end
local inside = false
IsInInstance = function() return inside, inside and "party" or "none" end
GetInstanceInfo = function() return "Deadmines", "party", 1, "", 5, 0, false, 36 end
local LOG = { { isHeader = true, title = "Westfall" }, { questID = 70, title = "Elsewhere" }, { isHeader = true, title = "The Deadmines" }, { questID = 71, title = "Red Things" }, { questID = 72, title = "Two Jobs" } }
local have = 3
C_QuestLog.GetNumQuestLogEntries = function() return #LOG, 3 end
C_QuestLog.GetInfo = function(i) return LOG[i] end
C_QuestLog.IsOnQuest = function(id) return id ~= 99 end
C_QuestLog.GetTitleForQuestID = function(id) return "Folded " .. id end
C_QuestLog.ReadyForTurnIn = function(id) return id == 73 end
C_QuestLog.GetQuestObjectives = function(id)
    if id == 71 then return { { text = "Things: " .. have .. "/8", finished = have == 8, numFulfilled = have, numRequired = 8 } } end
    if id == 72 then return { { text = "First: 1/1", finished = true }, { text = "Second: 0/1", finished = false } } end
end
ObjectiveTrackerFrame = CreateFrame("Frame", "ObjectiveTrackerFrame", UIParent)
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local f = CF:Feature("journal", "runPanel")
f:Set(true); f:SetOpt("hideTracker", true); T.run(1)
local box, quests = f.window, f.questWindow
assert(not box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 1)
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(61)
assert(box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 0)
local function Rows(w) local t = {}; for i, r in ipairs((w or box).rows) do if r:IsShown() then t[i] = r.label:GetText() .. "=" .. r.value:GetText() end end return table.concat(t, "|") end
assert(Rows():find("^The Mines=1:0%d|Bosses=0/3|Your deaths=0|Rhahk=|Sneed=|Edwin=|"), Rows())
assert(Rows():find("Red Things=3/8|Two Jobs=|   Second: 0/1=|Folded 73=|cff66dd66done|r", 1, true) and not Rows():find("Elsewhere"), Rows())
have = 8; T.fire("QUEST_LOG_UPDATE"); T.fire("QUEST_LOG_UPDATE"); T.run(2); assert(Rows():find("8/8", 1, true))
T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 0); T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 1); T.fire("PLAYER_DEAD"); T.run(1)
assert(Rows():find("Bosses=1/3|Your deaths=1|Rhahk=|cffff66661x|r  1:0", 1, true), Rows())
for _, r in ipairs(box.rows) do if r.item and r.item.tip then r._scripts.OnEnter(r) end end
local opened; J.OpenJournal = function(n) opened = n end; box.rows[5]:Click(); assert(opened == "Sneed", opened)
f:SetOpt("compact", true); assert(Rows():find("^The Mines=[%d:]+|Next: Sneed=1/3|Your deaths=1$"), Rows()); f:SetOpt("compact", false)
f:SetOpt("quests", "own"); assert(quests.frame:IsShown() and Rows(quests):find("^Red Things") and not Rows():find("Red Things"))
f:SetOpt("hideCombat", true); T.fire("PLAYER_REGEN_DISABLED"); assert(not box.frame:IsShown() and not quests.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 0)
T.fire("PLAYER_REGEN_ENABLED"); assert(box.frame:IsShown())
T.fire("ENCOUNTER_END", 2747, "x", 1, 5, 1); T.run(20); local at = Rows(); T.run(20); assert(Rows() == at, "the clock stops at the end")
f:SetOpt("hideEnd", true); assert(not box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 1); f:SetOpt("hideEnd", false)
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); assert(not box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 1)
CF.Layout.Open(); T.run(1); CF.Layout.Close(); assert(not box.frame:IsShown())
-- EllesmereUI's own switch when its tracker is there
T.addons = { EllesmereUIQuestTracker = true }; local held
_EQT_SetSuppressed = function(key, on) held = on and key or nil end
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); assert(held == "ConvrgeForever" and ObjectiveTrackerFrame:GetAlpha() == 1)
f:Set(false); assert(not held and not box.frame:IsShown())
