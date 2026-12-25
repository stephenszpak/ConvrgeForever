-- A first install starts with nothing on, and no feature we ship starts on.
local CF = CF_NS
assert(ConvrgeForeverDB == nil)
T.fire("PLAYER_LOGIN")
for _, key in ipairs(CF.moduleOrder) do
    local m = CF.modules[key]
    assert(not m.running, key .. " runs on a first install")
    for _, f in ipairs(m.features or {}) do assert(not f.db.on, key .. "/" .. f.key .. " starts on") end
end
T.run(5)
assert(ConvrgeForeverFrame and ConvrgeForeverFrame:IsShown(), "the list opens by itself the first time")
