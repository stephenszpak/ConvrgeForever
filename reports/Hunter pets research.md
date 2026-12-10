# Hunter pets: research for a Hunter section

Research for a hunter tab in the Class module (`CF.Class.Add("HUNTER", ...)`). It covers what pets can learn, where to tame beasts that teach ranks, and rare pets worth having. Gathered 2026-12-10.

**How reliable this is.** The guide sites (foreverchanges.pro, allthings.how, wowhandbook, conquestcapped and others) were blocked by this session's network, so the guide claims below come from search-result summaries, not from reading the pages. Many of these sites are thin SEO guides that contradict each other. Anything marked **verified** was checked against Wowhead's Forever database (`https://nether.wowhead.com/tooltip/npc/<id>?dataEnv=16&locale=0` and `.../tooltip/spell/<id>?...`), which gives an NPC's name, level, classification and pet family, and a spell's current text.

## How pets work on WoW Forever

It's the Classic system with changes:

- **Learning ranks.** You tame a wild beast that knows a rank and use it until "You have learned …" appears. You then teach that rank to your real pet through **Beast Training**, which costs the pet's **training points** (TP). Ranks don't have to be learned in order. Growl costs no TP. Passives (Great Stamina, Natural Armor, resistances) come from the pet trainer, not from beasts.
- **TP** grow with pet level (and, by some accounts, loyalty). Happiness and loyalty still exist (`C_StableInfo.GetActivePetList` returns happiness, loyalty and display ID, per the PetMentor addon). Blizzard hasn't published the TP formula.
- **Each family has one unique ability, and Screech is gone.** Owls are renamed **Birds of Prey**, and **Fox** is a new 18th family. Reported uniques:

  | Family | Unique ability |
  |---|---|
  | Bat | Sonic Blast (damage, slows casting) |
  | Bear | Swipe (hits 3 targets) |
  | Bird of Prey | Mine! (damage, 3 sec disarm) |
  | Boar | Charge |
  | Carrion Bird | Demoralizing Screech (**verified**: spell 24423, the old Screech ID, is now this) |
  | Crab | Pinch (damage + slow) |
  | Crocolisk | Dismember (−25% healing taken, 6 sec) |
  | Fox (new) | Trickster's Dance (dodge + attack speed, 12 sec) |
  | Gorilla | Thunderstomp |
  | Raptor | Savage Rend (bleed); lost Cobra Reflexes |
  | Spider | Web |
  | Wind Serpent | Lightning Breath (20 yd) |
  | Wolf | Furious Howl (**verified**: now buffs the whole party *or raid* within 15 yd) |
  | Cat, Hyena, Tallstrider, Turtle, Scorpid | not found yet |

- **Other changes.** Pets scale off the hunter's gear, and player stat buffs no longer apply to them. Endurance Training absorbs Thick Hide (+15% health and armor). New talent Focused Fire. Pet health was cut from 150% to 115% on Nov 10 (called a bug fix). Untraining no longer costs the attack-speed passive. Pets use Focus (**verified** on Bite, Claw and Growl).

## Where to learn ranks (examples, unverified)

Guides agree on the ability framework but not on the rank breakpoints (Bite and Claw differ between sites). Examples:

- Furious Howl ranks at pet level 10 / 24 / 40 / 56. R2: Ghostpaw Alpha (Ashenvale, 27–28) or Black Ravager Mastiff (25–26). R3: Longtooth Runner (Feralas, 40–41). R4: Bloodaxe Worg (Blackrock Spire, 56–57) or Ghostfang Alpha (Hyjal, 56–57).
- Bite 8: Bloodaxe Worg, Ghostfang Alpha.

**Important for the addon:** which beast teaches which rank is server data, not client data, so the addon can't look it up in-game. It needs a hand-made table, the same way Consumables has its catalogue. A guide site claims 501 tameable beasts. The data table has to be built and checked; I'd seed it from one source and let the addon **learn** the rest. When "You have learned X (Rank N)" fires while a tamed beast is out, it records `npcID → spell, rank`.

## Rare and notable pets (all verified on Forever's database)

| Beast | NPC ID | Family | Level | Notes (location from guides) |
|---|---|---|---|---|
| The Rake | 5807 | Cat | 10 rare | Mulgore |
| Dishu | 5865 | Cat | 13 rare | Barrens |
| Echeyakee | 3475 | Cat | 16 (*normal* on Forever) | Barrens, white lion, summoned by quest |
| Humar the Pridelord | 5828 | Cat | 23 rare elite | Barrens, north of Ratchet; heavily camped |
| Broken Tooth | 2850 | Cat | 37 rare | Badlands; 1.0 attack speed, the classic "keep to 60" pet |
| Rak'shiri | 10200 | Cat | 57 rare | Winterspring, white tiger |
| Sian-Rotam | 10741 | Cat | 60 elite | Winterspring |
| Ghost Saber | 3619 | Cat | 19–20 | Darkshore, translucent cat |
| Lupos | 521 | Wolf | 23 rare | Duskwood, shadow wolf (shadow damage in Classic) |
| Barnabus | 2753 | Wolf | 38 rare | Badlands |
| Snarler | 5356 | Wolf | 42 rare | Feralas |
| Death Howl | 14339 | Wolf | 49 rare | Felwood |
| Deathmaw | 10077 | Wolf | 53 rare | Burning Steppes |
| Bjarn | 1130 | Bear | 12 rare | Dun Morogh, white bear |
| Big Samras | 14280 | Bear | 27 rare | Hillsbrad |
| Old Grizzlegut | 5352 | Bear | 43 rare | Feralas |
| Mazzranache | 3068 | Tallstrider | 9 rare | Mulgore |
| Death Flayer | 5823 | Scorpid | 11 rare | Durotar |
| Takk the Leaper | 5842 | Raptor | 19 rare elite | Barrens |
| Dart | 14232 | Raptor | 38 rare | Dustwallow |
| Leech Widow | 1112 | Spider | 24 rare | Wetlands |
| Darkmist Widow | 4380 | Spider | 40 rare | Dustwallow |
| Large Loch Crocolisk | 2476 | Crocolisk | 22 rare | Loch Modan |
| Blind Hunter | 4425 | Bat | 32 rare elite | Razorfen Kraul |
| Giggler | 14228 | Hyena | 34 rare | Desolace |
| Kurmokk | 14491 | Gorilla | 42 rare | Stranglethorn |
| Greater Firebird | 8207 | Carrion Bird | 46 rare | Tanaris |
| Spiteflayer | 8299 | Carrion Bird | 52 rare | Blasted Lands |

Not tameable on Forever (no pet family): Devilsaur (6498), King Mosh, Bloodroar the Stalker (humanoid), Arra'chea.

Guides also push **Vulgara the Insatiable**, a level-8 elite fox-looking pet, as the best early pet. Its zone is given inconsistently ("Shen'dar Highlands", "Zephras Isle"), and it reportedly changed from wolf to fox. Treat it as unconfirmed until it's checked in game.

## Client API (from other Forever addons' docs, unverified)

- `C_PetInfo.GetPetTrainingPoints()`: total and used TP.
- `C_StableInfo.GetActivePetList()`: happiness, loyalty, display ID.
- **Beast Training window: conflicting reports.** PetMentor says it's the craft window (`GetNumCrafts`/`GetCraftInfo`). PetAbilityLearned says it's the trainer window (`ClassTrainerFrame`, `GetNumTrainerServices`/`GetTrainerServiceInfo`, spell ID from a tooltip). The addon should support both and check which one exists.
- Some older pet globals don't exist on this client.
- Beast mouseover: `UnitGUID` → NPC ID, but it can be a **secret value** (same guard as Gear's Slayer.lua).

## Existing addons that overlap

These already do a lot of this, so it's worth deciding what ConvrgeForever adds: [PetMentor](https://github.com/gorecodecom/petmentor) (learnable ranks and where), [Pet Abilities Forever](https://www.curseforge.com/wow/addons/pet-abilities-forever), [HunterPetFinder](https://www.curseforge.com/wow/addons/hunterpetfinder), [Beast Training Tracker](https://www.curseforge.com/wow/addons/beast-training-tracker), [Hunter's Field Guide](https://www.curseforge.com/wow/addons/hunters-field-guide), [PetAbilityLearned](https://github.com/Langmans/PetAbilityLearned). Whether NaowhForever has pet features is unknown.

## Proposed design: Class → Hunter, three tabs

1. **Pet** shows your pet's family, level, loyalty, happiness and TP free/total. Then one row per ability the family can use: your known rank, the best rank for the pet's level, and what teaching it would cost. "Known" comes from scanning the Beast Training window whenever it's opened and from "You have learned" messages, saved per character.
2. **Taming** lists the ranks you're missing, nearest first, each with the beasts that teach it (name, level, zone, coordinates). Filters: "usable at my pet's level" and "my zone". It adds a tooltip line on beasts ("Teaches Bite 5 — you don't know it") and a chat alert when you target one.
3. **Rare pets** is the curated table above: family, level, zone, notes and a "tamed" checkbox, with a map waypoint if TomTom is present.

Data lives in `Modules/Class/HunterData.lua`; the logic goes in `Hunter.lua`. Unknown teachers are learned into `ConvrgeForeverDB.class.hunter.teachers[npcID]`.
