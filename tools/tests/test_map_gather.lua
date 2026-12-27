-- before: ConvrgeForeverDB = { modules = { map = true, gold = false, fishing = false } }
-- The gathering log, known spots, and the loop.
local clock = 1000000
GetServerTime = function() return clock end
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Herbalism", 1, 60, 75, 1, 1, 182, 0 end
local loot = {}
IsFishingLoot = function() return false end
GetNumLootItems = function() return #loot end
GetLootSourceInfo = function(i) return loot[i], 1 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(2)
local CF, M = CF_NS, CF_NS.Map
local A = M.Gather
local log, db = CF:Feature("map", "gatherLog"), CF.db.map
T.map, T.pos = 1411, { 0.5, 0.5 }
local guid = 0
local function Gather(id, target)
    guid = guid + 1
    T.fire("UNIT_SPELLCAST_SENT", "player", target or "", "x", 1)
    loot = { ("GameObject-0-1-1-1-%d-%d"):format(id, guid), "Creature-0-1-1-1-5-1" }
    T.fire("LOOT_READY", true); T.fire("LOOT_OPENED", true, false)
end
Gather(1618); assert(not db.gathered, "off")
log:Set(true)
Gather(1618, "Peacebloom")
local own = A.Own()
assert(#own == 1 and own[1].name == "Peacebloom" and own[1].count == 1, "once, though both events came")
clock = clock + 900; T.pos[1] = 0.501; Gather(1618, "Peacebloom")
assert(#own == 1 and own[1].count == 2 and A.Back("Peacebloom") == 900, "the same spot, 15 minutes later")
clock = clock + 60; Gather(1618); assert(A.Back("Peacebloom") == 900, "two side by side aren't a respawn")
T.pos[1] = 0.52; Gather(1731); Gather(777, "Old Boot")
assert(#own == 2, "everything else is off")
loot = { SECRET }; T.fire("LOOT_OPENED"); assert(#own == 2)
T.pos = nil; Gather(1618); T.pos = { 0.52, 0.5 }; assert(#own == 2, "nowhere")
local text = db.gathered[1].Peacebloom[1]
assert(#db.gathered[1].Peacebloom == 1 and text:match("^%-?%d+:%-?%d+:3:%d+$"), text)

-- On the maps
T.OpenMap(1411); T.run(2)
local function Pins()
    local out = {}
    for _, f in ipairs(T.frames) do if f._parent and f._parent._parent == WorldMapFrame:GetCanvas() and f.icon and f:IsVisible() then out[#out + 1] = f end end
    return out
end
assert(#Pins() == 2, "two pins: " .. #Pins())
local pin
for _, p in ipairs(Pins()) do if p.icon:GetTexture():find("flower_02") then pin = p end end
local lines = {}
pin.OnTip(pin, { AddLine = function(_, t) lines[#lines + 1] = t end })
assert(lines[1] == "Peacebloom" and lines[2]:find("3 times") and lines[3] == "Quickest it was back: 15:00", table.concat(lines, "|"))
pin:GetScript("OnClick")(pin, "LeftButton"); assert(T.userWaypoint and T.userWaypoint.uiMapID == 1411)
pin:GetScript("OnClick")(pin, "RightButton")
assert(#A.Own() == 1 and #Pins() == 1 and not db.gathered[1].Peacebloom, "forgotten")
log:SetOpt("mine", true); assert(#Pins() == 0, "no miner")
log:SetOpt("mine", false)

-- Known spots: mine, then all; none on a continent
local nodes = CF:Feature("map", "nodeSpots")
log:Set(false); nodes:Set(true)
local herbs = #Pins(); assert(herbs > 5)
nodes:SetOpt("mine", false); assert(#Pins() > herbs)
T.OpenMap(1415); assert(#Pins() == 0, "none on a continent"); T.OpenMap(1411); assert(#Pins() > herbs, "back on the zone's map")
nodes:SetOpt("world", false); assert(#Pins() == 0)
nodes:SetOpt("world", true); nodes:Set(false); assert(#Pins() == 0)
CF:Feature("map", "chestSpots"):Set(true); assert(#Pins() > 0); CF:Feature("map", "chestSpots"):Set(false)

-- Out of the way of the game's own dot, only with its tracking on, and back a bit further out
local minimap, types, spot = Minimap, {}, nil
C_Minimap.GetNumTrackingTypes = function() return #types end
C_Minimap.GetTrackingInfo = function(i) return types[i] end
local function Mini()
    T.run(0.2)
    local n = 0
    for _, f in ipairs(T.frames) do if f._parent == minimap and f.entry and f:IsVisible() then n = n + 1; spot = f.entry end end
    return n
end
local home = T.pos
T.viewRadius = 230
log:Set(true)
T.pos = { 0.3, 0.5 }; T.run(2); Gather(1618, "Peacebloom")
local wide, at = 5287.5, T.pos[1]
local function Off(yards) T.pos = { at + yards / wide, 0.5 }; return Mini() end
assert(Off(0) == 1, "no tracking: it stays")
types = { { type = "spell", spellID = 2580, active = true }, { type = "spell", spellID = 2383, active = false }, { type = "other" } }
T.fire("MINIMAP_UPDATE_TRACKING"); assert(Off(0) == 1, "ore isn't herbs")
types[2].active = true; T.fire("MINIMAP_UPDATE_TRACKING"); assert(Off(0) == 0, "Find Herbs shows it")
assert(Off(95) == 0 and Off(105) == 0, "still out of the way just past the edge")
T.run(65); assert(Off(104) == 0, "and in a list made anew")
assert(Off(112) == 1 and Off(105) == 1 and Off(97) == 0, "back further out, and gone again closer")
T.viewRadius = 60; assert(Off(80) == 0); T.viewRadius = 230
types[2].active = SECRET; T.fire("MINIMAP_UPDATE_TRACKING"); assert(Off(50) == 0, "hidden: as last known")
types[2].active = true
log:SetOpt("yieldRange", 40); assert(Off(50) == 1); log:SetOpt("yieldRange", 100); assert(Off(50) == 0)
log:SetOpt("yield", false); assert(Off(50) == 1); log:SetOpt("yield", true)
spot = nil; T.OpenMap(1411); assert(#Pins() > 0, "the world map keeps it")
-- Two kinds in one pin: only when both are tracked
Off(50); local yields
for _, k in ipairs({ { "herb", true }, { "pool", false } }) do yields = M.Nodes.Tracked(k[1]) == k[2] and yields ~= false end
assert(yields)
log:SetOpt("yield", false); Mini(); local pin2 = spot; log:SetOpt("yield", true)
pin2 = { pin2[1], pin2[2], pin2[3], kind = "herb", spots = { { nodes = { M.Nodes.Get("Peacebloom"), M.Nodes.Get("School of Fish") } } } }
A.pins.mini:Set({ pin2 }); assert(Mini() == 1, "one of them would show nowhere")
types = {}; T.fire("MINIMAP_UPDATE_TRACKING"); T.pos = home; log:Set(false)

-- The order: no crossings around a square, and never longer than nearest first
local order = A.Loop({ { 0, 0 }, { 10, 10 }, { 10, 0 }, { 0, 10 } })
assert(#order == 4 and order[1] == 1 and order[3] == 2, "around the square")
local pts, steps = {}, 0
for i = 1, 60 do pts[i] = { (i * 7919) % 1000, (i * 104729) % 1000 } end
order = A.Loop(pts, function(cost) assert(cost <= 60); steps = steps + 1 end)
local seen, long = {}, 0
for i, k in ipairs(order) do
    assert(not seen[k]); seen[k] = true
    local a, b = pts[k], pts[order[i % 60 + 1]]
    long = long + math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end
assert(#order == 60 and long < 7500 and steps > 60, "length " .. long)
assert(#A.Loop({}) == 0 and #A.Loop({ { 1, 1 } }) == 1)

-- The loop
local farm, F = CF:Feature("map", "farm"), A.Farm
SlashCmdList.CONVRGEFOREVER("farm"); assert(not F.run, "off")
farm:Set(true); farm:SetOpt("known", false)
F.Start(); assert(not F.run, "only ore in the log, and no miner")
db.gathered = nil; CF.Map.Gather.Own()
log:Set(true)
local places = { { 0.5, 0.5 }, { 0.55, 0.5 }, { 0.55, 0.55 }, { 0.5, 0.55 } }
for _, p in ipairs(places) do T.pos = { p[1], p[2] }; Gather(1617, "Silverleaf") end
T.pos = { 0.5, 0.48 }
SlashCmdList.CONVRGEFOREVER("farm"); T.run(1)
local run = F.run
assert(run and #run.stops == 4 and run.at, "running")
local function At(i) return run.stops[i].last end
assert(At(1) == clock, "all just gathered: waiting for the first")
clock = clock + 601; T.run(1)
local first = run.at
local x, y = M.ToMap(1411, unpack(run.stops[first]))
T.pos = { x, y }; T.run(1)
assert(run.at == first % 4 + 1, "been there, on to the next")
Gather(1617, "Silverleaf"); assert(run.stops[first].last == clock and run.at == first % 4 + 1)
-- Another stop on the way counts too
local jump = (first + 1) % 4 + 1
x, y = M.ToMap(1411, unpack(run.stops[jump])); T.pos = { x, y }; T.run(1)
assert(run.at == jump % 4 + 1, "passed one")
T.pos = nil; T.run(1); assert(F.run == run)
farm:Set(false); assert(not F.run)
T.pos = { 0.5, 0.5 }; farm:Set(true); farm:SetOpt("known", true); F.Toggle(); T.run(3)
assert(F.run and #F.run.stops > 4, "with known spots"); F.Toggle(); assert(not F.run)
T.ShutMap()
