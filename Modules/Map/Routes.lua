-- Map & Travel: routes. A list of stops the arrow goes to one after another, and the
-- window where it's changed, saved, shared and taken in.
--
--   char.route   { stops = { { map, x, y, name }, ... }, at = the stop on the way, last = where it paused }
--   db.routes    { [name] = stops }
--   T.Route      Add(list), Go(i), Next(), Back(), Nearest(), Order(), Share(name, stops), Take(text)
-- Reaching a stop, and letting go of one, comes from Waypoint.lua (T.Way.arrived, .cleared).

local _, CF = ...
local W, T, Way = CF.W, CF.Map, CF.Map.Way
local M = CF.modules.map

local MAX_STOPS, MAX_NAME, TAG = 100, 40, "CFR1"
local R = {}
T.Route = R

local feature
local window

local function Say(msg) CF.Print(msg, "Route") end
local function Redraw() if window and window:IsShown() then window:Refresh() end end

local function Route()
    local r = M.char.route
    if type(r) ~= "table" then r = {}; M.char.route = r end
    r.stops = r.stops or {}
    return r
end
R.Current = Route
local function Saved()
    M.db.routes = M.db.routes or {}
    return M.db.routes
end

local function Label(s) return s.name or Way.Spot(s.map, s.x, s.y) end

---------------------------------------------------------------------------
-- On the way
---------------------------------------------------------------------------
function R.Go(i)
    local r = Route()
    local s = r.stops[i]
    if not s then return false end
    if not T.Go(s.map, s.x, s.y, ("%d/%d  %s"):format(i, #r.stops, Label(s)), { route = true }) then
        Say(Label(s) .. " can't be shown.")
        return false
    end
    r.at, r.last = i, i
    Redraw()
    return true
end

local function Step(by)
    local r = Route()
    local n = #r.stops
    if n == 0 then return Say("there are no stops yet.") end
    local i = r.at and r.at + by or r.last or 1
    if i > n then
        if not feature:Opt("loop") then return Say("that was the last stop.") end
        i = 1
    end
    R.Go(math.max(1, i))
end
function R.Next() Step(1) end
function R.Back() Step(-1) end

function R.Nearest()
    local best, least
    for i, s in ipairs(Route().stops) do
        local yards = T.Yards(s.map, s.x, s.y)
        if yards and (not least or yards < least) then best, least = i, yards end
    end
    if best then return R.Go(best) end
    Say("none of the stops is on this continent.")
end

local function Reached(t)
    local r = Route()
    if not (feature.active and t.route and r.at) then return end
    local last = r.at >= #r.stops
    if last and not feature:Opt("loop") or #r.stops < 2 then
        r.at, r.last = nil, nil
        Say("that was the last stop.")
        return Redraw()
    end
    local after = last and 1 or r.at + 1
    r.at, r.last = nil, after
    if feature:Opt("auto") then R.Go(after) else Redraw() end
end

local function LetGo(t)
    if not t.route then return end
    Route().at = nil
    Redraw()
end

---------------------------------------------------------------------------
-- Changing it
---------------------------------------------------------------------------
-- Runs fn(stops), then finds the stop we're on the way to again.
local function Change(fn)
    local r = Route()
    local going, paused = r.at and r.stops[r.at], r.last and r.stops[r.last]
    r.stops = fn(r.stops) or r.stops
    local at, last
    for i, s in ipairs(r.stops) do
        if s == going then at = i end
        if s == paused then last = i end
    end
    local gone = going and not at
    r.at, r.last = at, last
    if gone then
        local t = Way.Get()
        if t and t.route then Way.Clear() end
    elseif at and (#r.stops > 0) then
        local t = Way.Get()
        if t and t.route then R.Go(at) end       -- its number may be another
    end
    Redraw()
end

function R.Add(list)
    local added = 0
    Change(function(stops)
        for _, s in ipairs(list) do
            if #stops >= MAX_STOPS then break end
            stops[#stops + 1] = { map = s.map, x = s.x, y = s.y, name = s.name }
            added = added + 1
        end
    end)
    if added < #list then Say(("a route has %d stops at most, so %d were left out."):format(MAX_STOPS, #list - added)) end
    return added
end

function R.Remove(i) Change(function(stops) table.remove(stops, i) end) end
function R.Move(i, by)
    if not Route().stops[i] or not Route().stops[i + by] then return false end
    Change(function(stops) stops[i], stops[i + by] = stops[i + by], stops[i] end)
    return true
end
function R.Clear() Change(function() return {} end) end

---------------------------------------------------------------------------
-- The shortest way round: from where you are to the nearest stop, from there to the next
-- nearest, then turning stretches of it around for as long as that saves yards.
---------------------------------------------------------------------------
local ELSEWHERE = 1e6       -- another continent: those stops end up together
local PASSES = 30

function R.Order()
    Change(function(stops)
        local pts, c, n, w = {}, T.WorldPos()
        for i, s in ipairs(stops) do
            local sc, sn, sw = T.ToWorld(s.map, s.x, s.y)
            pts[i] = { sc, sn or 0, sw or 0, stop = s }
        end
        if #pts < 2 then return end
        local start = c and { c, n, w } or table.remove(pts, 1)      -- unknown: from the first stop
        local function Far(a, b)
            if not a or not b then return 0 end
            if a[1] ~= b[1] then return ELSEWHERE end
            local dn, dw = a[2] - b[2], a[3] - b[3]
            return math.sqrt(dn * dn + dw * dw)
        end
        local way = { [0] = start }
        while #pts > 0 do
            local best, least
            for i, p in ipairs(pts) do
                local d = Far(way[#way], p)
                if not least or d < least then best, least = i, d end
            end
            way[#way + 1] = table.remove(pts, best)
        end
        for _ = 1, PASSES do
            local better = false
            for i = 1, #way - 1 do
                for j = i + 1, #way do
                    local was = Far(way[i - 1], way[i]) + Far(way[j], way[j + 1])
                    local now = Far(way[i - 1], way[j]) + Far(way[i], way[j + 1])
                    if now < was - 0.01 then
                        local a, b = i, j
                        while a < b do way[a], way[b] = way[b], way[a]; a, b = a + 1, b - 1 end
                        better = true
                    end
                end
            end
            if not better then break end
        end
        local out = {}
        for i = start.stop and 0 or 1, #way do out[#out + 1] = way[i].stop end
        return out
    end)
end

---------------------------------------------------------------------------
-- Saving and sharing
---------------------------------------------------------------------------
local function CleanName(name)
    name = Way.Clean(name)
    return name and strtrim(name:sub(1, MAX_NAME)) or nil
end

-- What somebody else's text or an older save holds: only stops that are places.
local function Check(list)
    local out, bad = {}, 0
    if type(list) ~= "table" then return out, bad end
    for i = 1, MAX_STOPS do
        local s = list[i]
        if s == nil then break end
        local t = type(s) == "table" and Way.Target(s.map, s.x, s.y)
        if t then out[#out + 1] = { map = t.map, x = t.x, y = t.y, name = type(s.name) == "string" and Way.Clean(s.name) or nil }
        else bad = bad + 1 end
    end
    return out, bad
end

function R.Save(name)
    name = CleanName(name)
    local stops = Check(Route().stops)
    if not name then return nil, "Type a name first." end
    if #stops == 0 then return nil, "There are no stops to save." end
    Saved()[name] = stops
    return name
end

function R.Load(name)
    local stops = Check(Saved()[name])
    if #stops == 0 then return false end
    local t = Way.Get()
    if t and t.route then Way.Clear() end
    local r = Route()
    r.stops, r.at, r.last = stops, nil, nil
    Redraw()
    return true
end

function R.Share(name, stops)
    local list = {}
    for i, s in ipairs(stops) do
        list[i] = { map = s.map, x = math.floor(s.x * 1e4 + 0.5) / 1e4, y = math.floor(s.y * 1e4 + 0.5) / 1e4, name = s.name }
    end
    return CF.Profiles.Pack(TAG, { name = name, stops = list })
end

-- A shared route is saved under its name; lines of coordinates go at the end of this one.
-- Returns what was done, or nil and why not.
function R.Take(text)
    local t, why = CF.Profiles.Unpack(TAG, text)
    if t then
        local stops, bad = Check(t.stops)
        if #stops == 0 then return nil, "There are no stops in it that this game knows." end
        local base, n = CleanName(t.name) or "Shared route", 2
        local name = base
        while Saved()[name] do name = base:sub(1, MAX_NAME - 4) .. " " .. n; n = n + 1 end
        Saved()[name] = stops
        Redraw()
        return ('"%s" saved, %d stops%s.'):format(name, #stops, bad > 0 and (", %d left out"):format(bad) or "")
    end
    if why == "broken" then return nil, "The text is damaged or cut off. Copy all of it and try again." end
    local list, wrong = Way.Read(text or "")
    if #list == 0 then return nil, "Nothing to take in" .. (wrong and ": " .. wrong or "") .. "." end
    return ("%d stops added%s."):format(R.Add(list), wrong and ", but " .. wrong or "")
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverRoute", UIParent, "BackdropTemplate")
    w:SetSize(560, 500)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverRoute")

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Route")
    W.Button(w, "x", 22, 20, function() w:Hide() end):SetPoint("TOPRIGHT", -8, -8)
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 70, 14, nil, 40)

    local function Tell(text, bad) w.hint:SetText(bad and W.C(W.YELLOW, text) or text or "") end
    w.Tell = Tell
    local function Row(y, x, list)
        for _, b in ipairs(list) do
            local button = W.Button(w, b[1], b[2], 22, function() Tell(""); b[3]() end)
            button:SetPoint("TOPLEFT", x, -y)
            if b[4] then W.Tooltip(button, b[4]) end
            w[b[5] or b[1]] = button
            x = x + b[2] + 6
        end
        return x
    end

    Row(38, 14, {
        { "Go", 60, function() if w.picked then R.Go(w.picked) else R.Next() end end, "To the stop you picked in the list." },
        { "Next", 60, R.Next },
        { "Back", 60, R.Back },
        { "Nearest", 70, R.Nearest, "Go on from the stop closest to you." },
        { "Shortest order", 110, function() R.Order(); w.picked = nil; w:Refresh() end,
            "Puts the stops in an order that's short to run from where you are. As the crow flies: it doesn't know hills or walls." },
    })

    local COLUMNS = { { 26, "RIGHT" }, { 220, flex = true }, { 150 }, { 70, "RIGHT" } }
    w.list = W.List(w, COLUMNS, 20, 11)
    w.list:SetPoint("TOPLEFT", 14, -68)
    w.list:SetPoint("TOPRIGHT", -14, -68)

    Row(296, 14, {
        { "Up", 44, function() if w.picked and R.Move(w.picked, -1) then w.picked = w.picked - 1; w:Refresh() end end },
        { "Down", 54, function() if w.picked and R.Move(w.picked, 1) then w.picked = w.picked + 1; w:Refresh() end end },
        { "Remove", 70, function()
            if not w.picked then return end
            R.Remove(w.picked)
            if not Route().stops[w.picked] then w.picked = #Route().stops > 0 and #Route().stops or nil end
            w:Refresh()
        end },
        { "Add where I am", 110, function()
            local map, x, y = T.Where()
            if x then R.Add({ { map = map, x = x, y = y } }) else Tell("The game doesn't say where you are here.", true) end
        end },
        { "Add the waypoint", 116, function()
            local t = Way.Get()
            if t and not t.route then R.Add({ t }) else Tell("There's no waypoint set.", true) end
        end },
        { "Clear", 60, function()
            if #Route().stops > 0 then W.Confirm("Take every stop off the route?", "Clear", function() w.picked = nil; R.Clear() end) end
        end },
    })

    w.name = W.EditBox(w, 180, "Name of the route")
    w.name:SetPoint("TOPLEFT", 14, -330)
    Row(330, 204, {
        { "Save", 60, function()
            local name, why = R.Save(w.name:GetText())
            if name then w.kept = name; w:Refresh(); Tell('"' .. name .. '" saved.') else Tell(why, true) end
        end, "One with the same name is replaced." },
        { "Load", 60, function() if w.kept and R.Load(w.kept) then w.picked = nil; w.name:SetText(w.kept); w:Refresh() end end,
            "Takes the place of the stops above." },
        { "Share", 60, function()
            local stops = w.kept and Saved()[w.kept]
            if stops then W.TextBox("Share " .. w.kept, "Press Ctrl-C to copy it.", R.Share(w.kept, stops))
            else Tell("Save the route, then pick it below.", true) end
        end },
        { "Take in", 70, function()
            W.TextBox("Take In A Route", "Paste a shared route, or coordinates with one place per line: Durotar 52.3 41.8 Name", "", function(text)
                local done, why = R.Take(text)
                if not done then return why end
                Tell(done)
            end)
        end, nil, "Import" },
        { "Delete", 60, function()
            local name = w.kept
            if name then W.Confirm(('Delete the route "%s"?'):format(name), "Delete", function() Saved()[name] = nil; w.kept = nil; w:Refresh() end) end
        end },
    })
    w.saved = W.List(w, { { 300, flex = true }, { 90, "RIGHT" } }, 20, 6)
    w.saved:SetPoint("TOPLEFT", 14, -362)
    w.saved:SetPoint("TOPRIGHT", -14, -362)

    function w:Refresh()
        local r, rows = Route(), {}
        if self.picked and not r.stops[self.picked] then self.picked = nil end
        for i, s in ipairs(r.stops) do
            local yards = T.Yards(s.map, s.x, s.y)
            local here = i == r.at
            rows[i] = {
                cols = { here and ">" or tostring(i), Label(s), Way.Spot(s.map, s.x, s.y), yards and ("%d yd"):format(yards) or "" },
                r = here and 0.4 or nil, g = here and 0.95 or nil, b = here and 0.5 or nil, mark = i == self.picked,
                onClick = function() self.picked = i; self:Refresh() end,
            }
        end
        self.list:SetData(rows, "No stops yet. Set a waypoint and add it, or take in a list of coordinates.")
        local names, kept = {}, {}
        for name in pairs(Saved()) do names[#names + 1] = name end
        table.sort(names)
        for i, name in ipairs(names) do
            kept[i] = { cols = { name, #Saved()[name] .. " stops" }, mark = name == self.kept,
                onClick = function() self.kept = name; self:Refresh() end }
        end
        self.saved:SetData(kept, "Saved routes are listed here.")
    end
    w:SetScript("OnShow", function() w:Refresh() end)
    w:SetScript("OnUpdate", function(self, elapsed)          -- the yards
        self.wait = (self.wait or 2) - elapsed
        if self.wait <= 0 then self.wait = 2; self:Refresh() end
    end)
    return w
end

function R.Open()
    if not feature.active then return Say("switch Routes on first, in /cf > Map & Travel > Waypoint.") end
    window = window or MakeWindow()
    window:Show()
    W.ApplySkin()
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
-- Several places at once after /way
local function Many(list)
    local first = #Route().stops + 1
    local n = R.Add(list)
    if n == 0 then return end
    Say(("%d stops added. /way route shows them."):format(n))
    if not Route().at then R.Go(first) end
end

for word, fn in pairs({ route = R.Open, next = R.Next, back = R.Back, nearest = R.Nearest }) do
    Way.words[word] = function()
        if feature.active then fn() else Say("switch Routes on first, in /cf > Map & Travel > Waypoint.") end
    end
end
T.commands.route = Way.words.route
tinsert(T.usage, "/cf map route")
tinsert(Way.arrived, function(t) Reached(t) end)
tinsert(Way.cleared, function(t) if feature.active then LetGo(t) end end)

feature = CF:NewFeature("map", {
    key = "routes", label = "Routes", page = "waypoint", group = "Waypoint",
    tip = "Several stops, one after another: put them in order, save them by name, share them as text. Pasting several /way lines "
        .. "makes one. Needs Waypoint arrow. Click the arrow for the next stop.",
    options = {
        { key = "auto", label = "Go on by itself when you reach a stop", default = true },
        { key = "loop", label = "Start over after the last stop", default = false },
        { label = "Open the route", kind = "button", click = function() R.Open() end },
    },
    Enable = function() Way.Next, Way.Many = function() if Route().at then R.Next() end end, Many end,
    Disable = function()
        Way.Next, Way.Many = nil, nil
        if window then window:Hide() end
    end,
})
