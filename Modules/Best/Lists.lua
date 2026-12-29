-- Upgrades & Best In Slot: the best there is for each slot, by our weights, and the player's own list.
--
--   X.Rank(slot, spec, o)     best first: { { item, score, sources = the ones you could use, hand }, ... }, 40 at most.
--                             o = { level, phase, pvp, noRaid, solo, crafts, unknown, side, most }; what's left out is the
--                             player's setting. phase: -1 the raids that are open (X.IsOpen), 0 before raids, n up to
--                             the raid whose order is n, 99 everything.
--   X.IsOpen(place)           is that raid open: those on the list below, and any this account has been in
--                             Don't change what you get: it's kept.
--   X.Place(itemID, spec)     its place in that ranking, or nil. In combat only what was worked out before.
--   X.Picks(spec, fn)         { [slot] = entry of X.Rank } to wear together: two different rings, one two-handed weapon
--                             or two others, whole sets where that's worth more. Works it out a little at a time and
--                             calls fn(picks) when it's there; returns them when they already are
--   X.Mine.Get(slot, spec)    { target = itemID, alts = { itemID, ... } } or nil; .Target(slot, id, spec),
--                             .Alt(slot, id, spec), .Remove(slot, id, spec), .Any(spec), .Has(id, spec), .OnChange(fn)
--   X.Mine.Export(spec), X.Mine.Import(text)   the last returns how many, or nil and why
--   X.Hidden(id), X.Hide(id, on)
--   X.Wanted(itemID)          "On your list (Neck)", "Our pick (Neck)" or nil; only while the feature for it is on
--   X.Have(itemID)            worn, in the bags or the bank
--   X.Spread(key, fn, done)   runs fn a few milliseconds per frame, never in combat; in it X.Breathe() is where it may
--                             stop. A new one with the same key ends the old one
--
-- Saved: char.myList[spec][slot] = { target, alts }, char.hiddenItems[itemID] = true

local _, CF = ...
local X, Plain = CF.Best, CF.Plain
local M = CF.modules.best
local max, min = math.max, math.min

X.BIS = {}              -- the two features, filled in by Window.lua: .list and .mine
local MOST = 40

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function MyLevel() return Num(UnitLevel("player")) or 60 end
local function MySide()
    local f = Plain((UnitFactionGroup("player")))
    return f == "Alliance" and "A" or f == "Horde" and "H" or nil
end

---------------------------------------------------------------------------
-- A little at a time
---------------------------------------------------------------------------
local BUDGET = 3        -- milliseconds a frame
local jobs, started, inJob = {}, 0, false
local function Clock() return debugprofilestop and debugprofilestop() or GetTime() * 1000 end

function X.Breathe()
    if inJob and Clock() - started > BUDGET then coroutine.yield() end
end
function X.Spread(key, fn, done)
    local co, mine = coroutine.create(fn), {}
    jobs[key] = mine
    local function Step()
        if jobs[key] ~= mine then return end
        if InCombatLockdown() then C_Timer.After(2, Step) return end
        started, inJob = Clock(), true
        local ok, a = coroutine.resume(co)
        inJob = false
        if not ok then
            jobs[key] = nil
            CF.Try("best in slot", error, a, 0)
        elseif coroutine.status(co) == "dead" then
            jobs[key] = nil
            if done then CF.Try("best in slot", done, a) end
        else C_Timer.After(0, Step) end
    end
    C_Timer.After(0, Step)
end
function X.StopSpread(key) jobs[key] = nil end

---------------------------------------------------------------------------
-- What may be on the list
---------------------------------------------------------------------------
-- The settings of the feature, or their defaults while it was never on.
local FILTERS = { ahead = 0, phase = -1, pvp = true, solo = false, crafts = false, unknown = false }
X.FILTERS = FILTERS
local function Setting(key)
    local f = X.BIS.list
    local v = f and f.db and f.db[key]
    if v == nil then v = FILTERS[key] end
    return v
end
X.ListSetting = Setting

local function Options(o)
    o = o or {}
    local function Pick(key) local v = o[key]; if v == nil then v = Setting(key) end return v end
    return {
        level = o.level or min(60, max(MyLevel(), 1) + (Setting("ahead") or 0)), phase = o.noRaid and 0 or Pick("phase"),
        pvp = Pick("pvp"), solo = Pick("solo"), crafts = Pick("crafts"), unknown = Pick("unknown"), side = o.side or MySide(), most = o.most or MOST,
    }
end
local function OptionKey(o)
    return table.concat({ o.level, o.phase, tostring(o.pvp), tostring(o.solo), tostring(o.crafts), tostring(o.unknown), o.side or "", o.most }, "|")
end

local function HasLine(line)
    local K = CF.Crafts
    return K and K.Rank and K.Rank(line) and true or false
end
local lineOf
-- "Engineering (300)": the item wants a profession
local function Profession(needs)
    if not needs or needs == "" then return nil end
    local K = CF.Crafts
    if not (K and K.LINES) then return nil end
    if not lineOf then
        lineOf = { Fishing = 356, Herbalism = 182, Skinning = 393, Mining = 186 }
        for _, l in ipairs(K.LINES) do lineOf[K.LineName(l)] = l end
        lineOf.Engineering, lineOf.Tailoring, lineOf.Leatherworking, lineOf.Blacksmithing = 202, 197, 165, 164
        lineOf.Alchemy, lineOf.Enchanting = 171, 333
    end
    return lineOf[needs:match("^(.-) %(%d+%)$") or ""]
end

-- What Blizzard opened on 9 Dec 2026: Onyxia's Lair, Hyjal Summit, The Barrow Deeps. Add new ones here as they open.
local NOW, OPEN = -1, { [249] = true, [2981] = true, [3052] = true }
function X.IsOpen(place) return OPEN[place.map] or M.db and M.db.openRaids and M.db.openRaids[place.map] or false end
local function May(place, o)
    if o.phase == NOW then return X.IsOpen(place) end
    return (place.order or 0) <= o.phase
end
CF.On("PLAYER_ENTERING_WORLD", function()
    local inside, kind = IsInInstance()
    local map = Plain(inside) and Plain(kind) == "raid" and Num((select(8, GetInstanceInfo())))
    if not (map and M.running) or OPEN[map] or M.db.openRaids and M.db.openRaids[map] then return end
    for _, p in ipairs(X.Places()) do
        if p.raid and p.map == map then
            M.db.openRaids = M.db.openRaids or {}
            M.db.openRaids[map] = true
            return X.ForgetLists()
        end
    end
end)

-- Reputations that are only won in a raid, by its map
local RAID_REP = { ["Brood of Nozdormu"] = 531, ["Zandalar Tribe"] = 309, ["Hydraxian Waterlords"] = 409 }
local repPlace
local function RepPlace(name)
    if not repPlace then
        repPlace = {}
        for rep, map in pairs(RAID_REP) do
            for _, p in ipairs(X.Places()) do if p.map == map then repPlace[rep] = p end end
        end
    end
    return repPlace[name]
end

local function Usable(s, it, o)
    if s.side and o.side and s.side ~= o.side then return false end
    local raid = s.place and s.place.raid
    if raid and not May(s.place, o) then return false end
    if s.lord and o.phase < 1 then return false end
    local won = s.kind == "rep" and RepPlace(s.name)
    if won and not May(won, o) then return false end
    -- A new boss nobody can place: with gear this good, most likely a raid's
    if s.kind == "boss" and not s.place and not s.map and (o.solo or o.phase < 99 and (it.level or 0) > 63) then return false end
    if o.solo and (s.place or s.lord or s.group) then return false end
    if not o.pvp and (s.kind == "pvp" or s.bg) then return false end
    if s.kind == "craft" and it.soulbound and not o.crafts and not HasLine(s.line) then return false end
    if s.kind == "quest" then
        if s.need and s.need > o.level then return false end
        if s.id and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and Plain(C_QuestLog.IsQuestFlaggedCompleted(s.id)) then return false end
    end
    return true
end

function X.Have(itemID)
    for _, link in pairs(X.MyGear and X.MyGear() or {}) do if X.ItemID(link) == itemID then return true end end
    return (Num(C_Item.GetItemCount(itemID, true)) or 0) > 0
end

function X.Hidden(id) return M.char and M.char.hiddenItems and M.char.hiddenItems[id] == true or false end

---------------------------------------------------------------------------
-- Ranking
---------------------------------------------------------------------------
local scored, ranked, picks = {}, {}, {}
local listeners = {}
local function Tell() for _, fn in ipairs(listeners) do CF.Try("best in slot", fn) end end

-- What the weights of a spec at a level come to, to know when scores are old.
local function Signature(spec, level)
    local sum = 0
    for k, v in pairs(X.Weights(spec, level) or {}) do
        if type(v) == "number" then
            local n = 0
            for i = 1, #k do n = (n * 31 + k:byte(i)) % 65521 end
            sum = sum + n * v
        end
    end
    return sum
end

-- An item of the off hand is judged by what that hand does.
local function Score(it, slot, spec, level)
    if slot ~= 17 or it.hand ~= "one" and it.hand ~= "off" then return X.Score(it.id, spec, level) end
    local s = X.Stats(it.id)
    if not s then return nil end
    local t = {}
    for k, v in pairs(s) do if type(v) == "number" and k ~= "speed" and k ~= "dps" then t[k] = v end end
    t.odps = s.dps
    return X.Score(t, spec, level)
end

local function Scores(slot, spec, level)
    local key = slot .. "|" .. spec .. "|" .. level
    local sig = Signature(spec, level)
    local list = scored[key]
    if list and list.sig == sig then return list end
    list = { sig = sig }
    local dual = X.DualWields and X.DualWields(spec, level)
    X.EachItem(slot, function(it)
        X.Breathe()
        if slot == 17 and it.hand == "one" and not dual then return end
        if slot == 16 and it.hand == "off" then return end
        if (it.need or 0) > level or it.need == 0 and (it.about or 0) > level then return end
        if X.Usable(it.id, spec, level) ~= true then return end
        local n = Score(it, slot, spec, level)
        if n and n > 0 then list[#list + 1] = { it, n } end
    end)
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1].id < b[1].id end)
    scored[key] = list
    return list
end

local function Base(slot) return slot == 12 and 11 or slot == 14 and 13 or slot end

function X.Rank(slot, spec, o)
    slot, spec = Base(slot), spec or X.Spec()
    if not (slot and spec) then return {} end
    o = Options(o)
    local key = slot .. "|" .. spec .. "|" .. OptionKey(o)
    local list = ranked[key]
    if list then return list end
    list = {}
    for _, e in ipairs(Scores(slot, spec, o.level)) do
        X.Breathe()
        local it = e[1]
        local line = Profession(it.needs)
        if not X.Hidden(it.id) and (not line or o.crafts or HasLine(line)) then
            local all, use = X.Sources(it.id), {}
            for _, s in ipairs(all) do if Usable(s, it, o) then use[#use + 1] = s end end
            if #use > 0 or #all == 0 and o.unknown or X.Have(it.id) then
                list[#list + 1] = { item = it, score = e[2], sources = use, hand = it.hand }
                if #list >= o.most then break end
            end
        end
    end
    ranked[key] = list
    return list
end

function X.Place(itemID, spec)
    itemID = X.ItemID(itemID)
    local it = itemID and X.Item(itemID)
    spec = spec or X.Spec()
    if not (it and spec) then return nil end
    local slot = it.slot
    if InCombatLockdown() and not ranked[slot .. "|" .. spec .. "|" .. OptionKey(Options())] then return nil end
    for i, e in ipairs(X.Rank(slot, spec)) do if e.item.id == itemID then return i end end
    return nil
end

---------------------------------------------------------------------------
-- What to wear together
---------------------------------------------------------------------------
local PLAIN = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 18 }

local function Worth(chosen, spec, level)
    local links = {}
    for slot, e in pairs(chosen) do links[slot] = "item:" .. e.item.id end
    local sum = X.GearStats(links)
    return sum and X.Worth(sum, spec, level)
end

local function Weapons(spec, chosen)
    local two, one, off
    for _, e in ipairs(X.Rank(16, spec)) do
        if e.hand == "two" then two = two or e else one = one or e end
    end
    for _, e in ipairs(X.Rank(17, spec)) do
        if not (one and e.item.id == one.item.id) then off = off or e end
    end
    if two and two.score > (one and one.score or 0) + (off and off.score or 0) then chosen[16] = two
    else chosen[16], chosen[17] = one, off end
end

-- Whole sets: for every set with a bonus, its pieces that cost the least, kept when all of it is worth more.
local function Sets(spec, level, chosen)
    local bySet, order = {}, {}
    for _, slot in ipairs(PLAIN) do
        for _, e in ipairs(X.Rank(slot, spec)) do
            local id = e.item.set
            if id and chosen[slot] then
                if not bySet[id] then bySet[id] = {}; order[#order + 1] = id end
                bySet[id][slot] = bySet[id][slot] or { e = e, slot = slot, loss = chosen[slot].score - e.score }
            end
        end
    end
    table.sort(order)
    local best = Worth(chosen, spec, level)
    if not best then return chosen end
    for _ = 1, 2 do         -- a second set may go with the first
        local found
        for _, id in ipairs(order) do
            local set, pieces = X.Set(id), {}
            for _, p in pairs(bySet[id]) do pieces[#pieces + 1] = p end
            table.sort(pieces, function(a, b) if a.loss ~= b.loss then return a.loss < b.loss end return a.slot < b.slot end)
            for _, b in ipairs(set and set.bonus or {}) do
                X.Breathe()
                if b.n <= #pieces then
                    local try = {}
                    for slot, e in pairs(chosen) do try[slot] = e end
                    for i = 1, b.n do try[pieces[i].slot] = pieces[i].e end
                    local worth = Worth(try, spec, level)
                    if worth and worth > best * 1.0001 then best, found = worth, try end
                end
            end
        end
        if not found then break end
        chosen = found
    end
    return chosen
end

local function WorkOut(spec)
    local chosen, level = {}, Options().level
    for _, slot in ipairs(PLAIN) do chosen[slot] = X.Rank(slot, spec)[1] end
    for _, slot in ipairs({ 11, 13 }) do
        local list = X.Rank(slot, spec)
        chosen[slot], chosen[slot + 1] = list[1], list[2]
    end
    Weapons(spec, chosen)
    return Sets(spec, level, chosen)
end

local waiting = {}
local function PickKey(spec) return spec .. "|" .. OptionKey(Options()) .. "|" .. Signature(spec, Options().level) end
function X.Picks(spec, fn)
    spec = spec or X.Spec()
    if not spec then return nil end
    local key = PickKey(spec)
    local p = picks[key]
    if p then
        if fn then fn(p) end
        return p
    end
    local asked = waiting[key] ~= nil
    waiting[key] = waiting[key] or {}
    if fn then table.insert(waiting[key], fn) end
    if asked then return nil end
    X.Spread("picks", function() return WorkOut(spec) end, function(chosen)
        chosen.level = nil
        picks[key] = chosen
        chosen.of = {}
        for slot, e in pairs(chosen) do if type(slot) == "number" then chosen.of[e.item.id] = slot end end
        local fns = waiting[key] or {}
        waiting = {}
        for _, f in ipairs(fns) do CF.Try("best in slot", f, chosen) end
    end)
    return nil
end

local function Forget()
    wipe(ranked); wipe(picks)
    wipe(waiting)
    X.StopSpread("picks")
end
-- why: "scores" when the weights may have changed too
function X.ForgetLists(quiet)
    Forget()
    if not quiet then Tell() end
end
function X.OnLists(fn) listeners[#listeners + 1] = fn end
-- Lists are worked out ahead while somebody needs them, so a tooltip in a fight has them.
function X.WarmLists(f, seconds)
    f:After(seconds or 2, function() if X.Spec() then X.Picks() end end)
end
function X.SourcesChanged() X.ForgetLists() end

X.OnChange(function() X.ForgetLists() end)
CF.On("QUEST_TURNED_IN", function() if M.running then X.ForgetLists() end end)
CF.On("SKILL_LINES_CHANGED", function() if M.running and next(ranked) then X.ForgetLists() end end)

function X.Hide(id, on)
    M.char.hiddenItems = M.char.hiddenItems or {}
    M.char.hiddenItems[id] = on and true or nil
    X.ForgetLists()
end

---------------------------------------------------------------------------
-- The player's own list
---------------------------------------------------------------------------
local Mine = {}
X.Mine = Mine
local mineListeners, index = {}, nil

local function List(spec, make)
    if not M.char then return nil end
    spec = spec or X.Spec()
    if not spec then return nil end
    if make then
        M.char.myList = M.char.myList or {}
        M.char.myList[spec] = M.char.myList[spec] or {}
    end
    return M.char.myList and M.char.myList[spec]
end
local function Changed()
    index = nil
    for _, fn in ipairs(mineListeners) do CF.Try("your wishlist", fn) end
end
function Mine.OnChange(fn) mineListeners[#mineListeners + 1] = fn end
function Mine.Get(slot, spec)
    local l = List(spec)
    return l and l[slot]
end
function Mine.Any(spec)
    local l = List(spec)
    return l and next(l) ~= nil or false
end
function Mine.Remove(slot, id, spec)
    local l = List(spec)
    local e = l and l[slot]
    if not e then return end
    if e.target == id then e.target = nil end
    for i = #(e.alts or {}), 1, -1 do if e.alts[i] == id then table.remove(e.alts, i) end end
    if not e.target and #(e.alts or {}) == 0 then l[slot] = nil end
    Changed()
end
function Mine.Target(slot, id, spec)
    Mine.Remove(slot, id, spec)
    local l = List(spec, true)
    if not l then return end
    l[slot] = l[slot] or { alts = {} }
    local old = l[slot].target
    l[slot].target = id
    if old then table.insert(l[slot].alts, 1, old) end
    Changed()
end
function Mine.Alt(slot, id, spec)
    Mine.Remove(slot, id, spec)
    local l = List(spec, true)
    if not l then return end
    l[slot] = l[slot] or { alts = {} }
    table.insert(l[slot].alts, id)
    Changed()
end

-- [itemID] = { slot, target = true or nil } for the spec played now
local function Index(spec)
    spec = spec or X.Spec()
    if index and index.spec == spec then return index end
    index = { spec = spec }
    for slot, e in pairs(List(spec) or {}) do
        for _, id in ipairs(e.alts or {}) do index[id] = index[id] or { slot = slot } end
        if e.target then index[e.target] = { slot = slot, target = true } end
    end
    return index
end
function Mine.Has(id, spec) return Index(spec)[id] end

local GEAR = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }
function Mine.Export(spec)
    spec = spec or X.Spec()
    local out = {}
    for slot, e in pairs(List(spec) or {}) do
        local alts = {}
        for i, id in ipairs(e.alts or {}) do alts[i] = id end
        out["s" .. slot] = { target = e.target or 0, alts = alts }
    end
    return CF.Profiles.Pack("CFBIS1", { spec = spec, list = out })
end

local function ItemOK(id, slot)
    if type(id) ~= "number" or id < 1 or id > 10000000 or id % 1 ~= 0 then return false end
    local it = X.Describe(id)
    if not it then return false end
    local at = Base(slot)
    return it.slot == at or slot == 17 and it.slot == 16 and it.hand == "one"
end
function Mine.Import(text)
    local t, why = CF.Profiles.Unpack("CFBIS1", text)
    if not t then return nil, why == "kind" and "That isn't a gear list." or "The text is incomplete." end
    local info = type(t.spec) == "string" and X.SpecInfo(t.spec)
    if not info or type(t.list) ~= "table" then return nil, "That list is for an unknown spec." end
    if info.class ~= select(2, UnitClass("player")) then return nil, "That list is for another class." end
    local new, n = {}, 0
    for _, slot in ipairs(GEAR) do
        local e = t.list["s" .. slot]
        if type(e) == "table" then
            local mine = { alts = {} }
            if ItemOK(e.target, slot) then mine.target = e.target; n = n + 1 end
            for i, id in ipairs(type(e.alts) == "table" and e.alts or {}) do
                if i <= 10 and ItemOK(id, slot) then mine.alts[#mine.alts + 1] = id; n = n + 1 end
            end
            if mine.target or #mine.alts > 0 then new[slot] = mine end
        end
    end
    if n == 0 then return nil, "That list is empty." end
    M.char.myList = M.char.myList or {}
    M.char.myList[t.spec] = new
    Changed()
    return n, t.spec
end

-- The wishlist from before this section was there: names in English, IDs nobody checked.
local OLD = { weapon = 16, head = 1, neck = 2, shoulder = 3, back = 15, chest = 5, wrist = 9, hands = 10, waist = 6, legs = 7, feet = 8,
    ring1 = 11, ring2 = 12, trinket1 = 13, trinket2 = 14 }
function Mine.Old()
    local old = type(ConvrgeForeverCharDB) == "table" and ConvrgeForeverCharDB.sixty
    return type(old) == "table" and type(old.wishlist) == "table" and next(old.wishlist) and old.wishlist or nil
end
function Mine.ImportOld()
    local old, n, lost = Mine.Old(), 0, {}
    if not old then return 0, lost end
    for key, slot in pairs(OLD) do
        local e = type(old[key]) == "table" and old[key] or {}
        for _, which in ipairs({ "fallback", "target" }) do
            local x = e[which]
            if type(x) == "table" and type(x.name) == "string" then
                local id
                X.EachItem(slot, function(it) if it.name == x.name then id = id or it.id end end)
                if id then
                    if which == "target" then Mine.Target(slot, id) else Mine.Alt(slot, id) end
                    n = n + 1
                else lost[#lost + 1] = x.name end
            end
        end
    end
    table.sort(lost)
    return n, lost
end

---------------------------------------------------------------------------
-- Is it something you want
---------------------------------------------------------------------------
function X.Wanted(itemID)
    itemID = X.ItemID(itemID)
    if not itemID or not M.running then return nil end
    local B = X.BIS
    if B.mine and B.mine.active then
        local e = Index()[itemID]
        if e then return ("%s (%s)"):format(e.target and "On your wishlist" or "An alternative on your wishlist", X.SlotName(e.slot)) end
    end
    if B.list and B.list.active and X.Spec() then
        local p = X.Picks()     -- nil while it's being worked out
        local slot = p and p.of[itemID]
        if slot and not X.Have(itemID) then return ("Our pick (%s)"):format(X.SlotName(slot)) end
    end
    return nil
end

---------------------------------------------------------------------------
-- What's still wanted, by place
---------------------------------------------------------------------------
-- { { name, place, gain (percent), rows = { { id, slot, source, gain, runs } } }, ... }, the most to gain first.
-- From the player's list where there's one for a slot, else from our picks. fn gets it when it's worked out.
function X.Route(fn)
    local spec = X.Spec()
    if not spec then return fn({}) end
    X.Picks(spec, function(p)
        X.Spread("route", function()
            local groups, out, seen = {}, {}, {}
            local o = Options()
            local function Add(id, slot)
                if seen[id] or X.Have(id) then return end
                seen[id] = true
                X.Breathe()
                local c, it = X.Compare(id, spec), X.Describe(id)
                local gain = c and c.percent or 0
                if it and (it.need or 0) > o.level then return end
                local source
                for _, s in ipairs(X.Sources(id)) do if not source and Usable(s, it or {}, o) then source = s end end
                source = source or X.Sources(id)[1]
                local name = source and (source.place and source.place.name or source.kind == "craft" and source.where or source.kind == "world" and "World "
                    .. "Drops & Auction House"
                    or source.kind == "pvp" and "PvP" or source.kind == "rep" and source.name or source.where or source.name) or "Unknown "
                        .. "source"
                local g = groups[name]
                if not g then
                    g = { name = name, place = source and source.place, gain = 0, rows = {} }
                    groups[name] = g
                    out[#out + 1] = g
                end
                g.gain = g.gain + max(0, gain)
                g.rows[#g.rows + 1] = { id = id, slot = slot, source = source, gain = gain, runs = source and source.place and source.chance and source.chance > 0 and 100 / source.chance or nil }
            end
            for _, slot in ipairs(GEAR) do
                local mine = X.BIS.mine and X.BIS.mine.active and Mine.Get(slot, spec)
                if mine then
                    if mine.target then Add(mine.target, slot) end
                    if not (mine.target and X.Have(mine.target)) then for _, id in ipairs(mine.alts or {}) do Add(id, slot) end end
                elseif p[slot] then Add(p[slot].item.id, slot) end
            end
            for _, g in ipairs(out) do
                table.sort(g.rows, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.id < b.id end)
            end
            table.sort(out, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.name < b.name end)
            return out
        end, fn)
    end)
end
