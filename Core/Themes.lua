-- Themes: the colors our own windows use, and what EllesmereUI can be colored from
-- (Modules/EUI). Saved as db.general.theme = key.
--
--   CF.Themes.list        { key, label, bg, panel, border, accent, accent2 }, colors as { r, g, b };
--                         bg is the window, panel the cards and buttons on it, accent2 the far end of a gradient.
--                         With well (search boxes, the rail) and raised (buttons, the chosen row) it is a theme
--                         whose cards stand out by shade alone, without a border
--   CF.Themes.Get(key)    that theme, or the one in use (never nil)
--   CF.Themes.Use(key)    switch to it; everything of ours is repainted at once
--
-- Every shade our windows use is worked out from bg, panel and border (W.Shade in
-- Widgets.lua), so they go from dark to light in that order. Text stays light: dark
-- themes only. Charcoal comes first: it's the default, and what we paint with when
-- EllesmereUI's skin has our window. The greys in the code are Slate's.
-- The accent is only used when "The theme's" is picked on the Look page (W.Accent).

local _, CF = ...
local T = {}
CF.Themes = T

T.list = {
    { key = "charcoal", label = "Charcoal", bg = { 0.090, 0.106, 0.129 }, panel = { 0.122, 0.145, 0.176 },
      border = { 0.204, 0.243, 0.286 }, accent = { 0.47, 0.72, 0.90 }, accent2 = { 0.12, 0.27, 0.42 },
      well = { 0.063, 0.078, 0.098 }, raised = { 0.169, 0.200, 0.239 } },
    { key = "harbor", label = "Harbor", bg = { 0.071, 0.086, 0.106 }, panel = { 0.125, 0.153, 0.184 },
      border = { 0.216, 0.259, 0.306 }, accent = { 0.25, 0.68, 1.00 }, accent2 = { 0.06, 0.33, 0.60 } },
    { key = "slate", label = "Slate", bg = { 0.067, 0.067, 0.067 }, panel = { 0.11, 0.11, 0.11 },
      border = { 0.22, 0.22, 0.22 }, accent = { 0.31, 0.76, 0.97 }, accent2 = { 0.12, 0.40, 0.75 } },
    { key = "tidepool", label = "Tidepool", bg = { 0.031, 0.075, 0.086 }, panel = { 0.055, 0.125, 0.141 },
      border = { 0.118, 0.259, 0.282 }, accent = { 0.35, 0.88, 0.80 }, accent2 = { 0.06, 0.42, 0.52 } },
    { key = "peatfire", label = "Peatfire", bg = { 0.082, 0.059, 0.043 }, panel = { 0.137, 0.102, 0.075 },
      border = { 0.286, 0.208, 0.149 }, accent = { 0.98, 0.58, 0.24 }, accent2 = { 0.60, 0.18, 0.09 } },
    { key = "bramble", label = "Bramble", bg = { 0.043, 0.071, 0.047 }, panel = { 0.075, 0.122, 0.082 },
      border = { 0.157, 0.251, 0.173 }, accent = { 0.62, 0.86, 0.38 }, accent2 = { 0.50, 0.14, 0.34 } },
    { key = "nightjar", label = "Nightjar", bg = { 0.055, 0.055, 0.102 }, panel = { 0.094, 0.094, 0.169 },
      border = { 0.192, 0.192, 0.337 }, accent = { 0.68, 0.64, 0.99 }, accent2 = { 0.27, 0.20, 0.62 } },
    { key = "sloewine", label = "Sloe Wine", bg = { 0.086, 0.043, 0.071 }, panel = { 0.145, 0.078, 0.118 },
      border = { 0.294, 0.161, 0.239 }, accent = { 0.96, 0.52, 0.71 }, accent2 = { 0.46, 0.12, 0.37 } },
    { key = "brasswork", label = "Brasswork", bg = { 0.071, 0.067, 0.047 }, panel = { 0.122, 0.114, 0.082 },
      border = { 0.267, 0.247, 0.169 }, accent = { 0.93, 0.78, 0.40 }, accent2 = { 0.47, 0.33, 0.10 } },
    { key = "saltmarsh", label = "Saltmarsh", bg = { 0.063, 0.075, 0.071 }, panel = { 0.110, 0.129, 0.122 },
      border = { 0.224, 0.259, 0.247 }, accent = { 0.74, 0.86, 0.78 }, accent2 = { 0.27, 0.43, 0.39 } },
    { key = "firstfrost", label = "First Frost", bg = { 0.063, 0.082, 0.110 }, panel = { 0.102, 0.133, 0.176 },
      border = { 0.208, 0.263, 0.337 }, accent = { 0.70, 0.88, 0.99 }, accent2 = { 0.28, 0.46, 0.68 } },
    { key = "redclay", label = "Red Clay", bg = { 0.078, 0.047, 0.047 }, panel = { 0.137, 0.082, 0.082 },
      border = { 0.290, 0.169, 0.165 }, accent = { 0.95, 0.44, 0.38 }, accent2 = { 0.48, 0.10, 0.14 } },
    { key = "inkwell", label = "Inkwell", bg = { 0.020, 0.020, 0.024 }, panel = { 0.055, 0.055, 0.063 },
      border = { 0.157, 0.157, 0.173 }, accent = { 0.88, 0.90, 0.94 }, accent2 = { 0.32, 0.35, 0.42 } },
}

function T.Get(key)
    key = key or (CF.db and CF.db.general.theme)
    for _, t in ipairs(T.list) do if t.key == key then return t end end
    return T.list[1]
end

function T.Use(key)
    CF.db.general.theme = T.Get(key).key
    CF.W.ApplyTheme()
end
