-- before: T.class = "WARLOCK"; ConvrgeForeverDB = { modules = { training = true, map = true } }
-- Weapon skills: what's worn, known and still to learn, by class and race; who teaches them; demon books.
local CF = CF_NS
local M, S, K = CF.modules.training, CF.Training.Skills, CF.Training.Books
local class, race = 9, 2
UnitClass = function() return "X", "WARLOCK", class end
UnitRace = function() return "Y", "Y", race end
local level = 30
UnitLevel = function() return level end
C_Spell.GetSpellName = function(id) return ({ [201] = "One-Handed Swords", [227] = "Staves", [1180] = "Daggers", [200] = "Polearms", [7799] = "Firebolt", [7809] = "Torment" })[id] end
local ranks = { [95] = { 140, 150 }, [173] = { 150, 150 }, [228] = { 70, 150 }, [162] = { 1, 150 } }
C_SkillInfo = { GetSkillLineInfoByID = function(id)
    local r = ranks[id]
    return r and { skillID = id, name = "Skill " .. id, rank = r[1], maxRank = r[2], modifier = r[3] or 0, tempPoints = 0 } or nil
end }
local worn = {}
GetInventoryItemID = function(_, slot) return worn[slot] end
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, 2, id end      -- item ID = weapon kind
T.fire("PLAYER_LOGIN")
local function Names(show)
    local t = {}
    for _, r in ipairs(S.Rows(show)) do t[#t + 1] = r.line .. (r.learn and "L" or "") end
    table.sort(t)
    return table.concat(t, " ")
end

assert(Names("known") == "162 173 228 95", Names("known"))
assert(Names("worn") == "162 95", "bare hands: " .. Names("worn"))
worn = { [16] = 15, [18] = 19 }
assert(Names("worn") == "173 228 95", Names("worn"))
assert(Names("learn") == "136L 162 173 228 43L 95", Names("learn"))
-- Races and classes, the new race too
assert(S.CanLearn(43) and not S.CanLearn(44) and not S.CanLearn(55))
class, race = 1, 95; assert(S.CanLearn(229) == 20 and S.CanLearn(43) and not S.CanLearn(228) and not S.CanLearn(3014))
class, race = 8, 96; assert(S.CanLearn(43))
class, race = 9, 96; assert(not S.CanLearn(43) and S.CanLearn(173))     -- the table has no swords for it
class, race = 9, 2

-- Who teaches: our side only, and what they really teach once seen
local at = S.Masters(43)
assert(#at == 1 and at[1].name == "Archibald" and at[1].cost == 1000 and not at[1].seen)
assert(#S.Masters(136) == 2)
local f = CF:Feature("training", "weaponSkills")
f:Set(true); T.run(1)
UnitGUID = function(u) return u == "npc" and "Creature-0-70-1-1-99999-00001" or u == "player" and "Player-70-0000ABCD" or nil end
UnitName = function(u) return u == "npc" and "Newcomer" or "Tester" end
T.map, T.pos = 1411, { 0.5, 0.4 }
local services = { { "Staves", 800 }, { "Daggers", 900 }, { "Something", 1 } }
GetNumTrainerServices = function() return #services end
GetTrainerServiceInfo = function(i) return services[i][1], "available" end
GetTrainerServiceCost = function(i) return services[i][2] end
T.fire("TRAINER_SHOW")
local e = M.db.masters[99999]
assert(e and e.teach[136] == 800 and e.teach[173] == 900 and e.map == 1411 and e.side == "H")
at = S.Masters(136)
assert(#at == 3 and at[1].name == "Newcomer" and at[1].seen and at[1].cost == 800, "the one that's near comes first")
services = { { "One-Handed Swords", 5 } }; T.fire("TRAINER_UPDATE")
assert(e.teach[136] == 800 and e.teach[43] == 5, "a filtered list takes nothing away")

SlashCmdList.CONVRGEFOREVER("weapons")
local list = ConvrgeForeverGearWeaponSkills.list
assert(#list.data == 6)
for _, r in ipairs(list.data) do if r.tip then r.tip(GameTooltip) end end
list.data[6].onClick()
assert(T.userWaypoint)
for _, show in ipairs({ "known", "learn", "worn" }) do f:SetOpt("show", show) end
f:SetOpt("hideFull", true)
f:Set(false)

-- Demon books: unknown until the demon was out
Enum.SpellBookSpellBank = { Player = 0, Pet = 1 }
local pet
C_SpellBook = { HasPetSpells = function() if pet then return #pet, "DEMON" end end, GetSpellBookItemInfo = function(i) return pet[i] end }
local b = CF:Feature("training", "demonBooks")
b:Set(true); T.run(2)
assert(K.Missing(188) == nil and K.Missing(204) == nil)
pet = { { spellID = 3110, name = "Firebolt", subName = "Rank 1" }, { spellID = 7805 } }
T.fire("UNIT_PET", "player"); T.run(2)
local first = K.Missing(188)
assert(first[1].spell == 7799 and first[1].price == 100 and K.Missing(204) == nil)
for _, x in ipairs(first) do assert(x.ability ~= "Blood Pact" or x.rank > 3) end
pet[1] = { name = "Firebolt", subName = "Rank 2" }      -- no ID: known by its name
T.fire("SPELLS_CHANGED"); T.run(2)
assert(M.char.demons[188].Firebolt == 2)
pet = nil; T.fire("UNIT_PET", "player"); T.run(2)
assert(M.char.demons[188].Firebolt == 2, "kept while it's away")
pet = { { spellID = 99 } }; T.fire("UNIT_PET", "player"); T.run(2)
assert(not M.char.demons[0] and not M.char.demons[204], "some other creature")
local sellers = K.Sellers(first[1])
assert(#sellers == 7, #sellers)
for _, s in ipairs(sellers) do assert(s.side == "H") end
SlashCmdList.CONVRGEFOREVER("demonbooks")
local win = ConvrgeForeverGearDemonBooks
local n = #win.list.data
for _, r in ipairs(win.list.data) do r.tip(GameTooltip) end
win.later = true; win:Refresh(); assert(#win.list.data > n)
T.printed = {}
T.fire("PLAYER_LEVEL_UP", 38); T.run(5)
assert(T.printed[#T.printed]:find("new grimoires", 1, true), "Firebolt 5 and Blood Pact 4 are for level 38")
