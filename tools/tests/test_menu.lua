-- before: ConvrgeForeverDB = { modules = {} }
-- The button on the Escape menu: under Options, the rest makes room, once each time the menu is laid out.
local CF = CF_NS
GAMEMENU_OPTIONS = "Options"
local menu = CreateFrame("Frame", "GameMenuFrame", UIParent); menu:Hide(); menu:SetPoint("CENTER"); menu:SetWidth(256)
local list = {}
for i, t in ipairs({ "Options", "Shop", "AddOns", "Log Out" }) do
    local b = CreateFrame("Button", nil, menu); b:SetSize(200, 36); b:SetText(t); list[i] = b
end
menu.buttonPool = { EnumerateActive = function() local i = 0; return function() i = i + 1; return list[i] end end }
function menu:Layout()
    self:SetHeight(48 + 36 * 4 + 34)
    for i, b in ipairs(list) do b:ClearAllPoints(); b:SetPoint("TOPLEFT", 28, -48 - 36 * (i - 1)) end
end
menu:SetScript("OnShow", function(self) self:Layout() end)
HideUIPanel = function(f) f:Hide() end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local ours = ConvrgeForeverMenuButton
local function Y(b) return select(5, b:GetPoint(1)) end
for _ = 1, 3 do             -- however often it's opened or laid out again
    menu:Show(); menu:Layout()
    assert(ours:IsShown() and select(2, ours:GetPoint(1)) == list[1])
    assert(Y(list[1]) == -48 and Y(list[2]) == -48 - 72 and Y(list[4]) == -48 - 144, Y(list[2]))
    assert(menu:GetHeight() == 48 + 36 * 5 + 34)
    menu:Hide()
end
-- A click: never in combat
menu:Show(); T.combat = true; ours:Click(); T.combat = false; assert(menu:IsShown())
ours:Click(); assert(not menu:IsShown() and ConvrgeForeverFrame:IsShown())
-- Switched off, everything is where the game puts it
CF.db.general.menuButton.hide = true; menu:Show(); CF.UpdateMenuButton()
assert(not ours:IsShown() and Y(list[2]) == -84 and menu:GetHeight() == 226)
CF.db.general.menuButton.hide = false; CF.UpdateMenuButton(); assert(ours:IsShown() and Y(list[2]) == -120)
-- A menu we don't know: below it
GAMEMENU_OPTIONS = nil; menu:Layout(); assert(select(2, ours:GetPoint(1)) == menu)
