-- Gear: sets that put themselves on for where you are and what you're doing, and
-- what automatic swaps leave alone.
--
-- A set goes on through Gear's own PutOn, which remembers what each slot held, and
-- comes off through TakeOff. One of the game's sets is laid over what you wear the same
-- way, as a set called "main:<equipment set ID>" (M.GuestSet), so it can be taken off
-- again and slots can be left out of it. Only a change of situation swaps anything: take
-- a set off yourself and it stays off until you come back to that situation.
--
-- Saved per character (ConvrgeForeverCharDB.gear.swaps):
--   rules[situation] = set ID or "main:<id>"     order = { situation, ... } first one wins
--   on = the set put on, mine = true when it was us
--   items[itemID] = true                          left alone by automatic swaps

local _, CF = ...
local M = CF.modules.gear
local W, Plain = CF.W, CF.Plain
table.insert(M.pages, #M.pages, CF.FeaturePage("gear", { key = "swaps", label = "Automatic" }))
M.charDefaults.swaps = { rules = {}, order = {}, items = {} }

---------------------------------------------------------------------------
-- The game's sets as sets of ours
---------------------------------------------------------------------------
local guests = {}       -- [id] = { set or false, when }: asked for often, so kept a moment

function M.GuestSet(id)
    local main = type(id) == "string" and tonumber(id:match("^main:(%d+)$"))
    if not main then return nil end
    local kept, now = guests[id], GetTime()
    if kept and now - kept.at < 2 then return kept.set or nil end
    local set
    for _, s in ipairs(M.MainSets()) do
        if s.id == main then
            set = { id = id, name = s.name, kind = "custom", restore = "manual", slots = {} }
            local items = C_EquipmentSet.GetItemIDs and C_EquipmentSet.GetItemIDs(main) or {}
            for slot, item in pairs(items) do
                item = Plain(item)
                -- 0 and 1 stand for "empty" and "left out of the set"
                if M.SLOT_NAME[slot] and type(item) == "number" and item > 1 then set.slots[slot] = item end
            end
        end
    end
    guests[id] = { set = set or false, at = now }
    return set
end

---------------------------------------------------------------------------
-- Exclusions: asked by Automatic swaps, the trinket queue and slayer sets that go on
-- by themselves. Clicks of yours are never held back.
---------------------------------------------------------------------------
local exclude
local GROUP = { [16] = "weapons", [17] = "weapons", [18] = "ranged", [13] = "top", [14] = "bottom", [11] = "rings", [12] = "rings", [2] = "neck",
    [1] = "armor", [3] = "armor", [5] = "armor", [6] = "armor", [7] = "armor", [8] = "armor", [9] = "armor", [10] = "armor", [15] = "armor" }
local WINDOWS = { "MerchantFrame", "BankFrame", "EUI_BankFrame", "GuildBankFrame", "MailFrame", "AuctionHouseFrame", "TradeFrame" }

function M.AutoPaused()
    if not exclude.active then return false end
    if exclude:Opt("mounted") and IsMounted() then return true end
    if exclude:Opt("windows") then
        for _, name in ipairs(WINDOWS) do
            local w = _G[name]
            if w and w.IsShown and w:IsShown() then return true end
        end
    end
    return false
end

-- Leave this slot alone? By its place, what's in it now, or what would go in it.
function M.AutoSkip(slot, itemID)
    if not exclude.active then return false end
    if exclude:Opt(GROUP[slot]) then return true end
    local items, worn = M.char.swaps.items, Plain(GetInventoryItemID("player", slot))
    return (worn and items[worn] or itemID and items[itemID]) and true or false
end

local function ItemsWindow()
    return M.RowWindow("Items", {
        title = "Items left alone",
        hint = "What you're wearing. Click an item so automatic swaps never take it off or put it on; click it again to allow that.",
        columns = { { 90, "LEFT" }, { 190, "LEFT", flex = true }, { 80, "RIGHT" } },
        empty = "You're not wearing anything.",
        rows = function(win)
            local rows, seen, items = {}, {}, M.char.swaps.items
            local function Row(where, id)
                if not id or seen[id] then return end
                seen[id] = true
                rows[#rows + 1] = { itemID = id, mark = items[id], cols = { W.C(W.GREY, where), W.ItemName(id), items[id] and "left alone" or "" },
                    onClick = function() items[id] = not items[id] or nil; win:Refresh() end }
            end
            for _, s in ipairs(M.SLOTS) do Row(s[2], Plain(GetInventoryItemID("player", s[1]))) end
            for id in pairs(items) do Row("Not worn", id) end
            return rows
        end,
    })
end

---------------------------------------------------------------------------
-- Situations
---------------------------------------------------------------------------
local function In(...)
    local inside, kind = IsInInstance()
    inside, kind = Plain(inside), Plain(kind)
    if not inside then return false end
    for i = 1, select("#", ...) do if kind == select(i, ...) then return true end end
    return false
end

local function SpecGroup()
    local get = C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup or _G.GetActiveTalentGroup
    return get and Plain(get()) or nil
end

local BASE = {
    { "pvp", "Battleground or arena", function() return In("pvp", "arena") end },
    { "raid", "Raid", function() return In("raid") end },
    { "party", "Dungeon", function() return In("party") end },
    { "swim", "Swimming", function() return Plain(IsSwimming()) == true end },
    { "FORMS" },
    { "rest", "Resting, in towns and inns", function() return Plain(IsResting()) == true end },
    { "spec1", "First set of talents", function() return SpecGroup() == 1 end },
    { "spec2", "Second set of talents", function() return SpecGroup() == 2 end },
}

-- Forms and stances go by their spell, since their place on the bar changes as you learn more.
local function FormSpell(i)
    local _, _, _, spell = GetShapeshiftFormInfo(i)
    return Plain(spell)
end
local function InForm(spell)
    local i = GetShapeshiftForm and Plain(GetShapeshiftForm())
    return i and i > 0 and FormSpell(i) == spell or false
end

local byKey = {}
-- Every situation in the player's order; new ones come in at their usual place.
local function Situations()
    local list, place = {}, {}
    wipe(byKey)
    local function Add(key, label, test)
        list[#list + 1] = { key = key, label = label, test = test, usual = #list + 1 }
        byKey[key] = list[#list]
    end
    for _, b in ipairs(BASE) do
        if b[1] ~= "FORMS" then
            Add(b[1], b[2], b[3])
        elseif GetNumShapeshiftForms and GetShapeshiftFormInfo then
            for i = 1, Plain(GetNumShapeshiftForms()) or 0 do
                local spell = FormSpell(i)
                if type(spell) == "number" and not byKey["form" .. spell] then
                    local name = C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(spell))
                    Add("form" .. spell, name or "Form " .. i, function() return InForm(spell) end)
                end
            end
        end
    end
    for i, key in ipairs(M.char.swaps.order) do place[key] = i end
    for i, s in ipairs(list) do
        -- One the player hasn't seen in the list goes right after the usual one before it.
        local at, back = place[s.key], i
        while not at and back > 1 do back = back - 1; at = place[list[back].key] and place[list[back].key] + 0.5 end
        s.at = at or 0
    end
    table.sort(list, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.usual < b.usual end)
    return list
end

local function SetFor(ref) return ref ~= nil and M.SetByID(ref) or nil end

---------------------------------------------------------------------------
-- Swapping
---------------------------------------------------------------------------
-- The first situation that's true and has a set; nil = none.
local function Current(f)
    local rules = M.char.swaps.rules
    for _, s in ipairs(f.list) do
        local ref = rules[s.key]
        if ref ~= nil and SetFor(ref) and s.test() then return s, ref end
    end
end

local function Off(c, ref)
    if ref ~= nil and M.char.active[ref] then
        -- A set deleted since then can still give back what it covered.
        M.TakeOff(SetFor(ref) or { id = ref, name = "The set", slots = {} })
    end
    c.on, c.mine = nil, nil
end

local function Swap(f, situation, ref)
    local c, char = M.char.swaps, M.char
    local old = c.mine and c.on or nil
    local oldName = old and SetFor(old) and SetFor(old).name
    if ref == nil then
        local was = old and char.active[old]
        Off(c, old)
        if was and oldName and f:Opt("say") then M.Say(oldName .. " comes off again.") end
        return
    end
    local set = SetFor(ref)
    local worn = M.IsActive(set) or M.IsWorn(set)
    if not worn and next(set.slots) then
        for slot, id in pairs(set.slots) do
            local saved = char.saved[slot]
            -- Worn already as part of the last set: it belongs to this one now.
            if saved and saved.by == old and Plain(GetInventoryItemID("player", slot)) == id then saved.by = ref end
        end
        local pick = char.picks[set.kind]
        M.PutOn(set, function(slot, id)
            if M.AutoSkip(slot, id) then return true end
            local saved = char.saved[slot]
            return saved ~= nil and saved.by ~= old and saved.by ~= ref     -- a set you put on yourself
        end)
        char.picks[set.kind] = pick
        if f:Opt("say") then M.Say(situation.label .. ": " .. set.name .. " goes on.") end
    end
    if old ~= nil and old ~= ref then Off(c, old) end
    c.on, c.mine = ref, not worn
end

local function Tick(f)
    local situation, ref = Current(f)
    if ref ~= f.seen then
        f.seen, f.since = ref, GetTime()
        f.where = situation
        local win = f.window
        if win and win:IsShown() then win:Refresh() end
    end
    if ref == M.char.swaps.on or GetTime() - f.since < (f:Opt("delay") or 3) then return end
    if InCombatLockdown() or M.Swapping() or M.BlockedBy() or M.AutoPaused() then return end
    if IsMounted() and M.Carrot() then return end       -- the riding trinket is on: wait until you're down
    Swap(f, situation, ref)
end

---------------------------------------------------------------------------
-- Which set for what
---------------------------------------------------------------------------
local auto

local function Choices()
    local list = { { nil, "Nothing" } }
    for _, s in ipairs(M.MainSets()) do list[#list + 1] = { "main:" .. s.id, s.name } end
    for _, s in ipairs(M.char.sets) do list[#list + 1] = { s.id, s.name } end
    return list
end

local function Rebuild()
    if auto.active then auto.list = Situations() end
end

local function Choose(win, key)
    local rules = M.char.swaps.rules
    local function Set(ref)
        rules[key] = ref
        win:Refresh()
    end
    if MenuUtil and MenuUtil.CreateContextMenu then
        MenuUtil.CreateContextMenu(win, function(_, root)
            for _, o in ipairs(Choices()) do
                root:CreateRadio(o[2], function() return rules[key] == o[1] end, function() Set(o[1]) end)
            end
        end)
        return
    end
    local list, at = Choices(), 1
    for i, o in ipairs(list) do if o[1] == rules[key] then at = i end end
    Set(list[at % #list + 1][1])
end

local function Move(win, by)
    local order = {}
    for i, s in ipairs(Situations()) do order[i] = s.key end
    M.Shift(order, win.pick, by)
    -- Forms this character doesn't have right now keep their place at the end.
    local known = {}
    for _, key in ipairs(order) do known[key] = true end
    for _, key in ipairs(M.char.swaps.order) do if not known[key] then order[#order + 1] = key end end
    M.char.swaps.order = order
    Rebuild()
end

local function RulesWindow()
    return M.RowWindow("Rules", {
        title = "Sets for situations",
        hint = "Click a line to pick its set. When several are true, the one highest up counts. Your own gear goes back on when none is.",
        columns = { { 180, "LEFT", flex = true }, { 130, "LEFT" }, { 40, "RIGHT" } },
        rows = function(win)
            local rows = {}
            for _, s in ipairs(Situations()) do
                local ref = M.char.swaps.rules[s.key]
                local set = SetFor(ref)
                rows[#rows + 1] = { mark = win.pick == s.key,
                    cols = { s.label, set and set.name or W.C(W.GREY, ref ~= nil and "set is gone" or "-"), s.test() and W.C(W.GREEN, "now") or "" },
                    onClick = function() win.pick = s.key; win:Refresh(); Choose(win, s.key) end }
            end
            return rows
        end,
        buttons = {
            { "Up", 60, function(win) Move(win, -1) end },
            { "Down", 60, function(win) Move(win, 1) end },
        },
    })
end

auto = CF:NewFeature("gear", {
    key = "autoSwap", label = "Automatic swaps", page = "swaps",
    tip = "Puts a set on when you go into a dungeon, raid or battleground, change form, stance or talents, swim, or rest in town, and gives you back "
        .. "what you wore when that's over. Out of combat only, and slots covered by a set you put on yourself are left alone.",
    options = {
        { label = "Choose the sets", kind = "button", width = 140, click = function(f) f.window = RulesWindow(); f.window:Open() end },
        { key = "delay", label = "Seconds before it swaps", kind = "stepper", min = 1, max = 30, step = 1, big = 5, default = 3,
            tip = "So a quick dip or passing an inn doesn't change your gear." },
        { key = "say", label = "Chat message on each swap", default = true },
    },
    events = { UPDATE_SHAPESHIFT_FORMS = Rebuild, PLAYER_ENTERING_WORLD = Rebuild, EQUIPMENT_SETS_CHANGED = function() wipe(guests) end },
    Enable = function(f)
        f.seen, f.since = nil, GetTime()
        Rebuild()
        f:Every(1, Tick)
    end,
    Disable = function(f)
        CF.AfterCombat("gear.autoSwap", function()
            local c = M.char.swaps
            if f.active then return end
            Off(c, c.mine and c.on or nil)
        end)
    end,
})

---------------------------------------------------------------------------
-- Exclusions card
---------------------------------------------------------------------------
exclude = CF:NewFeature("gear", {
    key = "swapExclusions", label = "Swap exclusions", page = "swaps",
    tip = "What nothing changes by itself: not automatic swaps, not the trinket queue, not a slayer set that puts itself on. "
        .. "Your own clicks still do what you ask, and gear a set covered still comes back.",
    options = {
        { key = "windows", label = "Wait while you're shopping, banking, trading or at your mail", default = true },
        { key = "mounted", label = "Wait while you're mounted", default = true },
        { key = "weapons", label = "Leave weapons and off hand alone", default = false },
        { key = "ranged", label = "Leave the ranged slot alone", default = false },
        { key = "top", label = "Leave the top trinket alone", default = false },
        { key = "bottom", label = "Leave the bottom trinket alone", default = false },
        { key = "rings", label = "Leave rings alone", default = false },
        { key = "neck", label = "Leave the neck alone", default = false },
        { key = "armor", label = "Leave armor and cloak alone", default = false },
        { label = "Items left alone", kind = "button", width = 140, click = function() ItemsWindow():Open() end },
    },
})
