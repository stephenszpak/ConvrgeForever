-- before: ConvrgeForeverDB = { modules = { market = true }, market = { features = { sell = { on = true, duration = 3, remember = true, mode = "amount" } } } }
-- Who still had the old defaults gets the new ones once: 8 hours, and all there is. A choice made after that stays.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local f = CF:Feature("market", "sell")
assert(f.active and f:Opt("duration") == 2 and f:Opt("remember") == false and f:Opt("mode") == "amount")
f:SetOpt("duration", 3); CF.LoadFeatures(CF.modules.market)
assert(f:Opt("duration") == 3)
assert(CF.modules.market.title == "Market")
