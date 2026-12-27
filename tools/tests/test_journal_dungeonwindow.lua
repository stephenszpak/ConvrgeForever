-- before: ConvrgeForeverDB = { modules = { journal = true, map = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- The window of dungeons and raids: lists, tabs, filters, favorites, finding loot; and the zone's list beside the map.
local CF = CF_NS
local J, X = CF.Journal, CF.Best
UnitLevel = function() return 60 end
CF_NS.Journal.LEFT_OUT = {}      -- these tests use Molten Core
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M, f = CF.modules.journal, CF:Feature("journal", "dungeonJournal")
assert(J.OpenJournal("mc") == false and not J.JournalWindow(), "off")
f:Set(true)
SlashCmdList.CONVRGEFOREVER("dungeons ragnaros"); T.run(20, 0.05)
local win = J.JournalWindow()
assert(win:IsShown() and win.name:GetText() == "Molten Core" and win.boss == "Ragnaros")
local function Row(list, text, col)
    for _, r in ipairs(list.data) do if (r.cols[col or 1] or ""):find(text, 1, true) then return r end end
end
assert(Row(win.loot, "Ragnaros") and Row(win.loot, "Lucifron"))
local item; for _, r in ipairs(win.loot.data) do if r.id == 18814 then item = r end end
assert(item and item.cols[3]:find("%%") and J.LootWorth(18814), "judged")
item.tip(GameTooltip); Row(win.loot, "Ragnaros").tip(GameTooltip)
-- The bosses on the left, with their faces; a click goes to what they drop
assert(#win.bossRows == 10 and win.bossRows[1].name:GetText() == "Lucifron" and J.Face(win.bossRows[1].boss) and win.bossRows[10].back:IsShown())
win.bossRows[1]:Click(); assert(win.boss == "Lucifron" and win.loot.offset == 0); win.bossRows[10]:Click(); assert(win.loot.offset > 0)
-- Favorites come first
local function Section(name) for _, s in ipairs(win.sections) do if s[1] == name then return s[2] end end end
item.onClick(); Row(win.loot, "Ragnaros").onClick(); win.fav._scripts.OnClick(win.fav)
assert(M.db.favorites.item[18814] and M.db.favorites.boss.Ragnaros and M.db.favorites.place.moltencore)
win.back:Click(); T.run(3, 0.05); assert(win.view == "raids" and win.browse:IsShown() and not win.detail:IsShown())
assert(win.sections[1][1] == "Favorites" and win.sections[1][2][1].name == "Molten Core")
local want = Section("Bosses and items you want"); assert(#want == 2 and want[1].name == "Ragnaros")
for _, w in ipairs(want) do w.tip(GameTooltip) end
want[2].onClick(); T.run(1); assert(win.view == "place" and win.name:GetText() == "Molten Core")
win.back:Click(); win.cards[1]:GetScript("OnEnter")(win.cards[1]); win.cards[1]:Click(); assert(win.view == "place" and win.name:GetText() == "Molten Core")
local function View(key) for _, b in ipairs(win.views.list) do if b.key == key then b:Click() end end T.run(1, 0.05) end
View("dungeons"); T.run(20, 0.05); assert(Section("For your level") and Section("Below your level") and not Section("Coming up") and not Section("Raids"))
local better; for _, i in ipairs(Section("For your level")) do better = better or i.right:find("better") end; assert(better, "what's in there for you")
f:SetOpt("mine", false); T.run(1); assert(#Section("Dungeons") > 20); f:SetOpt("mine", true)
-- Pictures only where they can be seen
local held = 0; for _, c in ipairs(win.cards) do if c.painted then held = held + 1 end end; assert(held > 0)
win:Hide(); for _, c in ipairs(win.cards) do assert(not c.painted) end
J.OpenJournal("mc"); T.run(2, 0.05)
-- Filters
local before = #win.loot.data
f:SetOpt("usable", true); T.run(1); assert(#win.loot.data < before, "a warrior can't use all of it")
f:SetOpt("usable", false)
C_Item.GetItemCount = function(id) return id == 18814 and 1 or 0 end; T.fire("BAG_UPDATE_DELAYED"); T.run(3, 0.05)
f:SetOpt("missing", true); T.run(3, 0.05); assert(J.LootWorth(18814).own)
for _, r in ipairs(win.loot.data) do assert(r.id ~= 18814, "owned") end
f:SetOpt("missing", false)
-- The other tabs
local function Tab(key) for _, b in ipairs(win.tabs.list) do if b.key == key then b:Click() end end T.run(1, 0.05) end
Tab("about"); assert(Row(win.about, "Hydraxian", 2) and Row(win.about, "every week", 2) and Row(win.about, "Attunement to the Core", 2))
for _, r in ipairs(win.about.data) do if r.tip then r.tip(GameTooltip) end end
Row(win.about, "Duke Hydraxis", 2).onClick()
local old = { J.QuestsIn, J.Quest, J.QuestState }
J.QuestsIn = function(m) return m == "i409" and { 1, 2 } or {} end
J.Quest = function(id) return { id = id, name = "Quest " .. id, level = 60, giver = { name = "Ann", map = 1411, x = 0.5, y = 0.5 } } end
J.QuestState = function(id) if id == 1 then return "later", "Level 60" end return "ready" end
Tab("quests"); assert(#win.quests.data == 2 and win.quests.data[1].cols[1] == "Quest 2"); win.quests.data[1].tip(GameTooltip); win.quests.data[1].onClick()
J.QuestsIn, J.Quest, J.QuestState = nil, nil, nil; Tab("quests"); assert(#win.quests.data == 0)
J.QuestsIn, J.Quest, J.QuestState = old[1], old[2], old[3]; Tab("quests")
View("find"); assert(#win.found.data == 0 and win.finder:IsShown())
win.what:SetText("choker of the fire"); win.what._scripts.OnTextChanged(win.what); T.run(1, 0.1)
assert(#win.found.data >= 1 and win.found.data[1].id == 18814 and win.found.data[1].cols[2]:find("Ragnaros, Molten Core"))
win.what:SetText(""); win.slot, win.stat = 1, "STR"; View("find"); T.run(5, 0.05)
assert(#win.found.data > 10); win.found.data[1].onClick(); assert(win.view == "place" and win.tab == "loot")
-- By item, by part of a name, unknown; in the dungeon you're in
assert(J.OpenJournal(18814) and win.boss == "Ragnaros"); assert(J.OpenJournal("mutanus") and win.name:GetText() == "Wailing Caverns")
assert(J.OpenJournal("nothing like it") == false and J.OpenJournal(1) == false)
local function Card(name) for _, c in ipairs(win.cards) do if c:IsShown() and c.item.name == name then return c end end end
View("dungeons"); win.search:SetText("zul"); T.run(1, 0.1); assert(Card("Zul'Farrak") and Card("Zul'Gurub") and not Card("Uldaman"), "both kinds")
win.search:SetText("zzz"); T.run(1, 0.1); assert(win.nothing:IsShown()); win.search:SetText("")
assert(J.GoToInstance(J.Instance("theshapersterrace")) == false); J.GoToInstance(J.Instance("moltencore"))
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); J.OpenJournal("uldaman"); T.run(3); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(3)
SlashCmdList.CONVRGEFOREVER("dungeons"); assert(not win:IsShown())

-- Beside the map: the zone's own, the ones without a known entrance too
local list = CF:Feature("journal", "worldMapList"); list:Set(true)
T.mapNames[1445] = "Dustwallow Marsh"
T.OpenMap(1445); T.run(1, 0.1)
local front = CF.Map.Front("dungeons")
assert(front:IsShown() and front.rows[1].place.name == "Alcaz Prison" and front.rows[2].place.name == "Onyxia's Lair", front.rows[1] and front.rows[1].place.name)
front.rows[1]._scripts.OnEnter(front.rows[1]); front.rows[1]._scripts.OnClick(front.rows[1]); assert(win:IsShown() and win.name:GetText() == "Alcaz Prison")
T.shownMap = 1411; T.run(1, 0.1); assert(not front:IsShown())
T.shownMap = 1445; T.run(1, 0.1); assert(front:IsShown()); list:Set(false); assert(not front:IsShown())
f:Set(false); assert(not win:IsShown())
-- What a new boss looks like is learned from seeing it
f:Set(true); local fresh; for _, i in ipairs(J.Instances()) do for _, b in ipairs(i.bosses) do if not J.Face(b) then fresh = b end end end
local make = CreateFrame; CreateFrame = function(k, ...) local x = make(k, ...); if k == "PlayerModel" then x.GetDisplayInfo = function() return 4242 end end return x end
local exists, name = UnitExists, UnitName
UnitExists = function(u) return u == "boss1" or exists(u) end; UnitName = function(u) if u == "boss1" then return fresh.name end return name(u) end
T.fire("INSTANCE_ENCOUNTER_ENGAGE_UNIT"); T.run(1); assert(J.Face(fresh) == 4242 and M.db.looks[fresh.name] == 4242)
local n = 0; local learn = CF.On; CF.On = function(e, fn) n = n + 1; return learn(e, fn) end
J.LookAtBosses("other", true); assert(n == 0, "listened to once, whoever asks"); CF.On = learn; J.LookAtBosses("other", false)
