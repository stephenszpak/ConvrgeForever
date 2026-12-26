-- before: ConvrgeForeverDB = { modules = { hud = true } }
-- Low health, which only the game knows, and campfires.
local CF = CF_NS
local M = CF.modules.hud
local bags, buffs, dead = {}, {}, false
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemInfo = function(b, s) local id = b == 0 and bags[s]; return id and { itemID = id, stackCount = 1 } end
C_Item.GetItemCount = function(id) for _, i in ipairs(bags) do if i == id then return 1 end end return 0 end
C_UnitAuras.GetPlayerAuraBySpellID = function(id) assert(not T.combat, "auras read in a fight"); return buffs[id] end
function UnitIsDeadOrGhost() return dead end
function UnitHealth() return SECRET end
local curves = {}
C_CurveUtil = { CreateCurve = function()
    local c = { SetType = function() end, ClearPoints = function(s) s.p = {} end, AddPoint = function(s, x, y) s.p[#s.p + 1] = { x, y } end }
    curves[#curves + 1] = c
    return c
end }
local VALUE = {}        -- stands for what the game answers: a marker per curve
function UnitHealthPercent(_, _, curve) VALUE[curve] = VALUE[curve] or {}; return VALUE[curve] end
local driver = {}
function RegisterStateDriver(f, _, v) assert(not T.combat); driver[f] = v end
function UnregisterStateDriver(f) assert(not T.combat); driver[f] = nil end
LowHealthFrame = CreateFrame("Frame"); LowHealthFrame:Hide()
local panel
function GetUIPanel() return panel end

T.fire("PLAYER_LOGIN"); T.run(1)
local f = CF:Feature("hud", "lowHealth")
T.combat = true; f:Set(true); assert(f.active and not ConvrgeForeverLowHealth, "made after the fight")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
local bar = ConvrgeForeverLowHealth
local stone, potion = ConvrgeForeverLowHealthstone, ConvrgeForeverLowHealthhealth
assert(not bar:IsShown() and not stone:IsShown(), "nothing in the bags")
bags = { 929, 13446, 19013, 14530 }
T.fire("BAG_UPDATE_DELAYED"); T.run(1)
assert(stone:GetAttribute("item") == "item:19013" and potion:GetAttribute("item") == "item:13446" and potion:IsShown())
assert(not ConvrgeForeverLowHealthbandage:IsShown() and driver[bar] == "[combat] show; hide")
-- The game's answer goes straight to the alpha.
local text, buttons = curves[1], curves[2]
assert(text.p[1][2] == 1 and text.p[2][1] == 0.35 and text.p[2][2] == 0 and buttons.p[2][2] == 0.3)
assert(bar:GetAlpha() == VALUE[buttons])
f:SetOpt("below", 50); assert(text.p[2][1] == 0.5)
dead = true; T.fire("PLAYER_DEAD"); assert(bar:GetAlpha() == 0); dead = false; T.fire("PLAYER_ALIVE")
-- Nothing secure moves in a fight.
T.combat = true; bags = { 929 }; T.fire("BAG_UPDATE_DELAYED"); T.fire("UNIT_HEALTH", "player"); T.run(1)
assert(potion:GetAttribute("item") == "item:13446" and potion.icon.count:GetText() == "0")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(potion:GetAttribute("item") == "item:929" and not stone:IsShown())
f:SetOpt("out", true); assert(stone:IsShown() and not stone:GetAttribute("item"))
local mouse
potion.EnableMouse = function(_, v) mouse = v end
f:SetOpt("idle", "KEY"); assert(mouse == false and buttons.p[2][2] == 0, "no clicks on what can't be seen")
-- The sound follows the game's own flash, and nothing else.
T.sound = nil
LowHealthFrame:Show(); assert(not T.sound); LowHealthFrame:Hide()
f:SetOpt("sound", true); panel = {}; LowHealthFrame:Show(); assert(not T.sound, "the full screen map's"); LowHealthFrame:Hide()
panel = nil; LowHealthFrame:Show(); assert(T.sound); LowHealthFrame:Hide()
T.run(10); f:Set(false); T.sound = nil; LowHealthFrame:Show()
assert(not T.sound and not bar:IsShown() and not driver[bar] and not potion:GetAttribute("item"))

-- Campfire
f = CF:Feature("hud", "campfire")
local n = #T.frames
T.combat = true; f:Set(true); T.run(1)
local fire
for i = n + 1, #T.frames do if T.frames[i].small then fire = T.frames[i] end end
assert(not fire:IsShown(), "not known yet, so nothing's said")
T.combat = false; T.run(2); assert(not fire:IsShown(), "no benefits and no fire: no nagging")
local function Buff(id, left, more) buffs[id] = left and { expirationTime = T.now + left, auraInstanceID = 5, applications = more or 0 } or nil; T.fire("UNIT_AURA", "player") end
Buff(1283391, 0); T.run(1)
assert(fire:IsShown() and fire.text:GetText() == "Sit by the fire" and fire.glow:IsShown())
local sat
C_ChatInfo.PerformEmote = function(e) sat = e end
fire:Click(); assert(sat == "SIT")
Buff(1229739, 60); T.run(1); assert(fire.text:GetText() == "Sit 0:59")
Buff(1229739); Buff(1229741, 3600); buffs[1230587] = {}; T.run(1)
assert(not fire:IsShown(), "an hour to go")
f:SetOpt("show", "ALWAYS"); assert(fire:IsShown() and fire.small[1]:IsShown() and not fire.small[2]:IsShown())
f:SetOpt("show", "LOW"); assert(not fire:IsShown())
-- From the tooltip when the bonuses' own buffs aren't to be had
buffs[1230587] = nil
C_Spell.GetSpellName = function(id) return id == 1307229 and "Camp Chair" or id == 1307234 and "Enchanted Lute" or "x" .. id end
C_TooltipInfo.GetUnitBuffByAuraInstanceID = function() return { lines = { { leftText = SECRET }, { leftText = "Gained:\n\nCamp Chair: 2%." } } } end
f:SetOpt("show", "ALWAYS"); T.fire("UNIT_AURA", "player"); T.run(1)
assert(fire.small[1]:IsShown() and not fire.small[2]:IsShown())
f:SetOpt("show", "LOW")
-- Your own fire, and time running on in a fight
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 1307227)
assert(M.char.campfire and fire:IsShown() and fire.text:GetText():find("Your fire 1[45]:"))
Buff(1283391); T.run(1); assert(not fire:IsShown(), "too far from it")
T.combat = true; T.run(3000, 5); assert(fire:IsShown() and fire.icon.count:GetText() ~= ""); T.combat = false
IsInInstance = function() return true, "party" end
f:SetOpt("dungeons", false); assert(not fire:IsShown()); f:SetOpt("dungeons", true)
IsInInstance = function() return false, "none" end

-- The sleeping bag
UnitLevel = function() return 30 end
f:SetOpt("bag", true); T.run(1)
assert(not driver[ConvrgeForeverSleepingBag], "not in the bags")
bags = { 211527 }; T.run(1); assert(driver[ConvrgeForeverSleepingBag] == "[combat] hide; show")
Buff(429959, 7200, 3); T.run(1); assert(not driver[ConvrgeForeverSleepingBag])
Buff(429959, 7200, 2); T.run(1); assert(driver[ConvrgeForeverSleepingBag])
f:Set(false); assert(not fire:IsShown() and not driver[ConvrgeForeverSleepingBag] and not ConvrgeForeverSleepingBag:IsShown())

-- Camp nearby
f = CF:Feature("hud", "campNearby"); f:Set(true)
Buff(1229741); T.run(2); assert(#CF.Alerts.Up() == 0)
Buff(1283391, 0); T.run(1); assert(#CF.Alerts.Up() == 1)
T.run(10); assert(#CF.Alerts.Up() == 0)
Buff(1283391); T.run(1); Buff(1283391, 0); T.run(1); assert(#CF.Alerts.Up() == 0, "said a moment ago")
Buff(1283391); T.run(90); Buff(1229741, 3600); Buff(1283391, 0); T.run(1); assert(#CF.Alerts.Up() == 0, "nothing to renew")
f:Set(false)
