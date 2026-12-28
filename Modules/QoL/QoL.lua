-- Everyday: small switches for things you do all the time. This file is the
-- module, its pages and the helpers the features share; the features are in
-- the other files here, each made with CF:NewFeature("qol", { page = ... }).

local _, CF = ...
local M = CF:NewModule("qol", {
    title = "Everyday",
    short = "Small helpers for vendors, quests and groups",
    description = "Small switches: vendors, loot, quests, group requests, screen clutter, muted sounds and on-screen reminders.",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local Q = {}
CF.QoL = Q

M.pages = {}
-- The page is made after every feature file has loaded and only then knows its cards.
for _, t in ipairs({
    { "vendors", "Vendors", "Each switch works at once, no reload needed." },
    { "loot", "Loot" },
    { "quests", "Quests" },
    { "group", "Group" },
    { "interface", "Clutter" },
    { "alerts", "On screen", "Move these with /cf move." },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("qol", { key = t[1], label = t[2], note = t[3] })
end

---------------------------------------------------------------------------
-- Helpers for the features
---------------------------------------------------------------------------
local MODS = { SHIFT = IsShiftKeyDown, CTRL = IsControlKeyDown, ALT = IsAltKeyDown }
-- Is this modifier key ("SHIFT", "CTRL", "ALT", "NONE") down?
function Q.Held(key)
    local fn = MODS[key]
    return fn and fn() and true or false
end

Q.SKIP_KEYS = { { "SHIFT", "Shift" }, { "CTRL", "Ctrl" }, { "ALT", "Alt" }, { "NONE", "None" } }

function Q.Say(msg) CF.Print(msg, "Everyday") end

-- Someone you know: a friend, a guild member or someone in your group.
function Q.Known(name, guid)
    guid, name = CF.Plain(guid), CF.Plain(name)
    if guid then
        if C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(guid) then return true end
        if IsGuildMember and IsGuildMember(guid) then return true end
        if C_BattleNet and C_BattleNet.GetGameAccountInfoByGUID and C_BattleNet.GetGameAccountInfoByGUID(guid) then return true end
    end
    if name then
        local short = Ambiguate and Ambiguate(name, "none") or name
        if UnitInParty(short) or UnitInRaid(short) then return true end
        if C_FriendList and C_FriendList.GetFriendInfo and C_FriendList.GetFriendInfo(short) then return true end
    end
    return false
end

-- Hides a game popup by its name, whichever popup API the client has.
function Q.HidePopup(which)
    if StaticPopup_Hide then StaticPopup_Hide(which) end
end

-- The visible game popup of that kind, or nil.
function Q.FindPopup(which)
    if StaticPopup_FindVisible then
        local d = StaticPopup_FindVisible(which)
        if d then return d end
    end
    for i = 1, 4 do
        local d = _G["StaticPopup" .. i]
        if d and d:IsShown() and d.which == which then return d end
    end
end

