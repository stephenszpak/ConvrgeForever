-- The Market: what's worth gathering, and the prices of a profession's materials.
--
--   A.Gathering (G)
--     G.Kind(itemID)     "herb", "ore", "cloth", "leather" or "fish"; nil for anything else
--     G.Where(itemID)    { { map, name, n, text, lo, hi, item }, ... }, the most common first; nil while herbs and
--                        ore haven't been counted yet
--     G.When(fn)         counts them, a zone at a time so nothing stutters, then fn()
--     G.ZoneTip(z), G.Show(map)    a tooltip for one of those; opens the world map there
--
-- Herbs and ore are counted from Map's known spots. How common the rest is comes from FarmData.lua, and
-- is Classic's. "Worth" is one of each: every spot of a zone gathered once, everything that lives there
-- killed or skinned once, or 100 casts. That compares zones for one kind; it's no gold per hour. What you
-- really made in an hour is in the runs of Loot & Bags' Gold per hour, which are read here and left alone.

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W, Plain = CF.W, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local G = {}
A.Gathering = G

local KINDS = { { "herb", "Herbs" }, { "ore", "Ore" }, { "cloth", "Cloth" }, { "leather", "Leather" }, { "fish", "Fish" } }
local LINE = { herb = 182, ore = 186, leather = 393, fish = 356 }
local WHAT = { herb = "%d spots", ore = "%d spots", cloth = "about %d", leather = "about %d", fish = "%d of 100 casts" }
-- What the money on a row is for: all of it in that zone, once.
local ONCE = { herb = "for every spot, once", ore = "for every spot, once", cloth = "for every kill, once", leather = "for every kill, once", fish = "for 100 casts" }
local MEANS = { herb = "Known spots of it in the zone", ore = "Known spots of it in the zone", cloth = "From everything that lives there, killed once (Classic)",
    leather = "From everything that lives there, skinned once (Classic)", fish = "Of 100 casts on open water (Classic)" }

local items = {}
for _, t in ipairs(CF.MARKET_FARM or {}) do items[t[1]] = { id = t[1], name = t[2], kind = t[3], from = t[4] } end

function G.Kind(id) return items[id] and items[id].kind end

local function MapName(map) return CF.Map.MapName(map) or "Map " .. map end
local function Skill(kind) return LINE[kind] and CF.Map.Skill and CF.Map.Skill(LINE[kind]) or nil end

---------------------------------------------------------------------------
-- Where it is
---------------------------------------------------------------------------
local counts                    -- [node name][map] = spots, once they're counted
local after, counting = {}, false

function G.When(fn)
    if counts then return fn() end
    after[#after + 1] = fn
    if counting then return end
    counting = true
    local N, maps, found, at = CF.Map.Nodes, {}, {}, 0
    for _, continent in ipairs({ 1414, 1415 }) do
        for _, info in ipairs(N and C_Map.GetMapChildrenInfo and C_Map.GetMapChildrenInfo(continent, Enum.UIMapType and Enum.UIMapType.Zone or 3) or {}) do
            if Plain(info.mapID) then maps[#maps + 1] = info.mapID end
        end
    end
    local function Next()
        at = at + 1
        local map = maps[at]
        if map then
            for _, s in ipairs(N.Spots(map)) do
                for _, node in ipairs(s.nodes) do
                    found[node.name] = found[node.name] or {}
                    found[node.name][map] = (found[node.name][map] or 0) + 1
                end
            end
            return C_Timer.After(0.03, function() if not CF.Try("counting herbs and ore", Next) then counting = false end end)
        end
        counting = false
        if #maps > 0 then counts = found end        -- else the game had no answer: ask again next time
        local list = after
        after = {}
        for _, done in ipairs(list) do CF.Try("counting herbs and ore", done) end
    end
    Next()
end

function G.Where(id)
    local item = items[id]
    if not item then return nil end
    if item.where then return item.where end
    local list = {}
    local function Take(map, n, lo, hi)
        if not (lo and hi) and CF.Map.Levels then lo, hi = CF.Map.Levels(map) end
        list[#list + 1] = { map = map, name = MapName(map), n = n, text = WHAT[item.kind]:format(n), lo = lo, hi = hi, item = item }
    end
    if item.kind == "herb" or item.kind == "ore" then
        if not counts then return nil end
        local by = {}
        for name in item.from:gmatch("[^,]+") do
            for map, n in pairs(counts[name] or {}) do by[map] = (by[map] or 0) + n end
        end
        for map, n in pairs(by) do Take(map, n) end
    else
        for part in item.from:gmatch("[^,]+") do
            local map, n, lo, hi = part:match("^(%d+):(%d+):?(%d*)%-?(%d*)$")
            Take(tonumber(map), tonumber(n), tonumber(lo), tonumber(hi))
        end
    end
    table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.map < b.map end)
    item.where = list
    return list
end

-- The skill it takes: for herbs and ore the lowest of what gives it.
local function Needs(item)
    local N, least = CF.Map.Nodes, nil
    if not N or item.kind ~= "herb" and item.kind ~= "ore" then return nil end
    for name in item.from:gmatch("[^,]+") do
        local node = N.Get(name)
        if node then least = min(least or node.skill, node.skill) end
    end
    return least
end

-- Can you get it there? Skinning is Classic's rule: 10 a level from level 10 on, 5 a level from 20 on.
local function Suits(item, z)
    local level = Plain(UnitLevel("player"))
    if type(level) == "number" and z.lo and z.lo > level + 2 then return false end
    if item.kind == "cloth" then return true end
    local rank = Skill(item.kind)
    if not rank then return false end
    if item.kind == "leather" then return z.lo <= (rank >= 100 and rank / 5 or 10 + rank / 10) end
    if item.kind == "fish" then return rank >= (CF.Map.FishingNeed and CF.Map.FishingNeed(z.map) or 0) end
    return rank >= (Needs(item) or 0)
end

function G.Show(map)
    if InCombatLockdown() or not C_Map.OpenWorldMap then return CF.Print("the map can't be opened right now.", M.title) end
    C_Map.OpenWorldMap(map)
end

function G.ZoneTip(z)
    return function(tt)
        local item = z.item
        tt:SetText(A.NameOf(item.id), 1, 1, 1)
        local function Two(a, b) tt:AddDoubleLine(a, b, 0.7, 0.7, 0.7, 1, 1, 1) end
        local price, when = A.PriceOf(item.id)
        Two("Auction house, each", A.Copper(price))
        if when then Two("Price seen", A.Age(when) .. " ago") end
        local usual = A.Average and A.Average(item.id, 14)
        if usual then Two("Usual price", A.Copper(usual)) end
        local skill = Needs(item)
        if skill then Two(item.kind == "herb" and "Herbalism needed" or "Mining needed", tostring(skill)) end
        if item.kind == "fish" and CF.Map.FishingNeed then
            local need = CF.Map.FishingNeed(z.map)
            if need then Two("Fishing at which nothing gets away", tostring(need)) end
        end
        tt:AddLine(MEANS[item.kind], 0.7, 0.7, 0.7, true)
        for i, x in ipairs(G.Where(item.id) or {}) do
            if i > 6 then break end
            tt:AddDoubleLine(x.name .. (x.lo and (x.lo == x.hi and " (%d)" or " (%d-%d)"):format(x.lo, x.hi) or ""), x.text, 0.9, 0.9, 0.9, 1, 1, 1)
        end
        tt:AddLine("Click: map of " .. z.name, 0.4, 0.8, 1)
    end
end

---------------------------------------------------------------------------
-- The Farm page
---------------------------------------------------------------------------
local RUNS = { { 90, "LEFT", flex = true }, { 34, "RIGHT" }, { 50, "RIGHT" }, { 100, "RIGHT" } }
local shown = {}
local farm, reagents

local function Best(item)
    local where = G.Where(item.id)
    if not where then return nil end
    if not farm:Opt("mine") then return where[1] end
    for _, z in ipairs(where) do if Suits(item, z) then return z end end
end

local function Icon(id) return Plain(C_Item.GetItemIconByID(id)) or 134400 end

local DrawFarm
local function MaterialRows(p, kind)
    local rows = {}
    for id, item in pairs(items) do
        if item.kind == kind then
            local z, price = Best(item), A.PriceOf(id)
            if z then
                rows[#rows + 1] = { worth = price and price * z.n or -1, name = item.name, icon = Icon(id), sub = z.name .. ", " .. z.text,
                    value = price and A.Copper(price * z.n) or W.C(W.GREY, "no price"), below = price and ONCE[kind] or "", mark = p.item == id, id = id, map = z.map,
                    cols = { A.NameOf(id), z.name, z.text, price and A.Copper(price * z.n) or W.C(W.GREY, "price not known") },
                    tip = G.ZoneTip(z), onClick = function() p.item, p.map = id, z.map; DrawFarm(p) end }
            end
        end
    end
    table.sort(rows, function(a, b) if a.worth ~= b.worth then return a.worth > b.worth end return a.name < b.name end)
    local most = rows[1] and rows[1].worth or 0
    for _, row in ipairs(rows) do row.bar = most > 0 and row.worth > 0 and row.worth / most or nil end
    return rows
end

-- Your runs from Gold per hour, a line per zone: { zone, runs, secs, total }.
local function RunRows()
    local loot, by, list = CF.modules.loot, {}, {}
    local saved = loot and loot.db and loot.db.farm
    for _, run in ipairs(type(saved) == "table" and saved.history or {}) do
        if type(run) == "table" and (run.secs or 0) >= 300 then     -- a few minutes say nothing about an hour
            local zone = run.zone or "?"
            local z = by[zone]
            if not z then z = { zone = zone, runs = 0, secs = 0, total = 0 }; by[zone] = z; list[#list + 1] = z end
            z.runs, z.secs, z.total = z.runs + 1, z.secs + run.secs, z.total + (run.value or 0) + (run.money or 0)
        end
    end
    for _, z in ipairs(list) do z.hour = z.total / z.secs * 3600 end
    table.sort(list, function(a, b) if a.hour ~= b.hour then return a.hour > b.hour end return a.zone < b.zone end)
    local rows = {}
    for i, z in ipairs(list) do
        rows[i] = { cols = { z.zone, tostring(z.runs), ("%d min"):format(z.secs / 60 + 0.5), A.Copper(z.hour) } }
    end
    return rows
end

-- The spots of a herb or ore in a zone, for the picture of its map.
local COLOR = { herb = { 0.45, 0.9, 0.4 }, ore = { 1, 0.72, 0.3 } }
local function Pins(item, map)
    local N, out = CF.Map.Nodes, {}
    if not (N and COLOR[item.kind]) then return out end
    local mine, c = {}, COLOR[item.kind]
    for name in item.from:gmatch("[^,]+") do mine[name] = true end
    for _, spot in ipairs(N.Spots(map)) do
        for _, node in ipairs(spot.nodes) do
            if mine[node.name] then
                local x, y = CF.Map.ToMap(map, spot[1], spot[2], spot[3])
                if x then out[#out + 1] = { x, y, c[1], c[2], c[3], 6 } end
                break
            end
        end
    end
    return out
end

-- What's picked on the left: its zones, the map of one of them, and its price over time.
local function DrawPlace(p)
    local item = items[p.item or 0]
    p.right:SetShown(item ~= nil)
    if not item then return end
    local id = item.id
    local price = A.PriceOf(id)
    p.icon:SetTexture(Icon(id))
    p.name:SetText(A.NameOf(id))
    local bags, bank, others = CF.Crafts.Have(id)
    local own = bags + bank + others
    p.about:SetText(("%s%s"):format(price and A.Copper(price) .. " each" or "No price known yet",
        own > 0 and ("  ·  you have %d%s"):format(own, price and ", worth " .. A.Copper(price * own) or "") or ""))
    local rows, zone = {}, nil
    for i, z in ipairs(G.Where(id) or {}) do
        if i <= 30 then
            if z.map == p.map then zone = z end
            rows[#rows + 1] = { title = z.name, sub = z.text .. (z.lo and (z.lo == z.hi and ", level %d" or ", level %d-%d"):format(z.lo, z.hi) or ""),
                dim = not Suits(item, z), mark = z.map == p.map, tip = G.ZoneTip(z), onClick = function() p.map = z.map; DrawPlace(p) end }
        end
    end
    p.zones:SetData(rows, "We know no zone for it.")
    -- As big as fits between the header and the graph
    local wide = min(p.right:GetWidth() - 212, (p.right:GetHeight() - 48 - 138) * 1.5)
    p.picture:SetWidth(max(120, wide))
    p.picture:Set(p.map)
    p.picture:Pins(Pins(item, p.map))
    p.where:SetText(zone and MEANS[item.kind] .. "." or "")
    local points = {}
    for _, d in ipairs(A.History and A.History(id) or {}) do if d[2] then points[#points + 1] = { date("%b %d", d[1] * 86400 + 43200), d[2] } end end
    p.plot.title:SetText("Lowest Price Each Day")
    p.plot.empty:SetText("The graph starts once there are prices from two days.")
    p.plot:Set(points, function(v, short) return short and CF.Crafts.Short(v) or A.Copper(v) end)
end

function DrawFarm(p)
    local kind = p.kind
    if p.item and items[p.item].kind ~= kind then p.item, p.map = nil, nil end
    local rows = MaterialRows(p, kind)
    if not p.item and rows[1] then
        p.item, p.map = rows[1].id, rows[1].map
        rows[1].mark = true
    end
    local empty = "Nothing for your skill and level."
    if (kind == "herb" or kind == "ore") and not counts then
        empty = "Counting the known spots of every zone..."
        if not p.waits then
            p.waits = true
            G.When(function() p.waits = nil; if p:IsVisible() and counts then DrawFarm(p) end end)
            if not counting and not counts then empty = "The game doesn't say which zones there are right now." end
        end
        if counts then return DrawFarm(p) end
    elseif farm:Opt("mine") and LINE[kind] and not Skill(kind) then
        empty = ("You haven't learned %s. Switch off the filter above to see it all."):format(CF.Crafts.LineName(LINE[kind]))
    end
    p.list:SetData(rows, empty)
    p.runs:SetData(RunRows(), "No runs of 5 minutes or more yet: Gold per hour in Loot & Bags measures them.")
    p.pick:Select(kind)
    p.mine.Refresh()
    p.loop:SetShown(kind == "herb" or kind == "ore")
    DrawPlace(p)
end

local function BuildFarm(p)
    p.kind = "cloth"
    for _, k in ipairs({ "herb", "ore", "leather" }) do if Skill(k) then p.kind = k break end end
    local side = CreateFrame("Frame", nil, p, "BackdropTemplate")
    side:SetPoint("TOPLEFT")
    side:SetPoint("BOTTOMLEFT")
    side:SetWidth(296)
    W.Flat(side, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    p.pick = W.Tabs(side, KINDS, function(v) p.kind, p.item, p.map = v, nil, nil; DrawFarm(p) end)
    p.pick.tight = true
    p.pick:SetPoint("TOPLEFT", 7, -7)
    p.pick:Place(286)
    p.mine = W.Check(side, "Only for my skill and level", function() return farm:Opt("mine") end, function(v) farm:SetOpt("mine", v) end)
    p.mine:SetPoint("TOPLEFT", 9, -41)
    p.list = W.Rows(side, 40, 6)
    p.list:SetPoint("TOPLEFT", 1, -68)
    p.list:SetPoint("BOTTOMRIGHT", -1, 118)
    p.runHead = W.ListHeader(side, RUNS, { "Your runs in", "Runs", "Time", "Gold per hour" })
    p.runHead:SetPoint("BOTTOMLEFT", 2, 94)
    p.runHead:SetPoint("BOTTOMRIGHT", -2, 94)
    p.runs = W.List(side, RUNS, 18, 5)
    p.runs:SetHeight(90)
    p.runs:SetPoint("BOTTOMLEFT", 2, 2)
    p.runs:SetPoint("BOTTOMRIGHT", -2, 2)

    local f = CreateFrame("Frame", nil, p)
    p.right = f
    f:SetPoint("TOPLEFT", 308, 0)
    f:SetPoint("BOTTOMRIGHT")
    p.icon = f:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(36, 36)
    p.icon:SetPoint("TOPLEFT")
    p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    p.name = W.Text(f, 17, 1, 1, 1)
    p.name:SetPoint("TOPLEFT", 46, 0)
    p.name:SetPoint("TOPRIGHT", -250, 0)
    p.about = W.Text(f, 11, 0.7, 0.73, 0.77)
    p.about:SetPoint("TOPLEFT", 46, -23)
    p.about:SetPoint("TOPRIGHT", -250, -23)
    p.loop = W.Primary(W.Button(f, "Gathering loop here", 136, 26, function()
        local F = CF.Map.Gather and CF.Map.Gather.Farm
        if F then F.Toggle() end
    end))
    p.loop:SetPoint("TOPRIGHT", 0, -4)
    W.Tooltip(p.loop, "Starts or stops a round trip of the spots near where you stand. The same as /cf farm.")
    p.open = W.Button(f, "Open the map", 100, 26, function() if p.map then G.Show(p.map) end end)
    p.open:SetPoint("RIGHT", p.loop, "LEFT", -6, 0)
    p.picture = CF.Map.Picture(f)
    p.picture:SetPoint("TOPLEFT", 0, -46)
    p.zones = W.Rows(f, 34, 6)
    p.zones:SetPoint("TOPLEFT", p.picture, "TOPRIGHT", 8, 0)
    p.zones:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 150)
    p.where = W.Text(f, 10, 0.5, 0.53, 0.57)
    p.where:SetPoint("BOTTOMLEFT", 0, 133)
    p.where:SetPoint("BOTTOMRIGHT", 0, 133)
    p.plot = A.Plot(f)
    p.plot:SetPoint("BOTTOMLEFT")
    p.plot:SetPoint("BOTTOMRIGHT")
    p.plot:SetHeight(126)
    f:SetScript("OnSizeChanged", function() if p:IsVisible() then DrawPlace(p) end end)
end

---------------------------------------------------------------------------
-- The Materials page
---------------------------------------------------------------------------
-- The cheapest way to make one, of the recipes whose costs are all known.
local function Make(id)
    local K, best, with = CF.Crafts, nil, nil
    for _, r in ipairs(K.ByItem(id) or {}) do
        local cost, unknown = K.Cost(r, 1)
        if #unknown == 0 and #r.reagents > 0 then
            local each = cost / max(1, r.makes or 1)
            if not best or each < best then best, with = each, r end
        end
    end
    return best, with
end

local BAGS = 0          -- in place of a profession: what you carry, for any of them
local function ReagentRows(line)
    local K, seen, rows = CF.Crafts, {}, {}
    local list = line ~= BAGS and K.List(line) or {}
    for _, one in ipairs(line == BAGS and K.LINES or {}) do for _, r in ipairs(K.List(one) or {}) do list[#list + 1] = r end end
    for _, r in ipairs(list) do
        for _, g in ipairs(r.reagents) do
            local id = g[1]
            local s = seen[id]
            if s == nil and line == BAGS and (K.Have(id)) == 0 then s = false; seen[id] = false end
            if s then s.used = s.used + 1
            elseif s == nil then
                local market, when = A.PriceOf(id)
                local vendor, made, recipe = K.VendorPrice(id), Make(id)
                local buy = vendor and min(vendor, market or vendor) or market
                local hint, color = "", W.GREY
                if vendor and buy == vendor and not (made and made < vendor) then hint, color = "buy at a vendor", "ffffff"
                elseif made and buy then hint, color = made < buy and "make it" or "buy it", made < buy and W.GREEN or "ffffff"
                elseif made then hint, color = "make it", W.GREEN end
                local save = made and buy and buy - made
                s = { used = 1, sort = buy or made or -1, name = A.NameOf(id), icon = Icon(id), have = (K.Have(id)),
                    value = hint ~= "" and W.C(color, hint:sub(1, 1):upper() .. hint:sub(2)) or "", below = save and math.abs(save) >= 1 and
                        ("%s %s each"):format(A.Copper(math.abs(save)), save > 0 and "cheaper" or "more to make") or "",
                    prices = (buy and "Buy for " .. A.Copper(buy) or "No price yet") .. (made and ", make for " .. A.Copper(made) or ""),
                    cols = { A.NameOf(id), A.Copper(buy), made and A.Copper(made) or "", W.C(color, hint) } }
                s.tip = function(tt)
                    tt:SetItemByID(id)
                    local function Two(a, b) tt:AddDoubleLine(a, b, 0.7, 0.7, 0.7, 1, 1, 1) end
                    Two("Auction house, each", A.Copper(market))
                    if when then Two("Price seen", A.Age(when) .. " ago") end
                    local usual = A.Average and A.Average(id, 14)
                    if usual then Two("Usual price", A.Copper(usual)) end
                    if vendor then Two("Vendor sells it for", A.Copper(vendor)) end
                    if made then
                        local known = K.Known(recipe.id)
                        Two("Materials to make it: " .. recipe.name, A.Copper(made))
                        tt:AddLine(known and "You know it." or known == false and "You don't know that recipe." or K.LineName(recipe.line), 0.7, 0.7, 0.7)
                    end
                    local bags, bank, others = K.Have(id)
                    Two("In your bags, your bank, other characters", ("%d, %d, %d"):format(bags, bank, others))
                    Two("Recipes that use it", tostring(s.used))
                    tt:AddLine("Click: its price chart", 0.4, 0.8, 1)
                end
                s.onClick = function() if A.OpenChart then A.OpenChart(id) end end
                seen[id] = s
                rows[#rows + 1] = s
            end
        end
    end
    for _, s in ipairs(rows) do
        s.title = s.name .. (s.have > 0 and W.C(W.GREY, " x" .. s.have) or "")
        s.sub = ("%s  ·  used in %d recipe%s"):format(s.prices, s.used, s.used == 1 and "" or "s")
    end
    table.sort(rows, function(a, b) if a.sort ~= b.sort then return a.sort > b.sort end return a.name < b.name end)
    return rows
end

local function DrawReagents(p)
    local all, rows, unknown = ReagentRows(p.line), {}, 0
    local text = strtrim(p.text):lower()
    for _, r in ipairs(all) do
        if r.sort < 0 then unknown = unknown + 1 end
        if text == "" or r.name:lower():find(text, 1, true) then rows[#rows + 1] = r end
    end
    p.list:SetData(rows, #all == 0 and (p.line == BAGS and "You carry nothing any recipe we know takes." or "No materials known for it.") or "No material with that in its name.")
    p.note:SetText(unknown > 0 and ("%d of %d have no price yet: scan the auction house to learn them."):format(unknown, #all)
        or ("%d materials, prices for one of each. Making one is its own materials at the same prices."):format(#all))
    p.pick.Refresh()
end

local function BuildReagents(p)
    local K = CF.Crafts
    p.text, p.line = "", K.LINES[1]
    for _, line in ipairs(K.Mine() or {}) do p.line = line break end
    local lines = { { BAGS, "What I carry" } }
    for _, line in ipairs(K.LINES) do lines[#lines + 1] = { line, K.LineName(line) } end
    p.pick = W.Pick(p, "", lines, function() return p.line end, function(v) p.line = v; DrawReagents(p) end)
    p.pick:SetWidth(180)
    p.pick:SetPoint("TOPLEFT", 0, -2)
    p.pick.button:ClearAllPoints()
    p.pick.button:SetPoint("LEFT")
    p.search = W.EditBox(p, 260, "Search a material", function(text) p.text = text; if p.list and p.note then DrawReagents(p) end end)
    p.search:SetPoint("TOPRIGHT")
    p.list = W.Rows(p, 40, 10)
    p.list:SetPoint("TOPLEFT", 0, -34)
    p.list:SetPoint("BOTTOMRIGHT", 0, 22)
    p.note = W.Text(p, 11, 0.6, 0.6, 0.6)
    W.Span(p.note, p, 0, 0, "BOTTOM", 0)
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
farm = CF:NewFeature("market", {
    key = "farmPrices", label = "What's worth gathering", page = "ledger",
    tip = "Herbs, ore, cloth, leather and fish by what they sell for now and how common they are: the best zone for each, for your skill and level, "
        .. "and what you made in an hour in each zone. The amount beside each is for one round of the zone, not for an hour. A click shows where on the map, and its price over time.",
    options = {
        { key = "mine", label = "Only what my skill and level are enough for", default = true },
        { label = "Open", kind = "button", width = 100, click = function() A.OpenBook("farm") end, when = function(f) return f.active end },
    },
    Changed = function() for p, draw in pairs(shown) do if draw == DrawFarm and p:IsVisible() then draw(p) end end end,
})
reagents = CF:NewFeature("market", {
    key = "reagents", label = "Prices of materials", page = "ledger",
    tip = "Everything a profession's recipes need, with its price, and whether making it is cheaper than buying it.",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() A.OpenBook("materials") end, when = function(f) return f.active end },
    },
})

CF.On("PLAYER_LOGIN", function()
    if A.OnPrices then A.OnPrices(function() for p, draw in pairs(shown) do if p:IsVisible() then CF.Try("market page", draw, p) end end end) end
end)

A.Book({ key = "farm", label = "Farm", order = 85, feature = farm, when = function() return farm.active end, build = BuildFarm,
    show = function(p) shown[p] = DrawFarm; DrawFarm(p) end, hide = function(p) shown[p] = nil end })
A.Book({ key = "materials", label = "Materials", order = 90, feature = reagents, when = function() return reagents.active end, build = BuildReagents,
    show = function(p) shown[p] = DrawReagents; DrawReagents(p) end, hide = function(p) shown[p] = nil end })
A.Command("worth", function() A.OpenBook("farm") end, "/cf worth (what's worth gathering)")
A.Command("materials", function() A.OpenBook("materials") end, "/cf materials (prices of a profession's materials)")
