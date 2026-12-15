-- Home page: the window's first page. A greeting, the account's total time
-- played (Time Played module) and a shortcut tile for each module, in the
-- sidebar's groups. Tiles are laid out in as many columns as fit.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW

local H = {}
CF.Home = H

local TILE_H, TILE_GAP, MIN_TILE_W = 46, 8, 170
local GROUP_HEAD = 20

local function Status(m)
    if m.blockedByLegacy then return C(YELLOW, "paused") end
    if m.pausedForNaowh then return C(YELLOW, "NaowhForever") end
    local wanted = CF.db.modules[m.key] ~= false
    if wanted ~= (m.running and true or false) then return C(YELLOW, "reload") end
    if m.running then return C(GREEN, "on") end
    return C(GREY, "off")
end

local function MakeTile(parent, key)
    local m = CF.modules[key]
    local t = CreateFrame("Button", nil, parent, "BackdropTemplate")
    t:SetHeight(TILE_H)
    W.Flat(t, 0.11, 0.11, 0.11, 1, 0.22, 0.22, 0.22, 1)
    local bar = W.AccentTexture(t)
    bar:SetWidth(2)
    bar:SetPoint("TOPLEFT", 1, -1)
    bar:SetPoint("BOTTOMLEFT", 1, 1)
    t.title = W.Text(t, 13, 1, 1, 1)
    t.title:SetPoint("TOPLEFT", 12, -8)
    t.title:SetText(m.title)
    t.status = W.Text(t, 11)
    t.status:SetPoint("TOPRIGHT", -10, -9)
    t.status:SetJustifyH("RIGHT")
    t.desc = W.Text(t, 11, 0.55, 0.55, 0.55)
    t.desc:SetPoint("TOPLEFT", 12, -26)
    t.desc:SetPoint("TOPRIGHT", -10, -26)
    t.desc:SetText(m.description or "")
    local hl = t:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    t:SetScript("OnClick", function() CF.ShowSection(key) end)
    t:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(m.title, 1, 1, 1)
        GameTooltip:AddLine(m.description or "", 0.8, 0.8, 0.8, true)
        if m.slash then GameTooltip:AddLine("/cf " .. key .. " help for its commands", 0.55, 0.55, 0.55) end
        GameTooltip:Show()
    end)
    t:SetScript("OnLeave", GameTooltip_Hide)
    t.key = key
    return t
end

-- Places the group headings and tiles for the page's current width.
local function Layout(p)
    local w = p.grid:GetWidth()
    if not w or w <= 0 then return end
    local cols = math.max(1, math.min(4, math.floor((w + TILE_GAP) / (MIN_TILE_W + TILE_GAP))))
    local tw = math.floor((w - TILE_GAP * (cols - 1)) / cols)
    local y = 0
    for _, g in ipairs(p.groups) do
        g.head:ClearAllPoints()
        g.head:SetPoint("TOPLEFT", p.grid, "TOPLEFT", 0, -y)
        y = y + GROUP_HEAD
        for i, t in ipairs(g.tiles) do
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            t:ClearAllPoints()
            t:SetWidth(tw)
            t:SetPoint("TOPLEFT", p.grid, "TOPLEFT", col * (tw + TILE_GAP), -(y + row * (TILE_H + TILE_GAP)))
        end
        y = y + math.ceil(#g.tiles / cols) * (TILE_H + TILE_GAP) + 6
    end
end

function H.Build(p)
    local name = UnitName("player")
    if issecretvalue and issecretvalue(name) then name = nil end
    p.hello = W.Text(p, 16, 1, 1, 1)
    p.hello:SetPoint("TOPLEFT", 0, 0)
    p.hello:SetText(name and ("Welcome back, " .. name) or "Welcome back")
    p.sub = W.Text(p, 12, 0.6, 0.6, 0.6)
    W.Span(p.sub, p, 0, 24, nil, 10)
    p.sub:SetText("Type in the search box on the left to find any page or setting.")

    -- Time played card
    local card = CreateFrame("Button", nil, p, "BackdropTemplate")
    card:SetPoint("TOPLEFT", 0, -48)
    card:SetPoint("TOPRIGHT", 0, -48)
    card:SetHeight(76)
    W.Flat(card, 0.11, 0.11, 0.11, 1, 0.22, 0.22, 0.22, 1)
    local hl = card:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.03)
    card.label = W.AccentText(card, 11)
    card.label:SetPoint("TOPLEFT", 14, -10)
    card.label:SetText("TOTAL TIME PLAYED")
    card.value = W.Text(card, 22, 1, 1, 1)
    card.value:SetPoint("TOPLEFT", 14, -25)
    card.sub = W.Text(card, 11, 0.6, 0.6, 0.6)
    card.sub:SetPoint("TOPLEFT", 14, -54)
    card.sub:SetPoint("TOPRIGHT", -130, -54)
    card.open = W.Button(card, "Characters", 100, 22, function() CF.Open("played") end)
    card.open:SetPoint("RIGHT", -14, 0)
    card:SetScript("OnClick", function() CF.Open("played") end)
    card:SetScript("OnEnter", function(self)
        local P = CF.modules.played
        if not (P and P.running) then return end
        local _, _, _, realms = P.Total()
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Time played by ruleset", 1, 1, 1)
        local list = {}
        for realm, sec in pairs(realms) do list[#list + 1] = { realm, sec } end
        table.sort(list, function(a, b) return a[2] > b[2] end)
        for _, e in ipairs(list) do
            GameTooltip:AddDoubleLine(e[1], P.Format(e[2]), 0.8, 0.8, 0.8, 1, 1, 1)
        end
        GameTooltip:AddLine("Click to see or edit each character.", 0.55, 0.55, 0.55)
        GameTooltip:Show()
    end)
    card:SetScript("OnLeave", GameTooltip_Hide)
    p.card = card

    -- Shortcuts, in the sidebar's groups
    p.grid = CreateFrame("Frame", nil, p)
    p.grid:SetPoint("TOPLEFT", 0, -140)
    p.grid:SetPoint("BOTTOMRIGHT", 0, 0)
    p.groups, p.tiles = {}, {}
    local byTitle = {}
    for _, e in ipairs(CF.NavModules()) do
        local g = byTitle[e.group or ""]
        if not g then
            g = { head = W.Header(p.grid, e.group or "Modules"), tiles = {} }
            byTitle[e.group or ""] = g
            p.groups[#p.groups + 1] = g
        end
        local t = MakeTile(p.grid, e.key)
        g.tiles[#g.tiles + 1] = t
        p.tiles[#p.tiles + 1] = t
    end
    p.grid:SetScript("OnSizeChanged", function() Layout(p) end)
    Layout(p)
end

function H.Refresh(p)
    local P = CF.modules.played
    local card = p.card
    if P and P.running then
        local sum, n, nRealms = P.Total()
        local mine = P.PlayerKey() and P.db.chars[P.PlayerKey()]
        card.value:SetText(n > 0 and P.Format(sum) or "-")
        local text = ("across %d character%s on %d ruleset%s"):format(n, n == 1 and "" or "s",
            nRealms, nRealms == 1 and "" or "s")
        if mine then text = text .. C(GREY, "  ·  this character " .. P.Format(P.TimeOf(P.PlayerKey(), mine), true)) end
        if n == 0 then text = "Waiting for this character's /played..." end
        local pending = #P.Pending()
        if pending > 0 then
            text = text .. C(YELLOW, ("  ·  %d not read yet, log into %s once"):format(pending,
                pending == 1 and "it" or "each"))
        end
        card.sub:SetText(text)
        card.open:Show()
    else
        card.value:SetText("-")
        card.sub:SetText("The Time Played module is off. Turn it on under General, then reload.")
        card.open:Hide()
    end
    for _, t in ipairs(p.tiles) do t.status:SetText(Status(CF.modules[t.key])) end
end
