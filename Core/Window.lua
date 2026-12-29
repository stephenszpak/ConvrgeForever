-- ConvrgeForever window: a rail with Home, five groups of modules and Setup; beside it a column
-- with what's in the chosen one (Home has none); at the top the page's name, the module's switch,
-- the search box and what's always at hand; each module's pages as tabs. Typing in the search box
-- shows a results page (see Search.lua). Also the minimap button, the button on the game
-- menu and the EllesmereUI skin registration.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW

local frame
local sections = {}      -- key -> { nav, host, tabs, pages, defs, current }
local sectionOrder = {}
local currentSection
local searchBox, searchFrom, searchResults   -- the search: box, section to go back to, last results
local NavLayout, BuildSearch, RefreshSearch, OnSearch   -- defined further down

-- The groups on the rail, in order. A module goes in the group that lists it, or the
-- one its `group` field names; anything else lands in "Other", which is only on the rail
-- when something does. Modules that are off are in the column too, dimmed: their switch is on their page.
-- title is what the Modules page calls it, short what the rail does.
local GROUPS = {
    { key = "character", title = "Character", icon = "profiles", modules = { "class", "best", "gear", "training", "bars", "progress", "played", "sixty" } },
    { key = "combat",    title = "Combat & groups", short = "Combat", icon = "hud", modules = { "hud", "raid", "consumes", "lfg", "bg" } },
    { key = "world",     title = "World", icon = "map", modules = { "journal", "map", "crafts", "fishing", "turnin", "carrot" } },
    { key = "account",   title = "Bags & gold", icon = "bags", modules = { "bags", "loot", "stash", "market", "gold" } },
    { key = "interface", title = "Interface", icon = "ui", modules = { "qol", "ui", "controller", "eui" } },
    { key = "other",     title = "Other", icon = "puzzle", modules = {} },
}
-- What's in Setup: the pages of General, by icon.
local SETUP = { general = "modules", look = "look", layout = "layout", profiles = "profiles" }

local RAIL, HEAD, INSET = 84, 74, 22         -- how wide the rail is, how high the top, the pages' distance from the edge
local COL_MIN, COL_MAX = 176, 258            -- the column: narrow in the smallest window, wide from 1300 on
local content, column                        -- what's right of the rail and column; the column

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
    local host = CreateFrame("Frame", nil, content)
    host:SetPoint("TOPLEFT", INSET, -(HEAD + 6))
    host:SetPoint("BOTTOMRIGHT", -20, 16)
    host:Hide()
    sec.host = host

    -- The pages go below the tabs, however many rows those take.
    local body = CreateFrame("Frame", nil, host)
    body:SetPoint("BOTTOMRIGHT")
    sec.body = body
    if #defs > 1 and key ~= "general" then      -- General's are in the column
        sec.tabs = W.Tabs(host, defs, function(k) ShowPage(sec, k) end)
        sec.tabs:SetPoint("TOPLEFT", -11, 0)         -- the first one's text is in line with the page
        sec.tabLine = W.Divider(host)
        sec.tabLine:SetPoint("TOPLEFT", sec.tabs, "BOTTOMLEFT", 11 - INSET, 0)
    end
    function sec.Place()
        local w = host:GetWidth()
        if not w or w <= 0 then return end
        if sec.tabs then sec.tabLine:SetWidth(content:GetWidth()) end
        body:SetPoint("TOPLEFT", 0, sec.tabs and -(sec.tabs:Place(w + 11) + 14) or 0)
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

---------------------------------------------------------------------------
-- The rail and the column beside it
---------------------------------------------------------------------------
local rail = {}                     -- its buttons: { group }
local groupOf, inGroup = {}, {}     -- section -> its group; group -> its sections, in order
local lastIn = {}                   -- group -> the section last looked at, for the way back

local function PaintRail(b)
    local on = b.group == groupOf[currentSection]
    b.bg:SetShown(on)
    b.mark:SetShown(on)
    b.text:SetTextColor(unpack((on or b.over) and W.TEXT or W.TEXT2))
    if on then b.icon:SetVertexColor(W.AccentForText()) else b.icon:SetVertexColor(unpack(b.over and W.TEXT or W.TEXT2)) end
end

-- How much of a module is on, in a word: "2/20", or on, off, paused, reload. Second: is it off?
local function Standing(key)
    local m = CF.modules[key]
    if not m then return "" end
    if m.blockedByLegacy then return "paused", true end
    local wanted = CF.db.modules[key] ~= false
    if wanted ~= (m.running and true or false) then return C(YELLOW, "reload"), not wanted end
    if not wanted then return "off", true end
    if not m.features or #m.features == 0 then return "on" end
    local on = 0
    for _, f in ipairs(m.features) do if f.db and f.db.on then on = on + 1 end end
    return on .. "/" .. #m.features
end

local function PaintRow(b)
    local sec = sections[currentSection]
    local on = b.section == currentSection and (not b.page or sec and sec.current and sec.current.key == b.page or false)
    local count, off = Standing(b.section)
    b.bg:SetShown(on or b.over and true or false)
    b.bg:SetAlpha(on and 1 or 0.45)
    b.count:SetText(count)
    b.count:SetTextColor(unpack(on and W.TEXT2 or W.FAINT))
    b.text:SetTextColor(unpack((on or b.over) and W.TEXT or off and W.FAINT or W.TEXT2))
    if on then b.icon:SetVertexColor(W.AccentForText()) else b.icon:SetVertexColor(unpack(off and W.FAINT or W.TEXT2)) end
end

-- What an accent, a switch or another page changes on both.
local function UpdateNav()
    if not column then return end
    for _, b in ipairs(rail) do PaintRail(b) end
    for _, b in ipairs(column.rows) do if b:IsShown() then PaintRow(b) end end
end
CF.UpdateNav = UpdateNav

local ROW, STEP = 34, 36
local function MakeRow()
    local b = CreateFrame("Button", nil, column.list.body)
    b:SetHeight(ROW)
    b.bg = W.ShadeTexture(b, 0.12)
    b.bg:SetAllPoints()
    b.icon = W.Icon(b, "puzzle", 18)
    b.icon:SetPoint("LEFT", 9, 0)
    b.count = W.Text(b, 12)
    b.count:SetPoint("RIGHT", -8, 0)
    b.count:SetJustifyH("RIGHT")
    b.text = W.Text(b, 13)
    b.text:SetPoint("LEFT", 33, 0)
    b.text:SetPoint("RIGHT", b.count, "LEFT", -5, 0)
    b.text:SetWordWrap(true)        -- a long name takes two lines in a narrow window
    if b.text.SetMaxLines then b.text:SetMaxLines(2) end
    b:SetScript("OnEnter", function(self) self.over = true; PaintRow(self); W.ShowTruncated(self, { self.text }) end)
    b:SetScript("OnLeave", function(self) self.over = nil; PaintRow(self); GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self) CF.ShowSection(self.section, self.page) end)
    column.rows[#column.rows + 1] = b
    return b
end

-- How wide the column is: it gives way in a small window, so the page keeps its room.
local function PlaceColumn()
    if not column then return end
    local part = math.max(0, math.min(1, (frame:GetWidth() - 860) / 440))
    local wide = column:IsShown() and math.floor(COL_MIN + (COL_MAX - COL_MIN) * part) or 0
    column:SetWidth(math.max(1, wide))
    content:SetPoint("TOPLEFT", 1 + RAIL + wide, -1)
end

-- Fills the column with a group's sections (Setup: the pages of General).
local function ShowColumn(group)
    if column.group == group then return end
    column.group = group
    local entries, title = {}, nil
    if group == "setup" then
        title = "Setup"
        for _, def in ipairs(CF.generalPages) do
            entries[#entries + 1] = { section = "general", page = def.key, icon = SETUP[def.key] or "general", text = def.label }
        end
    else
        for _, g in ipairs(GROUPS) do if g.key == group then title = g.short or g.title end end
        for _, key in ipairs(inGroup[group] or {}) do
            entries[#entries + 1] = { section = key, icon = CF.ICONS[key] and key or "puzzle", text = sections[key].title }
        end
    end
    column:SetShown(title ~= nil)
    column.title:SetText(title and W.Title(title) or "")
    for i = 1, math.max(#entries, #column.rows) do
        local b, e = column.rows[i], entries[i]
        if e then
            b = b or MakeRow()
            b.section, b.page, b.over = e.section, e.page, nil
            b.y = (i - 1) * STEP
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", 6, -b.y)
            b:SetPoint("TOPRIGHT", -6, -b.y)
            W.SetIcon(b.icon, e.icon)
            b.text:SetText(e.text)
        end
        b:SetShown(e ~= nil)
    end
    column.list:SetContentHeight(#entries * STEP)
    column.list:ScrollTo(0)
    PlaceColumn()
end

-- A click on the rail: back to what was open in that group, else its first module that's on.
local function ShowGroup(group)
    local key = lastIn[group]
    if not key then
        for _, k in ipairs(inGroup[group] or {}) do
            local m = CF.modules[k]
            if m and m.running then key = k; break end
        end
    end
    CF.ShowSection(key or inGroup[group][1])
end

function CF.ShowSection(key, pageKey)
    if not frame then return end
    local sec = sections[key]
    if not sec then return end
    currentSection = key
    local group = groupOf[key]
    if group then lastIn[group] = key end
    ShowColumn(group)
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
                    or "It's switched off. Turn it on with the switch above, then reload with the button at the top right."
            end
            sec.off:SetText(text)
        end
    end
    if sec.tabs then sec.tabs:SetShown(running); sec.tabLine:SetShown(running) end
    if running then
        ShowPage(sec, pageKey or (sec.current and sec.current.key) or sec.defs[1].key)
    else
        for _, p in pairs(sec.pages) do p:Hide() end
        sec.current = nil
    end
    UpdateNav()
    for _, b in ipairs(column.rows) do         -- into view, when it's further down the list
        if b:IsShown() and b.section == key then
            local list = column.list
            local top, high = list:GetVerticalScroll(), list:GetHeight()
            if b.y < top then list:ScrollTo(b.y) elseif b.y + ROW > top + high then list:ScrollTo(b.y + ROW - high) end
        end
    end
    UpdateHead()
end

function CF.RefreshCurrent()
    if not frame or not frame:IsShown() or not currentSection then return end
    local sec = sections[currentSection]
    local m = CF.modules[currentSection]
    UpdateHead()
    UpdateNav()
    if sec.current and ((not m) or m.running) then sec.current.refresh(sec.pages[sec.current.key]) end
end

---------------------------------------------------------------------------
-- What's in which group
---------------------------------------------------------------------------
-- Every section from top to bottom: { header = title } or { key = section }.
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
            for _, key in ipairs(byGroup[g.key]) do out[#out + 1] = { key = key, group = g.title, rail = g.key } end
        end
    end
    out[#out + 1] = { key = "general" }
    return out
end

-- Module keys in that order, with their group's title (for the Modules page).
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
                    for _, t in ipairs(CF.OptionGroups.Titles(f)) do phrases[#phrases + 1] = t end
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
    p.title = W.Text(p, 16, 1, 1, 1, "title")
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
local head

-- Is there a module switched on or off since the last reload?
function CF.NeedsReload()
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if not m.blockedByLegacy and (CF.db.modules[key] ~= false) ~= (m.running and true or false) then return true end
    end
    return false
end

-- The name gets smaller before it's cut off; Move things loses its words and the search box
-- some of its length in a narrow window.
local function PlaceHead()
    local w = content:GetWidth()
    if not w or w <= 0 then return end
    local small = w < 720
    head.move.text:SetShown(not small)
    head.move.icon:ClearAllPoints()
    head.move.icon:SetPoint(small and "CENTER" or "LEFT", small and 0 or 11, 0)
    head.move:SetWidth(small and 32 or 44 + math.ceil(head.move.text:GetUnboundedStringWidth()))
    searchBox:SetWidth(small and 140 or 178)
    local room = w - INSET - 14 - 32 - 6 - 32 - 8 - head.move:GetWidth() - 8 - searchBox:GetWidth() - 14
        - (head.switch:IsShown() and 46 or 0)
    local size = 26
    local path, _, flags = head.title:GetFont()
    repeat
        head.title:SetFont(path, size, flags or "")
        local wide = head.title:GetUnboundedStringWidth()
        if wide <= room or size <= 18 then head.title:SetWidth(math.max(1, math.min(room, math.ceil(wide) + 1))); break end
        size = size - 1
    until false
end

function UpdateHead()
    local sec = head and sections[currentSection]
    if not sec then return end
    local m = CF.modules[sec.key]
    local def = sec.current
    local reload = CF.NeedsReload()
    head.title:SetText(sec.key == "general" and def and def.label or sec.title)
    local sub = m and (m.short or m.description) or sec.key == "general" and def and def.about or sec.about or ""
    head.sub:SetText(reload and "Reload to use what you switched: the button at the top right." or sub)
    head.sub:SetTextColor(unpack(reload and W.GOLD or W.TEXT2))
    head.title:ClearAllPoints()
    head.title:SetPoint("LEFT", head, "TOPLEFT", INSET, (reload or sub ~= "") and -28 or -36)
    head.switch:SetShown(m ~= nil and not m.blockedByLegacy)
    if m then head.switch.Refresh() end
    head.reload.dot:SetShown(reload)
    head.reload.icon:SetVertexColor(unpack(reload and W.GOLD or W.TEXT))
    PlaceHead()
end

local function HeadButton(parent, label, icon, onClick, tip)
    local b = W.Button(parent, label, 32, 32, onClick)
    b.icon = W.Icon(b, icon, 16, unpack(W.TEXT))
    b.icon:SetPoint("CENTER")
    W.Tooltip(b, tip)
    return b
end

local function BuildHead(f)
    head = CreateFrame("Frame", nil, content)
    head:SetPoint("TOPLEFT")
    head:SetPoint("TOPRIGHT")
    head:SetHeight(HEAD)
    head:EnableMouse(true)
    head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() f:StartMoving() end)
    head:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    head.title = W.Text(head, 26, 1, 1, 1, "title")
    head.switch = W.Check(head, "", function() return CF.db.modules[currentSection] ~= false end, function(v)
        CF.db.modules[currentSection] = v
    end, nil, function() CF.ShowSection(currentSection) end)
    head.switch:SetPoint("LEFT", head.title, "RIGHT", 14, -1)
    W.Tooltip(head.switch, "The whole module, on or off. Takes a reload.")
    head.sub = W.Text(head, 13, unpack(W.TEXT2))
    head.sub:SetPoint("TOPLEFT", INSET, -49)
    head.sub:SetPoint("TOPRIGHT", -20, -49)
    local whole = CreateFrame("Frame", nil, head)      -- all of what it does
    whole:SetAllPoints(head.sub)
    whole:SetScript("OnEnter", function(self)
        local m = CF.modules[currentSection]
        if not (m and m.short and m.description) then return W.ShowTruncated(self, { head.sub }) end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT", 0, -4)
        GameTooltip:SetText(m.description, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    whole:SetScript("OnLeave", GameTooltip_Hide)

    -- Not f.close: EllesmereUI would draw its own cross over it.
    head.close = W.IconButton(head, "close", 32, function() f:Hide() end)
    head.close.icon:SetSize(16, 16)
    head.close:SetPoint("TOPRIGHT", -14, -12)
    head.reload = HeadButton(head, "", "reload", function() ReloadUI() end,
        "Reload UI. It's gold with a dot when something you switched needs it.")
    head.reload:SetPoint("RIGHT", head.close, "LEFT", -6, 0)
    head.reload.dot = head.reload:CreateTexture(nil, "OVERLAY")
    head.reload.dot:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Dot")
    head.reload.dot:SetVertexColor(unpack(W.GOLD))
    head.reload.dot:SetSize(10, 10)
    head.reload.dot:SetPoint("CENTER", head.reload, "TOPRIGHT", -3, -3)
    head.move = HeadButton(head, "Move things", "layout", function() f:Hide(); CF.Layout.Open() end,
        "Move things: shows everything on your screen that's ours, to drag and resize. Also /cf move.")
    head.move.text:SetPoint("CENTER", 11, 0)
    head.move:SetPoint("RIGHT", head.reload, "LEFT", -8, 0)

    searchBox = W.EditBox(head, 178, "Search settings", function(text) OnSearch(text) end)
    searchBox:SetHeight(32)
    W.Flat(searchBox, 0.04, 0.04, 0.04, 1, 0.04, 0.04, 0.04, 1)
    searchBox:SetPoint("RIGHT", head.move, "LEFT", -8, 0)
    searchBox:SetTextInsets(32, 8, 0, 0)
    searchBox.placeholder:SetPoint("LEFT", 32, 0)
    W.Icon(searchBox, "search", 14, unpack(W.TEXT2)):SetPoint("LEFT", 11, 0)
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
end

-- The rail: the logo, Home and the groups from the top, Setup and the version at the bottom.
local function BuildRail(f)
    local side = CreateFrame("Frame", nil, f, "BackdropTemplate")
    side:SetPoint("TOPLEFT", 1, -1)
    side:SetPoint("BOTTOMLEFT", 1, 1)
    side:SetWidth(RAIL)
    W.Flat(side, 0.04, 0.04, 0.04, 1, 0.04, 0.04, 0.04, 1)
    side:EnableMouse(true)
    side:RegisterForDrag("LeftButton")
    side:SetScript("OnDragStart", function() f:StartMoving() end)
    side:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local logo = side:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Icon")
    logo:SetSize(50, 50)
    logo:SetPoint("TOP", 0, -12)

    local function Button(group, icon, text)
        local b = CreateFrame("Button", nil, side)
        b.group = group
        b:SetSize(RAIL, 60)
        b.bg = W.ShadeTexture(b, 0.067)
        b.bg:SetAllPoints()
        -- The right half of the diamond, on the window's edge
        b.mark = b:CreateTexture(nil, "OVERLAY")
        W.SetIcon(b.mark, "diamond", true)
        b.mark:SetSize(8, 16)
        b.mark:SetPoint("LEFT")
        b.icon = W.Icon(b, icon, 22)
        b.icon:SetPoint("TOP", 0, -9)
        b.text = W.Text(b, 12)
        b.text:SetPoint("TOP", 0, -36)
        b.text:SetJustifyH("CENTER")
        b.text:SetText(W.Title(text))
        b:SetScript("OnEnter", function(self) self.over = true; PaintRail(self) end)
        b:SetScript("OnLeave", function(self) self.over = nil; PaintRail(self) end)
        rail[#rail + 1] = b
        return b
    end
    local y = 78
    local function Add(...)
        local b = Button(...)
        b:SetPoint("TOPLEFT", 0, -y)
        y = y + 60
        return b
    end
    Add("home", "home", "Home"):SetScript("OnClick", function() CF.ShowSection("home") end)
    for _, g in ipairs(GROUPS) do
        if #inGroup[g.key] > 0 then
            -- Seven fit at the smallest height: Other makes the rest move up a little.
            Add(g.key, g.icon, g.short or g.title):SetScript("OnClick", function() ShowGroup(g.key) end)
        end
    end
    local ver = W.Text(side, 11, unpack(W.FAINT))
    ver:SetPoint("BOTTOM", 0, 8)
    ver:SetText("v" .. CF.version)
    local setup = Button("setup", "general", "Setup")
    setup:SetPoint("BOTTOMLEFT", 0, 26)
    setup:SetScript("OnClick", function() CF.ShowSection("general") end)
    if y > 560 - 90 then        -- with Other there too, closer together
        local step = math.floor((560 - 90 - 78) / (#rail - 1))
        for i = 1, #rail - 1 do rail[i]:SetHeight(step); rail[i]:SetPoint("TOPLEFT", 0, -(78 + (i - 1) * step)) end
    end
    W.OnAccent(function() for _, b in ipairs(rail) do b.mark:SetVertexColor(W.AccentForText()) end end)
end

local function BuildColumn(f)
    column = CreateFrame("Frame", nil, f)
    column.rows = {}
    column:SetPoint("TOPLEFT", 1 + RAIL, -1)
    column:SetPoint("BOTTOMLEFT", 1 + RAIL, 1)
    column:SetWidth(COL_MIN)
    column:EnableMouse(true)
    column:RegisterForDrag("LeftButton")
    column:SetScript("OnDragStart", function() f:StartMoving() end)
    column:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local line = column:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 0.07)
    line:SetWidth(1)
    line:SetPoint("TOPRIGHT")
    line:SetPoint("BOTTOMRIGHT")
    column.title = W.Text(column, 20, 1, 1, 1, "title")
    column.title:SetPoint("TOPLEFT", 15, -24)
    column.list = W.Scroll(column)
    column.list:SetPoint("TOPLEFT", 0, -62)
    column.list:SetPoint("BOTTOMRIGHT", -1, 8)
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

    content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", 1 + RAIL, -1)
    content:SetPoint("BOTTOMRIGHT", -1, 1)
    BuildHead(f)
    BuildColumn(f)

    BuildSection("home", "Home", { { key = "home", label = "Home", build = CF.Home.Build, refresh = CF.Home.Refresh, live = true } })
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if m.pages then BuildSection(key, m.title, m.pages, true) end
    end
    BuildSection("general", "General", CF.generalPages)
    BuildSection("search", "Search", { { key = "search", label = "Search", build = BuildSearch, refresh = RefreshSearch } })

    wipe(groupOf); wipe(inGroup)
    for _, g in ipairs(GROUPS) do inGroup[g.key] = {} end
    groupOf.home, groupOf.general = "home", "setup"
    for _, item in ipairs(NavLayout()) do
        if item.rail then
            groupOf[item.key] = item.rail
            table.insert(inGroup[item.rail], item.key)
        end
    end
    BuildRail(f)

    -- Live refresh for pages marked live
    -- (and a quicker one while the window is being resized, for pages laid out in refresh)
    local elapsed, sized = 0, false
    f:SetScript("OnSizeChanged", function() sized = true; PlaceColumn(); UpdateHead() end)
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
            -- EllesmereUI draws the menu, so its button there, whatever our own windows look like.
            if W.EUIThere() and W.skin.Button then pcall(W.skin.Button, b) end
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
