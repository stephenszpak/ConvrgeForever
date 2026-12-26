-- before: ConvrgeForeverDB = { modules = setmetatable({ market = true }, { __index = function() return false end }) }
-- Every feature of the market with every other module switched off.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local m = CF.modules.market
for _, key in ipairs(CF.moduleOrder) do assert(key == "market" or not CF.modules[key].running, key .. " runs") end
for _, f in ipairs(m.features or {}) do f:Set(true); assert(f.active and not f.failed, f.key) end
for _, p in ipairs(m.pages) do CF.Open("market", p.key); T.run(1) end
T.OpenAH(); T.run(2)
for _, key in ipairs({ "sell", "mine", "buy", "watch", "deals", "upgrades", "orders" }) do assert(CF.Market.OpenTab(key) and CF.Market.TabShown(key), key); T.run(2) end
for _, key in ipairs({ "ledger", "chart", "farm", "materials" }) do assert(CF.Market.OpenTab(key) and CF.Market.TabShown(key), key); T.run(2) end
T.ShutAH(); T.run(1)
for _, key in ipairs({ "ledger", "chart", "farm", "materials" }) do CF.Market.OpenBook(key); T.run(1) end
CF.Market.OpenChart(2589); T.run(1); CF.Market.OpenChart(2770); T.run(1)
for _, f in ipairs(m.features) do f:Set(false); assert(not f.active, f.key) end
T.run(2)
