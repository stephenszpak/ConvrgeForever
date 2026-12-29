-- before: EllesmereUI = { IS_FOREVER = true }; EllesmereUIDB = {}
-- EllesmereUI's Raid Tools against our marker bar: read and switched off the way its options page does it.
local O = CF_NS.Overlaps
T.addons = { EllesmereUI = true, EllesmereUIQoL = true }
local e = O.Find("raidTools")
assert(e and e.module == "raid" and e.key == "markerBar" and e.both and not e.slow)

-- Its settings aren't there: before login, or an older version of it
assert(e.read() == false and O.Theirs(e) == false)
_EUI_RaidTools_DB = function() return nil end
assert(e.read() == false)
_EUI_RaidTools_DB = function() return { profile = {} } end
assert(e.read() == false)

-- Shaped like its saved settings, which start on Never
local tools = { mode = "never", showAs = "one", quickFire = false, pullTimes = { 3, 5, 10 }, buffCheck = false }
local db, applied = { profile = { raidTools = tools } }, 0
_EUI_RaidTools_DB = function() return db end
_EUI_RaidTools_Apply = function() applied = applied + 1; assert(db.profile.raidTools.mode == "never", "saved before it's applied") end
assert(e.read() == false, "Never is off")
tools.mode = nil
assert(e.read() == false, "nothing saved is Never too")
for _, mode in ipairs({ "raid", "group", "always" }) do
    tools.mode = mode
    assert(e.read() == true and O.Theirs(e), mode)
end
assert(applied == 0, "looking changes nothing")

assert(not e.stop(), "done without a reload")
assert(tools.mode == "never" and applied == 1 and e.read() == false)
assert(tools.showAs == "one" and tools.pullTimes[2] == 5, "the rest of its settings stay")

-- A profile switch there gives a new table: never hold on to the old one
local other = { mode = "group" }
db.profile = { raidTools = other }
assert(e.read() == true)
e.stop()
assert(other.mode == "never" and applied == 2)

-- Without its apply function the setting is still saved; without that part of it there's nothing to say
_EUI_RaidTools_Apply = nil
other.mode = "raid"
assert(not e.stop() and other.mode == "never")
other.mode = "raid"
T.addons.EllesmereUIQoL = nil
assert(O.Theirs(e) == false)

-- What it doesn't have on WoW Forever has no entry
for _, t in ipairs({ { "consumes", "raidReady" }, { "bg", "bgHistory" }, { "bg", "enemyTeam" }, { "bg", "pvpFlag" },
    { "bg", "nearbyEnemies" }, { "bg", "killOnSight" }, { "raid", "fightProbe" } }) do
    assert(O.For(t[1], t[2]) == nil, t[2])
end
