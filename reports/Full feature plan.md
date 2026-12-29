# Full feature plan

The plan for growing ConvrgeForever from a companion into a complete addon: everyday switches, combat HUD, loot, map, gear, professions, market, bags, journal and raid tools, with EllesmereUI support throughout. Written 25 Dec 2026 against `main` at `ac72966`.

## Where it stands (29 Dec 2026)

**Built and merged:** Milestones 0 to 7 and 10 to 15. **Being built:** 9 (PvP and raiding), dropped on 26 Dec and taken up again on 29 Dec. **Dropped by the owner:** 8 (Groups) and 16 (Planning, routes and extras). Their descriptions stay below for the record; unticked boxes there are not to-dos.

Each built milestone says what it left out or did differently. Most of it is still to be tried in the real game: see [Testing in game](Testing%20in%20game.md).

## Goals

1. **Stand on its own.** No other addon needed, none assumed.
2. **Quiet by default.** Every new feature ships **off**. Nothing appears on screen, in chat or on a tooltip until you switch it on. This is the main way it should differ from big all-in-one addons.
3. **One home per job.** A new feature goes into the module that already does that job (Gear, Gold, Stash, Fishing, Consumables, Group Finder, BG Timers, Class) before it gets a module of its own.
4. **Our own work.** See the rules below.

## Rules for writing it

- Ideas and behaviour are fair to build. Code, data files, wording, artwork, sounds, theme palettes and feature names from other addons are not used.
- Write each feature from its description in this document and from the game's own interface code and API, not with another addon's source open.
- Generate data from the game's tables and public databases with scripts kept in `tools/`, so where every table came from can be shown.
- The only libraries or data taken from others are ones whose licence allows it, listed with their licence.
- No other all-in-one addon is named in code, comments, saved-variable keys, UI text, docs, commits or pull requests. EllesmereUI is named, because we integrate with it.

## Where we start

| Have today | Becomes the base for |
| --- | --- |
| Stash | Alt item counts, characters dashboard, material finder, mail helpers, item protection rules |
| Gold | Gold per hour, loot feed values, market ledger, gold dashboard |
| Gear | Trinket bar and queue, automatic swaps (resting, form, gathering), gear reminders |
| Carrot | The "mounted" automatic swap |
| Consumables | Buff reminders, consumable bar, raid list, raid ready, restock reminder |
| Fishing | Lure, fishing gear swap, louder splash, auto loot |
| Group Finder | Side panel, player cards, messages, roles |
| BG Timers | Battleground history, enemy team, PvP page |
| Turn-ins | Quest accept, hand-in and pick |
| Time Played | XP per hour, level history, character comparison |
| Class (Shaman, Hunter) | Pet tracker, weapon skills, other class tools |
| Controller | Controller navigation in our own windows |
| Everyday switches (in git history at `667feb8`) | Milestone 1, with its pause-for-another-addon code taken out |

## What the client allows

Checked while planning. These limit the design, whoever writes the addon.

- **Hidden values.** In combat, encounters and PvP the client can hide auras, some unit data and totems ("secret values"). They can be shown (passed into a status bar) but not compared or calculated with. So buff reminders and debuff bars are accurate before the pull and best-effort during it, and must say "unknown" rather than guess.
- **No automatic casting, targeting or item use.** Anything that casts, uses or targets is a secure button you press, set up out of combat.
- **Clicks needed.** Auction purchases, group searches and leaving a queue need a real click each.
- **Addon messages** can be locked during encounters, so sharing features pause there.
- **Threat, swings, cast bars:** the API gives usable values at least some of the time. Each needs a short in-game probe before we build on it (see Testing).

## Where the data comes from

Probed on 25 Dec 2026 against client build 1.60.1.71619.

| Need | Source | State |
| --- | --- | --- |
| Items, stats, sets, enchants, disenchant groups | wago.tools `ItemSparse` (19,471 rows), `ItemEffect`, `ItemSet`, `SpellItemEnchantment`, `ItemDisenchantLoot` | Good |
| Recipes and reagents | `SpellReagents` (3,337), `SkillLineAbility` (7,854, with skill-up thresholds) | Good |
| Class spells by level | `SpellLevels` (13,203), `SkillLineAbility` | Good; training **prices** are learned at trainers |
| Talents | `Talent` (432), `TalentTab`, and the newer `TraitNode` tables | Good |
| Flight paths and times | `TaxiNodes` (101), `TaxiPath` (328), `TaxiPathNode` (10,965) | Good; times corrected as you fly |
| Unexplored map areas | `WorldMapOverlay` (1,081), `WorldMapOverlayTile` (1,739) | Good |
| Rares, trainers, vendors | NPC tooltip endpoint (the method `tools/hunter_beasts.py` uses) | Good; one zone's spawn points per NPC |
| Boss list | `DungeonEncounter` (403), `LFGDungeons` (76) | Good for names and order |
| Boss loot | Item tooltips' "Dropped by" and drop chance | **Partial.** Two of five test items carried it; the game's Journal tables aren't served for this build. The rest is learned from loot you see |
| Boss tips | None | Written by us |
| Herb, ore and chest spots | Object tooltip endpoint, one zone per object | **Partial.** The rest is learned as you gather |
| Quest names, levels, objectives | Quest tooltip endpoint (6,715 quest IDs in `QuestV2`) | Good |
| Quest givers, chains, locations | CMaNGOS' Classic database | Good for Classic's quests; new ones are learned |
| Best in slot | Our own scoring over `ItemSparse`, using weights we choose | Ours; checked by hand against public guides |

---

## Milestone 0: Foundation

**Built** (25 Dec 2026), except what these two lines say. Load-on-demand data folders wait until just before Milestone 7, when the first large table needs one. Speech in alerts comes with the boss reminders in Milestone 9.

Everything later sits on this, so it comes first. Little of it is visible.

**Remove the companion layer.** 79 lines mentioned the other addon, across 14 files:

| File | Change |
| --- | --- |
| `Core/Core.lua` | Delete the twin check, its settings reader, the pause branch in startup, the slash-command message and the header text. Clear the old "noted" saved key |
| `Core/Window.lua`, `Core/Home.lua`, `Core/Search.lua` | Delete the "paused" states, notices and keyword |
| `Modules/Stash`, `Carrot`, `Fishing`, `BG`, `TurnIn` | Delete the twin declarations and the partial-mode branches |
| `Modules/BG/Bars.lua`, `BG.lua` | Delete that bar style; a saved choice of it falls back to Auto |
| `ConvrgeForever.toc` | Drop it from `OptionalDeps`; rewrite Notes |
| `README.md`, `CLAUDE.md`, `reports/Hunter pets research.md` | Delete the companion sections; CLAUDE.md gets the rules above instead |

Done when a case-insensitive search of the repository finds nothing. A test keeps it that way (it stores the word encoded, so the test itself stays clean).

**Shared services** (new files in `Core/`):

| Piece | What it does |
| --- | --- |
| Feature registry | A module can hold many small features: key, label, tip, default, options, events, start, stop. Turning one on or off needs no reload. Search and settings pages come from it |
| Setting cards | Scrolling pages with collapsible cards. Today's pages can't scroll, which won't hold this many options |
| Layout editor | One "Move things" mode for every on-screen element: drag, snap, nudge, scale, group, undo, saved layouts, reset. The bars and frames that move themselves today switch to it, keeping their positions |
| Display kit | Shared bar, icon, text, list and card parts with font, size, colour, texture and fade options |
| Safe reads | One set of guarded unit, aura and cooldown reads returning value, hidden or none. Replaces the copies in Slayer, BG and Class |
| Combat queue | Holds protected changes until combat ends |
| Alerts | One queue for toasts, sounds and speech, so alerts never pile up |
| Items and prices | One bag, bank and mail reader (Stash's) and one price lookup, with Auctionator's API as a source |
| Messages | One addon-message channel with throttling, versions and a pause while the client locks messages |
| Profiles | Copy, switch, export and import as text; a setup per character; **Reset everything to off** |
| First run | A picker listing features by area with a one-line description. Nothing is pre-ticked |

**Packaging.** Code stays in one addon folder. Large data goes into load-on-demand folders (`ConvrgeForever_Data_*`) that only load when a page needs them. The release workflow, the updater and the auto-update scripts assume one folder. Milestone 7's data turned out small enough (about 210 KB) for that, so they only have to change if a later milestone's data is much larger. An auto-updater already installed doesn't update itself, so that change needs a step from the player.

**Tests.** `tools/tests/` runs the logic outside the game with a stubbed API (as the everyday switches were tested), plus a syntax check, a check for forbidden names and a check that every feature defaults to off. All of it runs on every pull request.

## Milestone 1: Everyday switches

**Built** (25 Dec 2026) as the Everyday section and Fishing's Extras page. To be tried in game.

Bring back the module from git history, on the new registry.

- **Vendors:** auto repair, sell junk, bulk buy, quest reward sell price.
- **Quests:** accept, hand in, pick from NPCs, remember reward choices, skip grey quests, share with group, a hold-to-skip key. Joined up with Turn-ins.
- **NPC gossip:** pick the only option.
- **Group:** accept summons and resurrections (known people only, or anyone), release in battlegrounds, layer swap, decline duels and invites, whisper invite, always free for all, on-screen invite and disband buttons.
- **Loot:** faster auto loot, type DELETE for you, leave or confirm bind-on-pickup items, lockbox skill.
- **Clutter:** red errors, tutorials, screenshot text, alert pop-ups, event toasts, zone text, bag bar, drunk blur, cinematics.
- **Mute sounds:** auction bell, spell fizzle, mechanostrider, ghost wolf, chicken.
- **Chat:** quest progress to group, quest levels in links, who zones.
- **On-screen text:** durability, unspent talent and legacy points, combat alert, combat timer.
- **Fishing extras:** lure, gear swap, louder splash, auto loot.

## Milestone 2: EllesmereUI and interface

**Built** (25 Dec 2026), to be tried in game. Different from below: creature armor, resistances and immunities have no honest source, so they're only shown when the client tells or once seen. Arena and battlefield windows don't exist on this client; the battleground scores are skinned instead. Working with EllesmereUI's bags, raid frames, roll popups and damage meter comes with the milestones that build ours, and skins for other addons' windows are still to do.

**EllesmereUI**

- Every new window and on-screen element uses its skin API from the start, following theme, accent and font live, as our window does now.
- **Overlap check.** EllesmereUI has its own switch for 17 of these features: auto repair, sell junk, bulk buy, fast loot, hide the loot window, fill in DELETE, skip cinematics, hide errors, hide tutorials, hide screenshot text, combat alert, durability, auto gossip, loot feed, flight timer, quest accept and quest hand-in. Several start on. Turning ours on while theirs is on shows a notice with "use ours" or "use EllesmereUI's". We never change its settings without that click.
- **Palette:** colour EllesmereUI from our theme. Pick how much (everything; not the target frame; not unit frames; not unit frames or resource bars; windows only), deeper window colour, gradient backgrounds, reapply after a profile change, and a full restore of the original colours, which are saved first.
- **Clean window art:** hide the leftover Blizzard art in windows it skins.
- **More windows:** skin the ones it leaves alone (guild control, guild bank, channels, chat settings, arena and battlefield, tabard, petition, raid info, and some addons' windows) through its own API.
- **Working with its parts:** item marks in its bags and bank, highlights on its raid frames, its character sheet, roll popups, group finder list, damage meter and window mover. Ours stands aside, or takes over, by your choice.

Without EllesmereUI, the same theme options colour our own windows: several built-in themes of our own, plus accent and font.

**Interface**

- **Top Bar:** friends, guild, professions, addons, clock, FPS and latency, gold, bags, durability, XP.
- **Tooltips:** spell, item, NPC and quest IDs, copy card with link, `/cf copy`, mana efficiency and its report.
- **Creature info:** abilities, armour, immunities, resistances, pet family, higher rank alert (shares the Hunter data).
- **Names over heads**, **minimap button drawer**, **move and resize game windows**, **console variables**, **HDR**, **game menu button**.
- **Trade spam filter** with your own words and a "never hide" list; **chat zones**; **buff thank-you**.

## Milestone 3: XP and progress

**Built** (25 Dec 2026), to be tried in game.

- **XP bar:** quest XP and rested drawn past the fill, text spots, pet XP, effects. **Reputation bar.**
- **XP per hour:** time to level, session, level history, comparing characters (extends Time Played).
- **Group XP**, **watch list** (reputations, currencies, items).

## Milestone 4: Loot, vendors and mail

**Built** (25 Dec 2026), to be tried in game. Left out: a glow for wishlist items on roll bars waits for the wishlist in Milestone 10 (the hook is there), and the characters page shows rested experience as last seen, not a guess at how it has grown.

- **Loot feed:** items with value, money, reputation, kill XP; loot alert by quality; hide the game's loot window.
- **Gold per hour:** box, farm zones and history (extends Gold).
- **Roll bars** and **loot rolls** (who rolled what).
- **Bag space row**, junk marker, bank marker, bank by group, destroy the cheapest item. Destroying always asks and never offers protected items.
- **Item protection:** one list shared by everything that sells, mails, banks or destroys: gear sets, best in slot, quest items, your ignore list.
- **Mail and alts:** alts button, quick attach, mark for mail, mail by group, expiry warning.
- **Restock reminder**, **food and drink bar**, **quest item info**, **gear reminders**, **task list**, **characters dashboard**.

## Milestone 5: Combat HUD

**Built** (26 Dec 2026), to be tried in game. Your health, and in a fight most buffs, debuffs and others' casts, are hidden from addons, so some of it can be shown but can't make a sound. Left out:

- **Low health and pets:** a sound at a percentage of your choice (it follows the game's own flash, at 35%), and one for low pet health.
- **Stealth reminder:** the night elf's Shadowmeld.
- **Blessings:** sharing with PallyPower (built on 29 Dec 2026 after all). Salvation, Sanctuary and Light aren't in this client.
- **Co-tank:** anchoring to another frame, name length, icon offsets and separate text sizes.
- **Focus cast bar:** icon side, name length, speech rate and class-colored text.
- **Crosshair and mouse ring:** separate recolors per part, a repeating sound, and the ring's shapes, idle fading and out of range colors.
- **Campfire:** text size and position, bar outline, alert size.
- **Gear:** sets while gathering (it can't be seen coming), and "Weigh by the Set's Spec", which needs the stat weights of Milestone 10.
- **Buff reminders:** Battle Shout and totems from others, and off-hand shaman imbues.

- **Threat meter** with warning sound, focus tracking and tank colours.
- **Swing timer:** main, off and ranged; queued attacks, seal colours, swing window, auto shot window, cast clip, target swings.
- **GCD tracker**, **cooldown at cursor**, **crosshair**, **mouse ring**, keep cursor in window, spell queue window.
- **Focus cast bar**, **co-tank frame**, **healer mana**.
- **Buff reminders:** food, flask, elixir, scroll, class and raid buffs, weapon enchants, profession cooldowns (built on Consumables).
- **Low health**, **consumable bar**, **campfire** bonuses and nearby alert.
- **Trinket bar, queue and ready alert**; automatic gear swaps.
- **Default damage meter** restyled.
- **Class tools:** pet tracker (hunter first), tracking reminder, stealth reminder, druid mana with five-second rule and powershifting, paladin blessings, raid debuffs on target.

## Milestone 6: Bars and macros

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Click casting:** the game has its own, so this is a button that opens it and a list of what's bound, not a second system.
- **Kept macros:** what's best is worked out before a fight. In one, a macro can't switch to another item by itself.
- **Bar sets:** pet battle and transmog buttons are left alone, and each talent group's bars are saved by themselves.
- **New ranks:** a macro that would get too long, or that shares its name with another, is only reported.

- **Action bar sets:** save, load, share as text, load by dungeon, battleground or level, backups, new-rank handling, "spells on no bar", stop auto-placing spells.
- **Macros kept current:** health, mana, food and drink, bandage, trinkets, focus. A library, a builder and sharing. **Click casting button.**

## Milestone 7: Map and travel

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Zone exits as pins:** no source says where the crossings are. Zone info lists which zones touch.
- **Map size:** scaling the map from an addon taints its pins. **Quest area tint:** the color is in the game's picture, so only its strength changes.
- **Chest alert** goes by what the game's Interact key finds, or by known spots. **Fishing pools** are learned only.
- **New zones:** herbs and ore are only partly known, people there not at all, nor seven dungeons' entrances.
- **Added:** routes, a gathering loop, map coordinates.

- **World map:** reveal unexplored areas, zone and fishing levels, quest area tint, town pins, exits, map size.
- **Zone info** panel, **waypoint pin** with arrow and arrival sound, **find a place or NPC**.
- **Waypoints from other guides:** RestedXP, Polestar and Zygor, plus the RestedXP window theme.
- **Flight timer**, land early, **flight point reminder**, **boat and zeppelin timers**, **lava jumps**.
- **Object highlights:** nearby herbs, ore, chests and quest objects; minimap icons; gathered spots.

## Milestone 8: Groups

**Dropped** (26 Dec 2026): not going to be built.

- **Group Finder:** side panel, player cards, auto role, messages, liked and avoided players, dim groups that declined you.
- **Group inspect**, **instance tracker** (hourly cap, run timer, alts, reset messages), **player history** with notes.

## Milestone 9: PvP and raiding

**Being built** (taken up again on 29 Dec 2026, after being dropped on 26 Dec), in two parts. Part 1 doesn't depend on hidden combat values: marker bar, raid readiness, battleground history, enemy team, PvP flag, nearby enemies with kill on sight, and the fight probe. Part 2 is everything else here; only what the probe's results from the real game support gets built.

- **PvP:** target auras, crowd control and focus panels, battleground history and enemy team, PvP flag button, nearby enemies and kill on sight.
- **Raid tools:** marker bar with ready check and pull timer, raid cooldowns, interrupt rotation, taunt alerts, Power Infusion and Innervate requests, raid list, raid ready, smart shopping.
- **Boss reminders:** text, bars, icons, circles and speech, set off by the boss mod you run; power and shield bars; a fight recorder to learn what the client shows.

Part 1 is built (29 Dec 2026), untried in the game. Left out or different:

- **Marker bar:** which marker a target has is always hidden from addons, so no button lights up for it (the clear button draws your target's marker instead); which world markers are out is only known in the open world.
- **Battlegrounds:** health, who's dead, roles and specs of the enemy are hidden in a match, and your own numbers until it's over. The spirit healer timer isn't built.
- **Nearby enemies:** no combat log for addons, so only those with a nameplate, or targeted by you or your group, are noticed.
- **Fight probe:** records what the client hides; the results decide Part 2.

## Milestone 10: Gear and best in slot

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Tier 1, tier 2 and many old raid drops** aren't in the data we have. They're learned when met.
- **Procs and other effects** that can't be weighed are named, not scored.
- **By default** the lists only use raids that are open: Onyxia's Lair, Hyjal Summit and The Barrow Deeps.
- **Ranked PvP gear** is listed by its rank; a switch leaves it out.

- **Stat weights**, percent upgrades on tooltips, upgrade arrows, healer mana maths, planning for alts.
- **Best in slot:** paperdoll list, your own list, sources, route page, drop alert, planned enchants, PvP gear, import and export. Replaces the hidden Sixty module and reuses its wishlist.
- **Gear score** with our own formula. **Character panel** and **inspect panel** with slot marks.

## Milestone 11: Training and talents

**Built** (26 Dec 2026), before Milestones 8 to 10, to be tried in game. Left out or different:

- **Pet abilities and beasts** are in the hunter's own section since before this plan.
- **Ready-made talent builds:** no source allows it. Builds are planned, imported or shared.
- **Prices** are Classic's until a trainer is opened. New spells whose price nobody knows say so.

- **Training planner:** what you can train now, coming levels and costs, nearest trainer, level-up toast, trainer panel, mini bar, spellbook tab, demon books, pet abilities, weapon skills.
- **Trainer popup** with rank replacement. **Talent builds** and **talent overlay**.

## Milestone 12: Professions

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Profession window:** panels and marks beside the game's own window, not a replacement for it.
- **Prices** come from Auctionator or Consumables until Milestone 13 has scans. **Buying on the auction house** from here waits for it too: a click searches, no more.
- **New recipes:** most new WoW Forever recipes don't say where they're from until a vendor or trainer shows them.
- **Enchants in the queue** open in the window, where the player picks the item.

- **Profession window:** unlearned recipes, thresholds and chances, skill-up plan, recipe finder, reagents in bags and bank, favourites, craft queue, shopping list, gathering plan, vendor buys, alts' and guild crafters, craft orders, profit, price history, craft timer.
- **Gathering** reminder, node tooltips, new herbs and ores. **Disenchant** window and deals. **Trade enchants.**

## Milestone 13: The market

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Prices for other addons** through a function of our own, not by posing as Auctionator.
- **Upgrades** go by item level or stats you tick, until Milestone 10 has stat weights.
- **Crates and writs:** what they give isn't in any source, so it's learned when one is handed in.
- **Posting many at once:** one auction per click, as the game wants a click for each.

- **Prices** from our own scan: tooltips, stack prices, vendor marks, bag worth, craft costs, guild sharing. The game's full-scan limit is shared by every addon, so ours only runs on a click or an opt-in, and reads other addons' scans first.
- **Auction panel:** sell with undercut rules, cancel undercut auctions, buy and watch list, sniper, cheap upgrades, crates and writs, ledger, mail collection, farm and reagent pages, price charts.

## Milestone 14: Bag windows

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Buying and renaming guild bank tabs** stays with the game's own window.
- **The padlock** covers what this addon does, and can stop destroying by hand; it can't stop a sale by hand or another addon.
- **Marks** also work on the game's bags and EllesmereUI's.

- Bags, bank and guild bank in one window with sections, sorting, themes, item marks and a padlock. Offered only when EllesmereUI's bags are off, or if you choose ours.

## Milestone 15: Journal and discovery

**Built** (26 Dec 2026), to be tried in game. Left out or different:

- **Quests new to WoW Forever** (up to 2,900) have no source for who gives them: learned as they're met. The rest is CMaNGOS' Classic data (decision 2).
- **Dungeon maps:** the client has no art for them. **Boss tips** aren't written.
- **Hyjal Summit:** no attunement known.

- **Dungeon journal:** dungeons, raids, bosses, loot, your best in slot, quests, kill counts, maps, factions and quartermasters, favourites, loot finder, item sources.
- **Run panel**, best times and **speedrun splits**, run sharing, **dungeon quest tracker**.
- **Quest list**, history, pins, nameplate icons, party progress. **Rares** with alerts. **Attunements**, **library books**, **Sleeping Bag chain**, **field journal**.

## Milestone 16: Planning, routes and extras

**Dropped** (26 Dec 2026): not going to be built.

- **Journeys:** route planner using flights, boats, hearthstone and class teleports.
- **Reports:** what to do next, upgrade planner and roadmap, gear gaps, reputation, weekly reset, session summary, performance, combat prep, material finder, gold and account dashboards.
- **Home:** pinned windows, today's events, universal search.
- **Flight games:** quiz, aim trainer, daily word, block drop. All with our own rules, questions and look.

## Left out unless you ask

- **Supporter badges and donor pages:** another project's community feature.
- **Translations:** English only for now. Text goes through one function, so it can be added later.
- **Reading or answering another addon's private messages.** Public, documented ones (such as PallyPower's) are fine.
- **Features that need many users** (shared prices, scores, transport times) work, but are built last in their milestone, since they do little until friends or guildmates run ConvrgeForever.

---

## Order and size

Sizes are rough guesses from our existing modules (18,600 lines today).

| Milestone | New lines | Data work | Needs first |
| --- | --- | --- | --- |
| 0 Foundation | 4,000 | None | |
| 1 Everyday switches | 2,000 | Sound IDs, done before | 0 |
| 2 EllesmereUI and interface | 5,000 | Small | 0 |
| 3 XP and progress | 2,000 | None | 0 |
| 4 Loot, vendors, mail | 5,000 | Small | 0 |
| 5 Combat HUD | 8,000 | Medium | 0, in-game probes |
| 6 Bars and macros | 3,000 | Small | 0 |
| 7 Map and travel | 5,000 | Large | 0 |
| 8 Groups | 3,000 | Small | 0 |
| 9 PvP and raiding | 6,000 | Medium | 5 |
| 10 Gear | 6,000 | Large | 0 |
| 11 Training and talents | 4,000 | Medium | 0 |
| 12 Professions | 6,000 | Large | 4 |
| 13 Market | 7,000 | Medium | 4, 12 |
| 14 Bag windows | 3,000 | None | 4 |
| 15 Journal and discovery | 8,000 | Largest, partly unsourced | 7, 10 |
| 16 Planning and extras | 6,000 | Medium | Most of the above |

That is roughly 80,000 lines, four to five times today's addon. Milestones 0 to 6 give most of the daily value with the least data. Anything after 6 can be reordered or dropped.

Each milestone is several pull requests, one per module or service, so any one can be reverted alone.

## Switching over

Once Milestone 0 lands, ConvrgeForever no longer steps aside for anything, so two addons doing one job would both act. Until our version of a feature exists and works for you, keep the old addon on and:

1. After Milestone 0, choose one owner each for **fishing, mount trinket swaps, battleground timers, quest hand-ins and alt item counts**. These five overlap today.
2. As each milestone lands, turn ours on and the matching feature off.
3. After Milestone 6, try a session with only ConvrgeForever and EllesmereUI. List what you miss; that sets the order for the rest.

## Testing

There's no game client where this is built, so nothing here can be seen running before you try it.

- **Before each pull request:** syntax, logic tests with a stubbed API, defaults-off and forbidden-name checks.
- **In game, by you:** each pull request comes with a checklist of a few steps and what should happen, plus `/cf report`, which prints errors and feature states to copy back.
- **Probes first:** before threat, swing, cast and aura features, a `/cf probe` records what the client shows or hides in a real fight. The design follows the result.

## Decisions

All settled: the order was 0 to 7, 11, 12, 13, 10, 14, 15, with 8 and 16 dropped and 9 last (dropped too at first, taken up again on 29 Dec); quest locations come from CMaNGOS' Classic database, which the owner approved (facts only), and are learned for new quests.

1. **Order.** Recommended: 0, 1, 2, 3, 4, 5, 6, then decide.
2. **Quest locations.** Quest givers and chains aren't in our sources. Recommended: learn them as you play, and leave Quest List for late. The alternative is a community database such as Questie's, whose licence terms we'd have to check and accept for the part of ConvrgeForever that uses it.
3. **Anything you already know you don't want.** Striking it from the appendix now is cheaper than building it.

## Appendix: every option group and its milestone

The checklist behind the milestones: each group of settings we surveyed, where it lands, and the options worth considering for it. It is a menu, not a specification: names and wording will be our own, and options nobody uses should be cut. Size, font, colour and position options are left out, since the display kit gives those to everything.

### Milestone 0: Foundation

- [ ] **Setups**: Setup; Onboarding; Before Onboarding
- [ ] **Layout editor: Anchor**: Bar Point; Frame Point

### Milestone 1: Everyday switches

- [x] **Combat Alert**
- [x] **Questing: Quests**: Accept Quests; Hand In Quests; Pick Quests From NPCs; Skip Grey Quests; Saved Quest Rewards; Share Quests With Group; Modifier; Modifier Does
- [x] **NPC Gossip**: Modifier; Modifier Does
- [x] **Combat Timer**: Only In Instances; Report to Chat; Keep After the Fight; Hide the COMBAT Label
- [x] **Durability**: Warn Below
- [x] **UI Clutter**: Hide Red Error Text; Turn Off Tutorials; Hide Screen Captured Text; Skip Cinematics; Hide Alert Pop-ups; Hide Event Toasts; Hide Zone Text; Hide Bag Bar; Remove Drunk Blur
- [x] **Mute Sounds**: Auction House Bell; Spell Fizzle; Mechanostrider; Ghost Wolf; Chicken Emote
- [x] **Who Zones**
- [x] **Looting**: Type DELETE For You; Faster Auto Loot; Leave Bind on Pickup Items; Skip Bind on Pickup Confirmation
- [x] **One-Key Fishing**: Fishing Key; Double Right-Click to Cast; Put On a Lure First; Put On Fishing Gear First; Fishing Gear; Put Gear Back
- [x] **Auto Loot While Fishing**
- [x] **Louder Splash**
- [x] **Lockboxes**: Lockpicking Skill
- [x] **Quest Rewards**: Quest Reward Sell Price
- [x] **Vendors**: Auto Repair; Auto Sell Junk; Bulk Buy
- [x] **Auto Accept**: Accept Summons; Accept Resurrections; From Anyone; Release in Battlegrounds
- [x] **Decline Requests**: Decline Duels; Decline Party Invites; Allow Friends and Guild
- [x] **Always Free for All**
- [x] **On-Screen Buttons**: Growth Direction; Invite Buttons; Invite Target Button; Invite All Button; Disband Group; Button Width; Button Height
- [x] **Auto-Accept Layer Swap**
- [x] **Quest Levels in Chat**
- [x] **Announce Quest Progress**: Only Finished Objectives
- [x] **Whisper Invite**: Invite Words; Friends and Guild Only
- [x] **Unspent Legacy Points**
- [x] **Talent Points**

### Milestone 2: EllesmereUI and interface

- [x] **Chat Zones**: Zones in Chat; Show Level; Forget After; Where? on Whispers; Zones in Group Finder; Ask Other Players; Share My Zone
- [x] **Console Variables**: Console Variables Window; Pinned Console Variables
- [x] **Tooltips**: Show Spell ID; Show Item ID; Show NPC ID; Show Quest ID; Restricted IDs; Copy Shortcut; Show Shortcut Hint; Modifier; Key; Initially Select; Preview Copy Card; Copy Command; Mana Efficiency; Per Mana; Per Second; Per Mana per Second; Style; Decimals; Include My Spell Power; Include My Talents; Show On; Preview Tooltip; Mana Efficiency Report
- [x] **HDR**: HDR Settings; HDR; Peak Brightness
- [x] **Minimap Buttons**: Close After
- [x] **Game Windows**: Window Places and Sizes
- [x] **Creature Info**: Creature Abilities; Armor and Damage Reduction; Immunities and Resistances; Details Key; Details Show; Pet Family; Higher Rank Alert; Also in Instances; Key Hint
- [x] **Trade Spam Filter**: Portals and Summons; Guild Recruiting; Boosts and Gold Sellers; Repeated Messages; Repeat Window; Your Own Words; Also General and LFG; Never Hide; Hidden Messages
- [x] **Names Over Heads**
- [x] **Buff Thank You Message**
- [x] **Top Bar**

### Milestone 3: XP and progress

- [x] **Group XP**: Show Yourself; Show in Raids
- [x] **Reputation Bar**
- [x] **Watch List**: Lock Window; Progress Bars; Solid on Hover
- [x] **XP Bar**
- [x] **XP per Hour**: Show Played Time; Compare Characters; Show Ding Time; Show Time; Reset XP per Hour; Level History; Levels Shown; Show Played at Ding; Hide While Resting

### Milestone 4: Loot, vendors and mail

- [x] **Food & Drink Bar**
- [x] **Bag Clean-up**: Auto Sell Junk; Mark Junk to Sell; Mark Items for the Bank; Cheapest Items Row; Only With Free Slots Below; Offer to Destroy When Full; Keep Items Worth More Than
- [x] **Bag Space**: Items Shown; Highest Quality Offered; Grey Items First; Outlevelled Food & Potions First; Count Auction Prices; Protect Needed Items; Ignore List; Only With Free Slots Below; Show When Bags Are Full; Show Free Slots; Count Filled Slots; Slot Count on the Right; Offer to Stack; Show Prices; Pick Up Cheapest Item; Tooltip: Vendor Price; Tooltip: Auction Price; Tooltip: Delete Hint; Tooltip: Ignore Hint; Direction; Reverse Order; Larger Cheapest Icon; Hide in Combat
- [x] **Bank by Group**: Rule Changes
- [x] **Bank Marker**: Marking Modifier; At the Bank; New Marks; Save Marks; Clear Bank Marks
- [x] **Characters**
- [x] **Destroy Cheapest Item**: Poor; Common; Uncommon; Rare; Epic; Legendary; Artifact; Heirloom; Consumables; Include Zero-Vendor-Value Items; Include Bound Armor and Weapons; All Items; Beside the Loot Window; Movable; Destroy Anyway; Estimate Worn Vendor Price; Market Prices; Rank by Market Value; Rank Quantity; Ignore Old Scans; Older Than (days); Reagent Bag When Full; Bank and Other Transfers; Ignored Items
- [x] **Gear Reminders**: Worn Gear Reminder; Fishing Pole Reminder; Fishing Pole Shows In; Argent Dawn Commission Reminder; Missing Weapon Reminder
- [x] **Looting, Vendors & Mail**
- [x] **Loot Feed**: Show Money; Show Quest Rewards; Show Reputation; Show Kill Experience; Lowest Quality Shown; Amount Before Name; Lines Shown; Display Time; Growth Direction; Show Item Value; Price Source; Count Bank Items; Gold per Hour; Gold per Hour Box; Box Look; Keep Session After Logout; Start Manually; Start in Farm Zones; Farm Zones; Add This Zone; Keep Farm History; Reset Gold per Hour; Loot Alert; Poor; Common; Uncommon; Rare; Epic; Money; On-Screen Alert; Chat Line; Hide Blizzard Loot Window; Line Height; Count Size; Style; Quality Border; Quest Item Border; Quest Border Brightness
- [x] **Loot Rolls**: Show Everyone's Rolls
- [x] **Mail & Alts**: Alt Item Counts; Alts Button on Mail; Quick Attach; Mark Items for the Mail; Mail by Group; Group Rules; Mail Expiry Warning; Forget a Character
- [x] **Restock Reminder**
- [x] **Roll Bars**: Turn Off EllesmereUI's Popup Skin; Growth Direction; Button Size; Bar Border; Bar Background; Bar Background Opacity; Icon Border; Icon X; Icon Y; Background Opacity; Item Name X; Item Name Y; Item Name Place; Time Left Place; Time Left Size; Time Left X; Time Left Y; Item Level; Item Level Place; Item Level X; Item Level Y; Show BoE; BoE Place; BoE X; BoE Y; Small Text Size; BiS Glow and Star; BiS Glow Style; Flash Time; Roll Counts; Who Rolled on Hover; Show Winner; Winner Side; Winner Time; Finished Roll Place; Test Rolls
- [x] **Junk Marker**: Marking Modifier; At the Vendor; New Marks; Show Mark; Protect BiS and Gear Sets; Save Marks; Grey Items; Gear You Can't Wear; Old Common Gear; Levels Below You
- [x] **Task List**: Shopping List; Show When Empty; Lock Window
- [x] **Quest Items**: Quest Item Info; Leftover Quest Items
- [x] **Undermine Real Reminder**

### Milestone 5: Combat HUD

- [x] **Buffs & Consumables**
- [x] **Campfire**: Style; Show Camp Timer; Show Refresh Reminder; Glow When Refresh Needed; Click the Fire to Sit; Show Only When Low; Show Under; Show in Dungeons and Raids; Bonus Icons; Hidden Bonuses; Show Active Camp Buffs; Buff Text Size; Buff Text Position; Sleeping Bag Position; Always Show Sleeping Bag; Bar Outline; Play a Sound to Refresh
- [x] **Camp Nearby**: Alert Under; Fade; Alert Size
- [x] **Low Health**: Show Below; Item; Show When Out
- [x] **Blessing Bar**: Aura Button; All Auras; Righteous Fury Button; Auto Buff Button; Seal Button; Auto Buff Greater First; Player List; Player List Side; Show Tooltips; Class Buttons; Class Labels; Class Label Style; Minutes Left; Smart Blessings; Respect Blessing Time; Wait for Players; Share with PallyPower; Use in Party; Use When Solo; Hide the Bench; Hide Blessed Classes; Hide in Combat; Button Size; Button Spacing; Aura / Class Gap; Class Buttons Per Row; New Rows Below; Apply Theme to Status Colors; Button Border; Bar Background; Background Opacity; Window Size; Next Blessing; Next Greater Blessing
- [x] **Blessings: Anchor**
- [x] **Consumable bar: Bar**
- [x] **Consumable bar: Adding Items**
- [x] **Consumable bar: Anchor**
- [x] **Mana Bar**: Cat Form; Bear Form; Travel Form; Aquatic Form; Moonkin Form; Caster Form; Only in Combat; Format
- [x] **Druid mana: Anchor**
- [x] **Five Second Rule**: Line Under the Bar; Countdown; Regen Spark
- [x] **Powershifting**: Shift Cost on the Bar; Shifts Left; Show Missing Mana
- [x] **Gear Set Bar**: Button Size; Growth Direction; Show
- [x] **Equipping**: Swap Weapons in Combat; Click Again to Take Off; Weigh by the Set's Spec
- [x] **Automatic Swaps**
- [x] **Swap Exclusions**
- [x] **Trinket Bar**: Slots; Growth Direction; Picker Side; Show Cooldowns; Cooldown Numbers; Square Icons
- [x] **Trinket Queue**: Trinket Queue; Trinket Ready Alert
- [x] **Debuff Bar**: Show; Highlight Missing; Show Stacks; Show Time Left; Warn Before It Ends; Red Under; Blink When Red
- [x] **Raid debuffs: Debuffs**
- [x] **Swing timer: Bars**: Main Hand; Off Hand; Ranged; Show; Hide When Idle; Bar Spacing; Deplete Fill; Show Time; Show Weapon Label; Show Spark; Range Check; Out of Range Opacity; Class Colors; Apply Theme to Bar Colors
- [x] **Queued Attacks**
- [x] **Seal Colors**: Seal of Righteousness; Seal of the Crusader; Seal of Command; Seal of Justice; Seal of Light; Seal of Wisdom; Seal of Fury; Seal of Martyrdom
- [x] **Target Swing Timer**
- [x] **Swing End Window**: Window Length; Add Latency
- [x] **Auto Shot Window**
- [x] **Cast Clip Marker**
- [x] **Threat meter: Meter**: Focus Tracking; Track; Show; Percent Of; Ignore Pets; Maximum Entries; Window Height; Lock Window; Show Target Name; Status Line; Grow Upward; Background Opacity; Row Height; Row Spacing; Show Threat; Show Percent; Class Icons; Rank Numbers; Highlight Your Row; Bar Opacity; Color Your Bar; Apply Theme to Your Bar; Color the Tank; Aggro Line; Show It on Screen
- [x] **Warning Sound**: Warn At; Not While Tanking
- [x] **Consumable bar: Item**: Key; Hide in Combat; Hide After Use; Tracks; Show Before It Ends; Show With; Custom Text; Text; Outside the Icon
- [x] **Co-Tank Frame**: Show Name; Name Length; Anchor to a Frame; Co-Tank Debuffs; Filter; Max Icons; Grow; Offset X; Offset Y; Show Tooltips; Show Time Left; Time Left Size; Show Stacks; Stacks Size; Class Color Health; Class Color Name
- [x] **Focus Cast Bar**: Show Icon; Icon Side; Show Spell Name; Name Length; Show Cast Target; Show Time Left; Uninterruptible Shield; Show Who Interrupted; Interrupt Ready Tick; Class Color Tick; Hide Friendly Casts; Hide Uninterruptible Casts; Hide While Interrupt Is on Cooldown; Interrupted Fade; Cast Start Audio; Voice; Volume; Speech Rate; Speech Text; Apply Theme to Bar Colors; Class Color Ready; Color Uninterruptible Casts; Class Color Text
- [x] **GCD Tracker**: Only In Combat; Show in the World; Show in Dungeons; Show in Raids; Show in Battlegrounds; Show Icons; Direction; Time Shown; Fade From; Stack Overlapping Casts; Hidden Spells; Show Activity Bar; Downtime Summary; Activity Bar Height
- [x] **Healer Mana**: Show In; Show Yourself; Mark Drinking; Growth Direction
- [x] **Pet Tracker**: Warn While Passive; Warn While Unhappy; Warn on Low Pet Health; Low Health Below; Only In Combat; Only In Dungeons & Raids; Hide While Mounted; Missing Text; Passive Text; Unhappy Text; Low Health Text; Show Icon
- [x] **Spell Queue**: Spell Queue Window
- [x] **Stealth Reminder**: Only In a Group; Hide While Resting; Show While Stealthed; Show Cooldown; Druids; Out of Stealth Text; Stealthed Text
- [x] **Cooldown at Cursor**: Shown For
- [x] **Crosshair**: Only In Combat; Hide While Mounted; Only Out of Melee Range; Show in the World; Show in Dungeons and Raids; Show in Battlegrounds; Top Arm; Right Arm; Bottom Arm; Left Arm; Arm Length; Thickness; Gap; Centre Dot; Dot Size; Circle; Circle Size; Outline Width; Recolour Out of Melee Range; Recolour Outline; Recolour Arms; Recolour Dot; Recolour Circle; Repeat Every (s); Melee Spell ID
- [x] **Cursor in Window**: Keep Cursor In Window During Combat
- [x] **Mouse Ring**: Shape; Class Color Ring; Opacity In Combat; Opacity Out of Combat; Show Out of Combat; Hide While Right-Click Held; Hide While Away; Fade When Idle; Fade After (s); Idle Opacity; Border Width; Class Color Border; Centre Dot; Dot Size; Class Color Dot; GCD Sweep; Hide Ring Under the Sweep; Sweep Opacity; Sweep Delay (s); Class Color Sweep; Ready Matches Sweep; Cast Sweep; Class Color Cast Sweep; Trail; Trail Shape; Class Color Trail; Sparkle; Trail Size; Trail Length; Trail Duration (s); Trail Brightness; Recolour Out of Melee Range; Recolour Border; Recolour Ready Ring; Repeat Every (s)
- [x] **Default Damage Meter**
- [x] **Racial and Class Tracking**

### Milestone 6: Bars and macros

- [x] **Click Casting Button**
- [x] **Action bars: Importing**: Highest Rank; Import Macros; Import Keybinds; Fill In As You Learn; Import on New Character; Save on Logout
- [x] **Load on Its Own**: Entering a Dungeon or Raid; Joining a Battleground; Put Back on Leaving; On Reaching a Level; Level
- [x] **Action bars: New Spells**: Stop Auto Push Spells to Bars
- [x] **Spells on No Bar**
- [x] **Macros: Kept Current**
- [x] **Health Macro**: Health Priority
- [x] **Food Macro**: Food Only; Well Fed First
- [x] **Macros: Extra Lines**
- [x] **Focus Macro**: Announce Focus; Mark Focus; Focus Marker

### Milestone 7: Map and travel

- [x] **Object Highlights**: Effect; Brightness; Skill-Up Colors; Show Skill and Quest Line; Hide Icon Above Objects; Quest Item Sparkle
- [x] **Object highlights: Objects**
- [x] **Object highlights: When to Hide**: In Dungeons and Raids; On Nodes Your Skill Is Too Low For
- [x] **Object highlights: Detection**: Range; Look For Objects; Only Name What Is Lit; Interact Key
- [x] **Minimap Icons**: Only My Professions
- [x] **Gathered on the Map**
- [x] **Object highlights: Chests**: Chest Spots; Chest Alert
- [x] **Object highlights: Game Settings**: Put My Game Settings Back
- [x] **Map Options**
- [x] **Map Pins**
- [x] **Zone Info**: Recommended Details; Map Text Only; On-map Summary; Current-Zone Panel; Hide Panel in Combat; Current Zone Details; Dungeons & Raids; Fishing Details; Travel Connections; Herbs & Mining; Only My Professions; Map Text Size; Panel Scale
- [x] **Waypoint Pin**
- [x] **Flight Timer**: Land Early Button; Flight Time on Map
- [x] **Flight Point Reminder**: Color Flight Masters on the Map
- [x] **Lava Jumps**
- [x] **Boat and Zeppelin Timers**: Share Timings; Zone Timer

### Milestone 8: Groups

- [ ] **Group Finder Roles**
- [ ] **Player History**: Record Chats; Forget After; Notes on Tooltips; Clear History; Clear Notes
- [ ] **Your Card**: Gear Score; Boss Kills; Dungeon Quests; BiS Progress
- [ ] **On the Group Finder**: Show the Side Panel; Search All Languages; Set My Role When I Join; Sound When Someone Applies; Dim Groups That Declined Me
- [ ] **Group finder: Messages**: Ask to Join; Whisper on Invite; Invite Message; Reply to Whispers While Listed; Reply; Loot Rules
- [ ] **Group finder: Players**: Warn When an Avoided Player Joins
- [ ] **Share Your Stats**
- [ ] **Group inspect: Preview**
- [ ] **Group inspect: Key Binding**: Open Group Inspect
- [ ] **Instance tracker: This Hour**: Warn when this many are left
- [ ] **Run Timer**
- [ ] **Chat on Enter**
- [ ] **Instance tracker: Track Alts**
- [ ] **When You Leave**: Send It To
- [ ] **When You Reset**

### Milestone 9: PvP and raiding

- [ ] **PvP Auras**: Show Stacks; Show Time Left; Warn Before It Ends; Red Under; Blink When Red; Short Buffs; Up To; Only Magic Buffs; Max Buffs; Show Absorb; Crowd Control; Max Crowd Control; Debuffs; Max Debuffs; Focus Panel; Focus Macro; Focus Name; Focus Short Buffs; Focus Crowd Control; Focus Debuffs
- [ ] **Target auras: Crowd Control**: Other Crowd Control; Show Every Spell; Hide Every Spell
- [ ] **Target auras: Debuffs**: Spell IDs; Show Every Debuff; Hide Every Debuff
- [x] **Battleground Displays** (there before): Reset Positions
- [x] **Battleground Timers** (there before, but for the spirit healer): Spirit Healer; Flags Return; Enter Battleground; Battle Begins; Captures; Win Estimate
- [x] **Battleground History**: Clear History
- [x] **Flag Carriers** (there before)
- [x] **Enemy Team**
- [x] **PvP Flag**: Button Size
- [x] **Nearby Enemies**: Alert on New Enemies; Kill on Sight Alert; Kill on Sight List
- [ ] **Raid Cooldowns**: Sort By; Include My Own; Show In; Read Talents; Spell Tooltips; Click to Request; Clear Every Timer; Show a Sample
- [ ] **Raid Cooldowns Size**: Rows per Column; Show Timer
- [ ] **Cooldowns to Track**
- [ ] **Power Infusion Popup**: PI Target; Set From My Target; Seconds on Screen
- [ ] **Power Infusion Request**: Priest to Whisper; Set From My Target
- [ ] **Innervate Popup**: Innervate Target; Set From My Target; Seconds on Screen
- [ ] **Innervate Request**: Druid to Whisper; Set From My Target
- [ ] **Taunt Alerts**: Show In; Anyone's Taunt; Say Words; Words to Say; Tenths of a Second
- [ ] **Interrupts**: Kick Block; Send to the Raid; Count Casts On; Sound on My Kick; Say Words on My Kick; Words to Say; Cast Bar on My Kick; Show the Kicker; Step Through My Line; Practice on My Focus
- [ ] **Interrupts on the Nameplate**: On the Nameplate; Side
- [ ] **Interrupts Look**: Texture; Black Border; Number Size; Name Size; Name Gap; My Kick Now; My Kick Now, Number; My Kick Next; My Kick Next, Number; Not My Kick; Not My Kick, Number
- [ ] **Raid tools: Speech**: Volume; Speed; Only Speech on Dialog; Countdown Voice; Spell Name When Blank
- [ ] **Text Reminders**: Grow; Spell Icon
- [ ] **Bar Reminders**: Grow; Text X Offset; Text Y Offset
- [ ] **Icon Reminders**: Grow; Show Timer; Show Swipe; Timer Size; Text X Offset; Text Y Offset
- [ ] **Circle Reminders**: Shape; Show Background; Show Timer; Timer Size; Text X Offset; Text Y Offset
- [ ] **Encounter Power Bar**: Place the Bar
- [ ] **Boss Shield Bar**: Place the Bar
- [x] **Fight Probe**: Recorded Fights; Clear the Log
- [x] **Marker Bar**: Show; Button Size; Ready Check and Pull; Pull Timer
- [x] **Raid List** (in Consumables: Raid Ready, and its Shopping page): Open It; Yellow When in Bank or Mail; Show Only Missing Items; Open the List; Raid Ready; Smart Shopping; Put the Preset Back; Share This List; Use a Shared List

### Milestone 10: Gear and best in slot

- [x] **Marks on Items**: Show on Tooltips; Bag Marks; Gear Set Marks; Other Specs on Tooltips
- [x] **Drop Alert**: Alert For; Chat Line; Roll Frame Badge; Play Test; On-Screen Alert; Star; What Happened; Your Rank; The Slot; Where It Drops; How Much Stronger
- [x] **Best in slot: Lists**: Your List; Rankings For; Levels Ahead; PvP Gear; Hide Gear Needing Other Professions; Planned Enchants; Route Page
- [x] **Best in slot: Key Binding**: Open BiS List
- [x] **Character Panel**
- [x] **Slot Marks**: Item Level; BiS Marks; Enchant Dots; Enchant Text; Missing Enchants
- [x] **Inspect Panel**
- [x] **Gear Score**: Share My Score; On Player Tooltips; Scan Your Group; Scan Players Nearby; Grade Against
- [x] **Stat Weights**: Upgrades on Tooltips; All Specs on Tooltips; Percent of Item Replaced; Upgrade Marks; Healer Mana; Mana Upgrades; Plan for Other Characters; Fight Length; Your Spec; Your Weights

### Milestone 11: Training and talents

- [x] **Trainer Popup**: Glow New Abilities; Offer to Replace Lower Ranks; Check My Bars Now; Forget Kept Spells; Popup Position
- [x] **On the Way**: Level-Up Toast; Panel at the Trainer; Demon Books; Pet Abilities; Beasts Tab
- [x] **Training: Key Binding**: Open Training Planner
- [x] **Training: Window**: Mini Bar; Spellbook Tab
- [x] **Weapon Skills**: Weapon Skills Panel; Show All Known Skills; Show Unlearned Skills
- [x] **Talent Builds**: Builds; Followed Build
- [x] **Talent Overlay**: Glow on the Next Talent; Preview Full Build; Talent Window Panel

### Milestone 12: Professions

- [x] **Recipe Window**: Skill-up Thresholds; Skill-up Chances; Skill-up Plan; Plan Recipes You Can Train Later; Plan by Best Sale Price; Skill-up Plan to 300; Plan Recipes You Can Buy; Unlearned Recipes; Learned Recipe Vendors; Recipes to Learn; Next Rank Alert; Reagents in Bags; Reagents in Bank; Train Favorites; Favorites at the Top; Create Selected Recipe
- [x] **Craft Orders**: Suggested Tip
- [x] **Buying and Selling**: Crafting Profit; Profit in Recipe List; Price History; Recipe Availability Marks; Show ROI; Grey Below; Green From; Shift-Click Searches AH; Search AH Button; Buy on AH; Search Favorites AH; Manual Favorite Scans; Favorite Recipe Marks; Your Auctions; Shopping List; Dock Shopping List; Crafting Queue; Gathering Plan; Vendor Items on Shopping List; Buy Vendor Items Automatically; Make Your Own Reagents; Reagents; Your Alts' Professions; Alts on Recipe Tooltips; Crafts with Vendor Buys; Buy at Vendor
- [x] **Guild Crafters**
- [x] **Tracking Reminder**: Show in Dungeons and Raids; Include Find Fish
- [x] **Minimap Node Tooltips**
- [x] **New Herbs and Ores**
- [x] **Total Craft Timer**: Show Normal Cast Bar
- [x] **Disenchant Window**: Disenchant Next Item
- [x] **Trade Enchants**
- [x] **Disenchant Deals**: Detailed Deal Tooltips; Show on All Characters; Only At Auction House; Only When Worth Disenchanting

### Milestone 13: The market

- [x] **At the Auctioneer**: Market Tools; Full Window
- [x] **Market: Tabs**
- [x] **Market: Selling**: Post With Keys; Duration; Undercut; Undercut Percent; Undercut Amount; Ask Before a Bad Post; Starting Bid; Default Quantity
- [x] **My Auctions**: Items Ahead Allowed; Collect Mail
- [x] **Bags & Tooltips**: Bag Worth; Include Bank; Tooltip Lines; Tooltip Style; Stack Prices; Shift Swaps Stack Prices; Blackwater Price; Average Price; Craft Costs; Craft Cost Line; Your Buy Price; Your Sell Rate; Your Sold and Expired; Fills Crates and Writs; Mailbox Total; Best Way to Sell; Auction Margin
- [x] **Disenchant Deals**
- [x] **Watch List**: Watch Alerts
- [x] **Cheap Upgrades**: Cheap Upgrades
- [x] **Crates & Writs**: Crates & Writs; Accept and Hand In; Writs to Hand In; Buy Up To; Ask Above Usual
- [x] **Sniper**: Sniper; Up to Market Value; Watch List Only; Vendor Flips; Sound on a Find
- [x] **Market: Ledger**: Record Gold
- [x] **Market: Key Binding**: Open The Market; Cancel Next Undercut Auction
- [x] **Auction Prices**: Scan Prices Button; Auction House Price; Waylaid Crate Prices; Craftsman's Writ Prices; Sold by Vendors; Capture Other Addons' Scans; Scan on Opening; Scan When Older Than; Page by Page Only; Prices for Other Addons; Auctionator Prices; TSM Prices; Prices From; Guild Price Data

### Milestone 14: Bag windows

- [x] **Bag Window**: Group by Type; Columns; Show Reagent Bag; Show Keyring Button; Use for the Bank; Use for the Guild Bank; Dock Bag Space
- [x] **Bags: Look**: Theme; Sections; Slot Size; Fold Empty Slots; Fill From the Top
- [x] **Bags: Sorting**: Sorter; Order; Sort on Close
- [x] **Item Marks**: Item Level; Bind on Equip; Junk Coin; Padlock

### Milestone 15: Journal and discovery

- [x] **Discovery: Tracker**
- [x] **Discovery: Tracker**
- [x] **Field Journal**
- [x] **Library books: Tracker**: Always Show
- [x] **Nearby Alert**: Range; Ping Sound; Chat Line
- [x] **Library books: Waypoints**: Open the Map; Nearest Book
- [x] **Library books: Key Binding**: Open Discovery
- [x] **Quest list: Key Binding**: Open Quest List
- [x] **Quest list: Quests**: Hide Done; Keep Quest History
- [x] **Quest Tooltips**
- [x] **Quest Nameplates**
- [x] **Share Quest Progress**
- [x] **Rares**: Hide Killed Rares
- [x] **Rare Alerts**: Alert for Killed Rares; Skull on Click; Sound in Dungeons and Raids; Test Alert
- [x] **Dungeon journal: What It Lists**
- [x] **Dungeon Pages**: Map Size
- [x] **Item Tooltips**
- [x] **Dungeon journal: Favourites**
- [x] **Dungeon journal: Rare Alert**
- [x] **Run Panel**: Compact; Lock Window; Window Scale; Runs Tab; Show or Hide Run Panel; Run Sharing; Follow the Group Leader's Run
- [x] **Speedrun Splits**: Window Scale
- [x] **Dungeon journal: Key Binding**: Open Dungeon Journal
- [x] **Dungeon journal: Quests**: Hide at Max Level; Hide the Game's Quest Tracker
- [x] **Dungeon journal: Window**: Window Scale
- [x] **Beside the World Map**
- [x] **Boss Loot at Cursor**: Boss Loot at Cursor

### Milestone 16: Planning, routes and extras

- [ ] **Aim Trainer**: Mode; Play Now; Pulsing Targets; Hit Sound; Share My Scores; Clear Leaderboard; Reset Records
- [ ] **Block Drop**: Play Now; Block Drop Position; Reset Best
- [ ] **Daily Word**: Play Now; Daily Word Position
- [ ] **Flight Games**: On Flights; Daily Word First
- [ ] **Quiz**: Quiz at the Campfire; Open the Quiz; Quiz Position
- [ ] **Journeys: Routes**: Use the Hearthstone; Hearthstone Must Save; Use Class Teleports; Journeys to Tracked Quests; Journeys to Map Pins; Waypoint Only Where Steps End; Learn Lifts as You Ride; Route on the Minimap; Route on the World Map
- [ ] **Journey Card**: Growth Direction

### Left out

- [ ] **Your Badge**: Claim; Show My Character Code
- [ ] **Supporter Badges**: Chat Badges; Hover Card; Tooltip Line; Group Banner; No Banner For Guild Members; Show My Character Code
