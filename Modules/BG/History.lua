-- PvP: battleground results. This file keeps each match you play and has the page with all of them.
--
-- For the other files here:
--   CF.BG.Here()             the battleground you're in: its instance ID and name, or nil
--   CF.BG.AskScores(apart)   asks the server for the scoreboard, unless that was done in the last `apart` seconds
--   CF.BG.MySide()           0 Horde, 1 Alliance: the team you're on in this match, as the scoreboard counts them
--
-- The scoreboard's numbers are hidden from addons while a match runs. They can be read once it's over, sometimes a
-- moment later, so they're asked for until they come. What never comes stays nil, which the page shows as unknown.
-- Other players' names are never kept.
--
-- Saved for the account:
--   db.matches[charKey] = { name, class, list = { record, ... } newest first }         charKey as in Time Played
--   record = { t = when you came in (server time), map, name, result = "won"|"lost"|"draw"|"left" or nil (unknown),
--       secs = how long the match lasted, side = 0|1, late = true (came in while it ran) | false | nil (unknown),
--       kills, deaths, hks, honor, damage, healing, stats = { { name, value }, ... }, level,
--       score = { Alliance, Horde, last = true when it's the last one seen, not the final one }, team = { mine, theirs } }
-- The match you're in is char.match = { r = record, seen, began (server times), over = true once it's in the list }, so
-- it survives a reload.

local _, CF = ...
local W, Plain, BG = CF.W, CF.Plain, CF.BG
local M = CF.modules.bg

local LIMIT = 300               -- matches kept per character
local FORGOTTEN = 24 * 3600     -- a match last seen longer ago than this says nothing about how it ended
local TRIES = 20                -- seconds to keep asking for the numbers after the end

local history                   -- the feature
local S                         -- the match (char.match)

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end
local function PvP(name, ...) return Ask(C_PvP and C_PvP[name], ...) end
local function Now() return Num(GetServerTime and GetServerTime()) or time() end

function BG.Here()
    local name, kind, _, _, _, _, _, map = GetInstanceInfo()
    map = Num(map)
    if Plain(kind) == "pvp" and map then return map, Text(name) or "Battleground " .. map end
end

function BG.MySide()
    local side = Ask(GetBattlefieldArenaFaction)
    if side == 0 or side == 1 then return side end
    return Plain((UnitFactionGroup("player"))) == "Horde" and 0 or 1
end

local askedAt
function BG.AskScores(apart)
    local now = GetTime()
    if not RequestBattlefieldScoreData or askedAt and now - askedAt < apart then return end
    askedAt = now
    RequestBattlefieldScoreData()
end

---------------------------------------------------------------------------
-- What's saved
---------------------------------------------------------------------------
local function CharKey()
    local full = CF.PlayerName()
    return full and CF.KeyName(full) .. "-" .. (CF.Ruleset() or "")
end

local function Matches()
    if type(M.db.matches) ~= "table" then M.db.matches = {} end
    return M.db.matches
end

local function Keep(r)
    local key = CharKey()
    if not key then return end
    local all = Matches()
    local mine = all[key]
    if type(mine) ~= "table" or type(mine.list) ~= "table" then mine = { list = {} }; all[key] = mine end
    mine.name, mine.class = CF.PlayerName(), Plain((select(2, UnitClass("player"))))
    table.insert(mine.list, 1, r)
    while #mine.list > LIMIT do table.remove(mine.list) end
end

-- After a reload the saved list and the saved match no longer share the record.
local function Relink()
    if not (S and S.over) then return end
    local mine = Matches()[CharKey() or ""]
    for _, r in ipairs(mine and mine.list or {}) do
        if r.t == S.r.t and r.map == S.r.map then S.r = r return end
    end
end

---------------------------------------------------------------------------
-- Reading a match
---------------------------------------------------------------------------
local FIELDS = { killingBlows = "kills", deaths = "deaths", honorableKills = "hks", honorGained = "honor",
    damageDone = "damage", healingDone = "healing" }

local function MyLine()
    local get = C_PvP and C_PvP.GetScoreInfoByPlayerGuid
    local guid = Text(UnitGUID("player"))
    local info = get and guid and Ask(get, guid)
    if type(info) == "table" then return info end
    get = C_PvP and C_PvP.GetScoreInfo
    local me = CF.PlayerName()
    for i = 1, get and me and Ask(GetNumBattlefieldScores) or 0 do
        info = Ask(get, i)
        if type(info) == "table" and Text(info.name) == me then return info end
    end
end

-- Takes over every number that can be read now. True when none of them is hidden.
local function ReadMine(r)
    local info = MyLine()
    if not info then return false end
    local whole = true
    for from, to in pairs(FIELDS) do
        local v = Num(info[from])
        if v then r[to] = v else whole = false end
    end
    local stats = Plain(info.stats)
    if type(stats) ~= "table" then return false end
    local out = {}
    for _, s in ipairs(stats) do
        local name, v = Text(s.name), Num(s.pvpStatValue)
        if name and v then out[#out + 1] = { name, v, Num(s.orderIndex) or #out } elseif name then whole = false end
    end
    if #out > 0 then
        table.sort(out, function(a, b) return a[3] < b[3] end)
        for _, s in ipairs(out) do s[3] = nil end
        r.stats = out
    end
    return whole
end

-- The two bars at the top of the screen: left is the Alliance. Not every battleground has them.
local function ReadScore(r, final)
    local U = C_UIWidgetManager
    local get = U and U.GetDoubleStatusBarWidgetVisualizationInfo
    if not get then return end
    local function Try(id)
        local info = Ask(get, id)
        if type(info) ~= "table" then return end
        local top, a, h = Num(info.leftBarMax), Num(info.leftBarValue), Num(info.rightBarValue)
        if not (top and top > 0 and a and h) then return end
        r.score = { a, h, last = not final or nil }
        return true
    end
    local set = Ask(U.GetTopCenterWidgetSetID)
    local kind = Enum and Enum.UIWidgetVisualizationType and Enum.UIWidgetVisualizationType.DoubleStatusBar or 3
    for _, w in ipairs(set and Ask(U.GetAllWidgetsBySetID, set) or {}) do
        if Plain(w.widgetType) == kind and Try(Plain(w.widgetID)) then return end
    end
    for id in pairs(BG.SCORE_WIDGETS) do if Try(id) then return end end
end

local function ReadTeams(r)
    r.side = BG.MySide()
    local mine, theirs = PvP("GetTeamInfo", r.side), PvP("GetTeamInfo", 1 - r.side)
    local a, b = mine and Num(mine.size), theirs and Num(theirs.size)
    if a and b and a + b > 0 then r.team = { a, b } end
end

---------------------------------------------------------------------------
-- Start and end
---------------------------------------------------------------------------
local WAITING, STARTUP, ENGAGED, COMPLETE = 1, 2, 3, 5      -- Enum.PvPMatchState

local function Changed()
    if CF.RefreshCurrent then CF.RefreshCurrent() end
end

local function Drop() S, M.char.match = nil, nil end

local function Result(winner, side)
    if not winner then return nil end
    if winner == side then return "won" elseif winner == 1 - side then return "lost" end
    return "draw"
end

local RESULT = {        -- label, color, and how it's said in a sentence
    won = { "Won", { 0.45, 0.85, 0.45 }, "won" }, lost = { "Lost", { 0.92, 0.42, 0.40 }, "lost" },
    draw = { "Draw", { 0.85, 0.80, 0.55 }, "ended in a draw" }, left = { "Left early", { 0.60, 0.63, 0.67 }, "left early" },
}
local UNKNOWN = { "Unknown", { 0.60, 0.63, 0.67 }, "ended" }

local function Count(n) return n and (BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)) end
local function Clock(secs)
    if not secs then return nil end
    if secs >= 3600 then return ("%d:%02d:%02d"):format(secs / 3600, secs / 60 % 60, secs % 60) end
    return ("%d:%02d"):format(secs / 60, secs % 60)
end

local function Say(r)
    local text = ("%s: %s"):format(r.name, (RESULT[r.result] or UNKNOWN)[3])
    if r.secs then text = text .. " after " .. Clock(r.secs) end
    if r.kills and r.deaths then text = text .. (", %d killing blows, %d deaths"):format(r.kills, r.deaths) end
    if r.honor then text = text .. (", %s honor"):format(Count(r.honor)) end
    CF.Print(text .. ".", "Battlegrounds")
end

-- Gone before the end. How it went on isn't known, so it's neither a win nor a loss.
local function Leave()
    if not S then return end
    local r = S.r
    if not S.over and Now() - (S.seen or 0) < FORGOTTEN then
        r.result = "left"
        r.secs = S.began and math.max(0, S.seen - S.began) or nil
        Keep(r)
    elseif S.untold and history:Opt("say") then Say(r) end
    Drop()
    Changed()
end

-- Asked for again and again until every number is there, or the time is up.
local function Fill(f)
    if not (S and S.over) then return end
    local r = S.r
    if not r.result then r.result = Result(Num(PvP("GetActiveMatchWinner")), r.side) end
    local whole = ReadMine(r) and r.result ~= nil
    if S.untold and (whole or f.tries <= 0) then
        S.untold = nil
        if f:Opt("say") then Say(r) end
        Changed()
    end
    return whole
end

local function FillSoon(f)
    if f.filling then return end
    f.filling = true
    f:After(1, function()
        f.filling = nil
        f.tries = f.tries - 1
        if Fill(f) or not (S and S.over) or f.tries <= 0 then return end
        BG.AskScores(0)
        FillSoon(f)
    end)
end

local function Finish(f, winner, secs)
    if not S or S.over then return end
    local r = S.r
    ReadTeams(r)
    ReadScore(r, true)
    r.result = Result(Num(winner) or Num(PvP("GetActiveMatchWinner")), r.side)
    secs = Num(secs) or Num(PvP("GetActiveMatchDuration"))
    r.secs = secs and secs > 0 and secs or nil
    S.over, S.untold = true, true
    Keep(r)
    ReadMine(r)
    f.tries = TRIES
    BG.AskScores(0)
    FillSoon(f)
    Changed()
end

-- Every few seconds during a match: enough to know what was, should you leave.
local function Look(f)
    if not S then return end
    local now = Now()
    S.seen = now
    if S.over then return end
    local r = S.r
    local state, secs = Num(PvP("GetActiveMatchState")), Num(PvP("GetActiveMatchDuration")) or 0
    if state == COMPLETE then return Finish(f) end
    if state == ENGAGED and secs > 0 then S.began = now - secs end
    if S.entered then           -- came in through a loading screen just now: was it running already?
        if state == WAITING or state == STARTUP then r.late, S.entered = false, nil
        elseif S.began then r.late, S.entered = S.began < r.t - 15, nil end
    end
    ReadTeams(r)
    ReadScore(r)
end

-- The same match as the saved one? Two in a row can be the same battleground.
local function Same(map)
    if S.r.map ~= map then return false end
    local state, secs = Num(PvP("GetActiveMatchState")), Num(PvP("GetActiveMatchDuration")) or 0
    if S.over then return not (state == WAITING or state == STARTUP or state == ENGAGED) end
    if S.began then
        if state == WAITING or state == STARTUP then return false end
        if state == ENGAGED and secs > 0 then return math.abs(Now() - secs - S.began) < 60 end
    end
    return Now() - S.seen < 1800
end

local LISTEN        -- what's only heard inside a battleground
local function Listen(f, on)
    if on == (f.listening or false) then return end
    f.listening = on
    for event, fn in pairs(LISTEN) do if on then CF.On(event, fn) else CF.Off(event, fn) end end
    if f.ticker then f.ticker:Cancel(); f.ticker = nil end
    if on then
        f.ticker = f:Every(5, function()
            Look(f)
            if S and not S.over then BG.AskScores(30) end
        end)
    end
end

-- entered: through a loading screen that was neither a login nor a reload
local function Place(f, entered)
    local map, name = BG.Here()
    if S and not (map and Same(map)) then Leave() end
    if map and not S then
        local now = Now()
        S = { seen = now, entered = entered or nil,
            r = { t = now, map = map, name = name, level = Num(UnitLevel("player")), side = BG.MySide() } }
        M.char.match = S
    end
    Listen(f, map ~= nil)
    if not map then return end
    Look(f)
    if S.over and not f.filling then f.tries = f.tries or 5; if not Fill(f) then FillSoon(f) end end
end

-- The scoreboard's event can come every frame while the game's own window is open.
local function Scores()
    local f = history
    if f.reading or not S then return end
    f.reading = true
    f:After(0.5, function()
        f.reading = nil
        if not S then return end
        if S.over then Fill(f) else ReadMine(S.r) end
    end)
end

LISTEN = {
    UPDATE_BATTLEFIELD_SCORE = Scores,
    ADDON_RESTRICTION_STATE_CHANGED = Scores,
    PVP_MATCH_COMPLETE = function(winner, secs) Finish(history, winner, secs) end,
    PVP_MATCH_STATE_CHANGED = function() Look(history) end,
}

history = CF:NewFeature("bg", {
    key = "bgHistory", label = "Battleground History", page = "battles",
    tip = "Keeps how each battleground went: won or lost, how long it took, your kills, deaths, honor, damage, healing and what you did for the "
        .. "objective. The game shows addons the numbers only after the match. The last 300 of each character are kept, without other players' names.",
    options = {
        { key = "say", label = "Say the result in chat at the end", default = true, tip = "Only you see it." },
        { label = "Open your history", kind = "button", click = function() CF.Open("bg", "history") end },
    },
    events = {
        PLAYER_ENTERING_WORLD = function(f, login, reload) Place(f, Plain(login) == false and Plain(reload) == false) end,
        ZONE_CHANGED_NEW_AREA = function(f) Place(f) end,
    },
    Enable = function(f)
        f.reading, f.filling, f.tries = nil, nil, nil
        local s = M.char.match
        S = type(s) == "table" and type(s.r) == "table" and s.r.t and s.r.map and s.seen and s or nil
        if S then S.entered = nil end
        Relink()
        if BG.Here() then Place(f) end
    end,
    -- Whatever happens to a running match from here isn't seen
    Disable = function(f) Listen(f, false); if S and not S.over then Drop() end end,
})

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
local COLUMNS = { { 92 }, { 130, flex = true }, { 66 }, { 52, "RIGHT" }, { 40, "RIGHT" }, { 50, "RIGHT" }, { 54, "RIGHT" } }
local LABELS = { "When", "Battleground", "Result", "Length", "Kills", "Deaths", "Honor" }
local SORT = {
    function(r) return r.t end, function(r) return r.name end, function(r) return r.result or "" end, function(r) return r.secs end,
    function(r) return r.kills end, function(r) return r.deaths end, function(r) return r.honor end,
}
local view = { who = "me", place = "all", by = 1, up = false }

local function Shown(place)
    local out, me = {}, CharKey()
    for key, c in pairs(Matches()) do
        if type(c) == "table" and type(c.list) == "table" and (view.who == "all" or key == me) then
            for _, r in ipairs(c.list) do
                if place == "all" or r.name == place then out[#out + 1] = { r = r, who = c.name or key, class = c.class } end
            end
        end
    end
    return out
end

-- Unknown values stand at the end whichever way it's sorted.
local function Sort(rows)
    local get, up = SORT[view.by], view.up
    table.sort(rows, function(a, b)
        local x, y = get(a.r), get(b.r)
        if x == y then return a.r.t > b.r.t end
        if x == nil or y == nil then return y == nil end
        if up then return x < y end
        return x > y
    end)
end

local function Tip(tt, e)
    local r = e.r
    local how = RESULT[r.result] or UNKNOWN
    tt:SetText(r.name, 1, 1, 1)
    tt:AddLine(date("%b %d %Y, %H:%M", r.t) .. ", " .. e.who .. (r.level and (" (level %d)"):format(r.level) or ""), 0.8, 0.8, 0.8)
    tt:AddLine(how[1], how[2][1], how[2][2], how[2][3])
    if r.late then tt:AddLine("You came in while it was running.", 0.6, 0.6, 0.6) end
    local function Line(label, v)
        if v then tt:AddDoubleLine(label, v, 0.7, 0.7, 0.7, 1, 1, 1) else tt:AddDoubleLine(label, "unknown", 0.7, 0.7, 0.7, 0.5, 0.5, 0.5) end
    end
    if r.score then
        Line(r.score.last and "Last score seen, Alliance to Horde" or "Final score, Alliance to Horde", ("%d to %d"):format(r.score[1], r.score[2]))
    end
    if r.team then Line("Players, your team and theirs", ("%d and %d"):format(r.team[1], r.team[2])) end
    Line("Length", Clock(r.secs))
    Line("Killing blows", Count(r.kills))
    Line("Deaths", Count(r.deaths))
    Line("Honorable kills", Count(r.hks))
    Line("Honor", Count(r.honor))
    Line("Damage", Count(r.damage))
    Line("Healing", Count(r.healing))
    for _, s in ipairs(r.stats or {}) do Line(s[1], Count(s[2])) end
end

local function Totals(rows)
    local t = { won = 0, lost = 0, draw = 0, left = 0, unknown = 0, honor = 0, secs = 0, timed = 0 }
    for _, e in ipairs(rows) do
        local r = e.r
        local k = r.result or "unknown"
        t[k] = t[k] + 1
        if r.honor then t.honor, t.paid = t.honor + r.honor, true end
        if r.secs and k ~= "left" then t.secs, t.timed = t.secs + r.secs, t.timed + 1 end
    end
    t.done = t.won + t.lost + t.draw
    return t
end
BG.HistoryTotals = Totals

local function Hex(class)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class or ""]
    return c and ("%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255) or W.GREY
end

local places = { { "all", "All" } }     -- what the battleground menu lists, filled at every refresh

local function Build(p)
    p.switch = W.Check(p, "Keep my battleground results", function() return history.db and history.db.on end,
        function(v) history:Set(v) end, nil, function() CF.RefreshCurrent() end)
    p.switch:SetPoint("TOPLEFT", 0, -2)
    local function Again() CF.RefreshCurrent() end
    p.place = W.Pick(p, "Battleground", places, function() return view.place end, function(v) view.place = v end, Again)
    p.place:SetPoint("TOPLEFT", 0, -34)
    p.who = W.Choice(p, "Of", { { "me", "This character" }, { "all", "All characters" } }, function() return view.who end,
        function(v) view.who, view.place = v, "all" end, Again)
    p.who:SetPoint("TOPLEFT", 290, -34)

    local row = CreateFrame("Frame", nil, p)
    row:SetPoint("TOPLEFT", 0, -66)
    row:SetPoint("TOPRIGHT", 0, -66)
    row:SetHeight(50)
    p.tiles = {}
    for i, label in ipairs({ "Played", "Won", "Win Rate", "Average Length", "Honor" }) do
        local t = CreateFrame("Frame", nil, row, "BackdropTemplate")
        t:SetHeight(50)
        W.Flat(t, 1, 1, 1, 0.03, 1, 1, 1, 0.08)
        t.value = W.Text(t, 16, 1, 1, 1, "semibold")
        t.value:SetPoint("TOP", 0, -9)
        t.label = W.Text(t, 11, unpack(W.TEXT2))
        t.label:SetPoint("BOTTOM", 0, 7)
        t.label:SetText(label)
        p.tiles[i] = t
    end
    W.StretchTiles(row, p.tiles)

    p.head = W.ListHeader(p, COLUMNS, LABELS, function(c)
        if view.by == c then view.up = not view.up else view.by, view.up = c, c == 2 or c == 3 end
        CF.RefreshCurrent()
    end)
    p.head:SetPoint("TOPLEFT", 0, -124)
    p.head:SetPoint("TOPRIGHT", 0, -124)
    p.list = W.List(p, COLUMNS, 21, 8)
    p.list:SetPoint("TOPLEFT", 0, -150)
    p.list:SetPoint("BOTTOMRIGHT", 0, 34)

    p.clear = W.Button(p, "Clear history", 110, 22, function()
        local rows = Shown(view.place)
        if #rows == 0 then return end
        local gone = {}
        for _, e in ipairs(rows) do gone[e.r] = true end
        W.Confirm(#rows == 1 and "Delete the battleground result listed here? It can't be brought back."
            or ("Delete the %d battleground results listed here? They can't be brought back."):format(#rows), "Delete", function()
            for _, c in pairs(Matches()) do
                for i = #(c.list or {}), 1, -1 do if gone[c.list[i]] then table.remove(c.list, i) end end
            end
            view.place = "all"
            CF.RefreshCurrent()
        end)
    end)
    p.clear:SetPoint("BOTTOMRIGHT")
    W.Tooltip(p.clear, "Deletes the results listed above, after asking. The menus at the top pick which those are.")
    p.note = W.Text(p, 11, unpack(W.TEXT2))
    p.note:SetPoint("BOTTOMLEFT", 0, 5)
    p.note:SetPoint("BOTTOMRIGHT", -122, 5)
    p.note:SetWordWrap(false)
end

local function Refresh(p)
    -- The battlegrounds there are results of
    local seen, names = {}, {}
    for _, e in ipairs(Shown("all")) do
        if not seen[e.r.name] then seen[e.r.name] = true; names[#names + 1] = e.r.name end
    end
    table.sort(names)
    for i = #places, 2, -1 do places[i] = nil end
    for i, name in ipairs(names) do places[i + 1] = { name, name } end
    if not seen[view.place] then view.place = "all" end
    p.switch.Refresh(); p.place.Refresh(); p.who.Refresh()

    local rows = Shown(view.place)
    local t = Totals(rows)
    local function Tile(i, text) p.tiles[i].value:SetText(text) end
    Tile(1, #rows)
    Tile(2, t.won)
    Tile(3, t.done > 0 and ("%d%%"):format(t.won / t.done * 100 + 0.5) or "-")
    Tile(4, t.timed > 0 and Clock(t.secs / t.timed) or "-")
    Tile(5, t.paid and Count(t.honor) or "-")

    Sort(rows)
    local data = {}
    for i, e in ipairs(rows) do
        local r = e.r
        local how = RESULT[r.result] or UNKNOWN
        local c = how[2]
        data[i] = { tip = function(tt) Tip(tt, e) end, cols = {
            date("%b %d, %H:%M", r.t), r.name .. (view.who == "all" and "  " .. W.C(Hex(e.class), e.who) or ""),
            W.C(("%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255), how[1]),
            Clock(r.secs) or "?", Count(r.kills) or "?", Count(r.deaths) or "?", Count(r.honor) or "?",
        } }
    end
    p.head:Sorted(view.by, view.up)
    p.list:SetData(data, history.active and "Nothing yet. Each battleground you play is added here when it ends."
        or "Switched off. Switch on Keep my battleground results at the top, and each battleground you play is added here when it ends.")
    p.clear:SetAlpha(#rows > 0 and 1 or 0.4)
    local note = {}
    if t.lost > 0 then note[#note + 1] = t.lost .. " lost" end
    if t.draw > 0 then note[#note + 1] = t.draw == 1 and "1 draw" or t.draw .. " draws" end
    if t.left > 0 then note[#note + 1] = t.left .. " left early" end
    if t.unknown > 0 then note[#note + 1] = t.unknown .. " unknown" end
    local text = table.concat(note, ", ")
    if #rows > 0 then text = text .. (text ~= "" and ". " or "") .. "Hover over a match for the rest." end
    p.note:SetText(text)
end

M.pages[#M.pages + 1] = CF.FeaturePage("bg", { key = "battles", label = "Battles" })
M.pages[#M.pages + 1] = { key = "history", label = "History", build = Build, refresh = Refresh }

BG.commands.history = function() CF.Open("bg", "history") end
BG.usage[#BG.usage + 1] = "history  - your battleground results"
