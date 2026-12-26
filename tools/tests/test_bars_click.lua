-- before: ConvrgeForeverDB = { modules = { bars = true } }
-- The click casting button: by the windows or in its own place, never in combat; and what's bound.
local CF = CF_NS
local B = CF.Bars
Enum.ClickBindingType = { None = 0, Spell = 1, Macro = 2, Interaction = 3, PetAction = 4 }
Enum.ClickBindingInteraction = { Target = 1, OpenContextMenu = 2 }
local f = CF:Feature("bars", "clickCast")
T.fire("PLAYER_LOGIN")
assert(B.ClickBindings() == nil)
f:Set(true); assert(not ConvrgeForeverClickCast, "no click casting on this client"); f:Set(false)

C_ClickBindings = { GetProfileInfo = function() return {
    { type = 1, actionID = 7, button = "LeftButton", modifiers = 1 },
    { type = 2, actionID = 1, button = "Button4", modifiers = 0 },
    { type = 3, actionID = 2, button = "RightButton", modifiers = 0 },
} end }
GetStringFromModifiers = function(m) return m == 1 and "Shift" or "" end
T.macros.account = { { "Nap", 1, "/sit" } }
SLASH_CLICKCASTING1 = "/clickcast"
local list = B.ClickBindings()
assert(list[1].button == "Shift + Left click" and list[1].what == "Spell 7")
assert(list[2].button == "Mouse button 4" and list[2].what == "Nap" and list[3].what == "Open the menu")
f.options[2].click(f)
assert(#ConvrgeForeverGearClickCast.list.data == 3)

f:Set(true)
local b = ConvrgeForeverClickCast
assert(b and not b:IsShown() and b:GetAttribute("macrotext") == "/clickcast")
-- The macro window loads when it's first opened
MacroFrame = CreateFrame("Frame", "MacroFrame", UIParent)
MacroFrame:SetSize(300, 400); MacroFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 100, 200)
MacroFrame:Hide()
T.fire("ADDON_LOADED", "Blizzard_MacroUI")
MacroFrame:Show(); assert(b:IsShown())
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true
assert(not b:IsShown())
MacroFrame:Hide(); MacroFrame:Show(); T.run(1); assert(not b:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(b:IsShown())
MacroFrame:Hide(); assert(not b:IsShown())
f:SetOpt("where", "own"); assert(b:IsShown())
f:Set(false); assert(not b:IsShown())
MacroFrame:Show(); assert(not b:IsShown())
