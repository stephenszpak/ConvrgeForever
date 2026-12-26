-- Talents: the rules of your class's trees, builds, and the build you follow.
--
-- The trees are read from the client (C_Traits). What it doesn't say in a usable way was
-- checked for all nine classes in the game's own tables, build 1.60.1.71619: one point a
-- level from 10 to 60 (TraitCurrencySource); a talent in row n needs 5 x (n - 1) points in
-- the rows above it in its tree (TraitCond); every talent has one entry; talents stand 600
-- apart (TraitNode). The client's own number for a row can't be told from "points still
-- needed", so it isn't used.
--
--   db.builds[i] = { id, name, class, order = { nodeID, nodeID, ... }, notes, barset, t }
--       order is one entry per point, in the order they're taken
--   char.follow[group] = build id      for each of your two talent groups
--   char.followOff[group] = points that were outside it when you were last told
--
--   T.Tree()                 { id, ids, nodes = { [nodeID] = node }, trees = { { name, icon, nodes } } } or nil
--                            node = { id, tree, row, col, max, spell, icon, entry, all = { ids }, any = { ids } }
--   T.Repair(order)          the same points in an order the rules allow, those that can't be had
--   T.Current(config)        your ranks { [nodeID] = n } with changes not applied yet, points spent
--   T.Next(build, ranks, n)  the next points: { { node, rank, level } }, how many are left
--   T.Status(build, group)   { next, left, extra, free, spent } or nil
--   T.Followed(group), T.Follow(build or nil, group)
--   T.Open(build)            the planner (Builds.lua)

local _, CF = ...
local M, R, D, Plain = CF.modules.training, CF.Training, CF.Display, CF.Plain
local T = {}
R.Talents = T

local POINTS, FIRST, GATE, APART = 51, 10, 5, 600
T.POINTS, T.FIRST = POINTS, FIRST
local TAG = "CFT1"
local NAME_MAX, NOTES_MAX = 40, 1000
-- The one specialization each class has (ChrSpecialization)
local SPEC = { MAGE = 1482, DRUID = 1484, HUNTER = 1485, PALADIN = 1486, PRIEST = 1487, ROGUE = 1488, SHAMAN = 1489,
    WARLOCK = 1490, WARRIOR = 1491 }

local followed      -- the feature
local function Say(msg) CF.Print(msg, "Talents") end
T.Say = Say
function T.Class() local _, c = UnitClass("player") return Plain(c) end
function T.Group()
    local I = C_SpecializationInfo
    return I and I.GetActiveSpecGroup and Plain(I.GetActiveSpecGroup()) or 1
end
local function Count(n, word) return n .. " " .. word .. (n == 1 and "" or "s") end
T.Count = Count

---------------------------------------------------------------------------
-- The trees
---------------------------------------------------------------------------
T.stamp = 0                 -- goes up whenever talents may have changed
local tree
local ranksOf = {}          -- [config] = { stamp, ranks, spent }
local function Touch() T.stamp = T.stamp + 1 end
for _, e in ipairs({ "TRAIT_NODE_CHANGED", "TRAIT_NODE_CHANGED_PARTIAL", "TRAIT_CONFIG_UPDATED", "TRAIT_TREE_CURRENCY_INFO_UPDATED",
    "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "TALENTS_INVOLUNTARILY_RESET", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD" }) do
    CF.On(e, Touch)
end
CF.On("TRAIT_TREE_CHANGED", function() if tree and not tree.far then tree = nil end Touch() end)
CF.On("PLAYER_LEVEL_UP", function() tree = nil end)

-- Where the game keeps a talent group's talents.
function T.Config(group)
    local S, C = C_SpecializationInfo, C_ClassTalents
    local id = S and S.GetCombatConfigIDForSpecGroup and Plain(S.GetCombatConfigIDForSpecGroup(group or T.Group()))
    if not id and (not group or group == T.Group()) then id = C and C.GetActiveConfigID and Plain(C.GetActiveConfigID()) end
    return id
end

local function ReadTree(config, treeID)
    local C = C_Traits
    local groups = C.GetGroupDisplayInfoByTreeID and C.GetGroupDisplayInfoByTreeID(treeID)
    local ids = C.GetTreeNodes(treeID)
    if not groups or #groups == 0 or not ids or #ids == 0 then return nil end
    local t = { id = treeID, ids = ids, nodes = {}, trees = {} }
    local byGroup, top = {}, math.huge
    for _, g in ipairs(groups) do
        byGroup[g.groupID] = { name = g.displayName, icon = g.icon, nodes = {}, left = math.huge }
    end
    local infos = {}
    for _, id in ipairs(ids) do
        local info = C.GetNodeInfo(config, id)
        local there, where = info and info.ID and info.ID ~= 0, nil
        if not there then t.partial = GetTime() end                         -- not loaded yet: read again soon
        for _, g in ipairs(there and info.groupIDs or {}) do where = where or byGroup[g] end
        if where and (info.maxRanks or 0) > 0 then
            infos[id] = info
            local entry = info.entryIDs and info.entryIDs[1]
            local e = entry and C.GetEntryInfo(config, entry)
            local def = e and e.definitionID and C.GetDefinitionInfo(e.definitionID) or {}
            t.nodes[id] = { id = id, max = info.maxRanks, entry = entry, spell = def.spellID, icon = def.overrideIcon,
                name = def.overrideName, x = info.posX, y = info.posY, all = {}, any = {} }
            table.insert(where.nodes, t.nodes[id])
            where.left, top = math.min(where.left, info.posX), math.min(top, info.posY)
        end
    end
    for _, g in pairs(byGroup) do if #g.nodes > 0 then t.trees[#t.trees + 1] = g end end
    if #t.trees == 0 then return nil end
    table.sort(t.trees, function(a, b) return a.left < b.left end)
    for i, g in ipairs(t.trees) do
        for _, n in ipairs(g.nodes) do
            n.tree, n.row, n.col = i, math.floor((n.y - top) / APART + 0.5), math.floor((n.x - g.left) / APART + 0.5)
        end
        table.sort(g.nodes, function(a, b) if a.row ~= b.row then return a.row < b.row end return a.col < b.col end)
    end
    local E = Enum.TraitEdgeType
    for id, info in pairs(infos) do
        for _, edge in ipairs(info.visibleEdges or {}) do
            local to = t.nodes[edge.targetNode]
            if to and edge.type == E.RequiredForAvailability then table.insert(to.all, id)
            elseif to and edge.type == E.SufficientForAvailability then table.insert(to.any, id) end
        end
    end
    return t
end

-- far: a character without talents yet has nothing to read them from; the game's own preview
-- of a level 60 shows them then. Only for our window, when the game's isn't using it.
function T.Tree(far)
    if tree and not (tree.partial and GetTime() - tree.partial > 3) then return tree end
    tree = nil
    local C = C_Traits
    if not (C and C.GetTreeNodes and C.GetNodeInfo and C.GetConfigInfo) then return nil end
    local config = T.Config()
    local info = config and C.GetConfigInfo(config)
    local id = info and info.treeIDs and info.treeIDs[1]
    if id then tree = ReadTree(config, id) end
    local spec, CT = SPEC[T.Class() or ""], C_ClassTalents
    if not tree and far and spec and CT and CT.InitializeViewLoadout and CT.GetTraitTreeForSpec
        and not (PlayerSpellsFrame and PlayerSpellsFrame:IsShown()) then
        local view = Constants and Constants.TraitConsts and Constants.TraitConsts.VIEW_TRAIT_CONFIG_ID
        id = CT.GetTraitTreeForSpec(spec)
        if view and id then
            CT.InitializeViewLoadout(spec, 60)
            tree = ReadTree(view, id)
            if tree then tree.far = true end
        end
    end
    return tree
end

function T.Name(n) return n.name or n.spell and C_Spell.GetSpellName(n.spell) or "?" end
function T.Icon(n)
    if n.icon and n.icon > 0 then return n.icon end
    return n.spell and C_Spell.GetSpellTexture(n.spell) or 134400
end

---------------------------------------------------------------------------
-- The rules
---------------------------------------------------------------------------
local function State() return { ranks = {}, rows = {}, spent = { 0, 0, 0 }, total = 0 } end
local function Take(st, n, many)
    many = many or 1
    st.ranks[n.id] = (st.ranks[n.id] or 0) + many
    local rows = st.rows[n.tree]
    if not rows then rows = {}; st.rows[n.tree] = rows end
    rows[n.row] = (rows[n.row] or 0) + many
    st.spent[n.tree] = (st.spent[n.tree] or 0) + many
    st.total = st.total + many
end
local function StateOf(ranks)
    local t, st = T.Tree(), State()
    for id, r in pairs(ranks) do if t.nodes[id] and r > 0 then Take(st, t.nodes[id], r) end end
    return st
end

-- What's in the way of another point here, in words; nil when it can be taken.
function T.Why(st, n)
    if (st.ranks[n.id] or 0) >= n.max then return "It has all its points." end
    if st.total >= POINTS then return ("All %d points are used."):format(POINTS) end
    local above, need = 0, GATE * n.row
    for row, r in pairs(st.rows[n.tree] or {}) do if row < n.row then above = above + r end end
    if above < need then return ("Needs %d points in the rows above (has %d)."):format(need, above) end
    local nodes = T.Tree().nodes
    local function Full(id) return (st.ranks[id] or 0) >= nodes[id].max end
    for _, id in ipairs(n.all) do if not Full(id) then return "Needs all of " .. T.Name(nodes[id]) .. " first." end end
    if #n.any > 0 then
        local names, met = {}, false
        for _, id in ipairs(n.any) do met = met or Full(id); names[#names + 1] = T.Name(nodes[id]) end
        if not met then return "Needs all of " .. table.concat(names, " or ") .. " first." end
    end
end

-- Goes through the points and takes the first one allowed each time, so an order that's fine
-- comes back as it is. Returns the order, the points that can't be had, and where it ends up.
function T.Repair(order)
    local t, st, out, left = T.Tree(), State(), {}, {}
    if not t then return order, left, nil end
    for _, id in ipairs(order) do left[#left + 1] = t.nodes[id] or { id = id, gone = true } end
    local moved = true
    while moved do
        moved = false
        for i, n in ipairs(left) do
            if not n.gone and not T.Why(st, n) then
                Take(st, n)
                out[#out + 1] = n.id
                table.remove(left, i)
                moved = true
                break
            end
        end
    end
    return out, left, st
end

-- An order for points that came without one: the biggest tree first, from the top.
function T.Order(ranks)
    local t, list, order = T.Tree(), {}, {}
    local st = StateOf(ranks)
    for _, n in pairs(t.nodes) do if (ranks[n.id] or 0) > 0 then list[#list + 1] = n end end
    table.sort(list, function(a, b)
        if a.tree ~= b.tree then
            local x, y = st.spent[a.tree], st.spent[b.tree]
            if x ~= y then return x > y end
            return a.tree < b.tree
        end
        if a.row ~= b.row then return a.row < b.row end
        return a.col < b.col
    end)
    for _, n in ipairs(list) do for _ = 1, ranks[n.id] do order[#order + 1] = n.id end end
    return T.Repair(order)
end

-- Take out the last point in a talent. Returns the new order, or nil and why.
function T.Without(order, id)
    local new, at = {}, nil
    for i, x in ipairs(order) do new[i] = x; if x == id then at = i end end
    if not at then return nil end
    table.remove(new, at)
    local fixed, left = T.Repair(new)
    if #left > 0 then
        local n = left[1]
        return nil, n.gone and "This build has talents the game no longer has." or T.Name(n) .. " needs this point."
    end
    return fixed
end

-- Move a point earlier (-1) or later (1), past its neighbour's run. Returns the order and its new place, or nil and why.
function T.Move(order, i, dir)
    local id, j = order[i], i + dir
    while order[j] == id do j = j + dir end
    if not id or not order[j] then return nil, dir < 0 and "It's already the first." or "It's already the last." end
    -- The point that changes places is the one of its run next to that neighbour.
    local from, new = j - dir, {}
    for k, x in ipairs(order) do new[k] = x end
    new[from], new[j] = new[j], new[from]
    local st, nodes = State(), T.Tree().nodes
    for _, x in ipairs(new) do
        local n = nodes[x]
        local why = not n and "This build has talents the game no longer has." or T.Why(st, n)
        if why then return nil, (n and T.Name(n) .. ": " or "") .. why end
        Take(st, n)
    end
    return new, j
end

---------------------------------------------------------------------------
-- Your talents
---------------------------------------------------------------------------
function T.Current(config)
    config = config or T.Config()
    local t = T.Tree()
    if not config or not t then return nil end
    local c = ranksOf[config]
    if c and c.stamp == T.stamp then return c.ranks, c.spent end
    local ranks, spent = {}, 0
    for id in pairs(t.nodes) do
        local info = C_Traits.GetNodeInfo(config, id)
        local r = info and Plain(info.ranksPurchased) or 0
        if r > 0 then ranks[id] = r; spent = spent + r end
    end
    ranksOf[config] = { stamp = T.stamp, ranks = ranks, spent = spent }
    return ranks, spent
end

function T.Free(config, spent)
    local list = C_Traits.GetTreeCurrencyInfo and C_Traits.GetTreeCurrencyInfo(config, T.Tree().id, false)
    local q = list and list[1] and Plain(list[1].quantity)
    if q then return q end
    return math.max(0, (Plain(UnitLevel("player")) or 0) - FIRST + 1 - spent)
end

function T.Next(build, ranks, many)
    local nodes, want, todo, out = T.Tree().nodes, {}, {}, {}
    for _, id in ipairs(build.order) do
        want[id] = (want[id] or 0) + 1
        if nodes[id] and want[id] > (ranks[id] or 0) then todo[#todo + 1] = nodes[id] end
    end
    local left, st = #todo, StateOf(ranks)
    while #out < many do
        local at
        for i, n in ipairs(todo) do if not T.Why(st, n) then at = i break end end
        if not at then break end
        local n = table.remove(todo, at)
        Take(st, n)
        out[#out + 1] = { node = n, rank = st.ranks[n.id], level = FIRST - 1 + st.total }
    end
    return out, left
end

-- Your points a build doesn't have: { [nodeID] = how many }, and all of them together.
function T.Extra(build, ranks)
    local want, extra, sum = {}, {}, 0
    for _, id in ipairs(build.order) do want[id] = (want[id] or 0) + 1 end
    for id, r in pairs(ranks) do
        local over = r - (want[id] or 0)
        if over > 0 then extra[id] = over; sum = sum + over end
    end
    return extra, sum
end

function T.Status(build, group)
    local config = T.Config(group)
    local ranks, spent = T.Current(config)
    if not ranks then return nil end
    local free = T.Free(config, spent)
    local nxt, left = T.Next(build, ranks, 5)
    local extra, sum = T.Extra(build, ranks)
    return { config = config, ranks = ranks, spent = spent, free = free, next = nxt, left = left, extra = extra, off = sum }
end

function T.Words(s)
    if s.left == 0 then return s.off > 0 and "You have all of it, and more." or "You have all of it." end
    if s.off == 0 then return Count(s.left, "point") .. " to go." end
    local short = s.left - (POINTS - s.spent)
    return ("%s of yours %s not in it.%s"):format(Count(s.off, "point"), s.off == 1 and "is" or "are",
        short > 0 and " You'd have to reset your talents to finish it." or "")
end

-- The next points go into the game's own talent window as changes, up to what you have to
-- spend. Nothing is spent until its Apply is pressed. Returns how many, or nil and why.
function T.CanStage(build, group)
    local C = C_Traits
    if not (C and C.PurchaseRank and C.CanPurchaseRank and C.ConfigHasStagedChanges and C.RollbackConfig) then return nil, "this client can't do that" end
    if InCombatLockdown() then return nil, "not in combat" end
    if group ~= T.Group() then return nil, "switch to those talents first" end
    local s = T.Status(build, group)
    if not s then return nil, "your talents haven't loaded yet" end
    if C.ConfigHasStagedChanges(s.config) then return nil, "you already have changes waiting: apply or undo them first" end
    local list = s.free > 0 and T.Next(build, s.ranks, s.free) or {}
    if #list == 0 then return nil, s.free > 0 and "the build has nothing left to take" or "you have no points to spend" end
    return list, s.config
end
function T.Stage(build, group)
    local list, config = T.CanStage(build, group)
    if not list then return nil, config end
    for _, p in ipairs(list) do
        if not (C_Traits.CanPurchaseRank(config, p.node.id, p.node.entry) and C_Traits.PurchaseRank(config, p.node.id)) then
            C_Traits.RollbackConfig(config)
            Touch()
            return nil, "the game wouldn't take " .. T.Name(p.node) .. ", so nothing was changed"
        end
    end
    Touch()
    return #list
end

---------------------------------------------------------------------------
-- Builds
---------------------------------------------------------------------------
local function All() M.db.builds = M.db.builds or {} return M.db.builds end
function T.Changed() Touch(); if T.Redraw then T.Redraw() end; if followed.active then followed:Draw() end end

function T.List()
    local out, class = {}, T.Class()
    for _, b in ipairs(All()) do if b.class == class then out[#out + 1] = b end end
    table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
    return out
end
function T.Get(id)
    for _, b in ipairs(All()) do if b.id == id and b.class == T.Class() then return b end end
end
function T.Named(name)
    for _, b in ipairs(T.List()) do if b.name:lower() == name:lower() then return b end end
end
local function CleanName(name)
    name = strtrim(type(name) == "string" and name:gsub("[|%c]", "") or "")
    if #name > NAME_MAX then name = strtrim((name:sub(1, NAME_MAX):gsub("[\192-\255][\128-\191]*$", ""))) end
    return name ~= "" and name or nil
end
local function CleanNotes(text)
    text = strtrim(type(text) == "string" and text:gsub("|", ""):gsub("[^%C\n]", "") or "")
    if #text > NOTES_MAX then text = text:sub(1, NOTES_MAX):gsub("[\192-\255][\128-\191]*$", "") end
    return text ~= "" and text or nil
end

function T.Add(name, order, notes)
    name = CleanName(name) or "New build"
    local base, n = name, 2
    while T.Named(name) do name = base .. " " .. n; n = n + 1 end
    M.db.nextBuild = (M.db.nextBuild or 0) + 1
    local b = { id = M.db.nextBuild, name = name, class = T.Class(), order = order or {}, notes = CleanNotes(notes), t = time() }
    table.insert(All(), b)
    T.Changed()
    return b
end
function T.SaveMine(name)
    local ranks, spent = T.Current()
    if not ranks then return nil, "your talents haven't loaded yet" end
    if spent == 0 then return nil, "you haven't spent any points yet" end
    return T.Add(name or "My talents", (T.Order(ranks)))
end
function T.Rename(b, name)
    name = CleanName(name)
    if not name then return nil, "type the new name in the box at the top first" end
    local other = T.Named(name)
    if other and other ~= b then return nil, "there's already a build with that name" end
    b.name = name
    T.Changed()
    return true
end
function T.SetNotes(b, text) b.notes = CleanNotes(text); T.Changed() end
function T.SetOrder(b, order) b.order, b.t = order, time(); T.Changed() end
function T.Delete(b)
    for i, x in ipairs(All()) do if x == b then table.remove(All(), i) break end end
    for g, id in pairs(M.char.follow or {}) do if id == b.id then M.char.follow[g] = nil end end
    T.Changed()
end
function T.Split(b)
    local spent, t = { 0, 0, 0 }, T.Tree()
    for _, id in ipairs(b.order) do
        local n = t and t.nodes[id]
        if n then spent[n.tree] = (spent[n.tree] or 0) + 1 end
    end
    return table.concat(spent, "/")
end

function T.Followed(group)
    local id = M.char.follow and M.char.follow[group or T.Group()]
    return id and T.Get(id) or nil
end
function T.Follow(b, group)
    group = group or T.Group()
    M.char.follow, M.char.followOff = M.char.follow or {}, M.char.followOff or {}
    M.char.follow[group] = b and b.id or nil
    local s = b and T.Status(b, group)
    M.char.followOff[group] = s and s.off or nil
    T.Changed()
end

---------------------------------------------------------------------------
-- As text: ours, with the order and notes, and the game's, which has neither.
-- The game's is described at the top of Blizzard_ClassTalentImportExport.lua: 8 bits version,
-- 16 bits specialization, 128 bits tree hash (all 0 = don't check), then for each talent of
-- C_Traits.GetTreeNodes: taken? bought? part of its ranks? (6 bits: how many) a choice? (2 bits:
-- which). Bits go in lowest first, six to a base64 character (ExportUtil.lua).
---------------------------------------------------------------------------
function T.Export(b)
    return CF.Profiles.Pack(TAG, { name = b.name, class = b.class, order = b.order, notes = b.notes })
end

local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function Hash(id)
    local h = C_Traits.GetTreeHash and C_Traits.GetTreeHash(id)
    return h and #h == 16 and h or nil
end
function T.GameText(b)
    local t = T.Tree()
    local version = C_Traits and C_Traits.GetLoadoutSerializationVersion and C_Traits.GetLoadoutSerializationVersion()
    if not t or not version then return nil end
    local order, left, st = T.Repair(b.order)
    if #order == 0 or #left > 0 then return nil end
    local out, value, bits = {}, 0, 0
    local function Add(width, v)
        for _ = 1, width do
            if v % 2 == 1 then value = value + 2 ^ bits end
            v, bits = math.floor(v / 2), bits + 1
            if bits == 6 then out[#out + 1] = CHARS:sub(value + 1, value + 1); value, bits = 0, 0 end
        end
    end
    Add(8, version)
    Add(16, SPEC[T.Class()])
    local hash = Hash(t.id)
    for i = 1, 16 do Add(8, hash and hash[i] or 0) end
    for _, id in ipairs(t.ids) do
        local r = st.ranks[id] or 0
        Add(1, r > 0 and 1 or 0)
        if r > 0 then
            Add(1, 1)
            local part = r < t.nodes[id].max
            Add(1, part and 1 or 0)
            if part then Add(6, r) end
            Add(1, 0)
        end
    end
    if bits > 0 then out[#out + 1] = CHARS:sub(value + 1, value + 1) end
    return table.concat(out)
end

local DAMAGED = "The text is damaged or cut off. Copy all of it and try again."
-- Returns the ranks, or nil and why.
function T.ReadGameText(text)
    local t = T.Tree()
    local version = C_Traits and C_Traits.GetLoadoutSerializationVersion and C_Traits.GetLoadoutSerializationVersion()
    if not t or not version then return nil, "Your talents haven't loaded yet. Try again in a moment." end
    if #text > 2000 or #text * 6 < 152 or text:find("[^%w%+/]") then return nil, "That isn't a talent build." end
    local at, total = 0, #text * 6
    local function Get(width)
        if at + width > total then return nil end
        local v = 0
        for i = 0, width - 1 do
            local c = CHARS:find(text:sub(math.floor(at / 6) + 1, math.floor(at / 6) + 1), 1, true) - 1
            if math.floor(c / 2 ^ (at % 6)) % 2 == 1 then v = v + 2 ^ i end
            at = at + 1
        end
        return v
    end
    if Get(8) ~= version then return nil, "That's from another version of the game, or it isn't a talent build." end
    if Get(16) ~= SPEC[T.Class()] then return nil, "That build is for another class." end
    local hash, any, same = Hash(t.id), false, true
    for i = 1, 16 do
        local v = Get(8)
        any = any or v ~= 0
        same = same and (not hash or hash[i] == v)
    end
    if any and not same then return nil, "That build was made for an older version of these talents." end
    local ranks = {}
    for _, id in ipairs(t.ids) do
        local taken = Get(1)
        if not taken then return nil, DAMAGED end
        if taken == 1 and Get(1) == 1 then
            local n = t.nodes[id]
            local r, part = n and n.max, Get(1)
            if part == 1 then r = Get(6) end
            local choice = Get(1)
            if choice == 1 then choice = Get(2) end
            if not choice or not r or not n or r < 1 or r > n.max then return nil, DAMAGED end
            ranks[id] = r
        end
    end
    if total - at >= 6 or not next(ranks) then return nil, DAMAGED end
    return ranks
end

local function Whole(v, from, to) return type(v) == "number" and v % 1 == 0 and v >= from and v <= to end
-- Somebody else's text. Returns name, order, notes and a remark; or nil and why.
function T.Read(text)
    text = (text or ""):gsub("%s+", "")
    if text == "" then return nil, "Paste the text first." end
    if not T.Tree() then return nil, "Your talents haven't loaded yet. Try again in a moment." end
    if not text:find(":", 1, true) then
        local ranks, why = T.ReadGameText(text)
        if not ranks then return nil, why end
        local order, left = T.Order(ranks)
        if #left > 0 then return nil, "The points in it don't add up to talents you can have." end
        return "Imported", order, nil, "It came without an order, so this one is ours: the biggest tree first."
    end
    local t, why = CF.Profiles.Unpack(TAG, text)
    if why == "kind" then return nil, "That isn't a talent build." end
    if not t or type(t.order) ~= "table" or type(t.class) ~= "string" then return nil, DAMAGED end
    if t.class ~= T.Class() then return nil, "That build is for another class." end
    local order, out = {}, 0
    for i = 1, POINTS do
        local id = t.order[i]
        if id == nil then break end
        if Whole(id, 1, 1e8) and T.Tree().nodes[id] then order[#order + 1] = id else out = out + 1 end
    end
    local fixed, left = T.Repair(order)
    out = out + #left
    if #fixed == 0 then return nil, "There are no points in it." end
    return CleanName(t.name) or "Imported", fixed, CleanNotes(t.notes),
        out > 0 and Count(out, "point") .. " in it can't be taken and " .. (out == 1 and "was" or "were") .. " left out." or nil
end
function T.Import(text)
    local name, order, notes, remark = T.Read(text)
    if not name then return nil, order end
    return T.Add(name, order, notes), remark
end

---------------------------------------------------------------------------
-- Features
---------------------------------------------------------------------------
T.feature = CF:NewFeature("training", {
    key = "builds", label = "Talent builds", page = "talents", group = "Builds",
    tip = "Plan talents on your class's trees at any level without spending anything, with the level each point comes at. "
        .. "Save the talents you have, compare them, and share builds as text.",
    options = {
        { label = "Open the planner", kind = "button", width = 140, click = function() T.Open() end, when = function(f) return f.active end },
    },
    Disable = function() if T.Close then T.Close() end end,
})

local function PointText(p) return ("%s %d/%d"):format(T.Name(p.node), p.rank, p.node.max) end
T.PointText = PointText

local function DrawSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.5, function() f.soon = nil; f:Draw(); f:Check() end)
end

followed = CF:NewFeature("training", {
    key = "followed", label = "Follow a build", page = "talents", group = "Builds",
    tip = "Pick a build in the planner, one for each of your two talent groups. You're told what to take when you level up, "
        .. "and warned when your talents have moved away from it.",
    options = {
        { label = "Choose a build", kind = "button", width = 130, click = function() T.Open() end, when = function(f) return f.active end },
        { key = "alert", label = "Tell me what to take when I level up", default = true },
        { key = "warn", label = "Warn me when my talents leave the build", default = true },
        { key = "line", label = "Line with the next talent", kind = "choice", default = "points",
          choices = { { "points", "With points to spend" }, { "always", "Always" }, { "never", "Never" } } },
        { key = "size", label = "Text size", kind = "stepper", min = 10, max = 32, step = 1, big = 4, default = 15,
          when = function(f) return f:Opt("line") ~= "never" end },
    },
    events = {
        PLAYER_ENTERING_WORLD = DrawSoon, PLAYER_TALENT_UPDATE = DrawSoon, TRAIT_CONFIG_UPDATED = DrawSoon,
        TRAIT_TREE_CURRENCY_INFO_UPDATED = DrawSoon, PLAYER_REGEN_ENABLED = DrawSoon,
        PLAYER_REGEN_DISABLED = function(f) f.text:Clear() end,
        PLAYER_LEVEL_UP = function(f)
            DrawSoon(f)
            if f:Opt("alert") then f:After(1.5, function() f:Tell() end) end      -- the point is there a moment later
        end,
        ACTIVE_TALENT_GROUP_CHANGED = function(f)
            DrawSoon(f)
            f:After(1, function()
                local b, group = T.Followed(), T.Group()
                if group == f.talents then return end
                f.talents = group
                local set = b and T.BarSet(b)
                if b then Say(("following %s with these talents.%s"):format(b.name, set and (" Its bar set: /cf bars load " .. set.name) or "")) end
            end)
        end,
    },
    Enable = function(f)
        f.soon, f.talents = nil, T.Group()
        f.text = f.text or D.Text("training.nextTalent", { label = "Next talent", point = { "TOP", "TOP", 0, -250 }, size = 15,
            width = 300, active = function() return f.active and f:Opt("line") ~= "never" end })
        f.text:SetSizeOf(f:Opt("size"))
        DrawSoon(f)
    end,
    Changed = function(f) f.text:SetSizeOf(f:Opt("size")); f:Draw() end,
    Disable = function(f) f.text:Clear() end,
})

function followed:Draw()
    local b, how = T.Followed(), self:Opt("line")
    local s = b and how ~= "never" and not InCombatLockdown() and T.Status(b)
    local p = s and s.next[1]
    if not p or how == "points" and s.free < 1 then return self.text:Clear() end
    local tail = s.free > 1 and ("  (%d points to spend)"):format(s.free) or s.free == 1 and "" or "  at level " .. p.level
    self.text:Say("Next talent: " .. PointText(p) .. tail, 0.4, 0.8, 1)
end

function followed:Tell()
    local b = T.Followed()
    local s = b and T.Status(b)
    if not s or s.free < 1 or #s.next == 0 then return end
    local names = {}
    for i = 1, math.min(s.free, 2, #s.next) do names[i] = PointText(s.next[i]) end
    CF.Alerts.Show({ key = "training.talent", text = "Talent: " .. table.concat(names, ", then "), icon = T.Icon(s.next[1].node), seconds = 8 })
end

function followed:Check()
    local group = T.Group()
    local b = T.Followed(group)
    local s = b and T.Status(b, group)
    -- Points being tried out in the talent window aren't yours yet.
    if not s or C_Traits.ConfigHasStagedChanges and C_Traits.ConfigHasStagedChanges(s.config) then return end
    M.char.followOff = M.char.followOff or {}
    local before = M.char.followOff[group] or 0
    M.char.followOff[group] = s.off
    if s.off <= before or s.left == 0 or not self:Opt("warn") then return end
    local names, nodes = {}, T.Tree().nodes
    for id, n in pairs(s.extra) do if nodes[id] then names[#names + 1] = T.Name(nodes[id]) .. (n > 1 and " x" .. n or "") end end
    table.sort(names)
    CF.Alerts.Show({ key = "training.off", text = "Your talents left the build " .. b.name, color = { 1, 0.7, 0.2 }, seconds = 6 })
    Say(("not in %s: %s. %s"):format(b.name, table.concat(names, ", "), T.Words(s)))
end

-- The bar set a build names, while bar sets are on (Bars & macros).
function T.BarSets()
    local f = CF:Feature("bars", "barSets")
    return f and f.active and CF.Bars.Sets or nil
end
function T.BarSet(b)
    local S = b.barset and T.BarSets()
    return S and S.Get(b.barset) or nil
end
