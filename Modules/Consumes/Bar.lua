-- Consumables: a bar of your own items. Each is a secure button with its own key and its own
-- rules for when it shows.
--
-- Per character, in ConvrgeForeverCharDB.consumes.bar, in the order they show:
--   { id, key = "ALT-F1", place = "ANY"|"GROUP"|"WORLD"|"DUNGEON"|"RAID"|"PVP", hideCombat, hideBuff,
--     before = minutes, track = a buff's name or spell ID, text }
--
-- What a button does, where it is and whether it shows only change out of combat. A button that's
-- away because its buff is up comes back in a fight when that buff could run out during it: the
-- game hides buffs then, so nobody can say. A time left in grey is counted on from before the
-- fight, and "?" means it isn't known.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local M = CF.modules.consumes
local ITEMS = CF.CONSUMES.ITEMS
M.pages[#M.pages + 1] = CF.FeaturePage("consumes", { key = "bar", label = "Bar" })

local MAX = 24
local FIGHT = 600       -- a buff with less than this left could run out in the next fight
local PLACES = { { "ANY", "Anywhere" }, { "GROUP", "In a group" }, { "WORLD", "In the open world" },
    { "DUNGEON", "In dungeons" }, { "RAID", "In raids" }, { "PVP", "In battlegrounds" } }
local KIND = { party = "DUNGEON", scenario = "DUNGEON", raid = "RAID", pvp = "PVP", arena = "PVP" }

local feature, bar, binder, slot, editor
local buttons = {}
local previewing = false
local SAMPLE = { { id = 13510 }, { id = 13446 }, { id = 20749 }, { id = 13444 } }

local function List()
    M.char.bar = M.char.bar or {}
    return M.char.bar
end

local function Find(id)
    for i, e in ipairs(List()) do if e.id == id then return i end end
end

---------------------------------------------------------------------------
-- Reading the buff an item gives
---------------------------------------------------------------------------
-- { spells, wellFed } | { enchants } | { name } | nil when it gives none we know of.
-- guess: from the item's own spell, which potions have too.
local function Tracked(e)
    local own = strtrim(e.track or "")
    if own ~= "" then
        local id = tonumber(own)
        return id and { spells = { id } } or { name = own }
    end
    local i = ITEMS[e.id]
    if i then
        if i.enchant then return { enchants = i.enchant } end
        if i.wellFed or i.aura then return { spells = i.aura or {}, wellFed = i.wellFed } end
        return nil
    end
    local food = CF.Loot.FoodFacts(e.id)
    if food then return food.buff and { spells = {}, wellFed = true } or nil end
    local _, spell = C_Item.GetItemSpell and C_Item.GetItemSpell(e.id)
    spell = Plain(spell)
    if spell then return { spells = { spell }, guess = true } end
end

local function Secret(spell)
    local S = C_Secrets
    if not (S and S.ShouldSpellAuraBeSecret) then return false end
    local ok, v = pcall(S.ShouldSpellAuraBeSecret, spell)
    return ok and (CF.IsSecret(v) or v) and true or false
end
M.SecretAura = Secret

local function ByName(name)
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
    if not get then return "unknown" end
    local ok, a = pcall(get, "player", name, "HELPFUL")
    if not ok or CF.IsSecret(a) then return "unknown" end
    if not a then return "off" end
    local ends = Plain(a.expirationTime)
    return "on", ends and ends > 0 and ends - GetTime() or nil
end

local function ReadBuff(t)
    if t.name then return ByName(t.name) end
    if t.enchants then
        local worn = M.WeaponEnchants()
        for _, hand in ipairs({ "mh", "oh" }) do
            for _, id in ipairs(t.enchants) do
                local left = worn[hand][id]
                if left then return "on", type(left) == "number" and left or nil end
            end
        end
        return "off"
    end
    for _, id in ipairs(t.spells) do if Secret(id) then return "unknown" end end
    return M.AuraStatus(t.spells, t.wellFed)
end

-- What we last knew for certain, per item: { status, ends }.
local known = setmetatable({}, { __mode = "k" })

-- "on", when it ends (nil = never), read now | "off" | "unknown" | nil when nothing is tracked.
local function Status(e, readable)
    local t = Tracked(e)
    if not t then return nil end
    local k = known[e]
    if readable then
        local status, left = ReadBuff(t)
        if status ~= "unknown" then
            k = { status = status, ends = left and GetTime() + left }
            known[e] = k
            return status, k.ends, true
        end
    end
    if k and k.status == "on" and (not k.ends or k.ends > GetTime()) then return "on", k.ends, false end
    if t.guess and not (k and k.status == "on") then return nil end     -- most likely a potion
    return "unknown"
end

---------------------------------------------------------------------------
-- Which buttons show
---------------------------------------------------------------------------
local function Here(place)
    if not place or place == "ANY" then return true end
    if place == "GROUP" then return Plain(IsInGroup()) ~= false end
    local inside, kind = IsInInstance()
    inside, kind = Plain(inside), Plain(kind)
    if inside == nil then return true end
    if place == "WORLD" then return not inside end
    return inside and KIND[kind or ""] == place or false
end

-- "show", "away" (its buff is up), "hide"
local function Wanted(f, e, readable)
    if not Here(e.place) then return "hide" end
    if f:Opt("hideEmpty") and Plain(C_Item.GetItemCount(e.id, false, true)) == 0 then return "hide" end
    if e.hideBuff then
        local status, ends = Status(e, readable)
        if status == "on" and (not ends or ends - GetTime() > (e.before or 0) * 60) then
            local early = ends and ends - GetTime() < FIGHT + (e.before or 0) * 60
            return early and not e.hideCombat and "away" or "hide"
        end
    end
    return "show"
end

local function Drive(b, driver)
    if b.driver == driver then return end
    UnregisterStateDriver(b, "visibility")
    b.driver = driver
    if driver == "show" then b:Show()
    elseif driver == "hide" then b:Hide()
    else RegisterStateDriver(b, "visibility", driver) end
end

---------------------------------------------------------------------------
-- The bar
---------------------------------------------------------------------------
local function Short(sec)
    if sec >= 3600 then return ("%dh"):format(math.floor(sec / 3600)) end
    if sec >= 60 then return ("%dm"):format(math.floor(sec / 60)) end
    return ("%ds"):format(math.max(0, math.floor(sec)))
end
M.ShortTime = Short

local function Tip(b)
    if not (GameTooltip and b.entry) then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    GameTooltip:SetItemByID(b.entry.id)
    local i = ITEMS[b.entry.id]
    if i and i.enchant then GameTooltip:AddLine("Click: main hand. Right-click: off hand.", 0.4, 0.8, 1) end
    GameTooltip:Show()
end

local function DropHere()
    if InCombatLockdown() then return end
    local kind, id = GetCursorInfo()
    if Plain(kind) ~= "item" or type(Plain(id)) ~= "number" then return end
    ClearCursor()
    M.AddToBar(id)
end

local function MakeButton(i)
    local b = CreateFrame("Button", "ConvrgeForeverBarButton" .. i, bar, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("type", "item")
    b.icon = D.Icon(b)
    b.icon:SetPoint("CENTER")
    b.time = b.icon.over:CreateFontString(nil, "OVERLAY")
    b.time:SetPoint("TOP", 0, -2)
    b.text = b.icon.over:CreateFontString(nil, "OVERLAY")
    b.text:SetWordWrap(false)
    b:SetScript("OnEnter", Tip)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:SetScript("OnReceiveDrag", DropHere)
    b:Hide()
    buttons[i] = b
end

-- Counts, cooldowns and the time left: fine at any time.
local function Update()
    local f = feature
    if not bar or not f.active then return end
    local readable = CF.AurasReadable()
    for _, b in ipairs(buttons) do
        local e = b.entry
        if e and b:IsShown() then
            local n = Plain(C_Item.GetItemCount(e.id, false, true))
            b.icon.count:SetText(f:Opt("count") and n and tostring(n) or "")
            b.icon.tex:SetDesaturated(n == 0)
            local get = C_Container.GetItemCooldown or C_Item.GetItemCooldown
            local start, duration
            if get then start, duration = get(e.id) end
            if start and duration then b.icon:SetCooldown(start, duration) end
            local text, sure = "", true
            if f:Opt("time") then
                local status, ends, now = Status(e, readable)
                sure = now
                if status == "on" then text = ends and Short(ends - GetTime()) or "on"
                elseif status == "unknown" then text = "?" end
            end
            b.time:SetText(text)
            if sure then b.time:SetTextColor(0.4, 1, 0.4) else b.time:SetTextColor(0.65, 0.65, 0.65) end
        end
    end
end

local function Entries()
    local list = List()
    return previewing and #list == 0 and SAMPLE or list
end

local lastPlan

-- Which button shows how, as text: when it changes, the bar is laid out again.
local function Plan(readable)
    local out = {}
    for i, e in ipairs(Entries()) do out[i] = previewing and "show" or Wanted(feature, e, readable) end
    return out, table.concat(out, ",")
end

-- Everything secure. Only runs out of combat.
local function Apply()
    if not bar then return end
    local f = feature
    ClearOverrideBindings(binder)
    if not f.active then
        for _, b in ipairs(buttons) do Drive(b, "hide"); b.entry = nil; b:SetAttribute("item", nil) end
        Drive(bar, "hide")
        lastPlan = nil
        return
    end
    local list, look = Entries(), D.Look()
    local plan, key = Plan(CF.AurasReadable())
    lastPlan = key
    local size, gap, per, down = f:Opt("size"), f:Opt("gap"), f:Opt("perRow"), f:Opt("direction") == "DOWN"
    local place, small = f:Opt("textPlace"), f:Opt("textSize")
    local room = place ~= "OVER" and small + 3 or 0
    local n, shown = 0, 0
    for i = #buttons + 1, #list do MakeButton(i) end
    -- Ones that may come back in a fight go last, so there's no hole before it.
    for _, pass in ipairs({ "show", "away" }) do
        for i, e in ipairs(list) do
            if plan[i] == pass then
                local b = buttons[i]
                local across, line = n % per, math.floor(n / per)
                if down then across, line = line, across end
                n = n + 1
                if pass == "show" then shown = n end
                b:SetSize(size, size)
                b.icon:Style(size)
                b.icon:SetIcon(Plain(C_Item.GetItemIconByID(e.id)))
                if b.icon.cd.SetHideCountdownNumbers then b.icon.cd:SetHideCountdownNumbers(not f:Opt("numbers")) end
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", bar, "TOPLEFT", across * (size + gap),
                    -line * (size + gap + room) - (place == "ABOVE" and room or 0))
                D.SetFont(b.time, look, math.max(8, math.floor(size * 0.3)), "OUTLINE")
                D.SetFont(b.text, look, small, "OUTLINE")
                b.text:ClearAllPoints()
                if place == "OVER" then b.text:SetPoint("CENTER", b.icon, "CENTER")
                elseif place == "BELOW" then b.text:SetPoint("TOP", b.icon, "BOTTOM", 0, -1)
                else b.text:SetPoint("BOTTOM", b.icon, "TOP", 0, 1) end
                b.text:SetWidth(size + gap)
                b.text:SetText(e.text or "")
            end
        end
    end
    for i, b in ipairs(buttons) do
        local e, how = list[i], plan[i]
        b.entry = e
        local real = e and list ~= SAMPLE
        b:SetAttribute("item", real and "item:" .. e.id or nil)
        local weapon = real and ITEMS[e.id] and ITEMS[e.id].enchant
        b:SetAttribute("target-slot1", weapon and 16 or nil)
        b:SetAttribute("target-slot2", weapon and 17 or nil)
        Drive(b, how == "away" and "[combat] show; hide"
            or how == "show" and (e.hideCombat and not previewing and "[combat] hide; show" or "show") or "hide")
    end
    local rows, cols = math.max(1, math.ceil(shown / per)), math.max(1, math.min(per, shown))
    if down then rows, cols = cols, rows end
    bar:SetSize(cols * (size + gap) - gap, rows * (size + gap + room) - gap)
    local when = f:Opt("combat")
    Drive(bar, n == 0 and "hide" or previewing and "show" or when == "OUT" and "[combat] hide; show"
        or when == "IN" and "[combat] show; hide" or "show")
    if list ~= SAMPLE then
        for i, e in ipairs(list) do
            -- A key works while its item isn't on show, but not where the item isn't wanted.
            if e.key and Here(e.place) then
                SetOverrideBindingClick(binder, false, e.key, buttons[i]:GetName(), "LeftButton")
            end
        end
    end
    Update()
end
local function Refresh() CF.AfterCombat("consumes.bar", Apply) end

-- Something may have changed: only laid out again when it did.
local function Check(f)
    if not bar or InCombatLockdown() then return Update() end
    local _, key = Plan(CF.AurasReadable())
    if key ~= lastPlan then Apply() else Update() end
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Check(f) end)
end

---------------------------------------------------------------------------
-- Changing what's on it
---------------------------------------------------------------------------
local function Changed()
    if feature.active then Refresh() end
    if editor and editor:IsShown() then editor:Refresh() end
end

function M.AddToBar(id)
    local list = List()
    local at = Find(id)
    if not at then
        if #list >= MAX then CF.Print(("there's room for %d items."):format(MAX), "Consumable bar") return false end
        list[#list + 1] = { id = id }
        at = #list
    end
    if editor then editor.picked = at end
    Changed()
    return true
end

-- One item for each line of the raid kit: the one you carry, else the guide's first pick.
local function AddKit()
    if InCombatLockdown() then return end
    for _, s in ipairs(M.KitRows()) do
        local has, pick = false, nil
        for _, id in ipairs(s.entry.ids) do
            if Find(id) then has = true end
            if not pick and (Plain(C_Item.GetItemCount(id)) or 0) > 0 then pick = id end
        end
        if not has and s.cat ~= "reagent" and #List() < MAX then List()[#List() + 1] = { id = pick or s.entry.ids[1] } end
    end
    Changed()
end

local ORDER = { "ALT", "CTRL", "SHIFT" }
local MOUSE = { MiddleButton = "BUTTON3" }
for i = 4, 31 do MOUSE["Button" .. i] = "BUTTON" .. i end

-- The game's name for a key with what's held down, or nil for a key that can't be bound.
function M.BarKey(key)
    if not key or key == "UNKNOWN" or key:match("^[LR]?ALT$") or key:match("^[LR]?CTRL$") or key:match("^[LR]?SHIFT$")
        or key:match("^[LR]?META$") then return nil end
    local held = { ALT = IsAltKeyDown(), CTRL = IsControlKeyDown(), SHIFT = IsShiftKeyDown() }
    local out = ""
    for _, k in ipairs(ORDER) do if held[k] then out = out .. k .. "-" end end
    return out .. key
end

local function SetKey(e, key)
    for _, x in ipairs(List()) do if key and x.key == key then x.key = nil end end
    e.key = key
end

local function ItemFrom(text)
    text = strtrim(text or "")
    local id = tonumber(text) or tonumber(text:match("item:(%d+)"))
    if not id and text ~= "" then id = Plain((C_Item.GetItemInfoInstant(text))) end
    if type(id) == "number" and id > 0 and (not C_Item.DoesItemExistByID or C_Item.DoesItemExistByID(id)) then return id end
end

local function MakeEditor()
    local w = CreateFrame("Frame", "ConvrgeForeverBarItems", UIParent, "BackdropTemplate")
    w:SetSize(470, 520)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverBarItems")
    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Consumable Bar")
    W.Button(w, "x", 22, 20, function() w:Hide() end):SetPoint("TOPRIGHT", -8, -8)

    local cols = { { 200, "LEFT", flex = true }, { 90, "LEFT" }, { 110, "LEFT" } }
    local head = W.ListHeader(w, cols, { "Item", "Key", "Shows" })
    head:SetPoint("TOPLEFT", 14, -38)
    head:SetPoint("TOPRIGHT", -14, -38)
    w.list = W.List(w, cols, 20, 9)
    w.list:SetPoint("TOPLEFT", 14, -58)
    w.list:SetPoint("TOPRIGHT", -14, -58)

    w.add = W.EditBox(w, 210, "Item name, link or ID")
    w.add:SetPoint("TOPLEFT", 14, -246)
    local function Typed()
        local id = ItemFrom(w.add:GetText())
        w.status:SetText(id and "" or "Not found. Names only work for items in your bags.")
        if id then w.add:SetText(""); w.add:ClearFocus(); M.AddToBar(id) end
    end
    w.add:SetScript("OnEnterPressed", Typed)
    local add = W.Button(w, "Add", 60, 22, Typed)
    add:SetPoint("LEFT", w.add, "RIGHT", 8, 0)
    W.Button(w, "Add my raid kit", 130, 22, AddKit):SetPoint("LEFT", add, "RIGHT", 8, 0)

    local edit = CreateFrame("Frame", nil, w)
    edit:SetPoint("TOPLEFT", 14, -284)
    edit:SetPoint("BOTTOMRIGHT", -14, 36)
    w.edit = edit
    local function Entry() return List()[w.picked or 0] end
    local function Set(key, v)
        local e = Entry()
        if e then e[key] = v; Changed() end
    end
    local function Move(by)
        local list, i = List(), w.picked
        local j = i and i + by
        if j and list[i] and list[j] then list[i], list[j] = list[j], list[i]; w.picked = j; Changed() end
    end

    local key = W.Button(edit, "", 190, 22)
    key:SetPoint("TOPLEFT")
    key:RegisterForClicks("AnyUp")
    W.Tooltip(key, "Click, then press the key or mouse button to use. Escape takes the key off. While the bar is on, the key does "
        .. "this instead of what the game has it set to, and it works while the item is hidden too.")
    local function Listen(on)
        w.listening = on
        key:EnableKeyboard(on)
        if w.edit:IsShown() then w.RefreshEdit() end
    end
    local function Take(k)
        if InCombatLockdown() then Listen(false) return end
        local full = M.BarKey(k)
        if not full then return end
        w.listening = nil
        key:EnableKeyboard(false)
        local e = Entry()
        if e then SetKey(e, k ~= "ESCAPE" and full or nil) end
        Changed()
    end
    key:EnableKeyboard(false)
    key:SetScript("OnKeyDown", function(_, k) if w.listening then Take(k) end end)
    key:SetScript("OnClick", function(_, b)
        if w.listening and MOUSE[b] then Take(MOUSE[b]) else Listen(not w.listening) end
    end)
    w.key, w.Take = key, Take

    local y = -30
    local function Row(widget)
        widget:SetPoint("TOPLEFT", 0, y)
        y = y - 26
        return widget
    end
    w.widgets = {
        Row(W.Pick(edit, "Shows", PLACES, function() return Entry() and Entry().place or "ANY" end, function(v) Set("place", v) end)),
        Row(W.Check(edit, "Hide it in combat", function() return Entry() and Entry().hideCombat or false end,
            function(v) Set("hideCombat", v or nil) end)),
        Row(W.Check(edit, "Hide it while its buff is on you", function() return Entry() and Entry().hideBuff or false end,
            function(v) Set("hideBuff", v or nil) end,
            "In a fight the game hides buffs, so it comes back for one its buff could run out in.")),
        Row(W.Stepper(edit, "Back this many minutes before it ends", 0, 30, 1, 5, function() return Entry() and Entry().before or 0 end,
            function(v) Set("before", v) end, nil, 230)),
    }
    local function Box(label, name, width, tip)
        local row = CreateFrame("Frame", nil, edit)
        row:SetSize(420, 24)
        local l = W.Text(row, 12)
        l:SetPoint("LEFT")
        l:SetText(label)
        local box = W.EditBox(row, width, "", function(text)
            local e = Entry()
            if w.filling or not e then return end
            text = strtrim(text)
            e[name] = text ~= "" and text or nil
            if name == "track" then known[e] = nil end
            if feature.active then Refresh() end
        end)
        box:SetPoint("LEFT", l, "RIGHT", 10, 0)
        W.Tooltip(box, tip)
        row.Refresh = function()
            if not box:HasFocus() then
                w.filling = true
                box:SetText(Entry() and Entry()[name] or "")
                w.filling = false
            end
        end
        w[name] = box
        w.widgets[#w.widgets + 1] = Row(row)
    end
    Box("Buff to watch", "track", 200, "A buff's name or spell ID. Left empty, it's worked out from the item.")
    Box("Text on the button", "text", 120, "A word of your own.")

    local up = W.Button(edit, "Up", 60, 22, function() Move(-1) end)
    up:SetPoint("TOPRIGHT")
    local dn = W.Button(edit, "Down", 60, 22, function() Move(1) end)
    dn:SetPoint("TOPRIGHT", 0, -26)
    W.Button(edit, "Remove", 60, 22, function()
        if w.picked then table.remove(List(), w.picked); Changed() end
    end):SetPoint("TOPRIGHT", 0, -52)

    w.status = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.status, w, 14, 12, "BOTTOM", 14)

    function w.RefreshEdit()
        local e = Entry()
        edit:SetShown(e ~= nil)
        if not e then return end
        key.text:SetText(w.listening and "Press a key..." or "Key: " .. (e.key and GetBindingText(e.key) or "none"))
        for _, x in ipairs(w.widgets) do x.Refresh() end
    end
    function w:Refresh()
        local list, rows = List(), {}
        if not list[self.picked or 0] then self.picked = #list > 0 and math.min(self.picked or 1, #list) or nil end
        for i, e in ipairs(list) do
            local where = "Anywhere"
            for _, p in ipairs(PLACES) do if p[1] == e.place then where = p[2] end end
            rows[i] = { cols = { M.ItemLabel(e.id), e.key and GetBindingText(e.key) or W.C(W.GREY, "-"), where }, itemID = e.id,
                mark = i == self.picked, onClick = function()
                    if CursorHasItem() then DropHere() return end
                    self.picked = i
                    self:Refresh()
                end }
        end
        self.list:SetData(rows, "Nothing yet. Drop items on this window, or add your raid kit.")
        self.RefreshEdit()
        if self.status:GetText() == nil or self.status:GetText() == "" then
            self.status:SetText("Drop an item here, or on the empty square beside the bar, to add it.")
        end
    end
    w:SetScript("OnReceiveDrag", DropHere)
    w:SetScript("OnMouseUp", function() if CursorHasItem() then DropHere() end end)
    w:SetScript("OnShow", function(self) self:Refresh() end)
    w:SetScript("OnHide", function(self)
        self.listening = nil
        key:EnableKeyboard(false)
        for _, box in ipairs({ self.add, self.track, self.text }) do box:ClearFocus() end
    end)
    return w
end

function M.OpenBarEditor()
    editor = editor or MakeEditor()
    if editor:IsShown() then editor:Refresh() else editor:Show() end
    W.ApplySkin()
    return editor
end

-- An empty square at the end of the bar while you hold something usable.
local function Cursor(f)
    if not slot then return end
    local kind, id = GetCursorInfo()
    id = Plain(id)
    local show = Plain(kind) == "item" and type(id) == "number" and not InCombatLockdown() and not Find(id)
        and C_Item.GetItemSpell and Plain(C_Item.GetItemSpell(id)) ~= nil
    slot:SetShown(show and true or false)
    if show then slot:Style(f:Opt("size")) end
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
feature = CF:NewFeature("consumes", {
    key = "bar", label = "Consumable bar", page = "bar",
    tip = "A row of buttons for the items you pick: flasks, potions, oils, bombs, anything you can use. Each can have its own key, and "
        .. "hide while its buff is up. Food and drink by themselves are on the food bar in Loot & Bags.",
    options = {
        { label = "Choose items and keys", kind = "button", width = 170, click = function() M.OpenBarEditor() end },
        { key = "hideEmpty", label = "Leave out what you don't have", default = false },
        { key = "count", label = "Show how many you have", default = true },
        { key = "time", label = "Show how long its buff lasts", default = true,
            tip = "In grey while the game hides buffs: counted on from before. A ? means it isn't known." },
        { key = "numbers", label = "Numbers on cooldowns", default = true },
        { key = "combat", label = "Show the bar", kind = "choice", default = "ALWAYS",
            choices = { { "ALWAYS", "Always" }, { "OUT", "Out of combat" }, { "IN", "In combat" } } },
        { key = "size", label = "Size", kind = "stepper", min = 18, max = 64, step = 1, big = 4, default = 36 },
        { key = "gap", label = "Space between", kind = "stepper", min = 0, max = 20, step = 1, big = 5, default = 3 },
        { key = "perRow", label = "Buttons in a row", kind = "stepper", min = 1, max = MAX, step = 1, big = 4, default = 12 },
        { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
        { key = "textPlace", label = "Your own text", kind = "choice", default = "OVER",
            choices = { { "OVER", "On the icon" }, { "ABOVE", "Above it" }, { "BELOW", "Below it" } } },
        { key = "textSize", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
        { kind = "note", label = "Move the bar with /cf move." },
    },
    events = {
        BAG_UPDATE_DELAYED = Soon, PLAYER_ENTERING_WORLD = Soon, GROUP_ROSTER_UPDATE = Soon, ZONE_CHANGED_NEW_AREA = Soon,
        WEAPON_ENCHANT_CHANGED = Soon, PLAYER_REGEN_ENABLED = Soon, ADDON_RESTRICTION_STATE_CHANGED = Soon,
        PLAYER_REGEN_DISABLED = function(f) Cursor(f); f:After(0.1, Update) end,
        BAG_UPDATE_COOLDOWN = Update,
        CURSOR_CHANGED = Cursor,
    },
    Enable = function(f)
        f.soon = nil
        CF.AfterCombat("consumes.bar", function()
            if not f.active then return end
            if not bar then
                bar = CreateFrame("Frame", "ConvrgeForeverConsumableBar", UIParent)
                bar:SetFrameStrata("LOW")
                bar:SetClampedToScreen(true)
                bar:SetSize(36, 36)
                bar:Hide()
                bar.driver = "hide"
                binder = CreateFrame("Frame", nil, UIParent)
                slot = D.Icon(UIParent)
                slot:SetPoint("LEFT", bar, "RIGHT", 4, 0)
                slot:SetIcon("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
                slot.count:SetText("+")
                slot:EnableMouse(true)
                slot:SetScript("OnReceiveDrag", DropHere)
                slot:SetScript("OnMouseUp", DropHere)
                slot:Hide()
                f.auras = CreateFrame("Frame")
                f.auras:SetScript("OnEvent", function() if f.active and not InCombatLockdown() then Soon(f) end end)
                CF.Layout.Register("consumes.bar", {
                    frame = bar, label = "Consumable bar", default = { "BOTTOM", "BOTTOM", 0, 240 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on; Refresh() end,
                })
            end
            f.auras:RegisterUnitEvent("UNIT_AURA", "player")
            Apply()
        end)
        f:Every(5, function() if #List() > 0 then Check(f) end end)
    end,
    Changed = Refresh,
    Disable = function(f)
        if f.auras then f.auras:UnregisterAllEvents() end
        if slot then slot:Hide() end
        Refresh()
    end,
})
W.OnSkinChanged(function() if feature.active then Refresh() end end)

---------------------------------------------------------------------------
-- /cf consumes bar
---------------------------------------------------------------------------
M.commands = { bar = { "choose what's on your consumable bar", M.OpenBarEditor } }
local slash = M.slash
function M:slash(args)
    local cmd = strtrim(args or ""):lower()
    if self.commands[cmd] then return self.commands[cmd][2]() end
    slash(self, args)
    if cmd ~= "" and cmd ~= "check" and cmd ~= "reset" then
        for name, c in pairs(self.commands) do print(("   /cf consumes %s  - %s"):format(name, c[1])) end
    end
end
