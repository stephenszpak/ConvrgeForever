-- Progress: experience, reputation and other things you're working on. This file is
-- the module, its pages and what the features share; the features are in the other
-- files here, each made with CF:NewFeature("progress", { page = ... }).
--
--   P.XP()       experience now, needed for the level, rested; nil at the top level,
--                with experience switched off, or when the client won't say
--   P.Rate()     experience per hour, seconds to the next level (Rate.lua; nil until known)

local _, CF = ...
local M = CF:NewModule("progress", {
    title = "Progress",
    short = "Experience and reputation bars, and your pace",
    description = "Experience and reputation bars, experience per hour, your group's levels and a list of what you're working on.",
    group = "character",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local P = {}
CF.Progress = P

M.pages = {}
for _, t in ipairs({
    { "bars", "Bars" },
    { "rate", "XP per hour" },
    { "group", "Group" },
    { "watch", "Watch list" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("progress", { key = t[1], label = t[2], note = t[3] })
end

local function Number(fn, ...)
    if type(fn) ~= "function" then return nil end
    local v = CF.Plain((fn(...)))
    return type(v) == "number" and v or nil
end

function P.XP()
    if IsXPUserDisabled and CF.Plain(IsXPUserDisabled()) then return nil end
    local level, top = Number(UnitLevel, "player"), Number(GetMaxPlayerLevel)
    if level and top and level >= top then return nil end
    local now, need = Number(UnitXP, "player"), Number(UnitXPMax, "player")
    if not now or not need or need <= 0 then return nil end
    return now, need, Number(GetXPExhaustion) or 0
end

function P.Rate() end
