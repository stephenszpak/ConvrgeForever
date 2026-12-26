-- before: ConvrgeForeverDB = { modules = { training = true } }
-- The training planner: the window, the strip, the level-up alert, the trainer panel and buying.
local CF = CF_NS
CF.TRAINING_SPELLS = { SHAMAN = "10,4,100+11,10,300+12,18,900;13,20,5000;20,20,,t+21,24,500;30,30,,u" }
local level, known, money = 20, { [10] = true }, 2000
UnitLevel = function() return level end
GetMoney = function() return money end
C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end }
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local S = CF.Training.Spells
local function F(key) return CF:Feature("training", key) end
local function Texts(list)
    local out = {}
    for _, r in ipairs(list.data) do out[#out + 1] = (r.cols[1]:gsub("|T.-|t ", "")) .. "/" .. (r.cols[#r.cols]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
    return table.concat(out, "\n")
end

-- The command needs the feature
SlashCmdList.CONVRGEFOREVER("train")
assert(not ConvrgeForeverTraining, "off")
F("planWindow"):Set(true)
SlashCmdList.CONVRGEFOREVER("train")
local w = ConvrgeForeverTraining
assert(w and w:IsShown())
local text = Texts(w.list)
assert(text:find("Now") and text:find("Spell 11/") and text:find("Level 30") and not text:find("Spell 21"), text)
assert(text:find("Level 30/cost not known"), text)
assert(w.now.text ~= "" and w.now:GetText():find("3 to train now"), w.now:GetText())
CF.modules.training.char.trainLocked = true
CF.Training.OpenPlanner(24)
assert(Texts(w.list):find("Level 24") and Texts(w.list):find("Spell 21"))
CF.modules.training.char.trainLocked = nil

-- Right-click ignores, and brings back
CF.Training.OpenPlanner()
local function Row(id) for _, r in ipairs(w.list.rows) do if r:IsShown() and r.item and r.item.spell and r.item.spell.id == id then return r end end end
Row(13)._scripts.OnClick(Row(13), "RightButton"); T.run(1)
assert(S.Ignored(S.Row(13)) and Texts(w.list):find("Ignored") and w.now:GetText():find("2 to train"))
Row(13)._scripts.OnClick(Row(13), "RightButton"); T.run(1)
assert(not S.Ignored(S.Row(13)))
Row(13).item.tip(GameTooltip)
w.search:SetText("spell 12"); w.search._scripts.OnTextChanged(w.search)
assert(#w.list.data == 2, "heading and the one found")
w.search:SetText(""); w.search._scripts.OnTextChanged(w.search)
ConvrgeForeverTrainKey._scripts.OnClick(ConvrgeForeverTrainKey, "LeftButton")
assert(not w:IsShown(), "the key closes it")

-- The strip
F("miniBar"):Set(true); T.run(1)
local strip
for _, f in ipairs(T.frames) do if type(f.text) == "table" and f.Restyle and (f.text:GetText() or ""):find("to train,") then strip = f end end
assert(strip and strip:IsShown() and strip.text:GetText():find("^3 to train"), "strip")
T.combat = true; known[13] = true; T.fire("SPELLS_CHANGED"); T.run(1)
assert(strip.text:GetText():find("^3"), "not in combat")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(strip.text:GetText():find("^2"))
known[12] = true; T.fire("SPELLS_CHANGED"); T.run(1)
assert(not strip:IsShown(), "nothing to train")
F("miniBar"):SetOpt("hideEmpty", false)
assert(strip:IsShown() and strip.text:GetText() == "Next training at level 30", strip.text:GetText())
strip._scripts.OnEnter(strip)
F("miniBar"):Set(false)
assert(not strip:IsShown())
known[12], known[13] = nil, nil

-- A new level
F("levelUpToast"):Set(true)
T.fire("PLAYER_LEVEL_UP", 20); T.run(3)
local up = CF.Alerts.Up()
assert(#up == 2 and up[1].text:find("Level 20: Spell 13"), up[1] and up[1].text)
T.fire("PLAYER_LEVEL_UP", 19); T.run(3)
assert(up[1].text:find("Level 20"), "that one brought nothing")

-- The trainer: three on offer, two within reach, one opens up after the first
F("trainerPanel"):Set(true)
ClassTrainerFrame = CreateFrame("Frame", "ClassTrainerFrame", UIParent)
local bought, stuck = {}, false
local function Lines()
    local out = {}
    for _, l in ipairs({ { 11, 10, 270 }, { 12, 18, 810, 11 }, { 13, 20, 4500 } }) do
        if not known[l[1]] then out[#out + 1] = { l[1], (not l[4] or known[l[4]]) and "available" or "unavailable", l[3], l[2] } end
    end
    return out
end
GetNumTrainerServices = function() return #Lines() end
GetTrainerServiceInfo = function(i) local l = Lines()[i]; return "Spell " .. l[1], l[2], 1, l[4], "" end
GetTrainerServiceCost = function(i) return Lines()[i][3] end
GetTrainerServiceTypeFilter = function() return true end
C_Trainer = { GetTrainerType = function() return 0 end }
BuyTrainerService = function(i)
    if stuck then return end
    local l = Lines()[i]
    assert(l[2] == "available" and money >= l[3])
    bought[#bought + 1], money, known[l[1]] = l[1], money - l[3], true
    C_Timer.After(0.3, function() T.fire("TRAINER_UPDATE") end)
end
T.fire("TRAINER_SHOW"); T.run(1)
local panel
for _, f in ipairs(T.frames) do if f.learn then panel = f end end
assert(panel and panel:IsShown() and #panel.list.data == 4, "two, a heading and the dear one")
assert(panel.learn.text:GetText():find("^Learn all 2"), panel.learn.text:GetText())
panel.learn._scripts.OnClick(panel.learn)
assert(#bought == 0 and T.popups[#T.popups].which == "CONVRGEFOREVER_CONFIRM", "asks first")
stuck = true
T.popups[#T.popups].data(); T.run(5)
assert(#bought == 0, "no answer, no second try")
stuck = false
panel.learn._scripts.OnClick(panel.learn)
T.popups[#T.popups].data()
assert(#bought == 1, "the first with the click itself")
T.run(5)
assert(table.concat(bought, " ") == "11 12" and money == 920, "in order: " .. table.concat(bought, " "))
assert(#panel.list.data == 2 and not panel.learn:IsShown())
assert(S.Row(13).cost == 4500 and S.Row(13).seen, "real price kept")

-- A client that wants a click for each
known[11], known[12], money = nil, nil, 2000
T.fire("TRAINER_UPDATE"); T.run(1)
local real = BuyTrainerService
BuyTrainerService = function() T.fire("ADDON_ACTION_FORBIDDEN", "ConvrgeForever", "BuyTrainerService()") end
panel.learn._scripts.OnClick(panel.learn); T.popups[#T.popups].data(); T.run(1)
assert(panel.learn.text:GetText() == "Learn the next one")
BuyTrainerService = real
bought = {}
local asked = #T.popups
panel.learn._scripts.OnClick(panel.learn); T.run(5)
assert(#bought == 1 and #T.popups == asked)

-- Prices never go above what was agreed
T.fire("TRAINER_CLOSED")
assert(not panel:IsShown())

-- The spellbook
F("spellbookTab"):Set(true)
PlayerSpellsFrame = CreateFrame("Frame", "PlayerSpellsFrame", UIParent)
PlayerSpellsFrame.SpellBookFrame = CreateFrame("Frame", nil, PlayerSpellsFrame)
T.fire("ADDON_LOADED", "Blizzard_PlayerSpells"); T.run(1)
local b
for _, f in ipairs(T.frames) do if f:GetParent() == PlayerSpellsFrame.SpellBookFrame and f._scripts.OnClick then b = f end end
assert(b and b:IsShown())
b._scripts.OnClick(b)
assert(w:IsShown())
F("spellbookTab"):Set(false)
assert(not b:IsShown())
