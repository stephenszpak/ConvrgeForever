-- The General section: which modules and features are on, how things look, moving
-- things on screen, and profiles.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW, RED = W.C, W.GREY, W.GREEN, W.YELLOW, W.RED

local Refresh = function() CF.RefreshCurrent() end

function CF.AskAllOff()
    W.Confirm("Switch every module and feature off? Your settings and saved data are kept.", "Switch off", function()
        CF.Profiles.AllOff()
        ReloadUI()
    end)
end

---------------------------------------------------------------------------
-- Modules
---------------------------------------------------------------------------
local function BuildModules(p)
    local db = CF.db
    local s = W.Scroll(p)
    s:SetPoint("TOPLEFT")
    s:SetPoint("BOTTOMRIGHT", 0, 40)
    local body = s.body

    p.intro = W.Text(body, 12, 0.75, 0.75, 0.75)
    W.Span(p.intro, body, 0, 0, nil, 6)
    p.intro:SetText(CF.fresh and "Welcome! Nothing is switched on yet. Tick what you want, then press Reload UI. "
        .. "You can come back here any time." or "Everything ConvrgeForever can do. Tick what you want.")

    p.rows = {}
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        local row = { m = m, features = {} }
        row.check = W.Check(body, m.title, function() return db.modules[key] ~= false end,
            function(v) db.modules[key] = v end, nil, Refresh)
        row.desc = W.Text(body, 11, 0.55, 0.55, 0.55)
        row.desc:SetWordWrap(true)
        row.desc:SetJustifyV("TOP")
        row.desc:SetText(m.description or "")
        row.status = W.Text(body, 11)
        row.status:SetPoint("LEFT", row.check, "RIGHT", 10, 0)
        for _, f in ipairs(m.features or {}) do
            row.features[#row.features + 1] = W.Check(body, f.label, function() return f.db.on end, function(v)
                if v and db.modules[key] == false then db.modules[key] = true end   -- a feature needs its module
                f:Set(v)
            end, f.tip, Refresh)
        end
        p.rows[#p.rows + 1] = row
    end

    function p.Layout()
        local w = body:GetWidth()
        if not w or w <= 0 then return end
        local y = p.intro:GetStringHeight() + 14
        for _, row in ipairs(p.rows) do
            row.check:ClearAllPoints()
            row.check:SetPoint("TOPLEFT", 0, -y)
            row.desc:ClearAllPoints()
            row.desc:SetPoint("TOPLEFT", 22, -(y + 20))
            row.desc:SetWidth(w - 34)
            y = y + 20 + math.max(12, row.desc:GetStringHeight()) + 8
            local cols = math.max(1, math.floor((w - 22) / 240))
            for i, c in ipairs(row.features) do
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", 22 + ((i - 1) % cols) * 240, -(y + math.floor((i - 1) / cols) * 22))
            end
            if #row.features > 0 then y = y + math.ceil(#row.features / cols) * 22 + 8 end
        end
        s:SetContentHeight(y)
    end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; p.Layout() end end)

    p.reload = W.Button(p, "Reload UI", 100, 24, function() ReloadUI() end)
    p.reload:SetPoint("BOTTOMLEFT", 0, 4)
    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.note:SetPoint("LEFT", p.reload, "RIGHT", 12, 0)
    local off = W.Button(p, "Switch everything off", 150, 24, CF.AskAllOff)
    off:SetPoint("BOTTOMRIGHT", 0, 4)
end

local function RefreshModules(p)
    p.Layout()
    local reload = false
    for _, row in ipairs(p.rows) do
        local m = row.m
        row.check.Refresh()
        for _, c in ipairs(row.features) do c.Refresh() end
        local wanted = CF.db.modules[m.key] ~= false
        if m.blockedByLegacy then
            row.status:SetText(C(YELLOW, "paused: disable " .. m.legacyAddon .. " and reload"))
        elseif wanted ~= (m.running and true or false) then
            row.status:SetText(C(YELLOW, "reload to apply"))
            reload = true
        elseif m.failed then
            row.status:SetText(C(RED, "stopped by an error, see /cf report"))
        elseif m.running then
            row.status:SetText(C(GREEN, "running"))
        else
            row.status:SetText(C(GREY, "off"))
        end
    end
    p.note:SetText(reload and C(YELLOW, "Reload to apply what you changed.") or "Modules need a reload. Features switch at once.")
end

---------------------------------------------------------------------------
-- Look
---------------------------------------------------------------------------
local function BuildLook(p)
    local db = CF.db
    W.Header(p, "Appearance"):SetPoint("TOPLEFT", 0, 0)
    p.minimapCheck = W.Check(p, "Show minimap button",
        function() return not db.general.minimap.hide end,
        function(v) db.general.minimap.hide = not v end,
        nil, function() CF.UpdateMinimapButton() end)
    p.minimapCheck:SetPoint("TOPLEFT", 0, -24)

    p.accentLabel = W.Text(p, 12)
    p.accentLabel:SetPoint("TOPLEFT", 0, -55)
    p.swatches = {}
    for i, c in ipairs(W.ACCENT_PRESETS) do
        local s = CreateFrame("Button", nil, p, "BackdropTemplate")
        s:SetSize(18, 18)
        s:SetPoint("TOPLEFT", 100 + (i - 1) * 24, -52)
        W.Flat(s, c[1], c[2], c[3], 1, 0, 0, 0, 1)
        s:SetScript("OnClick", function()
            db.general.accent = { c[1], c[2], c[3] }
            W.ApplyAccent()
        end)
        p.swatches[i] = s
    end

    W.Header(p, "About"):SetPoint("TOPLEFT", 0, -96)
    local about = W.Text(p, 12, 0.7, 0.7, 0.7)
    W.Span(about, p, 0, 120, nil, 10)
    about:SetText("ConvrgeForever " .. CF.version .. "   ·   /cf opens this window   ·   /cf help for commands")
    local report = W.Button(p, "Report", 100, 22, function()
        W.TextBox("Report", "Press Ctrl-C to copy it, then paste it where it's wanted.", CF.Report())
    end)
    report:SetPoint("TOPLEFT", 0, -146)
    W.Tooltip(report, "What's switched on and any errors, as text to copy.")
end

local function RefreshLook(p)
    p.minimapCheck.Refresh()
    local themed = W.EUI()
    p.accentLabel:SetText(themed and C(GREY, "Colors follow your EllesmereUI theme.") or "Accent color")
    for _, s in ipairs(p.swatches) do s:SetShown(not themed) end
end

---------------------------------------------------------------------------
-- Layout
---------------------------------------------------------------------------
local NAME_COLS = { { 200, "LEFT", flex = true }, { 110, "RIGHT" } }

-- A name box with a button beside it: used for new layouts and new profiles.
local function NameRow(p, y, placeholder, button, onName)
    local box = W.EditBox(p, 220, placeholder)
    box:SetPoint("TOPLEFT", 0, -y)
    local function Go()
        onName(box:GetText(), function() box:SetText("") end)
        box:ClearFocus()
        CF.RefreshCurrent()
    end
    box:SetScript("OnEnterPressed", Go)
    W.Button(p, button, 100, 24, Go):SetPoint("LEFT", box, "RIGHT", 8, 0)
    return box
end

local function BuildLayout(p)
    W.Header(p, "Move things on screen"):SetPoint("TOPLEFT", 0, 0)
    local text = W.Text(p, 12, 0.7, 0.7, 0.7)
    W.Span(text, p, 0, 24, nil, 10)
    text:SetText("Shows everything ConvrgeForever draws, with samples where there's nothing to show. Drag to move, "
        .. "Shift-click to select several, arrow keys to nudge, mouse wheel to resize.")
    local open = W.Button(p, "Start moving", 130, 24, function() CF.ToggleUI(); CF.Layout.Open() end)
    open:SetPoint("TOPLEFT", 0, -64)
    local reset = W.Button(p, "Reset all positions", 140, 24, function()
        W.Confirm("Put everything back where it started?", "Reset", function() CF.Layout.Reset() end)
    end)
    reset:SetPoint("LEFT", open, "RIGHT", 8, 0)

    W.Header(p, "Saved layouts"):SetPoint("TOPLEFT", 0, -108)
    NameRow(p, 132, "Name", "Save current", function(name, clear)
        name = strtrim(name or "")
        if name == "" then CF.Print("give the layout a name first.") return end
        CF.Layout.SaveAs(name)
        clear()
    end)
    p.list = W.List(p, NAME_COLS, 24, 6)
    p.list:SetPoint("TOPLEFT", 0, -168)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
end

local function RefreshLayout(p)
    local rows = {}
    for _, name in ipairs(CF.Layout.Names()) do
        rows[#rows + 1] = {
            cols = { name, C(GREY, "click to load") },
            tip = function(tt)
                tt:SetText(name, 1, 1, 1)
                tt:AddLine("Click: use this layout", 0.8, 0.8, 0.8)
                tt:AddLine("Shift-click: delete it", 0.8, 0.8, 0.8)
            end,
            onClick = function()
                if IsShiftKeyDown() then CF.Layout.Delete(name) else CF.Layout.Load(name) end
                CF.RefreshCurrent()
            end,
        }
    end
    p.list:SetData(rows, "No saved layouts yet.")
end

---------------------------------------------------------------------------
-- Profiles
---------------------------------------------------------------------------
local PROFILE_COLS = { { 200, "LEFT", flex = true }, { 110, "RIGHT" }, { 80, "RIGHT" } }

local function BuildProfiles(p)
    local text = W.Text(p, 12, 0.7, 0.7, 0.7)
    W.Span(text, p, 0, 0, nil, 10)
    text:SetText("A profile is a set of all your settings. Characters start on the same one; pick another here to give "
        .. "this character its own. Gold history, item counts and other data aren't part of it.")

    NameRow(p, 42, "New profile name", "Create", function(name, clear)
        local made, why = CF.Profiles.New(name)
        if made then
            clear()
            CF.Print(("created %s from your current settings. Click it to use it."):format(made))
        else
            CF.Print(why)
        end
    end)
    p.head = W.ListHeader(p, PROFILE_COLS, { "Profile", "Characters", "" })
    p.head:SetPoint("TOPLEFT", 0, -78)
    p.head:SetPoint("TOPRIGHT", 0, -78)
    p.list = W.List(p, PROFILE_COLS, 24, 6)
    p.list:SetPoint("TOPLEFT", 0, -98)
    p.list:SetPoint("BOTTOMRIGHT", 0, 36)

    local import = W.Button(p, "Import", 100, 24, function()
        W.TextBox("Import a profile", "Paste the text here. It's added to your list; nothing changes until you use it.", "", function(t)
            local name, more = CF.Profiles.Import(t)
            if not name then return more end
            CF.Print(("added the profile %s%s."):format(name,
                more > 0 and (", leaving out %d setting%s this version doesn't have"):format(more, more == 1 and "" or "s") or ""))
            CF.RefreshCurrent()
        end)
    end)
    import:SetPoint("BOTTOMLEFT", 0, 4)
    local export = W.Button(p, "Export current", 120, 24, function()
        W.TextBox("Export", "Press Ctrl-C to copy it.", CF.Profiles.Export(CF.Profiles.Active()))
    end)
    export:SetPoint("LEFT", import, "RIGHT", 8, 0)
end

local function RefreshProfiles(p)
    local rows, active = {}, CF.Profiles.Active()
    for _, name in ipairs(CF.Profiles.Names()) do
        local on = name == active
        rows[#rows + 1] = {
            cols = { name, tostring(CF.Profiles.UsedBy(name)), on and C(GREEN, "in use") or "" },
            mark = on,
            tip = function(tt)
                tt:SetText(name, 1, 1, 1)
                if on then
                    tt:AddLine("This character's settings.", 0.8, 0.8, 0.8)
                else
                    tt:AddLine("Click: use it on this character (reloads)", 0.8, 0.8, 0.8)
                    tt:AddLine("Shift-click: delete it", 0.8, 0.8, 0.8)
                end
            end,
            onClick = function()
                if on then return end
                if IsShiftKeyDown() then
                    W.Confirm("Delete the profile " .. name .. "? Characters using it go back to the active one.", "Delete", function()
                        CF.Profiles.Delete(name)
                        CF.RefreshCurrent()
                    end)
                else
                    W.Confirm("Use " .. name .. " on this character and reload?", "Use it", function()
                        CF.Profiles.Use(name)
                        ReloadUI()
                    end)
                end
            end,
        }
    end
    p.list:SetData(rows)
end

CF.generalPages = {
    { key = "general", label = "Modules", build = BuildModules, refresh = RefreshModules },
    { key = "look", label = "Look", build = BuildLook, refresh = RefreshLook },
    { key = "layout", label = "Layout", build = BuildLayout, refresh = RefreshLayout },
    { key = "profiles", label = "Profiles", build = BuildProfiles, refresh = RefreshProfiles },
}
