-- before: ConvrgeForeverDB = { modules = { bars = true }, bars = { features = { foodMacro = { kit = true, conjured = true }, healthMacro = { kit = true }, manaMacro = { kit = true, version = 2 } } } }
-- Whoever had the old defaults of the kept macros gets the new ones, once.
local CF = CF_NS
T.fire("PLAYER_LOGIN"); T.run(1)
local function Opt(f, k) return CF:Feature("bars", f):Opt(k) end
assert(Opt("foodMacro", "kit") == false and Opt("foodMacro", "conjured") == false and Opt("healthMacro", "kit") == false)
assert(Opt("manaMacro", "kit") == true, "picked since, so it stays")
