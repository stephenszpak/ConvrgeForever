-- before: ConvrgeForeverDB = { modules = { map = true } }
-- Zone info: the lines for a zone, the panel and the box on the world map.
T.map, T.pos = 1411, { 0.5, 0.25 }
UnitLevel = function() return 15 end
T.mapNames[1454], T.mapNames[1420], T.mapNames[1434], T.mapNames[2652] = "Orgrimmar", "Tirisfal Glades", "Stranglethorn Vale", "Shen'dralas"
-- Durotar on the right of the Barrens, both all the way down; nothing in between
C_Map.GetMapInfoAtPosition = function(_, x) return { mapID = x < 0.5 and 1413 or x < 0.9 and 1411 or 1414 } end
local skills = {}
GetProfessions = function() return skills[1] and 1, skills[2] and 2 end
GetProfessionInfo = function(i) return "x", 1, skills[i][2], 300, 1, 1, skills[i][1], 0 end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(3)
local CF, M = CF_NS, CF_NS.Map
local f = CF:Feature("map", "zoneInfo")
local grows = {
    [1411] = { { name = "Peacebloom", kind = "herb", skill = 1 }, { name = "Copper Vein", kind = "ore", skill = 1 }, { name = "Battered Chest", kind = "chest", skill = 0 } },
    [1413] = { { name = "Tin Vein", kind = "ore", skill = 65 } },
}
M.Nodes = { Zone = function(map) return grows[map] or {} end }
assert(ConvrgeForeverZoneInfo == nil, "nothing made while off")
f:Set(true)
local panel = ConvrgeForeverZoneInfo
local function Has(s, box) return (box or panel).text:GetText():find(s, 1, true) end
assert(panel:IsShown() and panel.title:GetText() == "Durotar")
assert(Has("1-10") and Has("Zeppelin") and Has("Undercity, Tirisfal Glades") and Has("Grom'gol, Stranglethorn Vale"), panel.text:GetText())
assert(not Has("Herbs") and not Has("Ore") and not Has("Fishing"), "no professions")
assert(not Has("Next to"), "still counting")
T.run(3, 0.05)
assert(Has("Next to|r  The Barrens"), panel.text:GetText())

skills[1] = { 186, 30 }
T.fire("SKILL_LINES_CHANGED")
assert(Has("Copper |cff88dd881|r") and not Has("Peacebloom"), panel.text:GetText())
f:SetOpt("mine", false)
assert(not Has("Chest") and Has("Peacebloom |cff9999991|r") and Has("Fishing"), panel.text:GetText())
T.map = 1413; T.fire("ZONE_CHANGED_NEW_AREA")
assert(Has("Tin |cffff666665|r") and Has("Wailing Caverns") and Has("Boat|r  Ratchet to Booty Bay, Stranglethorn Vale"), panel.text:GetText())
T.map = 2652; T.fire("ZONE_CHANGED_NEW_AREA")
assert(Has("Level  not known") and Has("Fishing  not known") and Has("Herbs  not known") and Has("Ore  not known"), panel.text:GetText())

-- Combat, instances, no zone
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not panel:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(panel:IsShown())
T.map = nil; T.fire("ZONE_CHANGED_NEW_AREA"); assert(not panel:IsShown())

-- On the map: the zone shown, nothing for a continent
T.OpenMap(1411); T.run(1)
local box = M.Front("zoneInfo")
assert(box:IsShown() and box.title:GetText() == "Durotar" and Has("Zeppelin", box))
T.shownMap = 1414; T.run(1); assert(not box:IsShown())
T.shownMap = 1411; f:SetOpt("map", false); T.run(1); assert(not box:IsShown())
f:Set(false); assert(not panel:IsShown())

-- The data: known maps, sane levels
for map, r in pairs(M.ZONE_LEVELS) do assert(map > 1410 and r[1] >= 1 and r[1] <= r[2] and r[2] <= 60, map) end
