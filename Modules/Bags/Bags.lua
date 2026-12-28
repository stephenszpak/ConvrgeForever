-- Bag Windows: your bags, the bank and the guild bank each in one window of ours, in sections,
-- with sorting, item marks and a padlock. This file is the module and its pages; the features are
-- in the other files here, made with CF:NewFeature("bags", { page = ... }).
--
--   G.Command(word, fn, usage)   a word after "/cf bags", and after "/cf" itself
--
-- Buttons.lua (the one kind of item button, for every window here):
--   G.NewGrid(parent, def)       a grid of item buttons with sections; see there
--   G.Item(bag, slot)            { id, link, name, count, quality, level, bind, locked, new, quest, class, sub, equip,
--                                junk, bag, slot } from the client, kept until the slot changes; nil when empty
--   G.EachButton(fn)             fn(button, bag, slot) for every button on screen, for other modules' marks
--   G.OnDraw(fn)                 fn() after buttons changed, not more than a few times a second
-- Sections.lua:
--   G.SectionOf(item)            the key of the section an item goes to; G.Sections() them in order
-- Sort.lua:
--   G.Sort(where)                "bags", "bank" or "warband": one move after another, out of combat
-- Marks.lua: G.Locked(bag, slot), G.SetLocked (stays in place when sorting), G.WouldSell(bag, slot)
-- Bank.lua: G.Aside (shrinks a window of the game's that has to stay open), G.TabRow, G.BankBlocked()
-- Window.lua: the bag window, G.OpenBags, G.CloseBags, G.ToggleBags, G.BagsBlocked(). Bank.lua, Guild.lua: the other two, made of the same parts.
--
-- Where something else shows the bags (EllesmereUI's, or another bag addon), ours stays shut unless
-- the player picked ours: CF.Overlaps has the pair.

local _, CF = ...
local M = CF:NewModule("bags", {
    title = "Bag Windows",
    short = "Bags and banks in one window each, sorted",
    description = "Your bags, bank and guild bank in one window each, in sections, with sorting, item marks and a padlock for what must stay.",
    group = "account",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local G = {}
CF.Bags = G

M.pages = {}
for _, t in ipairs({
    { "window", "Windows" },
    { "sections", "Sections & sorting" },
    { "marks", "Item marks" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("bags", { key = t[1], label = t[2], note = t[3] })
end

G.commands, G.usage = {}, {}
function G.Command(word, fn, usage)
    G.commands[word], CF.words[word] = fn, "bags"
    G.usage[#G.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = G.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("bags") else CF.Print(table.concat(G.usage, ", "), M.title) end
end
