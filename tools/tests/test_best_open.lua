-- The default list: only raids that are open, and one more once this account has been in it. With the real data.
-- before: ConvrgeForeverDB = { modules = { best = true } }
UnitLevel = function() return 60 end
UnitFactionGroup = function() return "Alliance", "Alliance" end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(3)
local X, M = CF_NS.Best, CF_NS.modules.best
local function Raids()
    X.ForgetLists()
    local seen = {}
    for _, slot in ipairs({ 1, 5, 7, 10 }) do
        for _, e in ipairs(X.Rank(slot, "WARRIOR.fury") or {}) do
            for _, s in ipairs(e.sources or X.Sources(type(e.item) == "table" and e.item.id or e.item)) do
                if s.place and s.place.raid then seen[s.place.map] = true end
            end
        end
    end
    return seen
end
local seen = Raids()
assert(seen[2981] and seen[3052], "Hyjal Summit and The Barrow Deeps are open")
assert(not seen[531] and not seen[533], "Ahn'Qiraj and Naxxramas aren't")
local bosses = 0
X.EachItem(1, function(it) for _, s in ipairs(X.Sources(it.id)) do
    if (s.name == "Valdrus Blackthorne" or s.name == "Elder Minderel") and s.place and s.place.map == 2981 then bosses = bosses + 1 end
end end)
assert(bosses > 0, "Hyjal's new bosses have their place")
IsInInstance = function() return true, "raid" end
GetInstanceInfo = function() return "Temple of Ahn'Qiraj", "raid", 0, "", 40, 0, false, 531 end
T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(1)
if M.running then assert(M.db.openRaids[531] and Raids()[531], "been there: it's open") end
