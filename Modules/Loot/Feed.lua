-- Loot & Bags: the loot feed, loot alerts and gold per hour.
--
-- All three hear about loot from one listener (Listen), which reads the game's chat
-- lines with the client's own wording, so it works in any language. In places where
-- the client hides chat lines from addons, it compares the bags from before and after
-- a loot window instead. What they're told:
--   { kind = "item", id, link, n, how = "loot"|"quest"|"other", name, quality, icon, vendor, quest, bound }
--   { kind = "money", copper }        coins looted, or your share of them
--   { kind = "quest", title, xp, copper }
--   { kind = "rep", name, amount }
--   { kind = "xp", amount }           from a kill
--
-- Gold per hour keeps its data apart from the Gold module's:
--   db.farm = { zones = { [zone] = true }, history = { run, ... } }     newest first
--   char.farm = the run going on: { start, zone, secs, value, money, items = { [id] = { n, value } },
--       at = { [zone] = secs }, paused = "user"|"zone", pausedAt, hand = started by hand, farm = the farm zone it's for, left }

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local L = CF.Loot
local M = CF.modules.loot

local function Say(msg) CF.Print(msg, "Loot") end

local function Number(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end

---------------------------------------------------------------------------
-- Reading chat lines
---------------------------------------------------------------------------
-- Turns a game text such as "%s dies, you gain %d experience." into a function that
-- returns what stood in the %s and %d places, in the order the game filled them.
local patterns = {}
local function Reader(name)
    local text = _G[name]
    if type(text) ~= "string" then return nil end
    local r = patterns[name]
    if r and r.text == text then return r end
    local order, i, out, at = {}, 0, {}, 1
    text = text:gsub("|1[^;|]*;[^;|]*;", "\1"):gsub("|4[^;|]*;", "\1")   -- endings the game picks by number or sound
    while true do
        local s, e, pos, kind = text:find("%%(%d*%$?)[%d%.]*([sdf])", at)
        out[#out + 1] = text:sub(at, (s or 0) - 1):gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("\1", ".-")
        if not s then break end
        i = i + 1
        order[i] = tonumber(pos:match("^(%d+)%$$")) or i
        out[#out + 1] = kind == "s" and "(.+)" or kind == "d" and "(%d+)" or "([%d%.,]+)"
        at = e + 1
    end
    r = { text = _G[name], order = order, pattern = "^" .. table.concat(out) .. "$" }
    patterns[name] = r
    return r
end

local function Read(name, msg)
    local r = Reader(name)
    if not r then return nil end
    local got = { msg:match(r.pattern) }
    if #got == 0 then return nil end
    local args = {}
    for i, v in ipairs(got) do args[r.order[i] or i] = v end
    return args[1], args[2]
end

local COINS = { { "GOLD_AMOUNT", 10000, "Gold" }, { "SILVER_AMOUNT", 100, "Silver" }, { "COPPER_AMOUNT", 1, "Copper" } }
local function Copper(text)
    local total
    for _, c in ipairs(COINS) do
        local r = Reader(c[1])
        local n = r and text:match(r.pattern:sub(2, -2)) or text:match("(%d+)|T[^|]*" .. c[3] .. "Icon")
        if n then total = (total or 0) + tonumber(n) * c[2] end
    end
    return total
end

-- With a number first: the plain ones would take the "x5" for part of the name.
local ITEMS = {
    { "LOOT_ITEM_SELF_MULTIPLE", "loot" }, { "LOOT_ITEM_SELF", "loot" },
    { "LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE", "loot" }, { "LOOT_ITEM_BONUS_ROLL_SELF", "loot" },
    { "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "other" }, { "LOOT_ITEM_PUSHED_SELF", "other" },
    { "LOOT_ITEM_CREATED_SELF_MULTIPLE", "other" }, { "LOOT_ITEM_CREATED_SELF", "other" },
}
local MONEY = { "YOU_LOOT_MONEY_GUILD", "YOU_LOOT_MONEY_MOD", "YOU_LOOT_MONEY", "LOOT_MONEY_SPLIT_GUILD", "LOOT_MONEY_SPLIT_MOD",
    "LOOT_MONEY_SPLIT" }
local KILLS = { "COMBATLOG_XPGAIN_FIRSTPERSON" }
for i = 1, 5 do if i ~= 3 then KILLS[#KILLS + 1] = "COMBATLOG_XPGAIN_EXHAUSTION" .. i end end
for i = 1, #KILLS do
    KILLS[#KILLS + 1] = KILLS[i] .. "_GROUP"
    KILLS[#KILLS + 1] = KILLS[i] .. "_RAID"
end
local REP = { "FACTION_STANDING_INCREASED", "FACTION_STANDING_INCREASED_BONUS", "FACTION_STANDING_INCREASED_ACH_BONUS",
    "FACTION_STANDING_INCREASED_DOUBLE_BONUS", "FACTION_STANDING_INCREASED_ACCOUNT_WIDE",
    "FACTION_STANDING_INCREASED_ACH_BONUS_ACCOUNT_WIDE" }

---------------------------------------------------------------------------
-- The listener
---------------------------------------------------------------------------
local QUEST_CLASS, ON_PICKUP, QUEST_BIND = 12, 1, 4

local hub = { fns = {}, on = false }

local function Tell(what)
    for f, fn in pairs(hub.fns) do if f.active then CF.Try(f.key, fn, f, what) end end
end

-- Item details may take a moment to arrive the first time an item is seen.
local function TellItem(link, n, how, tries)
    local id = tonumber(link:match("item:(%d+)"))
    if not id then return end
    local name, full, quality, _, _, _, _, _, _, icon, vendor, class, _, bind = C_Item.GetItemInfo(link)
    if not name and (tries or 0) < 4 then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        C_Timer.After(0.4, function() if hub.on then CF.Try("loot", TellItem, link, n, how, (tries or 0) + 1) end end)
        return
    end
    Tell({
        kind = "item", id = id, link = full and link:find("|H", 1, true) and link or full or link, n = n, how = how,
        name = name or link:match("%[(.-)%]") or ("Item " .. id),
        quality = quality or tonumber(link:match("|cnIQ(%d)")),
        icon = icon or C_Item.GetItemIconByID and C_Item.GetItemIconByID(id),
        vendor = vendor, quest = class == QUEST_CLASS or bind == QUEST_BIND, bound = bind == ON_PICKUP or bind == QUEST_BIND,
    })
end

-- When chat lines are hidden: what's in the bags as a loot window opens, compared a
-- moment after they change. A line that can be read anyway is taken off, so it
-- isn't told twice.
local function InBags()
    local counts, links = {}, {}
    L.EachStack(function(info)
        local n = Number(info.stackCount) or 1
        counts[info.itemID] = (counts[info.itemID] or 0) + n
        links[info.itemID] = links[info.itemID] or Plain(info.hyperlink)
    end)
    return counts, links
end

local function ChatHidden()
    if hub.hiding then return true end
    local locked = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
    return Plain(locked) and true or false
end

local function Compare()
    local s = hub.snap
    if not s then return end
    s.waiting = nil
    local counts, links = InBags()
    for id, n in pairs(counts) do
        local more = n - (s.counts[id] or 0)
        if more > 0 then TellItem(links[id] or ("item:" .. id), more, "loot") end
    end
    s.counts = counts
    local money = Number(GetMoney())
    if money and s.money and money > s.money then Tell({ kind = "money", copper = money - s.money }) end
    s.money = money
    if s.closed and GetTime() - s.closed >= 2 then hub.snap = nil end
end

local function CompareSoon()
    local s = hub.snap
    if not s or s.waiting then return end
    s.waiting = true
    C_Timer.After(0.5, function() if hub.snap == s then CF.Try("loot", Compare) end end)
end

local function LootOpened()
    if hub.snap then hub.snap.closed = nil return end
    if ChatHidden() then hub.snap = { counts = InBags(), money = Number(GetMoney()) } end
end

local HUB = {
    CHAT_MSG_LOOT = function(msg)
        if CF.IsSecret(msg) then hub.hiding = true return end
        if type(msg) ~= "string" then return end
        hub.hiding = nil
        for _, p in ipairs(ITEMS) do
            local link, n = Read(p[1], msg)
            if link then
                local id = tonumber(link:match("item:(%d+)"))
                n = tonumber(n) or 1
                if id and hub.snap then hub.snap.counts[id] = (hub.snap.counts[id] or 0) + n end
                local quest = p[2] == "other" and hub.quest and GetTime() < hub.quest
                return TellItem(link, n, quest and "quest" or p[2])
            end
        end
    end,
    CHAT_MSG_MONEY = function(msg)
        msg = Plain(msg)
        if type(msg) ~= "string" then return end
        for _, name in ipairs(MONEY) do
            local text = Read(name, msg)
            local copper = text and Copper(text)
            if copper and copper > 0 then
                if hub.snap and hub.snap.money then hub.snap.money = hub.snap.money + copper end
                return Tell({ kind = "money", copper = copper })
            end
        end
    end,
    CHAT_MSG_COMBAT_FACTION_CHANGE = function(msg)
        msg = Plain(msg)
        if type(msg) ~= "string" then return end
        for _, name in ipairs(REP) do
            local faction, n = Read(name, msg)
            if tonumber(n) then return Tell({ kind = "rep", name = faction, amount = tonumber(n) }) end
        end
    end,
    CHAT_MSG_COMBAT_XP_GAIN = function(msg)
        msg = Plain(msg)
        if type(msg) ~= "string" then return end
        for _, name in ipairs(KILLS) do
            local _, n = Read(name, msg)
            if tonumber(n) then return Tell({ kind = "xp", amount = tonumber(n) }) end
        end
    end,
    -- Quest items reach the bags just before or after the quest is handed in.
    QUEST_COMPLETE = function() hub.quest = math.huge end,
    QUEST_FINISHED = function() if hub.quest == math.huge then hub.quest = GetTime() + 3 end end,
    QUEST_TURNED_IN = function(id, xp, copper)
        hub.quest = GetTime() + 3
        id, xp, copper = Number(id), Number(xp) or 0, Number(copper) or 0
        if not id then return end
        Tell({ kind = "quest", title = C_QuestLog.GetTitleForQuestID and Plain(C_QuestLog.GetTitleForQuestID(id)), xp = xp, copper = copper })
    end,
    LOOT_READY = LootOpened,
    LOOT_OPENED = LootOpened,
    LOOT_CLOSED = function()
        local s = hub.snap
        if not s then return end
        s.closed = GetTime()
        C_Timer.After(2.1, function() if hub.snap == s and s.closed then CF.Try("loot", Compare) end end)
    end,
    BAG_UPDATE_DELAYED = CompareSoon,
    PLAYER_MONEY = CompareSoon,
}

local function Listen(f, fn)
    hub.fns[f] = fn
    if hub.on then return end
    hub.on = true
    for event, handler in pairs(HUB) do CF.On(event, handler) end
end

local function StopListening(f)
    hub.fns[f] = nil
    if next(hub.fns) or not hub.on then return end
    for event, handler in pairs(HUB) do CF.Off(event, handler) end
    hub.on, hub.snap, hub.hiding, hub.quest = false, nil, nil, nil
end

-- What n of an item are worth: how = "VENDOR", "AUCTION" (else vendor) or "HIGHER". nil when nothing.
local function Worth(item, n, how)
    local vendor = Number(item.vendor) or 0
    local auction = how ~= "VENDOR" and not item.bound and CF.Items.Price(item.id) or nil
    local one = how == "AUCTION" and (auction or vendor) or math.max(vendor, auction or 0)
    return one > 0 and math.floor(one * n) or nil
end

local PRICES = { { "HIGHER", "The higher one" }, { "VENDOR", "Vendor" }, { "AUCTION", "Auction house" } }
local PRICE_TIP = "Auction prices come from a price addon such as Auctionator, before the auction house's cut. "
    .. "Without one, or for items that bind to you, it's the vendor's price."

local QUALITY = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic" }
local function QualityName(q) return _G["ITEM_QUALITY" .. q .. "_DESC"] or QUALITY[q] end
local LOWEST = {}
for q = 0, 4 do LOWEST[q + 1] = { q, QualityName(q) } end

local function QualityColor(q)
    local r, g, b
    if q then r, g, b = C_Item.GetItemQualityColor(q) end
    return r or 1, g or 1, b or 1
end

---------------------------------------------------------------------------
-- The feed on screen
---------------------------------------------------------------------------
local GAP, FADE_IN, FADE_OUT = 2, 0.15, 0.6
local GOLD, QUEST = { 1, 0.82, 0.25 }, { 1, 0.75, 0.1 }
local ICONS = {
    money = "Interface\\Icons\\INV_Misc_Coin_01", xp = "Interface\\Icons\\INV_Misc_Book_09",
    rep = "Interface\\Icons\\INV_Shirt_GuildTabard_01", quest = "Interface\\Icons\\INV_Misc_Note_01",
}

local feed
local screen, look                      -- the frame lines are in; the look they're drawn in
local lines, spare = {}, {}             -- lines on screen, newest first; rows to use again
local previewing = false

local function StyleRow(row)
    local h, style = feed:Opt("height"), feed:Opt("style")
    row:SetSize(feed:Opt("width"), h)
    if style == "BOX" then D.Paint(row, look)
    elseif style == "STRIPE" then W.Paint(row, 0, 0, 0, 0.45, 0, 0, 0, 0)
    else W.Paint(row, 0, 0, 0, 0, 0, 0, 0, 0) end
    row.stripe:SetShown(style == "STRIPE")
    row.stripe:SetWidth(3)
    local flags = style == "TEXT" and "OUTLINE" or nil
    D.SetFont(row.name, look, feed:Opt("size"), flags)
    D.SetFont(row.value, look, feed:Opt("small"), flags)
    row.icon:ClearAllPoints()
    row.icon:SetPoint("LEFT", style == "STRIPE" and 5 or 2, 0)
    row.name:SetPoint("LEFT", h + (style == "STRIPE" and 8 or 5), 0)
    local hover = feed:Opt("tooltip")
    row:EnableMouse(hover and true or false)
    if hover and row.SetMouseClickEnabled then row:SetMouseClickEnabled(not feed:Opt("through")) end
end

local function NewRow()
    local row = CreateFrame("Frame", nil, screen, "BackdropTemplate")
    row.icon = D.Icon(row)
    row.stripe = row:CreateTexture(nil, "ARTWORK")
    row.stripe:SetPoint("TOPLEFT")
    row.stripe:SetPoint("BOTTOMLEFT")
    row.value = W.Text(row, 12)
    row.value:SetPoint("RIGHT", -6, 0)
    row.value:SetJustifyH("RIGHT")
    row.name = W.Text(row, 12)
    row.name:SetPoint("RIGHT", row.value, "LEFT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row:SetScript("OnEnter", function(self)
        self.over = true
        local e = self.entry
        if not (e and e.link) then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetHyperlink(e.link)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self) self.over = nil; GameTooltip_Hide() end)
    row:SetScript("OnMouseUp", function(self, button)
        local e = self.entry
        if not e then return end
        if button == "RightButton" then e.ends = GetTime() - FADE_OUT
        elseif e.link and HandleModifiedItemClick then HandleModifiedItemClick(e.link) end
    end)
    StyleRow(row)
    return row
end

local function Release(i)
    local e = table.remove(lines, i)
    local row = e.row
    if row.over then row.over = nil; GameTooltip_Hide() end
    row.entry = nil
    row:Hide()
    spare[#spare + 1] = row
end

local function Clear()
    for i = #lines, 1, -1 do Release(i) end
    if screen then screen:Hide() end
end

-- Runs only while there's a line: the frame hides itself with the last one.
local function Step(_, elapsed)
    local now, up = GetTime(), feed:Opt("grow") == "UP"
    local step = feed:Opt("height") + GAP
    for i = #lines, 1, -1 do
        local e = lines[i]
        if e.row.over and now < e.ends then e.ends = math.max(e.ends, now + 1) end      -- not while you're reading it
        if now >= e.ends + FADE_OUT then Release(i) end
    end
    for i, e in ipairs(lines) do
        local want = (i - 1) * step
        if e.y ~= want then
            e.y = e.y and e.y + (want - e.y) * math.min(1, elapsed * 14) or want
            if math.abs(e.y - want) < 0.5 then e.y = want end
            e.row:ClearAllPoints()
            e.row:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT", 0, up and e.y or -e.y)
        end
        local alpha = math.min(1, (now - e.born) / FADE_IN)
        if now > e.ends then alpha = math.min(alpha, 1 - (now - e.ends) / FADE_OUT) end
        if alpha ~= e.alpha then e.alpha = alpha; e.row:SetAlpha(math.max(0, alpha)) end
    end
    if #lines == 0 then screen:Hide() end
end

local function Grey(s) return W.C("9a9a9a", s) end

local function OwnedNow(id)
    local how = feed:Opt("owned")
    if how == "NONE" then return nil end
    if how == "ALL" then
        return Number(CF.Items.Owned(id)) or Number(C_Item.GetItemCount(id, true, false, true, true))
    end
    return Number(C_Item.GetItemCount(id))
end

local function Draw(e)
    local row, value = e.row, {}
    local name = e.name
    if e.item then
        if e.n > 1 then name = feed:Opt("count") == "BEFORE" and e.n .. "x " .. name or name .. " x" .. e.n end
        local owned = e.owned or OwnedNow(e.item.id)
        if owned and owned > 0 then name = name .. " " .. Grey("(" .. owned .. ")") end
        local worth = feed:Opt("price") ~= "NONE" and Worth(e.item, e.n, feed:Opt("price"))
        if worth then value[1] = L.Money(worth) end
    elseif e.kind == "rep" then value[1] = "+" .. e.n
    else
        if e.xp and e.xp > 0 then value[1] = "+" .. e.xp .. " XP" end
        if e.copper and e.copper > 0 then value[#value + 1] = L.Money(e.copper) end
    end
    row.name:SetText(name)
    row.name:SetTextColor(e.color[1], e.color[2], e.color[3])
    row.value:SetText(table.concat(value, "  "))
    row.icon:SetIcon(e.icon)
    row.icon:Style(math.max(8, feed:Opt("height") - 4), e.border)
    row.stripe:SetColorTexture(e.border[1], e.border[2], e.border[3], 1)
end

-- Adds a line, or adds to the one that's up for the same thing.
local function Put(e)
    local now = GetTime()
    for _, old in ipairs(lines) do
        if old.key == e.key and now < old.ends then
            old.n = (old.n or 0) + (e.n or 0)
            old.xp = (old.xp or 0) + (e.xp or 0)
            old.copper = (old.copper or 0) + (e.copper or 0)
            old.ends = now + feed:Opt("seconds")
            return Draw(old)
        end
    end
    while #lines >= feed:Opt("lines") do Release(#lines) end
    e.row = table.remove(spare) or NewRow()
    e.row.entry = e
    e.born, e.ends = now, e.ends or now + feed:Opt("seconds")
    table.insert(lines, 1, e)
    e.alpha = 0
    e.row:SetAlpha(0)
    Draw(e)
    e.row:Show()
    screen:Show()
end

local function ItemLine(item, n)
    local border = item.quest and QUEST or { QualityColor(item.quality) }
    return { key = "item:" .. item.id, item = item, link = item.link, name = item.name, n = n, icon = item.icon,
        color = { QualityColor(item.quality) }, border = border }
end

local function Samples()
    local far = math.huge
    local function Item(id, name, quality, n, quest, icon, vendor)
        local e = ItemLine({ id = id, name = name, quality = quality, quest = quest, icon = icon, vendor = vendor, bound = true }, n)
        e.key, e.link, e.ends, e.owned = "sample" .. id, nil, far, feed:Opt("owned") ~= "NONE" and n + 7 or nil
        return e
    end
    return {
        { key = "samplemoney", kind = "money", name = "Money", copper = 1234, icon = ICONS.money, color = GOLD, border = GOLD, ends = far },
        Item(1, "Something to sell", 1, 3, false, "Interface\\Icons\\INV_Fabric_Linen_01", 55),
        Item(2, "Something for a quest", 1, 1, true, "Interface\\Icons\\INV_Misc_Note_02", 0),
        Item(3, "Something good", 3, 1, false, "Interface\\Icons\\INV_Sword_04", 9200),
    }
end

local function Place()
    screen:SetSize(feed:Opt("width"), feed:Opt("lines") * (feed:Opt("height") + GAP) - GAP)
    CF.Layout.Register("loot.feed", {
        frame = screen, label = "Loot feed", default = { "BOTTOMRIGHT", "BOTTOMRIGHT", -60, 260 }, place = true, fixedSize = true,
        edge = feed:Opt("grow") == "UP" and "BOTTOM" or "TOP",
        active = function() return feed.active end,
        preview = function(on)
            previewing = on and feed.active or false
            Clear()
            if previewing then for _, e in ipairs(Samples()) do Put(e) end end
        end,
    })
end

local function Restyle()
    if not screen then return end
    look = D.Look()
    for _, list in ipairs({ lines, spare }) do
        for _, x in ipairs(list) do StyleRow(x.row or x) end
    end
    for _, e in ipairs(lines) do e.y = nil; Draw(e) end
end

local function Heard(f, what)
    if previewing then return end
    if what.kind == "item" then
        if what.how == "quest" and not f:Opt("quests") or what.how == "other" and not f:Opt("other") then return end
        if not (f:Opt("items") or what.how == "quest") then return end
        if not what.quest and what.quality and what.quality < f:Opt("quality") then return end
        Put(ItemLine(what, what.n))
    elseif what.kind == "money" then
        if f:Opt("money") then
            Put({ key = "money", kind = "money", name = "Money", copper = what.copper, icon = ICONS.money, color = GOLD, border = GOLD })
        end
    elseif what.kind == "quest" then
        if f:Opt("quests") and what.xp + what.copper > 0 then
            Put({ key = "quest:" .. (what.title or ""), kind = "quest", name = what.title or "Quest reward", xp = what.xp, copper = what.copper,
                icon = ICONS.quest, color = QUEST, border = QUEST })
        end
    elseif what.kind == "rep" then
        if f:Opt("rep") then
            local c = { 0.45, 0.75, 1 }
            Put({ key = "rep:" .. what.name, kind = "rep", name = what.name, n = what.amount, icon = ICONS.rep, color = c, border = c })
        end
    elseif f:Opt("xp") then
        local c = { 0.7, 0.55, 1 }
        Put({ key = "xp", kind = "xp", name = "Experience", xp = what.amount, icon = ICONS.xp, color = c, border = c })
    end
end

---------------------------------------------------------------------------
-- Hiding the game's loot window
---------------------------------------------------------------------------
-- It's never closed or moved: closing it would stop the looting. Its parts are made
-- see-through while auto loot empties it, and come back if anything is left. The parts
-- rather than the window, because its own open and close animations set the window's.
local QUIET, LONGEST = 0.7, 4
local veil      -- [part] = its alpha before

local function Lift()
    if not veil then return end
    for part, alpha in pairs(veil) do part:SetAlpha(alpha) end
    veil = nil
end

local function Watch(f)
    local now, mine = GetTime(), f.window
    local wait = QUIET - (now - f.moved)
    if wait <= 0.01 or now - f.opened >= LONGEST then
        if LootFrame:IsShown() then Lift() end
        return
    end
    f:After(wait, function() if f.window == mine and veil and not f.closing then Watch(f) end end)
end

local function LootWindowOpened(f, auto)
    f.window, f.closing = (f.window or 0) + 1, nil
    if not f:Opt("hideWindow") or Plain(auto) ~= true or not (LootFrame and LootFrame.GetChildren) then return Lift() end
    if not veil then
        veil = {}
        for _, part in ipairs({ LootFrame:GetRegions() }) do veil[part] = part:GetAlpha() end
        for _, part in ipairs({ LootFrame:GetChildren() }) do veil[part] = part:GetAlpha() end
        for part in pairs(veil) do part:SetAlpha(0) end
    end
    f.opened, f.moved = GetTime(), GetTime()
    Watch(f)
end

local FULL = { "ERR_INV_FULL", "ERR_BAG_FULL", "ERR_ITEM_MAX_COUNT" }

---------------------------------------------------------------------------
-- Loot feed
---------------------------------------------------------------------------
feed = CF:NewFeature("loot", {
    key = "feed", label = "Loot feed", page = "feed",
    tip = "Lines on screen for what you receive. More of the same thing is added to the line that's up. Move it with /cf move.",
    options = {
        { key = "items", label = "Items you loot", default = true },
        { key = "money", label = "Money you loot", default = true },
        { key = "quests", label = "Quest rewards", default = true, tip = "Items, money and experience from quests you hand in." },
        { key = "other", label = "Items you buy, make or take from the mail", default = false },
        { key = "rep", label = "Reputation", default = true },
        { key = "xp", label = "Experience from kills", default = false },
        { key = "quality", label = "Lowest quality shown", kind = "choice", choices = LOWEST, default = 0, tip = "Quest items always show." },
        { key = "count", label = "Number", kind = "choice", choices = { { "BEFORE", "3x Name" }, { "AFTER", "Name x3" } }, default = "AFTER" },
        { key = "owned", label = "How many you have now", kind = "choice", default = "BAGS",
          choices = { { "NONE", "Don't show" }, { "BAGS", "In your bags" }, { "ALL", "Everywhere" } },
          tip = "Everywhere counts banks and your other characters when Stash is on, else your own bags and banks." },
        { key = "price", label = "Value", kind = "choice", default = "HIGHER", tip = PRICE_TIP,
          choices = { { "NONE", "Don't show" }, PRICES[1], PRICES[2], PRICES[3] } },
        { key = "lines", label = "Lines at most", kind = "stepper", min = 1, max = 20, default = 8 },
        { key = "seconds", label = "Seconds a line stays", kind = "stepper", min = 1, max = 60, default = 6 },
        { key = "grow", label = "New lines push the others", kind = "choice", choices = { { "UP", "Up" }, { "DOWN", "Down" } }, default = "UP" },
        { key = "style", label = "Style", kind = "choice", default = "BOX",
          choices = { { "BOX", "Box" }, { "STRIPE", "Colored edge" }, { "TEXT", "Text only" } } },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 600, step = 10, big = 50, default = 280 },
        { key = "height", label = "Line height", kind = "stepper", min = 14, max = 60, step = 1, big = 5, default = 26 },
        { key = "size", label = "Name text size", kind = "stepper", min = 8, max = 30, default = 13 },
        { key = "small", label = "Value text size", kind = "stepper", min = 8, max = 30, default = 11 },
        { key = "tooltip", label = "Item tooltip under the mouse", default = true },
        { key = "through", label = "Clicks go through the lines", default = true, when = function(f) return f:Opt("tooltip") end,
          tip = "Without this, Shift-click links the item in chat and right-click takes the line away." },
        { key = "hideWindow", label = "Hide the game's loot window", default = false,
          tip = "Only while auto loot empties it. It comes back when something is left in it, such as with full bags." },
    },
    events = {
        BAG_UPDATE_DELAYED = function(f)
            if #lines == 0 or f.counting then return end
            f.counting = true
            f:After(0.5, function()     -- after Stash has counted too
                f.counting = nil
                for _, e in ipairs(lines) do if e.item then Draw(e) end end
            end)
        end,
        LOOT_OPENED = LootWindowOpened,
        LOOT_SLOT_CLEARED = function(f) f.moved = GetTime() end,
        LOOT_CLOSED = function(f)
            if not veil then return end
            f.closing = true
            local mine = f.window
            f:After(0.4, function() if f.window == mine then Lift() end end)    -- once it has faded out
        end,
        LOOT_BIND_CONFIRM = function(f)
            if not veil then return end
            local mine = f.window
            -- Unless "Bind on pickup items" already answered it.
            f:After(0.1, function() if f.window == mine and CF.QoL.FindPopup("LOOT_BIND") then Lift() end end)
        end,
        OPEN_MASTER_LOOT_LIST = Lift,
        UI_ERROR_MESSAGE = function(_, _, msg)
            msg = veil and Plain(msg)
            if not msg then return end
            for _, name in ipairs(FULL) do if msg == _G[name] then return Lift() end end
        end,
    },
    Enable = function(f)
        if not screen then
            screen = CreateFrame("Frame", "ConvrgeForeverLootFeed", UIParent)
            screen:SetFrameStrata("MEDIUM")
            screen:Hide()
            screen:SetScript("OnUpdate", Step)
            W.OnSkinChanged(function() if feed.active then Restyle() end end)
        end
        f.counting, f.closing, f.window = nil, nil, nil
        Restyle()
        Place()
        Listen(f, Heard)
    end,
    Changed = function(f, option)
        if option == "hideWindow" and not f:Opt("hideWindow") then Lift() end
        while #lines > f:Opt("lines") do Release(#lines) end
        Restyle()
        Place()
    end,
    Disable = function(f)
        StopListening(f)
        previewing = false
        Clear()
        Lift()
    end,
})

---------------------------------------------------------------------------
-- Loot alert
---------------------------------------------------------------------------
local SOUNDS = { CHEST = "UI_EPICLOOT_TOAST", COIN = "LOOT_WINDOW_COIN_SOUND", BELL = "MAP_PING", LOUD = "RAID_WARNING" }

local function Alert(f, a, chat)
    a.sound = SOUNDKIT and SOUNDS[f:Opt("sound")] and SOUNDKIT[SOUNDS[f:Opt("sound")]] or nil
    if f:Opt("screen") then
        a.seconds = f:Opt("seconds")
        CF.Alerts.Show(a)
    elseif a.sound and GetTime() - (f.rang or -1) > 0.5 then
        f.rang = GetTime()
        PlaySound(a.sound, "Master")
    end
    if f:Opt("chat") then Say(chat) end
end

local alertOptions = {}
for q = 0, 4 do
    alertOptions[#alertOptions + 1] = { key = "q" .. q, label = QualityName(q) .. (q == 4 and " and better" or ""), default = q >= 3 }
end
for _, o in ipairs({
    { key = "coins", label = "Money you loot", default = false },
    { key = "least", label = "At least (silver)", kind = "stepper", min = 1, max = 100000, step = 1, big = 50, default = 100,
      when = function(f) return f:Opt("coins") end },
    { key = "screen", label = "Show it on screen", default = true, tip = "Where the other alerts are. Move them with /cf move." },
    { key = "seconds", label = "Seconds on screen", kind = "stepper", min = 1, max = 20, default = 5,
      when = function(f) return f:Opt("screen") end },
    { key = "sound", label = "Sound", kind = "choice", default = "CHEST",
      choices = { { "NONE", "None" }, { "CHEST", "Good loot" }, { "COIN", "Coins" }, { "BELL", "Ping" }, { "LOUD", "Loud" } } },
    { key = "chat", label = "Say it in chat", default = false, tip = "Only you see it." },
}) do alertOptions[#alertOptions + 1] = o end

CF:NewFeature("loot", {
    key = "alert", label = "Loot alert", page = "feed",
    tip = "Tells you when you loot, win or are given for a quest an item of the qualities you tick, or a lot of money at once.",
    options = alertOptions,
    Enable = function(f)
        Listen(f, function(_, what)
            if what.kind == "money" then
                if not f:Opt("coins") or what.copper < f:Opt("least") * 100 then return end
                Alert(f, { key = "loot:money", text = L.Money(what.copper), icon = ICONS.money, color = GOLD }, "you looted " .. L.Money(what.copper) .. ".")
            elseif what.kind == "item" and what.how ~= "other" and what.quality and f:Opt("q" .. math.min(4, what.quality)) then
                local count = what.n > 1 and " x" .. what.n or ""
                Alert(f, { key = "loot:" .. what.id, text = what.name .. count, icon = what.icon, color = { QualityColor(what.quality) } },
                    "you got " .. what.link .. count .. ".")
            end
        end)
    end,
    Disable = StopListening,
})

---------------------------------------------------------------------------
-- Gold per hour: the run
---------------------------------------------------------------------------
local BREAK = 5 * 60            -- a run goes on by itself after a break this short, such as a reload
local AWAY = 30 * 60            -- away from its farm zone this long, a run is over
local HISTORY, TOP = 300, 5     -- runs kept; best items kept with each

local farm, box, book           -- the feature, its small window, the window of runs
local S                         -- char.farm
local lastTick

local function Farm()
    local d = M.db.farm
    if type(d) ~= "table" then d = {}; M.db.farm = d end
    d.zones, d.history = d.zones or {}, d.history or {}
    return d
end

local function Zone()
    local z = GetRealZoneText and Plain(GetRealZoneText())
    return type(z) == "string" and z ~= "" and z or nil
end

local function Total(run) return (run.value or 0) + (run.money or 0) end
local function PerHour(run) return run.secs >= 60 and math.floor(Total(run) / run.secs * 3600) or nil end

local function Clock(secs)
    secs = math.floor(secs)
    if secs >= 3600 then return ("%d:%02d:%02d"):format(secs / 3600, secs / 60 % 60, secs % 60) end
    return ("%d:%02d"):format(secs / 60, secs % 60)
end

local function BestItems(run)
    local list = {}
    for id, e in pairs(run.items or {}) do if e[2] > 0 then list[#list + 1] = { id, e[1], e[2] } end end
    table.sort(list, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end return a[1] < b[1] end)
    for i = #list, TOP + 1, -1 do list[i] = nil end
    return list
end

local function UpdateBook() if book and book:IsShown() then book.Update() end end

-- Where most of a run was spent, for one that went through several zones.
local function MostlyIn(run)
    local best, most, n = run.zone, -1, 0
    for zone, secs in pairs(run.at or {}) do
        n = n + 1
        if secs > most then best, most = zone, secs end
    end
    return best and n > 1 and ("%s and %d more"):format(best, n - 1) or best
end

local function Start(hand)
    S = { start = time(), zone = Zone(), secs = 0, value = 0, money = 0, items = {}, at = {}, hand = hand or nil, left = time() }
    M.char.farm = S
end

-- Ends the run. With keep it goes to the history, unless there's nothing to tell.
local function Finish(keep)
    if S and keep and (S.secs >= 60 or Total(S) > 0) then
        local h = Farm().history
        table.insert(h, 1, { t = S.start, zone = MostlyIn(S), secs = math.floor(S.secs), value = S.value, money = S.money,
            char = CF.PlayerName() or nil, best = BestItems(S) })
        for i = #h, HISTORY + 1, -1 do h[i] = nil end
    end
    S, M.char.farm = nil, nil
    UpdateBook()
end

-- Starts, pauses and resumes by itself, the way it's set.
local function Judge(f)
    local zone, how = Zone(), f:Opt("start")
    if not zone then return end
    if how == "ALWAYS" then
        if not S then Start() elseif S.paused == "zone" then S.paused = nil end
    elseif how == "ZONES" then
        if Farm().zones[zone] then
            if S and not S.hand and S.farm ~= zone then Finish(true) end
            if not S then Start() end
            if S.paused == "zone" then S.paused = nil end
            if not S.hand then S.farm = zone end
        elseif S and not S.hand and not S.paused then
            S.paused, S.pausedAt = "zone", time()
        end
    end
    if S and not S.zone then S.zone = zone end
end

local function Rows(run, f, zone)
    local grey = { 0.65, 0.65, 0.65 }
    local list = {
        { label = zone or run and run.zone or "Gold per hour", value = run and (run.paused and "paused" or Clock(run.secs)) or "not started",
          text = run and not run.paused and { W.AccentForText() } or grey },
        { label = "Per hour", value = run and PerHour(run) and L.Money(PerHour(run)) or "-" },
        { label = "This run", value = run and L.Money(Total(run)) or "-" },
    }
    if run and run.paused then list[#list + 1] = { label = "Time", value = Clock(run.secs) } end
    if f:Opt("split") then
        list[#list + 1] = { label = "Items", value = run and L.Money(run.value) or "-", text = grey }
        list[#list + 1] = { label = "Coins", value = run and L.Money(run.money) or "-", text = grey }
    end
    return list
end

local OpenBook, Click

local function RunTip(tt, run)
    tt:AddDoubleLine("Items", L.Money(run.value or 0), 0.8, 0.8, 0.8, 1, 1, 1)
    tt:AddDoubleLine("Coins", L.Money(run.money or 0), 0.8, 0.8, 0.8, 1, 1, 1)
    local best = run.best or BestItems(run)
    if #best > 0 then
        tt:AddLine("Worth the most", 1, 0.82, 0.25)
        for _, b in ipairs(best) do
            tt:AddDoubleLine(W.ItemName(b[1]) .. (b[2] > 1 and " x" .. b[2] or ""), L.Money(b[3]), 1, 1, 1, 1, 1, 1)
        end
    end
end

local function Tip(tt)
    tt:SetText("Gold per hour", 1, 1, 1)
    if S then RunTip(tt, S) end
    if S and not PerHour(S) then tt:AddLine("The pace shows after a minute.", 0.8, 0.8, 0.8, true) end
    if S and S.paused == "zone" then tt:AddLine("Goes on when you're back in the farm zone.", 0.8, 0.8, 0.8, true) end
    tt:AddLine("Click to start or pause. Right-click for more.", 0.55, 0.55, 0.55, true)
end

local function Show(f)
    if not f.active then return end
    local running = S and not S.paused
    box:Show(running or not f:Opt("hide"))
    if not box.want then return end
    local list = Rows(S, f, Zone())
    for _, r in ipairs(list) do r.tip, r.click = Tip, Click end
    box:Fill(list)
end

local function Toggle(f)
    if not f.active then return Say("switch Gold per hour on first.") end
    local inFarm = f:Opt("start") == "ZONES" and Farm().zones[Zone() or ""]
    if not S then
        Start(true)
        if inFarm then S.hand, S.farm = nil, Zone() end
    elseif S.paused then
        S.paused = nil
        if not (inFarm and S.farm == Zone()) then S.hand = true end
    else
        S.paused, S.pausedAt = "user", time()
    end
    Show(f)
end

local function Reset(f, keep)
    Finish(keep)
    Judge(f)
    Show(f)
end

local function SetZone(zone, on)
    Farm().zones[zone] = on or nil
    if farm.active then Judge(farm); Show(farm) end
    UpdateBook()
end

local function AddZone()
    local zone = Zone()
    if not zone then return end
    if Farm().zones[zone] then return Say(zone .. " is already one of your farm zones.") end
    SetZone(zone, true)
    Say(zone .. " is now a farm zone." .. (farm:Opt("start") == "ZONES" and "" or " Set it to start in your farm zones to use the list."))
end

function Click(button)
    if button ~= "RightButton" then return Toggle(farm) end
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return OpenBook() end
    MenuUtil.CreateContextMenu(box.frame, function(_, root)
        root:CreateTitle("Gold per hour")
        root:CreateButton(not S and "Start" or S.paused and "Go on" or "Pause", function() Toggle(farm) end)
        if S then
            root:CreateButton("Save this run and start over", function() Reset(farm, true) end)
            root:CreateButton("Throw this run away", function() Reset(farm, false) end)
        end
        local zone = Zone()
        if zone then
            local listed = Farm().zones[zone]
            root:CreateButton(listed and "Take this zone off the list" or "Add this zone", function()
                if listed then SetZone(zone, false) else AddZone() end
            end)
        end
        root:CreateButton("Zones and history", function() OpenBook() end)
        root:CreateButton("Settings", function() CF.Open("loot", "feed") end)
    end)
end

local function Tick(f)
    local now = GetTime()
    local gone = lastTick and math.min(5, math.max(0, now - lastTick)) or 0     -- a loading screen isn't farming
    lastTick = now
    if S then
        S.left = time()
        if not S.paused then
            if not (f:Opt("skipAway") and UnitIsAFK and Plain(UnitIsAFK("player"))) then
                local zone = Zone()
                S.secs = S.secs + gone
                S.at = S.at or {}
                if zone then S.at[zone] = (S.at[zone] or 0) + gone end
            end
        elseif S.paused == "zone" and time() - (S.pausedAt or 0) > AWAY then
            Finish(true)
        end
    end
    Show(f)
end

local function Earned(f, what)
    if not S or S.paused then return end
    if what.kind == "money" then S.money = S.money + what.copper
    elseif what.kind == "quest" then
        if f:Opt("quests") then S.money = S.money + what.copper end
    elseif what.kind == "item" and what.how == "loot" and (what.quality or 0) >= f:Opt("quality") then
        local worth = Worth(what, what.n, f:Opt("price")) or 0
        local e = S.items[what.id] or { 0, 0 }
        S.items[what.id] = { e[1] + what.n, e[2] + worth }
        S.value = S.value + worth
    end
end

---------------------------------------------------------------------------
-- Gold per hour: farm zones and past runs
---------------------------------------------------------------------------
local ZONES = { { 150, flex = true } }
local RUNS = { { 95 }, { 120, flex = true }, { 110 }, { 60, "RIGHT" }, { 110, "RIGHT" }, { 110, "RIGHT" } }

local function MakeBook()
    local w = CreateFrame("Frame", "ConvrgeForeverFarmRuns", UIParent, "BackdropTemplate")
    w:SetSize(840, 420)
    w:SetPoint("CENTER")
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverFarmRuns")

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Gold Per Hour")
    local hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(hint, w, 14, 34, nil, 14)
    hint:SetText("Runs you finished, newest first. Click one to pick it, hover over it for what it was made of.")

    local zoneHead = W.ListHeader(w, ZONES, { "Farm zones" })
    zoneHead:SetPoint("TOPLEFT", 14, -60)
    zoneHead:SetWidth(190)
    w.zones = W.List(w, ZONES, 20, 14)
    w.zones:SetPoint("TOPLEFT", 14, -82)
    w.zones:SetPoint("BOTTOMLEFT", 14, 44)
    w.zones:SetWidth(190)
    local runHead = W.ListHeader(w, RUNS, { "When", "Zone", "Character", "Time", "Total", "Per hour" })
    runHead:SetPoint("TOPLEFT", 218, -60)
    runHead:SetPoint("TOPRIGHT", -14, -60)
    w.runs = W.List(w, RUNS, 20, 14)
    w.runs:SetPoint("TOPLEFT", 218, -82)
    w.runs:SetPoint("BOTTOMRIGHT", -14, 44)

    w.add = W.Button(w, "Add this zone", 105, 22, AddZone)
    w.add:SetPoint("BOTTOMLEFT", 14, 12)
    w.drop = W.Button(w, "Remove", 80, 22, function() if w.zone then SetZone(w.zone, false) end end)
    w.drop:SetPoint("LEFT", w.add, "RIGHT", 5, 0)
    w.delete = W.Button(w, "Delete this run", 120, 22, function()
        local h = Farm().history
        for i, run in ipairs(h) do if run == w.run then table.remove(h, i) break end end
        w.Update()
    end)
    w.delete:SetPoint("BOTTOMLEFT", 218, 12)
    w.clear = W.Button(w, "Delete all", 90, 22, function()
        if #Farm().history == 0 then return end
        W.Confirm(("Delete all %d runs?"):format(#Farm().history), "Delete", function() Farm().history = {}; w.Update() end)
    end)
    w.clear:SetPoint("LEFT", w.delete, "RIGHT", 6, 0)
    w.closing = W.Button(w, "Close", 90, 22, function() w:Hide() end)
    w.closing:SetPoint("BOTTOMRIGHT", -14, 12)

    function w.Update()
        local names, rows = {}, {}
        for zone in pairs(Farm().zones) do names[#names + 1] = zone end
        table.sort(names)
        if not (w.zone and Farm().zones[w.zone]) then w.zone = nil end
        for i, zone in ipairs(names) do
            rows[i] = { cols = { zone }, mark = zone == w.zone, onClick = function() w.zone = zone; w.Update() end }
        end
        w.zones:SetData(rows, "None yet.")

        rows = {}
        local found
        for i, run in ipairs(Farm().history) do
            if run == w.run then found = true end
            rows[i] = {
                cols = { date("%b %d, %H:%M", run.t), run.zone or "-", run.char or "-", Clock(run.secs), L.Money(Total(run)),
                    PerHour(run) and L.Money(PerHour(run)) or "-" },
                mark = run == w.run,
                onClick = function() w.run = run; w.Update() end,
                tip = function(tt)
                    tt:SetText(run.zone or "A run", 1, 1, 1)
                    tt:AddLine(date("%b %d %Y, %H:%M", run.t), 0.8, 0.8, 0.8)
                    RunTip(tt, run)
                end,
            }
        end
        if not found then w.run = nil end
        w.runs:SetData(rows, "No runs yet.")
        w.drop:SetAlpha(w.zone and 1 or 0.4)
        w.delete:SetAlpha(w.run and 1 or 0.4)
    end
    return w
end

function OpenBook()
    if not book then book = MakeBook() end
    L.farmWindow = book
    W.ApplySkin(book)
    book:Show()
    book.Update()
end

---------------------------------------------------------------------------
-- Gold per hour: the feature
---------------------------------------------------------------------------
local function Sample()
    return Rows({ zone = "A farm zone", secs = 1830, value = 41200, money = 9400 }, farm)
end

farm = CF:NewFeature("loot", {
    key = "farmRate", label = "Gold per hour", page = "feed",
    tip = "A stopwatch for farming, in a small box: what you loot, at vendor or auction prices, plus the coins. "
        .. "The Gold section is something else: it follows your real money, whatever it came from, and adds it up per day. "
        .. "Nothing here is written there.",
    options = {
        { key = "start", label = "Start", kind = "choice", default = "MANUAL",
          choices = { { "MANUAL", "When I click it" }, { "ZONES", "In my farm zones" }, { "ALWAYS", "Always" } } },
        { label = "Start or pause", kind = "button", click = Toggle },
        { label = "Add this zone", kind = "button", click = AddZone, tip = "Adds the zone you're in to your farm zones." },
        { label = "Zones and history", kind = "button", click = function() OpenBook() end },
        { key = "price", label = "Items are worth", kind = "choice", choices = PRICES, default = "HIGHER", tip = PRICE_TIP },
        { key = "quality", label = "Lowest quality counted", kind = "choice", choices = LOWEST, default = 0 },
        { key = "quests", label = "Count money from quests", default = false },
        { key = "skipAway", label = "Leave out time you're away", default = true, tip = "Time while you're marked as away doesn't count." },
        { key = "keep", label = "Go on after logging out", default = false,
          tip = "Without this, a run is saved to the history when you've been gone for more than 5 minutes." },
        { key = "split", label = "Show items and coins apart", default = false },
        { key = "hide", label = "Hide the box while nothing is counted", default = false },
        { key = "lock", label = "Lock its place", default = false },
        { key = "solid", label = "Faint background until the mouse is over it", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 400, step = 10, big = 50, default = 210 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 24, default = 12 },
    },
    events = {
        PLAYER_ENTERING_WORLD = function(f) Judge(f); Show(f) end,
        ZONE_CHANGED_NEW_AREA = function(f) Judge(f); Show(f) end,
        PLAYER_LOGOUT = function() if S then S.left = time() end end,
    },
    Enable = function(f)
        S = type(M.char.farm) == "table" and M.char.farm or nil
        if S and not f:Opt("keep") and time() - (S.left or 0) > BREAK then Finish(true) end
        if not box then
            box = CF.Progress.ListWindow(f, "loot.farm", {
                label = "Gold per hour", default = { "TOPLEFT", "TOPLEFT", 20, -320 }, sample = Sample,
            })
            f.window = box
        end
        lastTick = GetTime()
        Listen(f, Earned)
        f:Every(1, Tick)
        Judge(f)
        box:Style()
        Show(f)
    end,
    Changed = function(f, option)
        if option == "start" then Judge(f) end
        box:Style()
        Show(f)
    end,
    Disable = function(f)
        StopListening(f)
        if S then S.left = time() end
        box:Show(false)
    end,
})
