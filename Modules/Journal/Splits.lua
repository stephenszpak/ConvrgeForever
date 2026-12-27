-- Journal: splits. The time at each boss next to your best run, your average or your last one:
-- green is ahead, red behind. Runs and best times are kept by Runs.lua.

local _, CF = ...
local W = CF.W
local J = CF.Journal
local Clock = J.RunClock

local GREY, GOLD = { 0.6, 0.6, 0.6 }, "ffcc33"

local splits, box
local rows, dirty = {}, true
local ref                   -- { secs, at = { [name] = seconds }, order = { names }, what }
local byHand                -- true / false after /cf splits, for this run only
local shownFor

---------------------------------------------------------------------------
-- What to compare with
---------------------------------------------------------------------------
local WHAT = { best = "best", average = "average", last = "last run" }

local function FromList(list, secs, what)
    local r = { at = {}, order = {}, secs = secs, what = what }
    for _, b in ipairs(list) do
        local name, at = b.name or b[1], b.at or b[2]
        if at then r.order[#r.order + 1] = name; r.at[name] = at end
    end
    return r
end

-- Whole runs only: one that started half way has nothing to say about time.
function J.SplitsRef(key, how, skip)
    if how == "best" then
        local best = J.RunBest(key)
        return best and best.secs and best.bosses and FromList(best.bosses, best.secs, WHAT.best) or nil
    end
    local runs = {}
    for _, r in ipairs(J.RunLog(key)) do if r.done and not r.part and r.started ~= skip then runs[#runs + 1] = r end end
    if #runs == 0 then return nil end
    if how == "last" then return FromList(runs[1].bosses, runs[1].secs, WHAT.last) end
    local sum, n, total = {}, {}, 0
    for _, r in ipairs(runs) do
        total = total + r.secs
        for _, b in ipairs(r.bosses) do
            if b.at then sum[b.name] = (sum[b.name] or 0) + b.at; n[b.name] = (n[b.name] or 0) + 1 end
        end
    end
    local list = {}
    for name, s in pairs(sum) do list[#list + 1] = { name, math.floor(s / n[name]) } end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
    return FromList(list, math.floor(total / #runs), WHAT.average)
end

-- Your fastest time for each part, put together in the best run's order. nil when one is missing.
function J.SplitsIdeal(key)
    local best = J.RunBest(key)
    if not (best and best.parts and best.bosses and #best.bosses > 0) then return nil end
    local prev, total = "", 0
    for _, b in ipairs(best.bosses) do
        local secs = best.parts[prev .. ">" .. b[1]]
        if not secs then return nil end
        total, prev = total + secs, b[1]
    end
    return total
end

local function Delta(d) return W.C(d <= 0 and W.GREEN or W.RED, Clock(d, true)) end

---------------------------------------------------------------------------
-- The rows
---------------------------------------------------------------------------
-- The order to list bosses in: the ones done as they died, then what's left as in the run compared with.
local function Left(run)
    local out, seen = {}, {}
    for _, name in ipairs(run.order) do seen[name] = true end
    for name in pairs(run.before) do seen[name] = true end
    for _, name in ipairs(ref and ref.order or {}) do if not seen[name] then seen[name] = true; out[#out + 1] = name end end
    if J.RunInstance(run.instance) then
        for _, b in ipairs(J.RunBosses(run)) do if not seen[b.name] then out[#out + 1] = b.name end end
    end
    return out
end

local clockRow, nextRow, nextAt
local function Build(f, run)
    rows, nextRow, nextAt = {}, nil, nil
    rows[1] = { label = run.name, text = { W.AccentForText() }, value = W.C(W.GREY, ref and "against " .. ref.what or "nothing to compare yet"),
        click = function() J.OpenRuns(run.instance) end }
    local gold = run.gold or {}
    for _, name in ipairs(run.order) do
        local at, was = run.bosses[name], ref and ref.at[name]
        local part = run.parts and run.parts[name]
        rows[#rows + 1] = { label = gold[name] and W.C(GOLD, name) or name, value = (was and Delta(at - was) .. "  " or "") .. Clock(at),
            tip = function(tt)
                tt:SetText(name, 1, 1, 1)
                if part then tt:AddDoubleLine("This part took", Clock(part), 0.7, 0.7, 0.7, 1, 1, 1) end
                if gold[name] then tt:AddLine(("Your fastest yet for this part, it was %s."):format(Clock(gold[name])), 1, 0.8, 0.2, true) end
                if was then tt:AddDoubleLine("Then, at " .. ref.what, Clock(was), 0.7, 0.7, 0.7, 1, 1, 1) end
            end }
    end
    if not run.done then
        for i, name in ipairs(Left(run)) do
            if i > f:Opt("ahead") then break end
            local at = ref and ref.at[name]
            local row = { label = name, text = i > 1 and GREY or nil, value = at and W.C(W.GREY, Clock(at)) or "" }
            rows[#rows + 1] = row
            if i == 1 and at then nextRow, nextAt = row, at end
        end
    end
    clockRow = { label = "Time", text = { W.AccentForText() } }
    rows[#rows + 1] = clockRow
    if f:Opt("ideal") then
        local best = J.SplitsIdeal(run.instance)
        if best then
            rows[#rows + 1] = { label = "Best possible", text = GREY, value = Clock(best), tip = function(tt)
                tt:SetText("Best possible", 1, 1, 1)
                tt:AddLine("Your fastest time for each part, added up.", 0.8, 0.8, 0.8, true)
            end }
        end
    end
end

local function Wanted(f, run, inside)
    if not (run and inside) then return false end
    if byHand ~= nil then return byHand end
    return f:Opt("auto") and f:Opt(run.raid and "raids" or "dungeons") and true or false
end

local last
local function Draw(f)
    if not f.active then return end
    local run, inside = J.RunNow()
    if run and shownFor ~= run.started .. run.instance then
        if not (shownFor and shownFor:match("^%d+") == tostring(run.started)) then byHand = nil end     -- another run, not only a better name for it
        shownFor, dirty = run.started .. run.instance, true
        if byHand == nil and not next(run.bosses) then f.before = nil end
    end
    local show = Wanted(f, run, inside)
    if show then
        if dirty then
            ref = J.SplitsRef(run.instance, f:Opt("against"), run.started) or nil
            if run.record and f:Opt("against") == "best" then ref = f.before end        -- the best is this run now
            f.before = ref
            Build(f, run)
            dirty, last = false, nil
        end
        local secs = J.RunSecs(run)
        if secs ~= last then
            last = secs
            local behind = run.done and ref and ref.secs and Delta(secs - ref.secs) .. "  " or ""
            clockRow.value = behind .. Clock(secs)
            -- Behind the next boss's time already: say so before it dies
            if nextRow then nextRow.value = secs > nextAt and Delta(secs - nextAt) .. "  " .. W.C(W.GREY, Clock(nextAt)) or W.C(W.GREY, Clock(nextAt)) end
            box:Fill(rows)
        end
    end
    box:Show(show)
end

---------------------------------------------------------------------------
-- As text
---------------------------------------------------------------------------
-- A run (from the log, or the one going on) as lines to copy.
function J.SplitsText(run)
    local list = run.bosses
    local live = run.order ~= nil
    if live then
        list = {}
        for _, name in ipairs(run.order) do list[#list + 1] = { name = name, at = run.bosses[name] } end
    end
    local best = J.SplitsRef(run.instance, "best")
    local out = { ("%s, %s"):format(run.name, date("%Y-%m-%d %H:%M", run.started)) }
    local prev = 0
    for _, b in ipairs(list) do
        if b.at then
            local was = best and best.at[b.name]
            out[#out + 1] = ("%s  %s  (part %s%s)"):format(Clock(b.at), b.name, Clock(b.at - prev), was and ", " .. Clock(b.at - was, true) .. " to best" or "")
            prev = b.at
        end
    end
    local done = run.done and true or false
    out[#out + 1] = ("%s  %s"):format(Clock(live and J.RunSecs(run) or run.secs), done and "Finished" or "Not finished")
    if best then out[#out + 1] = ("%s  Best"):format(Clock(best.secs)) end
    return table.concat(out, "\n")
end

local function Export()
    local run = J.RunNow() or J.RunLog()[1]
    if not run then return CF.Print("no run to show yet.", "Splits") end
    W.TextBox("Splits", "The run you're on, or your last one. Copy it with Ctrl-C.", J.SplitsText(run))
end

local function Sample()
    return {
        { label = "A raid", text = { W.AccentForText() }, value = W.C(W.GREY, "against best") },
        { label = W.C(GOLD, "The first boss"), value = Delta(-14) .. "  4:11" },
        { label = "The second boss", value = Delta(9) .. "  9:40" },
        { label = "The third boss", value = W.C(W.GREY, "15:02") },
        { label = "Time", text = { W.AccentForText() }, value = "11:26" },
    }
end

splits = CF:NewFeature("journal", {
    key = "splits", label = "Splits", page = "runs",
    tip = "Your time at each boss next to your best run, your average or your last one: green is ahead, red is behind, and a yellow name is your "
        .. "fastest yet for that part. The average and the last run come from the run log, so switch that on for those.",
    options = {
        { key = "against", label = "Compare with", kind = "choice", default = "best", choices = { { "best", "Best run" }, { "average", "Average" }, { "last", "Last run" } } },
        { key = "auto", label = "Open by itself", default = true, tip = "/cf splits opens or shuts it for the run you're on." },
        { key = "raids", label = "In raids", default = true, when = function(f) return f:Opt("auto") end },
        { key = "dungeons", label = "In dungeons", default = false, when = function(f) return f:Opt("auto") end },
        { key = "ideal", label = "Show the best possible time", default = true, tip = "Your fastest time for each part, added up." },
        { key = "ahead", label = "Bosses to come", kind = "stepper", min = 1, max = 20, default = 5 },
        { label = "As text", kind = "button", click = Export, tip = "The run you're on, or your last one, to copy." },
        { key = "lock", label = "Lock its place", default = false },
        { key = "solid", label = "Faint background until the mouse is over it", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 160, max = 420, step = 10, big = 50, default = 260 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 24, default = 12 },
    },
    Enable = function(f)
        if not box then
            box = CF.Progress.ListWindow(f, "journal.splits", { label = "Splits", default = { "RIGHT", "RIGHT", -40, 120 }, sample = Sample })
            f.window = box
        end
        box:Style()
        byHand, shownFor, dirty, f.before = nil, nil, true, nil
        J.OnRun("splits", function() dirty = true; Draw(f) end)
        J.RunUse(f)
        f:Every(0.5, Draw)
        Draw(f)
    end,
    Changed = function(f)
        box:Style()
        dirty, f.before = true, nil
        Draw(f)
    end,
    Disable = function(f)
        J.RunDrop(f)
        if box then box:Show(false) end
    end,
})

J.Command("splits", function(rest)
    if (rest or ""):lower():find("text") then return Export() end
    if not splits.active then return CF.Print("switch Splits on first, in Journal & discovery > Runs.", "Splits") end
    local run, inside = J.RunNow()
    if not (run and inside) then return CF.Print("splits show while you're in a dungeon or raid.", "Splits") end
    byHand = not Wanted(splits, run, inside)
    Draw(splits)
end, "/cf splits (shows or hides them), /cf splits text")
