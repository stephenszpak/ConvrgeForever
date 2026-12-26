-- Upgrades & best in slot: the best enchant for each piece you wear, by the same weights.
--
--   X.Enchants(slot, link, spec, level)   best first: { { id = enchant, name, spell, item = who does it when it's an
--                          item, stats, more = true (it also does something we can't weigh), score, needs = a
--                          reputation }, ... }; {} when nothing fits
--   X.EnchantPlan(spec)    { { slot, link, have = enchant ID or nil, now = its score or nil, best = the first of
--                          X.Enchants, gain }, ... } for what you wear
--   X.EnchantSpell(e)      { recipe = K.Get, known = you can do it, who = { names of others that can } }
--
-- What each gives comes from the game's tables (EnchantData.lua). What isn't a stat (a chance to heal, less
-- threat, run speed) can't be weighed: it's listed, but never picked.

local _, CF = ...
local X, Plain = CF.Best, CF.Plain
local M = CF.modules.best
local floor = math.floor

local all, byID
local TYPES = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CHEST = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_FINGER = 11, INVTYPE_TRINKET = 12, INVTYPE_WEAPON = 13,
    INVTYPE_SHIELD = 14, INVTYPE_RANGED = 15, INVTYPE_CLOAK = 16, INVTYPE_2HWEAPON = 17, INVTYPE_ROBE = 20, INVTYPE_WEAPONMAINHAND = 21,
    INVTYPE_WEAPONOFFHAND = 22, INVTYPE_HOLDABLE = 23, INVTYPE_THROWN = 25, INVTYPE_RANGEDRIGHT = 26 }

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Bit(mask, n) return floor(mask / 2 ^ n) % 2 == 1 end

local function All()
    if all then return all end
    all, byID = {}, {}
    for line in CF.BEST_ENCHANTS:gmatch("[^\n]+") do
        local spell, id, fits, item, level, needs, stats, name, classes = strsplit(";", line)
        local class, slots, subs = strsplit(":", fits)
        local e = { spell = tonumber(spell), id = tonumber(id), class = tonumber(class), slots = tonumber(slots), subs = tonumber(subs),
            item = tonumber(item), level = tonumber(level) or 0, needs = needs ~= "" and needs or nil, more = stats:sub(-1) == "!" or nil,
            name = name:gsub("^Enchant [^-]+%- ", ""), stats = {} }
        for stat, v in stats:gmatch("([%w]+):([%d.]+)") do e.stats[stat] = tonumber(v) end
        if classes and classes ~= "" then
            e.classes = {}
            for c in classes:gmatch("%S+") do e.classes[c] = true end
        end
        all[#all + 1] = e
        byID[e.id] = byID[e.id] or e
    end
    CF.BEST_ENCHANTS = nil
    return all
end

local function Fits(e, class, sub, loc)
    if class ~= e.class then return false end
    if e.slots ~= 0 and not (TYPES[loc] and Bit(e.slots, TYPES[loc])) then return false end
    return e.subs == 0 or Bit(e.subs, sub)
end

function X.Enchants(slot, link, spec, level)
    spec = spec or X.Spec()
    if not (link and spec) then return {} end
    local id, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(link)
    if not Num(id) then return {} end
    level = level or Num(UnitLevel("player")) or 60
    local mine, out = spec:match("^%u+"), {}
    for _, e in ipairs(All()) do
        if e.level <= level and (not e.classes or e.classes[mine]) and Fits(e, class, sub, loc) then
            out[#out + 1] = { id = e.id, name = e.name, spell = e.spell, item = e.item, stats = e.stats, more = e.more, needs = e.needs, score = X.Score(e.stats, spec, level) or 0 }
        end
    end
    table.sort(out, function(a, b) if a.score ~= b.score then return a.score > b.score end return a.spell > b.spell end)
    return out
end

function X.EnchantPlan(spec)
    spec = spec or X.Spec()
    local out, worn = {}, X.MyGear()
    for _, slot in ipairs(X.GEAR) do
        local link = worn[slot]
        local list = link and X.Enchants(slot, link, spec) or {}
        local best = list[1]
        if best and best.score > 0 then
            local _, have = X.LinkID(link)
            local now, name
            if have then
                for _, e in ipairs(list) do if e.id == have and not name then now, name = e.score, e.name end end
                if not now and byID[have] then now = X.Score(byID[have].stats, spec) end
            else now = 0 end
            out[#out + 1] = { slot = slot, link = link, have = have, now = now, best = best, gain = now and best.score - now or nil,
                name = have and (name or byID[have] and byID[have].name or X.EnchantText(link) or "An enchant we don't know") or nil,
                blind = have and byID[have] and byID[have].more or nil }
        end
    end
    return out
end

function X.EnchantSpell(e)
    local K = CF.Crafts
    if not (K and K.Get) then return nil end
    local r = not e.item and K.Get(e.spell) or e.item and K.ByItem and (K.ByItem(e.item) or {})[1]
    if not r then return nil end
    local out, C = { recipe = r, known = K.Known and K.Known(r.id), who = {} }, K.Crafters
    for _, list in ipairs({ C and C.Mine and C.Mine() or {}, C and C.Guild and C.Guild() or {} }) do
        for _, p in ipairs(list) do
            local line = p.lines and p.lines[r.line]
            if line and type(line.set) == "table" and line.set[r.id] and not p.you then out.who[#out.who + 1] = p.name end
        end
    end
    return out
end
