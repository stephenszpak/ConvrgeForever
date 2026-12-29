-- before: ConvrgeForeverDB = { modules = { class = true } }; function UnitClass(u) local m = T.units and T.units[u]; local c = m and m.class or "PALADIN"; return c, c, 2 end
-- Blessings: who gets what, what the buttons cast, hidden buffs, and rows from other paladins.
local CF = CF_NS
local f = CF:Feature("class", "blessings")
local known = { [19740] = true, [19834] = true, [19835] = true, [19838] = true, [19742] = true, [19854] = true, [20217] = true,
    [25782] = true, [25894] = true, [25898] = true, [465] = true, [10290] = true, [7294] = true, [20154] = true, [25780] = true }
local NAMES = { [19740] = "Might", [25782] = "Greater Might", [19742] = "Wisdom", [25894] = "Greater Wisdom", [20217] = "Kings", [25898] = "Greater Kings" }
C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end }
C_Spell.GetSpellName = function(id) return NAMES[id] or "spell" .. id end
C_Spell.IsSpellInRange = function(id, u) return T.units[u].near ~= false end
C_Item.GetItemCount = function(id) return id == 21177 and T.symbols or 0 end
C_Secrets = { ShouldAurasBeSecret = function() return T.hidden or false end, ShouldSpellAuraBeSecret = function() return T.hidden or false end }
local me = CF.PlayerName()
T.units = { player = { name = me, class = "PALADIN", buffs = {} } }
T.symbols = 5
function IsInGroup(cat) return T.grouped and cat == nil or false end
function UnitExists(u) return T.units[u] ~= nil end
local first, last = UnitName("player")
function UnitName(u) if u == "player" then return first, last end return T.units[u] and T.units[u].name end
function UnitIsConnected(u) return T.units[u] ~= nil and not T.units[u].off end
function UnitIsVisible(u) return T.units[u].seen ~= false end
function UnitIsDeadOrGhost(u) return T.units[u] and T.units[u].dead or false end
function UnitGroupRolesAssigned(u) return T.units[u] and T.units[u].role or "NONE" end
function UnitLevel(u) return T.units[u] and T.units[u].level or 60 end
function UnitIsGroupLeader(u) return T.leader == u end
C_UnitAuras.GetAuraDataBySpellName = function(u, name, filter)
    assert(filter == "HELPFUL")
    if T.hidden then return nil end
    local left = T.units[u].buffs and T.units[u].buffs[name]
    return left and { expirationTime = left - T.now > 0 and left or 0 }
end

T.fire("PLAYER_LOGIN"); T.run(1)
assert(not _G.ConvrgeForeverBlessings)
f:SetOpt("pallypower", false)       -- has a test of its own: test_class_blesssync.lua
f:Set(true); T.run(3)
local bar = _G.ConvrgeForeverBlessings
assert(bar and not bar:IsShown(), "alone")

local function Btn(what)
    for _, b in ipairs(T.frames) do if b._parent == bar and b.icon and (b.class == what or b.kind == what) then return b end end
end
local function Does(b, n) return b:GetAttribute("type" .. n) and b:GetAttribute("spell" .. n), b:GetAttribute("unit" .. n) end
local function Is(b, n, spell, unit)
    local s, u = Does(b, n)
    assert(s == spell and u == unit, ("%s: %s on %s"):format(tostring(b.class or b.kind), tostring(s), tostring(u)))
end

T.grouped = true
T.units.party1 = { name = "Anna", class = "WARRIOR", buffs = {} }
T.units.party2 = { name = "Bert", class = "WARRIOR", buffs = {} }
T.units.party3 = { name = "Cleo", class = "MAGE", buffs = {}, level = 25 }
T.fire("GROUP_ROSTER_UPDATE"); T.run(2)
assert(bar:IsShown())
local war, mage, nxt = Btn("WARRIOR"), Btn("MAGE"), Btn("next")
assert(war:IsShown() and mage:IsShown() and not Btn("PRIEST"):IsShown() and not Btn("rf"):IsShown())
-- Two warriors: a greater one. One mage: a single one, of a rank her level takes.
Is(war, 1, 25782, "party1"); Is(war, 2, 19838, "party1")
assert(war.icon.count:GetText() == "2" and war.state == "missing")
known[19852] = true; known[19850] = true; T.fire("SPELLS_CHANGED"); T.run(2)
Is(mage, 1, 19852, "party3")
Is(nxt, 1, 25782, "party1")
local aura = Btn("aura")
assert(aura:GetAttribute("spell1") == "spell465" and aura:GetAttribute("unit1") == "player" and aura:GetAttribute("spell2") == "spell7294")

-- Without symbols, or with too few people: single ones
T.symbols = 0; T.fire("BAG_UPDATE_DELAYED"); T.run(0.5); Is(war, 1, 19838, "party1"); T.symbols = 5
f:SetOpt("many", 3); T.run(0.5); Is(war, 1, 19838, "party1"); f:SetOpt("many", 2)
-- One has it: the other is next. Out of range or sight: someone near goes first, unseen is unknown.
T.units.party1.buffs["Greater Might"] = T.now + 3500
T.fire("UNIT_AURA", "party1"); T.run(0.5)
Is(war, 2, 19838, "party2"); assert(war.icon.count:GetText() == "1" and war.time:GetText() == "Missing" and war.badge:IsShown(), war.time:GetText())
assert(war.icon.tex._desat ~= false and war.strip:GetWidth() == f:Opt("size"), "all of the strip, in red")
T.units.party2.seen, T.units.party2.near = false, false
T.units.party2.buffs = { Might = T.now + 3000 }
T.fire("UNIT_AURA", "party2"); T.run(1.5)
assert(war.state == "missing", "was missing when last seen")
T.units.party2.seen, T.units.party2.near = nil, nil; T.run(1.5)
assert(war.state == "on" and not Does(nxt, 1) == false)
assert(war.time:GetText() == "50m" and not war.badge:IsShown() and math.abs(war.strip:GetWidth() - 50 / 60 * 34) < 0.5, war.strip:GetWidth())
-- Soon: with so many minutes left
T.units.party2.buffs = { Might = T.now + 300 }; T.run(1.5)
assert(war.state == "soon" and war.time:GetText() == "5m"); Is(war, 2, 19838, "party2")
T.units.party2.buffs = { Might = T.now + 3500 }

-- Roles, then someone by hand
T.units.party1.role = "TANK"; T.fire("PLAYER_ROLES_ASSIGNED"); T.run(1.5)
Is(war, 2, 20217, "party1"); assert(war.state == "missing")
local d = ConvrgeForeverCharDB.class.blessings
d.who["anna"] = "W"; T.run(1.5); Is(war, 2, 19854, "party1")
d.who["anna"] = "N"; T.run(1.5); assert(war.state == "on"); d.who["anna"] = nil
f:SetOpt("roles", false); T.run(1.5); assert(war.state == "on")

-- Combat: buffs hidden, nothing set, times run on, nothing turns missing by itself
local before = war:GetAttribute("spell2")
T.hidden, T.combat = true, true
T.units.party1.buffs, T.units.party2.buffs = {}, {}
T.fire("PLAYER_REGEN_DISABLED"); T.fire("UNIT_AURA", SECRET); T.fire("UNIT_AURA", "party1"); T.run(65)
assert(war.state == "on" and war:GetAttribute("spell2") == before)
T.fire("GROUP_ROSTER_UPDATE"); T.run(3); assert(war.state == "on", "kept over a roster change")
-- Somebody who joins then was never seen: "?" and not missing
T.units.party4 = { name = "Rolf", class = "ROGUE", buffs = {} }; T.combat = false; T.fire("GROUP_ROSTER_UPDATE"); T.run(3)
local rog = Btn("ROGUE"); assert(rog:IsShown() and rog.state == "unknown" and rog.icon.count:GetText() == "?" and rog.time:GetText() == "Hidden" and not rog.strip:IsShown())
T.units.party4 = nil; T.fire("GROUP_ROSTER_UPDATE"); T.run(3); T.combat = true
T.hidden, T.combat = false, false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1.5); assert(war.state == "missing")

-- Another paladin: turns are taken by name, and a row set by hand goes first
T.units.party4 = { name = "Zed", class = "PALADIN", buffs = {} }
T.sent = {}
T.fire("GROUP_ROSTER_UPDATE"); T.run(5)
assert(#T.sent >= 1 and T.sent[1][2]:find("?:MWK:", 1, true) and T.sent[1][3] == "PARTY", T.sent[1] and T.sent[1][2])
local function Hear(text, sender) T.fire("CHAT_MSG_ADDON", "CVRGE", "1:bless:7:1:1:" .. text, "PARTY", sender or "Zed"); T.run(1.5) end
Hear("!:MWK:WARRIORM")
Is(war, 1, 25898, "party1")            -- he does Might, so Kings from us
Hear("!:W:WARRIORA,BOGUSM,MAGEQ")      -- knows only Wisdom, nothing set
Is(war, 1, 25782, "party1")
Hear("!:MWK:WARRIORM", "Stranger"); Hear("!:MWK:WARRIORM", "Anna"); Is(war, 1, 25782, "party1")
local n = #T.sent; Hear("?:W:"); T.run(4); assert(#T.sent == n + 1, "answers when asked")
Hear("S:WARRIORK:" .. me); assert(not d.mine.WARRIOR, "only the leader may")
T.leader = "party4"; Hear("S:WARRIORK:" .. me); assert(d.mine.WARRIOR == "K"); Is(war, 1, 25898, "party1")
Hear("S:WARRIORQ:" .. me); Hear("S:WARRIORM:Somebody"); assert(d.mine.WARRIOR == "K")
f:SetOpt("accept", false); Hear("S:WARRIORM:" .. me); assert(d.mine.WARRIOR == "K")

-- The window
bar.list:GetScript("OnClick")(bar.list)
local win = _G.ConvrgeForeverBlessingsWindow
assert(win:IsShown() and #win.rows == 7, #win.rows)
local mine = win.rows[1].name:GetText():find("(you)", 1, true) and win.rows[1] or win.rows[2]
mine.cells[1].click(false); T.run(1); assert(d.mine.WARRIOR == "N", d.mine.WARRIOR)
mine.cells[1].click(false); T.run(1); assert(d.mine.WARRIOR == nil)
mine.cells[1].click(false); mine.cells[1].click(true); T.run(1); assert(d.mine.WARRIOR == nil, "right-click resets")

-- Tips, layout options, moving, off
for _, b in ipairs({ war, nxt, aura }) do b:GetScript("OnEnter")(b) end
f:SetOpt("perRow", 2); f:SetOpt("labels", true); f:SetOpt("hideDone", true); f:SetOpt("rf", true); f:SetOpt("combat", "OUT"); T.run(1)
assert(Btn("rf"):IsShown() and Btn("rf"):GetAttribute("type2") == "cancelaura" and bar:GetWidth() == 8 + 2 * 44 - 10 + 8 + 20 + 4, bar:GetWidth())
assert(bar.list:IsShown() and bar.list:GetHeight() == 20); f:SetOpt("listButton", false); T.run(1)
assert(not bar.list:IsShown() and bar:GetWidth() == 8 + 2 * 44 - 10 + 8); f:SetOpt("listButton", true)
f:SetOpt("time", false); T.run(1); for _, b in ipairs({ war, nxt, aura }) do assert(b.time:GetText() == "") end; f:SetOpt("time", true); T.run(1)
f:SetOpt("combat", "ALWAYS")
CF.Layout.Open(); T.run(1); CF.Layout.Close(); T.run(1)
T.grouped = false; for i = 1, 4 do T.units["party" .. i] = nil end
T.fire("GROUP_ROSTER_UPDATE"); T.run(2); assert(not bar:IsShown() and not war:GetAttribute("type1"))
f:SetOpt("solo", true); T.run(1); assert(bar:IsShown())
T.combat = true; f:Set(false); assert(bar:IsShown() and not win:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1); assert(not bar:IsShown())
