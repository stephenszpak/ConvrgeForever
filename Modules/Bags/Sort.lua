-- Bag windows: tidying up.
--
--   G.Sort(where)     "bags", "bank" or "warband". Out of combat only; a second call while it runs stops it
--   G.Sorting()       which one is being sorted, or nil
--
-- Ours moves one stack after another, and works out what's left anew before each move, so nothing goes wrong when
-- something arrives meanwhile. It stays out of slots with a padlock (G.Locked) and of locked items, and puts into a
-- special bag only what belongs there. It stops in combat, when the cursor holds something, and at closing.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local Plain = CF.Plain

local WAIT, MOST = 5, 600       -- seconds for one move to come through; moves in one go
local CONTAINER, QUIVER = 1, 11
local LAST = NUM_BAG_SLOTS or 4

local feature
local job                       -- { where, bags, moves, src, dst, was, since, closing }
local Step

local function Say(msg) CF.Print(msg, M.title) end

---------------------------------------------------------------------------
-- What goes where
---------------------------------------------------------------------------
local ORDERS = {
    TYPE = { "group", "-quality", "-level", "name" },
    QUALITY = { "-quality", "group", "-level", "name" },
    LEVEL = { "-level", "-quality", "group", "name" },
    NAME = { "name", "-quality", "-level", "group" },
}

local function Before(a, b)
    for _, k in ipairs(ORDERS[feature:Opt("by")] or ORDERS.TYPE) do
        local down = k:sub(1, 1) == "-"
        if down then k = k:sub(2) end
        local x, y = a[k], b[k]
        if x ~= y then
            if down then return x > y end
            return x < y
        end
    end
    if a.id ~= b.id then return a.id < b.id end
    if a.count ~= b.count then return a.count > b.count end
    return a.sig < b.sig
end

local function Sig(item) return item and (item.link or item.id) .. ":" .. item.count .. (item.bound and "b" or "") or "" end

local function Fits(item, family)
    if family == 0 then return true end
    if item.class == CONTAINER or item.class == QUIVER then return false end      -- a bag's family is what it holds
    local own = C_Item.GetItemFamily and Plain(C_Item.GetItemFamily(item.id)) or 0
    return bit.band(own, family) ~= 0
end

-- Every slot that takes part: { bag, slot, family, item = { ... } or nil }. nil while something can't be told yet.
local function Slots(bags)
    local all = {}
    for _, bag in ipairs(bags) do
        local family = G.Family(bag)
        for slot = 1, G.Slots(bag) do
            local item = G.Item(bag, slot)
            if item and (item.loading or item.locked) then return nil end
            if not (item and G.Locked and G.Locked(bag, slot)) then
                local s = { bag = bag, slot = slot, family = family }
                if item then
                    s.item = { id = item.id, count = item.count, stack = item.stack or 1, class = item.class, sig = Sig(item), at = s, bound = item.bound,
                        link = item.link, group = G.SectionGroup(item), quality = item.quality or 0, level = item.equip and item.level or 0, name = item.name or "" }
                end
                all[#all + 1] = s
            end
        end
    end
    return all
end

-- Two part stacks of the same thing: the smaller goes onto the bigger.
local function Merge(all)
    local kinds = {}
    for _, s in ipairs(all) do
        local i = s.item
        if i and i.count < i.stack then
            local key = (i.link or i.id) .. (i.bound and "b" or "")
            local other = kinds[key]
            if other then
                if other.item.count >= i.count then return s, other end
                return other, s
            end
            kinds[key] = s
        end
    end
end

-- The next move towards the order wanted, nil when it's there.
local function Move(all)
    local items, slots = {}, {}
    for _, s in ipairs(all) do if s.item then items[#items + 1] = s.item end end
    table.sort(items, Before)
    -- Special bags are filled first, then the rest.
    local back = feature:Opt("reverse")
    for special = 1, 0, -1 do
        for n = 1, #all do
            local s = all[back and #all + 1 - n or n]
            if (s.family ~= 0) == (special == 1) then slots[#slots + 1] = s end
        end
    end
    local taken, stuck = {}, nil
    for _, s in ipairs(slots) do
        local want
        for _, i in ipairs(items) do
            if not taken[i] and Fits(i, s.family) then want = i break end
        end
        if want then
            -- One just like it that's here already will do.
            local now = s.item
            if now and now ~= want and now.sig == want.sig and not taken[now] then want = now end
            taken[want] = true
            if now ~= want and not (now and now.sig == want.sig) then
                local from = want.at
                if not now or Fits(now, from.family) then return from, s end
                -- What's in the way can't go where this comes from: it steps aside first.
                for _, o in ipairs(slots) do if not o.item and Fits(now, o.family) then return s, o end end
                stuck = true
            end
        end
    end
    return nil, nil, stuck
end

---------------------------------------------------------------------------
-- Moving
---------------------------------------------------------------------------
local function Stop(why)
    local j = job
    job = nil
    if not j then return end
    if why then Say(why) end
    if G.Redo then G.Redo() end
end

local function Holding() return GetCursorInfo() ~= nil or CursorHasItem() or SpellIsTargeting and SpellIsTargeting() or false end

local function Later(seconds)
    local mine = job
    if mine.timer then return end
    mine.timer = true
    feature:After(seconds, function()
        mine.timer = nil
        if job == mine then Step() end
    end)
end

local function Free(s)
    local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
    return not (info and Plain(info.isLocked))
end

function Step()
    if not job then return end
    if InCombatLockdown() then return Stop("Sorting stopped: you're in combat.") end
    if job.src then             -- has the last move come through?
        local src, dst = job.src, job.dst
        G.Dirty(src.bag, src.slot)
        G.Dirty(dst.bag, dst.slot)
        if not (Free(src) and Free(dst)) or Sig(G.Item(src.bag, src.slot)) == job.was then
            if GetTime() - job.since > WAIT then return Stop("Sorting stopped: the game didn't move something.") end
            return Later(0.2)
        end
        job.src, job.dst = nil, nil
    end
    if Holding() then return Stop("Sorting stopped: you're holding something.") end
    if job.moves >= MOST then return Stop("Sorting stopped after a lot of moves. Click again to go on.") end
    local all = Slots(job.bags)
    if not all then
        job.blind = (job.blind or 0) + 1
        if job.blind > 25 then return Stop("Sorting stopped: some items can't be read right now.") end
        return Later(0.2)
    end
    job.blind = nil
    local src, dst = Merge(all)
    if not src then src, dst = Move(all) end
    if not src then return Stop() end
    local Still = CF.Loot.Still
    if not Still(src.bag, src.slot, src.item.id, src.item.count) or dst.item and not Still(dst.bag, dst.slot, dst.item.id, dst.item.count)
        or not dst.item and Plain(C_Container.GetContainerItemID(dst.bag, dst.slot)) then
        G.Dirty(src.bag)
        G.Dirty(dst.bag)
        job.lost = (job.lost or 0) + 1
        if job.lost > 25 then return Stop("Sorting stopped: your bags keep changing.") end
        return Later(0.2)
    end
    job.lost = nil
    C_Container.PickupContainerItem(src.bag, src.slot)
    local kind, id = GetCursorInfo()
    if kind ~= "item" or Plain(id) ~= src.item.id then
        ClearCursor()
        return Stop("Sorting stopped: something couldn't be picked up.")
    end
    job.moves, job.src, job.dst, job.was, job.since = job.moves + 1, src, dst, src.item.sig, GetTime()
    C_Container.PickupContainerItem(dst.bag, dst.slot)
    if GetCursorInfo() == "item" then ClearCursor() end         -- it wouldn't go there: back where it was
    Later(0.5)
end

-- The game says when something moved; the timer is only for when it doesn't.
local function Woken()
    if not (job and job.src) or job.woken then return end
    local mine = job
    mine.woken = true
    feature:After(0, function() mine.woken = nil; if job == mine then Step() end end)
end

---------------------------------------------------------------------------
-- Starting
---------------------------------------------------------------------------
local function BankTabs(kind)
    if not (C_Bank and C_Bank.FetchPurchasedBankTabIDs) or C_Bank.CanUseBank and not C_Bank.CanUseBank(kind) then return {} end
    return C_Bank.FetchPurchasedBankTabIDs(kind) or {}
end

local function BagsOf(where)
    if where == "bank" then return BankTabs(Enum.BankType.Character) end
    if where == "warband" then return BankTabs(Enum.BankType.Account) end
    local bags = {}
    for bag = 0, LAST do bags[#bags + 1] = bag end      -- a reagent bag sorts itself with the game's button only
    return bags
end

local function AnyPadlock(bags)
    if not G.Locked then return false end
    for _, bag in ipairs(bags) do
        for slot = 1, G.Slots(bag) do if G.Locked(bag, slot) then return true end end
    end
    return false
end

local function GameSort(where)
    local C = C_Container
    if where == "bank" then if C.SortBank then C.SortBank(Enum.BankType.Character) end
    elseif where == "warband" then if C.SortBank then C.SortBank(Enum.BankType.Account) end
    elseif C.SortBags then C.SortBags() end
end

function G.Sorting() return job and job.where or nil end

function G.Sort(where, closing)
    where = where or "bags"
    if job then return Stop("Sorting stopped.") end
    if InCombatLockdown() then if not closing then Say("Not in combat.") end return end
    if Holding() then if not closing then Say("Put down what you're holding first.") end return end
    local bags = BagsOf(where)
    if #bags == 0 then return Say("The bank isn't open.") end
    -- The game's own sort knows no padlock, so ours steps in when there is one.
    if not feature.active or feature:Opt("how") == "GAME" and not AnyPadlock(bags) then return GameSort(where) end
    job = { where = where, bags = bags, moves = 0, closing = closing }
    Step()
end
G.Command("sort", function() G.Sort("bags") end, "/cf bags sort")

G.OnClose(function()
    if not feature.active then return end
    if job and job.where == "bags" and not job.closing then return Stop() end
    if not job and feature:Opt("onClose") then G.Sort("bags", true) end
end)

feature = CF:NewFeature("bags", {
    key = "sorting", page = "sections", group = "Sorting", label = "Sorting",
    tip = "A Sort button in the bag window, and /cf bags sort. Click it again to stop. Slots with a padlock are left alone.",
    options = {
        { key = "how", label = "Sorted by", kind = "choice", choices = { { "OURS", "Our order" }, { "GAME", "The game" } }, default = "OURS",
          tip = "The game's sort is quicker and has its own order. It knows nothing of padlocks, so ours is used when one is in the bags." },
        { key = "by", label = "Our order", kind = "choice", default = "TYPE",
          choices = { { "TYPE", "Type" }, { "QUALITY", "Quality" }, { "LEVEL", "Item level" }, { "NAME", "Name" } },
          when = function(f) return f:Opt("how") == "OURS" end },
        { key = "reverse", label = "Fill from the last bag", default = false, when = function(f) return f:Opt("how") == "OURS" end },
        { key = "onClose", label = "Sort every time the bags close", default = false },
    },
    events = {
        ITEM_LOCK_CHANGED = Woken,
        BAG_UPDATE_DELAYED = Woken,
        PLAYER_REGEN_DISABLED = function() if job then Stop("Sorting stopped: you're in combat.") end end,
        BANKFRAME_CLOSED = function() if job and job.where ~= "bags" then Stop() end end,
    },
    Enable = function() if G.Redo then G.Redo() end end,
    Disable = function() job = nil; if G.Redo then G.Redo() end end,
})
