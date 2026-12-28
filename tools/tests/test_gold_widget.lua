-- before: ConvrgeForeverDB = { modules = { gold = true } }
-- The gold widget is as wide and high as what's in it, with the same room on every side. Coins are textures of their
-- own: icons inside a text are measured too narrow by the client.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local M = CF_NS.modules.gold
local w, db = ConvrgeGoldWidget, M.DB().widget
local net, held = 87858, 930607
M.Net = function() return net end
M.PerHour = function() return 108500 end
M.Wealth = function() return held, {} end

local function Check(rows)
    M.UpdateWidget()
    local left, right, top, bottom, seen = 1e9, 0, 1e9, 0, 0
    for _, row in ipairs(w.rows) do
        local any
        local function Add(r, width)
            if not r:IsShown() then return end
            local _, rel, _, x, y = r:GetPoint()
            assert(rel == w)
            assert(not (r.GetText and (r:GetText() or ""):find("|T")), "an icon inside a text")
            left, right = math.min(left, x), math.max(right, x + width)
            top, bottom, any = math.min(top, -y - row.size / 2), math.max(bottom, -y + row.size / 2), true
        end
        Add(row.lead, row.lead:GetStringWidth()); Add(row.tail, row.tail:GetStringWidth())
        for _, c in ipairs(row.coins) do Add(c.text, c.text:GetStringWidth()); Add(c.icon, row.size) end
        if any then seen = seen + 1 end
    end
    assert(seen == rows, seen)
    local r, b = w:GetWidth() - right, w:GetHeight() - bottom
    assert(math.abs((left - 2) - r) <= 1, "left and right: " .. left .. " " .. r)     -- 2: the accent line
    assert(top == b and math.abs(r - b) <= 2, "above and below: " .. top .. " " .. b)
end

db.showZone, db.showTotal = true, true
Check(3)
local coins = w.rows[1].coins
assert(coins[1].text:GetText() == "+8" and coins[2].text:GetText() == "78" and coins[3].text:GetText() == "58")
net, held = -5, 123456789012; Check(3)
assert(not coins[1].icon:IsShown() and coins[3].text:GetText() == "-5")
net = 0; Check(3)
assert(coins[3].text:GetText() == "0", "nothing earned is a zero, not an empty line")
db.showZone = false; Check(2)
db.showTotal = false; Check(1)
