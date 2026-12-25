-- before: ConvrgeForeverDB = { modules = { fishing = true }, fishing = { doubleClick = false, lureMode = "smart", spots = { Durotar = { zone = "Durotar", catches = 4, getaways = 0, items = {} } }, soundSaved = { Sound_MusicVolume = { was = "0.7", set = 0.1 }, Sound_SFXVolume = { was = "0.5", set = 1 } } } }; CV = { Sound_EnableSFX = "1", Sound_SFXVolume = "0.8", Sound_MusicVolume = "0.1", Sound_AmbienceVolume = "0.6", Sound_DialogVolume = "0.05" }; function GetCVar(k) return CV[k] end; function SetCVar(k, v) CV[k] = tostring(v) end
-- Fishing's extras, next to settings saved before they existed.
local CF = CF_NS
local M = CF.modules.fishing
T.fire("PLAYER_LOGIN")
local function F(k) return CF:Feature("fishing", k) end
for _, f in ipairs(M.features) do assert(not f.active and f.db.on == false, f.key) end
assert(M.db.doubleClick == false and M.db.lureMode == "smart" and M.db.spots.Durotar.catches == 4 and M.db.autoLure == true)

-- Volumes left over from last time came back, except one moved by hand since.
assert(CV.Sound_MusicVolume == "0.7" and CV.Sound_SFXVolume == "0.8" and M.db.soundSaved == nil)
CF.Open("fishing", "extras")

-- Gear: the pole is item 6256; the hat has a Fishing bonus.
local worn = { [16] = 100, [17] = 101, [1] = 200 }
local bag = { 6256, 201 }
function GetInventoryItemID(_, s) return worn[s] end
function GetInventoryItemLink(_, s) return worn[s] and "item:" .. worn[s] end
-- The stub's Enum numbers are all 1, so a pole is class 1, subclass 1.
C_Item.GetItemInfoInstant = function(id)
    if id == 6256 then return id, "", "", "INVTYPE_2HWEAPON", 1, 1, 1 end
    return id, "", "", id >= 200 and "INVTYPE_HEAD" or "", 1, 4, 0
end
C_Container.GetContainerNumSlots = function(b) return b == 0 and 2 or 0 end
C_Container.GetContainerItemInfo = function(_, s) return bag[s] and { itemID = bag[s], stackCount = 1, hyperlink = "item:" .. bag[s] } end
C_TooltipInfo.GetBagItem = function(_, s) return { lines = { { leftText = "Hat" }, { leftText = bag[s] == 201 and "Increased Fishing +5" or "x" } } } end
C_TooltipInfo.GetInventoryItem = function() return { lines = { { leftText = "a" }, { leftText = "b" } } } end
local function Press()
    ConvrgeFishCastButton:GetScript("PreClick")(ConvrgeFishCastButton)
    return ConvrgeFishCastButton:GetAttribute("macrotext")
end
assert(Press():find("^/cast"), "off: the key casts")
F("gearFirst"):Set(true)
local macro = Press()
assert(macro:find("/equip item:6256", 1, true) and macro:find("/equipslot 1 item:201", 1, true), macro)
assert(M.char.mh == 100 and M.char.gearSaved[1] == 200)
worn[1] = 201   -- the hat is on already when the key comes up
assert(Press() == macro and M.char.gearSaved[1] == 200, "what to put back isn't forgotten")
T.run(2)
worn[16], worn[17] = 6256, nil
assert(Press():find("^/cast"))
T.combat = true; Press(); T.combat = false

-- Put back: a while after the last cast, out of combat.
local put = {}
C_Item.EquipItemByName = function(id, s) put[#put + 1] = id; worn[s] = id end
local function Cast(unit, id) T.fire("UNIT_SPELLCAST_CHANNEL_START", unit or "player", nil, id or 7620) end
local function Reel() T.fire("UNIT_SPELLCAST_CHANNEL_STOP", "player", nil, 7620) end
local back = F("gearBack")
back:SetOpt("after", 20)
Cast(); Reel(); T.run(30); assert(#put == 0)
back:Set(true)
T.run(30); assert(#put == 0, "holding a pole isn't fishing")
Cast("party1"); Cast("player", 5); Cast("player", SECRET); T.run(30); assert(#put == 0)
Cast(); T.run(30); assert(#put == 0, "the line is still out")
Reel(); T.run(10); Cast(); Reel(); T.run(15); assert(#put == 0, "cast again")
T.combat = true; T.run(20); assert(#put == 0)
T.combat = false; T.run(5)
assert(worn[16] == 100 and worn[17] == 101 and worn[1] == 200, "all back")

-- Louder splash
local sp = F("splash")
local before = {}
for k, v in pairs(CV) do before[k] = v end
local function Same() for k, v in pairs(before) do if CV[k] ~= v then return false end end return M.db.soundSaved == nil end
Cast(); assert(Same()); Reel()
sp:Set(true)
Cast()
assert(CV.Sound_SFXVolume == "1" and CV.Sound_MusicVolume == "0.1" and CV.Sound_AmbienceVolume == "0.1")
assert(CV.Sound_DialogVolume == "0.05" and M.db.soundSaved.Sound_MusicVolume.was == "0.7", "never louder")
Reel(); T.run(1); Cast(); T.run(5)
assert(CV.Sound_SFXVolume == "1", "stays between quick casts")
sp:SetOpt("rest", 50); assert(CV.Sound_MusicVolume == "0.5" and M.db.soundSaved.Sound_MusicVolume.was == "0.7")
Reel(); T.run(3); assert(Same(), "back when the line is in")
Cast(); T.fire("PLAYER_REGEN_DISABLED"); assert(Same(), "back in combat")
T.combat = true; Cast(); assert(Same()); T.combat = false
Cast(); T.fire("PLAYER_LOGOUT"); assert(Same())
Cast(); CV.Sound_MusicVolume = "0.3"; sp:Set(false)
assert(CV.Sound_MusicVolume == "0.3" and CV.Sound_SFXVolume == "0.8", "your own change stays")

-- Auto loot
local looted, fishing = 0, true
function IsFishingLoot() return fishing end
function GetNumLootItems() return 1 end
function GetLootSlotLink() return "item:6303" end
function GetLootSlotInfo() return 1, "Fish", 1 end
function LootSlot() looted = looted + 1 end
local function Open(auto) looted = 0; T.fire("LOOT_OPENED", auto); T.run(0.25); return looted end
assert(Open(false) == 0)
F("autoLoot"):Set(true)
local n = M.SessionNumbers().catches
assert(Open(false) == 1 and M.SessionNumbers().catches == n + 1, "looted, and in the log")
assert(Open(true) == 0, "the game does it itself")
fishing = false; assert(Open(false) == 0); fishing = true
function IsModifiedClick() return true end
assert(Open(false) == 0)
