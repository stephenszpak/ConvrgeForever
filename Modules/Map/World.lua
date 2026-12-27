-- Map & travel: the world map itself. What's drawn on it here is ours, in our own frames
-- over it (T.Layer) or in front of it (T.Front): the game's pins and pools are left alone.
-- The map's size isn't something we offer: scaling it from here makes the game work out its
-- pins in our code, which taints them (see `noScale` in Modules/UI/Windows.lua).
--
--   T.Front(name)                a frame of ours in front of the map, for text
--   T.Watch(f, fn)               fn(shown, hover, x, y) a few times a second while the map is
--                                open and f is on: the map shown, the one under the mouse on it
--                                (nil for none) and the mouse's place (nil off the map)
--   T.Levels(map)                from, to (nil when nobody knows)
--   T.LevelText(from, to)        "10-20" in the color it has for your level
--   T.FishingNeed(map)           Fishing skill at which nothing gets away
--   T.Skill(line)                your rank in a profession: 182 Herbalism, 186 Mining, 356 Fishing

local _, CF = ...
local W, D, T = CF.W, CF.Display, CF.Map
local M = CF.modules.map
local Number = T.Number
local floor = math.floor

---------------------------------------------------------------------------
-- What's known of a zone
---------------------------------------------------------------------------
function T.Levels(map)
    if C_Map.GetMapLevels then
        local lo, hi = C_Map.GetMapLevels(map)
        lo, hi = Number(lo), Number(hi)
        if lo and hi and lo > 0 and hi > 0 then return lo, hi, true end     -- the client knows: it wins
    end
    local r = T.ZONE_LEVELS and T.ZONE_LEVELS[map]
    if r then return r[1], r[2] end
end

local function Hex(c) return ("ff%02x%02x%02x"):format(floor(c.r * 255 + 0.5), floor(c.g * 255 + 0.5), floor(c.b * 255 + 0.5)) end
function T.LevelText(lo, hi)
    local text = lo == hi and tostring(lo) or lo .. "-" .. hi
    local level = Number(UnitLevel("player"))
    if not level then return text end
    if level >= lo and level <= hi then return "|cffffff00" .. text .. "|r" end
    local color = GetQuestDifficultyColor and GetQuestDifficultyColor(level < lo and lo or hi)
    return color and "|c" .. Hex(color) .. text .. "|r" or text
end

function T.FishingNeed(map)
    local name = T.MapName(map)
    local zone = name and CF.FISH_ZONES and CF.FISH_ZONES[name]
    local need = zone and zone.skill
    local fishing = CF.modules.fishing
    local got = name and fishing and fishing.db and fishing.db.learned and fishing.db.learned[name]     -- a fish that got away
    if got and (not need or got >= need) then need = got + 1 end
    return need
end

function T.Skill(line)
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local ids = { GetProfessions() }
    for i = 1, 6 do
        if ids[i] then
            local _, _, rank, _, _, _, skill, bonus = GetProfessionInfo(ids[i])
            if skill == line then return (Number(rank) or 0) + (Number(bonus) or 0) end
        end
    end
end

---------------------------------------------------------------------------
-- In front of the map
---------------------------------------------------------------------------
local fronts = {}
function T.Front(name)
    if fronts[name] then return fronts[name] end
    local box = WorldMapFrame and WorldMapFrame.GetCanvasContainer and WorldMapFrame:GetCanvasContainer()
    if not box then return nil end
    local front = CreateFrame("Frame", nil, box, "BackdropTemplate")
    front:SetFrameStrata("HIGH")
    front:EnableMouse(false)
    front:SetSize(10, 10)
    front:Hide()
    fronts[name] = front
    return front
end

local watching, eye = {}, nil
local function Look()
    local shown = Number(WorldMapFrame:GetMapID())
    if not shown then return end
    local x, y, hover
    if WorldMapFrame.IsCanvasMouseFocus and WorldMapFrame:IsCanvasMouseFocus() then
        x, y = WorldMapFrame:GetNormalizedCursorPosition()
        x, y = Number(x), Number(y)
        local info = x and y and C_Map.GetMapInfoAtPosition and C_Map.GetMapInfoAtPosition(shown, x, y)
        hover = info and Number(info.mapID)
        if hover == shown then hover = nil end
    end
    for _, w in ipairs(watching) do
        if w.feature.active then CF.Try("map " .. w.feature.key, w.fn, shown, hover, x, y) end
    end
end

local function Watching()
    local any
    for _, w in ipairs(watching) do any = any or w.feature.active end
    if any and not eye and WorldMapFrame and WorldMapFrame.GetCanvasContainer then
        eye = CreateFrame("Frame", nil, WorldMapFrame)
        eye.wait = 0
        eye:SetScript("OnShow", function(self) self.wait = 0 end)
        eye:SetScript("OnUpdate", function(self, elapsed)
            self.wait = self.wait - elapsed
            if self.wait <= 0 then self.wait = 0.1; Look() end
        end)
    end
    if eye then eye.wait = 0; eye:SetShown(any and true or false) end
end
CF.On("ADDON_LOADED", function() if not eye then Watching() end end)       -- the map can load later

-- Once per feature; call T.Watching() when it goes on, off or changes.
function T.Watch(f, fn) watching[#watching + 1] = { feature = f, fn = fn } end
T.Watching = Watching

---------------------------------------------------------------------------
-- Unexplored areas
---------------------------------------------------------------------------
local TILE = 256        -- what the data's files are cut in
local reveal
local function FileSize(n)
    local size = 16
    while size < n do size = size * 2 end
    return size
end

local seen = {}
local function DrawHidden(layer, map)
    local f = layer.feature
    local pieces = T.OVERLAYS[Number(C_Map.GetMapArtID and C_Map.GetMapArtID(map)) or 0]
    local art = pieces and C_Map.GetMapArtLayers(map)
    art = art and art[1]
    if not art or art.tileWidth ~= TILE or art.tileHeight ~= TILE then return end
    wipe(seen)
    for _, e in ipairs(C_MapExplorationInfo.GetExploredMapTextures(map) or {}) do
        for _, file in ipairs(e.fileDataIDs) do seen[file] = true end
    end
    local c, bright, gray = f:Opt("color"), f:Opt("bright") / 100, f:Opt("gray")
    local full, tall = art.layerWidth, art.layerHeight
    for w, h, x, y, files in pieces:gmatch("(%d+),(%d+),(%d+),(%d+),([%d,]+)") do
        w, h, x, y = tonumber(w), tonumber(h), tonumber(x), tonumber(y)
        if not seen[tonumber(files:match("%d+"))] then
            local across, i = math.ceil(w / TILE), 0
            for file in files:gmatch("%d+") do
                local column, row = i % across, floor(i / across)
                local tw, th = math.min(TILE, w - column * TILE), math.min(TILE, h - row * TILE)
                local t = layer:Texture((x + column * TILE) / full, (y + row * TILE) / tall, tw / full, th / tall)
                t:SetTexture(tonumber(file), nil, nil, "TRILINEAR")
                t:SetTexCoord(0, tw / FileSize(tw), 0, th / FileSize(th))
                t:SetDesaturated(gray)
                t:SetVertexColor(c[1] * bright, c[2] * bright, c[3] * bright)
                i = i + 1
            end
        end
    end
end

reveal = CF:NewFeature("map", {
    key = "reveal", label = "Show unexplored areas", page = "world", group = "Zone maps",
    tip = "Zone maps show the parts you haven't been to yet. Exploring still counts as before.",
    options = {
        { key = "bright", label = "Brightness, percent", kind = "stepper", min = 20, max = 100, step = 5, big = 20, default = 70 },
        { key = "gray", label = "Without color", default = false },
        { key = "color", label = "Tint", kind = "color", default = { 1, 1, 1 } },
        { kind = "note", label = "Full brightness and a white tint look the same as places you've explored." },
    },
    events = { MAP_EXPLORATION_UPDATED = function(f) f.layer:Refresh() end },
    Enable = function(f) f.layer:Refresh() end,
    Changed = function(f) f.layer:Refresh() end,
    Disable = function(f) f.layer:Refresh() end,
})
-- Just over the map's own picture: what you've explored, and every icon, is far above that.
reveal.layer = T.Layer(reveal, DrawHidden, { level = 5 })

---------------------------------------------------------------------------
-- Levels under the zone's name
---------------------------------------------------------------------------
local levels
local function LevelFrame(f)
    local front = T.Front("levels")
    if not front or front.level then return front end
    front:SetPoint("TOP", 0, -48)       -- the game writes the zone's name above this
    front.level = front:CreateFontString(nil, "OVERLAY")
    front.level:SetPoint("TOP")
    front.fishing = front:CreateFontString(nil, "OVERLAY")
    front.fishing:SetPoint("TOP", front.level, "BOTTOM", 0, -2)
    function front:Restyle()
        local look, size = D.Look(), f:Opt("size")
        D.SetFont(self.level, look, size, "OUTLINE")
        D.SetFont(self.fishing, look, math.max(9, size - 4), "OUTLINE")
        self.last = nil
    end
    W.OnSkinChanged(function() front:Restyle() end)
    front:Restyle()
    return front
end

local function ShowLevels(shown, hover)
    local front = LevelFrame(levels)
    if not front then return end
    local map = hover or shown
    if front.last == map and front:IsShown() then return end
    front.last = map
    local lo, hi, game = T.Levels(map)
    if hover and game then lo = nil end         -- the game has written them behind the name itself
    local need = levels:Opt("fishing") and T.FishingNeed(map)
    local rank = need and T.Skill(356)
    local name = hover and "" or (T.MapName(map) or "") .. ": "
    front.level:SetText(lo and name .. "level " .. T.LevelText(lo, hi) or "")
    front.fishing:SetText(need and ("Fishing %s%d|r"):format(rank and rank < need and "|cffff6666" or "|cffffffff", need) or "")
    front:Show()
end

levels = CF:NewFeature("map", {
    key = "levels", label = "Zone levels", page = "world", group = "Zone maps",
    tip = "The levels of the zone under your mouse, or of the zone you're looking at, below its name at the top of the map. "
        .. "Yellow fits your level, gray is long behind you, red is too high. Where nobody knows a zone's levels, nothing shows.",
    options = {
        { key = "fishing", label = "Fishing skill it needs", default = true },
        { kind = "note", label = "Nothing gets away at that skill, with your pole and lure counted. Red: you're not there yet." },
        { key = "size", label = "Text size", kind = "stepper", min = 10, max = 28, step = 1, big = 4, default = 16 },
    },
    events = {
        PLAYER_LEVEL_UP = function() if T.Front("levels") then T.Front("levels").last = nil end end,
        SKILL_LINES_CHANGED = function() if T.Front("levels") then T.Front("levels").last = nil end end,
    },
    Enable = function() T.Watching() end,
    Changed = function(f) local front = LevelFrame(f); if front then front:Restyle() end; T.Watching() end,
    Disable = function() local front = T.Front("levels"); if front then front:Hide() end; T.Watching() end,
})
T.Watch(levels, ShowLevels)

---------------------------------------------------------------------------
-- Coordinates
---------------------------------------------------------------------------
local coords
local PLACES = {
    BOTTOM = { "BOTTOM", 0, 8, "CENTER" }, BOTTOMLEFT = { "BOTTOMLEFT", 10, 8, "LEFT" }, BOTTOMRIGHT = { "BOTTOMRIGHT", -10, 8, "RIGHT" },
}
local function CoordFrame(f)
    local front = T.Front("coords")
    if not front or front.text then return front end
    front.text = front:CreateFontString(nil, "OVERLAY")
    function front:Restyle()
        local p = PLACES[f:Opt("place")] or PLACES.BOTTOM
        self:ClearAllPoints()
        self:SetPoint(p[1], p[2], p[3])
        self.text:ClearAllPoints()
        self.text:SetPoint(p[1])
        self.text:SetJustifyH(p[4])
        D.SetFont(self.text, D.Look(), f:Opt("size"), "OUTLINE")
        self.last = nil
    end
    W.OnSkinChanged(function() front:Restyle() end)
    front:Restyle()
    return front
end

-- The player's place on any map: a zone next door shows it too when it reaches that far.
local function PlayerOn(map)
    local own, x, y = T.Where()
    if own ~= map then x, y = T.ToMap(map, T.WorldPos()) end
    if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then return x, y end
end

local function Percent(n, step) return n and floor(n * 100 * step + 0.5) / step or false end

local function ShowCoords(shown, _, x, y)
    local front = CoordFrame(coords)
    if not front then return end
    local px, py
    if coords:Opt("player") then px, py = PlayerOn(shown) end
    if not coords:Opt("mouse") then x = nil end
    local step = 10 ^ coords:Opt("digits")
    local a, b, c, d = Percent(px, step), Percent(py, step), Percent(x, step), Percent(x and y, step)
    front:Show()
    if front.last == shown and front.a == a and front.b == b and front.c == c and front.d == d then return end
    front.last, front.a, front.b, front.c, front.d = shown, a, b, c, d
    local digits = ("%%.%df, %%.%df"):format(coords:Opt("digits"), coords:Opt("digits"))
    local mine = a and "You  " .. digits:format(a, b) or ""
    local mouse = c and "Mouse  " .. digits:format(c, d) or ""
    front.text:SetText(mine .. (a and c and "     " or "") .. mouse)
end

coords = CF:NewFeature("map", {
    key = "coords", label = "Coordinates", page = "world", group = "On the map",
    tip = "Where you are and where your mouse is, at the bottom of the map. The game doesn't say where you are inside an instance.",
    options = {
        { key = "player", label = "You", default = true },
        { key = "mouse", label = "Your mouse", default = true },
        { key = "digits", label = "Decimals", kind = "stepper", min = 0, max = 2, step = 1, big = 1, default = 1 },
        { key = "place", label = "Place", kind = "choice", default = "BOTTOM",
          choices = { { "BOTTOMLEFT", "Left" }, { "BOTTOM", "Middle" }, { "BOTTOMRIGHT", "Right" } } },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 24, step = 1, big = 3, default = 13 },
    },
    Enable = function() T.Watching() end,
    Changed = function(f) local front = CoordFrame(f); if front then front:Restyle() end; T.Watching() end,
    Disable = function() local front = T.Front("coords"); if front then front:Hide() end; T.Watching() end,
})
T.Watch(coords, ShowCoords)

---------------------------------------------------------------------------
-- The quest area
---------------------------------------------------------------------------
-- The game draws it in one frame that lasts, a widget with its own strengths. Those are the
-- only things set, by its own calls; its color is in the picture it uses, so it can't be tinted.
local FILL, EDGE = 128, 192       -- the game's
local quest
local function QuestArea()
    CF.AfterCombat("map.questArea", function()
        if not (WorldMapFrame and WorldMapFrame.EnumeratePinsByTemplate) then return end
        local on = quest.active
        if not on and not quest.touched then return end
        local each, pins, start = WorldMapFrame:EnumeratePinsByTemplate("QuestBlobPinTemplate")
        if not each then return end
        for pin in each, pins, start do
            pin:SetFillAlpha(on and floor(quest:Opt("fill") * 2.55 + 0.5) or FILL)
            pin:SetBorderAlpha(on and floor(quest:Opt("edge") * 2.55 + 0.5) or EDGE)
            quest.touched = on
        end
    end)
end

quest = CF:NewFeature("map", {
    key = "questArea", label = "Quest area", page = "world", group = "On the map",
    tip = "How strongly the map shows the area of the quest you're following. The game shows 50 inside and 75 for the edge.",
    options = {
        { key = "fill", label = "Inside, percent", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 25 },
        { key = "edge", label = "Edge, percent", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 100 },
        { kind = "note", label = "With the map open, look at another zone and back to see a change." },
    },
    events = { ADDON_LOADED = function(f) if not f.touched then QuestArea() end end },
    Enable = QuestArea, Changed = QuestArea, Disable = QuestArea,
})

---------------------------------------------------------------------------
-- The map while you move
---------------------------------------------------------------------------
-- The game fades it by itself, by a setting it has no switch for. The player's value is kept
-- in db.cvars, outside the feature's own settings, while ours is on.
local fade
local function HoldFade()
    CF.AfterCombat("map.fade", function()
        local kept = M.db.cvars
        local now = GetCVar("mapFade")
        if fade.active then
            if now == nil then return end           -- this client has no such setting
            if not kept then kept = {}; M.db.cvars = kept end
            if kept.mapFade == nil then kept.mapFade = now end
            local want = fade:Opt("how") == "keep" and "0" or "1"
            if now ~= want then SetCVar("mapFade", want) end
        elseif kept and kept.mapFade ~= nil then
            SetCVar("mapFade", kept.mapFade)
            kept.mapFade = nil
            if not next(kept) then M.db.cvars = nil end        -- others keep theirs in there too
        end
    end)
end

fade = CF:NewFeature("map", {
    key = "mapFade", label = "The map while you move", page = "world", group = "On the map",
    tip = "The game can fade the map while you walk or ride with it open, unless your mouse is on it. It has no switch for that in its options.",
    options = {
        { key = "how", label = "Moving", kind = "choice", default = "fade", choices = { { "fade", "Fades it" }, { "keep", "Leaves it" } } },
    },
    Enable = HoldFade, Changed = HoldFade, Disable = HoldFade,
})
-- Switched off by a new profile, or with the whole module: nothing told the feature.
CF.On("PLAYER_ENTERING_WORLD", function() if M.db and M.db.cvars and not fade.active then HoldFade() end end)

---------------------------------------------------------------------------
-- A zone's map in a frame of ours
---------------------------------------------------------------------------
-- T.Picture(parent): p:Set(map) draws it, all of it whether explored or not, as wide as p is and as high as that takes
-- (returned). p:Pins({ { x, y, r, g, b, size }, ... }) puts dots on it. The game's own map isn't touched.
function T.Picture(parent)
    local p = CreateFrame("Frame", nil, parent)
    p.tiles, p.pins, p.high = {}, {}, 0
    p.none = W.Text(p, 12, 0.55, 0.58, 0.62)
    p.none:SetPoint("CENTER")
    p.none:SetText("The game has no map of it.")
    p.over = CreateFrame("Frame", nil, p)
    p.over:SetAllPoints()
    local used
    local function Tile(file, x, y, w, h, u, v, level)
        used = used + 1
        local t = p.tiles[used]
        if not t then t = p:CreateTexture(nil, "ARTWORK"); p.tiles[used] = t end
        t:SetDrawLayer("ARTWORK", level)
        t:SetTexture(file, nil, nil, "TRILINEAR")
        t:SetTexCoord(0, u, 0, v)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", x, -y)
        t:SetSize(w, h)
        t:Show()
    end
    function p:Set(map)
        used = 0
        self.map = map
        local art = map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(map)
        art = art and art[1]
        local files = art and C_Map.GetMapArtLayerTextures and C_Map.GetMapArtLayerTextures(map, 1)
        local width = self:GetWidth()
        if art and files and #files > 0 and width > 0 then
            local k = width / art.layerWidth
            local across = math.ceil(art.layerWidth / art.tileWidth)
            for i, file in ipairs(files) do
                local column, row = (i - 1) % across, floor((i - 1) / across)
                local w = math.min(art.tileWidth, art.layerWidth - column * art.tileWidth)
                local h = math.min(art.tileHeight, art.layerHeight - row * art.tileHeight)
                if h > 0 then Tile(file, column * art.tileWidth * k, row * art.tileHeight * k, w * k, h * k, w / art.tileWidth, h / art.tileHeight, 0) end
            end
            -- The parts that are uncovered by exploring are pictures of their own.
            local pieces = T.OVERLAYS[Number(C_Map.GetMapArtID and C_Map.GetMapArtID(map)) or 0]
            for w, h, x, y, list in (pieces or ""):gmatch("(%d+),(%d+),(%d+),(%d+),([%d,]+)") do
                w, h, x, y = tonumber(w), tonumber(h), tonumber(x), tonumber(y)
                local wide, i = math.ceil(w / TILE), 0
                for file in list:gmatch("%d+") do
                    local column, row = i % wide, floor(i / wide)
                    local tw, th = math.min(TILE, w - column * TILE), math.min(TILE, h - row * TILE)
                    Tile(tonumber(file), (x + column * TILE) * k, (y + row * TILE) * k, tw * k, th * k, tw / FileSize(tw), th / FileSize(th), 1)
                    i = i + 1
                end
            end
            self.high = art.layerHeight * k
        else self.high = width * 0.667 end
        self.none:SetShown(used == 0)
        for i = used + 1, #self.tiles do self.tiles[i]:Hide(); self.tiles[i]:SetTexture(nil) end
        self:SetHeight(math.max(1, self.high))
        return self.high
    end
    function p:Pins(list)
        for i, q in ipairs(list) do
            local t = self.pins[i]
            if not t then
                t = self.over:CreateTexture(nil, "OVERLAY")
                t:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Knob")
                self.pins[i] = t
            end
            t:SetSize(q[6] or 6, q[6] or 6)
            t:SetVertexColor(q[3], q[4], q[5])
            t:ClearAllPoints()
            t:SetPoint("CENTER", self, "TOPLEFT", q[1] * self:GetWidth(), -q[2] * self.high)
            t:Show()
        end
        for i = #list + 1, #self.pins do self.pins[i]:Hide() end
    end
    return p
end
