-- before: T.class = "DRUID"; ConvrgeForeverDB = { modules = { class = true } }
-- Druid: the mana bar in forms, powershifting, the five second rule on that bar, and stealth.
local CF = CF_NS
local form, stealthed, resting, grouped = nil, false, false, false
GetShapeshiftFormID = function() return form end
IsStealthed = function() return stealthed end
IsResting = function() return resting end
IsInGroup = function() return grouped end
C_SpellBook = { IsSpellKnown = function(id) return id == 768 or id == 5487 or id == 5215 end }
local MANA = Enum.PowerType.Mana
C_Spell.GetSpellPowerCost = function(id) return id == 768 and { { type = MANA, cost = 300 } } or id == 5487 and { { type = MANA, cost = 400 } } or nil end
C_Spell.GetSpellCooldown = function() return { startTime = T.now, duration = 10 } end
C_CurveUtil = { CreateCurve = function()
    local c = { points = {} }
    function c:SetType() end
    function c:AddPoint(x, y) self.points[#self.points + 1] = { x, y } end
    return c
end }
CurveConstants = { ScaleTo100 = { hundred = true } }
local asked = {}
UnitPowerPercent = function(_, _, _, curve) asked[curve] = true; return SECRET end
C_StringUtil = { TruncateWhenZero = function(v) return v end, WrapString = function(v) return v end }
local cur, top = 1000, 1500
UnitPower = function() return cur end
UnitPowerMax = function() return top end

T.fire("PLAYER_LOGIN"); T.run(1)
local f, shift, five, stealth = CF:Feature("class", "druidMana"), CF:Feature("class", "powershift"), CF:Feature("class", "fiveSeconds"),
    CF:Feature("class", "stealth")
assert(f and shift and five and stealth and not CF:Feature("class", "petTracker") and not CF.Class.druidBar)
shift:Set(true)
f:Set(true)
local bar = CF.Class.druidBar
bar.value.SetFormattedText = function(s, fmt, ...) s.args = { fmt, ... }; if ... ~= SECRET and select(2, ...) ~= SECRET then s:SetText(fmt:format(...)) end end
bar.label.SetFormattedText, bar.short.SetFormattedText = bar.value.SetFormattedText, bar.value.SetFormattedText
local function To(id) form = id; T.fire("UPDATE_SHAPESHIFT_FORM") end
assert(not bar:IsShown(), "the main bar shows mana out of a form")
To(1); assert(bar:IsShown() and bar.value:GetText() == "1000" and bar.sb._max == 1500 and bar.sb:GetValue() == 1000)
assert(bar.label:GetText() == "Shifts: 3" and bar.mark:GetValue() == 300 and bar.short:GetText() == "")
cur = 250; T.fire("UNIT_POWER_UPDATE", "player", "ENERGY"); assert(bar.value:GetText() == "1000")
T.fire("UNIT_POWER_UPDATE", "player", "MANA"); assert(bar.label:GetText() == "Shifts: 0" and bar.short:GetText() == "-50")
To(8); assert(bar:IsShown() and not bar.mark:IsShown(), "that form's cost isn't known")
To(5); assert(bar.mark:GetValue() == 400)
To(3); assert(not bar:IsShown()); f:SetOpt("travel", true); assert(bar:IsShown())
f:SetOpt("caster", true); To(nil); assert(bar:IsShown() and bar.mark:GetValue() == 300); f:SetOpt("caster", false)

-- Texts
To(1); cur = 1200
for k, v in pairs({ none = "", max = "1200 / 1500", percent = "80%", both = "1200  80%", missing = "-300" }) do
    f:SetOpt("format", k); assert(bar.value:GetText() == v, k .. ": " .. tostring(bar.value:GetText()))
end

-- Hidden mana: handed on, never looked at.
cur, top = SECRET, SECRET
f:SetOpt("format", "both"); T.fire("UNIT_POWER_UPDATE", "player", "MANA")
assert(bar.sb._max == SECRET and bar.sb._value == SECRET and bar.value.args[3] == SECRET and asked[CurveConstants.ScaleTo100])
assert(bar.label.args[2] == SECRET and bar.short._text == SECRET and bar.mark._max == SECRET)
local steps, line
for c in pairs(asked) do if c.points then if #c.points == 6 then steps = c.points else line = c.points end end end
assert(steps[2][1] == 300 / 1500 and steps[2][2] == 1 and steps[6][2] == 5, "by the maximum last seen")
assert(line[1][2] == 300 and line[2][1] == 0.2 and line[2][2] == 0)
for _, k in ipairs({ "none", "value", "max", "percent" }) do f:SetOpt("format", k) end
cur, top = 1000, 1500

f:SetOpt("combat", true); assert(not bar:IsShown())
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(bar:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not bar:IsShown()); f:SetOpt("combat", false)

-- The five second rule goes with the bar, and back to its own without it.
five:Set(true)
local own, draw = CF.Class.fiveSeconds.own, CF.Class.fiveSeconds.draw
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 768); T.run(1)
assert(draw:GetParent() == bar.sb and draw:IsShown() and not own:IsShown() and draw.line:GetValue() == 4)
f:Set(false); assert(not bar:IsShown() and draw:GetParent() == own and own:IsShown())
T.run(1); assert(draw.line:GetValue() == 3)
f:Set(true); assert(not own:IsShown() and draw:IsVisible())
T.run(6); shift:Set(false); assert(bar.label:GetText() == "" and not bar.mark:IsShown())

-- Stealth
stealth:Set(true)
local n = stealth.notice
assert(n:IsShown() and n.text:GetText() == "Not stealthed")
To(nil); assert(not n:IsShown(), "only as a cat"); stealth:SetOpt("cat", false); assert(n:IsShown())
stealthed = true; T.fire("UPDATE_STEALTH"); assert(not n:IsShown())
stealth:SetOpt("stealthed", true); assert(n:IsShown() and n.text:GetText() == "Stealthed")
stealthed = false; T.fire("PLAYER_REGEN_DISABLED"); assert(not n:IsShown())
T.fire("PLAYER_REGEN_ENABLED"); assert(n:IsShown())
stealth:SetOpt("group", true); assert(not n:IsShown()); grouped = true; T.fire("GROUP_ROSTER_UPDATE"); assert(n:IsShown())
resting = true; T.fire("PLAYER_UPDATE_RESTING"); assert(not n:IsShown()); resting = false; T.fire("PLAYER_UPDATE_RESTING")
stealthed = SECRET; T.fire("UPDATE_STEALTH"); assert(not n:IsShown(), "unknown: say nothing"); stealthed = false

CF.Layout.Open(); T.run(0.2); CF.Layout.Close()
CF.Open("class", "druid"); CF.Open("class", "shared")
for _, x in ipairs({ f, five, stealth }) do x:Set(false) end
assert(not bar:IsShown() and not n:IsShown() and not own:IsShown())

-- EllesmereUI's own versions, and choosing between them and ours.
local O, applied = CF.Overlaps, 0
EllesmereUI = {}
T.addons = { EllesmereUIResourceBars = true, EllesmereUIAuraBuffReminders = true }
_ERB_AceDB = { profile = { primary = { foreverDruidMana = { enabled = true }, manaRegenSpark = true } } }
_EABR_AceDB = { profile = { forever = { treasure = true } } }
_ERB_Apply = function() applied = applied + 1 end
_EABR_RequestRefresh = _ERB_Apply
for _, k in ipairs({ "druidMana", "fiveSeconds", "tracking" }) do
    local e = O.For("class", k)
    CF:Feature("class", k):Set(true)
    assert(O.State(e) == "both" and O.UseOurs(e) and O.State(e) == "ours", k)
end
assert(applied == 3)
EllesmereUI = nil
