-- Progress: the watch list. Reputations, currencies and items you're working on, in
-- a small window (P.ListWindow in Group.lua), and the window where you pick them.
--
-- An entry is { kind = "rep"|"cur"|"item", id, name, goal }, keyed "<kind>:<id>".
-- goal is a standing (1-8) for a reputation, else a number.
--   db.watch.list      entries every character sees
--   char.watch.list    this character's own; .order[i] = key, for both kinds
--   char.watch.done    [key] = false: seen below its goal, true: reached (and said so)

local _, CF = ...
local P = CF.Progress
local W, Plain = CF.W, CF.Plain
local M = CF.modules.progress

local EXALTED = 8
local STANDINGS = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
-- Where each standing starts, counted from the start of Neutral as the game does.
local STARTS = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000 }
local COLORS = { { 0.8, 0.2, 0.2 }, { 0.8, 0.2, 0.2 }, { 0.8, 0.4, 0.15 }, { 0.8, 0.7, 0.1 }, { 0.2, 0.6, 0.2 }, { 0.2, 0.6, 0.2 },
    { 0.2, 0.6, 0.2 }, { 0.15, 0.6, 0.55 } }
local MAX_GOAL = 9999999

local win, manage               -- the window, and the one to edit the list
local feature
local ready = false             -- bags and standings can be trusted
local Soon, Redraw

local function Say(msg) CF.Print(msg, "Watch list") end
local function Big(n) return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n) end

local function StandingName(n)
    local s = _G["FACTION_STANDING_LABEL" .. n]
    if UnitSex and Plain(UnitSex("player")) == 3 then s = _G["FACTION_STANDING_LABEL" .. n .. "_FEMALE"] or s end
    return type(s) == "string" and s or STANDINGS[n]
end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local function Mine()
    local c = M.char.watch
    if not c then c = {}; M.char.watch = c end
    c.list, c.order, c.done = c.list or {}, c.order or {}, c.done or {}
    return c
end
local function Shared()
    local d = M.db.watch
    if not d then d = {}; M.db.watch = d end
    d.list = d.list or {}
    return d
end

local function Key(e) return e.kind .. ":" .. e.id end

local function Find(list, key)
    for i, e in ipairs(list) do if Key(e) == key then return i, e end end
end

-- Everything this character sees, in its own order: { entry, key, shared }.
local function Entries()
    local mine, byKey, list = Mine(), {}, {}
    for _, src in ipairs({ { Shared().list, true }, { mine.list, false } }) do
        for _, e in ipairs(src[1]) do byKey[Key(e)] = { e = e, key = Key(e), shared = src[2] } end
    end
    local placed = {}
    for i = #mine.order, 1, -1 do       -- drop the ones that are gone
        local key = mine.order[i]
        if not byKey[key] or placed[key] then table.remove(mine.order, i) end
        placed[key] = true
    end
    local new = {}
    for key in pairs(byKey) do if not placed[key] then new[#new + 1] = key end end
    table.sort(new)
    for _, key in ipairs(new) do mine.order[#mine.order + 1] = key end
    for i, key in ipairs(mine.order) do list[i] = byKey[key] end
    return list
end

local function Entry(key)
    local _, e = Find(Mine().list, key)
    if e then return e, false end
    _, e = Find(Shared().list, key)
    return e, true
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function ItemCount(f, id)
    local how = f:Opt("count")
    if how == "ALL" then
        local n = CF.Items.Owned(id)
        if n then return n end          -- Stash is off: this character's bags and bank then
    end
    local fn = C_Item and C_Item.GetItemCount or GetItemCount
    local n = fn and Plain(fn(id, how ~= "BAGS"))
    return type(n) == "number" and n or nil
end

-- What there is to know about an entry now: { name, icon, now, need, base, standing, color }.
-- now is nil when it isn't known. A bar runs from base to need.
local function Read(f, e)
    local r = { name = e.name, need = e.goal }
    if e.kind == "rep" then
        local d = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(e.id)
        local reaction, now = d and Plain(d.reaction), d and Plain(d.currentStanding)
        if d then r.name = Plain(d.name) or r.name end
        r.need = nil
        if type(reaction) == "number" and type(now) == "number" and STARTS[reaction] then
            r.standing, r.now, r.color = reaction, now, COLORS[reaction]
            local from, to = Plain(d.currentReactionThreshold), Plain(d.nextReactionThreshold)
            if reaction < EXALTED and from and to and to > from then r.from, r.to = from, to end
            if e.goal then
                r.need, r.base = STARTS[e.goal], math.min(0, STARTS[reaction])
                r.reached = reaction >= e.goal
            end
        end
    elseif e.kind == "cur" then
        local d = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(e.id)
        if d then
            r.name, r.icon = Plain(d.name) or r.name, Plain(d.iconFileID)
            local now, most = Plain(d.quantity), Plain(d.maxQuantity)
            r.now = type(now) == "number" and now or nil
            r.most = type(most) == "number" and most > 0 and most or nil
        end
    else
        local name = C_Item and C_Item.GetItemNameByID and Plain(C_Item.GetItemNameByID(e.id))
        if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(e.id) end
        r.name = name or r.name
        r.icon = C_Item and C_Item.GetItemIconByID and Plain(C_Item.GetItemIconByID(e.id))
        r.now = ItemCount(f, e.id)
    end
    if e.kind ~= "rep" and r.now and e.goal then r.reached = r.now >= e.goal end
    e.name = r.name
    r.name = r.name or (e.kind == "item" and "Item " or "Number ") .. e.id
    return r
end

-- Opens an entry's place in the character window. The game doesn't let addons do that in combat.
local function Pane(frame)
    if InCombatLockdown() or not ToggleCharacter or not _G[frame] then return end
    CF.Try("watch list pane", ToggleCharacter, frame, true)
end

---------------------------------------------------------------------------
-- What can be added. Rows under a closed heading aren't in the game's lists, so the
-- headings are opened, read and closed again at once. Not while the game's own
-- window shows the list: that would jump about, so what was read before is used.
---------------------------------------------------------------------------
local function FromList(api)
    local found = {}
    local open = {}
    local mayOpen = not (_G[api.frame] and _G[api.frame]:IsShown())
    local selected = api.selected and api.selected()
    local ok = CF.Try("watch list reading", function()
        local i = 1
        while i <= (api.size() or 0) and i < 1000 do
            local d = api.get(i)
            local name = d and Plain(d.name)
            if name then
                if d.isHeader and api.closed(d) and mayOpen then
                    open[api.id(d) .. ":" .. name] = true
                    api.open(i)
                end
                local id = api.id(d)
                if id > 0 and (not d.isHeader or d.isHeaderWithRep) then found[id] = { id = id, name = name, data = d } end
            end
            i = i + 1
        end
    end)
    if next(open) then      -- from the bottom, so a heading inside another is closed before its parent
        CF.Try("watch list closing", function()
            for i = api.size(), 1, -1 do
                local d = api.get(i)
                local key = d and d.isHeader and api.id(d) .. ":" .. tostring(Plain(d.name))
                if key and open[key] and not api.closed(d) then api.close(i) end
            end
            if selected and api.selected() ~= selected then api.select(selected) end
        end)
    end
    if ok and mayOpen then api.seen = found
    else for id, v in pairs(api.seen or {}) do found[id] = found[id] or v end end
    return found, mayOpen
end

local REPS = {
    frame = "ReputationFrame",
    size = function() return C_Reputation and C_Reputation.GetNumFactions and Plain(C_Reputation.GetNumFactions()) or 0 end,
    get = function(i) return C_Reputation.GetFactionDataByIndex(i) end,
    id = function(d) return Plain(d.factionID) or 0 end,
    closed = function(d) return d.isCollapsed end,
    open = function(i) C_Reputation.ExpandFactionHeader(i) end,
    close = function(i) C_Reputation.CollapseFactionHeader(i) end,
    -- The one picked in the game's window is remembered by its place in the list.
    selected = function() return C_Reputation.GetSelectedFaction and Plain(C_Reputation.GetSelectedFaction()) end,
    select = function(i) if C_Reputation.SetSelectedFaction then C_Reputation.SetSelectedFaction(i) end end,
}
local CURRENCIES = {
    frame = "TokenFrame",
    size = function() return C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize and Plain(C_CurrencyInfo.GetCurrencyListSize()) or 0 end,
    get = function(i) return C_CurrencyInfo.GetCurrencyListInfo(i) end,
    id = function(d) return Plain(d.currencyID) or 0 end,
    closed = function(d) return not d.isHeaderExpanded end,
    open = function(i) C_CurrencyInfo.ExpandCurrencyList(i, true) end,
    close = function(i) C_CurrencyInfo.ExpandCurrencyList(i, false) end,
}

local function BagItems()
    local found = {}
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = Plain(C_Container.GetContainerItemID(bag, slot))
            local name = id and not found[id] and Plain(C_Item.GetItemNameByID(id))
            if name then found[id] = { id = id, name = name } end
        end
    end
    return found
end

-- An ID typed in, or nil when there's no such item.
local function TypedItem(text)
    local id = tonumber(text:match("^%s*(%d+)%s*$"))
    if not id or id < 1 or id > 9999999 then return nil end
    if C_Item.DoesItemExistByID and not C_Item.DoesItemExistByID(id) then return nil end
    return { id = id, name = Plain(C_Item.GetItemNameByID(id)) }
end

local function Matches(all, text)
    text = strtrim(text):lower()
    local list = {}
    for _, v in pairs(all) do
        if text == "" or v.name:lower():find(text, 1, true) then list[#list + 1] = v end
    end
    table.sort(list, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return list
end

---------------------------------------------------------------------------
-- Changing the list
---------------------------------------------------------------------------
local function Changed()
    if feature.active then Redraw(feature) end
    if manage and manage:IsShown() then manage:Refresh() end
end

local function Add(kind, id, name)
    local e = { kind = kind, id = id, name = name }
    local key = Key(e)
    if Entry(key) then return key, false end
    if kind == "rep" then
        local r = Read(feature, e)
        if r.standing and r.standing < EXALTED then e.goal = r.standing + 1 end
    end
    local mine = Mine()
    table.insert(mine.list, e)
    mine.order[#mine.order + 1] = key
    mine.done[key] = nil
    if manage then manage.picked = key end
    Changed()
    return key, true
end

local function Remove(key)
    for _, list in ipairs({ Mine().list, Shared().list }) do
        local i = Find(list, key)
        if i then table.remove(list, i) end
    end
    Mine().done[key] = nil
    Changed()
end

local function Move(key, by)
    Entries()                           -- brings the order up to date
    local order = Mine().order
    for i, k in ipairs(order) do
        if k == key then
            if order[i + by] then order[i], order[i + by] = order[i + by], order[i] end
            break
        end
    end
    Changed()
end

local function SetShared(key, on)
    local e, shared = Entry(key)
    if not e or shared == on then return end
    local from, to = on and Mine().list or Shared().list, on and Shared().list or Mine().list
    table.remove(from, (Find(from, key)))
    local old = Find(to, key)
    if old then table.remove(to, old) end
    to[#to + 1] = e
    Changed()
end

local function SetGoal(key, goal)
    local e = Entry(key)
    if not e or e.goal == goal then return end
    e.goal = goal
    Mine().done[key] = nil
    Changed()
end

-- An item held on the cursor, let go of over one of our windows.
local function Drop()
    local kind, id, link = GetCursorInfo()
    if kind ~= "item" or type(id) ~= "number" then return end
    ClearCursor()
    Add("item", id, type(link) == "string" and link:match("%[(.-)%]") or nil)
end

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------
local function ActiveChat()
    if ChatFrameUtil and ChatFrameUtil.GetActiveWindow then return ChatFrameUtil.GetActiveWindow() end
    return ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
end

-- The words beside the name.
local function Value(f, r)
    if not r.now then return W.C(W.GREY, "?") end
    if r.reached then
        return W.C(W.GREEN, r.standing and StandingName(r.standing) or ("%s / %s"):format(Big(r.now), Big(r.need)))
    end
    local left = f:Opt("numbers") == "LEFT"
    if r.standing then
        local name = StandingName(r.standing)
        if r.need then
            return left and ("%s, %s left"):format(name, Big(r.need - r.now)) or ("%s  %s / %s"):format(name, Big(r.now), Big(r.need))
        end
        if not r.to then return name end
        if left then return ("%s, %s left"):format(name, Big(r.to - r.now)) end
        return ("%s  %s / %s"):format(name, Big(r.now - r.from), Big(r.to - r.from))
    end
    if r.need then return left and ("%s left"):format(Big(r.need - r.now)) or ("%s / %s"):format(Big(r.now), Big(r.need)) end
    return Big(r.now)
end

local function Fraction(r)
    if not r.now then return nil end
    if r.reached then return 1 end
    if r.need then
        local base = r.base or 0
        return r.need > base and (r.now - base) / (r.need - base) or 0
    end
    if r.to then return (r.now - r.from) / (r.to - r.from) end
end

local function Tip(f, x, r, tt)
    local e = x.e
    if e.kind == "item" then tt:SetItemByID(e.id)
    elseif e.kind == "cur" and tt.SetCurrencyByID then tt:SetCurrencyByID(e.id)
    else tt:SetText(r.name, 1, 1, 1) end
    local function Line(a, b) tt:AddDoubleLine(a, b, 0.7, 0.7, 0.7, 1, 1, 1) end
    if not r.now then tt:AddLine("Not known right now", 0.7, 0.7, 0.7) end
    if r.standing then
        Line("Standing", StandingName(r.standing))
        if r.to then Line("In this standing", ("%s / %s"):format(Big(r.now - r.from), Big(r.to - r.from))) end
        if r.need and not r.reached then Line("Still to go to " .. StandingName(e.goal), Big(r.need - r.now)) end
    elseif r.now then
        Line("You have", Big(r.now))
        if r.most then Line("Most you can hold", Big(r.most)) end
        if r.need then Line("Goal", Big(r.need)) end
    end
    if e.kind == "item" and f:Opt("count") == "ALL" and not CF.Items.Owned(e.id) then
        tt:AddLine("Your other characters count once our Stash module is on.", 0.7, 0.7, 0.7, true)
    end
    tt:AddLine(" ")
    if e.kind ~= "item" then tt:AddLine(e.kind == "rep" and "Click: reputations" or "Click: currencies", 0.4, 0.8, 1) end
    tt:AddLine("Shift-click: put it in the chat line\nRight-click: change the list", 0.4, 0.8, 1)
end

local function Click(x, r, button)
    local e = x.e
    if button == "RightButton" then
        P.WatchManage(x.key)
    elseif IsShiftKeyDown() then
        local chat = ActiveChat()
        if not chat then Say("Open the chat line first, then Shift-click.") return end
        local link
        if e.kind == "item" then link = select(2, C_Item.GetItemInfo(e.id))
        elseif e.kind == "cur" and C_CurrencyInfo.GetCurrencyLink then link = C_CurrencyInfo.GetCurrencyLink(e.id) end
        link = Plain(link)
        if not link then
            link = r.name
            if r.standing then
                link = link .. ": " .. StandingName(r.standing)
                if r.to then link = ("%s %d/%d"):format(link, r.now - r.from, r.to - r.from) end
            elseif r.now then
                link = link .. ": " .. r.now
            end
        end
        chat:Insert(link)
    elseif e.kind == "rep" then
        Pane("ReputationFrame")
    elseif e.kind == "cur" then
        Pane("TokenFrame")
    end
end

-- Says so once when a goal is reached while you play. A goal that was already met when
-- it was set stays quiet.
local function CheckGoal(f, x, r)
    if not ready or r.reached == nil then return end
    local done = Mine().done
    if not r.reached then
        if done[x.key] == nil then done[x.key] = false end
        return
    end
    local tell = done[x.key] == false
    done[x.key] = true
    if not tell then return end
    local how = f:Opt("tell")
    local text = x.e.kind == "rep" and ("%s: %s"):format(r.name, StandingName(r.standing)) or ("%s: %s"):format(r.name, Big(r.now))
    if how == "CHAT" or how == "BOTH" then Say("Goal reached. " .. text) end
    if how == "SCREEN" or how == "BOTH" then
        CF.Alerts.Show({ key = "watch:" .. x.key, text = text .. ", goal reached", icon = r.icon or nil, color = { 0.4, 0.9, 0.4 }, seconds = 6 })
    end
end

function Redraw(f)
    local rows = {}
    for _, x in ipairs(Entries()) do
        local r = Read(f, x.e)
        CheckGoal(f, x, r)
        if not (r.reached and f:Opt("hideDone")) then
            rows[#rows + 1] = {
                label = r.name, value = Value(f, r), fraction = Fraction(r), icon = r.icon, color = r.color,
                tip = function(tt) Tip(f, x, r, tt) end,
                click = function(button) Click(x, r, button) end,
            }
        end
    end
    -- Everything finished and hidden needs no window; an empty list says how to start.
    if #rows == 0 and #Mine().order == 0 then
        rows[1] = { label = W.C(W.GREY, "Click to pick what to watch"), click = function() P.WatchManage() end }
    end
    win:Fill(rows)
    win:Show(#rows > 0 and not (f:Opt("hideCombat") and InCombatLockdown()))
end

-- Events come in bursts, and Stash counts the bags a moment after they change.
function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.5, function()
        f.soon = nil
        Redraw(f)
        if manage and manage:IsShown() then manage:RefreshList() end
    end)
end

---------------------------------------------------------------------------
-- The window to change the list
---------------------------------------------------------------------------
local KINDS = { { "rep", "Reputations" }, { "cur", "Currencies" }, { "item", "Items" } }
local GOALS = { { 0, "None" }, { 4, 4 }, { 5, 5 }, { 6, 6 }, { 7, 7 }, { 8, 8 } }

local function MakeManage()
    local f = CreateFrame("Frame", "ConvrgeForeverWatchList", UIParent, "BackdropTemplate")
    f:SetSize(540, 560)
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
    tinsert(UISpecialFrames, "ConvrgeForeverWatchList")
    f.kind = "rep"

    local title = W.Text(f, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Watch List")
    f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)

    -- What's on it
    local cols = { { 200, "LEFT", flex = true }, { 170, "RIGHT" }, { 90, "RIGHT" } }
    f.head = W.ListHeader(f, cols, { "On your list", "Now", "Seen by" })
    f.head:SetPoint("TOPLEFT", 14, -38)
    f.head:SetPoint("TOPRIGHT", -14, -38)
    f.list = W.List(f, cols, 20, 8)
    f.list:SetPoint("TOPLEFT", 14, -58)
    f.list:SetPoint("TOPRIGHT", -14, -58)

    -- The one picked in it
    local edit = CreateFrame("Frame", nil, f)
    edit:SetPoint("TOPLEFT", 14, -226)
    edit:SetPoint("TOPRIGHT", -14, -226)
    edit:SetHeight(56)
    f.edit = edit
    local function Button(label, width, fn, prev)
        local b = W.Button(edit, label, width, 22, function() if f.picked then fn(f.picked) end end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 0, 0) end
        return b
    end
    f.up = Button("Up", 50, function(k) Move(k, -1) end)
    f.down = Button("Down", 50, function(k) Move(k, 1) end, f.up)
    f.remove = Button("Remove", 74, Remove, f.down)
    f.who = W.Choice(edit, "Seen by", { { false, "This character" }, { true, "All characters" } },
        function() if f.picked then local _, shared = Entry(f.picked); return shared end end,
        function(v) if f.picked then SetShared(f.picked, v) end end)
    f.who:SetPoint("LEFT", f.remove, "RIGHT", 16, 0)
    local goals = {}
    for i, g in ipairs(GOALS) do goals[i] = { g[1], type(g[2]) == "number" and StandingName(g[2]) or g[2] } end
    f.standing = W.Choice(edit, "Goal", goals,
        function() local e = f.picked and Entry(f.picked); return e and (e.goal or 0) end,
        function(v) if f.picked then SetGoal(f.picked, v > 0 and v or nil) end end)
    f.standing:SetPoint("TOPLEFT", 0, -30)
    f.amount = CreateFrame("Frame", nil, edit)
    f.amount:SetPoint("TOPLEFT", 0, -29)
    f.amount:SetSize(200, 24)
    local label = W.Text(f.amount, 12)
    label:SetPoint("LEFT")
    label:SetText("Goal")
    f.goal = W.EditBox(f.amount, 110, "a number", function(text)
        local e = f.picked and not f.filling and Entry(f.picked)
        if not e or e.kind == "rep" then return end
        local n = tonumber((text:gsub("[%s,.]", "")))
        if text == "" then SetGoal(f.picked, nil)
        elseif n and n >= 1 and n <= MAX_GOAL then SetGoal(f.picked, math.floor(n)) end
    end)
    f.goal:SetPoint("LEFT", label, "RIGHT", 10, 0)

    -- What could be
    local line = W.Divider(f)
    line:SetPoint("TOPLEFT", 14, -290)
    line:SetPoint("TOPRIGHT", -14, -290)
    f.pickKind = W.Choice(f, "Add", KINDS, function() return f.kind end, function(v)
        f.kind = v
        f.known = nil
        f:Refresh()
    end)
    f.pickKind:SetPoint("TOPLEFT", 14, -300)
    f.search = W.EditBox(f, 200, "Search", function() if not f.filling then f:RefreshFound() end end)
    f.search:SetPoint("TOPLEFT", 14, -328)
    f.search:SetPoint("TOPRIGHT", -14, -328)
    f.found = W.List(f, { { 300, "LEFT", flex = true }, { 90, "RIGHT" } }, 20, 8)
    f.found:SetPoint("TOPLEFT", 14, -358)
    f.found:SetPoint("BOTTOMRIGHT", -14, 34)
    f.hint = W.Text(f, 11, 0.6, 0.6, 0.6)
    W.Span(f.hint, f, 14, 10, "BOTTOM", 14)

    function f:RefreshList()
        local rows = {}
        local entries = Entries()
        if not (self.picked and Entry(self.picked)) then self.picked = entries[1] and entries[1].key end
        for i, x in ipairs(entries) do
            local r = Read(feature, x.e)
            rows[i] = { cols = { r.name, Value(feature, r), x.shared and "everyone" or "this one" }, mark = x.key == self.picked,
                onClick = function() self.picked = x.key; self:Refresh() end }
        end
        self.list:SetData(rows, "Nothing yet. Pick something below.")
    end

    function f:RefreshFound()
        local text = self.search:GetText()
        local kind, all = self.kind, self.known
        local whole = true
        if not all then
            if kind == "item" then all = BagItems()
            else all, whole = FromList(kind == "rep" and REPS or CURRENCIES) end
            self.known, self.whole = all, whole
        end
        local list = Matches(all, text)
        local typed = kind == "item" and TypedItem(text)
        if typed then table.insert(list, 1, typed) end
        local rows = {}
        for i, v in ipairs(list) do
            local on = Entry(kind .. ":" .. v.id)
            rows[i] = { cols = { v.name or "Item " .. v.id, on and W.C(W.GREY, "on the list") or "add" },
                itemID = kind == "item" and v.id or nil,
                onClick = function()
                    if on then self.picked = kind .. ":" .. v.id; self:Refresh() else Add(kind, v.id, v.name) end
                end }
        end
        self.found:SetData(rows, "Nothing found.")
        self.hint:SetText(kind == "item" and "Type an item's ID or the name of something in your bags. Dropping or Shift-clicking an item works too."
            or not self.whole and "Close the game's own list to see what's under its closed headings too."
            or kind == "rep" and "Everyone you have a standing with." or "Everything you have earned so far.")
    end

    function f:Refresh()
        self:RefreshList()
        local e = self.picked and Entry(self.picked)
        self.edit:SetShown(e and true or false)
        if e then
            self.who.Refresh()
            self.standing.Refresh()
            self.standing:SetShown(e.kind == "rep")
            self.amount:SetShown(e.kind ~= "rep")
            if not self.goal:HasFocus() or self.goalFor ~= self.picked then
                self.filling = true
                self.goal:SetText(e.kind ~= "rep" and e.goal and tostring(e.goal) or "")
                self.filling = false
                self.goalFor = self.picked
            end
        end
        self.pickKind.Refresh()
        self:RefreshFound()
    end

    f:SetScript("OnReceiveDrag", Drop)
    f:SetScript("OnMouseUp", function() if CursorHasItem() then Drop() end end)
    f:SetScript("OnShow", function(self) self.known = nil; self:Refresh() end)
    f:SetScript("OnHide", function(self) self.known = nil; self.goal:ClearFocus(); self.search:ClearFocus() end)
    return f
end

-- Opens the window to change the list, with an entry picked.
function P.WatchManage(key)
    if not (feature and feature.active) then return end
    manage = manage or MakeManage()
    if key then manage.picked = key end
    if manage:IsShown() then manage:Refresh() else manage:Show() end
    W.ApplySkin(manage)
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function Combat(f) Redraw(f) end

-- Item names arrive a while after they're asked for.
local function ItemName(f, id)
    id = Plain(id)
    if id and Entry("item:" .. tostring(id)) then Soon(f) end
end

feature = CF:NewFeature("progress", {
    key = "watchList", label = "Watch list", page = "watch",
    tip = "A small window with the reputations, currencies and items you're working on, each with a goal if you like. "
        .. "Right-click it to change what's on it, or drop an item on it.",
    options = {
        { label = "Change the list", kind = "button", width = 130, click = function() P.WatchManage() end,
          when = function(f) return f.active end },
        { key = "lock", label = "Lock the window", default = false, tip = "Unlocked, drag it where you want it. /cf move works too." },
        { key = "bars", label = "Progress bars", default = true },
        { key = "solid", label = "Faint background until you hover over it", default = false },
        { key = "hideCombat", label = "Hide in combat", default = false },
        { key = "hideDone", label = "Hide finished ones", default = false },
        { key = "numbers", label = "Show", kind = "choice", choices = { { "GOAL", "Now and goal" }, { "LEFT", "What's left" } }, default = "GOAL" },
        { key = "count", label = "Count items in", kind = "choice", default = "BANK",
          choices = { { "BAGS", "Bags" }, { "BANK", "Bags and bank" }, { "ALL", "Every character" } },
          tip = "Every character needs our Stash module, and counts their banks too." },
        { key = "tell", label = "When a goal is reached", kind = "choice", default = "SCREEN",
          choices = { { "NONE", "Nothing" }, { "SCREEN", "On screen" }, { "CHAT", "In chat" }, { "BOTH", "Both" } } },
        { key = "width", label = "Width", kind = "stepper", min = 140, max = 500, step = 10, big = 50, default = 260 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
    },
    events = {
        UPDATE_FACTION = Soon,
        FACTION_STANDING_CHANGED = Soon,
        CURRENCY_DISPLAY_UPDATE = Soon,
        BAG_UPDATE_DELAYED = Soon,
        PLAYERBANKSLOTS_CHANGED = Soon,
        PLAYER_EQUIPMENT_CHANGED = Soon,
        PLAYER_ENTERING_WORLD = Soon,
        GET_ITEM_INFO_RECEIVED = ItemName,
        ITEM_DATA_LOAD_RESULT = ItemName,
        PLAYER_REGEN_DISABLED = function(f) if f:Opt("hideCombat") then win:Show(false) end end,
        PLAYER_REGEN_ENABLED = Combat,
    },
    Enable = function(f)
        f.soon, ready = nil, false
        if not win then
            win = P.ListWindow(f, "progress.watch", {
                label = "Watch list", default = { "TOPRIGHT", "TOPRIGHT", -20, -300 }, drop = Drop,
                sample = function()
                    return {
                        { label = "A reputation", value = StandingName(6) .. "  12,400 / 21,000", fraction = 0.59, color = COLORS[6] },
                        { label = "An item", value = "14 / 20", fraction = 0.7, icon = 134400 },
                    }
                end,
            })
        end
        f.window = win
        win:Style()
        Redraw(f)
        -- Right after login the bags may still be empty, which would make goals look freshly reached later.
        f:After(5, function() ready = true; Redraw(f) end)
        -- Shift-clicking an item while the list is being changed adds it, unless it went to chat.
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if not (manage and manage:IsShown()) or type(link) ~= "string" or not IsShiftKeyDown() or ActiveChat() then return end
            local id = tonumber(link:match("|Hitem:(%d+)"))
            if id then Add("item", id, link:match("|h%[(.-)%]|h")) end
        end)
    end,
    Changed = function(f) win:Style(); Redraw(f) end,
    Disable = function()
        win:Show(false)
        if manage then manage:Hide() end
    end,
})
