# ConvrgeForever

A pack of small quality-of-life addons for **WoW Forever**, all in one `/cf` window. Each module does one niche job and can be switched off on its own.

## With NaowhForever

ConvrgeForever is meant to run alongside [NaowhForever](https://github.com/naowh-gaming/NaowhForever), and only adds what it doesn't do. A few modules overlap with a NaowhForever feature. When that feature is switched on in `/nf`, ours steps aside so the two never fight over the same gear, keys or tooltips. Your data is kept, and turning their feature off (then `/reload`) brings ours back.

| Module | Steps aside for NaowhForever's | Then |
|---|---|---|
| Fishing | One-Key Fishing | paused |
| Carrot | Gear Sets with a set picked for "while mounted" | paused |
| BG Timers | Battleground Timers or Flag Carriers | paused |
| Turn-ins | Hand In Quests | still picks the right turn-in from the NPC's list; NaowhForever presses Complete and takes the reward |
| Stash | Alt Item Counts | keeps scanning for Gear and Consumables; the tooltip shows only the Warband bank, which theirs doesn't count |
| Quality of Life | each switch's own twin (Auto Repair, Sell Junk, Accept Quests, Hand In Quests, Faster Auto Loot, Tooltips, Combat Alert...) | that one switch waits, marked **(NF)** on its tab; the rest keep working, and no reload is needed |

`/cf` > General shows which modules are paused and which NaowhForever feature they share with.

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

- `/cf` (or `/convrge`) opens the window. The minimap button and the AddOn compartment menu open it too.
- The window opens on **Home**: your total time played and a shortcut to every module.
- The sidebar groups the modules (Character, Account, Activities, Everyday), with **General** at the bottom. Turn modules on or off on the General page.
- The **search box** at the top of the sidebar finds pages and settings by keyword (try "tooltip", "minimap", "totem" or "played"). Click a result, or press Enter for the first one; Escape clears it.
- Drag the bottom-right corner to resize the window (lists show more rows and wider columns); double-click it to go back to the default size. The size is remembered.
- **EllesmereUI is optional.** With it installed, the window follows your EllesmereUI theme, accent color and font; without it, the addon uses its own dark style and you pick an accent color on the General page.

## Modules

### Stash
Item counts across all your characters in the item tooltip: bags, equipped gear, character bank and Warband bank. Shows every character, or only the current ruleset and faction.

- `/stash` opens the Stash page
- `/stash <item link, ID or name>` prints counts in chat
- `/stash delete <name or name-ruleset>` forgets a character

Replaces the standalone **StashCount** addon and imports its data.

### Fishing
- Double right-click to cast; applies your best lure first if the pole has none
- One key swaps between your fishing pole and fishing gear and your weapons and normal gear
- Info line with zone, skill needed, your effective skill and lure timer
- Zone guide for where you can fish without getaways, a catch log per subzone, and session stats

Commands: `/ff` opens the window; `/ff help` lists the rest (`where`, `zone`, `spots`, `swap`, `gear`, `session`, `lure`, `dbl`, `info`).
Keybinds are under **Options → Keybindings → AddOns → ConvrgeForever**.

Replaces the standalone **FishFriend** addon and imports its data.

### Carrot
Puts **Carrot on a Stick** in your top trinket slot when you mount and puts your trinket back when you dismount. Swaps wait until you're out of combat and done casting. Can skip dungeons and raids. `/cf carrot on|off`.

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
- When your target matches one of your slayer sets, the bar's Slayer button glows. Undead, Demon, Beast and other creature types are recognized by the game; others (Naga, Ogre...) by the mob's name or by teaching it: target the mob and click "Target is a ..." on the Slayer tab, Alt-click a slayer set on the bar, or `/cf gear teach Naga`. Taught mobs are remembered for every character.
- Families whose names don't say their type are recognized too, e.g. Blackfathom (Naga), Xavian (Satyr), Gordok (Ogre). Teaching a mob always wins.
- **Extras tab**:
  - Item tooltips say which of your sets an item is in ("Gear: Naga slayer"), so you don't vendor a set piece.
  - Slayer sets can go on by themselves when you target a match, out of combat. They come off after combat unless your next target is the same type. Off by default.
  - Pick a main set per group role (Tank, Healer, Damage). When a group gives you that role, you're asked whether to equip it.
  - **Shaman weapon imbues**: give each set (in the set editor) or main set (on the Extras tab) its imbue. When your weapon is missing it, the bar's imbue button glows; click it to cast. Keybind: **Gear: weapon imbue**.

Commands: `/cf gear` opens the page; `/cf gear <set name>` puts a set on or takes it off; `/cf gear off` takes every set off; `/cf gear bar` shows or hides the bar. `/cf gear teach <type>` and `/cf gear forget` teach or forget what your target is. Keybind: **Options → Keybindings → AddOns → ConvrgeForever → Gear: put on / use on-use set**.

### Gold
A movable widget with gold earned this session and gold per hour. Earnings are broken down by source (mobs, chests, quests, vendor, auction house, repairs, flight paths...) and by zone, with your best farming zones and a history of past sessions. Looted items can count at vendor value.

Every character's gold is saved when it logs in, and the widget shows the total your characters hold: on your current faction and ruleset, on the whole ruleset, or on every character (Settings; hover the widget for each character's gold).

The **Daily** page shows net gold per day across all your characters: a bar chart, net and average per day, your best day and the gold your characters hold now. Filter by character, ruleset or faction and by range (7, 30, 90 days or everything), and switch the list between days and alts. Hover a day for its breakdown by source and character; click an alt to see only its days. Switch the chart to **Total** to see the gold your characters held at the end of each day, with the change over the range and the most and least you held. Gold mailed between your characters is left out by default (Settings). The History page has the same character filter.

- `/gold` opens the Gold page
- `/gold reset` starts a new session
- `/gold show|hide` shows or hides the widget

### Time Played
Adds up `/played` across every character on your account, on every ruleset. Each character is read once, a few seconds after you log in, and the chat line that `/played` prints is hidden when ConvrgeForever is the one asking (typing `/played` yourself still shows it). The total is on the Home page; the Time Played page lists every character, where you can leave one out of the total, remove it, or type in a corrected time. The game only tells an addon the `/played` of the character you're logged into, so each character is added the first time you log into it; alts that Gold or Stash already know about show as "not read yet" until then (or type their time in).

- `/cf played` prints the total
- `/cf played now` reads this character's time again
- `/cf played list` opens the Time Played page
- `/cf played debug` shows how this character is saved (name, ruleset, GUID and every saved key)

### LFG
Find a group for your elite and dungeon quests. The LFG page lists your group quests; click one to search the Group Finder for its zone or dungeon. There's also an eye button next to group quests in the quest log. Open it with `/cf lfg`.

### BG Timers
Timer bars in battlegrounds, blue for Alliance and red for Horde:

- **Node captures**: a bar for every graveyard, tower or base being assaulted, until it changes hands
- **Final score**: who will win, when, and the losing side's final score
- **Alterac Valley**: the 20-minute NPC buff timer (the number is how many enemy towers still stand) and boss/lieutenant health while someone can see them. Health is shared with other ConvrgeForever users in the battleground.
- **Warsong Gulch**: who carries each flag (click a name to target them) and the flag respawn timer
- **Queues**: a bar per battleground queue with the estimated wait (then how long you've waited once past it), the time left to enter when it pops, and the countdown before the gates open. The game's own start countdown can be hidden.

The bars take on the look of the UI you run: EllesmereUI's bar texture, font and panel color, or NaowhForever's theme and gradient bars, or ConvrgeForever's own flat style. **Style** on the BG Timers page picks one (Auto tries EllesmereUI, then NaowhForever). Alliance and Horde colors always stay on top. Width, height, colors, icons and grow direction are on the same page. Click **Unlock to move** (or `/cf bg unlock`) to get test bars and drag them, then lock again. `/cf bg reset` puts them back in the middle.

### Turn-ins
Hands in repeatable item quests when you talk to the NPC with the items in your bags: Argent Dawn scourgestones, Alterac Valley turn-ins (storm crystals, soldier's blood, armor scraps, mine supplies, harnesses, wing commander medals), Timbermaw feathers and beads, Encrypted Twilight Texts and Felwood salves, Thorium Brotherhood, Zandalar coins, Darkmoon Faire tickets, Ravenholdt junkboxes and more. When an NPC offers several, it picks the first one you have the items for. Each talk hands in once (opening an NPC takes a click, which addons can't do), so talk to them again for the next; the chat line says how many more you have.

The **Turn-ins** page lists them all with what each needs, how many times you can hand it in now and how many you have. Click a row to switch it on or off. A few start off because their items have other uses: the 30-item Argent Dawn turn-ins (the same items make Naxxramas armor), the Fiery Flux ones (Iron Bars, Kingsblood, Heavy Leather) and Winter Veil cookies. A repeatable that isn't listed is added once you hand it in yourself. A choice of rewards or a gold cost is always left to you, and holding **Shift** as you talk to the NPC does it all by hand (the key can be changed). `/cf turnin on|off` switches it.

### Consumables
A raid kit for each character: what your spec brings to a raid and how many to carry.

- **Raid kit page**: flask, elixirs, food, weapon oils/stones/poisons/scrolls, potions, runes and reagents, grouped by type. Each row shows what's in your bags and bank (plus alts and the Warband bank, from Stash) and a status. Buffs show **Active** with time left, weapon enchants **On**, and anything else **OK** or **Short N**.
- The list starts from your spec's default (picked from your spec, or chosen with the **List** buttons) and is yours to change. Use **-**/**+** to set how many to carry and **x** to remove a row. To add an item, shift-click it into the box (or type its ID) and click **Add to kit**. **Reset to default** puts the spec's list back.
- **Raid extras**: Onyxia's Lair adds the Drakefire Amulet and Greater Fire Protection Potions. Hyjal Summit and the Barrow Deeps start empty until their bosses are known; add your own. **Raid: Auto** shows the extras for the raid you're in.
- **Shopping page**: everything you're short of after bags and bank (optionally alts). With the auction house open, **Price at auction house** looks up the cheapest listing for each and totals the cost.
- **Ready check**: prints the buffs and weapon enchants you're missing. `/cf consumes check` does the same any time.
- Item tooltips say how many of an item your kit carries.

Buffs are only read out of combat (the game hides them from addons in combat and during encounters). In that case a row shows the last thing seen, or **?**, never "Missing". The defaults come from guides written before the first raids opened, so expect to adjust them.

Commands: `/cf consumes` opens the page; `/cf consumes check` lists missing buffs; `/cf consumes reset` restores your spec's default list.

### Quality of Life
Small everyday things, each a switch you turn on or off, on five tabs. Settings are shared by all your characters.

- **Loot**: repair at vendors (guild bank money first, if your guild allows), sell grey items at vendors, name the quest reward a vendor pays the most for, faster auto loot, skip the bind on pickup question when you're not in a group, type DELETE for you when destroying an item (you still press the button).
- **Quests**: accept quests (and escort or shared quests), pick quests from an NPC's list (finished ones first, grey ones left alone), hand them in and take the reward. A choice of rewards or a gold cost is left to you, and holding **Shift** as you talk to the NPC does it all by hand (the key can be changed). Repeatable quests are left to the Turn-ins module. Also: tell your party your quest progress, and quest levels in chat links.
- **Group**: accept summons and resurrections (from people you know, or anyone), release your spirit in battlegrounds, Free for All loot when you form a party, decline duels and party invites (friends and guild get through), and invite players who whisper you a word ("inv").
- **Interface**: spell, item, NPC and quest IDs on tooltips; hide red error text, zone names and "Screen captured"; skip cinematics; mute spell fizzle, the auction house and mechanostriders.
- **Alerts**: a flash of text entering and leaving combat, a combat timer, a low durability warning and unspent talent points. Unlock them on the tab (or `/cf qol move`) to drag them.

These overlap with NaowhForever's Quality of Life, so each switch waits while NaowhForever's own switch for the same job is on (the tab marks it **(NF)**). The ones NaowhForever has on out of the box (repair, sell junk, accept and hand in quests, faster loot, tooltip IDs, combat alert) start on here too, so turning one off in `/nf` hands that job to ConvrgeForever straight away.

Commands: `/cf qol` opens the section; `/cf qol move` unlocks or locks the on-screen texts.

### Class
A section named after your class with quality-of-life tools for it. It only shows up for classes that have something so far.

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

Every tameable beast's level, zone and spawn point comes from WoW Forever's database. Which beast teaches which rank isn't something the game tells addons, so it's learned as you play: right after you tame a beast, the addon reads what it knows and tells you which of its ranks you're missing; learning a rank from a pet records it too. Until a beast is confirmed, those whose family and level fit a rank are listed in grey as worth checking. Open Beast Training once so the addon knows which ranks you have. Beasts known to teach a rank you're missing say so in their tooltip, and targeting one (or a rare you haven't tamed) prints a chat line.

Commands: `/cf class pet`, `/cf class taming`, `/cf class rares` open the tabs; `/cf class pet reset` forgets which ranks you know.

**Hunter: Summon Hawk timers.** Summon Hawk puts no buff on you and no debuff on your target, so the **Hawks** tab adds a small bar per hawk you have out (two at most) with the seconds it has left. The game keeps each hawk in one of your totem slots, and the timer comes from there. If the game hides those slots in combat, the bars start from your own Summon Hawk casts instead and end when that slot changes, or after 18 seconds. You can change the width, row height, color, tenths of a second and an end sound. `/cf class hawks unlock` lets you drag the bars (`lock`, `reset`); `status` says what the game shows.

## Notes

- WoW Forever has rulesets instead of realms; anything that says "ruleset" means the PvP, Normal, RP etc. server you're on.
- Settings are saved account-wide in `ConvrgeForeverDB`, with a few per-character ones in `ConvrgeForeverCharDB`.
