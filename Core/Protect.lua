-- Protect: the one place that says an item is to be left alone. Everything that sells,
-- mails, banks or destroys asks here first, right before it acts, for every item.
--
--   CF.Protect.Why(itemID, bag, slot, skip)
--        why this item should stay, in a few words, or nil when nothing speaks against it.
--        With bag and slot the quest marker is looked at too. Anything that can't be read
--        counts as a reason. skip = { [name] = true } leaves out some of the reasons below
--        (only for something the player asked for by hand).
--   CF.Protect.Keep(itemID, on), .Kept(itemID), .List()     the player's own list, account-wide
--   CF.Protect.Add(name, fn)     another reason: fn(itemID, bag, slot) returns words or nil
--   CF.Protect.OnChange(fn)      called when the player's list changes
--
-- Reasons, by name: kept, tool, quest, set, turnin, kit.

local _, CF = ...
local P = {}
CF.Protect = P

local Plain = CF.Plain
local reasons, watchers = {}, {}

function P.Add(name, fn) reasons[#reasons + 1] = { name = name, fn = fn } end

function P.Why(itemID, bag, slot, skip)
    itemID = Plain(itemID)
    if type(itemID) ~= "number" then return "can't be read right now" end
    for _, r in ipairs(reasons) do
        if not (skip and skip[r.name]) then
            local ok, why = pcall(r.fn, itemID, bag, slot)
            if not ok then return "can't be checked right now" end      -- better kept than lost
            if why then return why, r.name end
        end
    end
end

---------------------------------------------------------------------------
-- The player's list
---------------------------------------------------------------------------
-- ConvrgeForeverDB.keepItems[itemID] = true: data, so it's the same in every profile
function P.List()
    CF.db.keepItems = CF.db.keepItems or {}
    return CF.db.keepItems
end
function P.Kept(itemID) return P.List()[itemID] == true end
function P.OnChange(fn) watchers[#watchers + 1] = fn end
function P.Keep(itemID, on)
    if type(itemID) ~= "number" then return end
    P.List()[itemID] = on and true or nil
    for _, fn in ipairs(watchers) do CF.Try("protected items", fn, itemID) end
end
P.Add("kept", function(id) return P.Kept(id) and "on your keep list" or nil end)

---------------------------------------------------------------------------
-- Tools: cheap, and a nuisance to be without
---------------------------------------------------------------------------
local TOOLS = {}
for _, id in ipairs({
    6948,                               -- Hearthstone
    7005, 2901, 5956, 12709,            -- skinning knife, mining pick, blacksmith hammer, Pip's Skinner
    6219, 10498, 4471, 5060, 9149,      -- arclight spanner, micro-adjustor, flint and tinder, thieves' tools, philosopher's stone
    6218, 6339, 11130, 11145, 16207,    -- enchanting rods
    5175, 5176, 5177, 5178,             -- shaman totems
}) do TOOLS[id] = true end
local QUEST, KEY, WEAPON, FISHING_POLE = 12, 13, 2, 20       -- item classes, and a weapon subclass

P.Add("tool", function(id)
    local known, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
    if not known then return "not known to the game yet" end
    if TOOLS[id] or (class == WEAPON and sub == FISHING_POLE) then return "a tool" end
    if class == KEY then return "a key" end
end)

---------------------------------------------------------------------------
-- Quests: marked as one, or named by something a quest in your log asks for
---------------------------------------------------------------------------
local wanted        -- the objectives' texts, lowercase; nil = read again
CF.On("QUEST_LOG_UPDATE", function() wanted = nil end)

local function Wanted()
    if wanted then return wanted end
    local list, log = {}, C_QuestLog
    for i = 1, log and log.GetNumQuestLogEntries and Plain((log.GetNumQuestLogEntries())) or 0 do
        local info = log.GetInfo(i)
        local quest = info and not info.isHeader and Plain(info.questID)
        for _, o in ipairs(quest and log.GetQuestObjectives and log.GetQuestObjectives(quest) or {}) do
            local text = Plain(o.text)
            if Plain(o.type) == "item" and type(text) == "string" then list[#list + 1] = text:lower() end
        end
    end
    wanted = list
    return list
end

P.Add("quest", function(id, bag, slot)
    if select(6, C_Item.GetItemInfoInstant(id)) == QUEST then return "a quest item" end
    if bag and slot and C_Container.GetContainerItemQuestInfo then
        local q = C_Container.GetContainerItemQuestInfo(bag, slot)
        if q and (q.isQuestItem or q.questID) then return "a quest item" end
    end
    local texts = Wanted()
    if #texts == 0 then return nil end
    local name = Plain((C_Item.GetItemInfo(id)))
    if not name then return "not known to the game yet" end
    name = name:lower()
    for _, text in ipairs(texts) do if text:find(name, 1, true) then return "wanted by a quest" end end
end)

---------------------------------------------------------------------------
-- Gear sets: the game's equipment manager and our own
---------------------------------------------------------------------------
P.Add("set", function(id)
    local slot = select(4, C_Item.GetItemInfoInstant(id))
    if not slot or slot == "" or slot == "INVTYPE_NON_EQUIP_IGNORE" or slot == "INVTYPE_BAG" then return nil end
    local gear = CF.modules.gear
    for _, set in ipairs(gear and gear.char and gear.char.sets or {}) do
        for _, item in pairs(set.slots or {}) do
            if item == id then return ("in your set %s"):format(set.name or "?") end
        end
    end
    for _, saved in pairs(gear and gear.char and gear.char.saved or {}) do
        if type(saved) == "table" and saved.id == id then return "goes back on after a set" end
    end
    local sets = C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs and C_EquipmentSet.GetEquipmentSetIDs() or {}
    if #sets > 0 and not C_EquipmentSet.GetItemIDs then return "your gear sets can't be read" end
    for _, set in ipairs(sets) do
        for _, item in pairs(C_EquipmentSet.GetItemIDs(set) or {}) do
            if item == id then return ("in your set %s"):format(C_EquipmentSet.GetEquipmentSetInfo(set) or "?") end
        end
    end
end)

---------------------------------------------------------------------------
-- Things our other sections collect, while those are on
---------------------------------------------------------------------------
P.Add("turnin", function(id)
    local m = CF.modules.turnin
    if not (m and m.running and CF.TURNIN) then return nil end
    for _, e in ipairs(CF.TURNIN.TURNINS) do
        local on = m.db.on[e.name]
        if on == nil then on = not e.off end
        for _, item in ipairs(on and e.items or {}) do
            if item[1] == id then return "for a turn-in" end
        end
    end
end)

P.Add("kit", function(id)
    local m = CF.modules.consumes
    if not (m and m.running and m.char) then return nil end
    local lists = { m.char.kit and m.char.kit.items or {} }
    for _, items in pairs(m.char.raidKits or {}) do lists[#lists + 1] = items.items or items end
    for _, items in ipairs(lists) do
        for _, e in ipairs(items) do
            for _, item in ipairs(type(e) == "table" and e.ids or {}) do
                if item == id then return "in your raid kit" end
            end
        end
    end
end)
