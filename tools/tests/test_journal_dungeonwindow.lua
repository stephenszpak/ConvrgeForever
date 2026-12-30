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
assert(#win.loot.data > 5 and Row(win.loot, "Ragnaros", 2) and not Row(win.loot, "Lucifron", 2), "only of the boss that's picked")
local item; for _, r in ipairs(win.loot.data) do if r.id == 18814 then item = r end end
assert(item and item.cols[3] ~= "" and item.cols[4]:find("%%") and J.LootWorth(18814), "judged")
item.tip(GameTooltip)
-- The bosses on the left, with their faces; a click goes to what they drop
local function Boss(name) for _, r in ipairs(win.bossRows) do if r:IsShown() and r.name:GetText() == name then return r end end end
local all, luci, rag = Boss("All bosses"), Boss("Lucifron"), Boss("Ragnaros")
assert(all == win.bossRows[1] and J.Face(luci.boss) and rag.back:IsShown() and not all.back:IsShown())
luci:Click(); assert(win.boss == "Lucifron" and Row(win.loot, "Lucifron", 2) and not Row(win.loot, "Ragnaros", 2) and luci.back:IsShown())
luci:GetScript("OnEnter")(luci); assert(luci.star:IsShown()); luci:GetScript("OnLeave")(luci); assert(not luci.star:IsShown())
luci:Click(); assert(win.boss == nil and all.back:IsShown() and Row(win.loot, "Multiple bosses", 2) and Row(win.loot, "Ragnaros", 2), "a second click is all of them again")
rag:Click(); all:Click(); assert(win.boss == nil); T.run(5, 0.05)

-- Each thing once, however many drop it: then its tooltip says who, and it shows the best chance
local function Things(place)
    local n, of = 0, {}
    for who, list in pairs(J.Loot(place)) do for _, row in ipairs(list) do
        if not X.Recipe(row.id) then
            if not of[row.id] then n, of[row.id] = n + 1, {} end
            table.insert(of[row.id], { who = who, chance = row.chance or -1 })
        end
    end end
    return n, of
end
local n = Things(J.Instance("moltencore"))
assert(#win.loot.data == n, #win.loot.data .. " of " .. n)
do
J.OpenJournal("scholomance"); T.run(20, 0.05)
local n, of = Things(J.Instance("scholomance")); assert(#win.loot.data == n, #win.loot.data .. " of " .. n)
local shared, seen
for _, r in ipairs(win.loot.data) do
    if #of[r.id] > 1 then
        assert(r.cols[2]:find("Multiple"), r.cols[2]); shared = shared or r.cols[2]:find("Multiple bosses") and r
        local best = -1; for _, d in ipairs(of[r.id]) do best = math.max(best, d.chance) end
        if best > 0 then assert(r.cols[4]:find(best .. "%", 1, true), r.cols[4] .. " isn't " .. best) end
    else assert(not r.cols[2]:find("Multiple")) end
end
assert(shared, "something several bosses drop")
local lines, tt = {}, setmetatable({}, { __index = function() return function() end end })
tt.AddLine = function(_, text) lines[#lines + 1] = text end; tt.AddDoubleLine = tt.AddLine
shared.tip(tt)
for _, d in ipairs(of[shared.id]) do
    local times = 0; for _, line in ipairs(lines) do if line:find(d.who, 1, true) then times = times + 1 end end
    assert(times == 1, d.who .. " is told " .. times .. " times")
end
Boss(of[shared.id][1].who):Click(); T.run(1, 0.05)
for _, r in ipairs(win.loot.data) do if r.id == shared.id then seen = r.cols[2] end end
assert(seen and seen:find(of[shared.id][1].who, 1, true), "one boss picked: by name")
end
J.OpenJournal("moltencore"); T.run(20, 0.05)
-- The best first: upgrades with a tint, then what's not, with losses in grey, then yours, then what isn't for you
local function Tier(r)
    local g = J.LootWorth(r.id)
    if g.own then return 5 elseif g.why and not g.late then return 6 end
    if not g.why and (g.want or (g.percent or 0) > 0.05) then return 1 end
    return g.late and 2 or 3
end
local function Percent(r) return J.LootWorth(r.id).percent or -1000 end
local function InOrder()
    local up = 0
    for i, r in ipairs(win.loot.data) do
        local t, last = Tier(r), win.loot.data[i - 1]
        if t == 1 then up = up + 1 end
        assert((r.tint ~= nil) == (t == 1), "a tint for an upgrade, and only for that")
        if last then assert(Tier(last) < t or Tier(last) == t and Percent(last) >= Percent(r), "out of order at " .. i) end
        assert(not r.cols[5]:find("|cff" .. CF.W.RED), "no red")
    end
    return up
end
local up = InOrder()
assert(up > 0 and all.sub:GetText():find(up == 1 and "1 upgrade" or "%d+ upgrades"), all.sub:GetText())
-- By another column, and the other way round
local head = win.sortHeads.loot
head.buttons[1]:Click()
for i = 2, n do local a, b = win.loot.data[i - 1].cols[1]:lower():match("|t%s*(.*)"), win.loot.data[i].cols[1]:lower():match("|t%s*(.*)"); assert(a and b) end
assert(head.by == 1)
head.buttons[4]:Click()
local function Chance(r) return tonumber(r.cols[4]:match("^([%d%.]+)%%")) or -1 end
for i = 2, n do assert(Chance(win.loot.data[i - 1]) >= Chance(win.loot.data[i])) end
head.buttons[4]:Click(); assert(Chance(win.loot.data[1]) <= Chance(win.loot.data[n]))
head.buttons[2]:Click(); local order = {}; for k, b in ipairs(J.Instance("moltencore").bosses) do order[b.name] = k end
local last = 0
for _, r in ipairs(win.loot.data) do
    local from = r.cols[2]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    local at = from:find("Multiple") and 1000 or order[from] or 999
    assert(at >= last, "in the order you meet them, what several drop last"); last = at
end
assert(last == 1000)
head.buttons[5]:Click(); InOrder(); head.buttons[5]:Click(); assert(Tier(win.loot.data[1]) >= Tier(win.loot.data[n])); head.buttons[5]:Click(); InOrder()
-- Favorites come first
local function Section(name) for _, s in ipairs(win.sections) do if s[1] == name then return s[2] end end end
item.onClick(); rag.star:Click(); assert(rag.star:IsShown(), "a favorite keeps its star"); win.fav._scripts.OnClick(win.fav)
assert(M.db.favorites.item[18814] and M.db.favorites.boss.Ragnaros and M.db.favorites.place.moltencore)
win.back:Click(); T.run(3, 0.05); assert(win.view == "raids" and win.browse:IsShown() and not win.detail:IsShown())
assert(win.sections[1][1] == "Favorites" and win.sections[1][2][1].name == "Molten Core")
local want = Section("Favorite Bosses and Items"); assert(#want == 2 and want[1].name == "Ragnaros")
for _, w in ipairs(want) do w.tip(GameTooltip) end
want[2].onClick(); T.run(1); assert(win.view == "place" and win.name:GetText() == "Molten Core")
win.back:Click(); win.cards[1]:GetScript("OnEnter")(win.cards[1]); win.cards[1]:Click(); assert(win.view == "place" and win.name:GetText() == "Molten Core")
local function View(key) for _, b in ipairs(win.views.list) do if b.key == key then b:Click() end end T.run(1, 0.05) end
View("dungeons"); T.run(20, 0.05); assert(win.heads[1].text:GetText() == "Favorite Bosses and Items"); assert(Section("For Your Level") and Section("Below Your Level") and not Section("Upcoming") and not Section("Raids"))
local better; for _, i in ipairs(Section("For Your Level")) do better = better or i.right:find("upgrade") end; assert(better, "what's in there for you")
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
Tab("about"); assert(Row(win.about, "Hydraxian", 2) and Row(win.about, "weekly", 2) and Row(win.about, "Attunement to the Core", 2))
for _, r in ipairs(win.about.data) do if r.tip then r.tip(GameTooltip) end end
Row(win.about, "Duke Hydraxis", 2).onClick()
local old = { J.QuestsIn, J.Quest, J.QuestState, J.DungeonQuests }
J.DungeonQuests = function(m) return m == 409 and { 1, 2 } or {} end
J.Quest = function(id) return { id = id, name = "Quest " .. id, level = 60, needs = {}, rewards = {}, giver = { name = "Ann", map = 1411, x = 0.5, y = 0.5 } } end
J.QuestState = function(id) if id == 1 then return "later", "Level 60" end return "ready" end
Tab("quests"); assert(#win.quests.data == 2 and win.quests.data[1].cols[1] == "Quest 2"); win.quests.data[1].tip(GameTooltip); win.quests.data[1].onClick()
J.QuestsIn, J.Quest, J.QuestState = nil, nil, nil; Tab("quests"); assert(#win.quests.data == 0)
J.QuestsIn, J.Quest, J.QuestState, J.DungeonQuests = old[1], old[2], old[3], old[4]; Tab("quests")
View("find"); assert(#win.found.data == 0 and win.finder:IsShown())
win.what:SetText("choker of the fire"); win.what._scripts.OnTextChanged(win.what); T.run(1, 0.1)
assert(#win.found.data >= 1 and win.found.data[1].id == 18814 and win.found.data[1].cols[2]:find("Ragnaros, Molten Core"))
win.what:SetText(""); win.slot, win.stat = 1, "STR"; View("find"); T.run(5, 0.05)
assert(#win.found.data > 10); win.found.data[1].onClick(); assert(win.view == "place" and win.tab == "loot")
local marked; for _, r in ipairs(win.loot.data) do if r.mark then marked = r end end
assert(marked and marked.id == win.item, "it opens at the item")
-- What others in there drop has a line of its own on the left, and is in the table of all of it
local place, who
for _, i in ipairs(J.Instances()) do
    local known = {}; for _, b in ipairs(i.bosses) do known[b.name] = true end
    for name, list in pairs(J.Loot(i) or {}) do if not known[name] and #list > 0 and not X.Recipe(list[1].id) and not place then place, who = i, name end end
end
J.OpenJournal(place.key); T.run(20, 0.05)
local n = Things(place); assert(#win.loot.data == n)
Boss("Trash Mobs"):Click(); assert(win.boss == "*" and #win.loot.data > 0 and #win.loot.data < n)
who = who == "" and "Any mob" or who
local named; for _, r in ipairs(win.loot.data) do
    local tt = setmetatable({}, { __index = function() return function() end end })
    tt.AddDoubleLine = function(_, name) named = named or name == who end
    named = named or r.cols[2]:find(who, 1, true); r.tip(tt)
end
assert(named, who .. " is in a row or its tooltip")
Boss("All bosses"):Click()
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
