-- What Zone info knows of each zone. Written by tools/zone_info.py (build 1.60.1.71619), which says
-- where each kind comes from: don't edit it here. Fishing skill is in Fishing's own Data.lua,
-- herbs and ore in GatherData.lua.

local _, CF = ...
local T = CF.Map

-- [map] = { from, to }
T.ZONE_LEVELS = {
    [1411] = { 1, 10 }, -- Durotar
    [1412] = { 1, 10 }, -- Mulgore
    [1413] = { 10, 30 }, -- The Barrens
    [1416] = { 28, 39 }, -- Alterac Mountains
    [1417] = { 30, 40 }, -- Arathi Highlands
    [1418] = { 36, 45 }, -- Badlands
    [1419] = { 46, 60 }, -- Blasted Lands
    [1420] = { 1, 12 }, -- Tirisfal Glades
    [1421] = { 10, 20 }, -- Silverpine Forest
    [1422] = { 48, 57 }, -- Western Plaguelands
    [1423] = { 54, 59 }, -- Eastern Plaguelands
    [1424] = { 20, 31 }, -- Hillsbrad Foothills
    [1425] = { 41, 54 }, -- The Hinterlands
    [1426] = { 1, 14 }, -- Dun Morogh
    [1427] = { 43, 56 }, -- Searing Gorge
    [1428] = { 50, 59 }, -- Burning Steppes
    [1429] = { 1, 10 }, -- Elwynn Forest
    [1430] = { 50, 60 }, -- Deadwind Pass
    [1431] = { 18, 30 }, -- Duskwood
    [1432] = { 10, 18 }, -- Loch Modan
    [1433] = { 15, 25 }, -- Redridge Mountains
    [1434] = { 30, 50 }, -- Stranglethorn Vale
    [1435] = { 36, 43 }, -- Swamp of Sorrows
    [1436] = { 9, 18 }, -- Westfall
    [1437] = { 20, 30 }, -- Wetlands
    [1438] = { 1, 11 }, -- Teldrassil
    [1439] = { 11, 19 }, -- Darkshore
    [1440] = { 19, 30 }, -- Ashenvale
    [1441] = { 23, 35 }, -- Thousand Needles
    [1442] = { 15, 25 }, -- Stonetalon Mountains
    [1443] = { 30, 39 }, -- Desolace
    [1444] = { 41, 54 }, -- Feralas
    [1445] = { 36, 50 }, -- Dustwallow Marsh
    [1446] = { 40, 50 }, -- Tanaris
    [1447] = { 43, 55 }, -- Azshara
    [1448] = { 47, 54 }, -- Felwood
    [1449] = { 48, 55 }, -- Un'Goro Crater
    [1451] = { 55, 59 }, -- Silithus
    [1452] = { 55, 60 }, -- Winterspring
    [2482] = { 55, 60 }, -- Mount Hyjal
    [2521] = { 1, 12 }, -- Zephras Isle
    [2548] = { 36, 44 }, -- Riverglades
}

-- "name|from|to|r for a raid|maps with a way in"
T.INSTANCES = {
    "Ragefire Chasm|13|18||1454",
    "The Hall of Thanes|13|20||1426,1455",
    "Ruins of Lordaeron|15|22||1420",
    "Wailing Caverns|15|24||1413",
    "Deadmines|17|26||1436",
    "Shadowfang Keep|20|30||1421",
    "Blackfathom Deeps|24|32||1440",
    "Stormwind Stockade|24|32||1453",
    "Excavation Site: Wetlands|26|33||1437",
    "City of Dalaran|28|35||1416",
    "Gnomeregan|29|38||1426",
    "Razorfen Kraul|29|38||1413",
    "Scarlet Monastery|30|46||1420",
    "The Drowned City|35|42||1434",
    "Razorfen Downs|37|46||1413,1441",
    "Krol'dok Stronghold|40|47||2548",
    "Uldaman|41|51||1418",
    "Zul'Farrak|44|54||1446",
    "Maraudon|46|55||1443",
    "Alcaz Prison|48|55||1445",
    "Sunken Temple|50|60||1435",
    "Blackrock Depths|52|60||1427,1428",
    "Dire Maul|54|60||1444",
    "Blackmaw Hold|55|60||1447",
    "Blackrock Spire|55|60||1427,1428",
    "Scholomance|58|60||1422",
    "Stratholme|58|60||1423",
    "The Shaper's Terrace|58|60||1449",
    "Ahn'Qiraj Temple|60|60|r|1451",
    "Blackwing Lair|60|60|r|1427,1428",
    "Hyjal Summit|60|60|r|2482",
    "Molten Core|60|60|r|1427,1428",
    "Naxxramas|60|60|r|1423",
    "Onyxia's Lair|60|60|r|1445",
    "Ruins of Ahn'Qiraj|60|60|r|1451",
    "The Barrow Deeps|60|60|r|2482,1452,1447",
    "Zul'Gurub|60|60|r|1434",
}

-- "kind|side|map:place|map:place", side A, H or N for both
T.SHIPS = {
    "Boat|N|1413:Ratchet|1434:Booty Bay",
    "Zeppelin|H|1434:Grom'gol|1411:Orgrimmar",
    "Zeppelin|H|1411:Orgrimmar|1420:Undercity",
    "Zeppelin|H|1434:Grom'gol|1420:Undercity",
    "Boat|A|1437:Menethil Harbor|1445:Theramore",
    "Boat|A|1438:Rut'theran Village|1439:Auberdine",
    "Boat|A|1444:Feathermoon Stronghold|1444:the Forgotten Coast",
    "Boat|A|1437:Menethil Harbor|1439:Auberdine|1424:Southshore",
    "Boat|A|1439:Auberdine|1453:Stormwind Harbor",
    "Boat|N|2548:Powderfuse Port|1446:Steamwheedle Port",
    "Boat|A|2521:Valanaar|1416:Dalaran",
    "Boat|H|2521:Valanaar|1412:Skywatcher Plateau",
    "Tram|A|1453:Stormwind City|1455:Ironforge",
}
