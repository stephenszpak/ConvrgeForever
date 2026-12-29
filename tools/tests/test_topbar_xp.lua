-- before: ConvrgeForeverDB = { modules = { ui = true, progress = true } }
-- The top bar and the experience bar as one piece: when they join, what the top bar says then, and going back.
local CF = CF_NS
UnitLevel = function() return 20 end
GetMaxPlayerLevel = function() return 60 end
UnitXP, UnitXPMax, GetXPExhaustion = function() return 4000 end, function() return 10000 end, function() return 2000 end
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local top, xp = CF:Feature("ui", "topbar"), CF:Feature("progress", "xpBar")

xp:Set(true); T.run(1)
local b = xp.bar
assert(b:GetWidth() == 500 and b:GetHeight() == 16 and not b.host and b.texts.left._text == "Level 20", "alone")
top:Set(true); T.run(1)
local bar = ConvrgeForeverTopBar
local function Piece() return (bar.pieces.xp.text:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function Joined()
    if b.host ~= bar then return false end
    assert(b:GetWidth() == bar:GetWidth() and b:GetHeight() == 7 and #b._points == 1 and b._points[1][2] == bar)
    assert(b.texts.left._text == "" and not bar.line:IsShown() and Piece() == "20", Piece())
    return true
end
local function Alone()
    assert(b.host == nil and b._points[1][2] == UIParent and b:GetHeight() == 16 and bar.line:IsShown() and Piece():find("40.0%%"))
    return true
end
assert(Joined() and b._points[1][1] == "TOPLEFT" and b._points[1][3] == "BOTTOMLEFT")
assert(math.abs(b.fills.fill._value - 0.4) < 0.001 and b.ticks[9]:IsShown())
b._scripts.OnEnter(b); assert(b.texts.left._text == "" and GameTooltip:IsShown()); b._scripts.OnLeave(b)
xp:SetOpt("joinMarks", false); assert(not b.ticks[1]:IsShown()); xp:SetOpt("joinMarks", true)

-- As wide as it, whatever it does
top:SetOpt("wide", 600); assert(Joined() and b:GetWidth() == 600)
top:SetOpt("full", true); assert(b.host == bar); top:SetOpt("full", false); assert(Joined())
-- Gone with it in combat
top:SetOpt("hideCombat", true); T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not bar:IsShown() and not b:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(bar:IsShown() and b:IsShown() and Joined()); top:SetOpt("hideCombat", false)

-- By choice, upright, at the other edge, or somewhere else: a bar of its own, and back
xp:SetOpt("join", false); assert(Alone()); xp:SetOpt("join", true); assert(Joined())
xp:SetOpt("vertical", true); assert(not b.host and b:GetHeight() == 500); xp:SetOpt("vertical", false); assert(Joined())
top:SetOpt("edge", "BOTTOM"); assert(Alone())
CF.db.layout.points["progress.xp"] = { "BOTTOM", "BOTTOM", 0, 30 }; xp:SetOpt("effects", false)
assert(Joined() and b._points[1][1] == "BOTTOMLEFT" and b._points[1][3] == "TOPLEFT", "at the bottom it's above it")
CF.db.layout.points["progress.xp"] = { "CENTER", "CENTER", 40, 30 }; xp:SetOpt("effects", true); assert(Alone() and b._points[1][4] == 40)
CF.db.layout.points["progress.xp"] = nil; top:SetOpt("edge", "TOP"); assert(Joined())

-- Nothing changes while things are being moved, only after
CF.Layout.Open(); T.run(0.2); assert(Joined())
CF.db.layout.points["ui.topbar"] = { "CENTER", "CENTER", 0, 0 }; CF.Layout.Place("ui.topbar"); assert(Joined())
CF.Layout.Close(); T.run(0.2); assert(Alone())
CF.db.layout.points["ui.topbar"] = nil; CF.Layout.Place("ui.topbar"); assert(Joined())

-- Either one off
top:Set(false); assert(b.host == nil and b:IsShown() and b:GetWidth() == 500 and b._points[1][2] == UIParent)
top:Set(true); assert(Joined())
xp:Set(false); assert(not b:IsShown() and bar.line:IsShown() and Piece():find("40.0%%"))
xp:Set(true); assert(Joined())
-- At the top level there's no line, and nothing in its place
UnitLevel = function() return 60 end; T.fire("PLAYER_LEVEL_UP", 60); T.run(1); assert(not b:IsShown() and bar.line:IsShown())
