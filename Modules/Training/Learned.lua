-- Training & talents: what you just learned (page learned).
--
-- A small window with the spells you learned at a trainer, from a level, a book or a quest,
-- once a run of learning is over: drag them onto a bar from there, and put new ranks where the
-- older ones were. That last job is Bars & macros' (Modules/Bars/Spells.lua): this only calls
-- it. B.Offered, at the bottom, keeps its New ranks card from asking about the same spells.
--
-- Nothing is saved: what you knew when you logged in, or learned since, isn't news.

local _, CF = ...
local W, D, B, R, Plain = CF.W, CF.Display, CF.Bars, CF.Training, CF.Plain

local ROWS, ROW, WIDTH, PAD = 14, 26, 250, 8
local QUIET = 2             -- seconds without another spell before the window opens
local OFFER_FOR = 120       -- how long New ranks leaves a spell to this window

local had = {}              -- [spellID] = true: known before
local pending, waiting = {}, false      -- learned, and not shown yet
local list, news = {}, {}   -- the window's rows (entries of B.Spells()), and every ID they stand for
local offered = {}          -- [spellID] = when the window took it over
local win, feature

local function Say(msg) CF.Print(msg, "Just learned") end

local function Remember()
    for _, s in ipairs(B.Spells()) do had[s.id] = true end
end

---------------------------------------------------------------------------
-- New ranks: whether this window offers them, and where they'd go
---------------------------------------------------------------------------
-- Not when something else puts them there by itself: our New ranks card, or EllesmereUI.
local function Offers(f)
    if not (f.active and f:Opt("ranks")) then return false end
    local ours, theirs = CF:Feature("bars", "newRanks"), EllesmereUI and CF.Overlaps.Find("newRanks")
    if ours and ours.active and ours:Opt("how") == "auto" then return false end
    return not (theirs and CF.Overlaps.Theirs(theirs))
end

local function Plan(f)
    if not Offers(f) or not next(news) then return end
    local plan = B.NewsPlan(news)
    local n = #plan.macros
    for _, s in ipairs(plan.slots) do if not s.why then n = n + 1 end end
    return n > 0 and plan or nil, n
end

function B.Offered(ids)
    if not (feature and Offers(feature)) then return false end
    local mine = false
    for id in pairs(ids) do
        if pending[id] or offered[id] and GetTime() - offered[id] < OFFER_FOR then mine = true
        elseif not had[id] then return false end        -- learned where this window doesn't look
    end
    return mine
end

---------------------------------------------------------------------------
-- A border around the buttons that hold a new spell. Our own frames: the game's glow is
-- drawn by its buttons' code, which addons shouldn't run.
---------------------------------------------------------------------------
local BARS = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarLeftButton", "MultiBarRightButton",
    "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }
local glows = {}

local function Glow(i)
    local g = glows[i]
    if not g then
        g = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        g:SetFrameStrata("HIGH")
        g:EnableMouse(false)
        g.pulse = g:CreateAnimationGroup()
        g.pulse:SetLooping("BOUNCE")
        local a = g.pulse:CreateAnimation("Alpha")
        a:SetFromAlpha(1)
        a:SetToAlpha(0.25)
        a:SetDuration(0.6)
        glows[i] = g
    end
    local c = D.Look().accent
    g:SetBackdrop({ edgeFile = W.WHITE, edgeSize = 2 })
    g:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    return g
end

local function DrawGlows(f)
    local used = 0
    if f.active and f:Opt("glow") and win and win:IsShown() and not win.sample and #list > 0 then
        local new = {}
        for _, s in ipairs(list) do new[s.id] = true end
        for _, bar in ipairs(BARS) do
            for i = 1, 12 do
                local button = _G[bar .. i]
                local slot = button and button:IsVisible() and Plain(button.action)
                local a = type(slot) == "number" and B.Action(slot)
                if a and new[a.id] and (a.kind == "spell" or a.kind == "macro" and a.sub == "spell") then
                    used = used + 1
                    local g = Glow(used)
                    g:ClearAllPoints()
                    g:SetPoint("TOPLEFT", button, "TOPLEFT", -2, 2)
                    g:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -2)
                    g:Show()
                    g.pulse:Play()
                end
            end
        end
    end
    for i = used + 1, #glows do glows[i].pulse:Stop(); glows[i]:Hide() end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local Draw

local function MakeRow(i)
    local r = CreateFrame("Button", nil, win)
    r:SetHeight(ROW)
    r:SetPoint("TOPLEFT", PAD, -(30 + (i - 1) * ROW))
    r:SetPoint("TOPRIGHT", -PAD, -(30 + (i - 1) * ROW))
    local over = r:CreateTexture(nil, "HIGHLIGHT")
    over:SetAllPoints()
    over:SetColorTexture(1, 1, 1, 0.07)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(ROW - 4, ROW - 4)
    r.icon:SetPoint("LEFT", 1, 0)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.rank = W.Text(r, 11, 0.6, 0.6, 0.6)
    r.rank:SetPoint("RIGHT", -2, 0)
    r.name = W.Text(r, 12, 1, 1, 1)
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetPoint("RIGHT", r.rank, "LEFT", -6, 0)
    r:RegisterForDrag("LeftButton")
    local function Take(self)
        if self.spell and not self.spell.passive then B.Grab(self.spell.id) end
    end
    r:SetScript("OnDragStart", function(self) if not GetCursorInfo() then Take(self) end end)
    r:SetScript("OnClick", Take)
    r:SetScript("OnEnter", function(self)
        if not self.spell then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetSpellByID(self.spell.id)
        if not self.spell.passive then GameTooltip:AddLine("Drag it onto a bar, or click to pick it up.", 0.6, 0.6, 0.6) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", GameTooltip_Hide)
    return r
end

local function Make(f)
    win = CreateFrame("Frame", "ConvrgeForeverLearned", UIParent, "BackdropTemplate")
    win:SetFrameStrata("HIGH")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetSize(WIDTH, 80)
    win:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverLearned")
    win.title = W.Text(win, 13, 1, 1, 1)
    win.title:SetPoint("TOPLEFT", PAD, -9)
    win.close = W.Button(win, "x", 20, 18, function() win:Hide() end)
    win.close:SetPoint("TOPRIGHT", -6, -6)
    win.more = W.Text(win, 11, 0.6, 0.6, 0.6)
    win.rows = {}
    win.offer = W.Button(win, "", WIDTH - 2 * PAD, 22, function()
        local ready, why = B.Ready()
        if not ready then return Say(why .. ".") end
        if win.undo then
            win.undo = nil
            B.PutBack()
        else
            local plan = Plan(f)
            win.undo = plan and B.PutRanks(plan) > 0 or nil
        end
        Draw(f)
    end)
    W.Tooltip(win.offer, "Puts each new rank where the rank that was your highest is, on your bars and in macros that name it. Ranks you kept on purpose stay.")
    win:SetScript("OnHide", function() win.undo = nil; DrawGlows(f) end)
    CF.Layout.Register("training.learned", {
        frame = win, label = "Just learned", default = { "RIGHT", "RIGHT", -260, 60 }, place = true, edge = "TOP",
        active = function() return f.active end,
        preview = function(on)
            if on and not win:IsShown() then
                win.sample = true
                Draw(f)
                win:Show()
            elseif not on and win.sample then
                win.sample = nil
                win:Hide()
            end
        end,
    })
    W.OnSkinChanged(function() if win:IsShown() then Draw(f) end end)
end

function Draw(f)
    local rows = win.sample and { { id = 6603, name = "A new spell", rank = 2, icon = 134400 }, { id = 6603, name = "Another one", icon = 134400 } } or list
    D.Paint(win, D.Look())
    win.title:SetText(#rows == 1 and "You learned a spell" or ("You learned %d spells"):format(#rows))
    local shown = math.min(#rows, ROWS)
    for i = 1, math.max(shown, #win.rows) do
        local r, s = win.rows[i], rows[i]
        if not r then r = MakeRow(i); win.rows[i] = r end
        r.spell = i <= shown and s or nil
        r:SetShown(i <= shown)
        if i <= shown then
            r.icon:SetTexture(s.icon or 134400)
            r.name:SetText(s.name)
            r.rank:SetText(s.passive and "Passive" or s.rank and "Rank " .. s.rank or "")
        end
    end
    local h = 30 + shown * ROW
    win.more:SetShown(#rows > shown)
    if #rows > shown then
        win.more:SetText(("and %d more"):format(#rows - shown))
        win.more:ClearAllPoints()
        win.more:SetPoint("TOPLEFT", PAD, -(h + 2))
        h = h + 18
    end
    local plan, n
    if not win.sample and not win.undo then plan, n = Plan(f) end
    win.offer:SetShown(plan ~= nil or win.undo == true)
    if plan or win.undo then
        win.offer.text:SetText(win.undo and "Put the older ranks back" or n == 1 and "Replace the older rank in 1 place" or ("Replace older ranks in %d places"):format(n))
        win.offer:ClearAllPoints()
        win.offer:SetPoint("TOPLEFT", PAD, -(h + 6))
        h = h + 28
    end
    win:SetHeight(h + PAD)
    DrawGlows(f)
end

local function CloseLater(f)
    local seconds = f:Opt("seconds")
    if seconds <= 0 then return end
    f.closing = (f.closing or 0) + 1
    local mine = f.closing
    local function Close()
        if f.closing ~= mine or not win:IsShown() or win.sample then return end
        if win:IsMouseOver() then return f:After(2, Close) end
        win:Hide()
    end
    f:After(seconds, Close)
end

local function Open(f)
    if not win then Make(f) end
    win.sample = nil
    Draw(f)
    win:Show()
    DrawGlows(f)
    W.ApplySkin()
    CloseLater(f)
end

---------------------------------------------------------------------------
-- Learning
---------------------------------------------------------------------------
local atTrainer, leftTrainer = false, 0
CF.On("TRAINER_SHOW", function() atTrainer = true end)
CF.On("TRAINER_CLOSED", function() atTrainer, leftTrainer = false, GetTime() end)

local function Settle(f)
    waiting = false
    if not f.active or not next(pending) then return end
    local now, open, fresh = GetTime(), win and win:IsShown() and not win.sample, false
    for _, s in ipairs(B.Spells()) do
        if pending[s.id] and not s.offSpec and (not s.passive or f:Opt("passive")) then
            if not fresh then
                fresh = true
                if not open then list, news = {}, {} end    -- still open: the new ones join it
                if win then win.undo = nil end
            end
            news[s.id] = true
            -- Two ranks of one spell in the same run: the higher one is enough.
            local at
            for i, old in ipairs(list) do if old.name == s.name and old.rank and s.rank then at = i end end
            if not at then list[#list + 1] = s
            elseif list[at].rank < s.rank then list[at] = s end
        end
    end
    for id in pairs(pending) do offered[id] = now end
    pending = {}
    Remember()
    if fresh then Open(f) end
end

local function Learned(f, id)
    id = Plain(id)
    if type(id) ~= "number" or had[id] then return end
    if f:Opt("trainer") and not atTrainer and GetTime() - leftTrainer > 1 then return end
    pending[id] = true
    waiting = true
    f.turn = (f.turn or 0) + 1
    local turn = f.turn
    f:After(QUIET, function()
        if f.turn == turn then CF.AfterCombat("training.learned", function() Settle(f) end) end
    end)
end

-- Bars change in bursts, so the window follows once they're done.
local function BarsChanged(f)
    if f.redraw or not (win and win:IsShown()) or win.sample then return end
    f.redraw = true
    f:After(0.3, function()
        f.redraw = nil
        if win:IsShown() then Draw(f) end
    end)
end

feature = CF:NewFeature("training", {
    key = "learned", page = "learned",
    label = "Show what you just learned",
    tip = "After you learn spells, at a trainer, from a level, a book or a quest, a small window lists them, one window for everything you learned in a row. Drag them onto a bar from there. Move it with /cf move.",
    options = {
        { key = "trainer", label = "Only at a trainer", default = false },
        { key = "passive", label = "Passive ones too", default = false },
        { key = "glow", label = "Mark the buttons that have the new spells", default = true, tip = "A border around them on the game's own action bars, for as long as the window is open." },
        { key = "ranks", label = "Offer to replace older ranks", default = true,
            tip = "A button in the window that puts new ranks where the older ones are, on your bars and in macros. New ranks, in Bars & macros, then doesn't ask about them as well. If that's set to do it by itself, or EllesmereUI does, there's no button." },
        { key = "seconds", label = "Close after (seconds, 0 = stays)", kind = "stepper", min = 0, max = 120, step = 5, big = 30, default = 0 },
        { kind = "button", label = "Check my bars now", width = 200, tip = "Lists every lower rank that's on a bar. You choose which ones are replaced.",
            click = function() B.OpenRanks() end },
        { kind = "button", label = "Forget the ranks I kept", width = 200, tip = "Ranks you chose to keep on your bars count as older ranks again.",
            click = function()
                local n = B.ForgetKept()
                Say(n == 0 and "you haven't kept any." or n == 1 and "forgot 1 you kept." or ("forgot %d you kept."):format(n))
            end },
    },
    events = {
        LEARNED_SPELL_IN_SKILL_LINE = Learned,
        PLAYER_ENTERING_WORLD = function() if not next(pending) then Remember() end end,
        ACTIONBAR_SLOT_CHANGED = BarsChanged,
        ACTIONBAR_PAGE_CHANGED = BarsChanged,
        UPDATE_BONUS_ACTIONBAR = BarsChanged,
        UPDATE_MACROS = BarsChanged,
    },
    Enable = function(f)
        f.redraw = nil
        Remember()
        if not win then Make(f) end
    end,
    Changed = function(f) if win and win:IsShown() then Draw(f) end end,
    Disable = function(f)
        pending, waiting = {}, false
        if win then win.sample = nil; win:Hide() end
        DrawGlows(f)
    end,
})

R.Command("learned", function()
    if not feature.active then return CF.Open("training", "learned") end
    if #list == 0 then return Say(waiting and "one moment." or "nothing since you logged in.") end
    Open(feature)
end, "/cf learned (what you learned last)")
