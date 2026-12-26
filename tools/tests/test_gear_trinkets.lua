-- before: ConvrgeForeverDB = { modules = { gear = true, carrot = true } }; C_Item.EquipItemByName = function(...) return T.equip(...) end; C_Item.GetItemCount = function(id) return T.count and T.count(id) or 0 end; C_Container.GetItemCooldown = function(id) if T.cd then return T.cd(id) end return 0, 0, 1 end; C_Item.GetItemSpell = function(id) if T.spell then return T.spell(id) end end
-- Trinket bar and queue, the ready alert, the set bar.
local CF = CF_NS
local M = CF.modules.gear
local bar, queue, ready, sets = CF:Feature("gear", "trinketBar"), CF:Feature("gear", "trinketQueue"), CF:Feature("gear", "trinketReady"), CF:Feature("gear", "setBar")
local worn, bags, cds, spells, aura, mounted = {}, {}, {}, {}, nil, false
local LOC = { [16] = "INVTYPE_WEAPONMAINHAND", [17] = "INVTYPE_SHIELD", [7] = "INVTYPE_LEGS" }
local kinds = { [11122] = 13, [901] = 13, [902] = 13, [903] = 13, [904] = 13, [905] = 13, [601] = 16, [602] = 16, [701] = 7, [702] = 7 }
function GetInventoryItemID(_, slot) return worn[slot] end
function IsMounted() return mounted end
C_Item.GetItemInfoInstant = function(id) return id, "", "", LOC[kinds[id]] or "INVTYPE_TRINKET", 134400, 0, 0 end
C_Item.GetItemNameByID = function(id) return "Item " .. id end
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemID = function(b, s) return b == 0 and bags[s] or nil end
C_Container.GetContainerItemInfo = function(b, s) return b == 0 and bags[s] and { itemID = bags[s], stackCount = 1 } or nil end
T.cd = function(id) local c = cds[id]; if c == SECRET then return SECRET, SECRET end return c and c[1] or 0, c and c[2] or 0, 1 end
GetInventoryItemCooldown = function(_, slot) return T.cd(worn[slot]) end
T.count = function(id) for _, x in pairs(bags) do if x == id then return 1 end end for _, x in pairs(worn) do if x == id then return 1 end end return 0 end
T.spell = function(id) if spells[id] then return "Use", spells[id] end end
C_UnitAuras.GetPlayerAuraBySpellID = function(id) return aura == id and {} or nil end
local function Wear(id, slot)
    for i, x in pairs(bags) do if x == id then bags[i] = worn[slot] end end
    worn[slot] = id
    T.fire("PLAYER_EQUIPMENT_CHANGED", slot, true)
    T.fire("BAG_UPDATE_DELAYED")
end
T.equip = function(id, slot) assert(not T.combat, "equipped in combat"); Wear(id, slot) end
function RegisterStateDriver() assert(not T.combat) end
function UnregisterStateDriver() assert(not T.combat) end
local held
C_Container.PickupContainerItem = function(_, s) held = s end
PickupInventoryItem = function(slot) if held then local id = bags[held]; held = nil; Wear(id, slot) end end
local function Fight(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED"); T.run(2) end

worn = { [13] = 901, [14] = 904, [16] = 601, [7] = 701 }
bags = { 902, 903, 602, 702, 11122 }
spells = { [901] = 11, [902] = 12, [904] = 14 }
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(3)
assert(not ConvrgeForeverTrinketBar and not ConvrgeForeverSetBar)

-- The bar: made after combat, picks in combat wait.
Fight(true); bar:Set(true); T.run(1); assert(not ConvrgeForeverTrinketBar)
Fight(false); assert(ConvrgeForeverTrinketBar:IsShown())
local top = ConvrgeForeverTrinket13
assert(top:GetAttribute("macrotext1") == "/use 13" and ConvrgeForeverTrinketBar:GetWidth() == 2 * 39 - 3)
Fight(true)
top:GetScript("OnEnter")(top)
local fly
for _, f in ipairs(T.frames) do if f.entries and f.owner == top then fly = f end end
assert(fly:IsShown() and fly.entries[1].id == 902 and fly.entries[3].id == 11122)
fly.entries[1]:Click()
assert(worn[13] == 901 and M.Wanted(13) == 902 and top.next:IsShown())
top:GetScript("PostClick")(top, "RightButton", false); assert(not M.Wanted(13) and not top.next:IsShown())
top:GetScript("OnEnter")(top); fly.entries[1]:Click()
Fight(false); assert(worn[13] == 902 and not top.next:IsShown())
bar:SetOpt("slots", "14"); assert(not top:IsShown() and ConvrgeForeverTrinketBar:GetWidth() == 36)
for _, side in ipairs({ "UP", "DOWN", "LEFT", "RIGHT" }) do bar:SetOpt("side", side); top:GetScript("OnEnter")(top) end
bar:Set(false); assert(not ConvrgeForeverTrinketBar:IsShown())

-- The queue
Wear(901, 13); T.run(2)
local list = M.char.trinkets.list
list[13] = { 901, 902, 903 }
queue:Set(true); T.run(5); assert(worn[13] == 901, "ready: it stays")
local function Used(id, long) cds[id] = { T.now, long or 120 } end
Used(901); T.run(10); assert(worn[13] == 901, "still waiting after use")
aura = 11; T.run(20); assert(worn[13] == 901, "its effect is still on")
aura = nil; T.combat = true; T.run(5); assert(worn[13] == 901)
T.combat = false; T.run(2); assert(worn[13] == 902, "the next one")
Used(902); T.run(25); assert(worn[13] == 903, "nothing ready: the one without a use")
T.run(70); assert(worn[13] == 901, "back to the best: " .. worn[13])
-- Put on by hand: left until used.
cds = {}
Wear(902, 13); T.run(60); assert(worn[13] == 902)
Used(902, 300); T.run(25); assert(worn[13] == 901)
-- Not on the list, unreadable, or covered: left alone.
Wear(905, 13); T.run(5); Used(905); T.run(40); assert(worn[13] == 905)
Wear(901, 13); T.run(1); M.char.trinkets.hold = {}; cds = { [901] = SECRET }; T.run(40); assert(worn[13] == 901)
cds = {}; Used(901, 600)
M.char.sets[1] = { id = 1, name = "Pull", kind = "custom", restore = "manual", slots = { [13] = 901 } }
M.char.saved[13] = { id = 902, by = 1 }; T.run(40); assert(worn[13] == 901, "a set has the slot")
M.char.saved[13] = nil
mounted = true; T.fire("PLAYER_MOUNT_DISPLAY_CHANGED"); T.run(2); assert(worn[13] == 11122)
T.run(40); assert(worn[13] == 11122, "riding")
M.Request({ [13] = 903 }); T.run(2); assert(worn[13] == 11122 and M.char.trinkets.hold[13] == nil)
CF.modules.carrot.char.savedTrinket = 901
mounted = false; T.run(1.5); assert(worn[13] == 901 or worn[13] == 902); T.run(4); assert(worn[13] == 902, "then on with the queue")
queue:Set(false)

-- Ready alert
cds = {}
worn[13] = 901
ready:Set(true)
local said
local show = CF.Alerts.Show
CF.Alerts.Show = function(a) said = a.text; show(a) end
T.run(3); assert(not said)
Used(901, 60); T.run(50); assert(not said)
cds[901] = SECRET; T.run(5); assert(not said, "unknown isn't ready")
cds[901] = nil; T.run(2); assert(said and said:find("901"))
said = nil; cds[901] = { T.now, 30 }; T.run(40); assert(not said, "the lock of putting it on isn't a use")
ready:Set(false)

-- Set bar
local mains = { { 0, "Two hands", { [16] = 602, [7] = 701 } }, { 3, "Shield", { [16] = 601, [7] = 701 } } }
local used
C_EquipmentSet.GetEquipmentSetIDs = function() return { 0, 3 } end
C_EquipmentSet.GetEquipmentSetInfo = function(id)
    for _, s in ipairs(mains) do if s[1] == id then return s[2], 1, id, worn[16] == s[3][16] and worn[7] == s[3][7] end end
end
C_EquipmentSet.GetItemIDs = function(id) for _, s in ipairs(mains) do if s[1] == id then return s[3] end end end
C_EquipmentSet.UseEquipmentSet = function(id)
    used = id
    for slot, item in pairs(C_EquipmentSet.GetItemIDs(id)) do if worn[slot] ~= item then Wear(item, slot) end end
end
Wear(601, 16); Wear(701, 7)
M.char.sets = { { id = 5, name = "Hit", kind = "custom", restore = "manual", slots = { [16] = 602, [7] = 702 } } }
sets:Set(true); T.run(1)
local a, b, c = ConvrgeForeverSet1, ConvrgeForeverSet2, ConvrgeForeverSet3
local function Click(x) x:GetScript("PostClick")(x, "LeftButton", false); T.run(1) end
assert(a.entry.main == 0 and b.entry.main == 3 and c.entry.set.id == 5 and b.painted and not a.painted)
Click(a); assert(used == 0 and worn[16] == 602 and a.painted)
Click(a); assert(used == 3 and worn[16] == 601, "again: back to the one before")
Click(c); assert(worn[16] == 602 and worn[7] == 702)
Click(c); assert(worn[16] == 601 and worn[7] == 701)
assert(a:GetAttribute("cf-weapons") == "", "weapons in combat is off")

-- In combat, with the snippet played out as the client would.
sets:SetOpt("weapons", true); T.run(1)
local sbar = ConvrgeForeverSetBar
assert(a:GetAttribute("cf-weapons") == "/equipslot 16 item:602" and a:GetAttribute("cf-before") == "/equipslot 16 item:601")
assert(sbar:GetAttribute("cf-on") == "main3" and not M.SetBarSwitch:find("[{}]") and not M.SetBarSwitch:find("function"))
function PlayerInCombat() return T.combat end
local snippet = assert(loadstring("local self, button = ... " .. M.SetBarSwitch))
local function Press(x)
    local set = x.SetAttribute
    x.SetAttribute, sbar.SetAttribute = function(s, k, v) s._attr[k] = v end, function(s, k, v) s._attr[k] = v end
    snippet(x, "LeftButton")
    x.SetAttribute, sbar.SetAttribute = nil, nil
    local id = tonumber((x:GetAttribute("macrotext1") or ""):match("item:(%d+)"))
    x:GetScript("PostClick")(x, "LeftButton", false)
    if id and worn[16] ~= id then Wear(id, 16) end       -- the server answers after the click
    T.run(1)
end
Fight(true)
Press(c); assert(worn[16] == 602 and M.char.saved[16].id == 601 and M.IsActive(M.char.sets[1]) and worn[7] == 701)
Fight(false); assert(worn[7] == 702, "the rest follows")
Click(c); assert(worn[16] == 601 and worn[7] == 701, "all of it comes off")
Fight(true)
Press(c); Press(c); assert(worn[16] == 601)
Press(a); assert(worn[16] == 602)
Press(b); assert(worn[16] == 601, "from one to the other")
Fight(false); assert(worn[16] == 601 and worn[7] == 701 and not next(M.char.active))
Fight(true); Press(a); Press(a); assert(worn[16] == 601); used = nil; Fight(false); assert(used ~= 0, "clicked away again")
CF.Layout.Open(); T.run(0.2); CF.Layout.Close()
Fight(true); sets:Set(false); Fight(false); assert(not sbar:IsShown())
for _, f in ipairs({ queue }) do for i = 1, 2 do f.options[i].click(f) end end
ConvrgeForeverGearQueue13.pick = 902
M.Shift(list[13], 902, -1); assert(list[13][1] == 902)
assert(CF.Protect.Why(903) and not CF.Protect.Why(905))
