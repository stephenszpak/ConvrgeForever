-- Library books, the sleeping bag's trail, names of new quests, and fish. Written by tools/journal_extras.py,
-- which says where it's all from: change that, not this.
local _, CF = ...
local D = {}
CF.JOURNAL_EXTRAS = D

-- Quests that are new in WoW Forever, by ID; the rest are in QuestData.lua.
D.NAMES = {
    [7487] = "Attunement to the Core",
    [96265] = "Secret of the Barrow Deeps",
    [96266] = "Secret of the Barrow Deeps",
    [79008] = "... and that note you found",
    [79192] = "Stepping Stones",
    [79980] = "Scramble",
    [79974] = "Wet Job",
    [79975] = "Eagle's Fist",
    [79976] = "This Must Be The Place",
}

-- item~name~quest~level~map~x~y~hint; one line for each place
D.BOOKS = [[
203755~Archmage Theocritus' Research Journal~79092~10~1429~65.4~70.1~Tower of Azora, third floor
209845~Bewitchments and Glamours~78142~15~1436~45.4~70.5~Moonbrook, first house from the east
208860~Rumi of Gnomeregan: The Collected Works~79093~10~1436~52.7~53.8~Sentinel Hill inn, behind the innkeeper
208860~Rumi of Gnomeregan: The Collected Works~79093~10~1432~35.6~48.9~Thelsamar inn, upper floor
209849~Crimes Against Anatomy~78147~25~1431~16.7~28.5~Raven Hill crypt, the bottom of the west stairs
209850~Runes of the Sorcerer-Kings~78148~18~1432~77.5~14.1~Ogre cave, left path
209848~Goaz Scrolls~78146~25~1437~33.6~47.9~Whelgar's Excavation, lower level, at the end
203754~Archmage Antonidas: The Unabridged Autobiography~79091~1~1455~75.7~10.5~Hall of Explorers, on the big table
208185~The Apothecary's Metaphysical Primer~79095~5~1420~59.4~52.3~Brill, the alchemist's shelf
209844~The Dalaran Digest, Vol. 23~78127~15~1421~63.5~63.1~Ambermill, the shelf in the main hall
209847~Arcanic Systems Manual~78145~20~1413~56.3~8.8~Top of the oil rig
208800~Baxtan: On Destructive Magics~79097~10~1413~62.7~36.3~Ratchet, the workshop behind the flight master
209846~Secrets of the Dreamers~78143~18~1413~46~36.5~Last cave before Wailing Caverns, outside the dungeon
209843~Nar'thalas Almanac, Vol. 74~78124~15~1439~59.6~22.2~Down the stairs of the ruins, before the water
209851~Fury of the Land~78149~15~1442~74.4~85.7~East of the camp, on a barrel in the tent by the totem
207972~The Lessons of Ta'zo~79094~1~1454~38.6~78.4~Darkbriar Lodge, the large tablet
213165~Basilisks: Should Petrification be Feared?~79535~35~1434~41.3~50.9~The table outside the basilisk cave; the path starts at 37.1, 48.8
215683~Geomancy: The Stone-Cold Truth~79947~28~1441~34.4~40~Big hut on the Grimtotem mesa; the way up starts at 31.9, 38.5
215815~Defensive Magics 101~79948~35~1416~48.4~57.5~Ogre tower at the crossroads
215822~RwlRwlRwlRwl!~79952~35~1445~57.1~20.8~The furnace in the murloc camp
215816~A Web of Lies: Debunking Myths and Legends~79949~35~1417~73.6~65.2~Witherbark Village, the east hut
215817~Demons and You~79950~35~1443~55.1~26.2~Thunder Axe Fortress, the big building
215820~Mummies: A Guide to the Unsavory Undead~79951~40~1418~56.7~39.7~Up the hill past the two dwarves, inside the crypt
228141~Necromancy 101~84402~55~1422~69.2~72.3~Upper floor of the ruin around Scholomance's door
228132~Undead Potatoes~84395~52~1422~38.3~54.6~Second floor of the house by the barn
228135~A Study of the Light~84398~55~1423~71.8~48.2~Light's Hope Chapel
228138~The Knight and the Lady~84400~55~1423~47.3~42.3~Burnt house by the lake
228140~Scourge: Undead Menace or Misunderstood?~84401~55~1423~26.6~14.5~The near side of the bridge to Stratholme
220345~Sanguine Sorcery~81947~45~1435~70.2~51.9~Top level of the Sunken Temple, at the back, outside the dungeon
220350~Venomous Journeys~81954~45~1425~35.8~72.5~Inside the half round wall by the first pyramid
228134~Northern Kalimdor - A Comprehensive Guide~84397~50~1448~65.1~3.2~Timbermaw Hold's tunnel, left of the bridge halfway
228136~Ka-Boom!~84399~55~1452~60.4~37.4~Everlook
220349~Stonewrought Design~81953~50~1428~31.1~30.1~Inside Blackrock Mountain, by Franclorn's tomb
228133~Magma or Lava?~84396~50~1428~31.1~30.1~Inside Blackrock Mountain, past Lothos Riftwaker
220352~A Mind of Metal~81955~45~1427~38.1~49.8~A tent with a Dark Iron dwarf
220348~Everyday Etiquette~81952~48~1447~20.4~62.3~North of the flight master, before the ruins
220346~Legends of the Tidesages~81949~45~1446~72.6~47.5~Lost Rigger Cove, a bookshelf in the middle building
220353~Conjurer's Codex~81956~45~0~0~0~
]]
D.REWARDS = {        -- quest, books handed in, level
    { 78150, 10, 0 },     -- Friend of the Library
    { 79536, 20, 20 },     -- Greater Friend of the Library
    { 82208, 25, 30 },     -- Greater Friend of the Library
    { 84394, 0, 0 },     -- Greater Friend of the Library
}
D.LIBRARIANS = {
    A = { "Garion Wendell", 1453, 49, 86.3 },
    H = { "Owen Thadd", 1458, 74, 32.5 },
}

-- Where the sleeping bag's quests are handed in, by quest; the first in the other side's zone.
D.CAMP = {
    ["W"] = { 1436, 37.1, 50.1 },
    ["B"] = { 1413, 46.1, 74.3 },
    [79192] = { 1442, 54.6, 52.4 },
    [79980] = { 1442, 39.6, 49.9 },
    [79974] = { 1432, 49.5, 12.9 },
    [79975] = { 1424, 87.4, 49.6 },
    [79976] = { 1424, 87.4, 49.6 },
}

-- What can be fished in a zone, by its map: item IDs, from Classic.
D.FISH = {
    [1411] = "6289,6291,6303",     -- Durotar
    [1412] = "6289,6291",     -- Mulgore
    [1413] = "6289,6291,6303,6308,6358,6361,6458,6522,6645",     -- The Barrens
    [1416] = "6308,8365",     -- Alterac Mountains
    [1417] = "4603,6308,6358,6359,6362,8365",     -- Arathi Highlands
    [1420] = "6289,6299,6303",     -- Tirisfal Glades
    [1421] = "6289,6299,6303,6358,6361",     -- Silverpine Forest
    [1422] = "6358,8365,13757,13758,13759,13760,13881",     -- Western Plaguelands
    [1423] = "13757,13758,13759,13760,13889",     -- Eastern Plaguelands
    [1424] = "6289,6308,6358,6359,6361",     -- Hillsbrad Foothills
    [1425] = "6358,8365,13756,13757,13758,13759,13760,13881",     -- The Hinterlands
    [1426] = "6289,6291",     -- Dun Morogh
    [1428] = "13757,13758,13759,13760,13889",     -- Burning Steppes
    [1429] = "6289,6291",     -- Elwynn Forest
    [1430] = "13757",     -- Deadwind Pass
    [1431] = "6289,6308",     -- Duskwood
    [1432] = "6317",     -- Loch Modan
    [1433] = "6289,6308",     -- Redridge Mountains
    [1434] = "4603,6308,6358,6359,6362,8365,13756",     -- Stranglethorn Vale
    [1435] = "4603,6308,6358,6359,6362,8365",     -- Swamp of Sorrows
    [1436] = "6289,6291,6303,6308,6358,6361,6645",     -- Westfall
    [1437] = "6289,6308,6358,6359,6361",     -- Wetlands
    [1438] = "6289,6291,6303",     -- Teldrassil
    [1439] = "6289,6291,6303,6308,6358,6361,6645,12238",     -- Darkshore
    [1440] = "6289,6308,6358,6359,6361",     -- Ashenvale
    [1441] = "6308,8365",     -- Thousand Needles
    [1442] = "6289,6291,6308,6458,6645",     -- Stonetalon Mountains
    [1443] = "4603,6308,6358,6359,6362,8365",     -- Desolace
    [1444] = "6308,8365,13756,13757,13758,13759,13760,13889",     -- Feralas
    [1445] = "4603,6308,6358,6359,6362,8365",     -- Dustwallow Marsh
    [1446] = "4603,6359,6362,13422,13754,13756",     -- Tanaris
    [1447] = "4603,6358,6359,6362,8365,13422,13754,13756,13757,13758,13759,13760,13881,13888,13893",     -- Azshara
    [1448] = "6358,8365,13757,13758,13759,13760,13881",     -- Felwood
    [1449] = "6358,8365,13757,13758,13759,13760,13881",     -- Un'Goro Crater
    [1450] = "6358,8365,13757,13758,13759,13760,13881",     -- Moonglade
    [1451] = "13757,13758,13759,13760,13889",     -- Silithus
    [1452] = "13757,13758,13759,13760,13889",     -- Winterspring
    [1453] = "6289,6291,6308,6645",     -- Stormwind City
    [1454] = "6289,6291,6308,6645",     -- Orgrimmar
    [1455] = "6289,6291,6308,6645",     -- Ironforge
    [1456] = "6289,6291,6308,6645",     -- Thunder Bluff
    [1457] = "6289,6291,6308,6645",     -- Darnassus
    [1458] = "6289,6291,6299,6308,6645",     -- Undercity
}
