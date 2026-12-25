-- Gold module: tracks gold earned and spent, by source and by zone, per
-- session. Sessions are saved to a history so you can compare farming runs.
--
-- Every money change is tagged with what you were doing when it happened:
--   loot (mobs), chests (world objects), containers (lockboxes, clams...),
--   quests, vendor, repair, trade, auction (sales come by mail), mail,
--   travel (flight paths), other.
-- Item drops are also valued at their vendor price, per zone, so a zone
-- with lots of sellable loot ranks fairly against raw-gold zones.
--
-- Alongside sessions there's an account-wide daily ledger, so earnings can be
-- compared across days and characters:
--   db.days["YYYY-MM-DD"][charKey] = { inc = {[src]=copper}, exp = {[src]=copper},
--                                      active = sec, value = copper, money = balance }
--   db.chars[charKey] = { class, faction, money, seen }   last known balance of every character
-- charKey is "<full name>-<CF.Ruleset()>" (first name and surname, CF.PlayerName;
-- the ruleset's name, or "#<server ID>" when GetRealmName() is empty). Keys saved
-- by first name only, or as "Name-" back then, are moved at login. Characters saved before factions were
-- recorded get theirs from Stash's saved data, or when they next log in. Money is added to the ledger as it
-- changes; sessions from before the ledger existed are added once (s.inDays).

local _, CF = ...
local W = CF.W

local M = CF:NewModule("gold", {
    title = "Gold",
    description = "Movable gold tracker: session earnings, gold per hour, net gold per day across your characters, the gold your alts on this faction and ruleset hold, best farming zones and session history.",
    settings = { ["widget.pos"] = "point" },
    defaults = {
        widget = { show = true, locked = false, showZone = true, showTotal = true, totalScope = "side" },
        countItemValue = true,     -- include vendor value of looted items in per-hour numbers
        zoneScope = "session",
        zones = {},                -- all-time, account-wide: [zone] = { time, gold, value }
        history = {},              -- archived sessions, newest first
        maxHistory = 100,
        days = {},                 -- daily ledger, see the header
        chars = {},                -- [charKey] = { class, faction, money, seen }
        keepDays = 400,
        skipMail = true,           -- daily totals leave out gold mailed between characters
        filter = { char = "all", range = 30, view = "day", chart = "net" },
    },
    charDefaults = {
        -- session = { ... } current session for this character
    },
})

M.SOURCES = {
    { key = "loot",       label = "Mobs" },
    { key = "chests",     label = "Chests" },
    { key = "containers", label = "Lockboxes & containers" },
    { key = "quests",     label = "Quests" },
    { key = "vendor",     label = "Vendor" },
    { key = "repair",     label = "Repairs" },
    { key = "trade",      label = "Trades" },
    { key = "auction",    label = "Auction house" },
    { key = "mail",       label = "Mail" },
    { key = "travel",     label = "Flight paths" },
    { key = "other",      label = "Other" },
}
local FARM_SOURCES = { loot = true, chests = true, containers = true, quests = true }

local db, charDB
local lastMoney
local playerKey, playerClass, playerFaction
local IsUnknownKey   -- defined with the character helpers below

---------------------------------------------------------------------------
-- Formatting
---------------------------------------------------------------------------
local GOLD_C, SILVER_C, COPPER_C = "ffd700", "c7c7cf", "eda55f"

-- Compact text: 12g 34s / 5s 10c / 7c
function M.Money(c, signed)
    c = math.floor(c or 0)
    local sign = ""
    if c < 0 then sign = "-"; c = -c elseif signed and c > 0 then sign = "+" end
    local g, s, cp = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
    local t
    if g > 0 then
        t = BreakUpLargeNumbers and BreakUpLargeNumbers(g) or tostring(g)
        t = t .. "|cff" .. GOLD_C .. "g|r " .. s .. "|cff" .. SILVER_C .. "s|r"
    elseif s > 0 then
        t = s .. "|cff" .. SILVER_C .. "s|r " .. cp .. "|cff" .. COPPER_C .. "c|r"
    else
        t = cp .. "|cff" .. COPPER_C .. "c|r"
    end
    return sign .. t
end

-- With coin icons, for the widget
function M.Coins(c, signed)
    c = math.floor(c or 0)
    local sign = ""
    if c < 0 then sign = "-"; c = -c elseif signed and c > 0 then sign = "+" end
    local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    return sign .. (f and f(c) or M.Money(c))
end

function M.Duration(sec)
    sec = math.floor(sec or 0)
    local h, m = math.floor(sec / 3600), math.floor(sec / 60) % 60
    if h > 0 then return ("%dh %02dm"):format(h, m) end
    return ("%dm"):format(m)
end

-- Copper per hour, or nil if under a minute of data
function M.PerHour(copper, sec)
    if not sec or sec < 60 then return nil end
    return copper / sec * 3600
end

---------------------------------------------------------------------------
-- Sessions
---------------------------------------------------------------------------
local function NewSession()
    charDB.session = {
        start = time(), char = playerKey, class = playerClass,
        active = 0, income = {}, expense = {}, lootValue = 0, zones = {},
        inDays = playerKey and true or nil,   -- money goes to the daily ledger as it comes
    }
    return charDB.session
end

local function Session() return charDB.session or NewSession() end
M.Session = Session

function M.Net(s)
    local n = 0
    for _, v in pairs(s.income) do n = n + v end
    for _, v in pairs(s.expense) do n = n - v end
    return n
end

local function Meaningful(s)
    if s.active >= 60 or (s.lootValue or 0) > 0 then return true end
    for _ in pairs(s.income) do return true end
    for _ in pairs(s.expense) do return true end
    return false
end

local function Archive()
    local s = charDB.session
    if not s or not Meaningful(s) then return end
    s.stop = time()
    s.net = M.Net(s)
    table.insert(db.history, 1, s)
    while #db.history > (db.maxHistory or 100) do table.remove(db.history) end
end

function M.ResetSession()
    Archive()
    NewSession()
    lastMoney = GetMoney()
    CF.Print("session saved to history; new session started.", "Gold")
end

function M.ResetAll()
    db.history = {}
    db.zones = {}
    db.days = {}
    NewSession()
    lastMoney = GetMoney()
    CF.Print("all gold history cleared.", "Gold")
end

local function ZoneEntry(t, zone)
    local z = t[zone]
    if not z then z = { time = 0, gold = 0, value = 0 }; t[zone] = z end
    return z
end

local function CurrentZoneName()
    local z = GetRealZoneText()
    return (z and z ~= "") and z or "Unknown"
end
M.CurrentZoneName = CurrentZoneName

---------------------------------------------------------------------------
-- Daily ledger
---------------------------------------------------------------------------
function M.DayKey(t) return date("%Y-%m-%d", t or time()) end

-- Noon of the day d days before today: stepping by 86400 from noon never
-- skips or repeats a date over a daylight saving change.
function M.DayNoon(daysAgo)
    local t = date("*t")
    t.hour, t.min, t.sec = 12, 0, 0
    return time(t) - (daysAgo or 0) * 86400
end

local function DayEntry(charKey, t)
    local key = M.DayKey(t)
    local day = db.days[key]
    if not day then day = {}; db.days[key] = day end
    local e = day[charKey]
    if not e then e = { inc = {}, exp = {}, active = 0, value = 0 }; day[charKey] = e end
    return e
end

-- Today's entry for this character, or nil until the name is known.
local function Today()
    return playerKey and DayEntry(playerKey) or nil
end

local function AddSessionToDays(s)
    if s.inDays or IsUnknownKey(s.char) or not s.start then return end
    local e = DayEntry(s.char, s.start)
    for src, v in pairs(s.income or {}) do e.inc[src] = (e.inc[src] or 0) + v end
    for src, v in pairs(s.expense or {}) do e.exp[src] = (e.exp[src] or 0) + v end
    e.active = e.active + (s.active or 0)
    e.value = e.value + (s.lootValue or 0)
    if s.class and not (db.chars[s.char]) then db.chars[s.char] = { class = s.class } end
    s.inDays = true
end

local function Prune()
    local oldest = M.DayKey(M.DayNoon(db.keepDays or 400))
    for key in pairs(db.days) do
        if key < oldest then db.days[key] = nil end
    end
end

local function UpdateBalance()
    if not playerKey then return end
    local money = GetMoney()
    local c = db.chars[playerKey]
    if not c then c = {}; db.chars[playerKey] = c end
    c.class, c.money, c.seen = playerClass, money, time()
    if playerFaction then c.faction = playerFaction end
    Today().money = money
end

-- "Alliance"/"Horde", or nil while unknown (UnitFactionGroup can be empty early on).
local function ReadFaction()
    local f = UnitFactionGroup("player")
    if f == "Alliance" or f == "Horde" then return f end
end

-- Characters saved before factions were recorded: Stash knows the faction of
-- every character it has seen (its realms[realm][faction][name]).
local function FillFactions()
    local stash = CF.db and CF.db.stash
    local realms = stash and stash.realms
    if type(realms) ~= "table" then return end
    for key, c in pairs(db.chars) do
        if not c.faction then
            local factions = realms[M.CharRealm(key)]
            if type(factions) == "table" then
                for faction, chars in pairs(factions) do
                    if (faction == "Alliance" or faction == "Horde") and type(chars) == "table"
                        and chars[M.CharName(key)] then
                        c.faction = faction
                        break
                    end
                end
            end
        end
    end
end

-- Runs once the character's name is known: older sessions go into the ledger.
local function StartLedger()
    for _, s in ipairs(db.history) do AddSessionToDays(s) end
    if charDB.session then AddSessionToDays(charDB.session) end
    Prune()
    FillFactions()
    UpdateBalance()
end

---------------------------------------------------------------------------
-- Source context: what were you doing when the money changed?
-- "base" comes from open windows (vendor, mailbox, AH...); "override" is a
-- short-lived tag from a specific action (taking mail money, a quest reward).
---------------------------------------------------------------------------
local base, baseUntil = nil, 0
local override, overrideUntil = nil, 0

local function OpenBase(kind) base, baseUntil = kind, math.huge end
local function CloseBase(kind, grace)
    if base == kind then baseUntil = GetTime() + (grace or 2) end
end
local function Override(kind, secs) override, overrideUntil = kind, GetTime() + (secs or 2) end

local function CurrentSource()
    local now = GetTime()
    if override and now <= overrideUntil then return override end
    if base and now <= baseUntil then return base end
    return "other"
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local function OnMoney()
    local now = GetMoney()
    if not lastMoney then lastMoney = now return end
    local delta = now - lastMoney
    lastMoney = now
    if delta == 0 then return end

    local s = Session()
    local src = CurrentSource()
    local day = Today()
    if day then
        if delta > 0 then day.inc[src] = (day.inc[src] or 0) + delta
        else day.exp[src] = (day.exp[src] or 0) - delta end
    end
    UpdateBalance()
    if delta > 0 then
        s.income[src] = (s.income[src] or 0) + delta
        if FARM_SOURCES[src] then
            local zone = CurrentZoneName()
            ZoneEntry(s.zones, zone).gold = ZoneEntry(s.zones, zone).gold + delta
            ZoneEntry(db.zones, zone).gold = ZoneEntry(db.zones, zone).gold + delta
        end
    else
        s.expense[src] = (s.expense[src] or 0) - delta
    end
    if M.UpdateWidget then M.UpdateWidget() end
end

local function GuidKind(guid)
    local kind = guid and strsplit("-", guid)
    if kind == "GameObject" then return "chests" end
    if kind == "Item" then return "containers" end
    return "loot"
end

local function OnLootOpened()
    -- Where is the loot from? Use the first slot's source.
    local kind = "loot"
    if IsFishingLoot and IsFishingLoot() then
        kind = "loot"
    elseif GetLootSourceInfo and GetNumLootItems() > 0 then
        kind = GuidKind((GetLootSourceInfo(1)))
    end
    OpenBase(kind)

    -- Vendor value of item drops, per zone
    local value = 0
    for i = 1, GetNumLootItems() do
        local link = GetLootSlotLink(i)
        if link then
            local _, _, qty = GetLootSlotInfo(i)
            local price = select(11, C_Item.GetItemInfo(link))
            if price and price > 0 then value = value + price * (qty or 1) end
        end
    end
    if value > 0 then
        local s = Session()
        local zone = CurrentZoneName()
        s.lootValue = (s.lootValue or 0) + value
        local day = Today()
        if day then day.value = day.value + value end
        ZoneEntry(s.zones, zone).value = ZoneEntry(s.zones, zone).value + value
        ZoneEntry(db.zones, zone).value = ZoneEntry(db.zones, zone).value + value
    end
end

-- UnitIsAFK can return a secret boolean (in combat or restricted content), and
-- testing a secret in an `if` raises an error. Secret means "can't tell": not AFK.
local function IsAFK()
    local afk = UnitIsAFK("player")
    if issecretvalue and issecretvalue(afk) then return false end
    return afk
end

-- One second of play: counts toward session and zone time unless AFK.
local function Tick()
    if IsAFK() then return end
    local s = Session()
    s.active = s.active + 1
    local day = Today()
    if day then day.active = day.active + 1 end
    local zone = CurrentZoneName()
    ZoneEntry(s.zones, zone).time = ZoneEntry(s.zones, zone).time + 1
    ZoneEntry(db.zones, zone).time = ZoneEntry(db.zones, zone).time + 1
end

local function HookMail()
    local function tagMail(index)
        local invoiceType = GetInboxInvoiceInfo and GetInboxInvoiceInfo(index)
        Override((invoiceType == "seller") and "auction" or "mail", 3)
    end
    if TakeInboxMoney then hooksecurefunc("TakeInboxMoney", tagMail) end
    if AutoLootMailItem then hooksecurefunc("AutoLootMailItem", tagMail) end
    if RepairAllItems then hooksecurefunc("RepairAllItems", function() Override("repair", 3) end) end
end

-- WoW Forever reports the player's name as UNKNOWNOBJECT ("Unknown") early in
-- loading, sometimes still at PLAYER_LOGIN, which tagged sessions as
-- "Unknown-<ruleset>". Wait for the real name before setting playerKey.
local function IsUnknownName(n)
    return not n or n == "" or n == UNKNOWNOBJECT or n == "Unknown"
end

IsUnknownKey = function(k)
    return not k or IsUnknownName(k:match("^[^-]*"))
end

-- Moves everything saved under charKey `from` to `to`: balance, daily ledger,
-- archived sessions and the filter. Days both have are added together.
local function MoveCharKey(from, to)
    if from == to then return end
    if db.chars[from] then
        if not db.chars[to] then db.chars[to] = db.chars[from] end
        db.chars[from] = nil
    end
    for _, day in pairs(db.days) do
        local e = day[from]
        if e then
            local d = day[to]
            if not d then
                day[to] = e
            else
                for src, v in pairs(e.inc or {}) do d.inc[src] = (d.inc[src] or 0) + v end
                for src, v in pairs(e.exp or {}) do d.exp[src] = (d.exp[src] or 0) + v end
                d.active = (d.active or 0) + (e.active or 0)
                d.value = (d.value or 0) + (e.value or 0)
                d.money = d.money or e.money
            end
            day[from] = nil
        end
    end
    for _, s in ipairs(db.history) do
        if s.char == from then s.char = to end
    end
    if charDB.session and charDB.session.char == from then charDB.session.char = to end
    if db.filter.char == from then db.filter.char = to end
end

-- Older keys: "First-<ruleset>" (before surnames were used; two characters with
-- the same first name shared it) and "First-" (saved while GetRealmName() was "").
-- One is this character's if the class and faction saved with it match. When
-- both shared one key, its past days all go to whichever logs in first.
local function AdoptOldKeys(ruleset, first)
    for _, old in ipairs({ CF.KeyName(first) .. "-" .. ruleset, CF.KeyName(first) .. "-" }) do
        if old ~= playerKey then
            local c = db.chars[old]
            local mine
            if c then
                mine = not (c.class and c.class ~= playerClass)
                    and not (c.faction and playerFaction and c.faction ~= playerFaction)
            else
                for _, day in pairs(db.days) do
                    if day[old] then mine = true; break end
                end
            end
            if mine then MoveCharKey(old, playerKey) end
        end
    end
end

-- Sets playerKey once the name and ruleset are known and fills in the current
-- session if it was started before then; returns true when done.
local function RegisterCharacter()
    if playerKey then return true end
    local name, first = CF.PlayerName()
    if not name then return false end
    local ruleset = CF.Ruleset()
    if not ruleset then return false end
    playerKey = CF.KeyName(name) .. "-" .. ruleset
    playerClass = playerClass or select(2, UnitClass("player"))
    AdoptOldKeys(ruleset, first)
    local s = charDB.session
    if s and IsUnknownKey(s.char) then
        s.char = playerKey
        s.class = s.class or playerClass
    end
    StartLedger()
    return true
end

function M:OnLogin()
    db, charDB = self.db, self.char
    playerClass = select(2, UnitClass("player"))
    playerFaction = ReadFaction()
    RegisterCharacter()
    lastMoney = GetMoney()

    HookMail()
    if M.CreateWidget then M.CreateWidget() end

    local opens = {
        MERCHANT_SHOW = "vendor", MAIL_SHOW = "mail", TRADE_SHOW = "trade",
        AUCTION_HOUSE_SHOW = "auction", TAXIMAP_OPENED = "travel", QUEST_COMPLETE = "quests",
    }
    local closes = {
        MERCHANT_CLOSED = { "vendor", 2 }, MAIL_CLOSED = { "mail", 3 }, TRADE_CLOSED = { "trade", 4 },
        AUCTION_HOUSE_CLOSED = { "auction", 2 }, TAXIMAP_CLOSED = { "travel", 3 }, QUEST_FINISHED = { "quests", 2 },
        LOOT_CLOSED = false,   -- handled below (closes whichever loot kind is open)
    }

    local f = CreateFrame("Frame")
    for e in pairs(opens) do f:RegisterEvent(e) end
    for e in pairs(closes) do f:RegisterEvent(e) end
    for _, e in ipairs({ "PLAYER_MONEY", "PLAYER_ENTERING_WORLD", "LOOT_OPENED", "QUEST_TURNED_IN",
                         "ZONE_CHANGED_NEW_AREA" }) do
        f:RegisterEvent(e)
    end
    if not playerKey then f:RegisterUnitEvent("UNIT_NAME_UPDATE", "player") end
    f:SetScript("OnEvent", function(_, event, ...)
        if event == "PLAYER_MONEY" then
            OnMoney()
        elseif opens[event] then
            OpenBase(opens[event])
        elseif event == "LOOT_CLOSED" then
            if base == "loot" or base == "chests" or base == "containers" then baseUntil = GetTime() + 1 end
        elseif closes[event] then
            CloseBase(closes[event][1], closes[event][2])
        elseif event == "LOOT_OPENED" then
            OnLootOpened()
        elseif event == "QUEST_TURNED_IN" then
            Override("quests", 2)
        elseif event == "UNIT_NAME_UPDATE" then
            if RegisterCharacter() then f:UnregisterEvent("UNIT_NAME_UPDATE") end
        elseif event == "PLAYER_ENTERING_WORLD" then
            if RegisterCharacter() then f:UnregisterEvent("UNIT_NAME_UPDATE") end
            playerFaction = ReadFaction() or playerFaction
            local isInitialLogin = ...
            if isInitialLogin then
                Archive()        -- last time's session goes to history
                NewSession()
            end
            lastMoney = GetMoney()
            UpdateBalance()
            if M.UpdateWidget then M.UpdateWidget() end
        elseif event == "ZONE_CHANGED_NEW_AREA" then
            if M.UpdateWidget then M.UpdateWidget() end
        end
    end)

    C_Timer.NewTicker(1, function()
        Tick()
        if M.UpdateWidget then M.UpdateWidget() end
    end)

    SLASH_CFGOLD1 = "/gold"
    SlashCmdList.CFGOLD = function(msg) M:slash(msg) end
end

function M:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "reset" then
        M.ResetSession()
    elseif msg == "show" or msg == "hide" then
        db.widget.show = (msg == "show")
        M.UpdateWidget()
    else
        CF.Open("gold")
    end
end

function M.DB() return db end
function M.PlayerKey() return playerKey end
-- Faction and ruleset of the logged-in character (faction nil while unknown).
function M.PlayerSide() return playerFaction, CF.Ruleset() end

---------------------------------------------------------------------------
-- Ledger queries (for the Daily page and the widget tooltip)
-- sel is a character filter: "all", "realm:<ruleset>", "side:<faction>:<ruleset>" or a charKey.
---------------------------------------------------------------------------
function M.CharName(key) return (key or "?"):match("^[^-]+") or key or "?" end
function M.CharRealm(key) return (key or ""):match("^[^-]+%-(.+)$") or "" end

function M.CharMatches(key, sel)
    if not sel or sel == "all" then return true end
    local realm = sel:match("^realm:(.+)$")
    if realm then return M.CharRealm(key) == realm end
    local faction, sideRealm = sel:match("^side:(%a+):(.+)$")
    if faction then
        local c = db.chars[key]
        return M.CharRealm(key) == sideRealm and c ~= nil and c.faction == faction
    end
    return key == sel
end

function M.NewTotals()
    return { inc = {}, exp = {}, earned = 0, spent = 0, net = 0, active = 0, value = 0, byChar = {}, any = false }
end

-- Adds one ledger entry to a totals table. Mail is left out when skipMail is on,
-- so gold sent between your own characters doesn't count as earned or spent.
function M.AddEntry(t, e, charKey)
    local skip = db.skipMail
    local net = 0
    for src, v in pairs(e.inc or {}) do
        if not (skip and src == "mail") then
            t.inc[src] = (t.inc[src] or 0) + v
            t.earned = t.earned + v
            net = net + v
        end
    end
    for src, v in pairs(e.exp or {}) do
        if not (skip and src == "mail") then
            t.exp[src] = (t.exp[src] or 0) + v
            t.spent = t.spent + v
            net = net - v
        end
    end
    t.net = t.net + net
    t.active = t.active + (e.active or 0)
    t.value = t.value + (e.value or 0)
    local c = t.byChar[charKey]
    if not c then c = { net = 0, active = 0 }; t.byChar[charKey] = c end
    c.net = c.net + net
    c.active = c.active + (e.active or 0)
    t.any = true
end

-- Totals for one day ("YYYY-MM-DD") over the characters sel matches.
function M.DayTotals(key, sel, into)
    local t = into or M.NewTotals()
    for charKey, e in pairs(db.days[key] or {}) do
        if M.CharMatches(charKey, sel) then M.AddEntry(t, e, charKey) end
    end
    return t
end

-- Day keys of the range, oldest first. range is a number of days, or 0 for
-- everything since the first recorded day.
function M.RangeDays(range)
    local n = range
    if not n or n <= 0 then
        local first
        for key in pairs(db.days) do if not first or key < first then first = key end end
        n = 1
        if first then
            while M.DayKey(M.DayNoon(n)) >= first and n < (db.keepDays or 400) + 1 do n = n + 1 end
        end
    end
    local keys = {}
    for i = n - 1, 0, -1 do keys[#keys + 1] = M.DayKey(M.DayNoon(i)) end
    return keys
end

function M.IsGroupSel(sel)
    return sel == "all" or sel:match("^realm:") ~= nil or sel:match("^side:") ~= nil
end

-- Every known character: { key, class, faction, money, seen }, richest first.
function M.Characters()
    local list = {}
    for key, c in pairs(db.chars) do
        if not IsUnknownKey(key) then
            list[#list + 1] = { key = key, class = c.class, faction = c.faction, money = c.money, seen = c.seen }
        end
    end
    table.sort(list, function(a, b)
        if (a.money or -1) ~= (b.money or -1) then return (a.money or -1) > (b.money or -1) end
        return a.key < b.key
    end)
    return list
end

-- Drops a character (a deleted alt) from the list and the gold total. Its past
-- days stay in the totals: that gold was really made. It comes back if it logs in.
function M.ForgetCharacter(key)
    db.chars[key] = nil
    if db.filter.char == key then db.filter.char = "all" end
end

-- Gold held by the characters sel matches: total, and their entries richest first.
function M.Wealth(sel)
    local total, list = 0, {}
    for _, c in ipairs(M.Characters()) do
        if M.CharMatches(c.key, sel) then
            total = total + (c.money or 0)
            list[#list + 1] = c
        end
    end
    return total, list
end

-- Filter for the logged-in character's faction and ruleset (nil while the faction is unknown).
function M.SideSel()
    local faction, realm = M.PlayerSide()
    if faction and realm then return "side:" .. faction .. ":" .. realm end
end

-- Filter for the widget's total line: "side" (faction and ruleset), "realm" or "all".
-- nil while the faction isn't known yet and the scope needs it.
function M.WidgetSel()
    local scope = db.widget.totalScope or "side"
    if scope == "all" then return "all" end
    if scope == "realm" then
        local r = CF.Ruleset()
        return r and ("realm:" .. r) or nil
    end
    return M.SideSel()
end

-- Total gold held at the end of each day in keys (oldest first) by the characters
-- sel matches: { { total, chars = { { key, money, est } } }, ... }. A character's
-- balance carries forward from the last day it was seen; before its first saved
-- balance, that first balance is used and marked est (an estimate).
function M.WealthSeries(keys, sel)
    local dayKeys = {}
    for key in pairs(db.days) do dayKeys[#dayKeys + 1] = key end
    table.sort(dayKeys)
    local out = {}
    for i = 1, #keys do out[i] = { total = 0, chars = {} } end
    for _, c in ipairs(M.Characters()) do
        if M.CharMatches(c.key, sel) then
            local bal = {}
            for _, dk in ipairs(dayKeys) do
                local e = db.days[dk][c.key]
                if e and e.money then bal[#bal + 1] = { dk, e.money } end
            end
            if #bal == 0 and c.money then bal[1] = { M.DayKey(c.seen), c.money } end
            if #bal > 0 then
                local j = 0
                for i, key in ipairs(keys) do
                    while j < #bal and bal[j + 1][1] <= key do j = j + 1 end
                    local money, est = (j > 0) and bal[j][2] or bal[1][2], (j == 0)
                    out[i].total = out[i].total + money
                    out[i].chars[#out[i].chars + 1] = { key = c.key, money = money, est = est }
                end
            end
        end
    end
    return out
end
