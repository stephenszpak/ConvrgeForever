-- Loot & Bags: the mailbox and your other characters.
--
--   mailAlts     your characters and recent names beside the name box, and buttons that attach
--                a kind of item to the mail you're writing
--   mailSend     sends marked items and whole item groups to the characters you picked for them
--   mailExpiry   remembers mail with something in it, per character, and warns before it runs out
--
-- Saved in ConvrgeForeverDB.loot.mail (made here, so it's data and not part of a profile):
--   rules["<ruleset>:<faction>"][group] = character name    who gets what
--   recent["<ruleset>:<faction>"] = { name, ... }           newest first, without your own characters
--   box[charKey] = { name, class, realm, faction, seen, more, mails = {
--       { from, subject, items, money, cod, ends, back } } }     keyed like Time Played's;
--                ends = time() it runs out, back = it returns to the sender then
--   postage                                                 copper per attachment
--
-- Sending: an item is only picked up after CF.Protect.Why, L.Still and Stays (all in Check)
-- said nothing against it, one at a time, each seen in its attachment slot before the next. Right
-- before SendMail the attachments, the name, the postage and that no money or cash on delivery is
-- set are looked at again. The next mail waits for MAIL_SEND_SUCCESS; anything else stops it all.
-- SendMail needs no click of its own on this client (only macros may not call it).

local _, CF = ...
local L = CF.Loot
local W, Plain = CF.W, CF.Plain
local M = CF.modules.loot

local RECENT_MAX, POSTAGE = 8, 30
local DAY = 86400

local alts, send, expiry        -- the features
local isOpen = false            -- the mailbox
local job                       -- the one thing being attached or sent: { f, stop = fn(why, unsure) }
local panel                     -- the buttons beside the game's Send Mail page

local function Say(msg) CF.Print(msg, "Mail") end
local function Plural(n, word) return ("%d %s%s"):format(n, word, n == 1 and "" or "s") end

---------------------------------------------------------------------------
-- Data and characters
---------------------------------------------------------------------------
local function Data()
    local d = M.db.mail
    if not d then d = {}; M.db.mail = d end
    d.rules, d.recent, d.box = d.rules or {}, d.recent or {}, d.box or {}
    return d
end

local function Me()
    local name = CF.PlayerName()
    local realm, faction = CF.Ruleset(), Plain(UnitFactionGroup("player"))
    if not (name and realm and (faction == "Alliance" or faction == "Horde")) then return nil end
    return name, realm, faction, CF.KeyName(name) .. "-" .. realm
end

local function Scoped(t)
    local name, realm, faction = Me()
    if not name then return {} end
    local k = realm .. ":" .. faction
    t[k] = t[k] or {}
    return t[k]
end

-- Your other characters that mail can go to: { name, class, level }, by name. Read from what Time
-- Played and Stash saved. Names there are written as the game writes them.
local function Alts()
    local list, seen = {}, {}
    local me, realm, faction = Me()
    if not me then return list end
    local function Add(name, class, level)
        if type(name) ~= "string" or name == "" or name == me or name == UNKNOWNOBJECT or name == "Unknown" then return end
        -- Saved before surnames were: a first name alone could be somebody else.
        if me:find(" ", 1, true) and not name:find(" ", 1, true) then return end
        local e = seen[name]
        if not e then
            e = { name = name }
            seen[name] = e
            list[#list + 1] = e
        end
        e.class, e.level = e.class or class, e.level or level
    end
    local saved = CF.db or {}
    for _, c in pairs(type(saved.played) == "table" and saved.played.chars or {}) do
        if type(c) == "table" and c.realm == realm and c.faction == faction then Add(c.name, c.class, c.level) end
    end
    local stash = type(saved.stash) == "table" and saved.stash.realms
    local chars = type(stash) == "table" and stash[realm] and stash[realm][faction]
    for name, d in pairs(type(chars) == "table" and chars or {}) do Add(name, type(d) == "table" and d.class or nil) end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

local function IsAlt(name)
    for _, a in ipairs(Alts()) do if a.name == name then return true end end
    return false
end

local function Colored(name, class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and c.colorStr and "|c" .. c.colorStr .. name .. "|r" or name
end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------
-- Item classes and subclasses as they are in this client's item table. The first group that fits counts.
local GROUPS = {
    { "marked", "Marked for mail" },
    { "cloth", "Cloth", 7, 5 },
    { "leather", "Leather", 7, 6 },
    { "metal", "Ore, bars and stone", 7, 7 },
    { "herbs", "Herbs", 7, 9 },
    { "enchanting", "Enchanting materials", 7, 12 },
    { "cooking", "Meat and fish", 7, 8 },
    { "gems", "Gems", 7, 11 },
    { "elemental", "Elemental", 7, 10 },
    { "trade", "Other trade goods", 7 },
    { "recipes", "Recipes", 9 },
    { "consumables", "Potions, food and other consumables", 0 },
    { "gear", "Unbound gear, uncommon or better" },
}
local WEAPON, ARMOR = 2, 4

local function Marked(id) return L.Marks and L.Marks.Get and L.Marks.Get("mail", id) and true or false end

local function IsGear(id)
    local _, _, _, slot, _, class, sub = C_Item.GetItemInfoInstant(id)
    if (class == WEAPON or class == ARMOR) and slot and slot ~= "" and slot ~= "INVTYPE_NON_EQUIP_IGNORE" then return class, sub end
end

local function GroupOf(id, quality)
    local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id)
    for _, g in ipairs(GROUPS) do
        if g[3] and g[3] == class and (not g[4] or g[4] == sub) then return g[1] end
    end
    if (quality or 0) >= 2 and IsGear(id) then return "gear" end
end

-- The kinds of weapon and armor each class can learn, out of SORTS. Kinds not in SORTS (cloth,
-- rings, fishing poles...) are never called unusable; doubtful ones count as usable.
local SORTS = {
    [WEAPON] = { [0] = true, true, true, true, true, true, true, true, true, [10] = true, [13] = true, [15] = true, [16] = true,
        [18] = true, [19] = true },
    [ARMOR] = { [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true, [9] = true },
}
local LEARNS = {
    WARRIOR = { [WEAPON] = " 0 1 2 3 4 5 6 7 8 10 13 15 16 18 ", [ARMOR] = " 2 3 4 6 " },
    PALADIN = { [WEAPON] = " 0 1 4 5 6 7 8 ", [ARMOR] = " 2 3 4 6 7 " },
    HUNTER = { [WEAPON] = " 0 1 2 3 6 7 8 10 13 15 16 18 ", [ARMOR] = " 2 3 " },
    ROGUE = { [WEAPON] = " 0 2 3 4 7 13 15 16 18 ", [ARMOR] = " 2 " },
    PRIEST = { [WEAPON] = " 4 10 15 19 ", [ARMOR] = "" },
    SHAMAN = { [WEAPON] = " 0 1 4 5 10 13 15 ", [ARMOR] = " 2 3 6 9 " },
    MAGE = { [WEAPON] = " 7 10 15 19 ", [ARMOR] = "" },
    WARLOCK = { [WEAPON] = " 7 10 15 19 ", [ARMOR] = "" },
    DRUID = { [WEAPON] = " 4 5 6 10 13 15 ", [ARMOR] = " 2 8 " },
}
local function NeverWorn(id)
    local class, sub = IsGear(id)
    local learns = LEARNS[Plain((select(2, UnitClass("player")))) or ""]
    if not (class and learns and SORTS[class][sub]) then return false end
    return not learns[class]:find(" " .. sub .. " ", 1, true)
end

-- Why the game wouldn't take it, or why it's not for the mail.
local function Stays(info, bag, slot)
    if Plain(info.isLocked) ~= false and info.isLocked ~= nil then return "in use" end
    if Plain(info.isBound) == nil then return "can't be read right now" end
    if info.isBound then return "bound to you" end
    if ItemLocation and C_Item.CanBeRefunded then
        local loc = ItemLocation:CreateFromBagAndSlot(bag, slot)
        if C_Item.DoesItemExist(loc) and C_Item.CanBeRefunded(loc) then return "can still be refunded" end
    end
end

-- Asked again for every item right before it's picked up. nil = it may go.
local function Check(item)
    local ok, why = pcall(function()
        local info = C_Container.GetContainerItemInfo(item.bag, item.slot)
        if not info or not L.Still(item.bag, item.slot, item.id, item.count) then return "moved or in use" end
        return Stays(info, item.bag, item.slot) or CF.Protect.Why(item.id, item.bag, item.slot)
    end)
    if not ok then return "can't be checked right now" end
    return why
end

local function Item(info, bag, slot)
    local id = info.itemID
    return { id = id, bag = bag, slot = slot, count = Plain(info.stackCount) or 1, quality = Plain(info.quality),
        name = Plain(info.itemName) or Plain(C_Item.GetItemNameByID(id)) or "Item " .. id }
end

---------------------------------------------------------------------------
-- Attaching
---------------------------------------------------------------------------
local function Slots() return ATTACHMENTS_MAX_SEND or 12 end

local function CanMail()
    return SendMail and ClickSendMailItemButton and HasSendMailItem and GetSendMailItem and GetSendMailPrice
        and SetSendMailMoney and SetSendMailCOD and GetSendMailMoney and GetSendMailCOD and GetCursorInfo and true or false
end

local function Ready()
    return isOpen and MailFrame and MailFrame:IsShown() and not InCombatLockdown() and true or false
end

local function FreeSlot()
    for i = 1, Slots() do if not HasSendMailItem(i) then return i end end
end

local function Holds(at, item)
    if not HasSendMailItem(at) then return false end
    local _, id, _, count = GetSendMailItem(at)
    return Plain(id) == item.id and Plain(count) == item.count
end

local function Detach(items)
    if not Ready() then return end      -- closing the mailbox gives everything back by itself
    for _, item in ipairs(items) do
        if item.at and Holds(item.at, item) then ClickSendMailItemButton(item.at, true) end
        item.at = nil
    end
    if CursorHasItem() then ClearCursor() end
end

-- Attaches items one after another while job j lasts, then done(attached, skipped, left).
-- skipped = { { item, why } }; left = how many there was no room for.
local function Attach(j, items, done)
    local i, on, skipped = 0, {}, {}
    j.on = on
    local Step
    local function Skip(item, why) skipped[#skipped + 1] = { item, why } end
    local function Wait(item, tries)
        if job ~= j then return end
        if not Ready() then return j.stop("the mailbox isn't open any more") end
        if Holds(item.at, item) then
            on[#on + 1] = item
            return Step()
        end
        if CursorHasItem() or tries <= 0 then
            ClearCursor()
            item.at = nil
            Skip(item, "the game wouldn't take it")
            return Step()
        end
        j.f:After(0.1, function() Wait(item, tries - 1) end)
    end
    function Step()
        while job == j do
            i = i + 1
            local item = items[i]
            if not item then return done(on, skipped, 0) end
            if not Ready() then return j.stop("the mailbox isn't open any more") end
            local at = FreeSlot()
            if not at then return done(on, skipped, #items - i + 1) end
            if GetCursorInfo() then return j.stop("you're holding something") end
            local why = Check(item)
            if why then
                Skip(item, why)
            else
                C_Container.PickupContainerItem(item.bag, item.slot)
                local kind, id = GetCursorInfo()
                if kind == "item" and Plain(id) == item.id then
                    item.at = at
                    ClickSendMailItemButton(at)
                    return Wait(item, 20)
                end
                ClearCursor()
                Skip(item, "couldn't be picked up")
            end
        end
    end
    Step()
end

local function Stop(why, unsure) if job then job.stop(why, unsure) end end

local ATTACH = {
    { "trade", "Trade goods", "All unbound trade goods: cloth, ore, herbs and so on.",
        function(item) return select(6, C_Item.GetItemInfoInstant(item.id)) == 7 end },
    { "consumables", "Consumables", "All unbound potions, food, scrolls and other consumables.",
        function(item) return select(6, C_Item.GetItemInfoInstant(item.id)) == 0 end },
    { "gear", "Gear you can't use", "Unbound weapons and armor of a kind your class never learns to use.",
        function(item) return (item.quality or 0) >= 1 and NeverWorn(item.id) end },
    { "marked", "Marked for mail", "Everything you marked for mail.", function(item) return Marked(item.id) end },
}

local function AttachKind(f, def)
    if job then Say("One thing at a time: something is already being attached or sent.") return end
    if not (CanMail() and Ready()) then Say("Open a mailbox first, out of combat.") return end
    local items, held = {}, 0
    L.EachStack(function(info, bag, slot)
        local item = Item(info, bag, slot)
        if def[4](item) then
            if Check(item) then held = held + 1 else items[#items + 1] = item end
        end
    end)
    if #items == 0 then
        Say(held > 0 and ("Nothing to attach: %s bound or protected."):format(held == 1 and "the only one is" or held .. " are")
            or "Nothing like that in your bags.")
        return
    end
    local j = { f = f }
    job = j
    j.stop = function(why)
        if job ~= j then return end
        job = nil
        Say("Stopped attaching: " .. why .. ".")
    end
    Attach(j, items, function(on, skipped, left)
        job = nil
        local text = ("Attached %s."):format(Plural(#on, "stack"))
        if left > 0 then text = text .. (" %d more for the next mail."):format(left) end
        if #skipped > 0 then text = text .. (" Left out: %s, %s."):format(skipped[1][1].name, skipped[1][2]) end
        Say(text)
    end)
end

---------------------------------------------------------------------------
-- Our windows
---------------------------------------------------------------------------
local function Window(name, title, w, h)
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetSize(w, h)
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
    f.title = W.Text(f, 16, 1, 1, 1, "title")
    f.title:SetPoint("TOPLEFT", 14, -12)
    f.title:SetText(W.Title(title))
    f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)
    f:SetScript("OnShow", function(self) self:Refresh() end)
    return f
end

local function Open(f)
    if f:IsShown() then f:Refresh() else f:Show() end
    W.ApplySkin(f)
end

---------------------------------------------------------------------------
-- Who gets what
---------------------------------------------------------------------------
local rulesWin, sendWin

local function ShowRules()
    if not rulesWin then
        local f = Window("ConvrgeForeverMailRules", "Who gets what", 460, 104 + #GROUPS * 26)
        rulesWin = f
        f.note = W.Text(f, 11, 0.6, 0.6, 0.6)
        W.Span(f.note, f, 14, 36, nil, 14)
        f.note:SetText("Your other characters on this ruleset and faction. Marked items go first; an item in two groups follows the upper one.")
        f.picks, f.options = {}, {}
        for i, g in ipairs(GROUPS) do
            f.picks[i] = W.Pick(f, g[2], f.options, function() return Scoped(Data().rules)[g[1]] or false end, function(v)
                Scoped(Data().rules)[g[1]] = v or nil
                if sendWin and sendWin:IsShown() then sendWin:Refresh() end
            end)
            f.picks[i]:SetPoint("TOPLEFT", 14, -(72 + (i - 1) * 26))
            f.picks[i].button:ClearAllPoints()
            f.picks[i].button:SetPoint("LEFT", f.picks[i], "LEFT", 250, 0)
        end
        function f:Refresh()
            wipe(self.options)
            self.options[1] = { false, "Nobody" }
            for _, a in ipairs(Alts()) do self.options[#self.options + 1] = { a.name, a.name } end
            -- Picked once, but not known (any more): shown, so it can be changed.
            for _, name in pairs(Scoped(Data().rules)) do
                local known = false
                for _, o in ipairs(self.options) do if o[1] == name then known = true end end
                if not known then
                    self.options[#self.options + 1] = { name, name .. (name == CF.PlayerName() and " (this character)" or " (not known)") }
                end
            end
            for _, p in ipairs(self.picks) do p.Refresh() end
        end
    end
    Open(rulesWin)
end

---------------------------------------------------------------------------
-- What would be sent
---------------------------------------------------------------------------
local function Postage()
    local d = Data()
    if d.postage then return d.postage end
    local p = GetSendMailPrice and Plain(GetSendMailPrice())     -- an empty mail costs as much as one with one item
    return isOpen and not HasSendMailItem(1) and type(p) == "number" and p > 0 and p or POSTAGE
end

-- { mails = { { to, items, price } }, held = { { item, why } }, stacks, price }.
-- out["bag:slot:id"] = true leaves a stack out.
local function Plan(out)
    local rules = Scoped(Data().rules)
    local plan = { mails = {}, held = {}, stacks = 0, price = 0 }
    local me = CF.PlayerName()
    local by, names, known = {}, {}, {}
    for _, a in ipairs(Alts()) do known[a.name] = true end
    L.EachStack(function(info, bag, slot)
        local item = Item(info, bag, slot)
        local marked = Marked(item.id)
        local to = marked and rules.marked
        if not to and item.quality ~= 0 then
            local g = GroupOf(item.id, item.quality)
            to = g and rules[g]
        end
        if not to and not marked or to == me then return end
        item.key = ("%d:%d:%d"):format(bag, slot, item.id)
        local why = not to and "nobody picked for marked items" or not known[to] and to .. " isn't one of your characters here"
            or Check(item) or out[item.key] and "left out"
        if why then
            -- Bound and protected things are only worth a line when they were asked for by hand.
            if marked or out[item.key] then plan.held[#plan.held + 1] = { item, why } end
            return
        end
        if not by[to] then by[to] = {}; names[#names + 1] = to end
        table.insert(by[to], item)
    end)
    table.sort(names)
    local each = Postage()
    for _, to in ipairs(names) do
        table.sort(by[to], function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return a.key < b.key
        end)
        for i, item in ipairs(by[to]) do
            if (i - 1) % Slots() == 0 then plan.mails[#plan.mails + 1] = { to = to, items = {}, price = 0 } end
            local mail = plan.mails[#plan.mails]
            table.insert(mail.items, item)
            mail.price = mail.price + each
            plan.stacks, plan.price = plan.stacks + 1, plan.price + each
        end
    end
    return plan
end

---------------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------------
local function FormEmpty()
    for i = 1, Slots() do if HasSendMailItem(i) then return false end end
    if SendMailBodyEditBox and (SendMailBodyEditBox:GetText() or "") ~= "" then return false end
    if SendMailMoney and MoneyInputFrame_GetCopper and (MoneyInputFrame_GetCopper(SendMailMoney) or 0) > 0 then return false end
    return true
end

local function Pending() return C_Mail and C_Mail.IsCommandPending and C_Mail.IsCommandPending() and true or false end

-- The attachments are exactly the ones we put there.
local function Exactly(items)
    local n = 0
    for i = 1, Slots() do if HasSendMailItem(i) then n = n + 1 end end
    if n ~= #items or n == 0 then return false end
    for _, item in ipairs(items) do if not Holds(item.at, item) then return false end end
    return true
end

local function Status(text)
    if not sendWin then return end
    sendWin.status:SetText(text or "")
    if sendWin:IsShown() then sendWin:Refresh() end
end

-- Sends a plan the player has just looked at.
local function SendAll(f, plan)
    if job then Say("One thing at a time: something is already being attached or sent.") return end
    if #plan.mails == 0 then return end
    if not (CanMail() and Ready()) then Say("Open a mailbox first, out of combat.") return end
    if not FormEmpty() then Say("There's a mail half written. Send or clear it first.") return end
    if plan.price > GetMoney() then Say("Not enough money for the postage.") return end

    local j = { f = f, mails = 0, stacks = 0, skipped = 0, i = 0 }
    job = j
    local function Total()
        return j.mails > 0 and ("Sent %s in %s."):format(Plural(j.stacks, "stack"), Plural(j.mails, "mail")) or "Nothing was sent."
    end
    j.stop = function(why, unsure)
        if job ~= j then return end
        job = nil
        if not j.sent then Detach(j.on or {}) end
        local text = ("%s Stopped: %s."):format(Total(), why)
        if unsure and j.sent then text = text .. " The last mail may still have gone out." end
        Say(text)
        Status(text)
    end
    local Next
    local function Go(mail, on, skipped)
        j.skipped = j.skipped + #skipped
        if #on == 0 then return Next() end
        if not Ready() then return j.stop("the mailbox isn't open any more") end
        if not Exactly(on) then return j.stop("the attachments changed") end
        if not IsAlt(mail.to) then return j.stop(mail.to .. " isn't one of your characters here") end
        SetSendMailCOD(0)
        SetSendMailMoney(0)
        if Plain(GetSendMailMoney()) ~= 0 or Plain(GetSendMailCOD()) ~= 0 then return j.stop("money was set on the mail") end
        local price = Plain(GetSendMailPrice())
        if type(price) ~= "number" then return j.stop("the postage can't be read") end
        if price > mail.price then
            Data().postage = math.ceil(price / #on)
            return j.stop("the postage is higher than what was shown. Have another look and send again")
        end
        if price > GetMoney() then return j.stop("not enough money for the postage") end
        local subject = #on == 1 and #on[1].name <= 60 and on[1].name or Plural(#on, "stack")
        j.sent, j.now = mail, #on
        local at = j.i
        SendMail(mail.to, subject, "")
        f:After(15, function() if job == j and j.sent and j.i == at then j.stop("the game didn't answer", true) end end)
    end
    function Next(tries)
        if job ~= j then return end
        if not Ready() then return j.stop("the mailbox isn't open any more") end
        if Pending() then
            tries = (tries or 40) - 1
            if tries <= 0 then return j.stop("the mailbox is busy") end
            return f:After(0.25, function() Next(tries) end)
        end
        j.i = j.i + 1
        j.on = nil
        local mail = plan.mails[j.i]
        if not mail then
            job = nil
            local text = Total() .. (j.skipped > 0 and (" %s stayed."):format(Plural(j.skipped, "stack")) or "")
            Say(text)
            return Status(text)
        end
        if not FormEmpty() then return j.stop("something else was put on the mail") end
        Status(("Sending mail %d of %d, to %s..."):format(j.i, #plan.mails, mail.to))
        Attach(j, mail.items, function(on, skipped) Go(mail, on, skipped) end)
    end
    j.arrived = function()
        if not j.sent then return end
        j.mails, j.stacks, j.sent, j.on = j.mails + 1, j.stacks + j.now, nil, nil
        f:After(0.5, function() Next() end)
    end
    Next()
end

local function ShowSend()
    if not sendWin then
        local f = Window("ConvrgeForeverMailSend", "Send to your characters", 500, 440)
        sendWin = f
        f.out = {}
        f.total = W.Text(f, 12)
        W.Span(f.total, f, 14, 36, nil, 14)
        local cols = { { 120, "LEFT" }, { 180, "LEFT", flex = true }, { 40, "RIGHT" }, { 130, "LEFT" } }
        f.head = W.ListHeader(f, cols, { "To", "Item", "Count", "" })
        f.head:SetPoint("TOPLEFT", 14, -58)
        f.head:SetPoint("TOPRIGHT", -14, -58)
        f.list = W.List(f, cols, 20, 14)
        f.list:SetPoint("TOPLEFT", 14, -78)
        f.list:SetPoint("BOTTOMRIGHT", -14, 66)
        f.status = W.Text(f, 11, 0.8, 0.8, 0.8)
        W.Span(f.status, f, 14, 42, "BOTTOM", 14)
        f.send = W.Button(f, "Send", 110, 24, function()
            if job then Stop("you stopped it", true) elseif f.plan then SendAll(send, f.plan) end
        end)
        f.send:SetPoint("BOTTOMLEFT", 14, 10)
        f.rules = W.Button(f, "Who gets what", 120, 24, ShowRules)
        f.rules:SetPoint("LEFT", f.send, "RIGHT", 8, 0)
        function f:Refresh()
            self.send.text:SetText(job and "Stop" or "Send")
            if job then return end      -- the list stays as it was sent until it's done
            local plan = Plan(self.out)
            self.plan = plan
            self.total:SetText(#plan.mails == 0 and "Nothing to send."
                or ("%s to send in %s. Postage: %s"):format(Plural(plan.stacks, "stack"), Plural(#plan.mails, "mail"), L.Money(plan.price)))
            self.send:SetAlpha(#plan.mails > 0 and isOpen and 1 or 0.4)
            local rows = {}
            for i, mail in ipairs(plan.mails) do
                for _, item in ipairs(mail.items) do
                    rows[#rows + 1] = { cols = { mail.to, item.name, tostring(item.count), W.C(W.GREY, "mail " .. i) },
                        onClick = function() self.out[item.key] = true; self:Refresh() end }
                end
            end
            for _, h in ipairs(plan.held) do
                local item, why = h[1], h[2]
                rows[#rows + 1] = { cols = { "stays here", item.name, tostring(item.count), why }, r = 0.5, g = 0.5, b = 0.5,
                    onClick = function() self.out[item.key] = nil; self:Refresh() end }
            end
            self.list:SetData(rows, next(Scoped(Data().rules)) and "Nothing in your bags to send."
                or "Pick who gets what first, with the button below.")
        end
        f:HookScript("OnShow", function(self) if not job then self.status:SetText("Click a stack to leave it out.") end end)
        f:SetScript("OnHide", function(self) wipe(self.out) end)
    end
    Open(sendWin)
end

---------------------------------------------------------------------------
-- At the mailbox
---------------------------------------------------------------------------
local function SetName(name)
    if not SendMailNameEditBox then return end
    SendMailNameEditBox:SetText(name)
    SendMailNameEditBox:ClearFocus()
end

local function NameMenu(button)
    local list = Alts()
    local recent = Scoped(Data().recent)
    if #list + #recent == 0 then
        Say("No other characters known on this ruleset and faction yet. Log into each once with Time Played or Stash on.")
        return
    end
    if MenuUtil and MenuUtil.CreateContextMenu then
        MenuUtil.CreateContextMenu(button, function(_, root)
            if #list > 0 then root:CreateTitle("Your characters") end
            for _, a in ipairs(list) do
                root:CreateButton(Colored(a.name, a.class) .. (a.level and W.C(W.GREY, "  " .. a.level) or ""), function() SetName(a.name) end)
            end
            if #recent > 0 then root:CreateTitle("Recent") end
            for _, name in ipairs(recent) do root:CreateButton(name, function() SetName(name) end) end
        end)
        return
    end
    -- No menus here: each click goes to the next name.
    local names = {}
    for _, a in ipairs(list) do names[#names + 1] = a.name end
    for _, name in ipairs(recent) do names[#names + 1] = name end
    button.at = (button.at or 0) % #names + 1
    SetName(names[button.at])
end

local function Build()
    if panel or not (SendMailFrame and MailFrame and SendMailNameEditBox) then return end
    panel = CreateFrame("Frame", nil, SendMailFrame, "BackdropTemplate")
    panel:SetPoint("TOPLEFT", MailFrame, "TOPRIGHT", 4, -28)
    W.Flat(panel, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    panel.head = W.Text(panel, 11, 0.6, 0.6, 0.6)
    panel.head:SetPoint("TOPLEFT", 8, -8)
    panel.head:SetText("Attach from your bags")
    panel.attach = {}
    for i, def in ipairs(ATTACH) do
        panel.attach[i] = W.Button(panel, def[2], 144, 22, function() AttachKind(alts, def) end)
        W.Tooltip(panel.attach[i], def[3] .. " Things on your keep list, in your gear sets or wanted by quests stay.")
    end
    panel.send = W.Button(panel, "Send to alts...", 144, 22, ShowSend)
    W.Tooltip(panel.send, "Shows what goes to whom and what it costs. Nothing leaves before you click Send there.")

    panel.names = W.Button(SendMailNameEditBox, "v", 18, 18, NameMenu)
    panel.names:SetPoint("RIGHT", SendMailNameEditBox, "RIGHT", -2, 0)
    W.Tooltip(panel.names, "Your characters and recent names")
    W.ApplySkin()
end

local function Update()
    Build()
    if not panel then return end
    local attach = alts.active and alts:Opt("attach")
    local y = 8
    panel.head:SetShown(attach and true or false)
    if attach then y = y + 18 end
    for _, b in ipairs(panel.attach) do
        b:SetShown(attach and true or false)
        if attach then b:SetPoint("TOPLEFT", 8, -y); y = y + 26 end
    end
    panel.send:SetShown(send.active and true or false)
    if send.active then panel.send:SetPoint("TOPLEFT", 8, -y); y = y + 26 end
    panel:SetSize(160, y + 4)
    panel:SetShown((attach or send.active) and true or false)
    panel.names:SetShown(alts.active and true or false)
end

local function Opened()
    isOpen = true
    Update()
    if sendWin and sendWin:IsShown() then sendWin:Refresh() end
end
local function Closed()
    isOpen = false
    Stop("the mailbox closed", true)
    if sendWin then sendWin:Hide() end
end
local function Now()        -- switched on while a mailbox is open
    isOpen = MailFrame and MailFrame:IsShown() and true or false
    if isOpen then Update() end
end
local function Off(f)
    if job and job.f == f then Stop("switched off", true) end
    if panel then Update() end
end

alts = CF:NewFeature("loot", {
    key = "mailAlts", label = "Alts at the mailbox", page = "bank", group = "Mail",
    tip = "A button in the name box lists your characters on this ruleset and faction, and the names you mailed last. "
        .. "Clicking items in your bags works as always.",
    options = {
        { key = "attach", label = "Buttons to attach a kind of item", default = true,
          tip = "Trade goods, consumables, gear you can't use and items marked for mail. You still send the mail yourself." },
        { label = "Forget the recent names", kind = "button", width = 180, click = function()
            wipe(Scoped(Data().recent))
            Say("Recent names forgotten.")
        end },
    },
    events = {
        MAIL_SHOW = Opened,
        MAIL_CLOSED = Closed,
        MAIL_SEND_SUCCESS = function(f)
            local to = f.to
            f.to = nil
            if not to or IsAlt(to) then return end
            local list = Scoped(Data().recent)
            for i = #list, 1, -1 do if list[i]:lower() == to:lower() then table.remove(list, i) end end
            table.insert(list, 1, to)
            for i = #list, RECENT_MAX + 1, -1 do list[i] = nil end
        end,
        MAIL_FAILED = function(f) f.to = nil end,
    },
    Enable = function(f)
        Now()
        f:Hook(nil, "SendMail", function(self, to)
            to = Plain(to)
            self.to = type(to) == "string" and strtrim(to) ~= "" and strtrim(to) or nil
        end)
    end,
    Changed = Update,
    Disable = Off,
})

send = CF:NewFeature("loot", {
    key = "mailSend", label = "Send marked items", page = "bank", group = "Mail",
    tip = "Pick which of your characters gets your herbs, cloth, marked items and so on. A button at the mailbox shows "
        .. "what goes to whom and the postage, and sends it once you click Send. Never money, never cash on delivery.",
    options = {
        { label = "Who gets what", kind = "button", width = 140, click = ShowRules },
        { label = "See what would go", kind = "button", width = 160, click = ShowSend, when = function(f) return f.active end },
    },
    events = {
        MAIL_SHOW = Opened,
        MAIL_CLOSED = Closed,
        MAIL_SEND_SUCCESS = function() if job and job.arrived then job.arrived() end end,
        MAIL_FAILED = function()
            if not (job and job.arrived) then return end
            job.sent = nil      -- it didn't go: take the attachments off again
            Stop("the game refused the mail")
        end,
        MAIL_LOCK_SEND_ITEMS = function() if job and job.arrived then Stop("the game has a question about an item") end end,
        PLAYER_REGEN_DISABLED = function() if job and job.arrived then Stop("you're in combat", true) end end,
    },
    Enable = function()
        Now()
        if L.Marks and L.Marks.OnChange and not send.watching then
            send.watching = true
            L.Marks.OnChange(function() if send.active and sendWin and sendWin:IsShown() then sendWin:Refresh() end end)
        end
    end,
    Disable = function(f)
        Off(f)
        if sendWin then sendWin:Hide() end
        if rulesWin then rulesWin:Hide() end
    end,
})

---------------------------------------------------------------------------
-- Mail that runs out
---------------------------------------------------------------------------
local waitWin

local function Left(sec)
    if sec <= 0 then return "run out" end
    if sec < 3600 then return "under an hour" end
    if sec < DAY then return Plural(math.floor(sec / 3600), "hour") end
    return Plural(math.floor(sec / DAY), "day")
end

local function ReadInbox(f)
    if not isOpen or not (GetInboxNumItems and GetInboxHeaderInfo) then return end
    local name, realm, faction, key = Me()
    if not name then return end
    local n, total = GetInboxNumItems()
    n, total = Plain(n), Plain(total)
    if type(n) ~= "number" then return end
    -- Right after opening, the list is empty until the server answers.
    if n == 0 and GetTime() - (f.openedAt or 0) < 2 then
        if not f.again then
            f.again = true
            f:After(2.5, function() f.again = nil; ReadInbox(f) end)
        end
        return
    end
    local mails = {}
    for i = 1, n do
        local _, _, from, subject, money, cod, days, items = GetInboxHeaderInfo(i)
        money, cod, days, items = Plain(money) or 0, Plain(cod) or 0, Plain(days), Plain(items) or 0
        if type(days) == "number" and (money > 0 or items > 0) then
            local delete = InboxItemCanDelete and Plain(InboxItemCanDelete(i))
            mails[#mails + 1] = { from = Plain(from) or UNKNOWN or "Unknown", subject = Plain(subject) or "", items = items, money = money,
                cod = cod > 0 and cod or nil, ends = time() + math.floor(days * DAY), back = delete == false or nil }
        end
    end
    table.sort(mails, function(a, b) return a.ends < b.ends end)
    Data().box[key] = { name = name, class = Plain((select(2, UnitClass("player")))), realm = realm, faction = faction, seen = time(),
        more = total and total > n and total - n or nil, mails = mails }
    if waitWin and waitWin:IsShown() then waitWin:Refresh() end
end

local function What(m)
    local parts = {}
    if m.items > 0 then parts[1] = Plural(m.items, "item") end
    if m.money > 0 then parts[#parts + 1] = L.Money(m.money) end
    return table.concat(parts, ", ") .. (m.cod and " (cash on delivery)" or "")
end

-- Per character: how many mails run out within `within` seconds, and the first one. Cash on delivery isn't warned about.
local function Expiring(within)
    local list, now = {}, time()
    for key, box in pairs(Data().box) do
        local n, first, gone = 0, nil, 0
        for _, m in ipairs(box.mails or {}) do
            if not m.cod and m.ends - now <= within then
                if m.ends > now then n = n + 1; first = math.min(first or m.ends, m.ends)
                elseif not m.told then gone = gone + 1; m.told = true end
            end
        end
        if n + gone > 0 then list[#list + 1] = { key = key, box = box, n = n, first = first, gone = gone } end
    end
    table.sort(list, function(a, b)
        if (a.first or 0) ~= (b.first or 0) then return (a.first or 0) < (b.first or 0) end
        return a.key < b.key
    end)
    return list
end

local function Warn(f)
    local list = Expiring(f:Opt("days") * DAY)
    local now, most = time(), 8
    for i, e in ipairs(list) do
        if i > most then Say(("...and %d more characters."):format(#list - most)) break end
        local who = Colored(e.box.name or "?", e.box.class)
        if e.n > 0 then Say(("%s: %s about to run out, the first in %s."):format(who, Plural(e.n, "mail"), Left(e.first - now))) end
        if e.gone > 0 then Say(("%s: %s may have run out since the last visit to a mailbox."):format(who, Plural(e.gone, "mail"))) end
    end
    local soon = 0
    for _, e in ipairs(list) do soon = soon + e.n end
    if soon > 0 and f:Opt("screen") then
        CF.Alerts.Show({ key = "mailExpiry", text = ("%s about to run out"):format(Plural(soon, "mail")), icon = "Interface\\Icons\\INV_Letter_15",
            color = { 1, 0.75, 0.3 }, seconds = 6 })
    end
end

local function ShowWaiting()
    if not waitWin then
        local f = Window("ConvrgeForeverMailWaiting", "Mail waiting for your characters", 560, 400)
        waitWin = f
        local cols = { { 120, "LEFT" }, { 130, "LEFT", flex = true }, { 150, "LEFT" }, { 90, "RIGHT" } }
        f.head = W.ListHeader(f, cols, { "Character", "Mail", "Holds", "Runs out in" })
        f.head:SetPoint("TOPLEFT", 14, -38)
        f.head:SetPoint("TOPRIGHT", -14, -38)
        f.list = W.List(f, cols, 20, 14)
        f.list:SetPoint("TOPLEFT", 14, -58)
        f.list:SetPoint("BOTTOMRIGHT", -14, 52)
        f.note = W.Text(f, 11, 0.6, 0.6, 0.6)
        W.Span(f.note, f, 14, 12, "BOTTOM", 14)
        f.note:SetText("As of each character's last visit to a mailbox. Mail another player sent goes back to them when it runs out; "
            .. "returned mail and mail from the auction house or an NPC is deleted. Cash on delivery isn't warned about.")
        function f:Refresh()
            local rows, now = {}, time()
            for _, box in pairs(Data().box) do
                for _, m in ipairs(box.mails or {}) do
                    local left = m.ends - now
                    local text = Left(left)
                    if left < DAY then text = W.C(W.RED, text) elseif left < 3 * DAY then text = W.C(W.YELLOW, text) end
                    rows[#rows + 1] = { ends = m.ends, cols = { Colored(box.name or "?", box.class), m.subject ~= "" and m.subject or m.from, What(m), text },
                        tip = function(tt)
                            tt:SetText(m.subject ~= "" and m.subject or "No subject", 1, 1, 1)
                            tt:AddDoubleLine("From", m.from, 0.7, 0.7, 0.7, 1, 1, 1)
                            tt:AddDoubleLine("To", ("%s (%s)"):format(box.name or "?", CF.RulesetLabel(box.realm)), 0.7, 0.7, 0.7, 1, 1, 1)
                            tt:AddDoubleLine("Holds", What(m), 0.7, 0.7, 0.7, 1, 1, 1)
                            if m.cod then tt:AddDoubleLine("To pay", L.Money(m.cod), 0.7, 0.7, 0.7, 1, 1, 1) end
                            tt:AddLine(m.back and "Goes back to the sender when it runs out." or "Deleted when it runs out.", 1, 0.8, 0.2, true)
                        end }
                end
            end
            table.sort(rows, function(a, b) return a.ends < b.ends end)
            self.list:SetData(rows, "No mail with items or money seen yet. Each character's inbox is read when they open a mailbox.")
        end
    end
    Open(waitWin)
end

expiry = CF:NewFeature("loot", {
    key = "mailExpiry", label = "Mail expiry warning", page = "bank", group = "Mail",
    tip = "Remembers mail with items or money for each character while you're at a mailbox, and tells you at login when any "
        .. "of it is about to run out. Sent by a player, it goes back to them; otherwise it's gone.",
    options = {
        { label = "What's waiting", kind = "button", width = 140, click = ShowWaiting },
        { key = "days", label = "Warn this many days ahead", kind = "stepper", min = 1, max = 20, step = 1, big = 5, default = 3 },
        { key = "screen", label = "On screen too, not only in chat", default = true },
    },
    events = {
        MAIL_SHOW = function(f) isOpen = true; f.openedAt = GetTime() end,
        MAIL_INBOX_UPDATE = ReadInbox,
        MAIL_CLOSED = Closed,
    },
    Enable = function(f)
        f.again, f.openedAt = nil, nil
        Now()
        f:After(8, Warn)
    end,
    Disable = function() if waitWin then waitWin:Hide() end end,
})

L.Mail = { Alts = Alts, Plan = Plan, Send = ShowSend, Waiting = ShowWaiting }
