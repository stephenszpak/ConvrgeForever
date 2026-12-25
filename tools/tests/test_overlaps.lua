-- before: ConvrgeForeverDB = { modules = { qol = true, ui = true, fishing = true, turnin = true } }; EllesmereUI = { }; EllesmereUIDB = {}
-- Jobs both EllesmereUI and we do: noticed, said once, and settled only by a click.
local CF, O = CF_NS, CF_NS.Overlaps
T.addons = { EllesmereUI = true, EllesmereUIQoL = true, EllesmereUIQuestTracker = true, EllesmereUIForeverEssentials = true }
local called, extras = {}, {}
local function Mark(name, ret) return function() called[name] = (called[name] or 0) + 1; return ret end end
EllesmereUI._applyQuickLoot = Mark("loot")
EllesmereUI._applyHideErrorMessages = Mark("errors", true)
EllesmereUI._syncDurWarnEvents = Mark("dur")
EllesmereUI.QoLExtrasGet = function(k) return extras[k] end
EllesmereUI.QoLExtrasSet = function(k, v) extras[k] = v end
EllesmereUI.RefreshPage = Mark("page")
local fish = { sound = true }
EllesmereUI._Fishing = { Get = function(k) return fish[k] end, Cfg = function() return fish end, Apply = Mark("fish") }
_EQT_DB = { profile = { questTracker = { autoTurnIn = false } } }
EllesmereUIQuestTracker = { SyncAutoQuests = Mark("quests") }

-- Every entry points at something of ours that exists, or at nothing yet.
local seen = {}
for _, e in ipairs(O.list) do
    assert(e.id and e.addon and e.name and e.read and e.stop and not seen[e.id], tostring(e.id))
    seen[e.id] = true
    if e.key then assert(CF:Feature(e.module, e.key), "no feature " .. e.key) end
    assert(not e.module or e.shared or e.both, e.id .. " doesn't say what goes wrong")
end
assert(O.For("loot", "feed") == O.Find("lootFeed") and O.Find("flightTimer") and not O.Find("flightTimer").module)

local function Chat()
    local n = 0
    for _, l in ipairs(T.printed) do if l:find("EllesmereUI is doing these too", 1, true) then n = n + 1 end end
    return n
end
T.fire("PLAYER_LOGIN")
T.run(10)
assert(Chat() == 0, "nothing of ours is on")
local repair, junk = CF:Feature("qol", "repair"), CF:Feature("qol", "sellJunk")
assert(O.State(O.For("qol", "repair")) == "theirs", "on while nothing is saved")
assert(O.State(O.For("qol", "fastLoot")) == nil, "off while nothing is saved")
assert(O.State(O.For("qol", "durability")) == "theirs" and O.State(O.For("ui", "tooltipIDs")) == "theirs")

-- The module's part of EllesmereUI isn't loaded: nothing to say.
T.addons.EllesmereUIQoL = nil
assert(O.State(O.For("qol", "repair")) == nil)
T.addons.EllesmereUIQoL = true

repair:Set(true); junk:Set(true)
assert(#O.Conflicts() == 2 and O.State(O.For("qol", "repair")) == "both")
O.Tell(); O.Tell()
assert(Chat() == 1, "said once: " .. Chat())
CF.Open("qol", "vendors"); CF.Open("general", "general")
assert(EllesmereUIDB.autoRepair == nil and EllesmereUIDB.autoSellJunk == nil, "looking changes nothing")

-- The buttons
T.combat = true
assert(not O.UseOurs(O.For("qol", "repair")) and EllesmereUIDB.autoRepair == nil, "not in combat")
T.combat = false
assert(O.UseOurs(O.For("qol", "repair")) and EllesmereUIDB.autoRepair == false and repair.active)
assert(O.State(O.For("qol", "repair")) == "ours")
O.UseTheirs(O.For("qol", "sellJunk"))
assert(not junk.active and EllesmereUIDB.autoSellJunk == nil and O.State(O.For("qol", "sellJunk")) == "theirs")
assert(#O.Conflicts() == 0)
junk:Set(true); O.Tell()
assert(Chat() == 2, "settled, then both on again: said again")
O.UseTheirs(O.For("qol", "sellJunk"))

-- Their own apply functions run, and a reload is asked for only where it's needed.
EllesmereUIDB.quickLoot, EllesmereUIDB.hideErrorMessages = true, true
CF:Feature("qol", "fastLoot"):Set(true); CF:Feature("qol", "hideErrors"):Set(true); CF:Feature("qol", "durability"):Set(true)
for _, k in ipairs({ "fastLoot", "hideErrors", "durability" }) do assert(O.UseOurs(O.For("qol", k)), k) end
assert(EllesmereUIDB.quickLoot == false and called.loot == 1 and called.dur == 1 and extras.repairWarning == false)
assert(O.For("qol", "hideErrors").reload and not O.For("qol", "fastLoot").reload)
CF:Feature("fishing", "splash"):Set(true)
assert(O.UseOurs(O.Find("splash")) and fish.sound == false and called.fish == 1)

-- One setting of theirs against two of ours; ours can be a module's own setting.
_EQT_DB.profile.questTracker.autoTurnIn = true
CF:Feature("qol", "questTurnIn"):Set(true)
assert(O.State(O.Find("turnin")) == "both" and O.State(O.For("qol", "questTurnIn")) == "both")
O.UseTheirs(O.Find("turnin"))
assert(CF.db.turnin.enabled == false and O.State(O.For("qol", "questTurnIn")) == "both")
assert(O.UseOurs(O.For("qol", "questTurnIn")) and called.quests == 1)

-- Only our spell IDs overlap; tutorials are one game setting.
local ids = CF:Feature("ui", "tooltipIDs")
ids:Set(true)
assert(O.State(O.For("ui", "tooltipIDs")) == "both")
ids:SetOpt("spell", false)
assert(O.State(O.For("ui", "tooltipIDs")) == "theirs")
EllesmereUIDB.hideTutorials = true
CF:Feature("qol", "hideTutorials"):Set(true)
assert(#O.Conflicts() == 0)

-- A setting that can't be switched off leaves ours as it was and says so.
_EQT_DB.profile.questTracker.autoTurnIn = true
O.For("qol", "questTurnIn").stop = function() end
assert(not O.UseOurs(O.For("qol", "questTurnIn")) and CF:Feature("qol", "questTurnIn").active)

-- Pages draw in every state, and the button on the card does it.
for _, p in ipairs({ "vendors", "loot", "quests", "interface", "alerts" }) do CF.Open("qol", p) end
repair:Set(true); EllesmereUIDB.autoRepair = nil
CF.Open("general", "general"); CF.Open("qol", "vendors")
local button
for _, f in ipairs(T.frames) do
    if f.text and f.text._text == "Use ours" and f:IsShown() and f:IsVisible() then button = button or f end
end
assert(button, "a button to choose with")
button:Click()
assert(EllesmereUIDB.autoRepair == false and not button:IsShown())
T.run(10)
