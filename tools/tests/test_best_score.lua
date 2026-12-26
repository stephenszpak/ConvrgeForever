-- before: ConvrgeForeverDB = { modules = { best = true } } NotifyInspect = function(u) ASKED[#ASKED + 1] = u end; ASKED = {}; TIPS = {}; TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) TIPS[#TIPS + 1] = { kind, fn } end }; rawset(Enum, "TooltipDataType", { Item = 0, Spell = 1, Unit = 2 })
-- The gear score: the sum, who is read when, what others say, and the window.
local CF = CF_NS
local X = CF.Best
local ITEMS = { [1] = { 60, 3 }, [2] = { 60, 4 }, [3] = { 30, 2 }, [7] = { 60, 3, "INVTYPE_2HWEAPON" } }
local late = {}
local function ID(i) return type(i) == "number" and i or tonumber(tostring(i):match("item:(%d+)")) end
local function Link(id) return ("|Hitem:%d:0:0:0:0:0:0|h[Thing %d]|h"):format(id, id) end
C_Item.GetItemInfoInstant = function(i) local x = ITEMS[ID(i)]; return ID(i), "", "", x and x[3] or "INVTYPE_HEAD", 134400, 4, 0 end
C_Item.GetDetailedItemLevelInfo = nil
C_Item.GetItemInfo = function(i) local id = ID(i); local x = ITEMS[id]; if not x or late[id] then return end return "Thing " .. id, Link(id), x[2], x[1], 1, "", "", 1, "", 134400, 25, 4, 0, 2 end
local P = { player = { "Player-70-0000ABCD", "Tester", {} } }
local function All(id) local t = {}; for _, s in ipairs(X.GEAR) do t[s] = id end return t end
function GetInventoryItemLink(u, s) local p = P[u]; local id = p and p[3][s]; return id and Link(id) or nil end
function GetInventoryItemID(u, s) local p = P[u]; return p and p[3][s] end
function UnitGUID(u) return P[u] and P[u][1] end
function UnitName(u) if P[u] then return P[u][2] end end
function UnitClass(u) if P[u] then return "Mage", "MAGE", 8 end end
function UnitExists(u) return P[u] ~= nil end
function UnitIsPlayer(u) return P[u] ~= nil end
function UnitIsVisible(u) return P[u] ~= nil and not P[u].far end
CanInspect, CheckInteractDistance = UnitIsVisible, UnitIsVisible
function UnitTokenFromGUID(g) for u, p in pairs(P) do if p[1] == g and u ~= "player" then return u end end end
local grouped = false
function IsInGroup(c) return grouped and c == nil end
InspectFrame = CreateFrame("Frame", "InspectFrame", UIParent); InspectFrame:Hide()
P.player[3] = All(1)
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)

-- The sum
local score, whole, average = X.GearScore("player"); assert(score == 600 and whole and average == 60, score)
assert(X.GearScore(All(2)) == 690 and X.GearScore({}) == nil)
local t = All(1); t[1] = nil; local less = X.GearScore(t); assert(less < 600 and less > 540)
t = All(1); t[16], t[17] = 7, nil; assert(X.GearScore(t) == 600, "two hands"); t[16] = 1; assert(X.GearScore(t) < 600)
late[1] = true; score, whole = X.GearScore(All(1)); assert(not whole); late[1] = nil

-- Off: nobody is read and nothing sent
local f = CF:Feature("best", "gearScore")
grouped = true
P.party1, P.party2 = { "Player-70-1", "Anna Reed", All(2) }, { "Player-70-2", "Bram Stone", All(3), far = true }
T.fire("GROUP_ROSTER_UPDATE"); T.run(10); assert(#ASKED == 0)
local function Said() local out = {}; for _, m in ipairs(T.sent or {}) do if m[2]:find("gearscore") then out[#out + 1] = m end end return out end
assert(#Said() == 0)
-- On: one at a time, those within reach
f:Set(true); T.run(4); assert(#ASKED == 1 and ASKED[1] == "party1", #ASKED); assert(not X.Seen("party1"))
T.fire("INSPECT_READY", "Player-70-1"); T.run(1)
local r = X.Seen("party1"); assert(r and r.score == 690 and r.average == 60 and r.name == "Anna Reed" and r.from == "read")
assert(#Said() >= 1 and Said()[1][2]:find("%?1:600:600:%d*:60:MAGE") and Said()[1][3] == "PARTY", Said()[1] and Said()[1][2])
T.run(30); assert(#ASKED == 1, "read again too soon"); P.party2.far = nil; T.run(20); assert(ASKED[2] == "party2")
-- No answer: left alone for a minute. In a fight, or with the player's own inspect window open: nobody
T.run(30); assert(#ASKED == 2); T.combat = true; T.run(120); assert(#ASKED == 2); T.combat = false
InspectFrame:Show(); T.fire("PLAYER_REGEN_ENABLED"); T.run(60); assert(#ASKED == 2, "while inspecting"); InspectFrame:Hide(); T.run(10); assert(#ASKED == 3)
-- Somebody else asks: ours steps back, and what comes is used
NotifyInspect("target"); assert(#ASKED == 4); T.run(3); assert(#ASKED == 4)
P.party2[3][5] = nil; T.fire("INSPECT_READY", "Player-70-2"); T.run(1); assert(X.Seen("party2").score < 300)
-- Read halfway: said so, and asked again later
late[2] = true; f:Set(false); f:Set(true); late[2] = nil

-- What others say: checked
local function Hear(text, from, channel) T.fire("CHAT_MSG_ADDON", "CVRGE", "1:gearscore:1:1:1:" .. text, channel or "PARTY", from) end
P.party3 = { "Player-70-3", "Cora Vale", {} }; T.fire("GROUP_ROSTER_UPDATE")
for _, bad in ipairs({ "1:99999:600:0:60:MAGE", "1:600:600:0:99:MAGE", "1:600:600:99:60:MAGE", "1:900:100:0:60:MAGE", "1:600:600:0:60:CAKE", "rubbish", "1:500:500:0:59:MAGE" }) do
    Hear(bad, "Cora Vale"); assert(not X.Seen("party3"), bad)
end
Hear("1:500:500:2:60:MAGE", "Stranger Danger"); Hear("1:500:500:2:60:MAGE", "Cora Vale", "GUILD"); assert(not X.Seen("party3"))
Hear("1:500:500:2:60:MAGE", "Cora Vale"); r = X.Seen("party3"); assert(r.score == 500 and r.average == 50 and r.missing == 2 and r.from == "told")
f:SetOpt("tellGroup", false); local n = #Said(); Hear("?1:510:500:2:60:MAGE", "Cora Vale"); T.run(10); assert(X.Seen("party3").score == 500 and #Said() == n); f:SetOpt("tellGroup", true)

-- Tooltips
local lines = {}
function GameTooltip:AddLine(s) lines[#lines + 1] = s end
function GameTooltip:AddDoubleLine(a, b) lines[#lines + 1] = a .. " " .. b end
local function Tip(guid)
    lines = {}
    if GameTooltip._scripts.OnTooltipCleared then GameTooltip._scripts.OnTooltipCleared(GameTooltip) end
    for _, tip in ipairs(TIPS) do if tip[1] == 2 then tip[2](GameTooltip, { guid = guid }) end end
    return table.concat(lines, "\n")
end
local s = Tip("Player-70-1"); assert(s:find("Gear score 690") and s:find("Average item level 60.0") and s:find("%% above your group"), s)
s = Tip("Player-70-3"); assert(s:find("500 .*theirs") and s:find("below your group") and s:find("2 pieces have no enchant"), s)
assert(Tip("Creature-0-1-1-1-55-1") == "" and Tip(SECRET) == "")
CF.modules.best.db.scores.Other = { score = 300, name = "Other" }; f:SetOpt("against", "OWN"); assert(Tip("Player-70-3"):find("67%% above your other character"), Tip("Player-70-3"))
X.Rank = function(slot, spec, o) assert(o.level == 60); return { { item = { id = 2 } }, { item = { id = 2 } } } end
X.Specs = function() return { { key = "MAGE.fire", name = "Fire" } } end
f:SetOpt("against", "BEST"); Tip("Player-70-3"); T.run(6); s = Tip("Player-70-3"); assert(s:find("72%% of the best"), s)
f:SetOpt("against", "NONE"); f:SetOpt("tooltip", false); assert(Tip("Player-70-1") == ""); f:SetOpt("tooltip", true)
-- Somebody pointed at: only when wanted
P.mouseover = { "Player-70-9", "Dora Hill", All(1) }; n = #ASKED; T.run(20); n = #ASKED
T.fire("UPDATE_MOUSEOVER_UNIT"); T.run(3); for i = n + 1, #ASKED do assert(ASKED[i] ~= "mouseover") end
f:SetOpt("nearby", true); InspectFrame:Hide(); f:SetOpt("group", false); T.run(80); T.fire("UPDATE_MOUSEOVER_UNIT"); assert(Tip("Player-70-9") == ""); GameTooltip:Show(); T.run(3); assert(ASKED[#ASKED] == "mouseover")
T.fire("INSPECT_READY", "Player-70-9"); T.run(1); assert(table.concat(lines, " "):find("Gear score 600"), "added while it's up")
-- Hidden values
T.fire("INSPECT_READY", SECRET); P.target = { SECRET, SECRET, {} }; T.fire("PLAYER_TARGET_CHANGED"); T.run(3)

-- The window
SlashCmdList.CONVRGEFOREVER("score"); T.run(1)
local w = ConvrgeForeverGearScores; assert(w:IsShown() and #w.list.data == 4 and w.list.data[1].cols[2] == "690", #w.list.data)
assert(w.sum:GetText():find("Average"), w.sum:GetText())
w.again:Click(); T.run(1); assert(w:IsShown())
f:Set(false); assert(not w:IsShown()); n = #ASKED; T.run(60); T.fire("INSPECT_READY", "Player-70-1"); T.run(2); assert(#ASKED == n and Tip("Player-70-1") == "")
T.printed = {}; SlashCmdList.CONVRGEFOREVER("score"); assert(not w:IsShown() and T.printed[1]:find("off"))
