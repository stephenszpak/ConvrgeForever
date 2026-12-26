-- Bag windows: reading slots, and the one kind of item button every window here is made of.
--
-- Items
--   G.Item(bag, slot)        what's in a slot, or nil when it's empty. The same table until the slot
--                            changes, so comparing tables tells whether anything did. Fields:
--                            bag, slot, id, link, icon, name, count, stack (most in one stack), quality,
--                            level, need (level to use it), bind (1 pickup, 2 equip, 3 use, 4 quest),
--                            bound, locked, new, quest, questStart, class, sub, equip (an "INVTYPE_..." or
--                            nil), kind, subkind (class and subclass in words), set (names of the game's
--                            gear sets it's in), junk (grey and sells), noValue, loading (the game doesn't
--                            know it yet: name and the rest follow)
--   G.Slots(bag)             how many slots, the keyring included
--   G.Family(bag)            what a special bag takes (bits as in GetItemFamily), 0 for anything
--   G.Dirty(bag, slot)       read it again; for a bag whose changes the game doesn't tell. nil = all
--   G.KEYRING                the keyring's bag number
--
-- Grids
--   local grid = G.NewGrid(parent, {
--       bags     = { 0, 1, 2 } or fn returning such a list
--       columns, size, gap       numbers (12, 37, 4)
--       section  = fn(bag, slot, item) -> key; item nil = empty slot; nil or false: not shown.
--                  Left out: one plain grid without headers
--       order    = fn -> { { key, label, folded = true|nil, keep = true (shown even when empty) }, ... }
--                  sections not in it come last
--       foldEmpty = true         the empty slots of a section are one slot with their number on it
--       inline   = true          with section: empty slots stay in bag order between the items
--       pack     = true          small sections side by side
--       bottom   = true          fills from the bottom up
--       glow     = false         no glow on new items
--       onHeader = fn(key, button, header)       a header was clicked
--       onDrop   = fn(key, itemID)    an item was dropped on a header (it's off the cursor again)
--       onSize   = fn(width, height)  after a layout; the grid has set its own size already
--       other    = true          not the player's own bags or bank: left out of G.EachButton
--       read     = fn(bag, slot) -> item, slots = fn(bag) -> n     for what isn't a bag (default G.Item, G.Slots).
--                  read has to give the same table while nothing changed
--       make     = fn(holder, slot, bag) -> button    another kind of button (default the game's bag button)
--       cooldown = fn(bag, slot) -> start, duration, enable     (default the game's for bags)
--   })
--   grid.def                 change any of these, then:
--   grid:Layout()            everything again: after options, folding or another order
--   grid:Refresh()           only what changed. Runs by itself while the grid can be seen
--   grid:Search(fn)          fn(item) -> true for what matches, the rest is dimmed; nil: all shown
--   grid:Highlight(bag)      dims all but one bag; nil: back
--   grid:Button(bag, slot)   the button, shown or not, or nil when it was never needed
--   grid:Warm(perStep)       makes the buttons ahead of time, a few per frame, never in combat
--   grid.items, grid.free    how many slots are filled and free, as of the last layout or refresh
--
--   G.EachButton(fn)         fn(button, bag, slot) for every bag and bank button on screen
--   G.OnDraw(fn)             fn() after buttons changed, at most a few times a second
--   G.EachGrid(fn)           fn(grid) for every grid there is, on screen or not
--   G.Glow(on)               new items: nothing here has a glow when false
--
-- The buttons are the game's own (ContainerFrameItemButtonTemplate), one per slot for good: its parent's ID
-- is the bag and its ID the slot, so clicks, drags, splitting, selling and links run the game's code. What we
-- add is kept in a table of ours, never on the button. During combat, and while the mouse is over the grid,
-- nothing that's there moves: emptied slots stay, new items are added at the end, and the grid is laid out
-- again afterwards.

local _, CF = ...
local G = CF.Bags
local W, D, Plain = CF.W, CF.Display, CF.Plain

G.KEYRING = KEYRING_CONTAINER or -1

---------------------------------------------------------------------------
-- Reading slots
---------------------------------------------------------------------------
local cache, dirty, dirtySlot = {}, {}, {}      -- [bag][slot] = item or false; what to read again
local families = {}

function G.Slots(bag)
    if bag == G.KEYRING then return GetKeyRingSize and Plain(GetKeyRingSize()) or 0 end
    return Plain(C_Container.GetContainerNumSlots(bag)) or 0
end

function G.Family(bag)
    if bag == G.KEYRING then return 256 end
    local n = families[bag]
    if n == nil then
        local _, family = C_Container.GetContainerNumFreeSlots(bag)
        n = Plain(family) or 0
        families[bag] = n
    end
    return n
end

local function Yes(v) v = Plain(v); return v and true or false end

local function Read(bag, slot, old)
    local info = C_Container.GetContainerItemInfo(bag, slot)
    local id = info and Plain(info.itemID)
    if type(id) ~= "number" then return false end
    local link, count, quality = Plain(info.hyperlink), Plain(info.stackCount) or 1, Plain(info.quality)
    local locked, bound = Yes(info.isLocked), Yes(info.isBound)
    local new = C_NewItems and C_NewItems.IsNewItem and Yes(C_NewItems.IsNewItem(bag, slot)) or false
    local q = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
    local quest = q and (Yes(q.isQuestItem) or Plain(q.questID) ~= nil) or false
    local start = q and Plain(q.questID) ~= nil and not Yes(q.isActive) or false
    local set
    if C_Container.GetContainerItemEquipmentSetInfo then
        local is, names = C_Container.GetContainerItemEquipmentSetInfo(bag, slot)
        set = Yes(is) and (Plain(names) or "") or nil
    end
    if old and not old.loading and old.id == id and old.link == link and old.count == count and old.quality == quality and old.locked == locked
        and old.bound == bound and old.new == new and old.quest == quest and old.questStart == start and old.set == set then return old end
    local _, kind, subkind, equip, icon, class, sub = C_Item.GetItemInfoInstant(id)
    local name, _, _, base, need, _, _, stack, _, _, vendor, _, _, bind = C_Item.GetItemInfo(link or id)
    local level = C_Item.GetDetailedItemLevelInfo and link and Plain((C_Item.GetDetailedItemLevelInfo(link)))
    name = Plain(name)
    local item = { bag = bag, slot = slot, id = id, link = link, icon = Plain(info.iconFileID) or icon, name = name, count = count,
        stack = Plain(stack), quality = quality, level = level or Plain(base), need = Plain(need), bind = Plain(bind), bound = bound,
        locked = locked, new = new, quest = quest, questStart = start, class = class, sub = sub, kind = kind, subkind = subkind, set = set,
        equip = equip and equip ~= "" and equip ~= "INVTYPE_NON_EQUIP_IGNORE" and equip or nil,
        noValue = Yes(info.hasNoValue) }
    item.junk = quality == 0 and not item.noValue and vendor ~= 0
    if not name then
        item.loading = true
        if C_Item.RequestLoadItemDataByID and not (old and old.loading and old.id == id) then C_Item.RequestLoadItemDataByID(id) end
    end
    return item
end

local function ReadBag(bag)
    local c = cache[bag]
    if not c then c = {}; cache[bag] = c end
    dirty[bag], dirtySlot[bag], families[bag] = nil, nil, nil
    local n = G.Slots(bag)
    for slot = 1, n do c[slot] = Read(bag, slot, c[slot]) end
    for slot = n + 1, #c do c[slot] = nil end
    return c
end

function G.Item(bag, slot)
    local c = cache[bag]
    if not c or dirty[bag] then c = ReadBag(bag)
    elseif dirtySlot[bag] then
        for s in pairs(dirtySlot[bag]) do if c[s] ~= nil then c[s] = Read(bag, s, c[s]) end end
        dirtySlot[bag] = nil
    end
    return c[slot] or nil
end

---------------------------------------------------------------------------
-- Telling the grids
---------------------------------------------------------------------------
local grids, drawn, waiting, cooling = {}, {}, false, false

local function Flush()
    waiting = false
    for _, g in ipairs(grids) do if g:IsVisible() then CF.Try("bag grid", g.Refresh, g) end end
end
local function Soon()
    if waiting then return end
    waiting = true
    C_Timer.After(0, Flush)
end

function G.Dirty(bag, slot)
    if not bag then for b in pairs(cache) do dirty[b] = true end
    elseif slot then
        dirtySlot[bag] = dirtySlot[bag] or {}
        dirtySlot[bag][slot] = true
    else dirty[bag] = true end
    Soon()
end

local telling = false
function G.OnDraw(fn) drawn[#drawn + 1] = fn end
local function Drawn()
    if telling or #drawn == 0 then return end
    telling = true
    C_Timer.After(0.15, function()
        telling = false
        for _, fn in ipairs(drawn) do CF.Try("bag marks", fn) end
    end)
end

local function All() G.Dirty() end
CF.On("BAG_UPDATE", function(bag) if Plain(bag) then G.Dirty(bag) else G.Dirty() end end)
CF.On("ITEM_LOCK_CHANGED", function(bag, slot) if Plain(slot) then G.Dirty(bag, slot) end end)
CF.On("GET_ITEM_INFO_RECEIVED", function(id)
    for bag, c in pairs(cache) do
        for slot, item in pairs(c) do if item and item.loading and item.id == id then G.Dirty(bag, slot) end end
    end
end)
for _, event in ipairs({ "BAG_CONTAINER_UPDATE", "BAG_NEW_ITEMS_UPDATED", "EQUIPMENT_SETS_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED",
    "PLAYER_ENTERING_WORLD" }) do CF.On(event, All) end
CF.On("BAG_UPDATE_COOLDOWN", function()
    if cooling then return end
    cooling = true
    C_Timer.After(0.05, function()
        cooling = false
        for _, g in ipairs(grids) do if g:IsVisible() then CF.Try("bag cooldowns", g.Cooldowns, g) end end
    end)
end)
CF.On("PLAYER_REGEN_ENABLED", function()
    for _, g in ipairs(grids) do if g.stale and g:IsVisible() then CF.Try("bag grid", g.Layout, g) end end
end)

---------------------------------------------------------------------------
-- One button. parts[button] = what we drew on it, and what it shows.
---------------------------------------------------------------------------
local parts = setmetatable({}, { __mode = "k" })
local glowing = true
local EMPTY = { 0.10, 0.10, 0.10, 0.75 }

local function MakeGame(holder, slot)
    local b = CreateFrame("ItemButton", nil, holder, "ContainerFrameItemButtonTemplate")
    b:SetID(slot)
    return b
end

-- No frames can be made or moved in combat if the game protects these.
local sample
local function Frozen()
    return InCombatLockdown() and sample ~= nil and sample.IsProtected and sample:IsProtected() and true or false
end

local function MakeParts(b)
    local p = {}
    parts[b] = p
    local own = b.GetNormalTexture and b:GetNormalTexture()
    if own and own.SetAlpha then own:SetAlpha(0) end
    for _, k in ipairs({ "NewItemTexture", "BattlepayItemTexture" }) do      -- the game hides these itself in its own bags
        if type(b[k]) == "table" then b[k]:Hide() end
    end
    p.edge = b:CreateTexture(nil, "BORDER", nil, 0)
    p.edge:SetAllPoints()
    p.back = b:CreateTexture(nil, "BORDER", nil, 1)
    p.back:SetPoint("TOPLEFT", 1, -1)
    p.back:SetPoint("BOTTOMRIGHT", -1, 1)
    p.icon = b:CreateTexture(nil, "BORDER", nil, 2)
    p.icon:SetPoint("TOPLEFT", 1, -1)
    p.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    p.over = CreateFrame("Frame", nil, b)       -- over the cooldown
    p.over:SetAllPoints()
    p.over:EnableMouse(false)
    p.count = p.over:CreateFontString(nil, "OVERLAY")
    p.count:SetPoint("BOTTOMRIGHT", -2, 2)
    p.cd = b.Cooldown
    if type(p.cd) ~= "table" then
        p.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
        p.cd:SetAllPoints()
    end
    p.over:SetFrameLevel((p.cd:GetFrameLevel() or b:GetFrameLevel()) + 2)
    -- The game drops the new mark as the mouse gets there; ours goes with it.
    b:HookScript("OnEnter", function()
        if p.glow and p.glow:IsShown() then p.glow:Hide(); if p.item then G.Dirty(p.item.bag, p.item.slot) end end
    end)
    return p
end

local function Glow(p, on)
    if not on then if p.glow then p.glow:Hide() end return end
    if not p.glow then
        p.glow = CreateFrame("Frame", nil, p.over)
        p.glow:SetAllPoints()
        p.glow:EnableMouse(false)
        local t = p.glow:CreateTexture(nil, "OVERLAY")
        t:SetPoint("TOPLEFT", -2, 2)
        t:SetPoint("BOTTOMRIGHT", 2, -2)
        t:SetTexture("Interface\\Buttons\\CheckButtonHilight")
        t:SetBlendMode("ADD")
        local a = p.glow:CreateAnimationGroup()
        a:SetLooping("BOUNCE")
        local fade = a:CreateAnimation("Alpha")
        fade:SetFromAlpha(1)
        fade:SetToAlpha(0.25)
        fade:SetDuration(0.8)
        p.glow:SetScript("OnShow", function() a:Play() end)
        p.glow:SetScript("OnHide", function() a:Stop() end)
        a:Play()
    end
    p.glow:Show()
end

function G.Glow(on)
    glowing = on
    for _, p in pairs(parts) do if p.item and p.item.new then Glow(p, on) end end
end

local function Cooldown(self, p, bag, slot)
    local start, duration, enable
    if p.item then start, duration, enable = (self.def.cooldown or C_Container.GetContainerItemCooldown)(bag, slot) end
    start, duration = Plain(start), Plain(duration)
    if start and duration and duration > 0 and start > 0 and Plain(enable) ~= 0 then
        p.cd:SetCooldown(start, duration)
        p.cd:Show()
        p.cooling = true
    elseif p.cooling ~= false then
        p.cooling = false
        p.cd:Hide()
    end
end

local function Color(quality)
    if quality and quality ~= 1 and C_Item.GetItemQualityColor then
        local r, g, b = C_Item.GetItemQualityColor(quality)
        if r then return r, g, b end
    end
end

-- free: the number of empty slots this one stands for.
local function Paint(self, p, item, free)
    p.item, p.free = item, free
    if item then
        p.icon:SetTexture(item.icon or 134400)
        p.icon:SetDesaturated(item.locked)
        p.icon:SetAlpha(item.locked and 0.5 or 1)
        p.icon:Show()
        p.count:SetText(item.count > 999 and ("%.1fk"):format(item.count / 1000) or item.count > 1 and item.count or "")
        p.count:SetTextColor(1, 1, 1)
    else
        p.icon:Hide()
        p.count:SetText(free and free > 1 and free or "")
        p.count:SetTextColor(0.6, 0.6, 0.6)
    end
    local r, g, b
    if item then
        if item.quest then r, g, b = 1, 0.82, 0.2 else r, g, b = Color(item.quality) end
    end
    if r then p.edge:SetColorTexture(r, g, b, 1) else p.edge:SetColorTexture(0, 0, 0, 0.9) end
    p.back:SetColorTexture(EMPTY[1], EMPTY[2], EMPTY[3], item and 1 or EMPTY[4])
    if item and item.quest and not p.quest then
        p.quest = p.over:CreateTexture(nil, "OVERLAY")
        p.quest:SetAllPoints()
        p.quest:SetTexture("Interface\\ContainerFrame\\UI-Icon-QuestBang")
    end
    if p.quest then p.quest:SetShown(item and item.questStart or false) end
    Glow(p, item and item.new and glowing and self.def.glow ~= false)
end

---------------------------------------------------------------------------
-- Grids
---------------------------------------------------------------------------
local Grid = {}
local HEADER = 18

function G.EachButton(fn)
    for _, g in ipairs(grids) do
        if g:IsVisible() and not g.def.other then
            for b, at in pairs(g.placed) do fn(b, at.bag, at.slot) end
        end
    end
end

function G.EachGrid(fn) for _, g in ipairs(grids) do fn(g) end end

function Grid:Bags()
    local bags = self.def.bags
    return type(bags) == "function" and bags() or bags
end

function Grid:Button(bag, slot) return self.buttons[bag] and self.buttons[bag][slot] end

-- The button for a slot, made if it's the first time; nil when it can't be made now.
local function Need(self, bag, slot)
    local b = self:Button(bag, slot)
    if b then return b end
    if Frozen() then return nil end
    local holder = self.holders[bag]
    if not holder then
        holder = CreateFrame("Frame", nil, self)
        holder:SetAllPoints()
        holder:SetID(bag)
        self.holders[bag], self.buttons[bag] = holder, {}
    end
    b = (self.def.make or MakeGame)(holder, slot, bag)
    sample = sample or b
    b:Hide()
    b:SetFrameLevel(holder:GetFrameLevel() + 1)
    self.at[b] = { bag = bag, slot = slot }
    self.buttons[bag][slot] = b
    MakeParts(b)
    return b
end

-- x and y from the top left, or from the bottom left when it fills upward.
local function Put(self, b, x, y, size)
    local p = parts[b]
    if p.x ~= x or p.y ~= y or p.up ~= self.up then
        p.x, p.y, p.up = x, y, self.up
        b:ClearAllPoints()
        if self.up then b:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", x, y) else b:SetPoint("TOPLEFT", self, "TOPLEFT", x, -y) end
    end
    if p.size ~= size or p.font ~= self.font then
        p.size, p.font = size, self.font
        b:SetSize(size, size)
        D.SetFont(p.count, D.Look(), math.max(9, math.floor(size * 0.36)), "OUTLINE")
    end
end

local function Dim(self, b, p, bag)
    local off = self.lit ~= nil and self.lit ~= bag or self.match ~= nil and not (p.item and self.match(p.item))
    local a = off and 0.22 or 1
    if p.alpha ~= a then p.alpha = a; b:SetAlpha(a) end
end

local function ShowSlot(self, bag, slot, item, free, x, y)
    local b = Need(self, bag, slot)
    if not b or Frozen() then self.stale = true return end
    local p = parts[b]
    Put(self, b, x, y, self.def.size or 37)
    if p.item ~= item or p.free ~= free or not p.done then
        p.done = true
        Paint(self, p, item, free)
        Cooldown(self, p, bag, slot)
        self.changed = true
    end
    Dim(self, b, p, bag)
    if not b:IsShown() then b:Show(); self.changed = true end
    self.placed[b] = self.at[b]
end

local function MakeHeader(self)
    local h = CreateFrame("Button", nil, self)
    h:SetHeight(HEADER)
    h.text = W.Text(h, 11, 0.8, 0.8, 0.8)
    h.text:SetPoint("TOPLEFT", 1, -3)
    h.text:SetPoint("TOPRIGHT", -2, -3)
    h.text:SetJustifyH("LEFT")
    h.text:SetWordWrap(false)
    h.line = h:CreateTexture(nil, "ARTWORK")
    h.line:SetHeight(1)
    h.line:SetPoint("BOTTOMLEFT", 0, 1)
    h.line:SetPoint("BOTTOMRIGHT", -4, 1)
    h:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local function Drop()
        local kind, id = GetCursorInfo()
        if kind ~= "item" or type(Plain(id)) ~= "number" or not self.def.onDrop then return false end
        ClearCursor()
        self.def.onDrop(h.key, id)
        return true
    end
    h:SetScript("OnReceiveDrag", Drop)
    h:SetScript("OnClick", function(_, button)
        if not Drop() and self.def.onHeader then self.def.onHeader(h.key, button, h) end
    end)
    h:SetScript("OnEnter", function()
        h.text:SetTextColor(1, 1, 1)
        if h.text:IsTruncated() then
            GameTooltip:SetOwner(h, "ANCHOR_TOP")
            GameTooltip:SetText(h.label, 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    h:SetScript("OnLeave", function() h.text:SetTextColor(0.8, 0.8, 0.8); GameTooltip_Hide() end)
    return h
end

local function Slots(self, bag) return (self.def.slots or G.Slots)(bag) end
local function ItemAt(self, bag, slot) return (self.def.read or G.Item)(bag, slot) end

local PLAIN = { { key = "all", plain = true } }
local function Keys(sec) return sec.key or sec[1], sec.label or sec[2] end

-- Everything from scratch. Buttons that stay where they are, showing what they showed, aren't touched.
function Grid:Layout()
    if Frozen() and self.laid then self.stale = true return self:Refresh() end
    local def = self.def
    local cols, size, gap = math.max(1, def.columns or 12), def.size or 37, def.gap or 4
    local step = size + gap
    self.up, self.stale, self.over = def.bottom and true or false, nil, 0
    local before = self.placed
    self.placed = {}

    -- What goes where
    local lists, extra, items, free = {}, {}, 0, 0
    for _, bag in ipairs(self:Bags()) do
        for slot = 1, Slots(self, bag) do
            local item = ItemAt(self, bag, slot)
            if item then items = items + 1 else free = free + 1 end
            local key
            if def.section then key = def.section(bag, slot, item) else key = "all" end
            if key then
                local l = lists[key]
                if not l then l = { n = 0, empty = 0 }; lists[key] = l; extra[#extra + 1] = key end
                if not item and (def.foldEmpty or def.section and not def.inline) then
                    l.empty = l.empty + 1
                    l.empties = l.empties or {}
                    l.empties[l.empty] = { bag, slot }
                else
                    l[#l + 1] = { bag, slot, item }
                    if item then l.n = l.n + 1 end
                end
            end
        end
    end
    self.items, self.free = items, free
    local order, known = {}, {}
    for _, sec in ipairs(def.section and def.order and def.order() or not def.section and PLAIN or {}) do
        order[#order + 1] = sec
        known[(Keys(sec))] = true
    end
    for _, key in ipairs(extra) do if not known[key] then order[#order + 1] = { key = key, label = key } end end

    -- Rows of sections, then their slots
    local used, x, top, tall = 0, 0, 0, 0
    for _, sec in ipairs(order) do
        local key, label = Keys(sec)
        local l = lists[key] or { n = 0, empty = 0 }
        local cells = #l
        local tail = l.empties and (def.foldEmpty and 1 or l.empty) or 0
        if cells + tail > 0 or sec.keep then
            local titled = not sec.plain and label ~= nil
            local folded = sec.folded and titled
            local n = folded and 0 or cells + tail
            local w = math.min(cols, math.max(1, n))
            local h
            if titled then
                used = used + 1
                h = self.headers[used]
                if not h then h = MakeHeader(self); self.headers[used] = h end
                h.key, h.label = key, label
                if h.font ~= self.font then h.font = self.font; D.SetFont(h.text, D.Look(), 11) end
                h.text:SetText((folded and "+ " or "") .. label .. (l.n > 0 and " |cff808080" .. l.n .. "|r" or ""))
                w = math.min(cols, math.max(w, math.ceil((h.text:GetStringWidth() + 10) / step)))
            end
            if x > 0 and not (def.pack and x + w <= cols) then x, top, tall = 0, top + tall, 0 end
            local head = titled and HEADER + 2 or 0
            local rows = math.ceil(n / cols)
            if h then
                h:ClearAllPoints()
                h:SetWidth((def.pack and w or cols) * step - gap)
                if self.up then h:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", x * step, top + rows * step)
                else h:SetPoint("TOPLEFT", self, "TOPLEFT", x * step, -top) end
                local r, g, b = W.Accent()
                h.line:SetColorTexture(r, g, b, 0.35)
                h:Show()
            end
            local y0 = top + (self.up and 0 or head)
            for i = 1, n do
                local c = l[i]
                local count
                if not c then
                    c = l.empties[i - cells]
                    count = def.foldEmpty and l.empty or nil
                end
                ShowSlot(self, c[1], c[2], c[3], count, (x + (i - 1) % cols) * step, y0 + math.floor((i - 1) / cols) * step)
            end
            tall = math.max(tall, head + rows * step + (titled and 4 or 0))
            x = x + w
        end
    end
    for i = used + 1, #self.headers do self.headers[i]:Hide() end
    for b in pairs(before) do
        if not self.placed[b] then b:Hide(); self.changed = true end
    end
    self.laid = true
    self.inner = top + tall
    self:Fit()
end

function Grid:Fit()
    local def = self.def
    local cols, step = math.max(1, def.columns or 12), (def.size or 37) + (def.gap or 4)
    local w = cols * step - (def.gap or 4)
    local h = math.max(1, self.inner + math.ceil((self.over or 0) / cols) * step)
    self:SetSize(w, h)
    if def.onSize then def.onSize(w, h) end
    if self.changed then self.changed = nil; Drawn() end
end

local function Wait(self)
    if self.watching then return end
    self.watching = true
    local function Look()
        self.watching = nil
        if not self.stale or not self:IsVisible() or InCombatLockdown() then return end     -- the next opening or the end of combat does it
        if self:IsMouseOver() then return Wait(self) end
        self:Layout()
    end
    C_Timer.After(0.4, function() CF.Try("bag grid", Look) end)
end

function Grid:Refresh()
    if not self.laid then return self:Layout() end
    local def = self.def
    local hold = InCombatLockdown() or self:IsMouseOver() and self:IsVisible()
    if self.stale and not hold then return self:Layout() end
    local step, cols = (def.size or 37) + (def.gap or 4), math.max(1, def.columns or 12)
    local items, free, moved = 0, 0, false
    for _, bag in ipairs(self:Bags()) do
        local made = self.buttons[bag]
        for slot = 1, Slots(self, bag) do
            local item = ItemAt(self, bag, slot)
            if item then items = items + 1 else free = free + 1 end
            local b = made and made[slot]
            local p = b and self.placed[b] and parts[b]
            if p then
                if p.item ~= item and (p.item or item) then
                    -- Its place only depends on what it is, so a change of number or lock stays put.
                    local was = p.item
                    if not (was and item and was.id == item.id and was.new == item.new and was.set == item.set and was.bound == item.bound
                        and not was.loading) then moved = true end
                    Paint(self, p, item, nil)
                    Cooldown(self, p, bag, slot)
                    Dim(self, b, p, bag)
                    self.changed = true
                end
            elseif item and (not def.section or def.section(bag, slot, item)) then
                moved = true
                if hold then
                    ShowSlot(self, bag, slot, item, nil, self.over % cols * step, self.inner + math.floor(self.over / cols) * step)
                    self.over = self.over + 1
                end
            end
        end
    end
    if free ~= self.free or items ~= self.items then moved = true end
    self.items, self.free = items, free
    if moved and (def.section and not def.inline or def.foldEmpty or self:Gone()) and not hold then return self:Layout() end
    if moved then self.stale = true; if not InCombatLockdown() then Wait(self) end end
    self:Fit()
end

-- Is something shown that isn't there any more (a bag was taken off)?
function Grid:Gone()
    local n = 0
    for _, bag in ipairs(self:Bags()) do n = n + Slots(self, bag) end
    for _ in pairs(self.placed) do n = n - 1 end
    return n ~= 0
end

function Grid:Cooldowns()
    for b, at in pairs(self.placed) do Cooldown(self, parts[b], at.bag, at.slot) end
end

local function DimAll(self) for b, at in pairs(self.placed) do Dim(self, b, parts[b], at.bag) end end
function Grid:Search(fn) if self.match or fn then self.match = fn; DimAll(self) end end
function Grid:Highlight(bag) if self.lit ~= bag then self.lit = bag; DimAll(self) end end

function Grid:Warm(perStep)
    if self.warming then return end
    self.warming = true
    local function Step()
        if InCombatLockdown() then self.warming = nil return end
        local left = perStep or 12
        for _, bag in ipairs(self:Bags()) do
            for slot = 1, Slots(self, bag) do
                if not self:Button(bag, slot) then
                    if left == 0 then return C_Timer.After(0, function() CF.Try("bag buttons", Step) end) end
                    Need(self, bag, slot)
                    left = left - 1
                end
            end
        end
        self.warming = nil
    end
    Step()
end

function G.NewGrid(parent, def)
    local g = CreateFrame("Frame", nil, parent)
    for k, fn in pairs(Grid) do g[k] = fn end
    g.def, g.holders, g.buttons, g.at, g.placed, g.headers = def, {}, {}, {}, {}, {}
    g.font, g.items, g.free, g.over, g.inner = 1, 0, 0, 0, 0
    g.match = G.found                           -- a search that's going on (Window.lua)
    grids[#grids + 1] = g
    g:SetScript("OnShow", function(self) CF.Try("bag grid", self.Refresh, self); CF.Try("bag cooldowns", self.Cooldowns, self) end)
    W.OnSkinChanged(function()
        g.font = g.font + 1
        if g:IsVisible() and not InCombatLockdown() then g:Layout() else g.stale = true end
    end)
    return g
end
