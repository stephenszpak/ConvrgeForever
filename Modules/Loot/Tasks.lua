-- Loot & Bags: the task list. To-dos and a shopping list in a small window (P.ListWindow in
-- Modules/Progress/Group.lua), another one at the auction house and at vendors with what's
-- still missing, and the window where the list is changed.
--
--   to-do   { id, text, reset = "NONE"|"DAY"|"WEEK", who, done }
--   item    { item = itemID, name, want, who }
--   who     "MINE" this character's own; "EACH" on every character's list, each ticks it off
--           alone; "ONCE" one tick for all of them (items are only MINE or EACH)
--   done    nil, true, or the server time until which it counts (the next reset)
--
--   db.tasks     { next = the next to-do's id, list = { to-dos and items for all characters } }
--   char.tasks   { list = { this character's own }, order = { key, ... } for both,
--                  done = { [id] = done } for the EACH ones }
-- An entry's key is "t<id>" or "i<itemID>".

local _, CF = ...
local L = CF.Loot
local P = CF.Progress
local W, Plain = CF.W, CF.Plain
local M = CF.modules.loot

local DAY, MAX_WANT = 86400, 99999
local BOX, TICK = "Interface\\Buttons\\UI-CheckBox-Up", "Interface\\RaidFrame\\ReadyCheck-Ready"

local feature
local win, stop, manage      -- the list, what's missing at a vendor, and the window to change it
local at                     -- "ah" or "vendor" while one is open
local spread = false         -- the missing list is folded out
local Redraw

local function Say(msg) CF.Print(msg, "Tasks") end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local function Mine()
    local c = M.char.tasks
    if not c then c = {}; M.char.tasks = c end
    c.list, c.order, c.done = c.list or {}, c.order or {}, c.done or {}
    return c
end
local function Shared()
    local d = M.db.tasks
    if not d then d = {}; M.db.tasks = d end
    d.list, d.next = d.list or {}, d.next or 1
    return d
end

local function Key(e) return e.item and "i" .. e.item or "t" .. e.id end

-- The entry, the list it's in and its place there.
local function Entry(key)
    for _, list in ipairs({ Mine().list, Shared().list }) do
        for i, e in ipairs(list) do if Key(e) == key then return e, list, i end end
    end
end

-- Everything this character sees, in its own order.
local function Entries()
    local mine, all, new = Mine(), {}, {}
    for _, list in ipairs({ Shared().list, mine.list }) do
        for _, e in ipairs(list) do
            if not all[Key(e)] then new[#new + 1] = Key(e) end
            all[Key(e)] = e
        end
    end
    local placed = {}
    for i = #mine.order, 1, -1 do
        local key = mine.order[i]
        if not all[key] or placed[key] then table.remove(mine.order, i) end
        placed[key] = true
    end
    for _, key in ipairs(new) do if not placed[key] then mine.order[#mine.order + 1] = key end end
    for id in pairs(mine.done) do if not all["t" .. id] then mine.done[id] = nil end end
    local out = {}
    for i, key in ipairs(mine.order) do out[i] = all[key] end
    return out
end

---------------------------------------------------------------------------
-- Ticks and resets
---------------------------------------------------------------------------
-- The server time of the next reset. If the game can't say, a day or a week from now.
local function NextReset(reset)
    local T, week = C_DateAndTime, reset == "WEEK"
    local fn = T and (week and T.GetSecondsUntilWeeklyReset or not week and T.GetSecondsUntilDailyReset)
    local s = fn and Plain(fn())
    if type(s) ~= "number" or s <= 0 then s = week and 7 * DAY or DAY end
    return GetServerTime() + s
end

local function IsDone(e)
    local v
    if e.who == "EACH" then v = Mine().done[e.id] else v = e.done end
    return v == true or (type(v) == "number" and v > GetServerTime())
end

local function SetDone(e, on)
    local v = on and (e.reset == "NONE" and true or NextReset(e.reset)) or nil
    if e.who == "EACH" then Mine().done[e.id] = v else e.done = v end
end

-- How many of an item you have, or nil when that can't be read.
local function Have(id)
    local where = feature:Opt("where")
    if where == "ALL" then
        local n = CF.Items.Owned(id)
        if n then return n end          -- Stash is off: this character's then
    end
    local n = C_Item.GetItemCount and Plain(C_Item.GetItemCount(id, where ~= "BAGS"))
    return type(n) == "number" and n or nil
end

local function ItemName(e)
    local name = Plain(C_Item.GetItemNameByID(e.item))
    if type(name) == "string" and name ~= "" then e.name = name
    elseif C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(e.item) end
    return e.name or "Item " .. e.item
end

-- { e, have, need } for every item you don't have enough of.
local function Missing()
    local out = {}
    for _, e in ipairs(Entries()) do
        local have = e.item and Have(e.item)
        if have and have < e.want then out[#out + 1] = { e = e, have = have, need = e.want - have } end
    end
    return out
end

---------------------------------------------------------------------------
-- Changing it
---------------------------------------------------------------------------
local function Changed()
    if feature.active then Redraw(feature) end
    if manage and manage:IsShown() then manage:Refresh() end
end

local function Put(e, who)
    e.who = who or "MINE"
    local list = e.who == "MINE" and Mine().list or Shared().list
    list[#list + 1] = e
    Entries()
    if manage then manage.picked = Key(e) end
    Changed()
    return Key(e)
end

local function Clean(text)
    text = (text or ""):gsub("[%c|]", "")
    return strtrim(text)
end

local function AddTask(text, reset, who)
    text = Clean(text)
    if text == "" then return nil end
    local d = Shared()
    local id = d.next
    d.next = id + 1
    return Put({ id = id, text = text:sub(1, 120), reset = reset or "NONE" }, who)
end

local function Want(e, n)
    n = tonumber(n)
    if n and n >= 1 then e.want = math.min(MAX_WANT, math.floor(n)) end
end

local function AddItem(id, name, want, who)
    local old = Entry("i" .. id)
    if old then
        if want then Want(old, want) end
        if manage then manage.picked = Key(old) end
        Changed()
        return Key(old)
    end
    local e = { item = id, name = name, want = 1 }
    Want(e, want)
    return Put(e, who == "EACH" and "EACH" or "MINE")
end

-- For other modules. AddToShopping puts `missing` more of an item than you have on the list; what's
-- already wanted is never lowered. Returns the number wanted now, and false when nobody sees the list
-- because it's off. ShoppingMissing() is what's still missing of it, { { item, need } }: empty when off.
function L.AddToShopping(id, missing, name)
    local want = (Have(id) or 0) + missing
    local old = Entry("i" .. id)
    if old then want = math.max(old.want, want) end
    AddItem(id, name, want)
    return want, feature.active or false
end
function L.ShoppingMissing()
    local out = {}
    for _, x in ipairs(feature.active and Missing() or {}) do out[#out + 1] = { x.e.item, x.need } end
    return out
end

local function Remove(key)
    local _, list, i = Entry(key)
    if not list then return end
    table.remove(list, i)
    Changed()
end

-- Up or down, past the next one of the same kind (the two parts are shown apart).
local function Move(key, by)
    Entries()
    local order, from = Mine().order, nil
    for i, k in ipairs(order) do if k == key then from = i end end
    if not from then return end
    local to = from + by
    while order[to] and order[to]:sub(1, 1) ~= key:sub(1, 1) do to = to + by end
    if order[to] then order[from], order[to] = order[to], order[from] end
    Changed()
end

local function SetWho(key, who)
    local e, list, i = Entry(key)
    if not e or e.who == who then return end
    local done = not e.item and IsDone(e)
    if not e.item then SetDone(e, false) end
    table.remove(list, i)
    e.who = who
    local to = who == "MINE" and Mine().list or Shared().list
    to[#to + 1] = e
    if done then SetDone(e, true) end
    Changed()
end

local function SetReset(key, reset)
    local e = Entry(key)
    if not e or e.item or e.reset == reset then return end
    local done = IsDone(e)
    e.reset = reset
    SetDone(e, done)
    Changed()
end

---------------------------------------------------------------------------
-- Items by name, ID or link
---------------------------------------------------------------------------
local function BagItems()
    local found = {}
    L.EachStack(function(info)
        local id = info.itemID
        local name = not found[id] and Plain(C_Item.GetItemNameByID(id))
        if type(name) == "string" then found[id] = name end
    end)
    return found
end

-- What was typed as itemID, name, count: "Runecloth", "20 Runecloth", "Runecloth x20", 14047 or
-- a link. Without an itemID the third value says why.
local function FindItem(text)
    text = strtrim(text or "")
    local id = tonumber(text:match("|Hitem:(%d+)"))
    if id then return id, text:match("|h%[(.-)%]|h"), tonumber(text:match("|r%s*x?(%d+)$")) end
    id = tonumber(text:match("^%d+$"))
    if id then
        if id < 1 or id > 9999999 or (C_Item.DoesItemExistByID and not C_Item.DoesItemExistByID(id)) then return nil, nil, "There's no item with that ID." end
        return id, Plain(C_Item.GetItemNameByID(id))
    end
    if text == "" then return nil, nil, "Type an item's name or ID first." end
    local function ByName(name)
        -- The game only knows the names of items it has seen.
        local known = C_Item.GetItemInfoInstant and Plain((C_Item.GetItemInfoInstant(name)))
        if type(known) == "number" then return known, Plain(C_Item.GetItemNameByID(known)) or name end
        local want, hit, hits = name:lower(), nil, 0
        for i, n in pairs(BagItems()) do
            if n:lower() == want then return i, n end
            if n:lower():find(want, 1, true) then hit, hits = i, hits + 1 end
        end
        if hits == 1 then return hit, BagItems()[hit] end
    end
    local found, name = ByName(text)        -- whole first: some names start with a number
    if found then return found, name end
    local n, rest = text:match("^(%d+)%s*[xX]?%s+(.+)$")
    if not n then rest, n = text:match("^(.-)%s+[xX]?(%d+)$") end
    if rest then
        found, name = ByName(rest)
        if found then return found, name, tonumber(n) end
    end
    return nil, nil, "The game doesn't know that name yet. Shift-click the item, drop it here or use its ID."
end

local function ActiveChat()
    if ChatFrameUtil and ChatFrameUtil.GetActiveWindow then return ChatFrameUtil.GetActiveWindow() end
    return ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
end

-- An item held on the cursor, let go of over one of our windows.
local function Drop()
    local kind, id, link = GetCursorInfo()
    if kind ~= "item" or type(id) ~= "number" then return end
    ClearCursor()
    AddItem(id, type(link) == "string" and link:match("%[(.-)%]") or nil)
end

---------------------------------------------------------------------------
-- The windows
---------------------------------------------------------------------------
local WHEN = { DAY = "daily", WEEK = "weekly" }
local BLUE = { 0.4, 0.8, 1 }

local function Hint(tt, text) tt:AddLine(text, BLUE[1], BLUE[2], BLUE[3], true) end

local function TaskRow(e)
    local done = IsDone(e)
    return {
        label = done and W.C(W.GREY, e.text) or e.text, value = WHEN[e.reset] and W.C(W.GREY, WHEN[e.reset]) or "",
        icon = done and TICK or BOX,
        tip = function(tt)
            tt:SetText(e.text, 1, 1, 1, 1, true)
            if e.reset ~= "NONE" then
                tt:AddLine(("%s: starts over in %s"):format(e.reset == "DAY" and "Daily" or "Weekly",
                    SecondsToTime and SecondsToTime(NextReset(e.reset) - GetServerTime()) or "a while"), 0.7, 0.7, 0.7)
            end
            if e.who == "ONCE" then tt:AddLine("One tick counts for all your characters", 0.7, 0.7, 0.7)
            elseif e.who == "EACH" then tt:AddLine("Every character ticks this off alone", 0.7, 0.7, 0.7) end
            Hint(tt, "Click: done or not\nRight-click: change the list")
        end,
        click = function(button)
            if button == "RightButton" then return L.OpenTasks(Key(e)) end
            SetDone(e, not IsDone(e))
            Changed()
        end,
    }
end

local function LinkInChat(id)
    local chat, link = ActiveChat(), Plain((select(2, C_Item.GetItemInfo(id))))
    if chat and link then chat:Insert(link) else Say("open the chat line first, then Shift-click.") end
end

local function ItemRow(e)
    local have = Have(e.item)
    local done = have ~= nil and have >= e.want
    local name = ItemName(e)
    return {
        label = done and W.C(W.GREY, name) or name, icon = done and TICK or Plain(C_Item.GetItemIconByID(e.item)) or 134400,
        value = have and W.C(done and W.GREEN or "ffffff", ("%d / %d"):format(have, e.want)) or W.C(W.GREY, "?"),
        fraction = have and not done and have / e.want or nil,
        tip = function(tt)
            tt:SetItemByID(e.item)
            Hint(tt, "Shift-click: put it in the chat line\nRight-click: change the list")
        end,
        click = function(button)
            if button == "RightButton" then return L.OpenTasks(Key(e)) end
            if IsShiftKeyDown() then LinkInChat(e.item) end
        end,
    }
end

local function Title(text, done, all)
    return { label = W.C(W.YELLOW, text), value = ("%d / %d"):format(done, all), click = function() L.OpenTasks() end,
        tip = function(tt) tt:SetText(text, 1, 1, 1); Hint(tt, "Click: change the list") end }
end

local function Rows(f)
    local rows = {}
    local entries = Entries()
    for _, part in ipairs({ { "To do", false }, { "Shopping list", true } }) do
        local own, done, all = {}, 0, 0
        for _, e in ipairs(entries) do
            if (e.item ~= nil) == part[2] then
                all = all + 1
                local ok
                if e.item then local have = Have(e.item); ok = have ~= nil and have >= e.want else ok = IsDone(e) end
                if ok then done = done + 1 end
                if not (ok and f:Opt("hideDone")) then own[#own + 1] = e.item and ItemRow(e) or TaskRow(e) end
            end
        end
        if #own > 0 then
            rows[#rows + 1] = Title(part[1], done, all)
            for _, r in ipairs(own) do rows[#rows + 1] = r end
        end
    end
    if #rows == 0 and f:Opt("showEmpty") then
        rows[1] = { label = W.C(W.GREY, #entries > 0 and "All done" or "Click to add something"), click = function() L.OpenTasks() end }
    end
    return rows
end

-- What the vendor that's open sells: { [itemID] = true }
local function Sold()
    local out = {}
    for i = 1, at == "vendor" and GetMerchantNumItems and GetMerchantItemID and Plain(GetMerchantNumItems()) or 0 do
        local id = Plain(GetMerchantItemID(i))
        if id then out[id] = true end
    end
    return out
end

-- Types the name in the auction house's search box. The search itself is the player's.
local function TypeSearch(e)
    local ah = AuctionHouseFrame
    if not (ah and ah:IsShown() and ah.SetSearchText) then return end
    local ok, typed = CF.Try("task list search", ah.SetSearchText, ah, ItemName(e))
    if ok and not typed then Say("open the Buy tab first.") end
end

local function MissingRows()
    local list, sold = Missing(), Sold()
    if #list == 0 then return {} end
    local here = 0
    for _, x in ipairs(list) do if sold[x.e.item] then here = here + 1 end end
    local rows = { {
        label = W.C(W.YELLOW, "Shopping list"),
        value = here > 0 and W.C(W.GREEN, here .. " sold here") or ("%d missing"):format(#list),
        click = function() spread = not spread; Redraw(feature) end,
        tip = function(tt) tt:SetText(("%d missing"):format(#list), 1, 1, 1); Hint(tt, spread and "Click: fold it in" or "Click: show them") end,
    } }
    for _, x in ipairs(spread and list or {}) do
        rows[#rows + 1] = {
            label = ItemName(x.e), icon = Plain(C_Item.GetItemIconByID(x.e.item)) or 134400,
            value = sold[x.e.item] and W.C(W.GREEN, x.need .. ", sold here") or x.need .. " to get",
            tip = function(tt)
                tt:SetItemByID(x.e.item)
                if at == "ah" then Hint(tt, "Click: type its name in the search box") end
            end,
            click = function()
                if IsShiftKeyDown() then LinkInChat(x.e.item) elseif at == "ah" then TypeSearch(x.e) end
            end,
        }
    end
    return rows
end

function Redraw(f)
    local rows = Rows(f)
    win:Fill(rows)
    win:Show(#rows > 0 and not (f:Opt("hideCombat") and InCombatLockdown()))
    local short = at and f:Opt("stop") and MissingRows() or {}
    stop:Fill(short)
    stop:Show(#short > 0)
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function()
        f.soon = nil
        Redraw(f)
        if manage and manage:IsShown() then manage:RefreshList() end
    end)
end

---------------------------------------------------------------------------
-- The window to change the list
---------------------------------------------------------------------------
local WHOS = { { "MINE", "This character" }, { "EACH", "Every character" }, { "ONCE", "Once for all" } }
local WHO_ITEM = { { "MINE", "This character" }, { "EACH", "Every character" } }
local WHO_SHORT = { MINE = "this one", EACH = "every one", ONCE = "once for all" }
local RESETS = { { "NONE", "Never" }, { "DAY", "Every day" }, { "WEEK", "Every week" } }

local function MakeManage()
    local w = CreateFrame("Frame", "ConvrgeForeverTasks", UIParent, "BackdropTemplate")
    w:SetSize(500, 470)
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
    tinsert(UISpecialFrames, "ConvrgeForeverTasks")
    w.kind = "task"

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Task List")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    -- Adding
    w.pickKind = W.Choice(w, "Add to", { { "task", "To do" }, { "item", "Shopping list" } }, function() return w.kind end,
        function(v) w.kind = v; w.picked = nil; w:Refresh() end)
    w.pickKind:SetPoint("TOPLEFT", 14, -38)
    local function Add()
        local text = w.box:GetText()
        if w.kind == "task" then
            if not AddTask(text) then return end
        else
            local id, name, more = FindItem(text)
            if not id then w.hint:SetText(W.C(W.YELLOW, more)) return end
            AddItem(id, name, more)
        end
        w.box:SetText("")
    end
    w.add = W.Button(w, "Add", 70, 24, Add)
    w.add:SetPoint("TOPRIGHT", -14, -66)
    w.box = W.EditBox(w, 300, "Type here, then press Enter")
    w.box:SetPoint("TOPLEFT", 14, -66)
    w.box:SetPoint("TOPRIGHT", -90, -66)
    w.box:SetScript("OnEnterPressed", Add)     -- stays in the box, for the next one
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 14, 96, nil, 14)

    -- What's on it
    local cols = { { 240, "LEFT", flex = true }, { 90, "RIGHT" }, { 100, "RIGHT" } }
    w.head = W.ListHeader(w, cols, { "On your list", "", "For" })
    w.head:SetPoint("TOPLEFT", 14, -126)
    w.head:SetPoint("TOPRIGHT", -14, -126)
    w.list = W.List(w, cols, 20, 9)
    w.list:SetPoint("TOPLEFT", 14, -146)
    w.list:SetPoint("BOTTOMRIGHT", -14, 134)

    -- The one picked in it
    local edit = CreateFrame("Frame", nil, w)
    edit:SetPoint("BOTTOMLEFT", 14, 12)
    edit:SetPoint("BOTTOMRIGHT", -14, 12)
    edit:SetHeight(112)
    w.edit = edit
    local function Button(label, width, fn, prev)
        local b = W.Button(edit, label, width, 22, function() if w.picked then fn(w.picked) end end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT") end
        return b
    end
    w.up = Button("Up", 50, function(k) Move(k, -1) end)
    w.down = Button("Down", 50, function(k) Move(k, 1) end, w.up)
    w.remove = Button("Remove", 74, Remove, w.down)
    w.tidy = W.Button(edit, "Remove what's done", 150, 22, function()
        for _, e in ipairs(Entries()) do
            if not e.item and e.reset == "NONE" and e.who ~= "EACH" and IsDone(e) then Remove(Key(e)) end
        end
    end)
    w.tidy:SetPoint("TOPRIGHT")
    W.Tooltip(w.tidy, "Takes ticked to-dos off the list, but not those that start over or are for every character.")

    local function Picked() return w.picked and Entry(w.picked) end
    local function Who() local e = Picked(); return e and e.who end
    local function PickWho(v) if w.picked then SetWho(w.picked, v) end end
    w.whoTask = W.Choice(edit, "For", WHOS, Who, PickWho)
    w.whoTask:SetPoint("TOPLEFT", 0, -30)
    w.whoItem = W.Choice(edit, "For", WHO_ITEM, Who, PickWho)
    w.whoItem:SetPoint("TOPLEFT", 0, -30)
    w.reset = W.Choice(edit, "Starts over", RESETS, function() local e = Picked(); return e and e.reset end,
        function(v) if w.picked then SetReset(w.picked, v) end end)
    w.reset:SetPoint("TOPLEFT", 0, -58)
    w.line = CreateFrame("Frame", nil, edit)
    w.line:SetPoint("BOTTOMLEFT")
    w.line:SetPoint("BOTTOMRIGHT")
    w.line:SetHeight(24)
    w.lineLabel = W.Text(w.line, 12)
    w.lineLabel:SetPoint("LEFT")
    w.value = W.EditBox(w.line, 200, "", function(text)
        local e = not w.filling and Picked()
        if not e then return end
        if e.item then
            Want(e, text)
        else
            text = Clean(text)
            if text ~= "" then e.text = text:sub(1, 120) end
        end
        Changed()
    end)
    w.value:SetPoint("LEFT", 70, 0)
    w.value:SetPoint("RIGHT")

    function w:RefreshList()
        local rows, kept = {}, false
        for _, e in ipairs(Entries()) do
            if (e.item ~= nil) == (self.kind == "item") then
                local key = Key(e)
                self.picked = self.picked or key
                kept = kept or key == self.picked
                local have = e.item and Have(e.item)
                local done
                if e.item then done = have and have >= e.want else done = IsDone(e) end
                local name = e.item and ItemName(e) or e.text
                rows[#rows + 1] = { cols = { done and W.C(W.GREEN, name) or name,
                    e.item and ("%s / %d"):format(have or "?", e.want) or WHEN[e.reset] or "", WHO_SHORT[e.who] },
                    mark = key == self.picked, itemID = e.item, onClick = function() self.picked = key; self:Refresh() end }
            end
        end
        if not kept then
            self.picked = nil
            if #rows > 0 then return self:RefreshList() end
        end
        self.list:SetData(rows, "Nothing yet.")
    end

    function w:Refresh()
        if self.picked and Entry(self.picked) then self.kind = self.picked:sub(1, 1) == "i" and "item" or "task" end
        self:RefreshList()
        self.pickKind.Refresh()
        self.hint:SetText(self.kind == "item" and "A name or ID, with a number if you like: 20 Runecloth. Shift-clicking or dropping an item works too."
            or "Set below who it's for and when it starts over.")
        local e = Picked()
        self.edit:SetShown(e and true or false)
        if not e then return end
        self.tidy:SetShown(not e.item)
        self.whoTask:SetShown(not e.item)
        self.reset:SetShown(not e.item)
        self.whoItem:SetShown(e.item and true or false)
        for _, c in ipairs({ self.whoTask, self.whoItem, self.reset }) do c.Refresh() end
        self.lineLabel:SetText(e.item and "How many" or "Text")
        if not self.value:HasFocus() or self.valueFor ~= self.picked then
            self.filling = true
            self.value:SetText(e.item and tostring(e.want) or e.text)
            self.filling = false
            self.valueFor = self.picked
        end
    end

    w:SetScript("OnReceiveDrag", Drop)
    w:SetScript("OnMouseUp", function() if CursorHasItem() then Drop() end end)
    w:SetScript("OnShow", function(self) self:Refresh() end)
    w:SetScript("OnHide", function(self) self.box:ClearFocus(); self.value:ClearFocus() end)
    return w
end

-- Opens the window to change the list, with an entry picked if you give its key.
function L.OpenTasks(key)
    if not feature.active then CF.Print("switch Task list on first, in /cf > Loot & Bags > Tasks.") return end
    manage = manage or MakeManage()
    if key then manage.picked = key end
    if manage:IsShown() then manage:Refresh() else manage:Show() end
    W.ApplySkin(manage)
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function Opened(where)
    return function(f) at, spread = where, false; Redraw(f) end
end
local function Left(where)
    return function(f) if at == where then at = nil; Redraw(f) end end
end
local function ItemData(f, id)
    id = Plain(id)
    if id and Entry("i" .. tostring(id)) then Soon(f) end
end

feature = CF:NewFeature("loot", {
    key = "taskList", label = "Task list", page = "tasks",
    tip = "A small window with your to-dos, which can start over every day or week, and a shopping list that ticks itself off as you get things. "
        .. "Right-click it to change what's on it, or drop an item on it.",
    options = {
        { label = "Change the list", kind = "button", width = 130, click = function() L.OpenTasks() end, when = function(f) return f.active end },
        { key = "stop", label = "At the auction house and vendors, show what's still missing", default = true,
          tip = "A small bar you can open. It never searches or buys: a click on an item at the auction house only types its name for you." },
        { key = "where", label = "Count items in", kind = "choice", default = "BAGS",
          choices = { { "BAGS", "Bags" }, { "BANK", "Bags and bank" }, { "ALL", "Every character" } },
          tip = "Every character needs our Stash module, and counts their banks too." },
        { key = "hideDone", label = "Hide what's done", default = false },
        { key = "showEmpty", label = "Show the window when there's nothing on it", default = true },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "lock", label = "Lock the window", default = false, tip = "Unlocked, drag it where you want it. /cf move works too." },
        { key = "bars", label = "Progress bars for items", default = true },
        { key = "solid", label = "Faint background until you hover over it", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 140, max = 500, step = 10, big = 50, default = 240 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
    },
    events = {
        BAG_UPDATE_DELAYED = Soon,
        PLAYERBANKSLOTS_CHANGED = Soon,
        PLAYER_EQUIPMENT_CHANGED = Soon,
        PLAYER_ENTERING_WORLD = Soon,
        GET_ITEM_INFO_RECEIVED = ItemData,
        ITEM_DATA_LOAD_RESULT = ItemData,
        AUCTION_HOUSE_SHOW = Opened("ah"),
        AUCTION_HOUSE_CLOSED = Left("ah"),
        MERCHANT_SHOW = Opened("vendor"),
        MERCHANT_UPDATE = Soon,
        MERCHANT_CLOSED = Left("vendor"),
        PLAYER_REGEN_DISABLED = function(f) if f:Opt("hideCombat") then win:Show(false) end end,
        PLAYER_REGEN_ENABLED = Soon,
    },
    Enable = function(f)
        f.soon, at = nil, nil
        if not win then
            win = P.ListWindow(f, "loot.tasks", {
                label = "Task list", default = { "TOPLEFT", "TOPLEFT", 20, -420 }, drop = Drop,
                sample = function()
                    return {
                        { label = W.C(W.YELLOW, "To do"), value = "1 / 2" },
                        { label = "Cloth cooldown", value = "daily", icon = BOX },
                        { label = W.C(W.GREY, "Visit the bank"), icon = TICK },
                        { label = W.C(W.YELLOW, "Shopping list"), value = "0 / 1" },
                        { label = "An item", value = "12 / 20", fraction = 0.6, icon = 134400 },
                    }
                end,
            })
            stop = P.ListWindow(f, "loot.missing", {
                label = "Shopping list at vendors", default = { "TOPLEFT", "TOPLEFT", 420, -90 },
                sample = function() return { { label = W.C(W.YELLOW, "Shopping list"), value = "3 missing" } } end,
            })
        end
        win:Style()
        stop:Style()
        Redraw(f)
        f:Every(60, Redraw)              -- daily and weekly ones come back while you play
        -- Shift-clicking an item while the list is being changed adds it, unless it went to chat.
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if not (manage and manage:IsShown()) or type(link) ~= "string" or not IsShiftKeyDown() or ActiveChat() then return end
            local id = tonumber(link:match("|Hitem:(%d+)"))
            if id then AddItem(id, link:match("|h%[(.-)%]|h")) end
        end)
    end,
    Changed = function(f) win:Style(); stop:Style(); Redraw(f) end,
    Disable = function()
        at = nil
        win:Show(false)
        stop:Show(false)
        if manage then manage:Hide() end
    end,
})
