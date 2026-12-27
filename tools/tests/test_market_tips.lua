-- before: ConvrgeForeverDB = { modules = { market = true, crafts = true }, market = { features = { bestWay = { on = true, handIn = true, all = true }, priceTips = { paid = true } } } }
-- Prices on tooltips, and what bags and mail are worth.
local CF = CF_NS
rawset(Enum, "TooltipDataType", { Item = 0 })
rawset(Enum, "TooltipDataLineType", { SellPrice = 11 })
local hooks = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) if kind == 0 then hooks[#hooks + 1] = fn end end
local bind = {}
C_Item.GetItemInfo = function(id) id = tonumber(id) or tonumber(id:match("item:(%d+)")); return "Item " .. id, "|Hitem:" .. id .. "|h[Item]|h", 1, 1, 1, "", "", 20, "", 134400, id == 5 and 0 or 25, 7, 0, bind[id] or 0 end
local bag = {}
C_Container.GetContainerNumSlots = function(b) return b == 0 and 4 or 0 end
C_Container.GetContainerItemInfo = function(b, s) return b == 0 and bag[s] or nil end
MainMenuBarBackpackButton = CreateFrame("Button", nil, UIParent)
MainMenuBarBackpackButton.OnEnterInternal = function() GameTooltip:Show() end
CreateFrame("Frame", "ContainerFrameCombinedBags", UIParent); ContainerFrameCombinedBags:Hide()
CreateFrame("Frame", "MailFrame", UIParent); MailFrame:Hide()
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A, M = CF.Market, CF.modules.market
local function F(key) return CF:Feature("market", key) end
-- The best way to sell is gone; its hand-in line stays for whoever had it
assert(F("handInTips").active and not F("bestWay") and M.db.features.bestWay == nil); F("handInTips"):Set(false)
local clock = os.time()
time = function() return clock end

local tt = CreateFrame("GameTooltip", "TestTip", UIParent)
local lines
tt.AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. " = " .. b end
tt.AddLine = function(_, a) lines[#lines + 1] = a end
local where
tt.GetProcessingTooltipInfo = function() return where end
local function Tip(id, data, from)
    lines, where = {}, from
    if tt._scripts.OnTooltipCleared then tt._scripts.OnTooltipCleared(tt) end
    data = data or {}; data.id = id
    for _ = 1, 2 do for _, fn in ipairs(hooks) do T.try("tooltip", fn, tt, data) end end      -- twice, as some are
    local s = table.concat(lines, "\n"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return s
end
local function Has(s, what) assert(s:find(what, 1, true), "no '" .. what .. "' in:\n" .. s) end
local function Not(s, what) assert(not s:find(what, 1, true), "'" .. what .. "' in:\n" .. s) end

A.Saw(10, 12345, 9)
assert(Tip(10) == "")
local f = F("priceTips"); f:Set(true); f:SetOpt("style", "TEXT")
local s = Tip(10)
assert(s == "Auction house (just now) = 1g 23s\nVendor pays you = 25c", s)
f:SetOpt("age", false)
f:SetOpt("round", false); Has(Tip(10), "1g 23s 45c"); f:SetOpt("round", true)

-- Stacks, and Shift for the other one
bag[1] = { itemID = 10, stackCount = 5, isBound = false, hyperlink = "|Hitem:10|h[x]|h" }
local inBag = { getterName = "GetBagItem", getterArgs = { 0, 1 } }
Has(Tip(10, nil, inBag), "Auction house, each = 1g 23s"); Not(Tip(10, nil, inBag), "stack of")
T.shift = true; Has(Tip(10, nil, inBag), "Auction house, stack of 5 = 6g 17s"); Has(Tip(10, nil, inBag), "Vendor pays you, stack of 5 = 1s 25c"); Not(Tip(11), "stack of"); T.shift = nil
f:SetOpt("stack", "STACK"); Has(Tip(10, nil, inBag), "Auction house, stack of 5 = 6g 17s"); T.shift = true; Not(Tip(10, nil, inBag), "stack of"); T.shift = nil
f:SetOpt("stack", "BOTH"); Has(Tip(10, nil, inBag), "Auction house = 1g 23s each, 6g 17s for 5"); f:SetOpt("stack", "EACH"); f:SetOpt("age", true)

-- Bound and unsellable things only have a vendor; the game's own vendor line isn't said twice
bag[1].isBound = true; Not(Tip(10, nil, inBag), "Auction"); Has(Tip(10, nil, inBag), "Vendor pays you"); bag[1].isBound = false
bind[10] = 1; Not(Tip(10), "Auction"); bind[10] = nil
Not(Tip(10, { lines = { { type = 11 } } }), "Vendor pays you")
-- Unknown stays unknown, never 0
Not(Tip(12), "Auction"); f:SetOpt("unknown", true); Has(Tip(12), "Auction house = no price yet"); f:SetOpt("unknown", false)
-- Hidden values
lines = {}; for _, fn in ipairs(hooks) do T.try("hidden", fn, tt, { id = SECRET }); T.try("hidden", fn, tt, SECRET) end; assert(#lines == 0)

-- Old, from the guild, and the usual price
for i = 5, 1, -1 do clock = os.time() - i * 86400; A.Saw(20, 200, 5, 200, "scan") end
clock = os.time(); Has(Tip(20), "(1 day ago)"); A.Saw(20, 100, 5, 100, "guild")
Has(Tip(20), "Auction house (from your guild, just now) = 1s (50% below usual)\nUsual price = 2s")
A.Ledger.Bought = function() return 77, 3 end; Not(Tip(20), "ou paid")
-- A suffix has its own price
A.Saw("30:523", 5000, 1); Has(Tip(30, { hyperlink = "|Hitem:30::::::523::60|h[x]|h" }), "50s"); Not(Tip(30), "50s")
-- Auctionator writes these itself
T.addons = { Auctionator = true }; Not(Tip(10), "Auction"); f:SetOpt("leave", false); Has(Tip(10), "Auction"); T.addons = nil

-- Vendors that always have it
C_MerchantFrame = { GetItemInfo = function(i) return ({ { price = 500, stackCount = 5, numAvailable = -1 }, { price = 70, stackCount = 1, numAvailable = 2 }, { price = 9, stackCount = 1, numAvailable = -1, hasExtendedCost = true } })[i] end }
GetMerchantNumItems = function() return 3 end
GetMerchantItemID = function(i) return ({ 10, 41, 42 })[i] end
f:Set(false); F("soldByVendors"):Set(true); T.fire("MERCHANT_SHOW")
s = Tip(10); Has(s, "Vendor sells it for = 1s (cheaper than the auction house)"); assert(Tip(41) == "" and Tip(42) == "")
F("soldByVendors"):Set(false)

-- Materials, and what is left after the auction house takes its 5%
CF.Crafts.ByItem = function(id) return id == 10 and { { id = 1, makes = 2, reagents = { { 20, 4 } } }, { id = 2, makes = 1, reagents = { { 99, 1 } } } } or {} end
CF.Crafts.Known = function(id) return id == 2 end
F("craftCost"):Set(true); s = Tip(10); Has(s, "Materials cost, each = 2s\nProfit if you make and sell it, each = 1g 15s")
A.Saw(10, 100, 9); Has(Tip(10), "Loss if you make and sell it, each = 1s 5c"); A.Saw(10, 12345, 9)
F("craftCost"):SetOpt("profit", false); assert(Tip(10) == "Materials cost, each = 2s", Tip(10)); F("craftCost"):SetOpt("profit", true)
CF.Crafts.ByItem = function(id) return id == 10 and { { id = 1, makes = 1, reagents = { { 20, 4 }, { 99, 1 } } } } or {} end
assert(Tip(10) == "Materials cost = more than 4s (1 without a price)", Tip(10))
F("craftCost"):SetOpt("who", "MINE"); assert(Tip(10) == ""); F("craftCost"):Set(false)

-- Who takes it
F("handInTips"):Set(true); Has(Tip(12843), "Can be handed in = Argent Dawn"); assert(Tip(5) == ""); F("handInTips"):Set(false)

-- Crates: every bundle by what all of it goes for, the cheapest first; with the Orders tab off
assert(not F("crates").active)
local own = {}
C_Item.GetItemCount = function(id) return own[id] or 0 end
F("crateTips"):Set(true)
s = Tip(248693); Has(s, "Fill it with one of these\n40 Item 4338 = no price\n20 Item 4234 = no price\nScan the auction house"); Not(s, "cheapest")
A.Saw(4234, 940, 5); s = Tip(248693); Has(s, "20 Item 4234 = 1g 88s\n40 Item 4338 = no price"); Not(s, "cheapest")
clock = os.time() - 3 * 3600; A.Saw(4338, 119, 5); clock = os.time()
own[4338] = 10; s = Tip(248693)
Has(s, "Fill it with one of these (prices from 3 h ago)\n40 Item 4338 (have 10) = 47s 60c cheapest\n20 Item 4234 = 1g 88s\nStill to buy: 30 Item 4338 = 35s 70c")
own[4338], own[4234] = nil, 20; s = Tip(248693)        -- what you have is worth its price too
Has(s, "40 Item 4338 = 47s 60c cheapest\n20 Item 4234 (have 20) = 1g 88s"); Not(s, "Still to buy")
local o = A.Orders.Of(248693); assert(o.options[1].cheapest and o.options[1].whole == 4760 and o.options[2].cost == 0 and o.priced == 2)
-- A writ says what its item goes for; a filled crate and other things nothing
Has(Tip(264011), "It asks for\n1 Item 3391 = no price"); assert(Tip(248765) == "" and Tip(5) == "" and A.Orders.Of(5) == nil)
-- One that's not in our list, from its own words
local known = { ["Mageweave Cloth"] = 4338, ["Heavy Leather"] = 4234 }
A.FindKey = function(name) return known[name] end
s = Tip(777001, { lines = { { leftText = "Crate" }, { leftText = "Fill the crate with any bundle from the following list:\n\n- 40 Mageweave Cloth\n- 20 Heavy Leather\n- 5 Strange Dust" } } })
Has(s, "40 Item 4338 = 47s 60c cheapest\n20 Item 4234 (have 20) = 1g 88s\n5 Strange Dust = no price")
assert(Tip(777001, { lines = { { leftText = SECRET }, { leftText = "- 40 Mageweave Cloth" } } }) == "" and Tip(777001, { lines = SECRET }) == "")
F("crateTips"):Set(false)

-- Bags
f:SetOpt("leave", true)
assert(A.Worth(10) == 12345 and A.Worth(10, true) == 25 and A.Worth(5) == nil and A.Worth(5, true) == 0)
bag[1].stackCount, bag[2], bag[3] = 2, { itemID = 10, stackCount = 1, isBound = true }, { itemID = 5, stackCount = 1, isBound = false }
local b = F("bagWorth"); b:Set(true); T.run(1)
local function Box() for _, x in ipairs(T.frames) do if x.label and x.label._text and x.label._text:find("^Bags ") then return x end end end
assert(not Box())
ContainerFrameCombinedBags:Show(); T.run(1)
assert(Box():IsShown() and Box().label:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") == "Bags worth 2g 47s", Box().label:GetText())
ContainerFrameCombinedBags:Hide(); assert(not Box():IsShown())
b:SetOpt("where", "FREE"); assert(Box():IsShown())
lines = {}
GameTooltip.AddDoubleLine, GameTooltip.AddLine, GameTooltip.GetOwner = tt.AddDoubleLine, tt.AddLine, function() return MainMenuBarBackpackButton end
MainMenuBarBackpackButton:OnEnterInternal()
s = table.concat(lines, "\n"); Has(s, "Your bags are worth"); Has(s, "Without 1 stack that has no price yet"); GameTooltip:Hide()
b:Set(false); assert(not Box():IsShown())

-- Mail
GetInboxNumItems = function() return 3, 3 end
GetInboxHeaderInfo = function(i) return nil, nil, "A", "B", i == 1 and 5000 or 0, i == 3 and 100 or 0, 3, i > 1 and 1 or nil end
GetInboxItem = function(i, a) if i > 1 and a == 1 then return "x", 10, 1, 3 end end
F("mailWorth"):Set(true); MailFrame:Show(); T.fire("MAIL_SHOW"); T.fire("MAIL_INBOX_UPDATE"); T.run(1)
local note; for _, x in ipairs(T.frames) do if x._parent == MailFrame and x.label then note = x end end
assert(note and note:IsShown() and note.label:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") == "Items worth 3g 70s   Money 50s   1 to pay for, not counted", note and note.label:GetText())
F("mailWorth"):Set(false); assert(not note:IsShown())
CF.Open("market", "tooltips"); T.run(1)
