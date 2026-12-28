-- Gear: the trinket bar and queue, the ready alert, and a bar for your sets.
--
-- Every swap here is a request to Gear.lua, which waits out combat and casting and
-- agrees with sets and Carrot about what belongs in a slot. The buttons are secure:
-- what they do and where they are is only changed out of combat.
--
-- Saved per character (ConvrgeForeverCharDB.gear):
--   trinkets.list[slot] = { itemID, ... }     the queue, first choice first
--   trinkets.hold[slot] = { id, at }          one you put on yourself: it stays until it's used
--   prevMain                                  the main set worn before the one the set bar put on
--
-- M.RowWindow is a small window with a list, used by Swaps.lua too.

local _, CF = ...
local M = CF.modules.gear
local W, D, Plain = CF.W, CF.Display, CF.Plain
table.insert(M.pages, #M.pages, CF.FeaturePage("gear", { key = "bars", label = "Trinkets & bars" }))
M.charDefaults.trinkets = { list = { [13] = {}, [14] = {} }, hold = {} }

local SLOTS = { 13, 14 }
local GAP = 3
local WORN = { 0.2, 0.9, 0.35 }

---------------------------------------------------------------------------
-- A window with a list
---------------------------------------------------------------------------
-- def = { title, hint, columns, rows = fn(win), buttons = { { label, width, fn(win) }, ... } }
local windows = {}
function M.RowWindow(key, def)
    if windows[key] then return windows[key] end
    local name = "ConvrgeForeverGear" .. key
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    windows[key] = f
    f:SetSize(400, 400)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    f:Hide()
    tinsert(UISpecialFrames, name)
    local title = W.Text(f, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText(W.Title(def.title))
    f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)
    f.list = W.List(f, def.columns, 20, 13)
    f.list:SetPoint("TOPLEFT", 14, -40)
    f.list:SetPoint("BOTTOMRIGHT", -14, 86)
    local last
    for _, b in ipairs(def.buttons or {}) do
        local button = W.Button(f, b[1], b[2], 22, function() b[3](f); f:Refresh() end)
        if last then button:SetPoint("LEFT", last, "RIGHT", 6, 0) else button:SetPoint("BOTTOMLEFT", 14, 54) end
        last = button
    end
    local hint = W.Text(f, 11, 0.6, 0.6, 0.6)
    W.Span(hint, f, 14, 12, "BOTTOM", 14)
    hint:SetText(def.hint or "")
    function f:Refresh() self.list:SetData(def.rows(self), def.empty or "Nothing here yet.") end
    function f:Open() self:Refresh(); self:Show(); W.ApplySkin(self) end
    return f
end

-- Moves an entry one place in a list; by = -1 or 1.
function M.Shift(list, value, by)
    for i, v in ipairs(list) do
        if v == value then
            local other = i + by
            if list[other] then list[i], list[other] = list[other], list[i] end
            return
        end
    end
end

---------------------------------------------------------------------------
-- What's worn, what's in the bags, and cooldowns
---------------------------------------------------------------------------
local bagList, bagHas, bagsRead = {}, {}, false
local function BagsChanged() bagsRead = false end

-- Trinkets in your bags: a list, and [itemID] = true.
local function BagTrinkets()
    if bagsRead then return bagList, bagHas end
    bagsRead = true
    wipe(bagList)
    wipe(bagHas)
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, Plain(C_Container.GetContainerNumSlots(bag)) or 0 do
            local id = Plain((C_Container.GetContainerItemID(bag, slot)))
            if id and not bagHas[id] and select(4, C_Item.GetItemInfoInstant(id)) == "INVTYPE_TRINKET" then
                bagHas[id] = true
                bagList[#bagList + 1] = id
            end
        end
    end
    return bagList, bagHas
end

local function Worn(slot) return Plain(GetInventoryItemID("player", slot)) end

-- start, duration; nil when the client won't say.
local function Cooldown(id)
    local start, duration = M.Cooldown(id)
    start, duration = Plain(start), Plain(duration)
    if start and duration then return start, duration end
end

-- Seconds left on a cooldown from using it, 0 when it can be pressed again (or is only
-- waiting out the lock every freshly worn trinket has), nil when unknown. And its start.
local function UsedLeft(id)
    local start, duration = Cooldown(id)
    if not start then return nil end
    if duration <= M.EQUIP_LOCK or start <= 0 then return 0, start end
    return math.max(0, start + duration - GetTime()), start
end

local function Hold(slot, id) M.char.trinkets.hold[slot] = id and { id = id, at = GetTime() } or nil end

---------------------------------------------------------------------------
-- Shared by both bars
---------------------------------------------------------------------------
local WHEN = { { "ALWAYS", "Always" }, { "OUT", "Out of combat" }, { "IN", "In combat" } }
local DRIVER = { OUT = "[combat] hide; show", IN = "[combat] show; hide" }

-- Out of combat only.
local function ShowBar(bar, on, when, previewing)
    if on and DRIVER[when] and not previewing then
        RegisterStateDriver(bar, "visibility", DRIVER[when])
    else
        UnregisterStateDriver(bar, "visibility")
        bar:SetShown(on)
    end
end

local function NewBar(name)
    local bar = CreateFrame("Frame", name, UIParent, "SecureHandlerBaseTemplate")
    bar:SetFrameStrata("LOW")
    bar:SetClampedToScreen(true)
    bar:SetSize(36, 36)
    bar:Hide()
    return bar
end

local function PlaceButton(b, bar, i, size, down)
    b:SetSize(size, size)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", bar, "TOPLEFT", down and 0 or i * (size + GAP), down and -i * (size + GAP) or 0)
end

local function SizeBar(bar, n, size, down)
    local long = math.max(size, n * (size + GAP) - GAP)
    bar:SetSize(down and size or long, down and long or size)
end

---------------------------------------------------------------------------
-- Trinket bar
---------------------------------------------------------------------------
local tbar, tfeature, fly
local tbuttons = {}
local tpreview = false

local function Pick(slot, id)
    Hold(slot, id)
    M.Request({ [slot] = id })
    if InCombatLockdown() then M.Say(W.ItemName(id) .. " goes on after combat.") end
end

local function PaintIcon(icon, id, start, duration)
    icon:SetIcon(id and Plain(C_Item.GetItemIconByID(id)))
    if start and duration then icon:SetCooldown(start, duration) end
end

local FLY_LINE = 8
local OpenFly

local function MakeFly()
    fly = CreateFrame("Frame", nil, UIParent)
    fly:SetFrameStrata("DIALOG")
    fly:Hide()
    fly.entries = {}
    fly:SetScript("OnUpdate", function(self, dt)
        if self:IsMouseOver() or (self.owner and self.owner:IsMouseOver()) then
            self.idle = 0
        else
            self.idle = (self.idle or 0) + dt
            if self.idle > 0.3 then self:Hide() end
        end
    end)
end

local function Entry(i)
    local e = fly.entries[i]
    if e then return e end
    e = CreateFrame("Button", nil, fly)
    e.icon = D.Icon(e)
    e.icon:SetPoint("CENTER")
    e:RegisterForClicks("LeftButtonUp")
    e:SetScript("OnClick", function(self) fly:Hide(); Pick(fly.owner.slot, self.id) end)
    e:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) end
        GameTooltip:AddLine(InCombatLockdown() and "Click: put it on after combat." or "Click: put it on.", 0.4, 0.8, 1)
        GameTooltip:Show()
    end)
    e:SetScript("OnLeave", GameTooltip_Hide)
    fly.entries[i] = e
    return e
end

local ANCHOR = { UP = { "BOTTOM", "TOP", 0, 1 }, DOWN = { "TOP", "BOTTOM", 0, -1 }, LEFT = { "RIGHT", "LEFT", -1, 0 }, RIGHT = { "LEFT", "RIGHT", 1, 0 } }

function OpenFly(b)
    if not fly then MakeFly() end
    local list, side = BagTrinkets(), tfeature:Opt("side")
    local size = math.max(18, (tfeature:Opt("size") or 36) - 4)
    local a, step = ANCHOR[side] or ANCHOR.UP, size + GAP
    fly.owner, fly.idle = b, 0
    fly:SetShown(#list > 0)
    if #list == 0 then return end
    local long, lines = math.min(#list, FLY_LINE) * step, math.ceil(#list / FLY_LINE) * step
    fly:SetSize(a[3] == 0 and lines or long, a[3] == 0 and long or lines)
    fly:ClearAllPoints()
    -- Lined up with the button's edge, so further lines go on beside it.
    local corner = a[3] == 0 and a[1] .. "LEFT" or "TOP" .. a[1]
    fly:SetPoint(corner, b, a[3] == 0 and a[2] .. "LEFT" or "TOP" .. a[2], a[3] * GAP, a[4] * GAP)
    for i, id in ipairs(list) do
        local e = Entry(i)
        local along, line = (i - 1) % FLY_LINE * step, math.floor((i - 1) / FLY_LINE) * step
        e.id = id
        e:SetSize(size, size)
        e.icon:Style(size)
        e.icon.cd:SetHideCountdownNumbers(not tfeature:Opt("numbers"))
        PaintIcon(e.icon, id, Cooldown(id))
        e:ClearAllPoints()
        e:SetPoint(corner, a[3] == 0 and line or a[3] * along, a[3] == 0 and a[4] * along or -line)
        e:Show()
    end
    for i = #list + 1, #fly.entries do fly.entries[i]:Hide() end
end

local function TrinketTip(b)
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if Worn(b.slot) then GameTooltip:SetInventoryItem("player", b.slot) else GameTooltip:SetText(M.SLOT_NAME[b.slot], 1, 1, 1) end
    local waiting = M.Wanted(b.slot)
    if waiting and waiting ~= 0 then
        GameTooltip:AddLine("Next: " .. W.ItemName(waiting) .. ". Right-click to cancel.", 0.4, 0.8, 1)
    end
    GameTooltip:Show()
    OpenFly(b)
end

local function MakeTrinketBar()
    tbar = NewBar("ConvrgeForeverTrinketBar")
    for i, slot in ipairs(SLOTS) do
        local b = CreateFrame("Button", "ConvrgeForeverTrinket" .. slot, tbar, "SecureActionButtonTemplate")
        b.slot = slot
        b:RegisterForClicks("AnyUp", "AnyDown")
        b:SetAttribute("type1", "macro")
        b:SetAttribute("macrotext1", "/use " .. slot)
        b.icon = D.Icon(b)
        b.icon:SetPoint("CENTER")
        b.next = b.icon.over:CreateTexture(nil, "OVERLAY")
        b.next:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        b.next:SetPoint("TOPLEFT", 1, -1)
        b.next:Hide()
        b:SetScript("PostClick", function(self, button, down)
            if button == "RightButton" and not down and M.Wanted(self.slot) then M.Unwant(self.slot); Hold(self.slot) end
        end)
        b:SetScript("OnEnter", TrinketTip)
        b:SetScript("OnLeave", GameTooltip_Hide)
        tbuttons[i] = b
    end
    CF.Layout.Register("gear.trinkets", {
        frame = tbar, label = "Trinket bar", default = { "BOTTOM", "BOTTOM", 240, 190 }, place = true, fixedSize = true,
        active = function() return tfeature.active end,
        preview = function(on) tpreview = on; tfeature:Changed() end,
    })
end

-- Icons and cooldowns: fine at any time.
local function PaintTrinkets()
    if not tbar then return end
    for _, b in ipairs(tbuttons) do
        local id = Worn(b.slot)
        local start, duration = GetInventoryItemCooldown("player", b.slot)
        PaintIcon(b.icon, id, Plain(start), Plain(duration))
        b.icon.tex:SetDesaturated(id == nil)
        local waiting = M.Wanted(b.slot)
        waiting = waiting and waiting ~= 0 and Plain(C_Item.GetItemIconByID(waiting)) or nil
        b.next:SetShown(waiting ~= nil)
        if waiting then b.next:SetTexture(waiting) end
    end
    if fly and fly:IsShown() then OpenFly(fly.owner) end
end

local function ApplyTrinketBar()
    if not tbar then return end
    local f, n = tfeature, 0
    local size, down = f:Opt("size") or 36, f:Opt("direction") == "DOWN"
    for _, b in ipairs(tbuttons) do
        local which = f:Opt("slots")
        local show = f.active and (which == "BOTH" or which == tostring(b.slot))
        b:SetShown(show and true or false)
        if show then
            b.icon:Style(size)
            b.icon.cd:SetHideCountdownNumbers(not f:Opt("numbers"))
            b.next:SetSize(size * 0.45, size * 0.45)
            PlaceButton(b, tbar, n, size, down)
            n = n + 1
        end
    end
    SizeBar(tbar, n, size, down)
    ShowBar(tbar, n > 0, f:Opt("when"), tpreview)
    if n == 0 and fly then fly:Hide() end
    PaintTrinkets()
end

local function BagsAndPaint() BagsChanged(); PaintTrinkets() end

tfeature = CF:NewFeature("gear", {
    key = "trinketBar", label = "Trinket bar", page = "bars", group = "Trinkets",
    tip = "Both trinkets as buttons to press, with their cooldowns. Point at one to pick another from your bags; picked in combat, it "
        .. "goes on once the fight is over.",
    options = {
        { key = "slots", label = "Trinkets", kind = "choice", choices = { { "BOTH", "Both" }, { "13", "Top" }, { "14", "Bottom" } }, default = "BOTH" },
        { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
        { key = "side", label = "Picker opens", kind = "choice",
            choices = { { "UP", "Up" }, { "DOWN", "Down" }, { "LEFT", "Left" }, { "RIGHT", "Right" } }, default = "UP" },
        { key = "numbers", label = "Seconds on the cooldowns", default = true },
        { key = "size", label = "Size", kind = "stepper", min = 18, max = 64, step = 1, big = 4, default = 36 },
        { key = "when", label = "Show it", kind = "choice", choices = WHEN, default = "ALWAYS" },
        { kind = "note", label = "Keys: the game's key bindings, under AddOns. Move the bar with /cf move." },
    },
    events = {
        BAG_UPDATE_DELAYED = BagsAndPaint, PLAYER_EQUIPMENT_CHANGED = BagsAndPaint, PLAYER_ENTERING_WORLD = BagsAndPaint,
        BAG_UPDATE_COOLDOWN = PaintTrinkets,
    },
    Enable = function(f)
        BagsChanged()
        f:Hook(M, "RefreshBar", PaintTrinkets)      -- a waiting swap came or went
        CF.AfterCombat("gear.trinketBar", function()
            if not f.active then return end
            if not tbar then MakeTrinketBar() end
            ApplyTrinketBar()
        end)
    end,
    Changed = function() CF.AfterCombat("gear.trinketBar", ApplyTrinketBar) end,
    Disable = function()
        if fly then fly:Hide() end
        CF.AfterCombat("gear.trinketBar", ApplyTrinketBar)
    end,
})
for _, slot in ipairs(SLOTS) do
    _G["BINDING_NAME_CLICK ConvrgeForeverTrinket" .. slot .. ":LeftButton"] = "Trinket bar: use " .. (slot == 13 and "top" or "bottom") .. " trinket"
end

---------------------------------------------------------------------------
-- Trinket queue
---------------------------------------------------------------------------
-- Is the worn trinket's effect over? Its buff can only be looked for when buffs are
-- readable, and it may go by another ID, so the wait after using it always counts.
local function EffectOver(f, id, start)
    if GetTime() - start < (f:Opt("wait") or 20) then return false end
    local spell = M.UseSpell(id)
    if type(Plain(spell)) ~= "number" or not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return true end
    if not CF.AurasReadable() then return false end
    return C_UnitAuras.GetPlayerAuraBySpellID(spell) == nil
end

-- Which trinket should go in this slot instead of the one worn; nil = leave it.
local function NextTrinket(f, slot)
    local c = M.char
    local list, worn = c.trinkets.list[slot], Worn(slot)
    if not worn or #list == 0 or c.saved[slot] then return nil end           -- a set has this slot
    local carrot = M.Carrot()
    if carrot and slot == 13 and (IsMounted() or carrot.IsMountTrinket(worn)) then return nil end
    if M.AutoSkip and M.AutoSkip(slot) then return nil end
    local listed = false
    for _, id in ipairs(list) do if id == worn then listed = true end end
    if not listed then return nil end       -- you put on something else: that's yours

    local left, start = UsedLeft(worn)
    if not left then return nil end
    local resting = left > M.EQUIP_LOCK
    local hold = c.trinkets.hold[slot]
    if hold and hold.id == worn then
        if not (resting and start > hold.at) then return nil end
        c.trinkets.hold[slot] = nil
    end
    if resting then
        if not EffectOver(f, worn, start) then return nil end
    elseif not f:Opt("back") then
        return nil
    end
    local _, has = BagTrinkets()
    for _, id in ipairs(list) do
        if id == worn then
            if not resting then return nil end
        elseif has[id] then
            local wait = UsedLeft(id)
            if wait and wait <= M.EQUIP_LOCK then return id end
        end
    end
end
M.NextTrinket = NextTrinket

local function QueueTick(f)
    if InCombatLockdown() or M.Swapping() or M.BlockedBy() or (M.AutoPaused and M.AutoPaused()) then return end
    for _, slot in ipairs(SLOTS) do
        local id = NextTrinket(f, slot)
        if id then
            if f:Opt("say") then M.Say(W.ItemName(id) .. " goes on: " .. (slot == 13 and "top" or "bottom") .. " trinket.") end
            M.Request({ [slot] = id })
            return      -- one at a time: the next look sees this one worn
        end
    end
end

-- A trinket you put on by hand stays on until you've used it.
local function QueueWatch(f)
    BagsChanged()
    local carrot = M.Carrot()
    for _, slot in ipairs(SLOTS) do
        local worn = Worn(slot)
        if worn and not (carrot and carrot.IsMountTrinket(worn)) and worn ~= f.last[slot] then
            if f.last[slot] and M.asked[slot] ~= worn then Hold(slot, worn) end
            f.last[slot], M.asked[slot] = worn, nil
        end
    end
end

local QUEUE_COLS = { { 24, "RIGHT" }, { 230, "LEFT", flex = true }, { 90, "RIGHT" } }
local function QueueWindow(slot)
    local function List() return M.char.trinkets.list[slot] end
    return M.RowWindow("Queue" .. slot, {
        title = slot == 13 and "Queue for the top trinket" or "Queue for the bottom trinket",
        hint = "First choice at the top. Click a grey one to add it, click a listed one to move it or take it off. One with no use "
            .. "effect at the end is worn while the others recharge.",
        columns = QUEUE_COLS, empty = "No trinkets on you.",
        rows = function(win)
            local rows, seen = {}, {}
            for i, id in ipairs(List()) do
                seen[id] = true
                rows[#rows + 1] = { cols = { tostring(i), W.ItemName(id), Worn(slot) == id and W.C(W.GREEN, "worn") or "" }, itemID = id,
                    mark = win.pick == id, onClick = function() win.pick = id; win:Refresh() end }
            end
            local function Offer(id)
                if not id or seen[id] then return end
                seen[id] = true
                rows[#rows + 1] = { cols = { "", W.C(W.GREY, W.ItemName(id)), W.C(W.GREY, "add") }, itemID = id,
                    onClick = function() local l = List(); l[#l + 1] = id; win.pick = id; win:Refresh() end }
            end
            BagsChanged()
            Offer(Worn(13))
            Offer(Worn(14))
            for _, id in ipairs(BagTrinkets()) do Offer(id) end
            return rows
        end,
        buttons = {
            { "Up", 60, function(win) M.Shift(List(), win.pick, -1) end },
            { "Down", 60, function(win) M.Shift(List(), win.pick, 1) end },
            { "Take off the list", 120, function(win)
                local l = List()
                for i = #l, 1, -1 do if l[i] == win.pick then table.remove(l, i) end end
            end },
        },
    })
end

CF:NewFeature("gear", {
    key = "trinketQueue", label = "Trinket queue", page = "bars", group = "Trinkets",
    tip = "When the trinket you're wearing has been used, puts on the next one from your list that's ready. Only out of combat, and never "
        .. "over a gear set, your riding trinket or something that isn't on the list. One you put on yourself stays until you've used it.",
    options = {
        { label = "Top trinket's list", kind = "button", width = 160, click = function() QueueWindow(13):Open() end },
        { label = "Bottom trinket's list", kind = "button", width = 160, click = function() QueueWindow(14):Open() end },
        { key = "back", label = "Go back to a better one when it's ready again", default = true,
            tip = "Off, a trinket is only changed after you've used it." },
        { key = "wait", label = "Seconds to wait after use", kind = "stepper", min = 0, max = 60, step = 1, big = 5, default = 20,
            tip = "Taking a trinket off can end its effect. The buff is looked for too, when the game lets addons see it." },
        { key = "say", label = "Chat message on each swap", default = false },
    },
    events = { BAG_UPDATE_DELAYED = BagsChanged, PLAYER_EQUIPMENT_CHANGED = QueueWatch, PLAYER_ENTERING_WORLD = QueueWatch },
    Enable = function(f)
        f.last = {}
        QueueWatch(f)
        f:Every(1, QueueTick)
    end,
})

CF.Protect.Add("trinketQueue", function(id)
    for _, slot in ipairs(SLOTS) do
        for _, x in ipairs(M.char and M.char.trinkets.list[slot] or {}) do if x == id then return "in your trinket queue" end end
    end
end)

---------------------------------------------------------------------------
-- Ready alert
---------------------------------------------------------------------------
-- An on-use set's trinket already has Gear's own alert.
local function AlertedByGear(id)
    if not (M.db.alertChat or M.db.alertScreen or M.db.alertSound) then return false end
    for _, s in ipairs(M.SetsOf("onuse")) do if M.UseItem(s) == id then return true end end
    return false
end

local function WatchReady(f, id)
    if not id then return end
    f.seen[id] = true
    local start, duration = Cooldown(id)
    if not start then return end
    if start > 0 and duration > M.EQUIP_LOCK then
        f.waiting[id] = true
    elseif f.waiting[id] and (duration <= 0 or start + duration <= GetTime()) then  -- the lock of putting it on is over too
        f.waiting[id] = nil
        if AlertedByGear(id) then return end
        CF.Alerts.Show({ key = "trinket" .. id, text = W.ItemName(id) .. " is ready", icon = Plain(C_Item.GetItemIconByID(id)),
            seconds = 4, sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
    end
end

local function ReadyTick(f)
    if f:Opt("combat") and not InCombatLockdown() then
        -- Still counted as finished, just not said.
        for id in pairs(f.waiting) do
            local left = UsedLeft(id)
            if left == 0 then f.waiting[id] = nil end
        end
    end
    wipe(f.seen)
    WatchReady(f, Worn(13))
    WatchReady(f, Worn(14))
    if f:Opt("queue") then
        local _, has = BagTrinkets()
        for _, slot in ipairs(SLOTS) do
            for _, id in ipairs(M.char.trinkets.list[slot]) do if has[id] then WatchReady(f, id) end end
        end
    end
    for id in pairs(f.waiting) do if not f.seen[id] then f.waiting[id] = nil end end
end

CF:NewFeature("gear", {
    key = "trinketReady", label = "Trinket ready alert", page = "bars", group = "Trinkets",
    tip = "Tells you when a trinket you've used can be pressed again. On-use sets have their own alert, under Options.",
    options = {
        { key = "queue", label = "Queued trinkets in your bags too", default = false },
        { key = "combat", label = "Only in combat", default = false },
        { key = "sound", label = "Sound", default = false },
    },
    events = { BAG_UPDATE_DELAYED = BagsChanged, PLAYER_EQUIPMENT_CHANGED = BagsChanged },
    Enable = function(f)
        f.waiting, f.seen = {}, {}
        BagsChanged()
        f:Every(0.5, ReadyTick)
    end,
})

---------------------------------------------------------------------------
-- Set bar: a button per set
--
-- Out of combat a click goes through Gear like any other. In combat the client only
-- lets weapons change, and only from a click: the button's macro does that, made
-- before the fight, and what else is in the set follows afterwards. The snippet below
-- runs with each click in combat and picks between the set's weapons and the ones
-- from before. It can't hold braces or the word for a Lua routine.
---------------------------------------------------------------------------
local MAX_SETS = 16
local WEAPONS = { 16, 17, 18 }
local SWITCH = [[
    if button ~= "LeftButton" or not PlayerInCombat() then return end
    local bar, id, on = self:GetParent(), self:GetAttribute("cf-id"), self:GetAttribute("cf-weapons")
    if on == "" then return end
    if bar:GetAttribute("cf-on") == id and self:GetAttribute("cf-again") then
        self:SetAttribute("macrotext1", self:GetAttribute("cf-before"))
        bar:SetAttribute("cf-on", self:GetAttribute("cf-back"))
    else
        self:SetAttribute("macrotext1", on)
        bar:SetAttribute("cf-on", id)
    end
]]
M.SetBarSwitch = SWITCH
local sbar, sfeature
local sbuttons, shown = {}, {}
local spreview = false
local later = {}        -- [set id] = "on"/"off": the rest of a set clicked in combat
local weapons = {}      -- [slot] = { set, id, before }: a weapon swap clicked in combat

local function MainWeapons(id)
    local ids = id and C_EquipmentSet.GetItemIDs and C_EquipmentSet.GetItemIDs(id)
    local t = {}
    for _, slot in ipairs(WEAPONS) do
        local item = ids and Plain(ids[slot])
        if type(item) == "number" and item > 1 then t[slot] = item end
    end
    return t
end

local function Macro(items)
    local lines = {}
    for _, slot in ipairs(WEAPONS) do
        if items[slot] and items[slot] ~= 0 then lines[#lines + 1] = ("/equipslot %d item:%d"):format(slot, items[slot]) end
    end
    return table.concat(lines, "\n")
end
M.WeaponMacro = Macro

local function MainByID(id)
    for _, s in ipairs(M.MainSets()) do if s.id == id then return s end end
end
local function MainWorn()
    for _, s in ipairs(M.MainSets()) do if s.equipped then return s.id end end
end

local function Entries(f)
    wipe(shown)
    local which = f:Opt("which")
    if which ~= "OURS" then
        for _, s in ipairs(M.MainSets()) do shown[#shown + 1] = { main = s.id, name = s.name, icon = s.icon } end
    end
    if which ~= "MAIN" then
        for _, s in ipairs(M.char.sets) do
            if next(s.slots) then shown[#shown + 1] = { set = s, name = s.name, icon = M.SetIcon(s) } end
        end
    end
    return shown
end

-- Weapons the button's macro puts on, and the ones a second click brings back.
local function WeaponsOf(e)
    if e.main then
        local now, on = MainWeapons(e.main), MainWorn() == e.main
        local before = {}
        for slot in pairs(now) do before[slot] = Worn(slot) end
        if on then before = MainWeapons(MainByID(M.char.prevMain) and M.char.prevMain) end
        return now, before
    end
    local now, before, on = {}, {}, M.IsActive(e.set) or M.IsWorn(e.set)
    for _, slot in ipairs(WEAPONS) do
        if e.set.slots[slot] then
            local saved = M.char.saved[slot]
            now[slot] = e.set.slots[slot]
            if on then before[slot] = saved and saved.by == e.set.id and saved.id or nil else before[slot] = Worn(slot) end
        end
    end
    return now, before
end

local function IsOn(e)
    if e.main then local s = MainByID(e.main); return s and s.equipped or false end
    return M.IsWorn(e.set)
end

-- A click out of combat.
local function Clicked(f, e)
    if e.main then
        local worn = MainWorn()
        if worn ~= e.main then
            M.char.prevMain = worn
            M.EquipMain(e.main)
        elseif f:Opt("again") and MainByID(M.char.prevMain) then
            M.EquipMain(M.char.prevMain)
        end
    elseif M.IsActive(e.set) or M.IsWorn(e.set) then
        if f:Opt("again") then M.TakeOff(e.set) end
    else
        M.PutOn(e.set)
    end
end

-- And in combat: the weapons have just been asked for, the rest waits. The snippet has
-- already turned the bar's "cf-on" over to the button whose weapons are on now.
local function ClickedInCombat(f, b, e)
    local again, on = f:Opt("again"), true
    if b.armed then
        on = sbar:GetAttribute("cf-on") == b.id
    elseif again and e.main then
        on = (f.goal or f.startMain) ~= e.main
    elseif again then
        on = not (later[e.set.id] == "on" or later[e.set.id] == nil and M.IsActive(e.set))
    end
    if e.main then
        local target = e.main
        if not on then target = f.startMain ~= e.main and f.startMain or f.startMain == e.main and f.startPrev or nil
        elseif f.startMain ~= e.main then M.char.prevMain = f.startMain end
        f.goal = target or false
        if target and target ~= MainWorn() and MainByID(target) then M.EquipMain(target) else M.ForgetMain() end
        return
    end
    local s = e.set
    if not on then
        later[s.id] = "off"
        for _, slot in ipairs(WEAPONS) do if weapons[slot] and weapons[slot].set == s then weapons[slot] = nil end end
        M.Say(s.name .. " comes off after combat.")
        return
    end
    local rest = false
    for slot, id in pairs(s.slots) do
        if Worn(slot) ~= id then
            if b.armed and slot >= 16 and slot <= 18 then
                weapons[slot] = { set = s, id = id, before = Worn(slot) or 0 }
            else
                rest = true
            end
        end
    end
    -- A set that comes off after combat has nothing left to do then.
    later[s.id] = rest and s.restore ~= "combat" and "on" or nil
    if later[s.id] then M.Say("the rest of " .. s.name .. " goes on after combat.") end
end

-- A weapon clicked on in combat has arrived: remember what it replaced, as Gear does.
local function WeaponArrived()
    for slot, w in pairs(weapons) do
        if Worn(slot) == w.id then
            weapons[slot] = nil
            local c = M.char
            if c.saved[slot] then c.saved[slot].by = w.set.id else c.saved[slot] = { id = w.before, by = w.set.id } end
            c.active[w.set.id] = c.active[w.set.id] or { used = false, combat = true, at = GetTime() }
        end
    end
end

local function PaintSets()
    if not sbar then return end
    for _, b in ipairs(sbuttons) do
        if b.entry then
            local on = IsOn(b.entry)
            b.icon:SetIcon(b.entry.main and b.entry.icon or M.SetIcon(b.entry.set))
            if on ~= b.painted or b.size ~= b.paintedSize then
                b.painted, b.paintedSize = on, b.size
                b.icon:Style(b.size, on and WORN or nil)
            end
        end
    end
end

local function SetTip(b)
    local e = b.entry
    if not e then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:SetText(e.name, 1, 1, 1)
    if e.set then
        for _, slot in ipairs(M.SLOTS) do
            local id = e.set.slots[slot[1]]
            if id then GameTooltip:AddLine(W.C(W.GREY, slot[2] .. ": ") .. W.ItemName(id), 0.8, 0.8, 0.8) end
        end
    end
    local again = sfeature:Opt("again") and (e.set or MainByID(M.char.prevMain))
    GameTooltip:AddLine(not IsOn(e) and "Click: put it on." or again and (e.main and "Click: back to the set before."
        or "Click: take it off.") or "It's on.", 0.4, 0.8, 1)
    GameTooltip:AddLine("Right-click: the Gear page.", 0.55, 0.55, 0.55)
    GameTooltip:Show()
end

local function MakeSetButton(i)
    local b = CreateFrame("Button", "ConvrgeForeverSet" .. i, sbar, "SecureActionButtonTemplate")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetAttribute("useOnKeyDown", false)     -- one click is one press, however the player's keys are set
    b:SetAttribute("type1", "macro")
    b:SetAttribute("macrotext1", "")
    b.icon = D.Icon(b)
    b.icon:SetPoint("CENTER")
    if sbar.WrapScript then sbar:WrapScript(b, "OnClick", SWITCH) end
    b:SetScript("PostClick", function(self, button)
        local e = self.entry
        if not e then return end
        if button == "RightButton" then return CF.Open("gear", "sets") end
        if InCombatLockdown() then ClickedInCombat(sfeature, self, e) else Clicked(sfeature, e) end
    end)
    b:SetScript("OnEnter", SetTip)
    b:SetScript("OnLeave", GameTooltip_Hide)
    sbuttons[i] = b
    return b
end

local function ApplySetBar()
    if not sbar then return end
    local f = sfeature
    local size, down = f:Opt("size") or 32, f:Opt("direction") == "DOWN"
    local list, wornMain = f.active and Entries(f) or {}, MainWorn()
    local n, on = math.min(#list, MAX_SETS), nil
    f.startMain, f.startPrev, f.goal = wornMain, M.char.prevMain, nil
    for i = 1, math.max(n, #sbuttons) do
        local b = sbuttons[i] or MakeSetButton(i)
        local e = i <= n and list[i] or nil
        b.entry, b.size = e, size
        b:SetShown(e ~= nil)
        if e then
            local now, before = WeaponsOf(e)
            local text = f:Opt("weapons") and Macro(now) or ""
            local isOn = e.main and e.main == wornMain or e.set and (M.IsActive(e.set) or M.IsWorn(e.set))
            b.id = e.main and "main" .. e.main or "set" .. e.set.id
            b.armed = text ~= ""
            if b.armed and isOn and (e.set or not on) then on = b.id end      -- a set made here lies over the game's
            b:SetAttribute("macrotext1", "")
            b:SetAttribute("cf-id", b.id)
            b:SetAttribute("cf-again", f:Opt("again"))
            b:SetAttribute("cf-weapons", text)
            b:SetAttribute("cf-before", Macro(before))
            b:SetAttribute("cf-back", isOn and "" or wornMain and "main" .. wornMain or "")
            PlaceButton(b, sbar, i - 1, size, down)
        end
    end
    sbar:SetAttribute("cf-on", on or "")
    SizeBar(sbar, n, size, down)
    ShowBar(sbar, n > 0 or spreview, f:Opt("when"), spreview)
    PaintSets()
end

local function RefreshSets() CF.AfterCombat("gear.setBar", ApplySetBar) end
local function SetsSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.1, function() f.soon = nil; PaintSets(); RefreshSets() end)
end

sfeature = CF:NewFeature("gear", {
    key = "setBar", label = "Gear set bar", page = "bars", group = "Sets",
    tip = "A button for each of your sets: the game's equipment manager's and the ones made here. The one you're wearing has a green edge.",
    options = {
        { key = "which", label = "Sets", kind = "choice", choices = { { "ALL", "All" }, { "MAIN", "The game's" }, { "OURS", "Made here" } }, default = "ALL" },
        { key = "again", label = "Click again to take a set off", default = true,
            tip = "One of the game's sets goes back to the one you wore before it." },
        { key = "weapons", label = "Swap weapons in combat", default = false,
            tip = "The game lets weapons change in a fight when you click. The rest of the set goes on afterwards. Swapping weapons costs you a moment before you can use an ability." },
        { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
        { key = "size", label = "Size", kind = "stepper", min = 18, max = 64, step = 1, big = 4, default = 32 },
        { key = "when", label = "Show it", kind = "choice", choices = WHEN, default = "ALWAYS" },
    },
    events = {
        PLAYER_EQUIPMENT_CHANGED = function(f) WeaponArrived(); SetsSoon(f) end,
        EQUIPMENT_SETS_CHANGED = SetsSoon, EQUIPMENT_SWAP_FINISHED = SetsSoon, PLAYER_ENTERING_WORLD = SetsSoon,
        PLAYER_REGEN_ENABLED = function(f)
            wipe(weapons)
            -- After Gear has put back what was due.
            f:After(0.5, function()
                if InCombatLockdown() then return end
                for id, how in pairs(later) do
                    later[id] = nil
                    local s = M.SetByID(id)
                    if s and how == "on" then M.PutOn(s) elseif s and M.IsActive(s) then M.TakeOff(s) end
                end
            end)
        end,
    },
    Enable = function(f)
        f.soon = nil
        wipe(later)
        wipe(weapons)
        f:Hook(M, "RefreshBar", SetsSoon)
        CF.AfterCombat("gear.setBar", function()
            if not f.active then return end
            if not sbar then
                sbar = NewBar("ConvrgeForeverSetBar")
                CF.Layout.Register("gear.sets", {
                    frame = sbar, label = "Gear set bar", default = { "BOTTOM", "BOTTOM", 240, 235 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) spreview = on; RefreshSets() end,
                })
            end
            ApplySetBar()
        end)
    end,
    Changed = RefreshSets,
    Disable = RefreshSets,
})
