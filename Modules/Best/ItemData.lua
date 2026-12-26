-- Gear of WoW Forever, written by tools/best_items.py: don't edit by hand.
-- Which items there are: the game's tables, build 1.60.1.71619 (wago.tools). Stats and effects:
-- Wowhead's Forever tooltips. Text that Items.lua takes apart a slot at a time.
--   items[slot]   ID;name;quality;item level;level needed;how it's held and type;class limits (hex)
--                 and side;u unique p soulbound n no source known;set;stats (letter and number, !n an effect);needs
--   sets          ID;name;the items;pieces=stats;...
local _, CF = ...
CF.Best.data = {
codes = { ["S"] = "STR", ["A"] = "AGI", ["T"] = "STA", ["I"] = "INT", ["P"] = "SPI", ["a"] = "AP", ["r"] = "RAP", ["f"] = "FAP", ["d"] = "DMG", ["h"] = "HEAL", ["F"] = "FIRE", ["O"] = "FROST", ["C"] = "ARCANE", ["W"] = "SHADOW", ["N"] = "NATURE", ["L"] = "HOLY", ["H"] = "HIT", ["K"] = "CRIT", ["q"] = "HASTE", ["e"] = "EXP", ["m"] = "MP5", ["p"] = "HP5", ["D"] = "DEF", ["g"] = "DODGE", ["y"] = "PARRY", ["b"] = "BLOCK", ["B"] = "BLOCKVALUE", ["i"] = "PIERCE", ["j"] = "ARP", ["w"] = "WDMG", ["R"] = "armor", ["x"] = "dps", ["s"] = "speed", ["X"] = "RFIRE", ["Y"] = "RFROST", ["Z"] = "RARCANE", ["G"] = "RSHADOW", ["J"] = "RNATURE", ["V"] = "RHOLY", ["U"] = "RALL", ["E"] = "HEALTH", ["M"] = "MANA" },
items = {
[1] = [==[
1280;Cloaked Hood;2;38;33;l;;;;A10T10R86
1624;Skullsplitter Helm;2;43;38;m;;;;A11T12R196
2245;Helm of Narv;4;59;54;m;;;;A18T32a22R309
2620;Augural Shroud;2;39;34;c;;;;T5I10d11h11R42
2623;Holy Diadem;2;41;36;c;;;;T11P11R44
2721;Holy Shroud;3;32;27;c;;;;P6d11h33R40
2955;First Mate Hat;2;40;35;c;;;;T11P10R43
3011;Feathered Headdress;2;38;33;l;;;;I11P10R86
3020;Enduring Cap;3;33;28;l;;;;I16P7R88
3075;Eye of Flame;4;55;49;c;;;;I10P10F43R70X15
3837;Golden Scale Coif;2;38;33;m;;;;S10T10R181
4041;Aurora Cowl;2;39;34;c;;;;T10I10R42
4052;Insignia Cap;2;35;30;l;;;;T7I11R83
4077;Mail Combat Headguard;2;35;30;m;;;;T9P9R173
4078;Chief Brigadier Coif;2;39;34;m;;;;A10T11R184
5608;Living Cowl;2;44;39;c;;;;T12d13h13R47
5819;Sunblaze Coif;3;33;28;m;;;;T10d8h22R185X10
6686;Tusken Helm;3;34;29;m;;p;;S13R308
6688;Whisperwind Headdress;3;34;29;l;;p;;T11P11d7h7R89
7691;Embalmed Shroud;3;35;30;c;;p;;T7P12d8h24R42
7719;Raging Berserker's Helm;3;42;37;m;;p;;S13T8K1R213
7720;Whitemane's Chapeau;3;44;39;c;;p;;T9I10P12d7h20R52!139
7915;Barbaric Iron Helm;2;35;30;m;;;;S9A9R173
7934;Heavy Mithril Helm;2;47;42;p;;;;T15R469
8176;Nightscape Headband;2;41;36;l;;;;A12T11R91
8191;Turtle Scale Helm;2;46;41;m;;;;T10I10d10h10R206
8201;Big Voodoo Mask;2;44;39;l;;;;I14d9h9R97
8279;Valorous Helm;2;48;43;p;;;;A14T13R376
8317;Alabaster Plate Helmet;2;54;49;p;;;;T16P15R419
8345;Wolfshead Helm;3;45;40;l;400;;;P10R109!159
8348;Helm of Fire;3;50;45;l;;;;A17T10R118X5!161
9375;Expert Goldminer's Helmet;3;40;35;l;;;;A7T8e1.1R99!165
9394;Horned Viking Helmet;3;42;40;p;;p;;A10T15R303!171
9420;Adventurer's Pith Helmet;3;37;32;l;;;;A9T14P7R94
9429;Miner's Hat of the Deep;3;44;39;c;;;;T7I17d12h12R92
9431;Papal Fez;3;43;38;c;;;;I17P9d8h22R51
9470;Bad Mojo Mask;3;49;44;c;;p;;I21W20R57
9479;Embrace of the Lycan;3;49;44;l;;p;;S8T16P5a32R117
9492;Electromagnetic Gigaflux Reactivator;3;36;31;c;;p;;I8P9d8h8R43!196
9534;Engineer's Guild Headpiece;3;49;;l;;p;;P22d10h29R117
10008;White Bandit Mask;2;43;38;c;;;;S11A11R46
10025;Shadoweave Mask;2;49;44;c;;;;I10W24R52
10030;Admiral's Hat;2;48;43;c;;;;R51!202
10033;Red Mageweave Headband;2;48;43;c;;;;I20d19h19R51
10041;Dreamweave Circlet;3;50;45;c;;;;I10P12d21h21R58
10372;Imbued Plate Helmet;2;59;54;p;;;;A17T17R456
10501;Catseye Ultra Goggles;2;44;;c;;;;R47!205;Engineering (220)
10506;Deepdive Helmet;2;46;;c;;;;T4R49!206;Engineering (230)
10542;Goblin Mining Helmet;2;41;;m;;p;;T15R190!207;Engineering (205)
10543;Goblin Construction Helmet;2;41;;c;;p;;R44X15!208;Engineering (205)
10574;Corpseshroud;3;40;35;c;;;;A5I19d7h7R47
10588;Goblin Rocket Helmet;2;47;;c;;;;T15R50!212;Engineering (235)
10630;Soulcatcher Halo;3;51;46;c;;;;I25d6h18R59G5
10726;Gnomish Mind Control Cap;2;47;;c;;;;P14R50!225;Engineering (215)
10749;Avenguard Helm;3;54;;p;;p;;A9T25P10R461
10751;Gemburst Circlet;3;54;;c;;p;;T9I17P18d4h13R63
10763;Icemetal Barbute;3;43;40;p;;p;;S14T7I10R341Y10
10833;Horns of Eranikus;3;56;51;m;;p;;I27P10d4h11R271
11124;Helm of Exile;3;55;;m;;p;;A11I18P17R266
11729;Savage Gladiator Helm;3;57;52;m;;p;1;S8A12T26R275
11735;Ragefury Eyepatch;3;57;52;l;;p;;S6T10K2R132
11746;Golem Skull Helm;3;56;51;p;;p;;S18T18D8R477
11808;Circle of Flame;4;59;54;c;;p;;T20R74X15!256
11839;Chief Architect's Monocle;3;55;50;c;;p;;T10I24P3H1R64
11925;Ghostshroud;3;57;52;l;;p;;S10A19T18R132G5
12018;Conservator Helm;3;54;;m;;p;;T22P20R262
12185;Bloodsail Admiral's Hat;3;60;;;;p;;!274
12549;Braincage;3;52;47;m;;;;T5I20P9H1R253
12587;Eye of Rend;3;63;58;l;;p;;S15T17H0.5K1.5R143
12604;Starfire Tiara;3;60;55;c;;p;;I10P10C37R69X10
12620;Enchanted Thorium Helm;3;62;57;p;;;;S12T25D9R526
12633;Whitesoul Helm;3;60;55;p;;;;I15P15d12h35R629
12636;Helm of the Great Chief;3;61;56;m;;;;P12d15h30R292
12640;Lionheart Helm;4;61;56;p;;;;S18H2K2R565
12752;Cap of the Scarlet Savant;4;62;;c;5d0;p;;T21I20K2R78
13073;Mugthol's Helm;3;52;47;p;;;;S10T17P17R445
13102;Cassandra's Grace;3;47;42;c;;;;T7P9d15h44R55
13112;Winged Helm;3;48;43;l;;;;I23P10R115
13113;Feathermoon Headdress;3;63;58;l;;;;T13I20P21R143
13127;Frostreaver Crown;3;32;27;m;;;;S4T15P4R182
13128;High Bergg Helm;3;47;42;m;;;;T10I15P15R231
13359;Crown of Tyranny;3;63;58;m;;p;;T25a40K1R301
13390;The Postmaster's Band;3;61;56;c;;p;81;T10I25P10d15h15R70
13404;Mask of the Unforgiven;3;57;52;l;;p;;T13H2K1D6R132
13986;Crown of Caer Darrow;3;63;;c;;p;;T8I15P20d5h15R73Y15
14140;Mooncloth Circlet;3;62;57;c;;;;T13P15d17h51R71
14401;Resilient Cap;2;33;28;c;;;;A2I11P4R37
14410;Stonecloth Circlet;2;38;33;c;;;;S3I10R41
14436;Windchaser Coronet;2;46;41;c;;;;A4I15P7R49
14539;Bone Ring Helm;3;62;57;l;;p;;S6A5T30I6D4R141
14591;Hawkeye's Helm;2;40;35;l;;;;S4A11T8R90
14658;Scorpashi Skullcap;2;49;44;l;;;;S3A14T13R106
14765;Enduring Circlet;2;38;33;m;;;;S6A3T12R181
14774;Ravager's Crown;2;43;38;m;;;;S7T15R196
14795;Protector Helm;2;53;48;m;;;;T20P7R234
14843;Tyrant's Helm;2;46;41;p;;;;S5A4T16R362
14849;Sunscale Helmet;2;53;48;p;;;;S16A6T12R411
15094;Runic Leather Headband;2;58;53;l;;;;I20d12h12R122
16416;Lieutenant Commander's Crown;3;63;58;c;80;pu;;T16I16P16K1R73
16418;Lieutenant Commander's Leather Veil;3;63;58;l;8;pun;;T26a12H1g1R143
16424;Lieutenant Commander's Dragonhide Shroud;3;63;58;l;400;pun;;S11A11T16I11P9a16d13h13R143
16428;Lieutenant Commander's Chain Helmet;3;63;58;m;4;pun;;A15T24I10a12R301
16429;Lieutenant Commander's Plate Helm;3;63;58;p;1;pun;;S9A8T31R534
16434;Lieutenant Commander's Lamellar Headguard;3;63;58;p;2;pun;;S9A8T31R534
16441;Field Marshal's Coronet;4;74;60;c;80;pu;;T28I17P6d33h33K1R162
16451;Field Marshal's Dragonhide Helmet;4;74;60;l;400;pu;;S20A19T19I15P7d18h18K1R209
16455;Field Marshal's Leather Mask;4;74;60;l;8;pu;;A27T31H1K1R229
16465;Field Marshal's Chain Helm;4;74;60;m;4;pu;;A34T28I12K1R432
16474;Field Marshal's Lamellar Faceguard;4;74;60;p;2;pu;;S21T21I20d25h25K1m5R679
16478;Field Marshal's Plate Helm;4;74;60;p;1;pu;;S28T34K1R719
16489;Champion's Silk Hood;3;63;58;c;80;pun;341;T16I16P16K1R73
16503;Champion's Dragonhide Helm;3;63;58;l;400;pun;;S11A11T16I11P9a16d13h13R143
16506;Champion's Leather Headguard;3;63;58;l;8;pun;347;T26a12H1g1R143
16514;Champion's Plate Headguard;3;63;58;p;1;pun;;S9A8T31R534
16521;Champion's Mail Helm;3;63;58;m;40;pun;;S8T25I9K1R301
16533;Warlord's Silk Cowl;4;74;60;c;80;pu;;T28I17P6d33h33K1R162
16542;Warlord's Plate Headpiece;4;74;60;p;1;pu;;S28T34K1R719
16550;Warlord's Dragonhide Helmet;4;74;60;l;400;pu;;S20A19T19I15P7d18h18K1R209
16561;Warlord's Leather Helm;4;74;60;l;8;pu;;A27T31H1K1R229
16566;Warlord's Chain Helmet;4;74;60;m;4;pu;;A34T28I12K1R432
16578;Warlord's Mail Helm;4;74;60;m;40;pu;;S11T35I19d9h9K1R382
16667;Coif of Elements;3;62;57;m;;p;187;S7T13I23P12d12h12R297
16677;Beaststalker's Cap;3;62;57;m;;p;186;A20T20I13P6R297
16686;Magister's Crown;3;62;57;c;;p;181;T10I30d11h11R71
16693;Devout Crown;3;62;57;c;;p;182;T13I24P15d7h20R71
16698;Dreadmist Mask;3;62;57;c;;p;183;T15I23P12d14h14R71
16707;Shadowcraft Cap;3;62;57;l;;p;184;S6A20T20P13R141
16720;Wildheart Cowl;3;62;57;l;;p;185;S6T10I20P20d5h15R141
16727;Lightforge Helm;3;62;57;p;;p;188;S14A7T20I13m4R526
16731;Helm of Valor;3;62;57;p;;p;189;S15A9T27p8R526
16983;Molten Helm;4;60;55;l;;;;T16g1R150X29
17566;Lieutenant Commander's Headguard;3;63;58;c;100;pun;;T20I20d16h16R73
17570;Champion's Dreadweave Hood;3;63;58;c;100;pun;;T20I20d16h16R73
17578;Field Marshal's Coronal;4;74;60;c;100;pu;;T30I24d32h32R132
17591;Warlord's Dreadweave Hood;4;74;60;c;100;pu;;T30I24d32h32R132
17598;Lieutenant Commander's Diadem;3;63;58;c;10;pun;;T20I20d16h16R73
17602;Field Marshal's Headdress;4;74;60;c;10;pu;;T30I28d33h33m4R162
17610;Champion's Satin Cowl;3;63;58;c;10;pun;342;T20I20d16h16R73
17623;Warlord's Satin Cowl;4;74;60;c;10;pu;;T30I28d33h33m4R162
17715;Eye of Theradras;3;54;49;c;;p;;T10I19P10K1R63
17734;Helm of the Mountain;3;53;48;p;;p;;T3D7R683J10
17740;Soothsayer's Headdress;3;52;47;l;;p;;T7I15P8d23h23R122
17767;Bloomsprout Headpiece;3;51;46;m;;p;;T15a36R249J10
18308;Clever Hat;3;58;53;l;;p;;T6I15m2R134!439
18313;Helm of Awareness;3;58;53;p;;p;;T17g2R493!104
18325;Felhide Cap;3;58;53;l;;p;;A21T14R134X10Z8G9
18421;Backwood Helm;3;63;;m;;p;;A19T13I10P10K1R301
18490;Insightful Hood;3;61;56;l;;p;;T12I15P9d8h24K1R139
18526;Crown of the Ogre King;3;63;58;c;;p;;T12I16P11K1i4R73
18698;Tattered Leather Hood;3;56;51;l;;;;A10T25H1R130
18718;Grand Crusader's Helm;3;63;58;p;;p;;S16T16P10L17R534G10
18727;Crimson Felt Hat;3;59;54;c;;p;;T8I10P10d30h30R68
18807;Helm of Latent Power;3;62;;m;;pn;;T12I14P12d14h14K1R297
19148;Dark Iron Helm;4;66;60;p;;;;T20R758X35
19972;Lucky Fishing Hat;2;40;;c;;p;;T15R43!544;Fishing (1)
19984;Ebon Mask;3;52;;l;;p;;T14a36K1R122
19986;Pirate's Eye Patch;3;52;;l;;pn;;A12T20R122!252
19998;Bloodvine Lens;3;65;60;l;;;;T12K2R147!391;Engineering (300)
19999;Bloodvine Goggles;3;65;60;c;;;;H2K1m9R75;Engineering (300)
20134;Skyfury Helm;4;62;;m;;p;;S18T18I12P12K1.5R324
20521;Fury Visor;3;52;;p;;p;;S18P9H1K1R445
20551;Darkrune Helm;3;63;58;p;;;;T13K1R534G25
21329;Conqueror's Crown;4;81;60;p;1;p;496;S29A18T34D6R739
21337;Doomcaller's Circlet;4;81;60;c;100;p;499;T27I24P6d33h33H1K1R100
21347;Enigma Circlet;4;81;60;c;80;p;503;T24I24P12d33h33H1K1R100
21348;Tiara of the Oracle;4;81;60;c;10;p;507;T22I22P16d28h28H1m7R150
21353;Genesis Helm;4;81;60;l;400;p;493;S15A12T22I22P12d27h27K1R192
21360;Deathdealer's Helm;4;81;60;l;8;p;497;S25A29T27H1K1R192
21366;Striker's Diadem;4;81;60;m;4;p;509;A29T26I18P10d12h12K1R416
21372;Stormcaller's Diadem;4;81;60;m;40;p;501;S12A8T22I22P12d32h32K1R416
21387;Avenger's Crown;4;81;60;p;2;p;505;S20A12T22I22P12d23h23K1R739
21517;Gnomish Turban of Psychic Might;4;75;60;c;;p;;T17I31m9R93!572
21614;Wormhide Protector;4;81;60;l;;pn;;S18A24T26R192J30
21615;Don Rigoberto's Lost Hat;4;81;60;c;;p;;T18I24d21h64m11R100
21669;Creeping Vine Helm;4;76;60;l;;p;;T26I23P17h59R183
21693;Guise of the Devourer;4;75;60;l;;p;;S17A19T36g1R250
21999;Helm of Heroism;4;60;;p;;p;511;S18T32K1R556
22005;Darkmantle Cap;4;60;;l;;p;512;S13A26T18K1R150
22013;Beastmaster's Cap;4;60;;m;;p;515;A22T21I12H1R314!583
22065;Sorcerer's Crown;4;60;;c;;p;517;T16I25P14d11h11K1R75
22074;Deathmist Mask;4;60;;c;;p;518;T24I24d16h16H1R75
22080;Virtuous Crown;4;60;;c;;p;514;T16I17P16d11h11K1m6R75
22091;Soulforge Helm;4;60;;p;;p;516;S16T17I17P12d14h14K1R556
22097;Coif of The Five Thunders;4;60;;m;;p;519;T22I21P12d14h14K1R314
22109;Feralheart Cowl;4;60;;l;;p;513;S14A9T17I17P16d16h16R150
22223;Foreman's Head Protector;3;55;50;p;;p;;S15T14I11d14h14R469
22267;Spellweaver's Turban;3;63;60;c;;p;;P13d33h33H1R73
22273;Moonshadow Hood;3;52;;l;;pn;;I15d18h18K1R122
22302;Ironweave Cowl;3;63;58;c;190;p;520;T24I15d11h11R203
22407;Helm of the New Moon;3;61;56;l;;p;;T14I14P12d23h23R139
22411;Helm of the Executioner;3;63;58;p;;p;;S15T23H1.5R534
22418;Dreadnaught Helmet;4;88;60;p;;p;523;S21T45D14g1R800
22428;Redemption Headpiece;4;88;60;p;;p;528;T28I26h64K1m8R800
22438;Cryptstalker Headpiece;4;88;60;m;;p;530;A31T30I12K2m3R449
22466;Earthshatter Headpiece;4;88;60;m;;p;527;T26I30h68m8R449
22478;Bonescythe Helmet;4;88;60;l;8;p;524;S18A30T29H1K2R205
22490;Dreamwalker Headpiece;4;88;60;l;;p;521;T25I31P20h66R205
22498;Frostfire Circlet;4;88;60;c;;p;526;T22I23d35h35H1K2R108
22506;Plagueheart Circlet;4;88;60;c;;p;529;T28I25d33h33H1K2R108
22514;Circlet of Faith;4;88;60;c;;p;525;T22I22P22h75m5R108
22689;Sanctified Leather Helm;3;66;;l;;p;;T14I19P12d13h40R149
22757;Sylvan Crown;3;70;60;c;;;;T10d18h18R80J30
22759;Bramblewood Helm;3;70;60;l;;;;T20R156J30
23019;Icebane Helmet;4;83;60;p;;p;;S12T24D8R757Y44
23020;Polar Helmet;4;83;60;l;;p;;A18T24R196Y44
23032;Glacial Headdress;4;83;60;c;;p;;T20I21d18h18R102Y40
23033;Icy Scale Coif;4;83;60;m;;p;;A18T24R425Y44
23244;Champion's Plate Helm;3;71;60;p;1;pu;537;S21T24H1K1R598
23251;Champion's Chain Helm;3;71;60;m;4;pu;543;A18T14I9K2R337
23253;Champion's Dragonhide Headguard;3;71;60;l;400;pu;;S16A12T16I16P8d18h18R198
23255;Champion's Dreadweave Cowl;3;71;60;c;100;pu;541;T21I18d21h21K1R81
23257;Champion's Leather Helm;3;71;60;l;8;pu;;T23a36H1K1R238
23259;Champion's Mail Headguard;3;71;60;m;40;pu;538;S6T24I16K1R337
23261;Champion's Satin Hood;3;71;60;c;10;pu;540;T20I18d21h21m6R131
23263;Champion's Silk Cowl;3;71;60;c;80;pu;542;T19I18P6d21h21K1R141
23276;Lieutenant Commander's Lamellar Headguard;3;71;60;p;2;pu;544;S18T19I12d26h26R598
23306;Lieutenant Commander's Chain Helm;3;71;60;m;4;pu;550;A18T14I9K2R337
23308;Lieutenant Commander's Dragonhide Headguard;3;71;60;l;400;pu;;S16A12T16I16P8d18h18R198
23310;Lieutenant Commander's Dreadweave Cowl;3;71;60;c;100;pu;547;T21I18d21h21K1R81
23312;Lieutenant Commander's Leather Helm;3;71;60;l;8;pu;548;T23a36H1K1R238
23314;Lieutenant Commander's Plate Helm;3;71;60;p;1;pu;545;S21T24H1K1R598
23316;Lieutenant Commander's Satin Hood;3;71;60;c;10;pu;;T20I18d21h21m6R131
23318;Lieutenant Commander's Silk Cowl;3;71;60;c;80;pu;;T19I18P6d21h21K1R141
246062;Inquisition Faceguard;4;98;60;p;2;p;1963;T19I51K2q2e1R886
250498;Veteran's Chain Helm;3;30;25;m;;p;;S12T11R177
250499;Guard's Chain Helm;3;30;25;m;;p;;A12T11R177
250500;Protector's Chain Helm;3;30;25;m;;p;;T11D7R177
250501;Acolyte's Chain Helm;3;30;25;m;;p;;T11d8h25R177
250502;Crusader's Chain Helm;3;30;25;m;;p;;S11d14h14R177
250528;Veteran's Silvered Chain Helm;3;25;20;m;;p;;S10T9R163
250529;Guard's Silvered Chain Helm;3;25;20;m;;p;;A10T9R163
250530;Protector's Silvered Chain Helm;3;25;20;m;;p;;T9D7R163
250531;Acolyte's Silvered Chain Helm;3;25;20;m;;p;;T9d7h21R163
250532;Crusader's Silvered Chain Helm;3;25;20;m;;p;;T9d11h11R163
250537;Hard Gold Coif;2;40;35;m;;;;S14d7h7R187
250543;Shining Mithril Helm;2;48;43;p;;;;S14d15h15R376
250597;Enriched Thorium Helm;3;63;58;p;;p;;T21d23h23D8R534
250599;Stalwart Helm;4;61;56;p;;;;S12d38h38H2R565
252447;Defender's Leather Hood;3;25;20;l;;p;;S8T10R76
252448;Totemic Leather Hood;3;25;20;l;;p;;T10d9h9R76
252455;Defender's Leather Helm;3;30;25;l;;p;;S12T13R84
252456;Totemic Leather Helm;3;30;25;l;;p;;T13d12h12R84
252485;Warbear Helm;4;61;56;l;;;;S18A14T33R152
252504;Brawler's Leather Hood;3;25;20;l;;p;;A8T10R76
252505;Trapper's Leather Hood;3;25;20;l;;p;;T10I8R76
252506;Stormrider's Leather Hood;3;25;20;l;;p;;T10P9R76
252507;Wisdom's Leather Hood;3;25;20;l;;p;;T10d6h17R76
252512;Brawler's Leather Helm;3;30;25;l;;p;;A10T13R84
252513;Trapper's Leather Helm;3;30;25;l;;p;;T13I10R84
252514;Stormrider's Leather Helm;3;30;25;l;;p;;T13P10R84
252515;Wisdom's Leather Helm;3;30;25;l;;p;;T13d7h21R84
252555;Tooled Leather Crown;2;58;53;l;;;;I12P15d14h14R122
252561;Living Crown;4;61;56;l;;;;I18P14d25h73R152
252581;Charged Scorpid Helm;2;53;48;m;;;;I16P10d12h12R234
252597;Supple Scorpid Helm;2;57;52;m;;;;S11T13d17h17R250
252604;Blue Dragonscale Helm;4;61;56;m;;;;I18d25h25H1R319
252605;Black Dragonscale Helm;4;61;56;m;;;;A21I38K1R319
253949;Pristine Circlet;3;25;20;c;;p;;T10d6h18R35
253951;Silky Circlet;3;25;20;c;;p;;T10O11R35
253953;Flame Circlet;3;25;20;c;;p;;T10F11R35
253955;Shadow Circlet;3;25;20;c;;p;;T10W11R35
253957;Pearly Circlet;3;25;20;c;;p;;T10C11R35
253959;Shining Circlet;3;25;20;c;;p;;T10L11R35
253975;Filigreed Pristine Circlet;3;30;25;c;;p;;T12d8h22R38
253977;Filigreed Silky Circlet;3;30;25;c;;p;;T12O14R38
253979;Filigreed Flame Circlet;3;30;25;c;;p;;T12F14R38
253981;Filigreed Shadow Circlet;3;30;25;c;;p;;T12W14R38
253983;Filigreed Pearly Circlet;3;30;25;c;;p;;T12C14R38
253985;Filigreed Shining Circlet;3;30;25;c;;p;;T12L14R38
259846;Wide-Brimmed Fishing Hat;2;48;;c;;p;;T13P13R51!648;Fishing (1)
260212;Bad Hat;3;56;;c;;p;;I17P17d12h37R65
270099;Magister Cowl;3;49;;c;;p;;d18h18m8R57
270117;Shapeshifter's Helm;3;54;;l;;p;;A18T12I12D7R126
271812;Discarded Circlet;3;43;1;c;;p;;T16I11P10R51
272457;Premier Magus Hood;3;60;55;c;80;p;546;T25I12d11h11K0.5R69
272471;Premier Dragonhide Helm;3;60;55;l;400;p;382;S14A7T26R167
272474;Premier Shadowhide Headguard;3;60;55;l;8;p;522;T25a14K1g0.5R137
272480;Premier Mortarplate Headguard;3;60;55;p;1;p;281;S16T25K0.5R509
272486;Premier Mail Helm;3;60;55;m;40;p;2094;T25I10d14h14K0.5R288
272491;Premier Chain Headguard;3;60;55;m;4;p;361;A10T19I7a12R288
272498;Premier Warlord's Magus Cowl;4;68;60;c;80;p;387;T38I15d14h14K1R85
272507;Premier Warlord's Mortarplate Headpiece;4;68;60;p;1;p;383;S18T35K1R697
272515;Premier Warlord's Dragonhide Helmet;4;68;60;l;400;p;398;S19A9T38R218
272526;Premier Warlord's Shadowhide Helm;4;68;60;l;8;p;393;T38a16K1g1R167
272531;Premier Warlord's Chain Helmet;4;68;60;m;4;p;396;A18T35I12a25R353
272543;Premier Warlord's Linked Helm;4;68;60;m;40;p;386;S16T35I11K1R353
272559;Premier Warlord's Felweave Hood;4;68;60;c;100;p;391;T35I20d16h16R126
272562;Premier Satin Cowl;3;60;55;c;10;p;549;T25I15d11h11R69
272575;Premier Warlord's Satin Cowl;4;68;60;c;10;p;390;T35I17d19h19K0.5R85
272641;Premier Kodohide Headguard;3;60;55;l;400;p;539;T26I9P6d8h24R137
272643;Premier Felweave Cowl;3;60;55;c;100;p;345;T26I13d11h11R69
272647;Premier Linked Headguard;3;60;55;m;40;p;301;S12T25I10K0.5R288
272649;Premier Silken Hood;3;60;55;c;10;p;2072;T25I10P10d7h20R69
272669;Premier Lunarhide Headguard;3;60;55;l;400;p;2081;T26I14d9h9R137
272671;Premier Dreadweave Cowl;3;60;55;c;100;p;346;T26I13d11h11R69
272677;Premier Mooncloth Hood;3;60;55;c;10;p;2075;T25I10P10d7h20R69
272725;Premier Silk Crown;3;60;55;c;80;p;343;T25I12d11h11K0.5R69
272727;Premier Leather Veil;3;60;55;l;8;p;348;T25a14K1g0.5R137
272733;Premier Beasthide Shroud;3;60;55;l;400;p;381;S14A7T26R167
272737;Premier Chainmail Helmet;3;60;55;m;4;p;362;A10T19I7a12R288
272738;Premier Plate Helm;3;60;55;p;1;p;282;S16T25K0.5R509
272743;Premier Chevalier Headguard;3;60;55;p;2;p;2086;S11T25I7d7h7K0.5R509
272750;Premier Field Marshal's Silk Coronet;4;68;60;c;80;p;388;T38I15d14h14K1R85
272760;Premier Field Marshal's Beasthide Helmet;4;68;60;l;400;p;397;S18A9T38R218
272764;Premier Field Marshal's Leather Mask;4;68;60;l;8;p;394;T38a16K1g1R167
272774;Premier Field Marshal's Chainmail Helm;4;68;60;m;4;p;395;A18T35I12a25R353
272783;Premier Field Marshal's Chevalier Faceguard;4;68;60;p;2;p;2087;S12T35I8d14h14K1R626
272787;Premier Field Marshal's Plate Helm;4;68;60;p;1;p;384;S18T35K1R697
272802;Premier Field Marshal's Dreadweave Coronal;4;68;60;c;100;p;392;T35I20d16h16R126
272814;Premier Voidcloth Diadem;3;60;55;c;10;p;344;T25I15d11h11R69
272818;Premier Field Marshal's Voidcloth Headdress;4;68;60;c;10;p;389;T35I17d19h19K0.5R85
272854;Premier Luminous Headguard;3;60;55;p;2;p;401;T25I9d8h24m4R509
273332;Premier Field Marshal's Luminous Faceguard;4;68;60;p;2;p;402;T35I15d10h30m5R626
273341;Premier Warlord's Mail Helm;4;68;60;m;40;p;2095;T35I14d16h16K1R353
273349;Premier Warlord's Ringmail Helm;4;68;60;m;40;p;2091;T38I11P10d11h34R353
273356;Premier Ringmail Helm;3;60;55;m;40;p;2090;T26I8P8d7h22R288
273374;Premier Dreamhide Headguard;3;60;55;l;400;p;551;T26I9P6d8h24R137
273386;Premier Wyrmhide Headguard;3;60;55;l;400;p;2080;T26I14d9h9R137
273394;Premier Field Marshal's Lunarhide Helmet;4;68;60;l;400;p;2078;T38I18d13h13R167
273402;Premier Field Marshal's Dreamhide Helmet;4;68;60;l;400;p;2077;T35I14P13d11h34R167
273406;Premier Warlord's Wyrmhide Helmet;4;68;60;l;400;p;2079;T38I18d13h13R167
273414;Premier Warlord's Kodohide Helmet;4;68;60;l;400;p;2076;T35I14P13d11h34R167
273421;Premier Field Marshal's Mooncloth Headdress;4;68;60;c;10;p;2074;T35I14P13d11h34R85
273434;Premier Warlord's Silken Cowl;4;68;60;c;10;p;2073;T35I14P13d11h34R85
273645;Blindwatcher's Sight;3;26;21;c;;p;;R35!711
274155;Geomancer Headdress;3;30;25;l;;p;;P14d4h13R84
274178;Premier Scalemail Helm;3;60;55;m;40;p;2096;T25I10d14h14K0.5R288
274188;Premier Field Marshal's Flatmail Helm;4;68;60;m;40;p;2089;S16T35I11K1R353
274196;Premier Flatmail Headguard;3;60;55;m;40;p;2088;S12T25I10K0.5R288
274203;Premier Field Marshal's Scalemail Helm;4;68;60;m;40;p;2097;T35I14d16h16K1R353
274211;Premier Field Marshal's Linkmail Helm;4;68;60;m;40;p;2093;T38I11P10d11h34R353
274218;Premier Linkmail Helm;3;60;55;m;40;p;2092;T26I8P8d7h22R288
274231;Premier Scaled Headguard;3;60;55;p;2;p;2084;S11T25I7d7h7K0.5R509
274239;Premier Warlord's Scaled Faceguard;4;68;60;p;2;p;2085;S12T35I8d14h14K1R626
274246;Premier Lamellar Headguard;3;60;55;p;2;p;2082;T25I9d8h24m4R509
274253;Premier Warlord's Lamellar Faceguard;4;68;60;p;2;p;2083;T35I15d10h30m5R626
274291;Polished Skullcap;3;36;31;m;;p;;S7T8R193G14
274609;Serpentbane Crown;3;42;37;m;;p;;T16R213J8!735
274644;Undying Headdress;3;48;43;m;;p;;T17I8a26p8R235
275002;War Handler's Gaze;3;45;40;l;;p;;A11T17I10R109
275006;Krol'dok Warplate Helmet;3;46;41;p;;p;2135;S19T10P10R398
275010;Strongly Scented Hood;3;47;42;c;;p;;P21d15h15R55
275028;Twilight Mine Light;2;45;;c;;p;;T12d13h13R48!187
276071;The Black Helm;3;59;54;p;;p;;S13T25D8R501
276434;Black Guard Skullcap;3;60;55;m;;p;;T19P18d10h31R288
276877;Brewmancer Nightcap;3;55;50;c;;p;;T12I8W29R64!391
277042;Cloudy Gustwoven Hood;2;35;30;l;;;;S9T9R83
277046;Cloudy Stormsewn Cowl;2;35;30;c;;;;T9I9R38
277050;Azure Gustwoven Hood;2;35;30;l;;;;S9T9R83
277054;Azure Stormsewn Cowl;2;35;30;c;;;;T9I9R38
278206;Dreamcaller's Visage;4;65;60;m;;p;;T27I13d13h40m8R338
278237;Mask of Festering Madness;4;65;60;l;;p;;A27T17a22H1.2R160G5!795
278247;Hood of Twisted Renewal;4;65;60;c;;p;;I22P16d10h29K2R81
278258;Greathelm of the Colossus;4;68;60;p;;p;;S33T23H1R626!801
278273;Roostkeeper's Visage;4;70;60;l;;p;;S22T32e0.9D11R171J10
278280;Tempestwing Circlet;4;70;60;c;;p;;T15I28P9d20h20K1.5R87
278302;Crown of the Crescent Hunt;4;65;60;m;;p;;A32T20I14H1.3R338
278313;Cowl of Winter's Grace;4;68;60;l;;p;;T23I21d12h35K1R167Y10
278315;Helm of the Unbreakable;4;68;60;p;;p;;S18T29e1.5D8R626Y10
278318;Headdress of Enduring Faith;4;68;60;c;;p;;T15I22P30d10h31R85
278417;Helm of the Murkwatch;4;65;60;m;;p;;T23I17P10d23h23H1.2R338
278432;Helm of the Empty Vessel;4;68;60;p;;p;;S20T22I18d14h14e1.2R626
278450;Phantomspeaker Mask;4;70;60;m;;p;;T19I24P15d12h35K1R362!790
278451;Crown of Vigilance;4;70;60;p;;p;;T20I30d13h40K1R643
278457;Starsong Circlet;4;70;60;l;;p;;T21I13d29h29H1.8i5R171
278488;Thaloruun, Crown of the Wild King;4;75;60;l;;p;;S28A20T15K1.5e1R180
278524;Moon Guard Warhelm;4;65;60;m;;p;;T20a58K0.5R338!832
278615;Crown of the Hollow Queen;4;65;60;c;;p;;T19I18d29h29H1i3R81
278914;Crystalheart Skullcap;4;65;60;m;;p;;I24P23d18h55R338
278929;Moonmist Mask;4;68;60;l;;p;;T14I28P19d10h29R167!851
278936;Mask of the Dreadmother;4;68;60;l;;p;;S19A14T28D10R167!420
278940;Circlet of Preserved Moments;4;70;60;c;;p;;I26d29h86R87
278960;Crown of the Blackmaw;4;65;60;p;;p;;S21T23K1R599!858
278972;Hood of Fractured Halls;4;72;60;l;;p;;S22A20T17I11H1.7R175
279253;Outlaw's Collar;4;65;60;l;;;;A21T31K1.5R160
279484;Shawl of the Seventh Vision;4;65;60;c;;p;;T26P15W37H1R81
279490;Vanguard Greathelm;4;70;60;p;;p;;T33I10d30h30D7R643
279515;Howling Peak Helm;4;65;60;m;;p;;A27T19I21R338Y10
279931;Lost Researcher's Hood;3;62;;c;;p;;T16I19d10h29R71J11
279932;Slime-Resistant Shroud;3;62;;c;;p;;T16I19d10h29R71J11
280019;Dinofrill Casque;3;63;58;m;;p;;A17T24K1R301
280058;Impish Chain Hood;3;59;54;m;;p;;T19P16a34R284
280072;Cowl of Dark Ambition;3;61;56;c;;p;;T18I16d21R70
280076;Horns of Varrox;3;62;57;l;;p;;T18a48R141G12
280310;Floppy Goggles;2;45;40;c;;p;;R48!707;Engineering (200)
280311;Bent Goggles;2;45;40;l;;p;;R99!707;Engineering (200)
280312;Stuckbutton Goggles;2;45;40;m;;p;;R202!707;Engineering (200)
280313;Dented Goggles;2;45;40;p;;p;;R355!707;Engineering (200)
280455;Manaflare Crown;4;70;60;c;80;p;2098;T19I22d28h28K1.1R87J10
280877;Grimstitch Mask;4;70;60;l;8;p;2099;S18A21T22H1.7R171J10
280887;Demonheart Skullcap;4;70;60;c;100;p;2100;T21I18d22h22H1.1i4R87J10
280898;Wildstalker's Helm;4;70;60;m;4;p;2101;A22T21I20K1.1R362J10
280904;Helm of Glory;4;70;60;p;1;p;2102;S30T21K1.1q1R643J10
280910;Greathelm of Glory;4;70;60;p;1;p;2103;S17T32e1.3D11R643J10
280918;Halo of Conviction;4;70;60;c;10;p;2104;T22I21P15d14h41R87J10
280924;Crown of Conviction;4;70;60;c;10;p;2105;T21I18d28h28H1.3R87J10
280930;Justice Crown;4;70;60;p;2;p;2106;S22T18I21d20h20R643J10
280936;Justice Headpiece;4;70;60;p;2;p;2107;T22I21P15d14h41R643J10
280937;Justice Greathelm;4;70;60;p;2;p;2108;T28I21d21h21D7b2R643J10
280951;Spiritcaller Helmet;4;70;60;m;40;p;2109;T21I18P17d11h34m5R362J10
280957;Spiritcaller Crown;4;70;60;m;40;p;2110;S21T22I13d21h21e0.8R362J10
280963;Spiritcaller Headdress;4;70;60;m;40;p;2111;T22I13d24h24H1i5R362J10
280977;Grovekeeper Cover;4;70;60;l;400;p;2112;T21I18P17d11h34m5R171J10
280986;Grovekeeper Headdress;4;70;60;l;400;p;2113;S19T25D11g1.1R171J10
280992;Grovekeeper Antlers;4;70;60;l;400;p;2115;S22A15T21I20R171J10
280998;Grovekeeper Cowl;4;70;60;l;400;p;2114;T24I21P14d19h19H1R171J10
282049;Deathmaw's Guise;2;55;50;l;;;;A16T6K1R117
282558;Firebird's Cowl;3;58;53;c;;p;;T24I7m6R67
283545;Moonchaser's Headdress;2;46;41;l;;;;I13d15h15R101
284086;Scarlet Executioner's Guise;3;62;57;l;;p;;S24P17H1.5R141
284199;Death Howl's Guise;2;51;46;l;;;;A16R109!918
284270;Ancient Giant's Gaze;3;56;51;p;;p;;S21T16R585
284400;Foreman's Helm;3;26;21;m;;p;;S8T9R166!207
284401;Sorrow's Shroud;3;29;24;c;;p;;T11d5h21m3R38
284712;Hyena Hide Helm;2;36;31;l;;;;S10R166
287011;Guise of Battle;3;45;40;m;;;;A17T12I10R222
287017;Chaplain's Mitre;3;53;48;c;;;;T22P10h26R62
287019;Defias Enforcer's Mask;3;53;48;l;;;2136;T20a30e1R124
288823;Arcanist Crown;4;30;;c;80;n;2138;T8I13P5d10h10H0.5R42X5
288836;Felheart Horns;4;30;;c;100;n;2139;T13I10P5d10h10R42X5
288841;Circlet of Prophecy;4;30;;c;10;n;2140;T8I13P10d6h6R42X5
288848;Nightslayer Cover;4;30;;l;8;n;2141;S3A10T9K1R91X5
288860;Cenarion Helm;4;30;;l;400;n;2142;T13I14P6d6h6R91X5
288868;Earthfury Helmet;4;30;;l;40;n;2143;T12I11P6h11m3R91X5
288872;Giantstalker's Helmet;4;30;;l;4;n;2144;A11T11I7P4K0.5R91X5
288880;Lawbringer Helm;4;30;;m;2;n;2145;S4T10I12P5h11m2R193X5
288892;Helm of Might;4;30;;m;1;n;2146;S7T17D3g0.5R193X5
]==],
[2] = [==[
1315;Lei of Lilies;4;51;46;;;;;T10P15!27
1443;Jeweled Amulet of Cainwyn;4;60;55;;;;;I18P10d6h18
1714;Necklace of Calisea;3;43;38;;;;;T8I7P7
6695;Stygian Bone Amulet;3;34;29;;;p;;T4d5h5!114
6723;Medal of Courage;2;47;;;;p;;T9!115
7673;Talvash's Enhancing Necklace;3;46;;;;p;;T10I1d12h12
7722;Triune Amulet;3;44;39;;;p;;T7P7d8h8
7731;Ghostshard Talisman;3;35;30;;;p;;T9a14!142
7746;Explorers' League Commendation;3;40;;;;p;;T9P9
7888;Jarkal's Enhancing Necklace;3;46;;;;p;;T10I1d12h12
9243;Shriveled Heart;2;45;40;;;pu;;T13
9641;Lifeblood Amulet;3;50;45;;;p;;T14p8
10711;Dragon's Blood Necklace;3;44;;;;p;;T12
10769;Glowing Eye of Mordresh;3;41;36;;;p;;I8d7h20
10824;Amberglow Talisman;3;44;;;;p;;A1T7P10
10829;Dragon's Eye;3;56;51;;;p;;P15d4h13
11755;Verek's Collar;3;56;51;;;p;;S6T7D3g1
11933;Imperial Jewel;3;60;55;;;p;;T8a32
12059;Conqueror's Medallion;3;58;;;;p;;S10A5T11P6
12103;Star of Mystaria;3;63;58;;;p;;T7I7P7H1.3
12929;Emberfury Talisman;3;61;56;;;p;;T8d6h6K1X7
13002;Lady Alizabeth's Pendant;3;59;54;;;;;T8P15
13084;Kaleidoscope Chain;3;35;30;;;;;S4A4T4I4P4
13085;Horizon Choker;3;51;46;;;;;T4I14P4
13087;River Pride Choker;3;33;28;;;;;S4T9
13088;Gazlowe's Charm;3;41;36;;;;;S4T11P3
13089;Skibi's Pendant;3;49;44;;;;;S5A13P3
13091;Medallion of Grand Marshal Morris;3;57;52;;;;;T7D10
13141;Tooth of Gnarr;3;63;58;;;p;;T7I11d5h15m3
13177;Talisman of Evasion;3;60;55;;;p;;A8D6g1
13212;Halycon's Spiked Collar;3;60;55;;;p;;T7a20
13960;Heart of the Fiend;3;61;56;;;p;;T10P10d7h22
14558;Lady Maye's Pendant;4;64;59;;;;;T10I19d11h11
15200;Senior Sergeant's Insignia;3;35;30;;;pu;;T9P4
15411;Mark of Fordring;3;63;;;;p;;a26K1
15856;Archlight Talisman;3;60;;;;p;;T8I10d12h12
16009;Voice Amplification Modulator;2;58;;;;;;!387
16309;Drakefire Amulet;3;63;50;;;pu;;T10X15
16335;Senior Sergeant's Insignia;3;63;58;;;pu;;T17P7
17044;Will of the Martyr;3;61;;;;p;;T10a30
17111;Blazefury Medallion;4;68;60;;;p;;A13T14X12!405
17707;Gemshard Heart;3;54;49;;;p;;T10I9d5h15
17782;Talisman of Binding Shard;5;80;60;;;pn;;S13A5T8X24J24!429
17783;Talisman of Binding Fragment;5;80;60;;;pn;;S13A5T8X24J24!429
18023;Blood Ruby Pendant;3;59;54;;;n;;T10I10C13W13
18205;Eskhandar's Collar;4;68;60;;;p;261;T12a22K1!210
18289;Barbed Thorn Necklace;3;56;51;;;;;T7I6N21
18317;Tempest Talisman;3;58;53;;;p;;I6P6d2h7K1
18340;Eidolon Talisman;3;59;54;;;u;;G10!444
18381;Evil Eye Pendant;3;62;57;;;p;;A15D7
18397;Elder Magus Pendant;3;61;56;;;p;;I10P7d7h7Z10
18404;Onyxia Tooth Pendant;4;65;;;;p;;A7T8H1K1X10
18428;Senior Sergeant's Insignia;3;50;45;;;pu;;T14P6
18442;Master Sergeant's Insignia;3;35;30;;;pu;;T9P4
18443;Master Sergeant's Insignia;3;63;58;;;pu;;T17P7
18444;Master Sergeant's Insignia;3;50;45;;;pu;;T14P6
18678;Tempestria's Frozen Necklace;3;62;57;;;;;T8I5Y15
18691;Dark Advisor's Pendant;3;61;56;;;p;;T9I8W20
18723;Animated Chain Necklace;3;62;57;;;p;;T8P7d11h33
18728;Anastari Heirloom;3;60;55;;;p;;T15W11i2
18814;Choker of the Fire Lord;4;78;60;;;p;;T7I7d34h34
19095;Frostwolf Legionnaire's Pendant;3;60;55;;;p;;T15a18;Frostwolf Clan - Honored
19096;Frostwolf Advisor's Pendant;3;60;55;;;p;;T10I10m4;Frostwolf Clan - Honored
19097;Stormpike Soldier's Pendant;3;60;55;;;p;;T15a18;Stormpike Guard - Honored
19098;Stormpike Sage's Pendant;3;60;55;;;p;;T10I10m4;Stormpike Guard - Honored
19159;Woven Ivy Necklace;3;51;;;;p;;S6A9T10
19303;Darkmoon Necklace;3;55;50;;;p;;I6m6
19371;Pendant of the Fallen Dragon;4;74;60;;;p;;T9I12m9
19377;Prestor's Talisman of Connivery;4;83;60;;;p;;A30H1
19383;Master Dragonslayer's Medallion;4;83;60;;;pu;;A14T24D7
19426;Orb of the Darkmoon;4;65;60;;;p;;T11P8d22h22
19491;Amulet of the Darkmoon;4;65;60;;;p;;S10A19T10
19534;Scout's Medallion;3;63;58;;;pu;;A15T10;Warsong Outriders - Honored
19535;Scout's Medallion;3;53;48;;;pu;;A12T8;Warsong Outriders - Honored
19536;Scout's Medallion;3;43;38;;;pu;;A11T7;Warsong Outriders - Honored
19537;Scout's Medallion;3;33;28;;;pu;;A8T5;Warsong Outriders - Honored
19538;Sentinel's Medallion;3;63;58;;;pu;;A15T10;Silverwing Sentinels - Honored
19539;Sentinel's Medallion;3;53;48;;;pu;;A12T8;Silverwing Sentinels - Honored
19540;Sentinel's Medallion;3;43;38;;;pu;;A11T7;Silverwing Sentinels - Honored
19541;Sentinel's Medallion;3;33;28;;;pu;;A8T5;Silverwing Sentinels - Honored
19575;Strength of Mugamba;3;60;;;1;pu;;S7A6T10D4
19576;Strength of Mugamba;3;68;;;1;pu;;S8A8T13D5
19577;Rage of Mugamba;4;65;;;1;pu;474;S8A8T13D6b2!522
19585;Heathen's Brand;3;60;;;2;pu;;S8T8I6P7
19586;Heathen's Brand;3;68;;;2;pu;;S10T10I6P9
19588;Hero's Brand;4;65;;;2;pu;475;S10T10I6P9!523
19592;The Eye of Zuldazar;3;60;;;10;pu;;T6I7P10h13
19593;The Eye of Zuldazar;3;68;;;10;pu;;T8I8P13h18
19594;The All-Seeing Eye of Zuldazar;4;65;;;10;pu;480;T8I8P13h18!524
19599;Pebble of Kajaro;3;60;;;80;pu;;T7I10P6d7h7
19600;Pebble of Kajaro;3;68;;;80;pu;;T8I13P8d9h9
19601;Jewel of Kajaro;4;65;;;80;pu;482;T8I13P8d9h9!525
19603;Kezan's Taint;3;60;;;100;pu;;T10I6d12h12
19604;Kezan's Taint;3;68;;;100;pu;;T13I8d14h14
19605;Kezan's Unstoppable Taint;4;65;;;100;pu;481;T13I8d14h14!526
19607;Vision of Voodress;3;60;;;40;pu;;S6T8I8P7
19608;Vision of Voodress;3;68;;;40;pu;;S6T10I10P9
19609;Unmarred Vision of Voodress;4;65;;;40;pu;476;S6T10I10P9!527
19611;Enchanted South Seas Kelp;3;60;;;400;pu;;S6T8I8P7
19612;Enchanted South Seas Kelp;3;68;;;400;pu;;S6T10I10P9
19613;Pristine Enchanted South Seas Kelp;4;65;;;400;pu;479;S6T10I10P9!528
19615;Zandalarian Shadow Talisman;3;60;;;8;pu;;S6A12T7
19616;Zandalarian Shadow Talisman;3;68;;;8;pu;;S6A15T9
19617;Zandalarian Shadow Mastery Talisman;4;65;;;8;pu;478;S6A15T9!529
19619;Maelstrom's Tendril;3;60;;;4;pu;;A12T7I6
19620;Maelstrom's Tendril;3;68;;;4;pu;;A15T9I6
19621;Maelstrom's Wrath;4;65;;;4;pu;477;A15T9I6!530
20037;Arcane Crystal Pendant;3;52;;;;p;;I6d16h16
20442;Scout's Medallion;3;23;18;;;pu;;A6T2;Warsong Outriders - Honored
20444;Sentinel's Medallion;3;23;18;;;pu;;A6T2;Silverwing Sentinels - Honored
20622;Dragonheart Necklace;4;71;60;;;p;;T21I6P6a24
20685;Wavefront Necklace;4;65;60;;;p;;T5I6d8h24m8
20695;Abyssal War Beads;3;63;58;;;;;T15a20
21504;Charm of the Shifting Sands;4;70;60;;;p;;T9I12d25h25
21505;Choker of the Shifting Sands;4;70;60;;;p;;T16a42
21506;Pendant of the Shifting Sands;4;70;60;;;p;;S14T21D4
21507;Amulet of the Shifting Sands;4;70;60;;;p;;h46m6
21529;Amulet of Shadow Shielding;4;77;60;;;p;;T18P7G20
21531;Drake Tooth Necklace;4;77;60;;;p;;T7I12h26J20
21608;Amulet of Vek'nilash;4;81;60;;;p;;T9I5d27h27K1
21664;Barbed Choker;4;77;60;;;p;;T10a44K1
21678;Necklace of Purity;4;76;60;;;p;;T9I13d8h8J20
21690;Angelista's Charm;4;75;60;;;p;;T13I14h31m6
21700;Pendant of the Qiraji Guardian;4;73;60;;;p;;S12A11T17D6
21702;Amulet of Foul Warding;4;73;60;;;p;;T12a24J20
21712;Amulet of the Fallen God;4;88;60;;;p;;T11h57m6
21809;Fury of the Forgotten Swarm;3;71;60;;;p;;S8H1K1
22149;Beads of Ogre Mojo;3;63;;;;p;;T7I12d13h13
22150;Beads of Ogre Might;3;63;;;;p;;T7a24H1
22327;Amulet of the Redeemed;3;63;58;;;p;;T9I10P8d5h15
22340;Pendant of Celerity;3;63;58;;;p;;A10H1Y10
22403;Nacreous Shell Necklace;3;61;56;;;p;;T7I8d9h9H1
22657;Amulet of the Dawn;4;60;;;;p;;T13I13d15h15
22659;Medallion of the Dawn;4;60;;;;p;;T12a24K1
22732;Mark of C'Thun;4;88;60;;;p;;T24H1D10g1
22935;Touch of Frost;4;83;60;;;pu;;T20Y24
22943;Malice Stone Pendant;4;83;60;;;p;;T9I8d28h28i13
22947;Pendant of Forgotten Names;4;85;60;;;p;;I18P18m7
22981;Gluth's Missing Collar;4;83;60;;;pu;;T24b3
23023;Sadist's Collar;4;83;60;;;p;;T24a20K1
23036;Necklace of Necropsy;4;83;60;;;p;;T10I11P10h53
23053;Stormrage's Talisman of Seething;4;92;60;;;p;;T12a26K2
23057;Gem of Trapped Innocents;4;92;60;;;p;;T9I7d15h15K2
23058;Life Channeling Necklace;4;92;60;;;pn;;h70m6
23125;Chains of the Lich;3;60;55;;;p;;d22h22
23169;Scorn's Icy Choker;3;35;30;;;p;;T5I6d7h7
270095;Medal of Valor;2;47;;;;p;;a12m2!115
270126;Conqueror's Pendant;3;58;;;;p;;T7I7P5d13h13
270227;Ephemeral Choker;3;18;13;;;p;;P5
271917;Seal of the Expedition;3;63;58;;;p;;T15I10;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271918;Seal of the Expedition;3;53;48;;;p;;T13I9;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271919;Seal of the Expedition;3;43;38;;;p;;T11I7;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271920;Seal of the Expedition;3;33;28;;;p;;T8I5;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
272072;Darkspear Warding Pendant;3;63;58;;;p;;T15I10;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272073;Darkspear Warding Pendant;3;53;48;;;p;;T13I9;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272074;Darkspear Warding Pendant;3;43;38;;;p;;T11I7;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272075;Darkspear Warding Pendant;3;33;28;;;p;;T8I5;Darkspear Raiders - Honored, Darkspear Raiders - Honored
273049;Archmagister's Faceted Pendant;3;35;30;;;p;;I6a12!700
273088;Snake Eye Kaleidoscope;3;22;17;;;p;;S1A1T1I1P1X1Y1Z1G1J1
273457;Sorcerer Collar;3;22;17;;;p;;I2P2!709
274068;Thermaplugg Medal of Honor;3;34;29;;;p;;T6P6a10
274385;Abomination Chain;3;42;37;;;p;;T10a6D3!595
274749;Souvenir Sea Shell;3;35;30;;;p;;T10p5;Booty Bay - Honored
274968;Premier Senior Sergeant's Insignia;3;60;55;;;p;;T16P7;Master Sergeant / Senior Sergeant (Rank 4)
274969;Premier Master Sergeant's Insignia;3;60;55;;;p;;T16P7;Master Sergeant / Senior Sergeant (Rank 4)
275004;Chain of the Corruptor;3;46;41;;;p;;A4T12d5h5
275736;Horn of Ve'han;3;61;;;;p;;T10H1.3D5
276740;Sentimental Locket;3;54;49;;;p;;S7H1G9
277202;Artifact Seeker's Pendant;3;58;;;;p;;S9A8T14
278271;Seed of Unreason;4;65;60;;;p;;I9a36K1
278298;Skywarden Pendant;4;70;60;;;p;;A13T6H1K0.5!808
278323;Great Bear's Mark;4;68;60;;;p;;S12T16e1D5
278453;Whisperchain Amulet;4;70;60;;;p;;T13d8h24K1G10
278475;Gorget of Remorse;4;72;60;;;p;;S17T14H0.5e1.1
278495;King's Covenant;4;72;60;;;p;;I6d27h27H1.1
278504;Gharalis' Nightmare;4;75;60;;;p;;!829!830!281
278538;Oath of Elune;4;65;60;;;p;;S8T18D5g1
278546;Shockseed Amulet;4;70;60;;;p;;T13d15h15K1i3
278913;Umbrinoth's Heart;4;72;60;;;p;;T12I10P11d13h40
278933;Riptide Pendant;4;68;60;;;p;;S17T10K1Y7
278980;Hunter's Trophy;4;72;60;;;p;;A12T11H1.6!470
279498;Locket of Forbidden Love;4;75;60;;;p;;A10T10K1.5e1
279833;Courier's Clasp;3;55;;;;p;;I10P7d8h8!874
279850;Curio-Adorned Necklace;3;44;;;;p;;I9P7d5h5
279863;Black Horn Necklace;3;43;38;;;p;;S5T8!878
279893;Nama's Cherished Necklace;2;57;;;;p;;T9a12!884
280009;Titanosaur Scale Pendant;3;63;58;;;p;;T10P8U4
281321;Giantstone Medallion;3;32;;;;p;;P10
281598;Rusthowl's Worn Collar;2;57;52;;;;;T12!904
281636;Museum Keeper's Chain;3;58;;;;p;;T10I10d11h11
281657;Corrupted Riverglades Pendant;3;41;36;;;p;;S6A9P6
284097;Everstaring Abomination Eye;3;60;55;;;p;;T13P6H1
284708;Demonstrike Emblem;2;42;37;;;;;A6a8!453
285095;Twitching Eye;2;40;35;;;;;T6!482
285331;Mark of the Pack Leader;3;25;20;;;p;2132;S5I5
286568;Blisterpaw Bones;2;45;40;;;;;!945!946
286614;Gruff's Tough Tongue;3;59;54;;;p;;I7P13N12
286984;Mark of the Marsh;3;33;28;;;;;S5A8
286995;Guardian's Emblem;3;33;28;;;;;T8d6h6
287024;Mark of Captivity;3;52;47;;;;;T11a15D5
287035;Demon Worshipper's Necklace;3;59;54;;;;;I13d11h11!959
288920;Medallion of Steadfast Might;4;30;;;;n;;S4T6D4g0.5
288923;Choker of Enlightenment;4;30;;;;n;;T4I5P5d9h9
288926;Choker of the Fire Lord;4;30;1;;;n;;T3I3d15h15
]==],
[3] = [==[
2264;Mantle of Thieves;3;30;25;l;;;;A10T4P3R77
2278;Forest Tracker Epaulets;3;31;26;l;;;;S5A11R78
3231;Cutthroat Pauldrons;2;29;24;m;;;;S5T5R146
3480;Rough Bronze Shoulders;2;22;17;m;;;;S3T4R130
3748;Feline Mantle;3;28;23;c;;p;;A2I8d4h4R34!71
3841;Golden Scale Shoulders;2;35;30;m;;;;S7T6R160
4197;Berylline Pads;3;36;;c;;p;;T5I10d7h7R39
4252;Dark Leather Shoulders;2;28;23;l;;;;A7R68
4314;Double-Stitched Woolen Shoulders;2;22;17;c;;;;T4d4h4R27
4315;Reinforced Woolen Shoulders;2;24;19;c;;;;I4d5h5R28
4705;Lambent Scale Pauldrons;2;27;22;m;;;;S5T5R142
4725;Chief Brigadier Pauldrons;2;40;35;m;;;;S8P8R173
4833;Glorious Shoulders;2;28;23;m;;;;T5P5R144
6399;Emblazoned Shoulders;2;30;25;l;;;;I7P3R70
6404;Mail Combat Spaulders;2;35;30;m;;;;S7P7R160
6461;Slime-encrusted Pads;3;25;20;c;;p;;m3p10R32
6685;Death Speaker Mantle;3;32;27;c;;p;;I11d6h6R37
6697;Batwing Mantle;3;34;29;c;;p;;A3I11d6h6R38
7057;Green Silken Shoulders;2;36;31;c;;;;I11d8h8R36
7060;Azure Shoulders;2;38;33;c;;;;T5O13R38
7352;Earthen Leather Shoulders;2;27;22;l;;;;T7R67
7684;Bloodmage Mantle;3;35;30;c;;p;;I9d9h9p9R38
7712;Mantle of Doan;2;39;34;c;;p;;I6P8d7h7R39
7718;Herod's Shoulder;3;42;37;m;;p;;T15a12R196
7727;Watchman Pauldrons;3;32;27;l;;;;S3T11P4R80
7755;Flintrock Shoulders;3;38;33;l;;;;S5A10T10R88
7913;Barbaric Iron Shoulders;2;32;27;m;;;;S6A6R153
8133;Myrmidon's Pauldrons;2;50;45;m;;;;I11P10R205
8192;Nightscape Shoulders;2;42;37;l;;;;A11T5R86
8250;Imperial Red Mantle;2;52;47;c;;;;A4I15R51
8272;Ebonhold Shoulderpads;2;54;49;m;;;;I12P11R220
9411;Rockshard Pauldrons;3;46;41;m;;p;;S3I13P6d12h12R209
9430;Spaulders of a Lost Age;3;45;40;m;;;;T10d12h12p15R205
9476;Big Bad Pauldrons;3;50;45;p;;p;;S12T12p12R396
10774;Fleshhide Shoulders;3;42;37;l;;p;;S5A6T15R95
11310;Flameseer Mantle;3;47;42;c;;p;;P10F14R51
11624;Kentic Amice;3;52;47;c;;p;;T6I13P6d14h14R56
11632;Earthslag Shoulders;3;52;47;p;;p;;S13T8I8d11h11R410
11685;Splinthide Shoulders;3;55;50;l;;p;;S11T10I10d9h9R118
11722;Dregmetal Spaulders;3;55;50;m;;p;;S8T6I17P9R246
11782;Boreal Mantle;3;57;52;c;;p;;T5I8O27R61
11842;Lead Surveyor's Mantle;3;55;50;m;;p;;I14P9d15h15R246
12082;Wyrmhide Spaulders;2;58;;l;;p;;a12H1.5R113!273
12557;Ebonsteel Spaulders;3;59;54;p;;p;;S8A9T16R553
12625;Dawnbringer Shoulders;3;58;53;p;;;;P10d15h44R455
12927;Truestrike Shoulders;3;61;56;l;;p;;T10a24H1.5R129
12998;Magician's Mantle;3;25;20;c;;;;I9d5h5R32
13013;Elder Wizard's Mantle;3;56;51;c;;;;I20d11h11R60
13066;Wyrmslayer Spaulders;3;51;46;p;;;;S12A8T12R403
13103;Pads of the Venom Spider;3;38;33;c;;;;T12P6R41J5
13115;Sheepshear Mantle;3;45;40;l;;;;T3I16P6R100
13116;Spaulders of the Unseen;3;61;56;l;;;;A22T7I4R129
13131;Sparkleshell Mantle;3;29;24;m;;;;A4T10R161
13132;Skeletal Shoulders;3;43;38;m;;;;S6T15R199
13133;Drakesfire Epaulets;3;61;56;m;;;;T5I14P15R270X10
13166;Slamshot Shoulders;3;60;55;p;;p;;T21a20H0.5R470
13185;Sunderseer Mantle;3;61;56;c;;p;;T4I17P11d8h8i3R65
13257;Demonic Runed Spaulders;3;59;54;l;;p;;S12T12I14R126
13358;Wyrmtongue Shoulders;3;63;58;l;;p;;A23T10R132
13374;Soulstealer Mantle;3;60;55;c;;p;;I22H1R64
13405;Wailing Nightbane Pauldrons;3;57;52;p;;p;;S14T14D3R448G6
13533;Acid-etched Pauldrons;3;61;56;p;;p;;T10D5R478J20
13538;Windshrieker Pauldrons;3;60;55;m;;p;;I7a22R266Z20
13955;Stoneform Shoulders;3;61;56;p;;p;;D7R658!354
13961;Halycon's Muzzle;3;60;;l;;p;;I19d15h15R127Z5
14112;Felcloth Shoulders;2;62;57;c;;;;P5W26R60
14139;Mooncloth Shoulders;3;61;56;c;;;;T9P11d13h37R65
14378;Sanguine Mantle;2;27;22;c;;;;T3I6R30
14423;Silksand Shoulder Pads;2;40;35;c;;;;S1I11P3R40
14452;Highborne Pauldrons;2;54;49;c;;;;T11P12R53
14503;Death's Clutch;3;62;57;l;;p;;S10A10T10I10H0.6R131
14538;Deadwalker Mantle;3;62;57;c;;p;;T19I11W17R66
14548;Royal Cap Spaulders;3;62;57;m;;p;;T15P13d9h26R274
14552;Stockade Pauldrons;4;55;50;p;;;;T20d12h12D10R472
14573;Bristlebark Amice;2;27;22;l;;;;S3A6R67
14603;Warden's Mantle;2;41;36;l;;;;T4I9P4R84
14633;Necropile Mantle;3;61;56;c;;p;122;T17I11P9d9h9R65
14678;Pridelord Pauldrons;2;57;52;l;;;;A16T2P4R111
14767;Enduring Pauldrons;2;38;33;m;;;;S8T7R167
14787;Khan's Mantle;2;47;42;m;;;;A12P5R194
15049;Blue Dragonscale Shoulders;3;59;54;m;;;491;I21d6h6R262Z6
15051;Black Dragonscale Shoulders;3;60;55;m;;;489;T9a40R266X6
15058;Stormshroud Shoulders;3;59;54;l;;;142;T12K1g1R126
15061;Living Shoulders;3;54;49;l;;;;T8P13d10h31R117J3
15067;Ironfeather Shoulders;3;54;49;l;;;144;I20P8d15h15R117
15812;Orchid Amice;2;56;;c;;p;;S4T4I15P3R54
16415;Lieutenant Commander's Silk Spaulders;3;63;58;c;80;pun;;T16I15d12h12R67
16420;Lieutenant Commander's Leather Spaulders;3;63;58;l;8;pun;;A7T23a12R132
16423;Lieutenant Commander's Dragonhide Epaulets;3;63;58;l;400;pun;;S10A10T10I6P10d8h8R132
16427;Lieutenant Commander's Chain Pauldrons;3;63;58;m;4;pun;;A10T20a12R278
16432;Lieutenant Commander's Plate Pauldrons;3;63;58;p;1;pun;;S7A6T23R493
16436;Lieutenant Commander's Lamellar Shoulders;3;63;58;p;2;pun;;S12A12T12I7P5R493
16444;Field Marshal's Silk Spaulders;4;74;60;c;80;pu;;T21I15P5d25h25i3R135
16449;Field Marshal's Dragonhide Spaulders;4;74;60;l;400;pu;;S14A14T13I11P11d18h18R215
16457;Field Marshal's Leather Epaulets;4;74;60;l;8;pu;;A21T27H1R215
16468;Field Marshal's Chain Spaulders;4;74;60;m;4;pu;;A26T21I10H1R403
16476;Field Marshal's Lamellar Pauldrons;4;74;60;p;2;pu;;S16T16I15d19h19m6R626
16480;Field Marshal's Plate Shoulderguards;4;74;60;p;1;pu;;S18A16T23H1R626
16492;Champion's Silk Shoulderpads;3;63;58;c;80;pun;341;T16I15d12h12R67
16501;Champion's Dragonhide Spaulders;3;63;58;l;400;pun;;S10A10T10I6P10d8h8R132
16507;Champion's Leather Mantle;3;63;58;l;8;pun;347;A7T23a12R132
16516;Champion's Plate Pauldrons;3;63;58;p;1;pun;;S7A6T23R493
16524;Champion's Mail Shoulders;3;63;58;m;40;pun;;S5A5T16I15d6h6R278
16528;Champion's Chain Pauldrons;3;63;58;m;4;pun;;A10T20a12R278
16536;Warlord's Silk Amice;4;74;60;c;80;pu;;T21I15P5d25h25i3R135
16544;Warlord's Plate Shoulders;4;74;60;p;1;pu;;S18A16T23H1R626
16551;Warlord's Dragonhide Epaulets;4;74;60;l;400;pu;;S14A14T13I11P11d18h18R215
16562;Warlord's Leather Spaulders;4;74;60;l;8;pu;;A21T27H1R215
16568;Warlord's Chain Shoulders;4;74;60;m;4;pu;;A26T21I10H1R403
16580;Warlord's Mail Spaulders;4;74;60;m;40;pu;;S17A9T18I18d16h16R353
16669;Pauldrons of Elements;3;60;55;m;;p;187;S5T14I15P6i2R266
16679;Beaststalker's Mantle;3;60;55;m;;p;186;A11T17I7P7R266
16689;Magister's Mantle;3;60;55;c;;p;181;T6I22d8h8R64
16695;Devout Mantle;3;60;55;c;;p;182;T4I21P9d4h11R64
16701;Dreadmist Mantle;3;60;55;c;;p;183;T14I15d11h11R64
16708;Shadowcraft Spaulders;3;60;55;l;;p;184;A22T9H0.2R127
16718;Wildheart Spaulders;3;60;55;l;;p;185;T9I18P8d7h20R127
16729;Lightforge Spaulders;3;60;55;p;;p;188;S9A5T15I10H0.9R470
16733;Spaulders of Valor;3;60;55;p;;p;189;S11A9T17D4R470
16980;Flarecore Mantle;4;61;56;c;;;;T9I10P10R71X24
16988;Fiery Chain Shoulders;4;62;57;m;;;;T10I14R299X25
17569;Lieutenant Commander's Dreadweave Mantle;3;63;58;c;100;pun;;T16I15d12h12R67
17573;Champion's Dreadweave Shoulders;3;63;58;c;100;pun;;T16I15d12h12R67
17580;Field Marshal's Dreadweave Shoulders;4;74;60;c;100;pu;;T24I17d25h25R115
17590;Warlord's Dreadweave Mantle;4;74;60;c;100;pu;;T24I17d25h25R115
17601;Lieutenant Commander's Satin Amice;3;63;58;c;10;pun;;T16I15d12h12R67
17604;Field Marshal's Satin Mantle;4;74;60;c;10;pu;;T22I20d25h25R145
17613;Champion's Satin Shoulderpads;3;63;58;c;10;pun;342;T16I15d12h12R67
17622;Warlord's Satin Mantle;4;74;60;c;10;pu;;T22I20d25h25R145
17732;Rotgrip Mantle;3;53;48;c;;p;;I18d13h13R57
17749;Phytoskin Spaulders;3;51;46;l;;p;;A15T9R111J10
18320;Demondash Spaulders;3;58;53;m;;p;;S9A14T14R258
18374;Flamescarred Shoulders;3;62;57;l;;p;;S11A12T10R131X10
18384;Bile-etched Spaulders;3;62;57;p;;p;;S17T10I9D7R485
18493;Bulky Iron Spaulders;3;60;55;p;;p;;S15T12P5D7R470
18494;Denwatcher's Shoulders;3;60;55;m;;p;;T10I10P10d18h18R266
18528;Cyclone Spaulders;3;61;56;l;;p;;T11I11P9d14h14R129
18681;Burial Shawl;3;61;56;c;;p;;T4I16d20h20R65
18686;Bone Golem Shoulders;3;62;57;m;;p;;A19T9I12R274
18699;Icy Tomb Spaulders;3;57;52;l;;;;A11T10R122Y10G10
18720;Shroud of the Nathrezim;3;63;58;c;;p;;I16P8d7h7K1R67
18742;Stratholme Militia Shoulderguard;3;60;55;m;;;;A22T9I6R266
18757;Diabolic Mantle;3;62;57;c;;p;;T16F17m5R66
19050;Mantle of the Timbermaw;3;61;56;c;;;;I13d17h17K1R65
19058;Golden Mantle of the Dawn;3;61;56;l;;;;S13A11T20R129
19059;Argent Shoulders;3;61;56;c;;;;P7d25h25R65G5
19507;Inquisitor's Shawl;3;42;37;c;;p;;I13d7h22R46
19689;Blood Tiger Shoulders;3;65;60;l;;;442;S13T13I12P10R136;Leatherworking (300)
19691;Bloodsoul Shoulders;3;65;60;m;;;443;A24T10R286
19695;Darksoul Shoulders;3;65;60;p;;;444;T24H1R507;Blacksmithing (300)
19831;Zandalar Predator's Mantle;4;68;;m;4;p;477;A22T15I11m4R326
19835;Zandalar Madcap's Mantle;4;61;;l;8;p;478;S12A20T12H1R140
19841;Zandalar Confessor's Mantle;4;68;;c;10;p;480;T11I24P15h22R78
19845;Zandalar Illusionist's Mantle;4;61;;c;80;p;482;T13I21P10d12h12R71
19849;Zandalar Demoniac's Mantle;4;61;;c;100;p;481;T23I19d12h12R71
20055;Highlander's Chain Pauldrons;4;65;60;m;;pu;469;A20T18I17R312;The League of Arathor - Exalted, The League of Arathor - Exalted
20056;Highlander's Mail Pauldrons;4;65;60;m;;pu;470;S11A10T18I17m4R312;The League of Arathor - Exalted
20057;Highlander's Plate Spaulders;4;65;60;p;;pu;467;S18A17T20R553;The League of Arathor - Exalted, The League of Arathor - Exalted
20058;Highlander's Lamellar Spaulders;4;65;60;p;;pu;468;S18A17T15I10R553;The League of Arathor - Exalted, The League of Arathor - Exalted
20059;Highlander's Leather Shoulders;4;65;60;l;;pu;471;A18T17a30R258;The League of Arathor - Exalted, The League of Arathor - Exalted
20060;Highlander's Lizardhide Shoulders;4;65;60;l;;pu;472;A12T17I12a30R258;The League of Arathor - Exalted, The League of Arathor - Exalted
20061;Highlander's Epaulets;4;65;60;c;;pu;473;T18I17d12h12m4R185;The League of Arathor - Exalted, The League of Arathor - Exalted
20158;Defiler's Chain Pauldrons;4;65;60;m;;pu;483;A20T18I17R312;The Defilers - Exalted, The Defilers - Exalted
20175;Defiler's Lizardhide Shoulders;4;65;60;l;;pu;488;A12T17I12a30R258;The Defilers - Exalted, The Defilers - Exalted
20176;Defiler's Epaulets;4;65;60;c;;pu;485;T18I17d12h12m4R185;The Defilers - Exalted, The Defilers - Exalted
20184;Defiler's Lamellar Spaulders;4;65;60;p;;pun;;S18A17T15I10R553;The Defilers - Exalted
20194;Defiler's Leather Shoulders;4;65;60;l;;pu;486;A18T17a30R258;The Defilers - Exalted, The Defilers - Exalted
20203;Defiler's Mail Pauldrons;4;65;60;m;;pu;484;S11A10T18I17m4R312;The Defilers - Exalted, The Defilers - Exalted
20212;Defiler's Plate Spaulders;4;65;60;p;;pu;487;S18A17T20R553;The Defilers - Exalted, The Defilers - Exalted
20517;Razorsteel Shoulders;3;52;;p;;p;;S10T10H1R410!24
21330;Conqueror's Spaulders;4;78;60;p;1;p;496;S20A16T21H1D4R659
21335;Doomcaller's Mantle;4;78;60;c;100;p;499;T20I11P4d28h28H1i3R89
21345;Enigma Shoulderpads;4;78;60;c;80;p;503;T16I12P4d30h30m4i3R89
21350;Mantle of the Oracle;4;78;60;c;10;p;507;T21I20P8d20h20m3i3R119
21354;Genesis Shoulderpads;4;78;60;l;400;p;493;S15A14T15I13P6d20h20m3R172
21361;Deathdealer's Spaulders;4;78;60;l;8;p;497;S18A27T15H1R172
21367;Striker's Pauldrons;4;81;60;m;4;p;509;A26T24I11P5d6h6R384
21376;Stormcaller's Pauldrons;4;78;60;m;40;p;501;S10A10T15I13P6d28h28m3R371
21391;Avenger's Pauldrons;4;78;60;p;2;p;505;S18A14T15I13P6d14h14m3R659
21639;Pauldrons of the Unrelenting;4;77;60;p;;p;;S11T30D9g1R650
21665;Mantle of Wicked Revenge;4;77;60;l;;p;;S16A30T14R170
21694;Ternary Mantle;4;75;60;c;;p;;T12I17P20h44R86
22001;Spaulders of Heroism;3;65;;p;;p;511;S12A12T18R507
22008;Darkmantle Spaulders;3;65;;l;;p;512;A24T10R136
22016;Beastmaster's Mantle;3;65;;m;;p;515;A12T18I10R286
22068;Sorcerer's Mantle;3;65;;c;;p;517;T11I17P7d9h9R69
22073;Deathmist Mantle;3;65;;c;;p;518;T16I16d12h12R69
22082;Virtuous Mantle;3;65;;c;;p;514;T12I13P12d12h12R69
22093;Soulforge Spaulders;3;65;;p;;p;516;S10T11I11d12h12m4R507
22101;Pauldrons of The Five Thunders;3;65;;m;;p;519;S10T11I11P10d12h12R286
22112;Feralheart Spaulders;3;65;;l;;p;513;S8A5T9I16P8d6h6m2R136
22212;Golem Fitted Pauldrons;3;56;51;m;;p;;A13T17I6R250
22234;Mantle of Lost Hope;3;53;48;c;;p;;T5I11d9h26m4R57
22241;Dark Warder's Pauldrons;3;57;52;l;;p;;S11A17T7R122
22305;Ironweave Mantle;3;61;56;c;190;p;520;T17I11d9h9R155
22405;Mantle of the Scarlet Crusade;3;61;56;c;;p;;T11I12P12d7h20R65
22412;Thuzadin Mantle;3;63;58;c;;p;;T11I18d15h15R67
22419;Dreadnaught Pauldrons;4;86;60;p;;p;523;S16T29H1D9R722
22429;Redemption Spaulders;4;86;60;p;;p;528;T22I20h40K1m4R722
22439;Cryptstalker Spaulders;4;86;60;m;;p;530;A29T23I10K1R406
22467;Earthshatter Spaulders;4;86;60;m;;p;527;T24I19h42m6R406
22479;Bonescythe Pauldrons;4;86;60;l;8;p;524;S22A22T15H1K1R186
22491;Dreamwalker Spaulders;4;86;60;l;;p;521;T18I22P12h48m5R186
22499;Frostfire Shoulderpads;4;86;60;c;;p;526;T17I18P9d36h36R97
22507;Plagueheart Shoulderpads;4;86;60;c;;p;529;T22I12d36h36H1R97
22515;Shoulderpads of Faith;4;86;60;c;;p;525;T17I18P17h51m3R97
22758;Sylvan Shoulders;3;70;60;c;;;;T18d7h7R74J20
22940;Icebane Pauldrons;4;83;60;p;;p;;S9T18D7R698Y33
22941;Polar Shoulder Pads;4;83;60;l;;p;;T25R181Y33
22967;Icy Scale Spaulders;4;83;;m;;p;;T25R393Y33
22968;Glacial Mantle;4;83;;c;;p;;T18d16h16R94Y33
23243;Champion's Plate Shoulders;3;71;60;p;1;pu;537;S17T18K1R552
23252;Champion's Chain Shoulders;3;71;60;m;4;pu;543;A18T13K1R311
23254;Champion's Dragonhide Shoulders;3;71;60;l;400;pu;;S12A6T12I12P6d14h14R206
23256;Champion's Dreadweave Spaulders;3;71;60;c;100;pu;541;T17I13d12h12K1R75
23258;Champion's Leather Shoulders;3;71;60;l;8;pu;;T17a22H1K1R196
23260;Champion's Mail Pauldrons;3;71;60;m;40;pu;538;S5T16I10d15h15K1R311
23262;Champion's Satin Mantle;3;71;60;c;10;pu;540;T14I12d16h16m6R115
23264;Champion's Silk Mantle;3;71;60;c;80;pu;542;T14I11P4d15h15K1R135
23277;Lieutenant Commander's Lamellar Shoulders;3;71;60;p;2;pu;544;S14T14I8d20h20R552
23307;Lieutenant Commander's Chain Shoulders;3;71;60;m;4;pu;550;A18T13K1R311
23309;Lieutenant Commander's Dragonhide Shoulders;3;71;60;l;400;pu;;S12A6T12I12P6d14h14R206
23311;Lieutenant Commander's Dreadweave Spaulders;3;71;60;c;100;pu;547;T17I13d12h12K1R75
23313;Lieutenant Commander's Leather Shoulders;3;71;60;l;8;pu;548;T17a22H1K1R196
23315;Lieutenant Commander's Plate Shoulders;3;71;60;p;1;pu;545;S17T18K1R552
23317;Lieutenant Commander's Satin Mantle;3;71;60;c;10;pu;;T14I12d16h16m6R115
23319;Lieutenant Commander's Silk Mantle;3;71;60;c;80;pu;;T14I11P4d15h15K1R135
246061;Inquisition Epaulets;4;98;60;p;2;p;1963;T15I36H1K1e1R818
250486;Sterling Silver Shoulders;2;27;22;m;;;;S4T4d4h4R142
250539;Hard Gold Pauldrons;2;40;35;m;;;;S11d5h5R173
250576;Officer's Pauldrons;3;47;42;p;;p;;S13A8T10R375
250577;Sentinel's Pauldrons;3;47;42;p;;p;;S8T13D10R375
250578;Warder's Pauldrons;3;47;42;p;;p;;T13d9h9D10R375
250579;Prefect's Pauldrons;3;47;42;p;;p;;T8I10d10h29R375
250580;Justicar's Pauldrons;3;47;42;p;;p;;S8T10d16h16R375
250586;Blessed Plate Pauldrons;2;52;47;p;;;1968;S5T7d15h15R373
252534;Prowler's Leather Shoulders;3;47;42;l;;p;;S11A9T7I6R104
252535;Skulker's Leather Shoulder;3;47;42;l;;p;;S9A11T7P6R104
252536;Warden's Leather Shoulders;3;47;42;l;;p;;S9A7T11R169
252537;Skycaller's Leather Shoulders;3;47;42;l;;p;;T7I9P6d13h13R104
252538;Mender's Leather Shoulders;3;47;42;l;;p;;T6I9P7d8h24R104
252554;Blue Suede Shoulders;2;57;52;l;;;;S10A5T12R111
252556;Wicked Leather Shoulders;2;59;54;l;;;;A11T14R114
252566;Stalker's Mail Shoulders;3;47;42;m;;p;;A11T9I7P6R213
252567;Skycaller's Mail Shoulders;3;47;42;m;;p;;T7I9P6d13h13R213
252568;Skirmisher's Mail Shoulders;3;47;42;m;;p;;S11T7I6d10h10R213
252569;Mender's Mail Shoulders;3;47;42;m;;p;;T6I9P7d8h24R213
254049;Nethergeld Shoulders;3;47;42;c;;p;;T8I8P6d9h26R51
254051;Netherfroth Shoulders;3;47;42;c;;p;;T8I8P6O17R51
254053;Netherflame Shoulders;3;47;42;c;;p;;T8I8P6F17R51
254055;Netherpearl Shoulders;3;47;42;c;;p;;T8I8P6W17R51
254057;Nethershine Shoulders;3;47;42;c;;p;;T8I8P6C17R51
254059;Netherlight Shoulders;3;47;42;c;;p;;T8I8P6L17R51
254119;Earthenweave Mantle;2;57;52;c;;;;P12d9h26R55
271811;Clacking Carapace Spaulders;3;43;1;m;;p;;A7T14a8R199
271953;Theramore Shoulderpads;4;65;60;c;;p;;T15I27d12h12R75;Theramore Expeditionary Force - Exalted
271954;Theramore Shoulders;4;65;60;l;;p;;T15I27d12h12R148;Theramore Expeditionary Force - Exalted
271955;Theramore Pauldrons;4;65;60;l;;p;;A27T12K1R148;Theramore Expeditionary Force - Exalted
271956;Theramore Epaulets;4;65;60;m;;p;;A27T12K1R312;Theramore Expeditionary Force - Exalted
271957;Theramore Mantle;4;65;60;p;;p;;T24d12h37K1R553;Theramore Expeditionary Force - Exalted
271959;Theramore Spaulders;4;65;60;p;;p;;S12T27K1R553;Theramore Expeditionary Force - Exalted
272103;Darkspear Shoulderpads;4;65;60;c;;p;;T15I27d12h12R75;Darkspear Raiders - Exalted
272104;Darkspear Shoulders;4;65;60;l;;p;;T15I27d12h12R148;Darkspear Raiders - Exalted
272105;Darkspear Pauldrons;4;65;60;l;;p;;A27T12K1R148;Darkspear Raiders - Exalted
272106;Darkspear Epaulets;4;65;60;m;;p;;A27T12K1R312;Darkspear Raiders - Exalted
272107;Darkspear Mantle;4;65;60;p;;p;;T24d12h37K1R553;Darkspear Raiders - Exalted
272108;Darkspear Spaulders;4;65;60;p;;p;;S12T27K1R553;Darkspear Raiders - Exalted
272469;Premier Dragonhide Spaulders;3;60;55;l;400;p;382;S10A5T20I4R127
272475;Premier Shadowhide Mantle;3;60;55;l;8;p;522;T19a24K0.5R127
272489;Premier Linked Shoulders;3;60;55;m;40;p;301;S10T19I6d7h7R266
272501;Premier General's Magus Amice;4;68;60;c;80;p;387;T27I17d12h12R78
272509;Premier General's Mortarplate Shoulders;4;68;60;p;1;p;383;S14T27K1R578
272516;Premier General's Dragonhide Epaulets;4;68;60;l;400;p;398;S12A8T29I6R195
272527;Premier General's Shadowhide Spaulders;4;68;60;l;8;p;393;T27a29K1R154
272533;Premier General's Chain Shoulders;4;68;60;m;4;p;396;A17T27a19R326
272545;Premier General's Linked Spaulders;4;68;60;m;40;p;386;S12T27I8d14h14R326
272549;Premier Felweave Shoulders;3;60;55;c;100;p;345;T19I12d9h9R64
272558;Premier General's Felweave Mantle;4;68;60;c;100;p;391;T27I12d14h14K0.5R78
272565;Premier Satin Shoulderpads;3;60;55;c;10;p;549;T19I12d11h11R64
272574;Premier General's Satin Mantle;4;68;60;c;10;p;390;T27I14d16h16R78
272637;Premier Mortarplate Shoulders;3;60;55;p;1;p;281;S12T19K0.5R470
272640;Premier Chain Shoulders;3;60;55;m;4;p;361;A13T19a12R266
272642;Premier Kodohide Shoulders;3;60;55;l;400;p;539;T20I8P4d5h15R127
272648;Premier Mail Pauldrons;3;60;55;m;40;p;2094;T20I9d9h9R266
272650;Premier Silken Mantle;3;60;55;c;10;p;2072;T19I8P8d5h15R64
272670;Premier Lunarhide Shoulders;3;60;55;l;400;p;2081;T20I8d7h7R177
272678;Premier Mooncloth Mantle;3;60;55;c;10;p;2075;T19I8P8d5h15R64
272680;Premier Magus Mantle;3;60;55;c;80;p;546;T20I10d7h7R64
272724;Premier Silk Spaulders;3;60;55;c;80;p;343;T20I10d7h7R64
272729;Premier Leather Spaulders;3;60;55;l;8;p;348;T19a24K0.5R127
272732;Premier Beasthide Epaulets;3;60;55;l;400;p;381;S10A5T20I4R127
272736;Premier Chainmail Pauldrons;3;60;55;m;4;p;362;A13T19a12R266
272741;Premier Plate Pauldrons;3;60;55;p;1;p;282;S12T19K0.5R470
272745;Premier Chevalier Shoulders;3;60;55;p;2;p;2086;S11T19I5d7h7R470
272753;Premier Marshal's Silk Spaulders;4;68;60;c;80;p;388;T27I17d12h12R78
272758;Premier Marshal's Beasthide Spaulders;4;68;60;l;400;p;397;S12A8T29I6R195
272766;Premier Marshal's Leather Epaulets;4;68;60;l;8;p;394;T27a29K1R154
272777;Premier Marshal's Chainmail Spaulders;4;68;60;m;4;p;395;A17T27a19R326
272785;Premier Marshal's Chevalier Pauldrons;4;68;60;p;2;p;2087;S12T27I8d14h14R578
272789;Premier Marshal's Plate Shoulderguards;4;68;60;p;1;p;384;S14T27K1R578
272801;Premier Dreadweave Mantle;3;60;55;c;100;p;346;T19I12d9h9R64
272804;Premier Marshal's Dreadweave Shoulders;4;68;60;c;100;p;392;T27I12d14h14K0.5R78
272817;Premier Voidcloth Amice;3;60;55;c;10;p;344;T19I12d11h11R64
272820;Premier Marshal's Voidcloth Mantle;4;68;60;c;10;p;389;T27I14d16h16R78
272855;Premier Luminous Shoulders;3;60;55;p;2;p;401;T19I4d6h18m4R470
272957;Theramore Shoulderguards;4;65;60;m;;p;;T12I27d16h16R312;Theramore Expeditionary Force - Exalted
272958;Darkspear Shoulderguards;4;65;60;m;;p;;T12I27d16h16R312;Darkspear Raiders - Exalted
273028;Reliquary Mantle;3;33;28;m;;p;;T12H0.4R171
273047;Unstable Crystalline Shoulderpads;3;33;28;l;;p;;A9T6m2R81
273051;Violet Sorcerer's Mantle;3;35;30;c;;p;2134;I9i4R38
273334;Premier Marshal's Luminous Pauldrons;4;68;60;p;2;p;402;T27I12d8h25m4R578
273343;Premier General's Mail Spaulders;4;68;60;m;40;p;2095;T29I12d14h14R326
273351;Premier General's Ringmail Spaulders;4;68;60;m;40;p;2091;T27I13P9d7h23R326
273360;Premier Ringmail Pauldrons;3;60;55;m;40;p;2090;T19I9P6d5h15R266
273375;Premier Dreamhide Shoulders;3;60;55;l;400;p;551;T20I8P4d5h15R127
273387;Premier Wyrmhide Shoulders;3;60;55;l;400;p;2080;T20I8d7h7R177
273392;Premier Marshal's Lunarhide Spaulders;4;68;60;l;400;p;2078;T29I11d11h11R226
273400;Premier Marshal's Dreamhide Spaulders;4;68;60;l;400;p;2077;T29I10P7d7h23R154
273407;Premier General's Wyrmhide Epaulets;4;68;60;l;400;p;2079;T29I11d11h11R226
273415;Premier General's Kodohide Epaulets;4;68;60;l;400;p;2076;T29I10P7d7h23R154
273423;Premier Marshal's Mooncloth Mantle;4;68;60;c;10;p;2074;T27I10P10d9h27R78
273433;Premier General's Silken Mantle;4;68;60;c;10;p;2073;T27I10P10d9h27R78
273804;Executioner Mantle;3;26;21;l;;p;;P9a10R72
273886;Grovekeeper Shoulderpads;4;60;60;l;400;u;2114;T14I16d13h13i5R138J7
273890;Grovekeeper Mantle;4;60;60;l;400;u;2115;S15A8T18I12R138J7
273894;Grovekeeper Pauldrons;4;60;60;l;400;u;2112;T14I12P11d8h24m4R138J7
273898;Grovekeeper Spaulders;4;60;60;l;400;u;2113;S13A8T22D7R138J7
273902;Wildstalker's Spaulders;4;60;60;m;4;u;2101;A22T10I6K1R290J7
273906;Manaflare Mantle;4;60;60;c;80;u;2098;T14I12d13h13H0.9i4R70J7
273910;Justice Spaulders;4;60;60;p;2;u;2106;S15T11I11d10h10H0.9R513J7
273914;Justice Epaulets;4;60;60;p;2;u;2107;T14I10P9d6h20K1R513J7
273918;Justice Pauldrons;4;60;60;p;2;u;2108;T19I13d11h11D5R513J7
273922;Mantle of Conviction;4;60;60;c;10;u;2105;T14I17d13h13H0.9R70J7
273926;Pauldrons of Conviction;4;60;60;c;10;u;2104;T15I11P13d11h32R70J7
273930;Grimstitch Spaulders;4;60;60;l;8;u;2099;S9A16T16K1R138J7
273934;Spiritcaller Spaulders;4;60;60;m;40;u;2110;S14T15I10d12h12e1R290J7
273938;Spiritcaller Epaulets;4;60;60;m;40;u;2109;T15I14P12d8h24R290J7
273942;Demonheart Spaulders;4;60;60;c;100;u;2100;T13I11d13h13H0.9K1R70J7
273946;Shoulders of Glory;4;60;60;p;1;u;2102;S17A11T17e0.9R513J7
273950;Pauldrons of Glory;4;60;60;p;1;u;2103;S13T21e0.9D7R513J6
274181;Premier Flatmail Shoulders;3;60;55;m;40;p;2088;S10T19I6d7h7R266
274190;Premier Marshal's Flatmail Spaulders;4;68;60;m;40;p;2089;S12T27I8d14h14R326
274197;Premier Scalemail Pauldrons;3;60;55;m;40;p;2096;T20I9d9h9R266
274205;Premier Marshal's Scalemail Spaulders;4;68;60;m;40;p;2097;T29I12d14h14R326
274213;Premier Marshal's Linkmail Spaulders;4;68;60;m;40;p;2093;T27I13P9d7h23R326
274222;Premier Linkmail Pauldrons;3;60;55;m;40;p;2092;T19I9P6d5h15R266
274233;Premier Scaled Shoulders;3;60;55;p;2;p;2084;S11T19I5d7h7R470
274241;Premier General's Scaled Pauldrons;4;68;60;p;2;p;2085;S12T27I8d14h14R578
274247;Premier Lamellar Shoulders;3;60;55;p;2;p;2082;T19I4d6h18m4R470
274255;Premier General's Lamellar Pauldrons;4;68;60;p;2;p;2083;T27I12d8h25m4R578
274607;Viscera Spaulders;3;41;36;m;;p;;S9T10R263
274638;Sandfury Pauldrons;3;47;42;m;;p;;I7P11d15h15R213
274660;Sandarr's Shoulders;3;47;42;m;;p;;S6T12P12R213
274751;Sunburn Spaulders;2;45;40;l;;p;;A11a12R91;Gadgetzan - Friendly
274996;Resistance Breaker Spaulder;3;44;39;m;;p;;A10T15R202
275737;Hermit's Pauldron;3;61;;m;;p;;P13a26H1.3R270
276540;Spiritcaller Mantle;4;60;60;m;40;u;2111;T15I13d12h12K1R290J7
276741;Defias Enforcer's Shoulderpads;3;53;48;l;;p;2136;T13a28K0.5R115
277041;Cloudy Skyforged Pauldrons;2;35;30;m;;;;A7T7R160
277045;Cloudy Windraveled Drapes;2;35;30;l;;;;T7P7R76
277049;Azure Skyforged Pauldrons;2;35;30;m;;;;A7T7R160
277053;Azure Windraveled Drapes;2;35;30;l;;;;T7P7R76
277117;Savage Gladiator Shoulders;3;57;52;m;;p;1;S11T16H1R254
277228;Snakescale Pauldrons;2;45;40;m;;p;;A11T6R186
277236;Pauldrons of Vindication;3;45;;p;;p;;S10T10K0.7R360
278212;Mantle of the Greatstag;4;65;60;l;;p;;S11A11T24D11R148
278263;Spritewing Mantle;4;68;60;c;;p;;T11I26d10h31K1R78
278297;Thundercrest Pauldrons;4;70;60;p;;p;;S25A11T17e1.1D8R594
278312;Frozen Shoulderpads;4;68;60;c;;p;;T17I23O27R78Y10
278394;Drake Root Pauldrons;4;72;60;p;;p;;S19A16T16R610!811
278410;Spaulders of the King's Hunt;4;70;60;m;;p;;A19T15I15H1.1R335!293
278421;Spaulders of Lost Paths;4;65;60;l;;p;;A18T16H1R148J8!815
278425;Patient Terror Pauldrons;4;65;60;p;;p;;T19I16d8h24K1R553
278431;Pauldrons of the Hollow God;4;68;60;m;;p;;T10I22d18h18H1.5R326
278441;Dreamless Sky Epaulets;4;72;60;c;;p;;T11I19d21h21H1.4R83
278442;Sunken Spaulders;4;68;60;l;;p;;T15I22d8h24K1R154
278481;Final Bloom Spaulders;4;72;60;m;;p;;I20d18h55m4R344
278526;Pauldrons of Zin-Azshari;4;68;60;p;;p;;S17T13I13d18h18e1R578
278607;Auroral Epaulets;4;65;60;l;;p;;I10d26h26H2.1R148
278613;Pit Lord Pauldrons;4;72;60;p;;p;;S22T16e1.6D8R610
278660;Twin Fang Mantle;4;68;60;l;;p;;S19A14T16I11H0.5R154
278915;Pauldrons of Shattered Summits;4;72;60;p;;p;;S23H1.1K1.5R610!847
278922;Legion Commander Mantle;4;72;60;c;;p;;T15I19d16h48R83
278925;Skullforged Pauldrons;4;72;60;m;;p;;A22T11I20R344!803
278942;Gravesilk Mantle;4;68;60;m;;p;;T21I15d11h33m4R326
278946;Deepburn Mantle;4;72;60;c;;p;;T11d26h26H1.5K1R83
278959;Skyhowl Spaulder;4;65;60;m;;p;;I11d28h28H1i5R312
278968;Mantle of Desire;4;70;60;p;;p;;S29I12d14h14q1R594
278987;Doomwarden Spaulders;4;72;60;l;;p;;S17T24e1.2D9R161
279255;Eternity Pauldrons;4;65;60;m;;;;T21P18d10h30R312
279482;Mantle of Malignant Ascension;4;72;60;l;;p;;T12I16d27h27K1R161
279487;Shoulders of the First Priestess;4;65;60;c;;p;;T11I10P24d12h35R75
279839;Spellguard Pauldrons;3;36;;m;;p;;S4T11I7R178
279842;Battle Spaulders;3;36;;m;;p;;S4T11P7R178
279879;Rune-Etched Epaulets;3;41;;l;;p;;A11T12D4R93
279903;Diemetradon Scale Spaulders;3;62;;m;;p;;T19d15h15K0.5R274
279904;Crystalline Pauldrons;3;62;;m;;p;;T19d15h15K0.5R274
280075;Bleak Eye Shoulderplates;3;62;57;p;;p;;A14T14I12R485
280454;Manaflare Mantle;4;70;60;c;80;p;2098;T16I14d16h16H1i4R80J8
280876;Grimstitch Spaulders;4;70;60;l;8;p;2099;S13A19T18K1R157J8
280882;Demonheart Spaulders;4;70;60;c;100;p;2100;T15I14d16h16H1K1R80J8
280897;Wildstalker's Spaulders;4;70;60;m;4;p;2101;A25T12I11K1R335J8
280903;Shoulders of Glory;4;70;60;p;1;p;2102;S19A13T19e1R594J8
280909;Pauldrons of Glory;4;70;60;p;1;p;2103;S15T24e1.2D8R594J8
280917;Pauldrons of Conviction;4;70;60;c;10;p;2104;T17I13P15d12h37R80J8
280923;Mantle of Conviction;4;70;60;c;10;p;2105;T16I19d15h15H1.1R80J8
280929;Justice Spaulders;4;70;60;p;2;p;2106;S17T13I13d12h12H1.1R594J8
280935;Justice Epaulets;4;70;60;p;2;p;2107;T17I12P11d10h29K1R594J8
280942;Justice Pauldrons;4;70;60;p;2;p;2108;T22I15d12h12D6R594J8
280944;Spiritcaller Epaulets;4;70;60;m;40;p;2109;T17I16P14d10h29R335J8
280956;Spiritcaller Spaulders;4;70;60;m;40;p;2110;S16T17I12d14h14e1.1R335J8
280962;Spiritcaller Mantle;4;70;60;m;40;p;2111;T17I16d16h16K1R335J8
280976;Grovekeeper Pauldrons;4;70;60;l;400;p;2112;T16I14P13d10h29m4R157J8
280987;Grovekeeper Spaulders;4;70;60;l;400;p;2113;S15A11T25D8R157J8
280993;Grovekeeper Mantle;4;70;60;l;400;p;2115;S17A10T21I14R157J8
280999;Grovekeeper Shoulderpads;4;70;60;l;400;p;2114;T16I18d16h16i5R157J8
281676;Rog'mar Trainee Shoulderpads;2;41;36;l;;;;A10T5R84
282004;Flesheater's Scales;2;45;40;m;;;;A11T7R186
282560;Earth-Infused Rockguards;3;47;42;m;;p;;T13I10d8h8R213
282704;Shadow Council Apprentice's Mantle;3;41;36;c;;p;;I12H1R44
282717;Durable Bearhide Pauldrons;2;29;24;l;;;;S2T7R69
284064;Cliffbreaker's Pauldrons;3;52;47;p;;p;;S12T12d13h13R410
284105;Wildhammer Soldier's Spaulders;2;57;52;l;;;;S13A11R111
284399;Seared Grove Shoulderpads;3;30;25;c;;p;;T8I3K0.5R35
285191;Banished Centaur's Pauldrons;2;33;28;m;;;;T7P4R155
286552;Sandcaster's Mantle;3;48;43;c;;p;;P14d9R52!943
287001;Waterlogged Shoulderpads;3;41;36;l;;;;T12I8H0.5R93
287008;Ogre Magi's Mantle;3;45;40;c;;;;T13I6H1R49
287014;Krol'dok Warplate Pauldrons;3;46;41;p;;;2135;T14H1R418
287022;Spaulders of Containment;3;52;47;m;;;;S10T15e1R233
287042;Pauldrons of the Stone Guardian;3;61;56;p;;;;T12P11a24D6R478
288825;Arcanist Mantle;4;30;;c;80;n;2138;T5I10P3d7h7m2R39G3
288835;Felheart Shoulder Pads;4;30;;c;100;n;2139;T12I8P3d5h5R39G3
288844;Mantle of Prophecy;4;30;;c;10;n;2140;T6I12P5d5h5R39G3
288850;Nightslayer Shoulder Pads;4;30;;l;8;n;2141;S1A13T6H0.5R84G3
288862;Cenarion Spaulders;4;30;;l;400;n;2142;T6I10P5h9m2R84G3
288870;Earthfury Epaulets;4;30;;l;40;n;2143;T8I9P5h9m2R84G3
288874;Giantstalker's Epaulets;4;30;;l;4;n;2144;A12T7I3P5H0.5R84G3
288882;Lawbringer Spaulders;4;30;;m;2;n;2145;S5T11I8P4h9R178G3
288894;Pauldrons of Might;4;30;;m;1;n;2146;S8T11D3b1R178G3
]==],
[5] = [==[
821;Riverpaw Leather Vest;2;13;8;l;;;;A1T2R65
940;Robes of Insight;4;47;42;c;;;;I24d11h33R74!17
1486;Tree Bark Jacket;3;26;21;c;;;;d13h13R104
1488;Avenger's Armor;3;31;26;m;;;;S15T6R221
1489;Gloomshroud Armor;3;25;20;l;;;;S5T8P8R94!34
1715;Polished Jazeraint Armor;3;44;39;m;;;;S9T10P17R270
1716;Robe of the Magi;3;40;35;c;;;;I6P5d22h22R58
1717;Double Link Tunic;3;30;25;m;;;;D9R278
1981;Icemail Jerkin;4;44;39;m;;;;A24T15H1R294Y5
2034;Scholarly Robes;3;25;20;c;;;;P12d3h3R43
2041;Tunic of Westfall;3;24;;l;;p;;A11T5R92
2087;Hard Crawler Carapace;2;13;8;l;;;;S2T1R65
2234;Nightwalker Armor;2;30;25;c;;;;S9T4R43
2292;Necrology Robes;3;25;20;c;;;;T3I5W14R43G5
2311;White Leather Jerkin;2;13;8;l;;;;S2d2h2R65
2578;Barbaric Linen Vest;2;14;9;c;;;;T2d2h2R26
2800;Black Velvet Robes;3;26;21;c;;;;T5I12R44
2864;Runed Copper Breastplate;2;18;13;m;;;;S4T3R162
2870;Shining Silver Breastplate;3;29;24;m;;;;S14T6R214
2973;Hunting Tunic;2;17;12;l;;;;A2T4R73
3283;Battle Chain Tunic;2;13;8;m;;;;S2A1R129
3288;Tribal Vest;2;13;8;l;;;;A2T1R65
3306;Brackwater Vest;2;18;13;m;;;;S4T3R162
3330;Dargol's Hauberk;2;13;8;m;;;;S2T1R129
3416;Martyr's Chain;3;28;23;m;;;;S9T9R211!67
3566;Raptorbane Armor;2;29;;l;;p;;T3a16R92!70
3844;Green Iron Hauberk;3;36;31;m;;;;S7T11R358
4074;Mail Combat Armor;2;36;31;m;;;;S13T3R216
4243;Fine Leather Tunic;2;17;12;l;;;;A4T3R73
4256;Guardian Armor;2;35;30;l;;;;I10d9h9R102
4455;Raptor Hide Harness;2;33;28;l;;;;T13R98
4476;Beastwalker Robe;2;36;31;c;;;;A3T6P6R48
4861;Sleek Feathered Tunic;2;11;6;l;;;;A2R58
5202;Corsair's Overshirt;3;22;17;c;;p;;T5P8d3h11R40
5739;Barbaric Harness;2;38;33;l;;;;S7A8T8R106
5781;Murloc Scale Breastplate;2;19;14;l;;;;S5A3R76
5782;Thick Murloc Armor;2;34;29;l;;;;S9T8R100
6180;Slarkskin;2;17;12;m;;;;A3T4R159
6226;Bloody Apron;3;24;19;c;;p;;T10d4h13R42
6242;Blue Linen Robe;2;14;9;c;;;;P3d2h2R26
6263;Blue Overalls;2;20;15;c;;;;S4T4R34
6324;Robes of Arugal;3;28;23;c;;p;;T5P6d6h18R46G8
6430;Imperial Leather Breastplate;2;46;41;l;;;;T16I7R124
6465;Robe of the Moccasin;3;22;17;c;;p;;S3P10d3h9R40
6473;Armor of the Fang;3;23;18;l;;p;162;S3I3P10R91
6627;Mutant Scale Breastplate;3;23;18;m;;p;;S10T4R194
6642;Phantom Armor;3;27;22;m;;p;;S3T12P5R208
6682;Death Speaker Robes;3;31;26;c;;p;;T4I11d7h20R48
6709;Moonglow Vest;2;18;13;l;;;;I3d4h4R74
6900;Enchanted Gold Bloodrobe;3;38;;c;100;p;;T10I17R55
6907;Tortoise Armor;3;27;22;m;;p;;R248!120
6972;Fire Hardened Hauberk;3;30;;m;1;p;;S5T14R218!123
7054;Robe of Power;3;38;33;c;;p;;I12P8d14h14R55
7065;Green Silk Armor;2;33;28;c;;;;I13d9h9R45
7133;Brutal Hauberk;3;30;;m;1;p;;S5T14R218!123
7375;Green Whelp Armor;2;35;30;l;;;;T11R102!130
7688;Ironspine's Ribcage;3;35;30;m;;p;;S6A3T17R235
7728;Beguiler Robes;3;34;29;c;;;;I12P8d9h9R50
7759;Archon Chestpiece;3;38;33;m;;;;S12T12d9h9R245
7939;Truesilver Breastplate;3;49;44;p;;;;T12R519!148
8175;Nightscape Tunic;2;41;36;l;;;;A15T6R113
8189;Turtle Scale Breastplate;2;42;37;m;;;;T9I9d9h9R238
8200;Big Voodoo Robe;2;43;38;l;;;;I14d9h9R117
8274;Valorous Chestguard;2;51;46;p;;;;S20P3R489
8349;Feathered Breastplate;3;50;45;l;;;;I10P24d19h19R146
8367;Dragonscale Breastplate;3;51;46;m;;;;T10R306X13Y13Z13G13J13!162
9406;Spirewind Fetter;3;35;30;l;;;;S7T11I12R112
9415;Grimlok's Tribal Vestments;3;47;42;c;;p;;T10I5P14d10h29R68
9434;Elemental Raiment;3;41;36;c;;;;d21h21R59X5Y5Z5G5J5
9469;Gahz'rilla Scale Armor;3;48;43;m;;p;;T10P16d11h33R290
9473;Jinxed Hoodoo Skin;3;49;44;l;;p;;S10T20P8R144
9508;Mechbuilder's Overalls;3;31;26;c;;;;T5I12d8h8R48Z5;Engineering (75)
9623;Civinad Robes;3;37;;c;;p;;T7P12d9h26R54
9650;Honorguard Chestpiece;2;55;;m;;p;;S22T3I3R298
10020;Stormcloth Vest;2;45;40;c;;;1972;T8P8d10h58R59
10021;Dreamweave Vest;3;45;40;c;;;;I9P14d18h18R65
10042;Cindercloth Robe;2;45;40;c;;;;F27R59
10328;Scarlet Chestpiece;3;39;34;m;;;163;S8T19R250
10399;Blackened Defias Armor;3;22;17;l;;p;161;S4A3T10R89
10553;Foreman Vest;2;13;8;c;;;;S3R25
10581;Death's Head Vestment;3;40;35;c;;;;T8I8P13d6h18R58
10583;Quillward Harness;3;39;34;l;;;;S8A19R120
10762;Robes of the Lich;3;43;38;c;;p;;T20O14W14R62
10764;Deathchill Armor;3;43;39;m;;p;;T3I9P15d7h20R266
10775;Carapace of Tuten'kash;3;42;40;p;;p;;S10A8T15R373
10806;Vestments of the Atal'ai Prophet;3;55;50;c;;p;;P22d13h13i3R78
10845;Warrior's Embrace;3;54;49;p;;p;;A6T14D8g1.5R567
11604;Dark Iron Plate;3;59;54;p;;p;;T12R817X19
11633;Spiderfang Carapace;3;54;49;p;;p;;S14T14I13d13h13R567
11678;Carapace of Anub'shiah;3;55;50;p;;p;;S11A11T22R577G5
11726;Savage Gladiator Chain;4;57;52;m;;p;1;S16A14T18K1.5R369!252
11747;Flamestrider Robes;3;53;48;l;;p;;T5I4P16d20h20R153X10
11820;Royal Decorated Armor;3;58;53;m;;p;;S9A12T26R344
11924;Robes of the Royal Crown;3;60;55;c;;p;;T19I12P10d18h18i2R85
11926;Deathdealer Breastplate;3;57;52;m;;p;;S8T11K1.5R338
12462;Embrace of the Wind Serpent;4;55;50;c;;p;;I10P30d11h33R86J10
12542;Funeral Pyre Vestment;3;51;46;c;;;;T13I13d9h26R73X10
12603;Nightbrace Tunic;3;61;56;l;;p;;A6T10a50R172X10G10
12609;Polychromatic Visionwrap;3;61;56;c;;p;;T14R87U20
12618;Enchanted Thorium Breastplate;3;63;58;p;;;;S12T26D9R657
12624;Wildthorn Mail;3;54;49;m;;;;T5d11h11H1R322
12628;Demon Forged Breastplate;3;57;52;p;;;;T12R597!287
12641;Invulnerable Mail;4;63;57;m;;;;T20R404!291
12757;Breastplate of Bloodthirst;4;62;;l;;p;;S17A29T20H1R190
12793;Mixologist's Tunic;3;55;50;l;;p;;S18A10T18R158
12895;Breastplate of the Chromatic Flight;4;62;;p;;p;;S20A15T27D6R706X10
12970;General's Ceremonial Plate;3;63;58;p;;pn;;T30R797
12988;Starsight Tunic;3;22;17;l;;;;T4P10R89
13009;Cow King's Hide;3;51;46;l;;;;T10R148X10Y10Z10G10J10
13067;Hydralick Armor;3;54;49;p;;;;S13A8T20R567X10
13080;Widow's Clutch;3;63;58;c;;pn;;T10I24P15R89Z13
13090;Breastplate of the Chosen;3;63;58;m;;pn;;S14A14T14I14P14R370
13110;Wolffear Harness;3;36;31;l;;;;A17T6P3R113
13123;Dreamwalker Armor;3;62;57;m;;;;T17I20P20R365
13168;Plate of the Shaman King;3;60;55;p;;p;;S12T15I14d18h18R627
13314;Alanna's Embrace;4;62;57;c;;p;;T20I20d23h23i5R96
13346;Robes of the Exalted;3;63;58;c;;p;;I8P25d13h40R89
13378;Songbird Blouse;3;58;53;l;;p;;S14A10T22D7R165
13388;The Postmaster's Tunic;3;61;56;c;;p;81;T13I20P10d18h18R87
13394;Skul's Cold Embrace;3;60;55;p;;p;;S19T20D6R627Y10
13535;Coldtouch Phantom Wraps;3;60;55;c;;p;;O20H1R85Y20Z13
13869;Frostweave Tunic;2;51;46;c;;;;I11O24R66
13944;Tombstone Breastplate;3;62;57;l;;p;;S12T12K2R174
14136;Robe of Winter Night;3;57;52;c;;;;I12O40W40R81
14138;Mooncloth Vest;3;60;55;c;;;;I20P19d9h26R85
14150;Robe of Evocation;3;18;13;c;;p;;T6I4P4R35
14152;Robe of the Archmage;4;62;57;c;80;p;;I12d40h40K1R96!368
14153;Robe of the Void;4;62;57;c;100;p;;T10I9d46h46R96!369
14154;Truefaith Vestments;4;62;57;c;10;p;;T14P16d25h73R96!370
14340;Freezing Lich Robes;3;62;57;c;;p;;T19O30R88Y15
14369;Mystic's Wrap;2;23;18;c;;;;A3I7R37
14371;Mystic's Robe;2;23;18;c;;;;A3I7R37
14372;Sanguine Armor;2;28;23;c;;;;T7I6R41
14380;Sanguine Robe;2;28;23;c;;;;T7I6R41
14398;Resilient Tunic;2;33;28;c;;;;A4I11R45
14405;Resilient Robe;2;33;28;c;;;;A4I11R45
14407;Stonecloth Vest;2;39;34;c;;;;S2T2P15R52
14413;Stonecloth Robe;2;39;34;c;;;;S2T2P15R52
14427;Windchaser Wraps;2;49;44;c;;;;T10P17R64
14434;Windchaser Robes;2;49;44;c;;;;T10P17R64
14437;Venomshroud Vest;2;54;49;c;;;;T18P9R70J4
14445;Venomshroud Silk Robes;2;54;49;c;;;;T20P11R70J4
14536;Bonebrace Hauberk;3;61;56;m;;;;I15P4a56R360
14611;Bloodmail Hauberk;3;61;56;m;;p;123;S11T15I15m4g1R360
14624;Deathbone Chestplate;3;61;56;p;;p;124;T16I11D17R637
14626;Necropile Robe;3;61;56;c;;p;122;T22I12P12d15h15R87
14637;Cadaverous Armor;3;61;56;l;;p;121;T10a60g0.5R172
14655;Scorpashi Breastplate;2;49;44;l;;;;A17T8P4R131
14670;Pridelord Armor;2;59;54;l;;;;A24T5R152
14751;Slayer's Surcoat;2;33;28;m;;;;S10A3T5R207
14760;Enduring Breastplate;2;39;34;m;;;;S12T7P3R227
14779;Khan's Chestpiece;2;49;44;m;;;;T17P10R268
14789;Protector Breastplate;2;54;49;m;;;;S4T21P4R293
14835;Tyrant's Chestpiece;2;48;43;p;;;;S16A3T7R463
15045;Green Dragonscale Breastplate;3;52;47;m;;;490;T10d21h10R311J11
15047;Red Dragonscale Breastplate;3;61;56;m;;;;d19h57R360X20
15048;Blue Dragonscale Breastplate;3;57;52;m;;;491;I28d8h8R338Z8
15050;Black Dragonscale Breastplate;3;58;53;m;;;489;T8a50R344X12
15056;Stormshroud Armor;3;57;52;l;;;142;K2g1R163
15059;Living Breastplate;3;60;55;l;;;;T10P25d9h26R169J5
15064;Warbear Harness;3;55;50;l;;;;S11A18T27R158
15066;Ironfeather Breastplate;3;58;53;l;;;144;I12P28d21h21R165
15076;Heavy Scorpid Vest;2;53;48;m;;;;A15T16R288
15141;Onyxia Scale Breastplate;4;62;57;m;;;;S15A15T15I14P14K1R548X9
15413;Ornate Adamantium Breastplate;3;63;;p;;p;;S9T22D10R807
15786;Fernpulse Jerkin;2;59;;l;;p;;T5I8d26h26R152
16413;Knight-Captain's Silk Raiment;3;63;58;c;80;pun;;T20I20K1R89
16417;Knight-Captain's Leather Armor;3;63;58;l;8;pun;;A13T25K1R176
16421;Knight-Captain's Dragonhide Tunic;3;63;58;l;400;pun;;S13A9T14I8d16h16K1R176
16425;Knight-Captain's Chain Hauberk;3;63;58;m;4;pun;;A16T18a26K1R370
16430;Knight-Captain's Plate Chestguard;3;63;58;p;1;pun;;S9A6T25K1R657
16433;Knight-Captain's Lamellar Breastplate;3;63;58;p;2;pun;;S9A8T25K1R657
16443;Field Marshal's Silk Vestments;4;74;60;c;80;pu;;T28I17P6d33h33K1R183
16452;Field Marshal's Dragonhide Breastplate;4;74;60;l;400;pu;;S25A14T19I13d21h21K1R260
16453;Field Marshal's Leather Chestpiece;4;74;60;l;8;pu;;A26T31H1K1R260
16466;Field Marshal's Chain Breastplate;4;74;60;m;4;pu;;A34T28I12K1R520
16473;Field Marshal's Lamellar Chestplate;4;74;60;p;2;pu;;S21T21I20d25h25K1m5R835
16477;Field Marshal's Plate Armor;4;74;60;p;1;pu;;S16A14T33K1R875
16491;Legionnaire's Silk Robes;3;63;58;c;80;pun;341;T20I20K1R89
16504;Legionnaire's Dragonhide Breastplate;3;63;58;l;400;pun;;S13A9T14I8d16h16K1R176
16505;Legionnaire's Leather Hauberk;3;63;58;l;8;pun;347;A13T25K1R176
16513;Legionnaire's Plate Armor;3;63;58;p;1;pun;;S9A6T25K1R657
16522;Legionnaire's Mail Chestpiece;3;63;58;m;40;pun;;T20I20K1R370
16525;Legionnaire's Chain Breastplate;3;63;58;m;4;pun;;A16T18a26K1R370
16535;Warlord's Silk Raiment;4;74;60;c;80;pu;;T28I17P6d33h33K1R183
16541;Warlord's Plate Armor;4;74;60;p;1;pu;;S16A14T33K1R875
16549;Warlord's Dragonhide Hauberk;4;74;60;l;400;pu;;S25A14T19I13d21h21K1R260
16563;Warlord's Leather Breastplate;4;74;60;l;8;pu;;A26T31H1K1R260
16565;Warlord's Chain Chestpiece;4;74;60;m;4;pu;;A34T28I12K1R520
16577;Warlord's Mail Armor;4;74;60;m;40;pu;;S9T35I20d9h9K1R470
16666;Vest of Elements;3;63;58;m;;p;187;T13I20d23h23i2R370
16674;Beaststalker's Tunic;3;63;58;m;;p;186;S8A21T16I13P6R370
16688;Magister's Robes;3;63;58;c;;p;181;T9I28P8d12h12R89
16690;Devout Robe;3;63;58;c;;p;182;T13I24P15d7h20R89
16700;Dreadmist Robe;3;63;58;c;;p;183;T20I21P10i3R89
16706;Wildheart Vest;3;63;58;l;;p;185;T13I20P20d4h11R176
16721;Shadowcraft Tunic;3;63;58;l;;p;184;A26T13P12H0.8R176
16726;Lightforge Breastplate;3;63;58;p;;p;188;S13T21I16P8K0.5R657
16730;Breastplate of Valor;3;63;58;p;;p;189;S15A10T24P12R657
17050;Chan's Imperial Robes;3;52;47;c;;;;T20I10P10R75J5
17568;Knight-Captain's Dreadweave Robe;3;63;58;c;100;pun;;T20I20d16h16R89
17572;Legionnaire's Dreadweave Robe;3;63;58;c;100;pun;;T20I20d16h16R89
17581;Field Marshal's Dreadweave Robe;4;74;60;c;100;pu;;T30I24d32h32R153
17592;Warlord's Dreadweave Robe;4;74;60;c;100;pu;;T30I24d32h32R153
17600;Knight-Captain's Satin Robes;3;63;58;c;10;pun;;T20I20d16h16R89
17605;Field Marshal's Satin Vestments;4;74;60;c;10;pu;;T30I28d33h33m4R183
17612;Legionnaire's Satin Vestments;3;63;58;c;10;pun;342;T20I20d16h16R89
17624;Warlord's Satin Robes;4;74;60;c;10;pu;;T30I28d33h33m4R183
17741;Nature's Embrace;3;51;46;c;;p;;N29L29m8R73
17742;Fungus Shroud Armor;3;51;46;l;;p;;A25T10R148
17922;Lionfur Armor;2;12;7;l;;;;I2R62
18304;Greenroot Mail;2;58;53;m;;p;;I17P9d9h26R313
18312;Energized Chestplate;3;59;54;p;;p;;S13T20I12d15h15R617
18373;Chestplate of Tranquility;3;62;57;l;;p;;T10I20P6d23h23R174
18385;Robe of Everlasting Night;3;62;57;c;;p;;T11I13P5d27h27R88G7
18486;Mooncloth Robe;3;61;56;c;;;;T12I25d9h26R87
18503;Kromcrush's Chestplate;3;62;57;p;;p;;S16T16D10R777
18530;Ogre Forged Hauberk;3;62;57;m;;p;;S8A20T13I8K1R365
18532;Mindsurge Robe;3;62;57;c;;p;;T12I13d7h20m10R88
19156;Flarecore Robe;4;66;60;c;;;;T35d23h23R102X15
19682;Bloodvine Vest;3;65;60;c;;;421;I13d27h27H2R92;Tailoring (300)
19685;Primal Batskin Jerkin;3;65;60;l;;;441;A32T6H1R181;Leatherworking (300)
19688;Blood Tiger Breastplate;3;65;60;l;;;442;S17T17I16P13R181;Leatherworking (300)
19690;Bloodsoul Breastplate;3;65;60;m;;;443;A9T13K2R381
19693;Darksoul Breastplate;3;65;60;p;;;444;T32H1R736;Blacksmithing (300)
19822;Zandalar Vindicator's Breastplate;4;65;;p;1;p;474;S23A15T24D4R828
19825;Zandalar Freethinker's Breastplate;4;65;;p;2;p;475;S19T26I16P7K1R738
19828;Zandalar Augur's Hauberk;4;65;;m;40;p;476;T19I15d34h34K1R416
19834;Zandalar Madcap's Tunic;4;65;;l;8;p;478;T19a44K2R197
19838;Zandalar Haruspex's Tunic;4;65;;l;400;p;479;T15I24P23h33R287
20033;Zandalar Demoniac's Robe;4;65;;c;100;p;481;T35d27h27H1R100
20034;Zandalar Illusionist's Robe;4;65;;c;80;p;482;T23I24d27h27H1R100
20380;Dreamscale Breastplate;4;68;60;m;;;;A15T15I14m4R434J30
20478;Sandstalker Breastplate;3;62;57;m;;;;T13R365J25
20479;Spitfire Breastplate;3;62;57;m;;;;A16I16P15d15h15R365
20530;Robes of Servitude;3;52;;c;;p;;T15I10F23W23R75
20550;Darkrune Breastplate;3;63;58;p;;;;T14g1R657G25
21183;Earthpower Vest;3;66;;c;;p;;I22d25h25K1R93
21331;Conqueror's Breastplate;4;88;60;p;1;p;496;S34A24T38D6R985
21334;Doomcaller's Robes;4;88;60;c;100;p;499;T23I17P7d41h41K1i5R133
21343;Enigma Robes;4;88;60;c;80;p;503;T19I23P7d39h39K1i5R133
21351;Vestments of the Oracle;4;88;60;c;10;p;507;T23I26P15d36h36K1i3R183
21357;Genesis Vest;4;88;60;l;400;p;493;S13A12T24I24P11d28h28K1R253
21364;Deathdealer's Vest;4;88;60;l;8;p;497;S19A37T28H1K1R253
21370;Striker's Hauberk;4;88;60;m;4;p;509;A39T26I15P7d9h9K1R553
21374;Stormcaller's Hauberk;4;88;60;m;40;p;501;S11A10T24I24P11d32h32K1R553
21389;Avenger's Breastplate;4;88;60;p;2;p;505;S23A12T24I24P11d18h18K1R985
21527;Darkwater Robes;4;77;60;c;;p;;T17I17O39R117X30
21663;Robes of the Guardian Saint;4;77;60;c;;p;;T20I22d23h70m7R117
21997;Breastplate of Heroism;4;60;;p;;p;511;S21A13T26H1R684
22009;Darkmantle Tunic;4;60;;l;;p;512;A31T15H2R185
22060;Beastmaster's Tunic;4;60;;m;;p;515;A25T16I13K1R387!585
22069;Sorcerer's Robes;4;60;;c;;p;517;T14I25P9d16h16i5R93
22075;Deathmist Robe;4;60;;c;;p;518;T27I22d12h12K1R93
22083;Virtuous Robe;4;60;;c;;p;514;T21I22P12d14h14m6R93
22089;Soulforge Breastplate;4;60;;p;;p;516;S16T17I17P12d14h14K1R684
22102;Vest of The Five Thunders;4;60;;m;;p;519;S12T17I17P16d14h14K1R387
22113;Feralheart Vest;4;60;;l;;p;513;S16A9T17I17P14d12h12m4R185
22191;Obsidian Mail Tunic;4;72;60;m;;;;a76K1R458!587
22196;Thick Obsidian Breastplate;4;72;60;p;;;;S38T16R814!589
22272;Forest's Embrace;3;52;;l;;p;;I9P8d15h44m6R151
22274;Grizzled Pelt;3;52;;l;;p;;S17A16T13R151
22301;Ironweave Robe;3;63;58;c;190;p;520;T24I15i3R219
22409;Tunic of the Crescent Moon;3;63;58;l;;p;;T14I12P11d15h15K1R176
22416;Dreadnaught Breastplate;4;92;60;p;;p;523;S21T43H2D13g1R1027
22425;Redemption Tunic;4;92;60;p;;p;528;T25I31h59K1m10R1027
22436;Cryptstalker Tunic;4;92;60;m;;p;530;A45T27I15H1K1m4R576
22464;Earthshatter Tunic;4;92;60;m;;p;527;T26I32h59m12R576
22476;Bonescythe Breastplate;4;92;60;l;8;p;524;T29a80H1K2R262
22488;Dreamwalker Tunic;4;92;60;l;;p;521;T29I29P19h66m8R262
22496;Frostfire Robe;4;92;60;c;;p;526;T21I27d47h47H1K1i13R138
22504;Plagueheart Robe;4;92;60;c;;p;529;T27I22d51h51H1K1R138
22512;Robe of Faith;4;92;60;c;;p;525;T26I27P21h64m5R138
22652;Glacial Vest;4;80;60;c;;;;T26d21h21R121Y40
22661;Polar Tunic;4;80;60;l;;;;A18T26R234Y40
22664;Icy Scale Breastplate;4;80;60;m;;;;T24a40R506Y40
22669;Icebane Breastplate;4;80;60;p;;;;S12T24D8R899Y42
22756;Sylvan Vest;3;70;60;c;;;;T15d12h12R98J30
22872;Legionnaire's Plate Hauberk;3;68;60;p;1;pu;537;S21T23K1R706
22874;Legionnaire's Chain Hauberk;3;68;60;m;4;pu;543;A16T13I6K2R398
22876;Legionnaire's Mail Hauberk;3;68;60;m;40;pu;538;S17T18I18K1R398
22877;Legionnaire's Dragonhide Chestpiece;3;68;60;l;400;pu;;S13A12T13I12d15h15K1R218
22879;Legionnaire's Leather Chestpiece;3;68;60;l;8;pu;;T22a34H1K1R248
22884;Legionnaire's Dreadweave Tunic;3;68;60;c;100;pu;541;T20I20d25h25R96
22885;Legionnaire's Satin Tunic;3;68;60;c;10;pu;540;T19I15d21h21m6R156
22886;Legionnaire's Silk Tunic;3;68;60;c;80;pu;542;T18I17P5d21h21K1R156
23272;Knight-Captain's Lamellar Breastplate;3;68;60;p;2;pu;544;S17T18I12d25h25R706
23292;Knight-Captain's Chain Hauberk;3;68;60;m;4;pu;550;A16T13I6K2R398
23294;Knight-Captain's Dragonhide Chestpiece;3;68;60;l;400;pu;;S13A12T13I12d15h15K1R218
23297;Knight-Captain's Dreadweave Tunic;3;68;60;c;100;pu;547;T20I20d25h25R96
23298;Knight-Captain's Leather Chestpiece;3;68;60;l;8;pu;548;T22a34H1K1R248
23300;Knight-Captain's Plate Hauberk;3;68;60;p;1;pu;545;S21T23K1R706
23303;Knight-Captain's Satin Tunic;3;68;60;c;10;pu;;T19I15d21h21m6R156
23305;Knight-Captain's Silk Tunic;3;68;60;c;80;pu;;T18I17P5d21h21K1R156
246060;Inquisition Cuirass;4;98;60;p;2;p;1963;T10I51H3K2q2e1R1090
250487;Sterling Silver Breastplate;2;30;25;m;;;;S7T6d7h7R198
250488;Veteran's Chain Shirt;3;20;15;m;;p;;S7A4T5R184
250489;Guard's Chain Shirt;3;20;15;m;;p;;S4T7D5R184
250490;Protector's Chain Shirt;3;20;15;m;;p;;T7d5h5D3R184
250491;Acolyte's Chain Shirt;3;20;15;m;;p;;T4I5d5h16R184
250492;Crusader's Chain Shirt;3;20;15;m;;p;;S4T5d9h9R184
250518;Veteran's Silvered Chain Shirt;3;27;22;m;;p;;S10A6T7R208
250519;Guard's Silvered Chain Shirt;3;27;22;m;;p;;S6T10D7R208
250520;Protector's Silvered Chain Shirt;3;27;22;m;;p;;T10d7h7D7R208
250521;Acolyte's Silvered Chain Shirt;3;27;22;m;;p;;T6I7d7h22R208
250522;Crusader's Silvered Chain Shirt;3;27;22;m;;p;;S6T7d12h12R208
250540;Shining Mithril Breastplate;2;45;40;p;;;;S14d14h14R437
250595;Enriched Thorium Breastplate;3;62;57;p;;p;;T25d14h14D9R647
250601;Breastplate of Salvation;4;61;56;p;;;;I14P33d14h40R695
252434;Defender's Leather Armor;3;20;15;l;;p;;S7A3T5R118
252435;Totemic Leather Armor;3;20;15;l;;p;;S7T3I3d6h6R85
252450;Defender's Leather Tunic;3;27;22;l;;p;;S6A6T8R149
252451;Totemic Leather Tunic;3;27;22;l;;p;;S8T6I5d7h7R98
252483;Dawn Armor;4;61;56;l;;;;A37H1K1R187
252484;Timbermaw Tunic;4;61;56;l;;;;S33A18K1R187
252490;Brawler's Leather Armor;3;20;15;l;;p;;S5A7T3P3R85
252491;Trapper's Leather Armor;3;20;15;l;;p;;A7T5I3P3R85
252492;Stormrider's Leather Armor;3;20;15;l;;p;;T3I5P3d8h8R85
252493;Wisdom's Leather Armor;3;20;15;l;;p;;T3I5P3d5h15R85
252508;Brawler's Leather Tunic;3;27;22;l;;p;;S6A8T6P5R98
252509;Trapper's Leather Tunic;3;27;22;l;;p;;A8T6I6P5R98
252510;Stormrider's Leather Tunic;3;27;22;l;;p;;T6I6P5d10h10R98
252511;Wisdom's Leather Tunic;3;27;22;l;;p;;T5I6P6d6h18R98
252598;Charged Scorpid Vest;2;57;52;m;;;;I15P14d12h12R307
253901;Filigreed Pristine Gown;3;20;15;c;;p;;T4I5P3d5h13R37
253903;Filigreed Silky Gown;3;20;15;c;;p;;T4I5P3O9R37
253905;Filigreed Flame Gown;3;20;15;c;;p;;T4I5P3F9R37
253907;Filigreed Shadow Gown;3;20;15;c;;p;;T4I5P3W9R37
253909;Filigreed Pearly Gown;3;20;15;c;;p;;T4I5P3C9R37
253911;Filigreed Shining Gown;3;20;15;c;;p;;T4I5P3L9R37
253961;Pristine Gown;3;27;22;c;;p;;T6I7P4d7h20R45
253963;Silky Gown;3;27;22;c;;p;;T6I7P4O13R45
253965;Flame Gown;3;27;22;c;;p;;T6I7P4F13R45
253967;Shadow Gown;3;27;22;c;;p;;T6I7P4W13R45
253969;Pearly Gown;3;27;22;c;;p;;T6I7P4C13R45
253971;Shining Gown;3;27;22;c;;p;;T6I7P4L13R45
270043;Dreamer's Chestguard;3;32;;l;;p;;S10T5P11R106
270118;Cindercloth Gown;3;54;;c;;p;;T16I24R77
270261;Robes of the Disgraced Thane;3;18;13;c;;p;;P4d8h8R35
271098;Golemguard Chest;3;18;13;m;;p;;T6R238
271205;Abomination Bones;3;20;15;m;;p;;S8R184G5
271206;Leftover Abomination Skin;3;20;15;c;;p;;P9W7R37
271212;Bloodied Chestwraps;3;22;17;l;;p;;A7P9R89
272459;Premier Magus Robes;3;60;55;c;80;p;546;T25I10d14h14K0.5R85
272472;Premier Dragonhide Breastplate;3;60;55;l;400;p;382;S11T26I7K0.5R169
272473;Premier Shadowhide Hauberk;3;60;55;l;8;p;522;T26a16K1R169
272479;Premier Mortarplate Armor;3;60;55;p;1;p;281;S11T25K1R627
272487;Premier Mail Chestpiece;3;60;55;m;40;p;2094;T25I11d12h12K0.5R354
272490;Premier Chain Breastplate;3;60;55;m;4;p;361;A14T19I8a14R354
272500;Premier Warlord's Magus Raiment;4;70;60;c;80;p;387;T35I13d19h19K1.1R107
272506;Premier Warlord's Mortarplate Armor;4;70;60;p;1;p;383;S22T35K1.1R792
272514;Premier Warlord's Dragonhide Hauberk;4;70;60;l;400;p;398;S13T39I8K1.1R210
272528;Premier Warlord's Shadowhide Breastplate;4;70;60;l;8;p;393;T39a33K1.1R210
272530;Premier Warlord's Chain Chestpiece;4;70;60;m;4;p;396;A19T35I13a25R446
272542;Premier Warlord's Linked Armor;4;70;60;m;40;p;386;S17T35I11K1.1R446
272548;Premier Felweave Robe;3;60;55;c;100;p;345;T25I9d18h18R85
272560;Premier Warlord's Felweave Robe;4;70;60;c;100;p;391;T35I13d24h24K0.5R107
272564;Premier Satin Vestments;3;60;55;c;10;p;549;T26I11d14h14R85
272576;Premier Warlord's Satin Robes;4;70;60;c;10;p;390;T35I17d22h22R149
272625;Premier Linked Hauberk;3;60;55;m;40;p;301;S11T25I10K0.5R354
272626;Premier Kodohide Chestpiece;3;60;55;l;400;p;539;T26I9P7d11h33R169
272634;Premier Silken Tunic;3;60;55;c;10;p;2072;T25I10P6d9h26R85
272722;Premier Silk Raiment;3;60;55;c;80;p;343;T25I10d14h14K0.5R85
272726;Premier Leather Armor;3;60;55;l;8;p;348;T26a16K1R169
272730;Premier Beasthide Tunic;3;60;55;l;400;p;381;S11T26I7K0.5R169
272734;Premier Chainmail Hauberk;3;60;55;m;4;p;362;A14T19I8a14R354
272739;Premier Plate Chestguard;3;60;55;p;1;p;282;S11T25K1R627
272742;Premier Chevalier Breastplate;3;60;55;p;2;p;2086;S11T25I11K0.5R627
272752;Premier Field Marshal's Silk Vestments;4;70;60;c;80;p;388;T35I13d19h19K1.1R107
272761;Premier Field Marshal's Beasthide Breastplate;4;70;60;l;400;p;397;S13T39I8K1.1R210
272762;Premier Field Marshal's Leather Chestpiece;4;70;60;l;8;p;394;T39a33K1.1R210
272775;Premier Field Marshal's Chainmail Breastplate;4;70;60;m;4;p;395;A19T35I13a25R446
272782;Premier Field Marshal's Chevalier Chestplate;4;70;60;p;2;p;2087;S16T35I13K1.1R792
272786;Premier Field Marshal's Plate Armor;4;70;60;p;1;p;384;S22T35K1.1R792
272800;Premier Dreadweave Robe;3;60;55;c;100;p;346;T25I9d18h18R85
272805;Premier Field Marshal's Dreadweave Robe;4;70;60;c;100;p;392;T35I13d24h24K0.5R107
272816;Premier Voidcloth Robes;3;60;55;c;10;p;344;T26I11d14h14R85
272821;Premier Field Marshal's Voidcloth Vestments;4;70;60;c;10;p;389;T35I17d22h22R149
272852;Premier Luminous Breastplate;3;60;55;p;2;p;401;T26I7d7h22m4R627
273026;Garb of Florid Feathers;3;31;26;l;;p;;A9I15R105
273035;Mana-Warped Chain Shirt;3;32;27;m;;p;;S12T8m3R225
273038;Garb of Fallen Felbark;3;34;29;l;;p;;A9T7I13R110
273044;Violet Sorcerer's Robes;3;32;27;c;;p;2134;I15d9h9R49!698
273331;Premier Field Marshal's Luminous Chestplate;4;70;60;p;2;p;402;T34I14d11h34K0.5m5R792
273340;Premier Warlord's Mail Armor;4;70;60;m;40;p;2095;T35I15d17h17K1.1R446
273348;Premier Warlord's Ringmail Armor;4;70;60;m;40;p;2091;T35I15d10h32K1.1R446
273357;Premier Ringmail Chestpiece;3;60;55;m;40;p;2090;T25I11d7h22K0.5R354
273371;Premier Lunarhide Tunic;3;60;55;l;400;p;2081;T26I11d9h9K0.5R169
273380;Premier Dreamhide Tunic;3;60;55;l;400;p;551;T26I9P7d11h33R169
273384;Premier Wyrmhide Chestpiece;3;60;55;l;400;p;2080;T26I11d9h9K0.5R169
273395;Premier Field Marshal's Lunarhide Breastplate;4;70;60;l;400;p;2078;T35I16d15h15K1.1R210
273403;Premier Field Marshal's Dreamhide Breastplate;4;70;60;l;400;p;2077;T35I13P8d16h46R210
273405;Premier Warlord's Wyrmhide Hauberk;4;70;60;l;400;p;2079;T35I16d15h15K1.1R210
273413;Premier Warlord's Kodohide Hauberk;4;70;60;l;400;p;2076;T35I13P8d16h46R210
273424;Premier Field Marshal's Mooncloth Vestments;4;70;60;c;10;p;2074;T35I15P9d14h42R107
273435;Premier Warlord's Silken Robes;4;70;60;c;10;p;2073;T35I15P9d14h42R107
273448;Premier Mooncloth Robes;3;60;55;c;10;p;2075;T25I10P6d9h26R85
273805;Blackrock Harness;3;26;21;l;;p;;T8a14D4R96
274179;Premier Scalemail Chestpiece;3;60;55;m;40;p;2096;T25I11d12h12K0.5R354
274187;Premier Field Marshal's Flatmail Armor;4;70;60;m;40;p;2089;S17T35I11K1.1R446
274194;Premier Flatmail Hauberk;3;60;55;m;40;p;2088;S11T25I10K0.5R354
274202;Premier Field Marshal's Scalemail Armor;4;70;60;m;40;p;2097;T35I15d17h17K1.1R446
274210;Premier Field Marshal's Linkmail Armor;4;70;60;m;40;p;2093;T35I15d10h32K1.1R446
274219;Premier Linkmail Chestpiece;3;60;55;m;40;p;2092;T25I11d7h22K0.5R354
274230;Premier Scaled Breastplate;3;60;55;p;2;p;2084;S11T25I11K0.5R627
274238;Premier Warlord's Scaled Chestplate;4;70;60;p;2;p;2085;S16T35I13K1.1R792
274244;Premier Lamellar Breastplate;3;60;55;p;2;p;2082;T26I7d7h22m4R627
274252;Premier Warlord's Lamellar Chestplate;4;70;60;p;2;p;2083;T34I14d11h34K0.5m5R792
274428;Dark Golem Breastplate;3;44;39;p;;p;;S5T10y1R471
274611;Robe of the Drowned;3;40;35;c;;p;;T15I11m4R58
274639;Sacrificial Chain Vest;3;47;42;m;;p;;I6P16a34R284
274651;Zealot Plate;3;48;43;p;;p;;S13R509!740
274758;Coldmetal Guard;2;55;50;p;;p;;S19T11R524;Everlook - Friendly
275005;Krol'dok Warplate Chest;3;46;41;p;;p;2135;S10T10D13R490
275708;Ghansurok Hide Tunic;3;61;;l;;p;;A26T11R172J15
276394;Luxurious Smoking Jacket;3;59;54;c;;p;;I18d17h17R84X20
276399;Plate of the Scarlet Bastion;3;60;55;p;;p;;T18d12h35m7R627
276739;Cutthroat Chestguard;3;54;49;m;;p;;T20a32H1R322
276745;Beastbond Robe;3;55;50;c;;p;;I16P16i5R78
276998;Cloudy Gustwoven Harness;2;12;7;l;;;;S2R62
277004;Cloudy Windraveled Jerkin;2;12;7;l;;;;I2R62
277022;Azure Gustwoven Harness;2;12;7;l;;;;S2R62
277028;Azure Windraveled Jerkin;2;12;7;l;;;;I2R62
277056;Al'Aketh Chainmail;2;11;6;m;;;;T2R115
277074;Al'Aketh Vestments;2;11;6;c;;;;T2R21
277213;Dro'zem's Tunic;3;25;20;c;;p;;I9d11h11R43
277237;Inspiring Chestplate;2;45;40;p;;p;;I13P13R437
278207;Ironoak Breastplate;4;65;60;p;;p;;S10T37D11R738
278236;Robe of Withered Boughs;4;65;60;c;;p;;T11I12d30h30H2R100!794
278251;Blightbark Hauberk;4;65;60;m;;p;;T16I14P14d27h27H1.6R416!798
278255;Echoesworn Brigandine;4;68;60;l;;p;;T18I27P20d12h37R205
278275;Cuirass of the Broken Oath;4;70;60;m;;p;;A27T21I18K1.5R446
278296;Aerieguard Breastplate;4;70;60;p;;p;;T18I32P10d17h51R792
278299;Robe of Veiled Stars;4;65;60;c;;p;;T21I13d12h37R100!439
278307;Starshaper Vestments;4;65;60;l;;p;;T15I21d36h36K1R197
278314;Chain of the Dark Elder;4;68;60;m;;p;;S28A19I17d19h19R434
278420;Robe of Unseen Whispers;4;65;55;c;;p;;T18I18P19d17h51R100
278422;Gloomhide Chestguard;4;65;60;m;;p;;I21P15d23h68K1R416
278429;Dreambound Husk;4;72;60;l;;p;;S33A13T21D12R215
278449;Tunic of the Restless;4;70;60;l;;p;;A31T20H1.3R210G10!817
278452;Warplate of Burden;4;72;60;p;;p;;S39A22K1R814!819
278500;Convergence Plate;4;75;60;p;;p;;S26T23I16L24e1.2R846
278509;Vest of the Lightless Sky;4;65;60;l;;p;;S23A18T15H1K1.5R197
278541;Vest of Unshackled Beasts;4;68;60;c;;p;;T13I23d30h30i5R105!834
278544;Wildfang Chainmail;4;68;60;m;;p;;A23T16I22H1R434!835
278608;Demonhide Harness;4;72;60;l;;p;;T23I13P20d15h44K1R215
278662;Garb of Endless Gleam;4;65;60;c;;p;;T26I12d10h29K1R100Z18
278931;Breastplate of the Drowned Moon;4;68;60;m;;p;;T12I23d27h27K1.5R434
278935;Scarletfang Vest;4;68;60;l;;p;;A38H2e1.1R205
278956;Doomseer Breastplate;4;72;60;p;;p;;T13P29d20h59K1R814
278964;Darlissa's Embrace;4;70;60;c;;p;;T19d30h30i6R107!860
278973;Warhide Vest;4;72;60;m;;p;;A29T20I22R458!803
278979;Warden's Resolve;4;72;60;p;;p;;S20T29D10R814
279266;Robes of Fiery Devastation;4;65;60;c;;;;T27I24F26R100
279486;Dynastic Breastplate;4;65;60;p;;p;;S24T21H1.3K1.5R738
279881;Intrepid Explorer's Chainmail;3;42;;m;;p;;A12T8P16R262
280013;Frostfang Mail Vest;3;63;58;m;;p;;T17d13h40m8R370
280016;Spiderchitin Wrap;3;63;58;l;;p;;S18T24R176!175
280027;Crownroar Chestplate;3;63;58;p;;p;;P21d13h40K1R657
280057;Robes of Dark Summons;3;59;54;c;;p;;T14d21h21H1.8R84
280073;Burnished Pridescales;3;61;56;p;;p;;S16T16P19H1R637
280079;Lunarlight Robe;3;57;52;l;;p;;T17P14i6R163
280084;Furbolg Rib Protector;3;57;52;m;;p;;A20T15H1.5R338
280210;Ritualforged Breastplate;4;72;60;m;;p;;S21T21I15d23h23H1R458
280450;Manaflare Robes;4;72;60;c;80;p;2098;T23I16d21h21H1.2K1.1R110J10
280879;Grimstitch Chestpiece;4;72;60;l;8;p;2099;A29T22H1.6K1R215J10
280883;Demonheart Robes;4;72;60;c;100;p;2100;T23I17d21h21H2.1R110J10
280896;Wildstalker's Breastplate;4;72;60;m;4;p;2101;A29T21I17K1R458J10
280902;Breastplate of Glory;4;72;60;p;1;p;2102;S22T23H1.9e1.7R814J10
280908;Chestguard of Glory;4;72;60;p;1;p;2103;S20A7T31H1.1D10R814J10
280912;Robes of Conviction;4;72;60;c;10;p;2104;T22I16P16d13h39K1.1R110J10
280919;Garb of Conviction;4;72;60;c;10;p;2105;T23I17d24h24H1.9R110J10
280928;Justice Breastplate;4;72;60;p;2;p;2106;S19T22I17d15h15e1.6R814J10
280934;Justice Tunic;4;72;60;p;2;p;2107;T21I22d12h37K1.1R814J10
280941;Justice Chestguard;4;72;60;p;2;p;2108;T29I20d16h16D8b2.2R814J10
280950;Spiritcaller Breastplate;4;72;60;m;40;p;2109;T23I22P19d12h37R458J10
280955;Spiritcaller Armor;4;72;60;m;40;p;2110;S22T21I20d13h13K1R458J10
280961;Spiritcaller Embrace;4;72;60;m;40;p;2111;T22I19P10d23h23K1R458J10
280974;Grovekeeper Chestguard;4;72;60;l;400;p;2112;T23I22P19d12h37R215J10
280988;Grovekeeper Armor;4;72;60;l;400;p;2113;S18A13T29D8R215J10!175
280994;Grovekeeper Leathers;4;72;60;l;400;p;2115;S20A22T23I15R215J10
281000;Grovekeeper Vest;4;72;60;l;400;p;2114;T22I19P17d19h19H1.3R215J10
281891;Fishscale Hauberk;2;46;41;m;;;;A11T13P5R254
282008;Wyrmak's Cuirass;3;47;42;p;;p;;S9T21d11h11R499
282027;Scales of the Devourer;3;62;57;m;;p;;S15A14T18d16h16R365
282557;Broken Tooth's Flayed Hide;2;39;34;l;;;;A12T8R109
282633;Mastrogonde's Sinister Gown;3;53;48;c;;p;;T12I12P17W11R76
283480;Cracked Carapace Hauberk;2;15;10;m;;;;A3P3R144
284165;Duskstalker's Hide;2;11;6;l;;;;A2R58
284215;Ancient Lichen Vestments;3;58;53;l;;p;;I16P18d20h20R165
284697;Arcane Charged Robes;2;34;29;c;;;;I9C12R46
286536;Heckler's Hide;2;19;14;l;;;;A5P3R76
286590;Silithid Queen's Husk;3;61;56;p;;p;;T23a24K1R637!947
286639;Ambassador's Bloodrobes;3;38;33;c;;p;;T12P6i4R55
286978;Rotmender's Garb;3;23;18;c;;;2133;I10d4h11R41
286999;Deathcrawler's Chest;3;40;35;l;;;;S7A11T12D5R121
287020;Defias Enforcer's Chest;3;54;49;l;;;2136;S14A22T11R156
287037;Shaper's Robe;3;60;55;c;;;;I15P15d18h18R85!960
288826;Arcanist Robes;4;30;;c;80;n;2138;T9I12P5d11h11R51X5
288837;Felheart Robes;4;30;;c;100;n;2139;T15I10d6h6H0.5R51X5
288843;Robes of Prophecy;4;30;;c;10;n;2140;T10I13P8h11R51X5
288847;Nightslayer Chestpiece;4;30;;l;8;n;2141;S5A14T10K0.5R112X5
288859;Cenarion Vestments;4;30;;l;400;n;2142;T11I12P8h11m1R112X5
288867;Earthfury Vestments;4;30;;l;40;n;2143;T8I13P6h11K0.5R112X5
288871;Giantstalker's Breastplate;4;30;;l;4;n;2144;A13T11I5K0.5R112X5
288879;Lawbringer Chestguard;4;30;;m;2;n;2145;S4T13I10P6h11R238X5
288891;Breastplate of Might;4;30;;m;1;n;2146;S10T14D3b1.4R238X5
]==],
[6] = [==[
2546;Royal Frostmane Girdle;2;13;8;m;;;;I2R73
2851;Copper Chain Belt;2;11;6;m;;;;T1R65
2911;Keller's Girdle;3;23;18;c;;;;T3I8R23
3562;Belt of Vindication;3;29;;l;;p;;A7T3R57
3985;Monogrammed Sash;2;40;35;c;;pu;;T5I10R30
4249;Dark Leather Belt;2;25;20;l;;;;A4T4R48
4262;Gem-studded Leather Belt;3;37;32;l;;;;T8a6R65!75
4264;Barbaric Belt;2;40;35;l;;;;S11R62!76
4328;Spider Belt;2;36;31;c;;;;I8R27!77
4463;Beaded Raptor Collar;2;33;28;c;;;;S6T6R25
4707;Lambent Scale Girdle;2;26;21;m;;;;S5T4R105
4712;Glimmering Mail Girdle;2;29;24;m;;;;S7T2R110
6147;Ratty Old Belt;2;12;7;l;;;;S2R35
6319;Girdle of the Blindwatcher;3;26;21;l;;p;;T5d7h7R54!104
6392;Belt of Arugal;3;28;23;c;;p;;A2I3P5d9h9R26
6398;Emblazoned Belt;2;29;24;l;;;;S7T3R52
6425;Blackforge Girdle;2;44;39;m;;;;A9T9R138
6460;Cobrahn's Grasp;3;22;17;m;;p;;S7A3R107
6468;Deviate Scale Belt;3;23;18;l;;;;S3A5T6R51
6742;Stonefist Girdle;3;36;;m;;p;;S6T5R234
6908;Ghamoo-ra's Bind;3;27;22;c;;p;;T7d8h8R25
6911;Moss Cinch;3;30;25;l;;p;;T5d12R58
7052;Azure Silk Belt;2;35;30;c;;;;T5R26!124
7055;Crimson Silk Belt;2;35;30;c;;;;I7d6h6R26
7061;Earthen Silk Belt;2;39;34;c;;;;P8d6h8R29
7387;Dusky Belt;2;39;34;l;;;;A8T8R61
8116;Heraldic Belt;2;47;42;l;;;;S10T10R71
9405;Girdle of Golem Strength;3;33;28;m;;;;S12D3R128
9636;Swashbuckler Sash;2;45;;c;;p;;S10T9R33
10329;Scarlet Belt;3;37;32;m;;;163;S12T10R136
10403;Blackened Defias Belt;3;22;17;l;;p;161;a18R50
10412;Belt of the Fang;3;21;16;l;;p;162;A3T5R49
10721;Gnomish Harm Prevention Belt;2;43;;l;;;;T6R66!223;Engineering (215)
10768;Boar Champion's Belt;3;42;37;m;;p;;S15T6R147
10771;Deathmage Sash;3;41;36;c;;p;;I15d7h7R33
10798;Atal'alarion's Tusk Ring;3;51;46;p;;p;;S18T8p8R302
11662;Ban'thok Sash;3;54;49;c;;p;;T10I10d12h12H1R43
11686;Girdle of Beastial Fury;3;55;50;l;;p;;S8T10a30D6R89
11703;Stonewall Girdle;3;55;50;p;;p;;S6T12D4R484
11783;Chillsteel Girdle;3;57;52;m;;p;;I16P7d6h18R190Y10
11807;Sash of the Burning Heart;3;58;53;c;;p;;T10I10P10F14R46
11861;Girdle of Reprisal;2;46;;m;;p;;S12R143!19
11866;Nagmara's Whipping Belt;3;55;;l;;p;;S8T14D9R89
12466;Dawnspire Cord;3;53;48;c;;p;;I19d6h18R43
12589;Dustfeather Sash;3;61;56;c;;p;;T10I17d9h9i3R49
12606;Crystallized Girdle;3;61;56;l;;p;;T6I19P6d13h13R97
12634;Chiselbrand Girdle;3;60;55;m;;p;;T6P6a44R199
12978;Stormbringer Belt;3;20;15;m;;;;S5T2R104
13011;Silver-lined Belt;3;27;22;l;;;;I9P4R55
13077;Girdle of Uther;3;57;52;p;;;;S9A9T10I9P10R336
13105;Sutarn's Ring;3;37;32;c;;;;T6I10P6R30
13117;Ogron's Sash;3;42;37;l;;;;S9A9T9R71
13118;Serpentine Sash;3;57;52;l;;;;S9A14T14R92
13134;Belt of the Gladiator;3;49;44;m;;;;S18T7R166
13142;Brigam Girdle;3;63;58;p;;p;;S14T18H1R369
13144;Serenity Belt;3;53;48;c;;;;T7I17R43
13145;Enormous Ogre Belt;3;40;40;p;;;;S12T5P5R164
13252;Cloudrunner Girdle;3;60;55;l;;p;;S13A14R215
13384;Rainbow Girdle;3;58;53;p;;p;;S10A8T10P8d12h12R341
13403;Grimgore Noose;3;60;55;c;;p;;T9I18P10d4h11R48
13502;Handcrafted Mastersmith Girdle;3;63;58;p;;p;;S11A10T10R519
13526;Flamescarred Girdle;3;62;57;l;;p;;T12D5R98X20
13956;Clutch of Andros;3;61;56;c;;p;;T10I19H1R49
13959;Omokk's Girth Restrainer;3;60;;p;;p;;S14T9K1R353!356
13962;Vosh'gajin's Strand;3;60;;l;;p;;T6K1D6g1R95
14025;Mystic's Belt;2;17;12;c;;;;A2P2R17
14414;Stonecloth Belt;2;34;29;c;;;;A3T6P6R26
14426;Silksand Girdle;2;39;34;c;;;;T8P8R29
14446;Venomshroud Belt;2;48;43;c;;;;T10P8R35J5
14454;Highborne Cord;2;53;48;c;;;;A5T9I12R39
14502;Frostbite Girdle;3;62;57;l;;p;;S3A15T15R98Y10
14553;Sash of Mercy;4;61;56;l;;;;T14P12d18h53R105
14614;Bloodmail Belt;3;61;56;m;;p;123;S12A12T11I9R202
14620;Deathbone Girdle;3;61;56;p;;p;124;T15I11D9R358
14636;Cadaverous Belt;3;61;56;l;;p;121;T12a40g0.5R97
14652;Scorpashi Sash;2;45;40;l;;;;S4A10T7R68
14661;Keeper's Cord;2;49;44;l;;;;S6I7P9R74
14755;Slayer's Sash;2;28;23;m;;;;S6T4R108
14793;Protector Waistband;2;50;45;m;;;;A10T10P4R154
14856;Vanguard Girdle;2;54;49;p;;;;T8P9R290
15791;Turquoise Sash;2;58;;c;;p;;A6I15P6R42
16367;Knight-Captain's Silk Sash;3;60;55;c;80;pun;;T10I17P10R48
16398;Knight-Captain's Leather Belt;3;60;55;l;8;pun;;S9A15T14R95
16399;Knight-Captain's Dragonhide Girdle;3;60;55;l;400;pun;;S5T10I15P8R95
16400;Knight-Captain's Chain Girdle;3;60;55;m;4;pun;;A14T15I9R199
16407;Knight-Captain's Plate Girdle;3;60;55;p;1;pun;;S19A6T8P6R353
16411;Knight-Captain's Lamellar Cinch;3;60;55;p;2;pun;;S9T15I10P9R353
16439;Marshal's Silk Sash;4;65;60;c;80;pun;;T15I23P15R56
16447;Marshal's Dragonhide Waistguard;4;65;60;l;400;pun;;T18I25P10R111
16458;Marshal's Leather Cinch;4;65;60;l;8;pun;;S26A15T11R111
16464;Marshal's Chain Girdle;4;65;60;m;4;pun;;S5A18T18I18R234
16470;Marshal's Lamellar Belt;4;65;60;p;2;pun;;S8A8T16I16P16R415
16482;Marshal's Plate Girdle;4;65;60;p;1;pun;;S25A12T15R415
16488;Legionnaire's Silk Belt;3;60;55;c;80;pun;;T10I17P10R48
16495;Legionnaire's Dragonhide Waistband;3;60;55;l;400;pun;;S5T10I15P8R95
16500;Legionnaire's Leather Girdle;3;60;55;l;8;pu;;S9A15T14R95
16511;Legionnaire's Plate Cinch;3;60;55;p;1;pun;;S19A6T8P6R353
16520;Legionnaire's Mail Cinch;3;60;55;m;40;pun;;S7T11I17P4R199
16529;Legionnaire's Chain Girdle;3;60;55;m;4;pun;;A14T15I9R199
16537;General's Silk Sash;4;65;60;c;80;pun;;T15I23P15R56
16547;General's Plate Girdle;4;65;60;p;1;pun;;S25A12T15R415
16556;General's Dragonhide Belt;4;65;60;l;400;pun;;T18I25P10R111
16557;General's Leather Girdle;4;65;60;l;8;pun;;S26A15T11R111
16572;General's Chain Girdle;4;65;60;m;4;pun;;S5A18T18I18R234
16575;General's Mail Waistband;4;65;60;m;40;pun;;S5T15I25P10R234
16673;Cord of Elements;3;58;53;m;;;187;S9T6I17P7i2R193
16680;Beaststalker's Belt;3;58;53;m;;;186;S8A10T6I9P11R193
16685;Magister's Belt;3;58;53;c;;;181;T6I21d7h7i1R46
16696;Devout Belt;3;58;53;c;;;182;T4I20P9d4h11R46
16702;Dreadmist Belt;3;58;53;c;;;183;T10I14P9d9h9i1R46
16713;Shadowcraft Belt;3;58;53;l;;;184;S9A14T10P11R93
16716;Wildheart Belt;3;58;53;l;;;185;T9I17P10d4h11R93
16723;Lightforge Belt;3;58;53;p;;;188;S10T9I15d7h7H0.5R341
16736;Belt of Valor;3;58;53;p;;;189;S14A7T12P4D6R341
16975;Warsong Sash;3;27;;c;;p;;T4d11h11R25
16989;Fiery Chain Girdle;4;59;54;m;;;;T10I9P8R214X24
17565;Knight-Captain's Dreadweave Belt;3;60;55;c;100;pun;;T10I17P10R48
17574;Legionnaire's Dreadweave Belt;3;60;55;c;100;pun;;T10I17P10R48
17585;Marshal's Dreadweave Sash;4;65;60;c;100;pun;;T15I23P15R56
17589;General's Dreadweave Belt;4;65;60;c;100;pun;;T15I23P15R56
17597;Knight-Captain's Satin Cord;3;60;55;c;10;pun;;T10I17P10R48
17609;Marshal's Satin Sash;4;65;60;c;10;pun;;T15I23P15R56
17614;Legionnaire's Satin Sash;3;60;55;c;10;pun;;T10I17P10R48
17621;General's Satin Cinch;4;65;60;c;10;pun;;T15I23P15R56
17750;Chloromesh Girdle;3;51;46;c;;p;;T6R41J20
17755;Satyrmane Sash;3;50;45;c;;p;;T7I10d14h14R40G10
18104;Feralsurge Girdle;3;63;58;m;;p;;S9I11m8R208
18327;Whipvine Cord;3;59;54;c;;p;;I9d10h29m6R47
18391;Eyestalk Cord;3;62;57;l;;p;;T9I18d10h31R98
18393;Warpwood Binding;3;61;56;m;;p;;A13T9I6K1R202
18405;Belt of the Archmage;4;62;57;c;;;;T10I16d20h20K1R54
18504;Girdle of Insight;3;62;57;l;;;;T9I23d15h15R98
18505;Mugger's Belt;3;62;57;l;;p;;T15K1R98!272
18676;Sash of the Windreaver;3;62;57;m;;;;T6I7P7N30R205
18702;Belt of the Ordained;3;60;55;p;;;;T11I14d11h33R353
18721;Barrage Girdle;3;61;56;m;;p;;T8I8P6d23h23R202
18740;Thuzadin Sash;3;61;56;c;;p;;T11I12P11d12h12R49
19043;Heavy Timbermaw Belt;3;58;53;m;;;;T9a42R193
19044;Might of the Timbermaw;3;58;53;l;;;;S21A14T9R93
19047;Wisdom of the Timbermaw;3;58;53;c;;;;I14P9d11h31R46
19051;Girdle of the Dawn;3;58;53;p;;;;S21T9R341
19087;Frostwolf Plate Belt;3;60;55;p;;p;;S18A7T8R353Y5;Frostwolf Clan - Honored
19088;Frostwolf Mail Belt;3;60;55;m;;p;;A12T12I12R199Y5;Frostwolf Clan - Honored
19089;Frostwolf Leather Belt;3;60;55;l;;p;;S11A10T15R95Y5;Frostwolf Clan - Honored
19090;Frostwolf Cloth Belt;3;60;55;c;;p;;T11I10d18h18R48Y5;Frostwolf Clan - Honored
19091;Stormpike Plate Girdle;3;60;55;p;;p;;S18A7T8R353Y5;Stormpike Guard - Honored
19092;Stormpike Mail Girdle;3;60;55;m;;p;;A12T12I12R199Y5;Stormpike Guard - Honored
19093;Stormpike Leather Girdle;3;60;55;l;;p;;S11A10T15R95Y5;Stormpike Guard - Honored
19094;Stormpike Cloth Girdle;3;60;55;c;;p;;T11I10d18h18R48Y5;Stormpike Guard - Honored
19149;Lava Belt;4;66;60;l;;;;T15R223X26
19162;Corehound Belt;4;70;60;l;;;;I16d21h62R118X12
19163;Molten Belt;4;70;60;l;;;;A28T16R118X12
19392;Girdle of the Fallen Crusader;4;77;60;p;;p;;S20A10T15I17P13R488
19823;Zandalar Vindicator's Belt;4;61;;p;1;p;474;S25T10K1R391
19826;Zandalar Freethinker's Belt;4;61;;p;2;p;475;S16A10T16I12h26R391
19829;Zandalar Augur's Belt;4;61;;m;40;p;476;T10I21d12h12m4R221
19832;Zandalar Predator's Belt;4;61;;m;4;p;477;A20T12I12P9H1R221
19839;Zandalar Haruspex's Belt;4;61;;l;400;p;479;T10I21P12h15R165
19842;Zandalar Confessor's Bindings;4;61;;c;10;p;480;T12I20P12h26R53
20041;Highlander's Plate Girdle;3;63;58;p;;pu;467;S17T10K1R369;The League of Arathor - Honored, The League of Arathor - Honored
20042;Highlander's Lamellar Girdle;3;63;58;p;;pu;468;S15T6I10K1R369;The League of Arathor - Honored, The League of Arathor - Honored
20043;Highlander's Chain Girdle;3;63;58;m;;pu;469;T10a34K1R208;The League of Arathor - Honored, The League of Arathor - Honored
20044;Highlander's Mail Girdle;3;63;58;m;;pu;470;T10I17K1R208;The League of Arathor - Honored
20045;Highlander's Leather Girdle;3;63;58;l;;pu;471;T7a34K1R159;The League of Arathor - Honored, The League of Arathor - Honored
20046;Highlander's Lizardhide Girdle;3;63;58;l;;pu;472;T7I17K1R159;The League of Arathor - Honored, The League of Arathor - Honored
20047;Highlander's Cloth Girdle;3;63;58;c;;pu;473;T7I6d14h14K1R150;The League of Arathor - Honored, The League of Arathor - Honored
20088;Highlander's Chain Girdle;3;53;48;m;;pu;;T8a20K1R178;The League of Arathor - Honored, The League of Arathor - Honored
20089;Highlander's Chain Girdle;3;43;40;m;;pu;;T6a8K1R149;The League of Arathor - Honored, The League of Arathor - Honored
20090;Highlander's Chain Girdle;3;33;28;l;;pu;;T5a24R61;The League of Arathor - Honored, The League of Arathor - Honored
20097;Highlander's Cloth Girdle;3;53;48;c;;pu;;T6I5d9h9K1R113;The League of Arathor - Honored, The League of Arathor - Honored
20098;Highlander's Cloth Girdle;3;43;38;c;;pu;;T4I4d14h14R105;The League of Arathor - Honored, The League of Arathor - Honored
20099;Highlander's Cloth Girdle;3;33;28;c;;pu;;T4I3d11h11R88;The League of Arathor - Honored, The League of Arathor - Honored
20103;Highlander's Lizardhide Girdle;3;53;48;l;;pu;;T6I10K1R136;The League of Arathor - Honored, The League of Arathor - Honored
20104;Highlander's Lizardhide Girdle;3;43;38;l;;pu;;T4I15R113;The League of Arathor - Honored, The League of Arathor - Honored
20105;Highlander's Lizardhide Girdle;3;33;28;l;;pu;;T4I12R91;The League of Arathor - Honored, The League of Arathor - Honored
20106;Highlander's Lamellar Girdle;3;53;48;p;;pu;;S11T4I8K1R313;The League of Arathor - Honored, The League of Arathor - Honored
20107;Highlander's Lamellar Girdle;3;43;40;p;;pu;;S12T6I6R236;The League of Arathor - Honored, The League of Arathor - Honored
20108;Highlander's Lamellar Girdle;3;33;28;m;;pu;;S11T4I5R128;The League of Arathor - Honored, The League of Arathor - Honored
20115;Highlander's Leather Girdle;3;53;48;l;;pu;;T6a20K1R136;The League of Arathor - Honored, The League of Arathor - Honored
20116;Highlander's Leather Girdle;3;43;38;l;;pu;;T4a30R113;The League of Arathor - Honored, The League of Arathor - Honored
20117;Highlander's Leather Girdle;3;33;28;l;;pu;;T4a24R91;The League of Arathor - Honored, The League of Arathor - Honored
20118;Highlander's Mail Girdle;3;53;48;m;;pu;;T8I10K1R178;The League of Arathor - Honored
20119;Highlander's Mail Girdle;3;43;40;m;;pu;;T6I15R149;The League of Arathor - Honored
20120;Highlander's Mail Girdle;3;33;28;l;;pu;;T5I12R61;The League of Arathor - Honored
20124;Highlander's Plate Girdle;3;53;48;p;;pu;;S10T8K1R313;The League of Arathor - Honored, The League of Arathor - Honored
20125;Highlander's Plate Girdle;3;43;40;p;;pu;;S15T6R236;The League of Arathor - Honored, The League of Arathor - Honored
20126;Highlander's Plate Girdle;3;33;28;m;;pu;;S12T5R128;The League of Arathor - Honored, The League of Arathor - Honored
20150;Defiler's Chain Girdle;3;63;58;m;;pu;483;T10a34K1R208;The Defilers - Honored, The Defilers - Honored
20151;Defiler's Chain Girdle;3;53;48;m;;pu;;T8a20K1R178;The Defilers - Honored, The Defilers - Honored
20152;Defiler's Chain Girdle;3;33;28;l;;pu;;T5a24R61;The Defilers - Honored, The Defilers - Honored
20153;Defiler's Chain Girdle;3;43;40;m;;pu;;T6a8K1R149;The Defilers - Honored, The Defilers - Honored
20163;Defiler's Cloth Girdle;3;63;58;c;;pu;485;T7I6d14h14K1R150;The Defilers - Honored, The Defilers - Honored
20164;Defiler's Cloth Girdle;3;33;28;c;;pu;;T4I3d11h11R88;The Defilers - Honored, The Defilers - Honored
20165;Defiler's Cloth Girdle;3;53;48;c;;pu;;T6I5d9h9K1R113;The Defilers - Honored, The Defilers - Honored
20166;Defiler's Cloth Girdle;3;43;38;c;;pu;;T4I4d14h14R105;The Defilers - Honored, The Defilers - Honored
20171;Defiler's Lizardhide Girdle;3;63;58;l;;pu;488;T7I17K1R159;The Defilers - Honored, The Defilers - Honored
20172;Defiler's Lizardhide Girdle;3;33;28;l;;pu;;T4I12R91;The Defilers - Honored, The Defilers - Honored
20173;Defiler's Lizardhide Girdle;3;43;38;l;;pu;;T4I15R113;The Defilers - Honored, The Defilers - Honored
20174;Defiler's Lizardhide Girdle;3;53;48;l;;pu;;T6I10K1R136;The Defilers - Honored, The Defilers - Honored
20177;Defiler's Lamellar Girdle;3;63;58;p;;pun;;S15T6I10K1R369;The Defilers - Honored
20178;Defiler's Lamellar Girdle;3;33;28;m;;pun;;S11T4I5R128;The Defilers - Honored
20179;Defiler's Lamellar Girdle;3;53;48;p;;pun;;S11T4I8K1R313;The Defilers - Honored
20180;Defiler's Lamellar Girdle;3;43;40;p;;pun;;S12T6I6R236;The Defilers - Honored
20190;Defiler's Leather Girdle;3;63;58;l;;pu;486;T7a34K1R159;The Defilers - Honored, The Defilers - Honored
20191;Defiler's Leather Girdle;3;33;28;l;;pu;;T4a24R91;The Defilers - Honored, The Defilers - Honored
20192;Defiler's Leather Girdle;3;43;38;l;;pu;;T4a30R113;The Defilers - Honored, The Defilers - Honored
20193;Defiler's Leather Girdle;3;53;48;l;;pu;;T6a20K1R136;The Defilers - Honored, The Defilers - Honored
20195;Defiler's Mail Girdle;3;63;58;m;;pu;484;T10I17K1R208;The Defilers - Honored, The Defilers - Honored
20196;Defiler's Mail Girdle;3;53;48;m;;pu;;T8I10K1R178;The Defilers - Honored, The Defilers - Honored
20197;Defiler's Mail Girdle;3;33;28;l;;pu;;T5I12R61;The Defilers - Honored, The Defilers - Honored
20198;Defiler's Mail Girdle;3;43;40;m;;pu;;T6I15R149;The Defilers - Honored, The Defilers - Honored
20204;Defiler's Plate Girdle;3;63;58;p;;pu;487;S17T10K1R369;The Defilers - Honored, The Defilers - Honored
20205;Defiler's Plate Girdle;3;53;48;p;;pu;;S10T8K1R313;The Defilers - Honored, The Defilers - Honored
20206;Defiler's Plate Girdle;3;43;40;p;;pu;;S15T6R236;The Defilers - Honored, The Defilers - Honored
20207;Defiler's Plate Girdle;3;33;28;m;;pu;;S12T5R128;The Defilers - Honored, The Defilers - Honored
20213;Belt of Shrunken Heads;3;70;;p;;p;;S23A7T11R408
20215;Belt of Shriveled Heads;3;70;;m;;p;;A11T18I11P7R230
20216;Belt of Preserved Heads;3;70;;l;;p;;S14A15T11H1R108
20217;Belt of Tiny Heads;3;70;;c;;p;;T13I17m7R55
20539;Runed Stygian Belt;3;63;58;c;;;;T10W11R50G20
21582;Grasp of the Old God;4;88;60;c;;p;;T15I19h59m7R75
21586;Belt of Never-ending Agony;4;88;60;l;;p;;T20a64H1K1R142
21598;Royal Qiraji Belt;4;81;60;p;;p;;S13A13T22D8y1R512
21606;Belt of the Fallen Emperor;4;81;60;p;;p;;S17A13T17I18h35R512
21607;Grasp of the Fallen Emperor;4;81;60;m;;p;;S13A12T17I17d19h19m5R288
21609;Regenerating Belt of Vek'nilash;4;81;60;l;;p;;T16I18P13h55R133
21994;Belt of Heroism;3;65;;p;;p;511;S15A9T12D7R380
22002;Darkmantle Belt;3;65;;l;;p;512;S10A17T13R102
22010;Beastmaster's Belt;3;65;;m;;p;515;A16T16I10R214
22062;Sorcerer's Belt;3;65;;c;;p;517;T12I14P7d14h14R52
22070;Deathmist Belt;3;65;;c;;p;518;T16I16d12h12R52
22078;Virtuous Belt;3;65;;c;;p;514;T12I13P12d12h12R52
22086;Soulforge Belt;3;65;;p;;p;516;S10T11I11d12h12m4R380
22098;Cord of The Five Thunders;3;65;;m;;p;519;S10T11I11d12h12m4R214
22106;Feralheart Belt;3;65;;l;;p;513;S6A7T9I12P8d7h7R102
22195;Light Obsidian Belt;3;68;60;m;;;;a32K1R224U5
22197;Heavy Obsidian Belt;3;68;60;p;;;;S25R397U5
22207;Sash of the Grand Hunt;3;60;55;m;;p;;A15T14I6R199!423
22232;Marksman's Girdle;3;61;56;m;;p;;A21H1m2R202
22242;Verek's Leash;3;56;51;m;;p;;S8A7T8I8d11h11R187
22306;Ironweave Belt;3;61;56;c;190;p;520;T17I11i3R139
22325;Belt of the Trickster;3;61;56;l;;p;;A22T9R97
22422;Dreadnaught Waistguard;4;88;60;p;;p;523;S20T26D9b3R554
22431;Redemption Girdle;4;88;60;p;;p;528;T19I29h40m5R554
22442;Cryptstalker Girdle;4;88;60;m;;p;530;A23T22I12H1K1m3R311
22470;Earthshatter Girdle;4;88;60;m;;p;527;T18I25h42m7R311
22482;Bonescythe Waistguard;4;88;60;l;8;p;524;S23A24T20K1R142
22494;Dreamwalker Girdle;4;88;60;l;;p;521;T14I23P13h51m4R142
22502;Frostfire Belt;4;88;60;c;;p;526;T19I21P10d28h28H1R75
22510;Plagueheart Belt;4;88;60;c;;p;529;T23I12d34h34K1R75
22518;Belt of Faith;4;88;60;c;;p;525;T18I23P17h48R75
22761;Bramblewood Belt;3;70;60;l;;;;T14R108J15
246059;Inquisition Cord;4;98;60;p;2;p;1963;T18I36K2e1R613
250513;Veteran's Chain Belt;3;17;12;m;;p;;S4A3T4R98
250514;Guard's Chain Belt;3;17;12;m;;p;;S4T4D3R98
250515;Protector's Chain Belt;3;17;12;m;;p;;T4d5h5D2R98
250516;Acolyte's Chain Belt;3;17;12;m;;p;;T3I4d3h9R98
250517;Crusader's Chain Belt;3;17;12;m;;p;;S3T4d5h5R98
250556;Officer's Belt;3;35;30;m;;p;;S10A6T7R132
250557;Sentinel's Belt;3;35;30;m;;p;;S6T10D7R132
250558;Warder's Belt;3;35;30;m;;p;;T10d7h7D7R132
250559;Prefect's Belt;3;35;30;m;;p;;T6I7d7h22R132
250560;Justicar's Belt;3;35;30;m;;p;;S6T7d12h12R132
250571;Officer's Waistguard;3;55;50;p;;p;;S14A10T13R324
250572;Sentinel's Waistguard;3;55;50;p;;p;;S13T14D10R324
250573;Warder's Waistguard;3;55;50;p;;p;;T14d15h15D10R324
250574;Prefect's Waistguard;3;55;50;p;;p;;T13I10d10h30R324
250575;Justicar's Waistguard;3;55;50;p;;p;;S10T13d16h16R324
252428;Brawler's Leather Belt;3;17;12;l;;p;;S4A4T3R45
252429;Trapper's Leather Belt;3;17;12;l;;p;;A4T4I3R45
252430;Defender's Leather Belt;3;17;12;l;;p;;S4T4R74
252431;Totemic Leather Belt;3;17;12;l;;p;;S4T3d4h4R45
252432;Stormrider's Leather Belt;3;17;12;l;;p;;T3I4d4h4R45
252433;Wisdom's Leather Belt;3;17;12;l;;p;;T3I4d3h8R45
252459;Prowler's Leather Belt;3;35;30;l;;p;;S9A6T6I4R63
252460;Warden's Leather Belt;3;35;30;l;;p;;S6A6T9R101
252461;Skirmisher's Leather Belt;3;35;30;l;;p;;S9T6I4d7h7R63
252473;Prowler's Leather Waistguard;3;55;50;l;;p;;S14A12T10R89
252474;Skulker's Leather Waistguard;3;55;50;l;;p;;S12A14T10R89
252475;Warden's Leather Waistguard;3;55;50;l;;p;;S12T14R191
252476;Skycaller's Leather Waistguard;3;55;50;l;;p;;T10I12d16h16R89
252477;Mender's Leather Waistguard;3;55;50;l;;p;;T10I12d10h30R89
252520;Skulker's Leather Belt;3;35;30;l;;p;;S6A9T6P4R63
252521;Stalker's Leather Belt;3;35;30;l;;p;;A9T6I6P4R63
252522;Skycaller's Leather Belt;3;35;30;l;;p;;T6I6P4d10h10R63
252523;Mender's Leather Belt;3;35;30;l;;p;;T4I6P6d6h19R63
252544;Tooled Leather Belt;2;52;47;l;;;;I11P8d9h9R77
252575;Charged Scorpid Belt;2;51;46;m;;;;I10P8d8h8R156
252588;Stalker's Mail Belt;3;55;50;m;;p;;A14T12I10R184
252589;Skycaller's Mail Belt;3;55;50;m;;p;;T10I12d16h16R184
252590;Skirmisher's Mail Belt;3;55;50;m;;p;;S14T10d15h15R184
252591;Mender's Mail Belt;3;55;50;m;;p;;T10I12d10h30R184
253885;Novice Arcanist's Sash;3;15;10;c;;p;;T3I3d4h4R17
253887;Novice Ardent's Sash;3;15;10;c;;p;;I3P3d2h6R17
253925;Pristine Sash;3;22;17;c;;p;;T5I4d4h11R22
253927;Silky Sash;3;22;17;c;;p;;T5I4O7R22
253929;Flame Sash;3;22;17;c;;p;;T5I4F7R22
253931;Shadow Sash;3;22;17;c;;p;;T5I4W7R22
253933;Pearly Sash;3;22;17;c;;p;;T5I4C7R22
253935;Shining Sash;3;22;17;c;;p;;T5I4L7R22
254037;Gilded Cord;3;45;40;c;;p;;T8I8P6d8h22R37
254039;Frothing Cord;3;45;40;c;;p;;T8I8P6O14R37
254041;Fiery Cord;3;45;40;c;;p;;T8I8P6F14R37
254043;Black Cord;3;45;40;c;;p;;T8I8P6W14R37
254045;Golden Cord;3;45;40;c;;p;;T8I8P6C14R37
254047;Radiant Cord;3;45;40;c;;p;;T8I8P6L14R37
254081;Gilded Waistcord;3;52;47;c;;p;;T12I9d10h29R42
254083;Frothing Waistcord;3;52;47;c;;p;;T12I9O19R42
254085;Fiery Waistcord;3;52;47;c;;p;;T12I9F19R42
254087;Black Waistcord;3;52;47;c;;p;;T12I9W19R42
254089;Golden Waistcord;3;52;47;c;;p;;T12I9C19R42
254091;Radiant Waistcord;3;52;47;c;;p;;T12I9L19R42
260179;Barkwoven Belt;2;52;;l;;p;;P11d13h13R77
260182;Elunar Belt;2;52;;l;;p;;P11d13h13R77
260184;Cliff Walker's Cinch;3;55;;p;;p;;S17A8T9R324
260828;SAF-T Nitro Boosts;2;60;55;c;;;;R44!657
260829;EZ-Thro Magnetic Displacer;2;60;55;c;;;;R44!658
270230;Kindlegem Girdle;3;18;13;m;;p;;T7R100
271201;Atrophic Girdle;3;20;15;m;;p;;S3T7R104
271210;Tuskwrap Belt;3;21;16;c;;p;;P5d6h6R22
272187;Thornplated Cord;3;43;1;p;;p;;T9I9P9R236
272393;Magician's Cord;4;60;60;c;190;p;;T12I24d19h19R52
272394;Penitent's Cinch;4;60;60;c;10;p;;T14P24d8h23R52
272395;Assassin's Waistguard;4;60;60;l;8;p;;A21T11H2R104
272396;Shifter's Belt;4;60;60;l;400;p;;S14A24T11R104
272397;Ranger's Belt;4;60;60;m;4;p;;A24T11I14R217
272398;Caretaker's Cord;4;60;60;l;400;p;;T14P24d8h23R104
272399;Stormseeker's Girdle;4;60;60;m;40;p;;T11I24d16h16R217
272401;Elunite Cord;4;60;60;l;400;p;;T11I24d16h16R104
272402;Prophet's Waistcord;4;60;60;m;40;p;;T14P24d8h23R217
272403;Valiant's Waistguard;4;60;60;p;1;p;;S14A24T11R385
272404;Vindicator's Belt;4;60;60;p;2;p;;S24T11d16h16R385
272405;Redeemer's Waistcord;4;60;60;p;2;p;;T24d8h23K1R385
272410;Windseeker's Belt;4;60;60;m;40;p;;S24T11d16h16R217
272456;Premier Magus Belt;3;60;55;c;80;p;;T20I10d8h8R48
272463;Premier Dragonhide Waistband;3;60;55;l;400;p;;S11A6T19I5R95
272468;Premier Shadowhide Girdle;3;60;55;l;8;p;;S7A12T19R95
272494;Premier Chain Girdle;3;60;55;m;4;p;;A12T19I7R199
272502;Premier Legionnaire's Magus Sash;4;68;60;c;80;p;;T27I15d14h14R59
272512;Premier Legionnaire's Mortarplate Girdle;4;68;60;p;1;p;;S17A10T27R433
272521;Premier Legionnaire's Dragonhide Belt;4;68;60;l;400;p;;S14A10T27I8R115
272522;Premier Legionnaire's Shadowhide Girdle;4;68;60;l;8;p;;S10A17T27R115
272537;Premier Legionnaire's Chain Girdle;4;68;60;m;4;p;;A17T27I10R244
272540;Premier Legionnaire's Linked Waistband;4;68;60;m;40;p;;S15T27I12R244
272550;Premier Felweave Belt;3;60;55;c;100;p;;T19I13d7h7R48
272557;Premier Legionnaire's Felweave Belt;4;68;60;c;100;p;;T27I17d12h12R59
272566;Premier Satin Sash;3;60;55;c;10;p;;T19I13d7h7R48
272573;Premier Legionnaire's Satin Cinch;4;68;60;c;10;p;;T27I17d11h11R59
272700;Premier Silk Sash;3;60;55;c;80;p;;T20I10d8h8R48
272710;Premier Leather Belt;3;60;55;l;8;p;;S7A12T19R95
272711;Premier Beasthide Girdle;3;60;55;l;400;p;;S11A6T19I5R95
272712;Premier Chainmail Girdle;3;60;55;m;4;p;;A12T19I7R199
272720;Premier Chevalier Cinch;3;60;55;p;2;p;;S12T19I7R353
272748;Premier Knight-Captain's Silk Sash;4;68;60;c;80;p;;T27I15d14h14R59
272756;Premier Knight-Captain's Beasthide Waistguard;4;68;60;l;400;p;;S14A10T27I8R115
272767;Premier Knight-Captain's Leather Cinch;4;68;60;l;8;p;;S10A17T27R115
272773;Premier Knight-Captain's Chainmail Girdle;4;68;60;m;4;p;;A17T27I10R244
272779;Premier Knight-Captain's Chevalier Belt;4;68;60;p;2;p;;S17T27I10R433
272791;Premier Knight-Captain's Plate Girdle;4;68;60;p;1;p;;S17A10T27R433
272797;Premier Dreadweave Belt;3;60;55;c;100;p;;T19I13d7h7R48
272809;Premier Knight-Captain's Dreadweave Sash;4;68;60;c;100;p;;T27I17d12h12R59
272813;Premier Voidcloth Cord;3;60;55;c;10;p;;T19I13d7h7R48
272825;Premier Knight-Captain's Voidcloth Sash;4;68;60;c;10;p;;T27I17d11h11R59
273023;Saltscale Girdle;3;31;26;m;;p;;S9I9R124
273039;Blightleaf Rope;3;34;29;c;;p;;I10d7h7p5R28
273041;Slitherwrap Girdle;3;33;28;l;;p;;A9T6R61!697
273089;Slither Cord;3;22;17;c;;p;;m3R22!704
273324;Premier Mortarplate Girdle;3;60;55;p;1;p;;S12A7T19R353
273325;Premier Plate Girdle;3;60;55;p;1;p;;S12A7T19R353
273328;Premier Knight-Captain's Luminous Belt;4;68;60;p;2;p;;T27I11d8h25m4R433
273338;Premier Legionnaire's Mail Waistband;4;68;60;m;40;p;;T29I19d14h14R244
273346;Premier Legionnaire's Ringmail Waistband;4;68;60;m;40;p;;T27I12P11d7h23R244
273352;Premier Linked Girdle;3;60;55;m;40;p;;S12T19I8R199
273362;Premier Ringmail Girdle;3;60;55;m;40;p;;T19I8P8d5h15R199
273366;Premier Luminous Cinch;3;60;55;p;2;p;;T19I7d4h13m4R353
273367;Premier Kodohide Waistband;3;60;55;l;400;p;;T19I10P8d4h11R95
273369;Premier Lunarhide Girdle;3;60;55;l;400;p;;T20I10d7h7R95
273372;Premier Mail Girdle;3;60;55;m;40;p;;T20I9d9h9R199
273378;Premier Dreamhide Girdle;3;60;55;l;400;p;;T19I10P8d4h11R95
273388;Premier Wyrmhide Waistband;3;60;55;l;400;p;;T20I10d7h7R95
273390;Premier Knight-Captain's Lunarhide Waistguard;4;68;60;l;400;p;;T29I14d11h11R115
273398;Premier Knight-Captain's Dreamhide Waistguard;4;68;60;l;400;p;;T27I12P12d6h19R115
273412;Premier Legionnaire's Wyrmhide Belt;4;68;60;l;400;p;;T29I14d11h11R115
273420;Premier Legionnaire's Kodohide Belt;4;68;60;l;400;p;;T27I12P12d6h19R115
273428;Premier Knight-Captain's Mooncloth Sash;4;68;60;c;10;p;;T27I12P11d7h23R59
273432;Premier Legionnaire's Silken Cinch;4;68;60;c;10;p;;T27I12P11d7h23R59
273449;Premier Mooncloth Cord;3;60;55;c;10;p;;T19I8P8d6h18R48
273807;Demolition Girdle;3;29;24;l;;p;;S8d9R57
273846;Twilight Lord Girdle;3;30;25;m;;p;;S8R123G5
274042;Skullduggery Belt;3;34;29;l;;p;;P7a16R62!156
274185;Premier Knight-Captain's Flatmail Waistband;4;68;60;m;40;p;;S15T27I12R244
274200;Premier Knight-Captain's Scalemail Waistband;4;68;60;m;40;p;;T29I19d14h14R244
274208;Premier Knight-Captain's Linkmail Waistband;4;68;60;m;40;p;;T27I12P11d7h23R244
274214;Premier Flatmail Girdle;3;60;55;m;40;p;;S12T19I8R199
274224;Premier Linkmail Girdle;3;60;55;m;40;p;;T19I8P8d5h15R199
274225;Premier Scalemail Girdle;3;60;55;m;40;p;;T20I9d9h9R199
274228;Premier Scaled Cinch;3;60;55;p;2;p;;S12T19I7R353
274235;Premier Legionnaire's Scaled Belt;4;68;60;p;2;p;;S17T27I10R433
274249;Premier Legionnaire's Lamellar Belt;4;68;60;p;2;p;;T27I11d8h25m4R433
274259;Premier Lamellar Cinch;3;60;55;p;2;p;;T19I7d4h13m4R353
274605;Briny Sash;3;40;35;c;;p;;I9d9h26R63
274653;Deep Ritual Girdle;3;48;43;m;;p;;S11P12d6h16R163
274659;Bloodsand Belt;3;47;42;p;;p;;T7d6h18m6R281
274757;Substandard Belt Chain;2;55;50;m;;p;;A15a13R167;Everlook - Friendly
274997;Chain of Binding;3;44;39;m;;p;;T15d12h12R152
275437;Premier Silken Sash;3;60;55;c;10;p;;T19I8P8d6h18R48
275605;Venomspew Cord;3;58;53;c;;;;T17I14R46J6
275608;Swarmtender's Cord;3;58;53;c;;;;T21d5h16R46J4
275611;Bileblister Girdle;3;58;53;l;;;;T17I14R93J6
275614;Hivethrasher's Girdle;3;58;53;l;;;;A7T21R93J4
275617;Scalegut Belt;3;58;53;m;;;;A14T17R193J6
275620;Broodwatcher's Belt;3;58;53;m;;;;T21d5h16R193J4
275623;Goregasher Support;3;58;53;p;;;;S14T17R341J6
275626;Clutchlord's Support;3;58;53;p;;;;S7T21R341J4
275741;Ketharas' Linked Belt;3;61;;m;;p;;T10I13d20h20R202
276742;Girdle of Extracted Answers;3;53;48;p;;p;;S12T15R313!770
276995;Cloudy Skyforged Chain;2;10;5;m;;;;T1R61
277001;Cloudy Gustwoven Belt;2;10;5;l;;;;T1R31
277007;Cloudy Windraveled Strap;2;10;5;l;;;;T1R31
277013;Cloudy Stormsewn Cord;2;10;5;c;;;;T1R11
277019;Azure Skyforged Chain;2;10;5;m;;;;T1R61
277025;Azure Gustwoven Belt;2;10;5;l;;;;T1R31
277031;Azure Windraveled Strap;2;10;5;l;;;;T1R31
277037;Azure Stormsewn Cord;2;10;5;c;;;;T1R11
277216;Cross-Stitched Cord;2;45;40;c;;p;;T11m3R33
277240;Gilded Plate Belt;2;45;40;p;;p;;a19d11h11R246
278204;Wildkeeper's Cord;4;65;60;l;;p;;T13I11d16h16H1.5m5R111
278240;Rootbound Girdle;4;65;60;p;;p;;T21d21h21H1D6R415
278256;Belt of Endless Marches;4;68;60;m;;p;;A27T8I15P8R244
278268;Girdle of Living Granite;4;68;60;p;;p;;I15d13h40q2R433!806
278272;Belt of Restorative Gales;4;70;60;c;;p;;I15P15d20h59R60
278295;Girdle of Soothing Winds;4;70;60;m;;p;;T16I21d12h37K1R251
278303;Shattering Star Girdle;4;65;60;p;;p;;S16T24H0.5K1R415
278308;Moonsplitter Cord;4;65;60;l;;p;;A24I13H1K1R111
278320;Waistband of Ala'ro;4;68;60;m;;p;;T19I14d20h20H1R244
278392;Grovemender's Cinch;4;70;60;m;;p;;T11I19d15h44K1R251
278393;Primeval Beast Girdle;4;70;60;p;;p;;T18I11L36D8R445
278416;Belt of Faded Steps;4;65;60;m;;p;;S18T14I14K1R234
278424;Girdle of the Drowned;4;65;60;p;;p;;S16T14I13d14h14H1R415
278428;Cincture of Possession;4;68;60;c;;p;;T6I16d15h15i5R59
278497;Cord of Ancient Burden;4;75;60;l;;p;;S7A26T15D12R125
278513;Belt of Fallen Kingdoms;4;65;60;p;;p;;S14T21D7y1R415
278548;Sash of the Broodmother;4;68;60;c;;p;;T16I10P10d15h44R59X10
278616;Winterhide Cinch;4;65;60;l;;p;;S13T14I13K1e0.9R111
278659;Webwoven Sash;4;68;60;c;;p;;T16I16d13h13H1R59!842
278916;Waistguard of Hidden Splendor;4;70;60;p;;p;;T7I9d10h29K2R445
278926;Fallen World Girdle;4;72;60;p;;p;;T22d9h9D9R458
278944;Waistguard of the Inexorable;4;72;60;p;;p;;S19T17R458!855!856
278951;Darklash Girdle;4;72;60;m;;p;;A22T15I15K1R258
278965;Lover's Guile;4;70;60;l;;p;;S12A21T16H1.2R118!419
278986;Defiance Waistcord;4;72;60;c;;p;;T11I12P19d11h33K1R62
278989;Worldbreaker Belt;4;72;60;p;;p;;S27T8I8d13h13K0.5R458
279252;Elderwild Waistcord;4;65;60;l;;;;T21P18d10h30R111
279267;Mana-infused Cord;4;65;60;c;;;;T21P18C20R56
279489;Starcaller Cord;4;68;60;m;;p;;T17I15d25h25i3R244
279491;Stagspeaker Sash;4;68;60;c;;p;;T15I12P22d10h29R59
279497;Warbelt of the Wildlord;4;75;60;m;;p;;S26T18I12d9h9H0.8R268
279514;Springtide Sash;4;65;60;l;;p;;T16I24d8h24m4R111
279517;Frost Giant Belt;4;65;60;p;;p;;S24T11K1R415Y10
279836;Thorn Protecting Girdle;2;36;;m;;p;;T8a12R122!876
280011;Deeproar Cord;3;63;58;c;;p;;I12P14K1R50
280067;Blackmaw Chain Belt;3;61;56;m;;p;;A17T12g1R202
280070;Veilpiercer Girdle;3;61;56;l;;p;;A8T13P8D9R97
282074;Ogre Sorcerer Belt;2;56;51;c;;;;S5I13d9h9R41
283460;Decaying Flesh Belt;2;12;7;l;;;;I2R35
284382;Budding Leaf Belt;2;32;27;l;;;;T6d6h13R54
284848;Diamond Studded Belt;2;47;42;p;;;;S5T11D4R255
285103;Marsh Serpent's Scales;2;43;38;m;;;;A10I7R136
285272;Skyseer's Belt;2;10;5;c;;;;P1R11
285274;Thendal Watcher's Belt;2;10;5;m;;;;T1R61
285339;Centaur War Chain;3;19;14;m;;p;;S3T6R102
286429;Big-Belly Belt;3;45;40;c;;p;;S8P9d9h26R37
286612;Sand-Covered Silk Sash;2;59;54;c;;;;T16R43!77
286619;Big Basher's Belt;2;54;49;l;;;;S9R80!756
286658;Umbral Scaled Belt;3;40;35;m;;p;;I12a14R143!950
286980;Rotmender's Sash;3;22;17;c;;;2133;T6I6R22
286993;Suffused Bindings;3;32;27;m;;;;T9I4d6h6R126
287032;Den Champion's Binding;3;57;52;p;;;;S16P8d14h14R336
287040;Dinosaur Hide Belt;3;61;56;l;;;;A12T18R197
288830;Arcanist Belt;4;30;;c;80;n;2138;T6I10P5d7h7R29X5
288834;Felheart Belt;4;30;;c;100;n;2139;T9I8P4d10h10R29X3
288845;Girdle of Prophecy;4;30;;c;10;n;2140;T5I11P5d5h5m2R29X3
288854;Nightslayer Belt;4;30;;l;8;n;2141;S5A8T9K0.5R63X3
288855;Cenarion Belt;4;30;;l;400;n;2142;T5I11P5d5h5m2R63X3
288864;Earthfury Belt;4;30;;l;40;n;2143;T6I10P3h9m2R63X3
288877;Giantstalker's Belt;4;30;;l;4;n;2144;A9T8I5P2K0.5R63X3
288884;Lawbringer Belt;4;30;;m;2;n;2145;S6T8I10P4h9R134X3
288890;Belt of Might;4;30;;m;1;n;2146;S10T8D3g0.5R134X3
]==],
[7] = [==[
1718;Basilisk Hide Pants;3;43;38;l;;;;A21T8P3R113
1929;Silk-threaded Trousers;3;18;13;c;;;;A5d7h7R31
1934;Stonemason Trousers;3;20;15;l;;;;A7P7R75
1943;Goblin Mail Leggings;2;19;14;m;;;;S4T3R144
2277;Necromancer Leggings;3;35;30;c;;;;T12I11W10R45
2865;Rough Bronze Leggings;2;21;16;m;;;;T5P4R149
3287;Tribal Pants;2;12;7;l;;;;S1A1R54
3305;Brackwater Leggings;2;16;11;m;;;;A2T3R132
3309;Barbaric Loincloth;2;16;11;c;;;;S3I2R25
3473;Runed Copper Pants;2;13;8;m;;;;S2T2R113
4242;Embossed Leather Pants;2;15;10;l;;;;T2d3h3R61
4309;Handstitched Linen Britches;2;14;9;c;;;;I2d2h2R23
4723;Humbert's Pants;2;29;24;c;;;;T7P7R37
4800;Mighty Chain Pants;2;23;18;m;;;;S5T5R155
5199;Smelting Pants;3;21;16;l;;p;;T7P5R76!91
5958;Fine Leather Pants;2;21;16;l;;;;I5P4R69
6087;Chausses of Westfall;3;24;;m;;p;;S11T5R173
6405;Nightsky Trousers;2;36;31;c;;;;A5T5P10R42
6690;Ferine Leggings;3;34;29;l;;p;;I12a26R96
6903;Gaze Dreamer Pants;3;28;23;c;;p;;P9d12h12R40
6910;Leech Pants;3;29;24;c;;p;;T5d5h5m5p5R41
7282;Light Leather Pants;2;19;14;l;;;;A5T3R66
7709;Blighted Leggings;3;35;30;c;;p;;P14W19R45
7760;Warchief Kilt;3;39;34;l;;;;S5I6P14d8h24R105
7929;Orcish War Leggings;2;42;40;m;;;;S17R208
8112;Hibernal Pants;2;49;44;c;;;;A11I11P11R56
8185;Turtle Scale Leggings;2;47;42;m;;;;T11I10d11h11R226
8193;Nightscape Pants;2;46;41;l;;;;A16T7R108
8206;Tough Scorpid Leggings;2;49;44;m;;;;A17I10R235
8251;Imperial Red Pants;2;54;49;c;;;;A15I15R61
8262;Serpentskin Leggings;2;54;49;l;;;;S13A16T5R124
9396;Legguards of the Vault;3;39;34;m;;;;S13A5T13P5R218
9402;Earthborn Kilt;3;60;55;l;;;;T12P29R148
9407;Stoneweaver Leggings;3;42;37;c;;p;;T9I8P12d7h20R53
9414;Oilskin Leggings;3;47;42;l;;p;;A18P11R122!175
9474;Jinxed Hoodoo Kilt;3;49;44;l;;p;;I10P19d8h24R126
9484;Spellshock Leggings;3;50;45;c;;;;T9I10d23h23R63
9509;Petrolspill Leggings;3;30;25;l;;;;A14T6R90!197
9624;Triprunner Dungarees;3;37;;l;;p;;S3A18T6R101
9625;Dual Reinforced Leggings;3;37;;m;;p;;S12D5R331
10002;Shadoweave Pants;2;42;37;c;;;;T6W21R48
10009;Red Mageweave Pants;2;43;38;c;;;;I12d14h14R49
10048;Colorful Kilt;2;19;14;c;;;;P5d5h5R29
10330;Scarlet Leggings;3;44;39;m;;p;163;S21T10R236
10400;Blackened Defias Leggings;3;19;14;l;;p;161;S6A6R73
10410;Leggings of the Fang;3;22;17;l;;p;162;S5A9T4R78
10554;Foreman Pants;2;13;8;c;;;;S2T2R22
10633;Silvershell Leggings;3;51;46;p;;;;S20T15P10R470
10740;Centurion Legplates;2;53;;p;;p;;S15A15R443
10742;Dragonflight Leggings;2;51;;c;;p;;S6A13P14R58
10807;Kilt of the Atal'ai Prophet;3;55;50;c;;p;;T9I18P18d3h9R69
10842;Windscale Sarong;3;54;49;l;;p;;T10P20d8h8H1R136
11123;Rainstrider Leggings;3;55;;c;;p;;T7P26d6h18R69
11728;Savage Gladiator Leggings;3;57;52;m;;p;1;S12A18T19p6R296
11749;Searingscale Leggings;3;53;48;m;;p;;A13T13I13P6R277X10
11802;Lavacrest Leggings;3;58;53;p;;p;;S27T12P5R531
11821;Warstrife Leggings;3;58;53;l;;p;;S8A7T22D7g1R144
11823;Luminary Kilt;3;59;54;l;;p;;T8I20P8d22h22R147
11841;Senior Designer's Pantaloons;3;55;50;c;;p;;T8I7P18d12h37R69
11927;Legplates of the Eternal Guardian;3;57;52;p;;p;;D15b2R682
11929;Haunting Specter Leggings;3;57;52;c;;p;;I12P26W11R71
12041;Windshear Leggings;3;54;;l;;p;;A19T5P22R136
12255;Pale Leggings;2;46;41;c;;;;I13P12R53
12256;Cindercloth Leggings;2;49;44;c;;;;P15F19R56
12619;Enchanted Thorium Leggings;3;63;58;p;;;;S20T21D8R575
12756;Leggings of Arcana;4;62;;l;;p;;I20P26d27h27R166
12903;Legguards of the Chromatic Defier;4;62;;m;;p;;S9A31T15I7R349X5Y5Z5G5J5
12935;Warmaster Legguards;3;63;58;p;;p;;S13T16g2y0.4R575
12945;Legplates of the Chromatic Defier;4;62;;m;;p;;T14I16P19d15h44R349X5Y5Z5G5J5
12963;Blademaster Leggings;3;63;58;l;;p;;a24H1K1g2R154
12964;Tristam Legguards;3;63;58;m;;p;;T18a38g1.5R324
12965;Spiritshroud Leggings;3;63;58;c;;p;;T13I16P16d19h19R78
12987;Darkweave Breeches;3;22;17;c;;;;T4I7P6R35
13008;Dalewind Trousers;3;52;47;c;;;;T5I9P25R65
13010;Dreamsinger Legguards;3;26;21;m;;;;S8T8P5R179
13074;Golem Shard Leggings;3;46;41;p;;;;S22D6R429
13075;Direwing Legguards;3;63;58;p;;;;S15A15T16P16R575
13114;Troll's Bane Leggings;3;30;25;l;;;;A14T4P4R90
13129;Firemane Leggings;3;39;34;m;;;;S19T5R218X10
13130;Windrunner Legguards;3;56;51;m;;;;A27P11R291
13169;Tressermane Leggings;3;60;55;l;;p;;T13I14P15d19h19R148
13170;Skyshroud Leggings;3;60;55;c;;p;;T11I12d30h30R75
13206;Wolfshear Leggings;3;61;56;c;;p;;T10P25d9h26R76J10
13383;Woollies of the Prancing Minstrel;3;58;53;m;;p;;T12I10d5h15m10R301
13389;The Postmaster's Trousers;3;61;56;c;;p;81;T12I20P15d13h13R76
13498;Handcrafted Mastersmith Leggings;3;60;55;p;;p;;S25T12e1R548
13531;Crypt Stalker Leggings;3;61;56;l;;p;;T14D6R150G18J18
14045;Cindercloth Pants;2;56;51;c;;;;I12F26R63
14107;Felcloth Pants;2;55;50;c;;;;I12W26R62
14137;Mooncloth Leggings;3;58;53;c;;;;T12P21d11h31R72
14144;Ghostweave Pants;2;58;53;c;;;;P20d26h26R66
14379;Sanguine Trousers;2;29;24;c;;;;S4P9R37
14404;Resilient Leggings;2;33;28;c;;;;A5P11R39
14424;Silksand Legwraps;2;42;37;c;;;;T9P13R48
14433;Windchaser Woolies;2;46;41;c;;;;S5I12P10R53
14522;Maelstrom Leggings;3;62;57;m;;p;;T20I20P10d8h22R320
14545;Ghostloom Leggings;3;62;57;l;;p;;T10I18d15h15m8R152
14554;Cloudkeeper Legplates;4;62;57;p;;;;S20A20T20R617!374
14577;Skullsmoke Pants;3;61;56;c;;p;;T20I15K1R76X10G5
14595;Hawkeye's Breeches;2;38;33;l;;;;A14T3R93
14605;Warden's Woolies;2;43;38;l;;;;T12I12R103
14612;Bloodmail Legguards;3;61;56;m;;p;123;S15A12T16I15R315
14623;Deathbone Legguards;3;61;56;p;;p;124;T20I14D13R557
14632;Necropile Leggings;3;61;56;c;;p;122;T21I18P12d8h8R76
14638;Cadaverous Leggings;3;61;56;l;;p;121;T18a52g0.5R150
14659;Scorpashi Leggings;2;47;42;l;;;;A15T10R110
14668;Keeper's Woolies;2;52;47;l;;;;A19T7P3R120
14727;War Paint Legguards;2;19;14;m;;;;S3A1T4R144
14766;Enduring Breeches;2;37;32;m;;;;S8A8T6R192
14775;Ravager's Woolies;2;43;38;m;;;;S9T10P9R211
14786;Khan's Legguards;2;47;42;m;;;;A11T14P5R226
14829;Symbolic Legplates;2;42;40;p;;;;S15A6R297
14850;Sunscale Legplates;2;52;47;p;;;;S19A3T7R435
14859;Vanguard Legplates;2;57;52;p;;;;T10P21R475
15046;Green Dragonscale Leggings;3;54;49;m;;;490;T10d17h22R282J11
15052;Black Dragonscale Leggings;3;62;57;m;;;489;T8a54R320X13
15057;Stormshroud Pants;3;55;50;l;;;142;K2g1R138
15060;Living Leggings;3;57;52;l;;;;T8P25d9h26R142J5
15062;Devilsaur Leggings;3;60;55;l;;;143;T12a46K1R148
15065;Warbear Woolies;3;57;52;l;;;;S28A18T12R142
15119;Highborne Pants;2;56;51;c;;;;A9I15P10R63
16414;Knight-Captain's Silk Leggings;3;63;58;c;80;pun;;T16I13P16d19h19R78
16419;Knight-Captain's Leather Legguards;3;63;58;l;8;pun;;S7T13K2R154
16422;Knight-Captain's Dragonhide Leggings;3;63;58;l;400;pun;;S12A12T12I9P12a18g1R154
16426;Knight-Captain's Chain Leggings;3;63;58;m;4;pun;;A18T17K1g1R324
16431;Knight-Captain's Plate Leggings;3;63;58;p;1;pun;;S7T13K2R575
16435;Knight-Captain's Lamellar Leggings;3;63;58;p;2;pun;;S7T13K2R575
16442;Marshal's Silk Leggings;4;71;60;c;80;pu;;T26I20P10d30h30K1R155
16450;Marshal's Dragonhide Legguards;4;71;60;l;400;pu;;S24A18T18I15P13K1R216
16456;Marshal's Leather Leggings;4;71;60;l;8;pu;;A27T27H2K1R236
16467;Marshal's Chain Legguards;4;71;60;m;4;pu;;A34T27I12K1R446
16475;Marshal's Lamellar Legplates;4;71;60;p;2;pu;;S20T20I17d27h27K1R703
16479;Marshal's Plate Legguards;4;71;60;p;1;pu;;S20T28H1K2R743
16490;Legionnaire's Silk Pants;3;63;58;c;80;pun;341;T16I13P16d19h19R78
16502;Legionnaire's Dragonhide Trousers;3;63;58;l;400;pun;;S12A12T12I9P12a18g1R154
16508;Legionnaire's Leather Leggings;3;63;58;l;8;pun;347;S7T13K2R154
16515;Legionnaire's Plate Legguards;3;63;58;p;1;pun;;S7T13K2R575
16523;Legionnaire's Mail Leggings;3;63;58;m;40;pun;;A5T20I11d25h25R324
16527;Legionnaire's Chain Leggings;3;63;58;m;4;pun;;A18T17K1g1R324
16534;General's Silk Trousers;4;71;60;c;80;pu;;T26I20P10d30h30K1R155
16543;General's Plate Leggings;4;71;60;p;1;pu;;S20T28H1K2R743
16552;General's Dragonhide Leggings;4;71;60;l;400;pu;;S24A18T18I15P13K1R216
16564;General's Leather Legguards;4;71;60;l;8;pu;;A27T27H2K1R236
16567;General's Chain Legguards;4;71;60;m;4;pu;;A34T27I12K1R446
16579;General's Mail Leggings;4;71;60;m;40;pu;;T23I23d27h27K1R396
16668;Kilt of Elements;3;61;56;m;;p;187;T7I15P20d14h14i2R315
16678;Beaststalker's Pants;3;61;56;m;;p;186;S6A26T6I10P12R315
16687;Magister's Leggings;3;61;56;c;;p;181;T12I15P21d7h7H0.9R76
16694;Devout Skirt;3;61;56;c;;p;182;T12I15P23d8h24R76
16699;Dreadmist Leggings;3;61;56;c;;p;183;T15I14P21d12h12R76
16709;Shadowcraft Pants;3;61;56;l;;p;184;A25T14P14R150
16719;Wildheart Kilt;3;61;56;l;;p;185;S12T14I14P14d8h24R150
16728;Lightforge Legplates;3;61;56;p;;p;188;S20A9T14I12m3R557
16732;Legplates of Valor;3;61;56;p;;p;189;S23A11T15P4R557
17013;Dark Iron Leggings;4;60;55;p;;;;T14R778X30
17567;Knight-Captain's Dreadweave Leggings;3;63;58;c;100;pun;;T21I20d16h16R78
17571;Legionnaire's Dreadweave Leggings;3;63;58;c;100;pun;;T15I13d28h28R78
17579;Marshal's Dreadweave Leggings;4;71;60;c;100;pu;;T28I19d37h37R135
17593;General's Dreadweave Pants;4;71;60;c;100;pu;;T28I19d37h37R135
17599;Knight-Captain's Satin Leggings;3;63;58;c;10;pun;;T16I13P16d19h19R78
17603;Marshal's Satin Pants;4;71;60;c;10;pu;;T30I21d32h32m4R165
17611;Legionnaire's Satin Trousers;3;63;58;c;10;pun;342;T16I13P16d19h19R78
17625;General's Satin Leggings;4;71;60;c;10;pu;;T30I21d32h32m4R165
17711;Elemental Rockridge Leggings;3;54;49;p;;p;;S20T16R496J10
17751;Brusslehide Leggings;3;51;46;l;;p;;T12I7d23h23R130J10
17754;Infernal Trickster Leggings;3;50;45;m;;p;;A20I8P10R263!423
18298;Unbridled Leggings;3;56;51;l;;;;S11T18p15D9R140
18305;Breakwater Legguards;3;58;53;p;;p;;S22y1R531Y10
18346;Threadbare Trousers;3;60;55;c;;p;;T18d23h23R75!445
18378;Silvermoon Leggings;3;62;57;m;;p;;A6T16I16P10d18h18i2R320
18380;Eldritch Reinforced Legplates;3;62;57;p;;p;;S15T20I9K1R566Z8
18386;Padre's Trousers;3;61;56;c;;p;;I20d12h37m7R76
18390;Tanglemoss Leggings;3;61;57;l;;p;;T12P19d10h29K1R150
18524;Leggings of Destruction;3;63;58;m;;p;;A14T21I13K1R324
18682;Ghoul Skin Leggings;3;61;56;l;;p;;T20I8P9d15h44R150
18690;Wraithplate Leggings;3;62;57;p;;p;;T20y1.2R746
18736;Plaguehound Leggings;3;62;57;l;;;;A30T9H1R152
18739;Chitinous Plate Legguards;3;61;56;p;;p;;T20I20L7m5R557
18745;Sacred Cloth Leggings;3;57;52;c;;;;T12I19P12d14h14R71
19165;Flarecore Leggings;4;70;60;c;;;;T21d43h43R94X16
19683;Bloodvine Leggings;3;65;60;c;;;421;I6d37h37H1R80;Tailoring (300)
19694;Darksoul Leggings;3;65;60;p;;;444;T22H2R722;Blacksmithing (300)
20295;Blue Dragonscale Leggings;3;60;55;m;;;491;I20d19h19R310Z12
20524;Shadowhide Leggings;3;52;;l;;pn;;I12P6R252G6
20538;Runed Stygian Leggings;3;63;58;c;;;;T13W20R78G25
20639;Strangely Glyphed Legplates;4;72;60;p;;p;;S20A12T20I21P16h29R712
20699;Cenarion Reservist's Legplates;3;63;;p;;p;;T13D9R575J25
20700;Cenarion Reservist's Legplates;3;63;;p;;p;;T13I13R575J25
20701;Cenarion Reservist's Legguards;3;63;;m;;p;;T13I13R324J25
20702;Cenarion Reservist's Legguards;3;63;;m;;p;;A13T13R324J25
20703;Cenarion Reservist's Leggings;3;63;;l;;p;;T13a26R154J25
20704;Cenarion Reservist's Leggings;3;63;;l;;p;;T13d10h29R154J25
20705;Cenarion Reservist's Pants;3;63;;c;;p;;T13d15h15R78J25
20706;Cenarion Reservist's Pants;3;63;;c;;pn;;T13d15h15R78J25
20707;Cenarion Reservist's Pants;3;63;;c;;p;;T13d10h29R78J25
21332;Conqueror's Legguards;4;81;60;p;1;p;496;S33A21T24H1D6R796
21336;Doomcaller's Trousers;4;81;60;c;100;p;499;T28I24P9d34h34K1R107
21346;Enigma Leggings;4;81;60;c;80;p;503;T21I26P8d34h34K1m5R107
21352;Trousers of the Oracle;4;81;60;c;10;p;507;T23I24P14d33h33m6R157
21356;Genesis Trousers;4;81;60;l;400;p;493;S12A12T22I22P9d27h27K1m4R207
21362;Deathdealer's Leggings;4;81;60;l;8;p;497;S18A38T25K1R207
21368;Striker's Leggings;4;81;60;m;4;p;509;A36T22I14P10d9h9K1R448
21375;Stormcaller's Leggings;4;81;60;m;40;p;501;S12A9T22I22P12d29h29K1m4R448
21390;Avenger's Legguards;4;81;60;p;2;p;505;S21A12T22I22P9d16h16K1m4R796
21530;Onyx Embedded Leggings;4;77;60;m;;p;;A23T23I17R427G30
21667;Legplates of Blazing Light;4;76;60;p;;p;;S9T17I23h68K1R749
22000;Legplates of Heroism;3;66;;p;;p;511;S25A11T16D5R601
22007;Darkmantle Pants;3;66;;l;;p;512;S15A25T15R160
22017;Beastmaster's Pants;3;66;;m;;p;515;A28T14I9R339
22067;Sorcerer's Leggings;3;66;;c;;p;517;T17I22P10d16h16R81
22072;Deathmist Leggings;3;66;;c;;p;518;T22I21d16h16R81
22085;Virtuous Skirt;3;66;;c;;p;514;T13I14P12d16h16m6R81
22092;Soulforge Legplates;3;66;;p;;p;516;S16T17I17P10d11h11R601
22100;Kilt of The Five Thunders;3;66;;m;;p;519;S10T17I17P16d11h11R339
22111;Feralheart Kilt;3;66;;l;;p;513;S14A12T14I14P14d9h9R160
22271;Leggings of Frenzied Magic;3;57;52;l;;p;;T15I15d16h16m4R142
22303;Ironweave Pants;3;62;57;c;190;p;520;T24I15H1R147
22328;Legplates of Vigilance;3;63;58;p;;p;;T22H1D15R575
22342;Leggings of Torment;3;63;58;c;;p;;T16I16W34R78
22385;Titanic Leggings;4;60;55;p;;;;S30H2K1R598
22417;Dreadnaught Legplates;4;88;60;p;;p;523;S23T37D13g1R861
22427;Redemption Legguards;4;88;60;p;;p;528;T30I31h42K1m8R861
22437;Cryptstalker Legguards;4;88;60;m;;p;530;A42T26I10K1m6R484
22465;Earthshatter Legguards;4;88;60;m;;p;527;T28I30h59m9R484
22477;Bonescythe Legplates;4;88;60;l;8;p;524;S31A32T25H1K1R221
22489;Dreamwalker Legguards;4;88;60;l;;p;521;T22I26P20h66m8R221
22497;Frostfire Leggings;4;88;60;c;;p;526;T25I26P10d46h46H1R116
22505;Plagueheart Leggings;4;88;60;c;;p;529;T30I25d37h37K1i3R116
22513;Leggings of Faith;4;88;60;c;;p;525;T25I26P28h66R116
22651;Outrider's Plate Legguards;4;65;60;p;;p;;S28T27H1K1R646;Warsong Outriders - Exalted
22672;Sentinel's Plate Legguards;4;65;60;p;;p;;S28T27H1K1R646;Silverwing Sentinels - Exalted
22673;Outrider's Chain Leggings;4;65;60;m;;p;;A35T15H1K1R364;Warsong Outriders - Exalted
22676;Outrider's Mail Leggings;4;65;60;m;;p;;S14T22I22K1m6R364;Warsong Outriders - Exalted
22690;Leggings of the Plague Hunter;3;66;;m;;p;;A20T16I10K1R339
22699;Icebane Leggings;4;80;;p;;p;;S10T25D6R787Y40
22700;Glacial Leggings;4;80;;c;;p;;T28d18h18R106Y40
22701;Polar Leggings;4;80;;l;;p;;A15T28R205Y40
22702;Icy Scale Leggings;4;80;;m;;p;;A15T28R443Y40
22740;Outrider's Leather Pants;4;65;60;l;;p;;A28T27K1R233;Warsong Outriders - Exalted
22741;Outrider's Lizardhide Pants;4;65;60;l;;p;;S22A10T22I22P9d11h11R263;Warsong Outriders - Exalted
22747;Outrider's Silk Leggings;4;65;60;c;;pu;;T23I19P10d28h28R188;Warsong Outriders - Exalted
22748;Sentinel's Chain Leggings;4;65;60;m;;p;;A35T15H1K1R364;Silverwing Sentinels - Exalted
22749;Sentinel's Leather Pants;4;65;60;l;;p;;A28T27K1R233;Silverwing Sentinels - Exalted
22750;Sentinel's Lizardhide Pants;4;65;60;l;;p;;S22A10T22I22P9d11h11R263;Silverwing Sentinels - Exalted
22752;Sentinel's Silk Leggings;4;65;60;c;;pu;;T23I19P10d28h28R188;Silverwing Sentinels - Exalted
22753;Sentinel's Lamellar Legguards;4;65;60;p;;p;;S21T21d25h25H1K1R646;Silverwing Sentinels - Exalted
22873;Legionnaire's Plate Leggings;3;68;60;p;1;pu;537;S12T17K2R618
22875;Legionnaire's Chain Legguards;3;68;60;m;4;pu;543;A16T13I6K2R348
22878;Legionnaire's Dragonhide Leggings;3;68;60;l;400;pu;;S12A12T12I12P5d14h14K1R215
22880;Legionnaire's Leather Legguards;3;68;60;l;8;pu;;T22a34H1K1R225
22881;Legionnaire's Dreadweave Legguards;3;68;60;c;100;pu;541;T21I13d28h28R84
22882;Legionnaire's Satin Legguards;3;68;60;c;10;pu;540;T19I15d21h21m6R144
22883;Legionnaire's Silk Legguards;3;68;60;c;80;pu;542;T18I17P5d21h21K1R144
22887;Legionnaire's Mail Legguards;3;68;60;m;40;pu;538;T18I17d21h21K1R348
23273;Knight-Captain's Lamellar Leggings;3;68;60;p;2;pu;544;S18T17I12d25h25R618
23293;Knight-Captain's Chain Legguards;3;68;60;m;4;pu;550;A16T13I6K2R348
23295;Knight-Captain's Dragonhide Leggings;3;68;60;l;400;pu;;S12A12T12I12P5d14h14K1R215
23296;Knight-Captain's Dreadweave Legguards;3;68;60;c;100;pu;547;T21I13d28h28R84
23299;Knight-Captain's Leather Legguards;3;68;60;l;8;pu;548;T22a34H1K1R225
23301;Knight-Captain's Plate Leggings;3;68;60;p;1;pu;545;S12T17K2R618
23302;Knight-Captain's Satin Legguards;3;68;60;c;10;pu;;T19I15d21h21m6R144
23304;Knight-Captain's Silk Legguards;3;68;60;c;80;pu;;T18I17P5d21h21K1R144
246058;Inquisition Plate Pants;4;98;60;p;2;p;1963;T23I50H1K2q2R954
250493;Veteran's Chain Leggings;3;25;20;m;;p;;S9A5T7R176
250494;Guard's Chain Leggings;3;25;20;m;;p;;S5T9D7R176
250495;Protector's Chain Leggings;3;25;20;m;;p;;T9d6h6D5R176
250496;Acolyte's Chain Leggings;3;25;20;m;;p;;T5I7d7h21R176
250497;Crusader's Chain Leggings;3;25;20;m;;p;;S3T7d11h11R176
250523;Veteran's Silvered Chain Leggings;3;30;25;m;;p;;S11A7T8R191
250524;Guard's Silvered Chain Leggings;3;30;25;m;;p;;S7T11D8R191
250525;Protector's Silvered Chain Leggings;3;30;25;m;;p;;T11d8h8D8R191
250526;Acolyte's Silvered Chain Leggings;3;30;25;m;;p;;T7I8d8h25R191
250527;Crusader's Silvered Chain Leggings;3;30;25;m;;p;;S7T8d13h13R191
250536;Hard Gold Leggings;2;38;33;m;;;;S10d12h12R195
250544;Shining Mithril Pants;2;49;44;p;;;;S14d16h16R413
250591;Blessed Plate Leggings;2;59;54;p;;;1968;S7T20d13h13R491
250596;Enriched Thorium Leggings;3;63;58;p;;p;;T26d14h14D9R575
250598;Champion's Legplates;4;61;56;p;;;;S18d38h38K1R608
250600;Martyr's Legplates;4;61;56;p;;;;I14P18d25h73R608
252445;Defender's Leather Pants;3;25;20;l;;p;;S9A4T6R124
252446;Totemic Leather Pants;3;25;20;l;;p;;S9T4I4d7h7R82
252457;Defender's Leather Kilt;3;30;25;l;;p;;S7A7T9R148
252458;Totemic Leather Leggings;3;30;25;l;;p;;S9T7I6d8h8R90
252486;Ironfeather Leggings;4;61;56;l;;;;I18d38h38K1R164
252500;Brawler's Leather Pants;3;25;20;l;;p;;S6A9T4P4R82
252501;Trapper's Leather Pants;3;25;20;l;;p;;S6A9I4P4R82
252502;Stormrider's Leather Pants;3;25;20;l;;p;;T4I6P4d10h10R82
252503;Wisdom's Leather Pants;3;25;20;l;;p;;T4I6P4d7h20R82
252516;Brawler's Leather Legguards;3;30;25;l;;p;;S7A9T7P6R90
252517;Trapper's Leather Legguards;3;30;25;l;;p;;A9T7I7P6R90
252518;Stormrider's Leather Kilt;3;30;25;l;;p;;S7T6I7P11R90
252519;Wisdom's Leather Leggings;3;30;25;l;;p;;T6I7P7d7h21R90
252580;Supple Scorpid Leggings;2;53;48;m;;;;S10T16d12h12R252
252600;Charged Scorpid Leggings;2;59;54;m;;;;I9P9d20h20R278
252603;Red Dragonscale Leggings;4;61;56;m;;;;I31d20h20R344
252606;Pristine Scorpid Leggings;4;61;56;m;;;;S18d38h38K1R344
253937;Filigreed Pristine Leggings;3;25;20;c;;p;;T5I6P4d6h18R37
253939;Filigreed Silky Leggings;3;25;20;c;;p;;T5I6P4O11R37
253941;Filigreed Flame Leggings;3;25;20;c;;p;;T5I6P4F11R37
253943;Filigreed Shadow Leggings;3;25;20;c;;p;;T5I6P4W11R37
253945;Filigreed Pearly Leggings;3;25;20;c;;p;;T5I6P4C11R37
253947;Filigreed Shining Leggings;3;25;20;c;;p;;T5I6P4L11R37
253987;Pristine Leggings;3;30;25;c;;p;;T7I7P5d7h22R41
253989;Silky Leggings;3;30;25;c;;p;;T7I7P5O14R41
253991;Flame Leggings;3;30;25;c;;p;;T7I7P5F14R41
253993;Shadow Leggings;3;30;25;c;;p;;T7I7P5W14R41
253995;Pearly Leggings;3;30;25;c;;p;;T7I7P5C14R41
253997;Shining Leggings;3;30;25;c;;p;;T7I7P5L14R41
253999;Earthen Leggings;2;35;30;c;;;;P11d5h15R41
263016;Scout Ranger's Leggings;2;14;9;l;;;;T3R60
263017;Thendal Watcher's Leggings;2;14;9;m;;;;T3R119
270031;Dark Ritual Leggings;3;29;;l;;p;;T9d14h14R88
270036;Magistrate's Pantaloons;3;29;;c;;p;;I13d7h7R41
270115;Leggings of Freedom and Sorrow;3;55;;l;;p;;A16T18D8R138
270260;Direhammer Leggings;3;18;13;l;;p;;A4T7R72
271207;Rotmender's Leggings;3;22;17;c;;p;2133;T5m4R35
271209;Bonerust Leggings;3;21;16;m;;p;;S4A9R164
272458;Premier Magus Pants;3;60;55;c;80;p;546;T26I11d14h14R75
272470;Premier Dragonhide Trousers;3;60;55;l;400;p;382;S12A5T26g0.5R148
272476;Premier Shadowhide Leggings;3;60;55;l;8;p;522;A15T26g0.5R148
272481;Premier Mortarplate Legguards;3;60;55;p;1;p;281;S15A9T25R548
272488;Premier Linked Leggings;3;60;55;m;40;p;301;S14T25I8g0.5R310
272492;Premier Chain Leggings;3;60;55;m;4;p;361;A13T19I9g0.5R310
272499;Premier General's Magus Trousers;4;70;60;c;80;p;387;T35I18d19h19K0.5R94
272508;Premier General's Mortarplate Leggings;4;70;60;p;1;p;383;S22A14T35R693
272517;Premier General's Dragonhide Leggings;4;70;60;l;400;p;398;S18A11T35g1.1R184
272529;Premier General's Shadowhide Legguards;4;70;60;l;8;p;393;A18T39g1.1R184
272532;Premier General's Chain Legguards;4;70;60;m;4;p;396;A18T35I13g1.1R390
272544;Premier General's Linked Leggings;4;70;60;m;40;p;386;S19T35I10g1.1R390
272561;Premier General's Felweave Pants;4;70;60;c;100;p;391;T35I21d19h19R94
272563;Premier Satin Trousers;3;60;55;c;10;p;549;T25I13d14h14R75
272577;Premier General's Satin Leggings;4;70;60;c;10;p;390;T35I19d19h19K0.5R94
272627;Premier Kodohide Leggings;3;60;55;l;400;p;539;T26I12P4d7h20R148
272630;Premier Felweave Legguards;3;60;55;c;100;p;345;T25I14d12h12R75
272636;Premier Mail Legguards;3;60;55;m;40;p;2094;T26I8d14h14K0.5R310
272656;Premier Lunarhide Leggings;3;60;55;l;400;p;2081;T26I11d9h9K0.5R148
272657;Premier Dreadweave Legguards;3;60;55;c;100;p;346;T25I14d12h12R75
272663;Premier Silken Legguards;3;60;55;c;10;p;2072;T25I14d8h24R75
272723;Premier Silk Leggings;3;60;55;c;80;p;343;T26I11d14h14R75
272728;Premier Leather Legguards;3;60;55;l;8;p;348;A15T26g0.5R148
272731;Premier Beasthide Leggings;3;60;55;l;400;p;381;S12A5T26g0.5R148
272735;Premier Chainmail Leggings;3;60;55;m;4;p;362;A13T19I9g0.5R310
272740;Premier Plate Leggings;3;60;55;p;1;p;282;S15A9T25R548
272744;Premier Chevalier Leggings;3;60;55;p;2;p;2086;S13T25d7h7K0.5R548
272751;Premier Marshal's Silk Leggings;4;70;60;c;80;p;388;T35I18d19h19K0.5R94
272759;Premier Marshal's Beasthide Legguards;4;70;60;l;400;p;397;S18A11T35g1.1R184
272765;Premier Marshal's Leather Leggings;4;70;60;l;8;p;394;A18T39g1.1R184
272776;Premier Marshal's Chainmail Legguards;4;70;60;m;4;p;395;A18T35I13g1.1R390
272784;Premier Marshal's Chevalier Legplates;4;70;60;p;2;p;2087;S16T35d15h15K1.1R693
272788;Premier Marshal's Plate Legguards;4;70;60;p;1;p;384;S22A14T35R693
272803;Premier Marshal's Dreadweave Leggings;4;70;60;c;100;p;392;T35I21d19h19R94
272815;Premier Voidcloth Leggings;3;60;55;c;10;p;344;T25I13d14h14R75
272819;Premier Marshal's Voidcloth Pants;4;70;60;c;10;p;389;T35I19d19h19K0.5R94
272853;Premier Luminous Leggings;3;60;55;p;2;p;401;T25I14d7h22R548
273022;Supple Bellyskin Leggings;3;31;26;l;;p;;S6T14R92
273048;Refractory Scaleguards;3;33;28;m;;p;;S12R299Z5
273289;Ogre Loincloth;3;22;17;c;;p;;S4T6d6h18R35
273333;Premier Marshal's Luminous Legplates;4;70;60;p;2;p;402;T35I19d11h34K0.5R693
273342;Premier General's Mail Leggings;4;70;60;m;40;p;2095;T35I15d17h17K1.1R390
273350;Premier General's Ringmail Leggings;4;70;60;m;40;p;2091;T35I15d10h32K1.1R390
273359;Premier Ringmail Legguards;3;60;55;m;40;p;2090;T25I11d7h22K0.5R310
273373;Premier Dreamhide Leggings;3;60;55;l;400;p;551;T26I12P4d7h20R148
273385;Premier Wyrmhide Leggings;3;60;55;l;400;p;2080;T26I11d9h9K0.5R148
273393;Premier Marshal's Lunarhide Legguards;4;70;60;l;400;p;2078;T35I16d15h15K1.1R184
273401;Premier Marshal's Dreamhide Legguards;4;70;60;l;400;p;2077;T39I15P5d11h34R184
273408;Premier General's Wyrmhide Leggings;4;70;60;l;400;p;2079;T35I16d15h15K1.1R184
273416;Premier General's Kodohide Leggings;4;70;60;l;400;p;2076;T39I15P5d11h34R184
273422;Premier Marshal's Mooncloth Pants;4;70;60;c;10;p;2074;T35I18P8d11h34R94
273436;Premier General's Silken Leggings;4;70;60;c;10;p;2073;T35I18P8d11h34R94
273447;Premier Mooncloth Leggings;3;60;55;c;10;p;2075;T25I14d8h24R75
273647;Worgpelt Leggings;3;26;21;l;;p;;S5A10R84X7
273884;Grovekeeper Trousers;4;60;60;l;400;u;2114;T20I19P13d21h21R162J9
273888;Grovekeeper Kilt;4;60;60;l;400;u;2115;S18A14T21I16R162J10
273892;Grovekeeper Legguards;4;60;60;l;400;u;2112;T20I19P16d11h33R162J9
273896;Grovekeeper Leggings;4;60;60;l;400;u;2113;S19A15T22D7R162J9
273900;Wildstalker's Legguards;4;60;60;m;4;u;2101;A20T18I18K1R338J9
273904;Manaflare Pants;4;60;60;c;80;u;2098;T16I19P9d20h20i5R81J9
273908;Justice Leggings;4;60;60;p;2;u;2106;S18T19I17d8h8K1R598J9
273912;Justice Legplates;4;60;60;p;2;u;2107;T19I16P13d10h31K1R598J9
273916;Justice Legguards;4;60;60;p;2;u;2108;T23I21d11h11H1.2D7R598J9
273920;Pants of Conviction;4;60;60;c;10;u;2105;T20I18P10d15h15K1R81J9
273924;Leggings of Conviction;4;60;60;c;10;u;2104;T19I16P20d11h33R81J9
273928;Grimstitch Pants;4;60;60;l;8;u;2099;S16A19T19H1.5R162J9
273932;Spiritcaller Leggings;4;60;60;m;40;u;2110;S18T19I12d11h11K1R338J10
273936;Spiritcaller Pants;4;60;60;m;40;u;2109;T20I19P12d7h22K1R338J9
273940;Demonheart Leggings;4;60;60;c;100;u;2100;T16I19P10d20h20H1.1R81J9
273944;Legplates of Glory;4;60;60;p;1;u;2102;S22A15T23H0.9R598J9
273948;Legguards of Glory;4;60;60;p;1;u;2103;S19T20D10y1R598J9
274161;Quillord Mail Leggings;3;34;29;m;;p;;T11P8b2R202
274180;Premier Flatmail Leggings;3;60;55;m;40;p;2088;S14T25I8g0.5R310
274189;Premier Marshal's Flatmail Leggings;4;70;60;m;40;p;2089;S19T35I10g1.1R390
274195;Premier Scalemail Legguards;3;60;55;m;40;p;2096;T26I8d14h14K0.5R310
274204;Premier Marshal's Scalemail Leggings;4;70;60;m;40;p;2097;T35I15d17h17K1.1R390
274212;Premier Marshal's Linkmail Leggings;4;70;60;m;40;p;2093;T35I15d10h32K1.1R390
274221;Premier Linkmail Legguards;3;60;55;m;40;p;2092;T25I11d7h22K0.5R310
274232;Premier Scaled Leggings;3;60;55;p;2;p;2084;S13T25d7h7K0.5R548
274240;Premier General's Scaled Legplates;4;70;60;p;2;p;2085;S16T35d15h15K1.1R693
274245;Premier Lamellar Leggings;3;60;55;p;2;p;2082;T25I14d7h22R548
274254;Premier General's Lamellar Legplates;4;70;60;p;2;p;2083;T35I19d11h34K0.5R693
274602;Brinebelly Leggings;3;40;35;l;;p;;A15T11P9R106
274657;Hydra Leather Legs;3;48;43;l;;p;;T11P12d22h22R124
274741;Rumpled Kilt;2;25;20;c;;p;;T7d5h5R34;Ratchet - Friendly
274999;Shadecaster's Leggings;3;45;40;c;;p;;T21I10W13R57
275023;Bolder'ok Loincloth;3;44;;c;;p;;P13d9h26R56
276201;Misplaced Pantaloons;2;45;40;m;;p;;I13P13R217;Powderfuse - Friendly
276538;Spiritcaller Kilt;4;60;60;m;40;u;2111;T20I19d27h27R338J9
276746;Defias Enforcer's Legguards;3;55;50;l;;p;2136;A20H1R138X16
277014;Cloudy Stormsewn Leggings;2;12;7;c;;;;T2R20
277038;Azure Stormsewn Leggings;2;12;7;c;;;;T2R20
277060;Al'Aketh Legguards;2;11;6;m;;;;A2R101
277066;Al'Aketh Trousers;2;11;6;l;;;;A2R51
277225;Feathered Leggings;2;45;40;l;;p;;T13a25R106
278203;Moonwoven Leggings;4;65;60;c;;p;;T22I15m12R88!779
278248;Leggings of Forgotten Duty;4;65;60;l;;p;;S24T24e0.5D14R173
278267;Legguards of the Last Stand;4;68;60;p;;p;;T32I12d25h25D10b1R674
278294;Dusksong Dungarees;4;70;60;l;;p;;A27T21K1e1.1R184G15
278309;Starfall Leggings;4;65;60;m;;p;;T15I12P22d13h40R364Z18
278319;Leggings of the White Summit;4;68;60;l;;p;;S22T28H1.3K1R179Y10
278389;Wildweave Pants;4;70;60;c;;p;;T19I21d27h27H1.6R94X10
278408;Chaps of Faded Reverie;4;72;60;l;;p;;I27d22h66m8R188
278411;Legplates of Predatory Instinct;4;70;60;p;;p;;S24T22I16d13h13H1.5R693
278414;Miststalker Leggings;4;65;60;l;;p;;I12d36h36K2R173
278436;Leggings of Borrowed Flesh;4;68;60;m;;p;;A32I21r24K1R380!419
278443;Leggings of Ancient Council;4;70;60;m;;p;;T19I15d30h30K1.5R390
278448;Lucid Slumber Leggings;4;72;60;c;;p;;T17I18P19d21h64R97
278474;Legplates of Mourning;4;70;60;p;;p;;T15I26d13h40m8R693
278486;Mortal King Legguards;4;72;60;p;;p;;S26A16T19K1e1.3R712
278511;Kaldorei Resistance Leggings;4;65;60;m;;p;;S23A10T22I16R364!465
278520;Moonscribe Trousers;4;68;60;c;;p;;T17I32d26h26H1R92
278553;Prestor's Stride;4;68;60;m;;p;;A26T20I15H1R380X10!467
278611;Legguards of Bitter Cold;4;65;60;m;;p;;S26T18I17R364!839
278663;Cabochon-Stitched Leggings;4;65;60;l;;p;;T23I13d28h28K1R173Z10
278920;Talusguard Legplates;4;65;60;p;;p;;S25T20D9R646!850
278932;Undertow Legplates;4;68;60;p;;p;;S28I12L26K1.5R674
278934;Dreadspun Legwraps;4;68;60;c;;p;;T20I10d21h21H1.5K1R92G12
278958;Greatbear Legguards;4;65;60;l;;p;;S19A14T27e1D10R173
278967;Kilt of Eternal Devotion;4;70;60;m;;p;;T16I27P12d15h44K1R390
278970;Legwraps of Gathering Flame;4;72;60;c;;p;;T25I17K1R97!862
279254;Elderwild Pants;4;65;60;l;;;;T27P24d13h40R173
279265;Azerothium Legplates;4;65;60;p;;;;S24A18T27R646
279488;Nightsaber Leggings;4;70;60;l;;p;;A28T29H1R184!872
279495;Leggings of Overwhelming Power;4;75;60;c;;p;;T10I18W54H1R100
279516;Overgrowth Leggings;4;65;60;m;;p;;T24I21d27h27H1R364
279878;Apprentice Sorcerer's Slacks;3;41;;c;;p;;I9P17d8R52
279888;Tidesoaked Leggings;2;40;;l;;p;;S5T8P7R96!881
279901;Expeditionary Legplates;3;62;;p;;p;;S18T22D8R566
279902;Reinforced Muck Protectors;3;62;;p;;p;;S18T22D8R566
280024;Legplates of Reinforced Crystal;3;63;58;p;;p;;S18T22K1R575
280025;Leggings of Curation;3;63;58;c;;p;;T19d22h22m7R78
280066;Trousers of the Ebon Giant;3;61;56;c;;p;;T20P16d21h21R76
280453;Manaflare Pants;4;72;60;c;80;p;2098;T18I22P11d23h23i5R97J10
280872;Grimstitch Pants;4;72;60;l;8;p;2099;S19A22T23H1.7R188J10
280886;Demonheart Leggings;4;72;60;c;100;p;2100;T18I21P12d22h22H1.3R97J10
280895;Wildstalker's Legguards;4;72;60;m;4;p;2101;A23T21I22K1R401J10
280901;Legplates of Glory;4;72;60;p;1;p;2102;S26A17T27H1.1R712J10
280907;Legguards of Glory;4;72;60;p;1;p;2103;S23T24D12y1.1R712J10
280915;Leggings of Conviction;4;72;60;c;10;p;2104;T21I18P22d12h37R97J10
280922;Pants of Conviction;4;72;60;c;10;p;2105;T23I22P12d19h19K1R97J10
280927;Justice Leggings;4;72;60;p;2;p;2106;S20T21I20d13h13K1R712J10
280933;Justice Legplates;4;72;60;p;2;p;2107;T22I19P16d12h37K1R712J10
280940;Justice Legguards;4;72;60;p;2;p;2108;T27I23d13h13H1.4D8R712J10
280947;Spiritcaller Pants;4;72;60;m;40;p;2109;T23I22P15d10h29K1R401J10
280954;Spiritcaller Leggings;4;72;60;m;40;p;2110;S20T21I17d13h13K1R401J10
280960;Spiritcaller Kilt;4;72;60;m;40;p;2111;T23I22d32h32R401J10
280971;Grovekeeper Legguards;4;72;60;l;400;p;2112;T23I22P19d13h37R188J10
280989;Grovekeeper Leggings;4;72;60;l;400;p;2113;S22A18T26D8R188J10
280995;Grovekeeper Kilt;4;72;60;l;400;p;2115;S21A16T23I18R188J10
281001;Grovekeeper Trousers;4;72;60;l;400;p;2114;T23I22P15d23h23R188J10
282009;Ravaged Leather Leggings;2;53;48;l;;;;A17T12R122
282713;Bloodstained Pants;2;36;31;l;;;;S12p8R90
284043;Dissolved Link Legguards;2;51;46;m;;;;S17I11R243
284192;Furbolg Loincloth;2;18;13;c;;;;T4p4R28
284261;Magically Fortified Legguards;3;61;56;p;;p;;T27d16h16D6R557
284361;Venture Company Legguards;2;13;8;m;;;;S3R113
284847;Hippogryph Down Leggings;2;50;45;c;;;;I16d7h23R57
285177;Nature's Sting Legguards;3;37;32;l;;p;;T15I10d8h8R101
285338;Kodohide Legguards;3;29;24;l;;p;;S4I11d10h10R88
286569;Firebird Leggings;2;48;43;c;;;;I14F17R55
286640;High Priestess's Kilt;3;59;54;c;;p;;T23I17i5R73
286752;Igleggings;2;14;9;l;;;;I3R60
286986;Abandoned Leggings;3;31;26;c;;;;T8P6i4R42
286988;Violet Sorcerer's Leggings;3;34;29;c;;;2134;I13P5d12h12R44
286990;Arcane Remnant Leggings;3;33;28;l;;;;I12C17R95
286997;Depth-Risen Leggings;3;40;35;c;;;;P17d10h10i2R51
287002;Risen Sentry's Links;3;40;35;m;;;;S8T15D8R222
287009;Twilight Enforcer's Legs;3;44;39;l;;;;T12a33R115G10
287013;Krol'dok Warplate Legplates;3;46;41;p;;;2135;S8T19D8R429
287029;Nature Guardian's Legguards;3;57;52;l;;;;I22N24m7R142
287031;Spearfisher's Waders;3;58;53;m;;;;A17I19g0.8R301!958
288824;Arcanist Leggings;4;30;;c;80;n;2138;T9I11P5d10h10K0.5R45G5
288838;Felheart Pants;4;30;;c;100;n;2139;T10I9P5d15h15R45G5
288842;Pants of Prophecy;4;30;;c;10;n;2140;T9I12P10h11m3R45G5
288849;Nightslayer Pants;4;30;;l;8;n;2141;S5A16T7K0.5R98G5
288861;Cenarion Leggings;4;30;;l;400;n;2142;T9I9P10h11K0.5m2R98G5
288869;Earthfury Legguards;4;30;;l;40;n;2143;T9I9P10d6h6m3R98G5
288873;Giantstalker's Leggings;4;30;;l;4;n;2144;A16T7I3P4K0.5R98G5
288881;Lawbringer Legplates;4;30;;m;2;n;2145;S3T12I9P9h11m1R208G5
288893;Legplates of Might;4;30;;m;1;n;2146;S12T11D3y0.5R208G5
]==],
[8] = [==[
1121;Feet of the Lynx;3;24;19;l;;;;S3A8R63
1678;Black Ogre Kickers;3;41;36;m;;;;S6T14R177
1955;Dragonmaw Chain Boots;2;27;22;m;;;;A3T6R130
2232;Dark Runner Boots;2;25;20;c;;;;T5P3R27
2276;Swampwalker Boots;3;37;32;l;;;;A13T6R79
2569;Linen Boots;2;13;8;c;;;;T2R17
3484;Green Iron Boots;2;29;24;m;;;;S3T7R134
3847;Golden Scale Boots;2;40;35;m;;;;S8T8R159
4055;Insignia Boots;2;34;29;l;;;;A8T4R69
4320;Spidersilk Boots;3;25;20;c;;;;T4I4d7h7R29
4464;Trouncing Boots;2;34;29;m;;;;S7A7R144
4660;Walking Boots;2;20;15;c;;;;A3I4R23
6201;Lithe Boots;2;12;7;l;;;;T2R42
6423;Blackforge Greaves;2;45;40;m;;;;S9A10R171
6431;Imperial Leather Boots;2;43;38;l;;;;S5A11R81
6459;Savage Trodders;3;23;18;m;;p;;T7p6R134
7027;Boots of Darkness;2;28;23;c;;;;T5W7R29
7189;Goblin Rocket Boots;2;45;;c;;;;R41!125
7391;Swift Boots;2;40;35;l;;;;T10R76!131
7754;Harbinger Boots;3;30;25;l;;;;S2T11P3R71
7916;Barbaric Iron Boots;2;36;31;m;;;;S7A7R149
7936;Ornate Mithril Boots;2;49;44;p;;;;g1R324!77
8130;Myrmidon's Greaves;2;49;44;m;;;;A14I4R184
8197;Nightscape Boots;2;47;42;l;;;;A12R87!156
9382;Tromping Miner's Boots;2;40;35;l;;;;S9T8R76
9398;Worn Running Boots;3;42;37;l;;p;;A13T10R87
9450;Gnomebot Operating Boots;3;34;29;l;;p;;T12d4h11R76
9454;Acidic Walkers;3;32;27;c;;p;;I8P4d5h5R34J5
9510;Caverndeep Trudgers;3;32;27;m;;;;S4T10R194
9637;Shinkicker Boots;2;45;;p;;p;;S10A9R300
10026;Black Mageweave Boots;2;46;41;c;;;;I7d11h11R41
10039;Stormcloth Boots;2;50;45;c;;;1972;T10d8h24N16R45
10044;Cindercloth Boots;2;49;44;c;;;;F21R44
10332;Scarlet Boots;3;35;30;m;;;163;A5T12R161
10402;Blackened Defias Boots;3;20;15;l;;p;161;A6T4R59
10411;Footpads of the Fang;3;22;17;l;;p;162;A6T6R61
10578;Thoughtcast Boots;3;38;33;c;;;;T3P13d5h13R38
10582;Briar Tredders;3;36;31;l;;;;A5I9P8R78
10629;Mistwalker Boots;3;50;45;c;;;;P18d9h9R49
10724;Gnomish Rocket Boots;2;45;;c;;;;R41!224;Engineering (225)
10801;Slitherscale Boots;3;52;47;l;;p;;S5T12P10D7R104
10846;Bloodshot Greaves;3;54;49;m;;p;;S5A6T14I13R221
11627;Fleetfoot Greaves;3;53;48;m;;p;;A19T6I6R218
11675;Shadefiend Boots;3;55;50;l;;p;;S10A11T13R109G7
11731;Savage Gladiator Greaves;3;57;52;m;;p;1;S9A15T13R233
11787;Shalehusk Boots;3;58;53;p;;p;;T10g1.5R517
11822;Omnicast Boots;3;59;54;c;;p;;T8I12d20h20R58
11865;Rancor Boots;2;53;;c;;p;;A9T10I8R47
11908;Archaeologist's Quarry Boots;2;55;;c;;p;;A9T10I9R49
12021;Shieldplate Sabatons;3;54;;p;;p;;S12T15P9R390
12470;Sandstalker Ankleguards;3;47;42;l;;p;;S6A17P3R95
12553;Swiftwalker Boots;3;59;54;l;;p;;S5A21T8R115
12555;Battlechaser's Greaves;3;55;50;p;;;;S14A13T8R397
12556;High Priestess Boots;3;59;54;c;;p;;T10P7R58!281
12982;Silver-linked Footguards;3;21;16;m;;;;S3T7R129
13068;Obsidian Greaves;3;42;40;p;;;;S10A6T10R257
13070;Sapphiron's Scale Boots;3;58;53;p;;;;S14A9T14R417
13099;Moccasins of the White Hare;3;29;24;c;;;;A3P8R32
13100;Furen's Boots;3;44;39;c;;;;I7P16R44
13101;Wolfrunner Shoes;3;59;54;c;;;;T11I11P11d13h13R58
13111;Sandals of the Insurgent;3;54;49;l;;;;I8P20R107
13124;Ravasaur Scale Boots;3;35;30;m;;;;S3T11P5R161
13125;Elven Chain Boots;3;50;45;m;;;;A18T3P7R206
13210;Pads of the Dread Wolf;3;60;55;l;;p;;T14a40R116
13259;Ribsteel Footguards;3;61;56;p;;p;;S10A10T19R438
13260;Wind Dancer Boots;3;61;56;m;;;;A12P16g1R247
13282;Ogreseer Tower Boots;3;59;54;c;;p;;I13P13d9h26R58
13284;Swiftdart Battleboots;3;58;53;m;;p;;A17T11I10R236
13369;Fire Striders;3;63;58;c;;p;;P5F29R61X13
13381;Master Cannoneer Boots;3;61;56;p;;p;;S10T21b1R438
13391;The Postmaster's Treads;3;61;56;c;;p;81;T14I15P6d9h9R60
13398;Boots of the Shrieker;3;62;57;l;;p;;T10I10d12h12i2R120G10
13402;Timmy's Galoshes;3;60;55;m;;p;;A18T11I10R244
13527;Lavawalker Greaves;3;62;57;p;;p;;S12H0.5R445X20
13530;Fangdrip Runners;3;61;56;c;;p;;N13i3R60J20
13954;Verdant Footpads;3;62;57;l;;p;;d12h38m5R120!353
13967;Windreaver Greaves;3;61;56;m;;p;;A20I4H1R247
14399;Resilient Boots;2;31;26;c;;;;A2P8R30
14428;Windchaser Footpads;2;44;39;c;;;;A3T2P12R40
14438;Venomshroud Boots;2;48;43;c;;;;T13I5R43
14447;Highborne Footpads;2;53;48;c;;;;A4T9I12R47
14537;Corpselight Greaves;3;62;57;p;;p;;T20a14R445G10!355
14549;Boots of Avoidance;4;45;40;p;;;;S6T11g1.5R360
14599;Warden's Footpads;2;42;37;l;;;;S3I7P9R79
14616;Bloodmail Boots;3;61;56;m;;p;123;S9A8T10I10H1R247
14621;Deathbone Sabatons;3;61;56;p;;p;124;T11I14D10R438
14631;Necropile Boots;3;61;56;c;;p;122;T15I10P9d13h13R60
14641;Cadaverous Walkers;3;61;56;l;;p;121;T20a24R158
14769;Ravager's Sandals;2;42;37;m;;;;S4T10P4R164
15802;Mooncloth Boots;3;56;51;c;;;;I14P13d8h24R55
16369;Knight-Lieutenant's Silk Boots;3;63;58;c;80;pun;;T16I15d12h12R61
16392;Knight-Lieutenant's Leather Boots;3;63;58;l;8;pun;;A11T18R121!390
16393;Knight-Lieutenant's Dragonhide Footwraps;3;63;58;l;400;pun;;S12A5T12I5P5d14h14R121
16401;Knight-Lieutenant's Chain Boots;3;63;58;m;4;pun;;A10T17g1R255
16405;Knight-Lieutenant's Plate Boots;3;63;58;p;1;pun;;S8A5T23R452
16409;Knight-Lieutenant's Lamellar Sabatons;3;63;58;p;2;pun;;S15A6T16I7R452
16437;Marshal's Silk Footwraps;4;71;60;c;80;pu;;T23I14P6d21h21H1R115
16446;Marshal's Leather Footguards;4;71;60;l;8;pu;;A22T25R186!390
16459;Marshal's Dragonhide Boots;4;71;60;l;400;pu;;S18A11T14I10P10d16h16R176
16462;Marshal's Chain Boots;4;71;60;m;4;pu;;A26T20I9H1R361
16472;Marshal's Lamellar Boots;4;71;60;p;2;pu;;S15T16I15d18h18m6R552
16483;Marshal's Plate Boots;4;71;60;p;1;pu;;S18A12T24H1R592
16485;Blood Guard's Silk Footwraps;3;63;58;c;80;pun;341;T16I15d12h12R61
16494;Blood Guard's Dragonhide Boots;3;63;58;l;400;pun;;S12A5T12I5P5d14h14R121
16498;Blood Guard's Leather Treads;3;63;58;l;8;pun;347;A11T18R121!390
16509;Blood Guard's Plate Boots;3;63;58;p;1;pun;;S8A5T23R452
16518;Blood Guard's Mail Walkers;3;63;58;m;40;pun;;T14I10d14h14R255!396
16531;Blood Guard's Chain Boots;3;63;58;m;4;pun;;A10T17g1R255
16539;General's Silk Boots;4;71;60;c;80;pu;;T23I14P6d21h21H1R115
16545;General's Plate Boots;4;71;60;p;1;pu;;S18A12T24H1R592
16554;General's Dragonhide Boots;4;71;60;l;400;pu;;S18A11T14I10P10d16h16R176
16558;General's Leather Treads;4;71;60;l;8;pu;;A22T25R186!390
16569;General's Chain Sabatons;4;71;60;m;4;pu;;A26T20I9H1R361
16573;General's Mail Boots;4;71;60;m;40;pu;;T18I17d20h20m5R311!396
16670;Boots of Elements;3;59;54;m;;p;187;A9P17d14h14R240
16675;Beaststalker's Boots;3;59;54;m;;p;186;A21T9I3R240
16682;Magister's Boots;3;59;54;c;;p;181;T7I14P14d9h9R58
16691;Devout Sandals;3;59;54;c;;p;182;T9I10P17d4h11R58
16704;Dreadmist Sandals;3;59;54;c;;p;183;T17I7P10d9h9R58
16711;Shadowcraft Boots;3;59;54;l;;p;184;A21T9H0.3R115
16715;Wildheart Boots;3;59;54;l;;p;185;T10I9P17d4h11R115
16725;Lightforge Boots;3;59;54;p;;p;188;S11T18P9R424
16734;Boots of Valor;3;59;54;p;;p;189;S9A5T20D2R424
16977;Warsong Boots;3;27;;l;;p;;A8T6R67
16982;Corehound Boots;4;59;54;l;;;;A13T10R126X24
16984;Black Dragonscale Boots;4;61;56;m;;;;T10a28R270X24
17562;Knight-Lieutenant's Dreadweave Boots;3;63;58;c;100;pun;;T10I15d19h19R61
17576;Blood Guard's Dreadweave Boots;3;63;58;c;100;pun;;T16I15d12h12R61
17583;Marshal's Dreadweave Boots;4;71;60;c;100;pu;;T22I13d26h26R135
17586;General's Dreadweave Boots;4;71;60;c;100;pu;;T22I13d26h26R135
17594;Knight-Lieutenant's Satin Boots;3;63;58;c;10;pun;;T16I15d12h12R61
17607;Marshal's Satin Sandals;4;71;60;c;10;pu;;T21I18d23h23R125
17616;Blood Guard's Satin Boots;3;63;58;c;10;pun;342;T16I15d12h12R61
17618;General's Satin Boots;4;71;60;c;10;pu;;T21I18d23h23R125
17728;Albino Crocscale Boots;3;53;48;l;;p;;A20T5R105J6
17748;Vinerot Sandals;3;51;46;c;;p;;I9P10d6h18R50J12
18043;Coal Miner Boots;3;57;52;l;;p;;S9T17D5R112X6
18047;Flame Walkers;3;62;57;m;;p;;T10g1R251X18!433
18102;Dragonrider Boots;3;63;58;c;;p;;T5I16d18h18R61X8
18307;Riptide Shoes;3;58;53;c;;p;;I9O24R57Y10
18318;Merciful Greaves;3;59;54;m;;p;;T14I14d7h20R240
18322;Waterspout Boots;3;58;53;l;;p;;I8P9d22h22R114
18379;Odious Greaves;3;62;57;m;;p;;T18I9a22R251
18411;Spry Boots;2;57;;l;;p;;A8g0.8R102!456
18424;Sedge Boots;3;63;;l;;p;;T18I11d7h20R121G5J5
18506;Mongoose Boots;3;62;57;l;;;;A23T9R120
18507;Boots of the Full Moon;3;62;57;c;;p;;T12I12P11d9h26R60
18521;Grimy Metal Boots;3;63;58;p;;p;;S17T7g1R552
18692;Death Knight Sabatons;3;59;54;p;;p;;S11T11I11d11h11R424
18694;Shadowy Mail Greaves;3;62;57;m;;p;;T20a14R251G10!482
18697;Coldstone Slippers;3;55;50;c;;;;T9I14O11m4R54
18716;Ash Covered Boots;3;61;56;l;;p;;A13T13D3g1R118
18735;Maleki's Footwraps;3;62;57;c;;p;;T19I11W17R60
19048;Heavy Timbermaw Boots;3;61;56;m;;;;T21a20R247
19052;Dawn Treaders;3;58;53;l;;;;S9A14T18R114
19056;Argent Boots;3;58;53;c;;;;T21d8h8R57G4
19509;Dusty Mail Boots;3;42;37;m;;p;;T14R270
19684;Bloodvine Boots;3;65;60;c;;;421;I16d19h19H1R63;Tailoring (300)
19969;Nat Pagle's Extreme Anglin' Boots;2;40;;c;;p;;T12R36!544;Fishing (1)
20048;Highlander's Plate Greaves;3;63;58;p;;pu;467;S14A12T12R452!553;The League of Arathor - Revered, The League of Arathor - Revered
20049;Highlander's Lamellar Greaves;3;63;58;p;;pu;468;S14A12T8I8R452!553;The League of Arathor - Revered, The League of Arathor - Revered
20050;Highlander's Chain Greaves;3;63;58;m;;pu;469;A15T16I8R255!553;The League of Arathor - Revered, The League of Arathor - Revered
20051;Highlander's Mail Greaves;3;63;58;m;;pu;470;A15T16I8R255!553;The League of Arathor - Revered
20052;Highlander's Leather Boots;3;63;58;l;;pu;471;A12T16a16R181!553;The League of Arathor - Revered, The League of Arathor - Revered
20053;Highlander's Lizardhide Boots;3;63;58;l;;pu;472;A8T16I8a16R181!553;The League of Arathor - Revered, The League of Arathor - Revered
20054;Highlander's Cloth Boots;3;63;58;c;;pu;473;T16I8d12h12R161!553;The League of Arathor - Revered, The League of Arathor - Revered
20091;Highlander's Chain Greaves;3;53;48;m;;pu;;A12T13I6R218!553;The League of Arathor - Revered, The League of Arathor - Revered
20092;Highlander's Chain Greaves;3;43;40;m;;pu;;A10T10I3R183!553;The League of Arathor - Revered, The League of Arathor - Revered
20093;Highlander's Chain Greaves;3;33;28;l;;pu;;A8T8R74!553;The League of Arathor - Revered, The League of Arathor - Revered
20094;Highlander's Cloth Boots;3;53;48;c;;pu;;T13I6d9h9R132!553;The League of Arathor - Revered, The League of Arathor - Revered
20095;Highlander's Cloth Boots;3;43;38;c;;pu;;T10I3d8h8R103!553;The League of Arathor - Revered, The League of Arathor - Revered
20096;Highlander's Cloth Boots;3;33;28;c;;pu;;T8d7h7R84!553;The League of Arathor - Revered, The League of Arathor - Revered
20100;Highlander's Lizardhide Boots;3;53;48;l;;pu;;A8T13I7a12R145!553;The League of Arathor - Revered, The League of Arathor - Revered
20101;Highlander's Lizardhide Boots;3;43;38;l;;pu;;A6T10I5a6R129!553;The League of Arathor - Revered, The League of Arathor - Revered
20102;Highlander's Lizardhide Boots;3;33;28;l;;pu;;A5T8I4R104!553;The League of Arathor - Revered, The League of Arathor - Revered
20109;Highlander's Lamellar Greaves;3;53;48;p;;pu;;S11A10T7I6R383!553;The League of Arathor - Revered, The League of Arathor - Revered
20110;Highlander's Lamellar Greaves;3;43;40;p;;pu;;S8A8T6I5R289!553;The League of Arathor - Revered, The League of Arathor - Revered
20111;Highlander's Lamellar Greaves;3;33;28;m;;pu;;S6A6T4I4R157!553;The League of Arathor - Revered, The League of Arathor - Revered
20112;Highlander's Leather Boots;3;53;48;l;;pu;;A11T13a12R145!553;The League of Arathor - Revered, The League of Arathor - Revered
20113;Highlander's Leather Boots;3;43;38;l;;pu;;A8T10a6R129!553;The League of Arathor - Revered, The League of Arathor - Revered
20114;Highlander's Leather Boots;3;33;28;l;;pu;;A7T8R104!553;The League of Arathor - Revered, The League of Arathor - Revered
20121;Highlander's Mail Greaves;3;53;48;m;;pu;;A12T13I6R218!553;The League of Arathor - Revered
20122;Highlander's Mail Greaves;3;43;40;m;;pu;;A10T10I3R183!553;The League of Arathor - Revered
20123;Highlander's Mail Greaves;3;33;28;l;;pu;;A8T8R74!553;The League of Arathor - Revered
20127;Highlander's Plate Greaves;3;53;48;p;;pu;;S11A10T10R383!553;The League of Arathor - Revered, The League of Arathor - Revered
20128;Highlander's Plate Greaves;3;43;40;p;;pu;;S8A8T8R289!553;The League of Arathor - Revered, The League of Arathor - Revered
20129;Highlander's Plate Greaves;3;33;28;m;;pu;;S6A6T6R157!553;The League of Arathor - Revered, The League of Arathor - Revered
20154;Defiler's Chain Greaves;3;63;58;m;;pu;483;A15T16I8R255!553;The Defilers - Revered, The Defilers - Revered
20155;Defiler's Chain Greaves;3;53;48;m;;pu;;A12T13I6R218!553;The Defilers - Revered, The Defilers - Revered
20156;Defiler's Chain Greaves;3;43;40;m;;pu;;A10T10I3R183!553;The Defilers - Revered, The Defilers - Revered
20157;Defiler's Chain Greaves;3;33;28;l;;pu;;A8T8R74!553;The Defilers - Revered, The Defilers - Revered
20159;Defiler's Cloth Boots;3;63;58;c;;pu;485;T16I8d12h12R161!553;The Defilers - Revered, The Defilers - Revered
20160;Defiler's Cloth Boots;3;53;48;c;;pu;;T13I6d9h9R132!553;The Defilers - Revered, The Defilers - Revered
20161;Defiler's Cloth Boots;3;43;38;c;;pu;;T10I3d8h8R103!553;The Defilers - Revered, The Defilers - Revered
20162;Defiler's Cloth Boots;3;33;28;c;;pu;;T8d7h7R84!553;The Defilers - Revered, The Defilers - Revered
20167;Defiler's Lizardhide Boots;3;63;58;l;;pu;488;A8T16I8a16R181!553;The Defilers - Revered, The Defilers - Revered
20168;Defiler's Lizardhide Boots;3;43;38;l;;pu;;A6T10I5a6R129!553;The Defilers - Revered, The Defilers - Revered
20169;Defiler's Lizardhide Boots;3;33;28;l;;pu;;A5T8I4R104!553;The Defilers - Revered, The Defilers - Revered
20170;Defiler's Lizardhide Boots;3;53;48;l;;pu;;A8T13I7a12R145!553;The Defilers - Revered, The Defilers - Revered
20181;Defiler's Lamellar Greaves;3;63;58;p;;pun;;S14A12T8I8R452!553;The Defilers - Revered
20182;Defiler's Lamellar Greaves;3;33;28;m;;pun;;S6A6T4I4R157!553;The Defilers - Revered
20183;Defiler's Lamellar Greaves;3;43;40;p;;pun;;S8A8T6I5R289!553;The Defilers - Revered
20185;Defiler's Lamellar Greaves;3;53;48;p;;pun;;S11A10T7I6R383!553;The Defilers - Revered
20186;Defiler's Leather Boots;3;63;58;l;;pu;486;A12T16a16R181!553;The Defilers - Revered, The Defilers - Revered
20187;Defiler's Leather Boots;3;43;38;l;;pu;;A8T10a6R129!553;The Defilers - Revered, The Defilers - Revered
20188;Defiler's Leather Boots;3;33;28;l;;pu;;A7T8R104!553;The Defilers - Revered, The Defilers - Revered
20189;Defiler's Leather Boots;3;53;48;l;;pu;;A11T13a12R145!553;The Defilers - Revered, The Defilers - Revered
20199;Defiler's Mail Greaves;3;63;58;m;;pu;484;A15T16I8R255!553;The Defilers - Revered, The Defilers - Revered
20200;Defiler's Mail Greaves;3;43;40;m;;pu;;A10T10I3R183!553;The Defilers - Revered, The Defilers - Revered
20201;Defiler's Mail Greaves;3;33;28;l;;pu;;A8T8R74!553;The Defilers - Revered, The Defilers - Revered
20202;Defiler's Mail Greaves;3;53;48;m;;pu;;A12T13I6R218!553;The Defilers - Revered, The Defilers - Revered
20208;Defiler's Plate Greaves;3;63;58;p;;pu;487;S14A12T12R452!553;The Defilers - Revered, The Defilers - Revered
20209;Defiler's Plate Greaves;3;43;40;p;;pu;;S8A8T8R289!553;The Defilers - Revered, The Defilers - Revered
20210;Defiler's Plate Greaves;3;33;28;m;;pu;;S6A6T6R157!553;The Defilers - Revered, The Defilers - Revered
20211;Defiler's Plate Greaves;3;53;48;p;;pu;;S11A10T10R383!553;The Defilers - Revered, The Defilers - Revered
20255;Whisperwalk Boots;3;52;;l;;p;;A17T4R104!156
20537;Runed Stygian Boots;3;63;58;c;;;;T8W14R61G20
20710;Crystal Encrusted Greaves;3;63;;p;;p;;T21D5R512
20711;Crystal Lined Greaves;3;63;;p;;p;;S12T12I12d5h15R452
20714;Sandstorm Boots;3;63;;l;;p;;T12I12d14h14m4R121
20715;Dunestalker's Boots;3;63;;l;;p;;S9A19T10R121
21333;Conqueror's Greaves;4;78;60;p;1;p;496;S21A17T23D4R604
21338;Doomcaller's Footwraps;4;78;60;c;100;p;499;T20I16P3d28h28i3R82
21344;Enigma Boots;4;78;60;c;80;p;503;T15I15P6d28h28H1m4R82
21349;Footwraps of the Oracle;4;78;60;c;10;p;507;T20I17P12d21h21m3R112
21355;Genesis Boots;4;78;60;l;400;p;493;S12A13T14I14P6d20h20m4i3R158
21359;Deathdealer's Boots;4;78;60;l;8;p;497;S14A26T17H1R158
21365;Striker's Footguards;4;78;60;m;4;p;509;A31T16I8P6d6h6R340
21373;Stormcaller's Footguards;4;78;60;m;40;p;501;S12A9T14I14P6d22h22m4i3R340
21388;Avenger's Greaves;4;78;60;p;2;p;505;S18A13T18I14P6d14h14m4R604
21532;Drudge Boots;4;77;60;l;;p;;S13A17T20R156J20
21600;Boots of Epiphany;4;81;60;c;;p;;T18I19d34h34R84
21612;Wormscale Stompers;4;81;60;m;;pn;;A26T12I12d15h15m5R352
21613;Wormhide Boots;4;81;60;l;;pn;;S18A32T13R163
21645;Hive Tunneler's Boots;4;77;60;l;;p;;S10A17T30R216
21648;Recomposed Boots;4;76;60;c;;p;;T21I13d20h20R80J20
21995;Boots of Heroism;4;60;;p;;p;511;S20T20H1R470
22003;Darkmantle Boots;4;60;;l;;p;512;A24T10R127!213
22061;Beastmaster's Boots;4;60;;m;;p;515;A24T9R266!586
22064;Sorcerer's Boots;4;60;;c;;p;517;T14I16P10d21h21R64
22076;Deathmist Sandals;4;60;;c;;p;518;T24I14d12h12R64
22084;Virtuous Sandals;4;60;;c;;p;514;T12I13P12d12h12m7R64
22087;Soulforge Boots;4;60;;p;;p;516;S12T13I12P10d12h12m4R470
22096;Boots of The Five Thunders;4;60;;m;;p;519;S12T13I12P10d12h12m4R266
22107;Feralheart Boots;4;60;;l;;p;513;S12A7T13I12P10d11h11m2R127
22231;Kayser's Boots of Precision;3;61;56;c;;p;;T11I18d4h4H1R60
22240;Greaves of Withering Despair;3;53;48;m;;p;;T10I10d11h11H1R218
22245;Soot Encrusted Footwear;3;56;51;c;;p;;T8I9P14d7h20R55
22247;Faith Healer's Boots;3;63;58;c;;p;;T10I12P12d8h24R61
22270;Entrenching Boots;3;55;50;p;;p;;S11T10I10d7h7D3R397
22275;Firemoss Boots;3;57;52;l;;p;;T8I18d7h20R112
22311;Ironweave Boots;3;61;56;c;190;p;520;T17I11H1R150
22420;Dreadnaught Sabatons;4;86;60;p;;p;523;S15T34D9g1R662
22430;Redemption Boots;4;86;60;p;;p;528;T22I18h42K1m5R662
22440;Cryptstalker Boots;4;86;60;m;;p;530;A33T19I8H1R372
22468;Earthshatter Boots;4;86;60;m;;p;527;T20I25h37m6R372
22472;Boots of Ferocity;3;61;56;l;;p;;S12A9T13D6R118
22480;Bonescythe Sabatons;4;86;60;l;8;p;524;T18a64H1K1R171
22492;Dreamwalker Boots;4;86;60;l;;p;521;T20I20P14h46m5R171
22500;Frostfire Sandals;4;86;60;c;;p;526;T17I18P10d28h28K1R89
22508;Plagueheart Sandals;4;86;60;c;;p;529;T20I16d32h32K1R89
22516;Sandals of Faith;4;86;60;c;;p;525;T19I22P13h44m6R89
22760;Bramblewood Boots;3;70;60;l;;;;T12R132J25
22843;Blood Guard's Chain Greaves;3;66;60;m;4;pu;543;A20T19R266
22852;Blood Guard's Dragonhide Treads;3;66;60;l;400;pu;;S13A6T13I6P6d14h14R126
22855;Blood Guard's Dreadweave Walkers;3;66;60;c;100;pu;541;T17I13d18h18R64
22856;Blood Guard's Leather Walkers;3;66;60;l;8;pu;;T18a28R166!390
22857;Blood Guard's Mail Greaves;3;66;60;m;40;pu;538;S13T14I12R266!396
22858;Blood Guard's Plate Greaves;3;66;60;p;1;pu;537;S10A9T23R472
22859;Blood Guard's Satin Walkers;3;66;60;c;10;pu;540;T17I15d14h14R64
22860;Blood Guard's Silk Walkers;3;66;60;c;80;pu;542;T15I10d15h15H1R104
23275;Knight-Lieutenant's Lamellar Sabatons;3;66;60;p;2;pu;544;S12T12I12d15h15R472
23278;Knight-Lieutenant's Chain Greaves;3;66;60;m;4;pu;550;A20T19R266
23281;Knight-Lieutenant's Dragonhide Treads;3;66;60;l;400;pu;;S13A6T13I6P6d14h14R126
23283;Knight-Lieutenant's Dreadweave Walkers;3;66;60;c;100;pu;547;T17I13d18h18R64
23285;Knight-Lieutenant's Leather Walkers;3;66;60;l;8;pu;548;T18a28R166!390
23287;Knight-Lieutenant's Plate Greaves;3;66;60;p;1;pu;545;S10A9T23R472
23289;Knight-Lieutenant's Satin Walkers;3;66;60;c;10;pu;;T17I15d14h14R64
23291;Knight-Lieutenant's Silk Walkers;3;66;60;c;80;pu;;T15I10d15h15H1R104
246057;Inquisition Stompers;4;98;60;p;2;p;1963;T14I37H1K1q2R749
250482;Glowing Copper Boots;3;15;10;m;;p;;I4d3h9R109
250483;Sterling Silver Boots;2;25;20;m;;;;S3T3d4h4R126
250503;Veteran's Boots;3;22;17;m;;p;;S5A4T5R131
250504;Guard's Boots;3;22;17;m;;p;;S5T5D4R131
250505;Protector's Boots;3;22;17;m;;p;;T5d6h6D4R131
250506;Acolyte's Boots;3;22;17;m;;p;;T4I5d4h11R131
250507;Crusader's Boots;3;22;17;m;;p;;S4T5d6h6R131
250534;Hard Gold Boots;2;35;30;m;;;;S7d7h7R147
250546;Officer's Boots;3;45;40;p;;p;;S13A7T9R330
250547;Sentinel's Boots;3;45;40;p;;p;;S7T13D9R330
250548;Warder's Boots;3;45;40;p;;p;;T13d9h9D9R330
250549;Prefect's Boots;3;45;40;p;;p;;T7I9d9h28R330
250550;Justicar's Boots;3;45;40;p;;p;;S7T9d15h15R330
250561;Officer's Sabatons;3;52;47;p;;p;;S13A9T12R376
250562;Sentinel's Sabatons;3;52;47;p;;p;;S12T13D9R376
250563;Warder's Sabatons;3;52;47;p;;p;;T13d14h14D9R376
250564;Prefect's Sabatons;3;52;47;p;;p;;T12I9d9h27R376
250565;Justicar's Sabatons;3;52;47;p;;p;;S9T12d15h15R376
250620;Gemmed Copper Boots;3;15;10;m;;p;;S4T4R109
250621;Strange Copper Boots;3;15;10;m;;p;;T4d5h5R109
252424;Black Whelp Slippers;3;15;10;l;;p;;I4d3h9R53
252425;Dark Leather Boots;3;15;10;l;;p;;A4T4R53
252426;Murloc Scale Shoes;3;15;10;l;;p;;S4T4R53
252427;Moonglow Boots;3;15;10;l;;p;;T4d5h5R53
252439;Brawler's Leather Boots;3;22;17;l;;p;;S5A5T4R61
252440;Trapper's Leather Boots;3;22;17;l;;p;;A5T5I4R61
252441;Defender's Leather Boots;3;22;17;l;;p;;S5T5R99
252442;Totemic Leather Boots;3;22;17;l;;p;;S5T4d6h6R61
252443;Stormrider's Leather Boots;3;22;17;l;;p;;T4I5d6h6R61
252444;Wisdom's Leather Boots;3;22;17;l;;p;;T4I5d4h11R61
252449;Hillman's Leather Boots;2;27;22;l;;;;T4d6h6R61
252465;Prowler's Leather Shoes;3;45;40;l;;p;;S11A7T7I5R92
252466;Warden's Leather Shoes;3;45;40;l;;p;;S7A7T11R141
252468;Prowler's Leather Boots;3;52;47;l;;p;;S13A11T9R104
252469;Skulker's Leather Boots;3;52;47;l;;p;;S11A13T9R104
252470;Warden's Leather Boots;3;52;47;l;;p;;S11T13R197
252471;Skycaller's Leather Boots;3;52;47;l;;p;;T9I11d15h15R104
252472;Mender's Leather Boots;3;52;47;l;;p;;T9I11d9h28R104
252531;Skulker's Leather Shoes;3;45;40;l;;p;;S7A11T7P5R92
252532;Skycaller's Leather Shoes;3;45;40;l;;p;;T7I7P5d13h13R92
252533;Mender's Leather Shoes;3;45;40;l;;p;;T5I7P7d8h24R92
252562;Stalker's Mail Boots;3;45;40;m;;p;;A11T7I7P5R188
252563;Skycaller's Mail Boots;3;45;40;m;;p;;T7I7P5d13h13R188
252564;Skirmisher's Mail Boots;3;45;40;m;;p;;S11T7I5d9h9R188
252565;Mender's Mail Boots;3;45;40;m;;p;;T5I7P7d8h24R188
252576;Stalker's Mail Sabatons;3;52;47;m;;p;;A13T11I9R214
252577;Skycaller's Mail Sabatons;3;52;47;m;;p;;T9I11d15h15R214
252578;Skirmisher's Mail Sabatons;3;52;47;m;;p;;S13T9d13h13R214
252579;Mender's Mail Sabatons;3;52;47;m;;p;;T9I11d9h28R214
252602;Charged Scorpid Boots;2;61;56;m;;;;I9P9d14h14R225
253889;Pristine Boots;3;17;12;c;;p;;T4I3d3h9R23
253891;Silky Boots;3;17;12;c;;p;;T4I3O6R23
253893;Flame Boots;3;17;12;c;;p;;T4I3F6R23
253895;Shadow Boots;3;17;12;c;;p;;T4I3W6R23
253897;Pearly Boots;3;17;12;c;;p;;T4I3C6R23
253899;Shining Boots;3;17;12;c;;p;;T4I3L6R23
254001;Gilded Slippers;3;35;30;c;;p;;T6I7P4d7h20R35
254003;Frothing Slippers;3;35;30;c;;p;;T6I7P4O13R35
254005;Fiery Slippers;3;35;30;c;;p;;T6I7P4F13R35
254007;Black Slippers;3;35;30;c;;p;;T6I7P4W13R35
254009;Golden Slippers;3;35;30;c;;p;;T6I7P4C13R35
254011;Radiant Slippers;3;35;30;c;;p;;T6I7P4L13R35
254093;Earthenweave Boots;2;54;49;c;;;;P11d9h26R48
254107;Gilded Sandals;3;55;50;c;;p;;T13I9d11h31R54
254109;Frothing Sandals;3;55;50;c;;p;;T13I9O20R54
254111;Fiery Sandals;3;55;50;c;;p;;T13I9F20R54
254113;Black Sandals;3;55;50;c;;p;;T13I9W20R54
254115;Golden Sandals;3;55;50;c;;p;;T13I9C20R54
254117;Radiant Sandals;3;55;50;c;;p;;T13I9L20R54
259890;Deep-Sea Waders;2;48;;c;;p;;T10P10R43!649
260185;Hippogryph Hide Boots;3;55;;m;;p;;S17T9d9h9R225
270120;Boots of Requite;3;55;;m;;p;;A14I12P11R225
270229;Treads of the Protector Golem;3;18;13;m;;p;;S5R172
271211;Vilewalkers;3;22;17;m;;p;;S7T5R131
271214;Rotmender's Treads;3;24;19;c;;p;2133;T7d5h15R29
271718;Linken's Boots of Iron;3;38;33;m;;p;;A8T12R169
272453;Premier Magus Footwraps;3;60;55;c;80;p;546;T19I12d9h9R59
272462;Premier Dragonhide Boots;3;60;55;l;400;p;382;S12A6T19I4R116
272477;Premier Mortarplate Boots;3;60;55;p;1;p;281;S9A8T20R431
272484;Premier Mail Walkers;3;60;55;m;40;p;2094;T16I7d7h7K0.5R244!396
272496;Premier Chain Boots;3;60;55;m;4;p;361;A11T19I5a12R244
272504;Premier Centurion's Magus Boots;4;68;60;c;80;p;387;T27I15d14h14R72
272510;Premier Centurion's Mortarplate Boots;4;68;60;p;1;p;383;S13A12T29R530
272519;Premier Centurion's Dragonhide Boots;4;68;60;l;400;p;398;S14A10T27I8R141
272523;Premier Centurion's Shadowhide Treads;4;68;60;l;8;p;393;A21T27R182!390
272534;Premier Centurion's Chain Sabatons;4;68;60;m;4;p;396;A14T27I7a19R298
272538;Premier Centurion's Linked Boots;4;68;60;m;40;p;386;S13T22I10d12h12R298!396
272552;Premier Felweave Boots;3;60;55;c;100;p;345;T19I7d14h14R59
272554;Premier Centurion's Felweave Boots;4;68;60;c;100;p;391;T27I13d19h19R72
272568;Premier Satin Boots;3;60;55;c;10;p;549;T18I11d14h14R59
272570;Premier Centurion's Satin Boots;4;68;60;c;10;p;390;T27I13d20h20R72
272606;Premier Kodohide Treads;3;60;55;l;400;p;539;T19I12P4d4h11R116
272608;Premier Shadowhide Walkers;3;60;55;l;8;p;522;A14T19R146!390
272609;Premier Linked Greaves;3;60;55;m;40;p;301;S8T17I5d7h7R244!396
272611;Premier Silken Walkers;3;60;55;c;10;p;2072;T19I10P10d5h15R59
272701;Premier Silk Boots;3;60;55;c;80;p;343;T19I12d9h9R59
272704;Premier Leather Boots;3;60;55;l;8;p;348;A14T19R146!390
272705;Premier Beasthide Footwraps;3;60;55;l;400;p;381;S12A6T19I4R116
272713;Premier Chainmail Boots;3;60;55;m;4;p;362;A11T19I5a12R244
272716;Premier Plate Boots;3;60;55;p;1;p;282;S9A8T20R431
272718;Premier Chevalier Sabatons;3;60;55;p;2;p;2086;S10T19I7d7h7R431
272746;Premier Knight-Champion's Silk Footwraps;4;68;60;c;80;p;388;T27I15d14h14R72
272755;Premier Knight-Champion's Leather Footguards;4;68;60;l;8;p;394;A21T27R182!390
272768;Premier Knight-Champion's Beasthide Boots;4;68;60;l;400;p;397;S14A10T27I8R141
272771;Premier Knight-Champion's Chainmail Boots;4;68;60;m;4;p;395;A14T27I7a19R298
272781;Premier Knight-Champion's Chevalier Boots;4;68;60;p;2;p;2087;S12T27I8d14h14R530
272792;Premier Knight-Champion's Plate Boots;4;68;60;p;1;p;384;S13A12T29R530
272794;Premier Dreadweave Boots;3;60;55;c;100;p;346;T19I7d14h14R59
272807;Premier Knight-Champion's Dreadweave Boots;4;68;60;c;100;p;392;T27I12d19h19R72
272810;Premier Voidcloth Boots;3;60;55;c;10;p;344;T18I11d14h14R59
272823;Premier Knight-Champion's Voidcloth Sandals;4;68;60;c;10;p;389;T27I13d20h20R72
273007;Chasm Walkers;3;18;13;l;;p;;P5a4R56
273024;Glinteye Slippers;3;31;26;c;;p;;T9P6d7h7R33
273025;Raptorclaw Greaves;3;31;26;m;;p;;S7T7I6R152
273042;Manascale Treads;3;33;28;m;;p;;S7I7K0.5R157
273330;Premier Knight-Champion's Luminous Boots;4;68;60;p;2;p;402;T27I11d8h27m4R530
273336;Premier Centurion's Mail Boots;4;68;60;m;40;p;2095;T22I10d10h10K1R298!396
273344;Premier Centurion's Ringmail Boots;4;68;60;m;40;p;2091;T22I14d10h32R298!396
273355;Premier Ringmail Walkers;3;60;55;m;40;p;2090;T17I10d5h15R244!396
273365;Premier Luminous Sabatons;3;60;55;p;2;p;401;T19I10d7h22R431
273370;Premier Lunarhide Footwraps;3;60;55;l;400;p;2081;T20I10d7h7R116
273379;Premier Dreamhide Footwraps;3;60;55;l;400;p;551;T19I12P4d4h11R116
273383;Premier Wyrmhide Treads;3;60;55;l;400;p;2080;T20I10d7h7R116
273396;Premier Knight-Champion's Lunarhide Boots;4;68;60;l;400;p;2078;T29I14d11h11R141
273404;Premier Knight-Champion's Dreamhide Boots;4;68;60;l;400;p;2077;T27I14P8d7h23R141
273410;Premier Centurion's Wyrmhide Boots;4;68;60;l;400;p;2079;T29I14d11h11R141
273418;Premier Centurion's Kodohide Boots;4;68;60;l;400;p;2076;T27I14P8d7h23R141
273426;Premier Knight-Champion's Mooncloth Sandals;4;68;60;c;10;p;2074;T27I12P11d7h23R72
273429;Premier Centurion's Silken Boots;4;68;60;c;10;p;2073;T27I12P11d7h23R72
273443;Premier Mooncloth Boots;3;60;55;c;10;p;2075;T19I10P10d5h15R59
273646;Half-Eaten Boots;3;27;22;m;;p;;S8R143J10
273842;Treacherous Treads;3;28;23;m;;p;;S5T7R145!720
273887;Grovekeeper Stompers;4;60;60;l;400;u;2114;T14I12P11d13h13H0.9R127J7
273891;Grovekeeper Sandals;4;60;60;l;400;u;2115;S11A18T14I7R127J7
273895;Grovekeeper Boots;4;60;60;l;400;u;2112;T14I21d8h24R127J7
273899;Grovekeeper Treads;4;60;60;l;400;u;2113;S15T18H0.7D7R127J7
273903;Wildstalker's Greaves;4;60;60;m;4;u;2101;A15T11I10P12H0.9R266J7
273907;Manaflare Boots;4;60;60;c;80;u;2098;T14I11d25h25R64J7
273911;Justice Greaves;4;60;60;p;2;u;2106;S14T10I9d11h11K1R470
273915;Justice Treads;4;60;60;p;2;u;2107;T13I11d6h18K1m5R470J7
273919;Justice Sabatons;4;60;60;p;2;u;2108;T19I13d11h11e0.7D5R470J7
273923;Treads of Conviction;4;60;60;c;10;u;2105;T14I12P11d13h13H0.9R64J7
273927;Boots of Conviction;4;60;60;c;10;u;2104;T14I21d8h24R64J7
273931;Grimstitch Boots;4;60;60;l;8;u;2099;A21T14H1.1R127J7
273935;Spiritcaller Treads;4;60;60;m;40;u;2110;S13T10I9d13h13K1R266J7
273939;Spiritcaller Greaves;4;60;60;m;40;u;2109;T14I12P11d11h34R266J7
273943;Demonheart Boots;4;60;60;c;100;u;2100;T19I15d17h17R64J7
273947;Greaves of Glory;4;60;60;p;1;u;2102;S21T13K1R470J7
273951;Sabatons of Glory;4;60;60;p;1;u;2103;S13T20e0.7D8R470J7
274176;Premier Scalemail Walkers;3;60;55;m;40;p;2096;T16I7d7h7K0.5R244!396
274183;Premier Knight-Champion's Flatmail Boots;4;68;60;m;40;p;2089;S13T22I10d12h12R298!396
274192;Premier Flatmail Greaves;3;60;55;m;40;p;2088;S8T17I5d7h7R244!396
274198;Premier Knight-Champion's Scalemail Boots;4;68;60;m;40;p;2097;T22I10d10h10K1R298!396
274206;Premier Knight-Champion's Linkmail Boots;4;68;60;m;40;p;2093;T22I14d10h32R298!396
274217;Premier Linkmail Walkers;3;60;55;m;40;p;2092;T17I10d5h15R244!396
274226;Premier Scaled Sabatons;3;60;55;p;2;p;2084;S10T19I7d7h7R431
274237;Premier Centurion's Scaled Boots;4;68;60;p;2;p;2085;S12T27I8d14h14R530
274251;Premier Centurion's Lamellar Boots;4;68;60;p;2;p;2083;T27I11d8h27m4R530
274258;Premier Lamellar Sabatons;3;60;55;p;2;p;2082;T19I10d7h22R431
275003;Worgbinder's Treads;3;45;40;p;;p;;S10I15R330
275606;Venomspew Footpads;3;58;53;c;;;;P8d22h22R57J8
275609;Swarmtender's Footpads;3;58;53;c;;;;T10d14h43R57J4
275612;Bileblister Boots;3;58;53;l;;;;P8d22h22R114J8
275615;Hivethrasher's Boots;3;58;53;l;;;;A19T10R114J4
275618;Scalegut Treaders;3;58;53;m;;;;A8a38R236J8
275621;Broodwatcher's Treaders;3;58;53;m;;;;T10d14h43R236J4
275624;Goregasher Stompers;3;58;53;p;;;;T8a38R417J8
275627;Clutchlord's Stompers;3;58;53;p;;;;S19T10R417J4
276274;Surfer Shoes;3;25;1;c;;p;;T10R29!762
276541;Spiritcaller Boots;4;60;60;m;40;u;2111;T14I11d25h25R266J7
276997;Cloudy Skyforged Greaves;2;11;6;m;;;;A1R79
277003;Cloudy Gustwoven Boots;2;11;6;l;;;;A1R40
277021;Azure Skyforged Greaves;2;11;6;m;;;;A1R79
277027;Azure Gustwoven Boots;2;11;6;l;;;;A1R40
277061;Al'Aketh Greaves;2;10;5;m;;;;S1R74
277073;Al'Aketh Footwraps;2;10;5;l;;;;I1R38
277079;Al'Aketh Shoes;2;10;5;c;;;;I1R13
278211;Grovewalker Treads;4;65;60;l;;p;;S10A20H1R136!782
278214;Rootbreaker Boots;4;65;60;p;;p;;S18A14T14R507J10!783
278238;Thornrot Treads;4;65;60;m;;p;;T8I18d6h18R286!796
278253;Fallen Grove Sabatons;4;65;60;p;;p;;T16I12P13d10h29R507!799
278254;Footwraps of the Fallen Watch;4;68;60;c;;p;;T14I14P12d19h19R72!800
278266;Legionstriders;4;68;60;m;;p;;T11I12a50R298!805
278274;Summitrider Footpads;4;70;60;l;;p;;T18I15P11d14h14H1.9R144
278301;Phasewalkers;4;65;60;m;;p;;I17d28h28i5R286
278306;Moonstep Slippers;4;65;60;c;;p;;T17I14d10h31m7R69
278316;Froststride Sabatons;4;68;60;p;;p;;T15I22d10h29R530!810
278409;Ashleaf Treads;4;70;60;l;;p;;S16T26H1.2D8R144
278439;Monolith Sabatons;4;68;60;p;;p;;S17T15H1D10R530G10
278444;Boots of Emerald Lightning;4;72;60;m;;p;;A22T11I19H1.2R315
278455;Footwraps of Serenity;4;70;60;c;;p;;T18I11P18d10h29K1R74
278456;Rootbinder's Boots;4;70;60;l;;p;;T21I11d8h24R144!821
278459;Direclaw Greaves;4;70;60;p;;p;;S25I8L23K1R544
278463;Shriekstep Slippers;4;70;60;c;;p;;I19W36H1.3R74
278480;Foreststalker Treads;4;68;60;l;;p;;A21T19K1R141!826
278501;Blackthorne Boots;4;75;60;c;;p;;T12I12P11d12h37R79!828
278503;Boots of Hidden Tracks;4;75;60;l;;p;;A30T12R153!213
278522;Footpads of the Sisterhood;4;70;60;l;;p;;T16I12P16d16h48R144
278556;Sayaadstep Sandals;4;70;60;c;;p;;T12I25P11d13h37R74
278656;Snowrunners;4;65;60;m;;p;;T16I13R286!841
278919;Pulsewalker Boots;4;65;60;m;;p;;A24T12K1R286!849
278930;Stillwater Striders;4;68;60;l;;p;;A26T16R141!852
278937;Flickerstep Treads;4;70;60;m;;p;;S22T14I18R307!848
278961;Earthshaker Sabatons;4;65;60;p;;p;;S18T19e1.3R507J10
278966;Footpads of Secret Trysts;4;70;60;l;;p;;T11I10P20d19h19K1R144
278974;Dreadbound Sabatons;4;72;60;p;;p;;T15d34h34D7R559
278976;Footpads of Final Judgment;4;72;60;c;;p;;T8I19d21h21R76!864
279263;Depleted Thorium Sabatons;4;65;60;p;;;;S14T21d21R507
279268;Rime-encrusted Boots;4;65;60;c;;;;T21P18O20R69
279492;Boots of Gentle Rain;4;68;60;m;;p;;T15I16d11h33m6R298
279496;Broodweaver's Sabatons;4;75;60;p;;p;;T15I14d22h66R581
279840;Renewing Footpads;3;36;;l;;p;;T5I11d4h11R78
279843;Enchanted Sandals;3;36;;c;;p;;T10d9h9R86
279905;Ravasaur Hide Footpads;3;62;;l;;p;;S9T14I11D7R120
279906;Potent Treads;3;62;;l;;p;;S9T14I11D7R120
280017;Octoclaw Chain Boots;3;63;58;m;;p;;A11T16I14R255
280078;Apprentice's Protective Treads;3;57;52;l;;p;;A11T12K1R112
280081;Sad-Sack Sandals;3;57;52;c;;p;;T13K0.5R56!894
280452;Manaflare Boots;4;70;60;c;80;p;2098;T16I13d28h28R74J8
280878;Grimstitch Boots;4;70;60;l;8;p;2099;A24T16H1.3R144J8
280889;Demonheart Boots;4;70;60;c;100;p;2100;T22I17d19h19R74J8
280894;Wildstalker's Greaves;4;70;60;m;4;p;2101;A17T13I12H1.1K1R307J8
280900;Greaves of Glory;4;70;60;p;1;p;2102;S24T17K1R544J8
280906;Sabatons of Glory;4;70;60;p;1;p;2103;S15T23e0.8D10R544J8
280914;Boots of Conviction;4;70;60;c;10;p;2104;T16I24d10h29R74J8
280921;Treads of Conviction;4;70;60;c;10;p;2105;T16I14P13d15h15H1R74J8
280926;Justice Greaves;4;70;60;p;2;p;2106;S16T12I11d16h16K1R544J8
280932;Justice Treads;4;70;60;p;2;p;2107;T16I13d10h29K1m5R544J8
280939;Justice Sabatons;4;70;60;p;2;p;2108;T22I15d12h12e0.8D5R544J8
280945;Spiritcaller Greaves;4;70;60;m;40;p;2109;T16I14P13d13h40R307J8
280953;Spiritcaller Treads;4;70;60;m;40;p;2110;S17T11I10d15h15K1R307J8
280959;Spiritcaller Boots;4;70;60;m;40;p;2111;T16I13d28h28R307J8
280967;Grovekeeper Boots;4;70;60;l;400;p;2112;T16I24d10h29R144J8
280990;Grovekeeper Treads;4;70;60;l;400;p;2113;S17T21H0.8D8R144J8
280996;Grovekeeper Sandals;4;70;60;l;400;p;2115;S13A21T16I8R144J8
281002;Grovekeeper Stompers;4;70;60;l;400;p;2114;T16I14P13d15h15H1R144J8
281993;Gnoll Hide Boots;2;14;9;l;;;;S2R47
282631;Xorothian Footwraps;2;49;44;c;;;;T5I8R44!910
282642;Feather-Stitched Moccasins;2;27;22;l;;;;I5d5R61
284040;Cliff Jumpers;2;44;39;l;;;;A12R82!71
284403;Shapeshifting Sentinel's Strides;3;29;24;l;;p;;A8a16R70
285063;Black Brood Battleguards;3;47;42;p;;p;;S9T13D6R343
285101;Rot-Fused Greaves;2;45;40;m;;;;S6A5T10R171
285269;Thendal Watcher's Boots;2;10;5;m;;;;T1R74
285345;Feather Padded Treads;3;21;16;c;;p;;T6d5h5R26
286616;Matriarch's Prowlers;2;52;47;l;;;;A11R94!175
286751;Ghostfang's Steps;2;12;7;c;;;;P2R16
286987;Violet Sorcerer's Sandals;3;33;28;c;;;2134;T7I11R34
286991;Roused Nature Footwraps;3;32;27;l;;;;T6P9d4h13R73
287000;Skin-Flayed Footguards;3;39;34;l;;;;A9T6a13R82!953
287007;Stretched Footpads;3;44;39;c;;;;T13d5h14m4R44
287021;Defias Enforcer's Prowlers;3;53;48;l;;;2136;T16a28R105
287033;Furbolg Berserker's Boots;3;58;53;p;;;;S18P9e1R417
287038;Naturopathy Footpads;3;59;54;c;;;;P17d7h22p18R58
288828;Arcanist Boots;4;30;;c;80;n;2138;T6I7P6d6h6K0.5R35G5
288831;Felheart Slippers;4;30;;c;100;n;2139;T12I6d9h9R35G3
288839;Boots of Prophecy;4;30;;c;10;n;2140;T8I9P8h9R35G3
288851;Nightslayer Boots;4;30;;l;8;n;2141;A13T9R77G3
288856;Cenarion Boots;4;30;;l;400;n;2142;T8I6P8h9m1R77G3
288863;Earthfury Boots;4;30;;l;40;n;2143;T8I5P11h9R77G3
288875;Giantstalker's Boots;4;30;;l;4;n;2144;A14T7P3R77G3
288885;Lawbringer Boots;4;30;;m;2;n;2145;S3T10I6P5h9m1R163G3
288888;Sabatons of Might;4;30;;m;1;n;2146;S8T13D3R163G3
]==],
[9] = [==[
897;Madwolf Bracers;2;29;24;l;;;;A5T2R40
1974;Mindthrust Bracers;3;22;17;c;;;;T1I5m3R17
2854;Runed Copper Bracers;2;19;14;m;;;;S2T2R72
3202;Forest Leather Bracers;2;24;19;l;;;;A5R37
3205;Inscribed Leather Bracers;2;17;12;l;;;;I3R32
3211;Burnished Bracers;2;19;14;m;;;;S2T2R72
3228;Jimmied Handcuffs;3;28;23;m;;p;;S3T8R92
3230;Black Wolf Bracers;3;27;22;l;;p;;T7a4R63
3323;Ghostly Bracers;2;10;5;c;;;;I1R8
3835;Green Iron Bracers;2;33;28;m;;;;S4T5R91
4260;Guardian Leather Bracers;2;39;34;l;;;;I6d6h6R48
4438;Pugilist Bracers;3;30;25;m;;;;S8T3R95
4796;Owl Bracers;2;25;20;l;;;;I5R37
5783;Murloc Scale Bracers;2;38;33;l;;;;S5T6R47
5943;Rift Bracers;2;25;20;m;;p;;T4d2h2R80
6040;Golden Scale Bracers;2;37;32;m;;;;S6T5R96
6198;Jurassic Wristguards;2;33;28;l;;;;S2A6R43
6403;Mail Combat Armguards;2;33;28;m;;;;A2T6R91
6410;Insignia Bracers;2;33;28;l;;;;A6T2R43
6902;Bands of Serra'kis;3;27;22;l;;p;;S6T3R43
7281;Light Leather Bracers;2;14;9;l;;;;S1A1R30
7386;Green Whelp Bracers;2;38;33;l;;;;I8N9R47
8198;Turtle Scale Bracers;2;42;37;m;;;;T5I5d6h6R104
8205;Tough Scorpid Bracers;2;44;39;m;;;;A7I6R107
9432;Skullplate Bracers;3;42;40;p;;;;S5T9P5R163
9433;Forgotten Wraps;3;46;41;c;;;;A3T4I12R29
9448;Spidertank Oilrag;3;34;29;c;;p;;d9h9m3R22
10333;Scarlet Wristguards;3;36;31;m;;;163;T11R104
10632;Slimescale Bracers;3;49;44;m;;;;I4P13d3h9R129
11679;Rubicund Armguards;3;55;50;m;;p;;A8T14I3R143
11962;Manacle Cuffs;3;55;;c;;p;;I15d7h7R34
12546;Aristocratic Cuffs;3;54;49;c;;;;I15d4h11R34
12550;Runed Golem Shackles;3;53;48;p;;;;S14D5R244
12626;Funeral Cuffs;3;59;54;c;;p;;I14d6h18R37G7
12936;Battleborn Armbraces;3;63;58;p;;p;;P7H1K1R287
12966;Blackmist Armguards;3;63;58;l;;p;;S5T13H1R77G7
12999;Drakewing Bands;3;25;20;l;;;;T3P6R41
13012;Yorgen Bracers;3;27;22;m;;;;S6A3T3R91
13076;Giantslayer Bracers;3;48;43;p;;;;S10A5T6R223
13106;Glowing Magical Bracelets;3;31;26;c;;;;S3I8R21
13107;Magiskull Cuffs;3;62;57;c;;;;T7I17R38
13119;Enchanted Kodo Bracers;3;39;34;l;;;;I4P10R52
13120;Deepfury Bracers;3;55;50;l;;;;S4A15T4R69
13135;Lordly Armguards;3;59;54;m;;;;S7A7T8I7P8R153
13179;Brazecore Armguards;3;60;55;m;;p;;T10I8d8h8m4R155
13199;Crushridge Bindings;3;41;36;m;;;;S5T11R113
13208;Bleak Howler Armguards;3;61;56;l;;p;;I9P14d5h15R75
13211;Slashclaw Bracers;3;60;55;m;;p;;A7T7P9H1R155
13400;Vambraces of the Sadist;3;60;55;p;;p;;S7T8K1R274
13528;Twilight Void Bracers;3;62;57;m;;p;;I7N11R160G15
13537;Chillhide Bracers;3;60;55;l;;p;;T7D4R74Y15
13951;Vigorsteel Vambraces;3;62;57;p;;p;;A7T17H0.3R283
13958;Wyrmthalak's Shackles;3;60;;c;;p;;P15d7h20R37
13969;Loomguard Armbraces;3;61;56;m;;p;;T6I7d10h29m3R157
14147;Cavedweller Bracers;3;18;13;m;;p;;S2P3R78
14148;Crystalline Cuffs;3;18;13;c;;p;;T2P3R15
14375;Sanguine Cuffs;2;25;20;c;;;;T4P2R17
14402;Resilient Bands;2;29;24;c;;;;T4P4R18
14416;Stonecloth Bindings;2;34;29;c;;;;T4I5R20
14419;Silksand Bracers;2;38;33;c;;;;T6P5R22
14550;Bladebane Armguards;4;49;44;l;;n;;S6A10T10P8R69
14561;Prospector's Cuffs;2;17;12;l;;;;A2T1R32
14569;Bristlebark Bindings;2;22;17;l;;;;S2A3R35
14580;Dokebi Bracers;2;27;22;l;;;;I3P4R39
14600;Warden's Wristbands;2;40;35;l;;;;A3I8R48
14629;Necropile Cuffs;3;61;56;c;;p;122;T12I11P4d6h6R38
14654;Scorpashi Wristbands;2;44;39;l;;;;A6T7I1R52
14723;War Paint Bindings;2;17;12;m;;;;T3R69
14743;Hulking Bands;2;22;17;m;;;;T3P2R76
14759;Enduring Bracers;2;34;29;m;;;;S3A2T5R92
14770;Ravager's Armguards;2;40;35;m;;;;S7A4R101
14788;Protector Armguards;2;49;44;m;;;;T11P3R117
15084;Wicked Leather Bracers;2;53;48;l;;;;A11T5R61
15092;Runic Leather Bracers;2;55;50;l;;;;I10d10h10R63
15860;Blinkstrike Armguards;2;60;;p;;p;;S4K0.5R249!272
16370;Knight-Captain's Silk Cuffs;3;60;55;c;80;pun;;T15I7P3R37
16394;Knight-Captain's Leather Bracers;3;60;55;l;8;pun;;A15T9R74
16395;Knight-Captain's Dragonhide Armsplints;3;60;55;l;400;pun;;T14I10R74
16402;Knight-Captain's Chain Armguards;3;60;55;m;4;pun;;S5A17R155
16404;Knight-Captain's Plate Wristguards;3;60;55;p;1;pun;;S10T14R274
16412;Knight-Captain's Lamellar Armsplints;3;60;55;p;2;pun;;S7T13I7R274
16438;Marshal's Silk Bracers;4;65;60;c;80;pun;;T10I19P10R44
16445;Marshal's Dragonhide Bracers;4;65;60;l;400;pun;;T10I19P10R86
16460;Marshal's Leather Armsplints;4;65;60;l;8;pun;;S10A19T10R86
16461;Marshal's Chain Bracers;4;65;60;m;4;pun;;A20T10I7R182
16469;Marshal's Lamellar Armguards;4;65;60;p;2;pun;;S14T19I4R323
16481;Marshal's Plate Bracers;4;65;60;p;1;pun;;S17A7T17R323
16486;First Sergeant's Silk Cuffs;3;63;58;c;190;pu;;T17I7R39
16493;Legionnaire's Dragonhide Armguards;3;60;55;l;400;pun;;T14I10R74
16497;First Sergeant's Leather Armguards;3;63;58;l;8;pu;;A7T17R77
16512;Legionnaire's Plate Bracers;3;60;55;p;1;pun;;S10T14R274
16517;Legionnaire's Chain Bracers;3;60;55;m;4;pun;;S5A17R155
16532;First Sergeant's Mail Wristguards;3;63;58;m;44;pu;;T17I7R162
16538;General's Silk Cuffs;4;65;60;c;80;pun;;T10I19P10R44
16546;General's Plate Armguards;4;65;60;p;1;pun;;S17A7T17R323
16553;General's Dragonhide Bracers;4;65;60;l;400;pun;;T10I19P10R86
16559;General's Leather Armsplints;4;65;60;l;8;pun;;S10A19T10R86
16570;General's Chain Wristguards;4;65;60;m;4;pun;;A20T10I7R182
16576;General's Mail Bracers;4;65;60;m;40;pun;;T19I10P10R182
16671;Bindings of Elements;3;57;52;m;;;187;T7I8P10d5h5H0.3R148
16681;Beaststalker's Bindings;3;57;52;m;;;186;A15T8R148
16683;Magister's Bindings;3;57;52;c;;;181;T6I13P6i2R35
16697;Devout Bracers;3;57;52;c;;;182;T7I8P10d4h11R35
16703;Dreadmist Bracers;3;57;52;c;;;183;T10I11P5d5h5R35
16710;Shadowcraft Bracers;3;57;52;l;;;184;A15T7R71
16714;Wildheart Bracers;3;57;52;l;;;185;S5I15d3h9R71
16722;Lightforge Bracers;3;57;52;p;;;188;S8A5T10I7R261
16735;Bracers of Valor;3;57;52;p;;;189;S7A3T14P2D2R261
17014;Dark Iron Bracers;4;59;54;p;;;;T7R394X18
17563;Knight-Captain's Dreadweave Bracers;3;60;55;c;100;pun;;T15I7P3R37
17575;Legionnaire's Dreadweave Bracers;3;60;55;c;100;pun;;T15I7P3R37
17582;Marshal's Dreadweave Cuffs;4;65;60;c;100;pun;;T10I19P10R44
17587;General's Dreadweave Bracers;4;65;60;c;100;pun;;T10I19P10R44
17595;Knight-Captain's Satin Cuffs;3;60;55;c;10;pun;;T15I7P3R37
17606;Marshal's Satin Bracers;4;65;60;c;10;pun;;T10I19P10R44
17615;Legionnaire's Satin Cuffs;3;60;55;c;10;pun;;T15I7P3R37
17619;General's Satin Bracers;4;65;60;c;10;pun;;T10I19P10R44
17714;Bracers of the Stone Princess;3;54;49;m;;p;;T6I5a28R141
17746;Noxxion's Shackles;3;51;46;p;;p;;S5T9R235J10
18263;Flarecore Wraps;4;64;60;c;;;;I8m9R43X7
18296;Marksman Bands;3;56;51;m;;;;A12T8R146!423
18351;Magically Sealed Bracers;3;61;56;p;;p;;D5R359!120
18375;Bracers of the Eclipse;3;62;57;l;;p;;A10T9a24R76
18394;Demon Howl Wristguards;3;62;57;m;;p;;T17a10R160!453
18429;First Sergeant's Plate Bracers;3;63;58;p;1;pu;;S7T17R287
18430;First Sergeant's Plate Bracers;3;50;45;p;1;pu;;S6T14R231
18432;First Sergeant's Mail Wristguards;3;50;45;m;44;pu;;T14I6R131
18434;First Sergeant's Dragonhide Armguards;3;63;58;l;400;pu;;T17I7R77
18435;First Sergeant's Leather Armguards;3;50;45;l;8;pu;;A6T14R64
18436;First Sergeant's Dragonhide Armguards;3;50;45;l;400;pu;;T14I6R64
18437;First Sergeant's Silk Cuffs;3;50;45;c;190;pu;;T14I6R31
18445;Sergeant Major's Plate Wristguards;3;63;58;p;3;pu;;S7T17R287
18447;Sergeant Major's Plate Wristguards;3;50;45;p;3;pu;;S6T14R231
18448;Sergeant Major's Chain Armguards;3;63;58;m;4;pu;;T17I7R162
18449;Sergeant Major's Chain Armguards;3;50;45;m;4;pu;;T14I6R131
18452;Sergeant Major's Leather Armsplints;3;63;58;l;8;pu;;A7T17R77
18453;Sergeant Major's Leather Armsplints;3;50;45;l;8;pu;;A6T14R64
18454;Sergeant Major's Dragonhide Armsplints;3;63;58;l;400;pu;;T17I7R77
18455;Sergeant Major's Dragonhide Armsplints;3;50;45;l;400;pu;;T14I6R64
18456;Sergeant Major's Silk Cuffs;3;63;58;c;190;pu;;T17I7R39
18457;Sergeant Major's Silk Cuffs;3;50;45;c;190;pu;;T14I6R31
18458;Modest Armguards;2;60;55;m;;p;;I10d12h12R141
18459;Gallant's Wristguards;2;60;55;p;;p;;I10d7h22R249
18497;Sublime Wristguards;3;60;55;c;;p;;T6I10P6d12h12R37
18508;Swift Flight Bracers;3;62;57;m;;;;T7r41R160
18525;Bracers of Prosperity;3;63;58;l;;p;;T8I10P5d7h22R77
18533;Gordok Bracers of Power;3;63;58;p;;p;;S17T7R287
18700;Malefic Bracers;3;58;53;l;;;;A6T16D2R72
18709;Arena Wristguards;3;50;45;c;;;;P6K1R31
18710;Arena Bracers;3;50;45;l;;;;A6T14R64
18711;Arena Bands;3;50;45;m;;;;T6a28R131
18712;Arena Vambraces;3;50;45;p;;;;T6R371
18726;Magistrate's Cuffs;3;59;54;l;;p;;T15D7R73
18741;Morlune's Bracer;3;61;56;p;;;;I12P11d5h15R279
18754;Fel Hardened Bracers;3;62;57;p;;p;;S12T12D3R283
18948;Barbaric Bracers;3;32;27;l;;;;S4A4T6R47
19508;Branded Leather Bracers;3;42;37;l;;p;;T6a20R55
19578;Berserker Bracers;4;65;60;p;;pu;;S19A8T11R323;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19580;Berserker Bracers;4;55;50;p;;pu;;S17A7T9R275;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19581;Berserker Bracers;4;45;40;p;;pu;;S14A6T8R229;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19582;Windtalker's Wristguards;4;65;60;m;;p;;T8I8P7a38R182;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19583;Windtalker's Wristguards;4;55;50;m;;p;;T7I6P6a34R156;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19584;Windtalker's Wristguards;4;45;40;m;;p;;T6I6P5a28R130;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19587;Forest Stalker's Bracers;4;65;60;l;;p;;S11A19T8R86;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19589;Forest Stalker's Bracers;4;55;50;l;;p;;S9A17T7R75;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19590;Forest Stalker's Bracers;4;45;40;l;;p;;S8A14T6R64;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19595;Dryad's Wrist Bindings;4;65;60;c;;p;;T8I8P7d22h22R44;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19596;Dryad's Wrist Bindings;4;55;50;c;;p;;T7I6P6d20h20R37;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19597;Dryad's Wrist Bindings;4;45;40;c;;p;;T6I6P5d16h16R31;Silverwing Sentinels - Exalted, Warsong Outriders - Exalted
19687;Primal Batskin Bracers;3;65;60;l;;;441;A14T7H1R79;Leatherworking (300)
19824;Zandalar Vindicator's Armguards;4;61;;p;1;p;474;S13A13T13R304
19827;Zandalar Freethinker's Armguards;4;61;;p;2;p;475;S12A6T12I10h11R304
19830;Zandalar Augur's Bracers;4;61;;m;40;p;476;T12I11d13h13m4R172
19833;Zandalar Predator's Bracers;4;61;;m;4;p;477;T10I10r34m4R172
19836;Zandalar Madcap's Bracers;4;61;;l;8;p;478;S9A14T14R82
19840;Zandalar Haruspex's Bracers;4;61;;l;400;p;479;T9I11P11h24R122
19843;Zandalar Confessor's Wraps;4;61;;c;10;p;480;T10I11P12h24R41
19846;Zandalar Illusionist's Wraps;4;61;;c;80;p;482;T11I11P9d14h14R41
19848;Zandalar Demoniac's Wraps;4;61;;c;100;p;481;T15I8d16h16R41
20476;Sandstalker Bracers;3;62;57;m;;;;T7R160J15
20481;Spitfire Bracers;3;62;57;m;;;;A9I9P9d8h8R160
21184;Deeprock Bracers;4;62;;p;;p;;S19A10T8R309
21186;Rockfury Bracers;4;62;;c;;p;;T7d27h27H1R42
21584;Bracers of Eternal Reckoning;4;88;60;m;;pn;;A26T20R242
21587;Wristguards of Castigation;4;88;60;p;;pn;;S8T15I13h40m4R431
21588;Wristguards of Elemental Fury;4;88;60;m;;pn;;T11I13d25h25m6R242
21594;Bracers of the Fallen Son;4;88;60;l;;pn;;T10I15d27h27H1R111
21602;Qiraji Execution Bracers;4;81;60;l;;p;;S15A16T14H1R103
21604;Bracelets of Royal Redemption;4;81;60;c;;p;;T8I10P9h53R54
21611;Burrower Bracers;4;81;60;c;;p;;T10I13d28h28R54
21618;Hive Defiler Wristguards;4;78;60;p;;p;;S23A18R384
21996;Bracers of Heroism;3;65;;p;;p;511;S9A5T14D3R296
22004;Darkmantle Bracers;3;65;;l;;p;512;S7A15T7R79
22011;Beastmaster's Bindings;3;65;;m;;p;515;A16T7I5R167
22063;Sorcerer's Bindings;3;65;;c;;p;517;T8I12P5d8h8R40
22071;Deathmist Bracers;3;65;;c;;p;518;T12I12d8h8R40
22079;Virtuous Bracers;3;65;;c;;p;514;T8I8P8d9h9m2R40
22088;Soulforge Bracers;3;65;;p;;p;516;S9T10I9d8h8R296
22095;Bindings of The Five Thunders;3;65;;m;;p;519;T10I9P9d8h8R167
22108;Feralheart Bracers;3;65;;l;;p;513;S6A6T6I12P5d5h5R79
22204;Wristguards of Renown;3;60;55;l;;p;;S9A10T10R74
22205;Black Steel Bindings;3;57;52;p;;p;;S10A7T10R261
22313;Ironweave Bracers;3;61;56;c;190;p;520;T14I8H0.5R108
22423;Dreadnaught Bracers;4;88;60;p;;p;523;S14T28D5R431
22424;Redemption Wristguards;4;88;60;p;;p;528;T22I15h31m4R431
22443;Cryptstalker Wristguards;4;88;60;m;;p;530;A26T16H1R242
22471;Earthshatter Wristguards;4;88;60;m;;p;527;T17I18h33m4R242
22483;Bonescythe Bracers;4;88;60;l;;p;524;A26T14K1R111
22495;Dreamwalker Wristguards;4;88;60;l;;p;521;T14I16h40m5R111
22503;Frostfire Bindings;4;88;60;c;;p;526;T14I15d27h27i3R58
22511;Plagueheart Bindings;4;88;60;c;;p;529;T23I14d23h23R58
22519;Bindings of Faith;4;88;60;c;;p;525;T11I15P17h40R58
22655;Glacial Wrists;4;80;60;c;;;;T20d12h12R53Y20
22663;Polar Bracers;4;80;60;l;;;;A12T20R102Y20
22665;Icy Scale Bracers;4;80;60;m;;;;T17a32R221Y20
22667;Bracers of Hope;4;60;;c;;p;;T10I11P12d6h18R41
22668;Bracers of Subterfuge;4;60;;l;;p;;S10A15T12R81
22671;Icebane Bracers;4;80;60;p;;;;S6T13D5R393Y24
246056;Inquisition Armbraces;4;98;60;p;2;p;1963;T13I29H3e1R477
250535;Hard Gold Bracers;2;37;32;m;;;;S6d6h6R96
250581;Officer's Wristguards;3;50;45;p;;p;;S11A6T8R231
250582;Sentinel's Wristguards;3;50;45;p;;p;;S6T11D8R231
250583;Warder's Wristguards;3;50;45;p;;p;;T11d7h7D8R231
250584;Prefect's Wristguards;3;50;45;p;;p;;T6I8d8h23R231
250585;Justicar's Wristguards;3;50;45;p;;p;;S6T8d12h12R231
250590;Blessed Plate Bracers;2;57;52;p;;;1968;S11T6d4h4R237
252539;Prowler's Leather Bracers;3;50;45;l;;p;;S9A7T6I5R64
252540;Skulker's Leather Bracers;3;50;45;l;;p;;S7A9T6P5R64
252541;Warden's Leather Bracers;3;50;45;l;;p;;S7A6T9R116
252542;Skycaller's Leather Bracers;3;50;45;l;;p;;T6I7P5d10h10R64
252543;Mender's Leather Bracers;3;50;45;l;;p;;T5I7P6d6h19R64
252570;Stalker's Mail Bracers;3;50;45;m;;p;;A9T7I6P5R131
252571;Skycaller's Mail Bracers;3;50;45;m;;p;;T6I7P5d10h10R131
252572;Skirmisher's Mail Bracers;3;50;45;m;;p;;S9T6I5d8h8R131
252573;Mender's Mail Bracers;3;50;45;m;;p;;T5I7P6d6h19R131
252593;Charged Scorpid Bracers;2;56;51;m;;;;I7P6d9h9R132
254019;Earthen Silk Cuffs;2;40;35;c;;;;P5d4h10R23
254061;Nethergeld Cuffs;3;50;45;c;;p;;T7I7P5d7h20R31
254063;Netherfroth Cuffs;3;50;45;c;;p;;T7I7P5O13R31
254065;Netherflame Cuffs;3;50;45;c;;p;;T7I7P5F13R31
254067;Netherpearl Cuffs;3;50;45;c;;p;;T7I7P5W13R31
254069;Nethershine Cuffs;3;50;45;c;;p;;T7I7P5C13R31
254071;Netherlight Cuffs;3;50;45;c;;p;;T7I7P5L13R31
254131;Earthenweave Cuffs;2;60;55;c;;;;P10d8h22R34
260183;Sacred Bangle;3;55;;l;;p;;T12P6d8h8R69
269501;Elven Chain Wristguards;2;60;55;c;;;;T10d5h5R184
270032;Cultist's Armguards;3;29;;l;;p;;T7a10R44
270068;Stromgarde Bracers;2;39;;m;;p;;S8T3R99
270073;Stromgarde Cuffs;2;40;;m;;p;;S8T3R101
270121;Private Rocknot's Spare Bracers;3;55;;p;;p;;S10T9P8R252
270124;Warpwood Bracers;3;57;;l;;p;;S10A10p9R71
270125;Satyrhide Armbands;3;57;;m;;p;;A14I9R148
271096;Aetherwisp Bracers;3;18;13;c;;p;;d3h3R45
271202;Witherbite Bracers;3;20;15;l;;p;;A4d5h5R37
272186;Overgrown Cuffs;3;43;1;l;;p;;A7T7a14R56
272454;Premier Magus Cuffs;3;60;55;c;80;p;;T15I6d7h7R37
272461;Premier Kodohide Armguards;3;60;55;l;400;p;;T14I9d4h11R74
272465;Premier Shadowhide Armguards;3;60;55;l;8;p;;A9T15R74
272483;Premier Chain Bracers;3;60;55;m;4;p;;T15I7a8R155
272497;Premier Linked Wristguards;3;60;55;m;40;p;;S9T14I5R155
272503;Premier Legionnaire's Magus Cuffs;4;68;60;c;80;p;;T21I10d12h12R46
272511;Premier Legionnaire's Mortarplate Armguards;4;68;60;p;1;p;;S13T22R337
272518;Premier Legionnaire's Dragonhide Bracers;4;68;60;l;400;p;;S12A7T21R90
272524;Premier Legionnaire's Shadowhide Armsplints;4;68;60;l;8;p;;A13T22R90
272535;Premier Legionnaire's Chain Wristguards;4;68;60;m;4;p;;T22I10a12R190
272541;Premier Legionnaire's Linked Bracers;4;68;60;m;40;p;;S12T21I7R190
272551;Premier Felweave Bracers;3;60;55;c;100;p;;T15I6d7h7R37
272555;Premier Legionnaire's Felweave Bracers;4;68;60;c;100;p;;T21I10d12h12R46
272567;Premier Satin Cuffs;3;60;55;c;10;p;;T15I6d7h7R37
272571;Premier Legionnaire's Satin Bracers;4;68;60;c;10;p;;T21I10d12h12R46
272579;Premier Mortarplate Bracers;3;60;55;p;1;p;;S9T15R274
272580;First Sergeant's Plate Bracers;3;50;45;p;1;pu;;S6T14R231
272581;First Sergeant's Mail Wristguards;3;50;45;m;44;pu;;T14I6R131
272582;Premier Dragonhide Armguards;3;60;55;l;400;p;;S7A4T15R74
272702;Premier Silk Cuffs;3;60;55;c;80;p;;T15I6d7h7R37
272706;Premier Leather Bracers;3;60;55;l;8;p;;A9T15R74
272707;Premier Beasthide Armsplints;3;60;55;l;400;p;;S7A4T15R74
272721;Premier Chevalier Armsplints;3;60;55;p;2;p;;S9T14I5R274
272747;Premier Knight-Captain's Silk Bracers;4;68;60;c;80;p;;T21I10d12h12R46
272754;Premier Knight-Captain's Beasthide Bracers;4;68;60;l;400;p;;S12A7T21R90
272769;Premier Knight-Captain's Leather Armsplints;4;68;60;l;8;p;;A13T22R90
272770;Premier Knight-Captain's Chainmail Bracers;4;68;60;m;4;p;;T22I10a12R190
272778;Premier Knight-Captain's Chevalier Armguards;4;68;60;p;2;p;;S12T21I7R337
272790;Premier Knight-Captain's Plate Bracers;4;68;60;p;1;p;;S13T22R337
272795;Premier Dreadweave Bracers;3;60;55;c;100;p;;T15I6d7h7R37
272806;Premier Knight-Captain's Dreadweave Cuffs;4;68;60;c;100;p;;T21I10d12h12R46
272811;Premier Voidcloth Cuffs;3;60;55;c;10;p;;T15I6d7h7R37
272822;Premier Knight-Captain's Voidcloth Bracers;4;68;60;c;10;p;;T21I10d12h12R46
272828;Premier Plate Wristguards;3;60;55;p;1;p;;S9T15R274
272830;Premier Chainmail Armguards;3;60;55;m;4;p;;T15I7a8R155
272834;Premier Dreamhide Armsplints;3;60;55;l;400;p;;T14I9d4h11R74
272835;Premier Lunarhide Armsplints;3;60;55;l;400;p;;T15I7d5h5R74
273036;Graveweave Bindings;3;31;26;c;;p;;S6d5h5m2R21
273293;Bandsaw Wristbands;3;21;16;m;;p;;T5R82!706
273327;Premier Knight-Captain's Luminous Armguards;4;68;60;p;2;p;;T21I12d6h19R337
273339;Premier Legionnaire's Mail Bracers;4;68;60;m;40;p;;T21I10d12h12R190
273347;Premier Legionnaire's Ringmail Bracers;4;68;60;m;40;p;;T21I12d6h19R190
273353;Premier Mail Wristguards;3;60;55;m;40;p;;T15I6d7h7R155
273361;Premier Ringmail Wristguards;3;60;55;m;40;p;;T14I9d4h11R155
273364;Premier Luminous Armsplints;3;60;55;p;2;p;;T14I9d4h11R274
273381;Premier Wyrmhide Armguards;3;60;55;l;400;p;;T15I7d5h5R74
273389;Premier Knight-Captain's Lunarhide Bracers;4;68;60;l;400;p;;T22I10d7h7R90
273397;Premier Knight-Captain's Dreamhide Bracers;4;68;60;l;400;p;;T21I12d6h19R90
273409;Premier Legionnaire's Wyrmhide Bracers;4;68;60;l;400;p;;T22I10d7h7R90
273417;Premier Legionnaire's Kodohide Bracers;4;68;60;l;400;p;;T21I12d6h19R90
273425;Premier Knight-Captain's Mooncloth Bracers;4;68;60;c;10;p;;T21I12d6h19R46
273430;Premier Legionnaire's Silken Bracers;4;68;60;c;10;p;;T21I12d6h19R46
273444;Premier Mooncloth Cuffs;3;60;55;c;10;p;;T14I9d4h11R37
273450;Premier Silken Cuffs;3;60;55;c;10;p;;T14I9d4h11R37
273808;Bridgebreaker Bindings;3;29;24;c;;p;;d3h9R20X7
274182;Premier Flatmail Wristguards;3;60;55;m;40;p;;S9T14I5R155
274186;Premier Knight-Captain's Flatmail Bracers;4;68;60;m;40;p;;S12T21I7R190
274201;Premier Knight-Captain's Scalemail Bracers;4;68;60;m;40;p;;T21I10d12h12R190
274209;Premier Knight-Captain's Linkmail Bracers;4;68;60;m;40;p;;T21I12d6h19R190
274215;Premier Scalemail Wristguards;3;60;55;m;40;p;;T15I6d7h7R155
274223;Premier Linkmail Wristguards;3;60;55;m;40;p;;T14I9d4h11R155
274229;Premier Scaled Armsplints;3;60;55;p;2;p;;S9T14I5R274
274234;Premier Legionnaire's Scaled Armguards;4;68;60;p;2;p;;S12T21I7R337
274248;Premier Legionnaire's Lamellar Armguards;4;68;60;p;2;p;;T21I12d6h19R337
274257;Premier Lamellar Armsplints;3;60;55;p;2;p;;T14I9d4h11R274
274380;Decaying Flesh Bands;3;42;37;c;;p;;A9R27J13
274599;Oathbound Bracers;3;39;34;l;;p;;A6H0.9R52
274600;Berserker Shackles;3;39;34;m;;p;;S7D6R109
274750;Reflective Wristguards;2;45;40;p;;p;;I8d3h9R191;Gadgetzan - Friendly
275739;Wild Wristguards;3;61;;l;;p;;S14T7P7R75
276736;Seascale Bracers;3;52;47;m;;p;;T8d10i3R136
276884;Verek's Loyal Wraps;3;56;51;c;;p;;P14d7h20R35
276993;Cloudy Skyforged Wristguards;2;10;5;m;;;;S1R47
277005;Cloudy Windraveled Armguards;2;10;5;l;;;;I1R24
277011;Cloudy Stormsewn Cuffs;2;10;5;c;;;;I1R8
277017;Azure Skyforged Wristguards;2;10;5;m;;;;S1R47
277029;Azure Windraveled Armguards;2;10;5;l;;;;I1R24
277035;Azure Stormsewn Cuffs;2;10;5;c;;;;I1R8
278210;Moonwake Bands;4;65;60;c;;p;;T10P12d15h15H1R44
278213;Stormroot Bindings;4;65;60;m;;p;;T10I7P6d21h21R182J7
278250;Sporebloom Bracers;4;65;60;l;;p;;T10I7d9h26R86J10!797
278257;Spiritbound Wristguards;4;68;60;m;;p;;T10I9P15d10h29R190
278300;Astral Bindings;4;65;60;l;;p;;S10T18e0.9D6R86
278321;Snowdrift Bindings;4;68;60;m;;p;;T12I19d6h18K0.5R190
278322;Bearclaw Bracers;4;68;60;p;;p;;S14T15K1R337
278434;Specterskin Bracers;4;68;60;c;;p;;T10I10P6d9h26R46G10
278435;Bands of the Abyss;4;68;60;l;;p;;A17T8a16R90!817
278445;Vambraces of Bound Spirit;4;70;60;p;;p;;S9T19D4y0.8R346
278458;Bracers of Natural Order;4;70;60;m;;p;;S16T12I11d9h9R195
278473;Sky-Shorn Bracers;4;72;60;m;;p;;A15T5I13R201!811
278499;Kindred Bands;4;75;60;m;;p;;A19T12I11H1R208
278502;Stillwind's Bindings;4;75;60;l;;p;;A15T11H1R97!373
278505;Shackles of Lost Sisters;4;75;60;c;;p;;T15P13d14h42R50
278507;Dream Prison Shackles;4;75;60;p;;p;;T17d20h20H0.9D5R370
278542;Dreamsap Wristguards;4;68;60;l;;p;;T7I10P11d12h12H1R90
278545;Dawnbloom Bracers;4;68;60;p;;p;;T12I17R337!836
278549;Bracers of Royal Authority;4;68;60;p;;p;;S23T10H0.5R337
278570;Mardenholde Armbands;3;63;58;c;;p;;T10I10L15R39
278657;Deepwell Armguards;4;65;60;p;;p;;T13I10d9h26q1R323
278685;Armplates of Dominion;4;75;60;p;;p;;S23T10e1.1R370
278928;Manaflow Bracers;4;68;60;c;;p;;T8I9O21m4R46
278943;Bracers of Elsewhere;4;70;60;m;;p;;T11I8d15h15i5R195
278948;Destructive Bindings;4;72;60;l;;p;;S12A11T11H1.1q1.1R94
278977;Nightwarden Bindings;4;72;60;l;;p;;A19T10H1.5R94
278978;Bracers of Unending Watch;4;72;60;m;;p;;T12I10d10h29q1.3R201
279047;Black Court Bindings;4;75;60;c;;p;;T10F33H1R50
279256;Tranquil Wristguards;4;65;60;m;;;;S16T14I10R182
279494;Vambraces of Echoing Stone;4;75;60;m;;p;;T8I7d23h23K1R208
279511;Rootsilk Cuffs;4;65;60;c;;p;;T13I12d7h22R154
280010;Gargantuan Wristguards;3;63;58;p;;p;;T11P5a20H0.8R287
280061;Spike Crested Bracers;3;60;55;p;;p;;T10a20H0.9R274
280069;Shamanic Wristguards;3;61;56;m;;p;;T13I10m3R157
280208;Bracers of the Unmade King;4;72;60;c;;p;;T13I12d18h18i3R48
280211;Bracers of Borrowed Power;4;72;60;p;;p;;S16A9T12I9L13R356
281926;Bound Bracers;2;23;18;c;;;;I3O4R16
282716;Imbued Scaled Cuffs;2;32;27;m;;;;S5d5h5R89
283471;Fellicent's Bindings;2;14;9;c;;;;T2R12
284091;Scarlet Forgemaster's Bindings;3;64;59;p;;p;;A11T11R292!311
284320;Flayed Scorpid Bands;2;13;8;l;;;;A1T1R28
285093;Ripscaled Cuffs;2;41;36;l;;;;A6T6R49
286981;Death Bindings;3;21;16;m;;;;S5P2R82
286985;Thicket Bindings;3;31;26;l;;;;T8H0.5R46
286998;Deep Flora Bindings;3;39;34;c;;;;T4d7h20R25!952
287023;Iron-Wrought Cuffs;3;53;48;p;;;;T8P7D8R244
287028;Tormented Cuffs;3;58;53;c;;;;T13d9h9p14R36
287030;Blackmaw Bindings;3;59;54;m;;;;A14P6d10h10R153
287039;Tattered Explorer's Cuffs;3;60;55;l;;;;S8T13d5h15R74
287041;Time-Forgotten Bindings;3;60;55;m;;;;T13P5H1R155
288827;Arcanist Bindings;4;30;;c;80;n;2138;T4I7P3d6h6m1R23
288832;Felheart Bracers;4;30;;c;100;n;2139;T9I5P4d6h6R23
288846;Vambraces of Prophecy;4;30;;c;10;n;2140;T4I7P5h12m1R23
288852;Nightslayer Bracelets;4;30;;l;8;n;2141;A10T7R49
288857;Cenarion Bracers;4;30;;l;400;n;2142;T6I7P6d3h3R49
288866;Earthfury Bracers;4;30;;l;40;n;2143;T5I8P5d3h3R49
288876;Giantstalker's Bracers;4;30;;l;4;n;2144;A10T5I3P2R49
288883;Lawbringer Bracers;4;30;;m;2;n;2145;S5T5I4P5m2R104
288887;Bracers of Might;4;30;;m;1;n;2146;S5T11R104
]==],
[10] = [==[
720;Brawler Gloves;3;28;23;l;;;;S8T7R62
867;Gloves of Holy Might;4;42;37;l;;;;a10K1R86!8
888;Naga Battle Gloves;3;27;22;l;;p;;S4T4d5h15R61
1659;Engineering Gloves;2;40;35;c;;;;S8I8R33
1945;Woodworking Gloves;2;18;13;l;;;;I3P2R46
1978;Wolfclaw Gloves;3;27;22;l;;;;S5A6T6R61
2274;Sapper's Gloves;2;17;12;m;;;;S3A2R99
2312;Fine Leather Gloves;2;15;10;l;;;;I2d2h2R43
2564;Elven Spirit Claws;3;50;45;l;;;;I5P9N21R91
3341;Gauntlets of Ogre Strength;2;32;27;m;;;;S3a16R128
3472;Runed Copper Gauntlets;2;12;7;m;;;;S1T1R77
4040;Nightsky Gloves;2;34;29;c;;;;T7I6R29
4042;Aurora Gloves;2;39;34;c;;;;A8I8R32
4239;Embossed Leather Gloves;2;13;8;l;;;;A1T1R41
4247;Hillman's Leather Gloves;2;29;24;l;;;;T6d5h5R57
4248;Dark Leather Gloves;2;26;21;l;;;;R54!74
4253;Toughened Leather Gloves;3;27;22;l;;;;S6A6T3R61
4307;Heavy Linen Gloves;2;10;5;c;;;;d1h1R12
4310;Heavy Woolen Gloves;2;17;12;c;;;;I2d2h2R19
4318;Gloves of Meditation;2;26;21;c;;;;P7d5h5R25
4319;Azure Silk Gloves;2;29;24;c;;;;P3O10R26
4767;Coppercloth Gloves;2;15;10;c;;;;S3R17
4768;Adept's Gloves;3;17;12;c;;p;;T5I5R21
5195;Gold-flecked Gloves;3;22;17;c;;p;;S7R25X5
5970;Serpent Gloves;3;23;18;c;;p;;A6d7h7R25
6202;Fingerless Gloves;2;13;8;c;;;;A2R15
6408;Insignia Gloves;2;34;29;l;;;;S7A6R62
6419;Glyphed Mitts;2;38;33;l;;;;S8A7R66
6628;Raven's Claws;2;24;19;c;;;;T5I4R24
6733;Ironforge Gauntlets;2;28;23;m;;;;a12R170
6906;Algae Fists;3;28;23;m;;p;;S8T5R132J5
7047;Hands of Darkness;2;29;24;c;;;;P5W9R26
7049;Truefaith Gloves;2;30;25;c;;;;I3d5h15R27
7284;Red Whelp Gloves;2;24;19;l;;;;R52!126
7285;Nimble Leather Gloves;2;24;19;l;;;;A4T4R52
7348;Fletcher's Gloves;2;25;20;l;;;;K1R53!128
7349;Herbalist's Gloves;2;27;22;l;;;;R55!129
7358;Pilferer's Gloves;2;28;23;l;;;;A8R56
7359;Heavy Earthen Gloves;2;29;24;l;;;;a16R57
7690;Ebon Vise;3;35;30;l;;p;;S4A6T8R70
7724;Gauntlets of Divinity;3;44;39;m;;p;;T7a32R168
7756;Dog Training Gloves;3;36;31;l;;p;;a24R71!147
7938;Truesilver Gauntlets;3;45;40;p;;;;S16T7R300
8110;Hibernal Gloves;2;47;42;c;;;;A10I10R38
8121;Heraldic Gloves;2;47;42;l;;;;S10A10R79
8128;Myrmidon's Gauntlets;2;49;44;m;;;;T11I10R168
8260;Serpentskin Gloves;2;52;47;l;;;;S11A11R86
8267;Ebonhold Gauntlets;2;54;49;m;;;;I7P14R183
8314;Alabaster Plate Gauntlets;2;53;48;p;;;;S14A7R317
8346;Gauntlets of the Sea;3;46;41;l;;;;A7d18h6R85!160
8347;Dragonscale Gauntlets;3;45;40;m;;;;A6T7K1R171
9395;Gloves of Old;3;34;29;c;;;;I5P12R32
9435;Reticulated Bone Gauntlets;3;36;31;m;;;;S13T5R149
9445;Grubbis Paws;3;34;29;m;;p;;S6A5P9R144
9491;Hotshot Pilot's Gloves;3;32;27;c;;;;A4T5I8P5R31
10003;Black Mageweave Gloves;2;43;38;c;;;;d15h15R35
10019;Dreamweave Gloves;3;45;40;c;;;;I4P7d18h18R41
10331;Scarlet Gauntlets;3;38;33;m;;;163;S12A10R153
10401;Blackened Defias Gloves;3;19;14;l;;;161;S6T2R52
10413;Gloves of the Fang;3;19;14;l;;;162;S4A6R52
10584;Stormgale Fists;3;36;31;m;;;;S10T3P7R149
10631;Murkwater Gauntlets;3;46;41;m;;;;S13T12I5R174
10760;Swine Fists;3;42;37;l;;p;;S8A8R79!228
10765;Bonefingers;3;43;38;l;;p;;T9I9m4R81
10808;Gloves of the Atal'ai Prophet;3;55;50;c;;p;;T6P20d4h13R49
10919;Apothecary Gloves;2;20;;c;;p;;d4h4R21!239
11634;Silkweb Gloves;3;54;49;c;;p;;T14I13d4h11m3R48
11665;Ogreseer Fists;3;54;49;l;;p;;T9I10P10d13h13R97
11730;Savage Gladiator Grips;3;57;52;m;;p;1;S5A9T14I12R211
11745;Fists of Phalanx;3;56;51;p;;p;;S20T9a4R367!98
11814;Molten Fists;3;58;53;m;;p;;A10T11I11R215X10
11867;Maddening Gauntlets;2;53;;m;;p;;S15A5R180
12051;Brazen Gauntlets;2;54;;m;;p;;S12A12T2R183
12464;Bloodfire Talons;3;53;48;l;;p;;I5P9d12h12R96X15
12547;Mar Alom's Grip;3;56;51;l;;;;T12I10P8d7h22R100
12554;Hands of the Exalted Herald;3;59;54;c;;p;;I13P12d10h31R52
12631;Fiery Plate Gauntlets;3;58;53;p;;;;R379X10!288
12632;Storm Gauntlets;3;59;54;m;;;;T7d18h18H1R218!289
12637;Backusarian Gauntlets;3;60;55;p;;p;;S9T15I9D7R392
12639;Stronghold Gauntlets;4;62;57;p;;;;T18K1y1R441!290
12977;Magefist Gloves;3;20;15;c;;;;T3I5P4R23
12994;Thorbia's Gauntlets;3;23;18;m;;;;S8T3R122
13071;Plated Fist of Hakoo;3;45;40;p;;;;S10A10T10R300
13072;Stonegrip Gauntlets;3;60;55;p;;;;S9T14D10R392
13126;Battlecaller Gauntlets;3;53;48;m;;;;S8T9P15R198
13162;Reiver Claws;3;61;56;p;;p;;S11T15K1R398
13181;Demonskin Gloves;3;57;52;c;;p;;T8I9P15W13R51
13184;Fallbrush Handgrips;3;61;56;l;;p;;T11I12P11d7h20R107
13244;Gilded Gauntlets;3;60;55;m;;p;;T14I10d7h22m4R221
13253;Hands of Power;3;60;55;c;;p;;I9P8d23h23R53
13255;Trueaim Gauntlets;3;59;54;m;;p;;w1R218!334
13344;Dracorian Gauntlets;3;63;58;m;;p;;T10I11P9d19h19R231
13395;Skul's Fingerbone Claws;3;60;55;l;;p;;T10I5a42R106
13525;Darkbind Fingers;3;62;57;c;;p;;I12d6h18R55G20
13532;Darkspinner Claws;3;61;56;m;;p;;T10H0.9R225G13J13
13539;Banshee's Touch;3;60;55;p;;p;;S10T9R392Y13Z13
13870;Frostweave Gloves;2;53;47;c;;;;I6O21R43
13957;Gargoyle Slashers;3;61;56;l;;p;;S10T12K1R107!355
13963;Voone's Vice Grips;3;60;;m;;p;;A9T15H1.5R221
14146;Gloves of Spell Mastery;4;62;57;c;190;;;I10d9h9K2R60
14377;Sanguine Handwraps;2;26;21;c;;;;T5I4R25
14411;Stonecloth Gloves;2;35;30;c;;;;T5P8R29
14525;Boneclenched Gauntlets;3;62;57;p;;p;;S16T15D7R404
14551;Edgemaster's Handguards;4;49;44;m;;;;e1w1R201!165!272!373
14572;Bristlebark Gloves;2;24;19;l;;;;S4A4R52
14583;Dokebi Gloves;2;32;27;l;;;;T6I6R60
14615;Bloodmail Gauntlets;3;61;56;m;;p;123;S11T10I10K1R225
14622;Deathbone Gauntlets;3;61;56;p;;p;124;T14I11D10R398
14640;Cadaverous Gloves;3;61;56;l;;p;121;T9a44R137
14657;Scorpashi Gloves;2;46;41;l;;;;A4P12R77
14726;War Paint Gloves;2;18;13;m;;;;S3T1R101
14754;Slayer's Gloves;2;29;24;m;;;;T6P5R122
14782;Khan's Gloves;2;45;40;m;;;;T10I4P7R155
14846;Sunscale Gauntlets;2;50;45;p;;;;S12A3T7R300
14855;Vanguard Gauntlets;2;55;50;p;;;;A9T12P6R328
15063;Devilsaur Gauntlets;3;58;53;l;;;143;T9a28K1R103
15083;Wicked Leather Gauntlets;2;52;47;l;;;;A12T11R86
15823;Bricksteel Gauntlets;2;55;;m;;p;;S18R186
16391;Knight-Lieutenant's Silk Gloves;3;63;58;c;80;pun;;T11d21h21R56!389
16396;Knight-Lieutenant's Leather Gauntlets;3;63;58;l;8;pun;;A10T15a32R110
16397;Knight-Lieutenant's Dragonhide Gloves;3;63;58;l;400;pun;;S12A12T12R110!391
16403;Knight-Lieutenant's Chain Gauntlets;3;63;58;m;4;pun;;A11T18R231!392
16406;Knight-Lieutenant's Plate Gauntlets;3;63;58;p;1;pun;;S16T15R410!393
16410;Knight-Lieutenant's Lamellar Gauntlets;3;63;58;p;2;pun;;S15T16R410!394
16440;Marshal's Silk Gloves;4;71;60;c;80;pu;;T22I12P5d27h27R108!389
16448;Marshal's Dragonhide Gauntlets;4;71;60;l;400;pu;;S20A19T15d12h12R173!391
16454;Marshal's Leather Handgrips;4;71;60;l;8;pu;;A20T23K1R193
16463;Marshal's Chain Grips;4;71;60;m;4;pu;;A21T20I4K1R323!395
16471;Marshal's Lamellar Gloves;4;71;60;p;2;pu;;S18T17I16K1R502!394
16484;Marshal's Plate Gauntlets;4;71;60;p;1;pu;;S20T23K1R532!393
16487;Blood Guard's Silk Gloves;3;63;58;c;80;pun;341;T11d21h21R56!389
16496;Blood Guard's Dragonhide Gauntlets;3;63;58;l;400;pun;;S12A12T12R110!391
16499;Blood Guard's Leather Vices;3;63;58;l;8;pun;347;A10T15a32R110
16510;Blood Guard's Plate Gloves;3;63;58;p;1;pun;;S16T15R410!393
16519;Blood Guard's Mail Grips;3;63;58;m;40;pun;;S6T15I7d19h19R231
16530;Blood Guard's Chain Gauntlets;3;63;58;m;4;pun;;A11T18R231!392
16540;General's Silk Handguards;4;71;60;c;80;pu;;T22I12P5d27h27R108!389
16548;General's Plate Gauntlets;4;71;60;p;1;pu;;S20T23K1R532!393
16555;General's Dragonhide Gloves;4;71;60;l;400;pu;;S20A19T15d12h12R173!391
16560;General's Leather Mitts;4;71;60;l;8;pu;;A20T23K1R193
16571;General's Chain Gloves;4;71;60;m;4;pu;;A21T20I4K1R323!395
16574;General's Mail Gauntlets;4;71;60;m;40;pu;;S17T18I17K1R353
16672;Gauntlets of Elements;3;59;54;m;;;187;T4I10P16d6h6H0.9R218
16676;Beaststalker's Gloves;3;59;54;m;;;186;A14T10I10P10R218
16684;Magister's Gloves;3;59;54;c;;;181;T8I14P14d7h7R52
16692;Devout Gloves;3;59;54;c;;;182;T8I10P17d5h15R52
16705;Dreadmist Wraps;3;59;54;c;;;183;T13I9P14H1R52
16712;Shadowcraft Gloves;3;59;54;l;;;184;S9A14T10P11R105
16717;Wildheart Gloves;3;59;54;l;;;185;I9P21d4h11R105
16724;Lightforge Gauntlets;3;59;54;p;;;188;S14T9I5P14R386
16737;Gauntlets of Valor;3;59;54;p;;;189;S17A3T10P8D4R386
16978;Warsong Gauntlets;3;27;;m;;p;;S10T3R130
16979;Flarecore Gloves;4;62;57;c;190;;;T10I14R60X25
17007;Stonerender Gauntlets;4;51;46;m;;;;S20T11I7d9h9R209
17564;Knight-Lieutenant's Dreadweave Gloves;3;63;58;c;100;pun;;T18I11R56!410
17577;Blood Guard's Dreadweave Gloves;3;63;58;c;100;pun;;T11d21h21R56!410
17584;Marshal's Dreadweave Gloves;4;71;60;c;100;pu;;T20I6d30h30R68!410
17588;General's Dreadweave Gloves;4;71;60;c;100;pu;;T20I6d30h30R68!410
17596;Knight-Lieutenant's Satin Gloves;3;63;58;c;10;pun;;T11d21h21R56!411
17608;Marshal's Satin Gloves;4;71;60;c;10;pu;;T21I13d23h23R118!411
17617;Blood Guard's Satin Gloves;3;63;58;c;10;pun;342;T11d21h21R56!411
17620;General's Satin Gloves;4;71;60;c;10;pu;;T21I13d23h23R118!411
17721;Gloves of the Greatfather;2;38;33;l;;;;d24h26N10R66
17736;Rockgrip Gauntlets;3;53;48;m;;p;;T10I11a28R198
18083;Jumanza Grips;3;48;43;c;;p;;T10I7d6h18m4R43
18238;Shadowskin Gloves;3;40;35;l;;;;T6K1R76
18306;Gloves of Shadowy Mist;3;58;53;c;;p;;T16W19m4R52
18309;Gloves of Restoration;3;59;54;l;;p;;T13I12d10h31R105
18326;Razor Gauntlets;3;59;54;p;;p;;S9R386!443
18344;Stonebark Gauntlets;3;59;54;l;;;;A14T10R105J15
18349;Gauntlets of Accuracy;3;61;56;m;;p;;A15P13H1R225
18366;Gordok's Handguards;3;60;;p;;p;;S10T10P9K1R392
18367;Gordok's Gauntlets;3;60;;m;;p;;T10I10d11h11K1R221
18368;Gordok's Gloves;3;60;;l;;p;;A9T10I10K1R106
18369;Gordok's Handwraps;3;60;;c;;p;;T10P10d7h20K1R53
18377;Quickdraw Gloves;3;62;57;l;;p;;S7A8T10I9D7g0.5R109
18383;Force Imbued Gauntlets;3;61;56;p;;p;;T14D7R478!451
18387;Brightspark Gloves;3;60;55;c;;p;;T9I16K1R53
18407;Felcloth Gloves;3;62;57;c;;;;T9W33R55
18408;Inferno Gloves;3;62;57;c;;;;I9F33R55
18409;Mooncloth Gloves;3;62;57;c;;;;T9I16d11h33R55
18527;Harmonious Gauntlets;3;63;58;m;;p;;T10I10P10d11h33R231
18693;Shivery Handwraps;3;62;57;c;;p;;T12I12P9O17R55
18722;Death Grips;3;62;57;p;;p;;S22H0.5R404!290
18730;Shadowy Laced Handwraps;3;60;55;c;;p;;I15d11h11m3R53G12
18744;Plaguebat Fur Gloves;3;58;53;l;;;;A13T14D4R103G10
19049;Timbermaw Brawlers;3;61;56;l;;;;S21A14T9R107
19057;Gloves of the Dawn;3;61;56;p;;;;S21T9R398
19157;Chromatic Gauntlets;4;70;60;m;;;;a44K1R279X5Y5G5J5
19164;Dark Iron Gauntlets;4;70;60;p;;;;A12T16R495X28
19686;Primal Batskin Gloves;3;65;60;l;;;441;A10T9H2R113;Leatherworking (300)
19692;Bloodsoul Gauntlets;3;65;60;m;;;443;A10T17K1R238
20133;Skyfury Gauntlets;4;62;;m;40;pn;;T12d14h14H1K1R249
20296;Green Dragonscale Gauntlets;3;56;51;m;;;490;T5d14h40R208J18
20369;Azurite Fists;3;52;;m;;p;;A6T7I7P6K1R195
20477;Sandstalker Gauntlets;3;62;57;m;;;;T9R228J20
20480;Spitfire Gauntlets;3;62;57;m;;;;A12I12P12d11h11R228
20549;Darkrune Gauntlets;3;63;58;p;;;;T8b2R410G20
20650;Desert Wind Gauntlets;2;60;;p;;p;;S11T10D6R356
20712;Wastewalker's Gauntlets;3;63;;m;;p;;S10A10T10I10P10R231
20713;Desertstalkers's Gauntlets;3;63;;m;;p;;A16T15I10R231
20716;Sandworm Skin Gloves;3;63;;c;;p;;T8I5d27h27R56
20717;Desert Bloom Gloves;3;63;;c;;p;;T5I5P5d17h51R56
21178;Gloves of Earthen Power;3;62;;l;;p;;I9d27h27R109
21278;Stormshroud Gloves;3;62;57;l;;;142;H1K1R109
21581;Gauntlets of Annihilation;4;88;60;p;;p;;S35T15H1K1R615
21585;Dark Storm Gauntlets;4;88;60;c;;p;;T19I15d37h37H1R83
21605;Gloves of the Hidden Temple;4;81;60;l;;p;;S18A21T22R248G6
21619;Gloves of the Messiah;4;78;60;c;;p;;T13I17d9h26m10R74
21623;Gauntlets of the Righteous Champion;4;78;60;p;;p;;S15T17I13P10d16h16K1R549
21624;Gauntlets of Kalimdor;4;78;60;m;;p;;S14T15I13P10d20h20K1R309
21672;Gloves of Enforcement;4;76;60;l;;p;;S28A20T6H1R140
21674;Gauntlets of Steadfast Determination;4;76;60;p;;p;;S19A18T20D9R535
21888;Gloves of the Immortal;4;71;60;c;;p;;T28I16R188
21890;Gloves of the Fallen Prophet;4;75;60;m;40;pn;;S12T17I20h44R298
21998;Gauntlets of Heroism;4;55;;p;;p;511;S18T12K1R393
22006;Darkmantle Gloves;4;55;;l;;p;512;S12A22T9R108
22015;Beastmaster's Gloves;4;55;;m;;p;515;A14T12I10R223!584
22066;Sorcerer's Gloves;4;55;;c;;p;517;T12I14P10d12h12H1R54
22077;Deathmist Wraps;4;55;;c;;p;518;T16I13d13h13H1R54
22081;Virtuous Gloves;4;55;;c;;p;514;T14I15P12d11h11R54
22090;Soulforge Gauntlets;4;55;;p;;p;516;S9T10I10d11h11K1R393
22099;Gauntlets of The Five Thunders;4;55;;m;;p;519;S9T12I14d12h12m4R223
22110;Feralheart Gloves;4;55;;l;;p;513;S10A9T10I12P10d11h11R108
22194;Black Grasp of the Destroyer;4;70;60;m;;;;a28K1R279!588
22256;Mana Shaping Handwraps;3;57;52;c;;p;;T9I11P7d16h16R51
22304;Ironweave Gloves;3;61;56;c;190;p;520;T17I11i3R144
22343;Handguards of Savagery;3;63;58;m;;p;;T13I10a36R231
22410;Gauntlets of Deftness;3;63;58;m;;p;;A20T10I6R291
22421;Dreadnaught Gauntlets;4;88;60;p;;p;523;S17T27D9b3R615
22426;Redemption Handguards;4;88;60;p;;p;528;T23I22h33m8R615
22441;Cryptstalker Handguards;4;88;60;m;;p;530;A24T21I15K1m4R346
22469;Earthshatter Handguards;4;88;60;m;;p;527;T21I28h35m6R346
22481;Bonescythe Gauntlets;4;88;60;l;8;p;524;T20a66H1K1R158
22493;Dreamwalker Handguards;4;88;60;l;;p;521;T17I22P16h53R158
22501;Frostfire Gloves;4;88;60;c;;p;526;T17I19P10d36h36R83
22509;Plagueheart Gloves;4;88;60;c;;p;529;T25I17d26h26K1R83
22517;Gloves of Faith;4;88;60;c;;p;525;T16I21P22h40m4R83
22654;Glacial Gloves;4;80;60;c;;;;T22d15h15R76Y30
22662;Polar Gloves;4;80;60;l;;;;A18T18R146Y30
22666;Icy Scale Gauntlets;4;80;60;m;;;;T22a22R316Y30
22670;Icebane Gauntlets;4;80;60;p;;;;S9T18D5R562Y32
22862;Blood Guard's Chain Vices;3;66;60;m;4;pu;543;A18T16R242!395
22863;Blood Guard's Dragonhide Grips;3;66;60;l;400;pu;;S13A10T12I9R115!391
22864;Blood Guard's Leather Grips;3;66;60;l;8;pu;;T18a20K1R155
22865;Blood Guard's Dreadweave Handwraps;3;66;60;c;100;pu;541;T14I4d21h21R58!410
22867;Blood Guard's Mail Vices;3;66;60;m;40;pu;538;T15I9d13h13K1R242
22868;Blood Guard's Plate Gauntlets;3;66;60;p;1;pu;537;S17T17R429!393
22869;Blood Guard's Satin Handwraps;3;66;60;c;10;pu;540;T12I5d21h21R98!411
22870;Blood Guard's Silk Handwraps;3;66;60;c;80;pu;542;T12I10d18h18R98!389
23078;Gauntlets of Undead Slaying;3;63;;p;;p;533;T15a30R410!457
23081;Handwraps of Undead Slaying;3;63;;l;;p;534;T15a30R110!457
23082;Handguards of Undead Slaying;3;63;;m;;p;535;T15a30R231!457
23084;Gloves of Undead Cleansing;3;63;;c;;p;536;T10I10d18h18R56!625
23274;Knight-Lieutenant's Lamellar Gauntlets;3;66;60;p;2;pu;544;S12T13K1R429!394
23279;Knight-Lieutenant's Chain Vices;3;66;60;m;4;pu;550;A18T16R242!395
23280;Knight-Lieutenant's Dragonhide Grips;3;66;60;l;400;pu;;S13A10T12I9R115!391
23282;Knight-Lieutenant's Dreadweave Handwraps;3;66;60;c;100;pu;547;T14I4d21h21R58!410
23284;Knight-Lieutenant's Leather Grips;3;66;60;l;8;pu;548;T18a20K1R155
23286;Knight-Lieutenant's Plate Gauntlets;3;66;60;p;1;pu;545;S17T17R429!393
23288;Knight-Lieutenant's Satin Handwraps;3;66;60;c;10;pu;;T12I5d21h21R98!411
23290;Knight-Lieutenant's Silk Handwraps;3;66;60;c;80;pu;;T12I10d18h18R98!389
246055;Inquisition Grips;4;98;60;p;2;p;1963;T13I38K1q2e1R681
250485;Sterling Silver Gauntlet;2;26;21;m;;;;S4T4d4h4R116
250508;Veteran's Gloves;3;20;15;m;;p;;S5A3T5R115
250509;Guard's Gloves;3;20;15;m;;p;;S5T5D3R115
250510;Protector's Gloves;3;20;15;m;;p;;T5d5h5D3R115
250511;Acolyte's Gloves;3;20;15;m;;p;;T3I5d3h10R115
250512;Crusader's Gloves;3;20;15;m;;p;;S3T5d5h5R115
250545;Shining Mithril Gauntlet;2;49;44;p;;;;S12d9h9R295
250551;Officer's Gloves;3;55;50;p;;p;;S16A9T11R361
250552;Sentinel's Gloves;3;55;50;p;;p;;S9T16D11R361
250553;Warder's Gloves;3;55;50;p;;p;;T16d11h11D11R361
250554;Prefect's Gloves;3;55;50;p;;p;;T9I11d12h35R361
250555;Justicar's Gloves;3;55;50;p;;p;;S9T11d19h19R361
250566;Officer's Gauntlet;3;40;35;m;;p;;S10A7T9R159
250567;Sentinel's Gauntlet;3;40;35;m;;p;;S9T10D7R159
250568;Warder's Gauntlet;3;40;35;m;;p;;T10d11h11D7R159
250569;Prefect's Gauntlet;3;40;35;m;;p;;T9I7d7h21R159
250570;Justicar's Gauntlet;3;40;35;m;;p;;S7T9d11h11R159
250588;Blessed Plate Gauntlet;2;54;49;p;;;1968;S5T13d8h8R322
252494;Brawler's Leather Gloves;3;20;15;l;;p;;S4A4T3R53
252495;Trapper's Leather Gloves;3;20;15;l;;p;;A4T4I3R53
252496;Defender's Leather Gloves;3;20;15;l;;p;;S4T4R87
252497;Totemic Leather Gloves;3;20;15;l;;p;;S4T3d5h5R53
252498;Stormrider's Leather Gloves;3;20;15;l;;p;;T3I4d5h5R53
252499;Wisdom's Leather Gloves;3;20;15;l;;p;;T3I4d3h10R53
252524;Prowler's Leather Gloves;3;40;35;l;;p;;S10A9T7R76
252525;Skulker's Leather Gloves;3;40;35;l;;p;;S9A10T7R76
252526;Stalker's Leather Gloves;3;40;35;l;;p;;A10T9I7R76
252527;Warden's Leather Gloves;3;40;35;l;;p;;S9T10R148
252528;Skirmisher's Leather Gloves;3;40;35;l;;p;;S10T7d10h10R76
252529;Skycaller's Leather Gloves;3;40;35;l;;p;;T7I9d11h11R76
252530;Mender's Leather Gloves;3;40;35;l;;p;;T7I9d7h21R76
252547;Prowler's Leather Gauntlets;3;55;50;l;;p;;S14A9T9I6R99
252548;Skulker's Leather Gauntlets;3;55;50;l;;p;;S9A14T9P6R99
252549;Warden's Leather Gauntlets;3;55;50;l;;p;;S9A9T14R161
252550;Skycaller's Leather Gauntlets;3;55;50;l;;p;;T9I9P6d16h16R99
252551;Mender's Leather Gauntlets;3;55;50;l;;p;;T6I9P9d10h31R99
252584;Stalker's Mail Gauntlets;3;55;50;m;;p;;A14T9I9P6R205
252585;Skycaller's Mail Gauntlets;3;55;50;m;;p;;T9I9P6d16h16R205
252586;Skirmisher's Mail Gauntlets;3;55;50;m;;p;;S14T9I6d11h11R205
252587;Mender's Mail Gauntlets;3;55;50;m;;p;;T6I9P9d10h31R205
253913;Pristine Gloves;3;20;15;c;;p;;T4I3d4h11R23
253915;Silky Gloves;3;20;15;c;;p;;T4I3O7R23
253917;Flame Gloves;3;20;15;c;;p;;T4I3F7R23
253919;Shadow Gloves;3;20;15;c;;p;;T4I3W7R23
253921;Pearly Gloves;3;20;15;c;;p;;T4I3C7R23
253923;Shining Gloves;3;20;15;c;;p;;T4I3L7R23
254017;Earthen Silk Gloves;2;39;34;c;;;;P8d6h18R32
254021;Gilded Handwraps;3;40;35;c;;;;T9I7d8h22R36
254023;Frothing Handwraps;3;40;35;c;;p;;T9I7O14R36
254025;Fiery Handwraps;3;40;35;c;;p;;T9I7F14R36
254027;Black Handwraps;3;40;35;c;;p;;T9I7W14R36
254029;Golden Handwraps;3;40;35;c;;p;;T9I7C14R36
254031;Radiant Handwraps;3;40;35;c;;p;;T9I7L14R36
254075;Earthenweave Gloves;2;52;47;c;;;;P11d9h26R42
254095;Gilded Gloves;3;55;50;c;;p;;T9I10P8d10h29R49
254097;Frothing Gloves;3;55;50;c;;p;;T9I10P8O19R49
254099;Fiery Gloves;3;55;50;c;;p;;T9I10P8F19R49
254101;Black Gloves;3;55;50;c;;p;;T9I10P8W19R49
254103;Golden Gloves;3;55;50;c;;p;;T9I10P8C19R49
254105;Radiant Gloves;3;55;50;c;;p;;T9I10P8L19R49
260211;Panic Hands;3;56;;l;;p;;S13A13T13R100
270231;Flamefist Grips;3;18;13;l;;p;;A5P5R51
271208;Grip of Fear;3;22;17;m;;p;;S6I6R119
271940;Theramore Gauntlets;4;65;60;p;;p;;S27A11T15R461;Theramore Expeditionary Force - Exalted
271941;Theramore Gauntlets;4;55;50;p;;p;;S23A10T12R393;Theramore Expeditionary Force - Exalted
271945;Theramore Handwraps;4;65;60;c;;p;;T15I27d8h24R63;Theramore Expeditionary Force - Exalted
271946;Theramore Handwraps;4;55;50;c;;p;;T12I23d7h22R54;Theramore Expeditionary Force - Exalted
271948;Theramore Gloves;4;65;60;l;;p;;S11A27T15R123;Theramore Expeditionary Force - Exalted
271949;Theramore Gloves;4;55;50;l;;p;;S10A23T12R108;Theramore Expeditionary Force - Exalted
271950;Theramore Handguards;4;65;60;m;;p;;T15I21d16h16R360;Theramore Expeditionary Force - Exalted
271951;Theramore Handguards;4;55;50;m;;p;;T12I17d13h13R303;Theramore Expeditionary Force - Exalted
272095;Raider Gauntlets;4;65;60;p;;p;;S27A11T15R461;Darkspear Raiders - Exalted
272096;Raider Gauntlets;4;55;50;p;;p;;S23A10T12R393;Darkspear Raiders - Exalted
272097;Raider Handwraps;4;65;60;c;;p;;T15I27d8h24R63;Darkspear Raiders - Exalted
272098;Raider Handwraps;4;55;50;c;;p;;T12I23d7h22R54;Darkspear Raiders - Exalted
272099;Raider Gloves;4;65;60;l;;p;;S11A27T15R123;Darkspear Raiders - Exalted
272100;Raider Gloves;4;55;50;l;;p;;S10A23T12R108;Darkspear Raiders - Exalted
272101;Raider Handguards;4;65;60;m;;p;;T15I21d16h16R360;Darkspear Raiders - Exalted
272102;Raider Handguards;4;55;50;m;;p;;T12I17d13h13R303;Darkspear Raiders - Exalted
272455;Premier Magus Gloves;3;60;55;c;80;p;546;T19I10d12h12R53!389
272464;Premier Kodohide Gauntlets;3;60;55;l;400;p;539;T19I10P7d4h11R106!391
272467;Premier Shadowhide Vices;3;60;55;l;8;p;522;T19a24K0.5R106
272478;Premier Mortarplate Gloves;3;60;55;p;1;p;281;S10A10T19R392!393
272485;Premier Linked Grips;3;60;55;m;40;p;301;S8T19I8d8h8R221
272495;Premier Chain Gauntlets;3;60;55;m;4;p;361;A8T20I6a12R221!395
272505;Premier Champion's Magus Handguards;4;68;60;c;80;p;387;T27I15d14h14R65!389
272513;Premier Champion's Mortarplate Gauntlets;4;68;60;p;1;p;383;S14A14T27R482!393
272520;Premier Champion's Dragonhide Gloves;4;68;60;l;400;p;398;S16A10T27R169!391
272525;Premier Champion's Shadowhide Mitts;4;68;60;l;8;p;393;T27a29K1R128
272536;Premier Champion's Chain Gloves;4;68;60;m;4;p;396;A10T28I10a19R271!395
272539;Premier Champion's Linked Gauntlets;4;68;60;m;40;p;386;S11T27I10d14h14R271
272553;Premier Felweave Gloves;3;60;55;c;100;p;345;T19I13d7h7R53!410
272556;Premier Champion's Felweave Gloves;4;68;60;c;100;p;391;T27I17d12h12R65!410
272569;Premier Satin Gloves;3;60;55;c;10;p;549;T19I12d8h8R53!411
272572;Premier Champion's Satin Gloves;4;68;60;c;10;p;390;T27I15d14h14R65!411
272614;Premier Dragonhide Grips;3;60;55;l;400;p;382;S10A6T20R106!391
272617;Premier Mail Vices;3;60;55;m;40;p;2094;T19I10d12h12R221
272619;Premier Silken Handwraps;3;60;55;c;10;p;2072;T20I9d6h18R53!692
272703;Premier Silk Gloves;3;60;55;c;80;p;343;T19I10d12h12R53!389
272708;Premier Leather Gauntlets;3;60;55;l;8;p;348;T19a24K0.5R106
272709;Premier Beasthide Gloves;3;60;55;l;400;p;381;S10A6T20R106!391
272715;Premier Chainmail Gauntlets;3;60;55;m;4;p;362;A8T20I6a12R221!395
272717;Premier Plate Gauntlets;3;60;55;p;1;p;282;S10A10T19R392!393
272719;Premier Chevalier Gauntlets;3;60;55;p;2;p;2086;S11T19I5d7h7R392!693
272749;Premier Lieutenant Commander's Silk Gloves;4;68;60;c;80;p;388;T27I15d14h14R65!389
272757;Premier Lieutenant Commander's Beasthide Gauntlets;4;68;60;l;400;p;397;S16A10T27R169!391
272763;Premier Lieutenant Commander's Leather Handgrips;4;68;60;l;8;p;394;T27a29K1R128
272772;Premier Lieutenant Commander's Chainmail Grips;4;68;60;m;4;p;395;A10T28I10a19R271!395
272780;Premier Lieutenant Commander's Chevalier Gloves;4;68;60;p;2;p;2087;S13T27I7d7h7K0.5R482!693
272793;Premier Lieutenant Commander's Plate Gauntlets;4;68;60;p;1;p;384;S14A14T27R482!393
272796;Premier Dreadweave Gloves;3;60;55;c;100;p;346;T19I13d7h7R53!410
272808;Premier Lieutenant Commander's Dreadweave Gloves;4;68;60;c;100;p;392;T27I17d12h12R65!410
272812;Premier Voidcloth Gloves;3;60;55;c;10;p;344;T19I12d8h8R53!411
272824;Premier Lieutenant Commander's Voidcloth Gloves;4;68;60;c;10;p;389;T27I15d14h14R65!411
273034;Ephemeral Grips;3;32;27;c;;p;;T7I7C9W9R31
273054;Cartilage Shapers;3;33;28;l;;p;;A9P8R68!701
273329;Premier Lieutenant Commander's Luminous Gloves;4;68;60;p;2;p;402;T29I12d8h27R482!708
273337;Premier Champion's Mail Gauntlets;4;68;60;m;40;p;2095;T27I14d17h17R271
273345;Premier Champion's Ringmail Gauntlets;4;68;60;m;40;p;2091;T27I10P11d8h27R271
273358;Premier Ringmail Vices;3;60;55;m;40;p;2090;T19I7P6d5h15R221
273363;Premier Luminous Gauntlets;3;60;55;p;2;p;401;T20I9d6h18R392!708
273368;Premier Lunarhide Gloves;3;60;55;l;400;p;2081;T21I8d7h7R106!391
273377;Premier Dreamhide Gloves;3;60;55;l;400;p;551;T19I10P7d4h11R106!391
273382;Premier Wyrmhide Gauntlets;3;60;55;l;400;p;2080;T21I8d7h7R106!391
273391;Premier Lieutenant Commander's Lunarhide Gauntlets;4;68;60;l;400;p;2078;T29I14d12h12R128!391
273399;Premier Lieutenant Commander's Dreamhide Gauntlets;4;68;60;l;400;p;2077;T27I14P8d7h23R128!391
273411;Premier Champion's Wyrmhide Gloves;4;68;60;l;400;p;2079;T29I14d12h12R128!391
273419;Premier Champion's Kodohide Gloves;4;68;60;l;400;p;2076;T27I14P8d7h23R128!391
273427;Premier Lieutenant Commander's Mooncloth Gloves;4;68;60;c;10;p;2074;T29I13d9h27R65!692
273431;Premier Champion's Silken Gloves;4;68;60;c;10;p;2073;T29I13d9h27R65!692
273445;Premier Mooncloth Gloves;3;60;55;c;10;p;2075;T20I9d6h18R53!692
273810;Ogre Grips;3;30;25;m;;p;;S4T10R136
273824;Defias Jailbreakers;3;31;26;l;;p;;A6T7R65!715
273885;Grovekeeper Grips;4;60;60;l;400;u;2114;T15I14d20h20R115J7
273889;Grovekeeper Mitts;4;60;60;l;400;u;2115;S12A14T15I11R115J7
273893;Grovekeeper Handguards;4;60;60;l;400;u;2112;T15I13P7d5h14K1R115J7
273897;Grovekeeper Gauntlets;4;60;60;l;400;u;2113;S15T18e0.9D7R115J7
273901;Wildstalker's Gauntlets;4;60;60;m;4;u;2101;A13T11I12P7K1R242J7
273905;Manaflare Gloves;4;60;60;c;80;u;2098;T12I14P10d13h13H0.9R58J7
273909;Justice Gauntlets;4;60;60;p;2;u;2106;S12T14I11d13h13H0.9R427J7
273913;Justice Gloves;4;60;60;p;2;u;2107;T14I21d8h24R427J7
273917;Justice Handguards;4;60;60;p;2;u;2108;T18I13d18h18D5R427J7
273921;Gloves of Conviction;4;60;60;c;10;u;2105;T15I11d11h11i5R58J7
273925;Handguards of Conviction;4;60;60;c;10;u;2104;T14I12P11d6h20m5R58J7
273929;Grimstitch Gloves;4;60;60;l;8;u;2099;S10A13T15K1R115J7
273933;Spiritcaller Grips;4;60;60;m;40;u;2110;S14T13I10d12h12H0.9R242J7
273937;Spiritcaller Gauntlets;4;60;60;m;40;u;2109;T14I21d8h24R242J7
273941;Demonheart Gloves;4;60;60;c;100;u;2100;T15I13d13h13K1R58J7
273945;Gauntlets of Glory;4;60;60;p;1;u;2102;S15A12T14e1.1R427J7
273949;Handguards of Glory;4;60;60;p;1;u;2103;S14A6T20D8R427J7
274159;Thorncursed Grips;3;33;27;l;;p;;a18R68!722
274177;Premier Flatmail Grips;3;60;55;m;40;p;2088;S8T19I8d8h8R221
274184;Premier Lieutenant Commander's Flatmail Gauntlets;4;68;60;m;40;p;2089;S11T27I10d14h14R271
274193;Premier Scalemail Vices;3;60;55;m;40;p;2096;T19I10d12h12R221
274199;Premier Lieutenant Commander's Scalemail Gauntlets;4;68;60;m;40;p;2097;T27I14d17h17R271
274207;Premier Lieutenant Commander's Linkmail Gauntlets;4;68;60;m;40;p;2093;T27I10P11d8h27R271
274220;Premier Linkmail Vices;3;60;55;m;40;p;2092;T19I7P6d5h15R221
274227;Premier Scaled Gauntlets;3;60;55;p;2;p;2084;S11T19I5d7h7R392!693
274236;Premier Champion's Scaled Gloves;4;68;60;p;2;p;2085;S13T27I7d7h7K0.5R482!693
274250;Premier Champion's Lamellar Gloves;4;68;60;p;2;p;2083;T29I12d8h27R482!708
274256;Premier Lamellar Gauntlets;3;60;55;p;2;p;2082;T20I9d6h18R392!708
274610;Ritual-Binder's Gloves;3;42;37;l;;p;;A13P6d8h8R79
274745;Deckswabber's Mitts;2;35;30;m;;p;;S2A9R133;Booty Bay - Friendly
275021;Prisoner Handwraps;3;44;;c;;p;;P12d15h15R40
275604;Venomspew Gloves;3;58;53;c;;;;T19I11R52J5
275607;Swarmtender's Gloves;3;58;53;c;;;;P20d5h16R52J7
275610;Bileblister Claws;3;58;53;l;;;;T19I11R103J5
275613;Hivethrasher's Claws;3;58;53;l;;;;A7T20R103J7
275616;Scalegut Clenchers;3;58;53;m;;;;A11T19R215J5
275619;Broodwatcher's Clenchers;3;58;53;m;;;;P20d5h16R215J7
275622;Goregasher Grips;3;58;53;p;;;;S11T19R379J5
275625;Clutchlord's Grips;3;58;53;p;;;;S7T20R379J7
275669;Punchy's Punchers;2;59;;l;;p;;S13R95!756
276395;Grimm's Packing Gloves;3;59;54;c;;p;;T20H1R52!765
276455;Swordsmith Mitts;3;60;55;l;;p;;I8i3R106X10
276539;Spiritcaller Gloves;4;60;60;m;40;u;2111;T14I12P11d13h13H0.9R242J7
276733;Grips of Control;3;52;47;p;;p;;T12I12m5R342
276994;Cloudy Skyforged Gauntlets;2;11;6;m;;;;A1R72
277006;Cloudy Windraveled Mitts;2;11;6;l;;;;P1R36
277018;Azure Skyforged Gauntlets;2;11;6;m;;;;A1R72
277030;Azure Windraveled Mitts;2;11;6;l;;;;P1R36
277058;Al'Aketh Gauntlets;2;10;5;m;;;;T1R67
277064;Al'Aketh Gloves;2;10;5;l;;;;T1R34
277070;Al'Aketh Mitts;2;10;5;l;;;;T1R34
277076;Al'Aketh Handwraps;2;10;5;c;;;;T1R12
277215;Plain Handwraps;2;58;;c;;p;;T17d4h13R47
278205;Longwatch Handguards;4;65;60;m;;p;;A27I13K1R260
278239;Grips of Fading Life;4;65;60;p;;p;;S26K1.5p9R461
278264;Vaelorian's Clutches;4;68;60;l;;p;;S10A17T11R128X10!803!804
278277;Huntmaster's Gauntlets;4;70;60;p;;p;;S23T16I12d13h13e1.1R495
278310;Gauntlets of Lunar Resolve;4;65;60;p;;p;;T16I11P15d12h35R461
278390;Godhunter Grips;4;70;60;l;;p;;S18A19T15H0.5R131!764
278407;Gloves of Flourishing Grace;4;70;60;c;;p;;T24I14d10h31K1R67
278413;Mirewoven Mitts;4;65;60;c;;p;;T12I12P12W26H1.2R63
278418;Suffocating Gauntlets;4;65;60;p;;p;;S16T24D7b2R461
278430;Rothide Handguards;4;68;60;l;;p;;T19I14d12h37R128G10
278438;Soulwake Gauntlets;4;68;60;m;;p;;T19I9P14d8h24K1R271
278464;Gloves of Bitter Service;4;72;60;l;;p;;S19T15H1.1e0.8D10R134
278496;Starbreaker Gauntlets;4;75;60;m;;p;;S23T10I15N19K1R298
278508;Last Seer's Handwraps;4;65;60;c;;p;;T15I21P10d11h33R63
278510;Thunderwake Handguards;4;65;60;m;;p;;T18I10d20h20H1.4R260
278537;Great-Horn Gauntlets;4;70;60;p;;p;;S22T15H1.1K1R495!833
278552;Grips of Influence;4;68;60;l;;p;;T8I14d18h18i8R128G5
278655;Felclaw Gauntlets;4;72;60;m;;p;;A22T15I14R286!460
278918;Gemcutter's Grips;4;65;60;m;;p;;S21T12K1R260Z10!848
278923;Grips of Tortured Worlds;4;72;60;c;;p;;T15I23d11h33K1.5R69
278924;Mooncrusher Handguards;4;72;60;l;;p;;S17T22e1.1D8R194
278938;Venomclasp Gauntlets;4;68;60;p;;p;;T19d11h33K1R482!853
278941;Songwood Grasps;4;70;60;l;;p;;T12I12d19h19H1.9q1R131
278947;Hands of the Ancestors;4;65;60;l;;p;;I16P16d18h53R123
278971;Gloves of Distant Self;4;70;60;c;;p;;I16d25h25K1.5R67
278988;Legionmaster's Handgrips;4;72;60;m;;p;;T12d23h23H1.2K1i4R286
279257;Mourning Handguards;4;65;60;m;;;;A21T18I14R260
279264;Heavy Thorium Gauntlets;4;65;60;p;;;;S21T14D12R461
279485;Gloves of Unbound Thought;4;65;60;l;;p;;T13I20d18h18K1R123
279493;Chillhowl's Dominion;4;75;60;p;;p;;S24T12D6R529!873
279503;Talons of the Iron Raven;4;75;60;l;;p;;S20A10T12e2D7R139
280026;Albinofur Grips;3;63;58;m;;p;;A12T18R231!887
280028;Heartflame Gauntlets;3;63;58;p;;p;;I14L18K1R410
280064;Withering Grips;3;60;55;l;;p;;T14I12d16h16R106
280086;Octofinger Gauntlets;3;57;52;p;;p;;T16H0.8g1R373
280209;Gloves of Stolen Divinity;4;72;60;l;;p;;S13A22T12K1R134!898
280451;Manaflare Gloves;4;70;60;c;80;p;2098;T14I16P12d15h15H1.1R67J8
280875;Grimstitch Gloves;4;70;60;l;8;p;2099;S14A16T17K1R131J8
280888;Demonheart Gloves;4;70;60;c;100;p;2100;T17I16d16h16K1R67J8
280893;Wildstalker's Gauntlets;4;70;60;m;4;p;2101;A16T12I15P8K1R279J8
280899;Gauntlets of Glory;4;70;60;p;1;p;2102;S17A14T16e1.2R495J8
280905;Handguards of Glory;4;70;60;p;1;p;2103;S16A7T23D10R495J8
280913;Handguards of Conviction;4;70;60;c;10;p;2104;T16I14P13d9h26m5R67J8
280920;Gloves of Conviction;4;70;60;c;10;p;2105;T17I13d15h15i6R67J8
280925;Justice Gauntlets;4;70;60;p;2;p;2106;S14T16I13d15h15H1.1R495J8
280931;Justice Gloves;4;70;60;p;2;p;2107;T16I24d10h29R495J8
280938;Justice Handguards;4;70;60;p;2;p;2108;T20I15d21h21D6R495J8
280949;Spiritcaller Gauntlets;4;70;60;m;40;p;2109;T16I24d10h29R279J8
280952;Spiritcaller Grips;4;70;60;m;40;p;2110;S16T15I12d14h14H1R279J8
280958;Spiritcaller Gloves;4;70;60;m;40;p;2111;T16I14P13d15h15H1R279J8
280965;Grovekeeper Handguards;4;70;60;l;400;p;2112;T17I16P8d7h20K1R131J8
280991;Grovekeeper Gauntlets;4;70;60;l;400;p;2113;S17T21e1.1D9R131J8
280997;Grovekeeper Mitts;4;70;60;l;400;p;2115;S14A16T17I13R131J8
281003;Grovekeeper Grips;4;70;60;l;400;p;2114;T17I16d23h23R131J8
281279;Hailgiant's Fists;2;60;;p;;p;;S12T14R356
282655;Bog Pickers;2;27;22;c;;;;T5R25!129
284185;Greymist Gauntlets;2;18;13;m;;;;S3I3R101
284266;Wintersaber Hide Lined Gloves;2;59;54;c;;;;T7R48!921
284285;Feardred's Gauntlets;2;54;49;m;;;;S11d13h13R183
284323;Geolord's Mitts;2;11;6;c;;;;I1R13
284573;Ursol'lok's Paws;2;33;28;l;;;;T6R61!747
285066;Ooze Rummagers;3;59;54;c;;p;;T17P17R52!927
285253;Skyseer's Gloves;2;11;6;c;;;;I1R13
286662;Deep-Dweller's Grips;3;40;35;c;;p;;T4P11H1R36
286979;Rotmender's Gloves;3;22;17;c;;;2133;I3P8R25
286989;Violet Sorcerer's Wraps;3;33;28;c;;;2134;I9H1R31
286992;Construct's Grips;3;33;28;m;;;;S12T4R142
287003;Corroded Handguards;3;39;34;m;;;;T5K1R156
287010;Outrider's Gloves;3;44;39;l;;;;S9A13R82!910
287012;Krol'dok Warplate Gauntlets;3;45;40;p;;;2135;T9y1R300
287018;Compound Gloves;3;52;47;c;;;;T15d11h11H1R47
288829;Arcanist Gloves;4;30;;c;80;n;2138;T7I8P5d7h7m2R32X3
288833;Felheart Gloves;4;30;;c;100;n;2139;T9I8P4d5h5K0.5R32X3
288840;Gloves of Prophecy;4;30;;c;10;n;2140;T5I8P8h9m3R32X3
288853;Nightslayer Gloves;4;30;;l;8;n;2141;S6A9T8H0.5R70X3
288858;Cenarion Gloves;4;30;;l;400;n;2142;T8I9P8h9R70X3
288865;Earthfury Gauntlets;4;30;;l;40;n;2143;T7I6P8d5h5K0.5R70X3
288878;Giantstalker's Gloves;4;30;;l;4;n;2144;A9T6H1R70X3
288886;Lawbringer Gauntlets;4;30;;m;2;n;2145;S5T8I8P7h9R149X3
288889;Gauntlets of Might;4;30;;m;1;n;2146;S11T8H0.5D3R149X3
]==],
[11] = [==[
942;Freezing Band;4;52;47;;;;;O13!18
1076;Defias Renegade Ring;3;26;21;;;pu;;A4T6
1156;Lavishly Jeweled Ring;3;22;17;;;pu;;A2I6
1447;Ring of Saviors;4;46;41;;;u;;T15p12!31
1491;Ring of Precision;3;27;22;;;u;;A6P3
1980;Underworld Band;4;43;38;;;;;T12I5W14
2039;Plains Ring;3;29;24;;;u;;T8I3
2246;Myrmidon's Signet;4;58;53;;;u;;S11A7T17
2262;Mark of Kern;3;36;31;;;u;;T4a20
2933;Seal of Wrynn;3;31;;;;pu;;S3A3T4I4P3
2951;Ring of the Underwood;3;36;31;;;u;;S2A10T3
5266;Eye of Adaegus;3;53;48;;;u;;T5I6P12
6321;Silverlaine's Family Seal;3;26;21;;;pu;;S5T2!105
6332;Black Pearl Ring;3;24;19;;;u;;T2I2P6
6414;Seal of Sylvanas;3;29;;;;p;;T8a6
6440;Brainlash;3;48;43;;;u;;I10P5d11h11
6463;Deep Fathom Ring;3;24;19;;;pu;;T3i2
6693;Agamaggan's Clutch;3;35;30;;;pu;;T5P6!113
7686;Ironspine's Eye;3;35;30;;;pu;;S4A9
8350;The 1 Ring;2;15;10;;;;;S1A1T1I1P1
9447;Electrocutioner Lagnut;3;34;29;;;pu;;T4P7d3h9
9533;Masons Fraternity Ring;3;49;;;;p;;A14T5
9538;Talvash's Gold Ring;3;37;;;;pu;;T10D3
9588;Nogg's Gold Ring;3;37;;;;pu;;T10D3
10634;Mindseye Circle;3;46;41;;;u;;T4I12H0.5
11669;Naglering;3;59;54;;;pu;;T10D5R60!249
11824;Cyclopean Band;3;54;49;;;pu;;S4T8I7P4d9h9
12344;Seal of Ascension;3;61;;;;pu;;X10Y10J10
12543;Songstone of Ironforge;3;60;;;;p;;I7d18h18i2
12544;Thrall's Resolve;3;60;;;;p;;S6T7R150
12545;Eye of Orgrimmar;3;60;;;;p;;I7d18h18i2
12548;Magni's Will;3;60;;;;p;;S7T8K1
12985;Ring of Defense;3;22;17;;;u;;D4
12996;Band of Purification;3;23;18;;;u;;T2P6
13001;Maiden's Circle;3;61;55;;;;;I7P6d18h18
13093;Blush Ember Ring;3;37;32;;;u;;S4A5P8
13094;The Queen's Jewel;3;30;25;;;u;;T1I2P8
13095;Assault Band;3;44;39;;;u;;T7P5a20
13096;Band of the Hierophant;3;60;55;;;u;;T7I10P11
13097;Thunderbrow Ring;3;29;24;;;u;;S8A3
13098;Painweaver Band;3;63;58;;;p;;T9a12K1
13143;Mark of the Dragon Lord;4;61;56;;;p;;!321
13178;Rosewine Circle;3;60;55;;;pu;;d8h24m6
13283;Magus Ring;3;59;54;;;pu;;T8I12P7H0.5
13345;Seal of Rivendare;3;63;58;;;pu;;I17d8h8
13373;Band of Flesh;3;60;55;;;pu;;S6A3T16R40
13392;The Postmaster's Seal;3;61;56;;;p;81;T6I3P12d13h13
15855;Ring of Protection;3;60;;;;p;;T9R150
16058;Fordring's Seal;3;63;;;;p;;T5I6d12h37
16999;Royal Seal of Alexis;3;59;54;;;n;;T10I10P8
17001;Elemental Circle;3;62;;;;p;;X13Y13
17045;Blood of the Martyr;3;61;;;;p;;T10I10d12h12
17713;Blackstone Ring;3;54;49;;;pu;;T6a20H1
18022;Royal Seal of Alexis;3;62;;;;p;;T10P8d7h22
18103;Band of Rumination;3;63;58;;;p;;K1m5
18302;Band of Vigor;3;58;53;;;pu;;S8A7T7P10
18314;Ring of Demonic Guile;3;59;54;;;p;;I10H1m4
18315;Ring of Demonic Potency;3;59;54;;;p;;T10p12D7
18345;Murmuring Ring;3;60;55;;;pu;;I13!387
18395;Emerald Flame Ring;3;62;57;;;pu;;T7I12P8d5h15
18398;Tidal Loop;3;63;;;;p;;T4I7P4X15
18399;Ocean's Breeze;3;63;;;;p;;S4A7T4X15
18403;Dragonslayer's Signet;4;65;;;;pu;;T11I11d7h7K1X6
18500;Tarnished Elven Ring;3;61;56;;;pu;;A10H1Z10
18522;Band of the Ogre King;3;63;58;;;pu;;S14T13
18543;Ring of Entropy;4;66;60;;;p;;T11I13P8K1
18585;Band of Allegiance;3;35;;;;p;;S9T4
18586;Lonetree's Circle;3;35;;;;p;;T6I6P4
18701;Innervating Band;3;59;54;;;u;;A15T9p6
18760;Necromantic Band;3;62;57;;;pu;;p17G15
18813;Ring of Binding;4;68;60;;;pu;;e0.5D6R40U8
18821;Quick Strike Ring;4;67;60;;;pu;;S5T8a30K1
18879;Heavy Dark Iron Ring;4;66;60;;;pu;;T20D5R110
18968;Ring of Critical Testing;4;60;;;;pn;;K50
18970;Ring of Critical Testing 2;4;60;;;;pn;;K50
18971;Ring of Critical Testing 3;4;60;;;;pn;;!496
18982;Ring of Critical Testing 4;4;60;;;;pn;;K50
19065;Emerald Circle;3;59;;;;pn;;T14P8
19109;Deep Rooted Ring;3;63;58;;;p;;T10I10d12h12
19138;Band of Sulfuras;4;78;60;;;pu;;T13I23P10
19140;Cauterizing Band;4;71;60;;;p;;T9I12d15h46
19147;Ring of Spell Power;4;66;60;;;p;;d33h33
19302;Darkmoon Ring;3;55;50;;;p;;T14p14
19325;Don Julio's Band;4;60;55;;;pu;;T10a14H1K1;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19376;Archimtiros' Ring of Reckoning;4;83;60;;;pu;;A14T28
19382;Pure Elementium Band;4;83;60;;;pu;;T9I10P10h53
19384;Master Dragonslayer's Ring;4;83;60;;;pu;;T14a48H1
19397;Ring of Blackrock;4;75;60;;;pu;;d19h19m9
19403;Band of Forced Concentration;4;75;60;;;pu;;T9I12d21h21H1
19432;Circle of Applied Force;4;75;60;;;pu;;S12A22T9
19434;Band of Dark Dominion;4;70;60;;;pu;;T12I6W33
19510;Legionnaire's Band;3;63;58;;;pu;;S12A11T8;Warsong Outriders - Honored
19511;Legionnaire's Band;3;53;48;;;pu;;S10A9T6;Warsong Outriders - Honored
19512;Legionnaire's Band;3;43;38;;;pu;;S8A8T5;Warsong Outriders - Honored
19513;Legionnaire's Band;3;33;28;;;pu;;S6A6T4;Warsong Outriders - Honored
19514;Protector's Band;3;63;58;;;pu;;S12A11T8;Silverwing Sentinels - Honored
19515;Protector's Band;3;43;38;;;pu;;S8A8T5;Silverwing Sentinels - Honored
19516;Protector's Band;3;53;48;;;pu;;S10A9T6;Silverwing Sentinels - Honored
19517;Protector's Band;3;33;28;;;pu;;S6A6T4;Silverwing Sentinels - Honored
19518;Advisor's Ring;3;63;58;;;pu;;T8d14h14m4;Warsong Outriders - Honored
19519;Advisor's Ring;3;53;48;;;pu;;T6d12h12m4;Warsong Outriders - Honored
19520;Advisor's Ring;3;43;38;;;pu;;T5d9h9m3;Warsong Outriders - Honored
19521;Advisor's Ring;3;33;28;;;pu;;T4d7h7m2;Warsong Outriders - Honored
19522;Lorekeeper's Ring;3;63;58;;;pu;;T8d14h14m4;Silverwing Sentinels - Honored
19523;Lorekeeper's Ring;3;53;48;;;pu;;T6d12h12m4;Silverwing Sentinels - Honored
19524;Lorekeeper's Ring;3;43;38;;;pu;;T5d9h9m3;Silverwing Sentinels - Honored
19525;Lorekeeper's Ring;3;33;28;;;pu;;T4d7h7m2;Silverwing Sentinels - Honored
20006;Circle of Hope;3;52;;;;pu;;L21G6
20426;Advisor's Ring;3;23;18;;;pu;;T2d5h5m2;Warsong Outriders - Honored
20429;Legionnaire's Band;3;23;18;;;pu;;S4A4T2;Warsong Outriders - Honored
20431;Lorekeeper's Ring;3;23;18;;;pu;;T2d5h5m2;Silverwing Sentinels - Honored
20439;Protector's Band;3;23;18;;;pu;;S4A4T2;Silverwing Sentinels - Honored
20505;Chivalrous Signet;3;52;;;;pu;;S7T7I7d6h18
20600;Malfurion's Signet Ring;4;72;60;;;pu;;T17J20
20624;Ring of the Unliving;4;72;60;;;pu;;A21T16
20632;Mindtear Band;4;71;60;;;pu;;T6I6d22h22K1
20682;Elemental Focus Band;4;65;60;;;pu;;T8I11d22h22
20721;Band of the Cultist;3;65;60;;;un;;S7A12T12
21179;Band of Earthen Wrath;3;62;;;;pu;;I8K1m3
21182;Band of Earthen Might;3;66;;;;pu;;S6H1K1
21189;Might of Cenarius;4;62;;;;pu;;T8H1w4
21190;Wrath of Cenarius;4;66;;;;pu;;!568
21196;Signet Ring of the Bronze Dragonflight;4;60;60;;;pu;;S10T18D5;Brood of Nozdormu - Neutral
21197;Signet Ring of the Bronze Dragonflight;4;65;60;;;pu;;S11T19D5;Brood of Nozdormu - Friendly
21198;Signet Ring of the Bronze Dragonflight;4;70;60;;;pu;;S12T21D6;Brood of Nozdormu - Honored
21199;Signet Ring of the Bronze Dragonflight;4;75;60;;;pu;;S12T22D6;Brood of Nozdormu - Revered
21200;Signet Ring of the Bronze Dragonflight;4;80;60;;;pu;;S13T24D7;Brood of Nozdormu - Exalted
21201;Signet Ring of the Bronze Dragonflight;4;60;60;;;pu;;A18T8H1;Brood of Nozdormu - Neutral
21202;Signet Ring of the Bronze Dragonflight;4;65;60;;;pu;;A19T9H1;Brood of Nozdormu - Friendly
21203;Signet Ring of the Bronze Dragonflight;4;70;60;;;pu;;A21T11H1;Brood of Nozdormu - Honored
21204;Signet Ring of the Bronze Dragonflight;4;75;60;;;pu;;A22T11H1;Brood of Nozdormu - Revered
21205;Signet Ring of the Bronze Dragonflight;4;80;60;;;pu;;A24T13H1;Brood of Nozdormu - Exalted
21206;Signet Ring of the Bronze Dragonflight;4;60;60;;;pu;;T6I7d21h21m3;Brood of Nozdormu - Neutral
21207;Signet Ring of the Bronze Dragonflight;4;65;60;;;pu;;T7I8d22h22m3;Brood of Nozdormu - Friendly
21208;Signet Ring of the Bronze Dragonflight;4;70;60;;;pu;;T8I8d25h25m4;Brood of Nozdormu - Honored
21209;Signet Ring of the Bronze Dragonflight;4;75;60;;;pu;;T8I8d26h26m4;Brood of Nozdormu - Revered
21210;Signet Ring of the Bronze Dragonflight;4;80;60;;;pu;;T8I9d28h28m5;Brood of Nozdormu - Exalted
21393;Signet of Unyielding Strength;4;65;60;;1;pu;495;S11T14K1
21396;Ring of Eternal Justice;4;65;60;;2;pu;506;S12T11I12d13h13
21399;Ring of the Gathering Storm;4;65;60;;40;pu;502;S8A9T10I11d12h12
21402;Signet of the Unseen Path;4;65;60;;4;pu;510;A19T11I8
21405;Band of Veiled Shadows;4;65;60;;8;pu;498;S11A18T8
21408;Band of Unending Life;4;65;60;;400;pu;494;S10A10T9I8P7m5
21411;Ring of Infinite Wisdom;4;65;60;;10;pu;508;T10I13m5
21414;Band of Vaulted Secrets;4;65;60;;80;pu;504;T9d18h18K1
21417;Ring of Unspoken Names;4;65;60;;100;pu;500;T12d14h14H1K1
21477;Ring of Fury;3;74;60;;;pu;;T9a30H1
21483;Ring of the Desert Winds;3;73;60;;;pu;;I9d9h9K1m3
21526;Band of Icy Depths;4;77;60;;;pu;;T19Y20!184
21563;Don Rodrigo's Band;4;60;60;;;pu;;T6K1i5;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
21596;Ring of the Godslayer;4;88;60;;;pu;;A27T17
21601;Ring of Emperor Vek'lor;4;81;60;;;pu;;A12T18D9R100
21620;Ring of the Martyr;4;78;60;;;pu;;T10h51m5
21677;Ring of the Qiraji Fury;4;78;60;;;pu;;T12a40K1
21681;Ring of the Devoured;4;78;60;;;pu;;T10I13h15m8
21687;Ukko's Ring of Darkness;4;76;60;;;pu;;T13p18G20
21695;Angelista's Touch;4;75;60;;;pu;;S11T17D6g1
21707;Ring of Swarming Thought;4;73;60;;;pu;;d26h26i5
21709;Ring of the Fallen God;4;88;60;;;pu;;T5I6d37h37H1
21836;Ritssyn's Ring of Chaos;4;71;60;;;pu;;T6d25h25K1
22255;Magma Forged Band;3;57;52;;;pu;;S7A12T7
22257;Bloodclot Band;3;57;52;;;pu;;T8I8P6d5h15!592
22326;Amalgam's Band;3;63;58;;;pu;;T5I6K1m3
22331;Band of the Steadfast Hero;3;62;57;;;pu;;S7T12D7
22334;Band of Mending;3;62;57;;;pu;;T7I7P6d10h31
22339;Rune Band of Wizardry;3;63;58;;;pu;;T7d13h13H1Z7
22433;Don Mauricio's Band of Domination;3;63;58;;;pu;;T10d11h11K1
22680;Band of Resolution;3;66;;;;pu;;T18D5
22681;Band of Piety;3;66;;;;pu;;T10I10d7h22m4
22707;Ramaladni's Icy Grasp;4;80;;;;pu;;T15Y25
22725;Band of Cenarius;3;70;;;;pu;;T10J19
22939;Band of Unanswered Prayers;4;83;60;;;pu;;T11I11P12h51
23018;Signet of the Fallen Defender;4;83;60;;;pu;;T24H1R140
23025;Seal of the Damned;4;85;60;;;pu;;T17d21h21H1K1
23028;Hailstone Band;4;83;60;;;pu;;T18g1Y20
23031;Band of the Inevitable;4;83;60;;;pu;;d36h36H1
23037;Ring of Spiritual Fervor;4;85;60;;;pu;;T11I14m10
23038;Band of Unnatural Forces;4;85;60;;;pu;;a52H1K1
23059;Ring of the Dreadnaught;4;92;60;;1;pu;523;T27D10g1
23060;Bonescythe Ring;4;92;60;;8;pu;524;S20A20T10H1
23061;Ring of Faith;4;92;60;;10;pu;525;I16P16h55
23062;Frostfire Ring;4;92;60;;80;pu;526;T10I10d30h30K1
23063;Plagueheart Ring;4;92;60;;100;pu;529;T24d29h29
23064;Ring of the Dreamwalker;4;92;60;;400;pu;521;T16I16P16h37
23065;Ring of the Earthshatterer;4;92;60;;40;pu;527;T16I16h37m6
23066;Ring of Redemption;4;92;60;;2;pu;528;T16I16h37m6
23067;Ring of the Cryptstalker;4;92;60;;4;pu;530;A30m6
23237;Ring of the Eternal Flame;4;83;60;;;pu;;I10F34K1
260216;Ouroboros Ring;3;62;;;;pu;;S7T13R100
260217;Eagle's Head Signet;3;62;;;;pu;;A14I8P7
260218;Malefactor's End;3;62;;;;pu;;T6I14m4
260219;Engraved Band;3;62;;;;pu;;S14P10K0.5
270081;Purified Ring;3;44;;;;p;;I12d5h5
271908;Theramore Signet;3;63;58;;;pu;;T16a17;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271909;Theramore Signet;3;53;48;;;pu;;T14a15;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271910;Theramore Signet;3;43;38;;;pu;;T11a12;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271911;Theramore Signet;3;33;28;;;pu;;T8a9;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271913;Militant's Band;3;63;58;;;pu;;T16m4;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271914;Militant's Band;3;53;48;;;pu;;T14m3;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271915;Militant's Band;3;43;38;;;pu;;T11m3;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271916;Militant's Band;3;33;28;;;pu;;T8m2;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
272064;Insurgent's Band;3;63;58;;;pu;;T16a17;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272065;Insurgent's Band;3;53;48;;;pu;;T14a15;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272066;Insurgent's Band;3;43;38;;;pu;;T11a12;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272067;Insurgent's Band;3;33;28;;;pu;;T8a9;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272068;Darkspear Signet;3;63;58;;;pu;;T16m4;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272069;Darkspear Signet;3;53;48;;;pu;;T14m3;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272070;Darkspear Signet;3;43;38;;;pu;;T11m3;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272071;Darkspear Signet;3;33;28;;;pu;;T8m2;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272406;Channeler's Ring;3;65;60;;;pu;;I14d9h9H1
272407;Blessed Band of Light;3;65;60;;;pu;;T10P8d10h31
272408;Cutthroat's Signet;3;65;60;;;pu;;A14T8H1
272409;Ring of Awareness;3;65;60;;;pu;;S8T10D9
273030;Ring of Power Regulation;3;33;28;;;pu;;d6h6m3
273031;Runemender's Seal;3;32;27;;;pu;;I6P6d3h9
273032;Bonebinder's Signet;3;31;25;;;pu;;S5P6R40
273806;Dark Horde Band;3;26;21;;;pu;;T6d6h6
273820;Nightskulker Ring;3;28;23;;;pu;;!252!714
273839;Spiked Shell Band;3;27;22;;;pu;;T5!717
274295;Band of Crimson Light;3;42;37;;;pu;;d6h18i3
274614;Knucklebone Ring;3;41;36;;;pu;;T7w2
274642;Blood Ritual Ring;3;48;43;;;pu;;T13D3
274746;Sea Giant's Toe Ring;2;35;30;;;p;;d6h18;Booty Bay - Friendly
274754;Suspicious Spare Part;3;45;40;;;p;;S7T11;Gadgetzan - Honored
275000;Zarmok's Plated Signet;3;45;40;;;pu;;T9H0.5
275043;Bloodmaster's Ring;3;45;;;;p;;T7I6d9h9
275044;Bloodsport Band;3;45;;;;p;;T6a22p5
275045;Ogre Horn Ring;3;45;;;;p;;S4A3T10D3
275738;Jereman's Bauble;3;61;;;;p;;I11P7d15h15
275740;Ring of Nature's Cycles;3;61;;;;p;;P14d7h20p9
275968;Initiate's Signet of Ferocity;3;63;60;;;pu;;T10a20H1;The Watchers - Friendly
275969;Initiate's Signet of Brilliance;3;63;60;;;pu;;T6d8h8K1;The Watchers - Friendly
275970;Initiate's Signet of Resolve;3;63;60;;;pu;;T10P10d7h22;The Watchers - Friendly
275971;Initiate's Signet of Vigilance;3;63;60;;;pu;;T10e1D6;The Watchers - Friendly
275972;Tracker's Signet of Ferocity;3;68;60;;;pu;;T11a24H1;The Watchers - Honored
275973;Tracker's Signet of Brilliance;3;68;60;;;pu;;T8d10h10K1;The Watchers - Honored
275974;Tracker's Signet of Resolve;3;68;60;;;pu;;T10P11d9h26;The Watchers - Honored
275975;Tracker's Signet of Vigilance;3;68;60;;;pu;;T14e1D7;The Watchers - Honored
275976;Watcher's Signet of Ferocity;4;60;60;;;pu;;T13a30H1;The Watchers - Revered
275977;Watcher's Signet of Brilliance;4;60;60;;;pu;;T10d15h15K1;The Watchers - Revered
275979;Watcher's Signet of Resolve;4;60;60;;;pu;;T10P13d11h33;The Watchers - Revered
275980;Watcher's Signet of Vigilance;4;60;60;;;pu;;T16e1D8;The Watchers - Revered
275981;Warden's Signet of Ferocity;4;70;60;;;pu;;T15a35H1;The Watchers - Exalted
275982;Warden's Signet of Brilliance;4;70;60;;;pu;;T13d18h18K1;The Watchers - Exalted
275983;Warden's Signet of Resolve;4;70;60;;;pu;;T10P15d13h39;The Watchers - Exalted
275984;Warden's Signet of Vigilance;4;70;60;;;pu;;T19e1D8;The Watchers - Exalted
276073;Band of the Damned;3;61;56;;;pu;;I11P6d15h15
276202;Disengagement Ring;2;45;40;;;p;;A8P5;Powderfuse - Friendly
276396;Ezra's Seal of Authenticity;3;59;54;;;pu;;S9T12D3g0.5
276734;Wrex's Pinky Ring;3;52;47;;;pu;;A11T9p9
276899;Knucklebound Thimble;3;38;1;;;p;;T8p9R50
277210;Pyrewood Signet Ring;3;25;;;8;p;;A4T4H0.4
278269;Basaltus' Seal;4;68;60;;;pu;;S9T15D6
278311;Ring of Last Light;4;65;60;;;pu;;S12T10H0.8K1
278395;Band of the Bound Wyrm;4;72;60;;;pu;;T8d15h15H1.3!812
278426;Gloomrunner's Ring;4;65;60;;;pu;;A13T13H1.5
278433;Loop of Lingering Echoes;4;68;60;;;pu;;I9K1!816
278498;Astraea's Promise;4;75;60;;;pu;;T10I11P14d13h40
278506;Ring of Root and Star;4;75;60;;;pu;;S7T15e1.1D4!831
278519;Votive Ring;4;65;60;;;pu;;T10I10P11d11h33
278547;Nighthunt Signet;4;70;60;;;pu;;S9A9T10I8d14h14
278921;Ring of Violet Diamonds;4;65;60;;;pu;;S11I10d19h19e1
278927;Purified Loop;4;68;60;;;pu;;T13I8L23D6
278945;The Uncertain Circle;4;70;60;;;pu;;A20T12e0.9
278981;Signet of Darkhallow;4;72;60;;;pu;;T9I9d16h16H1.2i3
279499;Paradox Band;4;75;60;;;pu;;T10C37
279512;Ring of Feral Hunger;4;65;60;;;pu;;S13T12I10d13h13
279518;Nordrassil's Ward;4;65;60;;;pu;;S8T18D8R80
280015;Venomvessel Ring;3;63;58;;;pu;;T11P9H1.1
280212;Band of Fallen Ambition;4;72;60;;;pu;;S16A14H1.6
280213;Darkened Apotheosis Signet;4;72;60;;;pu;;T10I9d13h40!802
281320;Rune-Etched Ring;3;32;;;;p;;T10
281634;Field Researcher's Loop;3;35;;;;p;;A7T7
281635;Philanthropist's Ring;3;35;;;;p;;I5d10h10
282080;Flame Seared Signet;2;57;52;;;u;;T8d6h6!906
282283;Malignant Root;3;32;1;;;p;;T7a8d4h4
282705;Ruul's Secondstone;3;41;36;;;p;;P9d9
284041;Ironback Signet;2;53;48;;;;;T10D4
284079;High Clerist's Seal;3;65;60;;;p;;T11P14d5h16
284102;Signet of the Soulless Rider;3;62;57;;;p;2130;S14P9H0.5
284253;Eternally Frozen Band;3;62;57;;;pu;;O16Y15
284282;Queen Guard's Royal Seal;3;50;45;;;;;S11A8T6
284699;Still Water Band;2;29;24;;;;;T4!925
284715;First Mate Band;3;22;17;;;pu;2131;S4T5
284716;Band of the Better Half;4;70;60;;;pu;2131;S18T10e1.2
285089;Swamp Roamer's Band;2;39;34;;;;;T6!928
285190;Wyvern Heart Band;3;34;29;;;p;;A5T5a15
285330;Signet of the Zhevra;3;23;18;;;p;2132;A6P2
286428;Band of Bossman;3;45;40;;;pu;;T6P5d7h22
286554;Warleader's Signet;3;47;42;;;p;;S12T6
286651;Flamestarter's Signet;3;40;35;;;pu;;I10F9
286745;Furlfeather Ring;2;14;9;;;;;d1h2
287043;Predaceous Band;3;60;55;;;;;T14!747!882
288919;Band of Accuria;4;30;;;;un;;A7T4H0.9
288924;Seal of the Archmagus;4;30;;;;un;;T5I5P5m1X3Y3Z3G3J3
288927;Quick Strike Ring;4;30;1;;;un;;S2T4a14K0.5
288928;Heavy Dark Iron Ring;4;30;1;;;un;;T10D2R53
288929;Band of Sulfuras;4;30;1;;;un;;T6I10P4
288930;Cauterizing Band;4;30;1;;;n;;T4I5d7h21
288931;Ring of Spell Power;4;30;1;;;n;;d16h16
]==],
[13] = [==[
744;Thunderbrew's Boot Flask;2;44;;;;pu;;P8!2
833;Lifestone;4;56;51;;;u;;p15!7
1404;Tidal Charm;2;41;36;;;p;;!30
1490;Guardian Talisman;2;50;;;;p;;T9!35
1713;Ankh of Life;3;45;40;;;u;;P12!36
2802;Blazing Emblem;3;43;38;;;u;;X15!56
2820;Nifty Stopwatch;2;50;;;;pu;;!57
3456;Dog Whistle;3;30;25;;;pu;;G5!68
4130;Smotts' Compass;2;50;;;;pu;;g1!73
4381;Minor Recombobulator;2;28;;;;u;;!78;Engineering (140)
5079;Cold Basilisk Eye;2;40;35;;;u;;Y9!86
7506;Gnomish Universal Remote;2;25;;;;u;;!132!133;Engineering (125)
7734;Six Demon Bag;3;51;46;;;u;;!143
10418;Glimmering Mithril Insignia;2;50;;;;pu;;R100!203;Blacksmithing (225)
10455;Chained Essence of Eranikus;2;60;;;;pu;;!204
10659;Shard of the Splithooves;2;57;;;;pu;;m6p6!218
11122;Carrot on a Stick;2;50;;;;pu;;!241
11302;Uther's Strength;3;52;47;;;u;;d6h18!242
11810;Force of Will;3;60;55;;;pu;;D4!258
11811;Smoking Heart of the Mountain;3;55;50;;;p;;X7Y7G7J7!259
11815;Hand of Justice;3;58;53;;;pu;;a12!260
11819;Second Wind;3;59;54;;;pu;;d5h15!263
11832;Burst of Knowledge;3;58;53;;;pu;;m8!264
11905;Linken's Boomerang;2;56;;;;pu;;!266
12930;Briarwood Reed;3;60;55;;;pu;;!306!307
13164;Heart of the Scale;3;61;56;;;pun;;!323
13171;Smokey's Lighter;2;61;;;;p;;!324
13209;Seal of the Dawn;3;61;;;;pu;;!328
13213;Smolderweb's Eye;3;60;55;;;pu;;H1J5!329
13382;Cannonball Runner;3;61;56;;;pu;;H0.5!341
13503;Alchemist's Stone;2;50;45;;;pu;;P4!346;Alchemy (275)
13515;Ramstein's Lightning Bolts;3;60;55;;;pu;;!348
13544;Spectral Essence;2;60;;;;pu;;!349
13965;Blackhand's Breadth;3;63;;;;pu;;!357!358
13966;Mark of Tyranny;3;63;;;;pu;;g1!359
13968;Eye of the Beast;3;63;;;;pu;;K1!360
14022;Barov Peasant Caller;3;62;;;;p;;!364
14023;Barov Peasant Caller;3;62;;;;p;;!364
14557;The Lion Horn of Stormwind;4;63;58;;;u;;D8!376
15867;Prismcharm;2;60;;;;p;;!384
15873;Ragged John's Neverending Cup;3;60;;;;p;;!385
16022;Arcanite Dragonling;3;60;50;;;u;;!388;Engineering (300)
17064;Shard of the Scale;4;68;60;;;pu;241;m8!398!399
17690;Frostwolf Insignia Rank 1;2;60;;;;pu;;Y5!412
17691;Stormpike Insignia Rank 1;2;60;;;;pu;;Y5!413
17744;Heart of Noxxion;3;51;46;;;pu;;J12!420!421
17759;Mark of Resolution;2;60;;;;pu;;!424!425
17774;Mark of the Chosen;2;48;;;;pu;;!427
17900;Stormpike Insignia Rank 2;2;60;;;;pu;;p9Y5!413
17901;Stormpike Insignia Rank 3;2;60;;;;pu;;p9g1Y5!413
17902;Stormpike Insignia Rank 4;3;60;;;;pu;;p18g1Y8!413
17903;Stormpike Insignia Rank 5;3;60;;;;pu;;p25g1Y10!413
17904;Stormpike Insignia Rank 6;4;60;;;;pu;;p30g2Y10!430
17905;Frostwolf Insignia Rank 2;2;60;;;;pu;;p9Y5!412
17906;Frostwolf Insignia Rank 3;2;60;;;;pu;;p9g1Y5!412
17907;Frostwolf Insignia Rank 4;3;60;;;;pu;;p18g1Y8!412
17908;Frostwolf Insignia Rank 5;3;60;;;;pu;;p25g1Y10!412
17909;Frostwolf Insignia Rank 6;4;60;;;;pu;;p30g2Y10!431
18354;Pimgib's Collar;3;60;55;;100;pu;;F14!447
18355;Ferra's Collar;3;60;55;;4;pn;;!448
18370;Vigilance Charm;3;62;57;;;pu;;S10!449
18371;Mindtap Talisman;3;61;56;;;pu;;m6!450
18406;Onyxia Blood Talisman;4;65;;;;pu;;p12D8y1X25
18465;Royal Seal of Eldre'Thalas;3;62;;;8;pu;;H1J15!460
18466;Royal Seal of Eldre'Thalas;3;62;;;1;pu;;J15
18467;Royal Seal of Eldre'Thalas;3;62;;;100;pu;;J15!461
18468;Royal Seal of Eldre'Thalas;3;62;;;80;pu;;C21m4J15
18469;Royal Seal of Eldre'Thalas;3;62;;;10;pu;;d7h22J15!462
18470;Royal Seal of Eldre'Thalas;3;62;;;400;pu;;d7h22J15!463
18471;Royal Seal of Eldre'Thalas;3;62;;;40;pu;;J15!461
18472;Royal Seal of Eldre'Thalas;3;62;;;2;pu;;d7h22J15!464
18473;Royal Seal of Eldre'Thalas;3;62;;;4;pu;;A10J15!465
18537;Counterattack Lodestone;3;63;58;;;pu;;!471!472
18634;Gyrofreeze Ice Reflector;3;52;47;;;u;;Y15!477;Engineering (260)
18637;Major Recombobulator;2;55;;;;u;;!478;Engineering (275)
18638;Hyper-Radiant Flame Reflector;3;58;53;;;u;;X18!479;Engineering (290)
18639;Ultra-Flash Shadow Reflector;3;60;55;;;u;;G20!480;Engineering (300)
18706;Arena Master;2;40;35;;;pu;;T7!483
18815;Essence of the Pure Flame;4;75;60;;;pu;;!487
18820;Talisman of Ephemeral Power;4;66;60;;;pu;;!488
18834;Insignia of the Horde;3;1;;;1;pu;;!490
18845;Insignia of the Horde;3;1;;;40;pu;;!490
18846;Insignia of the Horde;3;1;;;4;pu;;!490
18849;Insignia of the Horde;3;1;;;8;pu;;!491
18850;Insignia of the Horde;3;1;;;80;pu;;!492
18851;Insignia of the Horde;3;1;;;10;pu;;!493
18852;Insignia of the Horde;3;1;;;100;pu;;!491
18853;Insignia of the Horde;3;1;;;400;pu;;!494
18854;Insignia of the Alliance;3;1;;;1;pu;;!490
18856;Insignia of the Alliance;3;1;;;4;pu;;!490
18857;Insignia of the Alliance;3;1;;;8;pu;;!491
18858;Insignia of the Alliance;3;1;;;100;pu;;!491
18859;Insignia of the Alliance;3;1;;;80;pu;;!492
18862;Insignia of the Alliance;3;1;;;10;pu;;!493
18863;Insignia of the Alliance;3;1;;;400;pu;;!494
18864;Insignia of the Alliance;3;1;;;2;pu;;!493
18951;Evonice's Landin' Pilla;2;50;;;;pu;;P10!495
19024;Arena Grand Master;3;55;50;;;pu;;g1!499!500
19120;Rune of the Guard Captain;2;51;;;;pu;;H0.7!503
19141;Luffa;2;50;;;;pu;;!504
19287;Darkmoon Card: Heroism;4;65;60;;;pu;;!507
19288;Darkmoon Card: Blue Dragon;4;65;60;;;pu;;!508
19289;Darkmoon Card: Maelstrom;4;65;60;;;pu;;!509
19290;Darkmoon Card: Twisting Nether;4;65;60;;;pu;;!510
19336;Arcane Infused Gem;4;76;60;;4;pu;;!513
19337;The Black Book;4;76;60;;100;pu;;!514
19339;Mind Quickening Gem;4;76;60;;80;pu;;!515
19340;Rune of Metamorphosis;4;76;60;;400;pu;;!516
19341;Lifegiving Gem;4;76;60;;1;pu;;!517
19342;Venomous Totem;4;76;60;;8;pu;;!518
19343;Scrolls of Blinding Light;4;76;60;;2;pu;;!519
19344;Natural Alignment Crystal;4;76;60;;40;pu;;!520
19345;Aegis of Preservation;4;76;60;;10;pu;;!521
19379;Neltharion's Tear;4;83;60;;;pu;;d44h44H2
19395;Rejuvenating Gem;4;75;60;;;pu;;h66m9
19406;Drake Fang Talisman;4;75;60;;;pu;;a56H2g1
19431;Styleen's Impeding Scarab;4;75;60;;;pu;;D13b5
19812;Rune of the Dawn;3;61;;;;pu;;!531
19948;Zandalarian Hero Badge;4;68;;;;pu;;!532
19949;Zandalarian Hero Medallion;4;68;;;;pu;;!533
19950;Zandalarian Hero Charm;4;68;;;;pu;;!534
19951;Gri'lek's Charm of Might;4;65;60;;1;pu;474;!535
19952;Gri'lek's Charm of Valor;4;65;60;;2;pu;475;!536
19953;Renataki's Charm of Beasts;4;65;60;;4;pu;477;!537
19954;Renataki's Charm of Trickery;4;65;60;;8;pu;478;!538
19955;Wushoolay's Charm of Nature;4;65;60;;400;pu;479;!539
19956;Wushoolay's Charm of Spirits;4;65;60;;40;pu;476;!540
19957;Hazza'rah's Charm of Destruction;4;65;60;;100;pu;481;!541
19958;Hazza'rah's Charm of Healing;4;65;60;;10;pu;480;!542
19959;Hazza'rah's Charm of Magic;4;65;60;;80;pu;482;!543
19979;Hook of the Master Angler;3;65;;;;pu;;!546
19990;Blessed Prayer Beads;3;52;;;10;pu;;d4h11G7!547
19991;Devilsaur Eye;3;52;;;4;pu;;a16!548
19992;Devilsaur Tooth;3;52;;;4;pu;;A7!549
20036;Fire Ruby;3;52;;;80;pu;;F14!552
20071;Talisman of Arathor;3;63;58;;;pu;;T12!554;The League of Arathor - Friendly, The League of Arathor - Friendly
20072;Defiler's Talisman;3;63;58;;;pu;;T12!554;The Defilers - Friendly, The Defilers - Friendly
20130;Diamond Flask;3;52;;;1;pu;;!555
20503;Enamored Water Spirit;3;52;;;40;pu;;m4Y15!556
20512;Sanctified Orb;3;52;;;2;pu;;d15h15!557
20525;Earthen Sigil;3;52;;;;pn;;!558
20534;Abyss Shard;3;52;;;100;pu;;d12h12G10!559
20636;Hibernation Crystal;4;71;60;;;pu;;!560
21115;Defiler's Talisman;3;53;48;;;pu;;T10!561;The Defilers - Friendly, The Defilers - Friendly
21116;Defiler's Talisman;3;43;38;;;pu;;T8!562;The Defilers - Friendly, The Defilers - Friendly
21117;Talisman of Arathor;3;53;48;;;pu;;T10!561;The League of Arathor - Friendly, The League of Arathor - Friendly
21118;Talisman of Arathor;3;43;38;;;pu;;T8!562;The League of Arathor - Friendly, The League of Arathor - Friendly
21119;Talisman of Arathor;3;33;28;;;pu;;T6!563;The League of Arathor - Friendly, The League of Arathor - Friendly
21120;Defiler's Talisman;3;33;28;;;pu;;T6!563;The Defilers - Friendly, The Defilers - Friendly
21180;Earthstrike;4;66;;;;pu;;!566
21181;Grace of Earth;3;66;;;;pu;;!567
21326;Defender of the Timbermaw;4;62;;;;pu;2071;!569;Timbermaw Hold - Exalted
21473;Eye of Moam;3;74;60;;;pu;;!570
21488;Fetish of Chitinous Spikes;3;73;60;;;pu;;!571
21565;Rune of Perfection;3;45;40;;;pu;;T8!573;Silverwing Sentinels - Friendly, Warsong Outriders - Friendly
21566;Rune of Perfection;3;25;20;;;pu;;T4!574;Silverwing Sentinels - Friendly, Warsong Outriders - Friendly
21567;Rune of Duty;3;45;40;;;pu;;T8X10Y10Z10G10J10V10!575;Silverwing Sentinels - Friendly, Warsong Outriders - Friendly
21568;Rune of Duty;3;25;20;;;pu;;T4X6Y6Z6G6J6V6!576;Silverwing Sentinels - Friendly, Warsong Outriders - Friendly
21579;Vanquished Tentacle of C'Thun;4;88;60;;;pu;;!577
21625;Scarab Brooch;4;78;60;;;pu;;!578
21647;Fetish of the Sand Reaver;4;77;60;;;pu;;!579
21670;Badge of the Swarmguard;4;76;60;;;pu;;!580
21685;Petrified Scarab;4;76;60;;;pu;;!581
21891;Shard of the Fallen Star;4;75;60;;;p;;!582
22268;Draconic Infused Emblem;3;63;58;;;pu;;X15!593
22321;Heart of Wyrmthalak;3;61;56;;;pu;;X13!594
22678;Talisman of Ascendance;4;60;;;;pu;;!613
22954;Kiss of the Spider;4;85;60;;;pu;;H1K1!614
23001;Eye of Diminution;4;85;60;;;pu;;K2!615
23027;Warmth of Forgiveness;4;85;60;;;pu;;m10!619
23040;Glyph of Deflection;4;90;60;;;pu;;b3!620
23041;Slayer's Crest;4;90;60;;;pu;;a64!621
23042;Loatheb's Reflection;4;85;60;;;pu;;X13Y13Z13G13J13!622
23046;The Restrained Essence of Sapphiron;4;90;60;;;pu;;d40h40!623
23047;Eye of the Dead;4;90;60;;;pu;;h70!624
23206;Mark of the Champion;4;90;;;;pu;;!632!633
23207;Mark of the Champion;4;90;;;;pu;;!634!635
23558;The Burrower's Shell;4;81;60;;;pu;;!636
23570;Jom Gabbar;4;81;60;;;pu;;!637
249469;Frozen Heart of the Mountain;3;55;50;;;pu;;H0.9X7Y7G7J7!644
249470;Molten Heart of the Mountain;3;55;50;;;pu;;w2X7Y7G7J7!645
249473;Dormant Heart of the Mountain;3;55;50;;;pu;;X7Y7G7J7!646
260205;Highborne Research Tablet;2;55;;;;pu;;!651
260308;Hyjal Postal Clasp;2;58;;;;p;;Y10J10!652
260819;EZ-Thro Field Transporter: Gadgetzan;2;60;55;;;u;;!653
260820;SAF-T Emergency Ripper: Everlook;2;60;55;;;u;;!654
260821;EZ and SAF Field Transporter: Mt. Hyjal;2;60;60;;;u;;!655
260824;Gnomish Poultryizer;3;60;60;;;pu;;!656
268873;Defender of the Barkskin;4;62;55;;;pu;2071;!667;Barkskin Burrow - Exalted
269741;Scented Runewood Brooch;2;58;;;;p;;!669!670
270225;Jewel of the Guard Captain;2;51;;;;pu;;K0.5!671
270226;Golden Banana;2;50;;;;pu;;!672
270275;Cleansed Vilebranch Medallion;2;51;;;;pu;;H0.7!503
270276;Cleansed Vilebranch Icon;2;51;;;;pu;;K0.5!671
271903;Enriched Seal;3;53;48;;;pu;;T10!674;Theramore Expeditionary Force - Friendly, Theramore Expeditionary Force - Friendly
271904;Volunteer's Lucky Seal;3;38;33;;;pu;;T7X8Y8Z8G8J8V8!675;Theramore Expeditionary Force - Friendly, Theramore Expeditionary Force - Friendly
271905;Enriched Seal;3;38;33;;;pu;;T7!676;Theramore Expeditionary Force - Friendly, Theramore Expeditionary Force - Friendly
271906;Volunteer's Lucky Seal;3;53;48;;;pu;;T10X12Y12Z12G12J12V12!677;Theramore Expeditionary Force - Friendly, Theramore Expeditionary Force - Friendly
272059;Darkspear Voodoo Seal;3;38;33;;;pu;;T7!676;Darkspear Raiders - Friendly, Darkspear Raiders - Friendly
272060;Relentless Raider's Seal;3;53;48;;;pu;;T10X12Y12Z12G12J12V12!677;Darkspear Raiders - Friendly, Darkspear Raiders - Friendly
272061;Darkspear Voodoo Seal;3;53;48;;;pu;;T10!674;Darkspear Raiders - Friendly, Darkspear Raiders - Friendly
272062;Relentless Raider's Seal;3;38;33;;;pu;;T7X8Y8Z8G8J8V8!675;Darkspear Raiders - Friendly, Darkspear Raiders - Friendly
272437;Adaptive Combat Assistant;3;65;60;;;pu;;e1.1!688
272438;Weakness Analyzer;3;65;60;;;pu;;d18h18!689
272439;Serenity Field;3;65;60;;;pu;;d7h21!690
272440;Defender's Grip Stabilizer;3;65;60;;;pu;;D13!691
273298;Lookie's Spyglass;3;23;18;;;pu;;P1!707
273643;Worgenbane Talisman;3;26;21;;;pu;;m2!710
273840;Cursed Murloc Eye;3;29;24;;;pu;;!718
274152;Roogug's Severed Head;3;30;25;;;pu;;P6!721
274386;Toy Soldier;2;58;;;;pu;;p16!727
274444;Greater Insignia of the Horde;3;1;;;;pu;;!730;Corporal/Grunt (Rank 2)
274445;Greater Insignia of the Alliance;3;1;;;;pu;;!730;Corporal/Grunt (Rank 2)
274615;Heart of the Primeval;3;40;35;;;pu;;Y18!736
274641;Theka's Last Breath;3;47;42;;;pu;;m6!737
274648;The Desert Rose;3;47;42;;;pu;;!739
274759;Everlook Pathcarver;3;55;50;;;pu;;J20!741;Everlook - Honored
274760;Everlook Delivery Bot;3;55;50;;;pu;;Y20!742;Everlook - Honored
274761;Parachute-Priest Pager;3;55;50;;;pu;;G20!743;Everlook - Honored
275009;Emblem of Slamming;3;47;42;;;pu;;a14!748
275347;Lichbane;2;59;;;;pu;;X4Y4Z4G4J4!749
276337;Thaelemaches' Talisman;2;59;;;;pu;;a18X6G6!763
276743;Fingerbreaker Stamp;3;53;48;;;pu;;D6!771
276744;Zarla's Snack Pouch;3;55;50;;;pu;;d11h11J13!772
276895;Transformative Cocoon;2;30;1;;;pu;;!774
277559;Shen'dralar Relic;3;60;55;;;pu;;T9U7!775
277844;Mirage Mirror;2;40;35;;;pu;;!776
277910;Mysticbloom Seed;2;40;35;;;p;;!777
277950;Wastewanderer Rations;2;40;35;;;p;;!778
278208;Seed of Eternity;4;65;60;;;pu;;T10D10!780
278304;Prism of Duality;4;65;60;;;pu;;H1.2!809
278419;Old Gloomlurker Eye;4;65;60;;;pu;;J15!813!814
278476;Bark of the Scale;4;72;60;;;pu;241;J15!398!824
278487;Wild God's Favor;4;72;60;;;pu;;J20!827
278939;The Hanging Thread;4;68;60;;;pu;;T10a30G15!854
278975;Inverted Stopwatch;4;70;60;;;pu;;q1.5!863
278990;Left Tusk of Umbrinoth;4;72;60;;;pu;;H1.1!865
280032;Bolt's Charged Eyeball;3;63;58;;;pu;;!888
280060;Lucky Shovelnose Tuft;3;60;55;;;pu;;S11P11!889
280065;Behemoth Bones;3;61;56;;;pu;;a34!890
280071;Flamebreak Talisman;3;61;56;;;pu;;X17!891
280074;Scalding Flamehoof;3;62;57;;;pu;;S4A4T4I4P4!892
280573;Right Tusk of Umbrinoth;4;72;60;;;pu;;e1.1!899
280766;Satchel of Potions;2;33;1;;;p;;!903
282778;Mark of the Red Flight;3;46;41;;;pu;;!271!914
284231;Sayaad Charm;3;63;58;;;pu;;G20!919
286014;Ravenlock's War Horn;4;65;60;;;pu;;!938
286556;Winds of Tanaris;3;53;48;;;pu;;a16J12!944
286646;Gill's Gills;3;40;35;;;pu;;a12Y10!184
291869;Wild God's Blessing;4;72;60;;;pu;;J20!974
]==],
[15] = [==[
1355;Buckskin Cape;2;17;12;;;;;A3R15
1930;Stonemason Cloak;2;18;13;;;;;T3R16
2059;Sentry Cloak;3;24;19;;;;;A4T5R21
2284;Rat Cloth Cloak;2;17;12;;;;;T3R15
2310;Embossed Leather Cloak;2;13;8;;;;;A1R12
2580;Reinforced Linen Cape;2;12;7;;;;;d1h1R11
3008;Wendigo Fur Cloak;2;11;6;;;;;S1R10
3475;Cloak of Flames;4;65;60;;;;;H1R50X7!69
4311;Heavy Woolen Cloak;2;21;16;;;;;P4d4h4R17
4326;Long Silken Cloak;2;37;32;;;;;I5d6h6R24
4327;Icy Cloak;3;40;35;;;;;P6d7h7R29Y8
4447;Cloak of Night;2;28;23;;;;;A6R21
4695;Burnished Cloak;2;18;13;;;;;T3R16
4706;Lambent Scale Cloak;2;24;19;;;;;S4P2R19
4771;Harvest Cloak;2;17;12;;;;;P2R15!83
5111;Rathorian's Cape;2;17;12;;;;;T3R15
5193;Cape of the Brotherhood;3;24;19;;;p;;A5T3R21
5257;Dark Hooded Cape;3;39;34;;;;;S4A10R28
5387;Enchanted Moonstalker Cloak;2;20;;;;pu;;T3R17!94
5444;Miner's Cape;3;22;17;;;p;;T5a4R20!97!98
5542;Pearl-clasped Cloak;2;19;14;;;;;I3d2h2R16
5965;Guardian Cloak;2;37;32;;;;;I5d6h6R24
6314;Wolfmaster Cape;3;27;22;;;p;;T3a10R22!32
6340;Fenrus' Hide;3;27;22;;;p;;A4T6R22
6449;Glowing Lizardscale Cloak;3;23;18;;;p;;A6R20J2
6466;Deviate Scale Cloak;2;18;13;;;;;A2T2R16
6629;Sporid Cape;3;22;17;;;p;;T6R20!111
6632;Feyscale Cloak;3;21;16;;;p;;T5d3h3R19
6832;Cloak of Blight;3;42;;;;p;;P13R30
6901;Glowing Thresher Cape;3;29;24;;;p;;P8d3h7R23
7053;Azure Silk Cloak;2;35;30;;;;;P3O10R23
7377;Frost Leather Cloak;2;36;31;;;;;O11R24
8216;Big Voodoo Cloak;2;48;43;;;;;I9d5h5R31
9397;Energy Cloak;3;39;34;;;;;P10R28!172
9512;Blackmetal Cape;3;46;41;;;;;A12T5R33
10518;Parachute Cloak;2;45;;;;;;A8R30!173;Engineering (225)
10776;Silky Spider Cape;3;42;37;;;p;;T10R30!231
10843;Featherskin Cape;3;54;49;;;p;;T4P15d3h9R39
11311;Emberscale Cape;3;47;42;;;p;;T14R34X4
11623;Spritecaster Cape;3;52;47;;;p;;T5I6P6d14h14R37
11626;Blackveil Cape;3;53;48;;;p;;S6A14P4R38
11677;Graverot Cape;3;55;50;;;p;;T15P5R79
11812;Cape of the Fire Salamander;3;58;53;;;p;;T9P6g0.5R41X12
11930;The Emperor's New Cape;3;60;55;;;p;;A8T16R43
12066;Shaleskin Cape;2;58;;;;p;;A6T11R38
12254;Well Oiled Cloak;2;44;39;;;;;T10R29
12465;Nightfall Drape;3;53;48;;;p;;T14d9h9R38
12551;Stoneshield Cloak;3;56;51;;;;;T6R190
12552;Blisterbane Wrap;3;55;50;;;;;A15T3R39G6
12608;Butcher's Apron;3;58;53;;;p;;T7P15d3h9R41
12905;Wildfire Cape;3;61;56;;;p;;R43X20
12967;Bloodmoon Cloak;3;63;58;;;p;;T17D3R45Z5
12968;Frostweaver Cape;3;63;58;;;p;;I13O13R45Y10
12979;Firebane Cloak;3;21;16;;;;;T5R19X5
13005;Amy's Blanket;3;28;23;;;;;T3P7R23
13007;Mageflame Cloak;3;58;53;;;;;F21R41X10
13108;Tigerstrike Mantle;3;34;29;;;;;A8T7R25
13109;Blackflame Cape;3;49;44;;;;;A12R35X5G5
13121;Wing of the Whelpling;3;38;33;;;;;A4T10R28
13122;Dark Phantom Cape;3;55;50;;;;;A15P6R39
13203;Armswake Cloak;3;60;55;;;p;;T15a16R43
13340;Cape of the Black Baron;3;63;58;;;p;;A15a20R45
13376;Royal Tribunal Cloak;3;59;54;;;p;;T5I16d5h5R42
13397;Stoneskin Gargoyle Cape;3;62;57;;;p;;S7A8T14R94
14134;Cloak of Fire;3;55;50;;;;;F14R39X6!366
14149;Subterranean Cape;3;18;13;;;p;;S3p5R17
14656;Scorpashi Cape;2;44;39;;;;;S2A5T7R29
14781;Khan's Cloak;2;44;39;;;;;S4T8P1R29
15138;Onyxia Scale Cloak;3;60;55;;;;;T7R43X16!379
15421;Shroud of the Exile;3;63;;;;p;;T7I10P7d12h12R45
16315;Sergeant Major's Cape;3;30;25;;;pun;;S4A4T4I4P4R24
16336;Sergeant Major's Cape;3;45;40;;;pun;;S6A6T6I6P6R32
16337;Sergeant Major's Cape;3;60;55;;;pun;;S8A8T8I8P8R43
16341;Sergeant's Cloak;3;50;45;;;pu;;T14R96
16342;Sergeant's Cape;3;63;58;;;pu;;T17R115
16658;Wildhunter Cloak;2;32;;;;p;;T2a10R22!32
17061;Juno's Shadow;3;58;53;;;;;T8I5R41G15
17078;Sapphiron Drape;4;68;60;;;p;;T9I11d18h18K0.5R52Y6Z6
17739;Grovekeeper's Drape;3;52;47;;;p;;T12R37J10!419
18204;Eskhandar's Pelt;4;65;60;;;p;261;T10a16H1K1R50!438
18328;Shadewood Cloak;3;59;54;;;p;;S13T8R42J8
18350;Amplifying Cloak;3;61;56;;;p;;P14d15h15R43
18389;Cloak of the Cosmos;3;62;57;;;p;;T7I14d7h20R44
18413;Cloak of Warding;3;62;57;;;;;D5R214
18427;Sergeant's Cloak;3;35;30;;;pu;;T9R66
18440;Sergeant's Cape;3;35;30;;;pu;;T9R66
18441;Sergeant's Cape;3;50;45;;;pu;;T14R96
18461;Sergeant's Cloak;3;63;58;;;pu;;T17R115
18495;Redoubt Cloak;3;63;58;;;p;;T15D7R45
18496;Heliotrope Cloak;3;60;55;;;p;;I10K1R43
18509;Chromatic Cloak;4;62;57;;;;;T10K1R48X12G12
18510;Hide of the Wild;4;62;57;;;;;T8I10d14h42R48
18511;Shifting Cloak;4;62;57;;;;;A17T8g1R48
18689;Phantasmal Cloak;3;62;57;;;p;;S12T11R114
18734;Pale Moon Cloak;3;62;57;;;p;;S9T12H0.3R44G10
18743;Gracious Cape;3;59;54;;;;;I7d3h7m6R42
19083;Frostwolf Legionnaire's Cloak;3;60;55;;;p;;T11a24R43Y5;Frostwolf Clan - Honored
19084;Stormpike Soldier's Cloak;3;60;55;;;p;;T11a24R43Y5;Stormpike Guard - Honored
19085;Frostwolf Advisor's Cloak;3;60;55;;;p;;T11d14h14R43Y5;Frostwolf Clan - Honored
19086;Stormpike Sage's Cloak;3;60;55;;;p;;T11d14h14R43Y5;Stormpike Guard - Honored
19121;Deep Woodlands Cloak;3;51;;;;p;;T6I9d12h12R37
19526;Battle Healer's Cloak;3;63;58;;;pu;;T11P8d9h26R45;Warsong Outriders - Honored
19527;Battle Healer's Cloak;3;53;48;;;pu;;T9P6d7h22R38;Warsong Outriders - Honored
19528;Battle Healer's Cloak;3;43;38;;;pu;;T8P5d6h18R31;Warsong Outriders - Honored
19529;Battle Healer's Cloak;3;33;28;;;pu;;T6P4d4h13R25;Warsong Outriders - Honored
19530;Caretaker's Cape;3;63;58;;;pu;;T11P8d9h26R45;Silverwing Sentinels - Honored
19531;Caretaker's Cape;3;53;48;;;pu;;T9P6d7h22R38;Silverwing Sentinels - Honored
19532;Caretaker's Cape;3;43;38;;;pu;;T8P5d6h18R31;Silverwing Sentinels - Honored
19533;Caretaker's Cape;3;33;28;;;pu;;T6P4d4h13R25;Silverwing Sentinels - Honored
19982;Duskbat Drape;3;52;;;;p;;A14R37!71
20068;Deathguard's Cloak;4;65;60;;;p;;A5T11a34R50;The Defilers - Exalted, The Defilers - Exalted
20073;Cloak of the Honor Guard;4;65;60;;;p;;A5T11a34R50;The League of Arathor - Exalted, The League of Arathor - Exalted
20218;Faded Hakkari Cloak;3;59;;;;p;;T5I8m6R42
20219;Tattered Hakkari Cape;3;59;;;;p;;S11T10p12R42
20427;Battle Healer's Cloak;3;23;18;;;pu;;T4P2d3h9R20;Warsong Outriders - Honored
20428;Caretaker's Cape;3;23;18;;;pu;;T4P2d3h9R20;Silverwing Sentinels - Honored
21187;Earthweave Cloak;3;62;;;;p;;A15H1R44
21394;Drape of Unyielding Strength;4;67;60;;1;p;495;S15A9T9H1R52
21397;Cape of Eternal Justice;4;67;60;;2;p;506;S11T13I12m5R52
21400;Cloak of the Gathering Storm;4;67;60;;40;p;502;S11T10I13d14h14R52
21403;Cloak of the Unseen Path;4;67;60;;4;p;510;A17T13H1R52
21406;Cloak of Veiled Shadows;4;67;60;;8;p;498;A18T11H1R52
21409;Cloak of Unending Life;4;67;60;;400;p;494;S12A8T10I10P7d11h11R52
21412;Shroud of Infinite Wisdom;4;67;60;;10;p;508;T12I14P11d8h24R52
21415;Drape of Vaulted Secrets;4;67;60;;80;p;504;T14I9P6d18h18R52
21418;Shroud of Unspoken Names;4;67;60;;100;p;500;T16I9d18h18R52
21583;Cloak of Clarity;4;88;60;;;p;;T6I12P7h40m8R66
21710;Cloak of the Fallen God;4;88;60;;;p;;S11A26T15R66
22230;Frightmaw Hide;3;52;;;;pn;;S15R77
22269;Shadow Prowler's Cloak;3;63;58;;;p;;A16T9R45
22330;Shroud of Arcane Mastery;3;61;56;;;p;;T10I10i4R43
22337;Shroud of Domination;3;63;58;;;p;;S17T8R45
22658;Glacial Cloak;4;80;60;;;;;T18R61Y24
22660;Gaea's Embrace;3;70;60;;;;;T6R49J20
271097;Spiritwraith Drape;3;18;13;;;p;;A3P4R17
271716;Explorer's League Dustcover;3;33;;;;p;;A5I5P5R25
271719;Furs of the Earthen Ring;3;33;;;;p;;S5I5P5R25
271720;Crocolisk Skin Gaiter;3;30;25;;;pu;;S5A4T5R24
271810;Corpsefeeder's Shedding;3;43;1;;;p;;S4A4T11R31
271907;Expeditionary's Cape;3;63;58;;;p;;T8I16P6R45;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271921;Expeditionary's Cape;3;53;48;;;p;;T7I14P5R38;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271922;Expeditionary's Cape;3;43;38;;;p;;T6I11P4R31;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
271923;Expeditionary's Cape;3;33;28;;;p;;T4I8P3R25;Theramore Expeditionary Force - Honored, Theramore Expeditionary Force - Honored
272063;Darkspear Raider's Cloak;3;63;58;;;p;;T8I16P6R45;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272076;Darkspear Raider's Cloak;3;53;48;;;p;;T7I14P5R38;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272077;Darkspear Raider's Cloak;3;43;38;;;p;;T6I11P4R31;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272078;Darkspear Raider's Cloak;3;33;28;;;p;;T4I8P3R25;Darkspear Raiders - Honored, Darkspear Raiders - Honored
272411;Arcanoweave Cloak;3;65;60;;;p;;I8d16h16H1R46
272413;Drape of Recovery;3;65;60;;;p;;T8d10h31m4R46
272414;Howler's Furs;3;65;60;;;p;;T8a28H1R46
272415;Stalwart Cloak;3;65;60;;;p;;T14H1R126
272451;Sergeant's Cloak;3;50;45;;;pu;;T14R96
272578;Premier Sergeant's Cloak;3;60;55;;;p;;S8A8T8I8P8R43;Sergeant (Rank 3)
272589;Premier Sergeant's Cape;3;60;55;;;p;;T16R110;Sergeant (Rank 3)
272698;Premier Sergeant's Cloak;3;60;55;;;p;;S8A8T8I8P8R43;Sergeant (Rank 3)
272699;Premier Sergeant's Cape;3;60;55;;;p;;T16R110;Sergeant (Rank 3)
273005;Satyrskin Cloak;3;18;13;;;p;;T3R17X3
273045;Drape of Shifting Energy;3;32;27;;;p;;P7a12R24
273084;Cloak of Hermitic Bliss;3;22;17;;;p;;R20!702!703
273825;Red Wool Cloak;3;31;26;;;p;;d3h9m3R24
274149;Thornweaver Drape;3;30;25;;;p;;P6d7h7R24
274612;Waterlogged Burial Shroud;3;40;35;;;p;;T7a12K0.5R29
274613;Priestess Cloak;3;40;35;;;p;;I9d4h11m4R29
274645;Desert Ziggurat Drape;3;48;43;;;p;;T9R34X7J7
275711;Chimaera Wing Cape;3;61;;;;p;;T10d8h22R43J10
275833;Bristlecone Cloak;2;57;;;;p;;T10R37!755
276072;Soulwoven Drape;3;61;56;;;p;;T8P12d7h20R43
276737;Cloak of the Tidemistress;3;52;47;;;p;;T13H0.5R97
277205;Cloak of the Divine Storm;3;35;;;;p;;S5T5L8R26
278215;Drape of the Black Thorn;4;65;60;;;p;;T14a28K1R50
278259;Phantom Commander Cloak;4;68;60;;;p;;A23a10R52!802
278270;Decayer's Drape;4;65;60;;;p;;T8d16h16H1i5R50
278317;Shroud of Vitality;4;68;60;;;p;;T8I7P15d12h37R52
278412;Cloak of the Unerring;4;70;60;;;p;;S16A7T12H1R54
278446;Cloak of the Verdant Conclave;4;70;60;;;p;;S10T10e1.6D7R54
278514;Shroud of Bygone Thrones;4;65;60;;;p;;S11A11T12I11R50
278539;Astral Veil;4;68;60;;;p;;T10I10d19h19H1.1R52
278550;Regent's Veil;4;68;60;;;p;;S7T21H1D4R52
278917;Drape of the Black March;4;72;60;;;p;;T8I6d9h26K1.5R55
278962;Omenfur Pelt;4;65;60;;;p;;A18T10H1.3R50
279269;Fel Cape;4;65;60;;;;;T16W15K1R50
279270;Cloak of Earth and Sky;4;65;60;;440;;;T16P14F15C15N15R50
279835;Vine Pruner's Cloak;2;36;;;;p;;T6d5h5R24!875
279891;Guidance of Ursoc;2;57;;;;p;;S10T4R37!882
279892;Wisdom of Ursol;2;57;;;;p;;I10d5h14R37!883
279899;Catacomb Cloak;2;17;;;;p;;T2a3R15!885
280045;Regal Direhorn Drape;3;63;58;;;p;;T11a18d12h12R45
280062;Cloak of the Fleshborer;3;60;55;;;p;;S6A6T6I6P6R43
280205;Cloak of Wild Majesty;4;72;60;;;p;;T11I11P6d11h33q1R55
281319;Golem War Cloak;3;32;;;;p;;S6R96
282658;Dragonmaw Battle Shroud;2;32;27;;;;;S7P1R22
284100;Horseman's Unyielding Shroud;3;62;57;;;p;2130;T13a27R44
284187;Crazed Firecaller's Cloak;2;21;16;;;;;I3F4R17
284262;Howling Hide;2;57;52;;;;;S12R37!920
284383;Faerie Dragon's Skin;3;32;27;;;p;;T5P5N8R24
284866;Windserpent Scaled Cloak;2;51;46;;;;;A10H0.5R33
285329;Raptor Hide Cloak;3;21;16;;;p;2132;T4P3R19
286994;Tattered Kirin Tor Cloak;3;33;28;;;;;I8H0.5R25
287044;Predator's Shroud;3;60;55;;;;;A9T14a11R43
288921;Cloak of the Shrouded Mists;4;30;;;;n;;A10T5R26X3J3
288922;Dragon's Blood Cape;4;30;;;;n;;S4T10R53X2Z2G2
288925;Fireproof Cloak;4;30;;;;n;;T5I4P4R26X8
]==],
[16] = [==[
647;Destiny;4;57;52;28;;;;S10x53.89s3.6!1
753;Dragonmaw Shortsword;2;28;23;17;;;;T4x14.55s2.2
754;Shortsword of Vengeance;3;47;42;17;;;;x31.67s2.4!3
756;Tunnel Pick;2;29;24;21;;;;A7T7x19.84s3.1
776;Vendetta;3;31;26;115;;u;;A7x19.23s1.3
791;Gnarled Ash Staff;3;31;26;210;;;;T6P15x25.63s3.2
809;Bloodrazor;4;50;45;m7;;;;a20x37.04s2.7!4
810;Hammer of the Northern Wind;4;54;49;m4;;;;x39.52s2.1!5
811;Axe of the Deep Woods;4;57;52;m0;;;;x41.48s2.7!6
812;Glowing Brightwood Staff;4;54;49;210;;;;T15I29P9d50h150x38.06s3.1J15
868;Ardent Custodian;4;43;38;m4;;;;D5R100x32.86s2.1
869;Dazzling Longsword;4;41;36;m7;;;;x31.54s2.6!9
870;Fiery War Axe;4;40;35;21;;;;S15x40.42s3.6!10
871;Flurry Axe;4;47;42;10;;;;x35.33s1.5!11
872;Rockslicer;3;23;18;21;;pu;;S7x19.7s3.3J7!12
873;Staff of Jordan;4;40;35;210;;;;I20P10d60h60H1.5x29.86s3.7
880;Staff of Horrors;2;23;18;210;;;;x15.15s3.4!13
885;Black Metal Axe;2;24;19;m0;;;;S2T2x12.38s2.1
890;Twisted Chanter's Staff;3;24;19;210;;;;T6I10x20.44s3.4
899;Venom Web Fang;2;19;14;115;;;;x9.67s1.5!14
934;Stalvan's Reaper;3;37;32;10;;;;x24.83s2.9!15
935;Night Watch Shortsword;3;20;15;17;;;;T4x13.46s2.6
936;Midnight Mace;3;38;33;14;;;;x25.8s2.5G10
937;Black Duskwood Staff;3;38;33;210;;;;x33.57s2.8!16
943;Warden Staff;4;48;43;210;;;;T11D10R260x46.46s2.4
944;Elemental Mage Staff;4;61;56;210;;;;I26F100O100i8x42.66s3.2X10Y10
1155;Rod of the Sleepwalker;3;29;24;210;;p;;P11d32h32x17.68s2.8!20
1214;Gnoll Punisher;2;19;14;m4;;;;S2x9.58s2.4
1219;Redridge Machete;2;16;11;m7;;;;T2x8.26s2.3
1263;Brain Hacker;4;60;55;21;;;;T16K1x56.57s3.5!25
1264;Headbasher;3;29;;25;;p;;S9T5I10x23.7s2.3
1265;Scorpion Sting;3;39;34;17;;;;x26.46s2.4!26
1292;Butcher's Cleaver;3;25;20;10;;p;;S5A2x16.18s1.7
1318;Night Reaver;3;23;18;21;;;;x19.7s3.3!28
1387;Ghoulfang;2;21;16;28;;;;x13.75s3.6!29
1391;Riverpaw Mystic Staff;2;18;13;210;;;;I2P4x11.83s3
1405;Foamspittle Staff;2;17;12;210;;;;P5x11.41s3.2
1406;Pearl-encrusted Spear;2;21;20;26;;;;A6T3x13.75s3.2
1440;Gnoll Skull Basher;2;19;14;m4;;;;S2T2x9.63s2.7
1454;Axe of the Enforcer;3;29;24;10;;;;S5T4x18.27s2.6
1465;Tigerbane;2;38;33;115;;;;a10x20.53s1.9!32
1469;Scimitar of Atun;2;21;16;m7;;;;A3x10.58s2.6
1473;Riverside Staff;2;19;14;210;;;;P6x12.58s3.1
1481;Grimclaw;3;27;22;10;;;;x17.25s2!33
1482;Shadowfang;3;24;19;m7;;;;x15.56s2.7!33
1483;Face Smasher;3;21;16;14;;;;S3T3x14.04s2.6
1484;Witching Stave;3;22;17;210;;;;T6I5W27x14.03s3.6G8
1493;Heavy Marauder Scimitar;3;27;22;m7;;;;S4T3x17.08s2.4
1522;Headhunting Spear;2;36;31;26;;;;A11P6x24.69s3.2
1523;Huge Stone Club;2;36;31;25;;;;T14x24.72s3.6
1602;Sickle Axe;3;39;34;10;;;;S6A5T3x26.54s2.6
1604;Chromatic Sword;3;47;42;28;;;;x41.11s3.6X10Y10Z10G10J10
1607;Soulkeeper;3;54;49;210;;;;I11P26x46.58s3.8
1720;Tanglewood Staff;3;46;41;210;;;;S9P18N14x40.29s3.4
1721;Viking Warhammer;3;54;49;m4;;;;S5T11x35.83s2.4
1722;Thornstone Sledgehammer;3;42;37;25;;;;S20x37.19s3.2J10
1726;Poison-tipped Bone Spear;3;36;31;26;;;;x31.3s2.3!37
1727;Sword of Decay;3;28;23;m7;;;;x17.59s2.7!38
1728;Teebu's Blazing Longsword;4;65;60;m7;;u;;x47.24s2.9!39
1913;Studded Blackjack;2;12;7;m4;;;;S1x6.59s2.2
1917;Jeweled Dagger;2;12;7;115;;;;T1x6.56s1.6
1927;Deadmines Cleaver;2;15;10;m0;;;;P1x7.88s2.6
1933;Staff of Conjuring;2;15;10;210;;;;d8h8x7.5s3!40
1935;Assassin's Blade;3;24;19;115;;;;S3A4x15.53s1.9
1936;Goblin Screwdriver;3;18;13;115;;;;A4x12.14s1.4
1937;Buzz Saw;3;23;18;17;;p;;A3T3x15.22s2.3
1951;Blackwater Cutlass;3;19;14;17;;;;A4x12.89s1.9
1958;Petrified Shinbone;2;17;12;m4;;;;T2x8.75s2
1959;Cold Iron Pick;2;17;12;21;;;;T2P4x11.33s3
1975;Pysan's Old Greatsword;3;28;23;28;;;;S5d10h29x22.88s3.3
1976;Slaghammer;3;29;24;25;;;;S11T10x23.75s2.8
1982;Nightblade;4;44;39;28;;;;x43.43s3.5!42
1986;Gutrender;2;41;36;28;;;;x30s2.6!43
2000;Archeus;2;35;;28;;p;;x23.94s3.3!44
2011;Twisted Sabre;3;26;21;m7;;;;T2P5x16.67s1.8
2042;Staff of Westfall;3;24;;210;;p;;I5P6d16h48x15.17s3!45
2046;Bluegill Kukri;2;24;19;m7;;;;S3x12.32s2.8
2163;Shadowblade;4;53;48;115;;u;;A5H1x38.89s1.8!16
2164;Gut Ripper;4;45;40;115;;;;x33.89s1.8!47
2194;Diamond Hammer;3;25;20;14;;u;;S3T4x16.2s2.5
2205;Duskbringer;3;25;20;28;;;;x21.03s3.4!48
2226;Ogremage Staff;2;27;22;210;;;;S11x18.24s3.4
2236;Blackfang;3;25;20;115;;u;;P2x16.33s1.5G5
2243;Hand of Edward the Odd;4;62;57;14;;u;;I13P10d90h90x29.69s1.6!49
2244;Krol Blade;4;56;51;m7;;;;S7T5K1x40.89s2.8
2254;Icepane Warhammer;2;12;7;25;;;;S2x8.48s3.3
2256;Skeletal Club;3;24;19;m4;;;;x15.58s2.6!50
2263;Phytoblade;2;25;;m7;;p;;x12.86s2.8!51;Herbalism (100)
2265;Stonesplinter Axe;2;13;8;m0;;;;S1x6.82s2.2
2266;Stonesplinter Dagger;2;13;8;115;;;;A1x7s1.5
2271;Staff of the Blessed Seer;3;25;20;210;;;;T9P10d28h28x15.67s3
2280;Kam's Walking Stick;3;29;24;210;;p;;A10I3d32h32x17.68s2.8!52
2281;Rodentia Flint Axe;2;11;6;m0;;;;P1x6s2
2291;Kang the Decapitator;4;49;44;21;;;;x47.36s3.6!53
2299;Burning War Axe;3;33;28;21;;;;x27.73s3.3!54
2549;Staff of the Shade;3;27;22;210;;;;T15W37x16.54s2.6
2567;Evocator's Blade;3;25;20;m15;;;;I2P5d28h28x10.94s1.6
2801;Blade of Hanna;4;64;59;28;;;;x60.25s2!55
2807;Guillotine Axe;3;23;18;m0;;;;S3A3x15s2.7
2815;Curve-bladed Ripper;3;45;40;m0;;;;S8T5x30.26s1.9
2816;Death Speaker Scepter;3;33;28;m4;;p;;h68W28p12x14.29s2.8
2821;Mo'grosh Masher;2;18;13;m4;;;;S2x9.2s2.5
2822;Mo'grosh Toothpick;2;18;13;28;;;;T5x11.79s2.8
2823;Mo'grosh Can Opener;2;19;14;21;;;;S6x12.5s3.2
2877;Combatant Claymore;3;33;28;28;;;;T10P15x27.76s2.9
2878;Bearded Boneaxe;3;30;25;m0;;;;S4A4x18.95s1.9
2912;Claw of the Shadowmancer;3;32;27;115;;u;;I2x20.53s1.9!60
2915;Taran Icebreaker;4;52;47;25;;;;T14x49.74s3.8!61!62
2941;Prison Shank;3;28;23;115;;p;;A6T2x17.78s1.8
2942;Iron Knuckles;3;28;23;113;;p;;x17.65s1.7!63
3188;Coral Claymore;2;17;12;28;;;;S3T3x11.29s3.1
3191;Arced War Axe;3;26;21;21;;p;;S9T9x21.67s3.3
3194;Black Malice;3;21;16;25;;;;x18.33s3.3G2!65
3203;Dense Triangle Mace;3;28;23;25;;;;S10T10x22.92s2.4
3223;Frostmane Scepter;2;13;8;m4;;;;T1x6.82s2.2
3336;Flesh Piercer;2;29;24;115;;;;x15.25s2!66
3413;Doomspike;3;27;22;115;;;;S3T3x17.33s1.5
3414;Crested Scepter;3;29;24;m4;;;;T6I2d32h32x12.12s2.6
3415;Staff of the Friar;3;26;21;210;;;;T4I3P12d17h52x15.96s2.6
3417;Onyx Claymore;3;28;23;28;;;;S10T5P6x23.04s2.8
3487;Heavy Copper Broadsword;2;19;14;28;;;;T6x12.58s3.3
3488;Copper Battle Axe;2;13;8;21;;;;T3x9s3.5
3489;Thick War Axe;2;17;12;10;;;;S1T1x8.6s2.5
3492;Mighty Iron Hammer;2;30;25;14;;;;S5x15.54s2.8
3822;Runic Darkblade;2;32;;28;;p;;x21.67s3.3!60
3851;Solid Iron Maul;2;31;26;25;;;;T12d24h24x15.57s3.5
3853;Moonsteel Broadsword;2;36;31;28;;;;S4d12h12x24.71s3.5
3854;Frost Tiger Blade;2;40;35;28;;;;K1x28.82s3.4!5
3855;Massive Iron Axe;2;37;32;21;;;;S11T7x25.57s3.5
4090;Mug O' Hurt;3;46;41;14;;;;x31.18s1.7!72
4091;Widowmaker;3;47;42;115;;u;;S7A8x31.58s1.9
4126;Guerrilla Cleaver;2;34;;m0;;p;;A3T4x17.68s2.8
4302;Small Green Dagger;2;12;7;115;;;;T1d4h4x4s1.5
4303;Cranial Thumper;2;14;9;m4;;;;S1x7.32s2.8
4445;Flesh Carver;2;25;20;m0;;;;A3T3x12.83s2.3
4446;Blackvenom Blade;3;28;23;115;;;;A1x17.78s1.8!80
4449;Naraxis' Fang;2;29;24;115;;;;x15.31s1.6!81
4454;Talon of Vultros;3;28;23;115;;u;;A6P3x17.5s2
4548;Servomechanic Sledgehammer;2;41;;25;;p;;e1x30.23s2.2!61;Engineering (100)
4765;Enamelled Broadsword;2;14;9;m7;;;;S1x7.29s2.4
4766;Feral Blade;2;13;8;m7;;;;A1x6.92s2.6
4777;Ironwood Maul;2;18;13;25;;;;T5x11.79s2.8
4778;Heavy Spiked Mace;2;19;14;25;;;;S6x12.5s3.4
4817;Blessed Claymore;2;22;17;28;;;;T7x14.6s2.5
4824;Blurred Axe;2;27;22;m0;;;;A4x13.82s1.7
4825;Callous Axe;2;29;24;10;;;;a8x15s2.8
4826;Marauder Axe;2;26;21;m0;;;;T4x13.25s2
5182;Shiver Blade;2;22;17;28;;;;x14.41s3.4!87
5191;Cruel Barb;3;24;19;17;;p;;a12x15.54s2.8
5192;Thief's Blade;3;22;17;17;;pu;;A4x14.41s1.7!88
5194;Taskmaster Axe;3;23;18;21;;p;;T8P8d15h45x14.63s2.7
5196;Smite's Reaver;3;21;17;10;;p;;S3P3x13.95s1.9
5197;Cookie's Tenderizer;3;21;16;14;;p;;P4x13.93s2.8!89
5200;Impaling Harpoon;3;22;17;26;;p;;A9I5x18.96s2.4
5201;Emberstone Staff;3;22;17;210;;p;;T8d24h24x14.17s3X8
5267;Scarlet Kris;3;63;58;115;;u;;A10T10x41.33s1.5
5423;Boahn's Fang;3;22;17;21;;;;S10P4x19s2.5
5426;Serpent's Kiss;3;21;16;10;;;;x14s2.5!95
5613;Staff of the Purifier;2;23;;210;;p;;P8d16h16x11.22s3.7!99
5616;Gutwrencher;3;47;42;115;;u;;x31.56s1.6!100
5744;Pale Skinner;2;14;9;m7;;;;T1x7.27s2.2
5752;Wyvern Tailspike;2;27;22;115;;;;x13.89s1.8!81
5756;Sliverblade;3;37;32;115;;;;x25s1.4!101
5815;Glacial Stone;2;31;;25;;p;;x20.97s3.6!102
6194;Barreling Reaper;2;32;;m0;;p;;T5x16.58s1.9
6205;Burrowing Shovel;2;17;12;25;;;;S5x11.33s3
6220;Meteor Shard;3;28;23;115;;pu;;x17.78s1.8X3!103
6318;Odo's Ley Staff;3;26;21;210;;p;;T5P12d17h52x16.03s2.9
6323;Baron's Scepter;3;26;21;m4;;p;;S2T3x16.67s2.4!106
6327;The Pacifier;3;41;36;25;;;;S20T8x36.63s4
6331;Howling Blade;3;38;33;115;;u;;A4x25.83s1.8!107
6448;Tail Spike;3;21;16;115;;p;;S3A3x13.89s1.8
6472;Stinging Viper;3;24;19;14;;p;;x15.54s2.8!109
6504;Wingblade;3;24;;m7;;p;;A5T2x15.68s2.2
6505;Crescent Staff;3;24;;210;;p;;A7T7I7d26h26x15.17s2.9
6622;Sword of Zeal;3;63;58;m7;;;;x41.43s2.8!110
6631;Living Root;3;23;18;210;;p;;T2P5d15h45x14.66s2.9J9
6633;Butcher's Slicer;3;23;18;17;;p;;T3a6x15s2.9
6641;Haunting Blade;3;27;22;28;;p;;d11h33x22.37s3.8
6660;Julie's Dagger;3;55;50;115;;;;x36.54s1.3!112
6679;Armor Piercer;2;29;24;26;;p;;A11x19.81s2.6
6687;Corpsemaker;3;34;29;21;;p;;S15T8x28.95s3.8
6689;Wind Spirit Staff;3;34;29;210;;p;;T6P16d23h71x21.36s3.3
6691;Swinetusk Shank;3;35;30;m15;;p;;T6P4d40h40x15.33s1.5
6692;Pronged Reaver;3;35;30;10;;pu;;S5P5x22.92s2.4
6738;Bleeding Crescent;2;35;;m0;;p;;x18.13s2.4!116
6802;Sword of Omen;3;44;;17;;p;;S9A3T4x29.74s1.9
6829;Sword of Serenity;3;44;;17;;p;;T9P4x30s2.2
6830;Bonebiter;3;44;;21;;p;;S20T10x38.82s3.4
6831;Black Menace;3;44;;115;;p;;x29.67s1.5!117
6904;Bite of Serra'kis;3;28;23;115;;p;;x17.69s1.3J2!119
6905;Reef Axe;3;27;22;21;;p;;S8d8h24x22.42s3.3
6909;Strike of the Hydra;3;31;26;28;;p;;x25.61s3.3!121
6953;Verigan's Fist;3;31;;25;2;p;;T5I6P10x25.63s3.2!122
6975;Whirlwind Axe;3;40;;21;1;p;;S16T15x35.56s3.6
6976;Whirlwind Warhammer;3;40;;25;1;p;;S16T15x35.74s3.4
6977;Whirlwind Sword;3;40;;28;1;p;;S16T15x35.52s2.9
7230;Smite's Mighty Hammer;3;23;18;25;;p;;S11A4x19.71s3.5
7682;Torturing Poker;3;34;29;115;;pu;;x19.63s1.7!136
7687;Ironspine's Fist;3;35;30;14;;p;;S7x22.92s2.4
7689;Morbid Dawn;3;35;30;28;;p;;S10T15x30.17s2.9
7710;Loksey's Training Stick;3;36;31;210;;p;;a28x31.29s3.1!137
7713;Illusionary Rod;3;39;34;210;;p;;T10I6P7d44h44K1x25.74s3.4
7714;Hypnotic Blade;3;39;34;m15;;p;;I8P3d44h44x17.5s1.4
7717;Ravager;3;42;37;21;;p;;x37.29s3.5!138
7721;Hand of Righteousness;3;44;39;m4;;p;;T7P8d31h94x19.81s2.7
7723;Mograine's Might;3;44;39;25;;p;;S8T14I16x38.82s3.4
7730;Cobalt Crusher;3;34;29;25;;;;x28.91s3.2!141
7736;Fight Club;3;39;34;14;;;;S5T4x26.59s2.2!144
7752;Dreamslayer;3;33;28;m4;;;;S7P3x21.43s2.1
7753;Bloodspiller;3;32;27;21;;;;x26.67s2.7!146
7757;Windweaver Staff;3;37;32;210;;;;T17C51i3x24.19s3.1
7758;Ruthless Shiv;3;39;34;26;;;;T8a38x34.81s2.7
7761;Steelclaw Reaver;3;38;33;m0;;;;A3T8x25.83s1.8
7786;Headsplitter;3;30;25;10;;;;S3T5x18.91s2.3
7941;Heavy Mithril Axe;2;42;37;10;;;;T7x24.07s2.7
7942;Blue Glittering Axe;2;44;39;10;;;;A8x25.83s2.4
7943;Wicked Mithril Blade;2;45;40;17;;;;S6A4x26.6s2.5
7944;Dazzling Mithril Rapier;2;48;43;17;;;;A8x28.53s1.7
7945;Big Black Mace;2;46;41;14;;;;S8x27.31s2.6
7946;Runed Mithril Hammer;2;49;44;14;;;;T7D4x29.06s1.6
7954;The Shatterer;3;47;42;14;;;;x31.67s2.4!149
7955;Copper Claymore;2;11;6;28;;;;S1T1x7.73s3.3
7959;Blight;3;50;45;26;;;;x43.38s3.7!150
7960;Truesilver Champion;3;52;47;28;;;;x45s3.4!151
7961;Phantom Blade;3;49;44;17;;;;x32.5s1.6!152
8006;The Ziggler;3;39;34;115;;;;x26.47s1.7!153
8190;Hanzo Sword;3;55;50;17;;;;x36.33s1.5!155
8223;Blade of the Basilisk;3;39;34;17;;u;;x26.58s1.9!157
8224;Silithid Ripper;2;38;33;m7;;;;x20.65s2.3!116
8225;Tainted Pierce;3;36;31;17;;u;;x24.21s1.9!158
8226;The Butcher;3;31;26;m7;;;;A5T4x19.64s2.8
8708;Hammer of Expertise;4;50;40;m4;;pu;;x36.9s2.1!163
9359;Southsea Lamp;3;45;40;14;;;;A9T4x30.43s2.3
9372;Sul'thraze the Lasher;4;55;50;28;;pu;;x52.12s2.6!164
9378;Shovelphlange's Mining Axe;3;40;35;10;;u;;S7a11x27.32s2.8
9379;Sang'thraze the Deflector;3;50;45;17;;pu;;x33.24s1.7!166
9380;Jang'thraze the Protector;3;50;45;17;;pun;;x33.42s1.9!167!168
9383;Obsidian Cleaver;3;40;35;21;;;;S6A5T19x35.61s3.3
9384;Stonevault Shiv;3;36;31;115;;u;;A7T3x24s1.5
9385;Archaic Defender;3;36;31;28;;;;D10R100x31.29s3.1
9386;Excavator's Brand;3;36;31;14;;u;;x24.04s2.6!169
9391;The Shoveler;3;37;32;25;1;;;T15a20x32.5s3.4!170
9392;Annealed Blade;3;40;35;17;;;;S6T6x27.22s1.8
9401;Nordic Longshank;3;43;38;17;;p;;A8T5x29.32s2.2
9408;Ironshod Bludgeon;3;42;37;210;;p;;S8T20x37.2s2.5
9413;The Rockpounder;3;49;44;25;;p;;S5K2x42.7s3.7
9416;Grimlok's Charge;3;47;42;26;;p;;S10A15T15x40.93s2.7
9418;Stoneslayer;3;49;44;28;;p;;x42.69s3.9!176
9419;Galgann's Firehammer;3;47;42;m4;;p;;d54h54x20.91s2.2!177
9423;The Jackhammer;3;45;40;25;;;;x39.6s2.5!178!179
9424;Ginn-su Sword;3;41;36;17;;;;S4A8x27.94s1.7
9425;Pendulum of Doom;3;44;39;21;;p;;x38.88s4!180!181
9427;Stonevault Bonebreaker;3;42;37;14;;;;S8A4x28.7s2.7
9446;Electrocutioner Leg;3;34;29;m7;;p;;x22.06s1.7!182
9449;Manual Crowd Pummeler;3;34;29;25;;pu;;S16A5x29s2!183
9452;Hydrocane;3;32;27;210;;p;;d36h36x19.82s2.8Y15!184
9453;Toxic Revenger;3;32;27;115;;pu;;x20.53s1.9!185
9457;Royal Diplomatic Scepter;3;35;30;m4;;p;;T3P7d25h75x15.22s2.3
9459;Thermaplugg's Left Arm;3;36;31;21;;p;;S17T5I4x31.3s2.7
9465;Digmaster 5000;3;45;40;10;;u;;A4x30.28s1.8!187!188;Mining (175)
9467;Gahz'rilla Fang;3;48;43;115;;pu;;x32.22s1.8!189!190
9475;Diabolic Skiver;3;49;44;26;;p;;x42.76s2.9!191
9477;The Chief's Enforcer;3;50;45;210;;p;;x43.53s3.4!192
9478;Ripsaw;3;50;45;m0;;p;;a10x33.33s2.7!193
9480;Eyegouger;3;48;43;26;;;;S10A23x41.83s3
9481;The Minotaur;3;49;44;21;;;;S8T24R50x42.66s3.2
9482;Witch Doctor's Cane;3;47;42;210;;;;P18N66x30.65s2.3J18
9485;Vibroblade;3;30;25;10;;;;x19.06s1.6!188
9486;Supercharger Battle Axe;3;28;23;21;;;;x23.04s2.8!195
9488;Oscillating Power Hammer;3;28;23;14;;;;S5T1x17.5s2
9490;Gizmotron Megachopper;3;29;24;28;;;;S14A5x23.91s3.2
9511;Bloodletter Scalpel;3;46;41;17;;;;x31.11s1.8!198
9517;Celestial Stave;3;40;;210;80;p;;I8d46h46x26.5s3
9639;The Hand of Antu'sul;3;50;45;m4;;p;;x33.33s2.7!200
9651;Gryphon Rider's Stormhammer;2;53;;m4;;p;;x31.48s2.7!201
9684;Force of the Hippogryph;2;51;;m0;;p;;A9x30.42s2.4
9718;Reforged Blade of Heroes;3;38;33;17;;;;S3T8x25.68s2.2
10570;Manslayer;3;39;34;21;;;;T8a30x34.53s3.2!210
10571;Ebony Boneclub;3;37;32;14;;;;S6x25s1.8G6
10573;Boneslasher;3;37;32;28;;;;S16T7x32.59s2.7!211
10623;Winter's Bite;3;48;43;m0;;;;x32.14s2.1Y4!5
10625;Stealthblade;3;49;44;m15;;;;x32.86s1.4!213!214
10626;Ragehammer;3;50;45;25;;;;x43.38s3.7!215
10627;Bludgeon of the Grinning Dog;3;47;42;210;;;;x41.18s3.4!216
10628;Deathblow;3;48;43;28;;;;x41.96s2.8!217
10652;Will of the Mountain Giant;2;51;;21;;p;;S15T14x39.46s2.8
10696;Enchanted Azsharite Felbane Sword;2;60;;m7;;p;;a18x35.75s2!219!220
10697;Enchanted Azsharite Felbane Dagger;2;60;;115;;p;;a18x35.67s1.5!219!220
10698;Enchanted Azsharite Felbane Staff;2;60;;210;;p;;a40x46.61s2.8!221!222
10750;Lifeforce Dirk;3;54;;115;;p;;T11x35.94s1.6!226
10758;X'caliboar;3;42;37;28;;p;;S20T7x37.27s3.3!227
10761;Coldrage Dagger;3;43;38;115;;p;;x29s1.5Y3!229
10772;Glutton's Cleaver;3;42;37;10;;p;;x28.75s2!230
10797;Firebreather;3;53;48;17;;p;;x35.23s2.2!232
10799;Headspike;3;51;46;26;;p;;S15T18D7x44.17s3
10803;Blade of the Wretched;3;54;49;m7;;p;;x35.71s2.1!233
10804;Fist of the Damned;3;54;49;14;;p;;D2x35.79s1.9!234
10805;Eater of the Dead;3;54;49;m0;;p;;a16x35.91s2.2!211!235
10823;Vanquisher's Sword;3;44;;17;;p;;a22x30s2.2
10837;Tooth of Eranikus;3;56;51;m0;;p;;S6H1x37.08s2.4!236
10838;Might of Hakkar;3;54;49;m4;;p;;T11P3H0.5x35.83s2.4
10844;Spire of Hakkar;3;54;49;210;;p;;T16P16d62h62x34.71s3.4!237
10847;Dragon's Call;4;57;52;17;;p;;x41.4s2.5!238
11086;Jang'thraze the Protector;3;50;45;m7;;pu;;x33.42s1.9!167!168
11120;Belgrom's Hammer;2;55;;m4;;p;;S10x32.86s2.8
11121;Darkwater Talwar;3;27;22;m7;;p;;x17.05s2.2!240
11265;Cragwood Maul;3;42;;25;;p;;T24x37.14s2.8
11603;Vilerend Slicer;3;51;46;m13;;;;x33.93s1.4!243
11607;Dark Iron Sunderer;3;57;52;21;;;;x48.85s2.6!244
11608;Dark Iron Pulverizer;3;55;50;25;;;;x47.43s3.7!245
11635;Hookfang Shanker;3;54;49;115;;pu;;x35.71s1.4!248
11684;Ironfoe;4;60;55;m4;;pu;;x43.54s2.4!250
11702;Grizzle's Skinner;3;55;50;m0;;pu;;S8A6T6x36.46s2.4!251
11744;Bloodfist;3;56;51;113;;p;;T6a12x36.67s1.5!253
11750;Kindling Stave;3;53;48;210;;p;;T10I12d60h60K1x34.14s2.9X10!254
11784;Arbiter's Blade;3;53;48;m7;;p;;T8I5d60h60H0.7x23.33s2.4
11786;Stone of the Earth;3;56;51;28;;p;;T28R120x48.13s3.2
11803;Force of Magma;3;56;51;25;;p;;S14x48.13s3.2!255
11805;Rubidium Hammer;3;56;51;m4;;p;;S5R120x36.75s2
11809;Flame Wrath;3;56;51;26;;p;;S10T17x48.18s3.3!257
11816;Angerforge's Battle Axe;3;56;51;21;;p;;S22T11x48.08s2.6!261
11817;Lord General's Sword;3;56;51;m7;;p;;x36.92s2.6!262
11902;Linken's Sword of Mastery;3;56;;m7;;p;;x36.94s1.8!265
11906;Beastsmasher;2;55;;m4;;p;;a16x32.86s2.1!70
11907;Beastslayer;2;55;;21;;p;;a36x42.58s3.3!267
11920;Wraith Scythe;3;56;51;m0;;p;;x37.05s2.2!268
11921;Impervious Giant;3;57;52;25;;p;;T18H1K1.5R30x48.89s2.7
11922;Blood-Etched Blade;3;57;52;m15;;p;;T12d66h66p8x25s1.5
11923;The Hammer of Grace;3;57;52;m4;;p;;d41h124x25s2.7!269
11931;Dreadforge Retaliator;3;59;54;21;;p;;T8a42K1y1x50.54s3.7
11932;Guiding Stave of Wisdom;3;59;54;210;;p;;T11P10d42h127m6x37.58s3.3Y20
11964;Swiftstrike Cudgel;2;55;;m4;;p;;A5H0.8x32.5s1.6
12000;Limb Cleaver;2;55;;21;;p;;S21T6x42.71s2.4!270
12061;Blade of Reckoning;2;60;;17;;p;;T6a15x35.83s2.4!271
12062;Skilled Fighting Blade;2;60;;115;;p;;x35.71s1.4!272
12243;Smoldering Claw;3;54;49;26;;p;;x46.55s2.9X10!275
12247;Broad Bladed Knife;2;32;27;115;;;;T5x16.75s2
12250;Midnight Axe;2;34;29;21;;;;x22.96s2.7!50
12260;Searing Golden Blade;2;39;34;115;;;;I7F39x14.29s1.4
12463;Drakefang Butcher;3;53;48;28;;p;;S15x45.93s2.7!276
12469;Mutilator;3;47;42;28;;p;;y1x41.2s2.5!277
12528;The Judge's Gavel;3;52;47;25;;;;x45s3.4!278
12531;Searing Needle;3;51;46;115;;u;;x33.89s1.8!279
12532;Spire of the Stoneshaper;3;56;51;210;;;;T20I17d64h64x35.74s3.4!280
12535;Doomforged Straightedge;3;54;49;17;;;;S10a14x35.79s1.9
12582;Keris of Zul'Serak;3;60;55;115;;p;;x39.44s1.8!282
12583;Blackhand Doomsaw;3;63;58;26;;p;;x54s3.5!283
12584;Grand Marshal's Longsword;4;78;60;17;;p;;T7a28K1x59.48s2.9
12590;Felstriker;4;63;58;115;;pu;;x45.59s1.7!284
12592;Blackblade of Shahram;4;63;58;28;;p;;x59.43s3.5!285
12621;Demonfork;3;59;54;m0;;p;;x38.93s2.8!286
12709;Pip's Skinner;3;63;58;m15;;p;;a20x41.15s1.3!292!293
12764;Thorium Greatsword;2;52;47;28;;;;S22x40.42s3.6
12769;Bleakwood Hew;3;54;49;21;;;;S11T5x46.48s2.7!294
12772;Inlaid Thorium Hammer;2;54;49;25;;;;S23x41.83s3
12773;Ornate Thorium Handaxe;2;55;50;10;;p;;S10x32.63s1.9
12774;Dawn's Edge;3;55;50;10;;;;K1x36.43s2.1
12775;Huge Thorium Battleaxe;2;56;51;21;;;;x43.43s3.5!295
12776;Enchanted Battlehammer;3;56;51;25;;;;H2y1.4x48.29s3.5Z4
12777;Blazing Rapier;3;56;51;17;;;;x37.08s2.4!296
12781;Serenity;3;57;52;14;;u;;x37.6s2.5!297
12782;Corruption;3;58;53;28;;p;;S30T30x49.7s3.3
12783;Heartseeker;3;63;58;115;;u;;A4K1x41.32s1.9
12784;Arcanite Reaper;3;63;58;21;;;;T13a62x53.82s3.8
12790;Arcanite Champion;3;63;58;28;;;;x53.82s3.4!298
12791;Barman Shanker;3;55;50;m15;;p;;x36.5s2!299
12792;Volcanic Hammer;2;58;53;14;;;;x34.6s2.5!300
12794;Masterwork Stormhammer;3;63;57;14;;;;x41.25s1.6!301
12795;Blood Talon;3;60;55;m13;;p;;x39.23s1.3!302
12796;Hammer of the Titans;3;63;58;25;;;;S15x53.82s3.8!278
12797;Frostguard;3;63;58;17;;u;;x41.43s2.8!303
12798;Annihilator;3;63;58;10;;u;;a14x41.25s2.4!304
12802;Darkspear;3;60;55;26;;;;x51.25s3.2!305
12940;Dal'Rend's Sacred Charge;3;63;58;m7;;p;41;S4K1x41.43s2.8
12969;Seeping Willow;3;63;58;25;;p;;x53.89s3.6!308
12974;The Black Knight;3;31;26;m7;;;;x19.74s1.9!309
12975;Prospector Axe;3;20;15;21;;;;S7T8x17.5s2.4
12976;Ironpatch Blade;3;20;15;17;;;;S4T2x13.46s2.6
12983;Rakzur Club;3;21;16;25;;;;S4T8P5x18.27s2.6
12989;Gargoyle's Bite;3;22;20;26;;;;S10R60x18.97s2.9
12990;Razor's Edge;3;23;18;10;;;;S4P2x15.21s2.4
12992;Searing Blade;3;23;18;28;;;;x19.6s2.5!310
13000;Staff of Hale Magefire;3;62;57;210;;;;I25P22x53.03s3.3
13003;Lord Alexander's Battle Axe;3;56;51;21;;;;S16A17T16x48.13s3.2
13006;Mass of McGowan;3;62;57;m4;;;;S10T10x40.89s2.8
13014;Axe of Rin'ji;3;53;48;10;;;;A5T11x35s1.9
13015;Serathil;3;61;56;10;;;;S9R100x40s1.9
13016;Killmaim;3;26;21;21;;;;x21.72s3.2!302
13017;Hellslayer Battle Axe;3;40;35;21;;;;a34x35.52s2.9!311
13018;Executioner's Cleaver;3;48;43;21;;;;S23H1x41.84s3.8
13024;Beazel's Basher;3;29;24;m4;;;;S6P2x18.4s2.5
13025;Deadwood Sledge;3;37;32;m4;;;;T2P7x25s1.9
13026;Heaven's Light;3;45;40;m4;;;;S4A4T4I4P5x30.37s2.7
13027;Bonesnapper;3;53;48;m4;;;;S11T5x35.19s2.7
13028;Bludstone Hammer;3;61;56;m4;;;;T5P12x40.24s2.1
13032;Sword of Corruption;3;27;22;17;;;;x17.14s2.1!313
13033;Zealot Blade;3;34;29;17;;;;I5P6x22.14s2.8
13034;Speedsteel Rapier;3;41;36;17;;;;A8T3x28.06s1.8
13035;Serpent Slicer;3;49;44;17;;;;x32.8s2.5!314
13036;Assassination Blade;3;57;52;17;;;;S3K1x37.59s2.7
13041;Guardian Blade;3;26;21;28;;;;D9R40x21.72s2.9
13042;Sword of the Magistrate;3;41;36;28;;;;S8T15P10x36.52s3.3
13043;Blade of the Titans;3;49;44;28;;;;S10T24x42.58s3.3
13044;Demonslayer;3;57;52;28;;;;a52x48.87s3.1!316
13045;Viscous Hammer;3;35;30;25;;;;S3T6a34x30.17s2.9
13046;Blanchard's Stout;3;50;45;25;;;;S20T15x43.39s3.1X5
13047;Twig of the World Tree;3;58;53;25;;;;S14T21P12x49.73s3.7
13048;Looming Gavel;3;31;26;m4;;;;A3T6x19.79s2.4
13049;Deanship Claymore;3;29;26;28;;;;P4D10x23.75s2.8
13051;Witchfury;3;44;39;28;;;;x38.93s2.8!317
13052;Warmonger;3;52;47;28;;;;S3H3x45s3
13053;Doombringer;3;60;55;28;;;;x51.43s2.8!42
13054;Grim Reaper;3;40;35;26;;;;x35.65s3.1!318
13055;Bonechewer;3;48;43;26;;;;S23T10x41.96s2.8
13056;Frenzied Striker;3;56;51;26;;;;H2y1x48.21s2.8!319
13057;Bloodpike;3;28;23;26;;;;x23.13s3.2!320
13058;Khoo's Point;3;44;39;26;;;;T20P10x38.8s2.5
13059;Stoneraven;3;52;47;26;;;;S13A13T15P9x44.85s3.3
13060;The Needler;3;60;55;26;;;;x51.36s2.2!155
13161;Trindlehaven Staff;3;61;56;210;;p;;T12I25d70h70m6x38.81s2.1
13163;Relentless Scythe;3;62;57;28;;p;;S20A9T11e1y1x53.03s3.3
13167;Fist of Omokk;3;60;55;25;;p;;S29T12x51.36s3.3
13182;Phase Blade;3;57;52;17;;p;;S7T12x37.62s2.1
13183;Venomspitter;3;60;55;14;;pu;65;x39.47s1.9!325
13198;Hurd Smasher;3;60;55;113;;p;;x39.44s1.8!326
13204;Bashguuder;3;60;55;14;;p;;S9x39.44s1.8!327
13218;Fang of the Crystal Spider;3;61;56;115;;pu;65;x40.31s1.6!330
13246;Argent Avenger;3;62;;17;;p;;a14x40.68s2.2!142!332
13249;Argent Crusader;3;62;;210;;p;;T6I30P10d45h135x39.33s3!333
13262;Ashbringer;5;76;60;28;;pun;;x74.67s3!335
13285;The Blackrock Slicer;3;58;53;21;;p;;x49.75s4!336
13286;Rivenspike;3;58;53;10;;p;;x38.1s2.9!327
13348;Demonshear;3;63;58;28;;p;;x53.82s3.8!337
13349;Scepter of the Unholy;3;63;58;m4;;p;;T5W88x27.5s2.4G13
13360;Gift of the Elven Magi;3;63;58;m15;;p;;T6I10P7d45h135x27.67s1.5
13361;Skullforge Reaver;3;63;58;17;;p;;x41.4s2.5!339
13368;Bonescraper;3;62;57;115;;p;;a30x40.71s1.4
13372;Slavedriver's Cane;3;60;55;210;;p;;S29T12x51.41s3.9
13393;Malown's Slam;3;61;56;25;;p;;x52.11s3.8!342
13401;The Cruel Hand of Timmy;3;60;55;14;;p;;x39.44s1.8!344
13408;Soul Breaker;3;57;52;m0;;p;;x37.5s1.6!345
13505;Runeblade of Baron Rivendare;4;63;58;28;;p;;x59.44s3.6!347
13937;Headmaster's Charge;4;62;57;210;;p;;T30P20d90h90x43.28s2.9!350
13952;Iceblade Hacker;3;62;57;m0;;p;;x20.33s2!351!352
13953;Silent Fang;3;62;57;m7;;p;;x40.63s1.6!144
13964;Witchblade;3;62;57;m15;;p;;I8d72h72i4x27.19s1.6
13982;Warblade of Caer Darrow;3;63;;28;;p;;x53.94s3.3!361
13983;Gravestone War Axe;3;62;57;21;;p;;x53.09s3.4!362
13984;Darrowspike;3;63;;115;;p;;x41.33s1.5!363
14024;Frightalon;3;61;56;115;;p;;a20x40s1.4!365
14145;Cursed Felblade;3;18;13;m7;;p;;x12.17s2.3!367
14151;Chanting Blade;3;18;13;115;;p;;A2T3x12s1.5
14487;Bonechill Hammer;3;62;57;14;;p;;x40.63s2.4!363
14531;Frightskull Shaft;3;59;54;25;;p;;x50.44s3.4!371
14541;Barovian Family Sword;3;61;56;28;;p;;x52.14s2.1!372
14555;Alcor's Sunrazor;4;63;58;115;;;;x45.38s1.3X10!375
14576;Ebon Hilt of Marduk;3;59;54;m7;;p;;x38.89s2.7!356!377
15109;Staff of Soran'ruk;3;25;;210;100;p;;T14F34W34x15.69s2.9
15418;Shimmering Platinum Warhammer;3;63;;25;;p;;x53.87s3.1!380
15424;Axe of Orgrimmar;3;18;;21;;p;;T6P6x16.06s3.3
15443;Kris of Orgrimmar;3;18;;115;;p;;T4d11h33x8s1.5
15444;Staff of Orgrimmar;3;18;;210;;p;;A6I6d18h18x11.82s3.3
15445;Hammer of Orgrimmar;3;18;;m4;;p;;S3P3x12.41s2.9
15782;Beaststalker Blade;2;60;;17;;p;;a18x35.91s2.2!70
15783;Beasthunter Dagger;2;60;;115;;p;;a18x35.59s1.7!70
15801;Valiant Shortsword;2;58;;m7;;p;;I11d50h50x22.86s2.1
15806;Mirah's Song;3;61;;17;;p;;S9A9p8x40s1.8
15814;Hameya's Slayer;2;60;;17;;p;;x35.75s2!381
15853;Windreaper;3;60;;10;;p;;x39.35s2.3!382
15854;Dancing Sliver;3;60;;210;;p;;I12P29d68h68x38.13s2.4
16039;Ta'Kierthan Songblade;3;59;54;28;;;;S18A18P18x50.45s3.3
16345;High Warlord's Blade;4;78;60;17;;p;;T7a28K1x59.48s2.9
16769;Furbolg Medicine Totem;2;52;47;m4;;p;;T6P6x31s2.5
16886;Outlaw Sabre;3;32;;17;;p;;a16x20.37s2.7
17002;Ichor Spitter;2;61;;10;;p;;x36.46s2.4!314
17004;Sarah's Guide;2;61;;210;;p;;T20I15d54h54x35.2s2.5
17015;Dark Iron Reaver;3;65;60;17;;;;T10x42.71s2.4X6
17016;Dark Iron Destroyer;3;65;60;10;;;;S10x42.71s2.4X6
17055;Changuk Smasher;3;52;47;14;;;;T7I7P5x34.74s1.9
17068;Deathbringer;4;70;60;10;;p;;x51.55s2.9!400
17073;Earthshaker;4;66;60;25;;p;;a22x62.57s3.5!401
17074;Shadowstrike;4;63;58;26;;p;;x59.35s3.1!402!403
17075;Vis'kag the Bloodletter;4;70;60;17;;pu;;x51.54s2.6!404
17142;Shard of the Defiler;5;70;60;115;;pun;;K15q15x51.36s1.1
17182;Sulfuras, Hand of Ragnaros;5;80;60;25;;pu;;S12T12x80.41s3.7X30!406!69
17193;Sulfuron Hammer;4;67;60;25;;;;x63.65s3.7!407
17223;Thunderstrike;4;63;58;26;;p;;x59.35s3.1!408!409
17704;Edge of Winter;2;38;33;10;;u;;T3x20.54s2.8!414
17705;Thrash Blade;3;53;;17;;pu;;x35.19s2.7!415
17710;Charstone Dirk;3;54;49;m15;;p;;I11d38h116m2x23.75s1.6
17719;Inventor's Focal Sword;3;53;48;m7;;p;;d60h60K1x23.41s2.2
17730;Gatorbite Axe;3;53;48;21;;p;;x45.78s3.2!416
17733;Fist of Stone;3;53;48;m4;;pn;;T11P5x35.28s1.8!417
17743;Resurgence Rod;3;53;;210;;p;;d37h112m11p11x34.08s3.8
17752;Satyr's Lash;3;50;45;115;;pu;;A5x33.24s1.7!65
17766;Princess Theradras' Scepter;3;54;49;25;;p;;x46.47s3.4!426
17780;Blade of Eternal Darkness;4;54;49;m15;;pu;;d62h62x26.07s1.5!428
17943;Fist of Stone;3;53;48;m4;;p;;R40x35.28s1.8!432
18044;Hurley's Tankard;3;57;52;m4;;p;;A5T12P3x37.59s2.7
18048;Mastersmith's Hammer;3;60;55;m4;;p;;T10d68h68H1x26.25s2.4
18082;Zum'rah's Vexing Cane;3;48;43;210;;p;;T10I10d54h54x31.11s2.7!434
18203;Eskhandar's Right Claw;4;70;60;m13;;p;261;x51.67s1.5!437
18310;Fiendish Machete;3;59;54;17;;p;;A5a18x38.75s2.4!440
18311;Quel'dorai Channeling Rod;3;58;53;210;;p;;T8I18P8d41h124m8x36.79s2.8
18321;Energetic Rod;3;59;54;m4;;p;;I5d68h68x25.87s2.3!441
18324;Waveslicer;3;58;53;21;;p;;S23K1x49.68s3.1!442
18347;Well Balanced Axe;3;61;56;10;;p;;A11T9x40s1.9
18348;Quel'Serrar;4;70;60;m7;3;pu;;T13x51.5s2!446
18353;Stoneflower Staff;3;61;56;210;;p;;I24d70h70K1p18R110x38.83s3
18372;Blade of the New Moon;3;62;57;m15;;p;;T15W88x27.14s1.4
18376;Timeworn Mace;3;62;57;14;;p;;S7T11R50x40.68s2.2
18396;Mind Carver;3;62;57;m7;;p;;d72h72x27.25s2!454
18410;Sprinter's Sword;2;57;;28;;p;;x44.29s2.8!455
18420;Bonecrusher;3;63;;25;;p;;S26K1x53.83s3!457
18462;Jagged Bone Fist;2;60;55;113;;p;;S8T7x35.83s1.8
18463;Ogre Pocket Knife;2;60;55;17;;p;;T5a16x35.83s2.4!459
18481;Skullcracking Mace;2;60;55;25;;p;;S22A7x46.56s3.2!355
18484;Cho'Rush's Blade;3;61;56;17;;p;;a20x40s2.4!467
18491;Lorespinner;3;57;;m15;;p;;T5I6P5d41h124m3x25s1.5
18498;Hedgecutter;3;60;55;10;;p;;S5T11x39.47s1.9!468
18502;Monstrous Glaive;3;62;57;26;;p;;T23a24y1x53.1s2.9!469
18520;Barbarous Blade;3;63;58;28;;p;;a50K1x53.91s3.2!470
18531;Unyielding Maul;3;62;57;25;;p;;T15D11R240x52.97s3.2
18534;Rod of the Ogre Magi;3;63;58;210;;p;;T14I20P11d72h72K1x40s2.7
18538;Treant's Bane;4;63;58;21;;p;;S10T9K2x59.44s2.7!473
18608;Benediction;4;75;60;210;10;pu;;T10I31P12d65h195x40.67s3G20!474!475
18609;Anathema;4;75;60;210;10;pu;;T22I31W69m7x59.33s3G20!476
18671;Baron Charr's Sceptre;3;60;55;m4;;;;S5x39.42s2.6!481
18683;Hammer of the Vesper;3;61;56;14;;p;;S8T12x40.2s2.5
18715;Lok'delar, Stave of the Ancient Keepers;4;75;60;210;4;pu;;T26I15K2x73.28s3.2J10!465
18717;Hammer of the Grand Crusader;3;63;58;25;;p;;T10I26P17d45h135x40s2.7
18725;Peacemaker;3;59;54;26;;p;;a56K1x50.44s3.4
18737;Bone Slicing Hatchet;3;62;57;10;;p;;A13T5x40.59s1.7!484
18758;Specter's Blade;3;62;57;115;;p;;a24x40.83s1.8!486
18759;Malicious Axe;3;62;57;21;;p;;T30a28x52.9s3.1
18827;Grand Marshal's Handaxe;4;78;60;10;;p;;T7a28K1x59.48s2.9
18828;High Warlord's Cleaver;4;78;60;10;;p;;T7a28K1x59.48s2.9
18830;Grand Marshal's Sunderer;4;78;60;21;;p;;S26T41K1x77.37s3.8
18831;High Warlord's Battle Axe;4;78;60;21;;p;;S26T41K1x77.37s3.8
18838;Grand Marshal's Dirk;4;78;60;115;;p;;T7a28K1x59.5s2
18840;High Warlord's Razor;4;78;60;115;;p;;T7a28K1x59.5s2
18843;Grand Marshal's Right Hand Blade;4;78;60;m13;;p;;T7a28K1x59.48s2.9
18844;High Warlord's Right Claw;4;78;60;m13;;p;;T7a28K1x59.48s2.9
18865;Grand Marshal's Punisher;4;78;60;14;;p;;T7a28K1x59.48s2.9
18866;High Warlord's Bludgeon;4;78;60;14;;p;;T7a28K1x59.48s2.9
18867;Grand Marshal's Battle Hammer;4;78;60;25;;p;;S26T41K1x77.37s3.8
18868;High Warlord's Pulverizer;4;78;60;25;;p;;S26T41K1x77.37s3.8
18869;Grand Marshal's Glaive;4;78;60;26;;p;;S26T41K1x77.37s3.8
18871;High Warlord's Pig Sticker;4;78;60;26;;p;;S26T41K1x77.37s3.8
18873;Grand Marshal's Stave;4;78;60;210;;p;;T41I23P17d71h71x59.33s3
18874;High Warlord's War Staff;4;78;60;210;;p;;T41I23P17d106h106x57.5s3
18876;Grand Marshal's Claymore;4;78;60;28;;p;;S26T41K1x77.37s3.8
18877;High Warlord's Greatsword;4;78;60;28;;p;;S26T41K1x77.37s3.8
19019;Thunderfury, Blessed Blade of the Windseeker;5;80;60;17;;pu;;A5T8x41.84s1.9X8J9!497
19022;Nat Pagle's Extreme Angler FC-5000;2;50;;220;;pu;;x38.83s3!498;Fishing (100)
19099;Glacial Blade;3;65;60;115;;pu;;A10x42.5s1.8!501;Frostwolf Clan - Revered
19100;Electrified Dagger;3;65;60;115;;pu;;A10x42.5s1.8!502;Stormpike Guard - Revered
19101;Whiteout Staff;3;65;60;210;;pu;;T25I25d74h74x41.29s3.1;Frostwolf Clan - Revered
19102;Crackling Staff;3;65;60;210;;pu;;T25I25d74h74x41.29s3.1;Stormpike Guard - Revered
19103;Frostbite;3;65;60;10;;pu;;S15x42.59s2.7;Frostwolf Clan - Revered
19104;Stormstrike Hammer;3;65;60;14;;pu;;S15x42.59s2.7;Stormpike Guard - Revered
19106;Ice Barbed Spear;3;63;;26;;p;;S13A21T20x53.89s3.6
19166;Black Amnesty;4;66;60;115;;;;x47.81s1.6!505
19167;Blackfury;4;66;60;26;;;;S35T15K1x62.62s2.1X10
19168;Blackguard;4;70;60;17;;;;T12y1x51.67s1.8
19169;Nightfall;4;70;60;21;;;;x67s3.5!506
19170;Ebon Hand;4;70;60;14;;;;T9x51.6s2.5X7!42
19323;The Unstoppable Force;4;60;55;25;;pu;;S18T17K2x56.53s3.6!511;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19324;The Lobotomizer;4;60;55;115;;pu;;x43.33s1.8!512;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19542;Scout's Blade;3;63;58;115;;pu;;A13T5x41.47s1.7;Warsong Outriders - Revered
19543;Scout's Blade;3;53;48;115;;pu;;A11T5x35s1.7;Warsong Outriders - Revered
19544;Scout's Blade;3;43;38;115;;pu;;A8T3x29.12s1.7;Warsong Outriders - Revered
19545;Scout's Blade;3;33;28;115;;pu;;A7T3x21.18s1.7;Warsong Outriders - Revered
19546;Sentinel's Blade;3;63;58;115;;pu;;A13T5x41.47s1.7;Silverwing Sentinels - Revered
19547;Sentinel's Blade;3;53;48;115;;pu;;A11T5x35s1.7;Silverwing Sentinels - Revered
19548;Sentinel's Blade;3;43;38;115;;pu;;A8T3x29.12s1.7;Silverwing Sentinels - Revered
19549;Sentinel's Blade;3;33;28;115;;pu;;A7T3x21.18s1.7;Silverwing Sentinels - Revered
19550;Legionnaire's Sword;3;63;58;17;;pu;;S13T5x41.48s2.7;Warsong Outriders - Revered
19551;Legionnaire's Sword;3;53;48;17;;pu;;S11T5x35.19s2.7;Warsong Outriders - Revered
19552;Legionnaire's Sword;3;43;38;17;;pu;;S8T3x29.26s2.7;Warsong Outriders - Revered
19553;Legionnaire's Sword;3;33;28;17;;pu;;S7T3x21.3s2.7;Warsong Outriders - Revered
19554;Protector's Sword;3;63;58;17;;pu;;S13T5x41.48s2.7;Silverwing Sentinels - Revered
19555;Protector's Sword;3;53;48;17;;pu;;S11T5x35.19s2.7;Silverwing Sentinels - Revered
19556;Protector's Sword;3;43;38;17;;pu;;S8T3x29.26s2.7;Silverwing Sentinels - Revered
19557;Protector's Sword;3;33;28;17;;pu;;S7T3x21.3s2.7;Silverwing Sentinels - Revered
19566;Advisor's Gnarled Staff;3;63;58;210;;p;;T21I13m8x53.97s2.9;Warsong Outriders - Revered
19567;Advisor's Gnarled Staff;3;53;48;210;;p;;T18I11m7x45.86s2.9;Warsong Outriders - Revered
19568;Advisor's Gnarled Staff;3;43;38;210;;p;;T14I9m6x38.1s2.9;Warsong Outriders - Revered
19569;Advisor's Gnarled Staff;3;33;28;210;;p;;T11I7m4x27.76s2.9;Warsong Outriders - Revered
19570;Lorekeeper's Staff;3;63;58;210;;p;;T21I13m8x53.97s2.9;Silverwing Sentinels - Revered
19571;Lorekeeper's Staff;3;53;48;210;;p;;T18I11m7x45.86s2.9;Silverwing Sentinels - Revered
19572;Lorekeeper's Staff;3;43;38;210;;p;;T14I9m6x38.1s2.9;Silverwing Sentinels - Revered
19573;Lorekeeper's Staff;3;33;28;210;;p;;T11I7m4x27.76s2.9;Silverwing Sentinels - Revered
19884;Jin'do's Judgement;4;66;60;210;;p;;T10I10d94h94H2m14x46.36s3.3
19970;Arcanite Fishing Pole;3;20;;220;;pu;;x17.5s3!545;Fishing (300)
20003;Devilsaur Claws;3;52;;m13;;pn;;A4H1x34.5s2
20035;Glacial Spike;3;52;;m15;;p;;I4d60h60x23.08s1.3!551
20069;Ironbark Staff;4;60;55;210;;p;;T18I15d88h88K2R120x42.06s3.4;The League of Arathor - Exalted, The League of Arathor - Exalted
20070;Sageclaw;4;60;55;m15;;p;;T8d88h88K1R30x28.82s1.7;The League of Arathor - Exalted, The League of Arathor - Exalted
20083;Hunting Spear;3;52;;26;;p;;T17K1m6x45s3.1
20214;Mindfang;4;60;55;m15;;p;;T8d88h88K1R30x28.82s1.7;The Defilers - Exalted, The Defilers - Exalted
20220;Ironbark Staff;4;60;55;210;;p;;T18I15d88h88K2R120x42.06s3.4;The Defilers - Exalted, The Defilers - Exalted
20425;Advisor's Gnarled Staff;3;23;18;210;;p;;T8I4m3x19.66s2.9;Warsong Outriders - Revered
20430;Legionnaire's Sword;3;23;18;17;;pu;;S4T2x15s2.7;Warsong Outriders - Revered
20434;Lorekeeper's Staff;3;23;18;210;;p;;T8I4m3x19.66s2.9;Silverwing Sentinels - Revered
20440;Protector's Sword;3;23;18;17;;pu;;S4T2x15s2.7;Silverwing Sentinels - Revered
20441;Scout's Blade;3;23;18;115;;pu;;A4T2x15.29s1.7;Warsong Outriders - Revered
20443;Sentinel's Blade;3;23;18;115;;pu;;A4T2x15.29s1.7;Silverwing Sentinels - Revered
20504;Lightforged Blade;3;52;47;28;;p;;S12T12L17x44.85s3.3U5
20522;Feral Staff;3;52;;210;;pun;;S17A16R110x45s3
20536;Soul Harvester;3;52;;210;;p;;T19I16W73H1x33.48s3.3
20556;Wildstaff;3;52;;210;;p;;S10T10I10d60h60H1K1x33.6s2.5
20580;Hammer of Bestial Fury;4;71;60;m4;;pu;;S13T12R90x52.37s1.9
20648;Cold Forged Hammer;3;63;;m4;;pu;;T5I9m3x41.4s2.5
20723;Brann's Trusty Pick;2;62;;m0;;p;;S11x37.04s2.7
21126;Death's Sting;4;84;60;115;;pu;;T10a38x66.39s1.8!564
21134;Dark Edge of Insanity;4;84;60;21;;pu;;S35A19T25x86.57s3.5!565
21188;Fist of Cenarius;4;66;60;25;;p;;d40h40K2x62.57s3.5
21242;Blessed Qiraji War Axe;4;79;60;10;;p;;T9I10a14K1x60.58s2.6
21244;Blessed Qiraji Pugio;4;79;60;115;;p;;T7a18H1K1x60.59s1.7
21268;Blessed Qiraji War Hammer;4;79;60;14;;p;;S10T12D8R70x60.71s2.1
21273;Blessed Qiraji Acolyte Staff;4;79;60;210;;pu;;T32I33d108h108H2K1x58.5s3
21275;Blessed Qiraji Augur Staff;4;79;60;210;;pu;;T23I24d67h203m15x58.5s3
21392;Sickle of Unyielding Strength;4;70;60;10;1;pu;495;S15A6T9D4x51.43s2.1
21395;Blade of Eternal Justice;4;70;60;m7;2;pu;506;S9T11I7m4x51.52s2.3
21398;Hammer of the Gathering Storm;4;70;60;m4;40;pu;502;S7T10I9d98h98x24.17s2.4
21401;Scythe of the Unseen Path;4;70;60;10;4;pu;510;A16T9m3x51.46s2.4
21404;Dagger of Veiled Shadows;4;70;60;115;8;pu;498;S7A15H1x51.67s1.8
21407;Mace of Unending Life;4;70;60;m4;400;pu;494;S9A7T10I11f140d98h98x24.23s2.6
21410;Gavel of Infinite Wisdom;4;70;60;m4;10;pu;508;T10I11d61h184m4x34.44s2.7
21413;Blade of Vaulted Secrets;4;70;60;m7;80;pu;504;T8I16d98h98H1x24.35s2.3
21416;Kris of Unspoken Names;4;70;60;115;100;pu;500;T9I7d59h59x41.67s1.5
21520;Ravencrest's Legacy;4;76;60;17;;pu;;S13A9T14x57.38s2.1
21521;Runesword of the Red;4;76;60;m7;;pu;;T17I9P7d104h104x38.41s2.2
21522;Shadowsong's Sorrow;4;76;60;115;;pu;;S9A13T14x57.35s1.7
21523;Fang of Korialstrasz;4;76;60;m15;;pu;;T9I14P13d65h195x38.33s1.8
21622;Sharpened Silithid Femur;4;78;60;m7;;pu;;T14I7d106h106K1x39.57s2.3
21650;Ancient Qiraji Ripper;4;77;60;17;;p;;T11a20K1x58.39s2.8
21839;Scepter of the False Prophet;4;84;60;m4;;p;;T10I19d70h210m3x44.17s1.8
22208;Lavastone Hammer;3;58;53;25;;p;;S13T14I12d20h20x49.71s3.4
22266;Flarethorn;3;57;52;m15;;p;;I5F81x25s1.8X12
22314;Huntsman's Harpoon;3;61;56;26;;p;;A30x52.22s3.6!267
22315;Hammer of Revitalization;3;61;56;m4;;p;;T5d43h131m5x26.67s2.7
22317;Lefty's Brass Knuckle;3;61;56;113;;p;;S8A12x40s1.5
22322;The Jaw Breaker;3;61;56;14;;p;;a6K1x40.31s1.6!595
22332;Blade of Necromancy;3;62;57;m7;;p;;d72h72x27s1.5!596
22333;Hammer of Divine Might;3;62;57;25;;p;;T21I26d45h135x39.29s2.1
22335;Lord Valthalak's Staff of Command;3;63;58;210;;p;;T21I21d72h72H1x40s2.1
22348;Doomulus Prime;3;65;;25;;p;;S22T22H1x55.66s3.8
22377;The Thunderwood Poker;3;65;;115;;pu;;A13T6x42.5s1.8
22378;Ravenholdt Slicer;3;65;;17;;p;;T6a26x42.68s2.8
22379;Shivsprocket's Shiv;3;65;;m15;;p;;T13d74h74x28.33s1.5
22380;Simone's Cultivating Hammer;3;65;;m4;;p;;I6d46h139x28.33s1.8
22383;Sageblade;4;64;59;m7;;;;T14I6d94h94H1x31.11s1.8
22384;Persuader;4;63;58;14;;u;;H1K1x45.71s2.8
22394;Staff of Metanoia;3;62;57;210;;p;;T15I15P22d45h135x39.29s2.1
22404;Willey's Back Scratcher;3;61;56;m13;;p;;T12a16x40.19s2.6
22406;Redemption;3;61;56;210;;p;;P12d43h131m12x38.81s2.1
22458;Moonshadow Stave;3;52;;210;;p;;d60h60K1m8x33.51s3.7!607
22589;Atiesh, Greatstaff of the Guardian;5;90;60;210;80;p;;T31I32P24d150h150H2x64.34s2.9!608!609
22630;Atiesh, Greatstaff of the Guardian;5;90;60;210;100;p;;T30I29d150h150K2x64.34s2.9!610!609
22631;Atiesh, Greatstaff of the Guardian;5;90;60;210;10;p;;T28I28P27d120h300x64.34s2.9!611!609
22632;Atiesh, Greatstaff of the Guardian;5;90;60;210;400;p;;T28I28P27f420h300x64.34s2.9!612!609
22688;Verimonde's Last Resort;3;66;;m15;;pu;;T7I8d74h74x28.93s1.4
23451;Grand Marshal's Mageblade;4;78;60;m15;;p;;T14I8d106h106K1x39.5s2
23454;Grand Marshal's Warhammer;4;78;60;14;;p;;T14I8d66h199m6x39.66s2.9
23455;Grand Marshal's Demolisher;4;78;60;25;;p;;T28I27d27h27m7x77.37s3.8
23456;Grand Marshal's Swiftblade;4;78;60;17;;p;;T7a28K1x59.44s1.8
23464;High Warlord's Battle Mace;4;78;60;14;;p;;T14I8d66h199m6x39.66s2.9
23465;High Warlord's Destroyer;4;78;60;25;;p;;T28I27d27h27m7x77.37s3.8
23466;High Warlord's Spellblade;4;78;60;m15;;p;;T14I8d106h106K1x39.5s2
23467;High Warlord's Quickblade;4;78;60;17;;p;;T7a28K1x59.44s1.8
24071;Bland Dagger;3;69;;115;;n;;x45.56s1.8
24222;The Shadowfoot Stabber;3;57;52;115;;;;T8a18x37.5s1.8
249392;Glimmering Staff;3;30;25;210;;p;;T11I11d34h34x18.41s2.2
249393;Soulstaff;3;30;25;210;;p;;T11P11d34h34x18.33s1.8
249453;Radiant Staff;3;50;45;210;;p;;T19I19d56h56x32.29s2.4
249454;Dreamstaff;3;50;45;210;;p;;T19P19d35h105x32.29s2.4
250602;Brass Knuckles;2;21;16;113;;;;A2T2x10.42s2.4
250604;Iron Fists;2;31;26;113;;;;A5x16.25s2.4
250608;Mithril Warhammer;2;43;38;25;;;;S9A14x32.57s3.5
250611;Mithril Stiletto;2;47;42;115;;;;A8x28.06s1.8
250613;Thorium Greatmace;3;55;50;25;;p;;S21d23h23x47.36s3.6
250614;Thorium Cestus;3;55;50;113;;p;;T9a16x36.46s2.4
250615;Thorium Poleaxe;3;57;52;26;;;;S13A25T10x48.97s3.4
250616;Bold Dirk;2;57;52;115;;;;A6a16x33.89s1.8
250617;Stormcarver;3;63;58;21;;;;S15T11d32h32x53.89s3.6
250618;Bagh Nakh;3;63;58;113;;;;A13T5x41.48s2.7
250619;Legionite Glaive;3;63;58;26;;p;;A16a54H1x53.91s3.2
251533;Forsaken Greataxe;3;24;;21;;p;;S8T4x20.5s3!647
251534;Gnarled Necromancer's Staff;3;24;;210;;p;;P10d26h26x15.18s2.8!647
260186;Darkblade;2;55;;28;;p;;x42.58s3.3!650
260209;Truesong's Hammer;2;55;;m4;;p;;S10x32.86s2.8
260213;Great Bear Claw;2;60;;113;;p;;S8A4T5x35.83s2.4
263935;Elunar Longstaff;2;15;10;210;;;;S3A3x10.16s3.1
263937;Skyseeker's Greatstaff;2;15;10;210;;;;I3P3d5h15x7.5s2
266151;Twisted Bough of the World Tree;4;65;60;210;450;p;;T10I38P15d58h176x45.67s3!663
266152;Bough of the World Tree;4;70;60;210;450;p;;T11I39P16d61h184x49.83s3
266153;Taldramir, the Whispering Wood;5;72;60;210;450;p;;T11I40P16d62h188x51.67s3!664
267369;Wolfsbane;3;31;;28;2;p;;T9I10x25.59s3.4!665
268484;Moonsilver Blade;2;31;;28;2;p;;T7I7x21.03s3.4!666
269027;Sonya's Darkened Glaive;4;70;60;17;;p;;x51.6s2.5
269716;Keen Skinning Knife;2;18;;m15;;p;;I2d10h10x6s1.5!668
270018;Hammerbone;3;24;;25;;p;;S7P10x20.44s3.4
270228;Golemheart Stave;3;18;13;210;;p;;d18h18x11.88s3.2X9
270256;Durgen's Crescent Axe;3;18;13;m0;;p;;S4x12.29s2.4
271095;Fang of Magmatus;3;18;13;m15;;p;;I4d18h18x7.94s1.7
271203;Segmented Spider Leg;3;20;15;210;;p;;A9P5x17.5s3.6
271204;Meathook Slicer;3;20;15;115;;p;;T5x13.61s1.8
271215;Coldspire Staff;3;24;19;210;;p;;O32x15.14s3.6Y13
271216;Scepter of the Abandoned;3;22;17;m4;;p;;d24h24x9.62s2.6G5
271217;Corpse Chopper;3;21;16;21;;p;;x18.19s3.6!673
271218;Vileblood Scimitar;3;22;17;17;;p;;P5x14.62s2.6
271664;Hornbeam Heft;2;33;;10;;p;;S6d26h26x11.46s2.4
271667;Ironwood Destroyer;2;33;;25;;p;;N19x22.21s3.4
271766;Heavehammer;3;33;;25;;p;;a32R60x27.73s3.3
271767;Healer's Staff;3;33;;210;;p;;T12d22h67m5x20.77s2.6
271795;Wanderer's Broadsword;2;38;35;28;;p;;T8H1x26.67s2.4
271800;Scavenged Magram Armament;3;42;35;26;;p;;A5T14a12x37.17s3
271801;Abandoned Ferocity;3;42;35;21;;p;;S10A4T12x37.19s3.2
271802;Bludgeon of Betrayed Virtues;3;42;35;14;;p;;S3A2T6x28.64s2.2
271803;Greatstaff of the Necrokhans;3;42;35;210;;p;;T16I12P6d48h48x27.67s3
271804;Soulsplatter Mace;3;42;35;m4;;p;;T3I6P1d48h48x18.89s1.8
271924;Rebels' Rugged Reaper;3;63;58;21;;p;;S33T8x53.87s3.1;Theramore Expeditionary Force - Revered
271925;Rebels' Rugged Reaper;3;53;48;21;;p;;S27T7x45.81s3.1;Theramore Expeditionary Force - Revered
271926;Rebels' Rugged Reaper;3;43;38;21;;p;;S22T5x38.06s3.1;Theramore Expeditionary Force - Revered
271927;Rebels' Rugged Reaper;3;33;28;21;;p;;S16T4x27.9s3.1;Theramore Expeditionary Force - Revered
271928;Clever Expeditionary's Spellblade;3;63;58;m15;;p;;T8I11P5d72h72x27.5s1.4;Theramore Expeditionary Force - Revered
271929;Clever Expeditionary's Spellblade;3;53;48;m15;;p;;T7I10P4d60h60x23.57s1.4;Theramore Expeditionary Force - Revered
271930;Clever Expeditionary's Spellblade;3;43;38;m15;;p;;T5I8P3d48h48x19.64s1.4;Theramore Expeditionary Force - Revered
271931;Clever Expeditionary's Spellblade;3;33;28;m15;;p;;T4I6P3d36h36x14.29s1.4;Theramore Expeditionary Force - Revered
271936;Guerrilla's Jagged Mace;3;63;58;m4;;p;;T13a10x41.43s2.8;Theramore Expeditionary Force - Revered
271937;Guerrilla's Jagged Mace;3;53;48;m4;;p;;T11a9x35.18s2.8;Theramore Expeditionary Force - Revered
271938;Guerrilla's Jagged Mace;3;43;38;m4;;p;;T8a7x29.29s2.8;Theramore Expeditionary Force - Revered
271939;Guerrilla's Jagged Mace;3;33;28;m4;;p;;T7a6x21.43s2.8;Theramore Expeditionary Force - Revered
272079;Darkspear Raider's Reaper;3;63;58;21;;p;;S33T8x53.87s3.1;Darkspear Raiders - Revered
272080;Darkspear Raider's Reaper;3;53;48;21;;p;;S27T7x45.81s3.1;Darkspear Raiders - Revered
272081;Darkspear Raider's Reaper;3;43;38;21;;p;;S22T5x38.06s3.1;Darkspear Raiders - Revered
272082;Darkspear Raider's Reaper;3;33;28;21;;p;;S16T4x27.9s3.1;Darkspear Raiders - Revered
272083;Darkspear Insurgent's Spellblade;3;63;58;m15;;p;;T8I11P5d72h72x27.5s1.4;Darkspear Raiders - Revered
272084;Darkspear Insurgent's Spellblade;3;53;48;m15;;p;;T7I10P4d60h60x23.57s1.4;Darkspear Raiders - Revered
272085;Darkspear Insurgent's Spellblade;3;43;38;m15;;p;;T5I8P3d48h48x19.64s1.4;Darkspear Raiders - Revered
272086;Darkspear Insurgent's Spellblade;3;33;28;m15;;p;;T4I6P3d36h36x14.29s1.4;Darkspear Raiders - Revered
272091;Darkspear Skirmisher's Bludgeon;3;63;58;m4;;p;;T13a11x41.43s2.8;Darkspear Raiders - Revered
272092;Darkspear Skirmisher's Bludgeon;3;53;48;m4;;p;;T11a9x35.18s2.8;Darkspear Raiders - Revered
272093;Darkspear Skirmisher's Bludgeon;3;43;38;m4;;p;;T8a7x29.29s2.8;Darkspear Raiders - Revered
272094;Darkspear Skirmisher's Bludgeon;3;33;28;m4;;p;;T7a6x21.43s2.8;Darkspear Raiders - Revered
272452;Premier High Warlord's Blade;4;68;60;17;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272592;Premier High Warlord's Cleaver;4;68;60;10;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272593;Premier High Warlord's Battle Axe;4;68;60;21;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272596;Premier High Warlord's Razor;4;68;60;115;;p;;T14a21K0.5x49.75s2;Grand Marshal / High Warlord (Rank 14)
272597;Premier High Warlord's Right Claw;4;68;60;m13;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272600;Premier High Warlord's Bludgeon;4;68;60;14;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272601;Premier High Warlord's Pulverizer;4;68;60;25;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272602;Premier High Warlord's Pig Sticker;4;68;60;26;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272603;Premier High Warlord's War Staff;4;68;60;210;;p;;T37I18d96h96i10x48s3;Grand Marshal / High Warlord (Rank 14)
272604;Premier High Warlord's Greatsword;4;68;60;28;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272681;Premier High Warlord's Battle Mace;4;68;60;m4;;p;;T14I7d60h180m4x33.1s2.9;Grand Marshal / High Warlord (Rank 14)
272682;Premier High Warlord's Destroyer;4;68;60;25;;p;;S14T26I21d25h25x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272683;Premier High Warlord's Spellblade;4;68;60;m15;;p;;T14I11d96h96K0.5x33s2;Grand Marshal / High Warlord (Rank 14)
272684;Premier High Warlord's Quickblade;4;68;60;17;;p;;T14a21K0.5x49.72s1.8;Grand Marshal / High Warlord (Rank 14)
272693;Premier Grand Marshal's Longsword;4;68;60;17;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272839;Premier Grand Marshal's Handaxe;4;68;60;10;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272840;Premier Grand Marshal's Sunderer;4;68;60;21;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272843;Premier Grand Marshal's Dirk;4;68;60;115;;p;;T14a21K0.5x49.75s2;Grand Marshal / High Warlord (Rank 14)
272844;Premier Grand Marshal's Right Hand Blade;4;68;60;m13;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272847;Premier Grand Marshal's Punisher;4;68;60;14;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272848;Premier Grand Marshal's Battle Hammer;4;68;60;25;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272849;Premier Grand Marshal's Glaive;4;68;60;26;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272850;Premier Grand Marshal's Stave;4;68;60;210;;p;;T37I18d96h96i10x48s3;Grand Marshal / High Warlord (Rank 14)
272851;Premier Grand Marshal's Claymore;4;68;60;28;;p;;S19T36K1x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272856;Premier Grand Marshal's Mageblade;4;68;60;m15;;p;;T14I11d96h96K0.5x33s2;Grand Marshal / High Warlord (Rank 14)
272857;Premier Grand Marshal's Warhammer;4;68;60;m4;;p;;T14I7d60h180m4x33.1s2.9;Grand Marshal / High Warlord (Rank 14)
272858;Premier Grand Marshal's Demolisher;4;68;60;25;;p;;S14T26I21d25h25x64.61s3.8;Grand Marshal / High Warlord (Rank 14)
272859;Premier Grand Marshal's Swiftblade;4;68;60;17;;p;;T14a21K0.5x49.72s1.8;Grand Marshal / High Warlord (Rank 14)
272996;Trogg Scepter;3;18;13;m4;;p;;P4d11h33x8.13s2.4
272998;Bone Knuckles;3;18;13;m13;;p;;a6x12.25s2!694
273003;Searing Dagger;3;18;13;m15;;p;;P4x8.13s1.6!696
273037;Felbough Arm;3;34;29;26;;p;;A10H1x28.83s3J9
273040;Spine of the Devourer;3;33;28;210;;p;;T14d36h36i3x20.69s3.6
273046;Guardian's Dualblade;3;33;28;21;;p;;x27.86s3.5!699
273053;Tendonscraper Dagger;3;33;28;m15;;p;;T5d36h36p8x14.38s1.6
273297;Goblin Hammer;3;23;18;m4;;p;;T4R20x15.25s2
273456;Cell Keeper's Claws;3;22;17;m13;;p;;A2a6x14.6s2.5!595
273637;Blade of Silverlaine;3;26;21;m7;;p;;d28h28x10.87s2.3G6
273809;Hamhock's Cleaver;3;30;25;m0;;p;;S4a8x18.86s2.2!270
273817;Graverobber's Shovel;3;28;23;25;;pu;;T10x22.97s3.7!712!713
273819;Boneslicer;3;28;23;26;;p;;x22.75s2!193
273827;Debt Collector;3;31;26;m7;;p;;d34h34x13.04s2.3!716
273841;Twilight Maul;3;28;23;25;;p;;d12h12x22.88s3.3!719
274158;Death Prophet Spine;3;31;26;210;;p;;T11d34h34m5x18.93s2.8
274265;Brush Cutter;2;57;;10;;p;;T5x33.93s2.8!723
274270;Weed Whacker;2;57;;21;;p;;S12x44.19s3.1!724
274271;Deadhead Blade;2;57;;115;;p;;A5x33.89s1.8!723
274381;Coldbringer Spine;3;43;38;210;;p;;P20O59H1x28.21s2.8
274419;Bear Poking Stick;3;58;53;26;;p;;A24T9a27x49.69s3.2;Barkskin Burrow - Revered
274420;Wisepaw Totem;3;58;53;210;;p;;T19I23d66h66x36.88s3.2;Barkskin Burrow - Revered
274430;Rock Sentinel Slicer;3;44;39;21;;p;;I12d31h94x28.75s2.8!729
274431;Sandstorm Staff;3;46;41;210;;p;;T13N64m8x30s3
274432;Stone Keeper Spire;3;49;44;210;;p;;T19d35h105R180x31.72s3.2
274484;Axe of Inevitable Ruin;3;42;37;21;;p;;x37.17s3!731!732
274485;Axe of Lingering Dread;3;44;39;21;;p;;g1y1x38.83s3
274598;Bloodslash Axe;3;39;34;10;;p;;S5T5p6x26.6s2.5
274601;Harpoon of Command;3;40;35;26;;p;;T15H0.5g1x35.74s3.4
274603;Dreadfrost Saber;3;40;35;m7;;p;;T8x27.5s2.4!733
274606;Bloodspine Staff;3;41;36;210;;p;;T12I11P12d46h46x27.12s3.3
274647;Farraki Kris;3;47;42;m15;;p;;d54h54i2x20.94s1.6!738
274654;Sandfury Guillotine;3;47;43;21;;p;;d16h47K1x41.18s3.4
274658;Dune Hacker;3;47;42;m0;;p;;T10d54h54x21.09s2.3J10
274744;Barrens Basher;3;25;20;m4;;p;;S2T5x15.95s2.1;Ratchet - Honored
274753;Jhordy's Misplaced Screwdriver;3;45;40;115;;pu;;S6A9x30.26s1.9;Gadgetzan - Honored
274929;Hurley's Felling Axe;2;39;;21;;p;;S7x27.73s3.3!744
274952;Jom-jom's Gabbar;2;42;;115;;p;;x24.21s1.9!745
274963;Rot-Covered Harpoon;2;42;;26;;p;;x31.2s2.5!746
274995;Slavecrusher Scepter;3;44;39;14;;p;;S6T9x29.81s2.6
274998;Shadowlight Athame;3;45;40;m15;;p;;T9I5d52h52x20.28s1.8
275001;Bloodied Gutslicer;3;45;40;28;;p;;A14T17P10x39.58s3.6
275007;Mugg's Jabber;3;47;42;113;;p;;A5T6x31.54s2.6!482
275008;Mugg's Crosser;3;47;42;113;;p;;S5T6x31.54s2.6!747
275025;Dunston's Ogre Duster;3;44;;14;;p;;S10T4x29.81s2.6
275645;Reforged Spear;2;59;;26;;p;;S14T13x45.74s3.4!753
275647;Cleansed Ritual Kris;2;59;;m15;;p;;P4d32h97x23.44s1.6!754
275700;Glaive Thrower Muffler;2;58;;14;;p;;S6T7x34.44s1.8!759
275701;Copper Plated Pipe;2;58;;210;;p;;A20I12x45s3.2
275729;Rusty Propeller Blade;2;57;;28;;p;;S21P5x44.17s3.6!760
275742;Demonbane Blade;2;59;;26;;p;;a38x45.74s3.4!465
275824;Wardcleaver;3;48;1;21;;;;i27x41.86s3.5
276069;Gravetoll Gavel;3;59;54;25;;p;;T16I21P13d42h127x37.58s3.3
276102;Bladewind;2;42;;28;;p;;S10T4x31.33s3!761
276203;Primitive Fishing Pole;3;45;40;26;;pu;;S7A10T20x39.55s3.3;Powderfuse - Honored
276335;Polished Doomguard Edge;2;60;;28;;p;;T5a44x46.47s3.4
276338;Claw of Shalla'kal;2;57;;113;;p;;a10x34s2.5!764
276397;Hand of the Zealous;3;60;55;25;;p;;T22I16d68h68K1x38.24s3.7
276398;Scarlet Malice;3;60;55;14;;p;;T10a16x39.35s2.3!211
276403;Scarlet Bonebreaker;3;60;55;25;;p;;T23P15a22x51.39s3.6!486
276404;Masterwork Crimson Hammer;3;60;55;m4;;p;;T10P10d42h127x26.25s2.4
276419;Lightcrest Hammer;3;60;55;14;;p;;x39.38s2.4!766
276631;Coldflame Saber;3;29;21;m7;80;p;;I7d32h32x12.25s2!767
276632;Wit's Edge;3;65;57;m7;80;p;;I4d74h74i5x28.25s2!768
276732;Alcaz Willcrusher;3;52;47;25;;p;;S20K1g1x45s3.2
276738;Katerina's Shanker;3;54;49;115;;p;;A7g0.5x35.59s1.7!769
276786;Quel'Shalla, the Perfect Darkness;4;70;60;17;;p;;a20K1x51.6s2.5!773
276903;Shimmerwine Shanker;2;52;1;m15;;p;;A7T4x31.18s1.7
277243;Silverbane Slicer;3;45;40;10;;p;;S9P4x30.4s2.5
277244;Guardian's Maulers;3;45;40;113;;p;;A9P4x30.42s2.4
277245;Swampspine Crusher;3;45;40;14;;p;;A4T9x30.38s2.6
277246;Ruby-Adorned Blade;3;36;;17;8;p;;A3T8x23.91s2.3
277248;Notched Ritual Rib;3;45;40;m15;;p;;T4I9d52h52x20.29s1.7
277250;The Skullcracker;3;45;40;25;;p;;P22a18x39.55s3.3
277288;Pathfinder's Clearway;2;23;1;m0;;p;;T2I2d16h16x7.61s2.3
278202;Dreampiercer;4;70;60;26;;p;;S22T19P15x67.03s3.2!297
278209;Bandalar's Grasp;4;70;60;113;;p;;T6d98h98H1.1x34.23s2.6!781
278217;Wyr'raendor, the Rotcleaver;4;70;60;21;;p;;S29T24x67.03s3.7!783!785
278218;Rumination;4;70;60;17;;p;;a24x51.6s2.5!786
278220;Stormwraith's Talon;4;70;60;113;;p;;A6T11K0.5e1.1x51.43s2.1
278221;Eventide Blade;4;70;60;m7;;p;;d98h98K1x34.32s2.2!788
278222;Beastbreaker;4;70;60;14;;p;;T7a18x51.58s1.9!789!764
278223;Fang of the Forlorn;4;70;60;m15;;p;;T14P13d61h184x34.12s1.7!790
278224;Yjn'raathma, Sword of the Still Wind;4;70;60;17;;p;;A7T6H1.1x51.54s2.6!791
278227;Dreadmire Hatchet;4;70;60;10;;p;;S12T7x51.48s2.7!792
278228;Halberd of Regret;4;70;60;26;;p;;S17A10T31D11x66.88s2.4G13
278229;Soulrip Staff;4;70;60;210;;p;;T28I19d98h98K2x49.84s3.1!793
278427;Worldspine Maul;4;70;60;25;;p;;S22T32d20h20K1x67s3.5
278447;Sacred Glade Talwar;4;70;60;17;;p;;S10A9T5x51.59s2.2!373
278454;Astralthorn Dagger;4;70;60;m15;;p;;T6d98h98i3x34.12s1.7!820
278461;Secare'alas, Edge of Shattering Skies;4;70;60;115;;p;;T8H1.3x51.25s1.6!823
278477;Sorlandris, Branch of a Thousand Shapes;4;70;60;210;;p;;S17A25T19I16x67.22s2.7!175
278478;Temerabor, Greatsword of Reckoning;4;70;60;28;;p;;S31A9T20x67s3.5!825
278551;Matron's Call;4;70;60;m4;;p;;T9I5P11d61h184x34.35s2.3!837
278555;Deepscar Knucklebreaker;4;70;60;14;;pu;;T5a18K0.5x51.48s2.7!838
278614;Strataspike;4;70;60;26;;p;;A25T14I24K1x67.08s3.6!840
278661;Hexcalibur;4;70;60;28;;p;;S28T20I16L13x67.06s3.4!843
278664;Gallowsbough;4;70;60;210;;p;;T24I32d61h184K1.5x49.85s3.3
278665;Riftbite;4;70;60;10;;p;;x51.67s1.8!844
278668;The Tangleclaw;4;70;60;m13;;p;;T8I8d98h98i3x34.17s2.4!845
278669;Blackmaw Chopper;4;70;60;21;;p;;A32T23I15H1.5x67.12s3.3
278670;Edge of Obsession;4;70;60;115;;p;;A14T6x51.67s1.8!803
278671;Parallax;4;70;60;210;;p;;T27I25d98h98q2m4x49.84s3.2
278678;Drazhuul, Harvester of Empires;4;70;60;26;;p;;S25T16H1.6x67.11s3.8!846
278985;Felbrand;4;70;60;m7;;p;;d61h184K1q1.8x34.17s2.4
278991;Ancient Verdict;4;62;60;25;;;;S20T30D7x58.53s3.4J15
279259;Ironwood Blade;4;65;60;17;;u;;S8T12H1x47.29s2.4
279260;Forest Defender's Axe;4;65;60;21;;;;S18T27d28h28x61.52s3.3
279261;Greenhammer;4;65;60;14;;u;;A8T12H1x47.39s2.3
279392;Glimmer;3;30;;17;;p;;x18.75s2
279393;Frostfall;3;30;;17;;p;;x18.97s2.9
279474;Dustwallow Dirk;3;55;;115;;p;;A6T10x36.47s1.7
279480;Bigger Rock on Bigger Stick;3;47;;25;;p;;S14x41.18s3.4!871
279513;Dream's Divide;4;62;57;m15;;;;T11I7d90h90H1x29.72s1.8
279841;Defender of Dalaran;3;36;;25;;p;;S9T13I9x31.21s3.3
279844;Striking Staff;3;36;;210;;p;;S9T6I14x31.29s3.1
279852;Rock on Stick;3;47;;14;;p;;S4x31.54s2.6!877
279853;Stick No Rock;3;47;;210;;p;;S10P18d33h101p22x30.45s3.3
279857;Kroog's Backscratcher;3;43;38;115;;p;;P7a14x29.17s1.8
279864;Monstrous Cleaver;2;23;;28;;p;;T6a4x15.15s3.3!879
279876;Plaguefang;2;24;;17;;pu;;x12.38s2.1!880
279885;Ceremonial Mallet;3;42;;25;;p;;T15a22x37.22s3.6!311
279886;Sacrificial Sword;3;42;;m7;;p;;T8P5d48h48x18.95s1.9
279887;I'lalai Flayer;3;42;;10;;p;;S4A3T8x28.65s2.6
279895;Ironforge Greathammer;3;18;;25;;p;;x15.97s3.1!103
279908;Crystal-Infused Cleaver;3;62;;10;;p;;S6P9K0.5x40.8s2.5
279910;Beastslayer's Trident;3;62;;26;;p;;A26H1.6x53.03s3.3!886
280012;Talon of Tor'Rel;3;63;58;17;;p;;T5a16w2x41.39s1.8
280018;Hammer of Thundering Hooves;3;63;58;25;;p;;S24T17K1x53.94s3.3
280021;Tooth of the Matriarch;3;63;58;115;;p;;A10K0.5x41.47s1.7J7
280022;Scaleguard Scimitar;3;63;58;17;;p;;T8a14x41.36s2.2
280023;Nanaya's Control Spire;3;63;58;210;;p;;I19d72h72m7i6x40s3.2
280029;Cinderedge Crescent;3;63;58;10;;p;;T10a14K0.5x41.25s2.4
280056;Flameslash Crescent;3;59;54;21;;p;;S19I8H1.5K1x50.56s3.6
280059;Tuskblade Halberd;3;60;55;26;;p;;A14T18e2x51.39s3.6
280068;Bloody Claws of Attack;3;61;56;113;;p;;a8K0.5x40.19s2.6!756
280077;Fist of Revelation;3;57;52;113;;p;;T6P9d41h124H0.6x25s2.2
280080;Claymore of Two Moons;3;57;52;28;;p;;T17x48.87s3.1!893
280082;Staff of Sorrow;3;57;52;210;;p;;I15P21d66h66H1.5x36.25s3.6
280085;Tunnelweb Pincer;3;57;52;115;;p;;A7T8K0.4x37.5s1.6
280206;Abysswalker Greathammer;4;70;60;25;;p;;S27T25x67.08s3.6!895!896
280207;Amalgamation Splitter;4;70;60;10;;p;;A14T9x51.5s2!897
280304;Invisible Dagger;4;1;;115;;p;;x6.75s2
280604;Rage of the Storm;3;40;1;25;;p;;S16T15x35.56s3.6!900
280605;Tidebringer's Claw;3;40;1;m13;;p;;T5d28h86x18.13s2.4!901
280607;Lightning's Grasp;3;40;1;m13;;p;;I6d46h46x18.18s2.2!902
281312;Fallen Dragon's Scepter;3;32;;210;;p;;I11P13d36h36x19.85s3.4
281313;Trusty Sword;3;32;;28;;p;;T12P12x26.67s3.3
281314;Subdued Dragon's Fang;3;32;;115;;p;;A7T2x20.59s1.7
281586;Elderwild Construction Hammer;3;60;1;m4;;p;;T8I10P4d68h68x26.25s2.4
281587;Greatflank Flayer;3;60;1;17;;p;;S5T11D3x39.35s2.3
281588;Nature's Cull;3;60;1;26;;p;;T26a23R115x51.36s3.3
281628;Blade of Bandarion;3;52;;17;2;p;;S5T11x34.5s2
281648;Gul'gash's Greathammer;3;49;44;25;;p;;S19d21x42.78s3.6
281661;Well-Worn Pitchfork;2;38;33;26;;;;S14T3x26.81s3.6
281665;Twilight Forgehammer;3;46;41;14;;p;;x31s2.5!905
281750;Murloc Oracle's Dagger;2;37;32;115;;;;T3P5d18h56x13.06s1.8
282007;Emerald Watcher's Dreamstaff;3;49;44;210;;p;;I19P19d56h56x31.67s3
282014;Twisted Shadow Staff;2;50;45;210;;;;T21W52x28.75s2
282085;Dragonblood Greatsword;3;62;57;28;;p;;S14T26x53s3.5!907
282551;Golem Fist;2;38;33;113;;;;x20.42s2.4!908
282632;Scalding Staff;2;51;46;210;;;;S14x39.58s3.6!911
282639;Emogg's "Crusher";3;21;16;10;;p;;S4T2x14.04s2.6
282700;Shadow Scalper;2;42;37;10;;;;x24.04s2.6!912
282702;Molok's Masher;2;41;36;25;;;;T17x30.14s3.7
282703;Needletooth's Needletooth;2;37;32;115;;;;x19.71s1.7!913
283255;Syndicate Executioner's Slicer;2;38;33;m7;;;;S4A4x20.58s2.6
283462;Bayne's Bite;2;12;7;115;;;;S1x6.56s1.6
284042;Eluvi'tor;4;52;55;m7;;pu;;P8x33.17s1.5!915
284101;Blade of Senseless Slaughter;3;62;57;m7;;p;2130;S11A4T5x40.74s2.7
284157;Ranger Lord's Longsword;2;62;57;17;;;;A9T5x37s2.5
284166;Gnarlpine War Staff;2;13;8;210;;;;S3x8.94s3.3
284177;Sinslayer's Smasher;2;18;13;14;;;;S2x9.04s2.6
284230;Rage Paw;2;53;48;m13;;;;S9x31.54s2.6
284257;Icesworn Decapitator;3;59;54;21;;p;;S17T18d13h13x50.56s3.6Y10
284283;Horn of Antilos;2;52;47;115;;;;T5I6d44h44x20.58s2.6
284286;Battleguard Captain's Sticker;2;13;8;21;;p;;S3x8.92s3.7
284287;Felweaver's Staff;2;13;8;210;;p;;I3d6h6x6.54s2.6
284321;Centaur Raider's Axe;2;11;6;10;;;;A1x6.04s2.4
284386;Whipfang's Skinsearer;3;24;19;115;;p;;x15.59s1.7!922
284459;Dendweller's Hammer;3;31;26;25;;p;;T12R100x25.61s3.3
284667;Flame Seared Sword;3;28;23;17;;;;x17.69s2.6!924
284700;Den Guardian's Crusher;2;27;22;25;;;;a20x18.28s2.9
284702;Slimy Sword;2;25;20;17;;;;T3x12.81s1.6!926
285043;Snarling Fang;2;47;42;115;;;;T6a9x28.06s1.8
285102;Darkmist Dirk;2;42;37;115;;;;T5a8x24.06s1.6!929
285212;Foulmountain Family Hammer;2;29;24;14;;;;T2d4h4x15.23s2.2
285328;Taurenbane's Family Cleaver;3;28;23;21;;p;;T9x22.94s3.4!936
285332;Puncturing Spear;3;24;19;26;;p;;x20.32s3.1!937
285346;Alliance Outrunner's Sword;3;27;22;17;;p;;A5a6x17.14s2.1
285350;Alliance Outrunner Staff;3;26;21;210;;p;;T9P9d28h28x16.2s2.5
286408;Sword of Mourning;3;58;;28;;p;;S22d18h18K1x49.71s3.4
286430;Toofbreaker;3;45;40;14;;p;;S7T5x30.26s1.9!939
286534;Silithid Piercer;2;26;21;115;;;;A3x13.44s1.6!940
286537;Thunderstomp's Horn;2;26;21;14;;;;x13.33s2.1!941
286540;The Skyblade;3;27;22;28;;;;S10T8d6h6x22.36s3.6
286613;King Mosh's Tooth;3;62;57;115;;p;;A11a13x40.63s1.6!70
286641;Cannibal's Cleaver;3;50;45;21;;p;;T19a17x43.47s3.6!165!948
286645;Reforged Atal'ai Spear;3;50;45;26;;p;;S19T14K1x43.42s3.8
286649;Tidebound Dagger;3;40;35;m15;;p;;I7P6O56x17.94s1.7
286650;Pyromancer's Baton;3;40;35;14;;p;;x27.5s2.4!949
286754;Ukta's Conduit;2;14;9;210;;;;T3x9.55s3.3
286755;Helm Splitter;2;13;8;17;;;;S1x6.88s2.4
286977;Sword of the Fallen;3;23;18;28;;;;S6I9x19.71s3.5
286983;Ancient Cleaver;3;33;28;21;;;;S12d14h14x27.78s3.6
286996;City Guard's Tarnished Blade;3;34;29;17;;;;T6d5h5x22.4s2.5
287005;Sword of Dismemberment;3;42;37;28;;;;x37.3s3.7!954
287006;Resurged Axe;3;40;35;10;;;;I7d4x27.31s2.6!955
287015;Supreme Smasher;3;47;42;25;;;;S18T6e1.5x41.18s3.8
287025;Enchantresses' Spire;3;54;49;210;;;;T21I21d62h62x34.58s2.4!956
287034;Grove Subjugator's Blade;3;60;55;115;;;;T6d68h68K1x26.39s1.8
287045;Ancient Mattock;3;61;56;10;;;;T8P8x40.19s2.6!961
287046;Pylon Poker;3;61;56;210;;;;S25P16H1x52.21s3.4
287648;Gilded Blademaster's Greatsword;3;1;1;28;;p;;x5s3.6
288358;Gnoll Greataxe;4;40;;21;;p;;x40.37s2.7
288900;Earthshaker;4;30;1;25;;n;;a11x31.29s3.5!401
288901;Spinal Reaper;4;30;;21;;n;;a15x31.32s3.4!967
288902;Hyperthermically Insulated Lava Dredger;4;30;;25;;n;;T12I11m4x31.21s2.9X7
288903;Shadowstrike;4;30;;26;;n;;x31.29s3.1!402!403
288904;Bonereaver's Edge;4;30;;28;;n;;T7K0.4x31.32s3.4!968
288905;Obsidian Edged Blade;4;30;;28;;n;;S20x31.32s3.4!969
288906;Staff of Dominance;4;30;;210;;n;;T8I17P7d46h46K0.5x23.28s2.9
288907;Gutgore Ripper;4;30;;115;;n;;x23.89s1.8!970
288908;Aurastone Hammer;4;30;;14;;n;;T5I5d46h46m2x15.93s2.7
288909;Perdition's Blade;4;30;;115;;un;;x23.89s1.8!971
288910;Sorcerous Dagger;4;30;;m15;;un;;T4I9d46h46x15.71s1.4
288915;Azuresong Mageblade;4;30;;m7;;n;;T3I6d46h46K0.5x16.04s2.4
289292;Hammer of Bestial Fury;4;35;1;m4;;u;;S7T6R47x27.89s1.9
289294;Thunderfury, Blessed Blade of the Windseeker;5;45;1;17;;pu;;A3T5x33.95s1.9X5J5!497
289295;Sulfuras, Hand of Ragnaros;5;45;1;25;;pu;;S8T8x44.19s3.7X19!406!69
289296;Benediction;4;40;1;210;10;u;;T6I18P7d37h112x30s3G12!972!475
289297;Anathema;4;40;1;210;10;u;;T13I18W40m4x40.5s3G12!973
289302;Quel'Serrar;4;40;;m7;3;u;;x31s2!446
]==],
[17] = [==[
1131;Totem of Infliction;2;25;;h;;p;;!19
1168;Skullflame Shield;4;59;54;s;;;;B40R2256X10G10!21!22
1169;Blackskull Shield;4;46;41;s;;;;T5e1p15B30R1895
1203;Aegis of Stormwind;3;54;49;s;;;;S6T15B33R1867
1204;The Green Tower;4;41;36;s;;;;S7T7B25R1308!23!24
1979;Wall of the Dead;4;50;45;s;;;;S11T15B34R1937!41
1992;Swampchill Fetish;3;38;33;h;;;;O11W11Y5G5
2040;Troll Protector;3;48;43;s;;;;T10b2B27R1676
2565;Rod of Molten Fire;3;35;30;h;;;;F13X6
2879;Antipodean Rod;3;22;17;h;;u;;F6O6
2944;Cursed Eye of Paleth;2;31;26;h;;u;;W10
3651;Veteran Shield;2;15;10;s;;;;S2B5R328
3652;Hunting Buckler;2;14;9;s;;;;T1I1B5R311
3654;Brackwater Shield;2;14;9;s;;;;A1T1B5R311
4290;Dust Bowl;2;18;13;s;;;;S2P2B6R378
4444;Black Husk Shield;2;26;21;s;;;;T3P4B9R511!79
4696;Lapidis Tankard of Tidesippe;3;59;54;h;;;;I5P16!82
4984;Skull of Impending Doom;2;41;;h;;p;;I7!84
5028;Lord Sakrasis' Scepter;2;47;42;h;;;;I6!85
5183;Pulsating Hydra Heart;3;22;17;h;;p;;T2F8
5323;Everglow Lantern;2;25;;h;;p;;P3!93
5443;Gold-plated Buckler;3;22;17;s;;p;;A2T5B10R509!96
6203;Thuggish Shield;2;13;8;s;;;;S1B5R274
6320;Commander's Crest;3;26;21;s;;p;;S5T3p4B12R585
6341;Eerie Stable Lantern;3;21;19;h;;p;;T4G4
6380;Inscribed Buckler;2;18;13;s;;;;I2P2B6R378
6630;Seedcloud Buckler;3;24;19;s;;p;;I5d5h5B11R547
6694;Heart of Agamaggan;3;35;30;s;;p;;T7d5h15B17R757
6725;Marbled Buckler;3;36;;s;;p;;S5A5T5P5B17R776
6803;Prophetic Cane;3;44;;h;;p;;T5I8d6h18
6898;Orb of Soran'ruk;3;25;;h;100;p;;F9W9!118
7002;Arctic Buckler;3;29;;s;;p;;T8P3B13R642Y5
7344;Torch of Holy Flame;2;33;;h;;p;;P5!127
7507;Arcane Orb;2;10;;h;80;p;;P1!134
7508;Ley Orb;2;10;;h;80;p;;P1!134
7515;Celestial Orb;3;40;;h;80;p;;I3d13h13!135
7559;Runic Cane;2;19;14;h;;;;T3
7685;Orb of the Forgotten Seer;3;37;32;h;;p;;d14h14
7726;Aegis of the Scarlet Commander;3;44;39;s;;p;;S7T8B23R1548!140
7747;Vile Protector;3;40;;s;;p;;S6B20R1078!145
7749;Omega Orb;3;40;;h;;p;;d9h9m3
7787;Resplendent Guardian;3;31;26;s;;;;T7b1B14R680
9393;Beacon of Hope;3;38;33;h;;;;P4d8h22
9404;Olaf's All Purpose Shield;3;42;37;s;;p;;T11B22R1287!173
9458;Thermaplugg's Central Core;3;36;31;s;;p;;P3B17R776!186
9608;Shoni's Disarming Tool;2;32;;o0;;p;;P4x16.58s1.9!199
9644;Thermotastic Egg Timer;2;51;;h;;p;;A3P11
10686;Aegis of Battle;2;55;;s;;p;;A6T10B29R1691
10767;Savage Boar's Guard;3;42;37;s;;p;;S11T6B22R1287
10770;Mordresh's Lifeless Skull;3;41;36;h;;p;;P5W16
10835;Crest of Supremacy;3;56;51;s;;p;;S6A6T7I7D5B35R1930
11262;Orb of Lorica;3;44;;h;;p;;I10d6h18
11625;Enthralled Sphere;3;53;48;h;;p;;I9P3d6h6!246
11631;Stoneshell Guard;3;52;47;s;;p;;S7T9B31R1903
11785;Rock Golem Bulwark;3;58;53;s;;p;;T10B36R1994Z10J10
11855;Tork Wrench;2;19;;h;;p;;S2I2
11863;White Bone Shredder;2;52;;o13;;p;;S4A7x31.07s1.4
11904;Spirit of Aquementas;3;56;;h;;p;;d21h21
11915;Shizzle's Drizzle Blocker;2;55;;s;;p;;S13T1B29R1691
11928;Thaurissan's Royal Scepter;3;60;55;h;;p;;T7I6P10d7h22
11935;Magmus Stone;3;58;53;h;;p;;T7d3h9X15
12471;Desertwalker Cane;3;47;42;h;;p;;T8I7d7h20
12602;Draconian Deflector;3;63;58;s;;p;;T7D10B40R2153X8
12939;Dal'Rend's Tribal Guardian;3;63;58;o7;;p;41;D7R100x41.39s1.8
12997;Redbeard Crest;3;24;19;s;;;;S6T3B11R547
13029;Umbral Crystal;3;43;38;h;;;;T5W17
13030;Basilisk Bone;3;51;46;h;;;;X6Y6Z6G6J6
13031;Orb of Mistmantle;3;28;23;h;;;;P4h9W6
13079;Shield of Thorsen;3;30;25;s;;;;S7B14R711
13081;Skullance Shield;3;38;33;s;;;;S8A4T5B19R814
13082;Mountainside Buckler;3;46;41;s;;;;I5P12B25R1612
13083;Garrett Family Crest;3;62;57;s;;;;A5I4P17B39R2121
13205;Rhombeard Protector;3;61;56;s;;p;;I14P7d12h12B38R2089
13243;Argent Defender;3;62;;s;;p;;T11B39R2121!331
13245;Kresh's Back;3;23;18;s;;p;;D5B10R528
13261;Globe of D'sak;3;59;54;h;;p;;T5I11W14G4
13353;Book of the Dead;4;63;58;h;;p;;T8I15P10W16!338
13375;Crest of Retribution;3;60;55;s;;p;;S14b1.2B38R2057!340
13385;Tome of Knowledge;3;61;56;h;;p;;S8A8T8I8!156
13399;Gargoyle Shredder Talons;3;62;57;o13;;p;;x40.83s1.8!343
13524;Skull of Burning Shadows;3;62;57;h;;p;;H1X10G10
13529;Husk of Nerub'enkan;3;61;56;s;;p;;T10D2B38R2089J15
14002;Darrowshire Strongguard;3;63;;s;;p;;T8D5B40R2153Y10J10
14528;Rattlecage Buckler;3;62;57;s;;p;;T7I12d5h15B39R2121G7
14777;Ravager's Shield;2;44;39;s;;;;S3I7P6B20R1380
14780;Khan's Buckler;2;49;44;s;;;;A3T5I9B23R1521
14790;Protector Buckler;2;54;49;s;;;;A3I10P5B28R1663
14842;Tyrant's Shield;2;48;43;s;;;;S9T5B23R1493
15107;Orb of Noh'Orahil;3;40;;h;100;p;;I5F14!378
15108;Orb of Dar'Orahil;3;40;;h;100;p;;I5W14!378
15805;Penelope's Rose;3;61;;h;;p;;I11P10d7h22
15857;Magebane Scion;3;60;;h;;p;;X10Y10Z10
15866;Veildust Medicine Bag;2;15;;h;400;p;;I1P1!383
15892;Slayer's Shield;2;32;27;s;;;;S6A3B12R611
15894;Bristlebark Buckler;2;25;20;s;;;;A2I4B9R495
15925;Journeyman's Stave;2;10;5;h;;;;T1
15926;Spellbinder Orb;2;17;12;h;;;;I3
15944;Ancestral Orb;2;12;7;h;;;;I1
15947;Sanguine Star;2;28;23;h;;;;T4P4
15963;Stonecloth Branch;2;39;34;h;;;;S3T8
15967;Highborne Star;2;59;54;h;;;;A3T6I11
16768;Furbolg Medicine Pouch;2;52;;h;;p;;T10!397
16887;Witch's Finger;3;32;;h;;p;;T4I8
16998;Sacred Protector;3;62;;s;;p;;T15I10B39R2121
17067;Ancient Cornerstone Grimoire;4;70;60;h;;p;;T8I14P7d21h21!338
17508;Forcestone Buckler;3;40;;s;;p;;T4P8d6h18B20R1078
17718;Gizlock's Hypertech Buckler;3;53;48;s;;p;;I10d5h13m4B32R1835
17737;Cloud Stone;3;53;48;h;;p;;I8H0.8Z10
17738;Claw of Celebras;3;52;47;o13;;p;;x34.44s1.8!418
18168;Force Reactive Disk;4;65;60;s;;;;T11B44R2548!435;Engineering (300)
18202;Eskhandar's Left Claw;4;70;60;o13;;p;261;S7A9x51.67s1.5!436
18303;Nimble Buckler;2;58;53;s;;p;;A9b2B32R1776
18316;Obsidian Bauble;3;58;53;h;;p;;I9d15h15K0.5
18352;Petrified Bark Shield;3;61;56;s;;p;;B38R2089J10
18392;Distracting Dagger;3;62;57;o15;;p;;A3e0.5x40.77s1.3!272
18425;Kreeg's Mug;3;60;55;h;;p;;T10P6!458
18485;Observer's Shield;3;61;56;s;;p;;T7I14H1B38R2089
18499;Barrier Shield;3;62;57;s;;p;;b2B39R2121
18523;Brightly Glowing Stone;3;63;58;h;;p;;T14d10h29
18535;Milli's Shield;3;59;;s;;p;;T7d5h15p15B37R2116
18536;Milli's Lexicon;3;59;;h;;p;;d11h11m6
18602;Tome of Sacrifice;3;60;;h;100;pu;;T12W13p12
18673;Avalanchion's Stony Hide;3;60;55;s;;;;T16B38R2057
18695;Spellbound Tome;3;62;57;h;;p;;T6I16i2
18696;Intricately Runed Shield;3;62;57;s;;p;;T8d6h6B39R2121
18756;Dreadguard's Protector;3;62;57;s;;p;;S18T5B39R2121
18762;Shard of the Green Flame;3;54;;h;;p;;T12F16
18825;Grand Marshal's Aegis;4;78;60;s;;p;;S10T23B55R2929!489
18826;High Warlord's Shield Wall;4;78;60;s;;p;;S10T23B55R2929!489
18847;Grand Marshal's Left Hand Blade;4;78;60;o13;;p;;T7a28K1x59.48s2.9
18848;High Warlord's Left Claw;4;78;60;o13;;p;;T7a28K1x59.48s2.9
19308;Tome of Arcane Domination;4;60;55;h;;pu;;C31m3;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19309;Tome of Shadow Force;4;60;55;h;;pu;;T7W31;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19310;Tome of the Ice Lord;4;60;55;h;;pu;;I8O31;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19311;Tome of Fiery Arcana;4;60;55;h;;pu;;F37;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19312;Lei of the Lifegiver;4;60;55;h;;pu;;T11d12h37m5;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19315;Therazane's Touch;4;60;55;h;;pu;;d29h29;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19321;The Immovable Object;4;60;60;s;;pu;;T14B41R2291;Stormpike Guard - Exalted, Frostwolf Clan - Exalted
19366;Master Dragonslayer's Orb;4;83;60;h;;p;;T10I14d28h28
19989;Tome of Devouring Shadows;3;52;;h;;pn;;W20J6
20005;Devilsaur Claws;3;52;;o13;;pn;;A4x34.5s2!550
20502;Ironbark Shield;3;52;;s;;pn;;T6K1B31R1803
21185;Earthcalm Orb;4;62;;h;;p;;I10d6h18m8
21269;Blessed Qiraji Bulwark;4;79;60;s;;pu;;T20D8b3B55R2964
21597;Royal Scepter of Vek'lor;4;81;60;h;;p;;T10I9d20h20H1K1
21610;Wormscale Blocker;4;81;60;s;;p;;T10I13d12h35m6B57R3035
22198;Jagged Obsidian Shield;4;70;60;s;;;;b2B48R2645U5!590
22206;Bouquet of Red Roses;2;1;;h;;pu;;!591
22253;Tome of the Lost;3;63;58;h;;p;;T8I7d18h18
22319;Tome of Divine Right;3;61;56;h;;p;;T6I6d9h26m4
22329;Scepter of Interminable Focus;3;63;58;h;;p;;I8P8H0.5K1
22336;Draconian Aegis of the Legion;3;63;58;s;;p;;T7d18h18B40R2153!597
23452;Grand Marshal's Tome of Power;4;78;60;h;;p;;T17I16d20h20
23453;Grand Marshal's Tome of Restoration;4;78;60;h;;p;;T14I14P14h31
23468;High Warlord's Tome of Destruction;4;78;60;h;;p;;T17I16d20h20
23469;High Warlord's Tome of Mending;4;78;60;h;;p;;T14I14P14h31
249394;Orb of Mystic Insight;3;30;25;h;;p;;I6d7h7
249395;Orb of Souls;3;30;25;h;;p;;P6d4h13
249455;Truesilver Conduit;3;50;45;h;;p;;T8I8d10h10
249456;Twisting Essence Jar;3;50;45;h;;p;;T8P8d6h19
260210;A Bigger Shield;3;56;;s;;p;;A7T7D4B35R1930
271213;Mirror of Rath'mael;3;24;19;s;;p;;S5b1B11R547
271805;Thrice-Damned Effigy;3;42;35;h;;p;;T2I4P7
271932;Insurgent's Manifesto;3;63;58;h;;p;;T17I7d8h8;Theramore Expeditionary Force - Revered
271933;Insurgent's Manifesto;3;53;48;h;;p;;T14I6d5h5;Theramore Expeditionary Force - Revered
271934;Insurgent's Manifesto;3;43;38;h;;p;;T12I5d4h4;Theramore Expeditionary Force - Revered
271935;Insurgent's Manifesto;3;33;28;h;;p;;T8I4d2h2;Theramore Expeditionary Force - Revered
272087;Tome of the Darkspear Prophecy;3;63;58;h;;p;;T17I7d8h8;Darkspear Raiders - Revered
272088;Tome of the Darkspear Prophecy;3;53;48;h;;p;;T14I6d5h5;Darkspear Raiders - Revered
272089;Tome of the Darkspear Prophecy;3;43;38;h;;p;;T12I5d4h4;Darkspear Raiders - Revered
272090;Tome of the Darkspear Prophecy;3;33;28;h;;p;;T8I4d2h2;Darkspear Raiders - Revered
272591;Premier High Warlord's Shield Wall;4;68;60;s;;p;;S11T19B47R2575!489;Grand Marshal / High Warlord (Rank 14)
272598;Premier High Warlord's Left Claw;4;68;60;o13;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
272685;Premier High Warlord's Tome of Destruction;4;68;60;h;;p;;T19I12d15h15;Grand Marshal / High Warlord (Rank 14)
272686;Premier High Warlord's Tome of Mending;4;68;60;h;;p;;T12I12P12d6h18;Grand Marshal / High Warlord (Rank 14)
272838;Premier Grand Marshal's Aegis;4;68;60;s;;p;;S11T19B47R2575!489;Grand Marshal / High Warlord (Rank 14)
272845;Premier Grand Marshal's Left Hand Blade;4;68;60;o13;;p;;T14a21K0.5x49.66s2.9;Grand Marshal / High Warlord (Rank 14)
273027;Raptor's Gaze;3;31;26;h;;p;;T4I4d8h8
273052;Ponderous Orb;3;35;30;h;;p;;I2P8d4h11
273055;Bonepile Gaze;3;33;28;s;;p;;S5T5B15R718
273137;Skum's Bucket;3;22;17;h;;p;;T3d3h10!705
273811;Repurposed Rack;3;30;25;s;;p;;S6d7h7B14R661
274043;Irradiated Shield;3;34;29;s;;p;;P9N14B16R738
274290;Painwalker Buckler;3;34;29;s;;p;;T6d5h13B16R738!725
274417;Barkskin Baubles;3;58;53;h;;p;;T10P10d7h22;Barkskin Burrow - Revered
274418;Burrow Barricade;3;58;53;s;;p;;T15B36R2076;Barkskin Burrow - Revered
274608;Maw of Min'loth;3;42;37;s;;p;;T8B22R1287!734
274652;Wall of Water;3;48;43;s;;p;;d14h14m3B27R1676
274743;Defective Samophlange;3;25;20;h;;p;;I5P5;Ratchet - Honored
275630;Depleted Eye of Influence;2;58;;h;;p;;d12h12!752
275649;Bramblebark Barrier;2;59;;s;;p;;S6T7B33R1805!755
275671;Field Agent Beverage;2;59;;h;;p;;P4!757!758
275864;Putridus Wall;3;50;45;s;;p;;T10D5B29R1739J8
276204;Thrash's Trash;3;45;40;s;;p;;T5d14h5B24R1580;Powderfuse - Honored
276334;Hand-Hewn Buckler;2;57;;s;;p;;T9d11h11B31R1748
276456;Plague Defiled Buckler;3;60;55;s;;p;;T8d13h13B38R2057J10
276754;Sunderbark Vigil;3;55;;s;;p;;T12d6h18m3B34R1898
276879;Backroom Bulwark;3;56;51;s;;p;;T12P8d6h18B35R1930
276897;A Lesson in Destruction;3;38;1;h;;p;;T8P6d6h6
276898;Salve and Salvation;3;38;1;h;;p;;P9d3h9R50
277257;Raven Hill Crest;3;29;;s;;p;;p5B13R718
277258;Crest of Elucidation;3;45;40;s;;p;;P12d4h11B24R1580
277259;Fermented Restoration Potion;3;45;40;h;;p;;T12P5
277260;Researcher's Night Light;3;45;40;h;;p;;T12F7
278157;Premier Grand Marshal's Tome of Restoration;4;68;60;h;;p;;T12I12P12d6h18;Grand Marshal / High Warlord (Rank 14)
278158;Premier Grand Marshal's Tome of Power;4;68;60;h;;p;;T19I12d15h15;Grand Marshal / High Warlord (Rank 14)
278216;Bulwark of Lost Seasons;4;70;60;s;;p;;T13D8B48R2645!784
278405;Despair's End;4;70;60;h;;p;;T15I13d11h33
278468;Premier Grand Marshal's Barricade;4;68;60;s;;p;;T19I12d6h18B47R2575;Grand Marshal / High Warlord (Rank 14)
278469;Premier High Warlord's Barricade;4;68;60;s;;p;;T19I12d6h18B47R2575;Grand Marshal / High Warlord (Rank 14)
278658;Crystalline Rampart;4;70;60;s;;p;;T11I11d19h19H1B48R2645
278992;Barrow Bastion;4;65;60;s;;p;;T15D6g1B44R2468J10
279262;Evergreen Shield;4;65;60;s;;;;T16d8h23K1B44R2468
279831;Fatebound Buckler;3;55;;s;;p;;S8A5T9B34R1898
279880;Ancient Voodoo Pouch;3;42;;h;;p;;I9d5!114
279912;Faintly Glowing Orb;3;62;;h;;p;;T13P8d11h11
280014;Raptorscale Bulwark;3;63;58;s;;p;;S12y0.6B40R2153J10
280063;Bloodfur Bulwark;3;60;55;s;;p;;T10b2B38R2057
280696;Elementalist's Guard;3;40;1;s;;p;;T9I6m2B20R1078
281291;Mathystra Channeling Orb;3;21;;h;;p;;T3I5
281292;Onu's Patience;3;21;;h;;p;;T3P5
281637;Antique Bulwark;3;58;;s;;p;;T13D8B36R1994
281650;Dragonscale Buckler;3;43;38;s;;p;;T9D3B23R1410X7
282555;Shadowforge Shield;2;42;37;s;;;;T7d8h8B18R1148
282706;Rotting Meat;3;44;39;h;;p;;T12d8
284228;Vial of Vile Liquid;2;56;51;h;;;;I13K0.5
285344;Guard Captain's Barrier;3;29;24;s;;p;;S6D4B13R642
285348;Alliance Outrunner Healing Rod;3;26;21;h;;p;;d4h12p8
286541;Bael'dun Tankard;2;27;22;h;;;;T3P4!942
286982;Unearthed Barrier;3;32;27;s;;;;T8B15R699!951
287016;Shadow-Seer Orb;3;45;40;h;;;;T9W13
288916;Drillborer Disk;4;30;;s;;n;;T5b1B17R747!249
288917;Fire Runed Grimoire;4;30;;h;;n;;T6I10d5h5
288918;Malistar's Defender;4;30;;s;;n;;T4I5m4B17R747
]==],
[18] = [==[
2098;Double-barreled Shotgun;3;27;22;3;;;;S3A3x13.26s2.3
2099;Dwarven Hand Cannon;4;58;53;3;;;;x32.76s2.9!46
2100;Precisely Calibrated Boomstick;4;48;43;3;;;;A7K0.5x27.78s2.7
2824;Hurricane;4;53;48;2;;;;x30.37s2.7!58
2825;Bow of Searing Arrows;4;42;37;2;;;;x25s2.7!59
3021;Ranger Bow;3;25;20;2;;;;A1x12.59s2.7
3036;Heavy Shortbow;2;15;10;2;;;;S1x6s2.5
3039;Short Ash Bow;2;23;18;2;;;;P2x9.21s1.9
3040;Hunter's Muzzle Loader;2;19;14;3;;;;r5x7.5s1.8
3078;Naga Heartpiercer;3;27;22;2;;p;;x13.33s2.4!64
4127;Shrapnel Blaster;2;40;;3;;p;;A4I3x17.37s1.9
4362;Rough Boomstick;2;10;5;3;;;;T1x4.13s2.3
4372;Lovingly Crafted Boomstick;2;24;19;3;;;;P3x9.72s1.8
4379;Silver-plated Shotgun;2;26;21;3;;;;T3x10.37s2.7
4383;Moonsight Rifle;2;29;24;3;;;;H0.3x11.76s1.7
4577;Compact Shotgun;2;13;8;3;;;;T1x5.25s2
5071;Shadow Wand;2;14;9;19;;;;W1x10.36s1.4
5198;Cookie's Stirring Rod;3;22;17;19;;p;;x22.31s1.3!90
5243;Firebelcher;3;23;18;19;;p;;x23.24s1.7!92
6315;Steelarrow Crossbow;2;27;22;18;;;;A3x10.88s3.4
6469;Venomstrike;3;24;19;2;;p;;x12.08s2.4!108
6696;Nightstalker Bow;3;34;29;2;;p;;A3x17.06s1.7G5
7001;Gravestone Scepter;3;29;;19;;p;;P3W6x29s1.5
7513;Ragefire Wand;3;40;;19;80;p;;I3F9x37.14s1.4
7514;Icefury Wand;3;40;;19;80;p;;I3O9x37.19s1.6
7708;Necrotic Wand;3;35;30;19;;p;;d3h9x33.21s1.4G4
7729;Chesterfall Musket;3;33;28;3;;;;T6x16.52s2.3
8180;Hunting Bow;2;11;6;2;;;;x4.62s2.6!154
8183;Precision Bow;2;27;22;2;;;;H0.3x10.96s2.6
8186;Dire Wand;2;26;21;19;;;;T3x20.29s1.7
9381;Earthen Rod;3;38;33;19;;;;d3h9x35.59s1.7J5
9412;Galgann's Fireblaster;3;47;42;3;;p;;x24.62s2.6!174
9422;Shadowforge Bushmaster;3;43;38;3;;;;x22.76s2.9G8
9426;Monolithic Bow;3;41;36;2;;;;S6A3x21.85s2.7
9456;Glass Shooter;3;35;30;3;;p;;a12x17.93s2.9
9483;Flaming Incinerator;3;49;44;19;;;;x47.22s1.8X6!194
9487;Hi-Tech Supergun;3;29;24;3;;;;D3x14.35s2.3
9489;Gyromatic Icemaker;3;31;26;19;;p;;x30.36s1.4Y5
9654;Cairnstone Sliver;2;50;;19;;p;;I5P5x41.39s1.8
10510;Mithril Heavy-bore Rifle;2;44;39;3;;;;r14x20.17s2.9
10567;Quillshooter;3;38;33;2;;;;x20.18s2.8!209
10572;Freezing Shard;3;39;34;19;80;;;O10x35.77s1.3
10624;Stinging Bow;3;47;42;2;;;;S3a14x24.52s2.1
10766;Plaguerot Sprig;3;42;37;19;;p;;d6h6x39.38s1.6G5
10836;Rod of Corrosion;3;56;51;19;;p;;x55s1.3J10
11263;Nether Force Wand;3;40;;19;80;p;;I3C9x37.33s1.5
11287;Lesser Magic Wand;2;15;5;19;;;;d1h1x11.33s1.5
11288;Greater Magic Wand;2;23;13;19;;;;d2h2x17.5s1.8
11303;Fine Shortbow;2;16;11;2;;;;A1x6.18s1.7
11304;Fine Longbow;2;19;14;2;;;;a4x7.41s2.7
11628;Houndmaster's Bow;3;53;48;2;;p;;S3a12x27.22s1.8!247
11629;Houndmaster's Rifle;3;53;48;3;;p;;A3a12x27.39s2.3!247
11748;Pyric Caduceus;3;53;48;19;;p;;P3F13x52.5s1.8
11860;Charged Lightning Rod;2;46;;19;;p;;I4d5h5x37.33s1.5
12605;Serpentine Skuller;3;60;51;19;;p;;i2x59.64s1.4G9
12651;Blackcrow;3;59;54;18;;p;;A3H0.9x30.31s3.2
12653;Riphook;3;59;54;2;;p;;a22x30.23s2.2
12984;Skycaller;3;21;16;19;;;;C6x21.56s1.6
13004;Torch of Austen;3;58;53;19;;;;x56.79s1.4X10
13019;Harpyclaw Short Bow;3;32;27;2;;;;I4x16.11s1.8!312
13020;Skystriker Bow;3;39;34;2;;;;A5I5x20.71s2.1
13021;Needle Threader;3;47;42;2;;;;T6P4x24.5s2
13022;Gryphonwing Long Bow;3;55;50;2;;;;A8T4x28.33s2.7
13023;Eaglehorn Long Bow;3;63;58;2;;;;A10T4x32.22s1.8
13037;Crystalpine Stinger;3;32;27;18;;;;A4I4x15.89s2.8
13038;Swiftwind;3;40;35;18;;;;A7x21.25s2
13039;Skull Splitting Crossbow;3;48;43;18;;;;S3a14x25.19s2.6
13040;Heartseeking Crossbow;3;56;51;18;;;;A9T4x28.87s3.1!315
13062;Thunderwood;3;27;22;19;;;;d6h6x27.11s1.9
13063;Starfaller;3;34;29;19;;;;I4C6x32.86s1.4
13064;Jaina's Firestarter;3;42;37;19;;;;I6P3x39.38s1.6
13065;Wand of Allistarj;3;50;45;19;;;;x48.42s1.9Z9
13136;Lil Timmy's Peashooter;3;21;16;3;;;;A4x10.96s2.6
13137;Ironweaver;3;34;29;3;;;;T4D3x17.31s2.6
13138;The Silencer;3;42;37;3;;;;a14x22.32s2.8
13139;Guttbuster;3;50;45;3;;;;S3A8x26.11s2.7
13146;Shell Launcher Shotgun;3;58;53;3;;;;x29.78s2.3!322
13173;Flightblade Throwing Axe;3;60;55;16;;p;;S9P6x35.45s2.2
13380;Willey's Portable Howitzer;3;61;56;3;;p;;T9a10x31.21s2.9
13396;Skul's Ghastly Touch;3;60;55;19;;p;;W14x59.72s1.8G3
13474;Farmer Dalson's Shotgun;2;56;;3;;p;;T8x25.79s1.9
13534;Banshee Finger;3;60;55;19;;p;;m1i1x59.74s1.9Y10
13938;Bonecreeper Stylus;3;62;57;19;;p;;I5d11h11x62.63s1.9
15284;Long Battle Bow;2;29;24;2;;;;S3x11.82s2.2
15286;Long Redwood Bow;2;35;30;2;;;;T4x14.29s2.8
15322;Smoothbore Gun;2;39;34;3;;;;P5x16.6s2.5
16004;Dark Iron Rifle;3;55;50;3;;;;x28.33s2.7!386
16007;Flawless Arcanite Rifle;3;61;56;3;;;;T9r10x31.17s3
16622;Thornflinger;2;57;;2;;p;;A8x26.61s2.8
16789;Captain Rackmore's Tiller;2;36;;19;;p;;P3d2h6x29.67s1.5
16996;Gorewood Bow;3;62;;2;;p;;S2A3T9x31.8s2.5
16997;Stormrager;3;62;;19;;p;;T8I5x62.69s1.3
17717;Megashot Rifle;3;53;48;3;;p;;r19x27.4s2.5Z5
17745;Noxious Shooter;3;51;46;19;;p;;T5d5h5x50s1.6J5
17753;Verdant Keeper's Aim;3;53;;2;;p;;x27.32s2.8!422
18282;Core Marksman Rifle;4;65;60;3;;;;r22H1x36.8s2.5
18301;Lethtendris's Wand;3;58;53;19;;p;;d9h9x56.76s1.7Z5
18323;Satyr's Bow;3;58;53;2;;p;;a4H1x29.79s2.4!98
18338;Wand of Arcane Potency;3;59;54;19;;;;C16x58.44s1.6
18388;Stoneshatter;3;62;57;18;;p;;x31.72s2.9!423!452
18483;Mana Channeling Wand;3;61;56;19;;p;;m2x60.94s1.6!466
18680;Ancient Bone Bow;3;61;56;2;;p;;A11x31.25s2.8
18713;Rhok'delar, Longbow of the Ancient Keepers;4;75;60;2;4;pu;;r17K1x43.97s2.9
18729;Screeching Bow;3;60;55;2;;p;;T4x30.65s2.3G10
18738;Carapace Spine Crossbow;3;61;56;18;;p;;A5T9x31.21s3.3
18755;Xorothian Firestick;3;62;57;3;;p;;A4T4x31.73s2.6G4!485
18761;Oblivion's Touch;3;62;57;19;;p;;I7d9h9x62.5s1.8
18833;Grand Marshal's Bullseye;4;78;60;2;;p;;T7r36x46.11s1.8
18835;High Warlord's Recurve;4;78;60;2;;p;;T7r36x46.11s1.8
18836;Grand Marshal's Repeater;4;78;60;18;;p;;T7r36x46.38s2.9
18837;High Warlord's Crossbow;4;78;60;18;;p;;T7r36x46.38s2.9
18855;Grand Marshal's Hand Cannon;4;78;60;3;;p;;T7r36x46.38s2.9
18860;High Warlord's Street Sweeper;4;78;60;3;;p;;T7r36x46.38s2.9
19107;Bloodseeker;3;63;;18;;p;;S8A7x32.27s3.3
19108;Wand of Biting Cold;3;63;;19;;p;;O16x64s1.5
19558;Outrider's Bow;3;63;58;2;;p;;A4T10x32.29s2.4;Warsong Outriders - Revered
19559;Outrider's Bow;3;53;48;2;;p;;A3T8x27.5s2.4;Warsong Outriders - Revered
19560;Outrider's Bow;3;43;38;2;;p;;A3T6x22.71s2.4;Warsong Outriders - Revered
19561;Outrider's Bow;3;33;28;2;;p;;A2T5x16.67s2.4;Warsong Outriders - Revered
19562;Outrunner's Bow;3;63;58;2;;p;;A4T10x32.29s2.4;Silverwing Sentinels - Revered
19563;Outrunner's Bow;3;53;48;2;;p;;A3T8x27.5s2.4;Silverwing Sentinels - Revered
19564;Outrunner's Bow;3;43;38;2;;p;;A3T6x22.71s2.4;Silverwing Sentinels - Revered
19565;Outrunner's Bow;3;33;28;2;;p;;A2T5x16.67s2.4;Silverwing Sentinels - Revered
20082;Woestave;3;52;;19;;p;;T3W11x51.32s1.9
20086;Dusksteel Throwing Knife;2;52;;16;;p;;A7x27.78s1.8
20368;Bland Bow of Steadiness;3;60;60;2;;pn;;x30.67s1.5
20437;Outrider's Bow;3;23;18;2;;p;;A2T3x11.67s2.4;Warsong Outriders - Revered
20438;Outrunner's Bow;3;23;18;2;;p;;A2T3x11.67s2.4;Silverwing Sentinels - Revered
21135;Assassin's Throwing Axe;3;63;58;16;;pn;;A11x37.33s3
21272;Blessed Qiraji Musket;4;79;60;3;;pu;;T10r31x47.31s2.6
21616;Huhuran's Stinger;4;78;60;2;;p;;A18x46.3s2.7
22254;Wand of Eternal Light;3;57;52;19;;p;;I6d3h9m2x55.67s1.5
22318;Malgen's Long Bow;3;61;56;2;;p;;T4a18x31.21s2.9
22345;Totem of Tides;3;62;57;t;;p;;!598
22347;Fahrad's Reloading Repeater;3;65;;18;;p;;A4H1x33.28s3.2
22395;Totem of Rage;3;57;52;t;;p;;!599
22396;Totem of Life;4;78;60;t;;pu;;!600
22397;Idol of Ferocity;3;57;52;i;;p;;!601
22398;Idol of Rejuvenation;3;62;57;i;;p;;!602
22399;Idol of Health;4;78;60;i;;pu;;!603
22400;Libram of Truth;3;57;52;b;;p;;!604
22401;Libram of Hope;3;62;57;b;;p;;!605
22402;Libram of Grace;4;78;60;b;;pu;;!606
22408;Ritssyn's Wand of Bad Mojo;3;63;58;19;;p;;T5d11h11x63.85s1.3
22656;The Purifier;4;60;;3;;p;;K1x33.83s3
23004;Idol of Longevity;4;83;60;i;;pu;;!616
23005;Totem of Flowing Water;4;83;60;t;;pu;;!617
23006;Libram of Light;4;83;60;b;;pu;;!618
23197;Idol of the Moon;3;65;60;i;;u;;!626
23198;Idol of Brutality;3;65;60;i;;p;;!627
23199;Totem of the Storm;3;65;60;t;;u;;!628
23200;Totem of Sustaining;3;65;60;t;;p;;!629
23201;Libram of Divinity;3;65;60;b;;p;;!630
23203;Libram of Fervor;3;65;60;b;;u;;!631
23557;Larvae of the Great Worm;4;81;60;3;;p;;a18K1x49.17s3
249232;Lesser Eternal Wand;2;54;49;19;;;;d8h8x45.75s2
249234;Dreambough Wand;2;48;43;19;;;;d7h7x39.17s1.8
249385;Brilliant Wand;3;60;55;19;;p;;I7d9h9x59.58s1.2
249396;Mystic Mushroom;3;25;20;i;400;p;;!638
249397;Tenets of the Silver Hand;3;25;20;b;2;p;;!639
249398;Polished Driftwood Icon;3;25;20;t;40;p;;!640
249441;Talons of Wrath;3;45;40;i;400;p;;!641
249442;Libram of Invocation;3;45;40;b;;p;;!642
249443;Totem of Ancestral Protection;3;45;40;t;;p;;!643
263411;Idol of Shifting Tides;2;16;;i;400;p;;!659
263412;Totem of Charged Flames;2;10;;t;40;p;;!660
263435;Mark of Urs'endris;2;10;;i;400;p;;!661
263436;Firestorm Totem;2;10;;t;40;p;;!662
270106;Vicious Throwing Stars;2;50;;16;;p;;S5A5x26.67s1.8
272427;Howling Idol;3;65;60;i;;p;;!678
272428;Enraged Idol;3;65;60;i;;p;;!679
272429;Idol of Synthesis;3;65;60;i;;p;;!680
272430;Swarming Idol;3;65;60;i;;p;;!681
272431;Tidal Totem;3;65;60;t;;p;;!682
272432;Totem of the Maelstrom;3;65;60;t;;p;;!683
272433;Burning Totem;3;65;60;t;;p;;!684
272434;Sentinel's Libram;3;65;60;b;;p;;!685
272435;Libram of Law;3;65;60;b;;p;;!686
272436;Libram of Economy;3;65;60;b;;p;;!687
272594;Premier High Warlord's Recurve;4;68;60;2;;p;;T10a20x38.61s1.8;Grand Marshal / High Warlord (Rank 14)
272595;Premier High Warlord's Crossbow;4;68;60;18;;p;;T10a20x38.79s2.9;Grand Marshal / High Warlord (Rank 14)
272599;Premier High Warlord's Street Sweeper;4;68;60;3;;p;;T10a20x38.79s2.9;Grand Marshal / High Warlord (Rank 14)
272841;Premier Grand Marshal's Bullseye;4;68;60;2;;p;;T10a20x38.61s1.8;Grand Marshal / High Warlord (Rank 14)
272842;Premier Grand Marshal's Repeater;4;68;60;18;;p;;T10a20x38.79s2.9;Grand Marshal / High Warlord (Rank 14)
272846;Premier Grand Marshal's Hand Cannon;4;68;60;3;;p;;T10a20x38.79s2.9;Grand Marshal / High Warlord (Rank 14)
272999;Barbaric Crossbow;3;18;13;18;;p;;x9.5s2!695
273029;Golemsight Long Gun;3;33;28;3;;p;;A6x16.6s2.5
273033;Gravespike Repeater;3;31;26;18;;p;;a8x15.43s2.3!270
273043;Wand of Mana Concentration;3;32;27;19;;p;;I4m2x31.18s1.7
273829;Concealed Hand Crossbow;3;31;26;18;;p;;r12x15.25s2
273843;Fallenroot Longbow;3;28;23;2;;p;;A2T4x13.86s2.2
274084;Quilboar Blaster;3;36;;3;;p;;A4P4x18.57s2.8
274092;Sharpened Cutlery;3;26;19;16;;p;;w1x14.72s1.8
274160;Quilrager Throwing Axe;3;36;31;16;;p;;S4R40x21.67s1.8
274292;Houndmaster Boomerang;3;36;31;16;;p;;T4a4x21.67s1.8!32
274293;Spellsever Crossbow;3;39;34;18;;p;;a8x20.83s2.4!726
274425;White Obsidian Wand;3;44;39;19;;p;;d6h6x41.47s1.7!728
274604;Frosty Blunderbuss;3;40;35;3;;p;;T4a10x21.25s2.8
274643;Gutcutter Hatchet;3;48;43;16;;p;;T6a12x29s2
274646;Arch of the Covenant;3;47;42;2;;p;;A5x24.62s2.6J6
274655;Peacekeeper Wand;3;48;43;19;;p;;d4h4m3x45.53s1.9
274748;Booty Bay Bruiser's Buckshot;3;35;30;3;;p;;T3a9x18.04s2.8;Booty Bay - Honored
275040;Head-Harvest Crossbow;2;45;;18;;p;;A3a6x20.93s2.7!595
275296;Deadwood Boomstick;2;58;;3;;p;;T6a8x26.83s3!694
275439;Blunderflame Bone Bow;2;57;;2;;p;;x26.61s2.8!750
275441;Cremation Longbow;2;57;;2;;p;;x26.61s2.8!751
275837;Felflick's Fire Flicker;2;58;;19;;p;;d8h8i1x51.25s2.4
276332;Abigail's Hope;2;57;;18;;p;;S5T6x26.48s2.7
276735;Tidesong Wand;3;52;47;19;;p;;T3I4K0.5x51s2
277254;Truthseeker's Bow;3;45;40;2;;p;;A7T3x23.75s2.8
278219;Featherstorm Longbow;4;70;60;2;;p;;x40.17s2.9!787
278226;Wand of Forgotten Wails;4;70;60;19;;p;;T5I7d14h14x85.5s2
278260;Wraithfang Knives;4;70;60;16;;p;;T7a10H1.1x46.39s1.8!484
278278;Libram of the Wild Sky;4;70;60;b;;p;;!807
278305;Wand of Pale Light;4;70;60;19;;p;;T11d8h24x85.29s1.7
278440;Totem of The Undergrove;4;68;60;t;;p;;!818
278460;Idol of the Wild Court;4;70;60;i;;p;;!822
278540;Starlight Throwing Knives;4;70;60;16;;p;;S10D4x46.56s1.6!720
278666;Crystalstring Hornbow;4;70;60;2;;p;;T6a14H1.1x40.19s2.7
278667;Sorrow's Reflection;4;70;60;19;;p;;T4d8h24K0.5x85.56s1.8
278957;Buriza-Do Kyanon;4;70;60;18;;p;;A8x40.16s3.1!857
278963;Totem of Elders;4;65;60;t;;p;;!859
278969;Idol of Primal Attraction;4;70;60;i;;p;;!861
279246;Torch of Light;4;65;60;19;;;;P11d6h17x76.76s1.7
279247;Steadfast Libram;4;65;60;b;;;;!866
279248;Libram of Infusion;4;65;60;b;;;;!867
279249;Totem of Urgency;4;65;60;t;;;;!868
279250;Idol of Swiftness;4;65;60;i;;;;!869
279251;Idol of the Ursine Twins;4;65;60;i;;;;!870
279273;Hyper Deluxe Sniper Rifle Mk XVII;4;65;60;3;;;;T8P6r21x36.8s2.5
279894;Calibrated Blunderbuss;3;18;;3;;p;;T3x9.57s2.3
279896;Deepblaze;3;18;;19;;p;;x18.53s1.7X3
280020;Deep Jungle Rifle;3;63;58;3;;p;;T5a14H0.5x32.26s3.1
280031;Sparklance Wand;3;63;58;19;;p;;P4C7K0.5x64.12s1.7
280083;Truesight Rifle;3;57;52;3;;p;;T4a8K0.5x29.29s2.8
282020;Stonegaze Wand;2;51;46;19;;;;T6h7x42.33s1.5
282029;Reaver's Repeater;2;58;53;3;;;;T5r13x27.04s2.7
282561;Siegebreaker's Blaster;3;42;37;3;;p;;x22.31s2.6!909
282710;Dun Garok Rifle;3;30;25;3;;p;;A3P3x14.81s2.6
284050;High Elf's Recurve;2;51;46;2;;;;A3x23.6s2.5!916
284070;Dreadwhisper's Touch;2;60;55;19;;;;T11x53.13s1.6
284193;Moongazer's Wand;2;19;14;19;;;;x14.41s1.7!917
284587;Ankle Slicers;4;63;58;16;;;;T9a12x40.83s1.8!923
284696;Carved Furbolg Tooth;2;29;24;16;;;;S2A2x13.68s1.9
284859;Silithid Sinew Crossbow;2;49;44;18;;;;A3T5x22.78s2.7
285100;Serrated Raptor Teeth;2;40;35;16;;;;A4x19.71s1.7!694
285275;Satchel of Copper Bombs;2;18;13;16;;pu;;T2x3.09s2!930;Engineering (85)
285276;Satchel of Bronze Bombs;2;33;28;16;;pu;;T4x5.45s2!931;Engineering (165)
285277;Satchel of Iron Bombs;2;46;41;16;;pu;;T6x8.34s2!932;Engineering (230)
285278;Satchel of Dark Iron Bombs;2;57;52;16;;p;;T8x10.35s2!933;Engineering (285)
285280;Mithril Blacksmith Hammer;2;39;34;16;;p;;S5x19.29s2.1!934;Blacksmithing (195)
285281;Arcanite Blacksmith Hammer;3;54;49;16;;p;;S6P4x32.05s2.2!935;Blacksmithing (270)
285292;Dull Sawblade;3;21;16;16;;p;;T2a6x12.65s1.7
285347;Alliance Outrunner Bow;3;27;22;2;;p;;A4P3x13.33s2.4
286748;Bristlebark Bow;2;12;7;2;;;;A1x5s2.6
286750;Wisesight Wand;2;12;7;19;;;;I1x8.82s1.7
286753;Snarlsnout Shooter;2;12;7;3;;;;S1x5s2.5
287004;Touch of the Depths;3;40;35;19;;;;I5O5x37.11s1.9
287026;Escape Plan;3;54;49;3;;;;A11x27.86s2.8!957
287036;Satyr's Touch;3;59;54;19;;;;T9H0.5x58.42s1.9
287060;Rezlak's Spare Knife;2;11;;16;;p;;x5.28s1.8!154
287063;Serrated Knife;2;17;12;16;;;;A1P1x7.5s2
287064;Beastculler's Knife;2;23;;16;;p;;A1x10.31s1.6!962
287068;Excavated Dagger;3;33;28;16;;;;S4A4x19.17s1.8
287069;Yeti Skinner;2;34;;16;;p;;a7x15.79s1.9!963
287070;Skypierce Javelin;3;45;40;16;;;;S3K0.5x27.41s2.9
287071;Goblin Switchblade;2;41;;16;;p;;A3x20.67s1.5!964
287072;Bladewhisper's Namesake;2;42;;16;;p;;T4x21.43s2.1!965
287073;Orwin's Axe;2;43;;16;;p;;S4T4x22.5s2
287075;Belgrom's Revenge;2;55;;16;;p;;a14x29.69s1.6
287076;Noggle's Razorblade;2;58;;16;;p;;S2A7x31.05s1.9
287077;Demonbane Knife;2;59;;16;;p;;P4a6x31.67s1.8!966
288911;Striker's Mark;4;30;;2;;n;;a10H0.4x18.6s2.5
288913;Blastershot Launcher;4;30;;3;;n;;T3K0.4x18.85s2.6
288914;Crimson Shocker;4;30;;19;;n;;I5x34s2X5
289303;Rhok'delar, Longbow of the Ancient Keepers;4;40;1;2;4;u;;r10K0.6x24.14s2.9
]==],
},
sets = [==[
1;The Gladiator;11726,11728,11729,11730,11731,277117;2=!975;3=a20;4=!976;5=K1
41;Dal'Rend's Arms;12939,12940;2=a50
65;Spider's Kiss;13183,13218;2=!977
81;The Postmaster;13388,13389,13390,13391,13392;2=!978;3=d23h23;4=!979;5=H1
121;Cadaverous Garb;14636,14637,14638,14640,14641;3=a10!980;4=U5;5=H2
122;Necropile Raiment;14626,14629,14631,14632,14633;2=H0.5;3=!981;4=U5;5=d23h23
123;Bloodmail Regalia;14611,14612,14614,14615,14616;2=a10;3=!982;4=U5;5=K1.5
124;Deathbone Guardian;14620,14621,14622,14623,14624;2=D3;3=!983;4=U5;5=!984
142;Stormshroud Armor;15056,15057,15058,21278;2=!985;3=!986;4=a14
143;Devilsaur Armor;15062,15063;2=H2
144;Ironfeather Armor;15066,15067;2=d20h20
161;Defias Leather;10399,10400,10401,10402,10403;2=Z5;3=!987;4=!988;5=!989
162;Embrace of the Viper;6473,10410,10411,10412,10413;2=I10;3=a10;4=!990;5=!991
163;Chain of the Scarlet Crusade;10328,10329,10330,10331,10332,10333;2=G10;3=!992;4=!993;5=H1;6=!994
181;Magister's Regalia;16682,16683,16684,16685,16686,16687,16688,16689;2=U8;3=d18h18;4=!995;5=!996;6=m8
182;Vestments of the Devout;16690,16691,16692,16693,16694,16695,16696,16697;2=U8;3=d18h18;4=!997;5=!996;6=m8
183;Dreadmist Raiment;16698,16699,16700,16701,16702,16703,16704,16705;2=U8;3=d18h18;4=!998;5=!999;6=m8
184;Shadowcraft Armor;16707,16708,16709,16710,16711,16712,16713,16721;2=U8;3=a30;4=!1000;5=!1001;6=p15
185;Wildheart Raiment;16706,16714,16715,16716,16717,16718,16719,16720;2=U8;3=a30d18h18;4=!1002;5=!1003;6=m8
186;Beaststalker Armor;16674,16675,16676,16677,16678,16679,16680,16681;2=U8;3=a30;4=!1004;5=!1005;6=m8
187;The Elements;16666,16667,16668,16669,16670,16671,16672,16673;2=U8;3=d18h18;4=!1006;5=!1007;6=m8
188;Lightforge Armor;16722,16723,16724,16725,16726,16727,16728,16729;2=U8;3=d18h18;4=!1008;5=!1007;6=m8
189;Battlegear of Valor;16730,16731,16732,16733,16734,16735,16736,16737;2=U8;3=S15;4=!1009;5=!1010;6=p15
241;Scale of the Gods;17064,278476;2=U10!1011
261;Spirit of Eskhandar;18202,18203,18204,18205;2=!1012;3=!1013;4=!1014
281;Champion's Battlegear;272477,272478,272479,272480,272481,272637;2=a40;4=!1015;6=T20
282;Lieutenant Commander's Battlegear;272716,272717,272738,272739,272740,272741;2=a40;4=!1015;6=T20
301;Champion's Earthshaker;272485,272488,272489,272609,272625,272647;2=a40;4=!1016;6=T20
341;Champion's Regalia;16485,16487,16489,16490,16491,16492;2=d23h23;4=!1017;6=T15
342;Champion's Raiment;17610,17611,17612,17613,17616,17617;2=d23h23;4=!1018;6=T15
343;Lieutenant Commander's Regalia;272701,272703,272722,272723,272724,272725;2=d23h23;4=!1017;6=T20
344;Lieutenant Commander's Raiment;272810,272812,272814,272815,272816,272817;2=d23h23;4=!1018;6=T20
345;Champion's Threads;272548,272549,272552,272553,272630,272643;2=d23h23;4=!1019;6=T20
346;Lieutenant Commander's Threads;272657,272671,272794,272796,272800,272801;2=d23h23;4=!1019;6=T20
347;Champion's Vestments;16498,16499,16505,16506,16507,16508;2=y1;4=!1020;6=T15
348;Lieutenant Commander's Vestments;272704,272708,272726,272727,272728,272729;2=a40;4=!1020;6=T20
361;Champion's Pursuit;272490,272491,272492,272495,272496,272640;2=A20;4=!1021;6=T20
362;Lieutenant Commander's Pursuit;272713,272715,272734,272735,272736,272737;2=A20;4=!1021;6=T20
381;Lieutenant Commander's Sanctuary;272705,272709,272730,272731,272732,272733;2=a40;4=!1022;6=T20
382;Champion's Sanctuary;272462,272469,272470,272471,272472,272614;2=a40;4=!1022;6=T20
383;Warlord's Battlegear;272506,272507,272508,272509,272510,272513;2=T20;3=!1015;6=a40
384;Field Marshal's Battlegear;272786,272787,272788,272789,272792,272793;2=T20;3=!1015;6=a40
386;Warlord's Earthshaker;272538,272539,272542,272543,272544,272545;2=T20;3=!1016;6=a40
387;Warlord's Regalia;272498,272499,272500,272501,272504,272505;2=T20;3=!1017;6=d23h23
388;Field Marshal's Regalia;272746,272749,272750,272751,272752,272753;2=T20;3=!1017;6=d23h23
389;Field Marshal's Raiment;272818,272819,272820,272821,272823,272824;2=T20;3=!1018;6=d23h23
390;Warlord's Raiment;272570,272572,272574,272575,272576,272577;2=T20;3=!1018;6=d23h23
391;Warlord's Threads;272554,272556,272558,272559,272560,272561;2=T20;3=!1019;6=d23h23
392;Field Marshal's Threads;272802,272803,272804,272805,272807,272808;2=T20;3=!1019;6=d23h23
393;Warlord's Vestments;272523,272525,272526,272527,272528,272529;2=T20;3=!1020;6=a40
394;Field Marshal's Vestments;272755,272762,272763,272764,272765,272766;2=T20;3=!1020;6=a40
395;Field Marshal's Pursuit;272771,272772,272774,272775,272776,272777;2=T20;3=!1021;6=A20
396;Warlord's Pursuit;272530,272531,272532,272533,272534,272536;2=T20;3=!1021;6=A20
397;Field Marshal's Sanctuary;272757,272758,272759,272760,272761,272768;2=T20;3=!1022;6=a40
398;Warlord's Sanctuary;272514,272515,272516,272517,272519,272520;2=T20;3=!1022;6=a40
401;Lieutenant Commander's Aegis;272852,272853,272854,272855,273363,273365;2=d15h44;4=!1023;6=T20
402;Field Marshal's Aegis;273329,273330,273331,273332,273333,273334;2=T20;3=!1023;6=d15h44
421;Bloodvine Garb;19682,19683,19684;3=K2
441;Primal Batskin;19685,19686,19687;3=!1024
442;Blood Tiger Harness;19688,19689;2=K2
443;Bloodsoul Embrace;19690,19691,19692;3=m12
444;The Darksoul;19693,19694,19695;3=D20
467;The Highlander's Resolution;20041,20048,20057;2=T5;3=K1
468;The Highlander's Resolve;20042,20049,20058;2=T5;3=K1
469;The Highlander's Determination;20043,20050,20055;2=T5;3=K1
470;The Highlander's Fortitude;20044,20051,20056;2=T5;3=K1
471;The Highlander's Purpose;20045,20052,20059;2=T5;3=K1
472;The Highlander's Will;20046,20053,20060;2=T5;3=K1
473;The Highlander's Intent;20047,20054,20061;2=T5;3=K1
474;Vindicator's Battlegear;19577,19822,19823,19824,19951;2=b2;3=!1025;5=!1026
475;Freethinker's Armor;19588,19825,19826,19827,19952;2=m4;3=!1027;5=!1028
476;Augur's Regalia;19609,19828,19829,19830,19956;2=m4;3=!1029;5=!1030
477;Predator's Armor;19621,19831,19832,19833,19953;2=a20;3=!1031;5=!1032
478;Madcap's Outfit;19617,19834,19835,19836,19954;2=a20;3=!1033;5=!1034
479;Haruspex's Garb;19613,19838,19839,19840,19955;2=m4;3=!1035;5=!1036
480;Confessor's Raiment;19594,19841,19842,19843,19958;2=!1037;3=!1038;5=!1039
481;Demoniac's Threads;19605,19848,19849,19957,20033;2=d12h12;3=!1040;5=!1041
482;Illusionist's Attire;19601,19845,19846,19959,20034;2=d12h12;3=!1042;5=!1043
483;The Defiler's Determination;20150,20154,20158;2=T5;3=K1
484;The Defiler's Fortitude;20195,20199,20203;2=T5;3=K1
485;The Defiler's Intent;20159,20163,20176;2=T5;3=K1
486;The Defiler's Purpose;20186,20190,20194;2=T5;3=K1
487;The Defiler's Resolution;20204,20208,20212;2=T5;3=K1
488;The Defiler's Will;20167,20171,20175;2=T5;3=K1
489;Black Dragon Mail;15050,15051,15052;2=H1;3=K2
490;Green Dragon Mail;15045,15046,20296;2=m3;3=!1044
491;Blue Dragon Mail;15048,15049,20295;2=U4;3=d28h28
493;Genesis Raiment;21353,21354,21355,21356,21357;3=D15R150;5=!1045
494;Symbols of Unending Life;21407,21408,21409;3=!1046
495;Battlegear of Unyielding Strength;21392,21393,21394;3=!1047
496;Conqueror's Battlegear;21329,21330,21331,21332,21333;3=!1048;5=!1049
497;Deathdealer's Embrace;21359,21360,21361,21362,21364;3=!1050;5=!1051
498;Emblems of Veiled Shadows;21404,21405,21406;3=!1052
499;Doomcaller's Attire;21334,21335,21336,21337,21338;3=!1053;5=!1054
500;Implements of Unspoken Names;21416,21417,21418;3=!1055
501;Stormcaller's Garb;21372,21373,21374,21375,21376;3=!1056;5=!1057
502;Gift of the Gathering Storm;21398,21399,21400;3=!1058
503;Enigma Vestments;21343,21344,21345,21346,21347;3=!1059;5=!1060
504;Trappings of Vaulted Secrets;21413,21414,21415;3=!1061
505;Avenger's Battlegear;21387,21388,21389,21390,21391;3=!1062;5=d71h71
506;Battlegear of Eternal Justice;21395,21396,21397;3=!1063
507;Garments of the Oracle;21348,21349,21350,21351,21352;3=!1064;5=!1065
508;Finery of Infinite Wisdom;21410,21411,21412;3=!1066
509;Striker's Garb;21365,21366,21367,21368,21370;3=!1067;5=!1068
510;Trappings of the Unseen Path;21401,21402,21403;3=!1069
511;Battlegear of Heroism;21994,21995,21996,21997,21998,21999,22000,22001;2=U8;4=!1070;6=a40;8=R200
512;Darkmantle Armor;22002,22003,22004,22005,22006,22007,22008,22009;2=U8;4=!1001;6=a40;8=R200
513;Feralheart Raiment;22106,22107,22108,22109,22110,22111,22112,22113;2=U8;4=!1071;6=a26d15h15;8=R200
514;Vestments of the Virtuous;22078,22079,22080,22081,22082,22083,22084,22085;2=U8;4=!997;6=d23h23;8=R200
515;Beastmaster Armor;22010,22011,22013,22015,22016,22017,22060,22061;2=U8;4=!1072;6=a40;8=R200
516;Soulforge Armor;22086,22087,22088,22089,22090,22091,22092,22093;2=U8;4=!1073;6=a40;8=R200
517;Sorcerer's Regalia;22062,22063,22064,22065,22066,22067,22068,22069;2=U8;4=!995;6=d23h23;8=R200
518;Deathmist Raiment;22070,22071,22072,22073,22074,22075,22076,22077;2=U8;4=!998;6=d23h23;8=R200
519;The Five Thunders;22095,22096,22097,22098,22099,22100,22101,22102;2=U8;4=!1074;6=d23h23;8=R200
520;Ironweave Battlesuit;22301,22302,22303,22304,22305,22306,22311,22313;2=R200;3=!1075;4=!1076;5=d23h23;6=!1077
521;Dreamwalker Raiment;22488,22489,22490,22491,22492,22493,22494,22495,23064;2=!1078;4=!1079;6=!1080;8=!1081
522;Champion's Vestments;272467,272473,272474,272475,272476,272608;2=a40;4=!1020;6=T20
523;Dreadnaught's Battlegear;22416,22417,22418,22419,22420,22421,22422,22423,23059;2=!1082;4=!1083;6=!1084;8=!1085
524;Bonescythe Armor;22476,22477,22478,22479,22480,22481,22482,22483,23060;2=!1086;4=!1087;6=!1088;8=!1089
525;Vestments of Faith;22512,22513,22514,22515,22516,22517,22518,22519,23061;2=!1090;4=!1091;6=!1092;8=!1093
526;Frostfire Regalia;22496,22497,22498,22499,22500,22501,22502,22503,23062;2=!1094;4=!1095;6=!1096;8=!1097
527;The Earthshatterer;22464,22465,22466,22467,22468,22469,22470,22471,23065;2=!1098;4=!1099;6=!1100;8=!1101
528;Redemption Armor;22424,22425,22426,22427,22428,22429,22430,22431,23066;2=!1102;4=!1103;6=!1104;8=!1105
529;Plagueheart Raiment;22504,22505,22506,22507,22508,22509,22510,22511,23063;2=!1106;4=!1107;6=!1108;8=!1109
530;Cryptstalker Armor;22436,22437,22438,22439,22440,22441,22442,22443,23067;2=!1110;4=!1111;6=!1112;8=!1113
533;Battlegear of Undead Slaying;23078;3=!1114
534;Undead Slayer's Armor;23081;3=!1114
535;Garb of the Undead Slayer;23082;3=!1114
536;Regalia of Undead Cleansing;23084;3=!1114
537;Champion's Battlearmor;22858,22868,22872,22873,23243,23244;2=a40;4=!1015;6=T20
538;Champion's Stormcaller;22857,22867,22876,22887,23259,23260;2=a40;4=!1016;6=T20
539;Champion's Refuge;272464,272606,272626,272627,272641,272642;2=d15h44;4=!1022;6=T20
540;Champion's Investiture;22859,22869,22882,22885,23261,23262;2=d23h23;4=!1018;6=T20
541;Champion's Dreadgear;22855,22865,22881,22884,23255,23256;2=d23h23;4=!1019;6=T20
542;Champion's Arcanum;22860,22870,22883,22886,23263,23264;2=d23h23;4=!1017;6=T20
543;Champion's Pursuance;22843,22862,22874,22875,23251,23252;2=A20;4=!1021;6=T20
544;Lieutenant Commander's Redoubt;23272,23273,23274,23275,23276,23277;2=d23h23;4=!1023;6=T20
545;Lieutenant Commander's Battlearmor;23286,23287,23300,23301,23314,23315;2=a40;4=!1015;6=T20
546;Champion's Regalia;272453,272455,272457,272458,272459,272680;2=d23h23;4=!1017;6=T20
547;Lieutenant Commander's Dreadgear;23282,23283,23296,23297,23310,23311;2=d23h23;4=!1019;6=T20
548;Lieutenant Commander's Guard;23284,23285,23298,23299,23312,23313;2=a40;4=!1020;6=T20
549;Champion's Raiment;272562,272563,272564,272565,272568,272569;2=d23h23;4=!1018;6=T20
550;Lieutenant Commander's Pursuance;23278,23279,23292,23293,23306,23307;2=A20;4=!1021;6=T20
551;Lieutenant Commander's Refuge;273373,273374,273375,273377,273379,273380;2=d15h44;4=!1022;6=T20
1963;Inquisition Shockplate;246055,246056,246057,246058,246059,246060,246061,246062;2=!1115;4=!1116;6=!1117
1968;Blessed Plate;250586,250588,250590,250591;2=G10;3=S20;4=!1118;5=H2;6=L29
1972;Stormcloth Regalia;10020,10039;3=P10;6=!1119
2071;Teachings of the Furbolgs;21326,268873;2=!1120
2072;Champion's Investiture;272611,272619,272634,272649,272650,272663;2=d15h44;4=!1018;6=T20
2073;Warlord's Investiture;273429,273431,273433,273434,273435,273436;2=T20;3=!1018;6=d15h44
2074;Field Marshal's Investiture;273421,273422,273423,273424,273426,273427;2=T20;3=!1018;6=d15h44
2075;Lieutenant Commander's Investiture;272677,272678,273443,273445,273447,273448;2=d15h44;4=!1018;6=T20
2076;Warlord's Refuge;273413,273414,273415,273416,273418,273419;2=T20;3=!1022;6=d15h44
2077;Field Marshal's Refuge;273399,273400,273401,273402,273403,273404;2=T20;3=!1022;6=d15h44
2078;Field Marshal's Wildhide;273391,273392,273393,273394,273395,273396;2=T20;3=!1022;6=d23h23
2079;Warlord's Wildhide;273405,273406,273407,273408,273410,273411;2=T20;3=!1022;6=d23h23
2080;Champion's Wildhide;273382,273383,273384,273385,273386,273387;2=d23h23;4=!1022;6=T20
2081;Lieutenant Commander's Wildhide;272656,272669,272670,273368,273370,273371;2=d23h23;4=!1022;6=T20
2082;Champion's Aegis;274244,274245,274246,274247,274256,274258;2=d15h44;4=!1023;6=T20
2083;Warlord's Aegis;274250,274251,274252,274253,274254,274255;2=T20;3=!1023;6=d15h44
2084;Champion's Vindication;274226,274227,274230,274231,274232,274233;2=d23h23;4=!1023;6=T20
2085;Warlord's Vindication;274236,274237,274238,274239,274240,274241;2=T20;3=!1023;6=d23h23
2086;Lieutenant Commander's Vindication;272718,272719,272742,272743,272744,272745;2=d23h23;4=!1023;6=T20
2087;Field Marshal's Vindication;272780,272781,272782,272783,272784,272785;2=T20;3=!1023;6=d23h23
2088;Lieutenant Commander's Earthshaker;274177,274180,274181,274192,274194,274196;2=a40;4=!1016;6=T20
2089;Field Marshal's Earthshaker;274183,274184,274187,274188,274189,274190;2=T20;3=!1016;6=a40
2090;Champion's Wartide;273355,273356,273357,273358,273359,273360;2=d15h44;4=!1016;6=T20
2091;Warlord's Wartide;273344,273345,273348,273349,273350,273351;2=T20;3=!1016;6=d15h44
2092;Lieutenant Commander's Wartide;274217,274218,274219,274220,274221,274222;2=d15h44;4=!1016;6=T20
2093;Field Marshal's Wartide;274206,274207,274210,274211,274212,274213;2=T20;3=!1016;6=d15h44
2094;Champion's Thunderfist;272484,272486,272487,272617,272636,272648;2=d23h23;4=!1016;6=T20
2095;Warlord's Thunderfist;273336,273337,273340,273341,273342,273343;2=T20;3=!1016;6=d23h23
2096;Lieutenant Commander's Thunderfist;274176,274178,274179,274193,274195,274197;2=d23h23;4=!1016;6=T20
2097;Field Marshal's Thunderfist;274198,274199,274202,274203,274204,274205;2=T20;3=!1016;6=d23h23
2098;Manaflare Regalia;273904,273905,273906,273907,280450,280451,280452,280453,280454,280455;2=H1;3=!1121;4=d14h14!1122;5=!1123
2099;Grimstitch Armor;273928,273929,273930,273931,280872,280875,280876,280877,280878,280879;2=H1;3=!1124;4=a24!1125;5=!1126
2100;Demonheart Raiment;273940,273941,273942,273943,280882,280883,280886,280887,280888,280889;2=H1;3=!1127;4=d14h14!1128;5=!1129
2101;Wildstalker Armor;273900,273901,273902,273903,280893,280894,280895,280896,280897,280898;2=q1;3=!1130;4=a24!1131;5=!1132
2102;Battlegear of Glory;273944,273945,273946,273947,280899,280900,280901,280902,280903,280904;2=q1;3=!1133;4=a24!1125;5=!1134
2103;Battleplate of Glory;273948,273949,273950,273951,280905,280906,280907,280908,280909,280910;2=!1135;3=!1136;4=!1137;5=!1138
2104;Vestments of Conviction;273924,273925,273926,273927,280912,280913,280914,280915,280917,280918;2=!1139;3=!1140;4=d9h26;5=!1141
2105;Raiments of Conviction;273920,273921,273922,273923,280919,280920,280921,280922,280923,280924;2=H1;3=!1142;4=d14h14!1143;5=!1144
2106;Justice Battlegear;273908,273909,273910,273911,280925,280926,280927,280928,280929,280930;2=q1;3=!1145;4=a24!1146;5=!1147
2107;Justice Armor;273912,273913,273914,273915,280931,280932,280933,280934,280935,280936;2=!1139;3=!1148;4=d9h26;5=!1149
2108;Justice Battleplate;273916,273917,273918,273919,280937,280938,280939,280940,280941,280942;2=!1135;3=!1150;4=!1137;5=!1151
2109;The Spiritcaller;273936,273937,273938,273939,280944,280945,280947,280949,280950,280951;2=!1139;3=!1152;4=d9h26;5=!1153
2110;The Spiritcaller's Rage;273932,273933,273934,273935,280952,280953,280954,280955,280956,280957;2=q1;3=!1154;4=a24!1155;5=!1156
2111;The Spiritcaller's Storm;276538,276539,276540,276541,280958,280959,280960,280961,280962,280963;2=H1;3=!1157;4=d14h14!1122;5=!1158
2112;Grovekeeper Raiment;273892,273893,273894,273895,280965,280967,280971,280974,280976,280977;2=!1139;3=!1159;4=d9h26;5=!1160
2113;Grovekeeper Rage;273896,273897,273898,273899,280986,280987,280988,280989,280990,280991;2=!1135;3=!1161;4=!1137;5=!1162
2114;Grovekeeper Eclipse;273884,273885,273886,273887,280998,280999,281000,281001,281002,281003;2=H1;3=!1163;4=d14h14!1128;5=!1164
2115;Grovekeeper Ferocity;273888,273889,273890,273891,280992,280993,280994,280995,280996,280997;2=q1;3=!1165;4=a24!1166;5=!1167
2130;Rider of the Plaguelands;284100,284101,284102;2=!1168;3=!1169
2131;Partners in Crime;284715,284716;2=S22!1170
2132;Blessing of Kalimdor;285329,285330,285331;2=!1171
2133;Rotmender's Raiment;271207,271214,286978,286979,286980;2=G5;3=I10;4=!1172;5=!1173
2134;Violet Sorcerer's Vestments;273044,273051,286987,286988,286989;2=Z5;3=P10;4=!1174;5=!1175
2135;Krol'dok Battlegear;275005,275006,287012,287013,287014;2=R100;3=D5;4=!1176;5=!1177
2136;Defias Enforcer's Garb;276741,276746,287019,287020,287021;2=X10;3=T15;4=!1178;5=!1179
2138;Arcanist Regalia;288823,288824,288825,288826,288827,288828,288829,288830;3=d18h18;5=!1180;8=!1181
2139;Felheart Raiment;288831,288832,288833,288834,288835,288836,288837,288838;3=!1182;5=!1183;8=!1184
2140;Vestments of Prophecy;288839,288840,288841,288842,288843,288844,288845,288846;3=!1185;5=K2;8=!1186
2141;Nightslayer Armor;288847,288848,288849,288850,288851,288852,288853,288854;3=!1187;5=!1188;8=!1189
2142;Cenarion Raiment;288855,288856,288857,288858,288859,288860,288861,288862;3=!1190;5=K2;8=!1191
2143;The Earthfury;288863,288864,288865,288866,288867,288868,288869,288870;3=!1192;5=!1193;8=!1194
2144;Giantstalker Armor;288871,288872,288873,288874,288875,288876,288877,288878;3=!1195;5=!1196;8=!1197
2145;Lawbringer Armor;288879,288880,288881,288882,288883,288884,288885,288886;3=!1198;5=K2;8=!1199
2146;Battlegear of Might;288887,288888,288889,288890,288891,288892,288893,288894;3=B30;5=!1200;8=!1201
]==],
effects = [==[
Chance on hit: Increases Strength by 200 for 12 sec.
Use: Deals 75 Fire damage every 1 sec for 5 sec to all enemies in front of you. Deals 2 times as much damage to Plants. Gets you quite drunk too! (5 Min Cooldown)
Chance on hit: Smites an enemy for 30 Holy damage.
Chance on hit: Wounds the target causing them to bleed for 155 damage over 15 sec.
Chance on hit: Launches a bolt of frost at the enemy causing 40 to 60 Frost damage and slowing movement...
Chance on hit: Blasts a target for 105 to 147 Nature damage.
Use: Restores 640 to 960 Health, increased by 1% for each 1% of your Health missing. (8 Min Cooldown)
Equip: Has a 15% chance when landing a harmful spell or attack to Smite the target for 101 to 123 Holy damage...
Chance on hit: Decrease the armor of the target by 100 for 30 sec. While affected, the target cannot...
Chance on hit: Hurls a fiery ball that causes 231 to 293 Fire damage and an additional 60 damage over 6 sec.
Chance on hit: Grants 1 extra attack on your next swing.
Use: Slice open and gather from a target Copper, Tin, Silver, or Iron Vein (does not require Mining).
Chance on hit: Damage caused by the target is reduced by 5 for 2 min.
Chance on hit: Poisons target for 3 Nature damage every 3 sec for 15 sec.
Chance on hit: Lowers the Attack Power of the target by 40 for 1 min.
Chance on hit: Sends a shadowy bolt at the enemy causing 110 to 140 Shadow damage.
Use: Reduces the Mana cost of all spells by 200 for 12 sec. (10 Min Cooldown)
Equip: When struck in combat has a 1% chance of inflicting 50 Frost damage to the attacker and freezing them...
Equip: When struck in combat has a 1% chance of inflicting 75 to 125 Shadow damage to the attacker. (1% chance)
Equip: Reduces the hit chance of Sleep effects against you by 5%.
Equip: When struck in melee combat, has a 3% chance of stealing 270 life from target enemy. (3% chance)
Equip: When struck in combat has a 2% chance of dealing 90 to 140 Fire damage to all targets around you. (2% chance)
Equip: When struck in combat has a 1% chance of raising a thorny shield that inflicts 5 Nature damage to attackers... (1% chance)
Equip: When struck in combat, inflicts 3 Physical damage to the attacker.
Chance on hit: Wounds the target's head, dealing 200 to 300 Physical damage, and increasing the casting time of all...
Chance on hit: Poisons target for 13 Nature damage every 5 sec for 25 sec.
Use: Conjures a Lily Root that restores health and mana when eaten. (10 Min Cooldown)
Chance on hit: Sends a shadowy bolt at the enemy causing 67 to 101 Shadow damage.
Chance on hit: Sends a shadowy bolt at the enemy, causing 100 Shadow damage.
Use: Stuns target for 3 sec. Naga are Stunned for 5 sec and refund 80% of the cooldown. (15 Min Cooldown)
Use: Increases armor by 300 for 20 sec. (10 Min Cooldown)
Equip: +9 Attack Power against Beasts.
Chance on hit: Sends a shadowy bolt at the enemy causing 42 Shadow damage.
Equip: When struck in combat inflicts 2 Shadow damage to the attacker.
Use: Reduces the range enemies detect you by 10 yds for 15 sec. (15 Min Cooldown)
Use: Heal your target for 810 to 990. (5 Min Cooldown)
Chance on hit: Poisons target for 30 Nature damage every 6 sec for 30 sec.
Chance on hit: Reduces target enemy's attack power by 84 for 30 sec.
Chance on hit: Blasts a target for 140 Fire damage.
Use: Conjures food to eat. (5 Min Cooldown)
Equip: When struck in combat has a 3% chance to encase the caster in bone, increasing armor by 150 for 20 sec. (3% chance)
Chance on hit: Sends a shadowy bolt at the enemy causing 161 to 301 Shadow damage.
Chance on hit: Wounds the target for 90 to 114 damage.
Chance on hit: Blasts a target for 85 Arcane damage.
Equip: Movement speed increased by 2% in Elwynn Forest, Westfall, Redridge Mountains, and the Deadmines.
Chance on hit: Fires a Flaming Cannonball at your target for 39 to 59 Fire damage.
Chance on hit: Delivers a fatal wound for 92 to 118 Physical damage. Deals 100% increased damage to targets below 25% health
Chance on hit: Sends a shadowy bolt at the enemy causing 74 to 123 Shadow damage.
Chance on hit: Next spell cast within 4 sec will cast instantly.
Chance on hit: Sends a shadowy bolt at the enemy causing 30 Shadow damage.
Chance on hit: Blasts a target for 35 Nature damage.
Equip: Reduces the duration of all movement impairing effects on you by 10%.
Chance on hit: Wounds the target causing them to bleed for 500 damage over 15 sec.
Chance on hit: Hurls a fiery ball that causes 86 to 110 Fire damage and an additional 18 damage over 6 sec.
Equip: Each melee hit grants you a stack of Improving Form. At 30 stacks perfect your form, inflicting 490 Physical...
Use: Increases Fire resistance by 33 and absorbs 581 Fire damage. Lasts 15 sec. (10 Min Cooldown)
Use: Increases run speed by 40% for 10 sec. (6 Min Cooldown)
Equip: All ranged auto-attacks conjure an icy bolt to blast your current target, inflicting 6 to 10 Frost damage.
Chance on hit: Fires a Searing Arrow at the target for 23 to 33 Fire damage.
Chance on hit: Sends a shadowy bolt at the enemy causing 35 Shadow damage.
Equip: Increased Two-Handed Maces +1.
Chance on hit: Hurls a fiery ball that causes 270 to 330 Fire damage and an additional 100 damage over 8 sec.
Chance on hit: Pummel the target for 25 damage and interrupt the spell being cast for 5 sec.
Chance on hit: Wounds the target for 42 damage. Naga are Stunned for 2 sec.
Chance on hit: Sends a shadowy bolt at the enemy causing 55 to 85 Shadow damage.
Chance on hit: Wounds the target causing them to bleed for 30 damage over 30 sec.
Equip: Dying inflicts 420 Holy damage to all enemies within 15 yds.
Use: Summons a tracking hound that will protect you for 3 min. (10 Min Cooldown)
Equip: Deals 7 Fire damage to anyone who strikes you with a melee attack.
Equip: +15 Attack Power against Beasts.
Equip: Reduces damage from falling.
Chance on hit: Slows the target's movement by 50% for 10 sec.
Use: Finds the nearest treasure chest, if one is nearby. Only outdoors. (3 Min Cooldown)
Equip: Increases your lockpicking skill slightly.
Use: Heal yourself for 225 to 375. (5 Min Cooldown)
Use: Increase Rage by 30. (5 Min Cooldown)
Use: Removes existing Immobilizing effects and makes you immune to Immobilizing effects for 5 sec. (30 Min Cooldown)
Use: Dispels Polymorph effects on a friendly target. Also restores 254 to 423 Health and 96 to 160 Mana. (5 Min Cooldown)
Use: Attempts to cure 1 poison effect on the target, and 1 more poison effect every 2 seconds for 8 sec. (5 Min Cooldown)
Chance on hit: Poisons target for 5 Nature damage every 3 sec for 15 sec.
Chance on hit: Poisons target for 6 Nature damage every 3 sec for 15 sec.
Use: Restores 2394 mana over 30 sec. Must remain seated while drinking. (10 Min Cooldown)
Equip: Increases damage done to Beasts by magical spells and effects by up to 4.
Use: Increase your run speed by 60% for 10 sec, but deals 100 to 500 damage and drains 100 to 500 mana every 2 seconds. (5 Min Cooldown)
Equip: Smite your target with the power of the holy spring, inflicting 56 Holy damage.
Use: Increases time between target's attacks by 20% and reduces their movement speed by 40% for 15 sec. (7 Min Cooldown)
Chance on hit: Blasts a target for 50 Frost damage.
Equip: Increases the chance your Pick Pocket and Distract abilities are successful by 1%
Chance on hit: Tenderize the target, increasing physical damage taken by 1 for 1 min.
Equip: Increases your Cooking speed by 25%.
Equip: Reduces the crafting time of Smelt Copper, Smelt Tin, Smelt Bronze, and Smelt Silver by 25%.
Equip: Chance on hit to blast the target for 25 to 31 Fire damage. (10ms cooldown)
Use: Heal your target for 135 to 165. (30 Min Cooldown)
Use: Transform into a Moonstalker and become invisible for 5 min.
Chance on hit: Poisons target for 9 Nature damage every 3 sec for 15 sec.
Equip: After entering combat, reduce the next instance of Physical damage taken within 20 sec by 15.
Equip: Increased Mining +2.
Equip: +6 Attack Power against Elementals.
Use: Purifies the friendly target, removing 1 disease effect and 1 poison effect. (5 Min Cooldown)
Chance on hit: Wounds the target causing them to bleed for 77 damage over 7 sec.
Chance on hit: Blasts a target for 63 Frost damage.
Chance on hit: Blasts a target for 75 Frost damage.
Chance on hit: Blasts a target for 42 Fire damage.
Equip: Increases your effective stealth detection level by 1.
Equip: Increases movement speed by 2% in Tirisfal Glades, Silverpine Forest, and Shadowfang Keep.
Equip: Cause party members within 30 yds to regenerate 4 health every 5 sec.
Chance on hit: Reduces target's attack power by 30 for 30 sec.
Chance on hit: Venom Shot the target for 23 to 33 Nature damage.
Chance on hit: Poisons target for 7 Nature damage every 3 sec for 12 sec.
Chance on hit: A burst of energy fills the caster, increasing his damage by 10 and armor by 150 for 15 sec.
Equip: When struck in combat, inflicts 1 Nature damage to the attacker.
Chance on hit: Heals wielder of 78 damage over 12 sec.
Equip: Increases movement speed by 3% in The Barrens, Thousand Needles, Razorfen Kraul, and Razorfen Downs.
Equip: Increases damage done to Undead by magical spells and effects by up to 12.
Equip: Reduces the hit chance of Fear effects against you by 2%.
Chance on hit: Wounds the target causing them to bleed for 85 damage over 30 sec.
Chance on hit: Sends a shadowy bolt at the enemy causing 77 Shadow damage.
Use: Restores 48 health every 3 sec for 30 sec. (10 Min Cooldown)
Chance on hit: Poisons target for 14 Nature damage every 3 sec for 9 sec.
Equip: Spell Damage received is reduced by 5.
Chance on hit: Inflict 42 Fire and 14 Frost damage, slow the target by 50% for 5 sec, reduce armor by 50, and...
Chance on hit: Ignite the target in the flames of the Great Forge, dealing 39 to 59 Holyfire damage. Deals 3 times...
Use: Increase Rage by 30. (1 Hour Cooldown)
Equip: Increases swim speed by 15%.
Use: These dangerous looking boots significantly increase your run speed for 20 sec. They are prone to explode however, so use with caution. (5 Min Cooldown)
Equip: 5% chance of dealing 30 to 50 Fire damage on a successful melee attack. (10% chance)
Use: Decrease the armor of target by 50 for 1 min. (1 Min Cooldown)
Equip: Decreases your chance to Parry an attack by 1.0%.
Equip: Increased Herbalism +5.
Equip: When struck by a melee attacker, that attacker has a 5% chance of being put to sleep for 10 sec. Only... (5% chance)
Use: Increases run speed by 40% for 15 sec. (5 Min Cooldown)
Equip: +18 Attack Power against Mechanical units.
Use: Allows control of a mechanical target for a short time. It may not always work and may just root the machine or make it very very angry. Gnomish engineering at its finest. (3 Min Cooldown)
Use: Restores 80 to 240 mana. (30 Min Cooldown)
Use: Restores 400 to 1200 mana. (30 Min Cooldown)
Equip: Melee attacks with this weapon torture the target, dealing 1 Fire damage and increasing your damage dealt to...
Chance on hit: Discipline the target, dealing 91 Physical damage. Canines and Hyenas are Stunned and sit for 3 sec.
Chance on hit: Attack all nearby enemies, dealing weapon damage plus 5 every 3 sec for 9 sec, and reducing your own...
Equip: Reduces the cast time of spells and effects that revive targets by 20%.
Equip: Deals 13 to 15 Holy damage every time you block.
Chance on hit: Blasts a target for 127 to 139 Frost damage.
Equip: +12 Attack Power against Undead.
Use: Blasts enemies in front of you with the power of wind, fire, all that kind of thing! (30 Min Cooldown)
Chance on hit: Silences an enemy, preventing it from casting spells for 6 sec.
Equip: When struck in combat has a 5% chance of inflicting 105 to 175 Shadow damage to the attacker. (5% chance)
Chance on hit: Wounds the target causing them to bleed for 250 damage over 10 sec.
Equip: +21 Attack Power against Beasts.
Equip: When struck in combat has a 3% chance to heal you for 60 to 100. (3% chance)
Chance on hit: Disarm target's weapon for 10 sec.
Chance on hit: Diseases a target for 100 Nature damage and an additional 360 damage over 1 min.
Chance on hit: Protects the caster with a holy shield.
Chance on hit: Decrease the armor of the target by 100 for 20 sec. While affected, the target cannot...
Chance on hit: Blasts a target for 10 to 20 Nature damage.
Equip: +3 Attack Power against Beasts.
Chance on hit: Wounds the target for 75 damage.
Equip: Increases your effective stealth level by 1.
Chance on hit: Defense +48 for 5 sec.
Chance on hit: Corrupts the target, causing 63 damage over 3 sec.
Equip: You gain an additional 5 Rage from activating Enrage and an additional 5 Energy from activating Shifting Power.
Use: Heal friendly target for 300 to 500. (30 Min Cooldown)
Use: Hurls a fiery ball that causes 286 to 376 Fire damage and an additional 132 damage over 8 sec. (5 Min Cooldown)
Use: Absorbs 600 magical damage. Lasts 2 min. (5 Min Cooldown)
Chance on hit: Deal 112 Fire damage. Deals 3 times as much damage to Earth Elementals, Fire Elementals...
Chance on hit: Lash the enemy with the rage of Sul'thraze, reducing their attack power by 180 for 15 sec and...
Equip: Increased Axes +1.
Chance on hit: Increases your chance to Parry attacks by 2% for 9 sec.
Use: Combines Jang'thraze and Sang'thraze to form the mighty sword, Sul'thraze.
Chance on hit: Shields the wielder from physical damage, absorbing 83 to 128 damage. Lasts 20 sec.
Chance on hit: Hurls a fiery ball that causes 51 Fire damage and an additional 12 damage over 6 sec.
Equip: +15 Attack Power against Elementals.
Use: Charge an enemy, knocking it silly for 30 seconds. Also knocks you down, stunning you for a short period of time. Any damage caused will revive the target. (30 Min Cooldown)
Use: Restores 300 to 340 Mana. (10 Min Cooldown)
Use: Reduces your fall speed for 10 sec. (30 Min Cooldown)
Chance on hit: Strike your ranged target with a Fire Blast for 22 to 34 Fire damage.
Equip: Increased Feral Combat +1.
Chance on hit: Rend earth and stone, dealing 196 Physical damage. Deals 3 times as much damage to Earth Elementals...
Equip: Chance on harmful spell cast to blast a target for 64 to 90 Fire damage. (100ms cooldown)
Equip: Increased Mining +3.
Chance on hit: Increases your attack speed by 15% for 10 sec.
Chance on hit: Delivers a fatal wound for 259 to 363 Physical damage. Deals 50% increased damage to targets below 25% health.
Equip: Each swing alternates your attack speed between 100% faster and 50% slower.
Chance on hit: Blasts a target for 19 to 37 Nature damage. Mechanical targets take 2x damage.
Use: Increases your attack speed by 50% for 30 sec. (3 Min Cooldown)
Equip: Underwater Breath lasts 50% longer than normal.
Chance on hit: Deals 14 Nature damage every 3 sec to any enemy in an 8 yard radius around the caster for 12 sec.
Equip: When struck in combat has a 5% chance of inflicting 65 to 121 Nature damage to the attacker. (5% chance)
Equip: Increased Mining +4.
Chance on hit: Punctures target's armor, lowering it by 100.
Equip: Movement can generate Static Electricity.
Chance on hit: Deal 84 Nature damage, increased by 2% per stack of Static Electricity. Deals 2 times as much...
Chance on hit: Delivers a fatal wound for 164 to 184 Physical damage. Deals 50% increased damage to targets below 25% health.
Chance on hit: Deal 294 Physical damage and stun for1.5 sec. Trolls take 2 times as much damage and stun duration.
Chance on hit: Wounds the target for 70 Physical damage.
Equip: Chance on hit to light the target ablaze, dealing 12 Fire damage over 3 sec. (10ms cooldown)
Chance on hit: Blasts a target for 93 to 117 Nature damage.
Use: Channels a bolt of lightning and hurls it towards all enemies in front of the caster causing 189 to 209 Nature damage. The caster is then surrounded by a barrier of electricity for 5 min. (5 Min Cooldown)
Equip: Fire damage taken increased by 10%.
Chance on hit: Wounds the target for 71 to 83 Physical damage.
Chance on hit: Disarm target's weapon for 5 sec.
Chance on hit: Blasts nearby enemies with thunder increasing the time between their attacks by 11% for 10 sec and...
Chance on hit: Blasts a target for 77 to 105 Nature damage.
Use: Gives 10 additional stamina to party members within 30 yards. (1 Min Cooldown)
Use: Increases all Resistances by 10 and grants Immunity to Fear for 30 sec. (10 Min Cooldown)
Use: Creates a cloud of poison in a 0 yard radius around the caster. Enemies inside the cloud suffer 140 Nature damage every 2 sec. Deals 2 times as much damage to Trolls. Lasts for 20 sec. (10 Min Cooldown)
Equip: Increases your effective stealth detection level by 3.
Equip: Water breathing lasts 100% longer than normal.
Equip: Increased Mining +5.
Use: Absorbs 300 to 500 Fire damage. Lasts 1 min. (1 Hour Cooldown)
Chance on hit: Strike your ranged target with a Quill Shot for 27 to 39 Nature damage.
Equip: +27 Attack Power against Humanoids.
Equip: +15 Attack Power against Undead.
Use: Charge an enemy, knocking it silly for 30 seconds. Also knocks you down, stunning you for a short period of time. Any damage caused will revive the target. (20 Min Cooldown)
Equip: Increases your effective stealth level by 2.
Use: Stealth to sneak around, but reduce your movement speed by 50%. Can only be used when out of combat. Lasts 20 sec. (30 Min Cooldown)
Chance on hit: Increases Attack Power by 102 and melee attack speed by 6% for 15 sec.
Chance on hit: Bludgeon the target, dealing 126 Physical damage. Canines and Hyaenidae are stunned and sit for 3 sec.
Chance on hit: Delivers a fatal wound for 133 to 186 Physical damage. Deals 75% increased damage to targets below 25% health.
Equip: +21 Attack Power against Demons.
Equip: +15 Attack Power against Demons.
Use: Weakens the servants of Razelikh the Defiler. Must be within close proximity of the target to activate.
Equip: +39 Attack Power against Demons.
Use: Weakens the servants of Razelikh the Defiler. Must be within close proximity of the target to activate. (3 Min Cooldown)
Use: A shield of force protects you from the next 625 damage done over the next 10 min. WARNING: Force Field may overload when struck temporarily removing the wearer from this dimension. (5% chance) (1 Hour Cooldown)
Use: These boots significantly increase your run speed for 20 sec. WARNING: Their power supply and gyros do not always function as intended. (30 Min Cooldown)
Use: Engage in mental combat with a humanoid target to try and control their mind. If all works well, you will control the mind of the target for 20 sec ..... (30 Min Cooldown)
Chance on hit: Heals wielder of 42 damage.
Chance on hit: Unleash a mighty swing, dealing 33 to 51 Holy damage. Deals 3 times as much damage to Undead and Swine.
Equip: Spells and attacks against Swine deal 2 Nature damage.
Chance on hit: Launches a bolt of frost at the enemy causing 34 to 50 Frost damage and slowing movement...
Chance on hit: Wounds the target causing them to bleed for 70 damage over 7 sec.
Equip: Reduces the duration of all movement impairing effects on you by 7%.
Chance on hit: Hurls a fiery ball that causes 77 Fire damage and an additional 14 damage over 7 sec.
Chance on hit: Corrupts the target, causing 90 damage over 3 sec.
Chance on hit: Steals 56 life from target enemy.
Chance on hit: Steals 21 life from the target enemy. Deals 3 times as much damage to Undead.
Equip: Reduces the hit chance of Sleep effects against you by 3%.
Equip: Harmful spell casts have a chance to steal 112 life from the target enemy over 8 sec. (10ms cooldown)
Chance on hit: Calls forth an Emerald Dragon Whelp to protect you in battle for a short period of time.
Equip: Increased Herbalism +2.
Chance on hit: Sends a shadowy bolt at the enemy causing 28 Shadow damage.
Equip: Increases mount speed by 3%.
Equip: 2% chance when struck in melee to gain a holy shield, absorbing 216 damage for 15 sec. This chance is... (4% chance)
Chance on hit: Wounds the target for 225 damage.
Chance on hit: Reduces targets armor by 300 for 20 sec.
Chance on hit: Stuns target for 8 sec.
Use: Charm a targeted Dark Iron Dwarf for 20 sec. (15 Min Cooldown)
Equip: +12 Attack Power against Beasts.
Chance on hit: Corrosive acid that deals 13 Nature damage every 2 sec and lowers target's armor by 50 for 14 sec.
Equip: When struck in combat inflicts 3 Arcane damage to the attacker.
Equip: Attacks have a chance to grant 2 extra attacks on your next swing. Attacks against Orcs are 2 times as...
Use: Skin a Humanoid target. (30 Sec Cooldown)
Equip: Reduces the hit chance of Fear effects against you by 4%.
Chance on hit: Wounds the target for 35 damage.
Equip: Harmful spell casts have a chance to deal 60 to 81 Fire damage. Deals 3 times as much damage to...
Chance on hit: Blasts a target for 182 Fire damage.
Use: Channels 59 to 99 health into mana every 1 sec for 10 sec. (5 Min Cooldown)
Chance on hit: Shoots a ring of fire dealing 133 to 175 Fire damage to all nearby enemies, and envelops the caster...
Equip: When struck in combat has a chance to reduce all damage taken by 51 for 10 sec. (30s cooldown)
Use: Increases armor by 520 for 20 sec. (6 Min Cooldown)
Equip: 1% chance on Melee hit to gain 1 extra attack. Attacks against Dwarves are 3 times as likely to activate...
Chance on hit: Deal 109 Physical damage. Trolls and Orcs take 2 times as much damage and are horrified for 4 sec.
Chance on hit: Increases attack power by 84 for 10 sec.
Use: Restores 63 Mana every 1 sec for 10 sec. This effect is doubled in Mountainous areas. (15 Min Cooldown)
Use: Reduces the Mana cost of all spells by 150 for 10 sec. (6 Min Cooldown)
Chance on hit: Blasts a target for 74 to 123 Nature damage.
Use: Flings a magical boomerang towards target enemy dealing 113 to 187 Physical damage and has a chance to Stun for 2 sec or Disarm for 10 sec. (3 Min Cooldown)
Equip: +36 Attack Power against Beasts.
Chance on hit: Steals 49 life from target enemy. Deals 2 times as much damage to Undead.
Equip: Dying heals all party members within 40 yds for 1082 to 1270.
Equip: +9 Attack Power against Humanoids.
Equip: +12 Attack Power against Dragonkin.
Equip: Increased Daggers +1.
Equip: +18 Attack Power against Dragonkin.
Use: Right Click to summon and dismiss your Blood Parrot. (5 Sec Cooldown)
Chance on hit: Hurls a fiery ball that causes 171 Fire damage and an additional 18 damage over 6 sec.
Chance on hit: Wounds the target causing them to bleed for 161 damage over 7 sec. Deals 2 times as much...
Chance on hit: Leave lacerations on the target, increasing physical damage taken by 1 for 1 min. Stacks up to 5 times.
Chance on hit: Stuns target for 3 sec.
Chance on hit: Blasts a target for 56 Fire damage and increases Fire damage done to target by 10 for 30 sec.
Use: Increases armor by 4000 for 10 sec but cannot cast spells or attack for the duration of the spell. (10 Min Cooldown)
Equip: Reduces the hit chance of Charm effects against you by 10%.
Chance on hit: Inflicts numbing pain that deals 10 Nature damage every 1 sec and increases time between target's...
Chance on hit: Delivers a fatal wound for 373 to 523 Physical damage. Deals 50% increased damage to targets below 25% health.
Chance on hit: All attacks are guaranteed to land and will be critical strikes for the next 3 sec.
Chance on hit: Summons the infernal spirit of Shahram.
Chance on hit: Transfers 10 health every 1 seconds from the target to the caster for 5 sec.
Equip: When struck has a 3% chance of stealing 240 life from the attacker over 4 sec. (3% chance)
Equip: Adds 4 Fire damage to your weapon attack.
Equip: Adds 3 Lightning damage to your melee attacks.
Equip: Immune to Disarm.
Equip: When struck in combat has a 5% chance to make you invulnerable to melee damage for 3 sec. This effect can...
Equip: Increased Skinning +10.
Equip: +30 Attack Power against Beasts.
Chance on hit: Enemy is inflicted with the Bleakwood Curse that reduces their magic resistances by 25. Can be...
Equip: Increased Two-Handed Axes +2.
Chance on hit: Burns the enemy for 200 damage over 30 sec.
Chance on hit: Dispels a magic effect on the current foe.
Chance on hit: Heal yourself for 270 to 450 and increase your Strength by 120 for 30 sec.
Chance on hit: Wounds the target causing them to bleed for 98 damage over 7 sec. Deals 2 times as much damage if...
Chance on hit: Hurls a fiery ball that causes 200 to 256 Fire damage and an additional 36 damage over 6 sec.
Chance on hit: Blasts up to 3 targets for 105 to 145 Nature damage.
Chance on hit: Wounds the target causing them to bleed for 100 damage over 30 sec.
Chance on hit: Slows the target's movement speed by 30% and increases the time between their attacks by 25% for 5 sec.
Chance on hit: Reduces an enemy's armor by 165. Stacks up to 3 times.
Equip: Chance on hit to grant nearby party members 4% increased critical strike chance. (Proc chance: 5%, 1m cooldown)
Equip: Increases damage and healing done by magical spells and effects by up to 15. This effect is doubled in...
Equip: Unable to be tracked.
Chance on hit: Deals 51 Nature damage every 2 sec to all enemies within an 8 yard radius of the caster for 10 sec.
Chance on hit: Sends a shadowy bolt at the enemy causing 35 to 45 Shadow damage.
Chance on hit: Hurls a fiery ball that causes 80 Fire damage and an additional 18 damage over 6 sec.
Equip: +33 Attack Power against Undead.
Equip: +12 Attack Power against Humanoids.
Chance on hit: Corrupts the target, causing 30 damage over 3 sec.
Chance on hit: Poisons target for 8 Nature damage every 2 sec for 20 sec.
Equip: Chance to strike your ranged target with a Shadowbolt for 13 to 19 Shadow damage.
Equip: +48 Attack Power against Demons.
Chance on hit: Sends a shadowy bolt at the enemy causing 150 Shadow damage.
Chance on hit: Wounds the target for 130 damage.
Equip: Increased Polearms +1.
Chance on hit: Wounds the target causing them to bleed for 98 damage over 14 sec.
Use: A protective mana shield surrounds the caster absorbing 500 damage. While the shield holds, increases mana regeneration by 22 every 5 sec for 30 min. (30 Min Cooldown)
Chance on hit: Strike the target with a Flaming Shell for 32 to 46 Fire damage.
Use: Increases Fire Resistance by 20 and deals 20 Fire damage to anyone who strikes you with a melee attack for 5 min. (30 Min Cooldown)
Use: Flick the lighter, dealing 210 Fire damage to all enemies in a cone in front of you. Deals 2 times as much damage to Plants. (1 Min, 30 Sec Cooldown)
Chance on hit: Poisons target for 7 Nature damage every 1 sec for 15 sec.
Chance on hit: Knocks target silly for 1 sec. Orcs and Ogres are stunned for 2 times as long.
Chance on hit: Punctures target's armor lowering it by 100. Can be applied up to 3 times.
Equip: +78 Attack Power against Undead. Allows the acquisition of Scourgestones on behalf of the Argent Dawn.
Use: Remove 1 Disarm effect from target ally. (8 Min Cooldown)
Chance on hit: Slows target enemy's casting speed and increases the time between melee and ranged attacks by 9% for 10 sec.
Equip: Has a chance when struck in combat to increase your chance to block by 18% for 10 sec. Undead that strike...
Chance on hit: Increases Attack Power by 100, and Attack Power against Undead by an additional 100 for 10 sec.
Equip: Increases damage done to Undead by magical spells and effects by up to 11.
Equip: Improves your chance to hit with ranged weapons by 3.0%.
Chance on hit: Blasts a target for 700 Fire damage.
Chance on hit: Wounds the target for 50 to 150 damage and deals an additional 13 damage every 1 sec for 10 sec.
Chance on hit: Sends a shadowy bolt at the enemy causing 150 Shadow damage and dealing 34 damage every 2 sec for 6 sec.
Use: Summons a Skeleton that will protect you for 1 min. (15 Min Cooldown)
Chance on hit: Drains target for 21 Shadow damage every 1 sec and transfers it to the caster. Lasts for 10 sec.
Equip: Deals 6 to 39 Physical damage every time you block.
Use: Summons a Scarlet Cannon that fires at targets, dealing 85 to 139 Holy damage. This effect deals 2 times as much damage to Undead enemies. (5 Min Cooldown)
Chance on hit: Knocks target silly for 2 sec and increases Strength by 53 for 20 sec.
Chance on hit: Wounds the target, causing them to bleed for 140 damage over 14 sec.
Chance on hit: Steals 85 life from target enemy.
Chance on hit: Target enemy loses 10 health and mana every 1 sec for 10 sec.
Equip: Increases the effects that healing and mana potions have on the wearer by 20%.
Equip: Increases movement speed by 8% and restores 60 health every 5.
Use: Harness the power of lightning to strike the target, stunning them for 2 sec. Stuns players in water for 2 times as long. (5 Min Cooldown)
Use: Releases the spirit from an Undead corpse within 10 yds, laying it to rest and restoring 878 to 988 Health. (5 Min Cooldown)
Use: Gives 20 additional intellect to party members within 30 yards. (10 Min Cooldown)
Equip: Melee attacks with this weapon deal 41 Frost damage.
Chance on hit: Deal an additional 74 to 137 Frost damage and slow movement speed by 50% for 5 sec.
Equip: Increases damage done to Undead by magical spells and effects by up to 21.
Equip: After entering combat, reduce the next instance of Physical damage taken within 20 sec by 60.
Equip: +18 Attack Power against Undead.
Equip: Decreases all threat generated by 1%.
Equip: Improves your chance to get a Critical Strike with Melee and Ranged attacks by 1.0%.
Use: Marks your target, increasing your Critical Strike chance against them by 5% for 20 sec. This effect is doubled against Orcs and Ogres. (5 Min Cooldown)
Use: Increases maximum health by 620 for 15 sec. This effect is doubled in Strongholds and Cities. (5 Min Cooldown)
Use: Increases your Spell Hit chance by 7% for 20 sec. (5 Min Cooldown)
Equip: Melee attacks with this weapon deal 22 to 33 Frost damage.
Chance on hit: Diseases target enemy for 42 Nature damage every 3 sec for 12 sec.
Chance on hit: Blasts a target for 105 Frost damage.
Use: Calls forth 3 servants of the House Barov that will fight, cook, and clean for you. (6 Min Cooldown)
Chance on hit: Increase the duration of Fear effects applied to the target by 25% for 1 min.
Use: Deals 25 Fire damage every 5 sec to all nearby enemies for 15 sec. (2 Min Cooldown)
Chance on hit: Reduces target enemy's attack power by 24 for 30 sec.
Use: Restores 375 to 625 mana. (5 Min Cooldown)
Use: Heal your pet for 450 to 750. (10 Min Cooldown)
Equip: Reduces the cooldown of your Fade ability by 2 sec.
Chance on hit: Deals 15 Shadow damage every 2 sec for 14 sec and lowers their attack power by 92 for 14 sec.
Chance on hit: Deals 49 Shadow damage every 1 sec for 5 sec. All damage done is then transferred to the caster.
Equip: Increased Swords +1.
Use: Increases Attack Power by 100 for 30 sec. (15 Min Cooldown)
Chance on hit: Blasts a target for 95 to 116 Fire damage.
Equip: When struck in combat has a 5% chance of increasing all party member's armor by 725 for 30 sec. This chance...
Chance on hit: Corrupts the target, causing 84 damage over 9 sec.
Use: Restores 50 health every 3 sec for 30 sec. (30 Min Cooldown)
Equip: Protects the wearer from being fully engulfed by Shadow Flame.
Chance on hit: Blasts a target for 211 to 293 Nature damage.
Chance on hit: Wounds the target causing them to bleed for 80 damage over 30 sec.
Chance on hit: Inflicts 21 Nature damage every 2 sec for 10 sec.
Use: Restores 50 mana every 3 sec for 15 sec. (30 Min Cooldown)
Use: Increases all resistances by 27 for 30 sec. (5 Min Cooldown)
Use: Increases Stamina by 40 and reduces physical damage taken by 20 for 2.1 min. However, lowers Strength and Agility by 10 and increases magical damage taken by up to 80. (10 Min Cooldown)
Chance on hit: Fires a Shadow Shot at the target for 21 to 31 Shadow damage.
Equip: Reduces the hit chance of Silence effects against you by 7%.
Use: Activates your Arcanite Dragonling to fight for you for 1 min. (1 Hour Cooldown)
Equip: Increases the damage absorbed by your Mana Shield by 285.
Equip: Increases the duration of your Sprint ability by 3 sec.
Equip: Increases your effective stealth detection level by 2.
Equip: Reduces the mana cost of your Arcane Shot by 15.
Equip: Hamstring Rage cost reduced by 3.
Equip: Increases the Holy damage bonus of your Judgement of the Crusader by 20.
Equip: Increases the damage done by your Multi-Shot by 4%.
Equip: Increases the speed of your Ghost Wolf ability by 15%.
Use: Restores 100 health every 1 sec for 10 sec. (20 Min Cooldown)
Equip: Increases damage done to Dragonkin by magical spells and effects by up to 33.
Equip: Restores 235 Mana when you kill a Dragonkin that gives experience. This effect cannot occur more than once...
Chance on hit: Sends a shadowy bolt at the enemy, causing 105 to 175 Shadow damage.
Chance on hit: Knocks down all nearby enemies for 3 sec.
Chance on hit: Steals 100 to 180 life from target enemy.
Use: Transforms Shadowstrike into Thunderstrike. (1 Min Cooldown)
Chance on hit: Delivers a fatal wound for 197 to 275 Physical damage. Deals 75% increased damage to targets below 25% health.
Equip: Adds 2 fire damage to your melee attacks.
Chance on hit: Hurls a fiery ball that causes 273 to 333 Fire damage and an additional 75 damage over 10 sec.
Chance on hit: Hurls a fiery ball that causes 83 to 101 Fire damage and an additional 16 damage over 8 sec.
Chance on hit: Blasts up to 3 targets for 150 to 250 Nature damage. Each target after the first takes less damage.
Use: Transforms Thunderstrike into Shadowstrike. (1 Min Cooldown)
Equip: Gives you a 50% chance to avoid interruption caused by damage while casting Searing Pain.
Equip: Gives you a 50% chance to avoid interruption caused by damage while casting Mind Blast.
Use: Returns you to the sanctuary of Frostwolf Keep. (2 Min Cooldown)
Use: Returns you to the sanctuary of Dun Baldar. (2 Min Cooldown)
Chance on hit: Blasts a target for 30 Frost damage.
Chance on hit: Grants an extra attack on your next swing.
Chance on hit: Wounds the target causing them to bleed for 210 damage over 7 sec.
Chance on hit: Restores 32 mana. Restore 32 times as much if attacking an Earth Elementals, Golems, or...
Chance on hit: Poisons target for 13 Nature damage every 1 sec for 7 sec.
Equip: Reduces the hit chance of Charm effects against you by 5%.
Equip: Reduces the duration of all poison effects applied to you by 10%.
Use: Removes 1 poison effect. (5 Min Cooldown)
Chance on hit: Strike your target with Keeper's Sting for 23 to 33 Nature damage.
Equip: Improves your chance to hit with ranged weapons by 1.0%.
Equip: Reduces the hit chance of Stun and Fear effects against you by 1%.
Use: Absorbs 546 to 1014 Physical damage. Lasts 10 sec. (5 Min Cooldown)
Chance on hit: Wounds the target for 168 damage and lowers their armor by 100.
Equip: Has a 2% chance when struck in combat of increasing all stats by 21 for 1 min. (Proc chance: 2%, 2m cooldown)
Equip: Chance on landing a damaging spell to deal 112 Shadow damage and restore 104 mana to you. (100ms cooldown)
Equip: When struck in combat inflicts 4 Nature damage to the attacker.
Use: Returns you to the sanctuary of Dun Baldar.
Use: Returns you to the sanctuary of Frostwolf Keep.
Equip: Chance on hit to restore 32 mana. Restores 3 times as much if attacking an Earth Elemental, Golem...
Use: Ignore all damage taken from standing or swimming in Lava for 15 sec. (10 Min Cooldown)
Equip: Chance on harmful spell cast to summon a Zombie Troll of Zum'rah for 20 sec. (1m cooldown)
Equip: When the shield blocks, it releases an electrical charge that damages all nearby enemies. This also has a...
Chance on hit: Slows enemy's movement by 60% and causes them to bleed for 105 damage over 5 sec.
Chance on hit: Increases your Attack Speed by 10% for 6 sec.
Equip: +15 Attack Power against Humanoids.
Equip: Decreases all threat generated by 4%.
Equip: +18 Attack Power against Elementals.
Equip: Chance on landing a damaging spell to restore 48 mana to you.
Chance on hit: Slice the target, dealing 70 Nature damage. Deals 3 times as much damage to Aquatic enemies.
Equip: When struck in combat, inflicts 7 Nature damage to the attacker.
Use: Absorbs 1176 Shadow damage for 30 sec. (6 Min Cooldown)
Equip: Increases damage done to Undead by magical spells and effects by up to 23.
Chance on hit: Grants the wielder 13 Defense, 300 Armor, 30 Attack Power, and 36 additional Attack Power against...
Equip: Restores 9 mana per 5 sec to your Imp.
Equip: Increases the damage done by your pets by 4%.
Use: Increases your chance to Dodge by 20% for 20 sec or until you Dodge 3 attacks. (6 Min Cooldown)
Use: Tap your mind, restoring 1250 mana over 10 sec, but reducing Intellect by 60 for 2 min. (7 Min Cooldown)
Equip: Adds 2 Arcane damage to your melee attacks.
Chance on hit: Shatter the target, dealing 49 Physical damage. Deals 3 times as much damage to Earth Elementals...
Equip: +12 Attack Power against Demons.
Equip: Chance on landing a damaging spell to assault the target's mind, increasing the casting time of all spells...
Chance on hit: Increases run speed by 35% for 10 sec.
Equip: Minor increase to running and swimming speed. Does not stack with similar effects.
Equip: +30 Attack Power against Undead.
Equip: Reduces the hit chance of Fear effects against you by 10%.
Equip: Increases the chance your Pick Pocket and Distract abilities are successful by 2%.
Equip: +45 Attack Power against Humanoids.
Equip: Increases spell damage and healing by up to 18. Grants an additional 18 spell damage against Demons.
Equip: Increases Spirit by 16 in Cavernous or Underground areas.
Equip: Increases Spirit by 16 in Forest and Grassland areas.
Equip: Restores 9 Mana per 5 sec in Haunted areas.
Equip: +45 Attack Power against Demons.
Equip: Chance on hit to restore 65 mana. (10ms cooldown)
Equip: +30 Attack Power against Humanoids.
Chance on hit: Slice the target with magically enhanced precision, dealing 33 to 51 Arcane damage. Deals 3 times as...
Equip: +36 Attack Power against Humanoids.
Equip: +33 Attack Power against Humanoids.
Equip: +30 Attack Power, doubled against Mechanical units.
Use: Energize the lodestone for 10 sec, heightening its magnetic pull and drawing in the weapon of the next melee attacker that strikes you, Disarming them for 8 sec. (8 Min Cooldown)
Chance on hit: Deal 138 to 212 Fire damage. Deals 3 times as much damage to Plants.
Use: Calls forth Anathema. (30 Min Cooldown)
Equip: Increases the critical effect chance of your Holy spells by 2%.
Use: Calls forth Benediction. (30 Min Cooldown)
Use: Reflects Frost spells back at their caster for 5 sec. (5 Min Cooldown)
Use: Dispels Polymorph effects on a friendly target. Also restores 625 to 1041 Health and 228 to 380 Mana. (5 Min Cooldown)
Use: Reflects Fire spells back at their caster for 5 sec. (5 Min Cooldown)
Use: Reflects Shadow spells back at their caster for 5 sec. (5 Min Cooldown)
Chance on hit: Blasts a target for 90 Fire damage.
Equip: +18 Attack Power against Humanoids.
Equip: Reduces your damage taken by 5% in the Battle Ring and The Maul.
Equip: +9 Attack Power against Undead.
Chance on hit: Deal 42 Fire damage over 3 sec.
Equip: +21 Attack Power against Undead.
Equip: When struck in combat inflicts 13 Fire damage to the attacker.
Use: Increases damage and healing done by magical spells and effects by up to 175 for 15 sec. (1 Min, 30 Sec Cooldown)
Equip: When struck in combat has a 5% chance of inflicting 35 to 65 Nature damage to the attacker. (5% chance)
Use: Dispels all Immobilizing, Slowing and Stun effects. (5 Min Cooldown)
Use: Dispels all Charm, Fear and Polymorph effects. (5 Min Cooldown)
Use: Dispels all Fear, Polymorph and Slowing effects. (5 Min Cooldown)
Use: Dispels all Fear, Polymorph and Stun effects. (5 Min Cooldown)
Use: Dispels all Charm, Fear and Stun effects. (5 Min Cooldown)
Equip: While equipped, the wearer suffers less damage from falls.
Equip: Increases the critical effect chance of your Holy spells by 50%.
Chance on hit: Blasts your enemy with lightning, dealing 300 Nature damage and then jumping to additional nearby...
Equip: Increased Fishing +25.
Equip: Reduces your damage taken by 6% in the Battle Ring and The Maul.
Use: Absorbs 1013 to 1688 damage. Lasts 20 sec. (9 Min Cooldown)
Chance on hit: Blasts a target for 45 Frost damage.
Chance on hit: Blasts a target for 45 Nature damage.
Equip: +14 Attack Power. This effect is tripled in Forest and Grassland areas.
Use: Removes 1 Bleed effect. While in or on Water, removes all Bleed, Disease, and Poison effects. (5 Min Cooldown)
Chance on hit: Reduce your threat to the current target making them less likely to attack you.
Chance on hit: Spell damage taken by target increased by 15% for 5 sec.
Equip: Sometimes heals bearer of 158 to 238 damage when damaging an enemy in melee. This effect occurs twice as...
Equip: 3% chance on successful spellcast to increase your Spirit by 150 for 15 sec. (3% chance)
Equip: Chance to strike your melee target with lightning for 200 to 300 Nature damage. Deals 2 times as much...
Equip: Gives the wearer a 10% chance of being able to resurrect with 20% health and mana.
Chance on hit: Stuns target for 1 sec.
Chance on hit: Wounds the target for 200 to 300 damage and increases the casting time of all spells by 25% for 30 sec.
Use: Infuses you with Arcane energy, causing your next Arcane Shot fired within 10 sec to detonate at the target. The Arcane Detonation will deal 185 to 215 damage to enemies near the target. (2 Min Cooldown)
Use: Empowers your pet, increasing pet damage by 100% and increasing pet armor by 100% for 30 sec. This spell will only affect an Imp, Succubus, Incubus, Voidwalker, or Felhunter. (5 Min Cooldown)
Use: Quickens the mind, increasing the Mage's casting speed by 33% for 20 sec. (5 Min Cooldown)
Use: Decreases the mana cost of all Druid shapeshifting forms by 100% for 20 sec. (5 Min Cooldown)
Use: Heals yourself for 15% of your maximum health, and increases your maximum health by 15% for 20 sec. (5 Min Cooldown)
Use: Increases the chance to apply Rogue poisons to your target by 30% for 20 sec. (5 Min Cooldown)
Use: Energizes a Paladin with light, increasing melee attack speed by 25% and spell casting speed by 33% for 20 sec. (5 Min Cooldown)
Use: Aligns the Shaman with nature, increasing spell damage by 20%, improving heal effects by 20%, and increasing mana cost of spells by 20% for 20 sec. (5 Min Cooldown)
Use: Increases armor by 500, and heals 35 damage every time you take ranged or melee damage for 20 sec. (5 Min Cooldown)
Equip: Reduces the cost of your Hamstring ability by 2 rage points.
Equip: Increases the duration of Hammer of Justice by 1 sec.
Equip: Increases the amount of damage absorbed by Power Word: Shield by 35.
Equip: Reduces the cooldown of Counterspell by 2 sec.
Equip: Increases the radius of Rain of Fire and Hellfire by 1 yard.
Equip: Decreases the mana cost of your Healing Stream and Mana Spring totems by 20.
Equip: Increases the critical hit chance of Wrath and Starfire by 2%.
Equip: Decreases the cooldown of Kick by 1 sec.
Equip: Decreases the cooldown of Feign Death by 2 sec.
Equip: Increases damage done to Undead by magical spells and effects by up to 46. Allows the acquisition of...
Use: Increases your armor by 2000 and defense skill by 30 for 20 sec. Every time you take melee or ranged damage, this bonus is reduced by 200 armor and 3 defense. (2 Min Cooldown)
Use: Increases your melee and ranged damage by 40 for 20 sec. Every time you hit a target, this bonus is reduced by 2. (2 Min Cooldown)
Use: Increases your spell damage by up to 204 and your healing by up to 408 for 20 sec. Every time you cast a spell, the bonus is reduced by 17 spell damage and 34 healing. (2 Min Cooldown)
Use: Instantly increases your rage by 30. (3 Min Cooldown)
Use: Increases the critical hit chance of spells by 10% for 15 sec. (3 Min Cooldown)
Use: Instantly clears the cooldowns of Aimed Shot, Multishot, Volley, and Arcane Shot. (3 Min Cooldown)
Use: Instantly increases your energy by 60. (3 Min Cooldown)
Use: Reduces the casting time of your Healing Touch spells by 40%, and reduces the mana cost of your healing spells by 5% for 15 sec. (3 Min Cooldown)
Use: Increases the damage dealt by your Lightning Shield spell by 100% for 20 sec. (3 Min Cooldown)
Use: Increases the critical hit chance of your Destruction spells by 10% for 20 sec. (3 Min Cooldown)
Use: Reduces the casting time of your Greater Heal spells by 40%, and reduces the mana cost of your healing spells by 5% for 15 sec. (3 Min Cooldown)
Use: Increases the critical hit chance of your Arcane spells by 5%, and increases the critical hit damage of your Arcane spells by 50% for 20 sec. (3 Min Cooldown)
Equip: Increased Fishing +5.
Equip: Increased Fishing +35.
Use: Transform into a frenzy fish which grants water breathing and increases your swim speed by 25%.
Use: Heal your target for 583 to 713. Usable while Silenced. (5 Min Cooldown)
Use: Your next melee or ranged attack within 10 sec will Root the target for 2.5 sec. The duration of this effect is doubled if the target was moving. Only works against Beasts. (5 Min Cooldown)
Use: Reduces the Mana cost of your next Revive Pet cast within 30 sec by 100%. (10 Min Cooldown)
Equip: Increased Fist Weapons +4.
Equip: Your Frostbolt spells have a 6% chance to restore 50 mana when cast.
Use: Refreshes the cooldown of Fire Ward and causes Fire damage absorbed by it to increase the damage of your next Fire Blast cast within 1 min by 50% of the damage absorbed. (5 Min Cooldown)
Equip: Run speed increased slightly.
Use: Absorbs 693 to 847 physical damage. Lasts 15 sec. (3 Min Cooldown)
Use: Restores 1120 Health over 5 sec. This healing is strongest at first. If finished, gain 20 Strength for 1 min. (6 Min Cooldown)
Use: Summons a Mana Spring Totem for 24 sec, restoring 33 Mana every 2 sec to party members within 30 yards. (10 Min Cooldown)
Use: Restores 319 to 361 Mana. This effect is doubled in Wasteland and Haunted areas. (5 Min Cooldown)
Use: Restores 400 mana over 10 sec. (3 Min Cooldown)
Use: Casts your Summon Voidwalker spell with no mana or Soul Shard requirements. (15 Min Cooldown)
Use: Increases healing done by magical spells and effects by up to 350 for 15 sec. (1 Min, 30 Sec Cooldown)
Use: Absorbs 568 to 692 physical damage. Lasts 15 sec. (3 Min Cooldown)
Use: Absorbs 442 to 538 physical damage. Lasts 15 sec. (3 Min Cooldown)
Use: Absorbs 347 to 423 physical damage. Lasts 15 sec. (3 Min Cooldown)
Equip: Increased Daggers +3.
Chance on hit: Disorients the target, causing it to wander aimlessly for up to 3 sec.
Use: Increases your melee and ranged attack power by 280. Effect lasts for 20 sec. (2 Min Cooldown)
Use: Reduces your threat to enemy targets within 30 yards, making them less likely to attack you. (5 Min Cooldown)
Equip: Gives a chance when your harmful spells land to increase the damage of your spells and effects by 132...
Use: Calls forth a Timbermaw Ancestor to fight at your side and heal you for 20 sec. (5 Min Cooldown)
Use: Increases damage done by magical spells and effects by up to 50, and decreases the magical resistances of your spell targets by 100 for 30 sec. (3 Min Cooldown)
Use: Spikes sprout from you causing 25 Nature damage to attackers when hit. Lasts 30 sec. (3 Min Cooldown)
Equip: Reduces the hit chance of Silence effects against you by 10%.
Equip: Your spells pierce 3 Magical Resistances. Gain an additional 7 Spell Piercing in Forest and Grassland areas.
Equip: Your spells pierce 2 Magical Resistances. Gain an additional 4 Spell Piercing in Forest and Grassland areas.
Equip: Increases all Resistances by 3. Gain an additional 7 to all Resistances in Forest and Grassland areas.
Equip: Increases all Resistances by 2. Gain an additional 4 to all Resistances in Forest and Grassland areas.
Use: Summons a Vanquished Tentacle to your aid for 30 sec. (3 Min Cooldown)
Use: Your magical heals provide the target with a shield that absorbs damage equal to 15% of the amount healed for 30 sec. (3 Min Cooldown)
Use: Reduces the threat you generate by 70% for 20 sec. (3 Min Cooldown)
Use: Gives a chance on melee or ranged attack to apply an armor penetration effect on you for 30 sec, lowering the target's physical armor by 200 to your own attacks. The armor penetration effect can be applied up to 6 times. (3 Min Cooldown)
Use: Increases your spell resistances by 100 for 1 min. Every time a hostile spell lands on you, this bonus is reduced by 10 resistance. (3 Min Cooldown)
Use: Calls down a meteor, burning all enemies within the area for 400 to 442 total Fire damage. (3 Min Cooldown)
Equip: Increases your pet's maximum health by 3%.
Equip: Increases your pet's critical strike chance by 2%.
Equip: Increases your pet's armor by 10%.
Equip: Increases damage dealt by your pet by 3%.
Equip: Spell Damage received is reduced by 10.
Equip: On successful melee or ranged attack gain 8 mana and if possible drain 8 mana from the target.
Equip: When struck by a non-periodic damage spell you have a 30% chance of getting a 6 sec spell shield that...
Equip: When struck by a harmful spell, the caster of that spell has a 5% chance to be silenced for 3 sec. (5%...
Use: Shower a nearby target with a cascade of rose petals! (5 Min Cooldown)
Equip: Reduces the hit chance of Bleed effects against you by 10%.
Equip: Chance on harmful spellcast to increase your spell damage and healing by up to 35 for 10 sec. This spell...
Equip: Melee and Ranged attacks have a chance to deal 112 to 168 Fire damage. Deals 3 times as much damage to Orcs.
Equip: +6 Attack Power against Humanoids.
Equip: Killing a non-trivial enemy has a chance to raise a Skeleton from their corpse for 2 min. (Proc...
Equip: Increases damage done to Dragonkin by magical spells and effects by up to 9.
Equip: Reduces the Mana cost of Riptide by 5%.
Equip: Increases the damage of your Shock spells by 2%.
Equip: Increases healing done by Lesser Healing Wave by up to 80.
Equip: Reduces the energy cost of Claw and Rake by 2.
Equip: Increases the initial healing of Regrowth by 5% when cast on a target affected by your Rejuvenation.
Equip: Reduces the casting time of your Healing Touch spell by 0.15 sec.
Equip: Reduces the Mana cost of Purify and Cleanse by 10%.
Equip: Increases the duration of your Seal spells by 4 sec.
Equip: Reduces the mana cost of your Cleanse spell by 25.
Equip: Harmful spell casts have a chance to deal 91 Arcane or Shadow damage. (10ms cooldown)
Equip: Increases the spell critical chance of all party members within 30 yards by 2%.
Use: Creates a portal, teleporting group members that use it to Karazhan. (1 Min Cooldown)
Equip: Increases damage and healing done by magical spells and effects of all party members within 30 yards by up to 33.
Equip: Increases healing done by magical spells and effects of all party members within 30 yards by up to 62.
Equip: Restores 11 mana per 5 seconds to all party members within 30 yards.
Use: Your next 5 damage or healing spells cast within 20 seconds will grant a bonus of up to 40 damage and up to 75 healing, stacking up to 5 times. Expires after 6 damage or healing spells or 20 seconds, whichever occurs first. (1 Min Cooldown)
Use: Increases your attack speed by 20% for 15 sec. (2 Min Cooldown)
Use: Reduces the threat you generate by 35% for 20 sec. (2 Min Cooldown)
Equip: Gain up to 25 mana each time you cast Healing Touch.
Equip: Regain up to 10 mana each time you cast Lesser Healing Wave.
Equip: Increases healing done by Flash of Light by up to 83.
Use: Restores 500 mana. (3 Min Cooldown)
Use: Increases the block value of your shield by 235 for 20 sec. (2 Min Cooldown)
Use: Increases Attack Power by 260 for 20 sec. (2 Min Cooldown)
Use: Increases resistances to all schools of magic by 40 for 20 sec. (2 Min Cooldown)
Use: Increases damage and healing done by magical spells and effects by up to 130 for 20 sec. (2 Min Cooldown)
Use: Increases healing done by the next 5 spells by up to 450 for 30 sec. (2 Min Cooldown)
Equip: Increases damage done to Undead by magical spells and effects by up to 18.
Equip: Increases the damage of your Moonfire spell by up to 33.
Equip: Reduces the Rage cost of Maul and Swipe by 2.
Equip: Increases damage done by Chain Lightning and Lightning Bolt by up to 33.
Equip: Increases the maximum number of charges on your Water Shield by 1.
Equip: Causes Judgement to heal all nearby party members for 23 to 28.
Equip: Increases the melee attack power bonus of your Seal of the Crusader by 48 and the Holy damage increase of...
Equip: +150 Attack Power against Demons.
Equip: +150 Attack Power against Undead.
Equip: Increases damage done to Demons by magical spells and effects by up to 85.
Equip: Increases damage done to Undead by magical spells and effects by up to 85.
Use: Absorbs 900 damage. Lasts 20 sec. (2 Min Cooldown)
Use: Increases attack power by 65 and an additional 65 every 2 sec. Lasts 20 sec. (2 Min Cooldown)
Equip: Increases Spirit by 5%.
Equip: Increases your damage against Undead by 1%.
Equip: Allows 8% of your Mana regeneration to continue while casting.
Equip: Causes Wrath to have a 50% chance to restore 35 Mana. (50% chance)
Equip: Reduces the mana cost of your Seal spells by 5%.
Equip: Reduces the cooldown of Grounding Totem by 1 sec.
Use: Increases Frost and Shadow spell damage done by up to 29 for 15 sec. This effect is doubled in Snowy areas. (5 Min Cooldown)
Use: Increases Attack Power by 55 for 15 sec. This effect is doubled in Volcanic areas. (5 Min Cooldown)
Equip: Your casts of Greater Heal, Healing Touch, Healing Wave, or Holy Light in combat grant up to 40 increased...
Equip: Increases movement speed by 2% in Silverpine Forest and Hillsbrad Foothills.
Use: Attach a lure to your equipped fishing pole, increasing Fishing by 25 for 10 min. (10 Min Cooldown)
Use: Lets you walk on water for 1 min. (30 Min Cooldown)
Chance on hit: Sends a shadowy bolt at the enemy causing 105 to 175 Shadow damage.
Equip: Chance on hit to deal 69 to 81 Arcane damage. Deals 2 times as much damage to Naga and Satyrs.
Equip: Increases running and swimming speed by 5%.
Use: Safely transport yourself to Gadgetzan in Tanaris! Emphasis on Safe! Yup, nothing bad could ever happen while using this device! (4 Hrs Cooldown)
Use: Rips the dimensional walls asunder and transports you to Everlook in Winterspring. There are technical problems that sometimes occur, but that's what Goblin Engineering is all about! (4 Hrs Cooldown)
Use: Rips the dimensional walls asunder and transports you to Kaylaena's Workshop on Mount Hyjal. Technical problems have a high chance to occur with this mad combination of goblin and gnomish engineering. (4 Hrs Cooldown)
Use: Turns the target into a chicken for 15 sec. Well, that is assuming the transmogrification polarity has not been reversed... (5 Min Cooldown)
Use: Activate a set of jets to increase your movement speed by up to 160%, for up to 8 sec.
Use: Disrupt a magnetic field between you and your nearby enemy target, knocking you both away.
Equip: Reduces the mana cost of shapeshifting spells by 40.
Equip: Reduces the mana cost of Flame Shock and Lightning Bolt by 5 Mana.
Equip: Increases your Armor contribution from items by 4%.
Equip: Reduces the mana cost of your totems by 5%.
Use: Commune with slumbering druids within the Stormrage Barrow Dens. (5 Sec Cooldown)
Equip: Your healing spells have a chance to bestow a wisp onto your target which heals them for 720 health over 18 sec.
Chance on hit: Sear the target with a vortex of blazing wind, dealing 39 to 59 Holystorm damage. Deals 3 times as...
Chance on hit: Sear certain enchanted targets with blazing light causing them to take additional damage from...
Use: Calls forth a Barkskin Ancestor to fight at your side and heal you for 20 sec. (5 Min Cooldown)
Equip: Increased Skinning +3.
Equip: Harmful spell casts and attacks against Furbolg have a chance to deal 84 to 126 Nature damage.
Use: Charm target Furbolg for 20 sec. Only works on targets not in combat. (5 Min Cooldown)
Equip: Increases damage and healing done by magical spells and effects by up to 8. This effect is tripled in Forest...
Use: Increases all attributes by 16 for 15 sec. Effect and duration are doubled in Forest and Grassland areas. (5 Min Cooldown)
Use: Chop nearby Humanoid or Undead corpse in two, restoring 150 Health, 150 Mana, and 15 Rage.
Equip: Restores 5 Mana per 5 sec. Restores an additional 10 Mana per 5 sec in Forest and Grassland areas.
Equip: Increases all Resistances by 3. Gain an additional 5 to all Resistances in Forest and Grassland areas.
Equip: Restores 3 Mana per 5 sec. Restores an additional 6 Mana per 5 sec in Forest and Grassland areas.
Equip: Increases all Resistances by 4. Gain an additional 8 to all Resistances in Forest and Grassland areas.
Equip: Reduces the cooldown of your Shifting Power ability by 0.5 sec.
Equip: Your Enrage ability generates an additional 10 Rage over its duration.
Equip: Each of your heal over time effects on the target reduces the remaining cooldown on Swiftmend by 1...
Equip: Increases the duration of your Insect Swarm ability by 2 sec.
Equip: Reduces the Mana cost of your Healing Wave ability by 5%.
Equip: Your Lightning Bolt ability can now also trigger the Maelstrom Weapon talent, but with a 50% reduced chance.
Equip: Increases the duration of your Flame Shock ability by 3 sec.
Equip: Reduces the cooldown of your Swift Judgement talent by 10 sec.
Equip: Increases the damage of your Judgement ability by 4%.
Equip: Reduces the Mana cost of your Holy Light ability by 5%.
Use: Absorbs 450 damage for 15 sec. If this shield expires before 15 sec, 90 to 110 Nature damage will be dealt to all enemies in melee range. (5 Min Cooldown)
Use: Increases your critical strike chance with all spells and attacks by 5% for 20 sec or until you deal a non-periodic critical effect. (6 Min Cooldown)
Use: Increases Spirit by 72 for 15 sec. (6 Min Cooldown)
Use: Increases your Block chance by 8% for 15 sec. This effect is doubled in Strongholds and Cities. (6 Min Cooldown)
Equip: Gives you a 50% chance to avoid interruption caused by damage while casting Flash Heal.
Equip: Increases the duration of your Repentance by 1 sec.
Equip: +6 Attack Power against Beasts.
Chance on hit: Wounds the target for 14 Physical damage.
Equip: Harmful spell casts sear the target for 7 Fire damage. (10ms cooldown)
Equip: When struck in combat, drain 2 mana from the attacker. (100ms cooldown)
Equip: When damaged, has a chance to reduce threat level on all enemies by a small amount for 10 sec. (5% chance)
Equip: When damaged, has a chance to grant you 1080 armor for 12 sec. (Proc chance: 33%, 1m cooldown)
Use: Increase experience gained from slaying Undead by 10% for 5 min. (6 Hrs Cooldown)
Equip: Increased Skinning +4.
Equip: Movement speed reduced by 25%.
Equip: Swim speed increased by 33%.
Use: Escape all immobilizing effects. (30 Min Cooldown)
Use: Restores 1046 mana over 24 sec. Must remain seated while drinking. (10 Min Cooldown)
Equip: Deals 5 to 7 Physical damage every time you block.
Use: Allows you to look far into the distance.
Equip: Increases the critical strike chance of your Flash of Light by 2%.
Equip: Reduces the hit chance of Silence effects against you by 4%.
Use: Stuns target Worgen for 4 sec. (5 Min Cooldown)
Equip: Reduces the hit chance of Disorient effects against you by 7%.
Equip: +12 Attack Power, doubled against Undead targets.
Use: Dig up a grave. Usable at Raven Hill Cemetery and Scarlet Monastery Graveyard. (2 Min Cooldown)
Equip: Increases movement speed by 2% in Duskwood.
Equip: Lockpicking +4.
Equip: Grants 6 health and 2 mana every 5 sec for 15 sec when one of your spells is resisted.
Equip: When struck in combat, inflicts 2 Nature damage to the attacker.
Equip: Spells and attacks deal 2 Shadow damage. Deals 4 times as much damage to Murlocs.
Chance on hit: Blasts a target for 70 Nature damage.
Equip: Increases all threat generated by 1%.
Use: Raise the severed head of Roogug, Horrifying and Silencing all Swine within 15 yds for 5 sec. (5 Min Cooldown)
Equip: Your melee weapon attacks deal 2 Nature damage to both you and your target.
Chance on hit: Assault the target with a dangerous toxin, dealing 50 to 76 Nature damage. Deals 3 times as...
Chance on hit: Assault the target with a dangerous toxin, dealing 100 to 152 Nature damage. Deals 3 times as...
Equip: 17% chance when struck in combat to gain 12 mana per 5 sec for 10 sec. (17% chance)
Chance on hit: Launch a magic severing bolt at the target, dealing 36 Physical damage and interrupting the spell...
Use: Increases your chance to Dodge by 3% for 20 sec. This effect is doubled in Strongholds and Cities. (5 Min Cooldown)
Equip: Chance on hit to reduce the mana cost of your next spell cast within 10 sec by 24. (10ms cooldown)
Equip: While in combat, your healing spells have a chance to grant an ally 300 armor for 10 sec.
Use: Removes all movement impairing effects and all effects which cause loss of control of your character. (5 Min Cooldown)
Chance on hit: Wounds the target for 140 to 196 damage.
Use: Combines Axe of Lingering Dread and Axe of Inevitable Ruin to reconstruct the Pendulum of Doom.
Equip: Adds 1 Frost damage to your melee attacks.
Equip: When struck in melee combat, has a 10% chance of stealing 40 life from the target enemy. (10% chance...
Use: Inflict 89 to 112 Fire damage to your current target and an additional 225 damage over 10 sec. Inflicts 2 times as much damage to Beast and Serpentine targets. (5 Min Cooldown)
Use: Increases damage and healing done by magical spells and effects by up to 19 for 30 sec. (6 Min Cooldown)
Use: Transform all enemies within 10 yds into scarabs, slowing movement speed by 45% for 10 sec. Qiraji and Silithid targets are stunned for 5 sec. (7 Min Cooldown)
Equip: Chance on harmful spell cast to afflict the target with a draining ritual, leeching 19 health every 2 sec...
Equip: Increases mount speed by 7% in Desert areas.
Equip: When struck in combat, has a chance to energize you for 66 to 110 mana. This effect cannot occur more than...
Use: Deal 607 Physical damage split between up to 4 nearby enemies. Deals 2 times as much damage to Plants. (5 Min Cooldown)
Use: Marks a target for delivery. After landing 6 to 8 spells or attacks, deal 467 Fire damage. Number of spells or attacks is halved in Snowy areas. (5 Min Cooldown)
Use: Page Everlook Emergency Services for a Parachute-Priest that will assist in healing allies for 15 sec. (5 Min Cooldown)
Equip: Increased Two-Handed Axes +1.
Chance on hit: Launch a boulder, dealing 98 Physical damage.
Chance on hit: Diseases target for 24 Nature damage every 1 sec for 7 sec. Deals 2 times as much damage to Aquatic enemies.
Equip: +18 Attack Power against Beasts.
Use: Stuns target and yourself for 3 sec. Ogres are Stunned for 5 sec and refund 50% of the cooldown. (15 Min Cooldown)
Use: Stuns target Undead for 6 sec. (5 Min Cooldown)
Chance on hit: Blunderflame the target for 1 to 111 Fire damage.
Chance on hit: Cremate the target for 56 Fire damage.
Equip: Chance on harmful spell cast to reduce target's attack power by 60 for 30 sec.
Chance on hit: Heals the wielder for 182 damage over 14 sec.
Equip: Your healing spells have a 5% chance to remove 1 Poison effect from the target. (Proc chance: 5%, 100ms cooldown)
Equip: When struck in combat, inflicts 3 Nature damage to the attacker.
Equip: Increased Fist Weapons +1.
Equip: Reduces the hit chance of Charm effects against you by 6%.
Use: Increases your effective stealth detection level by 3 for 10 sec, then reduces your effective stealth detection level by 6 for 20 sec. (3 Min Cooldown)
Equip: +15 Attack Power against Mechanical units.
Use: Perform a Propellerstorm, reducing your fall speed for 15 sec and dealing 100% weapon damage to nearby enemies when you land. (15 Min Cooldown)
Equip: Increased Two-Handed Swords +1.
Use: Gain the ability to walk on water for 5 min.
Use: Fear all Demons within 15 yds for 6 sec. (5 Min Cooldown)
Equip: +24 Attack Power against Beasts.
Equip: Increased Herbalism +4.
Chance on hit: Smites a target for 105 Holy damage. Deals 2 times as much damage to Undead.
Equip: Melee attacks deal 98 additional Fire damage against Frozen targets.
Equip: Melee attacks have a 15% chance to grant a Clearcasting state, reducing the mana cost of your next damage...
Equip: +21 Attack Power against Humanoids.
Equip: Deals 20 to 30 Physical damage every time you block.
Equip: Increases Strength by 38 while affected by a Bleed.
Use: Calls forth a Black Dragon Whelp to protect you in battle for a short period of time. (15 Min Cooldown)
Chance on hit: Increases Attack Power by 60 for 10 sec. This effect is doubled against Demons.
Use: Absorb up to 260 to 300 damage and Stun yourself for 5 sec. When the Stun expires, gain 60% increased movement speed for 8 sec. (5 Min Cooldown)
Use: Dispel 1 beneficial magic effect from the target enemy and 1 additional magic effect every 4 sec for 8 sec. (7 Min Cooldown)
Use: Increases movement speed by 25% for 10 sec. While out of combat in Desert areas, gain an additional 25% movement speed and become invisible. (10 Min Cooldown)
Use: Stuns and heals you for 1480 over 8 sec. In Forest and Grassland areas, gain 10 Stamina for 10 min. (10 Min Cooldown)
Equip: Your Well Fed buffs metabolize 50% slower. This effect is increased by an additional 50% in Wasteland areas.
Equip: Increases healing done by up to 22 and damage done by up to 7 for all magical spells and effects. This...
Use: Increases healing received by up to 252 for 20 sec. (6 Min Cooldown)
Equip: Increases damage done to Demons by magical spells and effects by up to 26.
Equip: Movement speed increased by 5% in Forest and Grassland areas.
Equip: +30 Attack Power against Elementals.
Equip: Deals 1 to 113 damage whenever you block. Damage range and school change with the Season.
Chance on hit: Deal 105 to 147 Nature damage to the target and their nearest ally. Deals 3 times as much damage...
Equip: Misses with Rumination have a 50% chance to strike again. (50% chance, at most every 6 sec)
Chance on hit: Strike your ranged target with a Storm Shot for 90 to 134 Nature damage.
Equip: Increases damage done to Undead by magical spells and effects by up to 26.
Equip: Increased Maces +1.
Equip: Increases healing done by up to 18 and damage done by up to 6 for all magical spells and effects...
Chance on hit: Blasts a target for 84 Frost damage. In Snowy areas, also deals an additional 1 to 167 Fire damage.
Equip: +42 Attack Power against Elementals.
Equip: Chance on harmful spell cast to deal 82 to 114 Shadow damage to the target and drain 98 Mana. Deals 3 times...
Equip: Reduces the hit chance of Root and Snare effects against you by 15%.
Equip: Reduces the duration of all Disease effects applied to you by 15%.
Equip: Reduces the Mana cost of spells by 1%.
Equip: Restores 30 Health per 5 sec in Swamp areas.
Equip: Increases damage done to Elementals by magical spells and effects by up to 16.
Equip: Restores 10 Mana per 5 sec in Wasteland areas.
Equip: Increases damage done to Undead by magical spells and effects by up to 19.
Equip: Increases melee attack range by 1 yds.
Equip: Reduces the hit chance of Fear effects against you by 5%.
Equip: +33 Attack Power against Demons.
Equip: Improves your chance to hit with Off Hand attacks by 2.0%.
Equip: +36 Attack Power against Demons.
Equip: Increases healing done by up to 18 and damage done by up to 6 for all magical spells and effects while...
Equip: Judgement casts against Beasts reduce the remaining cooldown on Holy Strike by 1.0 sec.
Equip: Reduces ranged damage taken by 12.
Equip: Chance on harmful spellcast to deal 123 to 185 Nature or Arcane damage. Deals 3 times as much damage to...
Equip: Movement speed increased by 3% in Snowy areas.
Equip: +39 Attack Power against Dragonkin.
Equip: Increases damage done to Demons by magical spells and effects by up to 28.
Equip: Increases damage done to Elementals by magical spells and effects by up to 35.
Use: Increases your effective stealth detection level by 4 for 10 sec. (5 Min Cooldown)
Equip: +36 Attack Power against Elementals.
Equip: +38 Attack Power. In Haunted areas, gain an additional 12 Attack Power.
Equip: +39 Attack Power against Undead.
Equip: Shock casts against Undead reduce the remaining cooldown on Stormstrike by 0.5 sec.
Equip: Increases Strength by 10 while carrying a full inventory.
Equip: Increases damage done to Elementals by magical spells and effects by up to 28.
Use: Call upon nature's protection for 10 sec. The first enemy to strike you with a melee attack becomes Rooted for 10 sec. (6 Min Cooldown)
Equip: Wrath critical strikes extend the duration of your Insect Swarm on the target by 1 sec. Against Beasts, this...
Chance on hit: Deal 51 to 71 Nature damage to the target. Deals 3 times as much damage to Dragonkin and Winged enemies.
Equip: Restores 235 Health when you kill a Dragonkin that gives experience. This effect cannot occur more than once...
Equip: +60 Attack Power against Humanoids.
Equip: Increases your effective stealth level by 1 in Forest and Grassland areas.
Equip: +90 Attack Power against Beasts.
Equip: Improves your chance to get a critical strike or heal by 6.0% against targets below 25% Health.
Equip: +51 Attack Power against Undead.
Equip: Increases damage done to Undead by magical spells and effects by up to 30.
Equip: When struck in combat you inflict 3 Nature and 3 Arcane damage to the attacker.
Equip: +63 Attack Power against Demons.
Equip: +27 Attack Power against Beasts.
Equip: Increases damage done to Humanoids by magical spells and effects by up to 21.
Equip: +45 Attack Power against Beasts.
Equip: Increases healing done by up to 18 and damage done by up to 6 for all magical spells and effects. This...
Equip: Healing spells have a chance to call forth an Onyxia Whelpling to protect you in battle for 15 sec. (45s cooldown)
Equip: +42 Attack Power against Humanoids.
Equip: Improves your chance to get a critical strike by 1.0%. This effect is doubled in Snowy areas.
Equip: +42 Attack Power against Giants.
Equip: Increases damage and healing done by up to 21 for all magical spells and effects. This effect is...
Equip: Increases damage done to Beasts by magical spells and effects by up to 28.
Chance on hit: Increases damage and healing done by magical spells and effects by up to 50 for 10 sec.
Chance on hit: Deal 58 to 82 Arcane damage to the target. Deals 3 times as much damage if the target is casting.
Equip: Increases damage done to Beasts by magical spells and effects by up to 19.
Equip: +75 Attack Power against Demons.
Equip: Strength increased by 6 in Mountainous areas.
Equip: +33 Attack Power against Elementals.
Equip: +39 Attack Power against Elementals.
Equip: Increases your chance to Block attacks with a shield by 1.0%. This effect is doubled in Mountainous areas.
Equip: Decreases all threat generated by 2%.
Equip: Improves your chance to get a critical strike by 1.0%. This effect is doubled while in or on Water.
Equip: Your healing spells have a 7% chance to remove 1 Poison effect from the target. (Proc chance: 7%, 100ms cooldown)
Use: Negates the next Knockback effect taken within 10 sec, but prevents jumping while active. (3 Min Cooldown)
Equip: +51 Attack Power against Humanoids.
Equip: Reduces the hit chance of Root and Snare effects against you by 10%.
Chance on hit: Deal 48 to 60 Frost damage and slow movement speed by 40% for 5 sec. Strikes up to 2 additional...
Equip: +60 Attack Power against Beasts.
Equip: Fire Nova damage extends the duration of your Flame Shock on the target by 1 sec. Against Beasts, this...
Equip: Increases damage done to Demons by magical spells and effects by up to 35.
Equip: Shred damage extends the duration of your Rake on the target by 1 sec. Against Demons, this duration is...
Equip: Increases healing done by up to 44 and damage done by up to 15 for all magical spells and effects. When you...
Use: Increases movement speed while walking backwards by 200% for 12 sec. (5 Min Cooldown)
Equip: Increases damage done to Humanoids by magical spells and effects by up to 30.
Equip: Harmful spell casts against Demons have a chance to deal 368 to 416 Shadowflame damage. (100ms cooldown)
Equip: Increases the Block Value of your shield by 30% while Holy Shield is active.
Equip: Increases the critical strike chance of your Holy Shock spell by 6%.
Equip: Increases the critical strike chance of your Lesser Healing Wave spell by 4%.
Equip: Reduces the cooldown of your Swiftmend spell by 3 sec.
Equip: Your Lacerate hits have a 10% chance to reset the cooldown on Primal Bite. (10% chance)
Chance on hit: Bash the target in the face, causing 14 Physical damage every 2 sec for 20 sec.
Equip: Increases your effective stealth level by 1. This effect is doubled at Night.
Equip: Increases all threat generated by 2%.
Equip: Increases damage done to Humanoids by magical spells and effects by up to 10.
Equip: Increases damage done to Elementals by magical spells and effects by up to 5.
Equip: +9 Attack Power against Elementals.
Chance on hit: Bash the target in the face, causing 7 Physical damage every 2 sec for 20 sec.
Equip: Increases healing done by up to 11 and damage done by up to 4 for all magical spells and effects. This...
Equip: +6 Attack Power against Undead.
Chance on hit: Poisons target for 2 Nature damage every 1 sec for 10 sec.
Equip: +14 Attack Power against Undead.
Equip: Movement speed increased by 2% in Forest and Grassland areas.
Equip: Restores 4 Mana per 5 sec in Forest and Grassland areas.
Equip: +19 Attack Power against Humanoids.
Equip: +4 Attack Power against Humanoids.
Equip: +33 Attack Power against Beasts.
Equip: Increased Bows +1.
Equip: Dealing damage has a chance to deal 60 Nature damage to you or your current target. Deals 3 times as much...
Use: Increases your chance to Dodge by 5% for 15 sec. (5 Min Cooldown)
Use: Crack open the bone, healing yourself for 480 to 530 and your nearest ally for 480 to 530. (5 Min Cooldown)
Use: Increase your agility by 33 for 30 sec. If there is an elemental nearby, gain an additional 33. (5 Min Cooldown)
Use: Increases Fire damage taken by 14% and movement speed by 14% for 20 sec. (5 Min Cooldown)
Equip: Your attacks have a chance to Wax, dealing 189 Arcane damage or Wane, granting 40 Strength for 10 sec.
Equip: Reduces the hit chance of Fear effects against you by 8%.
Equip: +36 Attack Power against Undead.
Chance on hit: Deal 151 to 185 Holy damage to the target. Deals 3 times as much damage to Undead and Demons.
Chance on hit: Split the target in two, inflicting 70 Shadow damage over 5 sec. Deals 3 times as much damage if...
Equip: Increases the chance your Pick Pocket and Distract abilities are successful by 3%.
Equip: Melee and ranged attacks against Demons have a chance to deal 368 to 416 Shadowflame damage. (100ms cooldown)
Equip: Increases the damage dealt by your Stormstrike ability by 10%.
Equip: Increases the critical strike chance of your Healing Wave and Lesser Healing Wave spells by 2%.
Equip: Increases the critical strike chance of your Lightning Bolt spell by 1%.
Use: Reach into the bag and hope for the best. (10 Min Cooldown)
Equip: Increases movement speed by 4% in Mount Hyjal.
Chance on hit: Blast the target with the fires of a forge, inflicting 51 Fire damage.
Equip: When struck in combat, inflicts 2 Fire damage to the attacker.
Equip: +42 Attack Power against Dragonkin.
Chance on hit: Smash the target for 85 damage.
Chance on hit: Strike the target with a Flaming Shell, inflicting 7 Fire damage every 3 sec for 9 sec.
Equip: Increases movement speed while mounted by 5%. This effect does not stack with similar effects.
Chance on hit: Blast the enemy, inflicting 70 Fire damage.
Chance on hit: Unleash a shadow bolt volley at all nearby targets, inflicting 33 damage to each enemy struck.
Chance on hit: Puncture the target, inflicting 21 Physical damage.
Use: Absorbs 713 Fire damage, healing for all damage absorbed. (5 Min Cooldown)
Use: Invoke the will of the Shen'dorei, increasing Spirit by 25 and allowing 100% of total Health regeneration to work during combat for 20 sec. (3 Min Cooldown)
Chance on hit: Strike your target with a Poisonous Sting, inflicting 27 damage every 3 sec for 9 sec.
Equip: Increases intellect by 5 at night.
Equip: +37 Attack Power against Beasts.
Use: Charms the target, preventing all actions for up to 15 sec. Any damage caused will remove the effect. Only works against Humanoids. (15 Min Cooldown)
Equip: Reduces the target enemy's attack power by 60 for 30 sec. (10% chance, at most every 20 sec)
Equip: Increases movement speed while mounted by 6% in Winterspring.
Chance on hit: Sear your target's flesh, dealing 67 to 101 Fire damage.
Chance on hit: Slice the target's ankle, slowing movement speed by 30% for 6 sec.
Chance on hit: Burns the target for 33 Fire damage every 3 sec for 15 sec.
Equip: Underwater breath lasts 50% longer than normal.
Equip: +5 Attack Power against Humanoids.
Equip: You have a small chance to find additional ore when mining Ooze Covered Thorium Veins.
Equip: Increases movement speed by 3% in Dustwallow Marsh and Swamp of Sorrows.
Chance on hit: Your attacks have a high chance to poison the target for 8 Nature damage every 3 sec for 9 sec.
Equip: Thrown attacks explode on impact, causing 1 to 11 Fire damage to nearby enemies.
Equip: Thrown attacks explode on impact, causing 2 to 19 Fire damage to nearby enemies.
Equip: Thrown attacks explode on impact, causing 3 to 30 Fire damage to nearby enemies.
Equip: Thrown attacks explode on impact, causing 4 to 37 Fire damage to nearby enemies.
Chance on hit: Concuss the target, slowing movement speed by 20% for 6 sec.
Chance on hit: Stun the target for 1 sec.
Equip: +32 Attack Power against Humanoids.
Chance on hit: Puncture the target, inflicting 90 Physical damage.
Use: Summon Loren Ravenlock to assist you in battle against Umbrinoth. (5 Min Cooldown)
Chance on hit: Bash the target, causing 42 Physical damage. Deals 2 times as much damage if the target is facing you.
Equip: +5 Attack Power against Beasts.
Chance on hit: Thunderstomp nearby enemies, inflicting 23 Nature damage.
Use: Restores 1679 mana over 27 sec. Must remain seated while drinking. (10 Min Cooldown)
Equip: Increases damage done to Elementals by magical spells and effects by up to 14.
Use: Slows nearby enemies by 50% for 10 sec, increased to 80% in Desert areas. (5 Min Cooldown)
Equip: +20 Attack Power against Humanoids.
Equip: +20 Attack Power against Beasts.
Equip: +29 Attack Power against Humanoids.
Equip: +25 Attack Power against Humanoids.
Chance on hit: Burns the target for 30 Fire damage every 3 sec for 9 sec.
Equip: +17 Attack Power against Elementals.
Equip: Deals 6 to 39 Nature damage every time you block. Damage is doubled in swamps.
Equip: Underwater Breath lasts 25% longer than normal.
Equip: +13 Attack Power against Undead.
Chance on hit: Dismember the target, inflicting 335 to 1005 Physical damage.
Equip: Increases damage done to Humanoids by magical spells and effects by up to 7.
Equip: Reduces the cast time of Disenchant by 25%.
Use: Disarm target's weapon for 10 sec. (15 Min Cooldown)
Equip: Increased Fishing +8.
Equip: Increases damage done to Demons by magical spells and effects by up to 11.
Equip: Increases damage done to Beasts by magical spells and effects by up to 26.
Use: Sift through an Un'Goro Dirt Pile. (2 Min Cooldown)
Equip: +4 Attack Power against Beasts.
Equip: Increased Skinning +2.
Equip: +10 Attack Power against Beasts.
Equip: +8 Attack Power against Humanoids.
Equip: +16 Attack Power against Demons.
Equip: Restores 150 mana or 20 rage when you kill a target that gives experience; this effect cannot occur more...
Chance on hit: Your attacks ignore 700 of your enemies' armor for 10 sec. This effect stacks up to 3 times.
Equip: Increased Two-Handed Swords +4.
Chance on hit: Sends a shadowy bolt at the enemy causing 75 Shadow damage and lowering all stats by 25 for 30 sec.
Chance on hit: Blasts a target for 40 to 56 Fire damage.
Use: Calls forth Anathema. (1 Min Cooldown)
Use: Calls forth Benediction. (1 Min Cooldown)
Equip: Increases damage done to Beasts by magical spells and effects by up to 53.
Reduces the hit chance of Fear effects against you by 8%.
Chance on hit to gain 5% attack speed for 10 sec. Attacks while no allies are within 20 yds are 2 times as likely...
Chance on Hit: Immobilizes the target and lowers their armor by 100 for 10 sec. (5% chance)
Increases run speed by 8%.
Falling below 25% health grants Return to Sender, reflecting the next spell cast on you within 6 sec. Can only...
Reduces the duration of all movement impairing effects on you by 10%.
Harmful spell casts have a chance to steal 28 life from the target enemy. (10ms cooldown)
Grants your melee attacks a chance to wound the target, causing them to Bleed for 70 damage over 10 sec.
Grants a chance when struck in combat to increase damage and healing done by magical spells and effects by up to 70...
Reduces the chance for your attacks to be dodged or parried by 2%.
10% chance of dealing 15 to 25 Nature damage on a successful melee attack. (10% chance)
3% chance on melee attack of restoring 18 energy. (3% chance)
+15 Attack Power against Humanoids.
Grants your melee attacks a 5% chance when striking from behind to hit a vital point, causing the target to Bleed... (5% chance)
Increased Daggers +1.
Taking damage while at or below 25% health causes you to restore 100 health and mana over 5 sec. This effect can...
Grants your melee attacks a chance to inflict Dream Venom, stunning the target for 1 sec.
+30 Attack Power against Undead.
Taking damage has a 15% chance to grant Enraging Light for 10 sec, causing your melee attacks to deal 20 Holy...
Taking damage while at or below 20% health grants you a shield, absorbing 480 damage for 10 sec. This effect can...
When struck in combat has a 2% chance of freezing the attacker in place for 3 sec. Can only occur once every 60...
Your spellcasts have a 5% chance to energize you for 200 mana. (5% chance)
When struck in combat has a 2% chance of shielding the wearer in a protective shield which will absorb 488 damage...
When struck in combat has a 2% chance of causing the attacker to flee in terror for 2 sec. Can only occur once...
Your spellcasts have a 5% chance to heal you for 270 to 330. (5% chance)
When struck in combat, has a 5% chance to remove a Snare effect from yourself. Can only occur once every 60 sec...
Chance on melee attack to restore 20 Energy.
When struck in combat, has a 5% chance to increase your movement speed by 10% for 8 sec. Can only occur once every...
Chance on spellcast to restore 200 Mana, on melee attack to regenerate 20 Energy over 5 sec, and when struck by a...
When struck in combat, has a 8% chance to remove a Root effect from yourself. Can only occur once every 60 sec...
Your melee and ranged autoattacks have a 5% chance to energize you for 200 mana. (5% chance)
When struck in melee combat, has a 5% chance of Disarming the attacker for 4 sec. Can only occur once every 60 sec...
Chance on melee autoattack and spellcast to increase your damage and healing done by magical spells and effects by...
When struck by a harmful spell, has a 7% chance of Silencing the caster for 3 sec. Can only occur once every 60...
When struck in combat, has a 10% chance to remove a Disarm effect from yourself. Can only occur once every 60 sec...
Chance on melee attack to heal for 88 to 132 and generate 10 Rage
Increases damage done to Dragonkin by magical spells and effects by up to 53.
+30 Attack Power against Humanoids.
Improves your chance to get a critical strike by 1.0%. This effect is doubled at Night.
1% chance on a melee hit to call forth the spirit of Eskhandar to protect you in battle for 2 min. (Proc...
Reduces the cooldown of your Intercept ability by 5 sec.
Improves your chance to get a critical strike with all Shock spells by 2%.
Reduces the cooldown of your Blink spell by 2 sec.
Increases the duration of your Psychic Scream spell by 1 sec.
Reduces the casting time of your Immolate spell by 0.2 sec.
Reduces the cooldown of your Gouge ability by 1 sec.
Reduces the cooldown of your Concussive Shot by 1 sec. (4% chance)
Increases your movement speed by 15% while in Bear, Cat, or Travel Form. Only active outdoors.
Reduces the cooldown of your Hammer of Justice by 10 sec.
Minor increase to running and swimming speed. Does not stack with similar effects.
Decreases the cooldown of Intimidating Shout by 15 sec.
Decrease the rage cost of Whirlwind by 3.
Reduces the casting time of your Holy Light spell by 0 sec.
Increases the duration of all Blessings by 10%.
Improves the duration of your Frost Shock spell by 1 sec.
Increase the range of your Lightning Bolt spell by 5 yds.
Decreases the cooldown of Concussive Shot by 1 sec.
Increases the duration of Serpent Sting by 3 sec.
Decreases the cooldown of Blind by 20 sec.
Decrease the energy cost of Eviscerate and Rupture by 5.
Increases the duration of Faerie Fire by 5 sec.
Increases the critical hit chance of your Starfire spell 3%.
Increases healing done by spells and effects by up to 22.
Increase the range of your Smite and Holy Fire spells by 5 yds.
Reduces the casting time of your Mind Control spell by 1 sec.
Increases the damage of Corruption by 2%.
Decreases the cooldown of Death Coil by 15%.
Decreases the mana cost of Arcane Intellect and Arcane Brilliance by 5%.
Reduces the casting time of your Flamestrike spell by 1 sec.
Allows 15% of your Mana regeneration to continue while casting.
Reduces the cooldown of Rebirth by 10 minutes.
Your finishing moves now refund 30 energy on a Miss, Dodge, Block, or Parry.
-2 rage cost to Intercept.
Decreases the rage cost of all Warrior shouts by 35%.
Increase the Slow effect and damage of Thunder Clap by 50%.
Reduces the cooldown of your Evasion ability by -1 min.
15% increased damage to your Eviscerate ability.
-10 energy cost for your Slice and Dice ability.
5% increased damage on your Immolate spell.
Reduces the mana cost of Shadow Bolt by 15%.
5% increased damage from your summoned pets' melee attacks and damage spells.
Your Lightning Bolt, Chain Lightning, and Shock spells have a 20% chance to grant up to 50 Nature damage to spells...
-0 seconds on the casting time of your Chain Heal spell.
Increases the chain target damage multiplier of your Chain Lightning spell by 5%.
Your Blizzard spell has a 30% chance to be uninterruptible.
Grants +5% increased spell hit chance for 20 sec when one of your spells is resisted.
15% increase to the total damage absorbed by Mana Shield.
Increases the duration of your Judgements by 20%.
20% chance to regain 100 mana when you cast a Judgement. (20% chance)
20% chance that your heals on others will also heal you 10% of the amount healed. (20% chance)
Increases the duration of your Renew spell by 3 sec.
Increases the damage of your Shadow Word: Pain spell by 5%.
Reduces the cost of your Arcane Shots by 10%. (20% chance)
Reduces the cooldown of your Rapid Fire ability by 2 minutes. (20% chance)
Increases your pet's damage by 3%.
Chance on melee attack to heal you for 88 to 132.
When struck in combat has a chance of returning 300 mana, 10 rage, or 40 energy to the wearer. (2% chance)
Your normal ranged attacks have a 4% chance of restoring 200 mana. (4% chance)
Chance on melee attack to increase your damage and healing done by magical spells and effects by up to 65 for 10 sec.
Chance on spell cast to increase your damage and healing by up to 65 for 10 sec. (4% chance)
Decreases the magical resistances of your spell targets by 5.
Reduces the hit chance of Silence and Interrupt effects against you by 10%.
The Ironweave hardens under duress, reducing damage taken while Stunned by 15%.
Your Rejuvenation ticks have a chance to restore 60 mana, 8 energy, or 2 rage to your target.
Reduces the mana cost of your Healing Touch, Regrowth, Rejuvenation, and Tranquility spells by 3%.
Your initial cast and Regrowth ticks will increase the maximum health of your target by up to 50, stacking up to 7 times.
On Healing Touch critical hits, you regain 30% of the mana cost of the spell.
Increases the damage done by your Revenge ability by 75.
Improves your chance to hit with Taunt and Challenging Shout by 5%.
Improves your chance to hit with Sunder Armor, Heroic Strike, Revenge, and Shield Slam by 5%.
When your health drops below 20%, for the next 5 seconds healing spells cast on you help you to Cheat Death...
Your normal melee swings have a chance to Invigorate you, healing you for 90 to 110.
Your Backstab, Sinister Strike, and Hemorrhage critical hits cause you to regain 5 energy. (500ms cooldown)
Reduces the threat from your Backstab, Sinister Strike, Hemorrhage, and Eviscerate abilities.
Your Eviscerate has a chance per combo point to reveal a flaw in your opponent's armor, granting a 100% critical...
Reduces the mana cost of your Renew spell by 12%.
On Greater Heal critical hits, your target will gain Armor of Faith, absorbing up to 500 damage.
Reduces the threat from your healing spells.
Each spell you cast can trigger an Epiphany, increasing your mana regeneration by 24 for 30 sec. (5% chance)
Reduces cooldown on your Evocation by 1 minute.
Gives your Mage Armor a chance when struck by a harmful spell to increase resistance against that school of magic...
Your damage spells have a chance to cause your target to take up to 200 increased damage from subsequent...
Your damage spells have a chance to displace you, causing the next spell cast to generate no threat. (15% chance)
Reduces the mana cost of your totem spells by 12%.
Increases the mana gained from your Mana Spring totems by 25%.
Your Healing Wave and Lesser Healing Wave spells have a chance to imbue your target with Totemic Power. (10% chance)
Your Lightning Shield spell also grants you 15 mana per 5 sec. while active.
Increases the amount healed by your Judgement of Light by 20.
Reduces cooldown on your Lay on Hands by 12 min.
Your Flash of Light and Holy Light spells have a chance to imbue your target with Holy Power. (10% chance)
Your Cleanse spell also heals the target for 200.
Your Shadow Bolts now have a chance to heal you for 270 to 330.
Increases damage caused by your Corruption by 12%.
Your spell critical hits generate 25% less threat. In addition, Corruption, Immolate, Curse of Agony, and Siphon...
Reduces health cost of your Life Tap by 12%.
Increases the duration of your Rapid Fire by 4 secs.
Increases Attack Power by 50 for both you and your pet.
Your ranged critical hits cause an Adrenaline Rush, granting you 50 mana.
Reduces the mana cost of your Multi-Shot and Aimed Shot by 20.
Increases your damage against undead by 2%.
While Shock and Awe is active, Crusader Strike and Exorcism grant you Holy Power, increasing all Holy damage you...
Divine Storm, Holy Shock, and Holy Wrath consume all your Holy Power, dealing 100% increased damage per Holy Power...
Consuming Holy Power increases your Spell Power by 8 to 18% per Holy Power consumed for 10 sec.
All party members within 30 yds are blessed, restoring 20 health every 5 sec.
Increases healing done by spells and effects by up to 22 and damage done by spells and effects by up to 8.
Your attacks have a chance to increase your Attack Power by 40 and your healing spells have a chance to increase... (10% chance)
Reduces the cooldown of your Counterspell by 5 sec.
Increases damage done by your spells and effects by up to 21 when fighting Elementals.
Reduces the cooldown on Arcane Power by 60 sec, causes Combustion to last until you have dealt 4 critical strikes...
Reduces the cooldown of your Kidney Shot ability by 3 sec.
Increases Attack Power against Humanoids by 36.
Reduces the cost of your Eviscerate and Death Mark abilities by 5 Energy.
Reduces the cast time of your Banish spell by 1.5 sec.
Increases damage done by your spells and effects by up to 21 when fighting Demons.
Your Life Tap generates 20% more Mana at no additional Health cost.
Reduces the cooldown of your Trap abilities by 3 sec.
Increases Attack Power against Beasts by 36.
Reduces the cooldown of your Aimed Shot, Multi-Shot, and Strider Kick abilities by 1 sec.
Reduces the cooldown of your Intimidating Shout ability by 30 sec.
Reduces the cooldown of your Bloodrage ability by 30 sec.
Increases Defense by 7.
Reduces the cooldown of your Challenging Shout ability by 300 sec.
Reduces the chance for your melee attacks to be Dodged or Parried by 1.2%.
Reduces the cooldown of your Last Stand ability by 60 sec.
Increases Spirit by 10.
Reduces the cooldown of your Fear Ward spell by 60 sec.
Reduces the cooldown of your Penance and Prayer of Mending spells by 1 sec.
Increases the duration of your Shackle Undead spell by 10 sec.
Increases damage done by your spells and effects by up to 21 when fighting Undead.
Reduces the cooldown of your Shadow Word: Death spell by 3 sec.
Reduces the cooldown of your Hammer of Justice spell by 5 sec.
Increases Attack Power against Undead by 36.
Reduces the cooldown of your Judgement spell by 0.5 sec.
Reduces the cooldown of your Blessing of Protection spell by 30 sec.
Reduces the cooldown of your Holy Shock spell by 1 sec.
Reduces the cast time on your Turn Undead spell by 1.5 sec.
Reduces the duration of Forbearance any time you gain it by 10.0 sec.
Increases the radius of effect of your beneficial Fire and Water totems by 10 yds.
Reduces the cooldown of your Riptide spell by 1 sec.
Increases the radius of effect of your beneficial Air and Earth totems by 10 yds.
Increases Attack Power against Elementals by 36.
Reduces the cooldown of your Stormstrike ability by 0.5 sec.
Reduces the cooldown of your Earthbind Totem spell by 2 sec.
Reduces the cooldown of your Lightning Mastery spell by 30 sec.
Increases the range of your Rebirth spell by 15 yards and reduces its Mana cost by 50%.
Reduces the cooldown of your Swiftmend spell by 3.0 sec.
Reduces the cooldown on your Challenging Roar ability by 300 sec.
Reduces the cooldown of your Barkskin ability by 20 sec.
Reduces the cooldown of your Nature's Grasp spell by 15 sec.
Increases the duration of your Insect Swarm spell by 4 sec.
Your Hibernate spell is now castable in Cat Form and its cast time is reduced by 1.5 sec while you are in Cat Form...
Increases Attack Power against Demons by 36.
Reduces the cooldown of your Shifting Power ability by 1.0 sec.
Increases movement speed while mounted by 5% in Eastern and Western Plaguelands.
Chance on melee attack to lash the target, inflicting 140 Shadow damage. (15% chance, at most every 45 sec)
Chance on melee swing to become Angry, increasing Strength by 50 for 10 sec. (100ms cooldown)
Increases movement speed by 5% in The Barrens and Stonetalon Mountains.
When your Mana falls below 15%, restore 200 Mana over 10 sec. Restores twice as much Mana in Haunted and Wasteland...
Grants your healing spells a chance to heal for an additional 40 Health every 3 sec for 15 sec. (2s cooldown)
Chance on damaging spell to allow 15% of your Mana regeneration to continue while casting for 15 sec. This Mana...
Chance on damaging spell to summon an Arcane elemental to aid you in combat. (15s cooldown)
Chance on block to heal for 14 to 23. Healing is doubled in Strongholds and Cities. (1s cooldown)
Taking damage has a high chance to increase your Stamina by 1 for 30 sec, stacking up to 20 times. (3s cooldown)
Increased Swords +1.
Melee attacks have a chance to increase your Critical Strike chance by 2% for 20 sec. This effect is doubled in...
Decreases the magical resistances of your spell targets by 10.
Decreases the threat generated by your spells by 15%.
Health or Mana gained from Drain Life and Drain Mana increased by 15%.
Your pet gains 15 stamina and 100 spell resistance against all schools of magic.
Mana cost of Shadow spells reduced by 15%.
-0 sec to the casting time of your Flash Heal spell.
Increases your chance of a critical hit with Prayer of Healing by 25%.
Reduces the cooldown of your Vanish ability by 30 sec.
Increases your maximum Energy by 10.
Heals the rogue for 500 when Vanish is performed.
Damage dealt by Thorns increased by 4 and duration increased by 50%.
Reduces the cooldown of your Tranquility and Hurricane spells by 50%.
The radius of your totems that affect friendly targets is increased to 30 yd.
After casting your Healing Wave or Lesser Healing Wave spell, gives you a 25% chance to gain Mana equal to 35% of...
Your Healing Wave will now jump to additional nearby targets. Each jump reduces the effectiveness of the heal by...
Increases the range of your Mend Pet spell by 50% and the effect by 10%. Also reduces the cost by 30%.
Increases your pet's stamina by 30 and all spell resistances by 40.
Increases the damage of Multi-shot and Volley by 15%.
Increases the chance of triggering a Judgement of Light heal by 10%.
Gives the Paladin a chance on every melee hit to heal your party for 189 to 211.
Gives you a 20% chance to generate an additional Rage point whenever damage is dealt to you. (20% chance)
Increases the threat generated by Sunder Armor by 15%.
]==],
}
