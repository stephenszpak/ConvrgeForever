-- Map & Travel: who and what stands where. Pins on the maps, dungeon entrances and a search.
--
--   T.Places.Each(map, fn)      fn(row) for everything known on a map
--   T.Places.Nearest(kind)      the nearest one your side can use, and the yards to it; nil when
--                               there's none on this continent or the game doesn't say where you are
--   T.Places.Find(text)         a list of { row =, yards = or nil }, yours first, then the nearest
--   T.Places.Point(row)         point the waypoint at one
--   T.Places.KINDS[kind]        its label and icon
--
-- A row is { map, x, y (0 to 1), kind, side = "A" | "H" | "B" (both), name, title, what,
-- repairs, old }: `what` is the class or profession taught, `old` a position that is only
-- known from Classic. The data is PlacesData.lua's, taken apart one map at a time.
-- Names and titles are in English whatever the client speaks.

local _, CF = ...
local W, T, DATA = CF.W, CF.Map, CF.PLACES
local M = CF.modules.map
local Plain = CF.Plain
local floor, sqrt, min = math.floor, math.sqrt, math.min

local P = {}
T.Places = P
local function Say(msg) CF.Print(msg, "Places") end

local TRACK, ICON = "Interface\\Minimap\\Tracking\\", "Interface\\Icons\\"
-- `words` are what else people call them, for the search.
local KINDS = {
    mail    = { label = "Mailbox", icon = TRACK .. "Mailbox", words = "mailbox mail post" },
    inn     = { label = "Innkeeper", icon = TRACK .. "Innkeeper", words = "innkeeper inn hearthstone rest" },
    bank    = { label = "Bank", icon = TRACK .. "Banker", words = "banker bank" },
    auction = { label = "Auction house", icon = TRACK .. "Auctioneer", words = "auctioneer auction house ah" },
    repair  = { label = "Repairs", icon = TRACK .. "Repair", words = "repair repairs vendor armorer smith" },
    vendor  = { label = "Vendor", icon = TRACK .. "Reagents", words = "vendor merchant seller shop" },
    flight  = { label = "Flight master", icon = TRACK .. "FlightMaster", words = "flight master flightmaster flight path fp" },
    stable  = { label = "Stable master", icon = TRACK .. "StableMaster", words = "stable master stables" },
    class   = { label = "Class trainer", icon = TRACK .. "Class", words = "class trainer" },
    craft   = { label = "Profession trainer", icon = TRACK .. "Profession", words = "profession trainer" },
    weapon  = { label = "Weapon master", icon = ICON .. "INV_Sword_04", words = "weapon master weapon trainer weapon skill" },
    pet     = { label = "Pet or demon trainer", icon = ICON .. "Ability_Hunter_BeastTaming", words = "trainer" },
    portal  = { label = "Portal trainer", icon = ICON .. "Spell_Arcane_PortalIronForge", words = "portal trainer mage teleport" },
    riding  = { label = "Riding trainer", icon = ICON .. "Ability_Mount_RidingHorse", words = "riding trainer mount skill" },
    spirit  = { label = "Spirit healer", icon = "Interface\\RaidFrame\\Raid-Icon-Rez", words = "spirit healer graveyard" },
    battle  = { label = "Battlemaster", icon = TRACK .. "BattleMaster", words = "battlemaster battleground bg" },
    guild   = { label = "Guild master or tabards", icon = ICON .. "INV_Shirt_GuildTabard_01", words = "guild master tabard charter" },
    dungeon = { label = "Dungeon or raid entrance", icon = ICON .. "INV_Misc_Map_01", words = "dungeon raid instance entrance" },
    place   = { label = "Town or landmark", icon = ICON .. "INV_Misc_Map_01", words = "town landmark" },
}
P.KINDS = KINDS

---------------------------------------------------------------------------
-- The data
---------------------------------------------------------------------------
local titles
local byMap = {}        -- [map] = rows, once somebody asked

local function Rows(map)
    local rows = byMap[map]
    if rows then return rows end
    rows = {}
    if not titles then titles = { strsplit(";", DATA.TITLES) } end
    for line in (DATA.ROWS[map] or ""):gmatch("[^;]+") do
        local kind, side, x, y, title, name, what = strsplit("~", line)
        title = titles[tonumber(title or "") or 0]
        local bare = kind:gsub("%+", "")
        rows[#rows + 1] = {
            map = map, x = tonumber(x) / 1000, y = tonumber(y) / 1000,
            kind = bare, repairs = bare == "repair" or bare ~= kind,
            side = side:sub(1, 1), old = side:sub(2) == "*",
            title = title, name = name ~= "" and name or nil, what = what ~= "" and what or nil,
        }
    end
    byMap[map] = rows
    return rows
end

function P.Each(map, fn)
    for _, row in ipairs(Rows(map)) do fn(row) end
end

local function All(fn)
    for map in pairs(DATA.ROWS) do P.Each(map, fn) end
end

local function MySide()
    local faction = Plain(UnitFactionGroup("player"))
    return faction == "Alliance" and "A" or faction == "Horde" and "H" or nil
end
local function Friendly(row, side) return row.side == "B" or row.side == side end

local FOR = { ["Pet Trainer"] = "HUNTER", ["Demon Trainer"] = "WARLOCK" }
-- Does it teach something only another class can learn?
local function ForMe(row, class)
    local only = row.kind == "class" and row.what or row.kind == "portal" and "MAGE" or row.kind == "pet" and FOR[row.title]
    return not only or only == class
end
local function MyClass() return (select(2, UnitClass("player"))) end

local function Name(row) return row.name or KINDS[row.kind].label end
local function Role(row)
    if row.kind == "spirit" or row.kind == "mail" then return "" end
    local role = row.title or KINDS[row.kind].label
    -- "Expert Alchemist" says it all, "Physician" doesn't.
    if row.kind == "craft" and row.what and not role:find(row.what:sub(1, 5), 1, true) then role = role .. " (" .. row.what .. ")" end
    return role
end

-- Straight-line yards from here to a row; `c, n, w` is where the player is.
local function Far(row, c, n, w)
    if not c then return end
    if row.c == nil then
        local rc, rn, rw = T.ToWorld(row.map, row.x, row.y)
        row.c, row.n, row.w = rc or false, rn, rw
    end
    if row.c ~= c then return end
    local dn, dw = row.n - n, row.w - w
    return sqrt(dn * dn + dw * dw)
end

function P.Nearest(kind)
    local side, class = MySide(), MyClass()
    local c, n, w = T.WorldPos()
    if not c then return end
    local best, yards
    All(function(row)
        if (row.kind == kind or kind == "repair" and row.repairs) and Friendly(row, side) and ForMe(row, class) then
            local far = Far(row, c, n, w)
            if far and (not yards or far < yards) then best, yards = row, far end
        end
    end)
    return best, yards
end

function P.Point(row)
    if T.Go(row.map, row.x, row.y, Name(row)) == false then
        Say("the game takes no waypoint on the map of " .. (T.MapName(row.map) or "that place") .. ".")
        return false
    end
    return true
end

-- Asked of the game rather than of its map window, so none of our code runs in there.
local function OpenMap(map)
    if not (C_Map.OpenWorldMap and not InCombatLockdown()) then return false end
    C_Map.OpenWorldMap(map)
    return true
end

---------------------------------------------------------------------------
-- Finding something by name or by what it does
---------------------------------------------------------------------------
local SMALL = { the = true, a = true, an = true, ["in"] = true, of = true, at = true, to = true, ["for"] = true, near = true, me = true }

local function Has(text, word)
    if text:find(" " .. word, 1, true) then return true end
    -- "banks", "trainers"
    return #word > 3 and word:sub(-1) == "s" and text:find(" " .. word:sub(1, -2), 1, true) ~= nil
end
-- One space before each word, so a search only finds the beginnings of words.
local function Flat(text) return " " .. text:lower():gsub("[^%w']+", " ") end
local function Hay(row)
    if not row.hay then
        row.hay = Flat(table.concat({ row.name or "", row.title or "", row.what or "", KINDS[row.kind].words, row.repairs and "repairs" or "" }, " "))
    end
    return row.hay
end

function P.Find(text)
    local words = {}
    for word in Flat(text):gmatch("%S+") do
        if not SMALL[word] then words[#words + 1] = word end
    end
    local out = {}
    if #words == 0 then return out end
    local side, class = MySide(), MyClass()
    local c, n, w = T.WorldPos()
    for map in pairs(DATA.ROWS) do
        local zone = Flat(T.MapName(map) or "")
        for _, row in ipairs(Rows(map)) do
            -- A zone's name narrows a search ("bank stormwind") but finds nothing by itself.
            local hay, own, all = Hay(row), false, true
            for _, word in ipairs(words) do
                if Has(hay, word) then own = true elseif not Has(zone, word) then all = false break end
            end
            if own and all then
                local mine = Friendly(row, side)
                out[#out + 1] = { row = row, yards = Far(row, c, n, w), mine = mine, rank = (mine and 0 or 2) + (ForMe(row, class) and 0 or 1),
                    zone = T.MapName(map) or "", name = Name(row) }
            end
        end
    end
    table.sort(out, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if (a.yards ~= nil) ~= (b.yards ~= nil) then return a.yards ~= nil end
        if a.yards and a.yards ~= b.yards then return a.yards < b.yards end
        if a.zone ~= b.zone then return a.zone < b.zone end
        if a.name ~= b.name then return a.name < b.name end
        return a.row.x < b.row.x
    end)
    return out
end

-- The map of a zone called exactly that.
local function ZoneNamed(text)
    text = strtrim(text):lower()
    for map in pairs(DATA.ROWS) do
        local name = T.MapName(map)
        if name and name:lower() == text then return map, name end
    end
end

---------------------------------------------------------------------------
-- Pins
---------------------------------------------------------------------------
local function Tip(row, tip)
    tip:AddLine(Name(row), 1, 1, 1)
    local role = Role(row)
    if role ~= "" and role ~= Name(row) then tip:AddLine(role, 0.8, 0.8, 0.8) end
    if row.repairs and row.kind ~= "repair" then tip:AddLine("Repairs too", 0.8, 0.8, 0.8) end
    if row.old then tip:AddLine("Where it was in Classic, not checked for WoW Forever", 0.6, 0.6, 0.6) end
    tip:AddLine("Click for a waypoint", 0.4, 0.8, 0.4)
end
local function PinTip(pin, tip) Tip(pin.data, tip) end
local function PinPress(pin, button) if button == "LeftButton" then P.Point(pin.data) end end
local function MiniTip(entry, tip) Tip(entry.row, tip) end
local function MiniPress(entry, button) if button == "LeftButton" then P.Point(entry.row) end end

local function Draw(layer, row, size)
    local pin = layer:Pin(row.x, row.y, size)
    pin.icon:SetTexture(KINDS[row.kind].icon)
    pin.data, pin.OnTip, pin.OnPress = row, PinTip, PinPress
end

-- The order of the options, and what starts ticked. pet and portal go with class.
local SHOW = {
    { "mail", "Mailboxes", true }, { "inn", "Innkeepers", true }, { "bank", "Banks", true }, { "auction", "Auction houses", true },
    { "repair", "Repairs", true }, { "class", "Class trainers", true }, { "craft", "Profession trainers", true },
    { "weapon", "Weapon masters", true }, { "stable", "Stable masters", false }, { "flight", "Flight masters", false },
    { "riding", "Riding trainers", false }, { "battle", "Battlemasters", false }, { "guild", "Guild masters and tabards", false },
    { "spirit", "Spirit healers", false }, { "vendor", "Other vendors", false },
}
local AS = { pet = "class", portal = "class" }

local function Wanted(f, row, side, class)
    local as = AS[row.kind] or row.kind
    if not (f:Opt(as) or row.repairs and f:Opt("repair")) then return false end
    return Friendly(row, side) and (as ~= "class" or not f:Opt("myClass") or ForMe(row, class))
end

local layer, mini, miniMap

-- The minimap gets this zone's (or city's) pins; T.Mini shows the ones close enough.
local function Around(f, again)
    if not mini then return end
    local map = f:Opt("mini") and T.Where() or nil
    if map == miniMap and not again then return end
    miniMap = map
    local list, side, class = {}, MySide(), MyClass()
    if map then
        for _, row in ipairs(Rows(map)) do
            local c, n, w = T.ToWorld(map, row.x, row.y)
            if c and Wanted(f, row, side, class) then
                list[#list + 1] = { c, n, w, row = row, icon = KINDS[row.kind].icon, size = f:Opt("miniSize"), tip = MiniTip, press = MiniPress }
            end
        end
    end
    mini:Set(list)
end

local options = {}
for _, s in ipairs(SHOW) do options[#options + 1] = { key = s[1], label = s[2], default = s[3] } end
tinsert(options, 7, { key = "myClass", label = "Only trainers for my class", default = true,
    tip = "Pet, demon and portal trainers count as class trainers.", when = function(f) return f:Opt("class") end })
for _, o in ipairs({
    { key = "size", label = "Size", kind = "stepper", min = 10, max = 32, step = 1, big = 4, default = 16 },
    { key = "mini", label = "On the minimap too, when you're near", default = false },
    { key = "miniSize", label = "Size on the minimap", kind = "stepper", min = 8, max = 24, step = 1, big = 4, default = 12,
      when = function(f) return f:Opt("mini") end },
}) do options[#options + 1] = o end

CF:NewFeature("map", {
    key = "townPins", label = "People and mailboxes on the map", page = "places",
    tip = "Pins on the map of a zone or city for trainers, innkeepers, mailboxes and more: the ones your side can use. Click one for a waypoint. "
        .. "People who are new in WoW Forever aren't in the list.",
    options = options,
    events = {
        ZONE_CHANGED_NEW_AREA = function(f) Around(f) end,
        ZONE_CHANGED = function(f) Around(f) end,
        ZONE_CHANGED_INDOORS = function(f) Around(f) end,
        PLAYER_ENTERING_WORLD = function(f) Around(f) end,
    },
    Enable = function(f)
        layer = layer or T.Layer(f, function(l, map)
            local side, class, size = MySide(), MyClass(), f:Opt("size")
            for _, row in ipairs(Rows(map)) do
                if Wanted(f, row, side, class) then Draw(l, row, size) end
            end
        end)
        mini = mini or T.Mini(f)
        layer:Refresh()
        Around(f, true)
    end,
    Changed = function(f) layer:Refresh(); Around(f, true) end,
    Disable = function()
        if layer then layer:Refresh() end
        if mini then mini:Clear() end
        miniMap = nil
    end,
})

-- The game has pins of its own for these where its Adventure Guide knows the entrance.
local function GameShows(map)
    local ask = C_EncounterJournal and C_EncounterJournal.GetDungeonEntrancesForMap
    if not ask or not GetCVarBool("showDungeonEntrancesOnMap") then return false end
    local list = ask(map)
    return type(list) == "table" and #list > 0
end

local doors
CF:NewFeature("map", {
    key = "entrances", label = "Dungeon and raid entrances on the map", page = "places",
    tip = "A pin at the way in. Click it for a waypoint. The dungeons that are new in WoW Forever aren't there yet: the game's data doesn't say where they are.",
    options = {
        { key = "size", label = "Size", kind = "stepper", min = 10, max = 40, step = 1, big = 4, default = 20 },
        { key = "double", label = "Also where the game shows its own", default = false },
    },
    Enable = function(f)
        doors = doors or T.Layer(f, function(l, map)
            if not f:Opt("double") and GameShows(map) then return end
            for _, row in ipairs(Rows(map)) do
                if row.kind == "dungeon" then Draw(l, row, f:Opt("size")) end
            end
        end)
        doors:Refresh()
    end,
    Changed = function() doors:Refresh() end,
    Disable = function() if doors then doors:Refresh() end end,
})

---------------------------------------------------------------------------
-- The search window
---------------------------------------------------------------------------
local SIDE = { A = "Alliance", H = "Horde" }
local MOST = 300
local find, win

local function Distance(yards) return yards and ("%d yd"):format(floor(yards + 0.5)) or "" end
local function Spot(row) return ("%s %.1f, %.1f"):format(T.MapName(row.map) or "?", row.x * 100, row.y * 100) end

local function Pick(row)
    if P.Point(row) and find:Opt("open") then OpenMap(row.map) end
end

local function Results(text)
    local rows, found = {}, P.Find(text)
    local map, zone = ZoneNamed(text)
    if map then
        rows[1] = { cols = { zone, "Zone: open its map", "", "" },
            onClick = function() if not OpenMap(map) then Say("the map can't be opened for you in combat.") end end }
    end
    for i = 1, min(#found, MOST) do
        local e = found[i]
        local row, role = e.row, Role(e.row)
        if not e.mine then role = SIDE[row.side] .. (role ~= "" and ": " .. role or "") end
        rows[#rows + 1] = {
            cols = { e.name, role, e.zone, Distance(e.yards) },
            r = not e.mine and 0.75 or nil, g = not e.mine and 0.45 or nil, b = not e.mine and 0.45 or nil,
            onClick = function() Pick(row) end,
            tip = function(tip)
                Tip(row, tip)
                tip:AddLine(Spot(row), 0.6, 0.6, 0.6)
            end,
        }
    end
    return rows, #found
end

-- The nearest of a kind, straight away.
local function GoNearest(kind)
    if not T.WorldPos() then return Say("the game doesn't say where you are here.") end
    local row, yards = P.Nearest(kind)
    if not row then return Say(("no %s on this continent that we know of."):format(KINDS[kind].label:lower())) end
    if P.Point(row) then
        Say(("%s%s, %s, %s in a straight line."):format(Name(row), row.name and " (" .. (row.title or KINDS[kind].label) .. ")" or "", Spot(row), Distance(yards)))
    end
end

local QUICK = {
    { "mail", "Mailbox" }, { "inn", "Innkeeper" }, { "bank", "Bank" }, { "auction", "Auction house" }, { "repair", "Repairs" },
    { "class", "My trainer" }, { "flight", "Flight master" }, { "stable", "Stables" }, { "spirit", "Spirit healer" }, { "dungeon", "Dungeon" },
}

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverFind", UIParent, "BackdropTemplate")
    w:SetSize(560, 440)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverFind")

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Find A Place or Person")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    w.box = W.EditBox(w, 300, "mage trainer, bank stormwind, Ragefire...", function() w:Refresh() end)
    w.box:SetPoint("TOPLEFT", 14, -40)
    w.box:SetPoint("TOPRIGHT", -14, -40)

    local near = W.Text(w, 11, 0.6, 0.6, 0.6)
    near:SetPoint("TOPLEFT", 14, -74)
    near:SetText("Waypoint to the nearest:")
    w.quick = {}
    for i, q in ipairs(QUICK) do
        local b = W.Button(w, q[2], 102, 22, function() CF.Try("find", GoNearest, q[1]) end)
        b:SetPoint("TOPLEFT", 14 + (i - 1) % 5 * 106, i <= 5 and -90 or -116)
        w.quick[q[1]] = b
    end

    local cols = { { 170, "LEFT" }, { 160, "LEFT", flex = true }, { 120, "LEFT" }, { 64, "RIGHT" } }
    w.head = W.ListHeader(w, cols, { "Name", "What", "Zone", "Distance" })
    w.head:SetPoint("TOPLEFT", 14, -148)
    w.head:SetPoint("TOPRIGHT", -14, -148)
    w.list = W.List(w, cols, 20, 12)
    w.list:SetPoint("TOPLEFT", 14, -168)
    w.list:SetPoint("BOTTOMRIGHT", -14, 32)
    w.note = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.note:SetPoint("BOTTOMLEFT", 14, 12)

    function w:Refresh()
        local text = strtrim(self.box:GetText() or "")
        if #text < 2 then
            self.list:SetData({}, "Type a name, a job or a place. A zone's name after it narrows the search.")
            self.note:SetText("")
            return
        end
        local rows, n = Results(text)
        if text ~= self.last then self.list.offset, self.last = 0, text end
        self.list:SetData(rows, ('Nothing called "%s" is in our list. People who are new in WoW Forever aren\'t in it, and names are in English.'):format((text:gsub("|", ""))))
        self.note:SetText(n > MOST and ("%d found, the first %d are shown."):format(n, MOST)
            or n > 0 and "Distances are in a straight line. Without one, it's on another continent or your place isn't known." or "")
    end
    w:SetScript("OnShow", function(self) self:Refresh() end)
    w:SetScript("OnHide", function(self) self.box:ClearFocus() end)
    return w
end

function P.Open(text)
    if not find.active then return CF.Print("switch Find a place or person on first, in /cf > Map & Travel > Places.") end
    win = win or MakeWindow()
    if text and text ~= "" then win.box:SetText(text) end
    if win:IsShown() then win:Refresh() else win:Show() end
    if not text or text == "" then win.box:SetFocus() end
    W.ApplySkin(win)
end

-- "/cf find mage trainer" opens the window, "/cf find nearest mailbox" points the way at once.
local function Command(text)
    text = strtrim(text or "")
    local word, rest = text:match("^(%S+)%s+(.+)$")
    if not (word and (word:lower() == "nearest" or word:lower() == "closest")) then return P.Open(text) end
    if not find.active then return P.Open() end
    local e = P.Find(rest)[1]
    if not e then return Say(('nothing called "%s" is in our list.'):format((rest:gsub("|", "")))) end
    if not e.mine then return Say(("only the %s has that."):format(SIDE[e.row.side])) end
    if not e.yards then
        return Say(T.WorldPos() and ("none on this continent. There's one in %s: /cf find %s"):format(e.zone, rest) or "the game doesn't say where you are here.")
    end
    if P.Point(e.row) then
        Say(("%s, %s, %s in a straight line."):format(e.name, Spot(e.row), Distance(e.yards)))
    end
end

find = CF:NewFeature("map", {
    key = "find", label = "Find a place or person", page = "places",
    tip = "Search trainers, vendors, innkeepers, towns and dungeons by name or by what they do. The nearest come first; click one for a waypoint. "
        .. "/cf find <text> opens it, /cf find nearest mailbox points the way at once.",
    options = {
        { label = "Search", kind = "button", width = 110, click = function() P.Open() end, when = function(f) return f.active end },
        { key = "open", label = "Open the map when you click a result", default = true, tip = "Not in combat." },
    },
    Disable = function() if win then win:Hide() end end,
})

T.Command("find", Command, "/cf find <name or job>, /cf find nearest <mailbox, inn, bank...>")
