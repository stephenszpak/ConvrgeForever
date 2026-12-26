-- before: ConvrgeForeverDB = { modules = { market = true } }
-- The panel beside the auction house: tabs, folding, where it goes.
local CF = CF_NS
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(8)
local A = CF.Market
local function On(key, opts)
    local f = CF:Feature("market", key)
    f:Set(true)
    for k, v in pairs(opts or {}) do f:SetOpt(k, v) end
    assert(f.active and not f.failed, key)
    return f
end
local seen = {}
local on = true
A.Tab({ key = "one", label = "One", order = 1, build = function(p) seen.built = (seen.built or 0) + 1; seen.page = p end,
    show = function() seen.shown = (seen.shown or 0) + 1 end, hide = function() seen.hidden = (seen.hidden or 0) + 1 end })
A.Tab({ key = "two", label = "Two", order = 2, build = function() end, when = function() return on end })
A.Tab({ key = "bad", label = "Bad", order = 3, build = function() end, when = function() return false end })

-- Off: nothing opens
T.OpenAH(); T.run(1)
assert(not ConvrgeForeverMarketPanel and A.OpenTab("one") == false)
T.ShutAH()

local f = On("panel")
T.OpenAH(); T.run(1)
local win = ConvrgeForeverMarketPanel
assert(win:IsShown() and A.TabShown("one") and seen.built == 1 and seen.shown == 1)
assert(win:GetLeft() >= AuctionHouseFrame:GetRight() and win:GetWidth() == 380)
local n = 0
for _, b in ipairs(win.tabs.list) do if b:IsShown() then n = n + 1 end end
assert(n == 2, n)
assert(A.OpenTab("bad") == false and A.TabShown("one"))
assert(A.OpenTab("two") and A.TabShown("two") and seen.hidden == 1)

-- A tab whose feature went off makes way
on = false; T.run(1)
assert(A.TabShown("one") and not A.TabShown("two"))
on = true; A.OpenTab("two")

-- It closes with the auction house and remembers the tab
T.ShutAH(); assert(not win:IsShown() and not A.TabShown("two"))
T.OpenAH(); T.run(1); assert(A.TabShown("two") and seen.built == 1)

-- Folded away it stays that way, until it's asked for
win.fold:Click(); assert(not win:IsShown())
T.ShutAH(); T.OpenAH(); T.run(1); assert(not win:IsShown())
ConvrgeForeverMarket:Click(); assert(win:IsShown() and A.TabShown("two"))
ConvrgeForeverMarket:Click(); assert(not win:IsShown())
A.OpenTab("one"); assert(win:IsShown() and A.TabShown("one"))

-- A screen with no room beside the window: over its right part, and never wider than it
UIParent:SetSize(900, 600); T.run(1)
assert(win:GetRight() <= AuctionHouseFrame:GetRight() + 1 and win:GetWidth() <= 800)
UIParent:SetSize(1920, 1080); T.run(1)
f:SetOpt("fullWindow", true); assert(win:GetWidth() == 800)
f:SetOpt("fullWindow", false)

-- Away from the auction house it's a window of its own
T.ShutAH(); assert(A.OpenTab("one") and win:IsShown()); T.run(1); assert(win:IsShown())
win.fold:Click(); assert(not win:IsShown())
A.OpenTab("one"); f:Set(false); assert(not win:IsShown())

-- Tabs of a group: one above, their own row below, and the group remembers which was open. A wide one gets its room.
f:Set(true); T.OpenAH()
A.Tab({ key = "g1", label = "G1", order = 4, group = "buy", build = function() end }); A.Tab({ key = "g2", label = "G2", order = 5, group = "buy", wide = 500, count = function() return 7 end, build = function() end })
A.OpenTab("g2"); T.run(1); assert(win.subs:IsShown() and win:GetWidth() == 500 and win.subs.list[2].text:GetText():find("7"), win:GetWidth())
A.OpenTab("one"); T.run(1); assert(not win.subs:IsShown() and win:GetWidth() == 380)
for _, b in ipairs(win.tabs.list) do if b.key == "group:buy" then b:Click() break end end; assert(A.TabShown("g2"))
