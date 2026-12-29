-- before: ConvrgeForeverDB = { modules = { crafts = true, map = false, loot = false, stash = false } }
-- Recipes: the data is whole, what a profession window, trainer and vendor say wins over it, and
-- the recipe window lists and filters.
local CF = CF_NS
local profs = { { 171, 60, 75 } }         -- { skill line, rank, cap }
GetProfessions = function() local t = {} for i = 1, #profs do t[i] = i end return unpack(t, 1, 6) end
GetProfessionInfo = function(i) local p = profs[i]; if p then return "Prof " .. p[1], 1, p[2], p[3], 1, 0, p[1], 0 end end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(12)
local K, M = CF.Crafts, CF.modules.crafts
local function is(a, b, what) assert(a == b, (what or "") .. ": " .. tostring(a) .. " instead of " .. tostring(b)) end

-- Every recipe of the data is usable.
local total = 0
for _, line in ipairs(K.LINES) do
    local list, last = K.List(line), 0
    assert(#list > 5, "no recipes for " .. line)
    for _, r in ipairs(list) do
        total = total + 1
        assert(r.id and r.line == line and r.name and #r.reagents > 0 and r.learn >= last, "recipe " .. r.id)
        assert(r.yellow and r.green >= r.yellow and r.grey >= r.green, "points of " .. r.id)
        for _, s in ipairs(r.sources) do
            assert(s.kind, "source of " .. r.id)
            for _, p in ipairs(s.who or {}) do assert(p.name and p.map and p.x >= 0 and p.x <= 1 and p.y <= 1 and p.side:match("^[AHB]$"), "people of " .. r.id) end
        end
        last = r.learn
    end
end
assert(total > 1000, total .. " recipes")
is(K.Get(1), nil)

-- Elixir of Minor Strength: known facts
local r = K.Get(2329)
is(r.line, 171); is(r.item, 2454); is(r.yellow, 55); is(r.grey, 95); is(r.green, 75)
is(#r.reagents, 3); assert(#K.ByItem(2454) == 1 and K.ByItem(2454)[1] == r)
is(K.Color(r, 30), "orange"); is(K.Color(r, 60), "yellow"); is(K.Color(r, 80), "green"); is(K.Color(r, 95), "grey")
is(K.Chance(r, 30), 1); is(K.Chance(r, 75), 0.5); is(K.Chance(r, 95), 0)
is(K.List(2937), K.List(171))
is((select(2, K.Rank(171))), 75); is(K.Rank(164), nil); is(K.Mine()[1], 171)

-- Not seen yet, then the window is opened.
is(K.Known(2329), nil); is(K.Known(2660), false, "another profession")
local changed = 0
K.OnChange(function() changed = changed + 1 end)
local infos = { [2329] = { learned = true, maxTrivialLevel = 95 }, [2330] = false, [9000001] = { learned = false, maxTrivialLevel = 210, name = "Brand New Potion" } }
infos[7183] = { learned = false, maxTrivialLevel = 100 }
local function Slots(...)
    local out = {}
    for _, g in ipairs({ ... }) do out[#out + 1] = { required = true, reagents = { { itemID = g[1] } }, quantityRequired = g[2] } end
    return out
end
local own = {}
for _, g in ipairs(r.reagents) do own[#own + 1] = g end
C_TradeSkillUI = C_TradeSkillUI or {}
assert(not (M.char.known or {})[171])
local U = C_TradeSkillUI
U.IsTradeSkillLinked = function() return T.linked end
U.GetBaseProfessionInfo = function() return { professionID = 171 } end
U.GetAllRecipeIDs = function() return { 2329, 7183, 9000001 } end
U.GetRecipeInfo = function(id) return infos[id] end
U.GetRecipeSchematic = function(id)
    if id == 2329 then return { outputItemID = 2454, quantityMin = 1, quantityMax = 1, reagentSlotSchematics = Slots(unpack(own)) } end
    if id == 7183 then return { outputItemID = 5997, quantityMin = 2, quantityMax = 2, reagentSlotSchematics = Slots({ 765, 3 }, { 3371, 1 }) } end
    return { outputItemID = 777, quantityMin = 1, quantityMax = 1, reagentSlotSchematics = Slots({ 765, 1 }) }
end
CF.On("TEST", function() end)
T.linked = true
T.fire("TRADE_SKILL_SHOW"); T.run(2)
is(K.Seen(171), false, "somebody else's window")
T.linked = false
T.fire("TRADE_SKILL_LIST_UPDATE"); T.run(2)
if K.Seen(171) then
    assert(K.Known(2329) and K.Known(7183) == false)
    assert(changed > 0, "nobody was told")
    is(M.db.recipes[2329], nil, "the same as the data")
    local d = K.Get(7183)
    is(d.makes, 2); is(d.grey, 100); is(d.reagents[1][2], 3)
    local n = K.Get(9000001)
    assert(n and n.new and n.guess and n.item == 777 and K.ByItem(777)[1] == n and K.Chance(n, 50) == nil and K.Color(n, 50) == "?" and K.Color(n, 210) == "grey")
else error("the window wasn't read") end
T.fire("NEW_RECIPE_LEARNED", 7183); T.run(1)
is(K.Known(7183), true)
T.fire("NEW_RECIPE_LEARNED", SECRET)

-- What things cost.
is(K.Unit(3371) and select(2, K.Unit(3371)), "vendor", "vials come from vendors")
local cost, unknown = K.Cost(r)
is(#unknown, 2)
CF.Items.AddPrices("Test", function(id) return id ~= 3371 and 10 or nil end)
cost, unknown = K.Cost(r, 2)
is(#unknown, 0); assert(cost > 40)
is(K.Value(r), 10)
C_Item.GetItemCount = function(_, bank) return bank and 7 or 3 end
local bags, bank, others = K.Have(765)
is(bags, 3); is(bank, 4); is(others, 0)

-- Favorites
K.SetFavorite(2329, true); assert(K.IsFavorite(2329) and M.db.favorites[2329])
K.SetFavorite(2329, false); assert(not K.IsFavorite(2329))

-- A trainer: its price and skill win, and whoever teaches something nobody was known for is kept.
T.map, T.pos = 1411, { 0.5, 0.4 }
local realName = UnitName
UnitName = function(u) if u == "npc" then return "Trainer Tess" end return realName(u) end
IsTradeskillTrainer = function() return true end
GetTrainerServiceSkillLine = function() return "Alchemy" end
GetNumTrainerServices = function() return 2 end
GetTrainerServiceInfo = function(i) if i == 1 then return K.Get(2329).name, "available" end return "Another purchase", "available" end
GetTrainerServiceCost = function() return 1234 end
GetTrainerServiceSkillReq = function() return "Alchemy", 5, true end
U.GetTradeSkillDisplayName = nil
T.fire("TRAINER_SHOW"); T.run(1)
is(K.Get(2329).learn, 5)
is(M.db.recipes[2329].cost, 1234)

-- A vendor: a recipe that was only known to be an item, and a reagent's price.
local lone, item
for _, line in ipairs(K.LINES) do
    for _, x in ipairs(K.List(line)) do
        local s = x.sources[1]
        if #x.sources == 1 and s.kind == "item" and not lone then lone, item = x, s.item end
    end
end
assert(lone, "no recipe with only an item")
GetMerchantNumItems = function() return 2 end
GetMerchantItemID = function(i) return i == 1 and item or 888888 end
C_MerchantFrame = { GetItemInfo = function(i) return { price = i == 1 and 5000 or 100, stackCount = i == 1 and 1 or 5, numAvailable = -1 } end }
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, id == item and 9 or 7, 0 end
UnitFactionGroup = function(u) if u == "npc" then return nil end return "Horde", "Horde" end
T.fire("MERCHANT_SHOW"); T.run(1)
is(M.db.sold[888888], 20); is(K.Unit(888888), 10, "the auction house is cheaper")
local v = lone.sources[#lone.sources]
assert(v.kind == "vendor" and v.cost == 5000 and v.who[1].name == "Trainer Tess" and v.who[1].map == 1411 and v.who[1].side == "B" and not v.old)
assert(#K.Reachable(lone) > 0)

-- The window
CF:Feature("crafts", "recipeWindow"):Set(true)
K.OpenRecipes(171)
local win = ConvrgeForeverRecipes
assert(win:IsShown() and #win.list.data == #K.List(171))
for _, row in ipairs(win.list.rows) do if row.item then row:GetScript("OnEnter")(row) end end
win.search:SetText(""); K.OpenRecipes(171, "9000001")
is(#win.list.data, 1); is(win.list.data[1].recipe.id, 9000001)
is(#K.Search({ line = 171, text = "", show = "known" }), 2)
local now, later = K.Search({ line = 171, text = "", show = "now" }), K.Search({ line = 171, text = "", show = "later" })
assert(#now > 0 and #later > #now)
for _, x in ipairs(now) do assert(x.learn <= 60 and not K.Known(x.id)) end
assert(#K.Search({ line = 0, text = "", show = "all" }) >= total)
K.OpenRecipes(171, "")
win.list.rows[1]:Click("RightButton"); assert(K.IsFavorite(win.list.rows[1].item.recipe.id))
T.userWaypoint = nil
for _, row in ipairs(win.list.rows) do if row.item then row:Click("LeftButton") end end
assert(T.userWaypoint, "a click led nowhere")
SlashCmdList.CONVRGEFOREVER("recipes"); assert(not win:IsShown())
SlashCmdList.CONVRGEFOREVER("recipes strength"); assert(win:IsShown())

-- Giving a profession up forgets its recipes.
profs = { { 164, 1, 75 } }
T.fire("SKILL_LINES_CHANGED"); T.run(1)
is(K.Seen(171), false); is(K.Known(2329), false)
for _, line in ipairs({ 171, 182, 356 }) do
    local last = 0
    for _, x in ipairs(K.Ranks(line)) do assert(x.cap > last and x.cost and x.skill); last = x.cap end
    assert(last >= 225, "ranks of " .. line)
end
