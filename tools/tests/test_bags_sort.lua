-- before: ConvrgeForeverDB = { modules = { bags = true } }; T.GameBags()
-- Sorting: the right order, nothing lost, and it stops when it should.
local CF, G = CF_NS, CF_NS.Bags
local f = CF:Feature("bags", "sorting")
local items = {
    [1] = { "Silk", 1, 7, 5, "", 20 }, [2] = { "Bread", 1, 0, 5, "", 20 }, [3] = { "Sword", 3, 2, 7, "INVTYPE_WEAPON", 1, 40, 1 },
    [4] = { "Axe", 2, 2, 0, "INVTYPE_WEAPON", 1, 50, 1 }, [5] = { "Tooth", 0, 15, 0, "", 5 }, [6] = { "Shard", 1, 15, 0, "", 1, family = 4 },
    [7] = { "Soul pouch", 1, 1, 1, "INVTYPE_BAG", 1, family = 4 },
}
local function Fill()
    T.Bags(items, { [0] = { size = 8, { 5, 2 }, { 1, 15 }, { 6 }, { 3 }, { 1, 9 }, { 7 }, { 2, 3 }, { 4 } }, [1] = { size = 4, { 1, 20 } }, [2] = { size = 3, family = 4, [2] = { 6 } } })
    G.Dirty()
end
local function Show(bag) local t = {}; for s = 1, T.bags[bag].size do local i = T.bags[bag][s]; t[s] = i and i[1] .. "x" .. (i[2] or 1) or "-" end return table.concat(t, " ") end
local function Said(text) for _, l in ipairs(T.printed) do if l:find(text, 1, true) then return true end end return false end
Fill()
T.fire("PLAYER_LOGIN"); T.run(1)

-- Off: the game's own
G.Sort("bags")
assert(T.gameSorts == 1 and T.moves == 0)
f:Set(true)
G.Sort("bags"); T.run(20)
assert(not G.Sorting())
assert(Show(2) == "6x1 6x1 -", Show(2))
assert(Show(0) == "4x1 3x1 2x3 1x20 1x20 1x4 7x1 5x2" and Show(1) == "- - - -", Show(0) .. " | " .. Show(1))
local n = T.moves
G.Sort("bags"); T.run(2)
assert(T.moves == n, "sorted already")

-- From the other end, by quality
f:SetOpt("reverse", true); f:SetOpt("by", "QUALITY")
G.Sort("bags"); T.run(30)
assert(Show(1):match("3x1$") and Show(0):match("^%- "), Show(0) .. " | " .. Show(1))
f:SetOpt("reverse", false); f:SetOpt("by", "TYPE")

-- A slot with a padlock isn't touched, and the game's sort isn't used then
Fill()
local locked = G.Locked
G.Locked = function(b, s) return b == 0 and s == 1 end
f:SetOpt("how", "GAME")
G.Sort("bags"); T.run(20)
assert(T.gameSorts == 1 and Show(0) == "5x2 4x1 3x1 2x3 1x20 1x20 1x4 7x1", Show(0))
G.Locked = locked
G.Sort("bags")
assert(T.gameSorts == 2)
f:SetOpt("how", "OURS")

-- Combat, the cursor, a second click
Fill()
G.Sort("bags"); assert(G.Sorting() == "bags" and T.moves == 1)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.run(3)
assert(not G.Sorting() and T.moves == 1 and Said("you're in combat"))
G.Sort("bags"); assert(not G.Sorting())
T.combat = false
G.Sort("bags"); T.cursor = { "spell", 1 }; T.run(2)
assert(not G.Sorting() and Said("holding something")); T.cursor = nil
G.Sort("bags"); G.Sort("bags")
assert(not G.Sorting()); T.run(1)

-- The game doesn't move it: it gives up
local pick = C_Container.PickupContainerItem
Fill()
pick = C_Container.PickupContainerItem
C_Container.PickupContainerItem = function(b, s) if T.cursor then T.cursor = nil else T.cursor = { "item", T.bags[b][s][1] } end end
G.Sort("bags"); T.run(10)
assert(not G.Sorting() and Said("didn't move something"))

-- Something is always arriving: nothing is lost
Fill()
G.Sort("bags"); T.run(0.5)
for s = 1, 4 do if not T.bags[1][s] then T.Give(1, s, { 2, 5 }) break end end
T.run(20)
assert(not G.Sorting() and Show(0):find("2x8", 1, true), Show(0))
f:Set(false)
