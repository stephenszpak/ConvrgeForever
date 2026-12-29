-- before: ConvrgeForeverDB = { modules = { bg = true, stash = false, gold = false, gear = false, lfg = false, turnin = false, played = false, consumes = false, carrot = false } }
-- Battleground results: what each match leaves behind, with numbers hidden until it's over, leaving early, and a reload.
local CF = CF_NS
local match = { state = 0, secs = 0 }       -- the match the game says is on
local place, hidden, mine = nil, true, nil
local clock, asked = 1000000, 0
GetServerTime = function() return clock end
GetInstanceInfo = function()
    if place then return place[2], "pvp", 0, "", 15, 0, false, place[1] end
    return "Durotar", "none", 0, "", 0, 0, false, 1
end
RequestBattlefieldScoreData = function() asked = asked + 1 end
GetBattlefieldArenaFaction = function() return 0 end
C_PvP = C_PvP or {}
C_PvP.GetActiveMatchState = function() return match.state end
C_PvP.GetActiveMatchDuration = function() return match.secs end
C_PvP.GetActiveMatchWinner = function() return match.winner or 255 end
C_PvP.GetTeamInfo = function(i) return { size = i == 0 and 9 or 10 } end
C_PvP.GetScoreInfoByPlayerGuid = function()
    if not mine then return nil end
    local function V(v) return hidden and SECRET or v end
    return { name = "Tester", killingBlows = V(mine[1]), deaths = V(mine[2]), honorableKills = V(20), honorGained = V(mine[3]), damageDone = V(12345),
        healingDone = V(0), stats = { { name = "Bases Defended", pvpStatValue = V(2), orderIndex = 2 }, { name = "Bases Assaulted", pvpStatValue = V(3), orderIndex = 1 } } }
end
C_UIWidgetManager = C_UIWidgetManager or {}
C_UIWidgetManager.GetDoubleStatusBarWidgetVisualizationInfo = function(id)
    if id == 7467 and place then return { leftBarMax = 2000, leftBarValue = 1430, rightBarValue = 2000 } end
end

local function Move(p, login, reload)
    place = p
    T.fire("PLAYER_ENTERING_WORLD", login or false, reload or false)
end
local function List() for k, c in pairs(ConvrgeForeverDB.bg.matches or {}) do if k ~= "Other-X" then return c.list end end return {} end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); Move(nil, true)
local f = CF:Feature("bg", "bgHistory")
local AB, WSG = { 529, "Arathi Basin" }, { 489, "Warsong Gulch" }
match.state = 3; Move(AB); T.run(10); assert(not f.active and not f.listening and #List() == 0 and not CF.modules.bg.char.match, "off keeps nothing")
Move(nil)
f:Set(true); assert(f.active and not f.listening, "outside it only listens for the way in")

-- From the start to a win; the numbers can be read only a while after the end
match = { state = 1, secs = 0 }; mine = { 5, 3, 210 }
Move(AB); T.run(6); assert(f.listening and CF.modules.bg.char.match.r.late == false)
clock = clock + 120; match.state, match.secs = 3, 60; T.run(6)
T.fire("UPDATE_BATTLEFIELD_SCORE"); T.run(1); assert(not CF.modules.bg.char.match.r.kills, "hidden isn't kept")
clock = clock + 600; match.state, match.secs, match.winner = 5, 660, 0
T.fire("PVP_MATCH_COMPLETE", 0, 660)
local r = List()[1]
assert(#List() == 1 and r.result == "won" and r.secs == 660 and r.map == 529 and r.name == "Arathi Basin" and r.side == 0)
assert(r.score[1] == 1430 and r.score[2] == 2000 and not r.score.last and r.team[1] == 9 and r.team[2] == 10)
T.run(3); assert(r.kills == nil and r.honor == nil, "hidden stays unknown")
hidden = false; local before = asked; T.run(3)
assert(asked >= before and r.kills == 5 and r.deaths == 3 and r.hks == 20 and r.honor == 210 and r.damage == 12345 and r.healing == 0)
assert(r.stats[1][1] == "Bases Assaulted" and r.stats[1][2] == 3 and r.stats[2][2] == 2)
assert(table.concat(T.printed, "\n"):find("Arathi Basin: won after 11:00, 5 killing blows, 3 deaths, 210 honor.", 1, true), table.concat(T.printed, "\n"))
-- The honor grows a little later: the restriction's end or the next scoreboard brings it
mine[3] = 260; T.fire("ADDON_RESTRICTION_STATE_CHANGED", 3, 0); T.run(1); assert(r.honor == 260)
T.fire("PVP_MATCH_COMPLETE", 0, 660); T.run(2); assert(#List() == 1, "once")

-- A reload on the results screen goes on with the same entry
ConvrgeForeverDB.bg.matches[next(ConvrgeForeverDB.bg.matches)].list = CF.DeepCopy(List())
f:Apply(); f.db.on = false; f:Apply(); f:Set(true); T.run(3)
assert(#List() == 1); mine[3] = 280; T.fire("UPDATE_BATTLEFIELD_SCORE"); T.run(1); assert(List()[1].honor == 280)
Move(nil); T.run(1); assert(not CF.modules.bg.char.match and not f.listening and #List() == 1)

-- Joined while it ran, and left before the end: neither won nor lost
hidden = true; match = { state = 3, secs = 400 }
Move(WSG); T.run(6); assert(CF.modules.bg.char.match.r.late == true)
clock = clock + 100; match.secs = 500; T.run(6)
Move(nil); r = List()[1]
assert(#List() == 2 and r.result == "left" and r.late and r.kills == nil and r.map == 489 and r.secs == 500, r.secs)

-- A reload in the middle of a match: the saved one goes on
hidden = true; match = { state = 3, secs = 30 }
Move(AB); T.run(6)
local saved = CF.DeepCopy(CF.modules.bg.char.match)
f:Set(false); assert(not CF.modules.bg.char.match and not f.listening)
CF.modules.bg.char.match = saved
clock = clock + 200; match.secs = 230; f:Set(true); Move(AB, false, true); T.run(6)
assert(CF.modules.bg.char.match.r.t == saved.r.t and #List() == 2)
-- Out of it without a loading screen in between: another match in the same place, the first counts as left
clock = clock + 900; match = { state = 1, secs = 0 }; Move(AB); T.run(6)
assert(#List() == 3 and List()[1].result == "left" and CF.modules.bg.char.match.r.t ~= saved.r.t)
-- Lost, a draw, and a winner the game doesn't tell
match = { state = 5, secs = 100, winner = 1 }; T.fire("PVP_MATCH_COMPLETE", 1, 100); assert(List()[1].result == "lost")
Move(nil); match = { state = 3, secs = 1 }; Move(AB); match.state = 5; T.fire("PVP_MATCH_COMPLETE", 255, 100); assert(List()[1].result == "draw")
Move(nil); match = { state = 3, secs = 1 }; Move(AB); match = { state = 5, secs = 9, winner = SECRET }
T.fire("PVP_MATCH_COMPLETE", SECRET, SECRET); assert(List()[1].result == nil and List()[1].secs == 9); Move(nil)

-- A match from days ago says nothing about how it ended
f:Set(false); CF.modules.bg.char.match = { seen = clock - 90000, r = { t = clock - 90100, map = 529, name = "Arathi Basin" } }
local n = #List(); f:Set(true); Move(nil, true); assert(#List() == n and not CF.modules.bg.char.match)

-- The page
CF.Open("bg", "history"); T.run(0.5)
local p; for _, x in ipairs(T.frames) do if x.tiles and x.place and x.head and x.clear then p = x end end
local function Tile(i) return p.tiles[i].value:GetText() end
assert(#p.list.data == n and Tile(1) == tostring(n) and Tile(2) == "1" and Tile(3) == "33%", Tile(3))
assert(p.note:GetText():find("1 lost, 1 draw, 2 left early, 1 unknown", 1, true), p.note:GetText())
for _, item in ipairs(p.list.data) do item.tip(GameTooltip) end
for c = 1, 7 do p.head.buttons[c]:Click(); assert(#p.list.data == n); p.head.buttons[c]:Click() end
p.head.buttons[5]:Click(); assert(p.list.data[1].cols[5] == "5" and p.list.data[n].cols[5] == "?", "unknown at the end")
p.head.buttons[5]:Click(); assert(p.list.data[1].cols[5] == "5" and p.list.data[n].cols[5] == "?")
p.place.button:Click(); assert(#p.list.data == n - 1, "only Arathi Basin")
-- Another character's are listed with all; clearing deletes what's listed and nothing else
ConvrgeForeverDB.bg.matches["Other-X"] = { name = "Other", class = "MAGE", list = { { t = 5, map = 30, name = "Alterac Valley", result = "won" } } }
CF.RefreshCurrent(); assert(#p.list.data == n - 1)
local function Who(v) for _, b in ipairs(T.frames) do if b.value == v and b:GetParent() == p.who then b:Click() end end end
Who("all"); assert(#p.list.data == n + 1 and p.list.data[n + 1].cols[2]:find("Other", 1, true))
Who("me"); p.place.button:Click(); assert(#p.list.data == n - 1)
StaticPopup_Show = function(_, _, _, yes) yes() end
p.clear:Click(); assert(#List() == 1 and List()[1].name == "Warsong Gulch" and #ConvrgeForeverDB.bg.matches["Other-X"].list == 1)
f:Set(false); CF.RefreshCurrent()

-- A client without any of it
f:Set(true)
C_PvP, C_UIWidgetManager, RequestBattlefieldScoreData, GetBattlefieldArenaFaction = nil, nil, nil, nil
Move(AB); T.run(10); T.fire("UPDATE_BATTLEFIELD_SCORE"); T.fire("PVP_MATCH_COMPLETE"); T.run(30); Move(nil); T.run(2)
for _, key in ipairs(CF.moduleOrder) do assert(key == "bg" or not CF.modules[key].running or CF.modules[key].db, key) end
