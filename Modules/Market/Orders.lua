-- The market: crates, writs and hand-ins. What each takes, what that goes for, and what it gives. The
-- lists are in OrdersData.lua and Turn-ins' own; handing in is Turn-ins' job (or yours).
--
--   crates   "Waylaid Crate: ...": filled with any one of the bundles it lists, then handed in
--   writs    "Craftsman's Writ: ...": starts a quest for a crafted item
--   handins  repeatable quests, ours and those Turn-ins knows, that take something you can buy
--
--   A.Orders.Of(itemID, data)   for a crate or a writ, also with the tab off: { kind, options, priced = how many
--       options have a price, at = time() of the oldest price }; nil for anything else. options, the cheapest first:
--       { needs = { { item, n, have, price = for one, name }, ... }, whole = what all of it goes for (nil: a price is
--       unknown), missing = { { item, n, price }, ... }, cost of what's missing, cheapest = true on one of several }.
--       data, a tooltip's, is read for crates that aren't in our list: lines like "- 40 Mageweave Cloth"
--
-- Options are ranked by what the whole bundle goes for, also what you have of it: that could be sold instead.
--
-- What they give: nobody has a list of what crates and WoW Forever's writs give, so it's read when
-- you hand one in (db.orderRewards["q<quest>" or "s<filled crate>"] = { rep = { [faction] = n }, money,
-- items = { [itemID] = n } }; a crate comes out in one of three colors, each an item of its own). For old quests it's what they gave in Classic, and marked so.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local D = CF.ORDERS
local W, Plain = CF.W, CF.Plain
local B = A.Buying
local floor, min = math.floor, math.min

local feature, page
local Draw
local all, byItem           -- every order, made on first use; [crate or writ] = order
local view, pick, way, note = "crates", nil, nil, nil      -- pick: the order chosen, way: the option of it

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Coins(copper) return CF.Loot.Money(copper) end
local function Say(text) CF.Print(text, "Crates") end

---------------------------------------------------------------------------
-- The orders: { kind, id, quest, item = the crate or writ itself, grade, name, side, bundles = { { { item, n }, ... }, ... } }
---------------------------------------------------------------------------
local function Pairs(text)
    local out = {}
    for item, n in text:gmatch("(%d+):(%d+)") do out[#out + 1] = { tonumber(item), tonumber(n) } end
    return out
end

local rewards               -- [quest] = { rep, items, money }: Classic's
local grades = {}           -- [filled crate] = grade
local function Load()
    if all then return all end
    all, byItem, rewards = {}, {}, {}
    for item, grade, needs in D.CRATES:gmatch("(%d+)=(%a+)=(%S+)") do
        local bundles = {}
        for _, x in ipairs(Pairs(needs)) do bundles[#bundles + 1] = { x } end
        all[#all + 1] = { kind = "crates", id = "c" .. item, item = tonumber(item), grade = grade, bundles = bundles }
    end
    for item, grade in D.SEALED:gmatch("(%d+)=(%a+)") do grades[tonumber(item)] = grade end
    for _, g in ipairs(D.WRITS) do
        for item, quest, needs in g[2]:gmatch("(%d+)=(%d+)=(%S+)") do
            all[#all + 1] = { kind = "writs", id = "w" .. item, item = tonumber(item), quest = tonumber(quest), grade = g[1], bundles = { Pairs(needs) } }
        end
    end
    local mine = {}
    for _, g in ipairs(D.QUESTS) do
        for quest, side, needs, title in g[2]:gmatch("(%d+)=(%a*)=([%d:,]+)=([^\n]+)") do
            quest = tonumber(quest)
            mine[quest] = true
            all[#all + 1] = { kind = "handins", id = "q" .. quest, quest = quest, grade = g[1], name = title, side = side ~= "" and (side == "A" and "Alliance" or "Horde") or nil,
                bundles = { Pairs(needs) } }
        end
    end
    for _, e in ipairs(CF.TURNIN and CF.TURNIN.TURNINS or {}) do
        local need = {}
        for _, x in ipairs(e.items or {}) do need[#need + 1] = { x[1], x[2] } end
        if #need > 0 and not mine[e.ids and e.ids[1]] then
            all[#all + 1] = { kind = "handins", id = "t" .. e.name, quest = e.ids and e.ids[1], grade = e.group, name = e.name, side = e.faction, bundles = { need }, turnin = e }
        end
    end
    for _, o in ipairs(all) do if o.item then byItem[o.item] = o end end
    for quest, rep, items, money in D.REWARDS:gmatch("(%d+)=([%d:,]*)=([%d:,]*)=(%d*)") do
        local r = { rep = {}, items = {}, money = tonumber(money) }
        for _, x in ipairs(Pairs(rep)) do r.rep[#r.rep + 1] = x end
        for _, x in ipairs(Pairs(items)) do r.items[x[1]] = x[2] end
        rewards[tonumber(quest)] = r
    end
    return all
end

local function Have(item)
    return C_Item.GetItemCount and Num(C_Item.GetItemCount(item, true)) or 0       -- bags and bank
end
-- Bound to you when picked up, or a quest item: nobody can sell one.
local function CanBuy(item)
    local bind = Num((select(14, C_Item.GetItemInfo(item))))
    return bind ~= 1 and bind ~= 4
end

-- What one bundle comes to: see A.Orders.Of at the top.
local function Bundle(b, i)
    local out = { i = i, cost = 0, whole = 0, missing = {}, needs = {} }
    for _, x in ipairs(b) do
        local item, n = x[1], x[2]
        local have, price, at = 0, nil, nil
        if item then
            local _
            have = Have(item)
            price, _, at = CF.Items.Price(item)
        end
        out.needs[#out.needs + 1] = { item = item, n = n, have = have, price = price, name = item and W.ItemName(item) or x.name }
        if at and (not out.at or at < out.at) then out.at = at end
        if have < n then
            out.missing[#out.missing + 1] = { item, n - have, price }
            out.cost = price and out.cost and out.cost + price * (n - have) or nil
            if item and not CanBuy(item) then out.bound = true end
        end
        out.whole = price and out.whole and out.whole + price * n or nil
    end
    return out
end

-- Every option, the cheapest first. Without prices, one you have all of comes first.
local function Options(o)
    local out, priced, oldest, ready = {}, 0, nil, false
    for i, b in ipairs(o.bundles) do
        local x = Bundle(b, i)
        out[i] = x
        if x.whole then
            priced = priced + 1
            if x.at and (not oldest or x.at < oldest) then oldest = x.at end
        end
        if #x.missing == 0 then ready = true end
    end
    table.sort(out, function(a, b)
        local x, y = a.whole or math.huge, b.whole or math.huge
        if x ~= y then return x < y end
        if (#a.missing == 0) ~= (#b.missing == 0) then return #a.missing == 0 end
        return a.i < b.i
    end)
    if priced > 1 then out[1].cheapest = true end
    return { kind = o.kind, options = out, priced = priced, at = oldest, ready = ready }
end

-- A crate we don't have in our list says what fills it: "- 40 Mageweave Cloth" for each bundle.
local function Written(data)
    local lines, bundles = type(data) == "table" and Plain(data.lines), {}
    for _, line in ipairs(type(lines) == "table" and lines or {}) do
        local text = type(line) == "table" and Plain(line.leftText)
        for row in (type(text) == "string" and text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") or ""):gmatch("[^\r\n]+") do
            local n, name = row:match("^%s*%-%s*(%d+)%s+(.-)%s*$")
            n = tonumber(n)
            if n and n > 0 and name ~= "" then
                local key = A.FindKey(name)
                bundles[#bundles + 1] = { { key and A.ItemID(key) or nil, n, name = name } }
            end
        end
    end
    return #bundles > 1 and { kind = "crates", bundles = bundles } or nil
end

A.Orders = {}
function A.Orders.Of(item, data)
    Load()
    local o = byItem[item] or not grades[item] and Written(data)
    return o and Options(o) or nil
end

---------------------------------------------------------------------------
-- What it gives
---------------------------------------------------------------------------
local function Faction(id)
    if type(id) == "string" then return id end
    local d = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
    return type(d) == "table" and Plain(d.name) or D.FACTIONS[id] or "a faction"
end

local function Words(r)
    local out = {}
    for _, x in ipairs(r.rep) do out[#out + 1] = ("%d %s"):format(x[2], Faction(x[1])) end
    for item, n in pairs(r.items or {}) do out[#out + 1] = (n > 1 and n .. " x " or "") .. W.ItemName(item) end
    if r.money and r.money > 0 then out[#out + 1] = Coins(r.money) end
    return out
end
local function Learned(key)
    local l = M.db.orderRewards and M.db.orderRewards[key]
    if not l then return nil end
    local rep = {}
    for f, n in pairs(l.rep or {}) do rep[#rep + 1] = { f, n } end
    table.sort(rep, function(a, b) return a[1] < b[1] end)
    return Words({ rep = rep, items = l.items, money = l.money })
end

-- What it gives in words, and true when that's only what Classic gave.
local function RewardLines(o)
    if o.quest then
        local own = Learned("q" .. o.quest)
        if own then return own end
        return rewards[o.quest] and Words(rewards[o.quest]) or {}, true
    end
    local out = {}
    for item, grade in pairs(grades) do
        local own = grade == o.grade and Learned("s" .. item)
        if own and own[1] then out[#out + 1] = W.ItemName(item) .. ": " .. table.concat(own, ", ") end
    end
    table.sort(out)
    return out
end

---------------------------------------------------------------------------
-- Learning it: the reward page, then the message about reputation
---------------------------------------------------------------------------
local asked, turning        -- what the open quest takes; the reward just taken
local PATTERN
local function RepPattern()
    if not PATTERN then
        local text = (FACTION_STANDING_INCREASED or "Reputation with %s increased by %d."):gsub("%%%d%$", "%%")
        PATTERN = "^" .. text:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%s", "(.-)"):gsub("%%d", "(%%d+)")
    end
    return PATTERN
end

local function KeyOf(quest)
    for _, item in ipairs(asked or {}) do if grades[item] then return "s" .. item end end
    for _, o in ipairs(Load()) do if o.quest == quest then return "q" .. quest end end
end

local function OnProgress()
    asked = {}
    Load()
    for i = 1, GetNumQuestItems and Num(GetNumQuestItems()) or 0 do
        asked[i] = Num((select(6, GetQuestItemInfo("required", i)))) or 0
    end
    asked.quest = Num(GetQuestID())
end
local function OnComplete()
    local quest = Num(GetQuestID())
    if not quest then return end
    if asked and asked.quest ~= quest then asked = nil end
    local key = KeyOf(quest)
    turning = nil
    if not key then return end
    turning = { key = key, quest = quest, rep = {}, items = {}, money = GetRewardMoney and Num(GetRewardMoney()) or 0 }
    for i = 1, GetNumQuestRewards and Num(GetNumQuestRewards()) or 0 do
        local _, _, n, _, _, item = GetQuestItemInfo("reward", i)
        if Num(item) then turning.items[Num(item)] = Num(n) or 1 end
    end
end
local function OnTurnedIn(_, quest)
    if turning and turning.quest == Num(quest) then
        turning.at = GetTime()
        M.db.orderRewards = M.db.orderRewards or {}
        local t = turning
        local old = M.db.orderRewards[t.key]
        M.db.orderRewards[t.key] = { items = t.items, money = t.money, rep = old and old.rep or {} }
        Draw()
    end
end
-- The messages come around the hand-in, before it or after.
local early
local function OnRep(_, text)
    text = Plain(text)
    if type(text) ~= "string" then return end
    local who, n = text:match(RepPattern())
    if not who then return end
    local t = turning
    if not t then return end
    if t.at and GetTime() - t.at > 3 then turning = nil return end
    t.rep[who] = tonumber(n)
    local function Keep()
        if not t.at then t.rep = {} return end      -- from something else, with the reward page open
        local saved = M.db.orderRewards and M.db.orderRewards[t.key]
        if saved then saved.rep = CF.DeepCopy(t.rep); Draw() end
    end
    if t.at then Keep() elseif early ~= t then early = t; feature:After(1, function() early = nil; Keep() end) end
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local function Label(o) return o.name or W.ItemName(o.item) end
local function Mine(o) return o.item and Have(o.item) or 0 end

local function Shown()
    local out, side = {}, Plain((UnitFactionGroup("player")))
    for _, o in ipairs(Load()) do
        local x = Options(o)
        local best = x.options[1]
        local ok
        if view == "mine" then
            -- Crates and writs you hold, and hand-ins you can do now.
            ok = Mine(o) > 0 or o.kind == "handins" and x.ready
        else ok = o.kind == view end
        -- What can't be bought is a thing for Turn-ins' own page.
        if ok and o.kind == "handins" and best.bound and view ~= "mine" then ok = false end
        if ok and not (o.side and side and o.side ~= side) then
            x.o, x.best, x.mine = o, best, Mine(o)
            out[#out + 1] = x
        end
    end
    table.sort(out, function(a, b)
        if (a.mine > 0) ~= (b.mine > 0) then return a.mine > 0 end
        local x, y = a.best.whole or math.huge, b.best.whole or math.huge
        if x ~= y then return x < y end
        return a.o.id < b.o.id
    end)
    return out
end

-- Asks for the prices of everything in the list shown.
local asking
local function Prices()
    if asking then return end
    if not A.Open() then note = "Go to the auction house first." return Draw() end
    local keys, seen = {}, {}
    for _, x in ipairs(Shown()) do
        for _, b in ipairs(x.o.bundles) do
            for _, n in ipairs(b) do
                if not seen[n[1]] and CanBuy(n[1]) then seen[n[1]] = true; keys[#keys + 1] = n[1] end
            end
        end
    end
    if #keys == 0 then return end
    note = ("Asking for %d prices..."):format(#keys)
    asking = A.AskMany(keys, function(found)
        asking = nil
        local n = 0
        for _ in pairs(found) do n = n + 1 end
        note = ("%d of %d are on sale. For the others an older price is used where there is one."):format(n, #keys)
        Draw()
    end, function(why) asking = nil; note = why ~= "stopped" and "The auction house didn't answer: try again." or nil; Draw() end)
    Draw()
end

local function ToList(b)
    local seen
    for _, x in ipairs(b.missing) do seen = select(2, CF.Loot.AddToShopping(x[1], x[2], Plain(C_Item.GetItemNameByID(x[1])))) end
    note = ("On your shopping list%s"):format(seen and "." or ". Switch on Task list in /cf > Loot & Bags > Tasks to see it.")
    Draw()
end

local function BuyNext(x)
    -- Up to a tenth over the price the cost was worked out with; without one, whatever it is: the window shows it first.
    local ok, why = B.Look(x[1], x[2], x[3] and floor(x[3] * 1.1 + 0.5) or nil, function() Draw() end)
    if not ok then note = why; Draw() end
end

local function NeedText(b)
    local parts = {}
    for _, x in ipairs(b.needs) do parts[#parts + 1] = ("%d %s"):format(x.n, x.name) end
    return table.concat(parts, ", ")
end
local NO_PRICE = W.C(W.GREY, "no price")
local function HaveText(x) return x.have > 0 and W.C(x.have >= x.n and W.GREEN or W.YELLOW, x.have) or "" end

local ABOUT = {
    crates = "Each with its cheapest bundle. Click one to compare them all.",
    writs = "What the item each writ asks for goes for.",
    handins = "What the goods for each quest go for.",
    mine = "Crates and writs you have, and quests you can hand in now.",
}

-- Under the list: a line for each bundle of a crate, or for each thing a writ or quest asks for.
local function DrawPick(p, x)
    local o, crate, best = x.o, x.o.kind == "crates", x.best
    for _, b in ipairs(x.options) do if b.i == way then best = b end end
    p.name:SetText(Label(o))
    p.age:SetText(x.at and "Prices from " .. A.Age(x.at) .. " ago" or "")
    p.head.first:SetText(crate and "Fill it with one of these" or "It asks for")
    local rows = {}
    local function Row(b, n)
        rows[#rows + 1] = { cols = { ("%d %s"):format(n.n, n.name), HaveText(n), b.cheapest and W.C(W.GREEN, "cheapest") or "", n.price and Coins(n.price * n.n) or NO_PRICE },
            mark = crate and b == best, onClick = crate and function() way = b.i; Draw() end or nil,
            tip = function(tt)
                tt:SetItemByID(n.item)
                tt:AddLine(n.price and ("%s each, %s for %d"):format(Coins(n.price), Coins(n.price * n.n), n.n) or "No price yet", 1, 1, 1)
                if crate then tt:AddLine("Click: buy this one instead", 0.4, 0.8, 1) end
            end }
    end
    for _, b in ipairs(x.options) do for _, n in ipairs(b.needs) do Row(b, n) end end
    if not crate and #best.needs > 1 then rows[#rows + 1] = { cols = { "All of it", "", "", best.whole and Coins(best.whole) or NO_PRICE } } end
    p.ways:SetData(rows, "")
    -- Only as high as it has to be
    local high = 98 + 17 * min(#rows, 5)
    p.pick:SetHeight(high)
    p.list:SetPoint("BOTTOMRIGHT", 0, high + 8)

    local text = #best.missing == 0 and "You have all of it. " or best.cost and best.whole and best.cost < best.whole and ("%s still to buy. "):format(Coins(best.cost)) or ""
    local gives, classic = RewardLines(o)
    text = text .. (gives[1] and (classic and "Gave in Classic: " or "Gives ") .. table.concat(gives, ", ") or "What it gives isn't known until you hand one in")
    if o.item and x.mine == 0 then
        local price = CF.Items.Price(o.item)
        text = text .. (crate and ". You don't have this crate" or ". You don't have this writ") .. (price and (", one sells for %s"):format(Coins(price)) or "")
    end
    p.gives:SetText(text .. ".")
    p.shop:SetShown(#best.missing > 0)
    local m = best.missing[1]
    p.buy:SetShown(m ~= nil and CanBuy(m[1]))
    p.buy.next = m
    if m then p.buy.text:SetText(("Buy %d %s"):format(m[2], Plain(C_Item.GetItemNameByID(m[1])) or "of the next")) end
    p.shop.missing = best
end

function Draw()
    local p = page
    if not (p and p:IsVisible()) then return end
    p.views.Refresh()
    local rows, chosen = {}, nil
    for _, x in ipairs(Shown()) do
        local o, best = x.o, x.best
        if o.id == pick then chosen = x end
        local done = #best.missing == 0
        local below = done and "you have it" or best.cost and best.whole and best.cost < best.whole and Coins(best.cost) .. " to buy" or ""
        rows[#rows + 1] = {
            title = Label(o) .. (x.mine > 0 and W.C(W.GREY, "  you have " .. x.mine) or ""),
            icon = Plain(C_Item.GetItemIconByID(o.item or best.needs[1] and best.needs[1].item or 0)) or 134400,
            sub = (best.whole or #x.options == 1) and NeedText(best) or ("%d ways to fill it"):format(#x.options),
            value = best.whole and Coins(best.whole) or NO_PRICE, below = below,
            tag = x.ready and { "Ready", 0.45, 0.85, 0.45 } or nil, mark = o.id == pick,
            tip = function(tt)
                tt:SetText(Label(o), 1, 1, 1)
                tt:AddLine(o.grade, 0.6, 0.6, 0.6)
                for _, b in ipairs(x.options) do
                    tt:AddDoubleLine(NeedText(b), (b.whole and Coins(b.whole) or NO_PRICE) .. (b.cheapest and " " .. W.C(W.GREEN, "cheapest") or ""), 0.9, 0.9, 0.9, 1, 1, 1)
                end
                local gives, classic = RewardLines(o)
                if gives[1] then
                    tt:AddLine(classic and "Gave in Classic:" or "Gives:", 0.6, 0.6, 0.6)
                    for _, g in ipairs(gives) do tt:AddLine("  " .. g, 0.9, 0.9, 0.9) end
                else tt:AddLine("What it gives isn't known until you hand one in.", 0.6, 0.6, 0.6, true) end
                if x.ready then tt:AddLine("Ready: you have everything for " .. (#x.options > 1 and "one of these." or "it."), 0.45, 0.85, 0.45) end
            end,
            onClick = function() pick, way, note = pick ~= o.id and o.id or nil, nil, nil; Draw() end,
        }
    end
    p.list:SetData(rows, view == "mine" and "No crates or writs with you, and nothing you could hand in now." or "Nothing here.")
    p.prices.text:SetText(asking and "..." or "Get prices")
    p.note:SetText(note and W.C(W.YELLOW, note) or ABOUT[view])
    p.pick:SetShown(chosen ~= nil)
    if chosen then DrawPick(p, chosen) else p.list:SetPoint("BOTTOMRIGHT") end
end

local WAYS = { { 120, "LEFT", flex = true }, { 34, "RIGHT" }, { 54, "RIGHT" }, { 84, "RIGHT" } }
A.Tab({ key = "orders", label = "Crates", order = 14, group = "buy", wide = 380, when = function() return feature.active end,
    build = function(p)
        page = p
        p.views = W.Choice(p, "", { { "crates", "Crates" }, { "writs", "Writs" }, { "handins", "Hand-ins" }, { "mine", "I have" } },
            function() return view end, function(v) view, pick, way, note = v, nil, nil, nil; Draw() end)
        p.views:SetPoint("TOPLEFT", -10, 0)
        p.prices = W.Button(p, "Get prices", 80, 20, Prices)
        p.prices:SetPoint("TOPRIGHT", 0, 0)
        W.Tooltip(p.prices, "Asks the auction house for the price of everything in this list")
        p.note = W.Text(p, 11, 0.6, 0.63, 0.67)
        p.note:SetPoint("TOPLEFT", 0, -26)
        p.note:SetPoint("TOPRIGHT", 0, -26)
        p.list = W.Rows(p, 38, 6)
        p.list:SetPoint("TOPLEFT", 0, -42)
        local d = CreateFrame("Frame", nil, p)
        p.pick = d
        d:SetPoint("BOTTOMLEFT")
        d:SetPoint("BOTTOMRIGHT")
        p.name = W.Text(d, 12, 1, 1, 1)
        p.name:SetPoint("TOPLEFT")
        p.name:SetPoint("TOPRIGHT", -130, 0)
        p.age = W.Text(d, 11, 0.6, 0.63, 0.67)
        p.age:SetPoint("TOPRIGHT")
        p.head = W.ListHeader(d, WAYS, { "", "Have", "", "All of them" })
        p.head:SetPoint("TOPLEFT", 0, -16)
        p.head:SetPoint("TOPRIGHT", 0, -16)
        p.head.first = W.Text(p.head, 11, 0.55, 0.55, 0.55)
        p.head.first:SetPoint("LEFT", 6, 0)
        p.ways = W.List(d, WAYS, 17, 5)
        p.ways:SetPoint("TOPLEFT", 0, -36)
        p.ways:SetPoint("BOTTOMRIGHT", 0, 60)
        p.gives = W.Text(d, 11, 0.6, 0.6, 0.6)
        W.Span(p.gives, d, 0, 28, "BOTTOM", 0)
        p.gives:SetHeight(28)
        p.buy = W.Primary(W.Button(d, "Buy", 200, 24, function(self) if self.next then BuyNext(self.next) end end))
        p.buy:SetPoint("BOTTOMLEFT")
        W.Tooltip(p.buy, "Opens our window with the cheapest ones. You see the price and click again to buy; then the next item.")
        p.shop = W.Button(d, "Shopping list", 100, 24, function(self) if self.missing then ToList(self.missing) end end)
        p.shop:SetPoint("BOTTOMRIGHT")
        W.Tooltip(p.shop, "Puts what you still need on your shopping list")
    end,
    show = function() Draw() end,
    hide = function() if asking then A.Stop(asking); asking = nil end end,
})

local function Soon(f)
    if f.soon or not (page and page:IsVisible()) then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Draw() end)
end

feature = CF:NewFeature("market", {
    key = "crates", page = "buying", label = "Crates, writs and hand-ins",
    tip = "A tab with WoW Forever's waylaid crates and craftsman's writs, and repeatable quests that take crafted or gathered goods: every way to fill each and what it goes for, the cheapest marked, what you have of it, and what it gives. What crates and new writs give is learned when you hand one in.",
    events = {
        QUEST_PROGRESS = OnProgress, QUEST_COMPLETE = OnComplete, QUEST_TURNED_IN = OnTurnedIn, CHAT_MSG_COMBAT_FACTION_CHANGE = OnRep,
        BAG_UPDATE_DELAYED = Soon, GET_ITEM_INFO_RECEIVED = Soon,
    },
    Enable = function(f) f.soon = nil; A.PanelChanged() end,
    Disable = function() asked, turning = nil, nil; A.PanelChanged() end,
})
A.OnPrices(function() if feature.active then Soon(feature) end end)

A.Command("orders", function()
    if not feature.active then return Say("this is off: switch it on in /cf > The market > Buying.") end
    A.OpenTab("orders")
end, "/cf orders (crates, writs and hand-ins)")
