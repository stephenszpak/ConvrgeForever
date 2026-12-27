-- ConvrgeForever window: a sidebar with a search box, Home, the modules that are on in
-- groups and the settings of the addon itself; at the top the page's name, the module's
-- switch and what's always at hand; each module's pages as tabs. Typing in the search box
-- shows a results page (see Search.lua). Also the minimap button, the button on the game
-- menu and the EllesmereUI skin registration.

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
-- one its `group` field names; anything else lands in "Other". Modules that are
-- off aren't in the sidebar: they're on the Modules page.
local GROUPS = {
    { key = "character", title = "Character",     modules = { "class", "best", "gear", "training", "bars", "progress", "played", "sixty" } },
    { key = "combat",    title = "Combat & groups", modules = { "hud", "consumes", "lfg", "bg" } },
    { key = "world",     title = "World",         modules = { "journal", "map", "crafts", "fishing", "turnin", "carrot" } },
    { key = "account",   title = "Bags & gold",   modules = { "bags", "loot", "stash", "market", "gold" } },
    { key = "interface", title = "Interface",     modules = { "qol", "ui", "controller", "eui" } },
    { key = "other",     title = "Other",         modules = {} },
}
-- What's at the bottom of the sidebar: the pages of General, by icon.
local FOOT = { general = "modules", look = "look", layout = "layout", profiles = "profiles" }

-- A picture behind each page's name: loading screens of the game's own.
local HEAD_ART = { home = 7963778, general = 7963775, character = 7963784, combat = 7963780, world = 7963734, account = 7963781, interface = 7963783 }

local SIDE, HEAD = 206, 74          -- how wide the sidebar is, how high the top

---------------------------------------------------------------------------
-- Sections (General + modules), each with optional tabs
---------------------------------------------------------------------------
local UpdateHead     -- further down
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
    if sec.tabs then sec.tabs:Select(key) end
    W.ApplySkin(frame)   -- skins widgets the page just created (idempotent)
end

local function BuildSection(key, title, defs, offMessage)
    for _, def in ipairs(defs) do def.label = W.Title(def.label) end
    local sec = { key = key, title = title, defs = defs, pages = {} }
    local host = CreateFrame("Frame", nil, frame)
    host:SetPoint("TOPLEFT", SIDE + 22, -(HEAD + 14))
    host:SetPoint("BOTTOMRIGHT", -20, 16)
    host:Hide()
    sec.host = host

    -- The pages go below the tabs, however many rows those take.
    local body = CreateFrame("Frame", nil, host)
    body:SetPoint("BOTTOMRIGHT")
    sec.body = body
    if #defs > 1 and key ~= "general" then      -- General's are in the sidebar
        sec.tabs = W.Tabs(host, defs, function(k) ShowPage(sec, k) end)
        sec.tabs:SetPoint("TOPLEFT")
    end
    function sec.Place()
        local w = host:GetWidth()
        if not w or w <= 0 then return end
        body:SetPoint("TOPLEFT", 0, sec.tabs and -(sec.tabs:Place(w) + 14) or 0)
    end
    host:SetScript("OnSizeChanged", sec.Place)
    sec.Place()

    for _, def in ipairs(defs) do
        local p = CreateFrame("Frame", nil, body)
        p:SetPoint("TOPLEFT")
        p:SetPoint("BOTTOMRIGHT")
        p:Hide()
        sec.pages[def.key] = p
    end

    if offMessage then
        sec.off = W.Text(host, 13, 0.6, 0.63, 0.67)
        W.Span(sec.off, host, 0, 6, nil, 10)
    end
    sections[key] = sec
    sectionOrder[#sectionOrder + 1] = key
    return sec
end

local function Paint(b, on)
    b.bar:SetShown(on)
    b.bg:SetShown(on)
    if on then
        b.text:SetTextColor(1, 1, 1)
        b.icon:SetVertexColor(W.Accent())
    else
        local c = b.over and 1 or 0.78
        b.text:SetTextColor(c, c, c)
        b.icon:SetVertexColor(c * 0.75, c * 0.79, c * 0.84)
    end
end

local navs = {}      -- every button of the sidebar: { section, page, y = how far down the list }
local navList
local function UpdateNav()
    local sec = sections[currentSection]
    for _, b in ipairs(navs) do
        Paint(b, b.section == currentSection and (not b.page or sec.current and sec.current.key == b.page or false))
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
            else
                text = CF.db.modules[key] ~= false and "Reload the interface and it's here."
                    or (m.description or "") .. "\n\nIt's switched off. Turn it on with the switch above, then reload."
            end
            sec.off:SetText(text)
        end
    end
    if sec.tabs then sec.tabs:SetShown(running) end
    if running then
        ShowPage(sec, pageKey or (sec.current and sec.current.key) or sec.defs[1].key)
    else
        for _, p in pairs(sec.pages) do p:Hide() end
        sec.current = nil
    end
    UpdateNav()
    for _, b in ipairs(navs) do         -- into view, when it's further down the list
        if b.section == key and b.y and navList then
            local top, high = navList:GetVerticalScroll(), navList:GetHeight()
            if b.y < top then navList:ScrollTo(b.y - 30) elseif b.y + 30 > top + high then navList:ScrollTo(b.y + 56 - high) end
        end
    end
    UpdateHead()
end

function CF.RefreshCurrent()
    if not frame or not frame:IsShown() or not currentSection then return end
    local sec = sections[currentSection]
    local m = CF.modules[currentSection]
    UpdateHead()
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
            for _, key in ipairs(byGroup[g.key]) do out[#out + 1] = { key = key, group = g.title, art = g.key } end
        end
    end
    out[#out + 1] = { key = "general" }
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
                -- Features are found by name before their page has ever been opened.
                for _, f in ipairs(m and not def.found and CF.FeaturesOn(m, def.key) or {}) do
                    phrases[#phrases + 1] = f.label
                    for _, o in ipairs(f.options or {}) do phrases[#phrases + 1] = o.label end
                end
                if item.key == "general" and def.key == "general" then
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
-- The top: what's shown, its switch, and what's always at hand
---------------------------------------------------------------------------
local head, artOf

-- Is there a module switched on or off since the last reload?
function CF.NeedsReload()
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if not m.blockedByLegacy and (CF.db.modules[key] ~= false) ~= (m.running and true or false) then return true end
    end
    return false
end

function UpdateHead()
    local sec = head and sections[currentSection]
    if not sec then return end
    local m = CF.modules[sec.key]
    local def = sec.current
    head.title:SetText(sec.key == "general" and def and def.label or sec.title)
    head.sub:SetText(m and m.description or sec.key == "general" and def and def.about or sec.about or "")
    head.switch:SetShown(m ~= nil and not m.blockedByLegacy)
    if m then head.switch.Refresh() end
    local reload = CF.NeedsReload()
    head.pending:SetShown(reload)
    head.reload.text:SetTextColor(1, reload and 0.82 or 1, reload and 0.25 or 1)
    local art = HEAD_ART[artOf[sec.key] or sec.key] or HEAD_ART.home
    if head.shown ~= art and head:IsVisible() then
        head.shown = art
        head.art:Set(W.Screen(art), head.painted:GetWidth(), HEAD, 0.4)
    end
end

local function BuildHead(f)
    head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", SIDE + 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(HEAD)
    head:EnableMouse(true)
    head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() f:StartMoving() end)
    head:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    head:SetScript("OnHide", function() head.shown = nil; head.art:Set(nil) end)
    head.painted = CreateFrame("Frame", nil, head)
    head.painted:SetPoint("TOPRIGHT")
    head.painted:SetPoint("BOTTOMRIGHT")
    head.painted:SetWidth(HEAD * 6)
    head.painted:SetFrameLevel(head:GetFrameLevel())
    head.art = W.Art(head.painted, "left")
    local line = W.Divider(head)
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")

    -- Over the picture
    local over = CreateFrame("Frame", nil, head)
    over:SetAllPoints()
    over:SetFrameLevel(head:GetFrameLevel() + 3)
    head.title = W.Text(over, 20, 1, 1, 1)
    head.title:SetPoint("TOPLEFT", 21, -16)
    head.switch = W.Check(over, "", function() return CF.db.modules[currentSection] ~= false end, function(v)
        CF.db.modules[currentSection] = v
    end, nil, function() CF.ShowSection(currentSection) end)
    head.switch:SetPoint("LEFT", head.title, "RIGHT", 14, -1)
    W.Tooltip(head.switch, "The whole module, on or off. Takes a reload.")

    -- Not f.close: EllesmereUI would draw its own cross over it.
    head.close = W.IconButton(over, "close", 26, function() f:Hide() end)
    head.close:SetPoint("TOPRIGHT", -12, -14)
    head.move = W.Primary(W.Button(over, "Move things", 104, 26, function() f:Hide(); CF.Layout.Open() end))
    head.move:SetPoint("RIGHT", head.close, "LEFT", -10, 0)
    W.Tooltip(head.move, "Shows everything on your screen that's ours, to drag and resize. Also /cf move.")
    head.reload = W.Button(over, "Reload UI", 92, 26, function() ReloadUI() end)
    head.reload:SetPoint("RIGHT", head.move, "LEFT", -8, 0)
    head.pending = W.Text(over, 11, 1, 0.82, 0.25)
    head.pending:SetPoint("TOPRIGHT", head.reload, "BOTTOMRIGHT", 0, -4)
    head.pending:SetText("needed for what you switched")
    head.sub = W.Text(over, 11, 0.62, 0.65, 0.69)
    head.sub:SetPoint("TOPLEFT", 21, -46)
    head.sub:SetPoint("TOPRIGHT", head, "TOPRIGHT", -262, -46)
end

---------------------------------------------------------------------------
-- Main window
---------------------------------------------------------------------------
local MIN_W, MIN_H = 860, 560
local DEFAULT_W, DEFAULT_H = 1080, 720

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
    W.Flat(f, 0.067, 0.067, 0.067, 0.97, 0.18, 0.18, 0.18, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverFrame")   -- Escape closes it
    frame = f
    AddResizeGrip(f)

    BuildHead(f)

    -- Sidebar
    local side = CreateFrame("Frame", nil, f, "BackdropTemplate")
    side:SetPoint("TOPLEFT", 1, -1)
    side:SetPoint("BOTTOMLEFT", 1, 1)
    side:SetWidth(SIDE)
    side:SetBackdrop({ bgFile = W.WHITE })
    side:SetBackdropColor(0, 0, 0, 0.22)
    side:EnableMouse(true)
    side:RegisterForDrag("LeftButton")
    side:SetScript("OnDragStart", function() f:StartMoving() end)
    side:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local sideLine = side:CreateTexture(nil, "ARTWORK")
    sideLine:SetColorTexture(1, 1, 1, 0.06)
    sideLine:SetWidth(1)
    sideLine:SetPoint("TOPRIGHT")
    sideLine:SetPoint("BOTTOMRIGHT")
    local logo = side:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Icon")
    logo:SetSize(34, 34)
    logo:SetPoint("TOPLEFT", 14, -14)
    local name = W.Text(side, 17, 1, 1, 1)
    name:SetPoint("LEFT", logo, "RIGHT", 10, 1)
    name:SetText("Convrge")
    local name2 = W.AccentText(side, 17)
    name2:SetPoint("LEFT", name, "RIGHT", 0, 0)
    name2:SetText("Forever")

    BuildSection("home", "Home", { { key = "home", label = "Home", build = CF.Home.Build, refresh = CF.Home.Refresh, live = true } })
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if m.pages then BuildSection(key, m.title, m.pages, true) end
    end
    BuildSection("general", "General", CF.generalPages)
    sections.home.about = "Type in the search box to find any page or setting."
    BuildSection("search", "Search", { { key = "search", label = "Search", build = BuildSearch, refresh = RefreshSearch } })

    -- Search box, then Home and each group under a small heading; the addon's own pages stay at the bottom.
    searchBox = W.EditBox(side, 130, "Search settings", function(text) OnSearch(text) end)
    searchBox:SetPoint("TOPLEFT", 12, -60)
    searchBox:SetPoint("TOPRIGHT", -13, -60)
    searchBox:SetTextInsets(28, 8, 0, 0)
    searchBox.placeholder:SetPoint("LEFT", 28, 0)
    W.Icon(searchBox, "search", 13, 0.5, 0.53, 0.57):SetPoint("LEFT", 8, 0)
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

    local function Nav(parent, y, section, page, icon, text)
        local b = CreateFrame("Button", nil, parent)
        b.section, b.page = section, page
        b:SetHeight(26)
        b:SetPoint("TOPLEFT", 0, -y)
        b:SetPoint("TOPRIGHT", 0, -y)
        b.bg = W.AccentTexture(b, "BACKGROUND")
        b.bg:SetAllPoints()
        b.bg:SetAlpha(0.16)
        b.bar = W.AccentTexture(b)
        b.bar:SetWidth(2)
        b.bar:SetPoint("TOPLEFT")
        b.bar:SetPoint("BOTTOMLEFT")
        b.icon = W.Icon(b, icon, 17)
        b.icon:SetPoint("LEFT", 13, 0)
        b.text = W.Text(b, 13)
        b.text:SetPoint("LEFT", 39, 0)
        b.text:SetPoint("RIGHT", -6, 0)
        b.text:SetText(text)
        b:SetScript("OnEnter", function(self) self.over = true; UpdateNav(); W.ShowTruncated(self, { self.text }) end)
        b:SetScript("OnLeave", function(self) self.over = nil; UpdateNav(); GameTooltip:Hide() end)
        b:SetScript("OnClick", function() CF.ShowSection(section, page) end)
        navs[#navs + 1] = b
        return b
    end

    local foot = CreateFrame("Frame", nil, side)
    foot:SetPoint("BOTTOMLEFT")
    foot:SetPoint("BOTTOMRIGHT", -1, 0)
    local footLine = W.Divider(foot)
    footLine:SetPoint("TOPLEFT")
    footLine:SetPoint("TOPRIGHT")
    local fy = 8
    for _, def in ipairs(CF.generalPages) do
        Nav(foot, fy, "general", def.key, FOOT[def.key] or "general", def.label)
        fy = fy + 26
    end
    local ver = W.Text(foot, 10, 0.42, 0.45, 0.49)
    ver:SetPoint("BOTTOMLEFT", 14, 9)
    ver:SetText("v" .. CF.version)
    foot:SetHeight(fy + 28)

    local list = W.Scroll(side)
    navList = list
    list:SetPoint("TOPLEFT", 0, -94)
    list:SetPoint("BOTTOMRIGHT", foot, "TOPRIGHT", 0, 6)
    local y, off = 2, 0
    artOf = {}
    local titled
    for _, item in ipairs(NavLayout()) do
        local m = item.key and CF.modules[item.key]
        artOf[item.key or ""] = item.art
        if item.header then titled = item.header
        elseif m and not m.running and CF.db.modules[item.key] == false then off = off + 1
        elseif item.key ~= "general" then
            if titled then
                y = y + 10
                local h = W.Text(list.body, 10, 0.48, 0.52, 0.57)
                h:SetPoint("TOPLEFT", 14, -y)
                h:SetText(titled:upper())
                y, titled = y + 17, nil
            end
            Nav(list.body, y, item.key, nil, CF.ICONS[item.key] and item.key or "puzzle", sections[item.key].title).y = y
            y = y + 26
        end
    end
    if off > 0 then
        y = y + 8
        Nav(list.body, y, "more", nil, "plus", ("%d more to switch on"):format(off)):SetScript("OnClick", function() CF.ShowSection("general", "general") end)
        y = y + 26
    end
    list:SetContentHeight(y + 4)

    -- Live refresh for pages marked live
    -- (and a quicker one while the window is being resized, for pages laid out in refresh)
    local elapsed, sized = 0, false
    f:SetScript("OnSizeChanged", function() sized = true end)
    f:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if sized and elapsed >= 0.15 then
            sized, elapsed = false, 0
            if head then head.shown = nil end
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
-- The button on the game menu (Escape)
---------------------------------------------------------------------------
-- The menu makes its buttons anew each time it opens, log out among them, from a pool of its own, and
-- stacks them in a layout that we keep out of. So ours isn't one of them: it's a button of our own on top of
-- the menu, and once the layout is done the ones below Options move down to make room for it.
local menuButton
local TALL = 36

local function PlaceMenuButton()
    local menu = GameMenuFrame
    if not menuButton then return end
    local show = menu:IsShown() and not CF.db.general.menuButton.hide
    menuButton:SetShown(show)
    if not show or not menu.buttonPool then return end
    local first, rest = nil, {}
    for b in menu.buttonPool:EnumerateActive() do
        if b:GetText() == GAMEMENU_OPTIONS then first = b end
        rest[#rest + 1] = b
    end
    local _, y = nil, first and CF.Plain(first:GetBottom())
    if not y then       -- not the menu we know: at the end of it
        menuButton:ClearAllPoints()
        menuButton:SetPoint("TOP", menu, "BOTTOM", 0, -4)
        return
    end
    local w, h = first:GetSize()
    menuButton:SetSize(w, h)
    menuButton:ClearAllPoints()
    menuButton:SetPoint("TOP", first, "BOTTOM")
    menuButton:SetFrameLevel(first:GetFrameLevel())
    for _, b in ipairs(rest) do
        local top = b ~= first and CF.Plain(b:GetTop())
        local point, to, at, x, dy = b:GetPoint(1)
        if top and top <= y + 1 and to == menu then b:SetPoint(point, to, at, x, dy - h) end
    end
    menu:SetHeight(menu:GetHeight() + h)
end

function CF.UpdateMenuButton()
    if not GameMenuFrame then return end
    if not menuButton then
        local ok, b = pcall(CreateFrame, "Button", "ConvrgeForeverMenuButton", GameMenuFrame, "GameMenuFrameButtonTemplate")
        if not ok or not b then b = W.Button(GameMenuFrame, "", 200, TALL) end
        menuButton = b
        b.ignoreInLayout = true
        b:SetSize(200, TALL)
        b:SetText("ConvrgeForever")
        b:SetScript("OnClick", function()
            -- Closing the menu is the game's to do in combat.
            if InCombatLockdown() then return CF.Print("not in combat. /cf works, though.") end
            PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION or 852)
            HideUIPanel(GameMenuFrame)
            CF.Open("home", "home")
        end)
        local function Skin()
            if W.EUI() and W.skin.Button then pcall(W.skin.Button, b) end
            local r, g, bl = W.AccentForText()
            b:SetText(("Convrge|cff%02x%02x%02xForever|r"):format(r * 255, g * 255, bl * 255))
        end
        W.OnSkinChanged(Skin)
        Skin()
        -- The layout runs when the menu opens, and again when something in it changes.
        -- It puts everything back first, so moving is done once each time and never twice.
        if GameMenuFrame.Layout then hooksecurefunc(GameMenuFrame, "Layout", PlaceMenuButton)
        else GameMenuFrame:HookScript("OnShow", PlaceMenuButton) end
    end
    if GameMenuFrame:IsShown() and GameMenuFrame.Layout then GameMenuFrame:Layout() else PlaceMenuButton() end
end

---------------------------------------------------------------------------
-- Startup + EllesmereUI skin
---------------------------------------------------------------------------
function CF.InitWindow()
    CF.UpdateMinimapButton()
    CF.UpdateMenuButton()
    if CF.fresh then C_Timer.After(3, function() CF.Open("general", "general") end) end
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
        W.ApplySkin(frame)      -- also with no window yet: some things of ours are on screen from login on
        W.FireSkinChanged()
    end)
end
