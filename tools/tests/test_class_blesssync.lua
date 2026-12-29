-- before: ConvrgeForeverDB = { modules = { class = true } }; function UnitClass(u) local m = T.units and T.units[u]; local c = m and m.class or "PALADIN"; return c, c, 2 end; function GetClassAtlas(c) return "class-" .. c end
-- Blessings with PallyPower's users: what we say, what we take, and who may change what.
local CF = CF_NS
local f, Sync = CF:Feature("class", "blessings"), CF.Class.BlessSync
local known = { [19740] = true, [19834] = true, [19742] = true, [20217] = true, [465] = true, [7294] = true, [20154] = true }
C_SpellBook = { IsSpellKnown = function(id) return known[id] or false end }
C_Spell.GetSpellName = function(id) return "spell" .. id end
C_Spell.IsSpellInRange = function() return true end
C_Item.GetItemCount = function() return 7 end
C_Secrets = { ShouldAurasBeSecret = function() return false end, ShouldSpellAuraBeSecret = function() return false end }
C_UnitAuras.GetAuraDataBySpellName = function() end
local me = CF.PlayerName()
local first, last = UnitName("player")
T.units = { player = { name = me, class = "PALADIN" }, party1 = { name = "Anna Stone", class = "WARRIOR" },
    party2 = { name = "Zed Light", class = "PALADIN" }, party3 = { name = "Cleo Marsh", class = "MAGE" } }
function IsInGroup(cat) return T.grouped and cat == nil or false end
function UnitExists(u) return T.units[u] ~= nil and (u == "player" or T.grouped) or false end
function UnitName(u) if u == "player" then return first, last end return T.units[u] and T.units[u].name end
function UnitIsConnected() return true end
function UnitIsVisible() return true end
function UnitIsDeadOrGhost() return false end
function UnitGroupRolesAssigned(u) return T.units[u] and T.units[u].role or "NONE" end
function UnitLevel() return 60 end
function UnitIsGroupLeader(u) return T.leader == u end

-- Reading
local r = Sync.Read("SELF 7060nnnnnnnn@213n0nnnn")
assert(r.kind == "self" and r.can == "WM" and r.row.WARRIOR == "M" and r.row.ROGUE == "W" and r.row.PRIEST == "K" and r.row.SHAMAN == "N")
assert(Sync.Read("ASSIGN Zed Light 7 3").row.MAGE == "K" and Sync.Read("ASSIGN Zed Light 1 4").row.WARRIOR == "N")
r = Sync.Read("NASSIGN Zed_Light 1 Anna_Stone 3@Zed_Light 7 Cleo_Marsh 0")
assert(#r.list == 2 and r.list[1][1] == "Zed Light" and r.list[1][2] == "Anna Stone" and r.list[1][3] == "K" and r.list[2][3] == false)
assert(Sync.Read("AASSIGN Zed Light 3").aura == "concentration" and Sync.Read("CLEAR SKIP").kind == "clear")
for _, bad in ipairs({ "", "SELF", "SELF @", "SELF zz@11", "ASSIGN Zed", "ASSIGN Zed 99 1", "NASSIGN ", "NASSIGN a b c", "HELLO", ("x"):rep(300) }) do
    assert(Sync.Read(bad) == nil, bad)
end

T.fire("PLAYER_LOGIN"); T.run(1); f:Set(true); T.run(20)
local function Sent(start)
    local n, text = 0, nil
    for _, m in ipairs(T.sent or {}) do if m[1] == "PLPWR" and m[2]:sub(1, #start) == start then n, text = n + 1, m[2] end end
    return n, text
end
assert(Sent("") == 0, "nothing while alone")
T.grouped = true; T.fire("GROUP_ROSTER_UPDATE"); T.run(10)
assert(Sent("REQ") == 1 and Sent("SELF ") == 1 and Sent("ASELF 1010") == 1 and Sent("FREEASSIGN NO | SYMCOUNT 7 |") == 1)

local function Hear(text, sender, channel) T.fire("CHAT_MSG_ADDON", "PLPWR", text, channel or "PARTY", sender or "Zed Light"); T.run(8) end
local bar, char = _G.ConvrgeForeverBlessings, ConvrgeForeverCharDB.class.blessings
local function Btn(c) for _, b in ipairs(T.frames) do if b._parent == bar and b.class == c then return b end end end
local war = Btn("WARRIOR")
assert(war.crest:IsShown() and bar.split:IsShown())

-- They do Might for warriors: we do Kings, and say so. Nobody there means we take the best.
Hear("SELF 707010nnnnnn@2nnnnnnnn")
assert(war:GetAttribute("spell2") == 20217, war:GetAttribute("spell2"))
local n, text = Sent("SELF "); assert(text:match("^SELF 102010nnnnnn@3"), text)
T.run(20); assert(Sent("SELF ") == n, "only news is sent")
Hear("REQ", nil, "WHISPER"); assert(Sent("SELF ") == n + 1, "answers when asked")
Hear("ASSIGN Zed Light 1 3"); assert(war:GetAttribute("spell2") == 19834, "they changed their own")

-- Only the leader changes ours, and never the player's own choices for good
Hear("ASSIGN " .. me .. " 1 1"); assert(war:GetAttribute("spell2") == 19834 and not char.led)
T.leader = "party2"
char.mine.WARRIOR = "M"
Hear("ASSIGN " .. me .. " 1 1"); assert(war:GetAttribute("spell2") == 19742 and char.mine.WARRIOR == "M")
Hear("CLEAR SKIP"); assert(war:GetAttribute("spell2") == 19834)
Hear("PASSIGN " .. me .. "@1nnnnn3nn"); assert(char.led.row.WARRIOR == "W" and char.led.row.MAGE == "K" and char.led.row.ROGUE == "N")
assert(select(2, Sent("SELF ")):find("@1nnnnn3nn", 1, true))
Hear("AASSIGN " .. me .. " 2"); assert(char.led.aura == "retribution" and select(2, Sent("ASELF ")):find("@2$"))
Hear("NASSIGN " .. me:gsub(" ", "_") .. " 1 Anna_Stone 3"); assert(war:GetAttribute("spell2") == 20217)
assert(select(2, Sent("NASSIGN ")) == "NASSIGN " .. me:gsub(" ", "_") .. " 1 Anna_Stone 3")
Hear("NASSIGN " .. me:gsub(" ", "_") .. " 1 Anna_Stone 0"); assert(war:GetAttribute("spell2") == 19742)
assert(select(2, Sent("NASSIGN ")):find("Anna_Stone 0$"), "taken back on their side too")
f:SetOpt("accept", false); Hear("PASSIGN " .. me .. "@333333333"); assert(char.led.row.WARRIOR == "W"); f:SetOpt("accept", true); T.run(8)

-- A leader without a blessing to give, and strangers
T.leader = "party3"; Hear("MASSIGN " .. me .. " 2", "Cleo Marsh"); assert(char.led.row.PRIEST == "M")
Hear("MASSIGN " .. me .. " 3", "Some Stranger"); assert(char.led.row.PRIEST == "M")

-- Our window: theirs can be set by a leader, or when they're open to all
bar.list:GetScript("OnClick")(bar.list)
local win = _G.ConvrgeForeverBlessingsWindow
local row; for _, x in ipairs(win.rows) do if x.name:GetText():find("(PallyPower)", 1, true) then row = x end end
row.cells[1].click(false); T.run(3); assert(Sent("ASSIGN ") == 0)
T.leader = "player"; row.cells[1].click(false); T.run(3); assert(select(2, Sent("ASSIGN ")) == "ASSIGN Zed Light 1 2", (select(2, Sent("ASSIGN "))))
T.leader = nil; Hear("FREEASSIGN YES | SYMCOUNT 3 | COOLDOWNS:n:n:n:n"); row.cells[1].click(false); T.run(3)
assert(select(2, Sent("ASSIGN ")) == "ASSIGN Zed Light 1 1")

-- Shift and the wheel; without shift nothing. It goes before what a leader set.
local wheel = war:GetScript("OnMouseWheel")
IsShiftKeyDown = function() return false end; wheel(war, -1); assert(char.led.row.WARRIOR == "M")
IsShiftKeyDown = function() return true end; wheel(war, -1); T.run(2); assert(char.led.row.WARRIOR == nil and char.mine.WARRIOR == "W", char.mine.WARRIOR)
T.combat = true; wheel(war, -1); assert(char.mine.WARRIOR == "W"); T.combat = false

-- A ConvrgeForever row wins over the same player's PallyPower one
T.fire("CHAT_MSG_ADDON", "CVRGE", "1:bless:7:1:1:!:MWK:WARRIORK", "PARTY", "Zed Light"); T.run(3)
Hear("SELF 707010nnnnnn@2nnnnnnnn"); assert(not row.name:GetText():find("PallyPower", 1, true))

-- Blocked in a raid: said in the window, sent once it opens again
n = Sent("SELF "); T.locked = true; Hear("REQ"); assert(Sent("SELF ") == n and win.locked:IsShown())
T.locked = false; T.run(8); assert(Sent("SELF ") == n + 1 and not win.locked:IsShown())

-- Switched off: silent and deaf. The group's gone: so is what its leader set.
f:SetOpt("pallypower", false); T.run(5); n = Sent(""); Hear("REQ"); assert(Sent("") == n); f:SetOpt("pallypower", true); T.run(8)
assert(char.led); T.grouped = false; T.fire("GROUP_LEFT"); T.run(3); assert(not char.led and char.mine.WARRIOR == "W")
