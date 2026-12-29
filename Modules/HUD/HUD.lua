-- Combat: what you look at while fighting. This file is the module, its pages and what the
-- features share; the features are in the other files here, each made with
-- CF:NewFeature("hud", { page = ... }).
--
--   H.Where(f)      may it show here, by its options world, dungeons, raids and battlegrounds
--                   (add them with H.WhereOptions(options)); an option it doesn't have counts as on
--   H.Number(v)     v when it's a number that isn't hidden, else nil

local _, CF = ...
local M = CF:NewModule("hud", {
    title = "Combat",
    short = "Threat, swing timer, casts, cursor, low health",
    description = "Threat meter, swing timer, cast tracking, cursor and crosshair, low health alerts, camp buffs and group "
        .. "frames.",
    group = "character",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local H = {}
CF.HUD = H

M.pages = {}
for _, t in ipairs({
    { "threat", "Threat" },
    { "swing", "Swing timer" },
    { "casts", "Casts" },
    { "cursor", "Cursor" },
    { "group", "Group" },
    { "health", "Health & Camp" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("hud", { key = t[1], label = t[2], note = t[3] })
end

function H.Number(v)
    v = CF.Plain(v)
    return type(v) == "number" and v or nil
end

local PLACE = { party = "dungeons", scenario = "dungeons", raid = "raids", pvp = "battlegrounds", arena = "battlegrounds" }
function H.Where(f)
    local inside, kind = IsInInstance()
    return f:Opt(CF.Plain(inside) and PLACE[CF.Plain(kind)] or "world") ~= false
end

function H.WhereOptions(options)
    for _, o in ipairs({ { "world", "Show in the open world", "World" }, { "dungeons", "Show in dungeons", "Dungeons" },
        { "raids", "Show in raids", "Raids" }, { "battlegrounds", "Show in battlegrounds", "Battlegrounds" } }) do
        options[#options + 1] = { key = o[1], label = o[2], chip = o[3], default = true }
    end
    return options
end
