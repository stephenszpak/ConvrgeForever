-- before: ConvrgeForeverDB = { modules = { best = true } }
-- The list of gear: well-known pieces are there and are taken apart right.
local X = CF_NS.Best
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local it = assert(X.Item(18814))
assert(it.name == "Choker of the Fire Lord" and it.slot == 2 and it.quality == 4 and it.need == 60 and it.soulbound)
local s = X.ItemStats(it)
assert(s.STA == 7 and s.INT == 7 and s.DMG == 34 and s.HEAL == 34 and not s.unknown)
assert(X.Item(1) == nil and X.Item(1) == nil and X.Item(nil) == nil and X.Item("x") == nil)
it = assert(X.Item(19019)); assert(it.hand == "one" and it.type == X.WEAPONS.SWORD and it.slot == 16)
s = X.ItemStats(it); assert(s.speed == 1.9 and s.dps > 41 and s.unknown[1]:find("^Chance on hit"))
it = assert(X.Item(16733), "Spaulders of Valor: ItemSparse lacks it, the tooltips have it")
assert(it.type == "plate" and it.slot == 3 and it.set)
local set = X.Set(it.set); assert(#set.pieces == 8 and #set.bonus >= 3, #set.pieces)
assert(X.Set(999999) == nil)
-- Every slot can be gone through, each item once, and what it says about itself holds
local seen, n = {}, 0
for _, slot in ipairs({ 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 13, 15, 16, 18 }) do
    local here = 0
    X.EachItem(slot, function(i)
        assert(not seen[i.id] and i.slot == slot and i.name ~= "" and i.level > 0 and i.quality >= 2 and i.about >= 1 and i.about <= 60, i.id)
        assert(not i.name:lower():find("^test") and not i.name:find("^%d+ Epic"), i.name)
        X.ItemStats(i); seen[i.id] = true; here, n = here + 1, n + 1
        if i.set then X.Set(i.set) end
    end)
    assert(here > 60, slot)
end
assert(n > 4500, n)
local held, one = 0, 0
X.EachItem(17, function(i) if i.hand == "one" then one = one + 1 elseif i.hand == "shield" or i.hand == "held" or i.hand == "off" then held = held + 1 else error(i.id) end end)
assert(held > 100 and one > 200)
local a, b = 0, 0; X.EachItem(11, function() a = a + 1 end); X.EachItem(12, function() b = b + 1 end); assert(a == b)
