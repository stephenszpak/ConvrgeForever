-- Map & travel: the trail, small dots on the world map and the minimap from you to the place
-- that's followed (T.Way.Follow), and paler ones on to the next stops of a route.
--
-- The game gives no path, only where the next step is, so the dots go in a straight line. They're
-- counted from the far end: they stay where they are while you walk, and you run over them.

local _, CF = ...
local T, Way = CF.Map, CF.Map.Way
local Number = T.Number
local DOT = "Interface\\AddOns\\ConvrgeForever\\Media\\Trail"
local MOST = 50               -- dots to a line on the world map; longer ones are spread out
local STOPS = 3               -- how many stops of a route it goes on to
local PALE = 0.5
local RIM = 0.93              -- as far out as they go on the minimap
local FROM_YOU, FROM_PLACE = 12, 9      -- pixels left free around both ends

local feature, layer, driver
local legs, used = {}, 0      -- { n, w, n2, w2, alpha }: from the far end to the near one, yards
local continent               -- they're on
local going                   -- the target they lead to

local function Leg(n, w, n2, w2, alpha)
    used = used + 1
    local l = legs[used] or {}
    legs[used] = l
    l[1], l[2], l[3], l[4], l[5] = n, w, n2, w2, alpha
end

local function Lay(c, n, w)
    used, continent = 0, c
    local t = going
    if not (c and t and t.c == c) then return end
    Leg(t.n, t.w, n, w, 1)
    local r = t.route and T.Route and feature:Opt("stops") and T.Route.Current()
    if not (r and r.at) then return end
    local n1, w1 = t.n, t.w
    for i = r.at + 1, r.at + STOPS do
        local s = r.stops[i]
        local c2, n2, w2 = nil, nil, nil
        if s then c2, n2, w2 = T.ToWorld(s.map, s.x, s.y) end
        if c2 ~= c then return end
        Leg(n2, w2, n1, w1, PALE)
        n1, w1 = n2, w2
    end
end

---------------------------------------------------------------------------
-- On the world map
---------------------------------------------------------------------------
-- The part of a line that lies in 0 to 1, as fractions of the line.
local function Within(a, d, from, to)
    if d == 0 then
        if a < 0 or a > 1 then return 1, 0 end
        return from, to
    end
    local s, e = -a / d, (1 - a) / d
    if s > e then s, e = e, s end
    return math.max(from, s), math.min(to, e)
end

local function DrawMap(l, map)
    if not feature:Opt("world") then return end
    local wide, high = l.frame:GetSize()
    local zoom = Number(WorldMapFrame:GetCanvasScale()) or 1
    local size, space, c = feature:Opt("size"), feature:Opt("space"), feature:Opt("color")
    for i = 1, used do
        local leg = legs[i]
        local x, y = T.ToMap(map, continent, leg[1], leg[2])
        local x2, y2 = T.ToMap(map, continent, leg[3], leg[4])
        if x and x2 then
            local dx, dy = x2 - x, y2 - y
            local long = math.sqrt((dx * wide) ^ 2 + (dy * high) ^ 2) * zoom
            if long > FROM_YOU + FROM_PLACE then
                local from, to = Within(x, dx, FROM_PLACE / long, 1 - (i == 1 and FROM_YOU or FROM_PLACE) / long)
                from, to = Within(y, dy, from, to)
                local step = space / long
                if to > from then step = step * math.max(1, math.ceil((to - from) / step / MOST)) end
                for k = math.ceil(from / step), math.floor(to / step) do
                    local dot = l:Pin(x + dx * k * step, y + dy * k * step, size)
                    dot:EnableMouse(false)
                    dot.icon:SetTexture(DOT)
                    dot.icon:SetVertexColor(c[1], c[2], c[3])
                    dot:SetAlpha(leg[5])
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- On the minimap: textures in one frame, moved in one go
---------------------------------------------------------------------------
local mini, dots, out = nil, {}, 0
local look = 0                -- goes up when their size or color changes

local function DotAt(right, up, alpha)
    out = out + 1
    local d = dots[out]
    if not d then
        d = mini:CreateTexture(nil, "ARTWORK")
        d:SetTexture(DOT)
        dots[out] = d
    end
    if d.look ~= look then
        d.look = look
        local size, c = feature:Opt("size"), feature:Opt("color")
        d:SetSize(size, size)
        d:SetVertexColor(c[1], c[2], c[3])
    end
    d:SetAlpha(alpha)
    d:ClearAllPoints()
    d:SetPoint("CENTER", mini, "CENTER", right, up)
    d:Show()
end

local function DrawMini(c, n, w, radius, half, cos, sin, square)
    local before = out
    out = 0
    if c and c == continent and radius and radius > 0 and half > 0 and feature:Opt("mini") then
        local scale, rim = half / radius, half * RIM
        local round = square and rim * 1.4143 or rim
        for i = 1, used do
            local leg = legs[i]
            -- pixels from the middle, x to the right
            local x, y = (w - leg[2]) * scale, (leg[1] - n) * scale
            local dx, dy = (w - leg[4]) * scale - x, (leg[3] - n) * scale - y
            local long = math.sqrt(dx * dx + dy * dy)
            if long > FROM_YOU then
                dx, dy = dx / long, dy / long
                -- where the line runs inside a circle around you
                local mid = -(x * dx + y * dy)
                local side = round * round - (x * x + y * y - mid * mid)
                if side > 0 then
                    side = math.sqrt(side)
                    local space = feature:Opt("space")
                    local from, to = math.max(FROM_PLACE, mid - side), math.min(long - (i == 1 and FROM_YOU or FROM_PLACE), mid + side)
                    for k = math.ceil(from / space), math.floor(to / space) do
                        local right, up = x + dx * k * space, y + dy * k * space
                        if cos then right, up = right * cos + up * sin, up * cos - right * sin end
                        if not square or math.max(math.abs(right), math.abs(up)) <= rim then DotAt(right, up, leg[5]) end
                    end
                end
            end
        end
    end
    for i = out + 1, before do dots[i]:Hide() end
end

---------------------------------------------------------------------------
-- Keeping up. The minimap is done again only when you moved or turned, or it was zoomed.
---------------------------------------------------------------------------
local function Tick(self, elapsed)
    self.wait, self.look = self.wait - elapsed, self.look - elapsed
    if self.wait > 0 then return end
    self.wait = 0.04
    if self.look <= 0 then
        self.look = 0.25
        going = Way.Follow()
        self.fresh = true
    end
    if not going and used == 0 and out == 0 then return end
    local c, n, w, radius, half, cos, sin, square = T.MiniView()
    if not (self.fresh or n ~= self.n or w ~= self.w or radius ~= self.radius or cos ~= self.cos or sin ~= self.sin) then return end
    local fresh = self.fresh
    self.fresh, self.n, self.w, self.radius, self.cos, self.sin = nil, n, w, radius, cos, sin
    Lay(c, n, w)
    DrawMini(c, n, w, radius, half, cos, sin, square)
    if fresh and WorldMapFrame:IsShown() then
        local zoom = Number(WorldMapFrame:GetCanvasScale())
        if n ~= self.mapN or w ~= self.mapW or zoom ~= self.zoom or going ~= self.going then
            self.mapN, self.mapW, self.zoom, self.going = n, w, zoom, going
            layer:Refresh()
        end
    end
end

local function Again()
    look = look + 1
    driver.wait, driver.look, driver.mapN = 0, 0, nil
    layer:Refresh()
end

feature = CF:NewFeature("map", {
    key = "trail", label = "Trail of dots", page = "waypoint", group = "Waypoint",
    tip = "Small dots on the world map and the minimap, from you to your waypoint, or to the quest you're tracking (else the nearest one). "
        .. "Needs no other switch. A straight line: the game doesn't tell addons where the roads are.",
    options = {
        { key = "world", label = "On the world map", default = true },
        { key = "mini", label = "On the minimap", default = true },
        { key = "size", label = "Dot size", kind = "stepper", min = 3, max = 14, step = 1, big = 4, default = 7 },
        { key = "space", label = "Space between them", kind = "stepper", min = 8, max = 40, step = 1, big = 5, default = 13 },
        { key = "color", label = "Color", kind = "color", default = Way.BLUE },
        { key = "stops", label = "On to the next stops of a route", tip = "Paler, up to three stops ahead.", default = true },
    },
    events = Way.QUEST_EVENTS,
    Enable = function(f)
        if not mini then
            mini = CreateFrame("Frame", nil, Minimap)
            mini:SetAllPoints(Minimap)
            mini:EnableMouse(false)
            layer = T.Layer(f, DrawMap, { at = "DIG_SITE" })     -- over the explored parts, under every kind of pin
            driver = CreateFrame("Frame", nil, UIParent)
            driver:SetScript("OnUpdate", Tick)
            Way.trail = { dots = dots, layer = layer }
        end
        mini:SetFrameLevel(Minimap:GetFrameLevel() + 1)          -- pins of ours are higher
        mini:Show()
        driver:Show()
        Again()
        Way.Seek(f)
    end,
    Changed = Again,
    Disable = function()
        if not driver then return end
        driver:Hide()
        mini:Hide()
        used, going = 0, nil
        layer:Refresh()
    end,
})
