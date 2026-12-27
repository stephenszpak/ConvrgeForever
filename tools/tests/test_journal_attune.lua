-- before: ConvrgeForeverDB = { modules = { journal = true }, journal = { attune = { ["Anna Reed-5"] = { name = "Anna Reed", at = { onyxia = "done" } } } } }
-- Attunements: every step has a name and somewhere to go, what counts as done, the window and the panel; the sleeping bag.
T.rects[1428] = { 0, -6900, -200, 2000, 3000 }; T.rects[1453] = { 0, -7900, 1700, 1100, 1700 }
CF_NS.Journal.LEFT_OUT = {}      -- these tests use Molten Core
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, J, Map = CF_NS, CF_NS.Journal, CF_NS.Map
local M = CF.modules.journal
local done, items = {}, {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_Item.GetItemCount = function(id) return items[id] or 0 end
local side = "Alliance"
UnitFactionGroup = function() return side, side end
UnitLevel = function() return 60 end
Map.Go = function(map, x, y, name) T.went = { map, x, y, name } end
local function Chain(key) for _, c in ipairs(J.Chains()) do if c.key == key then return c end end end
for _, s in ipairs({ "Alliance", "Horde" }) do
    side = s
    local seen = {}
    for _, c in ipairs(J.Chains()) do
        assert(not seen[c.key], "twice: " .. c.key); seen[c.key] = true
        for i in ipairs(c.steps) do
            local name, text = J.ChainStep(c, i)
            assert(name and not name:find("^Quest %d"), c.key .. " " .. i .. " " .. tostring(name))
            assert(text, c.key .. " step " .. i .. " says nothing")
        end
    end
    assert(seen.onyxia and seen.scholomance and seen.deeps and seen.sleepingBag and seen.hyjal)
end
side = "Alliance"
local ony = Chain("onyxia")
local s = J.ChainState(ony); assert(s.n == 0 and s.at == 1 and not s.done)
local _, text, where = J.ChainStep(ony, 1); assert(text:find("Helendis") and where[1] == 1428, text)
done[4182], done[4183] = true, true
s = J.ChainState(ony); assert(s.n == 2 and s.at == 3)
done[6403] = true; s = J.ChainState(ony); assert(s.at == 15, "a later one says the earlier are done: " .. s.at)
items[16309] = 1; s = J.ChainState(ony); assert(s.done and not s.at)
-- Any order, then the gem
local deeps = Chain("deeps")
items[277175] = 1; s = J.ChainState(deeps); assert(s.n == 1 and s.at == 1, "one shard isn't all of them")
items[277175], items[277154] = nil, 1; s = J.ChainState(deeps); assert(s.n == 6 and s.at == 7)
C_Reputation = { GetFactionDataByID = function(id) return { name = "x", reaction = 5, currentStanding = 100 } end }
done[96265] = true; s = J.ChainState(deeps); assert(s.at == 8 and s.steps[8].text == "Friendly of Honored", s.steps[8].text)
done[7487] = true; assert(J.ChainState(Chain("core")).done, "either quest counts")
assert(not J.ChainState(Chain("hyjal")).done)

-- Window and panel
local f = CF:Feature("journal", "attunements")
f:Set(true); T.run(4)
SlashCmdList.CONVRGEFOREVER("attune")
local w = ConvrgeForeverAttune
assert(w:IsShown() and #w.left.data == #J.Chains())
local mine = M.db.attune
local n = 0; for _, a in pairs(mine) do n = n + 1; assert(a.at) end; assert(n == 2, "this one was saved too")
for _, row in ipairs(w.left.data) do row.onClick(); for _, r in ipairs(w.list.data) do r.tip(GameTooltip); r.onClick() end end
w.left.data[1].onClick(); assert(w.name:GetText():find("Onyxia") and w.others:GetText():find("Anna Reed"))
items[16309] = nil; w:Refresh()
w.follow:Click(); assert(M.char.attuneFollow == "onyxia")
T.went = nil; w.go:Click(); assert(T.went[4] == "The Dragon's Eye", T.went and T.went[4])
local offer
Map.Way.Offer = function(key, order, map, x, y, name) offer = map and name end
T.fire("BAG_UPDATE_DELAYED"); T.run(1); assert(offer == "The Dragon's Eye", "led there")
w.follow:Click(); assert(not M.char.attuneFollow and not offer)
f:Set(false)

-- The sleeping bag follows itself
local bag = CF:Feature("journal", "sleepingBag")
bag:Set(true); T.run(4)
assert(M.char.attuneFollow == "sleepingBag" and offer and offer:find("that note"), tostring(offer))
local c = Chain("sleepingBag")
_, _, where = J.ChainStep(c, 1); assert(where[1] == 1436, "Alliance starts in Westfall")
done[79008], done[79192] = true, true; T.fire("QUEST_TURNED_IN", 79192); T.run(1); assert(offer == "Scramble")
side = "Horde"; _, _, where = J.ChainStep(Chain("sleepingBag"), 1); assert(where[1] == 1413)
bag:Set(false); assert(not offer)
T.fire("PLAYER_LOGOUT")
