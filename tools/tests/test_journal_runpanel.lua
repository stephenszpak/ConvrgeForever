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
local function Stat(key) return box.stats[key].value:GetText() end
local function Bosses() local t = {}; for i, r in ipairs(box.bosses) do if r:IsShown() then t[i] = r.name:GetText() .. "=" .. r.value:GetText() .. "=" .. r.tag:GetText() end end return table.concat(t, "|") end
local function Lines() local t = {}; for i, l in ipairs(box.lines) do if l:IsShown() then t[i] = l.label:GetText() .. "=" .. l.value:GetText() end end return table.concat(t, "|") end
local function Rows(w) local t = {}; for i, r in ipairs(w.rows) do if r:IsShown() then t[i] = r.label:GetText() .. "=" .. r.value:GetText() end end return table.concat(t, "|") end
assert(box.title:GetText() == "The Mines" and Stat("time"):find("^1:0%d$") and Stat("xp") == "0" and box.frame:GetWidth() == 290, Stat("time"))
assert(box.count:GetText():find("0/3") and box.count:GetText():find("next: Rhahk") and Bosses() == "Rhahk==|Sneed==|Edwin==", Bosses())
assert(box.hour:GetText():find("^1 of 5") and box.pips[1]:IsShown())
assert(Lines():find("^Red Things=3/8|Two Jobs=|   Second: 0/1=|Folded 73=|cff66dd66done|r") and not Lines():find("Elsewhere"), Lines())
have = 8; T.fire("QUEST_LOG_UPDATE"); T.fire("QUEST_LOG_UPDATE"); T.run(2); assert(Lines():find("8/8", 1, true))
T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 0); T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 1); T.fire("PLAYER_DEAD"); T.run(1)
assert(box.count:GetText():find("1/3") and box.foot:GetText():find("1") and Bosses():find("^Rhahk=|cff66dd661:0%d|r=|cffff66661 wipe|r"), Bosses())
-- What you got: the auction price where there is one, else a vendor's
local run = J.RunNow(); run.items, run.money = { [10] = 2, [11] = 1 }, 77
CF.Items.Price = function(id) return id == 10 and 500 or nil end; CF.Items.Vendor = function() return 7 end
assert(J.RunValue(run) == 1007)
-- A quest that wants a boss is said beside it
C_QuestLog.GetQuestObjectives = function(id) return { { text = "Sneed slain: 0/1", finished = false, numFulfilled = 0, numRequired = 1 } } end
T.fire("QUEST_LOG_UPDATE"); T.run(2); assert(Bosses():find("Sneed==Quest", 1, true), Bosses())
for _, r in ipairs(box.bosses) do r:GetScript("OnEnter")(r) end; for _, l in ipairs(box.lines) do l:GetScript("OnEnter")(l) end; box.head:GetScript("OnEnter")(box.head)
local opened; J.OpenJournal = function(n) opened = n end; box.bosses[2]:Click(); assert(opened == "Sneed", opened)
-- Folded: the clock and the faces
box.fold:Click(); assert(f:Opt("compact") and Stat("time"):find(":") and box.bosses[3]:IsShown() and not box.bosses[1].name:IsShown() and not box.stop:IsShown() and not box.count:IsShown())
box.fold:Click(); assert(not f:Opt("compact") and box.stop:IsShown())
f:SetOpt("quests", "own"); assert(quests.frame:IsShown() and Rows(quests):find("^Red Things") and Lines() == "")
f:SetOpt("hideCombat", true); T.fire("PLAYER_REGEN_DISABLED"); assert(not box.frame:IsShown() and not quests.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 0)
T.fire("PLAYER_REGEN_ENABLED"); assert(box.frame:IsShown())
T.fire("ENCOUNTER_END", 2747, "x", 1, 5, 1); T.run(20); local at = Stat("time"); T.run(20); assert(Stat("time") == at, "the clock stops at the end")
f:SetOpt("hideEnd", true); assert(not box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 1); f:SetOpt("hideEnd", false)
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); assert(not box.frame:IsShown() and ObjectiveTrackerFrame:GetAlpha() == 1)
CF.Layout.Open(); T.run(1); CF.Layout.Close(); assert(not box.frame:IsShown())
-- EllesmereUI's own switch when its tracker is there
T.addons = { EllesmereUIQuestTracker = true }; local held
_EQT_SetSuppressed = function(key, on) held = on and key or nil end
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); assert(held == "ConvrgeForever" and ObjectiveTrackerFrame:GetAlpha() == 1)
-- Closed for this run only; ended by hand, nothing starts until you go in again
box.close:Click(); T.run(1); assert(not box.frame:IsShown() and not held)
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(3600); inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(2); assert(box.frame:IsShown(), "the next run")
box.stop:Click(); T.popups[#T.popups].data(); T.run(1); assert(not J.RunNow() and not box.frame:IsShown())
T.fire("ENCOUNTER_START", 2741, "x"); T.fire("PLAYER_REGEN_DISABLED"); T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 0); T.fire("ENCOUNTER_END", 2741, "x", 1, 5, 1); T.run(1); assert(not J.RunNow(), "it stays ended")
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1); assert(J.RunNow())
f:Set(false); assert(not held and not box.frame:IsShown())
