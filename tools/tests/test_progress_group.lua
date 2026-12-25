-- before: ConvrgeForeverDB = { modules = { progress = true } }
-- Group XP: what's sent, how often, what's believed, and what's shown.
local CF = CF_NS
local group, raid, level, xp, rested = {}, false, 20, 500, 0
local function Person(unit)
    if unit == "player" then return { "Tester", nil, level } end
    return group[tonumber((unit:match("^party(%d)$") or unit:match("^raid(%d+)$")))]
end
UnitName = function(u) local p = Person(u); if p then return p[1], p[2] end end
UnitLevel = function(u) local p = Person(u); return p and p[3] or 0 end
UnitExists = function(u) return Person(u) ~= nil end
RegionalUniqueNamesEnabled = function() return true end
GetMaxPlayerLevel = function() return 60 end
UnitXP = function() return xp end
UnitXPMax = function() return 1000 end
GetXPExhaustion = function() return rested end
IsInGroup = function(c) return #group > 0 and c == nil end
IsInRaid = function() return raid end
GetNumGroupMembers = function() return #group + 1 end
T.sent = {}

T.fire("PLAYER_LOGIN")
local f = CF:Feature("progress", "groupXP")
local function Hear(text, sender, channel) T.fire("CHAT_MSG_ADDON", "CVRGE", "1:groupxp:5:1:1:" .. text, channel or "PARTY", sender) end
local function Last() return T.sent[#T.sent][2]:match("^1:groupxp:%d+:1:1:(.*)$") end

-- Off: nothing leaves, nothing shows.
group = { { "Anna", "Reed", 22 }, { "Anna", "Stone", 60 }, { "Bo", "Hill", 21 } }
T.fire("GROUP_ROSTER_UPDATE"); Hear("?22:1:1000:0", "Anna Reed"); T.run(30)
assert(#T.sent == 0)

-- Alone: no window. Joining: one message with ours that asks for theirs.
local saved = group
group = {}
f:Set(true)
local frame = f.window.frame
T.run(20); assert(#T.sent == 0 and not frame:IsShown())
group = saved
T.fire("GROUP_ROSTER_UPDATE"); T.fire("GROUP_ROSTER_UPDATE"); T.run(5)
assert(#T.sent == 1 and Last() == "?20:500:1000:0" and T.sent[1][3] == "PARTY", Last())
assert(frame:IsShown() and #f.window.rows == 4)
local function Row(i) return f.window.rows[i] end
assert(Row(1).label:GetText() == "20  Tester" and Row(1).value:GetText() == "50%")
assert(Row(2).label:GetText() == "22  Anna Reed" and not Row(2).sb:IsShown(), "no progress without a message")
assert(Row(3).value:GetText():find("top level"))

-- Only a real change is sent, and not more than one in ten seconds.
T.run(20); T.fire("PLAYER_XP_UPDATE"); xp = 502; T.fire("PLAYER_XP_UPDATE"); T.run(20)
assert(#T.sent == 1)
for i = 1, 40 do xp = 510 + i * 10; T.fire("PLAYER_XP_UPDATE"); T.run(0.5) end
assert(#T.sent >= 2 and #T.sent <= 4, "sent " .. #T.sent)
T.run(15); assert(Last() == "20:910:1000:0")
local n = #T.sent
Hear("?22:250:1000:100", "Anna-Reed"); T.run(20)
assert(#T.sent == n + 1, "answers when asked")
assert(Row(2).value:GetText():find("^25%%") and Row(2).sb:IsShown() and Row(2).extra:IsShown())

-- Locked messages wait
T.locked = true; xp = 950; T.fire("PLAYER_XP_UPDATE"); T.run(90); assert(#T.sent == n + 1)
T.locked = false; T.run(8); assert(#T.sent == n + 2 and Last() == "20:950:1000:0")

-- What isn't believed: nonsense, strangers, half a name that fits two, other channels
for _, bad in ipairs({ "", "junk", "22:2000:1000:0", "0:1:1000:0", "999:1:1000:0", "22:1:99999999999:0", "22:-1:1000:0", "22:1:1000:0:7", "22:1.5:1000:0" }) do
    Hear(bad, "Anna Reed")
end
Hear("22:900:1000:0", "Carl Vane"); Hear("22:900:1000:0", "Anna"); Hear("22:900:1000:0", "Anna Reed", "WHISPER")
T.run(1); assert(Row(2).value:GetText():find("^25%%"))
Hear("21:400:1000:0", "Bo"); T.run(1); assert(Row(4).value:GetText() == "40%", "a first name is enough when it fits one")
group[1][3] = 23; T.fire("UNIT_LEVEL", "party1"); T.run(1)
assert(Row(2).label:GetText() == "23  Anna Reed" and not Row(2).sb:IsShown(), "old level's progress is dropped")
for i = 1, 4 do Row(i)._scripts.OnEnter(Row(i)) end

-- Raids need their option
raid = true; T.fire("GROUP_ROSTER_UPDATE"); n = #T.sent; xp = 100; T.fire("PLAYER_XP_UPDATE"); T.run(100)
assert(#T.sent == n and not frame:IsShown())
f:SetOpt("raids", true); T.run(100); assert(#T.sent == n + 1 and T.sent[#T.sent][3] == "RAID" and frame:IsShown())
raid = false; T.fire("GROUP_ROSTER_UPDATE"); T.run(100)

-- Everyone at the top
level = 60; for _, p in ipairs(group) do p[3] = 60 end
T.fire("PLAYER_LEVEL_UP"); T.run(15); assert(Last() == "60:0:0:0" and not frame:IsShown())
f:SetOpt("hideTop", false); assert(frame:IsShown())
f:SetOpt("self", false); T.run(1); assert(not Row(4):IsShown())

-- Hidden names and levels
UnitName = function() return SECRET, SECRET end; UnitLevel = function() return SECRET end
T.fire("GROUP_ROSTER_UPDATE"); Hear("22:1:1000:0", "Anna Reed"); T.run(3); assert(frame:IsShown())

f:Set(false); n = #T.sent; assert(not frame:IsShown())
Hear("?22:1:1000:0", "Anna Reed"); T.fire("GROUP_ROSTER_UPDATE"); T.run(30); assert(#T.sent == n and not frame:IsShown())
