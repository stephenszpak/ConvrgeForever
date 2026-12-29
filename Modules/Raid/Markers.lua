-- Raid Tools: the marker bar. Target markers, world markers, a ready check and a pull timer, on buttons that are
-- only there while you're allowed to use them.
--
-- Nothing here marks, checks or counts down by itself: SetRaidTarget, PlaceRaidMarker, DoReadyCheck and DoCountdown
-- are kept from addons, so every button is a secure one and the game does the work on the player's click. What a
-- button does, and whether it's there, only changes out of combat; losing the lead in a fight dims it at once.
--
-- Which marker a unit has is always hidden from addons. The game may draw it for us, so the clear button shows the
-- marker of your target, but no button can say "this one is on". Whether a world marker is out can be asked in the
-- open world only: dungeons, raids and battlegrounds hide it.
--
-- Settings are the feature's options; its place is kept by Core/Layout.lua (raid.markerBar).

local _, CF = ...
local R, W, H, D = CF.Raid, CF.W, CF.HUD, CF.Display
local Ask, IsSecret = R.Ask, CF.IsSecret

local SHEET = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"       -- four by four, as Blizzard's own code cuts it
-- By target marker: name, the world marker of the same shape (they're numbered differently, WORLD_RAID_MARKER_ORDER
-- in Blizzard's raid manager), its color
local MARKS = {
    { "Star", 5, { 1.00, 0.90, 0.20 } },
    { "Circle", 6, { 1.00, 0.55, 0.10 } },
    { "Diamond", 3, { 0.80, 0.35, 0.95 } },
    { "Triangle", 2, { 0.25, 0.85, 0.25 } },
    { "Moon", 7, { 0.65, 0.80, 0.95 } },
    { "Square", 1, { 0.20, 0.60, 1.00 } },
    { "Cross", 4, { 0.95, 0.25, 0.20 } },
    { "Skull", 8, { 0.95, 0.95, 0.95 } },
}

local feature, bar
local previewing = false

-- Does this client have world markers at all
local function HasWorld() return Ask(IsRaidMarkerSystemEnabled) == true end

-- The game's own word for a command, so it works in every language
local function Slash(name, fallback)
    local s = CF.Plain(_G["SLASH_" .. name .. "1"])
    return type(s) == "string" and s ~= "" and s or fallback
end

---------------------------------------------------------------------------
-- The buttons. The sample in the settings has the same ones without what makes them work.
---------------------------------------------------------------------------
local function Tip(b)
    if not (GameTooltip and feature:Opt("tips")) then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:SetText(b.label, 1, 1, 1)
    local function Say(text) GameTooltip:AddLine(text, 0.4, 0.8, 1, true) end
    if b.kind == "target" then
        if b.left == "target" then Say("Click: on your target, or off again if it has this one.") end
        if b.left == "world" then Say("Click: on the ground, or take it away if it's out.") end
        if b.right == "world" then Say("Right-click: on the ground, or take it away if it's out.") end
    elseif b.kind == "world" then Say("Click: on the ground, or take it away if it's out.")
    elseif b.kind == "clear" then
        Say("Click: take the marker off your target.")
        Say("Right-click: take the markers off everyone.")
    elseif b.kind == "clearWorld" then Say("Click: take every marker off the ground.")
    elseif b.kind == "ready" then Say("Click: ask everyone if they're ready.")
    elseif b.kind == "pull" then
        Say(("Click: count down from %d for the whole group."):format(feature:Opt("seconds")))
        Say("Right-click: stop the countdown.")
    end
    if b.refused then GameTooltip:AddLine("You need to be leader or assistant for this now.", 1, 0.4, 0.3, true) end
    GameTooltip:Show()
end

local function MakeButton(parent, kind, mark)
    local b = CreateFrame("Button", nil, parent, parent.secure and "SecureActionButtonTemplate" or nil)
    b.kind, b.mark = kind, mark
    b.back = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.back:SetAllPoints()
    b.icon = b.back:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("CENTER")
    if mark then
        b.label = CF.Plain(_G["RAID_TARGET_" .. mark]) or MARKS[mark][1]
        b.icon:SetTexture(SHEET)
        local x, y = (mark - 1) % 4 / 4, math.floor((mark - 1) / 4) / 4
        b.icon:SetTexCoord(x, x + 0.25, y, y + 0.25)
    end
    if kind == "world" or kind == "clearWorld" then      -- a strip of ground tells them from the target markers
        b.ground = b.back:CreateTexture(nil, "ARTWORK")
        b.ground:SetPoint("BOTTOMLEFT", 2, 2)
        b.ground:SetPoint("BOTTOMRIGHT", -2, 2)
        local c = mark and MARKS[mark][3] or { 0.6, 0.6, 0.6 }
        b.ground:SetColorTexture(c[1], c[2], c[3], 1)
    end
    if mark then                                         -- a dot: this one is out on the ground
        b.edge = b.back:CreateTexture(nil, "OVERLAY")
        b.edge:SetPoint("TOPRIGHT", -1, -1)
        b.edge:SetColorTexture(0, 0, 0, 1)
        b.dot = b.back:CreateTexture(nil, "OVERLAY", nil, 1)
        b.dot:SetPoint("TOPLEFT", b.edge, 1, -1)
        b.dot:SetPoint("BOTTOMRIGHT", b.edge, -1, 1)
        b.dot:SetColorTexture(1, 1, 1, 1)
        b.edge:Hide(); b.dot:Hide()
    elseif kind == "clear" then
        b.label = "Clear Target Markers"
        b.on = b.back:CreateTexture(nil, "BORDER")       -- your target's marker, under the cross
        b.on:SetPoint("CENTER")
        b.on:SetTexture(SHEET)
        b.on:Hide()
        W.SetIcon(b.icon, "close")
    elseif kind == "clearWorld" then
        b.label = "Clear World Markers"
        W.SetIcon(b.icon, "close")
    elseif kind == "ready" then
        b.label = "Ready Check"
        W.SetIcon(b.icon, "check")
        b.icon:SetVertexColor(0.35, 0.9, 0.4)
    elseif kind == "pull" then
        b.label = "Pull Timer"
        b.icon:Hide()
        b.text = b.back:CreateFontString(nil, "OVERLAY")
        D.SetFont(b.text, D.Look(), 12)                  -- it needs one before it can say anything
        b.text:SetPoint("CENTER")
    end
    if parent.secure then
        local lit = b:CreateTexture(nil, "HIGHLIGHT")
        lit:SetAllPoints()
        lit:SetColorTexture(1, 1, 1, 0.15)
        -- With both "up" and "down" registered a press comes in twice, and the template acts on one of them: down when
        -- the player's keys act on the press (ActionButtonUseKeyDown), which for an addon's button goes for the mouse
        -- too, else up. We take only "up" and say so to the template: a click toggles once, whatever that setting is.
        b:RegisterForClicks("AnyUp")
        b:SetAttribute("useOnKeyDown", false)
        b:SetScript("OnEnter", Tip)
        b:SetScript("OnLeave", GameTooltip_Hide)
    else
        b:EnableMouse(false)
    end
    b:Hide()
    parent.buttons[#parent.buttons + 1] = b
    return b
end

-- In the order they stand in one row; with rows of their own, the world markers come last.
local function MakeBar(parent, name)
    local p = CreateFrame("Frame", name, parent)
    p.secure, p.buttons = name ~= nil, {}
    for i = 8, 1, -1 do MakeButton(p, "target", i) end
    MakeButton(p, "clear")
    p.clearOne = MakeButton(p, "clearWorld")             -- where the ground is cleared from in one row
    MakeButton(p, "ready")
    MakeButton(p, "pull")
    for i = 8, 1, -1 do MakeButton(p, "world", i) end
    p.clearOwn = MakeButton(p, "clearWorld")             -- and in rows of their own
    p:SetSize(28, 28)
    return p
end

-- Which buttons there are, where they stand and how they look, for someone who may mark and lead. Returns how many.
local function Arrange(p, mark, lead, world)
    local f = feature
    local size, step, down = f:Opt("size"), f:Opt("size") + f:Opt("gap"), f:Opt("direction") == "DOWN"
    local target, most = f:Opt("target"), math.max(1, f:Opt("perRow"))
    world = world and f:Opt("ground")
    local split = world and target and f:Opt("split")
    local look = D.Look()
    local n, col, row, wide, own = 0, 0, 0, 0, false
    for _, b in ipairs(p.buttons) do
        local kind, show = b.kind, false
        b.left, b.right = nil, nil
        if kind == "target" then
            show = mark and (target or world)
            b.left = target and "target" or "world"
            b.right = target and world and not split and "world" or nil
        elseif kind == "clear" then show = mark and target
        elseif kind == "world" then show = mark and split
        elseif kind == "clearWorld" then show = mark and world and b == (split and p.clearOwn or p.clearOne)
        else show = lead and f:Opt(kind) end
        show = show and true or false
        b:SetShown(show)
        if show then
            if kind == "world" and not own then          -- a row of their own begins
                own = true
                if col > 0 then col, row = 0, row + 1 end
            elseif col >= most then
                col, row = 0, row + 1
            end
            b:SetSize(size, size)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", p, "TOPLEFT", (down and row or col) * step, -(down and col or row) * step)
            col, n = col + 1, n + 1
            wide = math.max(wide, col)
            D.Paint(b.back, look)
            local inner = size - (b.mark and 6 or 10)
            b.icon:SetSize(inner, inner)
            if b.on then b.on:SetSize(size - 6, size - 6) end
            if b.ground then b.ground:SetHeight(math.max(2, math.floor(size / 10))) end
            if b.edge then b.edge:SetSize(math.max(6, size / 4), math.max(6, size / 4)) end
            if b.text then
                D.SetFont(b.text, look, math.max(9, math.floor(size * 0.45)), "OUTLINE")
                b.text:SetText(tostring(f:Opt("seconds")))
                b.text:SetTextColor(1, 0.85, 0.35)
            end
        end
    end
    local long, high = math.max(1, wide) * step - f:Opt("gap"), (row + 1) * step - f:Opt("gap")
    p:SetSize(down and high or long, down and long or high)
    p:SetAlpha(f:Opt("opacity") / 100)
    return n
end

---------------------------------------------------------------------------
-- What a click does. Out of combat only.
---------------------------------------------------------------------------
-- The unit is set for target markers alone: with one set, the template does nothing while it doesn't exist, and a
-- world marker needs no target.
local function Does(b, n, kind, action, marker)
    b:SetAttribute("type" .. n, kind)
    b:SetAttribute("action" .. n, action)
    b:SetAttribute("marker" .. n, marker)
    b:SetAttribute("unit" .. n, kind == "raidtarget" and action ~= "clear-all" and "target" or nil)
end
local function Places(b, n, what)
    if what == "target" then Does(b, n, "raidtarget", "toggle", b.mark)
    elseif what == "world" then Does(b, n, "worldmarker", "toggle", MARKS[b.mark][2])
    else Does(b, n) end
end

local function Wire()
    for _, b in ipairs(bar.buttons) do
        local kind = b.kind
        if kind == "target" then
            Places(b, 1, b.left)
            Places(b, 2, b.right)
        elseif kind == "world" then
            Places(b, 1, "world")
        elseif kind == "clear" then
            Does(b, 1, "raidtarget", "clear")
            Does(b, 2, "raidtarget", "clear-all")
        elseif kind == "clearWorld" then
            Does(b, 1, "worldmarker", "clear")           -- without a number it's all of them
        elseif kind == "ready" then
            b:SetAttribute("type1", "macro")
            b:SetAttribute("macrotext1", Slash("READYCHECK", "/readycheck"))
        else
            local count = Slash("COUNTDOWN", "/countdown")
            b:SetAttribute("type1", "macro")
            b:SetAttribute("macrotext1", count .. " " .. feature:Opt("seconds"))
            b:SetAttribute("type2", "macro")
            b:SetAttribute("macrotext2", count .. " 0")
        end
    end
end

---------------------------------------------------------------------------
-- What only changes pictures: fine at any time
---------------------------------------------------------------------------
-- Your target's marker on the clear button. The number is hidden, but the game takes it for a cell of the sheet.
local function TargetMark()
    if not (bar and bar:IsShown()) then return end
    for _, b in ipairs(bar.buttons) do
        if b.on then
            local ok, mark = pcall(GetRaidTargetIndex, "target")
            local there = ok and (IsSecret(mark) or mark ~= nil)
            b.on:SetShown(there and pcall(b.on.SetSpriteSheetCell, b.on, mark, 4, 4) or false)
        end
    end
end

-- The world markers that are out, where the game says so.
local function Ground()
    if not (bar and bar:IsShown()) then return end
    for _, b in ipairs(bar.buttons) do
        if b.dot then
            local out = b:IsShown() and (b.kind == "world" or b.left == "world" or b.right == "world")
                and Ask(IsRaidMarkerActive, MARKS[b.mark][2]) == true
            b.edge:SetShown(out)
            b.dot:SetShown(out)
        end
    end
end

-- Buttons can't go away in a fight, so the ones you've lost the right to are dimmed.
local function Dim()
    if not bar then return end
    local mark, lead = previewing or R.MayMark(), previewing or R.MayLead()
    for _, b in ipairs(bar.buttons) do
        local may = mark
        if b.kind == "ready" or b.kind == "pull" then may = lead end
        b.refused = not may
        b.back:SetAlpha(may and 1 or 0.3)
    end
end

---------------------------------------------------------------------------
-- Together
---------------------------------------------------------------------------
-- What decides which buttons there are, as one number to compare
local function State()
    if not (R.Group() and H.Where(feature)) then return 0 end
    return (R.MayMark() and 1 or 0) + (R.MayLead() and 2 or 0) + (HasWorld() and 4 or 0)
end

local function Apply()
    if not bar then return end
    local f = feature
    local state = f.active and State() or 0
    bar.state = state
    local n = 0
    if f.active and previewing then
        n = Arrange(bar, true, true, HasWorld())
    elseif state > 0 then
        n = Arrange(bar, state % 2 == 1, state % 4 >= 2, state >= 4)
    end
    if f.active then Wire() end
    if n > 0 and not previewing then
        RegisterStateDriver(bar, "visibility", "[group] show; hide")     -- the group can end in a fight
        bar:Show()
    else
        UnregisterStateDriver(bar, "visibility")
        bar:SetShown(n > 0)
    end
    if f.ticker then f.ticker:Cancel(); f.ticker = nil end
    if n > 0 and state % 2 == 1 and state >= 4 and f:Opt("ground") then f.ticker = f:Every(1, Ground) end
    Dim()
    TargetMark()
    Ground()
end
local function Refresh() CF.AfterCombat("raid.markerBar", Apply) end

-- The roster changes often in a raid, and mostly nothing here changes with it.
local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.2, function()
        f.soon = nil
        if not bar then return end
        Dim()
        if State() ~= bar.state then Refresh() end
    end)
end

W.OnSkinChanged(function() if feature.active and bar then Refresh() end end)

local options = H.WhereOptions({})
for _, o in ipairs({
    { key = "target", label = "Target markers", default = true, tip = "Skull to star, and a button that clears them. That one shows the marker your target has." },
    { key = "ground", label = "World markers", default = true, when = HasWorld,
        tip = "The ones on the ground. With target markers on too, one button does both: click marks your target, right-click the ground. A white "
            .. "dot says it's out, but not in dungeons, raids and battlegrounds: the game doesn't tell addons there." },
    { key = "split", label = "World markers in a row of their own", default = false, tip = "With a strip of ground under each. Then every button does one thing, with a plain click.",
        when = function(f) return f:Opt("target") and f:Opt("ground") and HasWorld() end },
    { key = "ready", label = "Ready check", default = true, tip = "Only there while you're leader or assistant." },
    { key = "pull", label = "Pull timer", default = true, tip = "The game's own countdown, which everyone in the group sees. Right-click stops it. Only there while you're leader or assistant." },
    { key = "seconds", label = "Pull timer seconds", kind = "stepper", min = 3, max = 60, step = 1, big = 5, default = 10, when = function(f) return f:Opt("pull") end },
    { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
    { key = "perRow", label = "Buttons in a row", kind = "stepper", min = 1, max = 20, step = 1, big = 4, default = 12 },
    { key = "size", label = "Size", kind = "stepper", min = 16, max = 56, step = 1, big = 4, default = 28 },
    { key = "gap", label = "Space between", kind = "stepper", min = 0, max = 12, step = 1, big = 2, default = 3 },
    { key = "opacity", label = "Opacity", kind = "stepper", min = 20, max = 100, step = 5, big = 20, default = 100 },
    { key = "tips", label = "Tooltips on the buttons", default = true },
}) do options[#options + 1] = o end

feature = CF:NewFeature("raid", {
    key = "markerBar", label = "Marker Bar", page = "markers",
    tip = "Target and world markers, a ready check and a pull timer on one bar. It's only there in a group, with what you're allowed to use: "
        .. "in a raid that takes leader or assistant. Buttons come and go after a fight, never during one. Move it with /cf move.",
    options = options,
    events = {
        GROUP_ROSTER_UPDATE = Soon, PARTY_LEADER_CHANGED = Soon, PLAYER_ENTERING_WORLD = Soon, ZONE_CHANGED_NEW_AREA = Soon,
        PLAYER_TARGET_CHANGED = TargetMark, RAID_TARGET_UPDATE = TargetMark,
    },
    Enable = function(f)
        f.soon, f.ticker = nil, nil
        CF.AfterCombat("raid.markerBar", function()
            if not f.active then return end
            if not bar then
                bar = MakeBar(UIParent, "ConvrgeForeverMarkerBar")
                bar:SetFrameStrata("LOW")
                bar:SetClampedToScreen(true)
                bar:Hide()
                CF.Layout.Register("raid.markerBar", {
                    frame = bar, label = "Marker bar", default = { "TOP", "TOP", 0, -100 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on; Refresh() end,
                })
            end
            Apply()
        end)
    end,
    Changed = Refresh,
    Disable = Refresh,
    SampleWide = function(f) return f:Opt("direction") == "RIGHT" and f:Opt("perRow") > 6 end,
    Sample = function(f, stage)
        local copy = { frame = MakeBar(stage) }
        function copy:Draw() Arrange(self.frame, true, true, HasWorld()) end
        return copy
    end,
})
