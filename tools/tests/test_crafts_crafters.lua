-- before: ConvrgeForeverDB = { modules = { crafts = true, stash = false } }
-- Who can make what: your characters, the guild, and requests.
local CF = CF_NS
local K, C = CF.Crafts, CF.Crafts.Crafters
-- Lists as text
assert(C.Pack({ 5, 3, 4, 100, 9, 101 }) == "3 +2 4 2j +1", C.Pack({ 5, 3, 4, 100, 9, 101 }))
local s, n = C.Unpack("3 +2 4 2j +1"); assert(n == 6 and s[3] and s[5] and s[9] and s[101] and not s[6])
assert(not C.Unpack("3;4") and not C.Unpack("+zzz") and not C.Unpack("zzzzzzz") and not C.Unpack("0") and C.Unpack(""))

local function R(id, line, name, item, learn, scroll) return { id = id, line = line, name = name, item = item, makes = 1, learn = learn, reagents = { { 1, 2 }, { 2, 4 } }, sources = scroll and { { kind = "drop", item = scroll } } or {} } end
local ALL = { R(501, 197, "Linen Belt", 601, 10), R(502, 197, "Silk Robe", 602, 150, 702), R(503, 197, "Moon Hat", 603, 200, 703), R(504, 171, "Swift Potion", 604, 50) }
local ranks, known = { [197] = { 160, 225, 0 } }, { [501] = true, [502] = true }
K.Get = function(id) for _, r in ipairs(ALL) do if r.id == id then return r end end end
K.List = function(line) local t = {}; for _, r in ipairs(ALL) do if r.line == line then t[#t + 1] = r end end; return t end
K.ByItem = function(id) local t = {}; for _, r in ipairs(ALL) do if r.item == id then t[#t + 1] = r end end; return t end
K.Known = function(id) return known[id] or false end
K.Rank = function(line) if ranks[line] then return unpack(ranks[line]) end end
K.Mine = function() local t = {}; for line in pairs(ranks) do t[#t + 1] = line end; return t end
K.Seen = function(line) return ranks[line] ~= nil end
K.Have = function() return 3, 0, 0 end
K.LineName = function(line) return line == 197 and "Tailoring" or line == 171 and "Alchemy" or "Other" end
GetProfessions = function() return 1 end
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, id > 700 and id < 800 and 9 or 7, 0 end
local hooks = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) if kind == 0 then hooks[#hooks + 1] = fn end end
rawset(Enum, "TooltipDataType", { Item = 0 })
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local rs = CF.Ruleset()
local db = CF.db.crafts
db.crafters = { ["Anna-" .. rs] = { name = "Anna", realm = rs, faction = "Horde", class = "MAGE", lines = { [197] = { rank = 210, max = 300, ids = C.Pack({ 501 }) } } },
    ["Bob-Else"] = { name = "Bob", realm = "Else", faction = "Horde", lines = { [197] = { rank = 300, max = 300, ids = C.Pack({ 501, 502, 503 }) } } } }
CF.db.played = CF.db.played or {}
CF.db.played.sheets = { ["Cleo-" .. rs] = { name = "Cleo", realm = rs, faction = "Horde", skills = { { name = "Tailoring", rank = 220, max = 300 } } } }

local alts, guild, orders = CF:Feature("crafts", "altRecipes"), CF:Feature("crafts", "guildCrafters"), CF:Feature("crafts", "craftOrders")
alts:Set(true); T.run(4)
assert(db.crafters["Tester-" .. rs].lines[197].ids == C.Pack({ 501, 502 }))
local lines
local tt = { AddLine = function(_, x) lines[#lines + 1] = x end, AddDoubleLine = function() end, HookScript = function() end }
local function Tip(id) lines = {}; for _, fn in ipairs(hooks) do fn(tt, { id = id }) end; return table.concat(lines, "|") end
assert(Tip(601) == "Made by: you, Anna", Tip(601)); assert(Tip(604) == "" and Tip(5) == "")
assert(Tip(703) == "Can be learned by: Anna (Tailoring 210), Cleo (Tailoring 220, recipes not scanned yet)|Later: you (Tailoring 160, needs 200)", Tip(703))
assert(Tip(702):find("Known by: you"))
alts:SetOpt("all", true); assert(Tip(603) == "Made by: Bob", Tip(603)); alts:SetOpt("all", false); assert(Tip(603) == "")
SlashCmdList.CONVRGEFOREVER("crafters linen"); local w = ConvrgeForeverCrafters
assert(w:IsShown() and #w.list.data == 3 and w.list.data[1].cols[3]:find("Tester"))
w.box:SetText("moon"); assert(#w.list.data == 3 and w.list.data[1].cols[3]:find("Tester") and w.list.data[1].cols[3]:find("needs more"))
w.box:SetText("nothing like it"); assert(#w.list.data == 0); w.box:SetText(""); assert(#w.list.data == 3)

-- The guild
local members = { { "Dora Dane", true, "PRIEST" }, { "Emil Eck", false, "ROGUE" }, { "Tester", true, "SHAMAN" } }
IsInGuild = function() return true end
GetGuildInfo = function() return "Crew" end
GetNumGuildMembers = function() return #members end
GetGuildRosterInfo = function(i) local m = members[i]; return m[1], "", 1, 60, "", "", "", "", m[2], 0, m[3] end
Ambiguate = function(x) return x end
local function Sent(topic) local t = {}; for _, m in ipairs(T.sent or {}) do if m[2]:match("^1:(%w+)") == topic then t[#t + 1] = m[2]:match("^1:%w+:%d+:%d+:%d+:(.*)$"); assert(m[3] == "GUILD") end end; return t end
local id = 0
local function Get(topic, text, from, channel) id = id + 1; T.fire("CHAT_MSG_ADDON", "CVRGE", ("1:%s:%d:1:1:%s"):format(topic, id, text), channel or "GUILD", from or "Dora-Dane") end
Get("crafters", "1?;197:300:abc"); T.run(60); assert(not T.sent and not db.guild, "off: nothing sent, nothing kept")
guild:Set(true); T.run(40)
local said = Sent("crafters"); assert(#said == 1 and said[1]:match("^1%?;197:160:%w+$"), said[1])
local ids = C.Pack({ 503, 504 })
local function Hash(t) local h = 7; for i = 1, #t do h = (h * 31 + t:byte(i)) % 1073741789 end; local d, o = "0123456789abcdefghijklmnopqrstuvwxyz", ""; repeat local r = h % 36; o = d:sub(r + 1, r + 1) .. o; h = (h - r) / 36 until h == 0; return o end
Get("crafters", "1;197:300:" .. Hash(ids)); T.run(12)
assert(Sent("craftask")[1] == "1;Dora Dane;197", tostring(Sent("craftask")[1]))
Get("craftlist", "1;197;300;zzz;" .. ids); Get("craftlist", ("1;197;300;%s;%s"):format(Hash(ids), ids), "Stranger"); Get("craftlist", ("1;197;300;%s;%s"):format(Hash(ids), ids), nil, "PARTY")
local store = db.guild["Crew-" .. rs]
assert(not store["dora dane"].lines[197] and not store.stranger, "a wrong sum, a stranger, not from the guild")
Get("craftlist", ("1;197;300;%s;%s"):format(Hash(ids), ids))
assert(store["dora dane"].lines[197].ids == C.Pack({ 503 }), "only recipes of that profession")
Get("crafters", "1;999:300:abc"); Get("crafters", "1;197:9999:abc"); Get("crafters", "garbage"); Get("craftask", "1;;"); assert(store["dora dane"].lines[197])
assert(Tip(603) == "In your guild: Dora Dane (online)", Tip(603))
T.run(120); assert(#Sent("craftask") == 1, "asked once")
Get("craftask", "1;Tester;197"); T.run(15); local l = Sent("craftlist"); assert(#l == 1 and l[1]:find(C.Pack({ 501, 502 }), 1, true))
Get("craftask", "1;Tester;197"); T.run(15); assert(#Sent("craftlist") == 1, "not again right away")
Get("crafters", "1?;", "Emil Eck"); T.run(90); assert(#Sent("crafters") == 2, "a newcomer gets an answer")
known[503] = true; K.Changed(); T.run(150); assert(#Sent("crafters") == 3, "a new recipe is news"); known[503] = nil
local told
ChatFrameUtil = { SendTellWithMessage = function(who, text) told = who .. ": " .. text end }
C.Open("moon hat"); for _, row in ipairs(w.list.data) do if row.onClick then row.onClick() end end
assert(told and told:find("^Dora Dane: Hi! Could you make ") and told:find("603"), told)
-- The game's own list
C_TradeSkillUI = { IsGuildTradeSkillsEnabled = function() return true end }
C_GuildInfo = { QueryGuildMembersForRecipe = function(line, r) T.asked = line .. ":" .. r end, GuildRoster = function() end }
w:Refresh(); assert(w.game:IsShown()); w.game:Click(); assert(T.asked == "197:503")
GetGuildRecipeInfoPostQuery = function() return 197, 503, 1 end
GetGuildRecipeMember = function() return "Fred", "Fred Fox", "MAGE", true end
T.fire("GUILD_RECIPE_KNOWN_BY_MEMBERS"); assert(w.list.data[#w.list.data].cols[3]:find("Fred"))
local count = #T.sent; guild:Set(false); Get("crafters", "1?;197:300:abc"); T.run(120); assert(#T.sent == count and not Tip(603):find("guild"))

-- Requests
orders:Set(true)
local r, k, many = C.Request("hey can you make 2x linen belt?"); assert(r.id == 501 and k and many == 2)
assert(not C.Request("i like my linen belt") and not C.Request("can you make a moon hat?"), "no question, or not known")
r, k = C.Request("|cffffffff|Hitem:603:0:0|h[Moon Hat]|h|r"); assert(r.id == 503 and not k)
T.fire("CHAT_MSG_WHISPER", SECRET, SECRET); T.fire("CHAT_MSG_WHISPER", "|Hitem:603|h[Moon Hat]|h", "Dora Dane"); assert(not ConvrgeForeverCraftOrder)
local price = { [1] = 100, [2] = 50 }
CF.Items.AddPrices("t", function(i) return price[i] end)
K.Cost = function(rec, x) local sum, no = 0, {}; for _, g in ipairs(rec.reagents) do if price[g[1]] then sum = sum + price[g[1]] * g[2] * x else no[#no + 1] = g[1] end end; return sum, no end
T.fire("CHAT_MSG_WHISPER", "can you craft Silk Robe please?", "Dora Dane")
local card = ConvrgeForeverCraftOrder
assert(card:IsShown() and card.title:GetText():find("Silk Robe") and card.tip:GetText() == "Tip: 0g 0s 40c (10% of 0g 4s 0c)", card.tip:GetText())
price[2] = nil; orders:SetOpt("percent", 50); assert(card.tip:GetText():find("at least 0g 1s 0c") and card.tip:GetText():find("1 without a price"))
price[1] = nil; orders:SetOpt("tip", "PERCENT"); assert(card.tip:GetText():find("no known price"))
card.chat:Click(); assert(told == "Dora Dane: For Silk Robe: 2x Item 1, 4x Item 2", told)
card.close:Click(); assert(not card:IsShown())
UnitName = function(u) if u == "NPC" then return "Dora Dane" elseif u == "player" then return "Tester" end end
GetTradeTargetItemInfo = function(i) if i == 1 then return "x", 1, 5, 1, true, nil, 2 end return nil, nil, 0, 0, nil, nil, 0 end
T.fire("TRADE_SHOW"); assert(card:IsShown() and card.rows[2]:GetText():find("in the trade 5"))
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); assert(not card:IsShown()); T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(card:IsShown())
orders:Set(false); assert(not card:IsShown())
CF.Open("crafts", "crafters")
