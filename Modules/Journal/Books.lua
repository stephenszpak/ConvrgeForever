-- Journal & discovery: the library's lost books. WoW Forever has them: books lying about the world, each with a quest
-- of its own at the librarian of Stormwind or Undercity, and rewards for enough of them.
--
--   J.Books()        { { item, name, quest, level, places = { { map, x, y, hint }, ... }, state }, ... }
--                    state = "done" (handed in), "have" (with you), "missing"
--   J.BookCount()    handed in, with you, all
--   J.OpenBooks()    the window
--
-- Handed in is the quest being done, so it's known for each character without anything being saved. Items, quests and
-- rewards are WoW Forever's own; the places are from a public guide (tools/journal_extras.py says which).

local _, CF = ...
local J, T, W = CF.Journal, CF.Map, CF.W
local M = CF.modules.journal
local Plain, Number, DATA = CF.Plain, T.Number, CF.JOURNAL_EXTRAS
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW
local ICON = "Interface\\Icons\\INV_Misc_Book_09"

local function Say(text) CF.Print(text, "Library books") end

---------------------------------------------------------------------------
-- The books
---------------------------------------------------------------------------
local books
local function Finished(id) return Plain(C_QuestLog.IsQuestFlaggedCompleted(id)) == true end

function J.Books()
    if not books then
        books = {}
        local byItem = {}
        for line in DATA.BOOKS:gmatch("[^\n]+") do
            local item, name, quest, level, map, x, y, hint = strsplit("~", line)
            local b = byItem[item]
            if not b then
                b = { item = tonumber(item), name = name, quest = tonumber(quest), level = tonumber(level), places = {} }
                byItem[item] = b
                books[#books + 1] = b
            end
            if map ~= "0" then b.places[#b.places + 1] = { tonumber(map), tonumber(x) / 100, tonumber(y) / 100, hint } end
        end
    end
    for _, b in ipairs(books) do
        b.state = Finished(b.quest) and "done" or (Number(C_Item.GetItemCount(b.item, true)) or 0) > 0 and "have" or "missing"
    end
    return books
end

function J.BookCount()
    local done, have = 0, 0
    for _, b in ipairs(J.Books()) do
        if b.state == "done" then done = done + 1 elseif b.state == "have" then have = have + 1 end
    end
    return done, have, #books
end

-- Of a book's places the nearest to you, and how far.
local function Nearest(b)
    local best, yards
    for _, p in ipairs(b.places) do
        local far = T.Yards(p[1], p[2], p[3])
        if far and (not yards or far < yards) then best, yards = p, far end
    end
    return best or b.places[1], yards
end

local function Go(b)
    local p = Nearest(b)
    if not p then return Say("nobody has told us where that one is.") end
    if T.Go(p[1], p[2], p[3], b.name) == false then return Say("the game takes no waypoint there.") end
    Say(("%s, %s. %s"):format(b.name, T.MapName(p[1]) or "?", p[4]))
end

local function GoNext()
    local best, yards
    local level = Number(UnitLevel("player")) or 60
    for _, b in ipairs(J.Books()) do
        if b.state == "missing" and b.level <= level + 5 then
            local _, far = Nearest(b)
            if far and (not yards or far < yards) then best, yards = b, far end
        end
    end
    if best then return Go(best) end
    Say(T.WorldPos() and "you're missing none for your level on this continent." or "the game doesn't say where you are here.")
end

local function GoLibrarian()
    local side = (Plain(UnitFactionGroup("player")) or ""):sub(1, 1)
    local p = DATA.LIBRARIANS[side]
    if p and T.Go(p[2], p[3] / 100, p[4] / 100, p[1]) ~= false then Say(("%s, %s."):format(p[1], T.MapName(p[2]) or "?")) end
end

-- "10 of 20 for the next reward", or that one can be had now.
local function Reward(done)
    local level = Number(UnitLevel("player")) or 0
    for _, r in ipairs(DATA.REWARDS) do
        if not Finished(r[1]) then
            if r[2] == 0 then return "There's one more reward, for more books than anyone agrees on." end
            if done < r[2] then return ("%d of %d for the next reward"):format(done, r[2]) end
            if level < r[3] then return ("A reward for %d books waits for you at level %d."):format(r[2], r[3]) end
            return C(GREEN, ("The reward for %d books is ready: ask the librarian."):format(r[2]))
        end
    end
    return "You have every reward we know of."
end

---------------------------------------------------------------------------
-- On the maps, and when you walk past one
---------------------------------------------------------------------------
local feature, layer, mini, miniMap, window
local told = {}

local function Tip(tt, b, p)
    tt:SetText(b.name, 1, 1, 1)
    tt:AddLine(p[4], 0.8, 0.8, 0.8, true)
    tt:AddLine(("For around level %d."):format(b.level), 0.6, 0.6, 0.6)
    if b.state == "have" then tt:AddLine("You have it: bring it to the librarian.", 0.4, 0.9, 0.4) end
end

local function EachHere(map, fn)
    for _, b in ipairs(J.Books()) do
        if b.state == "missing" then for _, p in ipairs(b.places) do if p[1] == map then fn(b, p) end end end
    end
end

local function Draw(l, map)
    EachHere(map, function(b, p)
        local pin = l:Pin(p[2], p[3], feature:Opt("size"))
        pin.icon:SetTexture(ICON)
        pin.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        pin.OnTip = function(_, tt) Tip(tt, b, p) end
        pin.OnPress = function(_, button) if button == "LeftButton" then Go(b) end end
    end)
end

local function Around(again)
    local map = feature:Opt("mini") and not IsInInstance() and T.Where() or nil
    if map == miniMap and not again then return end
    miniMap = map
    local list = {}
    if map then
        EachHere(map, function(b, p)
            local c, n, w = T.ToWorld(map, p[2], p[3])
            if c then
                list[#list + 1] = { c, n, w, icon = ICON, size = 14, tip = function(_, tt) Tip(tt, b, p) end,
                    press = function(_, button) if button == "LeftButton" then Go(b) end end }
            end
        end)
    end
    mini:Set(list)
end

local function Again()
    if not feature.active then return end
    layer:Refresh()
    Around(true)
    if window and window:IsShown() then window:Refresh() end
end

local function Near(f)
    if not f:Opt("near") or IsInInstance() then return end
    local map = T.Where()
    if not map then return end
    EachHere(map, function(b, p)
        if told[b.item] and GetTime() - told[b.item] < 900 then return end
        local yards = T.Yards(map, p[2], p[3])
        if yards and yards <= f:Opt("yards") then
            told[b.item] = GetTime()
            CF.Alerts.Show({ key = "journal.book", icon = ICON, color = { 1, 0.85, 0.5 }, seconds = 8,
                text = "A library book is near: " .. b.name, sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
            CF.Print(("%s: %s."):format(b.name, p[4]), "Library books")
        end
    end)
end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(1, function() f.soon = nil; Again() end)
end

feature = CF:NewFeature("journal", {
    key = "libraryBooks", label = "Library books", page = "collections",
    tip = "Books lie about the world for the librarians of Stormwind and Undercity: Friend of the Library gives a reward at 10, 20 and 25. "
        .. "Shows which you've handed in, puts the missing ones on the map, and says so when you're close to one. /cf books opens the list.",
    options = {
        { label = "Open the list", kind = "button", width = 120, click = function() J.OpenBooks() end },
        { label = "The nearest I'm missing", kind = "button", width = 180, click = GoNext },
        { key = "mini", label = "On the minimap too", default = true },
        { key = "size", label = "Size on the map", kind = "stepper", min = 10, max = 32, step = 1, big = 4, default = 16 },
        { key = "near", label = "Tell me when I'm close to one", default = true, tip = "By where you stand on the map: it may be a floor up, or in the cave below." },
        { key = "yards", label = "How close (yards)", kind = "stepper", min = 20, max = 200, step = 10, big = 50, default = 80, when = function(f) return f:Opt("near") end },
        { key = "sound", label = "With a sound", default = true, when = function(f) return f:Opt("near") end },
    },
    events = {
        BAG_UPDATE_DELAYED = Soon, QUEST_TURNED_IN = Soon,
        ZONE_CHANGED_NEW_AREA = function() Around() end,
        PLAYER_ENTERING_WORLD = function(f) Soon(f) end,
    },
    Enable = function(f)
        f.soon = nil
        layer = layer or T.Layer(f, Draw, { at = "AREA_POI" })
        mini = mini or T.Mini(f)
        Again()
        f:Every(3, Near)
    end,
    Changed = Again,
    Disable = function()
        if layer then layer:Refresh() end
        if mini then mini:Clear() end
        miniMap = nil
    end,
})

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local COLS = { { 20, "CENTER" }, { 220, "LEFT" }, { 44, "CENTER" }, { 130, "LEFT" }, { 220, "LEFT", flex = true }, { 60, "RIGHT" } }
local TICK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:13|t"
local ORDER = { have = 1, missing = 2, done = 3 }

local function MakeWindow()
    local w = J.SmallWindow("ConvrgeForeverBooks", "Library books", 780, 470)
    w.sum = W.Text(w, 12, 0.8, 0.8, 0.8)
    w.sum:SetPoint("TOPLEFT", 14, -42)
    w.next = W.Button(w, "The nearest I'm missing", 180, 22, GoNext)
    w.next:SetPoint("TOPRIGHT", -14, -38)
    w.lib = W.Button(w, "The librarian", 110, 22, GoLibrarian)
    w.lib:SetPoint("TOPRIGHT", -200, -38)
    w.head = W.ListHeader(w, COLS, { "", "Book", "Level", "Zone", "Where", "Distance" })
    w.head:SetPoint("TOPLEFT", 14, -72)
    w.head:SetPoint("TOPRIGHT", -14, -72)
    w.list = W.List(w, COLS, 20, 14)
    w.list:SetPoint("TOPLEFT", 14, -92)
    w.list:SetPoint("BOTTOMRIGHT", -14, 46)
    w.note = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.note, w, 14, 10, "BOTTOM", 14)
    w.note:SetText("Click a book for a waypoint. Levels are about when you can walk there. Places are from public guides, December 2026. "
        .. "Don't destroy a book before it's handed in: it's said you can't pick it up again.")
    function w:Refresh()
        local rows, level = {}, Number(UnitLevel("player")) or 60
        for _, b in ipairs(J.Books()) do
            local p, yards = Nearest(b)
            local dim = b.state == "done" and 0.5 or nil
            rows[#rows + 1] = { order = ORDER[b.state], yards = yards, name = b.name, onClick = function() Go(b) end, r = dim, g = dim, b = dim,
                cols = { b.state == "done" and TICK or b.state == "have" and C(YELLOW, "!") or "", b.name, b.level > level + 5 and C(W.RED, b.level) or tostring(b.level),
                    p and T.MapName(p[1]) or C(GREY, "not known"), b.state == "have" and "With you: bring it to the librarian" or p and p[4] or "",
                    b.state == "missing" and yards and math.floor(yards + 0.5) .. " yd" or "" },
                tip = function(tt)
                    tt:SetText(b.name, 1, 1, 1)
                    for _, q in ipairs(b.places) do tt:AddLine(("%s %.1f, %.1f: %s"):format(T.MapName(q[1]) or "?", q[2] * 100, q[3] * 100, q[4]), 0.8, 0.8, 0.8, true) end
                    if #b.places == 0 then tt:AddLine("WoW Forever has a quest for it, but nobody has told us where it lies.", 0.8, 0.8, 0.8, true) end
                    tt:AddLine(b.state == "done" and "Handed in." or b.state == "have" and "With you or in your bank." or "Not found yet.", 1, 0.82, 0)
                end }
        end
        table.sort(rows, function(a, b)
            if a.order ~= b.order then return a.order < b.order end
            if (a.yards ~= nil) ~= (b.yards ~= nil) then return a.yards ~= nil end
            if a.yards and a.yards ~= b.yards then return a.yards < b.yards end
            return a.name < b.name
        end)
        self.list:SetData(rows)
        local done, have, all = J.BookCount()
        self.sum:SetText(("%d of %d handed in%s  ·  %s"):format(done, all, have > 0 and ", " .. have .. " with you" or "", Reward(done)))
    end
    return w
end

function J.OpenBooks()
    if not M.running then return Say("switch Journal & discovery on first, in /cf > Modules.") end
    window = window or MakeWindow()
    window:Open()
end

J.Command("books", function() J.OpenBooks() end, "/cf books")
