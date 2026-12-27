-- before: ConvrgeForeverDB = { modules = { crafts = true, market = false, stash = false, loot = false, map = false, consumes = false, bags = false }, crafts = { features = { recipeInfo = { on = true }, listMarks = { on = true }, queue = { on = true } } } }
-- The crafting window in place of the game's: when it's there, what it shows, making things, the queue and the plan.
local CF = CF_NS
-- 7001 a bag of 4 cloth and 1 thread, 7002 a bolt of 2 wool, 7003 a cloak nobody taught us, 7004 an enchant
local fake = { SOLD = "9101:100", [197] = "7001~9001~1~100~120~140~~~9100:4+9101:1~t!:500;7002~9002~1~50~60~80~~~9103:2~d;7003~9003~1~90~100~120~~~9100:2~t!:100",
    [333] = "7004~~1~1~200~220~~~9100:1~t!" }
wipe(CF.RECIPES)
for k, v in pairs(fake) do CF.RECIPES[k] = v end
local bags, bank, price = { [9100] = 9, [9101] = 3 }, { [9100] = 4, [9103] = 6 }, { [9100] = 1000, [9001] = 10000 }
C_Item.GetItemCount = function(id, all) return (bags[id] or 0) + (all and bank[id] or 0) end
CF.Items.AddPrices("test", function(id) return price[id], time() end)
GetProfessions = function() return 1, 2 end
GetProfessionInfo = function(i) if i == 1 then return "Tailoring", 11, 110, 150, 1, 1, 197, 0 end return "Enchanting", 12, 10, 75, 1, 1, 333, 0 end
C_Spell.GetSpellName = function(id) return ({ [7001] = "Great Bag", [7002] = "Bolt of Wool", [7003] = "Plain Cloak", [7004] = "Enchant Boots" })[id] end
function HandleModifiedItemClick(l) T.linked = l end
function UpdateUIPanelPositions() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local K, S = CF.Crafts, CF.Crafts.Workshop
local f, M = CF:Feature("crafts", "workshop"), CF.modules.crafts
assert(f.active, "those with the facts panel get the window")
M.char.known = { [197] = { [7001] = true, [7002] = true }, [333] = { [7004] = true } }

local function Clean(s) return (tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")) end
local function Said(what) for _, l in ipairs(T.printed) do if l:find(what, 1, true) then return true end end return false end
local function Under(w) while w do if w == ConvrgeForeverWorkshop then return true end w = w._parent end end
local function Button(text)
    for _, b in ipairs(T.frames) do
        if b:IsVisible() and Under(b) and rawget(b, "text") and Clean(b.text:GetText()):find(text, 1, true) and b:GetScript("OnClick") then return b end
    end
    error("no button " .. text, 2)
end
local function Shows(text)      -- some text of ours, on the screen
    for _, x in ipairs(T.texts) do if x:IsVisible() and Under(x) and Clean(x:GetText()):find(text, 1, true) then return true end end
end
T.texts = {}
local make = T.F.CreateFontString
T.F.CreateFontString = function(self, ...) local x = make(self, ...); T.texts[#T.texts + 1] = x; return x end

-- The game loads its window as the first profession opens
local game = T.GameProfessions()
T.fire("ADDON_LOADED", "Blizzard_Professions")
T.OpenTrade(197); T.run(1)
assert(S.Shown() and game:IsShown(), "ours is there, and the game's stays open")
assert(game:GetEffectiveScale() < 0.05 and game:GetParent():GetAlpha() == 0, "out of sight")
assert(Said("switch off Crafting window"), "said once")
assert(K.StandIn() and not (CF:Feature("crafts", "recipeInfo").panel and CF:Feature("crafts", "recipeInfo").panel:IsShown()), "no panel beside it")
assert(not CF:Feature("crafts", "queue").list.frame:IsShown(), "the queue is in the window")

-- The list: what's known, grouped, and what the switches do
local function List() local out = {}; for _, e in ipairs((S.Rows())) do out[#out + 1] = e.head and "[" .. e.head .. " " .. e.n .. "]" or e.r.id end return table.concat(out, " ") end
T.trade.cats = { [7001] = { "Bags", 1 }, [7002] = { "Materials", 2 }, [7003] = { "Cloaks", 3 } }
T.ShutTrade(); assert(not S.Shown()); T.OpenTrade(333); T.run(1); T.OpenTrade(197); T.run(1)
assert(List() == "[Bags 1] 7001 [Materials 1] 7002", List())
Button("Not learned"):Click(); assert(List() == "[Bags 1] 7001 [Materials 1] 7002 [Cloaks 1] 7003", List())
Button("Skill-ups"):Click(); assert(List() == "[Bags 1] 7001 [Cloaks 1] 7003", "grey ones give nothing: " .. List()); Button("Skill-ups"):Click()
Button("Can make"):Click(); assert(List() == "[Bags 1] 7001", List()); Button("Can make"):Click()
M.db.workshop.sort = "PROFIT"; assert(List() == "7001 7002 7003", List()); M.db.workshop.sort = nil
local box
for _, e in ipairs(T.frames) do if e._kind == "EditBox" and e:IsVisible() and Under(e) and e.placeholder:GetText():find("Search") then box = e end end
box:SetText("bolt"); assert(List() == "[Materials 1] 7002", List())
C_Item.GetItemNameByID = function(id) return id == 9100 and "Linen Cloth" or "Item " .. id end
box:SetText("linen"); assert(List() == "[Bags 1] 7001 [Cloaks 1] 7003", "by material: " .. List())
box:SetText(""); Button("Not learned"):Click()

-- The recipe
S.Select(7001); T.run(1)
assert(K.Selected().id == 7001 and Shows("Always gives a skill point."))
assert(Shows("Profit: 54s") and Shows("Materials cost") and Shows("Auction house keeps 5%") and Shows("54s"))
assert(Shows("or 3 with what's in your bank"), "2 now, 3 with the bank")
S.Select(7002); T.run(1)
assert(Shows("Profit not known yet") and Shows("No price yet: scan the auction house to see profit."))
assert(Shows("Missing: 2 Item 9103, waiting in your bank."))

-- Making it: only what's possible, from a click
local n = #T.trade.made
Button("Create"):Click(); assert(#T.trade.made == n, "nothing to make it from")
S.Select(7001); T.run(1)
Button("+"):Click(); Button("+"):Click(); assert(S.Amount() == 3 and K.Queue.Amount() == 3 and Shows("You only have materials for 2."))
Button("Create 2"):Click(); assert(T.trade.made[n + 1] == "7001 x 2")
Button("Max"):Click(); assert(S.Amount() == 2)
assert(Button("Create all (2)"):GetPoint() == "BOTTOMLEFT" and Button("Create 2"):GetPoint() == "BOTTOMRIGHT")
Button("Create all (2)"):Click(); assert(T.trade.made[n + 2] == "7001 x 2")
T.trade.needs[7001] = { { name = "Loom", met = false } }; T.run(2)
assert(Shows("You need: Loom.")); Button("Create"):Click(); assert(#T.trade.made == n + 2)
T.trade.needs[7001][1].met = true; T.trade.cooldown[7001] = 3600; T.run(2); assert(Shows("again in")); T.trade.cooldown[7001] = nil
T.combat = true; Button("Create"):Click(); T.combat = false; assert(#T.trade.made == n + 2)
bags[9100] = 1; Button("Create"):Click(); assert(#T.trade.made == n + 2, "the bags are looked at again"); bags[9100] = 9

-- The queue lives in it, and counts down once for each
T.fire("BAG_UPDATE_DELAYED"); T.run(1)
Button("Add to queue"):Click(); T.run(1)
assert(#K.Queue.List() == 1 and K.Queue.List()[1].n == 2 and Shows("Queue (1)") and Shows("To make"))
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7001); assert(K.Queue.List()[1].n == 1)
CF:Feature("crafts", "queue"):Set(false)
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 7001); assert(#K.Queue.List() == 0, "with its own feature off too")
assert(K.Queue.Add(7001, 1), "it's seen here"); K.Queue.Clear()
Button("Skill-up plan"):Click(); T.run(1); assert(Shows("Plan up to") and Shows("The cheapest way from 110"))
for _, b in ipairs(T.frames) do if b:IsVisible() and Under(b) and b:GetScript("OnEnter") then T.try("tip", b:GetScript("OnEnter"), b) end end
Button("Worth it?"):Click()

-- An enchant: something to put it on is picked first
S.Open(333); T.run(1); assert(S.Shown() and K.OpenLine() == 333 and K.Selected().id == 7004)
T.trade.targets = { ["Item-1"] = 9500 }
local menu
MenuUtil = { CreateContextMenu = function(_, fn) fn(nil, { CreateButton = function(_, _, pick) menu = pick end }) end }
Button("Enchant"):Click(); assert(menu and #T.trade.made == n + 2); menu()
Button("Enchant"):Click(); assert(T.trade.made[n + 3] == "7004 > Item-1", T.trade.made[n + 3])

-- The game's window for this visit, and back
Button("Game's window"):Click(); T.run(1)
assert(not S.Shown() and game:IsShown() and game:GetEffectiveScale() == 1 and game:GetParent():GetAlpha() == 1 and f.back:IsShown())
assert(T.trade.asked[#T.trade.asked] == 7004, "on the same recipe")
f.back:Click(); assert(S.Shown() and not f.back:IsShown())
Button("Game's window"):Click(); T.ShutTrade(); T.run(1); T.OpenTrade(197); T.run(1); assert(S.Shown(), "only for that visit")
-- Not ours to show: another player's recipes, and the page with all professions
T.ShutTrade(); T.run(1); T.trade.linked = true; T.OpenTrade(197); T.run(1)
assert(not S.Shown() and game:GetEffectiveScale() == 1); T.trade.linked = nil
T.ShutTrade(); T.run(1); T.book = true; T.OpenTrade(197); T.run(1)
assert(not S.Shown() and game:GetEffectiveScale() == 1); T.book = nil
game.BookPage:Hide(); game.CraftingPage:Show(); T.fire("TRADE_SKILL_SHOW"); T.run(1); assert(S.Shown())

-- Closing ours closes the trade skill, and the game's window with it
for _, b in ipairs(T.frames) do if b == ConvrgeForeverWorkshop.close then b:Click() end end
assert(not S.Shown() and not game:IsShown() and T.trade.line == 0); T.run(1)
SlashCmdList.CONVRGEFOREVER("craft"); T.run(1); assert(S.Shown(), "/cf craft")
-- Hidden values
UnitCastingInfo = function() return SECRET, SECRET, SECRET, SECRET, SECRET, SECRET end
T.fire("UNIT_SPELLCAST_START", SECRET); T.run(1); UnitCastingInfo = function() end
-- Off: everything as it was
f:Set(false); assert(not S.Shown() and game:IsShown() and game:GetEffectiveScale() == 1)
T.ShutTrade(); T.run(1); assert(game:GetParent() == UIParent)
T.OpenTrade(197); T.run(1); assert(not S.Shown() and CF:Feature("crafts", "recipeInfo").panel)
-- Another addon's window, or the Gamepad interface: ours keeps out
T.ShutTrade(); T.run(1); f:Set(true); InputUtil = { IsGamepadUIEnabled = function() return true end }
T.OpenTrade(197); T.run(1); assert(not S.Shown() and game:GetEffectiveScale() == 1)
