# Testing in game

Everything below passes its automated tests, which run against a stand-in for the game. This is the list of what only the real game can answer. Tick what works and write down what doesn't, with the date and the client build from `/cf report`.

**Tried so far** (26 Dec 2026, client 1.60.1 build 71619): one session with parts of Milestones 1 to 6 on and EllesmereUI's skin found, no errors. Nothing of Milestones 7 and 10 to 15, nor the new look, has been reported on yet.

## How to test

1. Close the game and copy `WTF\Account\<name>\SavedVariables\ConvrgeForever.lua` somewhere safe.
2. Switch on two or three things of one section, play, then go on to the next. When something goes wrong it's then clear whose it is.
3. Keep one owner per job. Two addons selling, buying, accepting quests, swapping gear or showing bags will get in each other's way.
4. Send `/cf report` after a problem, before a reload: the errors are only kept until then. Say what you did just before, in or out of combat, solo or in a group. A picture helps for anything that looks wrong.
5. `/cf off` switches everything off and keeps the settings.

## First, because it spends or destroys something

- [ ] Buy one cheap stack at the auction house (two clicks), then one cheap piece of gear: the price paid is the one shown
- [ ] Post one cheap stack from the Sell tab, then take it back with the Cancel button on its line under My auctions: the price, the count and the auction are the ones shown
- [ ] Post one cheap item, cancel it, fetch it from the mail. `/cf ledger` has each once
- [ ] Trainer panel: "Learn all" with two cheap spells
- [ ] Reagents at a vendor: the button buys what it lists for the price it says
- [ ] `/cf disenchant` on a spare green: only the item shown goes
- [ ] Padlock an item, then visit a vendor with junk selling on: it stays
- [ ] "Put my points in" at the talents, then Undo in the game's own window: nothing is spent

## Asked for on 27 Dec 2026, new and untried

- [ ] Hover a waylaid crate in the bags and as a chat link, after a scan: one line per bundle, the cheapest first, right counts and prices
- [ ] Buy > Crates: click a crate, pick another bundle; the Buy button follows it
- [ ] A crafted item's tooltip: materials cost, then profit or loss; Shift on a stack changes the labels to "stack of N"
- [ ] Minimap spots: with Find Herbs or Find Minerals on, our pin goes at about 100 yards and only the game's dot is left. Note where the game's dot first shows. With tracking off the pin stays
- [ ] `/cf gather`: copy a zone as text and paste it on another account: the preview counts, then the pins say "Shared by"
- [ ] Live sharing with a guild member: a new herb shows up for them within about 10 seconds; names with a surname look right
- [ ] In-world marker, alone: with a quest on the tracker, is the diamond over the right spot, with name and yards? Turn away: does it go to the edge with the arrow pointing the right way? Only ever one marker?
- [ ] Click another quest in the tracker: the marker follows. Click it again to stop: it stays gone
- [ ] With Waypoint arrow on, `/way 52 41`, then clear it: the marker goes to the waypoint, then back to your quest
- [ ] Diamond and zones: track a quest in another zone, then `/way` a spot in another zone: no diamond, also at the screen's edge. Cross into that zone: it comes up. Still there inside a cave of the zone?
- [ ] No diamond at all? (First see that you're in the quest's zone.) Run `/dump C_Navigation.GetFrame(), C_Navigation.HasValidScreenPosition(), C_Navigation.GetTargetState(), C_Navigation.GetDistance(), GetCVar("showInGameNavigation")`
- [ ] Dungeons & Raids > Your Runs: opens in the same window, nothing on top of anything; with the Dungeon journal switch off, `/cf runs` opens a window of its own
- [ ] Titles, tabs and columns have capitals and none is cut off, above all in narrow lists
- [ ] Herbs, ore and chests: pins on a zone's map, none on the continent or world map
- [ ] Rare alert: "Try it" on its card (Journal > Rares) plays the enemy's battleground horn; the other sounds in the list play too
- [ ] Gold widget after a full restart of the game: the same font as after a click on it, from the first second
- [ ] Combat alert: the text floats down and fades, entering and leaving; quick in-and-out doesn't leave text behind
- [ ] Crafting window: Create all left, Create right; with something that can't be made in numbers, Create fills the row
- [ ] Crafting window: opens in place of the game's with only one window visible (also with EllesmereUI); Escape and x close it; the profession icons switch; Create, Create all and an enchant on a picked item work without an error
- [ ] "Game's window" and back; the all-professions page; a linked profession from chat; first opening in combat
- [ ] An anvil or fire turns green within a second as you walk up; the queue counts down by one per craft; groups are named as in the game's list
- [ ] Crafting window moved and resized, then `/reload`: the same place and size
- [ ] Bar style (Look page): the experience bar and other bars are a flat gradient, not EllesmereUI's glossy texture; Two-tone, Soft shade, Solid and Match EllesmereUI switch at once; the gradient ends where the fill ends, also on threat and cast bars in combat
- [ ] Accent color (Look page, also with EllesmereUI on): Horde red turns switches, borders, headings and accent-colored bars red at once, and back with "EllesmereUI's"; anything that stays blue is worth a screenshot
- [ ] Flight timer: a wyvern (Horde) or gryphon (Alliance) sits on the bar at its leading edge and moves with it; a flight with stops has a ring on the bar for each, solid white once passed; pointing at one names it and its time; "Next stop" and "2 stops left" below, or Land there in place of the count; right after a `/reload` in the air it still fits
- [ ] Flight timer: the text on the bar is smaller (11, was 14); **Text size** on its card changes it at once
- [ ] Buy tab, new look: with something on your shopping list it opens on that with the number needed; the list menu beside Up Next, Skip, the 1 / 20 / Need buttons and "Your limit" line; after a purchase it goes on to the next thing
- [ ] Sell tab, new look: it opens on the most valuable item with all of it and 8 hours picked; the coins, "Your price" line and Up Next names fit; clicking a price box selects what is in it; Skip and Post go on to the next
- [ ] Sell tab: pick a recipe (Pattern: Tough Scorpid ...), a stack of cloth and a green piece of gear: each lists what's on sale within a few seconds, with a price filled in

## Milestone 9, Part 1 (29 Dec 2026), new and untried

**Restart the game first (not /reload): there are new files.**

Raid Tools > Marker Bar:

- [ ] In a party, left-click a marker twice, with "act on key down" on and off in the game's settings: on, then off, once per click
- [ ] Right-click a marker with no target: the ground circle appears, and the marker placed has the button's shape and color. No world markers at all means this client has them off
- [ ] Clear world markers takes all of them away
- [ ] As leader: ready check, pull timer, and right-click on the pull timer (does it stop the countdown?)
- [ ] Target something marked, in and out of a dungeon: the clear button shows its marker, and nothing for an unmarked target
- [ ] Lose assistant during a fight: the buttons dim at once and go after it
- [ ] In a party without the lead: can you place a world marker?
- [ ] With EllesmereUI's Raid Tools on, the card says both do the same job and offers a choice

Consumables > Raid Ready:

- [ ] `/cf ready`: the counts match your bags and bank
- [ ] Open a mailbox with a kit item in it and close it: the line says "in mail, last seen"
- [ ] Enter a raid and do a ready check: the list opens. Can your buffs be read there, or are they "unknown"?
- [ ] Pull something: the window is gone at once
- [ ] With a second player who has Share kits with group on: Send to group, outside a raid and inside. Inside, the text may open instead because the game locks addon messages
- [ ] Copy as text, paste it back, use it, `/reload`, Put my kit back

Class > Blessings, with a paladin who uses PallyPower (group up outside a raid first):

- [ ] Both windows show the same blessings, also after one of you reloads
- [ ] They change one of their own: yours follows within a few seconds. You Shift-scroll over a class: theirs follows
- [ ] They lead and set your blessing, your aura and one player's exception: chat says so, your bar changes, and leaving the group brings your own back
- [ ] You lead and set theirs in Assignments
- [ ] Both have a surname: names match, no paladin is listed twice
- [ ] Inside a raid: does it still sync, or does Assignments say it's blocked?
- [ ] The seal button shows one timer, under the icon, in and out of combat; class icons sit in the corners

PvP & BG Timers:

- [ ] Battleground history and Enemy team on, play a battleground to the end: winner, length, score, honor and your numbers match the results window
- [ ] `/reload` once during a match and once on the results screen: one entry, not two
- [ ] Leave a match early ("Left early", not a loss), and join one that's already running (the tooltip says so)
- [ ] Click rows of the enemy team, out of combat and in it, also players with a surname or another ruleset's name: the right one is targeted
- [ ] Filter the game's scoreboard to your own side: the enemy list stays
- [ ] PvP flag button: on, then off; the countdown matches the player frame; once in combat; in a contested zone the tooltip is right
- [ ] Nearby enemies with enemy nameplates on: name, class and level are right and a click targets them; one who comes during a fight has a lock and can be clicked after it
- [ ] Put your target on kill on sight, stay away for over 3 minutes, come back: the red alert with its own sound

### The fight probe: how to run it

Before the raid:

1. `/cf` > Combat > Raid Tools: switch the module on and reload, then switch on **Fight Probe**.
2. In its settings, switch on **Test the group addon channel** (nobody sees those messages). If somebody else in the raid runs ConvrgeForever with both on, we also learn whether messages arrive.
3. Press **Test for 20 seconds** while hitting something. A line in chat says it was saved.
4. Leave DBM or BigWigs on if you use one. If the game's own options have boss warnings or a boss timeline, switch them on.

Everywhere: wait 15 seconds after walking in before the first pull, then play as usual.

- [ ] **Hyjal Summit, The Barrow Deeps, Onyxia's Lair:** target the boss for most of the fight, with a caster (or the boss) as focus and enemy nameplates on. Interrupt something yourself and have somebody else do it; taunt, and have the other tank taunt; have somebody use Power Infusion, Innervate or a big defensive cooldown; target an add while it's crowd controlled. Wipes help: two pulls of one boss show whether its timers repeat. On one easy boss, `/reload` in the middle, once.
- [ ] **A dungeon:** the same on two or three bosses, and one or two ordinary pulls longer than 15 seconds with an interrupt in them.
- [ ] **A battleground:** one whole match, until the result shows, targeting and focusing enemy players now and then with enemy nameplates on.

Afterwards: `/cf raid probe copy`, Ctrl-C, paste the text into the chat with Claude. If the box says there's more, press **Copy new** on the Recordings page until nothing is left. Do it after each evening. If the game stuttered or said "action blocked", say when and add `/cf report`. Then switch the probe off.

## Then, because the game decides

| Section | What we can't know from here |
| --- | --- |
| Map & Travel | Pins in the right places and above the explored parts; the arrow turns the right way; boat times (zone copies may differ); whether lava gives a signal; highlights on herbs and ore |
| Training & Talents | The next talent glows on the right button, also in EllesmereUI's talent window; ranks replaced on bars |
| Professions | Known recipes found after opening each profession; "Craft next"; Alt-click on a recipe; an enchant through the trade window |
| Market | A full scan without much stutter and its 15-minute wait; a page scan; random-suffix gear |
| Upgrades & BiS | The right spec found; picks that make sense; arrows on EllesmereUI's bags; inspecting others in a group |
| Bag Windows | The bag key in the middle of a fight; right-click, split and drag; the bank closing with Escape and by walking away; whether this game has a guild bank or an account bank |
| Journal & Discovery | Whether 5-player bosses count (`ENCOUNTER_END`); a reload mid-run; counts on nameplates in combat; a quest giver new to WoW Forever being learned; the rare alert's target button |
| Redesign, step 1 | **Restart the game first (not /reload): there are new files.** Cut-off text, since the game's font is drawn with a stand-in here; Our look with EllesmereUI on; class color on two characters; blue experience bar with finished quests in yellow; every section of the rail; the reload icon after switching a module; the window at its smallest size; Use EllesmereUI's look on and off again |
| Redesign, step 2 (Home) | The strip against the experience bar, bags and durability, also at the top level; the cards' pictures; a star showing when you point at a window and staying while you move to it; pinning a fourth; the raid kit card's progress line |
| Redesign, step 3 (settings pages) | Sliders: drag, type a number, wheel and arrow keys while typing, Escape; scrolling a page with the mouse over a slider changes nothing; what's on screen follows while dragging, also with the bag window and nameplates; chips; colors beside their switch; EllesmereUI's box |
| Redesign, step 4 (live preview) | **Restart the game first: a new picture and code file.** The nine previews beside (or above) their settings, on and off; each looks like the real thing; the real one doesn't move or show samples; moving ones (swings, sweeps, five seconds) run smoothly; the sweeps stay inside the panel |
| Redesign, step 5 (Modules page) | Rows line up; opening one; a feature's switch in a module that's off; what waits for a reload named at the bottom, and its Reload UI button; EllesmereUI's box at the top; the welcome on a first install |
| Redesign, step 6 (Dungeons & Raids) | Upgrades first and tinted; sorting by each column; a boss's loot and back to all; other enemies; the picture behind the top; a boss's star when pointed at; Find Loot opening the place at the item; the first look while things are still being worked out |
| Dungeon quests | **Restart the game first: a new file.** /cf dungeons, the Quests tab: Gnomeregan, Blackrock Depths and Scarlet Monastery - Library list what cities and zones give, only for that wing; Krol'dok Stronghold and the other new dungeons list new quests as "New Quest" with who takes them. Take one: its giver, side and status are known afterwards. Is a quest listed under a dungeon it has nothing to do with, or is one missing? The run panel shows your quests for the dungeon also when the log has them under a zone |
| Recipes in the dungeon journal | **Restart the game first: a new file.** /cf dungeons, a dungeon, the Recipes tab beside Loot, also with a boss picked; "can learn", "later", "known" for your own professions; Find Loot with Slot set to Recipes; a recipe a boss drops that wasn't listed is there afterwards |
| PvP gear in the dungeon journal | **Restart the game first: new files.** /cf dungeons, the PvP tab: only your faction's gear; prices, marks and ranks against the vendors in Champions' Hall or the Hall of Legends; a few battleground rewards against their quartermaster; Find Loot with a "Premier" item, which opens the tab at it |
| Redesign, step 7 (widgets) | Experience joined to the top bar, the tooltip on the thin line, splitting them with /cf move; the blessing bar in and out of combat, with each state, aura and seal in a fight; the flight card with a stop on the way, landing early |
| New look | The window at its smallest size; the Escape menu with and without EllesmereUI; the character window with EllesmereUI's skin |
| Combat (Milestone 5) | Swing timer, threat and cast bars in a raid, where most values are hidden |

## Known gaps, not bugs

- New quests other than some 100 for dungeons, who gives those, dungeon entrances and bosses new to WoW Forever are learned as they're met. So are tier 1 and 2 and other gear the data lacks.
- Which dungeon bosses drop the blue patterns comes from players' reports. Bosses nobody reported yet (most of the new dungeons, Blackrock Depths after Phalanx) are learned when one drops a recipe for you.
- Anything marked `*` or "Classic" comes from WoW Classic and may differ.
- Market prices and charts need three or more days of scans. Prices are kept per ruleset and side.
- Rankings are our own estimates. Effects such as trinket procs are named, not scored.
- Craft requests, spam patterns and names in the place finder only work in English.
- In combat the game hides many values from every addon: marks wait, and a rare found in a fight has no target button.

## Found

<!-- date, build, section, what happened, fixed in -->
- 27 Dec 2026, Map & Travel: "Button:SetPropagateMouseMotion()" blocked when a minimap pin was first needed in combat. The game refuses that call in combat on any frame, so it now waits until the fight ends. Try again: ride through a zone with spots on the minimap while in combat, no error; point at a pin after the fight and its tooltip shows.
- 27 Dec 2026, Progress: the experience bar looked glossy, since our bars copied EllesmereUI's bar texture. They're a flat gradient now, with a choice of styles on the Look page.
- 27 Dec 2026, Market: the Sell tab said "no answer" and "Nobody sells it now" for a pattern with dozens on sale. We asked with an item key at level 0 and dropped answers under any other; it now uses the key of the item in the bag, takes any answer for the item, and searches by name when none comes. (What the game really did isn't confirmed: if it happens again, note how long it took.)
- 27 Dec 2026, Journal & Discovery: "Your runs" opened a second window that mixed with the dungeon window. It's a tab in there now.
- 28 Dec 2026, memory: 50 MB in use at login (74 with what waits to be cleaned up). Dungeon boss loot took all gear apart 5 seconds after login and kept it. It keeps only who drops what now, some 17 MB less in our stand-in client. Try again: `/cf report` right after a reload, wait 30 seconds first; it has a Memory line and says which saved data is big. Also check that boss tooltips and the loot in the dungeon window are as before.
- 28 Dec 2026, Kept macros: health, mana, bandage and food should always use the best you carry. They skipped anything in the raid kit, took conjured food at half the strength, and never used Well Fed food. Now what restores the most at your level wins (your keep list still counts), and the old behavior is a switch on each card. Try again: loot or buy a better potion, bandage, food or drink out of combat, or level up into one you carry, and the macro changes about a second later. If one doesn't, its card on Bars & Macros > Kept Macros says why.
- 28 Dec 2026, setting cards and the Modules page: a click that just missed a switch shut the whole card. Only its top bar opens and shuts it now. Try again: click between the options of an open card, nothing happens; click its top bar, it shuts; the switch on the bar still works.
- 28 Dec 2026, Home: a card you took off came back at the next login, and the raid kit card never showed its progress line. Both fixed with step 2 of the redesign. Try again: take a card off, `/reload`, it stays off.
- 29 Dec 2026, Journal & Discovery: "First Raw Spotted Yellowtail: 5 of 27" while mining, with no such fish looted. Collections remembered what you had by name, and names of items load late, so a fish caught earlier looked new at the next loot. It goes by item ID now. Try again: log in fresh, then loot and mine: no alert for a fish you've caught before; a first herb, ore or fish still gives one.
- 29 Dec 2026, Journal & Discovery: Plans: Justicar's Gloves dropped from Chief Ukorz Sandscalp and weren't listed. Most dungeon bosses draw from a shared pool of patterns, and our source named one creature per recipe. The five pools are in now. Try again: Zul'Farrak, the Recipes tab, Chief Ukorz Sandscalp: 20 recipes, Justicar's Gloves among them.
- 30 Dec 2026, memory: some 30 MB more in five minutes of quests and looting. Not a leak (46 MB in use once cleaned up), but every bag change read all bags seven times over, a new table for each slot: kept macros four times, buff reminders, slayer sets and gear learning once each. They ask for item IDs only now (`L.EachID`), which makes no tables. Try again: `/cf report` before and after a few minutes of looting; memory should climb more slowly. Also check that a better potion or food still gets into its macro, and that the food reminder still picks food from your bags.
- 30 Dec 2026, Journal & Discovery: with All bosses picked, an item that several bosses drop was listed once for each. It's one row now, "Multiple bosses", with the best chance; its tooltip lists each boss and its chance. Try again: Scholomance, Loot: Hammer of the Vesper is there once; hover it for the four bosses, then pick one of them: the row names that boss.
- 30 Dec 2026, Kept macros: they didn't update by themselves, and their cards asked for Overwrite. A macro whose text wasn't exactly what we last wrote counted as edited and was left alone for good. That can happen without an edit: the game saves macros apart from our settings, so a crash or a second computer is enough. They're always updated now; other text is kept first, with a line in chat, and Restore mine on the card brings it back and stops the updates. Not confirmed yet that this was the cause here. Try again: log in, loot or buy a better potion or food out of combat, and look at the macro a second later. If it still doesn't change: what its card on Bars & Macros > Kept Macros says.
- 31 Dec 2026, Fishing: with double right-click to cast on, mouse clicks felt off. After any quick right-click the right button was ours for 0.4 seconds, so turning the camera right after a click cast instead, and clicking the bobber twice cast again. It's ours only from the second press of a double-click to its release now; held, that press turns the camera. The cast key also couldn't catch: with the line out it cast again. It's the game's Interact Key while the line is out now. Neither was seen failing in the client. Try again, pole equipped: double right-click water casts once; a quick click and then a held right button turns the camera, and it stops on release; clicking the bobber twice loots it. With the cast key set (Fishing > Settings says which it is): press to cast, press on the splash to loot, press to cast. If the key doesn't loot, note whether the bobber gets the game's interact icon.
- 31 Dec 2026, Upgrades & BiS: the character panel's stat tooltips said "One point is worth 1 to you", which meant nothing without the unit. They compare with your role's main stat now (stamina for tanks, attack power, spell damage or healing) and say what all you have adds up to. Try again: hover Dodge and Stamina on the character window's gear panel.
