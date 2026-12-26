-- Upgrades & best in slot: the window of /cf bis. What you wear and our pick for every slot, the ranking of one slot,
-- your own list, the way to what you still want, and enchants.
--
--   X.OpenSlot(slot, spec)    opens it on a slot (nil: as it was); the page in the settings while it's off
--   X.OpenLists(tab)          "slots", "route" or "enchants"
--
-- Everything is worked out a little at a time outside of combat; in combat the window stays as it was.

local _, CF = ...
local X, W, Plain = CF.Best, CF.W, CF.Plain
local M = CF.modules.best
local PAGE = "lists"
local BIS = X.BIS
local route, enchants       -- the other two features

local GREEN, GREY, RED = W.GREEN, W.GREY, W.RED
local LEFT, RIGHT = { 1, 2, 3, 15, 5, 9, 16, 17, 18 }, { 10, 6, 7, 8, 11, 12, 13, 14 }
local CELL_W, CELL_H = 212, 44

local win, view             -- view: the spec looked at
local gains = {}            -- [itemID] = percent, "wait" being absent; for the spec looked at
local chosen                -- item picked in the ranking
local Draw

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end
local function Spec() return view or X.Spec() end
local function Name(id)
    local it = X.Describe(id)
    local name = it and it.name or Plain(C_Item.GetItemNameByID(id)) or "Item " .. id
    local c = it and it.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[it.quality]
    return c and c.hex and c.hex .. name .. "|r" or name
end
local function Icon(id) return id and Plain(C_Item.GetItemIconByID(id)) or nil end
local function Gain(p)
    if not p then return "" end
    if math.abs(p) < 0.05 then return W.C(GREY, "same") end
    return W.C(p > 0 and GREEN or RED, ("%+.1f%%"):format(p))
end
local function Sources(tt, id, list)
    list = list or X.Sources(id)
    local classic
    for i, s in ipairs(list) do
        if i > 6 then tt:AddLine(("and %d more"):format(#list - 6), 0.6, 0.6, 0.6) break end
        tt:AddLine(X.SourceText(s), 1, 0.82, 0, true)
        classic = classic or s.classic
    end
    if #list == 0 then tt:AddLine("Nobody has told us where it's from yet.", 0.6, 0.6, 0.6, true) end
    if classic then tt:AddLine("* known from WoW Classic; WoW Forever may differ", 0.6, 0.6, 0.6, true) end
end
local function ItemTip(tt, id)
    tt:SetItemByID(id)
    tt:AddLine(" ")
    Sources(tt, id)
end
-- A shift-click links it in chat, as everywhere
local function Linked(id)
    if not (IsModifiedClick and IsModifiedClick("CHATLINK") and HandleModifiedItemClick) then return false end
    local link = Plain((select(2, C_Item.GetItemInfo(id))))
    return link and HandleModifiedItemClick(link) and true or false
end

---------------------------------------------------------------------------
-- The slots
---------------------------------------------------------------------------
local function NewCell(parent, slot)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(CELL_W, CELL_H)
    W.Flat(b, 0.09, 0.09, 0.09, 1, 0.2, 0.2, 0.2, 1)
    b.slot = slot
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(CELL_H - 10, CELL_H - 10)
    b.icon:SetPoint("TOPLEFT", 5, -5)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.bar = W.AccentTexture(b)
    b.bar:SetPoint("TOPLEFT", 1, -1)
    b.bar:SetPoint("BOTTOMLEFT", 1, 1)
    b.bar:SetWidth(2)
    b.top = W.Text(b, 10, 0.6, 0.6, 0.6)
    b.name = W.Text(b, 12)
    b.under = W.Text(b, 10, 0.6, 0.6, 0.6)
    for i, fs in ipairs({ b.top, b.name, b.under }) do
        fs:SetPoint("TOPLEFT", CELL_H, -4 - (i - 1) * 13)
        fs:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 13)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
    end
    b:SetScript("OnClick", function()
        if b.id and Linked(b.id) then return end
        win.slot, chosen = slot, nil
        Draw()
    end)
    b:SetScript("OnEnter", function(self)
        if not self.id then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        ItemTip(GameTooltip, self.id)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    return b
end

local function WornID(slot) return X.ItemID(X.MyGear()[slot]) end

local function DrawCells()
    local spec = Spec()
    local picks = X.Picks(spec) or X.Picks(spec, function() if win and win:IsShown() then Draw() end end)
    for _, b in ipairs(win.cells) do
        local slot, worn = b.slot, WornID(b.slot)
        local mine = BIS.mine.active and X.Mine.Get(slot, spec)
        local id = mine and mine.target or picks and picks[slot] and picks[slot].item.id
        b.id = id
        b.bar:SetShown(win.slot == slot)
        b.icon:SetTexture(Icon(id or worn) or 134400)
        b.icon:SetDesaturated(not id)
        local place = worn and X.Place(worn, spec)
        b.top:SetText(X.SlotName(slot) .. (mine and mine.target and ", your list" or "") .. (id and worn == id and ": " .. W.C(GREEN, "you wear it")
            or worn and (place and (": you wear number %d"):format(place) or ": you wear another") or ": empty"))
        local two = slot == 17 and not id and picks and picks[16] and picks[16].hand == "two"
        b.name:SetText(id and Name(id) or two and W.C(GREY, "Two-handed weapon") or W.C(GREY, picks and "Nothing known" or "Working it out..."))
        b.under:SetText(id and (X.SourceLine(id) or "Not known where from") or "")
    end
end

---------------------------------------------------------------------------
-- The ranking of one slot
---------------------------------------------------------------------------
local RANK = { { 26, "RIGHT" }, { 150, "LEFT", flex = true }, { 56, "RIGHT" }, { 150, "LEFT" } }

local function RankRows(slot, spec)
    local rows, worn = {}, WornID(slot)
    local mine = BIS.mine.active and X.Mine.Get(slot, spec)
    local onList = {}
    if mine then
        if mine.target then onList[mine.target] = "target" end
        for _, id in ipairs(mine.alts or {}) do onList[id] = "alternative" end
    end
    local listed = {}
    local function Add(id, number, sources)
        listed[id] = true
        local source = sources and sources[1] or X.Sources(id)[1]
        rows[#rows + 1] = {
            cols = { number, (onList[id] and W.C(GREEN, "+ ") or "") .. Name(id) .. (id == worn and W.C(GREY, " (worn)") or ""), Gain(gains[id]),
                source and X.SourceText(source, true) or "?" },
            mark = id == chosen, id = id,
            tip = function(tt)
                ItemTip(tt, id)
                local c = gains[id] and X.Compare(id, spec)
                if c and c.unknown then tt:AddLine("It has an effect we can't weigh.", 0.6, 0.6, 0.6, true) end
                if onList[id] then tt:AddLine(onList[id] == "target" and "It's your target for this slot." or "An alternative on your list.", 0.4, 0.87, 0.4) end
            end,
            onClick = function()
                if Linked(id) then return end
                chosen = id
                Draw()
            end,
        }
    end
    if mine and mine.target then Add(mine.target, "") end
    for _, id in ipairs(mine and mine.alts or {}) do Add(id, "") end
    local list = X.Rank(slot, spec)
    for i, e in ipairs(list) do if not listed[e.item.id] then Add(e.item.id, tostring(i), e.sources) end end
    return rows, list
end

local function DrawRank()
    local slot, spec = win.slot, Spec()
    win.title2:SetText(X.SlotName(slot))
    X.Spread("bis.rank", function() return X.Rank(slot, spec) end, function()
        if not win:IsShown() or win.slot ~= slot then return end
        local rows = RankRows(slot, spec)
        win.rank:SetData(rows, "Nothing we know of for these settings.")
        -- How much each would give takes longer: a few at a time
        local missing
        for _, r in ipairs(rows) do if gains[r.id] == nil then missing = true end end
        if missing and spec == X.Spec() then
            X.Spread("bis.gain", function()
                for _, r in ipairs(rows) do
                    if gains[r.id] == nil then
                        X.Breathe()
                        local c = X.Compare(r.id, spec)
                        gains[r.id] = c and c.percent or false
                    end
                end
            end, function() if win:IsShown() and win.slot == slot then win.rank:SetData((RankRows(slot, spec)), "") end end)
        end
    end)
    local on = chosen ~= nil
    local mine = BIS.mine.active and chosen and X.Mine.Get(slot, spec)
    local has = false
    if mine then
        has = mine.target == chosen
        for _, id in ipairs(mine.alts or {}) do has = has or id == chosen end
    end
    for _, b in ipairs(win.acts) do b:SetAlpha(on and 1 or 0.4) end
    win.target:SetShown(BIS.mine.active)
    win.alt:SetShown(BIS.mine.active)
    win.target.text:SetText(mine and mine.target == chosen and "Take off" or "My target")
    win.alt.text:SetText(has and "Take off" or "Alternative")
end

local function Act(what)
    local id, slot, spec = chosen, win.slot, Spec()
    if not id then return end
    if what == "target" then
        local e = X.Mine.Get(slot, spec)
        if e and e.target == id then X.Mine.Remove(slot, id, spec) else X.Mine.Target(slot, id, spec) end
    elseif what == "alt" then
        local e, on = X.Mine.Get(slot, spec), false
        for _, a in ipairs(e and e.alts or {}) do on = on or a == id end
        if e and (on or e.target == id) then X.Mine.Remove(slot, id, spec) else X.Mine.Alt(slot, id, spec) end
    elseif what == "hide" then
        chosen = nil
        X.Hide(id, true)
        Say(("%s isn't listed any more. The page Best in slot has a button that brings hidden ones back."):format(Name(id)))
    elseif what == "way" then
        for _, s in ipairs(X.Sources(id)) do if s.map or s.place then X.GoTo(s) return end end
        Say(("Nobody has told us where %s is from yet."):format(Name(id)))
    end
end

---------------------------------------------------------------------------
-- The way to what's still wanted
---------------------------------------------------------------------------
local ROUTE = { { 250, "LEFT", flex = true }, { 60, "RIGHT" }, { 250, "LEFT" }, { 90, "RIGHT" } }

local function DrawRoute()
    if not route.active then return win.route:SetData({}, "Switch on \"What to do next\" on the page Best in slot.") end
    X.Route(function(groups)
        if not win:IsShown() then return end
        local rows = {}
        for _, g in ipairs(groups) do
            local p = g.place
            rows[#rows + 1] = {
                cols = { g.name, Gain(g.gain), p and ("level %d to %d, %d players"):format(p.min, p.max, p.size) or "", ("%d item%s"):format(#g.rows, #g.rows == 1 and "" or "s") },
                r = 1, g = 0.82, b = 0,
                tip = function(tt)
                    tt:AddLine(g.name, 1, 0.82, 0)
                    if p then
                        tt:AddLine(table.concat(p.bosses, ", "), 0.8, 0.8, 0.8, true)
                        tt:AddLine("Click for the way to the entrance.", 0.6, 0.6, 0.6)
                    end
                end,
                onClick = function() if p then X.GoToPlace(p) end end,
            }
            for _, r in ipairs(g.rows) do
                rows[#rows + 1] = {
                    cols = { "    " .. Name(r.id) .. W.C(GREY, " (" .. X.SlotName(r.slot) .. ")"), Gain(r.gain), r.source and X.SourceText(r.source, true) or "Not known where",
                        r.runs and ("about %d run%s"):format(math.ceil(r.runs - 0.01), r.runs > 1.01 and "s" or "") or "" },
                    tip = function(tt)
                        ItemTip(tt, r.id)
                        if r.runs then tt:AddLine("One in " .. math.ceil(r.runs - 0.01) .. " on average: it can take many more, and others may want it too.", 0.6, 0.6, 0.6, true) end
                    end,
                    onClick = function()
                        if Linked(r.id) then return end
                        if r.source then X.GoTo(r.source) else Say("Nobody has told us where that is yet.") end
                    end,
                }
            end
        end
        win.route:SetData(rows, "You have all of it, or nothing is known for these settings.")
    end)
end

---------------------------------------------------------------------------
-- Enchants
---------------------------------------------------------------------------
local ENCHANT = { { 90, "LEFT" }, { 200, "LEFT" }, { 220, "LEFT", flex = true }, { 90, "RIGHT" }, { 100, "LEFT" } }

local function EnchantTip(tt, r)
    tt:AddLine(r.best.name, 1, 1, 1)
    for _, stat in ipairs(X.STAT_ORDER) do
        if r.best.stats[stat] then tt:AddLine(("%s: %s"):format((X.STAT_NAMES[stat]:gsub(", 1%%$", " (%%%%)"):gsub("%%%%", "%%")), r.best.stats[stat]), 0.4, 0.87, 0.4) end
    end
    if r.best.needs then tt:AddLine("Needs " .. r.best.needs, 1, 0.82, 0) end
    if r.best.item then
        tt:AddLine("From an item: " .. Name(r.best.item), 0.9, 0.9, 0.9)
        Sources(tt, r.best.item)
    end
    local how = X.EnchantSpell(r.best)
    if how then
        local K = CF.Crafts
        for _, m in ipairs(how.recipe.reagents or {}) do
            local have = Num(C_Item.GetItemCount(m[1], true)) or 0
            local price = CF.Items.Price(m[1])
            tt:AddDoubleLine(("%dx %s"):format(m[2], W.ItemName(m[1])), ("%d there%s"):format(have, price and ", " .. CF.Loot.Money(price * m[2]) or ""),
                0.9, 0.9, 0.9, have >= m[2] and 0.4 or 0.9, have >= m[2] and 0.87 or 0.6, 0.4)
        end
        if how.known then tt:AddLine("You can do it yourself (" .. K.LineName(how.recipe.line) .. ").", 0.4, 0.87, 0.4)
        elseif #how.who > 0 then tt:AddLine("Can do it: " .. table.concat(how.who, ", ", 1, math.min(5, #how.who)), 0.4, 0.87, 0.4, true)
        else tt:AddLine("Nobody you know of can do it yet.", 0.6, 0.6, 0.6) end
    end
    if r.blind then tt:AddLine("What's on it now also does something we can't weigh.", 0.6, 0.6, 0.6, true) end
    tt:AddLine("Not weighed: chances on hit, less threat, run speed.", 0.6, 0.6, 0.6, true)
end

local function DrawEnchants()
    if not enchants.active then return win.enchants:SetData({}, "Switch on \"Planned enchants\" on the page Best in slot.") end
    local rows = {}
    for _, r in ipairs(X.EnchantPlan(Spec())) do
        local done = r.have == r.best.id or r.gain and r.gain <= 0.001
        if not (done and enchants:Opt("missing")) then
            local how = not done and X.EnchantSpell(r.best)
            rows[#rows + 1] = {
                cols = { X.SlotName(r.slot), r.name or W.C(RED, "None"), done and W.C(GREEN, "Good as it is") or r.best.name,
                    not done and (r.blind and "?" or r.best.item and "an item" or "enchanting") or "", how and (how.known and W.C(GREEN, "you") or how.who[1]) or "" },
                tip = function(tt) EnchantTip(tt, r) end,
                onClick = function()
                    local K = CF.Crafts
                    if not r.best.item and K and K.commands and K.commands.crafters and CF.modules.crafts.running then K.commands.crafters(r.best.name) end
                end,
            }
        end
    end
    win.enchants:SetData(rows, "Nothing to add: everything you wear has the best we know, or there's nothing for your level.")
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local PHASES = { { -1, "Raids open now" }, { 0, "Before raids" } }
do
    local raids = {}
    for _, p in ipairs(X.Places()) do if p.raid then raids[#raids + 1] = p end end
    table.sort(raids, function(a, b) return a.order < b.order end)
    for i, p in ipairs(raids) do if i < #raids then PHASES[#PHASES + 1] = { p.order, "Up to " .. p.name } end end
    PHASES[#PHASES + 1] = { 99, "Everything" }
end
local AHEAD = { { 0, "My level" }, { 2, "+2" }, { 5, "+5" }, { 10, "+10" }, { 60, "At 60" } }

local TABS = { { "slots", "Best in slot" }, { "route", "What to do next" }, { "enchants", "Enchants" } }

local waiting
function Draw()
    if not (win and win:IsShown()) then return end
    if InCombatLockdown() then
        win.note:SetText("This waits until combat is over.")
        waiting = true
        return
    end
    local spec = Spec()
    for _, t in ipairs(win.tabs) do t.bar:SetShown(t.key == win.tab); t.text:SetTextColor(1, 1, 1, t.key == win.tab and 1 or 0.6) end
    win.slots:SetShown(win.tab == "slots")
    win.route:SetShown(win.tab == "route"); win.routeHead:SetShown(win.tab == "route")
    win.enchants:SetShown(win.tab == "enchants"); win.enchantHead:SetShown(win.tab == "enchants")
    for _, w in ipairs(win.controls) do w.Refresh() end
    if not spec then
        win.note:SetText("Your spec isn't known yet. Pick one on the page Stat weights.")
        return
    end
    win.note:SetText(("%s. Our own estimates, from the stat weights on the page Stat weights. * known from WoW Classic only."):format(X.SpecLabel(spec)))
    if win.tab == "slots" then
        DrawCells()
        DrawRank()
    elseif win.tab == "route" then DrawRoute()
    else DrawEnchants() end
end
local soon
local function DrawSoon()
    if soon or not (win and win:IsShown()) then return end
    soon = true
    C_Timer.After(0.2, function() soon = nil; Draw() end)
end

local function Make()
    win = CF.Crafts.NewWindow("ConvrgeForeverBestInSlot", "Best in slot", 900, 580)
    win.tab, win.slot, win.tabs, win.controls, win.cells, win.acts = "slots", 1, {}, {}, {}, {}
    local prev
    for _, t in ipairs(TABS) do
        local b = W.Button(win, t[2], 120, 22, function() win.tab = t[1]; Draw() end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", 14, -36) end
        b.key, b.bar = t[1], W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        win.tabs[#win.tabs + 1], prev = b, b
    end
    local f = BIS.list
    local specs = {}
    for i, s in ipairs(X.Specs()) do specs[i] = { s.key, s.name } end
    local function Set(key) return function(v) f:SetOpt(key, v) end end
    local function Get(key) return function() return f:Opt(key) end end
    local spec = W.Pick(win, "Spec", specs, Spec, function(v)
        view = v ~= X.Spec() and v or nil
        wipe(gains)
        Draw()
    end)
    spec:SetPoint("LEFT", prev, "RIGHT", 16, 0)
    local phase = W.Pick(win, "Show", PHASES, Get("phase"), Set("phase"))
    phase:SetPoint("TOPLEFT", 14, -64)
    local ahead = W.Pick(win, "For", AHEAD, Get("ahead"), Set("ahead"))
    ahead:SetPoint("TOPLEFT", 250, -64)
    local pvp = W.Check(win, "PvP gear", Get("pvp"), Set("pvp"))
    pvp:SetPoint("TOPLEFT", 440, -64)
    local solo = W.Check(win, "Only what I can get alone", Get("solo"), Set("solo"))
    solo:SetPoint("TOPLEFT", 550, -64)
    win.controls = { spec, phase, ahead, pvp, solo }

    local s = CreateFrame("Frame", nil, win)
    s:SetPoint("TOPLEFT", 14, -94)
    s:SetPoint("BOTTOMRIGHT", -14, 34)
    win.slots = s
    for col, list in ipairs({ LEFT, RIGHT }) do
        for i, slot in ipairs(list) do
            local b = NewCell(s, slot)
            b:SetPoint("TOPLEFT", (col - 1) * (CELL_W + 6), -(i - 1) * (CELL_H + 5))
            win.cells[#win.cells + 1] = b
        end
    end
    local x = 2 * (CELL_W + 6) + 6
    win.title2 = W.AccentText(s, 13)
    win.title2:SetPoint("TOPLEFT", x, 0)
    win.rankHead = W.ListHeader(s, RANK, { "", "Item", "Gain", "From" })
    win.rankHead:SetPoint("TOPLEFT", x, -18)
    win.rankHead:SetPoint("TOPRIGHT", 0, -18)
    win.rank = W.List(s, RANK, 20, 16)
    win.rank:SetPoint("TOPLEFT", x, -36)
    win.rank:SetPoint("BOTTOMRIGHT", 0, 28)
    local function Button(label, width, what, tip)
        local b = W.Button(s, label, width, 22, function() Act(what) end)
        W.Tooltip(b, tip)
        win.acts[#win.acts + 1] = b
        return b
    end
    win.way = Button("The way there", 104, "way", "Points the way to whoever has it, or to the entrance.")
    win.way:SetPoint("BOTTOMLEFT", x, 0)
    win.hide = Button("Hide", 60, "hide", "Never list this item again.")
    win.hide:SetPoint("LEFT", win.way, "RIGHT", 4, 0)
    win.target = Button("My target", 90, "target", "Put it on your own list as the one you want here, or take it off.")
    win.target:SetPoint("LEFT", win.hide, "RIGHT", 4, 0)
    win.alt = Button("Alternative", 90, "alt", "Put it on your own list as good enough until then, or take it off.")
    win.alt:SetPoint("LEFT", win.target, "RIGHT", 4, 0)

    local function Full(columns, labels)
        local head = W.ListHeader(win, columns, labels)
        head:SetPoint("TOPLEFT", 14, -92)
        head:SetPoint("TOPRIGHT", -14, -92)
        local list = W.List(win, columns, 20, 20)
        list:SetPoint("TOPLEFT", 14, -112)
        list:SetPoint("BOTTOMRIGHT", -14, 34)
        return list, head
    end
    win.route, win.routeHead = Full(ROUTE, { "Place and item", "Gain", "From", "" })
    win.enchants, win.enchantHead = Full(ENCHANT, { "Slot", "Now", "Best we know", "Who", "Can do it" })
    win.note = W.Text(win, 10, 0.6, 0.6, 0.6)
    win.note:SetPoint("BOTTOMLEFT", 14, 12)
    win.note:SetPoint("BOTTOMRIGHT", -14, 12)
    win.note:SetJustifyH("LEFT")
    win.note:SetWordWrap(false)
    win:SetScript("OnShow", function() Draw() end)
    W.ApplySkin()
end

local function Open(tab)
    if not BIS.list.active then CF.Open("best", PAGE) return false end
    if not win then Make() end
    if tab then win.tab = tab end
    if win:IsShown() then Draw() else win:Show() end
    return true
end
X.OpenLists = Open
function X.OpenSlot(slot, spec)
    if not BIS.list.active then CF.Open("best", PAGE) return end
    if not win then Make() end
    if spec and spec ~= view then view = spec ~= X.Spec() and spec or nil; wipe(gains) end
    if slot then win.slot, chosen = slot, nil end
    Open("slots")
end
function X.ListWindow() return win end      -- for tests

X.OnLists(function()
    wipe(gains)
    DrawSoon()
    if BIS.list.active then X.WarmLists(BIS.list) end
end)
X.Mine.OnChange(function() DrawSoon() end)
CF.On("PLAYER_REGEN_ENABLED", function() if waiting then waiting = nil; Draw() end end)

local WORDS = { route = "route", next = "route", enchants = "enchants", enchant = "enchants" }
X.Command("bis", function(rest)
    local tab = WORDS[strtrim(rest or ""):lower()]
    if win and win:IsShown() and not tab then win:Hide() else Open(tab) end
end, "/cf bis (best in slot), /cf bis route, /cf bis enchants")

local key = CreateFrame("Button", "ConvrgeForeverBis", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", function() if win and win:IsShown() then win:Hide() else Open() end end)
_G["BINDING_NAME_CLICK ConvrgeForeverBis:LeftButton"] = "Open best in slot"

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
local D = X.FILTERS
BIS.list = CF:NewFeature("best", {
    key = "bisList", label = "Best in slot", page = PAGE, group = "Lists",
    tip = "A window (/cf bis, and a key binding) with the best we know for every slot, what you wear and where to get the rest. The order is our own estimate "
        .. "from your stat weights, not somebody's list. Where things come from is what WoW Forever's own data says where it does, and WoW Classic's (marked *) where it doesn't.",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() Open() end, when = function(f) return f.active end },
        { key = "phase", label = "Show", kind = "choice", choices = PHASES, default = D.phase,
          tip = "Open now: Onyxia's Lair, Hyjal Summit and The Barrow Deeps, and any other raid you've been in. The rest are in the order of the item level of what drops there." },
        { key = "ahead", label = "Gear for", kind = "choice", choices = AHEAD, default = D.ahead, tip = "Also list what you can wear some levels from now." },
        { key = "pvp", label = "PvP gear, and what battleground reputations sell", default = D.pvp },
        { key = "solo", label = "Only what I can get alone", default = D.solo, tip = "Leaves out dungeons, raids and quests for a group." },
        { key = "crafts", label = "Also what needs a profession I don't have", default = D.crafts },
        { key = "unknown", label = "Also what nobody knows the source of", default = D.unknown, tip = "Much of WoW Forever's new gear. Some of it may not be in the game." },
        { label = "Bring hidden items back", kind = "button", width = 170, click = function()
            if M.char then M.char.hiddenItems = nil end
            X.ForgetLists()
        end },
    },
    Enable = function(f) X.WarmLists(f, 5) end,
    Changed = function() X.ForgetLists() end,
    Disable = function() if win then win:Hide() end end,
})

local function Import()
    W.TextBox("Import a gear list", "Paste the text of a list. It takes the place of your list for that spec.", "", function(text)
        local n, spec = X.Mine.Import(text)
        if not n then return spec end
        Say(("%d items are on your list for %s now."):format(n, X.SpecLabel(spec)))
    end)
end
BIS.mine = CF:NewFeature("best", {
    key = "myList", label = "My own list", page = PAGE, group = "Lists",
    tip = "Pick what you want yourself, a target and alternatives per slot, for each spec. Do it in the window of /cf bis: click an item, then My target or Alternative. "
        .. "What's on it goes before our picks everywhere.",
    options = {
        { label = "Share", kind = "button", width = 80, when = function(f) return f.active and X.Mine.Any() end, click = function()
            W.TextBox("Your gear list", "Press Ctrl+C to copy it.", X.Mine.Export())
        end },
        { label = "Import", kind = "button", width = 80, when = function(f) return f.active end, click = Import },
        { label = "Take over my old wishlist", kind = "button", width = 190, when = function(f) return f.active and X.Mine.Old() ~= nil end,
          tip = "The one from before this section was there, looked up by name.", click = function()
            local n, lost = X.Mine.ImportOld()
            Say(("%d items taken over%s."):format(n, #lost > 0 and ("; not found: " .. table.concat(lost, ", ")) or ""))
        end },
    },
    Enable = function() DrawSoon() end,
    Disable = function() DrawSoon() end,
})

route = CF:NewFeature("best", {
    key = "route", label = "What to do next", page = PAGE, group = "Lists",
    tip = "What you still want, by dungeon, raid, quest or vendor, the place with the most to gain first, and about how many runs a drop takes. A click points the way. "
        .. "It's a page of the window of Best in slot.",
    options = { { label = "Open", kind = "button", width = 100, when = function(f) return f.active and BIS.list.active end, click = function() Open("route") end } },
    Enable = function() DrawSoon() end,
    Disable = function() DrawSoon() end,
})
enchants = CF:NewFeature("best", {
    key = "plannedEnchants", label = "Planned enchants", page = PAGE, group = "Lists",
    tip = "The best enchant, armor kit or arcanum for each piece you wear, by your stat weights, with what it takes and who you know that can do it. "
        .. "It's a page of the window of Best in slot.",
    options = {
        { label = "Open", kind = "button", width = 100, when = function(f) return f.active and BIS.list.active end, click = function() Open("enchants") end },
        { key = "missing", label = "Only where there's something to gain", default = false },
    },
    Enable = function() DrawSoon() end,
    Changed = function() DrawSoon() end,
    Disable = function() DrawSoon() end,
})
