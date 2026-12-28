-- EllesmereUI: colors and skins for EllesmereUI itself. Only there when it's installed.
-- Features are made with CF:NewFeature("eui", { page = ... }) in the other files here.

local _, CF = ...
if not EllesmereUI then return end

local M = CF:NewModule("eui", {
    title = "EllesmereUI",
    short = "Colors and tidies up EllesmereUI's windows",
    description = "Color EllesmereUI from a theme, tidy up its windows and skin the ones it leaves alone.",
    group = "account",
    offByDefault = true,
    defaults = {},
    charDefaults = {},
})

M.pages = {
    CF.FeaturePage("eui", { key = "colors", label = "Colors" }),
    CF.FeaturePage("eui", { key = "windows", label = "Windows" }),
}
