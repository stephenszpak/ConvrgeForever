-- before: ConvrgeForeverDB = { modules = { progress = true, played = true } }
-- Experience per hour: level-ups, quests, time away, reloads. Then the level history.
local CF = CF_NS
local P = CF.Progress
local xp, need, level, clock = 100, 1000, 14, 1000000
UnitXP, UnitXPMax, GetXPExhaustion = function() return xp end, function() return need end, function() end
UnitLevel, GetMaxPlayerLevel = function() return level end, function() return 60 end
time = function(t) return t and os.time(t) or clock + T.now end
COMBATLOG_XPGAIN_FIRSTPERSON = "%s dies, you gain %d experience."
COMBATLOG_XPGAIN_EXHAUSTION1_GROUP = "Mit %2$d (%3$s, %4$s, +%5$d) stirbt %1$s."
ERR_ZONE_EXPLORED_XP = "Discovered %s: %d experience gained"
local asked, resting, afk = 0, false, false
RequestTimePlayed = function() asked = asked + 1 end
IsResting = function() return resting end
UnitIsAFK = function() return afk end
local function Near(a, b, by) return a and math.abs(a - b) <= (by or 1) end
local function Gain(n)
    xp = xp + n
    T.fire("PLAYER_XP_UPDATE", "player"); T.run(1)
end
local function LevelUp(over, max)
    level, xp, need = level + 1, over, max
    T.fire("PLAYER_LEVEL_UP", level)
    T.fire("PLAYER_XP_UPDATE", "player"); T.run(1)
end

T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false)
local f, h = CF:Feature("progress", "xpRate"), CF:Feature("progress", "levelHistory")
assert(not f.active and not h.active and not ConvrgeForeverXPRate and P.Rate() == nil)
Gain(50); assert(not CF.char.progress.rate and not CF.db.progress.levels, "off keeps nothing")

f:Set(true); T.run(2)
local win, S = ConvrgeForeverXPRate, CF.char.progress.rate
assert(win:IsShown())
local function Row(label)
    for _, r in ipairs(win.rows) do if r.label:GetText() == label and r.label:IsShown() then return r.value:GetText() end end
end
assert(Row("XP per hour") == "-" and Row("Next level in") == "-" and not Row("Time played"))
Gain(100); Gain(100); Gain(100)
assert(S.xp == 300 and P.Rate() == nil, "too early to say")

-- Kills and exploring
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "A Boar dies, you gain 120 experience. (+20 group bonus)")
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "Mit 80 (+40, Rested, +5) stirbt Boar 7.")
T.fire("CHAT_MSG_COMBAT_XP_GAIN", "You gain 50 experience."); T.fire("CHAT_MSG_COMBAT_XP_GAIN", SECRET)
T.fire("UI_INFO_MESSAGE", 1, "Discovered Bay 9: 60 experience gained"); T.fire("CHAT_MSG_SYSTEM", "Discovered Bay 9: 60 experience gained")
assert(S.kill == 200 and S.explore == 60, S.kill .. " " .. S.explore)

T.run(1800 - S.secs)
local perHour, left = P.Rate()
assert(Near(perHour, 600, 2), tostring(perHour))
assert(Near(left, (need - xp) / 600 * 3600, 15), tostring(left))
assert(Row("XP per hour") == "600" or Row("XP per hour") == "599")
assert(Row("XP this session") == "300" and Row("Session") == "30m" and Row("Level up around") ~= "-")

-- A level-up: what was left of the old level counts, once
LevelUp(70, 1200)
assert(S.xp == 300 + (1000 - 450) + 70, S.xp)
T.fire("PLAYER_XP_UPDATE", "player"); T.run(1); assert(S.xp == 920)

-- Hidden values: nothing is lost
xp = SECRET; T.fire("PLAYER_XP_UPDATE", "player"); T.run(1)
assert(S.xp == 920); perHour, left = P.Rate(); assert(perHour and left == nil)
xp = 100; Gain(0); assert(S.xp == 950)

-- Away
local before = S.secs
afk = true; T.run(300); assert(S.secs - before < 2)
afk = SECRET; T.run(60); assert(S.secs - before < 2, "still away as far as we know")
afk = false; T.run(60); assert(Near(S.secs - before, 60, 2))
f:SetOpt("skipAway", false); afk = true; T.run(60); assert(Near(S.secs - before, 120, 3)); afk = false

-- Hiding; counting goes on
resting = true; f:SetOpt("hideRest", true); assert(not win:IsShown())
resting = false; T.fire("PLAYER_UPDATE_RESTING"); assert(win:IsShown())
f:SetOpt("hideCombat", true); T.fire("PLAYER_REGEN_DISABLED"); assert(not win:IsShown())
T.run(2); assert(not win:IsShown()); T.fire("PLAYER_REGEN_ENABLED"); assert(win:IsShown())
f:SetOpt("window", false); assert(not win:IsShown())
Gain(50); assert(S.xp == 1000 and P.Rate())
CF.Layout.Open(); T.run(0.2); CF.Layout.Close(); assert(not win:IsShown())
f:SetOpt("window", true); CF.Layout.Open(); T.run(1.5); assert(Row("XP per hour") == "12,400"); CF.Layout.Close(); T.run(1)
win:GetScript("OnEnter")(win)

-- A reload or a short break goes on; a long one doesn't; what came while off isn't counted
f:Set(false); assert(not win:IsShown() and P.Rate() == nil)
xp = xp + 300; clock = clock + 300
f:Set(true); T.run(2); assert(CF.char.progress.rate == S and S.xp == 1000)
f:Set(false); clock = clock + 700; f:Set(true); T.run(2)
S = CF.char.progress.rate; assert(S.xp == 0 and S.secs < 5)

-- A pile of quests handed in at once isn't a pace
for _ = 1, 3 do T.fire("QUEST_TURNED_IN", 5, 100, 0); Gain(100) end
T.run(200 - S.secs)
assert(Near(P.Rate(), 300 * 3, 2), tostring(P.Rate()))
f:SetOpt("sources", true); assert(Row("From") == "quests 100%")
-- The last half hour only
T.run(3600 - S.secs); assert(Near(P.Rate(), 300, 2))
Gain(50); f:SetOpt("over", "RECENT"); assert(Near(P.Rate(), 100, 6), tostring(P.Rate()))

-- The menu, and starting over
local menu = {}
MenuUtil = { CreateContextMenu = function(owner, fn)
    fn(owner, { CreateTitle = function() end, CreateButton = function(_, text, click) menu[text] = click end })
end }
win:GetScript("OnMouseUp")(win, "RightButton")
menu["Start the session over"](); S = CF.char.progress.rate; assert(S.xp == 0 and P.Rate() == nil)
menu["Hide this window"](); assert(not win:IsShown())
menu["Settings"]()

---------------------------------------------------------------------------
-- Level history. The server says 10,000 s played, 600 on this level.
T.fire("TIME_PLAYED_MSG", 10000, 600)
f:Set(false); asked = 0
h:Set(true); T.run(100); assert(asked == 0, "Time Played had it already")
local key = CF.modules.played.PlayerKey()
local rec = CF.db.progress.levels[key]
assert(rec.from == 15 and rec.name == "Tester" and not next(rec.at), "no made-up levels")
T.printed = {}
LevelUp(0, 1400)
local e = rec.at[16]
assert(Near(e.played, 10100, 2) and Near(e.took, 700, 2) and not e.est and e.zone == "Durotar" and e.t)
assert(T.printed[1]:find("level 15 took 11m"), T.printed[1])
T.fire("PLAYER_LEVEL_UP", 16); T.run(1); assert(#T.printed == 1 and rec.at[16] == e, "not a new level")
assert(asked == 0)
local total, onLevel = CF.modules.played.Current(); assert(Near(total, 10101, 3) and onLevel < 5, "Time Played starts the level at 0 too")

-- /played not known at the level-up: a guess first, put right by the answer, with no chat line
h:Set(false); CF.modules.played.db.chars[key].manual = true
h:Set(true); T.run(50); assert(asked == 1); T.printed, asked = {}, 0
level = 17; T.fire("PLAYER_LEVEL_UP", SECRET); T.run(1.5)
assert(rec.at[17].est and asked == 1 and not DEFAULT_CHAT_FRAME:IsEventRegistered("TIME_PLAYED_MSG"))
T.fire("TIME_PLAYED_MSG", 11000, 2)
assert(not rec.at[17].est and Near(rec.at[17].played, 10998, 1) and Near(rec.at[17].took, 10998 - e.played, 2) and not rec.at[17].tookEst)
assert(#T.printed == 1); T.run(10); assert(#T.printed == 1)
-- And one that's never answered
h:Set(false); CF.modules.played.db.chars[key].manual = true; h:Set(true); T.run(5); T.printed = {}
LevelUp(0, 1600); assert(rec.at[18].est and #T.printed == 0); T.run(10)
assert(#T.printed == 1 and T.printed[1]:find("about"))

-- The window
CF.db.progress.levels["Other-X"] = { name = "Other", class = "MAGE", since = 5, from = 9, ruleset = "X",
    at = { [10] = { t = 50, played = 4000, took = 500 }, [16] = { t = 900, played = 9000 }, [20] = { t = 999 } } }
CF.Open("progress", "rate"); T.run(0.2)
h.options[3].click(h)
local log = P.levelWindow
assert(log:IsShown() and #log.one.data == 3 and log.one.data[1].cols[1] == 18)
assert(log.hint:GetText():find("from level 15"))
log.chars.data[1].onClick(); assert(#log.one.data == 3 and log.one.data[1].cols[3] == "-")
for _, r in ipairs(log.one.data) do r.tip(GameTooltip) end
h:SetOpt("shown", "10"); assert(#log.one.data == 2)
h:SetOpt("shown", "ALL")
log.mode = "SIDE"; log.Update()
assert(#log.sideList.data == 5 and log.sideList:IsShown() and not log.one:IsShown())
local found
for _, r in ipairs(log.sideList.data) do if r.cols[1] == 16 then found = r.cols end end
assert(found[2] == "2h 30m" and found[3] == "2h 48m", tostring(found[2]) .. tostring(found[3]))
log.chars.data[1].onClick(); assert(#log.sideList.data == 3)
log.chars.data[1].tip(GameTooltip)

-- Top level: the last bit counts, then the window goes
f:SetOpt("window", true); f:Set(true); T.run(2); S = CF.char.progress.rate
local had = S.xp
level = 60; T.fire("PLAYER_LEVEL_UP", 60); T.run(2)
assert(S.xp - had == need - xp and not win:IsShown())
f:SetOpt("hideTop", false); assert(win:IsShown() and not Row("XP per hour") and Row("Session"))
f:Set(false); h:Set(false)
T.fire("PLAYER_LEVEL_UP", 61); T.fire("PLAYER_LOGOUT"); T.run(5)
