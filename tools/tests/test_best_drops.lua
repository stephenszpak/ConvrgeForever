-- before: ConvrgeForeverDB = { modules = { best = true } } T_CLASS = "MAGE"; T.class = "MAGE"
-- Word of a drop you want: from a roll, from loot, from a link; once; and for the roll bars.
local CF = CF_NS
local X, L = CF.Best, CF.Loot
local want, judged, place = {}, {}, {}
X.Wanted = function(id) return want[id] end
X.Describe = function(l) local id = X.ItemID(l); return id and id < 1000 and { id = id, name = "Thing " .. id, slot = 1 } or nil end
X.Item = X.Describe
local fighting
X.Judge = function(link, _, known) fighting = known; return judged[X.ItemID(link)] or false end
X.Place = function(id) return place[id] end
X.Have = function() return false end
X.Picks = function() end
local alerts, said = {}, {}
CF.Alerts.Show = function(a) alerts[#alerts + 1] = a end
CF.Print = function(t) said[#said + 1] = t end
local function Link(id) return ("|cffa335ee|Hitem:%d:0|h[Thing %d]|h|r"):format(id, id) end
GetLootRollItemLink = function(roll) return roll < 100 and Link(roll) or nil end
UnitGUID = function(u) return u == "player" and "Player-1-1" or nil end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
want[1] = "On your wishlist (Neck)"
assert(L.Wanted(1) == nil, "nothing while it's off")
T.fire("START_LOOT_ROLL", 1, 60000); assert(#alerts == 0)
local f = CF:Feature("best", "dropAlert")
f:Set(true); assert(f.active)
T.fire("START_LOOT_ROLL", 1, 60000)
assert(#alerts == 1 and alerts[1].text == "Thing 1: On your wishlist (Neck), up for a roll" and #said == 0, alerts[1] and alerts[1].text)
assert(L.Wanted(1) == "On your wishlist (Neck)")
-- Looted a moment later: no second word
local function Loot(id, who, guid) T.fire("CHAT_MSG_LOOT", who .. " receives loot: " .. Link(id) .. ".", who, "", "", who, "", 0, 0, "", 0, 0, guid) end
Loot(1, "Anna Reed", "Player-1-2"); assert(#alerts == 1)
T.run(130, 10); Loot(1, "Anna Reed", "Player-1-2"); assert(#alerts == 2 and alerts[2].text:find("looted by Anna Reed"), alerts[2] and alerts[2].text)
-- Not on the list: by place, by gain, and not when it can't be used, is worn, or gives nothing
judged[2] = { gain = 5, percent = 1 }; place[2] = 2; Loot(2, "Anna Reed", "Player-1-2"); assert(alerts[3].text:find("#2 for this slot"))
judged[3] = { gain = 5, percent = 4.2 }; place[3] = 9; Loot(3, "Me", "Player-1-1"); assert(alerts[4].text:find("%+4%.2%% upgrade, you got it"), alerts[4].text)
judged[4] = { gain = 5, percent = 1 }; judged[5] = { why = "plate" }; judged[6] = { worn = true, gain = 9, percent = 9 }; judged[7] = { gain = -2, percent = -1 }; place[7] = 1
for i = 4, 8 do Loot(i, "Anna Reed", "Player-1-2") end
assert(#alerts == 4, #alerts)
Loot(5000, "Anna Reed", "Player-1-2"); assert(#alerts == 4, "not gear")
-- Links: of others only, several in a line, and nothing hidden
want[10], want[11] = "On your list (Head)", "On your list (Feet)"
T.fire("CHAT_MSG_RAID", "mine " .. Link(10), "Me", "", "", "", "", 0, 0, "", 0, 0, "Player-1-1"); assert(#alerts == 4)
f:SetOpt("chat", true)
T.fire("CHAT_MSG_RAID_LEADER", Link(10) .. " and " .. Link(11), "Bob Hill", "", "", "", "", 0, 0, "", 0, 0, "Player-1-9")
assert(#alerts == 6 and alerts[5].text:find("linked by Bob Hill") and #said == 2 and said[1]:find("|Hitem:10"))
T.fire("CHAT_MSG_RAID", "no links here", "Bob Hill", "", "", "", "", 0, 0, "", 0, 0, "Player-1-9"); assert(#alerts == 6)
-- In combat only what was worked out before is asked for
T.combat = true; want[12] = nil; Loot(12, "Anna Reed", "Player-1-2"); assert(fighting == true); T.combat = false
-- A roll the game hasn't loaded yet doesn't trip it
T.fire("START_LOOT_ROLL", 200, 60000); T.run(1)
f:SetOpt("bars", false); assert(L.Wanted(1) == nil); f:SetOpt("bars", true)
f:SetOpt("rank", 0); f:SetOpt("gain", 0); assert(L.Wanted(2) == nil and L.Wanted(3) == nil and L.Wanted(1))
for _, o in ipairs(f.options) do if o.kind == "button" then o.click(f) end end
assert(alerts[#alerts].text:find("Choker of the Fire Lord"))
f:Set(false); assert(L.Wanted(1) == nil); local n = #alerts; T.fire("START_LOOT_ROLL", 10, 60000); assert(#alerts == n)
