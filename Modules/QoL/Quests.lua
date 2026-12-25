-- Everyday: quests, NPC windows and quest chat.
--
-- Repeatable item quests belong to the Turn-ins module. Two rules keep us apart:
--   * a quest it lists is never touched here, on any page (TurnIns)
--   * a list is read a frame after it opens, and left alone if Turn-ins picked
--     something from it (its pickedAt)

local _, CF = ...
local Q = CF.QoL
local Plain = CF.Plain

local NPC, PARTY, CHAT = "Talking to NPCs", "With a group", "In chat"

-- Calls a game function that may not exist; nil then, and for hidden values.
local function Ask(t, name, ...)
    local fn = t and t[name]
    if type(fn) ~= "function" then return nil end
    return Plain((fn(...)))
end

local function On(key)
    local f = CF:Feature("qol", key)
    return f and f.active and f or nil
end

-- The key from the "Hold a key" card: true when nothing should be done right now.
local function Paused()
    local f = On("questKey")
    local key = f and f:Opt("key")
    if not key or key == "NONE" then return false end
    return Q.Held(key) == (f:Opt("mode") == "pause")
end

---------------------------------------------------------------------------
-- Whose quest is it
---------------------------------------------------------------------------
local repeatable = {}   -- [questID] = true: an NPC's list marked it repeatable (this session)

local function TurnIns(id, title)
    local t = CF.modules.turnin
    return t and t.Owns and t.Owns(id, title) or false
end

local function IsRepeatable(id)
    return repeatable[id] or Ask(C_QuestLog, "IsRepeatableQuest", id) or false
end

local function Rewards()
    local db = CF.modules.qol.db
    db.questRewards = db.questRewards or {}   -- [questID] = { item = itemID, name, quest = title }
    return db.questRewards
end

-- The quest on the open page: its ID and title, or nil when we can't tell.
local function OpenQuest()
    local id = Ask(_G, "GetQuestID")
    if id and id > 0 then return id, Ask(_G, "GetTitleText") end
end

local function CanAccept(id, title)
    return id and not IsRepeatable(id) and not TurnIns(id, title)
end

-- Repeatable quests only once there's a saved reward to take for them.
local function CanHandIn(id, title)
    if not id or TurnIns(id, title) then return false end
    if not IsRepeatable(id) then return true end
    local f = On("questTurnIn")
    return f and f:Opt("remember") and Rewards()[id] ~= nil or false
end

---------------------------------------------------------------------------
-- The one thing an NPC has to say
---------------------------------------------------------------------------
-- Options that change something you'd want to be asked about, by their icon
-- (interface/gossipframe): set your home, spirit healer, guild charter, unlearn talents.
local ASK_ICONS = { [132052] = true, [132054] = true, [132055] = true, [132059] = true }
local COINS = { "GOLD_AMOUNT", "SILVER_AMOUNT", "COPPER_AMOUNT" }

-- Coin icons, colored warnings, or an amount like "10 Gold".
local function LooksSpecial(text)
    if text:find("|", 1, true) then return true end
    text = text:lower()
    for _, global in ipairs(COINS) do
        local word = strtrim(((_G[global] or ""):lower():gsub("%%d", "")))
        local at = word ~= "" and text:find(word, 1, true)
        if at and text:sub(1, at - 1):find("%d%s*$") then return true end
    end
    return false
end

local picked = {}   -- [option] = when, so two pages that lead to each other don't go round forever

local function PickOnlyOption(f)
    local options = Ask(C_GossipInfo, "GetOptions")
    if not options or #options ~= 1 then return end
    if f:Opt("notInside") and Ask(_G, "IsInInstance") then return end
    if Ask(_G, "UnitIsDeadOrGhost", "player") then return end
    local o = options[1]
    local text = Plain(o.name)
    if type(text) ~= "string" or LooksSpecial(text) then return end
    if o.selectOptionWhenOnlyOption then return end   -- the game picks this one itself
    if (Plain(o.status) or 0) ~= 0 then return end
    if ASK_ICONS[Plain(o.icon) or 0] or ASK_ICONS[Plain(o.overrideIconID) or 0] then return end
    local id = Plain(o.gossipOptionID)
    local key = id or text
    if f.asks[key] or (picked[key] and GetTime() - picked[key] < 5) then return end
    picked[key] = GetTime()
    f.last = key
    if id then C_GossipInfo.SelectOption(id)
    elseif o.orderIndex and C_GossipInfo.SelectOptionByIndex then C_GossipInfo.SelectOptionByIndex(o.orderIndex) end
end

---------------------------------------------------------------------------
-- An NPC's list: a quest to hand in, then a new one, then the only option
---------------------------------------------------------------------------
local function Finished(id, flag)
    return Plain(flag) or Ask(C_QuestLog, "ReadyForTurnIn", id) or false
end

local function PickGossip()
    local active = Ask(C_GossipInfo, "GetActiveQuests") or {}
    local new = Ask(C_GossipInfo, "GetAvailableQuests") or {}
    for _, q in ipairs(new) do
        if Plain(q.questID) and Plain(q.repeatable) then repeatable[q.questID] = true end
    end
    if On("questTurnIn") and On("questTurnIn"):Opt("pick") then
        for _, q in ipairs(active) do
            local id = Plain(q.questID)
            if id and Finished(id, q.isComplete) and CanHandIn(id, Plain(q.title)) then
                return C_GossipInfo.SelectActiveQuest(id)
            end
        end
    end
    local accept = On("questAccept")
    if accept and accept:Opt("pick") then
        for _, q in ipairs(new) do
            local id = Plain(q.questID)
            if id and not Plain(q.isIgnored) and not (accept:Opt("skipGrey") and Plain(q.isTrivial))
                and CanAccept(id, Plain(q.title)) then
                return C_GossipInfo.SelectAvailableQuest(id)
            end
        end
    end
    local only = On("gossipOnly")
    if only and #active == 0 and #new == 0 then PickOnlyOption(only) end
end

-- The plain quest list some NPCs show instead. Its rows go by number.
local function PickGreeting()
    local handIn, accept = On("questTurnIn"), On("questAccept")
    if handIn and handIn:Opt("pick") and GetActiveTitle then
        for i = 1, Ask(_G, "GetNumActiveQuests") or 0 do
            local title, done = GetActiveTitle(i)
            local id = Ask(_G, "GetActiveQuestID", i)
            if id and Finished(id, done) and CanHandIn(id, Plain(title)) then return SelectActiveQuest(i) end
        end
    end
    if accept and accept:Opt("pick") and GetAvailableQuestInfo then
        for i = 1, Ask(_G, "GetNumAvailableQuests") or 0 do
            local trivial, _, again, _, id = GetAvailableQuestInfo(i)
            id = Plain(id)
            if id and Plain(again) then repeatable[id] = true end
            if id and not (accept:Opt("skipGrey") and Plain(trivial))
                and CanAccept(id, Ask(_G, "GetAvailableTitle", i)) then
                return SelectAvailableQuest(i)
            end
        end
    end
end

-- Several features here want the same list: whichever asks, it's read once.
local list = 0
local function Leave() list = list + 1 end
local function OnList(pick)
    list = list + 1
    local mine, opened = list, GetTime()
    C_Timer.After(0, function()
        if mine ~= list or Paused() then return end
        local t = CF.modules.turnin
        if t and t.pickedAt and t.pickedAt >= opened then return end
        CF.Try("quest list", pick)
    end)
end
local function OnGossip() OnList(PickGossip) end
local function OnGreeting() OnList(PickGreeting) end

---------------------------------------------------------------------------
-- Features: NPCs
---------------------------------------------------------------------------
CF:NewFeature("qol", {
    key = "questAccept", label = "Accept quests", page = "quests", group = NPC,
    tip = "Accepts the quest an NPC or a player offers you, and says yes when a party member starts an escort. Repeatable quests, and ones that switch on PvP, are left to you.",
    options = {
        { key = "pick", label = "Pick new quests from the NPC's list", default = true,
          tip = "When an NPC has more to say than one quest, opens the first new one for you." },
        { key = "skipGrey", label = "Leave low-level (grey) quests", default = true },
    },
    events = {
        GOSSIP_SHOW = OnGossip, QUEST_GREETING = OnGreeting, GOSSIP_CLOSED = Leave,
        QUEST_DETAIL = function(f)
            Leave()
            local id, title = OpenQuest()
            if Paused() or not CanAccept(id, title) then return end
            if Ask(_G, "QuestFlagsPVP") then return end
            if Ask(_G, "QuestGetAutoAccept") then
                -- Already in your log: this only closes the page.
                if AcknowledgeAutoAcceptQuest then AcknowledgeAutoAcceptQuest() end
                return
            end
            if f:Opt("skipGrey") and Ask(C_QuestLog, "IsQuestTrivial", id) then return end
            if AcceptQuest then AcceptQuest() end
        end,
        QUEST_ACCEPT_CONFIRM = function()
            if Paused() or not ConfirmAcceptQuest then return end
            ConfirmAcceptQuest()
            Q.HidePopup("QUEST_ACCEPT")
        end,
    },
})

local function ChoiceItem(i)
    local id = Plain((select(6, GetQuestItemInfo("choice", i))))
    if id and id > 0 then return id end
    local link = Ask(_G, "GetQuestItemLink", "choice", i)
    return link and tonumber(link:match("item:(%d+)"))
end

-- Which reward on the open page is the saved one, or nil. Turn-ins asks too.
function Q.SavedReward(id)
    local f = On("questTurnIn")
    local saved = f and f:Opt("remember") and id and Rewards()[id]
    if not saved then return nil end
    for i = 1, Ask(_G, "GetNumQuestChoices") or 0 do
        if ChoiceItem(i) == saved.item then return i end
    end
end

local choosing   -- the reward just asked for: { id, item, name, quest }

CF:NewFeature("qol", {
    key = "questTurnIn", label = "Hand in quests", page = "quests", group = NPC,
    tip = "Hands in finished quests and takes the reward. If there's a choice of rewards, or it costs money, that's left to you. Repeatable item quests are done by the Turn-ins section.",
    options = {
        { key = "pick", label = "Pick finished quests from the NPC's list", default = true },
        { key = "remember", label = "Remember the reward I choose for repeatable quests", default = false,
          tip = "Choose once and the same reward is taken the next time you open that quest. To change it, hold your pause key (for a Turn-ins quest, the Turn-ins key) and choose another, or forget them all below." },
        { label = "Forget saved rewards", kind = "button", width = 160, click = function()
            local n = 0
            for _ in pairs(Rewards()) do n = n + 1 end
            wipe(Rewards())
            Q.Say(n == 0 and "No saved rewards." or n == 1 and "Forgot 1 saved reward." or ("Forgot %d saved rewards."):format(n))
        end },
    },
    events = {
        GOSSIP_SHOW = OnGossip, QUEST_GREETING = OnGreeting, GOSSIP_CLOSED = Leave,
        QUEST_PROGRESS = function()
            Leave()
            local id, title = OpenQuest()
            if Paused() or not CanHandIn(id, title) then return end
            if (Ask(_G, "GetQuestMoneyToGet") or 0) > 0 then return end
            if Ask(_G, "IsQuestCompletable") and CompleteQuest then CompleteQuest() end
        end,
        QUEST_COMPLETE = function()
            Leave()
            local id, title = OpenQuest()
            if Paused() or not CanHandIn(id, title) then return end
            if (Ask(_G, "GetQuestMoneyToGet") or 0) > 0 then return end
            local choices = Ask(_G, "GetNumQuestChoices")
            if not choices or not GetQuestReward then return end
            if choices > 1 then choices = Q.SavedReward(id) end
            if choices then GetQuestReward(choices) end
        end,
        QUEST_TURNED_IN = function(_, id)
            local c = choosing
            choosing = nil
            if not c or c.id ~= Plain(id) then return end
            local saved = Rewards()[c.id]
            if saved and saved.item == c.item then return end
            Rewards()[c.id] = { item = c.item, name = c.name, quest = c.quest }
            Q.Say(("Next time you hand in %s, you'll get %s again."):format(c.quest or "this quest", c.name or "the same reward"))
        end,
    },
    Enable = function(f)
        choosing = nil
        -- The reward button calls this with what you chose.
        f:Hook(nil, "GetQuestReward", function(_, choice)
            choosing = nil
            local id, title = OpenQuest()
            if not (f:Opt("remember") and id and type(choice) == "number" and choice > 0) then return end
            if (Ask(_G, "GetNumQuestChoices") or 0) < 2 then return end
            if not (IsRepeatable(id) or TurnIns(id, title)) then return end
            local item = ChoiceItem(choice)
            if item then
                choosing = { id = id, item = item, name = Plain((GetQuestItemInfo("choice", choice))), quest = title }
            end
        end)
    end,
})

CF:NewFeature("qol", {
    key = "gossipOnly", label = "Skip to the only option", page = "quests", group = NPC,
    tip = "When an NPC has just one thing to say, picks it: straight to the shop, the flight map or the next page. Never when there's a quest on offer, it costs money or shows a warning, or it would set your home or unlearn your talents.",
    options = {
        { key = "notInside", label = "Not in dungeons, raids and battlegrounds", default = true,
          tip = "There, one option can start a boss fight." },
    },
    events = {
        GOSSIP_SHOW = OnGossip, GOSSIP_CLOSED = Leave,
        -- It asks first after all: the question stays up for you, and we leave that option alone from now on.
        GOSSIP_CONFIRM = function(f, id)
            id = Plain(id)
            if id then f.asks[id] = true end
            if f.last and picked[f.last] and GetTime() - picked[f.last] < 5 then f.asks[f.last] = true end
        end,
    },
    Enable = function(f) f.asks = f.asks or {} end,
})

CF:NewFeature("qol", {
    key = "questKey", label = "Hold a key to pause these", page = "quests", group = NPC,
    tip = "One key for the three switches above. Hold it as you talk to an NPC to do everything by hand, or turn that around so they only work while you hold it. The Turn-ins section has its own key.",
    options = {
        { key = "key", label = "Key", kind = "choice", choices = Q.SKIP_KEYS, default = "SHIFT" },
        { key = "mode", label = "Holding it", kind = "choice", default = "pause",
          choices = { { "pause", "Pauses them" }, { "only", "Runs them" } },
          tip = "\"Runs them\" means nothing is done for you unless you hold the key.",
          when = function(f) return f:Opt("key") ~= "NONE" end },
    },
})

---------------------------------------------------------------------------
-- Features: with a group
---------------------------------------------------------------------------
local function InParty()
    if not IsInGroup() or IsInRaid() then return false end
    local _, kind = IsInInstance()
    return kind ~= "pvp" and kind ~= "arena"
end

-- Everyone in the party already has it (as far as the client can say).
local function AllHaveIt(id)
    local n = Ask(_G, "GetNumSubgroupMembers") or 0
    if n == 0 then return false end
    for i = 1, n do
        if not Ask(C_QuestLog, "IsUnitOnQuest", "party" .. i, id) then return false end
    end
    return true
end

local AGAIN = 300        -- seconds before the same quest is shared again
local function Share(id)
    if not InParty() or IsRepeatable(id) or AllHaveIt(id) then return end
    if not (QuestLogPushQuest and Ask(C_QuestLog, "IsPushableQuest", id)) then return end
    local index = Ask(C_QuestLog, "GetLogIndexForQuestID", id)
    if not index then return end
    -- Older clients share whichever quest is selected in the log.
    local before = Ask(C_QuestLog, "GetSelectedQuest")
    if C_QuestLog.SetSelectedQuest then C_QuestLog.SetSelectedQuest(id) end
    QuestLogPushQuest(index)
    if C_QuestLog.SetSelectedQuest and before and before > 0 then C_QuestLog.SetSelectedQuest(before) end
    return true
end

CF:NewFeature("qol", {
    key = "questShare", label = "Share quests I accept", page = "quests", group = PARTY,
    tip = "Offers each quest you accept to your party, if it can be shared and they don't all have it. Not in raids or battlegrounds, and not quests that came from another player.",
    events = {
        QUEST_DETAIL = function(f)
            local id = OpenQuest()
            if id then f.given[id] = Ask(_G, "UnitIsPlayer", "questnpc") or Ask(_G, "UnitIsPlayer", "npc") or nil end
        end,
        QUEST_ACCEPT_CONFIRM = function(f, _, title)
            title = Plain(title)
            if title then f.given[title] = true end   -- an escort: the game asks everyone itself
        end,
        QUEST_ACCEPTED = function(f, a, b)
            local id = Plain(b) or Plain(a)   -- some clients send the log index first
            if not id or not InParty() then return end
            local title = Ask(C_QuestLog, "GetTitleForQuestID", id)
            local given = f.given[id] or (title and f.given[title])
            f.given[id] = nil
            if title then f.given[title] = nil end
            if given or (f.shared[id] and GetTime() - f.shared[id] < AGAIN) then return end
            f.shared[id] = GetTime()
            f.queue[#f.queue + 1] = id
            f:Next(0.5)
        end,
    },
    Enable = function(f) f.given, f.shared, f.queue, f.waiting = {}, {}, {}, nil end,
    -- One at a time, so accepting five quests isn't five popups at once.
    Next = function(f, delay)
        if f.waiting or #f.queue == 0 then return end
        f.waiting = true
        f:After(delay, function()
            f.waiting = nil
            local id = table.remove(f.queue, 1)
            if not Share(id) then f.shared[id] = nil end
            f:Next(2)
        end)
    end,
})

-- The objective in a progress message ("Kobold Vermin slain: 4/10") and whether
-- it's finished, or nil when it isn't about a quest.
local function Objective(kind, msg)
    local name = GetGameMessageInfo and Plain(kind) and Plain((GetGameMessageInfo(kind)))
    if name == "ERR_QUEST_OBJECTIVE_COMPLETE_S" then return msg, true end
    if name and not name:find("^ERR_QUEST_ADD_") then return nil end
    local what, have, need = msg:match("^(.-)%s*(%d+)%s*/%s*(%d+)%s*$")
    if not what or not (name or what:find(":$")) then return nil end
    return what, tonumber(have) >= tonumber(need)
end

local GAP = 2   -- seconds between messages
CF:NewFeature("qol", {
    key = "questProgress", label = "Tell my party my quest progress", page = "quests", group = PARTY,
    tip = "Says your quest progress in party chat, like \"Kobold Vermin slain: 4/10\". When a lot happens at once, only the latest count is said. Never in raids.",
    options = {
        { key = "finished", label = "Only finished objectives", default = true },
    },
    events = {
        UI_INFO_MESSAGE = function(f, kind, msg)
            msg = Plain(msg)
            if type(msg) ~= "string" or not InParty() then return end
            msg = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            if msg:find("|", 1, true) then return end
            local what, done = Objective(kind, msg)
            if not what or (f:Opt("finished") and not done) then return end
            if f.said[what] == msg and GetTime() - f.saidAt[what] < 10 then return end
            if not f.pending[what] then f.order[#f.order + 1] = what end
            f.pending[what] = msg
            f:Flush()
        end,
    },
    Enable = function(f)
        f.pending, f.order, f.said, f.saidAt, f.lastAt, f.waiting = {}, {}, {}, {}, -GAP, nil
    end,
    Flush = function(f)
        if f.waiting or #f.order == 0 then return end
        local wait = f.lastAt + GAP - GetTime()
        if wait > 0 then
            f.waiting = true
            f:After(wait, function() f.waiting = nil; f:Flush() end)
            return
        end
        local what = table.remove(f.order, 1)
        local msg = f.pending[what]
        f.pending[what] = nil
        if InParty() and not Ask(C_ChatInfo, "InChatMessagingLockdown") then
            local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
            local instance = LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
                and not IsInGroup(LE_PARTY_CATEGORY_HOME)
            if send then send(msg, instance and "INSTANCE_CHAT" or "PARTY") end
            f.said[what], f.saidAt[what], f.lastAt = msg, GetTime(), GetTime()
        end
        f:Flush()
    end,
})

---------------------------------------------------------------------------
-- Features: chat
---------------------------------------------------------------------------
local TALK = {
    "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_PARTY",
    "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
    "CHAT_MSG_CHANNEL", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_BN_WHISPER",
    "CHAT_MSG_BN_WHISPER_INFORM",
}

local function Filter(add, events, fn)
    local set = ChatFrameUtil and ChatFrameUtil[add and "AddMessageEventFilter" or "RemoveMessageEventFilter"]
        or (add and ChatFrame_AddMessageEventFilter or not add and ChatFrame_RemoveMessageEventFilter)
    if not set then return end
    for _, ev in ipairs(events) do set(ev, fn) end
end

-- "[12] " goes in front of the link, color code and all, so the link itself is
-- untouched and can still be clicked and posted again.
local function QuestLevels(_, _, msg, ...)
    if CF.IsSecret(msg) or type(msg) ~= "string" or not msg:find("|Hquest:", 1, true) then return false end
    local out, from = {}, 1
    while true do
        local at, stop, id, level = msg:find("|Hquest:(%d+):?(%-?%d*)", from)
        if not at then break end
        local before, color = msg:sub(from, at - 1), ""
        local cut = before:find("|c%x%x%x%x%x%x%x%x$") or before:find("|cn[%w_]+:$")
        if cut then before, color = before:sub(1, cut - 1), before:sub(cut) end
        level = tonumber(level) or Ask(C_QuestLog, "GetQuestDifficultyLevel", tonumber(id)) or 0
        local has = before:find("%[%d+[^%[%]]*%]%s*$") or msg:find("^[^|]*|h%[%[%d+", stop + 1)
        out[#out + 1] = before .. (level > 0 and not has and ("[%d] "):format(level) or "") .. color .. msg:sub(at, stop)
        from = stop + 1
    end
    out[#out + 1] = msg:sub(from)
    local new = table.concat(out)
    if new == msg then return false end
    return false, new, ...
end

CF:NewFeature("qol", {
    key = "questLevels", label = "Quest levels in chat links", page = "quests", group = CHAT,
    tip = "Shows the quest's level in front of quest links people post, like \"[12] [The Defias Brotherhood]\". Only you see it.",
    Enable = function() Filter(true, TALK, QuestLevels) end,
    Disable = function() Filter(false, TALK, QuestLevels) end,
})

-- The zone at the end of a /who line, found with the game's own wording of it.
local whoPatterns
local function WhoZone(msg)
    if not whoPatterns then
        whoPatterns = {}
        for _, name in ipairs({ "WHO_LIST_GUILD_FORMAT", "WHO_LIST_FORMAT" }) do
            local text = _G[name]
            -- Only when the zone comes last, as it does in English.
            if type(text) == "string" and text:find("%%s$") and not text:find("%%%d%$") then
                text = text:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%d", "%%d+"):gsub("%%s", ".-")
                whoPatterns[#whoPatterns + 1] = "^" .. text:sub(1, -3) .. "([^|]+)$"
            end
        end
    end
    for _, p in ipairs(whoPatterns) do
        local zone = msg:match(p)
        if zone then return zone end
    end
end

local function WhoColors(_, _, msg, ...)
    if CF.IsSecret(msg) or type(msg) ~= "string" or not msg:find("|Hplayer:", 1, true) then return false end
    local zone = WhoZone(msg)
    if not zone then return false end
    local here = zone == Ask(_G, "GetRealZoneText") or zone == Ask(_G, "GetZoneText")
    return false, msg:sub(1, #msg - #zone) .. (here and "|cff66dd66" or "|cffffffff") .. zone .. "|r", ...
end

CF:NewFeature("qol", {
    key = "whoZones", label = "Who zones", page = "quests", group = CHAT,
    tip = "Makes the zone stand out when you look someone up (/who, or Shift-click a name in chat): green when they're in the same zone as you, white when they're not. Long results open the game's own Who window instead.",
    Enable = function() Filter(true, { "CHAT_MSG_SYSTEM" }, WhoColors) end,
    Disable = function() Filter(false, { "CHAT_MSG_SYSTEM" }, WhoColors) end,
})
