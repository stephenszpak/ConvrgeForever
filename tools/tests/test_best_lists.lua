-- before: ConvrgeForeverDB = { modules = { best = true, map = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- The best for each slot out of made-up items: filters, two rings, hands, sets, the player's list, the way, the window.
local CF = CF_NS
local X = CF.Best
local ITEMS, SRC = {}, {}
local function Item(id, slot, worth, more, ...)
    local it = { id = id, name = "Piece " .. id, slot = slot, quality = 3, level = 50, need = 40, about = 40, worth = worth }
    for k, v in pairs(more or {}) do it[k] = v end
    ITEMS[id], SRC[id] = it, { ... }
end
local dungeon = { name = "Cave", map = 1, size = 5, min = 40, max = 45, bosses = { "Bob" } }
local raid1 = { name = "Den", map = 2, raid = true, size = 40, min = 60, max = 60, order = 1, bosses = { "Dan" } }
local raid2 = { name = "Keep", map = 3, raid = true, size = 40, min = 60, max = 60, order = 5, bosses = { "Ken" } }
local BOB = { kind = "boss", name = "Bob", place = dungeon, where = "Cave", chance = 20 }
Item(101, 1, 10, nil, BOB)
Item(102, 1, 20, nil, { kind = "boss", name = "Dan", place = raid1, where = "Den", chance = 10 })
Item(103, 1, 30, nil, { kind = "boss", name = "Ken", place = raid2, where = "Keep" })
Item(104, 1, 15, nil, { kind = "pvp", name = "PvP" })
Item(105, 1, 14, nil, { kind = "quest", name = "Do it", id = 77, level = 44, need = 40, side = "A", map = 1429, x = 0.5, y = 0.5 })
Item(106, 1, 13, nil, { kind = "quest", name = "Theirs", id = 78, level = 44, need = 40, side = "H" })
Item(107, 1, 99)                                        -- nobody knows where from
Item(108, 1, 40, { need = 60, about = 60 }, BOB)          -- not yet
Item(109, 1, 12, { soulbound = true }, { kind = "craft", name = "x", where = "Tailoring", line = 197 })
Item(110, 1, 11, { needs = "Engineering (300)" }, BOB)
Item(111, 11, 9, nil, BOB); Item(112, 11, 8, nil, BOB); Item(113, 11, 7, nil, { kind = "world", from = 40, to = 50 })
Item(121, 16, 25, { hand = "two", type = 1 }, BOB); Item(122, 16, 14, { hand = "one", type = 0 }, BOB); Item(123, 16, 13, { hand = "one", type = 0 }, BOB)
Item(124, 17, 6, { hand = "shield" }, BOB)
Item(131, 5, 20, nil, BOB); Item(132, 7, 20, nil, BOB); Item(133, 5, 18, { set = 9 }, BOB); Item(134, 7, 19, { set = 9 }, BOB)
X.Item = function(id) return ITEMS[id] end
X.Describe = function(l) return ITEMS[X.ItemID(l)] end
X.EachItem = function(slot, fn)
    for id = 100, 140 do
        local it = ITEMS[id]
        if it and (it.slot == slot or slot == 17 and it.hand == "one") then fn(it) end
    end
end
X.Sources = function(id) return SRC[id] or {} end
local weights = { STR = 1, odps = 1 }
X.Weights = function() return weights end
X.Stats = function(l) local it = ITEMS[X.ItemID(l)]; return it and { STR = it.worth, set = it.set } end
X.Set = function(id) return id == 9 and { id = 9, name = "Set", bonus = { { n = 2, stats = { STR = 10 } } } } or nil end
local level, worn = 45, {}
UnitLevel = function() return level end
UnitFactionGroup = function() return "Alliance", "Alliance" end
GetInventoryItemLink = function(_, slot) return worn[slot] and "|Hitem:" .. worn[slot] .. "|h[Piece]|h" or nil end
local done = {}
C_QuestLog = C_QuestLog or {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_Item.GetItemInfoInstant = function(l) return X.ItemID(l), "", "", "INVTYPE_HEAD", 134400, 4, 4 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M = CF.modules.best
local SPEC = "WARRIOR.arms"
if not X.SpecInfo(SPEC) then SPEC = X.Specs("WARRIOR")[1].key end
X.SetSpec(SPEC); T.run(1)
local bis, mine = CF:Feature("best", "bisList"), CF:Feature("best", "myList")
local function IDs(slot, o) local t = {}; for _, e in ipairs(X.Rank(slot, SPEC, o)) do t[#t + 1] = e.item.id end return table.concat(t, " ") end
bis:SetOpt("phase", 99); T.run(1)
local ALL = { pvp = true, phase = 99 }
assert(IDs(1, ALL) == "103 102 104 105 101", IDs(1, ALL))
assert(IDs(1, { phase = 1, pvp = false }) == "102 105 101", IDs(1, { phase = 1, pvp = false }))
assert(IDs(1, { phase = 0, pvp = false }) == "105 101" and IDs(1, { noRaid = true, pvp = false }) == "105 101")
assert(IDs(1, { solo = true, pvp = false }) == "105", IDs(1, { solo = true, pvp = false }))
assert(IDs(1, { unknown = true }):find("^107 103") and IDs(1, { crafts = true }):find("105 109 110 101"), IDs(1, { crafts = true }))
assert(IDs(1, { level = 60 }):find("^108"))
assert(IDs(1, { side = "H", phase = 0, pvp = false }) == "106 101")
done[77] = true; T.fire("QUEST_TURNED_IN", 77); assert(not IDs(1, ALL):find("105"), "that reward is gone")
done[77] = nil; T.fire("QUEST_TURNED_IN", 0)
assert(X.Place(103) == 1 and X.Place(107) == nil and X.Place(112) == 2)
-- Not while fighting, unless it's known already
X.ForgetLists(); T.combat = true; assert(X.Place(112) == nil); T.combat = false; assert(X.Place(112) == 2)

-- Picks: two rings, hands, a set worth more together
local p
assert(X.Picks(SPEC, function(x) p = x end) == nil); T.run(3)
assert(p and p[11].item.id == 111 and p[12].item.id == 112 and p[1].item.id == 103)
assert(p[5].item.id == 133 and p[7].item.id == 134, "the set's bonus beats the better pieces")
assert(p.of[111] == 11 and X.Picks(SPEC) == p)
local dual = X.DualWields(SPEC, level)
if dual then assert(p[16].item.id == 122 and p[17].item.id == 123 and p[16].hand == "one", p[16].item.id)      -- 14 + 13 beat 25
else assert(p[16].item.id == 121 and not p[17]) end

-- Wanted: only while a feature says so
assert(X.Wanted(103) == nil)
bis:Set(true); T.run(1); assert(X.Wanted(103):find("^Our pick") and X.Wanted(101) == nil)
worn[1] = 103; T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(2); X.Picks(); T.run(2); assert(X.Wanted(103) == nil, "it's on already")
worn[1] = 101; T.fire("PLAYER_EQUIPMENT_CHANGED", 1); T.run(2)
mine:Set(true)
X.Mine.Target(1, 102); X.Mine.Alt(1, 101); X.Mine.Target(1, 105)
local e = X.Mine.Get(1)
assert(e.target == 105 and e.alts[1] == 102 and e.alts[2] == 101 and #e.alts == 2)
assert(X.Wanted(105):find("^On your wishlist") and X.Wanted(102):find("^An alternative"))

-- To text and back; what isn't gear for the slot is dropped
local text = X.Mine.Export()
X.Mine.Remove(1, 105); X.Mine.Remove(1, 102); X.Mine.Remove(1, 101); assert(not X.Mine.Any())
assert(X.Mine.Import(text) == 3 and X.Mine.Get(1).target == 105)
assert(X.Mine.Import("rubbish") == nil and X.Mine.Import(CF.Profiles.Pack("CFBIS1", { spec = "MAGE.fire", list = {} })) == nil)
local n = X.Mine.Import(CF.Profiles.Pack("CFBIS1", { spec = SPEC, list = { s1 = { target = 111, alts = { 101, "x", -4, 9999 } }, s2 = 5 } }))
assert(n == 1 and X.Mine.Get(1).target == nil and X.Mine.Get(1).alts[1] == 101)
-- The old wishlist, by name
ConvrgeForeverCharDB.sixty = { wishlist = { head = { target = { name = "Piece 102" }, fallback = { name = "Gone" } }, ring1 = { target = { name = "Piece 111" } } } }
local took, lost = X.Mine.ImportOld()
assert(took == 2 and lost[1] == "Gone" and X.Mine.Get(1).target == 102 and X.Mine.Get(11).target == 111)

-- The way: by place, with runs; only what isn't there yet
local groups
X.Route(function(g) groups = g end); T.run(3)
local by = {}
for _, g in ipairs(groups) do by[g.name] = g end
assert(by.Den and by.Den.rows[1].id == 102 and math.abs(by.Den.rows[1].runs - 10) < 0.01 and by.Cave)
for i = 2, #groups do assert(groups[i - 1].gain >= groups[i].gain) end
for _, g in ipairs(groups) do for _, r in ipairs(g.rows) do assert(r.id ~= 101, "it's worn") end end

-- The window
CF:Feature("best", "route"):Set(true); CF:Feature("best", "plannedEnchants"):Set(true)
SlashCmdList.CONVRGEFOREVER("bis"); T.run(3)
local win = X.ListWindow()
assert(win:IsShown() and #win.cells == 17)
X.OpenSlot(1); T.run(3)
local rows = win.rank.data
assert(rows[1].id == 102 and rows[1].cols[2]:find("Piece 102") and rows[1].cols[3] ~= "", rows[1].cols[3])
for _, r in ipairs(rows) do T.try("tip", r.tip, GameTooltip) end
rows[2].onClick(); T.run(1)
for _, b in ipairs(win.acts) do T.try("act", b._scripts.OnClick, b); T.run(1) end
for _, c in ipairs(win.cells) do T.try("cell", c._scripts.OnEnter, c); T.try("cell", c._scripts.OnClick, c) end
SlashCmdList.CONVRGEFOREVER("bis route"); T.run(3)
assert(#win.route.data >= 3)
CF.Map.Go = function() return true end
for _, r in ipairs(win.route.data) do T.try("tip", r.tip, GameTooltip); T.try("way", r.onClick) end
SlashCmdList.CONVRGEFOREVER("bis enchants"); T.run(1)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); SlashCmdList.CONVRGEFOREVER("bis route"); assert(win.note:GetText():find("combat"))
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(2); assert(not win.note:GetText():find("combat"))
X.Hide(103, true); assert(not IDs(1, ALL):find("103")); M.char.hiddenItems = nil; X.ForgetLists()
for _, c in ipairs(bis.options[2].choices) do bis:SetOpt("phase", c[1]); T.run(1) end
bis:Set(false); assert(not win:IsShown())
X.OpenSlot(3)       -- to the settings
