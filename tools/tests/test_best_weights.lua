-- before: ConvrgeForeverDB = { modules = { best = true } }
-- Weights, caps, comparing with what's worn, weights as text, and the healer's sums. The stub plays a shaman.
local CF = CF_NS
local X = CF.Best
UnitLevel = function() return 60 end
local function L(id) return ("|cffffffff|Hitem:%d::::::::60:::::::|h[x]|h|r"):format(id) end
local WORN = {}
GetInventoryItemLink = function(_, slot) return WORN[slot] and L(WORN[slot]) end
local function Wear(t) WORN = t; T.fire("PLAYER_EQUIPMENT_CHANGED", 1, false); T.run(1) end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M = CF.modules.best
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
    assert(#X.Specs(class) >= 3)
    for _, s in ipairs(X.Specs(class)) do
        for _, lvl in ipairs({ 1, 15, 40, 59, 60 }) do for k, v in pairs(X.Weights(s.key, lvl)) do assert(v > 0 and v < 100 and X.STAT_NAMES[k], s.key .. k) end end
        local w = X.Weights(s.key, 60)
        assert(s.role == "healer" and w.HEAL == 1 or s.role == "caster" and w.DMG == 1 or s.role == "tank" and w.STA == 1 or w.AP == 1)
        if s.role == "caster" then assert(w.HIT > w.CRIT and w.CRIT > w.INT and w.DMG > w.INT) end
    end
end
assert(X.Weights("WARRIOR.fury").STR > X.Weights("WARRIOR.fury").AGI and X.Weights("ROGUE.combat").AGI > X.Weights("ROGUE.combat").STR)
-- Spec: by hand or by talents
assert(X.Spec() == "SHAMAN.enhancement"); X.SetSpec("MAGE.fire"); assert(X.Spec() == "SHAMAN.enhancement", "not another class's")
local told = 0; X.OnChange(function() told = told + 1 end)
X.SetSpec("SHAMAN.elemental"); X.SetSpec("SHAMAN.elemental"); assert(X.Spec() == "SHAMAN.elemental" and told == 0); T.run(1); assert(told == 1)
-- Caps: hit past what's needed is worth nothing to a caster
local caps = X.Caps("SHAMAN.elemental", 60); assert(caps.HIT[1] == 17)
local one = X.Weights("SHAMAN.elemental").HIT
assert(math.abs(X.Worth({ HIT = 20 }, "SHAMAN.elemental") - 17 * one) < 0.01 and math.abs(X.Worth({ HIT = 5 }, "SHAMAN.elemental", nil, { HIT = 15 }) - 2 * one) < 0.01)
-- Comparing
Wear({ [2] = 18205 })
local c = assert(X.Compare(18814)); assert(c.slot == 2 and c.gain > 0 and c.percent > 0 and c.over == L(18205) and not c.unknown == false)
Wear({ [2] = 18814 }); c = X.Compare(18814); assert(c.gain == 0 and c.worn); c = X.Compare(18205); assert(c.gain < 0)
Wear({ [11] = 18205 }); Wear({ [11] = 19147 }); local ring = 19138
if X.Item(ring) and X.Item(19147) then c = X.Compare(ring); assert(c.slot == 12 and not c.over, "the empty finger first") end
-- A two-hander against two hands: both are given up; a one-hander against it takes the bag's shield along
local two, shield, mace
X.EachItem(16, function(i) local s = X.ItemStats(i); if i.hand == "two" and i.type == 10 and i.need == 60 and not i.unique and (s.DMG or 0) > 20 then two = two or i.id end; if i.hand ~= "two" and i.type == 4 and not i.classes and (s.DMG or 0) > 5 then mace = mace or i.id end end)
X.EachItem(17, function(i) if i.hand == "shield" and (X.ItemStats(i).INT or 0) > 5 and not i.side then shield = shield or i.id end end)
Wear({ [16] = mace, [17] = shield }); c = X.Compare(two)
local parts = X.Worth((X.GearStats({ [16] = two }))) - X.Worth((X.GearStats({ [16] = mace, [17] = shield }))); assert(math.abs(c.gain - parts) < 0.01 and c.slot == 16)
Wear({ [16] = two }); c = X.Compare(mace); assert(c.alone and not c.with)
C_Container.GetContainerNumSlots = function(b) return b == 0 and 1 or 0 end; C_Container.GetContainerItemLink = function() return L(shield) end
T.fire("BAG_UPDATE_DELAYED"); T.run(0.2); local d = X.Compare(mace); assert(d.with == L(shield) and d.gain > c.gain and not d.alone)
-- Set bonuses count from the piece that completes them
local set = X.Set(X.Item(16733).set); local worn = {}
for i = 1, set.bonus[1].n do local it = X.Item(set.pieces[i]); worn[it.slot] = L(it.id) end
local all = X.GearStats(worn); local alone = {}
for _, l in pairs(worn) do for k, v in pairs(X.Stats(l)) do if type(v) == "number" and k ~= "set" then alone[k] = (alone[k] or 0) + v end end end
local more; for k, v in pairs(set.bonus[1].stats) do if type(v) == "number" then more = true; assert(math.abs(all[k] - (alone[k] or 0) - v) < 0.01, k) end end
assert(more or set.bonus[1].unknown)
-- Your own numbers: only while the feature is on
X.SetWeight("SHAMAN.elemental", "INT", 5); assert(X.Weights("SHAMAN.elemental").INT < 1)
local f = CF:Feature("best", "weights"); f:Set(true); assert(X.Weights("SHAMAN.elemental").INT == 5)
local text = X.ExportWeights("SHAMAN.elemental"); local pawn = X.ExportWeights("SHAMAN.elemental", true)
X.ResetWeights("SHAMAN.elemental"); assert(X.Weights("SHAMAN.elemental").INT < 1)
assert(X.ImportWeights(text, "SHAMAN.resto")); assert(X.Weights("SHAMAN.elemental").INT == 5); X.ResetWeights("SHAMAN.elemental")
assert(pawn:find("^%( Pawn: v1: \"") and X.ImportWeights(pawn, "SHAMAN.elemental") and X.Weights("SHAMAN.elemental").INT == 5); X.ResetWeights("SHAMAN.elemental")
assert(X.ImportWeights('( Pawn: v1: "a": Class=Shaman, SpellPower=1, HitRating=9.5, Nonsense=4, Crit=-3, Mp5=1e99 )', "SHAMAN.elemental") == 3)
local w = X.Weights("SHAMAN.elemental"); assert(w.DMG == 1 and w.HEAL == 1 and w.HIT == 9.5 and w.STA == 0)
X.ResetWeights("SHAMAN.elemental")
for _, bad in ipairs({ "", "hello", text:sub(1, -9), '( Pawn: v1: "a": Class=Mage, Intellect=1 )', '( Pawn: v1: "a": Foo=1 )' }) do local n, why = X.ImportWeights(bad, "SHAMAN.elemental"); assert(not n and why, bad) end
f:SetOpt("stage", "pvp"); assert(X.Caps("SHAMAN.elemental", 60).HIT[1] == 4)
-- Healer: 100 mana a heal of 1000 every 3 seconds
UnitPowerMax = function() return 3000 end
GetManaRegen = function() return 20, 2 end
GetManaRegenFromSpirit = function() return 18, 1 end
UnitStat = function() return 100, 100 end
GetSpellBonusHealing = function() return 350 end
C_Spell.GetSpellInfo = function() return { name = "Healing Wave", spellID = 1, castTime = 3500 } end
C_Spell.GetSpellDescription = function() return "Heals a friendly target for 900 to 1,100." end
CF.Class.ManaCost = function() return 100 end
local h = CF:Feature("best", "healer"); h:Set(true); T.run(1)
local p = assert(X.HealPlan()); assert(p.short and p.heal == 1350 and p.casts == 36 and p.wanted == 100)
-- 60 mana more is 0.6 heals of 1350; one healing more is 36
assert(math.abs(p.mp5 - 0.6 * 1350 / 36) < 0.01 and math.abs(p.spi - p.mp5 * 0.05) < 0.01)
assert(math.abs(X.Weights("SHAMAN.resto").MP5 - p.mp5) < 0.01 and X.HealWords():find("36 of the 100"))
h:SetOpt("minutes", 1); p = X.HealPlan(); assert(not p.short and p.mp5 == 0 and X.HealWords():find("to the end"))
-- The page
CF.Open("best", "weights"); T.run(1); f:Set(false); T.run(1); f:Set(true); h:Set(false); T.run(1)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); X.Changed(); T.run(1); assert(X.Weights()); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
