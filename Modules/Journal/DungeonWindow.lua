-- Journal: the window of dungeons and raids (/cf dungeons, and a key binding), and the ones of a zone beside its map.
-- It opens on a card for every place, the ones for your level first. A card opens the place: its bosses on the left,
-- and one table of all its loot, the best for you first, quests and the rest of what there is to know on the right.
-- A boss picked on the left leaves only its loot in the table. The PvP tab is the same for what Honor, ranks and
-- battleground reputations buy (PvPGear.lua).
--
--   J.OpenJournal(what)     opens it on a dungeon (its key or name), a boss's name, or what drops an item (its ID),
--                           "pvp" for the PvP gear;
--                           nil: as it was. false, and the settings, while the window is switched off
--   J.JournalWindow()       for tests
--
-- What an item would do for you is Best's to say: gains, picks, what can be used. Worked out a little at a time
-- outside of combat. Saved: db.favorites = { place = { [key] = true }, boss = { [name] = true }, item = { [itemID] = true } }

local _, CF = ...
local J, X, W, Plain = CF.Journal, CF.Best, CF.W, CF.Plain
local M = CF.modules.journal
local GREEN, GREY, RED, GOLD, ORANGE = W.GREEN, W.GREY, W.RED, "ffd100", "ff9d45"
local SOFT = ("%02x%02x%02x"):format(W.TEXT2[1] * 255, W.TEXT2[2] * 255, W.TEXT2[3] * 255)
local BETTER, TINT = "86d391", { 0.525, 0.827, 0.569, 0.11 }       -- an upgrade, and what's behind its row
local OTHERS = "*"          -- win.boss for what isn't one of the bosses

local feature
local win
local at                    -- the dungeon shown
local gains = {}            -- [itemID] = { percent, want, own, why, late } for you as you are now
local Draw

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Say(msg) CF.Print(msg, "Dungeons") end
local function Level() return Num(UnitLevel("player")) or 1 end

---------------------------------------------------------------------------
-- Favorites
---------------------------------------------------------------------------
local function Favs(kind)
    M.db.favorites = M.db.favorites or {}
    M.db.favorites[kind] = M.db.favorites[kind] or {}
    return M.db.favorites[kind]
end
local function Fav(kind, id) return M.db and Favs(kind)[id] == true end
local function Flip(kind, id)
    Favs(kind)[id] = not Fav(kind, id) or nil
    Draw()
end
local STAR = "|A:auctionhouse-icon-favorite:14:14|a "
local PICK = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:12:12|t "        -- on your list, or our pick for its slot
local function Star(kind, id) return Fav(kind, id) and STAR or "" end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------
local function ItemText(id, size)
    local it = X.Recipe(id) or X.Describe(id)
    local name = it and it.name or Text(C_Item.GetItemNameByID(id)) or "Item " .. id
    local c = it and it.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[it.quality]
    local icon = Plain(C_Item.GetItemIconByID(id)) or 134400
    return ("|T%s:%d:%d:0:0:64:64:5:59:5:59|t  %s"):format(icon, size or 16, size or 16, c and c.hex and c.hex .. name .. "|r" or name), name
end
local function SlotText(id)
    local r = X.Recipe(id)
    if r then return r.line and CF.Crafts.LineName(r.line) or "Recipe" end
    local it = X.Describe(id)
    return it and it.slot and (X.SlotName(it.slot):gsub(" %d$", "")) or ""       -- "Ring", whichever finger
end

-- What an item is to you, once worked out: see `gains`. A recipe has `recipe` and `known` instead of `percent` and `want`.
function J.LootWorth(id) return gains[id] end
-- Do you know it already? The game says so on its tooltip, whichever profession it's for.
local function Known(id)
    local K = CF.Crafts
    local r = K.OfRecipe(id)
    if r and K.Known(r.id) then return true end
    local data = ITEM_SPELL_KNOWN and C_TooltipInfo and C_TooltipInfo.GetItemByID and C_TooltipInfo.GetItemByID(id)
    for _, l in ipairs(data and data.lines or {}) do if Plain(l.leftText) == ITEM_SPELL_KNOWN then return true end end
    return false
end
local function JudgeRecipe(id, r)
    local g = { recipe = true, known = Known(id) }
    g.own = g.known or X.Have(id)
    local rank = r.line and CF.Crafts.Rank(r.line)
    if r.line and (not rank or rank < (r.skill or 0)) then
        g.why = ("Requires %s%s."):format(CF.Crafts.LineName(r.line), r.skill and (" (%d)"):format(r.skill) or "")
        g.late = rank ~= nil
    end
    gains[id] = g
end
local function Judge(id)
    local recipe = X.Recipe(id)
    if recipe then return JudgeRecipe(id, recipe) end
    local spec = X.Spec()
    local ok, why, kind = X.Usable(id, spec)
    local pvp = J.PvPItem(id)
    local g = { own = X.Have(id) or pvp and pvp.twin and X.Have(pvp.twin) or false }
    if not ok then g.why, g.late = why, kind == "level" or kind == "skill" end
    if (ok or g.late) and spec then
        local c = X.Compare(id, spec)
        if c and not c.worn then g.percent, g.unknown = Num(c.percent), c.unknown end
        g.want = X.Wanted(id)
    end
    gains[id] = g
end
-- Judges what's missing of a list of item IDs, then fn(). Nothing happens in combat until it's over.
function J.JudgeLoot(key, ids, fn)
    local todo
    for _, id in ipairs(ids) do if not gains[id] then todo = true break end end
    if not todo then return false end
    X.Spread(key, function()
        for _, id in ipairs(ids) do
            X.Breathe()
            if not gains[id] then Judge(id) end
        end
    end, fn)
    return true
end
function J.ForgetWorth() wipe(gains) end

-- Is it an upgrade you can use now, or a pick of yours that you lack?
local function Better(g) return g and (g.want or (g.percent or 0) > 0.05) and not g.own and not g.why and true or false end

-- In a few words, for a list. What's worse is said quietly.
function J.WorthText(id)
    local g = gains[id]
    if not g then return "" end
    if g.own then return W.C(GREY, g.known and "known" or "collected") end
    if g.why and not g.late then return W.C(GREY, "not for you") end
    if g.recipe then return g.late and W.C(GREY, "later") or W.C(GREEN, "can learn") end
    local text = ""
    if g.want then text = PICK end
    if g.percent then
        text = text .. (math.abs(g.percent) < 0.05 and W.C(GREY, "same") or W.C(g.percent > 0 and BETTER or GREY, ("%+.1f%%"):format(g.percent)))
        if g.unknown then text = text .. W.C(GREY, " ?") end
    end
    return g.late and text .. W.C(GREY, " later") or text
end

-- "3.7% *": how often a row's item drops
local function Chance(row)
    return (row.chance and (row.about and "~" or "") .. row.chance .. "%" or row.seen and ("seen %d"):format(row.seen) or "") .. (row.classic and " *" or "")
end

-- who: the names of all who drop it in the place shown, when several do. For gear also rows, what each of them drops
-- it as, and place: then each has a line with its chance.
local function ItemTip(tt, id, hint, who, rows, place)
    tt:SetItemByID(id)
    local g = gains[id]
    if g and g.why then tt:AddLine(g.why, 1, 0.45, 0.45, true) end
    if g and g.want then tt:AddLine(g.want, 1, 0.82, 0) end
    if g and g.unknown then tt:AddLine("Has an effect we can't score.", 0.6, 0.6, 0.6, true) end
    tt:AddLine(" ")
    local classic
    local list, pvp = X.Sources(id), J.PvPItem(id)
    if pvp then
        local needs, cost = J.PvPNeeds(pvp), J.PvPCost(pvp, true)
        tt:AddLine(pvp.group.name .. (needs and ", requires " .. needs or ""), 1, 0.82, 0)
        if cost then tt:AddLine("Costs " .. cost .. ".", 0.9, 0.9, 0.9, true) end
        tt:AddLine(pvp.group.where .. ".", 0.9, 0.9, 0.9, true)
        local others = {}
        for _, s in ipairs(list) do if s.kind ~= "pvp" and not s.bg then others[#others + 1] = s end end
        list = others
    end
    if who and #who > 1 and rows then
        tt:AddLine("Drops here from:", 1, 0.82, 0)
        local told, others = {}, {}
        for n, name in ipairs(who) do
            told[name], classic = true, classic or rows[n].classic
            tt:AddDoubleLine(name, Chance(rows[n]), 0.9, 0.9, 0.9, 0.9, 0.9, 0.9)
        end
        for _, s in ipairs(list) do
            local boss = s.kind == "boss" and s.name and J.Boss(s.name)
            local name = s.kind == "boss" and (boss and boss.name or s.name) or s.kind == "trash" and "Any mob"
            if not (name and s.place == place and told[name]) then others[#others + 1] = s end
        end
        list = others
    elseif who and #who > 1 then tt:AddLine("Drops here from " .. table.concat(who, ", ") .. ".", 0.9, 0.9, 0.9, true) end
    for n, s in ipairs(list) do
        if n <= 4 then tt:AddLine(X.SourceText(s), 1, 0.82, 0, true); classic = classic or s.classic end
    end
    if #list > 4 then tt:AddLine(("and %d more"):format(#list - 4), 0.6, 0.6, 0.6) end
    if classic then tt:AddLine("* WoW Classic data; may differ in WoW Forever", 0.6, 0.6, 0.6, true) end
    tt:AddLine(hint or "Click: favorite. Shift-click: link.", 0.6, 0.6, 0.6)
end
local function Linked(id)
    if not (IsModifiedClick and IsModifiedClick("CHATLINK") and HandleModifiedItemClick) then return false end
    local link = Text((select(2, C_Item.GetItemInfo(id))))
    return link and HandleModifiedItemClick(link) and true or false
end

local function Shown(id)
    local g = gains[id]
    if not g then return true end
    if feature:Opt("usable") and g.why and not g.late then return false end
    return not (feature:Opt("missing") and g.own)
end

-- from: who or where it's from, slot: shown when there's a column for it; who, rows and place as for ItemTip
local function ItemRow(row, from, slot, click, who, rows, place)
    local id = row.id
    local cols = { Star("item", id) .. ItemText(id, 22), W.C(SOFT, from) }
    if slot then cols[3] = slot end
    cols[#cols + 1] = Chance(row)
    cols[#cols + 1] = J.WorthText(id)
    return {
        cols = cols, id = id, tint = Better(gains[id]) and TINT or nil, mark = win.item == id,
        tip = function(tt) ItemTip(tt, id, click and "Click: open the dungeon. Shift-click: link.", who, rows, place) end,
        onClick = function()
            if Linked(id) then return end
            if click then click() else Flip("item", id) end
        end,
    }
end

-- What's best for you comes first: upgrades, what you can use later, the rest, then what isn't judged yet, what you
-- have, and what isn't for you.
local function Rank(g)
    if not g then return 4 end
    if g.own then return 5 end
    if g.why and not g.late then return 6 end
    if Better(g) then return 1 end
    return (g.late or g.recipe) and 2 or 3
end
-- Sorts { row, name, from, order (of who has it), slot } by a column: "item", "from", "slot", "drops", "cost" or "you".
local function Sort(list, by, up)
    local function Key(e)
        if by == "item" then return e.name
        elseif by == "from" then return e.order
        elseif by == "slot" then return e.slot
        elseif by == "drops" then return -(e.row.chance or -1)
        elseif by == "cost" then return e.row.honor or math.huge end
    end
    table.sort(list, function(a, b)
        local x, y = Key(a), Key(b)
        if x ~= y then
            if up then return x > y end
            return x < y
        end
        local g, h = gains[a.row.id], gains[b.row.id]
        local r, q = Rank(g), Rank(h)
        local turn = up == true and by == "you"
        if r ~= q then return (r < q) ~= turn end
        local m, n = g and g.percent or -1000, h and h.percent or -1000
        if m ~= n then return (m > n) ~= turn end
        if a.name ~= b.name then return a.name < b.name end
        return a.order < b.order
    end)
    return list
end
-- A click on a column: by that one, and the other way round at the second click.
local function SortBy(which, by, column)
    local now = win.sorts[which]
    win.sorts[which] = { by = by, at = column, up = now.by == by and not now.up }
    win[which].offset = 0
    Draw()
end

---------------------------------------------------------------------------
-- The places
---------------------------------------------------------------------------
local function Fits(i, level) return level >= i.min and level <= i.max end
local function LevelText(i, level)
    local text = i.min == i.max and tostring(i.min) or i.min .. "-" .. i.max
    return W.C(level > i.max and GREY or level < i.min - 4 and RED or level < i.min and ORANGE or GREEN, text)
end
local function PlaceTip(tt, i)
    tt:AddLine(i.name, 1, 0.82, 0)
    tt:AddLine(("%s for %d, level %d%s"):format(i.raid and "Raid" or "Dungeon", i.size, i.min, i.max > i.min and " to " .. i.max or ""), 0.9, 0.9, 0.9)
    local done, n = J.Cleared(i)
    if n > 0 then tt:AddLine(("You've killed %d of %d bosses%s"):format(n, #i.bosses, done and ", including the final boss" or ""), 0.4, 0.87, 0.4) end
    for _, l in ipairs(J.Lockouts(i)) do
        if l.mine then tt:AddLine(("Saved for %s%s"):format(SecondsToTime and SecondsToTime(l.ends - time()) or "now",
            l.done and l.bosses and (": %d of %d"):format(l.done, l.bosses) or ""), 1, 0.45, 0.45) end
    end
end

-- What a card says beside the picture: quests done, better gear in there (once that's worked out), and tags.
local function Count(lists)
    local n, seen = 0, {}
    for _, list in pairs(lists) do
        for _, row in ipairs(list) do
            local g = gains[row.id]
            if not g then return nil end
            if Better(g) and not seen[row.id] then seen[row.id] = true; n = n + 1 end
        end
    end
    return n
end
local function Upgrades(i) return Count(J.Loot(i) or {}) end
local function UpgradeText(n) return W.C(BETTER, n == 1 and "1 upgrade" or n .. " upgrades") end
local function Tags(i)
    local out = {}
    for _, l in ipairs(J.Lockouts(i)) do if l.mine then out[1] = W.C(RED, "Saved") end end
    for _, n in ipairs(i.needs) do
        if (n.how == "enter" or n.how == "new" or n.how == "door") and n.kind == "item" and not X.Have(n.id) then out[#out + 1] = W.C("e6c35c", "Key") break end
    end
    if (J.Cleared(i)) then out[#out + 1] = W.C(GREEN, "Done") end
    return table.concat(out, "   ")
end

---------------------------------------------------------------------------
-- The cards
---------------------------------------------------------------------------
local CARD, SMALL, GAP, WIDE = 122, 36, 10, 232        -- heights, between them, and a card's least width

local function ZoneName(map)
    local info = map and C_Map.GetMapInfo(map)
    return info and Text(info.name)
end

local function OpenPlace(i, boss)
    at, win.view, win.boss, win.item, win.tab = i, "place", boss, nil, "loot"
    win.loot.offset, win.recipes.offset = 0, 0
    Draw()
end

local function NewCard(body)
    local c = CreateFrame("Button", nil, body, "BackdropTemplate")
    W.Flat(c, 0.11, 0.11, 0.11, 1, 0.2, 0.2, 0.2, 1)
    c.art = W.Art(c, "bottom")
    c.name = W.Text(c, 15, 1, 1, 1)
    c.name:SetShadowOffset(1, -1)
    c.line = W.Text(c, 12, unpack(W.TEXT))
    c.line:SetShadowOffset(1, -1)
    c.right = W.Text(c, 12, unpack(W.TEXT))
    c.right:SetJustifyH("RIGHT")
    c.right:SetShadowOffset(1, -1)
    c.tags = W.Text(c, 12)
    c.tags:SetPoint("TOPLEFT", 10, -8)
    c.tags:SetShadowOffset(1, -1)
    c.star = W.IconButton(c, "star", 24, function(self) Flip(self.kind, self.id) end)
    c.star:SetPoint("TOPRIGHT", -4, -4)
    W.Tooltip(c.star, "Favorite: shown first")
    local hl = c:CreateTexture(nil, "HIGHLIGHT")
    hl:SetPoint("TOPLEFT", 1, -1)
    hl:SetPoint("BOTTOMRIGHT", -1, 1)
    hl:SetColorTexture(1, 1, 1, 0.07)
    c:SetScript("OnClick", function(self) if self.item then self.item.onClick() end end)
    c:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        self.item.tip(GameTooltip)
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", GameTooltip_Hide)
    return c
end

local function FillCard(c, item, w)
    c.item = item
    local big = item.place ~= nil
    c:SetSize(w, big and CARD or SMALL)
    c.name:ClearAllPoints(); c.line:ClearAllPoints(); c.right:ClearAllPoints()
    if big then
        c.name:SetPoint("BOTTOMLEFT", 10, 26)
        c.name:SetPoint("BOTTOMRIGHT", -10, 26)
        c.right:SetPoint("BOTTOMRIGHT", -10, 9)
        c.line:SetPoint("BOTTOMLEFT", 10, 9)
        c.line:SetPoint("BOTTOMRIGHT", c.right, "BOTTOMLEFT", -8, 0)
    else
        c.name:SetPoint("LEFT", 10, 0)
        c.name:SetPoint("RIGHT", c.right, "LEFT", -8, 0)
        c.right:SetPoint("RIGHT", -34, 0)
    end
    c.name:SetText(item.name)
    c.line:SetText(item.line or "")
    c.line:SetShown(big)
    c.right:SetText(item.right or "")
    c.tags:SetText(item.tags or "")
    c.star.kind, c.star.id = item.kind, item.id
    local fav = Fav(item.kind, item.id)
    W.SetIcon(c.star.icon, fav and "starred" or "star")
    if fav then c.star:Tint(W.AccentForText()) else c.star:Tint(0.62, 0.66, 0.71) end
    c.star:SetAlpha(fav and 1 or 0.55)
end

-- Only cards near what's in view hold their picture: these files are big.
local function Pictures(_, v, view)
    v, view = v or win.grid:GetVerticalScroll(), view or win.grid:GetHeight()
    for n, c in ipairs(win.cards) do
        local seen = c:IsShown() and win.grid:IsVisible() and c.item.place and c.top < v + view + CARD and c.top + CARD > v - CARD
        local key = seen and c.item.place.key .. math.floor(c:GetWidth()) or nil
        if c.painted ~= key then
            c.painted = key
            c.art:Set(seen and J.Art(c.item.place) or nil, c:GetWidth(), CARD)
        end
    end
end

local function PlaceItem(i, level)
    local done, all = J.QuestCount(i)
    local up = Upgrades(i)
    return {
        place = i, kind = "place", id = i.key, name = i.name, tags = Tags(i),
        line = LevelText(i, level) .. (ZoneName(i.zone) and W.C("9aa3ad", " · ") .. ZoneName(i.zone) or ""),
        right = (up and up > 0 and W.C(BETTER, up == 1 and "1 upgrade" or up .. " upgrades") .. "   " or "") .. (all > 0 and W.C(done == all and GREEN or GOLD, "! ") .. done .. "/" .. all or ""),
        tip = function(tt)
            PlaceTip(tt, i)
            if all > 0 then tt:AddLine(("%d of %d quests completed"):format(done, all), 0.9, 0.9, 0.9) end
            if up and up > 0 then tt:AddLine(("%d upgrades for you"):format(up), 0.4, 0.87, 0.4) end
        end,
        onClick = function() OpenPlace(i) end,
    }
end

-- { { title, items }, ... } for what's searched for and the tab that's open
local function Sections()
    local level, out = Level(), {}
    local text = (win.search:GetText() or ""):lower()
    local raids = win.view == "raids"
    local function Match(i)
        if text == "" then return true end
        if i.name:lower():find(text, 1, true) or J.FindInstance(text) == i then return true end
        for _, b in ipairs(i.bosses) do if b.name:lower():find(text, 1, true) then return true end end
        return false
    end
    local function Group(title, want)
        local got = {}
        for _, i in ipairs(J.Instances()) do if Match(i) and want(i) then got[#got + 1] = PlaceItem(i, level) end end
        if #got > 0 then out[#out + 1] = { title, got } end
    end
    -- Searching looks through both kinds.
    local function Kind(i) return text ~= "" or (i.raid and true or false) == raids end
    Group("Favorites", function(i) return Kind(i) and Fav("place", i.key) end)
    if text == "" then
        local few, bosses, items = {}, {}, {}
        for name in pairs(Favs("boss")) do bosses[#bosses + 1] = name end
        table.sort(bosses)
        for _, name in ipairs(bosses) do
            local b, i = J.Boss(name)
            if b then
                local _, all = J.Kills(name)
                few[#few + 1] = { kind = "boss", id = name, name = name, right = all > 0 and "killed " .. all or "",
                    tip = function(tt) tt:AddLine(name, 1, 0.82, 0); tt:AddLine(i.name, 0.9, 0.9, 0.9) end,
                    onClick = function() OpenPlace(i, name) end }
            end
        end
        for id in pairs(Favs("item")) do items[#items + 1] = id end
        table.sort(items)
        for _, id in ipairs(items) do
            few[#few + 1] = { kind = "item", id = id, name = (ItemText(id)), right = X.Have(id) and W.C(GREEN, "collected") or "",
                tip = function(tt) ItemTip(tt, id, "Click: show source. Shift-click: link.") end,
                onClick = function() if not Linked(id) then J.OpenJournal(id) end end }
        end
        if #few > 0 then out[#out + 1] = { "Favorite Bosses and Items", few } end
    end
    local function Rest(i) return Kind(i) and not Fav("place", i.key) end
    if text ~= "" then Group("Found", Rest)
    elseif raids then Group("Raids", Rest)
    elseif feature:Opt("mine") then
        Group("For Your Level", function(i) return Rest(i) and Fits(i, level) end)
        Group("Upcoming", function(i) return Rest(i) and i.min > level end)
        Group("Below Your Level", function(i) return Rest(i) and i.max < level end)
    else Group("Dungeons", Rest) end
    return out
end

local function DrawGrid()
    local body = win.grid.body
    local w = body:GetWidth()
    if not w or w <= 0 then return end
    local cols = math.max(2, math.floor((w + GAP) / (WIDE + GAP)))
    local cw = math.floor((w - (cols - 1) * GAP) / cols)
    local list, y, n = Sections(), 0, 0
    win.sections = list
    for k, sec in ipairs(list) do
        local h = win.heads[k] or W.Section(body, "")
        win.heads[k] = h
        h.text:SetText(W.Title(sec[1]))
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", 0, -y)
        h:SetPoint("TOPRIGHT", 0, -y)
        h:Show()
        y = y + 28
        local high = sec[2][1].place and CARD or SMALL
        for i, item in ipairs(sec[2]) do
            n = n + 1
            local c = win.cards[n] or NewCard(body)
            win.cards[n] = c
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            c.top = y + row * (high + GAP)
            FillCard(c, item, cw)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", col * (cw + GAP), -c.top)
            c:Show()
        end
        y = y + math.ceil(#sec[2] / cols) * (high + GAP) + 10
    end
    for k = #list + 1, #win.heads do win.heads[k]:Hide() end
    for k = n + 1, #win.cards do win.cards[k]:Hide() end
    win.nothing:SetShown(n == 0)
    win.grid:SetContentHeight(math.max(1, y))
    Pictures()
    W.ApplySkin()
end

-- What drops for your level is weighed a little at a time, for the cards to say so.
local function WeighLevel()
    if win.view ~= "dungeons" or not X.Spec() then return end
    local ids, level = {}, Level()
    for _, i in ipairs(J.Instances()) do
        if not i.raid and Fits(i, level) then
            for _, list in pairs(J.Loot(i) or {}) do for _, row in ipairs(list) do ids[#ids + 1] = row.id end end
        end
    end
    J.JudgeLoot("journal.worth", ids, function() if win:IsShown() and win.view == "dungeons" then DrawGrid() end end)
end

---------------------------------------------------------------------------
-- The bosses of a place, on the left
---------------------------------------------------------------------------
local BOSS, ALL = 48, 38
-- Who drops things in there without being one of its bosses: { name, ... }, "" for anybody
local function Others(i)
    local known, out = {}, {}
    for _, b in ipairs(i.bosses) do known[b.name] = true end
    for who in pairs(J.Loot(i) or {}) do if not known[who] then out[#out + 1] = who end end
    table.sort(out, function(a, b) return a ~= "" and (b == "" or a < b) end)
    return out
end

local function NewBoss(body, n)
    local r = CreateFrame("Button", nil, body)
    r.back = W.ShadeTexture(r, 0.12)
    r.back:SetAllPoints()
    r.face = W.Portrait(r, 38)
    r.face:SetPoint("LEFT", 6, 0)
    r.name = W.Text(r, 13)
    r.sub = W.Text(r, 12, unpack(W.FAINT))
    r.star = W.IconButton(r, "star", 22, function(self) Flip("boss", self.id) end)
    r.star:SetPoint("RIGHT", -4, 0)
    W.Tooltip(r.star, "Favorite")
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    function r:Star(over)
        local fav = self.star.id and Fav("boss", self.star.id)
        local star = self.star.id ~= nil and (over or fav) and true or false
        self.star:SetShown(star)
        if self.star.id then        -- a long name has the star's room while there's none
            self.name:SetPoint("TOPRIGHT", star and -28 or -6, -9)
            self.sub:SetPoint("TOPRIGHT", star and -28 or -6, -27)
        end
        W.SetIcon(self.star.icon, fav and "starred" or "star")
        if fav then self.star:Tint(W.AccentForText()) else self.star:Tint(unpack(W.TEXT2)) end
    end
    -- What's picked is picked off again by a second click.
    r:SetScript("OnClick", function(self)
        win.boss, win.tab, win.item = win.boss ~= self.pick and self.pick or nil, win.tab == "recipes" and "recipes" or "loot", nil
        win.loot.offset, win.recipes.offset = 0, 0
        Draw()
    end)
    r:SetScript("OnEnter", function(self)
        self:Star(true)
        if not self.boss then return end
        local mine, all = J.Kills(self.boss.name)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(self.boss.name, 1, 0.82, 0)
        GameTooltip:AddLine(("Killed %d times by this character, %d by all your characters"):format(mine, all), 0.9, 0.9, 0.9)
        if not (CF:Feature("journal", "bossKills") or {}).active then GameTooltip:AddLine("Boss kill counting is off.", 0.6, 0.6, 0.6) end
        GameTooltip:AddLine(win.boss == self.pick and "Click: show loot from every boss" or "Click: show only this boss's loot", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function(self) self:Star(self:IsMouseOver()); GameTooltip:Hide() end)
    r.star:HookScript("OnEnter", function() r:Star(true) end)
    r.star:HookScript("OnLeave", function() r:Star(r:IsMouseOver()) end)
    win.bossRows[n] = r
    return r
end

local function DrawBosses()
    local loot, y, n = J.Loot(at) or {}, 0, 0
    local function Add(pick, name, sub, high)
        n = n + 1
        local r = win.bossRows[n] or NewBoss(win.bosses.body, n)
        r.pick, r.boss, r.star.id = pick, nil, nil
        r:SetHeight(high)
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.back:SetShown(win.boss == pick)
        r.name:ClearAllPoints(); r.sub:ClearAllPoints()
        r.face:SetShown(high == BOSS)
        if high == BOSS then
            r.name:SetPoint("TOPLEFT", 54, -9); r.name:SetPoint("TOPRIGHT", -28, -9)
            r.sub:SetPoint("TOPLEFT", 54, -27); r.sub:SetPoint("TOPRIGHT", -28, -27)
        else
            r.name:SetPoint("LEFT", 12, 0)
            r.sub:SetPoint("RIGHT", -12, 0)
        end
        r.name:SetText(name)
        r.sub:SetText(sub)
        r:Show()
        y = y + high + 2
        return r
    end
    local all = J.Loot(at) and Count(loot)
    Add(nil, "All bosses", all and all > 0 and UpgradeText(all) or "", ALL):Star()
    for _, b in ipairs(at.bosses) do
        local mine, kills = J.Kills(b.name)
        local up = loot[b.name] and Count({ loot[b.name] })
        local r = Add(b.name, b.name, up and up > 0 and UpgradeText(up) or kills == 0 and "Not killed yet"
            or mine == kills and ("Killed %d"):format(kills) or ("Killed %d, %d account-wide"):format(mine, kills), BOSS)
        r.boss, r.star.id = b, b.name
        if win.boss == b.name then r.face:Set(J.Face(b), W.AccentForText())
        elseif kills > 0 then r.face:Set(J.Face(b), 0.36, 0.62, 0.4)
        else r.face:Set(J.Face(b)) end
        r:Star(r:IsMouseOver())
    end
    local others = Others(at)
    if #others > 0 then
        local lists = {}
        for _, who in ipairs(others) do lists[#lists + 1] = loot[who] end
        local up = Count(lists)
        local r = Add(OTHERS, "Trash Mobs", up and up > 0 and UpgradeText(up) or "Trash and other mobs", BOSS)
        r.face:Set(nil)
        if win.boss == OTHERS then r.face:Set(nil, W.AccentForText()) end
        r:Star()
    end
    for k = n + 1, #win.bossRows do win.bossRows[k]:Hide() end
    win.bosses:SetContentHeight(y)
end

---------------------------------------------------------------------------
-- Bosses and loot
---------------------------------------------------------------------------
local LOOT = { { 260, "LEFT", flex = true }, { 178, "LEFT" }, { 84, "LEFT" }, { 72, "RIGHT" }, { 104, "RIGHT" } }
local RECIPE = { LOOT[1], LOOT[2], { 110, "LEFT" }, LOOT[4], LOOT[5] }       -- the same with a profession for the slot
local DrawLoot
local LOOT_BY = { "item", "from", "slot", "drops", "you" }

-- "Gahz'rilla", or "Gahz'rilla and 4 more"
local function Names(who) return who[1] .. (#who > 1 and (" and %d more"):format(#who - 1) or "") end

-- One row for each thing that drops, of everybody or of who's picked, however many drop it: gear then says "Multiple
-- bosses" and the best chance, and its tooltip who they are. Recipes have a tab of their own. Second: the IDs of all
-- there is.
local function LootRows(i, tab)
    local only = tab == "recipes"
    local loot = J.Loot(i)
    local found, ids, hidden, order, of = {}, {}, 0, 0, {}
    local function Add(who, name, pick)
        order = order + 1
        for _, row in ipairs(loot and loot[who] or {}) do
            ids[#ids + 1] = row.id
            if (win.boss == nil or win.boss == pick) and only == (X.Recipe(row.id) ~= nil) then
                local e = of[row.id]
                if e then
                    e.who[#e.who + 1], e.rows[#e.rows + 1] = name, row
                    e.mobs = e.mobs or pick == OTHERS
                    if (row.chance or -1) > (e.row.chance or -1) then e.row = row end
                elseif Shown(row.id) then
                    local _, item = ItemText(row.id)
                    e = { row = row, name = item, who = { name }, rows = { row }, mobs = pick == OTHERS, order = order, slot = SlotText(row.id) }
                    found[#found + 1], of[row.id] = e, e
                else hidden = hidden + 1 end
            end
        end
    end
    for _, b in ipairs(i.bosses) do Add(b.name, b.name, b.name) end
    for _, who in ipairs(Others(i)) do Add(who, who == "" and "Any mob" or who, OTHERS) end
    local sort, rows = win.sorts[tab], {}
    if not only then            -- by boss, these stand together after everybody's own
        for _, e in ipairs(found) do if #e.who > 1 then e.order = order + 1 end end
    end
    for n, e in ipairs(Sort(found, sort.by, sort.up)) do
        local from = #e.who > 1 and not only and (e.mobs and "Multiple sources" or "Multiple bosses") or Names(e.who)
        rows[n] = ItemRow(e.row, from, e.slot, nil, e.who, not only and e.rows or nil, i.place)
    end
    return rows, ids, loot ~= nil, hidden > 0 and "No loot matches your filters."
        or only and "No known recipes drop here."
        or win.boss and "No known loot yet." or "No data for this instance yet."
end

function DrawLoot()
    local list = win[win.tab]
    local rows, ids, known, none = LootRows(at, win.tab)
    list:SetData(rows, none)
    if win.item and win.find then           -- to the item it was opened for
        for n, r in ipairs(rows) do if r.id == win.item then list.offset = math.max(0, n - 4); list:Refresh() break end end
    end
    if not known then J.WarmLoot(function() if win:IsShown() then Draw() end end) return end
    if J.JudgeLoot("journal.worth", ids, function() if win:IsShown() and win.view == "place" then DrawBosses(); if win.tab == "loot" or win.tab == "recipes" then DrawLoot() end end end) then return end
    win.find = nil
end

---------------------------------------------------------------------------
-- PvP gear
---------------------------------------------------------------------------
local PVP = { LOOT[1], { 176, "LEFT" }, LOOT[3], { 124, "RIGHT" }, LOOT[5] }
local PVP_BY = { "item", "from", "slot", "cost", "you" }
local pvpRead           -- taking all of it apart for the first time is done a little at a time

-- "Rank 13, level 60"
local function PvPFrom(row)
    local it, needs = X.Describe(row.id), J.PvPNeeds(row)
    local level = it and (it.need or 0) > 1 and "level " .. it.need or nil
    return needs and (level and needs .. ", " .. level or needs) or level and "Level " .. it.need or ""
end
local function PvPRow(row, from, slot, click)
    local r = ItemRow(row, from, slot, click)
    r.cols[slot and 4 or 3] = J.PvPCost(row) or W.C(SOFT, "gold")
    return r
end

local function NewGroup(body, n)
    local r = CreateFrame("Button", nil, body)
    r.back = W.ShadeTexture(r, 0.12)
    r.back:SetAllPoints()
    r.name = W.Text(r, 13)
    r.sub = W.Text(r, 12, unpack(W.FAINT))
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    r:SetScript("OnClick", function(self)
        win.pvpGroup, win.item = win.pvpGroup ~= self.pick and self.pick or nil, nil
        win.pvp.offset = 0
        Draw()
    end)
    win.pvpRows[n] = r
    return r
end
local function DrawGroups()
    local y, n, every = 0, 0, {}
    local function Add(pick, name, sub, high)
        n = n + 1
        local r = win.pvpRows[n] or NewGroup(win.pvpSide.body, n)
        r.pick = pick
        r:SetHeight(high)
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.back:SetShown(win.pvpGroup == pick)
        r.name:ClearAllPoints(); r.sub:ClearAllPoints()
        if high == BOSS then
            r.name:SetPoint("TOPLEFT", 12, -9); r.name:SetPoint("TOPRIGHT", -6, -9)
            r.sub:SetPoint("TOPLEFT", 12, -27); r.sub:SetPoint("TOPRIGHT", -6, -27)
        else
            r.name:SetPoint("LEFT", 12, 0)
            r.sub:SetPoint("RIGHT", -12, 0)
        end
        r.name:SetText(name)
        r.sub:SetText(sub)
        y = y + high + 2
    end
    local groups = J.PvPGroups()
    for i, g in ipairs(groups) do every[i] = g.rows end
    local all = Count(every)
    Add(nil, "All PvP Gear", all and all > 0 and UpgradeText(all) or "", ALL)
    for _, g in ipairs(groups) do
        local up = Count({ g.rows })
        Add(g.key, g.name, up and up > 0 and UpgradeText(up) or g.about, BOSS)
    end
    win.pvpSide:SetContentHeight(y)
end

local DrawPvP
function DrawPvP()
    DrawGroups()
    local ids, found, hidden, where = {}, {}, false, "Honor and battleground reputation rewards for your faction"
    for _, g in ipairs(J.PvPGroups()) do
        local picked = win.pvpGroup == nil or win.pvpGroup == g.key
        if win.pvpGroup == g.key then where = g.where end
        for _, row in ipairs(g.rows) do
            ids[#ids + 1] = row.id
            if pvpRead and picked then
                if Shown(row.id) then
                    local _, name = ItemText(row.id)
                    found[#found + 1] = { row = row, name = name, order = row.order, slot = SlotText(row.id) }
                else hidden = true end
            end
        end
    end
    win.pvpWhere:SetText(where)
    local rows = {}
    for n, e in ipairs(Sort(found, win.sorts.pvp.by, win.sorts.pvp.up)) do rows[n] = PvPRow(e.row, PvPFrom(e.row), e.slot) end
    win.pvp:SetData(rows, not pvpRead and "One moment..." or hidden and "No gear matches your filters." or "No PvP gear found.")
    if win.item and win.find and pvpRead then
        for n, r in ipairs(rows) do if r.id == win.item then win.pvp.offset = math.max(0, n - 4); win.pvp:Refresh() break end end
        win.find = nil
    end
    local function Done()
        pvpRead = true
        if win:IsShown() and win.view == "pvp" then DrawPvP() end
    end
    if not J.JudgeLoot("journal.worth", ids, Done) and not pvpRead then Done() end
end

---------------------------------------------------------------------------
-- Finding loot
---------------------------------------------------------------------------
local SLOTS, STATS
local RECIPES = -1          -- picked in place of a slot
local FIND_MOST = 200
local function FindRows()
    local words, slot, stat = (win.what:GetText() or ""):lower(), win.slot, win.stat
    if #words < 2 and slot == 0 and stat == "" then return nil end
    local rows, ids, seen = {}, {}, {}
    for _, i in ipairs(J.Instances()) do
        local of = {}
        for who, list in pairs(J.Loot(i) or {}) do
            for _, row in ipairs(list) do
                local recipe = X.Recipe(row.id)
                local it = recipe or X.Describe(row.id)
                if it and it.name and (slot == 0 or slot == RECIPES and recipe or it.slot == slot) and (#words < 2 or it.name:lower():find(words, 1, true))
                    and (stat == "" or not recipe and ((X.ItemStats(it) or {})[stat] or 0) > 0) and not seen[row.id .. i.key .. who] then
                    seen[row.id .. i.key .. who] = true
                    ids[#ids + 1] = row.id
                    if of[row.id] then
                        table.insert(of[row.id].all, who)
                    elseif Shown(row.id) then
                        rows[#rows + 1] = { row = row, i = i, who = who, all = { who }, name = it.name, order = i.n, slot = "" }
                        if recipe then of[row.id] = rows[#rows] end
                    end
                end
            end
        end
    end
    for _, g in ipairs(J.PvPGroups()) do
        for _, row in ipairs(slot ~= RECIPES and g.rows or {}) do
            local it = X.Describe(row.id)
            if it and it.name and (slot == 0 or it.slot == slot) and (#words < 2 or it.name:lower():find(words, 1, true))
                and (stat == "" or ((X.ItemStats(it) or {})[stat] or 0) > 0) then
                ids[#ids + 1] = row.id
                if Shown(row.id) then rows[#rows + 1] = { row = row, pvp = g, name = it.name, order = 1000 + row.order, slot = "" } end
            end
        end
    end
    Sort(rows, win.sorts.found.by, win.sorts.found.up)
    local out = {}
    for n = 1, math.min(#rows, FIND_MOST) do
        local r = rows[n]
        if r.all then table.sort(r.all) end
        out[n] = r.pvp and PvPRow(r.row, PvPFrom(r.row) .. ", " .. r.pvp.name, nil, function() J.OpenJournal(r.row.id) end) or ItemRow(r.row, (r.who ~= "" and Names(r.all) .. ", " or "") .. r.i.name, nil, function()
            OpenPlace(r.i, #r.all == 1 and (r.who ~= "" and J.Boss(r.who) and r.who or OTHERS) or nil)
            if X.Recipe(r.row.id) then win.tab = "recipes" end
            win.item, win.find = r.row.id, true
            Draw()
        end)
    end
    if #rows > FIND_MOST then out[#out + 1] = { cols = { W.C(GREY, ("and %d more: refine the name or pick a slot"):format(#rows - FIND_MOST)) } } end
    return out, ids
end
local function DrawFind()
    local rows, ids = FindRows()
    win.found:SetData(rows or {}, rows and (J.Loot(J.Instances()[1]) and "No results." or "One moment...")
        or "Search by item name, slot, recipe or stat across every dungeon, raid and PvP reward.")
    if not J.Loot(J.Instances()[1]) then J.WarmLoot(function() if win:IsShown() then Draw() end end) return end
    if ids then J.JudgeLoot("journal.worth", ids, function() if win:IsShown() and win.view == "find" then win.found:SetData(FindRows() or {}, "No "
        .. "results.") end end) end
end

---------------------------------------------------------------------------
-- Quests
---------------------------------------------------------------------------
local QUESTS = { { 240, "LEFT", flex = true }, { 40, "RIGHT" }, { 150, "LEFT" }, { 170, "LEFT" } }
local STATE = { ready = { 1, "Ready to Turn In", GREEN }, active = { 2, "In Your Log", GOLD }, open = { 3, "Available", "ffffff" }, later = { 4, "Not "
    .. "Yet Available", GREY },
    done = { 5, "Done", GREEN }, never = { 6, "Unavailable to You", GREY } }

local function DrawQuests()
    if not (J.QuestsIn and J.Quest and J.QuestState) then return win.quests:SetData({}, "Quest data is unavailable.") end
    local rows = {}
    for _, id in ipairs(J.DungeonQuests(at.map, at.name)) do
        local q = J.Quest(id)
        local state, why = J.QuestState(id)
        local s = STATE[state]
        if q and s and not (state == "never" and feature:Opt("usable")) then
            local who = state == "ready" and q.ender or q.giver
            local unknown = q.new and not q.giver and state == "later"
            rows[#rows + 1] = {
                order = s[1], level = q.level or 0, name = q.name or "Quest " .. id,
                cols = { q.name or "Quest " .. id, q.level and tostring(q.level) or "?", unknown and W.C(GREY, "New Quest") or W.C(s[3], s[2]), who and who.name or q.ender and q.ender.name and q.ender.name .. W.C(GREY, " (turn in)") or "" },
                tip = function(tt)
                    tt:AddLine(q.name or "Quest " .. id, 1, 0.82, 0)
                    if type(why) == "string" then tt:AddLine(why, 0.9, 0.9, 0.9, true) end
                    for _, need in ipairs(q.needs) do
                        if need.name then tt:AddLine("- " .. need.name .. (need.count > 1 and " x" .. need.count or ""), 1, 1, 1) end
                    end
                    if not who and q.ender then tt:AddLine("Turn in: " .. q.ender.name .. (q.ender.where and ", " .. q.ender.where or ""), 0.9, 0.9, 0.9) end
                    if #q.rewards > 0 then tt:AddLine("Rewards", 1, 0.82, 0) end
                    for _, item in ipairs(q.rewards) do tt:AddLine(W.ItemName(item), 1, 1, 1) end
                    if q.classic then tt:AddLine("WoW Classic data; may differ in WoW Forever.", 0.6, 0.6, 0.6, true) end
                    if who and who.map then tt:AddLine("Click for a waypoint to " .. (who.name or "the source") .. ".", 0.6, 0.6, 0.6) end
                end,
                onClick = function() if who and who.map and who.x and CF.Map then CF.Map.Go(who.map, who.x, who.y, who.name) end end,
            }
        end
    end
    table.sort(rows, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        if a.level ~= b.level then return a.level < b.level end
        return a.name < b.name
    end)
    win.quests:SetData(rows, "No known quests here yet.")
end

---------------------------------------------------------------------------
-- What else there is to say
---------------------------------------------------------------------------
local ABOUT = { { 130, "LEFT" }, { 300, "LEFT", flex = true } }
local HOW = {
    enter = "%s: required to enter", ["new"] = "%s: opens the entrance gate", door = "%s: opens the entrance, only "
        .. "one per group needed",
    window = "%s: enter directly from Blackrock Mountain instead of through Blackrock Depths",
    back = "%s: opens the back entrance", inside = "%s: opens doors inside",
}

function J.GoToInstance(i)
    if i.entrance and CF.Map and CF.Map.Go then
        if CF.Map.Go(i.entrance.map, i.entrance.x, i.entrance.y, i.name) == false then Say("can't set a waypoint there.") return false end
        return true
    end
    local zone = ZoneName(i.zone)
    Say(("the entrance to %s isn't known yet%s. Enter it once to record it."):format(i.name, zone and ", "
        .. "only that it's in " .. zone or ""))
    return false
end

local function DrawAbout()
    local rows = {}
    local function Add(label, text, click, tip)
        rows[#rows + 1] = { cols = { W.C(GREY, label), text }, onClick = click, tip = tip and function(tt) tt:AddLine(text, 1, 1, 1, true); tt:AddLine(tip, 0.6, 0.6, 0.6, true) end or nil }
    end
    Add("Levels", at.min == at.max and tostring(at.min) or ("%d to %d"):format(at.min, at.max))
    Add("Players", tostring(at.size))
    if at.entry then Add("Attunement", "level " .. at.entry) end
    Add("Entrance", (ZoneName(at.zone) or (at.zone and "Map " .. at.zone) or "Not known yet")
        .. (at.entrance and (", %.1f, %.1f"):format(at.entrance.x * 100, at.entrance.y * 100) or at.zone and ", exact "
            .. "location unknown" or ""),
        function() J.GoToInstance(at) end, at.entrance and "Click for a waypoint." or "Enter it once with this on to "
            .. "record the location.")
    Add("Resets", at.days == 7 and "weekly" or at.days and ("every %d days"):format(at.days) or "when the leader "
        .. "resets it with no one inside")
    for _, n in ipairs(at.needs) do
        local name = n.kind == "item" and Text(C_Item.GetItemNameByID(n.id)) or n.name
        local have = n.kind == "item" and X.Have(n.id) or n.kind == "quest" and C_QuestLog.IsQuestFlaggedCompleted and Plain(C_QuestLog.IsQuestFlaggedCompleted(n.id))
        Add(n.kind == "item" and "Key" or "Quest", HOW[n.how]:format(W.C(have and GREEN or RED, name)) .. (n.how == "new" and "" or " *"), nil,
            (have and (n.kind == "item" and "You have it." or "Completed.") or n.kind == "item" and "Not in your "
                .. "bags or bank." or "Not "
                .. "completed.")
            .. (n.how == "new" and "" or " WoW Classic data."))
    end
    for _, r in ipairs(at.reps) do
        Add("Reputation", ("%s, up to %s *"):format(r.name, r.standing), nil, "Earned from kills inside. WoW Classic data.")
        for _, who in ipairs(r.from) do
            Add("", ("%s%s *"):format(who.name, ZoneName(who.map) and ", " .. ZoneName(who.map) or ""), function() if who.map and CF.Map then CF.Map.Go(who.map, who.x, who.y, who.name) end end,
                "Has rewards for this reputation. Click for a waypoint.")
        end
    end
    local locks = J.Lockouts(at)
    for n, l in ipairs(locks) do
        Add(n == 1 and "Saved" or "", ("%s%s, %s left"):format(l.name or "?", l.done and l.bosses and (" (%d of %d)"):format(l.done, l.bosses) or "",
            SecondsToTime and SecondsToTime(l.ends - time()) or date("%d %b", l.ends)))
    end
    for n, c in ipairs(J.BeenHere(at)) do
        if n > 8 then break end
        Add(n == 1 and "Visited" or "", ("%s: %d of %d bosses"):format(c.name, c.bosses, #at.bosses))
    end
    if #locks == 0 and at.raid then Add("Saved", "no characters found") end
    win.about:SetData(rows)
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local VIEWS = { { "dungeons", "Dungeons" }, { "raids", "Raids" }, { "pvp", "PvP" }, { "find", "Find Loot" }, { "runs", "Your Runs" } }
local TABS = { { "loot", "Loot" }, { "recipes", "Recipes" }, { "quests", "Quests" }, { "about", "Overview" } }
local TOP, SIDE = 58, 236       -- under the tabs at the top, and the bosses' column
local BANNER, LOW = 186, 158    -- how high a place's picture is, and where what's under its name starts

function Draw()
    if not (win and win:IsShown()) then return end
    at = at or J.Instances()[1]
    local view, tab = win.view, win.tab
    local place = view == "place"
    win.views:Select(place and (at.raid and "raids" or "dungeons") or view)
    win.banner:SetShown(place)
    win.topLine:SetShown(not place)
    win.browse:SetShown(view == "dungeons" or view == "raids")
    win.detail:SetShown(place)
    win.finder:SetShown(view == "find")
    win.pvpPart:SetShown(view == "pvp")
    win.runs:SetShown(view == "runs")
    for _, w in ipairs({ win.usable, win.missing, win.note }) do w:SetShown(view ~= "runs") end
    if view == "runs" then return end
    win.usable.Refresh(); win.missing.Refresh()
    if view == "find" then
        win.sortHeads.found:Sorted(win.sorts.found.at, win.sorts.found.up)
        return DrawFind()
    end
    if view == "pvp" then
        win.sortHeads.pvp:Sorted(win.sorts.pvp.at, win.sorts.pvp.up)
        return DrawPvP()
    end
    if not place then
        DrawGrid()
        if J.Loot(J.Instances()[1]) then WeighLevel() else J.WarmLoot(function() if win:IsShown() then WeighLevel() end end) end
        return
    end
    win.name:SetText(at.name)
    local zone = ZoneName(at.zone)
    win.sub:SetText(("%s%s, for %d players"):format(zone and zone .. ", level " or "Level ", at.min == at.max and at.min or at.min .. " to " .. at.max, at.size))
    win.banner:Shade()
    if win.painted ~= at.key then
        win.painted = at.key
        win.banner.art:Set(J.Art(at), win.banner:GetWidth(), win.banner:GetHeight())
    end
    win.tabs:Select(tab)
    for key, list in pairs(win.parts) do for _, p in ipairs(list) do p:SetShown(key == tab) end end
    local fav = Fav("place", at.key)
    W.SetIcon(win.fav.icon, fav and "starred" or "star")
    if fav then win.fav.icon:SetVertexColor(W.AccentForText()) else win.fav.icon:SetVertexColor(unpack(W.TEXT)) end
    for _, key in ipairs({ "loot", "recipes" }) do win.sortHeads[key]:Sorted(win.sorts[key].at, win.sorts[key].up) end
    win.group:SetShown(CF.modules.lfg ~= nil and CF.modules.lfg.running == true)
    DrawBosses()
    if tab == "loot" or tab == "recipes" then DrawLoot() elseif tab == "quests" then DrawQuests() else DrawAbout() end
end
local soon
local function DrawSoon()
    if soon or not (win and win:IsShown()) then return end
    soon = true
    C_Timer.After(0.3, function() soon = nil; Draw() end)
end

local function Make()
    win = CF.Crafts.NewWindow("ConvrgeForeverDungeonWindow", "Dungeons & Raids", 1060, 690)
    win:SetFrameStrata("DIALOG")        -- it's opened from the world map too
    win.view, win.tab, win.parts, win.slot, win.stat = "dungeons", "loot", {}, 0, ""
    win.cards, win.heads, win.bossRows, win.pvpRows = {}, {}, {}, {}
    win.sorts, win.sortHeads = { loot = { by = "you", at = 5 }, recipes = { by = "you", at = 5 }, found = { by = "you", at = 4 }, pvp = { by = "you", at = 5 } }, {}
    -- A place's picture, behind the whole top; dark at the top for the tabs, and running out into the window
    win.banner = CreateFrame("Frame", nil, win)
    win.banner:SetPoint("TOPLEFT", 1, -1)
    win.banner:SetPoint("TOPRIGHT", -1, -1)
    win.banner:SetHeight(BANNER)
    win.banner.art = W.Art(win.banner)
    win.banner.dark, win.banner.fade = win.banner:CreateTexture(nil, "BACKGROUND", nil, 5), win.banner:CreateTexture(nil, "BACKGROUND", nil, 6)
    win.banner.dark:SetPoint("TOPLEFT"); win.banner.dark:SetPoint("TOPRIGHT"); win.banner.dark:SetHeight(TOP + 20)
    win.banner.fade:SetPoint("BOTTOMLEFT"); win.banner.fade:SetPoint("BOTTOMRIGHT"); win.banner.fade:SetHeight(BANNER - 40)
    win.banner.side = win.banner:CreateTexture(nil, "BACKGROUND", nil, 5)       -- behind the name
    win.banner.side:SetPoint("TOPLEFT"); win.banner.side:SetPoint("BOTTOMLEFT"); win.banner.side:SetWidth(560)
    function win.banner:Shade()
        if not CreateColor then return end
        local r, g, b = W.Shade(0.04)
        self.dark:SetTexture(W.WHITE)
        self.dark:SetGradient("VERTICAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, 0.9))
        self.side:SetTexture(W.WHITE)
        self.side:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0.75), CreateColor(r, g, b, 0))
        r, g, b = W.Shade(0.067)
        self.fade:SetTexture(W.WHITE)
        self.fade:SetGradient("VERTICAL", CreateColor(r, g, b, 1), CreateColor(r, g, b, 0))
    end
    -- Everything else stands over it.
    local over = CreateFrame("Frame", nil, win)
    over:SetAllPoints()
    over:SetFrameLevel(win.banner:GetFrameLevel() + 2)

    win.title:Hide()            -- the tabs say it
    win.close:Hide()
    win.shut = W.IconButton(over, "close", 32, function() win:Hide() end)
    win.shut.icon:SetSize(16, 16)
    win.shut:SetPoint("TOPRIGHT", -12, -13)
    local sign = W.Icon(over, "gate", 24)
    W.OnAccent(function() sign:SetVertexColor(W.AccentForText()) end)
    sign:SetPoint("TOPLEFT", 18, -17)
    win.views = W.Tabs(over, VIEWS, function(key)
        if key == "runs" then return J.OpenRuns() end       -- it puts its page in win.runs
        win.view = key
        Draw()
    end)
    win.views:SetPoint("TOPLEFT", 48, -16)
    win.views:Place(500)
    win.search = W.EditBox(over, 280, "Dungeons, raids and bosses", function(text)
        if win.view ~= "dungeons" and win.view ~= "raids" and text ~= "" then win.view = "dungeons" end
        DrawSoon()
    end)
    win.search:SetHeight(32)
    W.Flat(win.search, 0.04, 0.04, 0.04, 0.9, 0.04, 0.04, 0.04, 0.9)
    win.search:SetTextInsets(32, 8, 0, 0)
    win.search.placeholder:SetPoint("LEFT", 32, 0)
    W.Icon(win.search, "search", 14, unpack(W.TEXT2)):SetPoint("LEFT", 11, 0)
    win.search:SetPoint("TOPRIGHT", -56, -13)
    win.topLine = W.Divider(win)
    win.topLine:SetPoint("TOPLEFT", 1, -TOP + 2)
    win.topLine:SetPoint("TOPRIGHT", -1, -TOP + 2)
    local function Part()
        local f = CreateFrame("Frame", nil, win)
        f:SetPoint("TOPLEFT", 18, -TOP - 10)
        f:SetPoint("BOTTOMRIGHT", -14, 44)
        f:SetFrameLevel(over:GetFrameLevel())
        return f
    end

    -- Every place
    win.browse = Part()
    win.grid = W.Scroll(win.browse)
    win.grid:SetAllPoints(win.browse)
    win.grid.OnScroll = Pictures
    win.grid.body:SetScript("OnSizeChanged", function(_, w) if w ~= win.gridWide then win.gridWide = w; DrawSoon() end end)
    win.nothing = W.Text(win.browse, 13, 0.6, 0.63, 0.67)
    win.nothing:SetPoint("TOP", 0, -40)
    win.nothing:SetText("No results.")

    -- One of them
    win.detail = Part()
    local d = win.detail
    d:SetPoint("TOPLEFT", 18, -TOP)
    win.back = CreateFrame("Button", nil, d)
    win.back:SetPoint("TOPLEFT", 0, -6)
    local arrow = W.Icon(win.back, "left", 11, unpack(W.TEXT))
    arrow:SetPoint("LEFT")
    win.back.text = W.Text(win.back, 13)
    win.back.text:SetPoint("LEFT", 17, 0)
    win.back.text:SetText("All places")
    win.back:SetSize(math.ceil(win.back.text:GetUnboundedStringWidth()) + 22, 22)
    win.back:SetScript("OnClick", function() win.view = at.raid and "raids" or "dungeons"; Draw() end)
    win.name = W.Text(d, 28, 1, 1, 1, "title")
    win.name:SetPoint("TOPLEFT", 0, -30)
    win.name:SetShadowOffset(1, -1)
    win.sub = W.Text(d, 13, unpack(W.TEXT))
    win.sub:SetPoint("TOPLEFT", 0, -65)
    win.sub:SetShadowOffset(1, -1)
    -- A button with its icon in front
    local function Act(label, icon, tip, fn)
        local b = W.Button(d, label, 100, 30, fn)
        b.icon = W.Icon(b, icon, 14, unpack(W.TEXT))
        b.icon:SetPoint("LEFT", 11, 0)
        b.text:SetPoint("CENTER", 10, 0)
        b:SetWidth(math.ceil(b.text:GetUnboundedStringWidth()) + 46)
        W.Tooltip(b, tip)
        return b
    end
    win.way = W.Primary(Act("Waypoint", "map", "Sets a waypoint to the entrance.", function() J.GoToInstance(at) end))
    W.OnAccent(function() win.way.icon:SetVertexColor(W.OnAccentText()) end)
    win.way:SetPoint("TOPRIGHT", -4, -48)
    win.fav = Act("Favorite", "star", "Click a boss's star or an item to favorite it. Favorites are listed first.", function() Flip("place", at.key) end)
    win.fav:SetPoint("RIGHT", win.way, "LEFT", -8, 0)
    win.group = Act("Find a group", "lfg", "Opens the Group Finder.", function() CF.Open("lfg") end)
    win.group:SetPoint("RIGHT", win.fav, "LEFT", -8, 0)
    local low = LOW - TOP
    win.bosses = W.Scroll(d)
    win.bosses:SetPoint("TOPLEFT", 0, -low)
    win.bosses:SetPoint("BOTTOMLEFT")
    win.bosses:SetWidth(SIDE)
    win.tabs = W.Tabs(d, TABS, function(key) win.tab = key; Draw() end)
    win.tabs:SetPoint("TOPLEFT", SIDE + 5, -low)
    win.tabs:Place(500)
    -- sort = { "loot", "recipes", "found" or "pvp", what each column sorts by }
    local function List(parent, key, columns, labels, left, top, sort)
        local head = W.ListHeader(parent, columns, labels, sort and function(c) SortBy(sort[1], sort[2][c], c) end)
        head:SetPoint("TOPLEFT", left, -top)
        head:SetPoint("TOPRIGHT", -4, -top)
        if sort then win.sortHeads[sort[1]] = head end
        local down = sort and 26 or 20
        local list = W.List(parent, columns, 30, 12, 13)
        list:SetPoint("TOPLEFT", left, -top - down)
        list:SetPoint("BOTTOMRIGHT", -4, 0)
        if key then win.parts[key] = { head, list } end
        return list
    end
    win.loot = List(d, "loot", LOOT, { "Item", "Boss", "Slot", "Drops", "Upgrade" }, SIDE + 16, low + 32, { "loot", LOOT_BY })
    win.recipes = List(d, "recipes", RECIPE, { "Recipe", "Boss", "Profession", "Drops", "For You" }, SIDE + 16, low + 32, { "recipes", LOOT_BY })
    win.quests = List(d, "quests", QUESTS, { "Quest", "Level", "You", "From" }, SIDE + 16, low + 32)
    win.about = List(d, "about", ABOUT, { "", "" }, SIDE + 16, low + 32)

    -- Your runs (Runs.lua)
    win.runs = CreateFrame("Frame", nil, win)
    win.runs:SetPoint("TOPLEFT", 4, -TOP - 8)
    win.runs:SetPoint("BOTTOMRIGHT")

    -- PvP gear
    win.pvpPart = Part()
    win.pvpSide = W.Scroll(win.pvpPart)
    win.pvpSide:SetPoint("TOPLEFT")
    win.pvpSide:SetPoint("BOTTOMLEFT")
    win.pvpSide:SetWidth(SIDE)
    win.pvpWhere = W.Text(win.pvpPart, 13, unpack(W.TEXT2))
    win.pvpWhere:SetPoint("TOPLEFT", SIDE + 22, -6)
    win.pvpWhere:SetPoint("TOPRIGHT", -4, -6)
    win.pvp = List(win.pvpPart, nil, PVP, { "Item", "Requires", "Slot", "Cost", "Upgrade" }, SIDE + 16, 32, { "pvp", PVP_BY })

    -- An item anywhere
    win.finder = Part()
    win.found = List(win.finder, nil, { LOOT[1], { 320, "LEFT" }, LOOT[4], LOOT[5] }, { "Item", "Source", "Drops", "For "
        .. "You" }, 0, 36, { "found", { "item", "from", "drops", "you" } })
    if not SLOTS then
        SLOTS, STATS = { { 0, "Any" } }, { { "", "Any" } }
        for _, slot in ipairs({ 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 13, 16, 17, 18 }) do SLOTS[#SLOTS + 1] = { slot, X.SlotName(slot) } end
        SLOTS[#SLOTS + 1] = { RECIPES, "Recipes" }
        for _, stat in ipairs(X.STAT_ORDER) do STATS[#STATS + 1] = { stat, X.StatName(stat) } end
    end
    win.what = W.EditBox(win.finder, 260, "Item name", function() DrawSoon() end)
    win.what:SetPoint("TOPLEFT", 0, 0)
    local slot = W.Pick(win.finder, "Slot", SLOTS, function() return win.slot end, function(v) win.slot = v; Draw() end)
    slot:SetPoint("TOPLEFT", 282, -1)
    local stat = W.Pick(win.finder, "With", STATS, function() return win.stat end, function(v) win.stat = v; Draw() end)
    stat:SetPoint("TOPLEFT", 480, -1)

    local function Filter(key, label, tip)
        return W.Check(win, label, function() return feature:Opt(key) end, function(v) feature:SetOpt(key, v) end, tip)
    end
    win.usable = Filter("usable", "Usable only", "Loot and quests you can use now or at a higher level.")
    win.usable:SetPoint("BOTTOMLEFT", 18, 13)
    win.missing = Filter("missing", "Hide collected")
    win.missing:SetPoint("LEFT", win.usable, "RIGHT", 28, 0)
    win.note = W.Text(win, 12, unpack(W.FAINT))
    win.note:SetPoint("BOTTOMRIGHT", -18, 17)
    win.note:SetText("* WoW Classic data      ? has an effect we can't score")
    local foot = W.Divider(win)
    foot:SetPoint("BOTTOMLEFT", 1, 43)
    foot:SetPoint("BOTTOMRIGHT", -1, 43)
    win:SetScript("OnShow", function()
        if RequestRaidInfo then RequestRaidInfo() end
        Draw()
    end)
    win:SetScript("OnHide", function() Pictures(); win.painted = nil; win.banner.art:Set(nil) end)
    W.ApplySkin()
end

function J.JournalWindow() return win end
-- Where the runs go in here, opened at that tab; nil while this window is off.
function J.RunsTab()
    if not feature.active then return nil end
    if not win then Make() end
    win.view = "runs"
    if win:IsShown() then Draw() else win:Show() end
    if win.Raise then win:Raise() end
    return win.runs
end
function J.OpenJournal(what)
    if not feature.active then CF.Open("journal", "dungeons") return false end
    if not win then Make() end
    local pvp = type(what) == "number" and J.PvPItem(what) or what == "pvp"
    if pvp then
        win.view, win.pvpGroup, win.pvp.offset = "pvp", pvp ~= true and pvp.group.key or nil, 0
        win.item = pvp ~= true and pvp.id or nil
        win.find = win.item ~= nil
    elseif what ~= nil then
        local boss, i
        if type(what) == "number" then
            for _, s in ipairs(X.Sources(what)) do
                if s.place and not i then
                    for _, one in ipairs(J.Instances()) do if one.place == s.place then i = one end end
                    boss = s.kind == "boss" and J.Boss(s.name) or nil
                end
            end
            if not i then Say("no known dungeon or raid drops that.") return false end
        else
            i = J.Instance(what) or J.FindInstance(what)
            if not i then boss, i = J.Boss(what) end
            if not i then       -- a part of a boss's name
                local text = tostring(what):lower()
                for _, one in ipairs(J.Instances()) do
                    for _, b in ipairs(one.bosses) do if not i and b.name:lower():find(text, 1, true) then boss, i = b, one end end
                end
            end
            if not i then Say(("no dungeon, raid or boss is called \"%s\"."):format(tostring(what))) return false end
        end
        at, win.view, win.boss, win.tab = i, "place", boss and boss.name or nil, "loot"
        win.item = type(what) == "number" and what or nil
        if win.item and X.Recipe(win.item) then
            win.tab = "recipes"
            if X.Recipe(win.item).pool then win.boss = nil end      -- not only the first who drops it
        end
        win.find = win.item ~= nil
        win.loot.offset, win.recipes.offset = 0, 0
    elseif not win:IsShown() then       -- inside one: that one
        local map = Plain((IsInInstance())) and Num((select(8, GetInstanceInfo())))
        local here = map and J.InstancesAt(map)[1]
        if win.view == "runs" and not here then win.view = "dungeons" end
        if here then
            local same = at and at.map == map
            if not same then win.boss, win.item = nil, nil end
            at, win.view = same and at or here, "place"
        end
    end
    if win:IsShown() then Draw() else win:Show() end
    if win.Raise then win:Raise() end
    return true
end

J.Command("dungeons", function(rest)
    rest = strtrim(rest or "")
    if rest ~= "" then J.OpenJournal(tonumber(rest) or rest:lower() == "pvp" and "pvp" or rest)
    elseif win and win:IsShown() then win:Hide()
    else J.OpenJournal() end
end, "/cf dungeons [name of a dungeon, raid or boss, or pvp]")

local key = CreateFrame("Button", "ConvrgeForeverDungeons", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", function() if win and win:IsShown() then win:Hide() else J.OpenJournal() end end)
_G["BINDING_NAME_CLICK ConvrgeForeverDungeons:LeftButton"] = "Open dungeon journal"

-- Other gear, weights or picks: what an item is to you is asked anew.
X.OnLists(function() wipe(gains); DrawSoon() end)
J.OnKills(DrawSoon)

local function Soon() DrawSoon() end
local function Mine() wipe(gains); DrawSoon() end
feature = CF:NewFeature("journal", {
    key = "dungeonJournal", label = "Dungeon journal", page = "dungeons", group = "Dungeon Journal",
    tip = "Shows levels, bosses, loot, quests, keys and lockouts for every dungeon and raid, and PvP gear. Opens with /cf dungeons.",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() J.OpenJournal() end, when = function(f) return f.active end },
        { key = "mine", label = "List dungeons for my level first", default = true },
        { key = "usable", label = "Only show usable loot", default = false },
        { key = "missing", label = "Hide loot I already have", default = false },
        { label = "Clear favorites", kind = "button", width = 150, click = function() if M.db then M.db.favorites = nil end; DrawSoon() end },
        { kind = "note", label = "WoW Forever doesn't include the default Adventure Guide or its dungeon maps." },
    },
    Enable = function() J.LookAtBosses("journal", true) end,
    events = { UPDATE_INSTANCE_INFO = Soon, BAG_UPDATE_DELAYED = Mine, PLAYER_LEVEL_UP = Mine, SKILL_LINES_CHANGED = Mine, NEW_RECIPE_LEARNED = Mine, GET_ITEM_INFO_RECEIVED = Soon, PLAYER_REGEN_ENABLED = Soon },
    Changed = function() DrawSoon() end,
    Disable = function() J.LookAtBosses("journal", false); if win then win:Hide() end end,
})

---------------------------------------------------------------------------
-- Beside the world map
---------------------------------------------------------------------------
local onMap
local CORNERS = { { "TOPRIGHT", "Top right" }, { "TOPLEFT", "Top left" }, { "BOTTOMRIGHT", "Bottom right" }, { "BOTTOMLEFT", "Bottom left" } }
local INSET = { TOPRIGHT = { -8, -60 }, TOPLEFT = { 8, -60 }, BOTTOMRIGHT = { -8, 8 }, BOTTOMLEFT = { 8, 8 } }

local function MapButton(front, n)
    local b = front.rows[n]
    if b then return b end
    b = CreateFrame("Button", nil, front)
    b:SetHeight(18)
    b:SetPoint("TOPLEFT", 6, -22 - (n - 1) * 18)
    b:SetPoint("TOPRIGHT", -6, -22 - (n - 1) * 18)
    b.text = W.Text(b, 12)
    b.text:SetPoint("LEFT")
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.1)
    b:SetScript("OnClick", function(self)
        if feature.active then J.OpenJournal(self.place.key) else J.GoToInstance(self.place) end
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        PlaceTip(GameTooltip, self.place)
        GameTooltip:AddLine(feature.active and "Click to view bosses and loot" or "Click for a waypoint", 0.4, 0.8, 0.4)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    front.rows[n] = b
    return b
end

local function MapFrame()
    local front = CF.Map and CF.Map.Front and CF.Map.Front("dungeons")
    if not front or front.rows then return front end
    front.rows = {}
    W.Flat(front, 0.067, 0.067, 0.067, 0.85, 0.25, 0.25, 0.25, 1)
    front.title = W.AccentText(front, 12)
    front.title:SetPoint("TOPLEFT", 6, -5)
    front.title:SetText("Dungeons & Raids")
    return front
end

local function MapList(map)
    local front = MapFrame()
    if not front or front.map == map then return end
    front.map = map
    local n, wide, level = 0, 110, Level()
    for _, i in ipairs(J.Instances()) do
        if i.zone == map then
            n = n + 1
            local b = MapButton(front, n)
            b.place = i
            b.text:SetText(i.name .. "  " .. LevelText(i, level))
            b:Show()
            wide = math.max(wide, (Num(b.text:GetStringWidth()) or 0) + 14)
        end
    end
    for k = n + 1, #front.rows do front.rows[k]:Hide() end
    local corner = INSET[onMap:Opt("corner")] and onMap:Opt("corner") or "TOPRIGHT"
    front:ClearAllPoints()
    front:SetPoint(corner, INSET[corner][1], INSET[corner][2])
    front:SetSize(wide, 28 + n * 18)
    front:SetShown(n > 0)
end
local function MapAgain()
    local front = MapFrame()
    if front then front.map = nil; if not onMap.active then front:Hide() end end
    if CF.Map and CF.Map.Watching then CF.Map.Watching() end
end

local watching
onMap = CF:NewFeature("journal", {
    key = "worldMapList", label = "Dungeon list on the world map", page = "dungeons", group = "Dungeon Journal",
    tip = "Lists the current zone's dungeons and raids in a corner of the map. Click one to open it.",
    options = { { key = "corner", label = "Map corner", kind = "choice", choices = CORNERS, default = "TOPRIGHT" } },
    events = { PLAYER_LEVEL_UP = MapAgain, PLAYER_ENTERING_WORLD = MapAgain },
    Enable = function(f)
        if not watching and CF.Map and CF.Map.Watch then watching = true; CF.Map.Watch(f, MapList) end
        MapAgain()
    end,
    Changed = MapAgain, Disable = MapAgain,
})
