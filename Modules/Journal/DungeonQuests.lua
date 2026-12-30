-- Which quests send you into which dungeon, and quests new in WoW Forever that do. Written by tools/dungeon_quests.py,
-- which says where it's all from: change that, not this.
-- IN[place (Best's name)] = quest IDs. NEW is as QUESTS in QuestData.lua and goes in there; N: new in WoW Forever, so
-- its giver, and mostly its level, aren't known. WHO: id~who it's for~where, when it's nobody QuestData knows.
local _, CF = ...
local D = {}
CF.DUNGEON_QUESTS = D

D.IN = {
    ["Shadowfang Keep"] = "1013,1014,1098,1654,1740",
    ["Stormwind Stockades"] = "377,378,386,387,388,391",
    ["Deadmines"] = "166,373,1654,2040,92753,95036",
    ["Wailing Caverns"] = "914,1486,1487,6981",
    ["Razorfen Kraul"] = "1101,1102,1109,1142,1144,1221,1701,1838,6522,93604,96264",
    ["Blackfathom Deeps"] = "1198,1199,1200,1740,6561,6565,6921,6922",
    ["Uldaman"] = "17,704,709,721,722,1139,1360,1956,2198,2199,2200,2201,2202,2204,2240,2278,2279,2280,2283,2284,2318,2338,2339,2340,2341,2342,2361,2398,2418",
    ["Gnomeregan"] = "2841,2842,2843,2904,2922,2923,2924,2925,2926,2927,2928,2929,2930,2931,2945,2947,2949,2951,2952,2962,4601,4602,4605,4606,95041",
    ["Sunken Temple"] = "1446,3373,3446,3447,4143,4146,8232,8236,8253,8257,8413,8418,8422,8425,8713,9053,96088",
    ["Razorfen Downs"] = "3341,3523,3525,3636,6626,93604,96773,97196",
    ["Scarlet Monastery - Graveyard"] = "1051,96800",
    ["Scarlet Monastery - Armory"] = "1048,1053,96800",
    ["Scarlet Monastery - Cathedral"] = "1048,1053,96800",
    ["Scarlet Monastery - Library"] = "1048,1049,1050,1053,1951,96800",
    ["Zul'Farrak"] = "2768,2769,2770,2846,2861,2864,2865,2936,2991,3042,3527,8676,96770,96775",
    ["Lower Blackrock Spire"] = "4701,4724,4729,4742,4743,4788,4862,4866,4867,4903,4981,4982,4983,5001,5002,5081,5089,5103,5124,5160,5306,6569,8644,8966,8989,9319,96075",
    ["Upper Blackrock Spire"] = "4729,4734,4735,4764,4766,4768,4769,4974,5047,5102,5127,5166,5167,6502,6569,6602,6821,7761,8961,8995,95333,96075",
    ["Blackrock Depths"] = "3801,3802,3906,3907,3981,3982,4001,4002,4003,4004,4024,4063,4081,4082,4083,4121,4122,4123,4126,4128,4132,4133,4134,4136,4201,4241,4242,4262,4263,4264,4282,4286,4322,4324,4341,4342,4361,4362,4363,7201,7604,7848,8619,8961,9015,95116,96075,97197",
    ["Onyxia's Lair"] = "7490,7495,7635",
    ["Scholomance"] = "4771,5167,5341,5343,5382,5384,5466,5515,5529,7629,7644,7647,8258,8969,8992,9319,95160,96087,97169,97185",
    ["Zul'Gurub"] = "8042,8053,8054,8055,8056,8057,8058,8059,8060,8061,8062,8063,8064,8065,8066,8067,8068,8069,8070,8071,8072,8073,8074,8075,8076,8077,8078,8079,8117,8144,8183,8227,9023",
    ["Stratholme (Main Gate)"] = "5212,5214,5243,5251,5262,5281,5282,5305,5848,7642,8727,8968,8991,9257,9269,9270,9271,9319,96087,97179",
    ["Stratholme (Service Gate)"] = "5125,5166,5212,5213,5243,5263,5281,5282,5307,5463,5464,6163,7642,8945,9257,9269,9270,9271,96087,97179",
    ["Maraudon"] = "7029,7041,7044,7064,7065,7067,7068,7070,8635,93404,96776",
    ["Ragefire Chasm"] = "5722,5723,5724,5725,5728,5761",
    ["Molten Core"] = "6822,6824,7604,7632,7786,8578",
    ["Dire Maul (East)"] = "5526,7441,7463,7481,7482,7488,7489,7492,7494,7498,7499,7500,7501,7502,7503,7504,7505,7506,7507,7581,8967,8990,96076",
    ["Dire Maul (West)"] = "7461,7462,7463,7481,7482,7498,7499,7500,7501,7502,7503,7504,7505,7506,7507,7508,7509,7631,7643,7644,7647,7649,7650,7651,7703,7877,8948,8949,8950,9015,96076,97182,98830",
    ["Dire Maul (North)"] = "5518,5525,5528,7481,7482,7498,7499,7500,7501,7502,7503,7504,7505,7506,7507,7628,7703,9244,9245,9246,9319,96076",
    ["Blackwing Lair"] = "6569,7781,7783,8288,8730",
    ["Ruins of Ahn'Qiraj"] = "8556,8557,8558,8689,8690,8691,8692,8693,8694,8695,8696,8697,8698,8699,8700,8701,8702,8703,8704,8705,8706,8707,8708,8709,8710,8711,8712,8791,9023",
    ["Temple of Ahn'Qiraj"] = "8556,8557,8558,8579,8689,8690,8691,8692,8693,8694,8695,8696,8697,8698,8699,8700,8701,8702,8703,8704,8705,8706,8707,8708,8709,8710,8711,8712,8801,8802,9251",
    ["Naxxramas"] = "9033,9120,9229,9230,9232,9234,9235,9236,9237,9238,9239,9240,9241,9242,9243,9244,9245,9246,9251",
    ["City of Dalaran"] = "92432,92434,92456,92457,92458,92459,92489,93680,93689,96603,96984,96986,96987,96988,97287",
    ["The Drowned City"] = "95775,95776,95787,95788,95789,95791,96774,97130",
    ["Blackmaw Hold"] = "92065,92066,92343,92344,95087,96088,97173,97198,97327,99187",
    ["Hyjal Summit"] = "93314,94915,96494",
    ["Alcaz Prison"] = "95262,95309,95454,96332,96334,96335,96381,96772",
    ["Excavation Site: Wetlands"] = "95646,95647,95682,95697,95772",
    ["Ruins of Lordaeron"] = "92401,92421,92422,95216,95250",
    ["The Shaper's Terrace"] = "95188,95790,95924,95925,95926,95928,96088,97049",
    ["Krol'dok Stronghold"] = "94968,94972,94975,94982,94983,94984,96771",
    ["The Barrow Deeps"] = "97266",
    ["Hall of Thanes"] = "96393,96395,96403",
}
D.NEW = {
["i36"] = [[
92753~Destruction in Deadmines~18~0~~~t=Explosives placed~d N
95036~A Moon-Kissed Blade~25~0~~~t=Trevan's Weapon Notes,t=Whitestone Oak Lumber,t=Enchanted Silver Ingot,t=Purified Kor Gem~H d N
]],
["i47"] = [[
93604~Agamaggan's Blood~45~0~~~t=Virulent Blood of Agamaggan~d N
96264~Elemental Aid~33~0~~~t=Tattered Note~d N
]],
["i90"] = [[
95041~Data Hoarders~0~0~~~t:7=Gnomeregan Archival Data~A d N
]],
["i109"] = [[
96088~In Demand - Titan Relics~0~0~~~t=Ysera's Tear,t=Mark of Xavius,t=Freya's Sigil~d N
]],
["i129"] = [[
96773~The Coldbringer's Eye~41~0~~~t=The Coldbringer's Eye~d N
97196~The Coldbringer's Eye~41~0~~~t=The Coldbringer's Eye~d N
]],
["i189"] = [[
96800~Past Due~38~0~~~t=The Lost Magic of the Runemasters~d N
]],
["i209"] = [[
96770~The Witch Doctor's Head~46~0~~~t=Zum'rah's Head~d N
96775~Zum'rah's Head~46~0~~~t=Zum'rah's Head~H d N
]],
["i229"] = [[
96075~In Demand - Blackrock Legal Records~0~0~~~t=Nefarion's Remit,t=Overseer's License,t=Bronzebeard Wedding Contract~d N
95333~Smoldering Hide of the Beast~60~0~~~t=Smoldering Hide of the Beast~d N
]],
["i230"] = [[
97197~Fragment of the Firelands~55~0~~~t=Fragment of the Firelands~H d N
95116~Rage of Incendius~60~0~~~t=Incendius' Fury~d N
]],
["i289"] = [[
96087~In Demand - Plague Records~0~0~~~t=Headmaster's Records,t=Grain Shipment Records,t=Dathrohan's Correspondence~d N
97169~The Darkreaver Menace~60~0~~~t=Darkreaver's Head~d N
97185~Justice and Retribution~60~0~~~t=Spirit of Retribution,t=Blessed Arcanite Barding,t=Charger's Lost Soul,t=Divination Scryer~d N
95160~A Ritual Candle~60~0~~~t=Scholomance Ritual Candle~d N
]],
["i329"] = [[
97179~Collection of Goods~60~0~~~t:5=Stratholme Holy Water,t:10=Arthas' Tears,t:40=Runecloth,t:6=Arcanite Bar~H d N
]],
["i349"] = [[
93404~Rot and Regret~49~0~~~t=Vial of Earth Song Water,t=Woodwyrd extinguished~d N
96776~An'she's Radiance~51~0~~~t=An'she's Radiance~d N
]],
["i429"] = [[
96076~In Demand - Ancient Elven Curiosities~0~0~~~t=Felvine Seed,t=Earthstone Diamond Pinky Ring,t=Ancient Memento~d N
97182~An Offering of Vengeance~60~0~~~t=Manna-Enriched Horse Feed~d N
98830~The Broken Glaive~60~0~~14358~~d N
]],
["i2959"] = [[
92432~An Alarming Request~0~0~~~~d N
92434~Blood in the Streets~0~0~~~t=Find a way into Dalaran along the Lordamere Lake~d N
92456~A Green Sample~33~0~~~t=Fel Infused Blossom~A d N
92457~Starving Arcane~33~0~~~t:8=Seeking Remnant,t:8=Saturated Remnant,t:8=Mana Echo~d N
92458~Heart of Disruption~33~0~~~t=Arcane Mote~d N
92459~Friend of the Kirin Tor~0~0~~~~d N
92489~Power Overwhelming~33~0~~5694~t=Arcanic Enigma~A d N
93680~Key to the City~0~0~~2410~t=Grimy Key~H d N
93689~Friend of the Kirin Tor~0~0~~~~d N
96603~Unstable Magic~60~0~~~t:10=Mote of Unstable Magic~d N
96984~Heart of Disruption~33~0~~2410~t=Arcane Mote~H d N
96986~The Grave Knight~33~0~~2278~t=Atrexis the Grave Knight~H d N
96987~Opportunistic Education~33~0~~~t=The Founding of Dalaran~d N
96988~Source of Power~33~0~~~t:6=Cracked Sentry Core~H d N
97287~Shrewd Negotiations~0~0~~~~d N
]],
["i2970"] = [[
95775~The Drowned City~40~0~~~t=The First Tablet of I'lalai,t=The Second Tablet of I'lalai,t=The Third Tablet of I'lalai,t=The Fourth Tablet of I'lalai~d N
95776~The Only Good Brinescale...~38~0~~~t=Var'Taka~d N
95787~Take Two With Water~40~0~~~t=The First Tablet of I'lalai,t=The Second Tablet of I'lalai,t=The Third Tablet of I'lalai,t=The Fourth Tablet of I'lalai~d N
95788~Magics of the Drowned City~40~0~~~t:5=I'lalai Fetish~d N
95789~Shady Saltseers~40~0~~~t:10=Voodoo-Infused Artifact~d N
95791~The Saltseer Captain~40~0~~~t=Captain Dreadrise,t:3=Saltseer Coroner~d N
96774~Ancient Gurubashi Idol~40~0~~~t=Ancient Gurubashi Idol~d N
97130~Ancient Gurubashi Secrets~40~0~~~t=Ancient Gurubashi Idol~d N
]],
["i2974"] = [[
92065~Blackmaw Reclamation~60~0~~~t=Head of Varrox Bleakhoof~d N
92066~The Twin Bears~55~0~~~t=Totem of Ursoc,t=Totem of Ursol~d N
92343~Get to the Roots of It~55~0~~5770~t:10=Nordrassil Root Cap~H d N
92344~Get to the Roots of It~55~0~~4217~t:10=Nordrassil Root Cap~A d N
97173~Blackmaw Magic~59~0~~~t=Blackmaw Ritual Totem~d N
97198~Blackmaw Magic~59~0~~~t=Blackmaw Ritual Totem~d N
97327~Blackmaw Pouches~60~0~~~t:5=Blackmaw Pouch~d N
99187~The Reliquary of Tyr~58~0~~~t=Reliquary of Tyr~d N
95087~A Fungus Among Them~60~0~~~t=Peculiar Fungus~d N
]],
["i2981"] = [[
93314~The Gods of the Summit~60~0~~~~d N
96494~Gathering Storm~0~0~~~~d N
94915~Undying Leaves~60~0~~~t:25=Undying Leaf~d N
]],
["i2994"] = [[
95262~The Secret Prison~53~0~~~t=Explore Alcaz Prison,t=Learn what became of Varian Wrynn~d N
95309~No Orc Left Behind~53~0~~~t=Find Commander Folkar~d N
95454~The Honor of the Kor'kron~53~0~~~t=Find Varian Wrynn,t=Read the note on the ground~d N
96332~A Little Payback~53~0~~~t:15=Strashaz Soldier,t:8=Strashaz Enchantress,t=Ca'zass's Head~d N
96334~Blood Red Bandanas~53~0~~~t:8=Blood Red Bandana~d N
96335~The Man in the Iron Chains~53~0~~~t=Ornate Shackle Key~d N
96381~A Bit of Wet Work~53~0~~~t:15=Strashaz Soldier,t:8=Strashaz Enchantress,t=Ca'zass's Head~d N
96772~The Dragon's Journal~53~0~~~t=Zarla's Journal~d N
]],
["i2998"] = [[
95646~Horrors in the Highland~31~0~~1244~t=Horrible Rootcore~A d N
95647~Lost in the Thicket Things~31~0~~~t=Learn what happened to Ardin Grassman~d N
95682~Open the Maw~31~0~~~t:2=Dragonmaw Saboteur,t:4=Dragonmaw Warder,t=Dragonmaw Dispatch~d N
95697~Changing Tastes~31~0~~~t:4=Thicket Raptor Meat~d N
95772~Songblade Search~31~0~~~~A d N
]],
["i2999"] = [[
92401~A Frightened Request~22~0~~~t=Investigate the disappearance of Edward Heartweaver in the Ruins of Lordaeron.~d N
92421~Light's Justice~22~0~~~t:25=Intact Limbs~H d N
92422~The Wrath of Rath'mael~22~0~~~t=Rath'mael~H d N
95216~The New Plague~22~0~~~t=Highly Toxic Strain~H d N
95250~Abominable Creatures~21~0~~~t=Head of the Baron~d N
]],
["i3001"] = [[
95790~Digestible Research~60~0~~~t:15=Partially Digested Journal Page~d N
95924~Panic at the Digsite~60~0~~~t=Venomridge,t:6=Ravasaur Matriarch,t:9=Ironhide Ravasaur~d N
95925~Mapping the Way Forward~60~0~~~t=Pillar of Assimilation,t=The Achromatic Crystal,t=The Western Gates,t=The Regrowth Vestibule,t=The Unearthed Stone Watcher~d N
95926~The Dark Crystal~60~0~~~t=Drained Crystal Fragment~d N
95928~Crystalline Elements~60~0~~~t=Fiery Crystal,t=Charged Crystal,t=Noxious Crystal,t=Moist Crystal~d N
97049~Essence of Seeping Slimes~60~0~~~t:8=Seeping Slime Essence~d N
95188~Radiant Power Crystals~60~0~~~t=Radiant Power Crystal~d N
]],
["i3039"] = [[
94968~Eye of Mugg~45~0~~~t=Eye of Mugg~d N
94972~Tome of Twilight~44~0~~~t=Tome of Twilight~d N
94975~A Token of Vengeance~42~0~~~t:15=Cultist Ear~d N
94982~Eye of Mugg~45~0~~~t=Eye of Mugg~d N
94983~Twilight Mementos~42~0~~~t:8=Twilight Bangle~d N
94984~Tome of Twilight~44~0~~~t=Tome of Twilight~d N
96771~Vengeance of the Highborne~45~0~~~t=Zalfan Moonshadow~d N
]],
["i3052"] = [[
97266~First One's Free~0~0~~~~d N
]],
["i3065"] = [[
96393~Old Ironforge Incursion~16~0~~~t=Durgen Dirgehammer's Head~d N
96395~An Ancient Grudge~15~0~~~t=Faldrim Anvilmar~d N
96403~Important Heirlooms~15~0~~~t:8=Dwarven Heirloom~d N
]],
}
D.WHO = [[
92065~Gatekeeper Rageroar~Ursolan
92066~Lorekeeper Nok~Ursolan
92421~Morbin Lightbane~Undercity
92422~Deathguard Kristof~Brill
92432~Image of Archmage Modera~City of Dalaran
92434~Dalaran~
92456~Shylamiir~Stormwind City
92457~Archmage Modera~Dalaran
92458~Image of Archmage Modera~City of Dalaran
92459~Archmage Celindra~City of Dalaran
92753~Alba Fairmoon~Deadmines
93404~Woodwyrd~Forlorn Gardens
93604~Kog'thug the Brave~Bristleback Retreat
93689~Archmage Celindra~City of Dalaran
94915~Zavirax~
94968~Krom'rosh~
94982~Commander Brant~
95036~Trevan Rol~Sepulcher
95041~Jemma Quikswitch~Ironforge
95087~Master Mycologist Shurome~Emerald Sanctuary
95116~Igthar Forgefury~Blackrock Mountain
95160~Naia Moonsong~Hidden Grove
95216~Theodore Griffs~Undercity
95250~Captain Truman~
95333~Or'kug~
95682~Deathstalker Agent~
95772~Dorin Songblade~
96075~Pix Xizzix~Booty Bay
96076~Pix Xizzix~Booty Bay
96087~Pix Xizzix~Booty Bay
96088~Pix Xizzix~Booty Bay
96332~Sergeant Ulka~
96381~Sully McCleary~
96395~Ghostly Attendant~Hall of Thanes
96603~Archmage Celindra~Dalaran
96770~Archmage Lan'dalock~Dalaran
96775~Mazu'kon~Mulgore
96987~Rexxie Copperclutch~
96988~Doctor Martin Felben~Undercity
97169~Eldrun Stormbreaker~Forlorn Caverns
97179~Ott~Hillsbrad Foothills
97197~Alaana Stormwalker~Mulgore
97287~Image of Archmage Modera~Dalaran
97327~Ekkal~Ruins of Eldarath
]]
