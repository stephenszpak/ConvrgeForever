-- before: ConvrgeForeverDB = { modules = { gear = true, carrot = true } }; C_Item.EquipItemByName = function(...) return T.equip(...) end; C_Item.GetItemCount = function(id) return T.count and T.count(id) or 0 end; C_Container.GetItemCooldown = function(id) if T.cd then return T.cd(id) end return 0, 0, 1 end; C_Item.GetItemSpell = function(id) if T.spell then return T.spell(id) end end
-- Automatic swaps: goes on, gives back, and leaves alone what it should.
local CF = CF_NS
local M = CF.modules.gear
local f, x = CF:Feature("gear", "autoSwap"), CF:Feature("gear", "swapExclusions")
local worn, have = { [5] = 51, [7] = 71, [8] = 81, [13] = 131 }, { [52] = 1, [53] = 1, [72] = 1, [82] = 1, [132] = 1 }
local rest, swim, inst, form, mounted, spec = false, false, "none", 0, false, 1
function GetInventoryItemID(_, slot) return worn[slot] end
function IsResting() return rest end
function IsSwimming() return swim end
function IsMounted() return mounted end
function IsInInstance() return inst ~= "none", inst end
function GetNumShapeshiftForms() return 2 end
function GetShapeshiftFormInfo(i) return 1, i == form, true, 700 + i end
function GetShapeshiftForm() return form end
C_SpecializationInfo = { GetActiveSpecGroup = function() return spec end }
T.count = function(id) if have[id] then return 1 end for _, w in pairs(worn) do if w == id then return 1 end end return 0 end
T.equip = function(id, slot)
    assert(not T.combat)
    if worn[slot] then have[worn[slot]] = 1 end
    have[id] = nil
    worn[slot] = id
    T.fire("PLAYER_EQUIPMENT_CHANGED", slot, true)
end
C_EquipmentSet.GetEquipmentSetIDs = function() return { 0 } end
C_EquipmentSet.GetEquipmentSetInfo = function() return "Raid gear", 1, 0, false end
C_EquipmentSet.GetItemIDs = function() return { [4] = 999, [5] = 53, [7] = 1, [13] = 132 } end
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(2)
local town = { id = 1, name = "Town", kind = "custom", restore = "manual", slots = { [5] = 52, [8] = 82 } }
local cat = { id = 2, name = "Cat", kind = "custom", restore = "manual", slots = { [5] = 52, [7] = 72 } }
M.char.sets = { town, cat }
local c = M.char.swaps
c.rules = { rest = 1, raid = "main:0", form701 = 2 }

rest = true; T.run(10); assert(worn[5] == 51, "off: nothing")
f:Set(true); T.run(2); assert(worn[5] == 51); T.run(4); assert(worn[5] == 52 and worn[8] == 82 and not M.char.picks.custom)
-- Another situation higher up: shared pieces stay, the rest goes back.
form = 1; T.run(6); assert(worn[5] == 52 and worn[7] == 72 and worn[8] == 81, "cat")
form = 0; T.run(6); assert(worn[5] == 52 and worn[7] == 71 and worn[8] == 82)
rest = false; T.run(6); assert(worn[5] == 51 and worn[7] == 71 and worn[8] == 81 and not next(M.char.saved) and c.on == nil)
-- A short visit changes nothing.
rest = true; T.run(1); rest = false; T.run(6); assert(worn[5] == 51)
-- One of the game's sets, slots it leaves out untouched, and back.
inst = "raid"; T.run(6); assert(worn[5] == 53 and worn[13] == 132 and worn[7] == 71 and not worn[4])
-- Something you change yourself stays changed.
worn[13] = 140; T.fire("PLAYER_EQUIPMENT_CHANGED", 13, true); T.run(2)
inst = "none"; T.run(6); assert(worn[5] == 51 and worn[13] == 140)
worn[13] = 131
-- Taken off by hand: stays off until you come back.
rest = true; T.run(6); M.TakeOff(town); T.run(10); assert(worn[5] == 51)
rest = false; T.run(6); rest = true; T.run(6); assert(worn[5] == 52)
rest = false; T.run(6); assert(worn[5] == 51)
-- A set you put on yourself keeps its slots.
have[54] = 1
M.char.sets[3] = { id = 3, name = "Fire", kind = "custom", restore = "manual", slots = { [5] = 54 } }
M.PutOn(M.char.sets[3]); T.run(1); rest = true; T.run(6); assert(worn[5] == 54 and worn[8] == 82)
rest = false; T.run(6); assert(worn[5] == 54 and worn[8] == 81)
M.TakeOff(M.char.sets[3]); T.run(2); assert(worn[5] == 51)
-- Combat, riding with the carrot module on, hidden values.
T.combat = true; rest = true; T.run(6); assert(worn[5] == 51); T.combat = false
mounted = true; T.run(6); assert(worn[5] == 51); mounted = false; T.run(4); assert(worn[5] == 52)
rest = SECRET; T.run(6); rest = false; T.run(6); assert(worn[5] == 51)

-- Exclusions
x:Set(true); x:SetOpt("armor", true); rest = true; T.run(6); assert(worn[5] == 51 and worn[8] == 81)
rest = false; T.run(6); x:SetOpt("armor", false)
c.items[51] = true; rest = true; T.run(6); assert(worn[5] == 51 and worn[8] == 82)
rest = false; T.run(6); assert(worn[8] == 81); c.items = {}
MerchantFrame = CreateFrame("Frame"); rest = true; T.run(6); assert(worn[5] == 51, "shopping")
MerchantFrame:Hide(); T.run(3); assert(worn[5] == 52)
-- Off: what you had goes back on, after combat if need be.
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); f:Set(false); assert(worn[5] == 52)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(3); assert(worn[5] == 51 and not next(M.char.active))
x:Set(false); assert(not M.AutoPaused() and not M.AutoSkip(5))

-- The windows, and the order of the list
f.options[1].click(f)
local win = ConvrgeForeverGearRules
assert(#win.list.data == 9)
win.pick = "rest"
M.char.swaps.order = {}
for _ = 1, 2 do for _, b in ipairs(T.frames) do if b._parent == win and b.text and b.text.GetText and b.text:GetText() == "Up" then b:Click() end end end
local at = {}
for i, k in ipairs(M.char.swaps.order) do at[k] = i end
assert(at.rest < at.form701 and at.rest > at.swim, "moved up two")
x.options[#x.options].click(x)
ConvrgeForeverGearItems.list.data[1].onClick(); assert(next(M.char.swaps.items))
