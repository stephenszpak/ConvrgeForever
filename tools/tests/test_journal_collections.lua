-- before: ConvrgeForeverDB = { modules = { journal = true, map = true, fishing = true }, fishing = { spots = { ["Durotar"] = { zone = "Durotar", catches = 4, getaways = 0, items = { [6289] = 3, [6353] = 1 } } } } }
-- What you've collected, read from the other modules' logs.
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 134400, id == 6353 and 15 or 0, 0 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, J, Map = CF_NS, CF_NS.Journal, CF_NS.Map
local function Have(list) local n = 0; for _, e in ipairs(list) do assert(e.name); if e.have then n = n + 1 end end return n, #list end
local n, all = Have(J.Collected("fish")); assert(n == 1 and all > 20, n .. "/" .. all .. ": a fish, not the chest")
n, all = Have(J.Collected("herb")); assert(n == 0 and all > 20)
assert(select(2, J.Collected("herb")), "says what has to be on")
assert(#J.Collected("ore") > 8 and #J.Collected("dish") > 50)
CF:Feature("map", "gatherLog"):Set(true)
assert(not select(2, J.Collected("herb")))
T.map, T.pos = 1411, { 0.5, 0.5 }
local calls = {}
CF.Alerts.Show = function(a) calls[#calls + 1] = a end
local f = CF:Feature("journal", "collections")
local name = C_Item.GetItemNameByID
C_Item.GetItemNameByID = function() end
f:Set(true); T.run(6); assert(#calls == 0, "nothing new at first")
C_Item.GetItemNameByID = function(id) return "Fish " .. id end
T.fire("LOOT_CLOSED"); T.run(2); assert(#calls == 0, "a name that loads late isn't a new fish")
C_Item.GetItemNameByID = name
local copper = Map.Nodes.Get("Copper Vein")
Map.Gather.Got("Copper Vein", "ore", copper)
T.fire("LOOT_CLOSED"); T.run(2)
assert(#calls == 1 and calls[1].text:find("First Copper Vein: 1 of"), calls[1] and calls[1].text)
Map.Gather.Got("Copper Vein", "ore", copper); T.fire("LOOT_CLOSED"); T.run(2); assert(#calls == 1)
assert(Have(J.CollectedIn(1411)) >= 1)
SlashCmdList.CONVRGEFOREVER("collections")
local w = ConvrgeForeverCollections
assert(w:IsShown() and w.sum:GetText():find("^1 of"))
for _, b in ipairs(T.frames) do if b.value and b:GetParent() == w.tabs then b:Click(); assert(#w.list.data > 0, b.value) end end
assert(w.zones:IsShown() and #w.zones.data > 35); w.zones.data[2].onClick(); w.only:Click()
f:Set(false)
