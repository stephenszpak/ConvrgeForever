-- before: ConvrgeForeverDB = { modules = setmetatable({ best = true }, { __index = function() return false end }) }
-- Every feature of Upgrades & best in slot with every other module switched off, and the real weights behind the marks.
local CF = CF_NS
local X = CF.Best
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local m = CF.modules.best
for _, key in ipairs(CF.moduleOrder) do assert(key == "best" or not CF.modules[key].running, key .. " runs") end
for _, f in ipairs(m.features or {}) do f:Set(true); assert(f.active and not f.failed, f.key) end
for _, p in ipairs(m.pages) do CF.Open("best", p.key); T.run(1) end

-- Two helms a shaman can wear, from the list: the better one is an upgrade over the other, and not the other way round
local a, b
X.EachItem(1, function(it)
    if X.Usable(it.id) then
        local n = X.Score(it.id)
        if n and n > 0 and (not a or n < X.Score(a)) then a = it.id end
        if n and (not b or n > X.Score(b)) then b = it.id end
    end
end)
assert(a and b and a ~= b)
local on = a
C_Item.GetItemInfoInstant = function(i) return tonumber(i) or tonumber(i:match("item:(%d+)")), "", "", "INVTYPE_HEAD", 134400, 4, 0 end
function GetInventoryItemLink(u, slot) return u == "player" and slot == 1 and ("|Hitem:%d|h[x]|h"):format(on) or nil end
T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(3)
local j = X.Judge("item:" .. b); assert(j and j.percent and j.percent > 0 and X.MarkText("item:" .. b), j and j.why)
assert(X.Judge("item:" .. a).worn and not X.MarkText("item:" .. a))
on = b; T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(3)
j = X.Judge("item:" .. a); assert(j and j.percent < 0 and not X.MarkText("item:" .. a))

SlashCmdList.CONVRGEFOREVER("score"); T.run(2)
for _, f in ipairs(m.features) do f:Set(false); assert(not f.active, f.key) end
T.run(2)
