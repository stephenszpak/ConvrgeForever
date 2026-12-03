# Physical DPS and tank raid consumables in WoW Forever, re-checked against guide text (3 December 2026)

Method and evidence (read this first):
- **Read in full (guide body text extracted from HTML):** Method.gg WoW Forever "Enchants & Consumables" pages for Fury, Arms, Protection Warrior; Assassination, Combat, Subtlety Rogue; Beast Mastery, Marksmanship, Survival Hunter; Feral DPS and Feral Tank Druid; Enhancement Shaman; Retribution and Protection Paladin; Method's "List of all consumables and enchants"; RankedBoost's Forever consumables page; two Blizzard forum threads (player posts, no Blue post); wowforeverguides.com class and raid pages.
- **Item links in Method pages** were read from the page's own Wowhead `item=` links, then every ID named below was re-checked on `https://nether.wowhead.com/tooltip/item/<id>?dataEnv=16&locale=0`.
- **DB2 checks**: wago.tools tables `SpellCategories`, `SpellCooldowns`, `ItemEffect`, `SpellCategory` for Forever build 1.60.1.71139 (CSV endpoint, e.g. `https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter[SpellID]=exact:17528`).
- **Could not read:** every Wowhead Forever guide body (curl gets HTTP 403; WebFetch returns only the page chrome, "Updated: 2026/10/29, Patch 1.60.1", no consumable text); warcraft.wiki.gg (403 to curl, DNS-blocked for WebFetch); bittsguides.com (no connection); Icy Veins (skipped as instructed). No Blizzard news post or Blue forum post on elixir stacking was found.
- Guide dates: Method warrior/rogue pages "Last Updated: 30th Nov, 2026" (Assassination 1 Dec), hunters 29 Nov, Feral DPS 2 Dec, Feral Tank 1 Dec, Enhancement 3 Dec, Retribution **9 Nov**, Protection Paladin 1 Dec, all "Patch 1.60.1". RankedBoost "Checked Nov 10, 2026". Method's list page says it "was written based on the WoW Forever Beta".
- Every Method class page carries a hedge: e.g. Fury: "Due to obfuscation and datamining, we don't know every consumable in the game yet, or even which ones will be available at the start of the game"; Rogue: "Consumables will be verified and updated as WoW Forever progresses"; Enhancement: "Work in Progress". These are pre-raid theory lists.

---

## What does each guide list per spec, and where do guides disagree?

### Takeaway
Only two sources give per-spec Forever lists: Method (per spec, short, sometimes thin) and RankedBoost (per role). They agree on the core (Mongoose / Grizzly, Major Frenzy Potion, Mightfish Steak / Sunscale Salmon or Grilled Squid, Elemental or Dense stones, Phalanx + Turtle Stew for tanks), but **Method picks Natural flasks (Precision for warriors and paladins, Accuracy for rogues, Aggression for hunters and cats) where the earlier report defaulted to Titans**, Method lists **Mighty Rage (not Frenzy) for Fury/Arms**, **Stoneshield (not Titans/Phalanx) is Method's only Prot Warrior potion**, and Method's paladin pages lean on spell power (Brilliant Wizard Oil, Baked Salmon, Spellblasting Potion, Supreme Power) rather than the earlier report's strength kit.

### Cited Findings

Per-spec table. "Earlier" = the row in `reports/WoW Forever raid consumables.md`, section "Physical damage dealers and tanks". Agreement codes: **A** agrees, **D** disagrees, **+** guide adds something the earlier row lacks, **–** earlier row has something no guide lists.

**Warrior, Fury and Arms** (Method's Arms page is word-for-word the Fury page)
- Method: "[Dense Weightstone 12643] or [Dense Sharpening Stone 12404]: these now stack with Windfury Totem, so we can use them regardless of faction." "[Mighty Rage Potion 13442]: our combat potion of choice." "[Flask Of Natural Precision 274275]: our Flask of choice." "[Mightfish Steak 13934]: a strong food option." No elixir listed at all. — [Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables), [Method Arms](https://www.method.gg/wow-forever/class-guides/arms-warrior/enchants-and-consumables)
- RankedBoost "Strength melee" (stated "For Warriors, Paladins and Enhancement Shamans"): Flask of the Titans, Elixir of the Grizzly, Distilled Firewater, Smoked Desert Dumplings, Elemental Sharpening Stone; carry Major Frenzy Potion and Mighty Rage Potion. "Elixir of the Mongoose also gives +2% crit, but two crit elixirs may not both count, so drink it instead of the Grizzly, not with it. Carry Major Frenzy Potion for burst and Mighty Rage Potion if you fight with Rage." — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (13510 optional / 274274 or 274275; Grizzly + Mongoose; Juju Power or 9206; Juju Might or 246948; 13934/13932, 250071, 13928; 18262 or 12404/12643; 250943 or 13442; 13446):
  - Flask: **A/D**. Method picks Natural Precision (in the earlier row as an option); RankedBoost picks Titans. Neither picks Natural Aggression for warriors.
  - Elixirs: **D on Grizzly + Mongoose together** (RankedBoost says drink one or the other); Method lists none. Juju Power / Juju Might: **–** (no guide lists Jujus for warriors; RankedBoost says their source is unconfirmed). Distilled Firewater: **A** (RankedBoost).
  - Food: **A** (Method Mightfish Steak 13934). RankedBoost picks Smoked Desert Dumplings 20452 (+20 Str) — not in the earlier row by that ID (earlier had the equivalent 250071).
  - Weapon: **A**, plus the Method claim that stones now stack with Windfury Totem (**+**).
  - Potion: **A**, but Method's first choice is Mighty Rage, not Frenzy.

**Warrior, Protection**
- Method: Dense Weightstone / Dense Sharpening Stone (same Windfury line); "[Greater Stoneshield Potion 13455]: our combat potion of choice." "[Flask Of Natural Precision 274275]: our Flask of choice." "[Savory Turtle Stew 250068]: a strong food option." No elixirs. — [Method Prot Warrior](https://www.method.gg/wow-forever/class-guides/protection-warrior/enchants-and-consumables)
- RankedBoost "Tank": Flask of the Titans, Elixir of the Phalanx, Major Troll's Blood Elixir, Elixir of Brute Force, Savory Turtle Stew; carry Greater Stoneshield Potion and Greater Fire Protection Potion. "Elixir of Greater Fortitude gives the same +400 health as the Phalanx without the armor, so use it only when you have no Phalanx… On fights that are mostly magic, Flask of Chromatic Resistance can replace the Titans." — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (13510; Phalanx or 13445 + 250335; Grizzly + Mongoose for threat; 250068; 18262 or 12404; 13455, 13442, 13446, 3387):
  - Flask: **D** with Method (Natural Precision, not Titans); **A** with RankedBoost.
  - Elixirs: Phalanx **A** (RankedBoost). **+** Major Troll's Blood 20004 and Elixir of Brute Force 13453 (RankedBoost). Grizzly/Mongoose for threat: not in either guide's tank list (**–**, but Method Feral Tank includes Mongoose, see below).
  - Food 250068 **A** (both). Weapon: Dense stones **A** (Method); Elemental stone not named for prot warrior.
  - Potions: Stoneshield **A** (both). **+** Greater Fire Protection Potion (RankedBoost). Mighty Rage / LIP: **–** in guide text.

**Rogue (Method uses one identical table for Assassination, Combat and Subtlety)**
- Method: Flask = Flask Of Natural Accuracy 274273; Elixir = Elixir Of The Mongoose 13452; Potion = Major Frenzy Potion 250943; Food = Grilled Squid 13928; Misc = Thistle Tea 7676; Weapon Buffs = "Deadly Poison & Instant Poison" (links point to rank I items 2892 and 6947, which read as generic names). "[Elemental Sharpening Stone 18262] can and should also be applied to your weapons in addition to Poisons." General: Heavy Runecloth Bandage 14530 ("a vital defensive consumable"), Major Healing Potion 13446 ("the best available healing potion… use in tandem with" the bandage). — [Method Combat](https://www.method.gg/wow-forever/class-guides/combat-rogue/enchants-and-consumables), [Assassination](https://www.method.gg/wow-forever/class-guides/assassination-rogue/enchants-and-consumables), [Subtlety](https://www.method.gg/wow-forever/class-guides/subtlety-rogue/enchants-and-consumables)
- RankedBoost "Agility melee" ("For Rogues and Feral Druids"): Flask of the Titans, Elixir of the Mongoose, Distilled Firewater, Swiftstrike Steak, Elemental Sharpening Stone; carry Major Frenzy Potion. "Elixir of Ferocity raises Strength and Agility, so it replaces the Mongoose for Agility users and the Grizzly for Strength users, never drunk with either." — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (as Fury flask; Mongoose; Ferocity or Cunning; 12460 or 246948; 250072, 13928, 13934; 8928 Instant VI, 20844 Deadly V; 250943, 7676, 13446):
  - Flask: **+/D** Method names Natural Accuracy (earlier "as Fury" implied Titans/Aggression/Precision). RankedBoost: Titans.
  - Elixirs: Mongoose **A**. Ferocity/Cunning alongside Mongoose: **D** (RankedBoost: Ferocity replaces Mongoose; Cunning "raises the same stat as Mongoose, so drink one"). Distilled Firewater **A** (RankedBoost).
  - Food: Grilled Squid **A** (Method's only pick); Swiftstrike **A** (RankedBoost).
  - Weapon: poisons **A**; **+** Elemental Sharpening Stone *on top of* poisons (Method: "in addition to Poisons"), which the earlier row did not have.
  - Potion/misc: 250943, 7676, 13446 **A**; **+** Heavy Runecloth Bandage 14530.

**Hunter (Method: identical tables for BM and MM; Survival differs only in the alternative flask)**
- Method BM/MM: Flask best Flask of Natural Aggression 274274, alternative Flask of Natural Accuracy 274273; Elixir best Elixir Of Cunning 250328, alternative Elixir Of The Mongoose 13452; Food best Poached Sunscale Salmon 13932, alternative Mightfish Steak 13934; Potion best Major Frenzy Potion 250943, alternative Potion Of Beast Slaying 250955. Survival: same, but alternative flask Flask of Natural Precision 274275. No mana oil, rune, mana potion or ammo advice on these pages. — [Method MM](https://www.method.gg/wow-forever/class-guides/marksmanship-hunter/enchants-and-consumables), [BM](https://www.method.gg/wow-forever/class-guides/beast-mastery-hunter/enchants-and-consumables), [Survival](https://www.method.gg/wow-forever/class-guides/survival-hunter/enchants-and-consumables)
- RankedBoost "Hunter": Flask of the Titans, Elixir of the Mongoose, Swiftstrike Steak; carry Major Frenzy Potion and Major Mana Potion. "Elixir of Cunning adds Agility and Intellect, but it raises the same stat as Mongoose, so drink one of the two. Major Frenzy Potion adds ranged attack power too, and Major Mana Potion keeps your shots going." — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (as Fury; 274273 for hit; 13452 or 250328; 12460; 250341 Greater Mageblood; 250072, 13928, 13934; 20748/20747 mana oil; 250943, 13444, runes):
  - Flask: **D** — Method's best is Natural Aggression (crit), Accuracy is the alternative; RankedBoost Titans.
  - Elixir: Cunning vs Mongoose **A** (earlier offered either; Method prefers Cunning, RankedBoost Mongoose and says one or the other). Juju Might, Greater Mageblood: **–** (no guide).
  - Food: **D/+** Method's best is Poached Sunscale Salmon 13932 (+40 AP), not in the earlier hunter row; Mightfish 13934 **A**. Swiftstrike **A** (RankedBoost).
  - Weapon: mana oil **–** (no guide).
  - Potion: 250943 **A**; **+** Potion of Beast Slaying 250955 (Method alternative); 13444 **A** (RankedBoost); runes **–**.

**Druid, Feral cat** (Method "Feral DPS Druid", 2 Dec; table "BiS / Alternatively")
- Method intro: "In WoW Forever, consumables can be used for every stat as long as it doesn't override a stronger buff." Table: Food Steaming Stag Steak 250071 or Swiftstrike Steak 250072 (alt Poached Sunscale Salmon 13932); Weapon Dense Sharpening Stone / Dense Weightstone (alt Frost Oil 3829, Shadow Oil 3824); Strength Elixir of the Grizzly 250351 (alt "Elixir Of Ferocity, Elixir Of Greater Strength"); Agility Elixir of the Mongoose 13452 (alt Elixir of Cunning 250328); Intellect Elixir of the Owl 250337; Spirit Elixir of the Whale 250348; Attack Power "Juju Might" (alt Winterfall Firewater 12820, Distilled Firewater); Stamina Elixir of Fortitude 250334; Health regeneration Major Troll's Blood Elixir 20004; Flask Natural Aggression 274274 (alt Flask of the Titans 13510, Natural Precision 274275); Engineering Goblin Sapper Charge 10646 (alt Ez-Thro Dynamite 6714); Combat potion Mighty Rage Potion 13442 (alt Major Frenzy Potion 250943); Manual Crowd Pummeler 9449; Mana Dark Rune 20520, Demonic Rune 12662, Major Mana Potion 13444; Energy Thistle Tea 7676; Blasted Lands Ground Scorpok Assay 8412 / R.O.I.D.S. 8410; "Dragonbreath Chili 12217 Amplifier": Greater Arcane Elixir 13454 and a link labelled "Recipe: Elixir Of Greater Firepower" that points to item 21547 (now "Recipe: Elixir of Holy Power" in Forever); Physical damage Bogling Root 5206. — [Method Feral DPS](https://www.method.gg/wow-forever/class-guides/feral-dps-druid/enchants-and-consumables)
- RankedBoost puts Feral in "Agility melee" (Titans, Mongoose, Distilled Firewater, Swiftstrike Steak, Elemental stone, Major Frenzy). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (as Fury; 250351, 13452; 12451 or 9206; 12460 or 246948; 250071, 13934, 13928; 18262; 13444 and runes; 13442 usable):
  - Grizzly + Mongoose **A** with Method (Method lists both, in different stat rows); **D** with RankedBoost (one crit elixir). Juju Might / firewater **A**. Juju Power: **–** (Method's strength row has no Juju Power).
  - Flask: **+** Natural Aggression best.
  - Food: 250071 **A**; **+** 250072; 13932 instead of 13934.
  - Weapon: **D** — Method picks Dense stones / Frost or Shadow Oil, not Elemental Sharpening Stone (RankedBoost does pick Elemental).
  - Potions: Mighty Rage first, Frenzy alternative (**A**, order reversed). Runes and Major Mana **A**. **+** Thistle Tea (Forever tooltip says "Classes: Rogue, Druid", see IDs), Manual Crowd Pummeler, sappers, Blasted Lands, Owl, Whale, Elixir of Fortitude, Troll's Blood, Dragonbreath Chili, Bogling Root.
  - Note: Method's "Mana Potions work in Cat, Bear and Dire Bear Form" comes from a separate source: "Mana Potions work in Cat, Bear and Dire Bear Form, so a Mana refill no longer needs a shift" (Blizzard 8 Oct beta notes as quoted). — [wowforeverguides Feral](https://wowforeverguides.com/classes/druid/feral-combat)

**Druid, Feral bear** (Method "Feral Tank Druid", 1 Dec; ranked list with "Est. EP")
- Method, in rank order with EP: 1 Greater Stoneshield 13455 (895); 2 Flask of the Titans 13510 (472); 3 Elixir of the Phalanx 250329 (387); 4 Major Healthstone 9421 (268); 5 Elixir of the Mongoose 13452 (193); 6 Lung Juice Cocktail 8411 (130); 7 Savory Turtle Stew 250068 (105); 8 Rumsey Rum Black Label 21151 (77); 9 Juju Power 12451 (65); 10 Gift of Arthas (58); 11 Dense Weightstone 12643 (44); 12 Juju Might 12460 (39); 13 Dragonbreath Chili 12217* (16); 14 Greater Arcane Elixir 13454 (6); 15 Elixir of Minor Force 247755 (6); 16 Sapper 10646 + Dark Bomb 260817 (4); 17 Elixir of Fire Power (2). No prose explains the EP basis. — [Method Feral Tank](https://www.method.gg/wow-forever/class-guides/feral-tank-druid/enchants-and-consumables)
- vs earlier row (13510; Phalanx; Grizzly + Mongoose for threat; 250068; 18262; 13442, 13455, 13446): Titans, Phalanx, Turtle Stew, Stoneshield, Mongoose **A**. Grizzly **–** (not in the bear list). Elemental stone **D** (Method uses Dense Weightstone). Mighty Rage **–** (not listed for bear). **+** Healthstone, Lung Juice, Rumsey, Juju Power/Might, Gift of Arthas, Dragonbreath Chili, sappers/EZ-Thro Dark Bomb. No Natural flask for bear on Method.

**Shaman, Enhancement** (Method, 3 Dec)
- Method: "Flasks: Flask Of Supreme Power 13512. Elixirs: Elixir Of The Grizzly 250351, Elixir Of The Mongoose 13452, Elixir Of Greater Strength, Elixir Of Ferocity 250350. Potions: Major Spellblasting Potion 250937, Major Frenzy Potion 250943. Food: Mightfish Steak 13934. Work in Progress: These consumables will become verified and updated as WoW: Forever progresses." No weapon enhancement listed. — [Method Enhancement](https://www.method.gg/wow-forever/class-guides/enhancement-shaman/enchants-and-consumables)
- RankedBoost puts Enhancement in "Strength melee" (Titans, Grizzly, Distilled Firewater, Dumplings, Elemental stone, Frenzy + Mighty Rage "if you fight with Rage"). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (as Fury; 250351, 13452; 12451 or 9206; 12460 or 246948; 250341; 250071, 13934; own imbue; 13444, runes):
  - Flask: **D** — Method picks Flask of Supreme Power (spell damage), not Titans or a Natural flask.
  - Elixirs: Grizzly, Mongoose, Greater Strength 9206 **A**; **+** Ferocity. Juju/firewater, Greater Mageblood **–**.
  - Food 13934 **A**. Weapon: Method silent; imbue row unconfirmed by any guide.
  - Potions: 250943 **A**; **+** Major Spellblasting 250937; Major Mana / runes **–**.

**Paladin, Retribution** (Method, last updated **9 Nov**, the oldest page read)
- Method: Flask — "if the Vanilla Flask Of Supreme Power remains in the game, this is a pure damage upgrade due to our Spell Power scaling. If not… we'd opt into Flask Of Natural Precision 274275 for the +5% Expertise". Elixirs ("will get updated as soon as we find out if these new Elixirs stack with Elixir of Mongoose or not"): Grizzly 250351, Greater Arcane Elixir 13454, Elixir Of Holy Power 21546, Mongoose 13452, Owl 250337, Sages 250338, Juju Might 12460 > Winterfall Firewater 12820, Greater Mageblood 250341. Weapon: "The best weapon imbuement is Brilliant Wizard Oil 20749… In WoW: Forever, weapon imbuements also stack with Windfury Totem". Food: "Baked Salmon 13935 or any other food that gives the equivalent Spell Power", plus Dragonbreath Chili 12217. Potions: "Major Spellblasting Potion 250937 for Spell Power and Major Frenzy Potion 250943. Spell Power Holy Shock Paladins will focus on the former while Deep Retribution DPS will focus on the latter"; Major Mana Potion 13444; Free Action Potion 5634 situational. Misc: Dark Rune 20520 / Demonic Rune 12662, "they share a cooldown with Major Healthstones". — [Method Retribution](https://www.method.gg/wow-forever/class-guides/retribution-paladin/enchants-and-consumables)
- RankedBoost puts Paladins in "Strength melee" (Titans, Grizzly, Distilled Firewater, Dumplings, Elemental stone, Frenzy). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- vs earlier row (as Fury; 250351; 12451 or 9206; 12460 or 246948; 250341; 250071, 13934; 18262 or Dense; 13444, runes):
  - Flask: **D** — Supreme Power or Natural Precision (Method), Titans (RankedBoost).
  - Elixirs: Grizzly, Juju Might > Firewater, Greater Mageblood **A**; **+** a spell-power set (Greater Arcane, Holy Power 21546, Owl, Sages). Juju Power / Greater Strength **–**.
  - Weapon: **D** — Method's best is Brilliant Wizard Oil 20749, not a sharpening stone (RankedBoost: Elemental stone).
  - Food: **D** — Method picks Baked Salmon 13935 (+28 spell damage) + Dragonbreath Chili; RankedBoost Dumplings.
  - Potions: Frenzy, 13444, runes **A**; **+** Spellblasting 250937, Free Action 5634.

**Paladin, Protection** (Method, 1 Dec)
- Method: Flask — "currently, Flask Of Supreme Power 13512 and Flask Of The Titans 13510 are our best options… Once we gain access to the new raid flasks, Flask Of Natural Precision 274275 for the Expertise and Stamina Increase will rise in use. This flask would take precedence over Flask Of The Titans since Stamina benefits from buffs such as Blessing Of Kings". Elixirs: "Elixir Of Ferocity 250350 / Elixir Of The Grizzly 250351, Greater Arcane Elixir 13454, Elixir Of Holy Power 21546, Elixir Of The Mongoose 13452, Elixir Of The Owl 250337, Elixir Of Sages 250338, Elixir Of The Phalanx 250329, Elixir Of Greater Defense 13445 (unsure if this stacks with Phalanx or not), Gift Of Arthas 9088, Juju Might 12460 > Winterfall Firewater 12820, Greater Mageblood Elixir 250341". Weapon: Frost Oil 3829 ("the most in single target damage"), Shadow Oil 3824, Wizard Oil 20750 ("an overall buff to everything, including our AoE"). Food: "Baked Salmon 13935 for threat, or Savory Turtle Stew 250068 for Stamina", plus Rumsey Rum Black Label 21151 and Dragonbreath Chili 12217 ("Always consume Dragonbreath Chili after any other food buff; doing it the other way will remove the Dragonbreath Chili food buff"). Potions: Major Spellblasting 250937 ("especially at the start of an encounter to help secure threat"), Greater Stoneshield 13455, Major Mana 13444, Major Healing 13446, Free Action 5634 ("all tanks will want to have on them"). Profession: Goblin Sapper Charge 10646, Advanced Target Dummy 4392. Misc: Dark/Demonic Rune, sharing cooldown with Major Healthstone. — [Method Prot Paladin](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)
- vs earlier row (13510; 250329 Phalanx; 13454; 250341; 250068; 20750 or 20749; 13444, 13455, 5634): Titans, Phalanx, Greater Arcane, Greater Mageblood, Turtle Stew, Wizard Oil 20750, 13444, 13455, 5634 **A**. **+** Supreme Power, Natural Precision, Grizzly/Ferocity/Mongoose/Owl/Sages/Holy Power, Greater Defense 13445, Gift of Arthas, Juju Might, Frost/Shadow Oil, Baked Salmon, Rumsey, Dragonbreath Chili, Spellblasting, Major Healing, Sapper, Advanced Target Dummy, runes. Brilliant Wizard Oil 20749 for prot: not on the prot page (it is Method's Ret pick).

Other Forever-specific advice found
- Natural flasks: Method's list says the Natural flasks give "60 Stamina and 5% Hit Chance / 5% reduced chance to be dodged or parried / 4% Critical Strike Chance / 5% Haste while in Mount Hyjal, Hyjal Summit and the Barrow Deeps" — **contradicted** by Wowhead's Forever tooltips (+30 Stamina, 2%). — [Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever); [Wowhead 274275](https://nether.wowhead.com/tooltip/item/274275?dataEnv=16&locale=0). Method's Ret/Prot pages also say "+5% Expertise" for Precision.
- RankedBoost: "Their +30 Stamina works everywhere, but the 2% bonus only counts in Mount Hyjal, Hyjal Summit and the Barrow Deeps. Anywhere else, Flask of the Titans or Flask of Supreme Power is the stronger flask." Level 55 needed for Natural flasks; availability "Not confirmed". — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Windfury: Method (warriors) says Dense stones "now stack with Windfury Totem, so we can use them regardless of faction"; Method (paladins) "weapon imbuements also stack with Windfury Totem". Players on Blizzard's forum say the same of rogues ("They can stack poisons, windfury, sharpening stone etc."). — [Method Fury](https://www.method.gg/wow-forever/class-guides/fury-warrior/enchants-and-consumables), [forum](https://us.forums.blizzard.com/en/wow/t/do-rogues-go-crazy-with-more-energy-regen/2397558)
- Steaming Stag Steak 250071 appears only in Method's Feral DPS list; Swiftstrike Steak 250072 in Method Feral DPS and RankedBoost (Agility melee, Hunter); Savory Turtle Stew 250068 in Method Prot Warrior, Prot Paladin, Feral Tank and RankedBoost Tank. Distilled Firewater 246948: RankedBoost (Strength and Agility melee) and Method Feral DPS (alternative). Major Frenzy Potion: every Method DPS page except Fury/Arms (and as Feral alternative), and RankedBoost.

### Inferences
- Method's warrior and rogue pages are minimum lists (one item per slot), not full kits. Where Method is silent (warrior elixirs, enhancement weapon), the earlier row is not contradicted, only unsupported.
- Natural flasks are the Method default for DPS and even tanks in Hyjal/Barrow Deeps; a tracker's profile for those two raids should accept Natural flasks as first choice, and Titans (or Supreme Power for Enhancement/paladins per Method) for Onyxia's Lair, matching RankedBoost's rule.
- For paladins the strength-centred earlier row is one of two valid builds; Method splits Retribution into "Spell Power Holy Shock" vs "Deep Retribution". Lists should carry both.

### Gaps
- No Wowhead Forever guide body could be read (403 / JS-rendered); Icy Veins not tried; warcraft.wiki.gg blocked. So Wowhead's per-spec picks are unknown.
- Method has no Forever "tank shaman" page (the wowforeverguides `/classes/shaman/tanking` page was not mined for consumables, it showed no consumable list).
- No guide gives ammo, poison rank, or hunter mana-oil advice for Forever.
- RankedBoost's role lists say "using only consumables you can get today" as of 10 Nov; they may predate later item releases.

---

## What do guides or Blizzard say about elixir stacking?

### Takeaway
There is **no battle/guardian system and flasks stack with elixirs** (Method, RankedBoost, players). Same-stat elixirs are believed not to stack; how "+2% crit" components interact is **disputed**: RankedBoost says take one crit elixir, Method's Prot Paladin page says all stat parts stack but the crit counts once, Method Ret says unknown. No Blizzard statement was found.

### Cited Findings
- Method list: "Previously in WoW You could only have 1 Battle Elixir and 1 Guardian Elixir active at the same time, but you couldn't have an Elixir and a Flask active at the same time. in WoW Forever this seems to have changed with Flasks now stacking alongside Elixirs. Elixirs do not persist through death". **This corrects the earlier report**, which cited this page as saying "1 Battle + 1 Guardian, no elixir with a flask". — [Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)
- RankedBoost stacking table: Flasks 1 at once, stacks with "Elixirs, food and a weapon oil or stone" (Confirmed); Elixirs "Several, with no Battle or Guardian slots" (Confirmed); "Two elixirs for one stat… 1 per stat… New elixirs such as Elixir of the Grizzly and Elixir of Cunning follow the same advice: one per stat" — labelled "Original rule / Not confirmed for WoW Forever"; Firewater: "Winterfall Firewater and Distilled Firewater are the same buff" (Confirmed); Jujus: do not stack with "an elixir for the same stat, such as Juju Power with Elixir of Greater Strength or Juju Might with Winterfall Firewater" (Original rule, not confirmed for Forever). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- RankedBoost per-item stacking notes (all "Not confirmed"): Grizzly — "Same stat as Elixir of Greater Strength, Elixir of Brute Force and 1 more: use one"; Mongoose — "Same stat as Elixir of Greater Agility and Elixir of Cunning: use one"; Ferocity — "Same stat as Elixir of Greater Strength, Elixir of Brute Force and 1 more: use one… Also raises Agility, so do not drink it with an Agility elixir such as Elixir of the Mongoose"; Phalanx — "Same stat as Elixir of Greater Defense: use one"; Elixir of Greater Defense — "Same stat as Elixir of the Phalanx: use one"; **Elixir of Greater Fortitude: no stacking note** (but the tank note says use it "only when you have no Phalanx"). Strength melee note: "two crit elixirs may not both count, so drink [Mongoose] instead of the Grizzly". — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Method Prot Paladin: "you can stack as many Elixirs and consumables as possible, so long as they're not of the same stat… [Mongoose and Owl] give different primary stats… However, both give 2% Critical Strike Chance. Elixirs like these will provide you the primary stat, but will not stack the Critical Strike Chance increase. So you can rock every single new Elixir for an increase of stats, but you'll stay only at +2% Crit from them, versus 8." Also "Elixir Of Greater Defense (unsure if this stacks with Phalanx or not)". — [Method Prot Paladin](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)
- Method Ret (9 Nov, older): Mongoose and Owl "may stack since they're different stat elixirs, but they might not since both give Crit"; "can't have both Winterfall Firewater and Juju Might since they both give Attack Power". — [Method Ret](https://www.method.gg/wow-forever/class-guides/retribution-paladin/enchants-and-consumables)
- Method Feral DPS lists Grizzly (Strength row) and Mongoose (Agility row) as separate BiS rows, implying both are drunk; "consumables can be used for every stat as long as it doesn't override a stronger buff." — [Method Feral DPS](https://www.method.gg/wow-forever/class-guides/feral-dps-druid/enchants-and-consumables)
- Blizzard forum (players, no Blue reply), 28 Oct: "The guardian/battle elixir thing doesn't exist in wow forever. You can use as many elixirs as you want, with some caveats: Some don't stack, like agility and mongoose elixirs. Flasks are still limited to one active only." Another: "As many as you want as long as you don't have a more powerful effect active like Arcane Intellect overriding Elixir of Wisdom." — [forum thread](https://us.forums.blizzard.com/en/wow/t/how-many-alchemy-buffs-are-allowed/2395152)
- Blizzard forum, 16 Nov: "Elixir of Greater Intellect does not stack with Arcane Intellect"; reply: "Totems do not count as an actual buff… Totems still stack with elixirs and class buffs." — [forum thread](https://us.forums.blizzard.com/en/wow/t/alchemy-elixir-vs-class-buffs/2418191)
- A player post calls Forever "all of the elixirs/flasks stacking infinitely". — [forum](https://us.forums.blizzard.com/en/wow/t/temporary-economy-holds-for-rmt/2381433)
- Forever DB2 has no stacking-group data for these auras in the tables read: the elixir auras 1250986 (Grizzly), 17538 (Mongoose), 1250920 (Phalanx) have no `SpellCategories` row. — [wago.tools SpellCategories](https://wago.tools/db2/SpellCategories?build=1.60.1.71139)

### Inferences
- Safe tracker rule: one flask; any number of elixirs; treat each aura independently; flag (not block) known same-stat pairs: Grizzly vs Greater Strength / Brute Force / Juju Power / Ferocity; Mongoose vs Greater Agility / Cunning / Ferocity; Phalanx vs Greater Defense; Juju Might vs firewaters (proven same aura only for Winterfall/Distilled).
- Grizzly + Mongoose: both guides hedge; Method Feral and Method Prot Paladin (stats stack, crit once) imply drinking both still gains +25 Str and +25 Agi, so a tracker should not mark the pair as wrong.
- Elixir of Greater Fortitude vs Phalanx: both give "+400 max health"; likely same-family, but no source says so.

### Gaps
- No Blizzard (Blue) statement on elixir stacking was found in forum search or news; server-side spell-group data is not in DB2, so it cannot be data-mined from wago.tools.
- Whether elixir stats are overridden by class buffs other than Arcane Intellect (Mark of the Wild, Kings, Strength of Earth) is player-reported only.

---

## Does Major Frenzy Potion share the potion cooldown? Are Jujus, Blasted Lands buffs, runes, Elemental Sharpening Stone obtainable?

### Takeaway
**Yes, Major Frenzy shares the 2-minute potion cooldown** — RankedBoost says so and Forever DB2 puts its spell in SpellCategory 4 "Item - Combat Consumable (Potion)", the same category as Mighty Rage, Stoneshield, Free Action, LIP, healing and protection potions. Runes and Healthstones (and, per DB2, **Thistle Tea**) share a separate 2-minute category. Jujus and Blasted Lands buffs: **availability unconfirmed** (records exist). Runes and Elemental Sharpening Stone are listed as available/used by guides, but no drop/recipe source was read.

### Cited Findings
- RankedBoost: Major Frenzy Potion "Shares the 2-minute potion cooldown with every other potion"; Potions row: does not stack with "Any other combat potion, including Major Frenzy Potion, Major Spellblasting Potion and Major Mender's Potion: they share one 2-minute cooldown" (Confirmed); "Healthstones, runes and Battle Standards… Each other: Major Healthstone, Demonic Rune, Dark Rune and the Battle Standards share their own 2-minute cooldown" (Confirmed). — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Forever DB2 (build 1.60.1.71139): spell 1251940 (Major Frenzy) `SpellCategories.Category = 4`, `SpellCooldowns.CategoryRecoveryTime = 120000`; its `ItemEffect` row has category -1 (falls back to the spell). Spells 1251938 (Superior Frenzy), 1252559 (Beast Slaying), 1251937 also Category 4 / 120000. `ItemEffect` gives SpellCategoryID 4 with CategoryCoolDownMSec 120000 for 17528 Mighty Rage, 17540 Greater Stoneshield, 17534 Major Healing, 6615 Free Action, 3169 Limited Invulnerability, 17543 Greater Fire Protection. SpellCategory 4 = "Item - Combat Consumable (Potion)". — [wago.tools SpellCategories 1251940](https://wago.tools/db2/SpellCategories/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:1251940), [SpellCooldowns](https://wago.tools/db2/SpellCooldowns/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:1251940), [ItemEffect 17528](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:17528), [SpellCategory 4](https://wago.tools/db2/SpellCategory/csv?build=1.60.1.71139&filter%5BID%5D=exact:4)
- Forever DB2: `ItemEffect` SpellCategoryID **1153** "Item - Combat Consumable (Non-Aggressive)", 120000 ms, for 27869 Dark Rune, 16666 Demonic Rune, 23477 Major Healthstone, 15700 Whipper Root Tuber, and **9512 Thistle Tea** (Thistle Tea also has its own 300000 ms cooldown). — [wago.tools ItemEffect 9512](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:9512), [SpellCategory 1153](https://wago.tools/db2/SpellCategory/csv?build=1.60.1.71139&filter%5BID%5D=exact:1153)
- Method Ret/Prot Paladin: Dark Rune and Demonic Rune "share a cooldown with Major Healthstones". — [Method Prot Paladin](https://www.method.gg/wow-forever/class-guides/protection-paladin/enchants-and-consumables)
- Forever DB2: Blasted Lands R.O.I.D.S. (10667) and Ground Scorpok Assay (10669) are SpellCategoryID 103 "Item - Epic" with 3,600,000 ms category cooldown (one shared 1-hour cooldown). Goblin Sapper Charge 13241: category 24 "Item - Combat Consumable (Aggressive)", 60 s. Juju Power/Might (16323/16329) and firewater (17038) have only their own 60 s cooldowns. — [wago.tools ItemEffect 10667](https://wago.tools/db2/ItemEffect/csv?build=1.60.1.71139&filter%5BSpellID%5D=exact:10667)
- RankedBoost on availability: "Jujus, Winterfall Firewater and Blasted Lands buffs such as R.O.I.D.S. still exist in WoW Forever with their original values. How to get them is not confirmed, so do not plan around them… Distilled Firewater is a new Alchemy craft"; Blasted Lands: "All five share one 1-hour cooldown. Whether two can be active together is not known. Their availability in WoW Forever is not confirmed." Juju Power, Juju Might, Juju Guile, R.O.I.D.S., Ground Scorpok Assay are tagged "Not confirmed"; Demonic Rune, Dark Rune, Elemental Sharpening Stone, Mighty Rage, Major Frenzy are tagged "Available". — [RankedBoost](https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/)
- Method still lists Jujus (Feral DPS, Feral Tank, both paladins) and Blasted Lands buffs (Feral DPS, Lung Juice for Feral Tank) without commenting on availability; Method's list gives Elemental Sharpening Stone source "Blacksmith". — [Method Feral Tank](https://www.method.gg/wow-forever/class-guides/feral-tank-druid/enchants-and-consumables), [Method list](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever)
- Mighty Rage Potion is "Strength melee / Tanks", Available (RankedBoost); Forever tooltip "Classes: Warrior, Druid" (earlier note). Thistle Tea Forever tooltip: "Classes: Rogue, Druid… Instantly restores 100 energy. (5 Min Cooldown)". — [Wowhead 7676](https://nether.wowhead.com/tooltip/item/7676?dataEnv=16&locale=0)
- Rogue poisons: "All Rogue Poisons and Blinding Powder are temporarily bind-on-pickup while Blizzard fixes a bug" (25 Nov hotfix, as quoted). — [wowforeverguides Combat](https://wowforeverguides.com/classes/rogue/combat)

### Inferences
- Tracker cooldown groups (Forever): `potion` = SpellCategory 4 (Frenzy, Mighty Rage, Stoneshield, Free Action, LIP, healing, protection, Beast Slaying, Spellblasting); `rune_hs` = 1153 (Dark/Demonic Rune, Healthstone, Whipper Root, Thistle Tea); `blasted` = 103; `explosive` = 24. A Feral cat drinking Thistle Tea therefore locks its runes, and vice versa (DB2 inference; no guide says so).
- Mighty Rage vs Major Frenzy is a real either/or every 2 minutes; Method warriors/cat pick Mighty Rage first, RankedBoost carries both.

### Gaps
- No Forever source names a drop or vendor for Jujus, Blasted Lands buffs, Dark/Demonic Runes; "Available" on RankedBoost has no stated basis.
- Elemental Sharpening Stone's Forever recipe source not read (only "Blacksmith" from Method).

---

## Item IDs for guide-recommended items missing from the earlier report (all checked on Wowhead Forever, dataEnv=16)

### Takeaway
Thirteen guide-named items were not in the earlier physical/tank tables; all resolve on Wowhead Forever. Two Method links point to unexpected IDs (rank-I poisons; a "Greater Firepower" recipe link that is now Holy Power).

### Cited Findings
| Item ID | Wowhead Forever name and effect | Named by |
|---|---|---|
| 250937 | Major Spellblasting Potion: +47 spell damage, 30 sec | Method Enh, Ret, Prot Pal |
| 13935 | Baked Salmon: Well Fed +28 Spell Damage, 15 min | Method Ret, Prot Pal |
| 12217 | Dragonbreath Chili: "Occasionally belch flame at enemies struck in melee for the next 10 min" (5% proc) | Method Feral DPS/Tank, Ret, Prot Pal |
| 4392 | Advanced Target Dummy: 15 sec dummy, 2 min cooldown | Method Prot Pal |
| 250348 | Elixir of the Whale: +25 Spirit, +2% crit, 30 min | Method Feral DPS |
| 250334 | Elixir of Fortitude: +200 max health, 30 min | Method Feral DPS |
| 6714 | Ez-Thro Dynamite: 51-69 fire, 1 min cooldown | Method Feral DPS |
| 5206 | Bogling Root: +1 physical damage, 10 min | Method Feral DPS |
| 247755 | Elixir of Minor Force: +1 physical damage, 30 min | Method Feral Tank |
| 260817 | EZ-Thro Dark Bomb: 225-675 fire + 4 sec stun, 1 min cooldown | Method Feral Tank |
| 8411 | Lung Juice Cocktail: +25 Stamina, 60 min, 1 hour cooldown, BoP | Method Feral Tank |
| 2892 / 6947 | Deadly Poison (rank I, 24 over 12 sec, 90 charges) / Instant Poison (rank I, 13-17, 60 charges), Classes: Rogue | Method Rogue (as generic poison links) |
| 21547 | Recipe: Elixir of Holy Power (Method labels it "Recipe: Elixir Of Greater Firepower") | Method Feral DPS |

Also re-confirmed on Wowhead Forever: 274273/274274/274275 (+30 Stamina, 2% in Mount Hyjal, Hyjal Summit, Barrow Deeps), 250351, 250350, 250329, 250943, 250071, 250072, 250068, 246948, 9206 (Elixir of Greater Strength, +25 Str 1 hr), 13453, 3829 (Frost Oil, 10% Frostbolt), 3824 (Shadow Oil, 15% Shadowbolt III), 20750, 20749, 21151, 9088, 20004, 9449, 7676, 250949, 250954. — [Wowhead tooltip endpoint, e.g. 250937](https://nether.wowhead.com/tooltip/item/250937?dataEnv=16&locale=0) (swap the ID)

### Inferences
- In a tracker, rogue poison checks should match the whole poison family by enchant ID (as the earlier report proposed), because Method's links name rank I items.
- Method's Feral "Elixir of Greater Firepower" recipe link is stale (Era data); treat Feral's "Dragonbreath Chili amplifier" row as low-confidence.

### Gaps
- Aura/enchant IDs for the newly added items (Baked Salmon Well Fed, Dragonbreath Chili aura, Spellblasting aura) were not read in this pass.
- "Elixir of Fire Power" and "Gift of Arthas" were named without links on the Feral Tank page; IDs 6373 and 9088 from the earlier report are assumed to be the intended items.
