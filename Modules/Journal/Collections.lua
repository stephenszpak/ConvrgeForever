-- Journal & Discovery: the trail to the Cozy Sleeping Bag, and what you've collected: fish caught, herbs and ore
-- gathered, dishes you can cook.
--
--   J.Collected(kind)     kind = "fish" | "herb" | "ore" | "dish": a list of { id, name, icon, have = true or false or
--                         nil (nobody knows), count, where }, and a word on what it goes by when that's switched off
--   J.CollectedIn(map)    the fish, herbs and ore of a zone, the same way (count: anywhere, not only there)
--   J.OpenCollections()   the window
--
-- Nothing is counted here. Fish are Fishing's catch log, herbs and ore are Map & Travel's gathering log, dishes are what
-- Professions has seen of your recipes. WoW Forever has no such journal of its own: this is only a way to look at those.
-- Which fish live where is Classic's; anything else you've caught is added to the list.

local _, CF = ...
local J, T, W = CF.Journal, CF.Map, CF.W
local M = CF.modules.journal
local Plain, Number, DATA = CF.Plain, T.Number, CF.JOURNAL_EXTRAS
local C, GREY = W.C, W.GREY

local function Say(text) CF.Print(text, "Collections") end

---------------------------------------------------------------------------
-- The sleeping bag
---------------------------------------------------------------------------
do
    local S, N = DATA.CAMP, DATA.NAMES
    local function Spot(k) return { S[k][1], S[k][2] / 100, S[k][3] / 100 } end
    local function Trail(side, first, second)
        return {
            key = "sleepingBag", name = "Cozy Sleeping Bag", side = side, item = 211527, new = true,
            note = "Sleep in it for bonus XP, and log out anywhere as if you were at an inn.",
            steps = {
                { quest = 79008, from = Spot(first), at = Spot(second), hint = first == "W" and "Burned-out remains in the "
                    .. "wrecked cart. Next: the burnt tower south of Camp Taurajo."
                    or "Burned-out remains in the burnt tower. Next: the cart by Alexston Farmstead, Westfall." },
                { quest = 79192, from = Spot(second), at = Spot(79192), hint = "The camp in the hills behind Sun Rock "
                    .. "Retreat. Rewards a 12-slot bag." },
                { quest = 79980, from = Spot(79192), at = Spot(79980), hint = "A mound of dirt on the slope below the "
                    .. "path. Drop down carefully." },
                { quest = 79974, from = Spot(79980), at = Spot(79974), hint = "The ledge below the middle of the "
                    .. "Stonewrought Dam." },
                { quest = 79975, from = Spot(79974), at = Spot(79975), hint = "On top of Thoradin's Wall: jump up by the "
                    .. "broken cart and loot the hanging bag." },
                { quest = 79976, from = Spot(79975), at = Spot(79976), hint = "The rolled-up satchel next to it." },
            },
        }
    end
    local use = J.ChainUse
    local bag = CF:NewFeature("journal", {
        key = "sleepingBag", label = "Cozy Sleeping Bag guide", page = "collections",
        tip = "Guides you through its six quests across five zones and tracks your progress. Opens with /cf sleepingbag.",
        options = use.options({ "View steps", function() J.OpenChains("sleepingBag") end }),
        events = use.events(), Disable = use.Disable, Changed = use.Disable,
        Enable = function(f)
            -- With nothing followed yet, that's what it was switched on for.
            if not M.char.attuneFollow then M.char.attuneFollow = "sleepingBag" end
            use.Enable(f)
        end,
    })
    J.AddChain(Trail("A", "W", "B"), bag)
    J.AddChain(Trail("H", "B", "W"), bag)
    J.Command("sleepingbag", function() J.OpenChains("sleepingBag") end, "/cf sleepingbag")
end

---------------------------------------------------------------------------
-- What you've collected
---------------------------------------------------------------------------
local function Caught()
    local F, out = CF.modules.fishing, {}
    for _, s in pairs(F and F.db and F.db.spots or {}) do
        for id, n in pairs(type(s) == "table" and s.items or {}) do out[id] = (out[id] or 0) + n end
    end
    return out, F and F.running
end

local function Gathered()
    local out = {}
    for _, s in ipairs(T.Gather and T.Gather.Own() or {}) do if s.node then out[s.node] = (out[s.node] or 0) + s.count end end
    local log = CF:Feature("map", "gatherLog")
    return out, log and log.active
end

local function ItemName(id)
    local name = Plain(C_Item.GetItemNameByID(id))
    if not name and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    return name or "Item " .. id
end

local zonesOf       -- [fish] = names of the zones
local function Fish(id, caught)
    if not zonesOf then
        zonesOf = {}
        for map, ids in pairs(DATA.FISH) do
            for fish in ids:gmatch("%d+") do
                fish = tonumber(fish)
                zonesOf[fish] = zonesOf[fish] or {}
                table.insert(zonesOf[fish], T.MapName(map) or "Map " .. map)
            end
        end
        for _, list in pairs(zonesOf) do table.sort(list) end
    end
    return { id = id, name = ItemName(id), icon = Plain(C_Item.GetItemIconByID(id)), have = (caught[id] or 0) > 0, count = caught[id] or 0,
        where = zonesOf[id] and table.concat(zonesOf[id], ", ") or "Caught" }
end
local function Node(node, got)
    local N = T.Nodes
    return { key = node.name, name = N.Title(node), icon = N.Icon(node), have = (got[node] or 0) > 0, count = got[node] or 0, skill = node.skill, where = N.Needs(node) or "", kind = node.kind }
end
local function ByName(a, b) return a.name < b.name end

local RAW = { [0] = true, [5] = true, [7] = true }      -- what a fish is; the rest of a catch is chests and boots

function J.Collected(kind)
    local out = {}
    if kind == "fish" then
        local caught, on = Caught()
        local seen = {}
        local function Add(id)
            if seen[id] then return end
            seen[id] = true
            out[#out + 1] = Fish(id, caught)
        end
        for _, ids in pairs(DATA.FISH) do for id in ids:gmatch("%d+") do Add(tonumber(id)) end end
        for id in pairs(caught) do if RAW[select(6, C_Item.GetItemInfoInstant(id)) or -1] then Add(id) end end
        table.sort(out, ByName)
        return out, not on and "Requires the Fishing module to track fish." or nil
    elseif kind == "herb" or kind == "ore" then
        local got, on = Gathered()
        for _, node in ipairs(T.Nodes.list) do if node.kind == kind then out[#out + 1] = Node(node, got) end end
        return out, not on and "Requires Gathering log in Map & Travel to track herbs and ore." or nil
    end
    local K = CF.Crafts
    for _, r in ipairs(K and K.List(185) or {}) do
        out[#out + 1] = { id = r.item, name = r.name, icon = r.item and Plain(C_Item.GetItemIconByID(r.item)), have = K.Known(r.id), skill = r.learn, where = r.learn and "Cooking " .. r.learn or "" }
    end
    table.sort(out, function(a, b) if (a.skill or 0) ~= (b.skill or 0) then return (a.skill or 0) < (b.skill or 0) end return a.name < b.name end)
    return out, K and not K.Rank(185) and "This character doesn't know Cooking." or K and not K.Seen(185) and "Open your "
        .. "Cooking window once to scan your recipes." or nil
end

function J.CollectedIn(map)
    local out, caught, got = {}, Caught(), Gathered()
    for id in (DATA.FISH[map] or ""):gmatch("%d+") do out[#out + 1] = Fish(tonumber(id), caught) end
    table.sort(out, ByName)
    for _, node in ipairs(T.Nodes.Zone(map)) do out[#out + 1] = Node(node, got) end
    return out
end

local function Count(list)
    local n = 0
    for _, e in ipairs(list) do if e.have then n = n + 1 end end
    return n, #list
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local TABS = { { "fish", "Fish" }, { "herb", "Herbs" }, { "ore", "Ore" }, { "dish", "Cooking" }, { "zone", "By zone" } }
local COLS = { { 22, "CENTER" }, { 220, "LEFT" }, { 300, "LEFT", flex = true }, { 60, "RIGHT" } }
local ZONES = { { 170, "LEFT", flex = true }, { 44, "RIGHT" } }
local TICK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:13|t"
local window
local tab, zone, missing = "fish", nil, false

local function Rows(list)
    local rows = {}
    for _, e in ipairs(list) do
        if not (missing and e.have) then
            local dim = e.have == false and 0.6 or nil
            rows[#rows + 1] = { itemID = e.id, r = dim, g = dim, b = dim,
                cols = { e.have and TICK or e.have == nil and C(GREY, "?") or "", (e.icon and "|T" .. e.icon .. ":14|t " or "") .. e.name, e.where or "",
                    (e.count or 0) > 0 and e.count or "" } }
        end
    end
    return rows
end

local function MakeWindow()
    local w = J.SmallWindow("ConvrgeForeverCollections", "Collections", 720, 460)
    w.tabs = W.Choice(w, "", TABS, function() return tab end, function(v) tab = v; w.list.offset = 0; w:Refresh() end)
    w.tabs:SetPoint("TOPLEFT", 4, -40)
    w.only = W.Check(w, "Only missing", function() return missing end, function(v) missing = v; w:Refresh() end)
    w.only:SetPoint("TOPRIGHT", -14, -42)
    w.sum = W.Text(w, 12, 0.8, 0.8, 0.8)
    w.sum:SetPoint("TOPLEFT", 14, -72)
    w.sum:SetPoint("TOPRIGHT", -14, -72)
    w.sum:SetJustifyH("LEFT")
    w.zones = W.List(w, ZONES, 20, 16)
    w.zones:SetPoint("TOPLEFT", 14, -94)
    w.zones:SetPoint("BOTTOMRIGHT", w, "BOTTOMLEFT", 244, 14)
    w.list = W.List(w, COLS, 20, 16)
    function w:Refresh()
        self.tabs.Refresh()
        self.only.Refresh()
        self.zones:SetShown(tab == "zone")
        self.list:ClearAllPoints()
        self.list:SetPoint("TOPLEFT", tab == "zone" and 254 or 14, -94)
        self.list:SetPoint("BOTTOMRIGHT", -14, 14)
        if tab ~= "zone" then
            local list, why = J.Collected(tab)
            local n, all = Count(list)
            self.sum:SetText(("%d of %d%s"):format(n, all, why and "  ·  " .. why or tab == "dish" and "  ·  this character" or "  ·  all your characters"))
            return self.list:SetData(Rows(list), missing and "Collection complete!" or "No data.")
        end
        zone = zone or T.Where()
        local rows, caught = {}, Caught()
        for map, ids in pairs(DATA.FISH) do
            local n, all = 0, 0
            for id in ids:gmatch("%d+") do all = all + 1; if (caught[tonumber(id)] or 0) > 0 then n = n + 1 end end
            rows[#rows + 1] = { mark = map == zone, cols = { T.MapName(map) or "Map " .. map, n .. "/" .. all }, onClick = function() zone = map; w.list.offset = 0; w:Refresh() end }
        end
        table.sort(rows, function(a, b) return a.cols[1] < b.cols[1] end)
        self.zones:SetData(rows)
        local list = zone and J.CollectedIn(zone) or {}
        self.sum:SetText(("Fish by zone. %s: %d of %d fish, herbs and ore, found anywhere."):format(zone and T.MapName(zone) or "No "
            .. "Zone", Count(list)))
        self.list:SetData(Rows(list), missing and #list > 0 and "You've collected everything here." or "No data for this zone.")
    end
    return w
end

function J.OpenCollections()
    if not M.running then return Say("turn on Journal & Discovery first, in /cf > Modules.") end
    window = window or MakeWindow()
    window:Open()
end

---------------------------------------------------------------------------
-- Something you didn't have
---------------------------------------------------------------------------
-- Remembered by ID, never by the name shown: names of items load late, and a fish caught long ago would be new again.
local had
local function Look(f, quiet)
    local now, first = {}, nil
    for _, kind in ipairs({ "fish", "herb", "ore" }) do
        local list = J.Collected(kind)
        for _, e in ipairs(list) do
            if e.have then
                local key = kind .. (e.id or e.key)
                now[key] = true
                if had and not had[key] then first = { e, Count(list) } end
            end
        end
    end
    had = now
    if first and not quiet and f:Opt("first") then
        CF.Alerts.Show({ key = "journal.first", icon = first[1].icon, color = { 0.6, 0.9, 1 }, seconds = 6,
            text = ("First %s: %d of %d"):format(first[1].name, first[2], first[3]) })
    end
    if window and window:IsShown() then window:Refresh() end
end

CF:NewFeature("journal", {
    key = "collections", label = "Collections", page = "collections",
    tip = "Tracks the fish, herbs, ore and Cooking recipes you've collected, overall and by zone. Opens with /cf collections.",
    options = {
        { label = "View all", kind = "button", width = 110, click = function() J.OpenCollections() end },
        { key = "first", label = "Alert me to new collectibles", default = true },
    },
    events = {
        LOOT_CLOSED = function(f)
            if f.soon then return end
            f.soon = true
            f:After(1, function() f.soon = nil; Look(f) end)
        end,
    },
    Enable = function(f) f.soon, had = nil, nil; f:After(5, function() Look(f, true) end) end,
})
J.Command("collections", function() J.OpenCollections() end, "/cf collections")
