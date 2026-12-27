-- Bag Windows: the bag window, and the shell and search every window here shares.
--
--   local s = G.NewShell(key, {      a window with a title bar to drag, a close button and a place in /cf move
--       name     global frame name, so Escape closes it
--       label    its name in /cf move
--       title    text in the title bar
--       default  { point, relPoint, x, y }
--       active   fn: false leaves it out of /cf move
--       onShow, onHide   fn(); onHide not when only the whole interface was hidden
--   })
--   s:Show(), s:Hide(), s:IsShown()       s is a plain frame; put everything on s.body
--   s:Style({ theme = "auto" or a theme's key, alpha = 0..1, scale = 1 })
--   s:Fit(width, height)     the size of what's in it, title bar and edges not counted. Never taller than the screen
--   s:AddButton(text, width, tip, onClick)     in the title bar, from the right
--   s.TOP, s.PAD             where the content starts: SetPoint("TOPLEFT", s.body, "TOPLEFT", s.PAD, -s.TOP)
--
--   G.SearchBox(parent, width)     a search box; all of them show the same search
--   G.SetSearch(text)              dims what doesn't match in every grid; "" ends it
--   G.Matcher(text)                fn(item) for a search, nil for an empty one
--   G.OpenBags(), G.CloseBags(), G.ToggleBags()     do nothing while our bag window is off or gives way
--   G.BagsBlocked()                why ours stay shut ("Bagnon shows your bags"), or nil. The bank asks this too
--   G.OnClose(fn)                  fn() after the bag window closed
--
-- The game's bag functions still run and still decide what's open; the frames they open are parked on a hidden
-- frame of ours, and our window follows them a moment later. So the bag keys work in combat, vendors and the mail
-- open the bags as always, and nothing of the game's is replaced. Only Hide() is ever called on those frames.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local W, D, Plain = CF.W, CF.Display, CF.Plain

local function Say(msg) CF.Print(msg, M.title) end
local function MoneyText(c) return CF.Loot and CF.Loot.Money and CF.Loot.Money(c) or GetCoinTextureString(c) end

---------------------------------------------------------------------------
-- The shell
---------------------------------------------------------------------------
local PAD, TOP, EDGE = 8, 34, 8
local Shell = {}

function Shell:Style(opts)
    for k, v in pairs(opts) do self.look[k] = v end
    local o, look = self.look, D.Look()
    local bg, border, accent = look.bg, look.border, look.accent
    if o.theme and o.theme ~= "auto" then
        local t = CF.Themes.Get(o.theme)
        bg, border, accent = t.bg, t.border, t.accent
    end
    W.Paint(self.body, bg[1], bg[2], bg[3], o.alpha or 0.9, border[1], border[2], border[3], 1)
    self.line:SetColorTexture(accent[1], accent[2], accent[3], 0.6)
    D.SetFont(self.title, look, 13)
    self:Fit()
end

function Shell:Fit(w, h)
    self.w, self.h = w or self.w, h or self.h
    if not self.w then return end
    local full, tall = self.w + PAD * 2, self.h + TOP + EDGE
    local scale = self.look.scale or 1
    scale = math.min(scale, UIParent:GetHeight() * 0.94 / tall, UIParent:GetWidth() * 0.98 / full)
    self.body:SetScale(scale)
    self.body:SetSize(full, tall)
    self:SetSize(full * scale, tall * scale)
end

function Shell:AddButton(text, width, tip, onClick)
    local b = W.Button(self.body, text, width, 20, onClick)
    b:SetFrameLevel(self.body:GetFrameLevel() + 5)      -- over the part you drag
    if tip then W.Tooltip(b, tip) end
    self.tools[#self.tools + 1] = b
    self:Tools()
    return b
end

-- Title bar buttons from the right; hidden ones leave no gap (call it after showing or hiding one).
function Shell:Tools()
    local x = -PAD
    for _, b in ipairs(self.tools) do
        if b:IsShown() then
            b:ClearAllPoints()
            b:SetPoint("TOPRIGHT", self.body, "TOPRIGHT", x, -6)
            x = x - b:GetWidth() - 4
        end
    end
    self.title:SetPoint("TOPRIGHT", self.body, "TOPRIGHT", x, -9)
end

local function SavePlace(self)
    local x, y, w, h = self:GetRect()
    if not x then return end
    CF.db.layout = CF.db.layout or {}
    local s = CF.db.layout
    s.points = s.points or {}
    local pt = { CF.Layout.Anchor(x, y, w, h, UIParent:GetWidth(), UIParent:GetHeight(), 1, "BOTTOM") }
    s.points[self.key] = pt
    self:ClearAllPoints()
    self:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
end

function G.NewShell(key, def)
    local s = CreateFrame("Frame", def.name, UIParent)
    for k, fn in pairs(Shell) do s[k] = fn end
    s.key, s.PAD, s.TOP, s.look, s.tools = "bags." .. key, PAD, TOP, {}, {}
    s:SetSize(300, 200)
    s:SetFrameStrata("MEDIUM")
    s:SetToplevel(true)
    s:SetClampedToScreen(true)
    s:SetMovable(true)
    s:Hide()
    s.body = CreateFrame("Frame", nil, s, "BackdropTemplate")
    s.body:SetPoint("TOPLEFT", s, "TOPLEFT")
    s.body:EnableMouse(true)
    local bar = CreateFrame("Frame", nil, s.body)
    bar:SetPoint("TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", 0, 0)
    bar:SetHeight(TOP - 4)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    local moving = false
    bar:SetScript("OnDragStart", function() moving = true; s:StartMoving() end)
    local function Drop()
        if not moving then return end
        moving = false
        s:StopMovingOrSizing()
        s:SetUserPlaced(false)
        SavePlace(s)
    end
    bar:SetScript("OnDragStop", Drop)
    s.title = W.Text(s.body, 13, 1, 1, 1)
    s.title:SetPoint("TOPLEFT", s.body, "TOPLEFT", PAD + 2, -9)
    s.title:SetJustifyH("LEFT")
    s.title:SetWordWrap(false)
    s.title:SetText(W.Title(def.title))
    s.line = s.body:CreateTexture(nil, "ARTWORK")
    s.line:SetHeight(1)
    s.line:SetPoint("TOPLEFT", 1, -(TOP - 5))
    s.line:SetPoint("TOPRIGHT", -1, -(TOP - 5))
    s:AddButton("x", 20, nil, function() s:Hide() end)
    s:SetScript("OnShow", function() if def.onShow then CF.Try(def.label, def.onShow) end end)
    s:SetScript("OnHide", function(self)
        Drop()
        if not self:IsShown() and def.onHide then CF.Try(def.label, def.onHide) end
    end)
    if def.name then tinsert(UISpecialFrames, def.name) end
    CF.Layout.Register(s.key, { frame = s, label = def.label, default = def.default, place = true, fixedSize = true, edge = "BOTTOM", active = def.active })
    W.OnSkinChanged(function() s:Style({}) end)
    return s
end

---------------------------------------------------------------------------
-- Searching
---------------------------------------------------------------------------
local boxes, search, answered = {}, "", nil

local QUALITY = { grey = 0, gray = 0, poor = 0, white = 1, common = 1, green = 2, uncommon = 2, blue = 3, rare = 3, purple = 4, epic = 4, orange = 5, legendary = 5 }
local WORDS = {
    boe = function(i) return i.bind == 2 and not i.bound end,
    bop = function(i) return i.bind == 1 end,
    bound = function(i) return i.bound end,
    soulbound = function(i) return i.bound end,
    quest = function(i) return i.quest or i.bind == 4 or i.class == 12 end,
    junk = function(i) return i.junk or CF.Loot and CF.Loot.Marks and CF.Loot.Marks.Get("junk", i.id) or false end,
    new = function(i) return i.new end,
    gear = function(i) return i.equip ~= nil and i.equip ~= "INVTYPE_BAG" end,
    set = function(i) return i.set ~= nil end,
}
local COMPARE = {
    [">"] = function(a, b) return a > b end, ["<"] = function(a, b) return a < b end, ["="] = function(a, b) return a == b end,
    [">="] = function(a, b) return a >= b end, ["<="] = function(a, b) return a <= b end,
}

local function Word(w)
    if WORDS[w] then return WORDS[w] end
    if QUALITY[w] then local q = QUALITY[w]; return function(i) return i.quality == q end end
    local sign, n = w:match("^([<>]=?)(%d+)$")
    if not sign then sign, n = w:match("^(=)(%d+)$") end
    if sign then
        local is = COMPARE[sign]
        n = tonumber(n)
        return function(i) return i.equip ~= nil and i.level ~= nil and is(i.level, n) end
    end
end

-- What the game's own search says, once it has answered this one.
local function GameFinds(item, text)
    if answered ~= text or not item.bag or G.Item(item.bag, item.slot) ~= item then return false end       -- bags and bank only
    local info = C_Container.GetContainerItemInfo(item.bag, item.slot)
    local out = info and info.isFiltered
    return info ~= nil and not CF.IsSecret(out) and out == false
end

local function Parse(text)
    local tests, rest = {}, {}
    for w in text:lower():gmatch("%S+") do
        local no, bare = w:match("^(!)(.+)$")
        local fn = Word(bare or w)
        if fn and no then tests[#tests + 1] = function(i) return not fn(i) end
        elseif fn then tests[#tests + 1] = fn
        else rest[#rest + 1] = w end
    end
    return tests, table.concat(rest, " ")
end

function G.Matcher(text)
    text = strtrim(text or "")
    if text == "" then return nil end
    local tests, words = Parse(text)
    return function(item)
        for _, fn in ipairs(tests) do if not fn(item) then return false end end
        if words == "" then return true end
        for _, k in ipairs({ "name", "kind", "subkind", "set" }) do
            local v = item[k]
            if v and v:lower():find(words, 1, true) then return true end
        end
        return GameFinds(item, words)
    end
end

function G.SetSearch(text)
    text = text or ""
    if text == search then return end
    search = text
    local _, words = Parse(text)
    answered, G.found = nil, G.Matcher(text)
    if C_Container.SetItemSearch then C_Container.SetItemSearch(words) end      -- so other windows and addons follow
    for _, box in ipairs(boxes) do if box:GetText() ~= text then box:SetText(text) end end
    G.EachGrid(function(g) g:Search(G.found) end)
end
CF.On("INVENTORY_SEARCH_UPDATE", function()
    local _, words = Parse(search)
    if words == "" then return end
    answered = words
    G.EachGrid(function(g) g:Search(G.found) end)
end)

function G.SearchBox(parent, width)
    local box = W.EditBox(parent, width, "Search: name, boe, quest, >60", function(text) G.SetSearch(text) end)
    box:SetHeight(20)
    box:SetText(search)
    boxes[#boxes + 1] = box
    box:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    W.Tooltip(box, "A name or a kind of item, or any of these words:\nboe, bound, quest, junk, new, gear, set\ngrey, green, blue, epic\n>60, <40, =55 (item level)\n"
        .. "Put ! before a word for everything else.")
    return box
end

---------------------------------------------------------------------------
-- What's shown
---------------------------------------------------------------------------
local LAST = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
local PLAIN_BAGS = NUM_BAG_SLOTS or 4
local FAMILY = { [1] = "Quiver", [2] = "Ammo pouch", [4] = "Soul bag", [8] = "Leatherworking bag", [16] = "Inscription bag", [32] = "Herb bag",
    [64] = "Enchanting bag", [128] = "Engineering bag", [256] = "Keyring", [512] = "Gem bag", [1024] = "Mining bag" }

local feature
local win, grid
local list, order = {}, {}

local function Bags()
    wipe(list)
    for bag = 0, LAST do list[#list + 1] = bag end
    if feature:Opt("keyring") and G.Slots(G.KEYRING) > 0 then list[#list + 1] = G.KEYRING end
    return list
end

-- The section of a bag that only takes some things, nil for the others.
local function Special(bag)
    if bag == G.KEYRING then return "bag:256" end
    local family = G.Family(bag)
    if family ~= 0 then return "bag:" .. family end
    if bag > PLAIN_BAGS then return "bag:reagents" end
end

local function SectionAt(bag, _, item)
    local how = feature:Opt("special")
    local own = (bag == G.KEYRING or how ~= "MIX") and Special(bag)
    if own then
        if how == "HIDE" and bag ~= G.KEYRING then return nil end
        return own
    end
    if not feature:Opt("byType") then return "all" end
    if not item then return "empty" end
    return G.SectionOf(item)
end

local function Order()
    wipe(order)
    if feature:Opt("byType") then
        for _, s in ipairs(G.Sections()) do order[#order + 1] = s end
        order[#order + 1] = { key = "empty", label = "Empty", folded = G.Folded("empty") }
    else order[1] = { key = "all" } end
    local seen = {}
    for _, bag in ipairs(list) do
        local key = Special(bag)
        if key and not seen[key] then
            seen[key] = true
            order[#order + 1] = { key = key, label = FAMILY[tonumber(key:match("%d+$"))] or key == "bag:reagents" and "Reagent bag" or "Special bag", folded = G.Folded(key) }
        end
    end
    return order
end

---------------------------------------------------------------------------
-- The bags themselves
---------------------------------------------------------------------------
local bagRow
local ICON = 30

local function InventorySlot(bag) return bag > 0 and C_Container.ContainerIDToInventoryID(bag) or nil end

local function BagIcon(i)
    local b = CreateFrame("Button", nil, bagRow, "BackdropTemplate")
    bagRow.icons[i] = b
    b:SetSize(ICON, ICON)
    W.Paint(b, 0.08, 0.08, 0.08, 1, 0, 0, 0, 1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 1, -1)
    b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.free = b:CreateFontString(nil, "OVERLAY")
    b.free:SetPoint("BOTTOMRIGHT", -2, 2)
    b:RegisterForDrag("LeftButton")
    b:RegisterForClicks("LeftButtonUp")
    local function Put()
        if not CursorHasItem() then return false end
        if b.bag == 0 then if PutItemInBackpack then PutItemInBackpack() end
        elseif b.bag == G.KEYRING then if PutKeyInKeyRing then PutKeyInKeyRing() end
        elseif PutItemInBag then PutItemInBag(InventorySlot(b.bag)) end
        return true
    end
    b:SetScript("OnReceiveDrag", Put)
    b:SetScript("OnDragStart", function()
        if b.bag > 0 and PickupBagFromSlot and not InCombatLockdown() then PickupBagFromSlot(InventorySlot(b.bag)) end
    end)
    b:SetScript("OnClick", function()
        if Put() then return end
        bagRow.pinned = bagRow.pinned ~= b.bag and b.bag or nil
        grid:Highlight(bagRow.pinned)
    end)
    b:SetScript("OnEnter", function()
        grid:Highlight(b.bag)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        local inv = InventorySlot(b.bag)
        if b.bag == 0 then GameTooltip:SetText(BACKPACK_TOOLTIP or "Backpack", 1, 1, 1)
        elseif b.bag == G.KEYRING then GameTooltip:SetText(KEYRING or "Keyring", 1, 1, 1)
        elseif not (GetInventoryItemID("player", inv) and GameTooltip:SetInventoryItem("player", inv)) then GameTooltip:SetText("No bag here", 1, 1, 1) end
        GameTooltip:AddLine("Click: light up what's in it" .. (b.bag > 0 and "\nDrag: take the bag off. Drop a bag here to put it on" or ""), 0.4, 0.8, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() grid:Highlight(bagRow.pinned); GameTooltip_Hide() end)
    return b
end

local function DrawBags()
    if not bagRow:IsShown() then return end
    local n = 0
    for bag = 0, LAST + 1 do
        if bag > LAST then bag = G.KEYRING end
        if bag ~= G.KEYRING or feature:Opt("keyring") and G.Slots(bag) > 0 then
            n = n + 1
            local b = bagRow.icons[n] or BagIcon(n)
            b.bag = bag
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", (n - 1) * (ICON + 4), 0)
            local inv = InventorySlot(bag)
            local size = G.Slots(bag)
            b.icon:SetTexture(bag == 0 and "Interface\\Icons\\INV_Misc_Bag_08" or bag == G.KEYRING and "Interface\\Icons\\INV_Misc_Key_14"
                or Plain(GetInventoryItemTexture("player", inv)) or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag")
            D.SetFont(b.free, D.Look(), 11, "OUTLINE")
            local free = 0
            for slot = 1, size do if not G.Item(bag, slot) then free = free + 1 end end
            b.free:SetText(size > 0 and free or "")
            b:Show()
        end
    end
    for i = n + 1, #bagRow.icons do bagRow.icons[i]:Hide() end
end

---------------------------------------------------------------------------
-- Money
---------------------------------------------------------------------------
local function MoneyTip(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
    GameTooltip:SetText("Money", 1, 1, 1)
    local gold = CF.modules.gold
    local known = gold and gold.running and gold.Characters and gold.Characters() or {}
    local sum, n = 0, 0
    for _, c in ipairs(known) do
        if c.money and (not gold.SideSel or gold.CharMatches(c.key, gold.SideSel())) then
            sum, n = sum + c.money, n + 1
            if n <= 15 then
                local col = c.class and RAID_CLASS_COLORS[c.class]
                GameTooltip:AddDoubleLine(gold.CharName(c.key), MoneyText(c.money), col and col.r or 1, col and col.g or 1, col and col.b or 1, 1, 1, 1)
            end
        end
    end
    if n > 15 then GameTooltip:AddLine(("and %d more"):format(n - 15), 0.6, 0.6, 0.6) end
    if n > 1 then GameTooltip:AddDoubleLine("Together", MoneyText(sum), 1, 0.82, 0, 1, 1, 1) end
    if n == 0 then GameTooltip:AddDoubleLine("This character", MoneyText(Plain(GetMoney()) or 0), 0.8, 0.8, 0.8, 1, 1, 1) end
    GameTooltip:Show()
end

---------------------------------------------------------------------------
-- Building it
---------------------------------------------------------------------------
local closers = {}
function G.OnClose(fn) closers[#closers + 1] = fn end
local ShutGame

local function Foot()
    local free, all = 0, 0
    for bag = 0, LAST do
        if not Special(bag) then
            for slot = 1, G.Slots(bag) do
                all = all + 1
                if not G.Item(bag, slot) then free = free + 1 end
            end
        end
    end
    win.free:SetText(("%d of %d free"):format(free, all))
    if free == 0 and all > 0 then win.free:SetTextColor(1, 0.35, 0.35) else win.free:SetTextColor(0.75, 0.75, 0.75) end
    win.money.text:SetText(MoneyText(Plain(GetMoney()) or 0))
end

local function Dock(on)
    if CF.Loot and CF.Loot.DockRow then CF.Loot.DockRow(on and feature:Opt("dock") and win or nil) end
end

local function Fit(w, h)
    local y = TOP + 24
    bagRow:SetShown(feature:Opt("bagRow"))
    if bagRow:IsShown() then y = y + ICON + 6 end
    grid:ClearAllPoints()
    grid:SetPoint("TOPLEFT", win.body, "TOPLEFT", PAD, -y)
    win:Fit(w, h + y - TOP + 22)
    Foot()
    DrawBags()
end

local function Apply()
    local f, d = feature, grid.def
    d.columns, d.size, d.gap = f:Opt("columns"), f:Opt("size"), f:Opt("gap")
    d.foldEmpty, d.pack, d.bottom, d.glow = f:Opt("foldEmpty"), f:Opt("pack"), f:Opt("bottom"), f:Opt("glow")
    d.inline = not f:Opt("byType")
    local sorting = CF:Feature("bags", "sorting")
    win.sort:SetShown(sorting and sorting.active or false)
    win.fresh:SetShown(f:Opt("byType"))
    win:Tools()
    win:Style({ theme = f:Opt("theme"), alpha = f:Opt("alpha") / 100, scale = f:Opt("scale") / 100 })
end

-- For Sections.lua and Sort.lua: something the window shows has changed.
function G.Redo()
    if not (win and feature.active) then return end
    Apply()
    if win:IsShown() or not InCombatLockdown() then grid:Layout() end
end

local function Build()
    win = G.NewShell("window", {
        name = "ConvrgeForeverBagWindow", label = "Bags", title = "Bags", default = { "BOTTOMRIGHT", "BOTTOMRIGHT", -40, 90 },
        active = function() return feature.active and not feature.blocked end,
        onShow = function()
            PlaySound(SOUNDKIT.IG_BACKPACK_OPEN)
            Foot()
            DrawBags()
            Dock(true)
        end,
        onHide = function()
            PlaySound(SOUNDKIT.IG_BACKPACK_CLOSE)
            feature.mine, want = nil, false
            ShutGame()
            Dock(false)
            bagRow.pinned = nil
            grid:Highlight(nil)
            G.SetSearch("")
            for _, fn in ipairs(closers) do CF.Try("bags closed", fn) end
        end,
    })
    win:AddButton("Options", 56, nil, function() CF.Open("bags", "window") end)
    win:AddButton("Bags", 40, "Your bags themselves: take one off, put one on, or light up what's in it.", function()
        feature:SetOpt("bagRow", not feature:Opt("bagRow"))
    end)
    win.sort = win:AddButton("Sort", 40, "Tidies up your bags. How is set under Sections & sorting.", function() G.Sort("bags") end)
    win.search = G.SearchBox(win.body, 100)
    win.search:SetPoint("TOPLEFT", win.body, "TOPLEFT", PAD, -TOP)
    win.search:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", -PAD - 92, -TOP)
    win.fresh = W.Button(win.body, "+ Section", 86, 20, function() G.NewSectionClick() end)
    win.fresh:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", -PAD, -TOP)
    win.fresh:SetScript("OnReceiveDrag", function() G.NewSectionClick() end)
    W.Tooltip(win.fresh, "Drop an item here for a new section with that item in it. Then drop more items on its title.")
    bagRow = CreateFrame("Frame", nil, win.body)
    bagRow:SetPoint("TOPLEFT", win.body, "TOPLEFT", PAD, -(TOP + 24))
    bagRow:SetSize(260, ICON)
    bagRow.icons = {}
    win.free = W.Text(win.body, 11)
    win.free:SetPoint("BOTTOMLEFT", PAD + 2, 9)
    win.money = CreateFrame("Frame", nil, win.body)
    win.money:SetSize(150, 16)
    win.money:SetPoint("BOTTOMRIGHT", -PAD, 7)
    win.money:EnableMouse(true)
    win.money.text = W.Text(win.money, 11, 1, 1, 1)
    win.money.text:SetPoint("RIGHT")
    win.money:SetScript("OnEnter", MoneyTip)
    win.money:SetScript("OnLeave", GameTooltip_Hide)
    grid = G.NewGrid(win.body, {
        bags = Bags, section = SectionAt, order = Order, onSize = Fit,
        onHeader = function(key, button, header) G.HeaderClick(key, button, header) end,
        onDrop = function(key, id) G.DropOnSection(key, id) end,
    })
    W.ApplySkin()
end

---------------------------------------------------------------------------
-- Following the game's bags
---------------------------------------------------------------------------
local OTHERS = { "EllesmereUIBags", "Bagnon", "Baganator", "ArkInventory", "AdiBags", "BetterBags", "Sorted" }
local hidden, homes, parked, want, soon

function G.BagsBlocked()
    for _, name in ipairs(OTHERS) do
        if CF.AddOnLoaded(name) then
            if name == "EllesmereUIBags" then
                local on = CF.Overlaps.Theirs(CF.Overlaps.Find("bagWindow"))
                return on and "EllesmereUI shows your bags" or "EllesmereUI's bags are only gone after a reload"
            end
            return name .. " shows your bags"
        end
    end
end

local function GameFrames()
    local t = { ContainerFrameCombinedBags }
    for i = 1, NUM_CONTAINER_FRAMES or 7 do t[#t + 1] = _G["ContainerFrame" .. i] end
    return t
end
local function GameOpen()
    for _, f in ipairs(GameFrames()) do if f:IsShown() then return true end end
    return false
end
function ShutGame()
    if not parked then return end
    for _, f in ipairs(GameFrames()) do if f:IsShown() then f:Hide() end end
end

local function CanShow() return not (InCombatLockdown() and win:IsProtected()) end
local function Follow()
    if soon then return end
    soon = true
    C_Timer.After(0, function()
        soon = nil
        if not (feature.active and parked) or want == win:IsShown() then return end
        if CanShow() then win:SetShown(want) else CF.AfterCombat("bag window", function() if feature.active and parked then win:SetShown(want) end end) end
    end)
end

-- Off the screen, with their strata and level kept for the way back.
local function Park()
    CF.AfterCombat("bag window park", function()
        if not feature.active or feature.blocked then return end
        if not hidden then
            hidden = CreateFrame("Frame", nil, UIParent)
            hidden:SetAllPoints(UIParent)
            hidden:Hide()
        end
        homes = homes or {}
        local open = GameOpen()
        for _, f in ipairs(GameFrames()) do
            if f:GetParent() ~= hidden then
                homes[f] = homes[f] or { f:GetParent(), f:GetFrameStrata(), f:GetFrameLevel() }
                f:SetParent(hidden)
            end
        end
        if not parked then
            parked = true
            want = open
            Follow()
        end
    end)
end
local function Unpark()
    CF.AfterCombat("bag window park", function()
        if feature.active and not feature.blocked or not parked then return end
        parked = false
        for f, home in pairs(homes) do
            f:SetParent(home[1])
            f:SetFrameStrata(home[2])
            f:SetFrameLevel(home[3])
        end
    end)
end

-- Which of our switches a window that opens the bags goes by.
local OPENERS = { MerchantFrame = "atVendor", MailFrame = "atMail", BankFrame = "atBank", GuildBankFrame = "atBank", AuctionHouseFrame = "atAuction", TradeFrame = "atTrade" }

local function Hooks(f)
    local function Same()
        if not parked then return end
        want = GameOpen() or f.mine and win:IsShown() or false
        Follow()
    end
    -- One press is one change, however many of its bags the game had open.
    local function Toggle()
        if not parked then return end
        if win:IsShown() then want = false; f.mine = nil; ShutGame() else want = GameOpen() end
        Follow()
    end
    for _, name in ipairs({ "OpenBag", "OpenBackpack", "CloseBag", "CloseBackpack", "CloseAllBags" }) do f:Hook(nil, name, Same) end
    for _, name in ipairs({ "ToggleAllBags", "ToggleBackpack", "ToggleBag" }) do f:Hook(nil, name, Toggle) end
    f:Hook(nil, "OpenAllBags", function(_, frame)
        if not parked then return end
        local opt = type(frame) == "table" and frame.GetName and OPENERS[frame:GetName() or ""]
        if opt and not f:Opt(opt) and not win:IsShown() then want = false; ShutGame(); return Follow() end
        Same()
    end)
    -- A window that fills the screen takes the game's bags along.
    f:Hook(nil, "ContainerFrame_SetFullScreenFrame", function() if parked then Park() end end)
    f:Hook(nil, "ContainerFrame_ClearFullScreenFrame", function() if parked then Park() end end)
end

local function Usable()
    if not feature.active then Say("The bag window is off. You can switch it on in /cf bags.") return false end
    if feature.blocked then Say(("Ours stays shut: %s."):format(feature.blocked)) return false end
    return parked or false
end
function G.OpenBags()
    if not Usable() or win:IsShown() then return end
    if not CanShow() then return Say("It can't be opened in combat this way. Your bag key works.") end
    want, feature.mine = true, true
    win:Show()
end
function G.CloseBags() if feature.active and win and win:IsShown() and CanShow() then want = false; win:Hide() end end
function G.ToggleBags() if feature.active and win and win:IsShown() then G.CloseBags() else G.OpenBags() end end
G.Command("open", G.ToggleBags, "/cf bags open")

local key = CreateFrame("Button", "ConvrgeForeverBags", UIParent)
key:SetScript("OnClick", function() CF.Try("bags", G.ToggleBags) end)
_G["BINDING_NAME_CLICK ConvrgeForeverBags:LeftButton"] = "Open our bag window"

local THEMES = { { "auto", "Like our other windows" } }
for _, t in ipairs(CF.Themes.list) do THEMES[#THEMES + 1] = { t.key, t.label } end

feature = CF:NewFeature("bags", {
    key = "bagWindow", page = "window", group = "Your bags", label = "One window for your bags",
    tip = "All your bags in one window, opened with your bag keys and by vendors, the mail and the bank as always. "
        .. "It stays shut while EllesmereUI or another bag addon shows your bags.",
    options = {
        { key = "byType", label = "In sections by type", default = true, tip = "Off: one grid in the order of your bags." },
        { key = "pack", label = "Small sections side by side", default = true, when = function(f) return f:Opt("byType") end },
        { key = "foldEmpty", label = "Empty slots as one slot with a number", default = true, tip = "You can still drop things on it." },
        { key = "bottom", label = "Fill from", kind = "choice", choices = { { false, "The top" }, { true, "The bottom" } }, default = false },
        { key = "columns", label = "Columns", kind = "stepper", min = 8, max = 30, step = 1, big = 4, default = 12 },
        { key = "size", label = "Slot size", kind = "stepper", min = 22, max = 56, step = 1, big = 6, default = 36 },
        { key = "gap", label = "Space between slots", kind = "stepper", min = 0, max = 12, step = 1, big = 4, default = 4 },
        { key = "keyring", label = "Show the keyring", default = true },
        { key = "special", label = "Quivers, soul bags and profession bags", kind = "choice", default = "OWN",
          choices = { { "OWN", "On their own" }, { "MIX", "With the rest" }, { "HIDE", "Hidden" } } },
        { key = "bagRow", label = "Show the bags themselves", default = false },
        { key = "glow", label = "Glow on new items", default = true },
        { key = "dock", label = "Bag space row under the window", default = true, tip = "The row of Loot & Bags, if you have it on." },
        { key = "atVendor", label = "Open at vendors", default = true },
        { key = "atMail", label = "Open at the mailbox", default = true },
        { key = "atBank", label = "Open at the bank", default = true },
        { key = "atAuction", label = "Open at the auction house", default = true },
        { key = "atTrade", label = "Open when trading", default = true },
        { key = "theme", label = "Colors", kind = "choice", choices = THEMES, default = "auto" },
        { key = "scale", label = "Window size (%)", kind = "stepper", min = 50, max = 150, step = 5, big = 20, default = 100 },
        { key = "alpha", label = "Background (%)", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 92 },
        { label = "Open it", kind = "button", width = 100, click = function() G.OpenBags() end },
    },
    events = {
        PLAYER_MONEY = function() if win and win:IsShown() then Foot() end end,
        BAG_UPDATE_DELAYED = function(f)
            if win and win:IsShown() and not f.footing then
                f.footing = true
                f:After(0.1, function() f.footing = nil; if win:IsShown() then Foot(); DrawBags() end end)
            end
        end,
        BAG_CONTAINER_UPDATE = function() if win and win:IsShown() then DrawBags() end end,
    },
    Enable = function(f)
        f.footing, f.mine = nil, nil
        f.blocked = G.BagsBlocked()
        if f.blocked then
            if M.db.blockedBy ~= f.blocked then Say(("Our bag window stays shut: %s."):format(f.blocked)) end       -- once, not every login
            M.db.blockedBy = f.blocked
            return
        end
        M.db.blockedBy = nil
        if not win then Build() end
        Apply()
        Hooks(f)
        Park()
        -- Made and laid out ahead, so the first look can be in the middle of a fight.
        f:After(3, function()
            grid:Warm()
            local ticker
            ticker = f:Every(1, function()
                if grid.warming or InCombatLockdown() then return end
                if not grid.laid then grid:Layout() end
                ticker:Cancel()
            end)
        end)
    end,
    Changed = function(f, option)
        if f.blocked or not win then return end
        if option == "dock" then Dock(win:IsShown()) end
        if option == "glow" then G.Glow(f:Opt("glow")) end
        G.Redo()
    end,
    Disable = function()
        if win then want = false; win:Hide() end
        Unpark()
    end,
})
