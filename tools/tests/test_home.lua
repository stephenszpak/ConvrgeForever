-- before: ConvrgeForeverDB = { modules = { consumes = true, played = true, class = true }, general = { pins = { "kit", "bis" } } }
-- Home: the character strip, the pinned cards, every window in one group, and the class's switches.
local CF, W, H = CF_NS, CF_NS.W, CF_NS.Home
local me = { level = 45, xp = 40000, max = 100000, rested = 80000, money = 777300, free = 9, wear = 100, quest = 10000 }
UnitLevel = function() return me.level end; GetMaxPlayerLevel = function() return 60 end
UnitXP = function() return me.xp end; UnitXPMax = function() return me.max end; GetXPExhaustion = function() return me.rested end
GetMoney = function() return me.money end
C_Container.GetContainerNumSlots = function(b) return b < 2 and 16 or 0 end
C_Container.GetContainerNumFreeSlots = function(b) return b == 0 and me.free or 0, 0 end
GetInventoryItemDurability = function(s) if me.wear and s == 5 then return me.wear, 100 elseif me.wear and s == 7 then return 100, 100 end end
C_QuestLog.GetNumQuestLogEntries = function() return 1, 1 end
C_QuestLog.GetInfo = function() return { questID = 11 } end
C_QuestLog.ReadyForTurnIn = function() return true end
GetQuestLogRewardXP = function() return me.quest end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)

-- Every window is in one group there is, and says what it's for
local groups, keys = {}, {}
for _, g in ipairs(H.GROUPS) do groups[g.key] = true end
for _, w in ipairs(H.WINDOWS) do
    assert(groups[w.group], w.key .. " is in no group"); assert(w.about and w.about ~= "", w.key)
    assert(not keys[w.key], w.key .. " twice"); keys[w.key] = true
    assert(CF.modules[w.module], w.key)
    assert(not w.feature or CF:Feature(w.module, w.feature), w.key .. ": no such feature")
end

CF.Open("home")
local page
for _, f in ipairs(T.frames) do if f.strip and f.groups then page = f end end
page.scroll.body:SetWidth(960)
local s = page.strip
local function Again() CF.RefreshCurrent() end
Again()

-- Every window has a line, once
local n = 0
for _, g in ipairs(page.groups) do for _, r in ipairs(g.rows) do n = n + 1; assert(keys[r.w.key]); keys[r.w.key] = nil end end
assert(n == #H.WINDOWS and next(keys) == nil)

-- The strip
assert(s.level._text == "Level 45" and s.xp._text:find("^40,000 / 100,000"))
local track = s.track:GetWidth()
local function Part(i) return s.parts[i]:IsShown() and s.parts[i]:GetWidth() / track or 0 end
local function Near(a, b) return math.abs(a - b) < 0.01 end
assert(Near(Part(1), 0.4) and Near(Part(2), 0.1) and Near(Part(3), 0.5), "rested stops at the end of the level")
assert(s.stats[1].value._text == "77g 73s" and s.stats[2].value._text == "9 / 32" and s.stats[3].value._text == "100%")
assert(not s.stats[2].mark:IsShown() and not s.stats[3].mark:IsShown())
me.free, me.wear, me.money, me.xp, me.quest, me.rested = 2, 44, 12345678, 10, 0, 0
Again()
assert(s.stats[1].value._text == "1,234g" and s.stats[2].mark:IsShown() and s.stats[3].mark:IsShown() and s.stats[3].value._text == "44%")
assert(Part(1) > 0 and Part(2) == 0 and Part(3) == 0, "the first bit of a level can be seen")
me.money = 305; Again(); assert(s.stats[1].value._text == "3s 5c")

-- What can't be told isn't there; the top level has no line
me.wear, me.level = nil, 60
Again()
assert(not s.stats[3]:IsShown() and s.stats[2]:IsShown() and not s.track:IsShown() and not s.parts[1]:IsShown() and s.xp._text:find("Max level"))
local secret = CF.IsSecret
CF.IsSecret = function(v) return v == 305 or secret(v) end
Again(); CF.IsSecret = secret
for _, e in ipairs(CF.log) do error(e.text) end
me.level = 45; Again(); assert(s.track:IsShown())

-- Pins: from a line's star, the oldest makes way for a fourth, and one can be taken off
local function Row(key) for _, g in ipairs(page.groups) do for _, r in ipairs(g.rows) do if r.w.key == key then return r end end end end
local function Pins() return table.concat(CF.db.general.pins, " ") end
local r = Row("gold")
assert(not r.star:IsShown() and r.state._text == "" and Row("macros").state:IsShown() and Row("macros").state._text == "off")
r:GetScript("OnEnter")(r); assert(r.star:IsShown() and not r.state:IsShown(), "pointed at")
r:GetScript("OnLeave")(r); assert(not r.star:IsShown())
r.star:Click(); assert(Pins() == "kit bis gold", Pins()); assert(r.star:IsShown(), "star"); assert(page.cards[3]:IsShown(), "card")
Row("stash").star:Click(); assert(Pins() == "bis gold stash" and not Row("kit").star:IsShown())
page.cards[1].star:Click(); assert(Pins() == "gold stash" and not page.cards[3]:IsShown())
Row("gold").star:Click(); Row("stash").star:Click()
assert(page.hint:IsShown() and not page.cards[1]:IsShown())

-- A card says how things stand when it can, else what the window is for; how far along shows as a line
Row("kit").star:Click()
local kit; for _, w in ipairs(H.WINDOWS) do if w.key == "kit" then kit = w end end
kit.line = function() return "3 of 6 ready", 0.5 end
Again()
local c = page.cards[1]
assert(c.line._text == "3 of 6 ready" and c.track:IsShown() and Near(c.fill:GetWidth() / c.track:GetWidth(), 0.5))
kit.line = function() end
Again(); assert(c.line._text == kit.about and not c.track:IsShown())

-- The class's switches work from here
assert(#page.switches > 0 and page.class:IsShown())
local f = page.switches[1]
local was = f.f.db.on
f.check:Click(); assert(f.f.db.on ~= was)
