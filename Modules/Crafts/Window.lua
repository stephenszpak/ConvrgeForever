-- Professions: beside and over the game's profession window: facts about the recipe that's
-- picked, marks on the list, the time a run of crafts takes, and searching the auction house.
--
--   K.Sheet(parent, width)    a small panel of rows: :Fill{ { text, value, header, tip, click, spark, line } }
--   K.Short(copper)           "12g 30s", at most two units
--   K.Profit(recipe)          { cost, unknown = { itemID, ... }, sale, vendor, profit, percent } of one craft; sale is
--                             what's left of the auction price, and profit is nil while a price isn't known
--   K.Makes(recipe, bank)     how many can be made with what's in the bags (and the bank)
--   K.Selected()              the recipe picked in the window
--   K.UnderMouse()            the spell ID of the recipe the mouse is over in the list
--   K.OpenLine()              the skill line of the window that's open, nil without one of your own
--   K.NotMine()               what's open is somebody else's: a link, the guild's, an NPC's
--   K.StandIn()               our crafting window (Workshop.lua) is there in place of the game's
--   K.Beside()                what stands beside the game's window and on its list looks again whether it should
--   K.SourceRow(source)       where a recipe comes from, as a row; K.Tint(profit, text) grey, white, green or red
--   K.WindowOpen(), K.Clock(seconds), K.ItemName(itemID), K.ItemTip(itemID)
--   K.Notice(itemID)          remembers today's price, if it's known; K.History(itemID) = { { day, copper }, ... }, the market's own when it has more days
--   K.SearchAH(itemID)        searches the auction house for it; only from a click
--   K.ItemClick(itemID)       a click on an item in one of our lists
--
-- Our parts are children of the window or of its rows, so they come and go with them. Nothing is
-- written into the game's frames. Saved: db.history[itemID] = { { day, copper }, ... }, oldest first.

local _, CF = ...
local K = CF.Crafts
local M = CF.modules.crafts
local W, D, Plain = CF.W, CF.Display, CF.Plain
local floor, max, min, huge = math.floor, math.max, math.min, math.huge

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Say(text) CF.Print(text, M.title) end
local function Hint(tt, text) tt:AddLine(text, 0.4, 0.8, 1, true) end

-- Bursts of events: fn(f) once, a moment after the first.
local function Soon(f, fn, wait)
    if f.soon then return end
    f.soon = true
    f:After(wait or 0.05, function() f.soon = nil; fn(f) end)
end

function K.Short(copper)
    local sign = copper < 0 and "-" or ""
    copper = floor(math.abs(copper) + 0.5)
    local g, s, c = floor(copper / 10000), floor(copper / 100) % 100, copper % 100
    if g >= 100 or g > 0 and s == 0 then return sign .. g .. "g" end
    if g > 0 then return ("%s%dg %ds"):format(sign, g, s) end
    if s > 0 then return sign .. s .. "s" .. (c > 0 and s < 10 and " " .. c .. "c" or "") end
    return sign .. c .. "c"
end

---------------------------------------------------------------------------
-- A small panel of rows
---------------------------------------------------------------------------
local ROW, PAD, BARS = 16, 8, 30

local function Spark(row)
    row.bars = {}
    for i = 1, BARS do
        local t = row:CreateTexture(nil, "ARTWORK")
        t:SetColorTexture(W.Accent())
        row.bars[i] = t
    end
end

-- points = { [1..30] = copper }, 30 is today; days without a price stay empty.
local function DrawSpark(row, points, width)
    if not row.bars then Spark(row) end
    local lo, hi = huge, 0
    for _, v in pairs(points) do lo, hi = min(lo, v), max(hi, v) end
    local step = width / BARS
    for i, t in ipairs(row.bars) do
        local v = points[i]
        t:SetShown(v ~= nil)
        if v then
            t:ClearAllPoints()
            t:SetPoint("BOTTOMLEFT", (i - 1) * step, 1)
            t:SetSize(max(1, step - 1), 4 + (hi > lo and (v - lo) / (hi - lo) or 0.5) * 18)
        end
    end
end

function K.Sheet(parent, width)
    local s = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(s, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    s:SetSize(width, 40)
    s:SetClampedToScreen(true)
    s:EnableMouse(true)
    s.rows, s.foot = {}, 0
    local function NewRow(i)
        local r = CreateFrame("Button", nil, s)
        r:SetHeight(ROW)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r.value = W.Text(r, 11, 1, 1, 1)
        r.value:SetPoint("RIGHT")
        r.value:SetJustifyH("RIGHT")
        r.text = W.Text(r, 11)
        r.text:SetPoint("LEFT")
        r.text:SetPoint("RIGHT", r.value, "LEFT", -6, 0)
        r.track = r:CreateTexture(nil, "ARTWORK")
        r.track:SetColorTexture(1, 1, 1, 0.09)
        r.track:SetHeight(4)
        r.fill = r:CreateTexture(nil, "OVERLAY")
        r.fill:SetPoint("LEFT", r.track, "LEFT")
        r.fill:SetHeight(4)
        r:SetScript("OnClick", function(self, button) if self.item.click then GameTooltip:Hide(); self.item.click(button) end end)
        r:SetScript("OnEnter", function(self)
            if not self.item.tip then return W.ShowTruncated(self, { self.text }) end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            CF.Try("crafts tooltip", self.item.tip, GameTooltip)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", GameTooltip_Hide)
        s.rows[i] = r
        return r
    end
    function s:Fill(rows)
        local y = PAD
        for i, item in ipairs(rows) do
            local r = self.rows[i] or NewRow(i)
            if item.header and i > 1 then y = y + 6 end
            r.item = item
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", PAD, -y)
            r:SetPoint("TOPRIGHT", -PAD, -y)
            local h = item.spark and 26 or ROW
            r:SetHeight(h)
            r.text:SetText(item.text or "")
            if item.header then r.text:SetTextColor(W.AccentForText()) else r.text:SetTextColor(0.9, 0.9, 0.9) end
            r.value:SetText(item.value or "")
            -- bar = 0 to 1: a small one between the words and the number
            r.track:SetShown(item.bar ~= nil)
            r.fill:SetShown((item.bar or 0) > 0)
            if item.bar then
                local wide = self:GetWidth() - 2 * PAD
                local room = floor(wide * 0.26)
                r.track:ClearAllPoints()
                r.track:SetPoint("LEFT", floor(wide * 0.5), 0)
                r.track:SetWidth(room)
                r.fill:SetWidth(max(1, room * min(1, item.bar)))
                local c = item.color
                if c then r.fill:SetColorTexture(c[1], c[2], c[3]) else r.fill:SetColorTexture(W.Accent()) end
            end
            if item.spark then DrawSpark(r, item.spark, self:GetWidth() - 2 * PAD)
            elseif r.bars then for _, t in ipairs(r.bars) do t:Hide() end end
            r:Show()
            y = y + h
        end
        for i = #rows + 1, #self.rows do self.rows[i]:Hide() end
        self:SetHeight(y + PAD + self.foot)
    end
    return s
end

---------------------------------------------------------------------------
-- The game's window
---------------------------------------------------------------------------
local function Page() return ProfessionsFrame and ProfessionsFrame.CraftingPage end
local function IsOpen() local p = Page(); return p and p:IsVisible() or false end
K.WindowOpen = IsOpen
function K.StandIn() return K.Workshop and K.Workshop.Shown() or false end
local function GameOpen() return IsOpen() and not K.StandIn() end        -- the game's window is the one you look at

function K.NotMine()
    local U = C_TradeSkillUI
    for _, name in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild", "IsTradeSkillGuildMember", "IsNPCCrafting", "IsRuneforging" }) do
        if U and U[name] and Plain((U[name]())) then return true end
    end
    return false
end
function K.OpenLine()
    local U = C_TradeSkillUI
    if not U or K.NotMine() then return nil end
    local info = U.GetBaseProfessionInfo and U.GetBaseProfessionInfo()
    local line = type(info) == "table" and Num(info.professionID)
    if not line or line == 0 then
        info = U.GetChildProfessionInfo and U.GetChildProfessionInfo()
        line = type(info) == "table" and (Num(info.parentProfessionID) or Num(info.professionID))
    end
    return line and line > 0 and K.Base(line) or nil
end

function K.Selected()
    if K.StandIn() then return K.Workshop.Selected() end
    local form = Page() and Page().SchematicForm
    local info = form and form.GetRecipeInfo and form:GetRecipeInfo()
    local id = type(info) == "table" and Num(info.recipeID)
    return id and K.Get(id) or nil
end

-- fn(f, page) as the window opens. The first time it's still being loaded, and it shows a moment after the
-- event, so it's called again (hooks are only made once).
local function Attach(f, fn)
    if Page() then fn(f, Page()) end
    f:After(0.3, function() if Page() then fn(f, Page()) end end)
end

---------------------------------------------------------------------------
-- Money
---------------------------------------------------------------------------
local info        -- the recipeInfo feature, which holds the settings for the sums

function K.Profit(r)
    local cost, unknown = K.Cost(r, 1)
    local auction, vendor = K.Value(r)
    local sale = auction and floor(auction * (100 - (info:Opt("cut") or 5)) / 100 + 0.5)
    local out = { cost = cost, unknown = unknown, sale = sale, vendor = vendor }
    local best = sale and max(sale, vendor or 0) or nil
    if best and #unknown == 0 then
        out.profit = best - cost
        out.percent = cost > 0 and out.profit / cost * 100 or nil
    end
    return out
end

-- Grey below one limit, green from the other, red for a loss.
function K.Tint(p, text)
    if p.profit < 0 then return W.C("e06060", text) end
    local percent = p.percent or huge
    return W.C(percent < info:Opt("low") and W.GREY or percent >= info:Opt("good") and W.GREEN or "ffffff", text)
end

function K.Makes(r, withBank)
    local n = huge
    for _, g in ipairs(r.reagents) do
        local bags, bank = K.Have(g[1])
        n = min(n, floor((bags + (withBank and bank or 0)) / g[2]))
    end
    return n < huge and n or 0
end

local DAY = 86400
-- What the market's scans saw, when that's more days than we happened to see here: { { day, lowest }, ... }.
local function Scanned(id)
    local A, out = CF.Market, {}
    for _, d in ipairs(A and A.History and A.History(id) or {}) do
        if d[2] and d[1] > floor(time() / DAY) - BARS then out[#out + 1] = { d[1], d[2] } end
    end
    return out
end
function K.History(id)
    local own, scans = M.db.history and M.db.history[id] or {}, Scanned(id)
    return #scans > #own and scans or own
end
function K.Notice(id)
    local copper, _, when = CF.Items.Price(id)
    if not copper then return end
    local today = floor(time() / DAY)
    local day = min(today, floor((Num(when) or time()) / DAY))
    M.db.history = M.db.history or {}
    local list = M.db.history[id] or {}
    while list[1] and list[1][1] <= today - BARS do table.remove(list, 1) end
    local last = list[#list]
    if last and last[1] == day then last[2] = copper
    -- Without a time an unchanged price may be an old one: it's no news.
    elseif day > today - BARS and (not last or last[1] < day and (when or last[2] ~= copper)) then list[#list + 1] = { day, copper } end
    M.db.history[id] = #list > 0 and list or nil
end

local function Points(list)
    local today, out = floor(time() / DAY), {}
    for _, p in ipairs(list) do out[BARS - (today - p[1])] = p[2] end
    return out
end

---------------------------------------------------------------------------
-- The auction house
---------------------------------------------------------------------------
local atAH = false
local function ItemName(id)
    local name = Plain(C_Item.GetItemNameByID(id))
    if type(name) == "string" and name ~= "" then return name end
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
end
K.ItemName = function(id) return ItemName(id) or "Item " .. id end

function K.SearchAH(id)
    local f, A, name = CF:Feature("crafts", "ahSearch"), C_AuctionHouse, ItemName(id)
    local frame = AuctionHouseFrame
    if not (f.active and atAH and frame and name and A.SendBrowseQuery) then return false end
    -- Its name goes in the search box; the query is the one the Search button sends.
    local ok, typed = CF.Try("auction house search", frame.SetSearchText, frame, name)
    if not ok then return false end
    if not typed then Say("open the Buy tab first.") return true end
    if not (frame.BrowseResultsFrame and frame.BrowseResultsFrame:IsVisible()) then Say("its name is in the search box: press Search.") return true end
    if A.IsThrottledMessageSystemReady and not A.IsThrottledMessageSystemReady() then Say("the auction house is still busy, click again in a moment.") return true end
    local order = Enum.AuctionHouseSortOrder
    A.SendBrowseQuery({ searchString = name, filters = {},
        sorts = { { sortOrder = order.Price, reverseSort = false }, { sortOrder = order.Name, reverseSort = false } } })
    return true
end

function K.ItemClick(id)
    if IsShiftKeyDown() then
        if K.SearchAH(id) then return end
        local link = Plain((select(2, C_Item.GetItemInfo(id))))
        if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
    elseif K.Gather then K.Gather.Open(id) end
end
local function ItemTip(id)
    return function(tt)
        tt:SetItemByID(id)
        if K.Gather then K.Gather.Tip(tt, id) end
        local f = CF:Feature("crafts", "ahSearch")
        Hint(tt, f.active and atAH and "Shift-click: search for it" or "Shift-click: put it in the chat line")
    end
end
K.ItemTip = ItemTip

---------------------------------------------------------------------------
-- The recipe that's picked
---------------------------------------------------------------------------
local WHERE = { trainer = "Trainer", vendor = "Vendor", drop = "Drop", quest = "Quest", item = "A recipe item", start = "Known from the start" }

function K.SourceRow(s)
    local who, more = s.from, 0
    if s.who and s.who[1] then who, more = s.who[1].name, #s.who - 1 end
    if s.kind == "drop" and not who then who = "all over the world" end
    local p = s.who and s.who[1]
    return {
        text = (WHERE[s.kind] or s.kind) .. (who and ": " .. who or "") .. (more > 0 and " and " .. more .. " more" or ""),
        value = s.cost and K.Short(s.cost) or "",
        tip = function(tt)
            tt:SetText(WHERE[s.kind] or s.kind, 1, 1, 1)
            for i, x in ipairs(s.who or {}) do
                if i > 12 then tt:AddLine("and more", 0.7, 0.7, 0.7) break end
                tt:AddDoubleLine(x.name, x.map and CF.Map.MapName(x.map) or "", 0.9, 0.9, 0.9, 0.7, 0.7, 0.7)
            end
            if s.from then tt:AddLine(s.from, 0.9, 0.9, 0.9, true) end
            if s.old then tt:AddLine("Known from Classic; it may differ here.", 0.7, 0.7, 0.7, true) end
            if p and p.map and p.x then Hint(tt, "Click: show the way") end
        end,
        click = p and p.map and p.x and function() CF.Map.Go(p.map, p.x, p.y, p.name) end or nil,
    }
end

function K.ColorTip(tt)
    tt:SetText("The skill at which its color changes", 1, 1, 1)
    tt:AddLine("Orange: always a skill point. Yellow: often. Green: seldom. Grey: none any more.", 0.8, 0.8, 0.8, true)
end

local function InfoRows(f, r)
    local rows = {}
    local function Row(text, value, tip, click) rows[#rows + 1] = { text = text, value = value, tip = tip, click = click } end
    local function Head(text, value) rows[#rows + 1] = { text = text, value = value, header = true } end
    local function Colored(color, text)
        local c = K.COLORS[color]
        return ("|cff%02x%02x%02x%s|r"):format(c[1] * 255, c[2] * 255, c[3] * 255, text)
    end
    if f:Opt("skill") then
        local rank = K.Rank(r.line)
        Head("Skill", rank and tostring(rank) or "")
        Row("Orange, yellow, green, grey at", ("%s %s %s %s"):format(Colored("orange", r.guess and "?" or r.learn or "?"),
            Colored("yellow", r.yellow or "?"), Colored("green", r.green or "?"), Colored("grey", r.grey or "?")), K.ColorTip)
        local chance = rank and K.Chance(r, rank)
        Row("Chance of a skill point", chance and Colored(K.Color(r, rank), ("%s%d%%"):format(chance > 0 and chance < 1 and "about " or "", chance * 100 + 0.5)) or "?")
    end
    if f:Opt("reagents") then
        Head("Materials", "bags, bank, alts")
        for _, g in ipairs(r.reagents) do
            local bags, bank, others = K.Have(g[1])
            Row(g[2] .. " " .. W.ItemName(g[1]), ("%s  %d  %d"):format(W.C(bags >= g[2] and W.GREEN or bags + bank >= g[2] and W.YELLOW or W.RED, bags), bank, others),
                ItemTip(g[1]), function() K.ItemClick(g[1]) end)
        end
        local n, all = K.Makes(r), K.Makes(r, true)
        Row("You can make", all > n and ("%d, %d with the bank"):format(n, all) or tostring(n))
    end
    if f:Opt("money") then
        local p = K.Profit(r)
        Head("Money")
        Row("Materials cost", #p.unknown == #r.reagents and W.C(W.GREY, "not known") or (#p.unknown > 0 and "over " or "") .. K.Short(p.cost), function(tt)
            tt:SetText("Materials cost", 1, 1, 1)
            for _, g in ipairs(r.reagents) do
                local unit, from = K.Unit(g[1])
                tt:AddDoubleLine(g[2] .. " " .. K.ItemName(g[1]), unit and ("%s (%s)"):format(K.Short(unit * g[2]), from) or "not known", 0.9, 0.9, 0.9, 1, 1, 1)
            end
        end)
        if r.item then
            Row("Sells for, after the auction cut", p.sale and K.Short(p.sale) or W.C(W.GREY, "not known"))
            if p.vendor and p.vendor > 0 then Row("A vendor pays", K.Short(p.vendor)) end
            Row(p.profit and p.profit < 0 and "Loss" or "Profit", p.profit and K.Tint(p, K.Short(p.profit) .. (p.percent and (" (%d%%)"):format(floor(p.percent + 0.5)) or "")) or W.C(W.GREY, "not known"))
        end
    end
    local list = f:Opt("history") and r.item and K.History(r.item) or {}
    if #list > 0 then
        local lo, hi = huge, 0
        for _, x in ipairs(list) do lo, hi = min(lo, x[2]), max(hi, x[2]) end
        Head("Price, last 30 days", lo < hi and K.Short(lo) .. " to " .. K.Short(hi) or K.Short(lo))
        rows[#rows + 1] = { spark = Points(list), tip = function(tt)
            tt:SetText("Prices seen", 1, 1, 1)
            for i = #list, max(1, #list - 9), -1 do tt:AddDoubleLine(date("%b %d", list[i][1] * DAY + DAY / 2), K.Short(list[i][2]), 0.7, 0.7, 0.7, 1, 1, 1) end
        end }
    end
    if f:Opt("sources") then
        Head("Comes from")
        local from = K.Reachable(r)
        for i = 1, min(4, #from) do rows[#rows + 1] = K.SourceRow(from[i]) end
        if #from == 0 then Row(W.C(W.GREY, "Not known")) end
    end
    return rows
end

local function DrawInfo(f)
    local panel = f.panel
    if not panel then return end
    local r = GameOpen() and K.Selected()
    panel:SetShown(r and true or false)
    if not r then return end
    for _, g in ipairs(r.reagents) do K.Notice(g[1]) end
    if r.item then K.Notice(r.item) end
    panel.star.text:SetText(K.IsFavorite(r.id) and "Not a favorite" or "Favorite")
    panel:Fill(InfoRows(f, r))
end

-- Beside the window: past the game's own tabs on the right.
local function PlaceInfo(f)
    local panel, side = f.panel, f:Opt("side")
    if not panel then return end
    panel:SetWidth(f:Opt("width"))
    panel:ClearAllPoints()
    if side == "LEFT" then panel:SetPoint("TOPRIGHT", ProfessionsFrame, "TOPLEFT", -4, 0)
    else panel:SetPoint("TOPLEFT", ProfessionsFrame, "TOPRIGHT", f:Opt("gap"), 0) end
end

local function InfoOn(f, page)
    if not f.panel then
        local panel = K.Sheet(page, f:Opt("width"))
        f.panel = panel
        panel.foot = 28
        panel:SetFrameLevel(page:GetFrameLevel() + 20)
        panel.queue = W.Button(panel, "Add to queue", 100, 20, function()
            local r = K.Selected()
            if r and K.Queue then K.Queue.Add(r.id, K.Queue.Amount()) end
        end)
        panel.queue:SetPoint("BOTTOMLEFT", PAD, PAD)
        W.Tooltip(panel.queue, "Adds as many as the window's own box says.")
        panel.star = W.Button(panel, "Favorite", 100, 20, function()
            local r = K.Selected()
            if r then K.SetFavorite(r.id, not K.IsFavorite(r.id)); DrawInfo(f) end
        end)
        panel.star:SetPoint("BOTTOMRIGHT", -PAD, PAD)
        W.ApplySkin()
    end
    local function Again() Soon(f, DrawInfo) end
    if page.SchematicForm then f:Hook(page.SchematicForm, "Init", Again) end
    PlaceInfo(f)
    DrawInfo(f)
end

info = CF:NewFeature("crafts", {
    key = "recipeInfo", label = "Facts about the recipe", page = "window",
    tip = "A panel beside the profession window: when the recipe turns yellow, green and grey, what you have of the materials, cost and profit, "
        .. "prices seen lately and where the recipe comes from. Prices are those Auctionator or our Consumables know: nothing is searched for. With Crafting window on it only stands beside the game's own window.",
    options = {
        { key = "skill", label = "Skill levels and the chance of a point", default = true },
        { key = "reagents", label = "Materials you have, and how many you can make", default = true },
        { key = "money", label = "Cost, price and profit", default = true },
        { key = "history", label = "Prices of the last 30 days", default = true, tip = "Remembers the prices we happen to see, one a day." },
        { key = "sources", label = "Where the recipe comes from", default = true },
        { key = "cut", label = "The auction house keeps, in percent", kind = "stepper", min = 0, max = 15, step = 1, big = 5, default = 5 },
        { key = "low", label = "Grey below a profit of, percent of the cost", kind = "stepper", min = 0, max = 100, step = 5, big = 20, default = 10 },
        { key = "good", label = "Green from a profit of, percent of the cost", kind = "stepper", min = 0, max = 300, step = 5, big = 50, default = 30 },
        { key = "side", label = "Side of the window", kind = "choice", choices = { { "RIGHT", "Right" }, { "LEFT", "Left" } }, default = "RIGHT" },
        { key = "gap", label = "Space for what's already on the right", kind = "stepper", min = 0, max = 400, step = 4, big = 40, default = 48,
          tip = "The game has its tabs there, and EllesmereUI's profession window can show lists there.", when = function(f) return f:Opt("side") == "RIGHT" end },
        { key = "width", label = "Width", kind = "stepper", min = 200, max = 400, step = 10, big = 50, default = 250 },
    },
    events = {
        TRADE_SKILL_SHOW = function(f) Attach(f, InfoOn) end,
        TRADE_SKILL_LIST_UPDATE = function(f) Soon(f, DrawInfo) end,
    },
    Enable = function(f)
        f.soon = nil
        for id, list in pairs(M.db.history or {}) do
            if not list[#list] or list[#list][1] < time() / DAY - 60 then M.db.history[id] = nil end
        end
        if Page() then InfoOn(f, Page()) end
    end,
    Changed = function(f) PlaceInfo(f); DrawInfo(f); if K.DrawMarks then K.DrawMarks() end end,
    Disable = function(f) if f.panel then f.panel:Hide() end end,
})
K.OnChange(function() if info.active and IsOpen() then Soon(info, DrawInfo) end end)

---------------------------------------------------------------------------
-- Marks on the list of recipes
---------------------------------------------------------------------------
local marks = {}         -- [row of the game's list] = our mark on it, for good: the game uses its rows again

-- EllesmereUI writes the chance of a skill point at the end of each row.
local function Inset()
    local db = EllesmereUIDB
    if CF.AddOnLoaded("EllesmereUIBlizzardSkin") and type(db) == "table" and db.professionTabs ~= false and db.reskinProfessions ~= false
        and db.professionRowChance ~= false then return 44 end
    return 4
end

local function NewMark(row)
    local m = CreateFrame("Frame", nil, row)
    m:SetHeight(16)
    m:SetFrameLevel(row:GetFrameLevel() + 5)
    m.back = m:CreateTexture(nil, "BACKGROUND")     -- a long name runs under the numbers
    m.back:SetAllPoints()
    m.star = CreateFrame("Button", nil, m)
    m.star:SetSize(14, 14)
    m.star:SetPoint("RIGHT")
    m.star.tex = m.star:CreateTexture(nil, "ARTWORK")
    m.star.tex:SetAllPoints()
    m.star.tex:SetAtlas("auctionhouse-icon-favorite")
    m.star:SetScript("OnClick", function() if m.id then K.SetFavorite(m.id, not K.IsFavorite(m.id)); K.DrawMarks() end end)
    W.Tooltip(m.star, "Favorite on all your characters")
    m.text = W.Text(m, 11)
    m.text:SetJustifyH("RIGHT")
    marks[row] = m
    return m
end

local function RowRecipe(row)
    local node = row.GetElementData and row:GetElementData()
    local data = type(node) == "table" and node.GetData and node:GetData()
    local recipe = type(data) == "table" and data.recipeInfo
    return recipe and Num(recipe.recipeID) or nil
end

-- The recipe of the row the mouse is over.
function K.UnderMouse()
    if K.StandIn() then return K.Workshop.UnderMouse() end
    local box = Page() and Page().RecipeList and Page().RecipeList.ScrollBox
    if not (box and IsOpen() and box:IsMouseOver()) then return nil end
    for _, row in ipairs(box:GetFrames() or {}) do if row:IsMouseOver() then return RowRecipe(row) end end
end

local list
local function DrawMarks(f)
    local box = Page() and Page().RecipeList and Page().RecipeList.ScrollBox
    if not (box and f.active and GameOpen() and box.GetFrames) then return end
    local what, star, inset = f:Opt("what"), f:Opt("star"), Inset()
    local seen = {}
    local red, green, blue = W.Shade(0.04)
    for _, row in ipairs(box:GetFrames() or {}) do
        local id = RowRecipe(row)
        local r = id and K.Get(id)
        if r then
            local m, words = marks[row] or NewMark(row), {}
            seen[row], m.id = true, id
            if f:Opt("count") then
                local n = K.Makes(r, true)
                if n > 0 then words[1] = W.C("ffffff", "x" .. n) end
            end
            if what ~= "NONE" then
                local p = K.Profit(r)
                if what == "PROFIT" and p.profit then words[#words + 1] = K.Tint(p, K.Short(p.profit))
                elseif what == "PERCENT" and p.percent then words[#words + 1] = K.Tint(p, floor(p.percent + 0.5) .. "%")
                elseif what == "COST" and #p.unknown == 0 then words[#words + 1] = W.C("ffffff", K.Short(p.cost)) end
            end
            m.star:SetShown(star)
            m.star.tex:SetDesaturated(not K.IsFavorite(id))
            m.star:SetAlpha(K.IsFavorite(id) and 1 or 0.3)
            m.text:ClearAllPoints()
            m.text:SetPoint("RIGHT", star and -17 or -2, 0)
            m.text:SetText(table.concat(words, "  "))
            m.back:SetColorTexture(red, green, blue, #words > 0 and 0.8 or 0)
            m:SetWidth(max(1, (#words > 0 and m.text:GetStringWidth() + 6 or 0) + (star and 16 or 0)))
            m:ClearAllPoints()
            m:SetPoint("RIGHT", row, "RIGHT", -inset, 0)
            m:SetShown(star or #words > 0)
        end
    end
    for row, m in pairs(marks) do if not seen[row] then m:Hide() end end
end
function K.DrawMarks() if list.active and IsOpen() then Soon(list, DrawMarks, 0) end end

local function MarksOn(f, page)
    local box = page.RecipeList and page.RecipeList.ScrollBox
    if not box then return end
    f:Hook(box, "Update", K.DrawMarks)      -- scrolling, folding and a new list all end there
    K.DrawMarks()
end

list = CF:NewFeature("crafts", {
    key = "listMarks", label = "Marks on the recipe list", page = "window",
    tip = "Profit or cost, how many you can make, and a star for favorites, at the end of each recipe in the game's list. "
        .. "What counts as a good profit is set under Facts about the recipe. Crafting window has a list of its own.",
    options = {
        { key = "what", label = "Money", kind = "choice", default = "PROFIT",
          choices = { { "PROFIT", "Profit" }, { "PERCENT", "In percent" }, { "COST", "Cost" }, { "NONE", "None" } } },
        { key = "count", label = "How many you can make, bank included", default = false },
        { key = "star", label = "A star to click for favorites", default = true },
    },
    events = {
        TRADE_SKILL_SHOW = function(f) Attach(f, MarksOn) end,
        TRADE_SKILL_LIST_UPDATE = K.DrawMarks,
    },
    Enable = function(f) f.soon = nil; if Page() then MarksOn(f, Page()) end end,
    Changed = function() K.DrawMarks() end,
    Disable = function() for _, m in pairs(marks) do m:Hide() end end,
})
K.OnChange(function() K.DrawMarks() end)
function K.Beside()
    if info.active then DrawInfo(info) end
    K.DrawMarks()
end

---------------------------------------------------------------------------
-- How long a run of crafts takes
---------------------------------------------------------------------------
local run

local function Clock(s)
    s = floor(s + 0.5)
    if s >= 3600 then return ("%d:%02d:%02d"):format(s / 3600, s / 60 % 60, s % 60) end
    return ("%d:%02d"):format(s / 60, s % 60)
end
K.Clock = Clock

-- The game's bars, seen through while ours shows. They're never hidden, and get back what they had.
local through = {}
local function SeeThrough(on)
    for _, name in ipairs({ "PlayerCastingBarFrame", "OverlayPlayerCastingBarFrame" }) do
        local bar = _G[name]
        if bar and bar.SetAlpha then
            if on then
                through[name] = through[name] or bar:GetAlpha()
                bar:SetAlpha(0)
            elseif through[name] then
                bar:SetAlpha(through[name])
                through[name] = nil
            end
        end
    end
end

local function StopRun(f)
    run = nil
    if f.ticker then f.ticker:Cancel(); f.ticker = nil end
    SeeThrough(false)
    if f.bar and not f.sample then f.bar:Hide() end
end

local function ShowRun(f, name, icon, done, total, seconds, fraction)
    local b = f.bar
    b.icon:SetTexture(icon or 134400)
    b.label:SetText(name)
    b.value:SetText(total > 1 and ("%d left  %s"):format(total - done, Clock(seconds)) or Clock(seconds))
    b:Set(fraction)
    b:Show()
end

local function Tick(f)
    if not run then return end
    local now = GetTime()
    local left = Num(C_TradeSkillUI.GetRemainingRecasts()) or 0
    if now > run.ends + 2 then return StopRun(f) end      -- nothing came after the last one
    local seconds = max(0, run.ends - now) + left * run.each
    run.total = max(run.total, left + 1)
    if not f.sample then
        ShowRun(f, run.name, run.icon, run.total - left - 1, run.total, seconds, 1 - seconds / (run.total * run.each))
    end
    if f:Opt("hideGame") then SeeThrough(true) end
end

local function CastStarted(f, unit)
    if Plain(unit) ~= "player" then return end
    local name, _, icon, starts, ends, trade, _, _, spell = UnitCastingInfo("player")
    name, starts, ends, spell = Plain(name), Num(starts), Num(ends), Num(spell)
    if Plain(trade) ~= true or not (name and starts and ends and spell) then return end
    local left = Num(C_TradeSkillUI.GetRemainingRecasts()) or 0
    if left == 0 and not run and not f:Opt("single") then return end
    if not run or run.spell ~= spell then run = { spell = spell, total = left + 1 } end
    run.name, run.icon, run.ends, run.each = name, Plain(icon), ends / 1000, max(0.1, (ends - starts) / 1000)
    f.ticker = f.ticker or f:Every(0.1, Tick)
    Tick(f)
end

local function CastEnded(f, unit)
    if Plain(unit) ~= "player" or not run then return end
    if (Num(C_TradeSkillUI.GetRemainingRecasts()) or 0) == 0 then StopRun(f) end
end

CF:NewFeature("crafts", {
    key = "craftTimer", label = "Time left while crafting", page = "window",
    tip = "A bar with how many are left to make and how long that takes. Move it with /cf move.",
    options = {
        { key = "single", label = "For a single craft too", default = false },
        { key = "hideGame", label = "Make the game's cast bar see-through meanwhile", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 500, step = 10, big = 50, default = 260 },
        { key = "height", label = "Height", kind = "stepper", min = 14, max = 40, step = 1, big = 5, default = 20 },
    },
    events = {
        UNIT_SPELLCAST_START = CastStarted,
        UNIT_SPELLCAST_SUCCEEDED = function(f, unit, _, spell) if run and Num(spell) == run.spell then CastEnded(f, unit) end end,
        UNIT_SPELLCAST_INTERRUPTED = function(f, unit) if Plain(unit) == "player" and run then StopRun(f) end end,
        UPDATE_TRADESKILL_CAST_STOPPED = function(f, scrapping) if run and not Plain(scrapping) then StopRun(f) end end,
    },
    Enable = function(f)
        if not f.bar then
            local bar = D.Bar(UIParent)
            f.bar = bar
            bar:Hide()
            CF.Layout.Register("crafts.timer", {
                frame = bar, label = "Crafting time", default = { "BOTTOM", "BOTTOM", 0, 240 }, place = true, fixedSize = true,
                active = function() return f.active end,
                preview = function(on)
                    f.sample = on and f.active
                    if f.sample then ShowRun(f, "Runecloth Bandage", nil, 4, 20, 48, 0.2) elseif not run then bar:Hide() end
                end,
            })
        end
        f.bar:Style({ width = f:Opt("width"), height = f:Opt("height") })
    end,
    Changed = function(f)
        f.bar:Style({ width = f:Opt("width"), height = f:Opt("height") })
        if not f:Opt("hideGame") then SeeThrough(false) end
    end,
    Disable = function(f) f.sample = nil; StopRun(f) end,
})

---------------------------------------------------------------------------
-- Looking things up at the auction house
---------------------------------------------------------------------------
local function LookUp(id, value)
    return { label = W.ItemName(id), value = value, icon = Plain(C_Item.GetItemIconByID(id)) or 134400,
        tip = function(tt) tt:SetItemByID(id); Hint(tt, "Click: search for it") end, click = function() K.SearchAH(id) end }
end

local function DrawAH(f)
    local rows, seen = {}, {}
    if atAH and f:Opt("missing") and K.Queue then
        for _, x in ipairs(K.Queue.Missing()) do
            if x.n > 0 then
                if #rows == 0 then rows[1] = { label = W.C(W.YELLOW, "For your craft queue") } end
                rows[#rows + 1] = LookUp(x.item, tostring(x.n))
                seen[x.item] = true
            end
        end
    end
    if atAH and f:Opt("favorites") then
        local names = {}
        for id in pairs(K.Favorites()) do
            local r = K.Get(id)
            if r and r.item and not seen[r.item] then seen[r.item] = true; names[#names + 1] = r end
        end
        table.sort(names, function(a, b) return a.name < b.name end)
        for i, r in ipairs(names) do
            if i == 1 then rows[#rows + 1] = { label = W.C(W.YELLOW, "Favorite recipes") } end
            if i > 20 then break end
            local price = CF.Items.Price(r.item)
            rows[#rows + 1] = LookUp(r.item, price and K.Short(price) or "")
        end
    end
    f.list:Fill(rows)
    f.list:Show(#rows > 0)
end

local ah = CF:NewFeature("crafts", {
    key = "ahSearch", label = "Search the auction house for materials", page = "window",
    tip = "At the auction house, a small list of what your craft queue lacks and what your favorite recipes make: a click searches for it. "
        .. "Shift-clicking a material in the profession window or in our lists does too. It never buys anything.",
    options = {
        { key = "missing", label = "What the craft queue lacks", default = true },
        { key = "favorites", label = "What favorite recipes make", default = true },
        { key = "lock", label = "Lock the list", default = false },
        { key = "width", label = "Width", kind = "stepper", min = 140, max = 400, step = 10, big = 50, default = 210 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
    },
    events = {
        AUCTION_HOUSE_SHOW = function(f) atAH = true; DrawAH(f) end,
        AUCTION_HOUSE_CLOSED = function(f) atAH = false; DrawAH(f) end,
        GET_ITEM_INFO_RECEIVED = function(f) if atAH then Soon(f, DrawAH, 0.3) end end,
    },
    Enable = function(f)
        f.soon = nil
        atAH = AuctionHouseFrame and AuctionHouseFrame:IsShown() or false
        f.list = f.list or CF.Progress.ListWindow(f, "crafts.auction", {
            label = "Materials at the auction house", default = { "TOPRIGHT", "TOPRIGHT", -260, -200 },
            sample = function() return { { label = W.C(W.YELLOW, "For your craft queue") }, { label = "A material", value = "12", icon = 134400 } } end,
        })
        f.list:Style()
        f:Hook(nil, "HandleModifiedItemClick", function(_, link)
            link = Plain(link)
            if not (atAH and IsShiftKeyDown() and type(link) == "string" and IsOpen() and ProfessionsFrame:IsMouseOver()) then return end
            local id = tonumber(link:match("|Hitem:(%d+)"))
            if id then K.SearchAH(id) end
        end)
        DrawAH(f)
    end,
    Changed = function(f) f.list:Style(); DrawAH(f) end,
    Disable = function(f) atAH = false; if f.list then f.list:Show(false) end end,
})
K.OnChange(function() if ah.active and atAH then Soon(ah, DrawAH, 0.1) end end)
