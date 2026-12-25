-- before: ConvrgeForeverDB = { modules = { qol = true, turnin = true } }
-- Everyday's quest page, on its own and next to the Turn-ins module.
local CF = CF_NS

---------------------------------------------------------------------------
-- A pretend NPC, quest log and chat
---------------------------------------------------------------------------
local did = {}
local function Did() local s = table.concat(did, " "); did = {}; return s end
local function Log(s) did[#did + 1] = s end
local function Want(want, what)
    T.run(0.25)
    local got = Did()
    assert(got == want, ("%s: wanted '%s', got '%s'"):format(what, want, got))
end

local active, new, options = {}, {}, {}
C_GossipInfo = {
    GetActiveQuests = function() return active end,
    GetAvailableQuests = function() return new end,
    GetOptions = function() return options end,
    SelectActiveQuest = function(id) Log("active" .. id) end,
    SelectAvailableQuest = function(id) Log("new" .. id) end,
    SelectOption = function(id) Log("option" .. id) end,
}
-- The old list shows the same quests, by row.
function GetNumActiveQuests() return #active end
function GetNumAvailableQuests() return #new end
function GetActiveTitle(i) return active[i].title, active[i].isComplete end
function GetActiveQuestID(i) return active[i].questID end
function GetAvailableTitle(i) return new[i].title end
function GetAvailableQuestInfo(i) local q = new[i]; return q.isTrivial or false, 0, q.repeatable or false, false, q.questID end
function SelectActiveQuest(i) Log("active" .. active[i].questID) end
function SelectAvailableQuest(i) Log("new" .. new[i].questID) end

local page = {}
function GetQuestID() return page.id end
function GetTitleText() return page.title end
function GetQuestMoneyToGet() return page.cost or 0 end
function IsQuestCompletable() return page.ready ~= false end
function GetNumQuestItems() return 0 end
function GetNumQuestChoices() return page.choices and #page.choices or 0 end
function GetQuestItemInfo(_, i) local id = page.choices[i]; return "Item " .. tostring(id), 1, 1, 1, true, id end
function QuestFlagsPVP() return page.pvp or false end
function AcceptQuest() Log("accept") end
function ConfirmAcceptQuest() Log("confirm") end
function CompleteQuest() Log("complete") end
function GetQuestReward(i) Log("reward" .. i) end
C_QuestLog.IsQuestTrivial = function(id) return id == 77 end
local bags = {}
C_Item.GetItemCount = function(id) return bags[id] or 0 end

local function Open(event, a, n)
    active, new, options = a or {}, n or {}, {}
    T.fire(event)
end
local function Page(event, p) page = p; T.fire(event) end

T.fire("ADDON_LOADED", "ConvrgeForever")
T.fire("PLAYER_LOGIN")
T.run(5)
local function Feature(key) return assert(CF:Feature("qol", key), key) end
local accept, handIn, only, key = Feature("questAccept"), Feature("questTurnIn"), Feature("gossipOnly"), Feature("questKey")
local turnin = CF.modules.turnin
assert(turnin.running and CF.modules.qol.running)

local DONE = { questID = 11, title = "Wolves", isComplete = true }
local OPEN = { questID = 12, title = "Bears", isComplete = false }
local FRESH = { questID = 21, title = "A Letter" }
local GREY = { questID = 77, title = "Old News", isTrivial = true }
local AGAIN = { questID = 31, title = "More Cloth", repeatable = true }

---------------------------------------------------------------------------
-- Off: nothing happens
---------------------------------------------------------------------------
for _, ev in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do Open(ev, { DONE }, { FRESH }) end
Open("GOSSIP_SHOW"); options = { { gossipOptionID = 5, name = "Browse", status = 0 } }
Page("QUEST_DETAIL", { id = 21, title = "A Letter" })
Page("QUEST_COMPLETE", { id = 11, title = "Wolves" })
Want("", "all off")

---------------------------------------------------------------------------
-- Accept and hand in, from both kinds of list
---------------------------------------------------------------------------
accept:Set(true)
for _, ev in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do
    handIn:Set(false)
    Open(ev, { DONE }, { GREY, AGAIN, FRESH }); Want("new21", ev .. ": first new one that isn't grey or repeatable")
    accept:SetOpt("skipGrey", false)
    Open(ev, {}, { GREY, FRESH }); Want("new77", ev .. ": grey ones allowed")
    accept:SetOpt("skipGrey", true)
    handIn:Set(true)
    Open(ev, { OPEN, DONE }, { FRESH }); Want("active11", ev .. ": finished first, once")
    accept:SetOpt("pick", false)
    Open(ev, { OPEN }, { FRESH }); Want("", ev .. ": picking off")
    accept:SetOpt("pick", true)
    Open(ev, { { questID = SECRET, title = SECRET, isComplete = true } }, { { questID = SECRET, title = SECRET } })
    Want("", ev .. ": hidden values")
end
Open("GOSSIP_SHOW", { DONE }); T.fire("GOSSIP_CLOSED"); Want("", "closed again at once")

Page("QUEST_DETAIL", { id = 21, title = "A Letter" }); Want("accept", "detail")
Page("QUEST_DETAIL", { id = 77, title = "Old News" }); Want("", "grey detail")
Page("QUEST_DETAIL", { id = 22, title = "War", pvp = true }); Want("", "PvP quest")
Page("QUEST_DETAIL", { id = 31, title = "More Cloth" }); Want("", "repeatable detail")
Page("QUEST_DETAIL", { id = SECRET, title = SECRET }); Want("", "hidden detail")
T.fire("QUEST_ACCEPT_CONFIRM", "Friend", "Escort"); Want("confirm", "escort")

Page("QUEST_PROGRESS", { id = 11, title = "Wolves" }); Want("complete", "progress")
Page("QUEST_PROGRESS", { id = 11, title = "Wolves", ready = false }); Want("", "not ready")
Page("QUEST_PROGRESS", { id = 11, title = "Wolves", cost = 100 }); Want("", "progress costs money")
Page("QUEST_COMPLETE", { id = 11, title = "Wolves" }); Want("reward0", "no reward to choose")
Page("QUEST_COMPLETE", { id = 11, title = "Wolves", choices = { 100 } }); Want("reward1", "one reward")
Page("QUEST_COMPLETE", { id = 11, title = "Wolves", choices = { 100, 101 } }); Want("", "a choice is yours")
Page("QUEST_COMPLETE", { id = 11, title = "Wolves", cost = 100 }); Want("", "costs money")
Page("QUEST_COMPLETE", { id = SECRET, title = "Wolves" }); Want("", "hidden quest")

---------------------------------------------------------------------------
-- The key
---------------------------------------------------------------------------
T.shift = true
Open("GOSSIP_SHOW", { DONE }); Want("active11", "no key while its switch is off")
key:Set(true)
Open("GOSSIP_SHOW", { DONE }, { FRESH }); Want("", "held: paused")
Page("QUEST_DETAIL", { id = 21, title = "A Letter" }); Want("", "held: paused")
Page("QUEST_PROGRESS", { id = 11, title = "Wolves" }); Want("", "held: paused")
Page("QUEST_COMPLETE", { id = 11, title = "Wolves" }); Want("", "held: paused")
T.fire("QUEST_ACCEPT_CONFIRM"); Want("", "held: paused")
key:SetOpt("mode", "only")
Open("GOSSIP_SHOW", { DONE }); Want("active11", "only while held")
T.shift = false
Open("GOSSIP_SHOW", { DONE }); Want("", "only while held, let go")
key:SetOpt("key", "NONE")
Open("GOSSIP_SHOW", { DONE }); Want("active11", "no key")
key:SetOpt("key", "CTRL"); key:SetOpt("mode", "pause"); T.ctrl = true
Open("QUEST_GREETING", { DONE }); Want("", "another key")
T.ctrl = false

---------------------------------------------------------------------------
-- Next to Turn-ins
---------------------------------------------------------------------------
local STONE = { questID = 5402, title = "Minion's Scourgestones", isComplete = true, repeatable = true }
local PARTS = { questID = 9125, title = "Crypt Fiend Parts", isComplete = true, repeatable = true }   -- starts off
assert(turnin.Owns(5402) and turnin.Owns(nil, "Crypt Fiend Parts") and not turnin.Owns(11, "Wolves"))
for _, ev in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do
    bags[12840] = 20
    Open(ev, { DONE, STONE }, { FRESH }); Want("active5402", ev .. ": Turn-ins first, and only it")
    Open(ev, { DONE }, { STONE, FRESH }); Want("new5402", ev .. ": Turn-ins first from the new ones")
    bags[12840] = 0
    Open(ev, { STONE, DONE }, { FRESH }); Want("active11", ev .. ": ours when Turn-ins has nothing")
    bags[22525] = 30
    Open(ev, { PARTS }, { PARTS, FRESH }); Want("new21", ev .. ": a switched-off turn-in is left alone")
    T.shift, bags[12840] = true, 20
    Open(ev, { STONE }, { STONE }); Want("", ev .. ": nor when Turn-ins is told to skip")
    T.shift, bags[12840] = false, 0
end
Page("QUEST_PROGRESS", { id = 5402, title = "Minion's Scourgestones" }); Want("complete", "one Complete, not two")
Page("QUEST_COMPLETE", { id = 5402, title = "Minion's Scourgestones" }); Want("reward0", "one reward, not two")
Page("QUEST_PROGRESS", { id = 9125, title = "Crypt Fiend Parts" }); Want("", "switched-off turn-in: progress")
Page("QUEST_COMPLETE", { id = 9125, title = "Crypt Fiend Parts" }); Want("", "switched-off turn-in: reward")
Page("QUEST_DETAIL", { id = 5402, title = "Minion's Scourgestones" }); Want("", "turn-ins aren't accepted by us")

---------------------------------------------------------------------------
-- Remembered rewards
---------------------------------------------------------------------------
local CLOTH = { id = 31, title = "More Cloth", choices = { 100, 101, 102 } }
local function Saved(id) return (CF.modules.qol.db.questRewards or {})[id] end
local function HandInByHand(p, choice)
    page = p; GetQuestReward(choice); T.fire("QUEST_TURNED_IN", p.id); Did()
end
HandInByHand(CLOTH, 2)
assert(not next(CF.modules.qol.db.questRewards or {}), "nothing is remembered until asked")
handIn:SetOpt("remember", true)
HandInByHand({ id = 11, title = "Wolves", choices = { 100, 101 } }, 2)
assert(not Saved(11), "only repeatable quests")
Page("QUEST_COMPLETE", CLOTH); Want("", "nothing saved yet")
page = CLOTH; GetQuestReward(2); Did()
assert(not Saved(31), "saved once it's really handed in")
T.fire("QUEST_TURNED_IN", 31)
assert(Saved(31).item == 101)
Page("QUEST_PROGRESS", CLOTH); Want("complete", "a saved reward: complete it")
Page("QUEST_COMPLETE", { id = 31, title = "More Cloth", choices = { 101, 100 } }); Want("reward1", "by item, not by place")
Page("QUEST_COMPLETE", { id = 31, title = "More Cloth", choices = { 100, 102 } }); Want("", "it's not on offer")
handIn:SetOpt("remember", false)
Page("QUEST_COMPLETE", CLOTH); Want("", "remembering off")
handIn:SetOpt("remember", true)
-- A Turn-ins quest with a choice: Turn-ins takes the remembered one, once.
local STONES = { id = 5402, title = "Minion's Scourgestones", choices = { 200, 201 } }
Page("QUEST_COMPLETE", STONES); Want("", "Turn-ins leaves an unknown choice")
HandInByHand(STONES, 2)
Page("QUEST_COMPLETE", STONES); Want("reward2", "Turn-ins takes the remembered one")
for _, o in ipairs(handIn.options) do if o.kind == "button" then o.click(handIn) end end
assert(not next(CF.modules.qol.db.questRewards) and T.printed[#T.printed]:find("Forgot 2"))
Page("QUEST_COMPLETE", STONES); Want("", "forgotten")
handIn:Set(false)
HandInByHand(CLOTH, 1)
assert(not Saved(31), "nothing is learned while off")

---------------------------------------------------------------------------
-- The only option
---------------------------------------------------------------------------
only:Set(true)
GOLD_AMOUNT = "%d Gold"
local n = 100
local function Say(o, more)
    n = n + 1
    o.gossipOptionID, o.name, o.status = o.gossipOptionID or n, o.name or "Browse", o.status or 0
    active, new, options = {}, {}, { o, more }
    T.fire("GOSSIP_SHOW")
    return "option" .. o.gossipOptionID
end
Want(Say({}), "only option")
Say({ gossipOptionID = 101 }); Want("", "not round and round")
T.run(6); Did()
Want(Say({ gossipOptionID = 101 }), "again later")
Say({}, { name = "Other" }); Want("", "two options")
Say({ status = 1 }); Want("", "can't be picked")
Say({ icon = 132052 }); Want("", "innkeeper")
Want(Say({ icon = 132057 }), "flight master")
Say({ name = "I'll pay you 10 gold." }); Want("", "money")
Want(Say({ name = "Tell me about the Golden Pearl." }), "just a word")
Say({ name = "|cffff0000Are you sure?|r" }); Want("", "warning")
Say({ name = SECRET }); Want("", "hidden text")
Say({ selectOptionWhenOnlyOption = true }); Want("", "the game does it")
local id = tonumber((Say({ gossipOptionID = 50 })):match("%d+")); Want("option50", "one that asks")
T.fire("GOSSIP_CONFIRM", id, "Sure?", 0)
T.run(6); Did()
Say({ gossipOptionID = 50 }); Want("", "it asked last time")
Say({}); new = { GREY }; Want("", "a quest is on offer")
local inside = IsInInstance
IsInInstance = function() return true, "raid" end
Say({}); Want("", "in a raid")
only:SetOpt("notInside", false)
Want(Say({}), "in a raid, allowed")
IsInInstance = inside
T.ctrl = true; Say({}); Want("", "key held"); T.ctrl = false
only:Set(false)
Say({}); Want("", "switched off")
-- Off between the list opening and the next frame.
handIn:Set(true)
Open("GOSSIP_SHOW", { DONE }); handIn:Set(false); accept:Set(false); Want("", "switched off in between")

---------------------------------------------------------------------------
-- Sharing
---------------------------------------------------------------------------
local group, raid, zone, members = false, false, "none", {}
function IsInGroup(kind) return group and kind ~= 2 end
function IsInRaid() return raid end
function IsInInstance() return zone ~= "none", zone end
function GetNumSubgroupMembers() return 2 end
local selected, fromPlayer = 5, false
C_QuestLog.IsPushableQuest = function(q) return q ~= 41 end
C_QuestLog.GetLogIndexForQuestID = function(q) return q + 1000 end
C_QuestLog.GetSelectedQuest = function() return selected end
C_QuestLog.SetSelectedQuest = function(q) selected = q end
C_QuestLog.IsUnitOnQuest = function(u, q) return members[u] == q end
C_QuestLog.GetTitleForQuestID = function(q) return "Quest " .. q end
function QuestLogPushQuest(i) assert(selected == i - 1000); Log("share" .. selected) end
UnitIsPlayer = function(u) return fromPlayer and u == "questnpc" end
local share = Feature("questShare")
local function Take(q) T.fire("QUEST_ACCEPTED", q); T.run(5) end
group = true
Take(40); Want("", "sharing off")
share:Set(true)
Take(40); assert(selected == 5, "the log's selection is put back"); Want("share40", "shared")
Take(40); Want("", "once")
T.fire("QUEST_ACCEPTED", 3, 42); T.run(1); Want("share42", "log index first")
Take(41); Want("", "can't be shared")
group = false; Take(43); Want("", "alone")
group, raid = true, true; Take(44); Want("", "raid")
raid, zone = false, "pvp"; Take(45); Want("", "battleground")
zone = "none"
members = { party1 = 46, party2 = 46 }; Take(46); Want("", "they all have it")
members = { party1 = 47 }; Take(47); Want("share47", "one still needs it")
fromPlayer = true; Page("QUEST_DETAIL", { id = 48, title = "Quest 48" }); Take(48); Want("", "it came from a player")
fromPlayer = false
T.fire("QUEST_ACCEPT_CONFIRM", "Friend", "Quest 49"); Take(49); Want("", "escort")
Take(31); Want("", "repeatable")
T.fire("QUEST_ACCEPTED", 60); T.fire("QUEST_ACCEPTED", 61)
T.run(1); assert(Did() == "share60", "spread out"); T.run(3); assert(Did() == "share61")
T.fire("QUEST_ACCEPTED", 62); share:Set(false); T.run(3); Want("", "switched off while waiting")

---------------------------------------------------------------------------
-- Progress
---------------------------------------------------------------------------
function SendChatMessage(msg, where) Log(where .. "<" .. msg .. ">") end
local KINDS = { "ERR_QUEST_ADD_KILL_SII", "ERR_QUEST_OBJECTIVE_COMPLETE_S", "ERR_SKILL_UP_SI" }
function GetGameMessageInfo(k) return KINDS[k] end
local progress = Feature("questProgress")
local function Msg(kind, text) T.fire("UI_INFO_MESSAGE", kind, text) end
Msg(1, "Rat slain: 5/5"); Want("", "progress off")
progress:Set(true)
Msg(1, "Rat slain: 4/5"); Want("", "unfinished")
Msg(1, "Rat slain: 5/5"); Want("PARTY<Rat slain: 5/5>", "finished")
Msg(1, "Rat slain: 5/5"); T.run(3); Want("", "said already")
Msg(2, "Camp explored (Complete)"); Want("PARTY<Camp explored (Complete)>", "explored")
progress:SetOpt("finished", false)
T.run(3)
for i = 1, 6 do Msg(1, ("Wolf slain: %d/9"):format(i)) end
T.run(5)
Want("PARTY<Wolf slain: 1/9> PARTY<Wolf slain: 6/9>", "only the latest of many")
Msg(3, "Fishing: 3/5"); Msg(1, SECRET); Msg(SECRET, "4/5"); T.run(3); Want("", "not quest progress")
raid = true; Msg(1, "Bat slain: 1/5"); T.run(3); Want("", "raid"); raid = false
T.locked = true; Msg(1, "Bat slain: 2/5"); T.run(3); Want("", "chat is locked"); T.locked = false
Msg(1, "Bat slain: 3/5"); Msg(1, "Bat slain: 4/5"); progress:Set(false); T.run(5)
Want("PARTY<Bat slain: 3/5>", "switched off while waiting")

---------------------------------------------------------------------------
-- Chat
---------------------------------------------------------------------------
local filters = {}
function ChatFrame_AddMessageEventFilter(ev, fn) assert(not filters[ev]); filters[ev] = fn end
function ChatFrame_RemoveMessageEventFilter(ev, fn) assert(filters[ev] == fn); filters[ev] = nil end
local function See(ev, msg)
    local fn = filters[ev]
    if not fn then return msg end
    local hide, new, sender = fn(nil, ev, msg, "Someone")
    assert(not hide)
    if new == nil then return msg end
    assert(sender == "Someone")
    return new
end
local LINK = "|cffffff00|Hquest:155:18|h[The Defias Brotherhood]|h|r"
local levels, who = Feature("questLevels"), Feature("whoZones")
levels:Set(true)
assert(See("CHAT_MSG_PARTY", "need " .. LINK .. " and " .. LINK) == "need [18] " .. LINK .. " and [18] " .. LINK)
assert(See("CHAT_MSG_PARTY", "[18] " .. LINK) == "[18] " .. LINK, "no level twice")
assert(See("CHAT_MSG_PARTY", "|Hquest:1:-1|h[Any]|h") == "|Hquest:1:-1|h[Any]|h", "no level to show")
assert(See("CHAT_MSG_PARTY", "|cnIQ1:|Hquest:1:7|h[Any]|h|r") == "[7] |cnIQ1:|Hquest:1:7|h[Any]|h|r")
assert(See("CHAT_MSG_PARTY", "hello") == "hello" and See("CHAT_MSG_PARTY", SECRET) == SECRET)
levels:Set(false)
assert(not next(filters))

WHO_LIST_FORMAT = "|Hplayer:%s|h[%s]|h: Level %d %s %s - %s"
WHO_LIST_GUILD_FORMAT = "|Hplayer:%s|h[%s]|h: Level %d %s %s <%s> - %s"
who:Set(true)
local LINE = "|Hplayer:Ann|h[Ann]|h: Level 20 Night Elf Druid"
assert(See("CHAT_MSG_SYSTEM", LINE .. " - Durotar") == LINE .. " - |cff66dd66Durotar|r")
assert(See("CHAT_MSG_SYSTEM", LINE .. " <A - B> - Ashenvale") == LINE .. " <A - B> - |cffffffffAshenvale|r")
assert(See("CHAT_MSG_SYSTEM", "|Hplayer:Ann|h[Ann]|h has come online.") == "|Hplayer:Ann|h[Ann]|h has come online.")
assert(See("CHAT_MSG_SYSTEM", SECRET) == SECRET)
who:Set(false)
assert(not next(filters))
