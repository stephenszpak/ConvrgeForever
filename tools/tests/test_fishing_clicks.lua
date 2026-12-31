-- before: ConvrgeForeverDB = { modules = { fishing = true }, fishing = { interactSaved = { SoftTargetInteract = { was = "1", set = 3 } } } }; CV = { SoftTargetInteract = "3", SoftTargetInteractRange = "10", SoftTargetInteractArc = "2" }; function GetCVar(k) return CV[k] end; function SetCVar(k, v) CV[k] = tostring(v) end
-- Double right-click to cast leaves every other click alone, and one key casts and catches.
local CF = CF_NS
local M = CF.modules.fishing
T.fire("PLAYER_LOGIN")
assert(CV.SoftTargetInteract == "1" and M.db.interactSaved == nil, "left over from last time")
assert(M.db.catchKey == true)

function GetInventoryItemID(_, s) return s == 16 and 6256 or nil end
C_Item.GetItemInfoInstant = function(id) return id, "", "", "INVTYPE_2HWEAPON", 1, 1, 1 end

-- What's bound to what, and what the mouse is doing.
local bound, held, looking = {}, false, false
function SetOverrideBindingClick(o, _, key, name) bound[key] = { o, name } end
function SetOverrideBinding(o, _, key, action) bound[key] = { o, action } end
function ClearOverrideBindings(o) for k, b in pairs(bound) do if b[1] == o then bound[k] = nil end end end
function IsMouseButtonDown(b) return b == "RightButton" and held end
function IsMouselooking() return looking end
function MouselookStart() looking = true end
function MouselookStop() looking = false end
local speed = 0
function GetUnitSpeed() return speed end

-- A click as the secure template does it: ours acts on the release (useOnKeyDown is false).
local casts, btn = 0, ConvrgeFishClickButton
assert(btn:GetAttribute("useOnKeyDown") == false)
local function Click(down)
    btn:GetScript("PreClick")(btn, "RightButton", down)
    if not down and (btn:GetAttribute("macrotext") or ""):find("^/cast") then casts = casts + 1 end
    btn:GetScript("PostClick")(btn, "RightButton", down)
end
-- late: the game had begun turning before the button became ours, so only the release comes.
local mine, late
local function Down()
    held = true
    WorldFrame:GetScript("OnMouseDown")(WorldFrame, "RightButton")
    mine = bound.BUTTON2 ~= nil
    if mine and not late then Click(true) else looking = true end
end
local function Up()
    held = false
    WorldFrame:GetScript("OnMouseUp")(WorldFrame, "RightButton")
    if mine and (not late or bound.BUTTON2) then Click(false) else looking = false end
end
local function Tap() Down(); T.run(0.05, 0.05); Up() end
local function Free() return bound.BUTTON2 == nil and not looking end

for _, way in ipairs({ false, true }) do
    late, casts = way, 0
    Tap(); assert(Free(), "one click leaves the button alone"); T.run(0.1, 0.05)
    Tap(); assert(casts == 1 and Free(), "two cast once")
    T.run(0.1, 0.05); Tap(); assert(casts == 1, "a third is a first again")
    T.run(1, 0.05)
    Tap(); T.run(0.7, 0.05); Tap(); assert(casts == 1, "too slow"); T.run(1, 0.05)
    Tap(); T.run(0.1, 0.05); Down(); T.run(0.5, 0.05)
    assert(looking and bound.BUTTON2 == nil, "held, it turns the camera")
    Up(); T.run(0.1, 0.05); assert(casts == 1 and Free(), "and lets go without casting"); T.run(1, 0.05)
    Down(); T.run(0.4, 0.05); Up(); Tap(); assert(casts == 1, "a turn isn't a click"); T.run(1, 0.05)
    Tap(); T.x = 300; T.run(0.1, 0.05); Tap(); assert(casts == 1, "somewhere else"); T.x = 0; T.run(1, 0.05)
    speed = 7; Tap(); T.run(0.1, 0.05); Tap(); assert(casts == 1, "running"); speed = 0; T.run(1, 0.05)
    Tap(); T.run(0.1, 0.05); Down(); T.fire("PLAYER_REGEN_DISABLED"); assert(bound.BUTTON2 == nil, "a fight begins")
    T.combat = true; Up(); looking = false; T.run(1, 0.05); T.combat = false; assert(casts == 1)
end
late = false

-- One key
local KEY = "CLICK ConvrgeFishCastButton:LeftButton"
local function Cast() T.fire("UNIT_SPELLCAST_CHANNEL_START", "player", nil, 7620) end
local function Reel() T.fire("UNIT_SPELLCAST_CHANNEL_STOP", "player", nil, 7620) end
Cast(); assert(next(bound) == nil and CV.SoftTargetInteract == "1", "no key set: nothing to do"); Reel(); T.run(1)
function GetBindingKey(a) if a == KEY then return "F", "BUTTON4" end end
T.fire("UNIT_SPELLCAST_CHANNEL_START", "party1", nil, 7620); assert(not bound.F)
Cast()
assert(bound.F[2] == "INTERACTTARGET" and bound.BUTTON4[2] == "INTERACTTARGET")
assert(CV.SoftTargetInteract == "3" and CV.SoftTargetInteractRange == "30")
casts = 0; GameTooltip:Show(); Tap(); T.run(0.1, 0.05); Tap(); assert(casts == 0, "the bobber, clicked twice"); GameTooltip:Hide(); T.run(0.6, 0.05)
Reel(); assert(bound.F, "the press that caught it doesn't cast"); T.run(1, 0.05)
assert(not bound.F and CV.SoftTargetInteract == "1" and CV.SoftTargetInteractRange == "10" and M.db.interactSaved == nil)
Cast(); Reel(); Cast(); T.run(1, 0.05); assert(bound.F, "cast again at once"); 
T.fire("PLAYER_REGEN_DISABLED"); assert(not bound.F and CV.SoftTargetInteract == "1", "a fight begins")
T.combat = true; Reel(); Cast(); Reel(); T.run(1); assert(not bound.F); T.combat = false
M.db.catchKey = false; Cast(); assert(not bound.F); Reel(); T.run(1); M.db.catchKey = true
CF.Open("fishing", "settings")

-- Lures are read from the game's new call: no old one needed.
GetWeaponEnchantInfo = nil
Enum.WeaponSlot = { MainHand = 0 }
C_Item.GetWeaponEnchantInfo = function() return { { hasEnchant = true, timeLeft = 5000 } } end
local on, ms = M.LureActive(); assert(on and ms == 5000)
C_Item.GetWeaponEnchantInfo = function() return {} end
assert(not M.LureActive())
