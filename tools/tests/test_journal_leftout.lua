-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- The journal has no raids of WoW Classic: not in its lists, its search, its loot, nor the ways in. Forever's stay.
local CF = CF_NS
local J = CF.Journal
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local raids = {}
for _, i in ipairs(J.Instances()) do if i.raid then raids[i.map] = i.name end end
for _, map in ipairs({ 309, 409, 469, 509, 531, 533 }) do
    assert(not raids[map] and #J.InstancesAt(map) == 0, map)
    for _, c in ipairs(J.Chains()) do assert(c.raid ~= map, c.key) end
end
assert(raids[249] and raids[2981], "Onyxia and Hyjal stay")
for _, s in ipairs({ "mc", "bwl", "zg", "aq20", "aq40", "naxx" }) do assert(not J.FindInstance(s), s) end
assert(not J.Boss("Ragnaros") and J.Boss("Onyxia"))
assert(CF.Best.SourceText(CF.Best.Sources(18814)[1]):find("Ragnaros"), "upgrades still know where an item is from")
CF:Feature("journal", "dungeonJournal"):Set(true)
SlashCmdList.CONVRGEFOREVER("dungeons"); T.run(20, 0.05)
local win, shown = J.JournalWindow(), 0
win.view = "raids"; win.search:SetText("a"); win.search:SetText(""); T.run(1, 0.1)
for _, s in ipairs(win.sections) do for _, x in ipairs(s[2]) do shown = shown + 1; assert(raids[249] and x.name ~= "Molten Core" and x.name ~= "Naxxramas", x.name) end end
assert(shown > 0)
