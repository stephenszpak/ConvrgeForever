-- Flights & boats: when boats, zeppelins, skyships and the tram come and go.
--
-- Their routes and round trips come from the game's tables (BoatData.lua), but not where each
-- one is right now: nothing tells addons. So that's learned, and it holds until the servers
-- restart:
--   riding one    standing still on something that follows a route's track at its pace
--   a click       on the bar at the dock: it just came in (left), it just left (right)
--   others        guild or group members, when sharing is on
--
--   ConvrgeForeverDB.map.boats[ruleset][route ID] = { at = server time at which it left its first
--       dock once, seen = when that was learned, how = "ride"|"click"|"shared", by = who shared it }
--
-- A copy of the zone (the game makes several when it's busy) can have its boats at another time.
-- There's no telling which copy you're in, so an old timing says how old it is.

local _, CF = ...
local M, T = CF.modules.map, CF.Map
local D, W = CF.Display, CF.W
local Plain, Number = CF.Plain, T.Number
local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs

local OLD, OLD_NEW = 12 * 3600, 3 * 3600      -- a timing says its age after this; sooner where the round trip isn't confirmed
local FORGET = 7 * 86400                      -- weekly restarts put them all somewhere else
local TRACK = 60                              -- yards from the track you can be while aboard
local PACE = 9                                -- yards a second nobody makes standing still
local SURE = 4                                -- so many seconds in a row at the right pace
local CITY = { [1454] = 1411, [1458] = 1420, [1456] = 1412, [1457] = 1438 }   -- cities whose dock is outside

local boats
local byID = {}
for _, r in ipairs(T.BoatData) do byID[r.id] = r end

---------------------------------------------------------------------------
-- Clock and timings
---------------------------------------------------------------------------
-- The server's clock only gives whole seconds. The furthest it's been seen ahead of ours is the closest.
local ahead
local function Now()
    local d = GetServerTime() - GetTime()
    if not ahead or d > ahead or ahead - d > 2 then ahead = d end
    return GetTime() + ahead
end

local function Timings()
    local rules = CF.Ruleset()
    if not rules then return {} end
    local all = type(M.db.boats) == "table" and M.db.boats or {}
    M.db.boats = all
    all[rules] = all[rules] or {}
    return all[rules]
end

local function Timing(r)
    local t = Timings()[r.id]
    if t and type(t.at) == "number" and type(t.seen) == "number" and Now() - t.seen < FORGET then return t end
end

local function IsOld(r, t) return Now() - t.seen > (r.new and OLD_NEW or OLD) end

-- Where a dock is in the round trip: true and the seconds it stays, or false and the seconds until it's in.
local function DockState(r, dock, t, now)
    local rel = ((now or Now()) - t.at - dock[6]) % r.cycle
    local stay = (dock[7] - dock[6]) % r.cycle
    if rel < stay then return true, stay - rel end
    return false, r.cycle - rel
end
T.BoatState = function(id, i, now)
    local r = byID[id]
    local t = r and Timing(r)
    if t then return DockState(r, r.docks[i], t, now) end
end

local Share
local function Save(r, at, how, by, seen)
    Timings()[r.id] = { at = floor(at * 10 + 0.5) / 10, seen = floor(seen or Now()), how = how, by = by }
    if how ~= "shared" then Share(r) end
end

local function Mark(r, i, what)
    local dock = r.docks[i]
    Save(r, Now() - dock[what == "left" and 7 or 6], "click")
end

---------------------------------------------------------------------------
-- Aboard: standing still while the ground goes by
---------------------------------------------------------------------------
local tracks        -- { { route, continent, points } }
local function Tracks()
    if tracks then return tracks end
    tracks = {}
    for _, r in ipairs(T.BoatData) do
        for c, list in r.track:gmatch("(%d+)@([^|]+)") do
            local run = { route = r, c = tonumber(c), pts = {} }
            for t, n, w in list:gmatch("([%d%.]+),(%-?%d+),(%-?%d+)") do
                run.pts[#run.pts + 1] = { tonumber(t), tonumber(n), tonumber(w) }
            end
            tracks[#tracks + 1] = run
        end
    end
    return tracks
end

-- Where on a track a place is: seconds into the round trip, or nil when it's too far off.
local function OnTrack(run, n, w)
    local best, at = TRACK, nil
    for i = 1, #run.pts - 1 do
        local a, b = run.pts[i], run.pts[i + 1]
        local dn, dw = b[2] - a[2], b[3] - a[3]
        local len = dn * dn + dw * dw
        local f = len > 0 and max(0, min(1, ((n - a[2]) * dn + (w - a[3]) * dw) / len)) or 0
        local d = sqrt((a[2] + dn * f - n) ^ 2 + (a[3] + dw * f - w) ^ 2)
        if d < best then best, at = d, a[1] + (b[1] - a[1]) * f end
    end
    return at
end

local guesses = {}          -- { route, at, n, missed }
local last, riding = nil, nil
local tram = { fast = 0 }

local function Apart(a, b, cycle)
    local d = (a - b) % cycle
    return min(d, cycle - d)
end

local function Follow(c, n, w)
    local now = Now()
    for _, g in ipairs(guesses) do g.missed = g.missed + 1 end
    for _, run in ipairs(Tracks()) do
        if run.c == c then
            local t = OnTrack(run, n, w)
            if t then
                local at, found = now - t, nil
                for _, g in ipairs(guesses) do
                    if g.route == run.route and g.missed > 0 and Apart(at, g.at, g.route.cycle) < 1.5 then found = g break end
                end
                if found then found.n, found.at, found.missed = found.n + 1, at, 0
                else guesses[#guesses + 1] = { route = run.route, at = at, n = 1, missed = 0 } end
            end
        end
    end
    local best, second = nil, 0
    for i = #guesses, 1, -1 do
        local g = guesses[i]
        if g.missed > 2 then table.remove(guesses, i)
        elseif not best or g.n > best.n then second, best = best and best.n or 0, g
        else second = max(second, g.n) end
    end
    -- Two boats share part of a track: then it waits until they part.
    if best and best.n >= SURE and best.n >= second * 2 then
        if riding ~= best.route then
            riding = best.route
            Save(riding, best.at, "ride")
        end
    end
end

local function Aboard()
    local c, n, w = T.WorldPos()
    local own, now = Number(GetUnitSpeed("player")), GetTime()
    if not c or Plain(UnitOnTaxi("player")) then last = nil return end
    local was = last
    last = { c, n, w, now }
    if not was or was[1] ~= c or own ~= 0 or now <= was[4] then return end
    local pace = sqrt((n - was[2]) ^ 2 + (w - was[3]) ^ 2) / (now - was[4])
    if c == 369 then
        -- Which station is which can't be told, and doesn't matter: both get a train at the same time.
        if pace > 15 and pace < 100 then tram.fast = tram.fast + 1
        elseif pace < 1 then
            if tram.fast >= 5 then local r = byID[176080]; Save(r, Now() - r.docks[1][6], "ride") end
            tram.fast = 0
        end
        return
    end
    tram.fast = 0
    if pace >= PACE and pace < 100 then
        boats.still = 0
        Follow(c, n, w)
    elseif pace < PACE then
        boats.still = (boats.still or 0) + 1
        if boats.still > 5 then riding = nil; wipe(guesses) end
    end
end

---------------------------------------------------------------------------
-- Sharing. "1;<ruleset>;!;<route>;<at>;<seen>" tells, "1;<ruleset>;?;<route>" asks.
---------------------------------------------------------------------------
local wanted, answered = {}, {}
local function Ruleset() local s = tostring(CF.Ruleset() or ""):gsub(";", " "); return s end

local function Send(text)
    local how = boats.active and boats:Opt("share") or "off"
    if (how == "guild" or how == "both") and IsInGuild() then CF.Comms.Send("boat", text, "GUILD") end
    if (how == "group" or how == "both") and IsInGroup() then
        local instance = LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
        CF.Comms.Send("boat", text, instance and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY")
    end
end

function Share(r)
    local t = Timing(r)
    if t and t.how ~= "shared" then Send(("1;%s;!;%d;%.1f;%d"):format(Ruleset(), r.id, t.at, t.seen)) end
end

local function Ask(r)
    if boats:Opt("share") == "off" or wanted[r.id] and GetTime() - wanted[r.id] < 300 then return end
    wanted[r.id] = GetTime()
    Send(("1;%s;?;%d"):format(Ruleset(), r.id))
end

CF.Comms.On("boat", function(text, sender, channel)
    if not boats.active then return end
    local how = boats:Opt("share")
    if channel == "GUILD" and how ~= "guild" and how ~= "both" or channel ~= "GUILD" and how ~= "group" and how ~= "both" then return end
    local rules, kind, id, rest = text:match("^1;([^;]*);([!?]);(%d+)(.*)$")
    local r = id and byID[tonumber(id)]
    if not r or rules ~= Ruleset() then return end      -- another ruleset's boats run on their own time
    if kind == "?" then
        if not Timing(r) or Timing(r).how == "shared" or IsOld(r, Timing(r)) then return end
        answered[r.id] = nil
        boats:After(1 + math.random() * 4, function() if not answered[r.id] then answered[r.id] = true; Share(r) end end)
        return
    end
    local at, seen = rest:match("^;(%d+%.?%d*);(%d+)$")
    at, seen = tonumber(at), tonumber(seen)
    local now = Now()
    if not at or seen > now + 60 or now - seen > OLD or at > seen + 60 or seen - at > r.cycle + 60 then return end
    answered[r.id] = true
    local mine = Timing(r)
    -- What you saw yourself wins until it's old, and then the newest does.
    if mine and (mine.how ~= "shared" and not IsOld(r, mine) or mine.seen >= seen) then return end
    Save(r, at, "shared", (sender:gsub("[|%c]", "")):sub(1, 40), min(seen, now))
end)

---------------------------------------------------------------------------
-- The bars
---------------------------------------------------------------------------
local box, rows = nil, {}
local preview = false
local near = {}             -- { { route, dock index }, ... }

local function Age(s)
    if s < 5400 then return ("%d minutes"):format(max(1, floor(s / 60 + 0.5))) end
    if s < 129600 then return ("%d hours"):format(floor(s / 3600 + 0.5)) end
    return ("%d days"):format(floor(s / 86400 + 0.5))
end

local function Others(r, i)
    local names = {}
    for k = 1, #r.docks - 1 do names[k] = r.docks[(i + k - 1) % #r.docks + 1][1] end
    return names
end

local function Title(r, i)
    if r.kind == "tram" then return "Tram" end
    return (boats:Opt("zone") and r.docks[i][1] .. " to " or "To ") .. Others(r, i)[1]
end

local function RowTip(row)
    local r, i = row.route, row.dock
    if not r then return end
    GameTooltip:SetOwner(row.click, "ANCHOR_RIGHT")
    GameTooltip:SetText(r.kind == "tram" and "Deeprun Tram" or r.docks[i][1] .. " - " .. table.concat(Others(r, i), " - "), 1, 1, 1)
    local t = Timing(r)
    if not t then
        GameTooltip:AddLine("Its timing isn't known yet. It's learned when you ride it, or here:", 0.8, 0.8, 0.8, true)
    else
        local how = t.how == "ride" and "learned aboard" or t.how == "click" and "set by you" or "from " .. (t.by or "someone")
        GameTooltip:AddLine(("Timing %s, %s ago."):format(how, Age(Now() - t.seen)), 0.8, 0.8, 0.8, true)
        if IsOld(r, t) then GameTooltip:AddLine("That's a while ago. After a restart it's no longer right.", 1, 0.6, 0.2, true) end
    end
    if r.old then GameTooltip:AddLine("The game's data still has this one, but it may not sail any more.", 1, 0.6, 0.2, true) end
    GameTooltip:AddLine("Click when it stops at the dock. Right-click when it leaves.", 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
end

local function Row(k)
    local row = rows[k]
    if row then return row end
    row = { bar = D.Bar(box) }
    row.sub = W.Text(box, 11, 0.75, 0.75, 0.75)
    row.sub:SetWordWrap(false)
    row.click = CreateFrame("Button", nil, row.bar)
    row.click:SetAllPoints()
    row.click:RegisterForClicks("AnyUp")
    row.click:SetScript("OnClick", function(_, button)
        if not row.route then return end
        Mark(row.route, row.dock, button == "RightButton" and "left" or "in")
        T.DrawBoats()
        RowTip(row)
    end)
    row.click:SetScript("OnEnter", function() RowTip(row) end)
    row.click:SetScript("OnLeave", GameTooltip_Hide)
    rows[k] = row
    return row
end

local WATER, SKY = { 0.25, 0.55, 0.85 }, { 0.75, 0.55, 0.25 }
local function Style()
    for _, row in ipairs(rows) do
        row.bar:Style({ width = boats:Opt("width"), height = boats:Opt("height"), icon = false,
            color = row.kind and ((row.kind == "boat" or row.kind == "tram") and WATER or SKY) or nil })
    end
end

local SAMPLE = { { byID[241], 1 }, { byID[302], 1 } }

-- What the bars say now: counts down between looks at where you are.
local function Tick()
    local now = Now()
    for k, e in ipairs(preview and SAMPLE or near) do
        local row, r, i = rows[k], e[1], e[2]
        local t = preview and { at = now - 40 * k, seen = now } or Timing(r)
        if t then
            local docked, left = DockState(r, r.docks[i], t, now)
            local stay = (r.docks[i][7] - r.docks[i][6]) % r.cycle
            row.bar.value:SetText((docked and "leaves " or "in ") .. (IsOld(r, t) and "~" or "") .. T.Clock(left))
            row.bar:Set(docked and left / stay or 1 - left / (r.cycle - stay))
            if boats:Opt("ends") and #r.docks > 1 then
                local out = {}
                for k2 = 1, #r.docks - 1 do
                    local d = r.docks[(i + k2 - 1) % #r.docks + 1]
                    local there, s = DockState(r, d, t, now)
                    out[k2] = ("%s: %s %s"):format(d[1], there and "leaves in" or "docks in", T.Clock(s))
                end
                row.sub:SetText(table.concat(out, ", "))
            elseif IsOld(r, t) then
                row.sub:SetText(("Seen %s ago, may be off"):format(Age(now - t.seen)))
            end
        else
            row.bar.value:SetText("?")
            row.bar:Set(0)
            row.sub:SetText("Click when it docks, right-click when it leaves")
        end
    end
end

function T.DrawBoats()
    if not box then return end
    local list, y = preview and SAMPLE or near, 0
    for k, e in ipairs(list) do
        local row, r = Row(k), e[1]
        row.route, row.dock = r, e[2]
        if row.kind ~= r.kind then row.kind = r.kind; Style() end
        row.bar:ClearAllPoints()
        row.bar:SetPoint("TOPLEFT", 0, -y)
        row.bar.label:SetText(Title(r, e[2]))
        y = y + boats:Opt("height") + 2
        local t = preview or Timing(r)
        local sub = not t or boats:Opt("ends") and #r.docks > 1 or not preview and IsOld(r, t)
        row.sub:SetShown(sub and true or false)
        if sub then
            row.sub:ClearAllPoints()
            row.sub:SetPoint("TOPLEFT", 4, -y)
            row.sub:SetPoint("TOPRIGHT", -2, -y)
            y = y + 14
        end
        y = y + 4
        row.bar:Show()
    end
    for k = #list + 1, #rows do rows[k].bar:Hide(); rows[k].sub:Hide(); rows[k].route = nil end
    box:SetSize(boats:Opt("width"), max(1, y))
    box:SetShown(#list > 0)
    Tick()
end

-- The docks to show: those close by, all of the zone's, or the next stop of the one you're on.
local function Look(f)
    Aboard()
    wipe(near)
    local c, n, w = T.WorldPos()
    local reach = f:Opt("yards")
    local map = f:Opt("zone") and Number(C_Map.GetBestMapForUnit("player"))
    map = map and CITY[map] or map
    local horde = UnitFactionGroup("player") ~= "Alliance"
    local flying = Plain(UnitOnTaxi("player"))
    for _, r in ipairs(T.BoatData) do
        local pick, best, close
        if r == riding then
            local t = Timing(r)
            for i, d in ipairs(r.docks) do
                local _, left = DockState(r, d, t or { at = Now() })
                if t and (not best or left < best) then pick, best = i, left end
            end
        elseif c and not flying and not (r.old and not Timing(r)) then
            for i, d in ipairs(r.docks) do
                local away = d[3] == c and (r.kind == "tram" and 0 or sqrt((d[4] - n) ^ 2 + (d[5] - w) ^ 2))
                if away and away <= reach and (not close or away < close) then pick, close = i, away end
                if not pick and map and d[2] == map and (r.kind ~= "zeppelin" or horde) then pick = i end
            end
        end
        if pick and #near < 6 then
            near[#near + 1] = { r, pick }
            if close and not Timing(r) then Ask(r) end
        end
    end
    T.DrawBoats()
end

boats = CF:NewFeature("map", {
    key = "boats", label = "Boat, zeppelin and tram times", page = "travel", group = "Boats",
    tip = "At a dock, when the next one comes in and how long it stays. The round trips are in the game's data, but not "
        .. "where each boat is right now. Ride one once, or click the bar when it docks, and it's known until the "
        .. "servers restart. Busy zones can have several copies, each with its own boats.",
    options = {
        { key = "yards", label = "Show within, in yards", kind = "stepper", min = 50, max = 1000, step = 10, big = 100, default = 250 },
        { key = "zone", label = "Show every dock in the zone", default = false },
        { key = "ends", label = "Show the other dock too", default = true },
        { key = "share", label = "Share timings with", kind = "choice", default = "off",
          choices = { { "off", "Nobody" }, { "guild", "Guild" }, { "group", "Group" }, { "both", "Both" } },
          tip = "Sends what you learn to others with ConvrgeForever and takes theirs where you have none. Only on your own ruleset." },
        { key = "width", label = "Width", kind = "stepper", min = 140, max = 500, step = 5, big = 50, default = 240 },
        { key = "height", label = "Height", kind = "stepper", min = 14, max = 40, step = 1, big = 5, default = 20 },
    },
    Enable = function(f)
        if not box then
            box = CreateFrame("Frame", nil, UIParent)
            box:Hide()
            box.wait = 0
            box:SetScript("OnUpdate", function(self, elapsed)
                self.wait = self.wait - elapsed
                if self.wait <= 0 then self.wait = 0.25; Tick() end
            end)
            W.OnSkinChanged(Style)
            CF.Layout.Register("map.boats", {
                frame = box, label = "Boat times", default = { "TOP", "TOP", 0, -240 }, place = true, edge = "TOP", fixedSize = true,
                active = function() return boats.active end,
                preview = function(on) preview = on and boats.active or false; T.DrawBoats() end,
            })
        end
        f:Every(1, Look)
        Look(f)
    end,
    Disable = function()
        preview, last, riding = false, nil, nil
        wipe(near); wipe(guesses)
        if box then box:Hide() end
    end,
    Changed = function(f) Style(); Look(f) end,
})
