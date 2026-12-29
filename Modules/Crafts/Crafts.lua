-- Professions: what recipes need and are worth, the way to the next skill points, a craft queue,
-- who can make what, and tools for gathering and enchanting. This file is the module and its
-- pages; the features are in the other files here, made with CF:NewFeature("crafts", { page = ... }).
--
--   K.Command(word, fn, usage)   a word after "/cf crafts", and after "/cf" itself
--
-- Recipes.lua adds the recipes, for every other file (all of it works with no feature on):
--   K.Get(spellID)       { id, line, name, item, makes, reagents = { { itemID, count }, ... },
--                          learn, yellow, green, grey, sources = { ... } } or nil; item is nil for
--                          an enchant, line is the profession's skill line (Enchanting 333)
--   K.List(line)         every recipe of a profession, by the skill it's learned at
--   K.ByItem(itemID)     the recipes that make it
--   K.Known(spellID)     does this character know it: true, false, or nil when not seen yet
--   K.Rank(line)         rank, max, bonus of this character; nil without the profession
--   K.Cost(recipe, n)    copper for the reagents, and a list of those with no known price
--   K.Value(recipe)      what one craft sells for at auction, copper or nil; the vendor's price
--   K.Have(itemID)       in this character's bags, in its bank as last seen, on other characters
--   K.OnChange(fn)       fn(bags) when recipes, skill or bags changed (bags: only those), not more
--                        than twice a second
-- learn is a guess where the recipe has guess = true; yellow and green can be nil on a recipe only
-- the client told us about.

local _, CF = ...
local M = CF:NewModule("crafts", {
    title = "Professions",
    short = "Recipes, skill-up plans and a craft queue",
    description = "Skill-up plans, missing recipes, crafting profit, a craft queue, guild crafters, and gathering and "
        .. "enchanting tools.",
    group = "character",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local K = {}
CF.Crafts = K

M.pages = {}
for _, t in ipairs({
    { "recipes", "Recipes" },
    { "window", "Profession Window" },
    { "crafters", "Crafters" },
    { "gathering", "Gathering" },
    { "enchanting", "Enchanting" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("crafts", { key = t[1], label = t[2], note = t[3] })
end

K.commands, K.usage = {}, {}
function K.Command(word, fn, usage)
    K.commands[word], CF.words[word] = fn, "crafts"
    K.usage[#K.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = K.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("crafts") else CF.Print(table.concat(K.usage, ", "), M.title) end
end
