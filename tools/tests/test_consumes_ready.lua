-- before: T_CLASS = "PRIEST"; T.class = "PRIEST"; ConvrgeForeverDB = { modules = { consumes = true } }; C_Item.GetItemCount = function(...) return T.Count(...) end
-- Raid Ready: what the kit lacks and where it is, with every other module off.
local CF = CF_NS
local bags, all, auras = {}, {}, {}
T.Count = function(id, bank) return (bank and all[id] or bags[id]) or 0 end
C_UnitAuras.GetPlayerAuraBySpellID = function(id) return auras[id] and { expirationTime = auras[id] } end
local wear = {}
GetInventoryItemDurability = function(slot) if wear[slot] then return wear[slot], 100 end end
local place = { "Durotar", "none", 1 }
GetInstanceInfo = function() return place[1], place[2], 0, "", 0, 0, false, place[3] end
T.fire("PLAYER_LOGIN"); T.run(1)
local M, f = CF.modules.consumes, CF:Feature("consumes", "raidReady")
local R = M.Ready
local FLASK, POT = 13512, 13457
assert(CF.CONSUMES.ITEMS[FLASK].aura and CF.CONSUMES.ITEMS[POT])
M.char.kit = { preset = "shadow", version = CF.CONSUMES.VERSION, edited = true, items = {
    { ids = { FLASK }, want = 2 }, { ids = { POT, 999001 }, want = 5 } } }
M.db.prices[POT] = { unit = 10000, t = 1 }
local function Line(id) local lines, missing, unknown = R.Lines(f); for _, l in ipairs(lines) do if l.item == id or l.name == id then return l, missing, unknown end end return nil, missing, unknown end

-- Off: nothing opens, and it says how to switch it on
SlashCmdList.CONVRGEFOREVER("ready")
assert(T.printed[#T.printed]:find("switch Raid Ready on", 1, true), T.printed[#T.printed])
f:Set(true); T.run(1)
assert(not R.Shown())

-- Where it is: bags, bank, to buy with a price; alternatives count together
bags[POT], all[POT] = 1, 2; bags[999001], all[999001] = 1, 1
local l = Line(POT)
assert(l.state == "bad" and l.value == "2/5" and l.sub:find("1 in bank", 1, true) and l.sub:find("2 to buy, ", 1, true), l.sub)
l = Line(FLASK); assert(l.state == "bad" and l.sub:find("Buff missing", 1, true) and l.sub:find("2 to buy", 1, true) and not l.sub:find("buy,"), l.sub)
auras[17628], bags[FLASK], all[FLASK] = 0, 0, 2
l = Line(FLASK); assert(l.state == "there" and l.sub == "2 in bank", l.sub)
bags[FLASK] = 2; assert(not Line(FLASK), "nothing left to say")
f:SetOpt("show", "ALL"); assert(Line(FLASK).state == "ok"); f:SetOpt("show", "MISSING")

-- Mail: only what was seen, without cash on delivery, and not once it ran out
local clock = 1000000
time = function() return clock end
date = os.date
local inbox = {}
GetInboxNumItems = function() return #inbox, #inbox end
GetInboxHeaderInfo = function(i) return nil, nil, "x", "y", 0, inbox[i].cod or 0, inbox[i].days, 1 end
GetInboxItem = function(i, a) if a == 1 then return "x", inbox[i].id, 1, inbox[i].n end end
T.fire("MAIL_INBOX_UPDATE"); assert(not M.char.mail, "not at a mailbox")
T.fire("MAIL_SHOW"); assert(not M.char.mail, "empty until the server answers")
inbox = { { id = POT, n = 2, days = 2 }, { id = POT, n = 9, days = 2, cod = 5 }, { id = SECRET, n = 1, days = SECRET } }
T.fire("MAIL_INBOX_UPDATE"); T.fire("MAIL_CLOSED"); T.run(3)
l = Line(POT); assert(l.state == "there" and l.sub == "1 in bank, 2 in mail, last seen", l.sub)
clock = clock + 3 * 86400; assert(Line(POT).sub:find("2 to buy"), "run out"); clock = clock - 3 * 86400

-- A buff that's hidden is unknown, never missing; so is one that ran out unseen
f:SetOpt("show", "ALL")
auras = {}; T.restricted = 1
local _, unknown
l, _, unknown = Line(FLASK); assert(l.state == "unknown" and l.sub == "Buff unknown" and unknown == 1, l.sub)
T.restricted = nil; auras[17628] = GetTime() + 30; Line(FLASK); T.restricted = 1
assert(Line(FLASK).state == "unknown", "on when last seen isn't on now"); T.run(40)
assert(Line(FLASK).state == "unknown", "past its time isn't missing")
T.restricted = nil; auras[17628] = nil; assert(Line(FLASK).state == "bad"); auras[17628] = 0
f:SetOpt("show", "MISSING")

-- Gear
wear = { [1] = 0, [5] = 30, [7] = 90 }
l = Line("Gear"); assert(l.state == "bad" and l.sub == "1 broken, 1 under 40%" and l.value == "0%", l.sub)
f:SetOpt("durability", 20); assert(Line("Gear").sub == "1 broken")
wear = { [7] = SECRET }; assert(not Line("Gear")); wear = {}

-- The window: by hand, at a ready check and on entering, not in combat
local Up = R.Shown
SlashCmdList.CONVRGEFOREVER("ready"); assert(Up())
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not Up())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(Up(), "opened by hand: back after the fight")
SlashCmdList.CONVRGEFOREVER("ready"); assert(not Up())
T.fire("READY_CHECK", SECRET, SECRET); assert(Up())
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not Up(), "opened by itself: gone")
T.combat = true; T.fire("READY_CHECK"); assert(not Up()); T.combat = false
T.fire("READY_CHECK"); assert(Up()); T.run(70); assert(not Up(), "closes again")
-- A lasting one closes when all is there
T.fire("READY_CHECK"); bags[POT] = 9; T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(Up()); T.run(5); assert(not Up())
T.fire("READY_CHECK"); assert(not Up(), "nothing missing, nothing to show")
bags[POT] = 0
place = { "Onyxia's Lair", "raid", 249 }
T.fire("PLAYER_ENTERING_WORLD", false, true); T.run(6); assert(not Up(), "a reload isn't entering")
T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(6); assert(Up())
assert(Line(16309), "the raid's extras too")
assert(Line(16309).sub:find("to get", 1, true) or Line(16309).sub:find("to buy", 1, true))
R.Close(); T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(6); assert(not Up(), "not after every wipe")
place = { "Stratholme", "party", 329 }
T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(6); assert(not Up())
f:SetOpt("dungeons", true); T.fire("PLAYER_ENTERING_WORLD", false, false); T.run(6); assert(Up())
f:Set(false); assert(not Up())
T.fire("READY_CHECK"); assert(not Up())
CF.Open("consumes", "ready")
