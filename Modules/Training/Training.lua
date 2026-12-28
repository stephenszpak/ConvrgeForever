-- Training & Talents: what a trainer has for you, now and at the levels to come, what you just
-- learned, weapon skills, and talent builds. This file is the module and its pages; the features
-- are in the other files here, each made with CF:NewFeature("training", { page = ... }).
--
--   R.Command(word, fn, usage)   a word after "/cf training", and after "/cf" itself
-- Planner.lua, Learned.lua, Skills.lua and Talents.lua add their own (see the top of each).

local _, CF = ...
local M = CF:NewModule("training", {
    title = "Training & Talents",
    short = "What to train, weapon skills and talent builds",
    description = "What you can train and what's coming, a list of what you just learned, weapon skills, and talent builds to follow.",
    group = "character",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local R = {}
CF.Training = R

M.pages = {}
for _, t in ipairs({
    { "planner", "Training" },
    { "learned", "Just learned" },
    { "skills", "Weapon skills" },
    { "talents", "Talents" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("training", { key = t[1], label = t[2], note = t[3] })
end

R.commands, R.usage = {}, {}
function R.Command(word, fn, usage)
    R.commands[word], CF.words[word] = fn, "training"
    R.usage[#R.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = R.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("training") else CF.Print(table.concat(R.usage, ", "), M.title) end
end
