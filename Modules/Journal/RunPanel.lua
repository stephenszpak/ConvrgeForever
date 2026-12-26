-- Journal: the panel for the run you're on: the clock, what you got, bosses with their faces, deaths and your
-- quests for the place. Folded it's the clock and a row of faces. The run comes from Runs.lua, quests from your own
-- quest log; quests in a panel of their own use the window of rows the watch list has (P.ListWindow).

local _, CF = ...
local W, Plain = CF.W, CF.Plain
local J = CF.Journal
local Clock = J.RunClock

local KEY = "journal.run"
local GREEN, DIM = { 0.45, 0.85, 0.45 }, { 0.75, 0.75, 0.75 }

local panel, box, questBox      -- the feature, its panel, and the one for quests alone
local dirty, quests = true, nil
local shut                      -- when the run started that the panel was closed for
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
-- What it says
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

local function Money(copper)
    if CF.Loot and CF.Loot.Money then return CF.Loot.Money(copper) end
    return GetCoinTextureString and GetCoinTextureString(copper) or tostring(copper)
end
local function Short(n)
    if n >= 1000000 then return ("%.1fm"):format(n / 1000000) elseif n >= 10000 then return ("%.1fk"):format(n / 1000) end
    return tostring(n)
end
-- "12g an hour", once there's been enough of it to say so
local function PerHour(n, secs, form)
    if n <= 0 or secs < 120 then return "" end
    return form(math.floor(n / secs * 3600)) .. " an hour"
end

-- Do any of your quests want this boss?
local function Wanted(name)
    name = name:lower()
    for _, q in ipairs(quests or {}) do
        for _, p in ipairs(q.parts) do if not p.done and p.text:lower():find(name, 1, true) then return q.title end end
    end
end

-- Everything the panel shows, put together from the run: { name, secs, done, bosses, count, up, deaths, value, money, xp, entered, again }
local function Gather(f, run)
    local v = { name = run.name, run = run, bosses = J.RunBosses(run), down = 0, deaths = run.deaths,
        value = J.RunValue(run), money = run.money, xp = run.xp }
    for _, b in ipairs(v.bosses) do if b.at or b.before then v.down = v.down + 1 end end
    v.listed = J.RunInstance(run.instance) ~= nil
    local up = v.listed and not run.done and J.RunNext(run)
    v.up = up and up.name
    for _, b in ipairs(v.bosses) do
        local known = J.Boss(b.name)
        b.face, b.quest = known and J.Face(known), Wanted(b.name)
    end
    v.entered, v.again = J.RunsEntered()
    local best = J.RunBest(run.instance)
    v.best = best and best.secs
    return v
end

local function BossTip(tt, b)
    tt:SetText(b.name, 1, 1, 1)
    if b.at then tt:AddLine("Killed at " .. Clock(b.at), 0.8, 0.8, 0.8) end
    if b.before then tt:AddLine("Killed before this run", 0.8, 0.8, 0.8) end
    if b.wipes then tt:AddLine(b.wipes == 1 and "1 wipe" or b.wipes .. " wipes", 1, 0.4, 0.4) end
    if b.quest then tt:AddLine("For your quest " .. b.quest, 1, 0.82, 0.25, true) end
    if J.OpenJournal then tt:AddLine("Click for its loot.", 0.55, 0.55, 0.55) end
end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
local PAD, HEAD = 10, 28

local function Hover(b, tip)
    b:SetScript("OnEnter", function(self)
        if box.Faint then box.Faint(false) end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        CF.Try("run tooltip", tip, GameTooltip, self)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide(); if box.Faint then box.Faint(true) end end)
end

-- A face with what's to be said of the boss, or only the face when the panel is folded.
local function BossRow(f, n)
    local r = box.bosses[n]
    if r then return r end
    r = CreateFrame("Button", nil, box.frame)
    r.face = W.Portrait(r, 30)
    r.name = W.Text(r, 13)
    r.tag = W.Text(r, 10, 1, 0.82, 0.25)
    r.value = W.Text(r, 12, 1, 1, 1)
    r.value:SetPoint("RIGHT", -2, 0)
    r.value:SetJustifyH("RIGHT")
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    r:RegisterForClicks("LeftButtonUp")
    r:SetScript("OnClick", function(self) if J.OpenJournal then GameTooltip:Hide(); J.OpenJournal(self.boss.name) end end)
    CF.Layout.Drag(r, box.frame, KEY, function() return f:Opt("lock") end)
    Hover(r, function(tt, self) BossTip(tt, self.boss) end)
    box.bosses[n] = r
    return r
end

local function MakeBox(f)
    local frame = CreateFrame("Frame", "ConvrgeForeverRunPanel", UIParent, "BackdropTemplate")
    box = { frame = frame, bosses = {}, stats = {}, lines = {} }
    frame:SetFrameStrata("LOW")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:Hide()
    local function Locked() return f:Opt("lock") end
    CF.Layout.Drag(frame, frame, KEY, Locked)
    function box.Faint(on)
        if on and frame:IsMouseOver() then return end
        local faint = on and f:Opt("solid")
        W.Flat(frame, 0.067, 0.067, 0.067, faint and 0.2 or 0.94, 0.2, 0.2, 0.2, faint and 0.2 or 1)
        box.band:SetAlpha(faint and 0.25 or 1)
    end
    frame:SetScript("OnEnter", function() box.Faint(false) end)
    frame:SetScript("OnLeave", function() box.Faint(true) end)
    frame:SetScript("OnHide", function() CF.Layout.DragStop(frame, KEY) end)

    -- The title: a click opens your runs
    local head = CreateFrame("Button", nil, frame)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(HEAD)
    box.band = head:CreateTexture(nil, "BACKGROUND")
    box.band:SetTexture(W.WHITE)
    box.band:SetAllPoints()
    W.OnAccent(function(r, g, b)
        if CreateColor then box.band:SetGradient("HORIZONTAL", CreateColor(r * 0.45, g * 0.45, b * 0.45, 0.75), CreateColor(r * 0.2, g * 0.2, b * 0.2, 0.35))
        else box.band:SetColorTexture(r * 0.3, g * 0.3, b * 0.3, 0.6) end
    end)
    CF.Layout.Drag(head, frame, KEY, Locked)
    head:RegisterForClicks("LeftButtonUp")
    head:SetScript("OnClick", OpenRuns)
    Hover(head, RunTip)
    box.head = head
    box.title = W.AccentText(head, 13)
    box.title:SetPoint("LEFT", PAD - 1, 0)
    box.title:SetPoint("RIGHT", -52, 0)
    box.close = W.IconButton(head, "close", 20, function()
        local run = J.RunNow()
        shut = run and run.started or nil
        frame:Hide()
    end, "Close it for this run")
    box.close:SetPoint("RIGHT", -4, 0)
    box.fold = W.IconButton(head, "down", 20, function() f:SetOpt("compact", not f:Opt("compact")) end, "Fold or unfold")
    box.fold:SetPoint("RIGHT", box.close, "LEFT", -2, 0)

    -- New instances in the last hour: one block for each of the five
    box.hour = W.Text(frame, 11, 0.65, 0.68, 0.72)
    box.pips = {}
    for n = 1, 5 do
        local t = frame:CreateTexture(nil, "ARTWORK")
        t:SetSize(5, 9)
        box.pips[n] = t
    end
    for n, key in ipairs({ "time", "value", "money", "xp" }) do
        local s = { name = W.Text(frame, 10, 0.55, 0.58, 0.62), value = W.Text(frame, 16, 1, 1, 1), sub = W.Text(frame, 10, 0.5, 0.53, 0.57) }
        s.name:SetText(({ "TIME", "LOOT", "COIN", "EXPERIENCE" })[n])
        box.stats[key] = s
    end
    box.count = W.Text(frame, 11, 0.65, 0.68, 0.72)
    box.part = W.Divider(frame)
    box.foot = W.Text(frame, 11, 0.65, 0.68, 0.72)
    box.skull = W.Icon(frame, "skull", 14, 0.6, 0.63, 0.67)
    box.stop = W.Button(frame, "End this run", 120, 24, function()
        W.Confirm("End this run? It's kept in your log as it is now.", "End it", function() J.RunEnd() end)
    end)
    W.Tooltip(box.stop, "Stops the clock for good. The next run starts when you go in again.")
    box.gear = W.IconButton(frame, "general", 22, function() CF.Open("journal", "runs") end, "Settings")
    box.gear:SetPoint("BOTTOMRIGHT", -5, 4)
    W.OnAccent(function(r, g, b) box.gear:Tint(r, g, b) end)
    box.Faint(true)
    return box
end

local function Font(fs, size) fs:SetFont(W.FontPath(), math.max(7, size), "") end

local function Stat(key, x, y, width, value, sub, more)
    local s = box.stats[key]
    local on = value ~= nil
    for _, fs in pairs(s) do fs:SetShown(on) end
    if not on then return end
    Font(s.name, 10 + more); Font(s.value, 16 + more); Font(s.sub, 10 + more)
    for k, fs in pairs({ [0] = s.name, [13 + more] = s.value, [33 + 2 * more] = s.sub }) do
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", x, -y - k)
        fs:SetWidth(width)
    end
    s.value:SetText(value)
    s.sub:SetText(sub or "")
end

-- Lays everything out for v (from Gather) and gives the panel its height.
local function Lay(f, v)
    local frame, more = box.frame, f:Opt("size") - 12
    local fold, width = f:Opt("compact"), f:Opt("width")
    local half = math.floor((width - 3 * PAD) / 2)
    frame:SetWidth(width)
    Font(box.title, 13 + more)
    box.title:SetText(v.name)
    W.SetIcon(box.fold.icon, fold and "right" or "down")
    local y = HEAD + 8

    local hour = not fold and f:Opt("hour") and v.entered and v.entered > 0
    box.hour:SetShown(hour and true or false)
    for n, t in ipairs(box.pips) do
        t:SetShown(hour and true or false)
        if hour then
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", PAD + (n - 1) * 7, -y - 2)
            if n <= v.entered then t:SetColorTexture(W.Accent()) else t:SetColorTexture(1, 1, 1, 0.14) end
        end
    end
    if hour then
        Font(box.hour, 11 + more)
        box.hour:ClearAllPoints()
        box.hour:SetPoint("TOPLEFT", PAD + 41, -y)
        box.hour:SetPoint("TOPRIGHT", -PAD, -y)
        box.hour:SetText(("%d of 5 instances this hour%s"):format(v.entered, v.again and v.entered > 0 and (", one back in %dm"):format(math.ceil(v.again / 60)) or ""))
        y = y + 21 + more
    end

    -- The clock is written every half second (see Draw).
    local line = 34 + 2 * more
    Stat("time", PAD, y, half, "", "", more)
    Stat("value", 2 * PAD + half, y, half, f:Opt("loot") and Money(v.value) or nil, PerHour(v.value, J.RunSecs(v.run), Money), more)
    local subs = f:Opt("loot") and v.value > 0 or v.best
    y = y + line + (subs and 18 + more or 6)
    local got = not fold and f:Opt("loot")
    Stat("money", PAD, y, half, got and Money(v.money) or nil, PerHour(v.money, J.RunSecs(v.run), Money), more)
    Stat("xp", 2 * PAD + half, y, half, got and Short(v.xp) or nil, PerHour(v.xp, J.RunSecs(v.run), Short), more)
    if got then y = y + line + ((v.money > 0 or v.xp > 0) and 19 + more or 6) end

    -- Bosses
    local list = {}
    for _, b in ipairs(v.bosses) do
        if fold or f:Opt("bosses") and (b.at or b.before or b.wipes or f:Opt("left")) then list[#list + 1] = b end
    end
    local counted = not fold and #v.bosses > 0
    box.count:SetShown(counted)
    box.part:SetShown(counted)
    if counted then
        box.part:ClearAllPoints()
        box.part:SetPoint("TOPLEFT", PAD, -y)
        box.part:SetPoint("TOPRIGHT", -PAD, -y)
        Font(box.count, 11 + more)
        box.count:ClearAllPoints()
        box.count:SetPoint("TOPLEFT", PAD, -y - 7)
        box.count:SetText(("Bosses  %s%s"):format(W.C("ffffff", v.listed and v.down .. "/" .. #v.bosses or v.down), v.up and "   next: " .. v.up or ""))
        y = y + 25 + more
    end
    local per = math.max(1, math.floor((width - 2 * PAD + 6) / 38))
    local high = 36 + more
    for n, b in ipairs(list) do
        local r = BossRow(f, n)
        r.boss = b
        r:ClearAllPoints()
        if b.at or b.before then r.face:Set(b.face, 0.36, 0.68, 0.42)
        elseif b.name == v.up then r.face:Set(b.face, W.Accent())
        elseif b.quest then r.face:Set(b.face, 0.95, 0.68, 0.2)
        else r.face:Set(b.face) end
        local gone = (b.at or b.before) and 0.45 or 1
        r.face:SetAlpha(gone)
        r.face:ClearAllPoints()
        for _, fs in ipairs({ r.name, r.tag, r.value }) do fs:SetShown(not fold) end
        if fold then
            r:SetSize(32, 32)
            r:SetPoint("TOPLEFT", PAD + ((n - 1) % per) * 38, -y - math.floor((n - 1) / per) * 36)
            r.face:SetPoint("CENTER")
        else
            r:SetSize(width - 2 * PAD, high)
            r:SetPoint("TOPLEFT", PAD, -y - (n - 1) * high)
            r.face:SetPoint("LEFT")
            local tag = b.wipes and W.C(W.RED, b.wipes == 1 and "1 wipe" or b.wipes .. " wipes") or ""
            if b.quest and not b.at then tag = "Quest" .. (tag ~= "" and "  " .. tag or "") end
            Font(r.name, 13 + more); Font(r.tag, 10 + more); Font(r.value, 12 + more)
            r.name:ClearAllPoints(); r.tag:ClearAllPoints()
            r.name:SetPoint("LEFT", 38, tag ~= "" and 7 or 0)
            r.name:SetWidth(width - 2 * PAD - 38 - 62)
            r.tag:SetPoint("LEFT", 38, -8)
            r.name:SetText(b.name)
            r.name:SetTextColor(1, 1, 1, gone + 0.15)
            r.tag:SetText(tag)
            r.value:SetText(b.at and W.C(W.GREEN, Clock(b.at)) or b.before and W.C(W.GREY, "before") or "")
        end
        r:Show()
    end
    for n = #list + 1, #box.bosses do box.bosses[n]:Hide() end
    if #list > 0 then y = y + (fold and math.ceil(#list / per) * 36 or #list * high) + 4 end

    -- Your quests for the place
    local lines = {}
    if not fold and f:Opt("quests") == "panel" then QuestRows(lines) end
    for n, q in ipairs(lines) do
        local l = box.lines[n]
        if not l then
            l = CreateFrame("Button", nil, frame)
            l.value = W.Text(l, 11, 1, 1, 1)
            l.value:SetPoint("RIGHT")
            l.label = W.Text(l, 11)
            l.label:SetPoint("LEFT")
            l.label:SetPoint("RIGHT", l.value, "LEFT", -6, 0)
            CF.Layout.Drag(l, frame, KEY, function() return f:Opt("lock") end)
            Hover(l, function(tt, self) if self.tip then self.tip(tt) end end)
            box.lines[n] = l
        end
        Font(l.label, 11 + more); Font(l.value, 11 + more)
        l.tip = q.tip
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", PAD, -y)
        l:SetSize(width - 2 * PAD, 17 + more)
        l.label:SetText(q.label)
        l.label:SetTextColor(q.text[1], q.text[2], q.text[3])
        l.value:SetText(q.value or "")
        l:Show()
        y = y + 17 + more
    end
    for n = #lines + 1, #box.lines do box.lines[n]:Hide() end
    if #lines > 0 then y = y + 4 end

    -- The foot
    local dead = f:Opt("deaths") and (not fold or v.deaths > 0)
    box.skull:SetShown(dead)
    box.foot:SetShown(dead)
    if dead then
        box.skull:ClearAllPoints()
        box.skull:SetPoint("TOPLEFT", PAD, -y - 5)
        Font(box.foot, 11 + more)
        box.foot:ClearAllPoints()
        box.foot:SetPoint("LEFT", box.skull, "RIGHT", 6, 0)
        box.foot:SetText(("Your deaths  %s"):format(W.C("ffffff", v.deaths)))
    end
    local stop = not fold
    box.stop:SetShown(stop)
    box.stop:ClearAllPoints()
    if stop then
        box.stop:SetPoint("TOPRIGHT", -PAD - 24, -y)
        box.stop:SetWidth(math.min(104 + 4 * more, width / 2))
    end
    y = y + 28
    frame:SetHeight(y)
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
local function Time(secs, done, best)
    local time = Clock(secs)
    if time == lastTime then return end
    lastTime = time
    box.stats.time.value:SetText(done and W.C(W.GREEN, time) or time)
    box.stats.time.sub:SetText(best and "best " .. Clock(best) or "")
end

-- What the layout editor shows
local function Sample()
    local bosses = { { name = "The first boss", at = 251 }, { name = "The second boss", at = 610, wipes = 1 }, { name = "The third boss", quest = "A quest in here" }, { name = "The last boss" } }
    return { name = "A dungeon", run = { done = 845 }, bosses = bosses, down = 2, listed = true, up = "The third boss", deaths = 1, value = 24350, money = 5120, xp = 8400,
        entered = 2, again = 1500, best = 1210 }
end
local previewing
local function ShowSample()
    local was = quests
    quests = { { title = "A quest in here", parts = { { text = "Something: 3/8", have = 3, need = 8 } } }, { title = "Another one", done = true, parts = {} } }
    Lay(panel, Sample())
    quests, lastTime = was, nil
    Time(845, false, 1210)
end

local function Draw(f)
    if not f.active then return end
    local run, inside = J.RunNow()
    local want = run and inside and shut ~= run.started and not (f:Opt("hideEnd") and run.done)
    Veil(want and f:Opt("hideTracker"))
    local show = want and not (fighting and f:Opt("hideCombat")) or false
    if show and not previewing then
        if dirty then
            if f:Opt("quests") ~= "none" then quests = quests or J.RunQuests(run) end
            box.v = Gather(f, run)
            Lay(f, box.v)
            local list = {}
            if f:Opt("quests") == "own" then QuestRows(list) end
            questBox:Fill(list)
            questBox.any = #list > 0
            dirty, lastTime = false, nil
        end
        Time(J.RunSecs(run), run.done, box.v.best)
    end
    box.want = show
    box.frame:SetShown(show or previewing or false)
    questBox:Show(show and questBox.any)
end

local function Changed(f) dirty = true; Draw(f) end

local function QuestsSoon(f)
    if f.soon or f:Opt("quests") == "none" then return end
    f.soon = true
    f:After(1, function() f.soon = nil; quests = nil; Changed(f) end)
end

panel = CF:NewFeature("journal", {
    key = "runPanel", label = "Run panel", page = "runs", version = 2,
    tip = "A panel while you're in a dungeon or raid: the clock, what you got, which bosses are down and when, the next one, your deaths, and your quests for "
        .. "the place with how far along they are. Fold it with the arrow, move it by dragging, or with /cf move.",
    options = {
        { key = "compact", label = "Folded: the clock and a row of faces", default = false },
        { key = "loot", label = "What you got: loot, coin, experience", default = true,
          tip = "Loot is what auctions ask for it, where that's known, else what a vendor pays." },
        { key = "hour", label = "New instances in the last hour", default = true, tip = "As far as we saw them. Classic lets you into five." },
        { key = "bosses", label = "List the bosses", default = true, when = function(f) return not f:Opt("compact") end },
        { key = "left", label = "Also the ones still up", default = true, when = function(f) return not f:Opt("compact") and f:Opt("bosses") end },
        { key = "deaths", label = "Your deaths", default = true },
        { key = "quests", label = "Your quests for the place", kind = "choice", default = "panel",
          choices = { { "panel", "In the panel" }, { "own", "In a panel of their own" }, { "none", "Don't show" } } },
        { key = "hideTracker", label = "Hide the quest tracker during a run", default = false,
          tip = "It comes back when you leave. The game's own tracker is only made see-through, so clicks where it was still reach it." },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "hideEnd", label = "Hide after the end", default = false },
        { key = "lock", label = "Lock its place", default = false },
        { key = "solid", label = "Faint background until the mouse is over it", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 200, max = 460, step = 10, big = 50, default = 290, was = 230 },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 18, default = 12 },
    },
    events = {
        PLAYER_REGEN_DISABLED = function(f) fighting = true; Draw(f) end,
        PLAYER_REGEN_ENABLED = function(f) fighting = false; Draw(f) end,
        QUEST_LOG_UPDATE = QuestsSoon,
        QUEST_TURNED_IN = QuestsSoon,
    },
    Enable = function(f)
        f.soon, fighting = nil, InCombatLockdown() and true or false
        f.db.width, f.db.size = math.max(200, f:Opt("width")), math.max(9, math.min(18, f:Opt("size")))
        if not box then
            MakeBox(f)
            CF.Layout.Register(KEY, {
                frame = box.frame, label = "Run", default = { "TOPRIGHT", "TOPRIGHT", -260, -220 }, place = true, fixedSize = true, edge = "TOP",
                active = function() return f.active end,
                preview = function(on)
                    previewing = on and f.active or false
                    dirty = true
                    if previewing then ShowSample() end
                    Draw(f)
                    box.frame:SetShown((previewing or box.want) and f.active or false)
                end,
            })
            questBox = CF.Progress.ListWindow(f, "journal.runQuests", { label = "Quests of the run", default = { "TOPRIGHT", "TOPRIGHT", -260, -640 },
                sample = function() return { { label = "A quest in here", text = { 1, 0.82, 0.25 }, value = "3/8" }, { label = "Another one", text = GREEN, value = W.C(W.GREEN, "done") } } end })
            f.window, f.questWindow = box, questBox
            W.ApplySkin()
        end
        questBox:Style()
        quests, dirty = nil, true
        J.OnRun("panel", function(what)
            if what == "start" then quests = nil end
            Changed(f)
        end)
        J.RunUse(f)
        J.LookAtBosses("runPanel", true)
        f:Every(0.5, Draw)
        -- What an hour of it comes to, and when there's room for another instance, change by themselves.
        f:Every(20, function() if box.want then Changed(f) end end)
        Draw(f)
    end,
    Changed = function(f)
        questBox:Style()
        box.Faint(true)
        quests = nil
        Changed(f)
        if previewing then ShowSample() end
    end,
    Disable = function(f)
        J.RunDrop(f)
        J.LookAtBosses("runPanel", false)
        Veil(false)
        if box then box.frame:Hide(); questBox:Show(false) end
    end,
})
