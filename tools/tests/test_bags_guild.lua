-- before: ConvrgeForeverDB = { modules = { bags = true } }
-- The guild bank window: tabs, taking and putting, the search through all tabs, logs, info, money.
local CF, G = CF_NS, CF_NS.Bags
local f = CF:Feature("bags", "guildBankWindow")
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
CF.Open("bags", "window")
f:Set(true); T.run(1)
assert(f.active and f.shut, "no guild bank on this client: it says so"); f:Set(false)

MAX_GUILDBANK_TABS = 8
rawset(Enum, "PlayerInteractionType", { GuildBanker = 10 })
C_GuildBank = { IsGuildBankEnabled = function() return true end }
local TABS = { { "Herbs", 1, true, true, 5, 3 }, { "Officers", 1, false, false, 0, 0 }, { "Gems", 1, true, false, 0, 0 } }
local content = { { [5] = { 100, 4 } }, { [1] = { 100, 1 } }, { [98] = { 101, 1 }, [2] = { 100, 9 } } }
local sent, current, asked, did, closed = {}, 1, {}, {}, 0
GetNumGuildBankTabs = function() return #TABS end
GetGuildBankTabInfo = function(i) if TABS[i] then return unpack(TABS[i]) end end
GetCurrentGuildBankTab = function() return current end
SetCurrentGuildBankTab = function(i) current = i end
GetGuildBankItemInfo = function(t, s) local i = sent[t] and content[t][s]; if i then return 134400, i[2], false, false, 1 end end
GetGuildBankItemLink = function(t, s) local i = sent[t] and content[t][s]; if i then return ("|cffffffff|Hitem:%d|h[Item %d]|h|r"):format(i[1], i[1]) end end
C_Item.GetItemInfo = function(v) local id = tonumber(v) or tonumber(v:match("item:(%d+)")); return "Item " .. id, "", 1, 1, 1, "", "", 1, "", 134400, 25 end
QueryGuildBankTab = function(t)
    asked[#asked + 1] = t
    C_Timer.After(0.2, function() sent[t] = true; T.fire("GUILDBANKBAGSLOTS_CHANGED") end)
end
QueryGuildBankLog = function(t) asked.log = t; T.fire("GUILDBANKLOG_UPDATE") end
QueryGuildBankText = function(t) asked.text = t; T.fire("GUILDBANK_UPDATE_TEXT", t) end
PickupGuildBankItem = function(t, s) did[#did + 1] = { "pick", t, s } end
AutoStoreGuildBankItem = function(t, s) did[#did + 1] = { "take", t, s } end
SplitGuildBankItem = function(t, s, n) did[#did + 1] = { "split", t, s, n } end
DepositGuildBankMoney = function(n) did[#did + 1] = { "money", n } end
GetGuildBankMoney = function() return 500000 end
GetGuildBankWithdrawMoney = function() return 20000 end
local may = true
CanWithdrawGuildBankMoney = function() return may end
GetNumGuildBankTransactions = function() return 2 end
GetGuildBankTransaction = function(_, i)
    if i == 1 then return "deposit", "Anna Reed", "|Hitem:100|h[Item 100]|h", 4, nil, nil, 0, 0, 2, 5 end
    return "move", nil, "|Hitem:101|h[Item 101]|h", 1, 1, 3, 0, 0, 0, 0
end
GetNumGuildBankMoneyTransactions = function() return 1 end
GetGuildBankMoneyTransaction = function() return "withdraw", "Bob Lee", 1234, 0, 1, 0, 0 end
GetGuildBankText = function() return "Take what you need." end
CanEditGuildTabInfo = function() return true end
SetGuildBankText = function(t, s) did[#did + 1] = { "text", t, s } end
CloseGuildBankFrame = function() closed = closed + 1; GuildBankFrame:Hide(); T.fire("GUILDBANKFRAME_CLOSED") end
HandleModifiedItemClick = function() return false end
local split = false
IsModifiedClick = function(k) return split and k == "SPLITSTACK" end
StackSplitFrame = { OpenStackSplitFrame = function(_, most, b) assert(most == 4); b:SplitStack(2) end }
CursorHasItem = function() return false end
local cursor
GetCursorInfo = function() if cursor then return unpack(cursor) end end
ClearCursor = function() cursor = nil end

f:Set(true); T.run(1)
assert(not f.shut)
local function Visit()
    if not GuildBankFrame then
        CreateFrame("Frame", "GuildBankFrame", UIParent):Hide()
        T.fire("ADDON_LOADED", "Blizzard_GuildBankUI")
    end
    GuildBankFrame:Show()
    T.fire("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 10); T.fire("GUILDBANKFRAME_OPENED"); T.run(1)
end
Visit()
local win = ConvrgeForeverGuildBank
assert(win:IsShown() and GuildBankFrame:GetParent():GetScale() < 0.1 and GuildBankFrame:IsShown())

local function Slot(s) for _, b in ipairs(T.frames) do if b.SplitStack and rawget(b, "SplitStack") and b:GetID() == s then return b end end end
for _, b in ipairs(T.frames) do if rawget(b, "SplitStack") then assert(b.GetID) end end
local function Button(text) for _, b in ipairs(T.frames) do if type(rawget(b, "text")) == "table" and b.text._text == text and b:IsShown() then return b end end end
local id = getmetatable(CreateFrame("Button")).__index
local b = assert(Slot(5), "a button for slot 5")
b:Click("RightButton"); assert(did[#did][1] == "take" and did[#did][2] == 1 and did[#did][3] == 5)
b:Click("LeftButton"); assert(did[#did][1] == "pick")
split = true; b:Click("LeftButton"); assert(did[#did][1] == "split" and did[#did][4] == 2); split = false
cursor = { "money", 700 }; b:Click("LeftButton"); assert(did[#did][1] == "money" and did[#did][2] == 700 and not cursor)
assert(not Button("Officers"), "tabs you can't look into aren't offered")
local ours = 0
G.EachButton(function() ours = ours + 1 end)
assert(ours == 0, "marks for bag slots stay off these")

-- The search asks for the tabs it hasn't seen, never for one it can't
asked = {}
win.search:SetText("item 100"); T.run(4)
assert(#asked == 1 and asked[1] == 3, "asked " .. #asked)
local list
for _, x in ipairs(T.frames) do if x:GetParent() == win.body and rawget(x, "data") then list = x end end
assert(list:IsShown() and #list.data == 2, "found " .. #list.data)
for _, r in ipairs(list.data) do if r.cols[1] == "Gems" then r.onClick() break end end
T.run(1)
assert(current == 3 and not list:IsShown())
win.search:SetText("")

Button("Log"):Click(); T.run(1)
assert(asked.log == 3 and #list.data == 2 and list.data[2].cols[1] == "2 days ago" and list.data[2].cols[2] == "Anna Reed")
assert(list.data[1].cols[4]:find("Herbs to Gems", 1, true) and list.data[1].cols[1] == "just now")
win.search:SetText("anna"); T.run(1); assert(#list.data == 1); win.search:SetText("")
Button("Money log"):Click(); T.run(1)
assert(asked.log == 9 and #list.data == 1 and list.data[1].cols[1] == "1 month ago")
Button("Info"):Click(); T.run(1)
assert(asked.text == 3 and Button("Change it"))

-- Money through the game's own questions
win.take:Click(); assert(T.popups[#T.popups].which == "GUILDBANK_WITHDRAW")
win.put:Click(); assert(T.popups[#T.popups].which == "GUILDBANK_DEPOSIT")
may = false; T.fire("GUILDBANK_UPDATE_MONEY"); T.run(1)
local n = #T.popups; win.take:Click(); assert(#T.popups == n, "nothing to take")

win:Hide(); T.run(1)
assert(closed == 1 and not GuildBankFrame:IsShown())
Visit(); assert(win:IsShown())
f:Set(false); T.run(1)
assert(closed == 1 and GuildBankFrame:IsShown()); GuildBankFrame:Hide(); T.run(1)
assert(GuildBankFrame:GetParent() == UIParent)
