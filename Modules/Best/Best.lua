-- Upgrades & Best In Slot: what stats are worth to you, what that makes of an item, the best
-- there is for each slot and where it's from, a gear score, and the character and inspect windows.
-- This file is the module and its pages; the features are in the other files here, made with
-- CF:NewFeature("best", { page = ... }).
--
--   X.Command(word, fn, usage)   a word after "/cf best", and after "/cf" itself
--
-- Slots are the game's inventory slots: 1 head, 2 neck, 3 shoulder, 5 chest, 6 waist, 7 legs, 8 feet,
-- 9 wrist, 10 hands, 11 and 12 rings, 13 and 14 trinkets, 15 back, 16 main hand, 17 off hand, 18 ranged.
-- A spec is a key such as "MAGE.fire" (one class can have several per tree, "DRUID.bear").
--
-- Weights.lua and Stats.lua (all of it works with no feature on):
--   X.Specs(class)           { { key, class, name, role = "tank"|"healer"|"melee"|"ranged"|"caster", tree }, ... }
--   X.Spec()                 this character's: picked by hand, else by talents; X.SetSpec(key or nil)
--   X.Weights(spec)          { STAT = worth of one point } (the player's own changes over ours)
--   X.Stats(item)            { STAT = n, dps =, speed =, armor =, set =, unknown = { effects we can't weigh } }
--                            for an item ID or link; nil while the game loads it
--   X.Usable(item, spec)     true, or false and why (class, armor type, level, skill)
--   X.Score(item, spec)      a number to compare items of one slot by; nil when it can't be told
--   X.Compare(item, spec)    { gain (score), percent (of all your gear), slot, over = link of what it would
--                            replace, unknown = true when effects we can't weigh are in it }: against what's worn,
--                            the weaker ring or trinket, main hand with off hand against two-handed
--   X.Caps(spec, level)      where a stat stops paying off; X.EffectAverage(text), X.Worth, X.GearStats: see the files
--   X.OnChange(fn)           fn() when spec, weights or worn gear changed, not more than twice a second
-- Items.lua with ItemData.lua: every piece worth listing
--   X.Item(itemID)           { id, name, slot, quality, level (item), need (level), class limits, ... } or nil
--   X.EachItem(slot, fn)     fn(item); gear met in the game that the data lacks is in it too (learned = true)
-- Sources.lua with SourceData.lua:
--   X.Sources(itemID)        { { kind = "boss"|"trash"|"quest"|"vendor"|"craft"|"rep"|"pvp"|"world", name, where,
--                            map, x, y, chance, cost, side, classic = true (known from WoW Classic only) }, ... }
-- Lists.lua:
--   X.Rank(slot, spec, o)    the best for a slot, best first: { { item, score, sources }, ... };
--                            o = { level, phase, pvp, noRaid, side }; see Lists.lua. By default only raids that are open
--   X.Place(itemID, spec)    its place in that ranking, or nil
--   X.Wanted(itemID)         a few words when it's on the player's own list or a pick, else nil
--   X.OpenSlot(slot, spec)   the best in slot window at that slot (Window.lua)
-- Tips.lua: X.Judge, X.OnJudge; Marks.lua: X.MarkText, X.RollText, X.BuyText; Slots.lua: X.Average, X.WornSets;
-- Character.lua: X.CapList(role), the caps in words. X.* names are shared by all files here: look before adding one.
-- Score.lua:
--   X.GearScore(unit or items)   our number for a character's gear, and whether all of it could be read

local _, CF = ...
local M = CF:NewModule("best", {
    title = "Upgrades & Best In Slot",
    short = "Upgrades, the best gear per slot and a gear score",
    description = "Stat weights and upgrade marks, the best gear for each slot and where it's from, a gear score, and richer character and inspect windows.",
    group = "character",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local X = {}
CF.Best = X

M.pages = {}
for _, t in ipairs({
    { "weights", "Stat weights" },
    { "upgrades", "Upgrade marks" },
    { "lists", "Best in slot" },
    { "score", "Gear score" },
    { "character", "Character & inspect" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("best", { key = t[1], label = t[2], note = t[3] })
end

X.commands, X.usage = {}, {}
function X.Command(word, fn, usage)
    X.commands[word], CF.words[word] = fn, "best"
    X.usage[#X.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = X.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("best") else CF.Print(table.concat(X.usage, ", "), M.title) end
end
