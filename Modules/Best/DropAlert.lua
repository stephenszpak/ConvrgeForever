-- Upgrades & best in slot: word of a drop you want. When something on your list, a top pick or a clear upgrade is up
-- for a roll, looted, or linked by the group, an alert says so; the roll bars get a mark for the same reasons.
--
--   X.DropWhy(link)      why it matters to you, in words; nil when it doesn't, or in combat when it wasn't worked
--                        out before
--   CF.Loot.Wanted       is ours: a few words for the roll bars while this is on, else nil
--
-- Nothing is rolled, passed or said to anybody.

local _, CF = ...
local X, Plain = CF.Best, CF.Plain
local M = CF.modules.best
local AGAIN = 120           -- seconds before the same item is told again

local feature
local told = {}

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

function X.DropWhy(link)
    local id = X.ItemID(link)
    local it = id and X.Describe(id)
    if not it then return nil end
    local want = X.Wanted(id)
    if want then return want end
    local fight = InCombatLockdown()
    local j = X.Judge(link, nil, fight)
    if type(j) ~= "table" or j.why or j.worn then return nil end
    local most, least = feature:Opt("rank"), feature:Opt("gain")
    -- Only among what can be better at all: number 3 of a slot is no news with number 1 on
    if most > 0 and (j.gain or 0) > 0 and not X.Have(id) then
        local place = X.Place(id)
        if place and place <= most then return place == 1 and "The best we know for its slot" or ("Number %d for its slot"):format(place) end
    end
    if least > 0 and (j.gain or 0) > 0 and (j.percent or 100) >= least then
        return j.percent and ("%+.1f%% for you"):format(j.percent) or "Better than what you wear"
    end
    return nil
end

local HOW = { roll = "up for a roll", mine = "you have it", link = "linked by %s", loot = "looted by %s" }
local function Alert(link, how, who, sample)
    local id = X.ItemID(link)
    if not id then return end
    if not sample and told[id] and GetTime() - told[id] < AGAIN then return end
    local why = sample or X.DropWhy(link)
    if not why then return end
    told[id] = GetTime()
    local it = X.Item(id)
    local name = Text(link:match("%[(.-)%]")) or it and it.name or Text(C_Item.GetItemNameByID(id)) or "Item"
    local text = HOW[how]:format(who or "someone")
    CF.Alerts.Show({ key = "best.drop:" .. id, text = ("%s: %s, %s"):format(name, why, text), icon = Plain(C_Item.GetItemIconByID(id)) or 134400,
        color = { 0.64, 0.9, 0.4 }, seconds = 8, sound = feature:Opt("sound") and SOUNDKIT and SOUNDKIT.UI_EPICLOOT_TOAST or nil })
    if feature:Opt("chat") then CF.Print(("%s: %s, %s."):format(link:find("|H", 1, true) and link or name, why, text), M.title) end
end

-- Every item link in a chat line
local function Links(text, fn)
    text = Text(text)
    if not text or not text:find("|Hitem:", 1, true) then return end
    for link in text:gmatch("|Hitem:[^|]+|h%[.-%]|h") do fn(link) end
end
local function Short(name)
    name = Text(name)
    return name and (Ambiguate and Ambiguate(name, "short") or name) or nil
end
local function Me(name, guid)
    guid = Text(guid)
    if guid then return guid == Plain(UnitGUID("player")) end
    local full, first = CF.PlayerName()
    name = Short(name)
    return name == nil or name == full or name == first
end

local function Said(f, text, who, ...)
    if not f:Opt("links") then return end
    local guid = select(10, ...)            -- the 12th of the event
    if Me(who, guid) then return end
    Links(text, function(link) Alert(link, "link", Short(who)) end)
end

feature = CF:NewFeature("best", {
    key = "dropAlert", label = "Tell me when it drops", page = "lists", group = "Drops",
    tip = "An alert when something on your list or a pick of ours is up for a roll, looted by you or your group, or linked in raid or party chat. "
        .. "The roll bars (Loot & Bags) mark it too. It never rolls for you.",
    options = {
        { key = "rank", label = "Also the best of a slot, up to number", kind = "stepper", min = 0, max = 20, step = 1, default = 3,
          tip = "Going by our ranking, when it's better than what you wear. 0: only your list and our picks." },
        { key = "gain", label = "Also anything that gives you at least (%)", kind = "stepper", min = 0, max = 20, step = 1, default = 3, tip = "Percent of all your gear. 0: don't." },
        { key = "rolls", label = "When it's up for a roll", default = true },
        { key = "loot", label = "When somebody loots it", default = true },
        { key = "links", label = "When somebody links it in raid or party chat", default = true },
        { key = "bars", label = "Mark it on the roll bars", default = true },
        { key = "sound", label = "Sound", default = true },
        { key = "chat", label = "Also a line in chat, only for me", default = false },
        { label = "Test", kind = "button", width = 80, when = function(f) return f.active end, click = function()
            Alert("|Hitem:18814|h[Choker of the Fire Lord]|h", "roll", nil, "On your list (Neck)")
        end },
    },
    events = {
        START_LOOT_ROLL = function(f, roll)
            if not f:Opt("rolls") then return end
            local function Look()
                local link = GetLootRollItemLink and Text(GetLootRollItemLink(roll))
                if link then Alert(link, "roll") end
                return link
            end
            if not Look() then f:After(0.5, Look) end       -- the game is still loading it
        end,
        CHAT_MSG_LOOT = function(f, text, who, ...)
            if not f:Opt("loot") then return end
            local mine = Me(who, (select(10, ...)))
            Links(text, function(link) Alert(link, mine and "mine" or "loot", Short(who)) end)
        end,
        CHAT_MSG_RAID = Said, CHAT_MSG_RAID_LEADER = Said, CHAT_MSG_RAID_WARNING = Said, CHAT_MSG_PARTY = Said, CHAT_MSG_PARTY_LEADER = Said,
        CHAT_MSG_INSTANCE_CHAT = Said, CHAT_MSG_INSTANCE_CHAT_LEADER = Said,
    },
    Enable = function(f)
        wipe(told)
        X.WarmLists(f, 5)
    end,
})
-- New gear or weights: the picks are worked out again before they're needed.
X.OnLists(function() if feature.active then X.WarmLists(feature) end end)

function CF.Loot.Wanted(itemID)
    if not (feature.active and feature:Opt("bars")) then return nil end
    return X.DropWhy("item:" .. itemID)
end
