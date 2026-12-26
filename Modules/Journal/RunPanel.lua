-- Journal: the panel for the run you're on: the clock, bosses, deaths and your quests for the place.
-- The run comes from Runs.lua, quests from your own quest log.

local _, CF = ...
local W, Plain = CF.W, CF.Plain
local J = CF.Journal
local Clock = J.RunClock

local GREEN, GREY, DIM = { 0.45, 0.85, 0.45 }, { 0.6, 0.6, 0.6 }, { 0.75, 0.75, 0.75 }

local panel, box, questBox      -- the feature, its panel, and the one for quests alone
local rows, dirty, quests = {}, true, nil
local fighting = false

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end
local Same = J.RunSame

---------------------------------------------------------------------------
-- Your quests for this place
---------------------------------------------------------------------------
local function Quest(id, title)
    local Q = C_QuestLog
    local q = { id = id, title = Text(title) or Text(Q.GetTitleForQuestID(id)) or "Quest " .. id, parts = {} }
    q.done = Q.ReadyForTurnIn and Plain(Q.ReadyForTurnIn(id)) or Q.IsComplete and Plain(Q.IsComplete(id)) or false
    local list = Q.GetQuestObjectives and Q.GetQuestObjectives(id)
    for _, o in ipairs(type(list) == "table" and list or {}) do
        local text = Text(o.text)
        if text then q.parts[#q.parts + 1] = { text = text, done = Plain(o.finished) and true or false, have = Num(o.numFulfilled), need = Num(o.numRequired) } end
    end
    return q
end

-- By the header they're under in the quest log, and what the journal knows about the place. Quests under
-- a folded header only come from the second.
function J.RunQuests(run)
    local out, seen = {}, {}
    local names = { [Same(run.game)] = true, [Same(run.name)] = true }
    names[""] = nil
    local i = J.RunInstance(run.instance)
    if i then names[Same(i.name)] = true end
    local ours = false
    for n = 1, Num((C_QuestLog.GetNumQuestLogEntries())) or 0 do
        local q = C_QuestLog.GetInfo(n)
        if q and q.isHeader then ours = names[Same(q.title)] or false
        elseif q and ours and Num(q.questID) and not Plain(q.isHidden) and not seen[q.questID] then
            seen[q.questID] = true
            out[#out + 1] = Quest(q.questID, q.title)
        end
    end
    for _, id in ipairs(J.QuestsIn and C_QuestLog.IsOnQuest and J.QuestsIn("i" .. run.map) or {}) do
        if not seen[id] and Plain(C_QuestLog.IsOnQuest(id)) then
            seen[id] = true
            out[#out + 1] = Quest(id)
        end
    end
    return out
end

local function QuestRows(list)
    for _, q in ipairs(quests or {}) do
        local left = {}
        for _, p in ipairs(q.parts) do if not p.done then left[#left + 1] = p end end
        local one = #q.parts == 1 and q.parts[1]
        local function Tip(tt)
            tt:SetText(q.title, 1, 1, 1)
            for _, p in ipairs(q.parts) do tt:AddLine(p.text, p.done and 0.45 or 0.9, p.done and 0.85 or 0.9, p.done and 0.45 or 0.9, true) end
        end
        list[#list + 1] = { label = q.title, text = q.done and GREEN or { 1, 0.82, 0.25 }, tip = Tip,
            value = q.done and W.C(W.GREEN, "done") or one and one.need and one.need > 1 and ("%d/%d"):format(one.have or 0, one.need) or "" }
        if not q.done and not one then
            for _, p in ipairs(left) do list[#list + 1] = { label = "   " .. p.text, text = DIM, tip = Tip } end
        end
    end
end

---------------------------------------------------------------------------
-- The rows
---------------------------------------------------------------------------
local function RunTip(tt)
    local run = J.RunNow()
    if not run then return end
    tt:SetText(run.name, 1, 1, 1)
    local best = J.RunBest(run.instance)
    if best and best.secs then tt:AddDoubleLine("Best time", Clock(best.secs), 0.7, 0.7, 0.7, 1, 1, 1) end
    if run.part then tt:AddLine("We didn't see this run start, so it won't count as a best time.", 0.6, 0.6, 0.6, true) end
    if run.from then tt:AddLine("The clock is " .. run.from .. "'s.", 0.6, 0.6, 0.6, true) end
    tt:AddLine("Click for your runs.", 0.55, 0.55, 0.55)
end
local function OpenRuns() local run = J.RunNow(); J.OpenRuns(run and run.instance) end

local function BossRow(b, next)
    local color = b.at and GREEN or b.before and GREY or b == next and { W.Accent() } or { 1, 1, 1 }
    return { label = b.name, text = color, value = (b.wipes and W.C(W.RED, b.wipes .. "x") .. "  " or "")
        .. (b.at and Clock(b.at) or b.before and W.C(W.GREY, "done before") or ""),
        click = function() if J.OpenJournal then J.OpenJournal(b.name) end end,
        tip = function(tt)
            tt:SetText(b.name, 1, 1, 1)
            if b.at then tt:AddLine("Killed at " .. Clock(b.at), 0.8, 0.8, 0.8) end
            if b.wipes then tt:AddLine(b.wipes == 1 and "1 wipe" or b.wipes .. " wipes", 1, 0.4, 0.4) end
            if J.OpenJournal then tt:AddLine("Click for its loot.", 0.55, 0.55, 0.55) end
        end }
end

local function Build(f, run)
    rows = {}
    local bosses, done = J.RunBosses(run), 0
    for _, b in ipairs(bosses) do if b.at or b.before then done = done + 1 end end
    local listed = J.RunInstance(run.instance)
    local count = listed and ("%d/%d"):format(done, #bosses) or tostring(done)
    rows[1] = { label = run.name, text = { W.Accent() }, tip = RunTip, click = OpenRuns }
    if f:Opt("compact") then
        local up = J.RunNext(run)
        rows[2] = { label = listed and up and not run.done and "Next: " .. up.name or "Bosses", value = count, tip = RunTip, click = OpenRuns }
        if run.deaths > 0 and f:Opt("deaths") then rows[3] = { label = "Your deaths", value = run.deaths, text = GREY } end
    else
        rows[2] = { label = "Bosses", value = count, text = GREY, tip = RunTip, click = OpenRuns, fraction = listed and #bosses > 0 and done / #bosses or nil }
        if f:Opt("deaths") then rows[3] = { label = "Your deaths", value = run.deaths, text = GREY } end
        if f:Opt("bosses") then
            local up = listed and not run.done and J.RunNext(run)
            for _, b in ipairs(bosses) do
                if b.at or b.before or b.wipes or f:Opt("left") then rows[#rows + 1] = BossRow(b, up and up.name == b.name and b) end
            end
        end
    end
    if f:Opt("quests") == "panel" and not f:Opt("compact") then QuestRows(rows) end
end

---------------------------------------------------------------------------
-- The game's quest tracker
---------------------------------------------------------------------------
-- It's only made see-through: hiding it is a protected step in combat. EllesmereUI has a switch of its
-- own for other addons to hold, which works with either kind of tracker it has.
local veiled            -- "eui", or the tracker's opacity before
local function Veil(want)
    want = want and true or false
    if want == (veiled ~= nil) then
        if want and veiled ~= "eui" and ObjectiveTrackerFrame:GetAlpha() > 0 then ObjectiveTrackerFrame:SetAlpha(0) end
        return
    end
    if want then
        if CF.AddOnLoaded("EllesmereUIQuestTracker") and type(_G._EQT_SetSuppressed) == "function" then
            veiled = "eui"
            _G._EQT_SetSuppressed("ConvrgeForever", true)
        elseif ObjectiveTrackerFrame then
            veiled = ObjectiveTrackerFrame:GetAlpha()
            ObjectiveTrackerFrame:SetAlpha(0)
        end
    else
        if veiled == "eui" then _G._EQT_SetSuppressed("ConvrgeForever", false)
        else ObjectiveTrackerFrame:SetAlpha(veiled > 0 and veiled or 1) end
        veiled = nil
    end
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local lastTime
local function Draw(f)
    if not f.active then return end
    local run, inside = J.RunNow()
    local want = run and inside and not (f:Opt("hideEnd") and run.done)
    Veil(want and f:Opt("hideTracker"))
    local show = want and not (fighting and f:Opt("hideCombat")) or false
    if show then
        if dirty then
            if f:Opt("quests") ~= "none" then quests = quests or J.RunQuests(run) end
            Build(f, run)
            local list = {}
            if f:Opt("quests") == "own" then QuestRows(list) end
            questBox:Fill(list)
            questBox.any = #list > 0
            dirty, lastTime = false, nil
        end
        local time = Clock(J.RunSecs(run))
        if time ~= lastTime then
            lastTime = time
            rows[1].value = run.done and W.C(W.GREEN, time) or time
            box:Fill(rows)
        end
    end
    box:Show(show)
    questBox:Show(show and questBox.any)
end

local function Changed(f) dirty = true; Draw(f) end

local function QuestsSoon(f)
    if f.soon or f:Opt("quests") == "none" then return end
    f.soon = true
    f:After(1, function() f.soon = nil; quests = nil; Changed(f) end)
end

local function SampleQuests(list)
    local was = quests
    quests = { { title = "A quest in here", parts = { { text = "Something: 3/8", have = 3, need = 8 } } }, { title = "Another one", done = true, parts = {} } }
    QuestRows(list)
    quests = was
    return list
end
local function Sample()
    local list = { { label = "A dungeon", value = "14:05", text = { W.Accent() } }, { label = "Bosses", value = "2/4", text = GREY, fraction = 0.5 } }
    if panel:Opt("compact") then list[2].label = "Next: The third boss" return list end
    if panel:Opt("deaths") then list[3] = { label = "Your deaths", value = "0", text = GREY } end
    if panel:Opt("bosses") then
        list[#list + 1] = BossRow({ name = "The first boss", at = 251 })
        list[#list + 1] = BossRow({ name = "The second boss", at = 610, wipes = 1 })
        local up = { name = "The third boss" }
        list[#list + 1] = BossRow(up, up)
    end
    return panel:Opt("quests") == "panel" and SampleQuests(list) or list
end

panel = CF:NewFeature("journal", {
    key = "runPanel", label = "Run panel", page = "runs",
    tip = "A panel while you're in a dungeon or raid: the clock, which bosses are down and when, the next one, your deaths, and your quests for "
        .. "the place with how far along they are. Hover over a line for more. Move it by dragging, or with /cf move.",
    options = {
        { key = "compact", label = "Small: only the clock and the next boss", default = false },
        { key = "bosses", label = "List the bosses", default = true, when = function(f) return not f:Opt("compact") end },
        { key = "left", label = "Also the ones still up", default = true, when = function(f) return not f:Opt("compact") and f:Opt("bosses") end },
        { key = "deaths", label = "Your deaths", default = true },
        { key = "quests", label = "Your quests for the place", kind = "choice", default = "panel",
          choices = { { "panel", "In the panel" }, { "own", "In a panel of their own" }, { "none", "Don't show" } } },
        { key = "hideTracker", label = "Hide the quest tracker during a run", default = false,
          tip = "It comes back when you leave. The game's own tracker is only made see-through, so clicks where it was still reach it." },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "hideEnd", label = "Hide after the end", default = false },
        { key = "bars", label = "Show how far along you are as a bar", default = true },
        { key = "lock", label = "Lock its place", default = false },
        { key = "solid", label = "Faint background until the mouse is over it", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 140, max = 400, step = 10, big = 50, default = 230 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 24, default = 12 },
    },
    events = {
        PLAYER_REGEN_DISABLED = function(f) fighting = true; Draw(f) end,
        PLAYER_REGEN_ENABLED = function(f) fighting = false; Draw(f) end,
        QUEST_LOG_UPDATE = QuestsSoon,
        QUEST_TURNED_IN = QuestsSoon,
    },
    Enable = function(f)
        f.soon, fighting = nil, InCombatLockdown() and true or false
        if not box then
            box = CF.Progress.ListWindow(f, "journal.run", { label = "Run", default = { "TOPRIGHT", "TOPRIGHT", -260, -220 }, sample = Sample })
            questBox = CF.Progress.ListWindow(f, "journal.runQuests", { label = "Quests of the run", default = { "TOPRIGHT", "TOPRIGHT", -260, -460 },
                sample = function() return SampleQuests({}) end })
            f.window, f.questWindow = box, questBox
        end
        box:Style()
        questBox:Style()
        quests, dirty = nil, true
        J.OnRun("panel", function(what)
            if what == "start" then quests = nil end
            Changed(f)
        end)
        J.RunUse(f)
        f:Every(0.5, Draw)
        Draw(f)
    end,
    Changed = function(f)
        box:Style()
        questBox:Style()
        quests = nil
        Changed(f)
    end,
    Disable = function(f)
        J.RunDrop(f)
        Veil(false)
        if box then box:Show(false); questBox:Show(false) end
    end,
})
