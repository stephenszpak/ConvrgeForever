# Hunter pets: research for a Hunter section

Research for a hunter tab in the Class module (`CF.Class.Add("HUNTER", ...)`). It covers what pets can learn, where to tame beasts that teach ranks, and rare pets worth having. Gathered 2026-12-10, every claim checked the same day (see "How claims were checked").

## How claims were checked

Each claim is marked:

- **✅ confirmed**: checked against Wowhead's Forever database or Blizzard's own hotfix notes.
- **❌ contradicted**: one of those sources says otherwise (the correction is given).
- **❔ unverifiable**: only guide sites say so, and no primary source could be reached.

Sources that worked:

- Wowhead's Forever tooltip API: `https://nether.wowhead.com/tooltip/npc/<id>?dataEnv=16&locale=0` and `.../tooltip/spell/<id>?...`. For an NPC it gives name, level, classification, pet family **and a `map` with the zone's area ID and spawn coordinates**, so tame locations can be checked too. For a spell it gives the current text, focus cost and required level.
- [Blizzard's WoW: Forever hotfix notes](http://worldofwarcraft.blizzard.com/en-us/news/24315281) (Nov 6 to Dec 9, 2026).
- [Warcraft Wiki](https://warcraft.wiki.gg/wiki/API:C_PetInfo.GetPetTrainingPoints) API pages, and search-result summaries of Wowhead's Forever pages.

Sources that didn't: wowhead.com pages themselves (403, or rendered without data), wow-petopia.com (not allowed by this session's network), icy-veins.com (403), and the guide sites (foreverchanges.pro and others). The Forever spell IDs of the new family abilities aren't in any result I could reach, and they aren't the Wrath IDs, so those abilities couldn't be looked up directly.

## How pets work on WoW Forever

It's the Classic system with changes:

- **Learning ranks.** You tame a wild beast that knows a rank and use it until "You have learned …" appears. You then teach that rank to your real pet through **Beast Training**, which costs the pet's **training points** (TP). Ranks don't have to be learned in order. Growl costs no TP. Passives (Great Stamina, Natural Armor, resistances) come from the pet trainer, not from beasts. ❔ (guides only; consistent with Classic)
- **TP** grow with pet level (and, by some accounts, loyalty). ❔ Blizzard hasn't published the TP formula. `C_PetInfo.GetPetTrainingPoints()` exists ✅ (see Client API).
- **Happiness and loyalty still exist.** ❔ Guides say new pets start at Rebellious and climb six ranks to Best Friend. The PetPulse Forever addon says the exact happiness value is restricted for addons, so only Happy / Content / Unhappy can be shown.
- **Each family has one unique ability, and Screech is gone.** ✅ for Screech: spell 24423, the old Screech ID, is now Demoralizing Screech. **Owls are renamed Birds of Prey** ✅ (Wowhead's Forever ability list filters by a "Bird of Prey" family) and **Fox** is the only new family ✅ (Wowhead's Forever pet guide, per search summary; Vulgara is listed as Fox in the database). "18 families" ❔.

  | Family | Unique ability | Status |
  |---|---|---|
  | Bat | Sonic Blast (damage, slows casting) | ❔ |
  | Bear | Swipe (hits 3 targets) | ❔ |
  | Bird of Prey | Mine! (damage, 3 sec disarm, 90 sec cooldown) | ✅ exists: Wowhead's Forever list shows Mine! rank 1 at level 10 for Bird of Prey. Disarm length and cooldown ❔ (guides: cut from 4 to 3 sec, 60 to 90 sec cooldown, on Oct 15 in beta) |
  | Boar | Charge | ✅ spell 7371: 35 Focus, 8–25 yd, 25 sec cooldown, roots 1 sec and adds attack power to "the boar's next attack" |
  | Carrion Bird | Demoralizing Screech | ✅ spell 24423: 20 Focus, 10 sec cooldown, damage plus −AP to all enemies in melee range for 30 sec, from level 8 |
  | Cat | Prowl | ✅ spell 24450 exists (40 Focus, stealth, +20% on the first attack, from level 30). That it's the cat's unique ❔ (all guides and Icy Veins agree) |
  | Crab | Pinch (damage + slow) | ❔ |
  | Crocolisk | Dismember (−25% healing taken, 6 sec) | ❔ (guides add: five ranks, from pet level 12) |
  | Fox (new) | Trickster's Dance (+50% dodge, −30% time between attacks, 12 sec) | ❔ (guides add: pet level 20, 3 min cooldown, 10 Focus, costs no TP) |
  | Gorilla | Thunderstomp | ✅ spell 26090 exists with the gorilla icon: 60 Focus, 1 min cooldown, Nature damage to all enemies within 8 yd, from level 30 |
  | Hyena | Tendon Rip (slow + bleed) | ❔ |
  | Raptor | Savage Rend (bleed); lost Cobra Reflexes | ❔ |
  | Scorpid | Scorpid Poison | ✅ spell 24640 exists (stacking Nature DoT, up to 5, from level 8). That it's the unique ❔ |
  | Spider | Web | ✅ spell 4167 exists (20 yd, roots 8 sec, 2 min cooldown, "Requires level 22"). That it's the unique ❔ |
  | Tallstrider | Dust Cloud (armor reduction, per guides) | ❔ |
  | Turtle | Shell Shield | ✅ spell 26064 exists with the turtle icon: −50% damage taken, attacks 60% slower but harder, 12 sec, 3 min cooldown, from level 20 |
  | Wind Serpent | Lightning Breath (20 yd) | ✅ spell 24844: 50 Focus, 20 yd range |
  | Wolf | Furious Howl | ✅ spell 24597 (rank 4): melee attack power to all **party or raid** members within 15 yd, 1 min, 30 sec cooldown |

  Dash (23099) and Dive (23145) also still exist (+40% speed, 15 sec, from level 30).

- **Pet scaling.** Pets scale off the hunter's gear ✅ in part: a "Hunter Pet Scaling" passive (spell 415429, patch 1.60.1) applies hidden stat-scaling auras. That player stat buffs no longer apply to them ❔.
- **Pet health and damage** ✅ from Blizzard's hotfix notes:
  - Nov 10: pets "erroneously had 150% of their normal health", corrected to 115%.
  - Nov 25: pets had 0% crit on melee basic attacks (fixed).
  - **Dec 8 (new since the first draft):** all pet base health +25%, all pet health scaling +25%, pet auto-attack damage −20%, Mend Pet healing +25%, and pets now get the correct hit from their master.
  - Dec 4: Lone Wolf (no pet) is now +15% damage, was 20%. (Lone Wolf exists as spell 415370.)
- **Talents.** Endurance Training absorbs Thick Hide (+15% health and armor) ❔. New talent Focused Fire ❔. Untraining no longer costs the attack-speed passive ❔.
- **Focus.** Pets use Focus ✅ (Bite 35, Claw 25, Growl 15; every ability above shows a Focus cost).

## Where to learn ranks

Guides disagreed on the Bite and Claw breakpoints. The database settles it:

- **Bite** ✅ ranks 1–8 need pet level 1 / 8 / 16 / 24 / 32 / 40 / 48 / 56 (spells 17253, 17255–17261). Same as Classic.
- **Claw** ✅ the same levels (16827–16832, 3010, 3009).
- **Furious Howl** ✅ ranks at pet level 10 / 24 / 40 / 56 (spells 24604, 24605, 24603, 24597).

Teachers. The beast's level, family and zone are ✅ from the database; **which rank it teaches is ❔**, because that is server data the tooltip API doesn't give. Each beast's level does match the rank's level:

| Rank | Beast | NPC ID | Database says |
|---|---|---|---|
| Furious Howl 2 | Ghostpaw Alpha | 3825 | ✅ Wolf, 27–28, Ashenvale |
| Furious Howl 2 | Black Ravager Mastiff | 1258 | ✅ Wolf, 25–26, Duskwood |
| Furious Howl 3 | Longtooth Runner | 5286 | ✅ Wolf, 40–41, Feralas |
| Furious Howl 4, Bite 8 | Bloodaxe Worg | 9696 | ✅ Wolf, 56–57, Blackrock Spire |
| Furious Howl 4, Bite 8 | Ghostfang Alpha | 249225 | ✅ Wolf, 56–57, Mount Hyjal (area 616), around 26, 42. Forever-only NPC. A Petopia forum post says it knows Bite 8 and Furious Howl 4. |

Guides also name Old Rusthowl (Mount Hyjal, 57–58) for the same two ranks. Not checked; no ID found.

**Important for the addon:** which beast teaches which rank is server data, not client data, so the addon can't look it up in-game. It needs a hand-made table, the same way Consumables has its catalogue. A guide site claims 501 tameable beasts ❔. The data table has to be built and checked; I'd seed it from one source and let the addon **learn** the rest. When "You have learned X (Rank N)" fires while a tamed beast is out, it records `npcID → spell, rank`. The tooltip API's `map` (zone area ID and coordinates) is a good way to fill in where each teacher is.

## Rare and notable pets

Name, family, level and classification are ✅ for every row. The zone column was checked against the database's spawn map (area ID in brackets) and every one ✅ matches the guides. Notes in the last column are ❔ unless marked.

| Beast | NPC ID | Family | Level | Zone (area ID) | Notes |
|---|---|---|---|---|---|
| The Rake | 5807 | Cat | 10 rare | Mulgore (215) | |
| Dishu | 5865 | Cat | 13 rare | Barrens (17) | |
| Echeyakee | 3475 | Cat | 16 (*normal* on Forever) | Barrens (17) | white lion, summoned by quest ❔ |
| Humar the Pridelord | 5828 | Cat | 23 rare elite | Barrens (17) | north of Ratchet ✅ (spawns at 62, 33–35); heavily camped |
| Broken Tooth | 2850 | Cat | 37 rare | Badlands (3) | 1.0 attack speed, the classic "keep to 60" pet ❔ |
| Rak'shiri | 10200 | Cat | 57 rare | Winterspring (618) | white tiger |
| Sian-Rotam | 10741 | Cat | 60 elite | Winterspring (618) | |
| Ghost Saber | 3619 | Cat | 19–20 | Darkshore (148) | translucent cat |
| Lupos | 521 | Wolf | 23 rare | Duskwood (10) | shadow wolf (shadow damage in Classic) ❔ |
| Barnabus | 2753 | Wolf | 38 rare | Badlands (3) | |
| Snarler | 5356 | Wolf | 42 rare | Feralas (357) | |
| Death Howl | 14339 | Wolf | 49 rare | Felwood (361) | |
| Deathmaw | 10077 | Wolf | 53 rare | Burning Steppes (46) | |
| Bjarn | 1130 | Bear | 12 rare | Dun Morogh (1) | white bear |
| Big Samras | 14280 | Bear | 27 rare | Hillsbrad (267) | |
| Old Grizzlegut | 5352 | Bear | 43 rare | Feralas (357) | |
| Mazzranache | 3068 | Tallstrider | 9 rare | Mulgore (215) | |
| Death Flayer | 5823 | Scorpid | 11 rare | Durotar (14) | |
| Takk the Leaper | 5842 | Raptor | 19 rare elite | Barrens (17) | |
| Dart | 14232 | Raptor | 38 rare | Dustwallow (15) | |
| Leech Widow | 1112 | Spider | 24 rare | Wetlands (11) | |
| Darkmist Widow | 4380 | Spider | 40 rare | Dustwallow (15) | |
| Large Loch Crocolisk | 2476 | Crocolisk | 22 rare | Loch Modan (38) | |
| Blind Hunter | 4425 | Bat | 32 rare elite | Razorfen Kraul (491) | |
| Giggler | 14228 | Hyena | 34 rare | Desolace (405) | |
| Kurmokk | 14491 | Gorilla | 42 rare | Stranglethorn (33) | |
| Greater Firebird | 8207 | Carrion Bird | 46 rare | Tanaris (440) | |
| Spiteflayer | 8299 | Carrion Bird | 52 rare | Blasted Lands (4) | |
| Vulgara the Insatiable | 254589 | **Fox** | 8 elite | Zephras Isle (16593) | ✅ see below |

**Not tameable on Forever** ✅ (the database gives them no pet family): Devilsaur (6498, Un'Goro), King Mosh (6584, 60 rare elite beast), Arra'chea (3058, 11 beast, Mulgore), and Bloodroar the Stalker (5346, a level 48 rare **humanoid** in Feralas).

**Vulgara the Insatiable** is ✅ now. The database has NPC 254589: level 8 elite, family **Fox**, spawning around 42, 52 in area 16593. Guides name that zone Zephras Isle and give the same coordinates (42.4, 52.4), and Blizzard's Nov 9 hotfix says "Vulgara the Insatiable and the Shrieklings of Zephras should now belong to the correct hunter pet families", which explains the old "wolf" reports. ❌ "Shen'dar Highlands" and allthings.how's "elite bat on a mountain south of Shen'dar Village, Teldrassil" are contradicted: the database has one Vulgara, a fox, in area 16593. (A "Wanted: Vulgara" bounty may still start in Shen'dar Village; not checked.) Area 16593's name isn't in the tooltip data, so "Zephras Isle" itself rests on the guides plus the hotfix wording.

## Client API

- `C_PetInfo.GetPetTrainingPoints()` → `totalPoints, usedPoints` ✅ (Warcraft Wiki lists it as a Forever-only API, 1.60.1).
- `C_StableInfo.GetActivePetList()` returning happiness, loyalty and display ID: ❌ probably wrong. Warcraft Wiki documents it as returning `PetInfo[]` (slot, icon, name, level, family, specialization, abilities…) with no happiness or loyalty fields. That page may describe the retail version, so check in game with `/dump C_StableInfo.GetActivePetList()`. Happiness's exact value is restricted for addons, per PetPulse Forever ❔.
- **Beast Training window: conflicting reports** ❔. PetMentor says it's the craft window (`GetNumCrafts`/`GetCraftInfo`). PetAbilityLearned says it's the trainer window (`ClassTrainerFrame`, `GetNumTrainerServices`/`GetTrainerServiceInfo`, spell ID from a tooltip). The addon should support both and check which one exists.
- Some older pet globals don't exist on this client ❔.
- Beast mouseover: `UnitGUID` → NPC ID, but it can be a **secret value** ✅ (already seen on this client; same guard as Gear's Slayer.lua).

## Existing addons that overlap

These already do a lot of this, so it's worth deciding what ConvrgeForever adds: [PetMentor](https://github.com/gorecodecom/petmentor) (learnable ranks and where), [Pet Abilities Forever](https://www.curseforge.com/wow/addons/pet-abilities-forever), [HunterPetFinder](https://www.curseforge.com/wow/addons/hunterpetfinder), [Beast Training Tracker](https://www.curseforge.com/wow/addons/beast-training-tracker), [Hunter's Field Guide](https://www.curseforge.com/wow/addons/hunters-field-guide), [PetAbilityLearned](https://github.com/Langmans/PetAbilityLearned), and also PetSkillScout, PetPulse Forever and Simple Pet Skills on CurseForge. Whether NaowhForever has pet features is unknown.

## Proposed design: Class → Hunter, three tabs

1. **Pet** shows your pet's family, level, loyalty, happiness and TP free/total. Then one row per ability the family can use: your known rank, the best rank for the pet's level, and what teaching it would cost. "Known" comes from scanning the Beast Training window whenever it's opened and from "You have learned" messages, saved per character.
2. **Taming** lists the ranks you're missing, nearest first, each with the beasts that teach it (name, level, zone, coordinates). Filters: "usable at my pet's level" and "my zone". It adds a tooltip line on beasts ("Teaches Bite 5 — you don't know it") and a chat alert when you target one.
3. **Rare pets** is the curated table above: family, level, zone, notes and a "tamed" checkbox, with a map waypoint if TomTom is present.

Data lives in `Modules/Class/HunterData.lua`; the logic goes in `Hunter.lua`. Unknown teachers are learned into `ConvrgeForeverDB.class.hunter.teachers[npcID]`.

## Still to check in game

- The family abilities with no spell ID found (Sonic Blast, Swipe, Pinch, Dismember, Trickster's Dance, Savage Rend, Tendon Rip, Dust Cloud): `/dump` the pet's spellbook once one of each family is tamed.
- What each teacher actually teaches (the addon's learning will fill this in).
- `C_StableInfo.GetActivePetList()` fields and which Beast Training window API exists.
