-- before: ConvrgeForeverDB = { modules = { ui = true }, ui = { cvars = { overheadNames = { UnitNameOwn = "0" } } } }
-- Interface, Chat page: the spam filter, zones on names, thanks for buffs, names over heads.
local CF = CF_NS
local cvars = { UnitNameOwn = "1", UnitNameFriendlyPlayerName = "1", UnitNameNPC = "0", UnitNameHostleNPC = "1",
    UnitNameFriendlySpecialNPCName = "1", UnitNameInteractiveNPC = "1", UnitNamePlayerGuild = "1", UnitNameEnemyPetName = "1" }
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) cvars[k] = v end

local filters, nameFilters, links = {}, {}, {}
ChatFrameUtil = {
    AddMessageEventFilter = function(e, fn) filters[e] = filters[e] or {}; filters[e][fn] = true end,
    RemoveMessageEventFilter = function(e, fn) if filters[e] then filters[e][fn] = nil end end,
    AddSenderNameFilter = function(fn) nameFilters[fn] = true end,
    RemoveSenderNameFilter = function(fn) nameFilters[fn] = nil end,
}
EventRegistry = {
    RegisterCallback = function(_, e, fn, owner) if e == "SetItemRef" then links[owner] = fn end end,
    UnregisterCallback = function(_, e, owner) if e == "SetItemRef" then links[owner] = nil end end,
}
-- UnitGUID and friends for a small world.
local units = { player = { "Test", "Er", "Player-1-ME" } }
UnitGUID = function(u) return units[u] and units[u][3] end
UnitName = function(u) if units[u] then return units[u][1], units[u][2] end end
UnitTokenFromGUID = function(g) for u, x in pairs(units) do if x[3] == g then return u end end end
RegionalUniqueNamesEnabled = function() return true end
IsGuildMember = function(g) return g == "Player-1-GUILD" end
C_FriendList = { IsFriend = function(g) return g == "Player-1-FRIEND" end, GetFriendInfo = function() end,
    GetNumFriends = function() return 0 end, GetFriendInfoByIndex = function() end,
    GetNumWhoResults = function() return 1 end, GetWhoInfo = function() return { fullName = "Wanda Who", area = "Ashenvale", level = 22 } end,
    SendWho = function(q) T.who = q end }
WHO_LIST_FORMAT = "|Hplayer:%s|h[%s]|h: Level %d %s %s - %s"
WHO_LIST_GUILD_FORMAT = "|Hplayer:%s|h[%s]|h: Level %d %s %s <%s> - %s"
WHO_TAG_EXACT = "x-"

T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)
assert(cvars.UnitNameOwn == "0" and not CF.db.ui.cvars.overheadNames, "left over from another profile: put back")
local function F(k) return assert(CF:Feature("ui", k), k) end
local function said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
    return false
end

---------------------------------------------------------------------------
-- Which messages are spam
---------------------------------------------------------------------------
local ITEM = "|cff0070dd|Hitem:12345::::|h[Boost Gold Portal]|h|r"
local ALL = { ports = true, guilds = true, boosts = true }
local function Hide(why, list)
    for _, m in ipairs(list) do
        local got = CF.Chat.Spam(m, ALL)
        assert(got == why, ("%s: wanted %s, got %s"):format(m, tostring(why), tostring(got)))
    end
end
Hide("Portals and summons", {
    "WTS portals to SW IF Darn 50s", "wts port org/uc/tb 1g pst", "Portals to all cities, tips welcome!", "Mage ports org uc tb",
    "Selling summons to Azshara, 2g each", "Anyone need a port?", "If you need a portal whisper me", "Warlock summons to BRM 3g",
    "{star} Portals SW / IF / Darn {star} 1g", "WTS |cff71d5ff|Hspell:10059|h[Portal: Stormwind]|h|r", "summoning service, ZG / BRM / DM", "portal taxi open in IF",
})
Hide("Guild recruiting", {
    "<Nova> is recruiting all classes for MC and Onyxia", "<Dawn Patrol> casual leveling guild, all welcome", "Recruiting healers for weekend raids",
    "Our guild is looking for more members", "Looking for people to join our guild", "New guild, whisper for invite", "<Iron> lf raiders, wed/sun 20:00",
    "|cffffd100|HclubFinder:abc|h[Guild: Nova]|h|r come say hi", "We are a new guild looking for all levels", "Guild recruitment open, we need tanks and healers",
})
Hide("Boosts", {
    "WTS ZF boost 10g per run", "Mage boosting SM cath, 2 spots left", "Boosting Stockades now", "LFM SM armory boost 5g each", "Selling MC carry pst",
    "Powerleveling 1-60, cheap and fast", "WTS Strath runs 15g", "ZG boost /w me",
})
Hide("Gold sellers", {
    "WTS gold", "wts 1000g cheap", "Cheap gold, fast delivery", "1000g = $5 at www.somegold.com", "Buy gold safe and fast w me", "WTS 5k gold", "WTS account lvl 60 mage",
    "gold for sale", "selling 500g cheap fast delivery", "powerleveling 1-60 $40 paypal", "best price goldshop . com 100 g", "1000g 4 usd",
})
Hide(nil, {
    -- Things for sale, and people who want to buy
    "WTS " .. ITEM, "WTS " .. ITEM .. " 5g", "wts " .. ITEM .. " cheap, can summon to you", "WTB " .. ITEM, "WTB portal to IF", "wtb ZF boost", "WTB gold bars",
    "WTS gold bar 20s each", "selling gold ore stacks", "WTS Enchanting services, tips appreciated", "Free lockpicking in IF", "WTS 10 stacks of runecloth 40g",
    "wts 14 slot bags 80s", "WTS [Sword] 100g",
    -- Groups
    "LF tank", "LF1M dps SM lib", "LFM UBRS need healer, summons ready", "LF2M BRD 3/5 have summon", "LF healer ZF, last spot", "LFM MC tonight, SR, need dps and heals",
    "<Nova> LFM Onyxia tonight, need 2 healers", "Need tank for guild run Strat", "GDKP MC sunday 8pm, <Nova> hosting", "LFM ZF, no boost pls",
    -- Asking for a hand
    "LF port to darn", "need a summon to UBRS 1g", "any mage doing ports?", "looking for portal to TB pls", "can someone port me to org? will tip", "anyone selling ports?",
    "LF boost SM", "how much is a ZF boost?", "anyone boosting stockades?", "priest looking for a raiding guild", "Lvl 60 mage LF active guild, raids",
    "any guild recruiting a resto shaman?", "is any guild recruiting?", "LF enchanter crusader have mats", "need signatures for guild charter 50s each",
    "LF warlock to summon us at BRM", "anyone going to Darnassus? portal would be great", "DPS LF ZF carry group pls",
    "selling [Goldenrod] 2g a stack", "WTS fishing carry bag 16 slot", "WTS boosted " .. ITEM, "selling 20 gold worth of herbs",
    -- Talk
    "my guild is raiding, bye", "what is a good guild name", "tips on gold farming?", "is there a boat from Theramore port to Menethil?",
    "when does the dark portal open", "where is the portal trainer", "check wowhead.com for the gold cost", "lol <3 that was fun", "how do I get to Kalimdor?",
    "I can't carry any more herbs", "is 40g too much for a mount?", "gold is hard to get these days", "who buys gold lol", "we sum it up later",
    "the xp boost is nice", "join the tram party in IF", "Verkaufe Runenstoff 40g", "¿alguien para mazmorra?", "спасибо", "",
})
assert(not CF.Chat.Spam("WTS portals 1g", { ports = false, guilds = true, boosts = true }), "that kind is off")

---------------------------------------------------------------------------
-- The filter itself
---------------------------------------------------------------------------
local line = 0
-- One message as the game hands it to two chat windows. Returns whether it was hidden.
local function Post(text, who, zone, guid, flags, same)
    if not same then line = line + 1 end
    local hidden
    for frame = 1, 2 do
        local h = false
        for fn in pairs(filters.CHAT_MSG_CHANNEL or {}) do
            if fn(frame, "CHAT_MSG_CHANNEL", text, who or "Sel Ler", "", "2. Trade", "", flags or "", zone or 2, 2, "Trade", 0, line, guid or "Player-1-X", 0) then h = true end
        end
        assert(frame == 1 or h == hidden, "both windows show the same")
        hidden = h
    end
    return hidden
end
local spam = F("spamFilter")
assert(not Post("WTS portals 1g"))
spam:Set(true)
assert(Post("WTS portals 1g") and #CF.Chat.log == 1 and CF.Chat.log[1].why == "Portals and summons")
assert(not Post("WTS portals 1g", "Gil Dman", 2, "Player-1-GUILD") and not Post("WTS portals 1g", "Fri End", 2, "Player-1-FRIEND"))
assert(not Post("WTS portals 1g", "Test Er", 2, "Player-1-ME") and not Post("WTS portals 1g", "A", 2, nil, "GM"))
UnitInParty = function(n) return n == "Par Ty" end
assert(not Post("WTS portals 1g", "Par Ty"))
assert(not Post(SECRET) and not Post("WTS portals 1g", SECRET) and not Post("WTS portals 1g", nil, SECRET))
assert(not Post("WTS portals 1g", nil, 1) and not Post("WTS portals 1g", nil, 26) and not Post("WTS portals 1g", nil, 0))
spam:SetOpt("general", true); spam:SetOpt("lfg", true)
assert(Post("WTS portals 1g", nil, 1) and Post("WTS portals 1g", nil, 26) and not Post("WTS portals 1g", nil, 0))

local offer = "WTS " .. ITEM .. " 5g"
assert(not Post(offer) and Post(offer) and not Post(offer, "Some Else"))
assert(CF.Chat.log[1].why == "Repeated")
T.run(601, 1)
assert(not Post(offer) and Post(offer), "it may repeat after a while")
assert(not Post("WTB " .. ITEM .. " 5g") and not Post("WTB " .. ITEM .. " 5g"), "you may be the seller")
assert(not Post("wts lw") and not Post("wts lw"))

spam:SetOpt("words", "mur, thunder*, *, %d+")
assert(Post("[Mur] who did it") and not Post("murlocs everywhere") and Post("thunderfury when") and not Post("5 stacks"))
spam:SetOpt("never", "sel ler, runecloth")
assert(not Post("WTS portals 1g") and Post("WTS portals 2g", "Bad Man") and not Post("WTS portals and runecloth", "Bad Man"))
spam:SetOpt("never", "")
spam:SetOpt("words", "")

-- The window, and "always show this person"
for _, o in ipairs(spam.options) do if o.kind == "button" then o.click(spam) end end
local w = ConvrgeForeverHiddenChat
assert(w:IsShown() and #w.list.data == #CF.Chat.log)
Post("WTS portals 3g", "Bad-Man")
w.list.data[1].onClick()
w.list.data[1].tip(GameTooltip)
w.show:Click()
assert(spam:Opt("never") == "Bad Man" and not Post("WTS portals 4g", "Bad Man"))
w.show:Click()
assert(spam:Opt("never") == "Bad Man", "only once")
spam:Set(false)
assert(not Post("WTS portals 1g") and not w:IsShown() and not next(filters.CHAT_MSG_CHANNEL))

---------------------------------------------------------------------------
-- Zones
---------------------------------------------------------------------------
local z = F("chatZones")
local function Name(who, guid, event, zone, base)
    for fn in pairs(nameFilters) do
        return fn(event or "CHAT_MSG_GUILD", who, "hi", who, "", "", "", "", zone or 0, 0, base or "", 0, 1, guid) or who
    end
    return who
end
local function Whisper(who, text)
    for fn in pairs(filters.CHAT_MSG_WHISPER or {}) do
        local drop, new = fn(1, "CHAT_MSG_WHISPER", text or "hey", who, "", "", "", "", 0, 0, "", 0, 1, "Player-1-W")
        assert(not drop)
        if new then return new end
    end
    return text or "hey"
end
IsInGuild = function() return true end
GetNumGuildMembers = function() return 2 end
GetGuildRosterInfo = function(i)
    if i == 1 then return "Gil Dman", "", 1, 34, "Mage", "Durotar", "", "", true, 0, "MAGE", 0, 0, false, false, 0, "Player-1-GUILD" end
    return "Off Line", "", 1, 50, "Mage", "Tanaris", "", "", false, 0, "MAGE", 0, 0, false, false, 0, "Player-1-OFF"
end
z:Set(true)
assert(Name("Gil Dman", "Player-1-GUILD"):find("Gil Dman |cff9d9d9d(Durotar)|r", 1, true))
assert(Name("Off Line", "Player-1-OFF") == "Off Line" and Name("No Body", "Player-1-N") == "No Body")
z:SetOpt("level", true)
assert(Name("Gil-Dman"):find("(34, Durotar)", 1, true), "found by name too")
assert(Name(SECRET, SECRET) == SECRET and Name("Gil Dman", "Player-1-GUILD", "CHAT_MSG_SAY") == "Gil Dman")
-- General says where its people are
Name("Gen Eral", "Player-1-G", "CHAT_MSG_CHANNEL", 1, "General - The Barrens")
assert(Name("Gen Eral", "Player-1-G"):find("(The Barrens)", 1, true))
-- /who, as a line of chat
T.fire("CHAT_MSG_SYSTEM", "|Hplayer:Anna-Reed|h[Anna Reed]|h: Level 12 Night Elf Druid <Moon Club> - Darkshore")
T.fire("CHAT_MSG_SYSTEM", SECRET)
assert(CF.Chat.ZoneOf("Anna Reed") == "Darkshore" and select(2, CF.Chat.ZoneOf("Anna Reed")) == 12)
T.run(700, 1)
assert(not CF.Chat.ZoneOf("Anna Reed"), "forgotten after a while")
-- The link
assert(Whisper("Wanda-Who") == "hey")
z:SetOpt("link", true)
local msg = Whisper("Wanda-Who")
assert(msg:find("|Haddon:ConvrgeForever:where:Wanda-Who|h[Where?]|h", 1, true), msg)
assert(Whisper(SECRET) == "hey" and not T.who)
links[z](z, "item:1"); assert(not T.who)
links[z](z, "addon:ConvrgeForever:where:Wanda-Who", "", "LeftButton")
assert(T.who == "x-Wanda-Who")
T.who = nil; links[z](z, "addon:ConvrgeForever:where:Wanda-Who"); assert(not T.who, "one at a time")
T.fire("WHO_LIST_UPDATE"); T.run(1)
assert(said("Wanda Who is in Ashenvale.") and Whisper("Wanda-Who") == "hey")
-- Group members are read live
units.party1 = { "Par", "Ty", "Player-1-PARTY" }
IsInGroup = function(c) return c ~= 2 end
C_Map.GetBestMapForUnit = function(u) return u == "party1" and 7 end
C_Map.GetMapInfo = function() return { name = "Mulgore" } end
assert(CF.Chat.ZoneOf("Par Ty", "Player-1-PARTY") == "Mulgore")
-- The Group Finder's rows
LFGBrowseSearchEntry_Update = function(row) row.ActivityName:SetText("Deadmines") end
C_LFGList.GetSearchResultLeaderInfo = function() return { name = "Lea Der", areaName = "Westfall", level = 18 } end
T.fire("ADDON_LOADED", "Blizzard_GroupFinder_VanillaStyle")
local row = { resultID = 3, ActivityName = UIParent:CreateFontString() }
LFGBrowseSearchEntry_Update(row)
assert(row.ActivityName:GetText() == "Deadmines")
z:SetOpt("finder", true)
LFGBrowseSearchEntry_Update(row); LFGBrowseSearchEntry_Update(row)
assert(row.ActivityName:GetText() == "Deadmines |cff9d9d9d(Westfall)|r" and CF.Chat.ZoneOf("Lea Der") == "Westfall")
-- Other players
local function Got(text, channel, from) T.fire("CHAT_MSG_ADDON", "CVRGE", text, channel, from) end
local function Sent(what)
    local n = 0
    for _, m in ipairs(T.sent or {}) do if m[2]:find(what, 1, true) then n = n + 1 end end
    T.sent = {}
    return n
end
T.run(20)
assert(Sent("zone") == 0, "says and asks nothing unless told to")
z:SetOpt("ask", true); T.run(5)
assert(Sent(":zoneask:") == 2, "guild and party")
Got("1:zone:1:1:1:Felwood", "GUILD", "Sha-Rer")
Got("1:zone:2:1:1:Nope", "WHISPER", "Whi-Sper")
Got("1:zone:3:1:1:|cffff0000Bad", "GUILD", "Bad-Man")
assert(CF.Chat.ZoneOf("Sha Rer") == "Felwood" and not CF.Chat.ZoneOf("Whi Sper") and not CF.Chat.ZoneOf("Bad Man"))
Got("1:zoneask:4:1:1:", "GUILD", "Sha-Rer"); T.run(20)
assert(Sent("Durotar") == 0, "not shared")
z:SetOpt("share", true); T.run(20)
assert(Sent(":Durotar") == 2)
Got("1:zoneask:5:1:1:", "GUILD", "Sha-Rer"); Got("1:zoneask:6:1:1:", "GUILD", "Sha-Rer"); T.run(20)
assert(Sent(":Durotar") == 1, "one answer for everyone who asked")
z:Set(false)
assert(not next(nameFilters) and not next(filters.CHAT_MSG_WHISPER) and not next(links) and not CF.Chat.ZoneOf("Sha Rer"))
Got("1:zoneask:7:1:1:", "GUILD", "Sha-Rer"); T.fire("ZONE_CHANGED_NEW_AREA"); T.run(20)
assert(Sent("zone") == 0)

---------------------------------------------------------------------------
-- Thanks for the buff
---------------------------------------------------------------------------
local thanks = F("buffThanks")
local did, casters = {}, { [1] = "Player-1-KIND", [2] = "Player-1-KIND", [3] = "Creature-0-1-2-3", [4] = "Player-1-ME", [5] = "Player-1-PARTY", [6] = "Player-1-HIDE" }
C_UnitAuras.GetAuraCasterGUID = function(_, id) return casters[id] end
GetPlayerInfoByGUID = function(g) if g == "Player-1-KIND" then return "Priest", "PRIEST", "Human", "Human", 2, "Kin", "Dly" end end
C_ChatInfo.PerformEmote = function(e, n) did[#did + 1] = e .. ">" .. n end
C_ChatInfo.SendChatMessage = function(m, c, _, n) did[#did + 1] = c .. ">" .. n .. ":" .. m end
local function Buff(id, duration, more)
    local a = { auraInstanceID = id, isHelpful = true, duration = duration or 1800 }
    for k, v in pairs(more or {}) do a[k] = v end
    T.fire("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { a } })
end
local function Did() T.run(3); local d = table.concat(did, ","); did = {}; return d end
Buff(1); assert(Did() == "")
thanks:Set(true)
Buff(1); Buff(2)
assert(Did() == "THANK>Kin Dly")
Buff(1); assert(Did() == "", "once in a while")
T.run(1801, 1)
Buff(3); Buff(4); Buff(5); Buff(1, 15); Buff(1, 1800, { isHelpful = false }); Buff(1, 1800, { duration = SECRET }); Buff(1, 0)
T.fire("UNIT_AURA", "party1", { addedAuras = { { auraInstanceID = 1, isHelpful = true, duration = 1800 } } })
T.fire("UNIT_AURA", "player", { isFullUpdate = true, addedAuras = { { auraInstanceID = 1, isHelpful = true, duration = 1800 } } })
T.fire("UNIT_AURA", "player", SECRET); T.fire("UNIT_AURA", SECRET, SECRET); T.fire("UNIT_AURA", "player", { addedAuras = SECRET })
T.fire("UNIT_AURA", "player", { addedAuras = { SECRET } })
casters[6] = SECRET; Buff(6)
assert(Did() == "")
for _, block in ipairs({ { "combat", true }, { "restricted", 1 }, { "locked", true } }) do
    T[block[1]] = block[2]; Buff(1); assert(Did() == "", block[1]); T[block[1]] = nil
end
T.combat = false
IsInInstance = function() return true, "party" end; Buff(1); assert(Did() == ""); IsInInstance = function() return false, "none" end
Buff(1); T.combat = true; assert(Did() == "", "a fight started"); T.combat = false
thanks:SetOpt("how", "whisper"); thanks:SetOpt("text", "100% kind, %s"); thanks:SetOpt("group", true); thanks:SetOpt("short", true)
Buff(1, 15); assert(Did() == "WHISPER>Kin Dly:100% kind, Kin")
Buff(5); assert(Did() == "WHISPER>Par Ty:100% kind, Par")
T.fire("ADDON_ACTION_FORBIDDEN", "Else", "x()"); T.run(1801, 1)
Buff(1); T.run(2.25); T.fire("ADDON_ACTION_FORBIDDEN", "ConvrgeForever", "SendChatMessage()"); did = {}
assert(said("won't be more"))
T.run(1801, 1); Buff(1); assert(Did() == "", "refused: no more tries")
thanks:Set(false)

---------------------------------------------------------------------------
-- Names over heads
---------------------------------------------------------------------------
local names = F("overheadNames")
local before = CF.DeepCopy(cvars)
local function Same() for k, v in pairs(before) do if cvars[k] ~= v then return false end end return true end
names:Set(true)
assert(Same() and not CF.db.ui.cvars.overheadNames, "changes nothing by itself")
names:SetOpt("friends", "hide"); names:SetOpt("own", "show"); names:SetOpt("npcs", "all"); names:SetOpt("pets", "hide")
assert(cvars.UnitNameFriendlyPlayerName == "0" and cvars.UnitNameOwn == "1" and cvars.UnitNameNPC == "1" and cvars.UnitNameHostleNPC == "0")
assert(cvars.UnitNameEnemyPetName == "0" and cvars.UnitNameFriendlyMinionName == nil, "only settings this client has")
names:SetOpt("friends", "leave")
assert(cvars.UnitNameFriendlyPlayerName == "1" and cvars.UnitNameOwn == "1")
T.combat = true
names:Set(false)
assert(not Same(), "waits for combat to end")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
assert(Same() and not CF.db.ui.cvars.overheadNames)
for _, page in ipairs(CF.modules.ui.pages) do CF.Open("ui", page.key); T.run(0.2) end
