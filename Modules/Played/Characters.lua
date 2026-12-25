-- Time Played: the Characters page, one row per character with what is known about it.
--
-- Most of it other modules already save: level and /played here, money in Gold, last seen in Stash,
-- the inbox in Loot & Bags. The feature "characters" adds what nobody keeps, for the character
-- you're on:
--   ConvrgeForeverDB.played.sheets[charKey] = { name, realm, class, faction, guid, level, seen,
--       rested, resting      share of a level (0-1.5), nil at the top level; in an inn or city
--       skills = { { name, rank, max, main } }, free, slots (bags), gear (average item level),
--       wear (% of the most worn piece), mail (unread mail),
--       raids = { { name, ends, id, done, bosses } } }
--   ConvrgeForeverDB.played.sheetsHidden[charKey] = time() it was taken off this page; it comes
--       back once it's played again
-- charKey is Time Played's. Rested experience grows while logged out, but how fast isn't known for
-- this client, so the page shows what it was when the character was last seen.

local _, CF = ...
local W, Plain = CF.W, CF.Plain
local C, GREY, GREEN, YELLOW, RED = W.C, W.GREY, W.GREEN, W.YELLOW, W.RED
local M = CF.modules.played

local feature

local function Num(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    a, b = Plain(a), Plain(b)
    return type(a) == "number" and a or nil, type(b) == "number" and b or nil
end

local function Sheets() M.db.sheets = M.db.sheets or {}; return M.db.sheets end
local function Hidden() M.db.sheetsHidden = M.db.sheetsHidden or {}; return M.db.sheetsHidden end

---------------------------------------------------------------------------
-- Reading the character you're on
---------------------------------------------------------------------------
local function Skills()
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local ids, list = { GetProfessions() }, {}
    for i = 1, 6 do         -- two main ones, then the rest; gaps are nil
        if Plain(ids[i]) then
            local name, _, rank, max = GetProfessionInfo(ids[i])
            name, rank, max = Plain(name), Plain(rank), Plain(max)
            if name and rank then list[#list + 1] = { name = name, rank = rank, max = max or 0, main = i <= 2 or nil } end
        end
    end
    return list
end

local function Bags()
    local free, slots = 0, 0
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        local n = Num(C_Container.GetContainerNumSlots, bag) or 0
        if n > 0 then
            local left, family = Num(C_Container.GetContainerNumFreeSlots, bag)
            if not left then return nil end
            if (family or 0) == 0 then free, slots = free + left, slots + n end     -- quivers and the like don't count
        end
    end
    if slots > 0 then return free, slots end
end

local function Wear()
    local low
    for slot = 1, 19 do
        local now, full = Num(GetInventoryItemDurability, slot)
        if now and full and full > 0 then low = math.min(low or 100, now / full * 100) end
    end
    return low and math.floor(low)
end

local function Raids()
    if not (GetNumSavedInstances and GetSavedInstanceInfo) then return nil end
    local list = {}
    for i = 1, Num(GetNumSavedInstances) or 0 do
        local name, id, reset, _, locked, _, _, raid, _, _, bosses, done = GetSavedInstanceInfo(i)
        name, reset, done, bosses = Plain(name), Plain(reset), Plain(done), Plain(bosses)
        if name and type(reset) == "number" and reset > 0 and Plain(locked) and Plain(raid) ~= false then
            list[#list + 1] = { name = name, ends = time() + reset, id = Plain(id),
                done = done, bosses = type(bosses) == "number" and bosses > 0 and bosses or nil }
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

-- What can't be read keeps its last value. leaving: at logout, when bags and the like may be gone already.
local function Record(leaving)
    local key = M.PlayerKey()
    if not key then return end
    local sheets, guid = Sheets(), Plain(UnitGUID("player"))
    local s = sheets[key]
    if not s then
        for k, old in pairs(sheets) do      -- the same character under an older key
            if guid and old.guid == guid then s = old; sheets[k] = nil break end
        end
        s = s or {}
        sheets[key] = s
    end
    s.guid = guid or s.guid
    s.name, s.realm = CF.PlayerName() or s.name, CF.Ruleset() or s.realm
    s.class = Plain((select(2, UnitClass("player")))) or s.class
    s.faction = Plain(UnitFactionGroup("player")) or s.faction
    s.level = Num(UnitLevel, "player") or s.level
    s.seen = time()
    local now, need, rested = CF.Progress.XP()
    if now then s.rested = rested / need
    elseif s.level and s.level >= (Num(GetMaxPlayerLevel) or 60) then s.rested = nil end
    if IsResting then s.resting = Plain(IsResting()) and true or nil end
    Hidden()[key] = nil
    if leaving then return end
    s.skills = Skills() or s.skills
    local free, slots = Bags()
    if free then s.free, s.slots = free, slots end
    local _, worn = Num(GetAverageItemLevel)
    if worn and worn > 0 then s.gear = math.floor(worn) end
    s.wear = Wear() or s.wear
    if HasNewMail then s.mail = Plain(HasNewMail()) and true or nil end
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(2, function() f.soon = nil; Record() end)
end

feature = CF:NewFeature("played", {
    key = "characters", label = "Keep each character's details", page = "characters",
    tip = "Saves professions, rested experience, bag space, item level, durability, unread mail and raid lockouts "
        .. "of the character you're on, for this page.",
    events = {
        PLAYER_LEVEL_UP = Soon, SKILL_LINES_CHANGED = Soon, BAG_UPDATE_DELAYED = Soon, UPDATE_INVENTORY_DURABILITY = Soon,
        PLAYER_EQUIPMENT_CHANGED = Soon, UPDATE_EXHAUSTION = Soon, PLAYER_UPDATE_RESTING = Soon, UPDATE_PENDING_MAIL = Soon,
        UPDATE_INSTANCE_INFO = function()
            local key = M.PlayerKey()
            local s = key and Sheets()[key]
            if s then s.raids = Raids() or s.raids end
        end,
        PLAYER_LOGOUT = function() Record(true) end,
    },
    Enable = function(f)
        f.soon = nil
        f:After(3, function()
            Record()
            if RequestRaidInfo then RequestRaidInfo() end       -- answered by UPDATE_INSTANCE_INFO
        end)
    end,
})

---------------------------------------------------------------------------
-- Everything known, from every module's saved data
---------------------------------------------------------------------------
local function Saved(module, field)
    local t = CF.db and CF.db[module]
    t = type(t) == "table" and t[field]
    return type(t) == "table" and t or {}
end

-- { key, name, realm, class, faction, level, money, seen, s = sheet or nil, box = inbox or nil }
local function All()
    local byKey, list = {}, {}
    local function Add(key, name, realm, class, faction)
        local e = byKey[key]
        if not e then
            e = { key = key, name = name or M.CharName(key) }
            byKey[key] = e
            list[#list + 1] = e
        end
        e.realm, e.class, e.faction = e.realm or realm, e.class or class, e.faction or faction
        return e
    end
    local function Seen(e, t) if type(t) == "number" and t > (e.seen or 0) then e.seen = t end end
    local me = M.PlayerKey()
    if me then
        Add(me, CF.PlayerName(), CF.Ruleset(), Plain((select(2, UnitClass("player")))), Plain(UnitFactionGroup("player"))).level = Num(UnitLevel, "player")
    end
    for key, s in pairs(Sheets()) do
        local e = Add(key, s.name, s.realm, s.class, s.faction)
        e.s, e.level = s, e.level or s.level
        Seen(e, s.seen)
    end
    for key, c in pairs(M.db.chars) do
        local e = Add(key, c.name, c.realm, c.class, c.faction)
        e.level = math.max(e.level or 0, c.level or 0)
        if e.level == 0 then e.level = nil end
        Seen(e, c.seen)
    end
    for _, c in ipairs(M.Pending()) do Add(c.key, c.name, c.realm, c.class, c.faction) end
    for key, c in pairs(Saved("gold", "chars")) do
        local e = byKey[key]
        if e and type(c) == "table" then e.money = c.money; Seen(e, c.seen) end
    end
    local box = Saved("loot", "mail").box
    for key, b in pairs(type(box) == "table" and box or {}) do
        local e = Add(key, b.name, b.realm, b.class, b.faction)
        e.box = b
        Seen(e, b.seen)
    end
    local realms = Saved("stash", "realms")
    for _, e in ipairs(list) do
        local r = realms[e.realm]
        local d = type(r) == "table" and type(r[e.faction]) == "table" and r[e.faction][e.name]
        if type(d) == "table" then Seen(e, d.lastSeen) end
    end
    local out, now = {}, time()
    for _, e in ipairs(list) do
        if e.key == me then e.you, e.seen, e.money = true, now, Num(GetMoney) or e.money end
        local hid = Hidden()[e.key]
        if e.you or not hid or (e.seen or 0) > hid then out[#out + 1] = e end
    end
    table.sort(out, function(a, b)
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
        if a.name ~= b.name then return a.name < b.name end
        return a.key < b.key
    end)
    return out
end

-- Removes what this page saved; what other modules know stays theirs.
local function Forget(key)
    Sheets()[key] = nil
    Hidden()[key] = time()
end

M.CharacterSheets = { All = All, Record = Record, Forget = Forget }

---------------------------------------------------------------------------
-- Words
---------------------------------------------------------------------------
local NONE = C(GREY, "-")

local function Name(e)
    local color = e.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[e.class]
    local name = color and color.colorStr and "|c" .. color.colorStr .. e.name .. "|r" or e.name
    return e.you and name .. C(GREEN, "  you") or name
end

local function Money(copper, short)
    if type(copper) ~= "number" then return NONE end
    if short then
        local gold = math.floor(copper / 10000)
        return gold > 0 and (BreakUpLargeNumbers and BreakUpLargeNumbers(gold) or gold) .. "g" or ("%ds"):format(copper / 100 % 100)
    end
    return GetMoneyString and GetMoneyString(copper, true) or ("%dg %ds %dc"):format(copper / 10000, copper / 100 % 100, copper % 100)
end

local function Ago(e)
    if e.you then return "now" end
    if not e.seen then return NONE end
    local days = math.floor((time() - e.seen) / 86400)
    if days <= 0 then return "today" elseif days == 1 then return "yesterday" elseif days < 60 then return days .. " days ago" end
    return date("%b %d %Y", e.seen)
end

local function Rested(s) return s and s.rested and ("%d%%"):format(s.rested * 100 + 0.5) or NONE end

local function Bosses(r) return r.done and r.bosses and (" %d/%d"):format(r.done, r.bosses) or "" end

local function In(sec)
    if sec >= 86400 then return ("%dd %dh"):format(sec / 86400, sec / 3600 % 24) end
    return sec >= 3600 and ("%dh"):format(sec / 3600) or "under 1h"
end

local function LockedTo(s)
    local list = {}
    for _, r in ipairs(s and s.raids or {}) do if r.ends > time() then list[#list + 1] = r end end
    return list
end

local function SkillText(s, main)
    local parts = {}
    for _, k in ipairs(s and s.skills or {}) do
        if (k.main or false) == main then parts[#parts + 1] = ("%s %d"):format(k.name, k.rank) end
    end
    return #parts > 0 and table.concat(parts, ", ") or NONE
end

-- Mail with something in it from the inbox we remember, else whether there was unread mail.
local function Mail(e)
    local n = 0
    for _, m in ipairs(e.box and e.box.mails or {}) do if m.ends > time() then n = n + 1 end end
    if n > 0 then return tostring(n) end
    return e.s and e.s.mail and "new" or (e.box or e.s) and C(GREY, "none") or NONE
end

local function Percent(v)
    if not v then return NONE end
    return C(v < 25 and RED or v < 50 and YELLOW or "e6e6e6", v .. "%")
end

local function Free(s)
    if not (s and s.free) then return NONE end
    return s.free < 5 and C(YELLOW, s.free .. " / " .. s.slots) or s.free .. " / " .. s.slots
end

local VIEWS = {
    { "overview", "Overview", { { 150, "LEFT", flex = true }, { 36, "RIGHT" }, { 50, "RIGHT" }, { 70, "RIGHT" }, { 40, "RIGHT" }, { 86, "RIGHT" } },
        { "Character", "Level", "Rested", "Gold", "Mail", "Last seen" },
        function(e) return Name(e), e.level and tostring(e.level) or NONE, Rested(e.s), Money(e.money, true), Mail(e), Ago(e) end },
    { "skills", "Professions", { { 130, "LEFT" }, { 170, "LEFT", flex = true }, { 180, "LEFT" } }, { "Character", "Professions", "Others" },
        function(e) return Name(e), SkillText(e.s, true), SkillText(e.s, false) end },
    { "gear", "Gear and bags", { { 150, "LEFT", flex = true }, { 70, "RIGHT" }, { 80, "RIGHT" }, { 100, "RIGHT" } },
        { "Character", "Item level", "Durability", "Free bag slots" },
        function(e) return Name(e), e.s and e.s.gear and tostring(e.s.gear) or NONE, Percent(e.s and e.s.wear), Free(e.s) end },
    { "raids", "Raids", { { 150, "LEFT" }, { 250, "LEFT", flex = true } }, { "Character", "Locked to" },
        function(e)
            local parts = {}
            for _, r in ipairs(LockedTo(e.s)) do parts[#parts + 1] = ("%s%s (%s)"):format(r.name, Bosses(r), In(r.ends - time())) end
            return Name(e), #parts > 0 and table.concat(parts, ", ") or e.s and e.s.raids and C(GREY, "nothing") or NONE
        end },
}

local function Tip(e, tt)
    local function Line(a, b) if b and b ~= NONE then tt:AddDoubleLine(a, b, 0.8, 0.8, 0.8, 1, 1, 1) end end
    local s = e.s
    tt:SetText(Name(e))
    Line("Ruleset", M.Ruleset(e))
    Line("Level", e.level)
    Line("Rested, when last seen", Rested(s))
    if s and s.resting and not e.you then Line("Logged out", "in an inn or city") end
    Line("Money", Money(e.money))
    for _, k in ipairs(s and s.skills or {}) do Line(k.name, k.max > 0 and ("%d / %d"):format(k.rank, k.max) or k.rank) end
    Line("Item level", s and s.gear)
    Line("Most worn piece", Percent(s and s.wear))
    Line("Free bag slots", Free(s))
    Line("Mail", Mail(e))
    for _, r in ipairs(LockedTo(s)) do Line(r.name .. Bosses(r), "resets in " .. In(r.ends - time())) end
    Line("Last seen", Ago(e))
    if not s then
        tt:AddLine(feature.active and "Log into this character once for the rest." or "Tick the box above and log into this character for the rest.",
            1, 0.8, 0.2, true)
    end
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
local function Build(p)
    p.view = "overview"
    p.switch = W.Check(p, feature.label, function() return feature:Opt("on") end,
        function(v) feature:Set(v); CF.RefreshCurrent() end, feature.tip)
    p.switch:SetPoint("TOPLEFT", 0, 0)
    p.note = W.Text(p, 11, 0.6, 0.6, 0.6)
    W.Span(p.note, p, 0, 24, nil, 6)

    local choices = {}
    p.lists = {}
    for i, v in ipairs(VIEWS) do
        choices[i] = { v[1], v[2] }
        local head, list = W.ListHeader(p, v[3], v[4]), W.List(p, v[3], 22, 12)
        head:SetPoint("TOPLEFT", 0, -88)
        head:SetPoint("TOPRIGHT", 0, -88)
        list:SetPoint("TOPLEFT", 0, -108)
        list:SetPoint("BOTTOMRIGHT", 0, 38)
        p.lists[v[1]] = { head = head, list = list, cells = v[5] }
    end
    p.pick = W.Choice(p, "Show", choices, function() return p.view end, function(v) p.view = v; CF.RefreshCurrent() end)
    p.pick:SetPoint("TOPLEFT", 0, -58)

    p.forget = W.Button(p, "Forget", 90, 24, function()
        local key = p.selected
        if not key then return end
        W.Confirm(("Forget what this page saved about %s, and take it off the list?\n\nIts played time stays on the Time Played page, "
            .. "its money in Gold, its items in Stash and its mail in Loot & Bags. Playing it again brings it back."):format(M.CharName(key)),
            "Forget", function()
                Forget(key)
                p.selected = nil
                CF.RefreshCurrent()
            end)
    end)
    p.forget:SetPoint("BOTTOMLEFT", 0, 6)
    p.label = W.Text(p, 12)
    p.label:SetPoint("BOTTOMLEFT", 100, 12)
    p.label:SetPoint("BOTTOMRIGHT", 0, 12)
end

local function Refresh(p)
    p.switch.Refresh()
    p.pick.Refresh()
    local all, bare, chosen = All(), 0, nil
    for _, e in ipairs(all) do
        if not e.s then bare = bare + 1 end
        if e.key == p.selected then chosen = e end
    end
    if not chosen then p.selected = nil end
    p.note:SetText(not feature.active and "Off: only what your other sections already know is shown. Ticked, each character you log into adds "
            .. "professions, rested experience, bags, gear and raid lockouts."
        or bare > 0 and ("%d of %d not read yet: log into each once. Everything is as it was when that character was last played."):format(bare, #all)
        or "Everything is as it was when that character was last played.")
    for key, v in pairs(p.lists) do
        local on = key == p.view
        v.head:SetShown(on)
        v.list:SetShown(on)
        if on then
            local rows = {}
            for i, e in ipairs(all) do
                rows[i] = { cols = { v.cells(e) }, mark = e.key == p.selected, tip = function(tt) Tip(e, tt) end,
                    onClick = function()
                        p.selected = p.selected ~= e.key and e.key or nil
                        CF.RefreshCurrent()
                    end }
            end
            v.list:SetData(rows, "No characters known yet.")
        end
    end
    p.forget:SetAlpha(chosen and not chosen.you and 1 or 0.4)
    p.forget:EnableMouse(chosen and not chosen.you or false)
    p.label:SetText(chosen and "Selected: " .. Name(chosen) or C(GREY, "Click a character to pick it. Hover over one for everything known."))
end

M.pages[#M.pages + 1] = { key = "characters", label = "Characters", build = Build, refresh = Refresh }
