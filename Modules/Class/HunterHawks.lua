-- Hunter: Summon Hawk timers.
--
-- Summon Hawk (spell 1293241, a WoW Forever talent) sends a hawk at your
-- target for 18 seconds, two at most. It puts no buff on you and no debuff
-- on the target: the hawk sits in one of your totem slots instead, like a
-- shaman's totem. GetTotemInfo(slot) then says "Hawk", its start time, 18 s
-- and the summon's spell ID (1312637); on the first test the two hawks used
-- slots 2 and 3.
--
-- GetTotemInfo can be secret while combat (or encounter, PvP) restrictions
-- are on, as for shaman totems. Then hawks are followed from your own casts
-- (UNIT_SPELLCAST_SUCCEEDED for the player isn't secret): a cast starts an
-- 18 s timer (a third one replaces the oldest), the next PLAYER_TOTEM_UPDATE
-- tells which slot it went to, and a later update for that slot means that
-- hawk is gone (it died or ran out). Out of combat the slots are read every
-- tick and win. Slots seen holding a hawk are remembered
-- (ConvrgeForeverDB.class.hawks.slots) so updates for other slots are ignored.

local _, CF = ...
local W = CF.W
local C, GREEN, YELLOW, GREY = W.C, W.GREEN, W.YELLOW, W.GREY

local IsSecret = CF.IsSecret
local floor, format = math.floor, string.format

local CAST = 1293241        -- Summon Hawk, the spell you cast
local SUMMON = 1312637      -- the hawk in the totem slot
local HAWK = "Hawk"         -- its name there
local DURATION = 18
local MAX_HAWKS = 2
local SLOTS = MAX_TOTEMS or 5
local ICON = 132158         -- what GetTotemInfo gave for the hawk
local BIND = 1              -- seconds after a cast in which a slot update is that hawk's

local F = {
    key = "hawks",
    label = "Hawks",
    summary = "Summon Hawk timers",
    live = true,
    defaults = {
        show = true,
        point = nil,        -- { point, relPoint, x, y }
        width = 160,
        rowHeight = 18,
        tenths = true,      -- tenths of a second under 5 s
        sound = false,      -- when a hawk ends
        color = { 0.85, 0.65, 0.35 },
        dur = DURATION,     -- learned from GetTotemInfo
        slots = {},         -- [slot] = true: slots seen holding a hawk
    },
}

local db
local unlocked = false

-- Hawks out now, oldest first: { start, expires, slot?, castAt?, game? }
local hawks = {}
local source = "none"   -- "game" when the slots were readable at the last look, else "casts"

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function Plain(v) return v ~= nil and not IsSecret(v) end

local function SpellName(id)
    local get = C_Spell and C_Spell.GetSpellName
    local n = get and get(id)
    if Plain(n) then return n end
end

local function IsHawk(name, spellID)
    if spellID == SUMMON then return true end
    return name == HAWK or (name ~= nil and name == SpellName(SUMMON))
end

-- The hawks in your totem slots, or nil when the slots can't be read.
local function ReadSlots()
    if not GetTotemInfo then return nil end
    local found = {}
    for slot = 1, SLOTS do
        local have, name, start, duration, icon, _, spellID = GetTotemInfo(slot)
        if IsSecret(have) or IsSecret(name) or IsSecret(start) or IsSecret(duration) or IsSecret(spellID) then
            return nil
        end
        if have and IsHawk(name, spellID) and start and duration and duration > 0 then
            found[#found + 1] = { slot = slot, start = start, expires = start + duration, icon = icon, game = true }
            db.dur = duration
            db.slots[slot] = true
        end
    end
    table.sort(found, function(a, b) return a.start < b.start end)
    return found
end

-- Reads the slots. Returns false when they can't be read right now.
local function Sync()
    local found = ReadSlots()
    if not found then
        source = "casts"
        return false
    end
    source = "game"
    -- A hawk you just cast may not be in a slot yet: keep it a moment.
    local now = GetTime()
    for _, h in ipairs(hawks) do
        if h.castAt and not h.slot and now - h.castAt < BIND and #found < MAX_HAWKS then
            local seen = false
            for _, g in ipairs(found) do
                if math.abs(g.start - h.start) < BIND then seen = true end
            end
            if not seen then found[#found + 1] = h end
        end
    end
    hawks = found
    return true
end

local function Remove(i)
    table.remove(hawks, i)
end

local function OnCast(spellID)
    if not Plain(spellID) then return end
    if spellID ~= CAST and SpellName(spellID) ~= (SpellName(CAST) or "Summon Hawk") then return end
    local now = GetTime()
    hawks[#hawks + 1] = { start = now, expires = now + (db.dur or DURATION), castAt = now }
    while #hawks > MAX_HAWKS do Remove(1) end
end

local function KnownSlot(slot)
    if next(db.slots) == nil then return true end   -- nothing learned yet: any slot may be a hawk's
    return db.slots[slot]
end

local function OnTotemUpdate(slot)
    if not Plain(slot) or slot < 1 or slot > SLOTS then return end
    if Sync() then return end
    local now = GetTime()
    -- Right after a cast, the update is the new hawk taking this slot
    -- (and pushing out whatever hawk was there).
    local newest
    for _, h in ipairs(hawks) do
        if h.castAt and not h.slot and now - h.castAt < BIND then newest = h end
    end
    if newest then
        for i = #hawks, 1, -1 do
            if hawks[i] ~= newest and hawks[i].slot == slot then Remove(i) end
        end
        newest.slot = slot
        db.slots[slot] = true
        return
    end
    -- Otherwise the hawk in this slot is gone (updates for slots that never
    -- held a hawk are something else).
    if not KnownSlot(slot) then return end
    for i = #hawks, 1, -1 do
        if hawks[i].slot == slot then Remove(i) end
    end
end

local lastCount = 0
local function Tick()
    if not Sync() then
        local now = GetTime()
        for i = #hawks, 1, -1 do
            if now > hawks[i].expires + 0.5 then Remove(i) end
        end
    end
    if db.sound and #hawks < lastCount then
        PlaySound(SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3 or 12889, "Master")
    end
    lastCount = #hawks
end

---------------------------------------------------------------------------
-- The frame
---------------------------------------------------------------------------
local frame = CreateFrame("Frame", "ConvrgeHawkTimers", UIParent)
frame:SetSize(160, 18)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, -220)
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
    r.value = r.sb:CreateFontString(nil, "OVERLAY")
    r.value:SetPoint("RIGHT", -4, 0)
    r.value:SetJustifyH("RIGHT")
    rows[i] = r
    return r
end

local function Style()
    if not db then return end
    local h = db.rowHeight
    local size = math.max(9, math.min(15, h - 6))
    frame:SetWidth(db.width)
    Font(frame.title, 10)
    for i = 1, MAX_HAWKS do
        local r = rows[i] or NewRow(i)
        r:SetSize(db.width, h)
        W.Flat(r, 0.04, 0.04, 0.04, 0.75, 0, 0, 0, 1)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("TOPLEFT", 1, -1)
        r.icon:SetSize(h - 2, h - 2)
        r.sb:ClearAllPoints()
        r.sb:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 1, 0)
        r.sb:SetPoint("BOTTOMRIGHT", -1, 1)
        CF.Display.Fill(r.sb, CF.Display.Look())
        local c = db.color
        r.sb:SetStatusBarColor(c[1], c[2], c[3], 0.9)
        Font(r.label, size)
        Font(r.value, size)
    end
    if db.point then
        frame:ClearAllPoints()
        frame:SetPoint(db.point[1], UIParent, db.point[2], db.point[3], db.point[4])
    end
end

local function TimeText(left)
    if db.tenths and left < 5 then return format("%.1f", left) end
    return format("%d", floor(left + 0.999))
end

local function Paint(r, h, now, i)
    local dur = h.expires - h.start
    local left = math.max(0, h.expires - now)
    r.icon:SetTexture(h.icon or ICON)
    r.label:SetText(i == 1 and #hawks > 1 and "Hawk (oldest)" or "Hawk")
    r.value:SetText(TimeText(left))
    r.sb:SetValue(dur > 0 and left / dur or 0)
end

local function Update()
    if not db then return end
    local now = GetTime()
    local h = db.rowHeight
    local list = hawks
    if unlocked then
        list = {}
        for i = 1, MAX_HAWKS do
            list[i] = { start = now - 4 * i, expires = now - 4 * i + (db.dur or DURATION) }
        end
    end
    local shown = 0
    for i = 1, MAX_HAWKS do
        local r = rows[i]
        local hawk = (db.show or unlocked) and list[i]
        if hawk then
            Paint(r, hawk, now, i)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -shown * (h + 2))
            r:Show()
            shown = shown + 1
        else
            r:Hide()
        end
    end
    frame:SetHeight(math.max(1, shown * (h + 2)))
    frame:SetShown(shown > 0)
end

local function SetUnlocked(v)
    unlocked = v
    frame:EnableMouse(v)
    frame.title:SetText(v and "Hawks: drag to move" or "")
    Update()
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
F.settings = { point = "point" }

function F:OnLogin()
    db = self.db
    db.slots = db.slots or {}
    if type(db.color) ~= "table" then db.color = { 0.85, 0.65, 0.35 } end
    Style()
    SetUnlocked(false)
    CF.Layout.Register("class.hawks", {
        frame = frame, label = "Hawk timers", default = { "CENTER", "CENTER", 0, -220 }, edge = "TOP",
        get = function() return db.point end, set = function(pt) db.point = pt end,
        preview = SetUnlocked,
        active = function() return db.show end,
    })
    Sync()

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
        else
            Sync()
        end
        Update()
    end)
    W.OnSkinChanged(Style)

    local elapsed = 0
    ev:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 0.05 then return end
        elapsed = 0
        if #hawks > 0 or frame:IsShown() then
            Tick()
            Update()
        end
    end)
end

function F:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "unlock" or msg == "lock" then
        SetUnlocked(msg == "unlock")
    elseif msg == "reset" then
        db.point = nil
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -220)
    elseif msg == "status" then
        local readable = Sync()
        local slots = {}
        for s in pairs(db.slots) do slots[#slots + 1] = s end
        table.sort(slots)
        CF.Print(format("Summon Hawk: %d out. Totem slots %s. Hawk slots seen: %s. Duration: %s s.",
            #hawks, readable and "readable" or "hidden (following your casts)",
            #slots > 0 and table.concat(slots, ", ") or "none yet", tostring(db.dur)))
    else
        CF.Open("class", "hawks")
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
function F.build(p)
    local function restyle() Style(); Update(); CF.RefreshCurrent() end
    p.items = {}
    local function Add(w, x, y) w:SetPoint("TOPLEFT", x, y); p.items[#p.items + 1] = w; return w end

    W.Header(p, "Summon Hawk"):SetPoint("TOPLEFT", 0, 0)
    Add(W.Check(p, "Show a timer bar for each hawk", function() return db.show end,
        function(v) db.show = v end,
        "A small frame with a bar per hawk you have out (two at most). It hides when you have none.", restyle), 0, -24)
    Add(W.Check(p, "Tenths of a second under 5 seconds", function() return db.tenths end,
        function(v) db.tenths = v end, nil, restyle), 0, -48)
    Add(W.Check(p, "Sound when a hawk ends", function() return db.sound end,
        function(v) db.sound = v end, nil, restyle), 0, -72)
    Add(W.Stepper(p, "Width", 100, 400, 5, 25, function() return db.width end,
        function(v) db.width = v end, restyle), 0, -102)
    Add(W.Stepper(p, "Row height", 12, 36, 1, 4, function() return db.rowHeight end,
        function(v) db.rowHeight = v end, restyle), 0, -128)
    Add(W.Swatch(p, "Bar color", function() return db.color[1], db.color[2], db.color[3] end,
        function(r, g, b) db.color = { r, g, b } end, restyle), 0, -156)

    p.move = W.Button(p, "Unlock to move", 130, 24, function()
        SetUnlocked(not unlocked)
        CF.RefreshCurrent()
    end)
    p.move:SetPoint("TOPLEFT", 0, -188)
    local reset = W.Button(p, "Reset position", 120, 24, function() F:slash("reset") end)
    reset:SetPoint("LEFT", p.move, "RIGHT", 8, 0)

    W.Header(p, "Right now"):SetPoint("TOPLEFT", 0, -228)
    p.now = W.Text(p, 12)
    p.now:SetPoint("TOPLEFT", 0, -252)
    p.now:SetPoint("TOPRIGHT", -10, -252)
    p.how = W.Text(p, 12)
    p.how:SetPoint("TOPLEFT", 0, -272)
    p.how:SetPoint("TOPRIGHT", -10, -272)

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 300, nil, 10)
    p.note:SetText("Summon Hawk puts no buff on you and no debuff on your target: the game keeps each hawk in "
        .. "one of your totem slots, and that's where the timer comes from. In combat the game may hide those "
        .. "slots from addons; the bars then start from your own Summon Hawk casts and end when the game "
        .. "says that slot changed, or after 18 seconds. Only two hawks can be out; a third replaces the "
        .. "oldest. /cf class hawks unlock | lock | reset | status")
end

function F.refresh(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    p.move.text:SetText(unlocked and "Lock" or "Unlock to move")
    Tick()
    local now = GetTime()
    if #hawks == 0 then
        p.now:SetText(C(GREY, "Hawks out: ") .. C(GREY, "none"))
    else
        local parts = {}
        for _, h in ipairs(hawks) do parts[#parts + 1] = format("%ds left", floor(math.max(0, h.expires - now) + 0.999)) end
        p.now:SetText(C(GREY, "Hawks out: ") .. C(GREEN, table.concat(parts, ", ")))
    end
    p.how:SetText(C(GREY, "Totem slots: ")
        .. (source == "game" and C(GREEN, "readable") or C(YELLOW, "hidden by the game; following your casts")))
end

CF.Class.Add("HUNTER", F)
