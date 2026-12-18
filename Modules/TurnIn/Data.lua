-- Turn-ins data: repeatable quests that take items you carry, by group.
--
-- Every quest ID, name and requirement and every item ID below was checked on
-- Wowhead's WoW Forever database (nether.wowhead.com/tooltip/<quest|item>/<id>
-- ?dataEnv=16). A requirement with no count there is 1. Counts the game shows
-- when the quest opens are saved and win over these (Turn-ins `db.reqs`).
--
-- TURNINS[i] = {
--   name     the quest's title (gossip and greeting lists are matched on it, then on ids)
--   ids      quest IDs that are this turn-in (one per NPC or faction)
--   group    heading on the page
--   faction  "Alliance" | "Horde" when only one side gets it (the page hides the other)
--   items    { { itemID, count, name }, ... } all needed for one hand-in
--   off      true: starts switched off (it takes items with other uses)
--   why      shown in the row tooltip: why it starts off, or anything to know
-- }
-- Order matters: when an NPC offers several you can do, the first one listed wins.

local _, CF = ...
local D = {}
CF.TURNIN = D

D.GROUPS = { "Argent Dawn", "Alterac Valley", "Timbermaw Hold", "Cenarion Circle", "Thorium Brotherhood",
    "Zandalar Tribe", "Darkmoon Faire", "Ravenholdt", "Feralas", "Winter Veil", "Learned" }

local T3 = "The same 30 items make Naxxramas armor (the \"... Doesn't Make Itself\" quests), so it starts off."
local MATS = "It takes items with other uses, so it starts off."

D.TURNINS = {
    -- Argent Dawn: Light's Hope Chapel, Chillwind Camp, The Bulwark
    { name = "Corruptor's Scourgestones", ids = { 5404, 5406, 5508 }, group = "Argent Dawn",
      items = { { 12843, 1, "Corruptor's Scourgestone" } } },
    { name = "Invader's Scourgestones", ids = { 5403, 5407, 5509 }, group = "Argent Dawn",
      items = { { 12841, 10, "Invader's Scourgestone" } } },
    { name = "Minion's Scourgestones", ids = { 5402, 5408, 5510 }, group = "Argent Dawn",
      items = { { 12840, 20, "Minion's Scourgestone" } } },
    { name = "Crypt Fiend Parts", ids = { 9125 }, group = "Argent Dawn", off = true, why = T3,
      items = { { 22525, 30, "Crypt Fiend Parts" } } },
    { name = "Bone Fragments", ids = { 9127 }, group = "Argent Dawn", off = true, why = T3,
      items = { { 22526, 30, "Bone Fragments" } } },
    { name = "Core of Elements", ids = { 9129 }, group = "Argent Dawn", off = true, why = T3,
      items = { { 22527, 30, "Core of Elements" } } },
    { name = "Dark Iron Scraps", ids = { 9132 }, group = "Argent Dawn", off = true, why = T3,
      items = { { 22528, 30, "Dark Iron Scraps" } } },
    { name = "Savage Fronds", ids = { 9137 }, group = "Argent Dawn", off = true, why = T3,
      items = { { 22529, 30, "Savage Frond" } } },

    -- Alterac Valley (bigger hand-ins before the single ones at the same NPC)
    { name = "Crystal Cluster", ids = { 7386 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17423, 5, "Storm Crystal" } } },
    { name = "Ivus the Forest Lord", ids = { 6881 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17423, 1, "Storm Crystal" } } },
    { name = "A Gallon of Blood", ids = { 7385 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17306, 5, "Stormpike Soldier's Blood" } } },
    { name = "Lokholar the Ice Lord", ids = { 6801 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17306, 1, "Stormpike Soldier's Blood" } } },
    { name = "Armor Scraps", ids = { 7223 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17422, 20, "Armor Scraps" } } },
    { name = "More Armor Scraps", ids = { 6781 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17422, 20, "Armor Scraps" } } },
    { name = "Enemy Booty", ids = { 7224 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17422, 20, "Armor Scraps" } } },
    { name = "More Booty!", ids = { 6741 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17422, 20, "Armor Scraps" } } },
    { name = "Irondeep Supplies", ids = { 5892, 6985 }, group = "Alterac Valley",
      items = { { 17522, 10, "Irondeep Supplies" } } },
    { name = "Coldtooth Supplies", ids = { 5893, 6982 }, group = "Alterac Valley",
      items = { { 17542, 10, "Coldtooth Supplies" } } },
    { name = "Ram Riding Harnesses", ids = { 7026 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17643, 1, "Frostwolf Hide" } } },
    { name = "Ram Hide Harnesses", ids = { 7002 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17642, 1, "Alterac Ram Hide" } } },
    { name = "Call of Air - Ichman's Fleet", ids = { 6943 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17504, 1, "Frostwolf Commander's Medal" } } },
    { name = "Call of Air - Vipore's Fleet", ids = { 6941 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17503, 1, "Frostwolf Lieutenant's Medal" } } },
    { name = "Call of Air - Slidore's Fleet", ids = { 6942 }, group = "Alterac Valley", faction = "Alliance",
      items = { { 17502, 1, "Frostwolf Soldier's Medal" } } },
    { name = "Call of Air - Mulverick's Fleet", ids = { 6827 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17328, 1, "Stormpike Commander's Flesh" } } },
    { name = "Call of Air - Jeztor's Fleet", ids = { 6826 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17327, 1, "Stormpike Lieutenant's Flesh" } } },
    { name = "Call of Air - Guse's Fleet", ids = { 6825 }, group = "Alterac Valley", faction = "Horde",
      items = { { 17326, 1, "Stormpike Soldier's Flesh" } } },

    -- Timbermaw Hold
    { name = "Feathers for Grazle", ids = { 8466 }, group = "Timbermaw Hold",
      items = { { 21377, 5, "Deadwood Headdress Feather" } } },
    { name = "Feathers for Nafien", ids = { 8467 }, group = "Timbermaw Hold",
      items = { { 21377, 5, "Deadwood Headdress Feather" } } },
    { name = "Beads for Salfa", ids = { 8469 }, group = "Timbermaw Hold",
      items = { { 21383, 5, "Winterfall Spirit Beads" } } },

    -- Cenarion Circle
    { name = "Encrypted Twilight Texts", ids = { 8319 }, group = "Cenarion Circle",
      items = { { 20404, 10, "Encrypted Twilight Text" } } },
    { name = "Salve via Hunting", ids = { 5882, 5887 }, group = "Cenarion Circle",
      items = { { 11515, 6, "Corrupted Soul Shard" } } },
    { name = "Salve via Mining", ids = { 5883, 5888 }, group = "Cenarion Circle",
      items = { { 11513, 4, "Tainted Vitriol" } } },
    { name = "Salve via Gathering", ids = { 5884, 5889 }, group = "Cenarion Circle",
      items = { { 11514, 4, "Fel Creep" } } },
    { name = "Salve via Skinning", ids = { 5885, 5890 }, group = "Cenarion Circle",
      items = { { 11512, 5, "Patch of Tainted Skin" } } },

    -- Thorium Brotherhood
    { name = "Gaining Acceptance", ids = { 7737 }, group = "Thorium Brotherhood",
      items = { { 18945, 4, "Dark Iron Residue" } } },
    { name = "Restoring Fiery Flux Supplies via Kingsblood", ids = { 7736 }, group = "Thorium Brotherhood",
      off = true, why = MATS, items = { { 18944, 2, "Incendosaur Scale" }, { 3356, 4, "Kingsblood" } } },
    { name = "Restoring Fiery Flux Supplies via Iron", ids = { 8241 }, group = "Thorium Brotherhood",
      off = true, why = MATS, items = { { 18944, 2, "Incendosaur Scale" }, { 3575, 4, "Iron Bar" } } },
    { name = "Restoring Fiery Flux Supplies via Heavy Leather", ids = { 8242 }, group = "Thorium Brotherhood",
      off = true, why = MATS, items = { { 18944, 2, "Incendosaur Scale" }, { 4234, 10, "Heavy Leather" } } },

    -- Zandalar Tribe (Yojamba Isle)
    { name = "Zulian, Razzashi, and Hakkari Coins", ids = { 8195 }, group = "Zandalar Tribe",
      items = { { 19698, 1, "Zulian Coin" }, { 19699, 1, "Razzashi Coin" }, { 19700, 1, "Hakkari Coin" } } },
    { name = "Gurubashi, Vilebranch, and Witherbark Coins", ids = { 8238 }, group = "Zandalar Tribe",
      items = { { 19701, 1, "Gurubashi Coin" }, { 19702, 1, "Vilebranch Coin" }, { 19703, 1, "Witherbark Coin" } } },
    { name = "Sandfury, Skullsplitter, and Bloodscalp Coins", ids = { 8239 }, group = "Zandalar Tribe",
      items = { { 19704, 1, "Sandfury Coin" }, { 19705, 1, "Skullsplitter Coin" }, { 19706, 1, "Bloodscalp Coin" } } },

    -- Darkmoon Faire (tickets)
    { name = "Small Furry Paws", ids = { 7899 }, group = "Darkmoon Faire",
      items = { { 5134, 5, "Small Furry Paw" } } },
    { name = "Torn Bear Pelts", ids = { 7900 }, group = "Darkmoon Faire",
      items = { { 11407, 5, "Torn Bear Pelt" } } },
    { name = "Soft Bushy Tails", ids = { 7901 }, group = "Darkmoon Faire",
      items = { { 4582, 5, "Soft Bushy Tail" } } },
    { name = "Vibrant Plumes", ids = { 7902 }, group = "Darkmoon Faire",
      items = { { 5117, 5, "Vibrant Plume" } } },
    { name = "Evil Bat Eyes", ids = { 7903 }, group = "Darkmoon Faire",
      items = { { 11404, 10, "Evil Bat Eye" } } },
    { name = "Glowing Scorpid Blood", alt = { "More Glowing Scorpid Blood" }, ids = { 8222, 8223 },
      group = "Darkmoon Faire", items = { { 19933, 10, "Glowing Scorpid Blood" } } },

    -- Ravenholdt
    { name = "Junkboxes Needed", ids = { 8249 }, group = "Ravenholdt",
      items = { { 16885, 5, "Heavy Junkbox" } } },

    -- Feralas (Gadgetzan's goblins in the Twin Colossals)
    { name = "Again With the Zapped Giants", ids = { 7725 }, group = "Feralas",
      items = { { 18956, 10, "Miniaturization Residue" } } },
    { name = "Refuel for the Zapping", ids = { 7726 }, group = "Feralas",
      items = { { 18958, 6, "Water Elemental Core" } } },

    -- Winter Veil
    { name = "Treats for Great-father Winter", alt = { "Treats for Greatfather Winter" }, ids = { 6962, 7025 },
      group = "Winter Veil", off = true, why = MATS, items = { { 17197, 5, "Gingerbread Cookie" } } },
}
