-- before: ConvrgeForeverDB = { modules = { loot = true, turnin = false, gold = false, stash = false, fishing = false }, played = { chars = { ["Bank Alt-#70"] = { name = "Bank Alt", realm = "#70", class = "MAGE", faction = "Horde", level = 5 }, ["Other Side-#70"] = { name = "Other Side", realm = "#70", faction = "Alliance" }, ["Far Away-#9"] = { name = "Far Away", realm = "#9", faction = "Horde" }, ["Herb Alt-#70"] = { name = "Herb Alt", realm = "#70", faction = "Horde" }, ["Old-#70"] = { name = "Old", realm = "#70", faction = "Horde" } } } }
-- The mailbox: who can be sent to, what may leave, one mail after another, and every way to stop.
UnitName = function(u) if u == "player" then return "Tester", "Main" end end
RegionalUniqueNamesEnabled = function() return true end
local CF = CF_NS
local L = CF.Loot
local function F(k) return CF:Feature("loot", k) end
local function Said(text)
    for i = #T.printed, 1, -1 do if T.printed[i]:find(text, 1, true) then return true end end
    return false
end
local function Clear() T.printed = {} end

-- A small mail server. bags[slot] = { id, count, quality, bound, locked }
local CLASS = { [100] = { 7, 9 }, [101] = { 7, 5 }, [102] = { 0, 1 }, [103] = { 4, 4, "INVTYPE_CHEST" }, [104] = { 4, 1, "INVTYPE_CHEST" },
    [105] = { 7, 9 }, [106] = { 15, 0 } }
local bags, cursor, form, sent, price = {}, nil, {}, {}, 30
local refuse, money, cod, body = {}, 0, 0, ""
local answer = true             -- true: sent, "fail": refused, nil: no answer
C_Item.GetItemInfoInstant = function(id)
    local c = CLASS[id] or { 15, 0 }
    return id, "", "", c[3] or "", 1, c[1], c[2]
end
C_Container.GetContainerNumSlots = function(b) return b == 0 and 40 or 0 end
C_Container.GetContainerItemInfo = function(b, s)
    local i = b == 0 and bags[s]
    return i and { itemID = i[1], stackCount = i[2], quality = i[3] or 1, isBound = i.bound or false, isLocked = i.locked or false, itemName = "Item " .. i[1] }
end
C_Container.PickupContainerItem = function(_, s) assert(not cursor); if bags[s] then cursor = s; bags[s].locked = true end end
CursorHasItem = function() return cursor ~= nil end
GetCursorInfo = function() if cursor then return "item", bags[cursor][1] end end
ClearCursor = function() if cursor then bags[cursor].locked = nil; cursor = nil end end
ClickSendMailItemButton = function(i, clear)
    if clear then if form[i] then bags[form[i]].locked = nil; form[i] = nil end return end
    if cursor and not refuse[bags[cursor][1]] then form[i] = cursor; cursor = nil end
end
HasSendMailItem = function(i) return form[i] ~= nil end
GetSendMailItem = function(i) local b = form[i] and bags[form[i]]; if b then return "Item " .. b[1], b[1], 1, b[2], 1 end end
GetSendMailPrice = function() local n = 0; for _ in pairs(form) do n = n + 1 end return math.max(1, n) * price end
SetSendMailMoney, SetSendMailCOD = function(v) money = v end, function(v) cod = v end
GetSendMailMoney, GetSendMailCOD = function() return money end, function() return cod end
C_Mail = { IsCommandPending = function() return false end }
SendMail = function(to, subject)
    assert(subject ~= "" and money == 0 and cod == 0)
    local items = {}
    for i = 1, 12 do if form[i] then items[#items + 1] = bags[form[i]][1] end end
    sent[#sent + 1] = { to = to, items = items }
    if not answer then return end
    C_Timer.After(0.2, function()
        if answer == "fail" then T.fire("MAIL_FAILED") return end
        for i = 1, 12 do if form[i] then bags[form[i]] = nil; form[i] = nil end end
        T.fire("MAIL_SEND_SUCCESS")
    end)
end
MailFrame = CreateFrame("Frame", "MailFrame", UIParent); MailFrame:Hide()
SendMailFrame = CreateFrame("Frame", "SendMailFrame", MailFrame)
SendMailNameEditBox = CreateFrame("EditBox", "SendMailNameEditBox", SendMailFrame)
SendMailBodyEditBox = { GetText = function() return body end }
local marks = {}
L.Marks = { Get = function(kind, id) return kind == "mail" and marks[id] or false end, Set = function() end, List = function() return marks end, OnChange = function() end }

local function Show() MailFrame:Show(); T.fire("MAIL_SHOW") end
local function Hide() MailFrame:Hide(); form = {}; for _, i in pairs(bags) do i.locked = nil end; T.fire("MAIL_CLOSED") end
local function Attached() local n = 0; for _ in pairs(form) do n = n + 1 end return n end
local function Button(text)
    for i = #T.frames, 1, -1 do local f = T.frames[i]; if f.text and type(f.text) == "table" and f.text.GetText and f.text:GetText() == text and f:IsShown() then return f end end
end
local function Press(text) local b = assert(Button(text), "no button " .. text); b:Click() end

T.fire("PLAYER_LOGIN"); T.run(12)
CF.Open("loot", "bank")

-- Only this ruleset and faction, never yourself or a first name alone.
local names = {}
for i, a in ipairs(L.Mail.Alts()) do names[i] = a.name end
assert(table.concat(names, ",") == "Bank Alt,Herb Alt", table.concat(names, ","))

-- Off: the mailbox is left as it was.
Show(); assert(not Button("Trade goods")); Hide()

-- Attaching by kind
F("mailAlts"):Set(true)
bags = { { 100, 5 }, { 101, 20 }, { 100, 1, bound = true }, { 102, 3 }, { 103, 1, 2 }, { 104, 1, 2 }, { 105, 2 }, { 106, 1 } }
CF.Protect.Keep(105, true)
Show()
Press("Trade goods"); T.run(3)
assert(Attached() == 2 and form[1] == 1 and form[2] == 2 and Said("Attached 2 stacks"), "bound and kept things stay")
Press("Gear you can't use"); T.run(3)
assert(Attached() == 3 and form[3] == 5, "plate only for a shaman")
refuse[102] = true
Clear(); Press("Consumables"); T.run(3)
assert(Attached() == 3 and not cursor and Said("wouldn't take it"))
refuse = {}
assert(#sent == 0, "attaching never sends")
Hide()

-- Recent names, without your own characters.
Show(); SendMail("Some Friend", "x"); T.run(1); SendMail("Herb Alt", "x"); T.run(1)
local recent = CF.db.loot.mail.recent["#70:Horde"]
assert(#recent == 1 and recent[1] == "Some Friend")
Hide(); F("mailAlts"):Set(false); sent = {}

-- The plan
F("mailSend"):Set(true)
local function Fresh()
    form, cursor, sent = {}, nil, {}
    bags = { { 100, 5 }, { 101, 20 }, { 105, 2 }, { 106, 1 }, { 101, 7, bound = true } }
    Clear()
end
Fresh()
local rules = {}
CF.db.loot.mail.rules["#70:Horde"] = rules
assert(#L.Mail.Plan({}).mails == 0, "no rules, nothing goes")
rules.herbs, rules.cloth, rules.marked = "Herb Alt", "Bank Alt", "Bank Alt"
marks[106] = true
local plan = L.Mail.Plan({})
assert(#plan.mails == 2 and plan.mails[1].to == "Bank Alt" and #plan.mails[1].items == 2 and plan.price == 90)
assert(#plan.mails[2].items == 1, "the kept herb stays")
marks[105] = true
assert(#L.Mail.Plan({}).held == 1, "a marked item that's protected says why")
marks[105] = nil
rules.herbs = "Far Away"
assert(#L.Mail.Plan({}).mails == 1, "not one of your characters here")
rules.herbs = "Herb Alt"
for i = 11, 25 do bags[i] = { 101, 20 } end
assert(#L.Mail.Plan({}).mails == 3 and #L.Mail.Plan({}).mails[1].items == 12, "twelve to a mail")

-- Sending
local function Go() L.Mail.Send(); Press("Send") end
Fresh(); Go(); T.run(1); assert(#sent == 0 and Said("Open a mailbox"))
ConvrgeForeverMailSend:Hide()
Show(); Fresh(); Go(); T.run(10)
assert(#sent == 2 and sent[1].to == "Bank Alt" and #sent[1].items == 2 and sent[2].to == "Herb Alt" and sent[2].items[1] == 100)
assert(Said("Sent 3 stacks in 2 mails.") and bags[3] and bags[5], table.concat(T.printed, "\n"))

-- Nothing on a mail that's half written.
Fresh(); body = "Hello"; Go(); T.run(5); assert(#sent == 0 and Said("half written")); body = ""

-- An item protected after the list was shown stays; the rest goes.
Fresh(); L.Mail.Send(); CF.Protect.Keep(101, true); Press("Send"); T.run(10)
assert(bags[2] and #sent == 2 and #sent[1].items == 1 and sent[1].items[1] == 106, "protected in the meantime")
CF.Protect.Keep(101, false)
-- One swapped for something else in the meantime, too.
Fresh(); L.Mail.Send(); bags[2] = { 777, 1 }; bags[1][2] = 4; Press("Send"); T.run(10)
assert(#sent == 1 and bags[2] and bags[1], "moved meanwhile")

-- Refused: stops there, gives the attachments back.
Fresh(); answer = "fail"; Go(); T.run(10)
assert(#sent == 1 and Attached() == 0 and Said("refused the mail") and Said("Nothing was sent"))
-- No answer: stops, and says it might have gone.
Fresh(); answer = nil; Go(); T.run(30)
assert(#sent == 1 and Said("didn't answer") and Said("may still"))
answer = true
-- Closed halfway: no second mail.
Fresh(); Go(); T.run(0.3); assert(#sent == 1); Hide(); T.run(20)
assert(#sent == 1 and Said("the mailbox closed"))
-- Something else on the mail right before it goes.
Show(); Fresh()
local click = ClickSendMailItemButton
ClickSendMailItemButton = function(i, c) click(i, c); if not c and i == 2 then bags[9] = { 999, 1 }; form[8] = 9 end end
Go(); T.run(10); assert(#sent == 0 and Said("attachments changed") and not form[1], "an extra attachment")
ClickSendMailItemButton = click
-- More postage than shown: stops, and shows the right sum the next time.
Fresh(); L.Mail.Send(); price = 50; Press("Send"); T.run(10)
assert(#sent == 0 and Said("postage is higher") and Attached() == 0 and L.Mail.Plan({}).price == 150)
Go(); T.run(10); assert(#sent == 2)
-- Money that can't be taken off the mail.
Fresh(); local set = SetSendMailMoney; SetSendMailMoney = function() money = 5 end
Go(); T.run(10); assert(#sent == 0 and Said("money was set")); SetSendMailMoney, money = set, 0
-- Combat, and switching it off.
Fresh(); T.combat = true; Go(); T.run(2); assert(#sent == 0); T.combat = false
Fresh(); Go(); T.run(0.1); F("mailSend"):Set(false); T.run(10); assert(#sent <= 1 and not Button("Send to alts..."))
-- Hidden item values are never picked up.
F("mailSend"):Set(true); Fresh(); bags[1].bound, bags[2].bound = SECRET, SECRET
assert(#L.Mail.Plan({}).mails == 1); Hide()
F("mailSend"):Set(false)

-- Mail running out
local inbox = {}
GetInboxNumItems = function() return #inbox, #inbox end
GetInboxHeaderInfo = function(i) local m = inbox[i]; return nil, nil, m[1], m[2], m[3], m[4], m[5], m[6] end
InboxItemCanDelete = function(i) return inbox[i][7] end
local e = F("mailExpiry")
e:Set(true); T.run(10)
Show()
inbox = { { "Friend", "Stuff", 0, 0, 1.5, 2, false }, { "Letter", "Hi", 0, 0, 0.5, nil, false }, { "AH", "Sold", 500, 0, 20, nil, true }, { "Seller", "Pay me", 0, 900, 1, 1, false } }
T.fire("MAIL_INBOX_UPDATE")
local box = CF.db.loot.mail.box["Tester Main-#70"]
assert(#box.mails == 3 and box.mails[2].subject == "Stuff" and box.mails[2].back and box.mails[1].cod == 900, "letters don't count")
Hide()
-- An empty list right after opening isn't believed, one later is.
local keep = inbox; inbox = {}
Show(); T.fire("MAIL_INBOX_UPDATE"); assert(#CF.db.loot.mail.box["Tester Main-#70"].mails == 3); Hide(); T.run(5)
assert(#CF.db.loot.mail.box["Tester Main-#70"].mails == 3)
Clear(); e:Set(false); e:Set(true); T.run(10)
assert(Said("1 mail about to run out, the first in 1 day"), table.concat(T.printed, "\n"))
box.mails[2].ends = os.time() - 5
Clear(); e:Set(false); e:Set(true); T.run(10); assert(Said("may have run out"))
Clear(); e:Set(false); e:Set(true); T.run(10); assert(not Said("may have run out"), "said once")
L.Mail.Waiting()
Show(); T.run(3); T.fire("MAIL_INBOX_UPDATE"); assert(#CF.db.loot.mail.box["Tester Main-#70"].mails == 0)
