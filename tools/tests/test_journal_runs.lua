-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Runs: start, bosses, wipes, loot, the end, best times, trips outside, resets, reloads, and following the leader.
local CF = CF_NS
local J = CF.Journal
local base = 1700000000
GetServerTime = function() return math.floor(base + T.now) end
INSTANCE_RESET_SUCCESS = "%s has been reset."
local PLACES = {
    { key = "mines", name = "The Mines", map = 36, bosses = { { name = "Rhahk", encounter = 2741 }, { name = "Sneed", encounter = 2742 }, { name = "Edwin", encounter = 2747 } } },
    { key = "smlib", name = "Monastery Library", wing = "Library", map = 189, bosses = { { name = "Loksey", encounter = 446 }, { name = "Doan", encounter = 447 } } },
    { key = "smarm", name = "Monastery Armory", wing = "Armory", map = 189, bosses = { { name = "Herod", encounter = 448 } } },
    { key = "new", name = "Somewhere New", map = 3000, bosses = { { name = "One", encounter = 90001 }, { name = "Two", encounter = 90002 } } },
    { key = "core", name = "The Core", map = 409, raid = true, bosses = { { name = "Lucifron", encounter = 663 }, { name = "Ragnaros", encounter = 672 } } },
}
J.Instances = function() return PLACES end
J.Boss, J.FindInstance = function() end, function(s) return s == "mines" and PLACES[1] or nil end
local where, sub = nil, "Razor Hill"
IsInInstance = function() return where ~= nil, where and (where[3] or "party") or "none" end
GetInstanceInfo = function() if where then return where[1], where[3] or "party", 1, "", 5, 0, false, where[2] end return "Durotar", "none", 0, "", 0, 0, false, 1 end
GetSubZoneText = function() return sub end
local money, bag, xp = 1000, {}, 100
GetMoney = function() return money end
CF.Progress.XP = function() return xp, 1000, 0 end
C_Item.GetItemCount = function(id) return bag[id] or 0 end
CF.Loot.EachStack = function(fn) for id, n in pairs(bag) do fn({ itemID = id, quality = id == 5 and 0 or 3, stackCount = n }, 0, 1) end end
local function Go(place) where = place; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(5) end
local function Down(id, name) T.fire("ENCOUNTER_START", id, name, 1, 5); T.run(10); T.fire("ENCOUNTER_END", id, name, 1, 5, 1, {}); T.fire("BOSS_KILL", id, name) end
local MINES, LIB, NEW, CORE = { "Deadmines", 36 }, { "Scarlet Monastery", 189 }, { "Somewhere New", 3000 }, { "Molten Core", 409, "raid" }

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local f, M = CF:Feature("journal", "runLog"), CF.modules.journal

-- Off: nothing is followed
Go(MINES); assert(not J.Run() and not M.char.run); Go(nil)
f:Set(true); T.run(1); assert(not J.Run())

-- A whole run
bag[7] = 1
Go(MINES)
local run = J.Run()
assert(run and run.instance == "mines" and run.name == "The Mines" and not run.part)
assert(J.RunNext(run).name == "Rhahk")
T.run(55); Down(2741, "whatever it's called here")
assert(run.bosses.Rhahk and math.abs(run.bosses.Rhahk - 70) <= 1, run.bosses.Rhahk)
assert(#run.order == 1, "the second event is the same kill")
T.fire("ENCOUNTER_START", 2742, "Sneed", 1, 5); T.run(5); T.fire("ENCOUNTER_END", 2742, "Sneed", 1, 5, 0, {}); T.fire("PLAYER_DEAD")
assert(run.wipes.Sneed == 1 and run.deaths == 1)
bag[7], bag[8], bag[5] = 3, 1, 9; T.fire("BAG_UPDATE_DELAYED"); T.run(2)
assert(run.items[7] == 2 and run.items[8] == 1 and not run.items[5], "grey things aren't kept")
bag[8] = nil; T.fire("BAG_UPDATE_DELAYED"); T.run(2); bag[8] = 1; T.fire("BAG_UPDATE_DELAYED"); T.run(2); assert(run.items[8] == 1)
money = 900; T.fire("PLAYER_MONEY"); money = 1200; T.fire("PLAYER_MONEY"); assert(run.money == 300)
xp = 400; T.fire("PLAYER_XP_UPDATE"); xp = 50; T.fire("PLAYER_XP_UPDATE"); assert(run.xp >= 300, run.xp)

-- A trip outside, money there doesn't count, then back
Go(nil); T.run(300); money = 9000; T.fire("PLAYER_MONEY"); assert(J.Run() == run)
Go(MINES); assert(J.Run() == run and run.money == 300)
Down(2742, "Sneed")
-- The end boss ends it; what drops after still counts
T.printed = {}
Down(2747, "Edwin")
assert(not J.Run() and J.RunNow() == run and run.done == run.bosses.Edwin)
assert(table.concat(T.printed):find("The Mines in %d+:%d%d%."), table.concat(T.printed))
bag[9] = 1; T.fire("BAG_UPDATE_DELAYED"); T.run(2)
Go(nil)
local log = J.RunLog("mines")
assert(#log == 1 and log[1].done and not log[1].part and #log[1].bosses == 3 and #log[1].items == 3 and log[1].wipes == 1 and log[1].deaths == 1)
assert(J.RunBest("mines").secs == run.done and J.RunBest("mines").parts[">Rhahk"] == run.bosses.Rhahk)
assert(J.RunText(log[1]):find("The Mines in .+: 3 bosses, 1 wipe, I died once%. My best so far"), J.RunText(log[1]))
-- Going back in without a reset is no new run
Go(MINES); assert(not J.Run() and #J.RunLog() == 1); Go(nil)

-- Reset: the next one is new, and faster
T.fire("CHAT_MSG_SYSTEM", "Deadmines has been reset."); assert(not J.RunNow())
Go(MINES); assert(J.Run() and J.Run() ~= run)
Down(2741, "R"); Down(2742, "S"); T.printed = {}; Down(2747, "E")
assert(table.concat(T.printed):find("your best yet %(it was"), table.concat(T.printed))
assert(J.RunBest("mines").secs == J.RunNow().done and #J.RunLog("mines") == 2)

-- Another copy of it, told by a creature's GUID
UnitGUID = function(u) return u == "target" and "Creature-0-70-36-" .. (T.copy or 111) .. "-644-0000" or "Player-70-0000ABCD" end
T.fire("PLAYER_TARGET_CHANGED"); Go(nil); T.copy = 222; Go(MINES)
T.fire("PLAYER_TARGET_CHANGED"); assert(J.Run() and J.Run().uid == "222" and not J.Run().done and not J.Run().part)
-- Gone too long: over, and with a boss dead it's kept as unfinished
Down(2741, "R"); Go(nil); T.run(31 * 60, 5)
assert(not J.RunNow() and #J.RunLog("mines") == 3 and not J.RunLog("mines")[1].done)
assert(J.RunBest("mines").secs < 100)

-- Wings: known by the part of the place, or by the first boss; the next one starts where that ended
UnitGUID = function() return "Player-70-0000ABCD" end
Go(LIB); assert(J.Run().instance == "i189"); sub = "Library"; T.fire("ZONE_CHANGED_INDOORS"); assert(J.Run().instance == "smlib")
Down(447, "Doan"); assert(J.RunNow().done, "its end boss"); assert(J.RunBosses(J.RunNow())[1].at == nil)
T.run(30); Down(448, "Herod"); assert(J.RunNow().instance == "smarm" and J.RunNow().done >= 39)
Go(nil); T.fire("CHAT_MSG_SYSTEM", "Scarlet Monastery has been reset.")

-- Where the end isn't known, every boss; hidden names go by the ID
Go(NEW); Down(90002, SECRET); assert(J.Run() and J.Run().bosses.Two); Down(90001, "One"); assert(J.RunNow().done); Go(nil)
f:SetOpt("ends", "all"); T.fire("CHAT_MSG_SYSTEM", "Deadmines has been reset.")
Go(MINES); Down(2747, "E"); assert(J.Run()); Down(2741, "R"); Down(2742, "S"); assert(J.RunNow().done); Go(nil)
f:SetOpt("ends", "last")

-- At the first fight
f:SetOpt("start", "fight"); T.fire("CHAT_MSG_SYSTEM", "Deadmines has been reset.")
Go(MINES); assert(not J.Run()); T.run(60); T.fire("PLAYER_REGEN_DISABLED"); assert(J.Run() and GetServerTime() - J.Run().started < 2)
f:SetOpt("start", "enter")

-- Reload: it goes on. Kills it doesn't know the start of don't make a best time.
Down(2741, "R"); local was = J.Run().started
f:Set(false); assert(not J.RunNow() and M.char.run); T.run(20); f:Set(true); assert(J.Run().started == was and J.Run().bosses.Rhahk)
f:Set(false); M.char.run = nil; f:Set(true); assert(J.Run().part)
f:Set(false); M.char.run = { instance = 5 }; f:Set(true); assert(J.Run().map == 36, "nonsense is thrown away"); Go(nil); T.run(31 * 60, 5)

-- Killed earlier in the lockout
C_RaidLocks = { IsEncounterComplete = function(map, id) return map == 409 and id == 663 end }
Go(CORE); run = J.Run(); assert(run.before.Lucifron and J.RunNext(run).name == "Ragnaros" and run.raid)
local n = J.RunBest("core"); Down(672, "Ragnaros"); assert(run.done and not J.RunBest("core") and not n); Go(nil)
T.run(31 * 60, 5); C_RaidLocks = nil

-- The leader's run
local share = CF:Feature("journal", "runShare")
local group, leader = false, "party1"
IsInGroup = function(c) return group and c == nil end
UnitExists = function(u) return group and (u == "party1" or u == "party2") end
UnitName = function(u) if u == "player" then return "Tester" end if u == "party1" then return "Anna", "Reed" end if u == "party2" then return "Bo", "Hill" end end
RegionalUniqueNamesEnabled = function() return true end
UnitIsGroupLeader = function(u) return u == leader end
local function Hear(text, sender, channel) T.fire("CHAT_MSG_ADDON", "CVRGE", "1:run:5:1:1:" .. text, channel or "PARTY", sender) end
T.sent = {}; group = true; T.fire("GROUP_ROSTER_UPDATE"); share:Set(true); T.run(5); assert(#T.sent == 0, "nothing to tell outside")
Go(MINES); assert(T.sent[1][2]:find(":%?:36$") and #T.sent == 1, T.sent[1] and T.sent[1][2])
local t0 = GetServerTime() - 600
for _, bad in ipairs({ "s:36:5:w:", ("s:36:%d:w:"):format(GetServerTime() + 5000), ("s:36:%d:w:2741,9000,Rhahk"):format(t0), ("s:36:%d:w:2741,60"):format(t0), "junk", ("s:37:%d:w:"):format(t0) }) do Hear(bad, "Anna Reed") end
local good = ("s:36:%d:w:2741,60,Rhahk;0,90,Nobody"):format(t0)
Hear(good, "Bo Hill"); Hear(good, "Carl Vane"); Hear(good, "Anna Reed", "WHISPER"); assert(J.Run().started > t0)
Hear(good, "Anna Reed"); run = J.Run()
assert(run.started == t0 and run.bosses.Rhahk == 60 and not run.bosses.Nobody and #run.order == 1 and not run.part)
assert(run.who["Anna Reed"])
-- Leading: answers, and tells at a kill
leader = "player"; T.sent = {}; Hear("?:36", "Carl Vane"); T.run(8); assert(#T.sent == 0)
Hear("?:36", "Bo Hill"); Hear("?:36", "Bo Hill"); T.run(8); assert(#T.sent == 1 and T.sent[1][2]:find("s:36:" .. t0 .. ":w:2741,60,Rhahk", 1, true), T.sent[1][2])
Down(2742, "Sneed"); T.run(8); assert(#T.sent == 2 and T.sent[2][2]:find("2742,%d+,Sneed"))
share:Set(false); T.sent = {}; Hear("?:36", "Bo Hill"); T.run(8); assert(#T.sent == 0)

-- The window, deleting, and resetting
for _, r in ipairs(J.RunLog()) do assert(r.started and r.secs) end
SlashCmdList.CONVRGEFOREVER("runs mines"); local w = J.runsWindow
assert(w:IsShown() and w.key == "mines" and #w.runs.data >= 4 and #w.drops.data >= 3)
w.runs.data[1].tip(GameTooltip); w.runs.data[1].onClick(); assert(w.run)
ChatFrameUtil = { OpenChat = function(text) T.chat = text end }; w.chat:Click(); assert(T.chat:find("The Mines"))
w.splits:Click(); n = #J.RunLog("mines"); w.delete:Click(); assert(#J.RunLog("mines") == n - 1)
w.clear:Click(); T.popups[#T.popups].data(); assert(#J.RunLog("mines") == 0 and not J.RunBest("mines") and #J.RunLog() > 0)
local resets = 0
ResetInstances = function() resets = resets + 1 end
local popups = #T.popups
J.ResetDungeons(); assert(#T.popups == popups, "not while inside"); Go(nil); leader = "party1"; J.ResetDungeons(); assert(#T.popups == popups)
leader = "player"; w.reset:Click(); assert(#T.popups == popups + 1 and resets == 0); T.popups[#T.popups].data(); assert(resets == 1)
-- The log has an end
f:Set(false); f:Set(true)
for i = 1, 320 do table.insert(M.db.runs.log, 1, M.db.runs.log[1]) end
Go(NEW); Down(90001, "One"); Go(nil); assert(#M.db.runs.log == 300)
M.db.runs.log[5] = "nonsense"; M.db.runs.log[6] = 7; assert(#J.RunLog() == 298)
f:Set(false); T.run(20); T.fire("ENCOUNTER_END", 1, "x", 1, 5, 1)
