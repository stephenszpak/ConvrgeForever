-- Bag windows: the bank in one window, and what was in it while you're away.
--
-- For Guild.lua too:
--   G.Aside(name)            puts one of the game's own windows out of sight without closing it:
--                            :Take(), :Give(), :Peek(on) shows it for now, .peek
--   G.BankBlocked()          why our bank windows stay shut, in words, or nil
--   G.TabRow(parent, onPick)     a row of tabs: row.x, row.y, row:Set({ { key, label }, ... }, current)
--
-- The game closes the bank as soon as its own window is hidden, and that window also says which bank a right-click in
-- your bags puts things in. So it stays open, at a hundredth of its size and see-through, inside a frame of ours: its own
-- code goes on running and closes everything as always. Nothing is written into it.

local _, CF = ...
local G = CF.Bags
local M = CF.modules.bags
local W, Plain = CF.W, CF.Plain

local TINY = 0.01
local ROW, FOOT = 26, 36               -- the tabs and search under the title bar, the bag slots under the grid
local TRADE_GOODS = 7

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end
local function Money(n) return CF.Loot.Money(n) end

---------------------------------------------------------------------------
-- The game's windows out of sight
---------------------------------------------------------------------------
local asides = {}
function G.Aside(name)
    local a = asides[name]
    if a then return a end
    a = { want = false, peek = false }
    asides[name] = a

    local function Look()
        local small = a.want and not a.peek
        a.holder:SetScale(small and TINY or 1)
        a.holder:SetAlpha(small and 0 or 1)
    end
    -- It only changes parents while it's closed: hiding it, even for a moment, would close the bank.
    function a:Sync()
        local frame = _G[name]
        if not frame then return end
        if not self.holder then
            self.holder = CreateFrame("Frame", nil, UIParent)
            self.holder:SetAllPoints(UIParent)
        end
        Look()
        if not self.hooked then
            self.hooked = true
            frame:HookScript("OnHide", function()
                C_Timer.After(0, function() a.peek = false; CF.Try("game window", a.Sync, a) end)
            end)
        end
        local parent = self.want and self.holder or UIParent
        if frame:GetParent() == parent or frame:IsShown() then return end
        CF.AfterCombat("aside:" .. name, function()
            local to = a.want and a.holder or UIParent
            if frame:GetParent() ~= to and not frame:IsShown() then frame:SetParent(to) end
        end)
    end
    function a:Take() self.want, self.peek = true, false; self:Sync() end
    function a:Give() self.want, self.peek = false, false; if self.holder then self:Sync() end end
    -- Only works for one that was put aside before it opened.
    function a:Peek(on) self.peek = on and true or false; self:Sync() end
    function a:IsAside() local frame = _G[name]; return frame ~= nil and self.holder ~= nil and frame:GetParent() == self.holder end
    return a
end

function G.BankBlocked()
    local why = G.BagsBlocked()
    if why then return why end
    if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return "the Gamepad interface needs the game's own windows" end
end

-- A row of tabs: row:Set({ { key, label }, ... }, current).
function G.TabRow(parent, onPick)
    local row = { buttons = {} }
    function row:Set(list, current)
        local prev
        for i, t in ipairs(list) do
            local b = self.buttons[i]
            if not b then
                b = W.Button(parent, "", 60, 22, function(me) onPick(me.key) end)
                b.bar = W.AccentTexture(b)
                b.bar:SetHeight(2)
                b.bar:SetPoint("BOTTOMLEFT", 1, 1)
                b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
                self.buttons[i] = b
                self.fresh = true
            end
            b.key = t[1]
            b.text:SetText(t[2])
            b:SetWidth(math.max(50, math.ceil(b.text:GetStringWidth()) + 16))
            b.bar:SetShown(t[1] == current)
            local c = t[1] == current and 1 or 0.55
            b.text:SetTextColor(c, c, c)
            b:ClearAllPoints()
            if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", parent, "TOPLEFT", self.x or 8, -(self.y or 33)) end
            b:Show()
            prev = b
        end
        for i = #list + 1, #self.buttons do self.buttons[i]:Hide() end
        if self.fresh then self.fresh = nil; W.ApplySkin() end
    end
    return row
end

---------------------------------------------------------------------------
-- What this client's bank has
---------------------------------------------------------------------------
local bank                      -- the feature
local win, grid, tabs, slots
local view = "Character"        -- or "Account"

local function Kind(which) return Enum.BankType and Enum.BankType[which or view] end
local function Ask(name, kind)
    local fn = C_Bank and C_Bank[name]
    if not (fn and kind) then return nil end
    return Plain(fn(kind))
end
local function CanSee(which)
    local kind = Kind(which)
    return kind ~= nil and Ask("CanViewBank", kind) and true or false
end
local function TabIDs() return Ask("FetchPurchasedBankTabIDs", Kind()) or {} end
local function OwnBags() return C_Bank.ShouldUsePlayerBagsInBank and C_Bank.ShouldUsePlayerBagsInBank() or false end
local function SlotBag() return Enum.BagIndex and Enum.BagIndex[view == "Account" and "Accountbanktab" or "Characterbanktab"] end

---------------------------------------------------------------------------
-- Trade goods into the bank: one stack after another, each looked at again before it goes. The game's own button for it
-- doesn't know what's protected.
---------------------------------------------------------------------------
local function Stays(s)
    local L, kind = CF.Loot, Kind()
    if s.loot then return "something is inside" end
    if L.Marks.Get("mail", s.id) or L.Marks.Get("junk", s.id) then return "marked for something else" end
    if view == "Account" then
        if L.Refundable(s.bag, s.slot) then return "a vendor would still take it back" end
        if C_Bank.IsItemAllowedInBankType and ItemLocation and not C_Bank.IsItemAllowedInBankType(kind, ItemLocation:CreateFromBagAndSlot(s.bag, s.slot)) then
            return "it can't go there"
        end
    end
    return (CF.Protect.Why(s.id, s.bag, s.slot))
end

local function Finish(f, why)
    local job = f.job
    f.job = nil
    if not job then return end
    if job.now and not CF.Loot.Still(job.now.bag, job.now.slot, job.now.id) then job.moved = job.moved + 1 end
    if job.moved > 0 then Say(("Put %d %s of trade goods away."):format(job.moved, job.moved == 1 and "stack" or "stacks")) end
    if why then Say("Stopped: " .. why .. ".")
    elseif job.moved == 0 then Say("There are no trade goods to put away" .. (job.kept > 0 and (" (%d stacks are protected)."):format(job.kept) or ".")) end
end

local function Step(f)
    local job, L = f.job, CF.Loot
    if not job then return end
    if not f.open or view ~= job.view then return Finish(f, "the bank isn't there any more") end
    if InCombatLockdown() then return Finish(f, "combat started") end
    local s = job.now
    if s then
        local info = C_Container.GetContainerItemInfo(s.bag, s.slot)
        if info and Plain(info.itemID) == s.id and Plain(info.stackCount or 1) == s.n then
            job.tries = job.tries + 1
            if job.tries > 12 then job.now = nil; return Finish(f, "there's no room left, or the bank doesn't take it") end
            return f:After(0.2, Step)
        elseif info and Plain(info.itemID) == s.id then job.now = nil; return Finish(f, "there's no room for the rest") end
        job.now, job.moved = nil, job.moved + 1
    end
    if CursorHasItem() then return Finish(f, "something is on your cursor") end
    repeat
        s = table.remove(job.list, 1)
        if not s then return Finish(f) end
        local now = L.Stack(s.bag, s.slot)
    until now and now.id == s.id and now.n == s.n and not Stays(now)
    job.now, job.tries = s, 0
    C_Container.UseContainerItem(s.bag, s.slot, nil, Kind(), false)
    f:After(0.2, Step)
end

local function PutAway(f)
    if f.job or not f.open then return end
    if InCombatLockdown() then return Say("Not in combat.") end
    local other = CF:Feature("loot", "bankMarks")
    if other and other.active and other.job then return Say("Marked items are still on their way to the bank. Try again in a moment.") end
    local job = { list = {}, moved = 0, kept = 0, view = view }
    CF.Loot.EachStack(function(info, bag, slot)
        if select(6, C_Item.GetItemInfoInstant(info.itemID)) ~= TRADE_GOODS then return end
        local s = CF.Loot.Stack(bag, slot)
        if not s then return end
        if Stays(s) then job.kept = job.kept + 1 else job.list[#job.list + 1] = s end
    end)
    f.job = job
    Step(f)
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local Draw
local function BagSlot(i)
    local b = slots[i]
    if b then return b end
    b = CreateFrame("Button", nil, win.body, "BackdropTemplate")
    b:SetSize(28, 28)
    W.Flat(b, 0.1, 0.1, 0.1, 1, 0.24, 0.24, 0.24, 1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 1, -1)
    b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b:RegisterForClicks("LeftButtonUp")
    b:RegisterForDrag("LeftButton")
    local function Pickup()
        local bag = OwnBags() and b.mine and SlotBag()
        if bag then C_Container.PickupContainerItem(bag, i) end
    end
    b:SetScript("OnClick", Pickup)
    b:SetScript("OnDragStart", Pickup)
    b:SetScript("OnReceiveDrag", Pickup)
    b:SetScript("OnEnter", function()
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
        local bag = OwnBags() and SlotBag()
        if not (b.has and bag and GameTooltip:SetBagItem(bag, i)) then
            GameTooltip:SetText(b.name or b.mine and (i == 1 and "The bank itself" or "Room for a bag: drop one here") or "Not bought yet", 1, 1, 1)
        end
        GameTooltip:Show()
        if b.mine and grid then grid:Highlight(b.mine) end
    end)
    b:SetScript("OnLeave", function() GameTooltip_Hide(); if grid then grid:Highlight(nil) end end)
    slots[i] = b
    return b
end

local function DrawSlots()
    local kind = Kind()
    local data, most = Ask("FetchPurchasedBankTabData", kind) or {}, Ask("FetchMaxNumBankTabs", kind) or 0
    for i = 1, math.max(most, #slots) do
        if i > most then slots[i]:Hide()
        else
            local b, tab = BagSlot(i), data[i]
            local own = OwnBags()
            local info = own and tab and SlotBag() and C_Container.GetContainerItemInfo(SlotBag(), i)
            b.mine = tab and Num(tab.ID) or nil
            b.has = info and true or false
            b.name = not own and tab and Plain(tab.name) or nil
            b.icon:SetTexture(info and Plain(info.iconFileID) or tab and (not own and Plain(tab.icon) or i == 1 and "Interface\\Minimap\\Tracking\\Banker") or nil)
            b:SetAlpha(tab and 1 or 0.35)
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", win.body, "BOTTOMLEFT", win.PAD + (i - 1) * 31, 8)
            b:Show()
        end
    end
    -- The game asks before it takes the money: this is its own button for it, only the look is ours.
    local next = Ask("FetchNextPurchasableBankTabData", kind)
    local can = most > 0 and not Ask("HasMaxBankTabs", kind) and Ask("CanPurchaseBankTab", kind) and next
    if can and not win.buy then
        local ok, b = pcall(CreateFrame, "Button", nil, win.body, "BankPanelPurchaseButtonScriptTemplate, BackdropTemplate")
        if ok and b then
            b:SetSize(120, 22)
            W.Flat(b, 0.12, 0.12, 0.12, 1, 0.24, 0.24, 0.24, 1)
            b.label = W.Text(b, 12, 1, 1, 1)
            b.label:SetPoint("CENTER")
            W.ApplySkin()
            win.buy = b
        end
    end
    local b = win.buy
    if b then
        b:SetShown(can and true or false)
        if can then
            if b:GetAttribute("overrideBankType") ~= kind then CF.AfterCombat("bank buy", function() b:SetAttribute("overrideBankType", Kind()) end) end
            b.label:SetText("Buy one: " .. Money(Num(next.tabCost) or 0))
            b.label:SetTextColor(1, next.canAfford and 1 or 0.4, next.canAfford and 1 or 0.4)
            b:SetWidth(b.label:GetStringWidth() + 18)
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", win.body, "BOTTOMLEFT", win.PAD + most * 31 + 4, 11)
        end
    end
    return most * 31 + (can and b and b:GetWidth() + 10 or 0)
end

local function Options()
    local def = grid.def
    local sections = bank:Opt("sections")
    def.columns, def.size, def.gap = bank:Opt("columns"), bank:Opt("size"), 4
    def.section = sections and function(_, _, item) return item and G.SectionOf(item) or "empty" end or nil
    def.order = sections and function()
        local list = {}
        for _, sec in ipairs(G.Sections()) do list[#list + 1] = sec end
        list[#list + 1] = { key = "empty", label = "Empty" }
        return list
    end or nil
    def.foldEmpty = bank:Opt("foldEmpty")
end

local function Resize(width, height)
    if not win then return end
    win:Fit(math.max(width, win.least or 0), ROW + height + FOOT)
    local room = grid.items + grid.free
    win.title:SetText(room > 0 and ("Bank  |cff999999%d of %d|r"):format(grid.items, room) or "Bank")
end

local LOCKED = { [1] = "Another character is using the Warband bank right now.", [2] = "The Warband bank isn't available right now." }

function Draw(f)
    if not (win and win:IsShown()) then return end
    local list = { { "Character", "Bank" } }
    if CanSee("Account") then list[2] = { "Account", "Warband bank" } elseif view == "Account" then view = "Character" end
    tabs:Set(#list > 1 and list or {}, view)
    local why = Ask("FetchBankLockedReason", Kind())
    why = why and why ~= 0 and (LOCKED[why] or "This bank can't be used right now.") or nil
    win.note:SetText(why or #TabIDs() == 0 and "You have no room in this bank yet." or "")

    local x = DrawSlots()
    local money = Ask("DoesBankTypeSupportMoneyTransfer", Kind()) and true or false
    for _, b in ipairs({ win.put, win.take }) do b:SetShown(money) end
    win.money:SetText(money and Money(Ask("FetchDepositedMoney", Kind()) or 0) or "")
    win.goods:SetShown(not why)
    local sorting = CF:Feature("bags", "sorting")
    win.sort:SetShown(sorting and sorting.active or false)
    win:Tools()
    win.hint:SetShown(view == "Account")
    win.least = math.max(x + (money and 260 or 0), 400)
    win:Style({ theme = bank:Opt("theme"), alpha = bank:Opt("alpha") / 100, scale = bank:Opt("scale") / 100 })
    Options()
    grid:Layout()
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.1, function() f.soon = nil; Draw(f) end)
end

local function AskMoney(which) return function()
    local other = which == "DEPOSIT" and "WITHDRAW" or "DEPOSIT"
    StaticPopup_Hide("BANK_MONEY_" .. other)
    StaticPopup_Show("BANK_MONEY_" .. which, nil, nil, { bankType = Kind() })
end end

local aside
local function Build(f)
    if win then return end
    win = G.NewShell("bank", {
        name = "ConvrgeForeverBank", label = "Bank", title = "Bank", default = { "TOPLEFT", "TOPLEFT", 40, -120 },
        active = function() return f.active and win:IsShown() end,
        onHide = function()
            grid:Highlight(nil)
            G.SetSearch("")
            if f.job then Finish(f, "the window closed") end
            if f.open and not win.leaving and C_Bank and C_Bank.CloseBankFrame then C_Bank.CloseBankFrame() end
        end,
    })
    slots = {}
    win.game = win:AddButton("Game's", 56, "The game's own bank window, until you close it.", function()
        win.leaving = true
        win:Hide()
        win.leaving = nil
        aside:Peek(true)
    end)
    win.sort = win:AddButton("Sort", 40, "Tidies up this bank. How is set under Sections & sorting.", function() G.Sort(view == "Account" and "warband" or "bank") end)
    win.goods = win:AddButton("Put trade goods away", 146,
        "Cloth, ore, herbs, leather and the like go from your bags to this bank, except what's protected or marked for something else.",
        function() PutAway(f) end)
    tabs = G.TabRow(win.body, function(key) view = key; Draw(f) end)
    win.search = G.SearchBox(win.body, 170)
    win.search:SetPoint("TOPRIGHT", win.body, "TOPRIGHT", -win.PAD, -win.TOP)
    win.note = W.Text(win.body, 12, 1, 0.8, 0.3)
    win.note:SetPoint("TOPLEFT", win.PAD + 2, -win.TOP - ROW - 6)
    win.money = W.Text(win.body, 12, 1, 1, 1)
    win.money:SetPoint("BOTTOMRIGHT", -win.PAD, 14)
    win.take = W.Button(win.body, "Take", 50, 20, AskMoney("WITHDRAW"))
    win.take:SetPoint("RIGHT", win.money, "LEFT", -8, 0)
    win.put = W.Button(win.body, "Put in", 54, 20, AskMoney("DEPOSIT"))
    win.put:SetPoint("RIGHT", win.take, "LEFT", -4, 0)
    win.hint = CreateFrame("Frame", nil, win.body)
    win.hint:SetSize(16, 16)
    win.hint:SetPoint("RIGHT", win.search, "LEFT", -4, 0)
    win.hint:EnableMouse(true)
    local mark = W.Text(win.hint, 12, 1, 0.8, 0.3)
    mark:SetPoint("CENTER")
    mark:SetText("?")
    W.Tooltip(win.hint, "Drag things here to put them in the Warband bank. A right-click in your bags puts them in your own bank: the game decides that by its own window.")

    grid = G.NewGrid(win.body, { bags = TabIDs, columns = 14, size = 37, gap = 4, onSize = Resize,
        onHeader = function(key, button, header) if key ~= "empty" then G.HeaderClick(key, button, header) end end,
        onDrop = function(key, id) if key ~= "empty" then G.DropOnSection(key, id) end end })
    grid:SetPoint("TOPLEFT", win.body, "TOPLEFT", win.PAD, -win.TOP - ROW)
    W.ApplySkin()
end

function G.BankShown() return win ~= nil and win:IsShown() end

local function Open(f)
    f.open = true
    if not aside:IsAside() or aside.peek then return end        -- the game's was open first: next time
    -- In a fight the window can't be made, and maybe not shown: the game's own does for once.
    if InCombatLockdown() and (not win or win:IsProtected()) then return aside:Peek(true) end
    Build(f)
    view = Ask("CanViewBank", Kind("Character")) == false and CanSee("Account") and "Account" or "Character"
    G.SetSearch("")
    win:Show()
    Draw(f)
end

local function Close(f)
    f.open = nil
    if win then win:Hide() end
    if aside then aside.peek = false; aside:Sync() end
end

---------------------------------------------------------------------------
-- Away from the bank: Stash's counts, only to look at
---------------------------------------------------------------------------
local away, who
local function AwayList()
    local S = CF.modules.stash
    if not (S and S.running and S.Current) then return nil end
    local list, mine = {}, S.Current()
    S.ForEachChar(function(name, realm, faction, d)
        if type(d.bank) == "table" and next(d.bank) then
            list[#list + 1] = { key = name .. "|" .. realm .. "|" .. faction, label = S.CharLabel(name, realm, faction, d.class), items = d.bank,
                mine = d == mine }
        end
    end)
    table.sort(list, function(a, b) if a.mine ~= b.mine then return a.mine end return a.key < b.key end)
    local shared = S.Warband and S.Warband()
    if shared and next(shared) then list[#list + 1] = { key = "warband", label = "Warband bank", items = shared } end
    return list
end

local function DrawAway()
    if not (away and away:IsShown()) then return end
    local list = AwayList()
    if not list or #list == 0 then
        away.pick:Hide()
        away.seen:SetText("")
        away.list:SetData({}, list and "Nothing yet. Open a bank once and it's here from then on." or "Stash keeps count of what's in your banks. Turn it on, then open your bank once.")
        return
    end
    local at = 1
    for i, e in ipairs(list) do if e.key == who then at = i end end
    local e = list[at]
    who = e.key
    away.pick:Show()
    away.pick.text:SetText(e.label .. (#list > 1 and "  ..." or ""))
    away.pick:SetWidth(math.max(110, math.ceil(away.pick.text:GetStringWidth()) + 20))
    away.seen:SetText("As last seen. Only to look at.")
    local match, rows = strtrim(away.search:GetText()):lower(), {}
    for id, n in pairs(e.items) do
        local name = Plain((C_Item.GetItemInfo(id))) or C_Item.GetItemNameByID and Plain(C_Item.GetItemNameByID(id)) or nil
        if not name and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        if match == "" or name and name:lower():find(match, 1, true) then
            rows[#rows + 1] = { sort = name or "~" .. id, itemID = id, cols = { W.ItemName(id), n } }
        end
    end
    table.sort(rows, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.itemID < b.itemID end)
    away.list:SetData(rows, "Nothing by that name.")
end

function G.OpenAway()
    if win and win:IsShown() then return end
    if not away then
        away = G.NewShell("bankAway", { name = "ConvrgeForeverBankAway", label = "Bank, as last seen", title = "Bank, as last seen",
            default = { "CENTER", "CENTER", 0, 0 }, active = function() return away:IsShown() end })
        away:Style({ theme = "auto", alpha = 0.95, scale = 1 })
        away:Fit(360, 420)
        away.search = W.EditBox(away.body, 150, "Search", DrawAway)
        away.search:SetPoint("TOPRIGHT", away.body, "TOPRIGHT", -away.PAD, -away.TOP)
        away.pick = W.Button(away.body, "", 120, 22, function(self)
            local list = AwayList() or {}
            if MenuUtil and MenuUtil.CreateContextMenu then
                MenuUtil.CreateContextMenu(self, function(_, root)
                    for _, e in ipairs(list) do root:CreateRadio(e.label, function() return who == e.key end, function() who = e.key; DrawAway() end) end
                end)
                return
            end
            for i, e in ipairs(list) do if e.key == who then who = list[i % #list + 1].key; return DrawAway() end end
        end)
        away.pick:SetPoint("TOPLEFT", away.body, "TOPLEFT", away.PAD, -away.TOP - 1)
        away.seen = W.Text(away.body, 11, 0.6, 0.6, 0.6)
        away.seen:SetPoint("BOTTOMLEFT", away.PAD, 9)
        away.list = W.List(away.body, { { 240, "LEFT", flex = true }, { 60, "RIGHT" } }, 20, 17)
        away.list:SetPoint("TOPLEFT", away.body, "TOPLEFT", away.PAD, -away.TOP - ROW - 2)
        away.list:SetPoint("BOTTOMRIGHT", away.body, "BOTTOMRIGHT", -away.PAD, 28)
        W.ApplySkin()
        CF.On("GET_ITEM_INFO_RECEIVED", function()
            if not away:IsShown() or away.soon then return end
            away.soon = true
            C_Timer.After(0.5, function() away.soon = nil; CF.Try("bank list", DrawAway) end)
        end)
    end
    away:Show()
    DrawAway()
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local THEMES = { { "auto", "Like our other windows" } }
for _, t in ipairs(CF.Themes.list) do THEMES[#THEMES + 1] = { t.key, t.label } end

bank = CF:NewFeature("bags", {
    key = "bankWindow", label = "One window for the bank", page = "window", group = "Bank",
    tip = "The whole bank in one window, with search, sections and sorting. Bag slots are bought and filled along its bottom.",
    options = {
        { key = "columns", label = "Columns", kind = "stepper", min = 8, max = 30, step = 1, big = 4, default = 14 },
        { key = "size", label = "Slot size", kind = "stepper", min = 22, max = 56, step = 1, big = 6, default = 36 },
        { key = "sections", label = "In sections, like your bags", default = true },
        { key = "foldEmpty", label = "Empty slots as one", default = false },
        { key = "theme", label = "Colors", kind = "choice", choices = THEMES, default = "auto" },
        { key = "scale", label = "Window size (%)", kind = "stepper", min = 50, max = 150, step = 5, big = 20, default = 100 },
        { key = "alpha", label = "Background (%)", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 92 },
        { label = "See it from anywhere", kind = "button", width = 160, click = function() G.OpenAway() end },
    },
    events = {
        BANKFRAME_OPENED = Open,
        BANKFRAME_CLOSED = Close,
        BANK_TABS_CHANGED = Soon, BANK_TAB_SETTINGS_UPDATED = Soon, BAG_CONTAINER_UPDATE = Soon, PLAYER_MONEY = Soon, ACCOUNT_MONEY = Soon,
        PLAYERBANKSLOTS_CHANGED = function(f) if f.open then for _, bag in ipairs(TabIDs()) do G.Dirty(bag) end Soon(f) end end,
        PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED = function(f) if f.open then for _, bag in ipairs(TabIDs()) do G.Dirty(bag) end Soon(f) end end,
    },
    Enable = function(f)
        f.open, f.soon, f.job = nil, nil, nil
        aside = G.Aside("BankFrame")
        local why = G.BankBlocked() or not (C_Bank and C_Bank.FetchPurchasedBankTabIDs and _G.BankFrame) and "this version of the game has another kind of bank"
        f.shut = why or nil
        if why then return Say(("Our bank window stays shut: %s."):format(why)) end
        aside:Take()
        f:Hook(G, "Redo", Soon)         -- a section was folded, moved or changed
    end,
    Changed = Draw,
    Disable = function(f)
        f.job = nil
        if win then win.leaving = true; win:Hide(); win.leaving = nil end
        f.open = nil
        if aside then aside:Give() end
    end,
})

G.Command("bank", function() G.OpenAway() end, "/cf bank (your banks as last seen)")
