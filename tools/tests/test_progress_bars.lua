-- before: ConvrgeForeverDB = { modules = { progress = true } }
-- The experience and reputation bars: what they draw and say, and that they clean up.
local CF = CF_NS
local xp, rep = CF:Feature("progress", "xpBar"), CF:Feature("progress", "repBar")
local function Near(a, b, what) assert(math.abs(a - b) < 0.001, ("%s: %s, not %s"):format(what, tostring(a), tostring(b))) end
local function Is(a, b) assert(a == b, ("%s, not %s"):format(tostring(a), tostring(b))) end

-- The player, their quests and their pet
local me = { level = 20, xp = 4000, max = 10000, rested = 2000 }
UnitLevel = function(u) return u == "pet" and me.petLevel or me.level end
GetMaxPlayerLevel = function() return 60 end
UnitXP, UnitXPMax = function() return me.xp end, function() return me.max end
GetXPExhaustion = function() return me.rested end
local quests = {
    { isHeader = true, title = "Durotar" },
    { questID = 11, xp = 1500, done = true },
    { questID = 12, xp = 700 },
    { questID = 13, xp = 9999, done = true, isHidden = true },
}
C_QuestLog.GetNumQuestLogEntries = function() return #quests, #quests end
C_QuestLog.GetInfo = function(i) return quests[i] end
C_QuestLog.ReadyForTurnIn = function(id) for _, q in ipairs(quests) do if q.questID == id then return q.done or false end end end
GetQuestLogRewardXP = function(id) for _, q in ipairs(quests) do if q.questID == id then return q.xp, q.xp end end return 0, 0 end

-- The game's bars
local function GameBar()
    local b = CreateFrame("Frame")
    b.mouse, b.ExhaustionTick = true, false
    b.IsMouseEnabled = function(self) return self.mouse end
    b.EnableMouse = function(self, on) assert(not T.combat, "in combat"); self.mouse = on end
    return b
end
StatusTrackingBarManager = CreateFrame("Frame")
MainStatusTrackingBarContainer = { bars = { [4] = GameBar() } }
SecondaryStatusTrackingBarContainer = { bars = { [1] = GameBar() } }
local gameBar = MainStatusTrackingBarContainer.bars[4]
local edit = {}
EventRegistry = { RegisterCallback = function(_, name, fn) edit[name] = fn end }

T.fire("PLAYER_LOGIN")
T.run(1)
assert(not xp.bar and not rep.bar, "nothing until it's switched on")

---------------------------------------------------------------------------
-- Experience
---------------------------------------------------------------------------
xp:Set(true)
local b = xp.bar
local text = function(spot) return b.texts[spot]._text end
assert(b:IsShown())
Is(text("left"), "Level 20"); Is(text("middle"), "4,000 / 10,000"); Is(text("right"), "40.0%")
Near(b.fills.fill._value, 0.4, "experience")
Near(b.fills.ready._value, 0.55, "finished quests go past it")
assert(not b.fills.open:IsShown(), "unfinished quests are an option")
Near(b.fills.rested._value, 0.75, "rested goes past those")
assert(not b.cap:IsShown())
xp:SetOpt("open", true)
Near(b.fills.open._value, 0.62, "unfinished quests")
Near(b.fills.rested._value, 0.82, "rested")

-- Enough in finished quests to level, and never past the end
me.xp = 9000
T.fire("PLAYER_XP_UPDATE", "player"); T.run(0.5)
assert(b.cap:IsShown() and b.fills.ready._value == 1 and b.fills.rested._value == 1)
assert(b.fade._playing, "a gain lights up")
xp:SetOpt("middle", "QUESTS"); Is(text("middle"), "Quests 2,200 (level up)")
xp:SetOpt("middle", "LEFT"); Is(text("middle"), "1,000 to go")
xp:SetOpt("middle", "RESTED"); Is(text("middle"), "Rested 2,000")

-- The pace, once there is one
xp:SetOpt("middle", "TIME")
Is(text("middle"), "")
local rate = CF.Progress.Rate
CF.Progress.Rate = function() return 12345, 5400 end
T.run(11)
Is(text("middle"), "1h 30m to level")
xp:SetOpt("middle", "RATE"); Is(text("middle"), "12,345 per hour")
xp:SetOpt("middle", "NOW")
assert(not xp.pace, "no clock without a text that needs it")
CF.Progress.Rate = rate

-- A new level
b.fade:Stop()
me.level, me.xp = 21, 100
quests[2].done, quests[2].xp = false, 300
T.fire("PLAYER_LEVEL_UP", 21); T.run(0.5)
assert(b.fade._playing and text("left") == "Level 21" and not b.cap:IsShown())
xp:SetOpt("effects", false)
b.fade:Stop(); me.xp = 200; T.fire("PLAYER_XP_UPDATE"); T.run(0.5)
assert(not b.fade._playing, "effects are optional")

-- Nothing of ours runs by itself
for _, f in ipairs({ b, b.over, b.fills.fill }) do assert(not f._scripts.OnUpdate) end

-- Text only while you point at it, a tooltip, and the chat box
xp:SetOpt("text", "HOVER")
Is(text("left"), "")
b._scripts.OnEnter(b); Is(text("left"), "Level 21")
b._scripts.OnLeave(b); Is(text("left"), "")
local typed
ChatFrameUtil = { GetActiveWindow = function() end }
b:Click()
ChatFrameUtil.GetActiveWindow = function() return { Insert = function(_, t) typed = t end } end
b:Click()
Is(typed, "Level 21: 200 of 10,000 experience (2.0%), 9,800 to go")
xp:SetOpt("text", "ALWAYS")

-- Upright, with marks
xp:SetOpt("ticks", 10); xp:SetOpt("vertical", true)
assert(b:GetHeight() == 500 and b:GetWidth() == 16 and #b.ticks == 9)
xp:SetOpt("ticks", 4); xp:SetOpt("vertical", false)
assert(b.ticks[3]:IsShown() and not b.ticks[4]:IsShown())

-- A value the client hides: the bar keeps what it had
me.xp = SECRET
T.fire("PLAYER_XP_UPDATE"); T.run(0.5)
assert(b:IsShown() and text("middle") == "200 / 10,000")
me.xp = 300

-- Combat
xp:SetOpt("hideCombat", true)
T.fire("PLAYER_REGEN_DISABLED")     -- the lockdown comes a moment later
assert(not b:IsShown()); T.combat = true
T.fire("PLAYER_XP_UPDATE"); T.run(0.5)
assert(not b:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(b:IsShown())

-- The game's bars: hidden and deaf, shown in Edit Mode, put back; never in combat
local game = StatusTrackingBarManager
T.combat = true
xp:SetOpt("hideGame", true)
assert(game:GetAlpha() == 1)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(game:GetAlpha() == 0 and not gameBar.mouse and game:IsShown())
edit["EditMode.Enter"](); assert(game:GetAlpha() == 1 and gameBar.mouse)
edit["EditMode.Exit"](); assert(game:GetAlpha() == 0)
rep:Set(true); rep:SetOpt("hideGame", true)
xp:Set(false)
assert(not b:IsShown() and game:GetAlpha() == 0, "the other bar still wants them hidden")
rep:Set(false)
assert(game:GetAlpha() == 1 and gameBar.mouse)

-- The pet, also when you're at the top yourself but it isn't
HasPetUI = function() return me.petLevel ~= nil, true end
GetPetExperience = function() return 50, 200 end
xp:Set(true)
assert(not xp.pet or not xp.pet:IsShown())
me.petLevel = 18
T.fire("UNIT_PET", "player"); T.run(0.5)
assert(xp.pet:IsShown() and xp.pet.fill._value == 0.25)
me.petLevel = 21
T.fire("UNIT_PET_EXPERIENCE", "pet"); T.run(0.5)
assert(not xp.pet:IsShown(), "as high as you")
me.level, me.petLevel = 60, 59
T.fire("PLAYER_LEVEL_UP", 60); T.run(0.5)
assert(not b:IsShown() and xp.pet:IsShown())
CF.Layout.Open(); T.run(0.1); assert(b:IsShown(), "something to move")
CF.Layout.Close(); T.run(0.1); assert(not b:IsShown())
xp:Set(false)
assert(not xp.pet:IsShown())

---------------------------------------------------------------------------
-- Reputation
---------------------------------------------------------------------------
FACTION_BAR_COLORS = { [4] = { r = 1, g = 1, b = 0 }, [5] = { r = 0, g = 0.6, b = 0.1 } }
local function F(id, name, reaction, standing, from, to)
    return { factionID = id, name = name, reaction = reaction, currentStanding = standing, currentReactionThreshold = from, nextReactionThreshold = to }
end
local org, buc = F(76, "Orgrimmar", 5, 5000, 3000, 9000), F(81, "Thunder Bluff", 4, 1000, 0, 3000)
local factions, watched, setTo = { { factionID = 1, name = "Horde", isHeader = true }, org, buc }, org, nil
C_Reputation = {
    GetNumFactions = function() return #factions end,
    GetFactionDataByIndex = function(i) return factions[i] end,
    GetFactionDataByID = function(id) for _, d in ipairs(factions) do if d.factionID == id then return d end end end,
    GetWatchedFactionData = function() return watched end,
    SetWatchedFactionByID = function(id) setTo = id end,
}
rep:Set(true)
b = rep.bar
assert(b:IsShown())
Is(text("left"), "Orgrimmar (Friendly)"); Is(text("right"), "2,000 / 6,000")
Near(b.fills.fill._value, 1 / 3, "reputation")

-- It turns to the faction you gain the most with, and back
buc.currentStanding, org.currentStanding = 1250, 5025
T.fire("FACTION_STANDING_CHANGED", 81, 1250); T.fire("UPDATE_FACTION"); T.run(0.5)
Is(text("left"), "Thunder Bluff (Neutral)")
assert(b.fade._playing and not setTo, "what you watch is yours")
rep:SetOpt("middle", "SESSION"); Is(text("middle"), "+250 this session")
b:Click("RightButton"); Is(setTo, 81)
T.run(125)
Is(text("left"), "Orgrimmar (Friendly)"); Is(text("middle"), "+25 this session")

-- A loss doesn't turn it, nor a gain with the option off
buc.currentStanding = 1200
T.fire("UPDATE_FACTION"); T.run(0.5); Is(text("left"), "Orgrimmar (Friendly)")
rep:SetOpt("follow", false); buc.currentStanding = 1300
T.fire("UPDATE_FACTION"); T.run(0.5); Is(text("left"), "Orgrimmar (Friendly)")

-- The reputation window, not in combat
local opened
ToggleCharacter = function(tab) opened = tab end
ChatFrameUtil = nil
T.combat = true; b:Click(); assert(not opened)
T.combat = false; b:Click(); Is(opened, "ReputationFrame")

-- Exalted, a friendship and a renown faction
watched = F(76, "Orgrimmar", 8, 42000, 42000, 42000)
T.fire("UPDATE_FACTION"); T.run(0.5)
assert(text("left") == "Orgrimmar (Exalted)" and text("right") == "" and b.fills.fill._value == 1)
C_GossipInfo = { GetFriendshipReputation = function(id)
    return { friendshipFactionID = id == 900 and 900 or 0, standing = 150, reactionThreshold = 100, nextThreshold = 300, reaction = "Buddy" }
end }
watched = F(900, "Cook", 5, 150, 0, 0)
T.fire("UPDATE_FACTION"); T.run(0.5)
Is(text("left"), "Cook (Buddy)"); Is(text("right"), "50 / 200")
C_Reputation.IsMajorFaction = function(id) return id == 901 end
C_MajorFactions = { GetMajorFactionData = function() return { renownLevel = 3, renownReputationEarned = 500, renownLevelThreshold = 2500, maxLevel = 20 } end }
watched = F(901, "Explorers", 5, 500, 0, 2500)
T.fire("UPDATE_FACTION"); T.run(0.5)
Is(text("left"), "Explorers (Renown 3)"); Is(text("right"), "500 / 2,500")

watched = nil
T.fire("UPDATE_FACTION"); T.run(0.5)
assert(not b:IsShown(), "nothing watched")
watched = org; rep:Set(false); T.fire("UPDATE_FACTION"); T.run(0.5)
assert(not b:IsShown())

---------------------------------------------------------------------------
-- EllesmereUI's bars for the same thing
---------------------------------------------------------------------------
local O = CF.Overlaps
local theirs = { useBlizzardDataBars = true, bars = { XPBar = { barVisibility = "always" }, RepBar = { barVisibility = "never" } } }
local addon = { db = { profile = theirs }, VisibilityCompat = {
    IsNever = function(s) return s.barVisibility == "never" end, ApplyMode = function(s, mode) s.barVisibility = mode end } }
EllesmereUI = { Lite = { GetAddon = function() return addon end } }
T.addons = { EllesmereUIActionBars = true }
me.level = 20
xp:Set(true)
Is(O.State(O.For("progress", "xpBar")), "ours")
theirs.useBlizzardDataBars = false
Is(O.State(O.For("progress", "xpBar")), "both")
Is(O.State(O.For("progress", "repBar")), nil)
assert(O.UseOurs(O.For("progress", "xpBar")) and theirs.bars.XPBar.barVisibility == "never" and xp.active)
