-- Map & travel: following a leveling guide. Where the guide's current step leads is read from
-- what each addon keeps in the open, a couple of times a second, and handed to the waypoint
-- arrow; nothing of theirs is changed.
--
--   RestedXP    the global frame RXPG_ARROW: .element = { zone, x, y (0 to 100), title, step },
--               or wx, wy (west, north) and instance for spots with no map
--   Zygor       the global ZGV: Pointer.ArrowFrame.waypoint = { m, x, y (0 to 1), title, type };
--               type "route" is one leg of its way there, and Pointer.DestinationWaypoint the end of it
--   Polestar    Polestar.Nav.API.Target() -> { map, x, y (0 to 1), title }, made for other addons
--
-- Only Polestar promises to keep this the way it is, so anything unexpected just means nothing is followed.

local _, CF = ...
local T, Way = CF.Map, CF.Map.Way
local M = CF.modules.map
local Plain, Number = CF.Plain, T.Number

local function Table(v) v = Plain(v); return type(v) == "table" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

---------------------------------------------------------------------------
-- Reading each: map, x, y, name, or nothing
---------------------------------------------------------------------------
local READ = {}

function READ.rxp()
    local arrow = Table(RXPG_ARROW)
    local e = arrow and Table(arrow.element)
    if not e then return end
    local step = Table(e.step)
    -- When its last place is done the frame hides but keeps the old one. Hidden by the player's
    -- choice, it still counts while its step is the one being done.
    if not arrow:IsShown() then
        local addon = Table(RXP)
        local settings = addon and Table(addon.settings)
        local profile = settings and Table(settings.profile)
        if not (profile and profile.disableArrow and step and step.active and not step.completed and not e.completed and not e.skip) then return end
    end
    local name = Text(e.title) or step and (Text(step.arrowtext) or Text(step.title) or Number(step.index) and "Step " .. step.index) or "RestedXP"
    name = name:gsub("RXP_%u+_", "")
    local map, x, y = Number(e.zone), Number(e.x), Number(e.y)
    if map and x and y and T.ToWorld(map, 0, 0) then return map, x / 100, y / 100, name end
    local west, north, continent = Number(e.wx), Number(e.wy), Number(e.instance)
    map = T.Where()
    if map and west and north and continent then
        x, y = T.ToMap(map, continent, north, west)
        if x then return map, x, y, name end
    end
end

function READ.zygor()
    local Z = Table(ZGV) or Table(ZygorGuidesViewer)
    local pointer, frame = Z and Table(Z.Pointer), Z and Table(Z.Frame)
    local arrow = pointer and Table(pointer.ArrowFrame)
    local p = arrow and Table(arrow.waypoint)
    if not p or frame and frame.IsShown and not frame:IsShown() then return end
    if Plain(p.type) == "route" then p = Table(pointer.DestinationWaypoint) or p end
    return Number(p.m), Number(p.x), Number(p.y), Text(p.arrowtitle) or Text(p.title) or "Zygor"
end

function READ.polestar()
    local P = Table(Polestar)
    local nav = P and Table(P.Nav)
    local api = nav and Table(nav.API)
    if not (api and Number(api.version) == 1 and api.Target) then return end
    local t = Table(api.Target())
    if t then return Number(t.map), Number(t.x), Number(t.y), Text(t.title) or "Polestar" end
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local LIST = {
    { key = "rxp", addon = "RXPGuides", label = "RestedXP" },
    { key = "zygor", label = "Zygor" },
    { key = "polestar", addon = "Polestar", label = "Polestar", pinned = true },     -- sets the game's waypoint itself
}

local failed = {}       -- one that errors is left alone until the next reload
local function Look(f)
    for i, g in ipairs(LIST) do
        local map, x, y, name
        if f:Opt(g.key) and not failed[g.key] and (not g.addon or CF.AddOnLoaded(g.addon)) then
            local ok, why = CF.Try("guide " .. g.key, function() map, x, y, name = READ[g.key]() end)
            if not ok then failed[g.key], map = why, nil end
            if not (x and y) then map = nil end
        end
        Way.Offer("guide " .. g.key, i, map, x, y, name, g.pinned)
    end
end

local options = {}
for _, g in ipairs(LIST) do options[#options + 1] = { key = g.key, label = g.label, default = true } end
options[#options + 1] = { kind = "note", label = "The first one with a guide open is followed. Turn its own arrow off if you don't want two." }
CF:NewFeature("map", {
    key = "guides", label = "Lead to your guide's step", page = "waypoint", group = "Followed when you picked no place yourself",
    tip = "The arrow goes where the current step of RestedXP, Zygor or Polestar leads. Needs Waypoint arrow.",
    options = options,
    Enable = function(f)
        Look(f)
        f:Every(0.5, Look)
    end,
    Changed = Look,
    Disable = function() for _, g in ipairs(LIST) do Way.Offer("guide " .. g.key) end end,
})

---------------------------------------------------------------------------
-- RestedXP's window in our colors. It takes extra themes from the global RXPGuides_Themes as
-- it starts, which is after us, and lists them in its own options; which one it uses stays
-- the player's choice there. It has to be there before login, so the saved switch is read directly.
---------------------------------------------------------------------------
local function Hex(c) return ("|cFF%02X%02X%02X"):format(c[1] * 255, c[2] * 255, c[3] * 255) end
local function Color(c) return { c[1], c[2], c[3], 1 } end
local WHITE = "Interface/BUTTONS/WHITE8X8"

CF.On("ADDON_LOADED", function(name)
    if name ~= "ConvrgeForever" or type(ConvrgeForeverDB) ~= "table" then return end
    local db = ConvrgeForeverDB
    local map = type(db.map) == "table" and type(db.map.features) == "table" and db.map.features.rxpTheme
    if not (type(db.modules) == "table" and db.modules.map and type(map) == "table" and map.on) then return end
    local c = CF.Themes.Get(type(db.general) == "table" and db.general.theme or CF.Themes.list[1].key)
    RXPGuides_Themes = RXPGuides_Themes or {}
    tinsert(RXPGuides_Themes, {
        name = "ConvrgeForever", displayName = "ConvrgeForever (" .. c.label .. ")", author = "ConvrgeForever",
        background = Color(c.bg), bottomFrameBG = Color(c.panel), bottomFrameHighlight = Color(c.border),
        mapPins = Color(c.accent), tooltip = Hex(c.accent), textColor = { 1, 1, 1 },
        bgTextures = { edge = WHITE, bottom = WHITE },
    })
end)

CF:NewFeature("map", {
    key = "rxpTheme", label = "Our colors for RestedXP", page = "waypoint", group = "Followed when you picked no place yourself",
    tip = "Adds your ConvrgeForever theme to the themes RestedXP offers. Reload, then pick ConvrgeForever in RestedXP's own options.",
    options = { { label = "Reload UI", kind = "button", click = function() ReloadUI() end } },
})
