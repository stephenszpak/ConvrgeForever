-- Consumes data: the item catalogue, default kits per class and spec, and
-- raid extras. All IDs are WoW Forever's (checked against Wowhead's Forever
-- database, December 2026); several Classic Era IDs were renamed or changed,
-- so always key by ID and take names from the client.
--
-- Sources for the defaults: Method's per-spec "Enchants & Consumables" pages
-- for WoW Forever and RankedBoost's role lists, read before the first raids
-- opened (9 December 2026) and re-checked weekly since with
-- tools/consumes_check.py (last change: 17 December 2026). They are starting
-- points: players edit their kit. See reports/WoW Forever raid consumables.md
-- for the reasoning, and tools/consumes_accepted.json for guide picks the
-- kits leave out on purpose.
--
-- ITEMS[itemID] = {
--   cat      = one of CATS[].key
--   aura     = { spellID, ... }  buff it leaves (checked out of combat)
--   wellFed  = true              food: matched by the "Well Fed" buff's name,
--                                because Forever's per-food buff IDs aren't all known
--   enchant  = { enchantID, ... } temporary weapon enchant it leaves
--   noBuy    = true              can't be bought (quest item): kept off the shopping list
-- }
-- Only flasks, elixirs, food and weapon items carry checks; potions, runes and
-- reagents are counted, not checked (you don't pre-buff with them).
--
-- PRESETS[CLASS] = { { key, name, short, role, match = { spec names }, specs = { tree index },
--                      items = { { ids = { itemID, ... }, want = n, slot = "oh"? }, ... } } }
-- An entry's ids are alternatives: any of them counts, the first is the pick.
-- want = how many to carry into a raid night.

local _, CF = ...
local D = {}
CF.CONSUMES = D

-- Bump (to the date, YYYYMMDD) whenever PRESETS change: kits a player never
-- edited then follow the new defaults at login, edited ones get a chat note.
D.VERSION = 20261217

-- Classic's Well Fed buff; only its name is used (localised by the client).
D.WELL_FED_SPELL = 19705

D.CATS = {
    { key = "flask",      label = "Flask" },
    { key = "elixir",     label = "Elixirs" },
    { key = "food",       label = "Food" },
    { key = "weapon",     label = "Weapon" },
    { key = "potion",     label = "Potions" },
    { key = "protection", label = "Protection potions" },
    { key = "other",      label = "Other" },
    { key = "reagent",    label = "Reagents" },
}

local POISON_INSTANT = { 325, 323, 324, 625, 623, 624 }
local POISON_DEADLY = { 7, 8, 627, 626, 2630 }

D.ITEMS = {
    -- Flasks (2 hours, one at a time, kept through death). The Natural flasks'
    -- 2% bonus only works in Mount Hyjal, Hyjal Summit and the Barrow Deeps.
    [13510]  = { cat = "flask", aura = { 17626 } },     -- Flask of the Titans
    [13512]  = { cat = "flask", aura = { 17628 } },     -- Flask of Supreme Power
    [13511]  = { cat = "flask", aura = { 17627 } },     -- Flask of Distilled Wisdom
    [13513]  = { cat = "flask", aura = { 17629 } },     -- Flask of Chromatic Resistance
    [274273] = { cat = "flask", aura = { 1293740 } },   -- Flask of Natural Accuracy (hit)
    [274274] = { cat = "flask", aura = { 1293741 } },   -- Flask of Natural Aggression (crit)
    [274275] = { cat = "flask", aura = { 1293742 } },   -- Flask of Natural Precision (dodge/parry)
    [274276] = { cat = "flask", aura = { 1293743 } },   -- Flask of Natural Swiftness (haste)

    -- Elixirs. Forever has no battle/guardian slots: they all stack with each
    -- other and with a flask, except (reportedly) two for the same stat.
    [250351] = { cat = "elixir", aura = { 1250986 } },  -- Elixir of the Grizzly (+25 Str, +2% crit)
    [250350] = { cat = "elixir", aura = { 1250985 } },  -- Elixir of Ferocity (+18 Str, +18 Agi)
    [250328] = { cat = "elixir", aura = { 1250918 } },  -- Elixir of Cunning (+25 Agi, +25 Int)
    [250329] = { cat = "elixir", aura = { 1250920 } },  -- Elixir of the Phalanx (+400 hp, +500 armor)
    [250335] = { cat = "elixir", aura = { 1250931 } },  -- Elixir of Greater Fortitude (+400 hp)
    [250334] = { cat = "elixir", aura = { 1250928 } },  -- Elixir of Fortitude (+200 hp)
    [250333] = { cat = "elixir", aura = { 1250926 } },  -- Greater Cleric's Elixir (+40 healing)
    [250341] = { cat = "elixir", aura = { 1250948 } },  -- Greater Mageblood Elixir (20 mp5)
    [250337] = { cat = "elixir", aura = { 1250940 } },  -- Elixir of the Owl (+25 Int, +2% crit)
    [250338] = { cat = "elixir", aura = { 1250941 } },  -- Elixir of Sages (+25 Spirit, +2% crit)
    [250348] = { cat = "elixir", aura = { 1250981 } },  -- Elixir of the Whale (+25 Spirit, +2% crit)
    [250343] = { cat = "elixir", aura = { 1250972 } },  -- Elixir of Nature Power (+40 nature)
    [250347] = { cat = "elixir", aura = { 1250979 } },  -- Elixir of Greater Spirit
    [13452]  = { cat = "elixir", aura = { 17538 } },    -- Elixir of the Mongoose (30 min in Forever)
    [9206]   = { cat = "elixir", aura = { 11405 } },    -- Elixir of Greater Strength (Era: Giants)
    [9187]   = { cat = "elixir", aura = { 11334 } },    -- Elixir of Greater Agility
    [13453]  = { cat = "elixir", aura = { 17537 } },    -- Elixir of Brute Force
    [13445]  = { cat = "elixir", aura = { 11348 } },    -- Elixir of Greater Defense (Era: Superior Defense)
    [20004]  = { cat = "elixir", aura = { 24361 } },    -- Major Troll's Blood Elixir
    [20007]  = { cat = "elixir", aura = { 24363 } },    -- Mageblood Elixir
    [13454]  = { cat = "elixir", aura = { 17539 } },    -- Greater Arcane Elixir
    [9264]   = { cat = "elixir", aura = { 11474 } },    -- Elixir of Shadow Power
    [17708]  = { cat = "elixir", aura = { 21920 } },    -- Elixir of Frost Power
    [6373]   = { cat = "elixir", aura = { 7844 } },     -- Elixir of Fire Power (+10; no +40 fire elixir in Forever)
    [21546]  = { cat = "elixir", aura = { 1310077 } },  -- Elixir of Holy Power (Era item: Greater Firepower)
    [13447]  = { cat = "elixir", aura = { 17535 } },    -- Elixir of the Sages (+18 Int and Spirit)
    [9088]   = { cat = "elixir", aura = { 11371 } },    -- Gift of Arthas
    [12451]  = { cat = "elixir", aura = { 16323 } },    -- Juju Power
    [12460]  = { cat = "elixir", aura = { 16329 } },    -- Juju Might
    [12820]  = { cat = "elixir", aura = { 17038 } },    -- Winterfall Firewater
    [246948] = { cat = "elixir", aura = { 17038 } },    -- Distilled Firewater (same buff as Winterfall)
    [8410]   = { cat = "elixir", aura = { 10667 } },    -- R.O.I.D.S.
    [8412]   = { cat = "elixir", aura = { 10669 } },    -- Ground Scorpok Assay
    [8411]   = { cat = "elixir", aura = { 10668 } },    -- Lung Juice Cocktail
    [21151]  = { cat = "elixir", aura = { 25804 } },    -- Rumsey Rum Black Label

    -- Food: one Well Fed at a time, 15 minutes in Forever.
    [13934]  = { cat = "food", wellFed = true },        -- Mightfish Steak (+40 AP)
    [13932]  = { cat = "food", wellFed = true },        -- Poached Sunscale Salmon (+40 AP)
    [13928]  = { cat = "food", wellFed = true },        -- Grilled Squid (+1% crit)
    [250071] = { cat = "food", wellFed = true },        -- Steaming Stag Steak (+20 Str)
    [20452]  = { cat = "food", wellFed = true },        -- Smoked Desert Dumplings (+20 Str)
    [250072] = { cat = "food", wellFed = true },        -- Swiftstrike Steak (+20 Agi)
    [250070] = { cat = "food", wellFed = true },        -- Bear Bruscitti (+20 Str)
    [250068] = { cat = "food", wellFed = true },        -- Savory Turtle Stew (+20 Sta)
    [250081] = { cat = "food", wellFed = true },        -- Clam Linguine (+20 Sta)
    [13935]  = { cat = "food", wellFed = true },        -- Baked Salmon (+28 spell damage)
    [13933]  = { cat = "food", wellFed = true },        -- Lobster Stew (+28 spell damage)
    [13931]  = { cat = "food", wellFed = true },        -- Nightfin Soup (+22 spell damage)
    [249870] = { cat = "food", wellFed = true },        -- Sage's Tea (+44 healing)
    [249876] = { cat = "food", wellFed = true },        -- Wicked Smoothie (+20 Spirit)
    [250066] = { cat = "food", wellFed = true },        -- Soaring Pamplona (+20 Int)
    [250067] = { cat = "food", wellFed = true },        -- Bat Hachee (+20 Int)
    [238639] = { cat = "food", wellFed = true },        -- Sunrise Omelette (+25 spell damage, +55 healing, +10 Sta)

    -- Weapon (temporary enchants; one slot can hold more than one in Forever)
    [20749]  = { cat = "weapon", enchant = { 2628 } },  -- Brilliant Wizard Oil
    [20750]  = { cat = "weapon", enchant = { 2627 } },  -- Wizard Oil
    [20748]  = { cat = "weapon", enchant = { 2629 } },  -- Brilliant Mana Oil
    [20747]  = { cat = "weapon", enchant = { 2625 } },  -- Lesser Mana Oil
    [18262]  = { cat = "weapon", enchant = { 2506 } },  -- Elemental Sharpening Stone
    [12404]  = { cat = "weapon", enchant = { 1643 } },  -- Dense Sharpening Stone
    [12643]  = { cat = "weapon", enchant = { 1703 } },  -- Dense Weightstone
    [3829]   = { cat = "weapon", enchant = { 26 } },    -- Frost Oil
    [3824]   = { cat = "weapon", enchant = { 25 } },    -- Shadow Oil
    [277500] = { cat = "weapon", enchant = { 8716 } },  -- Scroll of Imbue Greater Flame (Mage)
    [277501] = { cat = "weapon", enchant = { 8717 } },  -- Scroll of Imbue Greater Frost (Mage)
    [277502] = { cat = "weapon", enchant = { 8718 } },  -- Scroll of Imbue Precision (Mage)
    -- Rogue poisons: any rank counts (the enchant IDs aren't paired to ranks)
    [8928]   = { cat = "weapon", enchant = POISON_INSTANT },  -- Instant Poison VI
    [8927]   = { cat = "weapon", enchant = POISON_INSTANT },  -- Instant Poison V
    [8926]   = { cat = "weapon", enchant = POISON_INSTANT },  -- Instant Poison IV
    [20844]  = { cat = "weapon", enchant = POISON_DEADLY },   -- Deadly Poison V
    [8985]   = { cat = "weapon", enchant = POISON_DEADLY },   -- Deadly Poison IV
    [8984]   = { cat = "weapon", enchant = POISON_DEADLY },   -- Deadly Poison III

    -- Potions: one shared 2-minute cooldown for all combat potions
    [250943] = { cat = "potion" },   -- Major Frenzy Potion (+80 AP, 30 sec)
    [250937] = { cat = "potion" },   -- Major Spellblasting Potion (+47 spell damage, 30 sec)
    [250949] = { cat = "potion" },   -- Major Mender's Potion (+88 healing, 30 sec)
    [250955] = { cat = "potion" },   -- Potion of Beast Slaying
    [13442]  = { cat = "potion" },   -- Mighty Rage Potion (Warrior, Druid)
    [13446]  = { cat = "potion" },   -- Major Healing Potion
    [13444]  = { cat = "potion" },   -- Major Mana Potion
    [18253]  = { cat = "potion" },   -- Major Rejuvenation Potion
    [13455]  = { cat = "potion" },   -- Greater Stoneshield Potion
    [5634]   = { cat = "potion" },   -- Free Action Potion
    [20008]  = { cat = "potion" },   -- Living Action Potion
    [3387]   = { cat = "potion" },   -- Limited Invulnerability Potion

    -- Protection potions: 2 minutes in Forever (an hour in Classic), so drink them in the fight
    [13457]  = { cat = "protection" },   -- Greater Fire Protection Potion
    [13458]  = { cat = "protection" },   -- Greater Nature Protection Potion
    [13459]  = { cat = "protection" },   -- Greater Shadow Protection Potion
    [13456]  = { cat = "protection" },   -- Greater Frost Protection Potion
    [13461]  = { cat = "protection" },   -- Greater Arcane Protection Potion
    [12455]  = { cat = "protection", aura = { 16326 } },   -- Juju Ember (+15 fire resistance, 10 min)

    -- Other: runes and healthstones share their own 2-minute cooldown (Thistle Tea too)
    [20520]  = { cat = "other" },    -- Dark Rune
    [12662]  = { cat = "other" },    -- Demonic Rune
    [7676]   = { cat = "other" },    -- Thistle Tea
    [14530]  = { cat = "other" },    -- Heavy Runecloth Bandage
    [10646]  = { cat = "other" },    -- Goblin Sapper Charge
    [16309]  = { cat = "other", noBuy = true },   -- Drakefire Amulet (Onyxia's Lair key, from the attunement quests)

    -- Reagents
    [17020]  = { cat = "reagent" },  -- Arcane Powder
    [17032]  = { cat = "reagent" },  -- Rune of Portals
    [17029]  = { cat = "reagent" },  -- Sacred Candle
    [17026]  = { cat = "reagent" },  -- Wild Thornroot
    [17038]  = { cat = "reagent" },  -- Ironwood Seed
    [17030]  = { cat = "reagent" },  -- Ankh
    [21177]  = { cat = "reagent" },  -- Symbol of Kings
    [5140]   = { cat = "reagent" },  -- Flash Powder
}

---------------------------------------------------------------------------
-- Default kits
---------------------------------------------------------------------------
local function E(want, ...) return { ids = { ... }, want = want } end
local function OH(want, ...) return { ids = { ... }, want = want, slot = "oh" } end

-- Shared pieces
local CASTER_FOOD = E(8, 13935, 13933, 13931)
local HEALER_FOOD = E(8, 249870)
local RUNES = E(5, 20520, 12662)
local MANA = E(10, 13444)

D.PRESETS = {
    WARRIOR = {
        { key = "fury", name = "Fury", short = "Fury", role = "DAMAGER", match = { "Fury" }, specs = { 2 },
          items = {
            E(2, 274274, 13510, 274275),          -- Natural Aggression in the Hyjal raids (Method, 14 Dec), Titans elsewhere
            E(6, 250351),                         -- Grizzly
            E(6, 13452),                          -- Mongoose (Method, 14 Dec)
            E(3, 246948, 12820),                  -- Distilled / Winterfall Firewater
            E(8, 250071, 250070, 13934, 13932, 20452, 13928),  -- Stag Steak or Bear Bruscitti (Method, 14 Dec)
            E(3, 18262, 12404, 12643),            -- Elemental Sharpening Stone first (Method, 14 Dec)
            OH(3, 18262, 12404, 12643),
            E(5, 13442, 250943),                  -- Mighty Rage (Method), Major Frenzy
            E(5, 13446),
          } },
        { key = "arms", name = "Arms", short = "Arms", role = "DAMAGER", match = { "Arms" }, specs = { 1 },
          items = {
            E(2, 274274, 13510, 274275),
            E(6, 250351),
            E(6, 13452),
            E(3, 246948, 12820),
            E(8, 250071, 250070, 13934, 13932, 20452, 13928),
            E(3, 18262, 12643, 12404),
            E(5, 13442, 250943),
            E(5, 13446),
          } },
        { key = "prot", name = "Protection", short = "Prot", role = "TANK", match = { "Protection" }, specs = { 3 },
          items = {
            E(2, 13510, 274275, 274273),          -- Titans, then Natural Precision / Accuracy (Method, 14 Dec)
            E(6, 250329),                         -- Phalanx
            E(6, 13452),                          -- Mongoose (Method, 14 Dec)
            E(3, 20004),                          -- Major Troll's Blood
            E(8, 250081, 250068),                 -- Clam Linguine or Turtle Stew (Method, 14 Dec)
            E(3, 18262, 12643, 12404),
            E(5, 13455),                          -- Greater Stoneshield
            E(5, 13442),                          -- Mighty Rage (Method, 14 Dec)
            E(5, 13446),
            E(3, 5634),
            E(2, 3387),
          } },
    },

    ROGUE = {
        { key = "rogue", name = "Rogue (all builds)", short = "Rogue", role = "DAMAGER",
          match = { "Assassination", "Combat", "Subtlety", "Outlaw" }, specs = { 1, 2, 3 },
          items = {
            E(2, 274273, 13510),                  -- Natural Accuracy (Method), Titans
            E(6, 13452),                          -- Mongoose
            E(3, 246948, 12820),
            E(8, 13928, 250072),
            E(2, 8928, 8927, 8926),               -- Instant Poison, main hand
            OH(2, 20844, 8985, 8984),             -- Deadly Poison, off hand
            E(3, 18262),                          -- Elemental stone on top of poisons (Method)
            E(5, 250943),
            E(5, 7676),
            E(5, 13446),
            E(10, 14530),
            E(20, 5140),
          } },
    },

    HUNTER = {
        { key = "hunter", name = "Hunter (all builds)", short = "Hunter", role = "DAMAGER",
          match = { "Beast Mastery", "Marksmanship", "Survival" }, specs = { 1, 2, 3 },
          items = {
            E(2, 274274, 274273, 274275, 13510),  -- Natural Aggression (Method), Titans (RankedBoost)
            E(6, 250328, 13452),                  -- Cunning or Mongoose: one of the two
            E(8, 13932, 13934, 250072),
            E(5, 250943, 250955),
            E(5, 13444),
          } },
    },

    DRUID = {
        { key = "balance", name = "Balance", short = "Balance", role = "DAMAGER", match = { "Balance" }, specs = { 1 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 250343),                         -- Nature Power
            E(6, 250337),                         -- Owl
            E(6, 250341),                         -- Greater Mageblood
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(5, 250937),
            MANA, RUNES,
            E(5, 17026),
          } },
        { key = "cat", name = "Feral (cat)", short = "Cat", role = "DAMAGER", match = { "Feral", "Feral Combat" }, specs = { 2 },
          items = {
            E(2, 274274, 13510, 274275),
            E(6, 250351),
            E(6, 13452),
            E(3, 246948, 12820),
            E(8, 250071, 250072, 13932),
            E(3, 12404, 12643, 18262),
            E(5, 13442, 250943),
            E(5, 13444), RUNES,
            E(5, 7676),                           -- shares the rune cooldown
            E(5, 17026),
          } },
        { key = "bear", name = "Feral (bear)", short = "Bear", role = "TANK", match = { "Guardian", "Feral", "Feral Combat" },
          items = {
            E(2, 13510),
            E(6, 250329),
            E(6, 13452, 250328),                  -- Mongoose or Cunning (Method, 11 Dec)
            E(8, 250068),
            E(3, 12643, 12404),
            E(5, 13455),
            E(5, 13446),
            E(3, 5634),
            E(5, 17026),
          } },
        { key = "resto", name = "Restoration", short = "Resto", role = "HEALER", match = { "Restoration" }, specs = { 3 },
          items = {
            E(2, 13511, 274276),                  -- Distilled Wisdom; Natural Swiftness in the Hyjal raids
            E(6, 250333),                         -- Greater Cleric's
            E(3, 13447),                          -- Elixir of the Sages
            E(6, 250341),
            HEALER_FOOD,
            E(3, 20748, 20747, 20749),            -- mana oil (Method, 13 Dec: Lesser Mana Oil or Wizard Oil)
            E(5, 250949),
            E(3, 18253),                          -- Major Rejuvenation (Method, 13 Dec)
            MANA, RUNES,
            E(5, 17026),
          } },
    },

    MAGE = {
        { key = "fire", name = "Fire", short = "Fire", role = "DAMAGER", match = { "Fire" }, specs = { 2 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 250341),
            E(6, 250338, 250337),                 -- Sages (Method) or Owl (RankedBoost)
            E(6, 6373),
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(3, 277500),                         -- Scroll of Imbue Greater Flame
            E(5, 250937),
            MANA, E(5, 12662, 20520),
            E(20, 17020), E(5, 17032),
          } },
        { key = "frost", name = "Frost", short = "Frost", role = "DAMAGER", match = { "Frost" }, specs = { 3 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 250341),
            E(6, 250338, 250337),
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(3, 277501),                         -- Scroll of Imbue Greater Frost
            E(5, 250937),
            MANA, E(5, 12662, 20520),
            E(20, 17020), E(5, 17032),
          } },
        { key = "arcane", name = "Arcane", short = "Arcane", role = "DAMAGER", match = { "Arcane" }, specs = { 1 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 250341),
            E(6, 250338, 250337),
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(3, 277502),                         -- Scroll of Imbue Precision
            E(5, 250937),
            MANA, E(5, 12662, 20520),
            E(20, 17020), E(5, 17032),
          } },
    },

    WARLOCK = {
        { key = "warlock", name = "Warlock (all specs)", short = "Warlock", role = "DAMAGER",
          match = { "Affliction", "Demonology", "Destruction" }, specs = { 1, 2, 3 },
          items = {
            E(2, 13512, 274274),                  -- Supreme Power; Natural Aggression in the Hyjal raids
            E(3, 13454),
            E(6, 9264),                           -- Shadow Power
            E(6, 250337),                         -- Owl (optional per Method)
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(5, 250937),
            MANA, E(5, 12662, 20520),
            E(3, 20008),                          -- Living Action
          } },
    },

    PRIEST = {
        { key = "shadow", name = "Shadow", short = "Shadow", role = "DAMAGER", match = { "Shadow" }, specs = { 3 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 9264),
            E(6, 250337),
            E(6, 250341),
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(5, 250937),
            MANA, RUNES,
            E(20, 17029),
          } },
        { key = "healer", name = "Holy / Discipline", short = "Healer", role = "HEALER",
          match = { "Holy", "Discipline" }, specs = { 1, 2 },
          items = {
            E(2, 13511, 274276),
            E(6, 250333),
            E(6, 250341, 20007),
            E(6, 250338, 250337),                 -- Sages (Method, 16 Dec: optional, for the crit), Owl
            E(8, 249870, 249876, 250066, 250067), -- Sage's Tea, Wicked Smoothie, Int food (Method, 16 Dec)
            E(3, 20748, 20749),
            E(5, 250949),
            MANA, RUNES,
            E(20, 17029),
          } },
    },

    SHAMAN = {
        { key = "ele", name = "Elemental", short = "Ele", role = "DAMAGER", match = { "Elemental" }, specs = { 1 },
          items = {
            E(2, 13512),
            E(3, 13454),
            E(6, 250343),
            E(6, 250337),
            E(6, 250341),
            CASTER_FOOD,
            E(3, 20749, 20750),
            E(5, 250937),
            MANA, RUNES,
            E(5, 17030),
          } },
        { key = "enh", name = "Enhancement", short = "Enh", role = "DAMAGER", match = { "Enhancement" }, specs = { 2 },
          items = {
            E(2, 13512, 13510, 274275),           -- Supreme Power (Method), Titans (RankedBoost)
            E(6, 250351),
            E(6, 13452),
            E(3, 9206),                           -- Greater Strength
            E(8, 13934, 13932, 250071),
            E(5, 250943, 250937),
            E(5, 13444),
            E(5, 17030),
          } },
        { key = "resto", name = "Restoration", short = "Resto", role = "HEALER", match = { "Restoration" }, specs = { 3 },
          items = {
            E(2, 13511, 274276),
            E(6, 250333),
            E(6, 250341),
            E(6, 250337),
            E(6, 250338),
            HEALER_FOOD,
            E(3, 20748, 20749),
            E(5, 250949),
            MANA, RUNES,
            E(5, 17030),
          } },
    },

    PALADIN = {
        { key = "holy", name = "Holy", short = "Holy", role = "HEALER", match = { "Holy" }, specs = { 1 },
          items = {
            E(2, 13511),
            E(6, 250333),
            E(6, 250341),
            E(8, 249870, 238639),                 -- Sage's Tea or Sunrise Omelette (Method)
            E(3, 20749, 20748),
            E(5, 250949),
            MANA, RUNES,
            E(20, 21177),
          } },
        { key = "prot", name = "Protection", short = "Prot", role = "TANK", match = { "Protection" }, specs = { 2 },
          items = {
            E(2, 13510, 13512, 274275),
            E(6, 250329),
            E(3, 13454),
            E(6, 250341),
            E(8, 250068, 13935),                  -- Turtle Stew for stamina, Baked Salmon for threat
            E(3, 20750, 3829, 3824, 20749),
            E(5, 250937),
            E(5, 13455),
            E(3, 5634),
            E(5, 13444),
            E(5, 13446),
            E(20, 21177),
          } },
        { key = "ret", name = "Retribution", short = "Ret", role = "DAMAGER", match = { "Retribution" }, specs = { 3 },
          items = {
            E(2, 13512, 274275, 13510),
            E(6, 250351),
            E(3, 13454),
            E(6, 250341),
            E(3, 246948, 12820),
            E(8, 13935, 13933, 13934),            -- spell power food (Method) or attack power
            E(3, 20749, 18262),
            E(5, 250943, 250937),
            MANA, RUNES,
            E(20, 21177),
          } },
    },
}

---------------------------------------------------------------------------
-- Raid extras (on top of the kit). Barrow Deeps and Hyjal Summit have no
-- published boss details yet, so their lists start empty; their instance IDs
-- aren't known either, so they're found by zone name until they are.
---------------------------------------------------------------------------
D.RAIDS = {
    { key = "ony", name = "Onyxia's Lair", short = "Onyxia", instanceID = 249, names = { "Onyxia's Lair" },
      items = {
        E(1, 16309),                              -- Drakefire Amulet: every raider carries it to enter
        E(4, 13457),                              -- Greater Fire Protection
      },
      note = "Build fire resistance (Flask of Chromatic Resistance and Juju Ember help). Protection potions last only 2 minutes in Forever: drink one as Phase 2 starts." },
    { key = "hyjal", name = "Hyjal Summit", short = "Hyjal", names = { "Hyjal Summit" },
      items = {},
      note = "Natural flasks give their 2% bonus here. No boss details published yet." },
    { key = "barrow", name = "Barrow Deeps", short = "Barrow", names = { "Barrow Deeps", "The Barrow Deeps" },
      items = {},
      note = "Natural flasks give their 2% bonus here. No boss details published yet." },
}
