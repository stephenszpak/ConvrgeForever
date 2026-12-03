# Forever rewrites Classic's raid consumable checklist

WoW Forever's raid kit is Classic Era's kit with the middle swapped out, and a tracker built from Classic Era tables alone would be wrong in at least five places. The flasks (Titans 13510, Supreme Power 13512, Distilled Wisdom 13511) and the old spell-power elixirs survive unchanged, but Forever adds a whole alchemy range (items 250327-250354: Elixir of the Grizzly, the Phalanx, Greater Cleric's, Greater Mageblood, the Owl and others), four zone-limited "Natural" flasks (274273-274276) that only pay off in Hyjal Summit and the Barrow Deeps, reworked food with new Well Fed auras, "Frenzy" combat potions and mage "Scroll of Imbue" weapon buffs. It also renames or re-tunes Era items under their old IDs: item 21546 is now Elixir of Holy Power rather than Greater Firepower, Mongoose lasts 30 minutes, and Greater Protection Potions last **2 minutes instead of 1 hour**. World buffs do nothing inside raids, so raid preparation is class buffs plus consumables, and the first raids on 9 December 2026 are Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40), not Molten Core. On the client side Forever runs the 12.1-era API: `C_Item.GetItemCount`, `C_UnitAuras`, `C_Item.GetWeaponEnchantInfo` returning tables, `C_SpecializationInfo`, the commodity auction house and the full secret-value system, so aura reads must happen out of combat and "unreadable" must never be shown as "missing". Item, spell and enchant IDs in this report are verified against Wowhead's Forever database, Blizzard's Forever UI source or addon tables generated from Forever client data; **which spec uses what is not verified** for Forever, because no guide body could be read and no raid has been played, so the per-spec lists are editable defaults and not facts. The largest unknown is whether the new elixirs stack with each other and with the old ones.

## How far each claim can be trusted

Four evidence levels run through this report, and the tables carry them as tags. **[F]** means read from Forever data: Wowhead's Forever tooltip endpoint (`dataEnv=16`), Blizzard's own UI source on the `forever` branch of wow-ui-source (build 1.60.1.71139), or addon tables whose headers say they were generated from Forever client or DB2 exports (Buffomat, BuffTap, ZacConsumableBars). **[E]** means verified against Classic Era data only; the ID is real but its Forever behaviour is assumed. **[G]** means a Forever guide or news page said so, but only its web-search summary was seen, because Blizzard's news and forums, warcraft.wiki.gg, Icy Veins, Method, RankedBoost and Wowhead guide bodies were unreachable during research. **[I]** means inference or long-standing Classic community practice with no source read in this research.

Three limits follow from that. First, no Blizzard post was read at source, so every rule about world buffs and stacking is second-hand. Second, raids open six days after the research date (3 December 2026), so there are no logs and every "best" list is pre-raid theory. Third, an ID resolving in Wowhead's Forever database proves the item record exists, not that the item drops or is craftable: Dirge's chops, Zanza potions, Jujus and Consecrated Sharpening Stone all still resolve ([Wowhead Forever tooltip](https://nether.wowhead.com/tooltip/item/13510?dataEnv=16&locale=0)).

## Three raids, no world buffs, and Classic stacking with gaps

World of Warcraft: Forever is Blizzard's official "Classic+" game, announced on 12 September 2026 and launched on 4 November 2026 as patch 1.60.x; the live build is 1.60.1.71139 and addons declare interface 16001 ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/24302093), [wowforeverguides addon developer guide](https://wowforeverguides.com/addons/developers)) [G]. The level cap is 60. The first raids unlock on **9 December 2026**: Barrow Deeps for 10 players with 8 bosses, Hyjal Summit for 20 players with 13 bosses, and Onyxia's Lair for 40 players, with the Drakefire Amulet as Onyxia's attunement ([allthings.how](https://allthings.how/wow-forever-raid-release-date/), [Icy Veins raid preview](https://www.icy-veins.com/wow-forever/news/weekly-reset-attunement-locations-raid-sizes-official-wow-forever-raid-preview/)) [G]. Molten Core, Blackwing Lair, Zul'Gurub, both Ahn'Qiraj raids and Naxxramas are not on the roadmap; developers said they want classic raids back "in a meaningful way" with no date ([mrgl.cc](https://mrgl.cc/checklists/molten-core-blackwing-lair-naxxramas), [PC Games](https://www.pcgames.de/World-of-Warcraft-Spiel-42971/News/WoW-Forever-Geschmolzener-Kern-Aenderungen-1557581/)) [G]. One interview summary says the new raids aim at the difficulty of "a typical Naxxramas boss" ([endgametools](https://endgametools.com/en/wow-forever/news/wow-forever-developers-raids-black-market)) [G]. A tracker therefore needs three raid profiles with three different raid sizes, and no Classic phase ladder.

Class structure matters for the list of specs. Forever keeps nine classes with three trees each, but with about 116 new talents, 56 new abilities and a new 16-point talent milestone ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/whats-new/talents/), [Conquest Capped](https://conquestcapped.com/guides/wow-forever/wow-forever-class-changes/)) [G]. Protection Paladin is a full raid tank beside Protection Warrior and bear Druid, while Enhancement Shaman has no taunt and is not a raid tank ([wowstats](https://wowstats.io/guides/wow-forever-tank-guide-every-tank-explained)) [G]. Paladins and Shamans exist on both factions (Undead Paladin, Dwarf Shaman), and the new Skyborne race plays on both sides ([wowforeverclasses](https://wowforeverclasses.com/classes), [Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/24302071/)) [G]. Wowhead publishes Forever "Enchants & Consumables" pages for Fire Mage, Destruction and Affliction Warlock and Restoration Druid, so Fire is treated as a raid spec in a tier that includes Onyxia ([Wowhead Fire Mage](https://www.wowhead.com/forever/guide/classes/mage/fire/enchants-consumables-pve-dps)) [G]. The safe design is to offer all 27 trees, never key class availability on faction, and let a user pick the role for hybrid trees.

### World buffs are switched off in raids

World buffs still exist but have no effect in raids; Sayge's Darkmoon fortunes are included ([Icy Veins](https://www.icy-veins.com/wow-forever/news/world-buffs-just-got-benched-from-raids-in-wow-forever-ending-a-classic-headache/), [Mobalytics](https://mobalytics.gg/wow-forever/news/wow-forever-news-world-buffs-removed-from-raids-major-class-changes-and-more)) [G]. A hotfix flagged 16 buffs as disabled in raids; the named ones are Songflower Serenade, every Sayge fortune, the three Dire Maul tribute buffs, Rallying Cry of the Dragonslayer, Spirit of Zandalar, Warchief's Blessing and **Might of Stormwind**, an Alliance buff that does not exist in Classic Era ([wow-boost](https://wow-boost.com/guides/wow-forever-world-buffs), [accountshark](https://accountshark.net/blog/wow-forever-hotfixes-november-23-world-buffs-loading-screens-fengus-ferocity-darkmoon-faire-nerf-raids-mortal-strike-feralheart)) [G]. Since 23 November the buffs survive loading screens and dungeon entrances but still fall off on entering a raid, and the same hotfix halved Dire Maul and Darkmoon buffs with the wording "Fengus' Ferocity no longer supplies double its intended Spell Power", which suggests Fengus' is no longer Classic's +200 attack power ([Wowhead news](https://www.wowhead.com/forever/news/class-and-profession-bug-fixes-wow-forever-hotfixes-for-november-23-2026-383972), [u4n](https://www.u4n.com/news/wow-forever-nov-23-energy-fixes-and-world-buff-rules.html)) [G]. Sources disagree on whether the rule dates from 10 or 23 November, whether battlegrounds are covered, and whether buffs are removed or only suppressed.

For a raid consumables module the consequence is simple: leave world buffs out. If an open-world or dungeon checklist is ever wanted, the Classic Era spell IDs are Rallying Cry 22888 (second copy 355363), Warchief's Blessing 16609 (355366), Spirit of Zandalar 24425 (355365), Songflower Serenade 15366, Mol'dar's Moxie 22818, Fengus' Ferocity 22817, Slip'kik's Savvy 22820 and the Sayge fortunes 23735-23738 and 23766-23769; the Chronoboon Displacer is item 184937 with stored-buff aura 349981 ([Wowhead Classic tooltip](https://nether.wowhead.com/classic/tooltip/spell/22888), [item 184937](https://nether.wowhead.com/classic/tooltip/item/184937)) [E]. None of these IDs was checked on Forever, and Might of Stormwind's ID is unknown.

### Stacking rules: what tooltips prove and what guides claim

Tooltips prove three rules. Every flask, including the Natural flasks, says "You can only have the effect of one flask at a time" and persists through death ([Forever 274273](https://www.wowhead.com/forever/item=274273), [Classic spell 17626](https://nether.wowhead.com/classic/tooltip/spell/17626)) [F]. Zanza potions allow one at a time ([spell 24382](https://nether.wowhead.com/classic/tooltip/spell/24382)) [E]. Distilled Firewater (246948) and Winterfall Firewater (12820) apply the same aura, 17038, so they cannot coexist ([Forever 246948](https://nether.wowhead.com/tooltip/item/246948?dataEnv=16&locale=0)) [F].

Everything else about elixirs is contested. Most guides describe Classic-style stacking: one flask, any number of elixirs that raise different stats, one Well Fed, one oil or stone per weapon, and no battle/guardian slots ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/), [Wowhead Destruction Warlock](https://www.wowhead.com/forever/guide/classes/warlock/destruction/enchants-consumables-pve-dps)) [G]. Wowhead's Affliction guide adds that the three +2% crit elixirs (the Owl, Sages, the Whale) do not stack with each other, and Icy Veins says the Owl's Intellect does not stack with Arcane Intellect while its crit still applies ([Wowhead Affliction](https://www.wowhead.com/forever/guide/classes/warlock/affliction/enchants-consumables-pve-dps), [Icy Veins](https://www.icy-veins.com/wow-forever/restoration-druid-healer-pve-consumables-consumables)) [G]. Against that, a Method page is summarised as "1 Battle + 1 Guardian, no elixir with a flask" ([Method](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)) [G], and the Forever addon ZacConsumableBars puts Grizzly, Ferocity, Mongoose and Phalanx in no clash group at all, with only these groups: flasks; Blasted Lands (8410, 8412); attack power (246948, 12460, 12820); strength (Juju Power 12451 over Elixir of Greater Strength 9206); all food as one Well Fed group; sharpening stones; runes (20520, 12662) ([CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)) [F as addon data]. Blizzard has reportedly published no official stacking post. The module should therefore hold several elixirs per list, check each aura on its own, and never predict overwrites.

Potions share a 2-minute cooldown ([Wowhead Fire Mage](https://www.wowhead.com/forever/guide/classes/mage/fire/enchants-consumables-pve-dps)) [G]; item tooltips show 2 minutes on each rune, mana gem, healthstone and Felwood plant too, but not which cooldown category each belongs to ([Classic 12662](https://www.wowhead.com/classic/item=12662)) [E]. Buff and debuff caps (32 and 16 in Classic Era) are undocumented for Forever. With world buffs gone from raids the cap matters little either way.

## What changed from Classic Era, item by item

Forever extends the Classic Era item table rather than replacing it: about **7,051 item IDs are new and 13 Classic IDs are removed**, so most staples keep their Era IDs ([wowforeverguides](https://wowforeverguides.com/gear/new-items)) [G]. The trap is that several kept IDs changed name or effect, and some old names moved to new IDs. Forever's "Elixir of Greater Defense" is item 13445 (Era's Superior Defense), while Era's item of that name, 8951, is now "Elixir of Defense"; Forever's "Elixir of Fortitude" is the new item 250334, not 3825 ([Forever 13445](https://www.wowhead.com/forever/item=13445), [Forever 250334](https://www.wowhead.com/forever/item=250334)) [F]. Data must be keyed by item ID with names fetched from the client.

### Flasks

All flasks last 2 hours, persist through death and share one group. Flasks and elixirs stack to 20 in Forever instead of 5 ([Forever 13446](https://www.wowhead.com/forever/item=13446)) [F].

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

Sources: [Wowhead Forever items](https://www.wowhead.com/forever/item=274273), cross-checked against [Buffomat's Forever table](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua) and ZacConsumableBars. Three cautions apply. Spell 1293743 is titled "Flask of Natural Accuracy" in Wowhead and a third-party database although its text is the haste flask, so match on spell ID, never spell name ([gamemaps.net](https://www.gamemaps.net/game/wow_forever/spells/1293743-flask-of-natural-accuracy)). That same third-party site lists bigger bonuses (5% haste, 4% crit) than Wowhead's 2%. And the tooltips do not say whether "hit" and "crit" apply to spells. The recipes need Alchemy 300, one Death Lotus and an Imbued Vial; the flasks are reported rare and bind on pickup, with recipe sources mostly unknown ([wowf.io](https://wowf.io/en/recipes/alchemy/1293561), [wowforeverraid](https://wowforeverraid.com/news/natural-flasks-hyjal-raids)) [G]. The tracker should accept any flask aura as "flasked" and never assume a Natural flask can be bought.

### Elixirs

New Forever elixirs last 30 minutes with a 3-second cooldown. Every row below was read from Wowhead's Forever tooltips ([example 250351](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0), [250333](https://www.wowhead.com/forever/item=250333/greater-clerics-elixir)), and the item-to-aura pairs match Buffomat's Forever table.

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
| 13452 | Elixir of the Mongoose | 17538 | +25 Agility, +2% crit, **30 min** (Era 1 hour) | [F] re-tuned |
| 9206 | Elixir of Greater Strength (Era: Giants) | 11405 | +25 Strength, 1 hour | [F] renamed |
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

The replacement of 21546 is the sharpest break for casters: Forever has no +40 fire elixir in the range that was scanned, and the only fire elixir found is the +10 one ([Forever 21546](https://www.wowhead.com/forever/item=21546)) [F]. A Classic Fire Mage or fire Destruction list that names 21546 now recommends a holy elixir.

Old strength and attack power buffs keep their records: Juju Power 12451 (aura 16323, +30 Strength), Juju Might 12460 (16329, +40 attack power, 10 min), Winterfall Firewater 12820 (17038), R.O.I.D.S. 8410 (10667), Ground Scorpok Assay 8412 (10669), Lung Juice Cocktail 8411 (10668), Cerebral Cortex Compound 8423 (10692) and Gizzard Gum 8424 (10693) are unchanged in the Forever database ([Wowhead Forever](https://nether.wowhead.com/tooltip/item/12451?dataEnv=16&locale=0)) [F as records]. Whether Jujus are obtainable is unconfirmed ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/)) [G]. The new **Distilled Firewater 246948** gives Winterfall's buff without that doubt.

### Food

Forever reworked food: each crafted food now gives 15 minutes of Well Fed with one stat plus 5% experience from kills, through new eating spells ([Forever Nightfin Soup](https://www.wowhead.com/forever/item=13931/nightfin-soup)) [F]. Wowhead links only the eating spell, so the two tooltip-based research passes found no Well Fed aura IDs, and ZacConsumableBars matches Forever food by the aura name "Well Fed". Buffomat's Forever table does give one aura per stat. Those aura IDs come from that single addon source and are paired with foods here by stat, which is an inference to confirm in game.

| Well Fed stat | Aura spell ID (Buffomat) | Foods (item ID; eating spell) | Status |
|---|---|---|---|
| +40 Attack Power | 1249519 | Mightfish Steak 13934, Poached Sunscale Salmon 13932 (1249515); Cooked Glossy Mightfish 13927 gives +30 (1249512) | foods [F]; aura one source |
| +1% crit | 1249523 | Grilled Squid 13928 (1249522), Hot Smoked Bass 13929 | foods [F]; aura one source |
| +20 Strength | 1248422 | Steaming Stag Steak 250071, Smoked Desert Dumplings 20452 (1248401); Savory Stag Sliders 250065 gives +15 | foods [F]; aura one source |
| +20 Agility | 1248420, 1225779 | Swiftstrike Steak 250072 (1248399); Tender Wolf Steak 18045 gives +15 (1248395) | foods [F]; aura one source |
| +20 Stamina | 1248406 | Savory Turtle Stew 250068 (1248398); Monster Omelet 12218 and Spider Sausage 17222 give +15 | foods [F]; aura one source |
| +22 Spell Damage | 1249520 | Nightfin Soup 13931 (1249513); Sagefish Delight 21217 gives +7 (1249507) | foods [F]; aura one source |
| +15 Intellect | 1248421 | Runn Tum Tuber Surprise 18254 (1248396) | food [F]; aura one source |
| Healing | 1249927 | Sage's Tea, reported +44 healing; no item ID found | [G] |
| Spirit / Armor | 1249926 / 1319310 | not mapped to foods | aura one source |
| +25 Stamina (Era style) | 25661 | Dirge's Kickin' Chimaerok Chops 21023 (25660) | [F] record unchanged |

Sources: [Wowhead Forever tooltips](https://nether.wowhead.com/tooltip/item/13934?dataEnv=16&locale=0), [Buffomat AllConsumesForever.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua), [Wowhead Resto Druid guide](https://www.wowhead.com/forever/guide/classes/druid/restoration/enchants-consumables-pve-dps). The shift matters by role: Nightfin Soup changed from Classic's 8 mana per 5 seconds into a caster damage food, and Mightfish Steak changed from +10 Stamina into the best attack power food. Guides also name Lobster Stew, Baked Salmon and Peace Tea, for which no IDs or effects were found.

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
| 3829 / 3824 | Frost Oil / Shadow Oil | 3595 / 3594 | 26 / 25 | proc oils | [F] |
| 23123 | Blessed Wizard Oil | 28898 | 2685 | +60 vs undead, 1 hour | [E] absent from Forever DB2 table |
| 23122 | Consecrated Sharpening Stone | 28891 | 2684 | +100 attack power vs undead, 1 hour | [E] absent from Forever DB2 table |

Brilliant oils came from Zul'Gurub reputation in Classic. Their records and changed text exist in Forever and one planner recommends them, while Wowhead's guides name plain Wizard Oil and Lesser Mana Oil ([wowforevertalent](https://wowforevertalent.com/raids/consumables/), [Wowhead Destruction](https://www.wowhead.com/forever/guide/classes/warlock/destruction/enchants-consumables-pve-dps)) [G conflict]. Lists should accept either rank.

Rogue poisons are known as item ladders and enchant-ID sets, not rank by rank: Instant Poison items 8928, 8927, 8926, 6950, 6949, 6947 with enchants {325, 323, 324, 625, 623, 624}; Deadly 20844, 8985, 8984, 2893, 2892 with {7, 8, 627, 626, 2630}; Wound 10922, 10921, 10920, 10918 with {704, 705, 706, 703}; Crippling 3776, 3775 with {603, 22}; Mind-numbing 9186, 6951, 5237 with {35, 23, 643} ([BuffTap WeaponCoatings.lua](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/WeaponCoatings.lua)) [F as sets]. Forever poisons hit softer but last far longer: Instant Poison VI deals 76-100 with 250 charges (Era 112-148, 115 charges) and Deadly Poison V deals 92 over 12 seconds with 240 charges ([Wowhead Forever 8928](https://nether.wowhead.com/tooltip/item/8928?dataEnv=16&locale=0)) [F]. Shaman imbue enchant sets are Windfury {283, 284, 525, 1669}, Flametongue {4, 5, 3, 1665, 1666, 523}, Frostbrand {12, 2, 524, 1668, 1667} and Rockbiter {6, 29, 1, 503, 683, 1663, 1664}, with Buffomat adding 504, 241 and 3040 for Rockbiter. A Windfury Totem shows on the weapon as {563, 564, 1783} in an Era addon list ([TemporaryWeaponEnchant](https://raw.githubusercontent.com/XiconQoo/TemporaryWeaponEnchant/HEAD/spellList.lua)) [E]. Warlock Firestones are enchants {1825, 1824, 1823, 1803} and Spellstones {8061, 8060, 8059} in BuffTap's Forever table [F].

Mages gain a Forever-only category, the **Scroll of Imbue**, a 1-hour weapon enchant limited to one weapon type each. Both Forever addon tables agree on use spell, item and enchant ID ([Buffomat](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/Knowledge/AllConsumesForever.lua), [BuffTap](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/WeaponCoatings.lua)) [F].

| Scroll of Imbue | Item ID | Use spell | Enchant ID |
|---|---|---|---|
| Greater Flame | 277500 | 1302311 | 8716 |
| Greater Frost | 277501 | 1302312 | 8717 |
| Precision | 277502 | 1302310 | 8718 |
| Flame | 277497 | 1302304 | 8713 |
| Frost | 277485 | 1302283 | 8709 |
| Accuracy | 277494 | 1302306 | 8711 |
| Quickening | 277495 | 1302307 | 8712 |
| Manablade | 277498 | 1302308 | 8715 |
| Balefrost / Baleflame | 277496 / 277487 | 1302305 / 1302219 | 8714 / 8706 |
| Iceknife / Chillknife | 277488 / 275067 | 1302284 / 1296225 | 8710 / 8698 |
| Striking / Spark | 277486 / 277489 | 1302217 / 1302227 | 8708 / 8707 |
| Lesser Flame | 274947, 277503 | 1295720 | 8700 |

Wowhead's Fire Mage guide says Wizard Oil is used alongside Scroll of Imbue Greater Flame [G]. That fits the client's data shape: the weapon-enchant call returns a list of entries per slot, with separate enchant types `Temporary` and `Imbue`. So one main hand probably carries both an oil and a scroll, but that reading is an inference to test.

### Potions, runes and in-combat items

| Item ID | Item | Spell ID | Forever effect | Status |
|---|---|---|---|---|
| 250943 | Major Frenzy Potion | 1251940 | +80 attack power for 30 sec | [F] new |
| 250942 | Superior Frenzy Potion | 1251938 | +56 attack power for 30 sec | [F] new |
| 250955 | Potion of Beast Slaying | 1252559 | +180 attack power vs beasts, 5 min | [F] new |
| 9224 | Potion of Demon Slaying (Era: Elixir of Demonslaying) | 11406 | **+180** attack power vs demons (Era +265), 5 min | [F] re-tuned |
| 250953 | Dragonfire Potion | 1252554 | 280 fire in a cone plus a burn | [F] new |
| 250951 | Caustic Smog Potion | 1252525 | thrown nature cloud, 12 sec | [F] new |
| 13442 | Mighty Rage Potion | 17528 | rage and +60 Strength; now **Warrior and Druid** | [F] re-tuned |
| 13446 | Major Healing Potion | 17534 | 1313-2188 health (Era 1050-1750) | [F] re-tuned |
| 13444 | Major Mana Potion | 17531 | 1350-2250 mana | [F] unchanged |
| 13455 | Greater Stoneshield Potion | 17540 | +2000 armor, 2 min | [F] unchanged |
| 5634 / 20008 | Free Action / Living Action Potion | 6615 / 24364 | 30 sec / 5 sec immunity | [F] unchanged |
| 3387 | Limited Invulnerability Potion | 3169 | 6 sec physical immunity | [F] unchanged |
| 9030 | Restorative Potion | 11359 | removes one effect every 5 sec for 30 sec | [F] unchanged |
| 13462 | Purification Potion | 17550 | removes "one Curse or Bane", disease, poison | [F] text changed |
| 3386 | Potion of Poison Cleansing (Era: Elixir of Poison Resistance) | 26677 | cure, no aura | [F] renamed |
| 20520 / 12662 | Dark Rune / Demonic Rune | 27869 / 16666 | 900-1500 mana for 600-1000 health | [F] records unchanged |
| 8008 / 8007 | Mana Ruby / Mana Citrine | 10058 / 10057 | mage mana gems | [F] unchanged |
| 9421 / 19012 / 19013 | Major Healthstone ranks | 11732 / 23476 / 23477 | 9421 restores 1440 in Forever (Era 1200) | [F] |
| 7676 | Thistle Tea | 9512 | +100 energy | [F] unchanged |
| 14530 | Heavy Runecloth Bandage | 18610 | 2504 over 8 sec (Era 2000) | [F] re-tuned |
| 23684 | Crystal Infused Bandage | 30020 | 3130 over 10 sec, First Aid 225 | [F] new |
| 10646 | Goblin Sapper Charge | 13241 | 450-750 fire around you | [F] unchanged |
| 18641 / 15993 | Dense Dynamite / Thorium Grenade | 23063 / 19769 | explosives | [F] unchanged |

Sources: [Wowhead Forever tooltips](https://nether.wowhead.com/tooltip/item/250943?dataEnv=16&locale=0) against [Era tooltips](https://nether.wowhead.com/tooltip/item/13442?dataEnv=4&locale=0). Whether Major Frenzy shares the potion cooldown with Mighty Rage is unknown, and no source confirms where Dark or Demonic Runes drop in Forever. Engineering reportedly adds bomb satchels and SAF-T and EZ-Thro items usable while shapeshifted ([Mobalytics](https://mobalytics.gg/wow-forever/guides/engineering-profession-guide)) [G], with no IDs found.

### Protection potions became in-fight cooldowns

Greater Protection Potions keep their IDs and absorb (1950-3250) but last **2 minutes in Forever** against 1 hour in Classic Era ([Forever 13457](https://www.wowhead.com/forever/item=13457), [Classic 13457](https://www.wowhead.com/classic/item=13457)) [F]. Classic's habit of drinking one long before the pull is gone; the potion is now used during the fight, on the shared potion cooldown. For a tracker that makes bag count the useful signal and an "is the aura up" check before a pull nearly meaningless.

| Item ID | Greater Protection Potion | Aura spell ID |
|---|---|---|
| 13457 | Fire | 17543 |
| 13458 | Nature | 17546 |
| 13459 | Shadow | 17548 |
| 13456 | Frost | 17544 |
| 13461 | Arcane | 17549 |
| 13460 | Holy | 17545 |

Related records: Magic Resistance Potion 9036 (11364, +50 all resistances for 3 min), Juju Ember 12455 (16326, +15 fire resistance) and Juju Chill 12457 (16325), and Frozen Rune 22682 (29432), which still reads 1 hour in Forever ([Wowhead Forever 22682](https://nether.wowhead.com/tooltip/item/22682?dataEnv=16&locale=0)) [F as records].

## What each class and spec brings

The tables below are **defaults built by inference**. The item IDs are verified [F]; the assignment of items to specs combines Forever tooltips, search summaries of Forever guides and standard Classic practice. Where a Forever guide backs a pick, the notes say so. Cells list item IDs; aura and enchant IDs are in the catalogue tables above. "Grizzly + Mongoose" and similar pairs assume the two stack, which is the top open question.

Two patterns hold across specs. Flasks are the first item guides drop on a budget: one planner has an "Economy" tier without the flask ([wowforevertalent](https://wowforevertalent.com/raids/consumables/)) [G]. And inside Hyjal Summit and the Barrow Deeps a Natural flask competes with the Classic one for damage dealers, while in Onyxia's Lair the Classic flask wins because the Natural bonus is zone-limited ([wowforeverraid](https://wowforeverraid.com/news/natural-flasks-hyjal-raids)) [G].

### Physical damage dealers and tanks

| Spec | Flask | Elixirs and long buffs | Food | Weapon | In combat |
|---|---|---|---|---|---|
| Warrior, Fury / Arms | 13510 (optional); 274274 or 274275 in the Hyjal raids | 250351 Grizzly, 13452 Mongoose; 12451 Juju Power or 9206; 12460 Juju Might or 246948 | 13934 or 13932 (+40 AP); 250071 (+20 Str); 13928 (crit) | 18262 Elemental stone, or 12404 / 12643 | 250943 Major Frenzy or 13442 Mighty Rage; 13446 |
| Warrior, Protection | 13510 | 250329 Phalanx (or 13445 + 250335); 250351 and 13452 for threat | 250068 (+20 Sta) | 18262 or 12404 | 13455 Stoneshield, 13442, 13446, 3387 |
| Rogue (all trees) | as Fury | 13452 Mongoose; 250350 Ferocity or 250328 Cunning; 12460 or 246948 | 250072 (+20 Agi); 13928; 13934 | 8928 Instant Poison VI; 20844 Deadly V | 250943, 7676 Thistle Tea, 13446 |
| Hunter (all trees) | as Fury; 274273 for hit | 13452 or 250328 Cunning; 12460 Juju Might; 250341 Greater Mageblood | 250072; 13928; 13934 | 20748 or 20747 mana oil on the melee weapon | 250943, 13444, 20520 / 12662 |
| Druid, Feral cat | as Fury | 250351, 13452; 12451 or 9206; 12460 or 246948 | 250071; 13934; 13928 | 18262 (crit applies in form) | 13444 and runes for shifting; 13442 now usable |
| Druid, Feral bear | 13510 | 250329 Phalanx; 250351, 13452 for threat | 250068 | 18262 | 13442 Mighty Rage, 13455, 13446 |
| Shaman, Enhancement | as Fury | 250351, 13452; 12451 or 9206; 12460 or 246948; 250341 | 250071; 13934 | own imbue (Windfury enchants 283, 284, 525, 1669) | 13444, 20520 / 12662 |
| Paladin, Retribution | as Fury | 250351; 12451 or 9206; 12460 or 246948; 250341 | 250071; 13934 | 18262, or 12404 / 12643 | 13444, runes |
| Paladin, Protection | 13510 | 250329 Phalanx; 13454 Greater Arcane for threat; 250341 | 250068 | 20750 or 20749 wizard oil | 13444, 13455, 5634 Free Action |

Notes on the evidence. RankedBoost's Forever page is summarised as recommending Flask of the Titans plus Elixir of the Grizzly for Strength melee, Mongoose for Agility melee and Hunters, Swiftstrike Steak for Hunters, and Mighty Rage for rage users; it also says Elixir of Ferocity replaces Mongoose rather than stacking with it ([RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)) [G]. Elixir of the Phalanx as the tank elixir comes from a Phase 1 checklist ([wowhandbook](https://wowhandbook.com/news/wow-forever-phase-1-raid-consumables/)) [G]; it folds Classic's Fortitude and Superior Defense pair into one item. Method's Forever Protection Paladin guide favours Free Action Potion and mentions datamined new elixirs that could add to what stacks ([Method](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)) [G]. Winterfall and Distilled Firewater give melee attack power only by their tooltip text, so Hunters get nothing from them [F]. Mighty Rage's class line reading "Warrior, Druid" in Forever is verified ([Wowhead Forever 13442](https://nether.wowhead.com/tooltip/item/13442?dataEnv=16&locale=0)) [F]. Everything else in the table, including Protection Paladin's spell-power threat kit, is Classic practice carried over [I]. Blasted Lands buffs (8410, 8412), Rumsey Rum Black Label 21151, Scrolls IV and Gift of Arthas 9088 remain valid optional extras as records, with obtainability unchecked.

### Casters and healers

| Spec | Flask | Elixirs | Food | Weapon | In combat |
|---|---|---|---|---|---|
| Mage, Fire | 13512 | 13454 Greater Arcane; 250337 Owl; 6373 Fire Power (+10 only). Not 21546 | 13931 Nightfin Soup | 20750 or 20749, plus Scroll 277500 Greater Flame | 13444, 8008 Mana Ruby, 12662 / 20520 |
| Mage, Frost / Arcane | 13512 | 13454; 17708 Frost Power; 250337 | 13931 | 20750 or 20749, plus Scroll 277501 Greater Frost | as Fire |
| Warlock, Destruction / Affliction / Demonology | 13512 | 13454; 9264 Shadow Power; 250337 Owl | 13931 | 20750 or 20749 | 13444, runes, healthstone |
| Priest, Shadow | 13512 | 13454; 9264; 250341 Greater Mageblood | 13931 | 20750 or 20749 | 13444, runes |
| Druid, Balance | 13512 | 13454; 250343 Nature Power; 250337 | 13931 | 20750 or 20749 | 13444, runes |
| Shaman, Elemental | 13512 | 13454; 250343 Nature Power; 250341 | 13931 | 20750 or 20749 (in place of an imbue) | 13444, runes |
| Priest, Holy / Discipline | 13511 | 250333 Greater Cleric's; 250341; 250338 Sages or 250348 Whale | Sage's Tea (no ID) | 20748 or 20747 mana oil | 13444, 20520 / 12662 |
| Druid, Restoration | 13511; 274274 over 274276 in the Hyjal raids | 250333; 250341; 250338 or 250348 | Sage's Tea | 20747 Lesser Mana Oil or 20748 | 13444, runes |
| Shaman, Restoration | 13511 | 250333; 250341 | Sage's Tea or Peace Tea | 20748 | 13444, runes |
| Paladin, Holy | 13511 | 250333; 250341; 250337 Owl | Sage's Tea | 20748, or 20749 for the crit | 13444, runes |

Notes on the evidence. Wowhead's Destruction Warlock guide lists Flask of Supreme Power, Greater Arcane Elixir, Elixir of Shadow Power, Elixir of the Owl, Baked Salmon or Lobster Stew, and Wizard Oil; its Affliction guide picks the Owl because Intellect beats Spirit for Warlocks ([Wowhead Destruction](https://www.wowhead.com/forever/guide/classes/warlock/destruction/enchants-consumables-pve-dps), [Wowhead Affliction](https://www.wowhead.com/forever/guide/classes/warlock/affliction/enchants-consumables-pve-dps)) [G]. Wowhead's Restoration Druid guide names Flask of Distilled Wisdom as the top raid flask, prefers Lesser Mana Oil over Wizard Oil, values the crit Natural flask above the haste one and names Sage's Tea ([Wowhead Resto Druid](https://www.wowhead.com/forever/guide/classes/druid/restoration/enchants-consumables-pve-dps)) [G]. Its Restoration Shaman guide names the Cleric's Elixirs, Brilliant Mana Oil and "Sage's Tea or Peace Tea" ([Wowhead Resto Shaman](https://www.wowhead.com/forever/guide/classes/shaman/restoration/enchants-consumables-pve-healer)) [G]. A fan planner gives the healer kit as Distilled Wisdom, Greater Cleric's, Greater Mageblood, Major Mana Potions, Dark Runes, Brilliant Mana Oil and Sage's Tea ([wowforevertalent](https://wowforevertalent.com/raids/consumables/)) [G]. For Fire Mage, one fan list adds Elixir of Fire Power, Cunning and Sages, while another points out Fire Power is only +10 against Greater Arcane's +35 ([zockify](https://www.zockify.com/forever/mage/fire/), [Conquest Capped](https://conquestcapped.com/guides/wow-forever/wow-forever-fire-mage-enchants/)) [G]. Nightfin Soup as the caster food follows from its verified +22 spell damage [F], though guides name Lobster Stew and Baked Salmon, whose values are unknown. Elixir of Nature Power for Balance and Elemental, and the Shadow Priest and Holy Paladin rows, are inferences from tooltips [I].

### Class reagents and bag-count items

These are plain bag counts with no aura. The item records exist with the same names in both databases unless noted ([Wowhead Forever 17029](https://www.wowhead.com/forever/item=17029), [Forever 21177](https://nether.wowhead.com/tooltip/item/21177?dataEnv=16&locale=0)). Which spell consumes which reagent is Classic knowledge [I], and nobody confirmed that Forever's reworked classes still consume them.

| Class | Item IDs | Classic use |
|---|---|---|
| Warlock | 6265 Soul Shard; 5565 Infernal Stone; 16583 Demonic Figurine | healthstones, soulstones, summons; Inferno; Ritual of Doom |
| Priest | 17029 Sacred Candle; 17028 Holy Candle (Era only checked); 17056 Light Feather | group buffs; Levitate |
| Mage | 17020 Arcane Powder; 17032 Rune of Portals; 17031 Rune of Teleportation; 17056 Light Feather | Arcane Brilliance; portals; teleports; Slow Fall |
| Druid | 17026 Wild Thornroot; 17021 Wild Berries; 17038 Ironwood Seed; 17037 Hornbeam Seed (Era only checked) | Gift of the Wild; Rebirth |
| Shaman | 17030 Ankh; 17058 Fish Oil; 17057 Shiny Fish Scales (last two Era only checked) | Reincarnation; water spells |
| Paladin | 21177 Symbol of Kings; 17033 Symbol of Divinity | Greater Blessings; Divine Intervention |
| Rogue | 5140 Flash Powder; 5530 Blinding Powder; poisons; 7676 Thistle Tea | Vanish; Blind |
| Hunter | 12654 Doomshot; 18042 Thorium Headed Arrow; 15997 Thorium Shells; pet food such as 8952 (Era only checked) | ammunition; pet feeding |
| Everyone | 14530 or 23684 bandage; 19013 / 19012 / 9421 healthstone; 13446 | emergency healing |

Ammunition damage values were not captured, so the data should not rank arrows or bullets.

## What to bring to each raid

Hard information on the new raids is thin, and that is the finding. No source describes boss mechanics or damage schools for Barrow Deeps or Hyjal Summit, and one fan guide says outright that boss-by-boss advice needs live fight evidence ([theclick.gg](https://www.theclick.gg/?p=129818)) [G]. The module should ship raid profiles with a general kit and an empty, user-editable situational list.

| Raid | Size | Known situational items | Evidence |
|---|---|---|---|
| Onyxia's Lair | 40 | 13457 Greater Fire Protection Potion as the main raid consumable; fire resistance gear; Classic flask (Natural flasks give only +30 Stamina here); 12455 Juju Ember if obtainable | [G] for the potion; resistance numbers unsourced |
| Hyjal Summit | 20 | Natural flasks 274273-274276 work here; no school known | [F] flask zone text; mechanics unknown |
| Barrow Deeps | 10 | Natural flasks work here; no school known | [F] flask zone text; mechanics unknown |

For Onyxia, Blizzard is reported to tell players to build fire resistance without giving a number; one third-party guide suggests 150 or more for tanks ([wowforeverraid](https://wowforeverraid.com/raid-preparation), [wowhandbook](https://wowhandbook.com/news/wow-forever-phase-1-raid-consumables/)) [G, single source for the number]. Guides disagree on whether the Drakefire Amulet only has to sit in bags. Whether Onyxia's mechanics changed is unknown. The Onyxia Scale Cloak (15138) is a Blackwing Lair item for Shadow Flame and is not an Onyxia requirement ([Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/15138)) [E].

For the two Hyjal raids, one guide summary mentions a "nature-resistance flask". No such flask exists in the data that was read, so this is most likely a garbled reference to the Natural flasks; Greater Nature Protection Potion 13458 is a guess with no source behind it. Potion of Beast Slaying 250955 and Potion of Demon Slaying 9224 become relevant if bosses there are beasts or demons, which nobody has reported.

Classic Era's per-raid conventions stay useful as reference data for the day older raids return, with the warning that Blizzard has signalled changes to Molten Core. The sourced picture is one school per raid: fire for Molten Core, Onyxia and most of Blackwing Lair, with shadow added at Nefarian; nature for Zul'Gurub and both Ahn'Qiraj raids, with arcane at Skeram and shadow at C'Thun; frost, shadow and fire in Naxxramas ([Almar's Guides](https://almarsguides.com/wow/gettingstarted/classes/classic/warrior/consumables/tank/), [Sage Guide](https://www.sageguide.net/blackwing_lair), [Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/)) [E, search summaries]. Firm numbers exist only for Naxxramas: per night, 10 Greater Frost Protection for Sapphiron and Kel'Thuzad, 5 Greater Shadow Protection for Loatheb, 10 Greater Fire Protection for Faerlina and the Four Horsemen, and 20 Heavy Runecloth Bandages ([Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/)) [E]. Those quantities assumed 1-hour potions and do not carry over to Forever's 2-minute versions. The Classic raid instance IDs are Onyxia's Lair 249, Molten Core 409, Blackwing Lair 469, Zul'Gurub 309, Ruins of Ahn'Qiraj 509, Temple of Ahn'Qiraj 531 and Naxxramas 533 ([Readycheck Core_Boot.lua](https://github.com/Zac175/Readycheck/blob/HEAD/Readycheck/Core/Core_Boot.lua)) [E]. The instance IDs for Barrow Deeps and Hyjal Summit are unknown, and 249 for Forever's Onyxia is expected, not confirmed.

## The client is modern: APIs, secrets and addons to model

Forever runs the mainline client with Classic content. Blizzard's UI source for it is public on the `forever` branch of wow-ui-source, and it carries deprecation files up to 12.1.0, so the API level is the 12.1-era mainline API ([Blizzard_Deprecated.toc](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Deprecated/Blizzard_Deprecated.toc)) [F]. Buffomat reports that `WOW_PROJECT_ID` changed between builds (1 on beta, 18 on 1.60.1.70205) and detects Forever by the interface number being in the 16000 range ([KvEnv.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/KvLib/KvEnv.lua)) [F]. Everything in this section comes from the generated API documentation and from addon code, not from tests in a running client.

### Item counts, auras, weapon enchants and cooldowns

Item counts come from `C_Item.GetItemCount(itemInfo, includeBank, includeUses, includeReagentBank, includeAccountBank)`, with `ITEM_COUNT_CHANGED` and `BAG_UPDATE_DELAYED` as the refresh events ([ItemDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua)) [F]. The forever branch has no deprecation fallback for the global `GetItemCount`, and Readycheck carries its own wrapper, which suggests the global is absent [I]. `C_Item.GetItemSpell`, `GetItemInfoInstant` and `RequestLoadItemDataByID` are documented and give the pieces needed to verify a shipped ID against the client at runtime.

Auras come from `C_UnitAuras`: `GetAuraDataByIndex`, `GetPlayerAuraBySpellID`, `GetUnitAuras` and `AuraUtil.ForEachAura`, with remaining time as `expirationTime - GetTime()` ([UnitAuraDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitAuraDocumentation.lua)) [F]. `UnitAura`, `UnitBuff` and the old `GetWeaponEnchantInfo()` exist only as fallbacks behind the `loadDeprecationFallbacks` CVar, in files tagged for the "classic" game type while Forever's game type is "camelot" ([Deprecated_1_15_8.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Deprecated/Classic/Deprecated_1_15_8.lua)) [F]. Code should not call them.

Weapon enchants come from `C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot.MainHand | OffHand | Ranged)`, which returns a list of tables with `hasEnchant`, `enchantType` (None 0, Permanent 1, Temporary 2, Imbue 3), `timeLeft` in milliseconds, `charges`, `enchantID` and `enchantIconID` ([ItemDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua), [BuffFrame.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_BuffFrame/BuffFrame.lua)) [F]. One slot can return more than one entry, so the code loops the list. `C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)` is a second route whose documentation states "Imbue enchants take priority over temporary enchants" ([PaperDollInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/PaperDollInfoDocumentation.lua)) [F]. The refresh events are `WEAPON_ENCHANT_CHANGED` and `UNIT_INVENTORY_CHANGED`. The call gives only remaining time, so Pardona's Buff Reminder takes the highest value seen since application as the full duration ([Expiry.lua](https://github.com/Pardonas-addons/pardonas-buff-reminder/blob/HEAD/Modules/Expiry.lua)).

Cooldowns come from `C_Container.GetItemCooldown(itemID)` or `C_Item.GetItemCooldown(itemInfo)` ([ContainerDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua)) [F]. Because the shared cooldown categories for runes, healthstones and Frenzy potions are unverified, reading each item's cooldown at runtime beats hard-coding groups.

### Secret values decide when a check is allowed

The Forever client carries the full secret-value system: `issecretvalue`, `C_Secrets` and `C_RestrictedActions`. Aura calls and the `UNIT_AURA` event produce secret values "when combat, encounter, challenge mode, or PvP match addon restrictions are in effect", and individual spells can be flagged never or always secret ([SecretPredicatesDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SecretPredicatesDocumentation.lua)) [F]. Nothing in the documentation makes aura data secret merely for standing in a raid out of combat, so the player's own buffs should be readable between pulls [I]. `GetPlayerAuraBySpellID` is flagged `RequiresNonSecretAura` and simply returns nothing for a secret aura, so a nil in combat does not mean the buff is absent.

Working Forever addons follow one rule: read out of combat and outside any restriction, and treat unreadable as unknown. Buffomat returns "not readable" when `InCombatLockdown()` or a restriction is active, and warns that `IsAddOnRestrictionActive` still returns false while `ADDON_RESTRICTION_STATE_CHANGED` is being dispatched, so `GetAddOnRestrictionState` should be used and anything but `Inactive` treated as restricted ([KvEnv.lua](https://github.com/kvakvs-plays/Buffomat/blob/HEAD/Buffomat/Src/KvLib/KvEnv.lua)) [F]. `C_Secrets.GetSpellAuraSecrecy(spellID)` answers per aura whether a flask or food buff is `NeverSecret`, `AlwaysSecret` or `ContextuallySecret` ([SecretPredicateAPIDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SecretPredicateAPIDocumentation.lua)) [F].

The design that follows: snapshot consumable buffs on `READY_CHECK`, on `PLAYER_REGEN_ENABLED` and when a restriction returns to `Inactive`; during combat show the last snapshot with time counted down locally; keep three states per item (present, missing, unknown). The `READY_CHECK` payload (`initiatorName`, `readyCheckTimeLeft`) is flagged secret on communication-restricted maps such as raids, so it needs an `issecretvalue` guard before any comparison or formatting ([PartyInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/PartyInfoDocumentation.lua)) [F]. Item counts, item cooldowns, `GetInstanceInfo` and weapon-enchant calls carry no secret flags in the documentation, yet Buffomat and BuffTap guard weapon-enchant fields and cooldowns anyway. Reading other raid members' consumables is the least certain area: no source settles whether it is more restricted than reading the player's own, which argues for a personal tracker first.

### Spec, role and raid detection

The forever branch loads the specialization and talent UI under the "camelot" game type, and Blizzard's own Forever code calls `C_SpecializationInfo.GetSpecialization()` in 54 places and `GetSpecializationInfo()` in 35, while `GetTalentTabInfo` is not among its top 30 talent calls ([Blizzard_PlayerSpells.toc](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_PlayerSpells/Blizzard_PlayerSpells.toc), [SpecializationInfoDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpecializationInfoDocumentation.lua)) [F]. `GetSpecializationInfo` returns `specId, name, description, icon, role, primaryStat, pointsSpent, ...`, and the events are `PLAYER_SPECIALIZATION_CHANGED`, `ACTIVE_TALENT_GROUP_CHANGED` and `PLAYER_TALENT_UPDATE`. Presets can be keyed by `specId` with a class fallback, and `role` or `UnitGroupRolesAssigned("player")` gives tank, healer or damage defaults. How this API behaves with Forever's Classic-style point trees (what it returns at low level, or for a hybrid such as a bear with cat talents) was not tested. BuffTap ships a probe that registers each spec event under `pcall` and records which ones the client refuses ([SpecProbe.lua](https://github.com/Hitshade/BuffTap/blob/HEAD/addon/BuffTap/SpecProbe.lua)); copying that caution is cheap. Neither Buffomat nor Readycheck uses spec for consumables: one filters by class lists, the other by melee or caster.

Raid detection uses `GetInstanceInfo()`, whose 8th return is the instance ID and 5th is `maxPlayers` ([InstanceDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/InstanceDocumentation.lua)) [F]. Until the new raids' IDs are read in game, fall back to `instanceType == "raid"`. One existing pattern must not be copied: Readycheck limits raid reminders to 40-player raids by excluding `maxPlayers <= 20` ([Consumables_RaidReminders.lua](https://github.com/Zac175/Readycheck/blob/HEAD/Readycheck_Consumables/Consumables_RaidReminders.lua)), which on Forever would silence two of the three raids.

### Pricing a shopping list at the auction house

Pricing is one search per item with the auction house open: `C_AuctionHouse.SendSearchQuery(C_AuctionHouse.MakeItemKey(itemID), sorts, separateOwnerItems)`, wait for `COMMODITY_SEARCH_RESULTS_UPDATED(itemID)`, then read rows with `GetNumCommoditySearchResults` and `GetCommoditySearchResultInfo(itemID, index)`, which give `unitPrice` and `quantity` ([AuctionHouseDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua)) [F]. Searches are limited to 100 per minute and the client sends one request at a time; upgrade-scout, a 16001 addon, keeps a single pending request and sends the next only when `IsThrottledMessageSystemReady()` is true or `AUCTION_HOUSE_THROTTLED_SYSTEM_READY` fires ([Scanner.lua](https://github.com/dibenkobit/upgrade-scout/blob/HEAD/UpgradeScout/Scanner.lua)) [F]. Buying runs `StartCommoditiesPurchase`, then `COMMODITY_PRICE_UPDATED`, then `ConfirmCommoditiesPurchase` on a click, which matches this project's existing notes. To price N of an item correctly, walk rows from the cheapest and sum `unitPrice * min(quantity, remaining)`, because the first row understates a large restock. Cache prices with a timestamp so the list shows a last-known cost away from the auction house. Which Forever consumables are commodities and which are plain items is unconfirmed; non-commodities need `ITEM_SEARCH_RESULTS_UPDATED`. Bind-on-pickup consumables (Natural flasks reportedly, Juju Power, Blessed Sunfruit) can never be priced.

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

The shared data model has two layers: a catalogue keyed by item ID (category, aura spell IDs or enchant IDs, class filter) and a per-character list of item ID to wanted amount. Addons with no licence file are all rights reserved by default, so their ideas can be modelled but their code and tables should not be copied; the IDs in this report are facts checked against Wowhead and Blizzard sources and can be retyped. No Forever addon found has per-spec, per-raid presets with a quantity per raid night. ConsumesManager comes closest, and its presets are for Turtle WoW. That gap is the opening for this module.

For this project the pieces already exist. Stash's read-only exports supply bag, bank and alt counts, so the module adds only "wanted per raid night" and a shortfall. Sixty's habit of checking an item ID's name before trusting it fits a game whose tables still move between builds: Buffomat notes a spell shared by two scrolls in build 70862, and BuffTap re-reviewed its mappings across three builds. Wowhead's tooltip endpoint with `dataEnv=16` validates a Forever ID list from a script without a browser ([example](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0)).

## Open questions to check in game

| Question | Why it matters | How to check |
|---|---|---|
| Do Grizzly, Mongoose, Greater Strength or Juju Power, and Ferocity stack? Does Phalanx overwrite Greater Defense and Greater Fortitude? | decides every melee and tank default | drink pairs, list auras |
| Do the Owl, Sages and the Whale exclude each other, and does Greater Mageblood stack with Mageblood Elixir? | caster and healer defaults | same |
| Well Fed aura ID per food | Buffomat's IDs are one source; tooltips show only eating spells | eat each food, dump `C_UnitAuras` |
| Do Natural flask hit and crit apply to spells? Are the bonuses 2%? Are the flasks bind on pickup and where do recipes come from? | flask choice in two of three raids; pricing | character sheet inside the Barrow Deeps |
| Can a Scroll of Imbue and a weapon oil sit on one weapon? | Mage weapon check logic | apply both, read `C_Item.GetWeaponEnchantInfo` |
| Instance IDs and `maxPlayers` for Barrow Deeps and Hyjal Summit; is Onyxia still 249? | raid profiles | `GetInstanceInfo()` inside each raid |
| Boss damage schools in Barrow Deeps and Hyjal Summit; did Onyxia change? | situational lists | first raid week |
| Are flask, elixir and food auras secret between pulls inside a raid? Is the raid map itself addon-restricted? | whether the tracker can read anything in a raid | `C_Secrets.GetSpellAuraSecrecy`, `GetAddOnRestrictionState` |
| What does `C_SpecializationInfo.GetSpecialization()` return for hybrid and low-level characters? Do `GetTalentTabInfo` or the global `GetItemCount` exist? | spec presets; compatibility | run the calls under `pcall` |
| Are Dark and Demonic Runes, Jujus, Blasted Lands buffs, Zanza, Brilliant oils, Dirge's and Elemental Sharpening Stone obtainable? | whether to list them by default | auction house, vendors, quests |
| Which items share cooldowns: Frenzy with Mighty Rage, runes with healthstones? | cooldown display | use one, read the other's cooldown |
| Item IDs and effects for Sage's Tea, Peace Tea, Lobster Stew, Baked Salmon; is there any +40 fire elixir? | healer and caster food; Fire lists | item links in game |
| Do reagents (candles, Symbol of Kings, Ankh, powders) and ammunition still get consumed? | reagent checklist | cast and watch bags |
| Per-rank pairing of poison and imbue enchant IDs; do enchants 2684 and 2685 exist on Forever? | exact weapon checks | apply each, read `enchantID` |
| Which consumables are auction house commodities? Do prices use copper? | pricing path | search each at the auction house |
| Buff and debuff caps; Might of Stormwind's spell ID; Fengus' Ferocity's Forever effect | only if world buffs are shown outside raids | aura dump |

## Conclusion

The research set out to build a per-spec shopping list and found a different problem underneath: the list is the least stable part. IDs, API signatures and enchant tables are solid because they come from client data; the raid kit sitting on them is pre-raid theory from guides that disagree, in a game hotfixed twice in its first three weeks. That reverses the usual build order for this kind of addon. The catalogue (item ID to aura or enchant ID, with exclusivity left to the game) is worth shipping carefully, while presets should be thin, editable and marked as defaults, with the stacking question answered by observing auras rather than by encoding rules.

Forever also changes what a consumable tracker is for. With world buffs dead in raids, protection potions cut to 2 minutes and combat reads blocked by secret values, the Classic "is everything up before the pull" check loses value. What remains reliably knowable is stock: what is in bags and bank, what a raid night needs, what it costs. A module built around counts and shortfalls, with aura and weapon checks as a between-pulls bonus, matches both what the client lets an addon see and the niche no Forever addon yet fills. The first raid week from 9 December 2026 answers most of the open questions with a handful of aura dumps, so the data file should be written to be corrected.
