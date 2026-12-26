-- before: ConvrgeForeverDB = { modules = { map = true } }
-- What's near you: names, skills, colors, the label and the game settings lent for it.
local cvars = { softTargetInteract = "1", SoftTargetIconInteract = "1", SoftTargetIconGameObject = "0", SoftTargetLowPriorityIcons = "0",
    SoftTargetInteractRange = "10", Outline = "2" }            -- no SoftTargetInteractArc on this client
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) assert(cvars[k] and not T.combat, "set " .. k); cvars[k] = tostring(v) end
GetProfessions = function() return 1, 2, nil, 3 end
GetProfessionInfo = function(i)
    if i == 1 then return "Herbalism", 1, 100, 150, 1, 1, 182, 0 elseif i == 2 then return "Mining", 1, 60, 75, 1, 1, 186, 5 end
    return "Fishing", 1, 10, 75, 1, 1, 356, 0
end
local there
UnitExists = function(u) return u == "softinteract" and there ~= nil end
UnitIsGameObject = function(u) return u == "softinteract" and there.npc == nil end
UnitGUID = function(u) return u == "softinteract" and there.guid or "Player-70-0000ABCD" end
local name = UnitName
UnitName = function(u) if u == "softinteract" then return there.name end return name(u) end
C_QuestLog.UnitIsRelatedToActiveQuest = function() return there.quest or false end
Enum.TooltipDataLineType = { QuestTitle = 17, QuestObjective = 8 }
C_TooltipInfo.GetUnit = function() return { lines = { { type = 2, leftText = "x" }, { type = 17, leftText = "Milly's Harvest" }, { type = 8, leftText = " 2/8 " } } } end

local CF = CF_NS
local N, O = CF.Map.Nodes, CF.Map.Objects

-- What a zone has, before any feature is on
local zone = N.Zone(1411)
assert(#zone > 3 and N.Zone(1411)[1] == zone[1], "zone list")
local last, had = 0, {}
for _, n in ipairs(zone) do
    assert(type(n.name) == "string" and (n.kind == "herb" or n.kind == "ore") and n.skill >= 1)
    had[n.name] = true
end
assert(had["Copper Vein"] and had.Peacebloom and not had["Black Lotus"], "Durotar")
for _, s in ipairs(N.Spots(1411)) do
    local x, y = CF.Map.ToMap(1411, s[1], s[2], s[3])
    assert(x >= 0 and x <= 1 and y >= 0 and y <= 1, "outside the map")
end
-- The ground of a neighbor isn't this zone's
local all = #N.Spots(1413)
C_Map.GetMapInfoAtPosition = function() return { mapID = 1411 } end
T.rects[1414] = { 1, 12800, 17066.6, 24533.2, 36799.8 }
N.Spots(1); assert(all > 100 and #N.Spots(1413) == all, "kept")
assert(#N.Spots(99) == 0 and #N.Spots(1414) == 0, "unknown map, continent")
C_Map.GetMapInfoAtPosition = nil

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(2)
assert(cvars.softTargetInteract == "1", "nothing touched while off")
assert(N.Get("Briarthorn").skill == 70 and N.ByID(1731).name == "Copper Vein" and not N.Get("Mailbox"))
local function Color(n, r, g) local a, b = N.Color(N.Get(n)); assert(a == r and b == g, n .. " color") end
Color("Briarthorn", 1, 1); Color("Bruiseweed", 1, 0.5); Color("Peacebloom", 0.25, 0.75); Color("Kingsblood", 1, 0.13)
Color("Tin Vein", 1, 0.5)                                       -- 60 and 5 from gear is enough
assert(N.Mine(N.Get("Kingsblood")) and not N.Mine(N.Get("Kingsblood"), true) and N.Mine(N.Get("Solid Chest"), true))

local f = CF:Feature("map", "highlight")
f:Set(true); T.run(0.5)
assert(cvars.softTargetInteract == "3" and cvars.SoftTargetInteractRange == "30" and cvars.SoftTargetIconGameObject == "1")
assert(cvars.Outline == "2" and CF.db.map.cvars.objects.softTargetInteract == "1", "the player's are kept")
local function See(w) there = w; T.fire("PLAYER_SOFT_INTERACT_CHANGED", SECRET, SECRET); return CF.Map.Objects.Now() end
local function Card()
    for _, x in ipairs(T.frames) do if x.lines and x.icon and x._parent == UIParent then return x end end
end
See({ guid = "GameObject-0-1-1-1-1621-AB", name = "Briarthorn" })
local card = assert(Card(), "no label")
assert(card:IsShown() and card.lines[1]:GetText() == "Briarthorn" and card.lines[2]:GetText() == "Herbalism 70" and not card.lines[3]:IsShown())
See({ guid = "GameObject-0-1-1-1-35591-AB", name = "Fishing Bobber" }); assert(not card:IsShown(), "your own bobber")
See({ guid = "GameObject-0-1-1-1-999-AB", name = "Bench" }); assert(not card:IsShown(), "just a bench")
See({ guid = "GameObject-0-1-1-1-161557-AB", name = "Milly's Harvest", quest = true })
assert(card:IsShown() and card.lines[2]:GetText() == "Milly's Harvest" and card.lines[3]:GetText() == "2/8")
See({ guid = "Creature-0-1-1-1-5-AB", name = "Cow", npc = true }); assert(not card:IsShown(), "an NPC")
See({ guid = SECRET, name = SECRET }); assert(not card:IsShown(), "hidden")
See({ guid = SECRET, name = "Tin Vein" }); assert(card:IsShown() and card.lines[2]:GetText() == "Mining 65")
f:SetOpt("low", true); See({ name = "Kingsblood" }); assert(not card:IsShown(), "too low")
See({ name = "Kingsblood", quest = true }); assert(card:IsShown(), "but a quest wants it")
See(nil); assert(not card:IsShown())

-- On its nameplate, when there is one
local plate = CreateFrame("Frame", nil, UIParent)
C_NamePlate.GetNamePlateForUnit = function() return plate end
See({ name = "Peacebloom" }); assert(select(2, card:GetPoint()) == plate)
plate = nil; T.fire("NAME_PLATE_UNIT_REMOVED"); T.run(0.5); assert(select(2, card:GetPoint()) ~= UIParent and card:IsShown())

-- Given back: in a dungeon, by the option, by switching off, and only after combat
IsInInstance = function() return true, "party" end
T.fire("PLAYER_ENTERING_WORLD"); T.run(0.5); assert(cvars.softTargetInteract == "1" and not card:IsShown(), "dungeon")
IsInInstance = function() return false, "none" end
T.fire("PLAYER_ENTERING_WORLD"); assert(cvars.softTargetInteract == "3")
f:SetOpt("game", false); assert(cvars.SoftTargetInteractRange == "10" and not CF.db.map.cvars, "option")
f:SetOpt("game", true); f:SetOpt("outline", true); assert(cvars.Outline == "3")
local chests = CF:Feature("map", "chestSpots")
chests:Set(true); f:Set(false)
assert(cvars.softTargetInteract == "3" and cvars.Outline == "2", "the chest alert still needs it")
See({ guid = "GameObject-0-1-1-1-2850-AB", name = "Solid Chest" }); assert(#CF.Alerts.Up() == 1, "chest alert")
T.combat = true; chests:Set(false); assert(cvars.softTargetInteract == "3")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(cvars.softTargetInteract == "1" and cvars.SoftTargetInteractRange == "10" and not CF.db.map.cvars)

-- Another language: met once, known by its name
GetLocale = function() return "deDE" end
f:Set(true); See({ guid = "GameObject-0-1-1-1-1621-AB", name = "Wilddornrose" })
assert(N.Get("Wilddornrose") == N.ByID(1621) and N.Title(N.Get("Briarthorn")) == "Wilddornrose")
