-- before: ConvrgeForeverDB = { modules = { map = true }, map = { features = { waypoint = { on = true }, routes = { on = true } } } }
-- Routes: order, going on, saving, sharing.
T.map, T.pos = 1411, { 0.1, 0.5 }
T.fire("PLAYER_LOGIN"); T.run(2)
local CF, R, W = CF_NS, CF_NS.Map.Route, CF_NS.Map.Way
local f = CF:Feature("map", "routes")
assert(SLASH_CONVRGEFOREVERWAY1 == "/way")
SlashCmdList.CONVRGEFOREVERWAY("/way 50 50 C /way 20 50 A /way 70 50 D /way 30 50 B")
local r = CF.char.map.route
local function order() local t = {}; for i, s in ipairs(r.stops) do t[i] = s.name or "?" end return table.concat(t) end
assert(order() == "CADB" and r.at == 1 and W.Get().name == "1/4  C", W.Get().name)
R.Order(); assert(order() == "ABCD" and r.at == 3 and W.Get().name == "3/4  C", order())
R.Nearest(); assert(r.at == 1)
R.Move(1, 1); assert(order() == "BACD" and r.at == 2); R.Move(2, -1); assert(not R.Move(1, -1) and order() == "ABCD")
T.run(1); T.pos = { 0.2, 0.5 }; T.run(1); assert(r.at == 2, "on to the next")
W.card:Click(); assert(r.at == 3)
R.Remove(3); assert(order() == "ABD" and r.at == nil and W.Get() == nil)
R.Next(); assert(r.at == 1); R.Go(3); CF.Map.Go(1411, 0.9, 0.9, "Else"); assert(r.at == nil and W.Get().name == "Else")
R.Next(); assert(r.at == 3, "back to where it paused"); T.run(1)
T.pos = { 0.7, 0.5 }; T.run(1); assert(r.at == nil and W.Get() == nil, "done")
f:SetOpt("loop", true); R.Go(3); T.pos = { 0.6, 0.5 }; T.run(1); T.pos = { 0.7, 0.5 }; T.run(1); assert(r.at == 1); W.Clear()
f:SetOpt("loop", false)

-- Saving, sharing, taking in
assert(not R.Save("  ")); assert(R.Save("Boars") == "Boars")
local text = R.Share("Boars", CF.db.map.routes.Boars)
assert(R.Take(text) and #CF.db.map.routes["Boars 2"] == 3)
assert(not R.Take(text:sub(1, -5) .. "AAAA") and not R.Take("hello"))
local bad = CF.Profiles.Pack("CFR1", { name = {}, stops = { { map = 1411, x = 5, y = 0.1 }, { map = "x" }, 3, { map = 1411, x = 0.1, y = 0.1, name = "|cffff0000Hi|Hx|h" } } })
assert(R.Take(bad)); local s = CF.db.map.routes["Shared route"]; assert(#s == 1 and s[1].name == "Hi", s[1].name)
assert(not R.Take(CF.Profiles.Pack("CFR1", { stops = "x" })))
assert(R.Take("Durotar") == nil); local n = #r.stops; assert(R.Take("10 10\n20 20 Two")); assert(#r.stops == n + 2)
R.Clear(); assert(#r.stops == 0); assert(R.Load("Boars") and order() == "ABD")

-- No crossings: a zigzag comes out as a line, across continents too, with many stops in little time
R.Clear(); local many = {}
for i = 1, 120 do many[i] = { map = i % 10 == 0 and 1429 or 1411, x = (i * 37 % 100) / 100, y = 0.5 } end
assert(R.Add(many) == 100); T.pos = { 0, 0.5 }; R.Order()
local jumps, last = 0, nil
for _, stop in ipairs(r.stops) do if last and stop.map ~= last then jumps = jumps + 1 end last = stop.map end
assert(jumps == 1, "one trip across: " .. jumps)

-- The window
SlashCmdList.CONVRGEFOREVER("way route")
local w = ConvrgeForeverRoute
assert(w:IsShown() and #w.list.data == 100 and #w.saved.data == 3)
w.list.data[2].onClick(); w.Go:Click(); assert(r.at == 2); w.Down:Click(); assert(w.picked == 3 and r.at == 3)
w.Remove:Click(); assert(#r.stops == 99); w["Add my location"]:Click(); assert(#r.stops == 100)
w.name:SetText("Long"); w.Save:Click(); w.Share:Click(); w.Import:Click(); w.saved.data[1].onClick(); w.Load:Click(); assert(#r.stops == 3)
T.run(3)
f:Set(false); assert(not w:IsShown())
