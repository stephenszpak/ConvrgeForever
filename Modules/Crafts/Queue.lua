-- Professions: the craft queue, what it takes, buying materials at vendors, and where herbs and ore grow.
--
--   K.Queue (Q), for this character, in the order it was added:
--     Q.Add(spellID, count)     returns false when nobody sees it because the feature is off
--     Q.Remove(spellID, count)  count nil: all of it.   Q.Clear()
--     Q.List()                  { { id = spellID, n }, ... }, a copy
--     Q.Plan()                  steps in the order to make them, with the reagents you make yourself first:
--                               { { r = recipe, n, can = how many right now, auto = true for a reagent } };
--                               and what's missing: { { item, n = to get, bank = waiting in the bank } }
--     Q.Next()                  the first step something can be made of now, or nil
--     Q.Missing()               the second list of Plan
--     Q.Made(spellID), Q.Stopped()   what the game said about crafting, while the feature is off
--     Q.Label(), Q.CraftNext(), Q.ToShopping()   the big button's words, its click, and what's missing on the shopping list
--     Q.Row(step)               a step of the plan as a row: { label, value, icon, tip, click }
--     Q.Look()                  the queue's own window goes where it should be now
--     Q.Amount()                the number in the profession window's own box, at least 1
--   K.Gather: Node(itemID) the names of the herbs or veins it comes from; Zones(itemID, fn) fn({ { map, n } })
--     with most spots first, now or once they're counted; Tip(tooltip, itemID); Open(itemID)
--
-- Crafts, purchases and the profession window opening only ever follow a click, except for what the
-- player lets vendorBuy buy by itself. Saved: char.queue = { { spellID, n }, ... }

local _, CF = ...
local K = CF.Crafts
local M = CF.modules.crafts
local W, Plain = CF.W, CF.Plain
local floor, ceil, max, min = math.floor, math.ceil, math.max, math.min
local Q, G = {}, {}
K.Queue, K.Gather = Q, G

local MOST, DEPTH = 9999, 6
local queue, shop           -- the features
local function InWindow() return K.Workshop and K.Workshop.On() or false end      -- the crafting window has it too
local Soon
local told
local started               -- { id, auto }: what our button began last

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Say(text) CF.Print(text, "Craft queue") end
local function Hint(tt, text) tt:AddLine(text, 0.4, 0.8, 1, true) end

---------------------------------------------------------------------------
-- The queue
---------------------------------------------------------------------------
local steps, lacks          -- the plan, nil once something changed

local function Saved()
    M.char.queue = M.char.queue or {}
    return M.char.queue
end
local function Find(id) for i, e in ipairs(Saved()) do if e[1] == id then return e, i end end end

local function Changed()
    steps = nil
    K.Changed()
    if queue.active then Soon(queue) end
end

function Q.Add(id, n)
    n = floor(tonumber(n) or 1)
    if not K.Get(id) or n < 1 then return false end
    local e = Find(id)
    if e then e[2] = min(MOST, e[2] + n) else table.insert(Saved(), { id, min(MOST, n) }) end
    Changed()
    if queue.active or InWindow() then return true end
    if told and GetTime() - told < 5 then return false end      -- a whole plan may be added at once
    told = GetTime()
    Say(("%s is on the list. Switch on Craft queue in /cf > Professions > Profession Window to see it."):format(K.Get(id).name))
    return false
end
function Q.Remove(id, n)
    local e, i = Find(id)
    if not e then return end
    e[2] = n and e[2] - n or 0
    if e[2] <= 0 then table.remove(Saved(), i) end
    Changed()
end
-- One of them was made: the game says so with the spell.
function Q.Made(spell)
    if not Find(spell) then return end
    -- One made on the way isn't one of those you asked for.
    if not (started and started.id == spell and started.auto) then Q.Remove(spell, 1) end
end
-- Making has stopped.
function Q.Stopped()
    local was = started
    C_Timer.After(1, function() if started == was then started = nil end end)
end
function Q.Clear() M.char.queue = {}; Changed() end
function Q.List()
    local out = {}
    for i, e in ipairs(Saved()) do out[i] = { id = e[1], n = e[2] } end
    return out
end
function Q.Amount()
    if K.StandIn() then return K.Workshop.Amount() end
    local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
    local box = page and page.CreateMultipleInputBox
    return max(1, floor(box and box.GetValue and Num(box:GetValue()) or 1))
end

---------------------------------------------------------------------------
-- What it takes
---------------------------------------------------------------------------
local function CanNow(r, n)
    if K.Known(r.id) == false then return 0 end
    return min(n, K.Makes(r))
end

function Q.Plan()
    if steps then return steps, lacks end
    steps, lacks = {}, {}
    local stock, bank, missing = {}, {}, {}
    local own, useBank = queue:Opt("own"), queue:Opt("bank")
    local function Look(id) if not stock[id] then stock[id], bank[id] = K.Have(id) end end
    local function Lack(id)
        if not missing[id] then missing[id] = { item = id, n = 0, bank = 0 }; lacks[#lacks + 1] = missing[id] end
        return missing[id]
    end
    -- The recipe to make a reagent with: one you know, without a long cooldown, that doesn't need anything
    -- it's for. Best one whose own reagents are there.
    local function Maker(id, path)
        local first
        for _, r in ipairs(K.ByItem(id)) do
            local ok, whole = K.Known(r.id) == true and #r.reagents > 0 and not r.cooldown, true
            for _, g in ipairs(r.reagents) do
                Look(g[1])
                ok, whole = ok and not path[g[1]], whole and stock[g[1]] + (useBank and bank[g[1]] or 0) >= g[2]
            end
            if ok and whole then return r end
            first = first or ok and r or nil
        end
        return first
    end
    local function Make(r, n, auto, path, depth)
        local mine = r.item and not path[r.item]
        if mine then path[r.item] = true end
        for _, g in ipairs(r.reagents) do
            local id, need = g[1], g[2] * n
            Look(id)
            local take = min(need, stock[id])
            stock[id], need = stock[id] - take, need - take
            if need > 0 and useBank and bank[id] > 0 then
                take = min(need, bank[id])
                bank[id], need = bank[id] - take, need - take
                Lack(id).bank = Lack(id).bank + take
            end
            local maker = need > 0 and own and depth < DEPTH and not path[id] and Maker(id, path)
            if maker then
                local crafts = ceil(need / maker.makes)
                Make(maker, crafts, true, path, depth + 1)
                stock[id], need = stock[id] + floor(crafts * maker.makes) - need, 0
            end
            if need > 0 then Lack(id).n = Lack(id).n + need end
        end
        steps[#steps + 1] = { r = r, n = n, auto = auto, can = CanNow(r, n) }
        if mine then path[r.item] = nil end
    end
    for _, e in ipairs(Saved()) do
        local r = K.Get(e[1])
        if r then Make(r, e[2], nil, {}, 1) end
    end
    return steps, lacks
end

function Q.Next()
    for _, s in ipairs((Q.Plan())) do if s.can > 0 then return s end end
end
function Q.Missing() return (select(2, Q.Plan())) end

---------------------------------------------------------------------------
-- Herbs and ore: where they grow
---------------------------------------------------------------------------
-- What the item is called on the map (Map & Travel's list of herbs and veins).
local FROM = {
    [2447] = "Peacebloom", [765] = "Silverleaf", [2449] = "Earthroot", [785] = "Mageroyal", [2450] = "Briarthorn", [3820] = "Stranglekelp",
    [2453] = "Bruiseweed", [3355] = "Wild Steelbloom", [3369] = "Grave Moss", [3356] = "Kingsblood", [3357] = "Liferoot", [3818] = "Fadeleaf",
    [3821] = "Goldthorn", [3358] = "Khadgar's Whisker", [3819] = "Wintersbite", [4625] = "Firebloom", [8831] = "Purple Lotus",
    [8836] = "Arthas' Tears", [8838] = "Sungrass", [8839] = "Blindweed", [8845] = "Ghost Mushroom", [8846] = "Gromsblood",
    [13464] = "Golden Sansam", [13463] = "Dreamfoil", [13465] = "Mountain Silversage", [13466] = "Plaguebloom", [13467] = "Icecap",
    [13468] = "Black Lotus",
    [2770] = "Copper Vein", [2771] = "Tin Vein", [2775] = "Silver Vein,Ooze Covered Silver Vein", [2772] = "Iron Deposit",
    [2776] = "Gold Vein,Ooze Covered Gold Vein", [3858] = "Mithril Deposit,Ooze Covered Mithril Deposit",
    [7911] = "Truesilver Deposit,Ooze Covered Truesilver Deposit", [11370] = "Dark Iron Deposit",
    [10620] = "Small Thorium Vein,Rich Thorium Vein,Ooze Covered Thorium Vein,Ooze Covered Rich Thorium Vein",
    [3340] = "Incendicite Mineral Vein", [4278] = "Lesser Bloodstone Deposit", [5833] = "Indurium Mineral Vein",
}
local spots, waiting        -- [name] = { [map] = how many }, counted once, a zone at a time

function G.Node(id)
    local nodes = CF.Map and CF.Map.Nodes
    if not (FROM[id] and nodes and CF.Map.ZONE_LEVELS) then return nil end
    return { strsplit(",", FROM[id]) }
end

local function Best(names)
    local sum, out = {}, {}
    for _, name in ipairs(names) do for map, n in pairs(spots[name] or {}) do sum[map] = (sum[map] or 0) + n end end
    local level = Num(UnitLevel("player")) or 60
    for map, n in pairs(sum) do
        local lo = CF.Map.Levels(map)
        out[#out + 1] = { map = map, n = n, far = lo and lo > level + 3 or false }
    end
    table.sort(out, function(a, b)          -- zones above you come last
        if a.far ~= b.far then return b.far end
        return a.n > b.n or a.n == b.n and a.map < b.map
    end)
    return out
end

function G.Zones(id, fn)
    local names = G.Node(id)
    if not names then return end
    if spots and not waiting then return fn(Best(names)) end
    if waiting then waiting[#waiting + 1] = function() fn(Best(names)) end return end
    waiting = { function() fn(Best(names)) end }
    spots = {}
    local maps = {}
    for map in pairs(CF.Map.ZONE_LEVELS) do maps[#maps + 1] = map end
    local function One()
        local map = table.remove(maps)
        if not map then
            local todo = waiting
            waiting = nil
            for _, call in ipairs(todo) do CF.Try("crafts", call) end
            return
        end
        local ok, list = CF.Try("crafts", CF.Map.Nodes.Spots, map)
        for _, s in ipairs(ok and list or {}) do
            for _, node in ipairs(s.nodes) do
                spots[node.name] = spots[node.name] or {}
                spots[node.name][map] = (spots[node.name][map] or 0) + 1
            end
        end
        C_Timer.After(0.05, One)
    end
    One()
end

function G.Tip(tt, id)
    if not G.Node(id) then return end
    if not spots or waiting then
        G.Zones(id, function() end)
        return tt:AddLine("Looking up where it grows, hover again in a moment", 0.7, 0.7, 0.7, true)
    end
    G.Zones(id, function(list)
        if #list == 0 then return end
        tt:AddLine("Found most in", 1, 0.82, 0)
        for i = 1, min(4, #list) do
            local lo, hi = CF.Map.Levels(list[i].map)
            tt:AddDoubleLine(CF.Map.MapName(list[i].map) .. (lo and (" (%s)"):format(CF.Map.LevelText(lo, hi)) or ""),
                list[i].n .. (list[i].n == 1 and " spot" or " spots"), 0.9, 0.9, 0.9, 0.7, 0.7, 0.7)
        end
        Hint(tt, "Click: open that map")
    end)
end

function G.Open(id)
    G.Zones(id, function(list)
        if not list[1] or InCombatLockdown() or not C_Map.OpenWorldMap then return end
        C_Map.OpenWorldMap(list[1].map)
    end)
end

---------------------------------------------------------------------------
-- Crafting the next one
---------------------------------------------------------------------------
local function Crafting()
    local trade = select(6, UnitCastingInfo("player"))
    return Plain(trade) == true
end

local function NextLabel()
    local s = Q.Next()
    if not s then return "Nothing to make yet" end
    if K.OpenLine() ~= s.r.line then return "Open " .. K.LineName(s.r.line) end
    if not s.r.item then return "Show " .. s.r.name end
    return ("Make %d %s"):format(s.can, s.r.name)
end

local function CraftNext()
    local U = C_TradeSkillUI
    if InCombatLockdown() then return Say("not in combat.") end
    if Crafting() then return Say("still making the last one.") end
    steps = nil                     -- the bags as they are at the click
    local s = Q.Next()
    if not s then
        return Say(#Saved() == 0 and "it's empty. Alt-click a recipe in the profession window to add it." or "there's nothing you have all the materials for.")
    end
    if K.OpenLine() ~= s.r.line then
        -- One click opens the profession, the next one crafts.
        if not (U.OpenTradeSkill and Plain(U.OpenTradeSkill(s.r.line))) and U.OpenRecipe then U.OpenRecipe(s.r.id) end
        return
    end
    if not s.r.item then            -- an enchant wants something to put it on, which is picked in the window
        U.OpenRecipe(s.r.id)
        return Say("pick what to enchant in the window. It's counted off when it's done.")
    end
    local wait = U.GetRecipeCooldown and Num(U.GetRecipeCooldown(s.r.id))
    if wait and wait > 0 then return Say(("%s is ready again in %s."):format(s.r.name, SecondsToTime and SecondsToTime(wait) or K.Clock(wait))) end
    started = { id = s.r.id, auto = s.auto }
    U.CraftRecipe(s.r.id, s.can)
end
Q.CraftNext = CraftNext

local function ToShopping()
    local L, n, seen = CF.Loot, 0, true
    for _, x in ipairs(Q.Missing()) do
        if x.n > 0 then
            n = n + 1
            seen = select(2, L.AddToShopping(x.item, x.n, K.ItemName(x.item)))
        end
    end
    if n == 0 then return Say("nothing is missing.") end
    Say(("%d %s on your shopping list%s"):format(n, n == 1 and "material is" or "materials are",
        seen and "." or ". Switch on Task list in /cf > Loot & Bags > Tasks to see it."))
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local KEY, SPOT = "crafts.queue", { "TOPRIGHT", "TOPRIGHT", -300, -260 }

local function StepRow(s)
    local r, unknown = s.r, K.Known(s.r.id) == false
    local color = s.can >= s.n and W.GREEN or s.can > 0 and W.YELLOW or W.GREY
    return {
        label = s.auto and W.C(W.GREY, "  first: ") .. r.name or r.name, value = W.C(color, s.can) .. " / " .. s.n,
        icon = r.item and Plain(C_Item.GetItemIconByID(r.item)) or Plain(C_Spell.GetSpellTexture(r.id)) or 134400,
        tip = function(tt)
            tt:SetText(r.name, 1, 1, 1)
            if unknown then tt:AddLine("You haven't learned this.", 1, 0.4, 0.4) end
            if r.item and r.makes ~= 1 then tt:AddLine(("Makes %s at a time"):format(r.makes), 0.7, 0.7, 0.7) end
            for _, g in ipairs(r.reagents) do
                local bags, bank = K.Have(g[1])
                local ok = bags >= g[2] * s.n
                tt:AddDoubleLine(K.ItemName(g[1]), ("%d / %d%s"):format(bags, g[2] * s.n, bank > 0 and not ok and (" (%d in the bank)"):format(bank) or ""),
                    0.9, 0.9, 0.9, ok and 0.4 or 1, ok and 1 or 0.5, 0.4)
            end
            if s.auto then tt:AddLine("One of the materials, and you can make it yourself.", 0.7, 0.7, 0.7)
            else Hint(tt, "Click: one more\nRight-click: one less\nShift + right-click: take it off") end
        end,
        click = not s.auto and function(button)
            if button ~= "RightButton" then Q.Add(r.id, 1) else Q.Remove(r.id, not IsShiftKeyDown() and 1 or nil) end
        end or nil,
    }
end

local function Rows()
    local plan, missing = Q.Plan()
    local rows, seconds = { { label = W.C(W.YELLOW, "Craft queue") } }, 0
    for _, s in ipairs(plan) do
        rows[#rows + 1] = StepRow(s)
        local spell = C_Spell.GetSpellInfo(s.r.id)
        seconds = seconds + s.n * (spell and Num(spell.castTime) or 0) / 1000
    end
    rows[1].value = seconds > 0 and W.C(W.GREY, "about " .. K.Clock(seconds)) or ""
    if #plan == 0 then rows[2] = { label = W.C(W.GREY, "Alt-click a recipe to add it") } end
    if #missing > 0 then rows[#rows + 1] = { label = W.C(W.YELLOW, "Missing") } end
    for _, x in ipairs(missing) do
        rows[#rows + 1] = { label = W.ItemName(x.item), icon = Plain(C_Item.GetItemIconByID(x.item)) or 134400,
            value = (x.n > 0 and tostring(x.n) or "") .. (x.bank > 0 and W.C(W.GREY, (x.n > 0 and " + " or "") .. x.bank .. " in the bank") or ""),
            tip = K.ItemTip(x.item), click = function() K.ItemClick(x.item) end }
    end
    return rows
end

local function Draw(f)
    local open = K.WindowOpen() and not K.StandIn()      -- the crafting window shows it itself
    local show = f.asked or open or f:Opt("show") == "ALWAYS" and #Saved() > 0
    if show then
        f.list:Fill(Rows())
        local text = NextLabel()
        f.craft.text:SetText(text)
        f.craft:SetAlpha(Q.Next() and 1 or 0.5)
        for _, b in ipairs(f.small) do b:SetWidth((f:Opt("width") - 8) / 3) end
    end
    f.list:Show(show)
end
function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.1, function() f.soon = nil; Draw(f) end)
end

-- Beside the profession window while that's open, else where the player put it.
local function Dock(f)
    local frame = f.list.frame
    local panel = CF:Feature("crafts", "recipeInfo")
    panel = panel.active and panel.panel
    if f:Opt("dock") and K.WindowOpen() and not K.StandIn() then
        frame:ClearAllPoints()
        if panel and panel:IsShown() then frame:SetPoint("TOPLEFT", panel, "BOTTOMLEFT", 0, -4)
        else frame:SetPoint("TOPLEFT", ProfessionsFrame, "TOPRIGHT", CF:Feature("crafts", "recipeInfo"):Opt("gap"), 0) end
        f.docked = true
    elseif f.docked then
        f.docked = nil
        local saved = CF.db.layout and CF.db.layout.points and CF.db.layout.points[KEY]
        local pt = saved or SPOT
        frame:ClearAllPoints()
        frame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
    end
end
local function Moved(f) f:After(0.3, function() Dock(f); Draw(f) end) end

Q.Label, Q.Row, Q.ToShopping = NextLabel, StepRow, ToShopping
function Q.Look() if queue.active then Dock(queue); Draw(queue) end end

local function MakeWindow(f)
    f.list = CF.Progress.ListWindow(f, KEY, {
        label = "Craft queue", default = SPOT,
        sample = function() return { { label = W.C(W.YELLOW, "Craft queue") }, { label = "Runecloth Bag", value = "2 / 4", icon = 134400 } } end,
    })
    local frame = f.list.frame
    f.craft = W.Button(frame, "", 100, 24, CraftNext)
    f.craft:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -2)
    f.craft:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -2)
    W.Tooltip(f.craft, "Makes the next thing you have all the materials for. If its profession isn't open, the first click opens it.")
    f.small = {
        W.Button(frame, "Add", 60, 20, function()
            local r = K.WindowOpen() and K.Selected()
            if r then Q.Add(r.id, Q.Amount()) else Say("pick a recipe in the profession window first.") end
        end),
        W.Button(frame, "To list", 60, 20, ToShopping),
        W.Button(frame, "Clear", 60, 20, Q.Clear),
    }
    W.Tooltip(f.small[1], "Adds the recipe that's picked in the profession window, as many as its box says.")
    W.Tooltip(f.small[2], "Puts what's missing on the shopping list of Loot & Bags.")
    for i, b in ipairs(f.small) do
        if i == 1 then b:SetPoint("TOPLEFT", f.craft, "BOTTOMLEFT", 0, -2) else b:SetPoint("LEFT", f.small[i - 1], "RIGHT", 4, 0) end
    end
    W.ApplySkin()
end

queue = CF:NewFeature("crafts", {
    key = "queue", label = "Craft queue", page = "window",
    tip = "A list of what you want to make. Alt-click a recipe in the profession window to add it. One button makes the next thing you have "
        .. "the materials for, and what's missing can go on your shopping list. Herbs and ore show the zones they're found in.",
    options = {
        { key = "own", label = "Make materials myself when I can", default = true, tip = "Bars, cloth bolts and other materials you know how to make come first in the queue." },
        { key = "bank", label = "Count on what's in the bank", default = true, tip = "It isn't missing then, but you still have to fetch it." },
        { key = "show", label = "Show it", kind = "choice", default = "WINDOW",
          choices = { { "WINDOW", "With the game's profession window" }, { "ALWAYS", "While something is on it" } } },
        { key = "dock", label = "Put it beside the profession window", default = true, tip = "Elsewhere it stays where you drag it." },
        { key = "lock", label = "Lock the window", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 180, max = 400, step = 10, big = 50, default = 250 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
    },
    events = {
        TRADE_SKILL_SHOW = Moved,
        TRADE_SKILL_CLOSE = Moved,
        TRADE_SKILL_LIST_UPDATE = Soon,
        GET_ITEM_INFO_RECEIVED = function(f) if f.list.want then Soon(f) end end,
        UNIT_SPELLCAST_SUCCEEDED = function(_, unit, _, spell)
            spell = Plain(unit) == "player" and Num(spell)
            if spell then Q.Made(spell) end
        end,
        UPDATE_TRADESKILL_CAST_STOPPED = Q.Stopped,
    },
    Enable = function(f)
        f.soon, f.asked, steps = nil, nil, nil
        if not f.list then MakeWindow(f) end
        f.list:Style()
        f:Hook(nil, "HandleModifiedItemClick", function()
            if not IsAltKeyDown() or IsShiftKeyDown() or IsControlKeyDown() then return end
            local id = K.UnderMouse()
            if id then Q.Add(id, 1) end
        end)
        Dock(f)
        Draw(f)
    end,
    Changed = function(f) steps = nil; f.list:Style(); Dock(f); Draw(f) end,
    Disable = function(f) started = nil; if f.list then f.list:Show(false) end end,
})
K.OnChange(function() steps = nil; if queue.active then Soon(queue) end end)

K.Command("queue", function(rest)
    if not queue.active then return Say("it's off. Switch it on in /cf > Professions > Profession Window.") end
    if rest:lower() == "clear" then return Q.Clear() end
    queue.asked = not queue.asked or nil
    Draw(queue)
end, "/cf crafts queue (show or hide it), /cf crafts queue clear")

---------------------------------------------------------------------------
-- Reagents at vendors
---------------------------------------------------------------------------
-- What's wanted, from the queue and the shopping list; an item on both is wanted once.
local function Wanted()
    local need, out = {}, {}
    local function Add(id, n)
        if n <= 0 then return end
        if not need[id] then need[id] = { e = { id = id }, missing = 0 }; out[#out + 1] = need[id] end
        need[id].missing = max(need[id].missing, n)
    end
    if shop:Opt("queue") then for _, x in ipairs(Q.Missing()) do Add(x.item, x.n) end end
    if shop:Opt("list") then for _, x in ipairs(CF.Loot.ShoppingMissing()) do Add(x[1], x[2]) end end
    return out
end

local DrawShop
local function Buy(f)
    local V = CF.Loot.Vendor
    if not (f.active and f.open) or f.job or InCombatLockdown() then return end
    if V.Busy() then return Say("something else is still being bought, one moment.") end
    steps = nil
    local plan = V.Plan(Wanted())
    if not f.plan or not V.Same(plan, f.plan) then     -- never pay anything but the price on the button
        DrawShop(f)
        return Say("what you need or what it costs has changed. Look at the button again.")
    end
    if #plan.buy == 0 then return end
    f.sheet:Hide()
    V.Buy(f, plan)
end

function DrawShop(f)
    if f.job then return end
    f.plan = f.open and CF.Loot.Vendor.Plan(Wanted()) or nil
    if not f.plan or #f.plan.buy == 0 then
        f.plan = nil
        if f.sheet then f.sheet:Hide() end
        return
    end
    if not f.sheet then
        f.sheet = K.Sheet(UIParent, 240)
        f.sheet:SetFrameStrata("HIGH")
        f.sheet.foot = 30
        f.sheet.buy = W.Button(f.sheet, "", 100, 22, function() Buy(f) end)
        f.sheet.buy:SetPoint("BOTTOMLEFT", 8, 8)
        f.sheet.buy:SetPoint("BOTTOMRIGHT", -8, 8)
        W.ApplySkin()
    end
    local rows = { { text = "Sold here", header = true } }
    for _, b in ipairs(f.plan.buy) do
        rows[#rows + 1] = { text = b.n .. " " .. W.ItemName(b.o.id), value = K.Short(b.cost), tip = function(tt) tt:SetItemByID(b.o.id) end }
    end
    if f.plan.poor then
        rows[#rows + 1] = { text = W.C(W.YELLOW, "Not all of it: money, bag space or stock"), tip = function(tt)
            tt:SetText("Your money, your bag space or what the vendor has left stops you there.", 1, 1, 1, 1, true)
        end }
    end
    f.sheet.buy.text:SetText("Buy for " .. K.Short(f.plan.cost))
    f.sheet:Fill(rows)
    f.sheet:ClearAllPoints()
    -- Below Everyday's window for buying stacks, which opens at the top.
    if MerchantFrame then f.sheet:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", 6, -180) else f.sheet:SetPoint("CENTER") end
    f.sheet:Show()
end

local function ShopSoon(f)
    if not f.open or f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; DrawShop(f) end)
end

shop = CF:NewFeature("crafts", {
    key = "vendorBuy", label = "Materials at vendors", page = "window", says = "Materials",
    tip = "At a vendor who sells what your craft queue or shopping list lacks, shows it with the price. One click buys what's listed.",
    options = {
        { key = "queue", label = "For the craft queue", default = true },
        { key = "list", label = "For the shopping list of Loot & Bags", default = true },
        { key = "auto", label = "Buy it by itself", default = false, tip = "Only when all of it costs no more than the limit. Hold Shift as you open the vendor to skip it." },
        { key = "limit", label = "Limit for that, in gold", kind = "stepper", min = 1, max = 100, step = 1, big = 10, default = 1, when = function(f) return f:Opt("auto") end },
    },
    events = {
        MERCHANT_SHOW = function(f)
            f.open, steps = true, nil
            f.visit = (f.visit or 0) + 1
            ShopSoon(f)
            local visit, tries = f.visit, 0
            local function Auto()
                if not f.open or f.visit ~= visit or f.job then return end
                tries = tries + 1
                if CF.Loot.Vendor.Busy() then if tries < 20 then f:After(0.5, Auto) end return end
                if f.plan and f.plan.cost <= f:Opt("limit") * 10000 then Buy(f) end
            end
            if f:Opt("auto") and not IsShiftKeyDown() then f:After(0.6, Auto) end
        end,
        MERCHANT_UPDATE = ShopSoon,
        PLAYER_MONEY = ShopSoon,
        GET_ITEM_INFO_RECEIVED = ShopSoon,
        BAG_UPDATE_DELAYED = function(f) steps = nil; ShopSoon(f) end,
        MERCHANT_CLOSED = function(f)
            f.open = nil
            CF.Loot.Vendor.Stop(f, "the vendor closed")
            DrawShop(f)
        end,
    },
    Enable = function(f)
        f.soon, f.job, steps = nil, nil, nil
        f.open = MerchantFrame and MerchantFrame:IsShown() or nil
        ShopSoon(f)
    end,
    Changed = function(f) DrawShop(f) end,
    Disable = function(f)
        f.open, f.job, f.plan = nil, nil, nil
        if f.sheet then f.sheet:Hide() end
    end,
})
function shop.Bought(f) steps = nil; DrawShop(f) end
