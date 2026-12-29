-- Consumables: your raid kit for others, and theirs for you, as text or straight to your group.
--
--   M.Share.Text()         your kit and the extras of the raid that's shown, as text
--   M.Share.Read(text)     a shared kit, every value checked: { by, class, spec, items, raid, extras, bad }, or nil and why not
--   M.Share.Take(kit, with)   uses it in place of yours (with: its raid extras too); yours is kept for
--   M.Share.Back()         which puts it back
--   M.Share.Open(), M.Share.OpenOffer()   the window, on what was sent last with the second
--
--   kitShare               a feature: Send to group, on a click only, and hearing of kits others send
--
-- Nobody's kit is ever used without a look at it and a yes. The text: CF.Profiles.Pack("CFKIT1", { by, class, spec,
-- items = { { ids = { itemID, ... }, want, slot = "mh" | "oh" or nil }, ... }, raid = its key, extras = like items }).
-- The same text goes out on the topic "raidkit", to your own party or raid.
--
-- Saved per character in ConvrgeForeverCharDB.consumes (made here, so it's data and no setting):
--   kitBefore = { kit = your kit before the first one you took in, raids = { [raid key] = extras before, or false: untouched } }

local _, CF = ...
local W, Plain = CF.W, CF.Plain
local M, D = CF.modules.consumes, CF.CONSUMES
local K = M.Kits
local S = {}
M.Share = S

local TAG, TOPIC = "CFKIT1", "raidkit"
local MOST_LINES, MOST_IDS, MOST_WANT, MOST_ID = 60, 8, 200, 9999999
local MOST_TEXT = 8000                      -- Comms sends 40 parts of 200 at most
local SEND_EVERY, HEAR_EVERY = 20, 15       -- seconds, from me and from one player
local MOST_OFFERS = 5
local HOME = LE_PARTY_CATEGORY_HOME or 1

local live, win
local offer                                 -- what's being looked at
local offers, heard = {}, {}                -- { key, kit, text }, newest first; [sender] = GetTime()
local sentAt

local function Say(msg) CF.Print(msg, M.title) end
local function Refresh() if win and win:IsShown() then win:Refresh() end end
local function Plural(n, word) return ("%d %s%s"):format(n, word, n == 1 and "" or "s") end
local function ClassName(token) return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token:sub(1, 1) .. token:sub(2):lower() end
local function MyClass() return (select(2, UnitClass("player"))) end

---------------------------------------------------------------------------
-- As text
---------------------------------------------------------------------------
function S.Text()
    local kit, r = K.Mine(), K.Raid()
    local extras = r and K.Copy(K.RaidKit(r).items) or nil
    if extras and #extras == 0 then extras = nil end
    return CF.Profiles.Pack(TAG, { by = CF.PlayerName(), class = MyClass(), spec = kit.preset, items = K.Copy(kit.items),
        raid = extras and r.key or nil, extras = extras })
end

-- A name somebody else sent, safe to save and show.
local function Clean(name)
    if type(name) ~= "string" then return nil end
    name = strtrim((name:gsub("[%c|]", "")))
    if #name > 40 then name = name:sub(1, 40):gsub("[\192-\255][\128-\191]*$", "") end
    return name ~= "" and name or nil
end

local function Whole(v, low, high) return type(v) == "number" and v >= low and v <= high and v == math.floor(v) end

-- An entry made anew from what's right in it, or nil. Nothing of theirs is kept as it came.
local function Entry(e)
    if type(e) ~= "table" or type(e.ids) ~= "table" or not Whole(e.want, 0, MOST_WANT) then return nil end
    if e.slot ~= nil and e.slot ~= "mh" and e.slot ~= "oh" then return nil end
    local n, ids, seen = 0, {}, {}
    for _ in pairs(e.ids) do n = n + 1 end
    if n < 1 or n > MOST_IDS then return nil end
    for i = 1, n do
        local id = e.ids[i]
        if not Whole(id, 1, MOST_ID) then return nil end
        if not seen[id] then seen[id] = true; ids[#ids + 1] = id end
    end
    return { ids = ids, want = e.want, slot = e.slot }
end

-- The entries, how many were no good; nil when it's no list or a huge one.
local function Entries(list)
    if type(list) ~= "table" then return nil end
    local n, out, bad = 0, {}, 0
    for _ in pairs(list) do n = n + 1 end
    if n > MOST_LINES then return nil end
    for i = 1, n do
        local e = Entry(list[i])
        if e then out[#out + 1] = e else bad = bad + 1 end
    end
    return out, bad
end

local function SpecOf(class, key)
    for _, p in ipairs(type(class) == "string" and D.PRESETS[class] or {}) do if p.key == key then return p end end
end

function S.Read(text)
    if type(text) ~= "string" then return nil, "That isn't a raid kit shared from ConvrgeForever." end
    local t, why = CF.Profiles.Unpack(TAG, text)
    if why == "kind" then return nil, "That isn't a raid kit shared from ConvrgeForever." end
    if not t then return nil, "The text is damaged or cut off. Copy all of it and try again." end
    local items, bad = Entries(t.items)
    if not items then return nil, "There's no kit in it that this version can read." end
    local raid = type(t.raid) == "string" and K.RAIDS[t.raid] or nil
    local extras, worse
    if raid then extras, worse = Entries(t.extras) end
    if #items == 0 and not (extras and #extras > 0) then return nil, "There's nothing in that kit." end
    if #items + #(extras or {}) > MOST_LINES then return nil, "That kit is too long." end
    local class = type(t.class) == "string" and D.PRESETS[t.class] and t.class or nil
    local spec = class and SpecOf(class, t.spec)
    return { by = Clean(t.by), class = class, spec = spec and spec.key or nil, specName = spec and spec.name or nil, items = items,
        raid = extras and #extras > 0 and raid.key or nil, extras = extras and #extras > 0 and extras or nil, bad = bad + (worse or 0) }
end

---------------------------------------------------------------------------
-- Using one, and going back
---------------------------------------------------------------------------
function S.Take(kit, with)
    local char, mine = M.char, K.Mine()
    -- A second one taken in doesn't push your own out of the way, unless you made the first one yours by changing it.
    if not (mine.shared and char.kitBefore) then char.kitBefore = { kit = mine, raids = {} } end
    local before = char.kitBefore
    if #kit.items > 0 then
        char.kit = { preset = kit.class == MyClass() and kit.spec or mine.preset, items = K.Copy(kit.items), version = D.VERSION,
            edited = true, shared = true }
    end
    if with and kit.raid then
        if before.raids[kit.raid] == nil then before.raids[kit.raid] = char.raidKits[kit.raid] or false end
        char.raidKits[kit.raid] = { items = K.Copy(kit.extras) }
    end
    K.Refresh()
end

function S.Back()
    local before = M.char.kitBefore
    if type(before) ~= "table" or type(before.kit) ~= "table" then return false end
    M.char.kit, M.char.kitBefore = before.kit, nil
    for key, was in pairs(before.raids or {}) do M.char.raidKits[key] = was or nil end
    K.Refresh()
    return true
end

---------------------------------------------------------------------------
-- With your group
---------------------------------------------------------------------------
local function Channel()
    if not (IsInGroup and Plain(IsInGroup(HOME))) then return nil end
    return IsInRaid and Plain(IsInRaid(HOME)) and "RAID" or "PARTY"
end

local function Locked()
    local fn = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    return fn and fn() and true or false
end

local function CopyText()
    W.TextBox("Share Your Raid Kit", "Press Ctrl-C to copy it, then send it to whoever you like.", S.Text())
end

function S.Send()
    if not live.active then return Say("switch Share kits with your group on first, in /cf > Consumables > Raid Ready.") end
    local channel = Channel()
    if not channel then return Say("you're in no party or raid to send it to.") end
    if Locked() then
        Say("the game doesn't let addons send messages here. Give them the text instead.")
        return CopyText()
    end
    if sentAt and GetTime() - sentAt < SEND_EVERY then return Say("just sent. Give it a moment.") end
    local text = S.Text()
    if #text > MOST_TEXT or not CF.Comms.Send(TOPIC, text, channel) then
        Say("your kit is too long to send. Give them the text instead.")
        return CopyText()
    end
    sentAt = GetTime()
    Say(("raid kit sent to your %s. Those with ConvrgeForever and Share kits with your group on hear of it."):format(channel == "RAID" and "raid" or "party"))
end

local function NameOf(sender)
    if Ambiguate then sender = Ambiguate(sender, "none") end
    return Clean((sender:gsub("%-", " ")))
end

local function Heard(text, sender, channel)
    if not live.active or #text > MOST_TEXT or #sender > 60 or channel ~= Channel() then return end
    local name, me = NameOf(sender), CF.PlayerName()
    if not name or me and NameOf(me):lower() == name:lower() then return end
    if C_FriendList and C_FriendList.IsIgnored then
        local ok, ignored = pcall(C_FriendList.IsIgnored, sender)
        if ok and Plain(ignored) then return end
    end
    local key, now = name:lower(), GetTime()
    if heard[key] and now - heard[key] < HEAR_EVERY then return end
    heard[key] = now
    local kit = S.Read(text)
    if not kit then return end
    kit.by = name                               -- who sent it, not who the text says
    for i, o in ipairs(offers) do
        if o.key == key then
            if o.text == text then return end   -- the same one again
            table.remove(offers, i)
            break
        end
    end
    table.insert(offers, 1, { key = key, kit = kit, text = text })
    offers[MOST_OFFERS + 1] = nil
    Say(name .. " shared a raid kit: /cf consumes shared")
    if live:Opt("alert") and not InCombatLockdown() then
        CF.Alerts.Show({ key = "consumes.shared", text = name .. " shared a raid kit", seconds = 5 })
    end
    Refresh()
end

local function Forget() wipe(offers); wipe(heard); Refresh() end

live = CF:NewFeature("consumes", {
    key = "kitShare", label = "Share kits with your group", page = "ready",
    tip = "Send your raid kit to your party or raid with a click, and hear of kits others send. A kit you're sent is only shown: "
        .. "yours changes when you say so, and can be put back. While it's off nothing is sent or taken in. Sharing as text always works.",
    options = {
        { label = "Send to group", kind = "button", width = 120, click = function() S.Send() end, when = function(f) return f.active end },
        { label = "Share or take in", kind = "button", width = 130, click = function() S.Open() end },
        { key = "alert", label = "Also say it on screen when one arrives", default = true },
    },
    events = {
        GROUP_ROSTER_UPDATE = function() if #offers > 0 and not Channel() then Forget() end end,
        GROUP_LEFT = function(_, category) if category == nil or Plain(category) == HOME then Forget() end end,
    },
    Enable = function(f)
        sentAt = nil
        if not f.listening then
            f.listening = true
            CF.Comms.On(TOPIC, Heard)
        end
        Refresh()
    end,
    Disable = Forget,
})

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local withExtras = true

local function Allow(b, on) b:SetEnabled(on); b:SetAlpha(on and 1 or 0.4) end

-- "Priest (Shadow)", as far as it says.
local function For(kit)
    if not kit.class then return "an unknown class" end
    return ClassName(kit.class) .. (kit.specName and (" (%s)"):format(kit.specName) or "")
end

local function Look(kit)
    offer, withExtras = kit, true
    Refresh()
end

local function Paste()
    W.TextBox("Take In a Raid Kit", "Paste the text you were given. You see what's in it before anything changes.", "", function(text)
        local kit, why = S.Read(text)
        if not kit then return why end
        S.Open()
        Look(kit)
    end)
end

local function Use()
    local kit, with = offer, withExtras
    if not kit then return end
    W.Confirm(("Replace your raid kit with %s? Yours is kept: Put my kit back brings it back."):format(kit.by and "the one from " .. kit.by or "this one"),
        "Replace", function()
            S.Take(kit, with)
            for i, o in ipairs(offers) do if o.kit == kit then table.remove(offers, i) break end end
            offer = nil
            Say("your raid kit was replaced. /cf consumes share has a button to put yours back.")
            Refresh()
        end)
end

local function Rows()
    local rows = {}
    local function Add(list, extra)
        for _, e in ipairs(list or {}) do
            local names = {}
            for i = 2, math.min(#e.ids, 4) do names[#names + 1] = W.ItemName(e.ids[i]) end
            rows[#rows + 1] = { icon = Plain(C_Item.GetItemIconByID(e.ids[1])), title = M.ItemLabel(e.ids[1]), itemID = e.ids[1], value = "Carry " .. e.want,
                below = extra and "Raid extra" or e.slot == "oh" and "Off hand" or nil, dim = extra and not withExtras,
                sub = #names > 0 and "or " .. table.concat(names, ", ") .. (#e.ids > 4 and "..." or "") or nil }
        end
    end
    if offer then
        Add(offer.items)
        Add(offer.extras, true)
    else
        for _, o in ipairs(offers) do
            rows[#rows + 1] = { title = o.kit.by, sub = ("%s: %s"):format(For(o.kit), Plural(#o.kit.items, "item")),
                button = { "Look", function() Look(o.kit) end } }
        end
    end
    return rows
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverKitShare", UIParent, "BackdropTemplate")
    w:SetSize(480, 480)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverKitShare")
    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Share Raid Kits")
    W.Button(w, "x", 22, 20, function() w:Hide() end):SetPoint("TOPRIGHT", -8, -8)

    local function Section(text, y)
        local s = W.Section(w, text)
        s:SetPoint("TOPLEFT", 14, -y)
        s:SetPoint("TOPRIGHT", -14, -y)
    end
    Section("Yours", 38)
    w.mine = W.Text(w, 12, 0.7, 0.72, 0.76)
    W.Span(w.mine, w, 14, 66, nil, 14)
    w.mine:SetWordWrap(false)
    w.copy = W.Button(w, "Copy as text", 110, 22, CopyText)
    w.copy:SetPoint("TOPLEFT", 14, -88)
    w.send = W.Button(w, "Send to group", 110, 22, S.Send)
    w.send:SetPoint("LEFT", w.copy, "RIGHT", 6, 0)
    W.Tooltip(w.send, "To your party or raid. Needs Share kits with your group, on this module's Raid Ready page.")
    w.back = W.Button(w, "Put my kit back", 130, 22, function()
        W.Confirm("Put back the kit you had before you took one in? The one you have now goes.", "Put back", function()
            if S.Back() then Say("your own raid kit is back.") end
            Refresh()
        end)
    end)
    w.back:SetPoint("TOPRIGHT", -14, -88)

    Section("From others", 124)
    w.paste = W.Button(w, "Paste a text", 110, 22, Paste)
    w.paste:SetPoint("TOPLEFT", 14, -152)
    w.use = W.Button(w, "Use this kit", 110, 22, Use)
    w.use:SetPoint("TOPLEFT", 14, -152)
    W.Primary(w.use)
    w.no = W.Button(w, "Don't use it", 100, 22, function()
        for i, o in ipairs(offers) do if o.kit == offer then table.remove(offers, i) break end end
        offer = nil
        w:Refresh()
    end)
    w.no:SetPoint("LEFT", w.use, "RIGHT", 6, 0)
    w.with = W.Check(w, "With its raid extras", function() return withExtras end, function(v) withExtras = v end, nil, function() w:Refresh() end)
    w.with:SetPoint("LEFT", w.no, "RIGHT", 14, 0)
    w.hint = W.Text(w, 11, 0.6, 0.63, 0.67)
    W.Span(w.hint, w, 14, 182, nil, 14)
    w.list = W.Rows(w, 40, 6)
    w.list:SetPoint("TOPLEFT", 14, -216)
    w.list:SetPoint("BOTTOMRIGHT", -14, 14)

    function w:Refresh()
        local kit, r = K.Mine(), K.Raid()
        local spec, extras = K.Preset(kit.preset), r and #K.RaidKit(r).items or 0
        self.mine:SetText(Plural(#kit.items, "item") .. (spec and " for " .. spec.name or "")
            .. (extras > 0 and (", and %d for %s"):format(extras, r.name) or ""))
        Allow(self.send, live.active == true)
        self.back:SetShown(M.char.kitBefore ~= nil)
        self.paste:SetShown(offer == nil)
        self.use:SetShown(offer ~= nil)
        self.no:SetShown(offer ~= nil)
        self.with:SetShown(offer ~= nil and offer.extras ~= nil)
        self.with.Refresh()
        if offer then
            local text = ("%s, for %s: %s"):format(offer.by and "From " .. offer.by or "It doesn't say who made it", For(offer), Plural(#offer.items, "item"))
            if offer.extras then text = text .. (", and %d for %s"):format(#offer.extras, K.RAIDS[offer.raid].name) end
            if offer.class and offer.class ~= MyClass() then text = text .. ". " .. W.C(W.YELLOW, "That isn't your class.") else text = text .. "." end
            if offer.bad > 0 then text = text .. (" %s couldn't be read and %s left out."):format(Plural(offer.bad, "line"), offer.bad == 1 and "is" or "are") end
            self.hint:SetText(text)
        else
            self.hint:SetText(live.active and "Kits sent to your group show here until you leave it. Nothing changes until you say so."
                or "Share kits with your group, on the Raid Ready page, lets your group send you theirs.")
        end
        self.list:SetData(Rows(), "No kits from others.")
    end
    w:SetScript("OnShow", function() w:Refresh() end)
    w:SetScript("OnHide", function() offer = nil end)
    M.OnRefresh(Refresh)        -- item names arrive a moment later
    return w
end

function S.Open()
    win = win or MakeWindow()
    win:Show()
    win:Refresh()
    W.ApplySkin(win)
end

function S.OpenOffer()
    if not offers[1] then Say("nobody has shared a raid kit with you, or you left their group.") end
    S.Open()
    if offers[1] then Look(offers[1].kit) end
end

M.commands.share = { "your kit as text or to your group, or take one in", S.Open }
M.commands.shared = { "the kit somebody in your group shared last", S.OpenOffer }
