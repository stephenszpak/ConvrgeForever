-- before: ConvrgeForeverDB = { modules = { bars = true, training = true } }
-- What you just learned: one window for a run, dragging, marks on the bars, and who asks about new ranks.
local CF = CF_NS
local B = CF.Bars
Enum.SpellBookItemType = { None = 0, Spell = 1, FutureSpell = 2, PetAction = 3, Flyout = 4 }
Enum.SpellBookSpellBank = { Player = 0, Pet = 1 }
local SPELLS = {    -- id = { name, rank, passive }
    [11] = { "Heal", 1 }, [12] = { "Heal", 2 }, [13] = { "Heal", 3 }, [14] = { "Heal", 4 }, [40] = { "Fade" }, [50] = { "Toughness", 1, true }, [60] = { "Smite", 1 },
}
local book = { 11, 12 }
C_Spell.GetSpellName = function(id) return SPELLS[id] and SPELLS[id][1] end
C_Spell.GetSpellSubtext = function(id) local s = SPELLS[id]; return s and s[2] and "Rank " .. s[2] or "" end
C_Spell.PickupSpell = function(id)
    assert(not T.combat)
    for i, known in ipairs(book) do if known == id then T.cursor = { "spell", i, "spell", id } end end
end
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { name = "Holy", itemIndexOffset = 0, numSpellBookItems = #book } end,
    GetSpellBookItemInfo = function(i)
        local s = SPELLS[book[i]]
        return { itemType = 1, name = s[1], subName = s[2] and "Rank " .. s[2] or "", actionID = book[i], iconID = 1, isPassive = s[3] or false, isOffSpec = false }
    end,
}
local bar = {}
for i = 1, 12 do
    bar[i] = CreateFrame("Button", "ActionButton" .. i, UIParent)
    bar[i].action = i
end
T.fire("PLAYER_LOGIN")
local confirm
CF.W.Confirm = function(text, _, yes) confirm = { text = text, yes = yes } end
local function Learn(...)
    for _, id in ipairs({ ... }) do
        table.insert(book, id)
        T.fire("LEARNED_SPELL_IN_SKILL_LINE", id, 1, false)
        T.run(1)
    end
end
local function At(slot) return T.actions[slot] and T.actions[slot][2] end
local function Marks()
    local n = 0
    for _, f in ipairs(T.frames) do
        local _, rel = f:GetPoint(1)
        if f:IsShown() and rel and rel._name and rel._name:match("^ActionButton") then n = n + 1 end
    end
    return n
end

local f, ranks = CF:Feature("training", "learned"), CF:Feature("bars", "newRanks")
ranks:Set(true)
T.actions = { [1] = { "spell", 12, "spell" }, [3] = { "spell", 12, "spell" } }

-- Off: New ranks asks as always
Learn(13); T.run(4)
assert(confirm and not (ConvrgeForeverLearned and ConvrgeForeverLearned:IsShown()))
confirm = nil
table.remove(book)

f:Set(true)
local win = ConvrgeForeverLearned
assert(not win:IsShown())
T.fire("LEARNED_SPELL_IN_SKILL_LINE", 11, 1, false); T.run(5)
assert(not win:IsShown(), "that isn't news")

-- One window for all of it, with two ranks as one row, no passive one, and only this one offers the ranks
Learn(13, 40, 50, 14)
assert(not win:IsShown(), "still learning")
T.run(6)
assert(win:IsShown() and win.title:GetText() == "You learned 2 new spells", win.title:GetText())
assert(win.rows[1].spell.id == 14 and win.rows[2].spell.id == 40)
assert(not confirm, "asked twice")
assert(win.offer:IsShown() and win.offer.text:GetText():find("2 buttons", 1, true), win.offer.text:GetText())
assert(Marks() == 0)

-- Not in combat, nor with something on the cursor
T.combat = true; win.rows[2]:GetScript("OnDragStart")(win.rows[2]); assert(not T.cursor); T.combat = false
win.rows[2]:GetScript("OnDragStart")(win.rows[2])
assert(T.cursor[4] == 40)
PlaceAction(5); T.fire("ACTIONBAR_SLOT_CHANGED", 5); T.run(1)
assert(At(5) == 40 and Marks() == 1)

win.offer:Click(); T.run(1)
assert(At(1) == 14 and At(3) == 14 and Marks() == 3)
assert(win.offer.text:GetText() == "Undo rank changes")
win.offer:Click(); T.run(1)
assert(At(1) == 12 and win.offer.text:GetText():find("2 buttons", 1, true))

-- More while it's open joins it; closed, it takes its marks along
Learn(60); T.run(3)
assert(win.title:GetText() == "You learned 3 new spells")
win:Hide(); assert(Marks() == 0)

-- Ranks kept on purpose can be forgotten
CF.modules.bars.char.spells.keep.heal = true
CF.modules.bars.char.spells.keepSlot[1] = 12
f.options[7].click(f)
assert(not next(CF.modules.bars.char.spells.keep) and not next(CF.modules.bars.char.spells.keepSlot))
f.options[6].click(f)
assert(ConvrgeForeverGearLowRanks:IsShown() and #ConvrgeForeverGearLowRanks.list.data == 2)

-- Learned in a fight: shown after it. Closes by itself.
SPELLS[70], SPELLS[71], SPELLS[72] = { "Shield", 1 }, { "Renew", 1 }, { "Heal", 5 }
f:SetOpt("seconds", 5)
T.combat = true; Learn(70); T.run(5); assert(not win:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(win:IsShown() and win.title:GetText() == "You learned a new spell")
T.run(6); assert(not win:IsShown())

-- Only at a trainer: elsewhere New ranks asks
T.run(65)
f:SetOpt("trainer", true)
T.actions = { [1] = { "spell", 14, "spell" } }
Learn(72); T.run(5); assert(not win:IsShown() and confirm)
confirm = nil
T.fire("TRAINER_SHOW"); Learn(71); T.fire("TRAINER_CLOSED"); T.run(2.5); assert(win:IsShown())
win:Hide()

-- New ranks set to do it by itself: no button here
f:SetOpt("trainer", false); ranks:SetOpt("how", "auto")
T.run(65)
SPELLS[73] = { "Heal", 6 }
T.actions = { [1] = { "spell", 72, "spell" } }
Learn(73); T.run(1.5)
assert(win:IsShown() and not win.offer:IsShown())
T.run(4); assert(At(1) == 73)
f:Set(false); assert(not win:IsShown())
SlashCmdList.CONVRGEFOREVER("learned")
