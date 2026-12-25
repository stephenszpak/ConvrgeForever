-- before: ConvrgeForeverDB = { modules = { loot = true, qol = true, stash = false, turnin = false, fishing = false } }
-- The loot feed, loot alerts and gold per hour: what's read, shown and counted.
LOOT_ITEM_SELF, LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %s", "You receive loot: %sx%d"
LOOT_ITEM_PUSHED_SELF, LOOT_ITEM_PUSHED_SELF_MULTIPLE = "You receive item: %s", "You receive item: %sx%d"
LOOT_ITEM_CREATED_SELF = "You create: %s."
YOU_LOOT_MONEY, LOOT_MONEY_SPLIT, YOU_LOOT_MONEY_MOD = "You loot %s", "Your share of the loot is %s.", "You loot %s (+%s)"
GOLD_AMOUNT, SILVER_AMOUNT, COPPER_AMOUNT = "%d Gold", "%d Silver", "%d Copper"
FACTION_STANDING_INCREASED = "Reputation with %s increased by %d."
FACTION_STANDING_INCREASED_BONUS = "Reputation with %s increased by %d. (+%.1f Recruit A Friend bonus)"
COMBATLOG_XPGAIN_FIRSTPERSON = "%s dies, you gain %d experience."
COMBATLOG_XPGAIN_EXHAUSTION1_GROUP = "%s dies, you gain %d experience. (%s exp %s bonus, +%d group bonus)"
ERR_INV_FULL = "Inventory is full."
GetMoneyString = function(c) return c .. "c" end

local CF = CF_NS
-- id = name, quality, vendor price, class, bind
local ITEMS = { [10] = { "Linen Cloth", 1, 55, 7, 0 }, [11] = { "Wolf Paw", 0, 5, 15, 0 }, [12] = { "Old Letter", 1, 0, 12, 4 },
    [13] = { "Big Sword", 4, 90000, 2, 1 }, [14] = { "Silk", 1, 10, 7, 0 } }
C_Item.GetItemInfo = function(x)
    local id = type(x) == "number" and x or tonumber(x:match("item:(%d+)"))
    local i = ITEMS[id]
    if i then return i[1], "|Hitem:" .. id .. "|h[" .. i[1] .. "]|h", i[2], 1, 1, "", "", 20, "", 134400, i[3], i[4], 0, i[5] end
end
C_Item.GetItemQualityColor = function(q) return q / 10, 0, 0 end
local have = {}
C_Item.GetItemCount = function(id) return have[id] or 0 end
CF.Items.AddPrices("Test", function(id) return ({ [10] = 200, [13] = 1, [14] = 3 })[id] end)
local afk, zone, money = false, "Durotar", 1000
UnitIsAFK = function() return afk end
GetRealZoneText = function() return zone end
GetMoney = function() return money end

T.fire("PLAYER_LOGIN")
local function Link(id) return "|cffffffff|Hitem:" .. id .. "::::|h[" .. (ITEMS[id] and ITEMS[id][1] or "?") .. "]|h|r" end
local function Loot(id, n) T.fire("CHAT_MSG_LOOT", "You receive loot: " .. Link(id) .. (n and "x" .. n or "")) end
local function Coins(text) T.fire("CHAT_MSG_MONEY", text) end
local feed, alert, farm = CF:Feature("loot", "feed"), CF:Feature("loot", "alert"), CF:Feature("loot", "farmRate")

-- Off: nothing is made or listened to.
Loot(10); Coins("You loot 5 Copper"); T.run(1)
assert(not ConvrgeForeverLootFeed)
feed:Set(true)
local screen = ConvrgeForeverLootFeed
assert(not screen:IsShown(), "nothing runs while it's empty")

-- The lines, newest first.
local function Lines()
    local list = {}
    for _, f in ipairs(T.frames) do
        if f._parent == screen and f.entry and f:IsShown() then list[#list + 1] = f end
    end
    table.sort(list, function(a, b) return a.entry.y < b.entry.y end)
    return list
end
local function Line(i) local l = Lines()[i]; return l and l.name:GetText(), l and l.value:GetText(), l end
local function Settle() T.run(1, 0.05) end
local function Expect(i, name, value)
    local n, v = Line(i)
    assert(n == name and (not value or v == value), ("line %d is %s | %s, not %s | %s"):format(i, tostring(n), tostring(v), name, tostring(value)))
end

have[10] = 3
Loot(10, 3); Settle()
Expect(1, "Linen Cloth x3 |cff9a9a9a(3)|r", "600c")
have[10] = 5
Loot(10, 2); T.fire("BAG_UPDATE_DELAYED"); Settle()
Expect(1, "Linen Cloth x5 |cff9a9a9a(5)|r", "1000c")
assert(#Lines() == 1, "the same item is one line")
T.fire("CHAT_MSG_LOOT", "Bob receives loot: " .. Link(14) .. "."); Settle()
assert(#Lines() == 1, "someone else's")
Coins("You loot 1 Gold, 2 Silver, 3 Copper"); Coins("Your share of the loot is 7 Copper."); Settle()
Expect(1, "Money", "10210c"); Expect(2, "Linen Cloth x5 |cff9a9a9a(5)|r")
T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "Reputation with Booty Bay increased by 25. (+2.5 Recruit A Friend bonus)")
T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "Reputation with Booty Bay increased by 5."); Settle()
Expect(1, "Booty Bay", "+30")
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "Wolf dies, you gain 50 experience."); Settle(); Expect(1, "Booty Bay")
feed:SetOpt("xp", true)
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "Wolf dies, you gain 50 experience.")
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "Old Wolf dies, you gain 70 experience. (+35 exp Rested bonus, +5 group bonus)"); Settle()
Expect(1, "Experience", "+120 XP")
T.run(12); assert(#Lines() == 0 and not screen:IsShown(), "gone, and nothing runs")

-- Bought things need their switch; quest items and rewards don't.
T.fire("CHAT_MSG_LOOT", "You receive item: " .. Link(14)); Settle(); assert(#Lines() == 0)
T.fire("QUEST_COMPLETE"); T.fire("CHAT_MSG_LOOT", "You receive item: " .. Link(14) .. "x2"); T.fire("QUEST_FINISHED")
C_QuestLog.GetTitleForQuestID = function() return "Wolves" end
T.fire("QUEST_TURNED_IN", 7, 300, 45); Settle()
Expect(1, "Wolves", "+300 XP  45c"); Expect(2, "Silk x2", "20c")
feed:SetOpt("quality", 2); Loot(11); Loot(12); Settle()
Expect(1, "Old Letter"); assert(#Lines() == 3, "a quest item always shows, a poor one doesn't")
local _, _, row = Line(1); assert(row.icon and row.entry.border[2] == 0.75, "quest border")
feed:SetOpt("quality", 0); T.run(12)

-- Options: number first, at most so many, down, prices, bound items have no auction price.
for k, v in pairs({ count = "BEFORE", owned = "NONE", lines = 2, grow = "DOWN", price = "AUCTION", style = "STRIPE" }) do feed:SetOpt(k, v) end
Loot(14, 4); Loot(11); Loot(13); Settle()
assert(#Lines() == 2); Expect(1, "Big Sword", "90000c"); Expect(2, "Wolf Paw", "5c")
_, _, row = Line(2); assert(row:GetPoint() == "TOPLEFT" and row._points[1][5] == -28)
row._scripts.OnEnter(row); T.run(10); assert(#Lines() == 1, "one under the mouse stays")
row._scripts.OnLeave(row); T.run(10); assert(#Lines() == 0)
feed:SetOpt("lines", 8)

-- Unknown at first
ITEMS[20] = nil; Loot(20); T.run(0.5); ITEMS[20] = { "Late", 2, 1, 0, 0 }; T.run(1); Expect(1, "Late", "1c")
T.run(10)

-- Another language, another order
local was = FACTION_STANDING_INCREASED
FACTION_STANDING_INCREASED = "%2$d |4Punkt:Punkte; (Ruf) bei %1$s."
T.fire("CHAT_MSG_COMBAT_FACTION_CHANGE", "12 Punkte (Ruf) bei Beutebucht."); Settle(); Expect(1, "Beutebucht", "+12")
FACTION_STANDING_INCREASED = was; T.run(10)

-- Hidden chat lines: the bags are compared around the loot window.
local bag = { { itemID = 10, stackCount = 5, hyperlink = Link(10) } }
C_Container.GetContainerNumSlots = function(b) return b == 0 and 3 or 0 end
C_Container.GetContainerItemInfo = function(b, s) return b == 0 and bag[s] or nil end
T.combat = true
T.fire("CHAT_MSG_LOOT", SECRET, SECRET); T.fire("CHAT_MSG_MONEY", SECRET); T.fire("CHAT_MSG_COMBAT_XP_GAIN", SECRET); Settle()
assert(#Lines() == 0)
T.fire("LOOT_READY", true); T.fire("LOOT_OPENED", true)
bag[1].stackCount, bag[2], money = 7, { itemID = 14, stackCount = 1, hyperlink = Link(14) }, 1020
T.fire("CHAT_MSG_LOOT", SECRET); T.fire("BAG_UPDATE_DELAYED"); T.fire("LOOT_CLOSED"); Settle()
assert(#Lines() == 3, #Lines())
local seen = {}
for _, l in ipairs(Lines()) do seen[l.name:GetText()] = l.value:GetText() end
assert(seen["2x Linen Cloth"] == "400c" and seen.Silk == "3c" and seen.Money == "20c")
T.run(12); bag[3] = { itemID = 11, stackCount = 1 }; T.fire("BAG_UPDATE_DELAYED"); T.run(1)
assert(#Lines() == 0, "later changes aren't loot")
T.fire("LOOT_READY", true); bag[2].stackCount = 2
Loot(14); T.fire("BAG_UPDATE_DELAYED"); T.fire("LOOT_CLOSED"); T.run(3); Expect(1, "Silk")
T.combat = false; T.run(10)

-- The loot window: see-through while auto loot works, never closed, back when something is left.
local part, other = CreateFrame("Frame"), CreateFrame("Frame")
part:SetAlpha(0.8)
LootFrame = CreateFrame("Frame", "LootFrame")
LootFrame.GetRegions = function() return part end
LootFrame.GetChildren = function() return other end
local function Alphas(a, b) assert(part:GetAlpha() == a and other:GetAlpha() == b, part:GetAlpha() .. " " .. other:GetAlpha()) end
local function Open(auto) LootFrame:Show(); T.fire("LOOT_READY", auto); T.fire("LOOT_OPENED", auto) end
local function Close() T.fire("LOOT_CLOSED"); LootFrame:Hide(); T.run(0.5) end
Open(true); Alphas(0.8, 1); Close()
feed:SetOpt("hideWindow", true)
Open(false); Alphas(0.8, 1); Close()
Open(SECRET); Alphas(0.8, 1); Close()
Open(true); Alphas(0, 0); assert(LootFrame:IsShown() and LootFrame:GetAlpha() == 1)
T.run(0.5); T.fire("LOOT_SLOT_CLEARED", 1); T.run(0.5); Alphas(0, 0); T.run(0.5); Alphas(0.8, 1); Close(); Alphas(0.8, 1)
Open(true); T.fire("LOOT_CLOSED"); LootFrame:Hide(); Alphas(0, 0)
Open(true); T.run(0.5); Alphas(0, 0); Close(); Alphas(0.8, 1)
Open(true); T.fire("UI_ERROR_MESSAGE", 1, SECRET); T.fire("UI_ERROR_MESSAGE", 1, "Not enough rage"); Alphas(0, 0)
T.fire("UI_ERROR_MESSAGE", 3, ERR_INV_FULL); Alphas(0.8, 1); Close()
local popup
StaticPopup_FindVisible = function(which) return which == "LOOT_BIND" and popup or nil end
Open(true); T.fire("LOOT_BIND_CONFIRM", 1); T.run(0.25); Alphas(0, 0); popup = {}; T.fire("LOOT_BIND_CONFIRM", 1); T.run(0.25); Alphas(0.8, 1); Close()
Open(true); T.fire("OPEN_MASTER_LOOT_LIST"); Alphas(0.8, 1); Close()
Open(true); feed:SetOpt("hideWindow", false); Alphas(0.8, 1); Close()
feed:SetOpt("hideWindow", true); Open(true); feed:Set(false); Alphas(0.8, 1); Close()
feed:Set(true); feed:SetOpt("lines", 1)
CF.Layout.Open(); T.run(1); assert(#Lines() == 1); Loot(10); T.run(1); assert(Line(1) ~= "Linen Cloth"); CF.Layout.Close()
assert(#Lines() == 0)
Loot(10); feed:Set(false); assert(#Lines() == 0 and not screen:IsShown())
Loot(10); T.run(1); assert(#Lines() == 0)

-- Alerts
local shown = {}
CF.Alerts.Show = function(a) shown[#shown + 1] = a end
alert:Set(true)
Loot(10); Coins("You loot 5 Gold"); assert(#shown == 0)
Loot(13); assert(#shown == 1 and shown[1].text == "Big Sword" and shown[1].sound)
T.fire("CHAT_MSG_LOOT", "You receive item: " .. Link(13)); assert(#shown == 1, "bought")
alert:SetOpt("q0", true); alert:SetOpt("chat", true); alert:SetOpt("sound", "NONE"); Loot(11, 2)
assert(shown[2].text == "Wolf Paw x2" and not shown[2].sound and T.printed[#T.printed]:find("Wolf Paw", 1, true))
alert:SetOpt("coins", true); Coins("You loot 99 Silver"); assert(#shown == 2); Coins("You loot 1 Gold"); assert(#shown == 3)
alert:SetOpt("screen", false); T.sound = nil; alert:SetOpt("sound", "CHEST"); Loot(13); assert(#shown == 3 and T.sound)
alert:Set(false); Loot(13); assert(#shown == 3)

-- Gold per hour, by hand. Nothing goes into the Gold module.
farm:Set(true)
local box = farm.window
local function Run() return CF.modules.loot.char.farm end
Loot(10); assert(not Run() and box.frame:IsShown() and box.rows[1].value:GetText() == "not started")
box.rows[1]:Click()
Loot(10, 2); Loot(13); Coins("You loot 50 Copper"); T.fire("QUEST_TURNED_IN", 7, 300, 5000)
T.fire("CHAT_MSG_LOOT", "You receive item: " .. Link(13)); T.fire("CHAT_MSG_LOOT", "You create: " .. Link(10) .. ".")
assert(Run().value == 90400 and Run().money == 50, Run().value)
T.run(30); assert(box.rows[2].value:GetText() == "-", "no pace yet")
T.run(90); assert(Run().secs == 120 and box.rows[2].value:GetText() == "2713500c", box.rows[2].value:GetText())
afk = true; T.run(20); afk = SECRET; T.run(5); assert(Run().secs == 125); afk = false
box.rows[1]:Click(); Loot(10); T.run(20); assert(Run().paused == "user" and Run().secs == 125 and Run().value == 90400)
box.rows[1]:Click(); T.run(1); assert(Run().secs == 126)
farm:SetOpt("price", "VENDOR"); Loot(10); assert(Run().value == 90455)
farm:SetOpt("quality", 1); Loot(11); assert(Run().value == 90455)
box.rows[1]._scripts.OnEnter(box.rows[1])

-- Switched off and on within a few minutes it goes on; later it's in the history.
farm:Set(false); assert(not box.frame:IsShown()); farm:Set(true); assert(Run().value == 90455)
farm:Set(false); Run().left = Run().left - 1000; farm:Set(true)
local h = CF.db.loot.farm.history
assert(not Run() and #h == 1 and h[1].value == 90455 and h[1].money == 50 and h[1].zone == "Durotar" and h[1].best[1][1] == 13)
farm:SetOpt("keep", true); box.rows[1]:Click(); Loot(10); farm:Set(false); Run().left = 0; farm:Set(true); assert(Run() and Run().value == 55)

-- Farm zones: starts, pauses outside, a new one starts a new run.
local add, book
for _, o in ipairs(farm.options) do if o.label == "Add this zone" then add = o.click elseif o.label == "Zones and history" then book = o.click end end
zone = "Tanaris"; T.fire("ZONE_CHANGED_NEW_AREA")
farm:SetOpt("start", "ZONES"); add(farm)
assert(CF.db.loot.farm.zones.Tanaris and Run().hand and #h == 1, "one started by hand is left alone")
box.rows[1]:Click(); box.rows[1]:Click(); assert(Run().value == 55)
MenuUtil = { CreateContextMenu = function(_, fn)
    local menu = { CreateTitle = function() end, CreateButton = function(_, label, click) if label:find("start over", 1, true) then click() end end }
    fn(nil, menu)
end }
box.rows[1]:Click("RightButton")
assert(#h == 2 and Run() and Run().farm == "Tanaris" and Run().value == 0)
Loot(10); zone = "Gadgetzan"; T.fire("ZONE_CHANGED_NEW_AREA"); assert(Run().paused == "zone"); Loot(10); T.run(5)
zone = "Tanaris"; T.fire("ZONE_CHANGED_NEW_AREA"); assert(not Run().paused and Run().value == 55)
CF.db.loot.farm.zones.Winterspring = true; zone = "Winterspring"; T.fire("ZONE_CHANGED_NEW_AREA")
assert(#h == 3 and Run().farm == "Winterspring" and h[1].zone == "Tanaris")
Loot(10); zone = "Orgrimmar"; T.fire("ZONE_CHANGED_NEW_AREA"); Run().pausedAt = 0; T.run(1); assert(not Run() and #h == 4)
farm:SetOpt("hide", true); assert(not box.frame:IsShown()); farm:SetOpt("hide", false)

-- Always: a run through more than one zone
farm:SetOpt("start", "ALWAYS"); T.run(10); zone = "Durotar"; T.fire("ZONE_CHANGED_NEW_AREA"); T.run(60); box.rows[1]:Click("RightButton")
assert(h[1].zone == "Durotar and 1 more" and h[1].secs == 70, h[1].zone)

-- The window: pick a run and delete it, take a zone off, delete all.
book(farm)
local w = CF.Loot.farmWindow
assert(w:IsShown() and #w.runs.data == 5 and #w.zones.data == 2)
for _, r in ipairs(w.runs.data) do r.tip(GameTooltip) end
w.delete:Click(); assert(#h == 5, "nothing picked")
local second = h[2]
w.runs.data[2].onClick(); w.delete:Click()
assert(#h == 4 and h[2] ~= second and #w.runs.data == 4)
w.delete:Click(); assert(#h == 4, "one click deletes one")
w.zones.data[1].onClick(); w.drop:Click(); assert(#w.zones.data == 1 and not CF.db.loot.farm.zones.Tanaris)
w.clear:Click(); T.popups[#T.popups].data(); assert(#w.runs.data == 0 and #CF.db.loot.farm.history == 0)

-- None of it went into the Gold module, which was running all along.
farm:Set(false); T.run(5)
assert(CF.modules.gold.running and #CF.db.gold.history == 0 and CF.modules.gold.Session().lootValue == 0)
for _, day in pairs(CF.db.gold.days) do
    for _, e in pairs(day) do assert(not next(e.inc) and e.value == 0, "the Gold module's ledger") end
end
CF.Open("loot", "feed"); T.run(0.5)
