# Caster DPS and healer raid consumables in WoW Forever: re-check against guide text (December 2026)

Scope: Mage (Fire, Frost, Arcane), Warlock (Destruction, Affliction, Demonology), Priest (Shadow, Holy, Discipline), Druid (Balance, Restoration), Shaman (Elemental, Restoration), Paladin (Holy). Patch 1.60.1; first raids Barrow Deeps (10), Hyjal Summit (20), Onyxia's Lair (40) from 9 December 2026.

Method of this pass:
- Read in full: all 14 Method.gg WoW Forever "enchants-and-consumables" pages, fetched as raw HTML. Discipline Priest is a 404, so 13 had content. Also read RankedBoost's consumables page and buffs page, and three Method reference pages (consumables list, alchemy recipes, mage scrolls).
- Every item ID below was checked against the Wowhead Forever tooltip endpoint `https://nether.wowhead.com/tooltip/item/<id>?dataEnv=16&locale=0` (shown below as "WH-F <id>"). The Method pages link these same IDs as `wowhead.com/forever/item=<id>`.
- Not readable: Wowhead Forever guide pages (curl got CloudFront 403; WebFetch returned only title and author, no body), warcraft.wiki.gg (403 to curl), and conquestcapped.com (connection failed). Icy Veins was skipped as instructed. Any claim attributed to those sites below is a search-engine summary and is marked as one.
- Method page dates: Mage pages 2 Dec 2026 (author Celz); Warlock and Shadow Priest 29 Nov; Balance, Restoration Druid and Holy Paladin 30 Nov; Holy Priest 2 Dec; Elemental and Restoration Shaman 3 Dec. Several pages say "Work In Progress ... produced with the information currently available from the beta and datamining".

## What does each guide list per spec, and where do guides disagree?

### Takeaway
The earlier rows are broadly right on flask and main elixirs, but wrong or incomplete in four ways:
- Food. Baked Salmon (13935) and Lobster Stew (13933) give +28 spell damage, which beats Nightfin Soup's +22. Method and RankedBoost pick them for caster DPS.
- Combat potion. A new combat potion, Major Spellblasting Potion (250937, +47 spell damage for 30 sec), is the standard caster DPS pick. Healers get Major Mender's Potion (250949, +88 healing for 30 sec). Neither was in the earlier table.
- Arcane Mage scroll. Arcane takes Scroll of Imbue Precision (277502), not Greater Frost.
- Restoration Druid. Method gives the haste flask (Natural Swiftness, 274276) and Brilliant Wizard Oil. The earlier row had the crit flask and mana oils.

Guides disagree mainly on these:
- Holy Priest: Method uses the old Mageblood Elixir, Elixir of the Sages and Nightfin Soup, where RankedBoost's healer kit has Greater Cleric's, Greater Mageblood, Owl and Sage's Tea.
- Owl versus Sages for mages.
- Whether Frost Mages use Elixir of Frost Power.
- Which Natural flask a caster takes in the Hyjal raids.

### Cited Findings

#### Items newly found in guides, verified on WH-F
- 250937 Major Spellblasting Potion: "Increases Spell Damage by 47 for 30 sec" (Use spell 1251932; requires level 55). — [WH-F 250937](https://nether.wowhead.com/tooltip/item/250937?dataEnv=16&locale=0)
- 250949 Major Mender's Potion: "Increases Spell Healing by 88 for 30 sec" (spell 1251948). — [WH-F 250949](https://nether.wowhead.com/tooltip/item/250949?dataEnv=16&locale=0)
- 250954 Potion of Elemental Purging: "Increases Spell Damage by 105 against Elementals. Lasts 5 min." (spell 1252558). — [WH-F 250954](https://nether.wowhead.com/tooltip/item/250954?dataEnv=16&locale=0)
- 250953 Dragonfire Potion: 280 fire damage in a narrow cone, plus 35 every 2 sec for 8 sec (spell 1252554). — [WH-F 250953](https://nether.wowhead.com/tooltip/item/250953?dataEnv=16&locale=0)
- 250951 Caustic Smog Potion: a ground cloud for 12 sec that deals 31-35 nature damage per second (spell 1252525). — [WH-F 250951](https://nether.wowhead.com/tooltip/item/250951?dataEnv=16&locale=0)
- 250950 Potion of Venomous Blood: 10 doses that spread when you take bleed damage; each deals 325 nature damage (spell 1251986). — [WH-F 250950](https://nether.wowhead.com/tooltip/item/250950?dataEnv=16&locale=0)
- 13935 Baked Salmon and 13933 Lobster Stew: both "Restores 2585 health over 30 sec ... well fed and gain 28 Spell Damage for 15 min", +5% kill XP. Both share Use spell 1249516; item level 55, requires level 45. — [WH-F 13935](https://nether.wowhead.com/tooltip/item/13935?dataEnv=16&locale=0); [WH-F 13933](https://nether.wowhead.com/tooltip/item/13933?dataEnv=16&locale=0). RankedBoost also lists "Lobster Stew 15 min +28 spell damage" ([rankedboost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)).
- 249870 Sage's Tea: "Restores 3525 mana over 30 sec ... well fed and gain 44 Healing Power for 15 min", +5% kill XP. Use spell 1249925; item level 55, requires level 45. — [WH-F 249870](https://nether.wowhead.com/tooltip/item/249870?dataEnv=16&locale=0)
- 249865 Peace Tea: item level 5, "Restores 190.8 mana over 18 sec ... gain 2 Healing Power for 15 min". It is the bottom of a tea line, not a raid item. The rest of the line, all verified: 249866 Royal Tea (+7 healing), 249867 Root Tea (+11), 249868 Triage Tea (+22), 249869 Sunny Tea (+33, requires 35), 249870 Sage's Tea (+44, requires 45). — [WH-F 249865](https://nether.wowhead.com/tooltip/item/249865?dataEnv=16&locale=0). The ID was first found through a wow.gg auction-house page ([wow.gg](https://wow.gg/auction-house/forever/item/249865/peace-tea)) and then confirmed on the endpoint. This means the earlier "Sage's Tea or Peace Tea" (Wowhead Resto Shaman, search summary) was leveling advice. Peace Tea should not be in a raid list.
- 238639 Sunrise Omelette: item level 65, requires level 55. Well Fed "25 Spell Damage, 55 Healing Power, and 10 Stamina for 15 min" (spells 1225772, 1225780). There is no XP clause, so it is a different food family from the "Nutritious" foods. — [WH-F 238639](https://nether.wowhead.com/tooltip/item/238639?dataEnv=16&locale=0)
- 238641 Specklefin Feast and 238642 Grand Lobster Banquet: item level 65. "Serve a delicious feast that lasts for 3 min and serves up to 40 players"; each serving gives Well Fed "20 Attack Power, 23 Spell Damage, 44 Healing Po[wer]...". My capture cut the text off there, so the rest is unread. — [WH-F 238641](https://nether.wowhead.com/tooltip/item/238641?dataEnv=16&locale=0); [WH-F 238642](https://nether.wowhead.com/tooltip/item/238642?dataEnv=16&locale=0)
- Mage scrolls (Mage only, "Imbue a staff with magic for 1 hour"; max stack 5):
  - 277500 Scroll of Imbue Greater Flame: up to +20 fire (spell 1302311).
  - 277501 Scroll of Imbue Greater Frost: up to +20 frost (spell 1302312).
  - 277502 Scroll of Imbue Precision: +1.0% crit (spell 1302310).
  - 277493 Scroll of Cat Familiar: summons a cat for 1 hour, +12 Intellect (spell 1302303).
  - 10305 Scroll of Protection IV: +240 armor for 30 min (spell 12175).
  - Sources: [WH-F 277500](https://nether.wowhead.com/tooltip/item/277500?dataEnv=16&locale=0); [WH-F 277502](https://nether.wowhead.com/tooltip/item/277502?dataEnv=16&locale=0); [WH-F 277493](https://nether.wowhead.com/tooltip/item/277493?dataEnv=16&locale=0). Method's scroll guide lists all three imbues with "required level 46" and "Imbue a staff" wording ([Method scrolls](https://www.method.gg/wow-forever/mage-comprehension-and-study-guide-in-wow-forever-how-scrolls-work-and-all-scroll-effects)).
- 260814 SAF-T Clever Dynamite: 340-460 fire damage in a 5 yd radius, 1 min cooldown. — [WH-F 260814](https://nether.wowhead.com/tooltip/item/260814?dataEnv=16&locale=0)
- Re-verified on WH-F this pass:
  - 13447 Elixir of the Sages: +18 Int and Spirit, 1 hour.
  - 20007 Mageblood Elixir: 12 mp5, 1 hour.
  - 13931 Nightfin Soup: +22 spell damage.
  - 18254 Runn Tum Tuber Surprise: +15 Int.
  - 21546 Elixir of Holy Power: "Increases spell Holy damage by up to 40".
  - 250343 Nature Power: +40 nature.
  - 250337 Owl: +25 Int, +2% crit.
  - 250338 Elixir of Sages: +25 Spirit, +2% crit.
  - 250348 Whale: same text as 250338.
  - 250341 Greater Mageblood: 20 mp5.
  - 274274 Natural Aggression and 274276 Natural Swiftness: +30 Stamina, plus 2% crit or 2% haste "While in Mount Hyjal, Hyjal Summit, and the Barrow Deeps".
  - 13513 Chromatic Resistance: +25 all resistances.
  - 12455 Juju Ember: +15 fire resistance, 10 min, 1 min cooldown.
  - 18284 Kreeg's Stout Beatdown.
  - 18269 Gordok Green Grog.
  - Source: [WH-F 250337](https://nether.wowhead.com/tooltip/item/250337?dataEnv=16&locale=0), substituting the ID.

#### Mage: Fire. Method (Celz, 2 Dec 2026), [Method Fire](https://www.method.gg/wow-forever/class-guides/fire-mage/enchants-and-consumables)
- Method's line: "Elixirs stack, so you can use all of them that are listed!"
- Method's list:
  - DPS Potion: Major Spellblasting Potion 250937
  - Health Potion: Major Healing Potion 13446
  - Mana Potion: Major Mana Potion 13444
  - Mana Gem: Mana Ruby 8008
  - Elixirs: Greater Arcane Elixir 13454; Greater Mageblood Elixir 250341; Elixir of Greater Fortitude 250335; Elixir of Sages 250338; Elixir of Fire Power 6373
  - Flask: Flask of Supreme Power 13512
  - Weapon Oil: Brilliant Wizard Oil 20749
  - Food: Baked Salmon 13935
  - Scrolls: Cat Familiar 277493; Protection IV 10305; Imbue Greater Flame 277500
- Compared with the earlier row:
  - Agrees: flask, 13454, 6373, 20749, 277500, 13444, 8008.
  - Disagrees on the crit elixir: Method takes Sages (Spirit + crit), not Owl.
  - Disagrees on food: Baked Salmon, not Nightfin.
  - Adds: 250341, 250335, 250937, 13446, 277493, 10305.
  - Drops: no runes listed.
- RankedBoost's caster kit for every school: Flask of Supreme Power, Greater Arcane Elixir, Elixir of Shadow Power, Elixir of the Owl, Lobster Stew, Brilliant Wizard Oil. To carry: Major Spellblasting Potion, Demonic Rune, Major Mana Potion. It adds: "Swap Elixir of Shadow Power for your school: Elixir of Nature Power for Nature, Elixir of Frost Power for Frost or Elixir of Fire Power for Fire." — [rankedboost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)

#### Mage: Frost. [Method Frost](https://www.method.gg/wow-forever/class-guides/frost-mage/enchants-and-consumables)
- Method's list is the same as Fire minus Elixir of Fire Power, with Scroll of Imbue Greater Frost 277501 in place of Greater Flame.
- Method does not list Elixir of Frost Power 17708. RankedBoost (above) does.
- Earlier row: agrees on 13512, 13454, 20749 and 277501. 17708 is disputed (RankedBoost yes, Method no). Owl versus Sages and the food are wrong as for Fire.

#### Mage: Arcane. [Method Arcane](https://www.method.gg/wow-forever/class-guides/arcane-mage/enchants-and-consumables)
- Method's list is the same as Fire, with 6373 "(if playing Fire build)".
- Scroll: Scroll of Imbue Precision 277502.
- Earlier row: it grouped Arcane with Frost and gave 277501. Correct that to 277502. The earlier row also had 17708, which Method does not list for Arcane.

#### Warlock: Destruction, Affliction, Demonology. Method (29 Nov 2026), identical text on all three pages
Sources: [Destruction](https://www.method.gg/wow-forever/class-guides/destruction-warlock/enchants-and-consumables), [Affliction](https://www.method.gg/wow-forever/class-guides/affliction-warlock/enchants-and-consumables), [Demonology](https://www.method.gg/wow-forever/class-guides/demonology-warlock/enchants-and-consumables)
- Method's text:
  - Flasks: "Flask Of Natural Aggression is currently the best when doing Hyjal Summit or Barrow Deeps raids. For the other raids and content you will most likely use the Flask Of Supreme Power."
  - Elixirs: "In Forever it looks like you will be able to use as many elixirs as you want, therefore we recommend using Elixir of Shadow Power and Greater Arcane Elixir ... The rest will be an increase but are much minor."
  - Potions: Major Spellblasting Potion for damage; "keeping a stack of Living Action Potion [20008] and Major Rejuvenation Potion [18253]".
  - Food: "Baked Salmon or Lobster Stew". The Destruction page also says "for Affliction Warlock" here, a copy-paste slip.
  - Other: "Demonic Rune will be valuable to convert your health into mana off the Global Cooldown."
- Compared with the earlier row:
  - Agrees: 13512, 13454, 9264, rune.
  - New: the Hyjal/Barrow Deeps flask is 274274, not 13512. Also new: 250937, 20008, 18253.
  - Food: Salmon or Stew, not Nightfin. The earlier report's prose already cited Wowhead Destruction for "Baked Salmon or Lobster Stew" (search summary); this confirms it.
  - Owl: Method does not name it. The Wowhead Affliction claim that Owl suits warlocks is still only a search summary; that page body did not load. RankedBoost's generic caster kit includes Owl.

#### Priest: Shadow. Method (29 Nov 2026), [Method Shadow](https://www.method.gg/wow-forever/class-guides/shadow-priest/enchants-and-consumables)
- Method's text: "In Forever, we can benefit from multiple elixirs at once. Potions will share cooldowns and we will usually prioritize using Major Spellblasting Potion."
- Method's list:
  - Flask: 13512.
  - Offensive elixirs: Owl 250337, Greater Mageblood 250341, Greater Arcane 13454, Shadow Power 9264, Elixir of Greater Spirit 250347.
  - Defensive elixirs: 250335, Major Troll's Blood Elixir 20004, Elixir of Greater Defense 13445.
  - Offensive potions: 250937; Potion of Elemental Purging 250954 "(against elementals)"; 13444; Dragonfire Potion 250953 "(on mass aoe)".
  - Defensive potions: Greater Fire 13457, Arcane 13461, Frost 13456, Nature 13458 and Shadow 13459 Protection; Free Action 5634; Limited Invulnerability 3387 ("Works like BoP, prevents aggro while it is active").
  - Food: Baked Salmon. Oil: Brilliant Wizard Oil.
- Earlier row: agrees on 13512, 13454, 9264, 250341 and the oil. Adds Owl and Greater Spirit. Food is Salmon, not Nightfin.

#### Priest: Holy. Method (2 Dec 2026), [Method Holy Priest](https://www.method.gg/wow-forever/class-guides/holy-priest/enchants-and-consumables)
- Method's list:
  - Flask: Distilled Wisdom 13511; "Flask of Natural Swiftness (Hyjal Summit & Barrow Deeps)"; "Flask of Chromatic Resistance (Onyxia / Fire Resistance progression)".
  - Elixirs: Mageblood Elixir 20007; Elixir of the Sages 13447 (the old +18/+18 elixir).
  - Potions: 13444; Greater Fire, Nature and Shadow Protection; Magic Resistance Potion 9036 ("does not stack with Paladin Aura / Shaman Totem").
  - Food: Nightfin Soup 13931; Runn Tum Tuber Surprise 18254.
  - Other: Brilliant Mana Oil 20748; Demonic Rune or Dark Rune; Juju Ember 12455 ("stacks with raid buffs"); Kreeg's Stout Beatdown 18284; Gordok Green Grog 18269.
- Method's notes:
  - Mana potion: "Use your first Major Mana Potion as soon as you are down ~2200 mana."
  - Runes: "Runes are on a separate cooldown timer from potions."
  - Protection potions: they "only last 2 minutes in WoW Forever. On Onyxia, pop Greater Fire Protection Potion right as Phase 2 begins ... and maintain Juju Ember ... throughout the fight."
- Compared with the earlier row and RankedBoost:
  - Disagrees with the earlier row: Method gives no Greater Cleric's, no Greater Mageblood, and no Sage's Tea. It uses Classic-era picks instead (20007, 13447, Nightfin, Runn Tum).
  - This looks out of date. On WH-F, Nightfin is +22 spell damage and Runn Tum +15 Int, while Sage's Tea gives +44 healing. RankedBoost's healer kit has Greater Cleric's, Greater Mageblood, Owl and Sage's Tea ([rankedboost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)).
  - The Natural flask pick (Swiftness) agrees with the Restoration Druid page.

#### Priest: Discipline
- Method's page returns "404 Page not found": [Method Disc](https://www.method.gg/wow-forever/class-guides/discipline-priest/enchants-and-consumables). No other per-spec Discipline list was read. The earlier row (same kit as Holy) is still unverified.

#### Druid: Balance. Method (30 Nov 2026), [Method Balance](https://www.method.gg/wow-forever/class-guides/balance-druid/enchants-and-consumables)
- Method's list:
  - Flask: 13512.
  - Offensive elixirs: Owl 250337; Greater Mageblood 250341; Greater Arcane 13454; Nature Power 250343; "Elixir Of Sages / Elixir Of The Whale" (250338 or 250348).
  - Defensive elixirs: 250335, 20004, 13445.
  - Offensive potions: 250937; 250954; 13444; Dragonfire 250953 "Used for AoE while in Melee"; Caustic Smog 250951 "Used for AoE while not in melee"; Venomous Blood 250950 "niche use case if a boss applies raid wide bleeds".
  - Defensive potions: all five Greater Protection potions, Free Action, Living Action, Limited Invulnerability.
  - Food: Baked Salmon. Oil: Brilliant Wizard Oil.
  - Other: Dark Rune or Demonic Rune; SAF-T Clever Dynamite 260814; Goblin Sapper Charge 10646 ("Engineering and Melee range required").
- Earlier row: confirms 13512, 13454, 250343 and 250337 (all were inference before). Adds 250341 and Sages/Whale. Food is Salmon, not Nightfin.

#### Druid: Restoration. Method (30 Nov 2026), [Method Resto Druid](https://www.method.gg/wow-forever/class-guides/restoration-druid/enchants-and-consumables)
- Method's list:
  - Flasks: "You can have only one flask active at any given time": Distilled Wisdom 13511; "Flask of Natural Swiftness [274276] (for Raids)".
  - Elixirs: "as a cheaper alternative to flasks": Greater Cleric's 250333; Elixir of the Sages 13447.
  - Potions: "Keep in mind that potions have a shared cooldown": Major Rejuvenation 18253; 13444; Major Mender's 250949; Living Action 20008.
  - Food and drink: Sage's Tea 249870.
  - Other: Brilliant Wizard Oil 20749.
- Compared with the earlier row:
  - Disagrees on the Natural flask: Method picks Swiftness (haste). The earlier row said 274274 over 274276, citing a Wowhead search summary.
  - Disagrees on the oil: Method picks Brilliant Wizard Oil, not 20747 or 20748.
  - Agrees: 13511, 250333, Sage's Tea (now with ID 249870).
  - Missing from Method: 250341 and Sages/Whale.

#### Shaman: Elemental. Method (3 Dec 2026), [Method Elemental](https://www.method.gg/wow-forever/class-guides/elemental-shaman/enchants-and-consumables)
- Method's list: Flask 13512. Elixirs: Owl 250337, Nature Power 250343, Greater Arcane 13454, Greater Mageblood 250341. Potion 250937. Food Nightfin Soup 13931. Other: Brilliant Wizard Oil 20749.
- Earlier row: confirms 13512, 13454, 250343, 250341, Nightfin and the oil. Adds Owl and Spellblasting.
- Note: Method picks Nightfin for Elemental but Salmon for Balance. Baked Salmon is strictly better on WH-F (+28 against +22, and the higher-level food).

#### Shaman: Restoration. Method (3 Dec 2026), [Method Resto Shaman](https://www.method.gg/wow-forever/class-guides/restoration-shaman/enchants-and-consumables)
- Method's list: Flask Distilled Wisdom 13511. Elixirs: Greater Cleric's 250333, Greater Mageblood 250341, Owl 250337, Sages 250338. Potion: Major Mender's 250949. Food: Sage's Tea 249870. Other: Brilliant Mana Oil 20748 and Brilliant Wizard Oil 20749.
- Earlier row: confirms 13511, 250333, 250341, 20748 and Sage's Tea. Adds Owl, Sages, Mender's and Wizard Oil. Peace Tea should be removed (it is level 5; see above).

#### Paladin: Holy. Method (30 Nov 2026), [Method Holy Paladin](https://www.method.gg/wow-forever/class-guides/holy-paladin/enchants-and-consumables)
- Method's table:
  - Flask: "Flask of Distilled Wisdom or Greater Cleric's Elixir". The page treats the elixir as a flask alternative.
  - Potion: "Major Mana Potion or Major Mender's Potion".
  - Food: "Sunrise Omelette [238639] or Specklefin Feast [238641] / Grand Lobster Banquet [238642]".
  - Drink: Sage's Tea.
  - Oil: Brilliant Wizard Oil.
- Compared with the earlier row:
  - Agrees: 13511, 250333, Sage's Tea, Wizard Oil.
  - New: the item-level-65 foods.
  - Not on Method's page: 250341 and Owl.
  - Open: listing both a Food and a Drink implies two Well Fed buffs. All of these tooltips say "well fed", and RankedBoost says a second Well Fed food replaces the first ([rankedboost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)). Probably only one counts.
  - Not sourced: where the 238639-238642 foods come from in December 2026 (item level 65 and no XP clause, so possibly a later phase).

#### Healer kit, all healers. RankedBoost, [rankedboost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Raid stack: Flask of Distilled Wisdom; Greater Cleric's Elixir; Greater Mageblood Elixir; Elixir of the Owl; Sage's Tea ("15 min +44 healing"); Brilliant Mana Oil ("15 mana every 5 sec and +30 healing").
- To carry: Major Mender's Potion ("30 sec +88 healing"), Major Mana Potion, Dark Rune.
- Usage note: "Drink Major Mender's Potion ... at the start of the heaviest damage phase."

#### Forever-specific items asked about
- Natural flasks in Hyjal and Barrow Deeps:
  - Warlocks: Method recommends Natural Aggression (crit).
  - Holy Priest and Restoration Druid: Method recommends Natural Swiftness (haste).
  - No Method page for any Mage, Shadow Priest, Balance, Elemental, Resto Shaman or Holy Paladin mentions a Natural flask.
- Greater Cleric's 250333: Method lists it for Resto Druid, Resto Shaman and Holy Paladin; RankedBoost for healers. Method's Holy Priest page does not.
- Greater Mageblood 250341: Method lists it for all mages, Shadow Priest, Balance, Elemental and Resto Shaman; RankedBoost for healers.
- Owl 250337: Method lists it for Shadow Priest, Balance, Elemental and Resto Shaman; RankedBoost for both caster and healer kits.
- Sages 250338: Method lists it for all mages, Balance (or Whale) and Resto Shaman. Whale 250348 appears only for Balance.
- Elixir of Nature Power 250343: Method lists it for Balance and Elemental; RankedBoost for nature casters.
- Elixir of Holy Power 21546: no caster or healer guide read recommends it. RankedBoost's catalog tags it "Casters Healers", "+40 Holy spell damage". It is damage only, so it is useless for healing.
- Nightfin Soup: Method's Elemental and Holy Priest pages only.
- Sage's Tea: Method's Resto Druid, Resto Shaman and Holy Paladin pages, and RankedBoost.
- Peace Tea: no raid guide recommends it.
- Lobster Stew: Method's Warlock pages and RankedBoost. Baked Salmon: Method's Mage, Warlock, Shadow Priest and Balance pages.

### Inferences
Suggested corrected rows, using IDs only:
- Fire Mage: 13512; 13454 + 6373 + 250341 + 250338 (or 250337); 13935 or 13933; 20749 + 277500; 250937, 13444, 8008, rune.
- Frost Mage: as Fire without 6373; 17708 optional (disputed); scroll 277501.
- Arcane Mage: as Frost; scroll 277502.
- Warlock (all specs): 13512, or 274274 in Hyjal/Barrow Deeps; 13454 + 9264 (+ 250337 optional); 13935 or 13933; 20749; 250937, 12662/20520, 13444; 18253 and 20008 as backups.
- Shadow Priest: 13512; 13454 + 9264 + 250337 + 250341 (+ 250347); 13935; 20749; 250937, 13444, rune.
- Balance: 13512; 13454 + 250343 + 250337 + 250341 (+ 250338/250348); 13935; 20749; 250937, 13444, rune.
- Elemental: 13512; 13454 + 250343 + 250337 + 250341; 13935 is better than Method's 13931 by tooltip; 20749; 250937.
- Healers: 13511, or 274276 in Hyjal/Barrow Deeps; 250333 + 250341 + 250337 (+ 250338/250348 or 13447); 249870 Sage's Tea; 20748 or 20749; 250949, 13444, 20520/12662.
- For an addon, Method's Holy Priest list should be treated as a legacy fallback, not the default. It conflicts with RankedBoost and with Method's own other healer pages.
- Caster food: 13935 and 13933 are interchangeable (same Use spell 1249516, same +28 spell damage). A checklist can accept either as the same buff.

### Gaps
- Discipline Priest: no guide page read (Method 404). Its row is unverified.
- Wowhead Forever guide bodies (all specs) and Icy Veins were unreadable. The earlier Wowhead-attributed claims (Owl for warlocks, crit flask over haste flask for Resto Druid, Lesser Mana Oil for Resto Druid) remain search summaries only. The last two are contradicted by Method.
- Specklefin Feast and Grand Lobster Banquet: full tooltip text was cut off in my capture. How players obtain the item-level-65 foods in December 2026 is unknown.
- Well Fed aura spell IDs for the new foods are still unknown. The tooltip links only the Use/eat spells: 1249516 for Salmon and Stew, 1249925 for Sage's Tea, 1225772/1225780 for Sunrise Omelette.

## Stacking: Owl/Sages/Whale, Greater Mageblood vs Mageblood, Owl vs Arcane Intellect, Scroll of Imbue with Wizard Oil, any +40 fire elixir?

### Takeaway
No source read in this pass confirms these four stacking rules for Forever:
- Owl, Sages and Whale with each other.
- Greater Mageblood with Mageblood.
- Owl with Arcane Intellect.
- Scroll of Imbue with an oil.

RankedBoost marks the same-stat rules "Not confirmed for WoW Forever". Method recommends Owl and Sages together (Resto Shaman), which suggests Method expects them to stack, but it gives Sages or Whale as alternatives (Balance). There is no +40 fire elixir in Forever. Item 21546 is Holy Power, and the strongest fire-specific additions are Elixir of Fire Power (+10) and the Mage-only Scroll of Imbue Greater Flame (+20 fire, staff only).

### Cited Findings
- General rule (RankedBoost): elixirs stack "Several, with no Battle or Guardian slots ... Confirmed".
- Two elixirs for one stat (RankedBoost): "In the original game only the stronger one counted ... one per stat", marked "Original rule / Not confirmed for WoW Forever". — [rankedboost consumables](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- RankedBoost's per-item stacking notes, all marked "Not confirmed":
  - Owl: "Same stat as Elixir of the Sages and Elixir of Greater Intellect: use one".
  - Elixir of Sages: "Same stat as Elixir of the Whale and Elixir of Greater Spirit: use one".
  - Whale: "Same stat as Elixir of Sages and Elixir of Greater Spirit: use one".
  - Greater Mageblood: "Same stat as Mageblood Elixir: use one".
  - RankedBoost also says: "Elixir of Sages and Elixir of the Whale give the same +25 Spirit and +2% crit, so buy whichever is cheaper".
  - Source: [rankedboost consumables](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
  - RankedBoost groups these by stat (Spirit, Intellect). It never says the shared +2% crit makes Owl and Sages exclusive.
- Method's position:
  - "Elixirs stack, so you can use all of them that are listed!" (Mage pages).
  - The Resto Shaman page lists Owl 250337 and Sages 250338 together.
  - The Balance page lists "Elixir Of Sages / Elixir Of The Whale" as alternatives.
  - The Holy Priest page lists Mageblood Elixir 20007. No page lists 20007 together with 250341.
  - Sources: [Method Fire](https://www.method.gg/wow-forever/class-guides/fire-mage/enchants-and-consumables), [Method Resto Shaman](https://www.method.gg/wow-forever/class-guides/restoration-shaman/enchants-and-consumables), [Method Balance](https://www.method.gg/wow-forever/class-guides/balance-druid/enchants-and-consumables)
- Method's consumables list says flasks now stack with elixirs: "in WoW Forever this seems to have changed with Flasks now stacking alongside Elixirs." — [Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)
- Naming trap: Method's alchemy page labels the +25 Spirit / +2% crit item "Elixir Of The Sages", which is the name of the old 13447. Match by ID. — [Method alchemy](https://www.method.gg/wow-forever/all-alchemy-recipes-and-best-alchemy-consumables-in-wow-forever)
- Owl and Arcane Intellect:
  - RankedBoost's buff page gives Arcane Intellect as "+31 Intellect", lasting 1 hour and reaching the raid. Its camp buffs, such as the Incense Candle (+25 Intellect), are said not to stack with the class buff they copy. It says nothing about elixirs against class buffs. — [rankedboost buffs](https://rankedboost.com/world-of-warcraft/forever/buffs/)
  - The earlier Icy Veins claim ("Owl's Intellect does not stack with Arcane Intellect") stays an unread search summary.
  - No source read here confirms or refutes it.
- Potions and runes:
  - Combat potions share one 2-minute cooldown, including Spellblasting and Mender's. "Major Healthstone, Demonic Rune, Dark Rune and the Battle Standards share their own 2-minute cooldown." Both rows are marked "Confirmed". — [rankedboost consumables](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
  - Method agrees: "Runes are on a separate cooldown timer from potions." — [Method Holy Priest](https://www.method.gg/wow-forever/class-guides/holy-priest/enchants-and-consumables)
- Weapon oils and stones: "1 per weapon", marked "Original rule / Not confirmed for WoW Forever". — [rankedboost buffs](https://rankedboost.com/world-of-warcraft/forever/buffs/)
- Scrolls of Imbue:
  - The tooltips say "Imbue a staff with magic for 1 hour". The 277500-277502 scrolls are staff-only and Mage-only. — [WH-F 277500](https://nether.wowhead.com/tooltip/item/277500?dataEnv=16&locale=0)
  - Method recommends both a Scroll of Imbue and Brilliant Wizard Oil on each Mage page. It does not say they coexist on one weapon. — [Method Fire](https://www.method.gg/wow-forever/class-guides/fire-mage/enchants-and-consumables)
  - A search summary of Conquest Capped's Arcane page says players report the scroll and Brilliant Wizard Oil stack on a staff, and that one-hand users use the oil alone. The page itself could not be fetched. — [conquestcapped](https://conquestcapped.com/guides/wow-forever/wow-forever-arcane-mage-enchants/)
- Fire elixirs:
  - 21546 is "Elixir of Holy Power", "Increases spell Holy damage by up to 40". — [WH-F 21546](https://nether.wowhead.com/tooltip/item/21546?dataEnv=16&locale=0)
  - Method's alchemy recipe list has Elixir of Fire Power (2x Fire Oil, Kingsblood, Leaded Vial) and Elixir of Holy Power (3x Fire Oil, 3x Firebloom, Crystal Vial), and no greater fire elixir. — [Method alchemy](https://www.method.gg/wow-forever/all-alchemy-recipes-and-best-alchemy-consumables-in-wow-forever)
  - RankedBoost's swap advice for Fire is "Elixir of Fire Power". — [rankedboost consumables](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)

### Inferences
- The addon should not hard-code Owl, Sages and Whale as mutually exclusive. The only claim of exclusivity is an unread search summary, while Method recommends Owl plus Sages together. Model exclusivity by stat (Spirit: 250338, 250348, 250347, and partly 13447; Mageblood: 250341 and 20007), mark it "unconfirmed", and let aura reads decide.
- Arcane Intellect against Owl: until in-game evidence exists, the checklist should not tell anyone to skip Owl because of Arcane Intellect.
- Scroll of Imbue: treat it as a Mage staff item checked alongside the oil, not instead of it. Confirm at runtime via `C_Item.GetWeaponEnchantInfo`, which can return more than one entry per slot.
- Fire: Fire Mages get +10 (6373) plus +20 (277500) of fire-only power. There is no +40.

### Gaps
- No in-game or official confirmation of any of these:
  - Owl, Sages and Whale crit overlap.
  - Mageblood against Greater Mageblood.
  - Owl against Arcane Intellect, and Sages/Whale against Divine Spirit.
  - The imbue plus oil combination.
  - Food plus drink (two Well Fed buffs).
- Blizzard news and forums were not searched in depth this pass. No official stacking post was found in earlier passes either.

## Item IDs and effects for Sage's Tea, Peace Tea, Lobster Stew, Baked Salmon and other recommended items missing from the earlier report

### Takeaway
All were found and verified on the Wowhead Forever tooltip endpoint:
- Sage's Tea 249870 (+44 healing).
- Peace Tea 249865 (level 5, +2 healing; leveling only).
- Lobster Stew 13933 and Baked Salmon 13935 (both +28 spell damage, same Use spell).

Twelve more items that guides recommend were missing from the earlier report and are now verified: 250937, 250949, 250954, 250953, 250951, 250950, 277493, 277502, 10305, 260814, 238639, 238641/238642.

### Cited Findings
- Item ID | name | Use spell(s) | effect (all from `nether.wowhead.com/tooltip/item/<id>?dataEnv=16&locale=0`):
  - 249870 | Sage's Tea | 1249925 (+1137, 1243969) | 3525 mana over 30 sec; Well Fed +44 Healing Power 15 min; +5% kill XP. — [WH-F](https://nether.wowhead.com/tooltip/item/249870?dataEnv=16&locale=0)
  - 249865 | Peace Tea | (item level 5) | 190.8 mana over 18 sec; +2 Healing Power 15 min. — [WH-F](https://nether.wowhead.com/tooltip/item/249865?dataEnv=16&locale=0)
  - 249869 | Sunny Tea | requires 35 | 2394 mana; +33 Healing Power. — [WH-F](https://nether.wowhead.com/tooltip/item/249869?dataEnv=16&locale=0)
  - 13933 | Lobster Stew | 1249516 (+1131, 1243969) | 2585 health over 30 sec; +28 Spell Damage 15 min. — [WH-F](https://nether.wowhead.com/tooltip/item/13933?dataEnv=16&locale=0)
  - 13935 | Baked Salmon | 1249516 | identical to Lobster Stew. — [WH-F](https://nether.wowhead.com/tooltip/item/13935?dataEnv=16&locale=0)
  - 250937 | Major Spellblasting Potion | 1251932 | +47 spell damage, 30 sec. — [WH-F](https://nether.wowhead.com/tooltip/item/250937?dataEnv=16&locale=0)
  - 250949 | Major Mender's Potion | 1251948 | +88 spell healing, 30 sec. — [WH-F](https://nether.wowhead.com/tooltip/item/250949?dataEnv=16&locale=0)
  - 250954 | Potion of Elemental Purging | 1252558 | +105 spell damage against Elementals, 5 min. — [WH-F](https://nether.wowhead.com/tooltip/item/250954?dataEnv=16&locale=0)
  - 250953 | Dragonfire Potion | 1252554 | 280 fire in a cone, plus a DoT. — [WH-F](https://nether.wowhead.com/tooltip/item/250953?dataEnv=16&locale=0)
  - 250951 | Caustic Smog Potion | 1252525 | 12 sec nature cloud. — [WH-F](https://nether.wowhead.com/tooltip/item/250951?dataEnv=16&locale=0)
  - 250950 | Potion of Venomous Blood | 1251986 | bleed-triggered nature doses. — [WH-F](https://nether.wowhead.com/tooltip/item/250950?dataEnv=16&locale=0)
  - 277493 | Scroll of Cat Familiar (Mage) | 1302303 | +12 Int, 1 hour. — [WH-F](https://nether.wowhead.com/tooltip/item/277493?dataEnv=16&locale=0)
  - 277500 / 277501 / 277502 | Scroll of Imbue Greater Flame / Greater Frost / Precision (Mage, staff) | 1302311 / 1302312 / 1302310 | +20 fire / +20 frost / +1% crit, 1 hour. — [WH-F 277502](https://nether.wowhead.com/tooltip/item/277502?dataEnv=16&locale=0)
  - 10305 | Scroll of Protection IV | 12175 | +240 armor, 30 min. — [WH-F](https://nether.wowhead.com/tooltip/item/10305?dataEnv=16&locale=0)
  - 260814 | SAF-T Clever Dynamite | 1269282 | 340-460 fire, 5 yd, 1 min cooldown. — [WH-F](https://nether.wowhead.com/tooltip/item/260814?dataEnv=16&locale=0)
  - 238639 | Sunrise Omelette | 1225772, 1225780 | +25 spell damage, +55 Healing Power, +10 Stamina, 15 min (item level 65, requires 55). — [WH-F](https://nether.wowhead.com/tooltip/item/238639?dataEnv=16&locale=0)
  - 238641 / 238642 | Specklefin Feast / Grand Lobster Banquet | 1225906 / 1225907 (+1225774, 1225782) | a feast for 40 players lasting 3 min; Well Fed includes +20 AP, +23 spell damage, +44 Healing Power (text cut off). — [WH-F 238641](https://nether.wowhead.com/tooltip/item/238641?dataEnv=16&locale=0)
  - Also recommended and already in the earlier data (no change): 250335, 250347, 20004, 13445, 18253, 20008, 5634, 3387, 9036, 13513, 12455, 18269, 18284, 10646, 13446.

### Inferences
- The tea line is a mana drink that also gives a healing Well Fed buff, so Sage's Tea covers both drink and food for healers. That is consistent with RankedBoost listing it as the healer "food".

### Gaps
- Well Fed aura IDs for all of these foods.
- Weapon enchant IDs for oils and imbue scrolls.
- The full text of 238641/238642.
- Whether these items are obtainable at raid launch.
