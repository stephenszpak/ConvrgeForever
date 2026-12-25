-- before: ConvrgeForeverDB = { modules = { ui = true }, ui = { cvars = { hdr = { HDROutput = "0" } } } }
-- Minimap drawer, moving the game's windows, console settings, HDR and the game menu button.
local CF = CF_NS
local cvars = { HDROutput = "1", HDRFactor = "2.000000", useHDRBrightness = "0", HDRBrightness = "203", useHDRPeakBrightness = "0",
    HDRPeakBrightness = "400", autoLootDefault = "0", secretive = "1", nameplates = "0" }
local defaults = CF.DeepCopy(cvars)
defaults.nameplates = "1"
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) if k ~= "stubborn" then cvars[k] = v end end
C_CVar = { SetCVar = SetCVar, GetCVarInfo = function(k)
    if cvars[k] then return cvars[k], defaults[k], true, false, k == "secretive", k == "nameplates", false end
end }
rawset(Enum, "ConsoleCommandType", { Cvar = 0, Command = 1 })
ConsoleGetAllCommands = function()
    return { { command = "nameplates", help = "Shows plates", commandType = 0 }, { command = "quit", help = "", commandType = 1 },
        { command = "autoLootDefault", help = "Loots by itself", commandType = 0 }, { command = "secretive", help = "", commandType = 0 } }
end
GameMenuFrame = CreateFrame("Frame", "GameMenuFrame", UIParent); GameMenuFrame:Hide()
HideUIPanel = function(f) f:Hide() end

local function Last() return T.printed[#T.printed] or "" end
T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)
T.run(5)
local function F(k) return assert(CF:Feature("ui", k), k) end
local function Combat(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED") end
assert(cvars.HDROutput == "0" and not CF.db.ui.cvars.hdr, "HDR left on by another profile goes back")

---------------------------------------------------------------------------
-- Minimap buttons
---------------------------------------------------------------------------
local kids = {}
local function Kid(kind, name, size)
    local b = CreateFrame(kind, name, Minimap)
    b:SetSize(size, size)
    b:SetPoint("CENTER", Minimap, "CENTER", 30, 40)
    kids[#kids + 1] = b
    return b
end
Minimap.GetChildren = function() return unpack(kids) end
issecurevariable = function(_, name) return name == "GameTimeFrame" end
local one, two = Kid("Button", "SomeAddonMinimapButton", 31), Kid("Button", "OtherAddonIcon", 31)
local pin, clock, big = Kid("Button", "SomeAddonPin12", 20), Kid("Button", "GameTimeFrame", 31), Kid("Button", "SomeAddonPanel", 200)
local start = function() end
one:SetScript("OnDragStart", start)
one:SetFrameLevel(8)
kids[#kids + 1] = ConvrgeForeverMinimapButton

local d = F("minimapButtons")
d:Set(true)
assert(one:GetParent() == ConvrgeForeverDrawer and two:GetParent() == ConvrgeForeverDrawer and not one:GetScript("OnDragStart"))
for _, b in ipairs({ pin, clock, big, ConvrgeForeverMinimapButton }) do assert(b:GetParent() == Minimap, b:GetName() .. " was taken") end
assert(ConvrgeForeverDrawerButton:IsShown() and not ConvrgeForeverDrawer:IsShown())
ConvrgeForeverDrawerButton:Click(); assert(ConvrgeForeverDrawer:IsShown())
T.run(5); assert(not ConvrgeForeverDrawer:IsShown(), "closes by itself")
-- Its addon moves it meanwhile: it stays, and goes back to the new place.
one:SetPoint("CENTER", Minimap, "CENTER", -50, 0)
assert(one:GetNumPoints() == 1 and select(2, one:GetPoint(1)) == ConvrgeForeverDrawer)
d:SetOpt("own", true); assert(ConvrgeForeverMinimapButton:GetParent() == ConvrgeForeverDrawer)
d:SetOpt("own", false); assert(ConvrgeForeverMinimapButton:GetParent() == Minimap)
local late = Kid("Button", "LateAddonButton", 31)
T.fire("ADDON_LOADED", "Late"); T.run(2); assert(late:GetParent() == ConvrgeForeverDrawer)
for _, side in ipairs({ "RIGHT", "UP", "DOWN" }) do d:SetOpt("side", side) end
d:Set(false)
assert(one:GetParent() == Minimap and one:GetScript("OnDragStart") == start and one:GetFrameLevel() == 8)
assert(select(4, one:GetPoint(1)) == -50 and one:GetNumPoints() == 1)
assert(select(4, two:GetPoint(1)) == 30 and select(5, two:GetPoint(1)) == 40)
assert(not ConvrgeForeverDrawerButton:IsShown())
T.addons = { EllesmereUIMinimap = true }
d:Set(true); assert(one:GetParent() == Minimap and Last():find("EllesmereUI"), "EllesmereUI has them")
d:Set(false); T.addons = nil

---------------------------------------------------------------------------
-- Moving windows
---------------------------------------------------------------------------
local function GameWindow(name)
    local w = CreateFrame("Frame", name, UIParent)
    w.BorderFrame, w.TitleContainer, w.Header = false, false, false
    w:SetSize(400, 500)
    w:Hide()
    return w
end
local function OpenIt(w)       -- as the game does: show, then place
    w:Hide(); w:Show()
    w:ClearAllPoints(); w:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16 / w:GetScale(), -116 / w:GetScale())
end
local function At(w) local _, _, _, x, y = w:GetPoint(1); return x * w:GetScale(), y * w:GetScale() end
local mail = GameWindow("MailFrame")
OpenIt(mail)
local before = #T.frames
local m = F("moveWindows")
m:Set(true)
local handle
for i = before + 1, #T.frames do if T.frames[i]:GetParent() == mail then handle = T.frames[i] end end
assert(handle and handle:IsShown())
local function Drag(dx, dy)
    T.x, T.y = 100, 900
    handle:GetScript("OnMouseDown")(handle, "LeftButton")
    T.run(0.25)
    T.x, T.y = 100 + dx, 900 + dy
    T.run(0.25)
    handle:GetScript("OnMouseUp")(handle, "LeftButton")
end
Drag(0, 0); assert(not next(CF.db.ui.windows or {}), "a click isn't a move")
Drag(200, -50)
local x, y = At(mail); assert(x == 216 and y == -166, x .. "," .. y)
OpenIt(mail); x, y = At(mail); assert(x == 216 and y == -166, "opens where it was left")
-- Resizing needs Ctrl, keeps the corner, and stays through the game's placing.
handle:GetScript("OnMouseWheel")(handle, 1); assert(mail:GetScale() == 1)
T.ctrl = true; handle:GetScript("OnMouseWheel")(handle, 4); T.ctrl = false
assert(mail:GetScale() == 1.2); OpenIt(mail)
x, y = At(mail); assert(math.abs(x - 216) < 1 and math.abs(y + 166) < 1 and mail:GetScale() == 1.2, x .. "," .. y)
-- Combat: hands off, and placed when it's over.
Combat(true)
OpenIt(mail); x = At(mail); assert(math.abs(x - 16) < 0.01, "not moved in combat")
Drag(300, 0); assert(CF.db.ui.windows.MailFrame.x == 216)
Combat(false); x = At(mail); assert(math.abs(x - 216) < 1)
-- Off: the game's place and size. On again: ours.
m:Set(false); x, y = At(mail)
assert(mail:GetScale() == 1 and math.abs(x - 16) < 0.01 and math.abs(y + 116) < 0.01 and not handle:IsShown(), x .. "," .. y)
OpenIt(mail); assert(At(mail) == 16)
m:Set(true); assert(mail:GetScale() == 1.2 and math.abs(At(mail) - 216) < 1)
-- Reset one
handle:GetScript("OnMouseUp")(handle, "RightButton"); assert(CF.db.ui.windows.MailFrame, "needs Ctrl")
T.ctrl = true; handle:GetScript("OnMouseUp")(handle, "RightButton"); T.ctrl = false
assert(not CF.db.ui.windows.MailFrame and mail:GetScale() == 1 and math.abs(At(mail) - 16) < 0.01)
-- One loaded later, and a bag: known by its bag, and the game sets its scale each time.
local trainer, bag = GameWindow("ClassTrainerFrame"), GameWindow("ContainerFrame2")
bag.GetBagID = function() return 3 end
CF.db.ui.windows.ClassTrainerFrame, CF.db.ui.windows.Bag3 = { x = 500, y = -20 }, { x = 700, y = -30, scale = 1.5 }
T.fire("ADDON_LOADED", "Blizzard_TrainerUI")
OpenIt(trainer); assert(At(trainer) == 500)
bag:SetScale(0.8); OpenIt(bag)
assert(bag:GetScale() == 1.5 and math.abs(At(bag) - 700) < 0.01)
-- All back
local options, all = m.options, nil
for _, o in ipairs(options) do if o.kind == "button" then all = o end end
all.click(m); T.popups[#T.popups].data()
assert(not CF.db.ui.windows and At(trainer) == 16 and bag:GetScale() == 0.8)
-- EllesmereUI's own mover
T.addons, EllesmereUIDB = { EllesmereUIQoL = true }, { shifterEnabled = true }
m:Set(false); m:Set(true); assert(Last():find("Shifter") and not handle:IsShown())
Drag(50, 50); assert(not next(CF.db.ui.windows or {}))
T.addons, EllesmereUIDB = nil, nil

---------------------------------------------------------------------------
-- Console settings
---------------------------------------------------------------------------
local c = F("cvars")
c.options[1].click(c); assert(not ConvrgeForeverCVars, "not while it's off")
c:Set(true); c.options[1].click(c)
local w = ConvrgeForeverCVars
local function Rows() local t = {}; for i, r in ipairs(w.list.data) do t[i] = r.cols[1] end return table.concat(t, ",") end
assert(Rows() == "autoLootDefault,nameplates,secretive", Rows())
w.search:SetText("loots self"); assert(Rows() == "autoLootDefault", "names and descriptions")
w.search:SetText("")
w.show = "changed"; w:Hide(); w:Show(); assert(Rows() == "nameplates", Rows()); w.show = "all"; w:Hide(); w:Show()
w.list.data[2].onClick(); w.pin:Click(); assert(Rows() == "* nameplates,autoLootDefault,secretive", Rows())
w.value:SetText("5"); w.set:Click()
assert(cvars.nameplates == "5" and Last():find("nameplates: 0 is now 5"), Last())
assert(CF.db.ui.cvarBefore.nameplates == "0")
w.default:Click(); assert(cvars.nameplates == "1")
w.undo:Click(); assert(cvars.nameplates == "0" and CF.db.ui.cvarBefore.nameplates == nil)
T.combat = true; w.default:Click(); T.combat = false
assert(cvars.nameplates == "0" and Last():find("combat"), "a protected one, in combat")
w.list.data[3].onClick(); w.value:SetText("0"); w.set:Click(); assert(cvars.secretive == "1")
c:Set(false); assert(not w:IsShown())

---------------------------------------------------------------------------
-- HDR
---------------------------------------------------------------------------
local h = F("hdr")
h:Set(true); assert(cvars.HDROutput == "1" and cvars.HDRFactor == "2.000000" and cvars.useHDRBrightness == "0")
h:SetOpt("factor", 300); h:SetOpt("ownBrightness", true); h:SetOpt("brightness", 250)
assert(cvars.HDRFactor == "3.00" and cvars.useHDRBrightness == "1" and cvars.HDRBrightness == "250")
h:SetOpt("ownBrightness", false); assert(cvars.useHDRBrightness == "0" and cvars.HDRBrightness == "203")
h.options[#h.options].click(h); assert(Last():find("HDR is on. Highlights 300%%"), Last())
Combat(true); h:Set(false); assert(cvars.HDROutput == "1"); Combat(false)
assert(cvars.HDROutput == "0" and cvars.HDRFactor == "2.000000" and not CF.db.ui.cvars.hdr)

---------------------------------------------------------------------------
-- Game menu
---------------------------------------------------------------------------
local g = F("gameMenu")
g:Set(true)
local b = ConvrgeForeverMenuButton
assert(not b:IsShown() and b:GetParent() == UIParent)
GameMenuFrame:Show(); assert(b:IsShown())
T.combat = true; b:Click(); T.combat = false; assert(GameMenuFrame:IsShown())
b:Click(); assert(not GameMenuFrame:IsShown() and not b:IsShown() and ConvrgeForeverFrame:IsShown())
g:Set(false); GameMenuFrame:Show(); assert(not b:IsShown())

-- Everything on, hidden values and all.
for _, k in ipairs({ "minimapButtons", "moveWindows", "cvars", "hdr", "gameMenu" }) do
    F(k):Set(true)
    for e in pairs(F(k).events or {}) do T.fire(e, SECRET, SECRET) end
end
T.run(3)
CF.Open("ui", "windows"); T.run(1)
