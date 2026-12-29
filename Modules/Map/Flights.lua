-- Flights & boats: the flight timer, landing early, flight masters you don't know, and lava.
--
-- A flight's route is read from the flight map when you pick it, and its length comes from the
-- game's tables (FlightData.lua). How fast it goes is learned: the first flight is a guess at
-- GUESS yards a second, and after that every route you've flown is known to the second and the
-- others go by how fast those were.
--
--   ConvrgeForeverDB.map.flights["2-4-12"] = seconds (flight master IDs in order)
--   ConvrgeForeverCharDB.map.flight        = the flight you're on, so a reload doesn't lose it
--   ConvrgeForeverCharDB.map.masters[id]   = true known, false not reachable on the flight map
--   ConvrgeForeverDB.map.lavaTick          = seconds between two burns
--
-- Boats.lua has the boats.

local _, CF = ...
local M, T = CF.modules.map, CF.Map
local D, W = CF.Display, CF.W
local Plain, Number = CF.Plain, T.Number
local floor, max, min, sqrt = math.floor, math.max, math.min, math.sqrt

local GUESS = 32             -- yards a second, until a flight has been timed
local NEAR = 250             -- yards: landed at, or passing over, a flight master
local LONGEST = 1800         -- a saved flight older than this is forgotten

---------------------------------------------------------------------------
-- The data
---------------------------------------------------------------------------
local nodes, yards           -- [id] = { side, continent, north, west, name }; ["a-b"] = yards
local function Data()
    if nodes then return nodes end
    nodes, yards = {}, {}
    for id, side, c, n, w, name in T.FlightData.nodes:gmatch("(%d+):(%d):(%d+):(%-?%d+):(%-?%d+):([^\n]+)") do
        nodes[tonumber(id)] = { side = tonumber(side), c = tonumber(c), n = tonumber(n), w = tonumber(w), name = name }
    end
    for from, list in T.FlightData.paths:gmatch("(%d+)>([^;]+);") do
        for to, y in list:gmatch("(%d+)=(%d+)") do yards[from .. "-" .. to] = tonumber(y) end
    end
    return nodes
end
T.FlightNodes = Data

local function Flown()
    M.db.flights = type(M.db.flights) == "table" and M.db.flights or {}
    return M.db.flights
end

local function Length(ids, from, to)
    local total = 0
    for i = from or 1, (to or #ids) - 1 do
        local y = yards[ids[i] .. "-" .. ids[i + 1]]
        if not y then return nil end
        total = total + y
    end
    return total
end

local speed
local function Speed()
    if speed then return speed end
    Data()
    local y, s = 0, 0
    for key, sec in pairs(Flown()) do
        local ids = {}
        for id in key:gmatch("%d+") do ids[#ids + 1] = tonumber(id) end
        local len = Length(ids)
        if len and sec > 0 then y, s = y + len, s + sec end
    end
    speed = s > 0 and y / s or GUESS
    return speed
end

-- Seconds from stop `from` to stop `to` of a route, and whether that was timed. nil: no idea.
local function Estimate(ids, from, to)
    Data()
    from, to = from or 1, to or #ids
    local flown = Flown()
    local whole = flown[table.concat(ids, "-", from, to)]
    if whole then return whole, true end
    local total = 0
    for i = from, to - 1 do
        local leg = ids[i] .. "-" .. ids[i + 1]
        local t = flown[leg] or yards[leg] and yards[leg] / Speed()
        if not t then return nil end
        total = total + t
    end
    return total, false
end
T.FlightTime = Estimate

local function Learn(ids, last, seconds)
    local len = Length(ids, 1, last)
    if last < 2 or seconds < 5 or (len and (len / seconds < 8 or len / seconds > 120)) then return end
    Flown()[table.concat(ids, "-", 1, last)] = floor(seconds * 10 + 0.5) / 10
    speed = nil
end

---------------------------------------------------------------------------
-- The flight map
---------------------------------------------------------------------------
local slots = {}             -- [slot] = { id, name, state } of the flight map that's open
local flight, pending        -- what you're on; what you just picked
local watch                  -- the frame that follows it
local timer, early           -- the two features

local function Masters()
    M.char.masters = type(M.char.masters) == "table" and M.char.masters or {}
    return M.char.masters
end

local function ReadMap()
    local map = GetTaxiMapID and Number(GetTaxiMapID())
    if not (map and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes) then return end
    wipe(slots)
    local known = Masters()
    for _, n in ipairs(C_TaxiMap.GetAllTaxiNodes(map) or {}) do
        local id, slot, state = Number(n.nodeID), Number(n.slotIndex), Number(n.state)
        if id and slot then
            slots[slot] = { id = id, name = Plain(n.name), state = state }
            if state == Enum.FlightPathState.Unreachable then known[id] = known[id] or false else known[id] = true end
        end
    end
end

-- The stops on the way to a slot: IDs and names, the first being where you are.
local function Route(slot)
    if not slots[slot] then ReadMap() end
    local ids, names = {}, {}
    local function Stop(s)
        local n = s and slots[s]
        if not n then return false end
        ids[#ids + 1], names[#names + 1] = n.id, n.name or "?"
        return true
    end
    local hops = Number(GetNumRoutes(slot)) or 0
    if hops < 1 or not Stop(Number(TaxiGetNodeSlot(slot, 1, true))) then return nil end
    for i = 1, hops do
        if not Stop(Number(TaxiGetNodeSlot(slot, i, false))) then return nil end
    end
    return ids, names
end

local function Short(name) return (name:gsub(",.*$", "")) end
local function Clock(s)
    s = max(0, floor(s + 0.5))
    return ("%d:%02d"):format(floor(s / 60), s % 60)
end
T.Clock = Clock

---------------------------------------------------------------------------
-- The card
---------------------------------------------------------------------------
-- Where it's going and when, a line with a mark for the next stop, and that stop with the button to land there.
local card
local preview = false
local SAMPLE = { ids = {}, names = { "Orgrimmar", "Kargath", "Thorium Point" }, passed = 1, at = 0 }
local TIMES = { 0, 194, 250 }           -- the sample's, from now
local PAD, FOOT = 12, 24
local DIAMOND = "Interface\\AddOns\\ConvrgeForever\\Media\\Diamond"

local function Line(i)
    local l = card.lines[i]
    if not l then
        l = W.Text(card, 11, unpack(W.TEXT2))
        l:SetWordWrap(false)
        l.time = W.Text(card, 11, unpack(W.TEXT2))
        l.time:SetJustifyH("RIGHT")
        card.lines[i] = l
    end
    return l
end
local function Mark(i)
    local m = card.marks[i]
    if not m then
        m = card.over:CreateTexture(nil, "ARTWORK")
        m:SetTexture(DIAMOND)
        m:SetVertexColor(unpack(W.TEXT))
        m.hole = card.over:CreateTexture(nil, "OVERLAY")
        m.hole:SetTexture(DIAMOND)
        m.hole:SetPoint("CENTER", m)
        m.hole:SetVertexColor(0.06, 0.08, 0.1)
        card.marks[i] = m
    end
    return m
end

local function Style()
    if not card then return end
    local look = D.Look()
    local size = timer:Opt("textSize") or 12
    card.width, card.line, card.size = timer:Opt("width") or 260, timer:Opt("height") or 6, size
    D.Paint(card, look, { 0, 0, 0, 0 })
    D.SetFont(card.name, look, size + 1)
    D.SetFont(card.time, look, size + 7)
    D.SetFont(card.next, look, size)
    D.Fill(card.bar, look)
    card.bar:SetStatusBarColor(look.accent[1], look.accent[2], look.accent[3], 1)
    card.bar:SetSize(card.width - 2 * PAD, card.line)
end

local function Build()
    if card then return card end
    card = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    card:SetFrameStrata("MEDIUM")
    card:Hide()
    card.lines, card.marks = {}, {}
    card.time = W.Text(card, 19, unpack(W.TEXT))
    card.time:SetPoint("TOPRIGHT", -PAD, -9)
    card.name = W.Text(card, 13, unpack(W.TEXT))
    card.name:SetPoint("BOTTOMRIGHT", card.time, "BOTTOMLEFT", -8, 2)
    card.name:SetJustifyH("LEFT")
    card.name:SetWordWrap(false)
    card.next = W.Text(card, 12, unpack(W.TEXT2))
    card.next:SetWordWrap(false)
    card.bar = CreateFrame("StatusBar", nil, card)
    card.bar:SetStatusBarTexture(W.WHITE)
    card.bar:SetMinMaxValues(0, 1)
    card.track = card.bar:CreateTexture(nil, "BACKGROUND")
    card.track:SetAllPoints()
    card.track:SetColorTexture(1, 1, 1, 0.18)
    card.over = CreateFrame("Frame", nil, card.bar)
    card.over:SetAllPoints()
    card.over:SetFrameLevel(card.bar:GetFrameLevel() + 2)
    card.land = W.Button(card, "Land there", 90, FOOT, function(b)
        if not (TaxiRequestEarlyLanding and UnitOnTaxi("player")) then return end
        TaxiRequestEarlyLanding()
        b.asked = true
        if flight then flight.asked = min(flight.passed + 1, #flight.ids) end
        T.DrawFlight()
    end)
    card.landing = W.Primary(W.Button(card, "Landing there", 100, FOOT, function() end))      -- only says so
    card.landing:EnableMouse(false)
    Style()
    W.OnSkinChanged(function() Style(); T.DrawFlight() end)
    W.OnAccent(function() if card.width then Style() end end)
    CF.Layout.Register("map.flight", {
        frame = card, label = "Flight timer", default = { "TOP", "TOP", 0, -140 }, place = true, edge = "TOP", fixedSize = true,
        active = function() return timer.active or early.active end,
        preview = function(on) preview = on; T.DrawFlight() end,
    })
    return card
end
function T.FlightCard() return card end         -- for tests

-- When a stop comes up, counted from now.
local function Until(fl, stop, now)
    if not fl.at then return nil end
    local since, from = now - fl.at, 1
    local whole, timed = Estimate(fl.ids, 1, stop)
    -- Not timed yet: the last flight master you passed is a better start than the first.
    if not timed and fl.passed > 1 and fl.passedAt and fl.passed < stop then
        from, since = fl.passed, now - fl.passedAt
        whole = Estimate(fl.ids, from, stop)
    end
    return whole and whole - since, timed
end

function T.DrawFlight()
    if not card then return end
    local fl = flight or preview and SAMPLE
    local stray = not flight and not preview and watch and watch.stray     -- in the air, route unknown
    if not fl and not (stray and early.active) then card:Hide() return end
    local now, y = GetTime(), PAD
    local last = fl and (fl.asked or #fl.names)
    local on = timer.active and fl and true or false
    local function When(i)
        if fl == SAMPLE then return TIMES[i], false end
        return Until(fl, i, now)
    end

    for _, w in ipairs({ card.name, card.time, card.bar }) do w:SetShown(on) end
    for _, l in ipairs(card.lines) do l:Hide(); l.time:Hide() end
    for _, m in ipairs(card.marks) do m:Hide(); m.hole:Hide() end
    -- The next stop, unless that's where it ends anyway
    local stop = fl and (fl.asked or fl.passed + 1)
    if stop and not fl.asked and stop >= #fl.names then stop = nil end
    if on then
        local left, timed = When(last)
        card.name:SetText(Short(fl.names[last]))
        card.time:SetText(not left and "" or left < 0.5 and "any moment" or (timed and "" or "~") .. Clock(left))
        card.name:SetWidth(max(20, card.width - 2 * PAD - 8 - card.time:GetUnboundedStringWidth()))
        local gone = fl == SAMPLE and 160 or now - fl.at
        local whole = left and gone + left
        card.bar:SetValue(whole and whole > 0 and max(0, min(1, 1 - max(0, left) / whole)) or 0)
        y = 9 + card.size + 7 + 7
        card.bar:ClearAllPoints()
        card.bar:SetPoint("TOPLEFT", PAD, -y)
        y = y + card.line
        if stop and whole and whole > 0 then
            local when = When(stop)
            if when then
                local m, size = Mark(1), max(14, card.line + 9)
                m:SetSize(size, size)
                m.hole:SetSize(size - 5, size - 5)
                m:ClearAllPoints()
                m:SetPoint("CENTER", card.bar, "LEFT", (card.width - 2 * PAD) * max(0, min(1, (gone + when) / whole)), 0)
                m:Show(); m.hole:Show()
            end
        end
        y = y + 10
    end

    -- With nothing but the end ahead there's nowhere to land early.
    local asked = fl and fl.asked or not fl and card.land.asked
    local land = early.active and TaxiRequestEarlyLanding and (not fl or stop) and true or false
    card.land:SetShown(land and not asked)
    card.landing:SetShown(land and asked and true or false)
    card.next:SetShown((stop or not fl) and true or false)
    if stop or not fl then
        local when, timed
        if stop then when, timed = When(stop) end
        card.next:SetText(not stop and "The next stop" or Short(fl.names[stop]) .. (when and " in " .. (timed and "" or "~") .. Clock(when) or ""))
        local b = asked and card.landing or card.land
        b:SetWidth(math.ceil(b.text:GetUnboundedStringWidth()) + 22)
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT", -PAD, -y)
        local high = land and FOOT or card.size + 2
        card.next:ClearAllPoints()
        card.next:SetPoint("LEFT", card, "TOPLEFT", PAD, -y - high / 2)
        card.next:SetWidth(card.width - 2 * PAD - (land and b:GetWidth() + 8 or 0))
        y = y + high + 8
    end
    -- The ones after it
    if on and timer:Opt("stops") and stop then
        local n = 0
        for i = stop + 1, last - 1 do
            n = n + 1
            if n > 6 then break end
            local l, t = Line(n), When(i)
            l:ClearAllPoints(); l:SetPoint("TOPLEFT", PAD, -y); l:SetWidth(card.width - 2 * PAD - 48)
            l.time:ClearAllPoints(); l.time:SetPoint("TOPRIGHT", -PAD, -y)
            l:SetText(Short(fl.names[i]))
            l.time:SetText(t and Clock(t) or "")
            l:Show(); l.time:Show()
            y = y + 15
        end
    end
    card:SetSize(card.width, y + 3)
    card:Show()
end

---------------------------------------------------------------------------
-- Following a flight
---------------------------------------------------------------------------
local function Active() return timer.active or early.active end

local function Landed()
    local fl = flight
    flight, M.char.flight = nil, nil
    if not fl then return end
    local seconds = GetTime() - fl.at
    -- Timed only when it was followed from take-off, and to a stop it's known to have reached.
    local c, n, w = T.WorldPos()
    local at
    for i = #fl.ids, 2, -1 do
        local node = nodes[fl.ids[i]]
        if c and node and node.c == c and (node.n - n) ^ 2 + (node.w - w) ^ 2 < NEAR * NEAR then at = i break end
    end
    if not c and not fl.asked then at = #fl.ids end
    if at and not fl.reloaded then Learn(fl.ids, at, seconds) end
    if timer.active and timer:Opt("sound") == "landed" then PlaySound(SOUNDKIT.READY_CHECK, "Master") end
end

local function Passing(now)
    local node = nodes[flight.ids[flight.passed + 1] or 0]
    if not node or flight.passed + 1 >= #flight.ids then return end
    local c, n, w = T.WorldPos()
    if c ~= node.c then return end
    local d = sqrt((node.n - n) ^ 2 + (node.w - w) ^ 2)
    if flight.closest and d > flight.closest + 1 and flight.closest < NEAR then
        flight.passed, flight.passedAt, flight.closest = flight.passed + 1, now, nil
    else
        flight.closest = min(d, flight.closest or d)
    end
end

local function Check()
    if not Active() then return end
    local flying, now = Plain(UnitOnTaxi("player")) and true or false, GetTime()
    if flying and not flight and pending then
        flight = { ids = pending.ids, names = pending.names, start = GetServerTime(), passed = 1 }
        M.char.flight = flight
        flight.at, pending = now, nil
    elseif flying and not flight and not watch.stray then
        local old = M.char.flight
        local age = type(old) == "table" and type(old.ids) == "table" and type(old.names) == "table" and #old.ids > 1
            and #old.ids == #old.names and type(old.start) == "number" and GetServerTime() - old.start
        if age and age >= 0 and age < LONGEST then
            flight = old
            Data()
            flight.at, flight.reloaded, flight.closest = now - age, true, nil
            flight.passed = type(old.passed) == "number" and min(old.passed, #old.ids - 1) or 1
            flight.passedAt = nil
        else
            M.char.flight, watch.stray = nil, true
        end
    elseif not flying and flight then
        Landed()
    elseif not flying and not pending then
        M.char.flight = nil
    end
    if not flying then
        watch.stray = nil
        if card then card.land.asked = nil end
    end
    if pending and now - pending.t > 15 then pending = nil end
    if flight then
        Data()
        Passing(now)
        local left = Until(flight, flight.asked or #flight.ids, now)
        if left and left < 10 and not flight.rung and timer.active and timer:Opt("sound") == "before" then
            flight.rung = true
            PlaySound(SOUNDKIT.READY_CHECK, "Master")
        end
    end
    watch:SetShown(flying or pending ~= nil)
    if flying then Build() end
    T.DrawFlight()
end
T.CheckFlight = Check

local function Picked(_, slot)
    slot = Number(slot)
    if not slot then return end
    local ids, names = Route(slot)
    pending = ids and { ids = ids, names = names, t = GetTime() } or nil
    if pending then watch:Show() end
end

local hooked = false
local function Start()
    if not watch then
        watch = CreateFrame("Frame")
        watch.wait = 0
        watch:Hide()
        watch:SetScript("OnUpdate", function(self, elapsed)
            self.wait = self.wait - elapsed
            if self.wait <= 0 then self.wait = 0.2; CF.Try("flight timer", Check) end
        end)
    end
    if not hooked and TakeTaxiNode then
        hooked = true
        hooksecurefunc("TakeTaxiNode", function(slot) if Active() then CF.Try("flight timer", Picked, nil, slot) end end)
    end
    Build()
    Check()
end
local function Stop()
    if Active() then T.DrawFlight() return end
    flight, pending = nil, nil      -- what's saved stays, for switching it back on in the air
    if watch then watch:Hide(); watch.stray = nil end
    if card then card:Hide() end
end

local EVENTS = {
    TAXIMAP_OPENED = ReadMap,
    PLAYER_CONTROL_LOST = Check, PLAYER_CONTROL_GAINED = Check, PLAYER_ENTERING_WORLD = Check,
}

timer = CF:NewFeature("map", {
    key = "flightTimer", label = "Flight timer", page = "travel", group = "Flights", version = 2,
    tip = "Where you're flying, the stops on the way and how long it still takes. The first time it's an estimate, "
        .. "marked ~. Every route you've flown is timed.",
    options = {
        { key = "stops", label = "List the later stops too", default = false, was = true, tip = "The next one is always shown." },
        { key = "tooltip", label = "Show the time on the flight map", default = true, tip = "When you point at a flight master." },
        { key = "sound", label = "Sound", kind = "choice", default = "none",
          choices = { { "none", "None" }, { "before", "10 s before landing" }, { "landed", "On landing" } } },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 500, step = 5, big = 50, default = 260, was = 220 },
        { key = "height", label = "Thickness of the line", kind = "stepper", min = 2, max = 40, step = 1, big = 5, default = 6, was = 20 },
        { key = "textSize", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 12, was = 11 },
    },
    events = EVENTS,
    Enable = Start, Disable = Stop,
    Changed = function() Style(); T.DrawFlight() end,
})

early = CF:NewFeature("map", {
    key = "landEarly", label = "Land early", page = "travel", group = "Flights",
    tip = "A button that asks to land at the next stop of a longer flight. It's on the flight timer, or in its place "
        .. "when that's off.",
    events = EVENTS,
    Enable = Start, Disable = Stop,
})

-- The time under a flight master's name, before you take it. Its tooltip belongs to the pin
-- (or, on the old flight map, to a button with the slot as its ID).
local function SlotOf(owner)
    if not owner or owner.IsForbidden and owner:IsForbidden() then return end
    local d = owner.taxiNodeData
    if type(d) == "table" then return Number(d.slotIndex) end
    local name = owner.GetName and Plain(owner:GetName())
    if type(name) == "string" and name:find("^TaxiButton%d+$") then return Number(owner:GetID()) end
end
CF.On("PLAYER_LOGIN", function()
    GameTooltip:HookScript("OnShow", function(tip)
        if not (timer.active and timer:Opt("tooltip")) then return end
        local slot = SlotOf(tip:GetOwner())
        if not slot then return end
        CF.Try("flight time", function()
            if not slots[slot] then ReadMap() end
            local s = slots[slot]
            if not s or s.state ~= Enum.FlightPathState.Reachable then return end
            local ids = Route(slot)
            local t, timed = nil, nil
            if ids then t, timed = Estimate(ids) end
            if not t then return end
            tip:AddDoubleLine("Flight time", (timed and "" or "about ") .. Clock(t), 0.7, 0.7, 0.7, 1, 1, 1)
            tip:Show()
        end)
    end)
end)

---------------------------------------------------------------------------
-- Flight masters you don't know
---------------------------------------------------------------------------
local undiscovered, names = {}, {}   -- [id] = what the client's own map says; its name in your language
local asked = {}                     -- maps already asked about

local function AskMap(map)
    if asked[map] or not (C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap) then return end
    asked[map] = true
    for _, n in ipairs(C_TaxiMap.GetTaxiNodesForMap(map) or {}) do
        local id = Number(n.nodeID)
        if id then undiscovered[id], names[id] = Plain(n.isUndiscovered), Plain(n.name) end
    end
end

-- true, false, or nil when nothing has said yet.
local function Knows(id)
    if Masters()[id] then return true end
    if undiscovered[id] ~= nil then return not undiscovered[id] end
    return Masters()[id]
end
T.KnowsFlight = Knows

local function Mine(node)
    local side = UnitFactionGroup("player")
    return node.side == 3 or node.side == (side == "Alliance" and 1 or side == "Horde" and 2 or 0)
end

local point, layer
local told = {}
local function Look(f)
    if InCombatLockdown() or Plain(UnitOnTaxi("player")) or UnitIsDeadOrGhost("player") then return end
    local c, n, w = T.WorldPos()
    if not c then return end
    local reach, now = f:Opt("yards"), GetTime()
    for id, node in pairs(Data()) do
        if node.c == c and Mine(node) and (node.n - n) ^ 2 + (node.w - w) ^ 2 < reach * reach
            and not (told[id] and now - told[id] < 600) then
            local map = Number(C_Map.GetBestMapForUnit("player"))
            if map then AskMap(map) end
            if Knows(id) == false then
                told[id] = now
                CF.Alerts.Show({ key = "flightPoint", text = "New flight master: " .. Short(names[id] or node.name),
                    icon = "Interface\\Icons\\icon_petfamily_flying", color = { 1, 0.82, 0 }, seconds = 8 })
            end
        end
    end
end

local COLOR = { yes = { 0.3, 1, 0.3 }, no = { 1, 0.25, 0.2 }, unsure = { 0.7, 0.7, 0.7 } }
local SAYS = { yes = "You know this flight master.", no = "You don't know this flight master yet.", unsure = "Not sure whether you know it. Talk to any flight master here to find out." }
local function DrawMasters(l, map)
    if not point:Opt("mapColor") then return end
    AskMap(map)
    local info = C_Map.GetMapInfo(map)
    if info and info.mapType == Enum.UIMapType.Continent then
        for _, child in ipairs(C_Map.GetMapChildrenInfo(map, Enum.UIMapType.Zone, true) or {}) do AskMap(child.mapID) end
    end
    for id, node in pairs(Data()) do
        local x, y = T.ToMap(map, node.c, node.n, node.w)
        if x and x > 0 and x < 1 and y > 0 and y < 1 and Mine(node) then
            local k = Knows(id)
            local state = k and "yes" or k == false and "no" or "unsure"
            local pin, name = l:Pin(x, y, 18), names[id] or node.name
            pin.icon:SetTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-White")
            pin.icon:SetVertexColor(unpack(COLOR[state]))
            pin.OnTip = function(_, tip)
                tip:SetText(name, 1, 1, 1)
                tip:AddLine(SAYS[state], COLOR[state][1], COLOR[state][2], COLOR[state][3], true)
                tip:AddLine("Click to be pointed there.", 0.6, 0.6, 0.6)
            end
            pin.OnPress = function(_, button) if button == "LeftButton" then T.Go(map, x, y, name) end end
        end
    end
end

point = CF:NewFeature("map", {
    key = "flightPoint", label = "New flight masters", page = "travel", group = "Flights",
    tip = "Tells you when you walk by a flight master you don't know yet.",
    options = {
        { key = "yards", label = "How close, in yards", kind = "stepper", min = 40, max = 500, step = 10, big = 50, default = 150 },
        { key = "mapColor", label = "Color flight masters on the world map", default = false,
          tip = "Green ones you know, red ones you don't, gray ones nothing has told us about yet." },
    },
    events = {
        TAXIMAP_OPENED = function()
            ReadMap()
            CF.Alerts.Hide("flightPoint")
            if layer then layer:Refresh() end
        end,
        TAXI_NODE_STATUS_CHANGED = function() wipe(asked); if layer then layer:Refresh() end end,
    },
    Enable = function(f)
        f:Every(2, Look)
        layer = layer or T.Layer(f, DrawMasters)
        layer:Refresh()
    end,
    Disable = function() CF.Alerts.Hide("flightPoint"); if layer then layer:Refresh() end end,
    Changed = function() if layer then layer:Refresh() end end,
})

---------------------------------------------------------------------------
-- Lava: it burns at a steady beat. The game tells addons that you took fire damage, not from
-- what, so this only starts out of combat, where little else burns.
---------------------------------------------------------------------------
local lava, lavaBar
local FIRE = 4
local burn = {}

local function LavaStep()
    local now = GetTime()
    if now - burn.last > burn.every * 3.5 then burn.last = nil; lavaBar:Hide() return end
    local left = burn.every - (now - burn.last) % burn.every
    lavaBar:Set(left / burn.every)
    lavaBar.value:SetText(("%.1f"):format(left))
end

local function Burned()
    local now, every = GetTime(), M.db.lavaTick
    every = type(every) == "number" and every or nil
    if burn.last and now - burn.last > 10 then burn.last = nil end
    if burn.last then
        local gap = now - burn.last
        if gap < 0.3 then return end        -- two hits of the same burn
        -- Twice the usual is a burn you jumped over. Any other beat has to come twice in a row to be believed.
        if gap >= 0.8 and gap <= 5 then
            local odd = burn.odd
            burn.odd = nil
            if not every then every = gap
            elseif math.abs(gap - every) < every * 0.2 then every = every * 0.7 + gap * 0.3
            elseif math.abs(gap - every * 2) >= every * 0.2 then
                if odd and math.abs(gap - odd) < odd * 0.15 then every = gap else burn.odd = gap end
            end
            M.db.lavaTick = every
        end
    elseif InCombatLockdown() then return end
    burn.last, burn.every = now, every
    if every then
        lavaBar.label:SetText("Next burn")
        lavaBar:Show()
        LavaStep()
    end
end

lava = CF:NewFeature("map", {
    key = "lavaJumps", label = "Lava timer", page = "travel", group = "Lava",
    tip = "A bar for the next burn while you're in lava, to time your jumps by. It learns the beat from the first two "
        .. "burns. The game doesn't tell addons where fire damage comes from, so it only starts out of combat, and a "
        .. "campfire sets it off too.",
    options = {
        { key = "width", label = "Width", kind = "stepper", min = 80, max = 400, step = 5, big = 50, default = 180 },
        { key = "height", label = "Height", kind = "stepper", min = 10, max = 40, step = 1, big = 5, default = 18 },
    },
    events = {
        UNIT_COMBAT = function(_, unit, what, _, _, school)
            if Plain(unit) == "player" and Plain(what) == "WOUND" and Number(school) == FIRE then Burned() end
        end,
    },
    Enable = function(f)
        if not lavaBar then
            lavaBar = D.Bar(UIParent)
            lavaBar:Hide()
            lavaBar:SetScript("OnUpdate", function() if burn.last and burn.every then LavaStep() end end)
            CF.Layout.Register("map.lava", {
                frame = lavaBar, label = "Lava timer", default = { "CENTER", "CENTER", 0, -160 }, place = true, fixedSize = true,
                active = function() return lava.active end,
                preview = function(on)
                    lavaBar.label:SetText("Next burn"); lavaBar.value:SetText("1.2"); lavaBar:Set(0.6)
                    lavaBar:SetShown(on and lava.active or burn.last ~= nil)
                end,
            })
        end
        lavaBar:Style({ width = f:Opt("width"), height = f:Opt("height"), icon = false, color = { 1, 0.45, 0.1 } })
    end,
    Disable = function() burn.last = nil; if lavaBar then lavaBar:Hide() end end,
    Changed = function(f) lavaBar:Style({ width = f:Opt("width"), height = f:Opt("height") }) end,
})
