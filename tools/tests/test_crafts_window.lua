-- before: ConvrgeForeverDB = { modules = { crafts = true, stash = false, loot = false, map = false, consumes = false } }
-- The panel beside the profession window, marks on its list, the crafting timer and auction house searches.
local CF = CF_NS
-- Two recipes of our own: 4 cloth and 1 thread make a bag, 2 wool make a bolt.
local fake = { SOLD = "9101:100", [197] = "7001~9001~1~100~120~140~~~9100:4+9101:1~t!:500;7002~9002~1~50~60~80~~~9103:2~d" }
wipe(CF.RECIPES)
for k, v in pairs(fake) do CF.RECIPES[k] = v end
local bags, bank, price, texts = { [9100] = 9, [9101] = 3 }, { [9100] = 4 }, { [9100] = 1000, [9001] = 10000 }, {}
C_Item.GetItemCount = function(id, withBank) return (bags[id] or 0) + (withBank and bank[id] or 0) end
CF.Items.AddPrices("test", function(id) return price[id], time() end)
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Tailoring", 1, 110, 150, 1, 1, 197, 0 end
local sent, typed, left = {}, nil, 0
C_AuctionHouse.SendBrowseQuery = function(q) sent[#sent + 1] = q.searchString end
C_TradeSkillUI = { GetBaseProfessionInfo = function() return { professionID = 197 } end, GetRemainingRecasts = function() return left end }
function HandleModifiedItemClick() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local K = CF.Crafts
local function F(key) return CF:Feature("crafts", key) end
for _, key in ipairs({ "recipeInfo", "listMarks", "craftTimer", "ahSearch" }) do F(key):Set(true); assert(F(key).active and not F(key).failed, key) end

-- The game's window, loaded only now
local picked = 7001
ProfessionsFrame = CreateFrame("Frame", "ProfessionsFrame", UIParent)
local page = CreateFrame("Frame", nil, ProfessionsFrame)
ProfessionsFrame.CraftingPage = page
page.SchematicForm = CreateFrame("Frame", nil, page)
page.SchematicForm.GetRecipeInfo = function() return { recipeID = picked } end
page.SchematicForm.Init = function() end
page.RecipeList = { ScrollBox = CreateFrame("Frame", nil, page) }
local box, rows = page.RecipeList.ScrollBox, {}
for i, id in ipairs({ 7001, 7002, 0 }) do
    rows[i] = CreateFrame("Button", nil, box)
    rows[i].id = id
    rows[i].GetElementData = function(r) return { GetData = function() return r.id > 0 and { recipeInfo = { recipeID = r.id } } or { categoryInfo = {} } end } end
end
box.GetFrames = function() return rows end
box.Update = function() end
T.fire("TRADE_SKILL_SHOW"); T.run(1)

local function Clean(s) return (tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function Panel()
    local out = {}
    for _, r in ipairs(F("recipeInfo").panel.rows) do if r:IsShown() then out[#out + 1] = Clean(r.text:GetText()) .. "=" .. Clean(r.value:GetText()) end end
    return table.concat(out, "\n")
end
local text = Panel()
local function Has(what) assert(text:find(what, 1, true), what .. " not in:\n" .. text) end
Has("Skill=110"); Has("=100 120 130 140"); Has("Chance of a skill point=100%")
Has("Materials=bags, bank, alts"); assert(not text:find("eagent"), text); Has("4 Item 9100=9  4  0"); Has("You can make=2, 3 with the bank")
-- 4 x 10s + 1s thread; 1g less 5%
Has("Materials cost=41s"); Has("Sells for, after the auction cut=95s"); Has("Profit=54s (132%)"); Has("Trainer=5s")
assert(#K.History(9001) == 1 and K.History(9001)[1][2] == 10000)
price[9001] = 12000; K.Notice(9001)
assert(#K.History(9001) == 1 and K.History(9001)[1][2] == 12000, "one a day")
-- Unknown is said, never 0
picked = 7002; page.SchematicForm:Init(); T.run(0.5); text = Panel()
Has("Materials cost=not known"); Has("Sells for, after the auction cut=not known"); Has("Profit=not known"); Has("Drop: all over the world")
for _, r in ipairs(F("recipeInfo").panel.rows) do if r:IsShown() then T.try("tip", r:GetScript("OnEnter"), r) end end

-- Marks
local function Mark(row) for _, f in ipairs(T.frames) do if f._parent == row and f.star then return f end end end
K.DrawMarks(); T.run(0.5)
assert(Clean(Mark(rows[1]).text:GetText()) == "73s", Clean(Mark(rows[1]).text:GetText()))
assert(Mark(rows[2]).text:GetText() == "" and not Mark(rows[3]))
Mark(rows[2]).star:Click(); T.run(0.5)
assert(K.IsFavorite(7002) and Mark(rows[2]).star:GetAlpha() == 1)
F("listMarks"):SetOpt("count", true); T.run(0.5)
assert(Clean(Mark(rows[1]).text:GetText()) == "x3  73s")
rows[1].id = 0; box:Update(); T.run(0.5)        -- scrolled: the game uses the row for something else
assert(not Mark(rows[1]):IsShown())
F("listMarks"):Set(false); assert(not Mark(rows[2]):IsShown())

-- Timer: three bags of 4 seconds
local cast
UnitCastingInfo = function() if cast then return "Bag", "Bag", 1, cast * 1000, cast * 1000 + 4000, true, "x", false, 7001 end end
PlayerCastingBarFrame = CreateFrame("Frame", nil, UIParent)
F("craftTimer"):SetOpt("hideGame", true)
left, cast = 2, T.now
T.fire("UNIT_SPELLCAST_START", "target"); assert(not F("craftTimer").bar:IsShown())
T.fire("UNIT_SPELLCAST_START", "player", "x", 7001)
local bar = F("craftTimer").bar
assert(bar:IsShown() and bar.value:GetText() == "3 left  0:12", bar.value:GetText())
assert(PlayerCastingBarFrame:GetAlpha() == 0)
T.run(4); T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7001)
left, cast = 1, T.now; T.fire("UNIT_SPELLCAST_START", "player", "x", 7001)
assert(bar.value:GetText() == "2 left  0:08", bar.value:GetText())
cast = nil; T.fire("UNIT_SPELLCAST_INTERRUPTED", "player")
assert(not bar:IsShown() and PlayerCastingBarFrame:GetAlpha() == 1)
T.fire("UNIT_SPELLCAST_START", SECRET)
UnitCastingInfo = function() return SECRET, SECRET, SECRET, SECRET, SECRET, false, SECRET, SECRET, SECRET end
T.fire("UNIT_SPELLCAST_START", "player"); assert(not bar:IsShown())

-- Auction house: only a click searches
assert(K.SearchAH(9100) == false)
AuctionHouseFrame = CreateFrame("Frame", "AuctionHouseFrame", UIParent)
AuctionHouseFrame.SetSearchText = function(_, t) typed = t; return true end
AuctionHouseFrame.BrowseResultsFrame = CreateFrame("Frame", nil, AuctionHouseFrame)
T.fire("AUCTION_HOUSE_SHOW"); T.run(1)
assert(#sent == 0 and F("ahSearch").list.frame:IsShown(), "favorites are listed")
F("ahSearch").list.rows[2]:Click()
assert(sent[1] == "Item 9002" and typed == "Item 9002", tostring(sent[1]))
T.shift = true; ProfessionsFrame.IsMouseOver = function() return true end
HandleModifiedItemClick("|Hitem:9100|h[x]|h"); T.shift = false
assert(sent[2] == "Item 9100")
T.fire("AUCTION_HOUSE_CLOSED"); assert(not F("ahSearch").list.frame:IsShown())
for _, key in ipairs({ "recipeInfo", "craftTimer", "ahSearch" }) do F(key):Set(false) end
assert(not F("recipeInfo").panel:IsShown())
