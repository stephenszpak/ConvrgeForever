-- Raid Tools: what a raid leader and a raider need beside the fight. This file is the module, its
-- pages and what the features share; the features are in the other files here, each made with
-- CF:NewFeature("raid", { page = ... }). It works with every other module off.
--
--   R.Ask(fn, ...)      fn's first value when it can be read, else nil (missing, an error or hidden)
--   R.Group()           "raid", "party" or nil (a battleground's group counts too)
--   R.MayLead()         may you ready check and count down: leader or assistant
--   R.MayMark()         may you set markers: anyone in a party, leader and assistants in a raid
--   R.Locked()          are addon messages locked right now. The game may keep that up for a whole raid or
--                       dungeon, not only in a fight, so nothing may depend on a message arriving
--   R.commands[word] = fn(rest), R.usage[#R.usage + 1] = "word  - what it does"      for /cf raid <word>

local _, CF = ...
local Plain = CF.Plain

local M = CF:NewModule("raid", {
    title = "Raid Tools",
    short = "Marker bar, ready check, pull timer, fight probe",
    description = "For raids and dungeons: target and world markers with a ready check and a pull timer on one bar. Also a recorder that finds out what the game lets addons see in a fight.",
    group = "combat",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local R = {}
CF.Raid = R

M.pages = {}
for _, t in ipairs({
    { "markers", "Markers" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("raid", { key = t[1], label = t[2], note = t[3] })
end

---------------------------------------------------------------------------
-- The group
---------------------------------------------------------------------------
function R.Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end
local Ask = R.Ask

function R.Group()
    if Ask(IsInRaid) then return "raid" end
    if Ask(IsInGroup) then return "party" end
end

function R.MayLead()
    if not R.Group() then return false end
    return (Ask(UnitIsGroupLeader, "player") or Ask(UnitIsGroupAssistant, "player")) and true or false
end

function R.MayMark()
    local group = R.Group()
    if group == "party" then return true end
    return group == "raid" and (R.MayLead() or Ask(IsEveryoneAssistant)) and true or false
end

function R.Locked()
    return Ask(C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) and true or false
end

---------------------------------------------------------------------------
-- /cf raid
---------------------------------------------------------------------------
R.commands, R.usage = {}, {}

function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.*)$")
    local fn = R.commands[word:lower()]
    if fn then return fn(rest) end
    if word == "" then return CF.Open("raid") end
    CF.Print("commands:", "Raid Tools")
    print("   /cf raid  - open Raid Tools")
    for _, line in ipairs(R.usage) do print("   /cf raid " .. line) end
end
