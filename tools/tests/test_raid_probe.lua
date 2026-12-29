-- before: ConvrgeForeverDB = { modules = { raid = true, hud = false, qol = false, ui = false, progress = false, loot = false, bars = false, map = false, training = false, crafts = false, market = false, best = false, bags = false, journal = false, turnin = false, stash = false, gold = false, lfg = false, bg = false, gear = false, consumes = false, played = false, carrot = false, class = false, fishing = false } }
-- The fight probe with every other module off: a night of fights where the client hides things, with names of players
-- everywhere they could come from. None may reach the text, nothing hidden may be saved, nothing may throw.
local CF = CF_NS

-- As strict as the client: a hidden value can't be looked into, joined, compared or calculated with.
local mt = getmetatable(SECRET)
for _, op in ipairs({ "__index", "__newindex", "__concat", "__lt", "__le", "__add", "__sub", "__mul", "__div", "__unm", "__call" }) do
    mt[op] = function() error("attempt to use a secret value") end
end

---------------------------------------------------------------------------
-- A raid: me, two others, a boss, one add
---------------------------------------------------------------------------
local NAMES = { "Testername", "Bloodmoon", "Healbert", "Stormwind", "Tankella", "Ironhand", "Enemina" }
local who = { player = { "Testername", "Bloodmoon", "Player-1-A" }, raid1 = { "Healbert", "Stormwind", "Player-1-B" },
    raid2 = { "Testername", "Bloodmoon", "Player-1-A" }, raid3 = { "Tankella", "Ironhand", "Player-1-C" } }
local enemies = { boss1 = true, target = true, nameplate1 = true }
local hide, inst, going = false, { "Durotar", "none", 1 }, false
RegionalUniqueNamesEnabled = function() return true end
UnitName = function(u) local w = who[u]; if w then return w[1], w[2] end; if u == "boss1target" then return SECRET end; if enemies[u] then return hide and SECRET or "Enemina" end end
UnitGUID = function(u) local w = who[u]; return w and w[3] or enemies[u] and SECRET or nil end
UnitExists = function(u) return who[u] ~= nil and (u == "player" or inst[2] ~= "none") or inst[2] ~= "none" and enemies[u] or false end
UnitCanAttack = function(_, u) return enemies[u] or false end
IsInRaid = function() return inst[2] == "raid" end
IsInGroup = function() return inst[2] ~= "none" end
GetInstanceInfo = function() return inst[1], inst[2], 1, "", 25, 0, false, inst[3], 3 end
UnitFullName = function() return "Testername", "Bloodmoon" end
GetUnitName = function() return "Testername Bloodmoon" end
UnitCreatureID = function() return hide and SECRET or 17767 end
UnitCastingInfo = function(u) if u == "boss1" then return SECRET, SECRET, SECRET, SECRET, SECRET, false, SECRET, SECRET, SECRET, 7, 0 end end
UnitChannelInfo = function() end
UnitPower = function() return SECRET end
UnitPowerMax = function() return SECRET end
UnitThreatSituation = function(u) return u == "player" and 3 or SECRET end
UnitDetailedThreatSituation = function() error("bad unit 'Tankella'") end
UnitIsUnit = function() return SECRET end
UnitTokenFromGUID = function() return "raid3" end
UnitClassFromGUID = function() return SECRET, SECRET end
UnitNameFromGUID = function() return SECRET end
local duration = { HasSecretValues = function() return true end, GetRemainingDuration = function() return SECRET end }
UnitCastingDuration = function() return duration end
C_UnitAuras.GetUnitAuraInstanceIDs = function(_, filter) return filter:find("CROWD") and {} or { hide and SECRET or 5 } end
C_UnitAuras.GetAuraDataByAuraInstanceID = function() return { spellId = SECRET, name = SECRET, icon = SECRET, applications = 0, sourceUnit = "raid3" } end
C_UnitAuras.GetAuraDuration = function() return duration end
C_Spell.GetSpellCooldown = function() return { startTime = SECRET, duration = SECRET, isActive = true, isOnGCD = false } end
C_Secrets = { HasSecretRestrictions = function() return true end, ShouldAurasBeSecret = function() return hide end,
    GetSpellCastSecrecy = function() return 2 end, GetSpellAuraSecrecy = function() return 0 end, GetSpellCooldownSecrecy = function() return SECRET end }
C_InstanceEncounter = { IsEncounterInProgress = function() return going end }
C_RestrictedActions = { GetAddOnRestrictionState = function(t) return t == 4 and 2 or 0 end }
C_EncounterTimeline = { IsFeatureAvailable = function() return true end, GetEventInfo = function(id) return { id = id, duration = 30, source = 0, spellName = SECRET } end,
    GetEventState = function() return 2 end }
T.whispers = {}
C_ChatInfo.SendAddonMessage = function(prefix, text, channel, target)
    if T.locked then return 11 end
    T.whispers[#T.whispers + 1] = { prefix, text, channel, target }
    if channel == "WHISPER" and target == "Testername Bloodmoon" then T.fire("CHAT_MSG_ADDON", prefix, text, channel, "Testername Bloodmoon") end
    return 0
end
local barFn
DBM = { RegisterCallback = function(_, e, fn) if e == "DBM_TimerStart" then barFn = fn end end, UnregisterCallback = function(_, e) if e == "DBM_TimerStart" then barFn = nil end end }

T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)
T.run(3)
local f = CF:Feature("raid", "fightProbe")
local P = CF.Raid.Probe
local db = ConvrgeForeverDB.raid

local function Heard(event)
    local n = 0
    for _, frame in ipairs(T.frames) do if frame._events[event] then n = n + 1 end end
    return n
end
local function Clean(where, v, seen)
    seen = seen or {}
    if v == nil or seen[v] then return end
    assert(not issecretvalue(v), "something hidden was saved in " .. where)
    if type(v) == "string" then for _, n in ipairs(NAMES) do assert(not v:find(n, 1, true), n .. " in " .. where .. ": " .. v:sub(1, 200)) end end
    if type(v) == "table" then
        seen[v] = true
        for k, x in pairs(v) do Clean(where, k, seen); Clean(where .. "/" .. tostring(k), x, seen) end
    end
    assert(type(v) ~= "function" and type(v) ~= "userdata", "a " .. type(v) .. " was saved in " .. where)
end
local function Go(name, kind, id) inst = { name, kind, id }; T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(3) end
local function Combat(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED") end

assert(not f.active and Heard("UNIT_AURA") == 0 and not db.probe, "nothing while it's off")
f:Set(true)
T.run(4)
assert(f.active and Heard("UNIT_AURA") == 0 and Heard("ENCOUNTER_START") >= 1, "waiting: only a few events")

---------------------------------------------------------------------------
-- Walking in, then a boss
---------------------------------------------------------------------------
Go("Hyjal Summit", "raid", 534)
assert(P.Recording() and P.Recording().kind == "out")
T.run(12)
assert(not P.Recording() and #db.probe.recs == 1 and db.probe.recs[1].kind == "out")
assert(#T.whispers > 0, "tested messages to myself")
for _, w in ipairs(T.whispers) do assert(w[3] == "WHISPER", "the group channel is only tested when switched on") end
Go("Hyjal Summit", "raid", 534)
assert(not P.Recording(), "one look per visit")

local function Boss()
    T.fire("UNIT_SPELLCAST_START", "boss1", SECRET, SECRET, 3)
    T.fire("UNIT_SPELLCAST_START", "boss1", "Cast-1", 31249, 3)
    T.fire("UNIT_SPELLCAST_START", SECRET, SECRET, SECRET, 3)
    T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-2", 6552, 4)
    T.fire("UNIT_SPELLCAST_SUCCEEDED", "raid2", "Cast-2", 6552, 4)
    T.fire("UNIT_SPELLCAST_SUCCEEDED", "raid3", SECRET, 10060, 4)
    T.fire("UNIT_SPELLCAST_SENT", "player", "Tankella", "Cast-2", 10060)
    T.fire("UNIT_SPELLCAST_INTERRUPTED", "target", SECRET, SECRET, SECRET, 3)
    T.fire("UNIT_SPELLCAST_INTERRUPTED", "boss1", SECRET, SECRET, SECRET, 3)
    T.fire("UNIT_AURA", "raid3", { isFullUpdate = false, addedAuras = { { name = SECRET, spellId = SECRET, sourceUnit = "raid1", auraInstanceID = 3 } } })
    T.fire("UNIT_AURA", "boss1", SECRET)
    T.fire("UNIT_AURA", SECRET, SECRET)
    T.fire("CHAT_MSG_MONSTER_YELL", "Die, Tankella!", "Enemina")
    T.fire("CHAT_MSG_RAID_BOSS_EMOTE", SECRET, SECRET)
    T.fire("COMBAT_LOG_MESSAGE", "Healbert heals Tankella")
    T.fire("CHAT_MSG_ADDON", "D5", "Healbert", "RAID", "Healbert Stormwind")
    T.fire("CHAT_MSG_ADDON", SECRET, SECRET, SECRET, SECRET)
    T.fire("READY_CHECK", "Healbert", 30)
    T.fire("START_PLAYER_COUNTDOWN", "Player-1-B", 10, 10, true, "Healbert")
    T.fire("ENCOUNTER_TIMELINE_EVENT_ADDED", { id = 9, source = 0, duration = 25.04, spellName = SECRET, spellID = SECRET, iconFileID = SECRET, severity = SECRET })
    T.fire("ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED", 9)
    T.fire("ENCOUNTER_WARNING", { text = SECRET, targetName = SECRET, duration = 3, severity = 2, isDeadly = SECRET })
    T.fire("ADDON_RESTRICTION_STATE_CHANGED", 1, 2)
    T.fire("ADDON_ACTION_BLOCKED", "ConvrgeForever", "UNKNOWN()")
    barFn("DBM_TimerStart", "Timer1", "Boom on Tankella", 12, 1, "cd", 31249)
end
Combat(true)
assert(P.Recording().kind == "fight")
hide, going, T.locked = true, true, true
T.fire("ENCOUNTER_START", 618, "Rage Winterchill", 176, 25)
assert(P.Recording().kind == "boss" and Heard("UNIT_AURA") == 1 and barFn, "the boss takes over from the fight")
T.run(10); Boss(); T.run(40); Boss()
Clean("the open record", db.probe.open)

T.fire("ENCOUNTER_END", 618, "Rage Winterchill", 176, 25, 1, { { creatureID = 17767, creatureName = "Enemina", remainingHealthPercent = 0 } })
T.fire("BOSS_KILL", 618, "Rage Winterchill")
hide, going, T.locked = false, false, false
Combat(false)
assert(not P.Recording() and not db.probe.open and Heard("UNIT_AURA") == 0 and not barFn, "over: it listens to nothing")
local e = db.probe.recs[#db.probe.recs]
assert(e.kind == "boss" and e.id == 618 and e.ok == 1 and e.length > 45)
local function Has(s) assert(e.text:find(s, 1, true), "not in the text: " .. s .. "\n" .. e.text) end
Has("boss x4 [guid v2h2, spell v2h2, bar v]")
Has("hidden x2 [guid h, spell h, bar v]")
Has("I boss: 31249x2")
Has("I me: 6552x2")
Has("I group: 10060x2")
Has("K x2: by h, class h, name h, unit v; I did x2, by group x2, several did x2")
Has("+25s0v-1>")
Has("to myself 11 x")
Has("threat.mate h")
Has("cast.name>text")
Has("! the game blocked: UNKNOWN() x2")
Has("I creatures: 17767")
assert(not e.text:find("cast.done: me x4", 1, true), "my own raid token isn't somebody else")
assert(#e.text < 15000, "too long: " .. #e.text)

---------------------------------------------------------------------------
-- A real reload: saved data with an open record
---------------------------------------------------------------------------
local function Open(kind, id) return { kind = kind, id = id, name = "Anetheron", t0 = 1, wall = time() - 100, last = 60, zone = "Hyjal Summit", inst = 534, states = {},
    ev = {}, sm = {}, looks = {}, yn = {}, draw = {}, ids = {}, filtered = {}, bad = {}, blocked = {}, creatures = {}, kick = { sm = {} }, comm = {},
    timeline = {}, timelineAsk = {}, warning = {}, tl = {}, warn = {}, casts = {}, yells = {}, bars = {}, res = {}, lock = {} } end
db.probe.open, going = Open("boss", 619), true
Go("Hyjal Summit", "raid", 534)
assert(P.Recording() and P.Recording().id == 619 and P.Recording().reloads == 1, "goes on after a reload")
T.fire("ENCOUNTER_START", 619, "Anetheron", 176, 25)
assert(P.Recording().reloads == 1, "told again after a reload: the same fight")
going = false
T.run(40)
assert(not P.Recording(), "a boss whose end was never told ends by itself")
assert(db.probe.recs[#db.probe.recs].length > 100)
db.probe.open = Open("boss", 620)
Go("Hyjal Summit", "raid", 534)
e = db.probe.recs[#db.probe.recs]
assert(not P.Recording() and not db.probe.open and e.id == 620 and e.length == 60 and e.text:find("cut off", 1, true), "over in the meantime")
db.probe.open = "broken"
Go("Hyjal Summit", "raid", 534)
assert(not db.probe.open)

---------------------------------------------------------------------------
-- Fights without a boss, someone leaving, the group channel, a battleground
---------------------------------------------------------------------------
Go("The Barrow Deeps", "party", 999); T.run(12)
local n = #db.probe.recs
Combat(true); T.run(5); Combat(false)
assert(#db.probe.recs == n, "short fights aren't kept")
for i = 1, 5 do
    Combat(true); T.run(14 + i * 4)
    who.raid1 = nil; T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
    Combat(false)
end
local fights = 0
for _, x in ipairs(db.probe.recs) do if x.kind == "fight" then fights = fights + 1 end end
assert(fights == 3, "a few per visit, not " .. fights)

f:SetOpt("groupTest", true)
who.party1 = { "Healbert", "Stormwind", "Player-1-B" }
T.whispers = {}
Combat(true); T.run(20); Combat(false)
local toGroup
for _, w in ipairs(T.whispers) do if w[3] == "PARTY" then toGroup = true end end
assert(toGroup, "to the group when switched on")

Go("Warsong Gulch", "pvp", 489)
assert(P.Recording().kind == "bg")
Combat(true); T.run(30); Combat(false)
assert(P.Recording(), "one record per match")
T.fire("PVP_MATCH_COMPLETE", 0, 900)
assert(not P.Recording() and db.probe.recs[#db.probe.recs].kind == "bg")
Go("Durotar", "none", 1)
assert(not P.Recording())

---------------------------------------------------------------------------
-- What's kept, and copying it
---------------------------------------------------------------------------
Clean("the saved recordings", db.probe)
local text, left = P.Copy()
assert(text:find("^CFPROBE1\n") and left == 0, "all of it in one go")
Clean("the text to copy", text)
assert(text:find("S spells as cast, aura, cooldown", 1, true) and text:find("== 1 ENTERED", 1, true))
assert(P.Copy() == nil, "nothing new the second time")
assert(P.Copy(true) == text, "all again")
for i = 1, 60 do
    local r = Open("boss", 700 + i)
    r.bad.long = { 1, ("x"):rep(6000) }
    P.Keep(r)
end
local size = 0
for _, x in ipairs(db.probe.recs) do size = size + #x.text end
assert(#db.probe.recs <= 40 and size <= 300000 and db.probe.recs[1].id > 701, "the oldest go")
db.probe.copied = 0
local parts, seen = 0, 0
repeat
    text, left = P.Copy()
    parts = parts + 1
    for _ in text:gmatch("\n== ") do seen = seen + 1 end
until left == 0
assert(parts > 1 and seen == #db.probe.recs, "long ones in parts, none missing")

CF.Open("raid", "probe"); CF.Open("raid", "probeLog"); T.run(1)
SlashCmdList = SlashCmdList or {}
CF.modules.raid:slash("probe copy"); CF.modules.raid:slash("probe test"); T.run(30); CF.modules.raid:slash("probe")
assert(db.probe.recs[#db.probe.recs].kind == "test")
P.Clear()
assert(#db.probe.recs == 0 and P.Copy() == nil)

-- A client with next to none of it
UnitCastingInfo, UnitTokenFromGUID, UnitClassFromGUID, UnitCanAttack, C_UnitAuras, C_Spell, C_Secrets, C_EncounterTimeline, C_InstanceEncounter, C_RestrictedActions, C_ChatInfo =
    nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil
inst = { "Onyxia's Lair", "raid", 249 }
T.fire("ENCOUNTER_START", 1084, "Onyxia", 9, 40)
T.run(6); Combat(true); T.fire("UNIT_SPELLCAST_INTERRUPTED", "boss1", SECRET, SECRET, SECRET); T.run(6)
f:Set(false)
assert(not P.Recording() and Heard("UNIT_AURA") == 0 and #db.probe.recs == 1, "switched off mid-fight: kept, and quiet")
assert(#CF.log == 0, "errors were logged: " .. (CF.log[1] and CF.log[1].text or ""))
assert(not P.broken, P.broken)
