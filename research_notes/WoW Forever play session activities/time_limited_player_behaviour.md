# Time-limited player behaviour, needs and design patterns (for a "what should I do with the time I have?" recommender)

Research date: 29 November 2026.

**Read this first: reliability of these notes.** This session could run web searches but could not open most pages. Direct fetches failed for us.forums.blizzard.com, www.curseforge.com, www.gamedeveloper.com, blizzardwatch.com, forg.gg and homepage.iis.sinica.edu.tw (hosts outside the session's allowed network), and the one Wowhead page that did load returned no article body. Reddit threads did not surface in any search. So:

- Almost every finding below comes from a **search-result summary of the page, not from reading the page**. Quoted fragments are fragments the search tool surfaced; I could not check them against the full text or context. Treat wording as approximate.
- Each finding is tagged **[DATA]** (survey or measurement), **[DEV]** (developer statement or official listing text), or **[ANECDOTE]** (forum or blog opinion).
- Where a summary did not say exactly which page a fragment came from, I say "attribution uncertain".
- No Reddit evidence (r/classicwow, r/wow, r/daddit, r/MMORPG) and no MMO-Champion evidence was obtained. That is a gap, not a finding that such threads don't exist.

**Scope change during research.** The coordinator narrowed the addon to **level 60 characters only**. Section 0 below was added for that and is the most relevant section. In sections 1-7, anything about leveling, rested XP and inn-parked alts is now background only; the material on group forming, hard stops, interruptibility, session data, existing addons and other games' designs applies unchanged at 60.

---

## 0. Level 60 focus: what time-limited max-level players do, how they handle raids and dungeons with a hard stop, and how they prepare

### Takeaway
At 60 the time problem shifts from "a dungeon doesn't fit" to "raiding has a large fixed cost outside the raid itself": the first hour of a raid night goes on organising, and consumables, world buffs and repairs cost gold that itself takes hours to farm (one Classic-era estimate: about 400 gold per raid night at about 50 gold per hour). WoW Forever's own level 60 loop, per third-party guides, is dungeons for pre-raid gear, a once-a-week dungeon quest, reputation, honor, professions and gold, with three weekly-lockout raids due on 9 December 2026. None of this could be read in full, and WoW Forever details are from guides that disagree with each other.

### Cited Findings
What level 60 players do (Classic-era forum anecdote):
- [ANECDOTE] A 2019 Blizzard EU thread, "For those already 60: How are you spending your endgame?", lists typical goals: pre-raid best-in-slot gear, phase 1 raid gear, all alchemy recipes, the epic mount, Hydraxian Waterlords reputation; the poster raided Molten Core and Onyxia weekly and did PvP in downtime — [Blizzard EU forums](https://eu.forums.blizzard.com/en/wow/t/for-those-already-60-how-are-you-spending-your-endgame/92134)
- [ANECDOTE] Other things 60s say they do: farm gold, level professions and alts, world PvP — [AnandTech: What are you doing in End game?](https://forums.anandtech.com/threads/yawt-what-are-you-doing-in-end-game.1613765/post-16026442); [AnandTech: WoW LVL 60s](https://forums.anandtech.com/threads/wow-lvl-60s.1497446)
- [ANECDOTE] Complaint that post-60 content does not fit short sessions: raiding described as "5 hours dedication per session" and a "waiting game"; another says endgame instances are hard to get into without a guild ("you better be a good hunter in a big guild, or its hard to find groups that'll take you"). Original-vanilla-era posts — [AnandTech forums](https://forums.anandtech.com/threads/wow-lvl-60s.1497446) (attribution among the AnandTech threads uncertain)

Raiding with a hard stop:
- [ANECDOTE] A Classic forum thread on two-night guilds calls two nights a week the casual/semi-hardcore norm and says one night suits only very laid-back guilds; it also says "the first hour of any play night is going to be organizing the raid and getting everyone there" — [Blizzard forums: 2 night guild viability](https://us.forums.blizzard.com/en/wow/t/2-night-guild-viability/246564)
- [ANECDOTE] Tight schedules do work in practice elsewhere: a retail recruitment post claims Ahead of the Curve on 2 hours of raiding a week — [Blizzard forums: Looking for casual raiding](https://us.forums.blizzard.com/en/wow/t/looking-for-casual-raiding/2285521)
- [ANECDOTE] A Classic player describes a guild running Temple of Ahn'Qiraj one night a week — [Steve Rousseau, Substack](https://steverousseau.substack.com/p/people-are-cruel-in-world-of-warcraft) (attribution between this and his "Power Creep" post uncertain)
- [ANECDOTE] The "gotta go put kids to bed" departure three hours into a raid night (see section 1) — [AnandTech forums](https://forums.anandtech.com/threads/thinking-about-playing-wow-again.2090390/latest)

Preparation cost (consumables, world buffs, gold):
- [ANECDOTE] One Classic raider's weekly ritual of buying potions and food before raid night came to roughly 400 gold per night once world buff costs (about 25 gold) and repairs (10-20 gold) were added; the guild expected members to arrive with numerous consumables — [Steve Rousseau, Substack: Power Creep](https://steverousseau.substack.com/p/power-creep)
- [ANECDOTE] A decent gold-farming rate was put at roughly 50 gold per hour, with a Flask of the Titans around 100 gold. 2019-2020 Classic economy; will not match WoW Forever prices — [Tony Sheng, Substack](https://tonysheng.substack.com/p/some-games-need-closed-ecosystems)
- [ANECDOTE] World buffs are a route-planning chore: several buffs from different zones, each expiring within one to two hours, collected in order before raid time — [Steve Rousseau, Substack: Power Creep](https://steverousseau.substack.com/p/power-creep) (attribution uncertain between the Substack pieces)
- [ANECDOTE, WoW Forever, recent] A thread in the official **WoW Forever** forum, "Consumables in raids - please keep it low", about six weeks old at research time, argues the allowed amount of consumables "makes raid prep quite the chore" and that removing world buffs would shrink prep time; the poster says a top vanilla guild cleared most content without stacking world buffs or alchemy buffs — [Blizzard forums, WoW Forever General](https://us.forums.blizzard.com/en/wow/t/consumables-in-raids-please-keep-it-low/2386135)

WoW Forever at 60 (third-party guides, search summaries only; guides disagree on details):
- [GUIDE] Three level 60 raids are due to open together on 9 December 2026: Barrow Deeps (10 players, 8 bosses), Hyjal Summit (20 players, 13 bosses) and Onyxia's Lair (40 players). Resets are "currently planned" as weekly; loot tables were not published at research time — [GameRant](https://gamerant.com/world-of-warcraft-forever-raids-release-december-9); [Timesaver.gg](https://timesaver.gg/blog/wow-forever-raids-dec-9-prep-checklist)
- [GUIDE] A weekly quest from Pix Xizzix in Booty Bay sends the player into endgame dungeons for three items; the reward is an Undermine Satchel worth roughly 10-100 gold. It rotates among four "In Demand" versions and each level 60 character can do it once a week — [ConquestCapped: weekly quest](https://conquestcapped.com/guides/wow-forever/wow-forever-weekly-quest/)
- [GUIDE] Other listed level 60 activities: dungeons for pre-raid gear and Tier 0.5, Onyxia attunement (one guide rates it high priority), professions, PvP ranks and honor (weekly capped), Legacy Points, reputation including Cargo Label deliveries and a Dire Maul-related weekly, and gold for mounts — [ConquestCapped: what to do at 60](https://conquestcapped.com/guides/wow-forever/wow-forever-what-to-do-at-60/); [World of Matticus](https://worldofmatticus.com/what-to-do-at-level-60-in-wow-forever/); [Overgear](https://overgear.com/guides/wow-forever/what-to-do-at-level-60/); [misti.services](https://misti.services/blog/wow-forever-level-60-endgame-checklist)
- [GUIDE] An article titled "What to Do at Level 60 in WoW Forever: Is an OSRS Slayer System the Answer" (URL slug "level-60-casual-players") suggests there is live discussion of casual players lacking things to do at 60; content not readable — [ezg.com](https://www.ezg.com/blog/wow-forever-level-60-casual-players)
- Several of these sites (Overgear, ConquestCapped, misti.services, ezg, Timesaver) sell boosting or gold; treat their priorities as commercially coloured.

### Inferences
(My synthesis; not sourced recommendations.)
- At 60, activities fall into three kinds the recommender should treat differently: **scheduled group commitments** (raids: fixed start, weekly lockout, others depend on you), **ad hoc group runs** (dungeons, weekly dungeon quest: variable forming time, hard to leave), and **solo upkeep** (gold, consumables, reputation, professions, auction house: fully pausable). A time-limited player's week is mostly the third kind in service of the first.
- A plausible mapping for a level 60 character, to be checked against the duration research:
  - 15 min: auction house and mail, craft or buy consumables, cooldown crafts, repair, bank tidy, check what the weekly needs.
  - 30 min: a short gold or materials loop, a reputation hand-in run, restock for raid.
  - 60 min: a solid farming session, or a dungeon only with a ready-made group.
  - 120 min: a pick-up dungeon including forming, or the weekly dungeon quest; a 10-player raid may fit if the group is organised (unverified).
  - 180 min: a raid night, or two dungeons.
- **Work backwards from the raid.** Because prep has a known cost (consumables, gold, attunement, buffs with one-to-two-hour timers), the highest-value suggestion in a short session before raid day is "you are short N of X for Tuesday". The addon can know the raid day, the lockout state and (via Stash) what is in bags and bank. This is a concrete form of the "falling behind" worry.
- **Weekly deadlines change priority.** Anything with a weekly reset (raids, the Pix Xizzix quest, honor cap, the Dire Maul weekly) should rise in rank as reset approaches and disappear once done. This is what checklist addons already do; adding a time budget is the new part.
- **Hard-stop handling for raids.** The addon cannot make a raid shorter, but it can show whether the stated budget covers "organising hour plus run", and suggest the smaller raid sizes or a dungeon instead when it does not. The first-hour-is-organising observation means a 2-hour budget is realistically one hour of bosses.
- **World buffs as a timed route.** If WoW Forever has world buffs, their one-to-two-hour expiry makes buff collection a last-session-before-raid activity with a fixed order, not something to do the night before. Whether WoW Forever has them, and whether they persist through logout, is unconfirmed.
- **Gold as the convertible currency of time.** With prep priced in gold and farming priced in gold per hour, the addon can express a raid night's prep as minutes of farming, which tells a time-limited player whether to farm or buy.

### Gaps
- No evidence from time-limited level 60 players themselves about how they split 15-180 minute sessions; the mapping above is inference.
- No sourced data on how common hard-stop raid schedules are in Classic guilds, or on how pick-up raids handle people leaving.
- WoW Forever specifics are unverified and partly contradictory across guides: raid reset schedule, weekly quest dungeon list, Legacy Points rules, whether world buffs exist, consumable limits, raid durations.
- The raids were not yet live at research time (opening 9 December 2026), so there is no player experience of raid length or prep on WoW Forever.
- Gold figures are from the 2019-2020 Classic economy and should not be reused as numbers.

---

## 1. What do time-limited WoW players say they struggle with?

### Takeaway
The recurring complaints in the Blizzard-forum and Warcraft Tavern threads that surfaced are that group content does not fit a 1-2 hour window (group forming alone eats the session), that sessions overrun into family time, and that play has to be scheduled around children's bedtimes. Evidence is thin and old (2008-2019 era threads), and I could not read the threads themselves.

### Cited Findings
- [ANECDOTE] A Blizzard forum commenter estimated Classic 5-man dungeons at "40 minutes to an hour"; another warned that group formation alone can eat the time, and that PvP rank goals are not realistic on 1-2 hours a night as a mostly solo player. Attribution uncertain between the threads listed; most likely this one — [Classic WoW casual friendly for a busy mama? (Blizzard forums)](https://us.forums.blizzard.com/en/wow/t/classic-wow-casual-friendly-for-a-busy-mama/184182)
- [ANECDOTE] In the same thread a commenter noted that on a PvE ruleset you can flag for PvP only when you want to, so unwanted world PvP does not cost you "a wasted session" — [Classic WoW casual friendly for a busy mama?](https://us.forums.blizzard.com/en/wow/t/classic-wow-casual-friendly-for-a-busy-mama/184182)
- [ANECDOTE] Parents describe a fixed pattern: come home, spend time with the kids, play after bedtime; one expected playtime to be limited to "a few nights a week" once the baby is older. Attribution uncertain among these threads — [Wow as a new parent](https://us.forums.blizzard.com/en/wow/t/wow-as-a-new-parent/2029011); [Time, WoW, Work, and Family](https://us.forums.blizzard.com/en/wow/t/time-wow-work-and-family/1399927); [Wow and parenting (EU)](https://eu.forums.blizzard.com/en/wow/t/wow-and-parenting/85317); [Just had a newborn. My gaming is over? (EU)](https://eu.forums.blizzard.com/en/wow/t/just-had-a-newborn-my-gaming-is-over/67077)
- [ANECDOTE] Overrun is a stated fear: one poster described 2-4 hour sessions making them late for family dinners; the main reply advised self-discipline, with about 1 hour a day and a few more hours at weekends as a reasonable budget. Most likely source — [Warcraft Tavern: "scared that i will play too much and my family will suffer"](https://www.warcrafttavern.com/community/wow-classic-general/scared-that-i-will-play-too-much-and-my-family-will-suffer-from-this-kind-of-addiction-best-to-not-play-classic-and-pla/); related thread — [Warcraft Tavern: time dedication](https://www.warcrafttavern.com/community/wow-classic-general/time-dedication/)
- [ANECDOTE] Mid-group departure is a known social cost: an old forum thread describes players who, three hours into an evening, told their raid group "gotta go put kids to bed" — [AnandTech forums: thinking about playing WoW again](https://forums.anandtech.com/threads/thinking-about-playing-wow-again.2090390/latest)
- [ANECDOTE] The "this is a game for dads and casual players" framing is mainstream enough to have been the centre of a 2024 streamer controversy over Season of Discovery's Sunken Temple raid difficulty — [Sportskeeda](https://www.sportskeeda.com/esports/news-this-game-dads-f-king-casual-players-asmongold-unhappy-wow-classic-sod-phase-3-most-difficult-raid)
- [ANECDOTE] In another game, parent-oriented guilds explicitly promise that members will not be removed for prolonged absence, which shows the obligation worry is common enough to be a recruiting point — [Old Republic Dads Alliance (Steam group)](https://steamcommunity.com/groups/oldrepubOldRepublicDadsAlliance)
- [DATA, interpretation] Quantic Foundry suggests older gamers likely have less disposable time, which may reduce interest in highly social activities that need time set aside, such as MMO raiding — [Quantic Foundry: The Evolution of Play](https://quanticfoundry.com/?p=57788) (attribution to this specific post uncertain; see section 4)

### Inferences
- The dominant pain is not "nothing to do" but "the thing I want (a dungeon) has an unpredictable front end (forming, travel) and an unbreakable middle". A recommender should treat group-forming time as part of an activity's cost and as its main source of variance.
- Players budget in whole evenings after bedtime, so the stated time budget is usually a hard stop, not a soft one. Suggestions should fit inside the budget with slack, not fill it.
- Decision paralysis, "falling behind" and fear of leaving a group mid-dungeon were named in the brief; I found direct evidence only for the last (the "put kids to bed" example) and for overrun. The others remain plausible but unevidenced here.

### Gaps
- No Reddit threads were retrieved, so the largest body of "dad gamer" discussion is missing.
- No survey of time-limited WoW players' stated frustrations was found.
- I could not read any thread, so I have no reliable verbatim quotes, poster names or dates.
- Nothing specific to WoW Forever's community surfaced on this question.

---

## 2. What do these players recommend for 15, 30, 60, 120 and 180 minute sessions, and what to avoid when short?

### Takeaway
I found no source that maps Classic activities onto the 15/30/60/120/180 ladder. What surfaced is piecemeal: use very short gaps on an inn-parked alt, prefer shorter dungeons, treat a dungeon as needing roughly an hour plus forming time, and give up on forming after about twenty minutes.

### Cited Findings
- [ANECDOTE] 10-20 minutes: log in to an alt parked at an inn instead of your main. This appears to come from a WoW Forever-specific guide whose title is "WoW Forever leveling routine for busy players — XP food, camp buffs, alts at the inn" (attribution inferred from the title; page not readable) — [forg.gg](https://forg.gg/en/forever/tips/workday-leveling-routine)
- [ANECDOTE] A forum poster describes running several alts in parallel to make use of rested XP — [AnandTech forums](https://forums.anandtech.com/threads/thinking-about-playing-wow-again.2090390/latest) (attribution uncertain)
- [ANECDOTE] For a new parent, "shorter dungeons would be best" — [Wow as a new parent (Blizzard forums)](https://us.forums.blizzard.com/en/wow/t/wow-as-a-new-parent/2029011)
- [ANECDOTE] Dungeon cost estimate of 40-60 minutes for a Classic 5-man, excluding forming — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/classic-wow-casual-friendly-for-a-busy-mama/184182) (attribution uncertain)
- [ANECDOTE, commercial source] Group-forming rule of thumb: guild first, then Trade chat in a capital, then an LFG addon; "if nothing bites in twenty minutes", switch dungeon or go back to leveling and re-advertise later. The site sells boosting, so weigh accordingly — [pewpewshop: How to find dungeon groups fast](https://pewpewshop.pro/wow-boost/blog~wow-classic-how-to-find-dungeon-groups-fast)
- [ANECDOTE] Avoid with 1-2 hours a night as a mostly solo player: PvP rank grinding — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/classic-wow-casual-friendly-for-a-busy-mama/184182)
- [ANECDOTE] On hardcore-style rulesets dungeons may not be worth the risk at all; otherwise find groups via guild or LFG/Trade chat — [Sportskeeda: Classic dungeons by level](https://www.sportskeeda.com/mmo/all-wow-classic-dungeons-level-explored)
- [ANECDOTE] A speed-leveling guide says professions slow a fast leveler down; this is speedrun advice and cuts the other way for a casual player who wants short self-contained tasks — [Joana's leveling tips](https://www.joanasworld.com/tips-tricks.php)

### Inferences
(These are my synthesis for the report writer, not sourced recommendations.)
- 15 min: nothing involving other players. Candidates are an inn-parked alt burning rested XP, bank/auction/mail housekeeping, profession crafting, a single nearby quest turn-in. This matches the one sourced tip (alt at the inn).
- 30 min: one quest hub or one tight loop of kill/collect quests, a gathering loop, fishing. Still solo.
- 60 min: solo questing remains the safe default. A dungeon only fits if forming is near-instant (guild, already-formed group), because the sourced estimate of 40-60 minutes plus up to 20 minutes of forming already equals or exceeds the budget.
- 120 min: first budget where a pick-up dungeon is safe, including forming, travel and wrap-up.
- 180 min: long dungeons, back-to-back runs, or raid-length content.
- The twenty-minute forming cut-off is a useful mechanic: the recommender can pair a group suggestion with a solo fallback and a "if no group by X, do this instead" timer.

### Gaps
- No community-sourced list per time bucket was found. The bucket mapping above is inference.
- No sourced "avoid when short" lists beyond PvP ranking and (by implication) pick-up dungeons.
- Could not read the forg.gg WoW Forever routine, which looks like the single most relevant page for the target game.

---

## 3. What makes an activity suitable for an interruptible player, and is there design literature on session length?

### Takeaway
I found no authoritative GDC talk or academic paper on designing MMO content for short or interruptible sessions; what surfaced is practitioner blogs and patents. Blizzard's own framing of Delves (short, solo-capable, "meaningful progression without significant time commitments") is the closest thing to a stated design principle.

### Cited Findings
- [DEV] Blizzard describes Delves as taking "10-15 minutes on average" and as ideal for players who want meaningful progression "without significant time commitments" — [Blizzard: Uncover the Secrets of Delves in The War Within](https://worldofwarcraft.blizzard.com/en-us/news/24104270)
- [ANECDOTE, practitioner] Designers choose round lengths, save points and natural stopping moments, and those choices shape when a player feels comfortable ending — [WhatPulse: gaming sessions](https://whatpulse.org/digital-habits/gaming-sessions)
- [ANECDOTE, practitioner] A game-analytics blog recommends predicting where players will stop before each playtest, with example targets of 10-15 minute sessions in early zones and 20-25 minutes in mid-game. A suggestion, not measured data — [VGM blog: Session Length as a Design Signal](https://www.vgm.co/blog/session-length-as-a-design-signal-what-your-playtime-data-is-really-saying)
- [ANECDOTE, low-quality sources] Two blogs argue that content with a fixed duration that cannot easily be paused is hard to fit into everyday life, and that a short session should let the player understand what they are doing, make meaningful progress and reach a natural stopping point. Both are hosted on casino/slot-branded sites; treat as weak — [riodecasino.com](http://riodecasino.com/small-sessions-big-adventures-why-short-gaming-experiences-matter/); [sirwinslot.com](https://sirwinslot.com/how-short-gaming-sessions-can-still-deliver-deep-and-memorable-experiences/)
- [ANECDOTE, weak] A casual-games blog cites an optimal session of roughly 18-19 minutes but admits the figure does not come from a single study. Do not rely on it — [1112game.com](https://www.1112game.com/18-minutes-hooked-game-design-secret-casual-gaming-addictive-sessions/)
- [DATA-adjacent] Patent filings describe predicting natural stopping points within a gameplay session, mainly for parental controls; evidence that the concept is being formalised, not design guidance — [US patent 12239913](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12239913); [US patent 11724199](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11724199)
- [ANECDOTE] A Game Developer article on "Addiction and the structural characteristics of massively multiplayer online games" exists and is likely relevant to how MMO structure extends sessions; I could not read it — [Game Developer](https://gamedeveloper.com/business/addiction-and-the-structural-characteristics-of-massively-multiplayer-online-games)

### Inferences
- The five properties in the brief can be scored per activity. Suggested attributes for the addon's data model: `pausable` (can I walk away for 5 minutes with no loss?), `abandonable` (can I stop for good with no penalty and keep what I earned?), `obligation` (are other players depending on me?), `setup` (travel plus forming minutes, with variance), `stopping points` (how often a clean exit occurs), `visible progress` (does it produce a bar, an item, a level, a tick on a list?).
- In Classic-style content these separate cleanly: solo questing, gathering, fishing, crafting and auction work are pausable, abandonable and obligation-free; dungeons are none of the three for the duration of the run; raids and scheduled PvP are worst.
- A simple "may be interrupted" toggle is probably worth more to a parent than fine time granularity: it filters on `obligation` and `pausable` rather than on duration.
- The Delve wording suggests the pitch that works: "meaningful progress in a known, small amount of time". The recommender should state the expected payoff alongside the time.

### Gaps
- No GDC Vault talk or peer-reviewed paper on session-based or bite-sized MMO design was found. This may be a search limitation; GDC Vault was not searched directly.
- No published taxonomy of activity interruptibility for MMOs was found; the attribute list above is my own.

---

## 4. Data on session lengths and on the share of players who are parents or work full time

### Takeaway
Measured WoW sessions average a little over two hours (2.1-2.3 hours in 2010-era studies) with a heavy-tailed distribution, and classic MMO surveys put about half of players in full-time work and about a fifth with children. All MMO-specific numbers are 15-20 years old; current general-population data (ESA 2026) shows the average US player is 37 and three-quarters of parents play weekly.

### Cited Findings
Session length (measured):
- [DATA] Raptr reported an average WoW session of 2.1 hours in the days after Cataclysm's launch (December 2010), and 6.23 hours average total playtime on launch day. A launch-period snapshot of one tracker's user base — [Game Developer](https://www.gamedeveloper.com/pc/report-average-i-wow-i-session-just-over-two-hours-following-i-cataclysm-i-launch)
- [DATA] A Lund University network-traffic study over four months found an average WoW session of 2.3 hours, a longest session of 16 hours, and active households playing almost one hour per day on average — [Kihl, Aurelius and Lagerstedt, Lund University](https://lup.lub.lu.se/search/files/5535189/2027067.pdf)
- [DATA] A trace study of 34,524 WoW players over two years modelled session length with a Pareto (heavy-tailed) distribution — [Chen et al., An Analysis of WoW Players' Game Hours](https://homepage.iis.sinica.edu.tw/~swc/pub/wow_player_game_hours.html)
- [DATA] Pittman and GauthierDickey measured WoW session lengths over four months on one server (Aerie Peak); the average was not visible in search results — [Pittman, NetGames 2007](https://www.cs.du.edu/~chrisg/publications/pittman-netgames07.pdf); [Pittman, MMM 2010](https://www.cs.du.edu/~chrisg/publications/pittman-mmm10.pdf)
- [ANECDOTE] Blizzard Watch ran a reader question in January 2021, "How long is a typical World of Warcraft play session for you?"; content not readable — [Blizzard Watch](https://blizzardwatch.com/2021/01/26/long-typical-world-warcraft-session)

MMO player demographics (Nick Yee, Daedalus Project; self-selected online surveys, 2003-2009; project now in hibernation):
- [DATA] MMORPG players average about 22 hours a week; a 2009 update gives mean 21.9, median 20; Yee notes hours per week had not changed much over time — [Daedalus Project](https://nickyee.com/daedalus/archives/000758.php); [gateway demographics](https://nickyee.com/daedalus/gateway_demographics.html)
- [DATA] Average age about 26; only about 25% are teenagers — [Daedalus gateway demographics](https://nickyee.com/daedalus/gateway_demographics.html)
- [DATA] About 50% work full time; an earlier breakdown adds 22% full-time students, 12% part-time work or study, 10% unemployed, 3% home-makers, 1% retired — [Daedalus gateway demographics](https://nickyee.com/daedalus/gateway_demographics.html); [Daedalus demographics archive](https://nickyee.com/daedalus/archives/cat_demographics.php)
- [DATA] About 36% married and 22% have children; a 2003 breakdown gives about 20% of male and 28% of female players with children; an EverQuest-only figure is 19.1% (N=2475) — [Daedalus gateway demographics](https://nickyee.com/daedalus/gateway_demographics.html); [EverQuest demographics](https://nickyee.com/eqt/demographics.html)
- [DATA] A WoW-specific Daedalus article exists ("The RL Demographics of World of Warcraft"); its figures did not surface — [Daedalus Project](https://nickyee.com/daedalus/archives/001364.php)

General gamer population (ESA, with YouGov):
- [DATA] ESA 2026 Essential Facts (released June 2026): average player age 37; players average 12 hours a week on games; 83% of US households used at least one gaming device; 75% of parents play weekly and 81% of those enjoy playing with their children — [ESA 2026 booklet](https://www.theesa.com/wp-content/uploads/2026/06/2026-Essential-Facts-Booklet-05-27-26.pdf); [ESA press release](https://www.theesa.com/two-thirds-of-americans-play-video-games-every-week-according-tonew-report-from-the-entertainment-software-association/); [GamesBeat](https://gamesbeat.com/average-age-of-gamers-hits-37-while-67-of-americans-play-esa-ceo-interview/)
- [DATA] ESA 2025: average player age 36, playing for 18 years on average; 70% of parents play video games versus 60% of all adults. The 2025 parent figure counts any play and the 2026 figure counts weekly play, so they are not comparable — [ESA 2025 booklet](https://www.theesa.com/wp-content/uploads/2025/06/2025-Essential-Facts-Booklet-05-30-25-RGB.pdf); [ESA](https://www.theesa.com/annual-esa-study-reveals-video-games-universal-appeal-across-generations/)

Motivation and age (Quantic Foundry; not a representative sample, 80% recruited via social sharing):
- [DATA] In a 140,000-profile study no gaming motivation increased with age; Excitement has the strongest negative age correlation (r = -.28) and Strategy is the most age-stable; the gender gap in Competition narrows with age. PC Gamer attributes the decline to life factors such as mortgages and children, which is an interpretation — [PC Gamer](https://www.pcgamer.com/study-analyses-gaming-tastes-as-we-age); [Quantic Foundry](https://quanticfoundry.com/?p=2400); [Quantic Foundry: The Evolution of Play](https://quanticfoundry.com/?p=57788)
- [DATA] A newer Quantic Foundry report covers 466,000+ gamers aged 13-64 collected January 2023 to April 2025 — [Quantic Foundry Gamer Motivation Insight Report](https://quanticfoundry.com/insight-report/)

### Inferences
- A mean session just over two hours with a heavy tail means the median is lower and many sessions are short; the addon's 15-minute-to-3-hour range brackets typical play well. The exact share of sub-hour sessions is not known from what I could read.
- Lund's "almost one hour per day per active household" against a 2.3-hour mean session implies people do not play every day: roughly three sessions a week. That fits the "few nights a week after bedtime" anecdotes.
- The Daedalus figures (average age 26 in the mid-2000s) plus ESA's rising average (37 in 2026) and the nostalgia appeal of a Classic-style game make it likely the WoW Forever audience skews older and more often employed and parenting than the mid-2000s MMO population. This is inference; no WoW Forever or Classic demographic data was found.
- Strategy being age-stable while Excitement falls supports a planning-style tool for older players.

### Gaps
- No Blizzard statement on session length or on the share of players who are parents or employed was found.
- No session-length data newer than about 2010 for WoW, and none for Classic (2019 onward) or WoW Forever.
- No Quantic Foundry data on session length or parenthood specifically.
- No parent-specific hours-per-week figure from ESA.
- Could not read the Chen et al. paper for the distribution's parameters or the share of short sessions.

---

## 5. Existing addons and tools that plan a session or suggest activities; does any take available time as input?

### Takeaway
Yes: search results indicate at least three small addons take a time budget as input (WhatNow, ReadyFocus, SessionScout), and a fourth, One Hour Forever, appears by name to target WoW Forever and suggests activities from the quest log. All four were seen only in search snippets, could not be opened, and one did not reappear in a follow-up search, so their details need verifying before the report relies on them. The established tools (SavedInstances, weekly checklists) track what is done but do not recommend or budget time.

### Cited Findings
Time-as-input or recommender addons (all unverified; CurseForge was unreachable):
- [DEV, unverified] **WhatNow** (author listed as Cilarc): listing says it helps decide what to do next "based on your available time, location, and goals". The player picks a session length (15 min, 30 min, 1 hour, 90 min or 2 hours) and it builds a route through relevant activities. Session types Mixed, Progression and Collection, plus gold-per-minute farming suggestions. Snippet showed 18 downloads, posted about 60 days before this research, description partly in French. A second search for it by name returned nothing, so treat existence and details as unconfirmed — [CurseForge: WhatNow](https://www.curseforge.com/wow/addons/whatnow)
- [DEV, unverified] **One Hour Forever**: reads the quest log and the player's habits to suggest what is worth doing now; states it "suggests; you decide". Search summary says it does not appear to take session length as input, though the name implies a one-hour frame. The name suggests it targets WoW Forever; not confirmed. A follow-up search by name did not find it — [CurseForge: One Hour Forever](https://www.curseforge.com/wow/addons/one-hour-forever)
- [DEV, unverified] **ReadyFocus**: shows "Top actions to do right now" and "Activities that fit your session"; example given is a 15-minute window with a Great Vault focus lighting up Weekly Activities or Prey; has an option to avoid group content. Appears to be for retail (Midnight) — [CurseForge: ReadyFocus](https://www.curseforge.com/wow/addons/readyfocus)
- [DEV, unverified] **SessionScout**: you pick a time budget and get up to three personal tasks that fit the next session. Task time estimates are entered manually; the addon states it does not discover activities, detect quest completion or calculate gear upgrades — [CurseForge: SessionScout](https://www.curseforge.com/wow/addons/sessionscout)
- [DEV, unverified] **Adventure Roulette**: picks a random activity; not time-based — [CurseForge: Adventure Roulette](https://www.curseforge.com/wow/addons/adventure-roulette)
- [DEV, unverified] **WoW Weekly Tracker**: includes a recommender for which character to play next based on weekly progress; not time-based — [CurseForge: Weekly Tracker](https://www.curseforge.com/wow/addons/wow-weekly-tracker)
- [DEV, unverified] **What Farm?** and **Road To Sixty** appeared in results by title only — [What Farm?](https://www.curseforge.com/wow/addons/what-farm); [Road To Sixty](https://www.curseforge.com/projects/1729494)

Trackers and checklists (do not recommend or budget time):
- [DEV] **SavedInstances** is primarily a lockout tracker; a Classic build exists — [CurseForge: SavedInstances](https://www.curseforge.com/wow/addons/saved_instances); [SavedInstances Classic](https://www.curseforge.com/wow/addons/savedinstances-classic)
- [DEV] **Routine** (formerly Midnight Routine): auto-tracking weekly to-do list (Great Vault, weekly tasks, knowledge points), alt tracking, weekly auto-reset — [CurseForge: Routine](https://www.curseforge.com/wow/addons/midnight-routine)
- [DEV] **Midnight Weekly Checklist**: per-character list that watches what you do, ticks boxes itself and clears at weekly reset — [CurseForge](https://www.curseforge.com/wow/addons/midnightweekly)
- [DEV] **Weekly To-Do Tracker**: modular monitor of Great Vault, weekly events, currencies, quests — [CurseForge](https://www.curseforge.com/wow/addons/weekly-to-do-tracker)
- [DEV] **Lazy Checklist** and **Frosted's Task List**: manual checklists with daily/weekly/semi-weekly resets — [Lazy Checklist](https://www.curseforge.com/wow/addons/lazy-checklist); [Frosted's Task List](https://www.curseforge.com/wow/addons/frosteds-task-list/files/7726852)
- [DEV] **Larias' Weekly Checklist**: raid-focused checklist kept in step with an external master document — [CurseForge](https://www.curseforge.com/wow/addons/larias-weekly-midnight-checklist)
- [DEV] **Daily To-Do Continued** (Dragonflight and Wrath Classic) and **MoP Weekly Planner** (MoP Classic phase 5) are the Classic-family checklist options that surfaced — [Daily To-Do Continued](https://www.curseforge.com/wow/addons/daily-to-do-continued/install); [MoP Weekly Planner](https://www.curseforge.com/wow/addons/mop-weekly-planner)
- [ANECDOTE] Demand is visible on the official forums: players ask for a per-character weekly to-do list and for an addon showing which weekly events each character has done — [Blizzard forums: Weekly to do list for each character?](https://us.forums.blizzard.com/en/wow/t/weekly-to-do-list-for-each-character/1605940); [Blizzard forums: weekly tasks addon](https://us.forums.blizzard.com/en/wow/t/weekly-tasks-addon/1503146)

WoW Forever addon ecosystem (titles and one-line descriptions only):
- [DEV] Quest helpers for WoW Forever exist: Forever Wayfinder (markers and context in the quest log, remembers travels), ForeverQuest (tracker, map markers, optional automation), Quester Forever (lightweight helper for client 1.60.1), Dungeon Quests Forever (step-by-step dungeon quest guide with arrows and pins), TaskMaster Forever, Forever Journey Log — [Forever Wayfinder](https://www.curseforge.com/wow/addons/forever-wayfinder); [ForeverQuest](https://www.curseforge.com/wow/addons/foreverquest); [Quester Forever](https://www.curseforge.com/wow/addons/quester-forever); [Dungeon Quests Forever](https://www.curseforge.com/wow/addons/dungeon-quests-forever); [TaskMaster Forever](https://www.curseforge.com/wow/addons/taskmaster-forever); [Forever Journey Log](https://www.curseforge.com/wow/addons/forever-journey-log)

### Inferences
- The idea is not novel, but the field is tiny and new (the one download count seen was 18). Nothing established does it, and nothing confirmed does it for Classic-style 1-60 content.
- The existing time-budget addons split along one axis that matters for design: SessionScout takes manual tasks and manual estimates (reliable but laborious), while WhatNow and ReadyFocus claim to derive activities automatically. An addon that derives candidates from live state (quest log, level, location, rested XP, lockouts, bags, professions) and attaches time estimates is the differentiated position.
- Useful patterns to borrow: ReadyFocus's "avoid group content" toggle; One Hour Forever's "suggests; you decide" stance; SessionScout's cap of three suggestions (answers decision paralysis); WhatNow's session types (progression versus collection versus mixed) as a goal selector alongside time; the checklists' auto-tick and auto-reset.
- TaskMaster Forever and One Hour Forever are the nearest competitors on the target client and should be inspected in-game before design is finalised.

### Gaps
- No user reviews or comments on any of these addons were readable, so "what reviews say is good or missing" is unanswered.
- WhatNow and One Hour Forever each appeared in one search and not in a follow-up; existence, supported client and features are unconfirmed.
- Nothing was retrieved on Questie, TomTom, RestedXP guides or AllTheThings. From general knowledge these are objective/route/collection tools that do not take time as input, but I have no source from this session for that and it should be checked.
- Wago and WoWInterface were not searched.

---

## 6. How have Blizzard and other developers designed for short sessions, and what translates?

### Takeaway
The clearest pattern is Blizzard's Delves: short, solo-capable, a stated typical duration, real progression, built because research showed a large under-served segment. FFXIV shows the value and the risk of displaying a wait estimate; Guild Wars 2's Wizard's Vault shows that open-ended objectives across modes help, while all-or-nothing daily sets are resented.

### Cited Findings
Blizzard (retail WoW):
- [DEV] Delves take "10-15 minutes on average" and are aimed at players wanting meaningful progression "without significant time commitments"; they are described as replayable, seasonal, role-agnostic and doable solo or in small groups — [Blizzard: Delves in The War Within](https://worldofwarcraft.blizzard.com/en-us/news/24104270); [Warcraft Tavern](https://warcrafttavern.com/wow/news/delves-in-the-war-within-seasonal-bite-sized-content-for-solo-or-small-groups)
- [DEV] Earlier Blizzard interviews gave 15-20 minutes for Delves, so the stated figure varies by source; Blizzard's executive producer said the idea came from research showing Blizzard was under-serving one of its largest player segments — [Windows Central interview](https://www.windowscentral.com/gaming/blizzard-interview-world-of-warcraft-war-within-delves-brawlers-guild) (attribution between this and other listed outlets uncertain)
- [DEV] Follower Dungeons let players run Normal dungeons with four NPC teammates — [GameSpot](https://gamespot.com/articles/wow-dragonflight-will-soon-let-players-run-dungeons-with-npc-companions/1100-6519243/)
- [DEV] Blizzard published a statement on solo play, "A Hero's Journey", on 6 September 2024; body not readable — [Wowhead](https://www.wowhead.com/news=346504/blizzard-on-playing-solo-in-world-of-warcraft-a-hero-s-journey)
- [ANECDOTE] Stated durations can be badly wrong in practice: a Windows Central writer reported an item-level-appropriate Delve taking over an hour as a Discipline Priest — [Windows Central](https://www.windowscentral.com/gaming/world-of-warcraft-war-within-delves-review-solo-play-fun)
- [ANECDOTE] PC Gamer argued Blizzard cannot balance Delves to satisfy everyone — [PC Gamer](https://www.pcgamer.com/games/world-of-warcraft/world-of-warcraft-the-war-within-still-hasnt-figured-out-delves-its-mini-dungeons-desperate-for-an-identity)

Final Fantasy XIV:
- [DEV/wiki] Duty Finder queue time depends on the duty's popularity, the roles required and current traffic on the data centre; DPS queues run longer than tank or healer queues; time of day matters. Roulettes are tiered and gated by unlocks — [FFXIV wiki: Duty Finder](https://ffxiv.consolegameswiki.com/wiki/Duty_Finder); [FFXIV wiki: Duty Roulette](https://consolegameswiki.com/wiki/Roulette)
- [ANECDOTE] A 2015 official-forum thread has players saying the displayed average wait times "have never even been close to accurate" — [Square Enix forums](https://forum.square-enix.com/ffxiv/showthread.php?p=3423688)

Guild Wars 2:
- [DEV] ArenaNet's product manager and lead designer wrote that the Wizard's Vault was meant to be as player-friendly as possible, with open-ended objectives so players engage with more of the game, and that a dedicated player can buy out the whole store in a season by design — [Game Developer deep dive](https://gamedeveloper.com/production/deep-dive-reimagining-the-battle-pass-to-maximize-enjoyment-in-guild-wars-2)
- [ANECDOTE] Reception is mixed: some casual players say they could get everything they wanted without daily logins; others object that there are only four dailies and all four must be done or the daily is lost, and that fixed sets hurt players without every expansion — [GW2 forums: new daily system](https://en-forum.guildwars2.com/topic/136163-how-the-new-daily-system-in-wizards-vault-reduced-my-enjoyment-of-gw2-merged); [GW2 forums: new dailies/weeklies](https://en-forum.guildwars2.com/topic/135487-new-dailiesweeklies-merged/page/28)

### Inferences
What translates to a Classic-style recommender:
- **State a duration on every suggestion** (the Delve promise), but show a range and learn from the player's own history, because the Delve and FFXIV examples show a single optimistic number destroys trust.
- **Separate wait from run.** FFXIV's wait depends on role and time of day; in Classic-style group forming the same holds. Show "forming: unknown, typically X; run: Y" and count both against the budget. A tank or healer can be shown a shorter expected wait.
- **Offer choice, not a set.** The GW2 complaint is about all-or-nothing bundles. Offer two or three alternatives that each fit the budget; never imply the session failed if one is skipped.
- **Solo-capable by default.** Delves and Follower Dungeons exist because grouping is the barrier. Classic-style content has no such mode, so the recommender's equivalent is defaulting to solo suggestions and making group content opt-in.
- **Mixed-mode objectives.** GW2's open-ended objectives map to offering a progression option, a gold/profession option and a collection/housekeeping option at each budget.

### Gaps
- Nothing was retrieved on world quests, WoW Remix or emissary design, though the brief named them.
- No official Square Enix description of how the wait estimate is computed.
- No Blizzard source read in full; the Delve figures rest on search summaries. One summary also attached the Delve description to Follower Dungeons, so the "10-15 minutes" figure should be cited for Delves only.
- Whether WoW Forever itself has any short-session features (the guide titles mention XP food, camp buffs and a sleeping bag) is unconfirmed; another researcher should verify.

---

## 7. Practical heuristics players use to budget a session

### Takeaway
The best-evidenced heuristic is rested XP management: log out in an inn or city, keep alts parked at inns for short gaps, and save quest turn-ins for when rest runs out. WoW Forever appears to add its own layer (XP food, camp buffs, sleeping bags) that I could not read. Other heuristics in the brief (travel buffer, parking at the next objective, pre-made consumables) had no retrievable source.

### Cited Findings
- [ANECDOTE/guide] Logging out in an inn or capital city is the main way to build rested XP; a Classic guide gives roughly 5% of a level per 8 hours in an inn, the bonus doubling XP from kills, capped at 1.5 levels, after which further offline time is wasted. Commercial boosting site and a general tips site; exact figures should be checked against the target client — [pewpewshop: What is rested XP in WoW Classic](https://pewpewshop.pro/wow-boost/blog~what-is-rested-xp-in-wow-classic-full-explanation); [Practical Tips: Rested XP in WoW](https://www.practical-tips.com/games/rested-xp-in-wow-all-info-for-players/)
- [ANECDOTE/guide] Quest turn-ins do not consume the rested pool, so save turn-ins until the bonus has run out — same sources, attribution between them uncertain: [pewpewshop](https://pewpewshop.pro/wow-boost/blog~what-is-rested-xp-in-wow-classic-full-explanation); [Practical Tips](https://www.practical-tips.com/games/rested-xp-in-wow-all-info-for-players/)
- [ANECDOTE/guide] With 10-20 free minutes, play an inn-parked alt rather than the main — [forg.gg WoW Forever busy-player routine](https://forg.gg/en/forever/tips/workday-leveling-routine) (attribution inferred)
- [ANECDOTE/guide] WoW Forever-specific rested XP guidance exists, with a title referring to "Stacking Buffs, Caps, and Sleeping Bag Meta"; the forg.gg title refers to "XP food, camp buffs, alts at the inn". Contents not readable; the search tool warned that WoW Forever numbers may differ from Classic — [PixelNitro](https://pixelnitro.com/wow-forever-rested-xp-guide-stacking-buffs-caps-and-sleeping-bag-meta/); [forg.gg](https://forg.gg/en/forever/tips/workday-leveling-routine)
- [ANECDOTE] Running several alts in parallel to exploit rested XP — [AnandTech forums](https://forums.anandtech.com/threads/thinking-about-playing-wow-again.2090390/latest) (attribution uncertain)
- [ANECDOTE, commercial] Twenty-minute cut-off on group forming before switching plan — [pewpewshop](https://pewpewshop.pro/wow-boost/blog~wow-classic-how-to-find-dungeon-groups-fast)
- [ANECDOTE] Fixed personal budget: about an hour on weekdays, more at weekends — [Warcraft Tavern](https://www.warcrafttavern.com/community/wow-classic-general/scared-that-i-will-play-too-much-and-my-family-will-suffer-from-this-kind-of-addiction-best-to-not-play-classic-and-pla/) (attribution uncertain)

### Inferences
- Rested XP is state the addon can read, and it changes the answer: a character with a full rest pool should be steered to killing (grind, kill quests), one with none to turn-ins and travel-heavy errands. "Which character should I play?" is itself a recommendation the addon can make from rest state, which CLAUDE.md says Stash already exports per character.
- Reserve the last few minutes of any budget for "end well": get to an inn or city and log out there. The recommender can show this as an explicit final step, sized by distance, so the plan ends on a clean stopping point and the next session starts rested.
- A "next time" note (where the character is parked and what it was about to do) reduces the start-up cost of the next short session and addresses decision paralysis at login.
- If WoW Forever has camp buffs or sleeping bags that grant rest outside inns, the wrap-up step may be cheaper than in Classic; this needs confirming from the unread guides.

### Gaps
- No sourced evidence for: travel/wrap-up buffer sizes, parking a character at the next objective, preparing consumables in advance, or hearthstone management. These are common sense in the community but uncited here.
- WoW Forever's rested XP rates, cap, XP food, camp buff and sleeping bag mechanics were not readable; do not assume Classic values apply.
- No Wowhead or Icy Veins casual/returning-player article was retrieved.
