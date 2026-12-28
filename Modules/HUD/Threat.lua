-- Combat: the threat meter and its warning sound.
--
-- Shared with Group.lua:
--   H.Units(pets)         the units in your group, "player" first and never twice
--   H.Name(unit, full)    first name (or full name); nil when there's none, may be a hidden value
--   H.ClassColor(unit)    { r, g, b } or nil
--   H.IsTank()            are you the one meant to tank: your role, else main tank, stance or form
--   H.Stack(f, key, def, stage)  a movable panel of bars for feature f, which has the options H.StackOptions adds
--
-- UnitDetailedThreatSituation can give hidden values. Those go straight into a bar and a text,
-- but can't be sorted or compared: such a list stays in group order, and says so.
-- "scaled" is how close someone is to pulling (100 = the mob turns to them); "raw" is their
-- threat as a percentage of the tank's.

local _, CF = ...
local H = CF.HUD
local W, D, Plain, IsSecret = CF.W, CF.Display, CF.Plain, CF.IsSecret

---------------------------------------------------------------------------
-- The group
---------------------------------------------------------------------------
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end

local function IsMe(unit)
    local same = Ask(UnitIsUnit, unit, "player")
    if same ~= nil then return same and true or false end
    local guid = Ask(UnitGUID, unit)
    return guid ~= nil and guid == Ask(UnitGUID, "player")
end

function H.Units(pets)
    local list = {}
    local function Add(unit, pet)
        list[#list + 1] = unit
        if pets and Ask(UnitExists, pet) then list[#list + 1] = pet end
    end
    Add("player", "pet")
    local raid = IsInRaid()
    for i = 1, raid and GetNumGroupMembers() or IsInGroup() and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Ask(UnitExists, unit) and not (raid and IsMe(unit)) then Add(unit, (raid and "raidpet" or "partypet") .. i) end
    end
    return list
end

function H.Name(unit, full)
    local name, second = UnitName(unit)
    if IsSecret(name) then return name end
    if full and name and type(Plain(second)) == "string" and second ~= "" then return name .. " " .. second end
    return name
end

function H.ClassColor(unit)
    local ok, _, class = pcall(UnitClass, unit)
    class = ok and Plain(class) or nil
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return { c.r, c.g, c.b }, class end
end

local TANK_FORMS = { [5] = true, [8] = true, [18] = true }     -- Bear, Dire Bear, Defensive Stance
local RIGHTEOUS_FURY = 25780

function H.IsTank()
    local role = Ask(UnitGroupRolesAssigned, "player")
    if role and role ~= "NONE" then return role == "TANK" end
    if Ask(GetPartyAssignment, "MAINTANK", "player") then return true end
    if TANK_FORMS[Ask(GetShapeshiftFormID) or 0] then return true end
    return Ask(C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID, RIGHTEOUS_FURY) ~= nil
end

---------------------------------------------------------------------------
-- A panel of bars. The holder has the size of a full panel and is what /cf move
-- moves; the panel in it is only as high as what's shown, from the top down, or
-- from the bottom up with "grow".
---------------------------------------------------------------------------
local PAD, GAP = 3, 1

function H.StackOptions(options, d)
    for _, o in ipairs({
        { key = "max", label = "Rows at most", kind = "stepper", min = 1, max = 25, step = 1, big = 5, default = d.max },
        { key = "width", label = "Width", kind = "stepper", min = 100, max = 400, step = 10, big = 50, default = d.width },
        { key = "height", label = "Row height", kind = "stepper", min = 12, max = 32, step = 1, big = 4, default = 18 },
        { key = "opacity", label = "Background, %", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 50 },
        { key = "grow", label = "Grow upward", default = false },
    }) do options[#options + 1] = o end
    return H.WhereOptions(options)
end

-- def = { label, default (a point), extra = height above and below the rows, active = fn or nil,
--         draw = fn(s): fill it now, or hide it; sample = fn(s): fill it with an example }
-- With a stage it's a copy for the preview (Core/Preview.lua): always the example, and nothing to move.
function H.Stack(f, key, def, stage)
    local s = { rows = {}, f = f, preview = stage and true or nil }
    local holder = CreateFrame("Frame", nil, stage or UIParent)
    if not stage then holder:SetFrameStrata("LOW") end
    local panel = CreateFrame("Frame", nil, holder, "BackdropTemplate")
    panel:Hide()
    s.holder, s.panel = holder, panel
    local extra = def.extra or function() return 0, 0 end

    function s:Row(i)
        local r = self.rows[i]
        if not r then
            r = D.Bar(panel)
            self.rows[i] = r
            self:StyleRow(r)
        end
        return r
    end
    function s:StyleRow(r)
        r:Style({ width = f:Opt("width"), height = f:Opt("height"), icon = f:Opt("icons") and true or false })
        if def.row then def.row(r) end
    end
    function s:Style()
        local top, bottom = extra(f)
        local grow = f:Opt("grow")
        holder:SetSize(f:Opt("width") + 2 * PAD, f:Opt("max") * (f:Opt("height") + GAP) - GAP + 2 * PAD + top + bottom)
        panel:ClearAllPoints()
        panel:SetPoint(grow and "BOTTOMLEFT" or "TOPLEFT")
        local look = D.Look()
        local a = f:Opt("opacity") / 100
        local bg, e = look.bg, look.border
        W.Paint(panel, bg[1], bg[2], bg[3], a, e[1], e[2], e[3], a)
        for _, r in ipairs(self.rows) do self:StyleRow(r) end
        if def.style then def.style(self, look) end
        self:Update()
    end
    -- Shows the first n rows; 0 hides the panel.
    function s:Fit(n)
        local top, bottom = extra(f)
        local h = f:Opt("height") + GAP
        for i, r in ipairs(self.rows) do
            r:SetShown(i <= n)
            if i <= n then
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", PAD, -(PAD + top + (i - 1) * h))
            end
        end
        panel:SetSize(f:Opt("width") + 2 * PAD, math.max(1, n * h - GAP + 2 * PAD + top + bottom))
        panel:SetShown(n > 0)
        self.count = n
    end
    function s:Update()
        if self.preview then def.sample(self) elseif f.active then def.draw(self) else self:Fit(0) end
    end
    if stage then
        s.frame = panel
        s.Draw = s.Style
        return s
    end
    CF.Layout.Register(key, {
        frame = holder, label = def.label, default = def.default, place = true, fixedSize = true,
        active = def.active or function() return f.active end,
        preview = function(on) s.preview = on and f.active or false; s:Update() end,
    })
    W.OnSkinChanged(function() if f.active then s:Style() end end)
    return s
end

---------------------------------------------------------------------------
-- Reading threat
---------------------------------------------------------------------------
-- The mob a meter is about: your target (or focus), or what that friend is fighting.
local MOBS = { target = "targettarget", focus = "focustarget" }
local function Mob(token)
    for _, unit in ipairs({ token, MOBS[token] }) do
        if Ask(UnitExists, unit) and Ask(UnitCanAttack, "player", unit) and not Ask(UnitIsDeadOrGhost, unit) then return unit end
    end
end

-- Fills e with the threat of e.unit on mob; e.on is false when it's not on the mob's list.
local function Read(e, mob)
    e.on, e.hidden, e.tanking, e.scaled, e.raw, e.value = false, false, false, nil, nil, nil
    local ok, tanking, status, scaled, raw, value = pcall(UnitDetailedThreatSituation, e.unit, mob)
    if not ok then return e end
    if IsSecret(tanking) or IsSecret(status) or IsSecret(scaled) or IsSecret(raw) or IsSecret(value) then
        e.on, e.hidden, e.scaled, e.raw = true, true, scaled, raw
        return e
    end
    if type(scaled) ~= "number" or type(value) ~= "number" then return e end
    e.on, e.tanking, e.scaled, e.raw, e.value = true, tanking and true or false, scaled, raw or 0, value
    return e
end

local function ByThreat(a, b)
    if a.value ~= b.value then return a.value > b.value end
    return a.unit < b.unit
end

-- Everyone on the mob's list, most threat first; hidden when that order can't be known.
local function Collect(s, mob)
    local list, hidden, tank = wipe(s.list), false, nil
    for _, e in ipairs(s.f.roster) do
        Read(s.entries[e.unit], mob)
        local t = s.entries[e.unit]
        if t.on then
            t.name, t.color, t.class, t.me, t.pet = e.name, e.color, e.class, e.unit == "player", e.pet
            list[#list + 1] = t
            hidden = hidden or t.hidden
            if t.tanking then tank = t end
        end
    end
    if hidden then return list, true end
    for _, t in ipairs(list) do
        if tank and tank.value > 0 then t.raw = t.value / tank.value * 100 end
    end
    table.sort(list, ByThreat)
    return list, false
end

local function Roster(f)
    f.roster = {}
    for _, unit in ipairs(H.Units(f:Opt("pets"))) do
        local pet = unit:find("pet", 1, true) ~= nil
        local color, class
        if not pet then color, class = H.ClassColor(unit) end
        f.roster[#f.roster + 1] = { unit = unit, pet = pet, name = H.Name(unit), color = color, class = class }
    end
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local PET, HIDDEN = { 0.45, 0.6, 0.45 }, "Threat is hidden: in group order"

-- The client counts a point of damage as 100 threat.
local function Amount(v)
    v = v / 100
    if v >= 999500 then return ("%.1fm"):format(v / 1000000) end
    if v >= 1000 then return ("%.1fk"):format(v / 1000) end
    return ("%d"):format(v + 0.5)
end

-- Your threat, as a percentage of the tank's, at which the mob turns to you.
local function PullPoint(me)
    if not me or me.tanking or me.hidden or not me.scaled or me.scaled <= 0 or me.raw <= 0 then return nil end
    local at = me.raw / me.scaled * 100
    return at >= 100 and at <= 150 and at or nil
end

local function Status(list, hidden)
    if hidden then return HIDDEN, 0.7, 0.7, 0.7 end
    local me, next
    for _, e in ipairs(list) do
        if e.me then me = e elseif not next or e.scaled > next.scaled then next = e end
    end
    if not me then return "It isn't after you", 0.7, 0.7, 0.7 end
    if me.tanking then
        if not next then return "It's on you", 1, 1, 1 end
        local close = next.scaled >= 90
        return ("It's on you, next at %d%%"):format(next.scaled), 1, close and 0.4 or 1, close and 0.3 or 1
    end
    local room = 100 - me.scaled
    if room <= 0 or me.scaled <= 0 then return room <= 0 and "About to pull!" or "No threat yet", 1, room <= 0 and 0.3 or 1, room <= 0 and 0.2 or 1 end
    local text = ("Room left: %d%% (%s)"):format(room, Amount(me.value * room / me.scaled))
    if room <= 10 then return text, 1, 0.3, 0.2 elseif room <= 30 then return text, 1, 0.8, 0.2 end
    return text, 0.4, 0.9, 0.4
end

local function DrawRow(f, r, e, rank, scale)
    local c = e.pet and PET or e.color or { 0.6, 0.6, 0.6 }
    if f:Opt("tankOn") and e.tanking then c = f:Opt("tankColor") end
    if f:Opt("mineOn") and e.me then c = f:Opt("mineColor") end
    r.sb:SetStatusBarColor(c[1], c[2], c[3], 1)
    if e.hidden then
        r:SetRaw(0, 100, e.scaled)      -- a full bar is a pull
        if not pcall(r.value.SetFormattedText, r.value, "%.0f%%", f:Opt("percent") == "tank" and e.raw or e.scaled) then r.value:SetText("?") end
    else
        r:Set(e.raw / scale)
        local pct = ("%d%%"):format((f:Opt("percent") == "tank" and e.raw or e.scaled) + 0.5)
        r.value:SetText(f:Opt("amount") and Amount(e.value) .. "  " .. pct or pct)
    end
    if IsSecret(e.name) or not f:Opt("rank") or e.hidden then
        r.label:SetText(e.name)
    else
        r.label:SetText(rank .. ". " .. (e.name or "?"))
    end
    r.mark:SetShown(e.me and f:Opt("mark") and true or false)
    if f:Opt("icons") then
        local atlas = e.class and GetClassAtlas and GetClassAtlas(e.class)
        if atlas then r.icon:SetAtlas(atlas) end
        r.icon:SetAlpha(atlas and 1 or 0)
    end
end

local function Draw(s, list, hidden, mobName)
    local f = s.f
    local n, me, myRank = math.min(#list, f:Opt("max")), nil, nil
    for i, e in ipairs(list) do if e.me then me, myRank = e, i end end
    local pull = PullPoint(me)
    local scale = math.max(100, pull or 0, not hidden and list[1] and list[1].raw or 0)
    for i = 1, n do
        local e, rank = list[i], i
        if i == n and myRank and myRank > n then e, rank = me, myRank end      -- you're always there
        DrawRow(f, s:Row(i), e, rank, scale)
    end
    s:Fit(n)
    if n == 0 then return end
    s.title:SetText(mobName)
    local text, r, g, b = Status(list, hidden)
    s.status:SetText(text)
    s.status:SetTextColor(r, g, b)
    local line = f:Opt("line") and pull and not hidden
    s.line:SetShown(line and true or false)
    if line then
        local h, icon = f:Opt("height"), f:Opt("icons") and f:Opt("height") or 1
        s.line:ClearAllPoints()
        s.line:SetPoint("TOPLEFT", s.rows[1], "TOPLEFT", icon + (f:Opt("width") - icon - 1) * pull / scale - 1, 0)
        s.line:SetSize(2, n * (h + GAP) - GAP)
    end
end

local SAMPLE = {
    { unit = "a", name = "Bram", color = { 0.78, 0.61, 0.43 }, class = "WARRIOR", on = true, tanking = true, scaled = 100, raw = 100, value = 1240000 },
    { unit = "b", name = "Cora", color = { 0.41, 0.8, 0.94 }, class = "MAGE", on = true, scaled = 71, raw = 92, value = 1141000 },
    { unit = "c", name = "You", me = true, color = { 1, 0.96, 0.41 }, class = "ROGUE", on = true, scaled = 62, raw = 68, value = 843000 },
    { unit = "e", name = "Tavik", color = { 0.67, 0.83, 0.45 }, class = "HUNTER", on = true, scaled = 44, raw = 57, value = 707000 },
    { unit = "d", name = "Rex", pet = true, on = true, scaled = 21, raw = 23, value = 285000 },
    { unit = "f", name = "Wren", color = { 1, 1, 1 }, class = "PRIEST", on = true, scaled = 13, raw = 17, value = 211000 },
}

local function Blocked(f)
    if not H.Where(f) then return true end
    return not (f:Opt("solo") or IsInGroup() or Ask(UnitExists, "pet"))
end

local function Meter(f, token, key, label, default, stage)
    local s
    s = H.Stack(f, key, {
        label = label, default = default,
        active = function() return f.active and (token == "target" or f:Opt("focus")) end,
        extra = function()
            local h = f:Opt("height")
            return f:Opt("title") and h or 0, f:Opt("status") and h or 0
        end,
        row = function(r)
            if not r.mark then
                r.mark = r.sb:CreateTexture(nil, "OVERLAY")
                r.mark:SetPoint("TOPLEFT")
                r.mark:SetPoint("BOTTOMLEFT")
                r.mark:SetWidth(3)
            end
            r.mark:SetColorTexture(1, 1, 1, 0.9)
        end,
        style = function(self, look)
            local h = f:Opt("height")
            for _, k in ipairs({ "title", "status" }) do
                local fs = self[k]
                D.SetFont(fs, look, math.max(9, math.min(16, h - 6)))
                fs:SetHeight(h)
                fs:SetWidth(f:Opt("width") - 4)
                fs:SetShown(f:Opt(k))
            end
            self.line:SetColorTexture(1, 0.25, 0.2, 0.9)
        end,
        draw = function(self)
            self.live = false
            if (token == "focus" and not f:Opt("focus")) or Blocked(f) then return self:Fit(0) end
            local mob = Mob(token)
            if not mob then return self:Fit(0) end
            local list, hidden = Collect(self, mob)
            self.live = #list > 0
            Draw(self, list, hidden, f:Opt("title") and H.Name(mob) or nil)
        end,
        sample = function(self)
            if token == "focus" and not f:Opt("focus") then return self:Fit(0) end
            local list = {}
            for _, e in ipairs(SAMPLE) do if not e.pet or f:Opt("pets") then list[#list + 1] = e end end
            Draw(self, list, false, token == "focus" and "Your focus" or "Your target")
        end,
    }, stage)
    s.list = {}
    s.entries = setmetatable({}, { __index = function(t, unit) local e = { unit = unit }; t[unit] = e; return e end })
    s.over = CreateFrame("Frame", nil, s.panel)
    s.over:SetAllPoints()
    s.over:SetFrameLevel(s.panel:GetFrameLevel() + 10)
    s.line = s.over:CreateTexture(nil, "OVERLAY")
    for _, k in ipairs({ "title", "status" }) do
        s[k] = s.over:CreateFontString(nil, "OVERLAY")
        s[k]:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
        s[k]:SetJustifyH("LEFT")
        s[k]:SetWordWrap(false)
        s[k]:SetPoint(k == "title" and "TOPLEFT" or "BOTTOMLEFT", PAD + 4, k == "title" and -PAD or PAD)
    end
    return s
end

---------------------------------------------------------------------------
-- The meter
---------------------------------------------------------------------------
-- Looks four times a second while there's a list to show, and stops soon after.
local TICK, IDLE = 0.25, 8

local function Tick(f)
    local live = false
    for _, s in ipairs(f.meters) do
        s:Update()
        live = live or s.live
    end
    f.idle = live and 0 or f.idle + 1
    if f.idle > IDLE and f.ticker then
        f.ticker:Cancel()
        f.ticker = nil
    end
end
local function Wake(f)
    f.idle = 0
    if not f.ticker then f.ticker = f:Every(TICK, Tick) end
end
local function Now(f) Wake(f); Tick(f) end
local function NewGroup(f) Roster(f); Wake(f) end

CF:NewFeature("hud", {
    key = "threat", label = "Threat Meter", page = "threat",
    tip = "Who the mob you're fighting is after, and how close the others are to pulling it. With a friend targeted, it's about what they fight. "
        .. "The game can hide threat in some fights: the bars still move then, but can't be sorted.",
    options = H.StackOptions({
        { key = "focus", label = "A second meter for your focus", default = false },
        { key = "solo", label = "Also when you're alone", chip = "Alone", default = false, tip = "Off, it shows in a group or with a pet." },
        { key = "pets", label = "Include pets", default = true },
        { key = "percent", label = "Percent of", kind = "choice", default = "pull",
            choices = { { "pull", "What pulls the mob" }, { "tank", "The tank's threat" } },
            tip = "You pull at 110% of the tank's threat up close, and at 130% from a distance." },
        { key = "amount", label = "Show threat as a number too", default = false },
        { key = "title", label = "Show the mob's name", default = true },
        { key = "status", label = "Line with the room you have left", default = true },
        { key = "line", label = "Line where you'd pull", default = true },
        { key = "rank", label = "Number the rows", default = false },
        { key = "icons", label = "Class icons", default = false },
        { key = "mark", label = "Mark your row", default = true },
        { key = "mineOn", label = "Your own color", default = false },
        { key = "mineColor", label = "Your color", kind = "color", default = { 0.95, 0.85, 0.3 }, when = function(f) return f:Opt("mineOn") end },
        { key = "tankOn", label = "Color whoever has the mob", default = false },
        { key = "tankColor", label = "Their color", kind = "color", default = { 0.75, 0.2, 0.2 }, when = function(f) return f:Opt("tankOn") end },
    }, { max = 8, width = 200 }),
    events = {
        PLAYER_TARGET_CHANGED = Now,
        PLAYER_FOCUS_CHANGED = Now,
        UNIT_THREAT_LIST_UPDATE = Wake,
        PLAYER_REGEN_DISABLED = Wake,
        GROUP_ROSTER_UPDATE = NewGroup,
        PLAYER_ENTERING_WORLD = NewGroup,
        UNIT_NAME_UPDATE = NewGroup,
        UNIT_PET = NewGroup,
    },
    Enable = function(f)
        f.ticker, f.idle = nil, 0
        Roster(f)
        if not f.meters then
            f.meters = {
                Meter(f, "target", "hud.threat", "Threat", { "BOTTOMRIGHT", "BOTTOMRIGHT", -320, 220 }),
                Meter(f, "focus", "hud.threatFocus", "Threat: focus", { "BOTTOMRIGHT", "BOTTOMRIGHT", -540, 220 }),
            }
        end
        for _, s in ipairs(f.meters) do s:Style() end
        Wake(f)
    end,
    Changed = function(f)
        Roster(f)
        for _, s in ipairs(f.meters) do s:Style() end
        Wake(f)
    end,
    Sample = function(f, stage) return Meter(f, "target", nil, nil, nil, stage) end,
    Disable = function(f)
        f.ticker = nil
        for _, s in ipairs(f.meters or {}) do s.preview = false; s:Fit(0) end
    end,
})

---------------------------------------------------------------------------
-- Warning sound
---------------------------------------------------------------------------
-- Once per climb: it's ready again after dropping well below the mark, on another
-- mob, or after the fight. Hidden threat never sounds.
local BELOW, APART = 10, 3

local function Ping()
    if PlaySound then PlaySound(SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
end

local me = { unit = "player" }
local function Check(f)
    f.soon = nil
    if not (IsInGroup() or Ask(UnitExists, "pet")) then return end
    for _, token in ipairs({ "target", "focus" }) do
        local mob = (token == "target" or f:Opt("focus")) and Mob(token)
        if mob and Read(me, mob).on and not me.hidden then
            local at = f:Opt("at")
            if me.scaled < at - BELOW then
                f.told[token] = nil
            elseif me.scaled >= at and not f.told[token] and not (f:Opt("skipTank") and (me.tanking or H.IsTank())) then
                f.told[token] = true
                local now = GetTime()
                if now - (f.last or 0) >= APART then
                    f.last = now
                    Ping()
                    if f:Opt("text") then
                        CF.Alerts.Show({ key = "threat", text = me.tanking and "It's on you!" or ("High threat: %d%%"):format(me.scaled),
                            color = { 1, 0.4, 0.3 }, seconds = 2 })
                    end
                end
            end
        end
    end
end
local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.15, Check)
end

CF:NewFeature("hud", {
    key = "threatSound", label = "Warning Sound", page = "threat",
    tip = "A sound when you're about to pull the mob off the tank, in a group or with a pet. 100% is where it turns to you. "
        .. "When the game hides your threat it stays quiet, so no sound doesn't always mean you're safe.",
    options = {
        { key = "at", label = "Warn at, %", kind = "stepper", min = 50, max = 100, step = 5, big = 10, default = 85 },
        { key = "skipTank", label = "Not while tanking", default = true,
            tip = "Quiet when you have the tank role, are in a tanking stance or form, or already have the mob." },
        { key = "focus", label = "Also for your focus", default = false },
        { key = "text", label = "Show a message too", default = false },
        { key = "test", label = "Play it", kind = "button", width = 80, click = Ping },
    },
    events = {
        UNIT_THREAT_LIST_UPDATE = Soon,
        PLAYER_TARGET_CHANGED = function(f) f.told.target = nil; Soon(f) end,
        PLAYER_FOCUS_CHANGED = function(f) f.told.focus = nil; Soon(f) end,
        PLAYER_REGEN_ENABLED = function(f) wipe(f.told) end,
    },
    Enable = function(f) f.told, f.soon, f.last = {}, nil, nil end,
})
