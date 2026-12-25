-- before: ConvrgeForeverDB = { modules = { qol = true } }
-- Everyday, Group page: requests answered for you, whispered invites, loot, buttons.
local CF = CF_NS
local Q = CF.QoL

-- A small world: units with names, a group, popups that open and close.
local units, group, raid, leader, bg = {}, {}, false, false, false
local calls, popups = {}, {}
local function L(s) calls[#calls + 1] = s end
local function eq(want)
    local got = table.concat(calls, ",")
    assert(got == want, "wanted [" .. want .. "], got [" .. got .. "]")
    calls = {}
end
local function said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
    return false
end
local function unit(u)
    if u == "player" then return { "Test", "Er", guid = "me" } end
    local i = u:match("^party(%d)$") or u:match("^raid(%d+)$")
    if i and (u:find("raid") ~= nil) == raid then return group[tonumber(i)] end
    return units[u]
end
RegionalUniqueNamesEnabled = function() return true end
UnitName = function(u) local x = unit(u); if x then return x[1], x[2] end end
UnitGUID = function(u) local x = unit(u); return x and x.guid end
UnitExists = function(u) return unit(u) ~= nil end
UnitIsPlayer = function(u) local x = unit(u); return x ~= nil and not x.npc end
UnitIsUnit = function(a, b) return unit(a) ~= nil and unit(a)[1] == unit(b)[1] and unit(a)[2] == unit(b)[2] end
UnitCanCooperate = function(_, u) return not unit(u).enemy end
UnitAffectingCombat = function(u) local x = unit(u); return u == "player" and T.combat or x and x.combat or false end
UnitIsDead = function() return T.dead or false end
UnitIsGhost = function() return false end
IsInGroup = function(c) if c == 2 then return bg end return #group > 0 end
IsInRaid = function() return raid end
GetNumGroupMembers = function() return #group == 0 and 0 or #group + (raid and 0 or 1) end
UnitIsGroupLeader = function(u) return u == "player" and leader end
UnitIsGroupAssistant = function() return false end
IsInInstance = function() return bg, bg and "pvp" or "none" end
StaticPopup_FindVisible = function(w) return popups[w] and { which = w } end
StaticPopup_Hide = function(w) popups[w] = nil end
C_FriendList = { IsFriend = function(g) return g == "friend" end, GetFriendInfo = function(n) return n == "Anna Reed" and {} or nil end }
IsGuildMember = function(g) return g == "guild" end
IsInGuild = function() return true end
GetNumGuildMembers = function() return 1 end
GetGuildRosterInfo = function() return "Gil Dman" end
C_SummonInfo = {
    ConfirmSummon = function() L("summon") end, GetSummonConfirmTimeLeft = function() return 60 end,
    GetSummonConfirmSummoner = function() return T.summoner end, GetSummonConfirmAreaName = function() return "Durotar" end,
}
AcceptResurrect = function() L("res") end
ResurrectHasSickness = function() return T.sick or false end
RepopMe = function() L("release") end
C_DeathInfo = { GetSelfResurrectOptions = function() return T.selfres or {} end }
CancelDuel = function() L("noduel") end
DeclineGroup = function() L("noinvite") end
Enum.LootMethod = { Freeforall = 0, Masterlooter = 2, Group = 3 }
local loot = 3
C_PartyInfo = {
    InviteUnit = function(n) L("+" .. n) end, UninviteUnit = function(n, _, exact) assert(exact); L("-" .. n) end,
    ConvertToRaid = function() L("raid") end, LeaveParty = function() L("leave") end,
    GetLootMethod = function() return loot, loot == 2 and 0 or nil end,
    SetLootMethod = function(m, who) L("loot" .. m .. (who and " " .. who or "")); loot = m end,
}
C_PlayerInteractionManager = { ShardTransferConfirm = function() L("layer") end }
C_BattleNet = {
    GetAccountInfoByID = function(id) return { gameAccountInfo = { gameAccountID = id * 10, clientProgram = "WoW", characterName = "Bea Net" } } end,
    InviteFriend = function(id) L("bn" .. id) end,
}

T.fire("PLAYER_LOGIN")
T.run(1)
local function F(key) return assert(CF:Feature("qol", key), key) end
local ALL = { "acceptSummons", "acceptRes", "bgRelease", "layerSwap", "declineDuels", "declineInvites", "whisperInvite", "freeForAll", "groupButtons" }
local function ask(event, which, ...)
    if which then popups[which] = true end
    T.fire(event, ...)
end
local function whisper(text, from, guid) T.fire("CHAT_MSG_WHISPER", text, from, "", "", from, "", 0, 0, "", 0, 1, guid or "x", 0) end

-- Off: nothing answers.
T.summoner = "Anna Reed"
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", "Anna Reed")
ask("DUEL_REQUESTED", "DUEL_REQUESTED", "Some Body")
ask("PARTY_INVITE_REQUEST", "PARTY_INVITE", "Some Body", false, false, false, false, false, false, "x")
ask("SHARD_TRANSFER_IMMINENT")
whisper("inv", "Some Body")
T.run(12)
eq("")
assert(popups.PARTY_INVITE and popups.DUEL_REQUESTED)
for _, k in ipairs(ALL) do assert(not F(k).active, k) end

-- Summons: a friend's after the wait, not a stranger's, not a hidden one's.
local f = F("acceptSummons")
f:Set(true)
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
assert(said("Anna Reed is summoning you to Durotar"))
T.run(4)
eq("")
T.run(2)
eq("summon")
assert(not popups.CONFIRM_SUMMON)
for _, who in ipairs({ "Some Body", SECRET }) do
    T.summoner = who
    ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
    T.run(8)
    eq("")
end
f:SetOpt("from", "anyone")
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
T.run(8)
eq("summon")
-- Pressing Cancel stops it; combat delays it; the starting area's is left alone.
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
popups.CONFIRM_SUMMON = nil
T.run(8)
eq("")
T.combat = true
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
T.run(8)
eq("")
T.combat = false
T.run(1.5)
eq("summon")
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, true)
T.run(8)
eq("")
-- Switched off while it waits.
ask("CONFIRM_SUMMON", "CONFIRM_SUMMON", 0, false)
f:Set(false)
T.run(8)
eq("")

-- Resurrections.
f = F("acceptRes")
f:Set(true)
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", "Gil Dman")   -- in the guild, by name
T.run(1)
eq("res")
assert(not popups.RESURRECT_NO_TIMER)
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", "Some Body")
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", SECRET)
T.run(1)
eq("")
group = { { "Priya", "Lee", guid = "p", combat = true } }
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", "Priya Moon")   -- same first name, someone else
T.run(1)
eq("")
ask("RESURRECT_REQUEST", "RESURRECT_NO_TIMER", "Priya Lee")
T.run(3)
eq("")
group[1].combat = false
T.run(1.5)
eq("res")
f:SetOpt("from", "anyone")
T.sick = true
ask("RESURRECT_REQUEST", "RESURRECT", "Spirit Healer")
T.run(2)
eq("")
T.sick = nil
f:Set(false)
group = {}

-- Release.
f = F("bgRelease")
f:Set(true)
T.dead = true
T.fire("PLAYER_DEAD"); T.run(1); eq("")
bg = true
T.fire("PLAYER_DEAD"); T.run(1); eq("release")
T.selfres = { { name = "Soulstone" } }
T.fire("PLAYER_DEAD"); T.run(1); eq("")
f:Set(false)
bg, T.dead, T.selfres = false, false, nil

-- Layers: once, after combat, not when called off.
f = F("layerSwap")
f:Set(true)
T.combat = true
T.fire("SHARD_TRANSFER_IMMINENT"); T.run(3); eq("")
T.combat = false
T.run(2); eq("layer")
T.fire("SHARD_TRANSFER_IMMINENT"); T.fire("SHARD_TRANSFER_CANCELLED"); T.run(3); eq("")
f:Set(false)

-- Duels and invites.
F("declineDuels"):Set(true)
F("declineInvites"):Set(true)
ask("DUEL_REQUESTED", "DUEL_REQUESTED", "Some Body")
eq("noduel")
assert(not popups.DUEL_REQUESTED and said("Declined a duel with Some Body."))
ask("DUEL_REQUESTED", "DUEL_REQUESTED", "Anna Reed")
ask("DUEL_REQUESTED", "DUEL_REQUESTED", SECRET)
eq("")
F("declineDuels"):SetOpt("letKnown", false)
ask("DUEL_REQUESTED", "DUEL_REQUESTED", SECRET)
eq("noduel")
ask("PARTY_INVITE_REQUEST", "PARTY_INVITE", "New Friend", false, false, false, false, false, false, "friend")
eq("")
assert(popups.PARTY_INVITE)
ask("PARTY_INVITE_REQUEST", "PARTY_INVITE", "Some Body", false, false, false, false, false, false, "x")
eq("noinvite")
assert(not popups.PARTY_INVITE and said("Declined an invite from Some Body."))
F("declineDuels"):Set(false)
F("declineInvites"):Set(false)

-- Whispered words.
f = F("whisperInvite")
f:Set(true)
whisper(" INV ", "Some Body"); eq("+Some Body")
whisper("inv please", "Some Body"); whisper(SECRET, "Some Body"); whisper("inv", SECRET); whisper("", "Some Body"); eq("")
f:SetOpt("words", "Raid Me,,")
whisper("raid me", "Some Body"); eq("+Some Body")
whisper("inv", "Some Body"); eq("")
f:SetOpt("words", "inv")
f:SetOpt("friendsOnly", true)
whisper("inv", "Some Body"); eq("")
whisper("inv", "Any One", "guild"); eq("+Any One")
T.fire("CHAT_MSG_BN_WHISPER", "inv", "|Kq1|k", "", "", "", "", 0, 0, "", 0, 1, "", 7); eq("bn70")
f:SetOpt("friendsOnly", false)
group = { { "A", "A" }, { "B", "B" } }
whisper("inv", "Some Body"); eq("")   -- not ours to invite to
leader = true
whisper("inv", "A A"); eq("")         -- already here
whisper("inv", "Some Body"); eq("+Some Body")
group = { { "A", "A" }, { "B", "B" }, { "C", "C" }, { "D", "D" } }
whisper("inv", "Some Body"); eq("")
assert(said("your party is full"))
f:SetOpt("raid", true)
whisper("inv", "Some Body"); eq("raid")
group[5], raid = { "Test", "Er" }, true
T.fire("GROUP_ROSTER_UPDATE"); eq("+Some Body")
f:Set(false)
raid, leader, group = false, false, {}

-- Loot: set once when leading, left alone when changed by hand, put back when switched off.
f = F("freeForAll")
f:Set(true)
group = { { "A", "A" } }
T.fire("GROUP_ROSTER_UPDATE"); T.run(3); eq("")
leader = true
T.fire("PARTY_LEADER_CHANGED"); T.run(3); eq("loot0")
f:Set(false); eq("loot3")
f:Set(true); T.run(3); eq("loot0")
loot = 2
T.fire("PARTY_LOOT_METHOD_CHANGED"); T.run(3); eq("")
f:Set(false); eq("")
f:Set(true); T.run(3); eq("loot0")
raid, group = true, { { "A", "A" }, { "Test", "Er" } }
T.fire("GROUP_ROSTER_UPDATE"); T.run(3); eq("loot2 Test Er")   -- a raid's goes back to master loot
f:SetOpt("raids", true); T.run(3); eq("loot0")
f:Set(false); eq("loot2 Test Er")
raid, leader, group = false, false, {}

-- Buttons.
f = F("groupButtons")
f:Set(true)
local h = ConvrgeGroupButtons
local target, back, disband = h.buttons[1], h.buttons[2], h.buttons[3]
assert(not h:IsShown())
units.target = { "Some", "Body" }
T.fire("PLAYER_TARGET_CHANGED")
assert(h:IsShown() and target:IsShown() and not back:IsShown() and not disband:IsShown())
target:Click(); eq("+Some Body")
for _, t in ipairs({ { "Wolf", npc = true }, { "Bad", "Guy", enemy = true }, { "Test", "Er" }, { SECRET, SECRET } }) do
    units.target = t
    T.fire("PLAYER_TARGET_CHANGED")
    assert(not h:IsShown())
end
units.target = nil
-- A group forms; one leaves long before the end, then it breaks up.
leader = true
group = { { "A", "A" }, { "B", "B" }, { "C", "C" } }
T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
assert(disband:IsShown() and not back:IsShown())
local real, ahead = time, 0
time = function() return real() + ahead end
group = { { "A", "A" }, { "B", "B" } }
T.fire("GROUP_ROSTER_UPDATE")
ahead = 1000
disband:Click()
eq("")
T.popups[#T.popups].data()
eq("-A A,-B B")
group = { { "B", "B" } }
T.fire("GROUP_ROSTER_UPDATE")
group, leader = {}, false
T.fire("GROUP_ROSTER_UPDATE")
T.run(3)
assert(back:IsShown() and not disband:IsShown())
back:Click(); eq("+A A,+B B")
-- A raid: four first, then the raid, then the rest.
raid, leader = true, true
group = { { "Test", "Er" } }
for i = 1, 7 do group[i + 1] = { "P" .. i, "X" } end
ahead = 5000
T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
raid, leader, group = false, false, {}
T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
eq("")
back:Click(); eq("+P1 X,+P2 X,+P3 X,+P4 X")
leader, group = true, { { "P2", "X" } }
T.fire("GROUP_ROSTER_UPDATE"); T.run(3); eq("raid")
raid, group = true, { { "Test", "Er" }, { "P2", "X" } }
T.fire("GROUP_ROSTER_UPDATE"); T.run(3); eq("+P5 X,+P6 X,+P7 X")
assert(back:IsShown(), "those who didn't answer can be asked again")
raid, leader, group = false, false, {}
T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
ahead = 5000 + 4 * 3600
T.fire("PLAYER_TARGET_CHANGED")
assert(not back:IsShown(), "forgotten after a while")
-- Size, direction and the layout preview.
assert(h:GetHeight() == 3 * 24 + 6 and h:GetWidth() == 120)
f:SetOpt("grow", "right"); f:SetOpt("target", false)
assert(h:GetWidth() == 243 and h:GetHeight() == 24)
CF.Layout.Open(); T.run(0.5)
assert(h:IsShown() and not target:IsShown() and back:IsShown() and disband:IsShown())
CF.Layout.Close()
assert(not h:IsShown())
f:Set(false)
group, leader = { { "A", "A" } }, true
T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
assert(not h:IsShown())
eq("")
time = real
CF.Open("qol", "group")
