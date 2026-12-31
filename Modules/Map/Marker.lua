-- Map & Travel: the marker in the world, a diamond over the place the game's navigation leads to,
-- with its name and how far it is; at the screen's edge with an arrow when it's out of sight.
--
-- An addon can't work out where a place is on screen. The client does, for the one thing it
-- tracks (C_SuperTrack): it moves the frame C_Navigation.GetFrame() gives, and ours hangs on that.
-- The game's own marker (SuperTrackedFrame, Blizzard_QuestNavigation) hangs there too, but on
-- WoW Forever its target counts as "invalid", which keeps it see-through; it's held see-through
-- while ours is on, so there's never more than one. What the game tracks is the player's choice;
-- with nothing chosen it's given the nearest quest (T.Way.Track).

local _, CF = ...
local W, D, T, Way = CF.W, CF.Display, CF.Map, CF.Map.Way
local Plain, Number = CF.Plain, CF.Map.Number
local DIAMOND = "Interface\\AddOns\\ConvrgeForever\\Media\\Diamond"
local ARROW = "Interface\\AddOns\\ConvrgeForever\\Media\\Pointer"

local EDGE_X, EDGE_Y = 0.4, 0.36        -- the ring it's kept on out of sight, as parts of the screen from the middle
local MIDDLE = 90                       -- how far from the middle of the screen counts as in the middle
local FADED = 0.3

local marker, driver

local function MakeMarker()
    marker = CreateFrame("Frame", nil, UIParent)
    Way.marker = marker
    marker:SetFrameStrata("BACKGROUND")
    marker:EnableMouse(false)
    marker:Hide()
    marker.icon = marker:CreateTexture(nil, "ARTWORK")
    marker.icon:SetTexture(DIAMOND)
    marker.icon:SetAllPoints()
    marker.arrow = marker:CreateTexture(nil, "ARTWORK")
    marker.arrow:SetTexture(ARROW)
    marker.name = marker:CreateFontString(nil, "OVERLAY")
    marker.far = marker:CreateFontString(nil, "OVERLAY")
    for _, fs in ipairs({ marker.name, marker.far }) do
        fs:SetWordWrap(false)
        D.SetFont(fs, D.Look(), 12, "OUTLINE")
    end
    marker.far:SetTextColor(0.85, 0.85, 0.85)
end

local function Style(f)
    local size, look, c = f:Opt("size"), D.Look(), f:Opt("color")
    local text = math.max(10, math.floor(size * 0.4 + 0.5))
    marker:SetSize(size, size)
    marker.arrow:SetSize(size * 0.7, size * 0.7)
    marker.icon:SetVertexColor(c[1], c[2], c[3])
    marker.arrow:SetVertexColor(c[1], c[2], c[3])
    D.SetFont(marker.name, look, text, "OUTLINE")
    D.SetFont(marker.far, look, text, "OUTLINE")
    marker.hung, marker.above, marker.wait = nil, nil, 0
end

-- The words go under it, or over it where the arrow points down.
local function PlaceText(above, named)
    if marker.above == above and marker.named == named then return end
    marker.above, marker.named = above, named
    marker.name:SetShown(named)
    marker.name:ClearAllPoints()
    marker.far:ClearAllPoints()
    marker.name:SetPoint("TOP", marker, "BOTTOM", 0, -2)
    if named then marker.far:SetPoint("TOP", marker.name, "BOTTOM", 0, -1)
    elseif above then marker.far:SetPoint("BOTTOM", marker, "TOP", 0, 2)
    else marker.far:SetPoint("TOP", marker, "BOTTOM", 0, -2) end
end

local function Hang(nav)
    if marker.hung == nav then return end
    marker.hung = nav
    marker:ClearAllPoints()
    marker:SetPoint("CENTER", nav, "CENTER")
    marker.arrow:Hide()
end

-- On a ring around the middle of the screen, on the side it's on.
local function AtEdge(nav)
    local x, y = nav:GetCenter()
    local cx, cy = UIParent:GetCenter()
    x, y = Number(x), Number(y)
    if not x or not y then return Hang(nav) end          -- hidden: where the client puts it
    x, y = x - cx, y - cy
    local a, b = UIParent:GetWidth() * EDGE_X, UIParent:GetHeight() * EDGE_Y
    local long = math.sqrt(b * b * x * x + a * a * y * y)
    if long < 1 then return end
    marker.hung = nil
    marker:ClearAllPoints()
    marker:SetPoint("CENTER", UIParent, "CENTER", x * a * b / long, y * a * b / long)
    local out = math.sqrt(x * x + y * y)
    local reach = marker:GetWidth() * 0.8
    marker.arrow:SetPoint("CENTER", marker, "CENTER", x / out * reach, y / out * reach)
    marker.arrow:SetRotation(math.atan2(-x, y))
    marker.arrow:Show()
    return y / out < -0.4
end

local function InMiddle()
    local x, y = marker:GetCenter()
    local cx, cy = UIParent:GetCenter()
    x, y = Number(x), Number(y)
    return x and y and (x - cx) ^ 2 + (y - cy) ^ 2 < MIDDLE ^ 2
end

local function Gone(wait)
    marker:Hide()
    marker.hung = nil
    driver.wait = wait
end

local function Tick(self, elapsed)
    self.wait = self.wait - elapsed
    if self.wait > 0 then return end
    local f, N, State = self.feature, C_Navigation, Enum.NavigationState
    local nav = N.GetFrame()
    local state = Plain(N.GetTargetState())
    if not nav or Plain(N.HasValidScreenPosition()) ~= true or not (state == State.Invalid or state == State.InRange or state == State.Occluded)
        or f:Opt("hideCombat") and InCombatLockdown() then
        return Gone(0.1)
    end
    self.look = (self.look or 0) - elapsed
    if not marker:IsShown() or self.look <= 0 then       -- a few times a second is enough
        self.look = 0.2
        if f:Opt("zone") and not Way.InZone() then return Gone(0.2) end
    end
    local off = Plain(N.WasClampedToScreen()) == true
    local far, near = Number(N.GetDistance()), f:Opt("near")
    if off and not f:Opt("edge") or far and far <= near then return Gone(0.1) end

    local above = false
    if off then above = AtEdge(nav) or false else Hang(nav) end
    PlaceText(above, f:Opt("name") and not off)

    marker.wait = (marker.wait or 0) - elapsed
    if marker.wait <= 0 then
        marker.wait = 0.2
        local name, yards = Way.Marked() or "", f:Opt("distance") and far and math.floor(far + 0.5) or false
        if marker.said ~= name then marker.said = name; marker.name:SetText(name) end
        if marker.yards ~= yards then marker.yards = yards; marker.far:SetText(yards and yards .. " yd" or "") end
    end

    local alpha = state == State.Occluded and not off and 0.6 or 1
    if far then alpha = alpha * math.min(1, 0.2 + (far - near) / 12) end       -- goes as you come close
    if f:Opt("mouse") and Plain(marker:IsMouseOver()) == true or f:Opt("middle") and not off and InMiddle() then alpha = alpha * FADED end
    marker.alpha = marker:IsShown() and marker.alpha + (alpha - marker.alpha) * math.min(1, elapsed * 10) or alpha
    marker:SetAlpha(marker.alpha)
    marker:Show()
end

local feature = CF:NewFeature("map", {
    key = "worldMarker", label = "In-world marker", page = "waypoint", group = "Waypoint",
    tip = "Shows a diamond over your tracked quest or waypoint in the world, with its name and distance.",
    options = {
        { key = "size", label = "Size", kind = "stepper", min = 16, max = 64, step = 2, big = 10, default = 36 },
        { key = "color", label = "Color", kind = "color", default = Way.BLUE },
        { key = "name", label = "Show name", default = true },
        { key = "distance", label = "Show distance", default = true },
        { key = "edge", label = "Pin to the screen edge when off-screen", default = true },
        { key = "near", label = "Hide within (yards)", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 10 },
        { key = "mouse", label = "Fade on mouseover", default = true },
        { key = "middle", label = "Fade at the center of the screen", default = false },
        { key = "zone", label = "Hide in other zones", tip = "Only shows while you're in the same zone as the quest or waypoint.", default = true },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "nearest", label = "Track the nearest quest if none is selected", tip = "Selects the nearest quest in your "
            .. "tracker when you aren't tracking one.", default = true },
    },
    events = Way.QUEST_EVENTS,
    Enable = function(f)
        if not (C_Navigation and C_Navigation.GetFrame and Enum.NavigationState) then return end
        if not marker then
            MakeMarker()
            driver = CreateFrame("Frame", nil, UIParent)
            driver.feature = f
            driver:SetScript("OnUpdate", Tick)
            W.OnSkinChanged(function() Style(f) end)
        end
        Style(f)
        driver.wait = 0
        driver:Show()
        if SuperTrackedFrame then f:Hook(SuperTrackedFrame, "UpdateAlpha", function(_, frame) frame:SetAlpha(0) end) end
        T.Objects.Hold()
        Way.Seek(f, function(_, q) Way.Track(q) end)
    end,
    Changed = function(f)
        if marker then Style(f) end
        Way.Look()
    end,
    Disable = function()
        Way.Track(nil)
        T.Objects.Hold()
        if driver then
            driver:Hide()
            marker:Hide()
        end
    end,
})
-- The client's switch for all of this, which WoW Forever's options don't show.
T.Objects.Need("worldMarker", function() return feature.active and { showInGameNavigation = 1 } or nil end)
