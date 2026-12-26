-- before: ConvrgeForeverDB = { modules = { bars = true } }
-- Bar sets: saved, shown, loaded, undone, shared; nothing lost on the way.
-- A small spellbook ({ id, name, rank }), bindings and talent groups.
Enum.SpellBookItemType = { Spell = 1, Flyout = 4 }
Enum.SpellBookSpellBank = { Player = 0, Pet = 1 }
local NAMES = { [1] = { "Bolt", 1 }, [2] = { "Bolt", 2 }, [3] = { "Bolt", 3 }, [10] = { "Heal", 1 }, [11] = { "Heal", 2 }, [20] = { "Shield" } }
local book, group = { 1, 2, 10, 11 }, 1
C_Spell.GetSpellName = function(id) return NAMES[id] and NAMES[id][1] end
C_Spell.GetSpellSubtext = function(id) return NAMES[id] and NAMES[id][2] and "Rank " .. NAMES[id][2] or "" end
C_Spell.PickupSpell = function() end
local function Low(id)
    for _, x in ipairs(book) do if NAMES[x][1] == NAMES[id][1] and (NAMES[x][2] or 0) > (NAMES[id][2] or 0) then return true end end
    return false
end
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { name = "All", itemIndexOffset = 0, numSpellBookItems = #book } end,
    GetSpellBookItemInfo = function(i) local id = book[i]; return id and { itemType = 1, actionID = id, spellID = id, name = NAMES[id][1], subName = C_Spell.GetSpellSubtext(id), iconID = id } end,
    IsSpellBookItemLowRank = function(i) return Low(book[i]) end,
    IsSpellKnown = function() return false end,
    PickupSpellBookItem = function(i) assert(not T.combat); T.cursor = { "spell", i, "spell", book[i] } end,
}
C_Item.PickupItem = PickupItem
GetActionText = function(slot) local a = T.actions[slot]; if a and a[1] == "macro" then return (GetMacroInfo(a[2])) end end
HasAction = function(slot) return T.actions[slot] ~= nil end
C_SpecializationInfo = { GetActiveSpecGroup = function() return group end }
time = os.time
local binds = { { "JUMP", "H", "SPACE" }, { "TOGGLEBAG", "H", "B" }, { "TOGGLEGAMEMENU", "H", "ESCAPE" } }
GetNumBindings = function() return #binds end
GetBinding = function(i) return unpack(binds[i], 1, 4) end
GetBindingAction = function(key) for _, b in ipairs(binds) do if b[3] == key or b[4] == key then return b[1] end end return "" end
SetBinding = function(key, command)
    assert(not T.combat)
    for _, b in ipairs(binds) do
        if b[3] == key then b[3], b[4] = b[4], nil elseif b[4] == key then b[4] = nil end
        if b[1] == command then if b[3] then b[4] = key else b[3] = key end end
    end
    return true
end
local savedBinds = 0
SaveBindings = function() savedBinds = savedBinds + 1 end
GetCurrentBindingSet = function() return 1 end

local CF = CF_NS
T.fire("PLAYER_LOGIN")
local B, S, M = CF.Bars, CF.Bars.Sets, CF.modules.bars
local f = CF:Feature("bars", "barSets")
f:Set(true)
T.macros.account = { { "Dance", 7, "/dance" }, { "Zap", 8, "/cast Bolt" } }
T.macros.char = { { "Dance", 9, "/dance slowly" } }
T.actions = { [1] = { "spell", 2, "spell" }, [2] = { "spell", 10, "spell" }, [3] = { "macro", 2, "spell" }, [4] = { "item", 500 },
    [5] = { "macro", 121 }, [6] = { "outfit", 3 }, [75] = { "spell", 1, "spell" } }

-- Not before the spellbook is there
local set, why = S.Save("Main"); assert(not set and why:find("loading"))
T.fire("PLAYER_ENTERING_WORLD"); local full = book; book = {}
T.run(5); assert(not S.Loaded(), "an empty book isn't loaded")
book = { 1 }; assert(not S.Loaded(), "nor one that's still growing")
book = full; assert(not S.Loaded()); T.run(3); assert(S.Loaded())

local n, unsaved
set, n, unsaved = S.Save("Main")
assert(set and n == 7 and #unsaved == 1 and unsaved[1] == 6)
assert(set.actions[1].top and not set.actions[2].top and set.actions[3].name == "Zap", "a macro is known by its name, not its number")
assert(set.macros[set.actions[5].m].body == "/dance slowly" and set.actions[6].k == "?")
assert(select(2, S.Save("main")) == "taken" and #S.Mine() == 1)

local function Kind(slot) local a = T.actions[slot]; return a and a[1] .. ":" .. (a[1] == "macro" and GetMacroInfo(a[2]) or a[2]) end
local how = S.How()
assert(S.Plan(set, how).n == 0)

-- Macros renumbered, one gone, a new rank learned, a spell and an item moved
CreateMacro("Aaa", 1, "/sit")
DeleteMacro(GetMacroIndexByName("Zap"))
T.actions[3], T.actions[4], T.actions[1] = nil, nil, { "spell", 1, "spell" }
T.actions[2], T.actions[8] = { "item", 501 }, { "item", 502 }
T.actions[6] = { "spell", 1, "spell" }
book = { 1, 2, 3, 10, 11 }; T.run(15)
local before = S.Sig((S.Capture({})))
local p = S.Plan(set, how)
assert(#p.place == 4 and #p.clear == 1 and #p.make == 1 and #p.left == 0 and p.unknown == 1)
local text = S.Preview(p)
assert(text:find("Bolt (Rank 3)", 1, true) and text:find("Heal (Rank 1)", 1, true) and text:find("emptied") and text:find("Zap"))
assert(S.Sig((S.Capture({}))) == before, "looking changes nothing")

-- Not in combat, not with something on the cursor, not in a loading screen
T.combat = true; assert(select(2, S.Load(set, how, "x")) == "not in combat"); T.combat = false
T.cursor = { "item", 9 }; assert(not S.Load(set, how, "x")); assert(T.cursor[2] == 9, "your cursor is left alone"); T.cursor = nil
T.fire("LOADING_SCREEN_ENABLED"); assert(not S.Load(set, how, "x")); T.fire("LOADING_SCREEN_DISABLED")
assert(S.Sig((S.Capture({}))) == before and #S.Backups() == 0)

local r = assert(S.Load(set, how, "before loading Main"))
assert(r.n == 5 and #r.failed == 0 and not T.cursor)
assert(Kind(1) == "spell:3" and Kind(2) == "spell:10" and Kind(3) == "macro:Zap" and Kind(4) == "item:500" and Kind(8) == nil)
assert(Kind(6) == "spell:1", "what couldn't be saved leaves its button alone")
assert(select(3, GetMacroInfo(T.actions[5][2])) == "/dance slowly")

-- Undo, and once more
assert(#S.Backups() == 1 and S.Undo())
assert(S.Sig((S.Capture({}))) == before and GetMacroIndexByName("Zap") > 0, "an account macro stays: another character may use it")
assert(CF_NS.Bars.WriteMacro({ name = "Own", body = "/sit", char = true }) == "made")
S.Tidy({ { name = "Own", char = true } })
assert(GetMacroIndexByName("Own") == 0, "this character's own goes again when it isn't used")
assert(#S.Backups() == 1 and S.Undo() and Kind(3) == "macro:Zap" and Kind(1) == "spell:3" and #S.Backups() == 1)

-- The game refuses one: it's said, and the button keeps what it has
local pick = C_Item.PickupItem
C_Item.PickupItem = function(id) if id ~= 500 then pick(id) else pick(999) end end
T.actions[4], T.actions[2] = { "item", 501 }, nil
r = S.Load(set, how, "x")
assert(#r.failed == 1 and r.failed[1].key == 4 and Kind(4) == "item:501" and Kind(2) == "spell:10" and not T.cursor)
assert(S.Words(r):find("Item 500"))
C_Item.PickupItem = pick

-- Your macro with the same name is used, never written over; two that differ aren't guessed at
EditMacro(GetMacroIndexByName("Zap"), nil, nil, "/cast Heal")
T.actions[3] = nil
p = S.Plan(set, how); assert(p.differs.Zap and #p.make == 0)
S.Load(set, how, "x"); assert(Kind(3) == "macro:Zap" and select(3, GetMacroInfo("Zap")) == "/cast Heal")
T.macros.account = { { "Zap", 8, "/one" }, { "Zap", 8, "/two" } }; T.actions[3] = { "item", 1 }
p = S.Plan(set, how); assert(p.left[1].key == 3 and p.left[1].why:find("several"))
T.actions[3] = { "macro", 1, "spell" }
assert(S.Capture({}).actions[3].k == "?")
T.macros.account = {}; T.actions[3] = nil
assert(S.Load(set, how, "x"))

-- No room for a macro
for i = 1, 119 do T.macros.account[i] = { "M" .. i, 1, "/x" } end
T.macros.account[120], T.actions[3] = { "N", 1, "/x" }, { "item", 77 }
p = S.Plan(set, how); assert(p.left[1].key == 3 and p.left[1].why:find("no room"))
S.Load(set, how, "x"); assert(Kind(3) == "item:77")
T.macros.account = {}

-- Spells learned later fill their button, only while it's empty
book = { 1 }; T.actions = { [1] = { "item", 5 } }
f:SetOpt("clear", false)
set.actions = { [1] = { k = "spell", id = 20, name = "Shield" }, [2] = { k = "spell", id = 11, name = "Heal", rank = 2, top = true }, [3] = { k = "spell", id = 2, name = "Bolt", rank = 2 } }
r = S.Load(set, S.How(), "x")
assert(Kind(1) == "item:5" and #r.failed == 2 and Kind(3) == "spell:1", "a rank you do know stands in")
book = { 1, 10, 20 }; T.combat = true
T.fire("LEARNED_SPELL_IN_SKILL_LINE", 10); T.run(6); assert(not T.actions[2])
T.combat = false; T.run(2)
assert(Kind(2) == "spell:10" and Kind(1) == "item:5" and M.char.barPending.slots[1])
T.actions[1] = nil; T.fire("SPELLS_CHANGED"); T.run(5)
assert(Kind(1) == "spell:20" and not M.char.barPending)

-- Another talent group's bars aren't put on this one
local b = S.Backups()[1]
group = 2; assert(select(2, S.Restore(b)):find("other talents") and S.Backups()[1] == b); group = 1

-- Key bindings, and the game menu's key stays
f:SetOpt("binds", true)
local keys = S.Save("Keys"); assert(keys.binds.JUMP[1] == "SPACE")
keys.binds.TOGGLEGAMEMENU = {}
SetBinding("SPACE", "TOGGLEBAG"); SetBinding("X", "JUMP")
assert(#S.Plan(keys, S.How()).binds == 2)
r = S.Load(keys, S.How(), "x")
assert(r.binds == 2 and savedBinds == 1 and GetBindingAction("SPACE") == "JUMP" and GetBindingAction("X") == "" and GetBindingAction("ESCAPE") == "TOGGLEGAMEMENU")
S.Undo(); assert(GetBindingAction("SPACE") == "TOGGLEBAG" and GetBindingAction("X") == "JUMP" and GetBindingAction("B") == "TOGGLEBAG")
f:SetOpt("binds", false)

-- Shared text: ours comes back whole, nonsense is dropped, risky macros are pointed out
local got, out = S.Read(S.Export(keys)); assert(got and out == 0 and S.Sig(got) == S.Sig(keys))
local function Pack(t) return CF.Profiles.Pack("CFB1", t) end
got, out = S.Read(Pack({ class = "SHAMAN", name = "|cffA", pad = 1e9, binds = { JUMP = { 5 } }, macros = { { name = "Bad", body = "/run X()\n/click Y" }, { name = "Long", body = ("x"):rep(256) } },
    actions = { [1] = { k = "macro", name = "Bad", m = 1 }, [2] = { k = "spell", id = "x" }, [3] = { k = "magic" }, [999] = { k = "item", id = 1 }, [4] = { k = "macro", name = "Long", m = 2 }, x = 5 } }))
assert(got and got.name == "cffA" and got.actions[1].m == 1 and not got.actions[2] and not got.actions[999] and got.actions[4].m == nil and out == 6, tostring(out))
local all, risks = S.Describe(got, out)
assert(risks == 1 and all:find("/run X()", 1, true) and all:find("CAREFUL"))
assert(not S.Read("CFB1:00:zz") and not S.Read(CF.Profiles.Pack("CF1", {})) and not S.Read(Pack({ class = "x|y", actions = {} })))
S.AskImport(); ConvrgeForeverTextBox.onAccept(S.Export(keys)); T.run(0.5)
assert(#S.Mine() == 2, "shown first"); ConvrgeForeverTextBox.ok:Click(); assert(#S.Mine() == 3 and S.Named("Keys 2"))

-- The window
SlashCmdList.CONVRGEFOREVER("bars load Main")
local w = ConvrgeForeverBarSets
assert(w:IsShown() and w.picked == set and w.load:IsShown())
w.load:Click(); w.undo:Click()
w.box:SetText("Raid"); w.rename:Click(); assert(set.name == "Raid")
w.view = "earlier"; w.picked = nil; w:Refresh(); assert(#w.list.data >= 1); w.load:Click()
S.Delete(set); assert(not S.Named("Raid") and M.db.removedSets[1].set == set)
w.picked = M.db.removedSets[1]; w:Refresh(); w.load:Click(); assert(S.Named("Raid"))

-- At logout
f:SetOpt("logout", true); T.run(6); T.fire("PLAYER_LOGOUT")
local mine = S.Named("Tester"); assert(mine and mine.owner)
T.actions[9] = { "item", 42 }; T.fire("ACTIONBAR_SLOT_CHANGED", 9); T.fire("PLAYER_LOGOUT")
assert(S.Named("Tester").actions[9].id == 42 and S.Named("Tester").id == mine.id and #S.Backups() <= 6)
M.char.barHeld = { place = "raid", snap = {} }; T.actions = {}; T.fire("PLAYER_LOGOUT")
assert(S.Named("Tester").actions[9]); M.char.barHeld = nil
