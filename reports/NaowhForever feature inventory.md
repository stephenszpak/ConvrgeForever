# NaowhForever feature inventory

Everything NaowhForever does, read from its source, so we can pick what to build into ConvrgeForever.

- **Source:** `github.com/naowh-gaming/NaowhForever`, commit `d720605` (19 Dec 2026), version 2.5.0, TOC `## Interface: 16001`.
- **How it was read:** the feature switch list (`Core/Features.lua`), the settings window layout (`Core/Options/Categories.lua`), the README, and every settings card in the code (257 cards, about 1,280 options). The appendix lists every card with its options.
- **"On" / "off"** below is the switch's default in `Core/Features.lua`. The README says every module starts off and the onboarding (Recommended or Everything Enabled) then switches things on, so what is on for you depends on the setup you picked.
- **Licence:** NaowhForever is all rights reserved. This list is what it does, not how. Anything we build is written from scratch.

## How NaowhForever is split up

One core addon plus 12 load-on-demand modules and 8 data addons:

| Addon | Holds |
| --- | --- |
| `NaowhForever` (Core, Shared) | The window, Home, search, profiles and setups, onboarding, HUD Editor (move every on-screen element), themes, supporter badges, waypoint arrow, EllesmereUI / RestedXP / Polestar / Zygor integrations, planning reports |
| `NaowhForever_QoL` | Top Bar, tooltips, map, loot, bags helpers, mail, vendors, questing, group helpers, XP bars, combat extras, cursor, travel, flight games, object highlights |
| `NaowhForever_Combat` | Gear Sets, Trinket Bar, Buff Reminders, Campfire, Low Health, Consumable Bar, Blessings, Threat Meter, PvP, Swing Timer, Druid Mana, Raid Debuffs |
| `NaowhForever_Utilities` | Macros, Action Bars, Group Inspect, Group Finder, Instance Tracker, Journeys, Tracking Reminder, Undermine Real reminder |
| `NaowhForever_RaidTools` | Boss reminders, Marker Bar, Raid List, Raid Ready, Raid Cooldowns, PI and Innervate requests, Taunt Alerts, Interrupts |
| `NaowhForever_BiS` | BiS List, Stat Weights, Gear Score, Character Panel, Inspect Panel |
| `NaowhForever_DungeonJournal` | Dungeon Journal, faction pages, Run Panel, Speedrun Splits, Dungeon Quest Tracker |
| `NaowhForever_Discovery` | Quest List, Rares, Library Books, Sleeping Bag chain, Attunements, Field Journal |
| `NaowhForever_Training` | Training Planner, talent builds, weapon skills |
| `NaowhForever_Professions` | Profession window, shopping list, craft queue, disenchanting, gathering |
| `NaowhForever_Market` | Auction house panel: sell, buy, sniper, ledger, crates and writs |
| `NaowhForever_Bags` | Bag, bank and guild bank windows |
| Data addons | `AuctionData`, `BiSData`, `DiscoveryData`, `DungeonJournalText`, `JourneysData`, `MarketData`, `ProfessionsData`, `SearchIndex`, `Locales` |

## What ConvrgeForever already has

| ConvrgeForever module | NaowhForever feature it matches | Notes |
| --- | --- | --- |
| Stash | Alt Item Counts, Characters, Material Finder | Already a declared twin (partial) |
| Fishing | One-Key Fishing | Declared twin. Naowh adds lure, fishing gear swap, louder splash, auto loot while fishing |
| Carrot | Gear Sets > Automatic Swaps (mounted) | Declared twin |
| Gear | Gear Sets, Trinket Bar | Naowh has no slayer sets or imbue button; it has a trinket queue and form/stance/rest/gathering rules |
| Gold | Loot Feed's gold per hour, Market Ledger, Gold Dashboard, Account Analytics | Ours tracks by source and day |
| Group Finder (LFG) | Group Finder | Naowh adds player cards, liked/avoided players, auto whispers |
| BG Timers | PvP > Battlegrounds (timers, flag carriers) | Declared twin. Naowh adds history and enemy team list |
| Turn-ins | Quests > Hand In Quests | Declared twin (partial) |
| Consumables | Raid List, Raid Ready, Smart Shopping, Buff Reminders | Different angle on the same job |
| Time Played | XP per Hour's played time, Characters | |
| Class (Shaman, Hunter) | Training Planner's pet abilities and Beasts tab | Naowh's class tools are Paladin (Blessings), Druid (Druid Mana), stealth and pet reminders |
| Sixty (hidden) | BiS List | |

So the modules that pause today when NaowhForever's twin is on (Fishing, Carrot, BG Timers) and the partial ones (Stash, Turn-ins) are the first to free up: if you switch those NaowhForever features off, ours take over with no new code.

## The full list, by NaowhForever's own settings categories

### Interface

- **Top Bar** (on): a bar across the top of the screen with buttons for friends, guild, professions and your addons, around an optional clock, FPS and latency. Optional text for gold, bag space, durability and XP (all off).
- **Tooltips** (on): spell, item, NPC and quest IDs on tooltips, a copy card with the Wowhead link on a shortcut, `/copy` for the text under the mouse (Global Copy, off).
- **Mana Efficiency** (off): healing or damage per mana, per second, on spell tooltips, with a report window.
- **Creature Abilities (Scout)** (off): a creature's abilities, armor, immunities and resistances on its tooltip; pet family; an alert when a beast has a higher rank to teach.
- **Names Over Heads**: switches for player titles, guild names, guild ranks, and pet, guardian and totem names for friends and enemies.
- **Supporter Badges** (chat badge, hover card and tooltip line on; group banner off).
- **UI Clutter** (all off): hide red error text, tutorials, "screen captured" text, alert pop-ups, event toasts, zone text, the bag bar, drunk blur; skip cinematics.
- **Trade Spam Filter** (off): hides portal, summon, guild recruiting, boost and gold seller spam, repeated messages and your own words, in Trade and optionally General and LFG.
- **Mute Sounds** (off): auction house bell, spell fizzle, mechanostrider, ghost wolf, chicken emote.
- **Minimap Buttons** (off): gathers addon minimap buttons into one button.
- **HDR** (off): the game's HDR and peak brightness settings.
- **Console Variables** (off): a window of every console variable, with pinned ones, export and import.
- **Game Windows** (off): drag the game's windows by the title bar, Ctrl-scroll to resize; places are saved.

### Character & Gear

- **BiS List** (on): best-in-slot list on a paperdoll, ranked picks per slot, where each drops, a route page, list import/export, PvP gear, planned enchants. Marks on tooltips, bag items and gear set items. **Drop Alert** when a pick is up for a roll or looted.
- **Stat Weights** (off): per-spec stat weights, "+9% upgrade" on tooltips, upgrade arrows on quest rewards, merchants, loot and the auction house, healer mana maths, planning for alts.
- **Gear Score** (on): one number per character, on player tooltips, shared with group and guild, background scans of group and nearby players.
- **Character Panel** (on): the character window restyled, with slot marks (item level, BiS star, enchant dots, enchant text, missing enchants).
- **Inspect Panel** (on): the inspect window restyled with score, gear check, talents and history.
- **Gear Sets** (on): a bar with a button per equipment set; swap weapons in combat; click again to take off. **Automatic Swaps**: a set for mounted, resting, a form or stance, and gathering mode, with exclusions per rule.
- **Trinket Bar** (off): movable trinket slots, right-click picker, cooldowns. **Trinket Queue** and **Trinket Ready Alert** (off).
- **Durability** (off): text on screen below a threshold.
- **Gear Reminders** (off): worn gear reminder, fishing pole still equipped, Argent Dawn commission, missing weapon.
- **Planning reports**: Upgrade Planner, Gear Gap Analysis, Upgrade Roadmap, Character Command Center, Account Analytics.

### Leveling & Training

- **XP Bar** (on): replaces Blizzard's bar; quest XP and rested drawn past the fill, texts in eight spots, hunter pet XP, effects on level up and hand-in.
- **Reputation Bar** (off): the same look for the watched faction.
- **XP per Hour** (on): a card with XP per hour, time to level, played time, session length, level history, comparing characters.
- **Group XP** (off): a bar per group member with their level progress.
- **Watch List** (off): a small window of reputations, currencies and items you pick.
- **Training Planner** (on): what you can train now, what each level brings and costs, the way to the nearest trainer, a level-up toast, a panel beside the trainer, a mini bar. Off by default: spellbook tab, warlock demon books, pet abilities, Beasts tab, weapon skills panel.
- **Talent Builds** and **Talent Overlay** (off): save, share and follow builds; glow on the next talent.
- **Trainer Popup** (on): lists what you just learned, drag onto bars, offers to replace lower ranks.
- **Talent Points**, **Unspent Legacy Points** (off): on-screen text while you have points to spend.
- **Click Casting Button** (off): a button under the spellbook for the game's click casting window.

### Action Bars & Macros

- **Action Bars** (on): bar sets saved by name, with macros and keybinds, shared as text, loaded on their own in a dungeon, battleground or at a level; backups; "spells on no bar" notice (off); stop the game pushing new spells to bars.
- **Macros** (on): macros the addon keeps current: NF Health (best healthstone or potion), mana, NF Food and Drink (conjured first, Well Fed first), bandage, trinket 1 and 2, focus (announce, mark). A macro library, a builder and sharing.

### Buffs & Consumables

- **Buff Reminders** (on): icons for missing food, flask, elixir and scroll buffs and your own class buff (on); missing raid buffs in the group, with range (off); Elemental Attractor (on); weapon enhancement, Sleeping Bag, other buffs (jujus, Zanza), consumable timers, profession cooldowns (off).
- **Low Health** (on): a healing item's icon when your health drops below a threshold, in combat too.
- **Buff Thank You Message** (off): whispers thanks for a class buff.
- **Consumable Bar** (off): a bar of consumables with keys, cooldowns, hide rules and smart "best item" buttons.
- **Food & Drink Bar** (off): best food and drink in your bags.
- **Campfire** (on): camp bonuses and time left, refresh reminder, click to sit, Sleeping Bag button. **Camp Nearby** alert (on).

### Quests & Exploration

- **Quests** (accept, hand in, pick from NPCs, saved rewards and share with group on; skip grey quests off), with a modifier key.
- **NPC Gossip** (off): picks the only option of a vendor, trainer, banker and so on.
- **Announce Quest Progress** (off), **Quest Levels in Chat** (off).
- **Quest List** (Discovery, off): every quest of every zone for your character, chains, quest history, map and minimap pins, quest tooltips, quest nameplate icons, party progress sharing.
- **Rares** (off): every rare by zone on the map, an alert card with sound when one is near, skull on click.
- **Attunements** (off): key and attunement chains with a tracker and map pins.
- **Collections** (off): Library Books (tracker, nearby alert, nearest book waypoint), Cozy Sleeping Bag chain, Field Journal (fish, herbs, dishes).
- **Planning reports**: What Should I Do Next?, Reputation Planner, Attunement Tracker.

### Map & Travel

- **World Map**: unexplored areas revealed (on), full color, zone levels, fishing levels, quest area tint, Skyborne spots (off).
- **Zone Info** (off): zone summaries on the map and a current-zone panel: dungeons, fishing, travel, herbs and mining.
- **Map Pins** (on): town pins for your faction (trainers, mailboxes, spirit healers, travel), zone exits.
- **Waypoint Pin** (on): an in-world marker with distance, walking time, arrival sound, edge arrow; can follow RestedXP, Polestar, Zygor or quest objectives (off).
- **Journeys** (off): a route planner using flights, ships, hearthstone and class teleports, with a step card and the route on the map and minimap.
- **Find**: search for a place or NPC.
- **Flight Timer** (on): flight time on a card with stops and a land-early button. **Flight Point Reminder** (off). **Boat and Zeppelin Timers** (off), shared with other players.
- **Lava Jumps** (off): a bar for the next lava tick.
- **Object Highlights (Glimmer)** (off): herbs, ore, chests and quest objects light up; minimap icons of node spots; gathered spots on the map; chest spots and alert.
- **Flight Games**: Quiz (on, also at campfires), Aim Trainer (on), Daily Word (off), Block Drop (off).

### Crafting & Market

- **Professions** (on): its own profession window with unlearned recipes, skill-up thresholds, chances and plan, recipe finder, reagents in bags and bank, favorites, craft orders from another player's link, crafting profit and ROI, price history, shopping list, craft queue, gathering plan, vendor buys, alts' professions, guild crafters, total craft timer (all off by default).
- **Gathering**: tracking reminder for Find Herbs/Minerals/Fish, minimap node tooltips with skill needed, a toast for newly gatherable nodes (off).
- **Fishing**: One-Key Fishing (off) with double right-click, lure, fishing gear swap; Louder Splash (off); Auto Loot While Fishing (off).
- **Enchanting**: Disenchant window, Trade Enchants (one-click enchant in the trade window), Disenchant Deals (off).
- **The Market** (off): a panel beside the auction house: sell with undercut rules, cancel undercut auctions, Buy tab with watch list, cheap upgrades, sniper, crates and writs, ledger, mail collect, farm and reagent pages, two-week price charts.
- **Auction Prices** (on): prices on tooltips from your own scans, scan button, vendor-sold marks, prices answered to other addons (Auctionator and TSM APIs), guild price sharing.
- **Bag Worth and tooltip lines**: stack prices, craft costs, your buy price, best way to sell.
- **Planning reports**: Material Finder, Gold Dashboard.

### Bags, Loot & Mail

- **Bag Window** (off): one-window bags, bank and guild bank with sections, themes, sorting, item marks, padlock.
- **Loot Feed** (on): looted items on screen with value; money, quest rewards, reputation, kill XP; **Gold per Hour** box, farm zones and history; **Loot Alert** by quality; hide Blizzard's loot window (off).
- **Faster Auto Loot** (on); type DELETE for you, leave BoP items, skip BoP confirmation (off); lockbox skill on tooltips (off).
- **Loot Rolls** (off): a window of who rolled what. **Roll Bars** (off): restyled Need/Greed/Pass popups.
- **Characters** (off): each character's level, gold, gear, lockouts and cooldowns (Alt Dashboard). **Task List** (off): ready cooldowns and mail.
- **Undermine Real Reminder** (off).
- **Bag Space** (off): the cheapest items in your bags as a row, click to sell or delete. **Destroy Cheapest Item** (off) when loot does not fit.
- **Junk Marker** and **Bank Marker** (off): mark items to sell or bank with a modifier. **Bank by Group** (off).
- **Vendors**: Auto Repair (on), Auto Sell Junk (on), Bulk Buy (off), Quest Reward Sell Price (off).
- **Restock Reminder** (on): what you are short on when you reach a town: class reagents, ammo, food and drink, soul shards, junk and full bags; buys at vendors.
- **Mail & Alts** (off): Alt Item Counts, Alts button on mail, quick attach, mark for mail, mail by group, mail expiry warning.

### Combat

- **Threat Meter** (on): threat bars for the group, a warning sound (off), focus tracking (off).
- **Default Damage Meter** (off): the game's own meter restyled and resized.
- **Combat Alert** (on): text on entering and leaving combat. **Combat Timer** (off).
- **Swing Timer** (on): main hand, off hand and ranged bars; queued attack color, seal colors and swing end window (on); auto shot window, cast clip marker, target swing timer (off).
- **GCD Tracker** (off): recent casts as scrolling icons with a downtime bar.
- **Focus Cast Bar** (off): your focus's casts, colored by whether your interrupt is ready, with speech.
- **Spell Queue**: the spell queue window setting.
- **Co-Tank Frame** (on): the other tank's health and debuffs. **Healer Mana** (off): the group's healers and their mana.
- **Cursor**: Cooldown at Cursor, Crosshair, Mouse Ring (GCD and cast sweep, trail), keep cursor in window during combat (all off).
- **Your Class**: Blessings (Paladin, on), Druid Mana (off), Stealth Reminder (rogue, druid; off), Pet Tracker (hunter, warlock; off), Racial and Class Tracking reminder (off).
- **Speedrun Splits** (off). **Combat Prep** report.

### Dungeons & Groups

- **Dungeon Journal** (on): every dungeon and raid, bosses, loot, your BiS marked, quests, boss tips, kill counts, dungeon maps, faction and quartermaster pages, item sources on tooltips, favourites, loot finder, rare alert, journal beside the world map. Off by default: crafting, item sets, PvP guide, entrance pins, party quests.
- **Run Panel** (on): run time, gold, XP and bosses against your best; run sharing and sync (off).
- **Dungeon Quest Tracker**.
- **Instance Tracker** (off): hourly instance cap warning, run timer, chat on enter, leave and reset, alts' visits.
- **Group Finder** (off): a side panel on the game's finder with player cards (score, kills, quests, BiS), auto role, auto whispers, liked and avoided players. **Group Finder Roles** (off). **Chat Zones** (off). **Who Zones** (on).
- **Group Inspect** (off): everyone's Gear Score, gear, talents and stats in one window.
- **Group helpers** (off): on-screen invite and disband buttons, Whisper Invite, Always Free for All, Decline Requests (duels, party invites), Auto-Accept Layer Swap, Auto Accept (summons, resurrections, release in battlegrounds), Player History with notes.
- **Raid Debuffs** (off): one icon per raid debuff on your target.

### PvP (off)

- **Target Auras**: your target's short buffs, crowd control and chosen debuffs as large icons, plus a focus panel.
- **Battlegrounds**: timers, win estimate, history with win rate, flag carriers, enemy team list.
- **PvP Flag** button. **Nearby Enemies** list with Kill on Sight alerts.

### Raiding

- **Reminders** (on): per-boss reminders for Hyjal Summit, The Barrow Deeps and Onyxia's Lair as text, bars, icons, circles or speech, set off by your boss mod. Encounter Power Bar (on), Boss Shield Bar (off), Fight Probe.
- **Marker Bar** (off): raid target and world markers, ready check, pull timer.
- **Raid List** (off): named consumable shopping lists; **Raid Ready** checklist; **Smart Shopping**.
- **Raid Cooldowns** (off): the group's defensives, externals, combat res, taunts and interrupts.
- **PI & Innervate** (off): request macros and a popup for the caster.
- **Taunt Alerts** (off), **Interrupts** (off): a kick rotation, on the nameplate too.
- **Planning reports**: Checklist, Weekly Reset Planner, Session Summary, Performance.

### Core, around everything

- Home with pinned windows, Today in Azeroth, Smart Home, recent windows, Universal Search (all off).
- Profiles: switch, copy, share as text; two setups (Recommended, Everything Enabled); onboarding.
- HUD Editor: move, group, snap and save layouts for every on-screen element.
- Themes and accent colors; EllesmereUI palette and window skin; RestedXP themes and window; Polestar and Zygor waypoints.
- A button on the game menu (on). Patch notes and credits pages.

## What stands out as worth building

These are the pieces that NaowhForever does and ConvrgeForever does not, sorted by how well they fit a small `/cf` module. This is a starting list for you to pick from, not a decision.

**Small, self-contained (a day or less each)**

- Vendors: auto repair, auto sell junk, bulk buy
- Quests: accept, hand in, pick from NPCs, saved rewards (extends Turn-ins)
- Auto accept: summons, resurrections, release in battlegrounds, layer swap
- Decline duels and party invites; Whisper Invite; Always Free for All
- UI Clutter switches; Mute Sounds
- Durability warning; Talent Points text; Combat Alert; Combat Timer
- Faster auto loot; type DELETE for you
- Tooltip IDs
- Who Zones; Quest Levels in Chat; Announce Quest Progress
- Fishing extras: lure, louder splash, auto loot while fishing (extends Fishing)
- Restock Reminder (overlaps Consumables' counting)

**Medium (a few days each)**

- XP Bar, Reputation Bar and XP per Hour
- Loot Feed with gold per hour (Gold already has the money side)
- Swing Timer
- Threat Meter
- Buff Reminders and Low Health (Consumables already reads buffs)
- Trade Spam Filter
- Minimap Buttons
- Bag Space row, Junk Marker
- Flight Timer
- Trainer Popup
- Trinket Bar and queue (extends Gear)
- Instance Tracker
- Mail helpers (Stash already knows alts)
- Raid Marker Bar; Interrupt and cooldown tracking

**Large, mostly data (weeks, and the data is NaowhForever's own)**

- BiS List, Stat Weights, Gear Score
- Dungeon Journal
- Discovery: Quest List, Rares, Books, Attunements
- Training Planner
- Professions window and The Market
- Bags window
- Boss reminders
- Journeys

The large ones lean on data files NaowhForever built and owns. We would have to gather that data ourselves (Wowhead's Forever database, as we did for Hunter beasts and Consumables), so they are the ones to keep using NaowhForever for.

## Appendix: every settings card and its options

One line per card: **name** and `[switch, default]` where it has its own switch, then its options. What each card does is in the list above and on the card itself in `/nf`; NaowhForever's own wording isn't copied here. Plain size, font, color and position options are left out. Cards whose options are built at runtime show none.


### Bags / UI

- **Bag Window**
  - Options: Group by Type; Columns; Show Reagent Bag; Show Keyring Button; Use for the Bank; Use for the Guild Bank; Dock Bag Space
- **Look**
  - Options: Theme; Sections; Slot Size; Fold Empty Slots; Fill From the Top
- **Sorting**
  - Options: Sorter; Order; Sort on Close
- **Item Marks**
  - Options: Item Level; Bind on Equip; Junk Coin; Padlock

### BiS / BiS

- **Marks on Items**
  - Options: Show on Tooltips; Bag Marks; Gear Set Marks; Other Specs on Tooltips
- **Drop Alert** `[bisLootAlert, on]`
  - Options: Alert For; Chat Line; Roll Frame Badge; Play Test; On-Screen Alert; Star; What Happened; Your Rank; The Slot; Where It Drops; How Much Stronger
- **Lists**
  - Options: Your List; Rankings For; Levels Ahead; PvP Gear; Hide Gear Needing Other Professions; Planned Enchants; Route Page
- **Key Binding**
  - Options: Open BiS List

### BiS / CharacterPanel

- **Character Panel** `[characterPanel, on]`
- **Slot Marks** `[characterPanelSlotMarks, on]`
  - Options: Item Level; BiS Marks; Enchant Dots; Enchant Text; Missing Enchants

### BiS List/Character

- **Inspect Panel** `[inspectPanel, on]`
- **Gear Score** `[naowhScore, on]`
  - Options: Share My Score; On Player Tooltips; Scan Your Group; Scan Players Nearby; Grade Against

### BiS List/Settings

- **Stat Weights**
  - Options: Upgrades on Tooltips; All Specs on Tooltips; Percent of Item Replaced; Upgrade Marks; Healer Mana; Mana Upgrades; Plan for Other Characters; Fight Length; Your Spec; Your Weights

### Combat / AuraBuffs

- **Buffs & Consumables**
- **Campfire** `[campfire, on]`
  - Options: Style; Show Camp Timer; Show Refresh Reminder; Glow When Refresh Needed; Click the Fire to Sit; Show Only When Low; Show Under; Show in Dungeons and Raids; Bonus Icons; Hidden Bonuses; Show Active Camp Buffs; Buff Text Size; Buff Text Position; Sleeping Bag Position; Always Show Sleeping Bag; Bar Outline; Play a Sound to Refresh
- **Camp Nearby** `[campNearbyAlert, on]`
  - Options: Alert Under; Fade; Alert Size
- **Low Health** `[lowHealth, on]`
  - Options: Show Below; Item; Show When Out

### Combat / Blessings

- **Blessing Bar**
  - Options: Aura Button; All Auras; Righteous Fury Button; Auto Buff Button; Seal Button; Auto Buff Greater First; Player List; Player List Side; Show Tooltips; Class Buttons; Class Labels; Class Label Style; Minutes Left; Smart Blessings; Respect Blessing Time; Wait for Players; Share with PallyPower; Use in Party; Use When Solo; Hide the Bench; Hide Blessed Classes; Hide in Combat; Button Size; Button Spacing; Aura / Class Gap; Class Buttons Per Row; New Rows Below; Apply Theme to Status Colors; Button Border; Bar Background; Background Opacity; Window Size; Next Blessing; Next Greater Blessing
- **Anchor**

### Combat / ConsumableBar

- **Bar**
- **Adding Items**
- **Anchor**

### Combat / DruidMana

- **Mana Bar**
  - Options: Cat Form; Bear Form; Travel Form; Aquatic Form; Moonkin Form; Caster Form; Only in Combat; Format
- **Anchor**
- **Five Second Rule** `[fiveSecond, on]`
  - Options: Line Under the Bar; Countdown; Regen Spark
- **Powershifting** `[powershift, on]`
  - Options: Shift Cost on the Bar; Shifts Left; Show Missing Mana

### Combat / GearSets

- **Gear Set Bar** `[gearBarVisible, on]`
  - Options: Button Size; Growth Direction; Show
- **Equipping**
  - Options: Swap Weapons in Combat; Click Again to Take Off; Weigh by the Set's Spec
- **Automatic Swaps**
- **Swap Exclusions**
- **Trinket Bar** `[trinketBar, off]`
  - Options: Slots; Growth Direction; Picker Side; Show Cooldowns; Cooldown Numbers; Square Icons
- **Trinket Queue**
  - Options: Trinket Queue; Trinket Ready Alert

### Combat / PvP

- **PvP Auras** `[auras, on]`
  - Options: Show Stacks; Show Time Left; Warn Before It Ends; Red Under; Blink When Red; Short Buffs; Up To; Only Magic Buffs; Max Buffs; Show Absorb; Crowd Control; Max Crowd Control; Debuffs; Max Debuffs; Focus Panel; Focus Macro; Focus Name; Focus Short Buffs; Focus Crowd Control; Focus Debuffs
- **Crowd Control**
  - Options: Other Crowd Control; Show Every Spell; Hide Every Spell
- **Debuffs**
  - Options: Spell IDs; Show Every Debuff; Hide Every Debuff

### Combat / RaidDebuffs

- **Debuff Bar**
  - Options: Show; Highlight Missing; Show Stacks; Show Time Left; Warn Before It Ends; Red Under; Blink When Red
- **Debuffs**

### Combat / SwingTimer

- **Bars**
  - Options: Main Hand; Off Hand; Ranged; Show; Hide When Idle; Bar Spacing; Deplete Fill; Show Time; Show Weapon Label; Show Spark; Range Check; Out of Range Opacity; Class Colors; Apply Theme to Bar Colors
- **Queued Attacks** `[queueHighlight, on]`
- **Seal Colors** `[sealColors, on]`
  - Options: Seal of Righteousness; Seal of the Crusader; Seal of Command; Seal of Justice; Seal of Light; Seal of Wisdom; Seal of Fury; Seal of Martyrdom
- **Target Swing Timer** `[targetSwing, off]`
- **Swing End Window** `[swingWindow, on]`
  - Options: Window Length; Add Latency
- **Auto Shot Window** `[autoShotWindow, off]`
- **Cast Clip Marker** `[castClip, off]`

### Combat / ThreatMeter

- **Meter**
  - Options: Focus Tracking; Track; Show; Percent Of; Ignore Pets; Maximum Entries; Window Height; Lock Window; Show Target Name; Status Line; Grow Upward; Background Opacity; Row Height; Row Spacing; Show Threat; Show Percent; Class Icons; Rank Numbers; Highlight Your Row; Bar Opacity; Color Your Bar; Apply Theme to Your Bar; Color the Tank; Aggro Line; Show It on Screen
- **Warning Sound** `[warnSound, off]`
  - Options: Warn At; Not While Tanking

### Consumable Bar/Item

- **Item**
  - Options: Key; Hide in Combat; Hide After Use; Tracks; Show Before It Ends; Show With; Custom Text; Text; Outside the Icon

### Core / Badges

- **Your Badge**
  - Options: Claim; Show My Character Code

### Core / Profiles

- **Setups**
  - Options: Setup; Onboarding; Before Onboarding

### Discovery / UI

- **Tracker** `[attuneTracker, off]`
- **Tracker** `[bagTracker, off]`
- **Field Journal** `[fieldJournal, off]`

### Discovery/Library Books

- **Tracker** `[tracker, off]`
  - Options: Always Show
- **Nearby Alert** `[nearbySound, off]`
  - Options: Range; Ping Sound; Chat Line
- **Waypoints**
  - Options: Open the Map; Nearest Book
- **Key Binding**
  - Options: Open Discovery

### Discovery/Quest List

- **Key Binding**
  - Options: Open Quest List
- **Quests**
  - Options: Hide Done; Keep Quest History
- **Quest Tooltips** `[unitTips, off]`
- **Quest Nameplates** `[nameplateQuests, off]`
- **Share Quest Progress** `[partyProgress, off]`

### Discovery/Rares

- **Rares**
  - Options: Hide Killed Rares
- **Rare Alerts** `[rareAlert]`
  - Options: Alert for Killed Rares; Skull on Click; Sound in Dungeons and Raids; Test Alert

### DungeonJournal / UI

- **What It Lists**
- **Dungeon Pages**
  - Options: Map Size
- **Item Tooltips**
- **Favourites**
- **Rare Alert** `[rareAlert]`
- **Run Panel** `[runPanel, on]`
  - Options: Compact; Lock Window; Window Scale; Runs Tab; Show or Hide Run Panel; Run Sharing; Follow the Group Leader's Run
- **Speedrun Splits** `[speedrunSplits, off]`
  - Options: Window Scale
- **Key Binding**
  - Options: Open Dungeon Journal
- **Quests**
  - Options: Hide at Max Level; Hide the Game's Quest Tracker
- **Window**
  - Options: Window Scale
- **Beside the World Map**
- **Boss Loot at Cursor**
  - Options: Boss Loot at Cursor

### Market / UI

- **At the Auctioneer**
  - Options: Market Tools; Full Window
- **Tabs**
- **Selling**
  - Options: Post With Keys; Duration; Undercut; Undercut Percent; Undercut Amount; Ask Before a Bad Post; Starting Bid; Default Quantity
- **My Auctions**
  - Options: Items Ahead Allowed; Collect Mail
- **Bags & Tooltips**
  - Options: Bag Worth; Include Bank; Tooltip Lines; Tooltip Style; Stack Prices; Shift Swaps Stack Prices; Blackwater Price; Average Price; Craft Costs; Craft Cost Line; Your Buy Price; Your Sell Rate; Your Sold and Expired; Fills Crates and Writs; Mailbox Total; Best Way to Sell; Auction Margin
- **Disenchant Deals**
- **Watch List**
  - Options: Watch Alerts
- **Cheap Upgrades**
  - Options: Cheap Upgrades
- **Crates & Writs**
  - Options: Crates & Writs; Accept and Hand In; Writs to Hand In; Buy Up To; Ask Above Usual
- **Sniper**
  - Options: Sniper; Up to Market Value; Watch List Only; Vendor Flips; Sound on a Find
- **Ledger**
  - Options: Record Gold
- **Key Binding**
  - Options: Open The Market; Cancel Next Undercut Auction

### Professions / UI

- **Recipe Window**
  - Options: Skill-up Thresholds; Skill-up Chances; Skill-up Plan; Plan Recipes You Can Train Later; Plan by Best Sale Price; Skill-up Plan to 300; Plan Recipes You Can Buy; Unlearned Recipes; Learned Recipe Vendors; Recipes to Learn; Next Rank Alert; Reagents in Bags; Reagents in Bank; Train Favorites; Favorites at the Top; Create Selected Recipe
- **Craft Orders** `[craftOrders, off]`
  - Options: Suggested Tip
- **Buying and Selling**
  - Options: Crafting Profit; Profit in Recipe List; Price History; Recipe Availability Marks; Show ROI; Grey Below; Green From; Shift-Click Searches AH; Search AH Button; Buy on AH; Search Favorites AH; Manual Favorite Scans; Favorite Recipe Marks; Your Auctions; Shopping List; Dock Shopping List; Crafting Queue; Gathering Plan; Vendor Items on Shopping List; Buy Vendor Items Automatically; Make Your Own Reagents; Reagents; Your Alts' Professions; Alts on Recipe Tooltips; Crafts with Vendor Buys; Buy at Vendor
- **Guild Crafters** `[guildCrafters, off]`
- **Tracking Reminder** `[gatherReminder, off]`
  - Options: Show in Dungeons and Raids; Include Find Fish
- **Minimap Node Tooltips** `[nodeIcons, off]`
- **New Herbs and Ores** `[nodeToast, off]`
- **Total Craft Timer** `[craftTimer, off]`
  - Options: Show Normal Cast Bar
- **Disenchant Window** `[disenchant, off]`
  - Options: Disenchant Next Item
- **Trade Enchants** `[tradeEnchants, off]`
- **Disenchant Deals** `[disenchantDeals, off]`
  - Options: Detailed Deal Tooltips; Show on All Characters; Only At Auction House; Only When Worth Disenchanting

### PvP/Battlegrounds

- **Battleground Displays**
  - Options: Reset Positions
- **Battleground Timers** `[bgTimers, off]`
  - Options: Spirit Healer; Flags Return; Enter Battleground; Battle Begins; Captures; Win Estimate
- **Battleground History** `[bgHistory, off]`
  - Options: Clear History
- **Flag Carriers** `[bgFlags, off]`
- **Enemy Team** `[bgEnemies, off]`

### PvP/Flag

- **PvP Flag** `[flagButton, off]`
  - Options: Button Size

### PvP/Nearby Enemies

- **Nearby Enemies** `[nearbyEnemies, off]`
  - Options: Alert on New Enemies; Kill on Sight Alert; Kill on Sight List

### QoL / Combat

- **Combat Alert** `[combatAlert, on]`

### QoL / Glimmer

- **Object Highlights (Glimmer)**
  - Options: Effect; Brightness; Skill-Up Colors; Show Skill and Quest Line; Hide Icon Above Objects; Quest Item Sparkle
- **Objects**
- **When to Hide**
  - Options: In Dungeons and Raids; On Nodes Your Skill Is Too Low For
- **Detection**
  - Options: Range; Look For Objects; Only Name What Glimmer Lights; Interact Key
- **Minimap Icons** `[minimapIcons, off]`
  - Options: Only My Professions
- **Gathered on the Map**
- **Chests**
  - Options: Chest Spots; Chest Alert
- **Game Settings**
  - Options: Put My Game Settings Back

### QoL / Interface

- **Map Options**
- **Map Pins**
- **Zone Info** `[zoneInfo, off]`
  - Options: Recommended Details; Map Text Only; On-map Summary; Current-Zone Panel; Hide Panel in Combat; Current Zone Details; Dungeons & Raids; Fishing Details; Travel Connections; Herbs & Mining; Only My Professions; Map Text Size; Panel Scale

### QoL / Loot

- **Food & Drink Bar** `[foodBar, off]`

### QoL / Questing

- **Quests**
  - Options: Accept Quests; Hand In Quests; Pick Quests From NPCs; Skip Grey Quests; Saved Quest Rewards; Share Quests With Group; Modifier; Modifier Does
- **NPC Gossip** `[gossipAuto, off]`
  - Options: Modifier; Modifier Does

### QoL/Combat

- **Co-Tank Frame** `[coTank, on]`
  - Options: Show Name; Name Length; Anchor to a Frame; Co-Tank Debuffs; Filter; Max Icons; Grow; Offset X; Offset Y; Show Tooltips; Show Time Left; Time Left Size; Show Stacks; Stacks Size; Class Color Health; Class Color Name
- **Combat Timer** `[combatTimer, off]`
  - Options: Only In Instances; Report to Chat; Keep After the Fight; Hide the COMBAT Label
- **Focus Cast Bar** `[focusCastBar, off]`
  - Options: Show Icon; Icon Side; Show Spell Name; Name Length; Show Cast Target; Show Time Left; Uninterruptible Shield; Show Who Interrupted; Interrupt Ready Tick; Class Color Tick; Hide Friendly Casts; Hide Uninterruptible Casts; Hide While Interrupt Is on Cooldown; Interrupted Fade; Cast Start Audio; Voice; Volume; Speech Rate; Speech Text; Apply Theme to Bar Colors; Class Color Ready; Color Uninterruptible Casts; Class Color Text
- **GCD Tracker** `[gcdTracker, off]`
  - Options: Only In Combat; Show in the World; Show in Dungeons; Show in Raids; Show in Battlegrounds; Show Icons; Direction; Time Shown; Fade From; Stack Overlapping Casts; Hidden Spells; Show Activity Bar; Downtime Summary; Activity Bar Height
- **Healer Mana** `[healerMana, off]`
  - Options: Show In; Show Yourself; Mark Drinking; Growth Direction
- **Pet Tracker** `[petTracker, off]`
  - Options: Warn While Passive; Warn While Unhappy; Warn on Low Pet Health; Low Health Below; Only In Combat; Only In Dungeons & Raids; Hide While Mounted; Missing Text; Passive Text; Unhappy Text; Low Health Text; Show Icon
- **Spell Queue**
  - Options: Spell Queue Window
- **Stealth Reminder** `[stealthReminder, off]`
  - Options: Only In a Group; Hide While Resting; Show While Stealthed; Show Cooldown; Druids; Out of Stealth Text; Stealthed Text
- **Durability** `[durability, off]`
  - Options: Warn Below

### QoL/Cursor & Crosshair

- **Cooldown at Cursor** `[cursorCooldown, off]`
  - Options: Shown For
- **Crosshair** `[crosshair, off]`
  - Options: Only In Combat; Hide While Mounted; Only Out of Melee Range; Show in the World; Show in Dungeons and Raids; Show in Battlegrounds; Top Arm; Right Arm; Bottom Arm; Left Arm; Arm Length; Thickness; Gap; Centre Dot; Dot Size; Circle; Circle Size; Outline Width; Recolour Out of Melee Range; Recolour Outline; Recolour Arms; Recolour Dot; Recolour Circle; Repeat Every (s); Melee Spell ID
- **Cursor in Window**
  - Options: Keep Cursor In Window During Combat
- **Mouse Ring** `[mouseRing, off]`
  - Options: Shape; Class Color Ring; Opacity In Combat; Opacity Out of Combat; Show Out of Combat; Hide While Right-Click Held; Hide While Away; Fade When Idle; Fade After (s); Idle Opacity; Border Width; Class Color Border; Centre Dot; Dot Size; Class Color Dot; GCD Sweep; Hide Ring Under the Sweep; Sweep Opacity; Sweep Delay (s); Class Color Sweep; Ready Matches Sweep; Cast Sweep; Class Color Cast Sweep; Trail; Trail Shape; Class Color Trail; Sparkle; Trail Size; Trail Length; Trail Duration (s); Trail Brightness; Recolour Out of Melee Range; Recolour Border; Recolour Ready Ring; Repeat Every (s)

### QoL/Damage Meter

- **Default Damage Meter**

### QoL/Interface

- **Supporter Badges**
  - Options: Chat Badges; Hover Card; Tooltip Line; Group Banner; No Banner For Guild Members; Show My Character Code
- **Chat Zones** `[chatZones, off]`
  - Options: Zones in Chat; Show Level; Forget After; Where? on Whispers; Zones in Group Finder; Ask Other Players; Share My Zone
- **Console Variables** `[consoleVariables, off]`
  - Options: Console Variables Window; Pinned Console Variables
- **Tooltips** `[tooltipDisplay, on]`
  - Options: Show Spell ID; Show Item ID; Show NPC ID; Show Quest ID; Restricted IDs; Copy Shortcut; Show Shortcut Hint; Modifier; Key; Initially Select; Preview Copy Card; Copy Command; Mana Efficiency; Per Mana; Per Second; Per Mana per Second; Style; Decimals; Include My Spell Power; Include My Talents; Show On; Preview Tooltip; Mana Efficiency Report
- **HDR**
  - Options: HDR Settings; HDR; Peak Brightness
- **UI Clutter**
  - Options: Hide Red Error Text; Turn Off Tutorials; Hide Screen Captured Text; Skip Cinematics; Hide Alert Pop-ups; Hide Event Toasts; Hide Zone Text; Hide Bag Bar; Remove Drunk Blur
- **Minimap Buttons** `[minimapButtons, off]`
  - Options: Close After
- **Game Windows** `[moveWindows, off]`
  - Options: Window Places and Sizes
- **Mute Sounds**
  - Options: Auction House Bell; Spell Fizzle; Mechanostrider; Ghost Wolf; Chicken Emote
- **Creature Abilities (Scout)** `[scout, off]`
  - Options: Creature Abilities; Armor and Damage Reduction; Immunities and Resistances; Details Key; Details Show; Pet Family; Higher Rank Alert; Also in Instances; Key Hint
- **Trade Spam Filter** `[tradeFilter, off]`
  - Options: Portals and Summons; Guild Recruiting; Boosts and Gold Sellers; Repeated Messages; Repeat Window; Your Own Words; Also General and LFG; Never Hide; Hidden Messages
- **Names Over Heads**
- **Waypoint Pin** `[waypoints, on]`
- **Who Zones** `[whoZones, on]`
- **Buff Thank You Message** `[buffThanks, off]`
- **Top Bar**

### QoL/Loot & Items

- **Auction Prices**
  - Options: Scan Prices Button; Auction House Price; Waylaid Crate Prices; Craftsman's Writ Prices; Sold by Vendors; Capture Other Addons' Scans; Scan on Opening; Scan When Older Than; Page by Page Only; Prices for Other Addons; Auctionator Prices; TSM Prices; Prices From; Guild Price Data
- **Bag Clean-up**
  - Options: Auto Sell Junk; Mark Junk to Sell; Mark Items for the Bank; Cheapest Items Row; Only With Free Slots Below; Offer to Destroy When Full; Keep Items Worth More Than
- **Bag Space** `[bagSpace, off]`
  - Options: Items Shown; Highest Quality Offered; Grey Items First; Outlevelled Food & Potions First; Count Auction Prices; Protect Needed Items; Ignore List; Only With Free Slots Below; Show When Bags Are Full; Show Free Slots; Count Filled Slots; Slot Count on the Right; Offer to Stack; Show Prices; Pick Up Cheapest Item; Tooltip: Vendor Price; Tooltip: Auction Price; Tooltip: Delete Hint; Tooltip: Ignore Hint; Direction; Reverse Order; Larger Cheapest Icon; Hide in Combat
- **Bank by Group** `[bankGroups, off]`
  - Options: Rule Changes
- **Bank Marker** `[bankMarker, off]`
  - Options: Marking Modifier; At the Bank; New Marks; Save Marks; Clear Bank Marks
- **Characters** `[characters, off]`
- **Looting**
  - Options: Type DELETE For You; Faster Auto Loot; Leave Bind on Pickup Items; Skip Bind on Pickup Confirmation
- **Destroy Cheapest Item** `[destroyCheapest, off]`
  - Options: Poor; Common; Uncommon; Rare; Epic; Legendary; Artifact; Heirloom; Consumables; Include Zero-Vendor-Value Items; Include Bound Armor and Weapons; All Items; Beside the Loot Window; Movable; Destroy Anyway; Estimate Worn Vendor Price; Market Prices; Rank by Market Value; Rank Quantity; Ignore Old Scans; Older Than (days); Reagent Bag When Full; Bank and Other Transfers; Ignored Items
- **One-Key Fishing** `[fishingKey, off]`
  - Options: Fishing Key; Double Right-Click to Cast; Put On a Lure First; Put On Fishing Gear First; Fishing Gear; Put Gear Back
- **Auto Loot While Fishing** `[fishingAutoLoot, off]`
- **Louder Splash** `[fishingSounds, off]`
- **Gear Reminders**
  - Options: Worn Gear Reminder; Fishing Pole Reminder; Fishing Pole Shows In; Argent Dawn Commission Reminder; Missing Weapon Reminder
- **Lockboxes**
  - Options: Lockpicking Skill
- **Looting, Vendors & Mail**
- **Loot Feed** `[lootFeed, on]`
  - Options: Show Money; Show Quest Rewards; Show Reputation; Show Kill Experience; Lowest Quality Shown; Amount Before Name; Lines Shown; Display Time; Growth Direction; Show Item Value; Price Source; Count Bank Items; Gold per Hour; Gold per Hour Box; Box Look; Keep Session After Logout; Start Manually; Start in Farm Zones; Farm Zones; Add This Zone; Keep Farm History; Reset Gold per Hour; Loot Alert; Poor; Common; Uncommon; Rare; Epic; Money; On-Screen Alert; Chat Line; Hide Blizzard Loot Window; Line Height; Count Size; Style; Quality Border; Quest Item Border; Quest Border Brightness
- **Loot Rolls** `[lootRolls, off]`
  - Options: Show Everyone's Rolls
- **Mail & Alts**
  - Options: Alt Item Counts; Alts Button on Mail; Quick Attach; Mark Items for the Mail; Mail by Group; Group Rules; Mail Expiry Warning; Forget a Character
- **Quest Rewards**
  - Options: Quest Reward Sell Price
- **Vendors**
  - Options: Auto Repair; Auto Sell Junk; Bulk Buy
- **Restock Reminder** `[restock, on]`
- **Roll Bars** `[lootRollBars, off]`
  - Options: Turn Off EllesmereUI's Popup Skin; Growth Direction; Button Size; Bar Border; Bar Background; Bar Background Opacity; Icon Border; Icon X; Icon Y; Background Opacity; Item Name X; Item Name Y; Item Name Place; Time Left Place; Time Left Size; Time Left X; Time Left Y; Item Level; Item Level Place; Item Level X; Item Level Y; Show BoE; BoE Place; BoE X; BoE Y; Small Text Size; BiS Glow and Star; BiS Glow Style; Flash Time; Roll Counts; Who Rolled on Hover; Show Winner; Winner Side; Winner Time; Finished Roll Place; Test Rolls
- **Junk Marker** `[scrapMarker, off]`
  - Options: Marking Modifier; At the Vendor; New Marks; Show Mark; Protect BiS and Gear Sets; Save Marks; Grey Items; Gear You Can't Wear; Old Common Gear; Levels Below You
- **Task List** `[taskList, off]`
  - Options: Shopping List; Show When Empty; Lock Window
- **Quest Items**
  - Options: Quest Item Info; Leftover Quest Items

### QoL/Questing & Group

- **Auto Accept**
  - Options: Accept Summons; Accept Resurrections; From Anyone; Release in Battlegrounds
- **Decline Requests** `[declineRequests, off]`
  - Options: Decline Duels; Decline Party Invites; Allow Friends and Guild
- **Group Finder Roles** `[finderRoles, off]`
- **Always Free for All** `[freeForAll, off]`
- **On-Screen Buttons** `[groupButtons, off]`
  - Options: Growth Direction; Invite Buttons; Invite Target Button; Invite All Button; Disband Group; Button Width; Button Height
- **Auto-Accept Layer Swap** `[layerSwap, off]`
- **Player History** `[playerHistory, off]`
  - Options: Record Chats; Forget After; Notes on Tooltips; Clear History; Clear Notes
- **Quest Levels in Chat** `[questLinkLevels, off]`
- **Announce Quest Progress** `[questProgress, off]`
  - Options: Only Finished Objectives
- **Whisper Invite** `[whisperInvite, off]`
  - Options: Invite Words; Friends and Guild Only

### QoL/Travel

- **Aim Trainer** `[aimTrainer, on]`
  - Options: Mode; Play Now; Pulsing Targets; Hit Sound; Share My Scores; Clear Leaderboard; Reset Records
- **Block Drop** `[blockDrop, off]`
  - Options: Play Now; Block Drop Position; Reset Best
- **Daily Word** `[dailyWord, off]`
  - Options: Play Now; Daily Word Position
- **Flight Timer** `[flightTimer, on]`
  - Options: Land Early Button; Flight Time on Map
- **Flight Games**
  - Options: On Flights; Daily Word First
- **Flight Point Reminder** `[flightPoint, off]`
  - Options: Color Flight Masters on the Map
- **Lava Jumps** `[lavaJumps, off]`
- **Quiz**
  - Options: Quiz at the Campfire; Open the Quiz; Quiz Position
- **Boat and Zeppelin Timers** `[transportTimers, off]`
  - Options: Share Timings; Zone Timer

### QoL/XP

- **Click Casting Button** `[clickCastButton, off]`
- **Unspent Legacy Points** `[legacyPoints, off]`
- **Talent Points** `[talentPoints, off]`
- **Trainer Popup** `[trainerPopup, on]`
  - Options: Glow New Abilities; Offer to Replace Lower Ranks; Check My Bars Now; Forget Kept Spells; Popup Position
- **Group XP** `[groupXP, off]`
  - Options: Show Yourself; Show in Raids
- **Reputation Bar** `[repBar, off]`
- **Watch List** `[watchList, off]`
  - Options: Lock Window; Progress Bars; Solid on Hover
- **XP Bar** `[xpBar, on]`
- **XP per Hour** `[xpTicker, on]`
  - Options: Show Played Time; Compare Characters; Show Ding Time; Show Time; Reset XP per Hour; Level History; Levels Shown; Show Played at Ding; Hide While Resting

### RaidTools / UI

- **Raid Cooldowns**
  - Options: Sort By; Include My Own; Show In; Read Talents; Spell Tooltips; Click to Request; Clear Every Timer; Show a Sample
- **Raid Cooldowns Size**
  - Options: Rows per Column; Show Timer
- **Cooldowns to Track**
- **Power Infusion Popup**
  - Options: PI Target; Set From My Target; Seconds on Screen
- **Power Infusion Request**
  - Options: Priest to Whisper; Set From My Target
- **Innervate Popup**
  - Options: Innervate Target; Set From My Target; Seconds on Screen
- **Innervate Request**
  - Options: Druid to Whisper; Set From My Target
- **Taunt Alerts**
  - Options: Show In; Anyone's Taunt; Say Words; Words to Say; Tenths of a Second
- **Interrupts**
  - Options: Kick Block; Send to the Raid; Count Casts On; Sound on My Kick; Say Words on My Kick; Words to Say; Cast Bar on My Kick; Show the Kicker; Step Through My Line; Practice on My Focus
- **Interrupts on the Nameplate**
  - Options: On the Nameplate; Side
- **Interrupts Look**
  - Options: Texture; Black Border; Number Size; Name Size; Name Gap; My Kick Now; My Kick Now, Number; My Kick Next; My Kick Next, Number; Not My Kick; Not My Kick, Number
- **Speech** `[ttsOn]`
  - Options: Volume; Speed; Only Speech on Dialog; Countdown Voice; Spell Name When Blank
- **Text Reminders**
  - Options: Grow; Spell Icon
- **Bar Reminders**
  - Options: Grow; Text X Offset; Text Y Offset
- **Icon Reminders**
  - Options: Grow; Show Timer; Show Swipe; Timer Size; Text X Offset; Text Y Offset
- **Circle Reminders**
  - Options: Shape; Show Background; Show Timer; Timer Size; Text X Offset; Text Y Offset
- **Encounter Power Bar** `[powerBar, on]`
  - Options: Place the Bar
- **Boss Shield Bar** `[shieldBar, off]`
  - Options: Place the Bar
- **Fight Probe** `[probe]`
  - Options: Recorded Fights; Clear the Log
- **Marker Bar** `[markerBar, off]`
  - Options: Show; Button Size; Ready Check and Pull; Pull Timer
- **Raid List** `[raidList, off]`
  - Options: Open It; Yellow When in Bank or Mail; Show Only Missing Items; Open the List; Raid Ready; Smart Shopping; Put the Preset Back; Share This List; Use a Shared List

### Shared / UI

- **Anchor**
  - Options: Bar Point; Frame Point

### Training / UI

- **On the Way**
  - Options: Level-Up Toast; Panel at the Trainer; Demon Books; Pet Abilities; Beasts Tab
- **Key Binding**
  - Options: Open Training Planner
- **Window**
  - Options: Mini Bar; Spellbook Tab
- **Weapon Skills**
  - Options: Weapon Skills Panel; Show All Known Skills; Show Unlearned Skills
- **Talent Builds**
  - Options: Builds; Followed Build
- **Talent Overlay** `[talentOverlay, off]`
  - Options: Glow on the Next Talent; Preview Full Build; Talent Window Panel

### Utilities / ActionBars

- **Importing**
  - Options: Highest Rank; Import Macros; Import Keybinds; Fill In As You Learn; Import on New Character; Save on Logout
- **Load on Its Own**
  - Options: Entering a Dungeon or Raid; Joining a Battleground; Put Back on Leaving; On Reaching a Level; Level
- **New Spells**
  - Options: Stop Auto Push Spells to Bars
- **Spells on No Bar** `[barCheckNotice, off]`

### Utilities / GroupFinder

- **Your Card**
  - Options: Gear Score; Boss Kills; Dungeon Quests; BiS Progress
- **On the Group Finder**
  - Options: Show the Side Panel; Search All Languages; Set My Role When I Join; Sound When Someone Applies; Dim Groups That Declined Me
- **Messages**
  - Options: Ask to Join; Whisper on Invite; Invite Message; Reply to Whispers While Listed; Reply; Loot Rules
- **Players**
  - Options: Warn When an Avoided Player Joins

### Utilities / GroupInspect

- **Share Your Stats** `[groupInspectShare, on]`
- **Preview**
- **Key Binding**
  - Options: Open Group Inspect

### Utilities / InstanceTracker

- **This Hour**
  - Options: Warn when this many are left
- **Run Timer** `[showFrame]`
- **Chat on Enter** `[enterChat]`
- **Track Alts** `[trackAlts]`
- **When You Leave** `[leaveChat]`
  - Options: Send It To
- **When You Reset** `[resetChat]`

### Utilities / Journeys

- **Routes**
  - Options: Use the Hearthstone; Hearthstone Must Save; Use Class Teleports; Journeys to Tracked Quests; Journeys to Map Pins; Waypoint Only Where Steps End; Learn Lifts as You Ride; Route on the Minimap; Route on the World Map
- **Journey Card** `[card, on]`
  - Options: Growth Direction

### Utilities / Macros

- **Kept Current**
- **Health Macro**
  - Options: Health Priority
- **Food Macro**
  - Options: Food Only; Well Fed First
- **Extra Lines**
- **Focus Macro**
  - Options: Announce Focus; Mark Focus; Focus Marker

### Utilities / TrackingReminder

- **Racial and Class Tracking**

### Utilities / UndermineReal

- **Undermine Real Reminder**
