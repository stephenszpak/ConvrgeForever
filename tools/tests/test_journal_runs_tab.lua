-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Your runs: a tab of the dungeon window, or a window of their own while that one is off. Never both.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(2)
local CF, J = CF_NS, CF_NS.Journal
local dungeons = CF:Feature("journal", "dungeonJournal")
J.OpenRuns()
local w = J.runsPage
assert(ConvrgeForeverRuns:IsShown() and w:IsVisible() and not J.JournalWindow())
dungeons:Set(true); J.OpenRuns()
local jw = J.JournalWindow()
assert(jw:IsShown() and jw.view == "runs" and w:GetParent() == jw.runs and w:IsVisible())
assert(not ConvrgeForeverRuns:IsShown() and not jw.usable:IsShown(), "nothing on top of it")
local tabs = jw.views.list
tabs[3]:Click(); assert(not w:IsVisible() and jw.finder:IsShown() and jw.usable:IsShown())
tabs[4]:Click(); assert(w:IsVisible() and not jw.finder:IsShown() and tabs[4].text:GetText() == "Your Runs")
jw:Hide(); J.OpenJournal(); assert(jw.view == "dungeons" and not w:IsVisible())
dungeons:Set(false); J.OpenRuns(); assert(ConvrgeForeverRuns:IsShown() and w:IsVisible() and not jw:IsShown())

-- Titles: a capital for every word but and, or, but, nor
local Title = CF.W.Title
assert(Title("Dungeon or raid") == "Dungeon or Raid" and Title("Your runs") == "Your Runs" and Title("Herbs, ore & chests") == "Herbs, Ore & Chests")
assert(Title("and the (best) |cff999999in slot|r") == "And The (Best) |cff999999In Slot|r")
for _, key in ipairs(CF.moduleOrder) do local t = CF.modules[key].title; assert(t == Title(t), t) end
