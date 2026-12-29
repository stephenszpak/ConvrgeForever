-- before: ConvrgeForeverDB = { modules = { bg = true, stash = false, gold = false, gear = false, lfg = false, turnin = false, played = false, consumes = false, carrot = false } }
-- The enemy team: rows from the scoreboard that only change out of combat, its filter, and values that are hidden.
local CF = CF_NS
local meta = getmetatable(UIParent)
local index = meta.__index
local guarded = {}
meta.__index = function(t, k)
    if (guarded[t] or t == ConvrgeForeverEnemyTeam) and (k == "SetPoint" or k == "SetShown" or k == "Show" or k == "Hide" or k == "SetSize"
        or k == "ClearAllPoints" or k == "SetAttribute") then
        assert(not T.combat, k .. " on a protected frame in combat")
    end
    return index(t, k)
end
local inside, asked = false, 0
GetInstanceInfo = function() if inside then return "Arathi Basin", "pvp", 0, "", 15, 0, false, 529 end return "Durotar", "none", 0, "", 0, 0, false, 1 end
RequestBattlefieldScoreData = function() asked = asked + 1 end
GetBattlefieldArenaFaction = function() return 0 end
local board = {}
local function P(name, class, side) return { name = name, classToken = class, raceName = "Human", faction = side or 1, killingBlows = SECRET, talentSpec = SECRET, guid = SECRET } end
GetNumBattlefieldScores = function() return #board end
C_PvP = C_PvP or {}
C_PvP.GetScoreInfo = function(i) return board[i] end
C_PvP.GetTeamInfo = function() return { size = 3 } end
local target
UnitIsPlayer = function() return target ~= nil end
local name = UnitName
UnitName = function(u) if u == "target" then return target end return name(u) end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false)
local f = CF:Feature("bg", "enemyTeam")
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(10); assert(not f.list and asked == 0, "off makes and asks nothing")
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false)
f:Set(true); T.run(10); assert(f.list and not f.list.frame:IsShown() and asked == 0 and not f.ticker, "nothing outside")
CF.Layout.Open(); assert(f.list.frame:IsShown() and f.list.rows[1]:GetAttribute("macrotext1") == ""); CF.Layout.Close(); assert(not f.list.frame:IsShown())

board = { P("Zed Stone", "WARRIOR"), P("Own Friend", "MAGE", 0), P("Anna Vale", "MAGE"), P("Bea Ash-Other", "PRIEST") }
inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(2)
local v = f.list
for _, b in ipairs(v.rows) do guarded[b] = true end
local function Row(i) return v.rows[i].who and v.rows[i].who.name end
local function Macro(i) return v.rows[i]:GetAttribute("macrotext1") end
local function Read() T.fire("UPDATE_BATTLEFIELD_SCORE"); T.run(1.5) end
assert(v.shown == 3 and Row(1) == "Anna Vale" and Row(2) == "Bea Ash-Other" and Row(3) == "Zed Stone" and v.frame:IsShown())
assert(Macro(1) == "/targetexact Anna Vale" and Macro(3) == "/targetexact Zed Stone" and v.rows[1]:GetAttribute("type1") == "macro")
assert(asked > 0 and v.title:GetText():find("3"))
local n = asked; T.run(60); assert(asked - n <= 8, "asked slowly")

-- Your target is marked, also when the scoreboard adds a ruleset; a hidden one isn't guessed at
target = "Bea Ash"; T.fire("PLAYER_TARGET_CHANGED"); assert(v.rows[2].mark:IsShown() and not v.rows[1].mark:IsShown())
target = SECRET; T.fire("PLAYER_TARGET_CHANGED"); assert(not v.rows[2].mark:IsShown())

-- In combat the rows stay whose they were: one leaves, one joins
T.combat = true
board = { P("Zed Stone", "WARRIOR"), P("Bea Ash-Other", "PRIEST"), P("Abel New", "DRUID") }; Read()
assert(v.shown == 3 and Row(1) == "Anna Vale" and Macro(1) == "/targetexact Anna Vale")
assert(v.rows[1].bar.value:GetText() == "left" and v.title:GetText():find("+1 new", 1, true), v.title:GetText())
f:SetOpt("width", 200); f:SetOpt("race", true)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(v.shown == 3 and Row(1) == "Abel New" and Macro(1) == "/targetexact Abel New" and Row(2) == "Bea Ash-Other" and v.rows[1]:GetWidth() == 200)
assert(v.rows[1].bar.value:GetText() == "Human" and not v.title:GetText():find("new"))

-- The game's scoreboard filtered to your own side: who was known stays. An empty team is empty
board = { P("Own Friend", "MAGE", 0) }; Read(); assert(v.shown == 3 and v.rows[1].bar.value:GetText() == "Human")
-- Something that can't be read yet doesn't make anybody gone
board = { P("Zed Stone", "WARRIOR"), P(SECRET, "MAGE") }; Read(); assert(v.shown == 3)
C_PvP.GetTeamInfo = function() return { size = 0 } end
board = {}; Read(); assert(not v.frame:IsShown())

-- Many of them, in columns, cut off at the most wanted
for i = 1, 40 do board[i] = P(("Foe%02d Last"):format(i), i % 2 == 0 and "MAGE" or "ROGUE") end
f:SetOpt("rows", 30); f:SetOpt("columns", 2); f:SetOpt("sort", "name"); Read()
assert(v.shown == 30 and Row(30) == "Foe30 Last" and v.title:GetText():find("30 shown"))
f:SetOpt("firstOnly", true); assert(v.rows[1].bar.label:GetText() == "Foe01" and Macro(1) == "/targetexact Foe01 Last")

-- Joined in the middle of a fight: it waits
inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); assert(not v.frame:IsShown() and not f.ticker)
for _, b in ipairs(v.rows) do guarded[b] = true end
T.combat, inside = true, true; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(2); assert(not v.frame:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(v.frame:IsShown() and v.shown == 30)
-- Switched off in a fight: out of sight at once, gone after it
T.combat = true; f:Set(false); assert(v.frame:GetAlpha() == 0); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not v.frame:IsShown())
n = asked; Read(); T.run(20); assert(asked == n and not v.frame:IsShown())

C_PvP, GetNumBattlefieldScores, RequestBattlefieldScoreData, GetBattlefieldArenaFaction = nil, nil, nil, nil
f:Set(true); Read(); T.run(20); f:Set(false)
