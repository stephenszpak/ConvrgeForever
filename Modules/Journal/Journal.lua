-- Journal & Discovery: every quest for your character, dungeons and raids with their bosses, loot
-- and quests, a panel for the run you're on, rares, attunements, books and collections.
-- This file is the module and its pages; the features are in the other files here, made with
-- CF:NewFeature("journal", { page = ... }).
--
--   J.Command(word, fn, usage)   a word after "/cf journal", and after "/cf" itself
--
-- All files share the J table: look before adding a name, a second one silently replaces the first.
-- Quests.lua with QuestData.lua (works with no feature on):
--   J.Quest(id)              { id, name, level, need, side, classes, races, zone (map), giver, ender = { name, npc, map, x, y },
--                            before = { ids }, after = { ids }, needs = { { kind, id, name, count } }, group, repeatable,
--                            (kind: "kill", "object", "item", "name" or "event"; an item's name can be nil at first)
--                            rewards = { itemIDs }, classic = true | learned = true } or nil
--   J.QuestState(id)         "done", "ready" (to hand in), "active", "open" (you can take it), "later" and why, "never" and why
--   J.QuestsIn(map)          ids of a zone or an instance (by its map ID as "i<instance map>")
--   J.QuestsFor(npcID)       ids it gives, takes, or is wanted for: { gives, takes, wanted }
--   J.OnQuests(fn)           fn() when states changed, not more than twice a second
-- Dungeons.lua:
--   J.Instances()            { { key, name, map (instance map), raid, size, min, max, bosses = { { name, npc, encounter } },
--                            wing, entrance = { map, x, y } }, ... } in order of level
--   J.Kills(name)            how often this character and this account have killed that boss
--   J.OpenJournal(key or boss name or itemID)
-- PvPGear.lua: J.PvPGroups, J.PvPItem, J.PvPNeeds, J.PvPCost: PvP gear, for the window's PvP tab
-- Runs.lua:
--   J.Run()                  the run you're on: { instance, started, bosses = { [name] = seconds }, deaths, ... } or nil
-- Rares.lua:
--   J.Rares(map)             { { name, npc, level, spots = { { x, y }, ... }, killed = time or nil }, ... }; J.Rare(npc),
--                            J.AllRares(), J.OpenRares(), J.SmallWindow
-- Attune.lua: J.Chains, J.ChainState, J.ChainStep, J.AddChain, J.OpenChains; Books.lua: J.Books, J.BookCount, J.OpenBooks;
-- Collections.lua: J.Collected, J.CollectedIn, J.OpenCollections. This section loads after Map & Travel.

local _, CF = ...
local M = CF:NewModule("journal", {
    title = "Journal & Discovery",
    short = "Quests, dungeons, raids, rares and collections",
    description = "Browse quests, dungeon and raid loot, rares, attunements and collections, and time your dungeon runs.",
    group = "world",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local J = {}
CF.Journal = J

M.pages = {}
for _, t in ipairs({
    { "quests", "Quests" },
    { "dungeons", "Dungeons & Raids" },
    { "runs", "Runs" },
    { "rares", "Rares" },
    { "collections", "Attunements & Collections" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("journal", { key = t[1], label = t[2], note = t[3] })
end

J.commands, J.usage = {}, {}
function J.Command(word, fn, usage)
    J.commands[word], CF.words[word] = fn, "journal"
    J.usage[#J.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = J.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("journal") else CF.Print(table.concat(J.usage, ", "), M.title) end
end
