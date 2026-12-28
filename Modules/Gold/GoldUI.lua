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

local function SelLabel(sel)
    if not sel or sel == "all" then return "All characters" end
    local realm = sel:match("^realm:(.+)$")
    if realm then return "All on " .. CF.RulesetLabel(realm) end
    local faction, sideRealm = sel:match("^side:(%a+):(.+)$")
    if faction then return faction .. " on " .. CF.RulesetLabel(sideRealm) end
    return KeyName(sel)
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
local PAD, EDGE = 9, 3          -- the same room on every side; the accent line and its border on the left
local ROW_GAP, COIN_GAP = 4, 3

-- Coins are textures of their own: the client measures text with icons in it too narrow, and it ran out of the box.
local COINS = { "Interface\\MoneyFrame\\UI-GoldIcon", "Interface\\MoneyFrame\\UI-SilverIcon", "Interface\\MoneyFrame\\UI-CopperIcon" }

local function NewRow(f, size, r, g, b)
    local row = { size = size, coins = {} }
    row.lead = W.Text(f, size, r, g, b)
    for i, file in ipairs(COINS) do
        local icon = f:CreateTexture(nil, "ARTWORK")
        icon:SetTexture(file)
        icon:SetSize(size, size)
        row.coins[i] = { text = W.Text(f, size, r, g, b), icon = icon }
    end
    row.tail = W.Text(f, size, 0.6, 0.6, 0.6)
    return row
end

-- Lays out words, an amount in coins and more words from the left, centered on one line. copper and tail may be nil.
-- Returns where the row ends and the top of the next one.
local function SetRow(row, top, lead, copper, tail, signed)
    local x, y = EDGE + PAD, -(top + row.size / 2)
    local function Put(region, width, gap)
        region:ClearAllPoints()
        region:SetPoint("LEFT", widget, "TOPLEFT", x + gap, y)
        region:Show()
        x = x + gap + width
    end
    local function Words(fs, text, gap)
        fs:SetText(text or "")
        if text and text ~= "" then Put(fs, fs:GetStringWidth(), gap) else fs:Hide() end
    end
    Words(row.lead, lead, 0)
    local c = math.abs(math.floor(copper or 0))
    local sign = signed and copper and (copper < 0 and "-" or copper > 0 and "+") or ""
    local gap = lead and 8 or 0
    for i, n in ipairs({ math.floor(c / 10000), math.floor(c / 100) % 100, c % 100 }) do
        local coin = row.coins[i]
        local show = copper and (n > 0 or (i == 3 and c == 0))
        if show then
            Words(coin.text, sign .. (BreakUpLargeNumbers and BreakUpLargeNumbers(n) or n), gap)
            Put(coin.icon, row.size, COIN_GAP)
            sign, gap = "", 6
        else
            coin.text:Hide()
            coin.icon:Hide()
        end
    end
    Words(row.tail, tail, 12)
    return x, top + row.size + ROW_GAP
end

local function HideRow(row)
    row.lead:Hide()
    row.tail:Hide()
    for _, coin in ipairs(row.coins) do coin.text:Hide(); coin.icon:Hide() end
end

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

    f.rows = { NewRow(f, 13, 1, 1, 1), NewRow(f, 11, 0.6, 0.6, 0.6), NewRow(f, 11, 0.6, 0.6, 0.6) }

    local pos = db.widget.pos
    if pos then f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else f:SetPoint("TOP", UIParent, "TOP", 320, -24) end

    CF.Layout.Register("gold.widget", {
        frame = f, label = "Gold", default = { "TOP", "TOP", 320, -24 }, edge = "TOP",
        get = function() return db.widget.pos end, set = function(pt) db.widget.pos = pt end,
        active = function() return db.widget.show end,
    })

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
        local side = M.WidgetSel()
        if side then
            local total, chars = M.Wealth(side)
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine("Gold held: " .. SelLabel(side), Money(total), 1, 0.82, 0, 1, 1, 1)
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
    W.OnSkinChanged(M.UpdateWidget)      -- another font, another width
end

function M.UpdateWidget()
    if not widget then return end
    local db = M.DB()
    if not db.widget.show then widget:Hide() return end
    widget:Show()

    local s = M.Session()
    local net = M.Net(s)
    local ph = M.PerHour(Earned(net, s.lootValue or 0), s.active)
    local session, place, total = unpack(widget.rows)
    -- Letters leave some of their line empty above and below, coins don't: a point less, and it looks like PAD
    local right, top = SetRow(session, PAD - 1, nil, net, ph and (Money(ph) .. "/hr"), true)

    if db.widget.showZone then
        local zone = M.CurrentZoneName()
        local z = s.zones[zone]
        local zph = z and M.PerHour(Earned(z.gold, z.value), z.time)
        local x
        x, top = SetRow(place, top, zone .. (zph and ("  " .. Money(zph) .. "/hr") or ""))
        right = math.max(right, x)
    else
        HideRow(place)
    end
    local side = db.widget.showTotal and M.WidgetSel()
    if side then
        local scope = db.widget.totalScope
        local label = (scope == "all") and "All characters" or (scope == "realm") and "Ruleset total"
            or (M.PlayerSide() .. " total")
        local x
        x, top = SetRow(total, top, label, (M.Wealth(side)))
        right = math.max(right, x)
    else
        HideRow(total)
    end
    widget:SetSize(math.ceil(right) + PAD + 1, top - ROW_GAP + PAD - 1)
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
local CHARTS = { { "net", "Net" }, { "wealth", "Total" } }
local DAY_COLS = { { 120 }, { 95, "RIGHT" }, { 95, "RIGHT" }, { 95, "RIGHT" }, { 65, "RIGHT" } }
local CHAR_COLS = { { 140 }, { 105, "RIGHT" }, { 95, "RIGHT" }, { 85, "RIGHT" }, { 65, "RIGHT" } }
local BAR_UP, BAR_DOWN, BAR_GOLD = { 0.40, 0.80, 0.40 }, { 0.90, 0.35, 0.30 }, { 1.00, 0.78, 0.25 }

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
    if #Rulesets() > 1 then return KeyName(key) .. C(GREY, " · " .. CF.RulesetLabel(M.CharRealm(key))) end
    return KeyName(key)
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

-- Total gold at the end of a day, with the change from the day before.
local function WealthTooltip(tt, key, w, prev)
    tt:AddLine(DayLabel(key) .. C(GREY, "  " .. key))
    tt:AddDoubleLine("Gold held", Money(w.total), 0.8, 0.8, 0.8, 1, 1, 1)
    if prev then tt:AddDoubleLine("Change from the day before", Signed(w.total - prev.total), 0.8, 0.8, 0.8, 1, 1, 1) end
    if #w.chars > 1 then
        tt:AddLine(" ")
        local list, est = {}, false
        for _, c in ipairs(w.chars) do list[#list + 1] = c end
        table.sort(list, function(a, b) return a.money > b.money end)
        for i, c in ipairs(list) do
            if i > 15 then
                tt:AddLine((#list - 15) .. " more...", 0.6, 0.6, 0.6)
                break
            end
            tt:AddDoubleLine(CharLabel(c.key), (c.est and C(GREY, "~") or "") .. Money(c.money), 1, 1, 1, 1, 1, 1)
            est = est or c.est
        end
        if est then tt:AddLine("~ not seen yet by then: its first saved balance is used", 0.5, 0.5, 0.5, true) end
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
            if #realms > 1 then add("realm:" .. r, "All on " .. CF.RulesetLabel(r), Money((M.Wealth("realm:" .. r)))) end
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
                    add(sel, faction .. " on " .. CF.RulesetLabel(r), Money((M.Wealth(sel))))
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

-- Bar chart, oldest day first. chart:SetData({ { key, totals, wealth }, ... }, mode): mode "net"
-- draws net gold per day around a zero line, "wealth" the total gold held at the end of each day
-- (the scale starts a little under the lowest day, so changes show; the corners give the scale).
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
            if f.mode == "wealth" then
                WealthTooltip(GameTooltip, self.day[1], self.day[3], self.prev and self.prev[3])
            else
                DayTooltip(GameTooltip, self.day[1], self.day[2])
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", GameTooltip_Hide)
        f.bars[i] = b
        return b
    end

    local top = W.Text(f, 10, 0.6, 0.6, 0.6)
    top:SetPoint("TOPLEFT", PAD + 2, -PAD)
    local bottom = W.Text(f, 10, 0.6, 0.6, 0.6)
    bottom:SetPoint("BOTTOMLEFT", PAD + 2, PAD)

    local function Value(d)
        if f.mode == "wealth" then return d[3].total end
        return d[2].net
    end

    function f.Draw()
        local data = f.data or {}
        local wealth = f.mode == "wealth"
        local w, h = f:GetWidth() - PAD * 2, f:GetHeight() - PAD * 2
        if not w or w <= 0 or h <= 0 then return end
        local first = math.max(1, #data - math.floor(w / 3) + 1)   -- at least 3px a bar
        local n = #data - first + 1
        local hi, lo
        if wealth then
            for i = first, #data do
                local v = Value(data[i])
                if not hi or v > hi then hi = v end
                if not lo or v < lo then lo = v end
            end
            hi, lo = hi or 0, lo or 0
            -- Start the scale below the lowest day, at a whole gold, so day-to-day changes are visible.
            lo = (hi > lo) and math.max(0, lo - (hi - lo) * 0.3) or 0
            lo = math.floor(lo / 10000) * 10000
        else
            hi, lo = 0, 0
            for i = first, #data do
                local v = Value(data[i])
                if v > hi then hi = v end
                if v < lo then lo = v end
            end
        end
        local span = hi - lo
        if span <= 0 then span, hi = 1, lo + 1 end
        local zeroY = wealth and 0 or h * (-lo) / span
        zero:ClearAllPoints()
        zero:SetPoint("BOTTOMLEFT", PAD, PAD + zeroY)
        zero:SetPoint("BOTTOMRIGHT", -PAD, PAD + zeroY)
        zero:SetShown(not wealth)
        top:SetShown(wealth and n > 0)
        bottom:SetShown(wealth and n > 0)
        if wealth then
            top:SetText(Money(hi))
            bottom:SetText(Money(lo))
        end
        local bw = n > 0 and w / n or w
        local gap = bw >= 5 and 1 or 0
        for i = 1, n do
            local d = data[first + i - 1]
            local b = Bar(i)
            b.day, b.prev = d, data[first + i - 2]
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", PAD + (i - 1) * bw, PAD)
            b:SetSize(bw, h)
            local net = Value(d) - (wealth and lo or 0)
            local bh = math.abs(net) / span * h
            b.fill:ClearAllPoints()
            if net ~= 0 or (wealth and Value(d) > 0) then
                bh = math.max(1, bh)
                local col = wealth and BAR_GOLD or net > 0 and BAR_UP or BAR_DOWN
                local a = (d[1] == M.DayKey()) and 1 or 0.75
                b.fill:SetColorTexture(col[1], col[2], col[3], a)
                b.fill:SetSize(math.max(1, bw - gap), bh)
                if net >= 0 then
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

    function f:SetData(data, mode) f.data, f.mode = data, mode; f.Draw() end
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
        t:EnableMouse(true)
        t:SetScript("OnEnter", function(self)
            if not self.tip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.tip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", GameTooltip_Hide)
        p.tiles[i] = t
    end
    -- Tiles sit in their own row frame so W.StretchTiles can lay them out from its top.
    local row = CreateFrame("Frame", nil, p)
    row:SetPoint("TOPLEFT", 0, -32)
    row:SetPoint("TOPRIGHT", 0, -32)
    row:SetHeight(54)
    for _, t in ipairs(p.tiles) do t:SetParent(row) end
    W.StretchTiles(row, p.tiles)

    p.chart = BuildChart(p)
    p.chart:SetPoint("TOPLEFT", 0, -96)
    p.chart:SetPoint("TOPRIGHT", 0, -96)
    p.chart:SetHeight(96)

    p.chartMode = W.Choice(p, "Chart", CHARTS, function() return db.filter.chart end,
        function(v) db.filter.chart = v end, changed)
    p.chartMode:SetPoint("TOPLEFT", 0, -202)
    W.Tooltip(p.chartMode, "Net: gold made or lost each day. Total: the gold your characters held at the end of each day.")
    p.view = W.Choice(p, "List", VIEWS, function() return db.filter.view end,
        function(v) db.filter.view = v end, changed)
    p.view:SetPoint("TOPLEFT", 194, -202)
    p.hint = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.hint:SetPoint("LEFT", p.view, "LEFT", 180, 0)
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
    p.chartMode.Refresh()
    local wealthMode = db.filter.chart == "wealth"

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

    local wealth, held = M.Wealth(sel)
    local series = M.WealthSeries(keys, sel)
    for i, d in ipairs(data) do d[3] = series[i] end
    local nDays = math.max(1, #keys)
    local rangeText = db.filter.range > 0 and ("last " .. db.filter.range .. " days") or (nDays .. " days")
    local t1, t2, t3, t4 = p.tiles[1], p.tiles[2], p.tiles[3], p.tiles[4]
    if wealthMode then
        local hiI, loI
        for i, w in ipairs(series) do
            if not hiI or w.total > series[hiI].total then hiI = i end
            if not loI or w.total < series[loI].total then loI = i end
        end
        local start = series[1] and series[1].total or wealth
        t1.value:SetText(Money(wealth))
        t1.label:SetText("Gold held now")
        t1.tip = "What the selected characters (" .. #held .. ") hold right now, as of each one's last login."
        t2.value:SetText(Signed(wealth - start))
        t2.label:SetText("Change, " .. rangeText)
        t2.tip = "Gold held now minus what the selected characters held at the end of "
            .. (keys[1] and DayLabel(keys[1]) or "the first day") .. ". Unlike net gold, this includes gold "
            .. "mailed in and out."
        t3.value:SetText(hiI and Money(series[hiI].total) or C(GREY, "-"))
        t3.label:SetText(hiI and ("Most: " .. DayLabel(keys[hiI])) or "Most")
        t3.tip = "The most gold the selected characters held at the end of a day in the range."
        t4.value:SetText(loI and Money(series[loI].total) or C(GREY, "-"))
        t4.label:SetText(loI and ("Least: " .. DayLabel(keys[loI])) or "Least")
        t4.tip = "The least gold the selected characters held at the end of a day in the range."
    else
        t1.value:SetText(Signed(all.net))
        t1.label:SetText("Net, " .. rangeText)
        t1.tip = "Gold earned minus gold spent by the selected characters in the range."
        t2.value:SetText(all.any and Signed(math.floor(all.net / nDays)) or C(GREY, "-"))
        t2.label:SetText("Per day")
        t2.tip = "Net gold divided by the days in the range, including days you didn't play."
        t3.value:SetText(best and Signed(best[2].net) or C(GREY, "-"))
        t3.label:SetText(best and ("Best day: " .. DayLabel(best[1])) or "Best day")
        t3.tip = nil
        t4.value:SetText(Money(wealth))
        t4.label:SetText("Gold held now")
        t4.tip = "What the selected characters (" .. #held .. ") hold right now, as of each one's last login. "
            .. "Pick Chart: Total to see it over time."
    end
    p.chart:SetData(data, wealthMode and "wealth" or "net")

    local byChar = db.filter.view == "char"
    p.dayHdr:SetShown(not byChar)
    p.dayList:SetShown(not byChar)
    p.charHdr:SetShown(byChar)
    p.charList:SetShown(byChar)

    if not byChar then
        p.hint:SetText("Hover a day for details.")
        p.dayList:SetData(dayRows, "No gold recorded for these characters in this range yet.")
        return
    end

    p.hint:SetText("Click an alt to filter.")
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
    -- Richest first on the Total chart, biggest earner first on the Net one.
    table.sort(rows, function(a, b)
        if wealthMode and a.money ~= b.money then return a.money > b.money end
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
        W.Check(p, "Show total gold held", function() return db.widget.showTotal end,
            function(v) db.widget.showTotal = v end,
            "Adds up the gold of your characters (as of each one's last login). Hover the widget for the list.",
            changed),
    }
    for i, w in ipairs(p.items) do w:SetPoint("TOPLEFT", 0, -24 - (i - 1) * 24) end
    local scope = W.Choice(p, "Total for", { { "side", "Faction" }, { "realm", "Ruleset" }, { "all", "All" } },
        function() return db.widget.totalScope end, function(v) db.widget.totalScope = v end, changed)
    scope:SetPoint("TOPLEFT", 22, -122)
    W.Tooltip(scope, "Faction: your characters on this faction and ruleset (the gold you can mail around). "
        .. "Ruleset: both factions on this ruleset. All: every character you have.")
    p.items[#p.items + 1] = scope
    local reset = W.Button(p, "Reset widget position", 160, 22, function() M.ResetWidgetPos() end)
    reset:SetPoint("TOPLEFT", 0, -152)

    W.Header(p, "Per hour"):SetPoint("TOPLEFT", 0, -190)
    local v = W.Check(p, "Include vendor value of looted items", function() return db.countItemValue end,
        function(x) db.countItemValue = x end,
        "Counts what your drops would sell for, so zones with good loot rank fairly against zones that drop raw gold.",
        changed)
    v:SetPoint("TOPLEFT", 0, -214)
    p.items[#p.items + 1] = v

    W.Header(p, "Daily totals"):SetPoint("TOPLEFT", 0, -250)
    local m = W.Check(p, "Leave out gold sent by mail", function() return db.skipMail end,
        function(x) db.skipMail = x end,
        "Gold you mail between your characters would count as spent on one and earned on the other. "
            .. "Auction house sales still count: they're recognized even though they arrive by mail.",
        changed)
    m:SetPoint("TOPLEFT", 0, -274)
    p.items[#p.items + 1] = m

    local t = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(t, p, 0, 310, nil, 10)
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
