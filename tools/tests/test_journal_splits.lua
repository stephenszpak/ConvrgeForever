-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Splits: against the best, the average and the last run, live and after the end.
local CF = CF_NS
local J = CF.Journal
GetServerTime = function() return math.floor(1700000000 + T.now) end
INSTANCE_RESET_SUCCESS = "%s has been reset."
J.Instances = function() return { { key = "core", name = "The Core", map = 409, raid = true, bosses = { { name = "Lucifron", encounter = 663 }, { name = "Magmadar", encounter = 664 }, { name = "Ragnaros", encounter = 672 } } } } end
J.Boss = function() end
local inside, kind = false, "raid"
IsInInstance = function() return inside, inside and kind or "none" end
GetInstanceInfo = function() return "Molten Core", kind, 1, "", 40, 0, false, 409 end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5)
local log, f = CF:Feature("journal", "runLog"), CF:Feature("journal", "splits")
log:Set(true); f:Set(true)
local box = f.window
local function Rows() local t = {}; for i, r in ipairs(box.rows) do if r:IsShown() then t[i] = r.label:GetText() .. "=" .. r.value:GetText() end end return (table.concat(t, "|"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function In() inside = true; T.fire("PLAYER_ENTERING_WORLD", false, false) end
local function Out() inside = false; T.fire("PLAYER_ENTERING_WORLD", false, false); T.fire("CHAT_MSG_SYSTEM", "Molten Core has been reset.") end
local function At(run, secs, id) T.run(run.started + secs - GetServerTime()); T.fire("BOSS_KILL", id, "x") end
local function Run(a, b, c) In(); local r = J.Run(); At(r, a, 663); At(r, b, 664); At(r, c, 672); return r end

In(); T.run(1); assert(box.frame:IsShown() and Rows():find("The Core=nothing to compare yet|Lucifron=|Magmadar=|Ragnaros=|Time=0:0", 1, true), Rows())
At(J.Run(), 100, 663); At(J.Run(), 200, 664); At(J.Run(), 300, 672); T.run(1)
assert(Rows():find("|Ragnaros=5:00|Time=5:00", 1, true), Rows()); Out()
Run(80, 220, 280); Out()

-- Against the best: 80, 220, 280
In(); local run = J.Run(); T.run(1)
assert(Rows():find("against best|Lucifron=1:20|Magmadar=3:40|Ragnaros=4:40|Time=0:0.|Best possible=4:0", 1, false), Rows())
assert(J.SplitsIdeal("core") == 80 + 100 + 60 or J.SplitsIdeal("core") == 80 + 140 + 60, J.SplitsIdeal("core"))
At(run, 90, 663); assert(Rows():find("|Lucifron=+0:10  1:30|", 1, true), Rows())
T.run(140); assert(Rows():find("|Magmadar=+0:0.  3:40|") or Rows():find("|Magmadar=+0:1", 1, true), Rows())
At(run, 240, 664)
At(run, 270, 672); T.run(1)
assert(Rows():find("|Ragnaros=-0:10  4:30|Time=-0:10  4:30", 1, true) and run.gold.Ragnaros, Rows())
for _, r in ipairs(box.rows) do if r.item and r.item.tip then r._scripts.OnEnter(r) end end
local text = J.SplitsText(run); assert(text:find("1:30  Lucifron  %(segment 1:30") and text:find("4:30  Finished"), text)
assert(J.SplitsText(J.RunLog()[2]):find("1:20  Lucifron  %(segment 1:20, %-0:10 vs best%)"), J.SplitsText(J.RunLog()[2])); Out()

-- Average and last, the run going on left out
local avg, last = J.SplitsRef("core", "average"), J.SplitsRef("core", "last")
assert(avg.at.Lucifron == 90 and avg.secs == 283 and last.at.Lucifron == 90 and last.secs == 270, avg.secs)
f:SetOpt("against", "average"); In(); T.run(1); assert(Rows():find("against average", 1, true)); At(J.Run(), 60, 663); assert(Rows():find("Lucifron=-0:30  1:00", 1, true), Rows())
f:SetOpt("ahead", 1); assert(not Rows():find("Ragnaros"))
SlashCmdList.CONVRGEFOREVER("splits"); assert(not box.frame:IsShown()); SlashCmdList.CONVRGEFOREVER("splits"); assert(box.frame:IsShown())
SlashCmdList.CONVRGEFOREVER("splits text"); Out(); T.run(1); assert(not box.frame:IsShown())
-- Dungeons only with their option
kind = "party"; In(); T.run(1); assert(not box.frame:IsShown()); f:SetOpt("dungeons", true); assert(box.frame:IsShown())
f:Set(false); assert(not box.frame:IsShown() and J.RunNow(), "the log still follows it"); log:Set(false); assert(not J.RunNow())
