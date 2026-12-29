-- before: ConvrgeForeverDB = { modules = { lfg = false }, general = { minimap = { hide = true, angle = 10 }, otherNoted = { fishing = true, bg = true } }, bg = { style = "gone", point = { "TOP", "TOP", 5, -50 } }, gold = { widget = { show = true, pos = { "LEFT", "LEFT", 30, 0 } } } }
-- An existing player's settings: kept, except modules that were standing aside.
local CF = CF_NS
T.fire("PLAYER_LOGIN")
local on = {}
for _, key in ipairs(CF.moduleOrder) do on[key] = CF.modules[key].running or false end
assert(not on.fishing and not on.bg and not on.lfg and on.gold and on.stash and on.turnin)
assert(CF.db.general.otherNoted == nil and CF.db.general.minimap.angle == 10)
local told = table.concat(T.printed, "\n")
assert(told:find("Fishing, PvP & BG Timers stood aside", 1, true), told)
assert(ConvrgeGoldWidget:GetPoint() == "LEFT", "the gold widget moved")
-- Turned back on: the old bar style falls back, the saved place is used.
CF.modules.bg:OnLogin()
assert(CF.db.bg.style == "auto" and ConvrgeBGBars:GetPoint() == "TOP" and select(5, ConvrgeBGBars:GetPoint()) == -50)
