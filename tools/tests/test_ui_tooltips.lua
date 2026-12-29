-- before: ConvrgeForeverDB = { modules = { qol = true }, qol = { features = { tooltipIDs = { on = true, spell = false } } } }
-- Interface: IDs, the copy card and mana efficiency on tooltips.
local CF = CF_NS

local post, lines, propagate, bindings = {}, {}, nil, {}
rawset(Enum, "TooltipDataType", { Item = 0, Spell = 1, Unit = 2, Quest = 23, UnitAura = 7 })
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) post[kind] = post[kind] or {}; table.insert(post[kind], fn) end
local logHover = {}
EventRegistry = { RegisterCallback = function(_, _, fn, owner) logHover[#logHover + 1] = function(...) fn(owner, ...) end end }
GameTooltip.AddDoubleLine = function(_, l, r) lines[#lines + 1] = l .. " " .. r end
GameTooltip.AddLine = function(_, l) lines[#lines + 1] = l end
GetBindingAction = function(k) return bindings[k] or "" end
local keyboard
local make = CreateFrame
CreateFrame = function(...)
    local f = make(...)
    f.SetPropagateKeyboardInput = function(_, v) assert(not T.combat, "propagation changed in combat"); propagate = v end
    f.EnableKeyboard = function(self, v) assert(not T.combat, "keyboard changed in combat"); keyboard = v and self or nil end
    return f
end

T.fire("PLAYER_LOGIN")
T.fire("PLAYER_ENTERING_WORLD", true, false)

local function Clear()
    if GameTooltip:GetScript("OnTooltipCleared") then GameTooltip:GetScript("OnTooltipCleared")(GameTooltip) end
    lines = {}
end
local function Tip(kind, data)
    Clear()
    GameTooltip:Show()
    for _, fn in ipairs(post[kind] or {}) do fn(GameTooltip, data) end
    return table.concat(lines, ",")
end
local function Is(got, want) assert(tostring(got) == want, tostring(got) .. "  instead of  " .. want) end
local function Has(text) return table.concat(lines, "\n"):find(text, 1, true) end

-- The switch moved here from Everyday, and it was on
local ids = CF:Feature("ui", "tooltipIDs")
assert(CF.modules.ui.running and ids.active and not ids:Opt("spell") and ids:Opt("item"), "taken over with its options")
assert(not CF:Feature("qol", "tooltipIDs") and CF.db.qol.features.tooltipIDs == nil)
for _, f in ipairs(CF.modules.ui.features) do assert(f == ids or not f.active, f.key .. " came on by itself") end

-- IDs
local GUID = "Creature-0-1-2-3-1234-000"
Is(Tip(0, { id = 19019 }), "Item ID 19019")
for _, fn in ipairs(post[0]) do fn(GameTooltip, { id = 19019 }) end
assert(#lines == 1, "only once")
Is(Tip(2, { guid = GUID }), "NPC ID 1234")
Is(Tip(2, { guid = "Player-1-000" }), "")
Is(Tip(1, { id = 5 }), "")
ids:SetOpt("spell", true)
Is(Tip(1, { id = 5 }) .. Tip(1, { id = SECRET }) .. Tip(1, SECRET) .. Tip(2, { guid = SECRET }), "Spell ID 5")
Clear(); for _, fn in ipairs(logHover) do fn(nil, 77) end; Is(table.concat(lines, ","), "Quest ID 77")
ids:Set(false)
Is(Tip(0, { id = 19019 }), "")
Clear(); for _, fn in ipairs(logHover) do fn(nil, 77) end; assert(#lines == 0)

-- Copy card
local copy = CF:Feature("ui", "copyCard")
copy:Set(true)
local ear = assert(keyboard, "listening")
assert(propagate == true, "keys go through")
local function Press(key, mods)
    T.ctrl, T.shift, T.alt = mods and mods:find("C") and true, mods and mods:find("S") and true, mods and mods:find("A") and true
    ear:GetScript("OnKeyDown")(ear, key)
    T.ctrl, T.shift, T.alt = nil, nil, nil
end
local function Up() return ConvrgeForeverCopyCard and ConvrgeForeverCopyCard:IsShown() end
Tip(2, { guid = GUID, lines = { { leftText = "|cffff0000Old Murk-Eye|r" } } })
Press("C"); Press("C", "CS"); Press("V", "C"); assert(not Up() and propagate, "another key")
Press("C", "C"); assert(Up() and propagate == false, "our own press is kept")
T.run(0.25); assert(propagate == true, "and nothing after it")
local boxes = ConvrgeForeverCopyCard.boxes
Is(boxes.link:GetText(), "https://www.wowhead.com/forever/npc=1234")
Is(boxes.name:GetText(), "Old Murk-Eye"); Is(boxes.id:GetText(), "1234")
ConvrgeForeverCopyCard:Hide()
bindings["CTRL-C"] = "TOGGLEBAG1"
Press("C", "C"); assert(Up() and propagate, "a bound key still does its job")
ConvrgeForeverCopyCard:Hide(); bindings = {}
T.combat = true; Press("C", "C"); assert(not Up() and propagate, "not in combat"); T.combat = false
-- Combat starting right after the press
Press("C", "C"); assert(propagate == false)
T.fire("PLAYER_REGEN_DISABLED"); T.combat = true; assert(propagate == true); T.run(0.25)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); ConvrgeForeverCopyCard:Hide()
Tip(1, { id = SECRET }); Press("C", "C"); assert(not Up(), "hidden")
Tip(0, { id = 5, lines = { { leftText = SECRET } } }); Press("C", "C"); Is(boxes.name:GetText(), "Item 5"); ConvrgeForeverCopyCard:Hide()
GameTooltip:Hide(); Press("C", "C"); assert(not Up(), "no tooltip")
GameTooltip:Show()
copy:SetOpt("hint", true); Is(Tip(0, { id = 5 }), "Ctrl-C to copy")
copy:SetOpt("modifier", "NONE"); copy:SetOpt("key", " f9 "); Is(Tip(0, { id = 5 }), "F9 to copy")
Press("F9"); assert(Up()); ConvrgeForeverCopyCard:Hide(); T.run(0.25)
-- By command: the tooltip, else the target
SlashCmdList.CONVRGEFOREVER("ui copy"); assert(Up()); Is(boxes.id:GetText(), "5"); ConvrgeForeverCopyCard:Hide()
Clear(); GameTooltip:Hide()
SlashCmdList.CONVRGEFOREVER("ui copy"); assert(not Up() and T.printed[#T.printed]:find("target something first", 1, true))
local exists, guid, name = UnitExists, UnitGUID, UnitName
UnitExists = function(u) return u == "target" end
UnitGUID = function(u) return u == "target" and GUID or guid(u) end
UnitName = function(u) if u == "target" then return "Murk" end return name(u) end
SlashCmdList.CONVRGEFOREVER("ui copy"); assert(Up()); Is(boxes.name:GetText(), "Murk"); ConvrgeForeverCopyCard:Hide()
UnitGUID = function(u) return u == "target" and SECRET or guid(u) end
SlashCmdList.CONVRGEFOREVER("ui copy"); assert(not Up())
UnitExists, UnitGUID, UnitName = exists, guid, name
copy:Set(false); assert(not keyboard)
copy:SetOpt("hint", true); Is(Tip(0, { id = 5 }), "")

-- Reading a description
local function V(text) return table.concat(CF.Tips.Values(text), " ") end
Is(V("Heals a friendly target for 42 to 50."), "46")
Is(V("Causes 1,893 to 2,108 Fire damage and an additional |cffffffff60|r over 8 sec."), "2000.5 60 8")
Is(V("Slows by 1.5 to a target. Lasts 3."), "1.5 3")
Is(V("No numbers"), "")

-- Mana efficiency: Lesser Healing Wave, and Frostbolt, whose text leaves spell power out
local DESC = { [10468] = "Heals a friendly target for 900 to 1,000.", [116] = "Causes 20 to 22 Frost damage and slows by 40% for 5 sec.",
    [635] = "Heals a friendly target for 42 to 50.", [774] = "Heals the target for 40 over 12 sec.", [5143] = "Launches Arcane Missiles at the enemy, causing 40 Arcane damage each second for 3 sec." }
local COST, CAST, HEAL, HURT = { [10468] = 380, [116] = 25, [635] = 35, [774] = 25, [5143] = 85 }, { [10468] = 1500, [116] = 1500, [635] = 2500 }, 200, 0
C_Spell.GetSpellDescription = function(id) return DESC[id] or "" end
C_Spell.GetSpellPowerCost = function(id) return COST[id] and { { type = 0, cost = COST[id] } } or {} end
C_Spell.GetSpellInfo = function(id) return { name = "S", castTime = CAST[id] or 0, spellID = id } end
C_Spell.GetSpellSubtext = function(id) return id == 635 and "Rank 1" or "" end
GetSpellBonusHealing = function() return HEAL end
GetSpellBonusDamage = function() return HURT end
local mana = CF:Feature("ui", "manaValue")
Is(Tip(1, { id = 10468 }), "")
mana:Set(true)
Is(Tip(1, { id = 10468 }), "Healing per mana 2.50,Healing per second 633.33")
mana:SetOpt("style", "ONE"); mana:SetOpt("perBoth", true); mana:SetOpt("decimals", 1)
Tip(1, { id = 10468 }); assert(#lines == 1 and Has("2.5|r per mana") and Has("633.3|r per second") and Has("1.7|r per mana per second"), lines[1])
local E = CF.Tips.Efficiency
Is(E(774).secs .. " " .. E(774).amount, "1.5 40")
Is(E(5143).secs .. " " .. E(5143).amount, "3 120")
assert(E(116).amount == 21); HURT = 50; assert(E(116) == nil, "its spell power isn't known"); assert(E(116, true).amount > 15); HURT = 0
Is(E(10468, true).amount, "820")
HEAL = SECRET; assert(E(10468) == nil and Tip(1, { id = 10468 }) == ""); HEAL = 200
DESC[10468] = "Heals a friendly target for 4 yards."; assert(E(10468) == nil, "not an amount that could be right")
DESC[10468] = ""; assert(E(10468) == nil); DESC[10468] = "Heals a friendly target for 900 to 1000."
Is(Tip(1, { id = 6603 }), "")
mana:SetOpt("healing", false); Is(Tip(1, { id = 10468 }), ""); mana:SetOpt("healing", true)
-- Only with a key held
mana:SetOpt("show", "SHIFT")
Is(Tip(1, { id = 10468 }), "Hold Shift for mana efficiency")
Is(Tip(1, { id = 6603 }), "")
Tip(1, { id = 10468 })
T.ctrl = true; T.fire("MODIFIER_STATE_CHANGED", "LCTRL", 1); assert(#lines == 1); T.ctrl = nil
T.shift = true; T.fire("MODIFIER_STATE_CHANGED", "LSHIFT", 1); assert(#lines == 2); T.fire("MODIFIER_STATE_CHANGED", "LSHIFT", 1); assert(#lines == 2)
Tip(1, { id = 10468 }); assert(#lines == 1 and Has("per mana")); T.shift = nil
-- The report
C_SpellBook = { IsSpellKnownOrInSpellBook = function(id) return DESC[id] ~= nil end }
local rows, left = CF.Tips.Report("h", "perMana", true)
assert(#rows == 3 and left == 0 and rows[1].id == 10468 and rows[2].id == 774 and rows[3].id == 635 and rows[3].rank == 1)
rows = CF.Tips.Report("h", "mana", false); assert(rows[1].id == 774 and rows[3].id == 10468)
HURT = 50; rows, left = CF.Tips.Report("d", "perMana", true); assert(#rows == 1 and left == 1)
SlashCmdList.CONVRGEFOREVER("ui mana")
local r = ConvrgeForeverManaReport
assert(r:IsShown() and #r.list.data == 3)
r.heads[3]:Click(); r.heads[3]:Click(); assert(r.list.data[1].cols[3] == 25)
T.fire("SPELLS_CHANGED"); T.run(1)
mana:Set(false); Is(Tip(1, { id = 10468 }), "")
CF.Open("ui", "tooltips"); T.run(0.2)
