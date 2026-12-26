-- The market: crates, writs and hand-ins. What each takes, what that costs right now with what you
-- have already, and what it gives. The lists are in OrdersData.lua and Turn-ins' own; handing in is
-- Turn-ins' job (or yours).
--
--   crates   "Waylaid Crate: ...": filled with any one of the bundles it lists, then handed in
--   writs    "Craftsman's Writ: ...": starts a quest for a crafted item
--   handins  repeatable quests, ours and those Turn-ins knows, that take something you can buy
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
local floor, max = math.floor, math.max

local feature, page
local Draw
local all                   -- every order, made on first use
local view, pick, note = "crates", nil, nil

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Coins(copper) return CF.Loot.Money(copper) end
local function Say(text) CF.Print(text, "Orders") end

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
    all, rewards = {}, {}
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

-- One bundle: { cost of what's missing (nil: a price is unknown), missing = { { item, n } }, whole = cost of all of it }
local function Bundle(b)
    local out = { cost = 0, whole = 0, missing = {}, needs = b }
    for _, x in ipairs(b) do
        local need, price = max(0, x[2] - Have(x[1])), CF.Items.Price(x[1])
        if need > 0 then
            out.missing[#out.missing + 1] = { x[1], need, price }
            out.cost = price and out.cost and out.cost + price * need or nil
            if not CanBuy(x[1]) then out.bound = true end
        end
        out.whole = price and out.whole and out.whole + price * x[2] or nil
    end
    return out
end

-- The bundle to go for: one you have, else the cheapest whose price is known.
local function Best(o)
    local best, bundles = nil, {}
    for i, b in ipairs(o.bundles) do
        local x = Bundle(b)
        bundles[i] = x
        local function Better()
            if not best then return true end
            if (#x.missing == 0) ~= (#best.missing == 0) then return #x.missing == 0 end
            if #x.missing == 0 then return x.whole and (not best.whole or x.whole < best.whole) end      -- keep the dearer one
            if (x.bound or false) ~= (best.bound or false) then return not x.bound end
            return x.cost and (not best.cost or x.cost < best.cost)
        end
        if Better() then best = x end
    end
    return best, bundles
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
        local best = Best(o)
        local ok
        if view == "mine" then
            -- Crates and writs you hold, and hand-ins you can do now.
            ok = Mine(o) > 0 or o.kind == "handins" and #best.missing == 0
        else ok = o.kind == view end
        -- What can't be bought is a thing for Turn-ins' own page.
        if ok and o.kind == "handins" and best.bound and view ~= "mine" then ok = false end
        if ok and not (o.side and side and o.side ~= side) then out[#out + 1] = { o = o, best = best, mine = Mine(o) } end
    end
    table.sort(out, function(a, b)
        if (a.mine > 0) ~= (b.mine > 0) then return a.mine > 0 end
        local x, y = a.best.cost or math.huge, b.best.cost or math.huge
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
    for _, x in ipairs(b.needs) do
        local have = Have(x[1])
        parts[#parts + 1] = ("%s %s"):format(W.C(have >= x[2] and W.GREEN or W.YELLOW, math.min(have, x[2]) .. "/" .. x[2]), W.ItemName(x[1]))
    end
    return table.concat(parts, ", ")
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
        rows[#rows + 1] = {
            cols = { Label(o), done and "ready" or best.cost and Coins(best.cost) or "?", x.mine > 0 and "have " .. x.mine or "" },
            icon = Plain(C_Item.GetItemIconByID(o.item or best.needs[1] and best.needs[1][1] or 0)) or 134400, sub = NeedText(best),
            value = done and "" or best.cost and Coins(best.cost) or "?", below = x.mine > 0 and "have " .. x.mine or "",
            tag = done and { "Ready", 0.45, 0.85, 0.45 } or nil, mark = o.id == pick,
            tip = function(tt)
                tt:SetText(Label(o), 1, 1, 1)
                tt:AddLine(o.grade, 0.6, 0.6, 0.6)
                local _, bundles = Best(o)
                if #bundles > 1 then tt:AddLine("Any one of these:", 0.6, 0.6, 0.6) end
                for _, b in ipairs(bundles) do tt:AddDoubleLine(NeedText(b), #b.missing == 0 and "ready" or b.cost and Coins(b.cost) or "?", 0.9, 0.9, 0.9, 1, 1, 1) end
                local gives, classic = RewardLines(o)
                if gives[1] then
                    tt:AddLine(classic and "Gave in Classic:" or "Gives:", 0.6, 0.6, 0.6)
                    for _, g in ipairs(gives) do tt:AddLine("  " .. g, 0.9, 0.9, 0.9) end
                else tt:AddLine("What it gives isn't known until you hand one in.", 0.6, 0.6, 0.6, true) end
            end,
            onClick = function() pick = pick ~= o.id and o.id or nil; note = nil; Draw() end,
        }
    end
    p.list:SetData(rows, view == "mine" and "No crates or writs with you, and nothing you could hand in now." or "Nothing here.")
    p.prices.text:SetText(asking and "..." or "Get prices")
    p.note:SetText(note or "")
    p.pick:SetShown(chosen ~= nil)
    if not chosen then return end
    local o, best = chosen.o, chosen.best
    p.name:SetText(Label(o))
    p.need:SetText("Needs " .. NeedText(best))
    local gives, classic = RewardLines(o)
    local text = gives[1] and (classic and "Gave in Classic: " or "Gives ") .. table.concat(gives, ", ") or "What it gives isn't known until you hand one in"
    if o.item and chosen.mine == 0 then
        local price = CF.Items.Price(o.item)
        text = text .. (o.kind == "crates" and ". You don't have this crate" or ". You don't have this writ") .. (price and (", one sells for %s"):format(Coins(price)) or "")
    end
    p.gives:SetText(text .. ".")
    p.shop:SetShown(#best.missing > 0)
    local x = best.missing[1]
    p.buy:SetShown(x ~= nil and CanBuy(x[1]))
    p.buy.next = x
    if x then p.buy.text:SetText(("Buy %d %s"):format(x[2], Plain(C_Item.GetItemNameByID(x[1])) or "of the next")) end
    p.shop.missing = best
end

A.Tab({ key = "orders", label = "Orders", order = 14, group = "buy", when = function() return feature.active end,
    build = function(p)
        page = p
        p.views = W.Choice(p, "", { { "crates", "Crates" }, { "writs", "Writs" }, { "handins", "Hand-ins" }, { "mine", "Mine" } },
            function() return view end, function(v) view, pick, note = v, nil, nil; Draw() end)
        p.views:SetPoint("TOPLEFT", -10, 0)
        p.prices = W.Button(p, "Get prices", 80, 20, Prices)
        p.prices:SetPoint("TOPRIGHT", 0, 0)
        p.note = W.Text(p, 11, 1, 0.8, 0.2)
        p.note:SetPoint("TOPLEFT", 0, -26)
        p.note:SetPoint("TOPRIGHT", 0, -26)
        p.list = W.Rows(p, 38, 6)
        p.list:SetPoint("TOPLEFT", 0, -42)
        p.list:SetPoint("BOTTOMRIGHT", 0, 112)
        local d = CreateFrame("Frame", nil, p)
        p.pick = d
        d:SetHeight(106)
        d:SetPoint("BOTTOMLEFT")
        d:SetPoint("BOTTOMRIGHT")
        p.name = W.Text(d, 12, 1, 1, 1)
        p.name:SetPoint("TOPLEFT")
        p.name:SetPoint("TOPRIGHT")
        p.need = W.Text(d, 11)
        W.Span(p.need, d, 0, 17)
        p.need:SetHeight(26)
        p.gives = W.Text(d, 11, 0.6, 0.6, 0.6)
        W.Span(p.gives, d, 0, 46)
        p.gives:SetHeight(28)
        p.buy = W.Primary(W.Button(d, "Buy", 200, 24, function(self) if self.next then BuyNext(self.next) end end))
        p.buy:SetPoint("BOTTOMLEFT")
        W.Tooltip(p.buy, "Opens our window with the cheapest ones. You see the price and click again to buy; then the next item.")
        p.shop = W.Button(d, "Shopping list", 100, 24, function(self) if self.missing then ToList(self.missing) end end)
        p.shop:SetPoint("BOTTOMRIGHT")
        W.Tooltip(p.shop, "Puts what's missing on your shopping list")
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
    tip = "A tab with WoW Forever's waylaid crates and craftsman's writs, and repeatable quests that take crafted or gathered goods: what filling each costs right now after what you have in your bags and bank, and what it gives. What crates and new writs give is learned when you hand one in.",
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
