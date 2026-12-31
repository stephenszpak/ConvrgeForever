-- before: ConvrgeForeverDB = { modules = { journal = true } } T.class = "WARRIOR"
-- PvP gear in the dungeon window: what your side can have, its price and what it asks for, by group, and in Find Loot.
local CF = CF_NS
local J, X = CF.Journal, CF.Best
UnitLevel = function() return 60 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local f = CF:Feature("journal", "dungeonJournal")

-- The data: every piece is one we know, in a slot, priced or sold for gold, and the other side's isn't there
local groups, total, of = J.PvPGroups(), 0, {}
for _, g in ipairs(groups) do
    of[g.name] = g
    assert(#g.rows > 0 and g.about ~= "" and g.where, g.name)
    for _, row in ipairs(g.rows) do
        total = total + 1
        local it = X.Item(row.id)
        assert(it and it.slot and it.side ~= "Alliance", row.id)
        assert((row.honor ~= nil) == (row.standing == nil) and (J.PvPNeeds(row) or g.name == "Blue Set"), row.id)
        assert(not it.name:find("Grand Marshal") and not it.name:find("Field Marshal"), it.name)
    end
end
assert(#groups == 8 and #of["Blue Set"].rows == 120 and #of["Epic Set"].rows == 120 and #of["Weapons"].rows == 22 and #of["Accessories"].rows == 4)
local function Is(id, needs, cost) local r = J.PvPItem(id); assert(r and J.PvPNeeds(r) == needs and J.PvPCost(r) == cost, id .. ": " .. tostring(r and J.PvPNeeds(r)) .. " " .. tostring(r and J.PvPCost(r))) end
local comma = BreakUpLargeNumbers
BreakUpLargeNumbers = function(n) return (tostring(n):gsub("^(%d+)(%d%d%d)$", "%1,%2")) end
Is(272457, nil, "9,000 + 15 AV"); Is(272498, "Rank 13", "2,650 + blue"); Is(272604, "Rank 14", "22,500 + 20 AV")
Is(272591, "Rank 14", "10,500 + 10 DI"); Is(274444, "Rank 2", "5,250"); Is(272064, "DI Honored", nil); Is(21565, "WSG Friendly", nil)
assert(J.PvPCost(J.PvPItem(272457), true) == "9,000 Honor and 15 Alterac Valley Marks of Honor")
-- A ring in four versions: at 60 only the last, at 40 the one for 38 and what's still to come; the others are known all the same
local function Rings() local n = {}; for _, g in ipairs(J.PvPGroups()) do for _, r in ipairs(g.rows) do if r.id >= 272064 and r.id <= 272067 then n[#n + 1] = r.id end end end table.sort(n); return table.concat(n, " ") end
assert(Rings() == "272064" and J.PvPItem(272067), Rings())
UnitLevel = function() return 40 end; assert(Rings() == "272064 272065 272066", Rings()); UnitLevel = function() return 60 end
assert(not J.PvPItem(272725) and not J.PvPItem(16441) and J.PvPItem(272698) == J.PvPItem(272578), "Alliance's, Classic's, and a twin")

-- The tab
assert(J.OpenJournal("pvp") == false, "off"); f:Set(true)
SlashCmdList.CONVRGEFOREVER("dungeons PvP")
local win = J.JournalWindow()
assert(win:IsShown() and win.view == "pvp" and win.pvpPart:IsShown() and not win.browse:IsShown())
T.run(60, 0.05)
assert(#win.pvp.data == total, #win.pvp.data .. " of " .. total)
local function Row(list, id) for _, r in ipairs(list.data) do if r.id == id then return r end end end
local lines, tt = {}, setmetatable({}, { __index = function() return function() end end })
tt.AddLine = function(_, text) lines[#lines + 1] = text end
for _, r in ipairs(win.pvp.data) do assert(r.cols[3] ~= "" and r.cols[4] ~= "" and r.cols[5] ~= "", r.cols[1]) end
local top = win.pvp.data[1]; assert(top.tint and J.LootWorth(top.id).percent > 0, "upgrades first")
local plate = Row(win.pvp, 272507); assert(plate.cols[2]:find("Rank 13, level 60"), plate.cols[2])
plate.tip(tt); local text = table.concat(lines, "\n")
assert(text:find("2,650 Honor for the seal") and text:find("Hall of Legends") and not text:find("PvP reward"), text)
local function Side(name) for _, r in ipairs(win.pvpRows) do if r.name:GetText() == name then return r end end end
Side("Weapons"):Click(); assert(#win.pvp.data == 22 and Side("Weapons").back:IsShown() and win.pvpWhere:GetText():find("Hall of Legends"))
win.sortHeads.pvp.buttons[4]:Click(); assert(win.pvp.data[1].cols[4]:find("10,500") and win.pvp.data[22].cols[4]:find("22,500"), "by price")
win.sortHeads.pvp.buttons[5]:Click()
Side("Darkspear Islands"):Click(); assert(#win.pvp.data == #of["Darkspear Islands"].rows and Row(win.pvp, 272064) and win.pvpWhere:GetText():find("Darkspear Raiders"))
Side("Darkspear Islands"):Click(); assert(#win.pvp.data == total, "a second click is all of it again")
f:SetOpt("usable", true); T.run(1); assert(#win.pvp.data < total and not Row(win.pvp, 272498) and Row(win.pvp, 272507), "a mage's isn't a warrior's")
f:SetOpt("usable", false)
-- Either of the two IDs of a cloak is the cloak
C_Item.GetItemCount = function(id) return id == 272698 and 1 or 0 end; T.fire("BAG_UPDATE_DELAYED"); T.run(60, 0.05)
assert(J.LootWorth(272578).own); f:SetOpt("missing", true); T.run(1); assert(not Row(win.pvp, 272578)); f:SetOpt("missing", false)
-- Find Loot has it too, and opens the tab at the item, as a favorite does
for _, b in ipairs(win.views.list) do if b.key == "find" then b:Click() end end; T.run(20, 0.05)
win.what:SetText("warlord's mortarplate head"); win.what._scripts.OnTextChanged(win.what); T.run(20, 0.05)
local hit = Row(win.found, 272507); assert(hit and hit.cols[2]:find("Epic Set") and hit.cols[3]:find("2,650"))
hit.tip(tt); hit.onClick(); T.run(1, 0.05); assert(win.view == "pvp" and win.pvpGroup == "e" and Row(win.pvp, 272507).mark and not win.find)
Row(win.pvp, 272507).onClick(); assert(CF.modules.journal.db.favorites.item[272507])
-- The dungeons are as they were
J.OpenJournal("uldaman"); T.run(20, 0.05); assert(win.view == "place" and not win.pvpPart:IsShown() and #win.loot.data > 0)
-- The other side sees its own
UnitFactionGroup = function() return "Alliance", "Alliance" end
assert(J.PvPItem(272725) and not J.PvPItem(272457) and #J.PvPGroups()[1].rows == 120 and J.PvPGroups()[1].where:find("Stormwind"))
BreakUpLargeNumbers = comma
