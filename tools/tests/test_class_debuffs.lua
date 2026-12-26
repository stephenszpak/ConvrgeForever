-- before: ConvrgeForeverDB = { modules = { class = true } }; function UnitClass(u) local c = T.units and T.units[u] or "MAGE"; return c, c, 1 end
-- Raid debuffs: which icons a group gets, what they show, and what happens while auras are hidden.
local CF = CF_NS
local f = CF:Feature("class", "raidDebuffs")
T.units = { player = "MAGE", party1 = "WARRIOR", party2 = "WARLOCK" }
function IsInGroup() return T.grouped end
function UnitExists(u) return T.units[u] ~= nil or u == "target" and T.target or false end
function UnitCanAttack() return T.hostile ~= false end
function UnitClassification() return T.kind or "worldboss" end
C_SpellBook = { IsSpellKnown = function(id) return id == 11095 end }
C_Spell.GetSpellTexture = function(id) return id end
C_Secrets = { ShouldAurasBeSecret = function() return T.hidden or false end }
local auras = {}
C_UnitAuras.GetAuraDataByIndex = function(unit, i, filter) assert(unit == "target" and filter == "HARMFUL"); return auras[i] end
local function A(id, left, stacks, mine)
    return { spellId = id, icon = id, applications = stacks or 0, duration = 30, expirationTime = left and T.now + left or 0, isFromPlayerOrPlayerPet = mine }
end

-- The client's own aura frames
local real, containers = CreateFrame, {}
function CreateFrame(kind, name, parent, template)
    local c = real(kind, name, parent)
    if kind ~= "AuraContainer" then return c end
    if T.noContainer then error("unknown frame type") end
    assert(template == "CustomAuraContainerTemplate" and not T.combat)
    containers[#containers + 1] = c
    c.slots, c.updates = {}, 0
    function c:SetUnit(u) c.unit = u end
    function c:SetEnabled(v) c.enabled = v end
    function c:UpdateAllAuras() c.updates = c.updates + 1 end
    function c:AddAuraSlot(key, filter, o)
        assert(not c.slots[key] and not T.combat)
        local b = real("AuraButton", nil, c)
        c.slots[key] = { b = b, filter = filter, ids = o.candidateFilters.includeSpellIDs, on = true }
        o.initializeFrame(b)
        return b
    end
    function c:SetAuraSlotEnabled(key, v) c.slots[key].on = v end
    function c:SetAuraSlotFilterString(key, v) c.slots[key].filter = v end
    function c:SetAuraSlotCandidateFilters(key, o) c.slots[key].ids = o.includeSpellIDs end
    return c
end

T.fire("PLAYER_LOGIN"); T.run(1)
assert(not _G.ConvrgeForeverRaidDebuffs and #containers == 0, "off: nothing there")
f:Set(true); T.run(2)
local bar = _G.ConvrgeForeverRaidDebuffs
local c = containers[1]
local base
for _, x in ipairs(T.frames) do if x._parent == bar and x ~= c then base = x end end
local function Icons()
    local t = {}
    for _, x in ipairs(T.frames) do if x._parent == base and x.over and x:IsShown() then t[#t + 1] = x end end
    return t
end
assert(c.unit == "target" and not base:IsShown(), "alone, no target")
assert(#Icons() == 1 and c.slots.slot1.filter == "HARMFUL|PLAYER", "alone, a mage has only Scorch")

T.grouped = true
T.fire("GROUP_ROSTER_UPDATE"); T.run(2)
assert(not base:IsShown())
T.target = true; T.fire("PLAYER_TARGET_CHANGED"); T.run(1)
assert(base:IsShown() and c.enabled and c.updates == 1)
-- Warrior: armor, clap, shout. One warlock: one icon for both ticked curses. Mage: Scorch.
local ic = Icons()
assert(#ic == 5, #ic)
assert(c.slots.slot1.ids[7386] and c.slots.slot1.ids[8647] and c.slots.slot2.ids[440892] and c.slots.slot2.ids[704] and not c.slots.slot2.ids[702])
assert(bar:GetWidth() == 5 * 33 - 3)
for _, x in ipairs(ic) do assert(x.state == "missing" and x.red) end

auras = { A(11597, 25, 5), A(704, 100), A(22959, 20, 3, false), A(99999, 10) }
T.fire("UNIT_AURA", "target"); T.run(0.25)
assert(ic[1].state == "up" and ic[1].count:GetText() == "5" and ic[1].time:GetText() == "25", ic[1].time:GetText())
assert(ic[2].state == "up" and ic[2].tex:GetTexture() == 704 and ic[2].time:GetText() == "2m")
assert(ic[5].state == "missing", "another mage's Scorch does nothing for you")
auras[3].isFromPlayerOrPlayerPet = true
T.fire("UNIT_AURA", "target"); T.run(0.25); assert(ic[5].state == "up")
-- Red and blinking when it's about to run out
auras[1] = A(11597, 4, 5); T.fire("UNIT_AURA", "target"); T.run(0.25)
local seen = {}
for _ = 1, 6 do T.run(0.25); seen[ic[1]:GetAlpha()] = true end
assert(seen[1] and seen[0.35], "blinks")
f:SetOpt("highlight", false); assert(ic[3].state == "missing" and ic[3]:GetAlpha() == 0.4); f:SetOpt("highlight", true)

-- Hidden: the client draws them over "missing"; nothing we saw before is still claimed.
T.hidden, T.combat = true, true
T.fire("PLAYER_REGEN_DISABLED"); auras = { A(SECRET) }; T.fire("UNIT_AURA", "target"); T.run(1)
assert(ic[1].state == "missing" and ic[1].count:GetText() == "" and not ic[1].aura and c.enabled)
f:SetOpt("size", 40); assert(bar:GetHeight() == 30, "not resized in combat")
T.hostile = false; T.fire("PLAYER_TARGET_CHANGED"); assert(not base:IsShown() and not c.enabled, "a friend")
T.hostile = true; T.fire("PLAYER_TARGET_CHANGED"); assert(base:IsShown() and c.enabled)
T.hidden, T.combat, auras = false, false, {}
T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(bar:GetHeight() == 40)
-- A secret field with no restriction reported still counts as hidden
auras = { A(SECRET) }; T.fire("UNIT_AURA", "target"); T.run(1); assert(ic[1].state == "missing" and not ic[1].aura)
auras = {}

-- Two warlocks: two curses. The third shares the last icon.
T.units.party3 = "WARLOCK"; f:SetOpt("weakness", true)
T.fire("GROUP_ROSTER_UPDATE"); T.run(2)
assert(#Icons() == 6 and c.slots.slot2.ids[440892] and not c.slots.slot2.ids[704] and c.slots.slot3.ids[704] and c.slots.slot3.ids[702])
T.units.party3 = nil; T.fire("GROUP_ROSTER_UPDATE"); T.run(2)
assert(#Icons() == 5 and not c.slots.slot6.on)

-- Elites only
f:SetOpt("elites", true); T.kind = "normal"; T.fire("PLAYER_TARGET_CHANGED"); assert(not base:IsShown())
T.kind = "elite"; T.fire("PLAYER_TARGET_CHANGED"); assert(base:IsShown())
f:SetOpt("raids", false); assert(base:IsShown())

-- The client refuses the icons: then nobody knows what's up while auras are hidden.
c.SetAuraSlotCandidateFilters = function() error("refused") end
f:SetOpt("size", 32); T.run(1)
T.hidden = true; T.fire("UNIT_AURA", "target"); T.run(1)
assert(ic[1].state == "unknown" and ic[1].count:GetText() == "?")
T.hidden = false

CF.Layout.Open(); T.run(0.5); assert(#Icons() > 5); CF.Layout.Close(); T.run(0.5); assert(#Icons() == 5)
-- Off in combat: gone at once, tidied up after
T.combat = true; f:Set(false); assert(not base:IsShown() and not c.enabled and bar:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(not bar:IsShown())
