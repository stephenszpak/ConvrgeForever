-- before: ConvrgeForeverDB = { modules = { bg = true, stash = false, gold = false, lfg = false, gear = false, consumes = false, played = false, carrot = false, controller = false, fishing = false, turnin = false } }
-- Nearby enemies and kill on sight, with every other module off.
local CF = CF_NS
local index = getmetatable(UIParent).__index
local real                 -- the list's own frames, once made
getmetatable(UIParent).__index = function(t, k)
    if real and T.combat and (k == "Show" or k == "Hide" or k == "SetShown" or k == "SetSize" or k == "SetPoint" or k == "ClearAllPoints")
        and (t == real or tostring(rawget(t, "_name")):find("^ConvrgeForeverNearby")) then
        error(k .. " on a protected frame in combat")
    end
    return index(t, k)
end
local units = {}           -- unit -> { name, surname, class, level, side, npc }
UnitExists = function(u) return units[u] ~= nil or u == "player" end
UnitIsPlayer = function(u) return units[u] ~= nil and not units[u].npc end
UnitName = function(u) if u == "player" then return "Tester", "Stone" end local x = units[u]; if x then return x[1], x[2] end end
UnitClass = function(u) if u == "player" then return "Shaman", "SHAMAN", 7 end local x = units[u]; if x then return "x", x[3], 1 end end
UnitLevel = function(u) return units[u] and units[u][4] or 60 end
UnitGUID = function(u) if u == "player" then return "Player-70-0000ABCD" end return units[u] and units[u].guid end
UnitFactionGroup = function(u) return units[u] and units[u].side or u == "player" and "Horde" or units[u] and "Alliance" or nil end
GetGuildInfo = function(u) return units[u] and units[u].guild end
RegionalUniqueNamesEnabled = function() return true end
RAID_CLASS_COLORS = RAID_CLASS_COLORS or { ROGUE = { r = 1, g = 1, b = 0.4 } }
GetRealZoneText = function() return "Ashenvale" end
SOUNDKIT = SOUNDKIT or {}; SOUNDKIT.MAP_PING, SOUNDKIT.RAID_WARNING = 11, 12
local plates = true
C_CVar = C_CVar or {}; C_CVar.GetCVarBool = function(n) if n == "nameplateShowEnemies" then return plates end end
local kind, rest = "none", false
IsInInstance = function() return kind ~= "none", kind end
IsResting = function() return rest end
local said = {}
local oldPrint = CF.Print; CF.Print = function(m, tag) said[#said + 1] = m end
local shown = {}
local Show = CF.Alerts.Show; CF.Alerts.Show = function(a) shown[#shown + 1] = a; return Show(a) end
local function Plate(i, x) units["nameplate" .. i] = x; T.fire("NAME_PLATE_UNIT_ADDED", "nameplate" .. i) end
local function Gone(i) T.fire("NAME_PLATE_UNIT_REMOVED", "nameplate" .. i); units["nameplate" .. i] = nil end

T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(1)
local E, K = CF.BG.Enemies, CF.BG.Kos
local n, k = CF:Feature("bg", "nearbyEnemies"), CF:Feature("bg", "killOnSight")
Plate(1, { "Anna", "Reed", "ROGUE", 60 })
assert(not next(E.People()) and not ConvrgeForeverNearby1, "off does nothing")
Gone(1)

n:Set(true); T.run(1)
local function Row(i) return _G["ConvrgeForeverNearby" .. i] end
real = Row(1):GetParent()
local function Target(i) return Row(i):IsShown() and Row(i):GetAttribute("macrotext") or nil end
assert(not Row(1):IsShown() and #shown == 0)

---------------------------------------------------------------------------
-- Who counts, and what they're called
---------------------------------------------------------------------------
Plate(1, { "Anna", "Reed", "ROGUE", 60 })
Plate(2, { "Friend", "Ly", "ROGUE", 60, side = "Horde" })
Plate(3, { "Wolf", nil, "WARRIOR", 60, npc = true })
Plate(4, { SECRET, SECRET, SECRET, 60 })
Plate(5, { "Unknown", nil, nil, 0 })
T.fire("NAME_PLATE_UNIT_ADDED", SECRET); T.fire("NAME_PLATE_UNIT_REMOVED", SECRET); T.fire("UNIT_TARGET", SECRET)
T.run(0.5)
assert(E.People()["anna reed"] and not E.People()["friend ly"] and not E.People()["unknown"])
assert(Target(1) == "/targetexact Anna Reed" and Row(1):GetAttribute("useOnKeyDown") == false and not Target(2))
assert(#shown == 1 and shown[1].text:find("Anna Reed, 60 Rogue") and shown[1].sound == 11)
units.nameplate5 = { "Bert", "Moss", "MAGE", -1 }        -- the name came later
T.run(1.5); assert(E.People()["bert moss"])
-- Sides can't be read: nobody is called an enemy
Plate(6, { "Nemo", "Fog", "MAGE", 60, side = SECRET }); T.run(0.5); assert(not E.People()["nemo fog"]); Gone(6)

-- Seen through the mouse, the focus and the group too
units.mouseover = { "Cole", "Ash", "MAGE", 20 }; T.fire("UPDATE_MOUSEOVER_UNIT")
units.party1target = { "Dina", "Oak", "MAGE", 30 }; T.fire("UNIT_TARGET", "party1"); T.fire("UNIT_TARGET", "nameplate1")
T.run(0.5)
assert(E.People()["cole ash"].n == 0 and E.People()["dina oak"] and E.People()["anna reed"].n == 1)
-- The rest of the alerts came as one, 10 seconds after the first
assert(#shown == 1); T.run(10)
assert(#shown == 2 and shown[2].text:find("^3 enemies: Bert Moss and 2 more"), shown[2] and shown[2].text)

-- Forgotten when they're gone long enough; who's in sight stays
T.run(60)
assert(not E.People()["cole ash"] and E.People()["anna reed"] and E.People()["bert moss"])
Gone(1); T.run(5)
assert(E.People()["anna reed"].n == 0 and Target(1) == "/targetexact Bert Moss" and Target(2) == "/targetexact Anna Reed")
-- Back soon: no news. Back after a long time: news
Plate(1, { "Anna", "Reed", "ROGUE", 60 }); T.run(12); assert(#shown == 2)
Gone(1); T.run(400); Plate(1, { "Anna", "Reed", "ROGUE", 60 }); T.run(1); assert(#shown == 3)

---------------------------------------------------------------------------
-- In combat: rows with a button keep their player, newcomers wait below
---------------------------------------------------------------------------
local first, second = Target(1), Target(2)
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
Plate(7, { "Zed", "Hill", "PRIEST", 60 }); T.run(1)
Gone(1); Gone(5); T.run(90)              -- long gone, still theirs
assert(Target(1) == first and Target(2) == second and not Row(3):IsShown())
assert(E.People()["anna reed"] and E.People()["bert moss"] and E.People()["zed hill"].slot == 3)
Plate(8, { "Yara", "Lake", "PRIEST", 60 }); T.run(1); assert(E.People()["yara lake"].slot == 3 and E.People()["zed hill"].slot == 4)
n:SetOpt("rows", 12); T.run(1)           -- waits for the end
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1.5)
assert(not E.People()["anna reed"] and Target(1) == "/targetexact Yara Lake" and Target(2) == "/targetexact Zed Hill" and not Target(3))
assert(Row(12))

-- With the mouse on the list rows stay too, and a newcomer comes below with a button
local over = getmetatable(UIParent).__index
local mouse = true
getmetatable(UIParent).__index = function(t, key) if key == "IsMouseOver" then return function() return mouse end end return over(t, key) end
Plate(9, { "Xen", "Bay", "PRIEST", 60 }); T.run(1)
assert(Target(1) == "/targetexact Yara Lake" and Target(3) == "/targetexact Xen Bay")
mouse = false; T.run(1.5); assert(Target(1) == "/targetexact Xen Bay")

---------------------------------------------------------------------------
-- Alerts by level, and where it's quiet
---------------------------------------------------------------------------
T.run(12); local had = #shown
n:SetOpt("who", "skull"); Plate(10, { "Low", "One", "MAGE", 10 }); T.run(12); assert(#shown == had)
Plate(11, { "Big", "One", "MAGE", -1 }); T.run(12); assert(#shown == had + 1 and shown[#shown].text:find("%?%?"))
n:SetOpt("who", "level"); n:SetOpt("least", 40); Plate(12, { "Mid", "One", "MAGE", 39 }); Plate(13, { "Mid", "Two", "MAGE", 40 })
T.run(12); assert(#shown == had + 2 and shown[#shown].text:find("Mid Two"))
n:SetOpt("who", "any")
rest = true; T.fire("PLAYER_UPDATE_RESTING"); T.run(1)
assert(not next(E.People()) and not Row(1):IsShown())
T.fire("NAME_PLATE_UNIT_ADDED", "nameplate10"); assert(not next(E.People()), "not listening here")
rest = false; T.fire("PLAYER_UPDATE_RESTING"); T.run(1); assert(E.People()["big one"] and Row(1):IsShown(), "looks around at once")
kind = "party"; T.fire("PLAYER_ENTERING_WORLD"); T.run(1); assert(not next(E.People()))
kind = "pvp"; T.fire("PLAYER_ENTERING_WORLD"); T.run(1); assert(not next(E.People()))
kind = "none"; T.fire("PLAYER_ENTERING_WORLD"); T.run(12)
for i = 1, 13 do Gone(i) end
T.run(70); assert(not next(E.People()))

-- A crowd: a hundred names, few alerts, and the same tables again
had = #shown
for round = 1, 3 do
    for i = 1, 40 do Plate(i, { "Raid" .. string.char(64 + round) .. string.char(96 + (i - 1) % 26 + 1) .. (i > 26 and "x" or ""), "Er", "MAGE", 60 }) end
    T.run(1)
    for i = 1, 40 do Gone(i) end
end
assert(#shown == had + 1, #shown - had)
T.run(100)
assert(not next(E.People()))

---------------------------------------------------------------------------
-- Kill on sight
---------------------------------------------------------------------------
local e, why = K.Add("  Gor   Fell ")
assert(e and e.name == "Gor Fell" and ConvrgeForeverDB.bg.kos["gor fell"] == e, why)
assert(not K.Add("gor fell") and not K.Add("x") and not K.Add("a1b") and not K.Add("tester stone") and not K.Add(nil))
assert(select(2, K.AddTarget()):find("Target a player"))
K.SetNote("gor fell", "Camps |cffthe road"); assert(e.note == "Camps cffthe road")
had = #shown
-- Off: nobody is looked for
T.run(400)
Plate(1, { "Gor", "Fell", "WARRIOR", 60, guid = "Player-1-A" }); T.run(12)
assert(#shown == had + 1 and shown[#shown].key == "bg.nearby" and not e.seen)
Gone(1); T.run(70)
-- On, with the list of nearby enemies off: the same watcher
n:Set(false); k:Set(true); T.run(400)
Plate(1, { "Gor", "Fell", "WARRIOR", 60, guid = "Player-1-A" })
assert(#shown == had + 2 and shown[#shown].text == "Kill on sight: Gor Fell, 60 Warrior" and said[#said]:find("in Ashenvale. Camps cffthe road") and shown[#shown].sound == 12)
assert(e.seen and e.zone == "Ashenvale" and e.guid == "Player-1-A" and e.class == "WARRIOR")
Plate(2, { "Other", "One", "MAGE", 60 }); T.run(12); assert(#shown == had + 2 and not Row(1):IsShown())
-- Their own side counts too: it's your list
K.Add("Traitor Bee"); Plate(3, { "Traitor", "Bee", "MAGE", 60, side = "Horde" }); assert(#shown == had + 3)
-- Renamed: known by GUID
Gone(1); T.run(400); Plate(1, { "Gora", "Fell", "WARRIOR", 60, guid = "Player-1-A" })
assert(K.Get("Gora Fell") == e and e.was == "Gor Fell" and not K.Get("gor fell") and #shown == had + 4)
-- Hidden in combat: no name, no alert, no error
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
Plate(4, { SECRET, SECRET, SECRET, 60, guid = SECRET }); Plate(5, { "Traitor", SECRET, "MAGE", 60 }); T.run(2)
assert(#shown == had + 4)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")

-- Both on: a sign on the row, the plus on others' rows, and no second alert for the same player
n:Set(true); T.run(1)
local people = E.People()
assert(people["gora fell"].kos and people["gora fell"].slot == 1 and not people["other one"].kos)
units.target = units.nameplate2; T.fire("PLAYER_TARGET_CHANGED")
assert(people["other one"].n == 2)
had = #shown
assert(K.AddTarget().class == "MAGE" and people["other one"].kos); T.run(12); assert(#shown == had, "you know that one is here")
CF.BG.commands.kos("Tall Tim"); assert(K.Get("tall tim") and said[#said]:find("Tall Tim"))
CF.BG.commands.kos("target"); assert(said[#said]:find("already"))
K.Remove("other one"); assert(not people["other one"].kos and not K.Get("other one"))

-- A reload in a fight: the list of names is there, the frame comes after it
assert(K.Count() == 3)
n:Set(false); k:Set(false); assert(not next(E.People()))
T.combat = true; n:Set(true); k:Set(true); T.run(1)
Plate(9, { "Late", "Lee", "MAGE", 60 }); T.run(1); assert(E.People()["late lee"])
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(Row(1):IsShown())

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
k:Set(false)
CF.Open("bg", "kos"); T.run(0.5)
local list
for _, f in ipairs(T.frames) do if f.data and f:IsVisible() and f.data[1] and f.data[1].title and f.data[1].title:find("Gora") then list = f end end
assert(list and #list.data == 3 and list.data[1].sub:find("Was Gor Fell") and list.data[1].value == "Ashenvale")
local page = list:GetParent()
assert(page.status:GetText():find("switched off") and not page.note:IsShown())
list.data[1].onClick(); assert(page.note:IsShown() and page.note:GetText() == e.note)
page.note:SetText("Mean"); page.save:Click(); assert(e.note == "Mean")
page.name:SetText("Solo"); page.add:Click(); assert(K.Get("solo") and page.status:GetText():find("surname"))
page.name:SetText("7"); page.add:Click(); assert(page.status:GetText():find("isn't a character"))
page.target:Click(); assert(page.status:GetText():find("on the list") or page.status:GetText():find("added"))
for _, x in ipairs(K.List()) do K.Remove(x.key) end
assert(#list.data == 0 and list.empty:IsShown() and not page.note:IsShown())
plates = false; k:Set(true); assert(said[#said]:find("nameplates are off")); CF.RefreshCurrent(); assert(page.status:GetText():find("nameplates are off"))
n:Set(false); k:Set(false)
CF.Print = oldPrint
assert(#CF.log == 0, CF.log[1] and CF.log[1].text)
