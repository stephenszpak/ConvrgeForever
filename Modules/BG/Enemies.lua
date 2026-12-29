-- PvP & BG Timers: enemy players nearby, and the kill on sight list.
--
-- There's no combat log for addons on this client, so players are only known from what you can see: nameplates, your
-- target, focus and mouse, and whom your group targets. One watcher does that for both features and listens only
-- while one of them is on and wants to know here. Names, classes and guilds of players are normally readable; one
-- the game hides is skipped, never guessed.
--
--   BG.Enemies (E)   People() key -> person, FullName(unit), PlatesOff()
--   BG.Kos (K)       Get(name), Add(name, unit), Remove(key), SetNote(key, text), List(), Count()
--
-- The list on screen is a frame with rows drawn on it, and over each row a secure button that targets its player.
-- Those buttons are set only out of combat. In combat a row with a button keeps its place and its player, also one
-- who has gone, so a click never targets somebody else than the row says; whoever comes later stands below them
-- with a lock.
--
-- Saved: ConvrgeForeverDB.bg.kos[key] = { name, note, added, guid, class, level, seen, zone, was }, key being the
-- whole name in small letters (names are unique in a region). It's never shared. Who is nearby isn't saved.

local _, CF = ...
local BG = CF.BG
local W, D, Plain, IsSecret = CF.W, CF.Display, CF.Plain, CF.IsSecret
local M = CF.modules.bg
local E, K = {}, {}
BG.Enemies, BG.Kos = E, K

local GetTime, InCombatLockdown = GetTime, InCombatLockdown
local PLATES, PARTY, MAX_PLATES = {}, {}, 40
for i = 1, MAX_PLATES do PLATES[i] = "nameplate" .. i end
for i = 1, 4 do PARTY["party" .. i] = "party" .. i .. "target" end
for i = 1, 40 do PARTY["raid" .. i] = "raid" .. i .. "target" end

local MOST = 150            -- people kept in mind at once
local KOS_MOST = 300
local nearby, kos           -- the features

local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end
local function Say(text) CF.Print(text, "World PvP") end

---------------------------------------------------------------------------
-- Reading a player
---------------------------------------------------------------------------
-- The whole name, or nil when it's hidden or not known yet.
function E.FullName(unit)
    local ok, name, surname = pcall(UnitName, unit)
    if not ok or IsSecret(name) or IsSecret(surname) or type(name) ~= "string" then return nil end
    if name == "" or name == UNKNOWNOBJECT or name == "Unknown" then return nil end
    if type(surname) == "string" and surname ~= "" and Ask(RegionalUniqueNamesEnabled) then
        local c = Constants and Constants.CharacterNameSeparatorConsts
        return name .. (c and c.CHARACTERNAME_SURNAME_SEPARATOR or " ") .. surname
    end
    return name
end

local function IsEnemy(unit)
    if Ask(UnitIsPVPFreeForAll, unit) and Ask(UnitCanAttack, "player", unit) then return true end
    local mine, theirs = Ask(UnitFactionGroup, "player"), Ask(UnitFactionGroup, unit)
    -- By side, not by who can be attacked: that would count a friend you duel, and miss who isn't flagged.
    return mine ~= nil and theirs ~= nil and theirs ~= "Neutral" and mine ~= "Neutral" and mine ~= theirs
end

function E.PlatesOff()
    return Ask(C_CVar and C_CVar.GetCVarBool or GetCVarBool, "nameplateShowEnemies") == false
end

---------------------------------------------------------------------------
-- The kill on sight list
---------------------------------------------------------------------------
local byGuid            -- guid -> key

local function Store()
    local db = M.db
    if not db then return {} end
    if type(db.kos) ~= "table" then db.kos = {} end
    if not byGuid then
        byGuid = {}
        for key, e in pairs(db.kos) do
            if type(e) ~= "table" or type(e.name) ~= "string" then db.kos[key] = nil
            elseif e.guid then byGuid[e.guid] = key end
        end
    end
    return db.kos
end

local function Clean(name)
    if type(name) ~= "string" then return nil end
    name = strtrim((name:gsub("[|%c%[%]<>]", ""):gsub("%s+", " ")))
    if #name < 2 or #name > 64 or name:find("%d") then return nil end
    return name
end

function K.Get(name)
    local key = type(name) == "string" and name:lower()
    return key and Store()[key], key
end
function K.Count()
    local n = 0
    for _ in pairs(Store()) do n = n + 1 end
    return n
end
function K.List()
    local out = {}
    for key, e in pairs(Store()) do out[#out + 1] = { key = key, e = e } end
    table.sort(out, function(a, b) return a.key < b.key end)
    return out
end

-- What's learned about someone on the list from seeing them.
local function Learn(e, key, guid, class, level)
    if guid and e.guid ~= guid then
        if e.guid then byGuid[e.guid] = nil end
        e.guid = guid
        byGuid[guid] = key
    end
    e.class, e.level = class or e.class, level or e.level
end
local function Seen(e)
    e.seen = time()
    local zone = Ask(GetRealZoneText)
    if zone and zone ~= "" then e.zone = zone end
end

-- Under another name than it was written down with, but the same character.
local function Renamed(guid, key, name)
    local list, old = Store(), guid and byGuid[guid]
    local e = old and old ~= key and list[old]
    if not e then return nil end
    list[old] = nil
    e.was, e.name = e.name, name
    list[key], byGuid[guid] = e, key
    return e
end

local Changed           -- the list changed: set below

-- Returns the entry, or nil and why not. unit: where the name was read, when it was.
function K.Add(name, unit)
    name = Clean(name)
    if not name then return nil, "That isn't a character's name." end
    local list, key = Store(), name:lower()
    if key == (CF.PlayerName() or ""):lower() then return nil, "That's you." end
    if list[key] then return nil, list[key].name .. " is already on the list." end
    if K.Count() >= KOS_MOST then return nil, ("The list is full (%d names)."):format(KOS_MOST) end
    local e = { name = name, note = "", added = time() }
    list[key] = e
    if unit then
        local ok, _, class = pcall(UnitClass, unit)
        Learn(e, key, Ask(UnitGUID, unit), ok and Plain(class) or nil, Ask(UnitLevel, unit))
        Seen(e)
    end
    Changed(key)
    return e
end

function K.AddTarget()
    if not Ask(UnitExists, "target") then return nil, "Target a player first." end
    if not Ask(UnitIsPlayer, "target") then return nil, "Your target isn't a player." end
    local name = E.FullName("target")
    if not name then return nil, "The game hides that player's name right now." end
    return K.Add(name, "target")
end

function K.Remove(key)
    local list = Store()
    local e = list[key]
    if not e then return end
    if e.guid then byGuid[e.guid] = nil end
    list[key] = nil
    Changed()
end

function K.SetNote(key, text)
    local e = Store()[key]
    if e then e.note = strtrim((tostring(text or ""):gsub("[|%c]", ""))):sub(1, 480) end
end

---------------------------------------------------------------------------
-- The watcher
---------------------------------------------------------------------------
-- person: { key, name, class, level, guild, guid, enemy, kos, first, seen, n = in how many ways they're in sight now,
--           slot = their row }
local people, pool, count = {}, {}, 0
local held = {}             -- unit -> the person it is, for units that say when they go
local pending = {}          -- nameplates whose player has no name yet
local last = {}             -- key -> when last seen, kept longer than the person: who is news
local users, watching, ticker, dirty = {}, false, nil, false
local view                  -- the list on screen
local hush                  -- just written down and in sight: no alert for what you know

function E.People() return people end

local function Release(p)
    if p.slot and view then view:Vacate(p) end
    people[p.key] = nil
    count = count - 1
    wipe(p)
    pool[#pool + 1] = p
end

local function LetGo(unit)
    pending[unit] = nil
    local p = held[unit]
    if not p then return end
    held[unit] = nil
    p.n, p.seen = p.n - 1, GetTime()
    last[p.key] = p.seen
    if p.kos and kos.active then local e = Store()[p.key]; if e then Seen(e) end end
    dirty = true
end

local NewEnemy, NewKos      -- alerts, below

-- Looks at a unit. hold: it says when it goes (LetGo), so until then its player is in sight.
local function See(unit, hold)
    if hold then LetGo(unit) end
    if not Ask(UnitIsPlayer, unit) then return end
    local name = E.FullName(unit)
    if not name then
        if hold then pending[unit] = true end
        return
    end
    local now, key = GetTime(), name:lower()
    local p = people[key]
    local guid = Ask(UnitGUID, unit)
    local entry
    if kos.active then
        entry = Store()[key] or Renamed(guid, key, name)
    end
    local enemy = IsEnemy(unit)
    if not p then
        if not (enemy or entry) or count >= MOST and not entry then return end
        p = table.remove(pool) or {}
        p.key, p.name, p.first, p.n = key, name, now, 0
        people[key] = p
        count = count + 1
    end
    local ok, _, class = pcall(UnitClass, unit)
    class = ok and Plain(class) or p.class
    local level = Ask(UnitLevel, unit) or p.level
    local guild = Ask(GetGuildInfo, unit) or p.guild
    if class ~= p.class or level ~= p.level or guild ~= p.guild or name ~= p.name then p.label = nil end
    p.name, p.class, p.level, p.guild, p.guid, p.enemy, p.kos = name, class, level, guild, guid or p.guid, enemy, entry ~= nil
    local was = p.n > 0 and now or last[key]
    p.seen, last[key] = now, now
    if hold then held[unit] = p; p.n = p.n + 1 end
    dirty = true
    if entry then Learn(entry, key, guid, class, level); Seen(entry) end
    if key == hush then return end
    if entry and kos.here and (not was or now - was > kos:Opt("again") * 60) then
        NewKos(p, entry)
    elseif enemy and nearby.active and nearby.here and (not was or now - was > nearby:Opt("again") * 60) then
        NewEnemy(p)
    end
end

local function Scan()
    for i = 1, MAX_PLATES do if Ask(UnitExists, PLATES[i]) then See(PLATES[i], true) end end
    See("target", true)
    See("focus", true)
end

-- fixed: those with a button keep their row, so they stay
local function Expire(now, fixed)
    local after = nearby.active and nearby:Opt("forget") or 60
    for _, p in pairs(people) do
        if p.n <= 0 and now - p.seen > after and not (fixed and p.slot and p.slot <= view.armed) then
            Release(p)
            dirty = true
        end
    end
end

local Flush                 -- the alert about new ones, below
local lastDraw, lastSweep, lastPrune = 0, 0, 0
local function Tick()
    local now = GetTime()
    if now - lastSweep >= 1 then
        lastSweep = now
        if next(pending) then       -- names can come a moment later
            for i = 1, MAX_PLATES do if pending[PLATES[i]] then See(PLATES[i], true) end end
        end
        if now - lastPrune > 600 then
            lastPrune = now
            for key, at in pairs(last) do if now - at > 3600 then last[key] = nil end end
        end
        Expire(now, view and view:Fixed())
    end
    Flush(now)
    if view and (dirty or now - lastDraw >= 1 and count > 0) then
        dirty, lastDraw = false, now
        view:Update(now)
    end
end

local function Forget()     -- all of them
    wipe(held); wipe(pending)
    for _, p in pairs(people) do
        p.n = 0
        if not (view and p.slot and view:Fixed() and p.slot <= view.armed) then Release(p) end
    end
    dirty = true
end

local EVENTS = {
    NAME_PLATE_UNIT_ADDED = function(unit) if Plain(unit) then See(unit, true) end end,
    NAME_PLATE_UNIT_REMOVED = function(unit) if Plain(unit) then LetGo(unit) end end,
    PLAYER_TARGET_CHANGED = function() See("target", true) end,
    PLAYER_FOCUS_CHANGED = function() See("focus", true) end,
    UPDATE_MOUSEOVER_UNIT = function() See("mouseover") end,
    UNIT_TARGET = function(unit)
        unit = Plain(unit)
        local target = unit and PARTY[unit]
        if target then See(target) end
    end,
    -- Fires just before buttons lock: everybody who's here gets one
    PLAYER_REGEN_DISABLED = function() if view then view.fighting = true; view:Update(GetTime()) end end,
    PLAYER_REGEN_ENABLED = function() if view then view.fighting = false end; dirty = true end,
}

local function Watch(on)
    if on == watching then return end
    watching = on
    for event, fn in pairs(EVENTS) do if on then CF.On(event, fn) else CF.Off(event, fn) end end
    if ticker then ticker:Cancel(); ticker = nil end
    if on then
        if view then view.fighting = InCombatLockdown() and true or false end
        ticker = C_Timer.NewTicker(0.25, function() CF.Try("enemies", Tick) end)
        Scan()
    else
        Forget()
        wipe(last)
        if view then view:Update(GetTime()) end
    end
end

-- Does a feature want to know about the place you're in?
local function Here(f)
    local here = BG.PlaceKind()
    if here == "instance" or here == "battleground" and not f:Opt("battlegrounds") then return false end
    if f:Opt("quiet") and here == "world" then
        if Ask(IsResting) or Ask(C_PvP and C_PvP.GetZonePVPInfo) == "sanctuary" then return false end
    end
    return true
end

local function Place()
    local any = false
    for _, f in ipairs({ nearby, kos }) do
        f.here = f.active and Here(f) or false
        any = any or f.here
    end
    Watch(any)
    dirty = true
    if view then CF.AfterCombat("bg.nearby.place", function() view:Update(GetTime()) end) end
end

local PLACE = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_UPDATE_RESTING" }
local function Use(f, on)
    local before = next(users)
    users[f] = on or nil
    local now = next(users)
    if not before and now then for _, e in ipairs(PLACE) do CF.On(e, Place) end
    elseif before and not now then for _, e in ipairs(PLACE) do CF.Off(e, Place) end end
    Place()
    -- Nothing tells you why the list stays empty, so say it, once
    if on and not E.told and E.PlatesOff() then
        E.told = true
        Say("enemy nameplates are off, so only players you target or point at are noticed. The game's own key for nameplates switches them on.")
    end
end

Changed = function(added)
    for key, p in pairs(people) do p.kos = kos.active and Store()[key] ~= nil or false end
    hush = added
    if watching then Scan() end
    hush = nil
    dirty = true
    CF.RefreshCurrent()
end

---------------------------------------------------------------------------
-- Alerts
---------------------------------------------------------------------------
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local function ClassColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 0.8, 0.8, 0.8
end
local function ClassName(class)
    return class and (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class:sub(1, 1) .. class:sub(2):lower())
end
-- "60 Rogue"; -1 is a level so far above yours that the game only shows a skull
local function What(level, class)
    level = level and (level < 0 and "??" or level > 0 and tostring(level)) or nil
    return strtrim((level or "") .. " " .. (ClassName(class) or ""))
end

local GAP = 10              -- seconds between two alerts about new enemies: the rest come together
local waiting, nextAlert, firstName, secondName, firstWhat = 0, 0, nil, nil, nil

NewEnemy = function(p)
    if not nearby:Opt("alert") then return end
    local who, level = nearby:Opt("who"), p.level
    if who == "skull" and level ~= -1 then return end
    if who == "level" and not (level and (level < 0 or level >= nearby:Opt("least"))) then return end
    waiting = waiting + 1
    if waiting == 1 then firstName, firstWhat = p.name, What(p.level, p.class)
    elseif waiting == 2 then secondName = p.name end
end

Flush = function(now)
    if waiting == 0 or now < nextAlert then return end
    local n, text = waiting, nil
    if n == 1 then text = ("Enemy: %s%s"):format(firstName, firstWhat ~= "" and ", " .. firstWhat or "")
    elseif n == 2 then text = ("2 enemies: %s and %s"):format(firstName, secondName)
    else text = ("%d enemies: %s and %d more"):format(n, firstName, n - 1) end
    waiting, nextAlert = 0, now + GAP
    if not (nearby.active and nearby.here) then return end
    CF.Alerts.Show({ key = "bg.nearby", text = text, icon = Ask(UnitFactionGroup, "player") == "Horde" and 132486 or 132485, color = { 1, 0.6, 0.35 }, seconds = 4,
        sound = nearby:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
end

NewKos = function(p, e)
    local what = What(p.level, p.class)
    local who = p.name .. (what ~= "" and ", " .. what or "")
    CF.Alerts.Show({ key = "bg.kos." .. p.key, icon = SKULL, color = { 1, 0.25, 0.2 }, seconds = kos:Opt("seconds"),
        text = "Kill on sight: " .. who, sound = kos:Opt("sound") and (SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959) or nil })
    -- An alert has room for one line: the note goes to your own chat window
    Say("kill on sight: " .. who .. (e.zone and " in " .. e.zone or "") .. (e.note ~= "" and ". " .. e.note or ""))
end

---------------------------------------------------------------------------
-- The list: what's drawn (also the preview's)
---------------------------------------------------------------------------
local PAD, SPACE, HEAD, SIGN = 3, 1, 18, 16
local KEY = "bg.nearby"

local function Label(p, guild)
    local level = p.level
    level = level == -1 and "|cffff5040??|r " or level and level > 0 and "|cffd8d8d8" .. level .. "|r " or ""
    return level .. p.name .. (guild and p.guild and " |cff9a9a9a<" .. p.guild .. ">|r" or "")
end

local function Ago(seconds)
    if seconds < 60 then return ("%ds"):format(seconds) end
    return ("%dm"):format(seconds / 60)
end

local function Top(f) return f:Opt("title") and HEAD or 0 end

local function MakeList(f, parent)
    local v = { rows = {}, f = f }
    local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    v.panel = panel
    v.title = panel:CreateFontString(nil, "OVERLAY")
    v.title:SetPoint("TOPLEFT", PAD + 3, -4)
    v.more = panel:CreateFontString(nil, "OVERLAY")
    v.more:SetPoint("TOPRIGHT", -PAD - 3, -4)

    local function Row(i)
        local r = D.Bar(panel)
        r.value:ClearAllPoints()
        r.value:SetPoint("RIGHT", -SIGN - 2, 0)
        r.sign = r.sb:CreateTexture(nil, "OVERLAY")
        r.sign:SetSize(12, 12)
        r.sign:SetPoint("RIGHT", r, "RIGHT", -3, 0)
        r.sign:Hide()
        v.rows[i] = r
        return r
    end
    function v:Width() return f:Opt("width") + 2 * PAD end
    function v:Offset(i) return PAD + Top(f) + (i - 1) * (f:Opt("height") + SPACE) end
    function v:Style()
        local look = D.Look()
        local bg, e, a = look.bg, look.border, f:Opt("opacity") / 100
        W.Paint(panel, bg[1], bg[2], bg[3], a, e[1], e[2], e[3], a)
        D.SetFont(self.title, look, 11)
        D.SetFont(self.more, look, 11)
        self.title:SetTextColor(0.85, 0.85, 0.85)
        self.more:SetTextColor(0.65, 0.65, 0.65)
        self.title:SetShown(f:Opt("title") and true or false)
        self.more:SetShown(f:Opt("title") and true or false)
        for i = 1, f:Opt("rows") do
            local r = self.rows[i] or Row(i)
            r:Style({ width = f:Opt("width"), height = f:Opt("height"), icon = f:Opt("icons") and true or false, color = { 0.55, 0.08, 0.06 } })
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, -self:Offset(i))
            r.who = nil
        end
        for i = 1, #self.rows do self.rows[i]:Hide() end
        self.shown = nil
    end
    -- locked: its button couldn't be set yet; add: it can be put on the kill on sight list
    function v:Draw(i, p, now, locked)
        local r = self.rows[i]
        if r.who ~= p or r.label.was ~= p.label or not p.label then
            p.label = p.label or Label(p, f:Opt("guild"))
            r.who, r.label.was = p, p.label
            r.label:SetText(p.label)
            r.label:SetTextColor(ClassColor(p.class))
            if f:Opt("icons") then
                local atlas = p.class and GetClassAtlas and GetClassAtlas(p.class)
                if atlas then r.icon:SetAtlas(atlas) end
                r.icon:SetAlpha(atlas and 1 or 0)
            end
        end
        local here = p.n > 0
        r:Set(p.kos and 1 or 0)
        r.sb:SetAlpha(here and 1 or 0.55)
        local time = here and "Here" or Ago(now - p.seen)
        if r.value.was ~= time then
            r.value.was = time
            r.value:SetText(time)
            if here then r.value:SetTextColor(0.45, 0.95, 0.45) else r.value:SetTextColor(0.75, 0.75, 0.75) end
        end
        local sign = p.kos and "skull" or locked and "lock" or nil
        if r.signed ~= sign then
            r.signed = sign
            if sign then W.SetIcon(r.sign, sign); r.sign:SetVertexColor(1, sign == "skull" and 0.35 or 0.8, sign == "skull" and 0.3 or 0.4) end
            r.sign:SetShown(sign ~= nil)
        end
        r:Show()
    end
    function v:Fit(n, all)
        if self.shown == n and self.all == all then return end
        self.shown, self.all = n, all
        for i = n + 1, #self.rows do self.rows[i]:Hide(); self.rows[i].who = nil end
        self.title:SetText(("Enemies nearby: %d"):format(all))
        self.more:SetText(all > n and ("%d more"):format(all - n) or "")
        panel:SetSize(self:Width(), self:Offset(n + 1) - SPACE + PAD)
        panel:SetShown(n > 0)
    end
    return v
end

---------------------------------------------------------------------------
-- The list on screen
---------------------------------------------------------------------------
local function ByPlace(a, b)
    if a.kos ~= b.kos then return a.kos end
    local ah, bh = a.n > 0, b.n > 0
    if ah ~= bh then return ah end
    if ah then if a.first ~= b.first then return a.first > b.first end
    elseif a.seen ~= b.seen then return a.seen > b.seen end
    return a.key < b.key
end

local SAMPLE = {
    { key = "a", name = "Grimtok Hale", class = "WARRIOR", level = 60, guild = "Ashwalkers", n = 1, kos = true, seen = 0 },
    { key = "b", name = "Sylra Moss", class = "ROGUE", level = -1, guild = "Night Shift", n = 1, seen = 0 },
    { key = "c", name = "Orvan Pike", class = "MAGE", level = 58, n = 1, seen = 0 },
    { key = "d", name = "Tessaly Wren", class = "PRIEST", level = 41, guild = "Lanterns", n = 0, seen = 14 },
    { key = "e", name = "Bardo Finch", class = "HUNTER", level = 37, n = 0, seen = 48 },
}
local function DrawSample(v, now)
    local n = math.min(#SAMPLE, v.f:Opt("rows"))
    for i = 1, n do
        local s = SAMPLE[i]
        s.label = nil
        v.demo = v.demo or {}
        local p = v.demo[i] or {}
        v.demo[i] = p
        for k, val in pairs(s) do p[k] = val end
        p.label, p.seen = nil, now - s.seen
        v:Draw(i, p, now)
    end
    v:Fit(n, #SAMPLE)
end

local function Tip(owner, p, locked)
    if not p then return end
    local t = GameTooltip
    t:SetOwner(owner, "ANCHOR_RIGHT")
    t:SetText(p.name, ClassColor(p.class))
    local what = What(p.level, p.class)
    if what ~= "" then t:AddLine("Level " .. what, 0.85, 0.85, 0.85) end
    if p.guild then t:AddLine("<" .. p.guild .. ">", 0.65, 0.65, 0.65) end
    if p.kos then
        local e = Store()[p.key]
        t:AddLine("On your kill on sight list" .. (e and e.note ~= "" and ": " .. e.note or ""), 1, 0.35, 0.3, true)
    end
    if p.n <= 0 then t:AddLine("Out of sight for " .. Ago(GetTime() - p.seen), 0.75, 0.75, 0.75) end
    if locked then t:AddLine("Came during the fight: can be clicked once it's over.", 1, 0.8, 0.4, true)
    else t:AddLine("Click to target, if close enough", 0.4, 0.9, 0.4) end
    if E.PlatesOff() then t:AddLine("Enemy nameplates are off, so this list misses almost everyone.", 1, 0.8, 0.4, true) end
    t:Show()
end

-- Out of combat only: the frame, a button per row, and their sizes
local function MakeView(f)
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetFrameStrata("LOW")
    local v = MakeList(f, holder)
    v.holder, v.slots, v.buttons, v.plus, v.spare, v.armed = holder, {}, {}, {}, {}, 0
    v.panel:SetPoint("TOPLEFT")
    v.panel:Hide()

    -- Buttons can't change now, or the mouse is on the list and rows mustn't move under it
    function v:Fixed() return InCombatLockdown() and true or v.armed > 0 and v.panel:IsMouseOver() and true or false end

    function v:Vacate(p)
        if self.slots[p.slot] == p then self.slots[p.slot] = nil end
        p.slot = nil
    end

    function v:Make()       -- the pieces for as many rows as asked for
        self:Style()
        self.made = f:Opt("rows")
        for i = 1, self.made do
            local b = self.buttons[i]
            if not b then
                local r = self.rows[i]
                r:EnableMouse(true)
                r:SetMouseClickEnabled(false)       -- a row without its button lets clicks through to the world
                r:SetScript("OnEnter", function(self) Tip(self, v.slots[i], true) end)
                r:SetScript("OnLeave", GameTooltip_Hide)
                b = CreateFrame("Button", "ConvrgeForeverNearby" .. i, holder, "SecureActionButtonTemplate")
                b:SetFrameLevel(holder:GetFrameLevel() + 20)
                b:RegisterForClicks("LeftButtonUp")
                b:SetAttribute("useOnKeyDown", false)
                b:SetAttribute("type", "macro")
                b:SetScript("OnEnter", function(self) Tip(self, v.slots[i]) end)
                b:SetScript("OnLeave", GameTooltip_Hide)
                local hl = b:CreateTexture(nil, "HIGHLIGHT")
                hl:SetAllPoints()
                hl:SetColorTexture(1, 1, 1, 0.1)
                self.buttons[i] = b
                local plus = W.IconButton(self.panel, "plus", SIGN, function()
                    local p = v.slots[i]
                    if not p or view.fighting then return end
                    local e, why = K.Add(p.name)
                    if e then
                        Learn(e, p.key, p.guid, p.class, p.level)
                        Seen(e)
                    end
                    Say(e and e.name .. " is on your kill on sight list now." or why)
                end, "Put this player on your kill on sight list")
                plus:SetFrameLevel(holder:GetFrameLevel() + 30)
                plus:SetPoint("RIGHT", r, "RIGHT", -1, 0)
                self.plus[i] = plus
            end
            b:SetSize(f:Opt("width"), f:Opt("height"))
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", holder, "TOPLEFT", PAD, -self:Offset(i))
        end
        holder:SetSize(self:Width(), self:Offset(f:Opt("rows") + 1) - SPACE + PAD)
        self:Clear()
        self:Update(GetTime())
    end

    function v:Clear()      -- takes everybody off their rows
        for i in pairs(self.slots) do self.slots[i].slot = nil end
        wipe(self.slots)
        for _, p in pairs(people) do p.label = nil end
        for _, b in ipairs(self.buttons) do b:Hide() end
        self.armed = 0
    end

    function v:Update(now)
        local locked = InCombatLockdown() and true or false
        local on = f.active and f.here and not f.preview
        if not on and not locked and self.armed == 0 and not f.preview and not self.panel:IsShown() then return end
        if f.preview then
            if not locked then self:Clear() end
            for _, b in ipairs(self.plus) do b:Hide() end
            return DrawSample(self, now)
        end
        local rows, slots, spare = self.made, self.slots, wipe(self.spare)
        local keep = (locked or on and self:Fixed()) and self.armed or 0
        for i = keep + 1, rows do
            if slots[i] then slots[i].slot = nil; slots[i] = nil end
        end
        local all, n = keep, keep
        if on then
            for _, p in pairs(people) do
                if not p.slot and (p.enemy or p.kos) then spare[#spare + 1] = p end
            end
            all = all + #spare
            table.sort(spare, ByPlace)
            for i = 1, #spare do
                if n >= rows then break end
                n = n + 1
                slots[n], spare[i].slot = spare[i], n
            end
        end
        if not locked then
            for i = 1, math.max(n, self.armed) do
                local b, p = self.buttons[i], slots[i]
                if p and b.key ~= p.key then
                    b.key = p.key
                    b:SetAttribute("macrotext", "/targetexact " .. p.name)
                end
                b:SetShown(p ~= nil)
            end
            self.armed = n
        end
        for i = 1, n do
            self:Draw(i, slots[i], now, i > self.armed)
            self.plus[i]:SetShown(kos.active and not slots[i].kos and not self.fighting and i <= self.armed and true or false)
        end
        for i = n + 1, #self.plus do self.plus[i]:Hide() end
        self:Fit(n, all)
    end

    CF.Layout.Register(KEY, {
        frame = holder, label = "Nearby enemies", default = { "RIGHT", "RIGHT", -260, 60 }, place = true, fixedSize = true, edge = "TOP",
        active = function() return f.active end,
        preview = function(show)
            f.preview = show and f.active or false
            CF.AfterCombat("bg.nearby.preview", function() v:Update(GetTime()) end)
        end,
    })
    W.OnSkinChanged(function() if f.active then CF.AfterCombat("bg.nearby", function() v:Make() end) end end)
    return v
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
local function Has(key) return function(f) return f:Opt(key) end end
local PLACES = "Only while enemy nameplates are on does this notice who comes near, and only as far as nameplates reach. "

nearby = CF:NewFeature("bg", {
    key = "nearbyEnemies", label = "Nearby Enemies", page = "world",
    tip = "A list of enemy players seen lately, with their class and level, and an alert for new ones. Click one to target them. "
        .. PLACES .. "Your target, focus and mouse and your group's targets count too. "
        .. "Someone in stealth isn't noticed. In a fight, newcomers stand below the others with a lock until it's over.",
    options = {
        { key = "title", label = "How many, above the list", default = true },
        { key = "icons", label = "Class icons", default = true },
        { key = "guild", label = "Guild names", default = false },
        { key = "forget", label = "Forget after, seconds", kind = "stepper", min = 10, max = 300, step = 10, big = 60, default = 60 },
        { key = "rows", label = "Rows at most", kind = "stepper", min = 1, max = 20, step = 1, big = 5, default = 8 },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 400, step = 10, big = 50, default = 200 },
        { key = "height", label = "Row height", kind = "stepper", min = 14, max = 32, step = 1, big = 4, default = 18 },
        { key = "opacity", label = "Background, %", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 50 },
        { key = "alert", label = "Tell me about new ones", default = true },
        { key = "sound", label = "With a sound", default = true, when = Has("alert") },
        { key = "who", label = "About", kind = "choice", default = "any", when = Has("alert"),
            choices = { { "any", "Anyone" }, { "level", "From a level up" }, { "skull", "Skull level (??) only" } } },
        { key = "least", label = "From level", kind = "stepper", min = 1, max = 60, step = 1, big = 10, default = 50,
            when = function(f) return f:Opt("alert") and f:Opt("who") == "level" end },
        { key = "again", label = "The same one again after, minutes", kind = "stepper", min = 1, max = 60, step = 1, big = 10, default = 5, when = Has("alert") },
        { key = "quiet", label = "Not in inns, cities and sanctuaries", default = true },
        { key = "battlegrounds", label = "Also in battlegrounds", default = false },
    },
    Enable = function(f)
        CF.AfterCombat("bg.nearby", function()
            if not f.active then return end
            view = view or MakeView(f)
            view.fighting = false
            view:Make()
        end)
        Use(f, true)
    end,
    Disable = function(f)
        f.preview = nil
        waiting = 0
        Use(f, false)
        CF.AfterCombat("bg.nearby", function() if view and not f.active then view:Clear(); view:Update(GetTime()) end end)
    end,
    Changed = function(f)
        Place()
        CF.AfterCombat("bg.nearby", function() if view and f.active then view:Make() end end)
    end,
    Sample = function(f, stage)
        local v = MakeList(f, stage)
        v.panel:SetPoint("CENTER")
        return { frame = v.panel, Draw = function() v:Style(); DrawSample(v, GetTime()) end }
    end,
})

kos = CF:NewFeature("bg", {
    key = "killOnSight", label = "Kill on Sight", page = "world",
    tip = "An alert, louder than the one for other enemies, when a player on your own list is seen. The list is on the Kill on Sight page. "
        .. PLACES .. "It's only for you: nobody is told who's on it.",
    options = {
        { key = "sound", label = "With a sound", default = true },
        { key = "seconds", label = "Show it for, seconds", kind = "stepper", min = 3, max = 30, step = 1, big = 5, default = 8 },
        { key = "again", label = "The same one again after, minutes", kind = "stepper", min = 1, max = 60, step = 1, big = 10, default = 3 },
        { key = "quiet", label = "Not in inns, cities and sanctuaries", default = false },
        { key = "battlegrounds", label = "Also in battlegrounds", default = true },
        { label = "Open the list", kind = "button", click = function() CF.Open("bg", "kos") end },
    },
    Enable = function(f) Use(f, true); Changed() end,
    Disable = function(f) Use(f, false); Changed() end,
    Changed = Place,
})

---------------------------------------------------------------------------
-- The Kill on Sight page
---------------------------------------------------------------------------
local picked                -- key of the entry whose note is open

local function When(t)
    local s = math.max(0, time() - (t or 0))
    if s < 60 then return "just now" end
    if s < 3600 then return ("%d min ago"):format(s / 60) end
    if s < 86400 then return ("%d h ago"):format(s / 3600) end
    local days = math.floor(s / 86400)
    return days == 1 and "1 day ago" or days .. " days ago"
end

local function Told(p, e, why)
    if e then
        p.name:SetText("")
        p.name:ClearFocus()
        -- Two people can share a first name, and only the whole one is unique
        local short = Ask(RegionalUniqueNamesEnabled) and not e.name:find(" ", 1, true)
        p.said, p.bad = e.name .. (short and " added. That's a first name only: write the surname too, or it matches nobody who has one." or " added."), short
        picked = e.name:lower()
    else
        p.said, p.bad = why, true
    end
    CF.RefreshCurrent()
end

local function BuildPage(p)
    p.on = W.Check(p, "Tell me when one of them is seen", function() return kos.db and kos.db.on end,
        function(v) kos:Set(v) end, "The Kill on Sight feature on the World PvP page. More settings for it are there.", function() CF.RefreshCurrent() end)
    p.on:SetPoint("TOPLEFT")

    p.name = W.EditBox(p, 200, "Name and surname")
    p.name:SetPoint("TOPLEFT", 0, -32)
    p.name:SetMaxLetters(64)
    local function Add() Told(p, K.Add(p.name:GetText())) end
    p.name:SetScript("OnEnterPressed", Add)
    p.add = W.Primary(W.Button(p, "Add", 70, 24, Add))
    p.add:SetPoint("LEFT", p.name, "RIGHT", 8, 0)
    p.target = W.Button(p, "Add my target", 120, 24, function() Told(p, K.AddTarget()) end)
    p.target:SetPoint("LEFT", p.add, "RIGHT", 8, 0)
    p.status = W.Text(p, 12, 0.6, 0.63, 0.67)
    W.Span(p.status, p, 0, 64, nil, 6)
    p.status:SetWordWrap(true)
    p.status:SetJustifyV("TOP")

    p.list = W.Rows(p, 42, 6)
    p.list:SetPoint("TOPLEFT", 0, -98)
    p.list:SetPoint("BOTTOMRIGHT", 0, 38)

    p.note = W.EditBox(p, 200, "")
    p.note:SetMaxLetters(120)
    p.note:SetPoint("BOTTOMLEFT", 0, 4)
    p.note:SetPoint("BOTTOMRIGHT", -84, 4)
    local function Save()
        if picked then K.SetNote(picked, p.note:GetText()) end
        p.note:ClearFocus()
        CF.RefreshCurrent()
    end
    p.note:SetScript("OnEnterPressed", Save)
    p.save = W.Button(p, "Save note", 78, 24, Save)
    p.save:SetPoint("BOTTOMRIGHT", 0, 4)
end

local function RefreshPage(p)
    p.on.Refresh()
    local text, warn = p.said, p.bad
    if not text then
        if not (kos.db and kos.db.on) then text = "It's switched off: the list is kept, but nobody is looked for."
        elseif E.PlatesOff() then text, warn = "Enemy nameplates are off, so only players you target or point at are noticed.", true
        else text = "Seen by their nameplate, or when you or your group target them. Click a name to write a note." end
    end
    p.said, p.bad = nil, nil
    p.status:SetText(text)
    if warn then p.status:SetTextColor(1, 0.75, 0.4) else p.status:SetTextColor(0.6, 0.63, 0.67) end

    local rows = {}
    for i, x in ipairs(K.List()) do
        local e, key = x.e, x.key
        local r, g, b = ClassColor(e.class)
        local note = e.note ~= "" and e.note or "No note"
        rows[i] = {
            title = e.name .. (e.level and "|cff9aa0a8  " .. What(e.level) .. "|r" or ""), r = r, g = g, b = b,
            sub = (e.was and "Was " .. e.was .. ". " or "") .. note,
            value = e.seen and (e.zone or "Seen") or "Never seen", below = e.seen and When(e.seen) or "Added " .. When(e.added),
            mark = key == picked,
            onClick = function() picked = key; p.note:SetText(e.note or ""); CF.RefreshCurrent() end,
            tip = function(t)
                t:SetText(e.name, r, g, b)
                t:AddLine(note, 0.85, 0.85, 0.85, true)
                t:AddLine("Added " .. When(e.added), 0.65, 0.65, 0.65)
                if e.seen then t:AddLine("Last seen " .. (e.zone and "in " .. e.zone .. ", " or "") .. When(e.seen), 0.65, 0.65, 0.65) end
            end,
            button = { "Remove", function()
                if picked == key then picked = nil end
                K.Remove(key)
            end },
        }
    end
    p.list:SetData(rows, "Nobody is on your list. Write a name above, or target a player and press Add my target.")
    local e = picked and Store()[picked]
    if not e then picked = nil end
    p.note:SetShown(e ~= nil)
    p.save:SetShown(e ~= nil)
    if e then p.note.placeholder:SetText("A note about " .. e.name) end
    if e and p.noted ~= picked then p.note:SetText(e.note or "") end
    p.noted = picked
end

M.pages[#M.pages + 1] = { key = "kos", label = "Kill on Sight", build = BuildPage, refresh = RefreshPage }

BG.commands.kos = function(rest)
    rest = strtrim(rest or "")
    if rest == "" then return CF.Open("bg", "kos") end
    local e, why
    if rest:lower() == "target" or rest == "%t" then e, why = K.AddTarget() else e, why = K.Add(rest) end
    Say(e and e.name .. " is on your kill on sight list now." .. (kos.active and "" or " The feature is off, so you aren't told when they're seen.") or why)
end
BG.usage[#BG.usage + 1] = "kos [name | target]  - the kill on sight list, or put someone on it"
