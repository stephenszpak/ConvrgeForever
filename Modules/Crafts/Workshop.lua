-- Professions: the crafting window. One wide window in place of the game's: your recipes on the left, the recipe
-- that's picked in the middle, and on the right whether it's worth making, the craft queue and the skill-up plan.
--
--   K.Workshop.On()            the feature is on
--   K.Workshop.Shown()         our window is there in place of the game's (K.StandIn asks this)
--   K.Workshop.Open(line)      opens a profession; nil: the last one. Only from a click
--   K.Workshop.Select(id)      picks a recipe; Selected() the recipe that's picked, Amount() the number in the box,
--                              UnderMouse() the spell ID of the recipe under the mouse in our list
--   K.Workshop.Game(on)        shows the game's window for this visit, or goes back to ours
--
-- The trade skill ends as soon as the game's window is hidden, so that one stays open, out of sight (G.Aside, as
-- with the bank): its own code goes on running, answers Escape and closes everything as always, and ours goes when
-- it goes. Nothing is written into it. It comes to the front for whatever isn't ours to show: the page with all
-- professions, somebody else's recipes, an NPC's, runeforging, the Gamepad interface.
--
-- Saved: db.workshop = { w, h, at = a position, sort, make, points, fav, all = the filters }, and per character
-- char.workshop = { line, pick = { [line] = spellID }, folded = { [line .. ":" .. group] = true } }.

local _, CF = ...
local K = CF.Crafts
local M = CF.modules.crafts
local W, Plain = CF.W, CF.Plain
local C, GREY, GREEN, RED, YELLOW = W.C, W.GREY, W.GREEN, W.RED, W.YELLOW
local floor, ceil, max, min, huge = math.floor, math.ceil, math.max, math.min, math.huge
local X = {}
K.Workshop = X

local feature
local win, list, mid, side              -- the window and its three columns
local line, pick, amount, target = nil, nil, 1, nil
local tab = "worth"
local byChoice, waited = false, nil     -- the game's window was asked for; since when nothing is known about what's open
local worths, cans, held, groups, kinds = {}, {}, {}, {}, {}
local Draw, DrawMake, DrawSide, DrawList, Soon

local HEAD, PAD, GAP = 62, 12, 10
local WIDTH, HEIGHT, LEAST_W, LEAST_H = 1160, 680, 940, 560
local NEVER = "No price yet: scan the auction house to see profit."

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Say(text) CF.Print(text, M.title) end
local function Hint(tt, text) tt:AddLine(text, 0.4, 0.8, 1, true) end
-- A function of the game's trade skill API that may not be there: nil then.
local function Ask(name, ...) local U = C_TradeSkillUI; local fn = U and U[name]; if fn then return Plain((fn(...))) end end
local function Set() M.db.workshop = M.db.workshop or {}; return M.db.workshop end
local function Mine()
    local c = M.char.workshop or {}
    M.char.workshop = c
    c.pick, c.folded = c.pick or {}, c.folded or {}
    return c
end
local function Hex(c) return ("%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end
local function ItemIcon(id) return Plain(C_Item.GetItemIconByID(id)) or 134400 end
local function RecipeIcon(r) return r.item and Plain(C_Item.GetItemIconByID(r.item)) or Plain((C_Spell.GetSpellTexture(r.id))) or 134400 end
local function Percent(chance) return floor(chance * 100 + 0.5) .. "%" end

---------------------------------------------------------------------------
-- What's known about a recipe, kept until something changes
---------------------------------------------------------------------------
local function Bags(id)
    local h = held[id]
    if not h then
        local fn = C_Item.GetItemCount
        local bags = fn and Num(fn(id)) or 0
        h = { bags, max(0, (fn and Num(fn(id, true)) or 0) - bags) }
        held[id] = h
    end
    return h[1], h[2]
end
-- How many can be made now, and with what's in the bank.
local function Can(r)
    local c = cans[r.id]
    if not c then
        local n, all = huge, huge
        for _, g in ipairs(r.reagents) do
            local bags, bank = Bags(g[1])
            n, all = min(n, floor(bags / g[2])), min(all, floor((bags + bank) / g[2]))
        end
        c = n < huge and { n, all } or { 1, 1 }
        cans[r.id] = c
    end
    return c[1], c[2]
end
local function Worth(r)
    worths[r.id] = worths[r.id] or K.Profit(r)
    return worths[r.id]
end

-- "item", "enchant" (goes on something you pick), or "game" for what only the game's window can do; and whether
-- there are extra materials to choose there.
local function Kind(r)
    local k = kinds[r.id]
    if k then return k[1], k[2] end
    local s, types = Ask("GetRecipeSchematic", r.id, false), Enum.TradeskillRecipeType
    local kind, extra = r.item and "item" or "enchant", false
    if type(s) == "table" then
        local what = Num(s.recipeType)
        if what and what == types.Enchant then kind = "enchant"
        elseif what and what ~= types.Item then kind = "game" end
        for _, slot in ipairs(type(s.reagentSlotSchematics) == "table" and s.reagentSlotSchematics or {}) do
            local many = type(slot.reagents) == "table" and #slot.reagents > 1
            if Plain(slot.required) == false then extra = true elseif many then kind = "game" end
        end
        kinds[r.id] = { kind, extra }
    end
    return kind, extra
end

-- The heading the game has a recipe under, and its place among them.
local function Group(r)
    local g = groups[r.id]
    if g then return g[1], g[2] end
    local info = Ask("GetRecipeInfo", r.id)
    local id = type(info) == "table" and Num(info.categoryID)
    local cat = id and Ask("GetCategoryInfo", id)
    local name = type(cat) == "table" and Text(cat.name)
    if name then
        local up = Num(cat.parentCategoryID) and Ask("GetCategoryInfo", cat.parentCategoryID)
        g = { name, (type(up) == "table" and Num(up.uiOrder) or 0) * 1000 + (Num(cat.uiOrder) or 0) }
        groups[r.id] = g
        return g[1], g[2]
    end
    local _, kind, sub = C_Item.GetItemInfoInstant(r.item or 0)
    return r.item and (Text(sub) or Text(kind)) or "Other", 1e6
end

local function Missing(id)
    local out = {}
    for _, q in ipairs(Ask("GetRecipeRequirements", id) or {}) do
        if not Plain(q.met) and Text(q.name) then out[#out + 1] = Text(q.name) end
    end
    return out
end

local function Cooldown(id)
    if not (C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown) then return nil end
    local wait, _, charges = C_TradeSkillUI.GetRecipeCooldown(id)
    wait = Num(wait)
    return wait and wait > 0 and (Num(charges) or 0) == 0 and wait or nil
end

local function Spell(seconds) return SecondsToTime and SecondsToTime(seconds) or K.Clock(seconds) end

local function Took(seconds) return seconds < 60 and max(1, floor(seconds + 0.5)) .. " seconds" or K.Clock(seconds) .. " minutes" end

-- Why it can't be made right now, in words, or nil.
local function Why(r)
    if K.Known(r.id) == false then return "You haven't learned this recipe." end
    local wait = Cooldown(r.id)
    if wait then return "You can make it again in " .. Spell(wait) .. "." end
    local missing = Missing(r.id)
    if #missing > 0 then return "You need: " .. table.concat(missing, ", ") .. "." end
    if Can(r) > 0 then return nil end
    local first, more, banked = nil, 0, true
    for _, g in ipairs(r.reagents) do
        local bags, bank = Bags(g[1])
        if bags < g[2] then
            banked = banked and bags + bank >= g[2]
            if first then more = more + 1 else first = ("%d %s"):format(g[2] - bags, K.ItemName(g[1])) end
        end
    end
    return ("Missing: %s%s%s."):format(first or "materials", more > 0 and (" and %d more"):format(more) or "", banked and first and ", waiting in your bank" or "")
end

---------------------------------------------------------------------------
-- Things to put an enchant on
---------------------------------------------------------------------------
local function Targets(id)
    local out = {}
    for _, guid in ipairs(Ask("GetEnchantItems", id) or {}) do
        local at = Plain(guid) and C_Item.GetItemLocation and C_Item.GetItemLocation(guid)
        local item = at and Num(C_Item.GetItemID(at))
        if item then
            local worn = at.IsEquipmentSlot and at:IsEquipmentSlot() or false
            out[#out + 1] = { guid = guid, at = at, item = item, worn = worn, name = K.ItemName(item) }
        end
    end
    table.sort(out, function(a, b) if a.worn ~= b.worn then return a.worn end return a.name < b.name end)
    return out
end
local function Target(id)
    if not target then return nil end
    for _, t in ipairs(Targets(id)) do if t.guid == target then return t end end
end

local function PickTarget(button)
    local r = X.Selected()
    if not r then return end
    if not (C_TradeSkillUI.GetEnchantItems and MenuUtil and MenuUtil.CreateContextMenu) then return X.Game(true) end
    local all = Targets(r.id)
    if #all == 0 then return Say("nothing you wear or carry takes this enchant.") end
    MenuUtil.CreateContextMenu(button, function(_, root)
        for _, t in ipairs(all) do
            root:CreateButton(("|T%s:16|t %s%s"):format(ItemIcon(t.item), W.ItemName(t.item), t.worn and C(GREY, "  worn") or ""), function()
                target = t.guid
                Draw()
            end)
        end
    end)
end

---------------------------------------------------------------------------
-- Making it: only ever from a click, and everything is looked at again then
---------------------------------------------------------------------------
local function Crafting() return Plain((select(6, UnitCastingInfo("player")))) == true end

local function Make(n)
    local r = X.Selected()
    if not r then return end
    if InCombatLockdown() then return Say("not in combat.") end
    if Crafting() then return Say("still making the last one.") end
    wipe(held); wipe(cans)
    local kind = Kind(r)
    if kind == "game" then return X.Game(true) end
    local why = Why(r)
    if why then DrawMake() return Say(why) end
    if kind == "enchant" then
        if not C_TradeSkillUI.CraftEnchant then return X.Game(true) end
        local t = Target(r.id)
        if not t then return PickTarget(mid.create) end
        return C_TradeSkillUI.CraftEnchant(r.id, 1, {}, t.at)
    end
    C_TradeSkillUI.CraftRecipe(r.id, max(1, min(n, (Can(r)))))
end

---------------------------------------------------------------------------
-- Rows of text for the right side: pooled on a scrolling body
---------------------------------------------------------------------------
-- { text, value, icon, tip, click }, { header = "Words", value }, { note = "a paragraph" } or { gap = height }
local function Lines(body)
    local pool = { rows = {}, used = 0 }
    local function New()
        local r = CreateFrame("Button", nil, body)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r.over = r:CreateTexture(nil, "HIGHLIGHT")
        r.over:SetAllPoints()
        r.over:SetColorTexture(1, 1, 1, 0.06)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(16, 16)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetPoint("LEFT", 2, 0)
        r.value = W.Text(r, 12, 1, 1, 1)
        r.value:SetPoint("RIGHT", -2, 0)
        r.value:SetJustifyH("RIGHT")
        r.text = W.Text(r, 12)
        r.line = W.Divider(r)
        r.line:SetPoint("BOTTOMLEFT")
        r.line:SetPoint("BOTTOMRIGHT")
        r:SetScript("OnClick", function(self, button) if self.item.click then GameTooltip:Hide(); self.item.click(button) end end)
        r:SetScript("OnEnter", function(self)
            if not self.item.tip then return W.ShowTruncated(self, { self.text }) end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            CF.Try("crafts tooltip", self.item.tip, GameTooltip)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", GameTooltip_Hide)
        pool.rows[#pool.rows + 1] = r
        return r
    end
    function pool:Start() self.used = 0 end
    function pool:Stop() for i = self.used + 1, #self.rows do self.rows[i]:Hide() end end
    function pool:Put(y, item)
        if item.gap then return y + item.gap end
        self.used = self.used + 1
        local r = self.rows[self.used] or New()
        r.item = item
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.icon:SetShown(item.icon ~= nil)
        r.icon:SetTexture(item.icon)
        r.value:SetText(item.value or "")
        r.line:SetShown(item.header ~= nil)
        r.over:SetAlpha((item.click or item.tip) and 1 or 0)
        r.text:ClearAllPoints()
        r.text:SetWordWrap(item.note ~= nil)
        local h = 20
        if item.note then
            r.text:SetPoint("TOPLEFT", 2, -2)
            r.text:SetWidth(side.room - 4)
            r.text:SetText(item.note)
            r.text:SetTextColor(0.62, 0.65, 0.69)
            h = ceil(r.text:GetStringHeight()) + 6
        else
            r.text:SetWidth(0)
            r.text:SetPoint("LEFT", item.icon and 24 or 2, 0)
            r.text:SetPoint("RIGHT", r.value, "LEFT", -6, 0)
            r.text:SetText(item.header or item.text or "")
            if item.header then r.text:SetTextColor(W.AccentForText()) else r.text:SetTextColor(0.88, 0.9, 0.92) end
            if item.header then h = 22 end
        end
        r:SetHeight(h)
        r:Show()
        return y + h + (item.header and 4 or 0)
    end
    return pool
end

---------------------------------------------------------------------------
-- The list of recipes
---------------------------------------------------------------------------
local ROW = 22
local SORTS = { { "CATEGORY", "Kind" }, { "POINTS", "Skill points" }, { "PROFIT", "Profit" }, { "NAME", "Name" } }
local LEVEL = { orange = 1, yellow = 2, green = 3, ["?"] = 4, grey = 5, red = 6 }
local LEVELS = { "Always a skill point", "Often a skill point", "Seldom a skill point", "Skill points not known", "No skill points", "Your skill is too low" }
local search = ""

local function Matches(r)
    if search == "" or r.name:lower():find(search, 1, true) then return true end
    local function Named(id)
        local name = Text(C_Item.GetItemNameByID(id))
        return name and name:lower():find(search, 1, true)
    end
    if r.item and Named(r.item) then return true end
    for _, g in ipairs(r.reagents) do if Named(g[1]) then return true end end
    return false
end

-- What the list shows now: { head = words, n, key } and { r = recipe, color }.
function X.Rows()
    local set, rank, out = Set(), K.Rank(line) or 0, {}
    local sort = set.sort or "CATEGORY"
    for _, r in ipairs(line and K.List(line) or {}) do
        local known = K.Known(r.id) == true
        if (known or set.all) and (not set.fav or K.IsFavorite(r.id)) and Matches(r) then
            local color = K.Color(r, rank)
            local level = LEVEL[color]
            if (not set.points or level <= 4) and (not set.make or known and Can(r) > 0) then
                local e = { r = r, color = color, known = known, level = level }
                if sort == "CATEGORY" then e.group, e.order = Group(r)
                elseif sort == "POINTS" then e.group, e.order = LEVELS[level], level
                elseif sort == "PROFIT" then e.order = -(Worth(r).profit or -huge)
                else e.order = 0 end
                out[#out + 1] = e
            end
        end
    end
    table.sort(out, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        if a.group ~= b.group then return a.group < b.group end
        if sort == "CATEGORY" or sort == "POINTS" then
            if a.r.learn ~= b.r.learn then return a.r.learn > b.r.learn end
        end
        if a.r.name ~= b.r.name then return a.r.name < b.r.name end
        return a.r.id < b.r.id
    end)
    if sort == "PROFIT" or sort == "NAME" then return out, #out end
    local rows, folded, head = {}, Mine().folded, nil
    for _, e in ipairs(out) do
        if not head or head.head ~= e.group then
            head = { head = e.group, n = 0, key = line .. ":" .. e.group }
            head.folded = search == "" and folded[head.key] or nil
            rows[#rows + 1] = head
        end
        head.n = head.n + 1
        if not head.folded then rows[#rows + 1] = e end
    end
    return rows, #out
end

local function RowTip(self)
    local e = self.item
    if not e or e.head then return end
    local r, tt = e.r, GameTooltip
    tt:SetOwner(self, "ANCHOR_RIGHT")
    if r.item then tt:SetItemByID(r.item) elseif tt.SetSpellByID then tt:SetSpellByID(r.id) else tt:SetText(r.name, 1, 1, 1) end
    tt:AddLine(" ")
    local rank = K.Rank(line)
    local chance = rank and K.Chance(r, rank)
    if not e.known then tt:AddLine(r.guess and "You haven't learned it." or ("You haven't learned it. It takes skill %d."):format(r.learn), 1, 0.45, 0.45) end
    if chance then tt:AddDoubleLine("Chance of a skill point", Percent(chance), 0.75, 0.78, 0.82, 1, 1, 1) end
    local n, all = Can(r)
    tt:AddDoubleLine("You have materials for", all > n and ("%d (%d with your bank)"):format(n, all) or tostring(n), 0.75, 0.78, 0.82, 1, 1, 1)
    local p = Worth(r)
    if r.item then tt:AddDoubleLine((p.profit or 0) < 0 and "Loss on each" or "Profit on each", p.profit and K.Tint(p, K.Short(math.abs(p.profit))) or "no price yet", 0.75, 0.78, 0.82, 0.6, 0.6, 0.6) end
    Hint(tt, "Alt-click: add one to the craft queue\nRight-click: " .. (K.IsFavorite(r.id) and "not a favorite any more" or "favorite") .. "\nShift-click: link")
    tt:Show()
end

local function Link(r)
    local link = r.item and Text((select(2, C_Item.GetItemInfo(r.item)))) or Text(Ask("GetRecipeLink", r.id))
    if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
end

local function RowClick(self, button)
    local e = self.item
    if not e then return end
    if e.head then
        Mine().folded[e.key] = not Mine().folded[e.key] or nil
        return DrawList()
    end
    GameTooltip:Hide()
    if button == "RightButton" then K.SetFavorite(e.r.id, not K.IsFavorite(e.r.id)) return Draw() end
    if IsAltKeyDown() then K.Queue.Add(e.r.id, 1) return DrawSide() end
    if IsShiftKeyDown() then return Link(e.r) end
    X.Select(e.r.id)
end

local COUNT, MONEY = 52, 60        -- the columns on the right of a row
local function FillRow(row, e)
    row.item = e
    local head = e.head ~= nil
    row.back:SetShown(head)
    row.fold:SetShown(head)
    row.icon:SetShown(not head)
    row.name:ClearAllPoints()
    row.name:SetPoint("LEFT", head and 20 or 28, 0)
    if head then
        W.SetIcon(row.fold, e.folded and "right" or "down")
        row.name:SetPoint("RIGHT", -40, 0)
        row.name:SetText(e.head)
        row.name:SetTextColor(0.8, 0.83, 0.87)
        row.count:SetText("")
        row.money:SetText(C(GREY, e.n))
    else
        local r = e.r
        local c = K.COLORS[e.color]
        row.icon:SetTexture(RecipeIcon(r))
        row.icon:SetDesaturated(not e.known)
        row.name:SetPoint("RIGHT", -(COUNT + MONEY + 10), 0)
        row.name:SetText((K.IsFavorite(r.id) and C(YELLOW, "* ") or "") .. r.name)
        local dim = e.known and 1 or 0.65
        row.name:SetTextColor(c[1] * dim, c[2] * dim, c[3] * dim)
        local n, all = Can(r)
        row.count:SetText(not e.known and "" or n > 0 and C("ffffff", n) or all > 0 and C(YELLOW, "bank") or "")
        local p = r.item and Worth(r)
        row.money:SetText(p and p.profit and K.Tint(p, K.Short(p.profit)) or r.item and C(GREY, "?") or "")
    end
    local on = not head and e.r.id == pick
    row.mark:SetShown(on)
    row.bar:SetShown(on)
end

local function MakeRows(parent)
    local f = CreateFrame("Frame", nil, parent)
    f.rows, f.data, f.offset, f.fit = {}, {}, 0, 0
    local function New(i)
        local row = CreateFrame("Button", nil, f)
        row:SetHeight(ROW)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW)
        row:SetPoint("TOPRIGHT", -8, -(i - 1) * ROW)
        row.back = row:CreateTexture(nil, "BACKGROUND")
        row.back:SetPoint("TOPLEFT", 0, -1)
        row.back:SetPoint("BOTTOMRIGHT", 0, 1)
        row.back:SetColorTexture(1, 1, 1, 0.05)
        row.mark = W.AccentTexture(row, "BACKGROUND")
        row.mark:SetAllPoints()
        row.mark:SetAlpha(0.2)
        row.bar = W.AccentTexture(row, "ARTWORK")
        row.bar:SetWidth(2)
        row.bar:SetPoint("TOPLEFT")
        row.bar:SetPoint("BOTTOMLEFT")
        local over = row:CreateTexture(nil, "HIGHLIGHT")
        over:SetAllPoints()
        over:SetColorTexture(1, 1, 1, 0.06)
        row.fold = W.Icon(row, "down", 10, 0.6, 0.63, 0.67)
        row.fold:SetPoint("LEFT", 5, 0)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(16, 16)
        row.icon:SetPoint("LEFT", 7, 0)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.name = W.Text(row, 12)
        row.money = W.Text(row, 12)
        row.money:SetPoint("RIGHT", -4, 0)
        row.money:SetWidth(MONEY)
        row.money:SetJustifyH("RIGHT")
        row.count = W.Text(row, 12)
        row.count:SetPoint("RIGHT", -(MONEY + 6), 0)
        row.count:SetWidth(COUNT)
        row.count:SetJustifyH("RIGHT")
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", RowClick)
        row:SetScript("OnEnter", RowTip)
        row:SetScript("OnLeave", GameTooltip_Hide)
        f.rows[i] = row
        return row
    end
    local track = f:CreateTexture(nil, "ARTWORK")
    track:SetPoint("TOPRIGHT")
    track:SetPoint("BOTTOMRIGHT")
    track:SetWidth(3)
    track:SetColorTexture(1, 1, 1, 0.05)
    local thumb = f:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    thumb:SetColorTexture(1, 1, 1, 0.45)
    f.empty = W.Text(f, 12, 0.6, 0.63, 0.67)
    W.Span(f.empty, f, 14, 24, nil, 14)
    f.empty:SetJustifyH("CENTER")

    local function Most() return max(0, #f.data - f.fit) end
    function f:Refresh()
        self.offset = max(0, min(self.offset, Most()))
        for i = 1, max(self.fit, #self.rows) do
            local e = i <= self.fit and self.data[i + self.offset] or nil
            local row = self.rows[i] or e and New(i)
            if row then
                row:SetShown(e ~= nil)
                if e then FillRow(row, e) else row.item = nil end
            end
        end
        local n = #self.data
        track:SetShown(n > self.fit)
        thumb:SetShown(n > self.fit)
        if n > self.fit then
            local h = self.fit * ROW
            local size = max(16, h * self.fit / n)
            thumb:SetHeight(size)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", 0, -(h - size) * self.offset / (n - self.fit))
        end
        self.empty:SetShown(n == 0)
    end
    function f:Reach(id)        -- scrolls to a recipe that isn't in view
        for i, e in ipairs(self.data) do
            if e.r and e.r.id == id then
                if i <= self.offset then self.offset = i - 1 elseif i > self.offset + self.fit then self.offset = i - self.fit end
            end
        end
    end
    function f:Resize(h)
        local had = #self.rows
        self.fit = max(1, floor(h / ROW))
        self:Refresh()
        if #self.rows > had then W.ApplySkin() end
    end
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(self, delta) self.offset = self.offset - delta * 3; self:Refresh() end)
    return f
end

function DrawList()
    if not win then return end
    local rows, n = X.Rows()
    list.rows.data = rows
    local set = Set()
    local filtered = search ~= "" or set.make or set.points or set.fav
    list.rows.empty:SetText(not K.Seen(line or 0) and "Reading your recipes..." or filtered and "No recipe matches the search and the switches above."
        or "You haven't learned a recipe yet. Switch on Not learned to see them all.")
    list.rows:Refresh()
    for _, b in ipairs(list.chips) do b:Paint() end
    list.count:SetText(("%d %s"):format(n, n == 1 and "recipe" or "recipes"))
end

local CHIPS = {
    { "make", "Can make", "Only what you have the materials for in your bags." },
    { "points", "Skill-ups", "Only recipes that can still give a skill point." },
    { "fav", "Favorites", "Only your favorites. Right-click a recipe to make it one." },
    { "all", "Not learned", "Also show recipes you haven't learned." },
}
local function MakeList()
    list = CreateFrame("Frame", nil, win, "BackdropTemplate")
    W.Flat(list, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    list.search = W.EditBox(list, 100, "Search recipes and materials", function(text)
        search = strtrim(text):lower()
        list.rows.offset = 0
        DrawList()
    end)
    list.search:SetPoint("TOPLEFT", 8, -8)
    list.search:SetPoint("TOPRIGHT", -8, -8)
    list.chips = {}
    for _, d in ipairs(CHIPS) do
        local b = W.Button(list, d[2], 60, 20, function(self)
            Set()[d[1]] = not Set()[d[1]] or nil
            list.rows.offset = 0
            DrawList()
            self:Paint()
        end)
        b.text:SetFont((W.FontPath()), 11, "")
        b.bar = W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        function b:Paint()
            local on = Set()[d[1]]
            self.bar:SetShown(on and true or false)
            local c = on and 1 or 0.62
            self.text:SetTextColor(c, c, c)
        end
        W.Tooltip(b, d[3])
        list.chips[#list.chips + 1] = b
    end
    list.sort = W.Pick(list, "Sort by", SORTS, function() return Set().sort or "CATEGORY" end, function(v) Set().sort = v; list.rows.offset = 0 end, function() DrawList() end)
    list.sort:SetPoint("TOPLEFT", 10, -64)
    list.count = W.Text(list, 11, 0.55, 0.58, 0.62)
    list.count:SetPoint("TOPRIGHT", -10, -69)
    local head = CreateFrame("Frame", nil, list)
    head:SetPoint("TOPLEFT", 6, -92)
    head:SetPoint("TOPRIGHT", -14, -92)
    head:SetHeight(18)
    head:EnableMouse(true)
    for _, d in ipairs({ { "Recipe", "LEFT", 4, 0 }, { "Can make", "RIGHT", -(MONEY + 6), COUNT }, { "Profit", "RIGHT", -4, MONEY } }) do
        local t = W.Text(head, 11, 0.55, 0.58, 0.62)
        t:SetPoint(d[2], d[3], 0)
        if d[4] > 0 then t:SetWidth(d[4]) end
        t:SetJustifyH(d[2])
        t:SetText(d[1])
    end
    local under = W.Divider(head)
    under:SetPoint("BOTTOMLEFT")
    under:SetPoint("BOTTOMRIGHT")
    head:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("What the columns say", 1, 1, 1)
        GameTooltip:AddLine("Recipe: its color says how likely a skill point is. Orange always, yellow often, green seldom, grey never.", 0.85, 0.87, 0.9, true)
        GameTooltip:AddLine("Can make: how many you have the materials for in your bags. \"bank\" means they're in your bank.", 0.85, 0.87, 0.9, true)
        GameTooltip:AddLine("Profit: what one sells for at auction, less the auction house's cut and what its materials cost. \"?\" means a price isn't known yet.", 0.85, 0.87, 0.9, true)
        GameTooltip:Show()
    end)
    head:SetScript("OnLeave", GameTooltip_Hide)
    list.rows = MakeRows(list)
    list.rows:SetPoint("TOPLEFT", 6, -112)
    list.rows:SetPoint("BOTTOMRIGHT", -4, 6)
end

---------------------------------------------------------------------------
-- The recipe in the middle
---------------------------------------------------------------------------
local SKILLS = { "orange", "yellow", "green", "grey" }
local function MakeSkill(parent)
    local s = CreateFrame("Frame", nil, parent)
    s:SetHeight(24)
    s.parts, s.nums = {}, {}
    for i, name in ipairs(SKILLS) do
        local c = K.COLORS[name]
        s.parts[i] = s:CreateTexture(nil, "ARTWORK")
        s.parts[i]:SetColorTexture(c[1], c[2], c[3], 0.75)
        s.parts[i]:SetHeight(5)
        s.nums[i] = W.Text(s, 11, c[1], c[2], c[3])
    end
    s.at = s:CreateTexture(nil, "OVERLAY")
    s.at:SetColorTexture(1, 1, 1, 1)
    s.at:SetSize(3, 11)
    s:EnableMouse(true)
    s:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); K.ColorTip(GameTooltip); GameTooltip:AddLine("The white mark is your skill now.", 0.8, 0.8, 0.8); GameTooltip:Show() end)
    s:SetScript("OnLeave", GameTooltip_Hide)
    function s:Fill(r, rank, width)
        -- Some are learned so late that a color never comes: those are left out.
        local from, on = { r.learn, max(r.learn, r.yellow), max(r.learn, r.green), max(r.learn, r.grey) }, 0
        from[5] = from[4] + max(1, from[4] - from[3])
        for i = 1, 4 do if from[i + 1] > from[i] then on = on + 1 end end
        local each, left, x = width / on, 0, 0
        for i = 1, 4 do
            local there = from[i + 1] > from[i]
            self.parts[i]:SetShown(there)
            self.nums[i]:SetShown(there)
            if there then
                self.parts[i]:ClearAllPoints()
                self.parts[i]:SetPoint("TOPLEFT", left, -3)
                self.parts[i]:SetWidth(max(1, each - 2))
                self.nums[i]:ClearAllPoints()
                self.nums[i]:SetPoint("TOPLEFT", left, -12)
                self.nums[i]:SetText(from[i])
                if rank >= from[i] then x = left + min(1, (rank - from[i]) / (from[i + 1] - from[i])) * each end
                left = left + each
            end
        end
        self.at:SetShown(rank > 0)
        self.at:ClearAllPoints()
        self.at:SetPoint("TOPLEFT", max(0, min(width - 5, x - 1)), 0)
    end
    return s
end

-- The table of materials. wide: with what alts have and the price of one, else those are in the tooltip.
local COLS = { { "Need", 36 }, { "Bags", 36 }, { "Bank", 36 }, { "Alts", 36, true }, { "Price each", 66, true }, { "Total", 58 } }
local function MakeTable(parent)
    local t = CreateFrame("Frame", nil, parent)
    t.rows = {}
    local function Cells(row, size, r, g, b)
        row.cells = {}
        for i = 1, #COLS do
            row.cells[i] = W.Text(row, size, r, g, b)
            row.cells[i]:SetJustifyH("RIGHT")
            row.cells[i]:SetWidth(COLS[i][2])
        end
    end
    local function Place(row, wide)
        local x = -4
        for i = #COLS, 1, -1 do
            local on = wide or not COLS[i][3]
            row.cells[i]:SetShown(on)
            if on then
                row.cells[i]:ClearAllPoints()
                row.cells[i]:SetPoint("RIGHT", x, 0)
                x = x - COLS[i][2] - 4
            end
        end
        return x
    end
    local function New(i)
        local row = CreateFrame("Button", nil, t)
        row:SetHeight(24)
        row:SetPoint("TOPLEFT", 0, -20 - (i - 1) * 24)
        row:SetPoint("TOPRIGHT", 0, -20 - (i - 1) * 24)
        row.back = row:CreateTexture(nil, "BACKGROUND")
        row.back:SetAllPoints()
        row.back:SetColorTexture(1, 1, 1, i % 2 == 1 and 0.025 or 0)
        local over = row:CreateTexture(nil, "HIGHLIGHT")
        over:SetAllPoints()
        over:SetColorTexture(1, 1, 1, 0.06)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", 4, 0)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.name = W.Text(row, 12)
        row.name:SetPoint("LEFT", 28, 0)
        Cells(row, 12, 0.9, 0.92, 0.95)
        row:SetScript("OnClick", function(self) if self.id then K.ItemClick(self.id) end end)
        row:SetScript("OnEnter", function(self)
            if not self.id then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            CF.Try("crafts tooltip", K.ItemTip(self.id), GameTooltip)
            GameTooltip:AddLine(" ")
            GameTooltip:AddDoubleLine("In your bags, bank, on alts", ("%d, %d, %d"):format(K.Have(self.id)), 0.75, 0.78, 0.82, 1, 1, 1)
            local unit, from = K.Unit(self.id)
            GameTooltip:AddDoubleLine("Price of one", unit and ("%s (%s)"):format(K.Short(unit), from) or "not known yet", 0.75, 0.78, 0.82, 1, 1, 1)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", GameTooltip_Hide)
        t.rows[i] = row
        return row
    end
    t.head = CreateFrame("Frame", nil, t)
    t.head:SetPoint("TOPLEFT")
    t.head:SetPoint("TOPRIGHT")
    t.head:SetHeight(18)
    t.head.name = W.Text(t.head, 11, 0.55, 0.58, 0.62)
    t.head.name:SetPoint("LEFT", 4, 0)
    t.head.name:SetText("Material")
    Cells(t.head, 11, 0.55, 0.58, 0.62)
    for i, c in ipairs(COLS) do t.head.cells[i]:SetText(c[1]) end
    t.sum = CreateFrame("Frame", nil, t)
    t.sum:SetHeight(24)
    local above = W.Divider(t.sum)
    above:SetPoint("TOPLEFT")
    above:SetPoint("TOPRIGHT")
    t.sum.text = W.Text(t.sum, 12, 0.75, 0.78, 0.82)
    t.sum.text:SetPoint("LEFT", 4, 0)
    t.sum.value = W.Text(t.sum, 13, 1, 1, 1)
    t.sum.value:SetPoint("RIGHT", -4, 0)
    t.sum.text:SetPoint("RIGHT", t.sum.value, "LEFT", -8, 0)

    function t:Fill(r, n, width)
        local wide = width >= 450
        Place(self.head, wide)
        for i, g in ipairs(r.reagents) do
            local row, id, need = self.rows[i] or New(i), g[1], g[2] * n
            local bags, bank, alts = K.Have(id)
            local unit = K.Unit(id)
            local room = Place(row, wide)
            row.id = id
            row.icon:SetTexture(ItemIcon(id))
            row.name:SetWidth(max(40, width + room - 34))
            row.name:SetText(W.ItemName(id))
            local texts = { need, C(bags >= need and GREEN or bags + bank >= need and YELLOW or RED, bags), bank > 0 and bank or C(GREY, 0), alts > 0 and alts or C(GREY, 0),
                unit and K.Short(unit) or C(GREY, "?"), unit and K.Short(unit * need) or C(GREY, "?") }
            for c, text in ipairs(texts) do row.cells[c]:SetText(text) end
            row:Show()
        end
        for i = #r.reagents + 1, #self.rows do self.rows[i]:Hide() end
        local cost, unknown = K.Cost(r, n)
        self.sum:ClearAllPoints()
        self.sum:SetPoint("TOPLEFT", 0, -24 - #r.reagents * 24)
        self.sum:SetPoint("TOPRIGHT", 0, -24 - #r.reagents * 24)
        self.sum.text:SetText(#unknown == 0 and "Materials cost" .. (n > 1 and " for " .. n or "") or ("Materials cost, without %d that %s no price yet"):format(#unknown, #unknown == 1 and "has" or "have"))
        self.sum.value:SetText(#unknown == #r.reagents and C(GREY, "not known yet") or (#unknown > 0 and "over " or "") .. K.Short(cost))
        self:SetHeight(48 + #r.reagents * 24)
        return self:GetHeight()
    end
    return t
end

local function SetAmount(n)
    local r = X.Selected()
    amount = max(1, min(9999, floor(tonumber(n) or 1)))
    mid.box.quiet = true
    if mid.box:GetText() ~= tostring(amount) then mid.box:SetText(tostring(amount)) end
    mid.box.quiet = nil
    if r then Draw("recipe") end
end

local function MakeMiddle()
    mid = CreateFrame("Frame", nil, win, "BackdropTemplate")
    W.Flat(mid, 0.09, 0.09, 0.09, 1, 0.17, 0.17, 0.17, 1)
    local top = CreateFrame("Button", nil, mid)
    mid.top = top
    top:SetPoint("TOPLEFT", 12, -12)
    top:SetPoint("TOPRIGHT", -84, -12)
    top:SetHeight(46)
    local edge = CreateFrame("Frame", nil, top, "BackdropTemplate")
    edge:SetSize(46, 46)
    edge:SetPoint("LEFT")
    W.Flat(edge, 0.05, 0.05, 0.05, 1, 0.3, 0.3, 0.3, 1)
    mid.icon = edge:CreateTexture(nil, "ARTWORK")
    mid.icon:SetPoint("TOPLEFT", 1, -1)
    mid.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    mid.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    mid.name = W.Text(top, 17, 1, 1, 1)
    mid.name:SetPoint("TOPLEFT", 56, -4)
    mid.name:SetPoint("TOPRIGHT", 0, -4)
    mid.sub = W.Text(top, 12, 0.62, 0.65, 0.69)
    mid.sub:SetPoint("TOPLEFT", 56, -27)
    mid.sub:SetPoint("TOPRIGHT", 0, -27)
    top:SetScript("OnEnter", function(self)
        local r = X.Selected()
        if not r then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if r.item then GameTooltip:SetItemByID(r.item) elseif GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(r.id) end
        GameTooltip:Show()
    end)
    top:SetScript("OnLeave", GameTooltip_Hide)
    top:SetScript("OnClick", function() local r = X.Selected(); if r and IsShiftKeyDown() then Link(r) end end)
    mid.star = W.IconButton(mid, "star", 26, function()
        local r = X.Selected()
        if r then K.SetFavorite(r.id, not K.IsFavorite(r.id)); Draw() end
    end, "Favorite, on all your characters")
    mid.star:SetPoint("TOPRIGHT", -8, -8)
    mid.track = W.Check(mid, "Track", function() return pick and Ask("IsRecipeTracked", pick, false) or false end,
        function(v) if pick and C_TradeSkillUI.SetRecipeTracked then C_TradeSkillUI.SetRecipeTracked(pick, v, false) end end,
        "Shows its materials with your quests on the screen, in the game's tracker.")
    mid.track:SetPoint("TOPRIGHT", -12, -38)

    mid.scroll = W.Scroll(mid)
    mid.scroll:SetPoint("TOPLEFT", 12, -68)
    mid.scroll:SetPoint("BOTTOMRIGHT", -6, 98)
    local body = mid.scroll.body
    mid.desc = W.Text(body, 12, 0.35, 0.85, 0.45)
    mid.desc:SetWordWrap(true)
    mid.skill = W.Section(body, "Skill points")
    mid.chance = W.Text(body, 12)
    mid.colors = MakeSkill(body)
    mid.needs = W.Text(body, 12)
    mid.needs:SetWordWrap(true)
    mid.pickOn = W.Button(body, "", 200, 22, PickTarget)
    mid.pickOn.text:ClearAllPoints()
    mid.pickOn.text:SetPoint("LEFT", 8, 0)
    mid.pickOn.text:SetPoint("RIGHT", -8, 0)
    mid.pickOn.text:SetJustifyH("LEFT")
    mid.mats = W.Section(body, "Materials")
    mid.table = MakeTable(body)
    mid.have = W.Text(body, 12, 0.75, 0.78, 0.82)
    mid.have:SetWordWrap(true)

    local line = W.Divider(mid)
    line:SetPoint("BOTTOMLEFT", 12, 92)
    line:SetPoint("BOTTOMRIGHT", -12, 92)
    mid.state = CreateFrame("Frame", nil, mid)
    mid.state:SetPoint("BOTTOMLEFT", 12, 70)
    mid.state:SetPoint("BOTTOMRIGHT", -12, 70)
    mid.state:SetHeight(18)
    mid.state.text = W.Text(mid.state, 12)
    mid.state.text:SetPoint("LEFT")
    mid.state.text:SetPoint("RIGHT")
    mid.state:EnableMouse(true)
    mid.state:SetScript("OnEnter", function(self) W.ShowTruncated(self, { self.text }) end)
    mid.state:SetScript("OnLeave", GameTooltip_Hide)
    mid.minus = W.Button(mid, "-", 24, 22, function() SetAmount(amount - (IsShiftKeyDown() and 5 or 1)) end)
    mid.minus:SetPoint("BOTTOMLEFT", 12, 42)
    mid.box = W.EditBox(mid, 46, "", function(text) if not mid.box.quiet and tonumber(text) then SetAmount(text) end end)
    mid.box:SetHeight(22)
    mid.box:SetJustifyH("CENTER")
    mid.box:SetTextInsets(2, 2, 0, 0)
    if mid.box.SetNumeric then mid.box:SetNumeric(true) end
    if mid.box.SetMaxLetters then mid.box:SetMaxLetters(4) end
    mid.box:SetPoint("LEFT", mid.minus, "RIGHT", 4, 0)
    mid.box:HookScript("OnEditFocusLost", function() SetAmount(amount) end)
    mid.plus = W.Button(mid, "+", 24, 22, function() SetAmount(amount + (IsShiftKeyDown() and 5 or 1)) end)
    mid.plus:SetPoint("LEFT", mid.box, "RIGHT", 4, 0)
    mid.max = W.Button(mid, "Max", 46, 22, function() local r = X.Selected(); if r then SetAmount(max(1, (Can(r)))) end end)
    mid.max:SetPoint("LEFT", mid.plus, "RIGHT", 4, 0)
    W.Tooltip(mid.max, "As many as you have the materials for in your bags.")
    mid.add = W.Button(mid, "Add to queue", 112, 22, function()
        local r = X.Selected()
        if r then K.Queue.Add(r.id, amount); tab = "queue"; DrawSide() end
    end)
    mid.add:SetPoint("BOTTOMRIGHT", -12, 42)
    W.Tooltip(mid.add, "Puts this many on the craft queue, which works out what's still missing.")
    mid.create = W.Primary(W.Button(mid, "Create", 100, 26, function(self) if self.game then X.Game(true) else Make(amount) end end))
    mid.create:SetPoint("BOTTOMLEFT", 12, 10)
    mid.all = W.Button(mid, "Create all", 100, 26, function() local r = X.Selected(); if r then Make((Can(r))) end end)
    mid.all:SetPoint("BOTTOMRIGHT", -12, 10)
    mid.none = W.Text(mid, 13, 0.6, 0.63, 0.67)
    mid.none:SetPoint("CENTER")
    mid.none:SetText("Pick a recipe on the left.")
end

-- The buttons and the line over them; also a few times a second, for tables and fires you walk up to.
function DrawMake()
    if not win then return end
    local r = X.Selected()
    for _, w in ipairs({ mid.top, mid.star, mid.track, mid.scroll, mid.state, mid.minus, mid.box, mid.plus, mid.max, mid.add, mid.create, mid.all }) do w:SetShown(r ~= nil) end
    mid.none:SetShown(r == nil)
    if not r then return end
    local kind = Kind(r)
    local why, n = Why(r), Can(r)
    local info = Ask("GetRecipeInfo", r.id)
    local many = kind == "item" and not (type(info) == "table" and Plain(info.canCreateMultiple) == false)
    for _, w in ipairs({ mid.minus, mid.box, mid.plus, mid.max }) do w:SetShown(many) end
    local text
    if Crafting() then
        local left = Num(Ask("GetRemainingRecasts")) or 0
        text = C(YELLOW, left > 0 and ("Making it... %d more after this one"):format(left) or "Making it...")
    elseif why then text = C(RED, why)
    elseif kind == "game" then text = "What goes into this one is picked in the game's window."
    elseif kind == "enchant" then text = Target(r.id) and C(GREEN, "Ready.") or "Pick what to put it on first."
    else
        local spell = C_Spell.GetSpellInfo(r.id)
        local each = spell and Num(spell.castTime) or 0
        local short = many and amount > n
        text = short and C(YELLOW, ("You only have materials for %d."):format(n))
            or C(GREEN, "Ready.") .. (each > 0 and C(GREY, "  It takes about " .. Took(each * amount / 1000) .. ".") or "")
    end
    mid.state.text:SetText(text)
    mid.create.game = kind == "game"
    mid.create.text:SetText(kind == "game" and "Open the game's window" or kind == "enchant" and "Enchant" or many and "Create " .. max(1, min(amount, max(1, n))) or "Create")
    mid.create:SetAlpha(why and kind ~= "game" and 0.4 or 1)
    mid.all:SetShown(many)
    mid.all.text:SetText(("Create all (%d)"):format(why and 0 or n))
    mid.all:SetAlpha(why and 0.4 or 1)
    local room = mid.wide - 24
    mid.create:SetWidth(many and floor((room - 8) / 2) or room)
    mid.all:SetWidth(floor((room - 8) / 2))
end

local function SubLine(r)
    local out = {}
    if r.makes ~= 1 then out[1] = ("Makes %s at a time"):format(r.makes) end
    if r.item then
        local _, _, _, _, level, _, sub = C_Item.GetItemInfo(r.item)
        if Text(sub) then out[#out + 1] = Text(sub) end
        if (Num(level) or 0) > 1 then out[#out + 1] = "needs level " .. Num(level) end
        local owned = K.Have(r.item)
        if owned > 0 then out[#out + 1] = ("you have %d"):format(owned) end
    else out[#out + 1] = "Enchant" end
    if r.cooldown then out[#out + 1] = ("once every %d hours"):format(r.cooldown / 3600 + 0.5) end
    return table.concat(out, "  ·  ")
end

local function DrawRecipe()
    DrawMake()
    local r = X.Selected()
    if not r then return end
    for _, g in ipairs(r.reagents) do K.Notice(g[1]) end
    if r.item then K.Notice(r.item) end
    mid.icon:SetTexture(RecipeIcon(r))
    mid.name:SetText(r.item and W.ItemName(r.item) or r.name)
    mid.sub:SetText(SubLine(r))
    W.SetIcon(mid.star.icon, K.IsFavorite(r.id) and "starred" or "star")
    if K.IsFavorite(r.id) then mid.star:Tint(1, 0.8, 0.25) else mid.star:Tint(0.6, 0.63, 0.67) end
    mid.track.Refresh()
    mid.track:SetShown(C_TradeSkillUI.SetRecipeTracked ~= nil)

    local width, y = mid.room, 0
    local function Down(w, h, gap)
        w:ClearAllPoints()
        w:SetPoint("TOPLEFT", 0, -y)
        w:SetWidth(width)
        w:Show()
        y = y + (h or w:GetHeight()) + (gap or 0)
    end
    local desc = Text(Ask("GetRecipeDescription", r.id, {}))
    mid.desc:SetText(desc or "")
    mid.desc:SetShown(desc ~= nil)
    if desc then mid.desc:SetWidth(width); Down(mid.desc, ceil(mid.desc:GetStringHeight()), 8) end

    local needs = {}
    for _, q in ipairs(Ask("GetRecipeRequirements", r.id) or {}) do
        if Text(q.name) then needs[#needs + 1] = C(Plain(q.met) and GREEN or RED, Text(q.name)) end
    end
    local wait = Cooldown(r.id)
    local _, extra = Kind(r)
    local words = {}
    if #needs > 0 then words[1] = C(GREY, "Needs: ") .. table.concat(needs, C(GREY, ", ")) end
    if wait then words[#words + 1] = C(GREY, "Ready again in: ") .. C(RED, Spell(wait)) end
    if extra then words[#words + 1] = C(GREY, "It can take extra materials, picked in the game's window.") end
    mid.needs:SetText(table.concat(words, "\n"))
    mid.needs:SetShown(#words > 0)
    if #words > 0 then mid.needs:SetWidth(width); Down(mid.needs, max(#words * 15, ceil(mid.needs:GetStringHeight())), 8) end

    Down(mid.skill, 20, 6)
    local rank = K.Rank(r.line)
    local chance = rank and K.Chance(r, rank)
    local color = K.COLORS[rank and K.Color(r, rank) or "?"]
    mid.chance:SetText(not rank and "You don't have this profession."
        or K.Known(r.id) ~= true and not r.guess and r.learn and rank < r.learn and C(Hex(color), ("You can learn it at skill %d. You're at %d."):format(r.learn, rank))
        or not chance and "It isn't known yet when this stops giving skill points."
        or ("%s  %s"):format(C(Hex(color), chance >= 1 and "Always gives a skill point." or chance <= 0 and "Gives no more skill points." or ("About %s chance of a skill point."):format(Percent(chance))),
            C(GREY, "Your skill is " .. rank .. ".")))
    Down(mid.chance, 15, 7)
    mid.colors:SetShown(r.yellow ~= nil and r.grey ~= nil and r.learn ~= nil)
    if mid.colors:IsShown() then mid.colors:Fill(r, rank or 0, width); Down(mid.colors, 24, 8) end

    mid.pickOn:SetShown(Kind(r) == "enchant")
    if Kind(r) == "enchant" then
        local t = Target(r.id)
        mid.pickOn.text:SetText(t and ("Put it on: |T%s:16|t %s"):format(ItemIcon(t.item), W.ItemName(t.item)) or "Pick what to put it on...")
        Down(mid.pickOn, 22, 10)
    end
    mid.mats.text:SetText(amount > 1 and ("MATERIALS FOR %d"):format(amount) or "MATERIALS FOR ONE")
    Down(mid.mats, 20, 4)
    mid.table:SetWidth(width)
    Down(mid.table, mid.table:Fill(r, amount, width), 4)
    local n, all = Can(r)
    mid.have:SetText(all > n and ("Your bags have enough for %d, or %d with what's in your bank."):format(n, all) or n > 0 and ("Your bags have enough for %d."):format(n) or "Your bags don't have enough for one yet.")
    mid.have:SetWidth(width)
    mid.have:SetShown(#r.reagents > 0)
    Down(mid.have, ceil(mid.have:GetStringHeight()), 4)
    mid.scroll:SetContentHeight(y)
end

---------------------------------------------------------------------------
-- The right side: is it worth it
---------------------------------------------------------------------------
local DAY = 86400
local function Seen(id)         -- "Price from our scans, 3 h ago"
    local copper, from, when = CF.Items.Price(id)
    if not copper then return nil end
    when = Num(when)
    local A = CF.Market
    return ("The auction price is from %s%s."):format(from == "Our scans" and "your scans" or from, when and A and A.Age and (", %s ago"):format(A.Age(when)) or "")
end

local function DrawWorth(page)
    local r = X.Selected()
    page.scroll:SetShown(r ~= nil)
    if not r then return end
    local p, y = Worth(r), 0
    local cost = #p.unknown == #r.reagents and #r.reagents > 0 and C(GREY, "not known yet") or (#p.unknown > 0 and "over " or "") .. K.Short(p.cost)
    local bound = r.item and Num((select(14, C_Item.GetItemInfo(r.item)))) == 1
    local big, small, color
    if not r.item then big, small = "No profit to show", "An enchant isn't sold at the auction house. This is what the materials cost you."
    elseif bound then big, small = "Can't be sold", "It binds to you when you make it."
    elseif not p.profit then
        big = "Profit not known yet"
        small = not p.sale and NEVER or ("%d of the materials %s no price yet: scan the auction house to see profit."):format(#p.unknown, #p.unknown == 1 and "has" or "have")
    else
        local loss = p.profit < 0
        big, color = (loss and "Loss: " or "Profit: ") .. K.Short(math.abs(p.profit)), loss and { 0.92, 0.42, 0.42 } or { 0.42, 0.88, 0.45 }
        small = "for each one you make and sell"
            .. (p.percent and (loss and (", %d%% less than its materials cost"):format(-p.percent + 0.5) or (", %d%% more than its materials cost"):format(p.percent + 0.5)) or "")
    end
    color = color or { 0.8, 0.83, 0.87 }
    page.card.big:SetText(big)
    page.card.big:SetTextColor(unpack(color))
    page.card.bar:SetColorTexture(color[1], color[2], color[3], 0.9)
    local width = side.room
    page.card.small:SetWidth(width - 24)
    page.card.small:SetText(small)
    local h = 34 + ceil(page.card.small:GetStringHeight()) + 8
    page.card:SetHeight(h)
    y = h + 8

    local pool = page.pool
    pool:Start()
    local auction = K.Value(r)
    local cut = CF:Feature("crafts", "recipeInfo"):Opt("cut") or 5
    local made = r.makes ~= 1 and (" (%s)"):format(r.makes) or ""
    if r.item and not bound then
        y = pool:Put(y, { text = "Sells at auction for" .. made, value = auction and K.Short(auction) or C(GREY, "no price yet") })
        if auction then y = pool:Put(y, { text = ("Auction house keeps %d%%"):format(cut), value = C(RED, "-" .. K.Short(auction - p.sale)) }) end
    end
    y = pool:Put(y, { text = "Materials cost", value = #r.reagents > 0 and C(RED, #p.unknown == 0 and "-" or "") .. (#p.unknown == 0 and C(RED, cost) or cost) or "nothing" })
    if p.profit and not bound then y = pool:Put(y, { text = p.profit < 0 and "Loss" or "Profit", value = K.Tint(p, K.Short(p.profit)) }) end
    if (p.vendor or 0) > 0 then
        y = pool:Put(y, { text = "A vendor pays you" .. made, value = K.Short(p.vendor), tip = p.sale and p.vendor > p.sale and function(tt)
            tt:SetText("That's more than at auction, so the profit counts with it.", 1, 1, 1, 1, true)
        end or nil })
    end
    local age = r.item and not bound and Seen(r.item)
    if age then y = pool:Put(y + 2, { note = age }) end

    local days = r.item and not bound and K.History(r.item) or {}
    page.plot:SetShown(#days > 1)
    y = pool:Put(y + 6, { header = "Where the recipe comes from" })
    local from = K.Reachable(r)
    for i = 1, min(5, #from) do y = pool:Put(y, K.SourceRow(from[i])) end
    if #from == 0 then y = pool:Put(y, { note = "Not known yet. A trainer or vendor that has it is remembered once you've talked to them." }) end
    if #days > 1 then
        y = pool:Put(y + 6, { header = "Auction price, last 30 days" })
        local points = {}
        for i, d in ipairs(days) do points[i] = { date("%b %d", d[1] * DAY + DAY / 2), d[2] } end
        page.plot:ClearAllPoints()
        page.plot:SetPoint("TOPLEFT", 0, -y)
        page.plot:SetPoint("TOPRIGHT", 0, -y)
        page.plot:Set(points, function(v) return K.Short(v) end)
        y = y + page.plot:GetHeight() + 6
    end
    pool:Stop()
    page.scroll:SetContentHeight(y)
end

local function MakeWorth(page)
    page.scroll = W.Scroll(page)
    page.scroll:SetAllPoints()
    local body = page.scroll.body
    page.card = CreateFrame("Frame", nil, body, "BackdropTemplate")
    W.Flat(page.card, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    page.card:SetPoint("TOPLEFT")
    page.card:SetPoint("TOPRIGHT")
    page.card.bar = page.card:CreateTexture(nil, "ARTWORK")
    page.card.bar:SetWidth(3)
    page.card.bar:SetPoint("TOPLEFT", 1, -1)
    page.card.bar:SetPoint("BOTTOMLEFT", 1, 1)
    page.card.big = W.Text(page.card, 17)
    page.card.big:SetPoint("TOPLEFT", 12, -9)
    page.card.big:SetPoint("TOPRIGHT", -8, -9)
    page.card.small = W.Text(page.card, 11, 0.68, 0.71, 0.75)
    page.card.small:SetPoint("TOPLEFT", 12, -34)
    page.card.small:SetWordWrap(true)
    page.pool = Lines(body)
    page.plot = CF.Market.Plot(body)
    page.plot:SetHeight(130)
    page.plot.plot:SetPoint("TOPLEFT", 56, -14)
end

---------------------------------------------------------------------------
-- The right side: the craft queue
---------------------------------------------------------------------------
local function AsLine(row) return { text = row.label, value = row.value, icon = row.icon, tip = row.tip, click = row.click } end

local function DrawQueue(page)
    local Q, pool, y = K.Queue, page.pool, 0
    local steps, missing = Q.Plan()
    pool:Start()
    if #steps == 0 then
        y = pool:Put(y, { note = "Nothing on the queue yet. Pick a recipe and press Add to queue, or Alt-click it in the list.\n\nThe queue works out what you still need, and makes bars, bolts and the like first." })
    else
        local seconds = 0
        for _, s in ipairs(steps) do
            local spell = C_Spell.GetSpellInfo(s.r.id)
            seconds = seconds + s.n * (spell and Num(spell.castTime) or 0) / 1000
        end
        y = pool:Put(y, { header = "To make", value = C(GREY, "ready now / wanted") })
        for _, s in ipairs(steps) do y = pool:Put(y, AsLine(Q.Row(s))) end
        if seconds > 0 then y = pool:Put(y, { note = "All of it takes about " .. Took(seconds) .. "." }) end
        if #missing > 0 then
            y = pool:Put(y + 8, { header = "Still missing", value = C(GREY, "how many") })
            local sum, unknown = 0, 0
            for _, x in ipairs(missing) do
                y = pool:Put(y, { text = W.ItemName(x.item), icon = ItemIcon(x.item), tip = K.ItemTip(x.item), click = function() K.ItemClick(x.item) end,
                    value = (x.n > 0 and tostring(x.n) or "") .. (x.bank > 0 and C(YELLOW, (x.n > 0 and " + " or "") .. x.bank .. " in bank") or "") })
                local unit = x.n > 0 and K.Unit(x.item)
                if unit then sum = sum + unit * x.n elseif x.n > 0 then unknown = unknown + 1 end
            end
            if sum > 0 then y = pool:Put(y, { text = "Buying what's missing costs", value = (unknown > 0 and "over " or "") .. K.Short(sum) }) end
        else y = pool:Put(y + 8, { note = C(GREEN, "You have all the materials.") }) end
    end
    pool:Stop()
    page.scroll:SetContentHeight(y)
    page.go.text:SetText(Q.Label())
    page.go:SetAlpha(Q.Next() and 1 or 0.4)
    local half = floor((side.wide - 26) / 2)
    page.shop:SetWidth(half)
    page.clear:SetWidth(half)
end

local function MakeQueue(page)
    page.scroll = W.Scroll(page)
    page.scroll:SetPoint("TOPLEFT")
    page.scroll:SetPoint("BOTTOMRIGHT", 0, 62)
    page.pool = Lines(page.scroll.body)
    page.go = W.Primary(W.Button(page, "", 100, 26, function() K.Queue.CraftNext() end))
    page.go:SetPoint("BOTTOMLEFT", 0, 28)
    page.go:SetPoint("BOTTOMRIGHT", -6, 28)
    page.go.text:SetPoint("LEFT", 6, 0)
    page.go.text:SetPoint("RIGHT", -6, 0)
    page.go:HookScript("OnEnter", function(self) W.ShowTruncated(self, { self.text }) end)
    page.go:HookScript("OnLeave", GameTooltip_Hide)
    page.shop = W.Button(page, "To shopping list", 100, 22, function() K.Queue.ToShopping() end)
    page.shop:SetPoint("BOTTOMLEFT")
    W.Tooltip(page.shop, "Puts what's missing on the shopping list of Loot & Bags.")
    page.clear = W.Button(page, "Clear", 100, 22, function() K.Queue.Clear(); DrawSide() end)
    page.clear:SetPoint("BOTTOMRIGHT", -6, 0)
    W.Tooltip(page.clear, "Takes everything off the queue.")
end

---------------------------------------------------------------------------
-- The right side: the way to more skill
---------------------------------------------------------------------------
local plan, planned         -- the last one, and what it was made from
local function DrawPlan(page)
    local S, pool, y = K.Skillup, page.pool, 0
    local rank, cap = K.Rank(line)
    pool:Start()
    page.aim:SetShown(rank ~= nil)
    page.learn:SetShown(rank ~= nil)
    if not rank then plan = nil
    else
        page.aim.Refresh()
        page.learn.Refresh()
        local o = CF:Feature("crafts", "skillPlan")
        local from = table.concat({ line, rank, S.Target(line), tostring(o:Opt("trainer")), tostring(o:Opt("vendor")), tostring(o:Opt("sell")) }, " ")
        if from ~= planned or not plan then plan, planned = S.Work(line), from end
        if rank >= S.TOP then y = pool:Put(y, { note = "You're at the top." })
        else
            y = pool:Put(y, { note = ("The cheapest way from %d to %d, about %s for materials%s. The numbers are estimates."):format(rank, S.Target(line), K.Short(plan.cost),
                plan.learnCost > 0 and " and " .. K.Short(plan.learnCost) .. " to learn recipes" or "") })
            if #plan.unknown > 0 then y = pool:Put(y, { note = C(YELLOW, ("%d of the materials %s no price yet, so they aren't in that sum."):format(#plan.unknown, #plan.unknown == 1 and "has" or "have")) }) end
            y = pool:Put(y + 4, { header = "Skill and what to make", value = C(GREY, "how many") })
            for _, row in ipairs(S.Steps(plan, line)) do
                local r = row.recipe
                y = pool:Put(y, { text = (row.cols[1] ~= "" and row.cols[1] .. "  " or "") .. row.cols[2], value = row.cols[3], tip = row.tip, click = r and function() X.Select(r.id) end or nil })
            end
            if #plan.need > 0 then
                y = pool:Put(y + 8, { header = "Materials for all of it", value = C(GREY, "have / need") })
                for _, row in ipairs(S.Needs(plan)) do
                    y = pool:Put(y, { text = row.cols[1], value = row.cols[2], icon = ItemIcon(row.itemID), tip = K.ItemTip(row.itemID), click = function() K.ItemClick(row.itemID) end })
                end
            end
        end
    end
    if not rank then y = pool:Put(y, { note = "You don't have this profession." }) end
    pool:Stop()
    page.scroll:SetContentHeight(y)
    local half = floor((side.wide - 26) / 2)
    page.queue:SetWidth(half)
    page.shop:SetWidth(half)
end

local function MakePlan(page)
    local S = K.Skillup
    page.aim = W.Stepper(page, "Plan up to", 1, S.TOP, 5, 25, function() return S.Target(line) end, function(v) S.Aim(line, v) end, function() DrawPlan(page) end, 74)
    page.aim:SetPoint("TOPLEFT", 2, 0)
    page.learn = W.Check(page, "Learn from trainers too", function() return CF:Feature("crafts", "skillPlan"):Opt("trainer") end,
        function(v) CF:Feature("crafts", "skillPlan"):SetOpt("trainer", v) end, "Off: only recipes you know already.", function() DrawPlan(page) end)
    page.learn:SetPoint("TOPLEFT", 2, -28)
    page.scroll = W.Scroll(page)
    page.scroll:SetPoint("TOPLEFT", 0, -56)
    page.scroll:SetPoint("BOTTOMRIGHT", 0, 32)
    page.pool = Lines(page.scroll.body)
    page.queue = W.Button(page, "Add to queue", 100, 22, function() if plan then S.ToQueue(plan); tab = "queue"; DrawSide() end end)
    page.queue:SetPoint("BOTTOMLEFT")
    W.Tooltip(page.queue, "Puts the steps you know the recipe for on the craft queue.")
    page.shop = W.Button(page, "To shopping list", 100, 22, function() if plan then S.ToList(plan) end end)
    page.shop:SetPoint("BOTTOMRIGHT", -6, 0)
    W.Tooltip(page.shop, "Puts what's missing on the shopping list of Loot & Bags.")
end

local PAGES = { worth = { MakeWorth, DrawWorth }, queue = { MakeQueue, DrawQueue }, plan = { MakePlan, DrawPlan } }
local function MakeSide()
    side = CreateFrame("Frame", nil, win, "BackdropTemplate")
    W.Flat(side, 0.09, 0.09, 0.09, 1, 0.17, 0.17, 0.17, 1)
    side.pages = {}
    side.tabs = W.Tabs(side, {}, function(key) tab = key; DrawSide() end)
    side.tabs.tight = true
    side.tabs:SetPoint("TOPLEFT", 8, -8)
end

function DrawSide()
    if not win then return end
    local n = #K.Queue.List()
    side.tabs:SetDefs({ { "worth", "Worth it?" }, { "queue", n > 0 and ("Queue (%d)"):format(n) or "Queue" }, { "plan", "Skill-up plan" } })
    side.tabs:Select(tab)
    local high = side.tabs:Place(side.wide - 16)
    if not side.pages[tab] then
        side.pages[tab] = CreateFrame("Frame", nil, side)
        PAGES[tab][1](side.pages[tab])
        W.ApplySkin()
    end
    for key, page in pairs(side.pages) do
        page:SetPoint("TOPLEFT", 10, -high - 18)
        page:SetPoint("BOTTOMRIGHT", -4, 10)
        page:SetShown(key == tab)
        page.scroll.body:SetWidth(side.room)
    end
    PAGES[tab][2](side.pages[tab])
end

---------------------------------------------------------------------------
-- The top: which profession, and how far along
---------------------------------------------------------------------------
local function Professions()
    local out, has = {}, {}
    for _, l in ipairs(K.Mine()) do has[l] = true end
    local ids = GetProfessions and { GetProfessions() } or {}
    for i = 1, 8 do
        if Num(ids[i]) then
            local name, icon, rank, cap, _, _, l, bonus = GetProfessionInfo(ids[i])
            l = Num(l) and K.Base(Num(l))
            if l and has[l] then out[#out + 1] = { line = l, name = Text(name) or K.LineName(l), icon = Plain(icon) or 134400, rank = Num(rank) or 0, cap = Num(cap) or 0, bonus = Num(bonus) or 0 } end
        end
    end
    return out
end

local function DrawTop()
    local top, all, now = win.top, Professions(), nil
    for i, p in ipairs(all) do
        local b = top.others[i]
        if not b then
            b = CreateFrame("Button", nil, top, "BackdropTemplate")
            b:SetSize(30, 30)
            b:SetPoint("LEFT", top.bar, "RIGHT", 18 + (i - 1) * 35, 12)
            b.icon = b:CreateTexture(nil, "ARTWORK")
            b.icon:SetPoint("TOPLEFT", 1, -1)
            b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
            b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            b:SetScript("OnClick", function(self) if self.p.line ~= line then X.Open(self.p.line) end end)
            b:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
                GameTooltip:SetText(self.p.name, 1, 1, 1)
                GameTooltip:AddLine(("Skill %d of %d"):format(self.p.rank, self.p.cap), 0.8, 0.83, 0.87)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", GameTooltip_Hide)
            top.others[i] = b
        end
        local on = p.line == line
        if on then now = p end
        b.p = p
        b.icon:SetTexture(p.icon)
        b:SetAlpha(on and 1 or 0.6)
        local r, g, bl = W.Accent()
        if on then W.Paint(b, 0, 0, 0, 1, r, g, bl, 1) else W.Flat(b, 0.05, 0.05, 0.05, 1, 0.3, 0.3, 0.3, 1) end
        b:Show()
    end
    for i = #all + 1, #top.others do top.others[i]:Hide() end
    top.name:SetText(line and K.LineName(line) or "")
    top.icon:SetTexture(now and now.icon or 134400)
    top.bar:SetShown(now ~= nil)
    if now then
        local part = now.cap > 0 and min(1, now.rank / now.cap) or 0
        top.fill:SetWidth(max(1, (top.bar:GetWidth() - 2) * part))
        top.skill:SetText(("Skill %d / %d%s"):format(now.rank, now.cap, now.bonus > 0 and (" (+%d)"):format(now.bonus) or ""))
    end
end

local function SaveSize()
    local s = Set()
    s.w, s.h = floor(win:GetWidth() + 0.5), floor(win:GetHeight() + 0.5)
    local p, _, rel, x, y = win:GetPoint(1)
    if p then s.at = { p, rel, floor(x + 0.5), floor(y + 0.5) } end
end

local function Layout()
    local width, height = win:GetWidth(), win:GetHeight()
    local left = floor(max(286, min(400, width * 0.285)))
    local right = floor(max(250, min(380, width * 0.255)))
    list:SetPoint("TOPLEFT", PAD, -HEAD - GAP)
    list:SetPoint("BOTTOMLEFT", PAD, PAD)
    list:SetWidth(left)
    side:SetPoint("TOPRIGHT", -PAD, -HEAD - GAP)
    side:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    side:SetWidth(right)
    mid:SetPoint("TOPLEFT", PAD + left + GAP, -HEAD - GAP)
    mid:SetPoint("BOTTOMLEFT", PAD + left + GAP, PAD)
    -- What's inside is laid out by these: a scrolling area only has its own width a frame later.
    side.wide, side.room = right, right - 28
    mid.wide = width - 2 * PAD - 2 * GAP - left - right
    mid.room = mid.wide - 32
    mid:SetWidth(mid.wide)
    mid.scroll.body:SetWidth(mid.room)
    local x, room = 8, left - 16 - 3 * 4
    local wide = 0
    for _, b in ipairs(list.chips) do wide = wide + b.text:GetStringWidth() end
    for _, b in ipairs(list.chips) do
        local w = b.text:GetStringWidth() + (room - wide) / #list.chips
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", x, -38)
        x = x + w + 4
    end
    list.rows:Resize(height - HEAD - GAP - PAD - 118)
end

local function MakeWindow()
    local set = Set()
    win = CreateFrame("Frame", "ConvrgeForeverWorkshop", UIParent, "BackdropTemplate")
    win:SetSize(min(max(LEAST_W, set.w or WIDTH), UIParent:GetWidth() - 20), min(max(LEAST_H, set.h or HEIGHT), UIParent:GetHeight() - 20))
    local at = set.at or { "CENTER", "CENTER", 0, 20 }
    win:SetPoint(at[1], UIParent, at[2], at[3], at[4])
    win:SetFrameStrata("HIGH")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:SetResizable(true)
    if win.SetResizeBounds then win:SetResizeBounds(LEAST_W, LEAST_H) end
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", function() win:StopMovingOrSizing(); SaveSize() end)
    W.Flat(win, 0.067, 0.067, 0.067, 0.98, 0.2, 0.2, 0.2, 1)
    win:Hide()
    win.painted = CreateFrame("Frame", nil, win)
    win.painted:SetPoint("TOPRIGHT")
    win.painted:SetSize(HEAD * 5, HEAD)
    win.art = W.Art(win.painted, "left")

    local top = CreateFrame("Frame", nil, win)
    win.top = top
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(HEAD)
    top:SetFrameLevel(win:GetFrameLevel() + 6)
    top.others = {}
    top.icon = top:CreateTexture(nil, "ARTWORK")
    top.icon:SetSize(38, 38)
    top.icon:SetPoint("LEFT", 14, 0)
    top.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    top.name = W.Text(top, 19, 1, 1, 1)
    top.name:SetPoint("TOPLEFT", 62, -9)
    top.bar = CreateFrame("Frame", nil, top, "BackdropTemplate")
    top.bar:SetSize(210, 16)
    top.bar:SetPoint("TOPLEFT", 62, -35)
    W.Flat(top.bar, 0.05, 0.05, 0.05, 1, 0.22, 0.22, 0.22, 1)
    top.fill = top.bar:CreateTexture(nil, "ARTWORK")
    top.fill:SetPoint("TOPLEFT", 1, -1)
    top.fill:SetPoint("BOTTOMLEFT", 1, 1)
    W.OnAccent(function(r, g, b) top.fill:SetColorTexture(r * 0.6, g * 0.6, b * 0.6, 1) end)
    local words = CreateFrame("Frame", nil, top.bar)
    words:SetAllPoints()
    top.skill = W.Text(words, 11, 1, 1, 1)
    top.skill:SetPoint("CENTER")
    win.close = W.IconButton(top, "close", 26, function() C_TradeSkillUI.CloseTradeSkill() end)
    win.close:SetPoint("RIGHT", -10, 0)
    local gear = W.IconButton(top, "general", 26, function() CF.Open("crafts", "window") end, "Settings")
    gear:SetPoint("RIGHT", win.close, "LEFT", -2, 0)
    win.other = W.Button(top, "Game's window", 112, 22, function() X.Game(true) end)
    win.other:SetPoint("RIGHT", gear, "LEFT", -8, 0)
    W.Tooltip(win.other, "Shows the game's own window until you close it. There's a button on it to come back here.")
    local under = W.Divider(win)
    under:SetPoint("TOPLEFT", 1, -HEAD)
    under:SetPoint("TOPRIGHT", -1, -HEAD)

    MakeList()
    MakeMiddle()
    MakeSide()
    local grip = CreateFrame("Button", nil, win)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -1, 1)
    grip:SetFrameLevel(win:GetFrameLevel() + 20)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() win:StopMovingOrSizing(); SaveSize(); Draw() end)
    Layout()
    win:SetScript("OnSizeChanged", function() Layout(); if win:IsShown() then Draw("recipe"); DrawSide() end end)
    win:SetScript("OnShow", function()
        win.art:Set(W.Screen(7963781), HEAD * 5, HEAD, 0.4)
        win.look = 0
    end)
    win:SetScript("OnHide", function() win.art:Set(nil); target = nil end)
    -- Walking up to an anvil or a fire says nothing: the game's window looks as often.
    win:SetScript("OnUpdate", function(self, passed)
        self.look = (self.look or 0) + passed
        if self.look < 0.75 then return end
        self.look = 0
        CF.Try("crafting window", DrawMake)
    end)
    W.ApplySkin()
end

-- what "recipe": only the middle, for another amount.
function Draw(what)
    if not (win and win:IsShown()) then return end
    if what ~= "recipe" then
        DrawTop()
        DrawList()
    end
    DrawRecipe()
    if what ~= "recipe" then DrawSide() end
end

function Soon(f, wait)
    if f.soon then return end
    f.soon = true
    f:After(wait or 0.1, function() f.soon = nil; Draw() end)
end

---------------------------------------------------------------------------
-- In place of the game's window
---------------------------------------------------------------------------
local OTHERS = { "Skillet", "Skillet-Classic" }     -- they have a window of their own; the ones that hide the game's never get here
local function Aside() return CF.Bags.Aside("ProfessionsFrame") end

function X.Blocked()
    if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return "the Gamepad interface needs the game's own window" end
    for _, name in ipairs(OTHERS) do if CF.AddOnLoaded(name) then return name .. " shows your professions" end end
end

function X.On() return feature.active or false end
function X.Shown() return win ~= nil and win:IsShown() end
function X.Selected() return pick and K.Get(pick) or nil end
function X.Amount() return amount end
function X.UnderMouse()
    if not X.Shown() then return nil end
    for _, row in ipairs(list.rows.rows) do if row:IsShown() and row.item and row.item.r and row:IsMouseOver() then return row.item.r.id end end
end

function X.Select(id)
    local r = id and K.Get(id)
    if not r or r.line ~= line then return end
    pick, target = id, nil
    Mine().pick[line] = id
    list.rows:Reach(id)
    mid.scroll:ScrollTo(0)
    SetAmount(1)
    Draw()
end

-- Another profession is open: its list, and the recipe that was picked in it last.
local function Turn(now)
    if line == now then return end
    line = now
    Mine().line = now
    wipe(groups)
    wipe(kinds)
    search = ""
    list.search:SetText("")
    list.rows.offset = 0
    pick = nil
    amount = 1
    mid.box:SetText("1")
    local last = Mine().pick[now]
    if last and K.Get(last) then pick = last
    else for _, e in ipairs((X.Rows())) do if e.r then pick = e.r.id break end end end
    list.rows.data = X.Rows()
    if pick then list.rows:Reach(pick) end
end

-- What's open, for our window: the line, or nil and whether it may still come.
local function MyLine()
    if K.NotMine() then return nil end
    local now = K.OpenLine()
    if now then return #K.List(now) > 0 and now or nil end
    return nil, true
end

local function Peek(on)
    local a = Aside()
    if not a:IsAside() or a.peek == on then return end
    a:Peek(on)
    -- Where a window goes that you moved was worked out for the other size: it's put there again.
    local ui = CF.modules.ui
    local moved = ui and ui.running and ui.db.windows and ui.db.windows.ProfessionsFrame or CF.AddOnLoaded("EllesmereUI")
    if not (on and moved and UpdateUIPanelPositions) then return end
    C_Timer.After(0, function()
        if a.peek and ProfessionsFrame:IsShown() and not InCombatLockdown() then CF.Try("game window", UpdateUIPanelPositions, ProfessionsFrame) end
    end)
end

local function Look(f)
    local frame = ProfessionsFrame
    local was, ours, wait = X.Shown(), nil, nil
    if frame and frame:IsShown() and f.active and not byChoice and Aside():IsAside() and not X.Blocked() then
        local page = frame.CraftingPage
        if type(page) == "table" and page:IsShown() then ours, wait = MyLine() end
    end
    if wait then            -- the list is still on its way
        waited = waited or GetTime()
        if GetTime() - waited < 1 then f:After(0.1, Look) return end
    end
    waited = nil
    if ours then
        if not win then MakeWindow() end
        Turn(ours)
        Peek(false)
        win:Show()
        Draw()
        if M.db.workshopNews == true then
            M.db.workshopNews = "told"
            Say("your professions now open in one wide window with costs, profit, queue and plan. For the game's own, switch off Crafting window in /cf > Professions > Profession window.")
        end
    else
        if win then win:Hide() end
        if frame and frame:IsShown() then Peek(true) end
    end
    if f.back then f.back:SetShown(f.active and byChoice and frame and frame:IsShown() or false) end
    if was ~= X.Shown() then K.Beside(); K.Queue.Look() end
end

function X.Game(on)
    byChoice = on and true or false
    if on and pick then Ask("OpenRecipe", pick) end
    Look(feature)
end

function X.Open(now)
    if InCombatLockdown() then return Say("not in combat.") end
    now = now or Mine().line
    if not (now and K.Rank(now)) then now = K.Mine()[1] end
    if not now then return Say("you have no profession with recipes yet.") end
    if not Ask("OpenTradeSkill", now) then
        Say(("%s doesn't open from here right now. Open it from your spellbook."):format(K.LineName(now)))
    end
end

-- The game loads its window the first time it opens; it's put aside before it's shown.
local function Ready(f)
    local frame = ProfessionsFrame
    if not frame then return end
    if not Aside().want then Aside():Take() end
    if f.watching then return end
    f.watching = true
    local function Again() if f.active then CF.Try("crafting window", Look, f) end end
    frame:HookScript("OnShow", Again)
    frame:HookScript("OnHide", function() byChoice, waited = false, nil; Again() end)
    for _, name in ipairs({ "CraftingPage", "BookPage" }) do
        if type(frame[name]) == "table" then frame[name]:HookScript("OnShow", Again) end
    end
    f.back = W.Button(frame, "Back to our window", 140, 22, function() X.Game(false) end)
    f.back:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 2)
    f.back:SetClampedToScreen(true)
    f.back:Hide()
    W.ApplySkin()
end

local function Again(f) Ready(f); Look(f) end
local function Ended(f, unit) if Plain(unit) == "player" and X.Shown() then Soon(f, 0.2) end end

feature = CF:NewFeature("crafts", {
    key = "workshop", label = "Crafting window", page = "window",
    tip = "One wide window in place of the game's profession window: your recipes with how many you can make and the profit, the recipe with its materials "
        .. "and what they cost, where it comes from, the craft queue and the skill-up plan. Drag it by its edges, pull its corner to resize it. "
        .. "A button in it shows the game's window, for what only that one can do.",
    options = {
        { kind = "button", label = "Open it", width = 110, click = function() X.Open() end, when = function(f) return f.active end },
        { kind = "button", label = "Size and place as they were", width = 190, click = function()
            local s = Set()
            s.w, s.h, s.at = nil, nil, nil
            if win then
                win:ClearAllPoints()
                win:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
                win:SetSize(min(WIDTH, UIParent:GetWidth() - 20), min(HEIGHT, UIParent:GetHeight() - 20))
            end
        end, when = function(f) return f.active end },
        { kind = "note", label = "It works from the next time you open a profession. The auction house's cut and which profit counts as good are set under Facts about the recipe." },
    },
    events = {
        ADDON_LOADED = function(f) if ProfessionsFrame and not f.watching then Ready(f) end end,
        TRADE_SKILL_SHOW = Again,
        TRADE_SKILL_LIST_UPDATE = function(f) if X.Shown() and K.OpenLine() == line then Soon(f) else Look(f) end end,
        TRADE_SKILL_DATA_SOURCE_CHANGED = Look,
        OPEN_RECIPE_RESPONSE = function(f, id) f:After(0.05, function() if X.Shown() then X.Select(Num(id)) end end) end,
        GET_ITEM_INFO_RECEIVED = function(f, _, ok) if X.Shown() and Plain(ok) ~= false then wipe(worths); Soon(f, 0.3) end end,
        TRACKED_RECIPE_UPDATE = function() if X.Shown() then mid.track.Refresh() end end,
        UNIT_SPELLCAST_START = Ended,
        UNIT_SPELLCAST_INTERRUPTED = Ended,
        UNIT_SPELLCAST_SUCCEEDED = function(f, unit, _, spell)
            spell = Plain(unit) == "player" and Num(spell)
            if spell and not CF:Feature("crafts", "queue").active then K.Queue.Made(spell) end
            Ended(f, unit)
        end,
        UPDATE_TRADESKILL_CAST_STOPPED = function(f)
            if not CF:Feature("crafts", "queue").active then K.Queue.Stopped() end
            if X.Shown() then Soon(f, 0.2) end
        end,
    },
    Enable = function(f)
        f.soon, byChoice, waited = nil, false, nil
        Ready(f)
        if f.back then Look(f) end
    end,
    Disable = function(f)
        if win then win:Hide() end
        if f.back then f.back:Hide() end
        Aside():Give()
        K.Beside()
        K.Queue.Look()
    end,
})

table.remove(M.features)                    -- first on its page
for i, f in ipairs(M.features) do if f.page == "window" then table.insert(M.features, i, feature) break end end

K.OnChange(function(bags)
    wipe(held)
    wipe(cans)
    if not bags then wipe(worths); plan = nil end
    if X.Shown() then Draw() end
end)
CF.On("PLAYER_LOGIN", function() CF.Market.OnPrices(function() wipe(worths); plan = nil; if X.Shown() then Soon(feature) end end) end)

-- Whoever has the facts beside the game's window gets the window they've moved into, once.
function M:OnLogin()
    if self.db.workshopNews ~= nil then return end
    local had = CF:Feature("crafts", "recipeInfo").db.on and not feature.db.on
    self.db.workshopNews = had and true or false
    if had then feature.db.on = true end
end

K.Command("craft", function()
    if not feature.active then
        Say("switch Crafting window on first: it's on this page.")
        return CF.Open("crafts", "window")
    end
    X.Open()
end, "/cf craft")
