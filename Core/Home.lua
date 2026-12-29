-- Home page: how your character stands, three cards you pin, everything there's a window for, and
-- your class's switches.
--
--   CF.Home.WINDOWS     what can be opened from here: { key, label, icon, group (a key of GROUPS), module,
--                       about = what it's for, in a few words, art = file ID (with a color in TINT),
--                       feature = { module, key } (has to be on), open = fn(), line = fn() or nil }
--                       line says how things stand in a few words, and how far along (0 to 1) if that's known
--
-- Pinned cards are db.general.pins = { key, ... }, in order.

local _, CF = ...
local W = CF.W
local C, YELLOW = W.C, W.YELLOW

local H = {}
CF.Home = H

local MOST = 3              -- pinned cards
local CARD, GAP = 124, 12
local ROW = 32              -- a window's line in its group
local STRIP = 76

---------------------------------------------------------------------------
-- What there is to open
---------------------------------------------------------------------------
local function Mod(key) local m = CF.modules[key]; return m and m.running and m end

local function KitLine()
    local m = Mod("consumes")
    if not (m and m.KitRows) or InCombatLockdown() then return end
    local ready, all = 0, 0
    for _, s in ipairs(m.KitRows()) do
        all = all + 1
        if s.aura == "on" or (s.bags or 0) >= (s.entry.want or 1) then ready = ready + 1 end
    end
    if all == 0 then return "No kit yet" end
    return ("%d of %d ready"):format(ready, all), ready / all
end
local function CharacterLine()
    local P = Mod("played")
    if not P then return end
    local sum, n = P.Total()
    if n == 0 then return "Waiting for /played" end
    return ("%s over %d character%s"):format(P.Format(sum), n, n == 1 and "" or "s")
end
local function GoldLine()
    local G = Mod("gold")
    if not G then return end
    local today = G.DayTotals(G.DayKey(), G.PlayerKey())
    return ("Earned today: %s"):format(G.Money(today.earned))
end
local function RunLine()
    local J = CF.Journal
    local log = J.RunLog and Mod("journal") and J.RunLog() or {}
    return #log > 0 and ("%d run%s logged"):format(#log, #log == 1 and "" or "s") or nil
end

H.GROUPS = {
    { key = "character", title = "Character" },
    { key = "dungeons",  title = "Dungeons & Raids" },
    { key = "world",     title = "World" },
    { key = "bags",      title = "Bags & Gold" },
}
-- What a card's picture fades into: the picture's own color, dark. One that isn't here gets the cards' shade.
local TINT = {
    [7963734] = { 0.149, 0.196, 0.137 },
    [7963741] = { 0.124, 0.182, 0.196 },
    [7963774] = { 0.168, 0.159, 0.196 },
    [7963775] = { 0.196, 0.163, 0.189 },
    [7963776] = { 0.126, 0.151, 0.196 },
    [7963777] = { 0.196, 0.138, 0.102 },
    [7963778] = { 0.196, 0.19, 0.082 },
    [7963779] = { 0.196, 0.126, 0.107 },
    [7963780] = { 0.167, 0.163, 0.196 },
    [7963781] = { 0.196, 0.14, 0.078 },
    [7963782] = { 0.156, 0.196, 0.169 },
    [7963783] = { 0.196, 0.182, 0.108 },
    [7963784] = { 0.196, 0.153, 0.073 },
}

H.WINDOWS = {
    { key = "bis", label = "BiS list", icon = "best", group = "character", module = "best", feature = "bisList", about = "The "
        .. "best gear for each slot", art = 7963784, open = function() CF.Best.OpenLists() end },
    { key = "sets", label = "Gear sets", icon = "gear", group = "character", module = "gear", about = "Swap gear for every "
        .. "situation", art = 7963782, open = function() CF.Open("gear", "sets") end },
    { key = "characters", label = "Characters", icon = "profiles", group = "character", module = "played", about = "Time "
        .. "played, gear and lockouts", art = 7963780, open = function() CF.Open("played") end, line = CharacterLine },
    { key = "training", label = "Training planner", icon = "training", group = "character", module = "training", feature = "planWindow", about = "What "
        .. "to train, when and for how much", art = 7963775, open = function() CF.Training.OpenPlanner() end },
    { key = "macros", label = "Macro library", icon = "bars", group = "character", module = "bars", feature = "macroLibrary", about = "Premade "
        .. "macros and a builder", art = 7963781, open = function() CF.modules.bars:slash("library") end },
    { key = "journal", label = "Dungeon journal", icon = "gate", group = "dungeons", module = "journal", feature = "dungeonJournal", about = "Bosses, loot and quests", art = 7963741, open = function() CF.Journal.OpenJournal() end },
    { key = "runs", label = "Dungeon runs", icon = "played", group = "dungeons", module = "journal", feature = "runLog", about = "Your "
        .. "runs and best times", art = 7963734, open = function() CF.Journal.OpenRuns() end, line = RunLine },
    { key = "kit", label = "Raid kit", icon = "consumes", group = "dungeons", module = "consumes", about = "Consumables to "
        .. "bring to raid", art = 7963778, open = function() CF.Open("consumes", "kit") end, line = KitLine },
    { key = "attune", label = "Attunements", icon = "key", group = "dungeons", module = "journal", about = "Keys, "
        .. "attunements and their quests", art = 7963774, open = function() CF.Journal.OpenChains() end },
    { key = "quests", label = "Quest list", icon = "bang", group = "world", module = "journal", feature = "questList", about = "Every "
        .. "quest for your character", art = 7963783, open = function() CF.Journal.OpenQuests() end },
    { key = "rares", label = "Rare spawns", icon = "skull", group = "world", module = "journal", about = "Where they "
        .. "spawn and what they drop", art = 7963776, open = function() CF.Journal.OpenRares() end },
    { key = "collections", label = "Collections", icon = "crown", group = "world", module = "journal", about = "What you "
        .. "have and what's missing", art = 7963779, open = function() CF.Journal.OpenCollections() end },
    { key = "books", label = "Books", icon = "training", group = "world", module = "journal", about = "Readable books "
        .. "around the world", art = 7963775, open = function() CF.Journal.OpenBooks() end },
    { key = "gold", label = "Gold", icon = "gold", group = "bags", module = "gold", about = "What you earn and spend", art = 7963782, open = function() CF.Open("gold") end, line = GoldLine },
    { key = "stash", label = "Find an item", icon = "stash", group = "bags", module = "stash", about = "Which character or "
        .. "bank has it", art = 7963777, open = function() CF.Open("stash", "search") end },
    { key = "ledger", label = "Auction ledger", icon = "list", group = "bags", module = "market", feature = "ledger", about = "What "
        .. "you bought and sold", art = 7963781, open = function() CF.Market.OpenBook("ledger") end },
    { key = "prices", label = "Price history", icon = "market", group = "bags", module = "market", feature = "charts", about = "An "
        .. "item's price by day", art = 7963782, open = function() CF.Market.OpenBook("chart") end },
    { key = "craft", label = "Crafting", icon = "anvil", group = "bags", module = "crafts", feature = "workshop", about = "Recipes, "
        .. "materials and the queue", art = 7963781, open = function() CF.Crafts.Workshop.Open() end },
    { key = "recipes", label = "Recipe finder", icon = "crafts", group = "bags", module = "crafts", feature = "recipeWindow", about = "Recipes "
        .. "you're missing and their sources", art = 7963781, open = function() CF.Crafts.OpenRecipes(nil, "") end },
}
local byKey = {}
for _, w in ipairs(H.WINDOWS) do byKey[w.key] = w end

-- Can it be opened now; if not, why, in a word
local function Ready(w)
    if not Mod(w.module) then return false, "off" end
    if w.feature then
        local f = CF:Feature(w.module, w.feature)
        if f and not f.active then return false, "off" end
    end
    return true
end
-- Opens it, or the page where it's switched on.
local function Open(w)
    if Ready(w) then return CF.Try("open " .. w.key, w.open) end
    local f = w.feature and CF:Feature(w.module, w.feature)
    if CF.modules[w.module] then CF.Open(w.module, f and f.page) end
end
H.OpenWindow = function(key) if byKey[key] then Open(byKey[key]) end end

local function Pins() return CF.db.general.pins end
local function Pinned(key) for i, k in ipairs(Pins()) do if k == key then return i end end end
local function Flip(key)
    local pins, at = Pins(), Pinned(key)
    if at then table.remove(pins, at)
    else
        if #pins >= MOST then table.remove(pins, 1) end
        pins[#pins + 1] = key
    end
    CF.RefreshCurrent()
end

---------------------------------------------------------------------------
-- Your character, at the top
---------------------------------------------------------------------------
local function Comma(n)
    local s, k = ("%d"):format(n), 1
    while k > 0 do s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2") end
    return s
end
local function Coins(c)
    local g, s = math.floor(c / 10000), math.floor(c / 100) % 100
    if g >= 1000 then return Comma(g) .. "g" end
    if g > 0 then return ("%dg %ds"):format(g, s) end
    return s > 0 and ("%ds %dc"):format(s, c % 100) or ("%dc"):format(c)
end
local function Number(v) v = CF.Plain(v); return type(v) == "number" and v or nil end

-- What stands beside the experience: value or nil when it can't be told, and 1 when low, 2 when very low
local STATS = {
    { label = "Gold", icon = "gold", read = function()
        local c = Number(GetMoney())
        return c and Coins(c)
    end },
    { label = "Free bag slots", icon = "bags", read = function()
        local free, all = CF.Items.BagSpace()
        if all == 0 then return end
        return ("%d / %d"):format(free, all), free <= 2 and 2 or free <= 5 and 1 or nil
    end },
    { label = "Durability", icon = "anvil", read = function()
        local low = CF.Items.Durability()
        if not low then return end
        return ("%d%%"):format(low), low < 25 and 2 or low < 50 and 1 or nil
    end },
}
local LOW = { W.GOLD, { 0.949, 0.545, 0.502 } }

local function MakeStrip(parent)
    local s = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    s:SetHeight(STRIP)
    W.Flat(s, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    s.level = W.Text(s, 17, 1, 1, 1, "title")
    s.class = W.Text(s, 17, 1, 1, 1, "title")
    s.class:SetPoint("LEFT", s.level, "RIGHT", 5, 0)
    s.xp = W.Text(s, 12, unpack(W.TEXT2))
    s.track = W.ShadeTexture(s, 0.04)
    s.track:SetHeight(7)
    s.track:SetPoint("TOPLEFT", 18, -46)
    s.parts = {}
    for i = 1, 3 do
        s.parts[i] = s:CreateTexture(nil, "ARTWORK")
        s.parts[i]:SetHeight(7)
    end
    s.stats = {}
    for i, def in ipairs(STATS) do
        local b = CreateFrame("Frame", nil, s)
        b:SetHeight(STRIP)
        b.line = W.ShadeTexture(b, 0.22)
        b.line:SetSize(1, 38)
        b.line:SetPoint("LEFT")
        b.icon = W.Icon(b, def.icon, 18, unpack(W.TEXT2))
        b.icon:SetPoint("LEFT", 16, 0)
        b.value = W.Text(b, 15, 1, 1, 1, "medium")
        b.value:SetPoint("TOPLEFT", 42, -19)
        b.mark = W.Icon(b, "bang", 14)
        b.mark:SetPoint("LEFT", b.value, "RIGHT", 1, 0)
        b.label = W.Text(b, 12, unpack(W.TEXT2))
        b.label:SetPoint("TOPLEFT", 42, -41)
        b.label:SetText(def.label)
        s.stats[i] = b
    end
    return s
end

local function FillStrip(s, width)
    s:SetWidth(width)
    -- From the right: what can be told
    local right = 0
    for i = #STATS, 1, -1 do
        local b, ok, value, low = s.stats[i], CF.Try("home " .. STATS[i].label, STATS[i].read)
        b:SetShown(ok and value ~= nil)
        if ok and value then
            b.value:SetText(value)
            b.value:SetTextColor(unpack(low and LOW[low] or W.TEXT))
            b.mark:SetShown(low ~= nil)
            if low then b.mark:SetVertexColor(unpack(LOW[low])) end
            local wide = 42 + 18 + math.ceil(math.max(b.value:GetUnboundedStringWidth() + (low and 15 or 0), b.label:GetUnboundedStringWidth()))
            b:SetWidth(wide)
            b:ClearAllPoints()
            b:SetPoint("TOPRIGHT", -right, 0)
            right = right + wide
        end
    end
    local room = math.max(60, width - right - 36)

    local level, P = Number(UnitLevel("player")), CF.Progress
    local name, token = UnitClass("player")
    local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    s.level:SetText(level and "Level " .. level or "")
    s.class:SetText(name or "")
    if c then s.class:SetTextColor(W.Readable(c.r, c.g, c.b)) end
    local now, need, rested = P.XP()
    s.track:SetShown(now ~= nil)
    s.level:ClearAllPoints()
    s.xp:ClearAllPoints()
    if not now then         -- at the top, or experience is switched off
        for _, t in ipairs(s.parts) do t:Hide() end
        local top = level and Number(GetMaxPlayerLevel and GetMaxPlayerLevel())
        s.level:SetPoint("TOPLEFT", 18, -17)
        s.xp:SetPoint("TOPLEFT", 18, -43)
        s.xp:SetText(top and level >= top and "Max level" or "XP gain is disabled")
        return
    end
    s.level:SetPoint("TOPLEFT", 18, -18)
    s.xp:SetPoint("TOPRIGHT", s, "TOPLEFT", 18 + room, -22)
    local text = Comma(now) .. " / " .. Comma(need)
    s.xp:SetText(text .. " XP")
    if s.level:GetUnboundedStringWidth() + s.class:GetUnboundedStringWidth() + s.xp:GetUnboundedStringWidth() + 20 > room then s.xp:SetText(text) end
    s.track:SetWidth(room)
    -- What you have, what's waiting in finished quests, and rested: in the colors of the experience bar
    local colors, at = { P.XPColors() }, 0
    for i, amount in ipairs({ now, P.WaitingXP(), rested }) do
        local t, wide = s.parts[i], math.min(room - at, amount / need * room)
        if amount > 0 and i == 1 then wide = math.max(3, wide) end
        t:SetShown(wide >= 1)
        if wide >= 1 then
            t:SetColorTexture(colors[i][1], colors[i][2], colors[i][3])
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", s.track, "TOPLEFT", at, 0)
            t:SetWidth(wide)
            at = at + wide
        end
    end
end

---------------------------------------------------------------------------
-- Cards and rows
---------------------------------------------------------------------------
local function Star(parent, size)
    local b = W.IconButton(parent, "star", size, function(self) Flip(self.key) end)
    W.Tooltip(b, "Pin to the top of this page (up to three).")
    function b:Set(key)
        self.key = key
        local on = Pinned(key)
        W.SetIcon(self.icon, on and "starred" or "star")
        if on then self:Tint(W.AccentForText()) else self:Tint(unpack(W.TEXT2)) end
    end
    return b
end

local function MakeCard(parent)
    local c = CreateFrame("Button", nil, parent, "BackdropTemplate")
    c:SetHeight(CARD)
    c.art = W.Art(c, "left")
    c.art.tex:ClearAllPoints()          -- on the right part of the card, coming out of its color
    c.art.tex:SetPoint("TOPRIGHT")
    c.art.tex:SetPoint("BOTTOMRIGHT")
    c.title = W.Text(c, 19, 1, 1, 1, "title")
    c.title:SetPoint("TOPLEFT", 18, -17)
    c.title:SetPoint("TOPRIGHT", -40, -17)
    c.line = W.Text(c, 13, 0.86, 0.84, 0.80)
    c.line:SetPoint("BOTTOMLEFT", 18, 17)
    c.line:SetPoint("BOTTOMRIGHT", -14, 17)
    c.track = c:CreateTexture(nil, "ARTWORK")
    c.track:SetColorTexture(1, 1, 1, 0.14)
    c.track:SetHeight(3)
    c.track:SetPoint("BOTTOMLEFT", 18, 38)
    c.fill = W.AccentTexture(c)
    c.fill:SetHeight(3)
    c.fill:SetPoint("BOTTOMLEFT", 18, 38)
    c.star = Star(c, 26)
    c.star:SetPoint("TOPRIGHT", -8, -10)
    c.star.back = c.star:CreateTexture(nil, "BACKGROUND")       -- it has to stand out from any picture
    c.star.back:SetTexture("Interface\\AddOns\\ConvrgeForever\\Media\\Mask")
    c.star.back:SetVertexColor(0.04, 0.05, 0.07, 0.6)
    c.star.back:SetPoint("CENTER")
    c.star.back:SetSize(30, 30)
    local hl = c:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    c:SetScript("OnClick", function(self) Open(self.w) end)
    c:SetScript("OnHide", function(self) self.painted = nil; self.art:Set(nil) end)
    return c
end

local function FillCard(c, w, width)
    c.w = w
    c.title:SetText(W.Title(w.label))
    c.star:Set(w.key)
    local tint = TINT[w.art] or { W.Shade(0.11) }
    W.Paint(c, tint[1], tint[2], tint[3], 1, tint[1], tint[2], tint[3], 1)
    local ok = Ready(w)
    local line, part
    if ok and w.line then
        local fine, a, b = CF.Try("home " .. w.key, w.line)
        if fine then line, part = a, b end
    end
    c.line:SetText(not ok and C(YELLOW, "Click to turn on") or line or w.about)
    c.track:SetShown(part ~= nil)
    c.fill:SetShown(part ~= nil and part > 0)
    local long = math.floor(width * 0.45)
    c.track:SetWidth(long)
    if part and part > 0 then c.fill:SetWidth(math.max(1, long * math.min(1, part))) end
    local wide = math.floor(width * 0.68)
    c.art.tex:SetWidth(wide)
    local look = w.art .. ":" .. wide
    if c.painted ~= look and c:IsVisible() then
        c.painted = look
        c.art:Set(W.Screen(w.art), wide, CARD, 0.75)
    end
end

-- A window's line in its group. Its star shows while it's pinned or pointed at.
local function MakeRow(parent, w)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(ROW)
    r.w = w
    r.icon = W.Icon(r, w.icon, 17)
    r.icon:SetPoint("LEFT", 12, 0)
    r.star = Star(r, 24)
    r.star:SetPoint("RIGHT", -8, 0)
    r.state = W.Text(r, 12, unpack(W.FAINT))
    r.state:SetPoint("RIGHT", -13, 0)
    r.state:SetJustifyH("RIGHT")
    r.text = W.Text(r, 13)
    r.text:SetPoint("LEFT", 38, 0)
    r.text:SetPoint("RIGHT", -36, 0)
    r.text:SetText(w.label)
    W.Note(w.label)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    function r:Paint(over)
        local ok, why = Ready(w)
        local star = over or Pinned(w.key) ~= nil
        self.star:Set(w.key)
        self.star:SetShown(star)
        self.state:SetText(ok and "" or why)
        self.state:SetShown(not star)
        self.text:SetTextColor(unpack(ok and W.TEXT or W.FAINT))
        self.icon:SetVertexColor(unpack(ok and W.TEXT2 or W.FAINT))
    end
    local function Over() r:Paint(true) end
    local function Out() r:Paint(r:IsMouseOver()) end       -- from the line to its star isn't out
    r:SetScript("OnEnter", function(self) Over(); W.ShowTruncated(self, { self.text }) end)
    r:SetScript("OnLeave", function() Out(); GameTooltip:Hide() end)
    r.star:HookScript("OnEnter", Over)
    r.star:HookScript("OnLeave", Out)
    r:SetScript("OnClick", function() Open(w) end)
    return r
end

local function MakeGroup(parent, def)
    local g = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(g, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    g.key, g.rows = def.key, {}
    g.title = W.Header(g, def.title)
    g.title:SetPoint("TOPLEFT", 13, -13)
    for _, w in ipairs(H.WINDOWS) do
        if w.group == def.key and CF.modules[w.module] then
            local r = MakeRow(g, w)
            r:SetPoint("TOPLEFT", 1, -(36 + #g.rows * ROW))
            r:SetPoint("TOPRIGHT", -1, -(36 + #g.rows * ROW))
            g.rows[#g.rows + 1] = r
        end
    end
    g.high = 36 + #g.rows * ROW + 8
    return g
end

-- Your class: its name, the way to its pages, and a card for each switch.
local function MakeClass(body)
    local h = CreateFrame("Button", nil, body)
    h:SetHeight(24)
    local mark = W.Icon(h, "diamond", 14)
    mark:SetPoint("LEFT", -1, 0)
    W.OnAccent(function() mark:SetVertexColor(W.AccentForText()) end)
    local text = W.Header(h, UnitClass("player") or "Your class")
    text:SetPoint("LEFT", 18, 0)
    local go = W.Icon(h, "right", 12, unpack(W.TEXT2))
    go:SetPoint("RIGHT", -2, 0)
    local all = W.Text(h, 12, unpack(W.TEXT2))
    all:SetPoint("RIGHT", go, "LEFT", -6, 0)
    all:SetText("All settings")
    h:SetScript("OnEnter", function() all:SetTextColor(unpack(W.TEXT)); go:SetVertexColor(unpack(W.TEXT)) end)
    h:SetScript("OnLeave", function() all:SetTextColor(unpack(W.TEXT2)); go:SetVertexColor(unpack(W.TEXT2)) end)
    h:SetScript("OnClick", function() CF.Open("class") end)
    return h
end

local SWITCH = 44
local function MakeSwitch(body, f)
    local r = CreateFrame("Button", nil, body, "BackdropTemplate")
    r:SetHeight(SWITCH)
    W.Flat(r, 0.11, 0.11, 0.11, 1, 0.17, 0.17, 0.17, 1)
    r.f = f
    r.check = W.Check(r, "", function() return f.db and f.db.on end, function(v) f:Set(v) end, nil, function() r:Paint() end)
    r.check:SetPoint("RIGHT", -13, 0)
    r.text = W.Text(r, 13)
    r.text:SetPoint("LEFT", 13, 0)
    r.text:SetPoint("RIGHT", r.check, "LEFT", -8, 0)
    r.text:SetWordWrap(true)
    if r.text.SetMaxLines then r.text:SetMaxLines(2) end
    r.text:SetText(f.label)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.04)
    r:SetScript("OnClick", function() CF.Open("class", f.page) end)
    if f.tip then W.Tooltip(r, f.tip) end
    function r:Paint()
        self.check.Refresh()
        self.text:SetTextColor(unpack(f.db and f.db.on and W.TEXT or W.TEXT2))
    end
    return r
end

---------------------------------------------------------------------------
-- The page
---------------------------------------------------------------------------
local function Layout(p)
    local body = p.scroll.body
    local w = body:GetWidth()
    if not w or w <= 0 then return end
    local y = 0
    local function Place(f, x, width)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", x, -y)
        if width then f:SetWidth(width) end
    end
    -- Four across, or two in a small window. each(item) places nothing itself: it says how high the item is.
    local cols = w >= 860 and 4 or 2
    -- Where the i-th of n across starts and how wide it is, so that the last one ends at the edge.
    local function Cell(i, n)
        local x = math.floor((i - 1) * (w + GAP) / n + 0.5)
        return x, math.floor(i * (w + GAP) / n + 0.5) - GAP - x
    end
    local function Grid(list, each)
        for i = 1, #list, cols do
            local high = 0
            for k = i, math.min(i + cols - 1, #list) do high = math.max(high, each(list[k])) end
            for k = i, math.min(i + cols - 1, #list) do
                Place(list[k], Cell(k - i + 1, cols))
                list[k]:SetHeight(high)
            end
            y = y + high + GAP
        end
    end

    Place(p.strip, 0)
    FillStrip(p.strip, w)
    y = y + STRIP + 20

    local pins, shown = Pins(), 0
    Place(p.pinned, 0); y = y + 24
    for i, c in ipairs(p.cards) do
        local pin = pins[i] and byKey[pins[i]]
        c:SetShown(pin ~= nil)
        if pin then
            shown = shown + 1
            local x, wide = Cell(shown, MOST)
            Place(c, x, wide)
            FillCard(c, pin, wide)
        end
    end
    p.hint:SetShown(shown == 0)
    if shown == 0 then Place(p.hint, 0) end
    y = y + (shown > 0 and CARD or 16) + 20

    Place(p.windows, 0); y = y + 24
    Grid(p.groups, function(g) return g.high end)
    y = y + 8

    p.class:SetShown(#p.switches > 0)
    if #p.switches > 0 then
        Place(p.class, 0, w); y = y + 30
        Grid(p.switches, function() return SWITCH end)
    end
    p.scroll:SetContentHeight(y - GAP)
end

function H.Build(p)
    p.scroll = W.Scroll(p)
    p.scroll:SetAllPoints(p)
    local body = p.scroll.body
    p.strip = MakeStrip(body)
    p.pinned = W.Header(body, "Pinned")
    p.hint = W.Text(body, 13, unpack(W.TEXT2))
    p.hint:SetText("Hover a window below and click its star to pin up to three here.")
    p.cards = {}
    for i = 1, MOST do p.cards[i] = MakeCard(body) end

    p.windows = W.Header(body, "Open a Window")
    p.groups = {}
    for _, def in ipairs(H.GROUPS) do
        local g = MakeGroup(body, def)
        if #g.rows > 0 then p.groups[#p.groups + 1] = g else g:Hide() end
    end

    p.class = MakeClass(body)
    p.switches = {}
    local m = Mod("class")
    for _, f in ipairs(m and m.features or {}) do p.switches[#p.switches + 1] = MakeSwitch(body, f) end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; Layout(p) end end)
    Layout(p)
end

function H.Refresh(p)
    Layout(p)
    for _, g in ipairs(p.groups) do for _, r in ipairs(g.rows) do r:Paint(r:IsMouseOver()) end end
    for _, r in ipairs(p.switches) do r:Paint() end
end
