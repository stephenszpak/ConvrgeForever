-- Loot & Bags: what you pick up, what's in your bags and where it goes. This file is
-- the module, its pages and the helpers the features share; the features are in the
-- other files here, each made with CF:NewFeature("loot", { page = ... }).
--
-- Whatever sells, mails, banks or destroys asks CF.Protect.Why for every item right
-- before it acts, and checks that the item is still in that slot.

local _, CF = ...
local M = CF:NewModule("loot", {
    title = "Loot & Bags",
    short = "Loot, rolls, bag space, marks and reminders",
    description = "What you loot, rolls, bag space, marks for the vendor, bank and mail, restocking and reminders.",
    group = "account",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local L = {}
CF.Loot = L

M.pages = {}
for _, t in ipairs({
    { "feed", "Loot feed" },
    { "rolls", "Rolls" },
    { "bags", "Bags", "Nothing here touches gear in your sets, quest items, tools or your keep list." },
    { "bank", "Bank & mail", "Nothing here touches gear in your sets, quest items, tools or your keep list." },
    { "reminders", "Reminders" },
    { "tasks", "Tasks" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("loot", { key = t[1], label = t[2], note = t[3] })
end

function L.Money(copper)
    if GetMoneyString then return GetMoneyString(copper, true) end
    return ("%dg %ds %dc"):format(copper / 10000, copper / 100 % 100, copper % 100)
end

-- fn(info, bag, slot) for every stack in the bags (or the bags listed); return true to stop.
function L.EachStack(fn, bags)
    if not bags then
        bags = {}
        for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do bags[#bags + 1] = bag end
    end
    for _, bag in ipairs(bags) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and CF.Plain(info.itemID) and fn(info, bag, slot) then return end
        end
    end
end

-- Is that same stack still there, and free to be moved?
function L.Still(bag, slot, itemID, count)
    local info = C_Container.GetContainerItemInfo(bag, slot)
    return info ~= nil and info.itemID == itemID and (not count or (info.stackCount or 1) == count) and not info.isLocked
end

function M:slash(msg)
    local what = strtrim(msg or ""):lower()
    if what == "" then CF.Open("loot")
    elseif what == "rolls" then L.OpenRolls()
    elseif what == "tasks" then L.OpenTasks()
    elseif what == "mail" then L.Mail.Waiting()
    else CF.Print("/cf loot rolls, /cf loot tasks, /cf loot mail (what's waiting for your characters)", M.title) end
end
