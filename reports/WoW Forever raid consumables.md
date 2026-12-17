# Forever rewrites Classic's raid consumable checklist

WoW Forever's raid kit is Classic Era's kit with the middle swapped out, and the guide text read in this re-check settles most of what each spec wants. Every Method per-spec page and RankedBoost's role lists agree on one structural rule: **there are no battle or guardian elixir slots, one flask stacks with any number of elixirs, and same-stat elixirs are believed not to stack**. On top of the surviving Classic flasks and elixirs, casters now eat **Baked Salmon (13935) or Lobster Stew (13933) for +28 spell damage** and drink **Major Spellblasting Potion (250937)** in combat; healers drink **Sage's Tea (249870, +44 healing)** and use **Major Mender's Potion (250949)**; physical specs take Elixir of the Grizzly (250351) or Mongoose (13452), Major Frenzy (250943) or Mighty Rage (13442), and Method recommends a zone-limited **Natural flask** for most damage dealers in Hyjal Summit and the Barrow Deeps (Precision for warriors and paladins, Accuracy for rogues, Aggression for hunters, cats and warlocks, Swiftness for Holy Priest and Restoration Druid). Forever game data (DB2 build 1.60.1.71139) shows that combat potions, Major Frenzy included, share one 2-minute category, and that runes, healthstones and Thistle Tea share a second one. Greater Protection Potions last 2 minutes instead of 1 hour. World buffs carry "No effect while in a raid instance" and fall off on raid entry by Blizzard's own hotfix text, but that line is missing from Spirit of Zandalar, and Fengus' Ferocity still gives +200 attack power. The client is the 12.1-era mainline API with secret values, so aura reads happen between pulls and "unreadable" must never show as "missing". Guides still split on whether two "+2% crit" elixirs both count, whether a Natural flask or Flask of the Titans is better, and whether Ret and Protection Paladins build strength or spell power. They are also unanimous that their lists are pre-raid theory for raids that open on 9 December 2026.

## How far each claim can be trusted

The report combines two research passes: a first pass that read game data and addon code but could reach guides only through search summaries, and a re-check on 3 December 2026 that read the guide pages themselves. Six evidence tags run through the tables. **[B]** means Blizzard text read at source: the raid overview news post, Kaivax's hotfix thread and the beta development notes. **[F]** means Forever game data: Wowhead's tooltip endpoint with `dataEnv=16`, Blizzard's UI source on the `forever` branch of wow-ui-source (build 1.60.1.71139), wago.tools DB2 tables for build 1.60.1.71139, or addon tables generated from Forever client exports (Buffomat, BuffTap, ZacConsumableBars). **[G]** means guide body text read in full: all 26 Method.gg Forever "Enchants & Consumables" pages that exist (Discipline Priest is a 404), Method's consumables list, alchemy list and mage scroll guide, and RankedBoost's consumables and buffs pages. **[S]** means only a search-engine summary was seen, because the body was unreadable: Wowhead's Forever guide bodies (CloudFront 403), Icy Veins, Conquest Capped, warcraft.wiki.gg (bot-blocked) and several fan sites. **[E]** means verified against Classic Era data only. **[I]** means inference.

Three limits remain. Method's pages carry their own hedges ("Due to obfuscation and datamining, we don't know every consumable in the game yet", "Work in Progress") and its Retribution page dates from 9 November, so per-spec lists are informed defaults, not results ([Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables)) [G]. RankedBoost's role lists were "Checked Nov 10, 2026" and use "only consumables you can get today" ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)) [G]. And an ID resolving in Wowhead's Forever database proves the record exists, not that it drops or can be crafted: Jujus, Blasted Lands buffs and Dirge's chops all still resolve ([Wowhead Forever tooltip](https://nether.wowhead.com/tooltip/item/13510?dataEnv=16&locale=0)) [F].

## Three raids, no world buffs, and Classic stacking without slots

World of Warcraft: Forever is Blizzard's official "Classic+" game, launched on 4 November 2026 as patch 1.60.x; the live build is 1.60.1.71139 and addons declare interface 16001 ([wago.tools builds](https://wago.tools/builds), [wowforeverguides addon developer guide](https://wowforeverguides.com/addons/developers)) [F]. Blizzard's raid overview confirms the first raids: "On December 9, level 60 players can put their preparation, teamwork, and mastery of their classes to the test in three raids: Barrow Deeps, Hyjal Summit, and Onyxia's Lair." **Barrow Deeps** is a 10-player raid with eight bosses inside Mount Hyjal, with entrances "connected through Mount Hyjal, Winterspring, and Blackmaw Hold"; **Hyjal Summit** is a 20-player raid with 13 bosses that "begins with a battle against an ancient guardian" and then branches; **Onyxia's Lair** is a 40-player raid in Dustwallow Marsh that requires each raider "to carry the Drakefire Amulet to enter" ([Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)) [B]. Molten Core, Blackwing Lair and both Ahn'Qiraj raids are "Not dated yet" ([RankedBoost raids](https://rankedboost.com/world-of-warcraft/forever/raids/)) [G]. A tracker needs three raid profiles with three raid sizes and no Classic phase ladder.

Forever keeps nine classes with three trees each, with about 116 new talents and 56 new abilities; Protection Paladin is a full raid tank beside Protection Warrior and bear Druid, Enhancement Shaman is not a raid tank, and Paladins and Shamans exist on both factions ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/whats-new/talents/), [wowstats](https://wowstats.io/guides/wow-forever-tank-guide-every-tank-explained), [wowforeverclasses](https://wowforeverclasses.com/classes)) [S]. Method publishes separate Feral DPS and Feral Tank pages and splits Retribution into a "Spell Power Holy Shock" and a "Deep Retribution" build ([Method Retribution](https://www.method.gg/wow-forever/class-guides/retribution-paladin/enchants-and-consumables)) [G]. The safe design offers all 27 trees, never keys class availability on faction, and lets the user pick the role and build for hybrid trees.

Several class buffs became raid-wide, which shapes what elixirs are worth. Blizzard's development notes say "Trueshot Aura is now Raid wide", "Battle Shout is now Raid wide", Grace of Air, Strength of Earth, Windfury and Flametongue Totems are raid-wide, Moonkin Aura and Leader of the Pack too, and "Tranquil Air Totem, Windfury Totem, and Grace of Air Totem no longer stack together even if used by different Shamans in the same group" ([Beta Development Notes](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)) [B].

### World buffs fall off on raid entry, with one gap in the data

Blizzard's 23 November hotfix reads: "Fixed an issue where World Buffs would fall off when changing areas. They will still fall off when entering raid instances." ([Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)) [B]. Forever's game data also adds "No effect while in a raid instance." to **14 Classic spells**: Rallying Cry of the Dragonslayer 22888, Warchief's Blessing 16609, Songflower Serenade 15366, Mol'dar's Moxie 22818, Fengus' Ferocity 22817, Slip'kik's Savvy 22820, and the eight Sayge fortunes 23735-23738 and 23766-23769 ([Forever 22888](https://nether.wowhead.com/tooltip/spell/22888?dataEnv=16&locale=0), [Forever 23768](https://nether.wowhead.com/tooltip/spell/23768?dataEnv=16&locale=0)) [F]. Forever versions of these buffs differ from Era: Rallying Cry now gives 10% crit, 140 attack power and up to 80 spell damage and healing; Warchief's Blessing gives 300 health, 15% haste and 10 mana per 5 seconds ([Forever 16609](https://nether.wowhead.com/tooltip/spell/16609?dataEnv=16&locale=0)) [F].

Three points correct the earlier version of this report. **Spirit of Zandalar (24425) has no raid line** in Forever data ("Increases movement speed by 10% and all stats by 15% for 2 hours"), and neither do the second copies 355363, 355365 and 355366 ([Forever 24425](https://nether.wowhead.com/tooltip/spell/24425?dataEnv=16&locale=0)) [F]; whether the hotfix's "fall off when entering raid instances" still strips it is untested. **Fengus' Ferocity still gives +200 attack power**, now plus "spell damage and healing increased by up to 115" ([Forever 22817](https://nether.wowhead.com/tooltip/spell/22817?dataEnv=16&locale=0)) [F]; the hotfix fixed it "granting twice as much Spell Power as intended", and Darkmoon Faire buffs "granting twice as much power as intended" [B]. And the claim that "16 buffs" were flagged has no Blizzard source: game data shows 14, plus **Might of Stormwind**, whose existence Blizzard confirms ("Might of Stormwind and Warchief's Blessing should now always correctly cancel on death", 17 November) but whose spell ID was not found [B]. RankedBoost describes Might of Stormwind as an Alliance twin of Warchief's Blessing and says Blizzard has not said how Alliance players earn it ([RankedBoost world buffs](https://rankedboost.com/world-of-warcraft/forever/buffs/world-buffs/)) [G]. Battleground and dungeon behaviour is unconfirmed; the tooltips say only "raid instance".

For a raid module the answer stays simple: leave world buffs out, and if a dungeon or open-world checklist is ever wanted, use the IDs above plus Chronoboon Displacer 184937 with stored-buff aura 349981 ([item 184937](https://nether.wowhead.com/classic/tooltip/item/184937)) [E]. Skyborne racials follow the same pattern: "Charged persists through death, and is removed upon entering a raid" [B].

### Stacking: one flask, many elixirs, one per stat

Tooltips prove three rules. Every flask, Natural flasks included, says "You can only have the effect of one flask at a time" and persists through death ([Forever 13510](https://nether.wowhead.com/tooltip/item/13510?dataEnv=16&locale=0)) [F]. Distilled Firewater (246948) and Winterfall Firewater (12820) apply the same aura, 17038 ([Forever 246948](https://nether.wowhead.com/tooltip/item/246948?dataEnv=16&locale=0)) [F]. Zanza potions allow one at a time ([spell 24382](https://nether.wowhead.com/classic/tooltip/spell/24382)) [E].

The earlier report misquoted Method. Its consumables list does **not** say "1 Battle + 1 Guardian, no elixir with a flask"; it says the opposite: "Previously in WoW You could only have 1 Battle Elixir and 1 Guardian Elixir active at the same time, but you couldn't have an Elixir and a Flask active at the same time. in WoW Forever this seems to have changed with Flasks now stacking alongside Elixirs. Elixirs do not persist through death" ([Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)) [G]. RankedBoost marks "Several, with no Battle or Guardian slots" and flask with "Elixirs, food and a weapon oil or stone" as confirmed, and the old Classic rule "one per stat" as "Not confirmed for WoW Forever" ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)) [G]. Method's mage pages say "Elixirs stack, so you can use all of them that are listed!" ([Method Fire](https://www.method.gg/wow-forever/class-guides/fire-mage/enchants-and-consumables)) [G]. Players on Blizzard's forum agree: "The guardian/battle elixir thing doesn't exist in wow forever... Some don't stack, like agility and mongoose elixirs. Flasks are still limited to one active only" ([forum](https://us.forums.blizzard.com/en/wow/t/how-many-alchemy-buffs-are-allowed/2395152)) [G, players]. No Blue post on stacking exists, and DB2 holds no stacking-group data: the Grizzly, Mongoose and Phalanx auras have no `SpellCategories` row ([wago.tools SpellCategories](https://wago.tools/db2/SpellCategories?build=1.60.1.71139)) [F].

Two questions remain disputed. **Shared "+2% crit"**: RankedBoost says "two crit elixirs may not both count", so drink Mongoose instead of Grizzly; Method's Protection Paladin page says the stats stack but the crit counts once ("you'll stay only at +2% Crit from them, versus 8"); Method's Feral DPS page lists Grizzly and Mongoose as separate best-in-slot rows; Method's Resto Shaman page lists Owl and Sages together ([Method Prot Paladin](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables), [Method Feral DPS](https://www.method.gg/wow-forever/class-guides/feral-dps-druid/enchants-and-consumables)) [G]. Since the primary stats still add, a tracker should not mark Grizzly plus Mongoose as wrong. **Class buffs**: players report "Elixir of Greater Intellect does not stack with Arcane Intellect" and "Totems still stack with elixirs and class buffs" ([forum](https://us.forums.blizzard.com/en/wow/t/alchemy-elixir-vs-class-buffs/2418191)) [G, players]; the Icy Veins claim that the Owl's Intellect loses to Arcane Intellect stays a search summary [S].

RankedBoost's same-stat families, all marked unconfirmed, give a tracker its "flag, don't block" pairs: Grizzly with Greater Strength, Brute Force, Juju Power and Ferocity; Mongoose with Greater Agility, Cunning and Ferocity; Phalanx with Greater Defense; Sages with Whale and Greater Spirit; Owl with Elixir of the Sages and Greater Intellect; Greater Mageblood with Mageblood Elixir; Juju Might with the firewaters [G]. RankedBoost gives no note for Elixir of Greater Fortitude, but advises it "only when you have no Phalanx", since both give +400 health. ZacConsumableBars' Forever clash groups are narrower still: flasks; Blasted Lands (8410, 8412); attack power (246948, 12460, 12820); strength (12451 over 9206); all food; sharpening stones; runes ([CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)) [F as addon data]. A second Well Fed food replaces the first (RankedBoost) [G], so a "Food" and a "Drink" in one list, as on Method's Holy Paladin page, probably count once. Method's Prot Paladin page adds a Classic order rule: "Always consume Dragonbreath Chili after any other food buff; doing it the other way will remove the Dragonbreath Chili food buff" [G].

Weapon enchants interact with totems differently than in Classic. Method's warrior pages say Dense stones "now stack with Windfury Totem, so we can use them regardless of faction", and its paladin pages say "weapon imbuements also stack with Windfury Totem" ([Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables)) [G]. Method's rogue pages say Elemental Sharpening Stone "can and should also be applied to your weapons in addition to Poisons" ([Method Combat](https://www.method.gg/wow-forever/class-guides/combat-rogue/enchants-and-consumables)) [G]. Both point to more than one temporary effect per weapon, which fits the client returning a list of enchant entries per slot.

### Two cooldown groups, confirmed in DB2

Forever's DB2 settles the cooldown question that the earlier report left open. **Spell category 4, "Item - Combat Consumable (Potion)", 120,000 ms**, holds Major Frenzy (1251940), Superior Frenzy (1251938), Beast Slaying (1252559), Mighty Rage (17528), Greater Stoneshield (17540), Major Healing (17534), Free Action (6615), Limited Invulnerability (3169) and Greater Fire Protection (17543). **Category 1153, "Item - Combat Consumable (Non-Aggressive)", 120,000 ms**, holds Dark Rune (27869), Demonic Rune (16666), Major Healthstone (23477), Whipper Root Tuber (15700) and **Thistle Tea (9512)**, which also keeps its own 5-minute cooldown. Category 103 "Item - Epic" gives R.O.I.D.S. (10667) and Ground Scorpok Assay (10669) one shared 1-hour cooldown, Goblin Sapper Charge is category 24 "Aggressive" at 60 seconds, and Jujus and firewater have only their own 60-second cooldowns ([wago.tools SpellCategories 1251940](https://wago.tools/db2/SpellCategories/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:1251940), [ItemEffect 17528](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:17528), [ItemEffect 9512](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:9512), [SpellCategory 1153](https://wago.tools/db2/SpellCategory/csv?build=1.60.1.71139&filter%5BID%5D=exact:1153)) [F]. Guides agree: RankedBoost says combat potions including Frenzy, Spellblasting and Mender's "share one 2-minute cooldown" and that "Major Healthstone, Demonic Rune, Dark Rune and the Battle Standards share their own 2-minute cooldown"; Method says "Runes are on a separate cooldown timer from potions" ([Method Holy Priest](https://www.method.gg/wow-forever/class-guides/holy-priest/enchants-and-consumables)) [G]. Blizzard itself names the "Combat Potion cooldown" and notes "Scrolls now incur a global cooldown when used" ([Beta Development Notes](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)) [B]. One practical consequence no guide mentions: a Feral cat's Thistle Tea locks its runes, and the reverse [I].

| Group key | DB2 category | Members | Shared cooldown |
|---|---|---|---|
| `potion` | 4 | Frenzy, Mighty Rage, Stoneshield, Free/Living Action, LIP, healing, mana, protection, Beast Slaying, Spellblasting, Mender's | 2 min |
| `rune_hs` | 1153 | Dark/Demonic Rune, Major Healthstone, Whipper Root Tuber, Thistle Tea | 2 min |
| `blasted` | 103 | R.O.I.D.S., Ground Scorpok Assay (and likely the other Blasted Lands buffs) | 1 hour |
| `explosive` | 24 | Goblin Sapper Charge and other engineering explosives | 60 sec |

Mana, Spellblasting and Mender's potions were placed in `potion` from RankedBoost's text and their "(2 Min Cooldown)" tooltips, not from a DB2 row [G/F]. Buff and debuff caps remain undocumented; the Classic values (32 and 16) are a guess [I].

## What changed from Classic Era, item by item

Forever extends the Classic Era item table rather than replacing it: about 7,051 item IDs are new and 13 are removed ([wowforeverguides](https://wowforeverguides.com/gear/new-items)) [S]. Several kept IDs changed name or effect. Forever's "Elixir of Greater Defense" is item 13445 (Era's Superior Defense), Era's item of that name, 8951, is now "Elixir of Defense", and Forever's "Elixir of Fortitude" is the new item 250334, not 3825 ([Forever 13445](https://www.wowhead.com/forever/item=13445), [Forever 250334](https://www.wowhead.com/forever/item=250334)) [F]. Blizzard renamed "Recipe: Elixir of Greater Firepower" to "Recipe: Elixir of Holy Power" on 17 November, "and the elixir's aura is now called 'Holy Power'" [B]. Method's own alchemy list labels the +25 Spirit, +2% crit elixir "Elixir Of The Sages", the name of the old 13447, and its Feral page links a "Greater Firepower" recipe that is now Holy Power ([Method alchemy](https://www.method.gg/wow-forever/all-alchemy-recipes-and-best-alchemy-consumables-in-wow-forever)) [G]. Data must be keyed by item ID, with names fetched from the client.

Blizzard's hotfixes after launch also touch consumables. On 1 December, "Health granted by bandages, food, and healing potions ... increased by 25%" and "Mana gained from drinks increased by 25%", and Stamina now gives 15 health per point above 20 ([Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)) [B]. The Forever tooltip values recorded below for Major Healing Potion (1313-2188 against Era's 1050-1750) and Heavy Runecloth Bandage (2504 against 2000) are almost exactly 1.25 times Era, so they probably already include that hotfix [I]. On 25 November, "All Rogue Poisons and Blinding Powder are temporarily bind-on-pickup, while we work to fix a bug" [B]. On 23 November, the clam foods were fixed and filed under "Stamina Food" and Murloc Fin Soup moved up a tier [B].

### Flasks

All flasks last 2 hours, persist through death and share one group; flasks and elixirs stack to 20 instead of 5 ([Forever 13446](https://www.wowhead.com/forever/item=13446)) [F].

| Item ID | Flask | Aura spell ID | Effect | Status |
|---|---|---|---|---|
| 13510 | Flask of the Titans | 17626 | +1200 max health | [F] unchanged |
| 13512 | Flask of Supreme Power | 17628 | +150 spell damage | [F] unchanged |
| 13511 | Flask of Distilled Wisdom | 17627 | +2000 max mana | [F] unchanged |
| 13513 | Flask of Chromatic Resistance | 17629 | +25 all resistances | [F] unchanged |
| 274273 | Flask of Natural Accuracy | 1293740 | +30 Stamina; +2% hit in Mount Hyjal, Hyjal Summit, Barrow Deeps | [F] new |
| 274274 | Flask of Natural Aggression | 1293741 | +30 Stamina; +2% crit in those zones | [F] new |
| 274275 | Flask of Natural Precision | 1293742 | +30 Stamina; 2% less chance to be dodged or parried there | [F] new |
| 274276 | Flask of Natural Swiftness | 1293743 | +30 Stamina; +2% haste there | [F] new |

Sources: [Wowhead Forever 274275](https://nether.wowhead.com/tooltip/item/274275?dataEnv=16&locale=0), cross-checked against [Buffomat's Forever table](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua). The size of the Natural bonus is contested: Method's list says "60 Stamina and 5% Hit Chance / 5% reduced chance to be dodged or parried / 4% Critical Strike Chance / 5% Haste", and Method's paladin pages call Precision "+5% Expertise", while Wowhead's Forever tooltips and RankedBoost say +30 Stamina and 2% ([Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever), [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)) [G against F]. The game-data figure is the safer default. RankedBoost states the selection rule cleanly: the Stamina "works everywhere, but the 2% bonus only counts in Mount Hyjal, Hyjal Summit and the Barrow Deeps. Anywhere else, Flask of the Titans or Flask of Supreme Power is the stronger flask"; it lists level 55 and availability "Not confirmed" [G]. Spell 1293743 is titled "Flask of Natural Accuracy" in some databases although its text is the haste flask, so match on spell ID ([gamemaps.net](https://www.gamemaps.net/game/wow_forever/spells/1293743-flask-of-natural-accuracy)) [F]. Recipes reportedly need Alchemy 300 and a Death Lotus, and the flasks are reported bind on pickup ([wowf.io](https://wowf.io/en/recipes/alchemy/1293561)) [S].

### Elixirs

New Forever elixirs last 30 minutes with a 3-second cooldown. Every row was read from Wowhead's Forever tooltips ([example 250351](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0)), and item-to-aura pairs match Buffomat's Forever table.

| Item ID | Elixir | Aura spell ID | Effect | Status |
|---|---|---|---|---|
| 250351 | Elixir of the Grizzly | 1250986 | +25 Strength, +2% crit | [F] new |
| 250350 | Elixir of Ferocity | 1250985 | +18 Strength, +18 Agility | [F] new |
| 250349 | Elixir of Strength | 1250984 | lower-rank strength | [F] new |
| 250328 | Elixir of Cunning | 1250918 | +25 Agility, +25 Intellect | [F] new |
| 250329 | Elixir of the Phalanx | 1250920 | +400 max health, +500 armor | [F] new |
| 250335 | Elixir of Greater Fortitude | 1250931 | +400 max health | [F] new |
| 250334 | Elixir of Fortitude | 1250928 | +200 max health | [F] new |
| 250333 | Greater Cleric's Elixir | 1250926 | +40 healing | [F] new |
| 250332 / 250331 / 250330 | Cleric's / Lesser / Minor Cleric's Elixir | 1250925 / 1250924 / 1250922 | +30 / +20 / +10 healing | [F] new |
| 250341 | Greater Mageblood Elixir | 1250948 | 20 mana per 5 sec | [F] new |
| 250340 / 250339 | Lesser / Minor Mageblood Elixir | 1250944 / 1250942 | 6 / 3 mana per 5 sec | [F] new |
| 250337 | Elixir of the Owl | 1250940 | +25 Intellect, +2% crit | [F] new |
| 250338 | Elixir of Sages | 1250941 | +25 Spirit, +2% crit | [F] new |
| 250348 | Elixir of the Whale | 1250981 | +25 Spirit, +2% crit | [F] new |
| 250343 | Elixir of Nature Power | 1250972 | +40 nature spell damage | [F] new |
| 250342 | Lesser Arcane Elixir | 1250971 | +15 spell damage | [F] new |
| 250347 | Elixir of Greater Spirit | 1250979 | +18 Spirit | [F] new |
| 250336 | Elixir of Wicked Regeneration | 1250932 | 9 health and 10 mana per 5 sec | [F] new |
| 247755 | Elixir of Minor Force | not read | +1 physical damage, 30 min | [F] new |
| 13452 | Elixir of the Mongoose | 17538 | +25 Agility, +2% crit, **30 min** (Era 1 hour) | [F] re-tuned |
| 9206 | Elixir of Greater Strength (Era: Giants) | 11405 | +25 Strength, 1 hour | [F] renamed |
| 13453 | Elixir of Brute Force | 17537 | +18 Strength and Stamina, 1 hour | [F] unchanged |
| 13445 | Elixir of Greater Defense (Era: Superior Defense) | 11348 | +450 armor, 1 hour | [F] renamed |
| 8951 | Elixir of Defense (Era: Greater Defense) | 11349 | +250 armor | [F] renamed |
| 3825 | Elixir of Lesser Fortitude (Era: Fortitude) | 3593 | +120 max health | [F] renamed |
| 20007 | Mageblood Elixir (Era: Mageblood Potion) | 24363 | 12 mana per 5 sec, 1 hour | [F] renamed |
| 20004 | Major Troll's Blood Elixir | 24361 | 20 health per 5 sec, 1 hour | [F] renamed |
| 13454 | Greater Arcane Elixir | 17539 | +35 spell damage, 1 hour | [F] unchanged |
| 9264 | Elixir of Shadow Power | 11474 | +40 shadow damage, 30 min | [F] unchanged |
| 17708 | Elixir of Frost Power | 21920 | +15 frost damage, 30 min | [F] unchanged |
| 6373 | Elixir of Fire Power (Era: Firepower) | 7844 | +10 fire damage | [F] renamed |
| 21546 | **Elixir of Holy Power** (Era: Greater Firepower) | 1310077 (Era 26276) | +40 holy damage, 30 min | [F] replaced |
| 13447 | Elixir of the Sages | 17535 | +18 Intellect and Spirit, 1 hour | [F] unchanged |
| 9088 | Gift of Arthas | 11371 | +10 shadow resistance, disease proc | [F] unchanged |

**There is no +40 fire elixir in Forever.** Method's alchemy list has Elixir of Fire Power and Elixir of Holy Power and nothing between, and RankedBoost's swap for Fire casters is "Elixir of Fire Power" ([Method alchemy](https://www.method.gg/wow-forever/all-alchemy-recipes-and-best-alchemy-consumables-in-wow-forever)) [G]. A Fire Mage's fire-only power is +10 from 6373 plus +20 from the Scroll of Imbue Greater Flame. Holy Power 21546 is damage only; Method lists it for both paladin damage builds, and no healer guide uses it [G].

Old strength and attack power buffs keep their records: Juju Power 12451 (aura 16323, +30 Strength), Juju Might 12460 (16329, +40 attack power, 10 min), Winterfall Firewater 12820 (17038), R.O.I.D.S. 8410 (10667), Ground Scorpok Assay 8412 (10669), Lung Juice Cocktail 8411 (10668, +25 Stamina), Cerebral Cortex Compound 8423 (10692) and Gizzard Gum 8424 (10693) ([Wowhead Forever](https://nether.wowhead.com/tooltip/item/12451?dataEnv=16&locale=0)) [F as records]. RankedBoost says "Jujus, Winterfall Firewater and Blasted Lands buffs such as R.O.I.D.S. still exist in WoW Forever with their original values. How to get them is not confirmed, so do not plan around them", while Method still lists Jujus for Feral and both paladins without comment [G]. **Distilled Firewater 246948**, a new alchemy craft, gives Winterfall's buff without that doubt. Winterfall and Distilled Firewater give melee attack power only, so hunters gain nothing from them [F].

### Food

Forever reworked food: each crafted food gives 15 minutes of Well Fed with one stat plus 5% experience from kills, through new eating spells ([Forever Nightfin Soup](https://www.wowhead.com/forever/item=13931/nightfin-soup)) [F]. Wowhead links only the eating spell, so Well Fed aura IDs come from Buffomat's Forever table alone and are paired with foods by stat; ZacConsumableBars avoids the problem by matching the aura name "Well Fed".

| Well Fed stat | Aura spell ID (Buffomat) | Foods (item ID; eating spell) | Status |
|---|---|---|---|
| +40 Attack Power | 1249519 | Mightfish Steak 13934, Poached Sunscale Salmon 13932 (1249515); Cooked Glossy Mightfish 13927 gives +30 (1249512) | foods [F]; aura one source |
| +1% crit | 1249523 | Grilled Squid 13928 (1249522), Hot Smoked Bass 13929 | foods [F]; aura one source |
| +20 Strength | 1248422 | Steaming Stag Steak 250071, Smoked Desert Dumplings 20452 (1248401); Savory Stag Sliders 250065 gives +15 | foods [F]; aura one source |
| +20 Agility | 1248420, 1225779 | Swiftstrike Steak 250072 (1248399); Tender Wolf Steak 18045 gives +15 (1248395) | foods [F]; aura one source |
| +20 Stamina | 1248406 | Savory Turtle Stew 250068 (1248398); Monster Omelet 12218 and Spider Sausage 17222 give +15 | foods [F]; aura one source |
| **+28 Spell Damage** | not read | **Baked Salmon 13935, Lobster Stew 13933** (both 1249516; 2585 health over 30 sec) | [F] new in this report |
| +22 Spell Damage | 1249520 | Nightfin Soup 13931 (1249513); Sagefish Delight 21217 gives +7 (1249507) | foods [F]; aura one source |
| +15 Intellect | 1248421 | Runn Tum Tuber Surprise 18254 (1248396) | food [F]; aura one source |
| **+44 Healing** | 1249927 (pairing inferred) | **Sage's Tea 249870** (1249925; 3525 mana over 30 sec); Sunny Tea 249869 gives +33 | [F] |
| +25 spell damage, +55 healing, +10 Stamina | not read | Sunrise Omelette 238639 (1225772, 1225780); item level 65, no XP clause | [F] |
| feast: +20 AP, +23 spell damage, +44 healing, rest unread | not read | Specklefin Feast 238641, Grand Lobster Banquet 238642 (1225906 / 1225907); 3-min feast for 40 players | [F], text truncated |
| proc | not read | Dragonbreath Chili 12217: occasionally belch flame at melee targets for 10 min | [F] |
| Spirit / Armor | 1249926 / 1319310 | not mapped to foods | aura one source |
| +25 Stamina (Era style) | 25661 | Dirge's Kickin' Chimaerok Chops 21023 (25660) | [F] record unchanged |

Sources: [Forever 13935](https://nether.wowhead.com/tooltip/item/13935?dataEnv=16&locale=0), [Forever 249870](https://nether.wowhead.com/tooltip/item/249870?dataEnv=16&locale=0), [Forever 238639](https://nether.wowhead.com/tooltip/item/238639?dataEnv=16&locale=0), [Buffomat AllConsumesForever.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua). **Baked Salmon and Lobster Stew are the caster food**: they beat Nightfin Soup's +22, share one eating spell and so count as one buff, and Method (Mage, Warlock, Shadow Priest, Balance, Retribution and Protection Paladin pages) and RankedBoost pick them [G]. **Peace Tea is not a raid item**: it is item 249865, item level 5, "+2 Healing Power", the bottom of a tea line (Royal 249866, Root 249867, Triage 249868, Sunny 249869, Sage's 249870), so the earlier "Sage's Tea or Peace Tea" advice was levelling advice ([Forever 249865](https://nether.wowhead.com/tooltip/item/249865?dataEnv=16&locale=0)) [F]. The tea is a mana drink that also grants Well Fed, so for healers it fills both the drink and the food slot [I]. Where players get the item-level-65 foods (238639-238642) in December is unknown.

### Weapon oils, stones, poisons, imbues and scrolls

Temporary weapon enchants leave no player aura; they are read from the weapon slot by enchant ID. The IDs below appear in two independent addon tables, one of them (BuffTap) generated from Forever 1.60.1 DB2 exports ([BuffTap CoatingData.lua](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/CoatingData.lua), [Buffomat AllConsumesEnchantments.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesEnchantments.lua)).

| Item ID | Consumable | Use spell | Enchant ID | Forever effect / note | Status |
|---|---|---|---|---|---|
| 20749 | Brilliant Wizard Oil | 25122 | 2628 | +36 spell damage and healing, +1% spell crit | [F] |
| 20750 | Wizard Oil | 25121 | 2627 | +24 damage and healing | [F] |
| 20746 / 20744 | Lesser / Minor Wizard Oil | 25119 / 25117 | 2626 / 2623 | | [F] |
| 20748 | Brilliant Mana Oil | 25123 | 2629 | 15 mana per 5 sec, +30 healing (Era 12 and +25) | [F] |
| 20747 | Lesser Mana Oil | 25120 | 2625 | 10 mana per 5 sec, +20 healing (Era 8) | [F] |
| 20745 | Minor Mana Oil | 25118 | 2624 | | [F] |
| 18262 | Elemental Sharpening Stone | 22756 | 2506 | +2% melee crit; Forever also has item 287980 | [F] |
| 12404 | Dense Sharpening Stone | 16138 | 1643 | +8 damage; lower ranks 7964/483, 2871/14, 2863/13, 2862/40 | [F] |
| 12643 | Dense Weightstone | 16622 | 1703 | +8 damage; lower ranks 7965/484, 3241/21, 3240/20, 3239/19 | [F] |
| 3829 / 3824 | Frost Oil / Shadow Oil | 3595 / 3594 | 26 / 25 | proc oils (10% Frostbolt, 15% Shadow Bolt III) | [F] |
| 23123 | Blessed Wizard Oil | 28898 | 2685 | +60 vs undead, 1 hour | [E] absent from Forever DB2 table |
| 23122 | Consecrated Sharpening Stone | 28891 | 2684 | +100 attack power vs undead, 1 hour | [E] absent from Forever DB2 table |

The earlier conflict over Brilliant oils is resolved in their favour: Method picks Brilliant Wizard Oil 20749 for every mage, Shadow Priest, Balance, Elemental, Retribution, Restoration Druid and Holy Paladin, and Brilliant Mana Oil 20748 for Holy Priest and Restoration Shaman; RankedBoost does the same for its caster and healer kits [G]. Method's Restoration Druid page contradicts the Wowhead summary that preferred Lesser Mana Oil [S]. RankedBoost still marks Elemental Sharpening Stone "Available", and Method gives its source as "Blacksmith" [G].

Rogue poisons are tracked as item ladders and enchant-ID sets: Instant Poison items 8928, 8927, 8926, 6950, 6949, 6947 with enchants {325, 323, 324, 625, 623, 624}; Deadly 20844, 8985, 8984, 2893, 2892 with {7, 8, 627, 626, 2630}; Wound 10922, 10921, 10920, 10918 with {704, 705, 706, 703}; Crippling 3776, 3775 with {603, 22}; Mind-numbing 9186, 6951, 5237 with {35, 23, 643} ([BuffTap WeaponCoatings.lua](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/WeaponCoatings.lua)) [F as sets]. Matching by family is required, because Method's rogue pages link the rank I items 2892 and 6947 as generic "Deadly Poison & Instant Poison" [G]. Forever poisons hit softer and last longer: Instant Poison VI deals 76-100 with 250 charges (Era 112-148, 115 charges) ([Wowhead Forever 8928](https://nether.wowhead.com/tooltip/item/8928?dataEnv=16&locale=0)) [F]. Shaman imbue enchant sets are Windfury {283, 284, 525, 1669}, Flametongue {4, 5, 3, 1665, 1666, 523}, Frostbrand {12, 2, 524, 1668, 1667} and Rockbiter {6, 29, 1, 503, 683, 1663, 1664}, with Buffomat adding 504, 241 and 3040; Windfury Totem shows as {563, 564, 1783} in an Era list ([TemporaryWeaponEnchant](https://raw.githubusercontent.com/XiconQoo/TemporaryWeaponEnchant/HEAD/spellList.lua)) [E]. Warlock Firestones are enchants {1825, 1824, 1823, 1803} and Spellstones {8061, 8060, 8059} [F].

Mages have a Forever-only category, the **Scroll of Imbue**, a 1-hour weapon enchant. The raid scrolls read "Imbue a staff with magic for 1 hour", are Mage-only, require level 46 and stack to 5 ([Forever 277502](https://nether.wowhead.com/tooltip/item/277502?dataEnv=16&locale=0), [Method scrolls](https://www.method.gg/wow-forever/mage-comprehension-and-study-guide-in-wow-forever-how-scrolls-work-and-all-scroll-effects)) [F/G]. Method recommends **Greater Flame for Fire, Greater Frost for Frost and Precision for Arcane**, which corrects the earlier report's Greater Frost for Arcane [G]. Use spells and enchant IDs come from Buffomat and BuffTap [F].

| Scroll of Imbue | Item ID | Use spell | Enchant ID | Effect |
|---|---|---|---|---|
| Greater Flame | 277500 | 1302311 | 8716 | up to +20 fire, staff |
| Greater Frost | 277501 | 1302312 | 8717 | up to +20 frost, staff |
| Precision | 277502 | 1302310 | 8718 | +1% crit, staff |
| Flame | 277497 | 1302304 | 8713 | |
| Frost | 277485 | 1302283 | 8709 | |
| Accuracy | 277494 | 1302306 | 8711 | |
| Quickening | 277495 | 1302307 | 8712 | |
| Manablade | 277498 | 1302308 | 8715 | |
| Balefrost / Baleflame | 277496 / 277487 | 1302305 / 1302219 | 8714 / 8706 | |
| Iceknife / Chillknife | 277488 / 275067 | 1302284 / 1296225 | 8710 / 8698 | |
| Striking / Spark | 277486 / 277489 | 1302217 / 1302227 | 8708 / 8707 | |
| Lesser Flame | 274947, 277503 | 1295720 | 8700 | |

Every Method mage page lists both a Scroll of Imbue and Brilliant Wizard Oil without saying whether they coexist; a search summary of Conquest Capped reports they stack on a staff and that one-hand users take the oil alone ([Conquest Capped](https://conquestcapped.com/guides/wow-forever/wow-forever-arcane-mage-enchants/)) [S]. The client's per-slot list of enchant entries with separate `Temporary` and `Imbue` types fits that reading [I]. Method's mage pages also list two non-weapon scrolls: Scroll of Cat Familiar 277493 (a cat for 1 hour, +12 Intellect, use spell 1302303) and Scroll of Protection IV 10305 (+240 armor, 30 min, 12175) [F/G].

### Potions, runes and in-combat items

| Item ID | Item | Spell ID | Forever effect | Status |
|---|---|---|---|---|
| 250943 | Major Frenzy Potion | 1251940 | +80 attack power (ranged too) for 30 sec; DB2 category 4 | [F] new |
| 250942 | Superior Frenzy Potion | 1251938 | +56 attack power for 30 sec | [F] new |
| **250937** | **Major Spellblasting Potion** | 1251932 | +47 spell damage for 30 sec, requires 55 | [F] new |
| **250949** | **Major Mender's Potion** | 1251948 | +88 spell healing for 30 sec | [F] new |
| 250954 | Potion of Elemental Purging | 1252558 | +105 spell damage against Elementals, 5 min | [F] new |
| 250955 | Potion of Beast Slaying | 1252559 | +180 attack power vs beasts, 5 min | [F] new |
| 9224 | Potion of Demon Slaying (Era: Elixir of Demonslaying) | 11406 | +180 attack power vs demons (Era +265), 5 min | [F] re-tuned |
| 250953 | Dragonfire Potion | 1252554 | 280 fire in a cone plus 35 every 2 sec for 8 sec | [F] new |
| 250951 | Caustic Smog Potion | 1252525 | ground cloud, 31-35 nature per sec for 12 sec | [F] new |
| 250950 | Potion of Venomous Blood | 1251986 | 10 doses that spread when you take bleed damage, 325 nature each | [F] new |
| 13442 | Mighty Rage Potion | 17528 | rage and +60 Strength; now **Warrior and Druid**; category 4 | [F] re-tuned |
| 13446 | Major Healing Potion | 17534 | 1313-2188 health (Era 1050-1750) | [F] re-tuned |
| 13444 | Major Mana Potion | 17531 | 1350-2250 mana | [F] unchanged |
| 18253 | Major Rejuvenation Potion | 22729 | 1440-1760 health and mana | [F] |
| 13455 | Greater Stoneshield Potion | 17540 | +2000 armor, 2 min | [F] unchanged |
| 5634 / 20008 | Free Action / Living Action Potion | 6615 / 24364 | 30 sec / 5 sec immunity | [F] unchanged |
| 3387 | Limited Invulnerability Potion | 3169 | 6 sec physical immunity | [F] unchanged |
| 9030 | Restorative Potion | 11359 | removes one effect every 5 sec for 30 sec | [F] unchanged |
| 13462 | Purification Potion | 17550 | removes "one Curse or Bane", disease, poison | [F] text changed |
| 3386 | Potion of Poison Cleansing (Era: Elixir of Poison Resistance) | 26677 | cure, no aura | [F] renamed |
| 20520 / 12662 | Dark Rune / Demonic Rune | 27869 / 16666 | 900-1500 mana for 600-1000 health; Demonic is bind on pickup; category 1153 | [F] |
| 8008 / 8007 | Mana Ruby / Mana Citrine | 10058 / 10057 | mage mana gems | [F] unchanged |
| 9421 / 19012 / 19013 | Major Healthstone ranks | 11732 / 23476 / 23477 | 9421 restores 1440 (Era 1200); category 1153 | [F] |
| 11951 | Whipper Root Tuber | 15700 | 700-900 health; category 1153 | [F] |
| 7676 | Thistle Tea | 9512 | +100 energy; **Rogue and Druid**; 5 min own cooldown plus category 1153 | [F] |
| 9449 | Manual Crowd Pummeler | 13494 | +50% attack speed 30 sec, 3 charges (Feral) | [F] |
| 14530 | Heavy Runecloth Bandage | 18610 | 2504 over 8 sec (Era 2000) | [F] re-tuned |
| 23684 | Crystal Infused Bandage | 30020 | 3130 over 10 sec, First Aid 225 | [F] new |
| 10646 | Goblin Sapper Charge | 13241 | 450-750 fire around you; category 24 | [F] unchanged |
| 260814 | SAF-T Clever Dynamite | 1269282 | 340-460 fire, 5 yd, 1 min cooldown | [F] new |
| 260817 | EZ-Thro Dark Bomb | not read | 225-675 fire and 4 sec stun, 1 min cooldown | [F] new |
| 6714 | Ez-Thro Dynamite | not read | 51-69 fire, 1 min cooldown | [F] |
| 4392 | Advanced Target Dummy | not read | 15 sec dummy, 2 min cooldown | [F] |
| 5206 | Bogling Root | not read | +1 physical damage, 10 min | [F] |
| 21151 / 18284 / 18269 | Rumsey Rum Black Label / Kreeg's Stout Beatdown / Gordok Green Grog | not read | drinks named by Method | [F] records |
| 18641 / 15993 | Dense Dynamite / Thorium Grenade | 23063 / 19769 | explosives | [F] unchanged |

Sources: [Forever 250937](https://nether.wowhead.com/tooltip/item/250937?dataEnv=16&locale=0), [Forever 250949](https://nether.wowhead.com/tooltip/item/250949?dataEnv=16&locale=0), [Forever 7676](https://nether.wowhead.com/tooltip/item/7676?dataEnv=16&locale=0), and the DB2 rows cited above. Blizzard turned Draught of Predatory Senses into a potion "on the Combat Potion cooldown" [B]. Mana potions now work in Cat, Bear and Dire Bear Form, as quoted from Blizzard's 8 October notes ([wowforeverguides Feral](https://wowforeverguides.com/classes/druid/feral-combat)) [S]. Blizzard's Cooldown Manager covers classes, racials and trinkets, with "Additional support for consumables" promised "in a later patch" [B]. No source names a drop or vendor for Dark or Demonic Runes; RankedBoost tags both "Available" without a stated basis [G].

### Protection potions became in-fight cooldowns

Greater Protection Potions keep their IDs and absorb (1950-3250) but last **2 minutes** in Forever against 1 hour in Era; the lesser Fire Protection Potion 6049 is 2 minutes too ([Forever 13457](https://nether.wowhead.com/tooltip/item/13457?dataEnv=16&locale=0), [Classic 13457](https://nether.wowhead.com/classic/tooltip/item/13457)) [F]. Method's Holy Priest page builds this into advice: they "only last 2 minutes in WoW Forever. On Onyxia, pop Greater Fire Protection Potion right as Phase 2 begins" ([Method Holy Priest](https://www.method.gg/wow-forever/class-guides/holy-priest/enchants-and-consumables)) [G]. They sit in the combat potion category, so each one costs a Spellblasting, Frenzy or mana potion. For a tracker, bag count matters and a pre-pull aura check is meaningless.

| Item ID | Greater Protection Potion | Aura spell ID |
|---|---|---|
| 13457 | Fire | 17543 |
| 13458 | Nature | 17546 |
| 13459 | Shadow | 17548 |
| 13456 | Frost | 17544 |
| 13461 | Arcane | 17549 |
| 13460 | Holy | 17545 |

Related records: Magic Resistance Potion 9036 (11364, +50 all resistances for 3 min; Method says it "does not stack with Paladin Aura / Shaman Totem"), Juju Ember 12455 (16326, +15 fire resistance, 10 min, 1 min cooldown; Method says it "stacks with raid buffs") and Juju Chill 12457 (16325), and Frozen Rune 22682 (29432), which still reads 1 hour ([Wowhead Forever 22682](https://nether.wowhead.com/tooltip/item/22682?dataEnv=16&locale=0)) [F as records, G for the notes].

## What each class and spec wants, guide by guide

Each table below shows what the guides actually say, abbreviated **M** for Method's per-spec page and **RB** for RankedBoost's role kit, then a module default. Defaults follow three rules. Use the Natural flask Method names inside Hyjal Summit and the Barrow Deeps and the Classic flask in Onyxia's Lair, as RankedBoost prescribes. Take elixirs both guides list, add Method's extras as optional, and never require two elixirs from the same stat family. Prefer game-data values when a guide lists a weaker item for the same slot. The defaults are [I] built on [G]; all item IDs are [F].

### Physical damage dealers

| Spec | Flask | Elixirs and long buffs | Food | Weapon | Combat and extras |
|---|---|---|---|---|---|
| Warrior, Fury and Arms | M: 274275 Natural Precision. RB: 13510 Titans | M: none listed. RB: 250351 Grizzly, 246948 Distilled Firewater; Mongoose "instead of the Grizzly, not with it" | M: 13934 Mightfish. RB: 20452 Smoked Desert Dumplings | M: 12643 or 12404 Dense (stack with Windfury Totem). RB: 18262 Elemental | M: 13442 Mighty Rage "our combat potion of choice". RB: 250943 Frenzy and 13442 |
| Rogue (all three) | M: 274273 Natural Accuracy. RB: 13510 | M and RB: 13452 Mongoose. RB: 246948; 250350 Ferocity and 250328 Cunning replace Mongoose, never with it | M: 13928 Grilled Squid. RB: 250072 Swiftstrike | M: Instant and Deadly poisons plus 18262 "in addition to Poisons". RB: 18262 | M: 250943, 7676 Thistle Tea, 13446, 14530 bandage. RB: 250943 |
| Hunter (BM, MM) | M: 274274 Natural Aggression, alt 274273. RB: 13510 | M: 250328 Cunning, alt 13452. RB: 13452; "drink one of the two" | M: 13932 Poached Sunscale, alt 13934. RB: 250072 | none in any guide | M: 250943, alt 250955 Beast Slaying. RB: 250943, 13444 |
| Hunter, Survival | M: 274274, alt 274275 | as BM | as BM | none | as BM |
| Druid, Feral cat | M: 274274, alt 13510 or 274275. RB: 13510 | M: 250351 (alt 250350, 9206), 13452 (alt 250328), 250337 Owl, 250348 Whale, 250334 Fortitude, 20004 Troll's Blood, 12460 Juju Might (alt 12820, 246948), 8412/8410 Blasted Lands. RB: 13452, 246948 | M: 250071 or 250072, alt 13932; 12217 Chili. RB: 250072 | M: 12404/12643, alt 3829/3824 oils. RB: 18262 | M: 13442, alt 250943; 9449 Pummeler; 20520/12662, 13444; 7676; 10646 sapper (alt 6714); 5206. RB: 250943 |
| Shaman, Enhancement | M: 13512 Supreme Power. RB: 13510 | M: 250351, 13452, 9206, 250350. RB: 250351, 246948 | M: 13934. RB: 20452 | M: none. RB: 18262 | M: 250937 Spellblasting, 250943. RB: 250943 |
| Paladin, Retribution (M dated 9 Nov) | M: 13512, else 274275. RB: 13510 | M: 250351, 13454, 21546 Holy Power, 13452, 250337, 250338, 12460 > 12820, 250341. RB: 250351, 246948 | M: 13935 Baked Salmon "or any other food that gives the equivalent Spell Power", plus 12217. RB: 20452 | M: 20749 Brilliant Wizard Oil. RB: 18262 | M: 250937 for "Spell Power Holy Shock", 250943 for "Deep Retribution"; 13444; 5634; runes. RB: 250943 |

Guides disagree on four things here, and the disagreements are visible above. **Flask**: Method uses Natural flasks for every physical DPS spec except Enhancement and spell-power Retribution, while RankedBoost uses Titans everywhere; RankedBoost's own zone rule reconciles the two. **Crit elixirs**: Method's Feral page drinks Grizzly and Mongoose together, RankedBoost says one. **Potion**: Method's warriors and cats put Mighty Rage first, everyone else Frenzy; since both share category 4, this is an either-or every 2 minutes. **Weapon**: Method's Dense stones (warriors, cat) against RankedBoost's Elemental Sharpening Stone. Hunters lose the earlier report's mana oil, Juju Might and Greater Mageblood: no guide lists them, and firewater does nothing for ranged attacks [F]. Rogues gain a stone on top of poisons.

| Spec | Module default (Hyjal Summit, Barrow Deeps / Onyxia) |
|---|---|
| Warrior, Fury and Arms | 274275 / 13510; 250351, 246948, optional 13452; 13934 or 20452; 12404/12643 or 18262; 13442, 250943, 13446 |
| Rogue | 274273 / 13510; 13452, 246948; 13928 or 250072; poison families on both hands plus 18262; 250943, 7676, 13446, 14530 |
| Hunter | 274274 / 13510; 250328 or 13452; 13932 or 250072; 250943, optional 250955, 13444 |
| Druid, Feral cat | 274274 / 13510; 250351, 13452, 12460 or 246948; 250071 or 250072; 12404/12643; 13442 or 250943, 7676, 20520/12662, 13444, 9449 |
| Shaman, Enhancement | 13512 (M) or 13510 (RB), user choice; 250351, 13452; 13934; own imbue; 250943, 250937 |
| Paladin, Retribution (strength) | 274275 / 13510; 250351, 13452, 12460 or 246948, 250341; 20452 or 13934; 18262; 250943, 13444 |
| Paladin, Retribution (spell power) | 13512 both; 13454, 21546, 250337, 250341; 13935 plus 12217; 20749; 250937, 13444 |

### Tanks

| Spec | Flask | Elixirs | Food | Weapon | Combat and extras |
|---|---|---|---|---|---|
| Warrior, Protection | M: 274275. RB: 13510; 13513 Chromatic "on fights that are mostly magic" | M: none. RB: 250329 Phalanx, 20004 Troll's Blood, 13453 Brute Force; 250335 "only when you have no Phalanx" | M and RB: 250068 Savory Turtle Stew | M: 12643 or 12404 | M: 13455 Stoneshield. RB: 13455, 13457 Greater Fire Protection |
| Druid, Feral bear | M ranked by estimated EP: 13510 (472) | M: 250329 (387), 13452 (193), 8411 Lung Juice (130), 12451 Juju Power (65), 9088 (58), 12460 (39), 13454 (6), 247755 (6), 6373 (2). RB: tank kit as above | M: 250068 (105), 21151 Rumsey (77), 12217 (16) | M: 12643 (44) | M: 13455 (895, top of list), 9421 Healthstone (268), 10646 and 260817 (4) |
| Paladin, Protection | M: 13512 or 13510 now; 274275 "would take precedence over Flask Of The Titans" in the new raids. RB: 13510 | M: 250350/250351, 13454, 21546, 13452, 250337, 250338, 250329, 13445 ("unsure if this stacks with Phalanx"), 9088, 12460 > 12820, 250341. RB: tank kit | M: 13935 "for threat" or 250068 "for Stamina", plus 21151 and 12217 | M: 3829 Frost Oil (best single target), 3824, 20750 Wizard Oil (AoE) | M: 250937 "at the start of an encounter to help secure threat", 13455, 13444, 13446, 5634 Free Action ("all tanks will want"), 10646, 4392 dummy, runes |

Sources for both tables: [Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables), [Arms](https://www.method.gg/wow-forever/class-guides/arms-warrior/enchants-and-consumables), [Protection Warrior](https://www.method.gg/wow-forever/class-guides/protection-warrior/enchants-and-consumables), [Combat](https://www.method.gg/wow-forever/class-guides/combat-rogue/enchants-and-consumables), [Assassination](https://www.method.gg/wow-forever/class-guides/assassination-rogue/enchants-and-consumables), [Subtlety](https://www.method.gg/wow-forever/class-guides/subtlety-rogue/enchants-and-consumables), [Beast Mastery](https://www.method.gg/wow-forever/class-guides/beast-mastery-hunter/enchants-and-consumables), [Marksmanship](https://www.method.gg/wow-forever/class-guides/marksmanship-hunter/enchants-and-consumables), [Survival](https://www.method.gg/wow-forever/class-guides/survival-hunter/enchants-and-consumables), [Feral DPS](https://www.method.gg/wow-forever/class-guides/feral-dps-druid/enchants-and-consumables), [Feral Tank](https://www.method.gg/wow-forever/class-guides/feral-tank-druid/enchants-and-consumables), [Enhancement](https://www.method.gg/wow-forever/class-guides/enhancement-shaman/enchants-and-consumables), [Retribution](https://www.method.gg/wow-forever/class-guides/retribution-paladin/enchants-and-consumables), [Protection Paladin](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables), [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/) [G]. Method's warrior and rogue pages are minimum lists of one item per slot, so their silence on elixirs does not contradict RankedBoost [I]. The bear list gives no Natural flask and no Grizzly; the Feral Tank page explains none of its EP numbers. Threat elixirs (Grizzly, Mongoose) for Protection Warrior, kept from the earlier report, now rest only on the Prot Paladin and bear pages.

| Spec | Module default (Hyjal Summit, Barrow Deeps / Onyxia) |
|---|---|
| Warrior, Protection | 274275 / 13510 (13513 optional); 250329, 20004, optional 13453; 250068; 12404/12643; 13455, 13446, 5634; 13457 for Onyxia |
| Druid, Feral bear | 13510 both; 250329, 13452, optional 8411; 250068; 12643; 13455, 9421, 13446 |
| Paladin, Protection | 274275 / 13510 or 13512; 250329, 13454, 21546, 250341, optional 13452 or 250351; 13935 or 250068, then 12217; 3829 or 20750; 250937, 13455, 13444, 5634 |

### Caster damage dealers

| Spec | Flask | Elixirs | Food | Weapon | Combat and extras |
|---|---|---|---|---|---|
| Mage, Fire | M: 13512. RB: 13512 | M: 13454, 250341, 250335, 250338 Sages, 6373 ("Elixirs stack"). RB: 13454, school elixir 6373, 250337 Owl | M: 13935. RB: 13933 Lobster Stew | M: 20749 plus 277500 Greater Flame. RB: 20749 | M: 250937, 13446, 13444, 8008 Mana Ruby; 277493 Cat Familiar, 10305 Protection IV. RB: 250937, 12662, 13444 |
| Mage, Frost | as Fire | M: as Fire without 6373. RB: adds 17708 Frost Power | as Fire | 20749 plus 277501 Greater Frost | as Fire |
| Mage, Arcane | as Fire | M: as Fire, 6373 "if playing Fire build" | as Fire | 20749 plus **277502 Precision** | as Fire |
| Warlock (all three; identical text) | M: **274274 Natural Aggression** in Hyjal Summit and Barrow Deeps, 13512 elsewhere | M: 9264 Shadow Power and 13454, "the rest will be an increase but are much minor". RB: 13454, 9264, 250337 | M: 13935 or 13933. RB: 13933 | RB: 20749 | M: 250937; carry 20008 Living Action and 18253 Major Rejuvenation; 12662 "off the Global Cooldown". RB: 250937, 12662, 13444 |
| Priest, Shadow | M: 13512 | M offensive: 250337, 250341, 13454, 9264, 250347 Greater Spirit; defensive: 250335, 20004, 13445 | M: 13935 | M: 20749 | M: 250937, 250954 vs elementals, 13444, 250953 for mass AoE; all protection potions, 5634, 3387 ("prevents aggro") |
| Druid, Balance | M: 13512 | M: 250337, 250341, 13454, 250343 Nature Power, 250338 or 250348; defensive 250335, 20004, 13445 | M: 13935 | M: 20749 | M: 250937, 250954, 13444, 250953 (AoE in melee), 250951 (AoE at range), 250950 (raid-wide bleeds); protection potions, 5634, 20008, 3387; runes; 260814, 10646 |
| Shaman, Elemental | M: 13512 | M: 250337, 250343, 13454, 250341 | M: 13931 Nightfin | M: 20749 | M: 250937 |

Sources: [Method Fire](https://www.method.gg/wow-forever/class-guides/fire-mage/enchants-and-consumables), [Frost](https://www.method.gg/wow-forever/class-guides/frost-mage/enchants-and-consumables), [Arcane](https://www.method.gg/wow-forever/class-guides/arcane-mage/enchants-and-consumables), [Destruction](https://www.method.gg/wow-forever/class-guides/destruction-warlock/enchants-and-consumables), [Affliction](https://www.method.gg/wow-forever/class-guides/affliction-warlock/enchants-and-consumables), [Demonology](https://www.method.gg/wow-forever/class-guides/demonology-warlock/enchants-and-consumables), [Shadow](https://www.method.gg/wow-forever/class-guides/shadow-priest/enchants-and-consumables), [Balance](https://www.method.gg/wow-forever/class-guides/balance-druid/enchants-and-consumables), [Elemental](https://www.method.gg/wow-forever/class-guides/elemental-shaman/enchants-and-consumables), [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/) [G]. RankedBoost's caster rule is one kit with a school swap: "Swap Elixir of Shadow Power for your school: Elixir of Nature Power for Nature, Elixir of Frost Power for Frost or Elixir of Fire Power for Fire" [G]. The guides split on **Owl versus Sages** for mages (Method Sages, RankedBoost Owl; if crit counts once, the stats decide), on **Frost Power** for Frost Mages (RankedBoost yes, Method no), and on Elemental food, where Method's Nightfin is strictly weaker than the Baked Salmon it picks for Balance [F]. Warlocks are the only casters with a Method Natural flask pick. The Wowhead Affliction claim that Owl suits warlocks stays a search summary [S].

| Spec | Module default (Hyjal Summit, Barrow Deeps / Onyxia) |
|---|---|
| Mage, Fire | 13512 both; 13454, 6373, 250341, 250338 or 250337, optional 250335; 13935 or 13933; 20749 plus 277500; 250937, 13444, 8008, 12662/20520 |
| Mage, Frost | as Fire without 6373, optional 17708; 277501 |
| Mage, Arcane | as Frost without 17708; 277502 |
| Warlock (all) | 274274 / 13512; 9264, 13454, optional 250337; 13935 or 13933; 20749; 250937, 12662/20520, 13444, 18253, 20008 |
| Priest, Shadow | 13512 both; 13454, 9264, 250337, 250341, optional 250347; 13935; 20749; 250937, 13444, rune |
| Druid, Balance | 13512 both; 13454, 250343, 250337, 250341, optional 250338 or 250348; 13935; 20749; 250937, 13444, rune |
| Shaman, Elemental | 13512 both; 13454, 250343, 250337, 250341; 13935 (game data beats Method's 13931); 20749; 250937 |

### Healers

| Spec | Flask | Elixirs | Food and drink | Weapon | Combat and extras |
|---|---|---|---|---|---|
| Priest, Holy (M dated 2 Dec) | M: 13511; **274276 Natural Swiftness** "(Hyjal Summit & Barrow Deeps)"; 13513 Chromatic "(Onyxia / Fire Resistance progression)" | M: 20007 Mageblood Elixir, 13447 Elixir of the Sages | M: 13931 Nightfin, 18254 Runn Tum | M: 20748 Brilliant Mana Oil | M: 13444 ("as soon as you are down ~2200 mana"), runes, 13457/13458/13459, 9036, 12455 Juju Ember, 18284, 18269 |
| Priest, Discipline | no guide (Method page is a 404) | | | | |
| Druid, Restoration | M: 13511; **274276** "(for Raids)" | M: 250333 Greater Cleric's, 13447, "as a cheaper alternative to flasks" | M: 249870 Sage's Tea | M: **20749 Brilliant Wizard Oil** | M: 18253, 13444, 250949 Mender's, 20008 |
| Shaman, Restoration | M: 13511 | M: 250333, 250341, 250337, 250338 | M: 249870 | M: 20748 and 20749 | M: 250949 |
| Paladin, Holy | M: "Flask of Distilled Wisdom or Greater Cleric's Elixir" | (as flask column) | M: 238639 Sunrise Omelette or 238641/238642 feasts; drink 249870 | M: 20749 | M: "Major Mana Potion or Major Mender's Potion" |
| All healers (RB) | 13511 | 250333, 250341, 250337 | 249870 Sage's Tea | 20748 | 250949 "at the start of the heaviest damage phase", 13444, 20520 |

Sources: [Method Holy Priest](https://www.method.gg/wow-forever/class-guides/holy-priest/enchants-and-consumables), [Discipline (404)](https://www.method.gg/wow-forever/class-guides/discipline-priest/enchants-and-consumables), [Restoration Druid](https://www.method.gg/wow-forever/class-guides/restoration-druid/enchants-and-consumables), [Restoration Shaman](https://www.method.gg/wow-forever/class-guides/restoration-shaman/enchants-and-consumables), [Holy Paladin](https://www.method.gg/wow-forever/class-guides/holy-paladin/enchants-and-consumables), [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/) [G]. Method's Holy Priest page is the outlier: it uses Classic picks (Mageblood Elixir, the old Sages, Nightfin, Runn Tum) that are weaker on Forever tooltips than Greater Mageblood, Greater Cleric's and Sage's Tea, and it conflicts with Method's own other healer pages and with RankedBoost, so a module should treat it as a legacy fallback, not a default [I]. Its flask notes are still useful. The Natural flask pick for healers is **Swiftness (haste)**, on both the Holy Priest and Restoration Druid pages, which corrects the earlier Wowhead summary that put the crit flask first [G over S]. Restoration Druid also takes Brilliant Wizard Oil, not mana oil. Peace Tea is gone from every list.

| Spec | Module default (Hyjal Summit, Barrow Deeps / Onyxia) |
|---|---|
| Priest, Holy and Discipline | 274276 / 13511 (13513 optional for Onyxia); 250333, 250341, 250337; 249870; 20748; 250949, 13444, 20520/12662 |
| Druid, Restoration | 274276 / 13511; 250333, optional 250341; 249870; 20749; 250949, 13444, 18253, 20008 |
| Shaman, Restoration | 274276 (no guide; by analogy) or 13511 / 13511; 250333, 250341, 250337, optional 250338; 249870; 20748 or 20749; 250949, 13444 |
| Paladin, Holy | 274276 (by analogy) or 13511 / 13511; 250333, optional 250341; 249870, or 238639 if obtainable; 20749; 250949, 13444 |

### Class reagents and bag-count items

These are plain bag counts with no aura. The records exist with the same names in both databases unless noted ([Wowhead Forever 17029](https://www.wowhead.com/forever/item=17029), [Forever 21177](https://nether.wowhead.com/tooltip/item/21177?dataEnv=16&locale=0)) [F]. Which spell consumes which reagent is Classic knowledge, and nobody confirmed that Forever's reworked classes still consume them [I]. Rogue poisons and Blinding Powder are temporarily bind on pickup since 25 November, so they cannot be bought from other players for now [B].

| Class | Item IDs | Classic use |
|---|---|---|
| Warlock | 6265 Soul Shard; 5565 Infernal Stone; 16583 Demonic Figurine | healthstones, soulstones, summons; Inferno; Ritual of Doom |
| Priest | 17029 Sacred Candle; 17028 Holy Candle (Era only checked); 17056 Light Feather | group buffs; Levitate |
| Mage | 17020 Arcane Powder; 17032 Rune of Portals; 17031 Rune of Teleportation; 17056 Light Feather | Arcane Brilliance; portals; teleports; Slow Fall |
| Druid | 17026 Wild Thornroot; 17021 Wild Berries; 17038 Ironwood Seed; 17037 Hornbeam Seed (Era only checked) | Gift of the Wild; Rebirth |
| Shaman | 17030 Ankh; 17058 Fish Oil; 17057 Shiny Fish Scales (last two Era only checked) | Reincarnation; water spells |
| Paladin | 21177 Symbol of Kings; 17033 Symbol of Divinity | Greater Blessings; Divine Intervention |
| Rogue | 5140 Flash Powder; 5530 Blinding Powder; poisons; 7676 Thistle Tea | Vanish; Blind |
| Hunter | 12654 Doomshot; 18042 Thorium Headed Arrow; 15997 Thorium Shells; Swiftstrike Shot and Swiftfeather Arrow (no longer bind on pickup, "not available until raids unlock"); pet food such as 8952 | ammunition; pet feeding |
| Everyone | 14530 or 23684 bandage; 19013 / 19012 / 9421 healthstone; 13446 | emergency healing |

The Swiftstrike ammunition note is Blizzard's 17 November hotfix [B]; its item IDs were not found. Ammunition damage values were not captured, so the data should not rank arrows or bullets.

## What to bring to each raid

Hard information on the new raids is still thin. Blizzard published no boss names, abilities or damage schools for Barrow Deeps or Hyjal Summit; the only encounter text is Onyxia's "three-phase encounter" with "powerful fire attacks that can punish an unprepared raid. Players should build their fire resistance before entering", with no number ([Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)) [B]. Onyxia's Lair is still map ID **249** with 40 players in the live Map table, while the live table has no row for Barrow Deeps or Hyjal Summit; nearby new rows are 2974 Blackmaw Hold (a dungeon and a Barrow Deeps entrance zone), 2995 Hyjal Crater (open world) and 2817 Starfall Barrow Den ([wago.tools Map](https://wago.tools/db2/Map?build=1.60.1.71139)) [F]. The raid rows are probably withheld until 9 December [I]. The module should ship raid profiles with a general kit and a user-editable situational list.

| Raid | Size | Situational items | Evidence |
|---|---|---|---|
| Onyxia's Lair (249) | 40 | 13457 Greater Fire Protection "right as Phase 2 begins"; 12455 Juju Ember maintained "throughout the fight"; 13513 Chromatic Resistance flask for fire resistance progression; 9036 Magic Resistance Potion (not with resistance aura or totem); Classic flasks, since Natural flasks give only +30 Stamina here; fire resistance gear | [B] for fire resistance; [G] Method Holy Priest, RankedBoost tank kit |
| Hyjal Summit (ID unknown) | 20 | Natural flasks 274273-274276; 250954 Elemental Purging and 250955 Beast Slaying only if bosses prove to be elementals or beasts | [F] flask zone text; mechanics unknown |
| Barrow Deeps (ID unknown) | 10 | Natural flasks; same conditional slaying potions | [F] flask zone text; mechanics unknown |

The "150 fire resistance or more for tanks" figure is still a single third-party suggestion ([wowhandbook](https://wowhandbook.com/news/wow-forever-phase-1-raid-consumables/)) [S]. Blizzard's attunement wording ("carry the Drakefire Amulet") supports the reading that the amulet only needs to be in bags [B]. The Onyxia Scale Cloak (15138) is a Blackwing Lair item and not an Onyxia requirement ([Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/15138)) [E]. The earlier "nature-resistance flask" for Hyjal remains a garbled reference to the Natural flasks [I].

The Classic raids remain in the live Map table with their Classic IDs: Molten Core 409, Blackwing Lair 469, Zul'Gurub 309, Ruins of Ahn'Qiraj 509, Temple of Ahn'Qiraj 531 and Naxxramas 533, plus Season of Discovery rows such as 2789 The Tainted Scar; presence does not mean they are playable ([wago.tools Map](https://wago.tools/db2/Map?build=1.60.1.71139)) [F]. As reference data for their return, the Classic school per raid is fire for Molten Core, Onyxia and most of Blackwing Lair, nature for Zul'Gurub and both Ahn'Qiraj raids, and frost, shadow and fire in Naxxramas ([Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/)) [E, search summaries]. Classic per-night potion counts assumed 1-hour potions and do not carry over.

## The client is modern: APIs, secrets and addons to model

Forever runs the mainline client with Classic content. Blizzard's UI source for it is public on the `forever` branch of wow-ui-source, and it carries deprecation files up to 12.1.0, so the API level is the 12.1-era mainline API ([Blizzard_Deprecated.toc](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Deprecated/Blizzard_Deprecated.toc)) [F]. Buffomat reports that `WOW_PROJECT_ID` changed between builds (1 on beta, 18 on 1.60.1.70205) and detects Forever by the interface number being in the 16000 range ([KvEnv.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/KvLib/KvEnv.lua)) [F]. Everything in this section comes from the generated API documentation and from addon code, not from tests in a running client.

### Item counts, auras, weapon enchants and cooldowns

Item counts come from `C_Item.GetItemCount(itemInfo, includeBank, includeUses, includeReagentBank, includeAccountBank)`, with `ITEM_COUNT_CHANGED` and `BAG_UPDATE_DELAYED` as the refresh events ([ItemDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua)) [F]. The forever branch has no deprecation fallback for the global `GetItemCount`, and Readycheck carries its own wrapper, which suggests the global is absent [I]. `C_Item.GetItemSpell`, `GetItemInfoInstant` and `RequestLoadItemDataByID` give the pieces needed to verify a shipped ID against the client at runtime.

Auras come from `C_UnitAuras`: `GetAuraDataByIndex`, `GetPlayerAuraBySpellID`, `GetUnitAuras` and `AuraUtil.ForEachAura`, with remaining time as `expirationTime - GetTime()` ([UnitAuraDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitAuraDocumentation.lua)) [F]. `UnitAura`, `UnitBuff` and the old `GetWeaponEnchantInfo()` exist only as fallbacks behind the `loadDeprecationFallbacks` CVar, in files tagged for the "classic" game type while Forever's game type is "camelot" ([Deprecated_1_15_8.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Deprecated/Classic/Deprecated_1_15_8.lua)) [F]. Code should not call them. Because food aura IDs are known for only some foods, a "Well Fed by name" fallback, as ZacConsumableBars uses, is the practical check for Baked Salmon, Sage's Tea and the feasts until their aura IDs are dumped in game.

Weapon enchants come from `C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot.MainHand | OffHand | Ranged)`, which returns a list of tables with `hasEnchant`, `enchantType` (None 0, Permanent 1, Temporary 2, Imbue 3), `timeLeft` in milliseconds, `charges`, `enchantID` and `enchantIconID` ([ItemDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua), [BuffFrame.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_BuffFrame/BuffFrame.lua)) [F]. One slot can return more than one entry, which matches the guide claims that stones stack with poisons and Windfury Totem and that oils stack with Scrolls of Imbue, so the code loops the list and checks each wanted family separately. `C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)` is a second route whose documentation states "Imbue enchants take priority over temporary enchants" ([PaperDollInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/PaperDollInfoDocumentation.lua)) [F]. The refresh events are `WEAPON_ENCHANT_CHANGED` and `UNIT_INVENTORY_CHANGED`. The call gives only remaining time, so Pardona's Buff Reminder takes the highest value seen since application as the full duration ([Expiry.lua](https://github.com/Pardonas-addons/pardonas-buff-reminder/blob/HEAD/Modules/Expiry.lua)).

Cooldowns come from `C_Container.GetItemCooldown(itemID)` or `C_Item.GetItemCooldown(itemInfo)` ([ContainerDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua)) [F]. The DB2 categories above (4 potions, 1153 runes and healthstones, 103 Blasted Lands, 24 explosives) are good enough to group items in the display, but reading each item's cooldown at runtime still beats hard-coding, because Blizzard keeps moving items between categories (Draught of Predatory Senses, scrolls gaining a global cooldown).

### Secret values decide when a check is allowed

The Forever client carries the full secret-value system: `issecretvalue`, `C_Secrets` and `C_RestrictedActions`. Aura calls and the `UNIT_AURA` event produce secret values "when combat, encounter, challenge mode, or PvP match addon restrictions are in effect", and individual spells can be flagged never or always secret ([SecretPredicatesDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SecretPredicatesDocumentation.lua)) [F]. Nothing in the documentation makes aura data secret merely for standing in a raid out of combat, so the player's own buffs should be readable between pulls [I]. `GetPlayerAuraBySpellID` is flagged `RequiresNonSecretAura` and returns nothing for a secret aura, so a nil in combat does not mean the buff is absent.

Working Forever addons follow one rule: read out of combat and outside any restriction, and treat unreadable as unknown. Buffomat returns "not readable" when `InCombatLockdown()` or a restriction is active, and warns that `IsAddOnRestrictionActive` still returns false while `ADDON_RESTRICTION_STATE_CHANGED` is being dispatched, so `GetAddOnRestrictionState` should be used and anything but `Inactive` treated as restricted ([KvEnv.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/KvLib/KvEnv.lua)) [F]. `C_Secrets.GetSpellAuraSecrecy(spellID)` answers per aura whether a flask or food buff is `NeverSecret`, `AlwaysSecret` or `ContextuallySecret` ([SecretPredicateAPIDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SecretPredicateAPIDocumentation.lua)) [F].

The design that follows: snapshot consumable buffs on `READY_CHECK`, on `PLAYER_REGEN_ENABLED` and when a restriction returns to `Inactive`; during combat show the last snapshot with time counted down locally; keep three states per item (present, missing, unknown). The `READY_CHECK` payload (`initiatorName`, `readyCheckTimeLeft`) is flagged secret on communication-restricted maps such as raids, so it needs an `issecretvalue` guard before any comparison or formatting ([PartyInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/PartyInfoDocumentation.lua)) [F]. Item counts, item cooldowns, `GetInstanceInfo` and weapon-enchant calls carry no secret flags in the documentation, yet Buffomat and BuffTap guard weapon-enchant fields and cooldowns anyway. Reading other raid members' consumables is the least certain area, which argues for a personal tracker first.

### Spec, role and raid detection

The forever branch loads the specialization and talent UI under the "camelot" game type, and Blizzard's own Forever code calls `C_SpecializationInfo.GetSpecialization()` in 54 places and `GetSpecializationInfo()` in 35, while `GetTalentTabInfo` is not among its top 30 talent calls ([Blizzard_PlayerSpells.toc](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_PlayerSpells/Blizzard_PlayerSpells.toc), [SpecializationInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpecializationInfoDocumentation.lua)) [F]. `GetSpecializationInfo` returns `specId, name, description, icon, role, primaryStat, pointsSpent, ...`, and the events are `PLAYER_SPECIALIZATION_CHANGED`, `ACTIVE_TALENT_GROUP_CHANGED` and `PLAYER_TALENT_UPDATE`. Presets can be keyed by `specId` with a class fallback, and `role` or `UnitGroupRolesAssigned("player")` gives tank, healer or damage defaults. Spec alone cannot separate Feral cat from bear, or strength from spell-power Retribution, so the preset needs a user-chosen build switch [I]. How this API behaves with Forever's Classic-style point trees was not tested; BuffTap ships a probe that registers each spec event under `pcall` ([SpecProbe.lua](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/SpecProbe.lua)).

Raid detection uses `GetInstanceInfo()`, whose 8th return is the instance ID and 5th is `maxPlayers` ([InstanceDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/InstanceDocumentation.lua)) [F]. Onyxia can be keyed on 249; until the new raids' IDs appear, fall back to `instanceType == "raid"` and learn the ID on first entry. For the Natural flask choice, the zone matters, not the raid: the bonus also applies in open-world Mount Hyjal. One existing pattern must not be copied: Readycheck limits raid reminders to 40-player raids by excluding `maxPlayers <= 20` ([Consumables_RaidReminders.lua](https://github.com/Zac175/Readycheck/blob/HEAD/Readycheck_Consumables/Consumables_RaidReminders.lua)), which on Forever would silence two of the three raids.

### Pricing a shopping list at the auction house

Pricing is one search per item with the auction house open: `C_AuctionHouse.SendSearchQuery(C_AuctionHouse.MakeItemKey(itemID), sorts, separateOwnerItems)`, wait for `COMMODITY_SEARCH_RESULTS_UPDATED(itemID)`, then read rows with `GetNumCommoditySearchResults` and `GetCommoditySearchResultInfo(itemID, index)`, which give `unitPrice` and `quantity` ([AuctionHouseDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)) [F]. Searches are limited to 100 per minute and the client sends one request at a time; upgrade-scout, a 16001 addon, keeps a single pending request and sends the next only when `IsThrottledMessageSystemReady()` is true or `AUCTION_HOUSE_THROTTLED_SYSTEM_READY` fires ([Scanner.lua](https://github.com/dibenkobit/upgrade-scout/blob/HEAD/UpgradeScout/Scanner.lua)) [F]. Buying runs `StartCommoditiesPurchase`, then `COMMODITY_PRICE_UPDATED`, then `ConfirmCommoditiesPurchase` on a click. To price N of an item, walk rows from the cheapest and sum `unitPrice * min(quantity, remaining)`. Cache prices with a timestamp. Which Forever consumables are commodities is unconfirmed; non-commodities need `ITEM_SEARCH_RESULTS_UPDATED`. Bind-on-pickup consumables can never be priced: Demonic Rune, Lung Juice Cocktail, reportedly the Natural flasks, and for now every rogue poison [F/B/S].

### Addons worth modelling, and what their licences allow

| Addon | Targets 16001 | Worth copying as an idea | Licence |
|---|---|---|---|
| [Buffomat](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua) | yes | Forever catalogue; "many items give one aura" groups; best item in bag; unreadable is not missing | BSD-style |
| [BuffTap](https://github.com/Hitshade/BuffTap) | yes | weapon-coating table from Forever DB2 exports with weapon-type masks; whitelist-only secure actions; restock reminder only while resting | MPL-2.0 |
| [ZacConsumableBars](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua) | yes | Forever clash groups; matching food by aura name | not established |
| [Readycheck](https://github.com/Zac175/Readycheck/blob/HEAD/Readycheck_Consumables/Checker_Base.lua) | yes | wanted amount per item; "low stock is not missing"; raid-entry check capped at 8 lines | no licence file |
| [Pardona's Buff Reminder](https://github.com/Pardonas-addons/pardonas-buff-reminder/blob/HEAD/Modules/Data.lua) | yes | `kind = aura / weapon_mh / weapon_oh`; `pcall` around event registration and aura reads | no licence file |
| [ConsumesManager](https://github.com/elboaf/ConsumesManager/blob/HEAD/Classpresets.lua) | no (1.12) | per class and spec, per raid presets as item-ID lists; crafting materials per item | no licence file |
| [Quartermaster](https://github.com/fuffc/Quartermaster/blob/HEAD/Consumables.lua) | no (1.12) | apply target (self, main hand, off hand); bank counts carried forward | MIT |
| [upgrade-scout](https://github.com/dibenkobit/upgrade-scout/blob/HEAD/UpgradeScout/Scanner.lua) | yes | auction house request queue | all rights reserved |

The shared data model has two layers: a catalogue keyed by item ID (category, aura spell IDs or enchant IDs, stat family, cooldown group, class filter) and a per-character list of item ID to wanted amount. The guide tables above suggest a third field per preset entry, its source (M, RB, both), so the UI can show where a pick comes from and users can see contested items. Addons with no licence file are all rights reserved by default, so their ideas can be modelled but their code and tables should not be copied; the IDs in this report are facts checked against Wowhead and Blizzard sources and can be retyped. No Forever addon found has per-spec, per-raid presets with a quantity per raid night, and that gap is the opening for this module.

For this project the pieces already exist. Stash's read-only exports supply bag, bank and alt counts, so the module adds only "wanted per raid night" and a shortfall. Sixty's habit of checking an item ID's name before trusting it fits a game whose tables still move between builds: Blizzard renamed an elixir recipe three weeks after launch, Buffomat notes a spell shared by two scrolls in build 70862, and BuffTap re-reviewed its mappings across three builds. Wowhead's tooltip endpoint with `dataEnv=16` validates a Forever ID list from a script ([example](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0)), and wago.tools' DB2 CSV endpoints give cooldown categories for any spell ([ItemEffect](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:17528)).

## Open questions to check in game

| Question | Why it matters | How to check |
|---|---|---|
| Does the "+2% crit" of Grizzly, Mongoose, Owl, Sages and Whale count once or per elixir? Do the primary stats always add? | decides melee and caster elixir defaults | drink pairs, compare character sheet crit |
| Do same-stat pairs (Grizzly with Greater Strength or Juju Power, Phalanx with Greater Defense or Greater Fortitude, Greater Mageblood with Mageblood Elixir) overwrite? | stat-family flags | drink pairs, list auras |
| Does Arcane Intellect override the Owl's Intellect, and Divine Spirit the Sages' Spirit? | caster and healer elixir value | buff, drink, compare stats |
| Well Fed aura IDs for Baked Salmon, Lobster Stew, Sage's Tea, Sunrise Omelette and the feasts; does a drink's Well Fed replace a food's? | food checks; healer food plus drink | eat each, dump `C_UnitAuras` |
| Are the Natural flasks 2% (tooltip) or 4-5% (Method)? Do hit and crit apply to spells? Where do recipes come from? | flask choice in two of three raids | character sheet inside Mount Hyjal |
| Can a Scroll of Imbue and a weapon oil, or a stone and poison, sit on one weapon together? | weapon check logic | apply both, read `C_Item.GetWeaponEnchantInfo` |
| Instance IDs and `maxPlayers` for Barrow Deeps and Hyjal Summit | raid profiles | `GetInstanceInfo()` on 9 December |
| Boss damage schools and creature types in Barrow Deeps and Hyjal Summit; did Onyxia change? | protection and slaying potion lists | first raid week |
| Does Spirit of Zandalar survive raid entry, and what is Might of Stormwind's spell ID? | only for an open-world checklist | aura dump at a raid portal |
| Are flask, elixir and food auras secret between pulls inside a raid? | whether the tracker can read anything in a raid | `C_Secrets.GetSpellAuraSecrecy`, `GetAddOnRestrictionState` |
| What does `C_SpecializationInfo.GetSpecialization()` return for hybrid and low-level characters? Do `GetTalentTabInfo` or the global `GetItemCount` exist? | spec presets; compatibility | run the calls under `pcall` |
| Are Dark and Demonic Runes, Jujus, Blasted Lands buffs, Brilliant oils, Elemental Sharpening Stone and the item-level-65 foods obtainable? | whether to list them by default | auction house, vendors, quests |
| What do Discipline Priest and Restoration Shaman take as Natural flask? | healer defaults rest on analogy | guide updates, logs |
| Do reagents (candles, Symbol of Kings, Ankh, powders) still get consumed? | reagent checklist | cast and watch bags |
| Per-rank pairing of poison and imbue enchant IDs; do enchants 2684 and 2685 exist on Forever? | exact weapon checks | apply each, read `enchantID` |
| Which consumables are auction house commodities? | pricing path | search each at the auction house |
| Buff and debuff caps | whether many elixirs push buffs off | stack buffs, count |

## Weekly re-checks

From 17 December 2026 the defaults are re-checked every week with `tools/consumes_check.py`, which compares Method's per-spec consumables tables, RankedBoost's role lists and Wowhead's Forever tooltips with the last snapshot and with the kits. Each change to the kits is logged here; picks left out on purpose are in `tools/consumes_accepted.json` with their reasons.

### 17 December 2026 (D.VERSION 20261217)

Method updated several pages after this report's 9 December reading:

- **Fury and Arms Warrior** (14 Dec): Flask of Natural Aggression is now the best pick (Titans the alternative; Natural Precision dropped), Elixir of the Mongoose added, Strength food first (Steaming Stag Steak or the new Bear Bruscitti 250070), Elemental Sharpening Stone first.
- **Protection Warrior** (14 Dec): Titans, then Natural Precision or Accuracy; Mongoose and Mighty Rage Potion added; Clam Linguine (250081, +20 Stamina) alongside Savory Turtle Stew; Elemental Sharpening Stone first.
- **Feral tank** (11 Dec): Mongoose or Cunning.
- **Restoration Druid** (13 Dec): mana oils (Brilliant or Lesser Mana Oil, then Brilliant Wizard Oil) and Major Rejuvenation Potion.
- **Holy and Discipline Priest** (16 Dec): Elixir of Sages before Owl; Sage's Tea, Wicked Smoothie (249876) or the +20 Intellect foods (Soaring Pamplona 250066, Bat Hachee 250067).
- **Holy Paladin**: Sunrise Omelette (238639) as the alternative to Sage's Tea.

## Conclusion

The re-check moved the uncertainty rather than removing it. The earlier report treated the item catalogue as solid and stacking as the big unknown; reading the guides at source shows the structural rule is settled (one flask, many elixirs, no slots), cooldown groups are now in DB2, and the real open question has narrowed to one mechanic: whether a shared "+2% crit" counts once. At the same time, the per-spec lists turned out less stable than the IDs beneath them, because the two guides that publish them answer different questions: Method writes per spec for the Hyjal raids with Natural flasks and builds a paladin around spell power, RankedBoost writes per role for anywhere with Titans and strength. Neither is wrong, so a preset that shows both picks with their source, and switches flask by zone, is more honest than one merged list.

For a module, the practical shift is toward zone- and build-aware presets backed by a catalogue that knows stat families and cooldown groups. Several of the earlier report's corrections came from game data contradicting guides (Natural flask size, Nightfin against Baked Salmon, Method's Holy Priest page), which argues for ranking items within a slot by tooltip value at runtime and treating guide lists as starting order, not truth. The first week after 9 December should close the crit question, the food aura IDs and the two missing instance IDs with a handful of aura dumps; the data file should be built so those three answers are one-line edits.
