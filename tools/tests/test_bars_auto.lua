-- before: ConvrgeForeverDB = { modules = { bars = true }, bars = { features = { barSets = { on = true }, barAuto = { on = true } } } }
-- Sets that load by themselves, and your own bars coming back whatever happens in between.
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
local inside, level = nil, 20
IsInInstance = function() return inside ~= nil, inside or "none" end
UnitLevel = function() return level end
local CF = CF_NS
local B, S, M = CF.Bars, CF.Bars.Sets, CF.modules.bars
T.actions = { [1] = { "spell", 1, "spell" }, [2] = { "item", 5 } }
T.macros.account = { { "Zap", 8, "/zap" } }
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true); T.run(8)
local f = CF:Feature("bars", "barAuto")
local function Is(...) for i = 1, 3 do
    local want, a = select(i, ...), T.actions[i]
    local have = a and a[1] .. ":" .. (a[1] == "macro" and GetMacroInfo(a[2]) or a[2]) or false
    if have ~= want then error(("button %d holds %s"):format(i, tostring(have)), 2) end
end end
local function Go(where) T.fire("PLAYER_LEAVING_WORLD"); T.fire("LOADING_SCREEN_ENABLED"); T.run(3); inside = where
    T.fire("PLAYER_ENTERING_WORLD"); T.run(0.5); T.fire("LOADING_SCREEN_DISABLED") end
-- A reload or a new login: what's saved stays, everything else starts again.
local function Relog(where)
    T.fire("PLAYER_LOGOUT")
    local key = f.active; assert(key)
    f.active, f.run = false, f.run + 1
    for event, fn in pairs(f.bound) do CF.Off(event, fn) end
    T.fire("PLAYER_LEAVING_WORLD"); inside = where
    f:Apply(); T.fire("PLAYER_ENTERING_WORLD"); T.run(16)
end

local mine = S.Save("Mine")
T.actions = { [1] = { "spell", 10, "spell" }, [3] = { "macro", 1 } }
local dungeon = S.Save("Dungeon")
T.actions = { [2] = { "item", 9 } }
local raid = S.Save("Raid")
T.actions = { [1] = { "spell", 1, "spell" }, [2] = { "item", 5 } }
local a = { dungeon = dungeon.id, raid = raid.id, levels = {} }
M.char.barAuto = a

-- In, a fight at the door, and out
T.combat = true; Go("party"); T.run(10); Is("spell:1", "item:5", false)
T.combat = false; T.run(8); Is("spell:10", false, "macro:Zap"); assert(M.char.barHeld and not T.cursor)
Go(nil); T.run(10); Is("spell:1", "item:5", false); assert(not M.char.barHeld)

-- A loading screen while it waits: only where you end up counts
Go("party"); T.run(1); Go(nil); T.run(10); Is("spell:1", "item:5", false); assert(not M.char.barHeld)

-- From one place to the next, with a reload in between, macros renumbered, bars changed in there
Go("party"); T.run(10); CreateMacro("Aaa", 1, "/a"); Relog("party"); Is("spell:10", false, "macro:Zap"); assert(M.char.barHeld)
T.actions[2] = { "item", 66 }; T.fire("ACTIONBAR_SLOT_CHANGED", 2); T.run(3)
Go("raid"); T.run(10); Is(false, "item:9", false)
Relog("raid"); Is(false, "item:9", false)
T.actions[3] = { "item", 67 }; T.fire("ACTIONBAR_SLOT_CHANGED", 3)
Relog(nil); Is("spell:1", "item:5", false); assert(not M.char.barHeld, "logged out inside, in outside")
assert(S.Backups()[1].snap.actions[3].id == 67, "what was there is kept")

-- A spellbook that comes late, and bars that do
Go("party"); T.run(10); local all, bars = book, T.actions
T.fire("PLAYER_LOGOUT"); book = {}
Relog(nil); Is("spell:10", false, "macro:Zap"); assert(M.char.barHeld, "waits")
book = { 1 }; T.run(1); book = all; T.run(8); Is("spell:1", "item:5", false)

-- Changed while this wasn't running: not written over, and nothing lost
Go("party"); T.run(10); T.fire("PLAYER_LOGOUT"); T.actions = { [1] = { "item", 70 } }
f.marking = nil; Relog(nil); T.run(20)
Is("item:70", false, false); assert(not M.char.barHeld and S.Backups()[1].snap.actions[2].id == 5)
assert(S.Restore(S.Backups()[1])); Is("spell:1", "item:5", false)

-- Your other talents' bars are left alone; yours come back when you switch
Go("party"); T.run(10); local first = T.actions
group = 2; T.actions = { [1] = { "item", 80 } }; T.fire("ACTIVE_TALENT_GROUP_CHANGED"); T.run(5)
Go(nil); T.run(10); Is("item:80", false, false); assert(M.char.barHeld)
group = 1; T.actions = first; T.fire("ACTIVE_TALENT_GROUP_CHANGED"); T.run(8); Is("spell:1", "item:5", false)

-- A level, reached in a dungeon: after your bars are back
a.levels[raid.id] = 21
Go("party"); T.run(10); level = 21; T.fire("PLAYER_LEVEL_UP", 21); T.run(10); Is("spell:10", false, "macro:Zap")
Go(nil); T.run(15); Is(false, "item:9", false); assert(not M.char.barTodo and S.Backups()[1].snap.actions[2].id == 5)

-- Without putting back: loaded once per visit, and a reload in there leaves your changes
f:SetOpt("back", false)
Go("party"); T.run(10); Is("spell:10", false, "macro:Zap"); assert(not M.char.barHeld)
T.actions[2] = { "item", 5 }; Relog("party"); Is("spell:10", "item:5", "macro:Zap")
Go(nil); T.run(10); Is("spell:10", "item:5", "macro:Zap")
f:SetOpt("back", true)

-- New characters: only once, only at level 1, only with a set for them
M.db.barNew = { SHAMAN = mine.id }
T.actions = { [1] = { "item", 1 } }
Relog(nil); Is("item:1", false, false)
M.char.barSeen, level = nil, 1
Relog(nil); Is("spell:1", "item:5", false); assert(M.char.barSeen)
T.actions = {}; Relog(nil); Is(false, false, false)

-- Switched off inside: nothing lost, and nothing comes back later by surprise
level, T.actions = 20, { [1] = { "spell", 1, "spell" }, [2] = { "item", 5 } }
Go("party"); T.run(10); f:Set(false)
assert(not M.char.barHeld and S.Backups()[1].snap.actions[2].id == 5)
T.actions[2] = { "item", 5 }
f:Set(true); T.run(10); Is("spell:10", "item:5", "macro:Zap"); assert(not M.char.barHeld, "starts with the next visit")

-- The window's part
local w = S.Open(dungeon); assert(w.auto:IsShown())
Go(nil); T.run(5); f:Set(false); assert(#T.printed > 5)
