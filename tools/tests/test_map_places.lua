-- before: ConvrgeForeverDB = { modules = { map = true } }
-- Who stands where: the data, pins, dungeon entrances and the search.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, M = CF_NS, CF_NS.Map
local P = M.Places

-- Every row can be read, on every map
local n, kinds = 0, {}
for map in pairs(CF.PLACES.ROWS) do
    P.Each(map, function(r)
        n = n + 1
        kinds[r.kind] = (kinds[r.kind] or 0) + 1
        assert(P.KINDS[r.kind] and r.map == map and r.x >= 0 and r.x <= 1 and r.y >= 0 and r.y <= 1, r.name)
        assert(r.side == "A" or r.side == "H" or r.side == "B", "side " .. r.side)
        assert(r.kind == "mail" or r.kind == "spirit" or r.name, "nameless " .. r.kind)
        assert(r.kind ~= "class" or (r.what and r.what == r.what:upper()), "class of " .. tostring(r.name))
        assert(r.kind ~= "craft" or r.what, "craft of " .. tostring(r.name))
    end)
end
assert(n > 1500 and kinds.mail > 40 and kinds.dungeon > 20 and kinds.inn > 40, "rows " .. n)
P.Each(9999, error)

-- The nearest: the player is a Horde shaman at Razor Hill
M.Go = function(map, x, y, name) T.went = { map, x, y, name } end
assert(P.Nearest("mail") == nil, "nowhere")
T.map, T.pos = 1411, { 0.52, 0.42 }
local r, yards = P.Nearest("mail")
assert(r.map == 1411 and yards < 100, "Razor Hill's mailbox")
r = P.Nearest("inn"); assert(r.name == "Innkeeper Grosk", r.name)
r = P.Nearest("class"); assert(r.what == "SHAMAN" and r.name == "Swart", r.name)
r = P.Nearest("repair"); assert(r.repairs and r.side ~= "A")

-- Finding
local e = P.Find("mage trainers")[1]
assert(e.row.what == "MAGE" and e.mine and e.yards, "a class word and a job word")
e = P.Find("razorfen")
assert(#e == 2 and e[1].row.kind == "dungeon" and e[1].row.map == 1413 and e[1].yards < e[2].yards, "nearest first")
local mine = true
for _, f in ipairs(P.Find("bank")) do
    assert(mine or not f.mine, "yours first")
    mine = f.mine
end
assert(not mine and #P.Find("bank elwynn forest") == 0 and #P.Find("durotar") == 0, "a zone alone finds nobody")
for _, f in ipairs(P.Find("innkeeper barrens")) do assert(f.row.map == 1413) end
assert(#P.Find("innkeeper barrens") == 3 and #P.Find("eeper") == 0 and #P.Find("") == 0 and #P.Find("% the (") == 0)

-- Pins
local f = CF:Feature("map", "townPins")
f:Set(true)
T.OpenMap(1411)
local function Shown()
    local out = {}
    for _, fr in ipairs(T.frames) do
        if fr.data and fr.data.kind and fr:IsShown() and fr:GetParent():IsShown() then out[#out + 1] = fr end
    end
    return out
end
local some = Shown()
assert(#some > 5, "pins")
for _, p in ipairs(some) do
    assert(p.data.side ~= "A" and p.data.kind ~= "vendor" and (p.data.kind ~= "class" or p.data.what == "SHAMAN"), "not ours: " .. tostring(p.data.name))
    p.OnTip(p, GameTooltip)
end
some[1]:Click("RightButton"); assert(T.went == nil)
some[1]:Click(); assert(T.went[1] == 1411 and T.went[2] == some[1].data.x, "a waypoint")
f:SetOpt("myClass", false); assert(#Shown() > #some, "every class")
f:SetOpt("mini", true); T.run(1)
local minis = 0
for _, fr in ipairs(T.frames) do if fr.entry and fr.entry.row and fr:IsShown() then minis = minis + 1; fr.entry.tip(fr.entry, GameTooltip) end end
assert(minis > 0, "on the minimap")
f:Set(false); T.run(1)
assert(#Shown() == 0, "gone")
for _, fr in ipairs(T.frames) do assert(not (fr.entry and fr.entry.row and fr:IsShown()), "gone from the minimap") end

-- Dungeon entrances stay out of the way of the game's own
f = CF:Feature("map", "entrances")
f:Set(true)
T.OpenMap(1413); assert(#Shown() == 3, "Wailing Caverns and the Razorfens")
C_EncounterJournal = { GetDungeonEntrancesForMap = function() return { {} } end }
local bool = GetCVarBool
GetCVarBool = function(k) return k == "showDungeonEntrancesOnMap" end
T.OpenMap(1413); assert(#Shown() == 0)
f:SetOpt("double", true); assert(#Shown() == 3)
C_EncounterJournal, GetCVarBool = nil, bool
f:Set(false); T.ShutMap()

-- The window and the commands
local function said(what) return T.printed[#T.printed]:find(what, 1, true) end
SlashCmdList.CONVRGEFOREVER("find bank"); assert(said("switch Find a place") and not ConvrgeForeverFind)
f = CF:Feature("map", "find")
f:Set(true)
SlashCmdList.CONVRGEFOREVER("find innkeeper grosk")
local w = ConvrgeForeverFind
assert(w:IsShown() and #w.list.data == 1 and w.list.data[1].cols[3] == "Durotar")
local opened
C_Map.OpenWorldMap = function(map) assert(not T.combat); opened = map end
w.list.data[1].onClick(); assert(T.went[4] == "Innkeeper Grosk" and opened == 1411)
w.list.data[1].tip(GameTooltip)
opened, T.combat = nil, true
w.list.data[1].onClick(); assert(not opened, "not in combat")
T.combat = false
w.box:SetText("Durotar"); assert(w.list.data[1].cols[2]:find("open its map")); w.list.data[1].onClick(); assert(opened == 1411)
w.box:SetText("nobody at all"); assert(#w.list.data == 0 and w.list.empty:GetText():find("Nothing called"))
w.box:SetText("alliance auctioneer"); w.box:SetText("trainer"); assert(#w.list.data == 300)
T.went = nil; w.quick.mail:Click(); assert(T.went[4] == "Mailbox" and said("straight line"))
T.went = nil; SlashCmdList.CONVRGEFOREVER("find nearest inn"); assert(T.went[4] == "Innkeeper Grosk")
SlashCmdList.CONVRGEFOREVER("find nearest xyzzy"); assert(said("nothing called"))
T.map = nil; SlashCmdList.CONVRGEFOREVER("find nearest bank"); assert(said("doesn't say where you are"))
SlashCmdList.CONVRGEFOREVER("map find bank"); assert(#w.list.data > 10)
f:Set(false); assert(not w:IsShown())
