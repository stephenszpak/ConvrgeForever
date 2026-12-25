-- before: ConvrgeForeverDB = { modules = { lfg = false }, gold = { widget = { show = false }, days = { ["2026-01-01"] = { a = 1 } } }, turnin = { on = { Thing = false }, done = { Thing = 9 } } }
-- Profiles: settings swap, data stays; export and import; broken texts are refused.
local CF = CF_NS
local P = CF.Profiles
CF:NewModule("demo", { title = "Demo", defaults = {}, offByDefault = true })
CF:NewFeature("demo", { key = "one", label = "One", options = { { key = "size", label = "Size", kind = "stepper", default = 5 } } })
T.fire("PLAYER_LOGIN")
assert(P.Active() == "Default" and CF.db.modules.demo == false)

assert(P.New("Healer") == "Healer" and not P.New("Healer") and not P.New("  "))
CF.db.gold.widget.show = true
CF.db.gold.widget.pos = { "TOP", "TOP", 1, 2 }
CF.db.turnin.on.Thing = true
CF.db.modules.stash = false
CF:Feature("demo", "one").db.size = 8
assert(P.Use("Healer") and P.Active() == "Healer")
assert(CF.db.gold.widget.show == false and CF.db.gold.widget.pos == nil and CF.db.turnin.on.Thing == false)
assert(CF.db.modules.stash == true and CF.db.modules.lfg == false, "untouched modules stay on, switched-off ones off")
assert(CF:Feature("demo", "one"):Opt("size") == 5 and CF:Feature("demo", "one").db == CF.db.demo.features.one)
assert(CF.db.gold.days["2026-01-01"].a == 1 and CF.db.turnin.done.Thing == 9, "data isn't part of a profile")
assert(P.Use("Default") and CF.db.gold.widget.pos[3] == 1 and CF.db.modules.stash == false)
assert(CF:Feature("demo", "one"):Opt("size") == 8)

-- Another character that uses Healer: swapped at login.
CF.db.profiles.chars["Player-70-0000ABCD"] = "Healer"
P.Login()
assert(P.Active() == "Healer" and CF.db.gold.widget.show == false)
assert(not P.Delete("Healer") and P.UsedBy("Healer") == 1)

-- A setting of another class's tools survives a character that doesn't have them.
CF.db.profiles.list.Healer["class.pet.tooltip"] = false
P.Use("Default"); P.Use("Healer")
assert(CF.db.profiles.list.Healer["class.pet.tooltip"] == false and CF.db.profiles.list.Healer.modules.class == true)

local text = P.Export("Default")
assert(text:match("^CF1:%x+:[%w+/=]+$"))
local name, dropped = P.Import("  " .. text:sub(1, 50) .. "\n" .. text:sub(51) .. " ")
assert(name == "Default 2" and dropped == 0, tostring(name) .. " " .. tostring(dropped))
P.Use("Default 2")
assert(CF.db.gold.widget.pos[3] == 1 and CF:Feature("demo", "one"):Opt("size") == 8 and CF.db.modules.lfg == false)

for _, bad in ipairs({ "", "hello", "CF1:00000000:AAAA", text:sub(1, -6), (text:gsub("A", "B", 1)) }) do
    if bad ~= text then assert(P.Import(bad) == nil, "took a broken text") end
end

-- Values of the wrong kind, or that we don't know, are left out.
local list = CF.db.profiles.list
list.Evil = { ["gold.widget.show"] = "yes", ["gold.days"] = {}, ["bg.point"] = { "NOWHERE", "TOP", 1, 2 }, ["bg.width"] = 300,
    ["modules"] = { gold = true }, ["layout.scale"] = { x = 0 }, ["demo.features"] = { one = { on = true, size = "x" }, no = { on = true } } }
local n, d = P.Import(P.Export("Evil"))
local got = list[n]
assert(d == 4, "dropped " .. d)
assert(got["bg.width"] == 300 and got["gold.widget.show"] == nil and got["gold.days"] == nil and got["bg.point"] == nil)
assert(got["demo.features"].one.on and got["demo.features"].one.size == nil and got["demo.features"].no == nil)

P.AllOff()
for _, key in ipairs(CF.moduleOrder) do assert(CF.db.modules[key] == false) end
