-- before: ConvrgeForeverDB = { modules = { ui = true, gold = true } }
-- The top bar: its pieces, clicks, combat, and where it sits.
local CF = CF_NS
local xp, xpMax, guildOnline, asked = 250, 1000, 7, 0
UnitXP, UnitXPMax, GetXPExhaustion = function() return xp end, function() return xpMax end, function() return 100 end
IsInGuild = function() return true end
GetGuildInfo = function() return "Lake House" end
GetNumGuildMembers = function() return 30, guildOnline end
GetGuildRosterInfo = function(i)
    if i == 1 then return "Zed-X", "Member", 3, 20, "Mage", "Durotar", "", "", true, 1, "MAGE" end
    if i == 2 then return SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET, SECRET end
end
C_GuildInfo = { GuildRoster = function() asked = asked + 1 end }
BNGetNumFriends = function() return 5, 2 end
C_BattleNet = { GetFriendAccountInfo = function(i)
    if i == 1 then return { accountName = "Pal", gameAccountInfo = { characterName = "Palla", playerGuid = "Player-1", areaName = "Mulgore", characterLevel = 12 } } end
    return { accountName = SECRET, gameAccountInfo = SECRET }
end }
C_FriendList = { GetNumOnlineFriends = function() return 2 end, GetFriendInfoByIndex = function(i)
    return i == 1 and { connected = true, name = "Palla", guid = "Player-1", level = 12 } or { connected = true, name = "Other", guid = "Player-2", level = 9 }
end }
GetNetStats = function() return 1.2, 0.3, 21, 34 end
GetProfessions = function() return 1, nil, 5 end
GetProfessionInfo = function(i) return i == 1 and "Mining" or "Fishing", 136248, i == 1 and 120 or 40, 150 end
GetInventoryItemDurability = function(slot) if slot == 5 then return 20, 100 elseif slot == 1 then return 90, 100 end end
C_Container.GetContainerNumSlots = function(b) return b <= 1 and 16 or b == 2 and 12 or 0 end
C_Container.GetContainerNumFreeSlots = function(b) if b == 2 then return 12, 1 end return 5, 0 end
local memory = 0
UpdateAddOnMemoryUsage = function() memory = memory + 1 end
GetAddOnMemoryUsage = function(i) return i * 1000 end
C_AddOns.GetNumAddOns = function() return 3 end
C_AddOns.GetAddOnInfo = function(i) return "A" .. i, "Addon " .. i end
local loaded = C_AddOns.IsAddOnLoaded
C_AddOns.IsAddOnLoaded = function(n) if type(n) == "number" then return n < 3 end return loaded(n) end
C_DateAndTime = { GetSecondsUntilDailyReset = function() return 3700 end, GetSecondsUntilWeeklyReset = function() return 200000 end }
local opened = {}
for _, n in ipairs({ "ToggleFriendsFrame", "ToggleGuildFrame", "ToggleAllBags", "ToggleCharacter", "ToggleTimeManager", "ToggleProfessionsBook" }) do
    _G[n] = function() opened[n] = (opened[n] or 0) + 1 end
end
local tip = {}
GameTooltip.SetText = function(_, s) tip = { s } end
GameTooltip.AddLine = function(_, s) tip[#tip + 1] = s end
GameTooltip.AddDoubleLine = function(_, a, b) tip[#tip + 1] = a .. ">" .. b end
local function Tip() return table.concat(tip, "\n") end

T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)
T.run(5)
local f = assert(CF:Feature("ui", "topbar"))
assert(not f.active and not ConvrgeForeverTopBar, "off until switched on")
f:Set(true)
assert(f.active and not f.failed)
local bar = ConvrgeForeverTopBar
local function P(key) return bar.pieces[key] end
local function Text(key) return P(key).text:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
assert(bar:IsShown() and asked > 0)
assert(bar:GetWidth() == 804 and bar:GetHeight() == 28 and #bar._points == 1, "as wide as the game's experience bar")
assert(Text("friends") == "3" and Text("bags") == "10/32" and Text("xp") == "25.0% +10%" and P("friends").icon:IsShown(), "icons and numbers")
f:SetOpt("style", "words"); assert(not P("friends").icon:IsShown())
f:SetOpt("full", true)
assert(Text("friends") == "Friends 3", Text("friends"))
assert(Text("guild") == "Guild 7", Text("guild"))
assert(Text("professions"):find("120") and not Text("professions"):find("40"), "main ones only")
assert(Text("addons") == "Addons 2")
assert(Text("speed") == "60 fps  34 ms", Text("speed"))
assert(Text("bags") == "Bags 10/32", "special bags don't count: " .. Text("bags"))
assert(Text("durability") == "Gear 20%")
assert(Text("xp") == "XP 25.0% +10%", Text("xp"))
assert(Text("gold"):find("12"), Text("gold"))

-- Tooltips; memory is read then and only then.
for key, want in pairs({ friends = "Palla %(Pal%)", guild = "Zed", clock = "Daily reset in>1 h 1 m", speed = "world", gold = "Earned today",
    bags = "10 of 32", durability = "Durability", xp = "750", professions = "Fishing", addons = "Addon 2>" }) do
    P(key):GetScript("OnEnter")(P(key))
    assert(Tip():find(want), key .. ": " .. Tip())
end
assert(memory == 1)
T.run(12); assert(memory == 1, "nothing reads memory by itself")
T.combat = true; P("addons"):GetScript("OnEnter")(P("addons")); T.combat = false
assert(memory == 1, "nor in combat")

-- Clicks: a window, but never in combat.
P("friends"):Click(); P("bags"):Click(); P("durability"):Click(); P("clock"):Click()
assert(opened.ToggleFriendsFrame == 1 and opened.ToggleAllBags == 1 and opened.ToggleCharacter == 1 and opened.ToggleTimeManager == 1)
T.combat = true; P("friends"):Click(); T.combat = false
assert(opened.ToggleFriendsFrame == 1)
P("gold"):Click(); assert(ConvrgeForeverFrame:IsShown())
P("clock"):Click("RightButton"); assert(f:Opt("time") == "SERVER" and Text("clock") == "12:00")
f:SetOpt("h24", false); assert(Text("clock") == "12:00 pm", Text("clock"))

-- Events
guildOnline = 9; T.fire("GUILD_ROSTER_UPDATE"); T.run(1); assert(Text("guild") == "Guild 9")
xp = SECRET; T.fire("PLAYER_XP_UPDATE", "player"); T.run(1); assert(not P("xp"):IsShown(), "unknown isn't shown")
xp = 500; T.fire("PLAYER_XP_UPDATE", "player"); T.run(1); assert(Text("xp"):find("50.0%%") and P("xp"):IsShown())
f:SetOpt("friends", false); assert(not P("friends"):IsShown())
T.fire("FRIENDLIST_UPDATE"); T.run(1); assert(not P("friends"):IsShown())

-- Place
assert(#bar._points == 2 and bar._points[1][1] == "TOPLEFT")
f:SetOpt("edge", "BOTTOM"); assert(bar._points[1][1] == "BOTTOMLEFT")
f:SetOpt("full", false); f:SetOpt("wide", 960); assert(#bar._points == 1 and bar:GetWidth() == 960 and bar._points[1][1] == "BOTTOM")
CF.db.layout.points = { ["ui.topbar"] = { "BOTTOM", "BOTTOM", 40, 5 } }
f:SetOpt("height", 24); assert(bar._points[1][4] == 40, "keeps where it was moved")
f:SetOpt("edge", "TOP"); assert(bar._points[1][1] == "TOP" and bar._points[1][4] == 0)
for _, g in ipairs({ "LEFT", "MIDDLE", "RIGHT", "SPREAD" }) do f:SetOpt("group", g) end
CF.Layout.Open(); T.run(0.2); CF.Layout.Close()

-- Combat, and off
f:SetOpt("hideCombat", true)
T.fire("PLAYER_REGEN_DISABLED"); assert(not bar:IsShown())
T.fire("PLAYER_REGEN_ENABLED"); assert(bar:IsShown())
f:Set(false); assert(not bar:IsShown())
T.fire("PLAYER_REGEN_ENABLED"); T.run(3); assert(not bar:IsShown())
f:Set(true); assert(bar:IsShown())
for e in pairs(f.events) do T.fire(e, SECRET, SECRET) end
T.run(3)
CF.Open("ui", "topbar"); T.run(1)
