-- Map & Travel: what you gather and open, remembered on the map; known spots; a gathering loop.
--
--   T.Gather (A)
--     A.Own()               what you've gathered: { c, n, w, name, kind, count, last (server time) }
--     A.Got(name, kind, node)   one more, where you stand. Loot does this by itself.
--     A.On(fn)              fn(name, kind, c, n, w, new) for each one; new: a spot the log didn't have
--     A.Shared()            what others shared (GatherShare.lua): { c, n, w, name, node, kind, by, last }
--     A.Merge(spots, yards) spots of a kind near each other as one: { c, n, w, kind, spots = { ... } }
--     A.Back(name)          seconds after which one was up again: the quickest you've seen, or nil
--     A.Loop(points, step)  the order to visit { { x, y }, ... } in: nearest first, then crossings
--                           taken out. step() is called often, so the work can be spread out.
--     A.Farm.Start(), .Stop(), .Toggle(), .run
--
-- Saved for all characters together:
--   db.gathered[continent][name] = { "north:west:times:last", ... }   in yards, server time
--   db.respawn[name] = seconds
-- Which object gave the loot is in its GUID (GetLootSourceInfo). The place is yours, since the
-- game doesn't tell the object's: a few yards off for a herb, a cast away for a fishing pool.
-- Nothing here moves the character or uses anything.

local _, CF = ...
local T, D, W = CF.Map, CF.Display, CF.W
local M = CF.modules.map
local N, O = T.Nodes, T.Objects
local Plain, Number = CF.Plain, T.Number
local floor, sqrt, max, min = math.floor, math.sqrt, math.max, math.min
local A = {}
T.Gather = A

local SAME = 15             -- yards: gathered again, not another one
local KINDS = {
    { key = "herb", label = "Herbs" }, { key = "ore", label = "Ore" }, { key = "pool", label = "Fishing pools" },
    { key = "chest", label = "Chests" }, { key = "crate", label = "Crates and barrels of food" }, { key = "other", label = "Everything else I open" },
}
local MOST = 500            -- pins on the world map
local NEAR = 100            -- yards: how far the game's tracking is taken to reach. Not in its tables; unchecked in game.
local ZOOM = { 0.07, 0.93, 0.07, 0.93 }

local function Say(text) CF.Print(text, M.title) end

local function Ago(t)
    local s = max(0, GetServerTime() - t)
    if s < 90 then return "just now" elseif s < 5400 then return ("%d min ago"):format(s / 60 + 0.5)
    elseif s < 129600 then return ("%d h ago"):format(s / 3600 + 0.5) end
    return ("%d days ago"):format(s / 86400 + 0.5)
end
local function Clock(s) return ("%d:%02d"):format(floor(s / 60), floor(s % 60)) end

---------------------------------------------------------------------------
-- What you've gathered
---------------------------------------------------------------------------
local own

function A.Own()
    if own then return own end
    own = {}
    for c, names in pairs(M.db and M.db.gathered or {}) do
        for name, spots in pairs(names) do
            local node = N.Get(name)
            for _, text in ipairs(spots) do
                local n, w, count, last = strsplit(":", text)
                n, w = tonumber(n), tonumber(w)
                if n and w then
                    own[#own + 1] = { c, n, w, name = name, node = node, kind = node and node.kind or "other",
                        count = tonumber(count) or 1, last = tonumber(last) or 0 }
                end
            end
        end
    end
    return own
end

local function Save(c, name)
    local spots = {}
    for _, s in ipairs(A.Own()) do
        if s[1] == c and s.name == name then spots[#spots + 1] = ("%d:%d:%d:%d"):format(s[2], s[3], s.count, s.last) end
    end
    local all = M.db.gathered or {}
    M.db.gathered = all
    all[c] = all[c] or {}
    all[c][name] = #spots > 0 and spots or nil
    if not next(all[c]) then all[c] = nil end
end

function A.Back(name) return M.db and M.db.respawn and M.db.respawn[name] end

local listeners = {}        -- told of everything gathered
function A.On(fn) listeners[#listeners + 1] = fn end
local logFeature, Redraw

local function Forget(spots)
    local gone, mine = {}, {}
    for _, s in ipairs(spots) do
        gone[s] = true
        if not s.by then mine[#mine + 1] = s end
    end
    A.Share.Drop(gone)
    for i = #A.Own(), 1, -1 do if gone[own[i]] then table.remove(own, i) end end
    for _, s in ipairs(mine) do Save(s[1], s.name) end
    Redraw()
end

function A.Got(name, kind, node)
    local c, n, w = T.WorldPos()
    if not c then return end
    n, w = floor(n + 0.5), floor(w + 0.5)
    local new = false
    if logFeature.active and logFeature:Opt(kind) then
        local spot
        for _, s in ipairs(A.Own()) do
            if s[1] == c and s.name == name and (s[2] - n) ^ 2 + (s[3] - w) ^ 2 <= SAME * SAME then spot = s break end
        end
        local now = GetServerTime()
        if spot then
            -- Back up by now, so it takes no longer than that. Under two minutes it's two side by side.
            local gap = now - spot.last
            if gap >= 120 and kind ~= "other" and gap < (A.Back(name) or 14400) then
                M.db.respawn = M.db.respawn or {}
                M.db.respawn[name] = gap
            end
            spot.count, spot.last = spot.count + 1, now
        else
            own[#own + 1] = { c, n, w, name = name, node = node, kind = kind, count = 1, last = now }
            new = true
        end
        Save(c, name)
        Redraw()
    end
    for _, fn in ipairs(listeners) do CF.Try("gathered", fn, name, kind, c, n, w, new) end
end

-- Loot opened: which objects is it from? Your cast's target names the ones we don't know.
local sent, done, doneCount = nil, {}, 0
local function Sent(unit, target)
    if Plain(unit) == "player" then sent = { Plain(target), GetTime() } end
end

local function Looted()
    if not GetLootSourceInfo then return end
    for i = 1, Number(GetNumLootItems()) or 0 do
        local guid = Plain((GetLootSourceInfo(i)))
        if guid and not done[guid] then
            local kind, _, _, _, _, id = strsplit("-", guid)
            if kind == "GameObject" then
                if doneCount > 300 then done, doneCount = {}, 0 end
                done[guid], doneCount = true, doneCount + 1
                local near = O.Now()
                local name = sent and GetTime() - sent[2] < 15 and sent[1] ~= "" and sent[1]
                    or near and near.guid == guid and near.name or nil
                local node = N.ByID(tonumber(id)) or N.Get(name)
                if node and name and node.kind ~= "pool" then N.Learn(node, name) end
                -- A bobber that caught nothing special isn't a place.
                if node or name and not (IsFishingLoot and IsFishingLoot()) then
                    A.Got(node and node.name or name, node and node.kind or "other", node)
                end
            end
        end
    end
end

-- The log and the loop both need it.
local using = {}
local function Listen(f)
    local before = next(using) ~= nil
    using[f] = f.active or nil
    local after = next(using) ~= nil
    if before == after then return end
    local Set = after and CF.On or CF.Off
    Set("UNIT_SPELLCAST_SENT", Sent)
    Set("LOOT_READY", Looted)
    Set("LOOT_OPENED", Looted)          -- looting at once can empty it before this one
end

---------------------------------------------------------------------------
-- Drawing spots
---------------------------------------------------------------------------
function A.Merge(spots, yards)
    local cells, out = {}, {}
    for _, s in ipairs(spots) do
        local x, y, found = floor(s[2] / yards), floor(s[3] / yards), nil
        for i = x - 1, x + 1 do
            for j = y - 1, y + 1 do
                for _, g in ipairs(cells[i * 100003 + j] or {}) do
                    if g.kind == s.kind and g[1] == s[1] and (g[2] - s[2]) ^ 2 + (g[3] - s[3]) ^ 2 < yards * yards then found = g end
                end
            end
        end
        if found then found.spots[#found.spots + 1] = s
        else
            local g = { s[1], s[2], s[3], kind = s.kind, spots = { s } }
            local key = x * 100003 + y
            cells[key] = cells[key] or {}
            table.insert(cells[key], g)
            out[#out + 1] = g
        end
    end
    return out
end

local function NodeOf(g) local s = g.spots[1]; return s.node or s.nodes and s.nodes[1] end
local function Title(g)
    local s, node = g.spots[1], NodeOf(g)
    return node and N.Title(node) or s.name
end

-- What a spot's tooltip says; own spots first.
local function Tip(g, tip, forget)
    local shown, seen, known = {}, false, false
    for _, s in ipairs(g.spots) do
        if s.count then
            local node = s.node
            local r, gr, b = 1, 1, 1
            if node then r, gr, b = N.Color(node) end
            tip:AddLine(node and N.Title(node) or s.name, r, gr, b)
            tip:AddLine(("Gathered %s, last %s"):format(s.count == 1 and "once" or s.count .. " times", Ago(s.last)), 0.7, 0.7, 0.7)
            local back = A.Back(s.name)
            if back then tip:AddLine("Quickest it was back: " .. Clock(back), 0.7, 0.7, 0.7) end
        elseif s.by then
            local r, gr, b = N.Color(s.node)
            tip:AddLine(N.Title(s.node), r, gr, b)
            tip:AddLine("Shared by " .. s.by .. (s.last > 0 and ", gathered " .. Ago(s.last) or ""), 0.55, 0.75, 1)
        else
            known, seen = true, seen or s.seen
            for _, node in ipairs(s.nodes) do
                if not shown[node] then
                    shown[node] = true
                    local r, gr, b = N.Color(node)
                    local needs = N.Needs(node)
                    tip:AddLine(N.Title(node) .. (needs and " (" .. needs .. ")" or ""), r, gr, b)
                end
            end
        end
    end
    if known then
        tip:AddLine(seen and "Known from WoW Forever" or "Known from WoW Classic: may differ here", 0.5, 0.5, 0.5)
    end
    tip:AddLine(forget and "Click: waypoint. Right-click: forget this spot" or "Click: waypoint", 0.5, 0.5, 0.5)
end

local function GoTo(g, map)
    map = map or T.Where()
    local x, y = T.ToMap(map, g[1], g[2], g[3])
    if x then T.Go(map, x, y, Title(g)) end
end

-- For T.Mini: out of the way where the game's own tracking marks what's there. A pin of several
-- kinds stays unless all of them are tracked: one of them would show nowhere.
local function Yield(f)
    return function(g)
        if not f:Opt("yield") then return nil end
        if g.kinds == nil then
            g.kinds = {}
            for _, s in ipairs(g.spots or {}) do
                if s.nodes then for _, node in ipairs(s.nodes) do g.kinds[node.kind] = true end else g.kinds[s.kind] = true end
            end
        end
        if not next(g.kinds) then return nil end
        for kind in pairs(g.kinds) do if not N.Tracked(kind) then return nil end end
        return f:Opt("yieldRange")
    end
end
local function YieldOptions(options)
    options[#options + 1] = { key = "yield", label = "Hide where tracking shows it", default = true,
        tip = "Close to you the minimap shows only the game's own dots, so you see whether it's really there. Works for herbs with Find "
            .. "Herbs on, ore with Find Minerals, pools with Find Fish and chests with Find Treasure. Without them the pin stays." }
    options[#options + 1] = { key = "yieldRange", label = "Tracking range (yards)", kind = "stepper", min = 20, max = 300, step = 5, big = 25,
        default = NEAR, when = function(f) return f:Opt("yield") end }
    return options
end

-- A continent or the whole world, where hundreds of spots would only be in the way.
local ZONE = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
local function Overview(map)
    local info = C_Map.GetMapInfo(map)
    local kind = info and T.Number(info.mapType)
    return kind ~= nil and kind < ZONE
end

-- One feature's pins, on zone maps and the minimap. collect(f, map) -> its spots;
-- forget: a right-click takes them out of the log.
local function Pins(f, collect, look, forget)
    local P = { f = f }
    local function Press(g, button, map)
        if button ~= "RightButton" then GoTo(g, map) elseif forget then GameTooltip:Hide(); Forget(g.spots) end
    end
    P.layer = T.Layer(f, function(layer, map)
        if not f:Opt("world") or Overview(map) then return end
        local c, top = T.ToWorld(map, 0, 0)
        local _, bottom = T.ToWorld(map, 1, 1)
        if not c then return end
        local size = f:Opt("size")
        -- About one pin's size, so they don't pile up; wider where there'd still be hundreds.
        local spots, apart = collect(f, map), max(25, (top - bottom) * size / 800)
        local groups = A.Merge(spots, apart)
        while #groups > MOST do apart = apart * 1.4; groups = A.Merge(spots, apart) end
        for _, g in ipairs(groups) do
            local x, y = T.ToMap(map, g[1], g[2], g[3])
            if x and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                local pin = layer:Pin(x, y, size)
                pin.icon:SetTexture(N.Icon(NodeOf(g), g.kind))
                pin.icon:SetTexCoord(unpack(ZOOM))
                pin:SetAlpha(look(g))
                pin.OnTip = function(_, tip) Tip(g, tip, forget) end
                pin.OnPress = function(_, button) Press(g, button, map) end
            end
        end
    end, { at = "DIG_SITE" })      -- under the loop, flight points and places
    P.mini = T.Mini(f)
    P.mini.Yield = Yield(f)

    -- The minimap's list is what's around you, made anew as you get along.
    local REACH, STEP = 420, 60
    function P:Near(again)
        if not f:Opt("mini") or not f.active then
            if self.at then self.at = nil; self.mini:Clear() end
            return
        end
        local c, n, w = T.WorldPos()
        if not c then
            if self.at then self.at = nil; self.mini:Clear() end
            return
        end
        local at = self.at
        if not again and at and at[1] == c and (at[2] - n) ^ 2 + (at[3] - w) ^ 2 < STEP * STEP then return end
        self.at = { c, n, w }
        local near, list = {}, {}
        for _, s in ipairs(collect(f, (T.Where()))) do
            if s[1] == c and (s[2] - n) ^ 2 + (s[3] - w) ^ 2 < REACH * REACH then near[#near + 1] = s end
        end
        for i, g in ipairs(A.Merge(near, 20)) do
            if i > 80 then break end
            g.icon, g.coords, g.size, g.alpha = N.Icon(NodeOf(g), g.kind), ZOOM, f:Opt("miniSize"), look(g)
            g.tip = function(_, tip) Tip(g, tip, forget) end
            g.press = function(_, button) Press(g, button) end
            list[#list + 1] = g
        end
        self.mini:Set(list)
    end
    function P:Draw() self.layer:Refresh(); self:Near(true) end
    function P:Clear() self.at = nil; self.layer:Refresh(); self.mini:Clear() end
    return P
end

local function PinOptions(options, size)
    for _, o in ipairs({
        { key = "world", label = "On the zone's map", default = true },
        { key = "mini", label = "On the minimap", default = true },
        { key = "size", label = "Size on the world map", kind = "stepper", min = 6, max = 30, step = 1, big = 4, default = size },
        { key = "miniSize", label = "Size on the minimap", kind = "stepper", min = 6, max = 30, step = 1, big = 4, default = size },
    }) do options[#options + 1] = o end
    return YieldOptions(options)
end

---------------------------------------------------------------------------
-- Gathered on the map
---------------------------------------------------------------------------
local logPins

local function OwnSpots(f, map)
    local out = {}
    local c = map and T.ToWorld(map, 0, 0)
    local function Take(spots)
        for _, s in ipairs(spots) do
            if s[1] == c and f:Opt(s.kind) and not (f:Opt("mine") and s.node and not N.Mine(s.node)) then out[#out + 1] = s end
        end
    end
    Take(A.Own())
    if f:Opt("shared") then Take(A.Shared()) end        -- after your own: those lead where they meet
    return out
end
-- Pale while it can't be back yet, as far as you've seen. What only others found is a bit lighter.
local function OwnLook(g)
    local look = 0.4
    for _, s in ipairs(g.spots) do
        if GetServerTime() - s.last >= (A.Back(s.name) or 300) then look = max(look, s.by and 0.75 or 1) end
    end
    return look
end

local options = {}
for _, k in ipairs(KINDS) do options[#options + 1] = { key = k.key, label = k.label, default = k.key ~= "crate" and k.key ~= "other" } end
options[#options + 1] = { key = "mine", label = "Show only my professions", default = false,
    tip = "What your other characters gathered stays in the log, it's just not shown." }
options[#options + 1] = { key = "shared", label = "Also what others shared", default = true,
    tip = "Spots you got from guild or group members, or took in as text. Their tooltip says who shared them." }
PinOptions(options, 14)
options[#options + 1] = { label = "Share or take in", kind = "button", width = 120, click = function() A.Share.Open() end,
    tip = "Your spots as text for others, and theirs for you. Or type /cf gather." }
options[#options + 1] = { label = "Remove what others shared", kind = "button", width = 180, click = function() A.Share.AskClear() end }
options[#options + 1] = { label = "Clear the log", kind = "button", width = 120, click = function()
    W.Confirm(("Forget all %d spots you've gathered, on every map? What others shared stays."):format(#A.Own()), "Forget them", function()
        M.db.gathered, M.db.respawn, own = nil, nil, nil
        Redraw()
    end)
end }
logFeature = CF:NewFeature("map", {
    key = "gatherLog", label = "Gathered on the map", page = "objects", group = "Spots",
    tip = "Remembers where you gather, open chests and fish in pools, and shows it on the zone's map and the minimap. "
        .. "Point at a spot for how often and when. It's shown pale until it can be back. One log for all your characters.",
    options = options,
    events = { SKILL_LINES_CHANGED = function() logPins:Draw() end },
    Enable = function(f)
        Listen(f)
        logPins:Draw()
        f:Every(1, function() logPins:Near() end)
        f:Every(30, function() logPins:Near(true) end)       -- pale ones come back
    end,
    Changed = function() logPins:Draw() end,
    Disable = function(f) Listen(f); logPins:Clear() end,
})
logPins = Pins(logFeature, OwnSpots, OwnLook, true)
A.pins = logPins

---------------------------------------------------------------------------
-- Known spots
---------------------------------------------------------------------------
local function KnownSpots(map, want)
    local out = {}
    for _, s in ipairs(N.Spots(map)) do
        for _, node in ipairs(s.nodes) do if want(node) then out[#out + 1] = s break end end
    end
    return out
end
local function KnownLook(g)
    for _, s in ipairs(g.spots) do if s.seen then return 0.85 end end
    return 0.6
end

local nodePins
local nodeSpots = CF:NewFeature("map", {
    key = "nodeSpots", label = "Known herbs and ore", page = "objects", group = "Spots",
    tip = "Where herbs and ore can be, from public databases, on the zone's map and the minimap. Only some are up at a time. "
        .. "The paler ones are from WoW Classic, where nobody has reported one in WoW Forever yet.",
    options = PinOptions({
        { key = "herb", label = "Herbs", default = true },
        { key = "ore", label = "Ore", default = true },
        { key = "mine", label = "Only my professions", default = true },
        { key = "skilled", label = "Only what I have the skill for", default = false },
        { key = "classic", label = "Also spots from WoW Classic", default = true },
    }, 10),
    events = { SKILL_LINES_CHANGED = function() nodePins:Draw() end },
    Enable = function(f) nodePins:Draw(); f:Every(1, function() nodePins:Near() end) end,
    Changed = function() nodePins:Draw() end,
    Disable = function() nodePins:Clear() end,
})
nodePins = Pins(nodeSpots, function(f, map)
    local out = {}
    for _, s in ipairs(KnownSpots(map, function(node)
        return (node.kind == "herb" or node.kind == "ore") and f:Opt(node.kind) and (not f:Opt("mine") or N.Mine(node, false))
            and (not f:Opt("skilled") or N.Mine(node, true))
    end)) do if s.seen or f:Opt("classic") then out[#out + 1] = s end end
    return out
end, KnownLook)

local chestPins
local warned = {}
local function ChestKind(f, kind) return kind == "chest" or kind == "crate" and f:Opt("crate") end
local function Alert(f, key, text, wait)
    if warned[key] and GetTime() - warned[key] < wait then return end
    warned[key] = GetTime()
    CF.Alerts.Show({ key = "chest", text = text, icon = N.Icon(nil, "chest"), color = { 1, 0.82, 0 }, seconds = 5,
        sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
end
local function NearChest(f)
    chestPins:Near()
    if f:Opt("alert") ~= "spot" and f:Opt("alert") ~= "both" then return end
    for _, g in ipairs(chestPins.mini.list) do
        local c, n, w = T.WorldPos()
        if c == g[1] and (g[2] - n) ^ 2 + (g[3] - w) ^ 2 < 60 * 60 then
            Alert(f, ("%d:%d"):format(g[2], g[3]), "There can be a chest here: " .. Title(g), 600)
        end
    end
end
local chestSpots
chestSpots = CF:NewFeature("map", {
    key = "chestSpots", label = "Known chests", page = "objects", group = "Spots",
    tip = "Where chests, footlockers and clams can be, from public databases, and an alert when one is there.",
    options = PinOptions({
        { key = "crate", label = "Also crates and barrels of food", default = false },
        { key = "alert", label = "Tell me", kind = "choice", default = "seen",
          choices = { { "never", "Never" }, { "seen", "When there's one" }, { "spot", "Near a known spot" }, { "both", "Both" } },
          tip = "When there's one: it's within reach of the game's Interact key, which is switched on for it with a range of 30 yards. "
              .. "Near a known spot needs them on the minimap, and there may not be one." },
        { key = "sound", label = "With a sound", default = true, when = function(f) return f:Opt("alert") ~= "never" end },
    }, 14),
    Enable = function(f)
        O.Hold()
        chestPins:Draw()
        f:Every(1, function() NearChest(f) end)
    end,
    Changed = function() O.Hold(); chestPins:Draw() end,
    Disable = function() O.Hold(); chestPins:Clear() end,
})
chestPins = Pins(chestSpots, function(f, map) return KnownSpots(map, function(node) return ChestKind(f, node.kind) end) end, KnownLook)
O.On("chestSpots", chestSpots, function(what)
    if not what or not ChestKind(chestSpots, what.kind) then return end
    local alert = chestSpots:Opt("alert")
    if alert == "seen" or alert == "both" then Alert(chestSpots, what.guid or what.name, what.name .. " near you", 120) end
end)
O.Need("chestSpots", function()
    local f = chestSpots
    if not f.active or IsInInstance() or f:Opt("alert") == "never" or f:Opt("alert") == "spot" then return nil end
    return { softTargetInteract = 3, SoftTargetInteractRange = 30, SoftTargetInteractArc = 2 }
end)

---------------------------------------------------------------------------
-- The loop
---------------------------------------------------------------------------
function A.Loop(points, step)
    step = step or function() end
    local n, order = #points, {}
    if n == 0 then return order end
    local function Far(a, b)
        local p, q = points[a], points[b]
        return sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
    end
    -- The first point is the start; always on to the nearest one left.
    local used, last = { true }, 1
    order[1] = 1
    for _ = 2, n do
        local best, far
        for i = 1, n do
            if not used[i] then
                local d = Far(last, i)
                if not far or d < far then best, far = i, d end
            end
        end
        used[best], last = true, best
        order[#order + 1] = best
        step(n)
    end
    -- Turn a stretch around where that's shorter, until nothing gains (or 30 rounds).
    for _ = 1, 30 do
        local better = false
        for i = 1, n - 2 do
            for j = i + 2, n do
                if not (i == 1 and j == n) then
                    local a, b, c, d = order[i], order[i + 1], order[j], order[j % n + 1]
                    if Far(a, b) + Far(c, d) > Far(a, c) + Far(b, d) + 0.01 then
                        local lo, hi = i + 1, j
                        while lo < hi do order[lo], order[hi] = order[hi], order[lo]; lo, hi = lo + 1, hi - 1 end
                        better = true
                    end
                end
            end
            step(n - i)
        end
        if not better then break end
    end
    return order
end

local F = {}
A.Farm = F
local farm, farmLayer, farmMini, farmText, worker
local HERE, PER_FRAME = 20, 1500        -- yards that count as being there; distances worked out a frame

local function Wait(f, name)
    return f:Opt("learned") and A.Back(name) or f:Opt("minutes") * 60
end

-- Your own spots first: those you know to work. Then what others gathered. No more than 60 stops.
local function Candidates(f, map, c, n, w)
    local spots, reach = {}, f:Opt("reach")
    local function Take(s, node)
        if s[1] == c and (s[2] - n) ^ 2 + (s[3] - w) ^ 2 <= reach * reach and f:Opt(s.kind) and (not node or N.Mine(node, true)) then
            spots[#spots + 1] = s
        end
    end
    for _, s in ipairs(A.Own()) do if s.kind ~= "other" and s.kind ~= "crate" then Take(s, s.node) end end
    local mine = #spots
    if f:Opt("shared") then
        for _, s in ipairs(A.Shared()) do if s.kind ~= "crate" then Take(s, s.node) end end
    end
    local theirs = #spots - mine
    if f:Opt("known") then
        for _, s in ipairs(N.Spots(map)) do
            local node
            for _, x in ipairs(s.nodes) do if N.Mine(x, true) then node = node or x end end
            if node and s.kind ~= "crate" then Take(s, node) end
        end
    end
    local stops = A.Merge(spots, 40)
    for _, g in ipairs(stops) do
        g.far, g.last = (g[2] - n) ^ 2 + (g[3] - w) ^ 2, 0
        g.rank = g.spots[1].count and 1 or g.spots[1].by and 2 or 3
        for _, s in ipairs(g.spots) do if s.last then g.last, g.name = max(g.last, s.last), s.name end end
        local node = NodeOf(g)
        g.name = g.name or node and node.name
    end
    table.sort(stops, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.far < b.far
    end)
    while #stops > f:Opt("stops") do table.remove(stops) end
    table.sort(stops, function(a, b) return a.far < b.far end)       -- begin at the nearest
    return stops, mine, theirs
end

local function Due(f, g) return g.last > 0 and g.last + Wait(f, g.name) - GetServerTime() or 0 end

-- The next one around the loop that can be up; if none can, the one that's back first.
local function Advance(from)
    local run, soon, left = F.run, nil, nil
    for i = 1, #run.stops do
        local k = (from + i - 1) % #run.stops + 1
        local due = Due(farm, run.stops[k])
        if due <= 0 then run.at = k; return end
        if not left or due < left then soon, left = k, due end
    end
    run.at = soon
end

local function Show()
    local run = F.run
    if not run or not run.at then farmText:Clear(); return farmMini:Clear() end
    local g = run.stops[run.at]
    if run.drawn ~= g then
        run.drawn = g
        local list = {}
        for i, s in ipairs(run.stops) do
            local on = i == run.at
            list[i] = { s[1], s[2], s[3], spots = s.spots, icon = N.Icon(NodeOf(s), s.kind), coords = ZOOM, size = on and 20 or 11, alpha = on and 1 or 0.6, edge = on,
                tip = function(_, tip) Tip(s, tip) end, press = function() GoTo(s) end }
        end
        farmMini:Set(list)
        farmLayer:Refresh()
    end
end

local lastText
local function Tick()
    local run = F.run
    if not run or not run.at then return end
    local c, n, w = T.WorldPos()
    if not c then return end
    for i, g in ipairs(run.stops) do
        -- Being at a later stop will do too.
        if g[1] == c and (g[2] - n) ^ 2 + (g[3] - w) ^ 2 < HERE * HERE and (i == run.at or run.been ~= i) then
            run.been = i
            if Due(farm, run.stops[run.at]) <= 0 or i ~= run.at then Advance(i) end
            break
        end
    end
    Show()
    local g = run.stops[run.at]
    local due = Due(farm, g)
    local text = g[1] ~= c and "Next: another continent"
        or ("Next: %s, %d yd%s"):format(Title(g), sqrt((g[2] - n) ^ 2 + (g[3] - w) ^ 2), due > 0 and ", back in " .. Clock(due) or "")
    if text ~= lastText then lastText = text; farmText:Say(text) end
end

-- Lines between the stops on the zone's map
local lines = {}
local function DrawLoop(layer, map)
    for _, l in ipairs(lines) do l:Hide() end
    local run = F.run
    if not run or not run.at or Overview(map) then return end
    local w, h = layer.frame:GetSize()
    local color, px, py = D.Look().accent, nil, nil
    for i = 1, #run.stops + 1 do
        local g = run.stops[(i - 1) % #run.stops + 1]
        local x, y = T.ToMap(map, g[1], g[2], g[3])
        if x and (x < 0 or x > 1 or y < 0 or y > 1) then x = nil end
        if x and px and #run.stops > 1 then
            local l = lines[i]
            if not l then
                l = layer.frame:CreateLine(nil, "ARTWORK")
                lines[i] = l
            end
            l:SetThickness(2)
            l:SetColorTexture(color[1], color[2], color[3], 0.8)
            l:SetStartPoint("TOPLEFT", layer.frame, px * w, -py * h)
            l:SetEndPoint("TOPLEFT", layer.frame, x * w, -y * h)
            l:Show()
        end
        px, py = x, y
        if x and i <= #run.stops then
            local on = i == run.at
            local pin = layer:Pin(x, y, on and 20 or 12)
            pin.icon:SetTexture(N.Icon(NodeOf(g), g.kind))
            pin.icon:SetTexCoord(unpack(ZOOM))
            pin:SetAlpha(on and 1 or 0.8)
            pin.OnTip = function(_, tip) Tip(g, tip) end
            pin.OnPress = function() GoTo(g, map) end
        end
    end
end

function F.Stop(quiet)
    if worker then worker:Hide(); worker.job = nil end
    if not F.run then return end
    F.run, lastText = nil, nil
    if farmText then farmText:Clear() end
    farmMini:Clear()
    farmLayer:Refresh()
    if not quiet then Say("gathering loop stopped.") end
end

function F.Start()
    if not farm.active then return Say("switch Gathering loop on first, in /cf > Map & Travel > Herbs, Ore & Chests.") end
    local map = T.Where()
    local c, n, w = T.WorldPos()
    if not c then return Say("the game doesn't say where you are here.") end
    F.Stop(true)
    local stops, mine, theirs = Candidates(farm, map, c, n, w)
    if #stops == 0 then
        return Say(("nothing to gather within %d yards that you have the skill for. Look at the loop's settings."):format(farm:Opt("reach")))
    end
    if not farmText then
        farmText = D.Text("map.farm", { label = "Gathering loop", point = { "TOP", "TOP", 0, -140 }, size = 16, width = 320,
            active = function() return farm.active end })
    end
    farmText:SetSizeOf(farm:Opt("size"))
    local run = { stops = stops, map = map }
    F.run = run
    worker = worker or CreateFrame("Frame")
    local spent = 0
    worker.job = coroutine.create(function()
        local points = {}
        for i, g in ipairs(stops) do points[i] = { g[3], g[2] } end
        local sorted = {}
        for i, k in ipairs(A.Loop(points, function(cost)
            spent = spent + cost
            if spent >= PER_FRAME then spent = 0; coroutine.yield() end
        end)) do sorted[i] = stops[k] end
        run.stops = sorted
        Advance(0)
        Say(("gathering loop: %d stops, %s. /cf farm stops it."):format(#sorted, mine > 0 and "your own spots first" or theirs > 0 and "shared spots first" or "from public databases"))
        Tick()
    end)
    worker:SetScript("OnUpdate", function(self)
        local job = self.job
        if not job then return self:Hide() end
        local ok, err = coroutine.resume(job)
        if not ok then CF.Caught("farm", err) end
        if not ok or coroutine.status(job) == "dead" then self.job = nil; self:Hide() end
    end)
    worker:Show()
end
function F.Toggle() if F.run then F.Stop() else F.Start() end end

farm = CF:NewFeature("map", {
    key = "farm", label = "Gathering loop", page = "objects", group = "Gathering loop",
    tip = "Press Start and it makes a round trip of the spots near you: the next stop is kept at the edge of the minimap, "
        .. "the loop is drawn on the zone's map, and stops you've just gathered are left out until they can be back. You do the walking.",
    options = YieldOptions({
        { label = "Start or stop", kind = "button", width = 110, click = function() F.Toggle() end, when = function(f) return f.active end,
          tip = "Or type /cf farm." },
        { key = "herb", label = "Herbs", default = true },
        { key = "ore", label = "Ore", default = true },
        { key = "pool", label = "Fishing pools", default = false },
        { key = "chest", label = "Chests", default = false },
        { key = "known", label = "Also spots I haven't gathered yet", default = true, tip = "The known ones, from public databases." },
        { key = "shared", label = "Also what others shared", default = true, tip = "They come after your own and before the known ones." },
        { key = "reach", label = "Within (yards)", kind = "stepper", min = 200, max = 4000, step = 100, big = 500, default = 1000 },
        { key = "stops", label = "Stops at most", kind = "stepper", min = 5, max = 60, step = 5, big = 10, default = 30 },
        { key = "minutes", label = "Leave out what I gathered in the last (minutes)", kind = "stepper", min = 0, max = 60, step = 1, big = 5, default = 10 },
        { key = "learned", label = "Use the time I've seen it come back in", default = true,
          tip = "Known once Gathered on the map has seen you gather the same spot twice. Until then it's the minutes above." },
        { key = "size", label = "Text size", kind = "stepper", min = 10, max = 30, step = 1, big = 4, default = 16 },
    }),
    Enable = function(f)
        Listen(f)
        f:Every(0.5, Tick)
    end,
    Changed = function(_, option)
        if farmText then farmText:SetSizeOf(farm:Opt("size")) end
        if F.run and option ~= "size" then F.Start() end
    end,
    Disable = function(f) Listen(f); F.Stop(true) end,
})
farmLayer = T.Layer(farm, DrawLoop, { at = "AREA_POI" })
farmMini = T.Mini(farm)
farmMini.Yield = Yield(farm)

A.On(function(_, kind, c, n, w)
    local run = F.run
    if not (run and run.at) then return end
    for i, g in ipairs(run.stops) do
        if g[1] == c and g.kind == kind and (g[2] - n) ^ 2 + (g[3] - w) ^ 2 < 40 * 40 then
            g.last = GetServerTime()
            if i == run.at then Advance(i) end
        end
    end
    Tick()
end)

function Redraw() if logFeature.active then logPins:Draw() end end
A.Redraw = Redraw

T.Command("farm", F.Toggle, "/cf farm (starts or stops the gathering loop)")
