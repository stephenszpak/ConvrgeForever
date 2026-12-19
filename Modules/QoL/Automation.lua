-- Quality of Life: the things done for you at vendors, NPCs, in groups and
-- when looting. Each is a Q.Add feature (see QoL.lua); `naowh` names
-- NaowhForever's switch for the same job, and ours waits while that one is on.

local _, CF = ...
local Q = CF.QoL
local Plain = Q.Plain

local function Money(c)
    return GetCoinTextureString and GetCoinTextureString(c) or (math.floor(c / 10000) .. "g")
end

local function SellPrice(item)
    if not item then return nil end
    local price = select(11, C_Item.GetItemInfo(item))
    return price
end

---------------------------------------------------------------------------
-- Vendors
---------------------------------------------------------------------------
local function RepairCost()
    if not (CanMerchantRepair and CanMerchantRepair()) then return 0 end
    local cost, can = GetRepairAllCost()
    return (can and cost) or 0
end

Q.Add("loot", {
    key = "autoRepair", label = "Repair at vendors", default = true, naowh = "autoRepair",
    tip = "Repairs all your gear when you open a vendor who can repair.",
    options = {
        { key = "repairGuild", label = "Use guild bank money first", default = true,
          tip = "When your guild lets you, the guild bank pays; anything left you pay yourself." },
    },
    events = {
        MERCHANT_SHOW = function(f)
            local cost = RepairCost()
            if cost <= 0 then return end
            local guild = f.db.repairGuild and IsInGuild() and CanGuildBankRepair and CanGuildBankRepair()
            if guild then
                RepairAllItems(true)
                C_Timer.After(0.4, function()
                    local left = RepairCost()
                    if left <= 0 then
                        Q.Say("Repaired for " .. Money(cost) .. " from the guild bank.")
                    elseif GetMoney() >= left then
                        RepairAllItems()
                        Q.Say("Repaired for " .. Money(left) .. ".")
                    end
                end)
            elseif GetMoney() >= cost then
                RepairAllItems()
                Q.Say("Repaired for " .. Money(cost) .. ".")
            else
                Q.Say("Not enough money to repair (" .. Money(cost) .. ").")
            end
        end,
    },
})

-- Sells grey items a few at a time, so the vendor keeps up.
local selling
local function SellJunk(f)
    if selling then return end
    local list, total = {}, 0
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.quality == 0 and not info.hasNoValue and not info.isLocked and info.itemID then
                local price = SellPrice(info.itemID) or 0
                if price > 0 then
                    list[#list + 1] = { bag, slot }
                    total = total + price * (info.stackCount or 1)
                end
            end
        end
    end
    if #list == 0 then return end
    selling = true
    local i = 0
    local function Step()
        if not (MerchantFrame and MerchantFrame:IsShown()) then selling = nil; return end
        for _ = 1, 10 do
            i = i + 1
            local s = list[i]
            if not s then
                selling = nil
                if f.db.junkChat then Q.Say("Sold " .. #list .. " junk for " .. Money(total) .. ".") end
                return
            end
            C_Container.UseContainerItem(s[1], s[2])
        end
        C_Timer.After(0.25, Step)
    end
    Step()
end

Q.Add("loot", {
    key = "sellJunk", label = "Sell junk at vendors", default = true, naowh = "sellJunk",
    tip = "Sells your grey items when you open a vendor.",
    options = {
        { key = "junkChat", label = "Say what it came to in chat", default = true },
    },
    events = {
        MERCHANT_SHOW = function(f) C_Timer.After(0.2, function() SellJunk(f) end) end,
        MERCHANT_CLOSED = function() selling = nil end,
    },
})

-- Which quest reward sells for the most, for when none of them is for you.
local function BestReward(tries)
    local n = GetNumQuestChoices() or 0
    if n < 2 then return end
    local best, bestValue, missing = nil, 0, false
    for i = 1, n do
        local link = GetQuestItemLink("choice", i)
        local _, _, count = GetQuestItemInfo("choice", i)
        local price = SellPrice(link)
        if not price then missing = true
        elseif price * (count or 1) > bestValue then
            best, bestValue = link, price * (count or 1)
        end
    end
    if missing and tries < 3 then
        C_Timer.After(0.5, function() BestReward(tries + 1) end)
        return
    end
    if best then Q.Say("Reward that sells for the most: " .. best .. " (" .. Money(bestValue) .. ").") end
end

Q.Add("loot", {
    key = "rewardValue", label = "Name the reward that sells for the most", default = false, naowh = "questSellPrice",
    tip = "When a quest offers a choice of rewards, says in chat which one a vendor pays the most for.",
    events = { QUEST_COMPLETE = function() BestReward(0) end },
})

---------------------------------------------------------------------------
-- Loot
---------------------------------------------------------------------------
local lootAt = 0
Q.Add("loot", {
    key = "fastLoot", label = "Faster auto loot", default = true, naowh = "fastLoot", col = 2,
    tip = "With auto loot, takes everything the moment the loot window opens, instead of one item a frame.",
    events = {
        LOOT_READY = function(_, autoLoot)
            local now = GetTime()
            if now - lootAt < 0.3 then return end
            local auto = autoLoot
            if auto == nil then
                auto = GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE")
            end
            if not auto then return end
            lootAt = now
            for i = GetNumLootItems(), 1, -1 do LootSlot(i) end
        end,
    },
})

Q.Add("loot", {
    key = "bopConfirm", label = "Skip the bind on pickup question", default = false, naowh = "lootBindConfirm", col = 2,
    tip = "Loots bind on pickup items without asking, when you're not in a group (in a group the loot roll asks).",
    events = {
        LOOT_BIND_CONFIRM = function(_, slot)
            if IsInGroup() or not slot then return end
            ConfirmLootSlot(slot)
            Q.HidePopup("LOOT_BIND")
        end,
    },
})

local DELETE_POPUPS = { DELETE_GOOD_ITEM = true, DELETE_GOOD_QUEST_ITEM = true }
local deleteHooked
Q.Add("loot", {
    key = "typeDelete", label = "Type DELETE for me", default = false, naowh = "deleteConfirm", col = 2,
    tip = "Fills in the word when you destroy a good item. You still press the button.",
    Enable = function()
        if deleteHooked or not StaticPopup_Show then return end
        deleteHooked = true
        hooksecurefunc("StaticPopup_Show", function(which)
            if not (DELETE_POPUPS[which] and Q.Active("typeDelete")) then return end
            local d = Q.FindPopup(which)
            local box = d and (d.editBox or d.EditBox or (d.GetName and d:GetName() and _G[d:GetName() .. "EditBox"]))
            if box and box.SetText then box:SetText(DELETE_ITEM_CONFIRM_STRING or "DELETE") end
        end)
    end,
})

---------------------------------------------------------------------------
-- Quests
---------------------------------------------------------------------------
local QUEST_SKIP = {
    { key = "questSkipKey", label = "Hold to skip", kind = "choice", values = Q.SKIP_KEYS, default = "SHIFT",
      tip = "Hold this key as you talk to an NPC to do everything by hand." },
}

local repeatable = {}   -- [questID] = true: an NPC's list marked it repeatable (this session)

local function Skipped() return Q.Held(Q.Opt("questSkipKey")) end

-- Repeatable item turn-ins belong to the Turn-ins module.
local function TurnIns(questID, title)
    local t = CF.modules.turnin
    return t and t.Owns and t.Owns(questID, title) or false
end

local function Ours(questID, title)
    if questID and repeatable[questID] then return false end
    return not TurnIns(questID, title)
end

-- Picks from the NPC's list: a finished quest to hand in first, then a new one.
-- True just after the Turn-ins module picked from this NPC's list.
local function TurnInPicked()
    local t = CF.modules.turnin
    return t and t.pickedAt and GetTime() - t.pickedAt < 2 or false
end

local function PickGossip()
    if Skipped() or TurnInPicked() or (QuestFrame and QuestFrame:IsShown()) then return end
    local act = C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests() or {}
    local avail = C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests() or {}
    for _, q in ipairs(avail) do if q.questID and q.repeatable then repeatable[q.questID] = true end end
    if Q.Active("questTurnIn") then
        for _, q in ipairs(act) do
            if q.isComplete and q.questID and Ours(q.questID, q.title) then
                return C_GossipInfo.SelectActiveQuest(q.questID)
            end
        end
    end
    if Q.Active("questAccept") and Q.Opt("questPick") then
        for _, q in ipairs(avail) do
            if q.questID and not q.repeatable and not (q.isTrivial and Q.Opt("questSkipGrey"))
                and Ours(q.questID, q.title) then
                return C_GossipInfo.SelectAvailableQuest(q.questID)
            end
        end
    end
end

local function PickGreeting()
    if Skipped() or TurnInPicked() then return end
    if Q.Active("questTurnIn") then
        for i = 1, (GetNumActiveQuests and GetNumActiveQuests() or 0) do
            local title, done = GetActiveTitle(i)
            local id = GetActiveQuestID and GetActiveQuestID(i) or nil
            if done and Ours(id, title) then return SelectActiveQuest(i) end
        end
    end
    if Q.Active("questAccept") and Q.Opt("questPick") then
        for i = 1, (GetNumAvailableQuests and GetNumAvailableQuests() or 0) do
            local trivial, _, isRepeatable, _, id = GetAvailableQuestInfo(i)
            if id and isRepeatable then repeatable[id] = true end
            if not isRepeatable and not (trivial and Q.Opt("questSkipGrey")) and Ours(id, GetAvailableTitle(i)) then
                return SelectAvailableQuest(i)
            end
        end
    end
end

-- Both quest features read the NPC's list; the Turn-ins module may pick first,
-- so wait a frame and only go on while the list is still up.
local listToken = 0
local function OnList(fn)
    listToken = listToken + 1
    local token = listToken
    C_Timer.After(0, function() if token == listToken then fn() end end)
end

Q.Add("quests", {
    key = "questAccept", label = "Accept quests", default = true, naowh = "questAccept",
    tip = "Accepts the quest an NPC offers you, and an escort or shared quest that asks.",
    options = {
        { key = "questPick", label = "Pick new quests from the NPC's list", default = true,
          tip = "When an NPC has several quests, opens the first new one." },
        { key = "questSkipGrey", label = "Leave grey (low level) quests", default = true },
    },
    events = {
        GOSSIP_SHOW = function() if not Q.Active("questTurnIn") then OnList(PickGossip) end end,
        QUEST_GREETING = function() if not Q.Active("questTurnIn") then OnList(PickGreeting) end end,
        QUEST_DETAIL = function()
            if Skipped() then return end
            if QuestGetAutoAccept and QuestGetAutoAccept() then
                if AcknowledgeAutoAcceptQuest then AcknowledgeAutoAcceptQuest() end
                return
            end
            local id = GetQuestID()
            if not Ours(id, GetTitleText()) then return end
            AcceptQuest()
        end,
        QUEST_ACCEPT_CONFIRM = function()
            if Skipped() then return end
            ConfirmAcceptQuest()
            Q.HidePopup("QUEST_ACCEPT")
        end,
    },
})

Q.Add("quests", {
    key = "questTurnIn", label = "Hand in quests", default = true, naowh = "questTurnIn",
    tip = "Picks a finished quest from the NPC's list, completes it and takes the reward. A choice of rewards or a gold cost is left to you.",
    options = QUEST_SKIP,
    events = {
        GOSSIP_SHOW = function() OnList(PickGossip) end,
        QUEST_GREETING = function() OnList(PickGreeting) end,
        QUEST_PROGRESS = function()
            if Skipped() or not Ours(GetQuestID(), GetTitleText()) then return end
            if IsQuestCompletable() then CompleteQuest() end
        end,
        QUEST_COMPLETE = function()
            if Skipped() or not Ours(GetQuestID(), GetTitleText()) then return end
            if (GetQuestMoneyToGet() or 0) > 0 then return end
            local choices = GetNumQuestChoices() or 0
            if choices > 1 then return end
            GetQuestReward(choices)
        end,
    },
})

local lastAnnounce, lastAnnounceAt = nil, 0
Q.Add("quests", {
    key = "questProgress", label = "Tell my party my quest progress", default = false, naowh = "questProgress", col = 2,
    tip = "Says each quest objective update (\"Kobold Vermin slain: 4/10\") in party chat. Not in raids.",
    options = {
        { key = "questProgressDone", label = "Only finished objectives", default = false },
    },
    events = {
        UI_INFO_MESSAGE = function(f, _, msg)
            msg = Plain(msg)
            if type(msg) ~= "string" or not IsInGroup() or IsInRaid() then return end
            local have, need = msg:match(":%s*(%d+)%s*/%s*(%d+)%s*$")
            if not have then return end
            if f.db.questProgressDone and tonumber(have) < tonumber(need) then return end
            local now = GetTime()
            if msg == lastAnnounce and now - lastAnnounceAt < 2 then return end
            lastAnnounce, lastAnnounceAt = msg, now
            local channel = (IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not IsInGroup(LE_PARTY_CATEGORY_HOME))
                and "INSTANCE_CHAT" or "PARTY"
            SendChatMessage(msg, channel)
        end,
    },
})

-- Puts the quest's level in quest links people post: [12] The Defias Brotherhood.
local CHAT_EVENTS = {
    "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_PARTY",
    "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
    "CHAT_MSG_CHANNEL", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_BN_WHISPER",
    "CHAT_MSG_BN_WHISPER_INFORM",
}
local function AddFilter(ev, fn)
    if ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter then return ChatFrameUtil.AddMessageEventFilter(ev, fn) end
    if ChatFrame_AddMessageEventFilter then return ChatFrame_AddMessageEventFilter(ev, fn) end
end
local function RemoveFilter(ev, fn)
    if ChatFrameUtil and ChatFrameUtil.RemoveMessageEventFilter then return ChatFrameUtil.RemoveMessageEventFilter(ev, fn) end
    if ChatFrame_RemoveMessageEventFilter then return ChatFrame_RemoveMessageEventFilter(ev, fn) end
end

local function QuestLevels(_, _, msg, ...)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) or not msg:find("|Hquest:", 1, true) then
        return false
    end
    local new = msg:gsub("(|Hquest:%d+:(%-?%d+)[^|]*|h)%[([^%]]*)%]", function(link, level, title)
        if tonumber(level) and tonumber(level) > 0 and not title:match("^%[%d+%]") then
            return link .. "[[" .. level .. "] " .. title .. "]"
        end
    end)
    if new ~= msg then return false, new, ... end
    return false
end

Q.Add("quests", {
    key = "questLevels", label = "Quest levels in chat links", default = false, naowh = "questLinkLevels", col = 2,
    tip = "Shows each quest's level in the quest links people post in chat.",
    Enable = function() for _, ev in ipairs(CHAT_EVENTS) do AddFilter(ev, QuestLevels) end end,
    Disable = function() for _, ev in ipairs(CHAT_EVENTS) do RemoveFilter(ev, QuestLevels) end end,
})

---------------------------------------------------------------------------
-- Group
---------------------------------------------------------------------------
Q.Add("group", {
    key = "acceptSummons", label = "Accept summons", default = false, naowh = "acceptSummons",
    tip = "Takes a warlock's or meeting stone summons a moment after it arrives, out of combat.",
    events = {
        CONFIRM_SUMMON = function()
            C_Timer.After(1, function()
                if not Q.Active("acceptSummons") or UnitAffectingCombat("player") then return end
                local left = C_SummonInfo and C_SummonInfo.GetSummonConfirmTimeLeft and C_SummonInfo.GetSummonConfirmTimeLeft()
                if left and left <= 0 then return end
                if C_SummonInfo and C_SummonInfo.ConfirmSummon then C_SummonInfo.ConfirmSummon()
                elseif ConfirmSummon then ConfirmSummon() end
                Q.HidePopup("CONFIRM_SUMMON")
            end)
        end,
    },
})

Q.Add("group", {
    key = "acceptRes", label = "Accept resurrections", default = false, naowh = "acceptResurrects",
    tip = "Takes a resurrection from someone you know.",
    options = {
        { key = "acceptResAnyone", label = "From anyone", default = false },
    },
    events = {
        RESURRECT_REQUEST = function(f, name)
            if not f.db.acceptResAnyone and not Q.Known(name) then return end
            AcceptResurrect()
            Q.HidePopup("RESURRECT")
            Q.HidePopup("RESURRECT_NO_SICKNESS")
            Q.HidePopup("RESURRECT_NO_TIMER")
        end,
    },
})

Q.Add("group", {
    key = "bgRelease", label = "Release in battlegrounds", default = false, naowh = "battlegroundRelease",
    tip = "Releases your spirit as soon as you die in a battleground, unless you have a soulstone.",
    events = {
        PLAYER_DEAD = function()
            local _, kind = IsInInstance()
            if kind ~= "pvp" then return end
            if HasSoulstone and HasSoulstone() then return end
            C_Timer.After(0.5, function() if UnitIsDead("player") and not UnitIsGhost("player") then RepopMe() end end)
        end,
    },
})

Q.Add("group", {
    key = "freeForAll", label = "Free for all loot when I lead", default = false, naowh = "freeForAll",
    tip = "Sets your party's loot to Free for All once, when you form a party or become its leader. Change it back and it stays.",
    events = {
        GROUP_ROSTER_UPDATE = function(f) f:Check() end,
        PARTY_LEADER_CHANGED = function(f) f:Check() end,
    },
    Check = function(f)
        if not IsInGroup() or IsInRaid() or not UnitIsGroupLeader("player") then f.done = nil; return end
        if f.done then return end
        f.done = true
        local method = GetLootMethod and GetLootMethod()
            or (C_PartyInfo and C_PartyInfo.GetLootMethod and C_PartyInfo.GetLootMethod())
        if method == "freeforall" or (Enum.LootMethod and method == Enum.LootMethod.Freeforall) then return end
        if SetLootMethod then SetLootMethod("freeforall")
        elseif C_PartyInfo and C_PartyInfo.SetLootMethod and Enum.LootMethod then
            C_PartyInfo.SetLootMethod(Enum.LootMethod.Freeforall)
        end
    end,
})

Q.Add("group", {
    key = "declineDuels", label = "Decline duels", default = false, naowh = "declineRequests", col = 2,
    tip = "Turns down duel requests before the popup asks.",
    options = {
        { key = "declineAllowKnown", label = "Let friends and guild through", default = true,
          tip = "Duels and party invites from friends and guild members still ask." },
    },
    events = {
        DUEL_REQUESTED = function(f, name)
            if f.db.declineAllowKnown and Q.Known(name) then return end
            CancelDuel()
            Q.HidePopup("DUEL_REQUESTED")
        end,
    },
})

Q.Add("group", {
    key = "declineInvites", label = "Decline party invites", default = false, naowh = "declineRequests", col = 2,
    tip = "Turns down party invites before the popup asks (friends and guild get through with the option above).",
    events = {
        PARTY_INVITE_REQUEST = function(f, name, _, _, _, _, _, guid)
            if f.db.declineAllowKnown and Q.Known(name, guid) then return end
            DeclineGroup()
            Q.HidePopup("PARTY_INVITE")
        end,
    },
})

local function InviteWords(text)
    local out = {}
    for w in (text or ""):gmatch("[^,]+") do
        w = strtrim(w):lower()
        if w ~= "" then out[w] = true end
    end
    return out
end

Q.Add("group", {
    key = "whisperInvite", label = "Invite on a whispered word", default = false, naowh = "whisperInvite", col = 2,
    tip = "Invites a player who whispers you one of your words.",
    options = {
        { key = "inviteWords", label = "Words", kind = "text", default = "inv, invite", width = 130,
          placeholder = "inv, invite", tip = "Separate words with commas. The whole whisper has to be the word." },
        { key = "inviteKnownOnly", label = "Friends and guild only", default = false },
    },
    events = {
        CHAT_MSG_WHISPER = function(f, text, sender, _, _, _, _, _, _, _, _, _, guid)
            text, sender = Plain(text), Plain(sender)
            if type(text) ~= "string" or type(sender) ~= "string" then return end
            if not InviteWords(f.db.inviteWords)[strtrim(text):lower()] then return end
            if f.db.inviteKnownOnly and not Q.Known(sender, guid) then return end
            if IsInGroup() and not (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")) then return end
            if C_PartyInfo and C_PartyInfo.InviteUnit then C_PartyInfo.InviteUnit(sender)
            elseif InviteUnit then InviteUnit(sender) end
        end,
    },
})
