-- before: ConvrgeForeverDB = { modules = { market = true }, market = { features = { priceTips = { on = true } } } }
-- Whoever has prices on tooltips gets the crates' lines too, once: switched off, they stay off.
local M = CF_NS.modules.market
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local f = CF_NS:Feature("market", "crateTips")
assert(f.active)
f:Set(false); M:Migrate()
assert(not M.db.features.crateTips.on)
