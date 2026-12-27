-- Map & travel: herbs, ore, chests and quest objects around you.
--
--   T.Nodes (N) is what GatherData.lua knows, for any feature:
--     N.Get(name)        { name, kind, skill, icon, number } or nil; kind = "herb" | "ore" |
--                        "pool" | "chest" | "crate". Names in the client's language work once
--                        the object has been met.
--     N.ByID(id)         the same, by object ID
--     N.Title(node)      its name in the client's language, as far as it's known
--     N.Zone(map)        the herbs, then the ore of a zone: { node, ... } by the skill it needs
--     N.Spots(map)       where: { c, n, w, kind, nodes = { node, ... }, seen = on Wowhead's Forever map }
--     N.Skill(kind)      your rank, and what gear adds: nil when you haven't learned it
--     N.Color(node)      r, g, b of the chance to raise your skill; red when yours is too low
--     N.Icon(node, kind) a texture
--     N.InZone(map, c, n, w)   is that place in this zone, and not in a neighbor's
--     N.Tracked(kind)    is the game's tracking for it on, so the minimap marks what's really there
--   T.Objects (O): the object the game says you could use now (unit "softinteract").
--     O.On(key, f, fn)   fn(what) while f is on, each time that changes: nil, or
--                        { guid, id, name, node, kind, quest }
--     O.Need(key, fn)    fn() -> { setting = value } the game has to have for f, or nil
--
-- The game finds these objects itself, for its Interact key. All we do is let it look
-- further, and write next to what it found. Which settings that takes is known from its
-- options pages (Controls.lua, Accessibility.lua); the range and arc aren't on them, so a
-- setting this client doesn't have is left out. The player's own values wait in
-- db.cvars.objects, outside the features' settings, like in Combat.

local _, CF = ...
local T, D, W = CF.Map, CF.Display, CF.W
local M = CF.modules.map
local Plain, Number = CF.Plain, T.Number

---------------------------------------------------------------------------
-- What there is
---------------------------------------------------------------------------
local N = {}
T.Nodes = N
local G = CF.GatherData
local list, byName, byID = {}, {}, {}
for i, t in ipairs(G.NODES) do
    local node = { name = t[1], kind = t[2], skill = t[3], icon = t[4], number = i }
    list[i], byName[t[1]] = node, node
    for _, id in ipairs(t[5]) do byID[id] = node end
end
N.list = list

-- Names in another language, learned from the objects themselves: [their name] = our name.
local function Names() return M.db and M.db.nodeNames or {} end

function N.ByID(id) return byID[id] end
function N.Get(name)
    if not name then return nil end
    if byName[name] then return byName[name] end
    for ours, theirs in pairs(Names()) do if theirs == name then return byName[ours] end end
end
function N.Title(node) return Names()[node.name] or node.name end
function N.Learn(node, name)
    if not (node and name) or name == node.name or GetLocale() == "enUS" or GetLocale() == "enGB" then return end
    M.db.nodeNames = M.db.nodeNames or {}
    M.db.nodeNames[node.name] = name
end

local ICONS = { herb = "inv_misc_flower_02", ore = "inv_ore_copper_01", pool = "inv_misc_fish_02", chest = "inv_box_01",
    crate = "inv_crate_01", quest = "inv_misc_note_01", other = "inv_misc_bag_10" }
function N.Icon(node, kind) return "Interface\\Icons\\" .. (node and node.icon or ICONS[node and node.kind or kind] or ICONS.other) end

---------------------------------------------------------------------------
-- Your professions
---------------------------------------------------------------------------
local LINES = { [182] = "herb", [186] = "ore", [356] = "pool" }
local CRAFT = { herb = "Herbalism", ore = "Mining", pool = "Fishing" }
N.CRAFT = CRAFT
local skills
CF.On("SKILL_LINES_CHANGED", function() skills = nil end)
CF.On("PLAYER_ENTERING_WORLD", function() skills = nil end)

local function Skills()
    if skills then return skills end
    skills = {}
    if not (GetProfessions and GetProfessionInfo) then skills.unknown = true; return skills end
    local ids = { GetProfessions() }
    for i = 1, 6 do
        if Plain(ids[i]) then
            local _, _, rank, _, _, _, line, bonus = GetProfessionInfo(ids[i])
            local kind = LINES[Number(line) or 0]
            if kind then skills[kind] = { Number(rank) or 0, Number(bonus) or 0 } end
        end
    end
    return skills
end

function N.Skill(kind)
    local s = Skills()[kind]
    if s then return s[1], s[2] end
end
-- Is it anything to you? Chests are for everyone. skilled: only when your skill is enough too.
function N.Mine(node, skilled)
    if not CRAFT[node.kind] or Skills().unknown then return true end
    local rank, bonus = N.Skill(node.kind)
    return rank ~= nil and (not skilled or rank + bonus >= node.skill)
end

-- Classic's rule for gathering: orange up to 25 above what it needs, yellow to 50, green to 100.
local RED, GREY = { 1, 0.13, 0.13 }, { 0.5, 0.5, 0.5 }
local STEPS = { { 25, { 1, 0.5, 0.25 } }, { 50, { 1, 1, 0 } }, { 100, { 0.25, 0.75, 0.25 } } }
function N.Color(node)
    local c = { 1, 1, 1 }
    if (node.kind == "herb" or node.kind == "ore") and not Skills().unknown then
        local rank, bonus = N.Skill(node.kind)
        c = GREY
        if not rank or rank + bonus < node.skill then c = RED
        else
            for _, s in ipairs(STEPS) do if rank < node.skill + s[1] then c = s[2] break end end
        end
    end
    return c[1], c[2], c[3]
end
-- "Herbalism 70", or nil for what needs none.
function N.Needs(node)
    if node.skill == 0 then return nil end
    if node.kind == "chest" then return "locked, Lockpicking " .. node.skill end
    return CRAFT[node.kind] .. " " .. node.skill
end

---------------------------------------------------------------------------
-- Where it is
---------------------------------------------------------------------------
-- Neighbors overlap on the maps' rectangles. The map of the continent knows whose ground it is.
local function InZone(map, parent, c, n, w)
    local x, y = T.ToMap(map, c, n, w)
    if not x or x < 0 or x > 1 or y < 0 or y > 1 then return false end
    local px, py = T.ToMap(parent, c, n, w)
    if not px or px < 0 or px > 1 or py < 0 or py > 1 or not C_Map.GetMapInfoAtPosition then return true end
    local hit = C_Map.GetMapInfoAtPosition(parent, px, py)
    local id = hit and Number(hit.mapID)
    return not id or id == map or id == parent
end

function N.InZone(map, c, n, w)
    local info = map and C_Map.GetMapInfo(map)
    return info ~= nil and InZone(map, Number(info.parentMapID), c, n, w)
end

local function Digit(b) b = b - 35; return b > 57 and b - 1 or b end     -- the backslash is left out
local zones, kept = {}, 0
function N.Spots(map)
    if not map then return {} end
    if zones[map] then return zones[map] end
    local out, info = {}, C_Map.GetMapInfo(map)
    local c, top, left = T.ToWorld(map, 0, 0)
    local _, bottom, right = T.ToWorld(map, 1, 1)
    if info and Number(info.mapType) == 3 and c then       -- 3: a zone (Enum.UIMapType.Zone)
        local parent = Number(info.parentMapID)
        for _, set in ipairs({ G.SEEN, G.CLASSIC }) do
            for names, text in pairs(set[c] or {}) do
                local nodes
                for i = 1, #text, 4 do
                    local a, b, d, e = text:byte(i, i + 3)
                    local n = (Digit(a) * 90 + Digit(b)) * 5 - 20000
                    local w = (Digit(d) * 90 + Digit(e)) * 5 - 20000
                    if n < top and n > bottom and w < left and w > right and InZone(map, parent, c, n, w) then
                        if not nodes then
                            nodes = {}
                            for number in names:gmatch("%d+") do nodes[#nodes + 1] = list[tonumber(number)] end
                        end
                        out[#out + 1] = { c, n, w, kind = nodes[1].kind, nodes = nodes, seen = set == G.SEEN }
                    end
                end
            end
        end
    end
    -- Not kept when the game had no answer: it may have one later.
    if info and c then
        if kept >= 6 then zones, kept = {}, 0 end
        zones[map], kept = out, kept + 1
    end
    return out
end

function N.Zone(map)
    local has, out = {}, {}
    for _, s in ipairs(N.Spots(map)) do
        for _, node in ipairs(s.nodes) do
            if not has[node] and (node.kind == "herb" or node.kind == "ore") then has[node] = true; out[#out + 1] = node end
        end
    end
    table.sort(out, function(a, b) return a.number < b.number end)      -- numbered by kind, then skill
    return out
end

---------------------------------------------------------------------------
-- The game's own marks on the minimap
---------------------------------------------------------------------------
-- Find Herbs, Find Minerals (two ranks each), Find Fish, and the dwarves' Find Treasure. Which
-- boxes that last one shows isn't known for the crates of food, so those never count.
local TRACKS = { [2383] = "herb", [8387] = "herb", [2580] = "ore", [8388] = "ore", [43308] = "pool", [2481] = "chest" }
local tracked, askedAt = {}, nil
CF.On("MINIMAP_UPDATE_TRACKING", function() askedAt = nil end)
CF.On("PLAYER_ENTERING_WORLD", function() askedAt = nil end)

function N.Tracked(kind)
    local M = C_Minimap
    if (not askedAt or GetTime() - askedAt > 2) and M and M.GetNumTrackingTypes and M.GetTrackingInfo then
        askedAt = GetTime()
        local on, hidden = {}, CF.IsSecret(M.GetNumTrackingTypes())
        for i = 1, Number(M.GetNumTrackingTypes()) or 0 do
            local info = M.GetTrackingInfo(i)
            if type(info) == "table" then
                if CF.IsSecret(info.spellID) or CF.IsSecret(info.active) then hidden = true break end
                local what = TRACKS[info.spellID or 0]
                if what and info.active then on[what] = true end
            end
        end
        if not hidden then tracked = on end         -- hidden: as it was when we last knew
    end
    return tracked[kind] == true
end

---------------------------------------------------------------------------
-- The game's settings
---------------------------------------------------------------------------
local O = {}
T.Objects = O
local needs = {}
function O.Need(key, fn) needs[key] = fn end

function O.Hold()
    CF.AfterCombat("map.cvars.objects", function()
        if not M.db then return end
        local all = M.db.cvars or {}
        local mine, want = all.objects or {}, {}
        for _, fn in pairs(needs) do
            for cvar, value in pairs(fn() or {}) do want[cvar] = math.max(want[cvar] or 0, value) end
        end
        for cvar, value in pairs(want) do
            local now = Plain(GetCVar(cvar))
            if now ~= nil then      -- nil: this client has no such setting
                if mine[cvar] == nil then mine[cvar] = now end
                if tonumber(now) ~= value then SetCVar(cvar, tostring(value)) end
            end
        end
        for cvar, value in pairs(mine) do
            if want[cvar] == nil then SetCVar(cvar, value); mine[cvar] = nil end
        end
        all.objects = next(mine) and mine or nil
        M.db.cvars = next(all) and all or nil
    end)
end
-- After a new profile, or with the module switched off, nothing tells the features.
CF.On("PLAYER_ENTERING_WORLD", function() if M.db and (M.db.cvars or M.running) then O.Hold() end end)

---------------------------------------------------------------------------
-- What the game would use now
---------------------------------------------------------------------------
local UNIT = "softinteract"
local BOBBER = 35591
local heard, now = {}, nil
O.UNIT = UNIT
function O.On(key, f, fn) heard[key] = { f, fn } end

local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    return ok and Plain(v) or nil
end

local function Look()
    if not Ask(UnitExists, UNIT) or not Ask(UnitIsGameObject, UNIT) then return nil end
    local guid, name = Ask(UnitGUID, UNIT), Ask(UnitName, UNIT)
    local kind, _, _, _, _, id = strsplit("-", guid or "")
    id = kind == "GameObject" and tonumber(id) or nil
    if id == BOBBER or not (id or name) then return nil end
    local node = byID[id or 0] or N.Get(name)
    if node and name then N.Learn(node, name) end
    return { guid = guid, id = id, name = name or N.Title(node or { name = UNKNOWNOBJECT or "?" }), node = node,
        kind = node and node.kind or "other", quest = Ask(C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest, UNIT) == true }
end

function O.Check(again)
    local any
    for _, h in pairs(heard) do any = any or h[1].active end
    local what = any and Look() or nil
    if not again and not what and not now then return end
    now = what
    for _, h in pairs(heard) do if h[1].active then CF.Try(h[1].key, h[2], what) end end
end
function O.Now() return now end
CF.On("PLAYER_SOFT_INTERACT_CHANGED", function() O.Check() end)

---------------------------------------------------------------------------
-- Highlight
---------------------------------------------------------------------------
local holder, card, highlight
local previewing = false
local SAMPLE = { name = "Briarthorn", node = byName.Briarthorn, kind = "herb" }

local function Away(f) return f:Opt("instances") and IsInInstance() and true or false end

local function Wanted(f, what)
    if not what or Away(f) then return false end
    if what.quest and f:Opt("quest") then return true end
    if what.node and f:Opt("low") and not N.Mine(what.node, true) then return false end
    if what.kind == "pool" then return f:Opt("other") end
    return f:Opt(what.kind) and true or false
end

-- The quest it's for, from its tooltip.
local function QuestLines()
    local data = C_TooltipInfo and C_TooltipInfo.GetUnit and Ask(C_TooltipInfo.GetUnit, UNIT)
    local types, out = Enum.TooltipDataLineType or {}, {}
    for _, line in ipairs(data and Plain(data.lines) or {}) do
        local kind, text = Plain(line.type), Plain(line.leftText)
        if text and text ~= "" and #out < 2 and (kind == types.QuestTitle or kind == types.QuestObjective) then
            out[#out + 1] = strtrim(text)
        end
    end
    return out
end

local function Make()
    holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(180, 40)
    holder:EnableMouse(false)
    card = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    card:SetFrameStrata("LOW")
    card:EnableMouse(false)
    card:Hide()
    card.icon = D.Icon(card)
    card.icon:SetPoint("LEFT", 4, 0)
    card.lines = {}
    for i = 1, 4 do
        local t = card:CreateFontString(nil, "OVERLAY")
        t:SetJustifyH("LEFT")
        t:SetWordWrap(false)
        card.lines[i] = t
    end
    CF.Layout.Register("map.objects", { frame = holder, label = "Herbs, ore & chests: what's near", default = { "CENTER", "CENTER", 0, 160 }, place = true,
        active = function() return highlight.active end,
        preview = function(on) previewing = on; O.Check(true) end })
end

local function Place(f)
    card:ClearAllPoints()
    if not previewing and f:Opt("where") == "near" and C_NamePlate and C_NamePlate.GetNamePlateForUnit then
        local plate = Ask(C_NamePlate.GetNamePlateForUnit, UNIT)
        if plate and pcall(card.SetPoint, card, "BOTTOM", plate, "TOP", 0, 4) then return end
        card:ClearAllPoints()
    end
    card:SetPoint("CENTER", holder, "CENTER")
end

local function Draw(f, what)
    if previewing then what = SAMPLE elseif not Wanted(f, what) then
        if card then card:Hide(); card.shows = nil end
        return
    end
    if not card then Make() end
    local look, size = D.Look(), f:Opt("size")
    D.Paint(card, look)
    card.icon:Style(size * 2 + 2)
    card.icon:SetIcon(N.Icon(what.node, what.quest and not what.node and "quest" or what.kind))
    local lines, r, g, b = {}, 1, 1, 1
    if what.node then r, g, b = N.Color(what.node) elseif what.quest then r, g, b = 1, 0.82, 0 end
    lines[1] = { what.name, r, g, b }
    local needs = what.node and N.Needs(what.node)
    if needs then lines[2] = { needs, r, g, b } end
    if what.quest and f:Opt("quest") then
        for _, text in ipairs(QuestLines()) do lines[#lines + 1] = { text, 1, 0.82, 0 } end
    end
    local width, tall = 0, 6
    for i, t in ipairs(card.lines) do
        local l = lines[i]
        t:SetShown(l ~= nil)
        if l then
            local fs = i == 1 and size or size - 2
            D.SetFont(t, look, fs, "OUTLINE")
            t:SetText(l[1])
            t:SetTextColor(l[2], l[3], l[4])
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", card, "TOPLEFT", size * 2 + 14, -tall)
            width, tall = math.max(width, t:GetStringWidth()), tall + fs + 3
        end
    end
    card:SetSize(size * 2 + 24 + width, math.max(tall + 4, size * 2 + 10))
    Place(f)
    card:Show()
    local id = what.guid or what.name
    if not previewing and card.shows ~= id and f:Opt("sound") then PlaySound(SOUNDKIT.MAP_PING) end
    card.shows = id
end

local function Again(f)
    O.Hold()
    f:After(0.1, function() O.Check(true) end)
end

highlight = CF:NewFeature("map", {
    key = "highlight", label = "Point out what's near", page = "objects", group = "Around you",
    tip = "Herbs, ore, chests and quest objects near you get a label with the skill they need, in the color of your chance to "
        .. "raise it (red: yours is too low). It's the one the game's Interact key would use, so there's one at a time.",
    options = {
        { key = "herb", label = "Herbs", default = true },
        { key = "ore", label = "Ore", default = true },
        { key = "chest", label = "Chests", default = true },
        { key = "quest", label = "Quest objects", default = true },
        { key = "crate", label = "Crates and barrels of food", default = false },
        { key = "other", label = "Everything else you can use", default = false },
        { key = "low", label = "Not what I haven't the skill for", default = false },
        { key = "instances", label = "Not in dungeons, raids and battlegrounds", default = true },
        { key = "where", label = "Show it", kind = "choice", default = "near", choices = { { "near", "On the object" }, { "card", "In one place" } },
          tip = "On the object only works where the game gives it a nameplate. Otherwise it's shown in one place, which you can move with /cf move." },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 24, step = 1, big = 3, default = 13 },
        { key = "sound", label = "Sound when there's a new one", default = false },
        { key = "game", label = "Let the game look further", default = true,
          tip = "Switches on the game's Interact key and its icons, with the range below. Off gives back the settings you had." },
        { key = "range", label = "Range (yards)", kind = "stepper", min = 5, max = 60, step = 5, big = 10, default = 30,
          when = function(f) return f:Opt("game") end },
        { key = "around", label = "Also what's behind me", default = true, when = function(f) return f:Opt("game") end },
        { key = "outline", label = "Outline what I point at and quest objects", default = false, when = function(f) return f:Opt("game") end,
          tip = "The game's own outlines. They need Outline Mode on in its graphics settings." },
    },
    events = {
        PLAYER_ENTERING_WORLD = function() O.Check(true) end,       -- the settings are looked at then too
        SKILL_LINES_CHANGED = function() O.Check(true) end,
        QUEST_LOG_UPDATE = function() if now then O.Check(true) end end,
        -- Its nameplate can come after it does.
        NAME_PLATE_UNIT_ADDED = function(f) if card and card:IsShown() then Place(f) end end,
        NAME_PLATE_UNIT_REMOVED = function(f) if card and card:IsShown() then f:After(0, function() if card:IsShown() then Place(f) end end) end end,
    },
    Enable = Again,
    Changed = Again,
    Disable = function()
        O.Hold()
        if card then card:Hide(); card.shows = nil end
    end,
})
O.On("highlight", highlight, function(what) Draw(highlight, what) end)
O.Need("highlight", function()
    local f = highlight
    if not f.active or not f:Opt("game") or Away(f) then return nil end
    return {
        softTargetInteract = 3,         -- Enum.SoftTargetEnableFlags.Any: a controller's stays on
        SoftTargetIconInteract = 1, SoftTargetIconGameObject = 1, SoftTargetLowPriorityIcons = 1,
        SoftTargetInteractRange = f:Opt("range"), SoftTargetInteractArc = f:Opt("around") and 2 or nil,
        Outline = f:Opt("outline") and 3 or nil,
    }
end)
