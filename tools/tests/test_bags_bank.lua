-- before: ConvrgeForeverDB = { modules = { bags = true, stash = true, loot = false } }; BankFrame = CreateFrame("Frame", "BankFrame", UIParent); BankFrame:Hide()
-- The bank window: opens with the game's put aside, closes it, buys through the game's button, puts trade goods away.
local CF, G = CF_NS, CF_NS.Bags
Enum.BankType = { Character = 0, Account = 2 }
rawset(Enum, "BagIndex", { Backpack = 0, CharacterBankTab_1 = 6, CharacterBankTab_2 = 7, AccountBankTab_1 = 15, Characterbanktab = -2, Accountbanktab = -3 })
local closed, account, used, money = 0, false, {}, nil
C_Bank = {
    CloseBankFrame = function() closed = closed + 1; BankFrame:Hide(); T.fire("BANKFRAME_CLOSED") end,
    CanViewBank = function(t) return t == 0 or account end, CanUseBank = function() return true end,
    FetchPurchasedBankTabIDs = function(t) return t == 0 and { 6, 7 } or { 15 } end,
    FetchPurchasedBankTabData = function(t) return t == 0 and { { ID = 6, name = "", icon = 1 }, { ID = 7, name = "", icon = 1 } } or { { ID = 15, name = "", icon = 1 } } end,
    FetchMaxNumBankTabs = function() return 7 end, HasMaxBankTabs = function() return false end, CanPurchaseBankTab = function() return true end,
    FetchNextPurchasableBankTabData = function() return { tabCost = 1000, canAfford = true } end, ShouldUsePlayerBagsInBank = function() return true end,
    DoesBankTypeSupportMoneyTransfer = function(t) return t == 2 end, FetchDepositedMoney = function() return 12345 end, FetchBankLockedReason = function() end,
    IsItemAllowedInBankType = function() return true end,
}
C_Bank.PurchaseBankTab = function() error("only the game's own code may do that") end
local world = { [0] = { { 20, 5 }, { 21, 1 }, { 22, 3 }, { 20, 2 } }, [6] = { [2] = { 20, 1 } }, [7] = {}, [15] = {} }
local class = { [20] = 7, [21] = 2, [22] = 7 }
local real = C_Item.GetItemInfoInstant
C_Item.GetItemInfoInstant = function(id) if class[id] then return id, "Kind", "", "", 1, class[id], 0 end return real(id) end
local SIZE = { [0] = 16, [6] = 4, [7] = 2, [15] = 4 }
C_Container.GetContainerNumSlots = function(b) return SIZE[b] or 0 end
C_Container.GetContainerItemInfo = function(b, s)
    local i = world[b] and world[b][s]
    return i and { itemID = i[1], stackCount = i[2], quality = 1, isBound = false, isLocked = false, hasNoValue = false, hasLoot = false, hyperlink = "|Hitem:" .. i[1] .. "|h[x]|h", iconFileID = 5 }
end
C_Container.GetContainerItemID = function(b, s) local i = world[b] and world[b][s]; return i and i[1] end
local picked
C_Container.PickupContainerItem = function(b, s) picked = { b, s } end
CursorHasItem = function() return false end
C_Container.UseContainerItem = function(b, s, unit, kind)
    assert(b == 0 and not unit and not T.combat)
    used[#used + 1] = { world[b][s][1], kind }
    local to = world[kind == 0 and 6 or 15]
    for n = 1, 4 do if not to[n] then to[n] = world[b][s]; world[b][s] = nil; return end end
end
-- The game: its window closes the bank when it goes
BankFrame:SetScript("OnHide", function() C_Bank.CloseBankFrame() end)
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
CF.Open("bags", "window")
local f = CF:Feature("bags", "bankWindow")
local function Open() BankFrame:Show(); T.fire("BANKFRAME_OPENED"); T.run(1) end
local win = function() return _G.ConvrgeForeverBank end

Open(); assert(not win() and BankFrame:GetParent() == UIParent); BankFrame:Hide(); T.run(1)

-- Switched on at the open bank: the game's window is left alone until it's closed
Open(); f:Set(true); T.run(1)
assert(BankFrame:GetParent() == UIParent and closed == 1, "closed " .. closed)
BankFrame:Hide(); T.run(1)
local holder = BankFrame:GetParent()
assert(holder ~= UIParent and holder:GetScale() < 0.1 and holder:GetAlpha() == 0)
closed = 0

Open()
assert(win():IsShown() and closed == 0 and BankFrame:IsShown() and G.BankShown())
local n = 0
G.EachButton(function(_, bag) if bag == 6 or bag == 7 then n = n + 1 end end)
assert(n > 0, "the bank's buttons are there")
assert(win().buy and win().buy:IsShown() and win().buy:GetAttribute("overrideBankType") == 0 and win().buy._scripts.OnClick == nil, "buying is the game's own button")

-- A folded section shows its title only
local function Count() local c = 0; G.EachButton(function(_, bag) if bag == 6 or bag == 7 then c = c + 1 end end) return c end
local all = Count()
G.SetFolded(G.SectionOf(G.Item(6, 2)), true); T.run(1)
assert(Count() == all - 1, "folded in the bank too"); G.SetFolded(G.SectionOf(G.Item(6, 2)), false); T.run(1)

-- Trade goods, except what's kept
CF.Protect.Keep(22, true)
for _, b in ipairs(T.frames) do if b.text and rawget(b, "_scripts").OnClick and type(b.text) == "table" and b.text._text == "Put trade goods away" then b:Click() end end
T.run(4)
assert(#used == 2 and used[1][1] == 20 and used[1][2] == 0 and world[0][3] and world[0][2], "moved " .. #used)
assert(closed == 0)

-- The Warband bank, once there is one
account = true; T.fire("BANK_TABS_CHANGED", 2); T.run(1)
local tab
for _, b in ipairs(T.frames) do if rawget(b, "key") == "Account" and b:IsShown() then tab = b end end
tab:Click(); T.run(1)
assert(win().put:IsShown() and win().money:GetText() ~= "")
win().put:Click()
assert(T.popups[#T.popups].which == "BANK_MONEY_DEPOSIT" and T.popups[#T.popups].data.bankType == 2)

-- The game's window for once, then ours again
win().game:Click(); T.run(1)
assert(not win():IsShown() and closed == 0 and holder:GetScale() == 1 and holder:GetAlpha() == 1)
BankFrame:Hide(); T.run(1)
assert(holder:GetScale() < 0.1); closed = 0
Open(); assert(win():IsShown())
win():Hide(); T.run(1)
assert(closed >= 1 and not BankFrame:IsShown(), "closing ours closes the bank")

-- In and out of combat with it open, then off: the game's own is back
Open()
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.fire("BAG_UPDATE", 6); T.run(1); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
closed = 0
f:Set(false); T.run(1)
assert(not win():IsShown() and closed == 0 and BankFrame:IsShown() and holder:GetScale() == 1, "the bank stays open in the game's window")
BankFrame:Hide(); T.run(1)
assert(BankFrame:GetParent() == UIParent)

-- Away from it: what Stash remembers
SlashCmdList.CONVRGEFOREVER("bank"); T.run(1)
assert(ConvrgeForeverBankAway:IsShown())
local S = CF.modules.stash
S.Current().bank = { [20] = 7 }
SlashCmdList.CONVRGEFOREVER("bank"); T.run(1)
local list
for _, x in ipairs(T.frames) do if x:GetParent() == ConvrgeForeverBankAway.body and rawget(x, "data") then list = x end end
assert(#list.data == 1 and list.data[1].cols[2] == 7)

-- Another addon shows the bank
T.addons = { Bagnon = true }
f:Set(true); T.run(1)
assert(f.shut and BankFrame:GetParent() == UIParent)
Open(); assert(not win():IsShown())
