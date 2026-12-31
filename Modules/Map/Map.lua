-- Map & Travel: the world map, places, waypoints, flights and boats, herbs and ore. This file is
-- the module, its pages and what the features share; the features are in the other files here,
-- each made with CF:NewFeature("map", { page = ... }).
--
-- Positions are either on a map (uiMapID, x, y from 0 to 1, down from the top left) or in the
-- world (continent, north, west, in yards). UnitPosition gives the world kind.
--
--   T.Where()                   map, x, y of the player (nil where the game won't say)
--   T.WorldPos()                continent, north, west of the player
--   T.ToWorld(map, x, y)        continent, north, west
--   T.ToMap(map, c, n, w)       x, y on that map (nil on another continent; can be outside 0-1)
--   T.Yards(map, x, y)          how far the player is, then north and west difference in yards
--   T.MapName(map)              its name
--   T.ZoneOf(map)               the zone it belongs to (nil for a continent)
--   T.Go(map, x, y, name, info) the one way to point somewhere: Waypoint.lua takes this over
--   T.Command(word, fn, usage)  a word after /cf
--   T.Layer(f, draw, options)   our own frame over the world map, for a feature; see below
--   T.Mini(f)                   pins on the minimap, for a feature; see below
--   T.MiniView()                what the minimap shows: continent, north, west of its middle, the yards
--                               and the pixels from there to its rim, cos and sin of its turn (nil
--                               while north is up), and whether it's square
--
-- Nothing is added to the game's own pin pools or data providers: running our code in them
-- taints the map. Our frames are children of its canvas and follow it through hooks.

local _, CF = ...
local M = CF:NewModule("map", {
    title = "Map & Travel",
    short = "World map, waypoints, flights and gathering",
    description = "World map upgrades, waypoints, flight and boat timers, and herb, ore and chest locations.",
    group = "world",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})
local T = {}
CF.Map = T
local Plain = CF.Plain

M.pages = {}
for _, t in ipairs({
    { "world", "World Map" },
    { "places", "Places" },
    { "zone", "Zone Info" },
    { "waypoint", "Waypoint" },
    { "travel", "Flights & Boats" },
    { "objects", "Herbs, Ore & Chests" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("map", { key = t[1], label = t[2], note = t[3] })
end

-- T.Command("way", fn, "/cf way x y"): fn(rest) for "/cf way ..." and "/cf map way ...".
T.commands, T.usage = {}, {}
function T.Command(word, fn, usage)
    T.commands[word], CF.words[word] = fn, "map"
    T.usage[#T.usage + 1] = usage
end
function M:slash(msg)
    local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
    local fn = T.commands[word:lower()]
    if fn then fn(rest) elseif word == "" then CF.Open("map") else CF.Print(table.concat(T.usage, ", "), M.title) end
end

local function Number(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
T.Number = Number

---------------------------------------------------------------------------
-- Positions
---------------------------------------------------------------------------
local rects = {}      -- [map] = { continent, north, west, height, width } of its top left corner
local function Rect(map)
    local r = rects[map]
    if r ~= nil then return r or nil end
    if not (C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local c1, a = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(0, 0))
    local _, b = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(1, 1))
    if c1 and a and b and a.x ~= b.x and a.y ~= b.y then
        r = { c1, a.x, a.y, a.x - b.x, a.y - b.y }
    end
    rects[map] = r or false
    return r
end

function T.ToWorld(map, x, y)
    local r = map and Rect(map)
    if r and x and y then return r[1], r[2] - y * r[4], r[3] - x * r[5] end
end

function T.ToMap(map, continent, north, west)
    local r = map and Rect(map)
    if r and north and west and r[1] == continent then return (r[3] - west) / r[5], (r[2] - north) / r[4] end
end

function T.Where()
    local map = Number(C_Map.GetBestMapForUnit("player"))
    if not map then return end
    local pos = C_Map.GetPlayerMapPosition(map, "player")
    local x, y = pos and Number(pos.x), pos and Number(pos.y)
    if not x or not y or (x == 0 and y == 0) then return map end
    return map, x, y
end

function T.WorldPos()
    local north, west, _, continent = UnitPosition("player")
    north, west, continent = Number(north), Number(west), Number(continent)
    if north and west and continent then return continent, north, west end
    return T.ToWorld(T.Where())
end

function T.Yards(map, x, y)
    local c, n, w = T.WorldPos()
    local tc, tn, tw = T.ToWorld(map, x, y)
    if not c or c ~= tc then return end
    local dn, dw = tn - n, tw - w
    return math.sqrt(dn * dn + dw * dw), dn, dw
end

-- The zone a map belongs to: a cave or a town may have a map of its own.
function T.ZoneOf(map)
    for _ = 1, 5 do
        local info = map and C_Map.GetMapInfo(map)
        if not info then return nil end
        if info.mapType == 3 then return map end        -- 3: a zone (Enum.UIMapType.Zone)
        map = Number(info.parentMapID)
    end
end

function T.MapName(map)
    local info = map and C_Map.GetMapInfo(map)
    return info and Plain(info.name)
end

function T.Go(map, x, y)
    if not (UiMapPoint and C_Map.SetUserWaypoint and C_Map.CanSetUserWaypointOnMap(map)) then return false end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map, x, y))
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
    return true
end

---------------------------------------------------------------------------
-- Over the world map
--
--   local layer = T.Layer(f, function(layer, map) ... end, { at = "AREA_POI" })
--                             at: as high as the game's own pins of that kind (PIN_FRAME_LEVEL_<at> in
--                             its Blizzard_WorldMap.lua; without it, over its places and under its
--                             quests), or level = a number over the map's picture, under everything
--   layer:Pin(x, y, size)     a button there, the same size on screen at any zoom: .icon is a
--                             texture filling it; set .OnTip(pin, GameTooltip), .OnPress(pin, button)
--   layer:Texture(x, y, w, h) a texture in the map's own units (0 to 1), growing with the zoom
--   layer:Refresh()           draw again (does nothing while the map is shut)
-- draw runs while the feature is on, each time the map opens or changes; everything handed out
-- before is taken back first. Call layer:Refresh() from Changed and Disable.
---------------------------------------------------------------------------
local layers, hooked = {}, false

local function Canvas() return WorldMapFrame and WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas() end
local function Zoom() return Number(WorldMapFrame:GetCanvasScale()) or 1 end

local function Put(pin)
    local canvas, scale = pin:GetParent(), 1 / math.max(0.01, Zoom())
    local w, h = canvas:GetSize()
    pin:SetScale(scale)
    pin:ClearAllPoints()
    pin:SetPoint("CENTER", canvas, "TOPLEFT", pin.x * w / scale, -pin.y * h / scale)
end

local LayerMeta = {}
LayerMeta.__index = LayerMeta

function LayerMeta:Clear()
    for i = 1, self.used do self.pins[i]:Hide() end
    for i = 1, self.drawn do self.textures[i]:Hide() end
    self.used, self.drawn = 0, 0
end

-- The game's pins are at 2000 and up, the parts you've explored among the lowest of them.
function LayerMeta:Level()
    if self.level then return Canvas():GetFrameLevel() + self.level end
    local levels = WorldMapFrame.GetPinFrameLevelsManager and WorldMapFrame:GetPinFrameLevelsManager()
    return levels and Number(levels:GetFrameLevelStart("PIN_FRAME_LEVEL_" .. (self.at or "MAP_LINK"))) or 2025
end

function LayerMeta:Refresh()
    if not self.frame then return end
    self:Clear()
    local on = self.feature.active and WorldMapFrame:IsShown()
    self.frame:SetShown(on and true or false)
    if on then self.frame:SetFrameLevel(self:Level()) end
    local map = on and Number(WorldMapFrame:GetMapID())
    if map then CF.Try("map layer " .. self.feature.key, self.draw, self, map) end
end

function LayerMeta:Pin(x, y, size)
    self.used = self.used + 1
    local pin = self.pins[self.used]
    if not pin then
        pin = CreateFrame("Button", nil, self.frame)
        pin:RegisterForClicks("AnyUp")
        pin.icon = pin:CreateTexture(nil, "ARTWORK")
        pin.icon:SetAllPoints()
        pin:SetScript("OnEnter", function(p)
            if not p.OnTip then return end
            GameTooltip:SetOwner(p, "ANCHOR_RIGHT")
            p.OnTip(p, GameTooltip)
            GameTooltip:Show()
        end)
        pin:SetScript("OnLeave", GameTooltip_Hide)
        pin:SetScript("OnClick", function(p, button) if p.OnPress then p.OnPress(p, button) end end)
        self.pins[self.used] = pin
    end
    pin.x, pin.y, pin.OnTip, pin.OnPress, pin.data = x, y, nil, nil, nil
    pin.icon:SetTexture(nil)
    pin.icon:SetTexCoord(0, 1, 0, 1)
    pin.icon:SetVertexColor(1, 1, 1, 1)
    pin.icon:SetDesaturated(false)
    pin:SetAlpha(1)
    pin:SetSize(size or 16, size or 16)
    pin:EnableMouse(true)
    Put(pin)
    pin:Show()
    return pin
end

function LayerMeta:Texture(x, y, w, h)
    self.drawn = self.drawn + 1
    local t = self.textures[self.drawn]
    if not t then
        t = self.frame:CreateTexture(nil, "ARTWORK")
        self.textures[self.drawn] = t
    end
    local cw, ch = self.frame:GetSize()
    t:SetTexture(nil)
    t:SetTexCoord(0, 1, 0, 1)
    t:SetVertexColor(1, 1, 1, 1)
    t:SetDesaturated(false)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", self.frame, "TOPLEFT", x * cw, -y * ch)
    t:SetSize(w * cw, h * ch)
    t:Show()
    return t
end

local function Attach(layer)
    local canvas = Canvas()
    if layer.frame or not canvas then return end
    layer.frame = CreateFrame("Frame", nil, canvas)
    layer.frame:SetAllPoints(canvas)
    layer.frame:Hide()
    layer:Refresh()
end

local function Redraw() for _, l in ipairs(layers) do l:Refresh() end end
local function Follow()
    if hooked or not Canvas() then return end
    hooked = true
    WorldMapFrame:HookScript("OnShow", Redraw)
    WorldMapFrame:HookScript("OnHide", Redraw)
    hooksecurefunc(WorldMapFrame, "OnMapChanged", function() if WorldMapFrame:IsShown() then Redraw() end end)
    hooksecurefunc(WorldMapFrame, "OnCanvasSizeChanged", function() if WorldMapFrame:IsShown() then Redraw() end end)
    hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function()
        for _, l in ipairs(layers) do
            for i = 1, l.used do Put(l.pins[i]) end
        end
    end)
    for _, l in ipairs(layers) do Attach(l) end
end

function T.Layer(f, draw, options)
    local layer = setmetatable({ feature = f, draw = draw, level = options and options.level, at = options and options.at, pins = {}, textures = {}, used = 0, drawn = 0 }, LayerMeta)
    layers[#layers + 1] = layer
    if hooked then Attach(layer) else Follow() end
    return layer
end
CF.On("PLAYER_LOGIN", Follow)
CF.On("ADDON_LOADED", function() if not hooked then Follow() end end)      -- the map can load later

---------------------------------------------------------------------------
-- On the minimap
--
--   local mini = T.Mini(f)
--   mini:Set(list)      list = { { c, n, w, icon = , size = , color = { r, g, b }, tip = fn(entry,
--                       GameTooltip), press = fn(entry, button), edge = true (kept at the rim) }, ... }
--   mini:Clear()        from Disable
--   mini.Yield = fn(entry)   yards around you in which the game marks that spot by itself, or nil.
--                       Closer than that our pin is out of the way of the game's; it's back a bit
--                       further out, so it doesn't flicker at the edge.
-- One updater moves all of them, a few times a second, only while something is set.
---------------------------------------------------------------------------
local minis, mover = {}, nil
local BACK = 1.1           -- times the range: where a pin that made way comes back
local MiniMeta = {}
MiniMeta.__index = MiniMeta

local function Square()
    local shape = GetMinimapShape and GetMinimapShape()
    return shape == "SQUARE"
end

-- The minimap still notices the mouse under a pin. The game refuses to change this in combat, on
-- any frame, so a pin first needed in a fight gets it afterwards.
local function LetThrough()
    for _, m in ipairs(minis) do
        for _, pin in ipairs(m.pins) do
            if not pin.through then
                pin.through = true
                pin:SetPropagateMouseMotion(true)
            end
        end
    end
end

local function MiniPin(self, i)
    local pin = self.pins[i]
    if pin then return pin end
    pin = CreateFrame("Button", nil, Minimap)
    pin:SetFrameLevel(Minimap:GetFrameLevel() + 4)
    pin:RegisterForClicks("AnyUp")
    self.pins[i] = pin
    CF.AfterCombat("map.minipins", LetThrough)
    pin.icon = pin:CreateTexture(nil, "OVERLAY")
    pin.icon:SetAllPoints()
    pin:SetScript("OnEnter", function(p)
        local e = p.entry
        if not (e and e.tip) then return end
        GameTooltip:SetOwner(p, "ANCHOR_LEFT")
        e.tip(e, GameTooltip)
        GameTooltip:Show()
    end)
    pin:SetScript("OnLeave", GameTooltip_Hide)
    pin:SetScript("OnClick", function(p, button) if p.entry and p.entry.press then p.entry.press(p.entry, button) end end)
    return pin
end

local function Spot(e)
    e.spot = e.spot or e[1] .. ":" .. e[2] .. ":" .. e[3]
    return e.spot
end

-- far is how much of the minimap's radius it's away: outside it the game shows nothing either.
local function MakesWay(m, e, yards, far)
    if not m.Yield then return false end
    local spot, range = Spot(e), m.Yield(e)
    local away = range and far <= 0.95 and yards < (m.away[spot] and range * BACK or range) or false
    m.away[spot] = away or nil
    return away
end

function T.MiniView()
    local c, n, w = T.WorldPos()
    local radius = C_Minimap and C_Minimap.GetViewRadius and Number(C_Minimap.GetViewRadius())
    local turn = Plain(GetCVar("rotateMinimap")) == "1" and Number(GetPlayerFacing()) or nil
    return c, n, w, radius, Minimap:GetWidth() / 2, turn and math.cos(turn), turn and math.sin(turn), Square()
end

local function Move()
    local c, n, w, radius, half, cos, sin, square = T.MiniView()
    for _, m in ipairs(minis) do
        local used = 0
        if c and radius and radius > 0 and m.feature.active then
            for _, e in ipairs(m.list) do
                local right, up = (w - e[3]) / radius, (e[2] - n) / radius
                if cos then right, up = right * cos + up * sin, up * cos - right * sin end
                local far = square and math.max(math.abs(right), math.abs(up)) or math.sqrt(right * right + up * up)
                if e[1] == c and (far <= 0.95 or e.edge)
                    and not MakesWay(m, e, math.sqrt((w - e[3]) ^ 2 + (e[2] - n) ^ 2), far) then
                    if far > 0.95 then right, up = right * 0.95 / far, up * 0.95 / far end
                    used = used + 1
                    local pin = MiniPin(m, used)
                    if pin.entry ~= e then
                        pin.entry = e
                        pin:SetSize(e.size or 12, e.size or 12)
                        pin.icon:SetTexture(e.icon)
                        if e.coords then pin.icon:SetTexCoord(unpack(e.coords)) else pin.icon:SetTexCoord(0, 1, 0, 1) end
                        local col = e.color
                        pin.icon:SetVertexColor(col and col[1] or 1, col and col[2] or 1, col and col[3] or 1)
                        pin:EnableMouse(e.tip ~= nil or e.press ~= nil)
                    end
                    pin:SetAlpha(e.alpha or 1)
                    pin:ClearAllPoints()
                    pin:SetPoint("CENTER", Minimap, "CENTER", right * half, up * half)
                    pin:Show()
                end
            end
        end
        for i = used + 1, #m.pins do m.pins[i]:Hide() end
        m.shown = used
    end
end

local function Moving()
    local any
    for _, m in ipairs(minis) do any = any or #m.list > 0 end
    if any and not mover then
        mover = CreateFrame("Frame", nil, Minimap)
        mover.wait = 0
        mover:SetScript("OnUpdate", function(self, elapsed)
            self.wait = self.wait - elapsed
            if self.wait <= 0 then self.wait = 0.05; Move() end
        end)
    end
    if mover then mover:SetShown(any and true or false) end
end

function MiniMeta:Set(list)
    self.list = list or {}
    -- The same spots in a new list stay as they were.
    local was = self.away
    self.away = {}
    if next(was) then for _, e in ipairs(self.list) do self.away[Spot(e)] = was[Spot(e)] end end
    for _, p in ipairs(self.pins) do p.entry = nil end
    Moving()
    Move()
end
function MiniMeta:Clear() self:Set({}) end

function T.Mini(f)
    local m = setmetatable({ feature = f, list = {}, pins = {}, away = {}, shown = 0 }, MiniMeta)
    minis[#minis + 1] = m
    return m
end
