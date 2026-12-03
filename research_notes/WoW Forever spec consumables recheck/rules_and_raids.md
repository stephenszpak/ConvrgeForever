# WoW Forever rules and raids: recheck against primary text (3 December 2026)

**Method.** `WebFetch` could not resolve worldofwarcraft.blizzard.com or warcraft.wiki.gg in this session, but `curl` through the session proxy could reach Blizzard news, the Blizzard forums (Discourse JSON), Wowhead's tooltip service, RankedBoost and wago.tools. warcraft.wiki.gg answered every page with a wiki.gg "Blocked" bot page, so **no wiki page was read**. method.gg's raid URL returned 404. kami-labs.fr was refused by the proxy. icy-veins.com was skipped as instructed.

Primary sources read in full:
- Blizzard news "World of Warcraft: Forever Raid Overview—Locations, Raid Sizes, and Attunement" (20 October 2026): https://worldofwarcraft.blizzard.com/en-us/news/24303009
- Blizzard forum hotfix thread by Kaivax, which holds every Forever hotfix from 5 November to 1 December 2026 (post 1 last edited 1 Dec 22:27 UTC): https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040 (Blizzard's news mirror: https://worldofwarcraft.blizzard.com/en-us/news/24315281)
- Blizzard forum "WoW Forever Beta Development Notes – Updated November 2" by Kaivax (posts dated 24 Sep to 4 Nov 2026): https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696
- Wowhead tooltip service with `dataEnv=16`, which serves Forever data (it differs from the Classic tooltip for the same ID, e.g. Rallying Cry adds "+80 spell damage" and protection potions say "Lasts 2 min"). Example: https://nether.wowhead.com/tooltip/spell/22888?dataEnv=16&locale=0. These are game-data text (datamined), not Blizzard announcements.
- wago.tools DB2 `Map` table for live build 1.60.1.71139: https://wago.tools/db2/Map?build=1.60.1.71139

Labels: **CONFIRMED** (primary text quoted), **CORRECTED** (primary text says otherwise), **UNCONFIRMED** (no primary text found or the page was not readable).

## Raid lineup, sizes, boss counts, dates, attunement, abilities, fire resistance, instance IDs

### Takeaway
Blizzard's 20 October raid overview confirms the three raids, their sizes (10/20/40), the 9 December unlock, the boss counts for Barrow Deeps (8) and Hyjal Summit (13), and the Drakefire Amulet; it says players "should build their fire resistance" for Onyxia but gives no number. No boss abilities or damage schools are published for Barrow Deeps or Hyjal Summit. Onyxia's Lair is still map ID 249 (max 40) in the live client's Map table; Barrow Deeps and Hyjal Summit have no entry there yet, so their instance IDs are unknown.

### Cited Findings
- **CONFIRMED** unlock date and level: "On December 9, level 60 players can put their preparation, teamwork, and mastery of their classes to the test in three raids: Barrow Deeps, Hyjal Summit, and Onyxia's Lair." — [Blizzard raid overview, 20 Oct 2026](https://worldofwarcraft.blizzard.com/en-us/news/24303009)
- **CONFIRMED** Barrow Deeps: "Location: Within Mount Hyjal, with multiple entrances connected through Mount Hyjal, Winterspring, and Blackmaw Hold Level: 60 Raid Size: 10 players" and "Inside, 10-player groups will face eight bosses as they explore the prison's depths." Lore: "The prison once held Illidan Stormrage for 10,000 years". — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)
- **CONFIRMED** Hyjal Summit: "Raid Size: 20 players" and "Hyjal Summit features 13 bosses and begins with a battle against an ancient guardian. From there, raid groups can choose from multiple paths across the mountain". — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)
- **CONFIRMED** Onyxia's Lair: "Location: Dustwallow Marsh Level: 60 Raid Size: 40 players". — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)
- **CONFIRMED, no number** fire resistance for Onyxia: "Onyxia's three-phase encounter turns up the heat with powerful fire attacks that can punish an unprepared raid. Players should build their fire resistance before entering, then be ready to reposition and work together as the battle shifts around them." No target value is given. — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009). The "150+ for tanks" figure in the earlier report remains a single third-party suggestion (wowforeverraid / wowhandbook, not re-read).
- **CONFIRMED** attunement: "Onyxia's Lair requires each member of the raid to carry the Drakefire Amulet to enter" and "each player will need to earn the Drakefire Amulet through a faction-specific attunement questline". Alliance chain: "Dragonkin Menace" (Burning Steppes) → six "The True Masters" quests → Blackrock Depths ("Marshal Windsor", "A Crumpled Up Note", "A Shred of Hope", "Jail Break!") → "Stormwind Rendezvous", "The Great Masquerade" → "The Dragon's Eye" → "Drakefire Amulet" (Blood of the Black Dragon Champion from General Drakkisath, Upper Blackrock Spire). Horde begins with "Blood and Thunder" from Warlord Goretooth in Kargath, then "Warlord's Command" (Lower Blackrock Spire), Eitrigg and Thrall, "For the Horde!" (Rend Blackhand). — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009). "Carry" supports the reading that the amulet only has to be in bags, though the post does not say "bags" explicitly.
- **CONFIRMED** (non-raid-overview) that raid preparation is a design theme: the 10 November hotfix moved Enhancement Shaman changes forward "because it has significant implications for gearing in the upcoming raid". — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **UNCONFIRMED** boss names, abilities and damage schools for Barrow Deeps and Hyjal Summit: none appear in the Blizzard overview or in any hotfix. The only ability text is Onyxia's "powerful fire attacks" and "three-phase encounter". — [Blizzard raid overview](https://worldofwarcraft.blizzard.com/en-us/news/24303009)
- **CONFIRMED (game data)** Onyxia's Lair instance: row `249,OnyxiaLairInstance,"Onyxia's Lair"`, InstanceType 2 (raid), MaxPlayers 40 in the Map table of live build 1.60.1.71139. — [wago.tools Map, build 1.60.1.71139](https://wago.tools/db2/Map?build=1.60.1.71139)
- **UNCONFIRMED** Barrow Deeps and Hyjal Summit instance IDs: the live Map table (78 rows) has no row named Barrow Deeps or Hyjal Summit. Related new rows that are **not** the raids: 2974 "Blackmaw Hold" (InstanceType 1, a dungeon; also an entrance zone for Barrow Deeps), 2995 "Hyjal Crater" (InstanceType 0, open world), 2817 "Starfall Barrow Den" (InstanceType 1). The raid rows are probably withheld or encrypted until 9 December. wago.tools has no `JournalInstance` table for this build ("Table not found."). — [wago.tools Map](https://wago.tools/db2/Map?build=1.60.1.71139), [wago.tools JournalInstance](https://wago.tools/db2/JournalInstance?build=1.60.1.71139)
- Game data also lists the Classic raids with their Classic IDs and sizes: Molten Core 409 (40), Blackwing Lair 469 (40), Zul'Gurub 309 (20), Ruins of Ahn'Qiraj 509 (20), Ahn'Qiraj Temple 531 (40), Naxxramas 533 (40), plus Season of Discovery-era rows such as 2789 The Tainted Scar and 2791 Storm Cliffs. Presence in the table does not mean they are playable. — [wago.tools Map](https://wago.tools/db2/Map?build=1.60.1.71139)
- Live Forever builds listed by wago.tools run from 1.60.1.70790 to **1.60.1.71139** (the latest). — [wago.tools builds](https://wago.tools/builds)
- Third party: RankedBoost's raid table lists Onyxia's Lair 40 players/1 boss, Hyjal Summit 20/13, Barrow Deeps 10/8 for 9 December, weekly reset, and Molten Core, Blackwing Lair, Ruins of Ahn'Qiraj and Ahn'Qiraj Temple as "Not dated yet". — [RankedBoost raids](https://rankedboost.com/world-of-warcraft/forever/raids/). Blizzard's overview does not mention any of those four raids.

### Inferences
- A raid profile can key Onyxia on instance ID 249 with confidence; for Barrow Deeps and Hyjal Summit the module must learn the ID in game (`GetInstanceInfo()`) or match by name until the Map rows appear in a post-unlock build.
- Fire resistance for Onyxia is officially asked for, so a fire resistance line belongs in the Onyxia profile, but any threshold the module shows must be labelled as a community suggestion.

### Gaps
- warcraft.wiki.gg pages (Barrow Deeps, Hyjal Summit, Patch 1.60, 1.60.1) could not be read: wiki.gg serves a bot-block page to scripts. Method has no reachable raid guide URL (404).
- Boss names, abilities and schools for the two new raids; whether Onyxia's encounter changed beyond "three-phase" and "fire attacks".
- Lockout and reset details are not in the Blizzard overview text that was read.

## World buffs in raids: wording, date, affected buffs, Might of Stormwind, Fengus' Ferocity

### Takeaway
Blizzard's own hotfix text says world buffs "will still fall off when entering raid instances" (23 November). Forever's game data adds "No effect while in a raid instance." to 14 Classic world-buff spells (Rallying Cry, Warchief's Blessing, Songflower, the three Dire Maul buffs, eight Sayge fortunes); Spirit of Zandalar has no such line. The "16 flagged buffs" figure and an official list were not found in any Blizzard text. Fengus' Ferocity on Forever gives attack power **and** spell power (+200 AP, up to +115 spell damage/healing); the 23 November hotfix fixed it "granting twice as much Spell Power as intended".

### Cited Findings
- **CONFIRMED (Blizzard wording, 23 Nov 2026)**: "Fixed an issue where World Buffs would fall off when changing areas. They will still fall off when entering raid instances." — [Blizzard hotfix thread, November 23 entry](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CORRECTED date**: the search summary that called this a 1 December change was wrong. In the thread the line sits under "November 23, 2026" (post 15, created 24 Nov 02:06 UTC); the 1 December entry does not contain it. — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** Fengus' fix, 23 Nov: "Fixed an issue where Fengus' Ferocity was granting twice as much Spell Power as intended." and "Fixed an issue where Darkmoon Faire buffs were granting twice as much power as intended." — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED (game data)** Fengus' Ferocity (22817) on Forever: "Attack power increased by 200 and spell damage and healing increased by up to 115. No effect while in a raid instance." So it is still +200 AP; spell power was added. This **corrects** the report's inference that Fengus' "is no longer Classic's +200 attack power". Whether 115 is the post-fix value is not stated. — [Wowhead Forever tooltip 22817](https://nether.wowhead.com/tooltip/spell/22817?dataEnv=16&locale=0)
- **CONFIRMED (game data)** these spells carry "No effect while in a raid instance." on Forever: Rallying Cry of the Dragonslayer 22888 ("Increases critical chance of spells and attacks by 10%, increases Attack Power by 140, and increases spell damage and healing by up to 80. Lasts 2 hrs."), Warchief's Blessing 16609 ("Increases hitpoints by 300. 15% haste to all spells and attacks. 10 mana regen every 5 seconds."), Songflower Serenade 15366, Mol'dar's Moxie 22818, Fengus' Ferocity 22817, Slip'kik's Savvy 22820, and Sayge's Dark Fortunes 23735, 23736, 23737, 23738, 23766, 23767, 23768, 23769 (14 spells). — [22888](https://nether.wowhead.com/tooltip/spell/22888?dataEnv=16&locale=0), [16609](https://nether.wowhead.com/tooltip/spell/16609?dataEnv=16&locale=0), [15366](https://nether.wowhead.com/tooltip/spell/15366?dataEnv=16&locale=0), [22818](https://nether.wowhead.com/tooltip/spell/22818?dataEnv=16&locale=0), [22820](https://nether.wowhead.com/tooltip/spell/22820?dataEnv=16&locale=0), [23768](https://nether.wowhead.com/tooltip/spell/23768?dataEnv=16&locale=0)
- **CORRECTED** Spirit of Zandalar (24425) has **no** raid line on Forever ("Increases movement speed by 10% and all stats by 15% for 2 hours."); neither do the second copies 355363 (Rallying Cry), 355366 (Warchief's Blessing) and 355365 (Spirit of Zandalar). The report listed Spirit of Zandalar among the flagged buffs; that is not supported by game data. — [24425](https://nether.wowhead.com/tooltip/spell/24425?dataEnv=16&locale=0), [355363](https://nether.wowhead.com/tooltip/spell/355363?dataEnv=16&locale=0)
- **CONFIRMED** Might of Stormwind exists, from Blizzard text (17 Nov 2026): "Might of Stormwind and Warchief's Blessing should now always correctly cancel on death." and "Might of Stormwind and Warchief's Blessing are no longer applied to non-players." — [Blizzard hotfix thread, November 17 entry](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- Third party: RankedBoost (updated 26 Nov) calls Might of Stormwind "An Alliance twin of Warchief's Blessing with the same bonuses. +300 maximum health, +15% attack and casting speed and 10 mana every 5 sec" and says "Blizzard has not said how Alliance players get it"; it marks raids "does not work" and dungeons/battlegrounds "not confirmed" for each world buff. — [RankedBoost world buffs](https://rankedboost.com/world-of-warcraft/forever/buffs/world-buffs/)
- **UNCONFIRMED** "16 buffs flagged": no Blizzard post with such a list was found; the hotfix thread has no list. Counting game data: 14 flagged Classic spells + Might of Stormwind (ID unknown) = 15 known. The 16th, if it exists, is unidentified.
- **UNCONFIRMED** battlegrounds: no Blizzard text read says world buffs fail in battlegrounds; the tooltips say only "raid instance". — sources above.
- **UNCONFIRMED** original announcement date: a player thread "World buffs are gone ! (In Raids)" dates from 15 September 2026 and has no Blizzard reply. — [Blizzard forums thread](https://us.forums.blizzard.com/en/wow/t/world-buffs-are-gone-in-raids/2350031)
- Related Blizzard rule (Skyborne racials, 27 Oct): "Charged persists through death, and is removed upon entering a raid." and "Attuned persists through death, and is removed upon entering a raid." — [Beta Development Notes, post 8](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)

### Inferences
- Two mechanisms coexist: the aura is removed on raid entry (hotfix text) and the spell is inert in raids anyway (tooltip). Either way a raid tracker should ignore these buffs.
- Might of Stormwind's spell ID could not be retrieved; Wowhead's Forever search returned nothing to scripts.

### Gaps
- Might of Stormwind spell ID and how Alliance players earn it.
- Whether the Rallying Cry/Warchief's/Zandalar 3553xx copies are used on Forever.
- Whether Sayge's "Dark Fortune" and DM buffs work in dungeons and battlegrounds.

## Consumable stacking, potion cooldown groups, protection potions, new consumables, profession changes

### Takeaway
No Blizzard post on elixir categories or flask + elixir stacking was found. Game data confirms the flask rule ("one flask at a time", persists through death). Blizzard text confirms a "Combat Potion cooldown" category exists. Game data confirms **Greater Protection Potions last 2 minutes on Forever** (1 hour in Classic Era). Hotfixes renamed "Elixir of Greater Firepower" to "Elixir of Holy Power", raised healing from potions, food and bandages by 25%, and made Rogue poisons temporarily bind on pickup.

### Cited Findings
- **CONFIRMED (game data)** flasks: Flask of the Titans 13510 "Increases the player's maximum health by 1200 for 2 hrs. You can only have the effect of one flask at a time. This effect persists through death."; Flask of Supreme Power 13512 "+150 ... for 2 hrs" same rule; Flask of Chromatic Resistance 13513 "resistance to all schools of magic by 25 for 2 hrs". — [13510](https://nether.wowhead.com/tooltip/item/13510?dataEnv=16&locale=0), [13512](https://nether.wowhead.com/tooltip/item/13512?dataEnv=16&locale=0), [13513](https://nether.wowhead.com/tooltip/item/13513?dataEnv=16&locale=0)
- **UNCONFIRMED** elixir categories / battle-guardian slots / flask + elixir: no Blizzard statement found in the hotfix thread or development notes. Elixir tooltips carry no category text: Elixir of the Mongoose 13452 "Increases Agility by 25 and chance to get a critical hit by 2%. Lasts for 30 min."; Greater Arcane Elixir 13454 "spell damage by up to 35 for 1 hour"; Elixir of Greater Strength 9206 "Strength by 25 for 1 hour". — [13452](https://nether.wowhead.com/tooltip/item/13452?dataEnv=16&locale=0), [13454](https://nether.wowhead.com/tooltip/item/13454?dataEnv=16&locale=0), [9206](https://nether.wowhead.com/tooltip/item/9206?dataEnv=16&locale=0)
- **CONFIRMED** named potion cooldown category (Blizzard, 26 Oct): "Draught of Predatory Senses is now a Potion, on the Combat Potion cooldown, and had its duration reduced to fit within this design space." Same post: "Scrolls now incur a global cooldown when used." — [Beta Development Notes, post 7](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)
- **CONFIRMED (game data)** 2-minute cooldowns on Forever: Greater Fire Protection Potion, Major Mana Potion 13444, Limited Invulnerability Potion 3387, Mighty Rage Potion 13442, Dark Rune 20520, Demonic Rune 12662 all show "(2 Min Cooldown)". Which share a category is not shown. Dark Rune and Demonic Rune exist ("Restores 900 to 1500 mana at the cost of 600 to 1000 life"; Demonic Rune "Binds when picked up"). — [13444](https://nether.wowhead.com/tooltip/item/13444?dataEnv=16&locale=0), [3387](https://nether.wowhead.com/tooltip/item/3387?dataEnv=16&locale=0), [20520](https://nether.wowhead.com/tooltip/item/20520?dataEnv=16&locale=0), [12662](https://nether.wowhead.com/tooltip/item/12662?dataEnv=16&locale=0)
- **CONFIRMED change (game data)** protection potions: Greater Fire Protection Potion 13457 on Forever "Absorbs 1950 to 3250 fire damage. Lasts 2 min. (2 Min Cooldown)"; the Classic Era tooltip for the same ID says "Lasts 1 hour." Same 2-minute duration on Greater Frost 13456, Nature 13458, Shadow 13459, Arcane 13461 and the lesser Fire Protection Potion 6049 ("Absorbs 975 to 1625 fire damage. Lasts 2 min."). — [Forever 13457](https://nether.wowhead.com/tooltip/item/13457?dataEnv=16&locale=0), [Classic 13457](https://nether.wowhead.com/classic/tooltip/item/13457), [13456](https://nether.wowhead.com/tooltip/item/13456?dataEnv=16&locale=0), [6049](https://nether.wowhead.com/tooltip/item/6049?dataEnv=16&locale=0)
- **CONFIRMED** 1 Dec: "Health granted by bandages, food, and healing potions (including rejuvenation and discolored potions) increased by 25%." and "Mana gained from drinks increased by 25%." — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** 25 Nov (a search summary had placed it under 1 Dec; the thread puts it under November 25): "All Rogue Poisons and Blinding Powder are temporarily bind-on-pickup, while we work to fix a bug." — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** Alchemy, 17 Nov: "Corrected the name of 'Recipe: Elixir of Greater Firepower' to 'Recipe: Elixir of Holy Power', and the elixir's aura is now called 'Holy Power'." and "Minor Arcane Elixir sell value reduced to 5 copper". — [Blizzard hotfix thread, November 17](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** Engineering, 17 Nov: "Iron Grenades vendor price reduced to 1 silver 25 copper (was 5 silver)." "Swiftstrike Shot and Swiftfeather Arrow are no longer Bind-on-Pickup." with the note "These are not available until raids unlock". — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** Cooking: 23 Nov "Boiled Clams, Clam Chowder, Goblin Deviled Clams, Giant Clam Scorcho, Undermine Clam Chowder, and Clam Linguine each now offer the correct Well Fed bonuses and have been recategorized ... under 'Stamina Food'." and "Murloc Fin Soup has had its recovery and Well-Fed amounts increased to the next tier"; 1 Dec "Pincer Bites and Skywall Souffle now require Mild Spices"; 17 Nov "Journeyman Campfire Kit now requires Cooking 90 to place". — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- **CONFIRMED** Enchanting, 17 Nov: "Enchant Boots - Lesser Spirit and Enchant Bracer - Lesser Spirit now correctly give their stated bonus to Spirit (was Resist All)." — same thread
- **CONFIRMED** 1 Dec: "Squall-breaker's Potion can now be deleted." (a Forever item; effect unknown). — same thread
- **CONFIRMED** Cooldown Manager (Blizzard, 8 Oct): "All classes, racial abilities, and trinkets are now supported. Developers' notes: Additional support for consumables will come in a later patch." — [Beta Development Notes, post 5](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)
- **CONFIRMED** raid-wide class buffs (Blizzard dev notes): "Trueshot Aura is now Raid wide.", "Battle Shout is now Raid wide.", "Grace of Air Totem, Strength of Earth Totem, Windfury Totem, and Flametongue Totem are now Raid wide.", "Moonkin Aura ... Raid wide", "Leader of the Pack ... Raid wide"; "Tranquil Air Totem, Windfury Totem, and Grace of Air Totem no longer stack together even if used by different Shamans in the same group." — [Beta Development Notes](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)
- **UNCONFIRMED** official patch notes listing new consumables (Natural flasks, Elixir of the Phalanx, Scroll of Imbue, new foods): not found in the hotfix thread or dev notes; the Patch 1.60/1.60.1 wiki pages could not be read.

### Inferences
- Protection potions are now short combat potions on the 2-minute cooldown, so per-raid quantities must be per pull, not per night.
- "Combat Potion cooldown" implies at least one other potion cooldown category exists, but none is named in the text read.
- The Elixir of Holy Power rename matters for any list built from Classic names ("Greater Firepower" in Classic is a fire elixir; on Forever that recipe name is gone).

### Gaps
- Buff/debuff caps, elixir exclusivity rules, which items share the combat potion cooldown with runes or healthstones: no Blizzard or game-data text found.

## Buff and debuff caps on Forever

### Takeaway
No source states Forever's buff or debuff cap. Nothing in the hotfix thread or the development notes mentions one.

### Cited Findings
- No mention of a buff or debuff limit was found in the full hotfix thread (5 Nov to 1 Dec) or the development notes. — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040), [Beta Development Notes](https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes-%E2%80%93-updated-november-2/2360696)

### Inferences
- Keep the earlier position: assume Classic Era values (32 buffs, 16 debuffs) only as a guess and check in game.

### Gaps
- Primary source for caps. Still unconfirmed.

## Blizzard hotfixes from 23 November 2026 onward that touched consumables

### Takeaway
Three hotfix entries fall in the window (23 Nov, 25 Nov, 1 Dec). Consumable-relevant items: world buffs survive zone changes but not raid entry, Fengus'/Darkmoon double power fixed, clam foods' Well Fed fixed, Murloc Fin Soup buffed (23 Nov); Rogue poisons and Blinding Powder temporarily bind on pickup (25 Nov); 25% more from healing potions, food, bandages and drinks, two cooking reagent changes, SAF-T pattern fixes (1 Dec). Nothing about flasks, elixirs or protection potions.

### Cited Findings
- Thread contains entries dated November 5, 6, 9, 10, 11, 13, 16, 17, 19, 20, 23, 25 and December 1, 2026. The 23 Nov items are quoted in the sections above. — [Blizzard hotfix thread](https://us.forums.blizzard.com/en/wow/t/wow-forever-hotfixes-december-1-2026/2403040)
- 1 Dec Engineering: "The patterns for SAF-T Tabs and SAF-T Copper Bomb have been corrected to require Linen Cloth (was incorrectly a Linen Cloak)." — same thread
- 1 Dec also raised Stamina to "15 health per point (was 10 health per point) of Stamina above 20 points" and outdoor enemy damage by 20%. — same thread
- 25 Nov entry: apart from the Rogue poison line, a search for flask, elixir, potion and food found nothing consumable-related (it includes a Mount Hyjal "Explosive Runeshard" quest fix). — same thread

### Inferences
- With 25% stronger healing potions and food, healing-potion values from Classic guides undercount on Forever.

### Gaps
- Any hotfix after 1 December 22:27 UTC (post 1's last edit) is not covered.
