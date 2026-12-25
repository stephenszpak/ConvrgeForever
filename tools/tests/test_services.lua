-- before: ConvrgeForeverDB = { modules = {}, stash = { warband = { [5] = 2 }, realms = { R = { Horde = { Alt = { class = "MAGE", bags = { [5] = 3 }, bank = { [5] = 1 }, equipped = {} } } } } }, consumes = { prices = { [7] = { unit = 40, t = 9 } } } }
-- Alerts, messages, item counts and prices, on-screen text.
local CF = CF_NS
T.fire("PLAYER_LOGIN")

-- Alerts: four at once, the rest wait, same key replaces, one sound for several.
for i = 1, 6 do CF.Alerts.Show({ key = "k" .. i, text = "n" .. i, seconds = i, sound = 1 }) end
assert(#CF.Alerts.Up() == 4)
CF.Alerts.Show({ key = "k2", text = "again", seconds = 30 })
assert(#CF.Alerts.Up() == 4 and CF.Alerts.Up()[2].text == "again")
T.run(1.5)
assert(#CF.Alerts.Up() == 4 and CF.Alerts.Up()[4].text == "n5")
CF.Alerts.Hide("k2")
assert(CF.Alerts.Up()[4].text == "n6")
T.run(12)
assert(#CF.Alerts.Up() == 0)

-- Messages: a long one is cut up, spread out, and arrives whole.
local got
CF.Comms.On("test", function(text, sender) got = sender .. ":" .. #text .. text:sub(-3) end)
local long = ("x"):rep(2100) .. "end"
assert(CF.Comms.Send("test", long, "PARTY"))
assert(#T.sent == 8, "sent " .. #T.sent .. " at once")
T.run(6)
assert(#T.sent == 11)
for i = #T.sent, 1, -1 do   -- any order
    assert(#T.sent[i][2] <= 255)
    T.fire("CHAT_MSG_ADDON", T.sent[i][1], T.sent[i][2], "PARTY", "Bob")
end
assert(got == "Bob:2103end", tostring(got))
T.sent, T.locked = {}, true
T.run(10)
CF.Comms.Send("test", "one", "RAID"); CF.Comms.Send("test", "two", "RAID")
T.run(5)
assert(#T.sent == 0, "sent while locked")
T.locked = false
T.run(1)
assert(#T.sent == 1 and T.sent[1][2]:match("two$"), "only the newest is sent")
got = nil
for _, m in ipairs({ "junk", "1:test:1:9:2:x", "1:test:1:1:99:x", "1:other:1:1:1:x" }) do T.fire("CHAT_MSG_ADDON", "CVRGE", m, "PARTY", "Bob") end
T.fire("CHAT_MSG_ADDON", "CVRGE", SECRET, "PARTY", "Bob")
assert(got == nil)

-- Items
assert(CF.Items.Owned(5) == 6, tostring(CF.Items.Owned(5)))
assert(CF.Items.Vendor(5) == 25)
local price, from, when = CF.Items.Price(7)
assert(price == 40 and from == "Consumables" and when == 9)
Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(who, id) assert(who == "ConvrgeForever"); return id == 7 and 55 or nil end } } }
assert(CF.Items.Price(7) == 55 and CF.Items.Price(8) == nil)

-- Text on screen: goes away by itself, and a preview gives back what was showing.
local store = {}
local t = CF.Display.Text("t", { label = "Sample", point = { "CENTER", "CENTER", 0, 100 }, db = store })
t:Say("hi", 1, 0, 0, 2)
T.run(1); assert(t:IsShown())
T.run(2); assert(not t:IsShown())
t:Say("stay")
CF.Layout.Open()
assert(t.text:GetText() == "Sample")
CF.Layout.Close()
assert(t:IsShown() and t.text:GetText() == "stay")
t:Clear()

-- Bars and icons take hidden values without looking at them.
local bar, icon = CF.Display.Bar(UIParent), CF.Display.Icon(UIParent)
bar:Style({ width = 100, height = 20, color = { 1, 0, 0 } })
bar:SetRaw(0, SECRET, SECRET)
bar.value:SetText(SECRET)
icon:Style(40); icon:SetCooldown(SECRET, SECRET)
CF.W.FireSkinChanged()
