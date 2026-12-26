-- When buffs read out of combat can be trusted.
T.fire("PLAYER_LOGIN")
local CF = CF_NS
assert(CF.AurasReadable())
T.restricted = 4                                             -- in an instance
assert(not CF.AurasReadable(), "the client doesn't say more: careful")
C_Secrets = { ShouldAurasBeSecret = function() return T.hidden or false end }
assert(CF.AurasReadable(), "between fights in a raid, not hidden")
T.hidden = true
assert(not CF.AurasReadable())
T.hidden, T.restricted = false, 1                            -- a boss fight
assert(not CF.AurasReadable())
T.restricted = nil
