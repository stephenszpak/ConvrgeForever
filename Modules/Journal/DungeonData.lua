-- Dungeons and raids: encounter and NPC IDs, reputations, keys and resets. Written by tools/dungeons.py, which says
-- where it's all from: change that, not this. Names, levels, bosses and loot are Best's (SourceData.lua).
local _, CF = ...
local D = {}
CF.DUNGEONS = D

-- name~lowest level to go in~days a raid lasts~zone when no map knows the entrance~faction:standing it counts up to,...
-- ~what it takes: i(tem) or q(uest), ID:how,...
D.PLACES = {
    "Shadowfang Keep~11",
    "Stormwind Stockades~15",
    "Deadmines~10",
    "Wailing Caverns~10",
    "Razorfen Kraul~25",
    "Blackfathom Deeps~15",
    "Uldaman~30",
    "Gnomeregan~19~~~~i6893:back",
    "Sunken Temple~45",
    "Razorfen Downs~35",
    "Scarlet Monastery - Graveyard~20",
    "Scarlet Monastery - Armory~20~~~~i7146:door",
    "Scarlet Monastery - Cathedral~20~~~~i7146:door",
    "Scarlet Monastery - Library~20",
    "Zul'Farrak~39",
    "Lower Blackrock Spire~48",
    "Upper Blackrock Spire~48~~~1:5~i12344:door",
    "Blackrock Depths~42~~~1:5~i11000:inside",
    "Onyxia's Lair~~7~~~i16309:enter",
    "Scholomance~33~~~2:7~i13704:door",
    "Zul'Gurub~~3~~3:7",
    "Stratholme (Main Gate)~37~~~2:7~i7146:inside",
    "Stratholme (Service Gate)~37~~~2:7~i12382:door",
    "Maraudon~25",
    "Ragefire Chasm~10",
    "Molten Core~50~7~~1:7~q7848:window",
    "Dire Maul (East)~31",
    "Dire Maul (West)~31~~~~i18249:door",
    "Dire Maul (North)~31~~~~i18249:door",
    "Blackwing Lair~~7~~~q7761:enter",
    "Ruins of Ahn'Qiraj~~3~~4:7,5:7",
    "Temple of Ahn'Qiraj~~7~~4:7,5:7",
    "Naxxramas~~7~1423~~q9121:enter",
    "City of Dalaran~~~1416~~i277507:new",
    "The Drowned City~~~1434",
    "Blackmaw Hold~~~1447",
    "Hyjal Summit~~7~2482",
    "Alcaz Prison~~~1445",
    "Excavation Site: Wetlands~~~1437",
    "Ruins of Lordaeron~~~1420",
    "The Shaper's Terrace~~~1449",
    "Krol'dok Stronghold~~~2548",
    "The Barrow Deeps~~7~2482",
    "Hall of Thanes~~~1455",
}

-- [instance map] = boss:encounter ID:NPC ID;... (as far as they're known)
D.BOSSES = {
    [33] = [[Rethilgore:2748:3914;Razorclaw the Butcher:2749:3886;Baron Silverlaine:2750:3887;Commander Springvale:2751:4278;Odo the Blindwatcher:2752:4279;Fenrus the Devourer:2753:4274;Wolf Master Nandos:2754:3927;Archmage Arugal:2755:4275]],
    [34] = [[Targorr the Dread:2756:1696;Kam Deepfury:2757:1666;Hamhock:2758:1717;Dextren Ward:2759:1663;Bazil Thredd:2760:1716]],
    [36] = [[Rhahk'Zor:2741:644;Sneed:2742:643;Miner Johnson:3676:3586;Gilnid:2743:1763;Captain Greenskin:2744:647;Mr. Smite:2745:646;Cookie:2746:645;Edwin VanCleef:2747:639]],
    [43] = [[Lady Anacondra:585:3671;Lord Cobrahn:586:3669;Kresh:587:3653;Lord Pythas:588:3670;Skum:589:3674;Lord Serpentis:590:3673;Verdan the Everliving:591:5775;Mutanus the Devourer:592:3654]],
    [47] = [[Roogug:2773:6168;Aggem Thorncurse:2774:4424;Death Speaker Jargba:2775:4428;Overlord Ramtusk:2776:4420;Agathelos the Raging:2777:4422;Charlga Razorflank:2778:4421]],
    [48] = [[Ghamoo-ra:2916:4887;Lady Sarevess:2915:4831;Gelihast:2914:6243;Lorgus Jett:2913:12902;Old Serra'kis:2912:4830;Twilight Lord Kelris:2911:4832;Aku'mai:2910:4829]],
    [70] = [[Revelosh:547:6910;The Lost Dwarves:548:6906;Ironaya:549:7228;Obsidian Sentinel:1887:7023;Ancient Stone Keeper:551:7206;Galgann Firehammer:552:7291;Grimlok:553:4854;Archaedas:554:2748]],
    [90] = [[Grubbis:2768:7361;Viscous Fallout:2769:7079;Electrocutioner 6000:2770:6235;Crowd Pummeler 9-60:2771:6229;Mekgineer Thermaplugg:2772:7800]],
    [109] = [[Atal'alarion:3582:8580;Avatar of Hakkar:3583:8443;Shade of Eranikus:3584:5709;Hazzas:3585:5722;Morphaz:3586:5719;Weaver:3587:5720;Dreamscythe:3588:5721;Jammal'an the Prophet:3589:5710]],
    [129] = [[Tuten'kash:2780:7355;Plaguemaw the Rotting:2781:7356;Mordresh Fire Eye:2782:7357;Ragglesnout:2783:7354;Glutton:2784:8567;Amnennar the Coldbringer:2785:7358]],
    [189] = [[Interrogator Vishas:444:3983;Bloodmage Thalnos:2779:4543;Herod:448:3975;High Inquisitor Fairbanks:449:4542;High Inquisitor Whitemane:450:3977;Houndmaster Loksey:446:3974;Arcanist Doan:447:6487]],
    [209] = [[Hydromancer Velratha:593:7795;Gahz'rilla:594:7273;Antu'sul:595:8127;Theka the Martyr:596:7272;Witch Doctor Zum'rah:597:7271;Nekrum Gutchewer:598:7796;Shadowpriest Sezz'ziz:599:7275;Chief Ukorz Sandscalp:600:7267]],
    [229] = [[Highlord Omokk:267:9196;Shadow Hunter Vosh'gajin:268:9236;War Master Voone:269:9237;Mother Smolderweb:270:10596;Urok Doomhowl:271:10584;Quartermaster Zigris:272:9736;Halycon:274:10220;Gizrul the Slavener:273:10268;Overlord Wyrmthalak:275:9568;Mor Grayhoof:3761:16080;Pyroguard Emberseer:3062:9816;Warchief Rend Blackhand:3063:10429;The Beast:3068:10430;General Drakkisath:3069:10363;Lord Valthalak:3070:16042]],
    [230] = [[High Interrogator Gerstahn:227:9018;Lord Roccor:228:9025;Houndmaster Grebmar:229:9319;Ring of Law:230:10096;Theldren:3758:16059;Pyromancer Loregrain:231:9024;Lord Incendius:232:9017;Warder Stilgiss:233:9041;Fineous Darkvire:234:9056;Bael'Gar:235:9016;General Angerforge:236:9033;Golem Lord Argelmach:237:8983;Hurley Blackbreath:238:9537;Phalanx:239:9502;Ribbly Screwspigot:240:9543;Plugger Spazzring:241:9499;The Vault:2791:;Ambassador Flamelash:242:9156;The Seven:243:9035;Magmus:244:9938;Princess Moira Bronzebeard:2789:8929;Emperor Dagran Thaurissan:2790:9019]],
    [249] = [[Onyxia:1084:10184]],
    [289] = [[Kirtonos:2805:;Jandice Barov:2804:10503;Rattlegore:2811:11622;Marduk Blackpool:2809:10433;Vectus:2813:10432;Kormok:3055:16118;Ras Frostwhisperer:2810:;Instructor Malicia:2803:10505;Doctor Theolen Krastinov:2802:11261;Lorekeeper Polkelt:2808:10901;The Ravenian:2812:10507;Lord Alexei Barov:2807:10504;Lady Illucia Barov:2806:10502;Darkmaster Gandling:2801:1853]],
    [309] = [[High Priestess Jeklik:785:14517;High Priest Venoxis:784:14507;High Priestess Mar'li:786:14510;Bloodlord Mandokir:787:11382;Edge of Madness:788:15083;High Priest Thekal:789:14509;Gahz'ranka:790:15114;High Priestess Arlokk:791:14515;Jin'do the Hexxer:792:11380;Hakkar:793:14834]],
    [329] = [[Hearthsinger Forresten:473:10558;Timmy the Cruel:474:10808;Malor the Zealous:476:11032;Cannon Master Willey:475:10997;Archivist Galford:477:10811;Balnazzar:478:10813;The Unforgiven:472:10516;Crimson Hammersmith:2796:11120;Ezra Grimm:2797:;Postmaster Malown:2798:11143;Skul:2799:10393;Jarien and Sothos:3760:;Baroness Anastari:479:10436;Nerub'enkan:480:10437;Maleki the Pallid:481:10438;Magistrate Barthilas:482:10435;Ramstein the Gorger:483:10439;Baron Rivendare:484:10440;Black Guard Swordsmith:2795:11121;Stonespine:2800:10809]],
    [349] = [[Noxxion:422:13282;Razorlash:423:12258;Tinkerer Gizlock:427:13601;Lord Vyletongue:424:12236;Celebras the Cursed:425:12225;Landslide:426:12203;Rotgrip:428:13596;Princess Theradras:429:12201]],
    [389] = [[Oggleflint:2732:11517;Taragaman the Hungerer:2733:11520;Jergosh the Invoker:2734:11518;Bazzalan:2735:11519]],
    [409] = [[Lucifron:663:12118;Magmadar:664:11982;Gehennas:665:12259;Garr:666:12057;Shazzrah:667:12264;Baron Geddon:668:12056;Sulfuron Harbinger:669:12098;Golemagg the Incinerator:670:11988;Majordomo Executus:671:12018;Ragnaros:672:11502]],
    [429] = [[Zevrim Thornhoof:343:11490;Hydrospawn:344:13280;Lethtendris:345:14327;Pusillin:2792:14354;Alzzin the Wildshaper:346:11492;Isalien:3759:16097;Tendris Warpwood:350:11489;Illyanna Ravenoak:347:11488;Magister Kalendris:348:11487;Immol'thar:349:11496;Prince Tortheldrin:361:11486;Lord Hel'nurath:2793:14506;Tsu'zee:2794:11467;Guard Mol'dar:362:14326;Stomper Kreeg:363:14322;Guard Fengus:364:14321;Guard Slip'kik:365:14323;Captain Kromcrush:366:14325;Cho'Rush the Observer:367:14324;King Gordok:368:11501]],
    [469] = [[Razorgore the Untamed:610:12435;Vaelastrasz the Corrupt:611:13020;Broodlord Lashlayer:612:12017;Firemaw:613:11983;Ebonroc:614:14601;Flamegor:615:11981;Chromaggus:616:14020;Nefarian:617:11583]],
    [509] = [[Kurinnaxx:718:15348;General Rajaxx:719:15341;Moam:720:15340;Buru the Gorger:721:15370;Ayamiss the Hunter:722:15369;Ossirian the Unscarred:723:15339]],
    [531] = [[The Prophet Skeram:709:15263;Silithid Royalty:710:15544;Battleguard Sartura:711:15516;Fankriss the Unyielding:712:15510;Viscidus:713:15299;Princess Huhuran:714:15509;Twin Emperors:715:15275;Ouro:716:15517;C'thun:717:15727]],
    [533] = [[Anub'Rekhan:1107:15956;Grand Widow Faerlina:1110:15953;Maexxna:1116:15952;Noth the Plaguebringer:1117:15954;Heigan the Unclean:1112:15936;Loatheb:1115:16011;Instructor Razuvious:1113:16061;Gothik the Harvester:1109:16060;The Four Horsemen:1121:;Patchwerk:1118:16028;Grobbulus:1111:15931;Gluth:1108:15932;Thaddius:1120:15928;Sapphiron:1119:15989;Kel'Thuzad:1114:15990]],
    [2959] = [[Arcane Anomaly:3298:;Fel Ancient:3299:;Mana Devourer:3300:;Mana Elemental:3301:;Unstable Sentinel:3302:;Lyn the Ignored:3310:;Atrexis the Grave Knight:3311:;Mana Wraith:3312:;Shade of the Archmage:3303:]],
    [2970] = [[Zul'Alai:3474:;Var'Taka:3475:;Captain Dreadrise:3476:;Deathless Guardians:3478:;Primeval Elemental:3511:;Min'loth the Serpent:3479:]],
    [2974] = [[Withermaw:3315:;Impaan the Imprisoner:3316:;Elder Shaman Bloodmane:3327:;Bonesnout the Unbroken:3322:;Varrox Bleakhoof:3334:;Blackmaw Behemoth:3323:;Unbound Spirit:3336:]],
    [2981] = [[Bandalar, Summit Guardian:3337:;Old Gloomlurker:3338:;Time-Lost Battalion:3339:;Sylvestris and Stormwraith:3340:;Priestess of the Eclipse:3341:;The Restoration of Ala'ro:3342:;Tracker Stillwind:3343:;Ancient of Decay:3344:;Gharalis the Abyssal:3345:;Kathris the Haunted:3346:;Council of Thorns:3347:;Nythus the Dreambound:3348:;The Wild King:3349:]],
    [2994] = [[Overseer Wrex:3403:;Tidemistress Ca'zass:3410:;Katerina the Cleaner:3418:;The Questioner:3415:;Blazeroar:3409:]],
    [2998] = [[Saltspine:3480:;Shadetooth:3481:;Highland Horror:3644:;Relic Guardian:3482:]],
    [2999] = [[Witherfang:3353:;The Abandoned:3357:;The Butcher:3355:;Lordaeron Captain:3408:;Viktor the Vile:3411:;Bjork:3412:;Rath'mael:3354:]],
    [3001] = [[Titanosaur:3498:;Ravasaur Hunters:3499:;Thunderhoof:3500:;Venomridge:3501:;Direhorn Matriarch:3507:;Cinder:3503:;King Op:3504:;Snowtalon:3597:;Bolt:3505:;Vitrix:3600:;Nanaya:3502:]],
    [3039] = [[Slavecrusher Grox:3450:;Twilight Commander Zarmok:3452:;Handler Ashka:3453:;Nar'gurk:3449:;Overseer Mugg:3451:]],
    [3052] = [[Chillhowl:3491:;Well of Sorrow:3483:;Amethrax:3484:;Khalith the Dreadspinner:3489:;Elder Tangleclaw:3486:;Torment of the Sayaad:3485:;Del'lynar Songwood:3487:;Sonya Darkhallow:3490:;Umbrinoth:3488:]],
    [3065] = [[Faldrim Anvilmar:3493:;Infurnus:3495:;Plunder:3494:;Durgen Dirgehammer:3496:]],
}

-- Reputations: name~who has things for it~map~x~y (tenths of a percent)~the next one...
D.FACTIONS = {
    "Hydraxian Waterlords~Duke Hydraxis~1447~793~737",
    "Argent Dawn~Argent Quartermaster Hasana~1420~832~682~Argent Quartermaster Lightspark~1422~428~838~Quartermaster Miranda Breechlock~1423~814~600",
    "Zandalar Tribe~Rin'wosho the Trader~1434~150~160",
    "Brood of Nozdormu~Anachronos~1446~653~500",
    "Cenarion Circle~Aendel Windspear~1451~624~500",
}

-- What keys and quests are called, until the client says it
D.NAMES = { [6893] = "Workshop Key", [7146] = "The Scarlet Key", [7761] = "Blackhand's Command", [7848] = "Attunement to the Core", [9121] = "The Dread Citadel - Naxxramas", [11000] = "Shadowforge Key", [12344] = "Seal of Ascension", [12382] = "Key to the City", [13704] = "Skeleton Key", [16309] = "Drakefire Amulet", [18249] = "Crescent Key", [277507] = "Dalaran Sewer Key" }
