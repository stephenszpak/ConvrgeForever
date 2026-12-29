-- before: ConvrgeForeverDB = { modules = { map = true } }
-- Boats: round trips from the data, learning by riding, clicking and from others.
local CF, M = CF_NS, CF_NS.Map
local server = 5000000
GetServerTime = function() return math.floor(server + T.now) end
GetRealmName = function() return "Normal" end
local at, own, guild = {}, 0, false
UnitPosition = function() if at[1] then return at[2], at[3], 0, at[1] end end
GetUnitSpeed = function() return own, 7, 7, 4 end
IsInGuild = function() return guild end
UnitFactionGroup = function() return "Horde" end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local boats = CF:Feature("map", "boats")
boats:Set(true); T.run(1)
local db = CF.db.map
local function Saved() return db.boats and db.boats.Normal or {} end

for _, r in ipairs(M.BoatData) do
    assert(r.cycle > 60 and #r.docks > 0)
    for _, d in ipairs(r.docks) do assert(#d == 7 and d[6] >= 0 and d[6] < r.cycle and d[7] < r.cycle, r.id) end
end

-- Along a route's own track, starting `from` seconds after it left
local function Ride(id, from, to)
    local r
    for _, x in ipairs(M.BoatData) do if x.id == id then r = x end end
    local left = GetServerTime() - from
    for s = from, to do
        at = {}
        for c, list in r.track:gmatch("(%d+)@([^|]+)") do
            local t0, n0, w0
            for t, n, w in list:gmatch("([%d%.]+),(%-?%d+),(%-?%d+)") do
                t, n, w = tonumber(t), tonumber(n), tonumber(w)
                if t0 and s >= t0 and s <= t then
                    local f = (s - t0) / (t - t0)
                    at = { tonumber(c), n0 + (n - n0) * f, w0 + (w - w0) * f }
                end
                t0, n0, w0 = t, n, w
            end
        end
        T.run(1)
    end
    return left
end
local left = Ride(241, 14, 40)
local t = Saved()[241]
assert(t and t.how == "ride", "learned while riding")
assert(math.abs(t.at - left) < 2.5, "when it left: " .. t.at - left)
local docked, secs = M.BoatState(241, 2, left + 110)
assert(docked and math.abs(secs - 57) < 3, "at Booty Bay: " .. tostring(secs))
docked, secs = M.BoatState(241, 1, left + 110)
assert(not docked and math.abs(secs - 181) < 3, "and on its way to Ratchet: " .. secs)
local n = 0; for _ in pairs(Saved()) do n = n + 1 end
assert(n == 1, "only that one")

-- The two Menethil - Auberdine boats share the way out: nothing is learned until they part.
at = {}; T.run(8)
Ride(11167, 14, 35); assert(not Saved()[11167] and not Saved()[295], "could be either")
at = {}; T.run(8)
Ride(11167, 60, 90); assert(Saved()[11167] and not Saved()[295])

-- Running, or riding a horse, along the same line teaches nothing
at = {}; T.run(8); own = 14
Ride(285, 14, 40); assert(not Saved()[285]); own = 0

-- The tram: fast, then still
at = { 369, 0, 0 }
for _ = 1, 8 do at[2] = at[2] + 40; T.run(1) end
T.run(2)
assert(Saved()[176080] and M.BoatState(176080, 1) == true, "just arrived")

-- A click at the dock
at = { 1, 1361, -4631 }; T.run(2)
local rows = 0
for _, f in ipairs(T.frames) do
    if f._scripts.OnClick and f._scripts.OnEnter and f:IsVisible() and f:GetParent() and f:GetParent().sb and not Saved()[285] then
        f:GetScript("OnEnter")(f); f:GetScript("OnClick")(f, "LeftButton"); rows = rows + 1
    end
end
assert(rows > 0 and (Saved()[285] or Saved()[302]), "a bar for the dock")
local id = Saved()[285] and 285 or 302
docked, secs = M.BoatState(id, id == 285 and 2 or 1)
assert(docked and secs > 57, "it just came in")

-- From others
local now = GetServerTime()
local function Hear(text, channel) T.fire("CHAT_MSG_ADDON", "CVRGE", "1:boat:7:1:1:" .. text, channel or "GUILD", "Somebody Else") end
Hear(("1;Normal;!;293;%d.0;%d"):format(now - 50, now - 20)); assert(not Saved()[293], "sharing is off")
boats:SetOpt("share", "guild"); guild = true
Hear(("1;PvP;!;293;%d.0;%d"):format(now - 50, now - 20)); assert(not Saved()[293], "another ruleset")
Hear(("1;Normal;!;293;%d.0;%d"):format(now - 50, now - 90000)); assert(not Saved()[293], "too old")
Hear(("1;Normal;!;293;%d.0;%d"):format(now - 90000, now - 20)); assert(not Saved()[293], "doesn't add up")
Hear(("1;Normal;!;5;%d.0;%d"):format(now - 50, now)); Hear("junk"); Hear("1;Normal;!;293;x;y")
Hear(("1;Normal;!;293;%d.0;%d"):format(now - 50, now - 20), "PARTY"); assert(not Saved()[293], "guild only")
Hear(("1;Normal;!;293;%d.0;%d"):format(now - 50, now - 20)); assert(Saved()[293].by == "Somebody Else")
local mine = Saved()[241].at
Hear(("1;Normal;!;241;%d.0;%d"):format(now - 99, now)); assert(Saved()[241].at == mine, "yours wins")
T.sent = {}
Hear("1;Normal;?;241"); T.run(6)
assert(#T.sent == 1 and T.sent[1][2]:find("1;Normal;!;241;", 1, true) and T.sent[1][3] == "GUILD", "answers when asked")
Hear("1;Normal;?;293"); T.run(6); assert(#T.sent == 1, "but doesn't pass on what it heard")

boats:SetOpt("zone", true); T.map = 1411; T.run(2)
boats:Set(false)
