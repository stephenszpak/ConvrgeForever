-- before: ConvrgeForeverDB = { modules = { journal = true } }
-- Library books: the data, what's handed in, pins, the call when close, the list.
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.run(3)
local CF, J, Map = CF_NS, CF_NS.Journal, CF_NS.Map
local done, items = {}, {}
C_QuestLog.IsQuestFlaggedCompleted = function(id) return done[id] or false end
C_Item.GetItemCount = function(id) return items[id] or 0 end
UnitLevel = function() return 20 end
local books, lost = J.Books(), 0
assert(#books == 37)
for _, b in ipairs(books) do
    assert(b.item > 200000 and b.quest > 78000 and b.level and b.state == "missing", b.name)
    if #b.places == 0 then lost = lost + 1 end
    for _, p in ipairs(b.places) do assert(p[2] > 0 and p[2] < 1 and p[3] > 0 and p[3] < 1 and p[4] ~= "", b.name) end
end
assert(lost == 1)
Map.Go = function(map, x, y, name) T.went = { map, x, y, name } end
T.map, T.pos = 1413, { 0.62, 0.36 }
local calls = {}
CF.Alerts.Show = function(a) calls[#calls + 1] = a end
local f = CF:Feature("journal", "libraryBooks")
f:Set(true); T.run(4)
assert(#calls == 1 and calls[1].text:find("Baxtan"), "Ratchet's is near"); T.run(10); assert(#calls == 1)
T.OpenMap(1413)
local function Pins() local n = 0; for _, p in ipairs(T.frames) do if p.x and p.icon and p.icon:GetTexture() == "Interface\\Icons\\INV_Misc_Book_09" and p:IsShown() and p:GetParent():IsShown() then n = n + 1; p.OnTip(p, GameTooltip) end end return n end
assert(Pins() == 3, "three in The Barrens")
items[208800] = 1; T.fire("BAG_UPDATE_DELAYED"); T.run(2)
local a, b, c = J.BookCount(); assert(a == 0 and b == 1 and c == 37 and Pins() == 2)
SlashCmdList.CONVRGEFOREVER("books")
local w = ConvrgeForeverBooks
assert(#w.list.data == 37 and w.list.data[1].name:find("Baxtan") and w.sum:GetText():find("0 of 10 for the next"))
for _, r in ipairs(w.list.data) do r.tip(GameTooltip); r.onClick() end
w.next:Click(); assert(T.went[4] == "Secrets of the Dreamers", T.went[4])
w.lib:Click(); assert(T.went[4] == "Owen Thadd" or T.went[4] == "Garion Wendell")
for i = 1, 10 do done[books[i].quest] = true end
w:Refresh(); assert(w.sum:GetText():find("is ready"))
done[78150] = true; w:Refresh(); assert(w.sum:GetText():find("10 of 20"))
f:Set(false); T.OpenMap(1413); assert(Pins() == 0)
