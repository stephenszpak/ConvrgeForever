-- before: ConvrgeForeverDB = { modules = { consumes = true } }
-- The consumable bar: what shows when, keys, and that nothing secure changes in combat.
local CF = CF_NS
local M, f = CF.modules.consumes, CF:Feature("consumes", "bar")
local count, auras, driver, bound = {}, {}, {}, {}
C_Item.GetItemCount = function(id) return count[id] or 0 end
C_Item.GetItemSpell = function(id) return "Spell", id + 1000000 end
C_UnitAuras.GetPlayerAuraBySpellID = function(id) return auras[id] and { expirationTime = auras[id] } end
C_UnitAuras.GetAuraDataBySpellName = function(_, name) return auras[name] and { expirationTime = auras[name] } end
function RegisterStateDriver(b, _, v) assert(not T.combat); driver[b] = v; b:SetShown(v:match("; (%a+)$") == "show") end
function UnregisterStateDriver(b) assert(not T.combat); driver[b] = nil end
function SetOverrideBindingClick(_, _, key, name) assert(not T.combat); bound[key] = name end
function ClearOverrideBindings() assert(not T.combat); bound = {} end
local function B(i) return _G["ConvrgeForeverBarButton" .. i] end
local function Tick() T.fire("BAG_UPDATE_DELAYED"); T.run(1) end
local function Fight(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED"); T.run(1) end

T.fire("PLAYER_LOGIN"); T.run(1)
local bar = M.char.bar
assert(not bar and not _G.ConvrgeForeverConsumableBar, "off: nothing made")
f:Set(true); T.run(1)
assert(not _G.ConvrgeForeverConsumableBar:IsShown(), "nothing on it")
M.AddToBar(13510); M.AddToBar(13446); M.AddToBar(20749); M.AddToBar(13510)
bar = M.char.bar
assert(#bar == 3 and _G.ConvrgeForeverConsumableBar:IsShown() and B(1):GetAttribute("item") == "item:13510")
assert(B(3):GetAttribute("target-slot1") == 16 and B(3):GetAttribute("target-slot2") == 17 and not B(1):GetAttribute("target-slot1"))
f:SetOpt("hideEmpty", true)
assert(not B(1):IsShown() and not _G.ConvrgeForeverConsumableBar:IsShown())
count[13510], count[13446] = 2, 5
Tick(); assert(B(1):IsShown() and B(2):IsShown() and not B(3):IsShown() and B(2).icon.count:GetText() == "5")

-- Hidden while its buff is up, back shortly before it ends, and in a fight it could run out in.
bar[1].hideBuff, bar[1].before = true, 5
auras[17626] = T.now + 7200
Tick(); assert(not B(1):IsShown() and not driver[B(1)])
auras[17626] = T.now + 800
Tick(); assert(not B(1):IsShown() and driver[B(1)] == "[combat] show; hide" and B(2):GetPoint(1) == "TOPLEFT" and select(4, B(2):GetPoint(1)) == 0)
auras[17626] = T.now + 200
Tick(); assert(B(1):IsShown() and B(1).time:GetText() == "3m")
-- In a fight: counted on from before, then not known. Never "missing".
C_UnitAuras.GetPlayerAuraBySpellID = function() error("read in combat") end
Fight(true); T.run(5); assert(B(1).time:GetText() == "3m")
T.run(200); assert(B(1).time:GetText() == "?" and B(2).time:GetText() == "")
C_Item.GetItemCount = function() return SECRET end
T.run(6); assert(B(2).icon.count:GetText() == "")
C_Item.GetItemCount = function(id) return count[id] or 0 end
C_UnitAuras.GetPlayerAuraBySpellID = function() end
Fight(false); assert(B(1):IsShown() and B(1).time:GetText() == "")

-- A buff of your own to watch, by name
bar[2].track, bar[2].hideBuff = "Second Wind", true
auras["Second Wind"] = 0; Tick(); assert(not B(2):IsShown())
auras["Second Wind"] = nil; Tick(); assert(B(2):IsShown())
bar[2].hideCombat = true; f:SetOpt("size", 40); assert(driver[B(2)] == "[combat] hide; show")
C_Secrets = { ShouldSpellAuraBeSecret = function() return true end }
bar[1].before = 0; auras[17626] = 0; T.run(6); assert(B(1):IsShown() and B(1).time:GetText() == "?", "hidden buff: unknown")
C_Secrets = nil

-- Places and keys
bar[1].place, bar[1].key, bar[3].key = "RAID", "ALT-F1", "F2"
f:SetOpt("size", 36)
assert(not B(1):IsShown() and not bound["ALT-F1"] and bound.F2 == "ConvrgeForeverBarButton3", "works while it's not on show")
IsInInstance = function() return true, "raid" end
Tick(); f:SetOpt("size", 36); assert(B(1):IsShown() and bound["ALT-F1"] == "ConvrgeForeverBarButton1")
T.shift = true
assert(M.BarKey("F") == "SHIFT-F" and not M.BarKey("LSHIFT")); T.shift = nil

-- The window
local w = M.OpenBarEditor()
w.picked = 2; w:Refresh()
w.key:Click(); assert(w.listening); w.Take("F2")
assert(bar[2].key == "F2" and not bar[3].key and bound.F2 == "ConvrgeForeverBarButton2")
w.key:Click(); w.Take("ESCAPE"); assert(not bar[2].key and not bound.F2)
w.text:SetText("Heal"); assert(bar[2].text == "Heal" and B(2).text:GetText() == "Heal")
GetCursorInfo = function() return "item", 18641 end
T.fire("CURSOR_CHANGED"); w:GetScript("OnReceiveDrag")(w); assert(bar[4].id == 18641)
GetCursorInfo = function() end
T.fire("CURSOR_CHANGED")

-- Changes in a fight wait; off takes everything away.
T.combat = true; f:SetOpt("direction", "DOWN"); f:Set(false); T.run(1)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(not _G.ConvrgeForeverConsumableBar:IsShown() and not next(bound) and not B(1):GetAttribute("item"))
CF.modules.consumes:slash("bar")
