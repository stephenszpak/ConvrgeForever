-- before: ConvrgeForeverDB = { modules = { loot = true }, loot = { features = { taskList = { on = true } } } }
-- Task list: adding, who it's for, resets, items ticking off, order, vendors.
local CF = CF_NS
local L = CF.Loot
local server, day, week, have = 1000000, 3600, 90000, { [201] = 3 }
GetServerTime = function() return server end
C_DateAndTime = { GetSecondsUntilDailyReset = function() return day end, GetSecondsUntilWeeklyReset = function() return week end }
C_Item.GetItemCount = function(id, bank) assert(not bank, "bags only"); return have[id] or 0 end
local NAMES = { [201] = "Runecloth", [202] = "Iron Bar" }
C_Item.GetItemNameByID = function(id) return NAMES[id] or "Item " .. id end
C_Item.GetItemInfoInstant = function(x) if type(x) == "number" then return x, "", "", "", 1, 0, 0 end if x == "Runecloth" then return 201 end end
C_Container.GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end
C_Container.GetContainerItemInfo = function() return { itemID = 202, stackCount = 1 } end
HandleModifiedItemClick = function() return false end

T.fire("PLAYER_LOGIN")
local f, db, char = CF:Feature("loot", "taskList"), CF.db.loot, CF.char.loot
local function Win(key) for _, x in ipairs(T.frames) do if x._points[1] and x._points[1][1] == "TOPLEFT" and x._points[1][4] == key then return x end end end
local list, short = Win(20), Win(420)
assert(list:IsShown() and not short:IsShown(), "an empty list says how to start")
f:SetOpt("showEmpty", false); assert(not list:IsShown()); f:SetOpt("showEmpty", true)

L.OpenTasks()
local w = ConvrgeForeverTasks
local function Add(text) w.box:SetText(text); w.box._scripts.OnEnterPressed(w.box) end
Add("   "); assert(#char.tasks.list == 0)
Add(" Farm 100 |cffwood "); Add("Daily thing"); Add("Weekly thing")
local t = char.tasks.list
assert(#t == 3 and t[1].text == "Farm 100 cffwood", t[1].text)
assert(w.box:GetText() == "" and w.picked == "t3")

-- Resets, by the game's times
w.picked = "t2"; w.reset.Refresh()
local function Choice(c, n) for _, x in ipairs(T.frames) do if x._parent == c and x.value == n then x:Click() end end end
Choice(w.reset, "DAY"); assert(t[2].reset == "DAY")
w.picked = "t3"; Choice(w.reset, "WEEK")
local function Row(text) for _, r in ipairs(T.frames) do if r.item and r._parent == list and r:IsShown() and r.item.label:find(text, 1, true) then return r end end end
for _, n in ipairs({ "Farm", "Daily", "Weekly" }) do Row(n):Click("LeftButton") end
assert(t[1].done == true and t[2].done == server + 3600 and t[3].done == server + 90000)
server = server + 3601; T.run(61, 1); assert(Row("Daily").item.icon:find("CheckBox") and Row("Weekly").item.icon:find("ReadyCheck"))
server = server + 90000; day, week = nil, SECRET; T.run(61, 1)
assert(Row("Weekly").item.icon:find("CheckBox") and Row("Farm").item.icon:find("ReadyCheck"))
Row("Weekly"):Click("LeftButton"); assert(t[3].done == server + 7 * 86400, "no reset time to read")

-- For every character: its own tick; once for all: one tick
w.picked = "t3"; w:Refresh(); Choice(w.whoTask, "EACH")
assert(#t == 2 and #db.tasks.list == 1 and db.tasks.list[1].done == nil and char.tasks.done[3])
Choice(w.whoTask, "ONCE"); assert(not char.tasks.done[3] and db.tasks.list[1].done)
Row("Weekly"):Click("LeftButton"); assert(not db.tasks.list[1].done)

-- Order stays within its part
w.kind, w.picked = "item", nil; w:Refresh()
Add("20 Runecloth"); Add("iron"); Add("nothing like it")
assert(w.hint:GetText():find("doesn't know") and w.box:GetText() == "nothing like it")
Add("203"); GetCursorInfo = function() return "item", 204, "|h[Ore]|h" end; list._scripts.OnReceiveDrag()
T.shift = true; HandleModifiedItemClick("|Hitem:205:0|h[Gem]|h"); T.shift = false
local order = function() return table.concat(char.tasks.order, " ") end
assert(order() == "t1 t2 t3 i201 i202 i203 i204 i205", order())
w.picked = "t3"; w.up:Click(); w.picked = "i201"; w.down:Click(); w.picked = "i202"; w.up:Click()
assert(order() == "t1 t3 t2 i202 i201 i203 i204 i205", order())
for _, k in ipairs({ "i203", "i204", "i205" }) do w.picked = k; w.remove:Click() end

-- Items tick themselves off, and come back when they're used up
assert(t[3].item == 201 and t[3].want == 20 and Row("Runecloth").value:GetText():find("3 / 20"))
w.picked = "i201"; w:Refresh(); w.value:SetText("5"); assert(t[3].want == 5); w.value:SetText("x"); assert(t[3].want == 5)
have[201] = 5; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Row("Runecloth").item.icon:find("ReadyCheck"))
f:SetOpt("hideDone", true); assert(not Row("Runecloth") and not Row("Farm")); f:SetOpt("hideDone", false)
have[201] = SECRET; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Row("Runecloth").value:GetText():find("?", 1, true))
have[201] = 1

-- Vendors and the auction house: what's missing, folded until clicked
GetMerchantNumItems, GetMerchantItemID = function() return 1 end, function() return 202 end
T.fire("MERCHANT_SHOW"); assert(short:IsShown())
local function Short(n) local r = {}; for _, x in ipairs(T.frames) do if x.item and x._parent == short and x:IsShown() then r[#r + 1] = x end end return r[n], #r end
assert(select(2, Short(1)) == 1 and Short(1).value:GetText():find("1 sold here"))
Short(1):Click(); assert(select(2, Short(1)) == 3)
T.fire("MERCHANT_CLOSED"); assert(not short:IsShown())
local typed
AuctionHouseFrame = CreateFrame("Frame"); AuctionHouseFrame.SetSearchText = function(_, x) typed = x return true end
T.fire("AUCTION_HOUSE_SHOW"); Short(1):Click(); assert(typed == nil)
Short(3):Click(); assert(typed == "Runecloth", tostring(typed))
have[201], have[202] = 5, 1; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(not short:IsShown(), "nothing missing")
have[201] = 0; f:SetOpt("stop", false); assert(not short:IsShown()); f:SetOpt("stop", true); assert(short:IsShown())
T.fire("AUCTION_HOUSE_CLOSED"); assert(not short:IsShown())

-- Done to-dos go in one click, not those that start over
w.kind, w.picked = "task", "t1"; w:Refresh(); w.tidy:Click()
assert(order() == "t3 t2 i202 i201", order())

-- Combat and off
f:SetOpt("hideCombat", true)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not list:IsShown()); T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(not list:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(list:IsShown())
f:Set(false); assert(not list:IsShown() and not w:IsShown())
