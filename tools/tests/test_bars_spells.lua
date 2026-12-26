-- before: ConvrgeForeverDB = { modules = { bars = true } }
-- Spells on no bar, ranks that take the place of older ones, and spells the game puts on the bars.
local CF = CF_NS
local B, M = CF.Bars, CF.modules.bars
Enum.SpellBookItemType = { None = 0, Spell = 1, FutureSpell = 2, PetAction = 3, Flyout = 4 }
Enum.SpellBookSpellBank = { Player = 0, Pet = 1 }
local SPELLS = {    -- id = { name, rank, passive }
    [11] = { "Heal", 1 }, [12] = { "Heal", 2 }, [13] = { "Heal", 3 }, [14] = { "Heal", 4 },
    [21] = { "Flash Heal", 1 }, [22] = { "Flash Heal", 2 }, [23] = { "Flash Heal", 3 },
    [31] = { "Faerie Fire (Feral)", 1 }, [40] = { "Fade" }, [50] = { "Toughness", 1, true }, [60] = { "Smite", 1 },
}
local book = { 11, 12, 13, 21, 22, 31, 40, 50 }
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
local cvar = { AutoPushSpellToActionBar = "1" }
GetCVar = function(k) return cvar[k] end
SetCVar = function(k, v) cvar[k] = v end
T.fire("PLAYER_LOGIN")
local function Said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
end
local function Names(all)
    local t = {}
    for _, s in ipairs(B.MissingSpells(all)) do t[#t + 1] = s.name .. (s.rank or "") end
    return table.concat(t, ",")
end
local function At(slot) return T.actions[slot] and T.actions[slot][2] end

-- Reading macros
local got = {}
B.Casts("#showtooltip Heal(Rank 2)\n/cast [@focus,help][mod:alt] Flash Heal(Rank 1); !Faerie Fire (Feral)\n/castsequence reset=3 Heal(Rank 2), Fade\n/say Heal, all\n/use 13", function(n, r, a, z)
    got[#got + 1] = n .. "|" .. (r or "")
end)
assert(table.concat(got, ";") == "Heal|Rank 2;Flash Heal|Rank 1;Faerie Fire (Feral)|;Heal|Rank 2;Fade|;13|", table.concat(got, ";"))

-- Spells on no bar
assert(Names() == "Heal3,Flash Heal2,Faerie Fire (Feral)1,Fade", Names())
T.macros.account = { { "Mix", 1, "/cast [combat] Heal(Rank 2); Fade" }, { "Unused", 1, "/cast Faerie Fire (Feral)" } }
T.actions[5] = { "macro", 1 }
T.actions[6] = { "spell", 21, "spell" }
assert(Names() == "Faerie Fire (Feral)1", Names())
assert(Names(true) == "Heal1,Heal3,Flash Heal2,Faerie Fire (Feral)1", Names(true))
assert(B.SlotName(6) == "Bar 1, button 6" and B.SlotName(62) == "Bar 2, button 2" and B.SlotName(145) == "Bar 6, button 1")

local off = CF:Feature("bars", "spellsOffBars")
off:Set(true)
off.options[3].click(off)
local win = ConvrgeForeverGearOffBars
assert(win:IsShown() and #win.list.data == 1)
local row = win.list.rows[1]
row:GetScript("OnClick")(row, "LeftButton")
assert(T.cursor and T.cursor[4] == 31)
row:GetScript("OnClick")(row, "LeftButton")
assert(not T.cursor, "a second click puts it down")
T.combat = true; row:GetScript("OnClick")(row, "LeftButton"); T.combat = false
assert(not T.cursor)
row:GetScript("OnClick")(row, "RightButton")
assert(#win.list.data == 0 and M.char.spells.ignore["faerie fire (feral)"])
win:Hide()
table.insert(book, 60)
T.fire("LEARNED_SPELL_IN_SKILL_LINE", 60, 1, false); T.run(8)
assert(Said("on no bar: Smite (Rank 1)"))

-- A new rank: asked about, and only the rank that was the highest goes
local ranks = CF:Feature("bars", "newRanks")
local confirm
CF.W.Confirm = function(text, _, yes) confirm = { text = text, yes = yes } end
local function Learn(id) table.insert(book, id); T.fire("LEARNED_SPELL_IN_SKILL_LINE", id, 1, false); T.run(5) end
local function Unlearn(id) for i, v in ipairs(book) do if v == id then table.remove(book, i) end end end
T.actions = { [1] = { "spell", 13, "spell" }, [2] = { "spell", 11, "spell" }, [3] = { "spell", 21, "spell" }, [4] = { "item", 5 }, [70] = { "spell", 13, "spell" } }
T.macros.account = {
    { "Both", 1, "/cast Heal(Rank 4)\n/cast Heal(Rank 3)" },
    { "Down", 1, "/cast Heal(Rank 2); Flash Heal(Rank 3)" },
    { "Long", 1, "/cast Heal(Rank 3)\n" .. ("x"):rep(230) },
    { "Up", 1, "#showtooltip\n/cast [mod] flash heal(rank 2); heal(rank 3)" },
}
Learn(14); assert(not confirm and At(1) == 13, "nothing while it's off")
Unlearn(14)
ranks:Set(true)
SPELLS[14][2] = 10      -- one letter longer
T.macros.account[3][3] = "/cast Heal(Rank 3)\n" .. ("x"):rep(236)
Learn(14)
assert(confirm and confirm.text:find("2 buttons and 2 macros", 1, true) and confirm.text:find("Heal 10 instead of 3", 1, true), confirm and confirm.text)
assert(At(1) == 13, "asked first")
T.combat = true; confirm.yes(); T.run(2); assert(At(1) == 13, "not in combat")
T.combat = false; T.run(2)
assert(At(1) == 14 and At(70) == 14 and At(2) == 11 and At(3) == 21 and At(4) == 5 and not T.cursor)
assert(T.macros.account[1][3] == "/cast Heal(Rank 4)\n/cast Heal(Rank 10)", "another number is another rank")
assert(T.macros.account[2][3] == "/cast Heal(Rank 2); Flash Heal(Rank 3)")
assert(T.macros.account[3][3]:find("Rank 3", 1, true) and Said("left as they were: macro Long"))
assert(T.macros.account[4][3] == "#showtooltip\n/cast [mod] flash heal(rank 2); heal(Rank 10)", T.macros.account[4][3])
assert(not next(M.db.macros), "the player's macros don't become ours")
-- And back, except where the player has been since
T.actions[70] = { "spell", 40, "spell" }
local done, left = B.UndoRanks()
assert(done == 3 and #left == 1 and At(1) == 13 and At(70) == 40)
assert(T.macros.account[4][3]:lower() == "#showtooltip\n/cast [mod] flash heal(rank 2); heal(rank 3)")
assert(not B.UndoRanks())

-- Next to the highest one: stays. Kept: stays. The game's own copy doesn't count.
SPELLS[14][2] = 4
T.macros.account = {}
T.actions = { [1] = { "spell", 13, "spell" }, [2] = { "spell", 14, "spell" } }
assert(#B.RankPlan({ [14] = true }).slots == 0)
assert(B.RankPlan().slots[1].why == "beside")
T.fire("SPELL_PUSHED_TO_ACTIONBAR", 14, 2, 2)
assert(#B.RankPlan({ [14] = true }).slots == 1)
M.char.spells.keepSlot[1] = 13
assert(#B.RankPlan({ [14] = true }).slots == 0)
M.char.spells.keepSlot[1] = nil; M.char.spells.keep.heal = true
assert(#B.RankPlan({ [14] = true }).slots == 0)
M.char.spells.keep.heal = nil
T.actions = { [1] = { "spell", 12, "spell" } }      -- was a lower one already
assert(#B.RankPlan({ [14] = true }).slots == 0 and not B.RankPlan().slots[1].why)
-- Can't be picked up: nothing is lost
local pick = C_Spell.PickupSpell
C_Spell.PickupSpell = function() T.cursor = { "item", 1 } end
local n, _, problems = B.ApplyRanks(B.RankPlan())
assert(n == 0 and #problems == 1 and At(1) == 12 and not T.cursor)
C_Spell.PickupSpell = pick
-- The window: a click keeps, twice keeps the spell, three times undoes it
ranks.options[3].click(ranks)
local low = ConvrgeForeverGearLowRanks
low.list.data[1].onClick(); assert(M.char.spells.keepSlot[1] == 12)
low.list.data[1].onClick(); assert(M.char.spells.keep.heal and not M.char.spells.keepSlot[1])
low.list.data[1].onClick(); assert(not M.char.spells.keep.heal)
-- By itself
ranks:SetOpt("how", "auto"); confirm = nil
T.run(70)
T.actions = { [9] = { "spell", 22, "spell" }, [10] = { "spell", 21, "spell" } }
Learn(23)
assert(not confirm and At(9) == 23 and At(10) == 21)
ranks:Set(false)

-- Keeping new spells off the bars
local take = PickupAction
PickupAction = function(slot)       -- the client says which spell, whichever way it was picked up
    take(slot)
    if T.cursor and T.cursor[1] == "spell" then T.cursor = { "spell", 0, "spell", T.cursor[4] or T.cursor[2] } end
end
local push = CF:Feature("bars", "noAutoPush")
local refused
C_SpellBook.AbortSpellIntro = function(id) refused = id end
push:Set(true)
assert(cvar.AutoPushSpellToActionBar == "0" and M.db.cvars.noAutoPush.AutoPushSpellToActionBar == "1")
T.actions = { [2] = { "spell", 40, "spell" } }
T.fire("SPELL_PUSHED_TO_ACTIONBAR", 60, 1, 1)
T.fire("SPELL_PUSHED_TO_ACTIONBAR", 60, 2, 2)
T.actions[1] = { "spell", 60, "spell" }
T.combat = true; T.run(4); assert(At(1) == 60)
T.combat = false; T.run(2)
assert(refused == 60 and not T.actions[1] and At(2) == 40 and not T.cursor)
T.fire("SPELL_PUSHED_TO_ACTIONBAR", 60, 1, 1); T.actions[1] = { "spell", 40, "spell" }; T.run(4)
assert(At(1) == 40, "something else by now")
push:Set(false)
assert(cvar.AutoPushSpellToActionBar == "1" and not M.db.cvars)
