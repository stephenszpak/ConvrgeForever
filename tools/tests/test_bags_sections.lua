-- before: ConvrgeForeverDB = { modules = { bags = true } }; T.GameBags()
-- Which section an item goes to, and the player's own.
local CF, G = CF_NS, CF_NS.Bags
local M = CF.modules.bags
local items = {
    [1] = { "Silk", 1, 7, 5, "", 20 }, [2] = { "Bread", 1, 0, 5, "", 20 }, [3] = { "Potion", 1, 0, 1, "", 5 }, [4] = { "Sword", 3, 2, 7, "INVTYPE_WEAPON", 1, 40, 2 },
    [5] = { "Helm", 2, 4, 1, "INVTYPE_HEAD", 1, 30, 1 }, [6] = { "Tooth", 0, 15, 0, "", 5 }, [7] = { "Letter", 1, 12, 0, "", 1 }, [8] = { "Plan", 2, 9, 1, "", 1 },
    [9] = { "Arrow", 1, 6, 2, "", 200 }, [10] = { "Key", 1, 13, 0, "", 1 }, [11] = { "Herb", 1, 7, 9, "", 20 },
}
T.Bags(items, { [0] = { size = 16, { 1, 5 }, { 2 }, { 3 }, { 4 }, { 5 }, { 6 }, { 7 }, { 8 }, { 9 }, { 10 }, { 11 }, { 4, bound = true } } })
C_Container.GetContainerItemEquipmentSetInfo = function(_, s) return s == 5 and T.inSet or false, "Tank" end
T.fire("PLAYER_LOGIN"); T.run(1)
local function Of(slot) return G.SectionOf(G.Item(0, slot)) end
for slot, key in ipairs({ "cloth", "food", "consumables", "boe", "gear", "junk", "quest", "recipes", "ammo", "keys", "herbs", "gear" }) do
    assert(Of(slot) == key, slot .. " is in " .. Of(slot) .. ", not " .. key)
end
T.inSet = true
T.fire("EQUIPMENT_SETS_CHANGED")
assert(Of(5) == "sets")

local function Keys() local t = {}; for i, s in ipairs(G.Sections()) do t[i] = s.key end return t end
local function At(key) for i, k in ipairs(Keys()) do if k == key then return i end end end
assert(At("recent") == 1 and At("junk") == #Keys() and G.Sections() == G.Sections())

-- One of the player's own, with what the cursor held
local box
CF.W.TextBox = function(title, _, text, fn) box = { title = title, text = text, fn = fn }; return { ok = { text = UIParent:CreateFontString() } } end
T.cursor = { "item", 1 }
G.NewSectionClick()
assert(T.cursor == nil and box.fn("  ") and not box.fn("My\n|cffstuff"))
assert(Of(1) == "own1" and Keys()[1] == "own1" and M.db.sections.own[1].name == "My cffstuff" and M.db.sections.own[1].items[1])
box.fn("my CFFstuff")
assert(#M.db.sections.own == 1, "no two of one name")
G.DropOnSection("own1", 2)
assert(Of(2) == "own1")
G.DropOnSection("food", 2)
assert(Of(2) == "food")
G.DropOnSection("own1", SECRET); G.DropOnSection("bag:4", 1)
assert(Of(1) == "own1")

-- Folding, moving and hiding, through the title's menu
local menu = {}
MenuUtil = { CreateContextMenu = function(_, fn) wipe(menu); fn(nil, { CreateTitle = function() end, CreateButton = function(_, l, f) menu[l] = f end }) end }
G.HeaderClick("food", "LeftButton")
assert(G.Folded("food") and M.char.folded.food)
G.HeaderClick("food", "LeftButton")
assert(not G.Folded("food"))
local was = At("food")
G.HeaderClick("food", "RightButton"); menu["Move up"]()
assert(At("food") == was - 1)
menu["Move down"]()
assert(At("food") == was)
menu.Hide()
assert(not At("food") and Of(2) == "other")
G.HeaderClick("other", "RightButton")
assert(not menu.Hide)
G.HeaderClick("own1", "RightButton")
menu.Remove(); T.popups[#T.popups].data()
assert(#M.db.sections.own == 0 and Of(1) == "cloth" and not At("own1"))

-- What's new stays together until it's cleared
CF:Feature("bags", "sections"):Set(true)
T.Give(0, 13, { 3, 1, new = true })
assert(Of(13) == "recent" and Of(3) == "recent")
T.bags[0][13].new = nil                 -- the mouse was over it
T.fire("BAG_UPDATE", 0)
assert(Of(13) == "recent")
G.HeaderClick("recent", "LeftButton")
assert(Of(13) == "consumables")
CF.words = CF.words
SlashCmdList.CONVRGEFOREVER("bags sections"); T.run(1)
assert(ConvrgeForeverBagSections:IsShown())
CF:Feature("bags", "sections"):Set(false)
