-- before: ConvrgeForeverDB = { modules = { best = true } }
-- Reading what an item gives: from the client's lines, another language's, effects over time, and who can use what.
local X = CF_NS.Best
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local function Read(...) local s, e = {}, {}; for _, l in ipairs({ ... }) do local _, t = X.ReadLine(l, s); if t then e[#e + 1] = t end end return s, e end
local s, e = Read("+7 Stamina", "168 Armor", "+30 Armor", "Speed 1.90", "(41.84 damage per second)", "44 - 115 Damage", "+8 Fire Resistance",
    "Equip: Improves your chance to hit by 1.0%.", "Equip: Improves your chance to get a critical strike by 2.0%.", "|cff00ff00Equip: +12 Attack Power.|r",
    "Equip: Increases healing done by up to 44 and damage done by up to 15 for all magical spells and effects.",
    "Restores +4 mana per 5 sec.", "Equip: Restores 3 Mana per 5 sec.", "Equip: Does something odd.", "(2) Set: +20 Stamina", "+41 Ranged Attack Power")
assert(s.STA == 7 and s.armor == 198 and s.speed == 1.9 and s.dps == 41.84 and s.RFIRE == 8 and s.HIT == 1 and s.CRIT == 2 and s.AP == 12)
assert(s.HEAL == 44 and s.DMG == 15 and s.MP5 == 7 and s.RAP == 41 and #e == 1 and e[1]:find("odd"))
assert(Read("+1,234 Armor").armor == 1234 and Read("+1.234 Armor").armor == 1234)
-- Averages
local function Avg(t) local a, all = X.EffectAverage(t); return a, all end
assert(math.abs(Avg("Use: Increases damage and healing done by magical spells and effects by up to 175 for 15 sec. (1 Min, 30 Sec Cooldown)").DMG - 175 / 6) < 0.01)
assert(math.abs(Avg("Use: Increases your melee and ranged attack power by 280. Effect lasts for 20 sec. (2 Min Cooldown)").AP - 280 / 6) < 0.01)
assert(math.abs(Avg("Use: Restores 500 mana. (3 Min Cooldown)").MP5 - 500 * 5 / 180) < 0.01)
for _, t in ipairs({ "Chance on hit: Stuns target for 3 sec.", "Use: Increases Attack Power by 55 for 15 sec. This effect is doubled in Volcanic areas. (5 Min Cooldown)",
    "Use: Increases your armor by 100 for 20 sec. Every time you take damage, this bonus is reduced by 10. (2 Min Cooldown)", "Use: Increases Attack Power by 55 for 15 sec." }) do assert(not Avg(t), t) end
-- An item we don't list: asked of the client, nil until it's there, the enchant left out
local ID, LOADED, ASKED = 900001, false, nil
C_Item.IsItemDataCachedByID = function() return LOADED end
C_Item.RequestLoadItemDataByID = function(id) ASKED = id end
C_Item.GetItemInfoInstant = function(id) id = X.ItemID(id) or id; return id, "", "", "INVTYPE_2HWEAPON", 134400, 2, 8 end
C_Item.GetItemInfo = function() return "Odd Blade", "", 3, 40, 35, "", "", 1, "INVTYPE_2HWEAPON", 1, 1, 2, 8, 1, 0, nil end
local HOW
C_TooltipInfo.GetItemByID = function() HOW = "id" return { lines = { { leftText = "Odd Blade" }, { leftText = "+9 Strength" }, { leftText = "100 - 150 Damage", rightText = "Speed 3.00" } } } end
C_TooltipInfo.GetHyperlink = function(l) HOW = l return { lines = { { leftText = "Odd Blade of the Bear" }, { leftText = "+5 Stamina" } } } end
assert(X.Stats(ID) == nil and ASKED == ID); LOADED = true
assert(X.Stats("item:900001:1900::::::0:60").STR == 9 and HOW == "id" and X.Stats(ID).speed == 3)
assert(X.Stats("|cff|Hitem:900001:1900:::::25:7:60|h[x]|h|r").STA == 5 and HOW:find("^item:900001::") and HOW:find(":25:"), HOW)
-- Who
local ok, _, why = X.Usable(ID, "MAGE.fire"); assert(not ok and why == "type")
assert(X.Usable(ID, "WARRIOR.arms") and select(3, X.Usable(ID, "WARRIOR.arms", 20)) == "level")
assert(not X.Usable(16733, "MAGE.fire") and not X.Usable(22478, "WARRIOR.fury") and X.Usable(18814, "MAGE.fire"))
assert(select(3, X.Usable(16733, "WARRIOR.prot", 39)) == "skill")
assert(#X.Slots(19019, "ROGUE.combat") == 2 and #X.Slots(19019, "WARRIOR.prot") == 1 and #X.Slots(18814) == 1)
assert(not X.DualWields("SHAMAN.resto") and X.DualWields("SHAMAN.enhancement"))
