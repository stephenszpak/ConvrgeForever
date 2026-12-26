-- Enchants, armor kits and the like, and what they give. Written by tools/best_enchants.py, which says where it's from:
-- change that, not this. Enchants.lua takes it apart when it's first asked.
-- spell;enchant;item class:slot types:subclasses (bit masks) it goes on;item that does it;level;reputation;stats, ! when that isn't all;name;classes
local _, CF = ...
CF.BEST_ENCHANTS = [[
7418;41;4:512:31;;;;STA:2;Enchant Bracer - Inferior Stamina
7420;41;4:1048608:31;;;;STA:2;Enchant Chest - Inferior Stamina
7426;44;4:1048608:31;;;;!;Enchant Chest - Minor Absorption
7428;924;4:512:31;;;;DEF:3;Enchant Bracer - Minor Deflect
7443;24;4:1048608:31;;;;INT:2;Enchant Chest - Minor Intellect
7454;65;4:65536:31;;;;RALL:2;Enchant Cloak - Minor Resistance
7457;66;4:512:31;;;;STA:3;Enchant Bracer - Minor Stamina
7745;805;2:0:1378;;;;WDMG:4;Enchant 2H Weapon - Minor Impact
7748;242;4:1048608:31;;;;STA:3;Enchant Chest - Lesser Stamina
7766;243;4:512:31;;;;SPI:3;Enchant Bracer - Minor Spirit
7771;783;4:65536:31;;;;armor:10;Enchant Cloak - Minor Protection
7776;246;4:1048608:31;;;;INT:3;Enchant Chest - Lesser Intellect
7779;247;4:512:31;;;;AGI:3;Enchant Bracer - Minor Agility
7782;248;4:512:31;;;;STR:3;Enchant Bracer - Minor Strength
7786;249;2:0:189939;;;;!;Enchant Weapon - Minor Beastslayer
7788;250;2:0:189939;;;;WDMG:1;Enchant Weapon - Minor Striking
7793;723;2:0:1378;;;;INT:5;Enchant 2H Weapon - Lesser Intellect
7857;254;4:1048608:31;;;;STA:4;Enchant Chest - Stamina
7859;8203;4:512:31;;;;SPI:4;Enchant Bracer - Lesser Spirit
7861;256;4:65536:31;;;;RFIRE:10;Enchant Cloak - Lesser Fire Resistance
7863;66;4:256:31;;;;STA:3;Enchant Boots - Minor Stamina
7867;247;4:256:31;;;;AGI:3;Enchant Boots - Minor Agility
13378;66;4:0:64;;;;STA:3;Enchant Shield - Minor Stamina
13380;851;2:0:1378;;;;SPI:5;Enchant 2H Weapon - Lesser Spirit
13419;247;4:65536:30;;;;AGI:3;Enchant Cloak - Minor Agility
13421;744;4:65536:0;;;;armor:20;Enchant Cloak - Lesser Protection
13464;848;4:16384:0;;;;armor:30;Enchant Shield - Lesser Protection
13485;255;4:16384:0;;;;SPI:3;Enchant Shield - Lesser Spirit
13501;254;4:512:31;;;;STA:4;Enchant Bracer - Lesser Stamina
13503;241;2:0:189939;;;;WDMG:2;Enchant Weapon - Lesser Striking
13522;804;4:65536:31;;;;RSHADOW:10;Enchant Cloak - Lesser Shadow Resistance
13529;1897;2:0:1378;;;;WDMG:5;Enchant 2H Weapon - Lesser Impact
13536;823;4:512:31;;;;STR:4;Enchant Bracer - Lesser Strength
13538;63;4:1048608:31;;;;!;Enchant Chest - Lesser Absorption
13607;843;4:1048608:31;;;;INT:4;Enchant Chest - Intellect
13612;844;4:1024:31;;;;!;Enchant Gloves - Mining
13617;845;4:1024:31;;;;!;Enchant Gloves - Herbalism
13620;846;4:1024:31;;;;!;Enchant Gloves - Fishing
13622;8734;4:512:31;;;;INT:3;Enchant Bracer - Lesser Intellect
13626;847;4:1048608:31;;;;STR:1 AGI:1 STA:1 INT:1 SPI:1;Enchant Chest - Minor Stats
13631;852;4:0:64;;;;STA:5;Enchant Shield - Lesser Stamina
13635;848;4:65536:30;;;;armor:30;Enchant Cloak - Defense
13637;8204;4:256:31;;;;AGI:4;Enchant Boots - Lesser Agility
13640;850;4:1048608:30;;;;STA:6;Enchant Chest - Greater Stamina
13642;851;4:512:30;;;;SPI:5;Enchant Bracer - Spirit
13644;254;4:256:30;;;;STA:4;Enchant Boots - Lesser Stamina
13646;925;4:512:30;;;;DEF:5;Enchant Bracer - Lesser Deflection
13648;852;4:512:30;;;;STA:5;Enchant Bracer - Stamina
13653;853;2:0:189939;;;;!;Enchant Weapon - Lesser Beastslayer
13655;854;2:0:189939;;;;!;Enchant Weapon - Lesser Elemental Slayer
13657;2463;4:65536:30;;;;RFIRE:12;Enchant Cloak - Fire Resistance
13659;851;4:0:64;;;;SPI:5;Enchant Shield - Spirit
13661;856;4:512:30;;;;STR:5;Enchant Bracer - Strength
13663;857;4:1048608:30;;;;INT:6;Enchant Chest - Greater Intellect
13687;8203;4:256:30;;;;SPI:4;Enchant Boots - Lesser Spirit
13689;863;4:0:64;;;;BLOCK:2;Enchant Shield - Lesser Block
13693;943;2:0:189939;;;;WDMG:3;Enchant Weapon - Striking
13695;8205;2:0:1378;;;;WDMG:6;Enchant 2H Weapon - Impact
13698;865;4:1024:31;;;;!;Enchant Gloves - Skinning
13700;866;4:1048608:31;;;;STR:2 AGI:2 STA:2 INT:2 SPI:2;Enchant Chest - Lesser Stats
13746;884;4:65536:30;;;;armor:60;Enchant Cloak - Greater Defense
13794;903;4:65536:30;;;;RALL:3;Enchant Cloak - Resistance
13815;1887;4:1024:31;;;;AGI:7;Enchant Gloves - Agility
13817;929;4:0:64;;;;STA:7;Enchant Shield - Stamina
13822;905;4:512:30;;;;INT:5;Enchant Bracer - Intellect
13836;852;4:256:30;;;;STA:5;Enchant Boots - Stamina
13841;906;4:1024:31;;;;!;Enchant Gloves - Advanced Mining
13846;907;4:512:30;;;;SPI:7;Enchant Bracer - Greater Spirit
13858;908;4:1048608:31;;;;STA:8;Enchant Chest - Superior Stamina
13868;909;4:1024:31;;;;!;Enchant Gloves - Advanced Herbalism
13882;849;4:65536:30;;;;AGI:3;Enchant Cloak - Lesser Agility
13887;927;4:1024:31;;;;STR:7;Enchant Gloves - Strength
13890;911;4:256:30;;;;!;Enchant Boots - Minor Speed
13898;803;2:0:189939;;;;!;Enchant Weapon - Fiery Weapon
13905;907;4:0:64;;;;SPI:7;Enchant Shield - Greater Spirit
13915;912;2:0:189939;;;;!;Enchant Weapon - Demonslaying
13917;913;4:1048608:31;;;;INT:8;Enchant Chest - Superior Intellect
13931;923;4:512:30;;;;DEF:7;Enchant Bracer - Deflection
13933;926;4:0:64;;;;RFROST:8;Enchant Shield - Frost Resistance
13935;904;4:256:30;;;;AGI:5;Enchant Boots - Agility
13937;963;2:0:1378;;;;WDMG:7;Enchant 2H Weapon - Greater Impact
13939;927;4:512:30;;;;STR:7;Enchant Bracer - Greater Strength
13941;928;4:1048608:31;;;;STR:3 AGI:3 STA:3 INT:3 SPI:3;Enchant Chest - Stats
13943;805;2:0:189939;;;;WDMG:4;Enchant Weapon - Greater Striking
13945;929;4:512:30;;;;STA:7;Enchant Bracer - Greater Stamina
13947;930;4:1024:31;;;;!;Enchant Gloves - Riding Skill
13948;931;4:1024:31;;;;HASTE:1;Enchant Gloves - Minor Haste
20008;1883;4:512:30;;;;INT:7;Enchant Bracer - Greater Intellect
20009;1884;4:512:30;;;;SPI:9;Enchant Bracer - Superior Spirit
20010;1885;4:512:30;;;;STR:9;Enchant Bracer - Superior Strength
20011;1886;4:512:30;;;;STA:9;Enchant Bracer - Superior Stamina
20012;8206;4:1024:31;;;;AGI:10;Enchant Gloves - Greater Agility
20013;8207;4:1024:31;;;;STR:10;Enchant Gloves - Greater Strength
20014;1888;4:65536:30;;;;RALL:5;Enchant Cloak - Greater Resistance
20015;1889;4:65536:30;;;;armor:70;Enchant Cloak - Superior Defense
20016;1890;4:0:64;;;;SPI:9;Enchant Shield - Superior Spirit
20017;1886;4:0:64;;;;STA:9;Enchant Shield - Greater Stamina
20020;929;4:256:30;;;;STA:7;Enchant Boots - Greater Stamina
20023;1887;4:256:30;;;;AGI:7;Enchant Boots - Greater Agility
20024;851;4:256:30;;;;SPI:5;Enchant Boots - Spirit
20025;1891;4:1048608:31;;;;STR:4 AGI:4 STA:4 INT:4 SPI:4;Enchant Chest - Greater Stats
20026;1892;4:1048608:31;;;;STA:10;Enchant Chest - Major Stamina
20028;1893;4:1048608:31;;;;INT:10;Enchant Chest - Major Intellect
20029;1894;2:0:189939;;;;!;Enchant Weapon - Icy Chill
20030;1896;2:0:1378;;;;WDMG:9;Enchant 2H Weapon - Superior Impact
20031;1897;2:0:189939;;;;WDMG:5;Enchant Weapon - Superior Striking
20032;1898;2:0:189939;;;;!;Enchant Weapon - Lifestealing
20033;1899;2:0:189939;;;;!;Enchant Weapon - Unholy Weapon
20034;1900;2:0:189939;;;;!;Enchant Weapon - Crusader
20035;1903;2:0:1378;;;;SPI:9;Enchant 2H Weapon - Major Spirit
20036;1904;2:0:1378;;;;INT:9;Enchant 2H Weapon - Major Intellect
21931;2443;2:0:196083;;;;FROST:15;Enchant Weapon - Winter's Might
22749;2504;2:0:58867;;;;DMG:30 HEAL:30;Enchant Weapon - Spell Power
22750;2505;2:0:58867;;;;HEAL:55 DMG:19;Enchant Weapon - Healing Power
23799;2563;2:0:58867;;;;STR:15;Enchant Weapon - Strength
23800;2564;2:0:58867;;;;AGI:15;Enchant Weapon - Agility
23801;2565;4:512:30;;;;MP5:4;Enchant Bracer - Mana Regeneration
23802;2566;4:512:30;;;;HEAL:24 DMG:8;Enchant Bracer - Healing Power
23803;2567;2:0:58867;;;;SPI:22;Enchant Weapon - Mighty Spirit
23804;2568;2:0:58867;;;;INT:22;Enchant Weapon - Mighty Intellect
25072;2613;4:1024:31;;;;!;Enchant Gloves - Threat
25073;2614;4:1024:31;;;;SHADOW:20;Enchant Gloves - Shadow Power
25074;2615;4:1024:31;;;;FROST:20;Enchant Gloves - Frost Power
25078;2616;4:1024:31;;;;FIRE:20;Enchant Gloves - Fire Power
25079;2617;4:1024:31;;;;HEAL:35 DMG:12;Enchant Gloves - Healing Power
25080;2564;4:1024:31;;;;AGI:15;Enchant Gloves - Superior Agility
25081;2619;4:65536:31;;;;RFIRE:15;Enchant Cloak - Greater Fire Resistance
25082;2620;4:65536:31;;;;RNATURE:15;Enchant Cloak - Greater Nature Resistance
25083;910;4:65536:31;;;;!;Enchant Cloak - Stealth
25084;2621;4:65536:31;;;;!;Enchant Cloak - Subtlety
25086;2622;4:65536:31;;;;DODGE:1;Enchant Cloak - Dodge
27837;2646;2:0:1378;;;;AGI:25;Enchant 2H Weapon - Agility
435481;7210;2:0:189939;;;;!;Enchant Weapon - Dismantle
435903;7223;4:1048608:31;;;;!;Enchant Chest - Retricutioner
463871;7603;4:0:64;;;;DMG:30 HEAL:55;Enchant Shield - Law of Nature
1213616;7645;4:1048608:31;;;;STR:4 AGI:4 STA:4 INT:4 SPI:4 RNATURE:15;Enchant Chest - Living Stats
1213622;7646;4:1024:31;;;;HOLY:20;Enchant Gloves - Holy Power
1213626;7647;4:1024:31;;;;ARCANE:20;Enchant Gloves - Arcane Power
1217189;7655;4:512:30;;;;DMG:12 HEAL:12;Enchant Bracer - Spell Power
1217203;7656;4:512:30;;;;AGI:9;Enchant Bracer - Agility
1219577;7659;4:8388608:0;;;;INT:9;Enchant Off-Hand - Superior Intellect
1219578;7660;4:8388608:0;;;;SPI:12;Enchant Off-Hand - Excellent Spirit
1219579;7661;4:8388608:0;;;;INT:6 SPI:5;Enchant Off-Hand - Wisdom
1219580;7662;2:0:1378;;;;DMG:65 HEAL:65;Enchant 2H Weapon - Spellblasting
1219581;7663;4:16384:0;;;;STA:12;Enchant Shield - Excellent Stamina
1219587;7667;4:65536:0;;;;AGI:5;Enchant Cloak - Agility
1220623;7664;4:16384:0;;;;CRIT:1;Enchant Shield - Critical Strike
1220624;7665;4:512:0;;;;DMG:16 HEAL:16;Enchant Bracer - Greater Spellpower
1231128;7940;2:0:189939;;;;!;Enchant Weapon - Grand Crusader
1231139;7941;2:0:1378;;;;!;Enchant 2H Weapon - Grand Arcanist
1231164;7942;2:0:189939;;;;!;Enchant Weapon - Grand Sorcerer
1232172;7943;2:0:189939;;;;!;Enchant 2H Weapon - Grand Inquisitor
1248458;246;4:512:30;;;;INT:3;Enchant Bracer - Minor Intellect
1248459;8208;4:512:31;;;;HEAL:8 DMG:3;Enchant Bracer - Minor Healing Power
1248460;8204;4:512:31;;;;AGI:4;Enchant Bracer - Lesser Agility
1248497;904;4:512:30;;;;AGI:5;Enchant Bracer - Agility
1248498;8209;4:512:30;;;;HEAL:16 DMG:6;Enchant Bracer - Lesser Healing Power
1248500;1887;4:512:30;;;;AGI:7;Enchant Bracer - Greater Agility
1248510;2618;2:0:1378;;;;AGI:9;Enchant 2H Weapon - Lesser Agility
1248511;2563;2:0:1378;;;;STR:15;Enchant 2H Weapon - Lesser Strength
1248528;8210;4:1024:31;;;;!;Enchant Gloves - Advanced Skinning
1248599;7656;4:512:30;;;;AGI:9;Enchant Bracer - Superior Agility
1248607;8211;2:0:1378;;;;DMG:55 HEAL:55;Enchant 2H Weapon - Mighty Spell Power
1248636;8212;2:0:1378;;;;HEAL:100 DMG:34;Enchant 2H Weapon - Mighty Healing Power
1248640;2563;4:1024:31;;;;STR:15;Enchant Gloves - Superior Strength
1248645;8213;4:1024:31;;;;NATURE:20;Enchant Gloves - Natural Power
1248661;1901;4:512:30;;;;INT:9;Enchant Bracer - Superior Intellect
1248665;8214;4:512:30;;;;DEF:9;Enchant Bracer - Superior Deflection
1248668;8215;2:0:1378;;;;STR:25;Enchant 2H Weapon - Strength
1248757;8216;2:0:189939;;;;!;Enchant Weapon - Insight
1248760;8721;2:0:189939;;;;!;Enchant Weapon - Recovery
1248805;8217;2:0:189939;;;;!;Enchant Weapon - Revelation
1249019;856;4:4:1;;;;STR:5;Enchant Necklace - Strength
1249057;8218;4:4:1;;;;DMG:6 HEAL:6;Enchant Necklace - Spell Power
1249058;8219;4:4:1;;;;HEAL:11 DMG:4;Enchant Necklace - Healing Power
1249059;904;4:4:1;;;;AGI:5;Enchant Necklace - Agility
1249060;925;4:4:1;;;;DEF:5;Enchant Necklace - Deflection
1249071;8220;4:1048608:31;;;;!;Enchant Chest - Absorption
1294054;8695;4:1024:0;;;;!;Enchant Gloves - Lotus Claw
1328948;8737;4:256:30;;;;!;Enchant Boots - Speed
2831;15;4:1050016:30;2304;;;armor:8 STA:1;Light Armor Kit;
2832;8481;4:1050016:30;2313;5;;armor:16 STA:2;Medium Armor Kit;
2833;8484;4:1050016:30;4265;20;;armor:24 STA:3;Heavy Armor Kit;
3974;30;2:0:262156;4405;5;;WDMG:1;Crude Scope;
3975;32;2:0:262156;4406;10;;WDMG:2;Standard Scope;
3976;33;2:0:262156;4407;20;;WDMG:3;Accurate Scope;
6296;36;2:0:189939;5421;;;!;Fiery Blaze Enchantment;
7220;37;2:0:173555;6041;;;!;Steel Weapon Chain;
7216;43;4:0:96;6042;;;!;Iron Shield Spike;
7218;34;2:0:354;6043;;;HASTE:3;Iron Counterweight;
9781;463;4:0:96;7967;;;!;Mithril Shield Spike;
9783;464;4:256:0;7969;;;!;Mithril Spurs;
10344;8487;4:1050016:30;8173;30;;armor:32 STA:4;Thick Armor Kit;
12459;663;2:0:262156;10546;30;;WDMG:5;Deadly Scope;
12460;664;2:0:262156;10548;40;;WDMG:7;Sniper Scope;
15340;1483;4:130:30;11622;;;MANA:150;Lesser Arcanum of Rumination;
15389;1503;4:130:30;11642;;;HEALTH:150;Lesser Arcanum of Constitution;
15391;1504;4:130:30;11643;;;armor:125;Lesser Arcanum of Tenacity;
15394;1505;4:130:30;11644;;;RFIRE:20;Lesser Arcanum of Resilience;
15397;1506;4:130:30;11645;;;STR:8;Lesser Arcanum of Voracity;
15400;1507;4:130:30;11646;;;STA:8;Lesser Arcanum of Voracity;
15402;1508;4:130:30;11647;;;AGI:8;Lesser Arcanum of Voracity;
15404;1509;4:130:30;11648;;;INT:8;Lesser Arcanum of Voracity;
15406;1510;4:130:30;11649;;;SPI:8;Lesser Arcanum of Voracity;
16623;1704;4:0:96;12645;;;!;Thorium Shield Spike;
19057;8490;4:1050016:30;15564;40;;armor:40 STA:5;Rugged Armor Kit;
22593;2483;4:8:30;18169;;;RFIRE:5;Flame Mantle of the Dawn;
22594;2484;4:8:30;18170;;;RFROST:5;Frost Mantle of the Dawn;
22598;2485;4:8:30;18171;;;RARCANE:5;Arcane Mantle of the Dawn;
22597;2486;4:8:30;18172;;;RNATURE:5;Nature Mantle of the Dawn;
22596;2487;4:8:30;18173;;;RSHADOW:5;Shadow Mantle of the Dawn;
22599;2488;4:8:30;18182;;;RALL:5;Chromatic Mantle of the Dawn;
22725;2503;4:1050016:30;18251;50;;DEF:3;Core Armor Kit;
22779;2523;2:0:262156;18283;50;;HIT:3;Biznicks 247x128 Accurascope;
22840;2543;4:130:31;18329;;;HASTE:1;Arcanum of Rapidity;
22844;2544;4:130:31;18330;;;DMG:8 HEAL:8;Arcanum of Focus;
22846;2545;4:130:31;18331;;;DODGE:1;Arcanum of Protection;
24149;2583;4:130:31;19782;60;;STA:10 BLOCKVALUE:15 DEF:7;Presence of Might;WARRIOR
24160;2584;4:130:31;19783;60;;STA:10 DEF:7 HEAL:24;Syncretist's Sigil;PALADIN
24161;2585;4:130:31;19784;60;;AP:28 DODGE:1;Death's Embrace;ROGUE
24162;2586;4:130:31;19785;60;;RAP:24 HIT:1 STA:10;Falcon's Call;HUNTER
24163;2587;4:130:31;19786;60;;DMG:13 HEAL:13 INT:15;Vodouisant's Vigilant Embrace;SHAMAN
24164;2588;4:130:31;19787;60;;DMG:18 HEAL:18 HIT:1;Presence of Sight;MAGE
24165;2589;4:130:31;19788;60;;DMG:18 HEAL:18 STA:10;Hoodoo Hex;WARLOCK
24167;2590;4:130:31;19789;60;;STA:10 MP5:4 HEAL:24;Prophetic Aura;PRIEST
24168;2591;4:130:31;19790;60;;STA:10 INT:10 HEAL:24;Animist's Caress;DRUID
24421;2605;4:8:30;20076;;;DMG:18 HEAL:18;Zandalar Signet of Mojo;
24422;2606;4:8:30;20077;;;AP:30 RAP:30;Zandalar Signet of Might;
24420;2604;4:8:30;20078;;;HEAL:33;Zandalar Signet of Serenity;
28161;2681;4:130:31;22635;55;;RNATURE:10;Savage Guard;
28163;2682;4:130:31;22636;55;;RFROST:10;Ice Guard;
28165;2683;4:130:31;22638;55;;RSHADOW:10;Shadow Guard;
29467;2721;4:8:30;23545;60;;DMG:15 HEAL:15 CRIT:1;Power of the Scourge;
29475;2715;4:8:30;23547;60;;HEAL:31 MP5:5;Resilience of the Scourge;
29483;2717;4:8:30;23548;60;;CRIT:1 AP:26 RAP:26;Might of the Scourge;
29480;2716;4:8:30;23549;60;;STA:16 armor:100;Fortitude of the Scourge;
1254742;8482;4:1050016:30;252436;15;;armor:16 DMG:2 HEAL:2;Mystic Medium Armor Kit;
1254740;8483;4:1050016:30;252437;15;;armor:16 AP:4;Forceful Medium Armor Kit;
1254750;8485;4:1050016:30;252452;30;;armor:24 DMG:4 HEAL:4;Mystic Heavy Armor Kit;
1254748;8486;4:1050016:30;252453;30;;armor:24 AP:6;Forceful Heavy Armor Kit;
1254767;8489;4:1050016:30;252462;40;;armor:32 DMG:5 HEAL:5;Mystic Thick Armor Kit;
1254768;8488;4:1050016:30;252463;40;;armor:32 AP:8;Forceful Thick Armor Kit;
1254770;8492;4:1050016:30;252487;50;;armor:40 DMG:6 HEAL:6;Mystic Rugged Armor Kit;
1254772;8491;4:1050016:30;252488;50;;armor:40 AP:10;Forceful Rugged Armor Kit;
1306907;8719;4:1050016:30;279258;60;;DEF:4 STA:10;Wild Leather Armor Kit;
1307050;8720;2:0:262156;279272;60;;CRIT:2;SAF-T Ultra Precision Scope;
]]
