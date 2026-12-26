-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Journal: the window of /cf quests.
local CF = CF_NS
local done, entries = {}, {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_QuestLog.GetAllCompletedQuestIDs = function() local t = {} for id in pairs(done) do t[#t + 1] = id end return t end
C_QuestLog.GetNumQuestLogEntries = function() return #entries, #entries end
C_QuestLog.GetInfo = function(i) return entries[i] end
T.map, T.pos = 1411, { 0.5, 0.5 }
date = date or os.date
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local J, M = CF.Journal, CF.modules.journal
local f = CF:Feature("journal", "questList")
SlashCmdList.CONVRGEFOREVER("quests"); assert(not J.QuestWindow(), "off: only the settings open")
f:Set(true)
SlashCmdList.CONVRGEFOREVER("quests"); T.run(1)
local win = J.QuestWindow()
assert(win:IsShown() and win.zones.data[1].cols[1]:find("Durotar", 1, true), "yours first")
local function Rows() local out = {} for i, r in ipairs(win.quests.data) do out[r.id] = i end return out end
local rows = Rows()
assert(rows[788] and rows[789] and not rows[1498] and rows[789] > rows[788], "the shaman's list")
assert(win.quests.data[rows[789]].cols[2]:sub(1, 3) == "   ", "a step under the one before")
local _, all = J.ZoneCount(1411)
done[788] = true; M.char.questDates = { [788] = 1700000000 }
local got, all2 = J.ZoneCount(1411)
assert(got == 1 and all == all2 and all > 20)
T.fire("PLAYER_LEVEL_UP"); T.run(2)
assert(not Rows()[788] and Rows()[789], "done ones are hidden")
f:SetOpt("hideDone", false); T.run(1); assert(Rows()[788])
f:SetOpt("filter", "open"); T.run(1); assert(Rows()[789] and not Rows()[788])
f:SetOpt("filter", "log"); T.run(1); assert(#win.quests.data == 0)
f:SetOpt("filter", "all"); f:SetOpt("hideOthers", false); T.run(1); assert(Rows()[1498])

-- A quest, its steps, and the way to who gives it
win.quests.data[Rows()[789]].onClick()
local went
CF.Map.Go = function(map, x, y, name) went = { map, x, y, name } end
local seen = {}
for _, r in ipairs(win.detail.data) do
    seen[#seen + 1] = r.cols[1]
    if r.cols[1]:find("^From: ") then r.onClick() end
end
local text = table.concat(seen, "\n")
assert(went and went[1] == 1411 and went[4] == J.Quest(789).giver.name)
assert(text:find("Sting of the Scorpid", 1, true) and text:find("Steps", 1, true) and text:find("1. Cutting Teeth", 1, true) and text:find("Item 4862", 1, true), text)
for _, r in ipairs(win.detail.data) do if r.onClick then r.onClick() end end
local chain = J.Chain(789)
assert(chain[1].id == 788 and chain[1].step == 1 and chain[2].step == 2)

-- Searching all of them, by name and by number
SlashCmdList.CONVRGEFOREVER("quests defias brotherhood"); T.run(1)
assert(#win.quests.data > 3 and win.tab == "quests")
f:SetOpt("hideOthers", true); T.run(1); assert(#win.quests.data == 0, "not for the Horde")
assert(J.OpenQuests(788)); T.run(1); assert(Rows()[788] and win.search:GetText() == "")
win.search:SetText("e"); T.run(1)

-- What's done, with the date where it's known
done[4] = true; done[8] = true
C_QuestLog.GetTitleForQuestID = function(id) if id == 8 then return "An old one" end end
win.search:SetText(""); win.tab = "history"; win:Hide(); win:Show(); T.run(1)
assert(#win.history.data == 2 and win.history.data[1].id == 788 and win.history.data[1].cols[1]:find("2023", 1, true) and win.history.data[2].cols[1] == "before")
win.history.data[1].onClick(); assert(win.tab == "quests")
f:Set(false); assert(not win:IsShown())
