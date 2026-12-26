-- before: ConvrgeForeverDB = { modules = { training = true } }; TRAINING_SAMPLE = "10,4,100+11,10,300+12,18,900;20,1,,t+21,24,500;30,10,,u+31,20,,u;40,6,50,A;41,6,50,H;42,6,50,r2;43,6,50,r3;50,20,,q+51,22,400;60,60,2000+61,60,,b;70,40,1000,p"
-- The training data: what's known, trainable and locked, and what a trainer window teaches it.
local CF = CF_NS
local S = CF.Training.Spells
-- The real data of every class can be read, and later ranks never come at a lower level
local shipped = CF.TRAINING_SPELLS
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
    local n, seen = 0, {}
    for spell in assert(shipped[class], class):gmatch("[^;]+") do
        local last, trained = 0, false
        for rank in spell:gmatch("[^+]+") do
            local id, level, cost, flags = rank:match("^(%d+),(%d+),(%d*),?([tqbupAHr%d]*)$")
            assert(id, class .. ": " .. rank)
            assert(not seen[id], class .. " twice: " .. id)
            seen[id], n = true, n + 1
            assert(tonumber(level) >= last and tonumber(level) <= 60, class .. ": " .. spell)
            assert(cost ~= "" or flags:match("^[tqbu]"), "no cost, no reason: " .. rank)
            last, trained = tonumber(level), trained or not flags:match("^[tqb]")
        end
        assert(trained, "nothing trained in " .. spell)
    end
    assert(n > 60, class .. " has " .. n)
end

-- A small class of our own from here on. The stub's character is an Orc.
CF.TRAINING_SPELLS = { SHAMAN = TRAINING_SAMPLE }
local level, known = 20, { [10] = true }
UnitLevel = function() return level end
C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end }
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local function Ids(list) local t = {} for i, r in ipairs(list) do t[i] = r.id end return table.concat(t, " ") end
assert(CF.TRAINING_SPELLS.SHAMAN == TRAINING_SAMPLE, "not read before it's needed")

assert(Ids(S.All()) == "10 41 42 11 30 12 31 51 21 70 60", Ids(S.All()))
assert(Ids(S.Now()) == "41 42 11 30 12 31", Ids(S.Now()))
assert(S.Row(41).cost == 50 and not S.Row(41).seen and S.Row(12).needs.id == 11 and S.Row(31).unsure)
local at, list = S.Next()
assert(at == 40 and Ids(list) == "70" and list[1].portal, "22 and 24 are locked")
assert(S.Row(21).locked and S.Row(51).locked)
known[20], known[50] = true, true
at, list = S.Next()
assert(at == 22 and Ids(list) == "51" and Ids(S.At(24)) == "21")
local sum, blank = S.Sum(S.Now())
assert(sum == 1300 and blank == 2, sum)
known[12] = true
assert(S.Known(11) and Ids(S.Now()) == "41 42 30 31", "a higher rank counts for the lower ones")
known[61] = true; level = 60
assert(S.Known(60) and S.Known(61) and not S.Known(999), "read from a book")
known[61], known[12], level = nil, nil, 20

-- Ignoring takes every rank
S.Ignore(S.Row(12), true)
assert(Ids(S.Wanted(S.Now())) == "41 42 30 31" and S.Ignored(S.Row(11)))
S.Ignore(S.Row(11), false)

-- A trainer's window: prices are kept, what it doesn't list isn't taught, what's new is added
local lines = {}
GetNumTrainerServices = function() return #lines end
GetTrainerServiceInfo = function(i) local l = lines[i]; return "Spell " .. l[1], l[2], 1, l[4], "" end
GetTrainerServiceCost = function(i) return lines[i][3] end
GetTrainerServiceTypeFilter = function() return true end
IsTradeskillTrainer = function() return false end
C_TooltipInfo.GetTrainerService = function(i) return { type = Enum.TooltipDataType.Spell, id = lines[i][1] } end
C_Trainer = { GetTrainerType = function() return T.trainer or 0 end }
lines = { { 900, "available", 7, 10 } }
assert(S.ReadTrainer() == nil and not next(CF.db.training.spells.price), "somebody else's trainer")
T.trainer = 3
lines = { { 11, "available", 270, 10 } }
assert(S.ReadTrainer() == nil, "pet training")
T.trainer = 0
local changes = 0
S.OnChange(function() changes = changes + 1 end)
lines = { { 11, "available", 270, 10 }, { 12, "unavailable", 810, 18 }, { 30, "available", 200, 10 }, { 900, "unavailable", 70, 30 }, { 10, "used", 0, 4 } }
local got = S.ReadTrainer()
assert(#got == 5 and got[1].row.cost == 270 and got[1].row.seen and got[4].row.id == 900)
assert(changes == 1 and S.ReadTrainer() and changes == 1, "once per change")
assert(S.Row(10).cost == 100, "a known one has no price here")
assert(Ids(S.At(30)) == "900" and S.Row(900).cost == 70)
assert(Ids(S.Now()):find("31") , "above what this trainer teaches")
lines[#lines + 1] = { 51, "unavailable", 360, 22 }
S.ReadTrainer()
assert(not Ids(S.All()):find("31"), "listed nowhere, so not taught")
lines[#lines + 1] = { 31, "available", 600, 20 }
S.ReadTrainer()
assert(Ids(S.Now()):find("31") and S.Row(31).cost == 600, "there after all")

-- Hidden answers count as not known, and nothing breaks
C_SpellBook.IsSpellKnown = function() return SECRET end
assert(#S.Now() > 0)
