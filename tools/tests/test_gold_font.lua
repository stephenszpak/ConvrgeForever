-- before: ConvrgeForeverDB = { modules = { gold = true }, general = { euiLook = true } }; EllesmereUI = { RegisterSkin = function(_, fn) SkinReady = fn end }
-- The gold widget has EllesmereUI's font from the start, not only once our window was opened.
local CF = CF_NS
local fonts, on = {}, true
local S = setmetatable({ IsEnabled = function() return on end, GetAccentColor = function() return 0.1, 0.2, 0.3 end,
    GetFont = function() return "eui.ttf", "" end, GetPanelColor = function() return 0.1, 0.1, 0.1, 1 end,
    Font = function(fs) fonts[fs] = true end }, { __index = function() return function() end end })
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local w = ConvrgeGoldWidget
assert(w:IsShown() and not fonts[w.rows[1].tail])
SkinReady(S)
for _, row in ipairs(w.rows) do
    assert(fonts[row.lead] and fonts[row.tail] and fonts[row.coins[1].text], "when the skin comes after the widget")
end
assert(fonts[CF.W.Text(UIParent, 12)], "and what's made after the skin came")
