-- before: ConvrgeForeverDB = { modules = { market = true, crafts = true } }
-- Price charts, the page that looks an item up, and the profession window taking its price history from the scans.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(1)
local A = CF.Market
local today = math.floor(time() / 86400)
local days = {}
A.History = function(key) return key == 2589 and days or {} end
A.Price = function(key) if key == 2589 then return 120, time() - 7200, "scan" end end
A.Average = function(key) if key == 2589 then return 100, 5 end end
CF:Feature("market", "ledger"):Set(true)
local f = CF:Feature("market", "charts")
f:Set(true); assert(f.active and not f.failed)

local c = A.Chart(UIParent, 2589, 14)
c:SetSize(500, 200)
assert(c.empty:IsShown())
for i, d in ipairs({ { 6, 90, 100, 400 }, { 5, 95, 100, 800 }, { 2, 110, 110, 200 }, { 0, 120, nil, nil } }) do days[i] = { today - d[1], d[2], d[3], d[4] } end
days[#days + 1] = { today - 40, 5, 5, 5 }       -- too old for the chart
c:Set(2589, 14)
local function Shown(pool) local n = 0; for _, o in ipairs(pool) do if o:IsShown() then n = n + 1 end end return n end
assert(not c.empty:IsShown() and Shown(c.lines) == 5 and #c.hovers == 14, Shown(c.lines))     -- 3 for the lowest, 2 for the usual
local lines = #c.lines
c:SetSize(420, 180); c:Set(2589); assert(#c.lines == lines, "lines are used again")
for _, h in ipairs(c.hovers) do T.try("day", h:GetScript("OnEnter"), h); h:GetScript("OnLeave")(h) end
for _, e in ipairs(days) do e[2], e[3] = 100, 100 end
c:Set(2589); assert(Shown(c.lines) == 6, "a flat price")
c:Set(1, 7); assert(c.empty:IsShown() and Shown(c.lines) == 0)
CF.W.ApplyTheme()

-- The page
local list = A.FindItems("linen")
assert(#list > 0 and list[1][2]:lower():find("linen"), "no linen")
assert(A.FindItems("item:2589")[1][1] == 2589 and #A.FindItems("x") == 0)
SlashCmdList.CONVRGEFOREVER("chart 2589"); T.run(0.5)
local page
for _, x in ipairs(T.frames) do if x.chart and x.search and x.list then page = x end end
assert(page and page.key == 2589 and page.chart:IsShown())
local text = {}
for _, r in ipairs(page.list.data) do text[#text + 1] = r.cols[1] .. "=" .. r.cols[2] end
text = table.concat(text, "\n")
assert(text:find("20%% higher") and text:find("Usual price, over 5 days") and text:find("2 h ago"), text)
for _, r in ipairs(page.list.data) do if r.tip then T.try("tip", r.tip, GameTooltip) end end
page.search:SetText("cop"); assert(#page.items.data > 0 and page.items.data[1].title:lower():find("cop"))
page.items.data[1].onClick(); assert(page.key ~= 2589 and page.right:IsShown()); page.search:SetText("")
CF:Feature("market", "watchList"):Set(true); A.OpenChart(2589); page.most:SetText("1g 5s"); page.watch:Click()
assert(A.Watch.Has(2589) and CF.db.market.watch[2589].max == 10500 and page.watch.text:GetText() == "Change")
for _, b in ipairs(page.lists.list) do b:Click() end; for _, b in ipairs(page.lists.list) do if b.key == "watched" then b:Click() end end; assert(#page.items.data == 1)
T.run(6)

-- Professions' own prices give way to a longer history
local K = CF.Crafts
CF.modules.crafts.db.history = { [2589] = { { today, 7 } }, [3000] = { { today, 9 } } }
assert(#K.History(2589) == 4 and K.History(2589)[1][2] == 100 and K.History(3000)[1][2] == 9)
f:Set(false)
