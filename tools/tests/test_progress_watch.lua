-- before: ConvrgeForeverDB = { modules = { progress = true }, progress = { features = { watchList = { on = true, tell = "BOTH" } } } }
-- Watch list: adding, order, goals told once, closed headings put back, clicks.
local CF = CF_NS
local function Rep(id, name, reaction, standing, lo, hi) return { factionID = id, name = name, reaction = reaction, currentStanding = standing,
    currentReactionThreshold = lo, nextReactionThreshold = hi, isHeader = false } end
local dawn, bay = Rep(529, "Argent Dawn", 6, 12400, 9000, 21000), Rep(21, "Booty Bay", 5, 3100, 3000, 9000)
-- A list with a closed heading inside a closed heading.
local tree = { { factionID = 1, name = "Classic", isHeader = true, isCollapsed = true, kids = { dawn,
    { factionID = 2, name = "Cartel", isHeader = true, isCollapsed = true, kids = { bay } } } } }
local toggles = 0
local function Flat()
    local out = {}
    local function Walk(l) for _, d in ipairs(l) do out[#out + 1] = d; if d.kids and not d.isCollapsed then Walk(d.kids) end end end
    Walk(tree)
    return out
end
C_Reputation = {
    GetNumFactions = function() return #Flat() end, GetFactionDataByIndex = function(i) return Flat()[i] end,
    GetFactionDataByID = function(id) return id == 529 and dawn or id == 21 and bay or nil end,
    ExpandFactionHeader = function(i) toggles = toggles + 1; Flat()[i].isCollapsed = false end,
    CollapseFactionHeader = function(i) toggles = toggles + 1; Flat()[i].isCollapsed = true end,
}
local marks = { name = "Marks", currencyID = 7, quantity = 4, iconFileID = 5, maxQuantity = 0, isHeader = false }
C_CurrencyInfo = { GetCurrencyListSize = function() return 1 end, GetCurrencyListInfo = function() return marks end,
    GetCurrencyInfo = function(id) return id == 7 and marks or nil end, ExpandCurrencyList = function() error("nothing to open") end }
local count = 3
C_Item.GetItemCount = function() return count end
ReputationFrame, TokenFrame = CreateFrame("Frame"), CreateFrame("Frame")
ReputationFrame:Hide(); TokenFrame:Hide()
local pane
ToggleCharacter = function(which) pane = which end
HandleModifiedItemClick = function() return false end
local said
ChatFrameUtil = { GetActiveWindow = function() return T.chat end }

T.fire("PLAYER_LOGIN")
local P, f = CF.Progress, CF:Feature("progress", "watchList")
local win, char, db = f.window, CF.char.progress, CF.db.progress
assert(win.frame:IsShown() and #win.rows == 1, "an empty list says how to start")
T.run(6)
win.rows[1]:Click()
local m = ConvrgeForeverWatchList
assert(m:IsShown())

-- Everything is listed, and the headings are closed again
assert(#m.found.data == 2 and toggles == 4 and tree[1].isCollapsed and tree[1].kids[2].isCollapsed)
m.search:SetText("booty"); assert(#m.found.data == 1); m.search:SetText("")
m.found.data[1].onClick()
m.found.data[2].onClick()
assert(#char.watch.list == 2 and char.watch.list[1].goal == 7 and char.watch.list[2].goal == 6)
assert(win.rows[1].label:GetText() == "Argent Dawn" and win.rows[1].value:GetText() == "Honored  12400 / 21000", win.rows[1].value:GetText())
m.found.data[1].onClick(); assert(#char.watch.list == 2, "no doubles")

-- While the game's own list is open it's left alone, and what was read before is used
ReputationFrame:Show(); toggles = 0
m:Hide(); m:Show(); assert(toggles == 0 and #m.found.data == 2)
ReputationFrame:Hide()

-- Currencies, and items by ID, by Shift-click and dropped
local function Kind(k) m.kind, m.known = k, nil; m:Refresh() end
Kind("cur"); m.found.data[1].onClick()
Kind("item"); m.search:SetText("123"); m.found.data[1].onClick(); m.search:SetText("")
T.shift = true; HandleModifiedItemClick("|cff|Hitem:124:0|h[Cloth]|h|r"); T.shift = false
GetCursorInfo = function() return "item", 125, "|Hitem:125|h[Ore]|h" end
CursorHasItem = function() return true end
win.frame._scripts.OnReceiveDrag()
CursorHasItem = function() return false end
assert(table.concat(char.watch.order, " ") == "rep:529 rep:21 cur:7 item:123 item:124 item:125", table.concat(char.watch.order, " "))
m:Hide(); T.shift = true; HandleModifiedItemClick("|Hitem:126|h[No]|h"); T.shift = false; assert(#char.watch.list == 6, "only while the window is open")

-- Order, sharing, removing
P.WatchManage("item:125"); m.up:Click(); assert(char.watch.order[5] == "item:125")
m.who.Refresh()
local function SetShared(on) for _, r in ipairs(T.frames) do if r._parent == m.who and r.value == on then r:Click() end end end
SetShared(true); assert(#db.watch.list == 1 and #char.watch.list == 5 and char.watch.order[5] == "item:125")
SetShared(false); assert(#db.watch.list == 0 and #char.watch.list == 6)
m.remove:Click(); assert(#char.watch.list == 5 and #char.watch.order == 5)

-- Goals: told once, not when already met, again only for a new goal
local function Alerts() local n = 0; for _, a in ipairs(CF.Alerts.Up()) do if a.key:find("^watch:") then n = n + 1 end end return n end
P.WatchManage("item:123")
m.goal:SetText("2"); T.run(1); assert(Alerts() == 0 and win.rows[4].value:GetText():find("3 / 2"))
m.goal:SetText("20"); T.run(1); assert(char.watch.done["item:123"] == false and win.rows[4].value:GetText() == "3 / 20")
count = 20; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Alerts() == 1 and T.printed[#T.printed]:find("Goal reached"))
T.run(10); count = 5; T.fire("BAG_UPDATE_DELAYED"); T.run(1); count = 20; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Alerts() == 0, "once")
dawn.reaction, dawn.currentStanding, dawn.currentReactionThreshold, dawn.nextReactionThreshold = 7, 21500, 21000, 42000
T.fire("UPDATE_FACTION"); T.run(1); assert(Alerts() == 1)
f:SetOpt("hideDone", true); assert(win.rows[1].label:GetText() == "Booty Bay"); f:SetOpt("hideDone", false)
f:SetOpt("numbers", "LEFT"); assert(win.rows[2].value:GetText() == "Friendly, 5900 left"); f:SetOpt("numbers", "GOAL")

-- Clicks and tooltips
win.rows[1]:Click(); assert(pane == "ReputationFrame"); win.rows[3]:Click(); assert(pane == "TokenFrame")
pane = nil; T.combat = true; win.rows[1]:Click(); assert(not pane, "not in combat"); T.combat = false
T.chat = { Insert = function(_, t) said = t end }
T.shift = true; win.rows[4]:Click(); assert(said:find("Hitem:123")); win.rows[1]:Click(); assert(said == "Argent Dawn: Revered 500/21000", said); T.shift = false
for i = 1, 5 do win.rows[i]._scripts.OnEnter(win.rows[i]); win.rows[i]._scripts.OnLeave(win.rows[i]) end
f:SetOpt("solid", true); f:SetOpt("bars", false); assert(not win.rows[2].sb:IsShown())

-- Moving it by hand
win.frame._scripts.OnDragStart(win.frame); win.frame._scripts.OnDragStop(win.frame)
assert(CF.db.layout.points["progress.watch"][1]:find("TOP"))
f:SetOpt("lock", true); CF.db.layout.points["progress.watch"] = nil
win.frame._scripts.OnDragStart(win.frame); win.frame._scripts.OnDragStop(win.frame); assert(not CF.db.layout.points["progress.watch"])
CF.Layout.Open(); T.run(0.2); CF.Layout.Close()

-- Hidden values, combat, off
marks.quantity, dawn.reaction, count = SECRET, SECRET, SECRET
T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(win.rows[1].value:GetText():find("?") and win.rows[3].value:GetText():find("?"))
for i = 1, 5 do win.rows[i]._scripts.OnEnter(win.rows[i]) end
f:SetOpt("hideCombat", true); T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not win.frame:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(win.frame:IsShown())
P.WatchManage(); f:Set(false); assert(not win.frame:IsShown() and not m:IsShown())
T.fire("BAG_UPDATE_DELAYED"); T.run(2); P.WatchManage(); assert(not win.frame:IsShown() and not m:IsShown() and #char.watch.list == 5)
f:Set(true); assert(win.frame:IsShown() and win.rows[5]:IsShown())
