-- Upgrades & Best In Slot: a panel of our own beside the inspect window: score, spec, what has no
-- enchant, set bonuses, and each slot next to yours; and the players you looked at lately.
--
--   X.Talents(unit)          { key = our spec or nil, name = the tree with the most points, points = "31/20/0" } of
--                            the player whose inspect window is open, nil when they can't be read
--   X.InspectSpec(unit)      only the key, for Slots.lua
--   X.Inspected()            the last ones, newest first; X.OpenInspected() shows them
--
-- It only reads what the player's own inspecting brought in, and asks for nobody itself.
-- Saved: db.inspected[guid] = { name, class, level, spec, tree, points, average, score, items = { [slot] =
-- "item:..." }, t }, the last 100 and no older than 60 days.

local _, CF = ...
local X, W, Plain = CF.Best, CF.W, CF.Plain
local M = CF.modules.best
local floor = math.floor
local C = W.C

local MOST, DAYS, WIDTH, FOLDED = 100, 60, 230, 110
local feature, panel
local now               -- the record of the player in the window
local nowGUID, late     -- whose; and whether it couldn't be read because of a fight

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function One(n) return (("%.1f"):format(n):gsub("%.0$", "")) end
local function GUID(unit) local g = unit and Plain(UnitGUID(unit)); return type(g) == "string" and g or nil end
local function Unit() return InspectFrame and InspectFrame:IsShown() and Plain(InspectFrame.unit) or nil end
local function ClassName(class) return class and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class and class:sub(1, 1) .. class:sub(2):lower() or "?" end
local function Colored(name, class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return c and c.colorStr and "|c" .. c.colorStr .. name .. "|r" or name
end

---------------------------------------------------------------------------
-- Spec, from the talents the game has of them
---------------------------------------------------------------------------
-- All three trees of a class are one to the game, told apart by the group each talent is in.
local function Points()
    local T = C_Traits
    if not (T and T.HasValidInspectData and Plain(T.HasValidInspectData()) and T.GetGroupDisplayInfoByTreeID) then return nil end
    local config = Constants and Constants.TraitConsts and Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
    local info = config and T.GetConfigInfo(config)
    local tree = info and info.treeIDs and info.treeIDs[1]
    if not tree then return nil end
    local list, groups = {}, {}
    for _, g in ipairs(T.GetGroupDisplayInfoByTreeID(tree) or {}) do
        groups[g.groupID] = { name = Plain(g.displayName), points = 0, left = math.huge }
    end
    for _, id in ipairs(T.GetTreeNodes(tree) or {}) do
        local n = T.GetNodeInfo(config, id)
        for _, g in ipairs(n and n.groupIDs or {}) do
            local at = groups[g]
            if at then
                at.points = at.points + (Num(n.currentRank) or 0)
                at.left = math.min(at.left, Num(n.posX) or math.huge)
                break
            end
        end
    end
    for _, g in pairs(groups) do if g.left < math.huge then list[#list + 1] = g end end
    table.sort(list, function(a, b) return a.left < b.left end)
    return list
end

local read = {}         -- [guid] = { at, talents }: the marks ask for it again and again
function X.Talents(unit)
    local guid = GUID(unit)
    if not guid or InCombatLockdown() then return nil end
    local r = read[guid]
    if r and GetTime() - r.at < 60 then return r.talents end
    local ok, list = CF.Try("inspect talents", Points)
    if not ok or not list or #list == 0 then return nil end
    local top, words = 1, {}
    for i, g in ipairs(list) do
        if g.points > list[top].points then top = i end
        words[i] = g.points
    end
    if list[top].points == 0 then return nil end
    local t = { name = list[top].name, points = table.concat(words, "/") }
    local class = Plain((select(2, UnitClass(unit))))
    for _, s in ipairs(X.Specs and class and X.Specs(class) or {}) do
        if s.tree == top then t.key = s.key break end
    end
    read[guid] = { at = GetTime(), talents = t }
    return t
end
function X.InspectSpec(unit)
    local t = unit == Unit() and X.Talents(unit)
    return t and t.key or nil
end

---------------------------------------------------------------------------
-- The last ones
---------------------------------------------------------------------------
local function Short(link) return (link:match("item:[%-%d:]+"):gsub(":+$", "")) end

local function Trim()
    local all, list = M.db.inspected or {}, {}
    for guid, r in pairs(all) do
        if type(r) ~= "table" or type(r.t) ~= "number" or time() - r.t > DAYS * 86400 then all[guid] = nil
        else list[#list + 1] = guid end
    end
    if #list <= MOST then return end
    table.sort(list, function(a, b) return all[a].t > all[b].t end)
    for i = MOST + 1, #list do all[list[i]] = nil end
end
function X.Inspected()
    Trim()
    local list = {}
    for guid, r in pairs(M.db.inspected or {}) do list[#list + 1] = { guid = guid, r = r } end
    table.sort(list, function(a, b) if a.r.t ~= b.r.t then return a.r.t > b.r.t end return a.guid < b.guid end)
    return list
end

---------------------------------------------------------------------------
-- Reading who's in the window
---------------------------------------------------------------------------
local function Record(unit)
    local items, waiting = X.Worn(unit)
    if not next(items) then return nil, waiting end
    local level = Num(UnitLevel(unit))
    local t = X.Talents(unit) or {}
    local r = { name = Plain(CF.HUD.Name(unit, true)), class = Plain((select(2, UnitClass(unit)))), level = level and level > 0 and level or nil,
        spec = t.key, tree = t.name, points = t.points, items = {}, t = time() }
    if type(r.name) ~= "string" then return nil, waiting end
    for slot, link in pairs(items) do r.items[slot] = Short(link) end
    local whole = true
    if X.GearScore then r.score, whole = X.GearScore(items) end
    r.average = Num(C_PaperDollInfo and C_PaperDollInfo.GetInspectItemLevel and C_PaperDollInfo.GetInspectItemLevel(unit))
    if not r.average or r.average <= 0 then r.average = X.Average(items) end
    return r, waiting or not whole
end

local Draw
-- Links come in one after another, so it's read again a few times until all are there.
local function Look(f, guid, again)
    local unit = Unit()
    if not unit or GUID(unit) ~= guid then return end
    if InCombatLockdown() then late = guid return Draw(f) end
    late = nil
    local r, more = Record(unit)
    if r then
        now, nowGUID = r, guid
        M.db.inspected = M.db.inspected or {}
        M.db.inspected[guid] = r
        Trim()
        if X.Remember then X.Remember(guid, r) end
        if X.RedrawMarks then X.RedrawMarks() end
    end
    Draw(f)
    if (more or not r) and again > 0 then f:After(0.6, function() Look(f, guid, again - 1) end) end
end

---------------------------------------------------------------------------
-- What's said about somebody
---------------------------------------------------------------------------
local function ItemName(item) return Plain((C_Item.GetItemInfo(item))) or "item " .. (X.LinkID(item) or "?") end

local function SlotRow(slot, theirs, yours)
    local a, b = theirs and X.Level(theirs), yours and X.Level(yours)
    local value
    if not theirs then value = C(W.GREY, "empty")
    elseif not a then value = "?"
    elseif not b then value = tostring(a)
    else
        local d = a - b
        value = a .. " " .. (d > 0 and C(W.RED, "+" .. d) or d < 0 and C(W.GREEN, d) or C(W.GREY, "="))
    end
    return { text = X.SlotName(slot), value = value, tip = function(tt)
        if theirs then tt:SetHyperlink(theirs) else tt:AddLine("Empty", 0.7, 0.7, 0.7) end
        tt:AddLine(" ")
        if yours then tt:AddDoubleLine("Yours: " .. ItemName(yours), b or "?", 0.4, 0.8, 1, 1, 1, 1) else tt:AddLine("You "
            .. "have nothing equipped here", 0.4, 0.8, 1) end
        local c = theirs and not InCombatLockdown() and X.Compare and X.Spec and X.Spec() and X.Compare(theirs, X.Spec())
        if c and c.percent then
            local good = c.percent > 0
            tt:AddLine(("For you: %+.1f%%%s"):format(c.percent, c.unknown and ", plus an effect we can't score" or ""), good and 0.4 or 0.7, good and 0.87 or 0.7, good and 0.4 or 0.7)
        end
    end }
end

local function AsText(r)
    local out = { ("%s, level %s %s"):format(r.name, r.level or "?", ClassName(r.class)) }
    if r.tree then out[1] = out[1] .. (", %s (%s)"):format(r.tree, r.points or "?") end
    out[2] = (r.score and "Gear score " .. r.score .. ", " or "") .. "item level " .. One(r.average or 0)
    out[3] = ""
    for _, slot in ipairs(X.GEAR) do
        local item = r.items[slot]
        local line = X.SlotName(slot) .. ": " .. (item and ("%s (%s)"):format(ItemName(item), X.Level(item) or "?") or "empty")
        local enchant = item and X.EnchantText(item)
        if enchant then line = line .. ", " .. enchant end
        out[#out + 1] = line
    end
    local bare = X.Unenchanted(r.items, r.level)
    if #bare > 0 then
        for i, slot in ipairs(bare) do bare[i] = X.SlotName(slot) end
        out[#out + 1] = ""
        out[#out + 1] = "No enchant: " .. table.concat(bare, ", ")
    end
    for _, s in ipairs(X.WornSets(r.items)) do out[#out + 1] = ("%s: %d of %d"):format(s.name, s.have, s.size) end
    return table.concat(out, "\n")
end

-- The rows after the title: for the window's panel and for one from the list.
local function About(rows, r)
    local mine = X.Worn("player")
    rows[#rows + 1] = { text = Colored(r.name, r.class), value = r.level or "" }
    if r.score then
        local own = X.GearScore and X.GearScore("player")
        rows[#rows + 1] = { text = "Gear score", value = r.score, tip = own and function(tt) tt:AddLine("Yours: " .. own, 1, 1, 1) end }
    end
    rows[#rows + 1] = { text = "Item level", value = One(floor((r.average or 0) * 10) / 10), tip = function(tt) tt:AddLine("Yours: " .. One(floor(X.MyLevel(mine) * 10) / 10), 1, 1, 1) end }
    if r.tree then rows[#rows + 1] = { text = r.tree, value = r.points }
    else rows[#rows + 1] = { text = "Talents", value = C(W.GREY, "unavailable") } end
    X.SetRows(rows, X.WornSets(r.items))
    X.BareRows(rows, X.Unenchanted(r.items, r.level), r.items)
    if feature:Opt("compare") then
        rows[#rows + 1] = { header = true, text = "Compared to You", value = C(W.GREY, "item level") }
        for _, slot in ipairs(X.GEAR) do
            if r.items[slot] or mine[slot] then rows[#rows + 1] = SlotRow(slot, r.items[slot], mine[slot]) end
        end
    end
    rows[#rows + 1] = { header = true, text = "Copy as text", click = function()
        W.TextBox(r.name, "Press Ctrl-C to copy.", AsText(r))
    end }
end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
function Draw(f)
    local unit = f.active and Unit()
    if not (unit and InspectFrame:IsVisible()) then if panel then panel:Hide() end return end
    if not panel then
        panel = CF.Crafts.Sheet(InspectFrame, WIDTH)
        W.ApplySkin(panel)
    end
    local folded = X.Fold("inspect")
    panel:SetWidth(folded and FOLDED or WIDTH)
    local rows = { { header = true, text = "Their Gear", value = C(W.GREY, folded and "+" or "fold"),
        click = function() X.Fold("inspect", not folded); Draw(f) end } }
    if not folded then
        local guid = GUID(unit)
        if now and guid and guid == nowGUID then About(rows, now)
        else
            rows[2] = { text = C(W.GREY, not guid and "Unavailable right now" or late and "Updates after combat" or "Loading...") }
        end
        rows[#rows + 1] = { text = "Previously Inspected", value = C(W.GREY, "list"), click = function() X.OpenInspected() end }
    end
    panel:Fill(rows)
    panel:Show()
    X.Dock(panel, InspectFrame, f:Opt("side"))
end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local win
local COLUMNS = { { 170, flex = true }, { 90 }, { 110 }, { 50, "RIGHT" }, { 50, "RIGHT" }, { 80, "RIGHT" } }
local function Ago(t)
    local s = math.max(0, time() - t)
    if s < 3600 then return floor(s / 60) .. " min" elseif s < 86400 then return floor(s / 3600) .. " h" end
    local d = floor(s / 86400)
    return d .. (d == 1 and " day" or " days")
end

local function MakeWindow()
    win = CreateFrame("Frame", "ConvrgeForeverInspected", UIParent, "BackdropTemplate")
    win:SetSize(620, 420)
    win:SetPoint("CENTER", -120, 0)
    win:SetFrameStrata("HIGH")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    W.Flat(win, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    win:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverInspected")
    local title = W.Text(win, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Inspected Players")
    local close = W.Button(win, "x", 22, 20, function() win:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -8)
    local head = W.ListHeader(win, COLUMNS, { "Name", "Class", "Talents", "Score", "Level", "Ago" })
    head:SetPoint("TOPLEFT", 14, -40)
    head:SetPoint("TOPRIGHT", -14, -40)
    win.list = W.List(win, COLUMNS, 20, 15)
    win.list:SetPoint("TOPLEFT", 14, -60)
    win.list:SetPoint("BOTTOMRIGHT", -14, 44)
    win.forget = W.Button(win, "Clear all", 130, 22, function()
        W.Confirm("Clear every inspected player?", "Clear", function() M.db.inspected = nil; win.guid = nil; win:Refresh() end)
    end)
    win.forget:SetPoint("BOTTOMLEFT", 14, 12)
    win.sheet = CF.Crafts.Sheet(win, WIDTH)
    win.sheet:SetPoint("TOPLEFT", win, "TOPRIGHT", 4, 0)
    function win:Refresh()
        local rows, picked = {}, nil
        for _, e in ipairs(X.Inspected()) do
            local r = e.r
            if e.guid == self.guid then picked = r end
            rows[#rows + 1] = { cols = { Colored(r.name or "?", r.class), ClassName(r.class), r.tree and r.tree .. " " .. (r.points or "") or "",
                r.score or "", r.average and floor(r.average) or "", Ago(r.t) }, mark = e.guid == self.guid,
                onClick = function() self.guid = e.guid; self:Refresh() end }
        end
        self.list:SetData(rows, "No one yet. Players you inspect while this is on are saved here.")
        self.forget:SetShown(#rows > 0)
        self.sheet:SetShown(picked ~= nil)
        if picked then
            local about = { { header = true, text = "As of " .. date("%d %b %H:%M", picked.t) } }
            About(about, picked)
            self.sheet:Fill(about)
        end
    end
end
function X.OpenInspected()
    if not win then MakeWindow() end
    win:Show()
    win:Refresh()
    W.ApplySkin(win)
end
X.Command("inspected", function() X.OpenInspected() end, "/cf inspected - players you've inspected recently")

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
-- A frame of ours in the game's window tells us when it opens and goes away.
local function Attach(f)
    if InspectFrame and not f.host then
        f.host = CreateFrame("Frame", nil, InspectFrame)
        f.host:SetScript("OnShow", function() if f.active then Draw(f) end end)
    end
    local guid = GUID(Unit())
    if guid then Look(f, guid, 2) else Draw(f) end
end
local function Soon(f)
    if f.soon or not (panel and panel:IsVisible()) then return end
    f.soon = true
    f:After(0.2, function() f.soon = nil; Draw(f) end)
end

CF.On("INSPECT_READY", function(guid)
    guid = Plain(guid)
    if type(guid) == "string" then read[guid] = nil end     -- they may have changed talents
end)

feature = CF:NewFeature("best", {
    key = "inspectPanel", label = "Inspect window panel", page = "character", group = "Character & Inspect Windows",
    tip = "Shows an inspected player's score, spec, enchants and set bonuses beside your gear. Saves the last 100 players "
        .. "for 60 days.",
    options = {
        { key = "side", label = "Position", kind = "choice", default = "auto", choices = { { "auto", "Wherever there's room" }, { "right", "Right" }, { "left", "Left" } } },
        { key = "compare", label = "Compare each slot to yours", default = true },
        { key = "list", label = "Inspected players", kind = "button", width = 180, click = function() X.OpenInspected() end },
    },
    events = {
        ADDON_LOADED = function(f, name) if name == "Blizzard_InspectUI" then f:After(0, Attach) end end,
        INSPECT_READY = function(f, guid)
            guid = Plain(guid)
            if type(guid) ~= "string" then return end
            f:After(0.2, function() if not f.host then Attach(f) end Look(f, guid, 4) end)
        end,
        PLAYER_REGEN_ENABLED = function(f) if late then Look(f, late, 2) end end,
        PLAYER_EQUIPMENT_CHANGED = Soon, GET_ITEM_INFO_RECEIVED = Soon, PLAYER_ENTERING_WORLD = Attach,
    },
    Enable = function(f) f.soon = nil; Trim(); Attach(f) end,
    Changed = Draw, Disable = function() now, nowGUID, late = nil, nil, nil; if panel then panel:Hide() end end,
})
