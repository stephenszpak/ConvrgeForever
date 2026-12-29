-- before: ConvrgeForeverDB = { modules = { bags = true, loot = true } }; T.GameBags(); GetKeyRingSize = function() return 4 end
-- The bag window follows the game's bags, in combat too, and gives way to other bag addons.
local CF, G = CF_NS, CF_NS.Bags
local f = CF:Feature("bags", "bagWindow")
local items = { [1] = { "Silk", 1, 7, 5, "", 20 }, [2] = { "Sword", 3, 2, 7, "INVTYPE_WEAPON", 1, 65, 2 }, [3] = { "Tooth", 0, 15, 0, "", 5 }, [4] = { "Old key", 1, 13, 0, "", 1 } }
T.Bags(items, { [0] = { size = 16, { 1, 5 }, { 2 }, { 3 } }, [1] = { size = 8 }, [2] = { size = 6, family = 4 }, [-1] = { size = 4, { 4 } } })
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(1)
local function Said(text) for _, l in ipairs(T.printed) do if l:find(text, 1, true) then return true end end return false end

-- Another bag addon: ours stay shut and nothing of the game's is touched
T.addons = { Bagnon = true }
f:Set(true); T.run(5)
assert(Said("Bagnon is showing your bags") and ContainerFrameCombinedBags:GetParent() == UIParent and not ConvrgeForeverBagWindow)
ToggleAllBags(); T.run(1); G.OpenBags(); ToggleAllBags()
f:Set(false)
T.addons = nil

f:Set(true); T.run(6)
local win = ConvrgeForeverBagWindow
assert(win and not win:IsShown() and ContainerFrameCombinedBags:GetParent() ~= UIParent)
local function Open() T.run(0.25); return win:IsShown() end
local function Same() assert(win:IsShown() == ContainerFrameCombinedBags:IsShown(), "the game and we disagree") end

-- Keys
ToggleAllBags(); assert(Open()); Same()
ToggleAllBags(); assert(not Open()); Same()
T.partly = true                         -- the game thinks not all bags were open: one press still closes
ToggleAllBags(); assert(Open())
ToggleAllBags(); assert(not Open()); Same()
T.partly = nil
ToggleBackpack(); assert(Open()); CloseAllBags(); assert(not Open())
T.combat = true
ToggleAllBags(); assert(Open()); ToggleAllBags(); assert(not Open())
T.combat = false

-- Closed with our button or Escape: the game's are closed too
ToggleAllBags(); Open(); win:Hide(); Same()

-- Vendors
CreateFrame("Frame", "MerchantFrame", UIParent)
OpenAllBags(MerchantFrame); assert(Open()); CloseAllBags(MerchantFrame); assert(not Open())
G.OpenBags(); assert(Open()); OpenAllBags(MerchantFrame); Open(); CloseAllBags(MerchantFrame)
assert(Open(), "opened by hand before: it stays")
G.CloseBags(); assert(not Open()); Same()
f:SetOpt("atVendor", false)
OpenAllBags(MerchantFrame); assert(not Open()); Same()
f:SetOpt("atVendor", true)
CloseAllBags()

-- What's in it
ToggleAllBags(); Open()
local shown = {}
G.EachButton(function(_, bag, slot) shown[bag .. ":" .. slot] = true end)
assert(shown["0:1"] and shown["0:2"] and shown["-1:1"] and shown["2:1"] and shown["0:4"] and not shown["0:5"])
assert(win.free:GetText() == "21 of 24 free", win.free:GetText())
f:SetOpt("special", "HIDE"); f:SetOpt("keyring", false)
shown = {}
G.EachButton(function(_, bag, slot) shown[bag .. ":" .. slot] = true end)
assert(not shown["-1:1"] and not shown["2:1"] and shown["0:1"])
f:SetOpt("byType", false); f:SetOpt("foldEmpty", false); f:SetOpt("special", "MIX")
local n = 0
G.EachButton(function() n = n + 1 end)
assert(n == 30, n)
for _, o in ipairs({ { "bottom", true }, { "columns", 20 }, { "theme", "peatfire" }, { "scale", 150 }, { "alpha", 40 }, { "bagRow", true }, { "glow", false } }) do f:SetOpt(o[1], o[2]) end
assert(not f.failed and win:GetWidth() > 700)
f:SetOpt("scale", 100); f:SetOpt("size", 56); f:SetOpt("columns", 8); f:SetOpt("scale", 150)
assert(win:GetHeight() <= UIParent:GetHeight())

-- Searching
local function Finds(text, slot) return G.Matcher(text)(G.Item(0, slot)) end
assert(G.Matcher("  ") == nil)
assert(Finds("sil", 1) and not Finds("sil", 2) and Finds("BoE", 2) and not Finds("boe", 1) and Finds(">60", 2) and not Finds(">70", 2) and not Finds(">0", 1))
assert(Finds("<=65 blue", 2) and Finds("!junk", 1) and not Finds("!junk", 3) and Finds("grey", 3) and Finds("sword boe", 2) and not Finds("sword grey", 2))
G.SetSearch("linen boe")
assert(T.itemSearch == "linen" and not Finds("linen", 1))
T.bags[0][2].filtered = true
T.fire("INVENTORY_SEARCH_UPDATE")
assert(Finds("linen", 1) and not Finds("linen", 2), "what the game's own search finds counts")
win:Hide()
assert(T.itemSearch == "")

-- Loot's row of free slots goes under it, and home again
local loot = CF:Feature("loot", "bagSpace")
ToggleAllBags(); Open()
loot:Set(true)
local row
for _, x in ipairs(T.frames) do local _, rel = x:GetPoint(); if rel == win and x:GetParent() == UIParent then row = x end end
assert(row, "docked")
ToggleAllBags(); Open()
assert(select(2, row:GetPoint()) == UIParent)
loot:Set(false)

-- Off again: everything is the game's
f:Set(false); T.run(1)
assert(ContainerFrameCombinedBags:GetParent() == UIParent and not win:IsShown())
ToggleAllBags(); T.run(1)
assert(ContainerFrameCombinedBags:IsShown() and not win:IsShown())
-- And on, with them open
f:Set(true); T.run(1)
assert(win:IsShown())
SlashCmdList.CONVRGEFOREVER("bags open"); assert(not Open())
