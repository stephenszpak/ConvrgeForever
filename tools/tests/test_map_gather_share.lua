-- before: ConvrgeForeverDB = { modules = { map = true, gold = false, fishing = false } }
-- Sharing gathered spots: as text, and live with guild and group.
local clock = 1000000
GetServerTime = function() return clock end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD"); T.run(2)
local CF, M = CF_NS, CF_NS.Map
local A, S, N, db = M.Gather, M.Gather.Share, M.Nodes, CF_NS.db.map
local log, live = CF:Feature("map", "gatherLog"), CF:Feature("map", "gatherShare")
T.map, T.pos = 1411, { 0.5, 0.5 }
local ALL = { herb = true, ore = true, pool = true, chest = true, crate = true }
local function Got(name) local node = N.Get(name); A.Got(name, node and node.kind or "other", node) end
log:Set(true); log:SetOpt("other", true)
Got("Peacebloom"); T.pos = { 0.52, 0.5 }; Got("Peacebloom"); Got("Copper Vein"); Got("Old Boot")
local own = db.gathered[1].Peacebloom[1]
assert(#A.Own() == 4)

-- As text: the exact places, and nothing nobody else knows
local set, count = S.Pick("zone", ALL); assert(count == 3, count)
assert(select(2, S.Pick("zone", { ore = true })) == 1 and select(2, S.Pick("continent", ALL)) == 3 and select(2, S.Pick("all", {})) == 0)
T.map = 1429; assert(select(2, S.Pick("zone", ALL)) == 0, "another zone"); T.map = 1411
local text = S.Text(set)
local t = assert(S.Read(text)); assert(t.by == "Tester" and t.count == 3)
local new, had = S.Count("Dora Dane", t.set); assert(new == 0 and had == 3, "all mine already")
assert(select(2, S.Read("rubbish")):find("aren't") and select(2, S.Read(text:sub(1, -9))):find("damaged"))

-- Somebody else's
local function Three(v) local d, out = "0123456789abcdefghijklmnopqrstuvwxyz", ""; v = v + 23328
    for _ = 1, 3 do local r = v % 36; out = d:sub(r + 1, r + 1) .. out; v = (v - r) / 36 end; return out end
local function At(...) local out = ""; for _, v in ipairs({ ... }) do out = out .. Three(v) end; return out end
local on, ow = own:match("^(%-?%d+):(%-?%d+)"); on, ow = tonumber(on), tonumber(ow)
local function Text(by, spots) return CF.Profiles.Pack("CFGATHER1", { by = by, spots = spots }) end
assert(not S.Read(Text("Eve", { [1] = "Fake Flower=" .. At(1, 1) })), "a name nobody knows")
assert(not S.Read(Text("Eve", { [1] = "Peacebloom=" .. At(22000, 1) })), "off the world")
assert(not S.Read(Text("Eve", { [77] = "Peacebloom=" .. At(1, 1) })), "no such continent")
assert(not S.Read(Text("Eve", { [1] = "Peacebloom=abc" })) and not S.Read(Text("|:", { [1] = "Peacebloom=" .. At(1, 1) })))
t = S.Read(Text("Do|cra: Dane", { [1] = "Fake=" .. At(1, 1) .. ";Peacebloom=" .. At(on + 5, ow, on + 300, ow, on + 306, ow) .. ";Silverleaf=" .. At(on - 33, ow + 7) }))
assert(t.by == "Docra Dane" and t.count == 4 and t.bad == 1, t.by)
t.by = "Dora Dane"
new, had = S.Count(t.by, t.set); assert(new == 2 and had == 2 and #A.Shared() == 0, "mine, and two at one place, count once")
S.Add(t.by, t.set)
assert(#A.Shared() == 2 and #A.Own() == 4 and db.gathered[1].Peacebloom[1] == own, "never among my own")
assert(db.sharedSpots[1].Silverleaf[1] == ("%d:%d:0:Dora Dane"):format(on - 33, ow + 7), db.sharedSpots[1].Silverleaf[1])
assert(S.Count(t.by, t.set) == 0)
assert(select(2, S.Pick("all", ALL)) == 3, "theirs aren't sent on")

-- On the map: said whose, and hidden with a switch
T.OpenMap(1411)
local function Pins()
    local out = {}
    for _, f in ipairs(T.frames) do if f._parent and f._parent._parent == WorldMapFrame:GetCanvas() and f.icon and f:IsVisible() then out[#out + 1] = f end end
    return out
end
log:SetOpt("size", 6)
local with, said = #Pins(), nil
for _, p in ipairs(Pins()) do p.OnTip(p, { AddLine = function(_, x) if x == "Shared by Dora Dane" then said = p end end }) end
assert(said, "shared by whom")
log:SetOpt("shared", false); assert(#Pins() < with); log:SetOpt("shared", true); assert(#Pins() == with)
-- What I gather there is mine from then on
T.pos = { M.ToMap(1411, 1, on - 33, ow + 7) }; Got("Silverleaf")
assert(#A.Shared() == 1 and not db.sharedSpots[1].Silverleaf and #A.Own() == 5)
-- The loop goes there too
local farm = CF:Feature("map", "farm")
farm:Set(true); farm:SetOpt("known", false); farm:SetOpt("mine", false)
N.Mine = function() return true end
A.Farm.Start(); T.run(1); local stops = #A.Farm.run.stops
farm:SetOpt("shared", false); T.run(1); assert(#A.Farm.run.stops == stops - 1, "with theirs one more")
farm:Set(false)

-- The window: look first, then add
SlashCmdList.CONVRGEFOREVER("gather"); local w = ConvrgeForeverGatherShare
assert(w:IsShown() and #w.list.data == 1 and w.list.data[1].title == "Dora Dane")
w.paste:GetScript("OnClick")(w.paste)
ConvrgeForeverTextBox.edit:SetText(Text("Emil Eck", { [1] = "Copper Vein=" .. At(500, 500) .. ";Peacebloom=" .. At(on, ow) }))
ConvrgeForeverTextBox.ok:GetScript("OnClick")(ConvrgeForeverTextBox.ok)
assert(#A.Shared() == 1 and w.add:IsShown() and w.hint:GetText():find("Emil Eck: 1 new, 1 you already have"), w.hint:GetText())
w.add:GetScript("OnClick")(w.add); assert(#A.Shared() == 2 and #w.list.data == 2 and not w.add:IsShown())
S.Clear("Emil Eck"); assert(#A.Shared() == 1 and #w.list.data == 1)
S.Clear(); assert(not db.sharedSpots and #A.Own() == 5); w:Hide()

-- Live
IsInGuild = function() return true end
local home
IsInGroup = function(kind) return home ~= nil and (kind or home) == home end
IsInRaid = function() return false end
C_FriendList = C_FriendList or {}; C_FriendList.IsIgnored = function(who) return who == "Igor Ill" end
local id = 0
local function Hear(topic, body, from, channel)
    id = id + 1
    local parts = math.max(1, math.ceil(#body / 200))
    for i = 1, parts do T.fire("CHAT_MSG_ADDON", "CVRGE", ("1:%s:%d:%d:%d:%s"):format(topic, id, i, parts, body:sub(i * 200 - 199, i * 200)), channel or "GUILD", from or "Dora-Dane") end
end
local function Sent(topic, channel)
    local out, buf = {}, {}
    for _, m in ipairs(T.sent or {}) do
        local what, part, parts, body = m[2]:match("^1:(%w+):%d+:(%d+):(%d+):(.*)$")
        assert(m[3] ~= "WHISPER")
        if what == topic and m[3] == (channel or "GUILD") then
            buf[#buf + 1] = body
            if part == parts then out[#out + 1] = table.concat(buf); buf = {} end
        end
    end
    return out
end
Hear("gathnew", "1;1;Peacebloom=" .. At(500, 500)); Hear("gathhave", "1?;"); T.run(90)
assert(not T.sent and #A.Shared() == 0, "off: nothing sent, nothing kept")
live:Set(true)
T.pos = { 0.6, 0.6 }; Got("Peacebloom"); Got("Old Boot"); Got("Copper Vein"); Got("Peacebloom"); T.run(8)
local sent = Sent("gathnew"); assert(#sent == 1 and sent[1]:match("^1;1;Copper Vein=%w%w%w%w%w%w;Peacebloom=%w%w%w%w%w%w$"), sent[1])
home = 2; Got("Peacebloom"); T.pos = { 0.61, 0.6 }; Got("Silverleaf"); T.run(8)
assert(#Sent("gathnew") == 2 and #Sent("gathnew", "PARTY") == 0, "only new spots, and not to strangers' groups")
home = 1; T.pos = { 0.62, 0.6 }; Got("Silverleaf"); T.run(8); assert(#Sent("gathnew", "PARTY") == 1)
Hear("gathnew", "1;1;Peacebloom=" .. At(500, 500)); assert(#A.Shared() == 1 and A.Shared()[1].by == "Dora Dane" and A.Shared()[1].last == clock)
for _, bad in ipairs({ "1;1;Peacebloom=" .. At(600, 21000), "1;9;Peacebloom=" .. At(600, 600), "1;1;Nope=" .. At(600, 600), "1;1;Peacebloom=zz", "junk", "1;1;" }) do Hear("gathnew", bad) end
Hear("gathnew", "1;1;Peacebloom=" .. At(600, 600), "Igor Ill"); Hear("gathnew", "1;1;Peacebloom=" .. At(600, 600), "Stranger", "WHISPER")
Hear("gathnew", "1;1;Peacebloom=" .. At(600, 600), "Tester"); assert(#A.Shared() == 1, "none of these")
live:SetOpt("herb", false); Hear("gathnew", "1;1;Peacebloom=" .. At(600, 600)); assert(#A.Shared() == 1); live:SetOpt("herb", true)
for i = 1, 80 do Hear("gathnew", "1;1;Peacebloom=" .. At(-1000 - i * 40, 600), "Flo Od") end
assert(#A.Shared() == 61, "no floods: " .. #A.Shared()); S.Clear("Flo Od")

-- Asked for mine: what I have, then the lists somebody wants, whole
T.sent = nil; home = nil
Hear("gathhave", "1?;"); T.run(90)
local have = Sent("gathhave"); assert(#have == 1 and have[1]:match("^1;1h%w%w:%x+"), have[1])
assert(#Sent("gathask") == 0, "nobody clicked")
local cells = {}
for cell in have[1]:gmatch("(1%a%w%w):") do cells[#cells + 1] = cell end
Hear("gathask", "1;Somebody Else;" .. table.concat(cells, ",")); T.run(30); assert(#Sent("gathlist") == 0)
Hear("gathask", "1;Tester;" .. table.concat(cells, ",")); T.run(60)
local lists = Sent("gathlist"); assert(#lists == #cells, "all of them, one after another: " .. #lists .. "/" .. #cells)

-- And I ask: only for what I don't have; a second time for nothing
db.gathered = nil
S.Clear(); for i = #A.Own(), 1, -1 do table.remove(A.Own(), i) end
T.sent = nil; S.Sync(); T.run(2)
assert(Sent("gathhave")[1] == "1?;", Sent("gathhave")[1])
Hear("gathhave", have[1]); T.run(5)
local ask = Sent("gathask"); assert(#ask == 1 and ask[1]:match("^1;Dora Dane;") and select(2, ask[1]:gsub(",", "")) == #cells - 1, ask[1])
Hear("gathlist", (lists[1]:gsub(";%x+;", ";abc;", 1))); assert(#A.Shared() == 0, "not what the hash says")
for _, l in ipairs(lists) do Hear("gathlist", l) end
assert(#A.Shared() == 8 and #A.Own() == 0, "all eight: " .. #A.Shared())
T.run(200); S.Sync(); T.run(1); T.sent = nil; Hear("gathhave", have[1]); T.run(5); assert(#Sent("gathask") == 0, "nothing new")
live:Set(false)
assert(#A.Shared() == 8)
T.ShutMap()
