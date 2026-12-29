-- before: ConvrgeForeverDB = { modules = { bars = true } }; SLASH_SCRIPT9 = "/skript"
-- The macro library, builder and sharing: right text, nothing replaced or kept without a click.
local CF = CF_NS
local B, M, W, D = CF.Bars, CF.modules.bars, CF.W, CF.MacroLibrary
local L = B.Library

-- A spellbook: names stand for their IDs
local names = setmetatable({ [2457] = "Battle", [71] = "Defensive", [2458] = "Berserker", [355] = "Taunt" }, { __index = function(_, id) return "S" .. id end })
C_Spell.GetSpellName = function(id) return names[id] end
C_Spell.GetSpellTexture = function(id) return 1000 + id end
local known, level = {}, 60
UnitLevel = function() return level end
B.Spells = function()
    local t = {}
    for id in pairs(known) do t[#t + 1] = { id = id, name = names[id], icon = 1000 + id } end
    return t
end
T.fire("PLAYER_LOGIN")
local lib, build, share = CF:Feature("bars", "macroLibrary"), CF:Feature("bars", "macroBuilder"), CF:Feature("bars", "macroShare")
local function Entry(key) for _, e in ipairs(D.MACROS) do if e[1] == key then return e end end end
local confirm
W.Confirm = function(text, yes, fn) confirm = { text = text, yes = yes, fn = fn } end

-- Every macro: a short enough name, its spells listed, and nothing the checker objects to
local seen, all = {}, {}
for _, e in ipairs(D.MACROS) do
    assert(not seen[e[1]] and #e[3] <= 16 and #e[5] > 10, e[1]); seen[e[1]] = true
    for ids in e[4]:gmatch("{%l*:?([%d|]+)}") do
        for id in ids:gmatch("%d+") do assert(D.SPELLS[tonumber(id)], id); all[tonumber(id)] = true end
    end
end
for id in pairs(D.SPELLS) do assert(all[id], id .. " isn't used") end
known = all
GetNumShapeshiftForms = function() return 6 end
GetShapeshiftFormInfo = function(i) return 1, false, true, ({ 2457, 71, 2458, 5487, 768, 9634 })[i] end
C_MountJournal = { GetMountIDs = function() return { 1, 2, 3 } end, GetMountInfoByID = function(id)
    return "Horse" .. id, 1, 7, false, true, 1, id == 3, false, nil, false, id > 1
end }
lib:Set(true)
L.Open("library")
for _, e in ipairs(D.MACROS) do
    local m = L.Make(e)
    assert(not m.missing and #m.body <= 255 and not m.body:find("[{}?]"), e[1] .. "\n" .. m.body)
    for _, c in ipairs(L.Check(m.body)) do error(e[1] .. ": " .. c.text .. "\n" .. m.body) end
end
assert(L.Make(Entry("taunt")).body == "#showtooltip\n/cast [nostance:2] Defensive; [@mouseover,harm,nodead][] Taunt")
assert(L.Make(Entry("bash")).body:find("[noform:6] S9634; S5211", 1, true), "the better form")
assert(L.Make(Entry("mount")).body:find("Horse3", 1, true), "favorite first")

-- Not known yet
known, level = { [2457] = true, [5487] = true }, 20
L.Refresh()
assert(L.Make(Entry("charge")).missing == "not learned" and L.Make(Entry("pummel")).missing == "level 38")
assert(L.Make(Entry("whirlwind")).missing == "level 36" and L.Make(Entry("coldblood")).missing == "not learned")
assert(#L.LibraryRows(false, "") < #L.LibraryRows(true, "") and #L.LibraryRows(true, "berserker rage") == 2)
-- Long names: optional lines go, last first; the rest stays whole
names[1719] = ("x"):rep(170); names[2458] = ("y"):rep(40)
local m = L.Make(Entry("reckless"))
assert(#m.short == 1 and m.short[1] == "/use 14" and m.body:find("/use 13\n", 1, true) and #m.body <= 255)
names[1719], names[2458] = nil, "Berserker"

-- The builder
known, level = all, 60
build:Set(true); L.Open("builder")
local s = L.NewSpec()
assert(L.Build(s) == "" and #L.Problems(s) == 1)
s.what = "Renew"
assert(L.Build(s) == "#showtooltip\n/cast Renew" and #L.Problems(s) == 0)
s.who, s.side = { "mouseover", "target", "me" }, "friend"
assert(L.Build(s) == "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] Renew", L.Build(s))
s.side, s.combat, s.key, s.form, s.top, s.stop, s.attack = "", "combat", "mod:shift", "form:2", true, true, true
s.who[3] = ""
assert(L.Build(s) == "#showtooltip\n/stopcasting [combat,mod:shift,form:2]\n/startattack [harm,nodead,combat,mod:shift,form:2]\n/use [combat,mod:shift,form:2] 13\n"
    .. "/cast [@mouseover,exists,combat,mod:shift,form:2][combat,mod:shift,form:2] Renew", L.Build(s))
for _, c in ipairs(L.Check(L.Build(s))) do assert(c.kind == "note") end
s.what = ("z"):rep(80)
local body, dropped = L.Build(s)
assert(#body <= 255 and dropped[1] == "the tooltip line" and body:find("/stopcasting", 1, true))
s = L.NewSpec(); s.what, s.item, s.who, s.side = "Potion", 118, { "me", "target", "me" }, "enemy"
assert(L.Build(s):find("/use [@player]", 1, true) and L.Build(s):find("item:118", 1, true) and #L.Problems(s) == 3)
T.cursor = { "spell", 1, "spell", 355 }
L.TakeCursor()
assert(L.Spec().what == "Taunt" and not GetCursorInfo())

-- Checking
local function Kinds(text) local t = {}; for _, c in ipairs(L.Check(text)) do t[#t + 1] = c.kind end return table.concat(t, " ") end
assert(Kinds("/run x()") == "warn" and Kinds("/script x()") == "warn" and Kinds("/dump 1") == "warn" and Kinds("/console x 1") == "warn")
assert(Kinds("/click SomeFrame") == "warn" and Kinds("/click [mod] ActionButton3; EvilButton") == "warn" and Kinds("/click MultiBarLeftButton2") == "")
assert(Kinds("/gquit") == "warn" and Kinds("/say hi") == "warn" and Kinds("/xyz") == "warn" and Kinds("/2 hi") == "warn")
assert(Kinds("hello") == "bad" and Kinds("/cast [mod Taunt") == "bad" and Kinds("/cast [harmful] Taunt") == "bad" and Kinds("/cast[mod] Taunt") == "bad")
assert(Kinds("/cast !Taunt(Rank 1); Horse3") == "" and Kinds("/cast Nonsense") == "note" and Kinds("/use 13\n/use item:5") == "")
assert(Kinds("/castsequence reset=combat/10 Taunt, S100") == "" and Kinds("/cast [nomod:shift/ctrl,@Bob,channeling:Taunt] Taunt") == "")
assert(Kinds("/SKRIPT x()") == "warn", "the client's own language")
assert(Kinds(("/use 13\n"):rep(40)):find("^bad"))

-- Saving: asks before it replaces, keeps the old one, and what's saved is the player's
T.macros.account = { { "Mine", 7, "/dance" } }
local ok, words = L.Save({ name = "Mine", body = "/use 13" }, false)
assert(ok == "ask" and select(3, GetMacroInfo("Mine")) == "/dance")
EditMacro(1, nil, nil, "/wave")
assert(L.Save({ name = "Mine", body = "/use 13" }, false, words) == "ask", "it changed while the question was up")
assert(L.Save({ name = "Mine", body = "/use 13" }, false, "/wave") == true and select(3, GetMacroInfo("Mine")) == "/use 13")
assert(L.Mine()[1].body == "/wave" and not M.db.macros.Mine)
assert(L.Save({ name = "Mine", body = "/use 14" }, false) == "ask", "ours or not, it asks")
assert(L.Save({ name = "Mine", body = "/use 14" }, true) == true and #T.macros.char == 1, "another list")
assert(not L.Save({ name = "", body = "x" }) and not L.Save({ name = ("n"):rep(17), body = "x" }) and not L.Save({ name = "a", body = ("n"):rep(256) }))
for i = 1, 29 do T.macros.char[i + 1] = { "z" .. i, 1, "x" } end
ok, words = L.Save({ name = "More", body = "x" }, true); assert(not ok and words:find("free slots"))
T.macros.char = {}
T.combat = true
assert(not L.Save({ name = "More", body = "x" }) and not L.PickUp({ name = "Mine", body = "/use 13" }))
T.combat = false
T.cursor = { "item", 5 }; assert(not L.Save({ name = "More", body = "x" }) and not L.PickUp({ name = "Mine", body = "/use 13" })); T.cursor = nil
assert(L.PickUp({ name = "Mine", body = "/use 13" }) and GetCursorInfo() == "macro"); T.cursor = nil
assert(not L.PickUp({ name = "Mine", body = "other" }) and not GetCursorInfo())
local pick = PickupMacro
PickupMacro = function() T.cursor = { "item", 1 } end
assert(not L.PickUp({ name = "Mine", body = "/use 13" }) and not GetCursorInfo(), "nothing wrong stays on the cursor")
PickupMacro = pick
-- The window's own button goes the same way
L.Open("mine"); L.Show({ name = "Mine", body = "/new" })
ConvrgeForeverMacros.account:Click()
assert(confirm.text:find("Mine", 1, true) and select(3, GetMacroInfo("Mine")) == "/use 13")
confirm.fn(); assert(select(3, GetMacroInfo("Mine")) == "/new")
assert(L.CopyGame() == 1 and L.CopyGame() == 0)

-- Sharing as text
share:Set(true)
local text, n = L.Export({ { name = "A", body = "/use 13", icon = 5 }, { name = "B", body = "/run x()" }, { name = "C", body = "/say |cff000000hidden|r" } })
assert(n == 2)
local list, bad = L.Import(text)
assert(#list == 2 and bad == 0 and list[2].body == "/run x()" and list[1].icon == 5)
assert(not L.Import("rubbish") and not L.Import(text:sub(1, -9)) and not L.Import(CF.Profiles.Pack("CF1", {})))
list, bad = L.Import(CF.Profiles.Pack("CFM", { list = { { name = "x|cff\n" .. ("y"):rep(30), body = "/dance", icon = "no" }, { name = 5, body = "x" }, { name = "a", body = ("x"):rep(256) },
    { name = "a", body = "/a |TPath:0|t" }, 7 } }))
assert(#list == 1 and bad == 4 and #list[1].name == 16 and list[1].icon == 134400 and not list[1].name:find("|"))
local accept
W.TextBox = function(_, _, _, fn) accept = fn end
local kept = #L.Mine()
L.AskImport()
assert(accept("junk") and not accept(text))
assert(#L.inbox == 2 and #L.Mine() == kept and GetMacroIndexByName("A") == 0, "nothing is saved by reading it")
assert(ConvrgeForeverMacros.body:GetText() == "/use 13")
ConvrgeForeverMacros.keep:Click()
assert(#L.Mine() == kept + 1 and #L.inbox == 1 and ConvrgeForeverMacros.body:GetText() == "/run x()" and ConvrgeForeverMacros.check:GetText():find("runs code"))
ConvrgeForeverMacros.remove:Click(); assert(#L.inbox == 0 and #L.Mine() == kept + 1)

-- Offers
local me = UnitGUID("player")
local function From(t, sender, channel) L.Heard(CF.Profiles.Pack("CFM", t), sender or "Friend-X", channel or "PARTY") end
local offer = { name = "Gift", body = "/use 13", to = me, from = "Player-1-A" }
From(offer, "Stranger", "WHISPER"); assert(#L.inbox == 0, "only group or guild")
From({ name = "Gift", body = "/use 13", to = "Player-1-B", from = "Player-1-A" }); assert(#L.inbox == 0, "for somebody else")
share:SetOpt("accept", false); From(offer); assert(#L.inbox == 0); share:SetOpt("accept", true)
confirm = nil
From(offer)
assert(#L.inbox == 1 and L.inbox[1].from == "Friend" and confirm.text:find("Gift") and #L.Mine() == kept + 1)
From({ name = "Gift 2", body = "/use 14", to = me, from = "Player-1-A" }); assert(#L.inbox == 1, "not one after the other")
for i = 1, 20 do From({ name = "G" .. i, body = "/use 1", to = me, from = "Player-1-A" }, "P" .. i) end
assert(#L.inbox == 8)
From({ name = "Gift", body = ("x"):rep(300), to = me, from = "Player-1-A" }, "Q"); assert(#L.inbox == 8)
local to = { name = "Pal", guid = "Player-1-A", channel = "PARTY" }
T.now = T.now + 100
T.sent = {}
assert(L.Offer({ name = "Mine", body = "/use 13" }, to) and #T.sent > 0 and T.sent[1][3] == "PARTY")
assert(not L.Offer({ name = "Mine", body = "/use 13" }, to), "not twice in a row")
T.run(15)
assert(ConvrgeForeverMacros.status:GetText():find("No reply from Pal"))
share:Set(false); assert(#L.inbox == 0); From(offer); assert(#L.inbox == 0 and not L.Offer({ name = "x", body = "x" }, to))

-- Off: the window goes with the last one
build:Set(false); lib:Set(false)
assert(not ConvrgeForeverMacros:IsShown())

-- A name that isn't text can't lock the game up, and a macro we keep up to date isn't saved over
do
    local B, P = CF_NS.Bars, CF_NS.Profiles
    local got, why = B.Library.Import(P.Pack("CFM", { list = { { name = ("\255"):rep(40), body = "/dance" } } }))
    assert(not got and why)
    got = B.Library.Import(P.Pack("CFM", { list = { { name = ("\195\169"):rep(20), body = "/dance" } } }))
    assert(got and #got[1].name == 16)
    CF_NS:Feature("bars", "healthMacro"):Set(true)
    local ok, words = B.Library.Save({ name = "CF Health", body = "/dance" }, true)
    assert(not ok and words:find("updated automatically"), words)
end
