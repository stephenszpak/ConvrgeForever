-- Gold module: movable widget + window pages (Session, Daily, Zones, History, Settings).

local _, CF = ...
local W = CF.W
local M = CF.modules.gold
local C, GREEN, RED, GREY = W.C, W.GREEN, W.RED, W.GREY
local Money = M.Money

local function SourceLabel(key)
    for _, s in ipairs(M.SOURCES) do if s.key == key then return s.label end end
    return key
end

local function ClassName(s)
    local name = (s.char or "?"):match("^[^-]+") or s.char or "?"
    local c = s.class and C_ClassColor and C_ClassColor.GetClassColor(s.class)
    return c and c:WrapTextInColorCode(name) or name
end

local function KeyName(key)
    local c = M.DB().chars[key]
    local name = M.CharName(key)
    local cc = c and c.class and C_ClassColor and C_ClassColor.GetClassColor(c.class)
    return cc and cc:WrapTextInColorCode(name) or name
end

-- Earnings used for per-hour numbers: net gold, plus item value if enabled
local function Earned(gold, value)
    return gold + ((M.DB().countItemValue and value) or 0)
end

local function PerHourText(copper, sec)
    local ph = M.PerHour(copper, sec)
    return ph and (Money(ph) .. C(GREY, "/hr")) or C(GREY, "-")
end

---------------------------------------------------------------------------
-- Widget
---------------------------------------------------------------------------
local widget

function M.CreateWidget()
    if widget then return end
    local db = M.DB()
    local f = CreateFrame("Frame", "ConvrgeGoldWidget", UIParent, "BackdropTemplate")
    f:SetSize(180, 40)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    W.Flat(f, 0.04, 0.04, 0.04, 0.75, 0.2, 0.2, 0.2, 1)
    local edge = W.AccentTexture(f)
    edge:SetWidth(2)
    edge:SetPoint("TOPLEFT", 1, -1)
    edge:SetPoint("BOTTOMLEFT", 1, 1)

    f.line1 = W.Text(f, 13, 1, 1, 1)
    f.line1:SetPoint("TOPLEFT", 10, -6)
    f.line2 = W.Text(f, 11, 0.6, 0.6, 0.6)
    f.line2:SetPoint("TOPLEFT", f.line1, "BOTTOMLEFT", 0, -3)
    f.line3 = W.Text(f, 11, 0.6, 0.6, 0.6)

    local pos = db.widget.pos
    if pos then f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else f:SetPoint("TOP", UIParent, "TOP", 320, -24) end

    f:SetScript("OnDragStart", function(self)
        if db.widget.locked then return end
        self.dragging = true
        self:StartMoving()
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        db.widget.pos = { p, rp, x, y }
    end)
    f:SetScript("OnMouseUp", function(self, button)
        if self.dragging then self.dragging = false return end
        if button == "LeftButton" or button == "RightButton" then CF.Open("gold") end
    end)
    f:SetScript("OnEnter", function(self)
        local s = M.Session()
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Gold this session")
        GameTooltip:AddDoubleLine("Net", Money(M.Net(s), true), 0.8, 0.8, 0.8, 1, 1, 1)
        GameTooltip:AddDoubleLine("Time", M.Duration(s.active), 0.8, 0.8, 0.8, 1, 1, 1)
        GameTooltip:AddDoubleLine("Item value looted", Money(s.lootValue or 0), 0.8, 0.8, 0.8, 1, 1, 1)
        local today = M.DayTotals(M.DayKey(), "all")
        local net = today.net
        GameTooltip:AddDoubleLine("Today, all characters", (net > 0 and C(GREEN, "+") or net < 0 and C(RED, "-") or "")
            .. Money(math.abs(net)), 0.8, 0.8, 0.8, 1, 1, 1)
        GameTooltip:AddLine(" ")
        for _, src in ipairs(M.SOURCES) do
            local inc, exp = s.income[src.key] or 0, s.expense[src.key] or 0
            if inc > 0 or exp > 0 then
                local txt = (inc > 0 and C(GREEN, "+") .. Money(inc) or "") .. (inc > 0 and exp > 0 and "   " or "")
                    .. (exp > 0 and C(RED, "-") .. Money(exp) or "")
                GameTooltip:AddDoubleLine(src.label, txt, 0.8, 0.8, 0.8, 1, 1, 1)
            end
        end
        local side = M.SideSel()
        if side then
            local total, chars = M.Wealth(side)
            local faction, realm = M.PlayerSide()
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine(faction .. " on " .. realm, Money(total), 1, 0.82, 0, 1, 1, 1)
            for i, c in ipairs(chars) do
                if i > 12 then
                    GameTooltip:AddLine((#chars - 12) .. " more...", 0.6, 0.6, 0.6)
                    break
                end
                GameTooltip:AddDoubleLine(KeyName(c.key), Money(c.money or 0), 1, 1, 1, 1, 1, 1)
            end
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(db.widget.locked and "Click: open details" or "Click: open details   Drag: move", 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", GameTooltip_Hide)

    widget = f
    M.UpdateWidget()
end

function M.UpdateWidget()
    if not widget then return end
    local db = M.DB()
    if not db.widget.show then widget:Hide() return end
    widget:Show()

    local s = M.Session()
    local net = M.Net(s)
    local ph = M.PerHour(Earned(net, s.lootValue or 0), s.active)
    widget.line1:SetText(M.Coins(net, true) .. (ph and C(GREY, "   " .. Money(ph) .. "/hr") or ""))

    local h, w, last = 26, widget.line1:GetStringWidth(), widget.line1
    if db.widget.showZone then
        local zone = M.CurrentZoneName()
        local z = s.zones[zone]
        local zph = z and M.PerHour(Earned(z.gold, z.value), z.time)
        widget.line2:SetText(zone .. (zph and ("  " .. Money(zph) .. "/hr") or ""))
        widget.line2:Show()
        h, w, last = h + 16, math.max(w, widget.line2:GetStringWidth()), widget.line2
    else
        widget.line2:Hide()
    end
    local side = db.widget.showTotal and M.SideSel()
    if side then
        local faction = M.PlayerSide()
        widget.line3:ClearAllPoints()
        widget.line3:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, -3)
        widget.line3:SetText(faction .. " total  " .. M.Coins((M.Wealth(side))))
        widget.line3:Show()
        h, w = h + 16, math.max(w, widget.line3:GetStringWidth())
    else
        widget.line3:Hide()
    end
    widget:SetHeight(h)
    widget:SetWidth(w + 22)
end

function M.ResetWidgetPos()
    M.DB().widget.pos = nil
    if widget then
        widget:ClearAllPoints()
        widget:SetPoint("TOP", UIParent, "TOP", 320, -24)
    end
end

---------------------------------------------------------------------------
-- Page: Session
---------------------------------------------------------------------------
local SRC_COLS = { { 220 }, { 130, "RIGHT" }, { 130, "RIGHT" } }

local function BuildSession(p)
    p.tiles = {}
    for i, n in ipairs({ "Net gold", "Per hour", "Time played", "Item value looted" }) do
        local t = CreateFrame("Frame", nil, p, "BackdropTemplate")
        t:SetSize(128, 58)
        t:SetPoint("TOPLEFT", (i - 1) * 137, 0)
        W.Flat(t, 1, 1, 1, 0.03, 1, 1, 1, 0.08)
        t.value = W.Text(t, 16, 1, 1, 1)
        t.value:SetPoint("TOP", 0, -12)
        t.value:SetJustifyH("CENTER")
        t.label = W.Text(t, 11, 0.55, 0.55, 0.55)
        t.label:SetPoint("BOTTOM", 0, 8)
        t.label:SetJustifyH("CENTER")
        t.label:SetText(n)
        p.tiles[i] = t
    end
    W.StretchTiles(p, p.tiles)

    W.Header(p, "By source"):SetPoint("TOPLEFT", 0, -72)
    local hdr = W.ListHeader(p, SRC_COLS, { "Source", "Earned", "Spent" })
    hdr:SetPoint("TOPLEFT", 0, -92)
    hdr:SetPoint("TOPRIGHT", 0, -92)
    p.list = W.List(p, SRC_COLS, 20, 8)
    p.list:SetPoint("TOPLEFT", 0, -112)
    p.list:SetPoint("BOTTOMRIGHT", 0, 34)

    p.started = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.started:SetPoint("BOTTOMLEFT", 0, 4)
    p.started:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -130, 4)
    local reset = W.Button(p, "Reset session", 120, 24, function()
        M.ResetSession()
        M.UpdateWidget()
        CF.RefreshCurrent()
    end)
    reset:SetPoint("BOTTOMRIGHT", 0, 0)
    W.Tooltip(reset, "Saves this session to History and starts a new one.")
end

local function RefreshSession(p)
    local s = M.Session()
    local net = M.Net(s)
    p.tiles[1].value:SetText(Money(net, true))
    local ph = M.PerHour(Earned(net, s.lootValue or 0), s.active)
    p.tiles[2].value:SetText(ph and Money(ph) or "-")
    p.tiles[3].value:SetText(M.Duration(s.active))
    p.tiles[4].value:SetText(Money(s.lootValue or 0))

    local rows = {}
    for _, src in ipairs(M.SOURCES) do
        local inc, exp = s.income[src.key] or 0, s.expense[src.key] or 0
        if inc > 0 or exp > 0 then
            rows[#rows + 1] = { cols = { src.label, inc > 0 and Money(inc) or C(GREY, "-"), exp > 0 and Money(exp) or C(GREY, "-") } }
        end
    end
    p.list:SetData(rows, "No gold in or out yet this session.")
    p.started:SetText("Started " .. date("%b %d, %H:%M", s.start)
        .. "   ·   per hour " .. (M.DB().countItemValue and "includes item vendor value" or "is gold only"))
end

---------------------------------------------------------------------------
-- Page: Daily (net gold per day, across characters)
---------------------------------------------------------------------------
local RANGES = { { 7, "7 days" }, { 30, "30 days" }, { 90, "90 days" }, { 0, "All" } }
local VIEWS = { { "day", "Days" }, { "char", "Alts" } }
local DAY_COLS = { { 120 }, { 95, "RIGHT" }, { 95, "RIGHT" }, { 95, "RIGHT" }, { 65, "RIGHT" } }
local CHAR_COLS = { { 140 }, { 105, "RIGHT" }, { 95, "RIGHT" }, { 85, "RIGHT" }, { 65, "RIGHT" } }
local BAR_UP, BAR_DOWN = { 0.40, 0.80, 0.40 }, { 0.90, 0.35, 0.30 }

local function Rulesets()
    local seen, list = {}, {}
    for _, c in ipairs(M.Characters()) do
        local r = M.CharRealm(c.key)
        if r ~= "" and not seen[r] then seen[r] = true; list[#list + 1] = r end
    end
    table.sort(list)
    return list
end

-- Name, with the ruleset after it when you play on more than one.
local function CharLabel(key)
    if #Rulesets() > 1 then return KeyName(key) .. C(GREY, " · " .. M.CharRealm(key)) end
    return KeyName(key)
end

local function SelLabel(sel)
    if not sel or sel == "all" then return "All characters" end
    local realm = sel:match("^realm:(.+)$")
    if realm then return "All on " .. realm end
    local faction, sideRealm = sel:match("^side:(%a+):(.+)$")
    if faction then return faction .. " on " .. sideRealm end
    return KeyName(sel)
end

-- Money doesn't nest inside another color (its coin letters reset it), so only the sign is colored.
local function Signed(c)
    if c > 0 then return C(GREEN, "+") .. Money(c) end
    if c < 0 then return C(RED, "-") .. Money(-c) end
    return C(GREY, "0")
end

local function DayLabel(key)
    if key == M.DayKey() then return "Today" end
    if key == M.DayKey(M.DayNoon(1)) then return "Yesterday" end
    local y, m, d = key:match("^(%d+)-(%d+)-(%d+)$")
    if not y then return key end
    return date("%a %b %d", time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 }))
end

local function SourceLines(tt, t)
    for _, src in ipairs(M.SOURCES) do
        local inc, exp = t.inc[src.key] or 0, t.exp[src.key] or 0
        if inc > 0 or exp > 0 then
            local txt = (inc > 0 and C(GREEN, "+") .. Money(inc) or "") .. (inc > 0 and exp > 0 and "   " or "")
                .. (exp > 0 and C(RED, "-") .. Money(exp) or "")
            tt:AddDoubleLine(src.label, txt, 0.8, 0.8, 0.8, 1, 1, 1)
        end
    end
end

local function DayTooltip(tt, key, t)
    tt:AddLine(DayLabel(key) .. (DayLabel(key) ~= key and C(GREY, "  " .. key) or ""))
    if not t.any then
        tt:AddLine("Nothing recorded.", 0.6, 0.6, 0.6)
        return
    end
    tt:AddDoubleLine("Net", Signed(t.net), 0.8, 0.8, 0.8, 1, 1, 1)
    tt:AddDoubleLine("Played", M.Duration(t.active), 0.8, 0.8, 0.8, 1, 1, 1)
    local ph = M.PerHour(Earned(t.net, t.value), t.active)
    if ph then tt:AddDoubleLine("Per hour played", Money(ph), 0.8, 0.8, 0.8, 1, 1, 1) end
    if t.value > 0 then tt:AddDoubleLine("Item value looted", Money(t.value), 0.8, 0.8, 0.8, 1, 1, 1) end
    tt:AddLine(" ")
    SourceLines(tt, t)
    local chars = {}
    for charKey, c in pairs(t.byChar) do chars[#chars + 1] = { key = charKey, net = c.net, active = c.active } end
    if #chars > 1 then
        table.sort(chars, function(a, b) return a.net > b.net end)
        tt:AddLine(" ")
        for _, c in ipairs(chars) do
            tt:AddDoubleLine(CharLabel(c.key), Signed(c.net) .. C(GREY, "  " .. M.Duration(c.active)), 1, 1, 1, 1, 1, 1)
        end
    end
end

-- Character menu under the picker button.
local function BuildPicker(p)
    local db = M.DB()
    local btn = W.Button(p, "", 190, 22, nil)
    btn.text:ClearAllPoints()
    btn.text:SetPoint("LEFT", 8, 0)
    btn.text:SetPoint("RIGHT", -18, 0)
    local arrow = W.Text(btn, 11, 0.6, 0.6, 0.6)
    arrow:SetPoint("RIGHT", -7, 0)
    arrow:SetText("v")

    local menu = CreateFrame("Frame", nil, p, "BackdropTemplate")
    menu:SetFrameStrata("DIALOG")
    menu:SetWidth(280)
    menu:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    W.Flat(menu, 0.06, 0.06, 0.06, 0.98, 0.3, 0.3, 0.3, 1)
    menu:EnableMouse(true)
    menu:Hide()
    local list = W.List(menu, { { 160 }, { 90, "RIGHT" } }, 20, 12)
    list:SetPoint("TOPLEFT", 4, -4)
    list:SetPoint("BOTTOMRIGHT", -4, 4)

    local function Pick(sel)
        db.filter.char = sel
        menu:Hide()
        p.force = true
        CF.RefreshCurrent()
    end

    function menu.Fill()
        local rows = {}
        local function add(sel, label, right)
            rows[#rows + 1] = { cols = { label, right or "" }, mark = (db.filter.char == sel),
                onClick = function() Pick(sel) end }
        end
        local chars = M.Characters()
        local total = 0
        for _, c in ipairs(chars) do total = total + (c.money or 0) end
        add("all", "All characters", Money(total))
        local realms = Rulesets()
        for _, r in ipairs(realms) do
            if #realms > 1 then add("realm:" .. r, "All on " .. r, Money((M.Wealth("realm:" .. r)))) end
            -- One entry per faction played on this ruleset (only when there's more than one
            -- faction or ruleset; otherwise it would equal "All characters").
            local factions = {}
            for _, c in ipairs(chars) do
                if c.faction and M.CharRealm(c.key) == r then factions[c.faction] = true end
            end
            local n = 0
            for _ in pairs(factions) do n = n + 1 end
            for _, faction in ipairs({ "Alliance", "Horde" }) do
                if factions[faction] and (n > 1 or #realms > 1) then
                    local sel = "side:" .. faction .. ":" .. r
                    add(sel, faction .. " on " .. r, Money((M.Wealth(sel))))
                end
            end
        end
        for _, c in ipairs(chars) do add(c.key, CharLabel(c.key), c.money and Money(c.money) or C(GREY, "-")) end
        menu:SetHeight(math.min(#rows, 14) * 20 + 8)
        list:SetData(rows)
    end

    btn:SetScript("OnClick", function()
        if menu:IsShown() then menu:Hide() else menu.Fill(); menu:Show(); W.ApplySkin() end
    end)
    p:HookScript("OnHide", function() menu:Hide() end)
    btn.Refresh = function() btn.text:SetText(SelLabel(db.filter.char)) end
    return btn
end

-- Bar chart of net gold per day. chart:SetData({ { key, totals }, ... }) oldest first.
local function BuildChart(p)
    local f = CreateFrame("Frame", nil, p, "BackdropTemplate")
    W.Flat(f, 1, 1, 1, 0.02, 1, 1, 1, 0.06)
    local zero = f:CreateTexture(nil, "ARTWORK")
    zero:SetColorTexture(1, 1, 1, 0.25)
    zero:SetHeight(1)
    f.bars = {}
    local PAD = 5

    local function Bar(i)
        local b = f.bars[i]
        if b then return b end
        b = CreateFrame("Button", nil, f)
        b.fill = b:CreateTexture(nil, "ARTWORK")
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.07)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            DayTooltip(GameTooltip, self.day[1], self.day[2])
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", GameTooltip_Hide)
        f.bars[i] = b
        return b
    end

    function f.Draw()
        local data = f.data or {}
        local w, h = f:GetWidth() - PAD * 2, f:GetHeight() - PAD * 2
        if not w or w <= 0 or h <= 0 then return end
        local first = math.max(1, #data - math.floor(w / 3) + 1)   -- at least 3px a bar
        local n = #data - first + 1
        local hi, lo = 0, 0
        for i = first, #data do
            local net = data[i][2].net
            if net > hi then hi = net end
            if net < lo then lo = net end
        end
        local span = hi - lo
        if span <= 0 then span, hi = 1, 1 end
        local zeroY = h * (-lo) / span
        zero:ClearAllPoints()
        zero:SetPoint("BOTTOMLEFT", PAD, PAD + zeroY)
        zero:SetPoint("BOTTOMRIGHT", -PAD, PAD + zeroY)
        local bw = n > 0 and w / n or w
        local gap = bw >= 5 and 1 or 0
        for i = 1, n do
            local d = data[first + i - 1]
            local b = Bar(i)
            b.day = d
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", PAD + (i - 1) * bw, PAD)
            b:SetSize(bw, h)
            local net = d[2].net
            local bh = math.abs(net) / span * h
            b.fill:ClearAllPoints()
            if net ~= 0 then
                bh = math.max(1, bh)
                local col = net > 0 and BAR_UP or BAR_DOWN
                local a = (d[1] == M.DayKey()) and 1 or 0.75
                b.fill:SetColorTexture(col[1], col[2], col[3], a)
                b.fill:SetSize(math.max(1, bw - gap), bh)
                if net > 0 then
                    b.fill:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, zeroY)
                else
                    b.fill:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, zeroY)
                end
                b.fill:Show()
            else
                b.fill:Hide()
            end
            b:Show()
        end
        for i = n + 1, #f.bars do f.bars[i]:Hide() end
    end

    function f:SetData(data) f.data = data; f.Draw() end
    f:SetScript("OnSizeChanged", f.Draw)
    return f
end

local function BuildDaily(p)
    local db = M.DB()
    local function changed() p.force = true; CF.RefreshCurrent() end
    p:HookScript("OnShow", function() p.force = true end)   -- settings may have changed meanwhile

    p.picker = BuildPicker(p)
    p.picker:SetPoint("TOPLEFT", 0, 0)
    W.Tooltip(p.picker, "Which characters to count: all of them, one ruleset, or a single character.")
    p.range = W.Choice(p, "Range", RANGES, function() return db.filter.range end,
        function(v) db.filter.range = v end, changed)
    p.range:SetPoint("LEFT", p.picker, "RIGHT", 14, 0)

    p.tiles = {}
    for i, n in ipairs({ "Net gold", "Per day", "Best day", "Gold now" }) do
        local t = CreateFrame("Frame", nil, p, "BackdropTemplate")
        t:SetSize(128, 54)
        W.Flat(t, 1, 1, 1, 0.03, 1, 1, 1, 0.08)
        t.value = W.Text(t, 15, 1, 1, 1)
        t.value:SetPoint("TOPLEFT", 4, -10)
        t.value:SetPoint("TOPRIGHT", -4, -10)
        t.value:SetJustifyH("CENTER")
        t.label = W.Text(t, 11, 0.55, 0.55, 0.55)
        t.label:SetPoint("BOTTOMLEFT", 4, 8)
        t.label:SetPoint("BOTTOMRIGHT", -4, 8)
        t.label:SetJustifyH("CENTER")
        t.label:SetText(n)
        p.tiles[i] = t
    end
    -- Tiles sit in their own row frame so W.StretchTiles can lay them out from its top.
    local row = CreateFrame("Frame", nil, p)
    row:SetPoint("TOPLEFT", 0, -32)
    row:SetPoint("TOPRIGHT", 0, -32)
    row:SetHeight(54)
    for _, t in ipairs(p.tiles) do t:SetParent(row) end
    W.StretchTiles(row, p.tiles)
    W.Tooltip(p.tiles[2], "Net gold divided by the days in the range, including days you didn't play.")
    W.Tooltip(p.tiles[4], "What the selected characters hold right now (as of each one's last login).")

    p.chart = BuildChart(p)
    p.chart:SetPoint("TOPLEFT", 0, -96)
    p.chart:SetPoint("TOPRIGHT", 0, -96)
    p.chart:SetHeight(96)

    p.view = W.Choice(p, "List", VIEWS, function() return db.filter.view end,
        function(v) db.filter.view = v end, changed)
    p.view:SetPoint("TOPLEFT", 0, -202)
    p.hint = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.hint:SetPoint("LEFT", p.view, "LEFT", 200, 0)
    p.hint:SetPoint("RIGHT", p, "RIGHT", -10, 0)

    p.dayHdr = W.ListHeader(p, DAY_COLS, { "Day", "Earned", "Spent", "Net", "Played" })
    p.charHdr = W.ListHeader(p, CHAR_COLS, { "Character", "Gold now", "Net", "Per day", "Played" })
    for _, hdr in ipairs({ p.dayHdr, p.charHdr }) do
        hdr:SetPoint("TOPLEFT", 0, -230)
        hdr:SetPoint("TOPRIGHT", 0, -230)
    end
    p.dayList = W.List(p, DAY_COLS, 20, 8)
    p.charList = W.List(p, CHAR_COLS, 20, 8)
    for _, list in ipairs({ p.dayList, p.charList }) do
        list:SetPoint("TOPLEFT", 0, -250)
        list:SetPoint("BOTTOMRIGHT", 0, 0)
    end
end

local function RefreshDaily(p)
    -- Live page: the totals are summed again at most every few seconds.
    if not p.force and p.last and GetTime() - p.last < 5 then return end
    p.force, p.last = nil, GetTime()

    local db = M.DB()
    local sel = db.filter.char
    if not M.IsGroupSel(sel) and not db.chars[sel] then sel = "all"; db.filter.char = sel end
    p.picker.Refresh()
    p.range.Refresh()
    p.view.Refresh()

    local keys = M.RangeDays(db.filter.range)
    local data, all = {}, M.NewTotals()
    local best
    local dayRows = {}
    for _, key in ipairs(keys) do
        local t = M.DayTotals(key, sel)
        data[#data + 1] = { key, t }
        M.DayTotals(key, sel, all)
        if t.any then
            if not best or t.net > best[2].net then best = { key, t } end
            dayRows[#dayRows + 1] = {
                cols = { DayLabel(key), t.earned > 0 and Money(t.earned) or C(GREY, "-"),
                    t.spent > 0 and Money(t.spent) or C(GREY, "-"), Signed(t.net), M.Duration(t.active) },
                mark = (key == M.DayKey()),
                tip = function(tt) DayTooltip(tt, key, t) end,
            }
        end
    end
    -- Newest first
    for i = 1, math.floor(#dayRows / 2) do dayRows[i], dayRows[#dayRows + 1 - i] = dayRows[#dayRows + 1 - i], dayRows[i] end

    local wealth = M.Wealth(sel)
    local nDays = math.max(1, #keys)
    p.tiles[1].value:SetText(Signed(all.net))
    p.tiles[1].label:SetText("Net, " .. (db.filter.range > 0 and ("last " .. db.filter.range .. " days") or (nDays .. " days")))
    p.tiles[2].value:SetText(all.any and Signed(math.floor(all.net / nDays)) or C(GREY, "-"))
    p.tiles[3].value:SetText(best and Signed(best[2].net) or C(GREY, "-"))
    p.tiles[3].label:SetText(best and ("Best day: " .. DayLabel(best[1])) or "Best day")
    p.tiles[4].value:SetText(Money(wealth))
    p.chart:SetData(data)

    local byChar = db.filter.view == "char"
    p.dayHdr:SetShown(not byChar)
    p.dayList:SetShown(not byChar)
    p.charHdr:SetShown(byChar)
    p.charList:SetShown(byChar)

    if not byChar then
        p.hint:SetText("Hover a day or a bar for the breakdown.")
        p.dayList:SetData(dayRows, "No gold recorded for these characters in this range yet.")
        return
    end

    p.hint:SetText("Click an alt to see only its days.")
    local rows = {}
    local listed = {}
    local function addChar(key, money, seen)
        if listed[key] or not M.CharMatches(key, sel) then return end
        listed[key] = true
        local c = all.byChar[key] or { net = 0, active = 0 }
        rows[#rows + 1] = {
            cols = { CharLabel(key), money and Money(money) or C(GREY, "-"), Signed(c.net),
                (c.net ~= 0) and Signed(math.floor(c.net / nDays)) or C(GREY, "-"),
                c.active > 0 and M.Duration(c.active) or C(GREY, "-") },
            mark = (key == M.PlayerKey()),
            net = c.net, money = money or 0,
            onClick = function()
                if IsShiftKeyDown() then
                    if key ~= M.PlayerKey() then M.ForgetCharacter(key) end
                else
                    db.filter.char = key
                    db.filter.view = "day"
                end
                p.force = true
                CF.RefreshCurrent()
            end,
            tip = function(tt)
                tt:AddLine(CharLabel(key))
                if money then tt:AddDoubleLine("Gold now", Money(money), 0.8, 0.8, 0.8, 1, 1, 1) end
                if seen then tt:AddDoubleLine("Last seen", date("%b %d, %H:%M", seen), 0.8, 0.8, 0.8, 1, 1, 1) end
                tt:AddDoubleLine("Net in range", Signed(c.net), 0.8, 0.8, 0.8, 1, 1, 1)
                tt:AddDoubleLine("Played in range", M.Duration(c.active), 0.8, 0.8, 0.8, 1, 1, 1)
                local ph = M.PerHour(c.net, c.active)
                if ph then tt:AddDoubleLine("Net per hour played", Money(ph), 0.8, 0.8, 0.8, 1, 1, 1) end
                tt:AddLine(" ")
                tt:AddLine("Click: show only this character's days", 0.5, 0.5, 0.5)
                if key ~= M.PlayerKey() then
                    tt:AddLine("Shift-click: forget its gold (a deleted alt)", 0.5, 0.5, 0.5)
                end
            end,
        }
    end
    for _, c in ipairs(M.Characters()) do addChar(c.key, c.money, c.seen) end
    for key in pairs(all.byChar) do addChar(key) end
    table.sort(rows, function(a, b)
        if a.net ~= b.net then return a.net > b.net end
        return a.money > b.money
    end)
    p.charList:SetData(rows, "No characters recorded yet. Each one is added when it logs in.")
end

---------------------------------------------------------------------------
-- Page: Zones
---------------------------------------------------------------------------
local ZONE_COLS = { { 160 }, { 55, "RIGHT" }, { 90, "RIGHT" }, { 90, "RIGHT" }, { 90, "RIGHT" } }

local function BuildZones(p)
    local db = M.DB()
    local choice = W.Choice(p, "Show", { { "session", "Session" }, { "all", "All time" } },
        function() return db.zoneScope end, function(v) db.zoneScope = v end, function() CF.RefreshCurrent() end)
    choice:SetPoint("TOPLEFT", 0, 0)
    p.choice = choice
    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 28, nil, 10)
    p.note:SetText("Gold counts mobs, chests, lockboxes and quests in that zone. Item value is what your drops "
        .. "sell to a vendor for. Best per hour first; under a minute shows -.")

    -- The header follows the note down when it wraps onto more lines.
    local hdr = W.ListHeader(p, ZONE_COLS, { "Zone", "Time", "Gold", "Item value", "Per hour" })
    hdr:SetPoint("TOPLEFT", p.note, "BOTTOMLEFT", 0, -8)
    hdr:SetPoint("TOPRIGHT", p.note, "BOTTOMRIGHT", 10, -8)
    p.list = W.List(p, ZONE_COLS, 20, 12)
    p.list:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 0, -2)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
end

local function RefreshZones(p)
    local db = M.DB()
    p.choice.Refresh()
    local source = (db.zoneScope == "all") and db.zones or M.Session().zones
    local here = M.CurrentZoneName()
    local rows = {}
    for zone, z in pairs(source) do
        if z.time > 0 or z.gold > 0 or z.value > 0 then
            local ph = M.PerHour(Earned(z.gold, z.value), z.time)
            rows[#rows + 1] = {
                cols = { zone, M.Duration(z.time), Money(z.gold), Money(z.value), ph and Money(ph) or C(GREY, "-") },
                mark = (zone == here), ph = ph or -1, t = z.time,
            }
        end
    end
    table.sort(rows, function(a, b)
        if a.ph ~= b.ph then return a.ph > b.ph end
        return a.t > b.t
    end)
    p.list:SetData(rows, "No zone data yet: go farm!")
end

---------------------------------------------------------------------------
-- Page: History
---------------------------------------------------------------------------
local HIST_COLS = { { 100 }, { 120 }, { 60, "RIGHT" }, { 100, "RIGHT" }, { 100, "RIGHT" } }

local function BuildHistory(p)
    p.picker = BuildPicker(p)
    p.picker:SetPoint("TOPLEFT", 0, 0)
    W.Tooltip(p.picker, "Show the sessions of all characters, one ruleset, or a single character.")
    local hdr = W.ListHeader(p, HIST_COLS, { "Date", "Character", "Time", "Net", "Per hour" })
    hdr:SetPoint("TOPLEFT", 0, -30)
    hdr:SetPoint("TOPRIGHT", 0, -30)
    -- The list takes the height left over after the detail lines and the buttons.
    p.list = W.List(p, HIST_COLS, 20, 8)
    p.list:SetPoint("TOPLEFT", 0, -50)
    p.list:SetPoint("BOTTOMRIGHT", 0, 104)

    p.detail = W.Text(p, 12, 0.8, 0.8, 0.8)
    p.detail:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 0, -10)
    p.detail:SetPoint("TOPRIGHT", p.list, "BOTTOMRIGHT", -10, -10)
    p.detail:SetWordWrap(true)
    p.detail:SetJustifyV("TOP")

    p.resetAll = W.Button(p, "Reset all", 140, 24, function(self)
        if p.confirmUntil and GetTime() < p.confirmUntil then
            p.confirmUntil = nil
            p.selected = nil
            M.ResetAll()
            M.UpdateWidget()
            CF.RefreshCurrent()
        else
            p.confirmUntil = GetTime() + 4
            self.text:SetText("Click again to confirm")
            C_Timer.After(4, function() self.text:SetText("Reset all") end)
        end
    end)
    p.resetAll:SetPoint("BOTTOMRIGHT", 0, 0)
    W.Tooltip(p.resetAll, "Deletes every saved session, all-time zone stats and the daily totals.")
    p.count = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.count:SetPoint("BOTTOMLEFT", 0, 4)
end

local function Detail(s)
    local src = {}
    for _, d in ipairs(M.SOURCES) do
        local inc = s.income[d.key] or 0
        if inc > 0 then src[#src + 1] = d.label .. " " .. Money(inc) end
    end
    local zones = {}
    for zone, z in pairs(s.zones or {}) do
        local ph = M.PerHour(Earned(z.gold, z.value), z.time)
        if ph then zones[#zones + 1] = { zone = zone, ph = ph, t = z.time } end
    end
    table.sort(zones, function(a, b) return a.ph > b.ph end)
    local zt = {}
    for i = 1, math.min(3, #zones) do
        zt[#zt + 1] = zones[i].zone .. " " .. Money(zones[i].ph) .. "/hr " .. C(GREY, "(" .. M.Duration(zones[i].t) .. ")")
    end
    local spent = 0
    for _, v in pairs(s.expense) do spent = spent + v end
    return C(GREY, "Earned from: ") .. (#src > 0 and table.concat(src, ", ") or "nothing")
        .. "\n" .. C(GREY, "Spent: ") .. Money(spent)
        .. "   " .. C(GREY, "Item value looted: ") .. Money(s.lootValue or 0)
        .. "\n" .. C(GREY, "Best zones: ") .. (#zt > 0 and table.concat(zt, ",  ") or "-")
end

local function RefreshHistory(p)
    local db = M.DB()
    local sel = db.filter.char
    if not M.IsGroupSel(sel) and not db.chars[sel] then sel = "all"; db.filter.char = sel end
    p.picker.Refresh()
    if p.selected and not M.CharMatches(db.history[p.selected] and db.history[p.selected].char or "", sel) then
        p.selected = nil
    end
    local rows = {}
    for i, s in ipairs(db.history) do
      if M.CharMatches(s.char or "", sel) then
        local net = s.net or M.Net(s)
        local ph = M.PerHour(Earned(net, s.lootValue or 0), s.active)
        rows[#rows + 1] = {
            cols = { date("%b %d %H:%M", s.start), ClassName(s), M.Duration(s.active),
                Money(net, true), ph and Money(ph) or C(GREY, "-") },
            mark = (p.selected == i),
            onClick = function() p.selected = i; CF.RefreshCurrent() end,
        }
      end
    end
    p.list:SetData(rows, (sel == "all") and "No saved sessions yet. A session is saved when you log out, or with Reset session."
        or "No saved sessions for these characters.")
    local sel = p.selected and M.DB().history[p.selected]
    p.detail:SetText(sel and Detail(sel) or C(GREY, "Click a session to see where the gold came from."))
    p.count:SetText(#rows .. " saved session" .. (#rows == 1 and "" or "s") .. " shown (keeps the last " .. (db.maxHistory or 100) .. ")")
end

---------------------------------------------------------------------------
-- Page: Settings
---------------------------------------------------------------------------
local function BuildSettings(p)
    local db = M.DB()
    local function changed() M.UpdateWidget(); CF.RefreshCurrent() end
    W.Header(p, "Widget"):SetPoint("TOPLEFT", 0, 0)
    p.items = {
        W.Check(p, "Show gold widget", function() return db.widget.show end,
            function(v) db.widget.show = v end, nil, changed),
        W.Check(p, "Lock position", function() return db.widget.locked end,
            function(v) db.widget.locked = v end, nil, changed),
        W.Check(p, "Show current zone line", function() return db.widget.showZone end,
            function(v) db.widget.showZone = v end, nil, changed),
        W.Check(p, "Show total gold on this faction and ruleset", function() return db.widget.showTotal end,
            function(v) db.widget.showTotal = v end,
            "Adds up the gold of every character you've logged into on your current faction and ruleset "
                .. "(as of each one's last login). Hover the widget for the list.", changed),
    }
    for i, w in ipairs(p.items) do w:SetPoint("TOPLEFT", 0, -24 - (i - 1) * 24) end
    local reset = W.Button(p, "Reset widget position", 160, 22, function() M.ResetWidgetPos() end)
    reset:SetPoint("TOPLEFT", 0, -126)

    W.Header(p, "Per hour"):SetPoint("TOPLEFT", 0, -164)
    local v = W.Check(p, "Include vendor value of looted items", function() return db.countItemValue end,
        function(x) db.countItemValue = x end,
        "Counts what your drops would sell for, so zones with good loot rank fairly against zones that drop raw gold.",
        changed)
    v:SetPoint("TOPLEFT", 0, -188)
    p.items[#p.items + 1] = v

    W.Header(p, "Daily totals"):SetPoint("TOPLEFT", 0, -224)
    local m = W.Check(p, "Leave out gold sent by mail", function() return db.skipMail end,
        function(x) db.skipMail = x end,
        "Gold you mail between your characters would count as spent on one and earned on the other. "
            .. "Auction house sales still count: they're recognized even though they arrive by mail.",
        changed)
    m:SetPoint("TOPLEFT", 0, -248)
    p.items[#p.items + 1] = m

    local t = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(t, p, 0, 284, nil, 10)
    t:SetText("A session runs from login to logout (it survives /reload) and is saved to History when you log out "
        .. "or press Reset session. Time while AFK isn't counted. The Daily page adds up every character's gold per day "
        .. "(midnight to midnight, local time) for the last " .. (db.keepDays or 400) .. " days; each character is added "
        .. "the first time it logs in with this version. /gold opens the Gold window, /gold reset starts a new session.")
end

local function RefreshSettings(p)
    for _, w in ipairs(p.items) do w.Refresh() end
end

M.pages = {
    { key = "session",  label = "Session",  build = BuildSession,  refresh = RefreshSession, live = true },
    { key = "daily",    label = "Daily",    build = BuildDaily,    refresh = RefreshDaily,   live = true },
    { key = "zones",    label = "Zones",    build = BuildZones,    refresh = RefreshZones,   live = true },
    { key = "history",  label = "History",  build = BuildHistory,  refresh = RefreshHistory },
    { key = "settings", label = "Settings", build = BuildSettings, refresh = RefreshSettings },
}
