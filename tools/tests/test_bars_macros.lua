-- before: ConvrgeForeverDB = { modules = { bars = true } }
-- Our macros are made, kept up to date and deleted; the player's are left alone.
T.fire("PLAYER_LOGIN")
local CF = CF_NS
local B, M = CF.Bars, CF.modules.bars
T.macros.account = { { "Mine", 1, "/dance" } }
assert(B.WriteMacro({ name = "CF Heal", icon = 5, body = "/use item:1" }) == "made")
assert(B.WriteMacro({ name = "CF Heal", body = "/use item:1" }) == "same")
assert(B.WriteMacro({ name = "CF Heal", body = "/use item:2" }) == "changed")
assert(select(3, GetMacroInfo("CF Heal")) == "/use item:2" and select(2, GetMacroInfo("CF Heal")) == 5)
local ok, why = B.WriteMacro({ name = "Mine", body = "x" })
assert(not ok and why == "edited" and select(3, GetMacroInfo("Mine")) == "/dance")
EditMacro(GetMacroIndexByName("CF Heal"), nil, nil, "/say hi")
ok, why = B.WriteMacro({ name = "CF Heal", body = "x" }); assert(why == "edited")
ok, why = B.ForgetMacro("CF Heal"); assert(why == "edited" and GetMacroIndexByName("CF Heal") > 0)
assert(B.WriteMacro({ name = "CF Heal", body = "x" }, true) == "changed" and B.ForgetMacro("CF Heal") and GetMacroIndexByName("CF Heal") == 0)
assert(B.WriteMacro({ name = "CF Heal", body = "x", char = true }) == "made" and GetMacroIndexByName("CF Heal") == 121)
-- Not in combat, but right after it
T.combat = true
ok, why = B.WriteMacro({ name = "CF Heal", body = "y", char = true }); assert(why == "busy")
local ran = 0
B.When("t", function() ran = ran + 1 end); T.run(2); assert(ran == 0)
T.combat = false; T.run(2); assert(ran == 1)
-- Text to share
local t = CF.Profiles.Unpack("CFX", CF.Profiles.Pack("CFX", { a = { 1, "b" } })); assert(t.a[2] == "b")
assert(select(2, CF.Profiles.Unpack("CFY", CF.Profiles.Pack("CFX", {}))) == "kind")
