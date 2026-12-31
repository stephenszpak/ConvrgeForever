-- Journal: PvP gear, what it asks for and what it costs. The window's PvP tab and Find Loot show it (DungeonWindow.lua).
-- What there is comes from PvPData.lua (tools/pvp_gear.py); stats and what an item is to you are Best's. Works with no
-- feature on.
--
--   J.PvPGroups()        { { key, name, about, where, rows = { row, ... } }, ... }: the blue set, the epic set, weapons, accessories, then
--                        the battlegrounds' reputations. Only what your side can have, and of what comes in several
--                        versions none you've outgrown. Don't change what you get
--   J.PvPItem(itemID)    its row, or nil when it isn't PvP gear your side can have:
--                        { id, group, honor, mark ("W", "B", "V", "D"), marks, rank, standing (4 friendly to 7 exalted),
--                        seal = true (an epic: a blue piece and a seal), twin = the same thing's second item ID, order }
--   J.PvPNeeds(row)      "Rank 13", "WSG Honored", or nil when the level is all it asks for
--   J.PvPCost(row, long) "9,000 + 15 AV", or in full; nil for what's sold for gold

local _, CF = ...
local J, Plain, D = CF.Journal, CF.Plain, CF.PVP_GEAR

local GROUPS = {
    { key = "b", name = "Blue Set", about = "Honor and marks" },
    { key = "e", name = "Epic Set", about = "Rank 8 to 13" },
    { key = "w", name = "Weapons", about = "Rank 14" },
    { key = "o", name = "Accessories", about = "Rank 2 to 4" },
    { key = "W", name = "Warsong Gulch", short = "WSG", A = "Silverwing Sentinels", H = "Warsong Outriders" },
    { key = "B", name = "Arathi Basin", short = "AB", A = "The League of Arathor", H = "The Defilers" },
    { key = "V", name = "Alterac Valley", short = "AV", A = "Stormpike Guard", H = "Frostwolf Clan" },
    { key = "D", name = "Darkspear Islands", short = "DI", A = "Theramore Expeditionary Force", H = "Darkspear Raiders" },
}
local HALL = { A = "Champions' Hall, Stormwind", H = "the Hall of Legends, Orgrimmar" }
local STANDING = { [4] = "Friendly", [5] = "Honored", [6] = "Revered", [7] = "Exalted" }

local groups, byID, byKey, builtFor, builtAt

local function Side()
    local side = Plain((UnitFactionGroup("player")))
    return side == "Alliance" and "A" or side == "Horde" and "H" or nil      -- nil: not known yet
end

local function Build()
    local side, level = Side(), Plain(UnitLevel("player"))
    level = type(level) == "number" and level or 1
    if groups and builtFor == side and builtAt == level then return end
    groups, byID, byKey, builtFor, builtAt = {}, {}, {}, side, level
    for n, g in ipairs(GROUPS) do
        local where
        if g.short then
            where = side and "Sold for gold by the " .. g[side]:gsub("^The ", "") .. " quartermaster" or "Sold for gold by the battleground's quartermaster"
        elseif g.key == "e" then where = "Trade a blue piece and its Emboldened Seal" .. (side and " in " .. HALL[side] or "")
        else where = "Sold for Honor" .. (side and " in " .. HALL[side] or "") end
        groups[n] = { key = g.key, name = g.name, about = g.about or side and g[side] or "Reputation", where = where, rows = {} }
        byKey[g.key] = groups[n]
        byKey[g.key].n, byKey[g.key].short = n, g.short
    end
    for _, line in ipairs(D.ITEMS) do
        local kind, whose, key, ids = strsplit("~", line)
        if whose == "" or not side or whose == side then
            local g = byKey[kind]
            for id, better in ids:gmatch("(%d+)>?(%d*)") do
                id, better = tonumber(id), tonumber(better)
                local row = { id = id, group = g, twin = D.TWIN[id] }
                if g.short then row.standing = tonumber(key)
                elseif kind == "e" then
                    local honor, rank = strsplit("~", D.SEAL[key])
                    row.honor, row.rank, row.seal = tonumber(honor), tonumber(rank), true
                else
                    local honor, mark, marks = D.COST[key]:match("^(%d+)~(%a?)(%d*)$")
                    row.honor, row.mark, row.marks = tonumber(honor), mark ~= "" and mark or nil, tonumber(marks)
                    if kind ~= "b" then row.rank = D.RANK[key] end
                end
                row.order = g.n * 100 + (row.standing or row.rank or 0)
                byID[id] = row
                if not better or better > level then g.rows[#g.rows + 1] = row end
                if row.twin then byID[row.twin] = row end
            end
        end
    end
end

function J.PvPGroups() Build(); return groups end
function J.PvPItem(id) Build(); return byID[id] end

function J.PvPNeeds(row)
    if row.rank then return "Rank " .. row.rank end
    if row.standing then return row.group.short .. " " .. (_G["FACTION_STANDING_LABEL" .. (row.standing + 1)] or STANDING[row.standing]) end
end

local function Big(n) return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n) end
function J.PvPCost(row, long)
    if not row.honor then return nil end
    local bg = row.mark and byKey[row.mark]
    if not long then return Big(row.honor) .. (bg and " + " .. row.marks .. " " .. bg.short or row.seal and " + blue" or "") end
    return Big(row.honor) .. " Honor" .. (bg and (" and %d %s Marks of Honor"):format(row.marks, bg.name)
        or row.seal and " for the seal, and the blue piece for that slot" or "")
end
