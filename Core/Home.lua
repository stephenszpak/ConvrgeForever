-- Home page: three cards you pin, everything there's a window for, and your class's switches.
--
--   CF.Home.WINDOWS     what can be opened from here: { key, label, icon, kind, module, art = file ID,
--                       feature = { module, key } (has to be on), open = fn(), line = fn() or nil }
--                       line says how things stand in a few words, and how far along (0 to 1) if that's known
--
-- Pinned cards are db.general.pins = { key, ... }, in order.

local _, CF = ...
local W = CF.W
local C, GREY, YELLOW = W.C, W.GREY, W.YELLOW

local H = {}
CF.Home = H

local MOST = 3              -- pinned cards
local CARD, ROW, GAP = 104, 38, 8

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
    return #log > 0 and ("%d run%s in the log"):format(#log, #log == 1 and "" or "s") or nil
end

H.WINDOWS = {
    { key = "journal", label = "Dungeon journal", icon = "gate", kind = "Dungeons", module = "journal", feature = "dungeonJournal", art = 7963741, open = function() CF.Journal.OpenJournal() end },
    { key = "bis", label = "Best in slot", icon = "best", kind = "Gear", module = "best", feature = "bisList", art = 7963784, open = function() CF.Best.OpenLists() end },
    { key = "kit", label = "Raid kit", icon = "consumes", kind = "Raiding", module = "consumes", art = 7963778, open = function() CF.Open("consumes", "kit") end, line = KitLine },
    { key = "characters", label = "Characters", icon = "profiles", kind = "Account", module = "played", art = 7963780, open = function() CF.Open("played") end, line = CharacterLine },
    { key = "runs", label = "Dungeon runs", icon = "played", kind = "Dungeons", module = "journal", feature = "runLog", art = 7963734, open = function() CF.Journal.OpenRuns() end, line = RunLine },
    { key = "quests", label = "Quest list", icon = "bang", kind = "World", module = "journal", feature = "questList", art = 7963783, open = function() CF.Journal.OpenQuests() end },
    { key = "attune", label = "Attunements", icon = "key", kind = "Raiding", module = "journal", art = 7963774, open = function() CF.Journal.OpenChains() end },
    { key = "rares", label = "Rare creatures", icon = "skull", kind = "World", module = "journal", art = 7963776, open = function() CF.Journal.OpenRares() end },
    { key = "collections", label = "Collections", icon = "crown", kind = "World", module = "journal", art = 7963779, open = function() CF.Journal.OpenCollections() end },
    { key = "books", label = "Books", icon = "training", kind = "World", module = "journal", art = 7963775, open = function() CF.Journal.OpenBooks() end },
    { key = "training", label = "Training planner", icon = "training", kind = "Character", module = "training", feature = "planWindow", art = 7963775, open = function() CF.Training.OpenPlanner() end },
    { key = "macros", label = "Macro library", icon = "bars", kind = "Character", module = "bars", feature = "macroLibrary", art = 7963781, open = function() CF.modules.bars:slash("library") end },
    { key = "craft", label = "Crafting", icon = "anvil", kind = "Professions", module = "crafts", feature = "workshop", art = 7963781, open = function() CF.Crafts.Workshop.Open() end },
    { key = "recipes", label = "Recipes", icon = "crafts", kind = "Professions", module = "crafts", feature = "recipeWindow", art = 7963781, open = function() CF.Crafts.OpenRecipes(nil, "") end },
    { key = "gold", label = "Gold", icon = "gold", kind = "Account", module = "gold", art = 7963782, open = function() CF.Open("gold") end, line = GoldLine },
    { key = "ledger", label = "Market ledger", icon = "list", kind = "Market", module = "market", feature = "ledger", art = 7963781, open = function() CF.Market.OpenBook("ledger") end },
    { key = "prices", label = "Price graph", icon = "market", kind = "Market", module = "market", feature = "charts", art = 7963782, open = function() CF.Market.OpenBook("chart") end },
    { key = "stash", label = "Find an item", icon = "stash", kind = "Account", module = "stash", art = 7963777, open = function() CF.Open("stash", "search") end },
    { key = "sets", label = "Gear sets", icon = "gear", kind = "Gear", module = "gear", art = 7963782, open = function() CF.Open("gear", "sets") end },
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
-- Pieces
---------------------------------------------------------------------------
local function Star(parent, size)
    local b = W.IconButton(parent, "star", size, function(self) Flip(self.key) end)
    W.Tooltip(b, "Keep it at the top of this page: up to three.")
    function b:Set(key)
        self.key = key
        local on = Pinned(key)
        W.SetIcon(self.icon, on and "starred" or "star")
        if on then self:Tint(1, 0.76, 0.3) else self:Tint(0.42, 0.46, 0.51) end
    end
    return b
end

local function MakeCard(parent)
    local c = CreateFrame("Button", nil, parent, "BackdropTemplate")
    c:SetHeight(CARD)
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.22, 0.22, 0.22, 1)
    c.art = W.Art(c, "left")
    local top = W.AccentTexture(c)
    top:SetHeight(2)
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    c.kind = W.AccentText(c, 10)
    c.kind:SetPoint("TOPLEFT", 14, -16)
    c.title = W.Text(c, 18, 1, 1, 1, "title")
    c.title:SetPoint("TOPLEFT", 14, -30)
    c.title:SetPoint("TOPRIGHT", -34, -30)
    c.line = W.Text(c, 11, 0.7, 0.73, 0.77)
    c.line:SetPoint("TOPLEFT", 14, -57)
    c.line:SetPoint("TOPRIGHT", -14, -57)
    c.track = c:CreateTexture(nil, "ARTWORK")
    c.track:SetColorTexture(1, 1, 1, 0.1)
    c.track:SetHeight(3)
    c.track:SetPoint("BOTTOMLEFT", 14, 14)
    c.track:SetPoint("BOTTOMRIGHT", -14, 14)
    c.fill = W.AccentTexture(c)
    c.fill:SetHeight(3)
    c.fill:SetPoint("BOTTOMLEFT", 14, 14)
    c.star = Star(c, 24)
    c.star:SetPoint("TOPRIGHT", -8, -10)
    local hl = c:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.04)
    c:SetScript("OnClick", function(self) Open(self.w) end)
    c:SetScript("OnHide", function(self) self.painted = nil; self.art:Set(nil) end)
    return c
end

local function FillCard(c, w)
    c.w = w
    c.kind:SetText(w.kind:upper())
    c.title:SetText(W.Title(w.label))
    c.star:Set(w.key)
    local ok = Ready(w)
    local line, part
    if ok and w.line then
        local fine, a, b = CF.Try("home " .. w.key, w.line)
        if fine then line, part = a, b end
    end
    c.line:SetText(not ok and C(YELLOW, "Click to switch it on") or line or "Click to open")
    c.track:SetShown(part ~= nil)
    c.fill:SetShown(part ~= nil and part > 0)
    if part and part > 0 then c.fill:SetWidth(math.max(1, (c:GetWidth() - 28) * math.min(1, part))) end
    local look = w.art .. ":" .. math.floor(c:GetWidth())
    if c.painted ~= look and c:IsVisible() then
        c.painted = look
        c.art:Set(W.Screen(w.art), c:GetWidth(), CARD, 0.55)
    end
end

local function MakeRow(parent, w)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    r:SetHeight(ROW)
    W.Flat(r, 0.1, 0.1, 0.1, 1, 0.14, 0.14, 0.14, 1)
    r.w = w
    r.icon = W.Icon(r, w.icon, 18)
    r.icon:SetPoint("LEFT", 13, 0)
    r.text = W.Text(r, 13)
    r.text:SetPoint("LEFT", 42, 0)
    r.text:SetText(w.label)
    W.Note(w.label)
    r.star = Star(r, 24)
    r.star:SetPoint("RIGHT", -8, 0)
    r.go = W.Icon(r, "right", 12, 0.6, 0.63, 0.67)
    r.go:SetPoint("RIGHT", -42, 0)
    r.state = W.Text(r, 11, 0.5, 0.53, 0.57)
    r.state:SetPoint("RIGHT", r.go, "LEFT", -8, 0)
    r.state:SetJustifyH("RIGHT")
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    r:SetScript("OnClick", function() Open(w) end)
    return r
end

-- Your class's tools: a line for each page of its module, with the switches on it.
local function ClassSwitches()
    local list, m = {}, Mod("class")
    for _, f in ipairs(m and m.features or {}) do list[#list + 1] = f end
    return list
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
        f:SetWidth(width)
    end

    local pins, shown = Pins(), 0
    local third = math.floor((w - 2 * (GAP + 2)) / MOST)
    p.pinned.hint:SetShown(#pins == 0)
    Place(p.pinned, 0, w); y = y + 28
    for i, c in ipairs(p.cards) do
        local pin = pins[i] and byKey[pins[i]]
        c:SetShown(pin ~= nil)
        if pin then
            Place(c, shown * (third + GAP + 2), third)
            FillCard(c, pin)
            shown = shown + 1
        end
    end
    y = y + (shown > 0 and CARD or 20) + 18

    Place(p.windows, 0, w); y = y + 28
    local cols = w >= 560 and 2 or 1
    local cell = math.floor((w - (cols - 1) * GAP) / cols)
    for i, r in ipairs(p.rows) do
        local col = (i - 1) % cols
        Place(r, col * (cell + GAP), cell)
        if col == cols - 1 or i == #p.rows then y = y + ROW + 4 end
    end
    y = y + 16

    local class = #p.switches > 0
    p.class:SetShown(class)
    if class then
        Place(p.class, 0, w); y = y + 36
        for i, s in ipairs(p.switches) do
            local col = (i - 1) % cols
            Place(s, col * (cell + GAP), cell)
            if col == cols - 1 or i == #p.switches then y = y + ROW + 4 end
        end
    end
    p.scroll:SetContentHeight(y + 8)
end

function H.Build(p)
    p.scroll = W.Scroll(p)
    p.scroll:SetAllPoints(p)
    local body = p.scroll.body
    p.pinned = W.Section(body, "Pinned")
    p.pinned.hint = W.Text(body, 12, 0.6, 0.63, 0.67)
    p.pinned.hint:SetPoint("TOPLEFT", 0, -30)
    p.pinned.hint:SetText("Click a star below to keep up to three here.")
    p.cards = {}
    for i = 1, MOST do p.cards[i] = MakeCard(body) end

    p.windows = W.Section(body, "Open a window")
    p.rows = {}
    for _, w in ipairs(H.WINDOWS) do if CF.modules[w.module] then p.rows[#p.rows + 1] = MakeRow(body, w) end end

    -- Your class, in its color
    local name, token = UnitClass("player")
    local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token] or { r = 0.6, g = 0.7, b = 0.8 }
    p.class = CreateFrame("Button", nil, body)
    p.class:SetHeight(28)
    local back = p.class:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetTexture(W.WHITE)
    if CreateColor then back:SetGradient("HORIZONTAL", CreateColor(c.r, c.g, c.b, 0.28), CreateColor(c.r, c.g, c.b, 0.04)) end
    local under = p.class:CreateTexture(nil, "ARTWORK")
    under:SetColorTexture(c.r, c.g, c.b, 0.9)
    under:SetHeight(1)
    under:SetPoint("BOTTOMLEFT")
    under:SetPoint("BOTTOMRIGHT")
    local text = W.Text(p.class, 13, c.r, c.g, c.b)
    text:SetPoint("LEFT", 12, 0)
    text:SetText(name or "Your class")
    local all = W.Text(p.class, 11, 0.6, 0.63, 0.67)
    all:SetPoint("RIGHT", -12, 0)
    all:SetText("All its settings")
    p.class:SetScript("OnClick", function() CF.Open("class") end)
    p.switches = {}
    for _, f in ipairs(ClassSwitches()) do
        local r = CreateFrame("Button", nil, body, "BackdropTemplate")
        r:SetHeight(ROW)
        W.Flat(r, 0.1, 0.1, 0.1, 1, 0.14, 0.14, 0.14, 1)
        r.check = W.Check(r, "", function() return f.db and f.db.on end, function(v) f:Set(v) end)
        r.check:SetPoint("RIGHT", -12, 0)
        r.text = W.Text(r, 13)
        r.text:SetPoint("LEFT", 13, 0)
        r.text:SetPoint("RIGHT", r.check, "LEFT", -10, 0)
        r.text:SetText(f.label)
        local hl = r:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.04)
        r:SetScript("OnClick", function() CF.Open("class", f.page) end)
        if f.tip then W.Tooltip(r, f.tip) end
        p.switches[#p.switches + 1] = r
    end
    body:HookScript("OnSizeChanged", function(_, w) if w ~= p.width then p.width = w; Layout(p) end end)
    Layout(p)
end

function H.Refresh(p)
    Layout(p)
    for _, r in ipairs(p.rows) do
        local ok, why = Ready(r.w)
        r.star:Set(r.w.key)
        local c = ok and 0.92 or 0.5
        r.text:SetTextColor(c, c, c)
        if ok then r.icon:SetVertexColor(unpack(W.TEXT2)) else r.icon:SetVertexColor(0.42, 0.46, 0.51) end
        r.state:SetText(ok and "" or C(GREY, why))
    end
    for _, s in ipairs(p.switches) do s.check.Refresh() end
end
