-- before: ConvrgeForeverDB = { modules = { loot = true }, loot = { features = { rollBars = { on = true }, rollLog = { on = true, limit = 10 } } } }
-- Roll bars: the game's windows are only covered while a bar shows the same roll, nothing
-- is rolled without a click, and results find their bar. Loot rolls: the session's log.
local CF = CF_NS
local L = CF.Loot
local LINK = "|Hitem:%d|h[Thing %d]|h"
local rolls, rolled, pad, drops = {}, {}, false, {}
local function Roll(id, item, more)
    local r = { item = item, left = 60000, can = { true, true, false, false }, name = "Thing " .. item }
    for k, v in pairs(more or {}) do r[k] = v end
    rolls[id] = r
end
function GetLootRollItemInfo(id)
    local r = rolls[id]
    if not r or not r.name then return end
    return 1, r.name, 1, 3, r.bop or false, r.can[1], r.can[2], r.can[3], 1, 2, 3, 200, r.can[4]
end
function GetLootRollItemLink(id) return LINK:format(rolls[id].item, rolls[id].item) end
function GetLootRollTimeLeft(id) return rolls[id] and rolls[id].left or 0 end
function GetActiveLootRollIDs() local t = {}; for id in pairs(rolls) do t[#t + 1] = id end return t end
C_Loot = { GetLootRollDuration = function() return 60000 end }
function RollOnLoot(id, kind) rolled[#rolled + 1] = id .. ":" .. kind end
function ConfirmLootRoll() end
InputUtil = { IsGamepadUIEnabled = function() return pad end }
LOOT_ROLL_INELIGIBLE_REASON1 = "Not your class."
C_LootHistory = {
    GetAllEncounterInfos = function() return { { encounterID = 5 } } end,
    GetInfoForEncounter = function() return { encounterName = "Onyxia" } end,
    GetSortedDropsForEncounter = function() local t = {}; for k in pairs(drops) do t[#t + 1] = { lootListKey = k } end return t end,
    GetSortedInfoForDrop = function(_, k) return drops[k] end,
}
-- The game's windows, as it runs them: four, and the rest wait.
GroupLootContainer = { waitingRolls = {} }
for i = 1, 4 do
    local g, b = CreateFrame("Frame", "GroupLootFrame" .. i, UIParent), nil
    g:Hide()
    b = CreateFrame("Button", nil, g)
    g.button, b.mouse = b, true
    b.EnableMouse = function(self, v) self.mouse = v end
    b.IsMouseEnabled = function(self) return self.mouse end
    g.IsMouseEnabled = function() return false end
    g.GetChildren = function() return b end
    b.GetChildren = function() end
end
function GroupLootContainer_AddFrame(_, g) g:Show() end
function GroupLootContainer_AddRoll(id)
    for i = 1, 4 do
        local g = _G["GroupLootFrame" .. i]
        if not g:IsShown() then g.rollID = id; GroupLootContainer_AddFrame(GroupLootContainer, g) return end
    end
    table.insert(GroupLootContainer.waitingRolls, { rollID = id })
end
local function Start(id) GroupLootContainer_AddRoll(id, 60000); T.fire("START_LOOT_ROLL", id, 60000) end
local function Cancel(id)
    rolls[id] = nil
    for i = 1, 4 do local g = _G["GroupLootFrame" .. i]; if g:IsShown() and g.rollID == id then g:Hide() end end
    T.fire("CANCEL_LOOT_ROLL", id)
end
local function Covered(i) local g = _G["GroupLootFrame" .. i]; return g:GetAlpha() == 0 and not g.button.mouse end
local function Free(i) local g = _G["GroupLootFrame" .. i]; return g:GetAlpha() == 1 and g.button.mouse end
local function Count() local n = 0; for _ in pairs(L.RollBars()) do n = n + 1 end return n end
local function Person(name, state, roll, me) return { playerName = name, playerClass = "MAGE", state = state, roll = roll, isSelf = me or false, isWinner = false } end
local function Update(k) T.fire("LOOT_HISTORY_UPDATE_DROP", 5, k) end

-- One was already running when we logged in, with no window of the game's
Roll(1, 101)
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD")
local f, log = CF:Feature("loot", "rollBars"), CF:Feature("loot", "rollLog")
local bars = L.RollBars()
assert(f.active and Count() == 1 and bars[1], "a roll from before the reload")

-- Several at once, each covered; one that can't be read is left to the game
Roll(2, 102, { can = { false, true, false, false }, bop = true }); Start(2)
Roll(3, 103); Start(3)
assert(Count() == 3 and Covered(1) and Covered(2))
Roll(4, 104, { name = SECRET }); Start(4)
assert(not bars[4] and Free(3) and GroupLootFrame3:IsShown(), "a hidden roll stays in the game's window")
T.run(1); assert(Free(3)); Cancel(4)
T.fire("START_LOOT_ROLL", 3, 60000); assert(Count() == 3, "no doubles")

-- Buttons: only what's allowed, with a reason, and only a click rolls
local b = bars[2]
assert(b.btn.need.off and b.btn.need.why == "Not your class." and not b.btn.greed.off and not b.btn.disenchant:IsShown() and not b.btn.transmog:IsShown())
T.run(2)
b.btn.need:Click(); assert(#rolled == 0, "need isn't allowed")
b.btn.greed:Click(); assert(rolled[1] == "2:2")
assert(bars[2] and not bars[2].closed, "the game still asks about binding")
assert(b.right:GetText():find("BoP"))

-- Results find their bar by item; an old, decided drop of the same item doesn't
drops[9] = { itemHyperlink = LINK:format(102, 102), playerRollState = 4, winner = Person("Old", 0, 99), startTime = 1, rollInfos = {} }
Update(9); assert(not b.drop)
drops[1] = { itemHyperlink = LINK:format(102, 102), playerRollState = 3, startTime = 2, rollInfos = { Person("Tester", 3, nil, true), Person("Anna", 0), Person("Bram", 4) } }
Update(1)
assert(b.drop and b.btn.need.count:GetText() == "1" and b.btn.greed.count:GetText() == "1")
Cancel(2)
assert(b.closed and bars[2] == b and b.right:GetText():find("You: Greed"), b.right:GetText())
b.btn.pass:Click(); assert(#rolled == 1, "closed bars don't roll")
drops[1].rollInfos[2].roll = 87; drops[1].winner = drops[1].rollInfos[2]
Update(1)
assert(b.right:GetText():find("Anna") and b.right:GetText():find("Need 87"))
T.run(4); assert(bars[2] and bars[3].slot == 3)

-- Nothing slides under the mouse, and a click just after a bar moved doesn't count
bars[3].IsMouseOver = function() return true end
T.run(3); assert(not bars[2], "gone after its seconds")
assert(bars[3].slot == 3); bars[3].IsMouseOver = nil
local before = #rolled
T.run(0.25); assert(bars[3].slot == 2)
bars[3].btn.need:Click(); assert(#rolled == before)
T.run(1); bars[3].btn.need:Click(); assert(#rolled == before + 1 and rolled[#rolled] == "3:1")

-- No drop known: the bar goes by itself
Cancel(3); assert(bars[3]); T.run(3); assert(not bars[3])

-- Switched off: the game's windows are back, and the roll without one keeps its bar
Roll(5, 105); Start(5); Roll(6, 106); Start(6)
assert(Covered(1) and Covered(2))
f:Set(false)
assert(Free(1) and Free(2) and not bars[5] and not bars[6] and bars[1], "never without buttons")
before = #rolled; T.run(1); bars[1].btn.pass:Click(); assert(rolled[#rolled] == "1:0" and #rolled == before + 1)
Cancel(1); assert(Count() == 0)
Roll(7, 107); Start(7); assert(Count() == 0 and Free(3), "off is off")

-- On again halfway: all of them, and past four windows
f:Set(true); assert(Count() == 3)
for id = 8, 10 do Roll(id, 100 + id); Start(id) end
assert(Count() == 6 and Covered(4) and #GroupLootContainer.waitingRolls == 2)

-- Something of ours breaks: the game's windows are all there
local errors = #T.errors
local real = CF.Loot.RollBars()[5].fill
CF.Loot.RollBars()[5].fill = nil
T.run(0.5)
assert(#T.errors > errors and f.failed and Free(1) and Free(2) and Free(3) and Free(4))
CF.Loot.RollBars()[5] = nil
for i = #T.errors, errors + 1, -1 do T.errors[i] = nil end
f:Set(false); f:Set(true); assert(f.active and Count() == 6)

-- The gamepad has its own list
pad = true; T.run(0.5); assert(Count() == 0 and Free(1)); Start(5); assert(Count() == 0); pad = false
T.fire("PLAYER_ENTERING_WORLD"); assert(Count() == 6)

-- All cancelled
T.fire("CANCEL_ALL_LOOT_ROLLS"); assert(Count() == 0 and Free(1)); rolls = {}
for i = 1, 4 do _G["GroupLootFrame" .. i]:Hide() end
T.run(1)

-- A wishlist's hook, and samples, which never roll for real
L.Wanted = function(id) return id == 111 end
Roll(11, 111); Start(11); assert(bars[11].glow:IsShown()); Cancel(11); T.run(3)
Roll(12, 112); Start(12); assert(not bars[12].glow:IsShown())
f.options[1].click(f); assert(not bars[-1], "not while a real roll is up"); Cancel(12); T.run(3)
f.options[1].click(f); assert(Count() == 3)
before = #rolled
bars[-1].btn.need:Click(); assert(#rolled == before and bars[-1].closed)
T.run(2.5); assert(bars[-1].shownUntil and bars[-1].drop.winner)
f.options[1].click(f); assert(Count() == 0)
for _, v in ipairs({ { "icon", "RIGHT" }, { "icon", "NONE" }, { "buttons", "LEFT" }, { "grow", "UP" }, { "color", "ACCENT" } }) do
    f:SetOpt(v[1], v[2]); f.options[1].click(f); assert(Count() == 3); f.options[1].click(f)
end
f:SetOpt("after", "GO"); Roll(13, 113); Start(13); Cancel(13); assert(not bars[13])

-- The log
L.OpenRolls()
local w = ConvrgeForeverLootRolls
assert(w:IsShown() and #w.list.data == 3, #w.list.data)
assert(w.list.data[1].cols[1]:find("Onyxia"))
log:SetOpt("show", "ALL"); assert(#w.list.data == 6)
for k = 20, 35 do drops[k] = { itemHyperlink = LINK:format(k, k), playerRollState = 4, startTime = k, rollInfos = {}, allPassed = true } end
T.fire("LOOT_HISTORY_UPDATE_ENCOUNTER", 5); T.fire("LOOT_HISTORY_UPDATE_ENCOUNTER", 5); T.run(1)
log:SetOpt("show", "RESULTS"); assert(#w.list.data == 11, "ten and a heading: " .. #w.list.data)
w.clear:Click(); assert(#w.list.data == 0); Update(1); T.run(1); assert(#w.list.data == 0, "cleared stays cleared")
log:Set(false); assert(not w:IsShown())

-- EllesmereUI's own list of rolls: read and switched off through what it gives its options page
local on, applied = true, false
EllesmereUI = { _LootRolls = { Get = function() return on end, Cfg = function() return setmetatable({}, { __newindex = function(_, k, v) assert(k == "enabled"); on = v end }) end,
    Apply = function() applied = true end, Suppressed = function() return true end } }
local e = CF.Overlaps.Find("lootRolls")
assert(e.key == "rollBars" and e.read() == true and e.stop() == true and applied and e.read() == false)
EllesmereUI = nil
