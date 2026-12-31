-- Map & Travel: the waypoint. One place at a time, with an arrow on screen, a pin on the
-- world map and one on the minimap. While the feature is on, T.Go comes here.
--
--   T.Way.Set(map, x, y, name, info)  what T.Go does while it's on; info.route = it's a stop
--   T.Way.Get()                  what's shown now: { map, x, y, name, c, n, w, manual }, or nil
--   T.Way.Clear()                let go of it (one that's followed stays away until it changes)
--   T.Way.Offer(key, order, map, x, y, name, noPin)   a place to follow while nothing is picked
--                                by hand; the lowest order wins, no map takes it back. noPin:
--                                whoever offers it marks it on the game's map already
--   T.Way.arrived, .cleared      lists of fn(target), for one picked by hand
--   T.Way.Next                   set while a click on the arrow goes to the next stop
--   T.Way.Read(text)             list of { map, x, y, name } from "/way" lines, and what's wrong
--   T.Way.Seek(f, got)           from Enable, with events = T.Way.QUEST_EVENTS: got(f, quest), if given, each time
--                                we've looked where the quest to follow is: the tracked one, else the
--                                nearest one (picked = false; nil if f's option "nearest" is off)
--   T.Way.Marked()               what the game's navigation leads to, in words; nil for nothing
--
-- The one picked by hand is char.way = { map, x, y, name, route }, so it's still there after a reload.
-- In the world itself Marker.lua shows what the game tracks (C_SuperTrack), so what's followed is
-- given to the game to track.

local _, CF = ...
local W, D, T = CF.W, CF.Display, CF.Map
local M = CF.modules.map
local Plain, Number = CF.Plain, T.Number
local ARROW = "Interface\\AddOns\\ConvrgeForever\\Media\\Arrow"
local DOT = "Interface\\AddOns\\ConvrgeForever\\Media\\Dot"
local PIN, PIN_SMALL = "Waypoint-MapPin-Tracked", "waypoint-mappin-minimap-tracked"
local CONTINENT, ZONE = 2, 3        -- Enum.UIMapType
local NAME_MAX = 60

local Way = { arrived = {}, cleared = {}, BLUE = { 0.2, 0.6, 1 } }
T.Way = Way
local plain = T.Go                  -- the game's pin and nothing else

local feature, questFeature
local manual                        -- the one picked by hand (char.way)
local offers = {}                   -- [key] = target
local dismissed                     -- an offer the player sent away
local shown                         -- the one the arrow is for
local pinned                        -- { map, x, y } of the game's pin while it's ours
local before                        -- the quest you had the game track when our pin took its place
local card, driver, layer, mini
local previewing = false

local function Say(msg) CF.Print(msg, "Waypoint") end

-- A name from anywhere, fit to show: no colors, pictures or links, one line.
function Way.Clean(name)
    name = Plain(name)
    if type(name) ~= "string" then return nil end
    name = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:|]*:", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
        :gsub("|H.-|h", ""):gsub("|h", ""):gsub("|n", " "):gsub("|", ""):gsub("%c+", " ")
    name = strtrim(name)
    if #name > NAME_MAX then name = name:sub(1, NAME_MAX):gsub("[\192-\255][\128-\191]*$", "") .. "..." end
    return name ~= "" and name or nil
end

function Way.Spot(map, x, y) return ("%s %.1f, %.1f"):format(T.MapName(map) or "?", x * 100, y * 100) end

-- A checked target, or nil when it isn't a place.
function Way.Target(map, x, y, name)
    map, x, y = Number(map), Number(x), Number(y)
    if not (map and x and y) or x < 0 or x > 1 or y < 0 or y > 1 then return nil end
    local c, n, w = T.ToWorld(map, x, y)
    if not c then return nil end
    return { map = map, x = x, y = y, name = Way.Clean(name) or Way.Spot(map, x, y), c = c, n = n, w = w }
end

local function SamePlace(a, b) return a ~= nil and b ~= nil and a.map == b.map and a.x == b.x and a.y == b.y end

---------------------------------------------------------------------------
-- What the game tracks
---------------------------------------------------------------------------
local function Ask(name, ...)
    local fn = C_SuperTrack and C_SuperTrack[name]
    if fn then return fn(...) end
end

local function Tracked()
    local id = Number(Ask("GetSuperTrackedQuestID"))
    return id and id > 0 and id or nil
end

local function OnQuest(id)
    local fn = C_QuestLog.IsOnQuest
    return not fn or Plain(fn(id)) == true
end

---------------------------------------------------------------------------
-- The game's own pin
---------------------------------------------------------------------------
local function GamePin()
    local p = C_Map.GetUserWaypoint and C_Map.GetUserWaypoint()
    local map = p and Number(p.uiMapID)
    local x, y = p and p.position and Number(p.position.x), p and p.position and Number(p.position.y)
    if map and x and y then return { map = map, x = x, y = y } end
end

-- The game may round what it was given, or move it to a closer map.
local function Close(a, b)
    if a.map == b.map then return math.abs(a.x - b.x) < 0.002 and math.abs(a.y - b.y) < 0.002 end
    local c, n, w = T.ToWorld(a.map, a.x, a.y)
    local c2, n2, w2 = T.ToWorld(b.map, b.x, b.y)
    return c ~= nil and c == c2 and math.abs(n - n2) + math.abs(w - w2) < 10
end

-- The quest you were on goes back, unless there's another pin of ours by now (the next stop of a
-- route) or you've had the game track something since.
local function GiveBack()
    if pinned or not before then return end
    local quest = before
    before = nil
    if not Plain(Ask("IsSuperTrackingAnything")) and OnQuest(quest) then Ask("SetSuperTrackedQuestID", quest) end
end

local function Unpin()
    local mine = pinned
    pinned = nil
    local now = mine and GamePin()
    if now and Close(now, mine) then C_Map.ClearUserWaypoint() end
    if mine and before then C_Timer.After(0.1, GiveBack) end
end

local function Remember()
    local quest = Tracked()
    if quest and quest ~= M.char.autoQuest then before = quest end
end

local function Pin(t)
    if t and pinned and SamePlace(t, pinned) then return end
    if t and feature:Opt("game") and not t.noPin then
        local was = pinned
        Remember()
        pinned = { map = t.map, x = t.x, y = t.y }
        if plain(t.map, t.x, t.y) then return end
        pinned = was
    end
    Unpin()
end

---------------------------------------------------------------------------
-- The arrow
---------------------------------------------------------------------------
local function DistanceText(yards) return ("%d yd"):format(yards) end
local function TimeText(s)
    if s >= 3600 then return ("%d h %d min"):format(s / 3600, s % 3600 / 60) end
    return ("%d:%02d"):format(s / 60, s % 60)
end

local function StyleCard(f)
    local size, look = f:Opt("size"), D.Look()
    local text = math.max(10, math.floor(size * 0.3))
    card.arrow:SetSize(size, size)
    D.SetFont(card.name, look, text, "OUTLINE")
    D.SetFont(card.info, look, text, "OUTLINE")
    card.name:SetWidth(f:Opt("width"))
    card.info:SetWidth(f:Opt("width"))
    card:SetSize(size + 22 + f:Opt("width"), math.max(size + 8, text * 2 + 14))
    if f:Opt("back") then D.Paint(card, look) else W.Paint(card, 0, 0, 0, 0, 0, 0, 0, 0) end
end

local function Preview(on)
    previewing = on
    if on then
        card.name:SetText("Waypoint")
        card.info:SetText("240 yd  0:34")
        card.arrow:SetRotation(0)
        card.arrow:SetVertexColor(0.3, 0.9, 0.4)
        card.arrow:Show()
        card:Show()
    else
        card.said, card.sayName = nil, nil
        card:Hide()
        driver.wait = 0
    end
end

local function MakeCard(f)
    card = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    Way.card = card
    card:SetFrameStrata("MEDIUM")
    card:SetClampedToScreen(true)
    card:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    card:Hide()
    card.arrow = card:CreateTexture(nil, "ARTWORK")
    card.arrow:SetTexture(ARROW)
    card.arrow:SetPoint("LEFT", 6, 0)
    card.name = card:CreateFontString(nil, "OVERLAY")
    card.info = card:CreateFontString(nil, "OVERLAY")
    card.name:SetPoint("BOTTOMLEFT", card.arrow, "RIGHT", 8, 1)
    card.info:SetPoint("TOPLEFT", card.arrow, "RIGHT", 8, -1)
    for _, fs in ipairs({ card.name, card.info }) do
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        D.SetFont(fs, D.Look(), 12)
    end
    card.info:SetTextColor(0.8, 0.8, 0.8)
    card:SetScript("OnClick", function(_, button)
        if button == "RightButton" then GameTooltip:Hide(); Way.Clear()
        elseif Way.Next then Way.Next() end
    end)
    card:SetScript("OnEnter", function(self)
        if not shown then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(shown.name, 1, 1, 1)
        GameTooltip:AddLine(Way.Spot(shown.map, shown.x, shown.y), 0.7, 0.7, 0.7)
        if Way.Next and shown.route then GameTooltip:AddLine("Click: next stop", 0.55, 0.55, 0.55) end
        GameTooltip:AddLine(shown.manual and "Right-click: clear" or "Right-click: hide until the destination changes", 0.55, 0.55, 0.55)
        GameTooltip:Show()
    end)
    card:SetScript("OnLeave", GameTooltip_Hide)
    W.OnSkinChanged(function() StyleCard(f) end)
    CF.Layout.Register("map.waypoint", {
        frame = card, label = "Waypoint arrow", default = { "TOP", "TOP", 0, -140 }, place = true,
        active = function() return f.active end, preview = Preview,
    })
end

-- The continent a map lies on, by name.
local function ContinentName(map)
    for _ = 1, 8 do
        local info = map and C_Map.GetMapInfo(map)
        if not info then return nil end
        if Plain(info.mapType) == CONTINENT then return Plain(info.name) end
        map = Number(info.parentMapID)
    end
end

local function Write(name, info)
    if card.sayName ~= name then card.sayName = name; card.name:SetText(name) end
    if card.said ~= info then card.said = info; card.info:SetText(info) end
end

local function Arrive(t)
    if feature:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING then PlaySound(SOUNDKIT.MAP_PING, "Master") end
    if feature:Opt("alert") then CF.Alerts.Show({ key = "waypoint", text = "Arrived: " .. t.name, icon = 134269, seconds = 4 }) end
    if t.manual then
        Way.Drop()
        for _, fn in ipairs(Way.arrived) do CF.Try("waypoint reached", fn, t) end
    end
end

-- Red behind you, yellow to the side, green straight ahead.
local function ColorFor(off)
    if not feature:Opt("colors") then
        local c = feature:Opt("color")
        return c[1], c[2], c[3]
    end
    local t = off / math.pi
    if t < 0.5 then return 0.3 + 1.3 * t, 0.9 - 0.1 * t, 0.35 end
    return 0.95, 0.85 - 1.2 * (t - 0.5), 0.35 - 0.2 * (t - 0.5)
end

local function Tick(self, elapsed)
    self.wait, self.text = self.wait - elapsed, self.text - elapsed
    if self.wait > 0 or previewing then return end
    self.wait = 0.03
    local t = shown
    local c, n, w = T.WorldPos()
    if not c then                       -- an instance, or a loading screen: the game doesn't say where you are
        card:Hide()
        self.wait = 0.5
        return
    end
    local hide = feature:Opt("hideCombat") and InCombatLockdown()
    if c ~= t.c then
        t.where = t.where or "On another continent" .. (ContinentName(t.map) and ": " .. ContinentName(t.map) or "")
        Write(t.name, t.where)
        card.arrow:Hide()
        card:SetShown(not hide)
        self.wait = 0.5
        return
    end
    local dn, dw = t.n - n, t.w - w
    local dist = math.sqrt(dn * dn + dw * dw)

    local near = feature:Opt("near")
    if dist > near then
        t.away = true
        if dist > near * 1.5 then t.there = nil end
    elseif not t.there and (t.away or dist <= 4) and not Plain(UnitOnTaxi("player")) then
        t.there = true
        Arrive(t)
        if shown ~= t then return end
    end
    if hide then card:Hide() return end

    local facing = Number(GetPlayerFacing())
    if facing then
        local turn = math.atan2(dw, dn) - facing       -- both go up as you turn left, from north
        card.arrow:SetRotation(turn)
        card.arrow:SetVertexColor(ColorFor(math.abs((turn + math.pi) % (2 * math.pi) - math.pi)))
    end
    card.arrow:SetShown(facing ~= nil)
    if self.text <= 0 or not card:IsShown() then
        self.text = 0.25
        local text = DistanceText(dist)
        local speed = feature:Opt("time") and Number((GetUnitSpeed("player")))
        if speed and speed > 0.5 then text = text .. "  " .. TimeText(dist / speed) end
        Write(t.name, text)
    end
    card:Show()
end

---------------------------------------------------------------------------
-- What's shown
---------------------------------------------------------------------------
local function Tip(_, tt)
    if not shown then return end
    tt:SetText(shown.name, 1, 1, 1)
    local yards = T.Yards(shown.map, shown.x, shown.y)
    if yards then tt:AddLine(DistanceText(yards), 0.7, 0.7, 0.7) end
    tt:AddLine("Right-click: clear", 0.55, 0.55, 0.55)
end
local function Press(_, button) if button == "RightButton" then GameTooltip:Hide(); Way.Clear() end end

-- The game draws its own pin where ours is set as its waypoint.
local function DrawMap(l, map)
    if not shown or pinned or not feature:Opt("mapPin") then return end
    local x, y = T.ToMap(map, shown.c, shown.n, shown.w)
    if not x or x < 0 or x > 1 or y < 0 or y > 1 then return end
    local pin = l:Pin(x, y, 28)
    pin.icon:SetAtlas(PIN)
    pin.OnTip, pin.OnPress = Tip, Press
end

local function Marks()
    layer:Refresh()
    if not shown or not feature:Opt("minimap") then mini:Clear() return end
    local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(PIN_SMALL)
    local file = info and info.file
    mini:Set({ { shown.c, shown.n, shown.w, edge = true, size = file and 24 or 14, icon = file or DOT, tip = Tip, press = Press,
        coords = file and { info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord } or nil } })
end

local function Pick()
    if manual then return manual end
    local best
    for _, t in pairs(offers) do
        if not SamePlace(t, dismissed) and (not best or t.order < best.order) then best = t end
    end
    return best
end

local function Update()
    if not (feature and feature.active) then return end
    local t = Pick()
    if t == shown then return end
    if t and SamePlace(t, shown) and t.manual == shown.manual then      -- only the name or whose it is changed
        t.away, t.there, t.where = shown.away, shown.there, shown.where
        shown = t
        return
    end
    shown = t
    Pin(t)
    Marks()
    driver.wait, driver.text = 0, 0
    driver:SetShown(t ~= nil)
    if not t and not previewing then card:Hide() end
end

function Way.Get() return feature.active and shown or nil end

-- Forgets the one picked by hand, telling nobody.
function Way.Drop()
    manual, M.char.way = nil, nil
    Update()
end

function Way.Set(map, x, y, name, info)
    local t = Way.Target(map, x, y, name)
    if not t then return false end
    t.manual, t.route = true, info and info.route or nil
    local was = manual
    manual = t
    M.char.way = { map = t.map, x = t.x, y = t.y, name = t.name, route = t.route }
    if was and was.route and not t.route then for _, fn in ipairs(Way.cleared) do CF.Try("waypoint", fn, was) end end
    Update()
    return true
end

function Way.Clear()
    local t = feature.active and shown
    if not t then return end
    if t.manual then
        Way.Drop()
        for _, fn in ipairs(Way.cleared) do CF.Try("waypoint", fn, t) end
    else
        dismissed = t
        Update()
    end
end

function Way.Offer(key, order, map, x, y, name, noPin)
    local old = offers[key]
    if not map then
        if not old then return end
        offers[key] = nil
    else
        if old and old.map == map and old.x == x and old.y == y and old.said == name then return end
        local t = Way.Target(map, x, y, name)
        if t then t.order, t.noPin, t.said = order, noPin, name end
        offers[key] = t
        if dismissed and not SamePlace(t, dismissed) and SamePlace(old, dismissed) then dismissed = nil end
    end
    Update()
end

-- The player's own pin on the map. Other addons set the game's pin too, so only one that
-- comes or goes while the map is open is taken for theirs.
local function PinChanged(f)
    if not f:Opt("adopt") or not WorldMapFrame:IsShown() then return end
    local now = GamePin()
    if now then
        if pinned and Close(now, pinned) then return end
        local was = pinned
        pinned = now
        Remember()
        if Way.Set(now.map, now.x, now.y, "Map pin") then
            if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
        else
            pinned = was
        end
    elseif pinned then
        pinned, before = nil, nil
        Way.Clear()
    end
end

---------------------------------------------------------------------------
-- /way
---------------------------------------------------------------------------
local zones         -- [name in lower case] = map
local function Zone(name)
    if not zones then
        zones = {}
        local kind = {}
        for _, root in ipairs({ 947, 1414, 1415 }) do       -- Azeroth and its continents
            local list = C_Map.GetMapChildrenInfo(root, nil, true) or {}
            list[#list + 1] = C_Map.GetMapInfo(root)
            for _, m in ipairs(list) do
                local key = Plain(m.name)
                key = type(key) == "string" and key:lower()
                -- A zone and a dungeon can share a name: the zone is meant.
                if key and key ~= "" and (not zones[key] or m.mapType == ZONE and kind[key] ~= ZONE) then
                    zones[key], kind[key] = m.mapID, m.mapType
                end
            end
        end
    end
    name = name:lower()
    if zones[name] then return zones[name] end
    local found, n = nil, 0
    for key, map in pairs(zones) do
        if key:find(name, 1, true) == 1 then found, n = map, n + 1 end
    end
    return n == 1 and found or nil
end

local NUM = "(%d+%.?%d*)"
local function ReadLine(line)
    line = strtrim(line):gsub("^/?[Ww][Aa][Yy]%s+", ""):gsub("^/[Mm][Aa][Pp][Pp][Ii][Nn]%s+", "")
        :gsub("%(%s*" .. NUM .. "%s*,%s*" .. NUM .. "%s*%)", " %1 %2 ")
    if line == "" then return nil end
    local map, x, y, name = line:match("^#(%d+)%s+" .. NUM .. "%s*[%s,]%s*" .. NUM .. "%s*(.*)$")
    if not map then
        map, x, y, name = line:match("^(%d+)%s+" .. NUM .. "%s+" .. NUM .. "%s*(.*)$")
        if map and tonumber(map) <= 100 then map = nil end      -- three numbers, but the first is no map: x y and a name
    end
    if map then
        map = tonumber(map)
        if not T.MapName(map) then return nil, "there's no map with ID " .. map end
    else
        local zone
        zone, x, y, name = line:match("^(.-)%s*" .. NUM .. "%s*[%s,]%s*" .. NUM .. "%s*(.*)$")
        if not x then return nil, ('"%s" has no coordinates'):format(line:gsub("|", ""):sub(1, 40)) end
        zone = strtrim((zone:gsub("[,:]%s*$", "")))
        if zone == "" then
            map = T.Where()
            if not map then return nil, "add a zone name: your location isn't available here" end
        else
            map = Zone(zone)
            if not map then return nil, ("there\'s no zone called \"%s\""):format(zone:gsub("|", ""):sub(1, 40)) end
        end
    end
    x, y = tonumber(x) / 100, tonumber(y) / 100
    if x > 1 or y > 1 then return nil, "coordinates must be between 0 and 100" end
    if not T.ToWorld(map, x, y) then return nil, "waypoints aren't supported on the map of " .. (T.MapName(map) or map) end
    return { map = map, x = x, y = y, name = Way.Clean(name) }
end

function Way.Read(text)
    local out, wrong = {}, nil
    -- The chat line drops line breaks, so a pasted list has its "/way"s in a row.
    text = text:gsub("(%s)(/[Ww][Aa][Yy]%s)", "%1\n%2")
    for line in text:gmatch("[^\r\n]+") do
        local stop, why = ReadLine(line)
        if stop then out[#out + 1] = stop else wrong = wrong or why end
    end
    return out, wrong
end

-- Words after /way: the ones here, and Routes.lua's.
Way.words = {
    clear = function()
        if shown and feature.active then Way.Clear()
        elseif not feature.active and C_Map.ClearUserWaypoint then C_Map.ClearUserWaypoint() end
    end,
}

function Way.Command(text)
    text = strtrim(text or "")
    local word = Way.words[text:lower()]
    if word then return word() end
    if text == "" or text:lower() == "help" then
        local t = Way.Get()
        if t then Say(("%s, %s"):format(t.name, Way.Spot(t.map, t.x, t.y))) end
        return Say("/way 52.3 41.8 name, /way Durotar 52 41, /way clear. With Routes on: /way route, next, back, nearest.")
    end
    local list, wrong = Way.Read(text)
    if wrong then Say(wrong .. ".") end
    if #list == 0 then return end
    if #list > 1 and Way.Many then return Way.Many(list) end
    local s = list[1]
    if not T.Go(s.map, s.x, s.y, s.name) then return Say("can't set a waypoint there.") end
    Say(("%s%s"):format(s.name and s.name .. ", " or "", Way.Spot(s.map, s.x, s.y)))
    if #list > 1 then Say(("that's the first of %d. Turn on Routes to visit all of them."):format(#list)) end
end
T.Command("way", Way.Command, "/cf way <zone> x y <name>, /cf way clear")

local function Taken(command)
    if type(hash_SlashCmdList) == "table" and hash_SlashCmdList[command:upper()] then return true end
    for key in pairs(SlashCmdList) do
        for i = 1, 20 do
            local text = _G["SLASH_" .. tostring(key) .. i]
            if type(text) ~= "string" then break end
            if text:lower() == command then return true end
        end
    end
    return false
end
-- A moment after login, so everyone who wants /way has it by then.
local function Claim()
    if SlashCmdList.CONVRGEFOREVERWAY or Taken("/way") then return end
    SLASH_CONVRGEFOREVERWAY1 = "/way"
    SlashCmdList.CONVRGEFOREVERWAY = Way.Command
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
feature = CF:NewFeature("map", {
    key = "waypoint", label = "Waypoint arrow", page = "waypoint", group = "Waypoint",
    tip = "Points to your waypoint with distance and ETA. Ctrl-click the world map, click a pin or type /way 52 41.",
    options = {
        { key = "size", label = "Arrow size", kind = "stepper", min = 24, max = 80, step = 2, big = 10, default = 40 },
        { key = "width", label = "Text width", kind = "stepper", min = 80, max = 300, step = 10, big = 50, default = 150 },
        { key = "back", label = "Background", default = true },
        { key = "time", label = "Show ETA", tip = "Based on your current speed.", default = true },
        { key = "colors", label = "Color by direction", tip = "Green ahead, yellow to the side, red behind.", default = true },
        { key = "color", label = "Arrow color", kind = "color", default = { 0.31, 0.76, 0.97 }, when = function(f) return not f:Opt("colors") end },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "near", label = "Arrival distance (yards)", kind = "stepper", min = 5, max = 100, step = 5, big = 20, default = 15 },
        { key = "sound", label = "Play a sound on arrival", default = true },
        { key = "alert", label = "Show a message on arrival", default = false },
        { key = "minimap", label = "Minimap pin", default = true },
        { key = "mapPin", label = "World map pin", default = true },
        { key = "game", label = "Set the game's waypoint too", tip = "Required for In-world marker to show places you pick.", default = true },
        { key = "adopt", label = "Follow pins I place on the map", default = true },
    },
    events = {
        USER_WAYPOINT_UPDATED = function(f)
            if f.looking then return end
            f.looking = true
            f:After(0, function() f.looking = nil; PinChanged(f) end)
        end,
    },
    Enable = function(f)
        f.looking = nil
        if not card then
            MakeCard(f)
            driver = CreateFrame("Frame", nil, UIParent)
            driver:Hide()
            driver.wait, driver.text = 0, 0
            driver:SetScript("OnUpdate", Tick)
            layer, mini = T.Layer(f, DrawMap, { at = "WAYPOINT_LOCATION" }), T.Mini(f)
        end
        StyleCard(f)
        T.Go = Way.Set
        local s = M.char.way
        manual = type(s) == "table" and Way.Target(s.map, s.x, s.y, s.name) or nil
        if manual then manual.manual, manual.route = true, s.route and true or nil end
        f:After(1, Claim)
        Update()
    end,
    Disable = function()
        T.Go = plain
        if not card then return end
        Unpin()
        shown, dismissed = nil, nil
        driver:Hide()
        card:Hide()
        layer:Refresh()
        mini:Clear()
    end,
    Changed = function(f, key)
        StyleCard(f)
        if key == "game" then
            if f:Opt("game") then Pin(shown) else Unpin() end
        end
        Marks()
        driver.wait, driver.text = 0, 0
    end,
})

---------------------------------------------------------------------------
-- The tracked quest
---------------------------------------------------------------------------
-- Where a quest leads: the game's own next step (a way out of here, for one), else its place
-- on its zone's map or yours.
local function QuestPlace(id)
    local Q = C_QuestLog
    if Q.GetNextWaypoint then
        local map, x, y = Q.GetNextWaypoint(id)
        map, x, y = Number(map), Number(x), Number(y)
        if map and x and y and T.ToWorld(map, x, y) then return map, x, y end
    end
    if not Q.GetQuestsOnMap then return end
    local own = GetQuestUiMapID and Number(GetQuestUiMapID(id))
    for i = 1, 2 do
        local map = own
        if i == 2 then map = T.Where() end
        for _, q in ipairs(map and map > 0 and Q.GetQuestsOnMap(map) or {}) do
            local x, y = Number(q.x), Number(q.y)
            if Plain(q.questID) == id and x and y then return map, x, y end
        end
    end
end

-- One look at the quests serves the arrow and the marker.
--   char.autoQuest   the quest we had the game track, not you: it doesn't count as picked, so
--                    another one that's nearer can take its place
local users = {}         -- [feature] = got
local quest              -- { id, map, x, y, name, picked, c, n, w }
local held               -- the game was seen tracking char.autoQuest
local refused            -- you told the game to stop tracking it: no more of that until your list changes
local unwatched          -- the list changed since the last look
local soon = false

local function Nearest()
    local Q = C_QuestLog
    if not (Q.GetNumQuestWatches and Q.GetQuestIDForQuestWatchIndex) then return end
    local best, id, map, x, y
    for i = 1, Number(Q.GetNumQuestWatches()) or 0 do
        local q = Number(Q.GetQuestIDForQuestWatchIndex(i))
        if q then
            local m, qx, qy = QuestPlace(q)
            local yards = m and T.Yards(m, qx, qy)
            if yards and quest and q == quest.id then yards = yards - 60 end       -- don't swing between two that are as far
            if yards and (not best or yards < best) then best, id, map, x, y = yards, q, m, qx, qy end
        end
    end
    return id, map, x, y
end

-- The quest the game tracks because you, not we, told it to.
local function PickedQuest()
    local id, mine = Tracked(), M.char.autoQuest
    if id and id ~= mine then
        M.char.autoQuest, held, refused = nil, nil, nil
        return id
    elseif id then
        held = true
    elseif mine then
        refused = held and not unwatched and not Plain(Ask("IsSuperTrackingAnything")) and OnQuest(mine) or nil
        M.char.autoQuest, held = nil, nil
    end
    if unwatched then refused = nil end
end

local function Wants(f) return f.active and f:Opt("nearest") ~= false end

local function Find()
    soon = false
    local any, near
    for f in pairs(users) do any, near = any or f.active, near or Wants(f) end
    if not any or not M.char then quest = nil return end
    local id, map, x, y = PickedQuest()
    unwatched = nil
    if id then map, x, y = QuestPlace(id) end
    local picked = map ~= nil
    if not map and near then id, map, x, y = Nearest() end
    local name = map and Way.Clean(C_QuestLog.GetTitleForQuestID(id)) or nil
    if not (quest and map and quest.id == id and quest.map == map and quest.x == x and quest.y == y and quest.name == name) then
        quest = map and Way.Target(map, x, y, name) or nil
        if quest then quest.id = id end
    end
    if quest then quest.picked = picked end
    for f, got in pairs(users) do
        if f.active and got then CF.Try(f.key, got, f, quest and (quest.picked or Wants(f)) and quest or nil) end
    end
end

local function Look()
    if soon then return end
    soon = true
    C_Timer.After(0.5, function() CF.Try("quest to track", Find) end)
end
Way.QUEST_EVENTS = { QUEST_LOG_UPDATE = Look, SUPER_TRACKING_CHANGED = Look, QUEST_POI_UPDATE = Look, WAYPOINT_UPDATE = Look, ZONE_CHANGED_NEW_AREA = Look,
    QUEST_WATCH_LIST_CHANGED = function() unwatched = true; Look() end }

function Way.Seek(f, got)
    users[f] = got or false
    Look()
    f:Every(5, Look)
end
Way.Look = Look

-- Has the game track the nearest quest while it tracks nothing you picked: what it doesn't
-- track it can't place in the world. No quest takes ours back.
function Way.Track(q)
    local mine, now = M.char.autoQuest, Tracked()
    if q and not q.picked and not refused and now ~= q.id and (now == mine or now == nil) and (now or not Plain(Ask("IsSuperTrackingAnything"))) then
        M.char.autoQuest, held = q.id, nil
        Ask("SetSuperTrackedQuestID", q.id)
    elseif not q and mine then
        M.char.autoQuest, held = nil, nil
        if now == mine then Ask("SetSuperTrackedQuestID", 0) end
    end
end

-- Whether what the game tracks is in the zone you're in. A quest counts where it's done, not where
-- the way out of your zone is. True for things that are neither quest nor pin (your corpse).
function Way.InZone()
    local id, pin = Tracked(), nil
    if not id then
        pin = Plain(Ask("IsSuperTrackingUserWaypoint")) and GamePin()
        if not pin then return true end
    end
    local here = T.Where()
    if not here then return false end
    local zone = T.ZoneOf(here) or here
    if pin then
        if (T.ZoneOf(pin.map) or pin.map) == zone then return true end
        local c, n, w = T.ToWorld(pin.map, pin.x, pin.y)        -- put on a neighbor's map or the continent's
        return c ~= nil and T.Nodes.InZone(zone, c, n, w)
    end
    local map = GetQuestUiMapID and Number(GetQuestUiMapID(id, true))      -- true: not its next step
    if map and map > 0 then return (T.ZoneOf(map) or map) == zone end
    for _, q in ipairs(C_QuestLog.GetQuestsOnMap and C_QuestLog.GetQuestsOnMap(zone) or {}) do
        if Plain(q.questID) == id then return true end
    end
    return false
end

-- The game can track other things than quests and pins; those have a name of their own.
function Way.Marked()
    local kind, K = Plain(Ask("GetHighestPrioritySuperTrackingType")), Enum.SuperTrackingType or {}
    local id = Tracked()
    if kind == nil then kind = id and K.Quest or Plain(Ask("IsSuperTrackingUserWaypoint")) and K.UserWaypoint or nil end
    if kind == nil then return nil end
    if kind == K.Quest then return id and Way.Clean(C_QuestLog.GetTitleForQuestID(id)) or "Quest" end
    if kind == K.UserWaypoint then return feature.active and pinned and shown and shown.name or "Map pin" end
    if kind == K.Corpse then return "Your corpse" end
    return Way.Clean((Ask("GetSuperTrackedItemName"))) or ""
end

questFeature = CF:NewFeature("map", {
    key = "questWaypoint", label = "Guide me to my quest", page = "waypoint", group = "Waypoint",
    tip = "Points to your tracked quest when you have no waypoint set. Requires Waypoint arrow.",
    options = {
        { key = "nearest", label = "Use the nearest quest if none is selected", default = true },
    },
    events = Way.QUEST_EVENTS,
    -- noPin: the game marks quests on its map itself, and a pin of ours would have it track that
    -- in the quest's place.
    Enable = function(f)
        Way.Seek(f, function(_, q)
            if q then Way.Offer("quest", 9, q.map, q.x, q.y, q.name, true) else Way.Offer("quest") end
        end)
    end,
    Changed = Look,
    Disable = function() Way.Offer("quest") end,
})
