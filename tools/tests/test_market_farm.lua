-- before: ConvrgeForeverDB = { modules = { market = true }, loot = { farm = { zones = {}, history = { { t = 1, zone = "Durotar", secs = 1800, value = 5000, money = 1000 }, { t = 2, zone = "Durotar", secs = 1800, value = 1000, money = 1000 }, { t = 3, zone = "Elwynn Forest", secs = 20, value = 90000, money = 0 } } } } }
-- What's worth gathering, and the prices of materials.
local CF = CF_NS
C_Map.GetMapChildrenInfo = function(c) return c == 1414 and { { mapID = 1411, name = "Durotar" }, { mapID = 1413, name = "The Barrens" } } or { { mapID = 1429, name = "Elwynn Forest" } } end
local rank = 60
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Mining", 1, rank, 300, 1, 1, 186, 0 end
local price = { [2770] = 100, [2771] = 900, [2589] = 50 }
CF.Items.AddPrices("test", function(id) return price[id], time() end)
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(1)
local A = CF.Market
local G = A.Gathering
assert(G.Kind(2770) == "ore" and G.Kind(1) == nil and G.Where(1) == nil)
assert(G.Where(2770) == nil, "not counted yet")
local f = CF:Feature("market", "farmPrices")
f:Set(true); assert(f.active)
SlashCmdList.CONVRGEFOREVER("worth"); T.run(3)
local page
for _, x in ipairs(T.frames) do if x.runs and x.pick and x.loop then page = x end end
assert(page and page.kind == "ore" and page.loop:IsShown())
local where = G.Where(2770)
assert(#where >= 2 and where[1].n >= where[2].n and where[1].text:find("spots"))
local function Rows() local t = {}; for _, r in ipairs(page.list.data) do t[#t + 1] = r.cols[1] end return table.concat(t, ",") end
assert(page.list.data[1].cols[1] == "Item 2770" and not Rows():find("2771"), Rows())     -- 60 isn't enough for tin
f:SetOpt("mine", false); T.run(0.2)
assert(Rows():find("Item 2771"), Rows())
-- Prices we don't know come last and say so
assert(page.list.data[#page.list.data].cols[4]:find("not known"))
-- Runs of a few seconds say nothing; the others go together
assert(#page.runs.data == 1 and page.runs.data[1].cols[1] == "Durotar" and page.runs.data[1].cols[2] == "2" and page.runs.data[1].cols[4]:find("0g 80s"), page.runs.data[1].cols[4])
local opened
C_Map.OpenWorldMap = function(map) opened = map end
local copper; for _, r in ipairs(page.list.data) do if r.id == 2770 then copper = r end end
copper.tip(GameTooltip); copper.onClick(); assert(not opened and page.item == 2770 and page.map == where[1].map and #page.zones.data == #where)
page.zones.data[2].onClick(); assert(page.map == where[2].map); page.open:Click(); assert(opened == where[2].map)
C_Map.GetMapArtLayerTextures = function() local t = {}; for i = 1, 12 do t[i] = i end return t end
assert(page.picture:Set(1411) > 0 and not page.picture.none:IsShown()); page.zones.data[1].onClick()
local pins = 0; for _, t in ipairs(page.picture.pins) do if t:IsShown() then pins = pins + 1 end end; assert(pins == where[1].n, pins)
opened = nil; T.combat = true; page.open:Click(); assert(not opened); T.combat = false
-- The other kinds
for _, kind in ipairs({ "cloth", "leather", "fish", "herb" }) do
    page.kind = kind; f:SetOpt("mine", false); T.run(0.2)
    assert(#page.list.data > 0, kind)
    for _, r in ipairs(page.list.data) do T.try("tip", r.tip, GameTooltip) end
end
f:SetOpt("mine", true); assert(#page.list.data == 0 and page.list.empty:GetText():find("haven't learned"), page.list.empty:GetText())

-- Materials
local K = CF.Crafts
CF:Feature("market", "reagents"):Set(true)
K.List = function() return { { id = 1, line = 197, name = "Bag", item = 9, makes = 1, reagents = { { 2996, 3 }, { 2589, 1 }, { 77, 1 } }, sources = {} } } end
K.ByItem = function(id) return id == 2996 and { { id = 2, line = 197, name = "Bolt", item = 2996, makes = 1, reagents = { { 2589, 2 } }, sources = {} } } or {} end
price[2996] = 150
SlashCmdList.CONVRGEFOREVER("materials"); T.run(0.5)
local mats
for _, x in ipairs(T.frames) do if x.note and x.pick and x.search and x.list and x.line then mats = x end end
local bolt, cloth, odd = unpack(mats.list.data)
assert(bolt.name == "Item 2996" and bolt.cols[4]:find("make it") and cloth.cols[4] == CF.W.C(CF.W.GREY, ""), tostring(bolt.cols[4]))
assert(odd.cols[2]:find("not known") and mats.note:GetText():find("1 of 3"), mats.note:GetText())
for _, r in ipairs(mats.list.data) do T.try("tip", r.tip, GameTooltip) end
price[2996] = 90; mats.search:SetText("2996"); assert(#mats.list.data == 1 and mats.list.data[1].cols[4]:find("buy it"))
-- What you carry, whatever it's for
price[2996] = 150; C_Item.GetItemCount = function(id) return id == 2589 and 7 or 0 end; mats.line = 0; mats.search:SetText(""); assert(#mats.list.data == 1 and mats.list.data[1].title:find("x7"), #mats.list.data)
f:Set(false)
