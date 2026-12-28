-- Interface: tooltips, creature info, chat, the top bar and the game's own windows.
-- This file is the module and its pages; the features are in the other files here,
-- each made with CF:NewFeature("ui", { page = ... }).

local _, CF = ...
local M = CF:NewModule("ui", {
    title = "Interface",
    short = "Tooltips, chat filters, a top bar and windows",
    description = "Tooltips, creature info, chat filters, a top bar, tidy minimap buttons and movable game windows.",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})

M.pages = {}
for _, t in ipairs({
    { "tooltips", "Tooltips" },
    { "creatures", "Creatures" },
    { "chat", "Chat" },
    { "topbar", "Top bar" },
    { "windows", "Windows" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("ui", { key = t[1], label = t[2], note = t[3] })
end
