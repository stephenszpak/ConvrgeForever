-- before: ConvrgeForeverDB = { modules = { bags = true } }; EllesmereUI = { }; EllesmereUIDB = {}; EUI_Bags = { RefreshInventory = function() end }; BankFrame = CreateFrame("Frame", "BankFrame", UIParent); BankFrame:Hide(); C_Bank = { FetchPurchasedBankTabIDs = function() return {} end }
-- EllesmereUI's bags and ours: theirs go off as a whole and only after a reload; marks one by one.
local CF, O = CF_NS, CF_NS.Overlaps
T.addons = { EllesmereUI = true, EllesmereUIBags = true }
local on = true
C_AddOns.GetAddOnEnableState = function() return on and 2 or 0 end
C_AddOns.DisableAddOn = function(n) assert(n == "EllesmereUIBags"); on = false end
local p = { showItemlevelInBags = true }
EllesmereUI._bagsDB = { profile = p }
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(10)
CF.Open("bags", "window"); CF.Open("bags", "marks")
local n = 0
for _, e in ipairs(O.list) do if e.key == "bagWindow" then n = n + 1 end end
assert(n == 1, "one entry for the bag window")

local level = CF:Feature("bags", "itemLevel")
level:Set(true)
assert(O.State(O.For("bags", "itemLevel")) == "theirs", "not in their bags unless asked")
level:SetOpt("eui", true)
assert(O.State(O.For("bags", "itemLevel")) == "both" and O.UseOurs(O.For("bags", "itemLevel")) and p.showItemlevelInBags == false and level:Opt("eui"))
p.showItemlevelInBags = true
O.UseTheirs(O.For("bags", "itemLevel"))
assert(level.active and not level:Opt("eui"))
assert(O.State(O.For("bags", "junkCoin")) == nil and O.State(O.For("bags", "boeMark")) == nil)

local bank = CF:Feature("bags", "bankWindow")
bank:Set(true); T.run(1)
local e = O.For("bags", "bankWindow")
assert(O.State(e) == "both" and bank.shut and BankFrame:GetParent() == UIParent)
assert(O.UseOurs(e) and not on and e.reload and O.State(e) == "ours")
assert(bank.shut and BankFrame:GetParent() == UIParent, "theirs is still there until the reload")
T.addons.EllesmereUIBags = nil
bank:Set(false); bank:Set(true); T.run(1)
assert(not bank.shut and BankFrame:GetParent() ~= UIParent)
