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
for _, p in ipairs(CF.RECIPE_POOLS) do for place in p.bosses:gmatch("([^;=]+)=") do assert(places[place], place) end end
assert(n == 28, n .. " blueprints")       -- 26, two of them from two bosses

J.OpenJournal("deadmines"); T.run(20, 0.05)
local win = J.JournalWindow()
local function Row(list, id) for _, r in ipairs(list.data) do if r.id == id then return r end end end
assert(#win.loot.data > 20 and not Row(win.loot, 273086), "recipes aren't among the gear")
-- A tab for them alone; a boss picked while it's open leaves only that boss's. Most bosses draw from one pool: one row each
local function Tab(key) for _, b in ipairs(win.tabs.list) do if b.key == key then b:Click() end end T.run(1, 0.05) end
local function Boss(name) for _, r in ipairs(win.bossRows) do if r:IsShown() and r.name:GetText() == name then return r end end end
assert(not Boss("Recipes") and not win.recipes:IsShown()); Tab("recipes"); T.run(5, 0.05)
assert(win.recipes:IsShown() and not win.loot:IsShown() and #win.recipes.data == 3 + 17 + 17, #win.recipes.data)
local anvil = assert(Row(win.recipes, 273086), "Blueprint: Anvil")
assert(anvil.cols[1]:find("Blueprint: Anvil", 1, true) and anvil.cols[2]:find("Gilnid") and anvil.cols[3] == "Blacksmithing" and anvil.cols[4] == "7.1%")
assert(anvil.cols[5]:find("can learn") and not anvil.tint); anvil.tip(GameTooltip)
assert(Row(win.recipes, 273092).cols[5]:find("not for you") and J.LootWorth(273092).why == "Requires Engineering (140).")
local shirt = Row(win.recipes, 251343)       -- the one of the six Deadmines bosses and of more elsewhere
assert(shirt.cols[2]:find("Rhahk'Zor and 5 more") and shirt.cols[4] == "~1%"); shirt.tip(GameTooltip)
Boss("Gilnid"):Click(); T.run(1, 0.05); assert(win.tab == "recipes" and #win.recipes.data == 18 and Row(win.recipes, 273086) and not Row(win.recipes, 253940))
Boss("Miner Johnson"):Click(); T.run(1, 0.05); assert(#win.recipes.data == 0)
Boss("All bosses"):Click(); win.sortHeads.recipes.buttons[3]:Click(); assert(win.recipes.data[1].cols[3] == "Blacksmithing" and win.sorts.loot.by == "you")
-- What the owner got from the last boss of Zul'Farrak, which wasn't listed
J.OpenJournal("zulfarrak"); Tab("recipes"); Boss("Chief Ukorz Sandscalp"):Click(); T.run(5, 0.05)
assert(#win.recipes.data == 20 and Row(win.recipes, 251407) and Row(win.recipes, 251404) and Row(win.recipes, 254098) and Row(win.recipes, 252867))
assert(J.OpenJournal(251407) and win.tab == "recipes" and win.boss == nil)
J.OpenJournal("deadmines"); Tab("recipes"); T.run(5, 0.05)
-- Less skill, and once it's known
rank = 100; T.fire("SKILL_LINES_CHANGED"); T.run(5, 0.05); assert(Row(win.recipes, 273086).cols[5]:find("later"))
known = 273086; rank = 150; T.fire("NEW_RECIPE_LEARNED", 1); T.run(5, 0.05); assert(Row(win.recipes, 273086).cols[5]:find("known"))
-- What only players say is told
local s = X.Sources(273103)[1]; assert(s.reported and X.SourceText(s):find("reported by players"))
-- Finding them
for _, b in ipairs(win.views.list) do if b.key == "find" then b:Click() end end
win.slot = -1; J.OpenJournal(273085); assert(win.boss == "Rath'mael" and win.name:GetText() == "Ruins of Lordaeron")
for _, b in ipairs(win.views.list) do if b.key == "find" then b:Click() end end T.run(5, 0.05)
assert(Row(win.found, 273086) and Row(win.found, 251403)); for _, r in ipairs(win.found.data) do assert(not r.id or X.Recipe(r.id), "only recipes") end
-- Professions says where it's from too
local from; for _, src in ipairs(K.OfRecipe(273086).sources) do if src.item == 273086 then from = src end end
assert(from.kind == "drop" and from.from == "Gilnid, Deadmines" and not from.old)
for _, src in ipairs(K.OfRecipe(251407).sources) do if src.item == 251407 then from = src end end
assert(from.kind == "drop" and from.from:find("bosses in Uldaman, ") and from.from:find("Zul'Farrak"), from.from)
-- A recipe nobody knew of is learned from the boss that drops it, a spell book isn't
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, 9, id == 900002 and 0 or 2 end
X.LearnDrop(254686, "Cookie", 36); X.LearnDrop(900002, "Cookie", 36); X.LearnDrop(273086, "Gilnid", 36)
local db = CF.db.best.drops; assert(db[254686].recipe and not db[900002] and not db[273086])
J.OpenJournal("deadmines"); T.run(5, 0.05)
Tab("recipes"); local new = assert(Row(win.recipes, 254686)); assert(new.cols[3] == "Tailoring" and new.cols[4] == "seen 1" and new.cols[2]:find("Cookie"))
