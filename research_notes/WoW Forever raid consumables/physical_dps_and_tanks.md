# Raid consumables for physical DPS and tank specs (level 60, Classic Era data + WoW Forever differences)

Read this first (method and confidence):

- **ID verification method.** Every item ID and spell ID in the tables below was checked in this session against Wowhead's tooltip endpoint, which returns the item name and the spell its "Use:" line links to. Classic Era = `https://nether.wowhead.com/tooltip/item/<id>?dataEnv=4`; **WoW Forever = `dataEnv=16`** (found by probing: item 250351 "Elixir of the Grizzly" resolves only under env 16). Spell pages: `https://nether.wowhead.com/tooltip/spell/<id>?dataEnv=4|16` (the `buff` field gives the aura text). Human-readable Era pages are `https://www.wowhead.com/classic/item=<id>` / `spell=<id>`.
- **"Aura" column** = the spell whose buff text was confirmed. For elixirs/flasks/potions the use spell is the aura. For Era food the use spell is the *eating* channel and the stat buff is a second spell; those second IDs were confirmed by buff text and (for three of them) by an addon table, but the item-to-aura link itself comes from the addon table / matching text, not from a DB2 join.
- **Weapon stones/oils/poisons apply no aura.** They are temporary weapon enchants read with `GetWeaponEnchantInfo()`; the "enchant ID" column is from addon source tables (not Wowhead).
- **Could not read:** method.gg, icy-veins.com, rankedboost.com, lfcarry.com, theclick.gg, metaforge.app, warcraft.wiki.gg-linked guides and npc6388.github.io are outside this session's network allowlist; Wowhead guide pages load but their body text is not returned. So **per-spec "who uses what" is not sourced from a fetched class guide**; it is in the Inferences blocks and marked as such. Web-search summaries of those blocked sites are cited only where labelled "search summary, unverified".

---

## WoW Forever specific differences from Classic Era (read before using any Era list)

### Takeaway
WoW Forever is not Era with a new TOC: it has its own consumable set (new 30-minute elixirs, "Frenzy" combat potions, zone-limited "Natural" flasks, reworked food), several Era items are renamed or re-tuned under the same item ID, and Era foods no longer give their Era buff. An addon table built from Era guides alone would be wrong for food, for the strength elixir of choice, for Mongoose duration and for protection-potion duration.

### Cited Findings

New Forever-only items (all names, effects and spell IDs confirmed on Wowhead env 16; item IDs first found in a Forever addon table):

| Item ID | Name | Aura spell ID | Effect (Wowhead Forever tooltip) |
|---|---|---|---|
| 250351 | Elixir of the Grizzly | 1250986 | +25 Strength, +2% crit, 30 min. Req. level 55 |
| 250350 | Elixir of Ferocity | 1250985 | +18 Strength and +18 Agility, 30 min |
| 250328 | Elixir of Cunning | 1250918 | +25 Agility and +25 Intellect, 30 min |
| 250329 | Elixir of the Phalanx | 1250920 | +400 max health and +500 armor, 30 min. Req. level 55 |
| 250335 | Elixir of Greater Fortitude | 1250931 | +400 max health, 30 min |
| 250336 | Elixir of Wicked Regeneration | 1250932 | 9 health and 10 mana per 5 sec, 30 min |
| 246948 | Distilled Firewater | 17038 (same aura as Winterfall Firewater) | +35 melee AP and size, 20 min, 1 min cooldown |
| 250943 | Major Frenzy Potion | 1251940 | +80 Attack Power for 30 sec. Req. level 55 |
| 250942 | Superior Frenzy Potion | 1251938 | +56 Attack Power for 30 sec |
| 250955 | Potion of Beast Slaying | 1252559 | +180 AP against Beasts, 5 min |
| 250953 | Dragonfire Potion | 1252554 (debuff on targets) | 280 Fire in a cone + 35 per 2 sec for 8 sec |
| 250951 | Caustic Smog Potion | 1252525 (no buff) | Thrown cloud, 31-35 Nature per sec for 12 sec |
| 274274 | Flask of Natural Aggression | 1293741 | +30 Stamina; +2% crit only in Mount Hyjal, Hyjal Summit, Barrow Deeps; 2 hrs, persists through death |
| 274273 | Flask of Natural Accuracy | 1293740 | +30 Stamina; +2% hit in those zones |
| 274275 | Flask of Natural Precision | 1293742 | +30 Stamina; 2% reduced chance to be dodged or parried in those zones |
| 274276 | Flask of Natural Swiftness | 1293743 | +30 Stamina; +2% haste in those zones (Wowhead names this spell "Flask of Natural Accuracy", a data quirk) |
| 250071 | Steaming Stag Steak | eat spell 1248401; Well Fed aura ID unknown | Well Fed +20 Strength, 15 min, +5% kill XP |
| 250072 | Swiftstrike Steak | eat spell 1248399; aura unknown | Well Fed +20 Agility, 15 min |
| 250068 | Savory Turtle Stew | eat spell 1248398; aura unknown | Well Fed +20 Stamina, 15 min |
| 250065 | Savory Stag Sliders | eat spell 1248397; aura unknown | Well Fed +15 Strength, 15 min (req. level 35) |
| 23684 | Crystal Infused Bandage | 30020 (HoT "First Aid") | Heals 3130 over 10 sec, First Aid 225 |
| 247242 | Superior Discolored Healing Potion | 1244867 (no buff) | 1875-2125 health, then 75% of it back as a poison/disease DoT |
| 274935 | Tessa's Tonic | 1295688 | 720-880 health and mana, BoP |
| 20008 | Living Action Potion | 24364 | 5 sec stun/movement immunity and removes existing ones |

- All rows above: [Wowhead Forever tooltip, e.g. item 250351](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0), [spell 1250986](https://nether.wowhead.com/tooltip/spell/1250986?dataEnv=16&locale=0); item-ID list and buff IDs match [ZacConsumableBars CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua).

Era items that changed in Forever while keeping their item ID (Wowhead env 4 vs env 16):

| Item ID | Era name / effect | Forever name / effect |
|---|---|---|
| 13452 | Elixir of the Mongoose, 1 hour | Same name and aura 17538, **30 min**, stack 20 |
| 9206 | Elixir of Giants (+25 Str, 1 hr) | **Elixir of Greater Strength**, aura 11405, +25 Str 1 hr |
| 13445 | Elixir of Superior Defense (+450 armor) | **Elixir of Greater Defense**, aura 11348, +450 armor 1 hr |
| 8951 | Elixir of Greater Defense (+250 armor) | **Elixir of Defense**, aura 11349 |
| 3825 | Elixir of Fortitude (+120 health) | **Elixir of Lesser Fortitude**, aura 3593 |
| 9224 | Elixir of Demonslaying (+265 AP vs demons) | **Potion of Demon Slaying**, aura 11406, **+180 AP** vs demons, 5 min |
| 3386 | Elixir of Poison Resistance | **Potion of Poison Cleansing**, spell 26677 (cure, no aura) |
| 20004 | Major Troll's Blood Potion | Major Troll's Blood **Elixir**, aura 24361 |
| 13442 | Mighty Rage Potion (Warrior) | Same, aura 17528, **Classes: Warrior, Druid**, 2 min cooldown |
| 13446 | Major Healing Potion 1050-1750 | 1313-2188 |
| 14530 | Heavy Runecloth Bandage 2000 | 2504 over 8 sec |
| 13457/13458/13459/13456/13461/13460 | Greater Fire/Nature/Shadow/Frost/Arcane/Holy Protection, lasts 1 hour | Same absorb (1950-3250), **lasts 2 min** |
| 20748 | Brilliant Mana Oil 12 mp5 / +25 healing | 15 mp5 / +30 healing |
| 8928 | Instant Poison VI 112-148, 115 charges | 76-100, 250 charges |
| 20844 | Deadly Poison V 136 over 12 sec, 120 charges | 92 over 12 sec, 240 charges |
| 13928 | Grilled Squid (+10 Agility 10 min) | Well Fed **+1% crit**, 15 min (eat spell 1249522) |
| 20452 | Smoked Desert Dumplings (+20 Str) | Well Fed +20 Str 15 min, but now via eat spell 1248401 (same as Steaming Stag Steak) |
| 18045 | Tender Wolf Steak (+12 Sta/Spi) | Well Fed **+15 Agility** (eat spell 1248395) |
| 13934 | Mightfish Steak (+10 Sta) | Well Fed **+40 Attack Power** (eat spell 1249515) |
| 13932 | Poached Sunscale Salmon (6 hp5) | Well Fed **+40 Attack Power** (eat spell 1249515) |
| 13927 | Cooked Glossy Mightfish (+10 Sta) | Well Fed +30 Attack Power (eat spell 1249512) |
| 17222 / 12218 | Spider Sausage / Monster Omelet (+12 Sta/Spi) | Well Fed +15 Stamina |
| 13929 | Hot Smoked Bass (+10 Spirit) | Well Fed +1% crit |

- Source for every row: [Wowhead Era tooltip](https://nether.wowhead.com/tooltip/item/13452?dataEnv=4&locale=0) vs [Wowhead Forever tooltip](https://nether.wowhead.com/tooltip/item/13452?dataEnv=16&locale=0) (swap the ID).
- Unchanged in Forever's database (same name, spell, text as Era): Flask of the Titans 13510, Juju Power 12451, Juju Might 12460, Winterfall Firewater 12820, Juju Flurry 12450, R.O.I.D.S. 8410, Ground Scorpok Assay 8412, Lung Juice Cocktail 8411, Elixir of Greater Agility 9187, Elixir of Brute Force 13453, Greater Stoneshield 13455, Limited Invulnerability 3387, Free Action 5634, Restorative 9030, Goblin Sapper Charge 10646, Dense Dynamite 18641, Thistle Tea 7676, Oil of Immolation 8956, Dark/Demonic Rune 20520/12662, Whipper Root Tuber 11951, Major Healthstone 19013, Rumsey Rum Black Label 21151, Gordok Green Grog 18269, Elemental/Dense/Consecrated stones 18262/12404/12643/23122, Dirge's Kickin' Chimaerok Chops 21023, Blessed Sunfruit 13810 (1859 health, still "+10 Str 10 min"), Spirit of Zanza 20079, scrolls. — [Wowhead Forever tooltips](https://nether.wowhead.com/tooltip/item/13510?dataEnv=16&locale=0)
- A Forever addon data file states: "Forever: flasks stack with elixirs (no battle / guardian split is known), so the clashes are Era-style groups. Its food buffs have no known spell id: those rows carry buffName ("Well Fed") and the bars match them by the buff's name. Items renamed from Era keep their ids." — [ZacConsumableBars CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)
- That file's Forever clash groups: flasks (4 Natural + Titans/Supreme Power/Distilled Wisdom/Chromatic/Petrification); Blasted Lands (8410, 8412); attack power (Distilled Firewater 246948, Juju Might 12460, Winterfall Firewater 12820; priority Juju Might first); Well Fed (all foods and the new teas/smoothies); sharpening stones; strength elixir (Juju Power 12451 over Elixir of Greater Strength 9206); runes. It does **not** list Grizzly, Ferocity, Mongoose or Phalanx in any clash group. — [same file](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)
- Forever food list in that addon (its "food" category): Mightfish Steak, Poached Sunscale Salmon, Steaming Stag Steak, Savory Stag Sliders, Swiftstrike Steak, Tender Wolf Steak, Grilled Squid, Savory Turtle Stew, Spider Sausage, Baked Salmon, Nightfin Soup, Prehistoric Pulled Raptor, Raptor Rouladen. Smoked Desert Dumplings, Dirge's, Blessed Sunfruit, Rumsey Rum, Gordok Green Grog, Zanza and Lung Juice are absent from its Forever table. — [same file](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)
- Search summary, unverified (site blocked here): a RankedBoost page "checked Nov 10, 2026" recommends Flask of the Titans plus Elixir of the Grizzly for Strength melee, Mongoose for Agility melee and hunters, says Elixir of Ferocity replaces Mongoose rather than stacking, lists Mighty Rage for rage users, and says the Natural flasks' recipe source was unconfirmed. — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Search summary, unverified: third-party guides conflict on the elixir rule ("one elixir per stat alongside a flask" vs "1 Battle + 1 Guardian, no elixir with a flask"). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/); [method.gg list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)
- Search summary, unverified: Elixir of the Grizzly's recipe is sold at Honored for 240 Merchant's Favor by Nina Surefire (Azeroth Commerce Authority, Redridge). — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Elixir_of_the_Grizzly)
- Search summary, unverified: Barrow Deeps, Hyjal Summit and Onyxia's Lair open on 9 December 2026. — [lfcarry](https://lfcarry.com/wow-forever/raid-consumables-world-buffs)
- Wowhead's Classic consumable guides carry the banner "This page is for Classic WoW, but you can check out ours for Forever", i.e. separate Forever class guides exist (per-spec for rogue: Assassination, Subtlety, Combat). — [Wowhead Fury guide](https://www.wowhead.com/classic/guide/fury-warrior-dps-consumables-classic-wow)
- Method has Forever "Enchants & Consumables" pages for Arms, Fury and Protection Warrior (bodies not readable here). — [Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables)

### Inferences
- Forever physical-DPS baseline, from tooltips alone: flask (Titans, or Natural Aggression/Accuracy/Precision/Swiftness inside the Hyjal raids); Elixir of the Grizzly (Str users) and/or Elixir of the Mongoose (Agi users); Juju Power or Elixir of Greater Strength; Juju Might / Distilled Firewater / Winterfall Firewater; food = Mightfish Steak or Poached Sunscale Salmon (+40 AP), Grilled Squid (+1% crit), Steaming Stag Steak / Smoked Desert Dumplings (+20 Str), Swiftstrike Steak (+20 Agi); combat potion = Major Frenzy Potion (+80 AP 30 sec) or Mighty Rage (warrior, bear).
- Forever tank baseline: Flask of the Titans, Elixir of the Phalanx (+400 hp +500 armor; replaces the Era pair Fortitude + Superior Defense in one slot), Savory Turtle Stew (+20 Sta), Greater Stoneshield.
- Whether Grizzly + Mongoose + Greater Strength/Juju Power all stack is the single most valuable unknown for a Forever table; the addon author treats them as non-clashing, RankedBoost implies per-stat exclusion (Grizzly and Juju Power would then clash on Strength).
- Presence in Wowhead's Forever database does not prove an item is obtainable (Dirge's, Zanza, Juju, Blasted Lands buffs, Consecrated Sharpening Stone all still resolve). The addon table keeping Juju and Blasted Lands but dropping Zanza/Dirge's/Dumplings/alcohol is weak evidence of what exists at launch.
- Because protection potions last 2 min in Forever, an "is it up" aura check is far more time-sensitive than in Era (1 hour pre-pot).
- For a tracker, match Forever food by aura *name* "Well Fed" (IDs unknown) and keep Era aura IDs as a fallback.

### Gaps
- Forever elixir stacking rule (battle/guardian or per-stat) is unconfirmed; sources conflict and none could be opened.
- Forever "Well Fed" aura spell IDs are unknown (only the eat-spell IDs are verified). Needs an in-game `/dump` of `C_UnitAuras` after eating.
- No Forever per-spec consumable guide body could be read (Method, Icy Veins, Wowhead Forever guides, Warcraft Tavern). Per-spec Forever lists are therefore inferences.
- Which Era raid tiers (MC to Naxx) exist in Forever in December 2026 is unconfirmed; the only raid names seen are Barrow Deeps, Hyjal Summit, Onyxia's Lair.
- Forever weapon-enchant IDs for Dense Weightstone and poisons are assumed equal to Era's; not verified.

---

## Per-spec consumable lists (Era item set; Forever swap noted per row)

### Takeaway
The melee core is the same for every spec (Mongoose, a strength elixir or juju, an AP juju/firewater, stat food, a weapon stone/poison, Titans flask for tanks), with class differences mainly in weapon enhancement (stones vs poisons vs shaman imbues vs mana oil), the combat potion (Mighty Rage vs Thistle Tea vs mana), and mana tools for hunter/paladin/shaman. Role tags below are the long-standing Classic Era community consensus but were not re-read from a class guide in this session.

### Cited Findings

Master ID table (Era, Wowhead env 4 verified; "aura" confirmed by buff text unless noted):

Flasks and long buffs

| Item ID | Item | Aura spell ID | Effect | Group |
|---|---|---|---|---|
| 13510 | Flask of the Titans | 17626 | +1200 max health, 2 hrs, persists through death | flask |
| 13513 | Flask of Chromatic Resistance | 17629 | +25 all resistances, 2 hrs | flask |
| 13452 | Elixir of the Mongoose | 17538 | +25 Agi, +2% crit, 1 hr | agility elixir |
| 9187 | Elixir of Greater Agility | 11334 | +25 Agi, 1 hr | agility elixir |
| 9206 | Elixir of Giants | 11405 | +25 Str, 1 hr | strength |
| 12451 | Juju Power | 16323 | +30 Str, 30 min (BoP, targeted, 1 min cd) | strength |
| 13453 | Elixir of Brute Force | 17537 | +18 Str and Sta, 1 hr | (budget) |
| 12460 | Juju Might | 16329 | +40 AP, 10 min | attack power |
| 12820 | Winterfall Firewater | 17038 | +35 melee AP, 20 min | attack power |
| 9224 | Elixir of Demonslaying | 11406 | +265 AP vs demons, 5 min | situational |
| 8412 | Ground Scorpok Assay | 10669 ("Strike of the Scorpok") | +25 Agi, 1 hr | Blasted Lands |
| 8410 | R.O.I.D.S. | 10667 ("Rage of Ages") | +25 Str, 1 hr | Blasted Lands |
| 8411 | Lung Juice Cocktail | 10668 ("Spirit of Boar") | +25 Sta, 1 hr | Blasted Lands |
| 20079 | Spirit of Zanza | 24382 | +50 Sta, +50 Spi, 2 hrs | Zanza |
| 20081 | Swiftness of Zanza | 24383 | +20% run speed, 2 hrs | Zanza |
| 13445 | Elixir of Superior Defense | 11348 ("Greater Armor") | +450 armor, 1 hr | armor elixir |
| 8951 | Elixir of Greater Defense | 11349 | +250 armor, 1 hr | armor elixir |
| 3825 | Elixir of Fortitude | 3593 ("Health II") | +120 max health, 1 hr | health elixir |
| 20004 | Major Troll's Blood Potion | 24361 ("Regeneration") | 20 hp5, 1 hr | regen |
| 9088 | Gift of Arthas | 11371 | +10 shadow res; attackers get +8 damage taken debuff, 30 min | tank utility |
| 12450 | Juju Flurry | 16322 | +3% attack speed, 20 sec (10 sec cd) | short buff |
| 12455 / 12457 | Juju Ember / Juju Chill | 16326 / 16325 | +15 Fire / Frost resistance, 10 min | resistance |
| 10309 / 10310 / 10305 / 10307 | Scroll of Agility / Strength / Protection / Stamina IV | 12174 / 12179 / 12175 / 12178 | +17 Agi / +17 Str / +240 armor / +16 Sta, 30 min | scrolls |
| 11564 | Crystal Ward | 15233 | +200 armor, 30 min | Un'Goro crystal |
| 20007 | Mageblood Potion | 24363 | 12 mp5, 1 hr (hunter/paladin/shaman) | mana regen |

Food and alcohol (Era)

| Item ID | Item | Eat/use spell | Buff aura ID | Buff |
|---|---|---|---|---|
| 20452 | Smoked Desert Dumplings | 24800 | 24799 ("Well Fed") | +20 Str, 15 min |
| 13928 | Grilled Squid | 18230 | 18192 ("Increased Agility") | +10 Agi, 10 min |
| 13810 | Blessed Sunfruit | 18124 | 18125 ("Blessed Sunfruit") | +10 Str, 10 min (Argent Dawn Revered, BoP) |
| 21023 | Dirge's Kickin' Chimaerok Chops | 25660 | 25661 ("Increased Stamina") | +25 Sta, 15 min |
| 18045 | Tender Wolf Steak | 10256 | 19710 ("Well Fed") | +12 Sta and Spi, 15 min |
| 12218 / 12216 / 17222 | Monster Omelet / Spiced Chili Crab / Spider Sausage | 10256 | 19710 | +12 Sta and Spi |
| 13927 / 13934 | Cooked Glossy Mightfish / Mightfish Steak | 18229 / 18234 | 18191 ("Increased Stamina") | +10 Sta, 10 min |
| 13931 | Nightfin Soup | 18233 | 18194 ("Mana Regeneration") | 8 mp5, 10 min |
| 21217 | Sagefish Delight | 25691 | 25694 (buff text reads "3 every 5 seconds"; item says 6 mp5; not reconciled) | mp5 |
| 21151 | Rumsey Rum Black Label | 25804 | 25804 | +15 Sta, 15 min |
| 18269 | Gordok Green Grog | 22789 | 22789 | +10 Sta, 15 min |
| 21114 | Rumsey Rum Dark | 25722 | 25722 | +10 Sta, 15 min |

Weapon enhancements (no aura; temporary enchant)

| Item ID | Item | Apply spell | Enchant ID | Effect |
|---|---|---|---|---|
| 18262 | Elemental Sharpening Stone | 22756 | 2506 | +2% melee crit, 30 min (works on any melee weapon) |
| 12404 | Dense Sharpening Stone | 16138 | 1643 | +8 damage, sharp weapons, 30 min |
| 12643 | Dense Weightstone | 16622 | 1703 (one addon source) | +8 damage, blunt weapons, 30 min |
| 23122 | Consecrated Sharpening Stone | 28891 | 2684 | +100 AP vs undead, 1 hr |
| 20748 | Brilliant Mana Oil | 25123 | 2629 | 12 mp5 and +25 healing, 30 min |
| 20749 | Brilliant Wizard Oil | 25122 | 2628 | +36 spell damage, +1% spell crit |
| 3829 / 3824 | Frost Oil / Shadow Oil | 3595 / 3594 | 26 / 25 | Frostbolt / Shadowbolt proc |
| 8928 | Instant Poison VI | 11340 | Instant Poison family {323, 324, 325, 623, 624, 625}; 625 = rank VI by ordering, not rank-verified | 20% proc, 112-148 Nature |
| 20844 | Deadly Poison V | 25351 | Deadly family {7, 8, 626, 627, 2630}; 2630 = rank V by ordering | 30% proc, 136 over 12 sec, stacks 5 |
| 8985 | Deadly Poison IV | 11356 | 627 by ordering | 108 over 12 sec |
| 10922 | Wound Poison IV | 13227 | Wound family {703, 704, 705, 706}; 706 by ordering | -135 healing, stacks 5 |
| 3776 | Crippling Poison II | 11202 | {22, 603}; 603 by ordering | 70% slow |
| 9186 | Mind-numbing Poison III | 11399 | {23, 35, 643}; 643 by ordering | +60% cast time |
| (spell) | Windfury Totem on weapon | n/a | {563, 564, 1783} | lets you detect a WF-totem main hand before stoning it |

Combat potions and on-use items (Era)

| Item ID | Item | Spell / aura ID | Effect | Shared cooldown family |
|---|---|---|---|---|
| 13442 | Mighty Rage Potion | 17528 | +45-75 rage, +60 Str 20 sec (Warrior) | potion |
| 5633 | Great Rage Potion | 6613 | +30-60 rage | potion |
| 5634 | Free Action Potion | 6615 | 30 sec stun/root immunity | potion |
| 3387 | Limited Invulnerability Potion | 3169 ("Invulnerability") | 6 sec physical immunity | potion |
| 13455 | Greater Stoneshield Potion | 17540 | +2000 armor, 2 min | potion |
| 13446 | Major Healing Potion | 17534 (instant) | 1050-1750 health | potion |
| 13444 | Major Mana Potion | 17531 (instant) | 1350-2250 mana | potion |
| 18253 | Major Rejuvenation Potion | 22729 | 1440-1760 health and mana | potion |
| 9030 | Restorative Potion | 11359 | removes 1 magic/curse/poison/disease per 5 sec for 30 sec | potion |
| 13462 | Purification Potion | 17550 | removes one curse, disease, poison | potion |
| 3386 | Elixir of Poison Resistance | 26677 (cure, no aura) | cures up to four poisons | potion |
| 19440 | Powerful Anti-Venom | 23786 | cures poisons up to level 60 (targetable) | none (First Aid item) |
| 9036 | Magic Resistance Potion | 11364 | +50 all resistances, 3 min | potion |
| 13457 | Greater Fire Protection Potion | 17543 | absorbs 1950-3250, 1 hr | protection |
| 13458 | Greater Nature Protection Potion | 17546 | same | protection |
| 13459 | Greater Shadow Protection Potion | 17548 | same | protection |
| 13456 | Greater Frost Protection Potion | 17544 | same | protection |
| 13461 | Greater Arcane Protection Potion | 17549 | same | protection |
| 13460 | Greater Holy Protection Potion | 17545 | same | protection |
| 6052 / 6049 / 6048 / 6050 | Nature / Fire / Shadow / Frost Protection Potion (lesser) | 7254 / 7233 / 7242 / 7239 | smaller absorbs | protection |
| 22682 | Frozen Rune | 29432 | absorbs 1500-2500 fire, 1 hr (Naxx) | rune-style |
| 20520 | Dark Rune | 27869 (instant) | 900-1500 mana for 600-1000 health | rune |
| 12662 | Demonic Rune | 16666 (instant) | same | rune |
| 11951 | Whipper Root Tuber | 15700 | 700-900 health | healthstone/tuber |
| 11952 | Night Dragon's Breath | 15701 | 394-456 health and mana | tuber |
| 19013 / 19012 / 9421 | Major Healthstone (2/1/0 talent points) | 23477 / 23476 / 11732 | 1440 / 1320 / 1200 health | healthstone |
| 7676 | Thistle Tea | 9512 | +100 energy (Rogue) | own |
| 14530 | Heavy Runecloth Bandage | 18610 | 2000 over 8 sec | bandage |
| 8956 | Oil of Immolation | 11350 ("Fire Shield") | 50 fire per 3 sec in 5 yd, 15 sec | potion-type use |
| 10646 | Goblin Sapper Charge | 13241 | 450-750 fire AoE, 375-625 to self (Engineering) | explosives |
| 18641 | Dense Dynamite | 23063 | 340-460 fire, 5 yd | explosives |
| 15993 | Thorium Grenade | 19769 | 300-500 fire + 3 sec stun | explosives |
| 13180 | Stratholme Holy Water | 17291 | 438-562 to undead in 10 yd | explosives (per addon grouping) |
| 9449 | Manual Crowd Pummeler | 13494 ("Haste") | +50% attack speed 30 sec, 3 charges (feral) | item |
| 16023 | Masterwork Target Dummy | 19805 | taunting dummy | engineering |

- Source for every row above: Wowhead Era tooltips, e.g. [item 13510](https://nether.wowhead.com/tooltip/item/13510?dataEnv=4&locale=0), [item 20452](https://nether.wowhead.com/tooltip/item/20452?dataEnv=4&locale=0), [spell 24799](https://nether.wowhead.com/tooltip/spell/24799?dataEnv=4&locale=0), [spell 18192](https://nether.wowhead.com/tooltip/spell/18192?dataEnv=4&locale=0), [spell 19710](https://nether.wowhead.com/tooltip/spell/19710?dataEnv=4&locale=0) (replace the ID for any other row).
- Food aura links 13810 -> 18125, 20452 -> 24799, 21023 -> 25661 are also given by an Era addon table. — [ZacConsumableBars CB_Data.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data.lua)
- Enchant IDs 2506, 2684, 1643, 26, 25, 2628, 2629, 2685 (Blessed Wizard Oil): [CB_Data.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data.lua), [CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua) (also 1703 for Dense Weightstone); poison, stone and Windfury enchant-ID families: [TemporaryWeaponEnchant spellList.lua](https://raw.githubusercontent.com/XiconQoo/TemporaryWeaponEnchant/HEAD/spellList.lua); spell-to-enchant mapping 16138 -> {1643, 483, 14, 13, 40}, 28891 -> 2684, 22756 -> 2506, 25123 -> {2624, 2625, 2629}: [Buffomat AllConsumesEnchantments.lua](https://raw.githubusercontent.com/kvakvs-plays/Buffomat/HEAD/Src/Knowledge/AllConsumesEnchantments.lua).
- Mighty Rage Potion is Warrior-only in Era and "Classes: Warrior, Druid" in Forever. — [Wowhead Forever tooltip](https://nether.wowhead.com/tooltip/item/13442?dataEnv=16&locale=0)

### Inferences
Per-spec lists. **These role assignments are the researcher's summary of standard Classic Era practice; no class guide body could be fetched to cite them.** IDs are from the verified tables above. "F:" = Forever substitute from tooltips.

- **Warrior, Fury DPS (dual wield)**
  - Core: Elixir of the Mongoose 13452; Juju Power 12451 (or Elixir of Giants 9206); Juju Might 12460 (or Winterfall Firewater 12820); Smoked Desert Dumplings 20452 (or Blessed Sunfruit 13810); Elemental Sharpening Stone 18262 on the off hand and on the main hand when no Windfury Totem (Dense Sharpening Stone 12404 / Dense Weightstone 12643 as the cheap option); Mighty Rage Potion 13442.
  - Min-max: R.O.I.D.S. 8410 (or Ground Scorpok Assay 8412); Flask of the Titans 13510 on progression; Goblin Sapper Charge 10646 (engineers), Dense Dynamite 18641, Juju Flurry 12450, Scroll of Strength/Agility IV, Rumsey Rum Black Label 21151 for survivability.
  - Situational: Elixir of Demonslaying 9224 (demon bosses/trash), Consecrated Sharpening Stone 23122 (Naxxramas/undead), Free Action 5634, Limited Invulnerability 3387 (threat/cleave emergencies), Greater Stoneshield 13455 when off-tanking, Restorative 9030, protection potions, Major Healing 13446, Healthstone, Whipper Root Tuber 11951, Heavy Runecloth Bandage 14530.
  - F: Elixir of the Grizzly 250351 (+ Mongoose), Elixir of Greater Strength 9206 / Juju Power, Distilled Firewater 246948 / Juju Might, food Mightfish Steak 13934 or Poached Sunscale Salmon 13932 (+40 AP) or Steaming Stag Steak 250071 or Grilled Squid 13928 (+1% crit), Major Frenzy Potion 250943 vs Mighty Rage (shared potion cooldown is likely but unverified).
- **Warrior, Arms / two-handed**: same as Fury with one weapon enhancement: Elemental Sharpening Stone 18262, or Dense Sharpening Stone 12404 (swords/axes/polearms) / Dense Weightstone 12643 (maces); skipped when a Windfury Totem occupies the weapon in a Horde melee group.
- **Warrior, Protection / Fury-prot tank**
  - Core: Flask of the Titans 13510; Elixir of the Mongoose 13452; Juju Power / Giants; Juju Might / Firewater (threat); Elixir of Superior Defense 13445; Elixir of Fortitude 3825; food Dirge's Kickin' Chimaerok Chops 21023 (survival) or Smoked Desert Dumplings 20452 (threat); Rumsey Rum Black Label 21151 (or Gordok Green Grog 18269); Greater Stoneshield Potion 13455; Elemental or Dense stone(s) (both hands for Fury-prot).
  - Min-max: Spirit of Zanza 20079 or Lung Juice Cocktail 8411 / R.O.I.D.S. 8410 / Ground Scorpok Assay 8412; Major Troll's Blood 20004; Gift of Arthas 9088; Scroll of Protection IV 10305; Crystal Ward 11564; Mighty Rage 13442 (opening threat); Goblin Sapper Charge / Oil of Immolation 8956 / Dense Dynamite for AoE threat; Juju Ember/Chill for resistance fights.
  - Situational: Limited Invulnerability 3387, Free Action 5634, Restorative 9030, Flask of Chromatic Resistance 13513, protection potions, Major Healing, Healthstone, Whipper Root Tuber.
  - F: Flask of the Titans + Elixir of the Phalanx 250329 (or Elixir of Greater Defense 13445 + Elixir of Greater Fortitude 250335; stacking between these is unknown) + Savory Turtle Stew 250068 + Grizzly/Mongoose for threat.
- **Rogue, Combat (swords or daggers)**
  - Core: Instant Poison VI 8928 on both weapons (on the off hand only when the main hand has Windfury Totem); Elixir of the Mongoose 13452; Juju Power / Giants; Juju Might / Firewater; Grilled Squid 13928 (Agi) or Smoked Desert Dumplings 20452 (Str gives rogues 1 AP per point, same as Agi but no crit); Thistle Tea 7676.
  - Min-max: Ground Scorpok Assay 8412; Elemental Sharpening Stone 18262 on the main hand in place of poison (Alliance, no Windfury); Deadly Poison V 20844 (longer fights/off hand, raid debuff-slot permitting); Goblin Sapper Charge; Juju Flurry; Scroll of Agility IV 10309.
  - Situational: Free Action, Limited Invulnerability (after pulling threat), Restorative, protection potions, Elixir of Demonslaying, Consecrated Sharpening Stone 23122 (Naxx main hand), Major Healing, Healthstone, bandage, Wound Poison IV 10922 (healing-reduction fights), Mind-numbing III 9186, Crippling II 3776.
  - F: Mongoose (30 min) and possibly Elixir of Ferocity 250350 or Cunning 250328; food Swiftstrike Steak 250072 (+20 Agi), Grilled Squid (+1% crit) or Mightfish Steak (+40 AP); Major Frenzy Potion 250943. Forever poisons have lower damage but 240-250 charges.
- **Hunter, Marksmanship / Survival**
  - Core: Elixir of the Mongoose 13452; Grilled Squid 13928; top ammo (see reagent section); Major Mana Potion 13444; Demonic Rune 12662 / Dark Rune 20520.
  - Min-max: Juju Might 12460 (attack power; Winterfall Firewater is *melee* AP only per its tooltip, so no ranged value); Ground Scorpok Assay 8412; Brilliant Mana Oil 20748 on the melee weapon; Mageblood Potion 20007; Nightfin Soup 13931 as the mana-food alternative; Elemental Sharpening Stone 18262 only for melee-weaving builds; Scroll of Agility IV 10309; Goblin Sapper Charge; pet buffs (Juju Flurry 12450 and scrolls can target the pet).
  - Situational: Elixir of Demonslaying, Free Action, Limited Invulnerability, Restorative, protection potions, Major Healing, Healthstone, bandage.
  - F: Mongoose or Elixir of Cunning 250328 (+25 Agi +25 Int); food Swiftstrike Steak / Grilled Squid / Mightfish Steak; Major Frenzy Potion; Greater Mageblood Elixir 250341 (20 mp5, 30 min; aura 1250948).
- **Druid, Feral cat DPS**
  - Core: Elixir of the Mongoose 13452; Juju Power / Giants; Juju Might / Firewater; Smoked Desert Dumplings 20452 (Str = 2 AP in cat) or Grilled Squid 13928; Manual Crowd Pummeler 9449 charges (weapon, not a consumable, but belongs on the checklist); Major Mana Potion 13444 and Demonic/Dark Rune for powershifting.
  - Min-max: R.O.I.D.S. 8410 / Ground Scorpok Assay 8412; Elemental Sharpening Stone 18262 on the weapon (the +2% crit applies in form; damage stones do nothing in form); Goblin Sapper Charge (must leave form); Juju Flurry.
  - Situational: Elixir of Demonslaying, Free Action, protection potions, Restorative, Healthstone, Whipper Root Tuber.
  - Note: Mighty Rage Potion is not usable by druids in Era; it is in Forever.
- **Druid, Feral bear tank**
  - Core: Flask of the Titans 13510; Mongoose; Juju Power / Giants; Juju Might / Firewater; Elixir of Superior Defense 13445; Elixir of Fortitude 3825; Dirge's 21023 or Smoked Desert Dumplings 20452; Rumsey Rum Black Label 21151; Greater Stoneshield Potion 13455 (must be drunk out of form in Era).
  - Min-max: Spirit of Zanza / Blasted Lands buff, Major Troll's Blood, Gift of Arthas, Scroll of Protection IV, Crystal Ward, Elemental Sharpening Stone.
  - F: Flask of the Titans, Elixir of the Phalanx 250329, Savory Turtle Stew 250068, Mighty Rage Potion 13442 (now Warrior, Druid).
- **Shaman, Enhancement (and "tank shaman")**
  - Core: Mongoose; Juju Power / Giants; Juju Might / Firewater; Smoked Desert Dumplings or Grilled Squid; Major Mana Potion 13444; Demonic/Dark Rune. Weapon enhancement is the shaman's own imbue (Windfury Weapon enchant IDs {283, 284, 525, 1669}; Rockbiter rank 7 = 1664 for threat builds), so stones are normally not used on the main hand.
  - Min-max: R.O.I.D.S. / Scorpok; Mageblood 20007 or Nightfin Soup 13931; Elemental Sharpening Stone on an off hand if dual wield exists on this client; Goblin Sapper Charge.
  - Tank shaman is a Season of Discovery (rune) role, not an Era spec; in Era it is a niche shield + Rockbiter build that uses the warrior-tank list minus rage potions (Titans, Superior Defense, Fortitude, Dirge's, Rumsey, Greater Stoneshield). Whether Forever supports it is unknown.
  - Reagent: Ankh 17030.
- **Paladin, Retribution**
  - Core: Mongoose; Juju Power / Giants; Juju Might / Firewater; Smoked Desert Dumplings 20452 or Blessed Sunfruit 13810; Elemental Sharpening Stone 18262 (or Dense stone / weightstone); Major Mana Potion; Demonic/Dark Rune.
  - Min-max: R.O.I.D.S.; Mageblood 20007; Brilliant Mana Oil 20748 or Brilliant Wizard Oil 20749 for spell-damage/"spelladin" builds; Consecrated Sharpening Stone 23122 in Naxxramas; Goblin Sapper Charge.
- **Paladin, Protection**
  - Core: Flask of the Titans 13510 (some run Flask of Supreme Power 13512 or Distilled Wisdom 13511 for threat/mana); Elixir of Superior Defense 13445; Elixir of Fortitude 3825; Dirge's 21023 or Tender Wolf Steak 18045; Rumsey Rum Black Label; Greater Stoneshield 13455; Major Mana Potion; Demonic/Dark Rune; Brilliant Wizard Oil 20749 (holy-damage threat) or Brilliant Mana Oil 20748.
  - Min-max: Greater Arcane Elixir 13454 (aura 17539, +35 spell damage), Mageblood 20007, Spirit of Zanza, Major Troll's Blood, Gift of Arthas, Oil of Immolation / Stratholme Holy Water 13180 for AoE packs.
- Era-only caveat on Stratholme Holy Water, Goblin Sapper Charge and Dense Dynamite: they share an explosives cooldown per the addon grouping cited in the exclusivity section.

### Gaps
- No fetched class guide confirms the core / optional split per spec (Wowhead guide bodies not returned; Icy Veins, Method, class Discords and Fight Club documents unreachable). Treat the tags as defaults to be user-editable.
- Rank-exact poison enchant IDs (625, 2630, 627, 706, 603, 643) come from ordering inside an addon's family lists, not from a per-rank table.
- Sagefish Delight aura (25694) text disagrees with the item text; not resolved.
- Whether dual-wield Enhancement, tank shaman or Protection Paladin raid tanking exist as supported roles in WoW Forever was not established.
- Season of Discovery-only consumables to keep out of an Era/Forever table (not ID-verified here, listed by name only from researcher knowledge): Atal'ai Mojo of War/Forbidden Magic/Life, Sigil flasks, Conductive Shield Coating, Magnificent Trollshine, Blackfathom Sharpening Stone / Mana Oil (enchant IDs 7098 / 7099 appear in the addon list), Occult/Sebacious/Numbing/Atrophic poisons (enchant IDs 7651/7542, 7254, 7255, 7256), Enchanted Repellent (7650), Wild Strikes (7141, 6858), and shaman enchant IDs 7566-7569. The enchant IDs are from [TemporaryWeaponEnchant spellList.lua](https://raw.githubusercontent.com/XiconQoo/TemporaryWeaponEnchant/HEAD/spellList.lua). Also exclude TBC items in that list (Adamantite/Fel stones 2713/2712, Superior Wizard/Mana Oil 2678/2677, Anesthetic Poison 2640).

---

## Required vs optional vs situational

### Takeaway
A three-tier tag is workable as data: `core` (always expected), `minmax` (progression/speed-run extras, often BoP or farm-gated like Juju, Blasted Lands and Zanza), `situational` (boss- or school-specific: protection potions, cleanses, slayer buffs, undead stones). The tiering below is consensus-based, not sourced from a readable guide in this session.

### Cited Findings
- Greater protection potions absorb 1950-3250 of one school and last 1 hour in Era (so they are pre-potted before the pull) but only 2 minutes in Forever. — [Wowhead Era](https://nether.wowhead.com/tooltip/item/13457?dataEnv=4&locale=0); [Wowhead Forever](https://nether.wowhead.com/tooltip/item/13457?dataEnv=16&locale=0)
- Consecrated Sharpening Stone only adds attack power against undead (+100, 1 hr). — [Wowhead](https://nether.wowhead.com/tooltip/item/23122?dataEnv=4&locale=0)
- Elixir of Demonslaying only works against demons and lasts 5 minutes (+265 AP Era; +180 AP as "Potion of Demon Slaying" in Forever). — [Wowhead Era](https://nether.wowhead.com/tooltip/item/9224?dataEnv=4&locale=0); [Wowhead Forever](https://nether.wowhead.com/tooltip/item/9224?dataEnv=16&locale=0)
- Juju Power, Blessed Sunfruit and Tessa's Tonic are Bind on Pickup; Blessed Sunfruit requires Argent Dawn Revered. — [Wowhead Forever tooltips](https://nether.wowhead.com/tooltip/item/13810?dataEnv=16&locale=0)
- Restorative Potion removes one magic, curse, poison or disease effect every 5 sec for 30 sec. — [Wowhead](https://nether.wowhead.com/tooltip/item/9030?dataEnv=4&locale=0)
- Frozen Rune absorbs 1500-2500 fire damage (Naxxramas item, item level 80, requires 60). — [Wowhead Forever](https://nether.wowhead.com/tooltip/item/22682?dataEnv=16&locale=0)

### Inferences
- Suggested default tiers for the data table (researcher consensus, unsourced):
  - `core` DPS: agility elixir (Mongoose), strength slot (Juju Power / Giants), AP slot (Juju Might / Firewater), stat food, weapon enhancement, class resource potion (Mighty Rage / Thistle Tea / Major Mana).
  - `core` tank: Flask of the Titans, armor elixir, health elixir, stamina food, Greater Stoneshield, plus the threat set (Mongoose, strength).
  - `minmax`: Blasted Lands buff, Zanza, alcohol, Juju Flurry, scrolls, Gift of Arthas, Troll's Blood, Crystal Ward, sappers/dynamite, Flask of the Titans on DPS, Elemental stone where a Dense stone would do.
  - `situational` with typical Era encounters (well-known associations, not fetched): Greater Fire Protection (Molten Core, Onyxia, Vaelastrasz/Firemaw in Blackwing Lair), Greater Shadow Protection (Nefarian-era shadow flame, Twin Emperors, Loatheb, Four Horsemen, Kel'Thuzad), Greater Nature Protection (Huhuran, Viscidus, C'Thun-era AQ40, Naxx Plague/Spider wings), Greater Frost Protection (Sapphiron, Kel'Thuzad, Viscidus), Greater Arcane Protection (AQ40 anubisath trash, Twin Emperors), Elixir of Poison Resistance / Powerful Anti-Venom (Huhuran, Viscidus, spider wing), Restorative/Purification (Chromaggus, Nefarian class calls, Naxx curses), Free Action (Nefarian, Maexxna web, AQ roots), Limited Invulnerability (threat drops, Vael, Patchwerk-style cleaves), Elixir of Demonslaying (demon targets), Consecrated stone (all of Naxxramas), Flask of Chromatic Resistance (resistance-check fights).
- In Forever the situational set gains Potion of Beast Slaying 250955 and the Natural flasks (only better than Titans for DPS inside Mount Hyjal / Hyjal Summit / Barrow Deeps).

### Gaps
- The encounter associations above were not verified against a source in this session (a sibling note, `raid_specific_and_world_buffs.md`, covers that scope).
- No source ranks core vs optional for Forever specifically.

---

## Exclusivity groups (what overwrites what)

### Takeaway
Era has no battle/guardian elixir system; stacking is decided per effect family. The reliably documented groups are: one flask; Zanza and Blasted Lands buffs together in one group; Juju Power vs Elixir of Giants; Juju Might vs Winterfall Firewater; one food buff; one temporary enchant per weapon; one explosives cooldown.

### Cited Findings
- Flask tooltips: "You can only have the effect of one flask at a time." — [Wowhead, Flask of the Titans](https://nether.wowhead.com/tooltip/item/13510?dataEnv=4&locale=0)
- Zanza tooltips: "You can only have the effect of one Zanza potion at a time." — [Wowhead, Spirit of Zanza](https://nether.wowhead.com/tooltip/item/20079?dataEnv=4&locale=0)
- An Era addon's clash table groups Zanza potions with Blasted Lands buffs in one set: `zanza = { 20081, 20079, 20080, 8410, 8412, 8423 }`, labelled "Zanza and Blasted Lands". — [ZacConsumableBars CB_Data.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data.lua)
- Same table: `strengthElixir = { 12451 Juju Power, 9206 Elixir of Giants }`; `apStrength = { 12460 Juju Might, 12820 Winterfall Firewater }`; `wellFed = { 13810, 20452, 21023 }`; `sharpeningStone = { 18262, 23122 }`; `wizardOil = { 20749, 20748, 23123 }`; `engineeringExplosives = { 10646, 18641, 4390, 4852, 10577, 15993, 16040, 13180 }` (Sapper, Dense Dynamite, Iron Grenade, Flash Bomb, Goblin Mortar, Thorium Grenade, Arcane Bomb, Stratholme Holy Water). — [CB_Data.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data.lua)
- Forever version of that table: Blasted Lands `{ 8410, 8412 }`; AP `{ 246948, 12460, 12820 }`; strength `{ 9206, 12451 }`; all foods and drinks in one Well Fed group; stones `{ 18262, 23122, 12404, 12643 }`; runes `{ 20520, 12662 }`. — [CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)
- Winterfall Firewater and Distilled Firewater apply the same aura (17038), so they cannot coexist. — [Wowhead Forever, item 246948](https://nether.wowhead.com/tooltip/item/246948?dataEnv=16&locale=0)
- Mightfish Steak and Poached Sunscale Salmon share one eat spell (1249515) in Forever; Smoked Desert Dumplings and Steaming Stag Steak share 1248401. — [Wowhead Forever, item 13934](https://nether.wowhead.com/tooltip/item/13934?dataEnv=16&locale=0)

### Inferences
- Proposed group keys for the data table: `flask`, `zanza_blasted` (Era) / `blasted` (Forever), `strength` (Juju Power > Giants/Greater Strength), `ap` (Juju Might > Firewater), `agility` (Mongoose > Greater Agility 9187; well known not to stack, not sourced here), `armor` (Superior Defense 13445 > Greater Defense 8951 > Scroll of Protection is a separate aura family), `health` (Fortitude), `food` (any Well Fed / stat-food aura), `alcohol` (Rumsey Black Label > Gordok Green Grog = Rumsey Dark; commonly reported as one stamina group, not sourced here), `weapon_mh` / `weapon_oh` (one temporary enchant per weapon: stone, oil, poison, shaman imbue, Windfury Totem), `potion_cd` (2 min shared potion cooldown), `rune_cd` (Dark/Demonic Rune; in Era this cooldown is commonly said to be shared with Healthstone/Whipper Root, unsourced), `protection_<school>` (greater overwrites lesser of the same school), `explosives_cd`.
- Era stat food and alcohol are separate groups (a tank runs Dirge's and Rumsey together); scrolls stack with elixirs but not with the equivalent class buff in some cases (unsourced).
- Era foods use different aura names ("Well Fed", "Increased Agility", "Increased Stamina", "Blessed Sunfruit", "Mana Regeneration"), so an Era check must use aura IDs; a name match on "Well Fed" misses Grilled Squid and Dirge's.

### Gaps
- No primary source (DB2 SpellGroup data or Blizzard text) was reachable for Mongoose vs Greater Agility, alcohol stacking, rune/healthstone cooldown sharing, or scroll vs class-buff overwrites.
- Forever: whether Grizzly (Str + crit) shares a group with Mongoose (Agi + crit), Greater Strength, Juju Power or Ferocity; whether Phalanx overwrites Greater Defense / Greater Fortitude; whether Major Frenzy Potion shares the potion cooldown with Mighty Rage. All unknown.
- wago.tools (DB2 exports) is outside the session allowlist, so spell-group tables could not be pulled.

---

## Class reagents, ammo and pre-raid checklist items

### Takeaway
These are plain bag-count checks (no aura). All IDs below resolve with the same names in both the Era and Forever Wowhead databases unless marked Era-only-checked.

### Cited Findings

| Class | Item ID | Item | Use | Checked in |
|---|---|---|---|---|
| Rogue | 5140 | Flash Powder | Vanish reagent | Era + Forever |
| Rogue | 5530 | Blinding Powder | Blind reagent | Era + Forever |
| Rogue | 8928 / 20844 / 8985 / 10922 / 3776 / 9186 | Instant VI / Deadly V / Deadly IV / Wound IV / Crippling II / Mind-numbing III | poisons | Era + Forever |
| Rogue | 7676 | Thistle Tea | +100 energy | Era + Forever |
| Hunter | 12654 | Doomshot | arrow (name verified only) | Era + Forever |
| Hunter | 18042 | Thorium Headed Arrow | arrow | Era + Forever |
| Hunter | 15997 | Thorium Shells | bullet | Era + Forever |
| Hunter | 11630 | Rockshard Pellets | bullet | Era only |
| Hunter | 19316 / 19317 | Ice Threaded Arrow / Bullet | Alterac Valley ammo | Era only |
| Hunter | 11285 / 11284 | Jagged Arrow / Accurate Slugs | vendor ammo | Era only |
| Hunter | 10579 | Explosive Arrow | name verified only | Era only |
| Hunter | 8952 | Roasted Quail | example level-55 meat pet food (eat spell 1131) | Era only |
| Paladin | 21177 | Symbol of Kings | Greater Blessing reagent | Era + Forever |
| Paladin | 17033 | Symbol of Divinity | Divine Intervention reagent | Era + Forever |
| Shaman | 17030 | Ankh | Reincarnation reagent | Era + Forever |
| Druid | 17026 | Wild Thornroot | Gift of the Wild reagent | Era + Forever |
| Druid | 17038 | Ironwood Seed | Rebirth reagent | Era + Forever |
| Druid | 17021 | Wild Berries | lower-rank Gift of the Wild reagent | Era + Forever |
| Druid | 9449 | Manual Crowd Pummeler | 3-charge haste weapon (aura 13494) | Era + Forever |
| All | 14530 | Heavy Runecloth Bandage | First Aid | Era + Forever |
| All (Forever) | 23684 | Crystal Infused Bandage | First Aid 225, 3130 over 10 sec | Forever |
| All | 19013 / 19012 / 9421 | Major Healthstone | from a warlock | Era (19013 also Forever) |

- Source: Wowhead tooltips, e.g. [item 5140 Era](https://nether.wowhead.com/tooltip/item/5140?dataEnv=4&locale=0), [item 21177 Forever](https://nether.wowhead.com/tooltip/item/21177?dataEnv=16&locale=0) (replace the ID).
- The Forever addon table lists poisons generically ("Instant Poison", "Deadly Poison"...) under the rank-VI/V item IDs and keeps full rank ladders: Instant 8928, 8927, 8926, 6950, 6949, 6947; Deadly 20844, 8985, 8984, 2893, 2892; Wound 10922, 10921, 10920, 10918; Crippling 3776, 3775; Mind-numbing 9186, 6951, 5237. — [CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua)
- A Forever-only "Rough Sharpening Stone" exists as item 287978 (spell 2828) alongside the Era ladder 12404, 7964, 2871, 2863, 2862. — [Buffomat AllConsumesEnchantments.lua](https://raw.githubusercontent.com/kvakvs-plays/Buffomat/HEAD/Src/Knowledge/AllConsumesEnchantments.lua); [Wowhead Forever item 287978](https://nether.wowhead.com/tooltip/item/287978?dataEnv=16&locale=0)

### Inferences
- Suggested checklist counts are a UI decision; typical Era raid habits (unsourced): 20 Flash Powder, 2-3 stacks of each poison in use, 5+ Ankhs, 2-4 stacks of Symbol of Kings, 1 stack of Wild Thornroot, 2,000+ rounds of ammo, 1-2 stacks of pet food.
- Ammo: the ammo item text contains no spell link, so damage values were not captured; "Doomshot" resolves by name but its stats and whether it is a raid-usable arrow were not confirmed. Do not rank ammo in data without checking.
- Warrior and bear have no class reagents; their checklist is consumables only.

### Gaps
- Ammo DPS values and the best-in-slot arrow/bullet per tier were not captured.
- Whether WoW Forever still uses ammunition, reagents for Vanish/Blind, Symbol of Kings or pet feeding was not confirmed (items exist in its database, which is not proof of use).
- Pet food by family (meat, fish, fruit, fungus, bread, cheese) was not enumerated; only one example ID is verified.

---

## ID verification status

### Takeaway
All 150+ item IDs and their use-spell IDs in this note were machine-checked against Wowhead (Era env 4; Forever env 16 for the subset marked). The unverified pieces are enchant IDs per poison rank, Forever Well Fed aura IDs, and anything described as "from researcher knowledge".

### Cited Findings
- Verified Era item -> spell pairs: every row of the master tables (flasks, elixirs, jujus, Blasted Lands, Zanza, food, alcohol, stones, oils, poisons, potions, runes, explosives). — [Wowhead tooltip endpoint, Era](https://nether.wowhead.com/tooltip/item/13452?dataEnv=4&locale=0)
- Verified Forever item -> spell pairs: all 24 new items in the Forever section and about 100 Era IDs re-read under env 16. — [Wowhead tooltip endpoint, Forever](https://nether.wowhead.com/tooltip/item/250351?dataEnv=16&locale=0)
- Era quirks worth encoding: Elixir of Giants' aura is named "Elixir of the Giants" (11405); Superior Defense's aura is "Greater Armor" (11348); Fortitude's is "Health II" (3593); Blasted Lands auras are "Rage of Ages" / "Strike of the Scorpok" / "Spirit of Boar"; Limited Invulnerability's is "Invulnerability" (3169); Oil of Immolation's is "Fire Shield" (11350); Major Troll's Blood's is "Regeneration" (24361). Match by spell ID, never by item name. — [Wowhead spell tooltips](https://nether.wowhead.com/tooltip/spell/11348?dataEnv=4&locale=0)
- Items with no aura (instant effects; track by bag count/cooldown only): Major Healing 17534, Major Mana 17531, Dark Rune 27869, Demonic Rune 16666, Whipper Root Tuber 15700, Healthstone 23477, Thistle Tea 9512, Goblin Sapper Charge 13241, Dense Dynamite 23063, Elixir of Poison Resistance 26677, Purification Potion 17550. — [Wowhead tooltips](https://nether.wowhead.com/tooltip/item/13446?dataEnv=4&locale=0)
- Addon cross-check: buff IDs in ZacConsumableBars' Era and Forever tables agree with every Wowhead value compared (17626, 17538, 11405, 17537, 11348, 24361, 11371, 17528, 17540, 3169, 6615, 24364, 16329, 16323, 17038, 10667, 10669, 5665, 11350, 18125, 24799, 25661, 25804, 22789, 24382-24383, 24417, 1293740-1293743, 1250986, 1250985, 1250918, 1250920, 1250931, 1251940, 1251938, 1252559). — [CB_Data_Forever.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data_Forever.lua); [CB_Data.lua](https://raw.githubusercontent.com/Zac175/ZacConsumableBars/HEAD/Bars/Data/CB_Data.lua)

### Inferences
- The Wowhead tooltip endpoint with `dataEnv=16` is a practical way to validate any future Forever ID list from a script (no browser needed), and `dataEnv=4` for Era.
- ZacConsumableBars is a single community addon (its Forever table says it was generated from a "checked catalogue" with per-row confidence notes that are not in the public repo); treat its clash groups as a good starting point rather than ground truth.

### Gaps
- Flagged as not verified: per-rank poison enchant IDs; Dense Weightstone enchant 1703 (one source); Forever Well Fed aura IDs; Sagefish Delight aura value; ammo stats; all Season of Discovery item names; all per-spec role tags; every encounter association.
- Hosts that must be added to the session network allowlist to close the guide gaps: www.method.gg, www.icy-veins.com, rankedboost.com, lfcarry.com, www.theclick.gg, metaforge.app, warcraft.wiki.gg, www.warcrafttavern.com, wago.tools, npc6388.github.io. Wowhead guide bodies would need a browser-rendered fetch.
