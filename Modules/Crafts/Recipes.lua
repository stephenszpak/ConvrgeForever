-- Professions: the recipes. What the other files here ask is listed at the top of Crafts.lua; it
-- all works with no feature on. This file adds to that list:
--
--   K.LINES              the professions with recipes, in alphabetical order (skill line IDs)
--   K.LineName(line)     a profession's name; K.Base(line) its main skill line (171 for 2937)
--   K.Mine()             the professions of this character with recipes, a list of lines
--   K.Seen(line)         was this character's list of recipes read: they are, the first time its
--                        window is opened
--   K.Green(r)           the skill at which a recipe turns green; Classic's halfway point
--   K.Color(r, rank)     "red" (can't learn it yet), "orange", "yellow", "green" or "grey"; "?" when
--                        the points aren't known. K.COLORS[color] = { r, g, b }
--   K.Chance(r, rank)    the chance of a skill point, 0 to 1, or nil. An estimate: always while orange,
--                        then less with every point until it's grey
--   K.Unit(itemID)       what one costs you: copper and "vendor" or the price's source; nil when unknown
--   K.Reachable(r)       has it a source this character could use: a list of its sources
--   K.OfRecipe(itemID)   the recipe an item like "Pattern: ..." teaches, or nil
--   K.OnChange(fn)       fn(bags): bags is true when nothing but the bags changed
--   K.Ranks(line)        what raises the cap: { cap, skill, level, cost, who, source }, lowest first (also
--                        for herbalism, skinning and fishing); Classic's
--   K.ReadTrainer()      the open profession trainer's recipes, { r, kind, cost, skill }, and its line
--   K.IsFavorite(id), K.SetFavorite(id, on), K.Favorites()   for the whole account
--
-- A recipe also has `ups` (skill points a craft gives, when more than one), `cooldown` (seconds, from an
-- hour up), `guess` (nobody knows the
-- skill it's learned at: `learn` is then where it turns yellow), and `new` (not in our data: read from
-- the game; its yellow point is nil until a window showed it). `green` is always worked out.
-- A source is { kind, item = the recipe's item, cost, who = { { name, side = "A"|"H"|"B", map, x, y } },
-- from = a creature or quest, side, rep = true when a vendor wants a
-- reputation first, old = true when only Classic's data says so }; kind is "trainer",
-- "vendor", "drop" (`from` nil: from all over the world), "quest", "item" (there is a recipe item, where
-- it comes from isn't known) or "start" (known from the beginning).
--
-- What the client itself says wins over the data:
--   db.recipes[spellID] = { line, name, item, makes, grey, learn, reagents = "id:n+id:n",
--       cost, trainer = who teaches it, vendor = { who sells it, item =, cost = } }, seen in game
--   db.sold[itemID]     = copper for one, as a vendor with any number of them asked
--   db.checked[line]    = the game's build when a window's recipes were last compared with the data
--   db.favorites[spellID] = true
--   char.known[line]    = { [spellID] = true }, there once the window was opened

local _, CF = ...
local K = CF.Crafts
local M = CF.modules.crafts
local Plain = CF.Plain
local floor, max = math.floor, math.max

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end

local NAMES = { [171] = "Alchemy", [164] = "Blacksmithing", [185] = "Cooking", [333] = "Enchanting", [202] = "Engineering",
    [129] = "First Aid", [165] = "Leatherworking", [186] = "Mining", [197] = "Tailoring", [182] = "Herbalism", [393] = "Skinning", [356] = "Fishing" }
K.LINES = { 171, 164, 185, 333, 202, 129, 165, 186, 197 }
-- The client also has a line for each profession under the main one; skill points go there.
local BASE = { [2937] = 171, [2938] = 164, [2939] = 185, [2940] = 333, [2941] = 202, [2942] = 129, [2943] = 356, [2944] = 182,
    [2945] = 165, [2946] = 186, [2947] = 393, [2948] = 197 }
local HAS = {}
for _, line in ipairs(K.LINES) do HAS[line] = true end

function K.Base(line) return BASE[line] or line end
function K.LineName(line)
    line = K.Base(line)
    local fn = C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName
    return fn and Text(fn(line)) or NAMES[line] or "Skill " .. tostring(line)
end

---------------------------------------------------------------------------
-- Telling the others
---------------------------------------------------------------------------
local watchers, due, bagsOnly = {}, false, true
function K.OnChange(fn) watchers[#watchers + 1] = fn end
local function Changed(bags)
    if bags ~= true then bagsOnly = false end
    if due or #watchers == 0 or not M.running then return end
    due = true
    C_Timer.After(0.5, function()
        local bags = bagsOnly
        due, bagsOnly = false, true
        for _, fn in ipairs(watchers) do CF.Try("crafts", fn, bags) end
    end)
end
K.Changed = Changed

---------------------------------------------------------------------------
-- The data (RecipeData.lua, written by tools/recipes.py), taken apart one profession at a time
---------------------------------------------------------------------------
local DATA = CF.RECIPES or {}
local byID, lists, byItem = {}, {}, {}
local people, groups

local function People(group)
    if not people then
        people, groups = {}, {}
        for text in (DATA.PEOPLE or ""):gmatch("[^;]+") do
            local name, side, map, x, y = strsplit("~", text)
            people[#people + 1] = { name = name, side = side, map = tonumber(map), x = (tonumber(x) or 0) / 1000, y = (tonumber(y) or 0) / 1000 }
        end
        for text in (DATA.GROUPS or ""):gmatch("[^;]+") do groups[#groups + 1] = text end
    end
    local g = groups[group]
    if type(g) == "string" then
        local list = {}
        for i in g:gmatch("%d+") do list[#list + 1] = people[tonumber(i)] end
        groups[group], g = list, list
    end
    return g
end

local KIND = { t = "trainer", v = "vendor", d = "drop", q = "quest", i = "item", s = "start" }
-- kind, recipe item, ":" copper, "@" group of people, "=" a name, "^" a side, "#" only with
-- a reputation; "!" after the kind: the
-- game's own tables say so, not only Classic's.
local function Source(text)
    local s = { kind = KIND[text:sub(1, 1)], old = text:sub(2, 2) ~= "!" or nil }
    s.item = tonumber(text:match("^%a!?(%d+)"))
    s.cost = tonumber(text:match(":(%d+)"))
    s.group = tonumber(text:match("@(%d+)"))
    s.rep = text:sub(-1) == "#" or nil
    s.from = text:match("=([^%^]+)")
    s.side = text:match("%^(%a)$")
    return s
end
local function Sources(text)
    local list = {}
    for part in (text or ""):gmatch("[^/]+") do
        local s = Source(part)
        if s.kind then
            if s.group then s.who = People(s.group) end
            list[#list + 1] = s
        end
    end
    return list
end

-- A recipe item nobody could place may be known to drop in a dungeon (Best's RecipeDrops.lua).
local function Dropped(list)
    for _, s in ipairs(list) do
        local r = s.kind == "item" and s.item and CF.Best and CF.Best.Recipe and CF.Best.Recipe(s.item)
        if r and (r.drops[1] or r.pool) then
            local from, seen = {}, {}
            for n, d in ipairs(r.drops) do from[n] = d.name .. ", " .. d.where end
            for _, b in ipairs(r.pool or {}) do
                if not seen[b[2]] then seen[b[2]] = true; from[#from + 1] = (#from == 0 and "bosses in " or "") .. b[2].name end
            end
            s.kind, s.from, s.old = "drop", table.concat(from, r.pool and ", " or " or "), r.drops[1] and r.drops[1].classic
        end
    end
    return list
end

local function Reagents(text)
    local list = {}
    for id, n in (text or ""):gmatch("(%d+):?(%d*)") do list[#list + 1] = { tonumber(id), tonumber(n) or 1 } end
    return list
end

local function Fill(r)
    if r.named then return r end
    local name = C_Spell and C_Spell.GetSpellName and Text(C_Spell.GetSpellName(r.id))
    if name then r.name, r.named = name, true end
    return r
end

local function Saved() return M.db and M.db.recipes or {} end

-- What a window or trainer said, over what the data says.
local function Override(r, o)
    if o.item then r.item = o.item end
    if o.makes then r.makes = o.makes end
    if o.grey then r.grey = o.grey end
    if o.learn then r.learn, r.guess = o.learn, nil end
    if o.name and not r.named then r.name = o.name end
    if o.reagents then r.reagents = Reagents(o.reagents) end
    local taught, sold
    for _, s in ipairs(r.sources) do
        if s.kind == "trainer" and (o.trainer or o.cost) then s.cost, s.old, taught = o.cost or s.cost, nil, true end
        if s.kind == "vendor" and o.vendor and s.item == o.vendor.item then s.cost, s.old, sold = o.vendor.cost, nil, true end
    end
    if o.trainer and not taught then r.sources[#r.sources + 1] = { kind = "trainer", cost = o.cost, who = { o.trainer } } end
    if o.vendor and not sold then r.sources[#r.sources + 1] = { kind = "vendor", item = o.vendor.item, cost = o.vendor.cost, who = { o.vendor } } end
    if not r.learn then r.learn, r.guess = r.yellow or r.grey or 0, true end
    r.green = r.yellow and r.grey and floor((r.yellow + r.grey) / 2) or nil
end

local function Add(r)
    byID[r.id] = r
    local list = lists[r.line]
    list[#list + 1] = r
    if r.item then
        byItem[r.item] = byItem[r.item] or {}
        table.insert(byItem[r.item], r)
    end
end

local function Order(a, b)
    if a.learn ~= b.learn then return a.learn < b.learn end
    if (a.yellow or 0) ~= (b.yellow or 0) then return (a.yellow or 0) < (b.yellow or 0) end
    return a.id < b.id
end

local function Load(line)
    if lists[line] then return lists[line] end
    if not HAS[line] then return {} end
    lists[line] = {}
    local saved = Saved()
    for text in (DATA[line] or ""):gmatch("[^;]+") do
        local id, item, makes, learn, yellow, grey, ups, cool, reagents, sources = strsplit("~", text)
        local r = {
            id = tonumber(id), line = line, item = tonumber(item), makes = tonumber(makes) or 1, learn = tonumber(learn),
            yellow = tonumber(yellow), grey = tonumber(grey), ups = tonumber(ups), cooldown = tonumber(cool), reagents = Reagents(reagents), sources = Dropped(Sources(sources)),
            name = "Recipe " .. id,
        }
        Override(r, saved[r.id] or {})
        Add(Fill(r))
    end
    DATA[line] = nil        -- the text isn't needed again
    for id, o in pairs(saved) do
        if o.line == line and not byID[id] then
            local r = { id = id, line = line, makes = 1, reagents = {}, sources = {}, name = o.name or "Recipe " .. id, new = true }
            Override(r, o)
            Add(Fill(r))
        end
    end
    table.sort(lists[line], Order)
    return lists[line]
end
local function LoadAll() for _, line in ipairs(K.LINES) do Load(line) end end

function K.Get(id)
    if not byID[id] then LoadAll() end
    return byID[id] and Fill(byID[id])
end
function K.List(line)
    local list = Load(K.Base(line))
    for _, r in ipairs(list) do Fill(r) end
    return list
end
function K.ByItem(item)
    LoadAll()
    return byItem[item] or {}
end

-- Several creatures or quests can have the same recipe item; this is by the item, "vendor" and all.
local taughtBy
local function ByRecipeItem(item)
    if not taughtBy then
        LoadAll()
        taughtBy = {}
        for id, r in pairs(byID) do for _, s in ipairs(r.sources) do if s.item then taughtBy[s.item] = id end end end
    end
    return byID[taughtBy[item]]
end

local ranks = {}
function K.Ranks(line)
    line = K.Base(line)
    if not ranks[line] then
        ranks[line] = {}
        for text in ((DATA.RANKS or {})[line] or ""):gmatch("[^;]+") do
            local cap, skill, level, source = strsplit("~", text)
            local s = Sources(source)[1]
            table.insert(ranks[line], { cap = tonumber(cap), skill = tonumber(skill), level = tonumber(level), cost = s.cost or 0, who = s.who or {}, source = s })
        end
    end
    return ranks[line]
end

---------------------------------------------------------------------------
-- This character: professions, skill and recipes
---------------------------------------------------------------------------
local function EachProfession(fn)
    if not (GetProfessions and GetProfessionInfo) then return 0 end
    local ids = { GetProfessions() }
    local n = 0
    for i = 1, 8 do
        if Num(ids[i]) then
            local _, _, rank, cap, _, _, line, bonus = GetProfessionInfo(ids[i])
            line, rank = Num(line), Num(rank)
            if line and rank then n = n + 1; fn(K.Base(line), rank, Num(cap) or rank, Num(bonus) or 0) end
        end
    end
    return n
end

function K.Rank(line)
    line = K.Base(line)
    local rank, cap, bonus
    EachProfession(function(l, a, b, c) if l == line then rank, cap, bonus = a, b, c end end)
    return rank, cap, bonus
end

function K.Mine()
    local have, out = {}, {}
    EachProfession(function(line) have[line] = true end)
    for _, line in ipairs(K.LINES) do if have[line] then out[#out + 1] = line end end
    return out
end

local function KnownIn(line, make)
    if not M.char then return end
    if make then
        M.char.known = M.char.known or {}
        M.char.known[line] = M.char.known[line] or {}
    end
    return M.char.known and M.char.known[line]
end

function K.Seen(line) return KnownIn(K.Base(line)) ~= nil end

function K.OfRecipe(item) return ByRecipeItem(item) end

function K.Known(id)
    local r = K.Get(id)
    if not r then return nil end
    local known = KnownIn(r.line)
    if known and known[id] then return true end
    -- The game may count a recipe among your spells; that it doesn't proves nothing.
    if IsPlayerSpell and Plain(IsPlayerSpell(id)) == true then return true end
    if known then return false end
    if EachProfession(function() end) > 0 and not K.Rank(r.line) then return false end
    return nil
end

---------------------------------------------------------------------------
-- Colors and chances
---------------------------------------------------------------------------
K.COLORS = { red = { 0.9, 0.25, 0.25 }, orange = { 1, 0.5, 0.25 }, yellow = { 1, 1, 0 }, green = { 0.25, 0.75, 0.25 }, grey = { 0.5, 0.5, 0.5 }, ["?"] = { 0.9, 0.9, 0.9 } }

function K.Green(r) return r.green end

function K.Color(r, rank)
    if r.grey and rank >= r.grey then return "grey" end
    if not r.guess and r.learn and rank < r.learn then return "red" end
    if not (r.yellow and r.grey) then return "?" end
    return rank < r.yellow and "orange" or rank < r.green and "yellow" or "green"
end

function K.Chance(r, rank)
    if r.grey and rank >= r.grey then return 0 end
    if not (r.yellow and r.grey) then return nil end
    if rank < r.yellow or r.grey <= r.yellow then return 1 end
    return (r.grey - rank) / (r.grey - r.yellow)
end

---------------------------------------------------------------------------
-- Costs, worth and what's there
---------------------------------------------------------------------------
local sold
-- What a vendor asks for one, for things vendors always have.
function K.VendorPrice(item)
    if not sold then
        sold = {}
        for id, copper in (DATA.SOLD or ""):gmatch("(%d+):([%d%.]+)") do sold[tonumber(id)] = tonumber(copper) end
    end
    return sold[item]
end

function K.Unit(item)
    local vendor = M.db and M.db.sold and M.db.sold[item] or K.VendorPrice(item)
    local price, where = CF.Items.Price(item)
    if vendor and (not price or vendor <= price) then return vendor, "vendor" end
    return price, where
end

function K.Cost(r, n)
    local sum, unknown = 0, {}
    for _, g in ipairs(r.reagents) do
        local unit = K.Unit(g[1])
        if unit then sum = sum + unit * g[2] * (n or 1) else unknown[#unknown + 1] = g[1] end
    end
    return floor(sum + 0.5), unknown
end

function K.Value(r)
    if not r.item then return nil, nil end
    local price, vendor = CF.Items.Price(r.item), CF.Items.Vendor(r.item)
    return price and price * r.makes, vendor and vendor * r.makes
end

function K.Have(item)
    local bags = C_Item.GetItemCount and Num(C_Item.GetItemCount(item)) or 0
    local bank = C_Item.GetItemCount and max(0, (Num(C_Item.GetItemCount(item, true)) or 0) - bags) or 0
    local others, S = 0, CF.modules.stash
    if S and S.running and S.ForEachChar then
        local mine = S.Current()
        if mine and mine.bank and bank == 0 then bank = mine.bank[item] or 0 end
        S.ForEachChar(function(_, _, _, d)
            if d ~= mine then others = others + (d.bags and d.bags[item] or 0) + (d.bank and d.bank[item] or 0) end
        end)
        others = others + ((S.Warband() or {})[item] or 0)
    end
    return bags, bank, others
end

function K.Reachable(r)
    local faction = Plain((UnitFactionGroup("player")))
    local side, out = faction == "Alliance" and "A" or faction == "Horde" and "H" or nil, {}
    for _, s in ipairs(r.sources) do
        local ok = not (s.side and side) or s.side == side
        if ok and s.who and side and #s.who > 0 then
            ok = false
            for _, p in ipairs(s.who) do ok = ok or p.side == "B" or p.side == side end
        end
        if ok then out[#out + 1] = s end
    end
    return out
end

---------------------------------------------------------------------------
-- Favorites
---------------------------------------------------------------------------
function K.Favorites()
    if not M.db then return {} end
    M.db.favorites = M.db.favorites or {}
    return M.db.favorites
end
function K.IsFavorite(id) return K.Favorites()[id] == true end
function K.SetFavorite(id, on) K.Favorites()[id] = on and true or nil; Changed() end

---------------------------------------------------------------------------
-- Reading the profession window: which recipes are known, and whether the data is right
---------------------------------------------------------------------------
local U = C_TradeSkillUI or {}
local function Is(name) return U[name] and Plain((U[name]())) and true or false end
-- Somebody else's recipes (a link, the guild's, an NPC's) say nothing about this character's.
local function OwnWindow()
    return not (Is("IsTradeSkillLinked") or Is("IsTradeSkillGuild") or Is("IsNPCCrafting") or Is("IsRuneforging") or Is("IsDataSourceChanging"))
end

local function OpenLine()
    local info = U.GetBaseProfessionInfo and U.GetBaseProfessionInfo()
    local line = type(info) == "table" and Num(info.professionID)
    if not line or line == 0 then
        info = U.GetChildProfessionInfo and U.GetChildProfessionInfo()
        line = type(info) == "table" and (Num(info.parentProfessionID) or Num(info.professionID))
    end
    return line and HAS[K.Base(line)] and K.Base(line) or nil
end

local function Key(list, sorted)
    local parts = {}
    for _, g in ipairs(list) do parts[#parts + 1] = g[1] .. ":" .. g[2] end
    if sorted then table.sort(parts) end
    return table.concat(parts, "+")
end

-- One recipe as the client has it; kept only where it differs from the data.
local function Compare(id, line, info)
    local s = U.GetRecipeSchematic and U.GetRecipeSchematic(id, false)
    if type(s) ~= "table" then return end
    local list, whole = {}, type(s.reagentSlotSchematics) == "table"
    for _, slot in ipairs(s.reagentSlotSchematics or {}) do
        if Plain(slot.required) ~= false then
            local first = type(slot.reagents) == "table" and slot.reagents[1]
            local item, n = first and Num(first.itemID), Num(slot.quantityRequired)
            if item and n and n > 0 then list[#list + 1] = { item, n } else whole = false end
        end
    end
    local r, o = byID[id], {}
    local item, low, high, grey = Num(s.outputItemID), Num(s.quantityMin), Num(s.quantityMax), Num(info.maxTrivialLevel)
    local makes = low and high and low > 0 and (low + high) / 2 or nil
    if item == 0 then item = nil end
    if whole and #list > 0 and (not r or Key(r.reagents, true) ~= Key(list, true)) then o.reagents = Key(list) end
    if item and (not r or r.item ~= item) and not Plain(info.isEnchantingRecipe) then o.item = item end
    if makes and (not r or r.makes ~= makes) and (item or r and r.item) then o.makes = makes end
    if grey and grey > 0 and (not r or r.grey ~= grey) then o.grey = grey end
    if not r then o.name = Text(info.name) end
    if not next(o) then return end
    M.db.recipes = M.db.recipes or {}
    local kept = M.db.recipes[id] or {}
    for k, v in pairs(o) do kept[k] = v end
    kept.line = line
    M.db.recipes[id] = kept
    if r then
        Override(r, kept)
    elseif o.name then
        r = { id = id, line = line, makes = 1, reagents = {}, sources = {}, name = o.name, new = true }
        Override(r, kept)
        Add(Fill(r))
        table.sort(lists[line], Order)
    end
    return true
end

local function Build() return tostring((select(2, GetBuildInfo()))) end
local reading = 0

local function Read()
    U = C_TradeSkillUI or U
    if not (M.running and U.GetRecipeInfo) or not OwnWindow() then return end
    local line = OpenLine()
    local all = U.GetAllRecipeIDs or U.GetFilteredRecipeIDs
    if not U.GetAllRecipeIDs and U.GetRecipeItemNameFilter and Text(U.GetRecipeItemNameFilter()) then return end      -- a search is on
    local ids = line and all and all()
    if type(ids) ~= "table" or #ids == 0 then return end
    Load(line)
    local known, found, infos = {}, 0, {}
    for _, id in ipairs(ids) do
        id = Num(id)
        local info = id and U.GetRecipeInfo(id)
        if type(info) == "table" and not Plain(info.isGatheringRecipe) and not Plain(info.isDummyRecipe) then
            infos[#infos + 1] = { id, info }
            if Plain(info.learned) == true then known[id] = true; found = found + 1 end
        end
    end
    -- The list is empty while the window is still loading, and shortened by a search without GetAllRecipeIDs.
    if found == 0 then return end
    local mine, news = KnownIn(line, true), false
    if U.GetAllRecipeIDs then
        for id in pairs(mine) do if not known[id] then mine[id] = nil; news = true end end
    end
    for id in pairs(known) do if not mine[id] then mine[id] = true; news = true end end
    if news then Changed() end

    M.db.checked = M.db.checked or {}
    local todo = {}
    for _, e in ipairs(infos) do
        if M.db.checked[line] ~= Build() or not byID[e[1]] then todo[#todo + 1] = e end
    end
    if #todo == 0 then return end
    reading = reading + 1       -- a newer reading takes over
    local mineNow, at, differs = reading, 0, false
    local function Some()
        if reading ~= mineNow then return end
        for _ = 1, 25 do
            at = at + 1
            local e = todo[at]
            if not e then
                if U.GetAllRecipeIDs then M.db.checked[line] = Build() end
                if differs then Changed() end
                return
            end
            if CF.Try("crafts", function() differs = Compare(e[1], line, e[2]) or differs end) == false then return end
        end
        C_Timer.After(0.05, Some)
    end
    Some()
end

local soon = false
local function ReadSoon()
    if soon or not M.running then return end
    soon = true
    C_Timer.After(0.3, function() soon = false; CF.Try("crafts", Read) end)
end
CF.On("TRADE_SKILL_SHOW", ReadSoon)
CF.On("TRADE_SKILL_LIST_UPDATE", ReadSoon)
CF.On("TRADE_SKILL_DATA_SOURCE_CHANGED", ReadSoon)

CF.On("NEW_RECIPE_LEARNED", function(id)
    id = Num(id)
    local r = id and M.running and K.Get(id)
    -- Only added to a list that was read before: one recipe alone would look like all of them.
    local known = r and KnownIn(r.line)
    if known then known[id] = true end
    Changed()
end)

---------------------------------------------------------------------------
-- Reading a trainer: what it asks for a recipe, and from which skill
---------------------------------------------------------------------------
-- Whoever you're talking to, where you stand.
local function Here()
    local map, x, y = CF.Map.Where()
    local name = Text((UnitName("npc")))
    if not (map and x and name) then return end
    return { name = name, side = (Plain((UnitFactionGroup("npc"))) or "Both"):sub(1, 1):gsub("[^AH]", "B"), map = map, x = x, y = y }
end

local function Keep(r, change)
    M.db.recipes = M.db.recipes or {}
    local o = M.db.recipes[r.id] or { line = r.line }
    for k, v in pairs(change) do o[k] = v end
    M.db.recipes[r.id] = o
    Override(r, o)
end

-- fn(row) for each recipe the open trainer lists: { r = recipe, kind = "available"|"unavailable"|"used", cost, skill }.
function K.ReadTrainer()
    if not (GetNumTrainerServices and GetTrainerServiceInfo and IsTradeskillTrainer) or not Plain(IsTradeskillTrainer()) then return end
    local text = GetTrainerServiceSkillLine and Text(GetTrainerServiceSkillLine(1))
    local line
    for _, l in ipairs(K.LINES) do
        if text and (text == K.LineName(l) or text == NAMES[l]) then line = l end
    end
    if not line then return end
    local at = {}
    for _, r in ipairs(K.List(line)) do at[r.name] = at[r.name] == nil and r or false end
    local out, news, who = {}, false, Here()
    for i = 1, Num(GetNumTrainerServices()) or 0 do
        local name, kind = GetTrainerServiceInfo(i)
        local r = Text(name) and at[Text(name)]
        if r then
            local cost = GetTrainerServiceCost and Num((GetTrainerServiceCost(i)))
            local skill = GetTrainerServiceSkillReq and Num((select(2, GetTrainerServiceSkillReq(i))))
            kind = Plain(kind)
            out[#out + 1] = { r = r, kind = kind, cost = cost, skill = skill }
            local old, change = nil, {}
            for _, s in ipairs(r.sources) do if s.kind == "trainer" then old = s end end
            if kind ~= "used" and cost and cost > 0 and not (old and old.cost == cost) then change.cost = cost end
            if kind ~= "used" and skill and skill > 0 and (r.guess or skill ~= r.learn) then change.learn = skill end
            if who and not (old and old.who and #old.who > 0) then change.trainer = who end
            if next(change) then Keep(r, change); news = true end
        end
    end
    if news then table.sort(lists[line], Order); Changed() end
    return out, line
end
local function Trainer()
    if M.running then CF.Try("crafts", K.ReadTrainer) end
end
CF.On("TRAINER_SHOW", Trainer)
CF.On("TRAINER_UPDATE", Trainer)

---------------------------------------------------------------------------
-- Reading a vendor: recipes it sells, and what it asks for reagents
---------------------------------------------------------------------------
local TRADE_GOODS, REAGENT, RECIPE = 7, 5, 9      -- item classes
local function Merchant()
    if not (M.running and C_MerchantFrame and C_MerchantFrame.GetItemInfo and GetMerchantNumItems) then return end
    local who, news
    for i = 1, Num(GetMerchantNumItems()) or 0 do
        local info = C_MerchantFrame.GetItemInfo(i)
        local item = GetMerchantItemID and Num(GetMerchantItemID(i))
        local price = type(info) == "table" and Num(info.price)
        if item and price and price > 0 and not Plain(info.hasExtendedCost) then
            local class = Num((select(6, C_Item.GetItemInfoInstant(item))))
            local one = price / max(1, Num(info.stackCount) or 1)
            if (class == TRADE_GOODS or class == REAGENT) and Num(info.numAvailable) == -1 then
                M.db.sold = M.db.sold or {}
                if (M.db.sold[item] or K.VendorPrice(item)) ~= one then M.db.sold[item] = one; news = true end
            elseif class == RECIPE then
                local r = ByRecipeItem(item)
                local old
                for _, s in ipairs(r and r.sources or {}) do if s.kind == "vendor" and s.item == item and s.who and #s.who > 0 then old = s end end
                who = who or Here()
                if r and who and not old then
                    local vendor = CF.DeepCopy(who)
                    vendor.item, vendor.cost = item, price
                    Keep(r, { vendor = vendor })
                    news = true
                end
            end
        end
    end
    if news then Changed() end
end
CF.On("MERCHANT_SHOW", function() CF.Try("crafts", Merchant) end)

---------------------------------------------------------------------------
-- A profession given up takes its recipes along
---------------------------------------------------------------------------
local settled = 0
CF.On("PLAYER_ENTERING_WORLD", function() settled = GetTime() + 10 end)
CF.On("SKILL_LINES_CHANGED", function()
    Changed()
    if not (M.running and M.char and M.char.known) or settled == 0 or GetTime() < settled then return end
    if EachProfession(function() end) == 0 then return end
    for line in pairs(M.char.known) do if not K.Rank(line) then M.char.known[line] = nil end end
end)
CF.On("BAG_UPDATE_DELAYED", function() Changed(true) end)
