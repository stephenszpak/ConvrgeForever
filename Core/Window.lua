-- ConvrgeForever window: sidebar with a search box, Home, the modules in
-- groups and General; each module's pages shown as tabs. Typing in the search
-- box shows a results page (see Search.lua). Also the minimap button and the
-- EllesmereUI skin registration.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW

local frame
local sections = {}      -- key -> { nav, host, tabs, pages, defs, current }
local sectionOrder = {}
local currentSection
local searchBox, searchFrom, searchResults   -- sidebar search: box, section to go back to, last results
local NavLayout, BuildSearch, RefreshSearch, OnSearch   -- defined further down

-- Sidebar groups, in order. A module goes in the group that lists it, or the
-- one its `group` field names; anything else lands in "Other".
local GROUPS = {
    { key = "character", title = "Character",  modules = { "class", "gear", "consumes", "carrot", "sixty" } },
    { key = "account",   title = "Account",    modules = { "played", "gold", "stash" } },
    { key = "world",     title = "Activities", modules = { "fishing", "lfg", "bg", "turnin" } },
    { key = "qol",       title = "Everyday",   modules = { "qol" } },
    { key = "other",     title = "Other",      modules = {} },
    { key = "addon",     title = "Addon",      sections = { "general" } },
}

---------------------------------------------------------------------------
-- General page
---------------------------------------------------------------------------
local function BuildGeneral(p)
    local db = CF.db
    local y = 0
    W.Header(p, "Modules"):SetPoint("TOPLEFT", 0, -y)
    y = y + 24

    -- Rows are chained under each other, so a description that wraps onto a
    -- second line (narrow window) pushes the rest of the page down.
    p.moduleRows = {}
    local above
    local descs = {}
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        local check = W.Check(p, m.title,
            function() return db.modules[key] ~= false end,
            function(v) db.modules[key] = v end,
            nil,
            function() CF.RefreshCurrent() end)
        if above then
            check:SetPoint("TOPLEFT", above, "BOTTOMLEFT", -22, -8)
        else
            check:SetPoint("TOPLEFT", 0, -y)
        end
        local desc = W.Text(p, 11, 0.55, 0.55, 0.55)
        desc:SetPoint("TOPLEFT", check, "BOTTOMLEFT", 22, 0)
        desc:SetWordWrap(true)
        descs[#descs + 1] = desc
        desc:SetJustifyV("TOP")
        desc:SetText(m.description or "")
        local status = W.Text(p, 11)
        status:SetPoint("LEFT", check.label, "RIGHT", 10, 0)
        p.moduleRows[#p.moduleRows + 1] = { key = key, check = check, status = status }
        above = desc
    end

    local note = W.Text(p, 11, 0.55, 0.55, 0.55)
    note:SetPoint("TOPLEFT", above, "BOTTOMLEFT", -22, -14)
    note:SetText("Turning a module on or off takes effect after a reload.")
    local reload = W.Button(p, "Reload UI", 100, 22, function() ReloadUI() end)
    reload:SetPoint("LEFT", note, "RIGHT", 12, 0)

    local function FitDescs()
        local w = p:GetWidth()
        if w and w > 0 then
            for _, d in ipairs(descs) do d:SetWidth(w - 34) end
        end
    end
    p:HookScript("OnSizeChanged", FitDescs)
    FitDescs()

    -- The rest of the page hangs off the note, through an invisible spacer.
    local rest = CreateFrame("Frame", nil, p)
    rest:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -22)
    rest:SetSize(400, 200)
    y = 0

    W.Header(rest, "Appearance"):SetPoint("TOPLEFT", 0, -y)
    y = y + 24
    p.minimapCheck = W.Check(rest, "Show minimap button",
        function() return not db.general.minimap.hide end,
        function(v) db.general.minimap.hide = not v end,
        nil, function() CF.UpdateMinimapButton() end)
    p.minimapCheck:SetPoint("TOPLEFT", 0, -y)
    y = y + 28

    p.accentLabel = W.Text(rest, 12)
    p.accentLabel:SetPoint("TOPLEFT", 0, -y - 3)
    p.swatches = {}
    for i, c in ipairs(W.ACCENT_PRESETS) do
        local s = CreateFrame("Button", nil, rest, "BackdropTemplate")
        s:SetSize(18, 18)
        s:SetPoint("TOPLEFT", 100 + (i - 1) * 24, -y)
        W.Flat(s, c[1], c[2], c[3], 1, 0, 0, 0, 1)
        s:SetScript("OnClick", function()
            db.general.accent = { c[1], c[2], c[3] }
            W.ApplyAccent()
        end)
        p.swatches[i] = s
    end
    y = y + 40

    W.Header(rest, "About"):SetPoint("TOPLEFT", 0, -y)
    local about = W.Text(rest, 12, 0.7, 0.7, 0.7)
    about:SetPoint("TOPLEFT", 0, -y - 24)
    about:SetText("ConvrgeForever " .. CF.version .. "   ·   /cf opens this window   ·   /cf help for commands")
end

local function RefreshGeneral(p)
    for _, row in ipairs(p.moduleRows) do
        local m = CF.modules[row.key]
        row.check.Refresh()
        local wanted = CF.db.modules[row.key] ~= false
        if m.blockedByLegacy then
            row.status:SetText(C(YELLOW, "paused: disable " .. m.legacyAddon .. " and reload"))
        elseif m.pausedForNaowh and wanted then
            row.status:SetText(C(YELLOW, "paused: NaowhForever's " .. m.naowh.feature .. " is on"))
        elseif wanted ~= (m.running and true or false) then
            row.status:SetText(C(YELLOW, "reload to apply"))
        elseif m.running and m.naowhActive then
            row.status:SetText(C(GREEN, "running") .. C(GREY, " · tooltip counts left to NaowhForever's " .. m.naowh.feature))
        elseif m.running and m.naowh and CF.Naowh() then
            row.status:SetText(C(GREEN, "running") .. C(GREY, " · NaowhForever's " .. m.naowh.feature .. " does this too"))
        elseif m.running then
            row.status:SetText(C(GREEN, "running"))
        else
            row.status:SetText(C(GREY, "off"))
        end
    end
    p.minimapCheck.Refresh()
    local themed = W.EUI()
    p.accentLabel:SetText(themed and C(GREY, "Colors follow your EllesmereUI theme.") or "Accent color")
    for _, s in ipairs(p.swatches) do s:SetShown(not themed) end
end

---------------------------------------------------------------------------
-- Sections (General + modules), each with optional tabs
---------------------------------------------------------------------------
local function SelectTab(sec, key)
    for _, t in ipairs(sec.tabs) do
        local on = (t.key == key)
        t.bar:SetShown(on)
        local c = on and 1 or 0.55
        t.text:SetTextColor(c, c, c)
    end
end

local function ShowPage(sec, key)
    for _, def in ipairs(sec.defs) do
        local p = sec.pages[def.key]
        if def.key == key then
            if not p.built then
                W.capture = {}
                def.build(p)
                def.found, W.capture = W.capture, nil
                p.built = true
            end
            p:Show()
            def.refresh(p)
            sec.current = def
        else
            p:Hide()
        end
    end
    SelectTab(sec, key)
    W.ApplySkin(frame)   -- skins widgets the page just created (idempotent)
end

local function BuildSection(key, title, defs, offMessage)
    local sec = { key = key, title = title, defs = defs, tabs = {}, pages = {} }
    local host = CreateFrame("Frame", nil, frame)
    host:SetPoint("TOPLEFT", 168, -40)
    host:SetPoint("BOTTOMRIGHT", -18, 16)
    host:Hide()
    sec.host = host

    local top = 0
    if #defs > 1 then
        local prev
        for _, def in ipairs(defs) do
            local t = CreateFrame("Button", nil, host)
            t:SetSize(96, 28)
            if prev then t:SetPoint("LEFT", prev, "RIGHT", 2, 0) else t:SetPoint("TOPLEFT", -8, 0) end
            t.text = W.Text(t, 13)
            t.text:SetPoint("CENTER")
            t.text:SetJustifyH("CENTER")
            t.text:SetText(def.label)
            t.bar = W.AccentTexture(t)
            t.bar:SetHeight(2)
            t.bar:SetPoint("BOTTOMLEFT", 8, 0)
            t.bar:SetPoint("BOTTOMRIGHT", -8, 0)
            local hl = t:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints()
            hl:SetColorTexture(1, 1, 1, 0.04)
            t.key = def.key
            t:SetScript("OnClick", function() ShowPage(sec, def.key) end)
            sec.tabs[#sec.tabs + 1] = t
            prev = t
        end
        local line = W.Divider(host)
        line:SetPoint("TOPLEFT", -18, -28)
        line:SetPoint("TOPRIGHT", 18, -28)
        top = 40
    end

    for _, def in ipairs(defs) do
        local p = CreateFrame("Frame", nil, host)
        p:SetPoint("TOPLEFT", 0, -top)
        p:SetPoint("BOTTOMRIGHT")
        p:Hide()
        sec.pages[def.key] = p
    end

    if offMessage then
        sec.off = W.Text(host, 13, 0.6, 0.6, 0.6)
        W.Span(sec.off, host, 0, top, nil, 10)
    end
    sections[key] = sec
    sectionOrder[#sectionOrder + 1] = key
    return sec
end

local function UpdateNav()
    for _, key in ipairs(sectionOrder) do
        local sec = sections[key]
        if sec.nav then
            local on = (key == currentSection)
            sec.nav.bar:SetShown(on)
            sec.nav.bg:SetShown(on)
            local m = CF.modules[key]
            local dim = m and not m.running
            local c = on and 1 or (dim and 0.4 or 0.7)
            sec.nav.text:SetTextColor(c, c, c)
        end
    end
end

function CF.ShowSection(key, pageKey)
    if not frame then return end
    local sec = sections[key]
    if not sec then return end
    currentSection = key
    for k, s in pairs(sections) do s.host:SetShown(k == key) end
    if key ~= "search" and searchBox and searchBox:GetText() ~= "" then
        searchBox:SetText("")   -- leaving the results page ends the search
        searchBox:ClearFocus()
    end

    local m = CF.modules[key]
    local running = (not m) or m.running
    if sec.off then
        sec.off:SetShown(not running)
        if not running then
            local text
            if m.blockedByLegacy then
                text = "The " .. m.title .. " module is paused while " .. m.legacyAddon .. " is enabled. Disable " .. m.legacyAddon .. " in your AddOns list and reload."
            elseif m.pausedForNaowh then
                text = "The " .. m.title .. " module is paused because NaowhForever's " .. m.naowh.feature
                    .. " does the same job and is on. Your data here is kept. To use this module instead, turn "
                    .. m.naowh.feature .. " off in /nf (" .. m.naowh.where .. ") and reload."
            else
                text = "The " .. m.title .. " module is off. Turn it on under General, then reload."
            end
            sec.off:SetText(text)
        end
    end
    for _, t in ipairs(sec.tabs) do t:SetShown(running) end
    if running then
        ShowPage(sec, pageKey or (sec.current and sec.current.key) or sec.defs[1].key)
    else
        for _, p in pairs(sec.pages) do p:Hide() end
    end
    UpdateNav()
end

function CF.RefreshCurrent()
    if not frame or not frame:IsShown() or not currentSection then return end
    local sec = sections[currentSection]
    local m = CF.modules[currentSection]
    if sec.current and ((not m) or m.running) then sec.current.refresh(sec.pages[sec.current.key]) end
end

---------------------------------------------------------------------------
-- Sidebar groups
---------------------------------------------------------------------------
-- The sidebar from top to bottom: { header = title } or { key = section }.
function NavLayout()
    local placed, out = { home = true, search = true }, { { key = "home" } }
    local byGroup = {}
    for _, g in ipairs(GROUPS) do
        local list = {}
        for _, key in ipairs(g.modules or {}) do
            if sections[key] and not placed[key] then list[#list + 1] = key; placed[key] = true end
        end
        for _, key in ipairs(g.sections or {}) do
            if sections[key] then list[#list + 1] = key; placed[key] = true end
        end
        byGroup[g.key] = list
    end
    -- Modules that name their own group, then everything left over.
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if sections[key] and not placed[key] then
            local list = byGroup[m.group or "other"] or byGroup.other
            list[#list + 1] = key
            placed[key] = true
        end
    end
    for _, g in ipairs(GROUPS) do
        if #byGroup[g.key] > 0 then
            out[#out + 1] = { header = g.title }
            for _, key in ipairs(byGroup[g.key]) do out[#out + 1] = { key = key, group = g.title } end
        end
    end
    return out
end

-- Module keys in sidebar order, with their group's title (for the Home page).
function CF.NavModules()
    local list = {}
    if not frame then return list end
    for _, item in ipairs(NavLayout()) do
        if item.key and CF.modules[item.key] then list[#list + 1] = { key = item.key, group = item.group } end
    end
    return list
end

---------------------------------------------------------------------------
-- Search results page
---------------------------------------------------------------------------
local function SearchEntries()
    local entries, order = {}, 0
    for _, item in ipairs(NavLayout()) do
        local sec = item.key and sections[item.key]
        if sec then
            local m = CF.modules[item.key]
            for _, def in ipairs(sec.defs) do
                order = order + 1
                local phrases = {}
                for _, ph in ipairs(CF.Search.KEYWORDS[item.key .. "/" .. def.key] or {}) do phrases[#phrases + 1] = ph end
                for _, ph in ipairs(def.found or {}) do phrases[#phrases + 1] = ph end
                if item.key == "general" then
                    for _, key in ipairs(CF.moduleOrder) do phrases[#phrases + 1] = CF.modules[key].title end
                end
                entries[#entries + 1] = {
                    section = item.key, page = def.key, order = order,
                    title = sec.title, label = (#sec.defs > 1) and def.label or nil,
                    desc = m and m.description, phrases = phrases,
                    off = m and not m.running,
                }
            end
        end
    end
    return entries
end

local RESULT_COLS = { { 170, "LEFT" }, { 200, "LEFT", flex = true } }

function BuildSearch(p)
    p.title = W.Text(p, 14, 1, 1, 1)
    p.title:SetPoint("TOPLEFT", 0, 0)
    p.title:SetPoint("TOPRIGHT", 0, 0)
    p.hdr = W.ListHeader(p, RESULT_COLS, { "Page", "Matches" })
    p.hdr:SetPoint("TOPLEFT", 0, -26)
    p.hdr:SetPoint("TOPRIGHT", 0, -26)
    p.list = W.List(p, RESULT_COLS, 24, 12)
    p.list:SetPoint("TOPLEFT", 0, -46)
    p.list:SetPoint("BOTTOMRIGHT", 0, 36)
    p.hint = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.hint, p, 0, 4, "BOTTOM")
    p.hint:SetText("Click a result to open it. Enter opens the first one, Escape clears the search. "
        .. "Settings on pages you've opened this session are found by name too.")
end

function RefreshSearch(p)
    local query = searchBox and searchBox:GetText() or ""
    searchResults = CF.Search.Find(SearchEntries(), query)
    p.title:SetText(("Results for \"%s\""):format(strtrim(query)))
    local rows = {}
    for i, e in ipairs(searchResults) do
        local where = e.label and (e.title .. C(GREY, " · ") .. e.label) or e.title
        local why = e.hit or e.desc or ""
        if e.off then why = C(YELLOW, "(off) ") .. why end
        local dim = e.off and 0.55 or nil
        rows[#rows + 1] = {
            cols = { where, why },
            r = dim, g = dim, b = dim,
            mark = i == 1,
            onClick = function() CF.Open(e.section, e.page) end,
        }
    end
    p.list:SetData(rows, "Nothing matches. Try a shorter word, e.g. \"tooltip\" or \"bar\".")
end

function OnSearch(text)
    if not frame then return end
    if strtrim(text or "") == "" then
        if currentSection == "search" then CF.ShowSection(searchFrom or "home") end
        return
    end
    if currentSection ~= "search" then searchFrom = currentSection end
    CF.ShowSection("search")
end

---------------------------------------------------------------------------
-- Main window
---------------------------------------------------------------------------
local MIN_W, MIN_H = 730, 540
local DEFAULT_W, DEFAULT_H = 800, 600

-- Saved size, clamped to the minimum and to the screen.
local function SavedSize()
    local s = CF.db.general.window or {}
    local maxW, maxH = UIParent:GetWidth() - 20, UIParent:GetHeight() - 20
    local w = math.max(MIN_W, math.min(maxW, s.w or DEFAULT_W))
    local h = math.max(MIN_H, math.min(maxH, s.h or DEFAULT_H))
    return w, h
end

-- Bottom-right grip: drag to resize, double-click to go back to the default size.
local function AddResizeGrip(f)
    f:SetResizable(true)
    local maxW, maxH = math.max(MIN_W, UIParent:GetWidth()), math.max(MIN_H, UIParent:GetHeight())
    if f.SetResizeBounds then
        f:SetResizeBounds(MIN_W, MIN_H, maxW, maxH)
    else
        f:SetMinResize(MIN_W, MIN_H)
        f:SetMaxResize(maxW, maxH)
    end

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(f:GetFrameLevel() + 20)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    local function Save()
        CF.db.general.window = CF.db.general.window or {}
        CF.db.general.window.w = math.floor(f:GetWidth() + 0.5)
        CF.db.general.window.h = math.floor(f:GetHeight() + 0.5)
    end
    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then f:StartSizing("BOTTOMRIGHT") end
    end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        Save()
        CF.RefreshCurrent()
    end)
    grip:SetScript("OnDoubleClick", function()
        f:SetSize(DEFAULT_W, DEFAULT_H)
        Save()
        CF.RefreshCurrent()
    end)
    grip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Drag to resize", 1, 1, 1)
        GameTooltip:AddLine("Double-click: default size", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", GameTooltip_Hide)
    f.grip = grip
end

local function CreateWindow()
    local f = CreateFrame("Frame", "ConvrgeForeverFrame", UIParent, "BackdropTemplate")
    f:SetSize(SavedSize())
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    W.Flat(f, 0.067, 0.067, 0.067, 0.94, 0.18, 0.18, 0.18, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverFrame")   -- Escape closes it
    frame = f
    AddResizeGrip(f)

    local title = CreateFrame("Frame", nil, f, "BackdropTemplate")
    title:SetPoint("TOPLEFT", 1, -1)
    title:SetPoint("TOPRIGHT", -1, -1)
    title:SetHeight(30)
    title:SetBackdrop({ bgFile = W.WHITE })
    title:SetBackdropColor(0, 0, 0, 0.35)
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() f:StartMoving() end)
    title:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)

    local name = W.Text(title, 14, 1, 1, 1)
    name:SetPoint("LEFT", 12, 0)
    name:SetText("Convrge")
    local name2 = W.AccentText(title, 14)
    name2:SetPoint("LEFT", name, "RIGHT", 0, 0)
    name2:SetText("Forever")
    local ver = W.Text(title, 11, 0.45, 0.45, 0.45)
    ver:SetPoint("LEFT", name2, "RIGHT", 8, -1)
    ver:SetText(CF.version)

    local close = CreateFrame("Button", nil, title)
    close:SetSize(30, 30)
    close:SetPoint("RIGHT")
    close.text = W.Text(close, 14, 0.6, 0.6, 0.6)
    close.text:SetPoint("CENTER")
    close.text:SetText("x")
    close:SetScript("OnEnter", function() close.text:SetTextColor(1, 1, 1) end)
    close:SetScript("OnLeave", function() close.text:SetTextColor(0.6, 0.6, 0.6) end)
    close:SetScript("OnClick", function() f:Hide() end)
    f.close = close

    -- Sidebar
    local side = CreateFrame("Frame", nil, f, "BackdropTemplate")
    side:SetPoint("TOPLEFT", 1, -31)
    side:SetPoint("BOTTOMLEFT", 1, 1)
    side:SetWidth(150)
    side:SetBackdrop({ bgFile = W.WHITE })
    side:SetBackdropColor(0, 0, 0, 0.2)
    local sideLine = side:CreateTexture(nil, "ARTWORK")
    sideLine:SetColorTexture(1, 1, 1, 0.06)
    sideLine:SetWidth(1)
    sideLine:SetPoint("TOPRIGHT")
    sideLine:SetPoint("BOTTOMRIGHT")

    BuildSection("home", "Home", { { key = "home", label = "Home", build = CF.Home.Build, refresh = CF.Home.Refresh, live = true } })
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if m.pages then BuildSection(key, m.title, m.pages, true) end
    end
    BuildSection("general", "General", { { key = "general", label = "General", build = BuildGeneral, refresh = RefreshGeneral } })
    BuildSection("search", "Search", { { key = "search", label = "Search", build = BuildSearch, refresh = RefreshSearch } })

    -- Search box, then Home, then each group under a small heading.
    searchBox = W.EditBox(side, 130, "Search settings", function(text) OnSearch(text) end)
    searchBox:SetPoint("TOPLEFT", 8, -10)
    searchBox:SetPoint("TOPRIGHT", -9, -10)
    searchBox:SetScript("OnEscapePressed", function(self)
        if self:GetText() ~= "" then self:SetText("") end
        self:ClearFocus()
    end)
    searchBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        local first = searchResults and searchResults[1]
        if first then CF.Open(first.section, first.page) end
    end)
    W.Tooltip(searchBox, "Type a word to find a page or setting: e.g. totem, tooltip, minimap, played.")

    local y = 44
    for _, item in ipairs(NavLayout()) do
        if item.header then
            y = y + 8
            local h = W.Text(side, 10, 0.45, 0.45, 0.45)
            h:SetPoint("TOPLEFT", 16, -y)
            h:SetText(item.header:upper())
            y = y + 16
        else
            local key = item.key
            local sec = sections[key]
            local b = CreateFrame("Button", nil, side)
            b:SetHeight(26)
            b:SetPoint("TOPLEFT", 0, -y)
            b:SetPoint("RIGHT", -1, 0)
            b.bg = b:CreateTexture(nil, "BACKGROUND")
            b.bg:SetAllPoints()
            b.bg:SetColorTexture(1, 1, 1, 0.05)
            b.bar = W.AccentTexture(b)
            b.bar:SetWidth(2)
            b.bar:SetPoint("TOPLEFT")
            b.bar:SetPoint("BOTTOMLEFT")
            b.text = W.Text(b, 13)
            b.text:SetPoint("LEFT", 16, 0)
            b.text:SetText(sec.title)
            local hl = b:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints()
            hl:SetColorTexture(1, 1, 1, 0.04)
            b:SetScript("OnClick", function() CF.ShowSection(key) end)
            sec.nav = b
            y = y + 27
        end
    end

    -- Live refresh for pages marked live
    -- (and a quicker one while the window is being resized, for pages laid out in refresh)
    local elapsed, sized = 0, false
    f:SetScript("OnSizeChanged", function() sized = true end)
    f:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if sized and elapsed >= 0.15 then
            sized, elapsed = false, 0
            CF.RefreshCurrent()
            return
        end
        if elapsed < 1 then return end
        elapsed = 0
        local sec = currentSection and sections[currentSection]
        if sec and sec.current and sec.current.live then CF.RefreshCurrent() end
    end)
    f:SetScript("OnShow", CF.RefreshCurrent)

    CF.ShowSection("home")
    f:Hide()
end

function CF.ToggleUI()
    if not CF.db then return end
    if not frame then CreateWindow() end
    frame:SetShown(not frame:IsShown())
end

-- Open the window on a module (and optionally one of its pages)
function CF.Open(key, pageKey)
    if not CF.db then return end
    if not frame then CreateWindow() end
    frame:Show()
    CF.ShowSection(key, pageKey)
end

function ConvrgeForever_Toggle() CF.ToggleUI() end   -- addon compartment entry

---------------------------------------------------------------------------
-- Minimap button
---------------------------------------------------------------------------
local minimapButton

local function PositionMinimapButton()
    local a = math.rad(CF.db.general.minimap.angle or 200)
    local r = (Minimap:GetWidth() / 2) + 5
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function CreateMinimapButton()
    local b = CreateFrame("Button", "ConvrgeForeverMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20)
    bg:SetPoint("TOPLEFT", 7, -5)
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Icon")
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            for _, key in ipairs(CF.moduleOrder) do
                local m = CF.modules[key]
                if m.running and m.OnMinimapRightClick then m:OnMinimapRightClick(); return end
            end
        end
        CF.ToggleUI()
    end)
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            CF.db.general.minimap.angle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
            PositionMinimapButton()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("ConvrgeForever")
        GameTooltip:AddLine("Left-click: open window", 0.8, 0.8, 0.8)
        for _, key in ipairs(CF.moduleOrder) do
            local m = CF.modules[key]
            if m.running and m.minimapRightClickText then
                GameTooltip:AddLine("Right-click: " .. m.minimapRightClickText, 0.8, 0.8, 0.8)
                break
            end
        end
        GameTooltip:AddLine("Drag: move", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    minimapButton = b
    PositionMinimapButton()
end

function CF.UpdateMinimapButton()
    if not Minimap or not CF.db then return end
    if not minimapButton then CreateMinimapButton() end
    minimapButton:SetShown(not CF.db.general.minimap.hide)
end

---------------------------------------------------------------------------
-- Startup + EllesmereUI skin
---------------------------------------------------------------------------
function CF.InitWindow()
    CF.UpdateMinimapButton()
end

W.onAccent = function()
    if currentSection then UpdateNav() end
end

if EllesmereUI and EllesmereUI.RegisterSkin then
    EllesmereUI.RegisterSkin("ConvrgeForever", function(S)
        W.skin = S
        if S.OnLooksChanged then
            S.OnLooksChanged(function() W.ApplyAccent(); W.FireSkinChanged() end)
        end
        if frame then W.ApplySkin(frame) end
        W.FireSkinChanged()
    end)
end
