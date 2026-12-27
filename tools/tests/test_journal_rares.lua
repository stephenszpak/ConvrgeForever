-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Rares: the data, pins, deaths, the call and its button, the list.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, J, Map = CF_NS, CF_NS.Journal, CF_NS.Map
local M = CF.modules.journal
local all = J.AllRares()
assert(#all > 350, "rares " .. #all)
local dungeons = 0
for _, r in ipairs(all) do
    assert(r.npc and r.name ~= "" and r.level >= 1 and r.top >= r.level, r.name)
    assert(r.dungeon or #r.spots > 0, "nowhere: " .. r.name)
    for _, s in ipairs(r.spots) do assert(s[1] >= 0 and s[1] <= 1 and s[2] >= 0 and s[2] <= 1, r.name) end
    if r.dungeon then dungeons = dungeons + 1 end
end
assert(dungeons > 20 and #J.Rares("i189") == 3 and #J.Rares(5) == 0)
local list = J.Rares(1411)
assert(#list == 6 and list[1].level == 9 and list[1].spots[1][1] > 0.4, "Durotar")
local mottle = J.Rare(5826); assert(mottle.name == "Geolord Mottle" and mottle.map == 1411 and mottle.back[2] == 120)

-- Pins
Map.Go = function(map, x, y, name) T.went = { map, x, y, name } end
T.map, T.pos = 1411, { 0.44, 0.47 }
local pins, alert = CF:Feature("journal", "rarePins"), CF:Feature("journal", "rareAlert")
pins:Set(true)
T.OpenMap(1411)
local function Shown()
    local out = {}
    for _, f in ipairs(T.frames) do if f.data and f.data.npc and f:IsShown() and f:GetParent():IsShown() then out[#out + 1] = f end end
    return out
end
local n = #Shown(); assert(n >= 10, "pins " .. n)
for _, p in ipairs(Shown()) do p.OnTip(p, GameTooltip) end
Shown()[1]:Click(); assert(T.went[1] == 1411)

-- A rare turns up
local unit = { id = 5826, name = "Geolord Mottle", level = 9, class = "rare" }
UnitExists = function(u) return u == "player" or u == unit.token end
UnitIsPlayer = function(u) return u == "player" end
UnitName = function(u) if u == "player" then return "Tester" end return unit.name end
UnitGUID = function(u) if u == "player" then return "Player-5-0001" end return unit.id and "Creature-0-1-1-1-" .. unit.id .. "-000" .. (unit.serial or 1) end
UnitLevel = function(u) return u == "player" and 20 or unit.level end
UnitClassification = function(u) return u == unit.token and unit.class or "normal" end
UnitIsDead = function(u) return u == unit.token and unit.dead or false end
UnitPlayerControlled = function() return unit.pet or false end
UnitCanAttack = function() return true end
local calls = {}
CF.Alerts.Show = function(a) calls[#calls + 1] = a end
alert:Set(true)
local function Plate() unit.token = "nameplate1"; T.fire("NAME_PLATE_UNIT_ADDED", "nameplate1") end
Plate()
assert(#calls == 1 and calls[1].text:find("Geolord Mottle, level 9 rare") and calls[1].sound == (UnitFactionGroup("player") == "Horde" and 8174 or 8212), "the other side's horn")
local b = ConvrgeForeverRareButton
assert(b:IsShown() and b:GetAttribute("macrotext") == "/targetexact Geolord Mottle", b:GetAttribute("macrotext"))
Plate(); assert(#calls == 1, "not twice")
T.run(50); assert(not b:IsShown(), "the button goes away")
T.run(601); alert:SetOpt("mark", 8); Plate()
assert(#calls == 2 and b:GetAttribute("macrotext"):find("/tm [exists,nodead,harm] 8", 1, true))
-- In a fight the button is left alone
T.run(700); T.combat = true; Plate(); assert(#calls == 3 and not b:IsShown()); T.combat = false
-- Normal creatures, pets
unit.class = "elite"; T.run(700); Plate(); assert(#calls == 3)
unit.class, unit.pet = "rare", true; Plate(); assert(#calls == 3); unit.pet = nil
-- Hidden name and ID: still said
local id, name = unit.id, unit.name
unit.id, unit.name = nil, nil; Plate(); assert(#calls == 4 and calls[4].text:find("A rare is near")); unit.id, unit.name = id, name

-- It dies as your target
unit.token = "target"; T.fire("PLAYER_TARGET_CHANGED"); T.run(2); assert(not J.Rare(5826).killed)
unit.dead = true; T.run(2)
assert(J.Rare(5826).killed, "dead")
assert(#Shown() == n); pins:SetOpt("killed", "HIDE"); assert(#Shown() < n, "hidden once dead"); pins:SetOpt("killed", "PALE")
local pale; for _, p in ipairs(Shown()) do if p.data.npc == 5826 then pale = p:GetAlpha() < 1 end; p.OnTip(p, GameTooltip) end; assert(pale)
-- Back again an hour later: learned, and with "again" off not called
unit.dead, unit.serial = nil, 2
local server = GetServerTime
GetServerTime = function() return server() + 3600 end
alert:SetOpt("again", false); local before = #calls
T.run(700); Plate(); assert(#calls == before)
assert(M.db.raresBack[5826] >= 3600)
alert:SetOpt("again", true); Plate(); assert(#calls == before + 1)
-- Looted
J.Rare(5826).killed = nil
GetNumLootItems, IsFishingLoot, GetLootSlotLink = function() return 1 end, function() return false end, function() end
GetLootSlotInfo = function() end
GetLootSourceInfo = function() return "Creature-0-1-1-1-5822-0009", 1 end
T.fire("LOOT_OPENED"); assert(J.Rare(5822).killed, "looted")

-- One nobody told us about
unit.id, unit.name, unit.level, unit.class, unit.token = 250123, "New Horror", 30, "rareelite", nil
Plate(); local r = J.Rare(250123)
assert(r and r.learned and r.elite and r.map == 1411 and #J.Rares(1411) == 7, "learned")
unit.name = "Bad~Name"; unit.id = 250124; Plate(); assert(not J.Rare(250124))

-- Dungeons
IsInInstance = function() return true, "party" end
unit.id, unit.name = 3872, "Deathsworn Captain"; before = #calls; Plate()
assert(#calls == before + 1 and calls[#calls].sound == nil, "silent in there")
alert:SetOpt("dungeons", false); T.run(700); Plate(); assert(#calls == before + 1)
IsInInstance = function() return false, "none" end

-- The list
SlashCmdList.CONVRGEFOREVER("rares")
local w = ConvrgeForeverRares
assert(w:IsShown() and #w.list.data == 7)
w.list.data[1].tip(GameTooltip); w.list.data[1].onClick(); assert(T.went[4])
w.box:SetText("shadowfang"); w:Refresh(); assert(#w.list.data == 1, #w.list.data); w.list.data[1].onClick()
for _, o in ipairs(alert.options) do if o.kind == "button" then o.click(alert) end end
alert:Set(false); pins:Set(false); T.run(2); assert(#Shown() == 0)
