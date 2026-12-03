# Raid-specific and encounter-specific consumables, world buffs and resistance requirements (level 60 Classic raids, as applicable to WoW Forever, December 2026)

Research conditions that affect how far these notes can be trusted:

- This session's network only allowed GitHub and Wowhead's tooltip endpoint (`nether.wowhead.com`). Icy Veins, warcraft.wiki.gg, Wowhead guide pages, Blizzard forums, Bitt's Guides, Mobalytics and every other guide site were blocked. **Guide claims below come from web-search result summaries of those pages, not from reading the pages themselves.** They are marked "(search summary)".
- **Every item ID and spell ID in the ID tables was checked directly** against Wowhead's Classic Era tooltip data (`https://nether.wowhead.com/classic/tooltip/item/<id>` and `.../spell/<id>`): the name came back as shown, and for items the "use spell" is the spell linked in the item's own tooltip. That is the Classic Era dataset, not a WoW Forever dataset; whether WoW Forever keeps the same IDs was not checked.
- Anything I know from general Classic knowledge but could not source is listed under Gaps, not under Cited Findings.

## 0. WoW Forever differences (read this first)

### Takeaway
Two things undercut the brief's premise: (1) search summaries of several news sites say WoW Forever's raids on 9 December 2026 are Barrow Deeps (10), Hyjal Summit (20) and Onyxia's Lair (40), and that Molten Core, BWL, ZG, AQ20, AQ40 and Naxxramas are not on Blizzard's roadmap; (2) world buffs have no effect inside WoW Forever raids. Of the seven raids asked about, only Onyxia's Lair is reported as actually in the game this month.

### Cited Findings
- Barrow Deeps (10 players), Hyjal Summit (20) and Onyxia's Lair (40) unlock for level 60 players on 9 December 2026; the opening hour was not announced as of 30 Nov 2026 (search summary) — [endgametools](https://endgametools.com/en/wow-forever/news/wow-forever-new-dungeons-raids); [Vi.ki](https://wowforever.vi.ki/raid-release-time)
- Molten Core, Blackwing Lair, Zul'Gurub, both Ahn'Qiraj raids and Naxxramas are not on Blizzard's roadmap; developers said they want to bring classic raids back "in a meaningful way" with no date; a summer 2027 "revamped iconic raid" is unnamed (search summary) — [mrgl.cc](https://mrgl.cc/checklists/molten-core-blackwing-lair-naxxramas); [theforeverguides](https://theforeverguides.com/raids/schedule/); [gamingcy](https://gamingcy.com/blog/wow-forever-roadmap)
- One interview summary says the new raids are aimed at the difficulty of "a typical Naxxramas boss" (search summary) — [endgametools](https://endgametools.com/en/wow-forever/news/wow-forever-developers-raids-black-market)
- A site lists a "WoW Forever Naxxramas raid guide" page, which conflicts with "not on roadmap"; it may be database content rather than a live raid (search result title only, not read) — [foreverdb](https://foreverdb.net/dungeon/533)
- World buffs still exist but do not work in WoW Forever raids (search summary) — [Icy Veins](https://www.icy-veins.com/wow-forever/news/world-buffs-just-got-benched-from-raids-in-wow-forever-ending-a-classic-headache/); [Mobalytics](https://mobalytics.gg/wow-forever/news/wow-forever-news-world-buffs-removed-from-raids-major-class-changes)
- A hotfix applied a flag to 16 buffs that disables them in raids, matching tooltips that already said "no effect in a raid instance". Named buffs: Songflower Serenade, every Sayge's Dark Fortune, Slip'kik's Savvy, Fengus' Ferocity, Mol'dar's Moxie, Rallying Cry of the Dragonslayer, Spirit of Zandalar, Warchief's Blessing and **Might of Stormwind** (a buff not in Classic Era). The full list of 16 was not given (search summary) — [wow-boost](https://wow-boost.com/guides/wow-forever-world-buffs); [accountshark](https://accountshark.net/blog/wow-forever-hotfixes-november-23-world-buffs-loading-screens-fengus-ferocity-darkmoon-faire-nerf-raids-mortal-strike-feralheart)
- 23 November 2026 hotfixes: world buffs no longer fall off on area changes (hearthstone, portal, boat, dungeon entrance) but "still fall off when entering raid instances"; Fengus' Ferocity and Darkmoon Faire buffs were giving double the intended power and were halved. Note the wording "Fengus' Ferocity no longer supplies double its intended **Spell Power**", which suggests Fengus' is not the Classic +200 attack power buff in WoW Forever (search summary) — [Wowhead news](https://www.wowhead.com/forever/news/class-and-profession-bug-fixes-wow-forever-hotfixes-for-november-23-2026-383972); [maxroll](https://maxroll.gg/wow-forever/news/wow-forever-november-23-hotfix-fixes-class-and-world-buff-issues)
- Date conflict: Mobalytics dates the raid restriction to 10 November hotfixes; other sites tie it to 23 November (search summary) — [Mobalytics](https://mobalytics.gg/wow-forever/news/wow-forever-news-world-buffs-removed-from-raids-major-class-changes); contradicted by [wow-boost](https://wow-boost.com/guides/wow-forever-world-buffs)
- Battlegrounds conflict: Icy Veins says buffs don't work in raids "and Battlegrounds"; another site says the tooltips only mention raids (search summary) — [Icy Veins](https://www.icy-veins.com/wow-forever/news/world-buffs-just-got-benched-from-raids-in-wow-forever-ending-a-classic-headache/); contradicted by [pewpewshop](https://pewpewshop.pro/wow-boost/blog~wow-forever-world-buffs-where-they-work-and-the-loading-screen-bug)
- The Chronoboon Displacer exists in WoW Forever; the wiki is quoted as calling it useful "in the open world and dungeons, as world buffs are removed inside raids". Another summary instead says buffs "lose their effect in dungeons and raids" (search summary, conflicting on dungeons) — [warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/World_buff); [gamertagmythras](https://gamertagmythras.com/blog/world-of-warcraft/wow-forever-world-buffs-guide)
- Party-only class buffs are reported as raid-wide in the final beta patch (single source, search summary) — [timesaver.gg](https://timesaver.gg/blog/wow-forever-final-beta-raid-wide-buffs-class-value)
- Method's WoW Forever paladin guide (patch 1.60.1, updated 9 Nov 2026) says new elixirs have been datamined that could add to what can be stacked (search summary) — [Method](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)
- WoW Forever Onyxia prep: Drakefire Amulet is the only attunement (guides disagree whether it only needs to be in bags); Blizzard says to build fire resistance but gives no number; Greater Fire Protection Potion is the main Onyxia consumable; one third-party guide suggests 150+ fire resistance for tanks and says Onyxia Scale Cloak gives +16 fire resistance (single source, unverified); guides point to a nature-resistance flask for Hyjal Summit and Barrow Deeps (search summary) — [wowforeverraid](https://wowforeverraid.com/raid-preparation); [wowforevertome](https://wowforevertome.com/guides/onyxia-scale-cloak-fire-resistance-1601); [wowhandbook](https://wowhandbook.com/news/wow-forever-phase-1-raid-consumables/)
- A RankedBoost WoW Forever page lists a 2-minute potion cooldown shared by every potion (search summary; the page's table was reported as garbled) — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)

### Inferences
- An addon feature "what to bring tonight" for WoW Forever in December 2026 needs entries for Onyxia's Lair, Barrow Deeps and Hyjal Summit first. The MC/BWL/ZG/AQ/Naxx data below is Classic Era reference that may never apply unchanged ("not returning as a copy").
- A world-buff checklist is not useful for raid night in WoW Forever; if shown at all it belongs to open-world/dungeon play. Might of Stormwind and a changed Fengus' Ferocity mean the Classic buff list and spell IDs should be re-checked in game (`C_Spell`/aura scan) before being hard-coded.
- "Nature flask for Hyjal Summit and Barrow Deeps" hints at nature damage there, so Greater Nature Protection Potion (13458) is a plausible bring; no source said so directly.

### Gaps
- No official Blizzard post was readable (forums and news.blizzard.com blocked). All WoW Forever claims are second-hand.
- The full list of 16 raid-disabled buffs; whether Zanza, Blasted Lands buffs, Jujus or Traces of Silithyst are affected; whether the buff is removed on zone-in or only suppressed (sources say both "fall off" and "no effect").
- Boss mechanics and damage schools for Barrow Deeps and Hyjal Summit; any change to Onyxia's mechanics.
- WoW Forever's buff and debuff caps: nothing found.

## 1. Per raid and per boss: situational consumables (Classic Era reference)

### Takeaway
Sourced guidance supports a school-per-raid picture (fire for MC/BWL/Onyxia, nature for ZG/AQ20/AQ40, shadow and frost for Naxxramas and C'Thun), with firm per-boss numbers only for Naxxramas and parts of AQ40. Much of the per-boss detail raiders treat as standard could not be sourced in this session and sits under Gaps.

### Cited Findings

Molten Core
- Greater Fire Protection Potion is described as a must-have in Molten Core, Blackwing Lair and some Zul'Gurub bosses; recommended "especially for Geddon and Ragnaros" (search summary) — [Almar's Guides](https://almarsguides.com/wow/gettingstarted/classes/classic/warrior/consumables/tank/); [boosting-ground MC guide](https://boosting-ground.com/wow-classic/guides/raid-guides/molten-core-guide)
- Aqual Quintessence (17333) and Eternal Quintessence (22754) both "Dowse a rune of the Firelords" (spell 21358); Eternal has a 1-hour cooldown — [Wowhead tooltip 17333](https://nether.wowhead.com/classic/tooltip/item/17333); [22754](https://nether.wowhead.com/classic/tooltip/item/22754)

Onyxia's Lair
- Greater Fire Protection Potion is the main Onyxia consumable (WoW Forever guides, search summary) — [wowhandbook](https://wowhandbook.com/news/wow-forever-phase-1-raid-consumables/)
- Onyxia Scale Cloak (15138): "Protects the wearer from being fully engulfed by Shadow Flame" (spell 22683). This is the Nefarian/BWL gear note, not an Onyxia requirement — [Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/15138)

Blackwing Lair
- Vaelastrasz: nearly all damage is fire; Wowhead's guide suggests Magic Resistance Potion for quick fire resistance with Greater Fire Protection Potion as backup (search summary) — [Wowhead Vaelastrasz guide](https://www.wowhead.com/classic/guide/vaelastrasz-the-corrupt-blackwing-lair-strategy)
- Vaelastrasz fire resistance targets from a 2006 guide: rogues 150+, warriors 200+, everyone else 100+; fire protection potions cover shortfalls (search summary; original-vanilla era numbers) — [Ten Ton Hammer](https://www.tentonhammer.com/guides/blackwing-lair-guide-7-25-06)
- Firemaw: tanks wear Onyxia Scale Cloak and fire resistance gear (search summary) — [Sage Guide](https://www.sageguide.net/blackwing_lair)
- Nefarian: Greater Shadow Protection Potion for the drakonid phase; Greater Fire Protection plus Greater Shadow Protection later (search summary) — [Sage Guide](https://www.sageguide.net/blackwing_lair)
- Razorgore/trash: Free Action Potion on packs that stun, Fire Protection Potion on goblin technician packs (speedrun guide, search summary) — [Wowhead BWL speedrunning](https://www.wowhead.com/classic/guide/blackwing-lair-speedrunning-wow-classic)
- A guild BWL guide lists Free Action Potions for melee and tanks and Limited Invulnerability Potions for DPS as additional recommended consumables (search summary) — [HackMD Haven BWL](https://hackmd.io/@Haven/BlackwingLair)
- Hourglass Sand (19183): "Cures the user of Brood Affliction: Bronze" (spell 23645), the Chromaggus item — [Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/19183)

Zul'Gurub and Ruins of Ahn'Qiraj
- Greater Nature Protection Potion is "very useful for some fights in AQ40 and AQ20"; another source says useful in Zul'Gurub, Ahn'Qiraj and Naxxramas; AQ20 bosses mostly use nature attacks, e.g. Ayamiss the Hunter (search summary) — [Almar's Guides](https://almarsguides.com/WoW/GettingStarted/Classes/Classic/Warrior/Consumables/Tank/)
- Greater Fire Protection Potion for "some bosses in Zul'Gurub" (search summary; bosses not named) — [Almar's Guides](https://almarsguides.com/wow/gettingstarted/classes/classic/warrior/consumables/tank/)

Temple of Ahn'Qiraj
- Guild sheet: 2x Greater Nature Protection Potion per attempt for Bug Trio, Viscidus and Huhuran (search summary) — [Omega guild forum](https://omegavanilla.shivtr.com/forum_threads/1214849)
- Skeram: 2x Greater Arcane Protection Potion per attempt for melee, nature for everyone else (search summary, single guild source) — [Omega guild forum](https://omegavanilla.shivtr.com/forum_threads/1214849)
- "Greater Fire or Nature Protection especially for Huhuran" (search summary) — [mmogah AQ40 guide](https://www.mmogah.com/news/wow-classic-20th-anniversary/aq40-phase-5-mega-guide-best-dps-specs-bis-loot-and-boss-tips-in-wow-anniversary)
- C'Thun: Greater Shadow Protection Potion (search summary) — [Bitt's Guides rogue AQ40](https://bittsguides.com/rogue-notes-aq40/)
- Twin Emperors: sources conflict. One list names fire protection (exploding bug damage) and "Greater shadow protection potion (very useful on twins, if you should overaggro)"; another suggests 5 Greater Frost Protection Potions for tanking the twins (search summary) — [UD vanilla mage consumables](https://udvanilla.blogspot.com/2019/07/mage-consumables.html); [notarget guild AQ40](https://notarget.shivtr.com/forum_threads/3211915)

Naxxramas (quantities are per raid night from one guide)
- Greater Frost Protection Potion x10: Sapphiron, Kel'Thuzad (search summary) — [Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/)
- Greater Shadow Protection Potion x5: Loatheb; also used on cooldown during shadow damage at Four Horsemen (search summary) — [Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/)
- Greater Fire Protection Potion x10: Faerlina, Four Horsemen (search summary) — [Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/); a second checklist says fire protection is only occasionally needed, mainly for Faerlina — [Dot Esports](https://dotesports.com/streaming/news/world-of-warcraft-classic-naxxramas-raid-consume-checklist)
- Heavy Runecloth Bandage x20: Loatheb, Kel'Thuzad; Loatheb locks healers out of all but one or two casts (search summary) — [Bitt's Guides](https://bittsguides.com/consumables-for-naxxramas/); [Warcraft Tavern Naxx guide](https://www.warcrafttavern.com/wow-classic/guides/naxxramas/)
- Sapphiron: abundant frost resistance and protection is described as the only way to kill the boss; Frozen Runes help (search summary) — [Warcraft Tavern](https://www.warcrafttavern.com/wow-classic/guides/naxxramas/); [Overgear](https://overgear.com/guides/wow-classic/anniversary-naxxramas/)
- Frozen Rune (22682) is itself a usable: "Absorbs 1500 to 2500 fire damage. Lasts 1 hour. (3 Min Cooldown)", spell 29432 — [Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/22682)
- Undead-only weapon consumables: Consecrated Sharpening Stone (23122) +100 attack power vs undead for 1 hour; Blessed Wizard Oil (23123) up to +60 spell damage vs undead for 1 hour — [Wowhead tooltip 23122](https://nether.wowhead.com/classic/tooltip/item/23122); [23123](https://nether.wowhead.com/classic/tooltip/item/23123)
- Stratholme Holy Water (13180): 438 to 562 damage to undead in 10 yards, 1-minute cooldown — [Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/13180)

General utility
- Method's WoW Forever paladin guide favours Free Action Potion for boss or trash encounters (search summary) — [Method](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)
- Elixir of Poison Resistance (3386) is a cure, not a resistance buff: "Imbiber is cured of up to four poisons up to level 60"; Powerful Anti-Venom (19440) cures poisons up to level 60 with a 1-minute cooldown — [Wowhead tooltip 3386](https://nether.wowhead.com/classic/tooltip/item/3386); [19440](https://nether.wowhead.com/classic/tooltip/item/19440)
- Elixir of Demonslaying (9224): +265 attack power against demons for 5 minutes — [Wowhead tooltip](https://nether.wowhead.com/classic/tooltip/item/9224)

### Inferences
- A per-raid "school" default is defensible from the sources: MC fire, Onyxia fire, BWL fire plus shadow at Nefarian, ZG nature (some fire), AQ20 nature, AQ40 nature (plus arcane at Skeram, shadow at C'Thun), Naxx frost/shadow/fire.
- Because protection potions last 1 hour and share the 2-minute potion cooldown, guides that say "2 per attempt" mean one pre-pot and one in-fight.

### Gaps
The following are widely repeated Classic conventions that I could **not** source in this session (blocked sites) and am listing only as leads to verify, not as findings:
- MC: Restorative Potion for Lucifron's curse and Gehennas/Shazzrah; Greater Fire Protection on Baron Geddon, Ragnaros and Garr/Magmadar trash; quantities.
- Onyxia: fire protection in phase 2/3 and Juju Ember use; any fire resistance number.
- BWL: Juju Ember and fire potions on Firemaw/Ebonroc/Flamegor; Chromaggus breath-dependent protection potion (fire, frost, arcane, nature or shadow depending on weekly breaths) and Restorative/Hourglass Sand use; Elixir of Poison Resistance or Greater Nature for nothing in particular; sapper charges on suppression room and Razorgore.
- ZG: Greater Nature at Venoxis/Hakkar poison, Greater Fire at Jeklik, Greater Shadow or arcane on specific bosses; Restorative for Hakkar trash.
- AQ20: Moam, Ossirian (weakness crystals), Ayamiss details.
- AQ40: Viscidus frost-damage items (Frost Oil 3829, frost wands, Elixir of Frost Power 17708) to freeze the boss; Greater Nature on Princess Yauj/Vem/Kri poison, Huhuran enrage, Fankriss; Greater Shadow on Twin Emperors; Elixir of Poison Resistance; sappers on Twin Emperors bugs and C'Thun tentacles.
- Naxx: Free Action Potion on Grobbulus/Gluth/Heigan (not found); Greater Nature at Grobbulus/Heigan; Greater Arcane at Gothik/Noth; Greater Holy Protection Potion (13460) at Four Horsemen (Zeliek) was asked about and **no source confirmed it**; Limited Invulnerability Potion for threat drops; Major Troll's Blood, Swiftness Potion, Living Action Potion, Purification Potion, Oil of Immolation and Goblin Sapper Charge had no raid-specific sourced use.
- World bosses (Azuregos, Kazzak, Emerald Dragons): nothing found.
- No Classic Wowhead "consumables by raid" page was located; the search found only class consumable guides.

## 2. World buffs: list, IDs, roles, Chronoboon

### Takeaway
All classic world-buff spell IDs below were confirmed by name on Wowhead Classic. In WoW Forever they are reported as having no effect in raids (section 0), and at least Fengus' Ferocity appears to differ from Classic.

### Cited Findings
Spell IDs confirmed by name via `https://nether.wowhead.com/classic/tooltip/spell/<id>`; effect text is from the same tooltip where it was returned.

| Buff | Spell ID | Effect (Classic tooltip) |
|---|---|---|
| Rallying Cry of the Dragonslayer | 22888 | +5% melee/ranged crit (tooltip truncated before spell crit), +140 attack power, 120 min |
| Warchief's Blessing | 16609 | +300 health, 15% melee haste, 10 mana per 5 sec |
| Spirit of Zandalar | 24425 | +10% movement speed, +15% all stats, 2 hours |
| Songflower Serenade | 15366 | +5% melee/ranged/spell crit, +15 all attributes, 1 hour |
| Mol'dar's Moxie | 22818 | Stamina +15% |
| Fengus' Ferocity | 22817 | Attack power +200 |
| Slip'kik's Savvy | 22820 | Spell crit +3% |
| Sayge's Dark Fortune of Damage | 23768 | name confirmed; effect text not returned |
| Sayge's Dark Fortune of Agility | 23736 | name confirmed |
| Sayge's Dark Fortune of Intelligence | 23766 | name confirmed |
| Sayge's Dark Fortune of Spirit | 23738 | name confirmed |
| Sayge's Dark Fortune of Stamina | 23737 | name confirmed |
| Sayge's Dark Fortune of Strength | 23735 | name confirmed |
| Sayge's Dark Fortune of Armor | 23767 | name confirmed |
| Sayge's Dark Fortune of Resistance | 23769 | name confirmed |
| Traces of Silithyst | 29534 | name confirmed; effect text not returned |

- Source for the table — [Wowhead Classic tooltip, e.g. 22888](https://nether.wowhead.com/classic/tooltip/spell/22888); [16609](https://nether.wowhead.com/classic/tooltip/spell/16609); [24425](https://nether.wowhead.com/classic/tooltip/spell/24425); [15366](https://nether.wowhead.com/classic/tooltip/spell/15366); [22818](https://nether.wowhead.com/classic/tooltip/spell/22818); [22817](https://nether.wowhead.com/classic/tooltip/spell/22817); [22820](https://nether.wowhead.com/classic/tooltip/spell/22820); [23768](https://nether.wowhead.com/classic/tooltip/spell/23768); [29534](https://nether.wowhead.com/classic/tooltip/spell/29534)
- Second copies of three buffs exist with identical text: Rallying Cry of the Dragonslayer 355363, Spirit of Zandalar 355365, Warchief's Blessing 355366. An aura check should accept both IDs — [355363](https://nether.wowhead.com/classic/tooltip/spell/355363); [355365](https://nether.wowhead.com/classic/tooltip/spell/355365); [355366](https://nether.wowhead.com/classic/tooltip/spell/355366)
- Chronoboon Displacer: item 184937, use spell 349858 "Charging" ("suspending beneficial world effects from dragonslaying, Dire Maul, Zul'Gurub, and Felwood"). Supercharged Chronoboon Displacer: item 184938, use spell 349863 "Restoring" (6 sec cast, "Restores your suspended world effects"). The stored-buffs aura is spell 349981 "Supercharged Chronoboon Displacer" — [item 184937](https://nether.wowhead.com/classic/tooltip/item/184937); [item 184938](https://nether.wowhead.com/classic/tooltip/item/184938); [spell 349981](https://nether.wowhead.com/classic/tooltip/spell/349981)
- The Chronoboon tooltip names dragonslaying, Dire Maul, Zul'Gurub and Felwood only; Darkmoon Faire and Warchief's Blessing are not named in the text returned — [spell 349858](https://nether.wowhead.com/classic/tooltip/spell/349858)
- WoW Forever adds "Might of Stormwind" to the set of raid-disabled world buffs (search summary; no spell ID found) — [wow-boost](https://wow-boost.com/guides/wow-forever-world-buffs)

### Inferences
- Role mapping follows from the tooltips: Fengus' (attack power), Warchief's (melee haste) and Rallying Cry favour melee and hunters; Slip'kik's and Rallying Cry's spell crit favour casters; Mol'dar's and Zandalar favour tanks; Songflower and Zandalar are universal. No role table was sourced directly.
- The 355363/355365/355366 copies are most likely the versions re-applied by the Chronoboon; that purpose was not confirmed by a source.

### Gaps
- Which roles want which buff, per a guide: not sourced (guide sites blocked).
- Sayge fortune effect values (+10% damage etc.) and Traces of Silithyst's effect: tooltip text was not returned.
- Might of Stormwind's spell ID and effect; WoW Forever's Fengus' Ferocity effect; whether WoW Forever uses the same spell IDs.

## 3. Zone-restricted consumables: Blasted Lands, Jujus, Firewater, Zanza

### Takeaway
All item and buff IDs were confirmed. The only exclusivity rule confirmed from primary data is Zanza's ("one Zanza potion at a time"); the other stacking rules are single-source or unsourced.

### Cited Findings
Confirmed via `https://nether.wowhead.com/classic/tooltip/item/<id>`; the buff spell is the one linked in the item tooltip and was also confirmed by name.

| Item | Item ID | Buff spell (ID) | Effect |
|---|---|---|---|
| Ground Scorpok Assay | 8412 | Strike of the Scorpok (10669) | +25 Agility, 60 min, 1 hour cooldown |
| R.O.I.D.S. | 8410 | Rage of Ages (10667) | +25 Strength, 60 min |
| Lung Juice Cocktail | 8411 | Spirit of Boar (10668) | +25 Stamina, 60 min |
| Cerebral Cortex Compound | 8423 | Infallible Mind (10692) | +25 Intellect, 60 min |
| Gizzard Gum | 8424 | Spiritual Domination (10693) | +25 Spirit, 60 min |
| Juju Power | 12451 | Juju Power (16323) | +30 Strength, 30 min, 1 min cooldown |
| Juju Might | 12460 | Juju Might (16329) | +40 attack power, 10 min |
| Juju Ember | 12455 | Juju Ember (16326) | +15 fire resistance, 10 min |
| Juju Chill | 12457 | Juju Chill (16325) | +15 frost resistance, 10 min |
| Juju Guile | 12458 | Juju Guile (16327) | +30 Intellect, 30 min |
| Juju Flurry | 12450 | Juju Flurry (16322) | +3% attack speed, 20 sec |
| Juju Escape | 12459 | Juju Escape (16321) | +5% dodge, 10 sec |
| Winterfall Firewater | 12820 | Winterfall Firewater (17038) | +35 melee attack power and size, 20 min |
| Spirit of Zanza | 20079 | Spirit of Zanza (24382) | +50 Spirit, +50 Stamina, 2 hours |
| Swiftness of Zanza | 20081 | Swiftness of Zanza (24383) | +20% run speed, 2 hours |
| Sheen of Zanza | 20080 | Sheen of Zanza (24417) | spell reflect chance (tooltip truncated), 2 hours |

- Source for the table — [8412](https://nether.wowhead.com/classic/tooltip/item/8412); [8410](https://nether.wowhead.com/classic/tooltip/item/8410); [8411](https://nether.wowhead.com/classic/tooltip/item/8411); [8423](https://nether.wowhead.com/classic/tooltip/item/8423); [8424](https://nether.wowhead.com/classic/tooltip/item/8424); [12451](https://nether.wowhead.com/classic/tooltip/item/12451); [12460](https://nether.wowhead.com/classic/tooltip/item/12460); [12455](https://nether.wowhead.com/classic/tooltip/item/12455); [12457](https://nether.wowhead.com/classic/tooltip/item/12457); [12820](https://nether.wowhead.com/classic/tooltip/item/12820); [20079](https://nether.wowhead.com/classic/tooltip/item/20079); [20081](https://nether.wowhead.com/classic/tooltip/item/20081); [20080](https://nether.wowhead.com/classic/tooltip/item/20080)
- Zanza exclusivity: "You can only have the effect of one Zanza potion at a time" — [spell 24382](https://nether.wowhead.com/classic/tooltip/spell/24382)
- Juju spells list "Tools: Cache of Mau'ari", i.e. the trinket must be held to use them — [spell 16326](https://nether.wowhead.com/classic/tooltip/spell/16326)
- Winterfall Firewater does not stack with Juju Might (search summary) — [Icy Veins warrior DPS consumables](https://www.icy-veins.com/wow-classic/warrior-dps-pve-enchants-consumables)

### Inferences
- Zanza potions carry no "flask" wording, while flasks say "one flask at a time", so the tooltips do not make Zanza exclusive with flasks. Not confirmed by a guide in this session.

### Gaps
- Not sourced: that the five Blasted Lands buffs are mutually exclusive; that Juju Power overwrites Elixir of Giants; that Zanza stacks with flasks and elixirs; that Blasted Lands buffs stack with elixirs. These are commonly stated but unverified here.
- Whether these items and their quest sources exist in WoW Forever.

## 4. Stacking, exclusivity, potion cooldowns and buff/debuff caps

### Takeaway
Tooltips confirm one flask at a time, one Zanza at a time, and a 2-minute cooldown on every true potion. The cap question is unresolved for both Era and WoW Forever: the removal of the 16-debuff/32-buff limits is only confirmed for Hardcore realms.

### Cited Findings
- Flasks: "You can only have the effect of one flask at a time. This effect persists through death" (Titans 17626, Supreme Power 17628, Distilled Wisdom 17627). Flask of Petrification (17624) carries the same one-flask wording. Chromatic Resistance (17629) "stacks with all other resistance spells and items" — [17626](https://nether.wowhead.com/classic/tooltip/spell/17626); [17624](https://nether.wowhead.com/classic/tooltip/spell/17624); [17629](https://nether.wowhead.com/classic/tooltip/spell/17629)
- Cooldowns shown on item tooltips: 2 minutes on protection potions, Free Action, Limited Invulnerability, Swiftness, Restorative, Magic Resistance, Greater Stoneshield, Major Healing/Mana, Mighty Rage, Dark Rune and Demonic Rune; 3 seconds on elixirs (including Major Troll's Blood, Mageblood, Elixir of Poison Resistance, Demonslaying); 1 minute on Jujus, Winterfall Firewater, Powerful Anti-Venom, Stratholme Holy Water, Dense Dynamite; 10 minutes on Invisibility potions; 5 minutes on reflectors and Thistle Tea; 1 hour on Blasted Lands items — [e.g. 13457](https://nether.wowhead.com/classic/tooltip/item/13457); [5634](https://nether.wowhead.com/classic/tooltip/item/5634); [20004](https://nether.wowhead.com/classic/tooltip/item/20004); [8412](https://nether.wowhead.com/classic/tooltip/item/8412)
- A WoW Forever page says the 2-minute potion cooldown is shared by every potion (search summary) — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Rule of thumb from a Blizzard forum thread: consumables affecting the same stat don't stack, though different items with the same effect sometimes do; one flask, one food buff, one alcohol buff, one weapon buff at a time (forum posters, search summary) — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/no-stacking-of-buffs-come-on/320512)
- Food and alcohol buffs stack with each other (search summary) — [Method](https://www.method.gg/wow-classic/list-of-all-wow-classic-consumables-enchants-and-world-buffs)
- Caps: Blizzard's Hardcore launch article is quoted as "The 16 debuff limit and 32 buff limits have been removed on Hardcore realms"; Dot Esports says the restrictions remain on Classic Era servers (search summary; forum threads from the 1.15.9 period asking about Era got no confirmation) — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/the-logic-behind-the-debuff-limit-removal-for-hc-only/2009568); [Dot Esports](https://dotesports.com/?p=996334)
- A forum thread titled "[Annifresh] Remove [de]buff limits. Edit: SUCCESSFUL" suggests the limits were removed on 20th Anniversary realms (thread title only, not read) — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/annifresh-remove-debuff-limits-edit-successful/2009570)
- 2019 blue post quoted in a forum thread: up to 32 buffs before any are removed, with only 16 visible (search summary) — [Blizzard forums](https://us.forums.blizzard.com/en/wow/t/buff-cap-and-hidden-auras/297178)

### Inferences
- If WoW Forever disables world buffs in raids, the 32-buff cap matters far less there even if it still exists.
- The addon should not assume a cap; it does not need one to list what to bring.

### Gaps
- Current cap status on Classic Era proper and on WoW Forever: not confirmed by any readable primary source.
- Whether Dark/Demonic Runes and healthstones sit on cooldown groups separate from potions: commonly stated, not sourced here.
- Full battle/guardian-style overwrite table for Classic (e.g. Mongoose vs Greater Agility, Greater Arcane Elixir vs Arcane Elixir, Elixir of Fortitude vs Lung Juice): not sourced.

## 5. Verified item IDs and buff spell IDs

### Takeaway
Every ID below returned the stated name from Wowhead's Classic Era data; none is guessed. Items where Wowhead's tooltip gave no effect text are marked.

### Cited Findings
Source for every row: `https://nether.wowhead.com/classic/tooltip/item/<item ID>` (use spell is the one linked from that tooltip) — [example: item 13457](https://nether.wowhead.com/classic/tooltip/item/13457); [example: spell 17543](https://nether.wowhead.com/classic/tooltip/spell/17543)

Protection and resistance

| Item | Item ID | Use spell / buff ID | Notes |
|---|---|---|---|
| Greater Fire Protection Potion | 13457 | 17543 Fire Protection | absorbs 1950 to 3250, 1 hour, 2 min cd |
| Greater Frost Protection Potion | 13456 | 17544 | same |
| Greater Nature Protection Potion | 13458 | 17546 | same |
| Greater Shadow Protection Potion | 13459 | 17548 | same |
| Greater Arcane Protection Potion | 13461 | 17549 | same |
| Greater Holy Protection Potion | 13460 | 17545 | same |
| Fire Protection Potion | 6049 | 7233 | absorbs 975 to 1625 |
| Frost Protection Potion | 6050 | 7239 | absorbs 1350 to 2250 |
| Nature Protection Potion | 6052 | 7254 | absorbs 1350 to 2250 |
| Shadow Protection Potion | 6048 | 7242 | absorbs 675 to 1125 |
| Holy Protection Potion | 6051 | 7245 | absorbs 300 to 500 |
| Magic Resistance Potion | 9036 | 11364 Resistance | +50 all resistances, 3 min |
| Flask of Chromatic Resistance | 13513 | 17629 Chromatic Resistance | flask |
| Juju Ember / Juju Chill | 12455 / 12457 | 16326 / 16325 | +15 fire / frost resistance, 10 min |
| Frozen Rune | 22682 | 29432 | absorbs 1500 to 2500 fire, 3 min cd |
| Gyrofreeze Ice Reflector | 18634 | 23131 Frost Reflector | trinket, 5 min cd |
| Hyper-Radiant Flame Reflector | 18638 | 23097 Fire Reflector | trinket |
| Ultra-Flash Shadow Reflector | 18639 | 23132 Shadow Reflector | trinket |
| Onyxia Scale Cloak | 15138 | 22683 (equip) | gear note for Shadow Flame |

Cleansing and utility

| Item | Item ID | Use spell / buff ID | Notes |
|---|---|---|---|
| Restorative Potion | 9030 | 11359 Restoration | removes 1 magic/curse/poison/disease every 5 sec for 30 sec |
| Purification Potion | 13462 | 17550 Purification | removes one curse, disease and poison |
| Elixir of Poison Resistance | 3386 | 26677 | cure, leaves no buff to scan |
| Powerful Anti-Venom | 19440 | 23786 | cure, 1 min cd |
| Free Action Potion | 5634 | 6615 Free Action | 30 sec |
| Living Action Potion | 20008 | 24364 Living Free Action | 5 sec, also removes existing effects |
| Limited Invulnerability Potion | 3387 | 3169 Invulnerability | 6 sec physical immunity |
| Swiftness Potion | 2459 | 2379 Speed | +50% run speed, 15 sec |
| Major Troll's Blood Potion | 20004 | 24361 Regeneration | 20 health per 5 sec, 1 hour |
| Greater Stoneshield Potion | 13455 | 17540 | +2000 armor, 2 min |
| Hourglass Sand | 19183 | 23645 | cures Brood Affliction: Bronze |
| Heavy Runecloth Bandage | 14530 | 18610 | 2000 over 8 sec |
| Dark Rune / Demonic Rune | 20520 / 12662 | 27869 / 16666 | mana for health, 2 min cd |
| Aqual / Eternal Quintessence | 17333 / 22754 | 21358 | Molten Core runes |
| Flask of Petrification | 13506 | 17624 Petrification | effect text not returned on item |
| Chronoboon Displacer | 184937 | 349858 Charging | |
| Supercharged Chronoboon Displacer | 184938 | 349863 Restoring; aura 349981 | |

Offensive

| Item | Item ID | Use spell / buff ID | Notes |
|---|---|---|---|
| Goblin Sapper Charge | 10646 | 13241 | 450 to 750 fire to enemies, 375 to 625 to self |
| Stratholme Holy Water | 13180 | 17291 | undead only |
| Oil of Immolation | 8956 | 11350 Fire Shield | 50 fire every 3 sec for 15 sec, 5 yards |
| Elixir of Demonslaying | 9224 | 11406 | +265 attack power vs demons, 5 min |
| Consecrated Sharpening Stone | 23122 | 28891 Consecrated Weapon | weapon enchant, not a player aura |
| Blessed Wizard Oil | 23123 | 28898 | weapon enchant, not a player aura |
| Frost Oil | 3829 | 3595 | weapon oil, Frostbolt proc |
| Elixir of Frost Power | 17708 | 21920 Frost Power | +15 frost damage, 30 min |
| Gift of Arthas | 9088 | 11371 | effect text not returned on item; spell confirmed |
| Dense Dynamite | 18641 | 23063 | |
| Thorium Grenade | 15993 | 19769 | |

Other IDs confirmed in the same pass (for the general list): Flask of the Titans 13510 (17626), Flask of Supreme Power 13512 (17628), Flask of Distilled Wisdom 13511 (17627), Elixir of the Mongoose 13452 (17538), Elixir of Giants 9206 (11405), Greater Arcane Elixir 13454 (17539), Elixir of Superior Defense 13445 (11348), Elixir of Fortitude 3825 (3593), Elixir of Shadow Power 9264 (11474), Elixir of Greater Firepower 21546 (26276), Mageblood Potion 20007 (24363), Major Healing Potion 13446, Major Mana Potion 13444, Mighty Rage Potion 13442, Rumsey Rum Black Label 21151 (25804), Brilliant Wizard Oil 20749, Brilliant Mana Oil 20748, Elemental Sharpening Stone 18262, Dense Sharpening Stone 12404, Crystal Force 11563 (15231), Crystal Ward 11564 (15233), Crystal Spire 11567 (15279).

### Inferences
- Items that are cures or weapon enchants (Elixir of Poison Resistance, Anti-Venom, Consecrated Sharpening Stone, Blessed Wizard Oil, Frost Oil) cannot be detected as player auras; an addon would count bag items or read `GetWeaponEnchantInfo` instead.
- Protection potion auras last 1 hour, so an aura check before pull is meaningful for them.

### Gaps
- IDs were not checked against a WoW Forever database (Wowhead has a `/forever/` section, but it was not reachable in a usable form here).
- No consumable-check addon source was read (GitHub code search needs a login; the one raw URL guessed for NovaWorldBuffs returned 404), so the IDs were not cross-checked against addon data.
