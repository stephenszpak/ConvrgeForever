-- before: ConvrgeForeverDB = { modules = { crafts = true, map = false, loot = true, stash = false } }
-- The skill plan with recipes made up here, its window, and the news about ranks and recipes.
local CF = CF_NS
-- Recipes.lua takes the data apart when it's first asked, so it can still be swapped.
local D = CF.RECIPES
D.PEOPLE, D.GROUPS, D.SOLD, D.RANKS = "Hana~H~1411~500~400;Alma~A~1429~100~100", "1;2", "30:10", { [197] = "150~50~10~t:500@1" }
-- spell~item~makes~learn~yellow~grey~ups~cooldown~reagents~sources
D[197] = table.concat({
    "9001~100~~1~25~50~~~10:2~s!",                  -- bolt of cloth
    "9002~101~~1~40~60~~~100:1+30:1~s!",            -- shirt from a bolt and thread
    "9003~102~~30~70~90~~~100:3+30:1~t:200@1",      -- a trainer has it
    "9004~103~~40~90~120~~~10:1~v55:1000@1",        -- cheap, from a vendor
    "9005~104~~1~100~150~~86400~10:1~s!",           -- once a day
    "9006~105~~1~100~150~~~10:1~d56",               -- drops
    "9007~106~~1~100~150~~~10:1~t:1@2",             -- the other side's
}, ";")
local rank, cap = 1, 75
GetProfessions = function() return 1 end
GetProfessionInfo = function() return "Tailoring", 1, rank, cap, 1, 0, 197, 0 end
local prices = { [10] = 100, [100] = 500 }
CF.Items.AddPrices("Test", function(id) return prices[id] end)
C_Item.GetItemInfo = function(id) return "Item " .. id, "|Hitem:" .. id .. "|h[x]|h", 1, 1, 1, "", "", 1, "", 134400, 1 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(12)
local K, M = CF.Crafts, CF.modules.crafts
local function is(a, b, what) assert(a == b, (what or "") .. ": " .. tostring(a) .. " instead of " .. tostring(b)) end
M.char.known = { [197] = { [9001] = true, [9002] = true } }

local function Seq(p)
    local t = {}
    for _, s in ipairs(p.steps) do t[#t + 1] = s.gap and ("gap%d-%d"):format(s.from, s.to) or (s.pre and "+" or "") .. s.r.id .. (s.pre and "" or (":%d-%d"):format(s.from, s.to)) end
    return table.concat(t, " ")
end
local function Need(p, item) for _, n in ipairs(p.need) do if n.item == item then return n.count end end return 0 end

-- Only what's known: bolts while they're sure, then shirts, which use those bolts; nothing after 60.
local p = K.Plan(197, 1, 70, {})
local last, r = 1, nil
for _, s in ipairs(p.steps) do if not s.pre then is(s.from, last, "a hole in the plan"); last = s.to end end
is(last, 70); is(p.steps[#p.steps].gap, true); is(p.steps[#p.steps].from, 60)
is(p.steps[1].r.id, 9001); is(p.steps[1].from, 1); assert(p.steps[1].to >= 25)
is(p.learnCost, 0); is(#p.unknown, 0); is(Need(p, 100), 0, "bolts are made, not bought")
is(p.cost, Need(p, 10) * 100 + Need(p, 30) * 10)
-- 24 sure points take 24 crafts.
is(K.Plan(197, 1, 25, {}).steps[1].crafts, 24)
-- Between yellow and grey the chance falls: 1/(20/30) + 1/(19/30) = 3.1
is(K.Plan(197, 100, 102, { vendor = true }).steps[1].crafts, 4)

-- The trainer's recipe closes the gap; its price counts once.
p = K.Plan(197, 1, 70, { trainer = true })
is(p.learnCost, 200); assert(Seq(p):find("9003:%d+%-70") and not Seq(p):find("gap"), Seq(p))
-- The vendor's is much cheaper than three bolts, over enough points.
p = K.Plan(197, 40, 90, { trainer = true, vendor = true })
is(Seq(p), "9004:40-90"); is(p.learnCost, 1000); is(p.steps[1].crafts, 50); is(Need(p, 10), 50)
-- Never the daily one, one that drops, or the other side's.
p = K.Plan(197, 90, 130, { trainer = true, vendor = true })
is(Seq(p), "9004:90-120 gap120-130")
M.char.known[197][9006] = true
is(Seq(K.Plan(197, 90, 130, { trainer = true })), "9006:90-130")
M.char.known[197][9006] = nil

-- Crafts that sell for more than they cost are worth making.
prices[101] = 5000
p = K.Plan(197, 1, 20, { sell = true })
assert(Seq(p):find("9002:1%-20"), Seq(p)); assert(p.sales > 50000 and Need(p, 30) > 0)
prices[101] = nil

-- No prices at all: still a way, and it says what's missing.
prices = {}
p = K.Plan(197, 1, 50, {})
is(p.cost, Need(p, 30) * 10); is(#p.unknown, 1); is(p.unknown[1], 10)
prices = { [10] = 100, [100] = 500 }
is(#K.Plan(197, 50, 50, {}).steps, 0)

-- The window
local f = CF:Feature("crafts", "skillPlan")
f:Set(true)
SlashCmdList.CONVRGEFOREVER("skillplan"); T.run(1)
local w = ConvrgeForeverSkillPlan
assert(w:IsShown() and #w.steps.data > 1 and #w.need.data >= 2)
assert(w.sum:GetText():find("From 1 %(of 75%) to 75"), w.sum:GetText())
for _, list in ipairs({ w.steps, w.need }) do for _, row in ipairs(list.rows) do if row.item then row:GetScript("OnEnter")(row) end end end
M.char.planTo = { [197] = 100 }
f:SetOpt("vendor", true)
local cut
for _, d in ipairs(w.steps.data) do cut = cut or d.cols[2]:find("Train the next rank") and d end
assert(cut and cut.who[1].name == "Hana", "the cap isn't named")
CF:Feature("loot", "taskList"):Set(true)
C_Item.GetItemCount = function(id) return id == 30 and 9999 or 4 end
w.shop:Click()
local on = {}
for _, e in ipairs(CF.modules.loot.char.tasks.list) do on[e.item] = e.want end
assert(on[10] and on[10] > 20 and not on[30], "the shopping list")
local queued = {}
local realQueue = K.Queue
K.Queue = { Add = function(id, n) queued[#queued + 1] = id .. "x" .. n end }
w.queue:Click()
assert(#queued > 0); for _, q in ipairs(queued) do assert(not q:find("900[34]")) end
K.Queue = realQueue
T.userWaypoint = nil
for _, row in ipairs(w.steps.rows) do if row.item then row:Click() end end
assert(T.userWaypoint and T.userWaypoint.uiMapID == 1411)
f:Set(false); assert(not w:IsShown())

-- News
C_Item.GetItemCount = function() return 0 end
local n = CF:Feature("crafts", "nextRank")
rank, cap = 28, 75
n:Set(true); T.run(6)
is(#CF.Alerts.Up(), 0)
rank = 31
T.fire("SKILL_LINES_CHANGED"); T.run(2)
is(#CF.Alerts.Up(), 1); assert(CF.Alerts.Up()[1].text:find("New at your trainer:"), CF.Alerts.Up()[1].text)
T.run(10)
rank = 66
T.fire("SKILL_LINES_CHANGED"); T.run(2)
local up = CF.Alerts.Up()
is(#up, 1); assert(up[1].text:find("66 / 75"), up[1].text)
assert(table.concat(T.printed, "\n"):find("Hana in Durotar"), "where")
T.run(10); rank = 67
T.fire("SKILL_LINES_CHANGED"); T.run(2)
is(#CF.Alerts.Up(), 0, "told once")
rank, cap = 145, 150        -- no trainer known for the one after
T.fire("SKILL_LINES_CHANGED"); T.run(2)
is(#CF.Alerts.Up(), 1)
for _, o in ipairs(n.options) do if o.kind == "button" then o.click(n) end end
