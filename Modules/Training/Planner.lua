-- Training & Talents: what you can train, what's coming and what it costs (page planner).
--
--   R.OpenPlanner(level)   the window; with a level, its list starts there
--   /cf train              the same, and the key binding "Training planner"
--
-- Everything it knows comes from Spells.lua. Prices are read from the trainer window by any of the
-- features here. Per character in char: trainTo (the level the sum goes up to), trainLocked (ranks of
-- talents you don't have are listed too).

local _, CF = ...
local R, W, D, Plain = CF.Training, CF.W, CF.Display, CF.Plain
local S = R.Spells
local M = CF.modules.training
local ROW, WIDTH, HEIGHT, LINES = 20, 560, 560, 20
local MAX = 60

local function Say(msg) CF.Print(msg, "Training") end
local function Copper() return tonumber(Plain(GetMoney())) or 0 end

local function Money(copper)
    return CF.Loot and CF.Loot.Money and CF.Loot.Money(copper) or ("%dg %ds %dc"):format(copper / 10000, copper / 100 % 100, copper % 100)
end

local function Named(row) return row.name .. (row.rank and " (" .. row.rank .. ")" or "") end
local function Icon(row)
    local id = C_Spell.GetSpellTexture and Plain((C_Spell.GetSpellTexture(row.id)))
    return id and "|T" .. id .. ":14:14:0:0:64:64:5:59:5:59|t " or ""
end

-- "1g 20s", and how many prices are missing from it
local function SumText(list)
    local sum, blank = S.Sum(list)
    if blank == #list and blank > 0 then return "cost not known" end
    return Money(sum) .. (blank > 0 and (" + %d not known"):format(blank) or "")
end

local function CostText(row)
    if not row.cost then return W.C(W.GREY, "not known") end
    return Money(row.cost) .. (row.seen and "" or W.C(W.GREY, " *"))
end

---------------------------------------------------------------------------
-- The nearest trainer
---------------------------------------------------------------------------
local function GoToTrainer(kind)
    local P = CF.Map and CF.Map.Places
    if not (P and P.Nearest and P.Point) then return end
    local row, yards = P.Nearest(kind or "class")
    if not row then
        Say("no trainer of yours is known on this continent, or the game doesn't say where you are here.")
        return
    end
    if P.Point(row) then
        Say(("the waypoint is on %s, about %d yards away%s."):format(row.name or "your trainer", yards,
            CF.Map.MapName and CF.Map.MapName(row.map) and " in " .. CF.Map.MapName(row.map) or ""))
    end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local win
local search = ""

local function Tip(row, ignored)
    return function(tt)
        if tt.SetSpellByID then tt:SetSpellByID(row.id) else tt:SetText(Named(row), 1, 1, 1) end
        tt:AddLine(" ")
        if row.locked then tt:AddLine("Only once you have its first rank, from a talent or a quest.", 1, 0.8, 0.2, true) end
        if row.needs and not S.Known(row.needs.id) then
            tt:AddLine("After " .. (row.needs.rank or row.needs.name or "the rank before it") .. ".", 0.8, 0.8, 0.8, true)
        end
        if row.portal then tt:AddLine("From a portal trainer.", 0.8, 0.8, 0.8, true) end
        if row.unsure and not row.seen then
            tt:AddLine("Listed in the game's data, but not seen at a trainer yet. It may come from somewhere else.", 0.8, 0.8, 0.8, true)
        elseif row.cost and not row.seen then
            tt:AddLine("* The price in Classic. The real one is kept once you've opened a trainer that teaches it.", 0.8, 0.8, 0.8, true)
        end
        tt:AddLine(ignored and "Right-click: stop ignoring it" or "Right-click: ignore every rank of it", 0.5, 0.8, 1, true)
    end
end

local function Heading(text, cost, r, g, b)
    return { cols = { text, "", cost or "" }, r = r or 1, g = g or 0.82, b = b or 0.2, mark = true }
end

local function Matches(row)
    return search == "" or Named(row):lower():find(search, 1, true) ~= nil
end

local function Items()
    local mine, money = S.Level(), Copper()
    local to = math.max(mine, M.char.trainTo or mine + 10)
    local now, coming, ignored, levels = {}, {}, {}, {}
    local all = {}      -- what the sum up to the chosen level counts
    for _, row in ipairs(S.All()) do
        if not S.Known(row.id) and Matches(row) then
            if S.Ignored(row) then
                ignored[#ignored + 1] = row
            elseif not row.locked or M.char.trainLocked then
                if not row.locked and row.level <= to then all[#all + 1] = row end
                if row.level <= mine then
                    now[#now + 1] = row
                else
                    if not coming[row.level] then coming[row.level] = {}; levels[#levels + 1] = row.level end
                    table.insert(coming[row.level], row)
                end
            end
        end
    end
    table.sort(levels)

    local out = {}
    local function Put(list, dim, skip)
        for _, row in ipairs(list) do
            local grey = dim or row.locked
            local short = not grey and row.cost and row.cost > money
            out[#out + 1] = {
                cols = { "  " .. Icon(row) .. row.name, row.rank or "", CostText(row) }, spell = row, tip = Tip(row, skip),
                r = grey and 0.55 or 0.9, g = grey and 0.55 or short and 0.5 or 0.9, b = grey and 0.55 or short and 0.5 or 0.9,
            }
        end
    end
    local open = {}
    for _, row in ipairs(now) do if not row.locked then open[#open + 1] = row end end
    if #now > 0 then
        out[1] = Heading("Now", #open > 0 and SumText(open) or "", 0.4, 0.87, 0.4)
        Put(now)
    end
    local starts = {}
    for _, level in ipairs(levels) do
        starts[#starts + 1] = { level, #out }
        out[#out + 1] = Heading("Level " .. level, SumText(coming[level]))
        Put(coming[level], level > to)
    end
    if #ignored > 0 then
        out[#out + 1] = Heading("Ignored", "", 0.6, 0.6, 0.6)
        Put(ignored, true, true)
    end
    return out, open, all, to, starts
end

local function Refresh()
    if not win or not win:IsShown() then return end
    local items, now, upTo, to, starts = Items()
    local money, sum = Copper(), S.Sum(now)
    win.starts = starts
    win.list:SetData(items, search ~= "" and "Nothing you don't know has that name." or "You know everything a trainer has for your class.")
    if #now == 0 then
        win.now:SetText("Nothing to train right now.")
    else
        win.now:SetText(("%d to train now: %s. You have %s."):format(#now, SumText(now), W.C(sum > money and W.RED or W.GREEN, Money(money))))
    end
    local all, blank = S.Sum(upTo)
    win.sum:SetText(("Everything up to level %d: %s%s"):format(to, Money(all),
        blank > 0 and W.C(W.GREY, (" (%d prices not known)"):format(blank)) or ""))
    win.level.Refresh()
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverTraining", UIParent, "BackdropTemplate")
    w:Hide()
    w:SetSize(WIDTH, HEIGHT)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverTraining")
    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Training Planner")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    w.now = W.Text(w, 12)
    W.Span(w.now, w, 14, 36, nil, 14)
    w.search = W.EditBox(w, 200, "Search a spell", function(text)
        search = strtrim(text):lower()
        w.list.offset = 0
        Refresh()
    end)
    w.search:SetPoint("TOPLEFT", 14, -58)
    w.go = W.Button(w, "Nearest trainer", 120, 22, function() GoToTrainer() end)
    w.go:SetPoint("TOPRIGHT", -14, -59)
    W.Tooltip(w.go, "Puts the waypoint on the nearest class trainer of your side that we know of. Trainers in starting areas teach only the first few levels.")
    w.go:SetShown(CF.Map and CF.Map.Places and CF.Map.Places.Nearest and true or false)
    if Plain((select(2, UnitClass("player")))) == "MAGE" then
        w.portal = W.Button(w, "Portal trainer", 110, 22, function() GoToTrainer("portal") end)
        w.portal:SetPoint("RIGHT", w.go, "LEFT", -6, 0)
        w.portal:SetShown(w.go:IsShown())
    end

    local columns = { { 280, "LEFT", flex = true }, { 80, "LEFT" }, { 150, "RIGHT" } }
    local head = W.ListHeader(w, columns, { "Spell", "Rank", "Cost" })
    head:SetPoint("TOPLEFT", 14, -88)
    head:SetPoint("TOPRIGHT", -14, -88)
    w.list = W.List(w, columns, ROW, LINES)
    w.list:SetPoint("TOPLEFT", 14, -108)
    w.list:SetPoint("TOPRIGHT", -14, -108)
    for _, row in ipairs(w.list.rows) do
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", function(self, button)
            local spell = self.item and self.item.spell
            if spell and button == "RightButton" then S.Ignore(spell, not S.Ignored(spell)) end
        end)
    end

    w.sum = W.Text(w, 12)
    w.sum:SetPoint("BOTTOMLEFT", 14, 36)
    w.sum:SetPoint("BOTTOMRIGHT", -14, 36)
    w.level = W.Stepper(w, "Up to level", 1, MAX, 1, 10,
        function() return math.max(S.Level(), M.char.trainTo or S.Level() + 10) end,
        function(v) M.char.trainTo = math.max(S.Level(), v) end, function() Refresh() end, 80)
    w.level:SetPoint("BOTTOMLEFT", 14, 8)
    w.locked = W.Check(w, "Ranks of talents I don't have", function() return M.char.trainLocked end, function(v) M.char.trainLocked = v or nil end,
        "Also lists the later ranks of talents and quest spells you don't have. They're never part of a sum.", Refresh)
    w.locked:SetPoint("BOTTOMRIGHT", -14, 10)
    w:SetScript("OnShow", Refresh)
    win = w
    W.ApplySkin()
end

local waiting
local function RefreshSoon()
    if waiting or not (win and win:IsShown()) then return end
    waiting = true
    C_Timer.After(0.2, function() waiting = nil; CF.Try("planWindow", Refresh) end)
end
S.OnChange(RefreshSoon)
for _, event in ipairs({ "SPELLS_CHANGED", "SPELL_TEXT_UPDATE", "PLAYER_MONEY", "PLAYER_LEVEL_CHANGED" }) do CF.On(event, RefreshSoon) end

function R.OpenPlanner(level)
    if not M.char then return end
    if not win then MakeWindow() end
    win:Show()
    Refresh()
    if level then
        for _, s in ipairs(win.starts) do
            if s[1] == level then win.list.offset = s[2]; win.list:Refresh() break end
        end
    end
end
local function Toggle()
    if win and win:IsShown() then win:Hide() else R.OpenPlanner() end
end

---------------------------------------------------------------------------
-- Reading the trainer: whichever feature is on does it, once per change
---------------------------------------------------------------------------
local trainer, reading      -- what the open trainer lists, and a read on its way
local onRead = {}

local function Read()
    reading = nil
    trainer = S.ReadTrainer()
    for _, fn in ipairs(onRead) do CF.Try("training", fn) end
end
local function ReadSoon()
    if reading then return end
    reading = true
    C_Timer.After(0.1, function() CF.Try("training", Read) end)
end
local function Shut()
    trainer = nil
    for _, fn in ipairs(onRead) do CF.Try("training", fn) end
end
local READ = { TRAINER_SHOW = ReadSoon, TRAINER_UPDATE = ReadSoon, TRAINER_CLOSED = Shut }
local function Reads(events)
    for event, fn in pairs(READ) do events[event] = fn end
    return events
end

---------------------------------------------------------------------------
-- The window's card, command and key
---------------------------------------------------------------------------
CF:NewFeature("training", {
    key = "planWindow", page = "planner", label = "Training planner",
    tip = "A window with what you can train now and what each level to come brings, what it costs, and the way to the nearest trainer. Open it here, with /cf train, or with a key (Options, Keybindings, AddOns).",
    events = Reads({}),
    options = {
        { kind = "button", label = "Open the planner", click = function() R.OpenPlanner() end },
        { kind = "note", label = "Prices with a * are Classic's. Your own are kept each time you open a trainer." },
    },
    Disable = function() if win then win:Hide() end end,
})
local planWindow = CF:Feature("training", "planWindow")

local function Command()
    if planWindow.active then return Toggle() end
    Say("switch the training planner on first: it's on this page.")
    CF.Open("training", "planner")
end
R.Command("train", Command, "/cf train (what you can train and what's coming)")

local key = CreateFrame("Button", "ConvrgeForeverTrainKey", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", Command)
_G["BINDING_NAME_CLICK ConvrgeForeverTrainKey:LeftButton"] = "Training planner"

---------------------------------------------------------------------------
-- Beside the trainer window
---------------------------------------------------------------------------
local trainerPanel
local panel, oneByOne
local run       -- { left = { [ID or name] = agreed price }, want = the one asked for, n, spent }

local function KeyOf(e) return e.id or e.name .. (e.rank or "") end

-- What's worth learning here now: the lines on offer, and later ranks that open up once those are learned.
local function Offered()
    local list, coming, money = {}, {}, Copper()
    local later, sum, all = {}, 0, 0
    for _, e in ipairs(trainer or {}) do
        local before = e.row and e.row.needs
        local ok = e.kind == "available"
            or e.kind == "unavailable" and before and coming[before.id] and e.level <= S.Level() and not S.Known(e.row.id)
        if ok and e.cost and not (e.row and S.Ignored(e.row)) then
            if e.id then coming[e.id] = true end
            all = all + e.cost
            -- A rank can't be bought when the one before it can't.
            if sum + e.cost <= money and not (before and coming[before.id] == "later") then
                sum = sum + e.cost
                list[#list + 1] = e
            else
                if e.id then coming[e.id] = "later" end
                later[#later + 1] = e
            end
        end
    end
    return list, later, sum, all
end

-- Buys the next one of the list. The first is bought by the click itself; should the client want a
-- click for each, the button goes on one at a time (oneByOne, until a reload).
local function BuyNext()
    local r = run
    if not r then return end
    local list = S.ReadTrainer()
    if not list then run = nil return end
    trainer = list
    for _, e in ipairs(list) do
        local price = r.left[KeyOf(e)]
        if price and e.kind == "available" and e.cost and e.cost <= price and e.cost <= Copper() then
            r.want, r.wantPrice = KeyOf(e), e.cost
            r.turn = (r.turn or 0) + 1
            local turn = r.turn
            BuyTrainerService(e.index)
            C_Timer.After(3, function()     -- no answer
                if run == r and r.turn == turn and r.want then
                    run = nil
                    if r.n > 0 and not r.single then oneByOne = true end
                    Say("the trainer didn't answer. Click again to go on.")
                    if panel then panel:Fill() end
                end
            end)
            return
        end
    end
    run = nil
    if r.n > 0 then Say(("learned %d for %s."):format(r.n, Money(r.spent))) end
end

-- After each change of the window: has the one we asked for been learned?
local function Bought()
    local r = run
    if not r or not r.want then return end
    if not trainer then run = nil return end
    for _, e in ipairs(trainer) do
        if KeyOf(e) == r.want and e.kind == "available" then return end     -- not yet
    end
    r.left[r.want] = nil
    r.n, r.spent, r.want = r.n + 1, r.spent + r.wantPrice, nil
    if r.single then run = nil else BuyNext() end
end

local function Start(list, single)
    run = { left = {}, n = 0, spent = 0, single = single }
    for _, e in ipairs(list) do run.left[KeyOf(e)] = e.cost end
    BuyNext()
end

local function LearnClick()
    if run or not BuyTrainerService then return end
    local list, _, sum = Offered()
    if #list == 0 then return end
    if oneByOne then return Start({ list[1] }, true) end
    W.Confirm(("Learn %d spell%s for %s?"):format(#list, #list == 1 and "" or "s", Money(sum)), "Learn", function()
        if trainer and not run then Start(list) end
    end)
end

local function MakePanel()
    local p = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    p:Hide()
    p:SetSize(290, 420)
    p:SetFrameStrata("MEDIUM")
    p:EnableMouse(true)
    W.Flat(p, 0.067, 0.067, 0.067, 0.96, 0.25, 0.25, 0.25, 1)
    local title = W.Header(p, "Worth learning now")
    title:SetPoint("TOPLEFT", 12, -10)
    p.total = W.Text(p, 12)
    W.Span(p.total, p, 12, 30, nil, 12)
    p.list = W.List(p, { { 170, "LEFT", flex = true }, { 80, "RIGHT" } }, 18, 16)
    p.list:SetPoint("TOPLEFT", 6, -64)
    p.list:SetPoint("TOPRIGHT", -6, -64)
    for _, row in ipairs(p.list.rows) do
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", function(self, button)
            local e = self.item and self.item.entry
            if e and button == "RightButton" and e.row then S.Ignore(e.row, true) end
        end)
    end
    p.learn = W.Button(p, "", 180, 24, LearnClick)
    p.learn:SetPoint("BOTTOMLEFT", 12, 12)
    p.plan = W.Button(p, "Planner", 76, 24, function() R.OpenPlanner() end)
    p.plan:SetPoint("BOTTOMRIGHT", -12, 12)

    function p:Fill()
        local frame = ClassTrainerFrame
        if not (trainerPanel.active and trainer and frame and frame:IsShown()) then self:Hide() return end
        local list, later, sum, all = Offered()
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", frame, "TOPRIGHT", 4, 0)
        local items = {}
        local function Put(entries, dear)
            for _, e in ipairs(entries) do
                items[#items + 1] = {
                    cols = { (e.icon and "|T" .. e.icon .. ":14|t " or "") .. e.name .. (e.rank and " " .. W.C(W.GREY, e.rank) or ""), Money(e.cost) },
                    entry = e, r = dear and 0.6 or 0.9, g = dear and 0.6 or 0.9, b = dear and 0.6 or 0.9,
                    tip = function(tt)
                        if e.id and tt.SetSpellByID then tt:SetSpellByID(e.id) else tt:SetText(e.name, 1, 1, 1) end
                        if e.row then tt:AddLine("Right-click: ignore every rank of it", 0.5, 0.8, 1, true) end
                    end,
                }
            end
        end
        Put(list)
        if #later > 0 then
            items[#items + 1] = Heading("Not enough money yet", "", 1, 0.5, 0.5)
            items[#items].cols[2] = Money(all - sum)
            Put(later, true)
        end
        self.list:SetData(items, "Nothing here you'd want now.")
        if #items == 0 then self.total:SetText("")
        else self.total:SetText(("All of it: %s. You have %s."):format(Money(all), W.C(all > Copper() and W.RED or W.GREEN, Money(Copper())))) end
        self.learn:SetShown(#list > 0 and BuyTrainerService ~= nil)
        self.learn.text:SetText(run and "Learning..." or oneByOne and "Learn the next one" or ("Learn all %d (%s)"):format(#list, Money(sum)))
        self:Show()
    end
    panel = p
    W.ApplySkin()
end

local function FillPanel()
    if not trainerPanel.active then return end
    if trainer and not panel then MakePanel() end
    if panel then panel:Fill() end
end

local function Refused(_, addon, what)
    if run and Plain(addon) == "ConvrgeForever" and tostring(Plain(what)):find("BuyTrainerService", 1, true) then
        run = nil
        oneByOne = true
        FillPanel()
    end
end

trainerPanel = CF:NewFeature("training", {
    key = "trainerPanel", page = "planner", label = "Panel beside the trainer window",
    tip = "At your class trainer, a list of what's worth learning now, the total, and what you can't afford yet. One button learns everything you can pay for, after asking. Right-click a spell to ignore it.",
    events = Reads({
        PLAYER_MONEY = function() if trainer then ReadSoon() end end,
        ADDON_ACTION_BLOCKED = Refused, ADDON_ACTION_FORBIDDEN = Refused,
    }),
    options = { { kind = "note", label = "Lines the trainer window's own filter hides aren't in the list." } },
    Disable = function()
        run = nil
        if panel then panel:Hide() end
    end,
})
onRead[#onRead + 1] = function() Bought(); FillPanel() end
S.OnChange(FillPanel)

---------------------------------------------------------------------------
-- Leveling up
---------------------------------------------------------------------------
local function LevelText(level, list)
    local names = {}
    for i = 1, math.min(#list, 2) do names[i] = Named(list[i]) end
    if #list > 2 then names[3] = (#list - 2) .. " more" end
    return ("Level %d: %s"):format(level, table.concat(names, ", "))
end

local function Brought(f, level)
    local list = S.Wanted(S.At(level))
    if #list == 0 then return end
    local id = C_Spell.GetSpellTexture and Plain((C_Spell.GetSpellTexture(list[1].id)))
    CF.Alerts.Show({
        key = "training", icon = id, text = LevelText(level, list), seconds = f:Opt("seconds"), color = { 1, 0.82, 0.2 },
        sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil,
    })
    CF.Alerts.Show({ key = "training.cost", text = ("At the trainer: %s"):format(SumText(list)), seconds = f:Opt("seconds") })
    if f:Opt("chat") then
        local names = {}
        for i, row in ipairs(list) do names[i] = Named(row) end
        Say(("level %d brings %s. Cost: %s."):format(level, table.concat(names, ", "), SumText(list)))
    end
end

CF:NewFeature("training", {
    key = "levelUpToast", page = "planner", label = "What a new level brings",
    tip = "When you level up, shows the spells your trainer now has for you and what they cost.",
    events = Reads({
        PLAYER_LEVEL_UP = function(f, level)
            level = tonumber(Plain(level))
            if level then f:After(2, function() Brought(f, level) end) end
        end,
    }),
    options = {
        { key = "seconds", label = "Stays for (seconds)", kind = "stepper", min = 3, max = 30, default = 10 },
        { key = "chat", label = "Whole list in chat", kind = "check", default = true },
        { key = "sound", label = "Play a sound", kind = "check", default = false },
        { kind = "button", label = "Show a sample", click = function(f)
            local level = S.Next()
            if f.active and level then Brought(f, level) else Say(level and "switch it on first." or "no level to come brings anything new.") end
        end },
    },
})

---------------------------------------------------------------------------
-- The small strip
---------------------------------------------------------------------------
local strip
local miniBar

local function DrawStrip(f)
    f.soon = nil
    if not f.active or not strip or InCombatLockdown() then return end      -- PLAYER_REGEN_ENABLED draws it then
    local list = S.Wanted(S.Now())
    if #list == 0 and not strip.previewing then
        local level = S.Next()
        strip.text:SetText(level and "Next training at level " .. level or "Nothing left to train")
        strip.text:SetTextColor(0.6, 0.6, 0.6)
        strip:SetShown(not f:Opt("hideEmpty"))
    else
        strip.text:SetText(#list == 0 and "3 to train, 1g 20s" or ("%d to train, %s"):format(#list, SumText(list)))
        local short = S.Sum(list) > Copper()
        strip.text:SetTextColor(1, short and 0.6 or 1, short and 0.6 or 1)
        strip:Show()
    end
    strip:SetWidth(math.max(90, math.ceil(strip.text:GetStringWidth() or 0) + 20))
end
local function DrawSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.5, DrawStrip)
end

local function MakeStrip(f)
    strip = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    strip:SetSize(150, 22)
    strip:SetFrameStrata("LOW")
    strip.text = strip:CreateFontString(nil, "OVERLAY")
    strip.text:SetPoint("CENTER")
    function strip:Restyle()
        local look = D.Look()
        D.SetFont(self.text, look, 12)
        D.Paint(self, look)
    end
    strip:Restyle()
    W.OnSkinChanged(function() strip:Restyle() end)
    strip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    strip:SetScript("OnClick", function(_, button) if button == "RightButton" then GoToTrainer() else Toggle() end end)
    strip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("To train now", 1, 1, 1)
        local list = S.Wanted(S.Now())
        for i, row in ipairs(list) do
            if i > 15 then GameTooltip:AddLine((#list - 15) .. " more") break end
            GameTooltip:AddDoubleLine(Named(row), CostText(row), 0.9, 0.9, 0.9, 1, 1, 1)
        end
        GameTooltip:AddLine("Click: the planner. Right-click: waypoint to the nearest trainer.", 0.5, 0.8, 1, true)
        GameTooltip:Show()
    end)
    strip:SetScript("OnLeave", GameTooltip_Hide)
    CF.Layout.Register("training.strip", {
        frame = strip, label = "Training reminder", default = { "TOP", "TOP", 0, -60 }, place = true,
        active = function() return f.active end,
        preview = function(on)
            strip.previewing = on or nil
            DrawStrip(f)
            if not f.active then strip:Hide() end
        end,
    })
end

miniBar = CF:NewFeature("training", {
    key = "miniBar", page = "planner", label = "Training reminder",
    tip = "A small strip with how much you can train and what it costs. Click it for the planner. It changes only outside combat. Move it with /cf move.",
    events = Reads({
        SPELLS_CHANGED = DrawSoon, PLAYER_MONEY = DrawSoon, PLAYER_LEVEL_CHANGED = DrawSoon,
        PLAYER_REGEN_ENABLED = DrawSoon, PLAYER_ENTERING_WORLD = DrawSoon,
    }),
    options = { { key = "hideEmpty", label = "Hide it when there's nothing to train", kind = "check", default = true } },
    Enable = function(f)
        f.soon = nil
        if not strip then MakeStrip(f) end
        DrawSoon(f)
    end,
    Changed = DrawStrip,
    Disable = function() if strip then strip:Hide() end end,
})
S.OnChange(function() if miniBar.active then DrawSoon(miniBar) end end)

---------------------------------------------------------------------------
-- A button on the spellbook
---------------------------------------------------------------------------
local bookButton
local function Attach(f)
    local book = PlayerSpellsFrame and PlayerSpellsFrame.SpellBookFrame
    if not book then return end
    if not bookButton then
        -- Ours, only shown with the spellbook's page and hung under the window, across from its tabs.
        bookButton = W.Button(book, "What can I train?", 140, 24, function() Toggle() end)
        bookButton:SetPoint("TOPRIGHT", PlayerSpellsFrame, "BOTTOMRIGHT", -16, 0)
        W.Tooltip(bookButton, "Opens the training planner.")
        W.ApplySkin()
    end
    bookButton:SetShown(f.active)
end

CF:NewFeature("training", {
    key = "spellbookTab", page = "planner", label = "Button on the spellbook",
    tip = "A button under the spellbook window that opens the training planner.",
    events = Reads({ ADDON_LOADED = function(f, name) if Plain(name) == "Blizzard_PlayerSpells" then f:After(0, Attach) end end }),
    Enable = Attach,
    Disable = function() if bookButton then bookButton:Hide() end end,
})
