-- before: ConvrgeForeverDB = { modules = { training = true, bars = true } }
-- Talent builds: the rules, orders, sharing, following, and what's laid over the talent window.
-- Three made-up trees. In each: rows 0-6; row n holds talents tree*100 + row*10 + col.
Enum.TraitEdgeType = { VisualOnly = 0, SufficientForAvailability = 2, RequiredForAvailability = 3 }
Constants = { TraitConsts = { VIEW_TRAIT_CONFIG_ID = -3 } }
local MAX = { { 5, 5 }, { 3, 2, 5 }, { 1, 5 }, { 5, 3 }, { 1, 5 }, { 5 }, { 1 } }
local ids, defs = {}, {}
for tr = 1, 3 do for row = 0, 6 do for col, max in ipairs(MAX[row + 1]) do
    local id = tr * 100 + row * 10 + col
    ids[#ids + 1] = id
    -- 10 off here and there, as in the game's own data
    defs[id] = { max = max, x = tr * 4000 + col * 600, y = 2130 + row * 600 - (id == 112 and 10 or 0), g = tr, edges = {} }
end end end
ids[#ids + 1] = 999; defs[999] = { max = 1, x = 0, y = 0, g = 77, edges = {} }      -- in none of the trees
defs[141].edges[1] = { targetNode = 161, type = 2 }       -- the last talent needs the one in row 4
defs[111].edges[1] = { targetNode = 121, type = 3 }

local level, group, config = 60, 1, { [1] = 11, [2] = 22 }
local ranks, staged, applied = { [11] = {}, [22] = {} }, {}, nil
local function Spent(c) local n = 0 for _, r in pairs(ranks[c] or {}) do n = n + r end return n end
UnitLevel = function() return level end
C_SpecializationInfo = { GetActiveSpecGroup = function() return group end, GetCombatConfigIDForSpecGroup = function(g) return config[g] end }
C_ClassTalents = { GetActiveConfigID = function() return config[group] end, GetTraitTreeForSpec = function(s) assert(s == 1489) return 1082 end,
    InitializeViewLoadout = function(s, l) assert(s == 1489 and l == 60); T.viewed = (T.viewed or 0) + 1 end }
C_Traits = {
    GetConfigInfo = function() return { treeIDs = { 1082 } } end,
    GetTreeNodes = function() return ids end,
    GetGroupDisplayInfoByTreeID = function() return { { groupID = 1, displayName = "One", icon = 1 }, { groupID = 2, displayName = "Two", icon = 2 }, { groupID = 3, displayName = "Three", icon = 3 } } end,
    GetNodeInfo = function(c, id)
        local d = defs[id]
        return { ID = id, posX = d.x, posY = d.y, maxRanks = d.max, groupIDs = { 500, d.g }, entryIDs = { id + 1000 },
            visibleEdges = d.edges, ranksPurchased = ranks[c] and ranks[c][id] or 0 }
    end,
    GetEntryInfo = function(_, e) return { definitionID = e + 1000 } end,
    GetDefinitionInfo = function(d) return { spellID = d } end,
    GetTraitDescription = function(e, r) return "Does " .. r end,
    GetTreeCurrencyInfo = function(c) return { { quantity = math.max(0, level - 9) - Spent(c) } } end,
    GetLoadoutSerializationVersion = function() return 2 end,
    GetTreeHash = function() local h = {} for i = 1, 16 do h[i] = i * 7 end return h end,
    ConfigHasStagedChanges = function(c) return staged[c] or false end,
    CanPurchaseRank = function(c, id, e) assert(e == id + 1000) return id ~= T.refuse end,
    PurchaseRank = function(c, id) assert(not T.combat); staged[c] = true; ranks[c][id] = (ranks[c][id] or 0) + 1; return true end,
    RollbackConfig = function(c) ranks[c], staged[c] = {}, nil; return true end,
}
C_Spell.GetSpellName = function(id) return "Talent " .. id - 2000 end

local CF = CF_NS
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(2)
local M, L = CF.modules.training, CF.Training.Talents
local function Of(...) local o = {} for i = 1, select("#", ...), 2 do local id, n = select(i, ...); for _ = 1, n do o[#o + 1] = id end end return o end
local function Same(a, b) assert(table.concat(a, ",") == table.concat(b, ","), table.concat(a, ",") .. " / " .. table.concat(b, ",")) end

-- The tree
local t = L.Tree()
assert(#t.trees == 3 and t.trees[2].name == "Two" and not t.nodes[999])
assert(t.nodes[111].row == 1 and t.nodes[112].row == 1 and t.nodes[161].row == 6 and t.nodes[113].col == 2)

-- Rules: rows, needed talents, full talents, 51 points
local out, left, st = L.Repair(Of(101, 5, 111, 3, 121, 1))
assert(#out == 8 and #left == 1 and L.Why(st, t.nodes[122]):find("10 points"))
assert(L.Why(st, t.nodes[101]):find("all its points"))
assert(L.Why(select(3, L.Repair(Of(101, 5, 102, 5))), t.nodes[121]):find("Talent 111"))
out, left = L.Repair(Of(111, 1, 101, 5)); Same(out, Of(101, 5, 111, 1))                      -- put where it can go
out, left = L.Repair(Of(101, 4, 111, 1)); assert(#out == 4 and #left == 1)
local full = Of(101, 5, 102, 5, 113, 5, 122, 5, 131, 5, 141, 1, 142, 4, 161, 1)
out, left = L.Repair(full); Same(out, full)
assert(L.Without(full, 141) == nil and select(2, L.Without(full, 141)):find("Talent 161 needs"))
assert(#L.Without(full, 161) == 30)
local big = Of(101, 5, 102, 5, 113, 5, 122, 5, 131, 5, 141, 1, 142, 5, 201, 5, 202, 5, 213, 5, 222, 5)
assert(#big == 51); out, left, st = L.Repair(big); assert(#left == 0 and L.Why(st, t.nodes[211]):find("51"))
-- Reordering
local order, at = L.Move(Of(101, 5, 102, 1, 113, 1), 6, 1); Same(order, Of(101, 5, 113, 1, 102, 1)); assert(at == 7)
assert(not L.Move(Of(101, 5, 113, 1), 6, -1), "it needs all five before it")
assert(not L.Move(Of(101, 5), 2, -1))

-- Your own, the biggest tree first
ranks[11] = { [201] = 2, [101] = 5, [111] = 1 }
L.Changed()
L.feature:Set(true)
local mine = L.SaveMine("Mine|r")
assert(mine.name == "Miner"); Same(mine.order, Of(101, 5, 111, 1, 201, 2))
assert(L.Split(mine) == "6/2/0")
assert(L.Add("Miner").name == "Miner 2" and not L.Rename(mine, "miner 2") and L.Rename(mine, "Mine"))
L.Delete(L.Named("Miner 2"))

-- Sharing
local text = L.Export(L.Add("Big one", full, "Take |cffff0000care\nand so on"))
local got, remark = L.Import(text)
assert(got.name == "Big one 2" and got.notes == "Take cffff0000care\nand so on" and not remark); Same(got.order, full)
local bad = CF.Profiles.Pack("CFT1", { name = {}, class = "SHAMAN", order = { 101, "x", 5e9, 101, 161, SHAMAN = 1 }, notes = 5 })
got, remark = L.Import(bad); assert(got.name == "Imported" and #got.order == 2 and not got.notes and remark:find("3 points"), remark)
assert(select(2, L.Import(CF.Profiles.Pack("CFT1", { class = "MAGE", order = { 101 } }))):find("another class"))
assert(not L.Import(CF.Profiles.Pack("CFB1", { class = "SHAMAN" })) and not L.Import(text:sub(1, -5)) and not L.Import(""))
for _, junk in ipairs({ { class = "SHAMAN" }, { class = 5, order = {} }, { class = "SHAMAN", order = {} } }) do assert(not L.Import(CF.Profiles.Pack("CFT1", junk))) end
-- The game's text, there and back
local b = L.Named("Big one")
local gt = L.GameText(b)
got, remark = L.Import(gt); assert(remark:find("order")); Same(got.order, full)
assert(L.GameText(got) == gt)
assert(not L.Import(gt:sub(1, -3)) and not L.Import(gt .. "AAAA") and not L.Import("B" .. gt:sub(2)))
assert(select(2, L.Import(gt:sub(1, 5) .. "QQ" .. gt:sub(8))):find("older version"))
for i = 1, 200 do L.Import(gt:sub(1, 27) .. gt:sub(28):gsub(".", function(c) return math.random() < 0.2 and "x" or c end)) end
for _, x in ipairs(L.List()) do if x.name:find("Imported") then L.Delete(x) end end

-- What's next, and leaving the build
ranks[11] = { [101] = 5 }; level = 16; L.Changed()
local s = L.Status(b)
assert(s.free == 2 and s.left == 26 and s.off == 0 and s.next[1].node.id == 102 and s.next[1].rank == 1 and s.next[1].level == 15)
local f = CF:Feature("training", "followed")
f:Set(true); L.Follow(b); T.run(1)
assert(f.text:IsShown() and f.text.text:GetText():find("Talent 102 1/5"), f.text.text:GetText())
T.fire("PLAYER_LEVEL_UP", 16); T.run(2)
assert(CF.Alerts.Up()[1].text == "Talent: Talent 102 1/5, then Talent 102 2/5")
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not f.text:IsShown()); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(f.text:IsShown())
T.printed = {}
ranks[11][201], staged[11] = 1, true; T.fire("TRAIT_CONFIG_UPDATED", 11); T.run(1); assert(#T.printed == 0, "only trying it out")
staged[11] = nil; T.fire("TRAIT_CONFIG_UPDATED", 11); T.run(1)
assert(#T.printed == 1 and T.printed[1]:find("Talent 201"), T.printed[1])
T.fire("TRAIT_CONFIG_UPDATED", 11); T.run(1); assert(#T.printed == 1, "said once")
-- The other talents have a build of their own
group = 2; T.fire("ACTIVE_TALENT_GROUP_CHANGED", 2, 1); T.run(2)
assert(not L.Followed() and L.Followed(1) == b and not f.text:IsShown())
group = 1; T.fire("ACTIVE_TALENT_GROUP_CHANGED", 1, 2); T.run(2)

-- The planner
local w = L.Open(b)
assert(w and w:IsShown() and w.trees[1]:IsShown() and #w.order.data == 31 and w.order.data[31].cols[1] == 40)
local function Button(id) for _, p in ipairs(w.trees) do for _, x in ipairs(p.buttons) do if x.node.id == id then return x end end end end
local n = #b.order
Button(161):Click(); assert(#b.order == n and w.hint:GetText():find("all its points"))
Button(141):Click("RightButton"); assert(#b.order == n)
Button(201):Click(); assert(#b.order == n + 1)
Button(201):Click("RightButton"); assert(#b.order == n)
Button(201):GetScript("OnEnter")(Button(201))
w.compare = true; w:Refresh()
assert(Button(201).mine:GetText() == "1" and Button(101).mine:GetText() == "5" and w.total:GetText():find("not in it"))
w.copy:Click(); assert(w.picked.name == "Big one copy" and w.picked.order ~= b.order)
w.step = 6; w:Move(1); assert(w.hint:GetText())
w.new:Click(); assert(#w.picked.order == 0); Button(101):Click(); assert(#w.picked.order == 1)
w.box:SetText("Fresh"); w.rename:Click(); assert(w.picked.name == "Fresh")
w.follow:Click(); assert(L.Followed() == w.picked); w.follow:Click(); assert(not L.Followed())
w.share:Click(); w.game:Click(); w.notesButton:Click(); ConvrgeForeverTextBox.edit:SetText("hello"); ConvrgeForeverTextBox.ok:Click(); assert(w.picked.notes == "hello")
w.delete:Click(); T.popups[#T.popups].data(); assert(not L.Named("Fresh"))
-- A bar set to go with it
CF:Feature("bars", "barSets"):Set(true)
CF.db.bars.sets = { { id = 7, name = "Bars", class = "SHAMAN", actions = {}, t = 1 } }
b.barset = 7; w:Pick(b); assert(w.bar:IsShown() and L.BarSet(b).name == "Bars")
w:Hide()

-- Over the talent window
ranks[11] = { [101] = 5 }; level = 16; L.Follow(b); L.Changed()
PlayerSpellsFrame = CreateFrame("Frame", "PlayerSpellsFrame", UIParent)
PlayerSpellsFrame:SetSize(1218, 708); PlayerSpellsFrame:SetPoint("CENTER")
local tf = CreateFrame("Frame", nil, PlayerSpellsFrame)
PlayerSpellsFrame.TalentsFrame, tf.nodeIDToButton = tf, {}
PlayerSpellsFrame:Hide()
function PlayerSpellsFrame:IsInspecting() return T.inspecting end
function tf:GetConfigID() return config[T.tab or 1] end
for _, id in ipairs(ids) do local x = CreateFrame("Button", nil, tf); x:SetSize(40, 40); tf.nodeIDToButton[id] = x end
local o = CF:Feature("training", "overlay")
local before = #T.frames
o:Set(true); T.fire("ADDON_LOADED", "Blizzard_PlayerSpells"); T.run(2)
assert(#T.frames == before, "nothing is made before the window opens")
local function Marks()
    local out = {}
    for i = before + 1, #T.frames do local m = T.frames[i]; if m.glow and m:IsVisible() and m.id then out[m.id] = m end end
    return out
end
PlayerSpellsFrame:Show(); tf:Hide(); tf:Show(); T.run(1)
local m = Marks(); assert(m[102] and m[102].glow:IsShown() and not m[101])
o:SetOpt("preview", true); T.run(1); m = Marks()
assert(m[101].text:GetText() == "5" and not m[101].glow:IsShown() and m[161] and not m[211])
-- Its button was given to another talent
local x = CreateFrame("Button", nil, tf); x:SetSize(40, 40); tf.nodeIDToButton[102] = x; T.run(0.5)
assert(Marks()[102].button == x)
T.inspecting = true; T.run(0.5); assert(not next(Marks())); T.inspecting = nil
tf:Hide(); tf:Show(); T.run(0.5); assert(next(Marks()))
T.tab = 2; T.run(3); assert(not next(Marks()), "no build followed there"); T.tab = 1; T.run(3)

-- Points go in as changes only, and only when all's well
local list = L.CanStage(b, 1); assert(#list == 2)
assert(not L.CanStage(b, 2))
T.combat = true; assert(not L.Stage(b, 1)); T.combat = false
staged[11] = true; assert(not L.Stage(b, 1)); staged[11] = nil
assert(L.Stage(b, 1) == 2 and ranks[11][102] == 2 and staged[11])
staged[11] = nil; ranks[11] = { [101] = 5, [102] = 5 }; level = 21; T.refuse = 113; L.Changed()
assert(not L.Stage(b, 1) and not staged[11]); T.refuse = nil
PlayerSpellsFrame:Hide(); T.run(1); assert(not next(Marks()))

-- EllesmereUI's classic window
EllesmereUI = EllesmereUI or {}
o:Set(false); o:Set(true); T.run(1)
ranks[11] = { [101] = 5 }; level = 16; L.Changed()
EUI_ClassicTalents = CreateFrame("Frame", "EUI_ClassicTalents", UIParent); EUI_ClassicTalents:SetSize(384, 512); EUI_ClassicTalents:SetPoint("CENTER")
EUI_ClassicTalents.canvas = CreateFrame("Frame", nil, EUI_ClassicTalents)
x = CreateFrame("Button", nil, EUI_ClassicTalents.canvas); x:SetSize(32, 32); x.nodeID = 102
EUI_ClassicTalents.talents = { x }
T.run(2.5); assert(Marks()[102].button == x)
EUI_ClassicTalents:Hide(); T.run(1); assert(not next(Marks()))
o:Set(false); assert(not o.active)

-- /cf builds
T.printed = {}
SlashCmdList.CONVRGEFOREVER("builds next"); assert(T.printed[1]:find("Talent 102 1/5 %(level 15%)"), T.printed[1])
SlashCmdList.CONVRGEFOREVER("builds follow nope"); assert(L.Followed() == b)
SlashCmdList.CONVRGEFOREVER("builds follow"); assert(not L.Followed())
SlashCmdList.CONVRGEFOREVER("builds save Now"); assert(L.Named("Now"))
SlashCmdList.CONVRGEFOREVER("builds"); assert(w:IsShown()); w:Hide()

-- No talents yet: the game's preview shows the trees, in the planner only
config = {}; ranks = {}; level = 5
T.fire("PLAYER_LEVEL_UP", 5); assert(not L.Tree()); assert(not T.viewed)
L.Open(); T.run(1); assert(T.viewed == 1 and L.Tree().far and w.trees[1]:IsShown())
T.fire("TRAIT_TREE_CHANGED", 1082); T.fire("TRAIT_CONFIG_UPDATED", 1); T.run(2); assert(T.viewed == 1)
L.feature:Set(false); assert(not w:IsShown())
