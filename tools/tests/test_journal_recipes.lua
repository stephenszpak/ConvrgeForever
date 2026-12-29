-- before: ConvrgeForeverDB = { modules = { journal = true, best = true, crafts = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- Recipes that drop in dungeons: in the journal, the loot finder, tooltips and Professions; and new ones learned.
local CF = CF_NS
local J, X, K = CF.Journal, CF.Best, CF.Crafts
UnitLevel = function() return 24 end
local rank = 150
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Blacksmithing", 1, rank, 300, 0, 0, 164, 0 end
ITEM_SPELL_KNOWN = "Already known"
local known
C_TooltipInfo.GetItemByID = function(id) return { lines = { { leftText = id == known and ITEM_SPELL_KNOWN or "x" } } } end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
CF:Feature("journal", "dungeonJournal"):Set(true)
-- Every place and dropper in the data is one we have
local places, n = {}, 0
for _, p in ipairs(X.Places()) do places[p.name] = true end
for name, text in pairs(CF.RECIPE_DROPS) do
    assert(places[name], name)
    for row in text:gmatch("[^;]+") do
        local id, who, _, line, skill, quality, _, item = strsplit("~", row)
        assert(tonumber(id) and who ~= "" and tonumber(line) and tonumber(skill) and tonumber(quality) and item ~= "", row)
        if item:find("^Blueprint") then n = n + 1; assert(J.Boss(who) or name:find("Stratholme"), who .. " isn't a boss of " .. name) end
    end
end
assert(n == 28, n .. " blueprints")       -- 26, two of them from two bosses

J.OpenJournal("deadmines"); T.run(20, 0.05)
local win = J.JournalWindow()
local function Row(list, id) for _, r in ipairs(list.data) do if r.id == id then return r end end end
local anvil = assert(Row(win.loot, 273086), "Blueprint: Anvil")
assert(anvil.cols[1]:find("Blueprint: Anvil", 1, true) and anvil.cols[2]:find("Gilnid") and anvil.cols[3] == "Blacksmithing" and anvil.cols[4] == "7.1%")
assert(anvil.cols[5]:find("can learn") and not anvil.tint); anvil.tip(GameTooltip)
assert(Row(win.loot, 273092).cols[5]:find("not for you") and J.LootWorth(273092).why == "Requires Engineering (140).")
-- A line on the left for them alone, only where there are any
local only; for _, r in ipairs(win.bossRows) do if r:IsShown() and r.name:GetText() == "Recipes" then only = r end end
assert(only.sub:GetText() == "5"); only:Click(); T.run(1, 0.05); assert(#win.loot.data == 5 and Row(win.loot, 253940))
only:Click(); T.run(1, 0.05); assert(#win.loot.data > 20)
-- Less skill, and once it's known
rank = 100; T.fire("SKILL_LINES_CHANGED"); T.run(5, 0.05); assert(Row(win.loot, 273086).cols[5]:find("later"))
known = 273086; rank = 150; T.fire("NEW_RECIPE_LEARNED", 1); T.run(5, 0.05); assert(Row(win.loot, 273086).cols[5]:find("known"))
-- What only players say is told
local s = X.Sources(251343)[1]; assert(s.reported and X.SourceText(s):find("reported by players"))
-- Finding them
for _, b in ipairs(win.views.list) do if b.key == "find" then b:Click() end end
win.slot = -1; J.OpenJournal(273085); assert(win.boss == "Rath'mael" and win.name:GetText() == "Ruins of Lordaeron")
for _, b in ipairs(win.views.list) do if b.key == "find" then b:Click() end end T.run(5, 0.05)
assert(Row(win.found, 273086) and Row(win.found, 273112)); for _, r in ipairs(win.found.data) do assert(not r.id or X.Recipe(r.id), "only recipes") end
-- Professions says where it's from too
local from; for _, src in ipairs(K.OfRecipe(273086).sources) do if src.item == 273086 then from = src end end
assert(from.kind == "drop" and from.from == "Gilnid, Deadmines" and not from.old)
-- A recipe nobody knew of is learned from the boss that drops it, a spell book isn't
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, 9, id == 900002 and 0 or 2 end
X.LearnDrop(253942, "Cookie", 36); X.LearnDrop(900002, "Cookie", 36); X.LearnDrop(273086, "Gilnid", 36)
local db = CF.db.best.drops; assert(db[253942].recipe and not db[900002] and not db[273086])
J.OpenJournal("deadmines"); T.run(5, 0.05)
local new = assert(Row(win.loot, 253942)); assert(new.cols[3] == "Tailoring" and new.cols[4] == "seen 1" and new.cols[2]:find("Cookie"))
