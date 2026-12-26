-- Training & talents: what your class trainer teaches. Works without any feature switched on.
--
--   S.All()          every spell rank a trainer has for your class, race and side, by level: rows of
--                    { id, name, rank ("Rank 2" or nil), level, cost (copper or nil), seen = true when
--                    that price was seen at a trainer (else it's Classic's), needs = the row of the rank
--                    before it, unsure = only the game's tables list it, portal = a portal trainer teaches
--                    it, locked = it belongs to a talent or quest spell you don't have }
--   S.Now()          what you could learn right now, the cheaper things of a level first
--   S.At(level)      what that level brings (not known yet, not locked)
--   S.Next()         the next level that brings something, and its rows
--   S.Known(id)      do you know this rank, or a higher one of the same spell
--   S.Sum(rows)      copper, and how many of them have no known price
--   S.Row(id)        the row of one spell, or nil
--   S.Ignored(row), S.Ignore(row, on)   a spell the player never wants to hear about (every rank of it)
--   S.ReadTrainer()  reads the open trainer window: prices are kept, and it returns what's listed as
--                    { index, id, row, name, rank, kind = "available"|"unavailable"|"used", cost, level, icon },
--                    or nil when it isn't your class's trainer
--   S.OnChange(fn)   called after prices, known spells or the ignore list changed
--
-- The data (SpellData.lua) is "id,level,cost,flags": see tools/training_spells.py for the flags. Saved for
-- the account in db.spells: price[id] = the last price seen, extra[CLASS][id] = level of a spell a
-- trainer taught that the data doesn't have, absent[CLASS][id] = an unsure one a trainer didn't list.

local _, CF = ...
local R, Plain = CF.Training, CF.Plain
local M = CF.modules.training
local S = {}
R.Spells = S

local function Number(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end

local TOKEN = Plain((select(2, UnitClass("player"))))

local function Store()
    if not M.db then return { price = {}, extra = {}, absent = {} } end
    local s = M.db.spells or {}
    M.db.spells = s
    s.price, s.extra, s.absent = s.price or {}, s.extra or {}, s.absent or {}
    return s
end

local function Mine(t)
    t[TOKEN] = t[TOKEN] or {}
    return t[TOKEN]
end

local watchers = {}
function S.OnChange(fn) watchers[#watchers + 1] = fn end
function S.Changed() for _, fn in ipairs(watchers) do CF.Try("training", fn) end end

function S.Level() return Number(UnitLevel("player")) or 1 end

---------------------------------------------------------------------------
-- The data
---------------------------------------------------------------------------
local rows, byID        -- every row of the class; rows[i].family is the list of its ranks

local function Add(id, level, cost, flags, family)
    local row = { id = id, level = level, classic = cost, family = family, at = #family + 1 }
    row.kind = flags:match("^[tqb]")
    row.unsure = flags:find("u", 1, true) and true or nil
    row.portal = flags:find("p", 1, true) and true or nil
    row.side = flags:match("[AH]")
    local races = flags:match("r[%dr]*")
    if races then
        row.races = {}
        for r in races:gmatch("%d+") do row.races[tonumber(r)] = true end
    end
    family[row.at] = row
    rows[#rows + 1] = row
    byID[id] = row
    return row
end

local function Load()
    if rows then return end
    rows, byID = {}, {}
    for spell in ((CF.TRAINING_SPELLS or {})[TOKEN] or ""):gmatch("[^;]+") do
        local family = {}
        for rank in spell:gmatch("[^+]+") do
            local id, level, cost, flags = rank:match("^(%d+),(%d+),(%d*),?(%w*)$")
            if id then Add(tonumber(id), tonumber(level), tonumber(cost), flags, family) end
        end
    end
    CF.TRAINING_SPELLS = nil        -- taken apart: the text isn't needed again
    for id, level in pairs(Mine(Store().extra)) do
        if not byID[id] then Add(id, level, nil, "", {}).extra = true end
    end
end

local function ForMe(row)
    if row.side and row.side ~= (Plain((UnitFactionGroup("player"))) or ""):sub(1, 1) then return false end
    return not row.races or row.races[Plain((select(3, UnitRace("player"))))] or false
end

local function Has(id)
    local C = CF.Class and CF.Class.Known
    if C then return C(id) end
    local B = C_SpellBook
    local fn = B and (B.IsSpellKnown or B.IsSpellKnownOrInSpellBook) or IsPlayerSpell
    return fn and Plain(fn(id)) and true or false
end

local function KnownRow(row)
    for i = row.at, #row.family do
        if Has(row.family[i].id) then return true end
    end
    return false
end

function S.Known(id)
    Load()
    local row = byID[id]
    if row then return KnownRow(row) end
    return Has(id)
end

-- A later rank of a talent or a quest's spell can only be trained once you have the first.
local function Locked(row)
    for i = 1, row.at - 1 do
        local r = row.family[i]
        if r.kind and not KnownRow(r) then return true end
    end
    return false
end

-- Names come from the client, so they're in its language. A rank can be missing until the client
-- has loaded that spell; it's asked for, and there the next time.
local function Fill(row)
    row.name = row.name or Text(C_Spell.GetSpellName(row.id))
    if not row.rank and C_Spell.GetSpellSubtext then
        row.rank = Text(C_Spell.GetSpellSubtext(row.id))
        if not row.rank and not row.asked and C_Spell.RequestLoadSpellData then
            row.asked = true
            C_Spell.RequestLoadSpellData(row.id)
        end
    end
    local price = Store().price[row.id]
    row.seen = price and true or nil
    row.cost = price or row.classic
    local before = row.family[row.at - 1]
    row.needs = before
    if before and not before.name then before.name = Text(C_Spell.GetSpellName(before.id)) end
    row.locked = Locked(row) or nil
    return row
end

function S.Row(id)
    Load()
    return byID[id] and Fill(byID[id])
end

local function ByLevel(a, b)
    if a.level ~= b.level then return a.level < b.level end
    local x, y = a.cost or math.huge, b.cost or math.huge
    if x ~= y then return x < y end
    return a.id < b.id
end

function S.All()
    Load()
    local out, absent = {}, Mine(Store().absent)
    for _, row in ipairs(rows) do
        if not row.kind and not absent[row.id] and ForMe(row) then
            Fill(row)
            if row.name then out[#out + 1] = row end
        end
    end
    table.sort(out, ByLevel)
    return out
end

local function Pick(want)
    local out = {}
    for _, row in ipairs(S.All()) do
        if want(row.level) and not row.locked and not KnownRow(row) then out[#out + 1] = row end
    end
    return out
end
function S.Now()
    local mine = S.Level()
    return Pick(function(level) return level <= mine end)
end
function S.At(level) return Pick(function(l) return l == level end) end
function S.Next()
    local mine, level, out = S.Level(), nil, {}
    for _, row in ipairs(Pick(function(l) return l > mine end)) do
        if not S.Ignored(row) then
            level = level or row.level
            if row.level == level then out[#out + 1] = row end
        end
    end
    return level, out
end

function S.Sum(list)
    local sum, blank = 0, 0
    for _, row in ipairs(list) do
        if row.cost then sum = sum + row.cost else blank = blank + 1 end
    end
    return sum, blank
end

---------------------------------------------------------------------------
-- Spells the player doesn't want (char.trainIgnore[ID of its first rank in the data])
---------------------------------------------------------------------------
local function Ignores()
    if not M.char then return {} end
    M.char.trainIgnore = M.char.trainIgnore or {}
    return M.char.trainIgnore
end
function S.Ignored(row) return Ignores()[row.family[1].id] or false end
function S.Ignore(row, on)
    Ignores()[row.family[1].id] = on and true or nil
    S.Changed()
end
-- Leaves the ignored ones out of a list.
function S.Wanted(list)
    local out = {}
    for _, row in ipairs(list) do if not S.Ignored(row) then out[#out + 1] = row end end
    return out
end

---------------------------------------------------------------------------
-- The trainer window
---------------------------------------------------------------------------
-- The window doesn't say which spell a line is: its name and rank do, or else its tooltip.
local function Lookup()
    local at = {}
    for _, row in ipairs(rows) do
        if ForMe(row) then
            Fill(row)
            if row.name then
                local key = row.name .. "|" .. (row.rank or "")
                at[key] = at[key] == nil and row or false       -- false: two of that name
            end
        end
    end
    return at
end

local function TooltipSpell(i)
    local data = C_TooltipInfo and C_TooltipInfo.GetTrainerService and C_TooltipInfo.GetTrainerService(i)
    if type(data) ~= "table" then return end
    local kind = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Spell
    if kind and Number(data.type) ~= kind then return end
    return Number(data.id)
end

local function Filter(kind) return not GetTrainerServiceTypeFilter or Plain(GetTrainerServiceTypeFilter(kind)) and true or false end

function S.ReadTrainer()
    if not (GetNumTrainerServices and GetTrainerServiceInfo and GetTrainerServiceCost) then return end
    local general = Enum and Enum.TrainerType and Enum.TrainerType.General or 0
    if C_Trainer and C_Trainer.GetTrainerType and Number(C_Trainer.GetTrainerType()) ~= general then return end
    if IsTradeskillTrainer and Plain(IsTradeskillTrainer()) then return end
    Load()
    local at, list, matched = Lookup(), {}, 0
    for i = 1, Number(GetNumTrainerServices()) or 0 do
        local name, kind, icon, level, rank = GetTrainerServiceInfo(i)
        name, rank = Text(name), Text(rank)
        if name then
            local row = at[name .. "|" .. (rank or "")] or nil
            local id = row and row.id or TooltipSpell(i)
            row = row or byID[id]
            if row then matched = matched + 1 end
            list[#list + 1] = {
                index = i, id = id, row = row, name = name, rank = rank, kind = Plain(kind), icon = Plain(icon),
                level = Number(level) or 0, cost = Number((GetTrainerServiceCost(i))),
            }
        end
    end
    -- Riding, weapon and other classes' trainers teach nothing we know of.
    if matched == 0 then return end

    local s, changed = Store(), false
    local absent, extra = Mine(s.absent), Mine(s.extra)
    local here, top = {}, 0
    for _, e in ipairs(list) do
        if e.id then
            if not e.row then
                extra[e.id] = e.level
                e.row = Fill(Add(e.id, e.level, nil, "", {}))
                e.row.extra = true
                changed = true
            end
            here[e.id] = true
            if absent[e.id] then absent[e.id] = nil; changed = true end
            if e.cost and e.kind ~= "used" and s.price[e.id] ~= e.cost then
                s.price[e.id], changed = e.cost, true
            end
            if not (e.row.unsure or e.row.portal or e.row.extra) then top = math.max(top, e.row.level) end
        end
    end
    -- What only the game's tables know of and this trainer should have but doesn't isn't taught, or not
    -- by trainers. A trainer in a starting area only counts up to the highest level it teaches.
    if Filter("available") and Filter("unavailable") then
        for _, row in ipairs(rows) do
            if row.unsure and not row.portal and row.level <= top and not here[row.id] and not absent[row.id]
                and ForMe(row) and not KnownRow(row) and not Locked(row) then
                absent[row.id], changed = true, true
            end
        end
    end
    for _, e in ipairs(list) do if e.row then Fill(e.row) end end
    if changed then S.Changed() end
    return list
end
