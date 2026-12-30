-- The list of gear (ItemData.lua): every piece worth listing, taken apart when first asked for.
--
--   X.Item(itemID)          { id, name, slot, hand, type, quality, level, need, about, classes, side, unique,
--                           soulbound, unsourced, set, needs } or nil. Don't change what you get: it's kept.
--                             slot     1 to 18; rings are 11, trinkets 13, weapons for the main or either hand
--                                      16, what only goes in the off hand 17, ranged weapons and relics 18
--                             hand     "two", "main", "one", "off", "shield", "held", or nil
--                             type     "cloth", "leather", "mail", "plate", "libram", "idol", "totem", or the
--                                      weapon subclass as a number (Enum.ItemWeaponSubclass); nil for the rest
--                             need     the level it asks for (0: none); about: the level somebody has it from,
--                                      which quest rewards that ask for none are judged by
--                             classes  a set { [CLASS] = true }, nil: all; side: "Alliance", "Horde" or nil
--                             needs    what else it asks for, in words ("The Defilers - Exalted")
--                             unsourced  nobody was known to give it in WoW Classic, nor in WoW Forever
--   X.EachItem(slot, fn)    fn(item) for everything that goes there: 12 is 11, 14 is 13, 17 has the one-handers too
--   X.EachID(slot, fn)      fn(itemID) for the ones listed under just that slot; takes no memory, unlike EachItem
--   X.ItemStats(item)       its stats as X.Stats gives them (Stats.lua)
--   X.Set(setID)            { id, name, pieces = { itemID, ... }, bonus = { { n, stats, unknown = { text } }, ... } } or nil
--   X.Learn(link)           keeps an equippable blue or epic we don't list, or an uncommon piece as good as those we do
--
-- The list isn't everything: some pieces the client knows by number (tier 2 among them) are not in the data we
-- have. What the player comes across is added: saved in db.learnedItems[itemID] = "slot;" and a line as in
-- ItemData.lua, its effects written out at the end. Those items have learned = true.

local _, CF = ...
local X = CF.Best
local data = X.data

local HAND = { ["2"] = "two", m = "main", ["1"] = "one", o = "off", s = "shield", h = "held" }
local TYPE = { c = "cloth", l = "leather", m = "mail", p = "plate", b = "libram", i = "idol", t = "totem" }
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", nil, "SHAMAN", "MAGE", "WARLOCK", nil, "DRUID" }

local MOST = 1000                -- learned items kept
local M = CF.modules.best
local Plain = CF.Plain
local items = {}        -- [itemID] = item, or false when it isn't in the list
local slots = {}        -- [slot] = { item, ... } once taken apart
local sets, effects

local limitsOf = {}     -- [hex] = the set, one for every item that has it
local function Classes(hex)
    if hex == "" then return nil end
    if limitsOf[hex] then return limitsOf[hex] end
    local n, out = tonumber(hex, 16), {}
    limitsOf[hex] = out
    for i = 1, 11 do
        if n % 2 == 1 and CLASSES[i] then out[CLASSES[i]] = true end
        n = math.floor(n / 2)
    end
    return out
end

local function Parse(line, slot)
    local c, n = {}, 0
    for v in (line .. ";"):gmatch("([^;]*);") do n = n + 1; c[n] = v end
    local id = tonumber(c[1])
    if items[id] then return items[id] end
    local quality, level, need = tonumber(c[3]), tonumber(c[4]), tonumber(c[5]) or 0
    local held, kind = "", c[6] or ""
    if slot == 16 or slot == 17 then held, kind = kind:sub(1, 1), kind:sub(2) end
    local limits, flags = c[7] or "", c[8] or ""
    local side = limits:match("[AH]$")
    -- What most lack is added after: a constructor makes room for every key it names, nil or not, and there are thousands of these
    local it = {
        id = id, name = c[2], slot = slot, quality = quality, level = level, need = need,
        about = need > 1 and need or math.max(1, math.min(60, level - 5)),
    }
    local rest = {
        hand = HAND[held], type = tonumber(kind) or TYPE[kind],
        classes = Classes(limits:gsub("[AH]$", "")), side = side == "A" and "Alliance" or side == "H" and "Horde" or nil,
        unique = flags:find("u", 1, true) and true or nil, soulbound = flags:find("p", 1, true) and true or nil,
        unsourced = flags:find("n", 1, true) and true or nil,
        set = tonumber(c[9]), code = c[10] or "", needs = c[11],
    }
    for k, v in pairs(rest) do it[k] = v end
    items[id] = it
    return it
end

local learned = {}      -- [slot] = { item, ... }
local LoadLearned
local function Slot(slot)
    local list = slots[slot]
    if list then return list end
    LoadLearned()
    list = {}
    for line in (data.items[slot] or ""):gmatch("[^\n]+") do list[#list + 1] = Parse(line, slot) end
    slots[slot], data.items[slot] = list, nil      -- the text is done with
    for _, it in ipairs(learned[slot] or {}) do list[#list + 1] = it end
    return list
end

function X.Item(itemID)
    LoadLearned()
    local it = items[itemID]
    if it ~= nil then return it or nil end
    if type(itemID) ~= "number" then return nil end
    local want = "\n" .. itemID .. ";"
    for slot, text in pairs(data.items) do
        local at = text:sub(1, #want - 1) == want:sub(2) and 0 or text:find(want, 1, true)
        if at then
            local stop = text:find("\n", at + 1, true)
            return Parse(text:sub(at + 1, stop and stop - 1), slot)
        end
    end
    items[itemID] = false
    return nil
end

-- The IDs alone, without taking the items apart: for going through all of them.
function X.EachID(slot, fn)
    LoadLearned()
    if slots[slot] then
        for _, it in ipairs(slots[slot]) do fn(it.id) end
        return
    end
    for id in ("\n" .. (data.items[slot] or "")):gmatch("\n(%d+);") do fn(tonumber(id)) end
    for _, it in ipairs(learned[slot] or {}) do fn(it.id) end
end

function X.EachItem(slot, fn)
    if slot == 12 or slot == 14 then slot = slot - 1 end
    if slot == 17 then
        for _, it in ipairs(Slot(16)) do if it.hand == "one" then fn(it) end end
    end
    for _, it in ipairs(Slot(slot)) do fn(it) end
end

---------------------------------------------------------------------------
-- Stats and effects as the data writes them: a letter and a number, "!n" for an effect
---------------------------------------------------------------------------
local function Effect(n)
    if not effects then
        effects = {}
        for line in data.effects:gmatch("[^\n]+") do effects[#effects + 1] = line end
        data.effects = nil
    end
    return effects[n]
end

-- Adds a code's stats to a table; returns the texts of its effects.
local function Read(code, stats)
    for letter, v in code:gmatch("(%a)([%d.]+)") do
        local stat = data.codes[letter]
        if stat then stats[stat] = (stats[stat] or 0) + tonumber(v) end
    end
    local texts
    for n in code:gmatch("!(%d+)") do
        texts = texts or {}
        texts[#texts + 1] = Effect(tonumber(n))
    end
    return texts
end

function X.ItemStats(it)
    if not it.stats then
        local s = {}
        X.AddEffects(s, Read(it.code, s) or it.effects)
        s.set = it.set
        it.stats, it.code = s, nil
    end
    return it.stats
end

function X.Set(setID)
    if not setID then return nil end
    if not sets then
        sets = {}
        for line in data.sets:gmatch("[^\n]+") do
            local id, name, rest = line:match("^(%d+);([^;]*);(.*)$")
            if id then sets[tonumber(id)] = { id = tonumber(id), name = name, text = rest } end
        end
        data.sets = nil
    end
    local set = sets[setID]
    if not set then return nil end
    if not set.bonus then
        set.bonus, set.pieces = {}, {}
        for id in set.text:match("^[^;]*"):gmatch("%d+") do set.pieces[#set.pieces + 1] = tonumber(id) end
        for n, code in set.text:gmatch("(%d+)=([^;]*)") do
            local s = {}
            X.AddEffects(s, Read(code, s))
            set.bonus[#set.bonus + 1] = { n = tonumber(n), stats = s, unknown = s.unknown }
            s.unknown = nil
        end
        table.sort(set.bonus, function(a, b) return a.n < b.n end)
        set.text = nil
    end
    return set
end

---------------------------------------------------------------------------
-- Learning what isn't listed
---------------------------------------------------------------------------
local LETTER = {}           -- [stat] = its letter
for letter, stat in pairs(data.codes) do LETTER[stat] = letter end
local HAND_AS, TYPE_AS = {}, {}
for k, v in pairs(HAND) do HAND_AS[v] = k end
for k, v in pairs(TYPE) do TYPE_AS[v] = k end
local SLOTS = {}
for _, slot in ipairs({ 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 13, 15, 16, 17, 18 }) do SLOTS[slot] = true end
local count = 0

-- A saved line, checked, as an item; nil when anything about it is off.
local function Check(id, text)
    if type(id) ~= "number" or type(text) ~= "string" or #text > 1500 or text:find("[%c|]") then return nil end
    local slot, line = text:match("^(%d+);(.*)$")
    slot = tonumber(slot)
    if not SLOTS[slot] then return nil end
    local c, n = {}, 0
    for v in (line .. ";"):gmatch("([^;]*);") do n = n + 1; c[n] = v end
    local quality, level, need = tonumber(c[3]), tonumber(c[4]), tonumber(c[5] == "" and 0 or c[5])
    if n < 10 or tonumber(c[1]) ~= id or #c[2] < 1 or #c[2] > 80 or not (quality and quality >= 2 and quality <= 5 and quality % 1 == 0)
        or not (level and level >= 1 and level <= 200) or not (need and need >= 0 and need <= 60) or not c[7]:find("^%x*$") or #c[7] > 3
        or not c[8]:find("^[up]*$") or not c[9]:find("^%d*$") then return nil end
    local held, kind = "", c[6]
    if slot == 16 or slot == 17 then held, kind = kind:sub(1, 1), kind:sub(2) end
    if held ~= "" and not HAND[held] or slot == 16 and held == "" or kind ~= "" and not TYPE[kind] and not (kind:find("^%d%d?$") and tonumber(kind) <= 20) then return nil end
    for letter, v in c[10]:gmatch("(%a)([^%a]*)") do
        v = v:find("^%d+%.?%d*$") and tonumber(v)
        if not data.codes[letter] or not v or v > 20000 then return nil end
    end
    if c[10] ~= "" and not c[10]:find("^%a[%a%d.]*$") then return nil end
    items[id] = nil
    local it = Parse(table.concat(c, ";", 1, 10), slot)
    it.learned = true
    for i = 11, math.min(n, 18) do
        if c[i] ~= "" then it.effects = it.effects or {}; table.insert(it.effects, c[i]) end
    end
    return it
end

local function Put(it)
    learned[it.slot] = learned[it.slot] or {}
    table.insert(learned[it.slot], it)
    if slots[it.slot] then table.insert(slots[it.slot], it) end
end

local loaded
function LoadLearned()
    if loaded or not M.db then return end
    loaded = true
    if type(M.db.learnedItems) ~= "table" then M.db.learnedItems = nil return end
    for id, text in pairs(M.db.learnedItems) do
        -- Listed since: ours is as good
        local it = count < MOST and not X.Item(id) and Check(id, text)
        if it then count = count + 1; Put(it) else M.db.learnedItems[id] = nil end
    end
end

local function Global(name, english) local g = _G[name] return type(g) == "string" and g or english end

-- What the client's tooltip says, as a saved line; nil while it isn't loaded, false when it isn't worth keeping.
local function Line(id)
    if C_Item.IsItemDataCachedByID and not Plain(C_Item.IsItemDataCachedByID(id)) then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        return nil
    end
    local name, _, quality, level, need = C_Item.GetItemInfo(id)
    name, quality, level, need = Plain(name), Plain(quality), Plain(level), Plain(need) or 0
    local tip = name and C_TooltipInfo and C_TooltipInfo.GetItemByID and C_TooltipInfo.GetItemByID(id)
    if not tip or not tip.lines or #tip.lines < 2 then return nil end
    local at = X.Describe(id)
    if not at or not SLOTS[at.slot] or not quality or quality < 2 or quality > 5 or need > 60 then return false end
    local s, effects, classes, flags = {}, {}, 0, ""
    local random, pickup = Global("ITEM_RANDOM_ENCHANT", "<Random additional stats>"), Global("ITEM_BIND_ON_PICKUP", "Binds when picked up")
    local unique, unique2 = Global("ITEM_UNIQUE", "Unique"), Global("ITEM_UNIQUE_EQUIPPABLE", "Unique-Equipped")
    local allowed = "^" .. Global("ITEM_CLASSES_ALLOWED", "Classes: %s"):gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", "(.+)") .. "$"
    for i, line in ipairs(tip.lines) do
        for _, side in ipairs({ "leftText", "rightText" }) do
            local text = Plain(line[side])
            if i > 1 and type(text) == "string" and text ~= "" then
                if text:find(random, 1, true) then return false end
                local names = text:match(allowed)
                if names then
                    for c = 1, 11 do
                        local called = CLASSES[c] and (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[CLASSES[c]] or CLASSES[c]:sub(1, 1) .. CLASSES[c]:sub(2):lower())
                        if called and names:find(called, 1, true) then classes = classes + 2 ^ (c - 1) end
                    end
                elseif text == pickup then flags = flags .. "p"
                elseif text == unique or text == unique2 then flags = flags .. "u"
                else
                    local _, effect = X.ReadLine(text, s)
                    if effect then effects[#effects + 1] = effect end
                end
            end
        end
    end
    local code, more = {}, #effects > 0
    for stat, v in pairs(s) do
        if LETTER[stat] and v > 0 then code[#code + 1] = LETTER[stat] .. ("%.2f"):format(v):gsub("%.?0+$", ""); more = more or stat ~= "armor" and stat ~= "dps" and stat ~= "speed" end
    end
    if not more then return false end       -- nothing to weigh, or its stats differ from drop to drop
    table.sort(code)
    local function Tidy(t) return (t:gsub("[%c|;]", " ")) end
    local out = { at.slot, id, Tidy(name), quality, level, need, (HAND_AS[at.hand] or "") .. (TYPE_AS[at.type] or at.type or ""), classes > 0 and ("%x"):format(classes) or "",
        flags, Plain((select(16, C_Item.GetItemInfo(id)))) or "", table.concat(code) }
    for i = 1, math.min(#effects, 6) do out[#out + 1] = Tidy(effects[i]):sub(1, 220) end
    return table.concat(out, ";")
end

-- An uncommon piece is only worth keeping when it's as good for you as the uncommon ones of its slot, type and level, and
-- not far behind the rare ones (some slots have hardly an uncommon one listed).
local function GoodEnough(it)
    local spec = X.Spec()
    if not X.Usable(it.id, spec, 60) then return false end
    local mine, best = X.Score(it.id, spec, 60) or 0, 0
    X.EachItem(it.slot, function(o)
        if o ~= it and o.quality <= 3 and o.type == it.type and o.hand == it.hand and math.abs(o.about - it.about) <= 5 then best = math.max(best, (X.Score(o.id, spec, 60) or 0) * (o.quality == 2 and 1 or 0.7)) end
    end)
    return mine > 0 and mine >= best
end

-- When it's full, the least of them goes: lowest quality, then lowest item level.
local function Room(it)
    if count < MOST then return true end
    local worst, list, at
    for _, l in pairs(learned) do
        for i, o in ipairs(l) do
            if not worst or o.quality < worst.quality or o.quality == worst.quality and o.level < worst.level then worst, list, at = o, l, i end
        end
    end
    if not worst or worst.quality > it.quality or worst.quality == it.quality and worst.level >= it.level then return false end
    table.remove(list, at)
    for i, o in ipairs(slots[worst.slot] or {}) do if o == worst then table.remove(slots[worst.slot], i) break end end
    M.db.learnedItems[worst.id], items[worst.id], count = nil, false, count - 1
    return true
end

-- true: kept; false: not worth it or listed already; nil: the game doesn't have it yet
local function Take(id)
    if X.Item(id) then return false end
    local line = Line(id)
    if not line then return line end
    local it = Check(id, line)
    if it and (it.quality == 2 and not GoodEnough(it) or not Room(it)) then it = nil end
    if not it then items[id] = false return false end
    M.db.learnedItems = M.db.learnedItems or {}
    M.db.learnedItems[id] = line
    count = count + 1
    Put(it)
    X.Changed()
    return true
end

---------------------------------------------------------------------------
-- What the client shows anyway: a few looked at each second, never in a fight, only while something here is on
---------------------------------------------------------------------------
local queue, tried, working = {}, {}, false
local function Wanted()
    if not M.running or not M.db then return false end
    for _, f in ipairs(M.features or {}) do if f.active then return true end end
    return false
end

local function Work()
    if #queue == 0 or not Wanted() then working = false; wipe(queue) return end
    C_Timer.After(1, Work)
    if InCombatLockdown() then return end
    for _ = 1, math.min(3, #queue) do
        local id = table.remove(queue, 1)
        local ok, kept = CF.Try("best.learn", Take, id)
        if ok and kept == nil and tried[id] < 5 then tried[id] = tried[id] + 1; queue[#queue + 1] = id end
    end
end

function X.Learn(link)
    link = Plain(link)
    if type(link) ~= "string" or not Wanted() then return end
    local text = link:match("item:([%-%d:]+)")
    if not text then return end
    local f = { strsplit(":", text) }
    local id = tonumber(f[1])
    -- "of the ..." gear: its stats are the drop's, not the item's
    if not id or tried[id] or items[id] or #queue >= 300 or (f[7] or "") ~= "" and f[7] ~= "0" then return end
    tried[id] = 1
    local _, _, _, loc = C_Item.GetItemInfoInstant(id)
    if type(Plain(loc)) ~= "string" or loc == "" or loc == "INVTYPE_NON_EQUIP" or loc == "INVTYPE_NON_EQUIP_IGNORE" or loc == "INVTYPE_BAG" or loc == "INVTYPE_BODY" or loc == "INVTYPE_TABARD" then return end
    queue[#queue + 1] = id
    if not working then working = true; C_Timer.After(1, Work) end
end

local function LearnWorn(unit)
    for slot = 1, 18 do if slot ~= 4 then X.Learn(GetInventoryItemLink(unit, slot)) end end
end
local function LearnOwn()
    if not Wanted() or InCombatLockdown() then return end
    LearnWorn("player")
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for i = 1, Plain(C_Container.GetContainerNumSlots(bag)) or 0 do
            -- The link is only made for what hasn't been looked at: this runs at every loot
            local id = Plain(C_Container.GetContainerItemID(bag, i))
            if id and not tried[id] and not items[id] then X.Learn(C_Container.GetContainerItemLink(bag, i)) end
        end
    end
end
CF.On("PLAYER_ENTERING_WORLD", function() C_Timer.After(10, LearnOwn) end)
CF.On("BAG_UPDATE_DELAYED", LearnOwn)
CF.On("PLAYER_EQUIPMENT_CHANGED", LearnOwn)
CF.On("CHAT_MSG_LOOT", function(text) text = Plain(text); if type(text) == "string" then X.Learn(text:match("|Hitem:[^|]+")) end end)
CF.On("LOOT_OPENED", function()
    if GetLootSlotLink then for i = 1, Plain(GetNumLootItems()) or 0 do X.Learn(GetLootSlotLink(i)) end end
end)
CF.On("START_LOOT_ROLL", function(roll) if GetLootRollItemLink then X.Learn(GetLootRollItemLink(roll)) end end)
CF.On("INSPECT_READY", function(guid)
    guid = Plain(guid)
    if not guid or InCombatLockdown() then return end
    for _, unit in ipairs({ "target", "mouseover", "focus" }) do
        if Plain(UnitGUID(unit)) == guid then return LearnWorn(unit) end
    end
    local unit = UnitTokenFromGUID and Plain(UnitTokenFromGUID(guid))
    if unit then LearnWorn(unit) end
end)
if TooltipDataProcessor and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(_, d)
        if d and not InCombatLockdown() then X.Learn(d.hyperlink) end
    end)
end
