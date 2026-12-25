-- Hidden values, events, waiting for combat to end, errors.
local CF = CF_NS
assert(CF.Plain(SECRET) == nil and CF.Plain(false) == false and CF.Plain(3) == 3)
assert(CF.Read(function() return SECRET end) == "hidden")
assert(select(2, CF.Read(function() return 5 end)) == 5)
assert(CF.Read(function() error("x") end) == "none" and CF.Read(nil) == "none")

assert(CF.AurasReadable() and not CF.Restricted())
T.restricted = 1
assert(not CF.AurasReadable() and CF.Restricted())
T.restricted = 5   -- chat restrictions don't hide auras
assert(CF.AurasReadable())
T.restricted = nil

local got = {}
local function A(x) got[#got + 1] = "a" .. x end
local function B(x) got[#got + 1] = "b" .. x; CF.Off("ZONE_CHANGED", A) end
CF.On("ZONE_CHANGED", B); CF.On("ZONE_CHANGED", A)
T.fire("ZONE_CHANGED", 1)
T.fire("ZONE_CHANGED", 2)
assert(table.concat(got, ",") == "b1,a1,b2", table.concat(got, ","))

local ran = {}
T.combat = true
CF.AfterCombat("x", function() ran[#ran + 1] = "old" end)
CF.AfterCombat("y", function() ran[#ran + 1] = "y" end)
CF.AfterCombat("x", function() ran[#ran + 1] = "new" end)
assert(#ran == 0)
T.combat = false
T.fire("PLAYER_REGEN_ENABLED")
assert(table.concat(ran, ",") == "new,y", table.concat(ran, ","))
T.fire("PLAYER_REGEN_ENABLED")
assert(#ran == 2)

local function Boom() error("boom") end
CF.Try("broken", Boom)
CF.Try("broken", Boom)
assert(#CF.log == 1 and CF.log[1].n == 2 and #T.errors == 1)
T.errors = {}
