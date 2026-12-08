-- Shaman: totem range.
--
-- A movable frame with one row per totem you have down: how far you are from
-- it, a bar that empties as you walk out of its range (green, then yellow,
-- then red), an arrow pointing at it and the time it has left.
--
-- The game doesn't say where a totem is, so its position is where you stood
-- when it went down, read with UnitPosition. Positions are kept in
-- ConvrgeForeverCharDB.class.totems.placed[slot] with the totem's start time,
-- so they survive a /reload.
--
-- GetTotemInfo returns secret values while combat (or encounter, PvP)
-- restrictions are on. Then totems are tracked from your own casts
-- (UNIT_SPELLCAST_SUCCEEDED for the player isn't secret): the slot comes from
-- TOTEMS or from what was learned out of combat (ConvrgeForeverDB.class.totems.
-- learned[spellID] = { slot, dur }), and a PLAYER_TOTEM_UPDATE for a slot you
-- didn't just cast into means that totem died. Out of combat GetTotemInfo is
-- read again and wins.
--
-- UnitPosition and GetPlayerFacing return nothing inside dungeons and raids
-- (and may return secret values): then a buff totem's row falls back to
-- whether its buff is on you, read only out of combat, and shows "?" otherwise.
--
-- Ranges are Classic values, unverified on WoW Forever: edit TOTEMS below.

local _, CF = ...
local W = CF.W
local C, GREEN, YELLOW, RED, GREY = W.C, W.GREEN, W.YELLOW, W.RED, W.GREY

local IsSecret = issecretvalue or function() return false end
local sqrt, atan2, floor, format = math.sqrt, math.atan2 or math.atan, math.floor, string.format

---------------------------------------------------------------------------
-- Data: totem name (without "Totem" and rank) -> range in yards and kind.
--   party  buffs or protects your group within range: the bar warns when you leave it
--   enemy  hits enemies around it: the distance is shown, but never as a warning
-- slot = its element (1 Fire, 2 Earth, 3 Water, 4 Air), for totems cast in combat.
-- buff = the aura it puts on you, used when your position can't be read.
---------------------------------------------------------------------------
local TOTEMS = {
    ["Strength of Earth"] = { slot = 2, range = 20, kind = "party", buff = "Strength of Earth" },
    ["Stoneskin"]         = { slot = 2, range = 20, kind = "party", buff = "Stoneskin" },
    ["Tremor"]            = { slot = 2, range = 30, kind = "party" },
    ["Earthbind"]         = { slot = 2, range = 10, kind = "enemy" },
    ["Stoneclaw"]         = { slot = 2, range = 8,  kind = "enemy" },

    ["Searing"]           = { slot = 1, range = 20, kind = "enemy" },
    ["Magma"]             = { slot = 1, range = 8,  kind = "enemy" },
    ["Fire Nova"]         = { slot = 1, range = 10, kind = "enemy" },
    ["Flametongue"]       = { slot = 1, range = 20, kind = "party" },
    ["Frost Resistance"]  = { slot = 1, range = 20, kind = "party", buff = "Frost Resistance" },

    ["Healing Stream"]    = { slot = 3, range = 20, kind = "party", buff = "Healing Stream" },
    ["Mana Spring"]       = { slot = 3, range = 20, kind = "party", buff = "Mana Spring" },
    ["Mana Tide"]         = { slot = 3, range = 20, kind = "party", buff = "Mana Tide" },
    ["Poison Cleansing"]  = { slot = 3, range = 20, kind = "party" },
    ["Disease Cleansing"] = { slot = 3, range = 20, kind = "party" },
    ["Fire Resistance"]   = { slot = 3, range = 20, kind = "party", buff = "Fire Resistance" },

    ["Windfury"]          = { slot = 4, range = 20, kind = "party" },
    ["Grace of Air"]      = { slot = 4, range = 20, kind = "party", buff = "Grace of Air" },
    ["Grounding"]         = { slot = 4, range = 20, kind = "party" },
    ["Nature Resistance"] = { slot = 4, range = 20, kind = "party", buff = "Nature Resistance" },
    ["Windwall"]          = { slot = 4, range = 20, kind = "party", buff = "Windwall" },
    ["Tranquil Air"]      = { slot = 4, range = 20, kind = "party", buff = "Tranquil Air" },
    ["Sentry"]            = { slot = 4, kind = "enemy" },
}
local DEFAULT_TOTEM = { range = 20, kind = "party", guessed = true }   -- a totem not listed above

-- GetTotemInfo slots in Classic order.
local SLOTS = 4
local ELEMENT = {
    { "Fire",  1.00, 0.45, 0.20 },
    { "Earth", 0.70, 0.50, 0.28 },
    { "Water", 0.30, 0.62, 1.00 },
    { "Air",   0.72, 0.86, 1.00 },
}
local COLOR = {
    green  = { 0.30, 0.85, 0.35 },
    yellow = { 1.00, 0.80, 0.20 },
    red    = { 0.95, 0.25, 0.25 },
    grey   = { 0.45, 0.45, 0.45 },
}

-- "Strength of Earth Totem IV" -> "Strength of Earth"
local function BaseName(name)
    name = name:gsub("%s+[IVXL]+$", ""):gsub("%s+Totem$", "")
    return name
end

local F = {
    key = "totems",
    label = "Totems",
    summary = "totem range",
    live = true,
    defaults = {
        show = true,        -- the on-screen frame
        point = nil,        -- { point, relPoint, x, y }
        width = 190,
        rowHeight = 20,
        arrow = true,
        timer = true,
        sound = false,      -- when you walk out of a buff totem's range
        learned = {},       -- [spellID] = { slot, dur }: from GetTotemInfo out of combat, for casts in combat
    },
    charDefaults = {
        placed = {},        -- [slot] = { start, a, b, inst }
    },
}

local db, char
local unlocked = false

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function PlayerPos()
    if not UnitPosition then return end
    local a, b, _, inst = UnitPosition("player")
    if a == nil or b == nil or IsSecret(a) or IsSecret(b) or IsSecret(inst) then return end
    return a, b, inst
end

local function Facing()
    if not GetPlayerFacing then return end
    local f = GetPlayerFacing()
    if f == nil or IsSecret(f) then return end
    return f
end

-- Same rule as Consumables: buffs only out of combat with no addon restriction active.
local function AurasReadable()
    if InCombatLockdown() then return false end
    local RA = C_RestrictedActions
    if RA and RA.GetAddOnRestrictionState and Enum.AddOnRestrictionType then
        local inactive = Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive or 0
        for _, t in pairs(Enum.AddOnRestrictionType) do
            if t ~= Enum.AddOnRestrictionType.Chat then
                local ok, state = pcall(RA.GetAddOnRestrictionState, t)
                if ok and state ~= inactive then return false end
            end
        end
    end
    return true
end

-- true / false, or nil when it can't be told
local function HasBuff(name)
    if not name or not AurasReadable() then return nil end
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
    if not get then return nil end
    local ok, aura = pcall(get, "player", name, "HELPFUL")
    if not ok then return nil end
    if aura ~= nil and IsSecret(aura) then return nil end
    return aura ~= nil
end

-- What's in each slot, as far as we know:
-- [slot] = { slot, name, base, icon, start, expires, info, castAt }
local live = {}

-- A totem counts as freshly placed (so your position is its position) this long after it went down.
local FRESH = 1.5

-- "ok", totem | "none" | "secret" (can't be read right now)
local function ReadSlot(slot)
    local have, name, start, duration, icon, _, spellID = GetTotemInfo(slot)
    if IsSecret(have) or IsSecret(name) or IsSecret(start) or IsSecret(duration) or IsSecret(icon) then
        return "secret"
    end
    if have == nil and not AurasReadable() then return "secret" end
    if not have or not name or name == "" then return "none" end
    local base = BaseName(name)
    if spellID ~= nil and not IsSecret(spellID) and spellID > 0 then
        db.learned[spellID] = { slot = slot, dur = duration }
    end
    return "ok", {
        slot = slot, name = name, base = base, icon = icon, start = start,
        expires = (duration and duration > 0) and (start + duration) or nil,
        info = TOTEMS[base] or DEFAULT_TOTEM,
    }
end

-- Where a totem that just went down is: where you are now, if it's fresh.
local function Place(slot, start)
    local p = char.placed[slot]
    if p and math.abs(p.start - start) < FRESH then
        p.start = start          -- the same totem, seen again (a cast in combat, then GetTotemInfo)
        return
    end
    if GetTime() - start <= FRESH then
        local a, b, inst = PlayerPos()
        char.placed[slot] = { start = start, a = a, b = b, inst = inst }
    else
        char.placed[slot] = { start = start }   -- put down before we saw it (a reload): position unknown
    end
end

-- Reads a slot from the game. Returns false when it can't be read right now.
local function Sync(slot)
    local res, t = ReadSlot(slot)
    if res == "secret" then return false end
    if res == "none" then
        live[slot], char.placed[slot] = nil, nil
    else
        Place(slot, t.start)
        live[slot] = t
    end
    return true
end

-- One of your spells went off: if it's a totem, that's its slot now.
local function OnCast(spellID)
    if spellID == nil or IsSecret(spellID) then return end
    local learned = db.learned[spellID]
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
    if name == nil or IsSecret(name) then return end
    local base = BaseName(name)
    local info = TOTEMS[base]
    local slot = (learned and learned.slot) or (info and info.slot)
    if not slot or not (learned or name:find("Totem")) then return end
    local now = GetTime()
    local dur = learned and learned.dur
    local icon = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(spellID)
    if IsSecret(icon) then icon = nil end
    live[slot] = {
        slot = slot, name = name, base = base, icon = icon, start = now, castAt = now,
        expires = (dur and dur > 0) and (now + dur) or nil,
        info = info or DEFAULT_TOTEM,
    }
    Place(slot, now)
end

local function OnTotemUpdate(slot)
    if slot == nil or IsSecret(slot) or slot < 1 or slot > SLOTS then return end
    if Sync(slot) then return end
    -- Can't read it: unless you just cast into this slot, the totem there is gone.
    local t = live[slot]
    if t and t.castAt and GetTime() - t.castAt < 1 then return end
    live[slot], char.placed[slot] = nil, nil
end

-- Every tick: read what can be read, and let tracked totems run out.
local function SyncAll()
    local now = GetTime()
    for slot = 1, SLOTS do
        if not Sync(slot) then
            local t = live[slot]
            if t and t.expires and now > t.expires + 0.5 then live[slot], char.placed[slot] = nil, nil end
        end
    end
end

-- Everything a row needs: distance, state and fill.
--   state: "in" | "near" | "out" | "enemy" | "unknown"
local function Measure(t)
    local p = char.placed[t.slot]
    local info = t.info
    local m = { dist = nil, state = "unknown", fill = 0 }
    if p and math.abs(p.start - t.start) < FRESH and p.a then
        local a, b, inst = PlayerPos()
        if a and inst == p.inst then
            local da, db_ = p.a - a, p.b - b
            m.dist = sqrt(da * da + db_ * db_)
            -- Bearing counter-clockwise from north, the same way GetPlayerFacing counts.
            local facing = Facing()
            if facing and m.dist > 1 then m.angle = atan2(db_, da) - facing end
        elseif a then
            m.state = "out"    -- you changed instance or continent
            return m
        end
    end
    local range = info.range
    if m.dist and range then
        m.fill = math.max(0, math.min(1, 1 - m.dist / range))
        if info.kind == "enemy" then
            m.state = "enemy"
        elseif m.dist > range then
            m.state, m.fill = "out", 1
        elseif m.dist > range * 0.75 then
            m.state = "near"
        else
            m.state = "in"
        end
    elseif m.dist then
        m.state = "enemy"
    elseif info.buff then
        local on = HasBuff(info.buff)
        if on ~= nil then m.state, m.fill, m.byBuff = on and "in" or "out", 1, true end
    end
    return m
end

local function FormatTime(s)
    if s >= 60 then return format("%d:%02d", floor(s / 60), floor(s % 60)) end
    return format("%d", floor(s))
end

---------------------------------------------------------------------------
-- The frame
---------------------------------------------------------------------------
local frame = CreateFrame("Frame", "ConvrgeTotemRange", UIParent, "BackdropTemplate")
frame:SetSize(190, 20)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:RegisterForDrag("LeftButton")
frame:SetFrameStrata("MEDIUM")
frame:Hide()
frame:SetScript("OnDragStart", function(self) if unlocked then self:StartMoving() end end)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    db.point = { p, rp, x, y }
end)
frame.title = frame:CreateFontString(nil, "OVERLAY")
frame.title:SetPoint("BOTTOM", frame, "TOP", 0, 3)

local rows = {}
local lastState = {}   -- [slot] = state, for the out-of-range sound

local function Font(fs, size)
    local path, flags = W.FontPath()
    fs:SetFont(path or STANDARD_TEXT_FONT, size, flags or "")
    if not fs:GetFont() then fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "") end
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetTextColor(1, 1, 1)
end

local function NewRow(i)
    local r = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.sb = CreateFrame("StatusBar", nil, r)
    r.sb:SetStatusBarTexture(W.WHITE)
    r.sb:SetMinMaxValues(0, 1)
    r.label = r.sb:CreateFontString(nil, "OVERLAY")
    r.label:SetPoint("LEFT", 4, 0)
    r.label:SetJustifyH("LEFT")
    r.label:SetWordWrap(false)
    r.value = r.sb:CreateFontString(nil, "OVERLAY")
    r.value:SetPoint("RIGHT", -4, 0)
    r.value:SetJustifyH("RIGHT")
    r.label:SetPoint("RIGHT", r.value, "LEFT", -4, 0)
    r.arrow = r:CreateTexture(nil, "OVERLAY")
    r.arrow:SetTexture("Interface\\Minimap\\MinimapArrow")
    rows[i] = r
    return r
end

local function Style()
    local h = db.rowHeight
    local size = math.max(9, math.min(15, h - 7))
    frame:SetWidth(db.width)
    Font(frame.title, 10)
    for i = 1, SLOTS do
        local r = rows[i] or NewRow(i)
        r:SetSize(db.width, h)
        W.Flat(r, 0.04, 0.04, 0.04, 0.75, 0, 0, 0, 1)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("TOPLEFT", 1, -1)
        r.icon:SetSize(h - 2, h - 2)
        r.arrow:ClearAllPoints()
        r.arrow:SetPoint("TOPRIGHT", -1, -1)
        r.arrow:SetSize(h - 2, h - 2)
        r.arrow:SetShown(db.arrow)
        r.sb:ClearAllPoints()
        r.sb:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 1, 0)
        if db.arrow then
            r.sb:SetPoint("BOTTOMRIGHT", r.arrow, "BOTTOMLEFT", -1, 0)
        else
            r.sb:SetPoint("BOTTOMRIGHT", -1, 1)
        end
        Font(r.label, size)
        Font(r.value, size)
    end
    if db.point then
        frame:ClearAllPoints()
        frame:SetPoint(db.point[1], UIParent, db.point[2], db.point[3], db.point[4])
    end
end

local PREVIEW = {
    { "Searing Totem", 135825, 7 }, { "Strength of Earth Totem", 136023, 14 },
    { "Mana Spring Totem", 136053, 18 }, { "Grace of Air Totem", 136046, 26 },
}

local function Paint(r, t, m, now)
    local e = ELEMENT[t.slot]
    r.icon:SetTexture(t.icon or 134400)
    r.label:SetText(t.base)

    local col
    if m.state == "in" then col = COLOR.green
    elseif m.state == "near" then col = COLOR.yellow
    elseif m.state == "out" then col = COLOR.red
    elseif m.state == "enemy" then col = { e[2], e[3], e[4] }
    else col = COLOR.grey end
    r.sb:SetStatusBarColor(col[1], col[2], col[3], m.state == "out" and 0.55 or 0.9)
    r.sb:SetValue(m.fill)

    local text
    if m.dist then
        text = format("%d yd", floor(m.dist + 0.5))
    elseif m.byBuff then
        text = (m.state == "in") and "in range" or "out"
    elseif m.state == "out" then
        text = "far"
    else
        text = "?"
    end
    if db.timer and t.expires then
        local left = t.expires - now
        if left > 0 then text = text .. "  " .. FormatTime(left) end
    end
    r.value:SetText(text)

    if db.arrow and m.angle then
        r.arrow:SetRotation(m.angle)
        r.arrow:SetVertexColor(col[1], col[2], col[3])
        r.arrow:Show()
    else
        r.arrow:Hide()
    end
end

local function Update()
    if not db then return end
    local now = GetTime()
    local shown = 0
    local h = db.rowHeight

    if unlocked then
        for i = 1, SLOTS do
            local pv = PREVIEW[i]
            local t = { slot = i, base = BaseName(pv[1]), icon = pv[2], expires = now + 90 + i * 15,
                info = TOTEMS[BaseName(pv[1])] }
            local range = t.info.range
            local m = { dist = pv[3], angle = i * 1.3, fill = math.max(0, 1 - pv[3] / range) }
            m.state = t.info.kind == "enemy" and "enemy" or (pv[3] > range and "out")
                or (pv[3] > range * 0.75 and "near") or "in"
            if m.state == "out" then m.fill = 1 end
            Paint(rows[i], t, m, now)
            rows[i]:ClearAllPoints()
            rows[i]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -(i - 1) * (h + 2))
            rows[i]:Show()
        end
        frame:SetHeight(SLOTS * (h + 2))
        frame:Show()
        return
    end

    SyncAll()
    for i = 1, SLOTS do
        local t = db.show and live[i]
        local r = rows[i]
        if t then
            local m = Measure(t)
            Paint(r, t, m, now)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -shown * (h + 2))
            r:Show()
            shown = shown + 1
            if db.sound and t.info.kind == "party" and m.state == "out" and lastState[i]
                and lastState[i] ~= "out" and lastState[i] ~= "unknown" then
                PlaySound(SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master")
            end
            lastState[i] = m.state
        else
            r:Hide()
            lastState[i] = nil
        end
    end
    frame:SetHeight(math.max(1, shown * (h + 2)))
    frame:SetShown(shown > 0)
end

local function SetUnlocked(v)
    unlocked = v
    frame:EnableMouse(v)
    frame.title:SetText(v and "Totem range: drag to move" or "")
    Update()
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
function F:OnLogin()
    db, char = self.db, self.char
    char.placed = char.placed or {}
    db.learned = db.learned or {}
    Style()
    SetUnlocked(false)

    SyncAll()

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("PLAYER_TOTEM_UPDATE")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    ev:SetScript("OnEvent", function(_, event, arg1, _, spellID)
        if event == "PLAYER_TOTEM_UPDATE" then
            OnTotemUpdate(arg1)
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            OnCast(spellID)
        end
        Update()
    end)
    W.OnSkinChanged(Style)

    local elapsed = 0
    ev:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 0.1 then return end
        elapsed = 0
        if frame:IsShown() or unlocked then Update() end
    end)
end

function F:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "unlock" or msg == "lock" then
        SetUnlocked(msg == "unlock")
    elseif msg == "reset" then
        db.point = nil
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    else
        CF.Open("class", "totems")
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
function F.build(p)
    local function restyle() Style(); Update(); CF.RefreshCurrent() end
    p.items = {}
    local function Add(w, x, y) w:SetPoint("TOPLEFT", x, y); p.items[#p.items + 1] = w; return w end

    W.Header(p, "Totem range"):SetPoint("TOPLEFT", 0, 0)
    Add(W.Check(p, "Show how far you are from your totems", function() return db.show end,
        function(v) db.show = v end,
        "A small frame with a row per totem you have down. It hides when you have none.", restyle), 0, -24)
    Add(W.Check(p, "Arrow pointing at each totem", function() return db.arrow end,
        function(v) db.arrow = v end, nil, restyle), 0, -48)
    Add(W.Check(p, "Show the time each totem has left", function() return db.timer end,
        function(v) db.timer = v end, nil, restyle), 0, -72)
    Add(W.Check(p, "Sound when you walk out of a buff totem's range", function() return db.sound end,
        function(v) db.sound = v end, nil, restyle), 0, -96)
    Add(W.Stepper(p, "Width", 120, 400, 5, 25, function() return db.width end,
        function(v) db.width = v end, restyle), 0, -126)
    Add(W.Stepper(p, "Row height", 14, 36, 1, 4, function() return db.rowHeight end,
        function(v) db.rowHeight = v end, restyle), 0, -152)

    p.move = W.Button(p, "Unlock to move", 130, 24, function()
        SetUnlocked(not unlocked)
        CF.RefreshCurrent()
    end)
    p.move:SetPoint("TOPLEFT", 0, -186)
    local reset = W.Button(p, "Reset position", 120, 24, function() F:slash("reset") end)
    reset:SetPoint("LEFT", p.move, "RIGHT", 8, 0)

    W.Header(p, "Your totems"):SetPoint("TOPLEFT", 0, -226)
    p.lines = {}
    for i = 1, SLOTS do
        local fs = W.Text(p, 12)
        fs:SetPoint("TOPLEFT", 0, -230 - i * 20)
        fs:SetPoint("TOPRIGHT", -10, -230 - i * 20)
        p.lines[i] = fs
    end

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 340, nil, 10)
    p.note:SetText("A totem's position is where you stood when you put it down, so the distance is measured "
        .. "from there. The bar empties as you walk away: green inside the totem's range, yellow near the edge, "
        .. "red outside it. Totems that hit enemies (Searing, Magma, Earthbind...) show the distance in their "
        .. "element's color instead. In combat the game hides your totems from addons, so they're followed from "
        .. "your own totem casts; a totem you haven't put down out of combat before shows no timer until you do. "
        .. "In dungeons and raids the game hides your position: buff totems then show "
        .. "whether their buff is on you (out of combat only) and the rest show \"?\". "
        .. "Ranges are Classic's and may differ on WoW Forever. /cf class totems unlock | lock | reset")
end

function F.refresh(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    p.move.text:SetText(unlocked and "Lock" or "Unlock to move")
    for i = 1, SLOTS do
        local t = live[i]
        local e = ELEMENT[i]
        local label = C(GREY, e[1] .. ": ")
        if not t then
            p.lines[i]:SetText(label .. C(GREY, "none"))
        else
            local m = Measure(t)
            local range = t.info.range and (t.info.range .. " yd range" .. (t.info.guessed and ", guessed" or "")) or "no range"
            local where
            if m.dist then
                local hex = (m.state == "out" and RED) or (m.state == "near" and YELLOW) or (m.state == "in" and GREEN) or "ffffff"
                where = C(hex, format("%d yd away", floor(m.dist + 0.5)))
            elseif m.byBuff then
                where = m.state == "in" and C(GREEN, "buff on you") or C(RED, "buff not on you")
            elseif m.state == "out" then
                where = C(RED, "in another zone")
            else
                where = C(GREY, "position unknown")
            end
            p.lines[i]:SetText(label .. t.base .. "   " .. where .. C(GREY, "   (" .. range .. ")"))
        end
    end
end

CF.Class.Add("SHAMAN", F)
