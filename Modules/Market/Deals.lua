-- The Market: a watch list, a look-out for cheap auctions, and gear better than what you wear.
-- All three only ever find things: buying is a click of the player's, in A.Buying's window.
--
--   A.Watch.On(), .Has(key), .Add(key, max), .Remove(key)
--   A.Watch.All()        { { key, max = copper or nil, price, quantity, t }, ... } by name; price as last seen
--   A.Watch.Check(fn)    asks for all of them now; fn(how many are at or under your price)
--
-- Saved in db.watch[key] = { max, name }.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local W, Plain = CF.W, CF.Plain
local B = A.Buying
local floor, max, min = math.floor, math.max, math.min

local watch, sniper, upgrades      -- the features

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Coins(copper) return CF.Loot.Money(copper) end
local function Name(key) return W.ItemName(A.ItemID(key)) end
local function Icon(key) return Plain(C_Item.GetItemIconByID(A.ItemID(key))) or 134400 end

---------------------------------------------------------------------------
-- The watch list
---------------------------------------------------------------------------
local Watch = {}
A.Watch = Watch
local seen = {}             -- [key] = { price, quantity, t }: what the last check found; false: none on sale
local checking, told
local watchPage, watchPick
local WatchDraw

local function List()
    M.db.watch = M.db.watch or {}
    return M.db.watch
end
function Watch.On() return watch.active and true or false end
function Watch.Has(key) return List()[A.Key(key)] ~= nil end

function Watch.Add(key, most)
    key = A.Key(key)
    if not key then return false end
    local e = List()[key] or {}
    List()[key] = e
    e.max = most or e.max
    e.name = Plain(C_Item.GetItemNameByID(A.ItemID(key))) or e.name
    WatchDraw()
    return true
end
function Watch.Remove(key)
    key = A.Key(key)
    List()[key], seen[key] = nil, nil
    if watchPick == key then watchPick = nil end
    WatchDraw()
end

function Watch.All()
    local out = {}
    for key, e in pairs(List()) do
        local s = seen[key]
        local price, t = A.Price(key)
        out[#out + 1] = { key = key, max = e.max, name = Plain(C_Item.GetItemNameByID(A.ItemID(key))) or e.name or tostring(key),
            price = s and s.price or s == nil and price or nil, quantity = s and s.quantity, t = s and s.t or t, gone = s == false }
    end
    table.sort(out, function(a, b) if a.name ~= b.name then return a.name < b.name end return tostring(a.key) < tostring(b.key) end)
    return out
end

local function Hit(x) return x.max and x.price and not x.gone and x.price <= x.max end

-- Says once what's at or under your price, and again only when it got cheaper.
local function Tell()
    local new, n, first = {}, 0, nil
    for _, x in ipairs(Watch.All()) do
        if Hit(x) and x.quantity then
            n = n + 1
            if not told[x.key] or x.price < told[x.key] then new[#new + 1] = x end
            told[x.key] = x.price
        else told[x.key] = nil end
    end
    first = new[1]
    if first then
        local text = ("%s for %s"):format(first.name, Coins(first.price))
        if #new > 1 then text = text .. (" and %d more you watch"):format(#new - 1) end
        CF.Alerts.Show({ key = "market.watch", text = text, icon = Icon(first.key), color = { 0.4, 0.87, 0.4 }, seconds = 6,
            sound = watch:Opt("sound") and SOUNDKIT.AUCTION_WINDOW_OPEN or nil })
    end
    return n
end

local function Took(found, keys)
    for _, key in ipairs(keys) do
        local f = found[key]
        seen[key] = f and { price = f.price, quantity = f.quantity, t = time() } or false
    end
end
local function Keys()
    local keys = {}
    for key in pairs(List()) do keys[#keys + 1] = key end
    return keys
end

function Watch.Check(fn)
    if checking or not A.Open() then return false end
    local keys = Keys()
    if #keys == 0 then return false end
    told = told or {}
    checking = A.AskMany(keys, function(found)
        checking = nil
        Took(found, keys)
        local n = watch.active and Tell() or 0
        if fn then fn(n) end
        WatchDraw()
    end, function() checking = nil; WatchDraw() end)
    WatchDraw()
    return true
end

function WatchDraw()
    local p = watchPage
    if p and p:IsVisible() then
        local rows, pick = {}, nil
        for _, x in ipairs(Watch.All()) do
            if x.key == watchPick then pick = x end
            local hit = Hit(x)
            rows[#rows + 1] = {
                cols = { Name(x.key), x.gone and "none on sale" or x.price and Coins(x.price) or "no price", x.max and Coins(x.max) or "-", x.quantity and tostring(x.quantity) or "" },
                icon = Icon(x.key), dim = x.gone, value = x.gone and "none on sale" or x.price and Coins(x.price) .. " each" or W.C(W.GREY, "no price"), below = x.quantity and x.quantity .. " on sale" or x.t and "seen " .. A.Age(x.t) .. " ago" or "",
                sub = x.max and "Your price: " .. Coins(x.max) .. " or less" or "Click to set your price", tag = hit and { "At your price", 0.45, 0.85, 0.45 } or nil, mark = x.key == watchPick,
                tip = function(tt)
                    tt:SetItemByID(A.ItemID(x.key))
                    if x.t then tt:AddLine(("Price seen %s ago"):format(A.Age(x.t)), 0.7, 0.7, 0.7) end
                    local usual = A.Average(x.key)
                    if usual then tt:AddLine(("Usual price %s each"):format(Coins(usual)), 0.7, 0.7, 0.7) end
                end,
                onClick = function() watchPick = x.key; WatchDraw() end,
            }
        end
        p.list:SetData(rows, "Nothing watched yet. Add an item above, or hold Ctrl+Alt and click one anywhere.")
        p.check.text:SetText(checking and "..." or "Check now")
        p.check:SetAlpha(A.Open() and 1 or 0.5)
        p.edit:SetShown(pick ~= nil)
        if pick then
            p.name:SetText(Name(pick.key))
            if not p.most:HasFocus() and p.shown ~= pick.key then
                p.shown = pick.key
                p.filling = true
                p.most:SetText(pick.max and B.Coins(pick.max) or "")
                p.filling = nil
            end
        else p.shown = nil end
    end
end

-- Our small window: the tab stays, and with it what it's doing.
local function Small(key, n, most)
    local ok, why = B.Look(key, n, most)
    if not ok then CF.Print(why, M.title) end
end
-- The Buy tab when it's on, else the small window.
local function Shop(key, n, most)
    if not B.Show(key, n, most) then Small(key, n, most) end
end

local function AddTyped(text)
    B.Find(text, function(key, name)
        if key then
            Watch.Add(key)
            watchPick = key
            watchPage.box:SetText("")
        end
        watchPage.found:SetText(key and "" or name)
        WatchDraw()
    end)
end

A.Tab({ key = "watch", label = "Watch list", order = 11, group = "buy", when = function() return watch.active end,
    build = function(p)
        watchPage = p
        p.box = W.EditBox(p, 200, "Add an item: name, ID or link")
        p.box:ClearAllPoints()
        p.box:SetPoint("TOPLEFT")
        p.box:SetPoint("TOPRIGHT", -142, 0)
        B.ItemBox(p.box, AddTyped)
        p.add = W.Button(p, "Add", 50, 24, function() p.box:ClearFocus(); AddTyped(p.box:GetText()) end)
        p.add:SetPoint("TOPRIGHT", -86, 0)
        p.check = W.Button(p, "Check now", 80, 24, function() Watch.Check() end)
        p.check:SetPoint("TOPRIGHT")
        p.found = W.Text(p, 11, 1, 0.8, 0.2)
        p.found:SetPoint("TOPLEFT", 0, -28)
        p.found:SetPoint("TOPRIGHT", 0, -28)
        p.list = W.Rows(p, 40, 6)
        p.list:SetPoint("TOPLEFT", 0, -44)
        p.list:SetPoint("BOTTOMRIGHT", 0, 62)
        local e = CreateFrame("Frame", nil, p)
        p.edit = e
        e:SetHeight(54)
        e:SetPoint("BOTTOMLEFT")
        e:SetPoint("BOTTOMRIGHT")
        p.name = W.Text(e, 12, 1, 1, 1)
        p.name:SetPoint("TOPLEFT")
        p.name:SetPoint("TOPRIGHT")
        local l = W.Text(e, 12)
        l:SetText("Tell me at")
        l:SetPoint("BOTTOMLEFT", 0, 6)
        p.most = W.MoneyBox(e, function(text)
            local w = watchPick and List()[watchPick]
            if p.filling or not w then return end
            w.max = B.Parse(text)
            WatchDraw()
        end)
        p.most:SetPoint("LEFT", l, "RIGHT", 6, 0)
        for _, b in ipairs(p.most.boxes) do W.Tooltip(b, "This price or less, for one. Leave it empty to only see its price here.") end
        p.buy = W.Button(e, "Buy", 54, 24, function()
            local w = watchPick and List()[watchPick]
            if w then Shop(watchPick, 1, w.max) end
        end)
        p.buy:SetPoint("BOTTOMRIGHT", -64, 0)
        p.gone = W.Button(e, "Remove", 60, 24, function() if watchPick then Watch.Remove(watchPick) end end)
        p.gone:SetPoint("BOTTOMRIGHT")
    end,
    show = function() WatchDraw() end,
})

watch = CF:NewFeature("market", {
    key = "watchList", page = "buying", label = "Watch list",
    tip = "Items you watch, with the most you'd pay for one, for all your characters. Add one with /cf watch <item>, in its tab of the panel, or hold Ctrl+Alt and click it anywhere (that click does nothing else in the game, except that gear may open the dressing room). You're told when something is at or under your price.",
    options = {
        { key = "onOpen", label = "Check when the auction house opens", kind = "check", default = false,
            tip = "One question for up to 100 items. Off: only when you click Check now." },
        { key = "sound", label = "Sound", kind = "check", default = true },
    },
    events = { AUCTION_HOUSE_CLOSED = function() WatchDraw() end },
    Enable = function(f)
        told = {}
        -- Alt alone marks bag items and queues recipes, Shift links and splits, Ctrl previews.
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if type(link) ~= "string" or not link:find("|Hitem:") or not (IsControlKeyDown() and IsAltKeyDown()) or IsShiftKeyDown() then return end
            local key = A.Key(link)
            if not key then return end
            local had = Watch.Has(key)
            Watch.Add(key)
            CF.Print(had and ("%s is on your watch list already."):format(link) or ("%s is on your watch list. Set your price in /cf watch."):format(link), M.title)
        end)
        A.PanelChanged()
    end,
    Disable = function()
        if checking then A.Stop(checking); checking = nil end
        CF.Alerts.Hide("market.watch")
        A.PanelChanged()
    end,
})
A.OnOpen(function()
    wipe(seen)
    if not watch.active then return end
    watch:After(1, function(f) if f:Opt("onOpen") then Watch.Check() end end)
end)
A.OnPrices(function() WatchDraw() end)

A.Command("watch", function(text)
    if not watch.active then return CF.Print("the watch list is off: switch it on in /cf > The Market > Buying.", M.title) end
    if text == "" then A.OpenTab("watch") return end
    B.Find(text, function(key, name)
        if not key then return CF.Print(name, M.title) end
        Watch.Add(key)
        watchPick = key
        CF.Print(("%s is on your watch list. Set your price in /cf watch."):format(Name(key)), M.title)
    end)
end, "/cf watch <item>")

---------------------------------------------------------------------------
-- Deals: goes through what's on sale again and again while its tab is open
---------------------------------------------------------------------------
local CHECKS = 30           -- items asked about by themselves per round
local hunt                  -- the one running: { ends, round, looked, asked, items = questions about single items, waiting, checks }
local finds = {}            -- [key] = { key, price, quantity at a good price, gain, why = "usual"|"vendor"|"watch", worth, most, round, small = too little to show }
local dealsPage, dealsNote = nil, "Press Start. It goes on until you stop it, close this tab or leave the auction house."
local DealsDraw, Round

local function Stop(why)
    if not hunt then return end
    local h = hunt
    hunt = nil
    if h.asked then A.Stop(h.asked) end
    local items = h.items
    h.items = {}
    for asked in pairs(items) do A.Stop(asked) end
    dealsNote = why or "Stopped."
    DealsDraw()
end

-- Cheap enough to look closer? Returns why, what one is worth, and the most to pay for it to stay a deal.
local function Judge(key, price)
    local mode = sniper:Opt("mode")
    if mode == "WATCH" then
        local w = List()[key]
        if w and w.max and price <= w.max then return "watch", w.max, w.max end
        return nil
    end
    local vendor = CF.Items.Vendor(A.ItemID(key))
    if vendor and vendor > price then return "vendor", vendor, vendor - 1 end
    if mode == "VENDOR" then return nil end
    local usual = A.Average(key)
    local most = usual and floor(usual * (100 - sniper:Opt("percent")) / 100)
    if usual and price <= most then return "usual", usual, most end
end

local function Found(f)
    if f.told and f.told <= f.price then return end
    f.told = f.price
    CF.Alerts.Show({ key = "market.deal", text = ("%s for %s"):format(Plain(C_Item.GetItemNameByID(A.ItemID(f.key))) or "An item", Coins(f.price)),
        icon = Icon(f.key), color = { 0.4, 0.87, 0.4 }, seconds = 5, sound = sniper:Opt("sound") and SOUNDKIT.RAID_WARNING or nil })
end

local RoundOver
-- The list only says the lowest price and how many there are at any price, so what looks
-- cheap is asked about by itself: how many are there really at that price, and not our own?
local function Consider(key, price, all)
    local h = hunt
    h.looked = h.looked + 1
    local why, worth, most = Judge(key, price)
    local f = finds[key]
    if not why then finds[key] = nil return end
    if f and f.lowest == price and f.all == all and f.why == why then f.round = h.round return end      -- as it was
    if h.checks >= CHECKS then return end       -- the rest comes in the next rounds
    h.checks, h.waiting = h.checks + 1, h.waiting + 1
    local round = h.round
    local function Over()
        if hunt ~= h then return end
        h.waiting = h.waiting - 1
        if h.waiting == 0 and h.done then RoundOver(h) end
        DealsDraw()
    end
    local asked
    asked = { key = key, pages = 2, done = function(rows)
        if hunt ~= h then return end
        h.items[asked] = nil
        local used, n, sum = B.Cheapest(rows, 1e6, most, B.Stacks(key) == false)
        local gain = worth * n - sum
        local ok = n > 0 and (why == "watch" or gain >= sniper:Opt("least") * 100)
        finds[key] = { key = key, price = used[1] and used[1].price or price, lowest = price, all = all, quantity = n, gain = gain, why = why, worth = worth, most = most,
            round = round, told = f and f.told, small = not ok }
        if ok then Found(finds[key]) end
        Over()
    end, failed = function() if h.items[asked] then h.items[asked] = nil; Over() end end }
    h.items[asked] = true
    A.Ask(asked)
end

function RoundOver(h)
    if hunt ~= h then return end
    h.asked, h.done = nil, true
    if h.waiting > 0 then return end
    for key, f in pairs(finds) do if f.round < h.round then finds[key] = nil end end      -- not on sale any more
    DealsDraw()
    C_Timer.After(sniper:Opt("mode") == "WATCH" and 6 or 2, function() if hunt == h then Round() end end)
end

local function NoLuck(why)
    if why == "stopped" then return end
    Stop(why == "closed" and "The auction house was closed." or "Stopped: the auction house didn't answer, or something else searched meanwhile.")
end

function Round()
    local h = hunt
    h.round, h.checks, h.waiting, h.done = h.round + 1, 0, 0, nil
    if sniper:Opt("mode") == "WATCH" then
        local keys = Keys()
        if #keys == 0 then return Stop("Your watch list is empty.") end
        h.asked = A.AskMany(keys, function(found)
            if hunt ~= h then return end
            Took(found, keys)
            for key, v in pairs(found) do Consider(key, v.price, v.quantity) end
            RoundOver(h)
        end, NoLuck)
        return
    end
    h.asked = A.Browse({ query = {},
        page = function(results)
            if hunt ~= h then return end
            for _, r in ipairs(results) do Consider(r.key, r.price, r.quantity) end
            DealsDraw()
        end,
        done = function() RoundOver(h) end, failed = NoLuck })
end

local function Start()
    if hunt then return Stop() end
    if not A.Open() then dealsNote = "Go to the auction house first." return DealsDraw() end
    wipe(finds)
    hunt = { ends = GetTime() + sniper:Opt("minutes") * 60, round = 0, looked = 0, items = {} }
    Round()
    DealsDraw()
end

local WHY = { vendor = "A vendor pays", usual = "Usual price", watch = "Your price" }

function DealsDraw()
    local p = dealsPage
    if not (p and p:IsVisible()) then return end
    local list = {}
    for _, f in pairs(finds) do if not f.small then list[#list + 1] = f end end
    local RANK = { vendor = 1, watch = 2, usual = 3 }
    table.sort(list, function(a, b)
        if a.why ~= b.why then return RANK[a.why] < RANK[b.why] end
        if a.gain ~= b.gain then return a.gain > b.gain end
        return tostring(a.key) < tostring(b.key)
    end)
    local rows = {}
    for _, f in ipairs(list) do
        local under = floor((1 - f.price / f.worth) * 100 + 0.5)
        rows[#rows + 1] = {
            cols = { Name(f.key), Coins(f.price), tostring(f.quantity), Coins(f.worth), "-" .. under .. "%" },
            icon = Icon(f.key), sub = ("%s %s each"):format(WHY[f.why], Coins(f.worth)), value = Coins(f.price) .. " each", below = f.quantity .. " on sale",
            tag = f.why == "vendor" and { "Below vendor price", 0.45, 0.85, 0.45 } or { under .. "% less", 1, 0.76, 0.3 },
            tip = function(tt)
                tt:SetItemByID(A.ItemID(f.key))
                tt:AddLine(("%s %s each, on sale for %s"):format(WHY[f.why], Coins(f.worth), Coins(f.price)), 0.4, 0.87, 0.4)
                tt:AddLine(("%d on sale at a price like that: %s less in all"):format(f.quantity, Coins(f.gain)), 0.9, 0.9, 0.9)
                if f.why == "usual" then tt:AddLine(("Sold again for that you'd get %s each, after the auction house's cut."):format(Coins(floor(f.worth * (1 - A.Cut())))), 0.7, 0.7, 0.7, true) end
                tt:AddLine("Click: look at it and buy", 0.4, 0.8, 1)
            end,
            onClick = function() Small(f.key, B.Stacks(f.key) == false and 1 or f.quantity, f.most) end,      -- never above what makes it a deal
        }
    end
    p.list:SetData(rows, hunt and "No deals found yet." or "Shows what's for sale far below its usual price, or for less than a vendor pays you.")
    p.start.text:SetText(hunt and "Stop" or "Start")
    if hunt then
        local left = max(0, hunt.ends - GetTime())
        p.note:SetText(("Search %d, %d prices looked at, stops in %d:%02d"):format(hunt.round, hunt.looked, left / 60, left % 60))
    else p.note:SetText(dealsNote) end
end

A.Tab({ key = "deals", label = "Deals", order = 12, group = "buy", when = function() return sniper.active end,
    build = function(p)
        dealsPage = p
        p.start = W.Primary(W.Button(p, "Start", 80, 26, Start))
        p.start:SetPoint("TOPLEFT")
        p.note = W.Text(p, 11, 0.7, 0.7, 0.7)
        p.note:SetPoint("TOPLEFT", 90, 0)
        p.note:SetPoint("TOPRIGHT")
        p.note:SetHeight(26)
        p.note:SetWordWrap(true)
        p.list = W.Rows(p, 40, 8)
        p.list:SetPoint("TOPLEFT", 0, -36)
        p.list:SetPoint("BOTTOMRIGHT")
        p:SetScript("OnUpdate", function(self, elapsed)
            self.wait = (self.wait or 0) - elapsed
            if self.wait > 0 then return end
            self.wait = 1
            if hunt and GetTime() >= hunt.ends then return Stop(("Stopped after %d minutes."):format(sniper:Opt("minutes"))) end
            if hunt then DealsDraw() end
        end)
    end,
    show = function() DealsDraw() end,
    hide = function() Stop("Stopped when this tab was closed.") end,
})

sniper = CF:NewFeature("market", {
    key = "sniper", page = "buying", label = "Deals",
    tip = "A tab that goes through what's on sale again and again after you press Start, and shows what's far under its usual price (from your own scans of at least 3 days) or cheaper than a vendor pays. It only looks: you do the buying. It takes turns with everything else that asks the auction house, and the game's own Browse list changes while it runs.",
    options = {
        { key = "mode", label = "Look for", kind = "choice", default = "ALL",
            choices = { { "ALL", "Under the usual price, and vendor finds" }, { "VENDOR", "Only what a vendor pays more for" }, { "WATCH", "Only my watch list" } } },
        { key = "percent", label = "Under the usual price (%)", kind = "stepper", min = 10, max = 90, step = 5, big = 20, default = 40, when = function(f) return f:Opt("mode") == "ALL" end },
        { key = "least", label = "Gain at least (silver)", kind = "stepper", min = 0, max = 10000, step = 5, big = 100, default = 20, when = function(f) return f:Opt("mode") ~= "WATCH" end },
        { key = "minutes", label = "Stop after (minutes)", kind = "stepper", min = 1, max = 60, step = 1, big = 5, default = 10 },
        { key = "sound", label = "Sound on a find", kind = "check", default = true },
    },
    events = { AUCTION_HOUSE_CLOSED = function() Stop("The auction house was closed.") end },
    Enable = function() A.PanelChanged() end,
    Disable = function() Stop(); wipe(finds); CF.Alerts.Hide("market.deal"); A.PanelChanged() end,
    Changed = function(_, o) if o == "mode" then Stop("Stopped: you changed what to look for.") end end,
})

---------------------------------------------------------------------------
-- Upgrades: gear on sale that beats what you're wearing: by the stat weights of your spec
-- (Modules/Best), or by a plain measure
---------------------------------------------------------------------------
local WEAPON, ARMOR = 2, 4
local SLOTS = { INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16, 17 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 },
    INVTYPE_HOLDABLE = { 17 }, INVTYPE_2HWEAPON = { 16, 17, both = true }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 } }
-- Your heaviest armor: 1 cloth, 2 leather, 3 mail, 4 plate, and what it becomes at level 40, as in Classic.
local HEAVIEST = { WARRIOR = { 3, 4 }, PALADIN = { 3, 4 }, HUNTER = { 2, 3 }, SHAMAN = { 2, 3 }, ROGUE = { 2, 2 }, DRUID = { 2, 2 }, PRIEST = { 1, 1 }, MAGE = { 1, 1 }, WARLOCK = { 1, 1 } }
-- What can be ticked: key in the item's stats, and what to call it.
local STATS = { { "ITEM_MOD_STRENGTH_SHORT", "Strength" }, { "ITEM_MOD_AGILITY_SHORT", "Agility" }, { "ITEM_MOD_STAMINA_SHORT", "Stamina" },
    { "ITEM_MOD_INTELLECT_SHORT", "Intellect" }, { "ITEM_MOD_SPIRIT_SHORT", "Spirit" }, { "ITEM_MOD_SPELL_POWER_SHORT", "Spell power" },
    { "ITEM_MOD_SPELL_HEALING_DONE_SHORT", "Healing" }, { "ITEM_MOD_ATTACK_POWER_SHORT", "Attack power" }, { "RESISTANCE0_NAME", "Armor" },
    { "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "Weapon damage" } }
local USUAL_STATS = { WARRIOR = "1,2,3,10", PALADIN = "1,3,4", HUNTER = "2,3,4,10", ROGUE = "1,2,3,10", PRIEST = "3,4,5,6,7", SHAMAN = "1,3,4", MAGE = "3,4,6", WARLOCK = "3,4,6", DRUID = "1,2,3,4" }

local better = {}           -- { key, price, gain, was, slot, link }
local upPage, upNote, search = nil, "Finds gear on sale that beats what you wear.", nil
local UpDraw

-- How it's compared right now. Without a spec there are no weights: then it's the ticked stats.
local function How()
    local by, best = upgrades:Opt("by"), CF.Best
    if by == "WEIGHTS" and not (best and best.Spec and best.Compare and best.Usable and best.Spec()) then return "STATS" end
    return by
end

-- The stats this character ticked; its class's usual ones until it has.
local function Ticked()
    local t = M.char.upgradeStats
    if t then return t end
    t = {}
    for i in (USUAL_STATS[select(2, UnitClass("player"))] or "3"):gmatch("%d+") do t[STATS[tonumber(i)][1]] = true end
    return t
end

local function Level(link)
    local fn = C_Item.GetDetailedItemLevelInfo
    return fn and Num((fn(link))) or Num((select(4, C_Item.GetItemInfo(link))))
end
-- What an item counts for; nil while the game doesn't know it.
local function Measure(link)
    if How() == "LEVEL" then return Level(link) end
    if not C_Item.GetItemInfo(link) then return nil end
    local stats, sum = C_Item.GetItemStats and C_Item.GetItemStats(link), 0
    for key in pairs(Ticked()) do sum = sum + (type(stats) == "table" and Num(stats[key]) or 0) end
    return sum
end

local function Worn(slot)
    local link = Plain(GetInventoryItemLink("player", slot))
    if not link then return 0, nil end
    return Measure(link) or false, link
end

-- What a piece would replace: what that counts for and its slot; nil when it can't be told yet.
local function Against(loc)
    local slots = SLOTS[loc]
    if not slots then return nil end
    if slots.both then
        local a, b = Worn(16), Worn(17)
        if a == false or b == false then return nil end
        -- Levels don't add up as stats do: the better hand is what counts.
        return How() == "LEVEL" and max(a, b) or a + b, 16
    end
    local best, at
    for _, slot in ipairs(slots) do
        local v, link = Worn(slot)
        if v == false then return nil end
        -- A second one-hander only where you hold one already.
        local skip = loc == "INVTYPE_WEAPON" and slot == 17 and not (link and select(6, C_Item.GetItemInfoInstant(link)) == WEAPON)
        if not skip and (not best or v < best) then best, at = v, slot end
    end
    return best, at
end

-- true: judged; false: the game doesn't know the item yet.
local function Try(r)
    local id = A.ItemID(r.key)
    local _, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(id)
    if not SLOTS[loc] then return true end
    if class == ARMOR and sub and sub >= 1 and sub <= 4 and loc ~= "INVTYPE_CLOAK" and upgrades:Opt("own") then
        local h = HEAVIEST[select(2, UnitClass("player"))]
        if h and sub ~= h[UnitLevel("player") >= 40 and 2 or 1] then return true end
    end
    local link = C_AuctionHouse.GetItemKeySampleLink and Plain(C_AuctionHouse.GetItemKeySampleLink(r.itemKey))
    if not link or link == "" then
        if type(r.key) == "string" then return false end        -- "of the Bear" has to be read from the real one
        link = "item:" .. id
    end
    local need = Num((select(5, C_Item.GetItemInfo(link))))
    if not need then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
        return false
    end
    if need > UnitLevel("player") then return true end
    if How() == "WEIGHTS" then
        if not CF.Best.Usable(link) then return true end
        local c = CF.Best.Compare(link)
        if not c then return false end
        if c.gain > 0 then
            better[#better + 1] = { key = r.key, price = r.price, gain = c.gain, percent = c.percent, over = c.over, unknown = c.unknown, slot = c.slot, link = link }
        end
        return true
    end
    local value = Measure(link)
    local was, slot = Against(loc)
    if not (value and was) then return false end
    if value > was then better[#better + 1] = { key = r.key, price = r.price, gain = value - was, was = was, value = value, slot = slot, link = link } end
    return true
end

local function Halt(note)
    local s = search
    search = nil
    if s and s.asked then A.Stop(s.asked) end
    upNote = note
    UpDraw()
end

local function Ended(s)
    if search ~= s then return end
    -- Once more for what the game had to load first
    s.asked = nil
    local tries = 0
    local function Again()
        if search ~= s then return end
        tries = tries + 1
        for i = #s.later, 1, -1 do if Try(s.later[i]) then table.remove(s.later, i) end end
        UpDraw()
        if #s.later > 0 and tries < 4 then return C_Timer.After(1.5, Again) end
        Halt(("%d looked at, %d better than yours."):format(s.looked, #better) .. (#s.later > 0 and (" %d couldn't be read."):format(#s.later) or ""))
    end
    Again()
end

local function Search()
    if search then return Halt("Stopped.") end
    if not A.Open() then upNote = "Go to the auction house first." return UpDraw() end
    wipe(better)
    local s, limit = { looked = 0, later = {} }, upgrades:Opt("limit") * 10000
    search = s
    local usable = Enum.AuctionHouseFilter and Enum.AuctionHouseFilter.UsableOnly
    s.asked = A.Browse({ query = { maxLevel = UnitLevel("player"), minLevel = 1, filters = { usable }, itemClassFilters = { { classID = ARMOR }, { classID = WEAPON } } },
        page = function(results)
            if search ~= s then return end
            local over
            for _, r in ipairs(results) do
                if r.price > limit then over = true         -- the cheapest come first
                else
                    s.looked = s.looked + 1
                    if not Try(r) then s.later[#s.later + 1] = r end
                end
            end
            UpDraw()
            if over then local asked = s.asked; s.enough, s.asked = true, nil; if asked then A.Stop(asked) end end
        end,
        done = function() Ended(s) end,
        failed = function(why)
            if search ~= s then return end
            if s.enough then return Ended(s) end
            Halt(why == "closed" and "The auction house was closed." or why == "stopped" and "Stopped." or "The auction house didn't answer: try again.")
        end })
    UpDraw()
end

local SLOT_NAME = { "Head", "Neck", "Shoulder", "", "Chest", "Waist", "Legs", "Feet", "Wrist", "Hands", "Finger", "Finger", "Trinket", "Trinket", "Back", "Main hand", "Off hand", "Ranged" }

function UpDraw()
    local p = upPage
    if not (p and p:IsVisible()) then return end
    table.sort(better, function(a, b)
        if a.gain ~= b.gain then return a.gain > b.gain end
        if a.price ~= b.price then return a.price < b.price end
        return tostring(a.key) < tostring(b.key)
    end)
    local rows, how = {}, How()
    local unit = how == "LEVEL" and " levels" or ""
    for _, x in ipairs(better) do
        rows[#rows + 1] = {
            cols = { Name(x.key), SLOT_NAME[x.slot] or "", x.percent and ("+%.1f%%"):format(x.percent) or ("+%d%s"):format(floor(x.gain + 0.5), unit), Coins(x.price) },
            icon = Icon(x.key), sub = SLOT_NAME[x.slot] or "", value = Coins(x.price),
            tag = { x.percent and ("+%.1f%%"):format(x.percent) or ("+%d%s"):format(floor(x.gain + 0.5), unit), 0.45, 0.85, 0.45 },
            tip = function(tt)
                if tt.SetHyperlink then tt:SetHyperlink(x.link) end
                if x.value then tt:AddLine(("Counts for %d, what you wear there counts for %d"):format(floor(x.value + 0.5), floor(x.was + 0.5)), 0.4, 0.87, 0.4)
                else
                    local over = x.over and Plain((C_Item.GetItemInfo(x.over)))
                    tt:AddLine(over and "Better than " .. over or "Better than what you wear there", 0.4, 0.87, 0.4)
                    if x.unknown then tt:AddLine("It has an effect the weights can't count", 0.7, 0.7, 0.7) end
                end
                tt:AddLine("Click: look at it and buy", 0.4, 0.8, 1)
            end,
            onClick = function() Small(x.key, 1, x.price) end,
        }
    end
    p.list:SetData(rows, search and "Nothing better yet." or "")
    p.go.text:SetText(search and "Stop" or "Find upgrades")
    p.note:SetText(search and ("Looking... %d so far"):format(search.looked) or upNote)
    local by = how == "STATS"
    for _, c in ipairs(p.checks) do c:SetShown(by); c.Refresh() end
    p.how:SetText(how == "WEIGHTS" and "By the stat weights of your spec, as a share of all you wear. They're estimates: see Upgrades & Best In Slot."
        or by and "Adds up the stats ticked here, one point each: no stat counts more than another, so use your own judgement."
        or "Compares item level only. It says nothing about which stats suit you: look before you buy.")
    p.Place(by)
end

A.Tab({ key = "upgrades", label = "Upgrades", order = 13, group = "buy", when = function() return upgrades.active end,
    build = function(p)
        upPage = p
        p.go = W.Primary(W.Button(p, "Find upgrades", 116, 26, Search))
        p.go:SetPoint("TOPLEFT")
        p.note = W.Text(p, 11, 0.7, 0.7, 0.7)
        p.note:SetPoint("TOPLEFT", 126, 0)
        p.note:SetPoint("TOPRIGHT")
        p.note:SetHeight(26)
        p.note:SetWordWrap(true)
        p.how = W.Text(p, 11, 0.6, 0.6, 0.6)
        W.Span(p.how, p, 0, 30)
        p.checks = {}
        for i, s in ipairs(STATS) do
            local c = W.Check(p, s[2], function() return Ticked()[s[1]] end, function(v)
                local t = CF.DeepCopy(Ticked())
                t[s[1]] = v or nil
                M.char.upgradeStats = t
                wipe(better)
                if search then Halt("Stopped.") end
                upNote = "Search again to count with these."
                UpDraw()
            end)
            c:SetPoint("TOPLEFT", (i - 1) % 3 * 122, -62 - floor((i - 1) / 3) * 20)
            p.checks[i] = c
        end
        p.list = W.Rows(p, 40, 6)
        function p.Place(by)
            if p.by == by then return end
            p.by = by
            local y = by and 146 or 62
            p.list:ClearAllPoints()
            p.list:SetPoint("TOPLEFT", 0, -y)
            p.list:SetPoint("BOTTOMRIGHT")
        end
        p.Place(false)
    end,
    show = function() UpDraw() end,
    hide = function() if search then Halt("Stopped when this tab was closed.") end end,
})

upgrades = CF:NewFeature("market", {
    key = "upgrades", page = "buying", label = "Gear upgrades",
    tip = "A tab that looks for gear on sale you can wear that beats what you have on, up to a price. It goes by the stat weights of your spec (Upgrades & Best In Slot), item level, or the stats you tick; it can't judge effects like procs.",
    options = {
        { key = "by", label = "Compare", kind = "choice", default = "WEIGHTS", choices = { { "WEIGHTS", "My spec's weights" }, { "STATS", "The stats I tick" }, { "LEVEL", "Item level" } } },
        { key = "limit", label = "Up to (gold)", kind = "stepper", min = 1, max = 10000, step = 1, big = 25, default = 10 },
        { key = "own", label = "Only my heaviest armor type", kind = "check", default = true, tip = "Mail and plate from level 40, as in Classic. Cloaks and jewelry always count." },
    },
    events = { AUCTION_HOUSE_CLOSED = function() if search then Halt("The auction house was closed.") end end },
    Enable = function() A.PanelChanged() end,
    Disable = function() if search then Halt("Stopped.") end; wipe(better); A.PanelChanged() end,
    Changed = function() wipe(better); if search then Halt("Stopped.") end; upNote = "Search again to see them."; UpDraw() end,
})
