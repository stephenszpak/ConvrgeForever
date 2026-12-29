-- Jobs EllesmereUI can do too. With its switch and ours both on, both act: junk is
-- sold twice, quests are handed in twice. The table below says which of its settings
-- goes with which of ours, how to read it, and how its own options page turns it off.
-- Its settings are only ever changed by a click on "Use ours".
--
--   O.For(module, key)     the entry for a feature, or nil
--   O.Find(id)             an entry by its id
--   O.State(e)             "both", "theirs", "ours", or nil when neither is on
--   O.Conflicts()          every entry where both are on and it matters
--   O.UseOurs(e), O.UseTheirs(e)     turn the other one off
--   O.Notice(parent, e, changed)     the lines and buttons on a card (Cards.lua)
--
-- Entry: id, addon (the part of EllesmereUI that does it), name (its setting's name
-- there), read() -> on, stop() -> true when that needs a reload to finish, both (what
-- happens with both on). For a feature of ours: module, key. For another setting of a
-- module: module, label, get(db), set(db, on). An entry without a module isn't matched
-- to anything of ours yet. shared: both switches are the same game setting, so they
-- can't get in each other's way. slow: turning theirs off takes a reload to finish.
-- option: only that option of our feature overlaps.

local _, CF = ...
local W = CF.W
local C = W.C
local O = {}
CF.Overlaps = O

---------------------------------------------------------------------------
-- EllesmereUI's settings
---------------------------------------------------------------------------
local function DB() return type(EllesmereUIDB) == "table" and EllesmereUIDB or nil end

local function Run(name, ...)
    local fn = EllesmereUI and EllesmereUI[name]
    if type(fn) == "function" then return fn(...) end
end

-- A switch in EllesmereUIDB. default: what it does while nothing is saved.
-- apply: the function its options page calls after a change.
local function Plain(key, default, apply)
    return function()
        local db = DB()
        if not db then return false end
        if db[key] == nil then return default end
        return db[key] and true or false
    end, function()
        DB()[key] = false
        if apply then return Run(apply) end
    end
end

-- One that follows its profiles.
local function Extra(key, default, ...)
    local applies = { ... }
    return function()
        if not (EllesmereUI.QoLExtrasGet and EllesmereUI.QoLExtrasSet) then return false end
        local v = EllesmereUI.QoLExtrasGet(key)
        if v == nil then return default end
        return v and true or false
    end, function()
        EllesmereUI.QoLExtrasSet(key, false)
        for _, name in ipairs(applies) do Run(name) end
    end
end

-- One of its quest tracker's.
local function Quest(key, apply)
    local function Settings()
        local d = _G._EQT_DB
        return d and d.profile and d.profile.questTracker
    end
    return function()
        local s = Settings()
        return s and s[key] and true or false
    end, function()
        Settings()[key] = false
        local t = _G.EllesmereUIQuestTracker
        if t and t[apply] then t[apply]() end
    end
end

-- One of its Forever Essentials, reached through what they give the options page.
local function Essential(tool, key)
    local function Tool()
        local t = EllesmereUI[tool]
        return t and t.Get and t.Cfg and t.Apply and t
    end
    return function()
        local t = Tool()
        return t and t.Get(key) == true or false
    end, function()
        local t = Tool()
        t.Cfg()[key] = false
        t.Apply()
    end
end

---------------------------------------------------------------------------
-- The table
---------------------------------------------------------------------------
O.list = {}
local QOL, SKIN, QUESTS, FOREVER = "EllesmereUIQoL", "EllesmereUIBlizzardSkin", "EllesmereUIQuestTracker", "EllesmereUIForeverEssentials"

local function Add(id, addon, name, read, stop, more)
    local e = more or {}
    e.id, e.addon, e.name, e.read, e.stop = id, addon, name, read, stop
    O.list[#O.list + 1] = e
end
local function Pair(id, addon, name, module, key, both, read, stop)
    Add(id, addon, name, read, stop, { module = module, key = key, both = both })
end

Pair("repair", QOL, "Auto Repair", "qol", "repair", "Both would repair your gear.", Plain("autoRepair", true))
Pair("sellJunk", QOL, "Auto Sell Junk", "qol", "sellJunk", "Both would sell your junk.", Plain("autoSellJunk", true))
Pair("bulkBuy", SKIN, "Bulk Buy", "qol", "bulkBuy", "Theirs opens with Shift-click, ours with Alt-click.",
    Plain("merchantBulkBuy", false, "_Merchant_RefreshBulkBuy"))
Pair("fastLoot", QOL, "Quick Loot", "qol", "fastLoot", "Both would auto loot.", Plain("quickLoot", false, "_applyQuickLoot"))
Pair("typeDelete", QOL, "Auto-Fill Delete Confirmation", "qol", "typeDelete", "Both would fill in DELETE.",
    Plain("autoFillDelete", false))
Pair("skipCinematics", QOL, "Automatically Skip If Possible", "qol", "skipCinematics", "Both would skip them.",
    Plain("skipCinematicsAuto", false))
Pair("hideErrors", QOL, "Hide Error Messages", "qol", "hideErrors", "Errors you've kept could show twice.",
    Plain("hideErrorMessages", false, "_applyHideErrorMessages"))
O.list[#O.list].slow = true
Pair("hideScreenshot", QOL, "Hide Screenshot Status", "qol", "hideScreenshot", "Theirs also hides failed screenshot messages.",
    Plain("hideScreenshotStatus", true, "_applyScreenshotStatus"))
Pair("tooltipIDs", "EllesmereUI", "Spell ID on Tooltip", "ui", "tooltipIDs",
    "Spell IDs would show twice. Theirs only covers spells.", Plain("showSpellID", true, "SyncAuraSpellIDCVar"))
O.list[#O.list].option = "spell"
Pair("combatAlert", QOL, "Combat Alert", "qol", "combatAlert", "You'd see two combat alerts.",
    Extra("combatAlertEnabled", false, "_applyCombatAlert"))
Pair("durability", QOL, "Low Durability Warning", "qol", "durability", "You'd see two durability warnings.",
    Extra("repairWarning", true, "_syncDurWarnEvents", "_durWarnHidePreview"))
Pair("unspentPoints", QOL, "Unspent Talents Alert", "qol", "unspentPoints", "You'd see two reminders.",
    Extra("talentAlertEnabled", false, "_applyTalentAlert"))
Pair("gossipOnly", QOL, "Auto Select Single Gossip", "qol", "gossipOnly", "Both would select the option.",
    Plain("autoGossip", false, "_applyAutoGossip"))
Pair("acceptRes", QOL, "Auto-Accept Resurrection", "qol", "acceptRes", "Theirs accepts a res from anyone, whatever you set "
    .. "here.",
    Plain("autoAcceptRes", false, "_applyAutoAcceptRes"))
Pair("rewardValue", FOREVER, "Most Valuable Quest Reward", "qol", "rewardValue", "The best reward would be marked twice.",
    function()
        local t = EllesmereUI._QuestRewards
        local mode = t and t.GetMode and t.GetMode()
        return mode ~= nil and mode ~= "none"
    end,
    function()
        EllesmereUI._QuestRewards.Cfg().mode = "none"
        EllesmereUI._QuestRewards.Apply()
    end)
Pair("questAccept", QUESTS, "Auto Accept Quests", "qol", "questAccept", "Both would accept quests, and theirs ignores your "
    .. "exceptions here.",
    Quest("autoAccept", "SyncAutoQuests"))
Pair("questTurnIn", QUESTS, "Auto Turn In Quests", "qol", "questTurnIn", "Both would turn in the quest.",
    Quest("autoTurnIn", "SyncAutoQuests"))
Pair("questProgress", QUESTS, "Announce Progress", "qol", "questProgress", "Your party would get every update twice.",
    Quest("announceProgress", "ApplyQuestProgress"))
Pair("splash", FOREVER, "Fishing Sounds", "fishing", "splash", "Both change your volume, so it could be restored wrong.",
    Essential("_Fishing", "sound"))

-- Its own experience and reputation bars: part of its action bars, shown unless it's
-- set to use the game's or that bar's visibility is Never.
local BARS = "EllesmereUIActionBars"
local function DataBar(key)
    local function Bar()
        local lite = EllesmereUI.Lite
        local addon = lite and lite.GetAddon and lite.GetAddon(BARS, true)
        local p = addon and addon.db and addon.db.profile
        if p and not p.useBlizzardDataBars and p.bars then return addon, p.bars[key] end
    end
    return function()
        local addon, s = Bar()
        return s and not addon.VisibilityCompat.IsNever(s) or false
    end, function()
        local addon, s = Bar()
        addon.VisibilityCompat.ApplyMode(s, "never")
        for _, name in ipairs({ "RefreshRuntimeVisibility", "RefreshMouseover", "ApplyCombatVisibility" }) do
            if addon[name] then addon[name](addon) end
        end
    end
end
Pair("xpBar", BARS, "XP Bar", "progress", "xpBar", "You'd see two XP bars.", DataBar("XPBar"))
Pair("repBar", BARS, "Reputation Bar", "progress", "repBar", "You'd see two reputation bars.", DataBar("RepBar"))

-- Settings inside one of its parts' profiles, which has a global function to apply them.
-- there(profile): whether what the setting belongs to is used at all.
local function InProfile(addon, part, key, default, apply, there)
    local function Part()
        local lite = EllesmereUI.Lite
        local a = lite and lite.GetAddon and lite.GetAddon(addon, true)
        local p = a and a.db and a.db.profile
        return p and (not there or there(p)) and p[part]
    end
    return function()
        local s = Part()
        if not s then return false end
        if s[key] == nil then return default end
        return s[key] and true or false
    end, function()
        Part()[key] = false
        if _G[apply] then _G[apply]() end
    end
end
Pair("swingTimer", "EllesmereUIResourceBars", "Swing Timer", "hud", "swing", "You'd see two swing timers.",
    InProfile("EllesmereUIResourceBars", "swingTimer", "enabled", false, "_ERB_Apply"))
Pair("focusCast", "EllesmereUIUnitFrames", "Focus cast bar", "hud", "focusCast", "Your focus target's casts would show twice.",
    InProfile("EllesmereUIUnitFrames", "focus", "showCastbar", true, "_EUF_ReloadFrames", function(p)
        local source = p.frameSource and p.frameSource.focus        -- its focus frame may be off altogether
        return not (p.enabledFrames and p.enabledFrames.focus == false) and source ~= "blizzard" and source ~= "hidden"
    end))

Pair("lootRolls", QOL, "Loot Roll Frame", "loot", "rollBars", "Every loot roll would show twice.",
    function()
        local t = EllesmereUI._LootRolls
        return t and t.Get and t.Cfg and t.Apply and t.Get("enabled") == true or false
    end,
    function()
        local t = EllesmereUI._LootRolls
        t.Cfg().enabled = false
        t.Apply()
        return t.Suppressed and t.Suppressed() and true or false
    end)
O.list[#O.list].slow = true

local read, stop = Plain("hideTutorials", false, "_applyHideTutorials")
Add("hideTutorials", QOL, "Tutorial Popups", read, stop, { module = "qol", key = "hideTutorials", shared = true })

-- Settings of ours that aren't features
read, stop = Quest("autoTurnIn", "SyncAutoQuests")
Add("turnin", QUESTS, "Auto Turn In Quests", read, stop, { module = "turnin", label = "Turn-ins",
    both = "Both would turn in the quest.",
    get = function(db) return db.enabled end, set = function(db, on) db.enabled = on end })
read, stop = Essential("_Fishing", "doubleClick")
Add("fishingClick", FOREVER, "Fishing double-click", read, stop, { module = "fishing", label = "Double right-click to cast",
    both = "Both would cast on the same click.",
    get = function(db) return db.doubleClick end, set = function(db, on) db.doubleClick = on end })

Pair("junkWindow", FOREVER, "Junk Items", "loot", "destroyItem", "Both offer to destroy your cheapest item.",
    Essential("_JunkItems", "enabled"))
Pair("lootFeed", FOREVER, "Loot Feed", "loot", "feed", "All your loot would show twice.", Essential("_LootFeed", "enabled"))

-- Class tools. Only for classes that have them: an entry has to point at something of ours.
local function PowerBar()
    local d = _G._ERB_AceDB
    return d and d.profile and d.profile.primary
end
local RESOURCES, _, class = "EllesmereUIResourceBars", UnitClass("player")
if class == "DRUID" then
    Pair("druidMana", RESOURCES, "Mana Bar while Shapeshifted", "class", "druidMana", "You'd see two mana bars.",
        function() local p = PowerBar(); return p and p.foreverDruidMana and p.foreverDruidMana.enabled or false end,
        function() PowerBar().foreverDruidMana.enabled = false; _G._ERB_Apply() end)
end
if class ~= "WARRIOR" and class ~= "ROGUE" then
    Pair("manaSpark", RESOURCES, "Mana Regen Spark", "class", "fiveSeconds", "The five-second rule would show twice.",
        function() local p = PowerBar(); return p and p.manaRegenSpark == true or false end,
        function() PowerBar().manaRegenSpark = false; _G._ERB_Apply() end)
end
local function Tracking()
    local d = _G._EABR_AceDB
    return d and d.profile and d.profile.forever
end
Pair("trackingReminder", "EllesmereUIAuraBuffReminders", "Gathering Tracking and Find Treasure", "class", "tracking",
    "You'd see two tracking reminders.",
    function() local t = Tracking(); return t and (t.gather or t.treasure) and true or false end,
    function() local t = Tracking(); t.gather, t.treasure = false, false; _G._EABR_RequestRefresh() end)

Pair("threat", FOREVER, "Threat Meter", "hud", "threat", "You'd see two threat meters.", Essential("_ThreatMeter", "enabled"))
local meterOn = Essential("_ThreatMeter", "enabled")
local soundOn, soundOff = Essential("_ThreatMeter", "warnSound")
Pair("threatSound", FOREVER, "Threat Meter's Warning Sound", "hud", "threatSound", "You'd hear two threat warnings.",
    function() return meterOn() and soundOn() end, soundOff)
local function HealerMana()
    local lite = EllesmereUI.Lite
    local addon = lite and lite.GetAddon and lite.GetAddon("EllesmereUIRaidFrames", true)
    local p = addon and addon.db and addon.db.profile
    return p and p.healerMana
end
Pair("healerMana", "EllesmereUIRaidFrames", "Healer Mana Display", "hud", "healerMana", "You'd see two healer mana lists.",
    function() local s = HealerMana(); return s and s.mode and s.mode ~= "none" or false end,
    function()
        HealerMana().mode = "none"
        if _G._ERF_RefreshAll then _G._ERF_RefreshAll() end
    end)
-- Its raid tools (marker, ready check and pull timer buttons) have no switch either: when
-- they show is a choice, and Never is off. That also lets go of the keys set for them.
local function RaidTools()
    local db = _G._EUI_RaidTools_DB and _G._EUI_RaidTools_DB()
    return db and db.profile and db.profile.raidTools
end
Pair("raidTools", QOL, "Raid Tools", "raid", "markerBar", "You'd have two sets of raid marker, ready check and pull timer "
    .. "buttons.",
    function() local s = RaidTools(); return s and s.mode ~= nil and s.mode ~= "never" or false end,
    function()
        RaidTools().mode = "never"
        if _G._EUI_RaidTools_Apply then _G._EUI_RaidTools_Apply() end
    end)
-- Its damage meters have no switch: the whole part is on or off, and while it's on it turns the game's own meter off.
local METERS = "EllesmereUIDamageMeters"
local function MetersOn()
    local get = C_AddOns and C_AddOns.GetAddOnEnableState
    return not get or get(METERS) > 0
end
Pair("damageMeter", METERS, "Damage Meters", "hud", "damageMeter",
    "Theirs hides the default damage meter, so ours has nothing to restyle. Using ours turns theirs off.", MetersOn,
    function()
        C_AddOns.DisableAddOn(METERS)
        C_CVar.SetCVar("damageMeterEnabled", "1")
        return true
    end)
O.list[#O.list].slow = true

-- Its cursor circle, with the global cooldown and cast circles that go around it. All
-- three, and the crosshair, are in its cursor settings.
local function CursorDB() return _G._ECL_AceDB and _G._ECL_AceDB.profile end
Pair("mouseRing", QOL, "Cursor Circle", "hud", "mouseRing", "You'd have two rings around your cursor.",
    function()
        local p = CursorDB()
        return p and (p.enabled ~= false or p.gcd and p.gcd.enabled or p.castCircle and p.castCircle.enabled) and true or false
    end,
    function()
        local p = CursorDB()
        p.enabled = false
        if p.gcd then p.gcd.enabled = false end
        if p.castCircle then p.castCircle.enabled = false end
        for _, name in ipairs({ "_ECL_Apply", "_ECL_UpdateVisibility", "_ECL_ApplyGCDCircle", "_ECL_ApplyCastCircle", "_ECL_RegisterUnlock" }) do
            if _G[name] then _G[name]() end
        end
    end)
Pair("crosshair", QOL, "Character Crosshair", "hud", "crosshair", "You'd see two crosshairs.",
    function()
        local v = EllesmereUI.GetCrosshairValue and EllesmereUI.GetCrosshairValue("crosshairSize")
        return v ~= nil and v ~= "None"
    end,
    function()
        CursorDB().crosshairSize = "None"
        Run("_applyCrosshair")
    end)
local function CampDB()
    local d = _G._EABR_AceDB
    return d and d.profile and d.profile.forever
end
Pair("campBenefits", "EllesmereUIAuraBuffReminders", "Camp Benefits", "hud", "campfire", "You'd get two reminders for the "
    .. "buff.",
    function() local s = CampDB(); return s and s.camp and true or false end,
    function()
        CampDB().camp = false
        if _G._EABR_RequestRefresh then _G._EABR_RequestRefresh() end
    end)

local function Reminders()
    local db = _G._EABR_AceDB
    return db and db.profile and db.profile.display
end
Pair("buffRemind", "EllesmereUIAuraBuffReminders", "AuraBuff Reminders", "consumes", "buffRemind", "You'd see two rows of "
    .. "buff reminders.",
    function()
        local d = Reminders()
        return d and d.remindersEnabled ~= false or false
    end,
    function()
        Reminders().remindersEnabled = false
        for _, name in ipairs({ "_EABR_UpdateGroupAuraRegistration", "_EABR_RequestRefresh" }) do
            if type(_G[name]) == "function" then _G[name]() end
        end
    end)

Pair("newRanks", FOREVER, "Auto Uprank Spells on Bars", "bars", "newRanks", "Both would change your bars, and theirs "
    .. "doesn't ask first.",
    Essential("_SpellUprank", "enabled"))

Pair("worldMarker", FOREVER, "Show Waypoints in the World", "map", "worldMarker", "You'd see two markers on the same spot.",
    Essential("_InGameNavigation", "enabled"))

Pair("mapReveal", FOREVER, "Reveal Unexplored Areas", "map", "reveal", "Unexplored areas would be drawn twice.", Essential("_MapReveal", "enabled"))
Pair("mapFade", FOREVER, "Fade Map While Moving", "map", "mapFade", "Both control the same game setting.", Essential("_MapFade", "enabled"))
local levelsOn, levelsOff = Essential("_ZoneLevels", "enabled")
local fishingOn, fishingOff = Essential("_ZoneLevels", "fishing")
Pair("zoneLevels", FOREVER, "Show Zone Levels and Fishing Skill", "map", "levels", "They'd overwrite each other.",
    function() return levelsOn() or fishingOn() end, function() levelsOff(); fishingOff() end)
Pair("mapCoords", QOL, "Map Coordinates", "map", "coords", "You'd see two sets of coordinates.", Plain("mapCoords", false, "_applyMapCoords"))

local markersOn = Essential("_MapTravel", "enabled")
local instancesOn, instancesOff = Essential("_MapTravel", "instances")
Pair("mapEntrances", FOREVER, "Map Markers: Instances", "map", "entrances", "Every instance entrance would show twice.",
    function() return markersOn() and instancesOn() end, instancesOff)
Pair("flightTimer", FOREVER, "Flight Timer", "map", "flightTimer", "You'd see two flight timers.",
    Essential("_FlightTimer", "enabled"))

Pair("trainAll", QOL, "Train All Button", "training", "trainerPanel", "You'd see two Train All buttons. Theirs doesn't "
    .. "confirm or skip spells you've ignored.",
    Plain("trainAllButton", false, "_applyTrainAllButton"))

Pair("gatherSkill", FOREVER, "Gathering Skill in Tooltips", "crafts", "nodeTooltips", "Herbs and ore would show the skill "
    .. "twice. Theirs skips the minimap.",
    Essential("_GatherSkill", "enabled"))
O.list[#O.list].option = "world"

local levelOn, levelOff = Plain("tooltipItemLevel", true)
Pair("tooltipLevel", SKIN, "Item Level on tooltips", "best", "gearScore", "Player tooltips would show item level twice, "
    .. "and both addons would inspect.",
    function() return DB() and DB().customTooltips ~= false and levelOn() or false end, levelOff)
O.list[#O.list].option = "itemLevel"

-- Item levels on the gear slots: only that option of ours gives way, the other marks stay.
Pair("slotLevels", SKIN, "Item Level on the character and inspect windows", "best", "slotMarks", "Every slot would show "
    .. "its item level twice.",
    function()
        local db = DB()
        if not db then return false end
        return db.themedCharacterSheet ~= false and db.showItemLevel ~= false
            or db.themedInspectSheet ~= false and db.inspectShowItemLevel ~= false
    end,
    function()
        DB().showItemLevel, DB().inspectShowItemLevel = false, false
        Run("_refreshItemLevelVisibility")
        Run("_refreshInspectItemLevelVisibility")
    end)
O.list[#O.list].option = "itemLevel"
O.list[#O.list].set = function(_, on) CF:Feature("best", "slotMarks"):SetOpt("itemLevel", on) end

-- Its bags and bank are one part, switched off as a whole the way its options do it, and only gone after a reload:
-- Modules/Bags looks at what's loaded and stays shut until then. It has no guild bank.
local BAGS = "EllesmereUIBags"
local function BagsOn()
    local A = C_AddOns
    return not (A and A.GetAddOnEnableState) or (CF.Plain(A.GetAddOnEnableState(BAGS)) or 0) > 0
end
local function BagsOff()
    if DB() then DB().bagsUserChosen = true end       -- or it might turn itself on or off again at the next login
    C_AddOns.DisableAddOn(BAGS)
    return true
end
for _, t in ipairs({ { "bagWindow", "bagWindow", "Two bag windows would open, so ours stays closed." },
    { "bankWindow", "bankWindow", "Two bank windows would open, so ours stays closed." } }) do
    Pair(t[1], BAGS, "Bags module", "bags", t[2], t[3] .. " Its bags and bank are linked: using ours disables both.", BagsOn, BagsOff)
    O.list[#O.list].slow = true
end

-- Its nameplates say themselves whether the quest mark is on, which hangs on several of its settings.
local function Plates()
    local ns = _G.EllesmereNameplates_NS
    return ns and ns.NP_QuestIconOn and ns.db and ns.db.profile and ns or nil
end
Pair("questNameplates", "EllesmereUINameplates", "Quest Indicator", "journal", "questNameplates", "Quest mobs would be "
    .. "marked twice.",
    function()
        local ns = Plates()
        return ns and ns.NP_QuestIconOn() and true or false
    end,
    function()
        local ns = Plates()
        if not ns then return end
        ns.db.profile.classificationHideQuest = true
        if ns.RefreshQuestObjective then ns.RefreshQuestObjective() end
        if _G._ENP_RefreshAllSettings then _G._ENP_RefreshAllSettings() end
    end)

-- Marks on the items in its bags: only that place of ours gives way.
local function BagSetting(key, default)
    local function Profile()
        local db = EllesmereUI._bagsDB
        return db and db.profile
    end
    return function()
        local p = Profile()
        if not p then return false end
        if p[key] == nil then return default end
        return p[key] and true or false
    end, function()
        Profile()[key] = false
        local bags, bank = _G.EUI_Bags, _G.EUI_BankFrame
        if bags and bags.RefreshInventory then bags:RefreshInventory() end
        if bank and bank.RefreshBank then bank:RefreshBank() end
    end
end
for _, t in ipairs({ { "bagLevels", "Show Item Level", "itemLevel", "Gear in its bags would show item level twice.", "showItemlevelInBags", true },
    { "bagBoe", "Show BoE / Warbound Text", "boeMark", "Gear in its bags would show it twice.", "bagDisplayBindType", false },
    { "bagCoin", "Junk Item Visuals: Coin Icon", "junkCoin", "Junk in its bags could show two coins.", "bagShowJunkCoin", false } }) do
    Pair(t[1], BAGS, t[2], "bags", t[3], t[4], BagSetting(t[5], t[6]))
    local e = O.list[#O.list]
    e.option = "eui"
    e.set = function(_, on) CF:Feature("bags", t[3]):SetOpt("eui", on) end
end

---------------------------------------------------------------------------
-- Who's on
---------------------------------------------------------------------------
function O.Find(id)
    for _, e in ipairs(O.list) do if e.id == id then return e end end
end

function O.For(module, key)
    if not EllesmereUI or not key then return nil end
    for _, e in ipairs(O.list) do if e.module == module and e.key == key then return e end end
end

function O.Label(e)
    if e.label then return e.label end
    local f = CF:Feature(e.module, e.key)
    return f and f.label or e.name
end

function O.Theirs(e)
    if not EllesmereUI or not CF.AddOnLoaded(e.addon) then return false end
    local ok, on = pcall(e.read)
    return ok and on or false
end

function O.Ours(e)
    local m = e.module and CF.modules[e.module]
    if not (m and m.db and CF:IsModuleEnabled(e.module)) then return false end
    if e.get then return e.get(m.db) and true or false end
    local f = CF:Feature(e.module, e.key)
    return f and f.db and f.db.on and (not e.option or f:Opt(e.option)) or false
end

function O.State(e)
    local ours, theirs = O.Ours(e), O.Theirs(e)
    return ours and theirs and "both" or theirs and "theirs" or ours and "ours" or nil
end

function O.Conflicts()
    local out = {}
    for _, e in ipairs(EllesmereUI and O.list or {}) do
        if e.module and not e.shared and O.State(e) == "both" then out[#out + 1] = e end
    end
    return out
end

---------------------------------------------------------------------------
-- Choosing
---------------------------------------------------------------------------
local function SetOurs(e, on)
    if e.set then return e.set(CF.modules[e.module].db, on) end
    local f = CF:Feature(e.module, e.key)
    if f then f:Set(on) end
end

local function Settled(e)
    if CF.db.general.overlapTold then CF.db.general.overlapTold[e.id] = nil end
    if EllesmereUI.RefreshPage then pcall(EllesmereUI.RefreshPage, EllesmereUI) end   -- its options, if they're open
end

-- Ours stops first and starts again after, so what it saves to put back later
-- (volumes, for one) is what you have without EllesmereUI's.
function O.UseOurs(e)
    if InCombatLockdown() then CF.Print("EllesmereUI's settings can't be changed in combat.") return false end
    if not O.Theirs(e) then return true end
    SetOurs(e, false)
    local ok, reload = CF.Try("overlap " .. e.id, e.stop)
    SetOurs(e, true)
    if not ok or O.Theirs(e) then
        CF.Print(("couldn't disable EllesmereUI's %s. Turn it off in its own options."):format(e.name))
        return false
    end
    e.reload = reload == true or nil
    Settled(e)
    return true
end

function O.UseTheirs(e)
    SetOurs(e, false)
    Settled(e)
end

---------------------------------------------------------------------------
-- The notice on a card. n:Place(x, y, width) puts it there and returns its height,
-- 0 when there's nothing to say.
---------------------------------------------------------------------------
function O.Notice(parent, e, changed)
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    W.Flat(box, 0.05, 0.05, 0.05, 1, 0.05, 0.05, 0.05, 1)      -- darker than the card, so its buttons stand out
    local n = { box = box, text = W.Text(box, 12, unpack(W.TEXT)) }
    n.text:SetWordWrap(true)
    n.text:SetJustifyV("TOP")
    n.text:SetPoint("TOPLEFT", 34, -10)
    local mark = W.Icon(box, "info", 16)
    mark:SetPoint("TOPLEFT", 10, -9)
    W.OnAccent(function() mark:SetVertexColor(W.AccentForText()) end)
    n.ours = W.Button(box, "Use ours", 90, 20, function() O.UseOurs(e); changed() end)
    W.Tooltip(n.ours, ("Disables EllesmereUI's %s."):format(e.name))
    n.theirs = W.Button(box, "Use EllesmereUI's", 130, 20, function() O.UseTheirs(e); changed() end)
    W.Tooltip(n.theirs, "Disables ours.")
    n.reload = W.Button(box, "Reload UI", 90, 20, function() ReloadUI() end)

    function n:Place(x, y, width)
        local state, text = O.State(e), nil
        local both = state == "both" and not e.shared
        if both then
            text = C(W.YELLOW, ("EllesmereUI's %s is enabled too."):format(e.name)) .. " " .. (e.both or "")
                .. " Pick one: " .. (e.slow and "using ours requires a reload." or "no reload needed.")
        elseif state == "both" then
            text = "EllesmereUI's option is on too. That's fine: they share one game setting."
        elseif state == "theirs" then
            text = ("EllesmereUI already does this (%s)."):format(e.name)
        elseif e.reload and state == "ours" then
            text = C(W.YELLOW, "EllesmereUI's is off, but needs a reload to fully stop.")
        end
        self.box:SetShown(text ~= nil)
        self.ours:SetShown(both)
        self.theirs:SetShown(both)
        local wantReload = e.reload and state == "ours" or false
        self.reload:SetShown(wantReload)
        if not text then return 0 end
        self.box:ClearAllPoints()
        self.box:SetPoint("TOPLEFT", x, -y)
        self.box:SetWidth(math.max(100, width))
        self.text:SetWidth(math.max(60, width - 44))
        self.text:SetText(text)
        local h = math.max(12, self.text:GetStringHeight()) + 20
        if both or wantReload then
            self.ours:ClearAllPoints()
            self.ours:SetPoint("TOPLEFT", 34, -(h - 4))
            self.theirs:ClearAllPoints()
            self.theirs:SetPoint("LEFT", self.ours, "RIGHT", 6, 0)
            self.reload:ClearAllPoints()
            self.reload:SetPoint("TOPLEFT", 34, -(h - 4))
            h = h + 26
        end
        self.box:SetHeight(h)
        return h
    end
    return n
end

---------------------------------------------------------------------------
-- One quiet line at login, once per pair until it's settled
---------------------------------------------------------------------------
function O.Tell()
    local g = CF.db.general
    local told, now, new = g.overlapTold or {}, {}, {}
    for _, e in ipairs(O.Conflicts()) do
        now[e.id] = true
        if not told[e.id] then new[#new + 1] = O.Label(e) end
    end
    g.overlapTold = next(now) and now or nil
    if #new == 0 then return end
    local names = table.concat(new, ", ", 1, math.min(3, #new))
    if #new > 3 then names = names .. (" and %d more"):format(#new - 3) end
    CF.Print(("EllesmereUI also handles: %s. Pick one of each in /cf > Modules."):format(names))
end

CF.On("PLAYER_LOGIN", function()
    if EllesmereUI then C_Timer.After(8, function() CF.Try("overlaps", O.Tell) end) end
end)
