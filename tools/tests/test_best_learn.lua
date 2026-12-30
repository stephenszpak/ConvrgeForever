-- before: ConvrgeForeverDB = { modules = { best = true }, best = { learnedItems = { [900010] = "1;900010;Saved Helm;4;70;60;p;1;p;;S20T10;Equip: Does something.", [900011] = "1;900011;Bad;9;70;60;p;1;p;;S20", [900012] = "1;900012;Bad;4;70;60;p;1;p;;S20?5", [900013] = 5, [900014] = "1;1;Bad;4;70;60;p;1;p;;S20", [18814] = "2;18814;Fake;4;78;60;;;p;;d999" } } }
-- What isn't in our data is learned from links the client shows, checked, kept, and ranked like the rest.
local CF = CF_NS
local X = CF.Best
local KNOWN = { [900001] = { "Helm of Odd Wrath", 4, "INVTYPE_HEAD", 4, 4, { "+30 Strength", "+20 Stamina", "600 Armor", "Unique-Equipped", "Classes: Warrior, Paladin", "Equip: Improves your chance to hit by 1.0%.", "Equip: Odd; things|happen." } },
    [900002] = { "Random Sword", 3, "INVTYPE_WEAPON", 2, 7, { "<Random additional stats>", "Speed 2.00", "(40.0 damage per second)" } },
    [900003] = { "Plain Vest", 3, "INVTYPE_CHEST", 4, 1, { "50 Armor" } }, [900004] = { "Weak Green Neck", 2, "INVTYPE_NECK", 4, 0, { "+1 Strength" } },
    [900005] = { "Great Green Neck", 2, "INVTYPE_NECK", 4, 0, { "+90 Strength" } }, [900006] = { "Shield of Odds", 3, "INVTYPE_SHIELD", 4, 6, { "2000 Armor", "40 Block", "+9 Stamina" } } }
local LOADED = false
local function K(id) return KNOWN[X.ItemID(id) or id] end
C_Item.GetItemInfoInstant = function(id) local k = K(id); if k then return X.ItemID(id), "", "", k[3], 1, k[4], k[5] end return id, "", "", "", 1, 0, 0 end
C_Item.GetItemInfo = function(id) local k = K(id); if k then return k[1], "", k[2], 72, 60, "", "", 1, k[3], 1, 1, k[4], k[5], 1, 0, nil end end
C_Item.IsItemDataCachedByID = function() return LOADED end
C_TooltipInfo.GetItemByID = function(id) local k, l = K(id), {}; if not k then return end l[1] = { leftText = k[1] }; for _, t in ipairs(k[6]) do l[#l + 1] = { leftText = t } end return { lines = l } end
local function L(id, suffix) return ("|cffffffff|Hitem:%d::::::%s::60|h[x]|h|r"):format(id, suffix or "") end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local db = CF.db.best
-- Saved ones: checked, and ours wins
local it = assert(X.Item(900010)); assert(it.learned and it.name == "Saved Helm" and it.classes.WARRIOR and not it.unsourced and X.ItemStats(it).STR == 20 and X.ItemStats(it).unknown[1] == "Equip: Does something.")
for _, id in ipairs({ 900011, 900012, 900013, 900014 }) do assert(not X.Item(id) and db.learnedItems[id] == nil, id) end
assert(X.Item(18814).name == "Choker of the Fire Lord" and not db.learnedItems[18814])
-- Nothing while every feature is off
X.Learn(L(900001)); LOADED = true; T.run(4); assert(not db.learnedItems[900001]); LOADED = false
CF:Feature("best", "weights"):Set(true)
local told = 0; X.OnChange(function() told = told + 1 end)
T.fire("CHAT_MSG_LOOT", "You receive loot: " .. L(900001) .. "."); T.run(2); assert(not X.Item(900001), "not loaded yet")
LOADED = true; T.combat = true; T.run(3); assert(not X.Item(900001), "not in a fight"); T.combat = false; T.run(3)
it = assert(X.Item(900001)); local s = X.ItemStats(it)
assert(it.learned and it.slot == 1 and it.type == "plate" and it.unique and it.classes.PALADIN and not it.classes.MAGE and not it.unsourced and it.level == 72 and told >= 1)
assert(s.STR == 30 and s.HIT == 1 and s.armor == 600 and s.unknown[1]:find("Odd") and X.Stats(900001).STR == 30 and X.Usable(900001, "WARRIOR.arms") and not X.Usable(900001, "MAGE.fire"))
local n = 0; X.EachItem(1, function(i) if i.learned then n = n + 1 end end); assert(n == 2, n)
-- Not: random gear, gear without stats, weak greens; a good green and a shield from the bags are
C_Container.GetContainerNumSlots = function(b) return b == 0 and 5 or 0 end
C_Container.GetContainerItemLink = function(_, i) return ({ L(900002, 25), L(900003), L(900004), L(900005), L(900006) })[i] end
C_Container.GetContainerItemID = function(...) return tonumber((C_Container.GetContainerItemLink(...) or ""):match("item:(%d+)")) end
T.fire("BAG_UPDATE_DELAYED"); T.run(6)
X.SetSpec(nil); assert(not X.Item(900002) and not X.Item(900003) and not X.Item(900004) and X.Item(900005) and X.Item(900006).hand == "shield")
-- What was written reads back the same
local text = db.learnedItems[900001]; assert(text:find("^1;900001;Helm of Odd Wrath;4;72;60;p;3;u;") and not text:find("|", 1, true))
