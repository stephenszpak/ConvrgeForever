-- EllesmereUI: colors and skins for EllesmereUI itself. Only there when it's installed.
-- Features are made with CF:NewFeature("eui", { page = ... }) in the other files here.

local _, CF = ...
if not EllesmereUI then return end

local M = CF:NewModule("eui", {
    title = "EllesmereUI",
    short = "Themes and skins for EllesmereUI's windows",
    description = "Color EllesmereUI to match a theme, clean up its windows and skin the ones it doesn't cover.",
    group = "account",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})

M.pages = {
    CF.FeaturePage("eui", { key = "colors", label = "Colors" }),
    CF.FeaturePage("eui", { key = "windows", label = "Windows" }),
}
