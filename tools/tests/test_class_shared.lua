-- before: T.class = "HUNTER"; UnitRace = function() return "Dwarf", "Dwarf", 3 end; ConvrgeForeverDB = { modules = { class = true } }
-- Reminders for several classes, as a dwarf hunter: the pet, tracking, the five second rule.
local CF = CF_NS
local known = { [883] = true, [1494] = true, [19883] = true, [2481] = true }
C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end }
local pet, dead, mood, passive, mounted, resting = false, false, 3, false, false, false
local place = { false, "none" }
UnitExists = function(u) return u == "pet" and pet end
UnitIsDead = function(u) return u == "pet" and dead end
IsMounted = function() return mounted end
IsResting = function() return resting end
IsInInstance = function() return place[1], place[2] end
C_PetInfo = { GetPetHappiness = function() return mood, 100, 0 end }
GetPetActionInfo = function(i) if i == 10 then return "PET_MODE_PASSIVE", "x", true, passive end end
local curves = {}
C_CurveUtil = { CreateCurve = function()
    local c = { points = {} }
    function c:SetType() end
    function c:AddPoint(x, y) self.points[#self.points + 1] = { x, y } end
    curves[#curves + 1] = c
    return c
end }
UnitHealthPercent = function() return SECRET end

T.fire("PLAYER_LOGIN"); T.run(1)
assert(not CF:Feature("class", "stealth") and not CF:Feature("class", "druidMana"), "not a hunter's")

-- Pet tracker
local f = CF:Feature("class", "petTracker")
f:Set(true)
local n = f.notice
assert(not n:IsShown(), "not at once")
T.run(3); assert(n:IsShown() and n.text:GetText() == "No pet")
mounted = true; T.fire("PLAYER_MOUNT_DISPLAY_CHANGED"); assert(not n:IsShown())
mounted = false; T.fire("PLAYER_MOUNT_DISPLAY_CHANGED"); T.run(1); assert(not n:IsShown(), "time to come back")
pet = true; T.fire("UNIT_PET", "player"); T.run(5)
assert(n.text:GetText() == "" and n.low._alpha == SECRET and n.icon._alpha == SECRET, "health goes straight to the opacity")
assert(curves[1].points[2][1] == 0.35 and curves[1].points[2][2] == 0)
passive, mood = true, 1; T.fire("PET_BAR_UPDATE")
assert(n.text:GetText() == "Pet is unhappy\nPet is passive" and n.icon._alpha == 1)
passive, mood = SECRET, SECRET; T.fire("PET_BAR_UPDATE"); assert(n.text:GetText() == "", "hidden isn't a problem")
f:SetOpt("low", false); assert(not n:IsShown())
dead = true; T.run(6); assert(n.text:GetText() == "No pet")
f:SetOpt("missingText", "Dead!"); assert(n.text:GetText() == "Dead!")
f:SetOpt("instances", true); assert(not n:IsShown())
place = { true, "raid" }; f:Refresh(); assert(n:IsShown())
f:SetOpt("combat", true); assert(not n:IsShown())
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(n:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not n:IsShown())
known[883] = false; f:SetOpt("combat", false); assert(not n:IsShown(), "too young for one")
f:Set(false); place = { false, "none" }

-- Tracking
local types = { { type = "other", active = true }, { type = "spell", spellID = 1494 }, { type = "spell", spellID = 19883 },
    { type = "spell", spellID = 2481 }, { type = "spell", spellID = 8388 } }
C_Minimap = { GetNumTrackingTypes = function() return #types end, GetTrackingInfo = function(i) return types[i] end }
local driver
RegisterStateDriver = function(_, _, v) assert(not T.combat); driver = v end
UnregisterStateDriver = function() assert(not T.combat); driver = nil end
local t = CF:Feature("class", "tracking")
local function Go() T.fire("MINIMAP_UPDATE_TRACKING"); T.run(1) end
t:Set(true); T.run(1)
local b = ConvrgeForeverTracking
local function Offers() return b:IsShown() and b:GetAttribute("spell") or nil end
assert(Offers() == "Spell 1494" and driver:find("combat") and b:GetAttribute("type1") == "spell")
types[3].active = true; Go(); assert(Offers() == "Spell 2481", "Find Treasure has its own")
types[4].active = true; Go(); assert(not Offers() and not driver)
types[3].active = nil; Go(); assert(Offers() == "Spell 19883", "the last one used")
types[5].active = true; Go(); assert(not Offers(), "a gathering one will do")
t:SetOpt("worldHUNTER", "1494"); assert(Offers() == "Spell 1494", "but not when you picked one")
types[2].active = SECRET; Go(); assert(not Offers(), "unknown: say nothing")
types[2].active = nil; Go(); assert(Offers())
b._scripts.PostClick(b, "RightButton", false); assert(not Offers(), "not now")
Go(); assert(not Offers())
T.fire("PLAYER_ENTERING_WORLD"); T.run(1); assert(Offers())
resting = true; T.fire("PLAYER_UPDATE_RESTING"); T.run(1); assert(not Offers()); resting = false
place = { true, "party" }; Go(); assert(not Offers(), "no reminder in dungeons by default")
place = { false, "none" }; Go(); assert(Offers())
T.combat = true; types[2].active = true; Go(); assert(b:GetAttribute("spell"), "nothing changes in a fight")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(not Offers())
CF.Layout.Open(); assert(b:IsShown() and not b:GetAttribute("spell")); CF.Layout.Close(); assert(not b:IsShown())
types[2].active = nil; Go(); assert(Offers())
-- Herbs and minerals, and fish
for _, x in ipairs(types) do x.active = nil end
known[2580] = true; t:SetOpt("treasure", false); t:SetOpt("worldHUNTER", "GATHER"); assert(Offers() == "Spell 2580", "the one you know, or used last")
types[2].active = true; Go(); assert(Offers() == "Spell 2580", "beasts won't do")
types[5].active = true; Go(); assert(not Offers()); types[5].active, types[2].active = nil, nil
t:SetOpt("worldHUNTER", "ANY"); CF.char.class.lastTracking = 1494; Go(); assert(Offers() == "Spell 1494")
t:SetOpt("gather", true); assert(Offers() == "Spell 2580"); t:SetOpt("gather", false); known[2580] = nil
T.combat = true; t:Set(false); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not b:IsShown() and not driver)

-- Five second rule
local costs = { [10] = { { type = 9, cost = 5 } }, [20] = { { type = Enum.PowerType.Mana, cost = 100 } },
    [30] = { { type = Enum.PowerType.Mana, cost = 0 } }, [40] = { { type = Enum.PowerType.Mana, cost = SECRET } } }
C_Spell.GetSpellPowerCost = function(id) return costs[id] end
Enum.PowerType.Energy = 9
local mana = 900
UnitPower = function() return mana end
UnitPowerMax = function() return 1000 end
local five = CF:Feature("class", "fiveSeconds")
five:Set(true)
local own, draw = CF.Class.fiveSeconds.own, CF.Class.fiveSeconds.draw
local function Cast(id) T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", id) end
local function Mana(v) mana = v; T.fire("UNIT_POWER_UPDATE", "player", "MANA") end
Cast(10); Cast(30); Cast(99); Cast(SECRET); assert(not own:IsShown(), "nothing that cost mana")
Cast(20); Mana(800); assert(own:IsShown() and draw.line:GetValue() == 5)
T.run(1); assert(draw.line:GetValue() == 4 and draw.count:GetText() == "4.0")
Cast(40); assert(draw.line:GetValue() == 5, "again from the start")
T.run(5.5); assert(not own:IsShown(), "no mana came in yet, so no guess")
Mana(820); T.run(0.5); assert(own:IsShown() and draw.spark:IsShown())
local x = draw.spark._points[1][4]; assert(math.abs(x - draw:GetWidth() / 4) < 1, x)
T.run(1.5); Mana(840); T.run(1); assert(math.abs(draw.spark._points[1][4] - draw:GetWidth() / 2) < 1)
Mana(845); T.run(0.25); assert(draw.spark._points[1][4] > draw:GetWidth() / 2, "one stray doesn't move the beat")
T.run(5); assert(not own:IsShown() and not draw:GetScript("OnUpdate"), "mana stopped: so does this")
Mana(1000); assert(not own:IsShown(), "full")
Mana(SECRET); assert(own:IsShown(), "hidden mana still says when it changed")
Cast(20); Mana(SECRET); T.run(1); assert(not draw.spark:IsShown() and draw.line:GetValue() == 4)
CF.Layout.Open(); T.run(0.2); assert(own:IsShown()); CF.Layout.Close()
five:Set(false); Cast(20); assert(not own:IsShown())
CF.Open("class", "shared")
