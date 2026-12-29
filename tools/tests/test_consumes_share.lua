-- before: T_CLASS = "PRIEST"; T.class = "PRIEST"; ConvrgeForeverDB = { modules = { consumes = true } }
-- Raid kits shared as text and with the group: checked, looked at first, and yours can be put back.
local CF = CF_NS
T.sent = {}
local group, raid, locked = false, false, false
IsInGroup = function() return group end
IsInRaid = function() return raid end
C_ChatInfo.InChatMessagingLockdown = function() return locked end
T.fire("PLAYER_LOGIN"); T.run(1)
local M, f = CF.modules.consumes, CF:Feature("consumes", "kitShare")
local S, K, char = M.Share, M.Kits, M.char
local Pack = function(t) return CF.Profiles.Pack("CFKIT1", t) end

-- There and back
M.char.raid = "ony"
local mine = K.Mine()
local t = assert(S.Read(S.Text()))
assert(t.by == "Tester" and t.class == "PRIEST" and t.spec == mine.preset and #t.items == #mine.items and t.bad == 0)
assert(t.raid == "ony" and #t.extras == 2 and t.items[1].ids[1] == mine.items[1].ids[1] and t.items[1] ~= mine.items[1])

-- What isn't believed
assert(select(2, S.Read("rubbish")):find("isn't a raid kit") and select(2, S.Read(S.Text():sub(1, -9))):find("damaged"))
assert(not S.Read(nil) and not S.Read(CF.Profiles.Pack("CF1", { items = {} })))
local good = { ids = { 13512 }, want = 2 }
for _, bad in ipairs({ { ids = { 13512 }, want = 201 }, { ids = { 13512 }, want = -1 }, { ids = { 13512 }, want = 1.5 }, { ids = { 13512 } },
    { ids = {}, want = 1 }, { ids = { "13512" }, want = 1 }, { ids = { 1.5 }, want = 1 }, { ids = { 0 }, want = 1 }, { ids = { 99999999 }, want = 1 },
    { ids = { [2] = 13512 }, want = 1 }, { ids = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }, want = 1 }, { ids = { 1 }, want = 1, slot = "x" }, { want = 1 }, "x", 5 }) do
    local r = S.Read(Pack({ items = { good, bad } }))
    assert(r and #r.items == 1 and r.bad == 1)
    assert(not S.Read(Pack({ items = { bad } })))
end
local long = {}
for i = 1, 61 do long[i] = good end
assert(not S.Read(Pack({ items = long })) and not S.Read(Pack({ items = "x" })) and not S.Read(Pack({})))
t = S.Read(Pack({ by = "|cffff0000Eve\n|r", class = "NOBODY", spec = "x", raid = "zz", extras = { good }, items = { { ids = { 5, 5 }, want = 0, slot = "oh", note = "|Hbad" } } }))
assert(t.by == "cffff0000Ever" and not t.class and not t.spec and not t.raid and not t.extras)
assert(#t.items[1].ids == 1 and t.items[1].slot == "oh" and t.items[1].note == nil)

-- Taking one in: a look, a yes, and the way back, also after a reload
local text = Pack({ by = "Dora Dane", class = "PRIEST", spec = "healer", items = { good }, raid = "ony", extras = { good, good } })
local theirs = S.Read(text)
SlashCmdList.CONVRGEFOREVER("consumes share"); local w = ConvrgeForeverKitShare
assert(w:IsShown() and not w.back:IsShown() and not w.use:IsShown())
w.paste:Click(); ConvrgeForeverTextBox.edit:SetText("junk"); ConvrgeForeverTextBox.ok:Click()
assert(ConvrgeForeverTextBox:IsShown() and not w.use:IsShown())
ConvrgeForeverTextBox.edit:SetText(text); ConvrgeForeverTextBox.ok:Click()
assert(w.use:IsShown() and w.hint:GetText():find("Dora Dane", 1, true) and w.hint:GetText():find("1 item", 1, true), w.hint:GetText())
assert(char.kit == mine and not char.kitBefore, "only looked at")
w.use:Click(); assert(char.kit == mine, "still asks")
local p = T.popups[#T.popups]; p.data()
assert(#char.kit.items == 1 and char.kit.edited and char.kit.preset == "healer" and #char.raidKits.ony.items == 2)
assert(char.kitBefore.kit == mine and w.back:IsShown())
-- A second one doesn't push yours out, and newer defaults don't replace it
S.Take(S.Read(Pack({ class = "MAGE", spec = "fire", items = { good, good } })), true)
assert(char.kitBefore.kit == mine and #char.kit.items == 2 and char.kit.preset == "healer", "a mage's spec isn't yours")
char.kitBefore = CF.DeepCopy(char.kitBefore)         -- what a reload leaves
w.back:Click(); T.popups[#T.popups].data()
assert(#char.kit.items == #mine.items and not char.kitBefore and #char.raidKits.ony.items == 2 and char.raidKits.ony.items[1].ids[1] == 16309)
assert(not S.Back())
-- Changed since: then it's yours, and that's what's kept
S.Take(theirs, false); assert(char.raidKits.ony.items[1].ids[1] == 16309, "without the extras")
char.kit.shared = nil; local changed = char.kit
S.Take(theirs, false); assert(char.kitBefore.kit == changed)

-- Sending: only on a click, with the feature on, in a group, when the game allows it
w.send:Click(); S.Send(); assert(#T.sent == 0)
f:Set(true); S.Send(); assert(#T.sent == 0 and T.printed[#T.printed]:find("not in a party or raid"))
group = true; T.fire("GROUP_ROSTER_UPDATE"); T.run(5); assert(#T.sent == 0, "nothing by itself")
locked = true; ConvrgeForeverTextBox:Hide(); S.Send(); assert(#T.sent == 0 and ConvrgeForeverTextBox:IsShown() and S.Read(ConvrgeForeverTextBox.edit:GetText()), "as text instead")
locked = false; S.Send(); T.run(20)
assert(#T.sent > 0 and T.sent[1][3] == "PARTY" and T.sent[1][2]:find("^1:raidkit:"))
local n, whole = #T.sent, ""
for _, m in ipairs(T.sent) do whole = whole .. m[2]:match("^1:raidkit:%d+:%d+:%d+:(.*)$") end
assert(S.Read(whole), "arrives whole")

-- Hearing: shown, never used by itself
local function Hear(body, from, channel)
    for i = 1, math.ceil(#body / 200) do
        T.fire("CHAT_MSG_ADDON", "CVRGE", ("1:raidkit:7:%d:%d:%s"):format(i, math.ceil(#body / 200), body:sub((i - 1) * 200 + 1, i * 200)), channel or "PARTY", from)
    end
end
local function Told() local c = 0; for _, l in ipairs(T.printed) do if l:find("shared a raid kit: /cf consumes shared", 1, true) then c = c + 1 end end return c end
local before = char.kit
Hear(text, "Tester"); Hear(text, "Dora-Dane", "GUILD"); Hear("junk", "Gus"); assert(Told() == 0, "me, another channel, junk")
Hear(text, "Dora-Dane"); assert(Told() == 1 and char.kit == before)
Hear(Pack({ by = "Boss", items = { good, good } }), "Dora-Dane"); assert(Told() == 1, "too soon")
T.run(20); Hear(text, "Dora-Dane"); assert(Told() == 1, "the same again")
T.run(20); Hear(Pack({ by = "Boss", items = { good, good } }), "Dora-Dane"); assert(Told() == 2)
SlashCmdList.CONVRGEFOREVER("consumes shared")
assert(w.use:IsShown() and w.hint:GetText():find("From Dora Dane", 1, true) and w.hint:GetText():find("2 items", 1, true), w.hint:GetText())
w:Hide(); w:Show(); assert(not w.use:IsShown() and #w.list.data == 1, "one for each sender")
for i = 1, 9 do Hear(text, "Player" .. ("abcdefghi"):sub(i, i)) end
w:Refresh(); assert(#w.list.data == 5, "a few in all")
T.fire("CHAT_MSG_ADDON", SECRET, SECRET, SECRET, SECRET)
-- Leaving the group, or switching off, forgets them
group = false; T.fire("GROUP_ROSTER_UPDATE"); assert(#w.list.data == 0)
Hear(text, "Zed"); assert(#w.list.data == 0, "not in that group")
group, raid = true, true; T.run(20); Hear(text, "Zed", "RAID"); assert(#w.list.data == 1)
f:Set(false); assert(#w.list.data == 0)
T.run(20); Hear(text, "Zed", "RAID"); assert(#w.list.data == 0 and #T.sent == n)
assert(char.kit == before)
-- An older client without the lock question
C_ChatInfo.InChatMessagingLockdown = nil; f:Set(true); S.Send(); T.run(15); assert(#T.sent > n and T.sent[#T.sent][3] == "RAID")
