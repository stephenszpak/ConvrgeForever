-- Journal: the window of dungeons and raids (/cf dungeons, and a key binding), and the ones of a zone beside its map.
-- It opens on a card for every place, the ones for your level first. A card opens the place: its bosses on the left,
-- and loot, quests and the rest of what there is to know on the right.
--
--   J.OpenJournal(what)     opens it on a dungeon (its key or name), a boss's name, or what drops an item (its ID);
--                           nil: as it was. false, and the settings, while the window is switched off
--   J.JournalWindow()       for tests
--
-- What an item would do for you is Best's to say: gains, picks, what can be used. Worked out a little at a time
-- outside of combat. Saved: db.favorites = { place = { [key] = true }, boss = { [name] = true }, item = { [itemID] = true } }

local _, CF = ...
local J, X, W, Plain = CF.Journal, CF.Best, CF.W, CF.Plain
local M = CF.modules.journal
local GREEN, GREY, RED, GOLD, ORANGE = W.GREEN, W.GREY, W.RED, "ffd100", "ff9d45"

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
local function ItemText(id)
    local it = X.Describe(id)
    local name = it and it.name or Text(C_Item.GetItemNameByID(id)) or "Item " .. id
    local c = it and it.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[it.quality]
    local icon = Plain(C_Item.GetItemIconByID(id)) or 134400
    return ("|T%s:16:16:0:0:64:64:5:59:5:59|t %s"):format(icon, c and c.hex and c.hex .. name .. "|r" or name), name
end
local function SlotText(id)
    local it = X.Describe(id)
    return it and it.slot and X.SlotName(it.slot) or ""
end

-- What an item is to you, once worked out: see `gains`.
function J.LootWorth(id) return gains[id] end
local function Judge(id)
    local spec = X.Spec()
    local ok, why, kind = X.Usable(id, spec)
    local g = { own = X.Have(id) }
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

-- In a few words, for a list
function J.WorthText(id)
    local g = gains[id]
    if not g then return "" end
    if g.own then return W.C(GREY, "you have it") end
    if g.why and not g.late then return W.C(GREY, "not for you") end
    local text = ""
    if g.want then text = PICK end
    if g.percent then
        text = text .. (math.abs(g.percent) < 0.05 and W.C(GREY, "same") or W.C(g.percent > 0 and GREEN or RED, ("%+.1f%%"):format(g.percent)))
        if g.unknown then text = text .. W.C(GREY, " ?") end
    end
    return g.late and text .. W.C(GREY, " later") or text
end

local function ItemTip(tt, id, hint)
    tt:SetItemByID(id)
    local g = gains[id]
    if g and g.why then tt:AddLine(g.why, 1, 0.45, 0.45, true) end
    if g and g.want then tt:AddLine(g.want, 1, 0.82, 0) end
    if g and g.unknown then tt:AddLine("It has an effect we can't weigh.", 0.6, 0.6, 0.6, true) end
    tt:AddLine(" ")
    local classic
    for n, s in ipairs(X.Sources(id)) do
        if n <= 4 then tt:AddLine(X.SourceText(s), 1, 0.82, 0, true); classic = classic or s.classic end
    end
    if classic then tt:AddLine("* known from WoW Classic; WoW Forever may differ", 0.6, 0.6, 0.6, true) end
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

local function ItemRow(row, from, click)
    local id = row.id
    local chance = row.chance and row.chance .. "%" or row.seen and ("seen %d"):format(row.seen) or ""
    return {
        cols = { "   " .. Star("item", id) .. ItemText(id), from or SlotText(id), chance .. (row.classic and " *" or ""), J.WorthText(id) },
        id = id,
        tip = function(tt) ItemTip(tt, id, click and "Click: open the dungeon. Shift-click: link.") end,
        onClick = function()
            if Linked(id) then return end
            if click then click() else Flip("item", id) end
        end,
    }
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
    if n > 0 then tt:AddLine(("%d of %d bosses killed by you%s"):format(n, #i.bosses, done and ", the last one too" or ""), 0.4, 0.87, 0.4) end
    for _, l in ipairs(J.Lockouts(i)) do
        if l.mine then tt:AddLine(("You are saved to it for %s%s"):format(SecondsToTime and SecondsToTime(l.ends - time()) or "now",
            l.done and l.bosses and (": %d of %d"):format(l.done, l.bosses) or ""), 1, 0.45, 0.45) end
    end
end

-- What a card says beside the picture: quests done, better gear in there (once that's worked out), and tags.
local function Upgrades(i)
    local n
    for _, list in pairs(J.Loot(i) or {}) do
        for _, row in ipairs(list) do
            local g = gains[row.id]
            if not g then return nil end
            n = (n or 0) + ((g.want or (g.percent or 0) > 0.05) and not g.own and not g.late and 1 or 0)
        end
    end
    return n
end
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
    at, win.view, win.boss, win.jump, win.tab = i, "place", boss, boss ~= nil, "loot"
    win.loot.offset = 0
    Draw()
end

local function NewCard(body)
    local c = CreateFrame("Button", nil, body, "BackdropTemplate")
    W.Flat(c, 0.09, 0.09, 0.09, 1, 0.2, 0.2, 0.2, 1)
    c.art = W.Art(c, "bottom")
    c.name = W.Text(c, 14, 1, 1, 1)
    c.name:SetShadowOffset(1, -1)
    c.line = W.Text(c, 11, 0.86, 0.84, 0.62)
    c.line:SetShadowOffset(1, -1)
    c.right = W.Text(c, 11, 0.8, 0.8, 0.8)
    c.right:SetJustifyH("RIGHT")
    c.right:SetShadowOffset(1, -1)
    c.tags = W.Text(c, 11)
    c.tags:SetPoint("TOPLEFT", 10, -8)
    c.tags:SetShadowOffset(1, -1)
    c.star = W.IconButton(c, "star", 24, function(self) Flip(self.kind, self.id) end)
    c.star:SetPoint("TOPRIGHT", -4, -4)
    W.Tooltip(c.star, "Favorite: favorites come first")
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
    if fav then c.star:Tint(1, 0.76, 0.3) else c.star:Tint(0.62, 0.66, 0.71) end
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
        right = (up and up > 0 and W.C(GREEN, up .. " better") .. "   " or "") .. (all > 0 and W.C(done == all and GREEN or GOLD, "! ") .. done .. "/" .. all or ""),
        tip = function(tt)
            PlaceTip(tt, i)
            if all > 0 then tt:AddLine(("%d of %d quests done"):format(done, all), 0.9, 0.9, 0.9) end
            if up and up > 0 then tt:AddLine(("%d items in there would be better than what you wear"):format(up), 0.4, 0.87, 0.4) end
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
            few[#few + 1] = { kind = "item", id = id, name = (ItemText(id)), right = X.Have(id) and W.C(GREEN, "got it") or "",
                tip = function(tt) ItemTip(tt, id, "Click: where it drops. Shift-click: link.") end,
                onClick = function() if not Linked(id) then J.OpenJournal(id) end end }
        end
        if #few > 0 then out[#out + 1] = { "Bosses and items you want", few } end
    end
    local function Rest(i) return Kind(i) and not Fav("place", i.key) end
    if text ~= "" then Group("Found", Rest)
    elseif raids then Group("Raids", Rest)
    elseif feature:Opt("mine") then
        Group("For your level", function(i) return Rest(i) and Fits(i, level) end)
        Group("Coming up", function(i) return Rest(i) and i.min > level end)
        Group("Below your level", function(i) return Rest(i) and i.max < level end)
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
        h.text:SetText(sec[1]:upper())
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
local BOSS = 44
local function NewBoss(body, n)
    local r = CreateFrame("Button", nil, body)
    r:SetHeight(BOSS)
    r:SetPoint("TOPLEFT", 0, -(n - 1) * BOSS)
    r:SetPoint("TOPRIGHT", 0, -(n - 1) * BOSS)
    r.back = W.AccentTexture(r, "BACKGROUND")
    r.back:SetAllPoints()
    r.back:SetAlpha(0.16)
    r.face = W.Portrait(r, 36)
    r.face:SetPoint("LEFT", 6, 0)
    r.name = W.Text(r, 13)
    r.name:SetPoint("TOPLEFT", 52, -8)
    r.name:SetPoint("TOPRIGHT", -28, -8)
    r.sub = W.Text(r, 10, 0.55, 0.58, 0.62)
    r.sub:SetPoint("TOPLEFT", 52, -25)
    r.sub:SetPoint("TOPRIGHT", -28, -25)
    r.star = W.IconButton(r, "star", 22, function(self) Flip("boss", self.id) end)
    r.star:SetPoint("RIGHT", -4, 0)
    W.Tooltip(r.star, "Favorite")
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.05)
    r:SetScript("OnClick", function(self)
        win.boss, win.tab, win.jump = self.boss.name, "loot", true
        Draw()
    end)
    r:SetScript("OnEnter", function(self) W.ShowTruncated(self, { self.name }) end)
    r:SetScript("OnLeave", GameTooltip_Hide)
    win.bossRows[n] = r
    return r
end
local function DrawBosses()
    for n, b in ipairs(at.bosses) do
        local r = win.bossRows[n] or NewBoss(win.bosses.body, n)
        local mine, all = J.Kills(b.name)
        r.boss = b
        r.star.id = b.name
        r.back:SetShown(win.boss == b.name)
        if win.boss == b.name then r.face:Set(J.Face(b), W.Accent())
        elseif all > 0 then r.face:Set(J.Face(b), 0.36, 0.62, 0.4)
        else r.face:Set(J.Face(b)) end
        r.name:SetText(b.name)
        r.sub:SetText(all == 0 and "Not killed yet" or mine == all and ("Killed %d"):format(all) or ("Killed %d, %d by all of yours"):format(mine, all))
        local fav = Fav("boss", b.name)
        W.SetIcon(r.star.icon, fav and "starred" or "star")
        if fav then r.star:Tint(1, 0.76, 0.3) else r.star:Tint(0.36, 0.40, 0.45) end
        r:Show()
    end
    for n = #at.bosses + 1, #win.bossRows do win.bossRows[n]:Hide() end
    win.bosses:SetContentHeight(#at.bosses * BOSS)
end

---------------------------------------------------------------------------
-- Bosses and loot
---------------------------------------------------------------------------
local LOOT = { { 260, "LEFT", flex = true }, { 90, "LEFT" }, { 64, "RIGHT" }, { 110, "RIGHT" } }

local function BossRow(b)
    local mine, all = J.Kills(b.name)
    local text = all > 0 and (mine == all and ("killed %d"):format(all) or ("killed %d (%d)"):format(mine, all)) or ""
    return {
        cols = { Star("boss", b.name) .. W.C(GOLD, b.name), "", "", W.C(GREY, text) }, boss = b.name,
        tip = function(tt)
            tt:AddLine(b.name, 1, 0.82, 0)
            tt:AddLine(("Killed %d times by this character, %d by all of yours"):format(mine, all), 0.9, 0.9, 0.9)
            if not (CF:Feature("journal", "bossKills") or {}).active then tt:AddLine("Counting boss kills is switched off.", 0.6, 0.6, 0.6) end
            tt:AddLine("Click: favorite", 0.6, 0.6, 0.6)
        end,
        onClick = function() Flip("boss", b.name) end,
    }
end

local function LootRows(i)
    local loot = J.Loot(i)
    local rows, ids, listed = {}, {}, {}
    local function Add(list)
        local n = 0
        for _, row in ipairs(list or {}) do
            ids[#ids + 1] = row.id
            if Shown(row.id) then rows[#rows + 1] = ItemRow(row); n = n + 1 end
        end
        return n
    end
    for _, b in ipairs(i.bosses) do
        rows[#rows + 1] = BossRow(b)
        listed[b.name] = true
        if loot and Add(loot[b.name]) == 0 then
            rows[#rows + 1] = { cols = { "   " .. W.C(GREY, loot[b.name] and "Nothing that fits what you're looking for" or "Nobody has told us what it drops yet") } }
        end
    end
    local more = {}
    for who in pairs(loot or {}) do if not listed[who] and who ~= "" then more[#more + 1] = who end end
    table.sort(more)
    if loot and loot[""] then more[#more + 1] = "" end
    for _, who in ipairs(more) do
        rows[#rows + 1] = { cols = { W.C(GOLD, who == "" and "Anybody in there" or who), "", "", W.C(GREY, who == "" and "" or "not a main boss") } }
        if Add(loot[who]) == 0 then rows[#rows] = nil end
    end
    return rows, ids, loot ~= nil
end

local function DrawLoot()
    local rows, ids, known = LootRows(at)
    win.loot:SetData(rows, "Nobody has told us what's in there yet.")
    if win.jump and win.boss then
        if known then win.jump = nil end
        for n, r in ipairs(rows) do if r.boss == win.boss then win.loot.offset = n - 1; win.loot:Refresh() break end end
    end
    if not known then J.WarmLoot(function() if win:IsShown() then Draw() end end) return end
    J.JudgeLoot("journal.worth", ids, function() if win:IsShown() and win.view == "place" and win.tab == "loot" then win.loot:SetData((LootRows(at)), "") end end)
end

---------------------------------------------------------------------------
-- Finding loot
---------------------------------------------------------------------------
local SLOTS, STATS
local FIND_MOST = 200
local function FindRows()
    local words, slot, stat = (win.what:GetText() or ""):lower(), win.slot, win.stat
    if #words < 2 and slot == 0 and stat == "" then return nil end
    local rows, ids, seen = {}, {}, {}
    for _, i in ipairs(J.Instances()) do
        for who, list in pairs(J.Loot(i) or {}) do
            for _, row in ipairs(list) do
                local it = X.Describe(row.id)
                if it and it.name and (slot == 0 or it.slot == slot) and (#words < 2 or it.name:lower():find(words, 1, true))
                    and (stat == "" or ((X.ItemStats(it) or {})[stat] or 0) > 0) and not seen[row.id .. i.key .. who] then
                    seen[row.id .. i.key .. who] = true
                    ids[#ids + 1] = row.id
                    if Shown(row.id) then
                        rows[#rows + 1] = { row = row, i = i, who = who, p = gains[row.id] and not gains[row.id].own and gains[row.id].percent or -1000, name = it.name }
                    end
                end
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.p ~= b.p then return a.p > b.p end
        if a.name ~= b.name then return a.name < b.name end
        return a.i.n < b.i.n
    end)
    local out = {}
    for n = 1, math.min(#rows, FIND_MOST) do
        local r = rows[n]
        out[n] = ItemRow(r.row, (r.who ~= "" and r.who .. ", " or "") .. r.i.name, function()
            J.OpenJournal(r.who ~= "" and J.Boss(r.who) and r.who or r.i.key)
        end)
    end
    if #rows > FIND_MOST then out[#out + 1] = { cols = { W.C(GREY, ("and %d more: say more of the name, or pick a slot"):format(#rows - FIND_MOST)) } } end
    return out, ids
end
local function DrawFind()
    local rows, ids = FindRows()
    win.found:SetData(rows or {}, rows and (J.Loot(J.Instances()[1]) and "Nothing found." or "One moment...")
        or "Type a part of an item's name, or pick a slot or a stat: every boss of every dungeon and raid is searched.")
    if not J.Loot(J.Instances()[1]) then J.WarmLoot(function() if win:IsShown() then Draw() end end) return end
    if ids then J.JudgeLoot("journal.worth", ids, function() if win:IsShown() and win.view == "find" then win.found:SetData(FindRows() or {}, "Nothing found.") end end) end
end

---------------------------------------------------------------------------
-- Quests
---------------------------------------------------------------------------
local QUESTS = { { 240, "LEFT", flex = true }, { 40, "RIGHT" }, { 150, "LEFT" }, { 170, "LEFT" } }
local STATE = { ready = { 1, "Hand it in", GREEN }, active = { 2, "In your log", GOLD }, open = { 3, "You can take it", "ffffff" }, later = { 4, "Not yet", GREY },
    done = { 5, "Done", GREEN }, never = { 6, "Not for you", GREY } }

local function DrawQuests()
    if not (J.QuestsIn and J.Quest and J.QuestState) then return win.quests:SetData({}, "The quests aren't there.") end
    local rows = {}
    for _, id in ipairs(J.QuestsIn("i" .. at.map) or {}) do
        local q = J.Quest(id)
        local state, why = J.QuestState(id)
        local s = STATE[state]
        if q and s and not (state == "never" and feature:Opt("usable")) then
            local who = (state == "ready" and q.ender or q.giver) or q.giver
            rows[#rows + 1] = {
                order = s[1], level = q.level or 0, name = q.name or "Quest " .. id,
                cols = { q.name or "Quest " .. id, q.level and tostring(q.level) or "?", W.C(s[3], s[2]), who and who.name or "" },
                tip = function(tt)
                    tt:AddLine(q.name or "Quest " .. id, 1, 0.82, 0)
                    if type(why) == "string" then tt:AddLine(why, 0.9, 0.9, 0.9, true) end
                    if q.classic then tt:AddLine("Known from WoW Classic; WoW Forever may differ.", 0.6, 0.6, 0.6, true) end
                    if who and who.map then tt:AddLine("Click for the way to " .. (who.name or "whoever has it") .. ".", 0.6, 0.6, 0.6) end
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
    win.quests:SetData(rows, "Nobody has told us of any quests in there yet.")
end

---------------------------------------------------------------------------
-- What else there is to say
---------------------------------------------------------------------------
local ABOUT = { { 130, "LEFT" }, { 300, "LEFT", flex = true } }
local HOW = {
    enter = "%s: without it you can't get in", ["new"] = "%s: opens the gate to it", door = "%s: opens the way in, one in the group is enough",
    window = "%s: straight in from Blackrock Mountain; without it the way is through Blackrock Depths",
    back = "%s: opens the back entrance", inside = "%s: opens doors inside",
}

function J.GoToInstance(i)
    if i.entrance and CF.Map and CF.Map.Go then
        if CF.Map.Go(i.entrance.map, i.entrance.x, i.entrance.y, i.name) == false then Say("the game takes no waypoint there.") return false end
        return true
    end
    local zone = ZoneName(i.zone)
    Say(("nobody has told us exactly where the entrance of %s is yet%s. Walk in once and it's known."):format(i.name, zone and ", only that it's in " .. zone or ""))
    return false
end

local function DrawAbout()
    local rows = {}
    local function Add(label, text, click, tip)
        rows[#rows + 1] = { cols = { W.C(GREY, label), text }, onClick = click, tip = tip and function(tt) tt:AddLine(text, 1, 1, 1, true); tt:AddLine(tip, 0.6, 0.6, 0.6, true) end or nil }
    end
    Add("Levels", at.min == at.max and tostring(at.min) or ("%d to %d"):format(at.min, at.max))
    Add("Players", tostring(at.size))
    if at.entry then Add("To get in", "level " .. at.entry) end
    Add("Entrance", (ZoneName(at.zone) or (at.zone and "Map " .. at.zone) or "Nobody has told us yet")
        .. (at.entrance and (", %.1f, %.1f"):format(at.entrance.x * 100, at.entrance.y * 100) or at.zone and ", but not where exactly" or ""),
        function() J.GoToInstance(at) end, at.entrance and "Click for the way there." or "Walk in once with this section on and it's known from then on.")
    Add("Starts anew", at.days == 7 and "every week" or at.days and ("every %d days"):format(at.days) or "whenever the leader resets it with nobody inside")
    for _, n in ipairs(at.needs) do
        local name = n.kind == "item" and Text(C_Item.GetItemNameByID(n.id)) or n.name
        local have = n.kind == "item" and X.Have(n.id) or n.kind == "quest" and C_QuestLog.IsQuestFlaggedCompleted and Plain(C_QuestLog.IsQuestFlaggedCompleted(n.id))
        Add(n.kind == "item" and "Key" or "Quest", HOW[n.how]:format(W.C(have and GREEN or RED, name)) .. (n.how == "new" and "" or " *"), nil,
            (have and (n.kind == "item" and "You have it." or "You have done it.") or n.kind == "item" and "You don't have it on you or in the bank." or "You haven't done it.")
            .. (n.how == "new" and "" or " Known from WoW Classic."))
    end
    for _, r in ipairs(at.reps) do
        Add("Reputation", ("%s, up to %s *"):format(r.name, r.standing), nil, "Earned by killing in there. Known from WoW Classic.")
        for _, who in ipairs(r.from) do
            Add("", ("%s%s *"):format(who.name, ZoneName(who.map) and ", " .. ZoneName(who.map) or ""), function() if who.map and CF.Map then CF.Map.Go(who.map, who.x, who.y, who.name) end end,
                "Has things for that reputation. Click for the way there.")
        end
    end
    local locks = J.Lockouts(at)
    for n, l in ipairs(locks) do
        Add(n == 1 and "Saved" or "", ("%s%s, %s left"):format(l.name or "?", l.done and l.bosses and (" (%d of %d)"):format(l.done, l.bosses) or "",
            SecondsToTime and SecondsToTime(l.ends - time()) or date("%d %b", l.ends)))
    end
    for n, c in ipairs(J.BeenHere(at)) do
        if n > 8 then break end
        Add(n == 1 and "Been here" or "", ("%s: %d of %d bosses"):format(c.name, c.bosses, #at.bosses))
    end
    if #locks == 0 and at.raid then Add("Saved", "none of your characters we know of") end
    win.about:SetData(rows)
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local VIEWS = { { "dungeons", "Dungeons" }, { "raids", "Raids" }, { "find", "Find loot" }, { "runs", "Your runs" } }
local TABS = { { "loot", "Loot" }, { "quests", "Quests" }, { "about", "About it" } }
local TOP, SIDE = 58, 236       -- under the title, and the bosses' column

function Draw()
    if not (win and win:IsShown()) then return end
    at = at or J.Instances()[1]
    local view, tab = win.view, win.tab
    local place = view == "place"
    win.views:Select(place and (at.raid and "raids" or "dungeons") or view)
    win.browse:SetShown(view == "dungeons" or view == "raids")
    win.detail:SetShown(place)
    win.finder:SetShown(view == "find")
    win.runs:SetShown(view == "runs")
    for _, w in ipairs({ win.usable, win.missing, win.note }) do w:SetShown(view ~= "runs") end
    if view == "runs" then return end
    win.usable.Refresh(); win.missing.Refresh()
    if view == "find" then return DrawFind() end
    if not place then
        DrawGrid()
        if J.Loot(J.Instances()[1]) then WeighLevel() else J.WarmLoot(function() if win:IsShown() then WeighLevel() end end) end
        return
    end
    win.name:SetText(at.name)
    win.sub:SetText(("%s for %d   ·   level %s%s"):format(at.raid and "Raid" or "Dungeon", at.size,
        at.min == at.max and at.min or at.min .. " to " .. at.max, ZoneName(at.zone) and "   ·   " .. ZoneName(at.zone) or ""))
    if win.painted ~= at.key then
        win.painted = at.key
        win.banner.art:Set(J.Art(at), win.banner:GetWidth(), win.banner:GetHeight())
    end
    win.tabs:Select(tab)
    for key, list in pairs(win.parts) do for _, p in ipairs(list) do p:SetShown(key == tab) end end
    win.fav.text:SetText(Fav("place", at.key) and "Not a favorite" or "Favorite")
    win.group:SetShown(CF.modules.lfg ~= nil and CF.modules.lfg.running == true)
    DrawBosses()
    if tab == "loot" then DrawLoot() elseif tab == "quests" then DrawQuests() else DrawAbout() end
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
    win.cards, win.heads, win.bossRows = {}, {}, {}
    local sign = W.Icon(win, "gate", 24, W.Accent())
    sign:SetPoint("TOPLEFT", 18, -17)
    win.title:SetPoint("TOPLEFT", 52, -20)
    win.title:SetFont(W.FontPath(), 18, "")
    win.close:SetPoint("TOPRIGHT", -16, -18)
    win.views = W.Tabs(win, VIEWS, function(key)
        if key == "runs" then return J.OpenRuns() end       -- it puts its page in win.runs
        win.view = key
        Draw()
    end)
    win.views:SetPoint("TOPLEFT", 236, -16)
    win.views:Place(420)
    win.search = W.EditBox(win, 280, "Search dungeons, raids and bosses", function(text)
        if win.view ~= "dungeons" and win.view ~= "raids" and text ~= "" then win.view = "dungeons" end
        DrawSoon()
    end)
    win.search:SetPoint("TOPRIGHT", -52, -17)
    local line = W.Divider(win)
    line:SetPoint("TOPLEFT", 1, -TOP + 2)
    line:SetPoint("TOPRIGHT", -1, -TOP + 2)
    local function Part()
        local f = CreateFrame("Frame", nil, win)
        f:SetPoint("TOPLEFT", 18, -TOP - 10)
        f:SetPoint("BOTTOMRIGHT", -14, 40)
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
    win.nothing:SetText("Nothing by that name.")

    -- One of them
    win.detail = Part()
    local d = win.detail
    win.banner = CreateFrame("Frame", nil, d, "BackdropTemplate")
    win.banner:SetPoint("TOPLEFT")
    win.banner:SetPoint("TOPRIGHT", -4, 0)
    win.banner:SetHeight(112)
    W.Flat(win.banner, 0.09, 0.09, 0.09, 1, 0.2, 0.2, 0.2, 1)
    win.banner.art = W.Art(win.banner, "bottom")
    win.back = W.Button(win.banner, "All places", 100, 24, function() win.view = at.raid and "raids" or "dungeons"; Draw() end)
    win.back:SetPoint("TOPLEFT", 12, -12)
    W.Icon(win.back, "left", 11):SetPoint("LEFT", 8, 0)
    win.back.text:SetPoint("CENTER", 7, 0)
    win.name = W.Text(win.banner, 22, 1, 1, 1)
    win.name:SetPoint("BOTTOMLEFT", 14, 32)
    win.name:SetShadowOffset(1, -1)
    win.sub = W.Text(win.banner, 12, 0.86, 0.84, 0.62)
    win.sub:SetPoint("BOTTOMLEFT", 14, 13)
    win.sub:SetShadowOffset(1, -1)
    local function Act(label, width, tip, fn)
        local b = W.Button(win.banner, label, width, 24, fn)
        W.Tooltip(b, tip)
        return b
    end
    win.way = Act("The way there", 104, "Points the way to the entrance.", function() J.GoToInstance(at) end)
    win.way:SetPoint("BOTTOMRIGHT", -12, 12)
    win.fav = Act("Favorite", 104, "Favorites come first. Click the star of a boss, or an item, to make it one too.", function() Flip("place", at.key) end)
    win.fav:SetPoint("RIGHT", win.way, "LEFT", -6, 0)
    win.group = Act("Find a group", 104, "Opens the page of Group Finder.", function() CF.Open("lfg") end)
    win.group:SetPoint("RIGHT", win.fav, "LEFT", -6, 0)
    local low = 124
    win.bosses = W.Scroll(d)
    win.bosses:SetPoint("TOPLEFT", 0, -low)
    win.bosses:SetPoint("BOTTOMLEFT")
    win.bosses:SetWidth(SIDE)
    win.tabs = W.Tabs(d, TABS, function(key) win.tab = key; Draw() end)
    win.tabs:SetPoint("TOPLEFT", SIDE + 16, -low)
    win.tabs:Place(500)
    local function List(parent, key, columns, labels, left, top)
        local head = W.ListHeader(parent, columns, labels)
        head:SetPoint("TOPLEFT", left, -top)
        head:SetPoint("TOPRIGHT", -4, -top)
        local list = W.List(parent, columns, 23, 16)
        list:SetPoint("TOPLEFT", left, -top - 20)
        list:SetPoint("BOTTOMRIGHT", -4, 0)
        if key then win.parts[key] = { head, list } end
        return list
    end
    win.loot = List(d, "loot", LOOT, { "Boss and item", "Slot", "Drops", "For you" }, SIDE + 16, low + 34)
    win.quests = List(d, "quests", QUESTS, { "Quest", "Level", "You", "From" }, SIDE + 16, low + 34)
    win.about = List(d, "about", ABOUT, { "", "" }, SIDE + 16, low + 34)

    -- Your runs (Runs.lua)
    win.runs = CreateFrame("Frame", nil, win)
    win.runs:SetPoint("TOPLEFT", 4, -TOP - 8)
    win.runs:SetPoint("BOTTOMRIGHT")

    -- An item anywhere
    win.finder = Part()
    win.found = List(win.finder, nil, { LOOT[1], { 260, "LEFT" }, LOOT[3], LOOT[4] }, { "Item", "Who and where", "Drops", "For you" }, 0, 36)
    if not SLOTS then
        SLOTS, STATS = { { 0, "Any" } }, { { "", "Any" } }
        for _, slot in ipairs({ 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 13, 16, 17, 18 }) do SLOTS[#SLOTS + 1] = { slot, X.SlotName(slot) } end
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
    win.usable = Filter("usable", "Only what I can use", "Loot and quests, now or at a higher level.")
    win.usable:SetPoint("BOTTOMLEFT", 18, 11)
    win.missing = Filter("missing", "Only what I don't have")
    win.missing:SetPoint("LEFT", win.usable, "RIGHT", 28, 0)
    win.note = W.Text(win, 10, 0.5, 0.53, 0.57)
    win.note:SetPoint("BOTTOMRIGHT", -18, 15)
    win.note:SetText("* only known from WoW Classic")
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
    if what ~= nil then
        local boss, i
        if type(what) == "number" then
            for _, s in ipairs(X.Sources(what)) do
                if s.place and not i then
                    for _, one in ipairs(J.Instances()) do if one.place == s.place then i = one end end
                    boss = s.kind == "boss" and J.Boss(s.name) or nil
                end
            end
            if not i then Say("nobody has told us of a dungeon or raid it drops in.") return false end
        else
            i = J.Instance(what) or J.FindInstance(what)
            if not i then boss, i = J.Boss(what) end
            if not i then       -- a part of a boss's name
                local text = tostring(what):lower()
                for _, one in ipairs(J.Instances()) do
                    for _, b in ipairs(one.bosses) do if not i and b.name:lower():find(text, 1, true) then boss, i = b, one end end
                end
            end
            if not i then Say(("no dungeon, raid or boss called \"%s\"."):format(tostring(what))) return false end
        end
        at, win.view, win.boss, win.jump, win.tab = i, "place", boss and boss.name or nil, true, "loot"
        win.loot.offset = 0
    elseif not win:IsShown() then       -- inside one: that one
        local map = Plain((IsInInstance())) and Num((select(8, GetInstanceInfo())))
        local here = map and J.InstancesAt(map)[1]
        if win.view == "runs" and not here then win.view = "dungeons" end
        if here then at, win.view = at and at.map == map and at or here, "place" end
    end
    if win:IsShown() then Draw() else win:Show() end
    if win.Raise then win:Raise() end
    return true
end

J.Command("dungeons", function(rest)
    rest = strtrim(rest or "")
    if rest ~= "" then J.OpenJournal(tonumber(rest) or rest)
    elseif win and win:IsShown() then win:Hide()
    else J.OpenJournal() end
end, "/cf dungeons [name of a dungeon, raid or boss]")

local key = CreateFrame("Button", "ConvrgeForeverDungeons", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", function() if win and win:IsShown() then win:Hide() else J.OpenJournal() end end)
_G["BINDING_NAME_CLICK ConvrgeForeverDungeons:LeftButton"] = "Open dungeons & raids"

-- Other gear, weights or picks: what an item is to you is asked anew.
X.OnLists(function() wipe(gains); DrawSoon() end)
J.OnKills(DrawSoon)

local function Soon() DrawSoon() end
local function Mine() wipe(gains); DrawSoon() end
feature = CF:NewFeature("journal", {
    key = "dungeonJournal", label = "Dungeon window", page = "dungeons", group = "The window",
    tip = "Every dungeon and raid with levels, bosses, what each drops and what that would do for you, quests, reputations, keys, the way to the entrance and who is saved to it: "
        .. "/cf dungeons, or a key binding. Loot is what WoW Forever's own data says where it does, and WoW Classic's (marked *) where it doesn't. "
        .. "What it's worth to you comes from your stat weights (Upgrades & Best In Slot).",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() J.OpenJournal() end, when = function(f) return f.active end },
        { key = "mine", label = "Dungeons for my level first", default = true },
        { key = "usable", label = "Only loot I can use", default = false },
        { key = "missing", label = "Only loot I don't have", default = false },
        { label = "Forget my favorites", kind = "button", width = 150, click = function() if M.db then M.db.favorites = nil end; DrawSoon() end },
        { kind = "note", label = "The game's own adventure guide isn't part of WoW Forever, so there's nothing of it to open, and no maps of dungeons to show." },
    },
    Enable = function() J.LookAtBosses("journal", true) end,
    events = { UPDATE_INSTANCE_INFO = Soon, BAG_UPDATE_DELAYED = Mine, PLAYER_LEVEL_UP = Mine, GET_ITEM_INFO_RECEIVED = Soon, PLAYER_REGEN_ENABLED = Soon },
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
        GameTooltip:AddLine(feature.active and "Click for its bosses and loot" or "Click for the way there", 0.4, 0.8, 0.4)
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
    key = "worldMapList", label = "Dungeons beside the world map", page = "dungeons", group = "The window",
    tip = "The dungeons and raids of the zone you're looking at, in a corner of the world map, the new ones too. A click opens the one you want.",
    options = { { key = "corner", label = "Corner", kind = "choice", choices = CORNERS, default = "TOPRIGHT" } },
    events = { PLAYER_LEVEL_UP = MapAgain, PLAYER_ENTERING_WORLD = MapAgain },
    Enable = function(f)
        if not watching and CF.Map and CF.Map.Watch then watching = true; CF.Map.Watch(f, MapList) end
        MapAgain()
    end,
    Changed = MapAgain, Disable = MapAgain,
})
