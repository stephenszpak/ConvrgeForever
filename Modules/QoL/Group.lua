-- Everyday: summons, resurrections, duels, invites and group loot, and the
-- group buttons on screen.

local _, CF = ...
local Q = CF.QoL
local W, D = CF.W, CF.Display
local Plain = CF.Plain

local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2   -- a battleground's or matched dungeon's group

local function Feature(def)
    def.page = "group"
    return CF:NewFeature("qol", def)
end

---------------------------------------------------------------------------
-- Names: a first name and a surname ("Anna Reed"), which UnitName returns apart
---------------------------------------------------------------------------
local function FullName(unit)
    local name, second = UnitName(unit)
    name, second = Plain(name), Plain(second)
    if type(name) ~= "string" or name == "" or name == UNKNOWNOBJECT then return nil end
    if type(second) ~= "string" or second == "" then return name end
    local unique = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    local sep = Constants and Constants.CharacterNameSeparatorConsts
    return name .. (unique and (sep and sep.CHARACTERNAME_SURNAME_SEPARATOR or " ") or "-") .. second
end

-- The same character? Links write the surname after a "-". A name given without
-- its surname matches on the first name, since that's all there is to go by.
local function Same(a, b)
    a, b = a:gsub("%-", " "):lower(), b:gsub("%-", " "):lower()
    if a == b then return true end
    if a:find(" ", 1, true) and b:find(" ", 1, true) then return false end
    return a:match("^%S+") == b:match("^%S+")
end

local function IsMe(unit)
    local me = Plain(UnitIsUnit(unit, "player"))
    if me ~= nil then return me end
    return FullName(unit) == FullName("player")
end

local function GroupUnits()
    local units = {}
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do units[#units + 1] = "raid" .. i end
    elseif IsInGroup() then
        for i = 1, 4 do units[#units + 1] = "party" .. i end
    end
    return units
end

local function GroupUnit(name)
    for _, unit in ipairs(GroupUnits()) do
        local n = FullName(unit)
        if n and Same(n, name) then return unit end
    end
end

-- The unit with that name, if they're in the group or somewhere on screen.
local function UnitByName(name)
    local unit = GroupUnit(name)
    if unit then return unit end
    for _, u in ipairs({ "target", "mouseover" }) do
        local n = FullName(u)
        if n and Same(n, name) then return u end
    end
    for i = 1, 40 do
        local n = FullName("nameplate" .. i)
        if n and Same(n, name) then return "nameplate" .. i end
    end
end

-- A friend or guild member. Most requests only give a name, and the guild and
-- Battle.net only answer to a GUID, so look the person up by name as well.
local function IsFriend(name, guid)
    name, guid = Plain(name), Plain(guid)
    if not guid and name then
        local unit = UnitByName(name)
        guid = unit and Plain(UnitGUID(unit))
    end
    if guid and Q.Known(nil, guid) then return true end
    if not name then return false end
    if C_FriendList and C_FriendList.GetFriendInfo and C_FriendList.GetFriendInfo(name) then return true end
    if GetNumGuildMembers and GetGuildRosterInfo and IsInGuild() then
        for i = 1, GetNumGuildMembers() or 0 do
            local n = Plain((GetGuildRosterInfo(i)))
            if n and Same(n, name) then return true end
        end
    end
    if BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendGameAccountInfo and C_BattleNet.GetFriendNumGameAccounts then
        for i = 1, BNGetNumFriends() or 0 do
            for j = 1, C_BattleNet.GetFriendNumGameAccounts(i) or 0 do
                local a = C_BattleNet.GetFriendGameAccountInfo(i, j)
                local n = a and Plain(a.characterName)
                if type(n) == "string" and n ~= "" and Same(n, name) then return true end
            end
        end
    end
    return false
end

local function IsKnown(name, guid)
    name = Plain(name)
    return IsFriend(name, guid) or (name and GroupUnit(name) and true) or false
end

local function Who(name) return Plain(name) or "Someone" end

-- Ask for the guild list, so names in it can be found.
local function LoadGuild()
    if C_GuildInfo and C_GuildInfo.GuildRoster and IsInGuild() then C_GuildInfo.GuildRoster() end
end

-- The game's popup may open just before or just after we hear of the same event.
local function HidePopups(f, ...)
    local list = { ... }
    local function Hide() for _, which in ipairs(list) do Q.HidePopup(which) end end
    Hide()
    f:After(0, Hide)
end

---------------------------------------------------------------------------
-- Invites
---------------------------------------------------------------------------
local function InInstanceGroup() return IsInGroup(INSTANCE) and true or false end

local function IsLeader()
    return IsInGroup() and not InInstanceGroup() and UnitIsGroupLeader("player") and true or false
end

local function MayInvite()
    if InInstanceGroup() then return false end
    if not IsInGroup() then return true end
    if IsInRaid() and GetNumGroupMembers() >= 40 then return false end
    return UnitIsGroupLeader("player") or (IsInRaid() and UnitIsGroupAssistant("player")) or false
end

local function Invite(name)
    if C_PartyInfo and C_PartyInfo.InviteUnit then C_PartyInfo.InviteUnit(name)
    elseif InviteUnit then InviteUnit(name) end
end

local function MakeRaid()
    if C_PartyInfo and C_PartyInfo.ConvertToRaid then C_PartyInfo.ConvertToRaid()
    elseif ConvertToRaid then ConvertToRaid() end
end

---------------------------------------------------------------------------
-- Summons
---------------------------------------------------------------------------
local function TakeSummon(f, token)
    -- No popup means it was answered or ran out.
    if token ~= f.token or not Q.FindPopup("CONFIRM_SUMMON") then return end
    local left = C_SummonInfo.GetSummonConfirmTimeLeft and C_SummonInfo.GetSummonConfirmTimeLeft()
    if left and left <= 0 then return end
    if UnitAffectingCombat("player") or InCombatLockdown() or (PlayerCanTeleport and not PlayerCanTeleport()) then
        f:After(1, function() TakeSummon(f, token) end)
        return
    end
    C_SummonInfo.ConfirmSummon()
    Q.HidePopup("CONFIRM_SUMMON")
end

Feature({
    key = "acceptSummons", label = "Accept summons", group = "Accept",
    tip = "Takes a summons after a few seconds, once you're out of combat. Press Cancel on the popup to stay where you are.",
    options = {
        { key = "from", label = "From", kind = "choice", default = "friends",
          choices = { { "friends", "Friends and guild" }, { "anyone", "Anyone" } } },
        { key = "delay", label = "Seconds to wait", kind = "stepper", min = 2, max = 30, default = 5 },
    },
    events = {
        CONFIRM_SUMMON = function(f, _, skipsStart)
            f.token = (f.token or 0) + 1
            if skipsStart or not (C_SummonInfo and C_SummonInfo.ConfirmSummon) then return end
            local _, who = CF.Read(C_SummonInfo.GetSummonConfirmSummoner)
            if f:Opt("from") ~= "anyone" and not IsFriend(who) then return end
            local _, area = CF.Read(C_SummonInfo.GetSummonConfirmAreaName)
            local wait, token = f:Opt("delay"), f.token
            Q.Say(("%s is summoning you%s. Going in %d seconds unless you press Cancel."):format(
                Who(who), area and area ~= "" and (" to " .. area) or "", wait))
            f:After(wait, function() TakeSummon(f, token) end)
        end,
        CANCEL_SUMMON = function(f) f.token = (f.token or 0) + 1 end,
    },
    Enable = LoadGuild,
})

---------------------------------------------------------------------------
-- Resurrections
---------------------------------------------------------------------------
local RES_POPUPS = { "RESURRECT", "RESURRECT_NO_SICKNESS", "RESURRECT_NO_TIMER" }

local function TakeRes(f, name, token)
    if token ~= f.token then return end
    local open
    for _, which in ipairs(RES_POPUPS) do open = open or Q.FindPopup(which) end
    if not open then return end   -- answered by hand, or it ran out
    local unit = UnitByName(name)
    local fighting = f:Opt("calm") and unit and UnitAffectingCombat(unit)
    if CF.IsSecret(fighting) then fighting = true end
    if fighting or (GetCorpseRecoveryDelay and (GetCorpseRecoveryDelay() or 0) > 0) then
        f:After(1, function() TakeRes(f, name, token) end)
        return
    end
    AcceptResurrect()
    HidePopups(f, unpack(RES_POPUPS))
end

Feature({
    key = "acceptRes", label = "Accept resurrections", group = "Accept",
    tip = "Takes a resurrection another player offers you. Never a spirit healer's.",
    options = {
        { key = "from", label = "From", kind = "choice", default = "known",
          choices = { { "known", "Friends, guild and group" }, { "anyone", "Anyone" } } },
        { key = "calm", label = "Wait while the one resurrecting you is in combat", default = true,
          tip = "The popup stays up, so you can still accept it yourself." },
    },
    events = {
        RESURRECT_REQUEST = function(f, name)
            f.token = (f.token or 0) + 1
            name = Plain(name)
            if not name or not AcceptResurrect then return end
            if C_GameRules and C_GameRules.IsHardcoreActive and C_GameRules.IsHardcoreActive() then return end
            -- Only a spirit healer's comes with sickness.
            if ResurrectHasSickness and ResurrectHasSickness() then return end
            if f:Opt("from") ~= "anyone" and not IsKnown(name) then return end
            local token = f.token
            f:After(0, function() TakeRes(f, name, token) end)
        end,
        PLAYER_ALIVE = function(f) f.token = (f.token or 0) + 1 end,
    },
    Enable = LoadGuild,
})

---------------------------------------------------------------------------
-- Release in battlegrounds
---------------------------------------------------------------------------
-- A soulstone, Reincarnation or anything else that lets you get up by yourself.
local function CanSelfRes()
    if C_DeathInfo and C_DeathInfo.GetSelfResurrectOptions then
        local options = C_DeathInfo.GetSelfResurrectOptions()
        if options and #options > 0 then return true end
    end
    return HasSoulstone and HasSoulstone() and true or false
end

Feature({
    key = "bgRelease", label = "Release in battlegrounds", group = "Accept",
    tip = "Releases your spirit when you die in a battleground, unless you can bring yourself back or someone is resurrecting you.",
    events = {
        PLAYER_DEAD = function(f)
            f:After(0.5, function()
                local _, kind = IsInInstance()
                if kind ~= "pvp" or not RepopMe then return end
                if not UnitIsDead("player") or (UnitIsGhost and UnitIsGhost("player")) then return end
                if CanSelfRes() then return end
                if ResurrectGetOfferer and ResurrectGetOfferer() then return end
                RepopMe()
            end)
        end,
    },
})

---------------------------------------------------------------------------
-- Layers. The game calls a move to another layer a "world refresh": it gives a
-- countdown (SHARD_TRANSFER_IMMINENT) with a button to do it at once.
---------------------------------------------------------------------------
local function MoveLayer(f)
    if not f.waiting then return end
    local busy = UnitAffectingCombat("player") or InCombatLockdown() or UnitIsDeadOrGhost("player")
        or CF.Read(UnitCastingInfo, "player") ~= "none" or CF.Read(UnitChannelInfo, "player") ~= "none"
        or (LootFrame and LootFrame:IsShown())
    if busy then f:After(1, MoveLayer) return end
    f.waiting = nil
    C_PlayerInteractionManager.ShardTransferConfirm()
    Q.Say("Moving you to the other layer now.")
end

Feature({
    key = "layerSwap", label = "Accept layer swaps", group = "Accept",
    tip = "When the game says the world around you is about to refresh, does it right away instead of after the countdown. Waits for combat, casting and looting to end.",
    events = {
        SHARD_TRANSFER_IMMINENT = function(f)
            if f.waiting or not (C_PlayerInteractionManager and C_PlayerInteractionManager.ShardTransferConfirm) then return end
            f.waiting = true
            f:After(1, MoveLayer)
        end,
        SHARD_TRANSFER_CANCELLED = function(f) f.waiting = nil end,
        SHARD_TRANSFER = function(f)
            f.waiting = nil
            HidePopups(f, "SHARD_TRANSFER_IMMINENT_EVENT", "SHARD_TRANSFER_IMMEDIATE")
        end,
    },
    Disable = function(f) f.waiting = nil end,
})

---------------------------------------------------------------------------
-- Duels and invites you don't want
---------------------------------------------------------------------------
-- Should this request be turned down? A hidden name could be a friend's, so it isn't.
local function Unwanted(f, name, guid)
    if not f:Opt("letKnown") then return true end
    if not Plain(name) and not Plain(guid) then return false end
    return not IsKnown(name, guid)
end

local function Duel(f, name)
    if not CancelDuel or not Unwanted(f, name) then return end
    CancelDuel()
    HidePopups(f, "DUEL_REQUESTED", "DUEL_TO_THE_DEATH_REQUESTED")
    Q.Say("Declined a duel with " .. (Plain(name) or "someone") .. ".")
end

local LET_KNOWN = { key = "letKnown", label = "Friends, guild and group can still ask", default = true }

Feature({
    key = "declineDuels", label = "Decline duels", group = "Decline",
    tip = "Turns duel requests down for you and says so in chat.",
    options = { LET_KNOWN },
    events = { DUEL_REQUESTED = Duel, DUEL_TO_THE_DEATH_REQUESTED = Duel },
    Enable = LoadGuild,
})

Feature({
    key = "declineInvites", label = "Decline party invites", group = "Decline",
    tip = "Turns party invites down for you and says so in chat.",
    options = { LET_KNOWN },
    events = {
        PARTY_INVITE_REQUEST = function(f, name, _, _, _, _, _, _, guid)
            if not DeclineGroup or not Unwanted(f, name, guid) then return end
            DeclineGroup()
            HidePopups(f, "PARTY_INVITE")
            -- The one that asks for your role is a window of its own.
            if LFGInvitePopup and StaticPopupSpecial_Hide then
                f:After(0, function() if LFGInvitePopup:IsShown() then StaticPopupSpecial_Hide(LFGInvitePopup) end end)
            end
            Q.Say("Declined an invite from " .. (Plain(name) or "someone") .. ".")
        end,
    },
    Enable = LoadGuild,
})

---------------------------------------------------------------------------
-- Invite on a whispered word
---------------------------------------------------------------------------
local function IsWord(list, text)
    text = strtrim(text):lower()
    for w in (list or ""):gmatch("[^,]+") do
        w = strtrim(w):lower()
        if w ~= "" and w == text then return true end
    end
    return false
end

-- invite() sends the invitation, now or once the group is a raid.
local function Asked(f, who, invite)
    if not MayInvite() then return end
    if IsInGroup() and not IsInRaid() and GetNumGroupMembers() >= 5 then
        if not f:Opt("raid") then
            Q.Say(who .. " asked for an invite, but your party is full.")
            return
        end
        f.queue = f.queue or {}
        f.queue[#f.queue + 1] = invite
        if #f.queue == 1 then
            MakeRaid()
            f:After(10, function() f.queue = nil end)   -- it didn't work
        end
        return
    end
    invite()
end

Feature({
    key = "whisperInvite", label = "Invite on a whispered word", group = "Inviting",
    tip = "Invites anyone who whispers you one of your words, when you're alone or allowed to invite.",
    options = {
        { key = "words", label = "Words", kind = "text", default = "inv, invite", placeholder = "inv, invite",
          tip = "Put commas between words. The word has to be the whole whisper; capitals don't matter." },
        { key = "friendsOnly", label = "Friends and guild only", default = false },
        { key = "raid", label = "Turn a full party into a raid", default = false },
    },
    events = {
        CHAT_MSG_WHISPER = function(f, text, sender, _, _, _, _, _, _, _, _, _, guid)
            text, sender, guid = Plain(text), Plain(sender), Plain(guid)
            if type(text) ~= "string" or type(sender) ~= "string" or not IsWord(f:Opt("words"), text) then return end
            if guid and guid == Plain(UnitGUID("player")) or GroupUnit(sender) then return end
            if f:Opt("friendsOnly") and not IsFriend(sender, guid) then return end
            Asked(f, sender, function() Invite(sender) end)
        end,
        CHAT_MSG_BN_WHISPER = function(f, text, _, _, _, _, _, _, _, _, _, _, _, id)
            text, id = Plain(text), Plain(id)
            if type(text) ~= "string" or not id or not IsWord(f:Opt("words"), text) then return end
            if not (C_BattleNet and C_BattleNet.GetAccountInfoByID and C_BattleNet.InviteFriend) then return end
            local account = C_BattleNet.GetAccountInfoByID(id)
            local game = account and account.gameAccountInfo
            -- Only when they're on a character in this same game.
            if not game or not game.gameAccountID or game.clientProgram ~= (BNET_CLIENT_WOW or "WoW") then return end
            if WOW_PROJECT_ID and game.wowProjectID and game.wowProjectID ~= WOW_PROJECT_ID then return end
            local name = Plain(game.characterName)
            if type(name) ~= "string" or name == "" or GroupUnit(name) then return end
            Asked(f, name, function() C_BattleNet.InviteFriend(game.gameAccountID) end)
        end,
        GROUP_ROSTER_UPDATE = function(f)
            if not f.queue or not IsInRaid() then return end
            local queue = f.queue
            f.queue = nil
            for _, invite in ipairs(queue) do invite() end
        end,
    },
    Enable = LoadGuild,
    Disable = function(f) f.queue = nil end,
})

---------------------------------------------------------------------------
-- Free for all loot
---------------------------------------------------------------------------
-- Two APIs: C_PartyInfo with numbers, or the older globals with words.
local function FreeForAll()
    if C_PartyInfo and C_PartyInfo.SetLootMethod then
        return Enum and Enum.LootMethod and Enum.LootMethod.Freeforall
    end
    return "freeforall"
end

local function LootMethod()
    local get = C_PartyInfo and C_PartyInfo.SetLootMethod and C_PartyInfo.GetLootMethod or GetLootMethod
    if not get then return nil end
    local method, party, raid = get()
    return Plain(method), Plain(party), Plain(raid)
end

local function SetLoot(method, master)
    local set = C_PartyInfo and C_PartyInfo.SetLootMethod or SetLootMethod
    if set then set(method, master) end
end

-- Gives the loot method we replaced back, if ours is still the one in use.
local function PutLootBack(f)
    local before = f.before
    f.before, f.settled, f.tries = nil, nil, nil
    if not before or not IsLeader() or LootMethod() ~= FreeForAll() then return end
    SetLoot(before.method, before.master)
end

local function CheckLoot(f)
    if not IsLeader() then
        f.before, f.settled, f.tries = nil, nil, nil
        return
    end
    if IsInRaid() and not f:Opt("raids") then PutLootBack(f) return end
    local method, party, raid = LootMethod()
    local free = FreeForAll()
    if method == nil or free == nil then return end
    if f.settled then
        if method ~= free then f.before = nil end   -- changed by hand: that's the player's choice now
        return
    end
    if method == free then f.settled = true return end
    if f.trying or (f.tries or 0) >= 3 then return end
    f.tries = (f.tries or 0) + 1
    if not f.before then
        local unit = raid and raid > 0 and "raid" .. raid or party and (party == 0 and "player" or "party" .. party)
        f.before = { method = method, master = unit and FullName(unit) or nil }
    end
    f.trying = true
    SetLoot(free)
    f:After(2, function() f.trying = nil; CheckLoot(f) end)
end

Feature({
    key = "freeForAll", label = "Free for all loot while I lead", group = "Leading",
    tip = "Sets your party's loot to free for all when you start leading it. Pick another loot method yourself and that one stays.",
    options = { { key = "raids", label = "In raids too", default = false } },
    events = { GROUP_ROSTER_UPDATE = CheckLoot, PARTY_LEADER_CHANGED = CheckLoot, PARTY_LOOT_METHOD_CHANGED = CheckLoot },
    Enable = function(f) f.trying = nil; CheckLoot(f) end,
    Disable = PutLootBack,
    Changed = CheckLoot,
})

---------------------------------------------------------------------------
-- Buttons on screen
---------------------------------------------------------------------------
-- The last group: everyone who was in it during its last five minutes, kept per
-- character as { raid, at = when it ended, seen = { [name] = time } }.
local STILL_THERE, FORGET = 300, 3 * 3600

local function TrackGroup(f)
    if InInstanceGroup() then return end
    local char, now = f.module.char, time()
    if not IsInGroup() and not f.present then return end
    -- A new group starts a new list, unless it's the old one being invited back.
    if not char.lastGroup or (not f.present and f.wasAlone and now - (f.rebuilt or 0) > STILL_THERE) then
        char.lastGroup = { seen = {} }
    end
    local last = char.lastGroup
    for name in pairs(f.present or {}) do last.seen[name] = now end   -- there until this moment
    last.at = now
    if IsInGroup() then
        f.present = {}
        last.raid = IsInRaid() or (f.queue and f.queue.raid) or false
        for _, unit in ipairs(GroupUnits()) do
            local name = not IsMe(unit) and FullName(unit)
            if name then f.present[name] = true; last.seen[name] = now end
        end
    else
        f.present = nil
        f.wasAlone = true
    end
    for name, t in pairs(last.seen) do if now - t > STILL_THERE then last.seen[name] = nil end end
end

-- Who can be invited back: names, was it a raid.
local function LastGroup(f)
    local last, names = f.module.char.lastGroup, {}
    if not last or not last.at or time() - last.at > FORGET then return names end
    if IsInGroup() and time() - (f.rebuilt or 0) > STILL_THERE then return names end
    for name in pairs(last.seen) do
        if not (f.present and f.present[name]) then names[#names + 1] = name end
    end
    table.sort(names)
    return names, last.raid
end

-- Sends what's left of the invites. Someone has to join before a group can be a
-- raid, so a raid's first four go out, and the rest when it is one.
local function SendInvites(f)
    local q = f.queue
    if not q then return end
    if time() > q.untill then f.queue = nil return end
    if not MayInvite() then return end
    if q.raid and IsInGroup() and not IsInRaid() then
        if not q.converted and IsLeader() then q.converted = true; MakeRaid() end
        return
    end
    local room = IsInRaid() and 40 - GetNumGroupMembers() or 5 - math.max(1, GetNumGroupMembers())
    while room > 0 and #q.names > 0 do
        Invite(table.remove(q.names, 1))
        room = room - 1
    end
    if IsInRaid() or not q.raid then f.queue = nil end
end

local function TargetName()
    if not Plain(UnitExists("target")) or not Plain(UnitIsPlayer("target")) or IsMe("target") then return nil end
    if Plain(UnitInParty("target")) or Plain(UnitInRaid("target")) then return nil end
    if UnitCanCooperate and not Plain(UnitCanCooperate("player", "target")) then return nil end
    return FullName("target")
end

local function Disband(f)
    if not f.active or not IsLeader() then return end
    local names = {}
    for _, unit in ipairs(GroupUnits()) do
        local name = not IsMe(unit) and FullName(unit)
        if name then names[#names + 1] = name end
    end
    for _, name in ipairs(names) do
        if C_PartyInfo and C_PartyInfo.UninviteUnit then C_PartyInfo.UninviteUnit(name, nil, true)
        elseif UninviteUnit then UninviteUnit(name) end
    end
    -- A raid can be left with only you in it.
    f:After(2, function()
        if IsInGroup() and GetNumGroupMembers() <= 1 and C_PartyInfo and C_PartyInfo.LeaveParty then C_PartyInfo.LeaveParty() end
    end)
end

local BUTTONS = {
    {
        key = "target", label = "Invite target",
        usable = function() return MayInvite() and TargetName() and true or false end,
        click = function()
            local name = MayInvite() and TargetName()
            if name then Invite(name) end
        end,
        tip = function() return "Invite " .. (TargetName() or "your target") .. " to your group." end,
    },
    {
        key = "back", label = "Invite last group",
        usable = function(f) return MayInvite() and #LastGroup(f) > 0 end,
        click = function(f)
            local names, raid = LastGroup(f)
            if #names == 0 or not MayInvite() then return end
            f.rebuilt = time()
            f.queue = { names = names, raid = raid, untill = time() + 120 }
            local last = f.module.char.lastGroup
            last.at = f.rebuilt
            for _, name in ipairs(names) do last.seen[name] = f.rebuilt end
            Q.Say(("Inviting your last group back (%d)."):format(#names))
            SendInvites(f)
        end,
        tip = function(f)
            local names, raid = LastGroup(f)
            return "Invite everyone from the last group you were in:\n" .. table.concat(names, ", ")
                .. (raid and "\n\nIt becomes a raid again once someone joins." or "")
        end,
    },
    {
        key = "disband", label = "Disband group",
        usable = IsLeader,
        click = function(f)
            W.Confirm("Disband your group? Everyone in it is removed.", "Disband", function() Disband(f) end)
        end,
        tip = function() return "Remove everyone from your group. Asks first." end,
    },
}

local holder, preview

local function NewButton(f, def)
    local b = CreateFrame("Button", nil, holder, "BackdropTemplate")
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetPoint("LEFT", 4, 0)
    b.text:SetPoint("RIGHT", -4, 0)
    b.text:SetWordWrap(false)
    D.SetFont(b.text, D.Look(), 12)
    b.text:SetText(def.label)
    local over = b:CreateTexture(nil, "HIGHLIGHT")
    over:SetAllPoints()
    over:SetColorTexture(1, 1, 1, 0.1)
    b:SetScript("OnClick", function() if f.active and not preview then CF.Try(f.key, def.click, f) end end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(def.tip(f), 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b.def = def
    return b
end

-- The frame keeps the size of all the chosen buttons, so it doesn't jump when
-- one comes or goes; those of use right now fill it from the top left.
local function ShowButtons(f)
    if not holder then return end
    local w, h, gap = f:Opt("width"), f:Opt("height"), 3
    local down = f:Opt("grow") == "down"
    local chosen, shown = 0, 0
    for _, b in ipairs(holder.buttons) do
        local on = f:Opt(b.def.key)
        if on then chosen = chosen + 1 end
        on = on and (preview or b.def.usable(f)) and true or false
        b:SetShown(on)
        if on then
            b:SetSize(w, h)
            b:ClearAllPoints()
            local at = shown * ((down and h or w) + gap)
            b:SetPoint("TOPLEFT", holder, "TOPLEFT", down and 0 or at, down and -at or 0)
            shown = shown + 1
        end
    end
    local long = math.max(1, chosen)
    long = long * (down and h or w) + (long - 1) * gap
    holder:SetSize(down and w or long, down and long or h)
    holder:SetShown(f.active and shown > 0 or false)
end

local function PaintButtons(f)
    local look = D.Look()
    local size = math.max(9, math.min(16, f:Opt("height") - 10))
    for _, b in ipairs(holder.buttons) do
        D.Paint(b, look)
        D.SetFont(b.text, look, size)
        b.text:SetTextColor(look.text[1], look.text[2], look.text[3])
    end
end

local function MakeHolder(f)
    holder = CreateFrame("Frame", "ConvrgeGroupButtons", UIParent)
    holder:SetFrameStrata("MEDIUM")
    holder.buttons = {}
    for i, def in ipairs(BUTTONS) do holder.buttons[i] = NewButton(f, def) end
    PaintButtons(f)
    ShowButtons(f)
    W.OnSkinChanged(function() PaintButtons(f) end)
    CF.Layout.Register("qol.groupButtons", {
        frame = holder, label = "Group buttons", default = { "TOPLEFT", "LEFT", 20, 120 }, place = true, edge = "TOP",
        active = function() return f.active and (f:Opt("target") or f:Opt("back") or f:Opt("disband")) end,
        preview = function(on) preview = on or nil; ShowButtons(f) end,
    })
end

local function GroupChanged(f)
    TrackGroup(f)
    SendInvites(f)
    ShowButtons(f)
end

Feature({
    key = "groupButtons", label = "Group buttons", group = "Buttons on screen",
    tip = "Small buttons for inviting and disbanding. Each one only shows while you can use it. Move them with /cf move.",
    options = {
        { key = "target", label = "Invite target", default = true },
        { key = "back", label = "Invite last group", default = true,
          tip = "Invites everyone from the last group you were in, for three hours after it ended." },
        { key = "disband", label = "Disband group", default = true, tip = "Only while you lead. It asks before removing anyone." },
        { key = "grow", label = "Direction", kind = "choice", default = "down", choices = { { "down", "Down" }, { "right", "Right" } } },
        { key = "width", label = "Width", kind = "stepper", min = 60, max = 240, step = 5, big = 20, default = 120 },
        { key = "height", label = "Height", kind = "stepper", min = 16, max = 50, default = 24 },
    },
    events = {
        GROUP_ROSTER_UPDATE = function(f)
            GroupChanged(f)
            f:After(2, GroupChanged)   -- a new member's name can come a moment later
        end,
        PARTY_LEADER_CHANGED = ShowButtons,
        PLAYER_TARGET_CHANGED = ShowButtons,
        PLAYER_ENTERING_WORLD = GroupChanged,
        PLAYER_REGEN_ENABLED = ShowButtons,   -- names hidden in combat can be read again
    },
    Enable = function(f)
        f.wasAlone = not IsInGroup()
        if not holder then MakeHolder(f) end
        PaintButtons(f)
        GroupChanged(f)
    end,
    Disable = function(f)
        f.present, f.queue, f.rebuilt, preview = nil, nil, nil, nil
        if holder then holder:Hide() end
    end,
    Changed = function(f) PaintButtons(f); ShowButtons(f) end,
})
