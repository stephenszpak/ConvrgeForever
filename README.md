# ConvrgeForever

A pack of small quality-of-life addons for **WoW Forever**, all in one `/cf` window. Each module does one niche job and can be turned off on its own.

## Install

1. Download **[ConvrgeForever.zip](https://github.com/stephenszpak/ConvrgeForever/releases/latest/download/ConvrgeForever.zip)** (always the latest version).
2. Unzip it into your WoW Forever client's `Interface/AddOns` folder. The folder is already named `ConvrgeForever`.
3. Restart the game or `/reload`.

Use the release zip above rather than GitHub's green **Code → Download ZIP** button: that one names the folder `ConvrgeForever-main`, which WoW won't load until you rename it.

### Update on Windows

Download **[Update-ConvrgeForever.bat](https://raw.githubusercontent.com/stephenszpak/ConvrgeForever/main/tools/Update-ConvrgeForever.bat)** (right-click → Save link as) and double-click it whenever you want the latest version. It asks for administrator rights (the WoW folder is under Program Files), replaces the `ConvrgeForever` addon folder and keeps your settings. If your game isn't in `C:\Program Files (x86)\World of Warcraft\_forever_`, edit the `ADDON_DIR` line at the top of the file.

### Auto-update on Windows

`tools/Install-AutoUpdate.ps1` adds a scheduled task that checks for a new release at logon and every 10 minutes, then replaces the addon folder when one is out. Your settings are kept. Run it from an Administrator PowerShell in the `tools` folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-AutoUpdate.ps1
```

Pass `-AddonDir "<path>\Interface\AddOns\ConvrgeForever"` if your game isn't in `C:\Program Files (x86)\World of Warcraft\_forever_`, `-Minutes 5` to change the interval, or `-Uninstall` to remove the task. The log is in `%LOCALAPPDATA%\ConvrgeForever-Sync\sync.log`.

## Getting around

- `/cf` (or `/convrge`) opens the window. The button on the Escape menu, the minimap button and the AddOn compartment menu open it too (the first two can be turned off under **Appearance**).
- The window opens on **Home**: your level, experience, gold, bag space and durability, up to three cards you pin, every window there is to open in four groups (hover one and click its star to pin it), and the switches for your class.
- The **rail** on the left has Home, Character, Combat, World, Bags & Gold and Interface, with **Setup** at the bottom (Modules, Appearance, Layout, Profiles). Beside it is what's in the section you picked, with how many of its features are on. Modules that are off are dimmed: open one to turn it on. A new install starts with everything off.
- Every setting is a card with a switch. Click a card for what it does and its options.
- **Move on-screen elements** with `/cf move`: every bar and widget gets a handle. Drag to move (it snaps to edges and to other pieces, hold Alt for no snapping), Shift-click to select several, arrow keys to nudge, mouse wheel to resize. Save the result as a named layout under **Layout**. It closes when combat starts.
- **Profiles** are full sets of settings. Characters share one until you give a character its own, and a profile can be exported and imported as text. Gold history, item counts and other data aren't part of them.
- `/cf off` disables everything and keeps your settings. `/cf report` shows what's on and any errors, as text to copy.
- The **search box** at the top of the window finds pages and settings by keyword (try "tooltip", "minimap", "totem" or "played"). Click a result, or press Enter for the first one; Escape clears it.
- Drag the bottom-right corner to resize the window (lists show more rows and wider columns); double-click it to go back to the default size. The size is remembered.
- **EllesmereUI is optional.** The window and widgets have their own look with or without it. To give them EllesmereUI's font, buttons and colors instead, turn on **Use EllesmereUI's look** under **Appearance** (requires a reload).
- **The accent is your class's color**, so each character has its own. Under **Appearance** you can take the theme's or any color instead (blue, Horde red, teal, gold, coral, violet, green or your own). The experience bar stays blue, with finished quests in yellow. **Bar style** there fills all our bars on the game screen: Fade (a flat gradient, the default), Two-tone, Soft gradient, Solid, or EllesmereUI's own bar texture.

## Modules

### QoL Tweaks
Small switches, each off by default and toggled without a reload.

- **Vendors**: repair (guild bank first if you like), sell junk, Alt-click an item to buy several stacks, and a coin on the quest reward that sells for the most.
- **Loot**: faster auto loot, bind on pickup items left alone or taken without the question, DELETE typed for you, and the lockpicking a lockbox needs.
- **Quests**: accept, turn in, skip to an NPC's only option, and a key to pause all three. Share quests with your party, tell it your progress, and see quest levels in chat links. Turn-ins keeps its own quests.
- **Group**: accept summons, resurrections and layer swaps, release in battlegrounds, decline duels and invites, invite on a whispered word, free for all loot while you lead, and buttons to invite or disband.
- **Clutter**: IDs on tooltips; hide red errors, pop-ups, banners, zone names, the bag bar, tutorials and more; skip cinematics; mute single sounds.
- **On-Screen**: combat alert, combat timer, low durability and unspent points. Move them with `/cf move`.

If EllesmereUI already does one of these (repair, junk, quests), use one or the other.

### Interface
Everything here starts off.

- **Tooltips**: spell, item, NPC and quest IDs; a window to copy a name, ID or Wowhead link (Ctrl-C with a tooltip up, or `/cf copy`); healing or damage per mana, with a report comparing your spell ranks.
- **Creatures**: abilities and immunities you've seen a creature show, armor and resistances when the game tells, pet family, and an alert for rares and elites well above your level.
- **Chat**: a filter for trade spam that keeps a list of what it hid, zones next to names, a thank-you for buffs, and the game's names over heads on one card.
- **Info bar**: friends, guild, professions, addons, clock, FPS, gold, bags, durability and XP, as icons and numbers or in words. As wide as the game's experience bar, or as you like. With our XP bar on too, the two become one piece.
- **Windows**: a minimap button bag, game windows you can drag and resize, a console settings window with search, and HDR.

### Progress
Everything here starts off.

- **Bars**: an XP bar with completed quests, rested and your pet drawn in, and a reputation bar that turns to the faction you're gaining with. Both can hide the game's own.
- **XP per hour**: your pace and time to the next level, where the XP came from, and a level history you can compare between characters. It records from when you switch it on.
- **Group**: levels and experience of your group. Experience shows for those who also run ConvrgeForever with this on.
- **Watch list**: reputations, currencies and items you're working on, with goals.

### Loot & Bags
Everything here starts off.

- **Loot feed**: items, money, reputation and experience as you get them, an alert for good drops, and gold per hour with farm zones and a history.
- **Rolls**: slim bars instead of the game's roll windows, showing who picked what and who won, and a list of the session's rolls. They never roll for you.
- **Bags**: free slots and the cheapest things you carry, junk marks to sell at a vendor, and an offer to destroy the cheapest item when your bags are full. Every stack destroyed takes your own click.
- **Bank and mail**: mark items for the bank or the mail and put them away with one button, pick an alt at the mailbox, and a warning before mail runs out.
- **Reminders**: what to restock, a food and drink bar with keybindings, what a quest item is for, and gear that's worn or missing.
- **Tasks**: to-dos that can start over daily or weekly, and a shopping list.

Nothing here sells, mails, banks or destroys tools, quest items, gear in your sets, turn-in items, your raid kit or anything on your own keep list.

- `/cf loot rolls`, `/cf loot tasks` and `/cf loot mail` open the list of rolls, the task list and what's waiting in your characters' mailboxes

### EllesmereUI
Only there when EllesmereUI is installed. Colors it from one of our themes and puts its own colors back when you turn that off, clears leftover window art, and skins windows it leaves alone. When a switch of ours does the same as one of EllesmereUI's, its card says so and lets you pick one.

### Stash
Item counts across all your characters in the item tooltip: bags, equipped gear, character bank and Warband bank. Shows every character, or only the current ruleset and faction.

- `/stash` opens the Stash page
- `/stash <item link, ID or name>` prints counts in chat
- `/stash delete <name or name-ruleset>` forgets a character

Replaces the standalone **StashCount** addon and imports its data.

### Fishing
- Double right-click to cast; applies your best lure first if the pole has none
- One key to fish with: it casts, and catches while your line is out
- One key swaps between your fishing pole and fishing gear and your weapons and normal gear
- Info line with zone, skill needed, your effective skill and lure timer
- Zone guide for where you can fish without getaways, a catch log per subzone, and session stats

Commands: `/ff` opens the window; `/ff help` lists the rest (`where`, `zone`, `spots`, `swap`, `gear`, `session`, `lure`, `dbl`, `info`).
Keybinds are under **Options → Keybindings → AddOns → ConvrgeForever**.

Replaces the standalone **FishFriend** addon and imports its data.
- **Extras** (each off by default): the cast key puts your fishing gear on first, your normal gear goes back on when you stop, your catch is looted for you, and a louder splash.

### Carrot
Puts **Carrot on a Stick** in your top trinket slot when you mount and puts your trinket back when you dismount. Swaps wait until you're out of combat and done casting. Can skip dungeons and raids. `/cf carrot on|off`.

### Controller
Casts from **A, B, X and Y without holding a trigger**, on top of WoW Forever's own Gamepad UI (Options > Gamepad > Enable Gamepad UI). The game keeps those four buttons for Jump, Back, Interact and Inspect; here each one can also hold a spell, item or macro.

This module is **off by default**. Turn it on under `/cf` > Modules, then `/reload`.

- On the **Controller** page (`/cf controller`), click a button on the left, then what it should do on the right, or drop a spell, item or macro on it.
- **Cast** decides when: **Target** (the default) casts while you have a living enemy targeted and leaves the button's game action alone otherwise, so A still jumps and X still loots. **Combat** also casts whenever you're in combat, for heals and buffs. **Always** gives the whole button to the ability.
- Stick presses (L3, R3) and back paddles can hold abilities too, or Jump, Interact, Back and Inspect if you want those somewhere else.
- With a trigger or shoulder button held, every button works exactly as the game has it, and so do open windows, vehicles, pet and stance bars.
- The gamepad bar shows your ability's icon, cooldown and range over the button while pressing it would cast. The game's own prompts in the world keep showing its default button.

Don't run it next to another controller addon (ConsolePort, Forever Controller Tweaks, Gamepad Unlocked): it pauses when it sees one. `/cf controller status` prints what each button does.

### Combat
Everything here starts off. Move everything with `/cf move`.

- **Threat**: a threat meter for your target (and focus) with the room you have left, and a warning sound before you pull.
- **Swing timer**: main hand, off hand and ranged, with marks for queued attacks, seals, the end of a swing, Auto Shot and casts that hold a swing back. Your target's swings too, worked out from the hits you take.
- **Casts**: your recent casts with the gaps between them, a focus cast bar that marks when your interrupt is ready, and the spell queue window set from your latency.
- **Cursor**: time left at your mouse when you press a spell that isn't ready, a ring around the mouse, a crosshair on your character, and the cursor kept in the window during fights.
- **Group**: the other tank's health and debuffs, healers' mana, and the game's damage meter in this addon's look.
- **Health & camp**: a low health warning with healthstone, potion and bandage buttons, how long your Camp Benefits last, and an alert when there's a campfire nearby.

The game hides a lot from addons in a fight. Your health is always hidden, so the low health warning can be seen but can't make its own sound; the optional sound follows the game's red flash at 35%. Where something can't be known you see a **?** or a gray number, never a guess.

### Raid Tools
Everything here starts off.

- **Marker bar**: target and world markers on the same buttons (click for your target, right-click for the ground), ways to clear them, a ready check and a pull timer (right-click stops it). It only shows in a group, with what you're allowed to use, and every mark is your own click. The game hides which marker is in use inside dungeons, raids and battlegrounds, so the bar can't show that there.
- **Fight probe**: a recorder for a raid night. It notes which parts of a fight the game lets addons see, and gives you the result as text to paste (`/cf raid probe copy`). It counts; it doesn't save chat or names of players.

### Bars & Macros
Everything here starts off. Nothing here changes in combat.

- **Bar sets**: save your action bars under a name and load them again, on any character of the class. You see what will change first, your bars are kept before every load, and one click undoes it. Sets can hold your macros and keybindings, be shared as text, and load by themselves for dungeons, raids, battlegrounds, at a level or on a new character. Your own bars come back when you leave.
- **Spells**: a list of spells you know that are on no bar, new ranks put in place of the old one (it asks first, and leaves lower ranks you use on purpose), and new spells kept off your bars.
- **Smart macros**: health, mana, food and drink, bandage, trinket and focus macros that follow what you carry, with room for your own lines. Change one yourself and it's left alone.
- **Library**: premade macros for every class, a builder that writes one from what you pick and says what's wrong with it, a saved macro list that takes none of the game's slots, and sharing. A button opens the game's click casting.

`/cf bars sets`, `/cf bars save <name>`, `/cf bars load <name>` (shows it first) and `/cf bars undo`; `/cf bars library`, `build`, `mine` and `shared` open the macros.

### Training & Talents
Everything here starts off.

- **Training**: what you can train now and at coming levels, with costs, and the way to the nearest trainer (`/cf train`). A panel beside the trainer can learn everything on it after you confirm the total. Also a list when you level up, a small bar and a button on the spellbook. Prices are Classic's until you've opened a trainer.
- **New spells**: a window with your new spells to drag onto your bars, and a button that replaces older ranks (`/cf learned`).
- **Weapon skills**: how far along each is, what you could still learn, who teaches it and what it costs (`/cf weapons`). Warlocks also see which books each demon lacks (`/cf demonbooks`).
- **Talents**: plan builds on your class's trees, share them as text or as the game's own talent string, and follow one as you level (`/cf builds`). It can put your points into the game's talent window for you; nothing is spent until you press Apply there.

### Professions
Everything here starts off.

- **Recipes**: every recipe of a profession, what it needs, where it's from and the skill it gives (`/cf recipes`), the cheapest way to your next ranks (`/cf skillplan`), and a word when the next rank can be trained.
- **Profession window**: one wide crafting window in place of the game's (`/cf craft`): recipes with what you can make and the profit, materials and their cost, where a recipe comes from, a craft queue that makes materials first (`/cf crafts queue`) and the skill-up plan. Or keep the game's window with facts and marks beside it. Also materials at vendors with one button, and the time left on a run of crafts.
- **Crafters**: which of your characters and guildmates can make something (`/cf crafters`), and help with craft requests. Guildmates need ConvrgeForever with this turned on too.
- **Gathering**: the skill a herb or vein needs on its minimap tooltip, and a word when you can gather something new.
- **Enchanting**: a disenchant window that does the one item shown per click and leaves your sets and keep list alone (`/cf disenchant`), your enchants for the item in the trade window, and what an item is worth disenchanted.

Auction prices come from Market's scans, Auctionator, TSM or the Consumables shopping list. What disenchanting gives, and where many recipes come from, is WoW Classic's and says so.

### Market
Everything here starts off. Nothing is ever posted, bought or cancelled without your click on a button that says what and for how much.

- **Prices**: a button at the auction house that scans it, kept for three weeks per ruleset and side, and shared with your guild if you like.
- **Bags & tooltips**: on every item, the auction price and how old it is, the market price, what vendors pay and ask, what the materials cost and the profit; on a waylaid crate, every bundle it takes with the cheapest marked; and what your bags and mailbox are worth.
- **Selling**: a panel beside the auction house (`/cf ah`) that lists what in your bags is worth posting, suggests a price by your undercut rules and posts one auction per click, and your auctions with who undercut them and a button to take the next one back.
- **Buying**: search and buy up to a price, your shopping list with what it comes to, a watch list (`/cf watch <item>`), a deal finder, cheap upgrades, and what each way to fill a crate, writs and other turn-ins cost (`/cf orders`).
- **A big window** for the rest: what you bought and sold with your gold over time (`/cf ledger`), price history (`/cf chart <item>`), what's worth gathering and where on the map (`/cf worth`) and material prices (`/cf materials`). A button at the mailbox takes auction mail.

### Upgrades & BiS
Everything here starts off. The rankings are our own estimates from stat weights you can change.

- **Stat weights** for every spec, found by your talents (`/cf weights`), shared as text or in the Pawn format, and a mana calculator for healers.
- **Upgrade arrows**: "+3.2% for you" on tooltips, and arrows on bags, quest rewards, vendors, loot, rolls and the auction house. An effect that can't be scored is noted.
- **BiS list** (`/cf bis`): the best for every slot from the raids that are open, and where to get it, your wishlist, an upgrade route, an enchant planner, and an alert when something you want drops.
- **Gear score** on player tooltips and for your group (`/cf score`), by a simple sum it explains.
- **Character & inspect**: item level, enchants and best-in-slot stars on the slots, your gear score, stats, caps and weakest slots in the character window itself, and a flat dark look for that window. Players you inspected can be looked at again (`/cf inspected`).

Gear the data lacks is learned as you meet it. Drops known only from WoW Classic are marked `*`.

### Bag Windows
Everything here starts off.

- **Bags** in one window, opened by your bag keys: search (also `boe`, `quest` or `>60`), sections you can order, fold, rename or make yourself, and sorting (`/cf bags open`, `/cf bags sort`, `/cf bags sections`).
- **Bank and guild bank** in the same kind of window, with one-click trade goods deposits, and `/cf bank` for a look at what's in the bank from anywhere.
- **Item info**: item level, bind on equip, a coin on what would be sold as junk, and a padlock (Ctrl-right-click): what's locked is never sold, mailed, banked or destroyed by ConvrgeForever, or stays in its place when sorting. They work on the game's bags and EllesmereUI's too.

With EllesmereUI's bags on, our windows stay closed unless you choose them.

### Map & Travel
Everything here starts off.

- **World map**: unexplored areas shown, zone levels and the fishing skill a zone needs, coordinates, how strongly quest areas show, and how the map fades while you move.
- **Places**: trainers, mailboxes, banks, inns and more on the map for your faction, dungeon and raid entrances, and `/cf find mage trainer` or `/cf find nearest mailbox`.
- **Zone info**: a panel, a box on the world map, or both, with levels, dungeons, ships, herbs, ore and neighbouring zones. What nobody knows says so.
- **Waypoint**: an arrow with distance and time, a diamond over your quest or waypoint right in the world, `/way 52 41`, routes you can save, shorten and share, and following your quest or the step of RestedXP, Zygor or Polestar.
- **Flights & boats**: time left on a flight and its stops, landing early, a word when you pass a flight master you don't know, boat, zeppelin and tram times (learned by riding, or click the bar when one docks), and a lava timer.
- **Herbs, ore & chests**: what's near gets a label with the skill it needs, where you've gathered is remembered, known spots and chests on the map and minimap, and `/cf farm` makes a round trip of the spots around you. Pins on the minimap make way where the game's tracking shows what's there, and spots can be shared as text or live with guild and group (`/cf gather`).

Known spots from WoW Classic that nobody has reported in WoW Forever are paler and say so. The arrow, pins and coordinates stop inside instances: the game doesn't tell addons where you are there.

### Journal & Discovery
Everything here starts off.

- **Quests** (`/cf quests`): every quest for your character by zone, what you can take now, chains step by step and your history. On the map, on tooltips and on nameplates of what you need, and shared with your party if you like.
- **Dungeons & Raids** (`/cf dungeons`): a picture card for every place, the ones for your level first; bosses, loot with your upgrades marked, the recipes that drop there, the quests that send you there, wherever they start, lockouts and kill counts, a loot finder, and where an item drops on its tooltip. The PvP tab does the same for what Honor, ranks and battleground reputations buy, with prices and marks (`/cf dungeons pvp`).
- **Runs** (`/cf runs`): a panel with your time, what you got, the bosses and your dungeon quests, which folds small, a log with best times, and raid splits (`/cf splits`).
- **Rares** (`/cf rares`) on the map, with an alert and a button to target one that's near.
- **Attunements & collections**: keys and raid access with your next step (`/cf attune`), library books (`/cf books`), the sleeping bag, and the fish, herbs, ore and dishes you have.

Who gives WoW Forever's new dungeon quests, its other new quests, the exact entrances of its new dungeons and their bosses are learned as you meet them.

### Gear
Situational gear sets on a small bar. A set covers only the slots it needs and goes on top of whatever you're wearing; taking it off puts back what was there.

- **On-use sets** (an AoE trinket, say): click the bar's Use button to put it on, click again to use it (works in combat). Your old item goes back once combat ends, and you get a chat message, sound and on-screen alert when the item is ready again. A freshly equipped trinket can't be used for about 30 seconds; the button shows that countdown.
- **Custom sets** (Fire Res, a farming set): click to put on or take off, or have them come off after combat.
- **Main sets** from the game's equipment manager are on the bar too.
- Hover a bar button to pick another set; Shift-drag to move the bar; right-click takes a set off.
- Make sets on the Gear page: click a slot to use what you're wearing there, or drop an item on it from your bags.
- If an item isn't in your bags, it tells you whether it's in your bank or on another character (from Stash).
- Works alongside Carrot: the two agree on which trinket is your real one.
- **Slayer sets**: items with extra damage against a mob type ("Deals 2 times as much damage to Naga and Satyrs") are read from their tooltips. The Slayer tab lists each mob type with the items you have for it (here, in the bank, or on other characters via Stash) and builds a set in one click, biggest bonus first per slot. You get a chat line when you loot a new one.
- When your target matches one of your slayer sets, the bar's Slayer button glows. Undead, Demon, Beast and other creature types are recognized by the game; others (Naga, Ogre...) by the mob's name or by teaching it: target the mob and click "Set type" on the Slayer tab, Alt-click a slayer set on the bar, or `/cf gear teach Naga`. Taught mobs are remembered for every character.
- Families whose names don't say their type are recognized too, e.g. Blackfathom (Naga), Xavian (Satyr), Gordok (Ogre). Teaching a mob always wins.
- **Extras tab**:
  - Item tooltips say which of your sets an item is in ("Gear: Naga slayer"), so you don't vendor a set piece.
  - Slayer sets can go on by themselves when you target a match, out of combat. They come off after combat unless your next target is the same type. Off by default.
  - Pick a main set per group role (Tank, Healer, Damage). When a group gives you that role, you're asked whether to equip it.
  - **Shaman weapon imbues**: give each set (in the set editor) or main set (on the Extras tab) its imbue. When your weapon is missing it, the bar's imbue button glows; click it to cast. Keybind: **Gear: weapon imbue**.

- **Trinkets & Bars tab**: both trinkets as buttons with a picker, a queue that puts on the next ready trinket once you've used one, an alert when a trinket is ready, and a button for each set. Weapons can be swapped in combat from the set buttons if you allow it.
- **Automatic tab**: sets for dungeons, raids, battlegrounds, forms, stances, swimming, resting and talents, and what automatic swaps leave alone. Out of combat only, and never over a set you put on yourself.

Commands: `/cf gear` opens the page; `/cf gear <set name>` puts a set on or takes it off; `/cf gear off` takes every set off; `/cf gear bar` shows or hides the bar. `/cf gear teach <type>` and `/cf gear forget` teach or forget what your target is. Keybind: **Options → Keybindings → AddOns → ConvrgeForever → Gear: equip / use on-use set**.

### Gold
A movable widget with gold earned this session and gold per hour. Earnings are broken down by source (mobs, chests, quests, vendor, auction house, repairs, flight paths...) and by zone, with your best farming zones and a history of past sessions. Looted items can count at vendor value.

Every character's gold is saved when it logs in, and the widget shows the total your characters hold: on your current faction and ruleset, on the whole ruleset, or on every character (Settings; hover the widget for each character's gold).

The **Daily** page shows net gold per day across all your characters: a bar chart, net and average per day, your best day and the gold your characters hold now. Filter by character, ruleset or faction and by range (7, 30, 90 days or everything), and switch the list between days and alts. Hover a day for its breakdown by source and character; click an alt to see only its days. Switch the chart to **Total** to see the gold your characters held at the end of each day, with the change over the range and the most and least you held. Gold mailed between your characters is left out by default (Settings). The History page has the same character filter.

- `/gold` opens the Gold page
- `/gold reset` starts a new session
- `/gold show|hide` shows or hides the widget

### Time Played
Adds up `/played` across every character on your account, on every ruleset. Each character is read once, a few seconds after you log in, and the chat line that `/played` prints is hidden when ConvrgeForever is the one asking (typing `/played` yourself still shows it). The total is on the Home page; the Time Played page lists every character, where you can leave one out of the total, remove it, or type in a corrected time. The game only tells an addon the `/played` of the character you're logged into, so each character is added the first time you log into it; alts that Gold or Stash already know about show as "not recorded yet" until then (or type their time in).

The **Characters** page puts all of them side by side: level, rested, gold, mail, professions, gear, bag space and raid lockouts, as they were when each was last played.

- `/cf played` prints the total
- `/cf played now` refreshes this character's time
- `/cf played list` opens the Time Played page
- `/cf played debug` shows how this character is saved (name, ruleset, GUID and every saved key)

### LFG
Find a group for your elite and dungeon quests. The LFG page lists your group quests; click one to search the Group Finder for its zone or dungeon. There's also an eye button next to group quests in the quest log. Open it with `/cf lfg`.

### PvP & BG Timers
Timer bars in battlegrounds, blue for Alliance and red for Horde:

- **Node captures**: a bar for every graveyard, tower or base being assaulted, until it changes hands
- **Final score**: who will win, when, and the losing side's final score
- **Alterac Valley**: the 20-minute NPC buff timer (the number is how many enemy towers still stand) and boss/lieutenant health while someone can see them. Health is shared with other ConvrgeForever users in the battleground.
- **Warsong Gulch**: who carries each flag (click a name to target them) and the flag respawn timer
- **Queues**: a bar per battleground queue with the estimated wait (then how long you've waited once past it), the time left to enter when it pops, and the countdown before the gates open. The game's own start countdown can be hidden.

The bars have ConvrgeForever's own flat style, or EllesmereUI's font and panel color. **Style** on the BG Timers page picks one (Auto uses the look our window has; EUI also takes its bar texture). How the bars are filled is **Bar style** under **Appearance**. Alliance and Horde colors always stay on top. Width, height, colors, icons and grow direction are on the same page. Click **Unlock to move** (or `/cf bg unlock`) to get test bars and drag them, then lock again. `/cf bg reset` puts them back in the middle.

The rest starts off:

- **Battleground history**: how each battleground went (won, lost or left early), how long it took, and your kills, deaths, honor, damage and objectives, with totals per battleground and character. Other players' names aren't kept.
- **Enemy team**: in a battleground, the enemy players by class; click a name to target that player. The list changes only out of combat. The game hides health and roles in battlegrounds, so those aren't shown.
- **PvP flag button**: shows if you're flagged and when that drops, and switches it with a click.
- **Nearby enemies**: enemy players nearby with class and level, click to target, with an alert for new ones. It only notices who the game shows you, so enemy nameplates have to be on.
- **Kill on sight**: your own list with notes, where each was last seen and a louder alert. Add someone on the page, with `/cf bg kos target`, or with the **+** on a nearby enemy. Nobody else is told.

### Turn-ins
Hands in repeatable item quests when you talk to the NPC with the items in your bags: Argent Dawn scourgestones, Alterac Valley turn-ins (storm crystals, soldier's blood, armor scraps, mine supplies, harnesses, wing commander medals), Timbermaw feathers and beads, Encrypted Twilight Texts and Felwood salves, Thorium Brotherhood, Zandalar coins, Darkmoon Faire tickets, Ravenholdt junkboxes and more. When an NPC offers several, it picks the first one you have the items for. Each talk hands in once (opening an NPC takes a click, which addons can't do), so talk to them again for the next; the chat line says how many more you have.

The **Turn-ins** page lists them all with what each needs, how many times you can hand it in now and how many you have. Click a row to turn it on or off. A few start off because their items have other uses: the 30-item Argent Dawn turn-ins (the same items make Naxxramas armor), the Fiery Flux ones (Iron Bars, Kingsblood, Heavy Leather) and Winter Veil cookies. A repeatable that isn't listed is added once you hand it in yourself. A choice of rewards or a gold cost is always left to you, and holding **Shift** as you talk to the NPC does it all by hand (the key can be changed). `/cf turnin on|off` switches it.

### Consumables
A raid kit for each character: what your spec brings to a raid and how many to carry.

- **Raid kit page**: flask, elixirs, food, weapon oils/stones/poisons/scrolls, potions, runes and reagents, grouped by type. Each row shows what's in your bags and bank (plus alts and the Warband bank, from Stash) and a status. Buffs show **Active** with time left, weapon enchants **On**, and anything else **OK** or **Short N**.
- The list starts from your spec's default (picked from your spec, or chosen with the **List** buttons) and is yours to change. Use **-**/**+** to set how many to carry and **x** to remove a row. To add an item, shift-click it into the box (or type its ID) and click **Add to kit**. **Reset to default** puts the spec's list back.
- **Raid extras**: Onyxia's Lair adds the Drakefire Amulet and Greater Fire Protection Potions. Hyjal Summit and the Barrow Deeps start empty until their bosses are known; add your own. **Raid: Auto** shows the extras for the raid you're in.
- **Shopping page**: everything you're short of after bags and bank (optionally alts). With the auction house open, **Price at auction house** looks up the cheapest listing for each and totals the cost.
- **Ready check**: prints the buffs and weapon enchants you're missing. `/cf consumes check` does the same any time.
- Item tooltips say how many of an item your kit carries.

Buffs are only read out of combat (the game hides them from addons in combat and during encounters). In that case a row shows the last thing seen, or **?**, never "Missing". The defaults come from guides written before the first raids opened, so expect to adjust them.

- **Bar page**: your own row of usable items, each with a key and rules for when it shows.
- **Reminders page**: icons for missing food, flask, elixirs, weapon enchants, scrolls and class buffs (click to use or cast), and when transmutes, Mooncloth and the Salt Shaker are ready on all your characters.

- **Raid Ready page** (both switches start off): `/cf ready` is a short checklist before a raid: what your kit still lacks and whether it's in your bank, your mail, on another character or still to buy, plus worn gear and missing buffs. It can open by itself when you enter a raid or at a ready check, and never in combat. Share your kit as text, or send it to your group with a click; a kit you're given is shown first, and yours can always be put back.

Commands: `/cf ready` opens the checklist; `/cf consumes share` shares a kit; `/cf consumes` opens the page; `/cf consumes bar` picks the bar's items; `/cf consumes check` lists missing buffs; `/cf consumes reset` restores your spec's default list.

### Class
A section named after your class with quality-of-life tools for it. Each of these starts turned off:

**Every class**: a reminder when your tracking is off, the five-second rule for mana users, and which raid debuffs your target has and lacks. In a fight the game draws those debuffs itself, so no sound can hang on them. Hunters and warlocks get a pet reminder (missing, passive, unhappy), rogues and druids a stealth one.

**Druid**: your mana in every form, and what shifting costs you. **Paladin**: a blessing bar with a button per class in your group (left click for a greater blessing, right click for a single one), a button and key for whoever is next, your aura, seal and Righteous Fury, and a window for who gives what, shared with other paladins who run ConvrgeForever or PallyPower. Shift-scroll over a class changes its blessing. Clicks are chosen out of combat.

**Shaman: totem range.** A small movable frame with a row per totem you have down:

- How far you are from it, with a bar that empties as you walk away: green inside the totem's range, yellow near the edge, red outside it.
- An arrow pointing at the totem, and the time it has left.
- Optional sound when you walk out of a buff totem's range.
- Totems that hit enemies (Searing, Magma, Earthbind...) show the distance in their element's color, never as a warning.

The game doesn't say where a totem is, so the distance is measured from where you stood when you put it down. It keeps working in combat: the game hides totems from addons then, so the frame follows your own totem casts instead. A totem you've never put down out of combat shows no timer until you do once. Inside dungeons and raids the game hides your position from addons: buff totems then show whether their buff is on you (out of combat only), and the rest show **?**. Ranges are Classic's and may differ on WoW Forever.

Commands: `/cf class` opens the section; `/cf class totems unlock` shows sample rows so you can drag the frame (`lock` when done, `reset` to put it back in the middle).

**Shaman: Maelstrom Weapon alert.** At 5 stacks of Maelstrom Weapon (an instant Lightning Bolt), a crown of lightning shows above your character, like the game's spell alerts. The art is the game's own Maelstrom Weapon alert, so nothing extra is installed. On the **Maelstrom** tab you can change the stack count, size, height, opacity, tint, pulse and sound, and preview it. In combat the game hides your buffs from addons, but not from its own Cooldown Manager: put Maelstrom Weapon under **Tracked Buffs** (or Tracked Bars) there, and the alert works in combat too (the tab has a button that opens it). The sound only plays out of combat. `/cf class maelstrom status` says what the game allows; `preview` toggles a preview.

**Hunter: pets.** Three tabs:

- **Pet**: your pet's family, level, happiness, loyalty and free training points, then each ability its family learns: the rank you know, the rank the pet has, the best rank for its level and what to do next (teach it at Beast Training, or go tame a beast that knows it).
- **Taming**: the ranks you're still missing, each with the beasts that teach it, nearest first. Filters for your pet's family or every family, ranks your pet's level allows, and your zone. Click a beast for a map pin (TomTom if you have it).
- **Rare pets**: every rare tameable beast on WoW Forever plus a few sought-after ones (Echeyakee, Sian-Rotam, Ghost Saber), with family, level and zone. Click for a map pin, shift-click to mark one tamed; taming one marks it by itself.

Every tameable beast's level, zone and spawn point comes from WoW Forever's database. Which beast teaches which rank isn't something the game tells addons, so it's learned as you play: right after you tame a beast, the addon reads what it knows and tells you which of its ranks you're missing; learning a rank from a pet records it too. Until a beast is confirmed, those whose family and level fit a rank are listed in gray as worth checking. Open Beast Training once so the addon knows which ranks you have. Beasts known to teach a rank you're missing say so in their tooltip, and targeting one (or a rare you haven't tamed) prints a chat line.

Commands: `/cf class pet`, `/cf class taming`, `/cf class rares` open the tabs; `/cf class pet reset` forgets which ranks you know.

**Hunter: Summon Hawk timers.** Summon Hawk puts no buff on you and no debuff on your target, so the **Hawks** tab adds a small bar per hawk you have out (two at most) with the seconds it has left. The game keeps each hawk in one of your totem slots, and the timer comes from there. If the game hides those slots in combat, the bars start from your own Summon Hawk casts instead and end when that slot changes, or after 18 seconds. You can change the width, row height, color, tenths of a second and an end sound. `/cf class hawks unlock` lets you drag the bars (`lock`, `reset`); `status` says what the game shows.

## Notes

- WoW Forever has rulesets instead of realms; anything that says "ruleset" means the PvP, Normal, RP etc. server you're on.
- Settings are saved account-wide in `ConvrgeForeverDB`, with a few per-character ones in `ConvrgeForeverCharDB`.
