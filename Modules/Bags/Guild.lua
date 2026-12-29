-- Bag Windows: the guild bank in one window: tabs, items, money, both logs, the info text and a search through all tabs.
--
-- Its slots aren't bag slots, so the buttons are plain ones of ours that do what the game's do: a click picks up or puts
-- down, a right-click takes the stack, Shift splits or links. The game's own window stays open out of sight (G.Aside in
-- Bank.lua): it closes the guild bank when it should, and buying or renaming tabs is left to it.
--
-- The server only sends a tab when it's asked for, so the search asks for the tabs one after another and once per visit.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local W, Plain = CF.W, CF.Plain

local FRAME, PART = "GuildBankFrame", "Blizzard_GuildBankUI"
local SLOTS = 98                        -- in a tab
local ROW, FOOT = 26, 30
local ASK_WAIT, ASK_GAP = 3, 0.4        -- seconds: for a tab that doesn't answer, and between two

local guild                             -- the feature
local win, grid, tabs, modes, list, info, aside
local mode = "items"                    -- or "log", "money", "info"
local found                             -- the search's text while its results are shown instead of a tab
local got, asking, askedAt = {}, nil, 0 -- [tab] = sent this visit; the tab being waited for

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end
local function Money(n) return CF.Loot.Money(n) end

---------------------------------------------------------------------------
-- What's in it
---------------------------------------------------------------------------
local NEEDED = { "GetNumGuildBankTabs", "GetGuildBankTabInfo", "GetGuildBankItemInfo", "GetGuildBankItemLink", "QueryGuildBankTab",
    "GetCurrentGuildBankTab", "SetCurrentGuildBankTab", "PickupGuildBankItem", "AutoStoreGuildBankItem" }
local function Missing()
    if C_GuildBank and C_GuildBank.IsGuildBankEnabled and not C_GuildBank.IsGuildBankEnabled() then return "this client "
        .. "has no guild bank" end
    for _, name in ipairs(NEEDED) do if type(_G[name]) ~= "function" then return "this client has no guild bank" end end
end

-- name, may look, may put in, stacks left to take today (-1: any number)
local function Tab(i)
    local name, _, view, deposit, _, left = GetGuildBankTabInfo(i)
    return Text(name) or "Tab " .. i, Plain(view) and true or false, Plain(deposit) and true or false, Num(left) or 0
end
local function Current() return Num(GetCurrentGuildBankTab()) or 1 end

local cache = {}                -- [tab][slot] = item, the same table until it changes
local function Item(tab, slot)
    local t = cache[tab]
    if not t then t = {}; cache[tab] = t end
    local icon, count, locked, _, quality = GetGuildBankItemInfo(tab, slot)
    icon = Plain(icon)
    if not icon then t[slot] = nil return nil end
    local link, was = Text(GetGuildBankItemLink(tab, slot)), t[slot]
    count, locked, quality = Num(count) or 1, Plain(locked) and true or false, Num(quality)
    if was and not was.loading and was.link == link and was.icon == icon and was.count == count and was.locked == locked then return was end
    local id = link and tonumber(link:match("item:(%d+)"))
    local item = { bag = nil, slot = slot, id = id, link = link, icon = icon, count = count, locked = locked, quality = quality }
    if id then
        local _, kind, subkind, equip, _, class, sub = C_Item.GetItemInfoInstant(id)
        local name, _, q, level = C_Item.GetItemInfo(link)
        item.name = Plain(name) or link:match("%[(.-)%]")
        item.kind, item.subkind, item.class, item.sub, item.level, item.quality = kind, subkind, class, sub, Num(level), quality or q
        item.equip = equip and equip ~= "" and equip ~= "INVTYPE_NON_EQUIP_IGNORE" and equip or nil
        item.loading = not name or nil
    end
    t[slot] = item
    return item
end

---------------------------------------------------------------------------
-- Asking the server, one thing at a time
---------------------------------------------------------------------------
local Draw
local function AskNext(f)
    if not f.open or not found then return end
    if asking and GetTime() - askedAt < ASK_WAIT then return end
    if asking then got[asking] = true; asking = nil end                 -- it isn't coming; don't ask again this visit
    for i = 1, Num(GetNumGuildBankTabs()) or 0 do
        local _, view = Tab(i)
        if view and not got[i] then
            asking, askedAt = i, GetTime()
            QueryGuildBankTab(i)
            f:After(ASK_WAIT + 0.1, AskNext)
            return
        end
    end
end

local function Arrived(f)
    if asking then
        got[asking], asking = true, nil
        f:After(ASK_GAP, AskNext)
    else got[Current()] = true end
end

local function AskFor()
    local tab = Current()
    if mode == "items" then QueryGuildBankTab(tab)
    elseif mode == "log" then QueryGuildBankTab(tab); QueryGuildBankLog(tab)
    elseif mode == "money" then QueryGuildBankLog((MAX_GUILDBANK_TABS or 8) + 1)
    else QueryGuildBankText(tab) end
end

---------------------------------------------------------------------------
-- The buttons
---------------------------------------------------------------------------
local function Click(b, button)
    local tab, slot = Current(), b:GetID()
    if not CursorHasItem() then
        local link = Text(GetGuildBankItemLink(tab, slot))
        if link and HandleModifiedItemClick(link) then return end
        if IsModifiedClick("SPLITSTACK") then
            local item = Item(tab, slot)
            if item and not item.locked and item.count > 1 then StackSplitFrame:OpenStackSplitFrame(item.count, b, "BOTTOMLEFT", "TOPLEFT") end
            return
        end
    end
    local kind, amount = GetCursorInfo()
    if kind == "money" then DepositGuildBankMoney(amount); ClearCursor()
    elseif kind == "guildbankmoney" then ClearCursor()
    elseif button == "RightButton" then AutoStoreGuildBankItem(tab, slot)
    else PickupGuildBankItem(tab, slot) end
end

local function Make(holder, slot)
    local b = CreateFrame("Button", nil, holder)
    b:SetID(slot)
    b.Cooldown = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.Cooldown:SetAllPoints()
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b.SplitStack = function(_, n) SplitGuildBankItem(Current(), slot, n) end        -- called by the game's split window
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.12)
    b:SetScript("OnClick", Click)
    b:SetScript("OnDragStart", function() PickupGuildBankItem(Current(), slot) end)
    b:SetScript("OnReceiveDrag", function() PickupGuildBankItem(Current(), slot) end)
    b:SetScript("OnEnter", function()
        if not Item(Current(), slot) then return end
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
        GameTooltip:SetGuildBankItem(Current(), slot)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip_Hide(); if ResetCursor then ResetCursor() end end)
    return b
end

---------------------------------------------------------------------------
-- Logs
---------------------------------------------------------------------------
-- The game says how long ago in years, months, days and hours.
local function Ago(year, month, day, hour)
    for _, t in ipairs({ { year, "year" }, { month, "month" }, { day, "day" }, { hour, "hour" } }) do
        local n = Num(t[1])
        if n and n > 0 then return ("%d %s%s ago"):format(n, t[2], n == 1 and "" or "s") end
    end
    return "just now"
end

local DID = { deposit = "deposited", withdraw = "took", repair = "repaired for", withdrawForTab = "paid for a tab", buyTab = "bought a tab",
    depositSummary = "guild rewards", buyRename = "paid to rename the guild", refundRename = "was refunded for the rename" }

local function Matches(match, ...)
    if match == "" then return true end
    for i = 1, select("#", ...) do
        local s = select(i, ...)
        if s and tostring(s):lower():find(match, 1, true) then return true end
    end
    return false
end

local function LogRows(match)
    local rows, tab = {}, Current()
    for i = Num(GetNumGuildBankTransactions(tab)) or 0, 1, -1 do
        local kind, name, link, count, from, to, year, month, day, hour = GetGuildBankTransaction(tab, i)
        name, link, count = Text(name) or "Unknown", Text(link), Num(count) or 1
        local what = (link or "?") .. (count > 1 and " x" .. count or "")
        local did = kind == "move" and "moved" or DID[kind]
        if did then
            if kind == "move" and Num(from) and Num(to) then what = ("%s, %s to %s"):format(what, (Tab(from)), (Tab(to))) end
            if Matches(match, name, what) then
                rows[#rows + 1] = { cols = { Ago(year, month, day, hour), name, did, what }, itemID = link and tonumber(link:match("item:(%d+)")) }
            end
        end
    end
    return rows
end

local function MoneyRows(match)
    local rows = {}
    for i = Num(GetNumGuildBankMoneyTransactions()) or 0, 1, -1 do
        local kind, name, amount, year, month, day, hour = GetGuildBankMoneyTransaction(i)
        name, amount = Text(name) or (kind == "depositSummary" and "" or "Unknown"), Num(amount) or 0
        if DID[kind] and Matches(match, name) then
            rows[#rows + 1] = { cols = { Ago(year, month, day, hour), name, DID[kind], amount > 0 and Money(amount) or "" } }
        end
    end
    return rows
end

-- Every tab's matches; a click goes there.
local function FoundRows()
    local fits, rows, waiting = G.Matcher(found), {}, false
    for tab = 1, Num(GetNumGuildBankTabs()) or 0 do
        local name, view = Tab(tab)
        if view and got[tab] then
            for slot = 1, SLOTS do
                local item = Item(tab, slot)
                if item and item.id and fits and fits(item) then
                    rows[#rows + 1] = { itemID = item.id, sort = item.name or "", cols = { name, item.link or item.name, "x" .. item.count, "" }, onClick = function()
                        found = nil
                        SetCurrentGuildBankTab(tab)
                        got[tab] = true
                        Draw(guild)
                        AskFor()
                    end }
                end
            end
        elseif view then waiting = true end
    end
    table.sort(rows, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.cols[1] < b.cols[1] end)
    return rows, waiting
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local function DrawMoney()
    local left = Num(GetGuildBankWithdrawMoney()) or 0
    local has = Num(GetGuildBankMoney()) or 0
    local can = Plain(CanWithdrawGuildBankMoney()) and true or false
    local mine = not can and 0 or left < 0 and has or math.min(left, has)
    win.money:SetText(Money(has) .. "  |cff999999" .. (left < 0 and can and "unlimited" or "withdrawable: " .. Money(mine)) .. "|r")
    win.take:SetAlpha(mine > 0 and 1 or 0.4)
    win.take.can = mine > 0
end

local function Resize(width, height)
    if win then win:Fit(math.max(width, 560), ROW * 2 + height + FOOT) end
end

function Draw(f)
    if not (win and win:IsShown()) then return end
    win:Style({ theme = f:Opt("theme"), alpha = f:Opt("alpha") / 100, scale = f:Opt("scale") / 100 })
    local tab, rows, first = Current(), {}, nil
    for i = 1, Num(GetNumGuildBankTabs()) or 0 do
        local name, view = Tab(i)
        if view then rows[#rows + 1] = { i, name }; first = first or i end
    end
    local name, view, deposit, left = Tab(tab)
    if not view and first and first ~= tab then
        SetCurrentGuildBankTab(first)
        tab, name, view, deposit, left = first, Tab(first)
        AskFor()
    end
    tabs:Set(rows, mode ~= "money" and not found and tab or nil)
    modes:Set({ { "items", "Items" }, { "log", "Log" }, { "money", "Gold log" }, { "info", "Info" } }, mode)

    local why = #rows == 0 and "You don't have permission to view any tabs." or nil
    win.note:SetText(why or "")
    local text = strtrim(win.search:GetText())
    local showList = not why and (mode == "log" or mode == "money" or mode == "items" and found ~= nil)
    grid:SetShown(not why and mode == "items" and not found)
    list:SetShown(showList or false)
    info:SetShown(not why and mode == "info")

    if grid:IsShown() then
        grid.def.bags, grid.def.columns, grid.def.size = { tab }, 14, f:Opt("size")
        grid:Layout()
        win.title:SetText(("Guild Bank  |cff999999%s, %s|r"):format(name,
            not deposit and left == 0 and "view only"
            or (deposit and "can deposit" or "can't deposit") .. (left < 0 and ", unlimited withdrawals" or left == 0 and ", "
                .. "no withdrawals" or (", "
                .. "%d more %s to withdraw today"):format(left, left == 1 and "stack" or "stacks"))))
    else
        Resize(560, 340)
        if showList then
            local data, waiting
            if mode == "log" then data = LogRows(text:lower()) elseif mode == "money" then data = MoneyRows(text:lower()) else data, waiting = FoundRows() end
            list:SetData(data, waiting and "Searching all tabs..." or text ~= "" and "No results." or "This tab "
                .. "is empty.")
            win.title:SetText("Guild Bank" .. (waiting and "  |cff999999searching all tabs...|r" or mode == "items" and "  "
                .. "|cff999999click a result to open its tab|r" or ""))
        elseif info:IsShown() then
            info.text:SetText(Text(GetGuildBankText(tab)) or "This tab has no info text.")
            info.edit:SetShown(type(CanEditGuildTabInfo) == "function" and Plain(CanEditGuildTabInfo(tab)) and true or false)
            win.title:SetText("Guild Bank  |cff999999" .. name .. "|r")
        end
    end
    DrawMoney()
end

local function Soon(f)
    if f.soon or not f.open then return end
    f.soon = true
    f:After(0.05, function() f.soon = nil; Draw(f) end)
end

local function Build(f)
    if win then return end
    win = G.NewShell("guild", {
        name = "ConvrgeForeverGuildBank", label = "Guild Bank", title = "Guild bank", default = { "TOPLEFT", "TOPLEFT", 40, -120 },
        active = function() return f.active and win:IsShown() end,
        onHide = function()
            StaticPopup_Hide("GUILDBANK_WITHDRAW")
            StaticPopup_Hide("GUILDBANK_DEPOSIT")
            if f.open and not win.leaving and CloseGuildBankFrame then CloseGuildBankFrame() end
        end,
    })
    win:AddButton("Game's", 56, "Shows the default window until you close it, for buying, renaming or reordering tabs.", function()
        win.leaving = true
        win:Hide()
        win.leaving = nil
        aside:Peek(true)
    end)
    win.search = W.EditBox(win.body, 200, "Search all tabs", function(text)
        text = strtrim(text)
        found = mode == "items" and text ~= "" and text or nil
        Soon(f)
        if found then AskNext(f) end
    end)
    win.search:SetHeight(20)
    win.search:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", -win.PAD, -win.TOP)
    win.search:HookScript("OnEscapePressed", function(e) e:SetText("") end)
    modes = G.TabRow(win.body, function(key)
        mode = key
        local text = strtrim(win.search:GetText())
        found = mode == "items" and text ~= "" and text or nil
        AskFor()
        Draw(f)
        if found then AskNext(f) end
    end)
    tabs = G.TabRow(win.body, function(tab)
        if mode == "money" then mode = "items" end
        found = nil
        SetCurrentGuildBankTab(tab)
        AskFor()
        Draw(f)
    end)
    tabs.y = win.TOP + ROW
    win.note = W.Text(win.body, 12, 1, 0.8, 0.3)
    win.note:SetPoint("TOPLEFT", win.PAD + 2, -win.TOP - ROW - 6)
    grid = G.NewGrid(win.body, { bags = { 1 }, columns = 14, size = 36, gap = 4, other = true, glow = false,
        read = Item, slots = function() return SLOTS end, make = Make, cooldown = function() end, onSize = Resize })
    grid:SetPoint("TOPLEFT", win.body, "TOPLEFT", win.PAD, -win.TOP - ROW * 2)
    list = W.List(win.body, { { 110, "LEFT" }, { 130, "LEFT" }, { 90, "LEFT" }, { 180, "LEFT", flex = true } }, 18, 18)
    list:SetPoint("TOPLEFT", win.body, "TOPLEFT", win.PAD, -win.TOP - ROW * 2)
    list:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", -win.PAD, FOOT + 6)
    info = CreateFrame("Frame", nil, win.body)
    info:SetPoint("TOPLEFT", win.body, "TOPLEFT", win.PAD, -win.TOP - ROW * 2)
    info:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", -win.PAD, FOOT + 6)
    info.text = W.Text(info, 12, 0.9, 0.9, 0.9)
    W.Span(info.text, info, 4, 4, nil, 4)
    info.edit = W.Button(info, "Edit", 90, 20, function()
        local tab = Current()
        local box = W.TextBox("About This Tab", "Visible to everyone who can view this tab.", Text(GetGuildBankText(tab)) or "", function(text)
            if f.open then SetGuildBankText(tab, text); QueryGuildBankText(tab) else return "The guild bank is closed." end
        end)
        if box and box.ok then box.ok.text:SetText("Save") end
    end)
    info.edit:SetPoint("BOTTOMLEFT", info, "BOTTOMLEFT", 4, 0)
    win.put = W.Button(win.body, "Deposit", 100, 20, function()
        StaticPopup_Hide("GUILDBANK_WITHDRAW")
        StaticPopup_Show("GUILDBANK_DEPOSIT")
    end)
    win.put:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", -win.PAD, 8)
    win.take = W.Button(win.body, "Withdraw", 90, 20, function()
        if not win.take.can then return end
        StaticPopup_Hide("GUILDBANK_DEPOSIT")
        StaticPopup_Show("GUILDBANK_WITHDRAW")
    end)
    win.take:SetPoint("RIGHT", win.put, "LEFT", -4, 0)
    win.money = W.Text(win.body, 12, 1, 1, 1)
    win.money:SetPoint("BOTTOMLEFT", win.PAD + 2, 12)
    W.ApplySkin()
end

---------------------------------------------------------------------------
-- Opening and closing
---------------------------------------------------------------------------
-- The game's window is loaded with the first visit, a moment before it opens: that's when it's put aside.
local function Open(f)
    if f.shut then return end
    if f.open and win and win:IsShown() then return end
    f.open = true
    if not aside:IsAside() or aside.peek then return end
    -- In a fight the window can't be made, and maybe not shown: the game's own does for once.
    if InCombatLockdown() and (not win or win:IsProtected()) then return aside:Peek(true) end
    wipe(got)
    wipe(cache)
    asking, found, mode = nil, nil, "items"
    Build(f)
    win.search:SetText("")
    win:Show()
    Draw(f)
    AskFor()
end

local function Close(f)
    f.open, asking = nil, nil
    if win then win:Hide() end
    if aside then aside.peek = false; aside:Sync() end
end

local function GuildBanker(kind) return Enum.PlayerInteractionType and kind == Enum.PlayerInteractionType.GuildBanker end
-- The game opens its window on the same event, before or after us.
local function Opened(f) f:After(0, Open) end

local THEMES = { { "auto", "Match other windows" } }
for _, t in ipairs(CF.Themes.list) do THEMES[#THEMES + 1] = { t.key, t.label } end

guild = CF:NewFeature("bags", {
    key = "guildBankWindow", label = "Combined guild bank window", page = "window", group = "Guild Bank",
    tip = "Shows tabs, gold, logs and info text in one window, and searches every tab you can view.",
    options = {
        { key = "size", label = "Slot size", kind = "stepper", min = 22, max = 56, step = 1, big = 6, default = 36 },
        { key = "theme", label = "Colors", kind = "choice", choices = THEMES, default = "auto" },
        { key = "scale", label = "Window scale (%)", kind = "stepper", min = 50, max = 150, step = 5, big = 20, default = 100 },
        { key = "alpha", label = "Background opacity (%)", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 92 },
    },
    events = {
        ADDON_LOADED = function(f, name) if name == PART and not f.shut then aside:Take() end end,
        GUILDBANKFRAME_OPENED = Opened,
        GUILDBANKFRAME_CLOSED = Close,
        PLAYER_INTERACTION_MANAGER_FRAME_SHOW = function(f, kind) if GuildBanker(kind) then Opened(f) end end,
        PLAYER_INTERACTION_MANAGER_FRAME_HIDE = function(f, kind) if GuildBanker(kind) then Close(f) end end,
        GUILDBANKBAGSLOTS_CHANGED = function(f) if f.open then Arrived(f); Soon(f) end end,
        GUILDBANK_ITEM_LOCK_CHANGED = Soon, GUILDBANK_UPDATE_TABS = Soon, GUILDBANK_UPDATE_MONEY = Soon,
        GUILDBANK_UPDATE_WITHDRAWMONEY = Soon, GUILDBANKLOG_UPDATE = Soon, GUILDBANK_UPDATE_TEXT = Soon,
        GUILDBANK_TEXT_CHANGED = function(f, tab) if f.open and mode == "info" and Num(tab) == Current() then QueryGuildBankText(tab) end end,
        GET_ITEM_INFO_RECEIVED = function(f) if f.open and found then Soon(f) end end,
    },
    Enable = function(f)
        f.open, f.soon, asking = nil, nil, nil
        aside = G.Aside(FRAME)
        local why = Missing()
        for _, name in ipairs({ "ArkInventory", "Baganator", "Bagnon" }) do if CF.AddOnLoaded(name) then why = why or name .. " "
            .. "can show it" end end
        if not why and InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then why = "the "
            .. "Gamepad UI requires the default windows" end
        f.shut = why
        if why then return Say(("Our guild bank window stays closed: %s."):format(why)) end
        aside:Take()
    end,
    Changed = Draw,
    Disable = function(f)
        if win then win.leaving = true; win:Hide(); win.leaving = nil end
        f.open, asking = nil, nil
        if aside then aside:Give() end
    end,
})
