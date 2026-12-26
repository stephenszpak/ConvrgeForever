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

-- [instance map] = file ID of the loading screen
D.ART = { [33] = 131869, [34] = 131870, [36] = 131833, [43] = 131882, [47] = 131865, [48] = 131823, [70] = 131876, [90] = 131841, [109] = 131872, [129] = 131864, [189] = 131852, [209] = 131885, [229] = 131825, [230] = 131824, [249] = 131863, [289] = 131868, [309] = 131886, [329] = 131871, [349] = 131850, [389] = 131862, [409] = 131851, [429] = 131835, [469] = 131827, [509] = 131818, [531] = 131819, [533] = 131854, [2959] = 7963775, [2970] = 7963741, [2974] = 7963784, [2981] = 7963778, [2994] = 7963734, [2998] = 7963777, [2999] = 7963782, [3001] = 7963783, [3039] = 7963780, [3052] = 7963774, [3065] = 7963781 }

-- NPC ID:what it looks like (creature display ID)
D.LOOKS = [[639:2029;643:7125;644:14403;645:1305;646:2026;647:7113;1663:2149;1666:825;1696:517;1716:1621;1717:3250;1763:7124;1853:11070;2748:5988;3586:556;3653:5126;3654:4088;3669:4213;3670:4214;3671:4313;3673:4215;3674:4203;3886:524;3887:3222;3914:524;3927:11179;3974:2040;3975:2041;3977:2043;3983:2044;4274:2352;4275:2353;4278:3223;4279:522;4420:4652;4421:4642;4422:2450;4424:6097;4428:4644;4542:2605;4543:11396;4829:2837;4830:1816;4831:4979;4832:4939;4854:11165;4887:5027;5709:7806;5710:6708;5719:7975;5720:6375;5721:7553;5722:9584;5775:4256;6168:6110;6229:6774;6235:6915;6243:1773;6487:5266;6906:5710;6910:5945;7023:5285;7079:5497;7206:10798;7228:6089;7267:6439;7271:6434;7272:6696;7273:7271;7275:6441;7291:6059;7354:11382;7355:7845;7356:6124;7357:8055;7358:7971;7361:6533;7795:6685;7796:6690;7800:6980;8127:7353;8443:8053;8567:7864;8580:7873;8929:8705;8983:8759;9016:12162;9017:1204;9018:8761;9019:8807;9024:8762;9025:5781;9033:8756;9035:8686;9041:9089;9056:8704;9156:8329;9196:11565;9236:9732;9237:9733;9319:9212;9499:8652;9502:8177;9537:8658;9543:8667;9568:8711;9736:9738;9816:2172;9938:12162;10096:9329;10184:8570;10220:9567;10268:9564;10363:10115;10393:2606;10429:9778;10430:10193;10432:2606;10433:10248;10435:10433;10436:10698;10437:9793;10438:10546;10439:12818;10440:10729;10502:11835;10503:11073;10504:11072;10505:11069;10507:10433;10516:10771;10558:10482;10584:11583;10596:9929;10808:571;10809:7856;10811:10544;10813:10691;10901:11492;10997:10674;11032:10458;11120:10637;11121:775;11143:10669;11261:10901;11380:11311;11382:11288;11467:11250;11486:11256;11487:14384;11488:11270;11489:14383;11490:11335;11492:14416;11496:14173;11501:11583;11502:11121;11517:11611;11518:11429;11519:2007;11520:7970;11583:11380;11622:12073;11981:6377;11982:10193;11983:6377;11988:11986;12017:14308;12018:12029;12056:12129;12057:12110;12098:13030;12118:13031;12201:12292;12203:12293;12225:12350;12236:12334;12258:12389;12259:13030;12264:13032;12435:10115;12902:12822;13020:13992;13280:5489;13282:11172;13596:13589;13601:7125;14020:14367;14321:11561;14322:11545;14323:11561;14324:11537;14325:11564;14326:11561;14327:14378;14354:7552;14506:14556;14507:15217;14509:15216;14510:15220;14515:15218;14517:15219;14601:6377;14834:15295;15083:15267;15114:15288;15263:15345;15275:15761;15299:15686;15339:15432;15340:15392;15341:15376;15348:15742;15369:15431;15370:15654;15509:15739;15510:15743;15516:15583;15517:15509;15544:15658;15727:15787;15928:16137;15931:16035;15932:16064;15936:16309;15952:15928;15953:15940;15954:16590;15956:15931;15989:16033;15990:15945;16011:16110;16028:16174;16042:14308;16059:15981;16060:16279;16061:16582;16080:15997;16097:16000;16118:16020]]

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
