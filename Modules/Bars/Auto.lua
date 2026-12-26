-- Bars & macros: bar sets that load by themselves (page sets). Which set goes with what is
-- picked in the Bar sets window (Sets.lua).
--
--   char.barAuto = { dungeon, raid, bg = set id, levels = { [set id] = level } }
--   db.barNew[class] = set id              for new characters of the class
--   char.barDone = place                   where the set is on already, or wasn't wanted
--   char.barHeld = { place, set, snap, group, sig, made, pending }
--       your own bars while an instance has others on; sig: what the buttons held when last
--       seen, so that a later login can tell nobody changed them in between
--   char.barTodo = set id                  a level was reached, its set is still to be loaded
--   char.barSeen                           this character isn't new any more
--
-- Step() looks at where you are and does the one thing that's needed. It's called again after
-- every change and starts from scratch each time, so a reload, a fight or a second loading
-- screen in between doesn't matter.

local _, CF = ...
local B, W, Plain = CF.Bars, CF.W, CF.Plain
local M, S = CF.modules.bars, B.Sets
local feature

local PLACES = { party = "dungeon", raid = "raid", pvp = "bg" }
local NAMES = { dungeon = "this dungeon", raid = "this raid", bg = "this battleground" }

local function Say(msg) CF.Print(msg, "Bar sets") end
local function Auto()
    local a = M.char.barAuto
    if type(a) ~= "table" then a = { levels = {} }; M.char.barAuto = a end
    a.levels = a.levels or {}
    return a
end

-- "dungeon", "raid", "bg", or false outside; nil when the client won't say.
local function Place()
    local inside, kind = IsInInstance()
    inside, kind = Plain(inside), Plain(kind)
    if inside == nil or inside and kind == nil then return nil end
    return inside and PLACES[kind] or false
end

local function Level() return Plain(UnitLevel("player")) or 0 end

local function Report(name, r, more)
    Say(("%s: %s%s Your bars from before are under Earlier bars in /cf bars sets."):format(name, S.Words(r), more or ""))
end

local function Shelve(held)
    S.PushBackup({ snap = held.snap, t = held.snap.t or time(), why = "from before " .. NAMES[held.place], made = {} })
end

-- Gives up on putting your bars back, but keeps them among the backups.
function S.DropHeld(why)
    local held = M.char.barHeld
    if not held then return end
    M.char.barHeld = nil
    Shelve(held)
    Say((why or "your own bars weren't put back") .. ". They're under Earlier bars in /cf bars sets.")
    S.Changed()
end

---------------------------------------------------------------------------
-- One step
---------------------------------------------------------------------------
-- What's to be done now: "back", "load", "level", "new" or nil, and the set.
local function Need(f)
    local place, held, a = Place(), M.char.barHeld, Auto()
    if place == nil then return end
    local set = place and a[place] and S.Get(a[place])
    if held then
        if held.group ~= S.Group() then return end                  -- the bars of your other talents: they wait
        if place == held.place then return end
        if not set then return "back" end
        return "load", set, place
    end
    if set and M.char.barDone ~= place then return "load", set, place end
    if place then return end                                        -- the rest can wait till you're out
    if M.char.barTodo then
        local todo = S.Get(M.char.barTodo)
        if todo then return "level", todo end
        M.char.barTodo = nil
    end
    local id = f:Opt("new") and not M.char.barSeen and Level() == 1 and (M.db.barNew or {})[select(2, UnitClass("player"))]
    local new = id and S.Get(id)
    if new then return "new", new end
end

local DO = {}

function DO.load(f, set, place)
    local held = M.char.barHeld
    local how = S.How()
    if S.Plan(set, how).n == 0 and not held then                    -- they're on already
        M.char.barDone = place
        return
    end
    local pending = M.char.barPending
    local r, why = S.Load(set, how, "before " .. NAMES[place])
    if not r then return why end
    if held then
        held.place, held.set = place, set.id
    elseif f:Opt("back") and r.backup then
        M.char.barHeld = { place = place, set = set.id, snap = CF.DeepCopy(r.backup.snap), made = r.backup.made, group = S.Group(), pending = pending }
    end
    M.char.barDone = place
    f.Mark()
    Report(("%s loaded for %s"):format(set.name, NAMES[place]), r, M.char.barHeld and " Your own come back when you leave." or "")
end

function DO.back()
    local held = M.char.barHeld
    local r, why = S.Load(held.snap, S.EXACT, "in " .. NAMES[held.place])
    if not r then return why end
    M.char.barHeld = nil
    M.char.barPending = held.pending
    if #r.failed > 0 or (r.badBinds or 0) > 0 then Shelve(held) end -- not everything is back: keep it within reach
    S.Tidy(held.made)
    Report("your own bars are back", r)
end

function DO.level(_, set)
    local r, why = S.Load(set, S.How(), "before level " .. Level())
    if not r then return why end
    M.char.barTodo = nil
    Report(("%s loaded, you're level %d"):format(set.name, Level()), r)
end

function DO.new(_, set)
    local r, why = S.Load(set, S.How(), "from when this character was new")
    if not r then return why end
    M.char.barSeen = true
    Report(set.name .. " loaded for your new character", r)
end

local Soon
local function Step(f)
    if not f.active then return end
    if not S.Loaded() then return Soon(f) end
    local held = M.char.barHeld
    if held and held.group == S.Group() and held.check then
        -- First look since login. Other bars than we left mean somebody changed them while this
        -- wasn't running, maybe you on purpose: those aren't written over.
        if S.Sig((S.Capture({}))) ~= held.sig then
            f.looks = (f.looks or 0) + 1
            if f.looks < 6 then return Soon(f) end                  -- macros may still be on their way
            f.looks = nil
            S.DropHeld("your bars were changed in the meantime, so the ones from before " .. NAMES[held.place] .. " weren't put back")
        else
            held.check, f.looks = nil, nil
        end
    elseif held and held.group ~= S.Group() and Place() == false and not held.told then
        held.told = true
        Say("the bars of your other talents are put back when you switch to them.")
    end
    local what, set, place = Need(f)
    if not what then
        if Place() == false then M.char.barSeen = true end
        return
    end
    -- Bars that read as empty on somebody who isn't new haven't arrived yet.
    local _, n = S.Capture({})
    if n == 0 and Level() > 1 and (f.tries or 0) < 30 then
        f.tries = (f.tries or 0) + 1
        return Soon(f)
    end
    f.tries = nil
    if DO[what](f, set, place) then f.missed = (f.missed or 0) + 1 else f.missed = nil end
    if (f.missed or 0) < 30 then Soon(f) end                        -- there may be more to do, or it didn't work yet
end

function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(2, function()
        f.soon = nil
        if not S.Loaded() then return Soon(f) end
        if Need(f) then B.When("barAuto", function() Step(f) end) else Step(f) end
    end)
end

---------------------------------------------------------------------------
-- In the Bar sets window: when the picked set loads by itself
---------------------------------------------------------------------------
function S.AutoPanel(w)
    local p = CreateFrame("Frame", nil, w)
    p:SetPoint("BOTTOMLEFT", 14, 10)
    p:SetPoint("BOTTOMRIGHT", -14, 10)
    p:SetHeight(68)
    local line = W.Divider(p)
    line:SetPoint("TOPLEFT")
    line:SetPoint("TOPRIGHT")
    local head = W.Text(p, 11, 0.6, 0.6, 0.6)
    head:SetPoint("TOPLEFT", 0, -8)
    local parts, set = {}, nil

    local prev
    local function Check(label, get, put, tip)
        local c = W.Check(p, label, function() return set ~= nil and get() == set.id end, function(on)
            if on then put(set.id) elseif get() == set.id then put(nil) end
            M.char.barDone = Place() or nil                         -- from the next time you go in
        end, tip)
        if prev then c:SetPoint("LEFT", prev, "RIGHT", 14, 0) else c:SetPoint("TOPLEFT", 0, -22) end
        prev = c
        parts[#parts + 1] = c
    end
    for _, x in ipairs({ { "dungeon", "Dungeons" }, { "raid", "Raids" }, { "bg", "Battlegrounds" } }) do
        Check(x[2], function() return Auto()[x[1]] end, function(id) Auto()[x[1]] = id end, "For this character. One set each: this replaces the one picked before.")
    end
    Check("New characters", function() return (M.db.barNew or {})[set.class] end, function(id)
        M.db.barNew = M.db.barNew or {}
        M.db.barNew[set.class] = id
    end, "For every character of this class you make from now on, the first time it's played, at level 1.")
    local level = W.Stepper(p, "On reaching level (0: never)", 0, 60, 1, 10, function() return set and Auto().levels[set.id] or 0 end,
        function(v) Auto().levels[set.id] = v > 0 and v or nil end, nil, 180)
    level:SetPoint("BOTTOMLEFT")
    parts[#parts + 1] = level

    local frameShow, frameHide = p.Show, p.Hide
    function p:Show(x)
        set = x
        if not (x and feature.active) then return frameHide(self) end
        head:SetText("Load " .. x.name .. " by itself:")
        for _, c in ipairs(parts) do c.Refresh() end
        frameShow(self)
    end
    return p
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function Again(f) Soon(f) end

feature = CF:NewFeature("bars", {
    key = "barAuto", label = "Load a set by itself", page = "sets",
    tip = "Loads one of your bar sets when you enter a dungeon, raid or battleground, reach a level, or start a new character. "
        .. "Never in combat; your bars are kept first and chat says what was done.",
    options = {
        { label = "Pick the sets", kind = "button", width = 130, click = function() S.Open() end, when = function(f) return f.active end },
        { label = "Pick a set in the list, then tick when it should load.", kind = "note" },
        { key = "back", label = "Put my own bars back when I leave", default = true,
          tip = "Also after a reload or logging out inside. What you change on the bars in there isn't kept, but stays under Earlier bars for a while." },
        { key = "new", label = "Fill the bars of new characters", default = true, tip = "Only at level 1, and only with a set you ticked for new characters." },
    },
    events = {
        PLAYER_ENTERING_WORLD = function(f)
            local place = Place()
            if place ~= nil and place ~= M.char.barDone then M.char.barDone = nil end
            Again(f)
        end,
        ACTIVE_TALENT_GROUP_CHANGED = Again,
        PLAYER_LEVEL_UP = function(f, level)
            level = Plain(level)
            if type(level) ~= "number" then return end
            for id, at in pairs(Auto().levels) do
                if at == level and S.Get(id) then M.char.barTodo = id; Again(f) end
            end
        end,
        ACTIONBAR_SLOT_CHANGED = function(f)
            if not M.char.barHeld or M.char.barHeld.check or f.marking then return end
            f.marking = true
            f:After(2, function() f.marking = nil; f.Mark() end)
        end,
        PLAYER_LOGOUT = function(f) if f.marking then f.Mark() end end,
    },
    Enable = function(f)
        f.soon, f.looks, f.tries, f.missed, f.marking = nil, nil, nil, nil, nil
        local held = M.char.barHeld
        -- After a login the buttons say whether these bars are still the ones we left there.
        if held then held.check = true end
        if S.Loaded() then                                          -- switched on just now: start with the next time
            M.char.barDone, M.char.barSeen = Place() or nil, true
        end
        Again(f)
    end,
    Changed = function(f, option)
        if option == "back" and not f:Opt("back") then S.DropHeld() end
        Again(f)
    end,
    Disable = function()
        B.Forget("barAuto")
        M.char.barDone = nil
        S.DropHeld("your own bars weren't put back yet")
        S.Changed()
    end,
})

-- What the buttons hold now, for the next login. Never an empty reading.
function feature.Mark()
    local held = M.char.barHeld
    if not held or held.group ~= S.Group() then return end
    local snap, n = S.Capture({})
    if n > 0 then held.sig = S.Sig(snap) end
end
