-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Journal: quests on the map, tooltips and nameplates, and the group's progress.
local CF = CF_NS
rawset(Enum, "TooltipDataType", { Item = 0, Unit = 2, Object = 9 })
rawset(Enum, "TooltipDataLineType", { None = 0, QuestObjective = 8, QuestTitle = 17, QuestPlayer = 18 })
local posts = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) posts[kind] = posts[kind] or {}; table.insert(posts[kind], fn) end
local entries, done, poi, offers = {}, {}, {}, {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_QuestLog.GetNumQuestLogEntries = function() return #entries, #entries end
C_QuestLog.GetInfo = function(i) return entries[i] end
local function Entry(id) for _, e in ipairs(entries) do if e.questID == id then return e end end end
C_QuestLog.GetQuestObjectives = function(id) return (Entry(id) or {}).objectives end
C_QuestLog.ReadyForTurnIn = function(id) return (Entry(id) or {}).ready or false end
C_QuestLog.GetQuestsOnMap = function() return poi end
C_QuestLine = { GetAvailableQuestLines = function() return offers end, GetForceVisibleQuests = function() return {} end }
GetCVarBool = function(name) return name == "questPOI" end
UnitQuestTrivialLevelRange = function() return 100 end
T.map, T.pos = 1411, { 0.5, 0.5 }
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local J = CF.Journal
local function On(key) local f = CF:Feature("journal", key); f:Set(true); assert(f.active and not f.failed, key); return f end
entries = {
    { title = "Cutting Teeth", questID = 788, objectives = { { text = "0/10 Mottled Boar slain", type = "monster", finished = false, numFulfilled = 3, numRequired = 10 } } },
    { title = "Winds in the Desert", questID = 834, ready = true, objectives = {} },
}

-- The map
local pins = On("questPins"); T.run(1)
T.OpenMap(1411); T.run(1)
local canvas = WorldMapFrame:GetCanvas()
local function Pins()
    local found = {}
    for _, p in ipairs(T.frames) do
        if p.data and p.icon and p:IsShown() and p:GetParent() and p:GetParent():GetParent() == canvas then
            for _, id in ipairs(p.data.open or {}) do found["open" .. id] = p end
            for _, id in ipairs(p.data.ready or {}) do found["ready" .. id] = p end
            if p.data.id then found["area" .. p.data.id] = p end
        end
    end
    return found
end
local found = Pins()
assert(found.open786 and found.ready834 and found.area788 and not found.open788 and not found.open789, "givers, enders and areas")
local shownPin, went = found.open786, nil
CF.Map.Go = function(map, x, y) went = map end
shownPin:GetScript("OnEnter")(shownPin); shownPin:GetScript("OnClick")(shownPin, "LeftButton"); assert(went == 1411)
found.area788:GetScript("OnEnter")(found.area788); found.area788:GetScript("OnClick")(found.area788, "RightButton")
poi, offers = { { questID = 788, x = 0.5, y = 0.5 }, { questID = 834, x = 0.1, y = 0.1 } }, { { questID = 786, isHidden = false } }
pins:SetOpt("size", 20); T.run(1)
found = Pins()
assert(not found.area788 and not found.ready834 and not found.open786 and found.open817, "the game's own aren't doubled")
pins:SetOpt("mini", true); T.run(1)
pins:Set(false); T.run(1); assert(not next(Pins()))

-- The group
local people = { party1 = "Anna" }
UnitExists = function(u) return people[u] ~= nil end
UnitName = function(u) if u == "player" then return "Tester" end if people[u] then return people[u], "Reed" end end
IsInGroup = function(kind) return next(people) ~= nil and kind == nil end
IsInRaid = function() return false end
RegionalUniqueNamesEnabled = function() return true end
local share = On("shareProgress"); T.run(10)
local sent = T.sent[#T.sent]
assert(sent[3] == "PARTY" and sent[2]:find("?788:3/10;834r:", 1, true), sent[2])
local at = 0
local function Say(text, from) at = at + 1; T.fire("CHAT_MSG_ADDON", "CVRGE", ("1:quest:%d:1:1:%s"):format(at, text), "PARTY", from or "Anna Reed"); T.run(0.1) end
Say("788:7/10;835r:")
local p = J.PartyProgress(788)
assert(#p == 1 and p[1].text == "7/10" and p[1].have[1][1] == 7 and J.PartyProgress(835)[1].ready)
for _, bad in ipairs({ "788:7/0", "x", "0:1/1", "788:1/1;zz", "788:|r", ("788:1/1;"):rep(36), "99999999:1/2" }) do Say(bad) end
Say("788:9/10", "Somebody Else")
assert(J.PartyProgress(788)[1].text == "7/10", "only what makes sense, only from the group")
local before = #T.sent
T.run(20); assert(#T.sent == before, "nothing new, nothing sent")
entries[1].objectives[1].numFulfilled = 4; T.fire("QUEST_LOG_UPDATE"); T.run(10)
assert(#T.sent == before + 1 and T.sent[#T.sent][2]:find("788:4/10", 1, true))

-- Tooltips
On("questTooltips")
local lines
local tt = CreateFrame("GameTooltip", "QuestTip", UIParent)
function tt:AddLine(text) lines[#lines + 1] = text end
function tt:AddDoubleLine(a, b) lines[#lines + 1] = a .. " " .. b end
local function Tip(kind, data) lines = {}; for _, fn in ipairs(posts[kind]) do fn(tt, data) end return table.concat(lines, "\n") end
local boar = "Creature-0-70-1-1-3098-0000"
local text = Tip(2, { guid = boar, lines = { { type = 0, leftText = "Mottled Boar" } } })
assert(text:find("Cutting Teeth", 1, true) and text:find("4/10", 1, true) and text:find("Anna Reed", 1, true) and text:find("7/10", 1, true), text)
text = Tip(2, { guid = boar, lines = { { type = 17, leftText = "Cutting Teeth", id = 788 }, { type = 8, leftText = "- 4/10" }, { type = 18, leftText = "Anna" } } })
assert(text == "", "the game says it already: " .. text)
text = Tip(2, { guid = "Creature-0-70-1-1-3140-0000", lines = {} })
assert(text:find("Offers: Thwarting Kolkar Aggression", 1, true), text)
text = Tip(2, { guid = "Creature-0-70-1-1-3293-0000", lines = {} })
assert(text:find("Takes: Winds in the Desert", 1, true), text)
text = Tip(0, { id = 4862, lines = {} })
assert(text:find("Needed for Sting of the Scorpid", 1, true) and text:find(": 10", 1, true), text)
assert(Tip(0, { id = 1, lines = {} }) == "" and Tip(2, { lines = {} }) == "")

-- Nameplates
local plates = { nameplate1 = CreateFrame("Frame", nil, UIParent), nameplate2 = CreateFrame("Frame", nil, UIParent) }
local guids = { nameplate1 = boar, nameplate2 = "Creature-0-70-1-1-999999-0000" }
UnitGUID = function(u) return guids[u] end
C_NamePlate.GetNamePlateForUnit = function(u) return plates[u] end
C_QuestLog.UnitIsRelatedToActiveQuest = function(u) return u == "nameplate2" end
C_TooltipInfo.GetUnit = function() return { lines = { { type = 17, id = 788, leftText = "x" }, { type = 8, leftText = "Something: 1/6", completed = false } } } end
local plate = On("questNameplates")
local function Mark(u) for _, f in ipairs(T.frames) do if f.count and f.icon and f:GetParent() == plates[u] then return f end end end
assert(Mark("nameplate1"):IsShown() and Mark("nameplate1").count:GetText() == "6", "6 boars to go")
assert(Mark("nameplate2").count:GetText() == "5", "one only the game knows")
entries[1].objectives[1].numFulfilled, entries[1].objectives[1].finished, entries[1].ready = 10, true, true
T.fire("QUEST_LOG_UPDATE"); T.run(2)
assert(not Mark("nameplate1"):IsShown())
T.fire("NAME_PLATE_UNIT_REMOVED", "nameplate2"); assert(not Mark("nameplate2"):IsShown())
T.fire("NAME_PLATE_UNIT_ADDED", "nameplate2"); assert(Mark("nameplate2"):IsShown())
plate:SetOpt("side", "top"); plate:SetOpt("count", false); assert(Mark("nameplate2").count:GetText() == "")
guids.nameplate2 = nil; C_QuestLog.UnitIsRelatedToActiveQuest = function() return false end
plate:SetOpt("size", 20); assert(not Mark("nameplate2"):IsShown())
plate:Set(false)
people = {}; T.fire("GROUP_ROSTER_UPDATE"); assert(#J.PartyProgress(788) == 0)
share:Set(false)
