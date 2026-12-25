-- Themes: the colors our own windows use, and what EllesmereUI can be colored from
-- (Modules/EUI). Saved as db.general.theme = key.
--
--   CF.Themes.list        { key, label, bg, panel, border, accent, accent2 }, colors as { r, g, b };
--                         bg is the window, panel the cards and buttons on it, accent2 the far end of a gradient
--   CF.Themes.Get(key)    that theme, or the one in use (never nil)

local _, CF = ...
local T = {}
CF.Themes = T

T.list = {
    { key = "slate", label = "Slate", bg = { 0.067, 0.067, 0.067 }, panel = { 0.11, 0.11, 0.11 },
      border = { 0.22, 0.22, 0.22 }, accent = { 0.31, 0.76, 0.97 }, accent2 = { 0.12, 0.40, 0.75 } },
}

function T.Get(key)
    key = key or (CF.db and CF.db.general.theme)
    for _, t in ipairs(T.list) do if t.key == key then return t end end
    return T.list[1]
end
