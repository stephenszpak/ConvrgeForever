-- Quests, who gives and takes them, and who carries what they ask for. Written by tools/quests.py, which says
-- where it's all from (tables of build 1.60.1.71619): change that, not this. Quests.lua takes it apart when it's needed.
-- QUESTS[map, or "i<instance map>"] = id~name~level~needed level~givers~enders (= the same)~what it asks for~the rest, a line each.
--   people: a creature's ID, or o and an object's. asks: k creature, o object, i item, t only a name, e something to do; :count =label.
--   the rest: A H side, m races, c classes, g group, d dungeon, j raid, v PvP, r repeatable, s skill:value, f faction:standing,
--   b leads to, x instead of, e in an event, u not always, i started by item, p done before (+ all of them, a comma for either),
--   w rewards, n next, y changed since Classic, z not confirmed for WoW Forever.
-- ITEMS: id~who carries it (their names are the client's). NPCS, OBJECTS: id~name~places, each a map in MAPS (one character), north and west in steps of
-- 5 yards from -20000 (two each) and how far around in steps of 4 (one), base 90 from "#" without the backslash.
local _, CF = ...
local D = {}
CF.QuestData = D

D.MAPS = { 1411, 1412, 1413, 1416, 1417, 1418, 1419, 1420, 1421, 1422, 1423, 1424, 1425, 1426, 1427, 1428, 1429, 1430, 1431, 1432, 1433, 1434, 1435, 1436, 1437, 1438, 1439, 1440, 1441, 1442, 1443, 1444, 1445, 1446, 1447, 1448, 1449, 1450, 1451, 1452, 1453, 1454, 1455, 1456, 1457, 1458, "i109", "i129", "i189", "i209", "i229", "i230", "i249", "i289", "i30", "i309", "i329", "i33", "i34", "i349", "i36", "i389", "i409", "i429", "i43", "i469", "i47", "i48", "i509", "i531", "i533", "i70", "i90" }
D.QUESTS = {
[0] = [[
558~Jaina's Autograph~60~10~14305~=~i18642~A p1479+1558+1687
910~Down at the Docks~60~10~14444~=~e~H p172
911~Gateway to the Frontier~60~10~14444~=~e~H p172
915~You Scream, I Scream...~60~10~14444~=~i7228~H p910+911+1800
925~Cairne's Hoofprint~60~10~14444~=~i18643~H p910+911+1800
1479~The Bough of the Eternals~60~10~14305~=~e~A p1468
1558~The Stonewrought Dam~60~10~14305~=~e~A p1468
1687~Spooky Lighthouse~60~10~14305~=~e~A p1468
1800~Lordaeron Throne Room~60~10~14444~=~e~H p172
4742~Seal of Ascension~60~57~10296~=~i12336,i12335,i12337,i12219~d
4743~Seal of Ascension~60~57~10296~=~i12324,i12323,i12300~d p4742 w12344 y
4822~You Scream, I Scream...~60~10~14305~=~i7228~A p1479+1558+1687
6661~Deeprun Rat Roundup~12~10~12997~=~k13017:5=Rats captured~A y
6662~Me Brother, Nipsy~12~10~12997~13018~i17118~A p6661 w17119
7632~The Ancient Leaf~60~60~~14524~i18703~c4 i18703
7633~An Introduction~60~60~14524~=~~c4
7634~Ancient Sinew Wrapped Lamina~60~60~14526~=~i18704~c4 j p7632 w18714
7635~A Proper String~60~60~14525~=~i18705~c4 j p7632 w18724
7636~Stave of the Ancients~60~60~14524~=~i18952,i18953,i18954,i18955~c4 p7632 w18707
]],
[1411] = [[
63~Call of Water~23~20~5901~o113791~i7812~H c64 p220 y
96~Call of Water~23~20~5895~5901~i7813~H c64 p100 w5177
784~Vanquish the Betrayers~7~3~3139~=~k3128:10,k3129:8,k3192~H
786~Thwarting Kolkar Aggression~8~5~3140~=~o3189=Attack Plan: Valley of Trials destroyed,o3190=Attack Plan: Sen'jin Village destroyed,o3192=Attack Plan: Orgrimmar destroyed~H w4933,6062
787~The New Horde~1~1~3144~3143~~H b788 n788
788~Cutting Teeth~2~1~3143~=~k3098:10~H w4915,4914
789~Sting of the Scorpid~3~1~3143~=~i4862:10~H p788 w4919,4920
790~Sarkoth~5~1~3287~=~i4905~H
791~Carry Your Weight~7~4~3147~=~i4870:8~H w11845
792~Vile Familiars~4~2~3145~=~k3101:12~H c1247 w4924,4925,4923,5778
794~Burning Blade Medallion~5~1~3145~=~i4859~H p792,1499 w118,4921,4922,6713
804~Sarkoth~5~1~3287~3143~~H p790 w4916,4917
805~Report to Sen'jin Village~5~1~3145~3188~~H p794
806~Dark Storms~12~4~3142~=~i4869~H p823 w4942
808~Minshina's Skull~9~4~3188~=~i4864~H w4945
809~Ak'Zeloth~13~4~3216~3521~t=Destroy the Demon Seed~H p829 y
812~Need for a Cure~9~7~3190~=~i4904~H w4937,4929
815~Break a Few Eggs~8~6~3191~=~i4890:3~H w4540,117
816~Lost But Not Forgotten~11~8~3193~=~i4891~H w4944
817~Practical Prey~8~5~3194~=~i4892:4~H
818~A Solvent Spirit~7~5~3304~=~i4887:4,i4888:8~H w4941
823~Report to Orgnil~7~4~3188~3142~~H
825~From The Wreckage....~8~3~3139~=~i4863:3~H p784 w4936,4928,4935
826~Zalazane~10~4~3188~=~k3207:8,k3206:8,i4866~H w4946,4940
827~Skull Rock~12~4~3208~=~i4871:6~H p828 w4947,4939,4948
828~Margoz~12~4~3142~3208~~H p806
829~Neeru Fireblade~12~4~3208~3216~i6658~H p827
830~The Admiral's Orders~7~1~~3139~i4883~H i4881
831~The Admiral's Orders~7~1~3139~3230~i4883~H p830
832~Burning Shadows~12~4~~3216~i4903~H i4903
834~Winds in the Desert~9~7~3293~=~i4918:5~H
835~Securing the Lines~11~7~3293~=~k3117:12,k3118:8~H p834 w4932,4931,4938
837~Encroachment~10~6~3139~=~k3111:4,k3112:4,k3113:4,k3114:4~H
840~Conscript of the Horde~12~10~3336~3337~i4992~H
842~Crossroads Conscription~12~10~3337~3338~i4995~H p840
924~The Demon Seed~14~9~3521~=~o3525=Destroy the Demon Seed~H p809 w5420
1485~Vile Familiars~4~1~5765~=~i6487:6~H c256
1498~Path of Defense~10~10~5810~=~i6486:5~H c1 p1505
1499~Vile Familiars~4~1~5765~3145~~H c256 p1485 w4925,5778
1502~Thun'grim Firegaze~10~10~5810~5878~~H c1 p1498
1506~Gan'rul's Summons~10~10~3294~5875~~H c256 b1501 n1501
1516~Call of Earth~4~4~5887~=~i6640:2~H c64
1517~Call of Earth~4~4~5887~5891~~H c64 p1516
1518~Call of Earth~4~4~5891~5887~i6656~H c64 p1517 w5175
1521~Call of Earth~4~4~5891~5888~i6656~H c64 p1520 w5175
1525~Call of Fire~12~10~5900~=~i5026,i6652~H c64 p1524 w6636
1526~Call of Fire~13~10~5900~o61934~i6655~H c64 p1525 w6654 y
1527~Call of Fire~13~10~o61934~5907~i6654~H c64 p1526 w5176
1530~Call of Water~22~20~5901~5899~~H c64
1719~The Affray~30~30~6236~=~k6238,e~c1 p1718
1791~The Windwatcher~30~30~6236~6176~~c1 p1719
1842~Satyr Hooves~30~20~6408~=~i7128:7~H c1
1843~Brutal Gauntlets~30~20~6408~=~~H c1 p1842 w7129
1859~Therzok~10~10~3170~6446~~H m2 c8 x1885
1884~Ju-Ju Heaps~10~10~5880~=~o102986:4=Ju-Ju Heaps Destroyed~H m144 c128 w7508,9513
2161~A Peon's Burden~5~1~6786~6928~i7629~H w4540,159
2380~To Orgrimmar!~16~16~3170~3401~~H c8 x2378
2383~Simple Parchment~1~1~3143~3153~i12635~H m2 c1 p788
2983~Call of Fire~10~10~3173~5907~~H c64 b1524 x1522,1523,2984 n1524
2985~Call of Water~20~20~3173~5901~~H c64 b1530 x1528,1529,2986 n1530
3065~Simple Tablet~1~1~3143~3153~i6488~H m128 c1 p788
3082~Etched Tablet~1~1~3143~3154~i9564~H m128 c4 p788
3083~Encrypted Tablet~1~1~3143~3155~i9554~H m128 c8 p788
3084~Rune-Inscribed Tablet~1~1~3143~3157~i9562~H m128 c64 p788
3085~Hallowed Tablet~1~1~3143~3707~i9561~H m128 c16 p788
3086~Glyphic Tablet~1~1~3143~5884~i9575~H m128 c128 p788
3087~Etched Parchment~1~1~3143~3154~i9553~H m2 c4 p788
3088~Encrypted Parchment~1~1~3143~3155~i9560~H m2 c8 p788
3089~Rune-Inscribed Parchment~1~1~3143~3157~i9568~H m2 c64 p788
3090~Tainted Parchment~1~1~3143~3156~i9579~H c256 p788
4402~Galgar's Cactus Apple Surprise~3~1~9796~=~i11583:10~H p788 w11584
4641~Your Place in the World~1~1~10176~3143~~H m130 b788 n788
5441~Lazy Peons~4~3~11378~=~k10556:5=Peons Awoken~H y
5648~Garments of Spirituality~4~5~3706~=~k12430=Heal and fortify Grunt Kor'ja~H m128 c16 p5649 w16606
5649~In Favor of Spirituality~4~5~3707~3706~~H m128 c16
5655~Hex of Weakness~10~10~3706~6018~~H m128 c16 x5652,5654,5656,5657
5657~Hex of Weakness~10~10~3707~6018~~H m128 c16 x5652,5654,5655,5656
5660~Touch of Weakness~10~10~3706~4606~~H m16 c16 x5658,5661,5662,5663
5843~Welcome!~1~1~~11943~i14649~H m130 i14649 w13584,13583,13582
6062~Taming the Beast~10~10~3171~=~i15917~H m130 c4 y
6067~The Hunter's Path~10~10~3171~3065~~H m32 c4 x6065,6066 n6061
6068~The Hunter's Path~10~10~3154~3171~~H m130 c4 x6069,6070 n6062
6081~Training the Beast~10~10~3171~3352~~H m130 c4 p6082
6082~Taming the Beast~10~10~3171~=~i15920~H m130 c4 p6083 y
6083~Taming the Beast~10~10~3171~=~i15919~H m130 c4 p6062 y
6394~Thazz'ril's Pick~4~3~11378~=~i16332~H p5441
8150~Honoring a Hero~60~30~15012~=~e~H e w20010
8670~Runetotem the Elder~60~1~15572~=~~e w21100
8827~Winter's Presents~1~1~15732~13444~~A e
8828~Winter's Presents~1~1~15732~13445~~H e
8860~New Year Celebrations!~70~60~15732~6740~i21545~A e
8861~New Year Celebrations!~70~60~15732~6746~i21545~H e
]],
[1412] = [[
743~Dangers of the Windfury~8~5~2985~=~i4751:8~H
745~Sharing the Land~6~1~2993~=~k2949:10,k2950:8,k2951:5~H w4960
746~Dwarven Digging~8~6~2993~=~i4703:5~H w4969,4970
747~The Hunt Begins~2~1~2980~=~i4739:7,i4740:7~H w4954,4910
748~Poison Water~5~4~2948~=~i4758:6,i4759:4~H m32
749~The Ravaged Caravan~8~5~2988~o2908~~H
750~The Hunt Continues~3~1~2980~=~i4742:10~H p747 w4908,4913
751~The Ravaged Caravan~8~5~o2908~2988~i4834~H p749
752~A Humble Task~2~1~2981~2991~~H
753~A Humble Task~3~1~2991~2981~i4755~H p752
754~Winterhoof Cleansing~6~4~2948~=~e~H m32 p748
755~Rites of the Earthmother~3~1~2981~2982~~H p753
756~Thunderhorn Totem~7~4~2948~=~i4801:6,i4802:6~H m32 p754
757~Rite of Strength~4~1~2982~2981~i4770:12~H p755 w1382,1383,2137,5776,5777
758~Thunderhorn Cleansing~8~4~2948~=~e~H m32 p756 w4963
759~Wildmane Totem~10~4~2948~=~i4803:8~H m32 p758
760~Wildmane Cleansing~10~4~2948~=~e~H m32 p759 w3443,4961
761~Swoop Hunting~6~4~2947~=~i4769:8~H
763~Rites of the Earthmother~5~1~2981~2993~i4783~H p757
764~The Venture Co.~10~5~2988~=~k2978:14,k2979:6~H p751
765~Supervisor Fizsprocket~12~5~2988~=~i4819~H p751 w4974,4964
766~Mazzranache~8~5~3055~=~i4804,i4805,i4806,i4807~H w4972,4973
767~Rite of Vision~6~3~2993~3054~~H p763
770~The Demon Scarred Cloak~12~6~~3052~~H i4854 w4971,3079
771~Rite of Vision~7~3~3054~=~i4808:2,i4809:2~H p767
772~Rite of Vision~7~3~3054~2984~~H p771 w4906,4958
773~Rite of Wisdom~10~3~2984~2994~~H p772
775~Journey into Thunder Bluff~10~3~2994~3057~~H p773
776~Rites of the Earthmother~14~3~3057~=~i4841~H p775 w4909
780~The Battleboars~4~1~2980~=~i4848:8,i4849:8~H p750 w6059,4540
781~Attack on Camp Narache~4~1~~2981~i4850~H i4851 w4911
833~A Sacred Burial~10~7~3233~=~k3232:8~H
854~Journey to the Crossroads~12~9~3418~3429~~H m32
861~The Hunter's Way~10~10~3052~3441~i5203:4~H
1505~Veteran Uzzek~10~10~3063,3169,3354~5810~~H c1 x1818
1519~Call of Earth~4~4~5888~=~i6634:2~H m32 c64
1520~Call of Earth~4~4~5888~5891~~H c64 p1519
1656~A Task Unfinished~5~1~6775~6747~i7626~H w4540,159
2984~Call of Fire~10~10~3066~5907~~H c64 b1524 x1522,1523,2983 n1524
2986~Call of Water~20~20~3066~5901~~H c64 b1530 x1528,1529,2985 n1530
3091~Simple Note~1~1~2980~3059~i9547~H m32 c1 p747
3092~Etched Note~1~1~2980~3061~i9565~H m32 c4 p747
3093~Rune-Inscribed Note~1~1~2980~3062~i9552~H m32 c64 p747
3094~Verdant Note~1~1~2980~3060~i9581~H m32 c1024 p747
3376~Break Sharptusk!~5~3~3209~=~i10459~H w10635,10636
5654~Hex of Weakness~10~10~11407~6018~~H m128 c16 x5652,5655,5656,5657
5844~Welcome!~1~1~~11944~i14650~H m32 i14650 w13584,13583,13582
5926~Heeding the Call~10~10~3064~3033~~H m32 c1024 x5927,5928 n5922
5927~Heeding the Call~10~10~3060~3033~~H m32 c1024 x5926,5928 n5922
6061~Taming the Beast~10~10~3065~=~i15914~H m32 c4 y
6066~The Hunter's Path~10~10~3061~3065~~H m32 c4 x6065,6067 n6061
6087~Taming the Beast~10~10~3065~=~i15915~H m32 c4 p6061 y
6088~Taming the Beast~10~10~3065~=~i15916~H m32 c4 p6087 y
6089~Training the Beast~10~10~3065~3039~~H m32 c4 p6088
8673~Bloodhoof the Elder~60~1~15575~=~~e w21100
9264~Investigate the Scourge of Thunder Bluff~10~1~16490~=~i22892:3,e~e
]],
[1413] = [[
819~Chen's Empty Keg~15~11~~3292~i4926~H i4926
821~Chen's Empty Keg~15~11~3292~=~i4893:5,i4894:5,i4895~H p819 w4952
843~Gann's Reclamation~23~17~3341~=~k3374:15,k3375:5,i5006~H
844~Plainstrider Menace~12~10~3338~=~i5087:7~H
845~The Zhevra~13~10~3338~=~i5086:4~H p844
846~Revenge of Gann~26~17~3341~=~i5017:6,i5018:6,i5019:6~H p843
848~Fungal Spores~15~10~3390~=~i5012:4~H
849~Revenge of Gann~26~17~3341~=~o3644=Bael Modan Flying Machine destroyed~H p846 w5313
850~Kolkar Leaders~16~11~3389~=~i5022~H
851~Verog the Dervish~18~11~3389~=~i5023~H p850
852~Hezrul Bloodmark~19~11~3389~=~i5025~H p851 w5351
853~Apothecary Zamah~15~10~3390~3419~i5027~H p848 w5340,2458,2457,2456,2459
855~Centaur Bracers~14~9~3389~=~i5030:15~H w5346,5344,5345
857~The Tear of the Moons~30~22~3421~=~i5038~H
858~Ignition~18~13~3439~=~i5050
860~Sergra Darkthorn~10~10~3441~3338~~H b844 p861 n844
862~Dig Rat Stew~23~15~3443~=~i5051:8~H s185:1 w5487,5478,10919
863~The Escape~18~13~3439~3442~e~p858 w5326,5327
865~Raptor Horns~18~13~3446~=~i5055:5~w5342,5343
866~Root Samples~16~9~3446~=~i5056:8~s182:1 w5341
867~Harpy Raiders~15~12~3449~=~i5064:8~H
868~Egg Hunt~22~17~3428~=~i5058:12~H w6503,6502 y
869~Raptor Thieves~13~9~3464~=~i5062:12~H
870~The Forgotten Pools~13~10~3448~=~e~H
871~Disrupt the Attacks~12~9~3429~=~k3267:8,k3268:8,k3265:3~H
872~The Disruption Ends~15~9~3429~=~k3269:8,k3266:8,i5063~H p871 w5275,5328
873~Isha Awak~27~10~3388~=~i5104~H p874 w5355,5356,5357
874~Mahren Skyseer~27~9~3387~3388~~H p913
875~Harpy Lieutenants~16~12~3449~=~i5065:6~H p867
876~Serena Bloodfeather~20~12~3449~=~i5067~H p875 w5321,5279,5318
877~The Stagnant Oasis~16~10~3448~=~o3737=Test the Dried Seeds~H p870
878~Tribes at War~21~14~3430~=~k3260:6,k3261:12,k3263:12~H
879~Betrayal from Within~25~17~3430~=~i5074,i5073,i5072~H p5052
880~Altered Beings~16~10~3448~=~i5098:8~H p877
881~Echeyakee~16~10~3338~=~i5100~H p903
882~Ishamuhale~19~10~3387~=~i5101~H p3261
883~Lakota'mani~22~10~~3387~i5099~H i5099
884~Owatanka~24~10~~3387~i5102~H i5102
885~Washte Pawne~25~10~~3387~i5103~H i5103
886~The Barrens Oases~10~10~5769~3448~~H b870 n870
887~Southsea Freebooters~14~9~3391~=~k3381:12,k3382:6
888~Stolen Booty~16~9~3391~=~i5076,i5077~p892 w5337,5320
890~The Missing Shipment~14~9~3391~3453~i5080~p887
891~The Guns of Northwatch~20~13~3339~=~k3393,k3455,k3454,i5078:10~H w5309,5310
892~The Missing Shipment~14~9~3453~3391~i5080~p890
893~Weapons of Choice~24~17~3433~=~i5093,i5092,i5094~H w5322,5323
894~Samophlange~14~10~3442~o4141
895~WANTED: Baron Longshore~16~11~o3972~3391~i5084
896~Miner's Fortune~18~13~3453~=~i5097~w5335
897~The Harvester~24~10~~3387~i5138~H i5138
898~Free From the Hold~20~13~3465~3339~e~H w5311,5312
899~Consumed by Hatred~20~14~3432~=~i5085:60~H w5314,6477
900~Samophlange~14~10~o4141~=~o4072=Shut off Main Control Valve,o61936=Shut off Fuel Control Valve,o61935=Shut off Regulator Valve~p894
901~Samophlange~14~10~o4141~=~i5089~p900
902~Samophlange~16~10~o4141~3442~i5054~p901 w5324,5325
903~Prowlers of the Barrens~15~10~3338~=~i5096:7~H p845
905~The Angry Scytheclaws~17~10~3338~=~o6907=Visit Blue Raptor Nest,o6908=Visit Yellow Raptor Nest,o6906=Visit Red Raptor Nest~H p881
906~Betrayal from Within~25~17~3430~3429~i5072~H p879 w5316,5317
907~Enraged Thunder Lizards~18~10~3387~=~i5143:3~H p882
913~Cry of the Thunderhawk~20~10~3387~=~i5164~H p907 w5299,5302,5306
1060~Letter to Jin'Zil~20~15~3449~3995~i5594~H p876
1069~Deepmoss Spider Eggs~20~15~3446~=~i5570:15
1101~The Crone of the Kraul~34~29~4048~=~i5792~A d p1100 w4197,6742,6725
1102~A Vengeful Fate~34~29~4451~=~i5793~H d w4197,6742,6725
1109~Going, Going, Guano!~33~30~2055~=~i5801~H d
1142~Mortality Wanes~30~25~4510~4521~i5825~A d w6751,6752
1144~Willix the Importer~30~23~4508~=~e~d w6748,6750,6749
1145~The Swarm Grows~33~29~3428~4485~i5846~H
1153~A New Ore Sample~29~25~3433~=~i5842~H p893 w6741
1221~Blueleaf Tubers~26~20~3446~=~i5876:6,i5880,i5897,i6684~d w6755
1483~Ziz Fizziks~21~16~3442~4201~~n1093
1492~Wharfmaster Dizzywig~11~9~3390~3453~i6462~H
1503~Forged Steel~10~10~5878~=~i6534~H c1 p1502 w7326,7328,7327,7329
1510~News of Dogran~20~20~3464~4197~~H c256 p1509
1512~Love's Gift~20~20~5908~5875~i6625~H c256 p1515
1515~Dogran's Captivity~20~20~5911~5908~i6624~H c256 p1511
1524~Call of Fire~11~10~5907~5900~i6653~H c64
1738~Heartswood~20~20~6244~6122~i6912~A c256 p1716
1740~The Orb of Soran'ruk~25~20~6247~=~i6914:3,i6915~c256 d w6898,15109
1758~Tome of the Cabal~30~30~6251~6294~~A c256
1795~The Binding~30~30~6251~=~k6268~c256 p1805,1804 w22244 y
1796~Components for the Enchanted Gold Bloodrobe~31~31~6266~=~i5770~c256
1799~Fragments of the Orb of Orahil~40~35~6266~6546~i7291~c256
1801~Tome of the Cabal~30~30~6251~6293~~H c256
1824~Trial at the Field of Giants~20~20~6394~=~i7119:5~H c1 w7120
1825~Speak with Thun'grim~20~20~6394~5878~~H c1 p1824
1838~Brutal Armor~30~20~5878~=~i7126:15,i7127:10,i3575:10,i6841~H c1 p1825
1839~Ula'elek and the Brutal Gauntlets~30~20~5878~6408~~H c1 b1842 p1838 n1842
1840~Orm Stonehoof and the Brutal Helm~30~20~5878~6410~~H c1 b1844 p1838 n1844
1841~Velora Nitely and the Brutal Legguards~30~20~5878~6411~~H c1 b1846 p1838 n1846
1848~Brutal Hauberk~30~20~5878~=~~H c1 p1838 w7133
1946~Nether-lace Garment~26~26~3484~=~~H m144 c128 p1945 w7512,9515
2381~Plundering the Plunderers~18~16~7161~=~i7968~H c8 p2382 w7676
3261~Jorn Skyseer~18~10~3338~3387~~H p905
3281~Stolen Silver~18~9~3464~=~i5061~H p869 w11853,2694
3301~Mura Runetotem~15~10~3448~8385~i10414~H p880 w10820,10821
3369~In Nightmares~25~15~8418~5769~i10649~H p6981 w10657,10658
3370~In Nightmares~25~15~8418~4217~i10649~A p6981 w10657,10658
3513~The Runed Scroll~25~15~~8582~i10621~H i10621
3514~Horde Presence~29~15~8582~=~k8518~H g p3513 w10653,10654
3633~Goblin Engineering~47~30~3494~8126~i10789~s202:200 x3526,3629,3630,3632,3634,3635,3637,4181
3634~Gnome Engineering~47~30~3494~7944~i10789~A s202:200 x3526,3629,3630,3632,3633,3635,3637,4181
3637~Gnome Engineering~47~30~3494~7406~i10789~H s202:200 x3526,3629,3630,3632,3633,3634,3635,4181
3921~Wenikee Boltbucket~14~10~3442~9316~i11142~H p902
3922~Nugget Slugs~15~10~9316~=~i11143:15~H p3921
3923~Rilli Greasygob~18~10~9316~9317~i11146~H p3922
3924~Samophlange Manual~19~10~9317~=~i11149~H p3923 w11855,11854
4021~Counterattack!~20~11~3389~=~i11227~H g p852
4490~Summon Felsteed~40~40~6251~=~~c256
4781~Components for the Enchanted Gold Bloodrobe~34~31~6266~2670~i3577~c256 p1796
4783~Components for the Enchanted Gold Bloodrobe~37~31~6266~=~i6989:10,i6990~c256 p4782
4784~Components for the Enchanted Gold Bloodrobe~37~31~6266~=~i12293,i6991:2,i6265~c256 p4783
4786~The Completed Robe~38~31~6266~=~e~c256 p4784 w6900
4921~Lost in Battle~20~14~3432~=~k10668=Find Mankrik's Wife~H
4962~Shard of a Felhound~40~35~6254~6266~i12648~c256 x4963 p-1799 y
4963~Shard of an Infernal~40~35~6252~6266~i12649~c256 x4962 p-1799 y
4964~The Completed Orb of Dar'Orahil~40~35~6266~=~e~c256 x4975 p4963+4976 w15108,15106
4975~The Completed Orb of Noh'Orahil~40~35~6266~=~e~c256 x4964 p4962+4976 w15107,15105
5041~Supplies for the Crossroads~14~9~3429~=~i12708~H p871
5052~Blood Shards of Agamaggan~21~14~3430~=~i5075~H p878
6128~Gathering the Cure~14~14~3448~=~i2449:5,i15852:5~H m32 c1024 p6127
6129~Curing the Sick~14~14~3448~11802~k12297:10=Sickly Gazelle cured~H m32 c1024 p6128 w15866
6361~A Bundle of Hides~10~10~3483~3615~i16282~H m32
6362~Ride to Thunder Bluff~10~10~3615~8359~i16282~H m32 p6361
6363~Tal the Wind Rider Master~10~10~8359~2995~i16283~H m32 p6362
6364~Return to Jahan~10~10~2995~3483~i16283~H m32 p6363
6365~Meats to Orgrimmar~10~10~3489~3615~i16306~H m130
6382~The Ashenvale Hunt~20~20~3387~12696~~H b6383 x235,742
6384~Ride to Orgrimmar~10~10~3615~6929~i16306~H m130 p6365
6385~Doras the Wind Rider Master~10~10~6929~3310~i16307~H m130 p6384
6386~Return to the Crossroads~10~10~3310~3489~i16307~H m130 p6385
6541~Report to Kadrak~19~17~3429~8582~~H x6542 n6543
6543~The Warsong Reports~19~17~8582~=~i16764,i16763,i16765~H
8680~Windtotem the Elder~60~1~15582~=~~e w21100
8686~High Mountain the Elder~60~1~15588~=~~e w21100
8717~Moonwarden the Elder~60~1~15597~=~~e w21100
]],
[1416] = [[
500~Crushridge Bounty~36~30~2263~=~i2843:9~A
504~Crushridge Warmongers~40~30~2263~=~k2287:15~A g p500 w5249,3763 y
505~Syndicate Assassins~33~26~2276~=~k2240:12,k2241:8~A w3758,3759
510~Foreboding Plans~34~26~o1740,o186420~2276~i3718~A
511~Encrypted Letter~34~30~o1740,o186420~2277~i3521~A
512~Noble Deaths~36~26~2276~=~i3505:7~A p510
514~Letter to Stormpike~34~30~2277~1356~i3521~A p511
522~Assassin's Contract~38~30~~2276~i3668~A i3668
523~Baron's Demise~40~30~2276~=~i3626~A p522
525~Further Mysteries~34~30~1356~2276~i3518~A p514
535~Valik~34~29~2333~=~i3703~H w3601
537~Dark Council~40~30~2276~=~k2318:4,i3672~A p525
551~The Ensorcelled Parchment~40~30~~2277~i3706~A i3706
554~Stormpike's Deciphering~40~28~2277~1356~i3706~A p551
1712~Cyclonian~40~30~6176~=~i3357:8,i3901:30,i6851~c1 p1791
1713~The Summoning~40~30~6176~=~i6894~c1 g p1712
1792~Whirlwind Weapon~40~30~6176~=~~c1 p1713 w6975,6977,6976
6681~The Manor, Ravenholdt~24~24~~6707~k13936=Rite of Cunning~c8 i17126 y
6983~You're a Mean One...~35~30~13636~13418~i17662~H g e p6963
7043~You're a Mean One...~35~30~13636~13433~i17662~A g e p7042
8234~Sealed Azure Bag~52~50~6768~8379~i19775~c8 p8233
8249~Junkboxes Needed~60~50~6707~=~i16885:5~c8 r w20086
8375~Remember Alterac Valley!~60~51~15351~=~i20560:3~A v
8411~Mastering the Elements~50~50~6176~=~i7069,i7067,i7068,i7070~H c64 n8412
8412~Spirit Totem~52~50~6176~=~i20610:8,i20611:8~H c64 p8410
8413~Da Voodoo~52~50~6176~=~i20606:2,i20607:2,i20608:2~H c64 d p8412 w20369,20503,20556
9029~A Bubbling Cauldron~60~1~o181073~=~~e p8984,9028 w22281,22282,22277,22278,22280,22276
]],
[1417] = [[
635~Crystal in the Mountains~35~30~~o138492~~i4614
639~Sigil of Strom~37~32~2703~=~i4440~H g
640~The Broken Sigil~40~32~2703~2706~i4450:11~H g p639 y
641~Sigil of Thoradin~40~32~2706~2703~i4453~H p640
642~The Princess Trapped~37~30~o138492~o2701~i4435:12
643~Sigil of Arathor~41~32~2703~=~i4458~H g p641
644~Sigil of Trollbane~42~32~2703~=~i4466~H g p643
645~Trol'kalar~42~32~2703~o2703~i4467~H g p644
646~Trol'kalar~42~32~o2703~2703~i4468~H g p645 w4508,4507
651~Stones of Binding~38~30~o2701~o2702~i4483,i4484,i4485~p642
652~Breaking the Keystone~42~30~o2702~o2688~i4469~g p651
653~Myzrael's Allies~40~30~o2688~2786~~A p652
655~Hammerfall~34~29~2792~2706~~H
656~Summoning the Princess~50~30~2785~o138492~i4473~g p692 w4743
662~Deep Sea Salvage~40~35~2767~=~i4487,i4489,i4488,i4490~p663 w4511
663~Land Ho!~35~35~2766~2610
664~Drowned Sorrows~40~35~2769~=~k2595:10,k2596:3~w4509
665~Sunken Treasure~40~35~2768~2774~e
666~Sunken Treasure~40~35~2774~=~i4492:10~p665 w4547,4548 y
667~Death From Below~44~35~2610~=~e~p670 w4550,4549
668~Sunken Treasure~40~35~2774~2610~i4493~p666
669~Sunken Treasure~40~35~2610~2487~i4502~p668
670~Sunken Treasure~40~35~2487~2610~i4494~p669
671~Foul Magics~33~30~2706~=~i4495:10~H
672~Raising Spirits~34~29~2706~=~i4512:10~H p655
673~Foul Magics~40~35~2706~=~i4510~H g p671 w4543,4545
674~Raising Spirits~34~29~2706~2792~i4526~H p672
675~Raising Spirits~34~29~2792~2706~~H p674
677~Call to Arms~32~30~2771~=~k2554:10,k2556:10,k2555:8~H p676
678~Call to Arms~38~30~2771~=~k2566:10,k2567:4~H p677
679~Call to Arms~40~30~2771~=~k2570:15,k2571:10~H g p678 w9520,9521 y
680~The Real Threat~40~30~2772~=~i4551~H g p678 w4976,4977
681~Northfold Manor~31~30~2700~=~k2586:10,k2589:6~A
682~Stromgarde Badges~37~30~2700~=~i4506:15~A g p681 w4741 y
684~WANTED: Marez Cowl~39~30~o2713~2700~i4515~A g w4744 y
685~WANTED: Otto and Falconcrest~40~30~o2713~2700~i4516,i4517~A g w5247,4745 y
687~Theldurin the Lost~40~30~2786,2787~2785~~p653,688
688~Myzrael's Allies~40~30~o2688~2787~~H p652
691~Worth Its Weight in Gold~36~30~2788~=~i4503:10,i4522:4,i5040~A
693~Wand over Fist~39~30~2789~=~i4525~A p691
694~Trelane's Defenses~39~30~2789~2788~i4527~A g p693
695~An Apprentice's Enchantment~39~30~2788~2789~~A g p694
696~Attack on the Tower~39~30~2789~=~i4530,i4531,i4532~A g p695
697~Malin's Request~39~30~2789~2708~i4533~A g p696 w4975,15104
701~Guile of the Raptor~37~29~2706~=~i4513:12~H p675
702~Guile of the Raptor~37~29~2706~2792~i4528~H p701
847~Guile of the Raptor~37~29~2792~2706~~H p702 w4546
5146~Elemental Leatherworking~55~40~7869~=~i7077:2,i7079:2,i7075:2,i7081:2~H s165:225 x5145,5148
6622~Triage~45~35~12920~=~e~H s129:225
]],
[1418] = [[
17~Uldaman Reagent Run~42~36~1470~=~i8047:12~A d p2500 w9030
692~The Lost Fragments~41~30~2785~=~i4518,i4519,i4520~p687
703~Barbecued Buzzard Wings~40~33~2817~=~i3404:4~w4457,4609
704~Agmond's Fate~38~30~1344~=~i4610:4~A d p739 w4980
705~Pearl Diving~37~30~2817~=~i4611:9~g w4852,4086,5248
706~Fiery Blaze Enchantments~45~40~2860~=~i4612~A g w5421
708~The Black Box~40~30~~2092~i4613~A r i4613
709~Solution to Doom~40~30~2785~=~i4631~d w4746
710~Study of the Elements: Rock~37~35~2921~=~i4626:10
711~Study of the Elements: Rock~39~35~2921~=~i4627:3~p710
712~Study of the Elements: Rock~42~35~2921~=~i4628:5~p711
713~Coolant Heads Prevail~37~35~2921~=~i3829
714~Gyro... What?~37~35~2921~=~i4389~p713
715~Liquid Stone~37~35~2920~=~i929,i3823~p712+714 w4624,4623
716~Stone Is Better than Cloth~42~35~2920~=~i2868~p712+714 w4979
717~Tremors of the Earth~50~40~2888~=~i4615,i4645~A g p732 w11193,11194,11195,11196 y
718~Mirages~38~35~2860~=~i4629~A
719~A Dwarf and His Tools~35~35~2910~=~i4616~A w4978
720~A Sign of Hope~35~35~o2868~2910~~A
721~A Sign of Hope~35~35~2910~2909~~A d p720
722~Amulet of Secrets~40~35~2909~=~i4635~A d p721
723~Prospect of Faith~40~35~2909~2910~i4635~A p722
724~Prospect of Faith~40~35~2910~2916~i4635~A p723
725~Passing Word of a Threat~40~35~2916~2918~i4622~A p724
726~Passing Word of a Threat~40~35~2918~2916~~A p725
727~To Ironforge for Yagyin's Digest~40~30~2785~2786~i4648~A p709
728~To the Undercity for Yagyin's Digest~40~30~2785~2934~i4648~H p709
732~Tremors of the Earth~43~40~2888~=~i4640~A p718
733~Scrounging~40~35~2860~=~i4630:7~A p718 w4652,4653
734~This Is Going to Be Hard~42~35~2921~2920~~p712+714
735~The Star, the Hand and the Heart~44~30~2786~=~i4646,i4641,i4644~A g p727
737~Forbidden Knowledge~40~30~2786,2934~2785~i4647~p735,736 w4984
738~Find Agmond~38~30~1344~o2875~~A p707 w4982,1529,2776
739~Murdaloc~42~30~o2875~1344~k2945,k2893:12~A p738 w4983
762~An Ambassador of Evil~44~35~2916~2918~i4621~A g p726 w4987
777~This Is Going to Be Hard~42~35~2920~2921~i4846~p734
778~This Is Going to Be Hard~45~35~2921~=~i4847~p777 w2820
782~Broken Alliances~43~40~1068~=~i4640~H
793~Broken Alliances~50~40~1068~=~i4615,i4645~H g p782 w11193,11194,11195,11196 y
1139~The Lost Tablets of Will~45~35~2918~=~i5824~A d p762 w6723
1360~Reclaimed Treasures~43~33~6294~=~i8027~A d
1419~Coyote Thieves~40~30~5394~=~i6166:30~H
1420~Report to Helgrum~40~30~5394~1442~i6167~H
1559~Flash Bomb Recipe~37~30~2817~=~~s202:1 p705 w6672
2198~The Shattered Necklace~41~37~~6826~i7666~A d i7666
2199~Lore for a Price~41~37~6826~=~i2842:5~A d p2198
2200~Back to Uldaman~42~37~6826~6912~~A d p2199
2201~Find the Gems~43~40~6912~o112877~i7669,i7670,i7671~A d p2200
2202~Uldaman Reagent Run~42~36~6868~=~i8047:12~H d p2258 w9030
2203~Badlands Reagent Run II~44~40~6868~=~i7867:3~H g s171:210 p2202
2204~Restoring the Necklace~44~37~o112877~6826~i7672~A d p2201
2240~The Hidden Chamber~40~35~6906~1356~e~A d p2398 w9626,9627
2258~Badlands Reagent Run~39~36~6868~=~i7847:5,i7846:10,i7848:5~H
2278~The Platinum Discs~47~40~o131474~=~e~d
2279~The Platinum Discs~47~40~o131474~5387~i6064~A p2278
2280~The Platinum Discs~47~40~o131474~3978~i6064~H d p2278
2283~Necklace Recovery~41~37~6986~=~i7666~H d
2284~Necklace Recovery, Take 2~41~37~6986~6912~~H d p2283
2318~Translating the Journal~42~37~6912~6868~~H d p2284
2338~Translating the Journal~42~37~6868~=~i7886~H d p2318
2339~Find the Gems and Power Source~44~37~6868~=~i7669,i7670,i7671,i7672~H d p2338
2340~Deliver the Gems~44~37~6868~6986~i7887~H d p2339
2341~Necklace Recovery, Take 3~44~40~6986~6868~~H d p2340 w7888
2342~Reclaimed Treasures~43~33~5651~=~i8026~H d
2361~Restoring the Necklace~44~37~6826~=~~A d p2204 w7673
2398~The Lost Dwarves~40~35~1356~6906~~A d
2418~Power Stones~36~30~2817~=~i8009:8,i8052:8~d w9522,10358,10359
3821~Dreadmaul Rock~52~48~9082~9136~~H
3906~Disharmony of Flame~52~48~9084~=~k9026~H d
3907~Disharmony of Fire~56~48~9084~=~k9017,i11126~H d p3906 w12113,12114,12112,12115
3981~Commander Gor'shak~52~48~9081~9020~~H d p3906
4062~The Rise of the Machines~54~52~9079~2921~i11267~H p4061
4063~The Rise of the Machines~58~52~2921~=~i11268,i11269:10~H d p4062 w12109,12110,12108,12111
4081~KILL ON SIGHT: Dark Iron Dwarves~52~48~o164867~9077~k8891:15,k8890:10,k8892:5~H d
4082~KILL ON SIGHT: High Ranking Dark Iron Officials~54~50~o164868~9077~k8894:10,k8893:10,k8895:10~H d p4081
4122~Grark Lorkrub~58~52~9080~9520~~H d
4132~Operation: Death to Angerforge~58~52~9077~=~k9033~H d p4121 w12059
4134~Lost Thunderbrew Recipe~55~50~9078~=~i11312~H d w3928,6149,11964,12000
4724~The Pack Mistress~59~55~9081~=~k10220~H d w15824,15825,15827
4768~The Darkstone Tablet~60~57~9078~=~i12358~H j w15861,15860
4903~Warlord's Command~60~55~~9077~k9568,k9196,k9237,i12562~H d i12563 w13958,13959,13961,13962,13963
4981~Operative Bijou~59~55~9080~10257~~H d
5145~Dragonscale Leatherworking~55~40~7867~=~i8203:2,i8204:2,i8165:10~H s165:225 x5146,5148
7201~The Last Element~54~48~9078~=~i11129:10~H d w12038
]],
[1419] = [[
2521~To Serve Kum'isha~55~45~7363~=~i8244~w10752
2581~Snickerfang Jowls~50~45~7505~=~i8391:3,i8392:2,i8393~w8410
2583~A Boar's Vitality~50~45~7505~=~i8392:3,i8393:2,i8394~w8411
2585~The Decisive Striker~50~45~7505~=~i8393:3,i8396:2,i8392~w8412
2601~The Basilisk's Bite~50~45~7506~=~i8394:10,i8396:2~w8423
2603~Vulture's Vigor~50~45~7506~=~i8396:10,i8391:2~w8424
2621~The Disgraced One~50~45~7572~7623~~H p2784
2681~The Stones That Bind Us~57~45~7572~=~k7668:9=Servants of Razelikh Freed,k7669:3=Servants of Grol Freed,k7670:3=Servants of Allistarj Freed,k7671:3=Servants of Sevine Freed~p2801
2701~Heroes of Old~57~45~7750~o141980~~p2702 w10659
2702~Heroes of Old~57~45~7572~7750~~p2681
2721~Kirith~58~45~7572~7729~~g p2701
2743~The Cover of Darkness~60~45~7729~7572~~p2721
2744~The Demon Hunter~60~45~7572~7783~e~p2743
2783~Petty Squabbles~57~50~7826~7572~~A
2784~Fall From Grace~50~45~7572~=~e~H
2801~A Tale of Sorrow~57~45~7572~=~e~p2623,2783
3501~Everything Counts In Large Amounts~55~45~7363~=~i10593~w12122
3627~Uniting the Shattered Amulet~60~45~7572~=~i10755,i10753,i10754~g p3626
3628~You Are Rakh'likh, Demon~60~45~7572~=~i10759~g p3627 w10778,10779,10959 y
4128~Ragnar Thunderbrew~55~50~9540~1267~~A d b4126 n4126
7581~The Prison's Bindings~60~60~14463~=~i18603:15~c256 d
7582~The Prison's Casing~60~60~14463~=~i18604:5~c256 g
7583~Suppression~60~60~14463~=~i18605~c256 g p7581+7582 w18602 y
8423~Warrior Kinship~52~50~7572~=~k5993:7~c1
8424~War on the Shadowsworn~52~50~7572~=~k6006:20,k6004:10,k6005:20~c1 p8423
8425~Voodoo Feathers~52~50~7572~=~i20606:2,i20607:2,i20608:2~c1 d p8424 w20521,20130,20517
8647~Bellowrage the Elder~60~1~15563~=~~e w21100
]],
[1420] = [[
8~A Rogue's Deal~5~1~6784~5688~i7628~H w4604,159
354~Deaths in the Family~11~7~1500~=~i2829,i2828,i2830~H
355~Speak with Sevren~10~7~1500~1499~~H p354
356~Rear Guard Patrol~11~6~1495~=~k1529:8,k1532:8~H
358~Graverobbers~8~4~1499~=~k1941:8,k1675:5,i2834:8~H w6063,3439
359~Forsaken Duties~9~6~1499~1495~~H p358
360~Return to the Magistrate~9~6~1495~1499~~H p359
361~A Letter Undelivered~7~4~~1560~i2837~H i2839
362~The Haunted Mills~10~7~1500~=~i2831~H
363~Rude Awakening~1~1~1568~1569~~H m16 b364 n364
364~The Mindless Ones~2~1~1569~=~k1501:8,k1502:8~H w3275,11847
365~Fields of Grief~7~4~1519~1518~i2846:10~H
366~Return the Book~8~5~1498~1497~i3016~H p357
367~A New Plague~6~6~1518~=~i2858:5~H m16 w3382
368~A New Plague~9~6~1518~=~i2859:5~H m16 p367 w3434
369~A New Plague~11~6~1518~=~i2872:4~H m16 p368 w3442
370~At War With The Scarlet Crusade~9~5~1515~=~k1662,k1537:3,k1536:3~H p427
371~At War With The Scarlet Crusade~10~5~1515~=~k1664,k1538:5~H p370
372~At War With The Scarlet Crusade~12~5~1515~=~k1665,k1660:2~H p371 w3445,3071
374~Proof of Demise~7~5~1652~=~i2875:10~H p427 w3435,3437,12299
375~The Chill of Death~8~7~1521~=~i2876:5,i2320~H w3833,5939
376~The Damned~2~2~1661~=~i3265:6,i3264:6~H w6060,2173
380~Night Web's Hollow~4~2~1570~=~k1504:10,k1505:8~H p376 w3270,3273,3272
381~The Scarlet Crusade~4~2~1570~=~i3266:12~H p380 w159,3268,3269,3267,5779
382~The Red Messenger~5~2~1570~=~i2885~H p381 w3277,3276
383~Vital Intelligence~5~2~1570~1515~i2885~H p382
398~WANTED: Maggot Eye~10~6~o711~1515~i3635~H w5941,3444
404~A Putrid Task~6~4~1496~=~i2855:7~H
405~The Prodigal Lich~8~5~1499~1498~i3017~H p358
407~Fields of Grief~7~4~1518~1931~i3035~H p365
408~The Family Crypt~13~7~1499~=~k1534:8,k1530:8,i3082~H p355 w3446,3440
409~Proving Allegiance~12~5~1497~=~k1946~H p366
411~The Prodigal Lich Returns~12~5~1497~1498~i3081~H p409 w5940
426~The Mills Overrun~8~6~1496~=~i3162:5,i3163:3~H p404 w3447,3834
427~At War With The Scarlet Crusade~8~5~1515~=~k1535:10~H p383
445~Delivery to Silverpine Forest~10~9~1518~1937~i3238~H
492~A New Plague~11~6~1518~2211~i3460~H p369
590~A Rogue's Deal~5~1~6784~=~e~H p8
1470~Piercing the Veil~3~1~5667~=~i6281:3~H c256
1478~Halgar's Summons~10~10~5724~5675~~H c256 b1473 n1473
1657~Stinking Up Southshore~60~25~15197~=~k15415:3=Toss Stink Bomb into Southshore~H v e w20557
1818~Speak with Dillinger~10~10~2131,4595~1496~~H c1 x1505
1819~Ulag the Cleaver~10~10~1496~=~k6390~H c1 p1818
1820~Speak with Coleman~10~10~1496~1500~~H c1 p1819
1821~Agamand Heirlooms~11~10~1500~=~i7567,i7568,i7569,i7566~H c1 p1820
1822~Heirloom Weapon~11~10~1500~=~~H c1 p1821 w7115,7117,7116,7118
1881~Speak with Anastasia~10~10~2128~4568~~H m144 c128 b1882 x1883 n1882
1885~Mennet Carkad~10~10~2130~6467~~H m16 c8 x1859
3095~Simple Scroll~1~1~1569~2119~i9546~H m16 c1 p364
3096~Encrypted Scroll~1~1~1569~2122~i9559~H m16 c8 p364
3097~Hallowed Scroll~1~1~1569~2123~i9569~H m16 c16 p364
3098~Glyphic Scroll~1~1~1569~2124~i9574~H m16 c128 p364
3099~Tainted Scroll~1~1~1569~2126~i9578~H m16 c256 p364
3901~Rattling the Rattlecages~3~1~1569~=~k1890:12~H p364 w3274,11851,11852
3902~Scavenging Deathknell~3~2~1740~=~i11127:6~H p376 w11848,11849,11850
5481~Gordo's Task~5~5~10666~10665~i12737:3~H
5482~Doom Weed~6~5~10665~=~i13702:10~H p5481
5650~Garments of Darkness~4~5~2129~=~k12428=Heal and fortify Deathguard Kel~H m16 c16 p5651 w16607
5651~In Favor of Darkness~4~5~2123~2129~~H m16 c16
5663~Touch of Weakness~10~10~2129~4606~~H m16 c16 x5658,5660,5661,5662
5847~Welcome!~1~1~~11945~i14651~H m16 i14651 w13584,13583,13582
5901~A Plague Upon Thee~55~48~11615~=~i15043:100~H y
5902~A Plague Upon Thee~55~48~11615~o177491~~H p5901
6395~Marla's Last Wish~5~3~1661~=~o178090=Samuel's Remains Buried~H p376
8322~Rotten Eggs~60~30~15197~o180570~i20605~H v e
8652~Graveborn the Elder~60~1~15568~=~~e w21100
8902~Dearest Elenia,~60~1~16003~16004~i22265~H x8900,8901 e
]],
[1421] = [[
99~Arugal's Folly~15~9~1938~=~i3218:6~H g p424 w3586,3570,5242
100~Call of Water~23~20~o113791~5895~~H c64 p63
421~Prove Your Worth~10~9~1938~=~k1769:5~H
422~Arugal's Folly~11~9~1938~=~i3155~H p421
423~Arugal's Folly~14~9~1938~=~i3156:6,i3157:3~H p422
424~Arugal's Folly~15~9~1938~=~i3634~H p423
425~Ivar the Foul~12~10~1950~=~i3621~H p430 w3453,3583
428~Lost Deathstalkers~12~10~1952~1950~~H b429 n429
429~Wild Hearts~11~10~1950~1937~i3164:3~H w4597,4596 y
430~Return to Quinn~11~10~1937~1951~i3165~H p429
435~Escorting Erland~11~10~1978~1950~e~H w3455
437~The Dead Fields~14~10~1952~=~i3622,t=Faol's Rest,t=Enter the Dead Fields~H w3454 y
438~The Decrepit Ferry~16~10~1952~o1593~~H p437
439~Rot Hide Clues~16~10~o1593~1952~i3234~H p438 n443
440~The Engraved Ring~16~10~1952~1499~i3234~H p439
441~Raleigh and the Undercity~16~10~1499~2050~i3234~H p440
442~Assault on Fenris Isle~24~10~1952~=~i3623~H g p448 w3461,3462
443~Rot Hide Ichor~17~10~1952~1937~i3236:8~H p438
444~Rot Hide Origins~17~10~1937~1498~i3237~H p443
446~Thule Ravenclaw~16~10~1498~1937~i3250~H p444 w3251
447~A Recipe For Death~12~9~1937~2055~i3253:6,i3254:6~H w3448
448~Report to Hadrec~16~10~1937~1952~~H p446 w2313,3240,2863
449~The Deathstalkers' Report~11~10~1950~1952~i3252~H p435
450~A Recipe For Death~15~9~2055~1937~i3255~H g p447
451~A Recipe For Death~18~9~1937~2055~i3256:6,i3257:6,i3258~H p450 w2458,2459,3451,3582
452~Pyrewood Ambush~15~12~2058~=~e~H g w3450,2818,3449
460~Resting in Pieces~17~12~~o1599~i3317~H i3317
461~The Hidden Niche~18~12~o1599~o112888~i3318~H p460
477~Border Crossings~14~10~2121~o1627~~H
478~Maps and Runes~14~10~o1627~2121~i3353~H p477
479~Ambermill Investigations~16~10~2121~=~i3354:8~H p482
480~The Weaver~22~10~2121~=~i3515~H p479 w3452,3585
481~Dalar's Analysis~14~10~2121~1938~i3353~H p478
482~Dalaran's Intentions~14~10~1938~2121~~H p481
491~Wand to Bethor~18~12~o112888~1498~i3425~H p461 w3457,3458,3581
493~Journey to Hillsbrad Foothills~20~19~1937~2216~i3468~H
516~Beren's Peril~21~16~2121~=~k1974:6,k1973:6~H w5252
530~A Husband's Revenge~20~10~2050~=~i3613~H p441 w3235
3221~Speak with Renferrel~12~10~1952~1937~~H p449
6321~Supplying the Sepulcher~10~10~6389~2226~i16209~H m16
6322~Michael Garrett~10~10~4556~4551~i16210~H m16 p6323
6323~Ride to the Undercity~10~10~2226~4556~i16209~H m16 p6321
6324~Return to Podrig~10~10~4551~6389~i16210~H m16 p6322
8645~Obsidian the Elder~60~1~15561~=~~e w21100
]],
[1422] = [[
105~Alas, Andorhal~60~50~10837~=~i17114~H g p5098 w17759
211~Alas, Andorhal~60~50~10838~=~i17114~A g p5097 w17759
838~Scholomance~55~55~10837~11057~~H p5098
964~Skeletal Fragments~57~55~11057~=~i14619:15~H p838
4971~A Matter of Time~56~53~10667~=~k10717:15~w15812,15813 y
4972~Counting Out Time~56~53~10667~=~i12638:5~p4971 w12650
4984~The Wildlife Suffers Too~54~51~10739~=~k1817:8
4985~The Wildlife Suffers Too~56~51~10739~=~k1816:8~p4984
4986~Glyphed Oaken Branch~56~51~10739~4217~i12663~A p4985 w15804
4987~Glyphed Oaken Branch~56~51~10739~5770~i12663~H p4985 w15804
5021~Better Late Than Never~52~50~10778~o175894
5022~Better Late Than Never~52~50~o175894~10782~i12724~A p5021
5023~Better Late Than Never~52~50~o175894~10781~i12724~H p5021
5050~Good Luck Charm~52~50~3520,8403~10778~i12721~p5048,5049
5051~Two Halves Become One~54~50~10778~=~i12723~p5050 w13473
5058~Mrs. Dalson's Diary~55~52~o175926~=
5060~Locked Away~55~52~o175924~=~i12739~w13474,13475
5092~Clear the Way~52~50~10838~=~k1783:10,k1791:10~A
5093~A Call to Arms: The Plaguelands!~50~50~10880~10837~~H b5096 x5094,5095 n5096
5094~A Call to Arms: The Plaguelands!~50~50~10879~10837~~H b5096 x5093,5095 n5096
5095~A Call to Arms: The Plaguelands!~50~50~10881~10837~~H b5096 x5093,5094 n5096
5096~Scarlet Diversions~53~50~10837~=~e~H
5097~All Along the Watchtowers~56~50~10838~=~k10902=Tower One marked,k10903=Tower Two marked,k10904=Tower Three marked,k10905=Tower Four marked~A p5092
5098~All Along the Watchtowers~56~50~10837~=~k10902=Tower One marked,k10903=Tower Two marked,k10904=Tower Three marked,k10905=Tower Four marked~H g p5096
5154~The Annals of Darrowshire~56~50~10667~=~i12900~p5153
5162~Wrath of the Blue Flight~60~57~10929~10976~~g p5161
5164~Catalogue of the Wayward~60~57~10976~o176192~~g p5162
5166~Breastplate of the Chromatic Flight~60~57~o176192~10976~i12871,i12607:10,i12938:10,i12735:10~g p5164 w12895
5167~Legplates of the Chromatic Defier~60~57~o176192~10976~i12871,i12607:10,i12938:10,i12753:5~g p5164 w12903,12945
5215~The Scourge Cauldrons~53~50~10838~11053~~A p5092
5216~Target: Felstone Field~53~50~11053~o176361~i13194~A p5215 y
5217~Return to Chillwind Camp~53~50~o176361~11053~i13190~A p5216
5219~Target: Dalson's Tears~55~50~11053~o177289~i13195~A p5217 y
5220~Return to Chillwind Camp~55~50~o177289~11053~i13191~A p5219
5222~Target: Writhing Haunt~55~50~11053~o176393~i13197~A p5220 y
5223~Return to Chillwind Camp~55~50~o176393~11053~i13192~A p5222
5225~Target: Gahrron's Withering~58~50~11053~o176392~i13196~A p5223 y
5226~Return to Chillwind Camp~58~50~o176392~11053~i13193~A p5225 y
5228~The Scourge Cauldrons~53~50~10837~11055~~H p5096
5229~Target: Felstone Field~53~50~11055~o176361~i13194~H p5228 y
5230~Return to the Bulwark~53~50~o176361~11055~i13190~H p5229
5231~Target: Dalson's Tears~55~50~11055~o177289~i13195~H p5230 y
5232~Return to the Bulwark~55~50~o177289~11055~i13191~H p5231
5233~Target: Writhing Haunt~55~50~11055~o176393~i13197~H p5232 y
5234~Return to the Bulwark~55~50~o176393~11055~i13192~p5233
5235~Target: Gahrron's Withering~58~50~11055~o176392~i13196~H p5234 y
5236~Return to the Bulwark~58~50~o176392~11055~i13193~H p5235
5237~Mission Accomplished!~58~50~10838~=~~A x5238 p5226 w15799,15801,15800
5238~Mission Accomplished!~58~50~10837~=~~H x5237 p5236 w15799,15801,15800
5342~The Last Barov~60~52~11022~=~i13469~H g p5341 w14022
5344~The Last Barov~60~52~11023~=~i13470~A g p5343 w14023
5401~Argent Dawn Commission~55~50~10840~=~~x5405,5503 w12846
5405~Argent Dawn Commission~55~50~10839~=~~x5401,5503 w12846
5461~The Human, Ras Frostwhisper~60~57~11286~=~i13585~g p5384
5462~The Dying, Ras Frostwhisper~60~57~11286~11036~i13585~g p5461
5465~Soulbound Keepsake~60~57~11036~11286~i13624~g p5464
5504~Mantles of the Dawn~60~55~10856~=~i12844:10~H f529:21000 x5507,5513
5505~The Key to Scholomance~60~55~11056~=~~A p5803 w13704
5507~Mantles of the Dawn~60~55~10857~=~i12844:10~A f529:21000 x5504,5513
5511~The Key to Scholomance~60~55~10837~=~~H p5804 w13704
5514~Mold Rhymes With...~57~55~11057~5411~~H p964 y
5521~Chromatic Mantle of the Dawn~60~55~10857~=~i12844:25~A f529:42000 x5517,5524 w18182
5524~Chromatic Mantle of the Dawn~60~55~10856~=~i12844:25~H f529:42000 x5517,5521 w18182
5533~Scholomance~55~55~10838~11056~~A p5097
5537~Skeletal Fragments~57~55~11056~=~i14619:15~A p5533
5538~Mold Rhymes With...~57~55~11056~5411~~A p5537 y
5803~Araj's Scarab~60~55~11056~=~i14610~A g p5801
5804~Araj's Scarab~60~55~11057~=~i14610~H g p5802
5861~Find Myranda~60~52~1855~11872~i14872~p5848
5862~Scarlet Subterfuge~60~52~11872~1842~i14872~g p5861
5903~A Plague Upon Thee~55~48~11616~=~i15043:100~A y
5904~A Plague Upon Thee~55~48~11616~o177491~~A p5903
5944~In Dreams~60~52~1842~1855,12126~e~g p5862 w15411,15413,15418,15421,16058
6004~Unfinished Business~56~50~11610~=~k10605:2,k1831:2,k1826:2,k1833:2
6023~Unfinished Business~57~50~11610~=~k11613,k11611~p6004
6025~Unfinished Business~58~50~11610~=~e~g p6023
6184~Flint Shadowmore~60~56~332~12425~~A g p6183
6389~A Plague Upon Thee~55~48~o177491~11616~i15044~A p5904
6390~A Plague Upon Thee~55~48~o177491~11615~i15044~H p5902
6569~Oculus Illusions~60~55~11872~=~i16786:20~H j p6568
8414~Dispelling Evil~52~50~10838~1854~i12840:20~A m5 c2
8416~Inert Scourgestones~52~50~1854~10838~i20612~A m5 c2 p8414
8418~Forging the Mightstone~52~50~10838~=~i20606:2,i20607:2,i20608:2~A m5 c2 d p8416 w20620,20504,20512,20505
8714~Moonstrike the Elder~60~1~15594~=~~e w21100
8722~Meadowrun the Elder~60~1~15602~=~~e w21100
]],
[1423] = [[
5065~The Lost Tablets of Mosh'aru~58~40~10460~=~i12411,i12412~g p3528
5142~Little Pamela~55~50~10927~10926~~x5601
5149~Pamela's Doll~55~50~10926~=~i12885~p5142,5601
5152~Auntie Marlene~56~50~10926~10927~~p5149
5153~A Strange Historian~56~50~10927~10667~i12894~g p5152
5168~Heroes of Darrowshire~56~50~11063~=~i12954,i12955~g p5210
5181~Villains of Darrowshire~57~50~11063~=~i12956,i12957~p5210
5206~Marauders of Darrowshire~60~50~11063~=~i13155:5~p5168+5181 y
5210~Brother Carlin~56~50~10667~11063~i13202~p5154
5211~Defenders of Darrowshire~55~50~11063~=~k11064:15=Darrowshire Spirits Freed~p5241
5241~Uncle Carlin~56~50~10926~11063~~p5149
5246~Fragments of the Past~56~53~10304~=~i13313~A p5245
5247~Fragments of the Past~57~53~10304~=~i12655,i11562:5,i16973~A g p5246
5248~Tormented By the Past~58~53~10304~10684~i13347~A p5247
5264~Lord Maxwell Tyrosus~60~55~11039~11034~~g p5263
5265~The Argent Hold~60~55~11034~o176317~~g p5264 w13246,13243,13249
5281~The Restless Souls~60~55~11038~11140~~d
5464~Menethil's Gift~60~57~o176631~11036~i13624~g p5463
5503~Argent Dawn Commission~55~50~11039~=~~x5401,5405 w12846
5513~Mantles of the Dawn~60~55~11536~=~i12844:10~f529:21000 x5504,5507
5517~Chromatic Mantle of the Dawn~60~55~11536~=~i12844:25~f529:42000 x5521,5524 w18182
5542~Demon Dogs~56~52~1855~=~k8596:20,k8597:5,k8598:5
5543~Blood Tinged Skies~56~52~1855~=~k8600:30
5544~Carrion Grubbage~56~52~1855~=~i13853:15
5601~Sister Pamela~55~50~11629~10926~~x5142
5721~The Battle of Darrowshire~60~55~10667~10926~k10936=Accept Redpath's Forgiveness~j p5941 w15723
5742~Redemption~56~52~1855~=~e~p5542+5543+5544
5781~Of Forgotten Memories~57~52~1855~=~i14613~p5742
5845~Of Lost Honor~58~52~1855~=~i14625~p5781
5846~Of Love and Family~58~52~1855~11936~~p5845
5941~Return to Chromie~60~50~11063~10667~i15314~p5206
5942~Hidden Treasures~60~50~10926~o177544~i15328~p5721 w15855,15856,15857
6021~Zaeldarr the Outcast~55~50~11038~=~i15785
6022~To Kill With Purpose~58~54~11878~=~i15448~H
6024~Hameya's Plea~60~54~o177667~o177675~i15767~w15814,15815
6026~That's Asking A Lot~58~54~11033~=~i12359:2,i11128,i10562:8,i10560:8
6041~When Smokey Sings, I Get Violent~58~54~11033~=~k12247:8=Scourge Structures Destroyed~g p6026 w5951,17523,16992,16993
6042~Un-Life's Little Annoyances~58~54~11878~=~k8601:20,k8602:10~H
6133~The Ranger Lord's Behest~60~54~11878~=~k8565:8,k8564:8,k8563:8,i15847~H
6135~Duskwing, Oh How I Hate Thee...~60~56~11878~=~i15850~H g p6022+6042+6133 w16994,16995
6136~The Corpulent One~60~56~11878~=~k11896~H g p6022+6042+6133 w17002,17003,17004
6144~The Call to Command~60~56~11878~2425~~H p6135+6136
6145~The Crimson Courier~60~56~2425~11878~i15868~H g p6144
6146~Nathanos' Ruse~60~56~11878~11898~i13852,i15875~H g p6145 y
6147~Return to Nathanos~60~56~11898~11878~~H g p6146
6148~The Scarlet Oracle, Demetria~60~56~11878~=~k12339~H g p6147 w16996,16997,16998
6164~Augustus' Receipt Book~55~50~12384~=~i15884
6185~The Eastern Plagues~60~56~12425~=~i16003,i16001,i16002,e~A g p6184
6187~Order Must Be Restored~60~56~1748~=~k11878~A j p6186 w16996,16997,16998
7621~A Warning~60~60~14494~=~~c16
7622~The Balance of Light and Shadow~60~60~14494~=~e~c16 w18659
8650~Snowcrown the Elder~60~1~15566~=~~e w21100
8688~Windrun the Elder~60~1~15592~=~~e w21100
8929~In Search of Anthion~60~58~16013~16016~~A p8926,8931,8932,8933,8934,8935,8936,8937
8930~In Search of Anthion~60~58~16012~16016~~H p8927,8938,8939,8940,8941,8942,8943,8944
8946~Proof of Life~60~58~16031~16016~i22139~p8945
8947~Anthion's Strange Request~60~58~16016~=~i11371:3,i12810:20,i14342:3,i15407:4~p8946
9085~Shadows of Doom~60~55~16361~=~k16143~g e w23123,23122
9121~The Dread Citadel - Naxxramas~60~60~16116~=~i12363:5,i20725:2,i12811~f529:9000 x9122,9123
9122~The Dread Citadel - Naxxramas~60~60~16116~=~i12363:2,i20725~f529:21000 x9121,9123
9123~The Dread Citadel - Naxxramas~60~60~16116~=~~f529:42000 x9121,9122
9124~Cryptstalker Armor Doesn't Make Itself...~60~55~16132~=~i22525:30~w22524
9126~Bonescythe Digs~60~55~16131~=~i22526:30~w22524
9128~The Elemental Equation~60~55~16116~=~i22527:30~w22523
9131~Binding the Dreadnaught~60~55~16112~=~i22528:30~w22523
9136~Savage Flora~60~55~16135~=~i22529:30~w22524,22523
9141~They Call Me "The Rooster"~60~55~16212~=~i12844~w22568
9153~Under the Shadow~60~58~16361~=~i22484:10~e w23123,23122
9247~The Keeper's Call~60~60~~16281~i22723~e i22723 w23123,23122
9295~Letter from the Front~60~55~~16281~i22932~e i22977
9299~Note from the Front~60~55~~16281~i22945~e i22972
9300~Page from the Front~60~55~~16281~i22946~e i22974
9301~Envelope from the Front~60~55~~16281~i22930~e i22970
9302~Missive from the Front~60~55~~16281~i22944~e i22973
9304~Document from the Front~60~55~~16281~i22948~e i22975
9664~Establishing New Outposts~60~55~17069~=~k17689=Capture Crown Guard Tower,k17690=Capture Eastwall Tower,k17696=Capture Northpass Tower,k17698=Capture Plaguewood Tower~A v
9665~Bolstering Our Defenses~60~55~17072~=~k17689=Capture Crown Guard Tower,k17690=Capture Eastwall Tower,k17696=Capture Northpass Tower,k17698=Capture Plaguewood Tower~H v
]],
[1424] = [[
494~Time To Strike~20~19~2214~2215~~H
496~Elixir of Suffering~22~19~2216~=~i3476:10,i3477~H
498~The Rescue~22~17~2229~=~o1721=Rescue Drull,o1722=Rescue Tog'thar~H w3734,3752,3733
499~Elixir of Suffering~22~19~2216~2230~i3495~H p496
501~Elixir of Pain~24~21~2216~=~i3496:10~H w3735,2230,3741,6482
502~Elixir of Pain~24~21~2216~2274~i3497~H p501
503~Gol'dir~36~29~2229~2316~i3704,e~H p533
506~Blackmoore's Legacy~36~29~2316~2229~~H p503
507~Lord Aliden Perenolde~42~29~2229~2317~k2423~H p506
508~Taretha's Gift~40~29~2317~2229~i3498~H p507 w3764,3765
509~Elixir of Agony~28~24~2216~=~i3502:6~H w2459,929
513~Elixir of Agony~28~24~2216~2055~i3506~H p509
515~Elixir of Agony~30~24~2055~2216~i3388,i3509:5,i3510:5~H p513 w3749,3747 y
517~Elixir of Agony~30~24~2216~=~i3517~H g p515
518~The Crown of Will~39~34~2278~=~k2254:14~H g y
519~The Crown of Will~41~34~2278~=~i3550,i3551,i3552~H g p518
520~The Crown of Will~43~34~2278~=~i3553,i3554~H g p519
521~The Crown of Will~43~34~2278~2227~i3554~H p520 w4430
524~Elixir of Agony~30~24~2216~o1728~i3520~H p517
527~Battle of Hillsbrad~24~19~2215~=~k2266:6,k2360:6,k232,k2403~H
528~Battle of Hillsbrad~25~19~2215~=~k2267:15~H p527
529~Battle of Hillsbrad~26~19~2215~=~k2404,k2265:4,i3564~H p528
532~Battle of Hillsbrad~26~19~2215~=~k2335,k2387:5,o1761=Hillsbrad Proclamation destroyed,i3657~H p529 y
533~Infiltration~34~29~2229~=~i3601~H p498
536~Down the Coast~30~25~2228~=~k2377:10,k2376:10~A
539~Battle of Hillsbrad~28~19~2215~=~k2305,k2269:10~H p532
541~Battle of Hillsbrad~30~19~2215~=~k2344:10,k2345:8,k2346:4,k2304~H g p539 y
544~Prison Break In~34~30~2410~=~i3691,i3689,i3690,i3688~H
545~Dalaran Patrols~35~30~2410~=~k2358:6,k2359:8~H p544 y
546~Souvenirs of Death~25~20~2418~=~i3692:30~H p527 w3739
547~Humbert's Sword~30~26~2419~=~i3693~H g w3750,3751
549~WANTED: Syndicate Personnel~22~17~o1763~2215~k2260:10,k2261:10~H
550~Battle of Hillsbrad~32~19~2215~2425~i3701~H p541 w3760,6282,3761,3822
552~Helcular's Revenge~33~29~2429~=~i3708~H
553~Helcular's Revenge~33~29~2429~o1767~o1768=Flame of Azel charged,o1769=Flame of Veraz charged,o1770=Flame of Uzel charged~H p552 y
555~Soothing Turtle Bisque~31~28~2430~=~i3712:10,i3713~A w3737,3729
556~Stone Tokens~32~30~2437~=~i3714:10~H
557~Bracers of Binding~34~30~2437~=~i3715:4~H p556
559~Farren's Proof~32~25~2228~=~i3716:10~A p536
560~Farren's Proof~32~25~2228~2263~i3717~A p559
561~Farren's Proof~32~25~2263~2228~~A p560
562~Stormwind Ho!~32~25~2228~=~k2369:10,k2371:10~A p561 w3755
563~Reassignment~32~25~2228~2439~i3721~A p562
564~Costly Menace~34~30~2382~=~k2406:8,k2407:10~A w3736,3728,3753,3754
565~Bartolo's Yeti Fur Cloak~34~29~2438~=~i2997,i2321,i3719,i3720:10~A w2805
566~WANTED: Baron Vardus~40~35~o1763~2215~i3626~H w2231
567~Dangerous!~28~19~o2008~2215~k2448,k2449,k2450,k2451~H w3732,3742,3743,5250
657~Hints of a New Plague?~36~30~2712~2713~~A p658
658~Hints of a New Plague?~36~30~2712~=~i4482~A p659
659~Hints of a New Plague?~33~30~2711~2712~~A
660~Hints of a New Plague?~37~30~2713~2712~e~A p657
661~Hints of a New Plague?~37~30~2712~2711~~A p660 w15455,15456
676~The Hammer May Fall~32~30~2770~2771~k2562:8,k2564:10~H
1658~Crashing the Wickerman Festival~60~25~15199~=~e~A v e w20557 y
2480~Hinott's Assistance~20~20~2391~=~e~H c8 p2479 w8095
7321~Soothing Turtle Bisque~31~28~2393~=~i3712:10,i3713~H s185:1 w3737,3729
7645~Manna-Enriched Horse Feed~60~60~2357~=~i13724:20~A m5 c2 p-7643 w18775
8373~The Power of Pine~60~25~15199~=~e~A v e w20557
8409~Ruined Kegs~60~25~o180570~15197~~H v e p8322 w20557
]],
[1425] = [[
77~A Sticky Situation~48~42~7801~=~i8684:10~H p650
485~Find OOX-09/HL!~48~43~~7806~i8704~i8704
836~Rescue OOX-09/HL!~48~43~7806~7406~e~p485 w9645,9646
1444~Return to Fel'Zerul~44~38~5598~1443~~H p1429
1450~Gryphon Master Talonaxe~43~38~5635~5636~~A p1449
1451~Rhapsody Shindigger~43~38~5636~5634~~A p1450
1452~Rhapsody's Kalimdor Kocktail~43~38~5634~=~i6257:3,i6258:3,i6259:3~A p1451
1469~Rhapsody's Tale~43~38~5634~5384~i6287~A p1452
2742~Rin'ji is Trapped!~47~42~7780~o142127~e~H
2782~Rin'ji's Secret~47~42~o142127~7825~i8724~H p2742
2877~Skulk Rock Clean-up~48~40~7884~=~k2655:10,k2656:10~A
2880~Troll Necklace Bounty~45~40~7884~=~i9259:5~A
2932~Grim Message~42~35~2497~=~e~H
2933~Venom Bottles~43~40~o142702,o142703,o142704~2216~i9321~H
2934~Undamaged Venom Sac~45~40~2216~=~i9322~H p2933
2935~Consult Master Gadrin~45~40~2216~3188~~H g p2934
2937~Summoning Shadra~55~40~3188~2216~i9324~H g p2936
2938~Venom to the Undercity~55~40~2216~2055~i9436~H p2937 w9649,9650,10686
2988~Witherbark Cages~45~40~5636~=~o144066=Check First Cage,o144067=Check Second Cage,o144068=Check Third Cage~A
2989~The Altar of Zul~48~40~5636~=~e~A p2988
2990~Thadius Grimshade~47~40~5636~8022~i9468~A p2989
2992~The Divination~47~40~8022~=~e~A p2991
2993~Return to the Hinterlands~47~40~8022~5636~~A g p2992
2994~Saving Sharpbeak~53~40~5636~=~o144070=Open Sharpbeak's Cage~A g p2993 w9651,9652
4787~The Ancient Egg~50~40~8579~=~i12402~g p3527
7815~Snapjaws, Mon!~50~44~14740~=~k2505:15~H w19022
7816~Gammerita, Mon!~48~44~14740~=~i19023~H g p7815
7828~Stalking the Stalkers~48~44~14741~=~k2926:15,k2925:15~H y
7829~Hunt the Savages~48~44~14741~=~k2929:20~H
7830~Avenging the Fallen~48~44~14741~=~i19025~H
7839~Vilebranch Hooligans~48~44~14737~=~i19033~H
7840~Lard Lost His Lunch~49~44~14731~=~i19034~H w19035
7841~Message to the Wildhammer~48~44~14738~=~k2692:15,k2691:15,k2694:15,k2693:15~H v
7842~Another Message to the Wildhammer~48~44~14738~=~i4589:10~H v p7841
7843~The Final Message to the Wildhammer~50~44~14738~=~e~H v p7842 w19119
7844~Cannibalistic Cousins~48~44~14739~=~k4466:30,k4467:15~H
7845~Kidnapped Elder Torntusk!~51~46~14736~14757~~H g
7846~Recover the Key!~51~46~14757~=~i19064~H g p7845
7847~Return to Primal Torntusk~51~46~14757~14736~~H g p7846 w19114,19115
7849~Separation Anxiety~50~46~14741~=~i19069,i19070~H g w19117,19116
7850~Dark Vessels~50~46~14736~=~i19071:10~H g w19118
7861~WANTED: Vile Priestess Hexx and Her Minions~51~46~o179913~14736~k7995,k2648:20~H g w19159,19121
7862~Job Opening: Guard Captain of Revantusk Village~51~46~o179913~14736~k2643:20,k2645:20,k2646:20,k2647:20~H g w19120
8273~Oran's Gratitude~47~42~7825~=~~H p2782 w20643,20642
8643~Highpeak the Elder~60~1~15559~=~~e w21100
]],
[1426] = [[
170~A New Threat~2~1~713~=~k707:6,k724:6~A p179 w6185,2172,6173
179~Dwarven Outfitters~1~1~658~=~i750:8~A w719,6171,2547
182~The Troll Cave~4~1~786~=~k706:14~A w961,2047,2048,2195,5761
183~The Boar Hunter~3~1~714~=~k708:12~A w79,61
218~The Stolen Journal~5~1~786~=~i2004~A p182 w6176,5581
233~Coldridge Valley Mail Delivery~3~1~658~714~i2187~A p179
234~Coldridge Valley Mail Delivery~4~1~714~786~i2188~A p233
282~Senir's Observations~5~1~786~1965~i2619~A p218
287~Frostmane Hold~9~7~1252~=~k1123:5,e~A p420 w3216,2900
291~The Reports~10~1~1252~1274~i2628~A p287
310~Bitter Rivals~6~2~1375~o270~i2548~A
311~Return to Marleth~7~2~o270~1375~i2666~A p310
312~Tundra MacGrann's Stolen Stash~12~7~1266~=~i2667~A w6177,10550
313~The Grizzled Den~7~4~1377~=~i2671:8~A
314~Protecting the Herd~12~6~1265~=~i3627~A g w10549,2817,3103
315~The Perfect Stout~9~5~1374~=~i2676:6~A w2905,2326
317~Stocking Jetsteam~6~2~1378~=~i769:4,i6952:2~A
318~Evershine~7~2~1378~1374~~A p317
319~A Favor for Evershine~8~2~1374~=~k1196:6,k1127:8,k1201:8~A p318
320~Return to Bellowfiz~8~2~1374~1378~i2696~A p319 w1011,1010,10547
384~Beer Basted Boar Ribs~7~5~1267~=~i2886:6,i2894~A w2888,2889
400~Tools for Steelgrill~5~2~1872~1376~i2999~A
412~Operation Recombobulation~10~7~1269~=~i3083:8,i3084:8~A w3152,3153
413~Shimmer Stout~10~8~1374~1959~i3085~A p315
414~Stout to Kadrell~10~8~1959~1340~i3086~A p413
415~Rejold's New Brew~10~8~1872~1374~~A b413 w3087 n413
417~A Pilot's Revenge~11~8~o2059~1960~i3183~A p419 w2218,1009 y
419~The Lost Pilot~10~8~1960~o2059~~A w3151
420~Senir's Observations~5~1~1965~1252~i2619~A p282
432~Those Blasted Troggs!~9~5~1254~=~k1115:6~A
433~The Public Servant~11~6~1977~=~k1117:10~A
466~Search for Incendicite~22~20~1377~=~i3340:6~A w3565
467~Stonegear's Search~23~20~1340,2092~1377~~A b466 n466
1599~Beginnings~4~1~460~=~i6753:3~A c256
1654~The Test of Righteousness~22~20~6181~=~i6994,i6993,i6895,i7083~A m5 c2 d p1653
1679~Muren Stormpike~10~10~1229~6114~~A c1 x1638,1684
1784~The Tome of Divinity~13~12~6177~6178~i6847~A m4 c2 p1783
1806~The Test of Righteousness~22~20~6181~=~~A m5 c2 p1654 w6953
1879~Speak with Bink~10~10~1228~5144~~A m65 c128 x1860
2160~Supplies to Tannok~5~1~6782~6806~i7646~A w117,159
2218~Road to Salvation~10~10~1234~5165~~A c8 b2238 x2205,2241 n2238
2239~Onin's Report~10~10~6886~5165~i7715~A c8 p2238 w7298
2299~To Hulfdan!~16~16~1234~5165~~A c8 b2298 n2298
2841~Rig Wars~35~25~3412~=~i9153,i9299~H d w9623,9624,9625
2842~Chief Engineer Scooty~35~25~3413~7853~~H d p-2841
2843~Gnomer-gooooone!~35~20~7853~=~i9173~H d p2842 w9173 y
2904~A Fine Mess~30~24~7850~7853~e~d w9535,9536
2922~Save Techbot's Brain!~26~20~7944~=~i9277~A d
2923~Tinkmaster Overspark~26~20~7917~7944~~A d b2922 n2922
2924~Essential Artificials~30~24~6169~=~i9278:12~A d
2925~Klockmort's Essentials~30~24~6142~6169~~A d b2924 n2924
2926~Gnogaine~27~20~1268~=~i9284~A d p2927
2927~The Day After~27~20~6569~1268~~A d
2928~Gyrodrillmatic Excavationators~30~20~6579~=~i9309:24~A d w9608,9609
2929~The Grand Betrayal~35~25~7937~=~k7800~A d w9623,9624,9625
2930~Data Rescue~30~25~7950~=~i9316~A d w9605,9604
2931~Castpipe's Task~28~25~4077~7950~~A d b2930 n2930
2945~Grime-Encrusted Ring~34~28~~o142487~~d i9326 y
2947~Return of the Ring~34~28~o142487~6826~i9362~A d p2945
2949~Return of the Ring~34~28~o142487~3412~i9362~H d p2945
2951~The Sparklematic 5200!~30~25~o142487~=~i9308~d
2952~The Sparklematic 5200!~30~25~o142487~=~~d p2951 w9363
2962~The Only Cure is More Green Glow~30~20~1268~=~i9365~A d p2926 y
2997~Tome of Divinity~12~12~1232~6179~~A m4 c2 x2999,3000
3106~Simple Rune~1~1~658~912~i9543~A m4 c1 p179
3107~Consecrated Rune~1~1~658~926~i9563~A m4 c2 p179
3108~Etched Rune~1~1~658~895~i9566~A m4 c4 p179
3109~Encrypted Rune~1~1~658~916~i9550~A m4 c8 p179
3110~Hallowed Rune~1~1~658~837~i9556~A m4 c16 p179
3112~Simple Memorandum~1~1~658~912~i9544~A m64 c1 p179
3113~Encrypted Memorandum~1~1~658~916~i9558~A m64 c8 p179
3114~Glyphic Memorandum~1~1~658~944~i9573~A m64 c128 p179
3115~Tainted Memorandum~1~1~658~460~i9577~A m64 c256 p179
3361~A Refugee's Quandary~3~3~8416~=~i10438,i16313,i16314~A
3364~Scalding Mornbrew Delivery~5~4~12738~836~i10439~A
3365~Bring Back the Mug~5~4~836~12738~i10440~A p3364
4126~Hurley Blackbreath~55~50~1267~=~i11312~A d w12003,11964,12000
4601~The Sparklematic 5200!~30~25~o175084~=~i9308~d
4602~The Sparklematic 5200!~30~25~o175085~=~i9308~d
4605~The Sparklematic 5200!~30~25~o175084~=~~d p4601 w9363
4606~The Sparklematic 5200!~30~25~o175085~=~~d p4602 w9363
5541~Ammo for Rumbleshot~6~5~1694~1243~i13850~A
5625~Garments of the Light~4~5~1226~=~k12427=Heal and fortify Mountaineer Dolf~A m4 c16 p5626 w16605
5626~In Favor of the Light~4~5~837~1226~~A m4 c16
5630~Returning Home~10~10~1226~11401~~A m8 c16 x5628,5629,5631,5632,5633
5635~Desperate Prayer~10~10~1226~376~~A m5 c16 x5634,5636,5637,5638,5639
5841~Welcome!~1~1~~11941~i14647~A m68 i14647 w13584,13583,13582
6064~Taming the Beast~10~10~1231~=~i15911~A m4 c4 y
6074~The Hunter's Path~10~10~895~1231~~A m4 c4 x6075,6076 n6064
6084~Taming the Beast~10~10~1231~=~i15913~A m4 c4 p6064 y
6085~Taming the Beast~10~10~1231~=~i15908~A m4 c4 p6084 y
6086~Training the Beast~10~10~1231~10090~~A m4 c4 p6085
8149~Honoring a Hero~60~30~15011~=~e~A e w20009
8653~Goldwell the Elder~60~1~15569~=~~e w21100
9261~Investigate the Scourge of Ironforge~10~1~16484~=~i22892:3,e~e
]],
[1427] = [[
3181~The Horn of the Beast~48~40~~3836~i10005~A g i10000
3367~Suntara Stones~48~40~8284~o175704~e~A
3368~Suntara Stones~48~40~o175704~8256~i10443~A p3367
3372~Release Them~52~40~8417~o148498~i10442~A g p3371
3377~Prayer to Elune~50~40~8436~=~e~A
3378~Prayer to Elune~50~40~8436~4090~i10458~A p3377 w10745,10746
3379~Shadoweaver~50~46~8439~=~k8442:5~s197:230 w10461
3385~The Undermarket~50~46~8439~=~k8444,k8447,i10467~g s197:1 p3379 w10462,10479
3402~The Undermarket~50~43~8439~6568~~s197:1 p3385 w10463
3441~Divine Retribution~48~40~8479~=~e
3442~The Flawless Flame~48~40~8479~=~i10509:4,i10511:4~p3441
3443~Forging the Shaft~48~40~8479~=~i10551:8~p3442
3452~The Flame's Casing~50~40~8479~=~i10552~g p3443
3453~The Torch of Retribution~50~40~8479~=~e~p3452
3454~The Torch of Retribution~50~40~8479~o149047~~p3453 w10515
3462~Squire Maltrake~50~40~8479~8509~~p3454
3463~Set Them Ablaze!~52~40~8509~=~o149025=Western Tower Ablaze,o149030=Southern Tower Ablaze,o149031=Eastern Tower Ablaze,o149032=Northern Tower Ablaze~g p3462 w10742,10743,10744
3481~Trinkets...~50~40~o149502~=~~p3463 w10569
3566~Rise, Obsidion!~52~45~8417~8256~i10447,i10446~A g p3372 w10740,10741,10739
4449~Caught!~45~43~o173265~=~k5839:8,i4306:15
4450~Ledger from Tanaris~46~43~o173265~5411~i11727,i11725:20,i11724,i11723~p4449 w11860,11861
4451~The Key to Freedom~47~43~~o173265~i11818~i11818
5144~Elemental Leatherworking~55~40~7868~=~i7077:2,i7079:2,i7075:2,i7081:2~A s165:225 x5141,5143
7701~WANTED: Overseer Maltorius~50~45~o179827~14634~i18946~g w19128,19127
7704~Look at the Size of It!~50~45~~14628~i18950~i18950 w18951
7722~What the Flux?~50~45~14624~=~i18922
7723~Curse These Fat Fingers~49~45~14627~=~k5854:20~w19126
7724~Fiery Menace!~49~45~14627~=~k5858:20=Searing Lava Spider~w19125
7727~Incendosaurs? Whateverosaur is More Like It~49~45~14627~=~k9318:20~w19141
7728~STOLEN: Smithing Tuyere and Lookout's Spyglass~48~45~o179827~14626~i18959,i18960~w19124,19123
7729~JOB OPPORTUNITY: Culling the Competition~48~45~o179827~14626~k5846:15,k5844:15
8651~Ironband the Elder~60~1~15567~=~~e w21100
8961~Three Kings of Flame~60~58~16033~=~i21987,i21988,i21989,i22014~j p8960,9032 y
8962~Components of Importance~60~58~16033~=~i22226~g x8963,8964,8965 p8961
8963~Components of Importance~60~58~16033~=~i22227~g x8962,8964,8965 p8961
8964~Components of Importance~60~58~16033~=~i22228~g x8962,8963,8965 p8961
8965~Components of Importance~60~58~16033~=~i22229~g x8962,8963,8964 p8961
8966~The Left Piece of Lord Valthalak's Amulet~60~58~16033~=~k16080,i21984~d p8962 y
8985~More Components of Importance~60~58~16033~=~i22227~g p8964,8970 w22192,22193
8986~More Components of Importance~60~58~16033~=~i22226~g p8965,8970 w22192,22193
8987~More Components of Importance~60~58~16033~=~i22228~g p8962,8970 w22192,22193
8988~More Components of Importance~60~58~16033~=~i22229~g p8963,8970 w22192,22193
8989~The Right Piece of Lord Valthalak's Amulet~60~58~16033~=~k16080,i22048~d p8986 y
8994~Final Preparations~60~58~16033~=~i22138:40,i13512~j p8989,8990,8991,8992
8995~Mea Culpa, Lord Valthalak~60~58~16033~16073~k16042,i22048~j p8994
8996~Return to Bodley~60~58~16073~16033~i22056~p8995 w22057,22344
]],
[1428] = [[
3801~Dark Iron Legacy~52~48~8888~=~e~d
3802~Dark Iron Legacy~52~48~8888~o164689~i10999~d p3801 w11000
3822~Krom'Grul~53~48~9136~9082~i11058~H p3821 w11869
3823~Extinguish the Firegut~52~48~9177~=~k7034:15,k7033:7,k7035:7~A
3824~Gor'tesh the Brute Lord~53~48~9177~=~i11080~A p3823
3825~Ogre Head On A Stick = Party~53~48~9177~=~o160840=Gor'tesh Head Planted~A p3824 w11867,11868
4022~A Taste of Flame~54~52~9459~=~i10575,t=Proof Presented~x4023 p3481 y
4023~A Taste of Flame~54~52~9459~=~i10575~g x4022
4024~A Taste of Flame~58~52~9459~=~i11230~d p4022,4023 w12066,12082,12083
4061~The Rise of the Machines~54~52~9079~=~i11266:10~H
4121~Precarious Predicament~58~52~9520~9080~i11286,e~H d p4122
4123~The Heart of the Mountain~55~50~9536~=~i11309~d
4136~Ribbly Screwspigot~53~48~9544~=~i11313~d w11865,11963,12049
4182~Dragonkin Menace~54~48~9562~=~k7047:15,k7040:10,k7041:4,k7044~A g
4183~The True Masters~54~48~9562~344~i11366~A p4182
4184~The True Masters~54~48~344~1748~i11367~A p4183
4185~The True Masters~54~48~1748~=~e~A p4184
4186~The True Masters~54~48~1748~344~i11368~A p4185
4223~The True Masters~54~48~344~9560~~A p4186
4224~The True Masters~54~48~9560~=~e~A p4223
4241~Marshal Windsor~54~48~9560~9023~~A d p4224
4262~Overmaster Pyron~52~48~9561~=~k9026~A d
4263~Incendius!~56~48~9561~=~k9017~A d p4262 w12113,12114,12112,12115
4283~FIFTY! YEP!~56~50~9177~=~i11467:50~A
4286~The Good Stuff~56~50~9177~=~i11468:20~A d w11883
4296~Tablet of the Seven~50~50~9536~=~i11470
4701~Put Her Down~59~55~9562~=~k10220~A d w15824,15825,15827
4726~Broodling Essence~52~50~10267~=~i12283:8~y
4729~Kibler's Exotic Pets~59~55~10260~=~i12263~d w12264
4734~Egg Freezing~60~57~10267~=~i12286~j w12144 y
4735~Egg Collection~60~57~10267~=~i12241:8~j p4734 y
4764~Doomrigger's Clasp~60~57~9565~=~i12352~A j
4765~Delivery to Ridgewell~60~57~9565~2285~i12437~A p4764 w15861,15860
4808~Felnok Steelspring~54~50~10267~10468~i12438~p4726
4862~En-Ay-Es-Tee-Why~59~55~10260~=~i12530:15~d w12529
4866~Mother's Milk~60~55~9563~=~e~d w15873
5081~Maxwell's Mission~60~55~9560~=~k9237,k9196,k9568~A d p5002 w13958,13959,13961,13962,13963
5089~General Drakkisath's Command~60~55~~9560~i12780~A d i12780
5102~General Drakkisath's Demise~60~55~9560~=~k10363~A j p5089 w13966,13968,13965
5522~Leonid Barthalomew~60~57~10267~11036~i13761~d p4735
7563~Rage of Blood~58~60~14436~=~i18590:30~c256 p7562
7564~Wildeyes~58~60~14436~14437~i18591~c256 p7563
7623~Lord Banehollow~58~60~14437~9516~~c256
7626~Bell of Dethmoora~60~60~14436~14437~i9264:10~c256 p7564+7625
7627~Wheel of the Black March~60~60~14436~14437~i14344:6,i11370:25~c256 p7564+7625
7628~Doomsday Candle~60~60~14436~14437~i15416:35~c256 p7564+7625
7629~Imp Delivery~60~60~14437~=~k14500=Parchment Created~c256 d p7564+7625 y
7630~Arcanite~60~60~14437~=~i12360:3~c256 p7626+7627+7628
7631~Dreadsteed of Xoroth~60~60~14436~14504~k14502~c256 d p7629+7630
8636~Rumblerock the Elder~60~1~15557~=~~e w21100
8683~Dawnstrider the Elder~60~1~15585~=~~e w21100
]],
[1429] = [[
6~Bounty on Garrick Padfoot~5~2~823~=~i182~A p18 w6076,60,3070
7~Kobold Camp Cleanup~2~1~197~=~k6:10~A p783
11~Riverpaw Gnoll Bounty~10~6~963~=~i782:8~A w2249,2238
15~Investigate Echo Ridge~3~1~197~=~k257:10~A p7
18~Brotherhood of Thieves~4~2~823~=~i752:12~A p783 w2224,5580,1161,5579,1159
21~Skirmish at Echo Ridge~5~1~197~=~k80:12~A p15 w2186,2691,11192
33~Wolves Across the Border~2~1~196~=~i750:8~A p5261 w80,6070
35~Further Concerns~10~7~240~261~~A p40
37~Find the Lost Guards~10~7~261~o55~~A p35
39~Deliver Thomas' Report~10~7~261~240~~A p71
40~A Fishy Peril~10~7~241~240~~A
45~Discover Rolf's Fate~10~7~o55~o56~~A p37
46~Bounty on Murlocs~10~7~261~=~i780:8~A w4840,1158,1008
47~Gold Dust Exchange~7~4~241~=~i773:10~A w1191
52~Protect the Frontier~10~7~261~=~k118:8,k822:5~A w858
54~Report to Goldshire~5~1~197~240~i745~A p21 w6078
59~Cloth and Leather Armor~10~7~240~278~i748~A p39 w1171,2237
60~Kobold Candles~7~3~253~=~i772:8~A w1434
61~Shipment to Stormwind~7~3~253~279~i957~A p60 w1178,1177,2454
62~The Fargodeep Mine~7~4~240~=~e~A
71~Report to Thomas~10~7~o56~261~i735~A p45
76~The Jasperlode Mine~10~4~240~=~e~A p62
83~Red Linen Goods~9~4~278~=~i1019:6~A w2575,983
84~Back to Billy~6~5~246~247~i962~A p86
85~Lost Necklace~6~5~246~247~~A
86~Pie for Billy~6~5~247~246~i769:4~A p85
87~Goldtooth~8~5~247~246~i981~A p84 w1359
88~Princess Must Die!~9~6~244~=~i1006~A w1173,1182,11191
106~Young Lovers~6~5~251~252~i1208~A
107~Note to William~6~5~248~253~i1252~A p111
109~Report to Gryan Stoutmantle~10~9~233,237,240~234~~A
111~Speak with Gramma~6~5~252~248~~A p106
112~Collecting Kelp~7~5~253~=~i1256:4~A p107
114~The Escape~7~5~253~251~i1257~A p112 w118
123~The Collector~10~7~~240~i2223~A i1307
147~Manhunt~10~7~240~=~i2239~A p123 w1360,1183
176~WANTED: "Hogger"~11~5~o68,o156561~240~i1931~A g w6085,6084,6215 y
239~Westbrook Garrison Needs Help!~10~6~240~963~~A b11 p76 n11
783~A Threat Within~1~1~823~197~~A
1598~The Stolen Tome~4~1~459~=~i6785~A c256
1638~A Warrior's Training~10~10~913,5480~6089~~A c1 x1679,1684
1667~Dead-tooth Jack~10~10~294~=~i6782~A c1 p1666 w6979,6983,6980,6985
1685~Gakin's Summons~10~10~6121~6122~~A c256 b1688 x1715 n1688
1787~The Tome of Divinity~13~12~6172~6173~i6846~A m1 c2 p1786
1860~Speak with Jennea~10~10~328~5497~~A m65 c128 x1879
1919~Report to Jennea~15~15~328,1228,7312~5497~~A m65 c128 b1920 n1920
2158~Rest and Relaxation~5~1~6774~295~~A w4656,159
2205~Seek out SI: 7~10~10~917~332~i7674~A c8 b2206 x2218,2241
2300~SI:7~16~16~917~6946~~A c8 b2281 n2281
2998~Tome of Divinity~12~12~927~6171~~A m1 c2 x3681
3100~Simple Letter~1~1~197~911~i9542~A m1 c1 p7
3101~Consecrated Letter~1~1~197~925~i9570~A m1 c2 p7
3102~Encrypted Letter~1~1~197~915~i9555~A m1 c8 p7
3103~Hallowed Letter~1~1~197~375~i9548~A m1 c16 p7
3104~Glyphic Letter~1~1~197~198~i9571~A m1 c128 p7
3105~Tainted Letter~1~1~197~459~i9576~A m1 c256 p7
3903~Milly Osworth~4~2~823~9296~~A p33
3904~Milly's Harvest~4~2~9296~=~i11119:8~A p3903
3905~Grape Manifest~4~2~9296~952~i11125~A p3904 w11475,2690
5261~Eagan Peltskinner~2~1~823~196~~A p783
5545~A Bundle of Trouble~9~5~10616~=~i13872:8~A
5623~In Favor of the Light~4~5~375~377~~A m1 c16
5624~Garments of the Light~4~5~377~=~k12423=Heal and fortify Guard Roberts~A m1 c16 p5623 w16605
5628~Returning Home~10~10~377~11401~~A m8 c16 x5629,5630,5631,5632,5633
5637~Desperate Prayer~10~10~377~376~~A m5 c16 x5634,5635,5636,5638,5639
5805~Welcome!~1~1~~11940~i14646~A m1 i14646 w13584,13583,13582
8649~Stormbrow the Elder~60~1~15565~=~~e w21100
]],
[1431] = [[
5~Jitters' Growling Gut~20~17~288~272~~A
55~Morbent Fel~32~20~311~=~k1200~A g p325 w7344,2954,2953,1282 y
56~The Night Watch~24~18~264~=~k48:8,k203:6~A
57~The Night Watch~26~18~264~=~k531:15,k202:15~A p56
58~The Night Watch~30~18~264~=~k604:20~A p57 w3604,3605,1729
66~The Legend of Stalvan~28~22~265~267~~A
67~The Legend of Stalvan~28~22~267~o3643~~A p66
68~The Legend of Stalvan~28~22~o3643~267~i889~A p67
69~The Legend of Stalvan~28~22~267~295~~A p68
70~The Legend of Stalvan~28~22~295~297~i910~A p69
72~The Legend of Stalvan~28~22~297~o1561~~A p70
74~The Legend of Stalvan~28~22~o1561~294~i916~A p72
75~The Legend of Stalvan~28~22~294~=~i921~A p74
78~The Legend of Stalvan~28~22~294~273~i921~A p75
79~The Legend of Stalvan~28~22~273~264~i938~A p78 w939
80~The Legend of Stalvan~28~22~264~267~i939~A p79
90~Seasoned Wolf Kabobs~25~18~272~=~i1015:10~A w1017,2701 y
93~Dusky Crab Cakes~20~17~272~=~i2251:6~A p5 w3683
95~Sven's Revenge~25~20~311~o59~~A
97~The Legend of Stalvan~28~22~267~264~~A p80
98~The Legend of Stalvan~35~22~264~265~i3629~A p97 w2044,2043
101~The Totem of Infliction~25~18~265~=~i1129:10,i1130:5,i2378:10~A w1131
133~Ghoulish Effigy~27~20~289~=~i884:7~A p159
134~Ogre Thieves~30~20~289~=~i1349~A p133
148~Supplies from Darkshire~24~20~289~265~~A
149~Ghost Hair Thread~24~20~265~302~i1453~A p148
154~Return the Comb~24~20~302~265~i1518~A p149
156~Gather Rot Blossoms~24~20~273~=~i1598:8~A p158
157~Deliver the Thread~24~20~265~289~i1596~A p154
158~Zombie Juice~24~20~289~273~~A p157
159~Juice Delivery~24~20~273~289~i1451~A p156
160~Note to the Mayor~30~20~289~263~i1637~A p134
163~Raven Hill~20~17~633~288~~A b5
164~Deliveries to Sven~23~17~633~311~i1922~A b95
165~The Hermit~25~17~633~289~~A b148
173~Worgen in the Woods~28~23~663~=~k533:6~A
174~Look to the Stars~25~20~276~=~i4371~A
175~Look to the Stars~25~20~276~302~~A p174
177~Look to the Stars~25~20~302~276~i1946~A p175
181~Look to the Stars~30~20~276~=~i1968~A p177 w7106,7107
221~Worgen in the Woods~29~23~663~=~k205:12~A p173
222~Worgen in the Woods~31~23~663~=~k206:8,k920:8~A p221
223~Worgen in the Woods~31~23~663~661~i2113~A p222 w5244,2902,1547
225~The Weathered Grave~35~28~o61~268~~A
226~Wolves at Our Heels~21~19~893~=~k213:12,k565:8~A w1127
227~Morgan Ladimore~35~28~268~264~~A p225 w2154
228~Mor'Ladim~35~28~264~=~i3514~A g p227
229~The Daughter Who Lived~35~28~264~576~~A p228
230~Sven's Camp~25~20~o59~311~i2161~A p95
231~A Daughter's Love~35~28~576~o61~i2162~A p229 w2000
240~Return to Jitters~20~17~272~288~i2250~A p93
245~Eight-Legged Menaces~21~17~888~=~k539:15~A w3559
251~Translate Abercrombie's Note~30~20~263~268~i1637~A p160
252~Translation to Ello~30~20~268~263~i1656~A p401 w3248
253~Bride of the Embalmer~30~20~263~=~i2382~A g p252 w3560,6223
262~The Shadowy Figure~25~20~311~265~i2161~A p230
265~The Shadowy Search Continues~25~20~265~267~i2161~A p262
266~Inquire at the Inn~25~20~267~273~i2161~A p265
268~Return to Sven~25~20~288~311~i2560~A p453
269~Seeking Wisdom~29~20~311~1212~i2560~A p323
270~The Doomed Fleet~29~20~1212~1217~~A p269
321~Lightforge Iron~29~20~1217~o2734~~A p270 w2702
322~Blessed Arm~29~20~1217~1416~i2712~A p324
323~Proving Your Worth~28~20~311~=~k1110:15,k787:3,k785:3~A p268
324~The Lost Ingots~29~20~o2734~1217~i2702:5~A p321
325~Armed and Ready~29~20~1416~311~i7297~A p322
337~An Old History Book~25~20~~1440~i2794~A i2794
401~Wait for Sirra to Finish~30~20~268~=~~A p251
453~Finding the Shadowy Figure~25~20~273~288~i2161~A p266
526~Lightforge Ingots~29~20~1217~=~i2702:5~A p324 n322
1372~Nothing But The Truth~42~37~5418~5414~~H
1383~Nothing But The Truth~42~37~5414~=~i6080:5,i6081,i6082~H g p1372 w6832,11265
1388~Nothing But The Truth~42~37~5414~5418~i6086~H p1383
1391~Nothing But The Truth~42~37~5418~5416~i6089~H p1388
1395~Supplies for Nethergarde~45~40~5464~5393~i6091~A
2359~Klaven's Tower~24~20~7024~332~i7908,i7923~A c8 g p2360 w18160
]],
[1432] = [[
161~A Dark Threat Looms~18~16~1093~1073~i2563~A p199
199~A Dark Threat Looms~18~16~o257~1093~i2563~A p250
217~In Defense of the King's Lands~17~10~1092~=~k1205,k1206,k1207~A p263 w1436,6187,1832
224~In Defense of the King's Lands~12~10~1089~=~k1161:10,k1162:10~A w414
237~In Defense of the King's Lands~15~10~1091~=~k1163:10,k1166:10~A p224 w858
250~A Dark Threat Looms~18~16~1093~o257~~A
255~Mercenaries~19~15~1139~=~k1178:4,k1180:4,k1179:4~A g
256~WANTED: Chok'sul~22~17~o256~1139~i2561~A g w1449,6189,6191
257~A Hunter's Boast~16~11~1187~=~k1194:6~A w2903,2904
258~A Hunter's Challenge~17~11~1187~=~k1192:5~A p257 w859,3572
263~In Defense of the King's Lands~15~10~1090~=~k1197:10,k1164:10~A p237 w2863
267~The Trogg Threat~12~10~1092~=~i2536:8~A
271~Vyrin's Revenge~20~15~1156~1187~i2713~A g p258
273~Resupplying the Excavation~15~10~1105~2057~e~A p302
274~A Dark Threat Looms~18~16~1073~1093~i2609~A p161
278~A Dark Threat Looms~18~16~1093~=~i2606,i2607,i2939~A g p274
280~A Dark Threat Looms~18~16~1093~o1585~i2610~A p278
283~A Dark Threat Looms~20~16~o1585~1093~~A p280 w2907,2908
297~Gathering Idols~18~13~1345~=~i2636:8~A w5241,6186,3154
298~Excavation Progress Report~15~10~1344~1105~i2637~A
301~Report to Ironforge~15~10~1105~1356~i2637~A p298
302~Powder to Ironband~15~10~1356~1105~~A p301
307~Filthy Paws~15~9~1343~=~i2640:4~A w3166,3161,3160
309~Protecting the Shipment~15~10~1379~1344~e~A p454 w3217,6188
385~Crocolisk Hunting~15~10~1154~=~i2924:5,i2925:6~A w3678,2240
416~Rat Catching~11~10~1340~=~i3110:12~A w3158,860
418~Thelsamar Blood Sausages~11~7~1963~=~i3172:3,i3173:3,i3174:3~A w3220,3679
436~Ironband's Excavation~18~13~1105~1345~~A b297 n297
454~After the Ambush~15~10~2057~1379~~A p273
531~Vyrin's Revenge~20~15~1187~1156~i2713~A g p271 w3574,3573
1338~Stormpike's Order~14~9~1343~5413~i5998~A
1339~Mountaineer Stormpike's Task~15~9~1340~1343~~A b1338 n1338
2038~Bingles' Missing Supplies~15~12~6577~=~i7343,i7345,i7346,i7376~A w12522
2500~Badlands Reagent Run~39~36~1470~=~i7847:5,i7846:10,i7848:5~A
2501~Badlands Reagent Run II~44~40~1470~=~i7867:3~A g s171:210 p2500
3182~Proof of Deed~48~40~3836~8256~i10005~A g p3181
6387~Honor Students~10~10~1681~1572~i16310~A m68
6388~Gryth Thurden~10~10~4256~1573~i16311~A m68 p6391
6391~Ride to Ironforge~10~10~1572~4256~i16310~A m68 p6387
6392~Return to Brock~10~10~1573~1681~i16311~A m68 p6388
8642~Silvervein the Elder~60~1~15558~=~~e w21100
]],
[1433] = [[
19~Tharil'zun~25~18~382~=~i1260~A g p20 w1276,6093
20~Blackrock Menace~21~18~382~=~i3014:10~A
34~An Unwelcome Guest~24~18~342~=~i3631~A w2562
89~The Everstill Bridge~20~15~341~=~i2856:5,i1013:5~A p125 w1310,1303,1304
91~Solomon's Law~23~17~900~=~i1075:10~A
92~Redridge Goulash~18~15~343~=~i2296:5,i1080:5,i1081:5~A w1082,2699
94~A Watchful Eye~21~20~313~o31~i1083~A
115~Shadow Magic~23~18~382~=~i1261:3~A g p20
116~Dry Times~15~12~346~=~i1262,i1941,i1942,i1939~A w1270,10456
118~The Price of Shoes~18~14~415~514~i1283~A
119~Return to Verner~18~13~514~415~i1284~A p118
120~Messenger to Stormwind~14~14~344~466~i1293~A
121~Messenger to Stormwind~14~14~466~344~i1294~A p120
122~Underbelly Scales~18~14~415~=~i1221:6~A p119 w6092,1302
124~A Baying of Gnolls~20~15~415~=~k426:10,k430:8~A p119
125~The Lost Tools~16~15~341~=~i1309~A w2313
126~Howling in the Hills~25~15~415~=~i3614~A p124 w1319,2910
127~Selling Fish~21~16~381~=~i1467:10~A w3663,3680,1322
128~Blackrock Bounty~25~20~903~=~k435:15~A
129~A Free Lunch~15~12~379~464~i5534~A
130~Visit the Herbalist~15~12~464~342~~A p129
131~Delivering Daffodils~15~12~342~379~i1325~A p130 w1326
143~Messenger to Westfall~14~14~344~234~i1407~A p121
144~Messenger to Westfall~14~14~234~344~i1408~A p143
145~Messenger to Darkshire~18~18~344~263~i1409~A p144
146~Messenger to Darkshire~18~18~263~344~i1410~A p145
150~Murloc Poachers~20~20~381~=~i1468:8~A w3567
169~WANTED: Gath'Ilzogg~26~15~o60~344~i3633~A g
178~Theocritus' Retrieval~23~15~~313~i1956~A i1962 w1970
180~WANTED: Lieutenant Fangore~26~15~o47~344~i3632~A
219~Missing In Action~25~19~349~382~e~A w3555,1275,3431
244~Encroaching Gnolls~16~11~464~1070~~A
246~Assessing the Threat~17~11~1070~=~k423:10,k424:6~A p244
248~Looking Further~22~20~o31~o76~i1083~A g p94
249~Morganth~27~20~o31~313~i3617~A g p248 w5274
1699~The Rethban Gauntlet~22~20~6166~=~e~A c1
1702~The Shieldsmith~22~20~6166~5413~i6843~A c1 p1699 w6970
2282~Alther's Mill~20~16~6966~=~i7871~A c8 p2281 w7907
2358~Horns of Nez'ra~22~16~7009~=~i7906~A c8 w7676 z
3741~Hilary's Necklace~15~12~8965~8962~i10958
]],
[1434] = [[
185~Tiger Mastery~31~28~717~=~k681:10~p583
186~Tiger Mastery~33~28~717~=~k682:10~p185
187~Tiger Mastery~35~28~717~=~k1085:10~p186
188~Tiger Mastery~37~28~717~=~i3879~p187 w4107
189~Bloodscalp Ears~35~30~737~=~i1519:15~w4598
190~Panther Mastery~31~28~718~=~k683:10~p583
191~Panther Mastery~33~28~718~=~k736:10~p190
192~Panther Mastery~38~28~718~=~k684:10~p191
193~Panther Mastery~40~28~718~=~i3876~g p192 w4108
194~Raptor Mastery~34~28~715~=~k685:10~p583
195~Raptor Mastery~36~28~715~=~k686:10~p194
196~Raptor Mastery~41~28~715~=~k687:10~p195
197~Raptor Mastery~43~28~715~=~i3877~g p196 w4119
198~Supplies to Private Thorsen~32~30~773~738~i2252~A
200~Bookie Herod~35~30~469~o287~~A p215
201~Investigate the Camp~32~28~773~=~e
202~Colonel Kurzen~40~30~469~=~k939:6,k978:4,i3615~A g p574 w4127
203~The Second Rebellion~33~30~733~=~k937:15~A
204~Bad Medicine~34~30~733~=~i2633:7,i2634~A w4140,4126
205~Troll Witchery~40~30~739~=~i2466:4~A p207
206~Mai'Zoth~46~30~739~=~i3616~A g p202+205 w4125
207~Kurzen's Mystery~38~30~739~=~i2005,i2006,i2007,i2008~A p203+204
208~Big Game Hunter~43~28~715~=~i3880~g p188+193+197 w17686,17687
209~Skullsplitter Tusks~42~37~737~=~i1524:18~p189
210~Krazek's Cookery~37~32~770~773~i4085~A
213~Hostile Takeover~36~31~737~=~i4106:8~w4121
215~Jungle Secrets~33~30~738~469~~A u
328~The Hidden Key~37~30~o287~o288~i2719~A p200 w4122
329~The Spy Revealed!~37~30~o288~469~i2720~A p328
330~Patrol Schedules~37~30~469~1422~~A p329
331~Report to Doren~37~30~1422~469~~A p330 w4139,4123
338~The Green Hills of Stranglethorn~40~30~716~=~i2756,i2757,i2758,i2759~p583 w17688,8173,3928
339~Chapter I~40~30~716~=~i2725,i2728,i2730,i2732~p-338 w2756
340~Chapter II~40~30~716~=~i2734,i2735,i2738,i2740~p-338 w2757
341~Chapter III~40~30~716~=~i2742,i2744,i2745,i2748~p-338 w2758
342~Chapter IV~40~30~716~=~i2749,i2750,i2751~p-338 w2759
348~Stranglethorn Fever~45~40~2486~=~i2797~w4113
568~The Defense of Grom'gol~36~33~2464~=~k686:15~H
569~The Defense of Grom'gol~37~33~2464~=~k1142:10,k1144:5~H p568 w4115
570~Mok'thardin's Enchantment~38~33~2465~=~i3838:8,i3839~H
571~Mok'thardin's Enchantment~41~33~2465~=~i3862~H p572
572~Mok'thardin's Enchantment~41~33~2465~=~i3863:10~H p570
573~Mok'thardin's Enchantment~44~33~2465~=~k1907:10,i737~H p571 w4112
574~Special Forces~38~30~733~469~k938:10,k941:6~A p203+204
575~Supply and Demand~31~26~2495~=~i4053:2
576~Keep An Eye Out~42~37~2493~=~i3897~p595 w4114
577~Some Assembly Required~36~31~2495~=~i4104:5~p575
578~The Stone of the Tides~37~32~2496~=~e~A p616
580~Whiskey Slim's Lost Grog~50~40~2491~=~i3900:12~w17048
581~Hunt for Yenniku~34~30~2497~=~i3901:9~H
582~Headhunting~37~30~2497~=~i1532:20~H p581 w4133,4132
583~Welcome to the Jungle~30~28~716~715
584~Bloodscalp Clan Heads~41~30~2497~o2076~i3904,i3905~H p582
585~Speaking with Nezzliok~40~30~o2076~=~i3906,i3907,i3908~H p584
586~Speaking with Gan'zulah~46~30~o2076~=~k669:8,k781:6,k783:4,i3909~H p584
587~Up to Snuff~41~37~2488~=~i3910:15~p595
588~The Fate of Yenniku~45~30~o2076~2519~~H p585+586
589~The Singing Crystals~45~30~2519~=~i3911:3~H p588
591~The Mind's Eye~46~30~2519~=~i3616~H g p589
592~Saving Yenniku~46~30~2519~2497~i3913~H p591 w4134,6723
594~Message in a Bottle~45~45~~2634~~i4098
595~The Bloodsail Buccaneers~41~37~2490~o2083
596~Bloody Bone Necklaces~37~30~2519~=~i3915:25~H w4135
597~The Bloodsail Buccaneers~41~37~o2083~2490~~p595
598~Split Bone Necklace~42~30~2519~=~i3916:25~H p596 w4137,4136
599~The Bloodsail Buccaneers~41~37~2490~2487~~p597
600~Venture Company Mining~41~30~2498~=~i3917:10~p605 w5253,4128
601~Water Elementals~37~32~2496~=~i3923:6~A p578
602~Magical Analysis~37~32~2496~2543~i3960~A p601
603~Ansirem's Key~37~32~2543~2542~~A p602
604~The Bloodsail Buccaneers~43~37~2487~=~k1563:10,i3920,i3921~p599
605~Singing Blue Shards~35~30~2498~=~i3918:10
606~Scaring Shaky~41~30~2501~2502~i3919:5
607~Return to MacKinley~41~30~2502~2501~i3922~p606
608~The Bloodsail Buccaneers~45~37~2487~=~k2550,k2548,k2546~p604 w4138
609~Voodoo Dues~44~30~2501~=~i3924,i3925,i3926~p607
610~"Pretty Boy" Duncan~39~32~2542~=~i4027~A p603
611~The Curse of the Tides~40~32~2542~2496~i4034~A g p610 w4120 y
613~Cracking Maury's Foot~44~30~2501~=~i3930~g p609 w4129
616~The Haunted Isle~37~32~773~2496~~A
617~Akiris by the Bundle~43~38~2494~=~i4029:10~w4117
621~Zanzil's Secret~44~35~2498~=~i4016:12~w4131
622~Return to Corporal Kaleb~37~32~773~770~i1987~A p627 w4124
623~Akiris by the Bundle~43~38~2494~2616~i4028~A p617
624~Cortello's Riddle~43~35~~o2553~~i4056
625~Cortello's Riddle~43~35~o2553~o2555~~p624
626~Cortello's Riddle~51~35~o2555~o2556~~p625 w11324
627~Favor for Krazek~37~32~773~=~i4278:4~A p210
628~Excelsior~38~31~2495~=~i4105~g p577 w4109
629~The Vile Reef~37~30~2519~=~i4094~H g
630~Message in a Bottle~51~45~2634~=~i4103~g p594 w4118
638~Trollbane~37~32~2497~2703~~H b639 n639
1036~Avast Ye, Scallywag~60~55~2545~2546~~n4621
2760~The Mithril Order~40~40~7794~7802~i8686~s164:210 p2757,2759
2761~Smelt On, Smelt Off~45~40~7802~=~i3575:40,i3860:40~s164:210 p2760 w7983
2762~The Great Silver Deceiver~45~40~7802~=~i3860:40,i6037:5~s164:210 p2760 w7984
2763~The Art of the Imbue~45~40~7802~=~i3860:40,i3864:4~s164:210 p2760 w7985
2764~Galvan's Finest Pupil~45~40~7802~7804~~s164:210 p2761+2762+2763
2765~Expert Blacksmith!~45~40~7802~=~e~s164:210 p2761,2762,2763,3321 w8703
3625~Enchanted Azsharite Fel Weaponry~58~45~7802~=~e~p3621 w10697,10698,10696
3626~Return to the Blasted Lands~58~45~7802~7572~~p3625
3642~The Pledge of Secrecy~47~30~7406~=~i11282~H s202:200 x3638,3640 p3635,3637
3643~Show Your Work~47~30~7406~=~i10559:6,i4407,i4392:2~H s202:200 p3642 w10790
3721~An OOX of Your Own~50~45~7406~=~~p648+836+2767 w10398
4621~Avast Ye, Admiral!~60~55~2546~=~k2496,k2487~w12185
4782~Components for the Enchanted Gold Bloodrobe~34~31~2670~6266~~c256 p4781
5148~Tribal Leatherworking~55~40~7871~=~i8211,i8214~H s165:225 x5145,5146
7810~Arena Master~55~1~~14508~~v i18706
8053~Paragons of Power: The Freethinker's Armguards~61~60~14902~=~i19716~c2 j w19827
8054~Paragons of Power: The Freethinker's Belt~61~60~14902~=~i19721~c2 j w19826
8055~Paragons of Power: The Freethinker's Breastplate~61~60~14902~=~i19722~c2 j w19825
8056~Paragons of Power: The Augur's Bracers~60~60~14904~=~i19717~c64 j w19830
8057~Paragons of Power: The Haruspex's Bracers~60~60~14904~=~i19718~c1024 j w19840
8058~Paragons of Power: The Vindicator's Armguards~60~60~14902~=~i19717~c1 j w19824
8059~Paragons of Power: The Demoniac's Wraps~60~60~14903~=~i19718~c256 j w19848
8060~Paragons of Power: The Illusionist's Wraps~60~60~14903~=~i19716~c128 j w19846
8061~Paragons of Power: The Confessor's Wraps~60~60~14903~=~i19718~c16 j w19843
8062~Paragons of Power: The Predator's Bracers~60~60~14905~=~i19716~c4 j w19833
8063~Paragons of Power: The Madcap's Bracers~60~60~14905~=~i19717~c8 j w19836
8064~Paragons of Power: The Haruspex's Belt~60~60~14904~=~i19720~c1024 j w19839
8065~Paragons of Power: The Haruspex's Tunic~60~60~14904~=~i19722~c1024 j w19838
8066~Paragons of Power: The Predator's Belt~60~60~14905~=~i19721~c4 j w19832
8067~Paragons of Power: The Predator's Mantle~60~60~14905~=~i19724~c4 j w19831
8068~Paragons of Power: The Illusionist's Mantle~60~60~14903~=~i19721~c128 j w19845
8069~Paragons of Power: The Illusionist's Robes~60~60~14903~=~i19723~c128 j w20034
8070~Paragons of Power: The Confessor's Bindings~60~60~14903~=~i19720~c16 j w19842
8071~Paragons of Power: The Confessor's Mantle~60~60~14903~=~i19724~c16 j w19841
8072~Paragons of Power: The Madcap's Mantle~60~60~14905~=~i19719~c8 j w19835
8073~Paragons of Power: The Madcap's Tunic~60~60~14905~=~i19724~c8 j w19834
8074~Paragons of Power: The Augur's Belt~60~60~14904~=~i19719~c64 j w19829
8075~Paragons of Power: The Augur's Hauberk~60~60~14904~=~i19722~c64 j w19828
8076~Paragons of Power: The Demoniac's Mantle~60~60~14903~=~i19720~c256 j w19849
8077~Paragons of Power: The Demoniac's Robes~60~60~14903~=~i19723~c256 j w20033
8078~Paragons of Power: The Vindicator's Belt~60~60~14902~=~i19719~c1 j w19823
8079~Paragons of Power: The Vindicator's Breastplate~60~60~14902~=~i19723~c1 j w19822
8181~Confront Yeh'kinya~58~40~10460~8579~~j p4788 w20218,20219
8183~The Heart of Hakkar~60~58~~14875~i19802~i19802 w19948,19950,19949
8193~Master Angler~0~60~15077~=~i19807:40~r w19970,19979
8201~A Collection of Heads~60~58~14910~=~i19880~j w20213,20215,20216,20217
8227~Nat's Measuring Tape~60~58~o180366~12919~i19973~j
8240~A Bijou for Zanza~60~58~15070~=~e~w19858
8551~The Captain's Chest~47~40~2500~=~i3932~g w11469
8552~The Monogrammed Sash~50~40~~2500~i3985~g i3985
8553~The Captain's Cutlass~50~40~2500~2594~~p8552
8554~Facing Negolash~50~40~2594~2500~i3935~g p8553 w4130
8674~Winterhoof the Elder~60~1~15576~=~~e w21100
8716~Starglade the Elder~60~1~15596~=~~e w21100
9272~Dressing the Part~55~49~2546~=~~f87:1 w22746
]],
[1435] = [[
698~Lack of Surplus~40~35~5591~5592~i6169:8~H
699~Lack of Surplus~42~35~5592~=~i6168:6~H p698
1116~Dream Dust in the Swamp~36~30~773~=~i5803:10~p1115
1389~Draenethyst Crystals~35~30~1776~=~i6071:6
1392~Noboru the Cudgel~39~29~~1776~i6196~i6196
1393~Galen's Escape~38~30~5391~o32569~e~w6828
1396~Encroaching Wildlife~37~30~5476~=~k1084:8,k858:10,k767:10~A
1398~Driftwood~42~30~5476~=~i6146:8~A p1421
1418~Neeka Bloodscar~35~30~1442~5394~~H b1420 n1420
1421~The Lost Caravan~35~30~5476~=~i6170~A p1396
1422~Threat From the Sea~45~35~5592~5593~~H p699
1424~Pool of Tears~43~38~1443~=~i6175:10~H g
1425~Deliver the First Shipment~42~30~5476~5393~i6178~A p1398 y
1426~Threat From the Sea~43~35~5593~=~k747:10,k750:10,k751:10~H p1422
1427~Threat From the Sea~43~35~5593~5592~~H p1426 w9680,9678,9679
1428~Continued Threat~45~35~5593~=~k750:10,k751:10,k752:10~H p1427
1429~The Atal'ai Exile~44~38~1443~5598~i6193~H p1424
1430~Fresh Meat~44~35~5591~=~i6184:10~H w9681,9682
2622~The Missing Orders~50~45~7623~7643~~H p2621
2623~The Swamp Talker~55~45~7643~7572~i8463~H p2622
3374~The Essence of Eranikus~55~48~~5353~i10455~i10589 p3373 y
3512~In Eranikus' Own Words~55~48~5353~8588~~p3374
8410~Elemental Mastery~50~50~986,3030,3031~6176~i7069,i7068,i7067,i7070~H c64
]],
[1436] = [[
9~The Killing Fields~15~8~233~=~k114:20~A w3578,1561
12~The People's Militia~12~9~234~=~k504:15,k95:15~A
13~The People's Militia~14~9~234~=~k589:15,k590:15~A p12
14~The People's Militia~17~9~234~=~k122:15,k121:5,k449:5~A p13 w1566,1480,12296
22~Goretusk Liver Pie~12~9~235~=~i723:8~A w724,2697
36~Westfall Stew~10~9~238~235~i2832~A
38~Westfall Stew~13~9~235~=~i729:3,i730:3,i731:3,i732:3~A p36 w733,728,1479,2225
48~Sweet Amber~44~40~239~=~i737~A
49~Sweet Amber~44~40~239~=~i738,i739,i740~A p48
50~Sweet Amber~44~40~239~=~i6037~A p49
51~Sweet Amber~44~40~239~=~i742~A p50
53~Sweet Amber~44~40~239~=~i743~A p51 w744
64~The Forgotten Heirloom~12~9~237~=~i841~A w4541,1179
65~The Defias Brotherhood~18~14~234~266~~A
102~Patrolling Westfall~14~8~821~=~i725:8~A w1154,710
103~Keeper of the Flame~16~10~392~=~i814:5~w955,1180,2455,118
104~The Coastal Menace~20~15~392~=~i3636~w1172,1557,5240
132~The Defias Brotherhood~18~14~266~234~i1327~A p65
135~The Defias Brotherhood~18~14~234~332~i1327~A p132
136~Captain Sander's Hidden Treasure~16~10~~o35~~i1357
138~Captain Sander's Hidden Treasure~16~10~o35~o36~~p136
139~Captain Sander's Hidden Treasure~16~10~o36~o34~~p138
140~Captain Sander's Hidden Treasure~16~10~o34~o33~~p139 w2842,3342,3344,3343
141~The Defias Brotherhood~18~14~332~234~i1353~A p135
142~The Defias Brotherhood~18~14~234~=~i1381~A p141
151~Poor Old Blanchy~14~9~238~=~i1528:8~A w2165,1537
152~The Coast Isn't Clear~19~10~392~=~k126:7,k171:7,k127:7,k517:7
153~Red Leather Bandanas~15~10~878~=~i829:15~A w3511,5944,12295
155~The Defias Brotherhood~18~14~467~234~e~A g p142
184~Furlbrow's Deed~9~8~~237~i1971~A i1972 w5057,4656
1651~The Tome of Valor~25~20~6182~=~e~A m5 c2 p1650
1652~The Tome of Valor~25~20~6182~6171~~A m5 c2 p1651 w9607
6181~A Swift Message~10~10~491~523~i15998~A m1
6261~Dungar Longdrink~10~10~1323~352~i16115~A m1 p6281
6281~Continue to Stormwind~10~10~523~1323~i15998~A m1 p6181
6285~Return to Lewis~10~10~352~491~i16115~A m1 p6261
8675~Skychaser the Elder~60~1~15577~=~~e w21100
]],
[1437] = [[
275~Blisters on the Land~26~20~1244~=~k1040:12~A p277 w3558,1273,2263 y
276~Tramping Paws~21~20~1244~=~k1007:15,k1008:10~A
277~Fire Taboo~23~20~1244~=~i2611:9~A p276 w4606
279~Claws from the Deep~22~20~1242~=~k1024:12,i3618~A
281~Reclaiming Goods~25~20~1242~o261~~A p279 w929
284~The Search Continues~25~20~o261~o142151~~A p281 w422
285~Search More Hovels~25~20~o142151~o259~~A p284
286~Return the Statuette~25~20~o259~1242~i2625~A p285 w2950,2949
288~The Third Fleet~27~22~1239~=~i2594~A
289~The Cursed Crew~29~22~1239~=~k1157:13,k1158:5,i3619~A p288
290~Lifting the Curse~30~22~1239~o112948~i2629~A p289
292~The Eye of Paleth~30~22~o112948~1217~i2944~A p290
293~Cleansing the Eye~30~22~1217~1284~i2944~A p292 w2943
294~Ormer's Revenge~24~22~1078~=~k1020:10,k1021:10~A
295~Ormer's Revenge~27~22~1078~=~k1022:10,k1023:10~A p294
296~Ormer's Revenge~29~22~1078~=~i3638~A p295 w3682,3493,3566,5246
299~Uncovering the Past~28~25~1077~=~i2658,i2659,i2660,i2661~A w2913
303~The Dark Iron War~30~25~1074~=~k1051:15,k1053:5,k1052:5,k1054:5~A g y
304~A Grim Task~34~26~1071~=~i3639~A g w2916,2917
305~In Search of the Excavation Team~24~21~2096~1076~~A
306~In Search of the Excavation Team~24~21~1076~2096~i2639~A p305
455~The Algaz Gauntlet~21~19~1342~2086~k2103:8,k2102:6,e~A
463~The Greenwarden~21~20~1239~1244~~A b276 n276
464~War Banners~28~23~2104~=~i3337:8~A p473
465~Nek'rosh's Gambit~31~23~2104~o1609~i3339~A p464
468~Report to Mountaineer Rockgar~21~19~1340~1342~~A b455 n455
469~Daily Delivery~21~18~2093~2094~i3347~A
470~Digging Through the Ooze~24~19~2111~=~i3349~A w3352
471~Apprentice's Duties~26~18~2094~=~i3348:6~A p484 w3681,2545,3561
472~Fall of Dun Modr~25~25~2097~1071~~A
473~Report to Captain Stoutfist~28~23~2086~2104~~A
474~Defeat Nek'rosh~32~23~o1609~2104~i3625~A g p465 w3209,6194
484~Young Crocolisk Skins~22~18~2094~=~i3397:6~A f47:9000 y
631~The Thandol Span~31~28~1075~o2652~~A g
632~The Thandol Span~31~28~o2652~1075~i4429~A p631
633~The Thandol Span~31~28~1075~=~o2704=Cache of Explosives Destroyed~A p632 w4504,4505
634~Plea to the Alliance~31~28~1075~2700~~A p633
647~MacKreel's Moonshine~30~28~2696~2705~i4441~A
1132~Fiora Longears~20~18~4455~4456~~A
1302~James Hyal~35~30~5082~5083~~A x1282
]],
[1438] = [[
456~The Balance of Nature~2~1~2079~=~k2031:7,k1984:4~A w5394,11187
457~The Balance of Nature~3~1~2079~=~k2032:7,k1985:7~A p456 w5405,6058
458~The Woodland Protector~1~1~2077~1992~~A
459~The Woodland Protector~3~1~1992~=~i3297:8~A p458 w961,5398,5399,11190
475~A Troubling Breeze~6~4~2078~2107~~A
476~Gnarlpine Corruption~6~4~2107~2078~~A p475
483~The Relics of Wakening~9~4~2078~=~i3405,i3406,i3407,i3408~A p476 w9599,9603
486~Ursal the Mauler~12~4~2078~=~k2039~A p483 w5459,5587
487~The Road to Darnassus~8~5~2151~=~k2152:6~A
488~Zenn's Bidding~5~4~2150~=~i3409:3,i3411:3,i3412:3~A w5457
489~Seek Redemption!~7~4~2083~2150~i3418:3~A p488
916~Webwood Venom~4~3~2082~=~i5166:10~A w10544,5392,5393,5586
917~Webwood Egg~5~1~2082~=~i5167~A p916 w5395,4907,11189
918~Timberling Seeds~7~4~2080~=~i5168:8~A p997 w4604
919~Timberling Sprouts~7~4~2080~=~i5169:12~A w5606,6061
920~Tenaron's Summons~5~1~2082~3514~~A p917
921~Crown of the Earth~5~1~3514~=~i5184~A p920
922~Rellian Greenspyre~7~4~2080~3517~i5168~A p918
923~Tumors~9~4~3517~=~i5170:5~A p922 w5605
927~The Moss-twined Heart~12~5~~2080~i5179~A i5179
928~Crown of the Earth~5~1~3514~3515~i5186~A p921
929~Crown of the Earth~5~1~3515~=~i5639~A p928
930~The Glowing Fruit~10~4~o6751~2080~i5189~A
931~The Shimmering Frond~10~4~o6752~2080~i5190~A
932~Twisted Hatred~7~4~3567~=~i5221~A w5419,2571
933~Crown of the Earth~9~1~3515~=~i5645~A p929
935~Crown of the Earth~11~1~3515~3516~i5188~A p7383 w5596,5595
937~The Enchanted Glade~11~6~3519~=~i5204:6~A w5592,5591
938~Mist~12~7~3568~3519~e~A w5590,5593,5618
940~Teldrassil~11~6~3519~3516~i5219~A p937
941~Planting the Heart~12~9~2080~o7923~i5217~A p927 w5218
978~Moontouched Wildkin~55~52~7916~=~i12383:10~A p3661
979~Find Ranshalla~57~52~7916~10300~~A p978
997~Denalan's Earth~5~4~2083~2080~i5391~A
1581~Elixirs for the Bladeleafs~8~4~2083~=~i2454:6,i5997:2~A s171:20 w2449,785
1684~Elanaria~10~10~2151,3598,3657~4088~~A c1 x1638,1679
2159~Dolanaar Delivery~5~1~6780~6736~i7627~A w2070,159
2241~The Apple Falls~10~10~3599~4163~i7735~A c8 b2242 x2205,2218
2259~Erion Shadewhisper~16~16~3599~4214~~A c8 b2260 n2260
2399~The Sprouted Fronds~10~4~o7510~=~~A p931 w5205
2438~The Emerald Dreamcatcher~6~1~3567~=~i8048~A
2459~Ferocitas the Dream Eater~8~1~3567~=~k7235:7,i8050~A p2438
2498~Return to Denalan~9~4~3517~2080~~A p923
2499~Oakenscowl~9~4~2080~=~i8136~A g p2498 w5458,5589
2541~The Sleeping Druid~8~3~7317~=~i8363~A
2561~Druid of the Claw~10~3~7317~=~k7318=Release Oben Rageclaw's spirit~A p2541 w9598,18957
3116~Simple Sigil~1~1~2079~3593~i9545~A m8 c1 p456
3117~Etched Sigil~1~1~2079~3596~i9567~A m8 c4 p456
3118~Encrypted Sigil~1~1~2079~3594~i9551~A m8 c8 p456
3119~Hallowed Sigil~1~1~2079~3595~i9557~A m8 c16 p456
3120~Verdant Sigil~1~1~2079~3597~i9580~A m8 c1024 p456
3519~A Friend in Need~4~2~8584~8583~~A p4495
3521~Iverron's Antidote~4~2~8583~=~i10639:7,i10641:4,i10640~A p3519
3522~Iverron's Antidote~4~2~8583~8584~i10642~A p3521 w10655,10656
3661~Favored of Elune?~47~42~7916~=~i10819:15~A
4161~Recipe of the Kaldorei~7~1~6286~=~i5465:7~A s185:1 w5482,5472
4495~A Good Friend~4~2~8583~8584~~A
5250~Starfall~56~53~7907~11079~~A b5244 x5249 n5244
5621~Garments of the Moon~4~5~3600~=~k12429=Heal and fortify Sentinel Shaya~A m8 c16 p5622 w16604
5622~In Favor of Elune~4~5~3595~3600~~A m8 c16
5629~Returning Home~10~10~3600~11401~~A m8 c16 x5628,5630,5631,5632,5633
5636~Desperate Prayer~10~10~3600~376~~A m5 c16 x5634,5635,5637,5638,5639
5672~Elune's Grace~20~20~3600~11401~~A m8 c16 x5673,5674,5675
5842~Welcome!~1~1~~11942~i14648~A m8 i14648 w13584,13583,13582
5923~Heeding the Call~10~10~3602~4217~~A m8 c1024 x5924,5925 n5921
6063~Taming the Beast~10~10~3601~=~i15921~A m8 c4 y
6072~The Hunter's Path~10~10~3596~3601~~A m8 c4 x6071,6073,6721,6722 n6063
6101~Taming the Beast~10~10~3601~=~i15922~A m8 c4 p6063 y
6102~Taming the Beast~10~10~3601~=~i15923~A m8 c4 p6101 y
6103~Training the Beast~10~10~3601~4146~~A m8 c4 p6102
7383~Crown of the Earth~11~1~3515~=~i18151~A p933
8715~Bladeleaf the Elder~60~1~15595~=~~e w21100
8734~Tyrande and Remulos~60~60~15624~11832~~p8733
9319~A Light in Dark Places~60~50~16788~=~o181346,o181347,o181348,o181349~A e w23083,23247
9322~Wild Fires in Kalimdor~60~50~16788~=~o181342,o181339,o181343,o181340~e w23379,23247
9323~Wild Fires in the Eastern Kingdoms~60~50~16788~=~o181344,o181338,o181345,o181341~e w23324,23247
9324~Stealing Orgrimmar's Flame~60~50~~16817~i23179~A e i23179 w23247,23435,23327,23326,23211
9325~Stealing Thunder Bluff's Flame~60~50~~16817~i23180~A e i23180 w23247,23435,23327,23326,23211
9326~Stealing the Undercity's Flame~60~50~~16817~i23181~A e i23181 w23247,23435,23327,23326,23211
9365~A Thief's Reward~60~50~16817~=~~A e p9324+9325+9326 w23323
9367~The Festival of Fire~60~1~16817~=~o181332,o181333,o181334~A e w23247,23246
9388~Flickering Flames in Kalimdor~25~1~16817,16818~16788~o181561,o181560,o181563,o181562~e w23435,23327,23326,23211
9389~Flickering Flames in the Eastern Kingdoms~25~1~16817,16818~16788~o181566,o181564,o181565,o181567~e w23435,23327,23326,23211
]],
[1439] = [[
729~The Absent Minded Prospector~20~15~2913~2917~~A
731~The Absent Minded Prospector~20~15~2917~2913~e~A g p729
741~The Absent Minded Prospector~20~15~2913~2912~i4654~A p731 w5629,5630,11936
942~The Absent Minded Prospector~20~15~2912~2911~i4654~A p741
943~The Absent Minded Prospector~24~15~2911~=~i5233,i5234~A p942 w5627,5626
944~The Master's Glaive~17~12~3616~o10076~e~A p948
945~Therylune's Escape~18~10~3584~3585~e~A
947~Cave Mushrooms~17~12~3583~=~i5271:5,i5270~A w5610,4605
948~Onu~17~12~3583~3616~~A p947
949~The Twilight Camp~17~12~o10076~o12666~~A p944
950~Return to Onu~17~12~o12666~3616~i5272~A p949 y
951~Mathystra Relics~20~12~3616~=~i5273:6~A p950 w5757,5615
953~The Fall of Ameth'Aran~12~9~3639~=~o17188=Read the Lay of Ameth'Aran,o17189=Read the Fall of Ameth'Aran~A
954~Bashal'Aran~12~7~3649~3650~e~A
955~Bashal'Aran~12~7~3650~=~i5336:8~A p954
956~Bashal'Aran~13~7~3650~=~i5338~A p955
957~Bashal'Aran~13~7~3650~=~o16393=Destroy the seal at the ancient flame~A p956 w7229,5617,5604
958~Tools of the Highborne~12~9~3649~=~i5360:7~A w5612
963~For Love Eternal~16~11~3644~=~i5382~A w5611
965~The Tower of Althalaxx~18~13~3657~3661~~A
966~The Tower of Althalaxx~18~13~3661~=~i5348:4~A p965
967~The Tower of Althalaxx~18~13~3661~3663~i5354~A p966
968~The Powers Below~20~10~~2786~i5352~A i5352
970~The Tower of Althalaxx~21~13~3663~=~i5366~A p967
973~The Tower of Althalaxx~24~13~3663~=~i5533~A p970 w5622,5613
981~The Tower of Althalaxx~31~13~3661~3663~~A p1143 w10043,5614
982~Deep Ocean, Vast Sea~17~13~6301~=~i12191,i12192~A w15401,15402
983~Buzzbox 827~10~7~3666~o17182~i5385:6~A
984~How Big a Threat?~14~10~3693~=~e~A
985~How Big a Threat?~14~10~3693~=~k2167:8,k2324:5~A p984
986~A Lost Master~20~10~3693~=~i5386:5~A p985
993~A Lost Master~20~10~3693~3692~i5387~A p986
994~Escape Through Force~22~10~3692~3693~e~A x995 p993 w5609
995~Escape Through Stealth~20~10~3692~3693~e~A x994 p993 w6659
1001~Buzzbox 411~12~7~o17182~o17183~i5412:3~A p983
1002~Buzzbox 323~14~7~o17183~o17184~i5413:6~A p1001
1003~Buzzbox 525~16~7~o17184~o17185~i5414:4~A p1002 w2082,11846
1133~Journey to Astranaar~20~18~4456~3845~~A p1132
1138~Fruit of the Sea~17~15~10216~=~i12237:6~A w15405,15406
1140~The Tower of Althalaxx~28~13~3663~=~o19901=Free the Highborne soul in Night Run,o20352=Free the Highborne soul in Satyrnaar~A p973
1141~The Family and the Fishing Pole~14~10~10216~=~i12238:6~A w12225
1143~The Tower of Althalaxx~31~13~3661~=~i5383~A p1167
1167~The Tower of Althalaxx~28~13~3663~3661~~A p1140
1579~Gaffer Jacks~12~10~3666~=~i6717:8~A s356:30
1580~Electropellers~12~10~3666~=~i6718:12~A s356:1 p1579 w6811
2078~Gyromast's Revenge~20~14~6667~=~k6669=Gelkak's First Mate~A g p2098 w5996
2098~Gyromast's Retrieval~20~14~6667~=~i7498,i7499,i7500~A
2118~Plagued Lands~14~10~3701~=~k11836=Rabid Thistle Bear captured~A
2138~Cleansing of the Infected~16~10~3701~=~k2164:20~A p2118
2139~Tharnariun's Hope~18~10~3701~=~k6788~A p2138 w7738,7739
2178~Easy Strider Living~12~9~3702~=~i5469:5~A s185:10 w5486,5477
3524~Washed Ashore~13~11~10219~=~i12242~A
4681~Washed Ashore~14~11~10219~=~i12289~A p3524 w15398,15399,15400
4722~Beached Sea Turtle~13~11~o176190~10219~i12289~A p4681
4723~Beached Sea Creature~13~11~o175233~10219~i12242~A p4681
4725~Beached Sea Turtle~15~12~o176197~10219~i12292~A p4681
4727~Beached Sea Turtle~15~12~o176196~10219~i12289~A p4681
4728~Beached Sea Creature~14~12~o175226~10219~i12242~A p4681
4730~Beached Sea Creature~16~12~o175227~10219~i12242~A p4681
4731~Beached Sea Turtle~19~13~o176198~10219~i12292~A p4681
4732~Beached Sea Turtle~19~13~o176191~10219~i12289~A p4681
4733~Beached Sea Creature~19~13~o175230~10219~i12242~A p4681
4740~WANTED: Murkdeep!~18~15~o175320~2930~k10323~A w5315,15403,15404
4761~Thundris Windweaver~15~11~3693~3649~~A p984
4762~The Cliffspring River~15~11~3649~=~i12349~A p4761
4763~The Blackwood Corrupted~18~15~3649~=~i12355~A p4762 w15204,15202,15203
4811~The Red Crystal~14~12~2930~=~e~A
4812~As Water Cascades~14~12~2930~o175524~i14339~A p4811
4813~The Fragments Within~14~12~o175524~2930~~A p4812 w15335,15396,15397
5321~The Sleeper Has Awakened~20~17~11218~11219~i13536,e~A w15205,15206,15207 y
5713~One Shot. One Kill.~15~10~11711~11806~e~A
6123~Gathering the Cure~14~14~3702~=~i2449:5,i15851:12~A m8 c1024 p6122
6124~Curing the Sick~14~14~3702~11802~k12299:10=Sickly Deer cured~A m8 c1024 p6123 w15866
6341~The Bounty of Teldrassil~10~10~10118~3838~i16262~A m8 p6344
6342~Flight to Auberdine~10~10~3838~4200~i16262~A m8 p6341
6343~Return to Nessa~10~10~4200~10118~i16263~A m8 p6342
8721~Starweave the Elder~60~1~15601~=~~e w21100
]],
[1440] = [[
2~Sharptalon's Claw~30~20~~12696~i16305~H i16305 p6383
23~Ursangous's Paw~24~20~~12696~i16303~H i16303 p6383
24~Shadumbra's Head~27~20~~12696~i16304~H i16304 p6383
25~Stonetalon Standstill~25~23~12737~=~k3917:12,e~H
216~Between a Rock and a Thistlefur~24~21~12757~=~k3925:12,k3924:12~H y
247~The Hunt Completed~30~20~12696~=~~H p2+23+24 w16658
824~Je'neu of the Earthen Ring~27~23~12737~12736~i16408~H p1918 w16659,16660,16661
976~Supplies to Auberdine~24~19~4484~3663~e~A p973 w5323,6721
990~Trek to Ashenvale~19~15~3694~3691~~A p994,995
991~Raene's Cleansing~19~18~3691~3891~~A
1007~The Ancient Statuette~20~19~3846~=~i5424~A
1008~The Zoram Strand~19~14~3845~=~i5490:20~A
1009~Ruuzel~25~20~3846~=~i5445~A p1007 w5812
1010~Bathran's Hair~20~20~3847~=~i5437:5~A
1011~Forsaken Diseases~29~24~3848~=~i5440~A
1012~Insane Druids~32~24~3848~=~k3940,k3941,k3942~A p1011 w5813
1016~Elemental Bracers~24~20~3885~=~i5455~A
1017~Mage Summoner~25~20~3885~=~i5537~A p1016 w5816
1020~Orendil's Cure~20~20~3847~3894~i5460~A p1010
1021~Vile Satyr! Dryads in Danger!~32~26~3901~3920~~A
1022~The Howling Vale~30~25~3880~=~o19027=View the Tome of Mel'Thandris~A
1023~Raene's Cleansing~21~18~3891~3691~i5463~A p991
1024~Raene's Cleansing~21~18~3691~3916~i5463~A p1023
1025~An Aggressive Defense~24~18~3691~=~k3746,k3749:2,k3750:10,k3743:12~A p1023 w4542,1205
1026~Raene's Cleansing~27~18~3916~=~i5464,i5475~A p1024 y
1027~Raene's Cleansing~28~18~3916~=~i5519~A p1026
1028~Raene's Cleansing~28~18~3916~o19024~i5547~A p1027 w5462
1029~Raene's Cleansing~28~18~3916~3691~~A p1055
1030~Raene's Cleansing~28~18~3691~3897~~A p1029
1031~The Branch of Cenarius~32~26~3920~3901~i5461~A p1021 w5820,11229
1032~Satyr Slaying!~32~26~3901~=~i5481:16~A p1031
1033~Elune's Tear~22~20~3894~=~i5493~A p1020
1034~The Ruins of Stardust~23~20~3894~=~i5494:5~A p1033
1035~Fallen Sky Lake~30~20~3894~=~i5508~A p1034 w5814,6722,17047
1037~Velinde Starsong~30~25~3880~8026~~A p1022
1038~Velinde's Effects~30~25~8026~=~i5520~A p1037 y
1039~The Barrens Port~30~25~8026~3453~~A p1038
1040~Passage to Booty Bay~30~25~3453~3945~~A p1039
1041~The Caravan Road~30~25~3945~267~~A p1040
1042~The Carevin Family~30~25~267~661~~A p1041
1043~The Scythe of Elune~30~25~661~=~o19030=Find evidence of the Scythe of Elune~A p1042
1044~Answered Questions~30~25~661~8026~~A p1043 w5817,5818
1045~Raene's Cleansing~30~18~3897~=~k3932:4~A p1030 y
1046~Raene's Cleansing~30~18~3897~3691~i5462~A p1045 w1116,5815,17046 y
1054~Culling the Threat~25~18~3691~=~i5544~A w1970
1055~Raene's Cleansing~28~18~o19024~3916~~A p1028
1056~Journey to Stonetalon Peak~18~18~3996~3994~~A b1057 n1057
1070~On Guard in Stonetalon~21~17~4079~4080~~A b1085 n1085
1085~On Guard in Stonetalon~21~17~4080~4077~~A
1134~Pridewings of Stonetalon~21~18~3845~=~i5808:12~A p1008
1918~The Befouled Element~27~23~~12737~i16408~H i16408
2478~Mission: Possible But Not Probable~24~20~7233~3401~k7310:2,k7307:2,k7308:2,i8074,i8072,i8073~H c8 g p2458 w18160
4581~Kayneth Stillwind~29~24~3845~3848~i12060~A b1011
6383~The Ashenvale Hunt~20~20~12696~=~~H
6441~Satyr Horns~26~21~12724~=~i5481:16~H
6442~Naga at the Zoram Strand~19~14~12719~=~i5490:20~H
6462~Troll Charm~24~19~12721~=~i16602:8~H
6482~Freedom to Ruul~24~19~12818~12837~e~H
6503~Ashenvale Outrunners~24~19~12867~=~k12856:9~H
6504~The Lost Pages~30~23~12718~=~i16642,i16643,i16644~H w16740,16741
6544~Torek's Assault~24~20~12858~12877~e~H w16889,16890
6571~Warsong Supplies~27~22~11820~=~i16742,i16745,i16744,i16743~H w16975,16977,16978
6621~King of the Foulweald~26~21~12757~=~i16976~H g p216 w17005,17006
6641~Vorsha the Lasher~23~20~12717~12863~e~H g w17692
6922~Baron Aquanis~30~21~~12736~i16782~H d i16782 w16886,16887
7863~Sentinel Basic Care Package~34~25~14753~=~~A f890:3000 x7864,7865 w19150
7864~Sentinel Standard Care Package~44~35~14753~=~~A f890:3000 x7863,7865 w19151
7865~Sentinel Advanced Care Package~60~45~14753~=~~A f890:3000 x7863,7864 w19152
7866~Outrider Basic Care Package~34~25~14754~=~~H f889:3000 x7867,7868 w19154
7867~Outrider Standard Care Package~44~35~14754~=~~H f889:3000 x7866,7868 w19155
7868~Outrider Advanced Care Package~60~45~14754~=~~H f889:3000 x7866,7867 w19153
8725~Riversong the Elder~60~1~15605~=~~e w21100
]],
[1441] = [[
1100~Lonebrow's Journal~34~29~~4048~i5790~A g i5791
1104~Salt Flat Venom~30~28~4454~=~i5794:6
1105~Hardened Shells~30~28~4453~=~i5795:9
1106~Martek the Exiled~35~26~4454~4618~i5827
1107~Encrusted Tail Fins~35~28~4453~=~i5796:10~g p1105
1108~Indurium~39~28~4618~=~i5797:10~p1106
1110~Rocket Car Parts~31~28~4452~=~i5798:30
1111~Wharfmaster Dizzywig~36~30~4452~3453~i5799
1112~Parts for Kravel~36~30~3453~4452~i5800~p1111
1114~Delivery to the Gnomes~36~30~4452~4454~i5802~p1112
1115~The Rumormonger~36~30~4452~773~~p1114
1117~Rumors for Kravel~36~30~773~4452~i5804~p1116
1118~Back to Booty Bay~43~35~4452~2498~i5826~p1117
1119~Zanzil's Mixture and a Fool's Stout~44~35~2498~4452~i5806~p621+1118
1120~Get the Gnomes Drunk~44~35~4452~4495~i5806~x1121 p1119
1121~Get the Goblins Drunk~44~35~4452~4496~i5806~x1120 p1119
1122~Report Back to Fizzlebub~44~35~4452~2498~i5807~p1120,1121
1137~News for Fizzle~38~28~4618~4454~~p1108 w6729,6732
1147~The Swarm Grows~35~29~4483~=~k4130:5,k4133:5,k4131:5~H p1146
1148~Parts of the Swarm~35~28~~3428~i5855,i5854:5,i5853:3~H i5877
1175~A Bump in the Road~33~28~4629~=~k4147:10,k4151:10,k4150:6
1176~Load Lightening~30~29~4630~=~i5848:10
1178~Goblin Sponsorship~37~29~4630~3391~~p1176
1179~The Brassbolts Brothers~30~28~2092~4453~i5849~A
1180~Goblin Sponsorship~37~29~3391~4631~~p1178
1181~Goblin Sponsorship~37~29~4631~2496~~p1180
1182~Goblin Sponsorship~37~29~2496~=~i5852~p1181
1183~Goblin Sponsorship~37~29~2496~4630~i5852~p1182
1184~Parts of the Swarm~35~28~3428~4485~~H p1148 w6737,6738
1186~The Eighteenth Pilot~37~29~4630~4706~~p1183
1187~Razzeric's Tweaking~41~29~4706~=~i5862~p1186
1188~Safety First~41~29~4706~4708~i5862~p1187
1189~Safety First~41~29~4708~4706~i5865~p1188 w6726,6727
1190~Keeping Pace~41~29~4630~o20805~~p1137
1194~Rizzle's Schematics~41~29~o20805~4630~~p1190
1394~Final Passage~36~25~4488~2986~~H p6628 w6804,6806
1950~Get the Scoop~30~30~6548~=~e~c128 p1949
1951~Rituals of Power~40~30~6548~6546~i7274~c128 d p1950
2769~The Brassbolts Brothers~46~40~6169~4453~~A d b2770 n2770
4542~Message to Freewind Post~25~23~10079~10537~i11886~H
4767~Wind Rider~29~25~10377~=~i12356:10~H w4265
4770~Homeward Bound~29~25~10427~10428~e~H
4821~Alien Egg~26~24~10539~=~i12467~H
4841~Pacify the Centaur~25~23~10537~=~k4094:12,k4093:10,k4096:6~H p4542
4865~Serpent Wild~26~24~10539~10428~~H p4821
4881~Assassination Plot~28~23~~10638~~H i12564
4904~Free at Last~29~25~10646~10645~e~H w15469,15468
4966~Protect Kanati Greycloud~28~23~10638~=~e~H p4881 w15461,15462,15463
5062~Sacred Fire~27~24~10428~4046~i12732:10~H p4865
5064~Grimtotem Spying~28~24~10537~=~i12765,i12766,i12768~H p4841 w15457,15458,15459
5088~Arikara~28~24~4046~10428~i12925,i12785~H g p5062 w15464,15465,15466 y
5147~WANTED: Arnak Grimtotem~29~25~o176115~10537~i12884~H w15471,15470 y
5151~Hypercapacitor Gizmo~30~24~10941~=~i12946~H g w15467 y
5361~Family Tree~35~32~10537~11259~i13507~H
5762~Hemet Nesingwary~31~28~4452~715~i14542
8682~Skyseer the Elder~60~1~15584~=~~e w21100
8724~Morningdew the Elder~60~1~15604~=~~e w21100
]],
[1442] = [[
1057~Reclaiming the Charred Vale~27~20~3994~=~k4022:6,k4025:6,k4024:6,k4023:6~A y
1058~Jin'Zil's Forest Magic~26~20~3995~=~i5582:5,i5584:5,i5585:30,i5583~H w6664,6665
1059~Reclaiming the Charred Vale~27~20~3994~4048~~A p1057 w6675,6676
1061~The Spirits of Stonetalon~17~13~4047~4049~~H
1062~Goblin Invaders~19~13~4049~=~k3989:15~H
1063~The Elder Crone~18~13~4049~4046~~H p1062
1068~Shredding Machines~23~13~4049~=~k4073,k4074~H p1062
1071~A Gnome's Respite~21~17~4077~=~k3989:10,k3991:10~A p1085
1072~An Old Colleague~21~17~4077~4081~~A p1071
1073~Ineptitude + Chemicals = Fun~21~17~4081~=~i2455:4,i2458:2~A p1072
1074~Ineptitude + Chemicals = Fun~21~17~4081~4077~i5732~A p1073
1075~A Scroll from Mauren~21~17~4077~4078~~A p1071
1076~Devils in Westfall~21~17~4078~=~i5669~A p1075
1077~Special Delivery for Gaxim~21~17~4078~4077~i5731~A p1076
1078~Retrieval for Mauren~26~17~4078~=~i5675:8~A w6677
1079~Covert Ops - Alpha~22~17~4077~=~i5718,i5695,i5694,i5693,i5692~A p1077,1074 y
1080~Covert Ops - Beta~22~17~4077~=~i5717~A p1074,1077
1081~Reception from Tyrande~28~17~4079~7999~~A p1082 w6678,7334,7335,7336
1082~Update for Sentinel Thenysil~22~17~4080~4079~~A p1083+1084
1083~Enraged Spirits~26~20~4080~=~i5659:8~A p1091
1084~Wounded Ancients~28~22~4080~=~i5664~A p1091
1087~Cenarius' Legacy~25~20~4198~=~k4057:4,k4053:4,k4051:4~H
1088~Ordanus~29~20~4198~=~i5686~H p1087
1089~The Den~29~20~4198~o19599~i5689,i5690,i5691~H g p1088 w6669,6670,6671
1090~Gerenzo's Orders~22~17~4276~=~e
1091~Kaela's Update~22~17~4077~4080~i5717~A p1079+1080
1092~Gerenzo's Orders~22~17~4276~4201~i5733~p1090 w6666
1093~Super Reaper 6000~21~16~4201~=~i5734
1094~Further Instructions~21~16~4201~3442~i5735~p1093
1095~Further Instructions~27~16~3442~4201~~p1094
1096~Gerenzo Wrenchwhistle~27~16~4201~=~i5736~p1095 w6667,6668
1511~Ken'zigla's Draught~20~20~4197~5911~i6624~H c256 p1510
5881~Calling in the Reserves~28~23~11860~12576~i16189~H
6282~Harpies Threaten~26~18~11860~=~k4022:7,k4025:7,k4024:7,k4023:7~H
6283~Bloodfury Bloodline~26~18~11860~=~i16190~H g p6282 w16990,16987
6284~Arachnophobia~21~15~o177904~11860~i16192~H g w16891,16894
6301~Cycle of Rebirth~23~17~11864~=~i16205:10~H
6381~New Life~25~17~11864~=~o177929:10=Gaea seed planted~H p6301 w16985,16986 y
6393~Elemental War~25~19~11862~=~i16312:10~H
6401~Kaya's Alive~18~12~11857~11864~~H p6523
6421~Boulderslide Ravine~18~14~11861~=~i16581:10,e~H
6461~Blood Feeders~19~13~12816~=~k4005:10,k4007:7~H
6481~Earthen Arise~20~14~11861~=~k11920~H g p6421 w16981,1306 y
6523~Protect Kaya~18~12~11856~11857~e~H
6542~Report to Kadrak~19~17~11821~8582~~H x6541 n6543
6548~Avenge My Village~18~12~11857~=~k11910:8,k11911:6~H
6629~Kill Grundig Darkcloud~18~12~11857~=~k11858,k11912:6~H p6548
]],
[1443] = [[
261~Down the Scarlet Path~39~34~1182~=~k11561:30~A
1052~Down the Scarlet Path~40~34~1182~3980~i5539~A p261
1361~Regthar Deathgate~32~30~2229~3389~~H n1362
1362~The Kolkar of Desolace~32~30~3389~5395~~H
1365~Khan Dez'hepah~35~30~5395~=~i6066~H
1366~Centaur Bounty~31~30~5395~=~i6067:15~H p1365 w6780,6784
1367~Magram Alliance~33~30~5412~5398~~H
1368~Gelkis Alliance~33~30~5412~5397~~H
1369~Broken Tears~33~30~5398~=~i6083:3~p1367,1386
1370~Stealing Supplies~35~30~5397~=~i6069:6~p1368,1384 w3463,3464,3465
1371~Gizmo for Warug~35~30~5398~=~i4392~p1369
1373~Ongeku~37~30~5397~=~i6190~p1370
1374~Khan Jehn~37~30~5397~=~i6072~p1373
1375~Khan Shaka~37~30~5398~=~i6073~p1371
1380~Khan Hratha~42~30~5397~=~i6077~g p1374 w6773,6774
1381~Khan Hratha~42~30~5398~=~i6077~g p1375 w6788,6789
1382~Strange Alliance~35~30~5396~5397~~A
1384~Raid on the Kolkar~32~30~5397~=~i6079:10~A p1382
1385~Brutal Politics~35~30~5396~5398~~A
1386~Assault on the Kolkar~32~30~5398~=~k4632:12,k4633:12,k4634:6~A p1385
1387~Centaur Bounty~31~30~5752~=~i6067:15~A w6790
1437~Vahlarriel's Search~33~30~5642~o50961~~A
1438~Vahlarriel's Search~33~30~5642~5644~~A p1465
1439~Search for Tyranis~33~30~5644~=~i6767~A p1438
1440~Return to Vahlarriel~33~30~5644~5642~e~A p1439 w9687,9698,9699,11884
1454~The Karnitol Shipwreck~39~30~5638~o35251~~A p1453
1455~The Karnitol Shipwreck~39~30~o35251~5638~~A p1454
1456~The Karnitol Shipwreck~39~30~5638~=~i6245~A p1455
1457~The Karnitol Shipwreck~39~30~5638~5637~i6245~A p1456 w6791,6792
1458~Reagents for Reclaimers Inc.~33~30~5638~=~i6246:10,i6247:10~A p1453
1459~Reagents for Reclaimers Inc.~35~30~5638~=~i6248:7,i6249:3~A p1458
1465~Vahlarriel's Search~33~30~o50961~5642~i6479~A p1437
1466~Reagents for Reclaimers Inc.~40~30~5638~=~i6250:10,i6251:10,i6252:10~A p1459
1467~Reagents for Reclaimers Inc.~40~30~5638~5637~i6253~A p1466 w6793,6794
1480~The Corrupter~33~25~~4498~i20310~H i6766
1481~The Corrupter~33~25~4498~=~i6441~H p1480
1482~The Corrupter~35~25~4498~=~i6442~H p1481
1484~The Corrupter~35~25~4498~5641~~H p1482
1488~The Corrupter~40~25~5641~=~k5760,k5771~H g p1484 w6746,6747
5381~Hand of Iruxos~38~32~11624~=~i13542~H y
5386~Catch of the Day~37~32~11259~=~i13546:2~H w3858,4304,4338
5501~Bone Collector~39~33~11438~=~i13703:10~w15690
5561~Kodo Roundup~34~30~11596~=~k11627:5=Kodos Tamed~w15697,15698 y
5581~Portals of the Legion~38~32~11624~=~k11937:6=Portals Banished~H p5381 w16794,16873 y
5741~Sceptre of Light~33~30~11863~=~i15750
5763~Hunting in Stranglethorn~31~28~11877~715~i14546~H
5821~Bodyguard for Hire~35~30~11625~11596~e~w15689
5943~Gizelton Caravan~38~32~11626~11596~e~w15691,15692,15695
6027~Book of the Ancients~38~30~11863~=~i15803~p5741 w16791,16793 y
6132~Get Me Out of Here!~39~34~12277~6019~e
6134~Ghost-o-plasm Round Up~39~34~6019~=~i15849:8~w15864,15865 y
6141~Brother Anton~39~34~12336~1182~~A b261 n261
6142~Clam Bait~35~31~12031~=~i15924:10~H w15585,15587,15588
6143~Other Fish to Fry~36~32~12340~=~k4714:7,k4711:7,k4712:5~H
6161~Claim Rackmore's Treasure!~36~30~o177787~o177786~i15878,i15881~w16788,16789
6568~The Testament of Rexxar~60~55~10182~11872~i16785~H p6567
]],
[1444] = [[
2766~Find OOX-22/FE!~45~40~~7807~i8705~i8705
2767~Rescue OOX-22/FE!~45~40~7807~7406~e~p2766 w9647,9648
2821~The Mark of Quality~46~40~7852~=~i8973:10~A w9630,9631
2822~The Mark of Quality~46~40~7854~=~i8973:10~H w9633,9632
2844~The Giant Guardian~49~44~7765~7774~~A
2845~Wandering Shay~49~44~7774~7765~i9189,e~A p2844 w9656,9657
2847~Wild Leather Armor~45~30~7852~=~i4304:10~A s165:225
2848~Wild Leather Shoulders~45~30~7852~=~i8173:6,i8153~A s165:225 p2847 w8403
2849~Wild Leather Vest~45~30~7852~=~i8189:2,i8187:2,i8153~A s165:225 p2847 w8404
2850~Wild Leather Helmet~45~30~7852~=~i8175:2,i8176:2,i8153~A s165:225 p2847 w8405
2851~Wild Leather Boots~45~30~7852~=~i8193:2,i8197:2,i8153:2~A s165:225 p2847 w8406
2852~Wild Leather Leggings~45~30~7852~=~i8191:2,i8198:2,i8153:2~A s165:225 p2847 w8407
2853~Master of the Wild Leather~45~30~7852~4212~i9235~A s165:225 p2848+2849+2850+2851+2852 w8408
2854~Wild Leather Armor~45~30~7854~=~i4304:10~H s165:225
2855~Wild Leather Shoulders~45~30~7854~=~i8173:6,i8153~H s165:225 p2854 w8403
2856~Wild Leather Vest~45~30~7854~=~i8189:2,i8187:2,i8153~H s165:225 p2854 w8404
2857~Wild Leather Helmet~45~30~7854~=~i8175:2,i8176:2,i8153~H s165:225 p2854 w8405
2858~Wild Leather Boots~48~30~7854~=~i8193:2,i8197:2,i8153:2~H s165:225 p2854 w8406
2859~Wild Leather Leggings~45~30~7854~=~i8191:2,i8198:2,i8153:2~H s165:225 p2854 w8407
2860~Master of the Wild Leather~45~30~7854~3007~i9236~H s165:225 p2855+2856+2857+2858+2859 w8408
2862~War on the Woodpaw~42~39~7875~=~i9237:10~H
2863~Alpha Strike~43~39~7875~=~k5258:5~H p2862
2866~The Ruins of Solarsal~43~40~3936~o142179~~A
2867~Return to Feathermoon Stronghold~43~40~o142179~3936~~A p2866
2869~Against the Hatecrest~43~40~7877~=~i9247:10~A p3130
2870~Against Lord Shalzaru~45~40~7877~=~i9248~A p2869
2871~Delivering the Relic~45~40~7877~7878~i9248~A p2870 w9663,9664
2879~The Stave of Equinex~50~42~7764~o144063~i9306~A p2943 w9307
2902~Woodpaw Investigation~43~39~7875~o142195~~H p2863
2903~The Battle Plans~43~39~o142195~7875~i9266~H p2902 w9661,9662
2939~In Search of Knowledge~47~42~7764~7907~~A
2940~Feralas: A History~47~42~o142958~7907~~A p2939
2941~The Borrower~48~42~7907~7763~i9329~A p2940
2942~The Morrow Stone~50~42~o144063~7764~i9307~A p2879 w9654,9655 y
2943~Return to Troyas~48~42~7907~7764~i9331~A p2944
2944~The Super Snapper FX~48~42~7763~7907~i9330~A g p2941 y
2969~Freedom for All Creatures~47~38~7956~=~e~A
2970~Doling Justice~47~38~7957~=~k7726:12,k7725:10,k7727:6~A p2969
2972~Doling Justice~47~38~7957~7999~i9368~A p2970 w10705,10706
2973~A New Cloak's Sheen~45~38~4544~=~i9369:10~H
2974~A Grim Discovery~45~38~4544~=~i9460:20~H p2973
2975~The Ogres of Feralas~43~38~7777~=~k5229:10,k5237:10,k5232:5~H
2976~A Grim Discovery~45~37~4544~4485~i9462~H p2974 w11858,11859
2978~The Gordunni Scroll~43~38~~7777~i9370~H i9370
2979~Dark Ceremony~46~38~7777~=~i9371~H p2978
2980~The Ogres of Feralas~44~38~7777~=~k5236:10,k5240:10,k5234:5~H p2975
2982~The High Wilderness~44~39~7900~=~k5240:8,k5236:8,k5232:8~A
2987~Gordunni Cobalt~43~38~8021~=~i9463:12~H w9658,9660 y
3002~The Gordunni Orb~47~38~7777~7311~i9371~H p2979
3062~Dark Heart~50~45~7776~=~i9528~H g w9665,9666
3063~Vengeance on the Northspring~50~45~7776~=~k5362:4,k5363:4,k5364:4,k5366:4~H
3121~A Strange Request~45~40~8115~3216~i9629~H
3122~Return to Witch Doctor Uzer'i~45~40~3216~8115~i9628~H p3121
3123~Testing the Vessel~47~40~8115~=~i9594:10~H p3122 y
3124~Hippogryph Muisek~47~40~8115~=~i9595:10~H p3123 y
3125~Faerie Dragon Muisek~45~40~8115~=~i9596:8~H p3124 y
3126~Treant Muisek~50~40~8115~=~i9593:3~H p3125 y
3127~Mountain Giant Muisek~50~40~8115~=~i9597:7~H g p3126 y
3128~Natural Materials~50~40~8115~=~i9590:2,i9589:6,i9591:20,i9592:40~H p3122
3129~Weapons of Spirit~50~40~8115~=~~H p3127+3128 w9684,9686,9683,10652
3130~Against the Hatecrest~43~40~3936~7877~~A p2867
3445~The Sunken Temple~51~46~7900~7771~~A
3788~Jonespyre's Request~50~47~7736~7879~~A b3791 x3787 p3785 n3791
3791~The Mystery of Morrowgrain~50~47~7879~=~i11040:10~A w11888,11889
3841~An Orphan Looking For a Home~47~38~7956~9238~i11102~A p2972
3842~A Short Incubation~47~38~9238~=~i3825:2~A p3841
3843~The Newest Member of the Family~47~38~9238~9660~i11471~A p3842
4120~The Strength of Corruption~52~47~7776~=~k8957:12,k8961:12~H
4124~The Missing Courier~43~40~7877~7880~~A
4125~The Missing Courier~43~40~7880~o164909~~A p4124
4127~Boat Wreckage~44~40~o164909~7880~i11462~A p4125
4129~The Knife Revealed~44~40~7880~7879~i11462~A p4127
4130~Psychometric Reading~44~40~7879~7880~~A p4129
4131~The Woodpaw Gnolls~44~40~7880~o164953~~A p4130
4135~The Writhing Deep~46~40~o164953~o164954~~A p4131
4265~Freed from the Hive~46~40~o164954~7880~e~A p4135
4266~A Hero's Welcome~46~40~7880~3936~~A p4265 w11856,11857
4267~Rise of the Silithid~46~40~3936~7740~i11466~A p4266
4281~Thalanaar Delivery~44~40~~4048~i11463~A i11463
4297~Food for Baby~47~38~9660~=~i11472:5~A p3843
4298~Becoming a Parent~48~37~9660~=~~A p4297 w11474
5143~Tribal Leatherworking~55~40~7870~=~i8211,i8214~A s165:225 x5141,5144
6602~Blood of the Black Dragon Champion~60~55~10182~=~i16663~H j p6601 w16309
7003~Zapped Giants~48~45~14637~=~i18956:15~w19040
7721~Fuel for the Zapping~48~45~14637~=~i18958:10~w19039
7730~Zukk'ash Infestation~45~39~7875~=~i18961:20~H p2903
7731~Stinglasher~47~39~7875~=~i18962~H p2903
7732~Zukk'ash Report~48~39~7875~7010~i19020~H p7730+7731 w19038,19037
7733~Improved Quality~48~40~7852~=~i18947:10~A p2821 w19041
7734~Improved Quality~48~40~7854~=~i18947:10~H p2822 w19042
8679~Grimtotem the Elder~60~1~15581~=~~e w21100
8685~Mistwalker the Elder~60~1~15587~=~~e w21100
]],
[1445] = [[
220~Call of Water~23~20~5899~5901~i7810~H c64 p1534 w6637
1135~Highperch Venom~30~25~4456~=~i5809:10~A w6719
1166~Overlord Mok'Morokk's Concern~43~38~4500~=~i5834,i5835,i5836~H g w10702
1168~Army of the Black Dragon~43~38~4502~=~k4329:15,k4331:10,k4328:5~H w9705,9706 y
1169~Identifying the Brood~43~38~4501~=~i5840:15,i5841:15~H w9703,9704
1170~The Brood of Onyxia~43~38~4501~4500~~H p1169
1171~The Brood of Onyxia~43~38~4500~4501~~H p1170
1172~The Brood of Onyxia~45~38~4501~=~o20359:5=Egg of Onyxia destroyed~H g p1171 w10700,10701
1173~Challenge Overlord Mok'Morokk~45~38~4500~4501~e~H g p1172 w10703,10704
1177~Hungry!~36~32~4503~=~i5847:12~w9518,9519 y
1201~Theramore Spies~35~30~4791~=~k4834:9~H
1202~The Theramore Docks~35~30~4791~=~i5882~H p1201
1203~Jarl Needs a Blade~35~30~4792~=~i3853~p1206 w9622,5016
1204~Mudrock Soup and Bugs~38~33~4794~=~i5883:8~A
1205~Deadmire~45~35~3441~=~i5945~H
1206~Jarl Needs Eyes~35~30~4792~=~i5884:40~p1218 y
1218~Soothing Spices~35~30~4792~=~i3713:3~w6807
1219~The Orc Report~35~30~o20985~4947~i5917~A
1220~Captain Vimes~35~30~4947~4944~i5917~A p1219
1222~Stinky's Escape~37~30~4880~4794~e~A w3825
1238~The Lost Report~35~30~o20985~4791~i5917~H
1239~The Severed Head~35~30~o20985~4791~i5918~H p1238
1240~The Troll Witchdoctor~35~30~4791~2519~i5918~H p1239
1251~The Black Shield~35~30~o20992~4926~i5919~H
1252~Lieutenant Paval Reethe~40~30~o21042~4944~i5950~A
1253~The Black Shield~35~30~o20992~4944~i5919~A
1258~... and Bugs~40~33~4794~=~i5938:12~A p1204 w6801
1259~Lieutenant Paval Reethe~40~30~4944~4948~~A p1252
1260~Morgan Stern~38~33~1141~4794~~A b1204 n1204
1261~Marg Speaks~40~30~o2076~4791~i5942~H p1240
1262~Report to Zor~40~30~4791~4047~i5942~H p1261
1268~Suspicious Hoofprints~35~30~o187273~4926~~H
1269~Lieutenant Paval Reethe~37~30~o21042~4926~i5950~H
1270~Stinky's Escape~37~30~4880~3446~e~H w3825
1271~Feast at the Blue Recluse~37~30~1141~=~~A p1222+1258 w5951
1273~Questioning Reethe~37~30~4983~4926~e~H p1269 w6797,6798
1276~The Black Shield~37~30~4926~4943~i5919~H p1323
1282~They Call Him Smiling Jim~35~30~4921~4944~~A x1302
1284~Suspicious Hoofprints~35~30~o187273~4944~~A
1285~Daelin's Men~38~30~4948~4944~~A p1259
1286~The Deserters~38~30~4944~5089~~A p1285
1287~The Deserters~38~30~5089~4944~~A p1286
1319~The Black Shield~35~30~4944~4941~i5919~A p1253
1320~The Black Shield~35~30~4941~4944~~A p1319
1321~The Black Shield~35~30~4926~5087~i5919~H p1251
1322~The Black Shield~37~30~5087~=~i5959:6~H p1321 y
1323~The Black Shield~37~30~5087~4926~~H p1322
1534~Call of Water~23~20~5899~=~i7770~H c64 p1536
1535~Call of Water~22~20~5899~=~i7769~H c64 p1530
1536~Call of Water~22~20~5899~=~i7771~H c64 p1535
1948~Items of Power~40~30~6546~=~i1529,i7272~c128
1949~Hidden Secrets~38~30~6546~6548~~c128 p1947
1952~Mage's Wand~40~30~6546~=~~c128 p1951 w7514,11263,7513
1954~The Infernal Orb~40~35~6546~=~i7291~c128 p1953
1955~The Exorcism~40~35~6546~=~k6549,e~c128 g p1954
1956~Power in Uldaman~40~35~6546~=~i8053~c128 d p1955
1957~Mana Surges~40~35~6546~=~k6550:12~c128 p1956
1958~Celestial Power~40~35~6546~=~~c128 p1957 w7515,9517
4961~Cleansing of the Orb of Orahil~40~35~6546~=~k6549~c256 g p1799 w12642
4976~Returning the Cleansed Orb~40~35~6546~6266~i12642~c256 p4961
6570~Emberstrife~60~55~11872~10321~~H g p6569
6582~The Test of Skulls, Scryer~60~55~10321~=~i16869~H j p6570
6583~The Test of Skulls, Somnus~60~55~10321~=~i16870~H j p6570
6584~The Test of Skulls, Chronalis~60~55~10321~=~i16871~H j p6570
6585~The Test of Skulls, Axtroz~60~55~10321~=~i16872~H j p6582+6583+6584
6601~Ascension...~60~55~10321~10182~i16888~H p6585
6607~Nat Pagle, Angler Extreme~45~35~12919~=~i16967,i16970,i16968,i16969~s356:225
6624~Triage~45~35~12939~=~e~A s129:225
7541~Service to the Horde~45~30~4047~=~~H p1262 w18585,18586
8970~I See Alcaz Island In Your Future...~60~58~16033~=~i22094:20~g p8966,8967,8968,8969
]],
[1446] = [[
10~The Scrimshank Redemption~48~39~7724~=~i8593~p82
32~Rise of the Silithid~48~39~7724~7010~i8594~H p113
82~Noxious Lair Investigation~47~39~7724~5594~i8587:5~p992
110~Insect Part Analysis~48~39~7724~5594~~p10
113~Insect Part Analysis~48~39~5594~7724~i8594~p110
162~Rise of the Silithid~49~39~7724~7740~i8594~A p113
243~Into the Field~46~38~5204~7407~~H p238
351~Find OOX-17/TN!~48~43~~7784~i8623~i8623
379~Slake That Thirst~46~38~7407~=~i8483:5~H p243 w8524
648~Rescue OOX-17/TN!~48~43~7784~7406~e~p351 w9643,9644
654~Tanaris Field Sampling~46~38~~7407~i9440:8,i9441:8,i9438:8,i8523,i8524~H i8524 p379 y
992~Gadgetzan Water Survey~46~38~7724~=~i8585
1560~Tooga's Quest~50~40~5955~6015~e~w9638,9642
1690~Wastewander Justice~43~40~7407~=~k5618:10,k5616:10
1691~More Wastewander Justice~44~40~7407~=~k5615:8,k5623:6,k5617:10~p1690
1707~Water Pouch Bounty~44~40~7408~=~i8483:5~w8484
2605~The Thirsty Goblin~49~44~7564~=~i8428,i8429:30,i8430:30~y
2606~In Good Taste~49~44~7564~7583~i8603~p2605
2641~Sprinkle's Secret Ingredient~49~44~7583~=~i8526~p2606
2661~Delivery for Marin~49~44~7583~7564~i8528~p2641
2662~Noggenfogger Elixir~49~44~7564~=~~p2661 w8529
2741~The Super Egg-O-Matic~60~42~o142071~=~i8564~w8647
2768~Divino-matic Rod~47~40~7407~=~i8548~d w9533,9534
2770~Gahz'rilla~50~40~4453~=~i8707~d w11122
2771~A Good Head On Your Shoulders~45~40~7804~=~i7931:2,i7928~s164:210 p2764
2772~The World At Your Feet~45~40~7804~=~i7933:2,i7926~s164:210 p2764
2773~The Mithril Kid~45~40~7804~=~i7930:2,i7927~s164:210 p2764
2781~WANTED: Caliph Scorpidsting~46~39~o150075~7407~i8723
2846~Tiara of the Deep~46~40~6546~=~i9234~d w9527,9531
2861~Tabetha's Task~46~40~3048,4568,5144~6546~~d b2846 n2846
2864~Tran'rek~45~40~773~7876~~d b2865 n2865
2865~Scarab Shells~45~40~7876~=~i9238:5~d
2872~Stoley's Debt~45~40~2501~7881
2873~Stoley's Shipment~45~40~7881~=~i9244~p2872
2874~Deliver to MacKinley~45~40~7881~2501~i9245~p2873 w9636,9637
2875~WANTED: Andre Firebeard~45~40~o142122,o150075~7882~i9246
2876~Ship Schedules~45~40~~7882~i9250~i9250
2936~The Spider God~45~40~3188~=~e~H d p2935
2954~The Stone Watcher~50~45~7918~o142343~e~g p2946,2966
2991~Nekrum's Medallion~47~40~8022~=~i9471~A d p2990
3022~Handle With Care~47~42~7763~7916~i9507~A
3042~Troll Temper~45~40~7804~=~i9523:20~d
3161~Gahz'ridian~48~43~7771~=~i8443:30~w10827,10826 y
3321~Did You Lose This?~50~40~7804~=~e~s164:210 p2771+2772+2773 w10418
3362~Thistleshrub Valley~50~45~7876~=~k5490:8,k5485:8
3444~The Stone Circle~51~46~7771~=~i10556~p3380,3445
3520~Screecher Spirits~44~40~8579~=~k8612:3=Screecher Spirits collected~y
3527~The Prophecy of Mosh'aru~47~40~8579~=~i10660,i10661~d p3520
3638~The Pledge of Secrecy~47~30~8126~=~i11270~s202:200 x3640,3642 p3526,3629,3633,4181
3639~Show Your Work~47~30~8126~=~i4394:20,i10507:20,i4384:5~s202:200 p3638 w10791
4324~Yuka Screwspigot~53~48~9706~9544~~d b4136 n4136
4496~Bungle in the Jungle~53~50~5594~=~i11837,i11018:5~p4493,4494
4504~Super Sticky~54~48~7876~=~i11834:12
4507~Pawn Captures Queen~54~50~5594~=~i11835~p4496
4508~Calm Before the Storm~54~50~5594~7740~i11844~A p4507
4509~Calm Before the Storm~54~50~5594~7010~i11844~H p4507
4788~The Final Tablets~58~40~10460~=~i12740,i12741~d p5065
5801~Fire Plume Forged~57~55~5411~11056~i14645~A p5538
5802~Fire Plume Forged~57~55~5411~11057~i14645~H p5514
5863~The Dunemaul Compound~49~44~11758~=~k5474:10,k5472:10,k12046~w16738,16739
6610~Clamlette Surprise~45~35~8125~=~i12207:12,i7974:10,i8932:20~s185:225 w16971
7652~A Blue Light Bargain~60~50~14567~=~~s164:265
7653~Imperial Plate Belt~60~50~14567~=~i12359:20~s164:265 p7652 w12688
7654~Imperial Plate Boots~60~50~14567~=~i12359:40~s164:265 p7652 w12700
7655~Imperial Plate Bracer~60~50~14567~=~i12359:20~s164:265 p7652 w12690
7656~Imperial Plate Chest~60~50~14567~=~i12359:60~s164:265 p7652 w12705
7657~Imperial Plate Helm~60~50~14567~=~i12359:50~s164:265 p7652 w12701
7658~Imperial Plate Leggings~60~50~14567~=~i12359:60~s164:265 p7652 w12715
7659~Imperial Plate Shoulders~60~50~14567~=~i12359:20~s164:265 p7652 w12687
8182~The Hand of Rastakhan~58~40~10460~14875~~j p8181
8365~Pirate Hats Ahoy!~45~40~15165~=~i20519:20
8366~Southsea Shakedown~45~40~7882~=~k7855:10,k7856:10,k7857:10,k7858:10~w20640,20641
8555~The Charge of the Dragonflights~60~60~15192~=~~p8519
8576~Translating the Ledger~60~60~11811~=~~p8575
8577~Stewvul, Ex-B.F.F.~60~60~11811~o180642~~p8576
8584~Never Ask Me About My Business~60~60~11811~8125~~p8576
8585~The Isle of Dread!~60~60~8125~=~i21027,i21024:20~j p8584
8586~Dirge's Kickin' Chimaerok Chops~60~60~8125~=~i9061:20,i8150:20~p8585 w21025,21023
8587~Return to Narain~60~60~8125~11811~i21028~p8586
8597~Draconic for Dummies~60~60~11811~o180652~~p8576
8598~rAnS0m~60~60~o180652~11811~i21029~p8597
8599~Love Song for Narain~60~60~15526~11811~i21032~p-8597
8606~Decoy!~60~60~11811~=~k15554=Who Does Number Two Work For?~g p8598
8620~The Only Prescription~60~60~11811~=~i21111~j p8606 w21517
8671~Ragetotem the Elder~60~1~15573~=~~e w21100
8684~Dreamseer the Elder~60~1~15586~=~~e w21100
8728~The Good News and The Bad News~60~60~11811~=~i12360:20,i18562:10,i12800:10,i12361:10~p8578+8587+8620
8742~The Might of Kalimdor~60~60~15192~=~~p8729+8730+8741
8747~The Path of the Protector~60~60~15192~=~~x8752,8757 w21196
8748~The Path of the Protector~60~60~15192~=~i21196~f910:3000 x8753,8758 p8747 w21197
8749~The Path of the Protector~60~60~15192~=~i21197~f910:9000 x8754,8759 p8748 w21198
8750~The Path of the Protector~60~60~15192~=~i21198~f910:21000 x8755,8760 p8749 w21199
8751~The Protector of Kalimdor~60~60~15192~=~i21199~f910:42000 x8756,8761 p8750 w21200
8752~The Path of the Conqueror~60~60~15192~=~~x8747,8757 w21201
8753~The Path of the Conqueror~60~60~15192~=~i21201~f910:3000 x8748,8758 p8752 w21202
8754~The Path of the Conqueror~60~60~15192~=~i21202~f910:9000 x8749,8759 p8753 w21203
8755~The Path of the Conqueror~60~60~15192~=~i21203~f910:21000 x8750,8760 p8754 w21204
8756~The Qiraji Conqueror~60~60~15192~=~i21204~f910:42000 x8751,8761 p8755 w21205
8757~The Path of the Invoker~60~60~15192~=~~x8747,8752 w21206
8758~The Path of the Invoker~60~60~15192~=~i21206~f910:3000 x8748,8753 p8757 w21207
8759~The Path of the Invoker~60~60~15192~=~i21207~f910:9000 x8749,8754 p8758 w21208
8760~The Path of the Invoker~60~60~15192~=~i21208~f910:21000 x8750,8755 p8759 w21209
8761~The Grand Invoker~60~60~15192~=~i21209~f910:42000 x8751,8756 p8760 w21210
8921~The Ectoplasmic Distiller~60~58~16014~=~i16006,i16203:4,i13423:10,i22338:25~p8922,8923 w22320
8922~A Supernatural Device~60~58~16013~16014~i21985~A p8905,8906,8907,8908,8909,8910,8911,8912
8923~A Supernatural Device~60~58~16012~16014~i22382~H p8913,8914,8915,8916,8917,8918,8919,8920
8924~Hunting for Ectoplasm~60~58~16014~=~i21937:12,i21936:12,i21935:12~p8921 y
8925~A Portable Power Source~60~58~16014~=~i21938~p8924
8928~A Shifty Merchant~60~58~16014~=~i21939~g p8925
9250~Frame of Atiesh~60~60~~15192~i22727~j i22727
9251~Atiesh, the Befouled Greatstaff~60~60~15192~=~i22733,i22734~j p9250
9257~Atiesh, Greatstaff of the Guardian~60~60~15192~=~k16387=Atiesh Cleansed~c16 d x9269,9270,9271 p9251 w22631 y
9269~Atiesh, Greatstaff of the Guardian~60~60~15192~=~k16387=Atiesh Cleansed~c1024 d x9257,9270,9271 p9251 w22632 y
9270~Atiesh, Greatstaff of the Guardian~60~60~15192~=~k16387=Atiesh Cleansed~c128 d x9257,9269,9271 p9251 w22589 y
9271~Atiesh, Greatstaff of the Guardian~60~60~15192~=~k16387=Atiesh Cleansed~c256 d x9257,9269,9270 p9251 w22630 y
]],
[1447] = [[
3141~Loramus~57~45~7783~=~e~p2744
3382~A Crew Under Fire~57~48~8380~=~e~r
3508~Breaking the Ward~58~45~7783~=~~p3141
3509~The Name of the Beast~58~45~7783~6134~~p3508
3510~The Name of the Beast~58~45~6134~=~i10599,i10598,i10600~g p3509
3511~The Name of the Beast~58~45~6134~7783~i10610~p3510
3517~Stealing Knowledge~52~45~8587~=~i10538,i10539,i10540,i10541~H
3518~Delivery to Magatha Grimtotem~52~45~8587~4046~i10538~H p3517 y
3541~Delivery to Jes'rimon~52~45~8587~8659~i10539~H p3517
3542~Delivery to Andron Gant~52~45~8587~6522~i10540~H p3517
3561~Delivery to Archmage Xylem~52~45~8587~8379~i10541~H p3517
3562~Magatha's Payment to Jediga~52~45~4046~8587~i10678~H p3518
3563~Jes'rimon's Payment to Jediga~52~45~8659~8587~i10680~H p3541
3564~Andron's Payment to Jediga~52~45~6522~8587~i10679~H p3542
3565~Xylem's Payment to Jediga~52~45~8379~8587~i10681~H p3561
3601~Kim'jael Indeed!~53~47~8420~=~i10717,i10715,i10722,i10718~w10830
3602~Azsharite~58~45~7783~=~i10714:20,t=Crystallized Note~g p3511 y
3621~The Formation of Felbane~58~45~7783~7802~i10738~p3602
5141~Dragonscale Leatherworking~55~40~7866~=~i8203:2,i8204:2,i8165:10~A s165:225 x5143,5144
5534~Kim'jael's "Missing" Equipment~53~47~8420~=~i13815~p3601
5535~Spiritual Unrest~47~45~11548~=~k6116:6,k6117:6
5536~A Land Filled with Hatred~47~45~11548~=~k6125:6,k6126:2,k6127:2
6804~Poisoned Water~56~55~13278~=~i17309:12~y
6805~Stormers and Rumblers~57~55~13278~=~k11744:15,k11746:15
6821~Eye of the Emberseer~60~56~13278~=~i17322~j p6804+6805
6822~The Molten Core~60~57~13278~=~k11658,k11668,k11673,k12101~j p6821
6823~Agent of Hydraxis~60~60~13278~=~~p6822
6824~Hands of the Enemy~60~60~13278~=~i17332,i17329,i17331,i17330~j p6823
7486~A Hero's Reward~60~60~13278~o179551~~p6824 w18399,18398
8153~Courser Antlers~52~50~8405~=~i20017:2~c4 p8151
8231~Wavethrashing~52~50~8405~=~i20087:6~c4 p8153
8232~The Green Drake~52~50~8405~=~i20019~c4 d p8231 w20083,19991,19992
8235~Encoded Fragments~52~50~8379~=~i20023:10~c8 p8234
8236~The Azure Key~52~50~8379~6768~i20022~c8 d p8235 w19984,20255,19982
8251~Magic Dust~52~50~8379~=~i20028:10~c128 p8250
8252~The Siren's Coral~52~50~8379~=~i20029:6~c128 p8251
8253~Destroy Morphaz~52~50~8379~=~i20085~c128 d p8252 w20035,20037,20036
8255~Of Coursers We Know~52~50~8405~=~i20027:4~c16 p8254
8256~The Ichor of Undeath~52~50~8405~=~i7972~c16 p8255
8257~Blood of Morphaz~52~50~8405~10922~i20025~c16 d p8256 w19990,20082,20006
8575~Azuregos's Magical Ledger~60~60~~11811~i20949~i20949
8720~Skygleam the Elder~60~1~15600~=~~e w21100
8729~The Wrath of Neptulon~60~60~11811~15192~i21137~j p8728 w21526,21527
9362~Warlord Krellian~60~60~8379~=~i23250~c128
9364~Fragmented Magic~60~60~8379~=~k16479:50~c128 p9362 y
]],
[1448] = [[
939~Flute of Xavaric~54~49~~9116~i11674:5~A i11668 y
4101~Cleansing Felwood~55~48~9528~=~i11503:15~A
4102~Cleansing Felwood~55~48~9529~=~i11503:15~H
4261~Ancient Spirit~56~49~9598~3848~e~A p4442 w11873,11874
4421~The Corruption of the Jadefire~54~49~9116~=~k7109:11,k7110:9,k7106:9,k9454~A
4441~Felbound Ancients~54~49~9116~=~i5646~A p939
4442~Purified!~54~49~9116~=~~A p4441 w11445
4505~Well of Corruption~54~49~9996~=~i12567~H
4506~Corrupted Sabers~54~49~9996~=~e~H p4505
4521~Wild Guardians~56~52~10306~=~k7451:15,k7450:15~H
4721~Wild Guardians~59~52~10306~=~k7454:10~H p4741
4741~Wild Guardians~58~52~10306~=~k7453:13~H p4521
4906~Further Corruption~54~49~9116~=~k7111:8,k7108:8,k7107:8,k10648~A p4421 w11875
5155~Forces of Jaedenar~51~48~10922~=~k7125:4,k7113:4,k7115:6,k7112:6
5156~Verifying the Corruption~54~48~10921~=~k9878:2,k9879:2,e~g
5157~Collection of the Corrupt Water~52~48~10922~=~i12907~p5155
5158~Seeking Spiritual Aid~52~48~10922~5901~i12907~p5157
5159~Cleansed Water Returns to Felwood~54~48~5901~10922~i12906~p5158
5165~Dousing the Flames of Protection~55~48~10922~=~o176158=Extinguish the Brazier of Pain,o176159=Extinguish the Brazier of Malice,o176160=Extinguish the Brazier of Suffering,o176161=Extinguish the Brazier of Hatred~p5159
5202~A Strange Red Key~55~49~~11016~i13140~i13140
5203~Rescue From Jaedenar~55~49~11016~11019~e~p5202
5204~Retribution of the Light~57~49~11019~11020~k9518~p5203 w13562
5242~A Final Blow~58~48~10922~=~k9861,k9860,i13207~p5165 w15707,15708,15709
5249~To Winterspring!~56~53~10924~11079~~A b5244 x5250 n5244
5385~The Remains of Trey Lightforge~57~49~11020~11019~i13562~p5204 w15706,15705
5882~Salve via Hunting~55~48~9528~=~i11515:6~A p4101 w11516
5883~Salve via Mining~55~48~9528~=~i11513:4~A s186:1 p4101 w11516
5884~Salve via Gathering~55~48~9528~=~i11514:4~A s182:1 p4101 w11516
5885~Salve via Skinning~55~48~9528~=~i11512:5~A s393:1 p4101 w11516
5886~Salve via Disenchanting~55~48~9528~=~i11174~A s333:1 p4101 w11516
5887~Salve via Hunting~55~48~9529~=~i11515:6~H p4102 w11516
5888~Salve via Mining~55~48~9529~=~i11513:4~H s186:1 p4102 w11516
5889~Salve via Gathering~55~48~9529~=~i11514:4~H s182:1 p4102 w11516
5890~Salve via Skinning~55~48~9529~=~i11512:5~H s393:1 p4102 w11516
5891~Salve via Disenchanting~55~48~9529~=~i11174~H s333:1 p4102 w11516
6031~Runecloth~55~50~11557~=~i14047:30~f576:3000 w15822,15823
6032~Sacred Cloth~55~50~11557~=~i14342:2~s197:290 f576:3000
6162~A Husband's Last Battle~51~46~9620~=~i15879~H
7601~What Niby Commands~50~50~14469~14470~~c256
7602~Flawless Fel Essence~55~50~14470~=~i18624,i18622,i18623~c256 p7601
7603~Kroshius' Infernal Core~55~50~14470~14469~i18625~c256 g p7602 w18762 y
7624~Ulathek the Traitor~58~60~9516~=~i18719~c256 p7623
7625~Xorothian Stardust~60~60~9516~14437~i18687~c256 p7624
8420~Hot and Itchy~52~50~14470~=~i14256~c256 x8419
8421~The Wrong Stuff~52~50~14470~=~i20613:10,i20614:4~c256 p8419,8420
8422~Trolls of a Feather~52~50~14470~=~i20606:2,i20607:2,i20608:2~c256 d p8421 w20536,20534,20530
8460~Timbermaw Ally~48~45~11554~=~k7153:6,k7155:6,k7154:6~w21311,21312
8461~Deadwood of the North~55~45~15395~=~k7156:6,k7157:6,k7158:6~w21316,21317
8462~Speak to Nafien~55~45~11554~15395~~p8460
8464~Winterfall Activity~58~45~11556~=~k7439:8,k7440:8,k7438:8~w21318,21319,21320,21322
8465~Speak to Salfa~55~45~15395~11556~~p8461
8470~Deadwood Ritual Totem~55~45~~11558~~i20741 w13446,13444 y
8481~The Root of All Evil~60~45~11555~=~i21145~g f576:42000 w21326 y
8484~The Brokering of Peace~60~45~11555~2784~~A f576:42000 y
8485~The Brokering of Peace~60~45~11555~4949~~H f576:42000 y
8723~Nightwind the Elder~60~1~15603~=~~e w21100
]],
[1449] = [[
974~Finding the Source~55~51~10302~=~k10541=Find the hottest area of Fire Plume Ridge~y
980~The New Springs~55~51~10302~9298~~p974
3844~It's a Secret to Everybody~52~47~o161505~o161504
3845~It's a Secret to Everybody~52~47~o161504~8737~i11104,i11105,i11106~p3844
3881~Expedition Salvation~53~48~9270~=~i11113,i11112
3882~Roll the Bones~51~49~9272~=~i11114:8~w11908,11909
3883~Alien Ecology~52~48~9271~=~i11131
3884~Williden's Journal~50~48~~9270~i11116~i11116
3908~It's a Secret to Everybody~52~47~8737~9298~i11133~p3845
3909~The Videre Elixir~52~47~9298~=~i11243~p3908
3912~Meet at the Grave~52~47~9298~9299~t=Videre Elixir Used at Gravestone~p3909 y
3913~A Grave Situation~52~47~9299~o148504~i11136~p3912
3914~Linken's Sword~52~47~o148504~8737~i11162~p3913
3941~A Gnome's Assistance~52~47~8737~9117~~p3914
3942~Linken's Memory~54~47~9117~9116~~p3941
3961~Linken's Adventure~54~47~9117~8737~i11522~p4005
3962~It's Dangerous to Go Alone~56~47~8737~=~k9376,i11179~g p3961 w11905,11902,11904 y
4005~Aquementas~54~47~9116~9117~i11522,i11172:11,i11173,i11169~p4084 y
4084~Silver Heart~55~47~9116~=~i11172:11,i11173~p3942
4141~Muigin and Larion~52~47~9119~=~i11316:15~A
4142~A Visit to Gregan~52~47~9119~7775~i11316~A p4141
4143~Haze of Evil~52~47~7775~9119~i11318:5~A d p4142
4144~Bloodpetal Sprouts~53~47~9119~=~i11315:3~A p4143
4145~Larion and Muigin~52~47~9118~=~k6509:5,k6512:5,k6510:5,k6511:5~H
4147~Marvon's Workshop~52~47~9118~8496~~H p4145
4148~Bloodpetal Zapper~53~47~9118~=~i11315~H d p4146 w11320
4243~Chasing A-Me 01~53~48~9618~9623
4244~Chasing A-Me 01~53~48~9623~=~i10561~p4243
4245~Chasing A-Me 01~53~48~9623~9618~e~p4244
4284~Crystals of Power~53~47~9117~=~i11186:7,i11188:7,i11185:7,i11184:7
4285~The Northern Pylon~53~47~9117~=~e~p4284
4287~The Eastern Pylon~53~47~9117~=~e~p4284
4288~The Western Pylon~53~47~9117~=~e~p4284
4289~The Apes of Un'Goro~55~47~9619~=~i11478:2,i11479:2,i11480:2
4290~The Fare of Lar'korwi~53~48~9619~=~i11504
4291~The Scent of Lar'korwi~53~48~9619~=~i11509:2~p4290
4292~The Bait for Lar'korwi~56~48~9619~=~i11510~p4291 w11876,11882
4301~The Mighty U'cha~55~50~9619~=~i11476~p4289 w11906,11907
4321~Making Sense of It~53~47~9117~=~e~p4285+4287+4288 w11482
4491~A Little Help From My Friends~55~50~9999~9997~e~p4492 w11910,11911,11913
4492~Lost!~55~50~9997~9999~i15722
4501~Beware of Pterrordax~55~49~o174682~9997~k9166:10,k9167:15~w11918,11919
4502~Volcanic Activity~55~49~8496~=~i11829:9
4503~Shizzle's Flyer~51~49~9998~=~i11830:8,i11831:8~w11915,11916,11917
8681~Thunderhorn the Elder~60~1~15583~=~~e w21100
9051~Toxic Test~52~50~9619~=~e~c1024 g p9052
9052~Bloodpetal Poison~52~50~9619~=~i22435:8,i22434:8~c1024 w13446
9053~A Better Ingredient~52~50~9619~=~i22444~c1024 d p9051 w22274,22272,22458
]],
[1450] = [[
28~Trial of the Lake~16~16~11802~11799~e~H m32 c1024 p26
29~Trial of the Lake~16~16~11802~11799~e~A m8 c1024 p27
30~Trial of the Sea Lion~16~16~11799~11802~i15885~H m32 c1024 p28
31~Aquatic Form~16~16~11802~3033~i15885~H m32 c1024 p30 w16608
272~Trial of the Sea Lion~16~16~11799~11802~i15885~A m8 c1024 p29
1124~Wasteland~55~54~11801~13220~i17355~p1123,6762
1185~Under the Chitin Was...~57~54~11939~=~~p6845
5061~Aquatic Form~16~16~11802~4217~i15885~A m8 c1024 p272 w16608
5526~Shards of the Felvine~60~56~11801~=~i18540,i18501~d p5527 w18535,18536 y
5527~A Reliquary of Purity~60~56~11801~=~i22201
5929~Great Bear Spirit~10~10~11802~=~e~A m8 c1024 p5921
5930~Great Bear Spirit~10~10~11802~=~e~H m32 c1024 p5922
5931~Back to Darnassus~10~10~11802~4217~~A m8 c1024 p5929
5932~Back to Thunder Bluff~10~10~11802~3033~~H m32 c1024 p5930
6122~The Principal Source~14~14~11802~3702~i15845~A m8 c1024 p6121
6125~Power over Poison~14~14~11802~4217~~A m8 c1024 p6124
6127~The Principal Source~14~14~11802~3448~i15843~H m32 c1024 p6126
6130~Power over Poison~14~14~11802~3033~~H m32 c1024 p6129
6845~Uncovering Past Secrets~57~54~11939~11801~~p6844 w18400,18402
8446~Shrouded in Nightmare~60~60~~11832~i20644~i20644
8447~Waking Legends~60~60~11832~=~e~p8446 w20600
8735~The Nightmare's Corruption~60~60~11832~=~i21147,i21149,i21148,i21146~j p8734
8736~The Nightmare Manifests~60~60~11832~=~e~j p8735 w21531,21532
8741~The Champion Returns~60~60~11832~15192~i21139~p8736
8862~Elune's Candle~60~10~15864~=~i21100:5~e w21713,21640
8868~Elune's Blessing~60~40~15864~=~e~j e w21540,21640,7912
]],
[1451] = [[
1125~The Spirits of Southwind~55~54~13220~=~k12178:8,k12179:8~p1124
1126~Hive in the Tower~57~54~13220~=~i17346,i17345~p1125 y
6844~Umber, Archivist~57~54~13220~11939~i17346~p1126
7785~Examine the Vessel~60~60~~14347~i19016~i19016
7786~Thunderaan the Windseeker~60~60~14347~=~i17771:10,i19017,i18563,i18564~j p7785
7787~Rise, Thunderfury!~60~60~~14347~i19018~i19018 p7786 w19019
8277~Deadly Desert Venom~55~54~15189~=~i20373:8,i20376:8
8278~Noggle's Last Hope~57~54~15189~=~i20375:3,i20374:3,i20377:3~p8277 w13446,13444
8279~The Twilight Lexicon~60~54~15194~=~i20394,i20395,i20396~p8285
8280~Securing the Supply Lines~55~54~15191~=~k11740:15~x8275,8276
8281~Stepping Up Security~57~54~15191~=~k11741:20~p8280
8282~Noggle's Lost Satchel~58~54~15190~=~i20379~p8278 w13452,13447
8283~WANTED: Deathclasp, Terror of the Sands~59~54~o180448~15182~i20385~g w20646,20647 y
8284~The Twilight Mystery~58~54~15183~=~i20378:8
8285~The Deserter~59~54~15183~15194~i20401~p8284
8286~What Tomorrow Brings~60~60~15180~=~e
8287~A Terrible Purpose~60~54~15194~15181~i20405~p8279
8301~The Path of the Righteous~60~60~15180~=~i20384:200~g p8288 w20403
8303~Anachronos~60~60~15180~15192~~p8301
8304~Dearest Natalia~60~60~15181~=~k15221=Frankal Questioned,k15222=Rutgar Questioned~g
8305~Long Forgotten Memories~60~60~15192~o180633~e~p8303
8306~Into The Maw of Madness~60~58~15181~=~k15215=The Fate of Mistress Natalia Mar'alith~g p8304 w20724
8307~Desert Recipe~57~54~15174~o180503~~s185:285
8308~Brann Bronzebeard's Lost Letter~60~58~~15170~i20461~g i20461 w20723
8309~Glyph Chasing~60~58~15170~=~i20455,i20454,i20456~g p8304 y
8310~Breaking the Code~60~58~15171~=~i20457,i20458,i20459~g p8304
8313~Sharing the Knowledge~57~54~o180503~15174~i20467~s185:285 p8307
8314~Unraveling the Mystery~60~58~15170~15183~i20463~g p8309+8310
8315~The Calling~60~58~15183~=~i20465~g p8314
8316~Armaments of War~60~58~15183~=~~c1 j p8315 w20699,20710
8317~Kitchen Assistance~57~54~15174~=~i20452:10~s185:285 p8313
8318~Secret Communication~60~57~15306~=~i20404:10
8320~Twilight Geolords~60~60~15270~=~k11881:10
8321~Vyral the Vile~60~60~15270~=~i20466~p8320 w20650,20649
8323~True Believers~59~54~15194~=~i20404:10~p8279
8331~Aurel Goldleaf~60~60~15270~15282~~g f609:3000
8332~Dukes of the Council~60~60~15282~=~i14344,i20513:3~g f609:3000 p8331 w20422
8341~Lords of the Council~60~60~15282~=~i14344:5,i20514:3~g f609:21000 w20451
8343~Goldleaf's Discovery~60~60~15270~15282~~f609:21000 n8341
8348~Signet of the Dukes~60~60~15306~=~i20514~g f609:3000 p8349 w20601
8349~Bor Wildmane~60~60~15282~15306~~g f609:3000 p8332
8351~Bor Wishes to Speak~60~60~15282~15306~~j f609:21000 p8341
8352~Scepter of the Council~60~60~15306~=~i20515~j f609:21000 p8351 w20602
8361~Abyssal Contacts~60~60~15306~=~i20513~g w20603
8376~Armaments of War~60~58~15183~=~~A c2 j p8315 w20700,20711
8377~Armaments of War~60~58~15183~=~~c4 j p8315 w20702,20713
8378~Armaments of War~60~58~15183~=~~c8 j p8315 w20703,20715
8379~Armaments of War~60~58~15183~=~~c16 j p8315 w20707,20717
8380~Armaments of War~60~58~15183~=~~H c64 j p8315 w20701,20712
8381~Armaments of War~60~58~15183~=~~c384 j p8315 w20705,20716
8382~Armaments of War~60~58~15183~=~~c1024 j p8315 w20704,20714
8519~A Pawn on the Eternal Board~60~60~o180633~15192~i20415~p8305 y
8654~Primestone the Elder~60~1~15570~=~~e w21100
8719~Bladesing the Elder~60~1~15599~=~~e w21100
8743~Bang a Gong!~60~60~o180717~=~i21175~e p8742 w21176
8745~Treasure of the Timeless One~60~60~15693~=~~p8742 w21523,21522,21521,21520
8800~Cenarion Battlegear~60~60~15540~15176
8857~Secrets of the Colossus - Ashi~60~51~15798~7406~i21534~e w21528
8858~Secrets of the Colossus - Regal~60~51~15799~14625~i21535~e w21528
8859~Secrets of the Colossus - Zora~60~51~15797~11034~i21533~e w21528
9023~The Perfect Poison~60~60~16091~=~i22216,i22217~j w22378,22379,22377,22348,22347,22380
9248~A Humble Offering~60~58~15282~=~i20515~f609:9000 w22725
9415~Report to Marshal Bluewall~60~53~17082~17080~~A
9416~Report to General Kirika~60~53~17081~17079~~H n9422
9419~Scouring the Desert~60~55~17080~=~k17090=Return Silithyst~A v p9415 w13446,13444
9422~Scouring the Desert~60~55~17079~=~k18199=Deliver Silithyst~H v w13446,13444
]],
[1452] = [[
969~Luck Be With You~60~55~10307~=~i12334:10~g y
975~Cache of Mau'ari~60~55~10307~=~e~p969 w12384
977~Are We There, Yeti?~58~52~10305~=~i12367:2~p3783
3783~Are We There, Yeti?~56~52~10305~=~i12366:10
4809~Chillwind Horns~54~50~10468~=~i12444:8~p4808
4810~Return to Tinkee~54~50~10468~10267~i12445~p4809 w15862,15863
4842~Strange Sources~56~51~9298~=~e~p980 w15789
4861~Enraged Wildkin~59~53~10301~o175587~~A
4863~Enraged Wildkin~59~53~o175587~o175586~~A p4861
4864~Enraged Wildkin~59~53~o175586~10301~i12525,i12524~A p4863
4882~Guarding Secrets~59~52~~10306~i12558~H i12558
4883~Guarding Secrets~59~52~10306~5770~i12558~H p4882 w15796,15797
4901~Guardians of the Altar~59~52~10300~7916~e~A p979
4902~Wildkin of Elune~57~52~7916~3516~~A p4901 w16622,16623
4907~Tinkee Steamboil~60~57~10468~10267~~j b4734 p4810 n4734
5047~Pip Quickwit, At Your Service!~60~55~10776~10637~i12710~d y
5054~Ursius of the Shardtooth~56~53~10303~=~k10806~H g
5055~Brumeran of the Chillwind~58~53~10303~=~k10807~H g p5054
5056~Shy-Rotam~60~53~10303~=~k10737,i12733~H g p5055 w15783,15782 y
5057~Past Endeavors~60~53~10303~=~~p5056 w15704
5082~Threat of the Winterfall~56~52~9298~=~k7442:8,k7440:8,k7441:8
5083~Winterfall Firewater~56~52~~9298~i12771~i12771
5084~Falling to Corruption~56~52~9298~o176091~~p5083
5085~Mystery Goo~56~52~o176091~9298~i12813~p5084
5086~Toxic Horrors~56~52~9298~=~i12822:3~p5085
5087~Winterfall Runners~57~52~9298~=~i12829~p5086
5121~High Chief Winterfall~59~52~9298~=~k10738~g p5087 w15784,15786,15787
5123~The Final Piece~59~52~~9298~i12842~i12842 p5087
5124~Fiery Plate Gauntlets~60~55~10637~=~i12812,i12655:6,i7078:2,i7910:4~g p5103 w12699,12631
5126~Lorax's Tale~60~55~10918~=~e~s164:285
5127~The Demon Forge~60~55~10918~=~i12847,i12806~d s164:285 p5126 w12696,9224,12849
5128~Words of the High Chief~59~52~9298~10920~i12842~p5123
5161~Wrath of the Blue Flight~60~57~10929~=~~p5160
5163~Are We There, Yeti?~58~52~10305~=~k10978=Scare Legacki,k7583=Scare Sprinkle,k10977=Scare Quixxil~p977 w15778 y
5244~The Ruins of Kel'Theril~56~53~11079~10301~~A
5245~Troubled Spirits of Kel'Theril~56~53~10301~10304~i12896,i12897,i12898,i12899~A p5244
5252~Remorseful Highborne~58~53~10684~11079~i13347~A p5248
5253~The Crystal of Zin-Malor~58~53~11079~3516~i13347~A p5252 w15791,15792,15795
5305~Sweet Serenity~60~50~11191~=~i13351~d s164:250 w12824
5306~Snakestone of the Shadow Huntress~60~50~11192~=~i13352~d s164:250 w12821
5307~Corruption~60~50~11193~=~i13350~d s164:250 w12825
6028~The Everlook Report~52~50~10431~10840~i15788~A
6029~The Everlook Report~52~50~10431~10839~i15788~H
6030~Duke Nicholas Zverenhoff~52~50~10431~11039~i15790
6502~Drakefire Amulet~60~50~10929~=~i16663~A j p6501 w16309
6603~Trouble in Winterspring!~56~52~11754~9298~~b5082 n5082
6604~Enraged Wildkin~59~53~11755~10301~~A b4861 n4861
6605~A Strange One~54~49~11755~9996~~H b4505 n4505
6606~A Little Luck~60~55~11755~10307~~n969
8471~Winterfall Ritual Totem~56~50~~11558~~i20742 w13446,13444 y
8672~Stonespire the Elder~60~1~15574~=~~e w21100
8726~Brightspear the Elder~60~1~15606~=~~e w21100
8798~A Yeti of Your Own~60~55~10305~=~~s202:1 p5163
]],
[1453] = [[
171~A Warden of the Alliance~60~10~14305~14450~i18598~A p558+4822 w23007,23015,23002,23022
212~A Meal Served Cold~40~35~1141~=~i2476~A
332~Wine Shop Advert~2~1~1432~1431~i2722~A w2723
333~Harlan Needs a Resupply~2~1~1427~1428~i2724~A
334~Package for Thurman~2~1~1428~1429~i2760~A
335~A Noble Brew~30~25~1435~=~i2779,i2784~A
336~A Noble Brew~30~25~1435~1439~i2788~A p335
343~Speaking of Fortitude~24~20~1444~1440~~A
344~Brother Paxton~24~20~1440~951~~A p343
345~Ink Supplies~24~20~951~341~~A p344
346~Return to Kristoff~24~20~951~1444~i2795~A p347 w6095
347~Rethban Ore~24~20~341~951~i2798:5~A p345
350~Look to an Old Friend~31~16~332~482~~A p393
353~Stormpike's Delivery~15~9~1416~1343~i2806~A
373~The Unsent Letter~22~16~~1646~i2874~A i2874
389~Bazil Thredd~22~16~1646~1719~~A p373
392~The Curious Visitor~29~16~1719~1646~i8687~A p391
393~Shadow of the Past~29~16~1646~332~i8687~A p392
394~The Head of the Beast~31~16~482~332~~A p434
395~Brotherhood's End~31~16~332~1646~~A p394
396~An Audience with the King~31~16~1646~1749~i2956~A p395 w2933
397~You Have Served Us Well~30~25~1435~1733~~A m65 c256 p336 w3556
399~Humble Beginnings~15~10~1646~=~i2998~A
434~The Attack!~31~16~7766~482~k1754,k1755,e~A p2746
538~Southshore~38~20~1440~2277~~A p337
540~Preserving Knowledge~38~20~2277~=~i3658:5,i3659~A g p538
542~Return to Milton~38~20~2277~1440~i3660~A p540
543~The Perenolde Tiara~40~30~2285~=~i3684~A g
690~Malin's Request~32~30~2708~2789~~A b691
1015~The New Frontier~55~54~2198~3516~~A x1019,1047
1097~Elmore's Task~15~9~514~1416~~A b353 n353
1241~The Missing Diplomat~28~28~4960~4959~i5948~A p1274
1242~The Missing Diplomat~28~28~4959~482~i5946~A p1241
1243~The Missing Diplomat~28~28~482~840~i5960~A p1242
1244~The Missing Diplomat~30~28~840~=~i5947~A p1243
1245~The Missing Diplomat~30~28~840~482~i5947~A p1244
1246~The Missing Diplomat~31~28~482~4961~~A p1245
1247~The Missing Diplomat~31~28~4961~482~~A p1447
1248~The Missing Diplomat~33~28~482~4963~~A p1247
1249~The Missing Diplomat~33~28~4963~=~e~A p1248
1250~The Missing Diplomat~33~28~4962~4963~~A p1249
1264~The Missing Diplomat~33~28~4963~4964~~A p1250
1265~The Missing Diplomat~35~28~4964~4967~e~A p1264
1266~The Missing Diplomat~36~28~4967~4966~~A p1265
1267~The Missing Diplomat~38~28~4967~4968~~A p1324 w6757
1274~The Missing Diplomat~28~28~4982~4960~~A
1301~James Hyal~35~30~5081~5082~~A b1302 n1302
1324~The Missing Diplomat~38~28~4966~4967~e~A p1266
1363~Mazen's Behest~41~37~338~5386~~A n1364
1364~Mazen's Behest~41~37~5386~5385~i6065~A w10747,10748
1447~The Missing Diplomat~31~28~4961~=~e~A p1246
1448~In Search of The Temple~43~38~5384~=~e~A g
1449~To The Hinterlands~43~38~5384~5635~~A p1448
1468~Children's Week~60~10~14450~14305~~A e
1477~Vital Supplies~45~40~5694~5464~~A b1395 n1395
1639~Bartleby the Drunk~10~10~6089~6090~~A c1 p1638
1640~Beat Bartleby~10~10~6090~=~e~A c1 p1639
1642~The Tome of Divinity~12~12~~6171~~A m1 c2 i6775
1643~The Tome of Divinity~12~12~6171~6174~~A m1 c2 p1642
1644~The Tome of Divinity~13~12~6174~=~i2589:10~A m1 c2 p1643
1649~The Tome of Valor~20~20~~6171~~A m5 c2 i6776
1650~The Tome of Valor~23~20~6171~6182~~A m5 c2 p1649
1653~The Test of Righteousness~21~20~6171~6181~~A m5 c2 d p1652
1661~The Tome of Nobility~40~40~6171~=~~A m5 c2
1665~Bartleby's Mug~10~10~6090~6089~i6781~A c1 p1640
1666~Marshal Haggard~10~10~6089~294~~A c1 p1665
1688~Surena Caledon~10~10~6122~=~i6810~A c256
1689~The Binding~10~10~6122~=~k5676~A c256 p1688
1698~Yorus Barleybrew~20~20~5479,7315~6166~~A c1 b1699 n1699
1700~Grimand Elmore~28~20~5413~1416~i6926~A m1 c1 b1705 p1701 n1705
1701~Fire Hardened Mail~28~20~5413~=~i6838:50,i6839:12,i6840,i6841~A c1 g p1702
1703~Mathiel~28~20~5413~6142~i6926~A m8 c1 b1710 p1701 n1710
1704~Klockmort Spannerspan~28~20~5413~6169~i6926~A m68 c1 b1708 p1701 n1708
1705~Burning Blood~28~20~1416~=~i6844:20,i6845~A c1
1706~Grimand's Armor~30~20~1416~=~~A c1 p1705 w6971
1716~Devourer of Souls~20~20~6122~6244~~A c256
1739~The Binding~20~20~6122~=~k5677~A c256 p1738 w22243
1780~The Tome of Divinity~13~12~6174~6171~~A m1 c2 p1644
1781~The Tome of Divinity~13~12~6171~6173~~A m1 c2 p1780
1782~Furen's Armor~28~20~5413~=~~A c1 p1701 w6972
1786~The Tome of Divinity~13~12~6173~6172~k6172~A m1 c2 p1781
1788~The Tome of Divinity~13~12~6173~6171~~A m1 c2 p1787
1798~Seeking Strahad~30~30~6122~6251~~A c256 b1758 n1758
1861~Mirror Lake~10~10~5497~=~i7206~A m65 c128 p1860 w7508,9513
1920~Investigate the Blue Recluse~16~15~5497~=~i7292:3,i7247,i7308~A m65 c128
1921~Gathering Materials~15~15~5497~1309~i2589:10,i7249:6~A m65 c128 p1920
1938~Ur's Treatise on Shadow Magic~28~26~5694~=~i7266~A m65 c128
1939~High Sorcerer Andromath~26~26~5497~5694~~A m65 c128 b1938 n1938
1940~Pristine Spider Silk~26~26~5694~1309~i7267:8~A m65 c128 p1938
1941~Manaweave Robe~15~15~1309~=~~A m65 c128 p1921 w7509
1942~Astral Knot Garment~26~26~1309~=~~A m65 c128 p1940 w7511,9516
1947~Journey to the Marsh~38~30~5497,5885~6546~~c128
2206~Snatch and Grab~10~10~332~=~i7675~A c8 w7298
2281~Redridge Rendezvous~16~16~6946~6966~~A c8
2360~Mathias and the Defias~20~20~332~7024~~A c8
2607~The Touch of Zanzil~20~20~332~7207~~A c8 p2359
2608~The Touch of Zanzil~20~20~7207~=~e~A c8 p2607
2609~The Touch of Zanzil~20~20~7207~=~i3421,i3372,i4371,i8431~A c8 p2608 w8432
2745~Infiltrating the Castle~31~16~482~7766~~A p350
2746~Items of Some Consequence~31~16~7766~=~i4306:3,i8683:2~A p2745
2758~The Origins of Smithing~40~40~7798~=~i6040:6~A s164:210 w9367
2759~In Search of Galvan~40~40~7798~7794~i8663~A s164:210 p2758
3000~Tome of Divinity~12~12~928~6179~~A m4 c2 x2997,2999
3630~Gnome Engineering~47~30~5518~7944~i10789~A s202:200 x3526,3629,3632,3633,3634,3635,3637,4181
3765~The Corruption Abroad~24~18~4984~8997~~A b1275 n1275
3787~Jonespyre's Request~50~47~5566~7879~~A b3791 x3788 p3785 n3791
3789~Assisting Arch Druid Staghelm~50~47~6740~3516~~A b3764 x3763,3790 n3764
4181~Goblin Engineering~47~30~5518~8126~i10789~A s202:200 x3526,3629,3630,3632,3633,3634,3635,3637
4485~The Tome of Nobility~40~40~5491~6171~~A m5 c2 x4486
4488~Summon Felsteed~40~40~461~6251~~A c256 x3631,4487,4489 n4490
4738~In Search of Menara Voidrender~31~31~461~6266~~A c256 b1796 x4736,4737,4739 n1796
4766~Mayara Brightwing~60~57~2285~9565~~A j b4764 n4764
4968~Knowledge of the Orb of Orahil~35~35~461~6266~~H c256 b1799 x4965,4967,4969 n1799
5048~Good Natured Emma~52~50~10782~3520~i12724~A p5022
5066~A Call to Arms: The Plaguelands!~50~50~2198~10838~~A b5092 x5090,5091 n5092
5631~Returning Home~10~10~5489~11401~~A m8 c16 x5628,5629,5630,5632,5633
5632~Returning Home~10~10~11397~11401~~A m8 c16 x5628,5629,5630,5631,5633
5638~Desperate Prayer~10~10~11397~376~~A m5 c16 x5634,5635,5636,5637,5639
5641~Chastise~20~20~376~11406~~A m4 c16 x5645,5647 y
5673~Elune's Grace~20~20~376~11401~~A m8 c16 x5672,5674,5675
5676~Arcane Feedback~20~20~5489~376~~A m1 c16 x5677
6076~The Hunter's Path~10~10~5515~1231~~A m4 c4 x6074,6075 n6064
6182~The First and the Last~60~56~1748~332~~A g
6183~Honor the Dead~60~56~332~=~~A g p6182
6186~The Blightcaller Cometh~60~56~12425~1748~~A g p6185
6402~Stormwind Rendezvous~60~50~9560~12580~t=Speak with Squire Rowe~A j p4322 y
6403~The Great Masquerade~60~50~12580~1748~e~A j p6402
6501~The Dragon's Eye~60~50~1748~10929~i16662~A j p6403
6722~The Hunter's Path~10~10~5515~3601~~A m8 c4 x6071,6072,6073,6721 n6063
7495~Victory for the Alliance~60~50~~1748~i18423~A i18423
7496~Celebrating Good Times~60~60~1748~14394~~A p7495 w18406,18403,18404
7497~The Journey Has Just Begun~60~60~14394~=~~A s165:300 p7496
7562~Mor'zul Bloodbringer~58~60~5520,5815,6382~14436~~c256
7637~Emphasis on Sacrifice~60~60~928~11406~~A m5 c2 p7638
7638~Lord Grayson Shadowbreaker~60~60~6171~928~~A m5 c2
7640~Exorcising Terrordale~60~60~928~=~k14564:25~A m5 c2 p7639 y
7641~The Work of Grimand Elmore~60~60~928~1416~~A m5 c2 p7640
7642~Collection of Goods~60~60~1416~=~i13180:5,i8836:10,i14047:40,i12360:6~A m5 c2 d p7641
7643~Ancient Equine Spirit~60~60~928~14566~i18775~A m5 c2 d p7642 y
7644~Blessed Arcanite Barding~60~60~14566~928~i18792~A m5 c2 p7643
7646~The Divination Scryer~60~60~928~=~i12800,i18335~A m5 c2 p7644
7647~Judgment and Redemption~60~60~928~14568~i18799,i18792,i18746~A m5 c2 d p7646 y
7648~Grimand's Finest Work~60~60~1416~928~i18753~A m5 c2 p7642
7781~The Lord of Blackrock~60~60~~1748~i19003~A i19003
7782~The Lord of Blackrock~60~60~1748~14721~~A p7781 w19383,19366,19384
7791~A Donation of Wool~60~12~14722~=~i2592:60~A
7793~A Donation of Silk~60~26~14722~=~i4306:60~A
7794~A Donation of Mageweave~60~40~14722~=~i4338:60~A
7795~A Donation of Runecloth~60~50~14722~=~i14047:60~A p7791+7793+7794
8254~Cenarion Aid~52~50~376,3045,3046~8405~~c16
8311~Hallow's End Treats for Jesper!~60~10~15310~=~i20492,i20494,i20490,i20496~A e w20557
8415~Chillwind Point~52~50~928~10838~~A m5 c2 b8414 n8414
8419~An Imp's Request~52~50~461,988,3324~14470~i14256~c256 x8420
8646~Hammershout the Elder~60~1~15562~=~~e w21100
8796~The Alliance Needs Your Help!~60~1~15708~15701~~A e
8897~Dearest Colara,~60~1~16005~16002~i21921~A x8898,8899 e
8903~Dangerous Love~60~1~16105~=~i22143~A e p8897,8898,8899
9024~Aristan's Hunch~60~1~16105~279~i21833,i21829~A e p8903
9025~Morgan's Discovery~60~1~279~16105~~A e p9024 w21812,22218
9026~Tracing the Source~60~1~16105~6740~~A e p9025
9027~Tracing the Source~60~1~6740~16106~~A e p9026
9028~The Source Revealed~60~1~16106~16107~~A x8984 e p9027
9260~Investigate the Scourge of Stormwind~6~1~16478~=~i22892:3,e~A e
9292~Cracked Necrotic Crystal~60~60~16431~16478~i22949~A e w23123,23122
]],
[1454] = [[
81~Ripple Delivery~48~42~7801~6986~i8685~H p77
172~Children's Week~60~10~14451~14444~~H e
235~The Ashenvale Hunt~20~20~10880~12696~~H b6383 x742,6382
649~Ripple Recovery~48~42~6986~6987~~H
650~Ripple Recovery~48~42~6987~7801~~H p649
936~Assisting Arch Druid Runetotem~50~47~6929~5769~~H b3761 x3762,3784 n3761
1018~The New Frontier~55~54~10880~5769~~H x1000,1004 n1123
1146~The Swarm Grows~33~29~4485~4483~i5850~H p1145
1431~Alliance Relations~30~30~5639~5640~~H
1432~Alliance Relations~30~30~5640~5641~~H p1431
1433~Alliance Relations~33~30~5641~4498~~H p1432
1434~Befouled by Satyr~33~25~5641~=~k4670:7,k4672:7,k4673:7,k4675:7~H
1435~The Burning of Spirits~33~25~4498~=~i6435:15,i6436~H p1433 y
1436~Alliance Relations~33~30~5641~5640~~H p1435 w6744,6745
1501~Creature of the Void~11~10~5875~=~i6535~H c256
1504~The Binding~11~10~5875~=~k5676~H c256 p1501
1507~Devourer of Souls~20~20~5875~5909~~H c256 x1472
1508~Blind Cazul~20~20~5909~5910~~H c256 p1507
1509~News of Dogran~20~20~5910~3464~~H c256 p1508
1513~The Binding~20~20~5875~=~k5677~H c256 p1512 w22243
1522~Call of Fire~10~10~5892~5907~~H c64 b1524 x1523,2983,2984 n1524
1528~Call of Water~20~20~5892~5901~~H c64 b1530 x1529,2985,2986 n1530
1531~Call of Air~30~30~5892~5905~~H c64 x1532 w5178
1823~Speak with Ruga~20~20~3354~6394~~H c1 b1824 n1824
1858~The Shattered Hand~13~10~6446~=~i7295~H m130 c8 p1963 w7298
1883~Speak with Un'thuwa~10~10~7311~5880~~H m144 c128 b1884 x1881 n1884
1944~Waters of Xavian~26~26~5885~=~i7268~H m144 c128
1945~Laughing Sisters~26~26~5885~3484~i7270:12~H m144 c128 p1944
1959~Report to Anastasia~15~15~7311~4568~~H m144 c128 b1960 n1960
1963~The Shattered Hand~13~10~6446~=~i7209~H m130 c8 p1859
2379~Zando'zan~16~16~3401~3402~~H c8 p2378,2380
2382~Wrenix of Ratchet~16~16~3402~7161~~H c8 p2379
2458~Deep Cover~20~20~3401~7233~~H c8 p2460 w8066
2460~The Shattered Salute~20~20~3401~=~e~H c8
2479~Hinott's Assistance~26~20~3401~2391~i8087~H c8 p2478
2751~Barbaric Battlements~32~32~7790~=~i2868:2,i7957:2,i5635:2~H s164:140 w7979
2752~On Iron Pauldrons~32~32~7790~=~i7958:4,i7956:4~H s164:1 p2751 w7978
2753~Trampled Under Foot~36~32~7790~=~i3836:4,i3835:4,i3842:2~H s164:1 p2752 w7981
2754~Horns of Frenzy~36~32~7790~=~i3851:2,i3482:2,i3483:2~H s164:1 p2753 w7980
2755~Joys of Omosh~36~32~7790~=~e~H s164:1 p2754 w7982
2756~The Old Ways~40~40~7792~=~i7963:4,i7922:4~H s164:210
2757~Booty Bay or Bust!~40~40~7793~7794~i8663~H s164:210 p2756
2950~Nogg's Ring Redo~35~28~3412~=~i2842,i1206~H p2949 w9588 y
2981~A Threat in Feralas~43~38~4485~7777~~H b2975 n2975
2996~Seeking Strahad~30~30~5875~6251~~H c256 b1801 x3001
3504~Betrayed~53~44~4485~8576~i10643~H
3505~Betrayed~53~44~8576~o151286~k6199:6,k6198:6,e~H p3504 y
3506~Betrayed~56~44~o151286~8576~i10597~H p3505
3507~Betrayed~56~44~8576~4485~i10597~H p3506 w10709,11120
3631~Summon Felsteed~40~40~3326~6251~~H c256 x4487,4488,4489 n4490
4002~The Eastern Kingdoms~54~48~4949~=~~H d p4001 y
4003~The Royal Rescue~59~48~4949~8929~k9019~H d p4002
4300~Bone-Bladed Weapons~52~48~8659~=~i11477:8~H w11862,11863,11864
4494~March of the Silithid~53~50~7010~5594~~H p32,7732
4511~Calm Before the Storm~54~50~7010~3309~i11843~H p4509 w11870,11871,11872
4737~In Search of Menara Voidrender~31~31~3326~6266~~A c256 b1796 x4736,4738,4739 n1796
4941~Eitrigg's Wisdom~60~55~9077~4949~e~H p4903
4967~Knowledge of the Orb of Orahil~35~35~3326~6266~~A c256 b1799 x4965,4968,4969 n1799
4974~For The Horde!~60~55~4949~=~i12630~H j p4941 w13966,13968,13965
5301~The Art of the Armorsmith~40~40~11177~=~i7937:4,i7936:2,i7935~H s164:200 x5302
5302~The Way of the Weaponsmith~40~40~11178~=~i3853:4,i3855:4,i7941:2,i7945:2~H s164:200 x5301
5502~A Warden of the Horde~60~10~14444~14451~i18597~H p915+925 w23007,23015,23002,23022
5644~Dark Sacrifice~20~20~5994~4606~~H m16 c16 x5646,5679 y
5652~Hex of Weakness~10~10~6018~=~~H m128 c16 x5654,5655,5656,5657
5662~Touch of Weakness~10~10~6018~4606~~H m16 c16 x5658,5660,5661,5663
5680~Shadowguard~20~20~5994~6018~~H m128 c16 x5642,5643
5726~Hidden Enemies~12~9~4949~=~i14544~H
5727~Hidden Enemies~12~9~4949~=~e~H p5726
5729~Hidden Enemies~15~9~4949~3216~~H p5728
5730~Hidden Enemies~16~9~3216~4949~~H p5729 w15443,15445,15424,15444
6069~The Hunter's Path~10~10~3407~3171~~H m130 c4 x6068,6070 n6062
6070~The Hunter's Path~10~10~3407~3171~~H m130 c4 x6068,6069 n6062
6566~What the Wind Carries~60~55~4949~=~e~H p4974
6567~The Champion of the Horde~60~55~4949~10182~~H p6566
6608~You Too Good.~45~35~3332~12919~~H s356:225
6611~To Gadgetzan You Go!~45~35~3399~8125~~H s185:225 b6610 n6610
6623~Horde Trauma~45~35~3373~12920~~H s129:225 b6622 n6622
6961~Great-father Winter is Here!~60~10~13418~13445~~H e
6962~Treats for Great-father Winter~60~10~13445~=~i17197:5,i1179~H e w17727
6963~Stolen Winter Veil Treats~60~30~13418~13636~~H e
6964~The Reason for the Season~60~10~9550~13417~~H e
6984~A Smokywood Pastures' Thank You!~60~30~13418~13445~~H e p6983 w17726 y
7061~The Feast of Winter Veil~60~10~13417~3057~i17735~H e p6964
7490~Victory for the Horde~60~60~~4949~i18422~H i18422
7491~For All To See~60~60~4949~14392~~H p7490 w18406,18403,18404
7493~The Journey Has Just Begun~60~60~14392~=~~H s165:300 p7491
7667~Material Assistance~60~58~13417~=~i12800,i18335~H c64
7783~The Lord of Blackrock~60~60~~4949~i19002~H i19002
7784~The Lord of Blackrock~60~60~4949~14720~~H p7783 w19383,19366,19384
7824~A Donation of Runecloth~60~50~14726~=~i14047:60~H p7826+7827+7831
7826~A Donation of Wool~60~12~14726~=~i2592:60~H
7827~A Donation of Silk~60~26~14726~=~i4306:60~H
7831~A Donation of Mageweave~60~40~14726~=~i4338:60~H
7833~A Donation of Wool~60~12~14727~=~i2592:60~H
7834~A Donation of Silk~60~26~14727~=~i4306:60~H
7835~A Donation of Mageweave~60~40~14727~=~i4338:60~H
7836~A Donation of Runecloth~60~50~14727~=~i14047:60~H p7833+7834+7835
7926~The Darkmoon Faire~60~6~14843~14828~i19338~H w19182
8233~A Simple Request~52~50~3328,4215,4583~6768~~c8
8258~The Darkreaver Menace~60~60~13417~=~i18880~H c64 d p7667 w20134
8276~Taking Back Silithus~55~54~15188~15191~~H b8280 x8275,8280 n8280
8312~Hallow's End Treats for Spoops!~60~10~15309~=~i20493,i20495,i20491,i20497~H e w20557
8367~For Great Honor~60~51~15350~=~i20558:3,i20559:3,i20560:3,i274895:3~H v y
8532~The Horde Needs Copper Bars!~60~54~15459~=~i2840:20~H e u w21438,21509
8542~The Horde Needs Tin Bars!~60~54~15460~=~i3576:20~H e u w21438,21510
8545~The Horde Needs Mithril Bars!~60~52~15469~=~i3860:20~e u w21438,21512
8549~The Horde Needs Peacebloom!~60~54~15477~=~i2447:20~H e u w21438,21509
8580~The Horde Needs Firebloom!~60~57~15508~=~i4625:20~H e u w21438,21511
8582~The Horde Needs Purple Lotus!~60~50~15512~=~i8831:20~e u w21438,21512
8588~The Horde Needs Heavy Leather!~60~53~15515~=~i4234:10~e u w21438,21511
8590~The Horde Needs Thick Leather!~60~54~15522~=~i4304:10~e u w21438,21512
8600~The Horde Needs Rugged Leather!~60~55~15525~=~i8170:10~e u w21438,21513
8604~The Horde Needs Wool Bandages!~60~55~15528~=~i3530:20~H e u w21438,21510
8607~The Horde Needs Mageweave Bandages!~60~57~15529~=~i8544:20~e u w21438,21512
8609~The Horde Needs Runecloth Bandages!~60~59~15532~=~i14529:20~e u w21438,21513
8611~The Horde Needs Lean Wolf Steaks!~60~49~15533~=~i12209:20~H e u w21438,21510
8613~The Horde Needs Spotted Yellowtail!~60~52~15534~=~i6887:20~e u w21438,21512
8615~The Horde Needs Baked Salmon!~60~20~15535~=~i13935:20~H e u w21438,21513
8677~Darkhorn the Elder~60~1~15579~=~~e w21100
8744~A Carefully Wrapped Present~1~1~o180743~=~~e w21191
8746~Metzen the Reindeer~60~40~13418~=~k15664=Find Metzen the Reindeer and rescue him,i21211~H e w21213
8767~A Gently Shaken Gift~1~1~o180746~=~~c13 e w21270
8768~A Gaily Wrapped Present~20~20~o180747~=~~e w21310
8769~A Ticking Present~40~40~o180748~=~~e w21327
8788~A Gently Shaken Gift~1~1~o180746~=~~c1490 e w21271
8794~The Horde Needs Your Help!~60~10~15704~15700~~H x8792,8793 e
8799~The Hero of the Day~60~40~13418~o180715~i8150~H s185:300 e p8746 w21213
8803~A Festive Gift~10~10~o180793~=~~e w21363
8900~Dearest Elenia,~60~1~16007~16004~i21926~H x8901,8902 e
8913~An Earnest Proposition~60~58~16012~=~i22381:15,i16714~H c1024 d w22108
8914~An Earnest Proposition~60~58~16012~=~i22381:15,i16681~H c4 d w22011
8915~An Earnest Proposition~60~58~16012~=~i22381:15,i16683~H c128 d w22063
8916~An Earnest Proposition~60~58~16012~=~i22381:15,i16697~H c16 d w22079
8917~An Earnest Proposition~60~58~16012~=~i22381:15,i16710~H c8 d w22004
8918~An Earnest Proposition~60~58~16012~=~i22381:15,i16671~H c64 d w22095
8919~An Earnest Proposition~60~58~16012~=~i22381:15,i16703~H c256 d w22071
8920~An Earnest Proposition~60~58~16012~=~i22381:15,i16735~H c1 d w21996
8927~Just Compensation~60~58~16012~=~i16716,i16717~H c1024 d p8978 w22106,22110
8938~Just Compensation~60~58~16012~=~i16680,i16676~H c4 d p8978 w22010,22015
8939~Just Compensation~60~58~16012~=~i16685,i16684~H c128 d p8978 w22062,22066
8940~Just Compensation~60~58~16012~=~i16696,i16692~H c16 d p8978 w22078,22081
8941~Just Compensation~60~58~16012~=~i16713,i16712~H c8 d p8978 w22006,22002
8942~Just Compensation~60~58~16012~=~i16673,i16672~H c64 d p8978 w22098,22099
8943~Just Compensation~60~58~16012~=~i16702,i16705~H c256 d p8978 w22070,22077
8944~Just Compensation~60~58~16012~=~i16736,i16737~H c1 d p8978 w21994,21998
8957~Anthion's Parting Words~60~58~16016~16012~i16670,i16668,i16669~H c64 d p9015 w22096,22100,22101
8978~Return to Mokvar~60~58~16014~16012~i22115~H p8928
8998~Back to the Beginning~60~58~16033~16012~~H p8996
9007~Saving the Best for Last~60~58~16012~=~i16720,i16706~H c1024 d p8998 w22109,22113
9008~Saving the Best for Last~60~58~16012~=~i16677,i16674~H c4 d p8998 w22013,22060
9009~Saving the Best for Last~60~58~16012~=~i16693,i16690~H c16 d p8998 w22080,22083
9010~Saving the Best for Last~60~58~16012~=~i16707,i16721~H c8 d p8998 w22005,22009
9011~Saving the Best for Last~60~58~16012~=~i16667,i16666~H c64 d p8998 w22097,22102
9012~Saving the Best for Last~60~58~16012~=~i16698,i16700~H c256 d p8998 w22074,22075
9013~Saving the Best for Last~60~58~16012~=~i16731,i16730~H c1 d p8998 w21999,21997
9014~Saving the Best for Last~60~58~16012~=~i16686,i16688~H c128 d p8998 w22065,22069
9016~Anthion's Parting Words~60~58~16016~16012~i16715,i16719,i16718~H c1024 d p9015 w22107,22111,22112
9017~Anthion's Parting Words~60~58~16016~16012~i16675,i16678,i16679~H c4 d p9015 w22061,22017,22016
9018~Anthion's Parting Words~60~58~16016~16012~i16682,i16687,i16689~H c128 d p9015 w22064,22067,22068
9019~Anthion's Parting Words~60~58~16016~16012~i16691,i16694,i16695~H c16 d p9015 w22084,22085,22082
9020~Anthion's Parting Words~60~58~16016~16012~i16711,i16709,i16708~H c8 d p9015 w22003,22007,22008
9021~Anthion's Parting Words~60~58~16016~16012~i16704,i16699,i16701~H c256 d p9015 w22076,22072,22073
9022~Anthion's Parting Words~60~58~16016~16012~i16734,i16732,i16733~H c1 d p9015 w21995,22000,22001
9032~Bodley's Unfortunate Fate~60~58~16012~16033~~H p8957,9016,9017,9018,9019,9020,9021,9022
9263~Investigate the Scourge of Orgrimmar~10~1~16493~=~i22892:3,e~e
9330~Stealing Stormwind's Flame~60~50~~16818~i23182~H e i23182 w23247,23435,23327,23326,23211
9331~Stealing Ironforge's Flame~60~50~~16818~i23183~H e i23183 w23247,23435,23327,23326,23211
9332~Stealing Darnassus's Flame~60~50~~16818~i23184~H e i23184 w23247,23435,23327,23326,23211
9339~A Thief's Reward~60~50~16818~=~~H e p9330+9331+9332 w23323
9368~The Festival of Fire~60~1~16818~=~o181336,o181337,o181335~H e w23247,23246
]],
[1455] = [[
637~Sully Balloo's Letter~30~25~~2695~i4432~A i4433
683~Sara Balloo's Plea~30~25~2695~2784~i4514~A p637
686~A King's Tribute~30~25~2784~2790~~A p683
689~A King's Tribute~31~25~2790~=~i4521:5~A p686
700~A King's Tribute~31~25~2790~2784~~A p689 w4535
707~Ironband Wants You!~37~30~1356~1344~~A
1019~The New Frontier~55~54~10877~3516~~A x1015,1047 n6761
1453~Reclaimers' Business in Desolace~33~30~5637~5638~~A
1578~Supplying the Front~12~1~6031~6030~i2845:6,i2851:6~A s164:30 w3609
1618~Gearing Redridge~16~1~6031~415~i2857:4,i6214:4~A s164:70 w6735
1646~The Tome of Divinity~12~12~~6179~~A m4 c2 i6916
1647~The Tome of Divinity~12~12~6179~6175~~A m4 c2 p1646
1648~The Tome of Divinity~13~12~6175~=~i2589:10~A m4 c2 p1647
1678~Vejrek~11~10~6114~=~i6799~A c1 p1679
1680~Tormus Deepforge~11~10~6114~6031~~A c1 p1678
1681~Ironband's Compound~11~10~6031~=~i6800~A c1 p1680
1682~Grey Iron Weapons~10~10~6031~=~~A c1 p1681 w6978,6982,6981,6984
1708~Iron Coral~29~20~6169~=~i6848:20~A c1
1709~Klockmort's Creation~30~20~6169~=~~A c1 p1708 w6974
1715~The Slaughtered Lamb~10~10~6120~6122~~A c256 b1688 x1685
1717~Gakin's Summons~20~20~6120~6122~~A c256 b1716 n1716
1778~The Tome of Divinity~13~12~6175~6179~~A m4 c2 p1648
1779~The Tome of Divinity~13~12~6179~6178~~A m4 c2 p1778
1783~The Tome of Divinity~13~12~6178~6177~k6177~A m4 c2 p1779
1785~The Tome of Divinity~13~12~6178~6179~~A m4 c2 p1784
1802~Tome of the Cabal~30~30~6294~=~i6931,i6997~A c256 p1758
1804~Tome of the Cabal~30~30~6294~6251~i6930:3~A c256 p1802 y
1880~Mage-tastic Gizmonitor~10~10~5144~=~i7226~A m65 c128 p1879 w7507,9514
2039~Find Bingles~15~12~6569~6577~~A b2038 n2038
2041~Speak with Shoni~15~15~6569~6579~~A b2040 n2040
2238~Simple Subterfugin'~10~10~5165~6886~~A c8
2298~Kingly Shakedown~16~16~5165~6946~~A c8 b2281
2439~The Platinum Discs~47~40~5387~7292~i8070~A p2279 w9587,3928,6149
2946~Seeing What Happens~50~45~2916~o142343~i6064~A g p2963
2948~Gnome Improvement~35~28~6826~=~i2842,i1206~A p2947 w9538 y
2963~Portents of Uldum~50~45~5387~2916~~A p2439
2964~A Future Task~50~45~2916~5387~~A p2977
2977~Return to Ironforge~50~45~o142343~2916~i6064~A g p2954
2999~Tome of Divinity~12~12~5149~6179~~A m4 c2 x2997,3000
3201~At Last!~48~40~8256~3836~i10022~A g p3182 w5396
3371~Dwarven Justice~55~40~8256~8417~~A p3368
3448~Passing the Burden~52~45~2916~8507~~A
3449~Arcane Runes~52~45~8507~8392~i10563,i10564,i10565,i10566~A p3448
3450~An Easy Pickup~52~45~8507~8517~~A u p3448
3451~Signal for Pickup~52~45~8517~=~~A p3450 w10444
3461~Return to Tymor~52~45~8392~8507~i10445~A p3449 w10707,10708
3629~Goblin Engineering~47~30~5174~8126~i10789~A r s202:200 x3526,3630,3632,3633,3634,3635,3637,4181
3632~Gnome Engineering~47~30~5174~7944~i10789~A s202:200 x3526,3629,3630,3633,3634,3635,3637,4181
3640~The Pledge of Secrecy~47~30~7944~=~i11283~A s202:200 x3638,3642 p3630,3632,3634
3641~Show Your Work~47~30~7944~=~i10559:6,i4407,i4392:2~A s202:200 p3640 w10790
3681~Tome of Divinity~12~12~5149~6171~~A m1 c2 x2998
3701~The Smoldering Ruins of Thaurissan~54~50~8879~=~o153556:12=Information Recovered~A p3702 w12102
3702~The Smoldering Ruins of Thaurissan~54~50~8879~=~e~A
3790~Assisting Arch Druid Staghelm~50~47~5111~3516~~A b3764 x3763,3789 n3764
4341~Kharan Mighthammer~59~50~2784~9021~~A d p3701
4362~The Fate of the Kingdom~59~50~2784~8929~k9019~A d p4361
4486~The Tome of Nobility~40~40~5149~6171~~A m5 c2 x4485
4487~Summon Felsteed~40~40~5172~6251~~A c256 x3631,4488,4489 n4490
4512~A Little Slime Goes a Long Way~52~48~9616~=~i11947:6,i11949:6~A
4513~A Little Slime Goes a Long Way~54~48~9616~=~i11954:10~A p4512 w12050,12051
4736~In Search of Menara Voidrender~31~31~5172~6266~~H c256 b1796 x4737,4738,4739 n1796
4965~Knowledge of the Orb of Orahil~35~35~5172~6266~~A c256 b1799 x4967,4968,4969 n1799
5090~A Call to Arms: The Plaguelands!~50~50~10877~10838~~A b5092 x5066,5091 n5092
5283~The Art of the Armorsmith~40~40~5164~=~i7937:4,i7936:2,i7935~A s164:200 x5284
5284~The Way of the Weaponsmith~40~40~11146~=~i3853:4,i3855:4,i7941:2,i7945:2~A s164:200 x5283
5633~Returning Home~10~10~5142~11401~~A m8 c16 x5628,5629,5630,5631,5632
5639~Desperate Prayer~10~10~11406~376~~A m5 c16 x5634,5635,5636,5637,5638
5645~Chastise~20~20~5143~11406~~A m4 c16 x5641,5647 y
5675~Elune's Grace~20~20~11406~11401~~A m8 c16 x5672,5673,5674
5677~Arcane Feedback~20~20~11406~376~~A m1 c16 x5676
6075~The Hunter's Path~10~10~5117~1231~~A m4 c4 x6074,6076 n6064
6609~I Got Nothin' Left!~45~35~5161~12919~~A s356:225 b6607
6612~I Know A Guy...~45~35~5159~8125~~A s185:225 b6610 n6610
6625~Alliance Trauma~45~35~5150~12939~~A s129:225 b6624 n6624
6721~The Hunter's Path~10~10~5117~3601~~A m8 c4 x6071,6072,6073,6722 n6063
7021~Great-father Winter is Here!~60~10~13431~13444~~H x7024 e
7025~Treats for Greatfather Winter~60~10~13444~=~i17197:5,i1179~A e w17727
7042~Stolen Winter Veil Treats~60~30~13433~13602,13636~~A e
7045~A Smokywood Pastures' Thank You!~60~30~13433~13444~~A e p7043 w17726 y
7062~The Reason for the Season~60~10~1365~2916~~A e
7063~The Feast of Winter Veil~60~10~2916~2784~i17735~A e p7062
7639~To Show Due Judgment~60~60~11406~928~i18819~A m5 c2 p7637
7802~A Donation of Wool~60~12~14723~=~i2592:60~A
7803~A Donation of Silk~60~26~14723~=~i4306:60~A
7804~A Donation of Mageweave~60~40~14723~=~i4338:60~A
7805~A Donation of Runecloth~60~50~14723~=~i14047:60~A p7802+7803+7804
7807~A Donation of Wool~60~12~14724~=~i2592:60~A
7808~A Donation of Silk~60~26~14724~=~i4306:60~A
7809~A Donation of Mageweave~60~40~14724~=~i4338:60~A
7811~A Donation of Runecloth~60~50~14724~=~i14047:60~A p7807+7808+7809
7905~The Darkmoon Faire~60~6~14842~14828~i19338~A w19182
8275~Taking Back Silithus~55~54~15187~15191~~A b8280 x8276,8280 n8280
8371~Concerted Efforts~60~51~15351~=~i20560:3,i20559:3,i20558:3,i274895:3~A v y
8492~The Alliance Needs Copper Bars!~60~50~15383~=~i2840:20~A e u w21436,21509
8494~The Alliance Needs Iron Bars!~60~40~15431~=~i3575:20~A e u w21436,21511
8499~The Alliance Needs Thorium Bars!~60~48~15432~=~i12359:20~A e u w21436,21513
8503~The Alliance Needs Stranglekelp!~60~37~15434~=~i3820:20~A e u w21436,21510
8505~The Alliance Needs Purple Lotus!~60~37~15437~=~i8831:20~A e u w21436,21512
8509~The Alliance Needs Arthas' Tears!~60~34~15445~=~i8836:20~A e u w21436,21513
8511~The Alliance Needs Light Leather!~60~50~15446~=~i2318:10~A e u w21436,21509
8513~The Alliance Needs Medium Leather!~60~52~15448~=~i2319:10~A e u w21436,21510
8515~The Alliance Needs Thick Leather!~60~44~15450~=~i4304:10~A e u w21436,21512
8517~The Alliance Needs Linen Bandages!~60~51~15451~=~i1251:20~A e u w21436,21509
8520~The Alliance Needs Silk Bandages!~60~43~15452~=~i6450:20~A e u w21436,21511
8522~The Alliance Needs Runecloth Bandages!~60~56~15453~=~i14529:20~A e u w21436,21513
8524~The Alliance Needs Rainbow Fin Albacore!~60~54~15455~=~i5095:20~A e u w21436,21509
8526~The Alliance Needs Roast Raptor!~60~33~15456~=~i12210:20~A e u w21436,21511
8528~The Alliance Needs Spotted Yellowtail!~60~42~15457~=~i6887:20~A e u w21436,21512
8762~Metzen the Reindeer~60~40~13433~=~k15664=Find Metzen the Reindeer and rescue him,i21211~A e w21213
8763~The Hero of the Day~60~40~13433~o180715~i8150~A s185:300 e p8762 w21213
8795~The Alliance Needs Your Help!~60~49~15707~15701~~A e
8866~Bronzebeard the Elder~60~1~15871~=~~e w21100
8898~Dearest Colara,~60~1~16009~16002~i21920~A x8897,8899 e
8905~An Earnest Proposition~60~58~16013~=~i21928:15,i16714~A c1024 d w22108
8906~An Earnest Proposition~60~58~16013~=~i21928:15,i16681~A c4 d w22011
8907~An Earnest Proposition~60~58~16013~=~i21928:15,i16683~A c128 d w22063
8908~An Earnest Proposition~60~58~16013~=~i21928:15,i16722~A c2 d w22088
8909~An Earnest Proposition~60~58~16013~=~i21928:15,i16697~A c16 d w22079
8910~An Earnest Proposition~60~58~16013~=~i21928:15,i16710~A c8 d w22004
8911~An Earnest Proposition~60~58~16013~=~i21928:15,i16703~A c256 d w22071
8912~An Earnest Proposition~60~58~16013~=~i21928:15,i16735~A c1 d w21996
8926~Just Compensation~60~58~16013~=~i16716,i16717~A c1024 d p8977 w22106,22110
8931~Just Compensation~60~58~16013~=~i16680,i16676~A c4 d p8977 w22010,22015
8932~Just Compensation~60~58~16013~=~i16685,i16684~A c128 d p8977 w22062,22066
8933~Just Compensation~60~58~16013~=~i16723,i16724~A c2 d p8977 w22086,22090
8934~Just Compensation~60~58~16013~=~i16696,i16692~A c16 d p8977 w22078,22081
8935~Just Compensation~60~58~16013~=~i16713,i16712~A c8 d p8977 w22002,22006
8936~Just Compensation~60~58~16013~=~i16702,i16705~A c256 d p8977 w22070,22077
8937~Just Compensation~60~58~16013~=~i16736,i16737~A c1 d p8977 w21994,21998
8951~Anthion's Parting Words~60~58~16016~16013~i16715,i16719,i16718~A c1024 d p9015 w22107,22111,22112
8952~Anthion's Parting Words~60~58~16016~16013~i16675,i16678,i16679~A c4 d p9015 w22061,22017,22016
8953~Anthion's Parting Words~60~58~16016~16013~i16682,i16687,i16689~A c128 d p9015 w22064,22067,22068
8954~Anthion's Parting Words~60~58~16016~16013~i16725,i16728,i16729~A c2 d p9015 w22087,22092,22093
8955~Anthion's Parting Words~60~58~16016~16013~i16691,i16694,i16695~A c16 d p9015 w22084,22085,22082
8956~Anthion's Parting Words~60~58~16016~16013~i16711,i16709,i16708~A c8 d p9015 w22003,22007,22008
8958~Anthion's Parting Words~60~58~16016~16013~i16704,i16699,i16701~A c256 d p9015 w22076,22072,22073
8959~Anthion's Parting Words~60~58~16016~16013~i16734,i16732,i16733~A c1 d p9015 w21995,22000,22001
8960~Bodley's Unfortunate Fate~60~58~16013~16033~~A p8951,8952,8953,8954,8955,8956,8958,8959
8977~Return to Deliana~60~58~16014~16013~i22115~A p8928
8997~Back to the Beginning~60~58~16033~16013~~A p8996
8999~Saving the Best for Last~60~58~16013~=~i16720,i16706~A c1024 d p8997 w22109,22113
9000~Saving the Best for Last~60~58~16013~=~i16677,i16674~A c4 d p8997 w22013,22060
9001~Saving the Best for Last~60~58~16013~=~i16686,i16688~A c128 d p8997 w22065,22069
9002~Saving the Best for Last~60~58~16013~=~i16727,i16726~A c2 d p8997 w22091,22089
9003~Saving the Best for Last~60~58~16013~=~i16693,i16690~A c16 d p8997 w22080,22083
9004~Saving the Best for Last~60~58~16013~=~i16707,i16721~A c8 d p8997 w22005,22009
9005~Saving the Best for Last~60~58~16013~=~i16698,i16700~A c256 d p8997 w22074,22075
9006~Saving the Best for Last~60~58~16013~=~i16731,i16730~A c1 d p8997 w21999,21997
]],
[1456] = [[
26~A Lesson to Learn~16~16~3033~11802~~H m32 c1024
264~Until Death Do Us Part~15~12~5543~o24776~i6145~H
742~The Ashenvale Hunt~20~20~10881~12696~~H b6383 x235,6382
744~Preparation for Ceremony~11~7~2987~=~i4752:6,i4753:6~H w4968,4967
768~Gathering Leather~8~4~3050~=~i2318:12~H s393:1 w5936,4962
769~Kodo Hide Bag~10~4~3050~=~i2318:4,i2320:4~H p768 w5083
1000~The New Frontier~55~54~10881~5769~~H x1004,1018 n1123
1064~Forsaken Aid~18~13~4046~3419~~H p1063
1065~Journey to Tarren Mill~18~13~3419~2216~i5628~H p1064
1066~Blood of Innocents~23~13~2216~=~i5620:5~H p1065
1067~Return to Thunder Bluff~23~13~2216~3419~i5588~H p1066
1086~The Flying Machine Airport~23~13~3419~=~e~H p1067
1123~Rabine Saturna~55~54~5769~11801~~H
1130~Melor Sends Word~30~20~3387~3441~~H
1131~Steelsnap~30~20~3441~=~i5837~H p1130
1136~Frostmaw~37~26~3441~=~i5811~H p1131 w6720
1195~The Sacred Flame~25~20~4721~=~i5868~H
1196~The Sacred Flame~29~20~4721~4722~i5868~H p1195
1197~The Sacred Flame~29~20~4722~=~i5869~H p1196 w6739,6740
1523~Call of Fire~10~10~3032~5907~~H c64 b1524 x1522,2983,2984 n1524
1529~Call of Water~20~20~5906~5901~~H c64 b1530 x1528,2985,2986 n1530
1532~Call of Air~30~30~5906~5905~~H c64 x1531 w5178
1718~The Islander~30~30~3041,3354,4595~6236~~c1
1844~Chimaeric Horn~30~20~6410~=~i6840~H c1
1845~Brutal Helm~30~20~6410~=~~H c1 p1844 w7130
2440~The Platinum Discs~47~40~3978~3009~i8070~H p2280 w9587,3928,6149
2965~Portents of Uldum~50~45~3978~5770~~H p2440
2966~Seeing What Happens~50~45~5770~o142343~i6064~H g p2965
2967~Return to Thunder Bluff~50~45~o142343~5770~i6064~H g p2954
2968~A Future Task~50~45~5770~3978~~H p2967
3761~Un'Goro Soil~50~47~5769~9076~i11018:20~H
3762~Assisting Arch Druid Runetotem~50~47~6746~5769~~H b3761 x936,3784 n3761
3782~Morrowgrain Research~50~47~5769~9087~i11103~H p3761 w11022
3786~Morrowgrain Research~50~47~9087~=~i11040:10~H p3782 w11887
5642~Shadowguard~20~20~3044~6018~~H m128 c16 x5643,5680
5646~Dark Sacrifice~20~20~3046~4606~~H m16 c16 x5644,5679 y
5661~Touch of Weakness~10~10~3044~4606~~H m16 c16 x5658,5660,5662,5663
5922~Moonglade~10~10~3033~11802~~H m32 c1024
5928~Heeding the Call~10~10~6746~3033~~H m32 c1024 x5926,5927 n5922
6002~Body and Heart~10~10~3033~=~e~H m32 c1024 p5932
6065~The Hunter's Path~10~10~3038~3065~~H m32 c4 x6066,6067 n6061
6126~Lessons Anew~14~14~3033~11802~~H m32 c1024
7820~A Donation of Wool~60~12~14728~=~i2592:60~H
7821~A Donation of Silk~60~26~14728~=~i4306:60~H
7822~A Donation of Mageweave~60~40~14728~=~i4338:60~H
7823~A Donation of Runecloth~60~50~14728~=~i14047:60~H p7820+7821+7822
8151~The Hunter's Charm~52~50~3038,3406,4205~8405~~c4
8250~Magecraft~52~50~3049,4567,5145~8395~~c128
8417~A Troubled Spirit~50~50~3041,3354,4593~7572~~c1 n8423
8678~Proudhorn the Elder~60~1~15580~=~~e w21100
8792~The Horde Needs Your Help!~60~10~15702~15700~~H x8793,8794 e
8901~Dearest Elenia,~60~1~16008~16004~i22264~H x8900,8902 e
9063~Torwa Pathfinder~52~50~3033,3034,4217~9619~~c1024 b9052 n9052
]],
[1457] = [[
27~A Lesson to Learn~16~16~4217~11802~~A m8 c1024
730~Trouble In Darkshore?~14~14~2912~2913~~A b729 n729
952~Grove of the Ancients~11~6~3516~3616~i5390~A p940
1047~The New Frontier~55~54~10878~3516~~A x1015,1019 n6761
1582~Moonglow Vest~18~8~6034~=~i4239,i2309:5,i2310:5~A s165:90 w6710
1683~Vorlus Vilehoof~10~10~4088~=~i6805~A c1 p1684
1686~The Shade of Elura~10~10~4088~=~i6808:8,i6809~A c1 p1683
1692~Smith Mathiel~10~10~4088~6142~i6812~A c1 p1686
1693~Weapons of Elunite~10~10~6142~=~~A c1 p1692 w6966,6968,6969,6967
1710~Sunscorched Shells~30~20~6142~=~i6849:20~A c1
1711~Mathiel's Armor~30~20~6142~=~~A c1 p1710 w6973
2242~Destiny Calls~10~10~4163~=~i7737~A c8 w7298
2260~Erion's Behest~16~16~4214~6946~~A c8 b2281
2518~Tears of the Moon~12~5~7313~=~i8344~A
2519~The Temple of the Moon~10~5~7316~7313~~A n2518
2520~Sathrah's Sacrifice~12~5~7313~=~e~A p2518 w9600,9601
3763~Assisting Arch Druid Staghelm~50~47~6735~3516~~A b3764 x3789,3790 n3764
3764~Un'Goro Soil~50~47~3516~9047~i11018:20~A
3781~Morrowgrain Research~50~47~3516~4217~i11103~A p3764 w11022
3785~Morrowgrain Research~50~47~4217~=~i11040:10~A p3781 w11887
4493~March of the Silithid~53~50~7740~5594~~A p162,4267
4510~Calm Before the Storm~54~50~7740~4155~i11843~A p4508 w11870,11871,11872
5091~A Call to Arms: The Plaguelands!~50~50~10878~10838~~A b5092 x5066,5090 n5092
5627~Stars of Elune~10~10~11401~=~~A m8 c16 p5628,5629,5630,5631,5632,5633
5634~Desperate Prayer~10~10~4092~376~~A m5 c16 x5635,5636,5637,5638,5639
5647~Chastise~20~20~4092~11406~~A m4 c16 x5641,5645 y
5674~Elune's Grace~20~20~4090~11401~~A m8 c16 x5672,5673,5675
5921~Moonglade~10~10~4217~11802~~A m8 c1024
5924~Heeding the Call~10~10~4219,5505~4217~~A m8 c1024 x5923,5925 n5921
5925~Heeding the Call~10~10~4218~4217~~A m8 c1024 x5923,5924 n5921
6001~Body and Heart~10~10~4217~=~e~A m8 c1024 p5931
6071~The Hunter's Path~10~10~4146~3601~~A m8 c4 x6072,6073,6721,6722 n6063
6073~The Hunter's Path~10~10~4205~3601~~A m8 c4 x6071,6072,6721,6722 n6063
6121~Lessons Anew~14~14~4217~11802~~A m8 c1024
6344~Nessa Shadowsong~10~10~4241~10118~~A m8
6761~The New Frontier~55~54~3516~4217~~A p1015
6762~Rabine Saturna~55~54~4217~11801~~A p6761
7792~A Donation of Wool~60~12~14725~=~i2592:60~A
7798~A Donation of Silk~60~26~14725~=~i4306:60~A
7799~A Donation of Mageweave~60~40~14725~=~i4338:60~A
7800~A Donation of Runecloth~60~50~14725~=~i14047:60~A p7792+7798+7799
8718~Bladeswift the Elder~60~1~15598~=~~e w21100
8797~The Alliance Needs Your Help!~60~1~15709~15701~~A e
8867~Lunar Fireworks~60~1~15895~=~k15893:8=Lunar Fireworks Fired,k15894:2=Lunar Fireworks Cluster Fired~e w21711
8870~The Lunar Festival~60~1~15892~15895~~A x8871,8872,8873,8874,8875 e u n8867
8871~The Lunar Festival~60~1~15892~15895~~A x8870,8872,8873,8874,8875 e u n8867
8872~The Lunar Festival~60~1~15892~15895~~A x8870,8871,8873,8874,8875 e u n8867
8883~Valadar Starsong~60~1~15895~15864~~e p8867
8899~Dearest Colara,~60~1~16001~16002~i21925~A x8897,8898 e
9154~Light's Hope Chapel~0~50~16241,16255~16281~i22595~e
9262~Investigate the Scourge of Darnassus~10~1~16495~=~i22892:3,e~e
]],
[1458] = [[
232~Errand for Apothecary Zinge~45~38~5204~7683~i8525~H
238~Errand for Apothecary Zinge~45~38~7683~5204~i8523~H p232
357~The Lich's Identity~8~5~1498~=~i2833~H p405
495~The Crown of Will~39~34~2227~2278~~H b518 n518
736~The Star, the Hand and the Heart~44~30~2934~=~i4646,i4641,i4644~H g p728
864~Return to Apothecary Zinge~46~38~7407~5204~i8527~H p654 w9634,9635,11502
1004~The New Frontier~55~54~10879~5769~~H x1000,1018 n1123
1164~To Steal From Thieves~36~27~4486~=~i5830,i5832,i5831~H w4443,2032
1358~Sample for Helbrim~15~10~5204~3390~i6016~H p1359 w10637,10638
1359~Zinge's Delivery~15~10~1937~5204~i10283~H p3221
1471~The Binding~10~10~5675~=~k5676~H m16 c256 p1473
1472~Devourer of Souls~20~20~5675~5693~~H c256 x1507
1473~Creature of the Void~10~10~5675~=~i6285~H m16 c256
1474~The Binding~20~20~5675~=~k5677~H c256 p1476 w22243
1476~Hearts of the Pure~20~20~5693~5675~i6312,i6313~H c256 p1472
1803~Tome of the Cabal~30~30~6293~=~i6931,i6997~H c256 p1801
1805~Tome of the Cabal~30~30~6293~6251~i6930:3~H c256 p1803 y
1846~Dragonmaw Shinbones~30~20~6411~=~i7134:8~H c1
1847~Brutal Legguards~30~20~6411~=~~H c1 p1846 w7132
1882~The Balnir Farmstead~10~10~4568~=~i7227~H m144 c128 w7507,9514
1886~The Deathstalkers~13~10~6467~=~i7231~H m16 c8 p1885
1898~The Deathstalkers~13~10~6467~6522~i7231~H m16 c8 p1886
1899~The Deathstalkers~13~10~6522~6467~i7294~H m16 c8 p1898
1943~Speak with Deino~26~26~4568~5885~~H m144 c128 b1944 n1944
1953~Return to the Marsh~40~35~4568,5144,5497~6546~~c128
1960~Investigate the Alchemist Shop~16~15~4568~=~i7292:3,i7247,i7308~H m144 c128
1961~Gathering Materials~15~15~4568~4576~i2589:10,i7293:6~H m144 c128 p1960
1962~Spellfire Robes~15~15~4576~=~~H m144 c128 p1961 w7510
1978~The Deathstalkers~13~10~6467~2425~i7294~H m16 c8 p1899 w7298
1998~Fenwick Thatros~16~16~6467~=~i7306~H m16 c8
1999~Tools of the Trade~20~16~6467~=~i7309~H m16 c8 p1998
2378~Find the Shattered Hand~16~16~6467~3401~~H c8 x2380
2995~Lines of Communication~47~42~7825~=~o144071=Burn the Highvale Records,o144072=Burn the Highvale Notes,o144073=Burn the Highvale Report~H
3001~Seeking Strahad~30~30~5675~6251~~H c256 b1801 x2996
3526~Goblin Engineering~47~30~4586~8126~i10789~H s202:200 x3629,3630,3632,3633,3634,3635,3637,4181
3568~Seeping Corruption~52~45~8390~=~i10691,i10692,i10693,i10694~H
3569~Seeping Corruption~52~45~8390~8393~i10712~H p3568
3570~Seeping Corruption~52~45~8390~=~~H p3569
3635~Gnome Engineering~47~30~4586~7406~i10789~H s202:200 x3526,3629,3630,3632,3633,3634,3637,4181
3784~Assisting Arch Druid Runetotem~50~47~6741~5769~~H b3761 x936,3762 n3761
4133~Vivian Lagrave~55~50~5204~9078~~H d b4134 n4134
4293~A Sample of Slime...~52~48~10136~=~i12234:5~H
4294~... and a Batch of Ooze~56~48~10136~=~i12236:5~H
4489~Summon Felsteed~40~40~4563~6251~~H c256 x3631,4487,4488 n4490
4642~Melding of Influences~55~48~10136~=~i12291~H p4293+4294 w15702,15703
4739~In Search of Menara Voidrender~31~31~4563~6266~~H c256 b1796 x4736,4737,4738 n1796
4769~Vivian Lagrave and the Darkstone Tablet~60~57~5204~9078~~H j b4768 n4768
4969~Knowledge of the Orb of Orahil~35~35~4563~6266~~H c256 b1799 x4965,4967,4968 n1799
5049~The Jeremiah Blues~52~50~10781~8403~i12724~H p5023
5643~Shadowguard~20~20~4607~6018~~H m128 c16 x5642,5680
5656~Hex of Weakness~10~10~4607~6018~~H m128 c16 x5652,5654,5655,5657
5658~Touch of Weakness~10~10~4607~4606~~H m16 c16 x5660,5661,5662,5663
5679~Dark Sacrifice~20~20~4607~4606~~H m16 c16 x5644,5646 y
5961~The Champion of the Banshee Queen~56~54~10181~11878~~H
7022~Greatfather Winter is Here!~60~10~13429~13444~~A x7023 e
7023~Greatfather Winter is Here!~60~10~13429~13444~~A x7022 e
7024~Great-father Winter is Here!~60~10~13429~13444~~H x7021 e
7813~A Donation of Wool~60~12~14729~=~i2592:60~H
7814~A Donation of Silk~60~26~14729~=~i4306:60~H
7817~A Donation of Mageweave~60~40~14729~=~i4338:60~H
7818~A Donation of Runecloth~60~50~14729~=~i14047:60~H p7813+7814+7817
8648~Darkcore the Elder~60~1~15564~=~~e w21100
8793~The Horde Needs Your Help!~60~10~15703~15700~~H x8792,8794 e
8873~The Lunar Festival~60~1~15891~15895~~H x8870,8871,8872,8874,8875 e u n8867
8874~The Lunar Festival~60~1~15891~15895~~H x8870,8871,8872,8873,8875 e u n8867
8875~The Lunar Festival~60~1~15891~15895~~H x8870,8871,8872,8873,8874 e u n8867
8904~Dangerous Love~60~1~16108~=~i22145~H e p8900,8901,8902
8979~Fenstad's Hunch~60~1~16108~5204~i21833,i21829~H e p8904
8980~Zinge's Assessment~60~1~5204~16108~~H e p8979 w21812,22218
8982~Tracing the Source~60~1~16108~6741~~H e p8980
8983~Tracing the Source~60~1~6741~16109~~H e p8982
8984~The Source Revealed~60~1~16109~16107~~H x9028 e p8983
9265~Investigate the Scourge of the Undercity~8~1~16494~=~i22892:3,e~H e
9310~Faint Necrotic Crystal~60~60~16531~16494~i22950~H e w23123,23122
]],
["i109"] = [[
1445~The Temple of Atal'Hakkar~50~38~1443~=~i6181:20~H d p1444 w1490
1446~Jammal'an the Prophet~53~38~5598~=~i6212~d w11123,11124
1475~Into The Temple of Atal'Hakkar~50~41~5384~=~i6288:10~A d p1469 w1490
3373~The Essence of Eranikus~55~48~~o148512~i10454~d i10454 w10455
3380~The Sunken Temple~51~46~8115~7771~~H d
3446~Into the Depths~51~46~7771~o148836~i10466~d p3444
3447~Secret of the Circle~51~46~7771~o148838~~d p3444 w10773
3528~The God Hakkar~53~40~8579~=~i10662~d p4787 w10749,10750,10751
4146~Zapper Fuel~52~47~8496~9118~i11318:5~H g p4147 y
8713~Starsong the Elder~60~1~15593~=~~e w21100
8733~Eranikus, Tyrant of the Dream~60~60~15362~15624
]],
["i129"] = [[
3341~Bring the End~42~37~2308~=~i10420~H d w10823,10824
3523~Scourge of the Downs~37~32~8516~=~i10682~d
3525~Extinguishing the Idol~37~32~8516~8516,o152097~e~d p3523 w10710
3636~Bring the Light~42~39~1284~=~k7358~A d w10823,10824
6521~An Unholy Alliance~36~28~2425~=~i17009~H d p6522 w17039,17042,17043
6522~An Unholy Alliance~36~28~~2425~i17008~H d i17008
6626~A Host of Evil~35~28~12866~=~k7873:8,k7874:8,k7872:8~d
]],
["i189"] = [[
1048~Into The Scarlet Monastery~42~33~2425~=~k3977,k3976,k3975,k3974~H d w6802,6803,10711
1049~Compendium of the Fallen~38~28~3978~=~i5535~H m162 d w7747,17508,7749
1050~Mythology of the Titans~38~28~3979~=~i5536~A d w7746
1051~Vorrel's Revenge~33~25~3981~3982~i5538~H g w7751,7750,4643
1053~In the Name of the Light~40~34~3980~=~k3977,k3976,k3975,k3974~A d p1052 w6829,6830,6831,11262
1113~Hearts of Zeal~33~30~2055~=~i5805:20~H p1109
]],
["i209"] = [[
8676~Wildmane the Elder~60~1~15578~=~~e w21100
]],
["i229"] = [[
4867~Urok Doomhowl~60~55~10799~=~i12712~d w15867
4982~Bijou's Belongings~59~55~10257~=~i12345~H d p4981
4983~Bijou's Reconnaissance Report~59~55~10257~9080~i12652~H d p4982 w15858,15859
5001~Bijou's Belongings~59~55~10257~=~i12345~A d
5002~Message to Maxwell~59~55~10257~9560~i12770~A d p5001
5103~Hot Fiery Death~60~60~o176090~10637~~d s164:275
5160~The Matron Protectorate~60~57~10740~10929~i12923~d
7761~Blackhand's Command~60~55~~o179880~~d i18987
8644~Stonefort the Elder~60~1~15560~=~~e w21100
]],
["i230"] = [[
3982~What Is Going On?~54~48~9020~=~e~H d r p3981
4001~What Is Going On?~54~48~9020~4949~e~H d p3982
4004~The Princess Saved?~60~48~8929~4949~~H d p4003 w12544,12545
4083~The Spectral Chalice~55~40~o164869~=~i7910:2,i3577:20,i6037:10~d
4201~The Love Potion~54~50~9500~=~i8846:4,i11405:10,i11413~d w11962,11866
4242~Abandoned Hope~54~48~9023~9560~~A d p4241 w12018,12021,12041
4264~A Crumpled Up Note~58~50~~9023~i11446~A d i11446 p4242
4282~A Shred of Hope~58~50~9023~=~i11464,i11465~A d p4264
4322~Jail Break!~58~50~9023~9560~e~A d p4282 w12065,12061,12062
4342~Kharan's Tale~59~50~9021~=~e~A d n4361
4361~The Bearer of Bad News~59~50~9021~2784~~A d p4341
4363~The Princess's Surprise~59~50~8929~2784~~A d p4362 w12548,12543
7604~A Binding Contract~60~60~~12944~i17203~d r i18628 w18592 y
8619~Morndeep the Elder~60~1~15549~=~~e w21100
]],
["i289"] = [[
4771~Dawn's Gambit~60~57~11035~=~k10432,e~d p5531 w15853,15854
5341~Barov Family Fortune~60~52~11022~=~i13471,i13448,i13450,i13451~H d
5343~Barov Family Fortune~60~52~11023~=~i13471,i13448,i13450,i13451~A d
5382~Doctor Theolen Krastinov, the Butcher~60~55~11216~=~k11261,o176544=Remains of Eva Sarkhoff Burned,o176545=Remains of Lucien Sarkhoff Burned~d
5384~Kirtonos the Herald~60~55~11216~=~k10506~d p5515 w13544,15805,15806
5466~The Lich, Ras Frostwhisper~60~57~11286~=~i13626~d p5465 w14002,13982,13986,13984
5515~Krastinov's Bag of Horrors~60~55~11216~=~i13725~d p5382
5529~Plagued Hatchlings~58~55~11035~=~k10678:20~d
5531~Betina Bigglezink~60~57~11036~11035~i13761~d p5522
8969~The Left Piece of Lord Valthalak's Amulet~60~58~16033~=~k16118,i21984~d p8965 y
8992~The Right Piece of Lord Valthalak's Amulet~60~58~16033~=~k16118,i22048~d p8988 y
]],
["i30"] = [[
7081~Alterac Valley Graveyards~60~51~13777~=~k13756=Graveyard Assaulted~A v r
7082~The Graveyards of Alterac~60~51~13776~=~k13756=Graveyard Assaulted~H v r
7101~Towers and Bunkers~60~51~13776~=~k13778=Tower captured~H v
7102~Towers and Bunkers~60~51~13777~=~k13778=Banner Destroyed~A v
7121~The Quartermaster~60~51~13797~12096~~A v
7122~Capture a Mine~60~51~13777~=~k13796=Mine captured~A v
7123~Speak with our Quartermaster~60~51~13798~12097~~H v
7124~Capture a Mine~60~51~13776~=~k13796=Mine captured~H v
7141~The Battle of Alterac~60~51~13816~=~e~A v p7221
7142~The Battle for Alterac~60~51~13817~=~e~H v p7222
7161~Proving Grounds~60~51~13840~=~i17850~H w17690,19483
7162~Proving Grounds~60~51~13841~=~i17849~A w17691,19484
7163~Rise and Be Recognized~60~51~13840~=~i17690~H f729:3000 p7161 w17905
7164~Honored Amongst the Clan~60~51~13840~=~i17905~H f729:9000 p7163 w17906
7165~Earned Reverence~60~51~13840~=~i17906~H f729:21000 p7164 w17907
7166~Legendary Heroes~60~51~13840~=~i17907~H f729:42000 p7165 w17908
7167~The Eye of Command~60~51~13840~=~i17908~H f729:42999 p7166 w17909
7168~Rise and Be Recognized~60~51~13841~=~i17691~A f730:3000 p7162 w17900
7169~Honored Amongst the Guard~60~51~13841~=~i17900~A f730:9000 p7168 w17901
7170~Earned Reverence~60~51~13841~=~i17901~A f730:21000 p7169 w17902
7171~Legendary Heroes~60~51~13841~=~i17902~A f730:42000 p7170 w17903
7172~The Eye of Command~60~51~13841~=~i17903~A f730:42999 p7171 w17904
7181~The Legend of Korrak~60~51~~13840~k12159~H j r w18149,19107,19106,19108
7202~Korrak the Bloodrager~60~51~~13841~k12159~A j r w18150,19107,19106,19108
7221~Speak with Prospector Stonehewer~60~51~~13816~~A v
7222~Speak with Voggah Deathgrip~60~51~~13817~~H v
7223~Armor Scraps~60~51~13257~=~i17422:20~A v
7224~Enemy Booty~60~51~13176~=~i17422:20~H v
7241~In Defense of Frostwolf~60~51~13842~13840~~H v
7261~The Sovereign Imperative~60~51~13843~13841~~A v
7281~Brotherly Love~60~51~13154~=~k13320~H v
7282~Brotherly Love~60~51~13320~=~k13154~A v
7301~Fallen Sky Lords~60~51~13319~=~k14029=Ichman's Location Discovered,k14031=Vipore's Location Discovered,k14030=Slidore's Location Discovered~A v
7302~Fallen Sky Lords~60~51~13153~=~k14026=Guse's Location Discovered,k14028=Jeztor's Location Discovered,k14027=Mulverick's Location Discovered~H v
7401~Wanted: DWARVES!~60~51~o179438~~i18206~H v z
7402~Wanted: ORCS!~60~51~o179437~~i18207~v z
8271~Hero of the Stormpike~60~51~13816~=~~A v p7141 w19107,19106,19108,20648
8272~Hero of the Frostwolf~60~51~13817~=~~H v p7142 w19107,19106,19108,20648
8369~Invaders of Alterac Valley~60~51~15350~=~i20560:3~H v
]],
["i309"] = [[
8041~Strength of Mount Mugamba~60~60~14902~=~~c1 j f270:3000 w19574
8042~Strength of Mount Mugamba~60~60~14902~=~i19574~c1 j f270:9000 p8041 w19575
8043~Strength of Mount Mugamba~60~60~14902~=~i19575~c1 j f270:21000 p8042 w19576
8044~The Rage of Mugamba~60~60~14902~=~i19576~c1 j f270:42000 p8043 w19577 y
8045~The Heathen's Brand~60~60~14902~=~~A c2 j f270:3000 w19579
8046~The Heathen's Brand~60~60~14902~=~i19579~A c2 j f270:9000 p8045 w19585
8047~The Heathen's Brand~60~60~14902~=~i19585~A c2 j f270:21000 p8046 w19586
8048~The Hero's Brand~60~60~14902~=~i19586~A c2 j f270:42000 p8047 w19588
8049~The Eye of Zuldazar~60~60~14903~=~~c16 j f270:3000 w19591
8050~The Eye of Zuldazar~60~60~14903~=~i19591~c16 j f270:9000 p8049 w19592
8051~The Eye of Zuldazar~60~60~14903~=~i19592~c16 j f270:21000 p8050 w19593
8052~The All-Seeing Eye of Zuldazar~60~60~14903~=~i19593~c16 j f270:42000 p8051 w19594
8101~The Pebble of Kajaro~60~60~14903~=~~c128 j f270:3000 w19598
8102~The Pebble of Kajaro~60~60~14903~=~i19598~c128 j f270:9000 p8101 w19599
8103~The Pebble of Kajaro~60~60~14903~=~i19599~c128 j f270:21000 p8102 w19600
8104~The Jewel of Kajaro~60~60~14903~=~i19600~c128 j f270:42000 p8103 w19601
8106~Kezan's Taint~60~60~14903~=~~c256 j f270:3000 w19602
8107~Kezan's Taint~60~60~14903~=~i19602~c256 j f270:9000 p8106 w19603
8108~Kezan's Taint~60~60~14903~=~i19603~c256 j f270:21000 p8107 w19604
8109~Kezan's Unstoppable Taint~60~60~14903~=~i19604~c256 j f270:42000 p8108 w19605
8110~Enchanted South Seas Kelp~60~60~14904~=~~c1024 j f270:3000 w19610
8111~Enchanted South Seas Kelp~60~60~14904~=~i19610~c1024 j f270:9000 p8110 w19611
8112~Enchanted South Seas Kelp~60~60~14904~=~i19611~c1024 j f270:21000 p8111 w19612
8113~Pristine Enchanted South Seas Kelp~60~60~14904~=~i19612~c1024 j f270:42000 p8112 w19613
8116~Vision of Voodress~60~60~14904~=~~H c64 j f270:3000 w19606
8117~Vision of Voodress~60~60~14904~=~i19606~H c64 j f270:9000 p8116 w19607
8118~Vision of Voodress~60~60~14904~=~i19607~H c64 j f270:21000 p8117 w19608
8119~The Unmarred Vision of Voodress~60~60~14904~=~i19608~H c64 j f270:42000 p8118 w19609
8141~Zandalarian Shadow Talisman~60~60~14905~=~~c8 j f270:3000 w19614
8142~Zandalarian Shadow Talisman~60~60~14905~=~i19614~c8 j f270:9000 p8141 w19615
8143~Zandalarian Shadow Talisman~60~60~14905~=~i19615~c8 j f270:21000 p8142 w19616
8144~Zandalarian Shadow Mastery Talisman~60~60~14905~=~i19616~c8 j f270:42000 p8143 w19617
8145~The Maelstrom's Tendril~60~60~14905~=~~c4 j f270:3000 w19618
8146~The Maelstrom's Tendril~60~60~14905~=~i19618~c4 j f270:9000 p8145 w19619
8147~The Maelstrom's Tendril~60~60~14905~=~i19619~c4 j f270:21000 p8146 w19620
8148~Maelstrom's Wrath~60~60~14905~=~i19620~c4 j f270:42000 p8147 w19621 y
]],
["i329"] = [[
5125~Aurius' Reckoning~60~55~10917~=~~d u w17044,17045
5212~The Flesh Does Not Lie~60~55~11035~=~i13174:20~d y
5213~The Active Agent~60~55~11035~=~i13176~d p5212 w13209,19812
5214~The Great Ezra Grimm~60~55~11033~=~i13172~d w13171 y
5243~Houses of the Holy~60~55~11036~=~i13180:5~d w3928,6149,13216,13217
5251~The Archivist~60~55~11039~=~k10811,o176245=Archive Burned~d
5262~The Truth Comes Crashing Down~60~55~~11039~i13250~d i13250 p5251
5263~Above and Beyond~60~55~11039~=~i13251~d p5262
5282~The Restless Souls~60~55~11140~=~k11122:15=Souls Freed~d p5281 w13315
5463~Menethil's Gift~60~57~11036~o176631~i13585~d p5462
5848~Of Love and Family~60~52~11936~1855~i14679~d p5846
6163~Ramstein~60~56~11878~=~i15880~H d p6135+6136 w18022,17001
8727~Farwhisper the Elder~60~1~15607~=~~e w21100
8945~Dead Man's Plea~60~58~16016~16031~k16031=Ysida freed~d p8929,8930 w22137
8968~The Left Piece of Lord Valthalak's Amulet~60~58~16033~=~k16101,k16102,i21984~d p8964 y
8991~The Right Piece of Lord Valthalak's Amulet~60~58~16033~=~k16101,k16102,i22048~d p8987 y
]],
["i33"] = [[
1013~The Book of Ur~26~16~2934~=~i6283~H d w6335,4534
1014~Arugal Must Die~27~18~1938~=~i5442~H d w6414
1098~Deathstalkers in Shadowfang~25~18~1952~4444~~H d w3324
]],
["i34"] = [[
377~Crime and Punishment~26~22~270~=~i3628~A d w2033,2906
378~The Fury Runs Deep~27~22~1074~=~i3640~A d p303 w3562,1264
386~What Comes Around...~25~22~859~=~i3630~A d w3400,1317
387~Quell the Uprising~26~22~1719~=~k1706:10,k1711:8,k1715:8~A d
388~The Color of Blood~26~22~1721~=~i2909:10~A d
391~The Stockade Riots~29~16~1719~=~i2926~A d p389
]],
["i349"] = [[
7028~Twisted Evils~47~41~13656~=~i17684:25~d w17775,17776,17777,17779 y
7029~Vyletongue Corruption~47~41~11823~=~k13696:8=Vylestem Vines healed,i17696~H d w17768,17778,17770
7041~Vyletongue Corruption~47~41~11715~=~k13696:8=Vylestem Vines healed,i17696~A d w17768,17778,17770
7044~Legends of Maraudon~49~41~13697~13716~i17703,i17702~d
7046~The Scepter of Celebras~49~41~13716~=~e~d p7044 w17191
7064~Corruption of Earth and Seed~51~45~13699~=~k12201~H d w17705,17743,17753
7065~Corruption of Earth and Seed~51~45~13698~=~k12201~A d w17705,17743,17753
7066~Seed of Life~51~45~12238~11832~i17760~d
7067~The Pariah's Instructions~48~39~13717~=~i17758~d w17774
7068~Shadowshard Fragments~42~38~7311~=~i17756:10~H d w17772,17773
7070~Shadowshard Fragments~42~38~4967~=~i17756:10~A d w17772,17773
8635~Splitrock the Elder~60~1~15556~=~~e w21100
]],
["i36"] = [[
166~The Defias Brotherhood~22~14~234~=~i3637~A d p155 w6087,2041,2042
167~Oh Brother...~20~15~656~=~i1875~A w1893 y
168~Collecting Memories~18~14~656~=~i1894:4~A w2037,2036
214~Red Silk Bandanas~17~14~820~=~i915:10~A d p155 w2074,2089,6094
2040~Underground Assault~20~15~6579~=~i7365~A d w7606,7607
]],
["i389"] = [[
5722~Searching for the Lost Satchel~16~9~11833~11834~~H d
5723~Testing an Enemy's Strength~15~9~11833~=~k11318:8,k11319:8~H d
5724~Returning the Lost Satchel~16~9~11834~11833~i14381~H d p5722 w15452,15453
5725~The Power to Destroy...~16~9~2425~=~i14395,i14396~H d w15449,15450,15451
5728~Hidden Enemies~16~9~4949~=~k11519,k11518~H d p5727
5761~Slaying the Beast~16~9~3216~=~i14540~H d
]],
["i409"] = [[
7848~Attunement to the Core~60~55~14387~=~i18412~d
8578~Scrying Goggles? No Problem!~60~60~o180642~11811~i20951~j p8577 w18253
]],
["i429"] = [[
5518~The Gordok Ogre Suit~60~56~14338~=~i14048:4,i8170:8,i14341:2,i18240~d w18258
5525~Free Knot!~60~57~14338~=~i18250~d
5528~The Gordok Taste Test~60~57~14322~=~~d w18269,18284
7441~Pusillin and the Elder Azj'Tordin~58~54~14355~=~i18261~d w18411,18410
7461~The Madness Within~60~56~14358~=~k11496,k11486~d
7462~The Treasure of the Shen'dralar~60~56~14358~o179517~~A d p7461 w18420,18421,18424
7463~Arcane Refreshment~60~60~14368~=~i18299~c128 d
7481~Elven Legends~60~54~14373~=~e~H d
7482~Elven Legends~60~54~14374~=~e~A d
7488~Lethtendris's Web~57~54~7877~=~i18426~A d w18491
7489~Lethtendris's Web~57~54~7776~=~i18426~H d w18491
7492~Camp Mojache~57~54~10880~7776~~H d b7489 n7489
7494~Feathermoon Stronghold~57~54~2198,10877,10878~7877~~A d b7488 n7488
7498~Garona: A Study on Stealth and Treachery~60~54~~14383~i18356~c8 d i18356 w18465
7499~Codex of Defense~60~54~~14383~i18357~c1 d i18357 w18466
7500~The Arcanist's Cookbook~60~54~~14383~i18358~c128 d i18358 w18468
7501~The Light and How To Swing It~60~54~~14382~i18359~c2 d i18359 w18472
7502~Harnessing Shadows~60~54~~14382~i18360~c256 d i18360 w18467
7503~The Greatest Race of Hunters~60~54~~14382~i18361~c4 d i18361 w18473
7504~Holy Bologna: What the Light Won't Tell You~60~54~~14381~i18362~c16 d i18362 w18469
7505~Frost Shock and You~60~54~~14381~i18363~c64 d i18363 w18471
7506~The Emerald Dream...~60~54~~14381~i18364~c1024 d i18364 w18470
7507~Nostro's Compendium~60~60~~14368~i18401~d i18401 y
7508~The Forging of Quel'Serrar~60~60~~14368~i18513~d i18513 p7507
7509~The Forging of Quel'Serrar~60~60~14368~=~i18492,t=Heated Ancient Blade~j r p7508 w18348 y
7649~Enchanted Thorium Platemail: Volume I~60~60~~14368~i18769~d s164:300 i18769 w12727
7650~Enchanted Thorium Platemail: Volume II~60~60~~14368~i18770~d s164:300 i18770 w12726
7651~Enchanted Thorium Platemail: Volume III~60~55~~14368~i18771~d r s164:300 i18771 w12725
7703~Unfinished Gordok Business~60~56~14325~=~i18336~d u w18366,18367,18368,18369
7877~The Treasure of the Shen'dralar~60~56~14358~o179517~~H d p7461 w18420,18421,18424
8948~Anthion's Old Friend~60~58~16016~16032~i21983~d p8947
8949~Falrin's Vendetta~60~58~16032~=~i21982:25~d p8948 w22150,22149
8950~The Instigator's Enchantment~60~58~16032~=~i22224,i20520:4,i14344:8~d p8949
8967~The Left Piece of Lord Valthalak's Amulet~60~58~16033~=~k16097,i21984~d p8963 y
8990~The Right Piece of Lord Valthalak's Amulet~60~58~16033~=~k16097,i22048~d p8985 y
9015~The Challenge~60~58~16032~16016~t=Theldren's Team Defeated,i22047~d p8950 y
]],
["i43"] = [[
914~Leaders of the Fang~22~11~5770~=~i9738,i9739,i9740,i9741~H d p1490 w6505,6504
959~Trouble at the Docks~18~14~3665~=~i5334
962~Serpentbloom~18~14~3419~=~i5339:10~H w10919
1486~Deviate Hides~17~13~5767~=~i6443:20~d w6480,918
1487~Deviate Eradication~21~15~5768~=~k3636:7,k5755:7,k5761:7,k5056:7~d w6476,8071,6481
1489~Hamuul Runetotem~16~12~3448~5769~~H p880
1490~Nara Wildmane~16~12~5769~5770~~H p1489
1491~Smart Drinks~18~13~3446~=~i6464:6~d p865
6981~The Glowing Shard~26~15~~8418~i10441~i10441 y
]],
["i469"] = [[
8288~Only One May Rise~60~60~15180~=~i20383~j p8286
8730~Nefarius's Corruption~60~60~13020~15192~i21138,i21142~j p8555 w21530,21529 y
]],
["i48"] = [[
971~Knowledge in the Deeps~23~10~2786~=~i5359~A d w6743
1198~In Search of Thaelrid~24~18~4786~4787~~A d
1199~Twilight Falls~25~20~4784~=~i5879:10~A d w6998,7000
1200~Blackfathom Villainy~27~18~4787~4783~i5881~A d p1198 w7001,7002
1275~Researching the Corruption~24~18~8997~=~i5952:8~A d w7003,7004
6561~Blackfathom Villainy~27~18~4787~9087~i5881~H d w7001,7002
6562~Trouble in the Deeps~22~17~11862~12736~~H d
6563~The Essence of Aku'Mai~22~17~12736~=~i16784:20~H d p6562
6564~Allegiance to the Old Gods~22~17~~12736~i16790~H d i16790
6565~Allegiance to the Old Gods~26~17~12736~=~k12902~H d p6564 w17694,17695
6921~Amongst the Ruins~27~21~12736~=~i16762~H d
]],
["i489"] = [[
8368~Battle of Warsong Gulch~19~10~15350~=~i20558:3~H v
8372~Fight for Warsong Gulch~19~10~15351~=~i20558:3~A v
8399~Fight for Warsong Gulch~29~20~15351~=~i20558:3~A v
8400~Fight for Warsong Gulch~39~30~15351~=~i20558:3~A v
8401~Fight for Warsong Gulch~49~40~15351~=~i20558:3~A v
8402~Fight for Warsong Gulch~59~50~15351~=~i20558:3~A v
8403~Fight for Warsong Gulch~60~60~15351~=~i20558:3~A v
8426~Battle of Warsong Gulch~29~20~15350~=~i20558:3~H v
8427~Battle of Warsong Gulch~39~30~15350~=~i20558:3~H v
8428~Battle of Warsong Gulch~49~40~15350~=~i20558:3~H v
8429~Battle of Warsong Gulch~59~50~15350~=~i20558:3~H v
8430~Battle of Warsong Gulch~60~60~15350~=~i20558:3~H v
]],
["i509"] = [[
8791~The Fall of Ossirian~60~60~~15181~i21220~j i21220 w21504,21507,21505,21506
]],
["i529"] = [[
8105~The Battle for Arathi Basin!~55~50~14983~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15003=Farm Assaulted~A v r x8166,8167,8168
8114~Control Four Bases~60~60~14983~=~e~A v f509:3000
8115~Control Five Bases~60~60~14983~=~e~A v f509:42000 w20132
8120~The Battle for Arathi Basin!~55~50~15021~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15001=Stable Assaulted~H v r x8169,8170,8171
8121~Take Four Bases~60~60~15021~=~e~H v f510:3000
8122~Take Five Bases~60~60~15021~=~e~H v f510:42000 w20131
8166~The Battle for Arathi Basin!~45~40~14983~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15003=Farm Assaulted~A v r x8105,8167,8168
8167~The Battle for Arathi Basin!~35~30~14983~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15003=Farm Assaulted~A v r x8105,8166,8168
8168~The Battle for Arathi Basin!~25~20~14983~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15003=Farm Assaulted~A v r x8105,8166,8167
8169~The Battle for Arathi Basin!~45~40~15021~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15001=Stable Assaulted~H v r x8120,8170,8171
8170~The Battle for Arathi Basin!~35~30~15021~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15001=Stable Assaulted~H v r x8120,8169,8171
8171~The Battle for Arathi Basin!~25~20~15021~=~k15005=Mine Assaulted,k15004=Lumber Mill Assaulted,k15002=Blacksmith Assaulted,k15001=Stable Assaulted~H v r x8120,8169,8170
8260~Arathor Basic Care Package~34~25~15127~=~~A f509:3000 x8261,8262 w20233
8261~Arathor Standard Care Package~44~35~15127~=~~A f509:3000 x8260,8262 w20236
8262~Arathor Advanced Care Package~60~45~15127~=~~A f509:3000 x8260,8261 w20231
8263~Defiler's Basic Care Package~34~25~15126~=~~H f510:3000 x8264,8265 w20229
8264~Defiler's Standard Care Package~44~35~15126~=~~H f510:3000 x8263,8265 w20230
8265~Defiler's Advanced Care Package~60~45~15126~=~~H f510:3000 x8263,8264 w20228
8370~Conquering Arathi Basin~29~20~15350~=~i20559:3~H v
8374~Claiming Arathi Basin~29~20~15351~=~i20559:3~A v
8393~Claiming Arathi Basin~39~30~15351~=~i20559:3~A v
8394~Claiming Arathi Basin~49~40~15351~=~i20559:3~A v
8395~Claiming Arathi Basin~59~50~15351~=~i20559:3~A v
8396~Claiming Arathi Basin~60~60~15351~=~i20559:3~A v
8436~Conquering Arathi Basin~39~30~15350~=~i20559:3~H v
8437~Conquering Arathi Basin~49~40~15350~=~i20559:3~H v
8438~Conquering Arathi Basin~59~50~15350~=~i20559:3~H v
8439~Conquering Arathi Basin~60~60~15350~=~i20559:3~H v
]],
["i531"] = [[
8556~Signet of Unyielding Strength~60~60~15498~=~i20884,i20868:2,i20861:5,i20865:5~c1 j w21393
8557~Drape of Unyielding Strength~60~60~15500~=~i20885,i20867:2,i20864:5,i20860:5~c1 j w21394
8558~Sickle of Unyielding Strength~60~60~15499~=~i20886,i20873:2,i20862:5,i20858:5~c1 j w21392
8579~Mortal Champions~60~60~15503~=~i21229~j
8689~Shroud of Infinite Wisdom~60~60~15500~=~i20885,i20870:2,i20859:5,i20863:5~c16 j w21412
8690~Cloak of the Gathering Storm~60~60~15500~=~i20889,i20871:2,i20863:5,i20859:5~H c64 j w21400
8691~Drape of Vaulted Secrets~60~60~15500~=~i20885,i20873:2,i20858:5,i20862:5~c128 j w21415
8692~Cloak of Unending Life~60~60~15500~=~i20889,i20872:2,i20864:5,i20860:5~c1024 j w21409
8693~Cloak of Veiled Shadows~60~60~15500~=~i20885,i20866:2,i20861:5,i20865:5~c8 j w21406
8694~Shroud of Unspoken Names~60~60~15500~=~i20889,i20869:2,i20861:5,i20865:5~c256 j w21418
8695~Cape of Eternal Justice~60~60~15500~=~i20889,i20871:2,i20859:5,i20863:5~A c2 j w21397
8696~Cloak of the Unseen Path~60~60~15500~=~i20889,i20868:2,i20858:5,i20862:5~c4 j w21403
8697~Ring of Infinite Wisdom~60~60~15498~=~i20888,i20871:2,i20860:5,i20864:5~c16 j w21411
8698~Ring of the Gathering Storm~60~60~15498~=~i20884,i20872:2,i20860:5,i20864:5~H c64 j w21399
8699~Band of Vaulted Secrets~60~60~15498~=~i20884,i20866:2,i20859:5,i20863:5~c128 j w21414
8700~Band of Unending Life~60~60~15498~=~i20884,i20873:2,i20861:5,i20865:5~c1024 j w21408
8701~Band of Veiled Shadows~60~60~15498~=~i20888,i20867:2,i20858:5,i20862:5~c8 j w21405
8702~Ring of Unspoken Names~60~60~15498~=~i20888,i20870:2,i20858:5,i20862:5~c256 j w21417
8703~Ring of Eternal Justice~60~60~15498~=~i20884,i20872:2,i20860:5,i20864:5~A c2 j w21396
8704~Signet of the Unseen Path~60~60~15498~=~i20888,i20869:2,i20859:5,i20863:5~c4 j w21402
8705~Gavel of Infinite Wisdom~60~60~15499~=~i20890,i20868:2,i20861:5,i20865:5~c16 j w21410
8706~Hammer of the Gathering Storm~60~60~15499~=~i20886,i20869:2,i20861:5,i20865:5~H c64 j w21398
8707~Blade of Vaulted Secrets~60~60~15499~=~i20890,i20871:2,i20860:5,i20864:5~c128 j w21413
8708~Mace of Unending Life~60~60~15499~=~i20890,i20870:2,i20862:5,i20858:5~c1024 j w21407
8709~Dagger of Veiled Shadows~60~60~15499~=~i20886,i20872:2,i20859:5,i20863:5~c8 j w21404
8710~Kris of Unspoken Names~60~60~15499~=~i20890,i20867:2,i20859:5,i20863:5~c256 j w21416
8711~Blade of Eternal Justice~60~60~15499~=~i20886,i20869:2,i20861:5,i20865:5~A c2 j w21395
8712~Scythe of the Unseen Path~60~60~15499~=~i20886,i20866:2,i20860:5,i20864:5~c4 j w21401
8801~C'Thun's Legacy~60~60~~15379~i21221~i21221
8802~The Savior of Kalimdor~60~60~15379~15192~i21221~p8801 w21712,21710,21709
]],
["i533"] = [[
9033~Echoes of War~60~60~16115~=~k16145:8,k15976:3,k16021:5,k16168:5~j p9121,9122,9123
9120~The Fall of Kel'Thuzad~60~60~~16113~i22520~i22520 w23206,23207
9229~The Fate of Ramaladni~60~60~16112~=~i22708~j p9033
9230~Ramaladni's Icy Grasp~60~60~16112~=~i22682,i12361,i12360~j p9229 w22707
9232~The Only Song I Know...~60~60~16376~=~i22682:2,i7080:2,i12361:2~j p9033 w22700,22699,22702,22701
9233~Omarion's Handbook~60~60~~16376~i22719~j i22719
9234~Icebane Gauntlets~60~60~16376~=~i22682:5,i12359:12,i12360:2,i7080:2~j p9233 w22670
9235~Icebane Bracers~60~60~16376~=~i22682:4,i12359:12,i12360:2,i7080:2~j p9233 w22671
9236~Icebane Breastplate~60~60~16376~=~i22682:8,i12359:16,i12360:2,i7080:4~j f529:42000 p9233 w22669
9237~Glacial Cloak~60~60~16376~=~i22682:5,i14048:4,i7080:2,i14227:4~j f529:42000 p9233 w22658
9238~Glacial Wrists~60~60~16376~=~i22682:4,i14048:2,i7080:2,i14227:2~j p9233 w22655
9239~Glacial Gloves~60~60~16376~=~i22682:5,i14048:4,i7080:4,i14227:2~j p9233 w22654
9240~Glacial Vest~60~60~16376~=~i22682:8,i14048:8,i7080:6,i14227:4~j f529:42000 p9233 w22652
9241~Polar Bracers~60~60~16376~=~i22682:4,i12810:12,i7080:3,i15407:3~j p9233 w22663
9242~Polar Gloves~60~60~16376~=~i22682:5,i12810:12,i7080:3,i15407:3~j p9233 w22662
9243~Polar Tunic~60~60~16376~=~i22682:8,i12810:16,i7080:5,i15407:5~j f529:42000 p9233 w22661
9244~Icy Scale Bracers~60~60~16376~=~i22682:4,i15408:16,i7080:5,i15407:3~j p9233 w22665
9245~Icy Scale Gauntlets~60~60~16376~=~i22682:5,i15408:16,i7080:5,i15407:3~j p9233 w22666
9246~Icy Scale Breastplate~60~60~16376~=~i22682:8,i15408:24,i7080:7,i15407:5~j f529:42000 p9233 w22664
]],
}
D.ITEMS = [[
182~103
723~345,547,157
725~98,117,123
729~4158,4154,154
730~1418,1027,4820
731~157,454
732~115,114,36
735~46,515,735
737~o759
738~o50936
739~o50935
740~o50937
742~5881
743~o50982
750~69,299,704
752~38
769~3099,3100,1191
772~40,327,475
773~40,327,475
780~46,732
782~97,478
814~115,114,36
829~95,121,122
841~o290
884~3,210,570
910~o1560
915~594,598,619
921~o1562
929~2543,15814,15806
981~327
1006~330
1013~426,430,446
1015~3825,3823,3824
1019~116,473,474
1075~429,431,432
1080~428
1081~1822,2565,2563
1129~3,210,570
1130~217,539,569
1179~o3705,7287,9316
1206~9676
1221~441,14272
1256~285,735
1260~486
1261~436
1309~o32
1349~o119
1381~550
1467~422,544,545
1468~456,171,127
1519~587,588,595
1524~667,669,670
1528~o2724
1529~14229,12340,2602
1532~671
1598~202,531
1875~626
1894~623,624,625
1931~448
1946~511
1968~300
2004~808
2005~o57
2006~o58
2007~o52
2008~o54
2239~473
2251~2565,2563,2348
2296~345,547
2318~o106318
2319~o2850,o2852,o2855
2378~48,202,203
2447~o1618,o3724,1374
2449~o1619,o3726
2455~15812,15813,15810
2466~670,780
2476~690
2536~1161,1162,1163
2561~1210
2589~1245,1414,12658
2592~2112,12658,2517
2594~5848
2606~1184,1185,1195
2607~1178,1179,1180
2611~1009,1010,1011
2629~1160
2633~942,937,940
2634~o263,o264
2636~1165,1167,1393
2640~o271
2658~o35252
2659~o334
2660~o333
2661~o331
2667~o272
2671~1134,1135,1137
2676~o276,1397
2702~1418
2713~1225
2725~14488,815,814
2728~14492,873,2541
2730~14492,14488
2732~723
2734~1493,815,875
2735~14492,14487
2738~14492,14488,814
2740~14492,14488
2742~14492
2744~723
2745~14492,815,4459
2748~14488
2749~2541,14492,814
2750~815,1493
2751~723
2779~o321
2784~o2084
2794~3,48,202
2798~580,o2054,o2055
2828~1655
2829~1654
2830~1656
2831~1657
2833~o1165
2834~1674,1675,1941
2842~o106318,o2849,o2850
2843~2252,2253,2254
2846~o375
2855~1525,1526
2856~426,430,446
2858~1547,1548,1549
2859~1543,1544,1545
2872~1555
2874~639
2875~1535,1536,1537
2876~1553,1554
2885~1667
2886~1126,1125,1127
2909~1706,1707,1708
2924~2635,1400,1151
2925~1151,1400,1417
2926~1716
2939~1693,2476
2997~o2850,o2852,o2855
2998~o1166
3014~435,436,437
3082~1658
3083~1211,8503
3084~1211,8503
3110~1172,1173,1174
3155~o1571
3156~1779
3157~1782
3162~1520,1523
3163~1522
3164~1923,1766,1765
3172~7334,7333,4514
3173~3811,3810,2163
3174~574,3821,930
3183~1961
3218~1891,1894,1895
3236~1939,1940,1942
3253~1778,1797,12432
3254~1780,1781,12433
3255~o1594
3256~1953,1954
3257~1955,1956
3258~1767,1768,1908
3264~1512,1513
3265~1508,1509
3266~1506,1507,1667
3297~1988,1989
3317~1939,1940,1942
3337~1034,1035,1036
3339~2091
3340~o1610,o1667
3348~2089
3349~1031,1032,1033
3354~1912,1914,1915
3357~o2041,7607,2787
3397~1417
3404~5430,5429,5428
3405~o2740
3406~o2739
3407~o2741
3408~o2742
3409~2033,2034,2042
3411~1995,1996,1997
3412~1998,1999,2000
3418~o1673
3476~14280,2351,2354
3477~2348,2349,2350
3496~2384,2385,2406
3502~o1723
3505~2242,2243,2245
3509~2368,2369,2370
3510~2374,2375,2376
3514~522
3515~2120
3517~o1727
3550~2420
3551~2421
3552~2422
3553~2257
3554~2257
3564~o1736
3577~o2849,o2850,o2852
3601~2240,2241
3613~2332
3614~518
3615~813
3616~818
3617~397
3618~1259
3619~1159
3621~1971
3623~1947
3625~2091
3626~2306
3627~1388
3628~1663
3629~315
3630~1696
3631~345
3632~703
3633~334
3634~1972
3635~1753
3636~391
3637~639
3638~1353
3639~1364
3640~1666
3657~o1759
3658~2252,2253,2254
3659~o1760
3672~2320
3684~2417
3688~2414
3689~2411
3690~2412
3691~2413
3692~232,2244,2260
3693~2344,2345,2346
3703~2440
3704~2431
3706~o1765
3708~2248,2249,2250
3712~5432,6369,2505
3714~2271,2272,2358
3715~2359
3716~2374,2375,2376
3720~2248,2249,2251
3820~o2045,17070,17079
3829~2640,6527,7154
3838~684,1713
3839~772
3862~1557
3863~687
3864~2605
3876~728
3877~730
3879~729
3880~731
3897~1561,1562,1563
3900~o2068
3901~587,588,595
3904~1061
3905~1062
3906~o2891
3907~o2892
3908~o2893
3909~1059
3910~1561,1562,1563
3911~1551
3915~587,588,595
3916~667,669,670
3917~674,675,676
3918~688,689,690
3919~1557
3920~o2086
3921~o2087
3923~691
3924~2535
3925~2536
3926~2537
3930~680,723,679
3932~1492
3985~1493
4016~1488,1489,1490
4027~2545
4029~1907
4034~2624
4053~1150
4094~o58
4103~1559
4104~1152
4105~2635
4106~1096
4234~o2855,o2857,o4149
4278~o2653
4304~11373
4306~488,2517,8310
4338~1642,5467,10696
4371~o19019,o19020,6232
4389~1097,4260,677
4435~2572,2573,2574
4440~2590,2588,2591
4450~2583,2584,2585
4458~2612
4466~2607
4469~2611
4482~2714
4483~o2689
4484~o2691
4485~o2690
4487~o2707
4488~o2708
4489~o2709
4490~o2710
4492~o2712
4495~2587,2589,2586
4503~2552,2554,2556
4506~2588,2590,2591
4510~2783
4512~2559,2560
4513~2561
4515~2783
4516~2599
4517~2597
4518~2791
4519~2791
4520~2791
4521~o2714
4522~2555
4525~2793
4527~2570
4530~o2717
4531~o2718
4532~o2716
4551~2773
4589~2473,2347,2657
4610~o2743
4611~o2744
4612~2725,2726
4616~2739,2740,2744
4621~2745
4625~o2866
4626~2735
4627~92
4628~2736
4629~o2867
4630~2715,2906,2907
4631~o126260
4635~2932
4640~2944
4644~1060
4646~2417
4739~2955
4740~2955
4742~2961
4751~2962,2963
4752~2964
4753~2965
4755~o2907
4758~2958
4759~2955,2956,2957
4769~2969,2970,2971
4770~2952,2953
4801~2959
4802~3035
4803~2960
4804~2960,2959,2958
4805~3035
4806~3245,3246,3244
4807~2971,2970,2969
4808~o2910
4809~o2912
4819~3051
4841~3058
4848~2954,2966
4849~2954,2966
4859~3183
4862~3124,3281
4863~o3236
4864~o3237
4866~3205
4869~3203
4870~3119,3120,3128
4871~3195,3196,3197
4887~3103,3104,3105
4888~3106,3107,3108
4890~o3240
4891~3110,3231
4892~3121
4893~3241,3243,3415
4894~3244,3245,3246
4895~3238,3239,3240
4903~3204
4905~3281
4918~o3290
4926~o3238
5006~3392
5012~o3640
5017~3376,3377,3378
5018~3376,3377,3378
5019~3376,3377,3378
5022~3394
5025~3396
5026~3267,3268,3269
5030~3272,3273,3274
5038~o3646
5040~2557
5050~3445
5051~3444
5055~3256,5842
5056~o1617,o1619,o1620
5058~o3685,3250,3251
5061~o147557
5062~3254,3255,3256
5063~3438
5064~3276,3277,3278
5065~3278
5067~3452
5072~3435
5073~3434
5074~3436
5075~3263,3261,3260
5076~o3767
5077~o3768
5078~3385,3386,3393
5084~3467
5085~3258,3260,3261
5086~3242,3426,3466
5087~3244,3245,3246
5089~3471
5092~3458
5093~3456,3457
5094~3459
5096~3425
5097~3283,3286,9336
5098~3461
5099~3474
5102~3473
5103~3472
5104~3476
5138~3253
5143~3238,3239,3240
5164~3247,3249,3424
5166~1986
5167~o4406
5168~2030
5169~o4608
5170~2029,2030,2027
5179~3535
5203~3566
5204~2015,2017,2018
5221~2038
5233~1020,1021,1022
5234~o9630
5270~o11713
5271~o11714
5273~o12654,o13360,o13872
5334~3655
5336~2189,2190
5338~2212
5339~o13891
5348~2336
5352~2338,2339
5359~o13949,o176344
5360~2176,2177,2178
5366~3725,3727,3728
5382~3667
5383~3660
5385~2236,2231,2232
5386~2071,2237
5412~2185,2187
5413~2069,2070,2071
5414~2165,6788
5424~o17783
5437~o17282
5440~o18036
5442~4275
5445~3943,10559
5461~4619,10647
5463~3737,3739,3740
5464~o19022
5465~471,1781,1185
5469~2172,2322,2321
5481~3752,3754,3755
5490~3711,3712,3713
5493~o19015
5494~o19016
5508~3931
5520~o19877
5533~3664
5535~o19283
5536~o19284
5537~3986
5538~3984
5544~3987
5570~o19541
5582~4020
5583~4016,4017,4066
5584~4067
5585~4018,4019
5620~2244
5635~2091
5659~4036,4037,4038
5664~4028,4029,4030
5669~832
5675~4041,4042,4044
5686~4273
5689~o19596
5690~o19597
5691~o19598
5717~o19603
5718~o19602
5734~3988
5736~4202
5792~4421
5793~4421
5794~4139,4140,5937
5795~4142,4143,4144
5796~871,873,875
5797~2892,2893,2894
5798~o19868,o19869,o19870
5801~4538,4539
5803~740,741,742
5805~4280,4281,4282
5808~4011,4012,4013
5809~4107,4109,4110
5824~o142088
5825~4420,4421,4424
5830~4480
5831~4479
5832~4481
5834~o19904
5835~o19905
5836~o19906
5837~4548
5840~4323,4324
5841~4323,4324
5842~4113,4116,14427
5847~4359,4361,4362
5848~4154,4158
5852~o20691
5853~4130,4131,4132
5854~4130,4131,4132
5855~4130,4131,4132
5862~o20727
5869~o20807
5876~o20920
5879~4809,4810,4811
5880~o21277
5881~4832
5882~o20925
5883~4397
5884~4376,4378,4379
5897~o21530
5938~922,1088
5942~4401,4402,4403
5945~4841
5947~o21052
5952~4788,4789,4798
5959~4378,4414,4415
6037~o2852,o2855,o4096
6065~764,765,766
6066~5600
6067~4632,4633,4634
6069~o22245
6071~o22550
6072~5601
6073~5602
6079~4633,4635,4632
6080~768
6081~1081
6082~4686,4687
6083~o22246
6146~o24798
6166~2727,2728,2729
6168~1087
6169~1082,1087
6170~o28024
6175~o30854,o30855,o30856
6181~5243,5256,5259
6184~1088
6190~5622
6196~5477
6212~5710
6245~4716,4719
6246~4670,4671,4672
6247~4670,4671,4672
6248~4696,4697,4699
6249~4700
6250~4678,4681,4685
6251~4679,4682,4684
6252~4680,5760,14226
6257~5428,5429,5430
6258~5272,5274
6259~5260,5262
6281~1890
6283~o36738
6285~o37098
6288~o37099
6312~5682
6313~5683
6441~4674
6442~4718
6443~3630,3631,3632
6464~3638,3640
6486~3130,3131
6487~3101
6534~o58369
6535~o58595
6634~2953
6640~3102
6652~3199
6655~5893
6684~o68865
6753~946
6767~5643
6782~o85563
6785~o83763
6799~6113
6800~o85562
6805~6128
6808~o86492
6809~6133
6810~881
6838~1111,4040
6839~4031,4032
6840~6167
6841~6168
6844~205,206,533
6845~6170
6846~474
6847~6123
6848~o89634
6849~o89635
6887~o153470
6895~o91138
6912~3730,o93192
6914~4809
6915~3855
6930~1038,1057
6931~o92013
6952~1128,1196
6989~4670,4671,4672
6990~4676
6991~2760
6994~641
6997~o92423
7067~14464
7068~14461
7069~11578,11577,9377
7070~14457
7075~14464
7077~14461
7078~14461,12056,11988
7079~14457
7080~14457
7081~8667,14454,9397
7119~3250,3251,3252
7126~3999,4003,4004
7127~2269
7128~3752,3754,3755
7209~6494
7226~o102984
7227~o102985
7231~6497
7247~o105174
7249~o271
7266~o103628
7267~930,949
7270~4054
7274~o103664
7291~4668
7293~1867,1888,1889
7294~o103600
7306~6570
7308~o105175
7309~o103815
7343~o104564
7345~o104569
7346~o104574
7365~642
7376~o104575
7498~2323
7499~2207,2208
7500~2236
7566~o105169
7567~o105170
7568~o105171
7569~o105172
7666~4844,4845,4846
7669~o113757
7670~4854
7671~o125477
7672~2748
7675~6846
7812~5894
7846~2727,2728,2729
7847~2831,2829
7848~2735,2736,2791
7871~o121264
7906~334,435,436
7908~o123214
7910~10475,12396,12497
7923~7051
7972~11878,12262,10384
8009~4844,4845,4846
8026~o124388
8027~o124389
8047~o126049,o128293
8048~o126158
8052~4844,4845,4846
8053~7023
8073~o129127
8074~7288
8136~2166
8150~12057,14471,7135
8153~8216,8219
8165~o179501
8170~o179501
8173~6908
8244~7846
8344~7319
8363~2009
8391~5984,5985,8300
8392~5992,5993,8303
8393~5988,8301
8394~5990,5991,8302
8396~5982,8299
8428~5481
8431~o140911
8443~o140971
8463~950
8483~5615,5616,5617
8526~o141853
8548~7604
8564~o141931
8587~5458,5459,5460
8593~o144053
8623~5419,5420,5421
8683~o142076
8684~o142191
8704~2505,2639,2640
8705~5229,5232,5234
8723~7847
8831~o142140,o180165
8836~o142141,o176642
8846~o142145,o176637
8932~o176224,466,10387
8973~5292,5293,5295
9061~14224,8447
9153~o142477
9189~o144054
9234~7795
9237~5249,5251,5253
9238~7269
9244~o142181
9246~7883
9247~5331,5335,5332
9248~8136
9259~2639,2640,2641
9277~6231
9278~o142344
9299~7800
9308~6206,6207,6208
9309~6231,6206,6207
9322~2686
9326~6212
9369~5278,7997
9370~o143980
9371~5239
9460~7725,7726,7727
9523~5648,5649,5650
9589~5276,5278,5357
9590~7584
9591~2927,2928,2929
9592~2927,2928,2929
9738~3669
9739~3671
9740~3670
9741~3673
10420~7358
10438~o148499
10442~o148506
10446~8400
10454~5709
10458~5860,5861,5862
10459~8554
10467~8444
10509~5852,5850,5855
10511~5855,5853,5854
10538~o148516
10539~o148513
10540~o148514
10541~o148515
10551~5839,5840,5843
10552~5860,5861,5862
10556~o149036
10561~14224
10563~o149481
10564~o149480
10565~o149482
10566~o149483
10575~5846,5854
10593~5974,5975,5976
10598~6140
10599~6140
10600~6140
10621~5797
10639~o152094,1989
10640~1986
10641~o152095
10660~7272
10661~7795
10714~o152620,o152621,o152622
10715~o153123
10717~o153123
10718~o153123
10722~o153123
10753~7665
10754~7667
10755~7666
10819~o153239
10958~o154357
10999~9056
11018~o157936,6552,6554
11058~8977
11080~9176
11112~o161521
11113~o161526
11114~o161527
11116~6506,6505,6504
11119~o161557
11126~9017
11127~o164662
11129~8281,8905,8906
11143~o161752
11172~8956,8957,8958
11173~7138,7139
11179~o164910
11184~o164658,o164778
11185~o164659,o164779
11186~o164660,o164780
11188~o164661,o164781
11266~7032,7039,8981
11268~8983
11269~8905,8906,8907
11309~o165554
11313~9543
11315~6498,6499,6500
11316~6509,6510,6511
11318~8384,5226,5228
11370~o165658
11405~6146,6147,6148
11446~8889,8890,8891
11464~9033
11465~8983
11467~7055,9690,9694
11468~8889,8890,8891
11472~2926
11476~9622
11477~6505,6506,6507
11478~6514
11479~6513
11480~6516
11503~7100,7101,7104
11504~o166863
11513~o324,o1734,o2040
11514~o176636,o176637,o176638
11515~7086,7092,7093
11583~o171938
11668~10648
11674~7105,7106,7107
11723~9916
11724~o174728
11725~5856
11727~o173266
11818~5840,5844,5846
11829~6520,6521,9376
11830~9162,9163,9164
11831~9165,9166,9167
11834~6517,6518,6519
11837~6551,6552,6553
12191~o175165
12192~o175166
12207~7098,7099,7097
12219~9043,9044,9045
12237~2233,2235
12242~o175207
12289~o176189
12334~10198,o175324
12335~9237
12336~9196
12337~9568
12345~o175334
12352~o175382
12356~o175384
12358~o175385
12361~o175404,o177388,o324
12363~o180215,o175404,o177388
12366~7457,7458
12367~7459,7460
12383~o175407
12402~o175889
12411~o175487
12412~o175488
12444~7447,7448,7449
12467~o175565
12524~7452,7453,7454
12525~o175628,o175629
12530~o175588,o175606
12558~7452,7453,7454
12562~335,9197,9198
12607~10814
12638~o175802
12708~o175708
12732~o175928
12735~10414,10416,10417
12737~o175566
12740~o175949
12741~o175950
12753~10502,10488,10491
12765~o13949,o176344
12766~o13949,o176344
12768~o13949,o176344
12771~7438,7439,7440
12780~9568
12800~o180215,o324,o123848
12806~o175970
12811~10811,10418
12812~o176089
12822~7132
12829~10916
12840~1783,1784,1785
12842~10738
12884~10896
12894~o176145
12896~o175888
12897~o175891
12898~o175892
12899~o175893
12900~o176150
12938~o176213
12946~10992
12954~o176206
12955~o176207
12956~o176208
12957~o176209
13140~7118,7120,7114
13174~10381,10382,10405
13176~o176249
13180~o176224,o181085
13207~9517
13251~10440
13313~o176356
13352~9236
13448~o176485
13450~o176486
13451~o176487
13469~11023
13470~11022
13471~o176484
13536~o176634
13585~o176630
13626~10508
13702~o176753
13703~o176751,o176752
13725~10503
13815~6195,6196,7885
13850~o176785
13853~8603,8605
13872~o176793
14047~1756,3083,11390
14048~14479
14227~10596,10376
14256~9516,12396,11456
14395~11322,11324
14396~11322,11324
14540~11520
14544~3197,3198
14619~1783,1784,1785
14625~o177264
14679~o177287
15043~o177464
15408~o179501
15416~o179501
15750~13019
15767~12248
15785~12250
15847~o177747
15850~11897
15851~o177750
15852~3234,3236
15868~12337
15878~11562,11563
15879~9464
15881~4711,4712,4713
15884~o177789
15924~4686,4687,4711
16001~o177804
16002~o177805
16003~o177806
16190~12579
16192~11921
16205~o177926
16303~12678
16304~12677
16305~12676
16312~4036,4037,4038
16313~o178084
16314~o178085
16332~o178087
16408~12759
16581~o178104,o178105,o178106
16602~o178144
16663~10363
16666~10363
16668~10440
16670~9196
16671~10413,10412,11043
16672~9816
16673~9266,10083,9693
16674~10363
16675~10437
16676~9237
16678~10440
16679~9568
16680~9241,10366,9260
16681~10407,10406
16682~10558
16683~10372
16684~11261
16685~10425,9239,10422
16687~10440
16688~10363
16689~10508
16690~10363
16691~10438
16692~10811
16694~10440
16696~9818,9240,9263
16697~10423,10420
16699~10440
16700~10363
16701~10503
16702~10477,10398,10400
16703~9817,9269,9263
16704~10436
16705~10901
16706~10363
16708~10997
16709~10440
16710~10472,10505,10488
16711~11622
16712~9236
16713~10318
16714~10464,10426,10463
16715~10596
16716~11257,10507,10500
16717~10516,9268,9096
16719~10440
16721~10363
16722~10504,10487,10486
16723~10408,10409,10424
16726~10363
16728~10440
16729~10430
16730~10363
16732~10440
16735~10319,9267,9260
16736~10414,10417,10416
16743~3743,3745,3746
16744~o178195
16745~o178204
16762~o177964
16784~o178184,o178185,o178186
16786~9096,9568,10083
16790~4802
16869~10664
16870~12900
16871~8197
16872~12899
16885~10987
17008~4421
17009~12865
17203~11988
17322~9816
17329~12118
17330~12098
17331~12259
17332~12264
17422~10981,10982,10986
17662~13602
17684~11688,11790,11791
17702~13282
17703~12236
17756~11777,11778
17849~o179024
17850~o179025
18206~10981,10986,10987
18207~10981,10990,11600
18240~o179499
18250~14321,14323,14325
18261~14354
18299~13280
18335~11388,10502,10503
18336~o179545
18356~o179548
18357~o179548
18358~o179548
18359~o179548
18360~o179548
18361~o179548
18362~o179548
18363~o179548
18364~o179548
18401~o179548
18412~o179553
18422~10184
18423~10184
18426~14327
18562~13996
18563~12056
18564~12057
18590~7450,7451,7452
18603~11451,11452,11453
18604~7461,7462,7463
18622~9862
18623~6011
18624~6200,6201,6202
18625~14467
18703~o179703
18704~6109
18705~10184
18719~14523
18792~10488,11458
18922~o179826
18946~14621
18947~5296,5297,5299
18958~5461,5462
18959~5840
18960~8566
18961~5244,5245,5246
18962~14661
19023~7977
19025~2659
19033~o179908
19064~10802
19069~o179915
19070~o179914
19071~o179922
19716~11380,11382,14507
19717~11380,11382,14507
19718~11380,11382,14507
19719~11380,11382,14507
19720~11380,11382,14507
19721~11380,11382,14507
19722~11380,11382
19723~11380,11382
19724~11380,11382
19775~6188
19802~14834
20017~8761
20019~5719
20022~5719
20023~6377,6378,6379
20025~5719
20027~8761
20028~6198,6199
20029~6195
20085~5719
20087~6347,6348
20310~4663,4664,4665
20373~11735
20374~11736
20375~11737
20376~11738
20377~11739
20378~o180436,o180501
20379~o180435
20383~12017
20384~11698,11721,11722
20385~15196
20394~15200
20395~11803
20396~11804
20404~15308
20457~11698,11721,11722
20458~11725,11726,11727
20459~11730,11731,11732
20461~11734,11730,11726
20466~15202
20519~7855,7856,7857
20520~10502,10505,10507
20606~5713,5716
20607~5715,5717
20608~5712,5714
20610~1809,1822
20611~1809,1815
20613~7149,7138,7139
20614~7092
20741~7157,7156,7158
20742~7441,10916,7442
20858~15229,15230,15233
20859~15229,15230,15233
20860~15229,15230,15233
20861~15229,15230,15233
20862~15229,15230,15233
20863~15229,15230,15233
20864~15229,15230,15233
20865~15229,15230,15233
20866~15335,o180691
20867~o180691
20868~15335,o180691
20869~15335,o180691
20870~15335,o180691
20871~15335,o180691
20872~15335,o180691
20873~15335,o180691
20884~15369
20885~15341,15348
20886~15339,15340
20888~15369
20889~15341,15348
20890~15339,15340
20951~11658,11659,11661
21024~12801,12802,12800
21027~12803
21146~12477,12478,12479
21147~12474,12475,12476
21148~5317,5319,5320
21211~2251,4846,5856
21220~15339
21221~15727
21229~15263,15275,15276
21928~7430,7431,7432
21935~8538,8539,8540
21936~7523,7524
21937~12178,12179
21938~16043
21982~9196,9197,9198
21987~9017
21988~9816
22094~o181053
22138~9044,9045,9097
22201~o179565
22216~14507
22217~15348
22224~11470,11471,11472
22226~11730,11731,11732
22227~7428,7429
22228~9448
22229~7071,7072,7075
22338~o181098
22381~11735,11736,11737
22434~o164958
22435~6551,6552,6553
22520~15990
22525~16184,11551,10412
22526~10826,10393,10432
22527~14478,8278,14454
22528~7029,8977,7025
22529~12258,6512,6509
22682~o181287
22708~15974,15975,15976
22733~15990
22734~15727
22892~16422,16423,16437
23250~8408
]]
D.NPCS = [=[
3~Flesh Eater~58DOr:
6~Kobold Vermin~3;xO(9
36~Harvest Golem~:8fQe*:8/SJ/
38~Defias Thug~3;BNaJ
40~Kobold Miner~39dOd03;/N.J
46~Murloc Forager~3;LLiA3:uLj;
48~Skeletal Warrior~57&LS7
69~Timber Wolf~3;xO6@3;]NsG
80~Kobold Laborer~3<BO+8
92~Rock Elemental~2?CHL?(A+J%2
95~Defias Smuggler~:9KRUI:8RRPI
97~Riverpaw Runt~394PlG3;aMZ@
98~Riverpaw Taskmaster~:6bQ>I
103~Garrick Padfoot~3;@NI#
114~Harvest Watcher~:7tS08:9FR12:8rQ{1
115~Harvest Reaper~:7GQ4;
116~Defias Bandit~3:kPsH39eKz+
117~Riverpaw Gnoll~39qQiJ:9WRnJ
118~Prowler~39aL`I3;hM4E3:[LiJ
121~Defias Pathstalker~:6fS8?:6ZR49
122~Defias Highwayman~:6CS2C:6WR,E:7SQJ#
123~Riverpaw Mongrel~:7oSkC:76Sr@
126~Murloc Coastrunner~::(Re@3:*Qu9
127~Murloc Tidehunter~:60SK,:6kT'8
154~Greater Fleshripper~:7oQB::7DQP<
157~Goretusk~:8/RhH:88QM5
171~Murloc Warrior~:8rSxI:8%T2,:9LSG&
196~Eagan Peltskinner~3;fO*#
197~Marshal McBride~3;_O*#
198~Khelden Bremen~3;jO%#
202~Skeletal Horror~57OLL058#P)D58&PJ1
203~Skeletal Mage~57$LR9
205~Nightbane Dark Runner~56{MIA584MZG57qMG<
206~Nightbane Vile Fang~57#Ly456[MV+
210~Bone Chewer~58OOp>38hP3)
213~Starving Dire Wolf~38vO:J38nO}H39+Nc;
217~Venom Web Spider~57+PD358,P]=
232~Farmer Ray~.NbOL#
233~Farmer Saldean~:8xQk#
234~Gryan Stoutmantle~:8+Qi#
235~Salma Saldean~:8|Qh#
237~Farmer Furlbrow~:9UQO#
238~Verna Furlbrow~:9TQO#
239~Grimbooze Thunderbrew~:6FRa#
240~Marshal Dughan~3:HOZ#
241~Remy "Two Times"~3:BOZ#
244~Ma Stonefield~39LP3#
246~"Auntie" Bernice Stonefield~39MP5#
247~Billy Maclure~39FOS#
248~Gramma Stonefield~39OP2#
251~Maybell Maclure~394OS#
252~Tommy Joe Stonefield~39EPU#
253~William Pestle~3:IOQ#
257~Kobold Worker~3<'O.E
261~Guard Thomas~3:+M1#
263~Lord Ello Ebonlocke~58#L|#
264~Commander Althea Ebonlocke~57|Lt#
265~Madame Eva~58'Lg#
266~Wiley the Black~7:xJa#
267~Clerk Daltry~57|Ly#
268~Sirra Von'Indi~57yLy#
270~Councilman Millstipe~57yL|#
272~Chef Grual~58-Lr#
273~Tavernkeep Smitts~58*Lr#
276~Viktori Prism'Antras~57xLQ#
278~Sara Timberlain~3:;Lf#
279~Morgan Pestle~K;hPo#
285~Murloc~3:DNZJ
288~Jitters~57YP4#
289~Abercrombie~58XOZ#
294~Marshal Haggard~3:8LA#
295~Innkeeper Farley~3:HON#
297~Caretaker Folsom~K;mQ]#
299~Young Wolf~3;`O9C3:gOSA
300~Zzarc' Vul~86XO*-
302~Blind Mary~57OLE#
311~Sven Yorgen~58OPo#
313~Theocritus~3:6Mn#
315~Stalvan Mistmantle~58GL_#
327~Goldtooth~39kO^#
328~Zaldimar Wefhellt~3:GOR#
330~Princess~39eMO#
332~Master Mathias Shaw~K;qP9#
334~Gath'Ilzogg~7:XHY#
335~Singe~7:XHX#
338~Mazen Mac'Nadir~K;iQ<#
341~Foreman Oslow~7:nJG#
342~Martie Jainrose~7:uJu#
343~Chef Breanna~7:|Jq#
344~Magistrate Solomon~7:zJQ#
345~Bellygrub~7:lK5#
346~Barkeep Daniels~7:|Ja#
349~Corporal Keeshan~7;}JX#
352~Dungar Longdrink~K;mPS#
375~Priestess Anetta~3;iO$#
376~High Priestess Laurena~K<SQC#
377~Priestess Josetta~3:IOR#
379~Darcy~7:{J`#
381~Dockmaster Baren~7:rJZ#
382~Marshal Marris~7:mJA#
391~Old Murk-Eye~:6[Sr#
392~Captain Grayson~:6,Sm#
397~Morganth~7:lH+#
415~Verner Osgood~7:rJL#
422~Murloc Flesheater~7:HI/37:jIx<
423~Redridge Mongrel~7:DK5079dJK37:)It1
424~Redridge Poacher~79gJI87:+It*
426~Redridge Brute~7;CJ(.7;7Jt3
428~Dire Condor~7;;I_B7;#I:0
429~Shadowhide Darkweaver~7:gH(?7;;H;:
430~Redridge Mystic~7;KJcE7;UJ;I7;9J)5
431~Shadowhide Slayer~7:`H&:7;<H<:
432~Shadowhide Brute~7;,H0A
435~Blackrock Champion~7<%JQD
436~Blackrock Shadowcaster~7:YH`E
437~Blackrock Renegade~7:4H767;tIt8
441~Black Dragon Whelp~7:*J=J99xI6H
446~Redridge Basher~7;^JyJ7;PJL:
448~Hogger~393Pn9
449~Defias Knuckleduster~:6_S<A:6LR<A:7PQJ$
454~Young Goretusk~:8ER%J:9OR,E
456~Murloc Minor Oracle~:9cSP/::&Rn:
459~Drusilla La Salle~3;ZO$#
460~Alamar Grimm~0B#P?#
461~Demisette Cloyce~K;OQh#
464~Guard Parker~7:+K7#
466~General Marcus Jonathan~K;TPY#
467~The Defias Traitor~:8+Qn#
469~Lieutenant Doren~86BN}#
471~Mother Fang~3;AN)#
473~Morgan the Collector~39_ME#
474~Defias Rogue Wizard~3;.M0F3:^P[-
475~Kobold Tunneler~39YOpC
478~Riverpaw Outrunner~394PlG3;aMZ@
482~Elling Trias~K;iPe#
486~Tharil'zun~7:NHY#
488~Protector Weaver~:8,Qd#
491~Quartermaster Lewis~:8-Qd#
504~Defias Trapper~:8lSb+:82RC::8XRNF
511~Insane Ghoul~56|LK#
514~Smith Argus~3:JO^#
515~Murloc Raider~3:)Qx5
517~Murloc Oracle~:7^T)?:6mT'7:62SP,
518~Yowler~7;cJ[#
522~Mor'Ladim~58CP>#
523~Thor~:7nQg#
531~Skeletal Fiend~58,Oy458'PB1
533~Nightbane Shadow Weaver~57'MJA584MPA58_Mg6
539~Pygmy Venom Web Spider~57cPbE590M0H580Pk,
544~Murloc Nightcrawler~7:NH&'
545~Murloc Tidecaller~7:aI637:nI|;
547~Great Goretusk~79}JSI7:qK,A
550~Defias Messenger~:6zR^#
565~Rabid Dire Wolf~38gP;I38pO)D
569~Green Recluse~38}MmA58zM2>
570~Brain Eater~38aOvG
574~Naraxis~57yL-#
576~Watcher Ladimore~57yLq#
580~Redridge Drudger~7;iK%@
587~Bloodscalp Warrior~855OV584cP10
588~Bloodscalp Scout~85TPjJ
589~Defias Pillager~:6}Rg;:7`S;I:80Sj@
590~Defias Looter~:6}Rg::7`SAI:8/Sj;
594~Defias Henchman~:6_Rm8
595~Bloodscalp Hunter~85ZPfJ85PQ0.
598~Defias Miner~`####@
604~Plague Spreader~58ROoG58PP=*86JN_$
619~Defias Conjurer~:6YRt5
623~Skeletal Miner~:6>Rx/
624~Undead Excavator~:6>Rx/
625~Undead Dynamiter~:6>Rx/
626~Foreman Thistlenettle~:6<Rr#
633~Elaine Carevin~57uLj#
639~Edwin VanCleef~`#####
641~Goblin Woodcarver~`####9
642~Sneed's Shredder~`#####
656~Wilder Thistlenettle~K<[PU#
658~Sten Stoutarm~0A]P3#
661~Jonathan Carevin~57tLj#
663~Calor~57yLh#
667~Skullsplitter Warrior~83WMnI82uMbH
669~Skullsplitter Hunter~82VMvH82zMk1
670~Skullsplitter Witch Doctor~82^M}0
671~Bloodscalp Headhunter~85bQ*B
674~Venture Co. Strip Miner~82PNN@
675~Venture Co. Foreman~82YNK#
676~Venture Co. Surveyor~82FNM3
677~Venture Co. Tinkerer~82ONL9
679~Mosh'Ogg Shaman~83uM3<
680~Mosh'Ogg Lord~84&Lw-83`M6#
681~Young Stranglethorn Tiger~85[OaF85=O#D85iN`+
682~Stranglethorn Tiger~85WP4I85:MiF85/P1>
683~Young Panther~85ONJ>85vO#@85?O:F
684~Shadowmaw Panther~84RMLI833O2J83'NYE
685~Stranglethorn Raptor~85,PcG
686~Lashtail Raptor~84bNw684IOvD840NyJ
687~Jungle Stalker~82WP$D82CPFD81uQ%I
688~Stone Maw Basilisk~86#OMF86GP$#
689~Crystal Spine Basilisk~84{Pu?55wMVD
690~Cold Eye Basilisk~82oP@D82cO5?
691~Lesser Water Elemental~84IQH<
703~Lieutenant Fangore~7;5H+#
704~Ragged Timber Wolf~0A<PHJ0A+Pp/
706~Frostmane Troll Whelp~0@|PAG0A.Q'?
707~Rockjaw Trogg~0A=P*A0AGP}H
708~Small Crag Boar~0A_Q(I0AaPS?
713~Balir Frosthammer~0A]P5#
714~Talin Keeneye~0A[P|#
715~Hemet Nesingwary~85YO@#
716~Barnil Stonepot~85]O@#
717~Ajeck Rouack~85[OA#
718~Sir S. J. Erlgadin~85]OA#
723~Mosh'Ogg Butcher~83dM?#
724~Burly Rockjaw Trogg~0AMP`I0A=P,@0AGQ0D
728~Bhag'thera~84CMB#
729~Sin'Dall~84|Om#
730~Tethis~82OPA/82ROs#
731~King Bangalash~83;N{#
732~Murloc Lurker~3;LLiA3:uLj;
733~Sergeant Yohwa~86?N}#
735~Murloc Streamrunner~3:FNlA3:INH8
736~Panther~85WP4I85:MiF85/P1>
737~Kebok~8/APU#
738~Private Thorsen~86>N}#
739~Brother Nimetz~86=O$#
740~Adolescent Whelp~47wIi7
741~Dreaming Whelp~48%In;
742~Green Wyrmkin~98=GK#97sG.#
747~Marsh Murloc~97,F1A
750~Marsh Inkspewer~97oEhC97@F%E97;G5?
751~Marsh Flesheater~971G=E98>Ea%96gFp'
752~Marsh Oracle~971GB798-E`;
764~Swampwalker~98jIh598oH#G
765~Swampwalker Elder~98{Iw+
766~Tangled Horror~98xJ#098hGN=
767~Swamp Jaguar~98gHUI98bI5B98#I85
768~Shadow Panther~79bFw)98|F%3
770~Corporal Kaleb~86?O&#
772~Stranglethorn Tigress~84RMLI833O2J
773~Krazek~8/@PU#
780~Skullsplitter Mystic~83WMnI82uMbH
781~Skullsplitter Headhunter~82RM_<82@N5#
783~Skullsplitter Berserker~82KM_282HN3+
785~Skeletal Warder~58OPA>
786~Grelin Whitebeard~0A>Pc#
787~Skeletal Healer~58FPBE
808~Grik'nir the Cold~0@|P-#
813~Colonel Kurzen~56:M>#
814~Sergeant Malthus~56+Ma#
815~Bookie Herod~85iN'7
818~Mai'Zoth~84$Ls#
820~Scout Riell~:8,Qg#
821~Captain Danuvin~:8+Qh#
822~Young Forest Bear~39jO=G3:PMUF3:QLtH
823~Deputy Willem~3;XO0#
832~Dust Devil~:9HS%#:8gSG#
836~Durnan Furcutter~0A}P>#
837~Branstock Khalder~0A}P@#
840~Watcher Backus~58*Lm#
858~Sorrow Spinner~99$HTA98KI/I97|I86
859~Guard Berton~7:tJb#
871~Saltscale Warrior~84DPg=
873~Saltscale Oracle~84BPs,
875~Saltscale Tide Lord~84@Pp&
878~Scout Galiaan~:7mQy#
881~Surena Caledon~39^ME#
888~Watcher Dodds~572NX#
893~Lars~58RPo#
895~Thorgas Grimson~0AvP:#
900~Bailiff Conacher~7:{JR#
903~Guard Howe~7:RJJ#
911~Llane Beshere~3;[N|#
912~Thran Khorman~0AwP=#
913~Lyria Du Lac~3:IOb#
915~Jorik Kerridan~3;gN|#
916~Solm Hargrin~0AuPB#
917~Keryn Sylvius~3:HON#
920~Nightbane Tainted One~56fLs.56VMT/
922~Silt Crawler~99aF>H99vF`,
925~Brother Sammuel~3;]N{#
926~Bromos Grummner~0ApP=#
927~Brother Wilhelm~3:GOb#
928~Lord Grayson Shadowbreaker~K<FQG#
930~Black Widow Hatchling~57nOOI58JOB8
937~Kurzen Jungle Fighter~85aN'G
938~Kurzen Commando~85tMs>
939~Kurzen Elite~55xMT>
940~Kurzen Medicine Man~85`N)E
941~Kurzen Headshrinker~55wM`4
942~Kurzen Witch Doctor~55|MS<
944~Marryk Nurribit~0A}P?#
946~Frostmane Novice~0@tP550CpL3#
949~Carrion Recluse~582P/H
950~Swamp Talker~)7)G?#
951~Brother Paxton~3;eO&#
952~Brother Neals~3;`O'#
963~Deputy Rainer~39{P}#
978~Kurzen Subchief~56/MF3
986~Haromm~98,H'#
988~Kartosh~983H%#
1007~Mosshide Gnoll~;F?HtB;F*IM2;FkHgA
1008~Mosshide Mongrel~;F@Hu@;F|HpF
1009~Mosshide Mistweaver~;G+Hz$;H^JH,
1010~Mosshide Fenrunner~;HWJN6;G2HsE
1011~Mosshide Trapper~;HWKeE;H_J`E
1020~Mottled Raptor~;GdLAI;H#Ku=;G-LMC
1021~Mottled Screecher~;GKLDE;GxKp)
1022~Mottled Scytheclaw~;GeKGE
1023~Mottled Razormaw~;GfKN5
1024~Bluegill Murloc~;H6M5H;H6Lj/
1027~Bluegill Warrior~;I3MCE;HhM)H
1031~Crimson Ooze~;I1JP)
1032~Black Ooze~;I)JOI;HqIAD
1033~Monstrous Ooze~;I1JR);GzHFC
1034~Dragonmaw Raider~;GuJBJ;H)JeE
1035~Dragonmaw Swamprunner~;GlJ#:;GqK(%
1036~Dragonmaw Centurion~;GCIb+;GpJ&#
1038~Dragonmaw Shadowwarder~;GBIb+;GnJ%#
1040~Fen Creeper~;HvLbI;H]K,?;H@IZ7
1051~Dark Iron Dwarf~;I]J10;I0I&I
1052~Dark Iron Saboteur~;I^J71;I&Hs=;J3Iu#
1053~Dark Iron Tunneler~;I]J<6;I.H|3
1054~Dark Iron Demolitionist~;I[J;4;I&Hu:
1057~Dragonmaw Bonewarder~;GgJ(G;G}JF.
1059~Ana'thek the Cruel~82DN,#
1060~Mogh the Undying~82KMZ#
1061~Gan'zulah~85qQ(#
1062~Nezzliok the Dire~85eQ'#
1068~Gorn~(@aJ`#
1070~Deputy Feldon~7:LJM#
1071~Longbraid the Grim~;IUJ##
1073~Ashlan Stonesmirk~;IUI|#
1074~Motley Garmason~;IUJ$#
1075~Rhag Garmason~;IUI}#
1076~Merrin Rockweaver~;GMK##
1077~Prospector Whelgar~;GMK$#
1078~Ormer Ironbraid~;GUK)#
1081~Mire Lord~49#J7#
1082~Sawtooth Crocolisk~98uGOF98>GaI
1084~Young Sawtooth Crocolisk~98oHvC98LI8I98sHK-
1085~Elder Stranglethorn Tiger~84sOaJ
1087~Sawtooth Snapper~997FKJ96dFLJ
1088~Monstrous Crawler~98zEg.97xEe>
1089~Mountaineer Cobbleflint~6BNI_#
1090~Mountaineer Wallbang~6BIIW#
1091~Mountaineer Gravelgaw~(BBIV#
1092~Captain Rugelfuss~6BLIX#
1093~Chief Engineer Hinderweir VII~6DvH4#
1096~Venture Co. Geologist~84oN4H85vPB1
1097~Venture Co. Mechanic~84qNB-85vP@#
1105~Jern Hornhelm~6CSHf#
1110~Skeletal Raider~58HP?8
1111~Leech Stalker~;FhIUJ;FtJ4A
1115~Rockjaw Skullthumper~0BSKuI0C$KX<
1117~Rockjaw Bonesnapper~0C#K]F0BMJy@
1123~Frostmane Headhunter~0C(PxI
1125~Crag Boar~0B.NQI0BdN]H
1126~Large Crag Boar~0C4O<A0CIN:@
1127~Elder Crag Boar~0D<OGG0ClPAI0BTM*J
1128~Young Black Bear~0C8NYH0BGO*8
1134~Young Wendigo~0BmNl+0CBO,1
1135~Wendigo~0C8NuI
1137~Edan the Howler~0CDO3#0C7No#
1139~Magistrate Bluntnose~6C_Ht#
1141~Angus Stern~K;;Q<#
1142~Mosh'Ogg Brute~83fO.?
1144~Mosh'Ogg Witch Doctor~83fO.?
1150~River Crocolisk~85HNa?85kOOC
1151~Saltwater Crocolisk~84zQ:584ePQ8
1152~Snapjaw Crocolisk~84{NTD84QNXF
1154~Marek Ironheart~6BzF##
1156~Vyrin Swiftwind~6BqF##
1157~Cursed Sailor~;HoM?+
1158~Cursed Marine~;I2M8H
1159~First Mate Snellig~;HnM?#
1160~Captain Halyndor~;I7M1#
1161~Stonesplinter Trogg~6BII&@6CFID>
1162~Stonesplinter Scout~6BGH}A6C6IDB
1163~Stonesplinter Skullthumper~(A}Hq>(B$I<36DOH$;
1164~Stonesplinter Bonesnapper~(AeHo>6DLGi2
1165~Stonesplinter Geomancer~6BsFd?
1166~Stonesplinter Seer~(A}HsI(B&I;36DPH$?
1167~Stonesplinter Digger~6BnFdA
1172~Tunnel Rat Vermin~6D6IP96D_HbI
1173~Tunnel Rat Scout~6D:IL56DSHh9
1174~Tunnel Rat Geomancer~6DPHn6
1178~Mo'grosh Ogre~6DNFfG6DRG-+
1179~Mo'grosh Enforcer~6DNFeC6DqF?.
1180~Mo'grosh Brute~6DoF<4
1182~Brother Anton~AOwR6#
1184~Cliff Lurker~6C=G(G6BOH&3
1185~Wood Lurker~6CxF=>
1187~Daryl the Youngling~6BlEu#
1191~Mangy Mountain Boar~6C%G4G6CNG+,
1192~Elder Mountain Boar~6CtG.B6CVFE8
1194~Mountain Buzzard~6BPFCH6C%F;>
1195~Forest Lurker~6DbI686CTI4>
1196~Ice Claw Bear~0DVO[20CnP/B0CaO@J
1197~Stonesplinter Shaman~(AeHm>6DJGf0
1200~Morbent Fel~58QP<#
1201~Snow Leopard~0BVLmI0D7OVJ6D2Jc@
1205~Grawmug~(AjHs#
1206~Gnasher~(AhHt#
1207~Brawler~(AiHt#
1210~Chok'sul~6DrF/#
1211~Leper Gnome~0CePaJ0D2PM1
1212~Bishop Farthing~K<OQB#
1217~Glorin Steelbrow~;FzMZ#
1225~Ol' Sooty~6BsHb#
1226~Maxan Anvol~0C%N;#
1228~Magis Sparkmantle~0C&N:#
1229~Granis Swiftaxe~0B}N;#
1231~Grif Wildheart~0BzNJ#
1232~Azar Stronghammer~0C&N9#
1234~Hogral Bakkan~0B}N9#
1239~First Mate Fitzsimmons~;G%MW#
1242~Karl Boran~;G+Mm#
1243~Hegnar Rumbleshot~0B*O##
1244~Rethiel the Greenwarden~;H5IG#
1245~Kogan Forgestone~0C(NO#
1252~Senir Whitebeard~0BuNA#
1254~Foreman Stonebrow~0BeKt#
1259~Gobbler~;H8Lw#
1265~Rudra Amberstill~0C4LT#
1266~Tundra MacGrann~0C(O`#
1267~Ragnar Thunderbrew~0C$N@#
1268~Ozzie Togglevolt~0C7NI#
1269~Razzle Sprysprocket~0C7NJ#
1274~Senator Barin Redstone~MDZM2#
1284~Archbishop Benedictus~K<PQA#
1309~Wynne Larson~K;RQ;#
1323~Osric Strang~K<-P=#
1340~Mountaineer Kadrell~6CQHw#
1342~Mountaineer Rockgar~6E'IL#
1343~Mountaineer Stormpike~6DeIP#
1344~Prospector Ironband~6BkF|#
1345~Magmar Fellhew~6BgG&#
1353~Sarltooth~;GQKR#
1356~Prospector Stormpike~ME1LT#
1364~Balgaras the Foul~;I#Hu;;I]J:/
1365~Goli Krumn~MDXM@#
1374~Rejold Barleybrew~0COP0#
1375~Marleth Barleybrew~0CQP0#
1376~Beldin Steelgrill~0C9Mx#
1377~Pilot Stonegear~0C<N%#
1378~Pilot Bellowfiz~0C>N'#
1379~Miran~6B]Gm#
1388~Vagash~0CMLY#
1393~Berserk Trogg~6BrFg7
1397~Frostmane Seer~0D:Nq20CWNw5
1400~Wetlands Crocolisk~;HvKBF;H[JfH
1414~Lisan Pierce~K;MQC#
1416~Grimand Elmore~K<mP{#
1417~Young Wetlands Crocolisk~;GjLoJ;F<H]J
1418~Bluegill Raider~;F_MQI;I_L2D
1422~Corporal Sethman~86>O&#
1427~Harlan Bagley~K;wPr#
1428~Rema Schneider~K;xQ&#
1429~Thurman Schneider~K;SQ9#
1431~Suzetta Gallina~K;cPy#
1432~Renato Gallina~K;jPm#
1435~Zardeth of the Black Claw~K;NQe#
1439~Lord Baurles K. Wishock~K<HP;#
1440~Milton Sheaf~K<uP>#
1442~Helgrum the Swift~984H)#
1443~Fel'zerul~985H)#
1444~Brother Kristoff~K<<Q0#
1470~Ghak Healtouch~6CLHg#
1488~Zanzil Zombie~81/Ng?81hOM)
1489~Zanzil Hunter~81bOP#81)Nl#
1490~Zanzil Witch Doctor~811Nj581gOJ#
1492~Gorlash~80&O0#
1493~Mok'rash~8/mQ*#
1495~Deathguard Linnea~*SxOZ#
1496~Deathguard Dillinger~*TSPB#
1497~Gunther Arcanus~*U2OA#
1498~Bethor Iceshard~PSDOX#
1499~Magistrate Sevren~*TVP&#
1500~Coleman Farthing~*TMO}#
1501~Mindless Zombie~*SeRv>
1502~Wretched Zombie~*ShRs@
1504~Young Night Web Spider~*T-S@;
1505~Night Web Spider~*S|Sc8
1506~Scarlet Convert~*SJRIG
1507~Scarlet Initiate~*SJRIG
1508~Young Scavenger~*SoS.G*SKRm+
1509~Ragged Scavenger~*SsRTJ
1512~Duskbat~*SgS8G*S<RjH
1513~Mangy Duskbat~*SxRVD*STRc+
1515~Executor Zygand~*TQP,#
1518~Apothecary Johaan~*TMP6#
1519~Deathguard Simmer~*TBR*#
1520~Rattlecage Soldier~*U*Q@I*UOQM?
1521~Gretchen Dedmar~*TKO{#
1522~Darkeye Bonecaster~*UcQEJ*U>QXB
1523~Cracked Skull Soldier~*UiQDI*UxQfH
1525~Rotting Dead~*T6PnA*TcPfJ
1526~Ravaged Corpse~*TVPqH*T)PoA
1529~Bleeding Horror~*SuNR>
1530~Rotting Ancestor~*V(P{H
1532~Wandering Spirit~*SyNS=
1534~Wailing Ancestor~*V*PuB
1535~Scarlet Warrior~*TjR{G
1536~Scarlet Missionary~*SKQ+A*S]Q_8
1537~Scarlet Zealot~*SMP{G*U,ML5*T8N6G
1538~Scarlet Friar~*T8N8G*U)ML/*V;N6*
1543~Vile Fin Puddlejumper~*V-P6>*T}S1-
1544~Vile Fin Minor Oracle~*V)P$J*U&S+C
1545~Vile Fin Muckdweller~*V(OTH*V6NoH
1547~Decrepit Darkhound~*U)R5J*U7OsH
1548~Cursed Darkhound~*UqO6J*SrPB?
1549~Ravenous Darkhound~*TzMKJ*TwMvG
1551~Ironjaw Basilisk~82-N;8
1553~Greater Duskbat~*T?OTH*T8Q`I
1554~Vampiric Duskbat~*S8N7J*UaNwJ
1555~Vicious Night Web Spider~*TRMNG*T9MiD
1557~Elder Mistvale Gorilla~80EOaH81#Or6
1559~King Mukla~8.bNW#
1560~Yvette Farthing~*TLP##
1561~Bloodsail Raider~80%PM+8/eOe3
1562~Bloodsail Mage~80)PKF80EPe#
1563~Bloodsail Swashbuckler~81QP{78.iPT78//Op=
1568~Undertaker Mordo~*S3S1#
1569~Shadow Priest Sarvis~*STS+#
1570~Executor Arren~*SURz#
1572~Thorgrum Borrelson~6CFHx#
1573~Gryth Thurden~MDfLt#
1642~Northshire Guard~3;FO@E
1646~Baros Alexston~K<KQ'#
1652~Deathguard Burgess~*TOP)#
1654~Gregor Agamand~*V$QO#
1655~Nissa Agamand~*UTQ4#
1656~Thurman Agamand~*UeQi#
1657~Devlin Agamand~*U9QJ#
1658~Captain Dargol~*V6Ps#
1660~Scarlet Bodyguard~*V=N6#
1661~Novice Elreth~*SUS+#
1662~Captain Perrine~*SJQ(#
1663~Dextren Ward~^####,
1664~Captain Vachon~*T6N;#
1665~Captain Melrache~*V=N5#
1666~Kam Deepfury~^#####
1667~Meven Korgal~*SFRQ#
1674~Rot Hide Gnoll~*U?P@H*UcP>4
1675~Rot Hide Mongrel~*UaP:H
1681~Brock Stoneseeker~6CRHg#
1693~Loch Crocolisk~6CvGVH6C9GY=
1694~Loslor Rudge~0C7M{#
1696~Targorr the Dread~^####1
1706~Defias Prisoner~^####@
1707~Defias Captive~^####@
1708~Defias Inmate~^####I
1711~Defias Convict~^####:
1713~Elder Shadowmaw Panther~81=O:781-P(.
1715~Defias Insurgent~^####D
1716~Bazil Thredd~^#####
1719~Warden Thelwater~K;tQ=#
1721~Nikova Raskol~K<&P@#
1733~Zggi~K;NQe#
1740~Deathguard Saltain~*SWS$#
1748~Highlord Bolvar Fordragon~K<bP3#
1749~Lady Katrana Prestor~K<bP3#
1753~Maggot Eye~*UvP>#
1754~Lord Gregor Lescovar~K<wP@#
1755~Marzon the Silent Blade~
1756~Stormwind Royal Guard~K<^P<>
1765~Worg~PRhPhGPRVQ-2
1766~Mottled Worg~+RKQfI+QZRjD
1767~Vile Fin Shredder~PRDQ,J+QhQgJ
1768~Vile Fin Tidehunter~+R)QTBPRBP{A
1769~Moonrage Whitescalp~+QgR$J+PjRMI+QIR9/
1776~Magtoor~99#I3#
1778~Ferocious Grizzled Bear~+Q|RKI+P*Ru>
1779~Moonrage Glutton~+P8Qr<+QBS4G
1780~Moss Stalker~+R9Sl:
1781~Mist Creeper~+RTSo1
1782~Moonrage Darksoul~+PHQ`J+QPSOI
1783~Skeletal Flayer~*SBLk9,QmKeH,QlK4)
1784~Skeletal Sorcerer~*SDLk=,QnK3*
1785~Skeletal Terror~,ScKu8
1791~Slavering Ghoul~*SELi<,QwKYA,QkK4*
1797~Giant Grizzled Bear~+R.SPE+NyR@H
1809~Carrion Vulture~*SKMQ#*RzM=#
1815~Diseased Black Bear~*RoLoJ*S8MGC
1816~Diseased Grizzly~,SoJ9J,SZK#J,S&J|E
1817~Diseased Wolf~,T8K|I,T`KVD,U1Ki9
1822~Venom Mist Lurker~*RpM.G*S7MU7
1826~Scarlet Mage~,TNKD5,T^Js$
1831~Scarlet Hunter~,T-KH'*SSLR<,S_Kp#
1833~Scarlet Knight~,T>KU*,TWK=',TjKm8
1842~Highlord Taelan Fordring~*U}LC#
1854~High Priest Thel'danis~,Q[KG#
1855~Tirion Fordring~-UEIx#
1867~Dalaran Apprentice~+OARCH+NoR@I
1872~Tharek Blackstone~0C(NH#
1888~Dalaran Watcher~+OQQ,G+NEQAA
1889~Dalaran Wizard~+ORQ06+NKQ0A
1890~Rattlecage Skeleton~*SpRr@
1891~Pyrewood Watcher~+NXRq@
1894~Pyrewood Sentry~+NXRu@
1895~Pyrewood Elder~+NWRr=
1907~Naga Explorer~80oPaI
1908~Vile Fin Oracle~*R(PD<+POQ$>
1912~Dalaran Protector~+O3QZG+OZQvA
1914~Dalaran Mage~+O'QLE
1915~Dalaran Conjuror~+O2Q61
1923~Bloodsnout Worg~+N7RMJ
1931~Captured Scarlet Zealot~*TSO{#
1937~Apothecary Renferrel~+PYS-#
1938~Dalar Dawnweaver~+P`R}#
1939~Rot Hide Brute~+QHPxG+P|Ph5
1940~Rot Hide Plague Weaver~+QTPu=+Q#Pj>
1941~Rot Hide Graverobber~*U.PWA
1942~Rot Hide Savage~+Q^P{,
1946~Lillith Nefara~
1947~Thule Ravenclaw~+QaP|#
1950~Rane Yorick~+R?R.#
1951~Quinn Yorick~+RDR.#
1952~High Executor Hadrec~+PYS(#
1953~Lake Skulker~&PvPJC
1954~Elder Lake Skulker~&P|P5<
1955~Lake Creeper~&QMOt3
1956~Elder Lake Creeper~&QjO}B
1959~Mountaineer Barleybrew~6C;J$#
1960~Pilot Hammerfoot~6C{J;#
1961~Mangeclaw~6D*Js#
1963~Vidra Hearthstove~6CLHs#
1965~Mountaineer Thalos~0AXOk#
1971~Ivar the Foul~+R<R>#
1972~Grimson the Pale~+PCQ^#
1973~Ravenclaw Guardian~+NfQ_3
1974~Ravenclaw Drudger~+NdQZ;
1977~Senator Mehr Stonehallow~0BgKx#
1978~Deathstalker Erland~+RWQr#
1984~Young Thistle Boar~<gNQLE<gMPw@
1985~Thistle Boar~<h(Q*E<guQV7
1986~Webwood Spider~<h`QOG<h8QJ7
1988~Grell~<g?QXD
1989~Grellkin~<gdQhJ
1992~Tarindrella~<g@QE#
1995~Strigid Owl~<f<QuI<fhP`@
1996~Strigid Screecher~<fgSR:<exSS1
1997~Strigid Hunter~<gnS]+<geRk/
1998~Webwood Lurker~<fFQ,C<e}QtJ
1999~Webwood Venomfang~<e4RoG<e+Q)3
2000~Webwood Silkspinner~<gAR|A<h@T%:
2009~Gnarlpine Shaman~<f;Rt<<drRS4
2015~Bloodfeather Harpy~<g[Sb><h+T%*
2017~Bloodfeather Rogue~<gpSoI
2018~Bloodfeather Sorceress~<gzSy9<gPSX(
2027~Timberling Trampler~<gaS*=<e,Qu+
2029~Timberling Mire Beast~<h4S)B
2030~Elder Timberling~<haR{8
2031~Young Nightsaber~<gLPxG<g>QC6
2032~Mangy Nightsaber~<h#P}E
2033~Elder Nightsaber~<ghRk><hNSx.
2034~Feral Nightsaber~<h`SRG
2038~Lord Melenas~<fxR)0
2039~Ursal the Mauler~<deSS#
2042~Nightsaber~<f:R+H<f/Q'F
2050~Raleigh Andrean~PS$P)#
2055~Master Apothecary Faranell~PR]PB#
2057~Huldar~6B]Gm#
2058~Deathstalker Faerleia~+NRRi#
2069~Moonstalker~=[?P4E=[HO[=
2070~Moonstalker Runt~=`<OXI=_/P7H
2071~Moonstalker Matriarch~=aiM2/=b=Lq'
2077~Melithar Staghelm~<gSQ0#
2078~Athridas Bearmantle~<fIQX#
2079~Conservator Ilthalaine~<gGQ<#
2080~Denalan~<eVQ&#
2082~Gilshalan Windwalker~<gYQE#
2083~Syral Bladeleaf~<fEQW#
2086~Valstag Ironjaw~;G4M_#
2089~Giant Wetlands Crocolisk~;I5LnI;IFL/.
2091~Chieftain Nek'rosh~;G@I`#
2092~Pilot Longbeard~MD4LW#
2093~Einar Stonegrip~;H:I}#
2094~James Halloran~;G:Mk#
2096~Tarrel Rockweaver~;GNMR#
2097~Harlo Barnaby~;G9MW#
2102~Dragonmaw Grunt~;F#J2I;FTJ-6
2103~Dragonmaw Scout~;EzJ,B
2104~Captain Stoutfist~;G1Ma#
2107~Gaerolas Talvethren~<f@PI#
2111~Sida~;G.MP#
2112~Farrin Daris~58-Ls#
2119~Dannal Stern~*SWRu#
2120~Archmage Ataeric~+O0Q4#
2121~Shadow Priest Allister~+PYS$#
2122~David Trias~*SWRw#
2123~Dark Cleric Duesten~*SUS)#
2124~Isabella~*STS*#
2126~Maximillion~*SSS*#
2128~Cain Firesong~*TLO{#
2129~Dark Cleric Beryl~*TNP##
2130~Marion Call~*TOO}#
2131~Austil de Mon~*TLO|#
2150~Zenn Foulhoof~<fOQ*#
2151~Moon Priestess Amara~<f@Qg#
2152~Gnarlpine Ambusher~<fdR_<
2163~Thistle Bear~=`VO<D=_xOQC
2164~Rabid Thistle Bear~=_cN}B=]+P>B=Z}PEJ
2165~Grizzled Thistle Bear~=Z,P>D
2166~Oakenscowl~<e)Qo#
2167~Blackwood Pathfinder~=]bP7:
2172~Strider Clutchmother~>YOPv#
2176~Cursed Highborne~=]?Ol9
2177~Writhing Highborne~=]$OlB
2178~Wailing Highborne~=]'Oc;
2185~Darkshore Thresher~=_QQ&E=`-PkF
2187~Elder Darkshore Thresher~=aqNq:=Z4QOJ
2189~Vile Sprite~=_>OMI
2190~Wild Grell~=_9O7F
2198~Crier Goodman~K;iQ,#
2207~Greymist Oracle~>Y[QK:=akM|,
2208~Greymist Tidehunter~=aiM{)>YmQGE
2211~Captured Mountaineer~*TSO{#
2212~Deth'ryll Satyr~=_=O4@
2214~Deathstalker Lesh~.N+PA#
2215~High Executor Darthalia~.ODME#
2216~Apothecary Lydon~.OJMK#
2226~Karos Razok~+PPRq#
2227~Sharlindra~PR=P1#
2228~Lieutenant Farren Orinelle~.MVN1#
2229~Krusk~.OCM@#
2230~Umpi~.OIMJ#
2231~Pygmy Tide Crawler~=_7P]F=^:Pj@
2232~Tide Crawler~=[YPcJ=`ZOsF
2233~Encrusted Tide Crawler~=a'N@J=Y}Q<4
2235~Reef Crawler~=`yO5J=ZqPm9
2236~Raging Reef Crawler~=aCMoD>Y5QZ;
2237~Moonstalker Sire~=Z#O`B=YxP<@
2240~Syndicate Footpad~&O}MV0&OGN5,
2241~Syndicate Thief~.OwMU(&OEN6+
2242~Syndicate Spy~&PyMGC
2243~Syndicate Sentry~&R&N90&Q^MfJ
2244~Syndicate Shadow Mage~.N?L1G.N)M,0
2245~Syndicate Saboteur~&QeMdA
2248~Cave Yeti~&NqN[C
2249~Ferocious Yeti~&N|Nb=
2250~Mountain Yeti~&P'O4J&OnNg5
2251~Giant Yeti~&P_O;?&P(NaJ
2252~Crushridge Ogre~&Q(MzJ&PAN4B
2253~Crushridge Brute~&Q#N)F&PIN->
2254~Crushridge Mauler~&PmNO9&Q-Nh,
2257~Mug'thol~&PRN{#
2260~Syndicate Rogue~.N6L,7.N(M-4.NDLM'
2261~Syndicate Watchman~.N=L0J
2263~Marshal Redpath~.MTN>#
2265~Hillsbrad Apprentice Blacksmith~.N3OU,
2266~Hillsbrad Farmer~.NVOPD.N1OA,
2267~Hillsbrad Peasant~.N4OEH
2269~Hillsbrad Miner~.McOb>
2271~Dalaran Shield Guard~.O9O{5
2272~Dalaran Theurgist~+O@P%<&P;Ok$
2274~Stanley~.N_OO#
2276~Magistrate Henry Maleb~.MSNF#
2277~Loremaster Dibbs~.M[N7#
2278~Melisara~.OCMD#
2285~Count Remington Ridgewell~K<KP>#
2287~Crushridge Warmonger~&PSNuB
2304~Captain Ironhill~'LTLa(
2305~Foreman Bonds~.MaOY#
2306~Baron Vardus~&R)N6#
2308~Andrew Brownell~PS0Om#
2316~Gol'dir~&P{ML#
2317~Elysa~&R4Ng#
2318~Argus Shadow Mage~&QjMj5&PzMF=&R(N6#
2320~Nagaz~&R4Ng#
2321~Foreststrider Fledgling~=`]O>J=_QP5D
2322~Foreststrider~=`2NnJ=_ZNpG
2323~Giant Foreststrider~>Y1PNJ=afM+G
2324~Blackwood Windtalker~=]bP5<
2332~Valdred Moray~+MsRy#
2333~Henchman Valik~.OtM]#
2335~Magistrate Burnside~.NCOc#
2336~Dark Strand Fanatic~=`EMj>
2338~Twilight Disciple~=YTPC6
2339~Twilight Thug~=YVP@2=_RMo-
2344~Dun Garok Mountaineer~'LVLgI
2345~Dun Garok Rifleman~'L[Li8
2346~Dun Garok Priest~'LVLd8
2347~Wild Gryphon~.NgL(@.NKK^-
2348~Elder Moss Creeper~.M$M0=.MgMUJ
2349~Giant Moss Creeper~&OWOVG.MpLjD
2350~Forest Moss Creeper~.N]MI@.ObMnH
2351~Gray Bear~.O6M+C.NaM;J
2354~Vicious Gray Bear~.NPNZI.N7N3I
2357~Merideth Carlson~.McN,#
2358~Dalaran Summoner~&PCOs;+OZP7D
2359~Elemental Slave~&PCOs>+OVP?F&OaO{)
2360~Hillsbrad Farmhand~.NOOIB
2368~Daggerspine Shorestalker~.LJM1G.LdMM,
2369~Daggerspine Shorehunter~.M-MqI.LhM[0
2370~Daggerspine Screamer~.LMM5C
2371~Daggerspine Siren~.M1MjF
2374~Torn Fin Muckdweller~.LuOyF.M9P64
2375~Torn Fin Coastrunner~.LrOZF.M*P-B
2376~Torn Fin Oracle~.M-N^I.M*O5:
2377~Torn Fin Tidehunter~.M/N]H.L|O/8
2382~Darren Malvew~.MaN+#
2384~Starving Mountain Lion~.NTNz<.N[N,D
2385~Feral Mountain Lion~.M%M<F.MeM[C
2387~Hillsbrad Councilman~.N@O_=
2391~Serge Hinott~.OIMJ#
2393~Christoph Jeffcoat~.OJMF#
2403~Farmer Getz~.NMO5#
2404~Blacksmith Verringtan~.N7OS#
2406~Mountain Lion~&O9N}J&OaO?7
2407~Hulking Mountain Lion~&QWMrF,P[LDB&P7L%2
2410~Magus Wordeen Voidglare~.OBMJ#
2411~Ricter~.O<Ox#
2412~Alina~.O4Ow#
2413~Dermot~.O6Oy#
2414~Kegan Darkmar~+O@P*#
2417~Grel'borg the Miser~&PRN{#
2418~Deathguard Samsa~.OGMG#
2419~Deathguard Humbert~.OEMC#
2420~Targ~&PXNe#
2421~Muckrake~&PoNj#
2422~Glommus~&Q'Ne#
2423~Lord Aliden Perenolde~&R3Ng#
2425~Varimathras~PR?P4#
2429~Novice Thaivand~.OGM<#
2430~Chef Jessen~.MUN.#
2431~Jailor Borhuin~&P|M:#
2437~Keeper Bel'varil~.OBMK#
2438~Bartolo Ginsetti~.McN>#
2439~Major Samuelson~K<fPB#
2440~Drunken Footpad~&OxMQ)
2448~Clerk Horrace Whitesteed~.N@Od#
2449~Citizen Wilkes~.NKOP#
2450~Miner Hackett~.MUOY#
2451~Farmer Kalaba~.N.O;#
2464~Commander Aggro'gosh~83tOn#
2465~Far Seer Mok'thardin~83qOn#
2473~Granistad~.NjKn#
2476~Large Loch Crocolisk~6D5GG#6CqG@#
2486~Fin Fizracket~8/DPM#
2487~Fleet Master Seahorn~8/BPR#
2488~Deeg~8/?PV#
2490~First Mate Crazz~8/IPG#
2491~Whiskey Slim~8/>PS#
2493~Dizzy One-Eye~8/KP@#
2494~Privateer Bloads~8/GPX#
2495~Drizzlik~8/=PD#
2496~Baron Revilgaz~8/CPR#
2497~Nimboya~84#On#
2498~Crank Fizzlebub~8/@PS#
2500~Captain Hecklebury Smotts~8/`PX#
2501~"Sea Wolf" MacKinley~8/BPK#
2502~"Shaky" Phillipe~8/`PV#
2505~Saltwater Snapjaw~/O[DrG/NrE@H/P=DqD
2517~Mountaineer Langarr~6CUHn#
2519~Kin'weelay~84$Ol#
2535~Maury "Club Foot" Wilkins~81jOE#
2536~Jon-Jon the Crow~81eOI#
2537~Chucky "Ten Thumbs"~81.Nd#
2541~Lord Sakrasis~80fP@'
2542~Catelyn the Blade~8/>PQ#
2543~Archmage Ansirem Runeweaver~+ORP$#
2545~"Pretty Boy" Duncan~80)PP#
2546~Fleet Master Firallon~8.(P'#
2548~Captain Keelhaul~8.<P7#
2550~Captain Stillwater~8.=Oe#
2552~Witherbark Troll~'LdGX#'LnJZF
2554~Witherbark Axe Thrower~'KBHNC'KpGiE'KiH6.
2555~Witherbark Witch Doctor~'K]Gm@'J{H'B'KBHE@
2556~Witherbark Headhunter~'JxH'D'KWGnF'KCHKD
2557~Witherbark Shadow Hunter~'JqH*8
2559~Highland Strider~'M*H2H'LdJ6H
2560~Highland Thrasher~'L)J|H'KZJPG
2561~Highland Fleshstalker~'J{Ij='KVIFB
2562~Boulderfist Ogre~'LgJbJ
2563~Plains Creeper~'M2ISI'LIG}B
2564~Boulderfist Enforcer~'LhJu4
2565~Giant Plains Creeper~'MQJ6I'L'I.?
2566~Boulderfist Brute~'K,I=E
2567~Boulderfist Magus~'K(I<B
2570~Boulderfist Shaman~'KUKw8
2571~Boulderfist Lord~'KSL#2
2572~Drywhisker Kobold~'M2G1?'LnGF*
2573~Drywhisker Surveyor~'MMFf4
2574~Drywhisker Digger~'MHFgB
2583~Stromgarde Troll Hunter~'KxK_=
2584~Stromgarde Defender~'L#KRH
2585~Stromgarde Vindicator~'L'K@;'K}Kh.
2586~Syndicate Highwayman~'MXJwE
2587~Syndicate Pathstalker~'M[Jz5
2588~Syndicate Prowler~'KgK?7
2589~Syndicate Mercenary~'M^Jx4
2590~Syndicate Conjuror~'KgKA8
2591~Syndicate Magus~'KgK@7
2594~Sprogger~8/`PY#
2595~Daggerspine Raider~'JRKgC
2596~Daggerspine Sorceress~'JSKjC
2597~Lord Falconcrest~'K^KJ#
2599~Otto~'K_KI#
2602~Ruul Onestone~'KOL*#
2605~Zalas Witherbark~'JsH)9'K:HN4
2607~Prince Galen Trollbane~'L'K9#
2610~Shakes O'Breen~'JmJx#
2611~Fozruk~'M0H,#
2612~Lieutenant Valorcall~'LDJp#
2616~Privateer Groy~CFkE9#
2624~Gazban~84BQ1#
2634~Princess Poobah~8/$Nv#
2635~Elder Saltwater Crocolisk~84mPk#84DP44
2639~Vilebranch Axe Thrower~'NqH05'O,Gl7
2640~Vilebranch Witch Doctor~/NmF14/O<FQ%
2641~Vilebranch Headhunter~/NcF65
2643~Vilebranch Berserker~/N`FCD
2645~Vilebranch Shadow Hunter~/NNFFG/NuF^8/NXFp*
2646~Vilebranch Blood Drinker~'N)FHI/NkFlE
2647~Vilebranch Soul Eater~/NrFlH/N-FA='NQFu-
2648~Vilebranch Aman'zasi Guard~'M{G(H
2655~Green Sludge~/P<G$;/P>G|=/OtGgI
2656~Jade Ooze~/P=G#=/PGH$7/OlGe8
2657~Trained Razorbeak~/OlJR7/OzJ5#
2659~Razorbeak Skylord~/OtG>#/OgFN#
2670~Xizk Goodstitch~8/CP?#
2686~Witherbark Broodguard~'NYI5J/N{Ho8
2691~Highvale Outrunner~/OnI7A/P8I(,
2692~Highvale Scout~/OzI5B
2693~Highvale Marksman~/P'I?@
2694~Highvale Ranger~/P(IC7
2695~Sara Balloo~MDPLg#
2696~Foggy MacKreel~;J6J(#
2700~Captain Nials~'LZIq#
2703~Zengu~'MAGZ#
2705~Brewmeister Bilger~.MTN-#
2706~Tor'gan~'M6GT#
2708~Archmage Malin~K;IQ@#
2711~Phin Odelic~.MSN8#
2712~Quae~'L<Hc#
2713~Kinelory~'L<Hc#
2714~Forsaken Courier~'KrI@#
2715~Dustbelcher Brute~(@9I4#(?kGB#
2725~Scalding Whelp~(A-F=I(@$Ff?
2726~Scorched Guardian~(@JFA>
2727~Crag Coyote~(@iH+G(AXGs<
2728~Feral Crag Coyote~(@(GaH(@PGQB
2729~Elder Crag Coyote~(@&I1J(@?IU=
2735~Lesser Rock Elemental~(@dIcI(@yJ(+
2736~Greater Rock Elemental~(?HJYA(?/J#5
2739~Shadowforge Tunneler~(A1Gs,
2740~Shadowforge Darkweaver~(A.Gu-
2744~Shadowforge Commander~(A:HS#
2745~Ambassador Infernus~(A=HP#
2748~Archaedas~k#####
2760~Burning Exile~'MRKM4
2766~Lolo the Lookout~'JfJ|#
2767~First Mate Nilzlix~'JlJu#
2768~Professor Phizzlethorpe~'JqJm#
2769~Captain Steelgut~'JpJl#
2770~Tallow~.OGMH#
2771~Drum Fel~'MBGW#
2772~Korin Fel~'MFGY#
2773~Or'Kalar~'KYK{1
2774~Doctor Draxlegauge~'JqJm#
2783~Marez Cowl~'KkK0#
2784~King Magni Bronzebeard~MD]M2#
2785~Theldurin the Lost~(?RG}#
2786~Gerrig Bonegrip~ME7L{#
2787~Zaruk~'M9GU#
2788~Apprentice Kryten~'LYIn#
2789~Skuerto~'L^Ik#
2790~Grand Mason Marblesten~MD:M3#
2791~Enraged Rock Elemental~(?;Gl1
2792~Gor'mul~'MAGd#
2793~Kor'gresh Coldrage~'JjI/#
2817~Rigglefuzz~(@HHN#
2829~Starving Buzzard~(AAGW0(ApGk#
2831~Giant Buzzard~(@-IzG(?YINF
2860~Sigrun Ironhew~(@hGq#
2888~Garek~(@CGG#
2892~Stonevault Seer~(@kG9,
2893~Stonevault Bonesnapper~(?oH&7
2894~Stonevault Shaman~(?pH*+
2906~Dustbelcher Warrior~(APG21
2907~Dustbelcher Mystic~(AOG3-(?_J-#
2909~Hammertoe Grez~(A{Hf#
2910~Prospector Ryedol~(@hGr#
2911~Archaeologist Flagongut~;F{MW#
2912~Chief Archaeologist Greywhisker~OerU9#
2913~Archaeologist Hollee~=^uPS#
2916~Historian Karnik~ME1LP#
2917~Prospector Remtravel~=YpPj#
2918~Advisor Belgrum~ME3LP#
2920~Lucien Tosselwrench~(@eIG#
2921~Lotwil Veriatus~(@cIF#
2925~Silvermane Howler~/O?Gg=/P$HL:/O)HF=
2926~Silvermane Stalker~/OZF(I/OpFcG/OBEfG
2927~Vicious Owlbeast~/N}IaF/O]I%D
2928~Primitive Owlbeast~/OSH/@/P&HOJ
2929~Savage Owlbeast~/P7F`8/OxG?</O]Fj#
2930~Sentinel Glynda Nal'Shea~=^hPO#
2932~Magregan Deepshadow~(A]H`#
2934~Keeper Bel'dugur~PRpP9#
2944~Boss Tho'grun~(?WJ.#
2945~Murdaloc~(?vH*#
2947~Harken Windtotem~$J@NJ#
2948~Mull Thunderhorn~$J9NL#
2949~Palemane Tanner~$J1P3C$I=Mp4$IENL2
2950~Palemane Skinner~$J7PJ;$IANP.$I>Mp<
2951~Palemane Poacher~$I?Mn3$J3PO,
2952~Bristleback Quilboar~%HpLhI$HXM2G
2953~Bristleback Shaman~$I'M,7%HsLY<
2954~Bristleback Battleboar~%HrLjD$HwM6)
2955~Plainstrider~$HvN;J$HKN^J
2956~Adult Plainstrider~$IpOYI$JyOqG
2957~Elder Plainstrider~$MnNUHNLmN=G
2958~Prairie Wolf~$JZO[J$IuO^J
2959~Prairie Stalker~$KEMPJ$K_O6J
2960~Prairie Wolf Alpha~%JALfJ%InLOJ
2961~Mountain Cougar~$GvNtJ$GoMYH
2962~Windfury Harpy~%IPLMI$K_P=:
2963~Windfury Wind Witch~%IPLGI$K[P48
2964~Windfury Sorceress~NM)PSH$N8OXD
2965~Windfury Matriarch~NM$PJI$N7O[F
2966~Battleboar~$HpMmI$H3MMJ
2969~Wiry Swoop~$J?OX@$IrOK=
2970~Swoop~$KwN4BNL0Nd7
2971~Taloned Swoop~$N$NX;$MRN$A
2978~Venture Co. Worker~$KcLhJ$K4M'@
2979~Venture Co. Supervisor~$L&M+J$KbLhJ$K9L}4
2980~Grull Hawkwind~$H{Nr#
2981~Chief Hawkwind~$I'Nz#
2982~Seer Graytongue~$GnO/#
2984~Seer Wiserunner~$L+P:#
2985~Ruul Eagletalon~$J.NX#
2986~Dorn Plainstalker~?CwI6#
2987~Eyahn Eagletalon~NL]Oe#
2988~Morin Cloudstalker~$J3MM#
2991~Greatmother Hawkwind~$H_N=#
2993~Baine Bloodhoof~$J:NV#
2994~Ancestral Spirit~$M8L|#
2995~Tal~NLkOP#
3007~Una~NLuO]#
3009~Bena Winterhoof~NM'OQ#
3030~Siln Skychaser~NM8P)#
3031~Tigor Skychaser~NM;P'#
3032~Beram Skychaser~NM;P*#
3033~Turak Runetotem~NM/Nn#
3034~Sheal Runetotem~NM/Nl#
3035~Flatland Cougar~$L#MoJ$K_N?G
3038~Kary Thunderhorn~NL4O8#
3039~Holt Thunderhorn~NL2O;#
3041~Torm Ragetotem~NL5O;#
3044~Miles Welsh~NM@P##
3045~Malakai Cross~NM6P%#
3046~Father Cobb~NM8P##
3048~Ursyn Ghull~NMAP##
3049~Thurston Xane~NM8P$#
3050~Veren Tallstrider~NLrOV#
3051~Supervisor Fizsprocket~$KTLX#
3052~Skorn Whitecloud~$J:N_#
3054~Zarlman Two-Moons~$JLNT#
3055~Maur Raincaller~$JON]#
3057~Cairne Bloodhoof~NLhO4#
3058~Arra'chea~$MjMy#
3059~Harutt Thunderhorn~$I'N{#
3060~Gart Mistrunner~$I(Np#
3061~Lanka Farshot~$I*Ny#
3062~Meela Dawnstrider~$I(Nq#
3063~Krang Stonehoof~$J7NB#
3064~Gennia Runetotem~$J>NL#
3065~Yaw Sharpmane~$JYNS#
3066~Narm Skychaser~$JANM#
3083~Honor Guard~NLgO77
3098~Mottled Boar~#NREvH#MqE|I
3099~Dire Mottled Boar~#PIDXH#OzE^H
3100~Elder Mottled Boar~#R+EjI#R)DZI
3101~Vile Familiar~#O1EuH
3102~Felstalker~#O9Ev:
3103~Makrura Clacker~#OZCYH#O+CUI
3104~Makrura Shellhide~#MjC{J#P.Cu6
3105~Makrura Snapclaw~LRcD;*#R)D&?
3106~Pygmy Surf Crawler~#M,DYI#ObCZI
3107~Surf Crawler~#L-CVJ#QND&A
3108~Encrusted Surf Crawler~#ROD>F
3110~Dreadmaw Crocolisk~#QDF{A#OsG*F
3111~Razormane Quilboar~#O]ECD
3112~Razormane Scout~#OSEu/#O]EC9
3113~Razormane Dustrunner~#PJF%;#O>FP-
3114~Razormane Battleguard~#PGF%A#O8FS-
3117~Dustwind Savage~#Q_DqJ
3118~Dustwind Storm Witch~#QgD{>
3119~Kolkar Drudge~#M8ECE#M8Dw>
3120~Kolkar Outrunner~#M=ENG
3121~Durotar Tiger~#MlB}=#LFCz9
3124~Scorpid Worker~#NPF>J#NsE}F
3128~Kul Tiras Sailor~#NzD=E#OADF=
3129~Kul Tiras Marine~#N}D-F
3130~Thunder Lizard~#Q3FI:
3131~Lightning Hide~#QUF=H
3139~Gar'Thok~#P(D|#
3140~Lar Prowltusk~#MeDd#
3142~Orgnil Soulscar~#P*Dy#
3143~Gornek~#N-F0#
3144~Eitrigg~LSaF5#
3145~Zureetha Fargaze~#N'F'#
3147~Furl Scornbrow~#P>E7#
3153~Frang~#N%F'#
3154~Jen'shan~#N&F'#
3155~Rwag~#N/F8#
3156~Nartok~#N,F?#
3157~Shikrik~#N(F,#
3169~Tarshaw Jaggedscar~#P/Dd#
3170~Kaplak~#P'D|#
3171~Thotar~#P(D}#
3173~Swart~#P.Db#
3183~Yarrog Baneshadow~#O?F)#
3188~Master Gadrin~#MZDQ#
3190~Rhinag~#R$F5#
3191~Cook Torka~#P/E*#
3192~Lieutenant Benedict~#NuD)#
3193~Misha Tor'kren~#Q+F%#
3194~Vel'rin Fang~#M`DQ#
3195~Burning Blade Thug~#Q9Dr1
3196~Burning Blade Neophyte~#QDDw3
3197~Burning Blade Fanatic~LRfDr>#QDF.'
3198~Burning Blade Apprentice~LRfDr;
3199~Burning Blade Cultist~#QMDx.
3203~Fizzle Darkstorm~#QEF/#
3204~Gazz'uz~LRdD|-
3205~Zalazane~#LXC0#
3206~Voodoo Troll~#LkC2?
3207~Hexed Troll~#LlC1C
3208~Margoz~#QtDL#
3209~Brave Windfeather~$I$Nv#
3216~Neeru Fireblade~LSKEe#
3230~Nazgrel~LShF:#
3231~Corrupted Dreadmaw Crocolisk~#QJG&##OAG(#
3232~Bristleback Interloper~$M7M#4
3233~Lorekeeper Raintotem~$LtM2#
3234~Lost Barrens Kodo~%LMIU6%O=L.3
3236~Barrens Kodo~%K}K*#%IjKF#
3238~Stormhide~CGcK:BCGkJOJ
3239~Thunderhead~%IxJ<I%IPJbC
3240~Stormsnout~%K#I}:%KjK:F
3241~Savannah Patriarch~%PaK>F%P{Jc#
3242~Zhevra Runner~%MHJ8F%MMIWI
3243~Savannah Highmane~%P]J')%NMHq(
3244~Greater Plainstrider~%O[I8E%NXI8E
3245~Ornery Plainstrider~%KmI9=%PkK5G
3246~Fleeting Plainstrider~%P#J?I%NkHGI
3247~Thunderhawk Hatchling~%L+KI;%KNJb8
3249~Greater Thunderhawk~CGcK=ACGkJ_:
3250~Silithid Creeper~CHTJCI%HKKZG
3251~Silithid Grub~%H<KEJCHMJM4
3252~Silithid Swarmer~%HJK[GCHLJD9
3253~Silithid Harvester~%HQKW#
3254~Sunscale Lashtail~%OUH{$%PqJS#
3255~Sunscale Screecher~#Q%H.G%LAGqH
3256~Sunscale Scytheclaw~%J}HB@%L#IL?
3258~Bristleback Hunter~%K7KBF%J{JgI
3260~Bristleback Water Seeker~%J}JhJ%JgKS-%K(I@9
3261~Bristleback Thornweaver~%K$IB@%K>K2H%JXIhE
3263~Bristleback Geomancer~%K%I@9%L6L&3%KqKU<
3265~Razormane Hunter~%O3Hw>%OIH0@%O(Gy#
3266~Razormane Defender~%O<G{J%O:HH1
3267~Razormane Water Seeker~%O&HnF%O:I51
3268~Razormane Thornweaver~%O*HoF
3269~Razormane Geomancer~%O;HJ2%ODGz/
3272~Kolkar Wrangler~%OqK>F%O9J{J
3273~Kolkar Stormer~%OsK<G%MFK#I
3274~Kolkar Pack Runner~%LII=6%L0HdI
3276~Witchwing Harpy~%P`L'?%P4L*=
3277~Witchwing Roguefeather~%P=L-E%PhL.4
3278~Witchwing Slayer~%PeL]I%Q7LN<
3281~Sarkoth~#N8F@#
3283~Venture Co. Enforcer~>RMG`J>R>G=9
3286~Venture Co. Overseer~>RPGi4>RCGD9
3287~Hana'zua~#NUF?#
3292~Brewmaster Drohn~%M;G:#
3293~Rezlak~#Q`E]#
3294~Ophek~#P8Dc#
3304~Master Vornal~#M]DQ#
3309~Karus~LS(Ee#
3310~Doras~LS2Eq#
3324~Grol'dar~LSTEi#
3326~Zevrost~LSUEh#
3328~Ormok~LSDEu#
3332~Lumak~LStE+#
3336~Takrin Pathseeker~#P'E-#
3337~Kargal Battlescar~#P.G:#
3338~Sergra Darkthorn~%NEIQ#
3339~Captain Thalo'thas Brightsun~%M2G9#
3341~Gann Stonespire~CGMJx#
3352~Ormak Grimshot~LT-E6#
3354~Sorek~LSnDh#
3373~Arnok~LRgF5#
3374~Bael'dun Excavator~%F9JU?
3375~Bael'dun Foreman~%F8JT4
3376~Bael'dun Soldier~%FFJ58
3377~Bael'dun Rifleman~%FEJ71
3378~Bael'dun Officer~%FHJ24
3381~Southsea Brigand~%L?FsG#K`F|G
3382~Southsea Cannoneer~%K[G%E#L&Fs2%LIFv9
3385~Theramore Marine~CJlGFE%K4GJB
3386~Theramore Preserver~CJjGFA
3387~Jorn Skyseer~%J0K2#
3388~Mahren Skyseer~#LKFK#
3389~Regthar Deathgate~%NiK)#
3390~Apothecary Helbrim~%NPIb#
3391~Gazlowe~%MXG1#
3392~Prospector Khazgorm~%F2JQ2
3393~Captain Fairmount~CJnGB#
3394~Barak Kodobane~%OPK]#
3396~Hezrul Bloodmark~%LqJv#
3399~Zamja~LSEEN#
3401~Shenthul~LSEEw#
3402~Zando'zan~LSGEx#
3406~Xor'juul~LT*E2#
3407~Sian'dur~LT.E0#
3412~Nogg~LS{Du#
3413~Sovik~LS{Dv#
3415~Savannah Huntress~%NNHz;%PcJ$0
3418~Kirge Sternhorn~%J8K2#
3419~Apothecary Zamah~NM8P)#
3421~Feegly the Exiled~%F)J9#
3424~Thunderhawk Cloudscraper~%IlJh#%J$JJ#
3425~Savannah Prowler~%PfHuJ%OpL,>
3426~Zhevra Charger~%PjK<D%N1Ga?
3428~Korran~%NWIj#
3429~Thork~%NFIa#
3430~Mangletooth~%J/K9#
3432~Mankrik~%N=IW#
3433~Tatternack Steelforge~%JDK.#
3434~Nak~%FRKI#
3435~Lok Orcbane~%FxL8#
3436~Kuz~%G$K-#
3438~Kreenig Snarlsnout~%N{H+#
3439~Wizzlecrank's Shredder~>QvHT#
3441~Melor Stonehoof~NL>O2#
3442~Sputtervalve~%MKG+#
3443~Grub~%N:Hn#
3444~Dig Rat~%FEJ4;%F3JP3
3445~Supervisor Lugwizzle~>QgHY#
3446~Mebok Mizzyrix~%MEG8#
3448~Tonga Runetotem~%N8IP#
3449~Darsok Swiftdagger~%NFI^#
3452~Serena Bloodfeather~%Q5LL#
3453~Wharfmaster Dizzywig~%M:G$#
3454~Cannoneer Smythe~CJRG'#
3455~Cannoneer Whessan~CJlG`#
3456~Razormane Pathfinder~%FyKAD%FFK86
3457~Razormane Stalker~%FZKPJ
3458~Razormane Seer~%FeKlF%G0KwH
3459~Razormane Warfrenzy~%FsKvJ
3461~Oasis Snapjaw~%M)JfG%L]Hh6
3464~Gazrog~%NNIW#
3465~Gilthares Firebough~CJjG@#
3466~Zhevra Courser~%J4J@H%IWJfI
3467~Baron Longshore~%KYG)0#KzFm#
3471~Tinkerer Sniggles~%QMIE#
3472~Washte Pawne~CGjK3#%G4K3#
3473~Owatanka~%J#J03%IcKA#
3474~Lakota'mani~%K]Jt#%K@JY#
3476~Isha Awak~%JyF{#
3483~Jahan Hawkwing~%N`Ig#
3484~Kil'hala~%N;IR#
3489~Zargh~%NTII#
3494~Tinkerwiz~%MWG2#
3514~Tenaron Stormgrip~<giQ8#
3515~Corithras Moonrage~<f*QV#
3516~Arch Druid Fandral Staghelm~Og(U1#
3517~Rellian Greenspyre~OfqU*#
3519~Sentinel Arynia Cloudsbreak~<h0SX#
3520~Ol' Emma~K<6Py#
3521~Ak'Zeloth~#P$G8#
3535~Blackmoss the Fetid~<hLRy#
3566~Flatland Prowler~$MqNtG$M.MpJ
3567~Tallonkai Swiftroot~<fKQ]#
3568~Mist~<hCTC#
3583~Barithras Moonshade~=^fPT#
3584~Therylune~=YOPC#
3585~Therysil~>UFP@#
3593~Alyissia~<goQ3#
3594~Frahun Shadewhisper~<gnQ3#
3595~Shanda~<gbQ7#
3596~Ayanna Everstride~<gbQ=#
3597~Mardant Strongoak~<gcQ=#
3598~Kyra Windblade~<f;QU#
3599~Jannok Breezesong~<f5QT#
3600~Laurna Morninglight~<fLQ]#
3601~Dazalar~<f9QQ#
3602~Kal~<f+QX#
3615~Devrak~%NNIa#
3616~Onu~=ZUO^#
3630~Deviate Coiler~%MqJs2
3631~Deviate Stinglash~%M|JEF
3632~Deviate Creeper~%MuJs>
3636~Deviate Ravager~d####A
3638~Devouring Ectoplasm~%N(JKC%M|Jw'
3639~Sentinel Tysha Moonblade~=]2P-#
3640~Evolving Ectoplasm~d####Ad#####
3644~Cerellean Whiteclaw~=^ePj#
3649~Thundris Windweaver~=_)PS#
3650~Asterion~=_KOU#
3655~Mad Magglish~%M|J}#
3657~Sentinel Elissa Starbreeze~=^fP>#
3660~Athrikus Narassin~=`HMn#
3661~Balthule Shadowstrike~=`TM|#
3663~Delgren the Purifier~>VROr#
3664~Ilkrud Magthrull~>T^O|#
3665~Crane Operator Bigglefuzz~%MEG)#
3666~Wizbang Cranktoggle~=^aPY#
3667~Anaya Dawnrunner~=])Ou#
3669~Lord Cobrahn~d#####
3670~Lord Pythas~d#####
3671~Lady Anacondra~d####?
3673~Lord Serpentis~d#####
3691~Raene Wolfrunner~>UXNS#
3692~Volcor~=YbOJ#
3693~Terenthis~=^gP:#
3694~Sentinel Selarin~
3701~Tharnariun Treetender~=^gP@#
3702~Alanndarian Nightsong~=_%PP#
3706~Tai'jin~#P,Dd#
3707~Ken'jai~#N*F-#
3711~Wrathtail Myrmidon~>X]R@B
3712~Wrathtail Razortail~>W@Q|H>WaQq+
3713~Wrathtail Wave Rider~>X6Q>E>WdQd#
3725~Dark Strand Cultist~>W6O8;
3727~Dark Strand Enforcer~>W6O2#
3728~Dark Strand Adept~>W<O0(
3730~Dark Strand Excavator~>W1O3'
3737~Saltspittle Puddlejumper~>V2P^@
3739~Saltspittle Warrior~>V7PX<
3740~Saltspittle Muckdweller~>V0P]2
3743~Foulweald Warrior~>T[Lh5>TJL5E
3745~Foulweald Pathfinder~>TUL>)>TYLd#
3746~Foulweald Den Watcher~>TbLl%>TVL9'
3749~Foulweald Ursa~>TdLk%>TUL<)
3750~Foulweald Totemic~>TYLk.>TGL4I
3752~Xavian Rogue~>UzI42
3754~Xavian Betrayer~>UuI4&
3755~Xavian Felsworn~>UxI2C
3810~Elder Ashenvale Bear~>UZI{I>TyJ{I
3811~Giant Ashenvale Bear~>UhH[*>UpGn#
3821~Wildthorn Lurker~>UkHXB>T+GgH
3823~Ghostpaw Runner~>RPJiE>U;OsG
3824~Ghostpaw Howler~>SxKgJ>SJL$H
3825~Ghostpaw Alpha~>SxJ_F>T>JA2
3836~Mountaineer Pebblebitty~(B&Iu#
3838~Vesprystus~<c^Q?#
3845~Shindrell Swiftfire~>U_Nj#
3846~Talen~>W1Q@#
3847~Orendil Broadleaf~>VSOo#
3848~Kayneth Stillwind~>V$H>#
3855~Shadowfang Darksoul~]####4
3880~Sentinel Melyria Frostshadow~>U>PE#
3885~Sentinel Velene Starstrike~>T+Lp#
3891~Teronis' Corpse~>V6P[#
3894~Pelturas Whitemoon~>UGNJ#
3897~Krolg~>SHLd#
3901~Illiyana~>U<PJ#
3916~Shael'dryn~>UsLD#
3917~Befouled Water Elemental~>SpM.J>ShL_F
3920~Anilia~>V#I4#
3924~Thistlefur Shaman~>ViN>G>VRNvE>V/O8>
3925~Thistlefur Avenger~>VhNBH>V)O/8>W(N^'
3931~Shadethicket Oracle~>RmJa#
3932~Bloodtooth Guard~>S5L2:
3936~Shandris Feathermoon~BEJVq#
3940~Taneel Darkwood~>SQIA#
3941~Uthil Mooncall~>SZI8#
3942~Mavoris Cloudsbreak~>SOIY#
3943~Ruuzel~>XdR>#
3945~Caravaneer Ruzzgot~8/[PP#
3974~Houndmaster Loksey~S#####
3975~Herod~S#####
3976~Scarlet Commander Mograine~S#####
3977~High Inquisitor Whitemane~S#####
3978~Sage Truthseeker~NLoOl#
3979~Librarian Mae Paledust~ME0LT#
3980~Raleigh the Devout~.MVN1#
3981~Vorrel Sengutz~S#####
3982~Monika Sengutz~.OJMC#
3984~Nancy Vishas~&QIO3#
3986~Sarilus Foulborne~%P1JH#
3987~Dal Bloodclaw~>VrNF#
3988~Venture Co. Operator~@R+Ot4@RBNl0
3989~Venture Co. Logger~@R3OQI@R'NzI@R#P%@
3991~Venture Co. Deforester~@QcNW>@REOTG@R+P%1
3994~Keeper Albagorm~@UBR]#
3995~Witch Doctor Jin'Zil~@NpNV#
3996~Faldreas Goeth'Shael~>U]N^#
3999~Windshear Digger~@QRNhC
4003~Windshear Geomancer~@Q]N[6
4004~Windshear Overlord~@QSNe3
4005~Deepmoss Creeper~@PJPbC@PQP3>@P$O|$
4007~Deepmoss Venomspitter~@QJO}J@PWPs7@RVQJ6
4011~Young Pridewing~@RhN9#@RGP+#
4012~Pridewing Wyvern~@RgQ#F@RXQb3
4013~Pridewing Skyhunter~@S5Pn@
4016~Fey Dragon~@TxRB#@THRY#
4017~Wily Fey Dragon~@T{S)#
4018~Antlered Courser~>T9QgG@U=R@;
4019~Great Courser~@UCRDF@TgRe#
4020~Sap Beast~@TZRuI@U/RLH
4022~Bloodfury Harpy~@QGS/E
4023~Bloodfury Roguefeather~@P{Rn6@PvSI/
4024~Bloodfury Slayer~@PuSQ=@P|Rc;
4025~Bloodfury Ambusher~@QMS@@
4028~Charred Ancient~@Q4S%5@P_S,#
4029~Blackened Ancient~@Q>S50
4030~Vengeful Ancient~@Q#SC#
4031~Fledgling Chimaera~@PdS*9
4032~Young Chimaera~@Q4SQ#@Q4Re#
4036~Rogue Flame Spirit~@R@R^F@RzQt#
4037~Burning Ravager~@Q3SM:@Q/Rm#
4038~Burning Destroyer~@P[S69@P^Ri+
4040~Cave Stalker~;FxJ1E
4041~Scorched Basilisk~@PbRtB@PmS=7
4042~Singed Basilisk~@Q4SU/@Q6Rh+
4044~Blackened Basilisk~@RrQj=@RGRb:
4046~Magatha Grimtotem~NM*N|#
4047~Zor Lonetree~LScF(#
4048~Falfindel Waywarder~BEFMb#
4049~Seereth Stonebreak~@NpMA#
4051~Cenarion Botanist~@TzRh5
4053~Daughter of Cenarius~@T}Rc:
4054~Laughing Sister~>U'K^H>UNKD6
4057~Son of Cenarius~@U$Rc;
4066~Nal'taszar~@U,Ss#
4067~Twilight Runner~@U4S,=
4073~XT:4~@RVOc#
4074~XT:9~@QoOc#
4077~Gaxim Rustfizzle~@Q)P5#
4078~Collin Mauren~K;KQ7#
4079~Sentinel Thenysil~>UWNh#
4080~Kaela Shadowspear~@Q+P1#
4081~Lomac Gearstrip~MDaLX#
4088~Elanaria~Of_T[#
4090~Astarii Starseeker~OewU*#
4092~Lariia~OelU%#
4093~Galak Wrangler~?D1JAH?CvIq;
4094~Galak Scout~?D1JAH?CvIq;
4096~Galak Windchaser~?D1JAH?CvIq;
4107~Highperch Wyvern~?D>MIH?CvLm6
4109~Highperch Consort~?D@MA=?CwLu#
4110~Highperch Patriarch~?DHMJ+
4113~Gravelsnout Digger~BEdM;#BE9M@#
4116~Gravelsnout Surveyor~?COH-2BE`M7#
4130~Silithid Searcher~?A9GdG
4131~Silithid Invader~?A%H0:
4132~Silithid Ravager~?A;Gl#
4133~Silithid Hive Drone~?A'GeH?A%H3.
4139~Scorpid Terror~?AeGT@?B.Ey-
4140~Scorpid Reaver~?C)F|J?BpGH>
4142~Sparkleshell Tortoise~?C)FG6?BlG3J
4143~Sparkleshell Snapper~?C'FME?B^F-<
4144~Sparkleshell Borer~?A)FHF?@pGG#
4146~Jocaste~Og)U%#
4147~Saltstone Basilisk~?BoG'J?B;GS/?BIFg3
4150~Saltstone Gazer~?@sFsE
4151~Saltstone Crystalhide~?@uFm??B3FoE?BNF:G
4154~Salt Flats Scavenger~?BDEt)?BkG<#
4155~Idriana~OfSU'#
4158~Salt Flats Vulture~?B%F?)?@lFk*
4163~Syurna~OfqU,#
4197~Ken'zigla~@O'Nd#
4198~Braelyn Firehand~@QUQ`#
4200~Laird~=^`P]#
4201~Ziz Fizziks~@QGP:#
4202~Gerenzo Wrenchwhistle~@S$O_#
4205~Dorion~Og*T|#
4212~Telonis~OfqTL#
4214~Erion Shadewhisper~OfkU2#
4215~Anishar~OfrU*#
4217~Mathrengyl Bearwalker~Og)U0#
4218~Denatharion~Og*U1#
4219~Fylerian Nightwing~Og)U4#
4241~Mydrannul~OfOT?#
4256~Golnir Bouldertoe~MD|Lz#
4260~Venture Co. Shredder~84JN1#84gMl#
4273~Keeper Ordanus~>UKK;#
4275~Archmage Arugal~]#####
4276~Piznik~@QXNq#
4280~Scarlet Preserver~*UpMs<
4281~Scarlet Scout~*UcMnF
4282~Scarlet Magician~*UgMnJ
4323~Searing Hatchling~CEAGpDCElGxA
4324~Searing Whelp~CE^GnACDpGc+
4328~Firemane Scalebane~CEZHv2CE:G)=CDvF]H
4329~Firemane Scout~CEjH0<CEjHgFCEQGK3
4331~Firemane Ash Tail~CEbHn<CEiH1=
4359~Mirefin Murloc~CIdF^H
4361~Mirefin Muckdweller~CJ3FI<CJAEv.
4362~Mirefin Coastrunner~CIdF_G
4376~Darkmist Spider~CI7IXICI6I4C
4378~Darkmist Recluse~CI8I]5CI-I8+
4379~Darkmist Silkspinner~CI7IOG
4397~Mudrock Spikeshell~CJ>F*ICJ>F[5
4401~Muckshell Clacker~CGHFC:CF(Fk6
4402~Muckshell Snapclaw~CG'FCHCFXF1A
4403~Muckshell Pincer~CE`F4CCF&Fj<
4414~Darkfang Venomspitter~CI6FC/CHoHn,
4415~Giant Darkfang Spider~CG7GH@CFjFl=
4420~Overlord Ramtusk~f#####
4421~Charlga Razorflank~f#####
4424~Aggem Thorncurse~f#####
4444~Deathstalker Vincent~]#####
4451~Auld Stonespire~NL]Oh#
4452~Kravel Koalbeard~?AXFs#
4453~Wizzle Brassbolts~?AYFp#
4454~Fizzle Brassbolts~?AYFp#
4455~Red Jack Flint~;G.M`#
4456~Fiora Longears~CGHER#
4459~Murkgill Oracle~84LOG'
4466~Vilebranch Scalper~/PKGF-/OzEr1/P4F<-
4467~Vilebranch Soothsayer~'NwGs@/OyEs&
4479~Fardel Dabyrie~'M+I##
4480~Kenata Dabyrie~'M7I$#
4481~Marcel Dabyrie~'M-I4#
4483~Moktar Krin~?BMGs#
4484~Feero Ironhand~>VQOr#
4485~Belgrom Rockmaul~LSkDw#
4486~Genavie Callow~PRvP%#
4488~Parqual Fintallas~PRbP1#
4495~Gnome Pit Boss~?AZFu#
4496~Goblin Pit Boss~?A[F`#
4498~Maurin Bonesplitter~ALtS]#
4500~Overlord Mok'Morokk~CHNI'#
4501~Draz'Zilb~CHCHy#
4502~Tharg~CHOHw#
4503~Mudcrush Durtfeet~CGzI3#
4508~Willix the Importer~f#####
4510~Heralath Fallowbrook~f#####
4514~Raging Agam'ar~f####Ef####*
4521~Treshala Fallowbrook~Of/TA#
4538~Kraul Bat~f####6
4539~Greater Kraul Bat~f####4
4544~Krueg Skullsplitter~BEkOm#
4548~Steelsnap~?E2Ll#
4551~Michael Garrett~PRwP&#
4556~Gordon Wendham~PS%P*#
4563~Kaal Soulreaper~PSFOT#
4567~Pierce Shackleton~PSIOV#
4568~Anastasia Hartwell~PSNOV#
4576~Josef Gregorian~PS3Os#
4583~Miles Dexter~PRYOV#
4586~Graham Van Talen~PRWOj#
4593~Christoph Walker~PSGPF#
4595~Baltus Fowler~PSDPE#
4606~Aelthalyste~PSEPA#
4607~Father Lankester~PSHPA#
4618~Martek the Exiled~(@HHO#
4619~Geltharis~>V6I8#
4629~Trackmaster Zherin~?ATFP#
4630~Pozzik~?AaF^#
4631~Wharfmaster Lozgil~8/`P^#
4632~Kolkar Centaur~AM1Q{7AM[Qw/
4633~Kolkar Scout~AMdQ{FAM0Qw+
4634~Kolkar Mauler~AMPQ]D
4635~Kolkar Windchaser~AMfQf7AM8QUC
4663~Burning Blade Augur~ANpS7IANISQH
4664~Burning Blade Reaver~ANXS7BANCSY:
4665~Burning Blade Adept~ANWSKI
4668~Burning Blade Summoner~$K6Pj<AK-SX5
4670~Hatefury Rogue~ANyQG?AOhQO-AOAQ[3
4671~Hatefury Trickster~AO3Q'=ANtQS+
4672~Hatefury Felsworn~AO.QJGANXQA.AO_QL/
4673~Hatefury Betrayer~AN|Q,JAOFQZ8
4674~Hatefury Shadowstalker~ANnQ4HAOCQ)8
4675~Hatefury Hellcaller~AO@QKHANrQ5=AO>Px)
4676~Lesser Infernal~AJ}SLCAK[SUA
4678~Mana Eater~AKvS^+
4679~Nether Maiden~AKZSlDAKfSJ#
4680~Doomwarder Captain~AJuSb.
4681~Mage Hunter~AKHS8B
4682~Nether Sister~AK;SI+AJjSY#
4684~Nether Sorceress~AJtSb0
4685~Ley Hunter~$K;PpAAJjSX0
4686~Deepstrider Giant~AN;R8#
4687~Deepstrider Searcher~ANmU^#
4696~Scorpashi Snapper~ANPQ`JANqR1G
4697~Scorpashi Lasher~ALNQhHALmRv2
4699~Scorpashi Venomlash~AKZRfBAJ{U{(
4700~Aged Kodo~AO1TD'AMgSw'
4706~Razzeric~?A`F[#
4708~Shreev~D?YG0#
4711~Slitherblade Naga~ANtU4G
4712~Slitherblade Sorceress~ANxU],AP#V*#AO?Uc#
4713~Slitherblade Warrior~ANvULBAOPUQ)
4714~Slitherblade Myrmidon~AO{UZ>AO^U{FAO.UZJ
4716~Slitherblade Tidehunter~AOoUz2AOmUO*
4718~Slitherblade Oracle~AO{V')AOjUM#
4719~Slitherblade Sea Witch~AOhUx<AOpUH*
4721~Zangen Stonehoof~NLhO@#
4722~Rau Cliffrunner~?C:I{#
4783~Dawnwatcher Selgorm~OfmT_#
4784~Argent Guard Manados~OfnTa#
4786~Dawnwatcher Shaedlass~OflT`#
4787~Argent Guard Thaelrid~g#####
4788~Fallenroot Satyr~>XsQM1
4789~Fallenroot Rogue~>XvQ;?
4791~Nazeer Bloodpike~CHTI2#
4792~"Swamp Eye" Jarl~CHsFm#
4794~Morgan Stern~CGFES#
4798~Fallenroot Shadowstalker~g####Cg####)
4802~Blackfathom Tide Priestess~>XvQK>
4809~Twilight Acolyte~g####-
4810~Twilight Reaver~g####4
4811~Twilight Aquamancer~g####5
4820~Blindlight Oracle~g####(
4832~Twilight Lord Kelris~g#####
4834~Theramore Infiltrator~CHvHLICI-HkECH5Hb=
4841~Deadmire~CFQGX#
4844~Shadowforge Surveyor~(ArHYJ(A}H8/
4845~Shadowforge Ruffian~(AmHfE
4846~Shadowforge Digger~(ApHZH
4854~Grimlok~k#####
4880~"Stinky" Ignatz~CIVGm#
4921~Guard Byron~CGBEU#
4926~Krog~CHKI&#
4941~Caz Twosprocket~CG#Ee#
4943~Mosarn~NL?OB#
4944~Captain Garran Vimes~CG0E@#
4947~Theramore Lieutenant~CF}EC<CG:Ea#
4948~Adjutant Tesoran~CG4EB#
4949~Thrall~LSdF<#
4959~Jorgen~K;OP@#
4960~Bishop DeLavey~K<TP3#
4961~Dashel Stonefist~K<1PH#
4962~Tapoke "Slim" Jahn~;F|MZ#
4963~Mikhail~;FyMY#
4964~Commander Samaul~CG/EB#
4966~Private Hendel~CI$H##
4967~Archmage Tervosh~CG,ES#
4968~Lady Jaina Proudmoore~CG-ET#
4982~Thomas~K<SQC#
4983~Ogron~CH)HP#
4984~Argos Nightwhisper~K;xQs#
5056~Deviate Dreadfang~d####Hd####4d####+
5081~Connor Rivers~K;7Q>#
5082~Vincent Hyal~;FtMm#
5083~Clerk Lendry~CG3EC#
5087~Do'gol~CHSI$#
5089~Balos Jacken~CFcI)#
5111~Innkeeper Firebrew~MDbMT#
5117~Regnus Thundergranite~MD@L]#
5142~Braenna Flintcrag~ME3MJ#
5143~Toldren Deepiron~ME2MH#
5144~Bink~ME4ME#
5145~Juli Stormkettle~ME6MG#
5149~Brandur Ironhammer~ME7ML#
5150~Nissa Firestone~MDZLt#
5159~Daryl Riknussun~MDrLl#
5161~Grimnur Stonebrand~ME6M$#
5164~Grumnus Steelshaper~MDkL|#
5165~Hulfdan Blackbeard~ME-Ly#
5172~Briarthorn~ME7L|#
5174~Springspindle Fizzlegear~MDjL_#
5204~Apothecary Zinge~PR_P?#
5226~Murk Worm~Q####J
5228~Saturated Ooze~Q####C
5229~Gordunni Ogre~BGNO}JBFcOu1BFXO33
5232~Gordunni Brute~BGAOy@BDLR,IBF]O=A
5234~Gordunni Mauler~BDJR-BBCXRD3
5236~Gordunni Shaman~BCGR8GBC,Qg2BBaR(/
5237~Gordunni Ogre Mage~BG3Ot2BFdOn1BFZO44
5239~Gordunni Mage-Lord~BC)RAIBC,Qr+
5240~Gordunni Warlock~BDER1:BCTRG>BBmRI?
5243~Cursed Atal'ai~98MFX:
5244~Zukk'ash Stinger~BCYP74BC[OT=
5245~Zukk'ash Wasp~BCfP(G
5246~Zukk'ash Worker~BCyP%C
5249~Woodpaw Mongrel~BFEP>4BD^PZI
5251~Woodpaw Trapper~BF=PF>BDfP^;
5253~Woodpaw Brute~BF7P>9BDbPW<
5256~Atal'ai Warrior~Q####G
5258~Woodpaw Alpha~BDjQG1BDRPu+BDJP=>
5259~Atal'ai Witch Doctor~Q####JQ####=
5260~Groddoc Ape~BD%RKFBDQRa;
5262~Groddoc Thunderer~BGnTwHBFlSqF
5272~Grizzled Ironfur Bear~BCtPcJBE=SNH
5274~Ironfur Patriarch~BGjT[ABG1So;
5276~Sprite Dragon~BGsTk-BI4Ta#
5278~Sprite Darter~BE<PwHBE8QM8
5292~Feral Scar Yeti~BDDR{>BD=SG.
5293~Hulking Feral Scar~BD)ST=
5295~Enraged Feral Scar~BD0SSH
5296~Rage Scar Yeti~BG#SH3BFlS*)
5297~Elder Rage Scar~BFlS'4
5299~Ferocious Rage Scar~BF}SIHBFgS$/
5317~Jademir Oracle~BI6SU@BHNSiI
5319~Jademir Tree Warder~BIISVIBI9T+2
5320~Jademir Boughguard~BIASnDBI-SF<
5331~Hatecrest Warrior~BD^WL7BDhW&9
5332~Hatecrest Wave Rider~BDSWC;BDUVB#
5335~Hatecrest Screamer~BDbWAIBDNVq9
5353~Itharius~)7]Im#
5357~Land Walker~BGpUSH
5362~Northspring Harpy~BHiUAI
5363~Northspring Roguefeather~BHlU*.BHUU`-BI%UR3
5364~Northspring Slayer~BHdU]HBI0UK#BHmU;#
5366~Northspring Windcaller~BHnUO<
5384~Brohann Caskbelly~K<]PX#
5385~Watcher Mahar Ba~)7$G^#
5386~Acolyte Dellis~K;jQ=#
5387~High Explorer Magellas~ME*L]#
5391~Galen Goodward~79KG2#
5393~Quartermaster Lungertz~)6uGf#
5394~Neeka Bloodscar~(@[JM#
5395~Felgur Twocuts~ALNS8#
5396~Captain Pentigast~AOeR4#
5397~Uthek the Wise~AK2U8#
5398~Warug~AKvQD#
5411~Krinkle Goodsteel~D?KG)#
5412~Gurda Wildmane~ALNS8#
5413~Furen Longbeard~K<ePj#
5414~Apothecary Faustin~58KL'#
5416~Infiltrator Marksen~98=H9#
5418~Deathstalker Zraedus~58IL%#
5419~Glasshide Basilisk~D>{H6FD@#Hf@
5420~Glasshide Gazer~G><HsDD<dFRD
5421~Glasshide Petrifier~G<eJGCD<CJwI
5428~Roc~D>dGE1D?FGG;
5429~Fire Roc~D>@H2JD=oGVJ
5430~Searing Roc~D;<I?-D<7I|1
5432~Giant Surf Glider~D9tE^5D9JGL<
5458~Centipaar Worker~G=hI{DG>4IZB
5459~Centipaar Tunneler~G>+Ia9G=eIy>
5460~Centipaar Sandreaver~G>,If8G=aJ(<
5461~Sea Elemental~BF@U=1BFYU{@
5462~Sea Spray~BDSTDHBCsT?E
5464~Watchmaster Sorigal~58$Lg#
5467~Deep Dweller~D;]Dq#
5472~Dunemaul Enforcer~D=#Hv?D<OI);D:{Hq9
5474~Dunemaul Brute~D=(HmJD<bHRJD<PI05
5476~Watcher Biggs~98&I0#
5477~Noboru the Cudgel~98uG`#
5479~Wu Shen~K</P2#
5480~Ilsa Corbin~K</P2#
5481~Thistleshrub Dew Collector~D;cJFBD;FJa,
5485~Thistleshrub Rootshaper~D;_JHJ
5489~Brother Joshua~K<QQD#
5490~Gnarled Thistleshrub~D;aJHHD;vJf#D;8J_#
5491~Arthur the Faithful~K<FQC#
5497~Jennea Cannon~K;MQC#
5505~Theridran~K<%Qs#
5515~Einris Brightspear~K<gPa#
5518~Lilliam Sparkspindle~K<uPs#
5520~Spackle Thornberry~K;PQg#
5543~Clarice Foster~NM0Ow#
5566~Tannysa~K;QQ3#
5591~Dar~98.H7#
5592~Tok'Kar~97?FC#
5593~Katar~97AF8#
5594~Alchemist Pestlezugg~D?]G1#
5598~Atal'ai Exile~'NHI(#
5600~Khan Dez'hepah~AMaQR#
5601~Khan Jehn~AK+R;#
5602~Khan Shaka~AJ+Tm#
5615~Wastewander Rogue~D>PE]ID>NE->D?(E[(
5616~Wastewander Thief~D?2E7FD@$Eh4
5617~Wastewander Shadow Mage~D>uET:D>PD{ID>QExI
5618~Wastewander Bandit~D?@E72D?vEc4D>|E2E
5622~Ongeku~79AG;/
5623~Wastewander Assassin~D>SEr>D>BE+;D?'E_#
5634~Rhapsody Shindigger~/OxI^#
5635~Falstad Wildhammer~/P&Jx#
5636~Gryphon Master Talonaxe~/P2K-#
5637~Roetten Stonehammer~ME'L]#
5638~Kreldig Ungor~AOmR8#
5639~Craven Drok~LSLEp#
5640~Keldran~LSGFV#
5641~Takata Steelblade~ALnSY#
5642~Vahlarriel Demonslayer~AO`R6#
5643~Tyranis Malem~ANQSU#
5644~Dalinda Malem~ANdSD#
5648~Sandfury Shadowcaster~T####JT####A
5649~Sandfury Blood Drinker~T####HT####J
5650~Sandfury Witch Doctor~T####IT####J
5651~Patrick Garrett~PRwP(#
5667~Venya Marthand~*SRS*#
5675~Carendin Halgar~PS9OV#
5676~Summoned Voidwalker~
5677~Summoned Succubus~
5682~Dalin Forgewright~+MnR`#
5683~Comar Villard~;IuI}#
5688~Innkeeper Renee~*TOO}#
5693~Godrick Farsan~PSHOW#
5694~High Sorcerer Andromath~K;IQF#
5709~Shade of Eranikus~Q#####
5710~Jammal'an the Prophet~Q#####
5712~Zolo~Q####4
5713~Gasher~Q####4
5714~Loro~Q####4
5715~Hukku~Q####4
5716~Zul'Lor~Q####4
5717~Mijan~Q####4
5719~Morphaz~Q#####
5724~Ageron Kargal~*TKP##
5752~Corporal Melkins~AOeR4#
5755~Deviate Viper~d####3
5760~Lord Azrethoc~AKGS2#
5761~Deviate Shambler~d####Fd####4
5765~Ruzan~#N(F*#
5767~Nalpak~%MaJw#
5768~Ebru~%M`Jv#
5769~Arch Druid Hamuul Runetotem~NM-Ni#
5770~Nara Wildmane~NM)No#
5771~Jugkar Grim'rod~AK;S;#
5797~Aean Swiftriver~CG)JC#
5810~Uzzek~#OqGL#
5815~Kurgul~LSREk#
5839~Dark Iron Geologist~1?tKX*1@kK>&
5840~Dark Iron Steamsmith~1@8Lg5
5842~Takk the Leaper~>QjGp#
5843~Slave Worker~1@_LlG1A+L_7
5844~Dark Iron Slaver~1@bLbJ1@.LcF
5846~Dark Iron Taskmaster~1@cLSH1@DLtE
5848~Malgin Barleybrew~%FDJ-#
5850~Blazing Elemental~1@GKo,1@<LH*
5852~Inferno Elemental~1@#Li(1@KM4#
5853~Tempered War Golem~1?qKY21@lK?(
5854~Heavy War Golem~1@TLOD1@CL}=1?uLoI
5855~Magma Elemental~1@>L*@1@VLl8
5856~Glassweb Spider~1?VKX=1@XKHG
5858~Greater Lava Spider~1@CM?H1?GMLD1?jM62
5860~Twilight Dark Shaman~1@`MX9
5861~Twilight Fire Guard~1@^MjF1A%M>G
5862~Twilight Geomancer~1A'MI51@TMz3
5875~Gan'rul Bloodeye~LSUEi#
5878~Thun'grim Firegaze~%NMHF#
5880~Un'Thuwa~#MWDM#
5881~Cursed Sycamore~BC7R|#
5884~Mai'ah~#N(F+#
5885~Deino~LRdF)#
5887~Canaga Earthcaller~#N'F,#
5888~Seer Ravenfeather~$I'Nt#
5891~Minor Manifestation of Earth~#MOEv#$HdMp#
5892~Searn Firewarder~LSdF*#
5893~Minor Manifestation of Fire~#NuFS#
5894~Corrupt Minor Manifestation of Water~+PESQ#
5895~Minor Manifestation of Water~
5899~Brine~CGGKP#
5900~Telf Joolam~#NpFU#
5901~Islen Waterseer~#LLFK#
5905~Prate Cloudseer~?CpI9#
5906~Xanis Flameweaver~NM8P$#
5907~Kranal Fiss~%P'H_#
5908~Grunt Dogran~%KoKR#
5909~Cazul~LSSEl#
5910~Zankaja~LS;F-#
5911~Grunt Logmar~%J/K7#
5937~Vile Sting~?AsGW#
5955~Tooga~D:mJ*#
5974~Dreadmaul Ogre~)7;IR1
5975~Dreadmaul Ogre Mage~)7BIO-
5976~Dreadmaul Brute~)7BIQ0
5982~Black Slayer~)7+I(:)60HS-
5984~Starving Snickerfang~)6{I6C
5985~Snickerfang Hyena~)6'HnD)5xH9C
5988~Scorpok Stinger~)6{I6C)5xH9C
5990~Redstone Basilisk~)6JHHI)6]H'(
5991~Redstone Crystalhide~)5FI86
5992~Ashmane Boar~)6JHHI)6]H'(
5993~Helboar~)5;Ho=
5994~Zayus~LRbF1#
6004~Shadowsworn Cultist~)6FGg=)5nG|@
6005~Shadowsworn Thug~)6FGg=)5nG|@
6006~Shadowsworn Adept~)6FGg=)5nG|@
6011~Felguard Sentry~)5<H+3)5PHM#
6015~Torta~D?iDg#
6018~Ur'kyo~LR`F1#
6019~Hornizz Brimbuzzle~ALAT*#
6030~Thorvald Deepforge~6BJIV#
6031~Tormus Deepforge~MDkM##
6034~Lotherias~OfpTL#
6089~Harry Burlguard~K<>P>#
6090~Bartleby~K<@P?#
6109~Azuregos~EU;B1#
6113~Vejrek~0BYPG#
6114~Muren Stormpike~MD8LZ#
6116~Highborne Apparition~EU}FBE
6117~Highborne Lichling~EV.F;9EUoFW*
6120~Lago Blackwrench~ME3M%#
6121~Remen Marcot~3:FOI#
6122~Gakin the Darkbinder~K;NQh#
6123~Dark Iron Spy~0BDJ{2
6125~Haldarr Satyr~EVaEs3
6126~Haldarr Trickster~EV_Eu7
6127~Haldarr Felsworn~EVaEx8
6128~Vorlus Vilehoof~<eyRW#
6133~Shade of Elura~=^ZQE#
6134~Lord Arkkoroc~EX,?M#
6140~Hetaera~EWyAi#
6142~Mathiel~OfOTW#
6146~Cliff Breaker~EY{?[HEU/AgB
6147~Cliff Thunderer~EZ:?O:EYn@(5
6148~Cliff Walker~EZA?x1EYw>g5
6166~Yorus Barleybrew~7:yJ`#
6167~Chimaera Matriarch~@PRS$#
6168~Roogug~f#####
6169~Klockmort Spannerspan~MDhL`#
6170~Gutspill~56iLr#
6171~Duthorian Rall~K<LQ@#
6172~Henze Faulk~3;1M:#
6173~Gazin Tenorm~K<RQC#
6174~Stephanie Turner~K;nPm#
6175~John Turner~MDVMK#
6176~Bath'rah the Windwatcher~&P#L3#
6177~Narm Faulk~0BXJs#
6178~Muiredon Battleforge~ME4MK#
6179~Tiza Battleforge~ME0ME#
6181~Jordan Stilwell~0D/Mc#
6182~Daphne Stilwell~:5xRu#
6188~Timbermaw Shaman~EYPC-BJYoCO6
6195~Spitelash Siren~EWPBkIEW2CuG
6196~Spitelash Myrmidon~EWgBqGEW-BrH
6198~Blood Elf Surveyor~EY1Ae@
6199~Blood Elf Reclaimer~EY3Af>
6200~Legashi Satyr~EZ$@d6EYKA85
6201~Legashi Rogue~EZ$@b4EYqBA6
6202~Legashi Hellcaller~EY}@Y<EYzBG4
6206~Caverndeep Burrower~l####J
6207~Caverndeep Ambusher~l####D
6208~Caverndeep Invader~0DEQ)&0C{QM#
6212~Dark Iron Agent~l####B
6231~Techbot~0DPQ<#
6232~Arcane Nullifier X-21~l####G
6236~Klannoc Macleod~#K^En#
6238~Big Will~
6244~Takar the Seer~%JLJ2#
6247~Doan Karhan~%JJJ2#
6251~Strahad Farsan~%McG2#
6252~Acolyte Magaz~%MfG4#
6254~Acolyte Wytula~%MeG2#
6266~Menara Voidrender~%McG5#
6268~Summoned Felhunter~
6286~Zarrin~<f-QL#
6293~Jorah Annison~PS*Oi#
6294~Krom Stoutarm~ME3LU#
6301~Gorbold Steelhand~=^{PJ#
6347~Young Wavethrasher~EZJ>WAEZ0>74
6348~Wavethrasher~EY.>;FEXQ=w;
6369~Coralshell Tortoise~EZM>`CEZe@K#
6377~Thunderhead Stagwing~EXrCT1EXcC0J
6378~Thunderhead Skystormer~EYvAHJEY?BIG
6379~Thunderhead Patriarch~EYB@SJEU@BdE
6382~Jubahl Corpseseeker~ME7Lx#
6389~Deathguard Podrig~+PUS(#
6390~Ulag the Cleaver~
6394~Ruga Ragetotem~%J-K6#
6408~Ula'elek~#M^DM#
6410~Orm Stonehoof~NLbOb#
6411~Velora Nitely~PS(P(#
6446~Therzok~LSFEx#
6467~Mennet Carkad~PR]OY#
6494~Tazan~%LIGE#
6497~Astor Hadren~+Q0RM#
6498~Devilsaur~I@zMk#G@tKw#
6499~Ironhide Devilsaur~G>lKw#
6500~Tyrant Devilsaur~G@EJS#G>qLQ#
6504~Thunderstomp Stegodon~I>GN;#G>7Mm#
6505~Ravasaur~G=sK_GG>fK1H
6506~Ravasaur Runner~G>(KUCG>bKGH
6507~Ravasaur Hunter~G?=K%DG?8KHH
6509~Bloodpetal Lasher~G@[K)JG@|Ju.G@EJ^3
6510~Bloodpetal Flayer~G?]KfJGABL*JG@eL$E
6511~Bloodpetal Thresher~G@AK*IG?}J^?G@0Kl<
6512~Bloodpetal Trapper~G@tMG=I?uN74I@(MfA
6513~Un'Goro Stomper~GAAK,JGA5KU1
6514~Un'Goro Gorilla~GAAK,JGA5KU1
6516~Un'Goro Thunderer~GAAK,JGA5KU1
6517~Tar Beast~G@DLf6G@LKc7
6518~Tar Lurker~GA.L|@G@yLGE
6519~Tar Lord~G@mLLAGA:Ll9
6520~Scorching Elemental~G?cL5JG?<Lf:
6521~Living Blaze~G?ULNI
6522~Andron Gant~PRSP6#
6527~Tar Creeper~G@FL_:G@xKE(
6546~Tabetha~CFOGu#
6548~Magus Tirth~?AcFn#
6549~Demon of the Orb~
6550~Mana Surge~
6551~Gorishi Wasp~G>'LbHG=nL6J
6552~Gorishi Worker~G=pLhJG>,L?C
6553~Gorishi Reaver~G=XLbHG=WL2B
6554~Gorishi Stinger~G=ULnAG=nLP#
6568~Vizzklick~D?XG/#
6569~Gnoarn~MDcL^#
6570~Fenwick Thatros~+Q&QU#
6577~Bingles Blastenheimer~6CQG.#
6579~Shoni the Shilent~K<lPq#
6667~Gelkak Gyromast~=a_Mf#
6669~The Threshwackonator 4100~=a4Mq#
6707~Fahrad~&OKKx#
6735~Innkeeper Saelienne~OfzTF#
6736~Innkeeper Keldamyr~<f7Q]#
6740~Innkeeper Allison~K;fPy#
6741~Innkeeper Norman~PS*Oy#
6746~Innkeeper Pala~NLUOS#
6747~Innkeeper Kauth~$J4Na#
6768~Lord Jorach Ravenholdt~&OQKo#
6774~Falkhaan Isenstrider~3;BOB#
6775~Antur Fallow~$H]OY#
6780~Porthannius~<g0Q##
6782~Hands Springsprocket~0AUOg#
6784~Calvin Montague~*T2RB#
6786~Ukor~#N-D{#
6788~Den Mother~=_:NO#
6806~Tannok Frosthammer~0C%N<#
6826~Talvash del Kissel~ME9M7#
6846~Defias Dockmaster~39AO0#
6868~Jarkal Mossmeld~(@_Jb#
6886~Onin MacHammar~0CXPc#
6906~Baelog~k#####
6908~Olaf~k#####
6912~Remains of a Paladin~k#####
6928~Innkeeper Grosk~#P5E&#
6929~Innkeeper Gryshka~LS*EW#
6946~Renzik "The Shiv"~K;pP:#
6966~Lucius~7:dJY#
6986~Dran Droffers~LSfEH#
6987~Malton Droffers~LSfEG#
7009~Arantir~7:cJY#
7010~Zilzibin Drumlore~LSREQ#
7023~Obsidian Sentinel~k#####
7024~Agent Kearnen~56wPn#
7025~Blackrock Soldier~2=IL&F2=NK8)
7029~Blackrock Battlemaster~2>AL7-
7032~Greater Obsidian Elemental~2>KJa32=xL*.
7033~Firegut Ogre~2=qInJ2=dI9G2=GIn-
7034~Firegut Ogre Mage~2=wIVH2>4ItA
7035~Firegut Brute~2=uIUA
7039~War Reaver~2>4K#E2>1JP:
7040~Black Dragonspawn~2=KHr32>WI=E2>2I'3
7041~Black Wyrmkin~2>4I*.2=QHr12=.In'
7044~Black Drake~2>^IL#2=FHh#2=0IN#
7047~Black Broodling~2>KI/D2=qHzD2>]IV'
7051~Malformed Defias Drone~56ePg#
7055~Blackrock Worg~2=FKRE2=LLA#
7071~Cursed Paladin~.L`PP8
7072~Cursed Justicar~.LIPd0
7075~Writhing Mage~.LLPe:
7086~Cursed Ooze~FYQMrI=Y/N*2
7092~Tainted Ooze~FZSM|HF[6MoJ
7093~Vile Ooze~F[ENE0FZoND+
7097~Ironbeak Owl~>XrM'4FYHN##
7098~Ironbeak Screecher~F^iK'JF^-L%>
7099~Ironbeak Hunter~FZXN06FYpMZ)
7100~Warpwood Moss Flayer~F^kK{IF^QK^5
7101~Warpwood Shredder~F^VK[F
7104~Dessecus~F^FKd#
7105~Jadefire Satyr~>X%MnG>XDN22
7106~Jadefire Rogue~=YVNB;
7107~Jadefire Trickster~=^wMWC=^WMp(
7108~Jadefire Betrayer~=^hMdF=^HN,%=_*M@#
7109~Jadefire Felsworn~>X-MvJ>WlMT5=YYNi:
7110~Jadefire Shadowstalker~=YNN?4=Y_Nv4
7111~Jadefire Hellcaller~=^OMy;=_(MY*
7112~Jaedenar Cultist~FZ*N8IFZ.N['
7113~Jaedenar Guardian~FZ2N6EFZ:NX'
7114~Jaedenar Enforcer~F[7N(>FZmNK+
7115~Jaedenar Adept~FZ-N7J
7118~Jaedenar Darkweaver~FZ{N8JF[@N1D
7120~Jaedenar Warlock~F[9N1>FZcN@G
7125~Jaedenar Hound~FZ.NW6FZ.N03
7132~Toxic Horror~F^2Lg>
7135~Infernal Bodyguard~F]$Mq-F[fMC+
7138~Irontree Wanderer~F^ULr#F^AL;#
7139~Irontree Stomper~F^YLd?F^<LH;
7149~Withered Protector~F^2LQ#
7153~Deadwood Warrior~>WPLtJ
7154~Deadwood Gardener~>W]M#B
7155~Deadwood Pathfinder~>WaM,J
7156~Deadwood Den Watcher~F_[K3D
7157~Deadwood Avenger~F_SK+IF_jKH)
7158~Deadwood Shaman~F_CK,IF_gK?8
7161~Wrenix the Wretched~%MWG)#
7207~Doc Mixilpixil~K;sP3#
7233~Taskmaster Fizzule~>R4Hk#
7235~Gnarlpine Mystic~<fhP.:
7269~Scarab~T####JT####G
7272~Theka the Martyr~T#####
7287~Foreman Silixiz~>R/Hx#
7288~Grand Foreman Puzik Gallywix~>R4Hy#
7292~Dinita Stonemantle~MDYM;#
7307~Venture Co. Lookout~>R2Hy&
7308~Venture Co. Patroller~>R1H{#
7310~Mutated Venture Co. Drone~>R2Hz#
7311~Uthel'nay~LRcF'#
7312~Dink~ME4ME#
7313~Priestess A'moora~OepU-#
7315~Darnath Bladesinger~Of^TX#
7316~Sister Aquinne~OfNU=#
7317~Oben Rageclaw~<f+Ro#
7318~Rageclaw~<f@Ri#
7319~Lady Sathrah~<hpS=#<hjRU#
7333~Withered Battle Boar~R####,
7334~Battle Boar Horror~R####-
7358~Amnennar the Coldbringer~R#####
7363~Kum'isha the Collector~)64Hm#
7406~Oglethorpe Obnoticus~8/HPC#
7407~Chief Engineer Bilgewhizzle~D?NFv#
7408~Spigot Operator Luglunket~D?NFv#
7428~Frostmaul Giant~J[)DaEJ[3EO5
7429~Frostmaul Preserver~J[<E8FJZtDcF
7430~Frostsaber Cub~JbNF|CJb@FV/
7431~Frostsaber~Ja{E|AJa]F=E
7432~Frostsaber Stalker~Ja|F@IJabFsI
7438~Winterfall Ursa~J_HD%J
7439~Winterfall Shaman~J_UD)D
7440~Winterfall Den Watcher~J_dD-?J_XIx+
7441~Winterfall Totemic~J^nHI>J_RIS0J_WI}-
7442~Winterfall Pathfinder~J^pH38J_[In;J_RIF1
7447~Fledgling Chillwind~J^mGa:J_fG}#
7448~Chillwind Chimaera~J^/D3HJ`;D8G
7449~Chillwind Ravager~Ja%ECJJa-E{A
7450~Ragged Owlbeast~J_UH[GJ_PGiGJ_bG*0
7451~Raging Owlbeast~J`IE{/J_qEEHJ`DE=;
7452~Crazed Owlbeast~J])DQEJa9DCI
7453~Moontouched Owlbeast~Ja.DXAJ]'DLCJaWDT:
7454~Berserk Owlbeast~J`}D<HJa@DUEJ`yDg$
7457~Rogue Ice Thistle~J_VGeAJ_kG%'
7458~Ice Thistle Yeti~J^qD5IJ_5C[:
7459~Ice Thistle Matriarch~J_9CXFJ_'D%9
7460~Ice Thistle Patriarch~J_4C]@J_-DD6
7461~Hederine Initiate~JZ#E{/JY[E79
7462~Hederine Manastalker~JY8E_EJX{FN-
7463~Hederine Slayer~JZPEB&JZ-E2.
7505~Bloodmage Drazial~)7:Hw#
7506~Bloodmage Lynnore~)7:Hv#
7523~Suffering Highborne~J^uFCHJ_#Fj,
7524~Anguished Highborne~J^mEt6J^WF`9
7564~Marin Noggenfogger~D?LG$#
7572~Fallen Hero of the Horde~)7nHh#
7583~Sprinkle~D?^G/#
7584~Wandering Forest Walker~BGnTg#BF4P.#
7604~Sergeant Bly~T#####
7607~Weegli Blastfuse~T#####
7623~Dispatch Commander Ruag~985H)#
7643~Bengor~98-H6#
7665~Grol the Destroyer~)7@IQ#
7666~Archmage Allistarj~)6QGe#
7667~Lady Sevine~46NI_#
7668~Servant of Razelikh~)5:H%7)53Hf9)5UHX#
7669~Servant of Grol~)7BIS045oI+#
7670~Servant of Allistarj~)6,Gx5)5^Gu#
7671~Servant of Sevine~45zIT,46<Io#
7683~Alessandro Luca~PRpP/#
7724~Senior Surveyor Fizzledowser~D?WG:#
7725~Grimtotem Raider~BECQ8GBF3P|E
7726~Grimtotem Naturalist~BECQ8GBF3P|E
7727~Grimtotem Shaman~BEEQ0>BF*Po-BF4Q9#
7729~Spirit of Kirith~
7736~Innkeeper Shyria~BEdVh#
7740~Gracina Spiritmight~OeqT}#
7750~Corporal Thund Splithoof~
7763~Curgle Cranklehop~D?]Fx#
7764~Troyas Moonbreeze~BEPV]#
7765~Rockbiter~BGwT}#
7766~Tyrion~K<hPK#
7771~Marvon Rivetseeker~D=bFs#
7774~Shay Leafrunner~BI.U]#
7775~Gregan Brewspewer~BGUTV#
7776~Talo Thornhoof~BE`Oi#
7777~Rok Orhan~BEcOo#
7780~Rin'ji~/P&I?#
7783~Loramus Thalipedes~EVAA?#
7784~Homing Robot OOX-17/TN~D;jEe#
7790~Orokk Omosh~LT&Dl#
7792~Aturk the Anvil~LT$Dg#
7793~Ox~LT$Dh#
7794~McGavan~8/PP=#
7795~Hydromancer Velratha~T#####
7798~Hank the Hammer~K<fPp#
7800~Mekgineer Thermaplugg~l#####
7801~Gilveradin Sunchaser~/OxI_#
7802~Galvan the Ancient~84bM5#
7804~Trenton Lighthammer~D?KG*#
7806~Homing Robot OOX-09/HL~/PUGe#
7807~Homing Robot OOX-22/FE~BDLS>#
7825~Oran Snakewrithe~PS1On#
7826~Ambassador Ardalan~)7$G_#
7846~Teremus the Devourer~)5NHs#
7847~Caliph Scorpidsting~D>OEO#
7850~Kernobee~l####9
7852~Pratt McGrubben~BEkVm#
7853~Scooty~8/>PM#
7854~Jangdor Swiftstrider~BEiP'#
7855~Southsea Pirate~D=hCvJD=OC_6
7856~Southsea Freebooter~D=cCtHD=gC>+
7857~Southsea Dock Worker~D=QCX7
7858~Southsea Swashbuckler~D=fCD5D=VCo2
7866~Peter Galen~EVGCw#
7867~Thorkaf Dragoneye~(@9GC#
7868~Sarah Tanner~1?EKW#
7869~Brumn Winterhoof~'LgK:#
7870~Caryssia Moonhunter~BEFMe#
7871~Se'Jib~83GO5#
7872~Death's Head Cultist~%EAJXG%ErJp-
7873~Razorfen Battleguard~%E[JZG%DzJHJ
7874~Razorfen Thornweaver~%E;J]H
7875~Hadoken Swiftstrider~BEmO{#
7876~Tran'rek~D?_G(#
7877~Latronicus Moonspear~BEJVp#
7878~Vestia Moonspear~BETVt#
7879~Quintis Jonespyre~BEaVR#
7880~Ginro Hearthkindle~BESVZ#
7881~Stoley~D?xD`#
7882~Security Chief Bilgewhizzle~D?yDa#
7883~Andre Firebeard~D=VCd#
7884~Fraggar Thundermantle~/P2Ja#
7885~Spitelash Battlemaster~ETM@WBEU,@?A
7900~Angelas Moonbreeze~BEOV[#
7907~Daryn Lightwind~<cjQ_#
7916~Erelas Ambersky~<ckQ^#
7917~Brother Sarno~K<JQ>#
7918~Stone Watcher of Norgannon~
7937~High Tinker Mekkatorque~MDdL_#
7944~Tinkmaster Overspark~MDcL]#
7950~Master Mechanic Castpipe~MDeL]#
7956~Kindal Moonweaver~BEOQC#
7957~Jer'kai Moonweaver~BEOQC#
7977~Gammerita~/OEE)#
7995~Vile Priestess Hexx~'N9Fq#
7997~Captured Sprite Darter~BECQ:$
7999~Tyrande Whisperwind~OewU(#
8021~Orwin Gizzmick~BE[Op#
8022~Thadius Grimshade~)7#Gc#
8026~Thyn'tel Bladeweaver~OfWTR#
8115~Witch Doctor Uzer'i~BEeP'#
8125~Dirge Quikcleave~D?QFt#
8126~Nixx Sprocketspring~D?YFv#
8136~Lord Shalzaru~BBxW/#
8197~Chronalis~D=JE.#
8216~Retherokk the Berserker~'O'G[#
8219~Zul'arek Hatefowler~/OLI2#
8256~Curator Thorius~ME-LY#
8278~Smoldar~1?nM;#
8281~Scald~1@BL4#1@'Ly#
8284~Dorius Stonetender~1?sKU#
8299~Spiteflayer~)5]H8#
8300~Ravage~)61I2;)60H33
8301~Clack the Reaver~45pI=#
8302~Deatheye~)6wI8D46SIE,
8303~Grunter~)6PHQD)6XH)2
8310~Watcher Wollpert~57rLZ#
8359~Ahanu~NLbOS#
8379~Archmage Xylem~EX=Dr#
8380~Captain Vanessa Beltis~ETeB3#
8384~Deep Lurker~Q####H
8385~Mura Runetotem~+PSS-#
8390~Chemist Cuely~PRYPB#
8392~Pilot Xiggs Fuselighter~
8393~Thersa Windsong~PRZPB#
8395~Sanath Lim-yo~EWUD}#
8400~Obsidion~1A+L_#
8403~Jeremiah Payson~PR}Oy#
8405~Ogtinc~EX-CF#
8408~Warlord Krellian~EWACT#
8416~Felix Whindlebolt~0AtP@#
8417~Dying Archaeologist~1A'Lb#
8418~Falla Sagewind~%N-JI#
8420~Kim'jael~EYaB/#
8436~Zamael Lunthistle~1A%M:#
8439~Nilith Lokrav~1?HLc#
8442~Shadowsilk Poacher~1A(Ki$
8444~Trade Master Kovic~1@2M$#
8447~Clunk~1@3M$#
8479~Kalaran Windblade~1@YLk#
8496~Liv Rizzlefix~%M6G6#
8503~Gibblewilt~0D3PU#0C^Pl#
8507~Tymor~ME8M?#
8509~Squire Maltrake~1@YLk#
8516~Belnistrasz~R#####
8517~Xiggs Fuselighter~MD3LZ#
8518~Rynthariel the Keymaster~@TcSJ#
8538~Unseen Servant~-T,EAJ
8539~Eyeless Watcher~-V2DS6-TwG7E
8540~Torn Screamer~-VMHT6-V*I&7
8554~Chief Sharptusk Thornmantle~%HwLZ#
8563~Woodsman~-VoF*9
8564~Ranger~-VnF+8
8565~Pathstrider~-VqF#=
8566~Dark Iron Lookout~1@%M&:1?{L02
8576~Ag'tor Bloodfist~EWKE_#
8579~Yeh'kinya~D@,Db#
8582~Kadrak~%R6JJ#
8583~Dirania Silvershine~<gVQ&#
8584~Iverron~<h9Qg#
8587~Jediga~EWLE[#
8588~Umbranse the Spiritspeaker~J`RD'#
8596~Plaguehound Runt~,T4I-B-T$HhE-SqHK9
8597~Plaguehound~-SwC{I-TSEvA-T#DrE
8598~Frenzied Plaguehound~-U^F=H-VKHq3-V'E<I
8600~Plaguebat~-SyH/I,SLI/F-SkGUG
8601~Noxious Plaguebat~-T<FDJ-T7DpH-TpEiG
8602~Monstrous Plaguebat~-VJF38-V)E?H-UjHl2
8603~Carrion Grub~,U@J#3-T`EfI
8605~Carrion Devourer~-V7DxD-UWF[>
8612~Screecher Spirit~
8659~Jes'rimon~LSkES#
8667~Gusting Vortex~G>'I'#D=bG{#
8737~Linken~GAgLz#
8761~Mosshoof Courser~EY}A.GEU|CZI
8879~Royal Historian Archesonus~MD^M4#
8888~Franclorn Forgewright~2>VL{#
8889~Anvilrage Overseer~1?'MAHV####0
8890~Anvilrage Warden~V####B1?'MAH
8891~Anvilrage Guardsman~V####HV####>
8892~Anvilrage Footman~V####J
8893~Anvilrage Soldier~V####IV####4
8894~Anvilrage Medic~V####HV####E
8895~Anvilrage Officer~V####IV####1
8905~Warbringer Construct~V####<
8906~Ragereaver Golem~V####0
8907~Wrath Hammer Construct~V####2
8929~Princess Moira Bronzebeard~V#####
8956~Angerclaw Bear~>X{M0H>WsKfI
8957~Angerclaw Grizzly~F^3L#FF_5LZGF_MKyA
8958~Angerclaw Mauler~FYkMPAF[SN58
8961~Felpaw Ravager~F^aKk<F]|L37F_XKw#
8962~Hilary~7:`JT#
8965~Shawn~7:`JT#
8977~Krom'Grul~2=iI`#
8981~Malfunctioning Reaver~2=AI3-2>SIc#
8983~Golem Lord Argelmach~V#####
8997~Gershala Nightwhisper~=^kPG#
9017~Lord Incendius~V#####
9019~Emperor Dagran Thaurissan~V#####
9020~Commander Gor'shak~V#####
9021~Kharan Mighthammer~V#####
9023~Marshal Windsor~V#####
9026~Overmaster Pyron~1?9MM#
9033~General Angerforge~V#####
9043~Scarshield Grunt~1>^LW.
9044~Scarshield Sentry~1>YL]8
9045~Scarshield Acolyte~U####9U####7
9047~Jenal~Og)U8#
9056~Fineous Darkvire~V#####
9076~Ghede~NM6Nl#
9077~Warlord Goretooth~(@YJP#
9078~Shadowmage Vivian Lagrave~(@YJ`#
9079~Hierophant Theodora Mulvadania~(@YJ_#
9080~Lexlort~(@YJP#
9081~Galamav the Marksman~(@YJP#
9082~Thal'trak Proudtusk~(@XJ]#
9084~Thunderheart~(@WJ^#
9087~Bashana Runetotem~NM%Ny#
9096~Rage Talon Dragonspawn~U####?
9097~Scarshield Legionnaire~U####HU####9
9116~Eridan Bluewind~>XCLS#
9117~J.D. Collie~GB&M3#
9118~Larion~GAdLt#
9119~Muigin~GA_M,#
9136~Sha'ni Proudtusk~
9162~Young Diemetradon~G@:KDIG@ZJo<
9163~Diemetradon~G>XLgIG?GKnH
9164~Elder Diemetradon~I?%NFGG>VN.I
9165~Fledgling Pterrordax~G?}J.4G>uJ/4
9166~Pterrordax~GA^Ky2G=>M'8G=9Kw4
9167~Frenzied Pterrordax~I?zN_FG?|MLJI>vNk=
9176~Gor'tesh~2=IL=#
9177~Oralius~2<pIB#
9196~Highlord Omokk~U#####
9197~Spirestone Battle Mage~U####'
9198~Spirestone Mystic~U####.
9236~Shadow Hunter Vosh'gajin~U#####
9237~War Master Voone~U#####
9238~Quentin~?AhFn#
9239~Smolderthorn Mystic~U####5
9240~Smolderthorn Shadow Priest~U####:
9241~Smolderthorn Headhunter~U####2
9260~Firebrand Legionnaire~U####.
9263~Firebrand Dreadweaver~U####%
9266~Smolderthorn Witch Doctor~U####4
9267~Smolderthorn Axe Thrower~U####2
9268~Smolderthorn Berserker~U####1
9269~Smolderthorn Seer~U####6
9270~Williden Marshal~GAkM$#
9271~Hol'anyee Marshal~GAkM%#
9272~Spark Nilminer~GAjM(#
9296~Milly Osworth~3;jNy#
9298~Donova Snowden~J^_Im#
9299~Gaeriyan~D@#Fb#
9316~Wenikee Boltbucket~%QCJ7#
9317~Rilli Greasygob~LS}Ds#
9318~Incendosaur~1A'LDG1@[L6(
9336~Boss Copperplug~>RHGi#
9376~Blazerunner~G?NLV#
9377~Swirling Vortex~?C4G-#?BuGR#
9397~Living Storm~D;?GA#D:LJ>#
9448~Scarlet Praetorian~-S'C1B
9454~Xavathras~=YWN|#
9459~Cyrus Therepentous~2>LH`#
9464~Overlord Ror~>W;Lx#
9500~Mistress Nagmara~V#####
9516~Lord Banehollow~F[QNP#
9517~Shadow Lord Fel'dan~F[?N/#
9518~Rakaiah~FZ}N5#
9520~Grark Lorkrub~2>AL8#
9528~Arathandris Silversky~>WuL3#
9529~Maybess Riverbreeze~>X6M.#
9536~Maxwort Uberglint~2>jJZ#
9540~Enohar Thunderbrew~)6yGy#
9543~Ribbly Screwspigot~V#####
9544~Yuka Screwspigot~2>rJU#
9550~Furmund~LS0Ea#
9560~Marshal Maxwell~2<nIA#
9561~Jalinda Sprig~2<jI=#
9562~Helendis Riverhorn~2<oI;#
9563~Ragged John~2>kJ[#
9565~Mayara Brightwing~2<nIA#
9568~Overlord Wyrmthalak~U#####
9598~Arei~
9616~Laris Geardawdle~ME$LR#
9618~Karna Remtravel~GAKLm#
9619~Torwa Pathfinder~G>%Jg#
9620~Dreka'Sur~FZlN^#
9622~U'cha~GAPK%#
9623~A-Me 01~GA;K)#
9660~Agnar Beastamer~/P6Jf#
9676~Tink Sprocketwhistle~l#####
9690~Ember Worg~2=SI*72>OIb#
9693~Bloodaxe Evoker~U####(U####1
9694~Slavering Ember Worg~2=/Jy22=kJ/#
9706~Yorba Screwspigot~D?xDa#
9796~Galgar~#N5F)#
9816~Pyroguard Emberseer~U#####
9817~Blackhand Dreadweaver~U####E
9818~Blackhand Summoner~U####A
9860~Salia~F[@N/#
9861~Moora~F[>N/#
9862~Jaedenar Legionnaire~FZeN@CF[ENH1
9878~Entropic Beast~F[mMlGF[uMC4
9879~Entropic Horror~F[mMlGF[uMC4
9916~Jarquia~98>Ea#
9996~Winna Hazzard~FZoNe#
9997~Spraggle Frock~GAeM'#
9998~Shizzle~GAUL}#
9999~Ringo~G?LLD#
10079~Brave Moonhorn~?E4KA#
10083~Rage Talon Flamescale~U####4
10090~Belia Thundergranite~MD=LZ#
10118~Nessa Shadowsong~<ciQU#
10136~Chemist Fuely~PRWPE#
10176~Kaltunk~#N,F##
10181~Lady Sylvanas Windrunner~PR?P0#
10182~Rexxar~BH?TD#
10184~Onyxia~W#####
10198~Kashoch the Reaver~J[%Dg#
10216~Gubber Blump~=^YPe#
10219~Gwennyth Bly'Leggonde~=^SP_#
10220~Halycon~U#####
10257~Bijou~U#####
10260~Kibler~2>rJV#
10267~Tinkee Steamboil~2>jJY#
10296~Vaelan~
10300~Ranshalla~J]1Dk#
10301~Jaron Stoneshaper~J`6FQ#
10302~Krakle~G?IN+#
10303~Storm Shadowhoof~J_DD{#
10304~Aurora Skycaller~-V[E}#
10305~Umi Rumplesnicker~J_LE/#
10306~Trull Failbane~FZlN_#
10307~Witch Doctor Mau'ari~J_ED{#
10318~Blackhand Assassin~U####<
10319~Blackhand Iron Guard~U####B
10321~Emberstrife~CD,F`#
10323~Murkdeep~
10363~General Drakkisath~U#####
10366~Rage Talon Dragon Guard~U####?
10372~Rage Talon Fire Tongue~U####;U####&
10376~Crystal Fang~U#####
10377~Elu~?CKJ+#
10381~Ravaged Cadaver~[####H[####1
10382~Mangled Cadaver~[####I[####6
10384~Spectral Citizen~[####C
10387~Vengeful Phantom~[####$
10393~Skul~[#####[#####
10398~Thuzadin Shadowcaster~[####E
10400~Thuzadin Necromancer~[####A
10405~Plague Ghoul~[####F[####B
10406~Ghoul Ravener~[####D
10407~Fleshflayer Ghoul~[####D
10408~Rockwing Gargoyle~[####@[#####
10409~Rockwing Screecher~[####@[#####
10412~Crypt Crawler~[####:
10413~Crypt Beast~[####A
10414~Patchwork Horror~[####/[#####
10416~Bile Spewer~[####2
10417~Venom Belcher~[####1
10418~Crimson Guardsman~[####:
10420~Crimson Initiate~[####9
10422~Crimson Sorcerer~[####D
10423~Crimson Priest~[####+
10424~Crimson Gallant~[####:
10425~Crimson Battle Mage~[####1
10426~Crimson Inquisitor~[####0
10427~Pao'ka Swiftmountain~?C}Lf#
10428~Motega Firemane~?DRLE#
10430~The Beast~U#####
10431~Gregor Greystone~J_?E)#
10432~Vectus~X#####
10436~Baroness Anastari~[#####
10437~Nerub'enkan~[#####
10438~Maleki the Pallid~[#####
10440~Baron Rivendare~[#####
10460~Prospector Ironboot~D?xDc#
10463~Shrieking Banshee~[####E
10464~Wailing Banshee~[####A
10468~Felnok Steelspring~J_BE%#
10472~Scholomance Occultist~X####&
10475~Scholomance Student~X####,
10477~Scholomance Necromancer~X####2X####&
10486~Risen Warrior~X####$
10487~Risen Protector~X####1
10488~Risen Construct~X####,
10491~Risen Bonewarder~X####%
10500~Spectral Teacher~X####'
10502~Lady Illucia Barov~X#####
10503~Jandice Barov~X#####
10504~Lord Alexei Barov~X#####
10505~Instructor Malicia~X#####
10506~Kirtonos the Herald~
10507~The Ravenian~X#####
10508~Ras Frostwhisper~X#####
10516~The Unforgiven~[#####
10537~Cliffwatcher Longhorn~?C@J$#
10539~Hagar Lightninghoof~?CCJ.#
10541~Krakle's Thermometer~G?FLk6G?bLT#G?WL4#
10556~Lazy Peon~#N3E]:#NwF)B#NnEV/
10558~Hearthsinger Forresten~[####=
10559~Lady Vespia~>XYQz#>WdQN#
10596~Mother Smolderweb~U#####
10605~Scarlet Medic~*SVLR@,T*KH$,S_Kq#
10616~Supervisor Raelen~3:GLW#
10637~Malyfous Darkhammer~J_AE.#
10638~Kanati Greycloud~?DTLG#
10645~Thalia Amberhide~?C;I}#
10646~Lakota Windsong~?DuJi#
10647~Prince Raze~>UrI6#>UbHi#
10648~Xavaric~=^FN,#
10664~Scryer~J]SFI#
10665~Junior Apothecary Holland~*TcPI#
10666~Gordo~*T?Qq#
10667~Chromie~,RaLY#
10668~Beaten Corpse~%KNJ2#
10678~Plagued Hatchling~X####+
10684~Remorseful Highborne~J^gEt#
10696~Refuge Pointe Defender~'L`IoF
10717~Temporal Parasite~
10737~Shy-Rotam~
10738~High Chief Winterfall~J_FCe#
10739~Mulgris Deepriver~,RmK8#
10740~Awbee~U#####
10776~Finkle Einhorn~
10778~Janice Felstone~*SNLc#
10781~Royal Overseer Bauhaus~PS#Ou#
10782~Royal Factor Bathrilor~K<JQ)#
10799~Warosh~U#####
10802~Hitah'ya the Keeper~'MiG'#
10806~Ursius~J`rD^#
10807~Brumeran~J]@Ds#
10811~Archivist Galford~[#####
10814~Chromatic Elite Guard~U####%
10826~Lord Darkscythe~-V$HA#
10837~High Executor Derrington~*SCMo#
10838~Commander Ashlam Valorfist~,QWL=#
10839~Argent Officer Garush~*SFMo#
10840~Argent Officer Pureheart~,QYL;#
10856~Argent Quartermaster Hasana~*SHMn#
10857~Argent Quartermaster Lightspark~,QXL<#
10877~Courier Hammerfall~MDALs#
10878~Herald Moonstalker~OevTp#
10879~Harbinger Balthazad~PR}P%#
10880~Warcaller Gorlach~LS.Ei#
10881~Bluff Runner Windstrider~NL^OV#
10896~Arnak Grimtotem~?DsJh#
10901~Lorekeeper Polkelt~X#####
10902~Andorhal Tower One~,RDLT#
10903~Andorhal Tower Two~,RdL@#
10904~Andorhal Tower Three~,RuL/#
10905~Andorhal Tower Four~,RGKv#
10916~Winterfall Runner~J_kJB$F_mKG#
10917~Aurius~[#####
10918~Lorax~JZ^Da#
10920~Kelek Skykeeper~>XALU#
10921~Taronn Redfeather~>XBLX#
10922~Greta Mosshoof~>X>LT#
10924~Ivy Leafrunner~>XBLW#
10926~Pamela Redpath~-RaGL#
10927~Marlene Redpath~,QwKa#
10929~Haleh~J^%F/#
10936~Joseph Redpath~
10941~Wizlo Bearingshiner~?DQLF#
10976~Jeziba~,R`LZ#
10977~Quixxil~GA`M'#
10978~Legacki~J_BE&#
10981~Frostwolf~Y####8Y####(
10982~Whitewhisker Vermin~Y####H
10986~Snowblind Harpy~Y####2Y####=
10987~Irondeep Trogg~Y####<
10990~Alterac Ram~Y####JY####+
10992~Enraged Panther~?E%L:#
10997~Cannon Master Willey~[#####
11016~Captured Arko'narin~FZVNM#
11019~Jessir Moonbow~>X?LS#
11020~Remains of Trey Lightforge~F[#N3#
11022~Alexi Barov~*S3Mp#
11023~Weldon Barov~,QXL7#
11033~Smokey LaRue~-TVC_#
11034~Lord Maxwell Tyrosus~-TVCU#
11035~Betina Bigglezink~-TMCW#
11036~Leonid Barthalomew the Revered~-TVCU#
11038~Caretaker Alen~-T7Cg#
11039~Duke Nicholas Zverenhoff~-TLCW#
11043~Crimson Monk~[####0
11053~High Priestess MacDonnell~,QTL;#
11055~Shadow Priestess Vandis~*S1Mp#
11056~Alchemist Arbington~,QXL=#
11057~Apothecary Dithers~*SAMn#
11063~Carlin Redpath~-TLCW#
11064~Darrowshire Spirit~
11079~Wynd Nightchaser~J`6FT#
11122~Restless Soul~
11140~Egan~-UzIB#
11146~Ironus Coldsteel~MDjL|#
11177~Okothos Ironrager~LT#Dj#
11178~Borgosh Corebender~LT#Dk#
11191~Lilith the Lithe~J_PE)#
11192~Kilram~J_QE)#
11193~Seril Scourgebane~J_PE)#
11216~Eva Sarkhoff~,R8I_#
11218~Kerlonian Evershade~=ZTOR#
11219~Liladris Moonriver~>VkOf#
11257~Scholomance Handler~X####(
11259~Nataka Longhorn~ALfS?#
11261~Doctor Theolen Krastinov~X#####
11286~Magistrate Marduke~,R5I[#
11318~Ragefire Trogg~a####;
11319~Ragefire Shaman~a####9
11322~Searing Blade Cultist~a####J
11324~Searing Blade Warlock~a####A
11373~Razzashi Cobra~Z####&
11378~Foreman Thazz'ril~#N+Ep#
11380~Jin'do the Hexxer~Z#####
11382~Bloodlord Mandokir~Z#####
11388~Witherbark Speaker~Z#####
11390~Skullsplitter Speaker~Z#####
11397~Nara Meideros~K<'Qu#
11401~Priestess Alathea~OewU'#
11406~High Priest Rohan~ME5MI#
11407~Var'jun~$JCN]#
11438~Bibbly F'utzbuckle~AMqR[#
11451~Wildspawn Satyr~c####6c####3
11452~Wildspawn Rogue~c####=
11453~Wildspawn Trickster~c####;
11456~Wildspawn Shadowstalker~c####:c####/
11458~Petrified Treant~c####Hc####&
11470~Eldreth Sorcerer~c####D
11471~Eldreth Apparition~c####H
11472~Eldreth Spirit~c####I
11486~Prince Tortheldrin~c#####
11496~Immol'thar~c#####
11518~Jergosh the Invoker~a#####
11519~Bazzalan~a#####
11520~Taragaman the Hungerer~a#####
11536~Quartermaster Miranda Breechlock~-TKCV#
11548~Loh'atu~EUKFs#
11551~Necrofiend~X####+
11554~Grazle~>X(LX#
11555~Gorn One Eye~F`)Ji#
11556~Salfa~J_jJD#
11557~Meilosh~F`(Jc#
11558~Kernda~F`#Je#
11561~Undead Ravager~AJTRLJAJNRu0
11562~Drysnap Crawler~AK'VM<AN<UMH
11563~Drysnap Pincer~AN8U^JAK5VbG
11577~Whirlwind Stormwalker~AM>SU=ALzTa1
11578~Whirlwind Shredder~AK=Rd@AK(Ul1
11596~Smeed Scrabblescrew~ALARi#
11600~Irondeep Shaman~Y####<
11610~Kirsta Deepshadow~,U/KH#
11611~Cavalier Durgen~,UIK,#
11613~Huntsman Radley~,T[Jp#
11615~Mickey Levine~*S/Mn#
11616~Nathaniel Dumah~,QRL7#
11622~Rattlegore~X#####
11624~Taiga Wisemane~AKuV<#
11625~Cork Gizelton~AMvRn#
11626~Rigger Gizelton~AMuRo#
11627~Tamed Kodo~
11629~Jessica Redpath~J_?E)#
11658~Molten Giant~b####*b####>b####9
11659~Molten Destroyer~b####:b####/
11661~Flamewaker~b####$
11668~Firelord~b####Hb####Jb####,
11673~Ancient Core Hound~b####;b####@b#####
11688~Cursed Centaur~ALKUn#
11698~Hive'Ashi Stinger~I@$Q+II@sQL:
11711~Sentinel Aynasha~=Y5O>#
11715~Talendria~AOqR$#
11721~Hive'Ashi Worker~IAIQh<I@tQC9
11722~Hive'Ashi Defender~IAJQsCI@iQJB
11725~Hive'Zora Waywatcher~I?/S4HI>vRTD
11726~Hive'Zora Tunneler~I>PSA(I?BSC6
11727~Hive'Zora Wasp~I>zSTII>}R6-
11730~Hive'Regal Ambusher~I=3P?;I>8P+J
11731~Hive'Regal Burrower~I>:P/BI=vQ#0
11732~Hive'Regal Spitfire~I>5Q'II=1PC8
11734~Hive'Regal Hive Lord~I=VP??I>1PfC
11735~Stonelash Scorpid~IA#PDGI@iRGG
11736~Stonelash Pincer~I>|QCII@;RRG
11737~Stonelash Flayer~I>LRNII>0S0J
11738~Sand Skitterer~IA(PeIIALQ,:
11739~Rock Stalker~I>2QjJI>7RRG
11740~Dredge Striker~IABPyJI@`P_GI@RR3D
11741~Dredge Crusher~I?}ReBI?=R*II?8Q;I
11744~Dust Stormer~I@jSSHIA?RgG
11746~Desert Rumbler~IANS;E
11754~Meggi Peppinrocker~J_FE2#
11755~Harlo Wigglesworth~J_DE,#
11758~Andi Lynn~D?XFq#
11777~Shadowshard Rumbler~ALcV)<
11778~Shadowshard Smasher~ALgV*7
11790~Putridus Satyr~_####J
11791~Putridus Trickster~_####=_####B
11799~Tajarri~HayJP#
11801~Rabine Saturna~HaiIe#
11802~Dendrite Starblaze~Hb;IO#
11803~Twilight Keeper Exeter~I=gSo#
11804~Twilight Keeper Havunth~I@%Qw#
11806~Sentinel Onaeya~>VbOm#
11811~Narain Soothfancy~D@ODz#
11820~Locke Okarr~>T(J*#
11821~Darn Talongrip~@O(Nd#
11823~Vark Battlescar~AKiVS#
11832~Keeper Remulos~HatJR#
11833~Rahauro~NM,N{#
11834~Maur Grimtotem~a#####
11836~Captured Rabid Thistle Bear~
11856~Kaya Flathoof~@OfNa#
11857~Makaba Flathoof~@NqMB#
11858~Grundig Darkcloud~@OcN`#
11860~Maggran Earthbinder~@QPQS#
11861~Mor'rogal~@Q=QS#
11862~Tsunaman~@Q<QR#
11863~Azore Aldamort~AN^T{#
11864~Tammra Windfield~@QcQQ#
11872~Myranda the Hag~,Q{KR#
11877~Roon Wildmane~AK]VB#
11878~Nathanos Blightcaller~-SYH>#
11881~Twilight Geolord~I?vR&:I@HS(?I=oSV>
11896~Borelgore~-V)Er#
11897~Duskwing~-StGx#
11898~Crusader Lord Valdelmar~-S-C9#
11910~Grimtotem Ruffian~@O]MdC
11911~Grimtotem Mercenary~@OVMi@
11912~Grimtotem Brute~@OeN8A@OaNj5
11920~Goggeroc~
11921~Besseleth~@PaPu8
11936~Artist Renfray~,R.J+#
11937~Demon Portal Guardian~
11939~Umber~Hb,J*#
11940~Merissa Stilwell~3;^O5#
11941~Yori Crackhelm~0AYP1#
11942~Orenthil Whisperwind~<gFQ;#
11943~Magga~#N%F%#
11944~Vorn Skyseer~$H|Nx#
11945~Claire Willower~*SRRz#
11988~Golemagg the Incinerator~b#####
12017~Broodlord Lashlayer~e#####
12031~Mai'Lahii~AK_VX#
12046~Gor'marok the Ravager~D<NHY#
12056~Baron Geddon~b#####
12057~Garr~b#####
12096~Stormpike Quartermaster~Y#####
12097~Frostwolf Quartermaster~Y#####
12098~Sulfuron Harbinger~b#####
12101~Lava Surger~b####;b####2b####+
12118~Lucifron~b#####
12126~Lord Tirion Fordring~
12159~Korrak the Bloodrager~
12178~Tortured Druid~I?TP=FI?4P90
12179~Tortured Sentinel~I?OP8H
12201~Princess Theradras~_#####
12236~Lord Vyletongue~_#####
12238~Zaetar's Spirit~
12247~Scourge Structure~-V]HV#-VhGB#-VQGv4
12248~Infiltrator Hameya~-VyDQ#
12250~Zaeldarr the Outcast~-S%H7#
12258~Razorlash~_#####
12259~Gehennas~b#####
12262~Ziggurat Protector~-V[HV#-VPGv6
12264~Shazzrah~b#####
12277~Melizza Brimbuzzle~ALtUL#
12297~Cured Gazelle~
12299~Cured Deer~
12336~Brother Crowley~K<VQ9#
12337~Crimson Courier~-UcER#
12339~Demetria~-S+C=#
12340~Drulzegar Skraghook~AKXVR#
12384~Augustus the Touched~-U{IB#
12396~Doomguard Commander~)49III)57HC-
12423~Guard Roberts~3:>O0#
12425~Flint Shadowmore~,QTL5#
12427~Mountaineer Dolf~0BpNJ#
12428~Deathguard Kel~*TqP9#
12429~Sentinel Shaya~<eyQK#
12430~Grunt Kor'ja~#OnDp#
12432~Old Vicejaw~+OwR+#
12433~Krethis Shadowspinner~+R]Sj#
12474~Emeraldon Boughguard~EVUG,@>VNGW7
12475~Emeraldon Tree Warder~>VOGXD
12476~Emeraldon Oracle~>VOG]GEVSG&/
12477~Verdantine Boughguard~/Q#Fg7/Q'F6E
12478~Verdantine Oracle~/Q'Fg</Q7F:C
12479~Verdantine Tree Warder~/Q0FmE-Q_Fx#
12497~Dreamroarer~BIKSZ#
12576~Grish Longrunner~?E7KD#
12579~Bloodfury Ripper~@QKS@#
12580~Reginald Windsor~
12658~Adam Lind~;FiN+#
12676~Sharptalon~>SpIZ#
12677~Shadumbra~>U'Kq#
12678~Ursangous~>T:N.#
12696~Senani Thunderheart~>TWIi#
12717~Muglash~>VrQa#
12718~Gurda Ragescar~>ShJ:#
12719~Marukai~>VpQe#
12721~Mitsuwa~>VqQf#
12724~Pixel~>TWIq#
12736~Je'neu Sancrea~>VuQg#
12737~Mastok Wrilehiss~>TcIj#
12738~Nori Pridedrift~0A=Pd#
12757~Karang Amakkar~>VsQc#
12759~Tideress~>SlMB#
12800~Chimaerok~BBMW54BAkVv1
12801~Arcane Chimaerok~BB.VzDBA?Vn7
12802~Chimaerok Devourer~BB/W%GBBpW,'
12803~Lord Lakmaeran~BBdW$#
12816~Xen'Zilla~@O'Nw#
12818~Ruul Snowhoof~>VsMu#
12837~Yama Snowhoof~>T[Ie#
12856~Ashenvale Outrunner~>SjIYJ>SNJ&J
12858~Torek~>SGJM#
12863~Warsong Runner~>VvQ_#
12865~Ambassador Malcin~?EKJa6%E0JL#
12866~Myriam Moonsinger~%DjJ8#
12867~Kuray'bin~>T$J-#
12877~Ertog Ragetusk~>TOIr#
12899~Axtroz~;GdG(#
12900~Somnus~97gFe#
12902~Lorgus Jett~g####)g####4
12919~Nat Pagle~CF:FK#
12920~Doctor Gregory Victor~'M3G^#
12939~Doctor Gustaf VanHowzen~CG.EE#
12944~Lokhtos Darkbargainer~V#####
12997~Monty~
13017~Enthralled Deeprun Rat~
13018~Nipsy~
13019~Burning Blade Seer~ANKSB#
13020~Vaelastrasz the Corrupt~e#####
13153~Commander Mulfort~Y#####
13154~Commander Louis Philips~Y#####
13176~Smith Regzar~Y#####
13220~Layo Starstrike~IA7Ng#
13257~Murgot Deepforge~Y#####
13278~Duke Hydraxis~EUj?8#
13280~Hydrospawn~c#####
13282~Noxxion~_#####
13319~Commander Duffy~Y#####
13320~Commander Karl Philips~Y#####
13417~Sagorne Creststrider~LShF(#
13418~Kaymard Copperpinch~LS-EY#
13429~Nardstrum Copperpinch~PS)Ox#
13431~Whulwert Copperpinch~
13433~Wulmort Jinglepocket~MDPM;#
13444~Greatfather Winter~MDRM<#
13445~Great-father Winter~LS(E]#
13602~The Abominable Greench~&P`O7#&P9O@#&OnNr#
13636~Strange Snowman~&OiN|#
13656~Willow~AMmR]#
13696~Noxxious Scion~
13697~Cavindra~AL4U^#
13698~Keeper Marandis~AOfRN#
13699~Selendra~AK<V2#
13716~Celebras the Redeemed~
13717~Centaur Pariah~AJaSm#
13756~PvP Graveyard Credit Marker~
13776~Corporal Teeka Bloodsnarl~&POM-#
13777~Sergeant Durgen Stormpike~&OWNu#
13778~PvP Tower Credit Marker~
13796~PvP Mine Credit Marker~
13797~Mountaineer Boombellow~Y#####
13798~Jotek~Y#####
13816~Prospector Stonehewer~Y#####&ONN_#
13817~Voggah Deathgrip~&P;M6#
13840~Warmaster Laggrond~&PAM?#
13841~Lieutenant Haggerdin~&OHNf#
13842~Frostwolf Ambassador Rokhstrom~LS%Ee#
13843~Lieutenant Rotimer~MDTM=#
13936~Ravenholdt~&OOL7#
13996~Blackwing Technician~e####@
14026~Trigger Guse~
14027~Trigger Mulverick~
14028~Trigger Jeztor~
14029~Trigger Ichman~
14030~Trigger Slidore~
14031~Trigger Vipore~
14224~7:XT~(@IIQ#(@FGn#
14226~Kaskk~AJdSg#
14229~Accursed Slitherblade~AO3T^#
14272~Snarlflare~7;AIk<7:;J9.
14280~Big Samras~.NKKc#
14305~Human Orphan~
14321~Guard Fengus~c#####
14322~Stomper Kreeg~c#####
14323~Guard Slip'kik~c#####
14325~Captain Kromcrush~c#####
14327~Lethtendris~c#####
14338~Knot Thimblejack~c#####
14347~Highlord Demitrian~IAhSG#
14354~Pusillin~c#####
14355~Azj'Tordin~BFBO_#
14358~Shen'dralar Ancient~c#####
14368~Lorekeeper Lydros~c#####
14373~Sage Korolusk~BEaOv#
14374~Scholar Runethorn~BE`Ve#
14381~Lorekeeper Javon~c#####
14382~Lorekeeper Mykos~c#####
14383~Lorekeeper Kildrath~c#####
14387~Lothos Riftwaker~1>hM/#
14392~Overlord Runthak~LRxE_#
14394~Major Mattingly~K;NPa#
14427~Gibblesnik~?CBI'#
14436~Mor'zul Bloodbringer~2>KN%#
14437~Gorzeeki Wildeyes~2>KN'#
14444~Orcish Orphan~
14450~Orphan Matron Nightingale~K<=Q,#
14451~Orphan Matron Battlewail~LS|E(#
14454~The Windreaver~I@nRr#
14457~Princess Tempestria~J_&F)#
14461~Baron Charr~G?TM&#
14463~Daio the Decrepit~)5NJ0#
14464~Avalanchion~EYH?4#
14467~Kroshius~F]=M>#
14469~Niby the Almighty~F[LMj#
14470~Impsy~F[MMk#
14471~Setis~I=fRk#
14478~Huricanian~I@zSH#
14479~Twilight Lord Everun~I@NR{#I?oR-#
14487~Gluggle~84NOL3
14488~Roloch~83aO*#
14492~Verifonix~81EO98
14494~Eris Havenfire~-VoHk#
14500~J'eevee~
14502~Xorothian Dreadsteed~
14504~Dreadsteed Spirit~
14507~High Priest Venoxis~Z#####
14508~Short John Mithril~820P4#
14523~Ulathek~F[2Mt#
14524~Vartrus the Ancient~
14525~Stoma the Ancient~
14526~Hastat the Ancient~
14564~Terrordale Spirit~
14566~Ancient Equine Spirit~
14567~Derotain Mudsipper~D?LG*#
14568~Darkreaver's Fallen Charger~
14621~Overseer Maltorius~1@cLc#
14624~Master Smith Burninate~1@yLl#
14625~Overseer Oilfist~1A#Lo#
14626~Taskmaster Scrange~1@|Lk#
14627~Hansel Heavyhands~1@{Lm#
14628~Evonice Sootsmoker~1@{Ln#
14634~Lookout Captain Lolo Longstriker~1A$Lq#
14637~Zorbin Fandazzle~BEdTZ#
14661~Stinglasher~BCpO^#
14720~High Overlord Saurfang~LRwEa#I?wQW#
14721~Field Marshal Afrasiabi~K;YPQ#
14722~Clavicus Knavingham~K;WQ4#
14723~Mistina Steelshield~MDwM,#
14724~Bubulo Acerbus~MDeLU#
14725~Raedon Duskstriker~OfoTM#
14726~Rashona Straglash~LSJE<#
14727~Vehena~LR`F+#
14728~Rumstag Proudstrider~NLuOX#
14729~Ralston Farnsley~PS5Oq#
14731~Lard~/N)E:#
14736~Primal Torntusk~/N*E:#
14737~Smith Slagtree~/N/EA#
14738~Otho Moji'ko~/N4E1#
14739~Mystic Yayo'jin~/N9E5#
14740~Katoom the Angler~/N(E)#
14741~Huntsman Markhor~/N2E2#
14753~Illiyana Moonblaze~>R`KB#
14754~Kelm Hargunth~%QiJi#
14757~Elder Torntusk~'N;Fo#
14828~Gelvas Grimegate~$K{Of#3::O_#
14834~Hakkar~Z#####
14842~Melnan Darkstone~MDDM>#
14843~Kruban Darkblade~LS:Ee#
14875~Molthor~855R9#
14902~Jin'rokh the Breaker~85:R6#
14903~Al'tabim the All-Seeing~85,R5#
14904~Maywiki of Zuldazar~85-R6#
14905~Falthir the Sightless~85ARE#
14910~Exzhal~851R6#
14983~Field Marshal Oslight~'LeIq#
15001~PvP A-Mid Credit Marker~
15002~PvP Mid Credit Marker~
15003~PvP H-Mid Credit Marker~
15004~PvP ALT-S Credit Marker~
15005~PvP ALT-N Credit Marker~
15011~Wagner Hammerstrike~0D5Mb#
15012~Javnir Nashak~#RFE`#
15021~Deathmaster Dwire~'MVG_#
15070~Vinchaxa~85/R@#
15077~Riggle Bassbait~8/CPP#
15126~Rutherford Twing~'MVG^#
15127~Samuel Hawke~'LfIp#
15165~Haughty Modiste~D@-Dh#
15170~Rutgar Glyphshaper~I=]Qt#
15171~Frankal Stonebridge~I=[Qw#
15174~Calandrath~I@3Q)#
15176~Vargus~I@5Q.#
15180~Baristolth of the Shifting Sands~I@@Q:#
15181~Commander Mar'alith~I@KQ<#
15182~Vish Kozus~I@MQ1#
15183~Geologist Larksbane~I@;Q8#
15187~Cenarion Emissary Jademoon~MDfLo#
15188~Cenarion Emissary Blackhoof~LS/Ej#
15189~Beetix Ficklespragg~I@6Q+#
15190~Noggle Ficklespragg~I@6Q+#
15191~Windcaller Proudhorn~I@7Q.#
15192~Anachronos~D=<Dy#
15194~Hermit Ortell~I>YOs#
15196~Deathclasp~I=HQY#
15197~Darkcaller Yanka~*S=PY#
15199~Sergeant Hartman~.MZN:#
15200~Twilight Keeper Mayna~I@?S'#
15202~Vyral the Vile~IAGON#
15215~Mistress Natalia Mar'alith~
15221~Frankal Invisible Trigger~I=YQy#
15222~Rutgar Invisible Trigger~I=[Qt#
15229~Vekniss Soldier~i####?i#####
15230~Vekniss Warrior~i####%i####$
15233~Vekniss Guardian~i####Ji####<
15263~The Prophet Skeram~i#####
15270~Huum Wildmane~I@9Q@#
15275~Emperor Vek'nilash~i#####
15276~Emperor Vek'lor~i#####
15282~Aurel Goldleaf~I@8Q)#
15306~Bor Wildmane~I@:Q@#
15308~Twilight Prophet~I@WS`#I>_S?#
15309~Spoops~LT%E&#
15310~Jesper~K<BQ+#
15335~Flesh Hunter~h####5h#####
15339~Ossirian the Unscarred~h#####
15340~Moam~h#####
15341~General Rajaxx~h#####I=ERo#
15348~Kurinnaxx~h#####
15350~Horde Warbringer~LSrDh#%QeJh#NLEO:#
15351~Alliance Brigadier General~Of_TZ#>R`K=#&ODNg#
15362~Malfurion Stormrage~
15369~Ayamiss the Hunter~h#####
15379~Caelestrasz~i#####
15383~Sergeant Stonebrow~MDPLe#
15395~Nafien~F_YJm#
15415~Southshore Stink Bomb Counter~.MXN;#
15431~Corporal Carnes~MDRLe#
15432~Dame Twinbraid~MDOLf#
15434~Private Draxlegauge~MDKLZ#
15437~Master Nightsong~MDLLY#
15445~Sergeant Major Germaine~MDKLZ#
15446~Bonnie Stoneflayer~MDGLp#
15448~Private Porter~MDHLo#
15450~Marta Finespindle~MDGLn#
15451~Sentinel Silversky~MDGLt#
15452~Nurse Stonefield~MDELt#
15453~Keeper Moonshade~MDELv#
15455~Slicky Gastronome~MDMLZ#
15456~Sarah Sadwhistle~MDMLY#
15457~Huntress Swiftriver~MDNLY#
15459~Miner Cromwell~LS-F<#
15460~Grunt Maug~LS0F>#
15469~Senior Sergeant T'kelah~LS.F=#
15477~Herbalist Proudfeather~LS&F8#
15498~Windcaller Yessendra~I@8Q(#
15499~Warden Haro~I@4Q.#
15500~Keyl Swiftclaw~I@2Q*#
15503~Kandrostrasz~i#####
15508~Batrider Pele'keiki~LS(F7#
15512~Apothecary Jezel~LS*F9#
15515~Skinner Jamani~LR|F1#
15522~Sergeant Umala~LR}F5#
15525~Doctor Serratus~LR}F2#
15526~Meridith the Mermaiden~D8VEp#
15528~Healer Longrunner~LRzF>#
15529~Lady Callow~LRxF=#
15532~Stoneguard Clayhoof~LRwF<#
15533~Bloodguard Rawtar~LS,FD#
15534~Fisherman Lin'do~LS)FC#
15535~Chief Sharpclaw~LS*FD#
15540~Windcaller Kaldon~I@@Q6#
15549~Elder Morndeep~V#####
15554~Number Two~
15556~Elder Splitrock~_#####
15557~Elder Rumblerock~2=iIK#
15558~Elder Silvervein~6CWI##
15559~Elder Highpeak~/O{G`#
15560~Elder Stonefort~U#####
15561~Elder Obsidian~+PXRv#
15562~Elder Hammershout~K;|Qs#
15563~Elder Bellowrage~)58HE#
15564~Elder Darkcore~PS*O{#
15565~Elder Stormbrow~3:WOh#
15566~Elder Snowcrown~-TICW#
15567~Elder Ironband~1?<M`#
15568~Elder Graveborn~*TDO|#
15569~Elder Goldwell~0C)NA#
15570~Elder Primestone~IA_SK#
15572~Elder Runetotem~#P'Do#
15573~Elder Ragetotem~D:5IK#
15574~Elder Stonespire~J_JE'#
15575~Elder Bloodhoof~$JiNL#
15576~Elder Winterhoof~8/FP[#
15577~Elder Skychaser~:8-Qg#
15578~Elder Wildmane~T#####
15579~Elder Darkhorn~LSkE|#
15580~Elder Proudhorn~NM4Nu#
15581~Elder Grimtotem~BF<Ob#
15582~Elder Windtotem~%MQG1#
15583~Elder Thunderhorn~G>$LO#
15584~Elder Skyseer~?CDJ(#
15585~Elder Dawnstrider~2>jJ_#
15586~Elder Dreamseer~D?]G'#
15587~Elder Mistwalker~BG#Qs#
15588~Elder High Mountain~%JAK.#
15592~Elder Windrun~-SVG3#
15593~Elder Starsong~Q#####
15594~Elder Moonstrike~,R9Ih#
15595~Elder Bladeleaf~<f1QJ#
15596~Elder Starglade~84sLq#
15597~Elder Moonwarden~%NHIb#
15598~Elder Bladeswift~Of{U4#
15599~Elder Bladesing~I@:Q=#
15600~Elder Skygleam~ETv?}#
15601~Elder Starweave~=^IP[#
15602~Elder Meadowrun~,SsJ)#
15603~Elder Nightwind~FZjN<#
15604~Elder Morningdew~?AXFb#
15605~Elder Riversong~>UbNj#
15606~Elder Brightspear~J^mE{#
15607~Elder Farwhisper~[#####
15624~Forest Wisp~<g.Sa#
15664~Metzen the Reindeer~D=NCd#1@hK@#
15693~Jonathan the Revelator~I=QS*#
15700~Warlord Gorchuk~LS,FA#
15701~Field Marshal Snowfall~MD>Lo#
15702~Senior Sergeant Taiga~NLhO`#
15703~Senior Sergeant Grimsford~PRyP(#
15704~Senior Sergeant Kai'jin~LS.E_#
15707~Master Sergeant Fizzlebolt~MDJME#
15708~Master Sergeant Maclure~K;qPu#
15709~Master Sergeant Moonshadow~OfTT}#
15727~C'Thun~i#####
15732~Wonderform Operator~#RGE6#D?RFg#*T#P(#
15797~Colossus Researcher Sophia~I@<Q:#
15798~Colossus Researcher Nestor~I@<Q:#
15799~Colossus Researcher Eazel~I@<Q9#
15806~Qiraji Lieutenant~%MSH<#%IWK$#
15810~Eroded Anubisath Warbringer~%N}IA%%MaI:&
15812~Qiraji Officer~%O1JO#%NwIA#
15813~Qiraji Officer Zod~%O1JO#%NwIA#
15814~Qiraji Lieutenant Jo-rel~%MSH<#%IWK$#
15864~Valadar Starsong~Hb-I[#
15871~Elder Bronzebeard~ME+MB#
15891~Lunar Festival Herald~PS)O|*LSqE}$NM1Nx$
15892~Lunar Festival Emissary~Og#U7$ME*M@$K<#Qo$
15893~Lunar Firework Credit Marker~Og#U7#LSqE}#NM1Nx#
15894~Lunar Cluster Credit Marker~Og#U7#LSqE}#NM1Nx#
15895~Lunar Festival Harbinger~Of|U3#LSoE{#NM.Ny#
15974~Dread Creeper~j####0j####4
15975~Carrion Spinner~j####=
15976~Venom Stalker~j####J
15990~Kel'Thuzad~j#####
16001~Aldris Fourclouds~OfST}#
16002~Colara Dean~K;fPt#
16003~Deathguard Tor~*S}P+#
16004~Elenia Haydon~PR|Oz#
16005~Lieutenant Jocryn Heldric~K;qPm#
16007~Orok Deathbane~LS&E`#
16008~Temma of the Wells~NL[OU#
16009~Tormek Stoneriver~MDQM=#
16012~Mokvar~LScF3#
16013~Deliana~MDaM+#
16014~Mux Manascrambler~D?ZFv#
16016~Anthion Harmon~-VxGx#
16021~Living Monstrosity~j####B
16031~Ysida Harmon~
16032~Falrin Treeshaper~c#####
16033~Bodley~1>cLg#
16042~Lord Valthalak~
16043~Magma Lord Bokk~2=?LT#
16073~Spirit of Lord Valthalak~
16080~Mor Grayhoof~
16091~Dirk Thunderwood~I@3Q'#
16097~Isalien~
16101~Jarien~
16102~Sothos~
16105~Aristan Mottar~K;gPs#
16106~Evert Sorisam~K</Q?#
16107~Apothecary Staffron Lerent~&O^KZ#
16108~Fenstad Argyle~PR|O{#
16109~Mara Rennick~PS6Or#
16112~Korfax, Champion of the Light~-TUCU#
16113~Father Inigo Montoy~-TUCW#
16115~Commander Eligor Dawnbringer~-TUCW#
16116~Archmage Angela Dosantos~-TTCW#
16118~Kormok~
16131~Rohan the Assassin~-TSCX#
16132~Huntsman Leopold~-TSCW#
16135~Rayne~-TPCY#
16143~Shadow of Doom~
16145~Deathknight Captain~j####Bj####$
16168~Stoneskin Gargoyle~j####5
16184~Nerubian Overseer~-UcIt#
16212~Dispatch Commander Metz~-TXCZ#
16241~Argent Recruiter~OfOU&$MDSM>(K;mPs#
16255~Argent Scout~LR{E]#NL^OY#PRzO|#
16281~Keeper of the Rolls~-TIC]#
16361~Commander Thomas Helleran~-TIC]#
16376~Craftsman Wilhelm~-TMC[#
16387~Atiesh~
16422~Skeletal Soldier~3;-P6@*StP/-
16423~Spectral Apparition~3;-P6>*SsP0/
16431~Cracked Necrotic Crystal~
16437~Spectral Spirit~$L&OU6#R.En4
16478~Lieutenant Orrin~K;TPZ#
16479~Polymorph Clone~
16484~Lieutenant Nevell~0D<M_#
16490~Lieutenant Lisande~$LLOr#
16493~Lieutenant Dagel~LRlE_#
16494~Lieutenant Rukag~PS>O|#
16495~Lieutenant Beitha~OfST0#
16531~Faint Necrotic Crystal~
16788~Festival Flamekeeper~<clQR#LSkEx#NM1P+#
16817~Festival Loremaster~<cjQS#MD}Lf#K;nQB#
16818~Festival Talespinner~LSiEx#NM/P+#PS*O{#
17069~Emmisary Whitebeard~-TOCX#
17070~Apothecary Quinard~I>ZQ1#
17072~Emmisary Gormok~-TXCc#
17079~General Kirika~I>ZQ1#
17080~Marshal Bluewall~I?VRQ#
17081~Scout Bloodfist~I@?Q=#
17082~Rifleman Torrig~I@HQ1#
17090~Silithus Dust Turnin Quest Doodad~I?WRS#
17689~<TXT>Crown Guard Capture Quest Doodad~-SVG2#
17690~<TXT>Eastwall Capture Quest Doodad~-U/Dk#
17696~<TXT>Northpass Capture Quest Doodad~-VOEe#
17698~<TXT>Plaguewood Capture Quest Doodad~-V(Hc#
18199~Silithus Dust Turnin Quest Doodad Horde~I>[Q0#
]=]
D.OBJECTS = [=[
31~Old Lion Statue~7:sGs#
32~Sunken Chest~7:]Iz#
33~Locked Chest~:9aT/#
34~Old Jug~:9aR}#
35~Captain's Footlocker~:8*T/#
36~Broken Barrel~:8*S##
47~Wanted: Lieutenant Fangore~7:uJ`#
52~Fall of Gurubashi~85OQ.#
54~The Emperor's Tomb~85jPs#
55~A half-eaten body~3:cM:#
56~Rolf's corpse~3:yLc#
57~Moon Over the Vale~84mP5#
58~Gri'lek the Wanderer~84KPq#
59~Mound of loose dirt~56gN>#
60~Wanted: Gath'Ilzogg~7:uJR#
61~A Weathered Grave~38bP8#
68~Wanted Poster~39zP{#
76~An Empty Jar~7:kHu#
119~Abercrombie's Crate~56lO=#
256~WANTED~6CVHe#
257~Suspicious Barrel~6DxGW#
259~Half-buried Barrel~;HTM>#
261~Damaged Crate~;H/MA#
263~Kurzen Supplies~85eN.#
264~Kurzen Supplies~85dN)#
270~Unguarded Thunder Ale Barrel~0B}N7#
271~Miners' League Crates~6DNHo7
272~MacGrann's Meat Locker~0BtO8#
276~Shimmerweed Basket~0D9Nt10CYNw'
287~Bookie Herod's Records~85gN4#
288~Bookie Herod's Strongbox~55vMB#
290~Furlbrow's Wardrobe~:9UR?#
321~Tear of Tilloa~58HLY#
324~Small Thorium Vein~2=wIY:GA?K+C
331~Loose Soil~;GbKU5;H+K7#
333~Ancient Relic~;GpKD0
334~Ancient Relic~;GvKI';GQKB#
375~Tirisfal Pumpkin~*TXRW:
711~Wanted!~*TRP+#
759~The Holy Spring~80iP<#
1165~Gunther's Books~*U1OC#
1166~Alexston's Chest~:7fSA#
1560~Storage Chest~3:HOK#
1561~Sealed Crate~K;nQ]#
1562~Marshal Haggard's Chest~3:7L9#
1571~Dusty Spellbooks~+QDR3#
1585~Explosive Charge~6DtGv#
1593~Corpse Laden Boat~+P|Q_#
1594~Berard's Bookshelf~+NYS,#
1599~Shallow Grave~+QYPj#
1609~Dragonmaw Catapult~;GkJ7#
1610~Incendicite Mineral Vein~;FtJ1H
1617~Silverleaf~6D:G^I$JBLjJ
1618~Peacebloom~%P|JF<%N{H|<
1619~Earthroot~#P@GSG%LAFmF
1620~Mageroyal~:8sS5F%Q,H]J
1627~Dalaran Crate~+OGRL#
1667~Incendicite Mineral Vein~;FtJ4C
1673~Fel Cone~<f@R/><e|QC@
1721~Locked ball and chain~.NDLL#
1722~Locked ball and chain~.NLL0#
1723~Mudsnout Blossom~.MIM80
1727~Keg of Shindigger Stout~'LRLc)
1728~Dusty Rug~.OKMB#
1734~Gold Vein~'MLFg?'J|H)D
1736~Shipment of Iron~.N3OS#
1740~Syndicate Documents~&OzMU#
1759~Hillsbrad Town Registry~.NDOd#
1760~Weathered Bookcase~&PqNk#
1761~Hillsbrad Proclamation~.NCOc#
1763~WANTED~.OBMC#
1765~Worn Wooden Chest~&R2Ng#
1767~Helcular's Grave~.MlN)#
1768~Flame of Azel~&O#Nb#
1769~Flame of Veraz~&O*Na#
1770~Flame of Uzel~&P&Np#
2008~Dangerous!~.OGMD#
2040~Mithril Deposit~&PpM{J&Q/NTD
2041~Liferoot~'K`H+C'KGIuC
2045~Stranglekelp~>UAI2J%LgG9I
2054~Tin Vein~7;kK&?
2055~Copper Vein~7;kK&?
2059~A Dwarven Corpse~6D4Jf#
2068~Pupellyverbos Port~/NQE>G/O_D{@
2076~Bubbling Cauldron~84$Om#
2083~Bloodsail Correspondence~80(PQ#
2084~Musquash Root~;F(H[#
2086~Bloodsail Charts~8.lPQ+8.|P4#
2087~Bloodsail Orders~8.lPQ+8.|P4#
2553~A Soggy Scroll~98IIA#
2555~Musty Scroll~CEjI^#
2556~Cortello's Treasure~/P&E&#
2652~Ebenezer Rustlocke's Corpse~;J4Ir#
2653~Lesser Bloodstone Deposit~'MLFe8
2688~Keystone~'L'J]#
2689~Stone of West Binding~'MTKN#
2690~Stone of Outer Binding~'LKIC#
2691~Stone of East Binding~'MVH3#
2701~Iridescent Shards~'MPFj#
2702~Stone of Inner Binding~'L+J[#
2703~Trollbane's Tomb~'K{K6#
2704~Cache of Explosives~;JLIZ#
2707~Maiden's Folly Charts~'J^Ka#
2708~Spirit of Silverpine Charts~'JWKs#
2709~Maiden's Folly Log~'JZK^#
2710~Spirit of Silverpine Log~'JZKr#
2712~Calcified Elven Gem~'JOKcE
2713~Wanted Board~'LYIo#
2714~Alterac Granite~&NyNb;
2716~Trelane's Chest~'KLL)#
2717~Trelane's Footlocker~'KQL)#
2718~Trelane's Lockbox~'KSL*#
2724~Sack of Oats~:9_Qc>:8sQw@
2734~Waterlogged Chest~;FgMM#
2739~Chest of the Black Feather~<f.R|#
2740~Chest of the Raven Claw~<fGRh#
2741~Chest of the Sky~<f%Rr#
2742~Chest of Nesting~<f1Ru#
2743~Carved Stone Urn~(AeHmD
2744~Giant Clam~83wPeJ84EPT<
2849~Battered Chest~=`IMk)@QZNe/
2850~Solid Chest~7:^HRF;HUM7A
2852~Solid Chest~56aO0E?D8J=J
2855~Solid Chest~ANVSJ6&NxNc2
2857~Solid Chest~79?GC@(ABHT,
2866~Firebloom~1@eMO@1@=L`?
2867~Excavation Supply Crate~(AOG.#
2868~Crumpled Map~(A-Gt#
2875~Battered Dwarven Skeleton~(@(H$#
2891~Balia'mah Trophy Skulls~83VMo#
2892~Ziata'jai Trophy Skulls~836NF#
2893~Zul'Mamwe Trophy Skulls~82tM[#
2907~Water Pitcher~$H^N:$
2908~Sealed Supply Crate~$K2Mq#
2910~Well Stone~$KGNw,$IkMr)
2912~Ambercorn~$JzNu3$IsN;;
3189~Attack Plan: Valley of Trials~#M,E8#
3190~Attack Plan: Sen'jin Village~#MGEO#
3192~Attack Plan: Orgrimmar~#M<E_#
3236~Gnomish Toolbox~#P$Ck8#OHCS4
3237~Imprisoned Darkspear~#LXC1#
3238~Chen's Empty Keg~>QaHG#%Q5KG#
3240~Taillasher Eggs~#MvC'G#M.C{?
3290~Stolen Supply Sack~#QOE4A#PwEI?
3525~The Altar of Fire~%P2JM#
3640~Laden Mushroom~%OZK.8%M<JqH
3643~Old Footlocker~:7,Rw#
3644~Bael Modan Flying Machine~%F2Jc#
3646~General Twinbraid's Strongbox~%FEJ6#
3685~Silithid Mound~CHJJN6%HKKYF
3705~Barrel of Milk~+NYRp?%NPIZG
3724~Peacebloom~%PzJR##Q1H9#
3726~Earthroot~%Q&L@2#PvG>#
3737~Bubbling Fissure~%LZHh#
3767~Drizzlik's Emporium~%KWG2#
3768~Fragile - Do Not Drop~#K]Fz#
3972~WANTED~%MGG3#
4072~Main Control Valve~%Q=IO#
4096~Alliance Chest~.MbO]7'LNL_)
4141~Control Console~%Q<IN#
4149~Solid Chest~CF$Fi*CEmH.3
4406~Webwood Eggs~<hfQO%
4608~Timberling Sprout~<eAR'C<eQQ)I
6751~Strange Fruited Plant~<d}S,#
6752~Strange Fronded Plant~<hVT##
6906~Red Raptor Nest~%L&IL#
6907~Blue Raptor Nest~%L-IJ#
6908~Yellow Raptor Nest~%L(IU#
7510~Sprouted Frond~<eVQ'#
7923~Denalan's Planter~<eUQ'#
9630~Flagongut's Fossil~;GNK$#
10076~Scrying Bowl~
11713~Death Cap~=_OMq/
11714~Scaber Stalk~=_WMs<
12654~Mathystra Relic~=`_M<7=a-M@4
12666~Twilight Tome~=YZPD#
13360~Mathystra Relic~=`xMW:=`|M&#
13872~Mathystra Relic~=a#M3J=`UMS.
13891~Serpentbloom~d####A%N*JVJ
13949~Pitted Iron Chest~g#####
16393~Ancient Flame~=[{Om#
17182~Buzzbox 827~=^NP^#
17183~Buzzbox 411~=`4Os#
17184~Buzzbox 323~=`WNQ#
17185~Buzzbox 525~=Z0Oz#
17188~The Lay of Ameth'Aran~=];Oa#
17189~The Fall of Ameth'Aran~=[oOj#
17282~Plant Bundle~>WqO3G
17783~Ancient Statuette~>X)QG#
18036~Bottle of Disease~>SaIW%
19015~Elune's Tear~>UrM<(
19016~Stardust Covered Bush~@T&Nz1
19019~Box of Assorted Parts~`####@>RGGE/
19020~Box of Assorted Parts~%F;JQ<l####1
19022~Worn Chest~>VlL9#
19024~Hidden Shrine~>U[L##
19027~Tome of Mel'Thandris~>VOLh#
19030~Mound of Dirt~56bLt#
19283~Compendium of the Fallen~S#####
19284~Mythology of the Titans~S#####
19541~Deepmoss Eggs~@PYPq<@R-N;<
19596~Sleepers' Cache~@U,St#
19597~Druids' Cache~@TjSL#
19598~Barrow Cache~@TwS[#
19599~Talon Den Hoard~@U0Si#
19602~Venture Co. Engineering Plans~@R6OO#
19603~Venture Co. Documents~@Q]NW#
19868~Rocket Car Rubble~?BkGNF?AkExC
19869~Rocket Car Rubble~?BkGNF?AkExC
19870~Rocket Car Rubble~?BkGNF?AkExC
19877~Velinde's Locker~OetTQ#
19901~Circle of Imprisonment~>TzJb#
19904~Mok'Morokk's Snuff~CEkH*#
19905~Mok'Morokk's Grog~CEnHi#
19906~Mok'Morokk's Strongbox~CEQI##
20352~Circle of Imprisonment~>UaHi#
20359~Egg of Onyxia~CE=G&#CE-G[-CE)F`#
20691~Cozzle's Footlocker~84cN8#
20727~Gizmorium Shipping Crate~CFSF{#
20805~Rizzle's Unguarded Plans~?AXFx#
20807~Ancient Brazier~?DWJE#
20920~Blueleaf Tuber~f####Df####;
20925~Captain's Footlocker~CFyDx#
20985~Loose Dirt~CHvFm#
20992~Black Shield~CG0In#
21042~Theramore Guard Badge~CG3Il#
21052~Defias Strongbox~56{Oq#
21277~Crate with Holes~%MEG8#
21530~Snufflenose Owner's Manual~%MEG8#
22245~Sack of Meat~AKEQaGAK)R8(
22246~Tear of Theradras~AJ6Tt;
22550~Draenethyst Crystals~79;GDJ
24776~Yuriv's Tombstone~+POR}#
24798~Sundried Driftwood~98UEbA97IF$B
28024~Caravan Chest~79KG7#
30854~Atal'ai Artifact~982FkJ98MG(J
30855~Atal'ai Artifact~982FkJ98MG(J
30856~Atal'ai Artifact~982FkJ98MG(J
32569~Galen's Strongbox~98dH)#
35251~Karnitol's Chest~ANIU9#
35252~Ancient Relic~;G`KH<
36738~The Book of Ur~]#####
37098~Perrine's Chest~*SKQ(#
37099~Atal'ai Tablet~Q####H98LFb=
50935~Sack of Corn~D>]Ds#
50936~Sack of Barley~79<G?#
50937~Sack of Rye~'NwHR#
50961~Malem Chest~AO:S5#
50982~The Charred Oak~1@7L%#
58369~Stolen Iron Chest~%O%Hs#
58595~Burning Blade Stash~LRcE%#
61934~Brazier of the Dormant Flame~#NuFQ#
61935~Regulator Valve~%Q?IP#
61936~Fuel Control Valve~%Q?IN#
68865~Snufflenose Command Sticks~%MEG8#
83763~Stolen Books~3;TNN#
85562~Ironband's Strongbox~0B=Jv#
85563~Dead-tooth's Strongbox~39gK{#
86492~Crate of Elunite~=^^Q:<
89634~Iron Coral~;F@Mn8;FcMP/
89635~Sunscorched Shell~?D;MHH
91138~Jordan's Hammer~]#####
92013~Tome of the Cabal~.LsOp#
92423~Damaged Chest~?DPJ8#
93192~Heartswood~>W/O3#
102984~Bink's Toolbox~0D2PH#
102985~Balnir Snapdragons~*SoNG$
102986~Ju-Ju Heap~#LrC-C
103600~Andron's Bookshelf~PRRP5#
103628~Ur's Treatise on Shadow Magic~7:qH0#
103664~Rituals of Power~S#####
103815~Ambermill Strongbox~+O+Q2#
104564~Bingles's Toolbucket~6D9H%#
104569~Bingles's Toolbucket~6D]H'#
104574~Bingles's Toolbucket~6DOGp#
104575~Bingles's Blastencapper~6DFGb#
105169~Agamand Weapon Rack~*V9Pu#
105170~Agamand Weapon Rack~*V:Q##
105171~Agamand Weapon Rack~*V1P|#
105172~Agamand Weapon Rack~*V2Pu#
105174~Chest of Containment Coffers~PSNOU#K;NQD#
105175~Cantation of Manifestation~PSNOU#K;NQC#
106318~Battered Chest~LReDy5#QODxH
112877~Talvash's Scrying Bowl~
112888~Dusty Shelf~+QYQ$#
112948~Intrepid's Locked Strongbox~;I5M:#
113757~Shadowforge Cache~k#####
113791~Brazier of Everfount~+PEST#
121264~Lucius's Lockbox~7:zIK#
123214~Duskwood Chest~56eP`#
123848~Ooze Covered Thorium Vein~G=]LfJ
124388~Garrett Family Chest~(A`Hx#
124389~Krom Stoutarm's Chest~(AOHq#
125477~Conspicuous Urn~k#####
126049~Magenta Cap Clusters~(AqHf>k####H
126158~Tallonkai's Dresser~<f8P7#
126260~Ancient Chest~(A`H^#
128293~Magenta Cap Clusters~(AqHf>k####H
129127~Gallywix's Lockbox~>R4Hy#
131474~The Discs of Norgannon~k#####
138492~Shards of Myzrael~'MBHR#
140911~Spool of Light Chartreuse Silk Thread~K<.Q?#
140971~Gahz'ridian~D;dGiHD:zHgD
141853~Violet Tragan~/O>HM.
141931~Hippogryph Egg~BB>RZC
141980~Spectral Lockbox~)7mHm#
142071~Egg-O-Matic~D?]Fw#
142076~Clara's Fresh Apples~3:qP8#
142088~Tablet of Will~k#####
142122~Wanted Poster~D@-Dd#
142127~Rin'ji's Secret~/OADU#
142140~Purple Lotus~EWKD7J/NoFDI
142141~Arthas' Tears~,QqK[F,SMJ[B
142145~Gromsblood~c####B)5;HHF
142151~Sealed Barrel~;HAMA#
142179~Solarsal Gazebo~BDlWN#
142181~Stolen Cargo~D=ZCu#
142191~Horde Supply Crate~/P@F{8/PLG{1
142195~Woodpaw Battle Map~BDIPN#
142343~Uldum Pedestal~D:)I4#
142344~Artificial Extrapolator~l####Il####I
142477~Thermaplugg's Safe~l#####
142487~The Sparklematic 5200~l#####
142702~Venom Bottle~/OBIx#
142703~Venom Bottle~/OCIz#
142704~Venom Bottle~/OCIz#
142958~Feralas: A History~<coQa#
143980~Gordunni Scroll~BG7O|.BF_O,#
144053~Scrimshank's Surveying Gear~D;-FE#
144054~Shay's Chest~BI.U]#
144063~Equinex Monolith~BHoUT#
144066~First Witherbark Cage~/OBIz#
144067~Second Witherbark Cage~/OBI{#
144068~Third Witherbark Cage~/OJI6#
144070~Sharpbeak's Cage~'NsGE#
144071~Highvale Records~/P&I6#
144072~Highvale Notes~/OxIH#
144073~Highvale Report~/P*IP#
147557~Stolen Silver~%JyH5#
148498~Altar of Suntara~1A'La#
148499~Felix's Box~0A<Q2#
148504~A Conspicuous Gravestone~D?IFd#
148506~Twilight Artifact~1A&M<#
148512~Essence Font~Q#####
148513~Tablet of Jin'yael~EWEC{CEVUCS6
148514~Tablet of Markri~EW0D4-EWiClB
148515~Tablet of Sael'hai~EWFCzFEVrC{-
148516~Tablet of Beth'Amara~EWqCa>EWJD.7
148836~Altar of Hakkar~Q#####
148838~Idol of Hakkar~Q#####
149025~Sentry Brazier~1?sLz#
149030~Sentry Brazier~1?sLT#
149031~Sentry Brazier~1@*L9#
149032~Sentry Brazier~1@+M*#
149036~Marvon's Chest~%M9G5#
149047~Torch of Retribution~1@YLk#
149480~Rune of Jin'yael~EWSCc#
149481~Rune of Beth'Amara~EW@D##
149482~Rune of Markri~EW0Ce#
149483~Rune of Sael'hai~EVPCF#
149502~Hoard of the Black Dragonflight~1@YLl#
150075~Wanted Poster~D?[G$#
151286~Kaldorei Tome of Summoning~EX{AL#
152094~Hyacinth Mushroom~<ghQhB<gDQ(I
152095~Moonpetal Lily~<gvQF6
152097~Belnistrasz's Brazier~R#####
152620~Azsharite Formation~EV,C$#EUcAv#
152621~Azsharite Formation~EU?AH#ETuB:#
152622~Azsharite Formation~ETxAF0ETUB)2
153123~Kim'jael's Equipment~EY/AcH
153239~Wildkin Feather~/OYI]J/O{HwI
153470~Food Crate~/P5JdACGyI0#
153556~Thaurissan Relic~2>/K5F2>-JXC
154357~Glinting Mud~7:`JgD7:]J50
156561~Wanted Poster~39jP{#
157936~Un'Goro Dirt Pile~G?ZLI4G>vN79
160840~Soft Dirt Mound~2=kIW#
161504~A Small Pack~G>GKK#
161505~A Wrecked Raft~G>IKK#
161521~Research Equipment~G>VMM#
161526~Crate of Foodstuffs~G@3J}#
161527~Dinosaur Bone~G>%N)JG>(MS6
161557~Milly's Harvest~3;=Nc.
161752~Tool Bucket~>QjHYB
164658~Blue Power Crystal~GA/M%1G@)Lu#
164659~Green Power Crystal~G@ZJ7,I?wNX.
164660~Red Power Crystal~GAILh*GAXKo#
164661~Yellow Power Crystal~G@FJ[<GAcKp#
164662~Equipment Boxes~*ScRs8
164689~Monument of Franclorn Forgewright~V#####
164778~Blue Power Crystal~GAbK|-G=vKf+
164779~Green Power Crystal~GA<KO#GA-Lo#
164780~Red Power Crystal~GAFLL,G@dMD#
164781~Yellow Power Crystal~IA%N1#GA&K4#
164867~WANTED~(@ZJ[#
164868~KILL ON SIGHT~(@]JZ#
164869~Spectral Chalice~V#####
164909~Wrecked Row Boat~BCPTR#
164910~Ornate Chest~G?KLP#
164953~Large Leather Backpacks~BDFP6#
164954~Zukk'ash Pod~BC[PH#
164958~Bloodpetal Sprout~G?YJW4GA@L6:
165554~Heart of the Mountain~V#####
165658~Dark Iron Deposit~2=wIZJ1@gLdG
166863~Fresh Threshadon Carcass~G?*J|#
171938~Cactus Apple~#NXEhH#NuF2;
173265~Wooden Outhouse~1?oKN#
173266~Goodsteel Ledger~1?oKN#
174682~Beware of Pterrordax~GAeM(#
174728~Damaged Crate~CFWF{#
175084~The Sparklematic 5200~l#####
175085~The Sparklematic 5200~l#####
175165~Silver Dawning's Lockbox~=`2PH#
175166~Mist Veil's Lockbox~=`>P6#
175207~Beached Sea Creature~=^%Pb#
175226~Beached Sea Creature~=[+Pg#
175227~Beached Sea Creature~=Z.Q7#
175230~Beached Sea Creature~>YNQJ#
175233~Beached Sea Creature~=_uOs#
175320~WANTED: Murkdeep!~=^`PV#
175324~Frostmaul Shards~J[DE=GJ[5DYI
175334~Bijou's Belongings~U####<
175382~Doomrigger's Coffer~U#####
175384~Highperch Wyvern Egg~?D?MB4?CwLi*
175385~Darkstone Tablet~U#####
175404~Rich Thorium Vein~c####1,V7K|A
175407~Moontouched Feather~J^oGeIJ^_IsG
175487~Third Mosh'aru Tablet~-W0DD#
175488~Fourth Mosh'aru Tablet~-W#DA#
175524~Mysterious Red Crystal~=^9O+#
175565~Alien Egg~?C&ID#?CBH{#
175566~Gloom Weed~*T<Q{J*T8QCJ
175586~Jaron's Wagon~J]%E'#
175587~Damaged Crate~J].EJ#
175588~Spire Spider Egg~U####>
175606~Spire Spider Egg~U####>
175628~Jaron's Supplies~J]%E(#
175629~Jaron's Supplies~J]%E(#
175704~Singed Letter~0A:K&#
175708~Crossroads' Supply Crates~%O=Gy9%NyH+)
175802~Small Lockbox~,RLLDI
175888~Highborne Relic Fragment~J^tF'#
175889~Ancient Egg~'MhG%#
175891~Highborne Relic Fragment~J_%Fd#
175892~Highborne Relic Fragment~J^oFA#
175893~Highborne Relic Fragment~J_'FM#
175894~Janice's Parcel~*SHL`#
175924~Locked Cabinet~,SiKp#
175926~Mrs. Dalson's Diary~,ScKl#
175928~Incendia Agave~?D@K$C
175949~Fifth Mosh'aru Tablet~U#####
175950~Sixth Mosh'aru Tablet~U#####
175970~Unforged Runic Breastplate~U#####
176089~Unfired Plate Gauntlets~U#####
176090~Human Remains~U#####
176091~Deadwood Cauldron~F_lKG#
176115~Wanted Poster - Arnak Grimtotem~?C?I|#
176145~Joseph Redpath's Monument~,R&K[#
176150~Musty Tome~,RPL6'
176158~Brazier of Pain~FZPNL#
176159~Brazier of Malice~FZmN<#
176160~Brazier of Suffering~FZhNG#
176161~Brazier of Hatred~FZYNJ#
176189~Skeletal Sea Turtle~=^MQB#
176190~Beached Sea Turtle~=[xPW#
176191~Beached Sea Turtle~>Y_QJ#
176192~Catalogue of the Wayward~,RbLZ#
176196~Beached Sea Turtle~=a6N:#
176197~Beached Sea Turtle~=`{OT#
176198~Beached Sea Turtle~=YpQD#
176206~Davil's Libram~*UdL?#
176207~Redpath's Shield~,S<J<#
176208~Horgus' Skull~-U%F4#
176209~Shattered Sword of Marduk~-T-Ez#
176213~Blood of Heroes~,S8JC/-SlD]C
176224~Supply Crate~[####J[####I
176245~Scarlet Archive~[#####
176249~Scourge Data~[#####[#####
176317~The Argent Hold~-TVCU#
176344~Document Chest~?DQKE#?D%K3#
176356~Sacred Highborne Writings~EWDCO#
176361~Scourge Cauldron~*S?Lm#
176392~Scourge Cauldron~,S5JF#
176393~Scourge Cauldron~,RgK>#
176484~The Deed to Brill~X#####
176485~The Deed to Caer Darrow~X#####
176486~The Deed to Southshore~X#####
176487~The Deed to Tarren Mill~X#####
176544~Remains of Eva Sarkhoff~X#####
176545~Remains of Lucien Sarkhoff~X#####
176630~Keepsake of Remembrance~'KXL&4'KdK90
176631~Menethil's Gift~[#####
176634~Kerlonian's Chest~=ZUOR#
176636~Sungrass~F^uL+#FZcN7#
176637~Gromsblood~=^cMc#F^bKg#
176638~Golden Sansam~F_JKu#F^>M,#
176642~Arthas' Tears~=_*MX#F],M<#
176751~Kodo Bones~ALMSTDALKT(9
176752~Kodo Bones~ALJST:AL[T#/
176753~Doom Weed~*U@PLI
176785~Ammo Crate~0BaN[#
176793~Bundle of Wood~3:_LgJ3;-L_-
177264~Symbol of Lost Honor~-UyDL#
177287~Unfinished Painting~[#####
177289~Scourge Cauldron~,S[Kz#
177388~Ooze Covered Rich Thorium Vein~IAIQtGI@lQHE
177464~Large Termite Mound~-V<FnH-VEH_D
177491~Termite Barrel~,TtKh#
177544~Joseph's Chest~-RbGN#
177667~Torn Scroll~-S#H9#
177675~Mound of Dirt~-RyH3#
177747~Quel'Thalas Registry~-VpF,#
177750~Lunar Fungal Bloom~=^*OYE=^QO`%
177786~Rackmore's Chest~AOrUq#
177787~Rackmore's Log~ANIU9#
177789~Augustus' Receipt Book~-V-I+#
177804~Mangled Human Remains~-SXH:#
177805~Mangled Human Remains~-SXH-#
177806~Mangled Human Remains~-S?H-#
177904~Wanted Poster: Besseleth~@PKP9#
177926~Gaea Seed~@RnQ<B@S*QYF
177929~Gaea Dirt Mound~@PoS4I@PkReJ@QBSG@
177964~Fathom Stone~g#####
178084~Felix's Chest~0@}Pz#
178085~Felix's Bucket of Bolts~0A'PV#
178087~Thazz'ril's Pick~#O9Ey#
178090~Marla's Grave~*SZS(#
178104~Resonite Crystal~@O@P4?
178105~Resonite Crystal~@O@P7A
178106~Resonite Crystal~@O>P3D
178144~Troll Chest~>VzN#=
178184~Sapphire of Aku'Mai~>XtQII
178185~Sapphire of Aku'Mai~>XvQM>
178186~Sapphire of Aku'Mai~>XuQO>>XhQ)&
178195~Warsong Oil~>T{J`'>U}I4%
178204~Warsong Axe Shipment~8/cP]#
179024~Stormpike Banner~Y#####
179025~Frostwolf Banner~Y#####
179437~Wanted: ORCS!~
179438~Wanted: DWARVES!~Y#####
179499~Ogre Tannin Basket~c#####
179501~Knot Thimblejack's Cache~c#####
179517~Treasure of the Shen'dralar~c#####
179545~The Prince's Chest~c#####
179548~A Dusty Tome~c#####c#####
179551~Hydraxis' Coffer~EUb?8#
179553~Core Fragment~V#####
179565~Dusty Reliquary~I?BP4#
179703~Cache of the Firelord~b#####
179826~Secret Plans: Fiery Flux~1@dLe#
179827~Wanted/Missing/Lost & Found~1A$Lq#
179880~Drakkisath's Brand~U#####
179908~Slagtree's Lost Tools~/PPGE#/P<G&#
179913~Call to Arms!~/N5E3#
179914~Pile of Bones~/NHF]#
179915~Pile of Skulls~/O$Fx#
179922~Vessel of Tainted Blood~/NZF?J/NvFiH
180165~Purple Lotus~Z####EZ#####
180215~Hakkari Thorium Vein~Z####*Z####/
180366~Battered Tackle Box~Z#####
180435~Noggle's Satchel~I=OQ]#
180436~Twilight Tablet Fragment~IAhSH.IAORz1
180448~Wanted Poster: Deathclasp~I@8Q-#
180501~Twilight Tablet Fragment~IA]SCJIA:SH(
180503~Sandy Cookbook~I?rR0#
180570~Keg~.MSN2#
180633~Crystalline Tear~I=YRr#
180642~Inconspicuous Crate~+MhRl#
180652~Freshly Dug Dirt~
180691~Scarab Coffer~h#####h#####
180715~Holly Preserver~LS,EY#NLdOY#PS*Oy#
180717~The Scarab Gong~I=QS+#
180743~Carefully Wrapped Present~LS(E]#MDRM;#
180746~Gently Shaken Gift~LS(E]#MDRM;#
180747~Gaily Wrapped Present~LS(E]#MDQM;#
180748~Ticking Present~LS(E]#MDQM;#
180793~Festive Gift~LS(E]#MDRM;#
181053~Basket of Bloodkelp~CIhDQ#CI?DD.
181073~Fragrant Cauldron~&O^KZ#
181085~Stratholme Supply Crate~[####5
181098~Volcanic Ash~2>PJ[F2=uL#G
181287~Frozen Rune~j####Hj####J
181332~Flame of Stormwind~K;mQC#
181333~Flame of Ironforge~ME#Le#
181334~Flame of Darnassus~<ckQR#
181335~Flame of the Undercity~PS+O|#
181336~Flame of Orgrimmar~LSkEz#
181337~Flame of Thunder Bluff~NM0P-#
181338~Flame of the Plaguelands~-SfE^#
181339~Flame of Silithus~IA8O(#
181340~Flame of Winterspring~J^rIt#
181341~Flame of Searing Gorge~1?NM,#
181342~Flame of Azshara~EX)CP#
181343~Flame of Un'Goro~G>%Jp#
181344~Flame of the Blasted Lands~)6IH_#
181345~Flame of the Hinterlands~/O`F]#
181346~Flame of Dire Maul~c#####
181347~Flame of Blackrock Spire~U#####
181348~Flame of Stratholme~[#####
181349~Flame of the Scholomance~X#####
181560~Flame of the Barrens~%M/Gm#
181561~Flame of Ashenvale~>SdJv#
181562~Flame of Stonetalon~@PbP6#
181563~Flame of Darkshore~=Y2Ox#
181564~Flame of Silverpine~+NnR'#
181565~Flame of Westfall~:6FSP#
181566~Flame of Hillsbrad~.NeMy#
181567~Flame of the Wetlands~;IZIr#
186420~Syndicate Documents~&ODN5#
187273~Suspicious Hoofprint~CG7Im#
]=]
