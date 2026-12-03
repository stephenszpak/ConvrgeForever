# Raid consumables for caster DPS and healers (level 60, Classic Era IDs, with WoW Forever differences)

**Read this first.** Wowhead runs a separate WoW Forever database (`wowhead.com/forever/...`, patch label 1.60.1). I checked every ID below against BOTH the Classic Era and the Forever tooltip data. WoW Forever is NOT a copy of Classic Era for consumables: one core caster elixir has been replaced under the same item ID, there is a whole new alchemy range (item IDs 250327-250354, plus Hyjal flasks 274273-274276), foods were reworked with new spell IDs, and protection potions last 2 minutes instead of 1 hour. A table built from Classic Era data alone will be wrong in several places. Details are in the first sub-section.

How IDs were verified: `https://nether.wowhead.com/classic/tooltip/item/<id>` and `https://nether.wowhead.com/forever/tooltip/item/<id>` (and `/tooltip/spell/<id>`), which return the item name, use text and the linked spell ID. The human-readable pages are `https://www.wowhead.com/classic/item=<id>` and `https://www.wowhead.com/forever/item=<id>`. "Buff spell" below is the spell the item's Use effect links to; for elixirs and flasks that spell is the aura (the spell tooltip has a buff description). Food is the exception (see the gaps).

What I could not do: the bodies of the Wowhead Forever class guides did not come through the fetch tool (only title, author, date), and icy-veins.com, kovarel.com, rankedboost.com, theclick.gg, metaforge.app and lfcarry.com are outside this session's allowed network domains. So per-spec recommendations for Forever come from search-result summaries of those pages, and per-spec Classic Era recommendations are conventional practice from background knowledge, labelled as such.

## For each spec: which flask, elixirs, food, alcohol, oils, potions, runes and other items?

### Takeaway
All item and Use-spell IDs for the classic list are verified, but in WoW Forever the caster and healer kits have changed: healers now have Greater Cleric's Elixir (250333) and Greater Mageblood Elixir (250341), Nightfin Soup is now +22 spell damage (a caster DPS food, no longer mp5), and item 21546 is Elixir of Holy Power, not Elixir of Greater Firepower. Build the table from the Forever columns and keep Classic Era values only as a fallback.

### Cited Findings

#### WoW Forever differences (prominent)

- Item 21546 is "Elixir of Holy Power" in Forever (spell 1310077 "Holy Power", +40 Holy spell damage, 30 min). In Classic Era the same ID is Elixir of Greater Firepower (spell 26276, +40 fire). The recipe item 21547 is likewise "Recipe: Elixir of Holy Power" (Fire Oil x3, Firebloom x3, Crystal Vial). — [Forever](https://www.wowhead.com/forever/item=21546); [Classic](https://www.wowhead.com/classic/item=21546/elixir-of-greater-firepower)
- Renamed in Forever, same item ID and same spell ID: 20007 Mageblood Potion -> "Mageblood Elixir" (24363); 3825 Elixir of Fortitude -> "Elixir of Lesser Fortitude" (3593, +120 hp); 13445 Elixir of Superior Defense -> "Elixir of Greater Defense" (11348, +450 armor); 8951 Elixir of Greater Defense -> "Elixir of Defense" (11349, +250 armor); 20004 Major Troll's Blood Potion -> "Major Troll's Blood Elixir" (24361); 3386 Elixir of Poison Resistance -> "Potion of Poison Cleansing" (26677); 6373 Elixir of Firepower -> "Elixir of Fire Power" (7844, +10 fire); 9206 Elixir of Giants -> "Elixir of Greater Strength" (11405). — [Forever item pages](https://www.wowhead.com/forever/item=20007)
- Name trap: Forever's "Elixir of Greater Defense" is item 13445 (was 8951 in Classic Era), and Forever's "Elixir of Fortitude" is the NEW item 250334 (+200 hp), not 3825. Match by ID, never by name. — [Forever 13445](https://www.wowhead.com/forever/item=13445); [Forever 250334](https://www.wowhead.com/forever/item=250334)
- New Forever alchemy items (all "Lasts 30 min", 3 sec cooldown, stack 20; item ID | name | Use/aura spell ID | effect), verified on the Forever tooltip endpoint — [Greater Cleric's Elixir](https://www.wowhead.com/forever/item=250333/greater-clerics-elixir):
  - 250333 | Greater Cleric's Elixir | 1250926 | +40 healing (recipe: Arthas' Tears x3, Purple Lotus, Crystal Vial)
  - 250332 | Cleric's Elixir | 1250925 | +30 healing
  - 250331 | Lesser Cleric's Elixir | 1250924 | +20 healing
  - 250330 | Minor Cleric's Elixir | 1250922 | +10 healing
  - 250341 | Greater Mageblood Elixir | 1250948 | 20 mana per 5 sec
  - 250340 | Lesser Mageblood Elixir | 1250944 | 6 mp5
  - 250339 | Minor Mageblood Elixir | 1250942 | 3 mp5
  - 250337 | Elixir of the Owl | 1250940 | +25 Intellect, +2% crit
  - 250338 | Elixir of Sages (not "of the Sages") | 1250941 | +25 Spirit, +2% crit
  - 250348 | Elixir of the Whale | 1250981 | +25 Spirit, +2% crit (same text as 250338)
  - 250328 | Elixir of Cunning | 1250918 | +25 Agility and Intellect
  - 250343 | Elixir of Nature Power | 1250972 | +40 nature spell damage
  - 250342 | Lesser Arcane Elixir | 1250971 | +15 spell damage
  - 250347 | Elixir of Greater Spirit | 1250979 | +18 Spirit (250346 Spirit +10, 250345 Lesser +6, 250344 Minor +3)
  - 250354 | Elixir of Intellect | 1250989 | +10 Int (250353 Lesser +6)
  - 250336 | Elixir of Wicked Regeneration | 1250932 | 9 health and 10 mana per 5 sec
  - 250335 | Elixir of Greater Fortitude | 1250931 | +400 max health (250334 Elixir of Fortitude, 1250928, +200)
  - 250329 | Elixir of the Phalanx | 1250920 | +400 health, +500 armor
  - Melee, for completeness: 250351 Elixir of the Grizzly (1250986), 250350 Elixir of Ferocity (1250985), 250349 Elixir of Strength (1250984); 250327 Potion of Predatory Senses (1250889)
- New Hyjal flasks (item level 60, requires 55, 2 hrs, persist through death, "one flask at a time"): 274273 Flask of Natural Accuracy (spell 1293740, +30 Stamina, +2% hit in Mount Hyjal, Hyjal Summit and the Barrow Deeps); 274274 Natural Aggression (1293741, +2% crit there); 274275 Natural Precision (1293742, 2% less dodged/parried); 274276 Natural Swiftness (1293743, +2% haste there). — [Forever 274273](https://www.wowhead.com/forever/item=274273); summary of the family at [wowforeverraid.com](https://wowforeverraid.com/news/natural-flasks-hyjal-raids). Third-party spell records disagree on the bonus sizes (5% haste, 4% crit) — [gamemaps.net](https://www.gamemaps.net/game/wow_forever/spells/1293743-flask-of-natural-accuracy); the Wowhead item tooltips say 2%.
- Raids named for Forever in December 2026 are Barrow Deeps, Hyjal Summit and Onyxia's Lair, opening 9 December 2026 per a fan guide (search summary; page not fetchable). — [theclick.gg](https://www.theclick.gg/?p=129818). This is not the Molten Core to Naxxramas ladder.
- Food reworked in Forever (new "Nutritious Food" Use spells; all 15 min Well Fed plus "+5% experience from kills") — [Forever Nightfin Soup](https://www.wowhead.com/forever/item=13931/nightfin-soup):
  - 13931 Nightfin Soup: +22 Spell Damage (Use spell 1249513). Classic Era: 8 mp5 for 10 min (Use 18233).
  - 18254 Runn Tum Tuber Surprise: +15 Intellect for 15 min (Use 1248396). Classic Era: +10 Int for 10 min (Use 22731).
  - 21217 Sagefish Delight: +7 Spell Damage (Use 1249507). Classic Era: 6 mp5 (Use 25691).
  - 21072 Smoked Sagefish: +4 Spell Damage (Use 1249504). Classic Era: 3 mp5.
  - 12218 Monster Omelet: +15 Stamina (Use 1248394). 18045 Tender Wolf Steak: +15 Agility (Use 1248395). 13928 Grilled Squid: +1% crit (Use 1249522). 20452 Smoked Desert Dumplings: +20 Strength (Use 1248401).
  - Unchanged: 21023 Dirge's Kickin' Chimaerok Chops, +25 Stamina, Use 25660.
- Weapon oils changed in Forever (same item and Use spell IDs): 20749 Brilliant Wizard Oil now "+36 spell damage and healing, +1% spell crit"; 20748 Brilliant Mana Oil now 15 mp5 and +30 healing (Classic Era 12 mp5, +25); 20750 Wizard Oil "+24 damage and healing"; 20747 Lesser Mana Oil 10 mp5 and +20 healing (Classic Era 8 mp5). 23123 Blessed Wizard Oil unchanged (+60 vs undead, 1 hour). — [Forever 20749](https://www.wowhead.com/forever/item=20749); [Forever 20748](https://www.wowhead.com/forever/item=20748)
- Greater Protection Potions (13456-13461) in Forever: "Absorbs 1950 to 3250 ... Lasts 2 min" (Classic Era: lasts 1 hour). Frozen Rune 22682 still says 1 hour. — [Forever 13457](https://www.wowhead.com/forever/item=13457); [Classic 13457](https://www.wowhead.com/classic/item=13457)
- Other Forever value changes: flasks and elixirs stack to 20 (Classic Era 5); Major Healing Potion restores 1313-2188 (Classic Era 1050-1750); Heavy Runecloth Bandage 2504 (was 2000); Major Healthstone 9421 restores 1440 (was 1200); Elixir of the Mongoose lasts 30 min (was 1 hour); Purification Potion removes "one Curse or Bane". — [Forever 13446](https://www.wowhead.com/forever/item=13446)
- Forever role kits per a fan planner (search summary): healer = Flask of Distilled Wisdom, Greater Cleric's Elixir, Greater Mageblood Elixir, Major Mana Potions, Dark Runes, Brilliant Mana Oil, Sage's Tea; caster = Flask of Supreme Power, Greater Arcane Elixir, Greater Mageblood Elixir, Brilliant Wizard Oil. — [wowforevertalent.com](https://wowforevertalent.com/raids/consumables/)
- Wowhead's Forever Affliction Warlock guide (Zephan, updated 2026/12/01, patch 1.60.1) recommends Elixir of the Owl for warlocks because Intellect is worth more to them than Spirit (search summary). — [Wowhead](https://www.wowhead.com/forever/guide/classes/warlock/affliction/enchants-consumables-pve-dps)
- A fan Fire Mage list for Forever: Flask of Supreme Power, Greater Arcane Elixir, Elixir of Fire Power, Elixir of Cunning, Elixir of Sages, Brilliant Wizard Oil, Lobster Stew, mana gems, Demonic Rune (search summary). — [zockify.com](https://www.zockify.com/forever/mage/fire/). Another fan guide says Elixir of Fire Power is only +10 fire versus Greater Arcane Elixir's +35 and treats Greater Arcane as the main elixir. — [conquestcapped.com](https://conquestcapped.com/guides/wow-forever/wow-forever-fire-mage-enchants/)
- Wowhead's Forever Restoration Shaman guide lists Lesser then Greater Cleric's Elixir, Brilliant Mana Oil, and "Sage's Tea or Peace Tea" as food (search summary, described as leveling advice). — [Wowhead](https://www.wowhead.com/forever/guide/classes/shaman/restoration/enchants-consumables-pve-healer)
- A fan guide says healing potions are moving into First Aid in Forever's recipe system (search summary). — [theclick.gg](https://www.theclick.gg/?p=129818)

#### Master ID table (item ID | Classic Era name | Use/aura spell ID | Classic Era effect | Forever status)

Source for every row: [Classic tooltip data](https://www.wowhead.com/classic/item=13512) and [Forever tooltip data](https://www.wowhead.com/forever/item=13512), substituting the item ID.

Flasks
- 13512 | Flask of Supreme Power | 17628 | +150 spell damage, 2 hrs, persists through death | same
- 13511 | Flask of Distilled Wisdom | 17627 | +2000 max mana | same
- 13510 | Flask of the Titans | 17626 | +1200 max health | same
- 13513 | Flask of Chromatic Resistance | 17629 | +25 all resistances | same
- 13506 | Flask of Petrification | 17624 | stone form 1 min | same

Elixirs
- 13454 | Greater Arcane Elixir | 17539 | +35 spell damage, 1 hr | same
- 9155 | Arcane Elixir | 11390 | +20 spell damage, 30 min | same
- 9264 | Elixir of Shadow Power | 11474 | +40 shadow, 30 min | same
- 21546 | Elixir of Greater Firepower | 26276 | +40 fire, 30 min | **REPLACED: Elixir of Holy Power, spell 1310077**
- 6373 | Elixir of Firepower | 7844 | +10 fire, 30 min | renamed Elixir of Fire Power
- 17708 | Elixir of Frost Power | 21920 | +15 frost, 30 min | same
- 13447 | Elixir of the Sages | 17535 | +18 Int and Spirit, 1 hr | same (distinct from new 250338)
- 9179 | Elixir of Greater Intellect | 11396 | +25 Int, 1 hr | same
- 20007 | Mageblood Potion | 24363 ("Mana Regeneration") | 12 mp5, 1 hr | renamed Mageblood Elixir
- 9088 | Gift of Arthas | 11371 | +10 shadow resist, disease proc, 30 min | same
- 3825 | Elixir of Fortitude | 3593 ("Health II") | +120 max health, 1 hr | renamed Elixir of Lesser Fortitude
- 13445 | Elixir of Superior Defense | 11348 ("Greater Armor") | +450 armor, 1 hr | renamed Elixir of Greater Defense
- 8951 | Elixir of Greater Defense | 11349 ("Armor") | +250 armor, 1 hr | renamed Elixir of Defense
- 20004 | Major Troll's Blood Potion | 24361 | 20 hp5, 1 hr | renamed ... Elixir
- 3386 | Elixir of Poison Resistance | 26677 ("Cure Poison", instant, no aura) | cures up to four poisons | renamed Potion of Poison Cleansing

Blasted Lands and Zanza
- 8423 | Cerebral Cortex Compound | 10692 ("Infallible Mind") | +25 Int, 60 min, 1 hour cooldown | same
- 8424 | Gizzard Gum | 10693 ("Spiritual Domination") | +25 Spirit | same
- 8411 | Lung Juice Cocktail | 10668 ("Spirit of Boar") | +25 Stamina | same
- 8410 R.O.I.D.S. (10667) and 8412 Ground Scorpok Assay (10669) are the melee ones | same
- 20079 | Spirit of Zanza | 24382 | +50 Spirit and Stamina, 2 hrs | same
- 20081 | Swiftness of Zanza | 24383 | +20% run speed | same
- 20080 | Sheen of Zanza | 24417 | 3% spell reflect | same
- 12458 | Juju Guile | 16327 | +30 Int, 30 min | same (12455 Juju Ember 16326 +15 fire resist 10 min; 12457 Juju Chill 16325 +15 frost resist 10 min)

Food and drink (Use spell is the eating spell; see gaps for the Well Fed aura)
- 18254 | Runn Tum Tuber Surprise | Use 22731 | +10 Int, 10 min | Forever Use 1248396, +15 Int 15 min
- 13931 | Nightfin Soup | Use 18233 | 8 mp5, 10 min | Forever Use 1249513, +22 spell damage
- 21217 | Sagefish Delight | Use 25691 | 6 mp5, 15 min | Forever Use 1249507, +7 spell damage
- 21023 | Dirge's Kickin' Chimaerok Chops | Use 25660 | +25 Stamina, 15 min | same
- 12218 | Monster Omelet | Use 10256 | +12 Stamina and Spirit | Forever Use 1248394, +15 Stamina
- 13813 | Blessed Sunfruit Juice | 18140 | +10 Spirit, 10 min (a drink) | same
- 19318 | Bottled Alterac Spring Water | 23698 | +10 Spirit, 10 min | same

Alcohol
- 18284 | Kreeg's Stout Beatdown | 22790 | +25 Spirit, -5 Int, 15 min | same
- 21151 | Rumsey Rum Black Label | 25804 | +15 Stamina, 15 min | same
- 18269 | Gordok Green Grog | 22789 | +10 Stamina, 15 min | same
- 21114 | Rumsey Rum Dark | 25722 | +10 Stamina, 15 min | not rechecked in Forever

Weapon oils (Use spell applies a temporary weapon enchant, not a player aura)
- 20749 | Brilliant Wizard Oil | 25122 | +36 spell damage, +1% spell crit, 30 min, 5 charges | text changed (damage and healing)
- 20748 | Brilliant Mana Oil | 25123 | 12 mp5, +25 healing | 15 mp5, +30 healing
- 23123 | Blessed Wizard Oil | 28898 | +60 spell damage vs undead, 1 hr | same
- 20750 | Wizard Oil | 25121 | +24 spell damage | damage and healing
- 20747 | Lesser Mana Oil | 25120 | 8 mp5 | 10 mp5, +20 healing

Mana and health in combat (instant effects, no aura to track)
- 13444 | Major Mana Potion | 17531 | 1350-2250 mana, 2 min cooldown | same
- 13443 | Superior Mana Potion | 17530 | 900-1500 mana | same
- 12662 | Demonic Rune | 16666 | 900-1500 mana for 600-1000 life, 2 min cooldown | same
- 20520 | Dark Rune | 27869 | same as Demonic Rune | same
- 8008 | Mana Ruby | 10058 | 1000-1200 mana, 2 min cooldown | same
- 8007 | Mana Citrine | 10057 | 775-925 mana | same
- 5513 Mana Jade (10052), 5514 Mana Agate (5405)
- 11952 | Night Dragon's Breath | 15701 | 394-456 mana and health, 2 min cooldown | same
- 11951 | Whipper Root Tuber | 15700 | 700-900 health, 2 min cooldown | same
- 13446 | Major Healing Potion | 17534 | 1050-1750 health | 1313-2188
- 18253 | Major Rejuvenation Potion | 22729 | 1440-1760 mana and health | same
- 20002 | Greater Dreamless Sleep Potion | 24360 | 2100 health and mana over 12 sec asleep | same
- 3387 | Limited Invulnerability Potion | 3169 | immune to physical for 6 sec | same
- 9421 | Major Healthstone | 11732 | 1200 life | 1440 in Forever
- 19012 | Major Healthstone (Improved rank 1) | 23476 | 1320 | same
- 19013 | Major Healthstone (Improved rank 2) | 23477 | 1440 | same
- 14530 | Heavy Runecloth Bandage | 18610 | 2000 over 8 sec | 2504

Situational
- 13457 | Greater Fire Protection Potion | 17543 | absorbs 1950-3250, 1 hr | lasts 2 min in Forever
- 13458 | Greater Nature Protection Potion | 17546 | as above | 2 min
- 13459 | Greater Shadow Protection Potion | 17548 | as above | 2 min
- 13456 | Greater Frost Protection Potion | 17544 | as above | 2 min
- 13461 | Greater Arcane Protection Potion | 17549 | as above | 2 min
- 13460 | Greater Holy Protection Potion | 17545 | as above | 2 min
- 22682 | Frozen Rune | 29432 | absorbs 1500-2500 fire, 1 hr, 3 min cooldown | same
- 9030 | Restorative Potion | 11359 | removes 1 magic/curse/poison/disease every 5 sec for 30 sec | same
- 13462 | Purification Potion | 17550 | removes one curse, disease, poison | text adds "Bane"
- 9036 | Magic Resistance Potion | 11364 | +50 all resist, 3 min | same
- 5634 | Free Action Potion | 6615 | 30 sec | same
- 20008 | Living Action Potion | 24364 | 5 sec, removes stuns | same
- 2459 | Swiftness Potion | 2379 | +50% speed 15 sec | same
- 13180 | Stratholme Holy Water | 17291 | 438-562 to undead, 1 min cooldown | same

Engineering
- 10646 | Goblin Sapper Charge | 13241 | 450-750 fire AoE, 5 min cooldown | same
- 18641 | Dense Dynamite | 23063 | 340-460 fire, 1 min cooldown | same
- 15993 | Thorium Grenade | 19769 | 300-500 plus 3 sec stun | same
- 16023 | Masterwork Target Dummy | 19805 | 15 sec taunt dummy | same
- 18232 | Field Repair Bot 74A | 22700 | repair bot, 10 min | same

### Inferences

Per-spec kits. The Classic Era column is conventional min-max practice from background knowledge (I could not fetch a class guide this session, so treat it as unsourced). The Forever column is my adaptation from the verified Forever item data plus the fan kits cited above; it needs an in-game check.

- Mage, Frost and Arcane (frost-based).
  - Classic Era: 13512 flask; 13454 Greater Arcane Elixir + 17708 Elixir of Frost Power; 20749 Brilliant Wizard Oil; food 18254 Runn Tum (or 13931 Nightfin); 13444 Major Mana Potion, 12662/20520 rune, 8008 Mana Ruby then 8007 Citrine; optional 8423 Cerebral Cortex Compound, 20007 Mageblood, 13447 Sages.
  - Forever: same flask and oil; 13454 + 17708; food 13931 Nightfin Soup (+22 spell damage) instead of Runn Tum; add 250337 Elixir of the Owl (crit) and 250341 Greater Mageblood if they stack.
- Mage, Fire.
  - Classic Era: as Frost but 21546 Elixir of Greater Firepower instead of Frost Power.
  - Forever: 21546 is now Holy Power and useless to a mage. The only fire elixir I found is 6373 Elixir of Fire Power (+10). Do not list 21546 for Fire in Forever.
- Warlock (Shadow Bolt builds: SM/Ruin, DS/Ruin, MD/Ruin).
  - Classic Era: 13512; 13454 + 9264 Elixir of Shadow Power; 20749; 18254 Runn Tum; 13444; runes and healthstone (19013/19012/9421); stamina options 21151 Rumsey Rum Black Label, 3825 Fortitude for Life Tap comfort. Fire-based Destruction would swap 9264 for 21546.
  - Forever: 13454 + 9264 unchanged; add 250337 Elixir of the Owl (Wowhead's pick); food 13931 Nightfin. Fire warlocks lose 21546.
- Priest, Shadow.
  - Classic Era: 13512; 13454 + 9264; 20749; 20007 Mageblood; food 13931 Nightfin or 18254 Runn Tum; 13444, runes; 18284 Kreeg's optional.
  - Forever: same core; 250341 Greater Mageblood replaces 20007; food 13931 (+22 spell damage).
- Priest, Holy/Discipline healer.
  - Classic Era: 13511 Distilled Wisdom; 20007 Mageblood; 20748 Brilliant Mana Oil; food 13931 Nightfin Soup; 13444, 20520/12662, 11952 Night Dragon's Breath; optional 18284 Kreeg's (Spirit), 13447 Sages, 8423 or 8424 Blasted Lands buff, 20079 Spirit of Zanza.
  - Forever: 13511; 250333 Greater Cleric's Elixir; 250341 Greater Mageblood; 20748; 250338 Elixir of Sages or 250348 Whale for Spirit and crit; food unclear (Nightfin is no longer mp5; guides name "Sage's Tea").
- Druid, Balance.
  - Classic Era: 13512; 13454 (no nature or arcane-school elixir exists); 20749; 20007; 18254 or 13931; 13444, runes.
  - Forever: add 250343 Elixir of Nature Power (+40 nature) for Wrath; 13931 Nightfin; 250337 Owl.
- Druid, Restoration.
  - Classic Era: as Holy Priest (13511, 20007, 20748, 13931, 13444, runes, 18284 Kreeg's).
  - Forever: as Holy Priest Forever kit.
- Shaman, Elemental.
  - Classic Era: 13512; 13454; 20749 (oil goes on the weapon instead of a Rockbiter/Flametongue imbue); 20007; 13931 or 18254; 13444, runes.
  - Forever: add 250343 Elixir of Nature Power (Lightning Bolt and Chain Lightning are nature); 13931 Nightfin.
- Shaman, Restoration.
  - Classic Era: 13511; 20007; 20748; 13931; 13444, runes; 13447 Sages optional. Spirit items (Kreeg's) are low value.
  - Forever: 250333 + 250341 + 20748 (Wowhead's Forever guide names the Cleric's Elixirs and Brilliant Mana Oil).
- Paladin, Holy.
  - Classic Era: 13511; 20007; 20748; 13931 or 21217 Sagefish Delight; 13444, runes; 13447 or 9179 Greater Intellect optional; many use 20749 Brilliant Wizard Oil for the crit instead of mana oil.
  - Forever: 250333 + 250341; 250337 Elixir of the Owl (Int and crit suit Illumination); 20748 or 20749 (Brilliant Wizard Oil now gives healing too).
- For an addon: key the table by item ID, store the aura spell ID per client, and keep display names out of the data (use `GetItemInfo`), because Forever has renamed several items and reused old names on different IDs.
- The December 2026 Forever raids (Barrow Deeps, Hyjal Summit, Onyxia) mean the Natural flasks may compete with Supreme Power and Distilled Wisdom there: Natural Accuracy (hit) and Natural Aggression (crit) work for casters only if "Hit Chance" and "Critical Strike Chance" apply to spells, which the tooltip does not say.

### Gaps
- Well Fed aura IDs. The item tooltip only links the eating spell. For Classic Era I found spells whose text matches each food (22730 "Increased Intellect" +10 Int 10 min; 18194 "Mana Regeneration" 8 mp5 10 min; 25941 "Well Fed" 6 mp5 15 min; 25661 "Increased Stamina" +25 Stamina 15 min; 19710 "Well Fed" +12 Stamina and Spirit; 25694 "Well Fed" 3 mp5), verified to exist on [Wowhead Classic](https://www.wowhead.com/classic/spell=22730), but the item-to-aura link itself is from memory, not shown by the tooltip data. For Forever's reworked foods I have NO aura IDs (only the Use spells 1249513, 1248396, 1249507 and the shared 1243969 "Well Fed XP Boost"). They must be read in game.
- Weapon oil enchant IDs (what `GetWeaponEnchantInfo` returns) were not verifiable. My unverified recollection for Classic Era is 2628 Brilliant Wizard Oil, 2629 Brilliant Mana Oil, 2627 Wizard Oil, 2625 Lesser Mana Oil, 2685 Blessed Wizard Oil. Do not ship these without checking in game.
- Is there a +40 fire elixir anywhere in Forever? I found none in the 250327-250354 range; the listing pages of the Forever database did not render through the fetch tool.
- "Sage's Tea", "Peace Tea", "Lobster Stew" (Forever food named by guides): no item IDs or effects found.
- Whether Forever has the classic raids (Molten Core to Naxxramas) at all, or Dark Runes, Demonic Runes, Blasted Lands buffs, Zanza and Juju as obtainable items. The items exist in the Forever database, which does not prove they drop; one fan page says Juju availability is unconfirmed ([rankedboost.com](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/), search summary).
- I did not find Season of Discovery items in the Forever data I checked, and none are listed here. SoD-only caster consumables that are easy to confuse with these (for example SoD's own spell power and mana elixirs and Sleeping Bag style buffs) should stay out of the table; I did not test whether any SoD item ID exists in Forever.
- The six blocked hosts (www.icy-veins.com, kovarel.com, rankedboost.com, www.theclick.gg, metaforge.app, lfcarry.com) would need to be allowed in the session's network settings to read the guides directly.

## Which are required/core, optional/min-max, or situational by raid or boss?

### Takeaway
Core for every caster or healer is weapon oil, the main elixir, food and mana potions; flasks, Blasted Lands buffs, Zanza and alcohol are min-max; protection potions and cleanse potions are per-boss. In Forever the protection potions' 2 minute duration turns them from a pre-pull buff into an in-combat cooldown.

### Cited Findings
- Forever fan guides agree on the core pairings: casters Flask of Supreme Power with Greater Arcane Elixir; healers Flask of Distilled Wisdom with Greater Cleric's Elixir (search summaries). — [rankedboost.com](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/); [wowforevertalent.com](https://wowforevertalent.com/raids/consumables/)
- The same planner has an "Economy" tier in which the flask is skipped, i.e. it treats the flask as the first thing to drop (search summary). — [wowforevertalent.com](https://wowforevertalent.com/raids/consumables/)
- A fan guide notes boss-by-boss consumable advice for the new Forever raids needs live fight evidence and advises checking availability and cooldowns in the client (search summary). — [theclick.gg](https://www.theclick.gg/?p=129818)
- Greater Protection Potions absorb 1950-3250 of one school and are on the 2 minute potion cooldown; in Forever they last 2 min. — [Forever 13457](https://www.wowhead.com/forever/item=13457)
- Blessed Wizard Oil only affects damage against undead (+60, 1 hour). — [Classic 23123](https://www.wowhead.com/classic/item=23123)

### Inferences
Suggested tiers for the data table (Classic Era convention, background knowledge):
- Core: weapon oil (20749 DPS, 20748 healers); 13454 for DPS; school elixir (9264, 17708, 21546 in Era only); 20007 for healers and mana-hungry DPS; food; 13444; class reagents.
- Optional/min-max: 13512 / 13511 flasks (expected in Naxxramas and for speed runs, usually skipped on farm); 12662/20520 runes; 11952 Night Dragon's Breath; mana gems (mage only); 8423 Cerebral Cortex Compound or 8424 Gizzard Gum; 20079 Spirit of Zanza; 18284 Kreeg's (Spirit healers); 21151 Rumsey Rum Black Label; 13447 Sages; 9088 Gift of Arthas and 13445 armor (mainly tanks; little value for casters); 3825 Fortitude; 14530 bandage; 13446; 3387 Limited Invulnerability (threat or melee cleave emergencies); engineering items (10646 sapper for AoE packs).
- Situational by raid (classic ladder):
  - 13457 Greater Fire Protection: Molten Core (Ragnaros, Baron Geddon, Magmadar area), Onyxia, Blackwing Lair (Vaelastrasz, Firemaw, Nefarian class calls), Naxxramas (Grand Widow Faerlina adds, Gothik none; mostly Sapphiron is frost).
  - 13459 Greater Shadow Protection: Nefarian, Twin Emperors, Loatheb, Four Horsemen, Kel'Thuzad.
  - 13458 Greater Nature Protection: AQ40 (Huhuran, Viscidus), Chromaggus breaths, Heigan/Grobbulus area.
  - 13456 Greater Frost Protection: Sapphiron, Kel'Thuzad, Viscidus.
  - 13461 Greater Arcane Protection: Shazzrah, Twin Emperors (arcane burst), Skeram.
  - 9030 Restorative Potion: Chromaggus, Nefarian class calls, Lucifron/Gehennas curses. 3386: poison fights (Huhuran, ZG). 13462 Purification.
  - 23123 Blessed Wizard Oil: undead-heavy Naxxramas bosses, replacing 20749 only where it wins.
  - 22682 Frozen Rune: a second fire absorb alongside 13457 (different cooldown text, 3 min).
  - 13513 Flask of Chromatic Resistance and Juju Ember/Chill: resistance checks (Sapphiron, Huhuran).
- For Forever's current raids none of the boss mapping above applies; ship the tiers, leave boss tags empty until there is evidence.

### Gaps
- No fetched source for the boss-by-boss mapping; it is background knowledge of Classic Era and should be reviewed by someone who raids.
- No information on which damage schools matter in Barrow Deeps or Hyjal Summit.

## Which share exclusivity groups, and which cooldowns are shared?

### Takeaway
The tooltips themselves confirm three hard rules (one flask, one Zanza, a 1 hour cooldown on Blasted Lands buffs); for Forever, guides report "one elixir per stat" with the three +2% crit elixirs mutually exclusive. Shared cooldown groups for runes, healthstones and Felwood plants could not be verified, so the addon should read cooldowns at runtime instead of hardcoding groups.

### Cited Findings
- Flasks: "You can only have the effect of one flask at a time" on 13510-13513 and on Forever's Natural flasks, so all flasks are one group. — [Classic 13512](https://www.wowhead.com/classic/item=13512); [Forever 274273](https://www.wowhead.com/forever/item=274273)
- Zanza: "You can only have the effect of one Zanza potion at a time" (20079, 20080, 20081). — [Classic 20079](https://www.wowhead.com/classic/item=20079)
- Blasted Lands buffs (8410, 8411, 8412, 8423, 8424): each has a 1 Hour Cooldown and a 60 minute effect. — [Classic 8423](https://www.wowhead.com/classic/item=8423)
- Potions carrying "(2 Min Cooldown)" in their tooltips: mana, healing, rejuvenation, dreamless sleep, all protection potions, Restorative, Purification, Limited Invulnerability, Free/Living Action, Magic Resistance, Swiftness. Demonic Rune, Dark Rune, mana gems, Night Dragon's Breath, Whipper Root Tuber and healthstones also each show a 2 minute cooldown. Frozen Rune shows 3 min; Juju items 1 min; Goblin Sapper Charge 5 min; Dense Dynamite and Thorium Grenade 1 min. — [Classic 13444](https://www.wowhead.com/classic/item=13444); [Classic 12662](https://www.wowhead.com/classic/item=12662)
- Weapon oils are applied "to target weapon" as a temporary enchant, so one oil per weapon, and it competes with sharpening stones, poisons and shaman weapon imbues. — [Classic 20749](https://www.wowhead.com/classic/item=20749)
- Forever stacking, per Wowhead's Affliction guide as summarised by search: elixirs stack when they raise different stats; two elixirs for the same stat do not add up, and Owl, Sages and Whale (all +2% crit) do not stack with each other. — [Wowhead](https://www.wowhead.com/forever/guide/classes/warlock/affliction/enchants-consumables-pve-dps)
- Forever, per Icy Veins as summarised by search: the Owl's Intellect does not stack with Arcane Intellect, and the Spirit from Sages/Whale does not stack with Divine Spirit, though the crit still applies. — [Icy Veins](https://www.icy-veins.com/wow-forever/restoration-druid-healer-pve-consumables-consumables). A second site says only that Arcane Intellect would override the elixir if stronger. — [chaosboost.com](https://www.chaosboost.com/articles/consumables-in-wow-forever)
- Forever: a Shadow Power elixir stacks with Greater Arcane Elixir (search summary). — [patchvaultapp.com](https://patchvaultapp.com/forever/raid-prep/)
- Forever full stack described as one flask, one elixir per stat, one Well Fed food, one weapon oil or stone (search summary). — [rankedboost.com](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/). Another fan guide says "classic elixir stacking is included in WoW Forever 1.60.1" (search summary). — [kovarel.com](https://kovarel.com/wow-forever/guides/consumables)
- Blizzard has not published an official stacking post for Forever according to the search summary of these guides; rules come from player testing. — [rankedboost.com](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)

### Inferences
Classic Era rules from background knowledge (not fetched; consistent with the tooltips above):
- There are no battle/guardian elixir slots at level 60 (that is TBC). Elixirs stack freely unless they are the same buff line: Greater Arcane Elixir (17539) and Arcane Elixir (11390) do not stack with each other; Greater Arcane stacks with Shadow Power, Greater Firepower and Frost Power; Greater Firepower replaces Firepower; Superior Defense replaces Greater Defense; Greater Intellect and Sages overlap partly.
- Flask + elixirs + Blasted Lands buff + Zanza + food + alcohol + weapon oil all stack with each other (one from each group).
- Only one food buff at a time; alcohol (Kreeg's, Rumsey, Gordok Grog) is a separate group from food, and the alcohols overwrite one another.
- Suggested exclusivity groups for the data table: `flask`, `zanza`, `blasted` (one per hour), `food`, `alcohol`, `weaponoil`, `arcane_elixir` (13454 > 9155 > 250342), `fire_elixir`, `mageblood` (250341 > 20007 > lower), `cleric` (250333 > lower), `crit_elixir` (250337, 250338, 250348, plus 13452 Mongoose and 250351 Grizzly if the crit is one line), `protection_<school>`.
- Forever's "one elixir per stat" rule, if accurate, makes 250337 Owl (+25 Int) conflict with 9179 Greater Intellect and the Int half of 13447; the addon should let the game decide by checking auras rather than predicting.

### Gaps
- Shared cooldown categories are NOT verified: whether Demonic/Dark Rune share a cooldown with healthstones, and whether Night Dragon's Breath and Whipper Root Tuber share with runes, healthstones or each other. Tooltips show only each item's own 2 minute cooldown, not its category. My recollection of Classic Era is that the two runes share with each other and the two Felwood plants share with each other, with potions on a separate group, but I could not confirm which of these also include healthstones. Recommend calling `GetItemCooldown(itemID)` per item at runtime, which reflects the real category on whatever client is running.
- Whether Forever has changed any cooldown categories (unknown; no source).
- Whether Forever's Greater Mageblood (250341) and Mageblood Elixir (20007) stack, and Greater Cleric's with Brilliant Mana Oil's healing: untested.

## Class reagents for a pre-raid checklist

### Takeaway
All reagent item IDs exist unchanged in both the Classic Era and Forever databases; which spell consumes which is background knowledge, and whether Forever still requires them was not confirmed.

### Cited Findings
Item IDs verified by name in both databases — [Classic](https://www.wowhead.com/classic/item=17029) and [Forever](https://www.wowhead.com/forever/item=17029), substituting the ID:
- 6265 Soul Shard (Warlock)
- 5565 Infernal Stone; 16583 Demonic Figurine (Warlock)
- 17029 Sacred Candle; 17028 Holy Candle (Priest; 17028 checked in Classic only)
- 17056 Light Feather (Priest, Mage)
- 17020 Arcane Powder; 17032 Rune of Portals; 17031 Rune of Teleportation (Mage)
- 17026 Wild Thornroot; 17038 Ironwood Seed; 17021 Wild Berries; 17037 Hornbeam Seed (Druid; 17037 checked in Classic only)
- 17030 Ankh (Shaman); 17058 Fish Oil; 17057 Shiny Fish Scales (Shaman utility; checked in Classic only)
- 17033 Symbol of Divinity; 21177 Symbol of Kings (Paladin; Symbol of Kings stacks to 100)

### Inferences
Spell mapping at level 60 (background knowledge, Classic Era):
- Warlock: Soul Shards for Healthstone, Soulstone, Ritual of Summoning, Soul Fire, Shadowburn, pet summons; Infernal Stone for Inferno; Demonic Figurine for Ritual of Doom.
- Priest: Sacred Candle for Prayer of Fortitude rank 2, Prayer of Spirit, Prayer of Shadow Protection (Holy Candle for Prayer of Fortitude rank 1); Light Feather for Levitate.
- Mage: Arcane Powder for Arcane Brilliance; Rune of Portals for portals; Rune of Teleportation for teleports; Light Feather for Slow Fall.
- Druid: Wild Thornroot for Gift of the Wild rank 2 (Wild Berries rank 1); Ironwood Seed for Rebirth rank 5 (Hornbeam Seed rank 4).
- Shaman: Ankh for Reincarnation; Fish Oil for Water Breathing; Shiny Fish Scales for Water Walking.
- Paladin: Symbol of Kings for Greater Blessings; Symbol of Divinity for Divine Intervention.
- Checklist quantities are a design choice; a common habit is a full stack of the buff reagent, 5 Ankhs, and 20+ shards.

### Gaps
- Whether Forever still consumes these reagents (the items exist in its database, nothing more). Forever has class changes (a search summary mentions Holy Priest using Prayer of Mending), so reagent rules may differ too.
- No fetched source for the spell-to-reagent mapping.

## Exact item ID and buff spell ID for every item listed; which could not be verified?

### Takeaway
Every item ID and Use-spell ID in this file was read from Wowhead tooltip data for Classic Era and, for nearly all, for Forever as well. Unverified: Well Fed aura links, weapon enchant IDs, and any Forever item I only saw named in guides.

### Cited Findings
- Verified in both databases (item name, Use text, linked spell ID): every row in the master table above, except where a row says "checked in Classic only" or "not rechecked in Forever". — [Classic data](https://www.wowhead.com/classic/item=13454); [Forever data](https://www.wowhead.com/forever/item=13454)
- Verified in Forever only (they do not exist in Classic Era): 250327-250351, 250353, 250354 and 274273-274276, with spell IDs as listed. — [Forever 250341](https://www.wowhead.com/forever/item=250341); [Forever 274274](https://www.wowhead.com/forever/item=274274)
- Aura confirmation: the Use spells of 13512 (17628), 9264 (11474), 21546 Classic (26276), 17708 (21920) and Forever's 1310077 return a buff description on the spell tooltip, so for flasks and elixirs the Use spell is the aura. — [Classic spell 17628](https://www.wowhead.com/classic/spell=17628/supreme-power)
- Odd data point: Forever's Flask of Natural Swiftness (274276) links spell 1293743, whose URL slug reads "flask-of-natural-accuracy" although the tooltip text is the haste flask; a third-party database titles spell 1293743 "Flask of Natural Accuracy" too. — [gamemaps.net](https://www.gamemaps.net/game/wow_forever/spells/1293743-flask-of-natural-accuracy). Match on the spell ID, not the spell name.
- Item 250352 returned nothing from the Forever tooltip endpoint (gap in the range), and 274272 does not exist. — [Forever tooltip data](https://www.wowhead.com/forever/item=250352)

### Inferences
- Items with no trackable aura (instant effects): all mana and healing potions, runes, gems, healthstones, Felwood plants, 3386, 9030, 13462, engineering items. Track these by bag count and cooldown only.
- Weapon oils need `GetWeaponEnchantInfo`, not an aura scan.
- Because Forever spell IDs for new items sit in the 1,25x,xxx to 1,31x,xxx range, an aura table keyed by spell ID can hold Classic Era and Forever IDs side by side without collisions.

### Gaps
- Not verified: Well Fed aura IDs (Classic ones matched by description only; Forever ones unknown); weapon enchant IDs; item IDs for Sage's Tea, Peace Tea, Lobster Stew.
- The Wowhead Forever database is itself new and partly marked preliminary by fan sites for the Hyjal flasks; values may change after the 9 December 2026 raid opening.
- I scanned only item IDs 250180-250480 and 274272-274277 for new Forever consumables. Other new items (potions, foods, oils) may exist outside those ranges.
