-- before: ConvrgeForeverDB = { modules = { map = true } }
-- The flight timer: the route from the flight map, estimates, what a flight teaches, a reload in the air;
-- flight masters you don't know; the lava bar.
local CF, M = CF_NS, CF_NS.Map
local taxi, server, early, sounds = false, 1000000, 0, 0
UnitOnTaxi = function() return taxi end
GetServerTime = function() return math.floor(server + T.now) end
GetTaxiMapID = function() return 1414 end
TaxiRequestEarlyLanding = function() early = early + 1 end
PlaySound = function() sounds = sounds + 1 end
rawset(Enum, "FlightPathState", { Current = 0, Reachable = 1, Unreachable = 2 })
rawset(Enum, "UIMapType", { Continent = 2, Zone = 3 })
UnitFactionGroup = function() return "Horde" end
C_TaxiMap = {
    GetAllTaxiNodes = function() return {
        { nodeID = 23, slotIndex = 1, name = "Orgrimmar, Durotar", state = 0 }, { nodeID = 25, slotIndex = 2, name = "Crossroads, The Barrens", state = 1 },
        { nodeID = 40, slotIndex = 3, name = "Gadgetzan, Tanaris", state = 1 }, { nodeID = 22, slotIndex = 4, name = "Thunder Bluff, Mulgore", state = 2 } } end,
    GetTaxiNodesForMap = function() return { { nodeID = 80, name = "Ratchet, The Barrens", isUndiscovered = true } } end,
}
local hops = { [2] = { 1, 2 }, [3] = { 1, 2, 3 } }
GetNumRoutes = function(s) return hops[s] and #hops[s] - 1 or 0 end
TaxiGetNodeSlot = function(s, i, from) return hops[s][from and i or i + 1] end
TakeTaxiNode = function() end
local at = {}
UnitPosition = function() if at[1] then return at[2], at[3], 0, at[1] end end
local function Over(id) local n = M.FlightNodes()[id]; at = { n.c, n.n, n.w } end

T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local timer, land, point, lava = CF:Feature("map", "flightTimer"), CF:Feature("map", "landEarly"), CF:Feature("map", "flightPoint"), CF:Feature("map", "lavaJumps")
timer:Set(true); land:Set(true); timer:SetOpt("sound", "landed")
local char, db = CF.char.map, CF.db.map

-- 3336 and 9216 yards by the game's tables
local t, timed = M.FlightTime({ 23, 25 })
assert(math.abs(t - 3336 / 32) < 0.1 and not timed, "a guess at first: " .. t)
assert(math.abs(M.FlightTime({ 23, 25, 40 }) - (3336 + 9216) / 32) < 0.1)
assert(M.FlightTime({ 23, 9999 }) == nil)

T.fire("TAXIMAP_OPENED", 1)
assert(char.masters[23] == true and char.masters[25] == true and char.masters[22] == false)
-- What the flight map's tooltip gets
local lines = {}
GameTooltip.AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. " " .. b end
GameTooltip.GetOwner = function() return { taxiNodeData = { slotIndex = 2, state = 1 } } end
GameTooltip:Hide(); GameTooltip:Show()
assert(#lines == 1 and lines[1] == "Flight time about 1:44", lines[1])
GameTooltip.GetOwner = function() return UIParent end
GameTooltip:Hide(); GameTooltip:Show(); assert(#lines == 1)
GameTooltip:Hide()

Over(23); TakeTaxiNode(2); T.run(1)
assert(not char.flight, "not in the air yet")
taxi = true; T.fire("PLAYER_CONTROL_LOST"); T.run(80)
assert(char.flight and char.flight.names[2] == "Crossroads, The Barrens")
Over(25); taxi = false; T.fire("PLAYER_CONTROL_GAINED"); T.run(1)
assert(not char.flight and math.abs(db.flights["23-25"] - 80) < 1, "timed: " .. tostring(db.flights["23-25"]))
assert(sounds == 1)
t, timed = M.FlightTime({ 23, 25 }); assert(timed and math.abs(t - 80) < 1)
t = M.FlightTime({ 25, 40 }); assert(math.abs(t - 9216 / (3336 / 80)) < 4, "the others go by how fast that was: " .. t)

-- Two stops, landing at the first, with a reload on the way: nothing is learned from that one.
Over(23); T.fire("TAXIMAP_OPENED", 1); TakeTaxiNode(3); taxi = true; T.run(5)
local fl = char.flight
assert(#fl.ids == 3 and fl.passed == 1)
Over(25); T.run(1); at[2] = at[2] - 100; T.run(1)
assert(fl.passed == 2, "past the Crossroads")
timer:Set(false); land:Set(false); T.run(20)
timer:Set(true); land:Set(true); T.run(1)
assert(char.flight and char.flight.reloaded and T.now - char.flight.at > 25, "still timed from take-off")
Over(40); taxi = false; T.run(1)
assert(db.flights["23-25-40"] == nil and not char.flight)

Over(23); T.fire("TAXIMAP_OPENED", 1); TakeTaxiNode(3); taxi = true; T.run(5)
local button
for _, f in ipairs(T.frames) do if f.text and f.text._text == "Land there" and f:IsVisible() then button = f end end
assert(button, "the button")
-- The card: where it ends, the next stop as a mark on the line, and the later ones only if asked for
local card = M.FlightCard()
assert(card.name:GetText() == "Gadgetzan" and card.time:GetText():find("^~%d+:%d%d$") and card.next:GetText():find("^Crossroads in %d+:%d%d$"), card.next:GetText())
assert(card.marks[1]:IsShown() and card.marks[1]._points[1][4] > card.bar._value * card.bar:GetWidth() and not card.landing:IsShown())
local high = card:GetHeight(); timer:SetOpt("stops", true); assert(card:GetHeight() == high, "nothing between the next stop and the end")
land:Set(false); assert(not button:IsShown() and card.next:IsShown()); land:Set(true); assert(button:IsShown())
timer:Set(false); assert(not card.bar:IsShown() and card.next:IsShown() and button:IsShown(), "in its place"); timer:Set(true)
button:GetScript("OnClick")(button); assert(early == 1 and char.flight.asked == 2)
assert(card.landing:IsShown() and not button:IsShown() and card.name:GetText() == "Crossroads" and card.marks[1]:IsShown())
T.run(73); Over(25); taxi = false; T.run(1)
assert(db.flights["23-25-40"] == nil and math.abs(db.flights["23-25"] - 78) < 2, "only as far as it went")

-- In the air on something else, or with a saved flight from long ago
taxi = true; char.flight = { ids = { 23, 25 }, names = { "a", "b" }, start = GetServerTime() - 90000 }; T.fire("PLAYER_ENTERING_WORLD"); T.run(1)
assert(char.flight == nil)
taxi = false; T.fire("PLAYER_CONTROL_GAINED"); T.run(1)

-- Flight masters
T.map, T.pos = 1413, { 0.5, 0.5 }
point:Set(true)
local function Told() for _, a in ipairs(CF.Alerts.Up()) do if a.key == "flightPoint" then return a.text end end end
Over(25); T.run(3); assert(not Told(), "known")
Over(80); T.run(3); assert(Told() == "New flight master: Ratchet", tostring(Told()))
T.run(20); assert(not Told(), "said once")
Over(64); T.run(3); assert(not Told(), "the other side's")
point:SetOpt("mapColor", true); T.OpenMap(1413); T.ShutMap()
assert(M.KnowsFlight(25) and M.KnowsFlight(80) == false and M.KnowsFlight(42) == nil)

-- The texts have a size of their own, whatever the line's thickness
local function TextSize() local _, a = card.next:GetFont(); local _, b = card.time:GetFont(); assert(b == a + 7); return a end
assert(TextSize() == 12)
timer:SetOpt("height", 30); assert(TextSize() == 12 and card.bar:GetHeight() == 30)
timer:SetOpt("textSize", 9); assert(TextSize() == 9)

-- Lava: a beat of 2 seconds, one burn jumped over, and a stray hit
lava:Set(true)
local function Burn(school) T.fire("UNIT_COMBAT", "player", "WOUND", "", 100, school or 4) end
Burn(1); assert(db.lavaTick == nil)
Burn(); T.run(2); Burn(); assert(math.abs(db.lavaTick - 2) < 0.01)
T.run(4); Burn(); assert(math.abs(db.lavaTick - 2) < 0.01)
T.run(1); Burn(); T.run(1); assert(math.abs(db.lavaTick - 2) < 0.01, "one odd gap changes nothing")
T.run(30)
lava:Set(false); point:Set(false); timer:Set(false); land:Set(false)
