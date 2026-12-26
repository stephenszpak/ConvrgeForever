-- Map & travel: what there is in a zone, in a panel of ours for the zone you're in and on
-- the world map for the one you look at. ZoneData.lua has the data (tools/zone_info.py says
-- where each kind is from); fishing skill is Fishing's, herbs and ore are T.Nodes'. What nobody knows says so or is left out.
--
-- Neighbours come from the game: on the continent's map it says which zone is at a point, so
-- a grid of points tells which touch. That's what touches, not where the road is.

local _, CF = ...
local W, D, T = CF.W, CF.Display, CF.Map
local Plain, Number = CF.Plain, T.Number
local GREY, RED, GREEN = "|cff999999", "|cffff6666", "|cff88dd88"

local CONTINENT, ZONE = 2, 3       -- Enum.UIMapType
local CITY = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }
local HERBALISM, MINING, FISHING = 182, 186, 356

local f
local panel, onMap
local fighting = false

---------------------------------------------------------------------------
-- The data, read once
---------------------------------------------------------------------------
local zones
local function Zones()
    if zones then return zones end
    zones = {}
    local function Of(map)
        map = tonumber(map)
        zones[map] = zones[map] or { places = {}, ships = {} }
        return zones[map]
    end
    for _, row in ipairs(T.INSTANCES) do
        local name, lo, hi, raid, maps = strsplit("|", row)
        for map in maps:gmatch("%d+") do
            table.insert(Of(map).places, { name = name, lo = tonumber(lo), hi = tonumber(hi), raid = raid == "r" })
        end
    end
    for _, row in ipairs(T.SHIPS) do
        local kind, side = strsplit("|", row)
        local stops = {}
        for map, place in row:gmatch("(%d+):([^|]+)") do stops[#stops + 1] = { map = tonumber(map), place = place } end
        for i, from in ipairs(stops) do
            for j, to in ipairs(stops) do
                if i ~= j then table.insert(Of(from.map).ships, { kind = kind, side = side, from = from.place, to = to }) end
            end
        end
    end
    return zones
end

---------------------------------------------------------------------------
-- Neighbours
---------------------------------------------------------------------------
local ACROSS, DOWN = 72, 48
local scans = {}        -- [continent] = { done, [map] = { [other map] = times they touch } }

local function Touch(scan, a, b)
    if not a or not b or a == b then return end
    scan[a], scan[b] = scan[a] or {}, scan[b] or {}
    scan[a][b] = (scan[a][b] or 0) + 1
    scan[b][a] = (scan[b][a] or 0) + 1
end

local function Scan(continent, done)
    local scan = { done = false }
    scans[continent] = scan
    local row, above = 0, {}
    local ticker
    ticker = f:Every(0.05, function()
        local left
        for i = 1, ACROSS do
            local info = C_Map.GetMapInfoAtPosition(continent, (i - 0.5) / ACROSS, (row + 0.5) / DOWN)
            local map = info and Number(info.mapID)
            if map == continent then map = nil end
            Touch(scan, map, left)
            Touch(scan, map, above[i])
            left, above[i] = map, map
        end
        row = row + 1
        if row >= DOWN then
            ticker:Cancel()
            scan.done = true
            done()
        end
    end)
end

-- Names of the zones it touches, or nil while that isn't known (yet).
local function Neighbours(map, done)
    local info = C_Map.GetMapInfo(map)
    local continent = info and Number(info.parentMapID)
    local above = continent and C_Map.GetMapInfo(continent)
    if not above or above.mapType ~= CONTINENT or not C_Map.GetMapInfoAtPosition then return nil end
    if not scans[continent] then Scan(continent, done) end
    local scan = scans[continent]
    if not scan.done or not scan[map] then return nil end
    local names = {}
    for other, times in pairs(scan[map]) do
        if times >= 2 then names[#names + 1] = T.MapName(other) end       -- once is a corner
    end
    table.sort(names)
    return #names > 0 and names or nil
end

---------------------------------------------------------------------------
-- The lines
---------------------------------------------------------------------------
-- Going through every spot in a zone takes a moment, so once each is enough.
local grows = {}
local function Grows(map)
    if grows[map] then return grows[map][1], grows[map][2] end
    local herbs, ore = {}, {}           -- the lowest skill first, as T.Nodes has them
    for _, n in ipairs(T.Nodes.Zone(map) or {}) do
        if n.kind == "herb" then herbs[#herbs + 1] = n elseif n.kind == "ore" then ore[#ore + 1] = n end
    end
    if #herbs + #ore > 0 then grows[map] = { herbs, ore } end
    return herbs, ore
end

local function Nodes(list, label, rank)
    if f:Opt("mine") and not rank then return end
    if #list == 0 then return GREY .. label .. "  not known|r" end
    local out = {}
    for _, n in ipairs(list) do
        out[#out + 1] = ("%s %s%d|r"):format((n.name:gsub(" Vein$", ""):gsub(" Deposit$", "")), not rank and GREY or rank < n.skill and RED or GREEN, n.skill)
    end
    return GREY .. label .. "|r  " .. table.concat(out, ", ")
end

local function Lines(map, done)
    local out, zone = {}, Zones()[map]
    local function Add(text) if text then out[#out + 1] = text end end
    if f:Opt("levels") then
        local lo, hi = T.Levels(map)
        if lo then Add(GREY .. "Level|r  " .. T.LevelText(lo, hi))
        elseif not CITY[map] then Add(GREY .. "Level  not known|r") end
    end
    if zone and f:Opt("places") then
        local dungeons, raids = {}, {}
        for _, p in ipairs(zone.places) do
            table.insert(p.raid and raids or dungeons, p.name .. " " .. T.LevelText(p.lo, p.hi))
        end
        if #dungeons > 0 then Add(GREY .. "Dungeons|r  " .. table.concat(dungeons, ", ")) end
        if #raids > 0 then Add(GREY .. "Raids|r  " .. table.concat(raids, ", ")) end
    end
    if f:Opt("fishing") then
        local need, rank = T.FishingNeed(map), T.Skill(FISHING)
        if rank or not f:Opt("mine") then
            if need then Add(("%sFishing|r  %s%d|r"):format(GREY, not rank and "|cffffffff" or rank < need and RED or GREEN, need))
            elseif not CITY[map] then Add(GREY .. "Fishing  not known|r") end
        end
    end
    if f:Opt("nodes") and T.Nodes and T.Nodes.Zone and not CITY[map] then
        local herbalism, mining = T.Skill(HERBALISM), T.Skill(MINING)
        local herbs, ore = {}, {}
        if herbalism or mining or not f:Opt("mine") then herbs, ore = Grows(map) end
        Add(Nodes(herbs, "Herbs", herbalism))
        Add(Nodes(ore, "Ore", mining))
    end
    if f:Opt("travel") then
        local near = Neighbours(map, done)
        if near then Add(GREY .. "Next to|r  " .. table.concat(near, ", ")) end
        local side = Plain(UnitFactionGroup("player"))
        side = side == "Alliance" and "A" or side == "Horde" and "H"
        for _, s in ipairs(zone and zone.ships or {}) do
            if s.side == "N" or not side or s.side == side then
                local name = T.MapName(s.to.map)
                local where = name and name ~= s.to.place and s.to.map ~= map and s.to.place .. ", " .. name or s.to.place
                Add(("%s%s|r  %s to %s"):format(GREY, s.kind, s.from, where))
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- A box with a title and the lines
---------------------------------------------------------------------------
local function Dress(box)
    box.title = box:CreateFontString(nil, "OVERLAY")
    box.title:SetPoint("TOPLEFT", 8, -7)
    box.title:SetJustifyH("LEFT")
    box.text = box:CreateFontString(nil, "OVERLAY")
    box.text:SetPoint("TOPLEFT", box.title, "BOTTOMLEFT", 0, -4)
    box.text:SetJustifyH("LEFT")
    box.text:SetWordWrap(true)
    function box:Restyle()
        local look, size = D.Look(), f:Opt("size")
        D.Paint(self, look)
        D.SetFont(self.title, look, size + 2)
        D.SetFont(self.text, look, size)
        self.title:SetTextColor(look.accent[1], look.accent[2], look.accent[3])
        self.text:SetSpacing(3)
        local width = size * 21
        self:SetWidth(width + 16)
        self.text:SetWidth(width)
    end
    function box:Fill(map, done)
        self.map = map
        self.title:SetText(T.MapName(map) or "")
        self.text:SetText(table.concat(Lines(map, done), "\n"))
        self:SetHeight(self.title:GetStringHeight() + self.text:GetStringHeight() + 20)
    end
    W.OnSkinChanged(function()
        box:Restyle()
        if box.map then box:Fill(box.map, function() end) end
    end)
    box:Restyle()
    return box
end

---------------------------------------------------------------------------
-- The panel for where you are
---------------------------------------------------------------------------
-- The zone a map belongs to: a cave or a town may have a map of its own.
local function ZoneOf(map)
    for _ = 1, 5 do
        local info = map and C_Map.GetMapInfo(map)
        if not info then return nil end
        if info.mapType == ZONE then return map end
        map = Number(info.parentMapID)
    end
end

local preview = false
local Update
local function Again() Update() end

local function MakePanel()
    panel = CreateFrame("Frame", "ConvrgeForeverZoneInfo", UIParent, "BackdropTemplate")
    panel:SetFrameStrata("LOW")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(false)
    panel:Hide()
    Dress(panel)
    CF.Layout.Register("map.zoneInfo", {
        frame = panel, label = "Zone info", default = { "TOPRIGHT", "TOPRIGHT", -20, -240 }, place = true, edge = "TOP",
        active = function() return f.active and f:Opt("panel") end,
        preview = function(on) preview = on; Update() end,
    })
end

function Update()
    local want = f.active and f:Opt("panel")
    if want and not panel then MakePanel() end
    if panel then
        local map = want and not (f:Opt("combat") and fighting and not preview)
            and not (IsInInstance and IsInInstance() and not preview) and ZoneOf(Number(C_Map.GetBestMapForUnit("player")))
        if preview and want and not map then map = 1411 end
        if map then panel:Fill(map, Again) end
        panel:SetShown(map and true or false)
    end
    if onMap then onMap.map = nil end       -- filled again at the next look
end

---------------------------------------------------------------------------
-- On the world map
---------------------------------------------------------------------------
local CORNERS = { BOTTOMLEFT = { 8, 28 }, BOTTOMRIGHT = { -8, 28 }, TOPLEFT = { 8, -40 }, TOPRIGHT = { -8, -40 } }
local function PlaceOnMap()
    local c = f:Opt("corner")
    local at = CORNERS[c] or CORNERS.BOTTOMLEFT
    onMap:ClearAllPoints()
    onMap:SetPoint(CORNERS[c] and c or "BOTTOMLEFT", at[1], at[2])
end

local function Look(shown, hover)
    if not f:Opt("map") then
        if onMap then onMap:Hide() end
        return
    end
    if not onMap then
        onMap = T.Front("zoneInfo")
        if not onMap then return end
        Dress(onMap)
        PlaceOnMap()
    end
    local map = hover or shown
    local info = C_Map.GetMapInfo(map)
    if not info or info.mapType ~= ZONE or (f:Opt("combat") and fighting) then onMap:Hide() return end
    if onMap.map ~= map then onMap:Fill(map, Again) end
    onMap:Show()
end

f = CF:NewFeature("map", {
    key = "zoneInfo", label = "Zone info", page = "zone",
    tip = "What there is in a zone: levels, dungeons, fishing, herbs and ore with the skill each needs, and where you can go from it. "
        .. "In a panel for the zone you're in (move it with /cf move), on the world map for the zone you look at, or both.",
    options = {
        { key = "panel", label = "Panel for the zone you're in", default = true },
        { key = "map", label = "On the world map", default = true },
        { key = "corner", label = "Corner of the map", kind = "choice", default = "BOTTOMLEFT",
          choices = { { "TOPLEFT", "Top left" }, { "TOPRIGHT", "Top right" }, { "BOTTOMLEFT", "Bottom left" }, { "BOTTOMRIGHT", "Bottom right" } },
          when = function(self) return self:Opt("map") end },
        { key = "combat", label = "Hide in combat", default = true },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 20, step = 1, big = 3, default = 11 },
        { key = "levels", label = "Levels", default = true },
        { key = "places", label = "Dungeons and raids", default = true },
        { key = "fishing", label = "Fishing skill", default = true },
        { key = "nodes", label = "Herbs and ore", default = true },
        { key = "mine", label = "Only for professions you have", default = true },
        { key = "travel", label = "Where you can go", default = true },
        { kind = "note", label = "\"Next to\" is what touches on the map: there can be mountains in between. Boats and zeppelins are your faction's and the neutral ones. "
            .. "Green is a skill you have, red one you don't have yet. Herbs and ore are where Classic has them." },
    },
    events = {
        ZONE_CHANGED_NEW_AREA = Again, PLAYER_ENTERING_WORLD = Again, PLAYER_LEVEL_UP = Again, SKILL_LINES_CHANGED = Again,
        PLAYER_REGEN_DISABLED = function() fighting = true; Update() end,
        PLAYER_REGEN_ENABLED = function() fighting = false; Update() end,
    },
    Enable = function()
        fighting = InCombatLockdown() and true or false
        Update()
        T.Watching()
    end,
    Changed = function()
        if panel then panel:Restyle() end
        if onMap then onMap:Restyle(); PlaceOnMap() end
        Update()
        T.Watching()
    end,
    Disable = function()
        for continent, scan in pairs(scans) do if not scan.done then scans[continent] = nil end end
        if panel then panel:Hide() end
        if onMap then onMap:Hide() end
        T.Watching()
    end,
})
T.Watch(f, Look)
