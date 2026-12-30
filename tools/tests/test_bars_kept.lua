-- before: ConvrgeForeverDB = { modules = { bars = true, consumes = true, loot = true } }
-- Macros that keep themselves up to date: what they pick, what they leave alone, and the player's edits.
local CF = CF_NS
local B, M = CF.Bars, CF.modules.bars
local K = B.Kept
local bags, level = { { 6948, 1 } }, 60
C_Container.GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end
C_Container.GetContainerItemInfo = function(b, s) local i = b == 0 and bags[s]; return i and { itemID = i[1], stackCount = i[2] } end
C_Container.GetContainerItemID = function(b, s) local i = b == 0 and bags[s]; return i and i[1] end
function UnitLevel() return level end
local fed = "off"
local class = "PRIEST"
function UnitClass() return class, class, 5 end
local edits, Edit = 0, EditMacro
function EditMacro(...) edits = edits + 1; return Edit(...) end
T.fire("PLAYER_LOGIN"); T.run(1)
CF.modules.consumes.AuraStatus = function() return fed end
CF.modules.consumes.char.kit = { items = {} }
assert(#T.macros.char == 0 and #T.macros.account == 0, "nothing while it's off")

local function F(key) return CF:Feature("bars", key) end
local function Body(name) return (select(3, B.FindMacro(name, true))) end
local function Bags(t) bags = { { 6948, 1 }, unpack(t) }; T.fire("BAG_UPDATE_DELAYED"); T.run(1.5) end
local function Opt(f, k, v) f:SetOpt(k, v); T.run(1.5) end
local function Is(name, want) local b = Body(name); assert(b == want, tostring(b)) end
local function State(name, want) assert(K.Status(name) == want, tostring(K.Status(name))) end

-- Health
local h = F("healthMacro")
h:Set(true); T.run(1.5)
Is("CF Health", "#showtooltip"); State("CF Health", "made")
Bags({ { 13446, 3 }, { 929, 9 }, { 19013, 1 } })
Is("CF Health", "#showtooltip\n/castsequence [nomod:shift] reset=combat/120 item:19013, item:13446\n/use [mod:shift] item:13446")
local n = edits
T.fire("BAG_UPDATE_DELAYED"); T.run(1.5); assert(edits == n, "the same text isn't written again")
Opt(h, "first", "POTION"); assert(Body("CF Health"):find("item:13446, item:19013", 1, true))
Opt(h, "press", "BOTH"); Is("CF Health", "#showtooltip item:13446\n/use item:13446\n/use item:19013")
level = 20; Bags({ { 13446, 3 }, { 929, 9 } }); Is("CF Health", "#showtooltip item:929\n/use item:929"); level = 60
-- The raid kit (only left alone when asked) and the keep list
CF.modules.consumes.char.kit.items = { { ids = { 13446 }, want = 5 } }
Bags({ { 13446, 3 }, { 929, 9 } }); assert(Body("CF Health"):find("13446"), "the best one, in the kit or not")
Opt(h, "kit", true); Is("CF Health", "#showtooltip item:929\n/use item:929")
assert(select(2, K.Status("CF Health")):find("in your raid kit", 1, true))
Opt(h, "kit", false); assert(Body("CF Health"):find("13446"))
CF.Protect.Keep(13446, true); T.run(1.5); assert(not Body("CF Health"):find("13446"))
CF.Protect.Keep(13446, false); T.run(1.5); assert(Body("CF Health"):find("13446"))
-- Healing yourself, for this character
Opt(h, "heal", "Flash Heal"); assert(not Body("CF Health"):find("Flash"))
assert(not CF.db.bars.features.healthMacro.heal and h:Opt("heal") == "Flash Heal")
Opt(h, "healWhen", "ALWAYS"); assert(Body("CF Health"):find("\n/cast [@player] Flash Heal", 1, true))
Bags({}); Is("CF Health", "#showtooltip Flash Heal\n/cast [@player] Flash Heal")
Opt(h, "heal", ""); Is("CF Health", "#showtooltip item:13446")
-- Bags that can't be read change nothing
Bags({ { 929, 1 } }); bags = {}; T.fire("BAG_UPDATE_DELAYED"); T.run(1.5); assert(Body("CF Health"):find("/use item:929"))

-- Combat, the macro window, a full cursor: later
T.combat = true; Bags({ { 13446, 1 } }); assert(Body("CF Health"):find("929")); State("CF Health", "busy")
T.combat = false; T.run(1); assert(Body("CF Health"):find("13446")); State("CF Health", "changed")
T.cursor = { "item", 5 }; Bags({ { 929, 1 } }); assert(Body("CF Health"):find("13446") and T.cursor[2] == 5)
K.PickUp("CF Health"); assert(T.cursor[1] == "item")
T.cursor = nil; T.run(1); assert(Body("CF Health"):find("929"))
K.PickUp("CF Health"); assert(T.cursor[1] == "macro" and T.cursor[2] == B.FindMacro("CF Health", true)); T.cursor = nil

-- Text that isn't what we wrote last is updated all the same, and kept; restored, it stays the player's
local mine = "#showtooltip\n/dance"
local function Edited(text) Edit(B.FindMacro("CF Health", true), nil, nil, text) end
local old = M.char.kept["CF Health"]
Edited(mine)
Bags({ { 13446, 1 } }); assert(Body("CF Health"):find("13446")); State("CF Health", "changed")
assert(#old.old == 1 and old.old[1] == mine)
-- Our record is behind (a crash, another computer): it goes on, and the same text isn't kept as an old one
M.char.macros["CF Health"] = "#showtooltip item:929\n/use item:929"
T.fire("BAG_UPDATE_DELAYED"); T.run(1.5); State("CF Health", "same"); assert(#old.old == 1)
M.char.macros["CF Health"] = nil
Bags({ { 929, 1 } }); assert(Body("CF Health"):find("929")); assert(#old.old == 2)
K.PutBack("CF Health"); T.run(1.5); State("CF Health", "theirs"); assert(Body("CF Health"):find("13446"))
Bags({ { 929, 1 } }); assert(Body("CF Health"):find("13446"), "restored: left alone")
K.TakeOver(h, "CF Health"); Edited("/wave")
T.popups[#T.popups].data(); Is("CF Health", "/wave"); State("CF Health", "theirs")
K.TakeOver(h, "CF Health"); T.popups[#T.popups].data(); assert(Body("CF Health"):find("929"))
for i = 1, 9 do Edited("/say " .. i); T.fire("UPDATE_MACROS"); T.run(1.5); assert(Body("CF Health"):find("929")) end
assert(#old.old == 5 and old.old[5] == "/say 9")
-- Deleted: not made again by itself
DeleteMacro(B.FindMacro("CF Health", true)); Bags({ { 13446, 1 } }); assert(not Body("CF Health")); State("CF Health", "gone")
K.MakeAgain(h, "CF Health"); assert(Body("CF Health"):find("13446"))

-- Lines of their own
assert(K.SetLines(h, "CF Health", "before", "hello"):find("Line 1"))
assert(K.SetLines(h, "CF Health", "after", "/say " .. ("x"):rep(250)):find("characters too long"))
assert(not K.SetLines(h, "CF Health", "before", "/cancelform\r\n\n  /stand ") and not K.SetLines(h, "CF Health", "after", "/say hi"))
T.run(1.5); Is("CF Health", "#showtooltip item:13446\n/cancelform\n/stand\n/use item:13446\n/say hi")
-- Outgrown later: Shift goes first, then their lines from the bottom, always whole
assert(not K.SetLines(h, "CF Health", "after", "/say " .. ("a"):rep(150) .. "\n/say end")); T.run(1.5)
Opt(h, "press", "ONE"); Bags({ { 13446, 1 }, { 19013, 1 } })
local b = Body("CF Health")
assert(#b <= 255 and b:find("castsequence") and not b:find("mod:shift] item:19013", 1, true) and b:find("/stand"), b)
assert(select(2, K.Status("CF Health")):find("the Shift modifier", 1, true))
K.SetLines(h, "CF Health", "before", ""); K.SetLines(h, "CF Health", "after", ""); T.run(1.5)

-- Off: stays, isn't updated, and goes only when asked to
h:Set(false); Bags({ { 929, 1 } }); assert(Body("CF Health"):find("13446"))
K.Delete("CF Health"); assert(not Body("CF Health"))

-- Mana
local m = F("manaMacro"); m:Set(true)
Bags({ { 8008, 1 }, { 12662, 4 }, { 13444, 2 } }); assert(Body("CF Mana"):find("item:8008, item:13444", 1, true))
Bags({ { 20520, 1 }, { 12662, 4 } }); Is("CF Mana", "#showtooltip item:12662\n/use item:12662")
Opt(m, "runes", false); assert(not Body("CF Mana"):find("/use"))

-- Better ones are taken up as they're found and as the level allows
level = 40; Bags({ { 3827, 2 }, { 6149, 1 }, { 13444, 1 } }); Is("CF Mana", "#showtooltip item:6149\n/use item:6149")
level = 60; T.fire("PLAYER_LEVEL_UP", 60); T.run(1.5); Is("CF Mana", "#showtooltip item:13444\n/use item:13444")

-- Food
local f = F("foodMacro"); f:Set(true)
-- What restores the most, conjured or not; conjured when it's the same; Well Fed food when it's better or all there is
Bags({ { 8075, 5 }, { 8952, 5 }, { 8077, 5 }, { 8766, 5 } }); Is("CF Food", "#showtooltip item:8952\n/use item:8952\n/use item:8766")
Bags({ { 1645, 5 }, { 8077, 5 }, { 13928, 5 } }); Is("CF Food", "#showtooltip item:13928\n/use item:13928\n/use item:8077")
Bags({ { 4599, 5 }, { 13928, 5 } }); Is("CF Food", "#showtooltip item:13928\n/use item:13928")
Opt(f, "buffs", false); Is("CF Food", "#showtooltip item:4599\n/use item:4599"); Opt(f, "buffs", true)
Opt(f, "conjured", true); Bags({ { 8075, 5 }, { 8952, 5 } }); Is("CF Food", "#showtooltip item:8075\n/use item:8075")
Bags({ { 8952, 5 }, { 8076, 5 }, { 13928, 3 }, { 8079, 10 }, { 8766, 4 } })
Is("CF Food", "#showtooltip item:8076\n/use item:8076\n/use item:8079")
Opt(f, "conjured", false); Is("CF Food", "#showtooltip item:8076\n/use item:8076\n/use item:8079")
Opt(f, "drink", "OWN"); assert(not Body("CF Food"):find("8079")); Is("CF Drink", "#showtooltip item:8079\n/use item:8079")
Opt(f, "drink", "NO"); assert(not Body("CF Food"):find("8079"))
Opt(f, "fedFirst", true); assert(Body("CF Food"):find("/use item:13928"))
fed = "on"; T.fire("UNIT_AURA", "player"); T.run(1.5); assert(not Body("CF Food"):find("13928"))
fed = "unknown"; T.fire("UNIT_AURA", "player"); T.fire("UNIT_AURA", SECRET); T.run(1.5); assert(not Body("CF Food"):find("13928"))
fed = "off"; T.fire("UNIT_AURA", "target"); T.run(1.5); assert(not Body("CF Food"):find("13928"))
T.fire("UNIT_AURA", "player"); T.run(1.5); assert(Body("CF Food"):find("/use item:13928"))
class = "WARRIOR"; Opt(f, "drink", "WITH"); assert(not Body("CF Food"):find("8079")); class = "PRIEST"

-- Bandage, by First Aid
local skill = 225
GetProfessions = function() return nil, nil, nil, nil, 3 end
GetProfessionInfo = function() return "First Aid", 1, skill, 300, 0, 0, 129 end
local a = F("bandageMacro"); a:Set(true)
Bags({ { 14530, 5 }, { 8545, 5 } })
Is("CF Bandage", "#showtooltip item:14530\n/use [@target,help,nodead][@player] item:14530")
skill = 200; T.fire("SKILL_LINES_CHANGED"); T.run(1.5); assert(Body("CF Bandage"):find("8545"))
Opt(a, "who", "SELF"); assert(Body("CF Bandage"):find("/use [@player] item:8545", 1, true))

-- Trinkets
local worn = { [13] = 1, [14] = 2 }
GetInventoryItemID = function(_, s) return worn[s] end
C_Item.IsItemDataCachedByID = function() return true end
C_Item.GetItemSpell = function(id) if id == 1 or id == 3 then return "Use" end end
local t = F("trinketMacro"); t:Set(true); T.run(1.5)
Is("CF Trinkets", "#showtooltip 13\n/use 13")
worn[14] = 3; T.fire("PLAYER_EQUIPMENT_CHANGED"); T.run(1.5); Is("CF Trinkets", "#showtooltip 13\n/use 13\n/use 14")
Opt(t, "which", "BOTTOM"); Opt(t, "fight", true); Opt(t, "spell", "Smite"); Is("CF Trinkets", "#showtooltip Smite\n/use [combat] 14\n/cast Smite")

-- Focus
local o = F("focusMacro"); o:Set(true); T.run(1.5)
Is("CF Focus", "#showtooltip\n/clearfocus [mod:shift]\n/stopmacro [mod:shift]\n/focus [@mouseover,exists][@target]")
Opt(o, "mark", 8); Opt(o, "announce", "GROUP"); Opt(o, "clear", false); assert(not Body("CF Focus"):find("Focus:"))
IsInGroup = function(c) return c == nil end
T.fire("GROUP_ROSTER_UPDATE"); T.run(1.5)
Is("CF Focus", "#showtooltip\n/focus [@mouseover,exists][@target]\n/tm [@mouseover,exists][@target] !8\n/p Focus: %f {rt8}")

-- A name of the player's own, and no places left
o:Set(false); K.Delete("CF Focus"); CreateMacro("CF Focus", 1, "/mine", true)
o:Set(true); T.run(1.5); assert(Body("CF Focus"):find("/focus")); State("CF Focus", "changed")
K.PutBack("CF Focus"); T.run(1.5); Is("CF Focus", "/mine"); State("CF Focus", "theirs")
o:Set(false); K.Delete("CF Focus"); Is("CF Focus", "/mine")
h:Set(true)
while #T.macros.char < 30 do CreateMacro("x" .. #T.macros.char, 1, "/x", true) end
T.run(1.5); State("CF Health", "full"); assert(#T.macros.char == 30)
DeleteMacro(B.FindMacro("x9", true) or 150); K.MakeAgain(h, "CF Health"); State("CF Health", "made")

-- The page, in every state
CF.Open("bars", "macros"); T.run(1)
h:Set(false); a:Set(false); CF.Open("bars", "macros"); T.run(1)
