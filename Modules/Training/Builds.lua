-- Talents: the planner window, and what we lay over the game's talent window.
--
-- The planner draws the trees from the client's own data and never spends anything.
-- Over the game's window (or EllesmereUI's classic one) our own frames sit on top of its
-- talents: their buttons are looked up by node ID, nothing of theirs is written to.
-- "Put my points in" makes the next talents pending there, as clicking them would; the
-- player still presses Apply.

local _, CF = ...
local M, R, W, D = CF.modules.training, CF.Training, CF.W, CF.Display
local T = R.Talents
local win, overlay

local CELL, ICON, ROW_H, TREE_W = 44, 36, 53, 176
local GREEN, GOLD, GREY, RED = { 0.35, 0.9, 0.35 }, { 1, 0.82, 0.2 }, { 0.55, 0.55, 0.55 }, { 1, 0.4, 0.4 }

---------------------------------------------------------------------------
-- The planner
---------------------------------------------------------------------------
local function Tip(b)
    local n, st = b.node, win.state
    if not n then return end
    local rank = st.ranks[n.id] or 0
    GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
    GameTooltip:SetText(T.Name(n), 1, 1, 1)
    GameTooltip:AddLine(("Rank %d of %d"):format(rank, n.max), 0.7, 0.7, 0.7)
    local function Text(r)
        local text = C_Traits.GetTraitDescription and n.entry and C_Traits.GetTraitDescription(n.entry, r)
        if (not text or text == "") and n.spell and C_Spell.GetSpellDescription then text = C_Spell.GetSpellDescription(n.spell) end
        return text
    end
    local now = Text(math.max(1, rank))
    if now and now ~= "" then GameTooltip:AddLine(now, 1, 0.82, 0, true) end
    if rank > 0 and rank < n.max then
        local nxt = Text(rank + 1)
        if nxt and nxt ~= "" and nxt ~= now then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Next rank", 1, 1, 1)
            GameTooltip:AddLine(nxt, 1, 0.82, 0, true)
        end
    end
    local why = T.Why(st, n)
    if why and rank < n.max then GameTooltip:AddLine(why, 1, 0.4, 0.4, true) end
    if win.compare and win.mine then
        GameTooltip:AddLine(("You have %d."):format(win.mine[n.id] or 0), 0.4, 0.8, 1)
    end
    GameTooltip:AddLine("Left-click adds a point, right-click takes one out.", 0.5, 0.5, 0.5, true)
    GameTooltip:Show()
end

local function Click(b, button)
    local n = b.node
    local x = win.picked
    if not n then return end
    if button == "RightButton" then
        if not x then return end
        local order, why = T.Without(x.order, n.id)
        if not order then win:Tell(why, true) return end
        win:Tell()
        win.step = nil
        T.SetOrder(x, order)
    else
        local order, left, st = T.Repair(x and x.order or {})
        if #left > 0 then win:Tell("Some of its points can't be had any more and are left out.") end
        local why = T.Why(st, n)
        if why then win:Tell(why, true) return end
        if not x then
            x = T.Add("New build")
            win.picked = x
        end
        order[#order + 1] = n.id
        if #left == 0 then win:Tell() end
        win.step = nil
        T.SetOrder(x, order)
    end
    Tip(b)
end

local function NewTalent(parent)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(ICON, ICON)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.rank = W.Text(b, 11)
    b.rank:SetPoint("BOTTOMRIGHT", 3, -5)
    b.mine = W.Text(b, 11)
    b.mine:SetPoint("TOPLEFT", -3, 5)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.12)
    b:SetScript("OnEnter", Tip)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:SetScript("OnClick", Click)
    return b
end

local function DrawTree(w, i, tree)
    local p = w.trees[i]
    p:SetShown(tree ~= nil)
    if not tree then return end
    p.icon:SetTexture(tree.icon)
    p.name:SetText(tree.name)
    p.points:SetText(w.state.spent[i] or 0)
    local nodes, lines = T.Tree().nodes, 0
    for k, n in ipairs(tree.nodes) do
        local b = p.buttons[k]
        if not b then b = NewTalent(p); p.buttons[k] = b end
        b.node = n
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 4 + n.col * CELL, -(28 + n.row * ROW_H))
        b.icon:SetTexture(T.Icon(n))
        local rank, open = w.state.ranks[n.id] or 0, not T.Why(w.state, n)
        local c = rank >= n.max and GOLD or (rank > 0 or open) and GREEN or GREY
        b.icon:SetDesaturated(rank == 0 and not open)
        b.icon:SetAlpha((rank > 0 or open) and 1 or 0.5)
        W.Paint(b, 0.03, 0.03, 0.03, 1, c[1], c[2], c[3], rank > 0 and 1 or 0.45)
        b.rank:SetText((rank > 0 or open) and rank .. "/" .. n.max or "")
        b.rank:SetTextColor(c[1], c[2], c[3])
        local have = w.compare and w.mine and (w.mine[n.id] or 0)
        local show = have and (have > 0 or rank > 0)
        b.mine:SetText(show and have or "")
        local mc = show and (have == rank and GREEN or have < rank and GOLD or RED) or GREY
        b.mine:SetTextColor(mc[1], mc[2], mc[3])
        b:Show()
        -- What it needs: a line from there
        for _, list in ipairs({ n.all, n.any }) do
            for _, id in ipairs(list) do
                local from = nodes[id]
                if from.tree == n.tree and from.row <= n.row then
                    lines = lines + 1
                    local l = p.lines[lines]
                    if not l then l = p:CreateTexture(nil, "BACKGROUND"); p.lines[lines] = l end
                    local lit = (w.state.ranks[id] or 0) >= from.max
                    local lc = lit and GOLD or GREY
                    l:SetColorTexture(lc[1], lc[2], lc[3], lit and 0.9 or 0.4)
                    l:ClearAllPoints()
                    if from.row == n.row then
                        local a = math.min(from.col, n.col)
                        l:SetSize(math.abs(from.col - n.col) * CELL - ICON, 3)
                        l:SetPoint("TOPLEFT", 4 + a * CELL + ICON, -(28 + n.row * ROW_H + ICON / 2))
                    else
                        l:SetSize(3, (n.row - from.row) * ROW_H - ICON)
                        l:SetPoint("TOPLEFT", 4 + n.col * CELL + ICON / 2, -(28 + from.row * ROW_H + ICON))
                    end
                    l:Show()
                end
            end
        end
    end
    for k = #tree.nodes + 1, #p.buttons do p.buttons[k]:Hide() end
    for k = lines + 1, #p.lines do p.lines[k]:Hide() end
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverBuilds", UIParent, "BackdropTemplate")
    win = w
    w:SetSize(1000, 560)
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
    tinsert(UISpecialFrames, "ConvrgeForeverBuilds")
    w.state = { ranks = {}, rows = {}, spent = { 0, 0, 0 }, total = 0 }

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Talent Builds")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    function w:Tell(text, bad)
        self.hint:SetText(text and (bad and W.C(W.YELLOW, text) or text)
            or not self.picked and "Pick a build, or click a talent to start one." or "")
    end
    local function Problem(why) w:Tell(why:sub(1, 1):upper() .. why:sub(2) .. (why:find("%.$") and "" or "."), true) end
    local function Typed()
        local text = strtrim(w.box:GetText() or "")
        w.box:SetText("")
        w.box:ClearFocus()
        return text ~= "" and text or nil
    end

    -- Left: your builds
    w.box = W.EditBox(w, 200, "Name")
    w.box:SetPoint("TOPLEFT", 14, -38)
    w.new = W.Button(w, "New", 56, 22, function() w:Pick(T.Add(Typed() or "New build")) end)
    w.new:SetPoint("TOPLEFT", 14, -68)
    w.save = W.Button(w, "Save mine", 78, 22, function()
        local b, why = T.SaveMine(Typed())
        if not b then return Problem(why) end
        w:Pick(b)
        w:Tell("The game doesn't say in what order you took them, so the order is ours: the biggest tree first.")
    end)
    w.save:SetPoint("LEFT", w.new, "RIGHT", 4, 0)
    W.Tooltip(w.save, "Keeps the talents you have now as a build.")
    w.import = W.Button(w, "Import", 58, 22, function()
        W.TextBox("Import A Build", "Paste a build shared from here, or the game's own talent text.", "", function(text)
            local b, why = T.Import(text)
            if not b then return why end
            w:Pick(b)
            w:Tell(b.name .. " is kept. " .. (why or ""))
        end)
    end)
    w.import:SetPoint("LEFT", w.save, "RIGHT", 4, 0)

    w.list = W.List(w, { { 120, "LEFT", flex = true }, { 56, "RIGHT" } }, 20, 16)
    w.list:SetPoint("TOPLEFT", 14, -98)
    w.list:SetPoint("BOTTOMRIGHT", w, "BOTTOMLEFT", 214, 104)

    local function Button(label, width, y, prev, fn, tip)
        local b = W.Button(w, label, width, 22, function() if w.picked then fn(w.picked) end end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("BOTTOMLEFT", 14, y) end
        if tip then W.Tooltip(b, tip) end
        w.actions[#w.actions + 1] = b
        return b
    end
    w.actions = {}
    w.follow = Button("Follow", 116, 72, nil, function(x)
        local group = T.Group()
        if T.Followed(group) == x then
            T.Follow(nil, group)
            return w:Tell("You no longer follow a build with these talents.")
        end
        T.Follow(x, group)
        local on = CF:Feature("training", "followed").active or overlay.active
        w:Tell(on and "You follow " .. x.name .. " with the talents you have active." or "Now switch on \"Follow a build\" in /cf > Training & Talents > Talents to be told what to take.", not on)
        local set = T.BarSet(x)
        if set then W.Confirm(("Look at its bar set too, %s?"):format(set.name), "Look", function() T.BarSets().Open(set) end) end
    end)
    w.rename = Button("Rename", 80, 72, w.follow, function(x)
        local ok, why = T.Rename(x, w.box:GetText())
        if not ok then return Problem(why) end
        Typed()
        w:Tell("It's called " .. x.name .. " now.")
    end, "Uses the name typed in the box at the top.")
    w.copy = Button("Copy", 64, 44, nil, function(x)
        w:Pick(T.Add(Typed() or x.name .. " copy", CF.DeepCopy(x.order), x.notes))
    end)
    w.notesButton = Button("Notes", 64, 44, w.copy, function(x)
        local f = W.TextBox("Notes for " .. x.name, "Write what you like. They're shared along with the build.", x.notes or "", function(text) T.SetNotes(x, text) end)
        f.ok.text:SetText("Keep")
    end)
    w.delete = Button("Delete", 64, 44, w.notesButton, function(x)
        W.Confirm(("Delete the build %s?"):format(x.name), "Delete", function()
            T.Delete(x)
            if w.picked == x then w:Pick(nil) end
        end)
    end)
    w.share = Button("Share", 96, 16, nil, function(x)
        W.TextBox("Share " .. x.name, "Press Ctrl-C to copy it.", T.Export(x))
    end, "Text for another ConvrgeForever player, with the order and your notes.")
    w.game = Button("Game's text", 100, 16, w.share, function(x)
        local text = T.GameText(x)
        if not text then return Problem(#x.order == 0 and "there are no points in it" or "the game can't tell right now") end
        W.TextBox(x.name .. ", as the game writes it", "Press Ctrl-C to copy it. It holds the points, not the order.", text)
    end, "The game's own talent text, for sites and tools that read it. It holds the points, not the order.")

    -- Middle: the trees
    w.trees = {}
    for i = 1, 3 do
        local p = CreateFrame("Frame", nil, w)
        p:SetSize(TREE_W, 28 + 7 * ROW_H)
        p:SetPoint("TOPLEFT", 232 + (i - 1) * (TREE_W + 12), -38)
        p.icon = p:CreateTexture(nil, "ARTWORK")
        p.icon:SetSize(18, 18)
        p.icon:SetPoint("TOPLEFT", 4, -2)
        p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        p.name = W.Text(p, 12, 1, 1, 1)
        p.name:SetPoint("LEFT", p.icon, "RIGHT", 6, 0)
        p.name:SetWidth(118)
        p.points = W.AccentText(p, 14)
        p.points:SetPoint("TOPRIGHT", -8, -4)
        p.buttons, p.lines = {}, {}
        w.trees[i] = p
    end
    w.none = W.Text(w, 12, 0.6, 0.6, 0.6)
    w.none:SetPoint("TOPLEFT", 240, -80)
    w.none:SetText("The game hasn't loaded your talents yet. Open its talent window once, then try again.")
    w.total = W.Text(w, 12, 1, 1, 1)
    w.total:SetPoint("BOTTOMLEFT", 236, 72)
    w.check = W.Check(w, "Compare with my talents", function() return w.compare end, function(v) w.compare = v; w:Refresh() end,
        "Your ranks at the top left of each talent: green when they match, yellow when the build has more, red when you have more.")
    w.check:SetPoint("BOTTOMLEFT", 236, 44)
    w.sets = { { 0, "None" } }
    w.bar = W.Pick(w, "Bar set", w.sets, function() return w.picked and T.BarSet(w.picked) and w.picked.barset or 0 end,
        function(v) if w.picked then w.picked.barset = v ~= 0 and v or nil end end)
    w.bar:SetPoint("BOTTOMLEFT", 510, 44)
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 236, 14, "BOTTOM", 214)

    -- Right: the order
    local head = W.Header(w, "Order")
    head:SetPoint("TOPLEFT", 800, -40)
    w.earlier = W.Button(w, "Earlier", 60, 20, function() w:Move(-1) end)
    w.earlier:SetPoint("TOPRIGHT", -70, -38)
    w.later = W.Button(w, "Later", 52, 20, function() w:Move(1) end)
    w.later:SetPoint("TOPRIGHT", -14, -38)
    W.Tooltip(w.earlier, "Pick a point in the list first.")
    W.Tooltip(w.later, "Pick a point in the list first.")
    w.order = W.List(w, { { 24, "RIGHT" }, { 130, "LEFT", flex = true } }, 18, 20)
    w.order:SetPoint("TOPLEFT", 796, -64)
    w.order:SetPoint("BOTTOMRIGHT", -10, 104)
    w.noteText = W.Text(w, 11, 0.7, 0.7, 0.7)
    w.noteText:SetPoint("TOPLEFT", w, "BOTTOMRIGHT", -200, 94)
    w.noteText:SetPoint("BOTTOMRIGHT", -14, 14)
    w.noteText:SetWordWrap(true)
    w.noteText:SetJustifyV("TOP")

    function w:Pick(b)
        self.picked, self.step = b, nil
        self:Tell()
        self:Refresh()
    end
    function w:Move(dir)
        local x = self.picked
        if not x then return end
        if not self.step then return Problem("pick a point in the order first") end
        local order, at = T.Move(x.order, self.step, dir)
        if not order then return Problem(at) end
        self.step = at
        self:Tell()
        T.SetOrder(x, order)
    end

    function w:Refresh()
        local t, list, there = T.Tree(true), T.List(), false
        local followed = T.Followed()
        for _, b in ipairs(list) do there = there or b == self.picked end
        if not there then self.picked = followed or list[1] end
        local x = self.picked
        local rows = {}
        for _, b in ipairs(list) do
            rows[#rows + 1] = { cols = { b.name .. (b == followed and W.C("888888", "  followed") or ""), T.Split(b) }, mark = b == x,
                onClick = function() self:Pick(b) end }
        end
        self.list:SetData(rows, "No builds yet.")
        for _, b in ipairs(self.actions) do b:SetShown(x ~= nil) end
        self.follow.text:SetText(x and x == followed and "Stop following" or "Follow")
        self.none:SetShown(not t)
        for i = 1, 3 do if not t then self.trees[i]:Hide() end end
        local steps = {}
        self.noteText:SetText(x and x.notes or "")
        self.earlier:SetShown(x ~= nil)
        self.later:SetShown(x ~= nil)
        local S = T.BarSets()
        self.bar:SetShown(x ~= nil and S ~= nil)
        if S then
            wipe(self.sets)
            self.sets[1] = { 0, "None" }
            for _, s in ipairs(S.Mine()) do self.sets[#self.sets + 1] = { s.id, s.name } end
            self.bar.Refresh()
        end
        if not t then self.order:SetData(steps, ""); self.total:SetText("") return end

        local order, left, st = T.Repair(x and x.order or {})
        self.state, self.mine = st, T.Current()
        for i = 1, 3 do DrawTree(self, i, t.trees[i]) end
        local count = {}
        for i, id in ipairs(order) do
            local n = t.nodes[id]
            count[id] = (count[id] or 0) + 1
            steps[i] = { cols = { T.FIRST + i - 1, ("%s %d/%d"):format(T.Name(n), count[id], n.max) }, mark = i == self.step,
                onClick = function() self.step = i; self:Refresh() end }
        end
        self.order:SetData(steps, "Nothing taken yet.")
        local text = ("%d of %d points"):format(st.total, T.POINTS) .. (st.total > 0 and (", done at level %d"):format(T.FIRST + st.total - 1) or "")
        if #left > 0 then text = text .. W.C(W.YELLOW, ("  %s in it can't be had"):format(T.Count(#left, "point"))) end
        if x and self.compare then
            local s = T.Status(x)
            if s then text = text .. "   " .. T.Words(s) end
        end
        self.total:SetText(text)
        self.check.Refresh()
    end
    w:SetScript("OnShow", function(self) self:Tell(); self:Refresh() end)
    w:SetScript("OnHide", function(self) self.box:ClearFocus() end)
    return w
end

function T.Open(b)
    if not (T.feature.active or overlay.active or CF:Feature("training", "followed").active) then
        CF.Print("switch Talent builds on first, in /cf > Training & Talents.")
        return
    end
    if not win then MakeWindow() end
    if b then win.picked, win.step = b, nil end
    if win:IsShown() then win:Refresh() else win:Show() end
    W.ApplySkin(win)
    return win
end
function T.Close() if win then win:Hide() end end

-- Your talents changed: with the planner open, once the burst of events is over.
local soon
local function Soon()
    if soon or not (win and win:IsShown()) then return end
    soon = true
    C_Timer.After(0.3, function() soon = nil; if win:IsShown() then win:Refresh() end end)
end
for _, e in ipairs({ "TRAIT_CONFIG_UPDATED", "TRAIT_TREE_CURRENCY_INFO_UPDATED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED" }) do CF.On(e, Soon) end

---------------------------------------------------------------------------
-- Over the talent window
---------------------------------------------------------------------------
-- The two windows a talent can be on. Each says when it's up, and gives the button for a node.
local game = { x = 6, y = -20, stage = true }
function game.Frame() return PlayerSpellsFrame end
function game.Area()
    local p = PlayerSpellsFrame
    local t = p and p.TalentsFrame
    if t and t:IsVisible() and not (p.IsInspecting and p:IsInspecting()) then return t end
end
function game.Group()      -- the tab that's open may be your other talents
    local config = game.Area():GetConfigID()
    for g = 1, 2 do if config and T.Config(g) == config then return g end end
end
function game.Button(id)
    local map = game.Area().nodeIDToButton
    return map and map[id]
end

local eui = { x = -28, y = -14 }
function eui.Frame() return EUI_ClassicTalents end
function eui.Area() local f = EUI_ClassicTalents; return f and f:IsVisible() and f.canvas or nil end
function eui.Group() return T.Group() end
function eui.Button(id)
    for _, b in ipairs(EUI_ClassicTalents.talents or {}) do if b.nodeID == id and b:IsShown() then return b end end
end

local host, panel, ticker
local marks, shownStamp = {}, nil

local function Mark(i, area, button)
    local m = marks[i]
    if not m then
        m = CreateFrame("Frame", nil, area)
        m:EnableMouse(false)
        m.glow = m:CreateTexture(nil, "OVERLAY")
        m.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        m.glow:SetBlendMode("ADD")
        m.glow:SetPoint("CENTER")
        m.back = m:CreateTexture(nil, "ARTWORK")
        m.back:SetColorTexture(0, 0, 0, 0.8)
        m.text = m:CreateFontString(nil, "OVERLAY")
        m.text:SetPoint("TOPRIGHT", 5, 5)
        m.back:SetPoint("TOPLEFT", m.text, "TOPLEFT", -2, 1)
        m.back:SetPoint("BOTTOMRIGHT", m.text, "BOTTOMRIGHT", 2, -1)
        marks[i] = m
    end
    m:SetParent(area)
    m:SetFrameLevel(button:GetFrameLevel() + 10)
    m:ClearAllPoints()
    m:SetPoint("TOPLEFT", button, "TOPLEFT")
    m:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT")
    m.button = button
    return m
end

local function Clear(from) for i = from or 1, #marks do marks[i]:Hide(); marks[i].id = nil end end

local function DrawMarks(f, area, build, s)
    local used = 0
    if build and s then
        local want = {}
        for _, id in ipairs(build.order) do want[id] = (want[id] or 0) + 1 end
        local nxt = s.free > 0 and s.next[1]
        local look = D.Look()
        for id in pairs(T.Tree().nodes) do
            local plan, have = want[id] or 0, s.ranks[id] or 0
            local glow = f:Opt("glow") and nxt and nxt.node.id == id
            local number = f:Opt("preview") and (plan > 0 or have > 0)
            local b = (glow or number) and host.Button(id)
            if b and b:IsVisible() then
                used = used + 1
                local m = Mark(used, area, b)
                m.id = id
                m.glow:SetShown(glow and true or false)
                if glow then
                    local size = b:GetWidth() * 1.8
                    m.glow:SetSize(size, size)
                    m.glow:SetVertexColor(look.accent[1], look.accent[2], look.accent[3])
                end
                m.text:SetShown(number and true or false)
                m.back:SetShown(number and true or false)
                D.SetFont(m.text, look, 13, "OUTLINE")
                m.text:SetText(plan)
                local c = have == plan and GREEN or have < plan and GOLD or RED
                m.text:SetTextColor(c[1], c[2], c[3])
                m:Show()
            end
        end
    end
    Clear(used + 1)
end

local PANEL_W = 236
local function MakePanel()
    local p = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    p:SetWidth(PANEL_W)
    p:SetClampedToScreen(true)
    p:EnableMouse(true)
    p:SetMovable(true)
    p:RegisterForDrag("LeftButton")
    W.Flat(p, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    p:SetScript("OnDragStart", p.StartMoving)
    p:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local at = host and host.Frame()
        if at and self:GetLeft() and at:GetRight() then
            M.db.talentPanel = { math.floor(self:GetLeft() - at:GetRight() + 0.5), math.floor(self:GetTop() - at:GetTop() + 0.5) }
            self:Place()
        end
    end)
    p.title = W.Text(p, 12, 1, 1, 1)
    p.title:SetPoint("TOPLEFT", 10, -7)
    p.title:SetText("Talent Build")
    p.fold = W.Button(p, "-", 20, 18, function() M.db.talentFold = not p:Folded(); p:Draw() end)
    p.fold:SetPoint("TOPRIGHT", -4, -4)

    local b = CreateFrame("Frame", nil, p)
    b:SetPoint("TOPLEFT", 0, -26)
    b:SetPoint("BOTTOMRIGHT")
    p.body = b
    p.choices = { { 0, "None" } }
    p.pick = W.Pick(b, "Follow", p.choices, function() local x = p.group and T.Followed(p.group); return x and x.id or 0 end,
        function(v) if p.group then T.Follow(v ~= 0 and T.Get(v) or nil, p.group) end end)
    p.pick:SetPoint("TOPLEFT", 10, -4)
    p.text = W.Text(b, 11, 0.8, 0.8, 0.8)
    W.Span(p.text, b, 10, 32, nil, 10)
    p.show = W.Check(b, "Show the whole build", function() return overlay:Opt("preview") end, function(v) overlay:SetOpt("preview", v) end,
        "The build's ranks on every talent: green when you have them, yellow when there's more to take, red when you have more.")
    p.plan = W.Button(b, "Planner", 74, 22, function() T.Open(p.group and T.Followed(p.group)) end)
    p.plan:SetPoint("BOTTOMLEFT", 10, 10)
    p.show:SetPoint("BOTTOMLEFT", 10, 38)
    p.take = W.Button(b, "Put my points in", 130, 22, function()
        local x, group = T.Followed(p.group), p.group
        if not x then return end
        local list, why = T.CanStage(x, group)
        if not list then return T.Say(why .. ".") end
        local count, names, seen = {}, {}, {}
        for _, q in ipairs(list) do count[q.node.id] = q.rank end
        for _, q in ipairs(list) do
            if not seen[q.node.id] then
                seen[q.node.id] = true
                names[#names + 1] = ("%s to %d/%d"):format(T.Name(q.node), count[q.node.id], q.node.max)
            end
        end
        W.Confirm(("Put %s in: %s?\n\nNothing is spent until you press the talent window's own Apply."):format(T.Count(#list, "point"), table.concat(names, ", ")),
            "Put them in", function()
                if not (overlay.active and host and host.stage and host.Area()) then return T.Say("open the talent window first.") end
                local n, problem = T.Stage(x, group)
                T.Say(n and ("%s waiting in the talent window. Press its Apply to keep them."):format(T.Count(n, "point")) or problem .. ".")
            end)
    end)
    p.take:SetPoint("LEFT", p.plan, "RIGHT", 6, 0)

    function p:Room()       -- is there space for it beside the window?
        local at = host.Frame()
        local right = at:GetRight()
        return not right or right + PANEL_W + host.x <= UIParent:GetWidth() * UIParent:GetEffectiveScale() / at:GetEffectiveScale()
    end
    function p:Folded()
        if M.db.talentFold ~= nil then return M.db.talentFold end
        return not M.db.talentPanel and not self:Room()
    end
    function p:Place()
        local at, pt = host.Frame(), M.db.talentPanel
        self:SetParent(at)
        self:SetFrameLevel(at:GetFrameLevel() + 1500)      -- its window's own headers sit at 1010
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", at, "TOPRIGHT", pt and pt[1] or host.x, pt and pt[2] or host.y)
    end
    function p:Draw()
        local x = self.group and T.Followed(self.group)
        local s = x and T.Status(x, self.group)
        wipe(self.choices)
        self.choices[1] = { 0, "None" }
        for _, o in ipairs(T.List()) do self.choices[#self.choices + 1] = { o.id, o.name } end
        self.pick.Refresh()
        self.show.Refresh()
        local lines = {}
        if not x then lines[1] = #self.choices > 1 and "Pick the build these talents should follow." or "Make a build in the planner first."
        elseif not s then lines[1] = "Your talents are still loading."
        else
            lines[1] = T.Words(s)
            for i, q in ipairs(s.next) do
                local line = ("%d  %s"):format(q.level, T.PointText(q))
                lines[#lines + 1] = i <= s.free and W.C(W.GREEN, line) or line
            end
        end
        self.text:SetText(table.concat(lines, "\n"))
        self.show:SetShown(x ~= nil)
        self.take:SetShown(x ~= nil and host.stage and s ~= nil and s.free > 0 and s.left > 0 and self.group == T.Group())
        local fold = self:Folded()
        self.body:SetShown(not fold)
        self.fold.text:SetText(fold and "+" or "-")
        self:SetHeight(fold and 26 or 26 + 32 + self.text:GetStringHeight() + 74)
        self:Place()
        self:Show()
    end
    return p
end

local function HideAll()
    Clear()
    if panel then panel:Hide() end
    host, shownStamp = nil, nil
end

local function Draw(f)
    local area = host.Area()
    local group = host.Group()
    local build = group and T.Followed(group)
    local s = build and T.Status(build, group)
    shownStamp = T.stamp
    DrawMarks(f, area, build, s)
    if not f:Opt("panel") then if panel then panel:Hide() end return end
    if not panel then panel = MakePanel(); W.ApplySkin() end
    panel.group = group
    panel:Draw()
end

-- While a talent window is open: again when something changed, or a button was given to another talent.
local function Tick(f)
    local now = game.Area() and game or eui.Area() and eui
    if not now then
        HideAll()
        if ticker then ticker:Cancel(); ticker = nil end
        return
    end
    f.wait = (f.wait or 0) - 1
    local stale = now ~= host or shownStamp ~= T.stamp or f.wait <= 0
    for _, m in ipairs(marks) do
        if stale then break end
        if m.id and (host.Button(m.id) ~= m.button or not m.button:IsVisible()) then stale = true end
    end
    if stale then f.wait, host = 8, now; Draw(f) end
end

local function Start()
    if not overlay.active or ticker then return end
    ticker = overlay:Every(0.25, Tick)
    CF.Try(overlay.key, Tick, overlay)
end

local hooked = {}
local function Watch(frame)
    if not frame then return false end
    if not hooked[frame] then
        hooked[frame] = true
        frame:HookScript("OnShow", Start)
    end
    if frame:IsVisible() then Start() end
    return true
end

overlay = CF:NewFeature("training", {
    key = "overlay", label = "Your build in the talent window", page = "talents", group = "Builds",
    tip = "While the talent window is open: the next talent of the build you follow glows, a small panel beside the window lists what comes next, "
        .. "and the whole build can be shown over your talents. Works on EllesmereUI's classic talent window too.",
    options = {
        { key = "glow", label = "Glow on the next talent", default = true },
        { key = "preview", label = "Show the whole build", default = false, tip = "The build's rank on every talent." },
        { key = "panel", label = "Panel beside the window", default = true, tip = "Drag it where you like. The - folds it away." },
        { label = "Put the panel back", kind = "button", width = 140, click = function(f) M.db.talentPanel, M.db.talentFold = nil, nil; f.wait = 0 end },
    },
    events = {
        ADDON_LOADED = function(_, name)
            if CF.Plain(name) == "Blizzard_PlayerSpells" and PlayerSpellsFrame then Watch(PlayerSpellsFrame.TalentsFrame) end
        end,
    },
    Enable = function(f)
        ticker, f.wait = nil, 0
        if PlayerSpellsFrame then Watch(PlayerSpellsFrame.TalentsFrame) end
        -- EllesmereUI makes its window the first time it's opened, and says nothing about it.
        if EllesmereUI and not Watch(EUI_ClassicTalents) then
            local wait
            wait = f:Every(1, function() if Watch(EUI_ClassicTalents) then wait:Cancel() end end)
        end
    end,
    Changed = function(f) f.wait = 0 end,
    Disable = function()
        if ticker then ticker:Cancel(); ticker = nil end
        HideAll()
    end,
})
T.overlay = overlay

function T.Redraw()
    overlay.wait = 0
    if win and win:IsShown() then win:Refresh() end
end

---------------------------------------------------------------------------
-- /cf builds
---------------------------------------------------------------------------
R.Command("builds", function(rest)
    local word, name = strtrim(rest or ""):match("^(%S*)%s*(.-)$")
    word = word:lower()
    if word == "" then return T.Open() end
    if word == "save" then
        local b, why = T.SaveMine(name ~= "" and name or nil)
        return T.Say(b and b.name .. " is saved." or why .. ".")
    elseif word == "follow" then
        local b = T.Named(name)
        if name ~= "" and not b then return T.Say("there's no build with that name.") end
        T.Follow(b)
        return T.Say(b and "following " .. b.name .. " with these talents." or "no build is followed with these talents.")
    elseif word == "next" then
        local b = T.Followed()
        local s = b and T.Status(b)
        if not s then return T.Say(b and "your talents haven't loaded yet." or "you don't follow a build with these talents.") end
        local out = {}
        for i, p in ipairs(s.next) do out[i] = ("%s (level %d)"):format(T.PointText(p), p.level) end
        return T.Say(b.name .. ": " .. (#out > 0 and "next " .. table.concat(out, ", ") .. "." or T.Words(s)))
    end
    T.Say("/cf builds, /cf builds save <name>, /cf builds follow <name>, /cf builds next")
end, "/cf builds (the planner), /cf builds save <name>, /cf builds follow <name>, /cf builds next")
