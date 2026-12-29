-- before: ConvrgeForeverDB = { modules = { crafts = true, loot = false, stash = false } }
-- Disenchanting, enchanting in the trade window, and what an item would give.
local CF = CF_NS
T.class = "WARRIOR"
-- [id] = { class, equip, sub, quality, level, vendor }
local ITEMS = { [100] = { 4, "INVTYPE_WRIST", 1, 2, 28, 500 }, [101] = { 2, "INVTYPE_WEAPON", 7, 3, 40, 9000 }, [102] = { 4, "INVTYPE_SHIELD", 6, 2, 28, 100 },
    [103] = { 4, "INVTYPE_CHEST", 1, 2, 10, 50 }, [104] = { 4, "INVTYPE_CHEST", 1, 3, 10, 50 }, [4614] = { 4, "INVTYPE_NECK", 0, 2, 35, 10 }, [105] = { 0, "", 0, 2, 30, 1 } }
C_Item.GetItemInfoInstant = function(id) local i = ITEMS[id] or { 7, "", 0 }; return id, "", "", i[2], 134400, i[1], i[3] end
C_Item.GetItemInfo = function(id)
    id = tonumber(id) or tonumber(tostring(id):match("item:(%d+)"))
    local i = ITEMS[id] or { 7, "", 0, 1, 1, 5 }
    return "Item " .. id, "|Hitem:" .. id .. "|h[Item " .. id .. "]|h", i[4], i[5], 1, "", "", 1, i[2], 134400, i[6]
end
local bag = {}
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemInfo = function(b, s)
    local id = b == 0 and bag[s]
    return id and { itemID = id, stackCount = 1, quality = ITEMS[id][4], iconFileID = 1, hyperlink = "|Hitem:" .. id .. "|h[x]|h", isBound = s > 8 } or nil
end
C_Container.GetContainerItemID = function(b, s) return b == 0 and bag[s] or nil end
local enchanter = false
GetProfessions = function() if enchanter then return 1 end return 2 end
GetProfessionInfo = function(i) if i == 1 then return "Enchanting", 1, 200, 225, 1, 1, 333, 0 end return "Mining", 1, 50, 75, 1, 1, 186, 0 end
local PRICE = { [11083] = 100, [11082] = 1000, [11084] = 2000, [11139] = 5000 }
CF.Items.AddPrices("test", function(id) return PRICE[id] end)
local lines, hooks = {}, {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) hooks[#hooks + 1] = { kind, fn } end
rawset(Enum, "TooltipDataType", { Item = 0, MinimapMouseover = 21, Object = 9 })
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local K = CF.Crafts
local E = K.Disenchant

-- What gives what
local of = E.Of(100)
assert(of.level == 28 and of.skill == 0 and of.gives[1][1] == 11083 and of.gives[1][2] == 75)
assert(E.Of(102).gives[1][1] == 11082, "a shield gives what weapons give")
assert(E.Of(101).gives[1][1] == 11139 and E.Of(104).gives == nil, "low blues: Classic had none")
assert(not E.Of(105) and select(2, E.Of(4614)) == "can't be disenchanted", "one the game's flag protects")
local worth, unknown = E.Worth(of)
assert(worth == 100 * .75 * 1.5 + 1000 * .2 * 1.5 + 2000 * .05 - .5 + .5 or worth == math.floor(112.5 + 300 + 100 + .5), worth)
assert(unknown == 0 and E.Worth(E.Of(103)) == nil, "no price, no number")

-- The window
local f = CF:Feature("crafts", "disenchant")
f:Set(true); T.run(1)
local b = ConvrgeForeverDisenchant
assert(b and not ConvrgeForeverDisenchantWindow:IsShown())
E.Open(); assert(not ConvrgeForeverDisenchantWindow:IsShown(), "not an enchanter")
enchanter = true
bag = { [1] = 100, [2] = 101, [3] = 103, [9] = 102, [4] = 4614 }
b._scripts.PreClick(b, "LeftButton"); local w = ConvrgeForeverDisenchantWindow
assert(w:IsShown() and not b:GetAttribute("type1"), "the key opens it and does nothing else")
local function Ids() local t = {}; for i, r in ipairs(w.list.data) do t[i] = r.itemID end; return table.concat(t, " ") end
assert(Ids() == "103 100 102", Ids())       -- greens only, lowest first; the first has no prices
assert(w.next.id == 103)
local function Press()
    b._scripts.PreClick(b, "LeftButton")
    local got = b:GetAttribute("type1") and { b:GetAttribute("type1"), b:GetAttribute("spell"), b:GetAttribute("target-bag"), b:GetAttribute("target-slot") }
    b._scripts.PostClick(b, "LeftButton")
    assert(not b:GetAttribute("type1") and not b:GetAttribute("target-slot"), "nothing left behind")
    return got
end
assert(not Press(), "too soon after it changed"); T.run(1)
local p = Press(); assert(p[1] == "spell" and p[2] == 13262 and p[3] == 0 and p[4] == 3)
bag[3] = 101; assert(not Press(), "something else in that slot now")
assert(w.next.id == 100); T.run(1); assert(Press()[4] == 1)
CF.Protect.Keep(100, true); assert(not Press(), "kept meanwhile"); CF.Protect.Keep(100, false)
UnitCastingInfo = function() return "Disenchant" end; assert(not Press()); UnitCastingInfo = function() end
T.fire("BAG_UPDATE_DELAYED"); T.run(1)
w.list.data[2].onClick(); assert(w.next.id == 102); T.run(1); assert(Press()[4] == 9, "the one picked")
w.keep:Click(); assert(w.next.id == 100 and CF.db.crafts.disenchantIgnore[102])
f:SetOpt("q3", true); T.run(1); assert(Ids() == "100", "blues sell for more than their shard"); assert(w.note:GetText():find("2 skipped"))
f:SetOpt("worth", false); T.run(1); assert(Ids() == "100 101 101", Ids())
f:SetOpt("bound", true); T.run(1); assert(Ids() == ""); f:SetOpt("bound", false); T.run(1)
T.fire("PLAYER_REGEN_DISABLED"); assert(not w:IsShown()); T.combat = true
b._scripts.PreClick(b, "LeftButton"); E.Open(); assert(not w:IsShown() and not b:GetAttribute("type1"))
T.combat = false; T.fire("PLAYER_REGEN_ENABLED")

-- Which enchant goes on what
assert(E.Fits(7418, 100) and not E.Fits(7418, 103) and not E.Fits(7418, 101) and not E.Fits(1, 100))

-- The trade window
local R = { [7418] = { id = 7418, line = 333, name = "Enchant Bracer - Minor Health", learn = 1, reagents = { { 10940, 1 } } },
    [13501] = { id = 13501, line = 333, name = "Enchant Bracer - Lesser Stamina", learn = 130, reagents = { { 11083, 2 } } },
    [7421] = { id = 7421, line = 333, name = "Rod", learn = 1, reagents = {} } }
K.List = function() return { R[7418], R[13501], R[7421] } end
K.Known = function(id) return R[id] ~= nil end
K.Seen = function() return true end
local have = { [10940] = 3, [11083] = 1 }
K.Have = function(id) return have[id] or 0, 0, 0 end
local slot7
GetTradeTargetItemInfo = function(i) if i == 7 and slot7 then return "Bracers", 1, 1, 2, true, nil, slot7 end return nil, nil, 0, 0, nil, nil, 0 end
GetTradeTargetItemLink = function(i) return i == 7 and slot7 and "|Hitem:" .. slot7 .. "|h[Bracers]|h" or nil end
TradeFrame = CreateFrame("Frame", "TradeFrame", UIParent); TradeFrame:SetSize(300, 400); TradeFrame:SetPoint("CENTER")
CreateFrame("Button", "TradeRecipientItem7ItemButton", TradeFrame)
local opened, crafted, targeting, book
C_TradeSkillUI = { OpenTradeSkill = function(l) opened = l; book = l end, GetBaseProfessionInfo = function() return { professionID = book or 0 } end,
    CraftRecipe = function(id) crafted = id; targeting = true end }
SpellIsTargeting = function() return targeting end
local t = CF:Feature("crafts", "tradeEnchants")
t:Set(true); T.fire("TRADE_SHOW"); T.run(1); assert(not ConvrgeForeverTradeEnchant, "nothing in the slot")
slot7 = 100; T.fire("TRADE_TARGET_ITEM_CHANGED", 7); T.run(1)
local panel, go = ConvrgeForeverTradeEnchant, ConvrgeForeverTradeEnchantButton
assert(panel:IsShown() and #panel.list.data == 2 and panel.pick.r.id == 7418, "what can be made comes first")
assert(panel.list.data[2].cols[2]:find("1/2"))
go._scripts.PreClick(go); assert(opened == 333 and not crafted and not go:GetAttribute("type1")); go._scripts.PostClick(go)
T.fire("TRADE_SKILL_SHOW"); T.run(1); assert(go.text:GetText() == "Apply enchant")
go._scripts.PreClick(go)
assert(crafted == 7418 and go:GetAttribute("type1") == "click" and go:GetAttribute("clickbutton") == TradeRecipientItem7ItemButton)
go._scripts.PostClick(go); assert(not go:GetAttribute("type1"))
crafted, targeting = nil, false
slot7 = 103; go._scripts.PreClick(go); assert(not crafted, "they swapped the item"); go._scripts.PostClick(go)
slot7 = 100; T.fire("TRADE_UPDATE"); T.run(1); panel.list.data[2].onClick(); go._scripts.PreClick(go); assert(not crafted, "not enough for it"); go._scripts.PostClick(go)
slot7 = nil; T.fire("TRADE_TARGET_ITEM_CHANGED", 7); T.run(1); assert(not panel:IsShown())

-- Tooltips
local d = CF:Feature("crafts", "disenchantDeals")
d:Set(true)
local tt = { AddLine = function(_, s) lines[#lines + 1] = s end, AddDoubleLine = function(_, a, b2) lines[#lines + 1] = a .. " " .. b2 end, HookScript = function() end }
local function Tip(id) lines = {}; for _, h in ipairs(hooks) do if h[1] == 0 then h[2](tt, { id = id }) end end; return table.concat(lines, "\n") end
assert(Tip(100):find("Disenchants for about 0g 5s 13c") and Tip(100):find("auction unknown"), Tip(100))
assert(Tip(103) == "" and Tip(105) == "")
d:SetOpt("what", true); assert(Tip(103):find("Item 10940"))
d:SetOpt("deals", true); assert(Tip(101) == "" and Tip(100) ~= "")
d:SetOpt("where", "AH"); assert(Tip(100) == ""); d:SetOpt("where", "ALL")
enchanter = false; d:SetOpt("who", "ME"); assert(Tip(100) == ""); d:SetOpt("who", "ALL"); assert(Tip(100) ~= "")
CF.Open("crafts", "enchanting")
