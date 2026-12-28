-- Professions: the recipe window, the way to the next skill points and the next rank (page
-- "recipes"). What's known about recipes comes from Recipes.lua.
--
--   K.OpenRecipes(line, text)   the recipe window; nil: the last profession, or your first
--   K.OpenPlan(line)            the skill plan
--   K.Plan(line, from, to, o)   the cheapest way; see below
--   K.Skillup                   the plan's parts, for the crafting window (Workshop.lua): Target(line) the skill to
--                               plan for, Aim(line, skill) sets it, Work(line) the plan or nil, Steps(plan, line) and
--                               Needs(plan) rows for a list, ToList(plan) and ToQueue(plan)
--   K.Nearest(who)              the closest person of a source on your side, or the first one
--
-- Per character in char: planTo[line] = the skill to plan for, rankTold[line] = the cap you were last
-- told about.

local _, CF = ...
local K, W, Plain = CF.Crafts, CF.W, CF.Plain
local M = CF.modules.crafts
local C, GREY, GREEN, RED, YELLOW = W.C, W.GREY, W.GREEN, W.RED, W.YELLOW
local ceil, floor, huge, max, min = math.ceil, math.floor, math.huge, math.max, math.min
local TOP = 300
local OTHER = { 182, 393, 356 }     -- no recipes, but they have ranks

local function Say(msg) CF.Print(msg, "Professions") end
local function Money(copper)
    copper = floor(copper + 0.5)
    if GetMoneyString then return GetMoneyString(copper, true) end
    return ("%dg %ds %dc"):format(copper / 10000, copper / 100 % 100, copper % 100)
end
local function Side()
    local faction = Plain((UnitFactionGroup("player")))
    return faction == "Alliance" and "A" or faction == "Horde" and "H" or nil
end
local function Hex(c) return ("%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end
local function Colored(color, text) return C(Hex(K.COLORS[color]), text) end
local function Icon(r)
    local id = r.item and Plain(C_Item.GetItemIconByID(r.item)) or C_Spell.GetSpellTexture and Plain((C_Spell.GetSpellTexture(r.id)))
    return id and "|T" .. id .. ":14:14:0:0:64:64:5:59:5:59|t " or ""
end
local function Zone(p) return p.map and CF.Map.MapName(p.map) end

function K.Nearest(who)
    local side, best, yards, first = Side(), nil, nil, nil
    for _, p in ipairs(who or {}) do
        if not side or p.side == "B" or p.side == side then
            first = first or p
            local far = p.map and CF.Map.Yards(p.map, p.x, p.y)
            if far and (not yards or far < yards) then best, yards = p, far end
        end
    end
    return best or first, yards
end

local function GoTo(who)
    local p = K.Nearest(who)
    if not p then return false end
    if not p.map or CF.Map.Go(p.map, p.x, p.y, p.name) == false then
        Say("the game takes no waypoint there.")
    else
        Say(("the waypoint is on %s%s."):format(p.name, Zone(p) and " in " .. Zone(p) or ""))
    end
    return true
end

---------------------------------------------------------------------------
-- Words for a source
---------------------------------------------------------------------------
local ORDER = { start = 1, trainer = 2, vendor = 3, quest = 4, drop = 5, item = 6 }
-- The sources of a recipe, those this character can use first.
local function Ranked(r)
    local ok, list = {}, {}
    for _, s in ipairs(K.Reachable(r)) do ok[s] = true end
    for _, s in ipairs(r.sources) do list[#list + 1] = s end
    table.sort(list, function(a, b)
        if (ok[a] or false) ~= (ok[b] or false) then return ok[a] or false end
        if a.kind ~= b.kind then return ORDER[a.kind] < ORDER[b.kind] end
        return (a.item or 0) < (b.item or 0)
    end)
    return list, ok
end

local function Short(s)
    if not s then return "not known" end
    if s.kind == "start" then return "Comes with it" end
    if s.kind == "trainer" then return "Trainer" .. (s.cost and s.cost > 0 and ", " .. Money(s.cost) or "") end
    if s.kind == "vendor" then
        local p = K.Nearest(s.who)
        return p and "Sold by " .. p.name or "Vendor"
    end
    if s.kind == "quest" then return "Quest: " .. (s.from or "?") end
    if s.kind == "drop" then return s.from and "Drops: " .. s.from or "Drops in the world" end
    return "A recipe item"
end

local MANY = 5
local function SourceLines(tt, r)
    local list, ok = Ranked(r)
    if #list == 0 then
        tt:AddLine("Where it's learned isn't known yet. A trainer or vendor that has it is remembered once you've opened their window.", 0.7, 0.7, 0.7, true)
        return
    end
    local classic
    for _, s in ipairs(list) do
        classic = classic or s.old
        local text = Short(s)
        if s.kind == "vendor" and s.cost then text = "Sold for " .. Money(s.cost) .. (s.rep and ", with enough reputation" or "") end
        if s.side then text = text .. (s.side == "A" and " (Alliance)" or " (Horde)") end
        tt:AddLine(text .. (s.old and " *" or ""), ok[s] and 1 or 0.6, ok[s] and 0.82 or 0.6, ok[s] and 0 or 0.6, true)
        if s.item and s.kind ~= "vendor" then tt:AddLine("   " .. W.ItemName(s.item), 1, 1, 1) end
        local side, shown, more = Side(), 0, 0
        for _, p in ipairs(s.who or {}) do
            if not side or p.side == "B" or p.side == side then
                if shown < MANY then
                    shown = shown + 1
                    tt:AddLine("   " .. p.name .. (Zone(p) and ", " .. Zone(p) or ""), 0.8, 0.8, 0.8)
                else more = more + 1 end
            end
        end
        if more > 0 then tt:AddLine(("   and %d more"):format(more), 0.6, 0.6, 0.6) end
    end
    if classic then tt:AddLine("* Known from Classic, not checked for WoW Forever.", 0.6, 0.6, 0.6, true) end
end

local function ReagentLines(tt, r)
    tt:AddLine("Materials (you have / it takes)", 1, 0.82, 0)
    for _, g in ipairs(r.reagents) do
        local bags, bank, others = K.Have(g[1])
        local mine, more = bags + bank, others > 0 and (" (+%d elsewhere)"):format(others) or ""
        tt:AddDoubleLine("   " .. W.ItemName(g[1]), ("%d / %d%s"):format(mine, g[2], more), 1, 1, 1, mine >= g[2] and 0.3 or 1, mine >= g[2] and 1 or 0.4, 0.3)
    end
    local cost, unknown = K.Cost(r)
    if #unknown == 0 then tt:AddDoubleLine("Materials cost", Money(cost), 0.7, 0.7, 0.7, 1, 1, 1)
    elseif #unknown < #r.reagents then tt:AddDoubleLine("Materials cost", ("%s and %d with no known price"):format(Money(cost), #unknown), 0.7, 0.7, 0.7, 1, 1, 1) end
end

---------------------------------------------------------------------------
-- The recipe window
---------------------------------------------------------------------------
local recipeWindow, skillPlan, nextRank
local win
local view = { line = nil, text = "", show = "all" }
local ALL = 0
local SHOW = { { "all", "All" }, { "known", "Known" }, { "unknown", "Not known" }, { "now", "Can learn now" }, { "later", "Can learn later" }, { "fav", "Favorites" } }

local function Points(r)
    if r.guess and not r.yellow then return Colored("grey", r.grey and r.grey or "?") end
    return table.concat({ Colored("orange", r.guess and "?" or r.learn), Colored("yellow", r.yellow or "?"), Colored("green", r.green or "?"), Colored("grey", r.grey or "?") }, " ")
end

-- A recipe can be learned now or later if somebody we know of has it for this character's side.
local function Learnable(r)
    if K.Known(r.id) or #K.Reachable(r) == 0 then return nil end
    local rank = K.Rank(r.line) or 0
    if r.guess then return nil end
    return rank >= r.learn and rank > 0 and "now" or "later"
end

local function Matches(r, text)
    if text == "" or r.name:lower():find(text, 1, true) then return true end
    if r.item then
        local name = Plain(C_Item.GetItemNameByID(r.item))
        if type(name) == "string" and name:lower():find(text, 1, true) then return true end
    end
    return false
end

local function Shown(r, show)
    if show == "all" then return true end
    if show == "fav" then return K.IsFavorite(r.id) end
    if show == "known" then return K.Known(r.id) == true end
    if show == "unknown" then return not K.Known(r.id) end
    return Learnable(r) == show
end

-- The recipes the window lists: { line, text, show }.
function K.Search(v)
    local lines, out = v.line == ALL and K.LINES or { v.line }, {}
    local text = strtrim(v.text or ""):lower()
    for _, line in ipairs(lines) do
        for _, r in ipairs(K.List(line)) do if Matches(r, text) and Shown(r, v.show) then out[#out + 1] = r end end
    end
    if #lines > 1 then table.sort(out, function(a, b) if a.name ~= b.name then return a.name < b.name end return a.id < b.id end) end
    return out
end

local function RowTip(r)
    return function(tt)
        if r.item then tt:SetItemByID(r.item) elseif tt.SetSpellByID then tt:SetSpellByID(r.id) else tt:SetText(r.name, 1, 1, 1) end
        tt:AddLine(" ")
        tt:AddLine(K.LineName(r.line) .. (r.guess and ", the skill to learn it isn't known" or (" %d"):format(r.learn)) .. (r.makes ~= 1 and (", makes %s"):format(r.makes) or ""), 1, 1, 1)
        local rank = K.Rank(r.line)
        local chance = rank and K.Chance(r, rank)
        if chance and chance > 0 and rank >= r.learn then
            tt:AddLine(chance >= 1 and "Always a skill point" or ("About %d%% chance of a skill point (an estimate)"):format(chance * 100 + 0.5), 0.7, 0.9, 0.7, true)
        end
        if r.cooldown then tt:AddLine(("Once every %d hours"):format(r.cooldown / 3600 + 0.5), 0.8, 0.8, 0.8) end
        ReagentLines(tt, r)
        tt:AddLine(" ")
        SourceLines(tt, r)
        tt:AddLine("Click: waypoint to who has it. Right-click: " .. (K.IsFavorite(r.id) and "not a favorite any more" or "favorite"), 0.5, 0.8, 1, true)
    end
end

local function GoToSource(r)
    for _, s in ipairs((Ranked(r))) do
        if s.who and #s.who > 0 and GoTo(s.who) then return end
    end
    Say(("nobody is known to have %s to teach or sell on your side."):format(r.name))
end

local function MyLine()
    local mine = K.Mine()
    return mine[1] or K.LINES[1]
end

local function DrawRecipes()
    if not (win and win:IsShown()) then return end
    local rows, known = {}, 0
    for _, r in ipairs(K.Search(view)) do
        local has, rank = K.Known(r.id), K.Rank(r.line)
        if has then known = known + 1 end
        local color = rank and K.Color(r, rank) or "?"
        rows[#rows + 1] = {
            cols = { (K.IsFavorite(r.id) and C(YELLOW, "* ") or "") .. Icon(r) .. Colored(has and color or rank and color == "red" and "red" or "?", r.name),
                Points(r), has and C(GREEN, "Known") or C(GREY, Short(Ranked(r)[1])) },
            recipe = r, tip = RowTip(r),
        }
    end
    local empty = "No recipe matches."
    if view.show ~= "all" and view.line ~= ALL and not K.Seen(view.line) and K.Rank(view.line) then empty = "Open the profession's own window once: that's where your recipes are read." end
    win.list:SetData(rows, empty)
    local rank, cap = K.Rank(view.line)
    win.count:SetText(("%d recipes, %d known.%s"):format(#rows, known, rank and (" Your skill: %d / %d."):format(rank, cap) or "")
        .. (view.line ~= ALL and rank and not K.Seen(view.line) and C(YELLOW, " Open the profession once so your recipes are known.") or ""))
    win.pick.Refresh()
    win.filter.Refresh()
end

-- A window of ours with a title: both here look the same.
local function MakeFrame(name, title, width, height)
    local w = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    w:Hide()
    w:SetSize(width, height)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, name)
    w.title = W.Text(w, 16, 1, 1, 1, "title")
    w.title:SetPoint("TOPLEFT", 14, -12)
    w.title:SetText(W.Title(title))
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)
    return w
end

local function LineChoices(first)
    local out = { first }
    for _, line in ipairs(K.LINES) do out[#out + 1] = { line, K.LineName(line) } end
    return out
end

local function MakeRecipes()
    local w = MakeFrame("ConvrgeForeverRecipes", "Recipes", 700, 560)
    win = w
    w.pick = W.Pick(w, "Profession", LineChoices({ ALL, "Every profession" }), function() return view.line end, function(v) view.line = v; w.list.offset = 0 end, DrawRecipes)
    w.pick:SetPoint("TOPLEFT", 14, -38)
    w.filter = W.Pick(w, "Show", SHOW, function() return view.show end, function(v) view.show = v; w.list.offset = 0 end, DrawRecipes)
    w.filter:SetPoint("TOPLEFT", 290, -38)
    w.search = W.EditBox(w, 190, "Search a name", function(text)
        view.text = text
        w.list.offset = 0
        DrawRecipes()
    end)
    w.search:SetPoint("TOPRIGHT", -14, -37)
    local columns = { { 300, "LEFT", flex = true }, { 130, "LEFT" }, { 220, "LEFT" } }
    local head = W.ListHeader(w, columns, { "Recipe", "Skill", "From" })
    head:SetPoint("TOPLEFT", 14, -66)
    head:SetPoint("TOPRIGHT", -14, -66)
    w.list = W.List(w, columns, 20, 22)
    w.list:SetPoint("TOPLEFT", 14, -86)
    w.list:SetPoint("TOPRIGHT", -14, -86)
    for _, row in ipairs(w.list.rows) do
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", function(self, button)
            local r = self.item and self.item.recipe
            if not r then return end
            if button == "RightButton" then K.SetFavorite(r.id, not K.IsFavorite(r.id)); DrawRecipes() else GoToSource(r) end
        end)
    end
    w.count = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.count:SetPoint("BOTTOMLEFT", 14, 14)
    w.count:SetPoint("BOTTOMRIGHT", -14, 14)
    w:SetScript("OnShow", DrawRecipes)
end

function K.OpenRecipes(line, text)
    if not recipeWindow.active then return end
    if not win then MakeRecipes() end
    view.line = line or view.line or MyLine()
    if text then
        view.text = strtrim(text)
        win.search:SetText(view.text)
    end
    win.list.offset = 0
    if win:IsShown() then DrawRecipes() else win:Show() end
    W.ApplySkin()
end

---------------------------------------------------------------------------
-- The cheapest way
---------------------------------------------------------------------------
-- What a reagent costs. With no known price, what a vendor pays for one stands in for it, so a
-- way can be picked at all; it's never added to a sum.
local STAND, LEAST, RARE = 4, 20, 4
local function StandIn(item)
    local _, _, quality = C_Item.GetItemInfo(item)
    local each = max(LEAST, (CF.Items.Vendor(item) or 0) * STAND)
    quality = tonumber(Plain(quality)) or 1
    return quality > 1 and each * RARE ^ (quality - 1) or each
end

-- Prices for one run of the plan: buying a reagent, or making it when that's cheaper.
local function Prices(line, canMake)
    local got, making = {}, {}
    local P = {}
    function P.Of(item, depth)
        local p = got[item]
        if p then return p end
        local unit, where = K.Unit(item)
        p = { cost = unit or StandIn(item), known = unit ~= nil }
        if where ~= "vendor" and not making[item] and (depth or 0) < 3 then
            making[item] = true
            for _, r in ipairs(K.ByItem(item)) do
                if r.line == line and not r.cooldown and canMake(r) then
                    local sum, known = 0, true
                    for _, g in ipairs(r.reagents) do
                        local q = P.Of(g[1], (depth or 0) + 1)
                        sum, known = sum + q.cost * g[2], known and q.known
                    end
                    sum = sum / r.makes
                    -- With no price for the thing itself it's made; else the cheaper way.
                    if not p.known and not (p.make and p.cost <= sum) or known and sum < p.cost then p = { cost = sum, known = known, make = r } end
                end
            end
            making[item] = nil
        end
        got[item] = p
        return p
    end
    return P
end

-- What a recipe costs to learn, or nil when it's not to be had that way.
local function Lesson(r, o)
    if K.Known(r.id) then return 0 end
    if r.guess then return nil end
    local best, from
    for _, s in ipairs(K.Reachable(r)) do
        if s.kind == "start" or s.kind == "trainer" and o.trainer or s.kind == "vendor" and o.vendor and not s.rep then
            local cost = s.cost or 0
            if s.kind == "start" then return 0 end
            if not best or cost < best then best, from = cost, s end
        end
    end
    return best, from
end

local NOWAY = 1e9       -- a point nothing gives: only when there's no other way
local TROUBLE, CHANGE = 1, 5     -- copper a craft and a change of recipe count for, so ties go to the simpler way

-- The cheapest way from skill `from` to `to`. o = { trainer, vendor (recipes they have may be learned),
-- sell (what the crafts sell for counts) }. Returns
--   steps   { r, from, to, crafts, learn = the source, or nil when known }, in order; pre = true for
--           reagents made first; gap = true (no r) for points nothing gives
--   need    { { item, count, unit = copper or nil } }, what has to be bought or gathered in all
--   cost, learnCost, sales   copper; unknown = items without a price
function K.Plan(line, from, to, o)
    line = K.Base(line)
    local usable, lesson, source = {}, {}, {}
    for _, r in ipairs(K.List(line)) do
        if not r.cooldown and #r.reagents > 0 and r.yellow and r.grey and r.grey > from and r.learn < to then
            local cost, s = Lesson(r, o)
            if cost then
                usable[#usable + 1] = r
                lesson[r], source[r] = cost, s
            end
        end
    end
    local P = Prices(line, function(r) return K.Known(r.id) == true end)
    local each = {}
    for _, r in ipairs(usable) do
        local sum = TROUBLE
        for _, g in ipairs(r.reagents) do sum = sum + P.Of(g[1]).cost * g[2] end
        if o.sell then
            local auction, vendor = K.Value(r)
            sum = sum - max((auction or 0) * 0.95, vendor or 0)
            -- Never below nothing, or the way with the most crafts would win; the best earner is still first.
            if sum < TROUBLE then sum = TROUBLE / (2 + (TROUBLE - sum) / 100) end
        end
        each[r] = sum
    end

    -- Backwards from the target: go[s] is the cheapest from s on, stay[r] the same while making r at s.
    local go, pick, on = { [to] = 0 }, {}, {}
    local stay = {}
    for s = to - 1, from, -1 do
        go[s], pick[s], on[s] = NOWAY + go[s + 1], false, {}
        for _, r in ipairs(usable) do
            local chance = r.learn <= s and K.Chance(r, s) or 0
            if chance > 0 then
                local after = stay[r]
                on[s][r] = after ~= nil and after <= go[s + 1]
                stay[r] = each[r] / (chance * (r.ups or 1)) + min(after or huge, go[s + 1])
                local all = stay[r] + lesson[r] + CHANGE
                if all < go[s] then go[s], pick[s] = all, r end
            else stay[r] = nil end
        end
    end

    local steps, s = {}, from
    while s < to do
        local r, start, crafts = pick[s], s, 0
        if r then
            local last = steps[#steps]
            repeat
                crafts = crafts + 1 / (K.Chance(r, s) * (r.ups or 1))
                local more = on[s][r]
                s = s + 1
            until s >= to or not more
            if last and last.r == r then last.to, last.exact = s, last.exact + crafts
            else steps[#steps + 1] = { r = r, from = start, to = s, exact = crafts } end
        else
            s = s + 1
            local last = steps[#steps]
            if last and last.gap then last.to = s else steps[#steps + 1] = { gap = true, from = start, to = s } end
        end
    end

    -- What all of it needs, using up what earlier steps made.
    local made, need, order, out = {}, {}, {}, {}
    local plan = { steps = out, need = order, cost = 0, learnCost = 0, sales = 0, unknown = {} }
    local Take
    local function Make(r, crafts, at)
        for _, g in ipairs(r.reagents) do Take(g[1], g[2] * crafts, at) end
    end
    function Take(item, n, at)
        local use = min(n, made[item] or 0)
        if use > 0 then made[item], n = made[item] - use, n - use end
        if n <= 0 then return end
        local make = P.Of(item).make
        if make then
            local crafts = ceil(n / make.makes)
            Make(make, crafts, at)
            local last = out[#out]
            if last and last.pre and last.r == make then last.crafts = last.crafts + crafts
            else out[#out + 1] = { r = make, crafts = crafts, pre = true, from = at, to = at } end
            made[item] = (made[item] or 0) + crafts * make.makes - n
        else
            if not need[item] then need[item] = { item = item, count = 0, unit = K.Unit(item) }; order[#order + 1] = need[item] end
            need[item].count = need[item].count + n
        end
    end
    local learned = {}
    for _, step in ipairs(steps) do
        if step.r then
            step.crafts = max(1, ceil(step.exact - 0.001))
            Make(step.r, step.crafts, step.from)
            if source[step.r] and not learned[step.r] then
                learned[step.r], step.learn = true, source[step.r]
                plan.learnCost = plan.learnCost + lesson[step.r]
            end
            if step.r.item then made[step.r.item] = (made[step.r.item] or 0) + step.crafts * step.r.makes end
        end
        out[#out + 1] = step
    end
    for _, n in ipairs(order) do
        n.count = ceil(n.count - 0.001)
        if n.unit then plan.cost = plan.cost + n.unit * n.count else plan.unknown[#plan.unknown + 1] = n.item end
    end
    for _, step in ipairs(steps) do
        local r = step.r
        local left = r and r.item and made[r.item] or 0
        if left > 0 then
            made[r.item] = 0
            local auction, vendor = CF.Items.Price(r.item), CF.Items.Vendor(r.item)
            plan.sales = plan.sales + max((auction or 0) * 0.95, vendor or 0) * floor(left)
        end
    end
    return plan
end

---------------------------------------------------------------------------
-- The plan's window
---------------------------------------------------------------------------
local pwin, planLine, plan

local function Target(line)
    local rank, cap = K.Rank(line)
    rank, cap = rank or 1, cap or 75
    local set = M.char.planTo and M.char.planTo[line]
    if set and set > rank then return min(TOP, set) end
    if rank < cap then return min(TOP, cap) end
    return min(TOP, cap + 75)
end

-- Bags and bank of this character count; other characters' are only shown.
local function Lacking(n)
    local bags, bank, others = K.Have(n.item)
    return max(0, n.count - bags - bank), bags + bank, others
end

local function NextRankAt(line, cap)
    for _, r in ipairs(K.Ranks(line)) do if r.cap > cap then return r end end
end

local function PlanRows(plan, line)
    local rows, _, cap = {}, K.Rank(line)
    cap = cap or 75
    local function Caps(from)
        while from >= cap and cap < TOP do
            local rank = NextRankAt(line, cap)
            rows[#rows + 1] = { cols = { C(YELLOW, cap), C(YELLOW, "Get the next rank first"), "", rank and rank.cost > 0 and Money(rank.cost) or "" }, who = rank and rank.who,
                tip = function(tt)
                    tt:SetText("The next rank", 1, 1, 1)
                    if rank then
                        tt:AddLine(Short(rank.source), 1, 0.82, 0, true)
                        tt:AddLine(("From skill %d%s. Known from Classic."):format(rank.skill, rank.level > 0 and (" and level %d"):format(rank.level) or ""), 0.8, 0.8, 0.8, true)
                    else tt:AddLine("Where it comes from isn't known.", 0.8, 0.8, 0.8, true) end
                end }
            cap = cap + 75
        end
    end
    for _, s in ipairs(plan.steps) do
        Caps(s.from)
        if s.gap then
            rows[#rows + 1] = { cols = { ("%d-%d"):format(s.from, s.to), C(RED, "Nothing known gives points here"), "", "" }, tip = function(tt)
                tt:SetText("No recipe for these points", 1, 1, 1)
                tt:AddLine("Let it use more: recipes trainers teach or vendors sell. Those that drop, or whose source isn't known, are only used once you know them.", 0.8, 0.8, 0.8, true)
            end }
        else
            local r, from = s.r, s.learn
            local note = s.pre and C(GREY, "made first") or from and C(YELLOW, from.kind == "vendor" and "buy it" or "learn it") or C(GREY, "known")
            rows[#rows + 1] = { cols = { s.pre and "" or ("%d-%d"):format(s.from, s.to), Icon(r) .. Colored(s.pre and "grey" or K.Color(r, s.from), r.name), "x " .. s.crafts, note },
                recipe = r, who = from and from.who, tip = RowTip(r) }
        end
        Caps(s.to - 1)      -- a step can go past the cap: the rank is due on the way
    end
    return rows
end

local function NeedRows(plan)
    local rows = {}
    for _, n in ipairs(plan.need) do
        local lack, have, others = Lacking(n)
        rows[#rows + 1] = {
            cols = { W.ItemName(n.item), ("%d / %d"):format(min(have, n.count), n.count), others > 0 and ("+%d elsewhere"):format(others) or "",
                n.unit and Money(n.unit * n.count) or C(RED, "no price") },
            r = lack == 0 and 0.4 or 0.9, g = 0.9, b = lack == 0 and 0.4 or 0.9, itemID = n.item,
        }
    end
    return rows
end

local function Names(items, most)
    local out = {}
    for i, item in ipairs(items) do
        if i > most then out[#out + 1] = ("%d more"):format(#items - most) break end
        out[#out + 1] = W.ItemName(item)
    end
    return table.concat(out, ", ")
end

local function Work(line, rank, to)
    local f = skillPlan
    return K.Plan(line, min(rank, to), to, { trainer = f:Opt("trainer"), vendor = f:Opt("vendor"), sell = f:Opt("sell") })
end

local drawn = ""        -- what the plan on show was made from: it isn't made again for every loot
local function DrawPlan(bags)
    if not (pwin and pwin:IsShown() and M.char) then return end
    local w, rank, cap = pwin, K.Rank(planLine)
    w.pick.Refresh()
    w.target.Refresh()
    if not rank then
        plan = nil
        w.steps:SetData({}, "You don't have " .. K.LineName(planLine) .. ".")
        w.need:SetData({})
        w.sum:SetText("")
        return
    end
    local to = Target(planLine)
    local f = skillPlan
    local from = table.concat({ planLine, rank, to }, " ")
    if bags == true and plan and from == drawn then w.need:SetData(NeedRows(plan), "Nothing to get.") return end
    drawn = from
    plan = Work(planLine, rank, to)
    w.steps:SetData(PlanRows(plan, planLine), rank >= TOP and "You're at the top." or "Nothing to do.")
    w.need:SetData(NeedRows(plan), "Nothing to get.")
    local text = ("From %d (of %d) to %d, about %s for materials"):format(rank, cap, to, C(YELLOW, Money(plan.cost)))
    if plan.learnCost > 0 then text = text .. (" and %s to learn recipes"):format(Money(plan.learnCost)) end
    if f:Opt("sell") and plan.sales > 0 then text = text .. ("; what you make sells for about %s"):format(Money(plan.sales)) end
    text = text .. "."
    if #plan.unknown > 0 then
        text = text .. " " .. C(RED, ("Not counted, no price known: %s."):format(Names(plan.unknown, 4))) .. " These were compared by what vendors pay for them."
    end
    if not K.Seen(planLine) then text = text .. " " .. C(YELLOW, "Open the profession's window once, so the recipes you know are used.") end
    w.sum:SetText(text)
end

local function ToList(plan)
    local L = CF.Loot
    if not (plan and L and L.AddToShopping) then return end
    local n, seen = 0, true
    for _, need in ipairs(plan.need) do
        local lack = Lacking(need)
        if lack > 0 then
            local _, shown = L.AddToShopping(need.item, lack, Plain(C_Item.GetItemNameByID(need.item)))
            n, seen = n + 1, shown ~= false and seen
        end
    end
    if n == 0 then return Say("you have everything it needs.") end
    Say(("%d kinds of materials are on the shopping list."):format(n) .. (seen and "" or " Switch on Task list in Loot & Bags to see it."))
end

local function ToQueue(plan)
    if not (plan and K.Queue and K.Queue.Add) then return end
    local n, skipped = 0, 0
    for _, s in ipairs(plan.steps) do
        -- The queue works out itself what has to be made first.
        if s.r and not s.pre then
            if K.Known(s.r.id) then K.Queue.Add(s.r.id, s.crafts); n = n + 1 else skipped = skipped + 1 end
        end
    end
    Say(("%d steps are in the craft queue."):format(n) .. (skipped > 0 and (" %d more need a recipe you don't know yet."):format(skipped) or ""))
end

-- The same plan for the crafting window: see the top.
K.Skillup = {
    Target = Target,
    Aim = function(line, v) M.char.planTo = M.char.planTo or {}; M.char.planTo[line] = v end,
    Work = function(line) local rank = K.Rank(line); return rank and Work(line, rank, Target(line)) end,
    Steps = PlanRows, Needs = NeedRows, ToList = ToList, ToQueue = ToQueue, TOP = TOP,
}

local function MakePlan()
    local w = MakeFrame("ConvrgeForeverSkillPlan", "Skill plan", 620, 620)
    pwin = w
    local f = skillPlan
    w.pick = W.Pick(w, "Profession", LineChoices(), function() return planLine end, function(v) planLine = v end, DrawPlan)
    w.pick:SetPoint("TOPLEFT", 14, -38)
    w.target = W.Stepper(w, "Up to", 1, TOP, 5, 25, function() return Target(planLine) end, function(v)
        M.char.planTo = M.char.planTo or {}
        M.char.planTo[planLine] = v
    end, DrawPlan, 50)
    w.target:SetPoint("TOPLEFT", 330, -38)
    w.checks = {}
    local x = 14
    for _, o in ipairs({ { "trainer", "Learn from trainers" }, { "vendor", "Buy recipes" }, { "sell", "Count what crafts sell for" } }) do
        local c = W.Check(w, o[2], function() return f:Opt(o[1]) end, function(v) f:SetOpt(o[1], v) end, nil, DrawPlan)
        c:SetPoint("TOPLEFT", x, -64)
        x = x + 190
        w.checks[#w.checks + 1] = c
    end
    w.sum = W.Text(w, 12)
    W.Span(w.sum, w, 14, 88, nil, 14)
    w.sum:SetHeight(44)
    w.sum:SetJustifyV("TOP")
    local columns = { { 70, "LEFT" }, { 300, "LEFT", flex = true }, { 60, "RIGHT" }, { 110, "RIGHT" } }
    local head = W.ListHeader(w, columns, { "Skill", "Make", "How many", "" })
    head:SetPoint("TOPLEFT", 14, -136)
    head:SetPoint("TOPRIGHT", -14, -136)
    w.steps = W.List(w, columns, 20, 11)
    w.steps:SetPoint("TOPLEFT", 14, -156)
    w.steps:SetPoint("TOPRIGHT", -14, -156)
    for _, row in ipairs(w.steps.rows) do
        row:SetScript("OnClick", function(self)
            local item = self.item
            if not item then return end
            if item.who and #item.who > 0 then GoTo(item.who) elseif item.recipe and not K.Known(item.recipe.id) then GoToSource(item.recipe) end
        end)
    end
    local cols = { { 240, "LEFT", flex = true }, { 90, "RIGHT" }, { 100, "RIGHT" }, { 110, "RIGHT" } }
    local below = W.ListHeader(w, cols, { "Materials", "Have / need", "", "Cost" })
    below:SetPoint("TOPLEFT", 14, -384)
    below:SetPoint("TOPRIGHT", -14, -384)
    w.need = W.List(w, cols, 20, 8)
    w.need:SetPoint("TOPLEFT", 14, -404)
    w.need:SetPoint("TOPRIGHT", -14, -404)
    w.shop = W.Button(w, "Put what's missing on the shopping list", 250, 22, function() ToList(plan) end)
    w.shop:SetPoint("BOTTOMLEFT", 14, 12)
    w.queue = W.Button(w, "Add the steps to the craft queue", 220, 22, function() ToQueue(plan) end)
    w.queue:SetPoint("LEFT", w.shop, "RIGHT", 8, 0)
    w:SetScript("OnShow", function(self)
        self.queue:SetShown(K.Queue and K.Queue.Add and true or false)
        DrawPlan()
    end)
end

function K.OpenPlan(line)
    if not (skillPlan.active and M.char) then return end
    planLine = line and K.Base(line) or planLine or MyLine()
    if not pwin then MakePlan() end
    if pwin:IsShown() then DrawPlan() else pwin:Show() end
    W.ApplySkin()
end

---------------------------------------------------------------------------
-- The next rank, and recipes that opened up
---------------------------------------------------------------------------
local ranks = {}        -- [line] = the skill when last looked
local rankIcon = "Interface\\Icons\\INV_Misc_Book_09"

-- The professions that are close to their cap, or at it: { line, rank, cap, next = the rank to train or nil }.
local function NearCap(within)
    local out = {}
    for _, list in ipairs({ K.LINES, OTHER }) do
        for _, line in ipairs(list) do
            local rank, cap = K.Rank(line)
            if rank and cap < TOP and cap > 1 and rank >= cap - within then
                local n = NextRankAt(line, cap)
                if not n or rank >= n.skill then out[#out + 1] = { line = line, rank = rank, cap = cap, next = n } end
            end
        end
    end
    return out
end

local function RankText(e)
    local text, n = ("%s is at %d of %d."):format(K.LineName(e.line), e.rank, e.cap), e.next
    if not n then return text .. " Where the next rank comes from isn't known." end
    local p = K.Nearest(n.who)
    local level = tonumber(Plain(UnitLevel("player"))) or TOP
    local how = n.source.kind == "quest" and "comes from the quest " .. (n.source.from or "?") or n.source.kind == "vendor" and "comes from a book for " .. Money(n.cost)
        or "costs about " .. Money(n.cost)
    return text .. (" The next rank %s%s%s."):format(how, n.level > level and (", from level %d"):format(n.level) or "",
        p and (": %s%s"):format(p.name, Zone(p) and " in " .. Zone(p) or "") or "")
end

local function Look(f)
    if not (f.active and M.char) then return end
    M.char.rankTold = M.char.rankTold or {}
    local told = M.char.rankTold
    for _, e in ipairs(NearCap(f:Opt("within"))) do
        if told[e.line] ~= e.cap then
            told[e.line] = e.cap
            CF.Alerts.Show({ key = "crafts.rank" .. e.line, text = ("%s %d / %d: time for the next rank"):format(K.LineName(e.line), e.rank, e.cap),
                icon = rankIcon, color = { 1, 0.82, 0.2 }, seconds = 8 })
            Say(RankText(e))
        end
    end
    for _, line in ipairs(K.LINES) do
        local rank = K.Rank(line)
        local before = ranks[line]
        ranks[line] = rank
        if f:Opt("recipes") and rank and before and rank > before and K.Seen(line) then
            local names = {}
            for _, r in ipairs(K.List(line)) do
                if not r.guess and r.learn > before and r.learn <= rank and K.Known(r.id) == false then
                    for _, s in ipairs(K.Reachable(r)) do if s.kind == "trainer" then names[#names + 1] = r.name break end end
                end
            end
            if #names > 0 then
                CF.Alerts.Show({ key = "crafts.learn" .. line, text = #names == 1 and "Your trainer has " .. names[1] or ("Your %s trainer has %d new recipes"):format(K.LineName(line), #names),
                    icon = rankIcon, seconds = 6 })
                if #names > 1 then Say(("%s, new at your trainer: %s."):format(K.LineName(line), table.concat(names, ", "))) end
            end
        end
    end
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
recipeWindow = CF:NewFeature("crafts", {
    key = "recipeWindow", page = "recipes", label = "Recipe window",
    tip = "Every recipe of every profession: what you know, what you could learn, from which skill it still gives points, what it needs and who has it. "
        .. "Open it with /cf recipes, with a name after it to search. A click on a recipe leads to its trainer or vendor.",
    options = {
        { kind = "button", label = "Open the recipes", width = 150, click = function() K.OpenRecipes() end, when = function(f) return f.active end },
        { kind = "note", label = "Your own recipes are read when you open a profession's window." },
    },
    Disable = function() if win then win:Hide() end end,
})

skillPlan = CF:NewFeature("crafts", {
    key = "skillPlan", page = "recipes", label = "Skill plan",
    tip = "The cheapest way to the skill you choose, about how many of each to make, and all the materials for it. The chance of a point is worked out as in Classic, so the numbers are estimates. "
        .. "Prices come from the auction house addons and lists you have. Open it with /cf skillplan.",
    options = {
        { key = "trainer", label = "Use recipes a trainer will teach me", default = true },
        { key = "vendor", label = "Use recipes vendors sell", default = false },
        { key = "sell", label = "Count what the crafts sell for", default = false, tip = "At auction, less the house's 5%, or to a vendor, whichever is more." },
        { kind = "button", label = "Open the plan", width = 150, click = function() K.OpenPlan() end, when = function(f) return f.active end },
    },
    Changed = function() DrawPlan() end,
    Disable = function() if pwin then pwin:Hide() end end,
})

nextRank = CF:NewFeature("crafts", {
    key = "nextRank", page = "recipes", label = "Next rank and new recipes",
    tip = "Tells you when a profession nears its cap and where the next rank is trained, and when a skill point opened up recipes at your trainer.",
    options = {
        { key = "within", label = "Points before the cap", kind = "stepper", min = 0, max = 25, step = 1, big = 5, default = 10 },
        { key = "recipes", label = "New recipes at your trainer", default = true },
        { kind = "button", label = "Waypoint to the next rank", width = 170, tip = "For the profession that's closest to its cap: its trainer, or whoever sells the book.", click = function()
            local best
            for _, e in ipairs(NearCap(TOP)) do if e.next and (not best or e.cap - e.rank < best.cap - best.rank) then best = e end end
            if not (best and GoTo(best.next.who)) then Say("nobody who has a next rank for you is known.") end
        end },
    },
    Enable = function(f)
        for _, line in ipairs(K.LINES) do ranks[line] = K.Rank(line) end
        f:After(5, Look)
    end,
    events = { SKILL_LINES_CHANGED = function(f)
        if f.soon then return end
        f.soon = true
        f:After(1, function() f.soon = nil; Look(f) end)
    end },
    Disable = function(f) f.soon = nil; ranks = {} end,
})

K.OnChange(function(bags)
    if not bags then DrawRecipes() end
    DrawPlan(bags)
end)

local function Off(what)
    Say("switch " .. what .. " on first: it's on this page.")
    CF.Open("crafts", "recipes")
end
K.Command("recipes", function(text)
    if not recipeWindow.active then return Off("Recipe window") end
    text = strtrim(text or "")
    if text ~= "" then return K.OpenRecipes(ALL, text) end
    if win and win:IsShown() then win:Hide() else K.OpenRecipes(nil, "") end
end, "/cf recipes [name]")
K.Command("skillplan", function()
    if not skillPlan.active then return Off("Skill plan") end
    if pwin and pwin:IsShown() then pwin:Hide() else K.OpenPlan() end
end, "/cf skillplan")
