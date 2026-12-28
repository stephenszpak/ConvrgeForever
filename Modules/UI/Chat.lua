-- Interface: chat, and names over heads. A filter for trade spam, zones next to
-- the names of people who talk, thank-yous for buffs, and the game's own names
-- over heads on one card.
--
-- Chat text and names can be hidden values (while the client locks chat down in
-- encounters and PvP matches): those messages are always left as they are.

local _, CF = ...
local M = CF.modules.ui
local Q = CF.QoL
local W = CF.W
local Plain = CF.Plain
local Chat = {}
CF.Chat = Chat

local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2

local function Feature(def)
    def.page = "chat"
    return CF:NewFeature("ui", def)
end

local function Say(msg) CF.Print(msg, "Chat") end

local function Text(v)
    v = Plain(v)
    if type(v) == "string" and v ~= "" then return v end
end

local function Number(v)
    v = Plain(v)
    if type(v) == "number" and v > 0 then return v end
end

-- Links write the surname after a "-", names after a space: one spelling for both.
local function NameKey(name) return (name:gsub("%-", " "):lower()) end

local function IsMe(name, guid)
    if guid then return guid == Plain(UnitGUID("player")) end
    local full, first = CF.PlayerName()
    if not (name and full) then return false end
    local key = NameKey(name)
    return key == NameKey(full) or key == NameKey(first)
end

local function Filter(add, event, fn)
    local set
    if ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter then
        set = add and ChatFrameUtil.AddMessageEventFilter or ChatFrameUtil.RemoveMessageEventFilter
    else
        set = add and ChatFrame_AddMessageEventFilter or not add and ChatFrame_RemoveMessageEventFilter
    end
    if set then set(event, fn) end
end

---------------------------------------------------------------------------
-- Trade spam: reading a message
---------------------------------------------------------------------------
local WORD = "[^%w_\128-\255]+"      -- anything that isn't part of a word, in any language

-- Lower case, only words, one space around each: " wts port sw if 1g ".
local function Words(text) return " " .. text:lower():gsub(WORD, " "):gsub("^ ", ""):gsub(" $", "") .. " " end

-- Links stand for things: "_link_" for an item, "_guild_" for a guild's own link.
local function Mark(kind, label)
    kind = kind:lower()
    if kind == "spell" then return " " .. label .. " " end    -- a mage's [Portal: Ironforge]
    if kind:find("^club") then return " _guild_ " end
    return " _link_ "
end

local function Read(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:|]*:", ""):gsub("|r", "")
        :gsub("|T.-|t", " "):gsub("|A.-|a", " "):gsub("{[^{}]*}", " ")
    local plain = text:gsub("|H[^|]*|h(.-)|h", " %1 ")
    local marked = text:gsub("|H(%a+)[^|]*|h(.-)|h", Mark)
    return { low = marked:lower(), words = Words(marked), all = Words(plain) }
end

local function Any(s, list)
    for _, p in ipairs(list) do if s:find(p) then return true end end
    return false
end

local function Swap(s, list, with)
    for _, p in ipairs(list) do s = s:gsub(p, with) end
    return s
end

-- Where the last of these starts before `stop`, or 0.
local function Last(s, list, stop)
    local best = 0
    for _, p in ipairs(list) do
        local from = 1
        while true do
            local at = s:find(p, from)
            if not at or at >= stop then break end
            if at > best then best = at end
            from = at + 1
        end
    end
    return best
end

-- One of `b` within the next n words after one of `a`. Returns the words between too.
local function Near(s, a, b, n)
    for _, p in ipairs(a) do
        local from = 1
        while true do
            local at, stop = s:find(p, from)
            if not at then break end
            local tail, count = " ", 0
            for word in s:sub(stop):gmatch("%S+") do
                count = count + 1
                if count > n then break end
                tail = tail .. word .. " "
                if Any(" " .. word .. " ", b) then return true, tail end
            end
            from = at + 1
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Trade spam: the kinds. Each asks for a clear sign that someone is offering
-- the thing; a message that could be a buyer or a group stays.
---------------------------------------------------------------------------
-- They want to buy, so you may be the seller.
local BUYING = { " wtb ", " want to buy ", " wanna buy ", " looking to buy ", " buying " }
-- Someone asking who sells it, not selling it.
local ASKING = {
    " any ?one selling ", " any ?one doing ", " any ?one offering ", " any ?one boosting ", " any ?one recruiting ",
    " any %w+ selling ", " any %w+ doing ", " any %w+ offering ", " any %w+ boosting ", " any %w+ recruiting ",
    " who sells ", " who is selling ", " how much ", " where can i ", " is any ?one ",
}
local WANT = { " lf ", " looking for ", " need ", " needs ", " want ", " wants ", " wanting ", " seeking ", " any ", " any ?one ",
    " some ?one ", " can i ", " could i ", " get ", " iso " }
local PAYING = { " paying ", " will pay ", " can pay ", " tipping ", " will tip ", " can tip ", " ll tip ", " pls ", " plz ", " please " }
local SELLING = { " wts ", " selling ", " sell ", " sells ", " for sale ", " offering ", " _offer_ " }
-- "Anyone need a port?" is an offer.
local OFFERS = { " any ?one needs? ", " any ?one needing ", " any ?one want ", " any ?one wants ", " any ?one wanting ",
    " any ?one looking for ", " if you need ", " if u need ", " if you want ", " if you re looking for ", " who needs ", " who wants " }
local GROUP = { " lfm ", " lf%d+m? ", " lf%d+ ", " lf tanks? ", " lf heal%w* ", " lf dps ", " lf more ", " lf last ",
    " need tanks? ", " need heal%w* ", " need dps ", " need %d+ dps ", " need %d+ heal%w* ", " need %d+ more ", " last spot " }
local PRICE = { " %d+ ?gp? ", " %d+ ?gold ", " %d+ ?s ", " %d+ ?silver ", " %d+g%d+s? " }
local CONTACT = { " w ", " whisper ", " whispers ", " pst ", " pm ", " dm ", " msg ", " message ", " inv ", " invite " }

local PORTS = { " ports? ", " portals? ", " teleports? ", " teles? ", " summons? ", " summoning ", " summs? ", " sums " }
local NOT_PORTS = { " dark portal ", " portal trainer ", " portal rooms? ", " portal quest ", " summoning stone ", " summon stone ", " summons? stones? " }
local PLURAL = { " ports ", " portals ", " teleports ", " summons ", " summs ", " mage ", " lock ", " warlock ", " services? " }
local PORT_SIGNS = { " tips ", " services? ", " taxi ", " available " }
local CITIES = { " sw ", " stormwind ", " if ", " ironforge ", " darn ", " darna ", " darnassus ", " org ", " og ", " orgrimmar ",
    " uc ", " undercity ", " tb ", " thunder ?bluff ", " theramore ", " stonard " }

local function Ports(t)
    local s = Swap(Swap(t.words, NOT_PORTS, " "), OFFERS, " _offer_ ")
    local first
    for _, p in ipairs(PORTS) do
        local at = s:find(p)
        if at and (not first or at < first) then first = at end
    end
    if not first or Any(s, PAYING) and not Any(s, SELLING) then return false end
    local sell, want, item = Last(s, SELLING, first), Last(s, WANT, first), Last(s, { " _link_ " }, first)
    if want > sell then return false end                 -- "LF port", "need a summon"
    if sell > 0 and item < sell then return true end     -- "WTS ports", not "WTS [Sword], can summon"
    if s:find(" _link_ ") or Any(s, GROUP) then return false end
    if Any(s, SELLING) or Any(s, PORT_SIGNS) then return true end
    if not Any(s, PLURAL) then return false end
    local cities = 0
    for _, c in ipairs(CITIES) do if s:find(c) then cities = cities + 1 end end
    return cities >= 2 or Any(s, PRICE)
end

local PEOPLE = { " members? ", " people ", " players? ", " raiders? ", " more ", " socials? ", " heal%w* ", " dps ", " tanks? ",
    " classes ", " levels ", " levelers ", " newbies ", " friends ", " everyone " }
local GUILD_SIGNS = { " guild ", " members? ", " raiders? ", " join ", " core ", " roster ", " socials? ", " casual ", " semi ",
    " hardcore ", " level%w* ", " raid times? ", " community " }
local GUILD_WANT = { " lf ", " looking for ", " need ", " want ", " seeking ", " searching for ", " find ", " any ", " any ?one ", " know ", " join " }
local OURS = { " our ", " us ", " my ", " we " }

local function Guild(t)
    local s = Swap(t.words, { " guild runs? ", " guild raids? ", " guild groups? " }, " _run_ ")
    if s:find(" _guild_ ") then return true end
    if s:find(" charter ") then return false end
    local tag = t.low:find("<%s*[^<>]+>") and true or false
    local named = s:find(" guilds? ") and true or false
    local recruits = Any(s, { " recruit ", " recruits ", " recruiting ", " recruitment " })
    if not (tag or named or recruits) then return false end
    if named and not tag then
        -- "Priest looking for a raiding guild": not the guild looking for people.
        local asks, between = Near(s, GUILD_WANT, { " guilds? " }, 6)
        if asks and not Any(between, PEOPLE) and not Any(between, OURS) then return false end
    end
    if Any(s, GROUP) and not recruits and not Any(s, { " our guild ", " join us ", " join our " }) then return false end
    if recruits then return tag or named or not Any(s, GROUP) end
    if tag then return Any(s, GUILD_SIGNS) end
    if s:find(" _link_ ") or Any(s, SELLING) then return false end
    return Any(s, { " join us ", " join our ", " join my ", " new guild " }) or Any(s, CONTACT) or (Near(s, { " lf ", " looking for ", " need ", " seeking ", " accepting ", " inviting ", " welcoming " }, PEOPLE, 6))
end

local BOOSTS = { " boosts? ", " boosting ", " boosted runs? ", " carry ", " carries ", " carrys ", " power ?level%w* ", " power ?lvl%w* ",
    " aoe runs? ", " wts %w+ runs? ", " selling %w+ runs? ", " wts %w+ %w+ runs? ", " selling %w+ %w+ runs? " }
local NOT_BOOSTS = { " speed boost ", " xp boost ", " exp boost ", " stat boost ", " damage boost ", " dps boost ", " no boost%w* ",
    " not a boost ", " carry me ", " carry us ", " carry more ", " carry any ?more ", " t carry ", " cannot carry ", " carry bags? " }
local BOOST_SIGNS = { " spots? ", " slots? ", " per run ", " a run ", " each ", " cheap ", " fast ", " available ", " services? ", " customers? ", " hourly " }

local function Boost(t)
    local s = Swap(Swap(t.words, NOT_BOOSTS, " "), OFFERS, " _offer_ ")
    local first
    for _, p in ipairs(BOOSTS) do
        local at = s:find(p)
        if at and (not first or at < first) then first = at end
    end
    if not first or Any(s, PAYING) and not Any(s, SELLING) then return false end
    local sell, want, item = Last(s, SELLING, first + 1), Last(s, WANT, first), Last(s, { " _link_ " }, first)
    if want > sell then return false end
    if sell > 0 then return item < sell end
    if s:find(" _link_ ") then return false end
    return first == 1 and s:find("^ %w+ing ") ~= nil or Any(s, SELLING) or Any(s, BOOST_SIGNS) or Any(s, PRICE) or Any(s, CONTACT)
end

-- Sites people mention for good reasons.
local FINE_SITES = { "wowhead", "youtube", "youtu%.be", "twitch", "discord", "warcraftlogs", "curseforge", "battle%.net", "blizzard",
    "reddit", "wago%.io", "softres", "raidres", "google" }
local SITES = { "www%.", "%w+ ?[%.,] ?com%f[^%w]", "%w+%.net%f[^%w]", "%w+%.cn%f[^%w]", "%w+%.shop%f[^%w]", "%w+%.store%f[^%w]", "%w+%.gg%f[^%w]" }
local MONEY = { "%$ ?%d", "%d ?%$", "%d ?usd%f[^%w]", "%d ?eur%f[^%w]", "%d ?euros?%f[^%w]", "€ ?%d", "%d ?€", "£ ?%d", "%d ?£" }
local METAL = { " gold bars? ", " gold ores? ", " gold rods? ", " gold rings? ", " gold neck%w* ", " gold dust ", " gold power ", " gold thorn " }
local GOLD_TALK = { " cheap ", " cheapest ", " safe ", " fast ", " delivery ", " stock ", " coupon ", " discount ", " price ", " trusted " }

local function GoldSeller(t)
    local s = Swap(t.words, METAL, " _metal_ ")
    local gold = s:find(" gold ") or s:find(" golds ") or s:find(" %d+k? ?g ") or s:find(" %d+k ")
    local pitch = gold or Any(s, { " power ?level%w* ", " accounts? ", " boost%w* ", " delivery ", " coupon " })
    if Any(s, { " paypal ", " skype " }) and pitch then return true end
    if Any(t.low, MONEY) and pitch then return true end
    local site = Any(t.low, SITES) and not Any(t.low, FINE_SITES)
    if site and pitch then return true end
    if s:find(" _link_ ") then return false end
    if Any(s, { " wts gold ", " selling gold ", " sell gold ", " cheap gold ", " cheapest gold ", " gold for sale ", " buy gold " }) then
        return s:find(" wts gold $") ~= nil or s:find(" gold for sale ") ~= nil or Any(s, GOLD_TALK)
            or s:find(" wts gold %d") ~= nil or s:find(" selling gold %d") ~= nil
    end
    local after = s:gsub(" selling ", " wts "):match(" wts %d+k? ?go?l?d?(%f[%W].*)$")
    if after then return not after:find("^ worth ") and not after:find("^ %w*bag") end
    return Any(s, { " wts %w* ?accounts? ", " selling %w* ?accounts? ", " accounts? for sale " })
end

local KINDS = {
    { "ports", Ports, "Portals and summons" },
    { "guilds", Guild, "Guild recruiting" },
    { "boosts", GoldSeller, "Gold sellers" },
    { "boosts", Boost, "Boosts" },
}

-- "boost*, my thing" as a list of patterns for Words(): whole words, or their start with a *.
local function WordList(text)
    local list = {}
    for item in (text or ""):gmatch("[^,\n]+") do
        local open = item:find("%*%s*$") ~= nil
        local words = Words(item)
        if #words > 2 then list[#list + 1] = { text = strtrim(item), find = open and words:sub(1, -2) or words } end
    end
    return list
end

local function Match(words, list)
    for _, w in ipairs(list) do if words:find(w.find, 1, true) then return w.text end end
end

-- Why this message is spam, or nil. on = { ports, guilds, boosts } says which kinds count.
function Chat.Spam(text, on)
    local t = Read(text)
    if Any(t.words, BUYING) or Any(t.words, ASKING) then return nil end
    for _, k in ipairs(KINDS) do if on[k[1]] and k[2](t) then return k[3] end end
end

---------------------------------------------------------------------------
-- Trade spam: the filter
---------------------------------------------------------------------------
-- The game's channels by number, the same in every language.
local TRADE, GENERAL, LFG = { [2] = true, [42] = true, [45] = true, [46] = true }, { [1] = true, [47] = true }, { [24] = true, [26] = true }
local LOG_MAX, CACHE_MAX = 200, 100
local MIN_REPEAT = 12      -- "wts lw 1g" can be said twice

local spam
local log = {}             -- newest first: { when, name, channel, why, text }
Chat.log = log
local UpdateLog

local function ReadWords(f)
    f.hide, f.never = WordList(f:Opt("words")), WordList(f:Opt("never"))
end

local function InScope(f, id)
    return TRADE[id] or (GENERAL[id] and f:Opt("general")) or (LFG[id] and f:Opt("lfg")) or false
end

local function AlwaysShown(f, name, words)
    if Match(words, f.never) then return true end
    local key = Words(name)
    for _, w in ipairs(f.never) do
        -- A first name on its own is enough.
        if key == w.find or key:sub(1, #w.find) == w.find then return true end
    end
    return false
end

local function Repeated(f, name, words, line)
    if #words < MIN_REPEAT then return false end
    local now, id = GetTime(), NameKey(name) .. "\n" .. words
    local seen = f.seen[id]
    if seen and now - seen.at < f:Opt("minutes") * 60 then return seen.line ~= line end
    if not seen then
        f.seenCount = f.seenCount + 1
        if f.seenCount > 500 then
            f.seenCount = 1
            for k, s in pairs(f.seen) do
                if now - s.at >= f:Opt("minutes") * 60 then f.seen[k] = nil else f.seenCount = f.seenCount + 1 end
            end
        end
    end
    f.seen[id] = { at = now, line = line }
    return false
end

local function Judge(f, text, name, guid, line)
    local t = Read(text)
    if AlwaysShown(f, name, t.all) then return nil end
    local why
    local own = Match(t.all, f.hide)
    if own then why = "Your word: " .. own end
    if not why then
        why = Chat.Spam(text, { ports = f:Opt("ports"), guilds = f:Opt("guilds"), boosts = f:Opt("boosts") })
    end
    if not why and f:Opt("repeats") and not Any(t.words, BUYING) and Repeated(f, name, t.all, line) then why = "Repeated" end
    if why and (IsMe(name, guid) or Q.Known(name, guid)) then return nil end
    return why
end

-- Runs once per chat window for every message, so the answer is kept by the message's number.
local function SpamFilter(_, _, text, name, _, channel, _, flags, zoneChannel, _, base, _, line, guid)
    local f = spam
    text, name, zoneChannel, line, guid = Text(text), Text(name), Plain(zoneChannel), Plain(line), Text(guid)
    if not (f.active and text and name and zoneChannel) or not InScope(f, zoneChannel) then return false end
    if Plain(flags) == "GM" or Plain(flags) == "DEV" then return false end
    local known = line and line ~= 0
    if known and f.judged[line] ~= nil then return f.judged[line] end
    local ok, why = CF.Try(f.key, Judge, f, text, name, guid, known and line or GetTime())
    local hide = ok and why ~= nil
    if known then
        f.judgedCount = f.judgedCount + 1
        if f.judgedCount > CACHE_MAX then f.judged, f.judgedCount = {}, 1 end
        f.judged[line] = hide
    end
    if hide then
        table.insert(log, 1, { when = date("%H:%M"), name = name, channel = Text(base) or Text(channel) or "", why = why, text = text })
        log[LOG_MAX + 1] = nil
        if UpdateLog then UpdateLog() end
    end
    return hide
end

local function AlwaysShow(f, name)
    name = NameKey(name):gsub("(%S)(%S*)", function(a, b) return a:upper() .. b end)
    if not AlwaysShown(f, name, " ") then
        local list = strtrim(f:Opt("never") or "")
        f:SetOpt("never", list == "" and name or (list:gsub(",%s*$", "") .. ", " .. name))
        ReadWords(f)
        CF.RefreshCurrent()     -- the list may be on the page behind
    end
    Say(name .. "'s messages are never hidden now.")
end

---------------------------------------------------------------------------
-- Trade spam: what was hidden
---------------------------------------------------------------------------
local COLUMNS = { { 40 }, { 130 }, { 140 }, { 260, flex = true } }
local window

local function MakeLog(f)
    local w = CreateFrame("Frame", "ConvrgeForeverHiddenChat", UIParent, "BackdropTemplate")
    w:SetSize(700, 360)
    w:SetPoint("CENTER")
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverHiddenChat")

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Hidden Messages")
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 14, 34, nil, 14)
    w.hint:SetText("Since you logged in or reloaded. Click a line to pick that person, point at it to read all of it.")

    local head = W.ListHeader(w, COLUMNS, { "Time", "Who", "Why", "Message" })
    head:SetPoint("TOPLEFT", 14, -56)
    head:SetPoint("TOPRIGHT", -14, -56)
    w.list = W.List(w, COLUMNS, 20, 11)
    w.list:SetPoint("TOPLEFT", 14, -76)
    w.list:SetPoint("BOTTOMRIGHT", -14, 44)

    w.show = W.Button(w, "Always show this person", 180, 22, function()
        if w.pick then AlwaysShow(f, w.pick.name) end
    end)
    w.show:SetPoint("BOTTOMLEFT", 14, 12)
    local clear = W.Button(w, "Clear", 90, 22, function() wipe(log); w.pick = nil; w.Update() end)
    clear:SetPoint("LEFT", w.show, "RIGHT", 8, 0)
    w.close = W.Button(w, "Close", 90, 22, function() w:Hide() end)
    w.close:SetPoint("BOTTOMRIGHT", -14, 12)

    function w.Update()
        local rows = {}
        for i, e in ipairs(log) do
            rows[i] = {
                cols = { e.when, e.name, e.why, e.text },
                mark = e == w.pick,
                onClick = function() w.pick = e; w.Update() end,
                tip = function(tt)
                    tt:SetText(e.name, 1, 1, 1)
                    tt:AddLine(e.text, 0.9, 0.9, 0.9, true)
                    tt:AddLine(e.why .. (e.channel ~= "" and (", in " .. e.channel) or ""), 0.55, 0.55, 0.55)
                end,
            }
        end
        w.list:SetData(rows, "Nothing hidden yet.")
        w.show:SetAlpha(w.pick and 1 or 0.4)
    end
    return w
end

UpdateLog = function() if window and window:IsShown() then window.Update() end end

local function Skin() if window then W.ApplySkin(); if W.EUI() and W.skin.Shell then W.skin.Shell(window) end end end
W.OnSkinChanged(Skin)

local function OpenLog(f)
    if not window then window = MakeLog(f); Skin() end
    window.pick = nil
    window:Show()
    window.Update()
end

local function FreshJudge(f)
    f.judged, f.judgedCount = {}, 0
    ReadWords(f)
end

spam = Feature({
    key = "spamFilter", label = "Trade spam filter", group = "Filter",
    tip = "Hides the kinds of messages you pick in Trade. Friends, guild, your group and anyone who wants to buy something are never hidden.",
    options = {
        { key = "ports", label = "Portals and summons for sale", default = true },
        { key = "guilds", label = "Guild recruiting", default = true },
        { key = "boosts", label = "Boosts and gold sellers", default = true },
        { key = "repeats", label = "Repeated messages", default = true, tip = "The first one stays, the same words from the same person don't." },
        { key = "minutes", label = "Minutes until it may repeat", kind = "stepper", min = 1, max = 60, big = 5, default = 10,
          when = function(f) return f:Opt("repeats") end },
        { key = "general", label = "In General too", default = false },
        { key = "lfg", label = "In Looking for Group too", default = false },
        { key = "words", label = "Also hide", kind = "text", width = 300, default = "", placeholder = "words, separated by commas",
          tip = "Whole words or phrases. End one with * to match the start of a word: boost* also hides \"boosting\"." },
        { key = "never", label = "Never hide", kind = "text", width = 300, default = "", placeholder = "words or names, with commas",
          tip = "Messages with these words, or from these people, always stay." },
        { label = "See what was hidden", kind = "button", width = 160, click = OpenLog },
    },
    Enable = function(f)
        f.seen, f.seenCount = {}, 0
        FreshJudge(f)
        Filter(true, "CHAT_MSG_CHANNEL", SpamFilter)
    end,
    Changed = FreshJudge,
    Disable = function(f)
        Filter(false, "CHAT_MSG_CHANNEL", SpamFilter)
        if window then window:Hide() end
        f.seen, f.judged = nil, nil
    end,
})

---------------------------------------------------------------------------
-- Zones: what we know about where people are
---------------------------------------------------------------------------
local zones
local where = {}      -- [GUID or name key] = { zone, level, at }
local whereCount = 0

local function Learn(name, guid, zone, level)
    zone, name, guid, level = Text(zone), Text(name), Text(guid), Number(level)
    if not zone or not (name or guid) then return end
    local key = name and NameKey(name)
    local e = guid and where[guid] or key and where[key]
    if not e then
        if whereCount > 3000 then where, whereCount = {}, 0 end     -- a long evening in a big guild
        e = {}
        whereCount = whereCount + 1
    end
    e.zone, e.level, e.at = zone, level or e.level, GetTime()
    if guid then where[guid] = e end
    if key then where[key] = e end
    return e
end

local function GroupUnit(guid)
    if not guid then return nil end
    local raid = IsInRaid()
    for i = 1, raid and GetNumGroupMembers() or IsInGroup() and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitGUID(unit)) == guid then return unit, raid and i end
    end
end

-- Things the client can tell right now, no asking around.
local function LookUp(name, guid)
    local unit, index = GroupUnit(guid)
    if unit then
        local map = C_Map and C_Map.GetBestMapForUnit and Plain(C_Map.GetBestMapForUnit(unit))
        local info = map and C_Map.GetMapInfo(map)
        local zone = info and info.name
        if not zone and index and GetRaidRosterInfo then zone = select(7, GetRaidRosterInfo(index)) end
        if zone then return Learn(name, guid, zone, UnitLevel(unit)) end
    end
    if guid and C_BattleNet and C_BattleNet.GetGameAccountInfoByGUID then
        local a = Plain(C_BattleNet.GetGameAccountInfoByGUID(guid))
        if a and Plain(a.isOnline) and Text(a.areaName) then return Learn(name, guid, a.areaName, a.characterLevel) end
    end
end

-- The zone (and level) of someone, when it's known and fresh. For other files too:
-- nil while the feature is off.
function Chat.ZoneOf(name, guid)
    if not (zones and zones.active) then return nil end
    name, guid = Text(name), Text(guid)
    local e = LookUp(name, guid) or guid and where[guid] or name and where[NameKey(name)]
    if e and GetTime() - e.at <= zones:Opt("minutes") * 60 then return e.zone, e.level end
end

local function ReadGuild(f)
    if not (IsInGuild() and GetNumGuildMembers and GetGuildRosterInfo) or GetTime() - (f.guildAt or -10) < 5 then return end
    f.guildAt = GetTime()
    for i = 1, GetNumGuildMembers() or 0 do
        local name, _, _, level, _, zone, _, _, online, _, _, _, _, _, _, _, guid = GetGuildRosterInfo(i)
        if Plain(online) then Learn(name, guid, zone, level) end
    end
end

local function ReadFriends()
    if not (C_FriendList and C_FriendList.GetNumFriends and C_FriendList.GetFriendInfoByIndex) then return end
    for i = 1, C_FriendList.GetNumFriends() or 0 do
        local a = C_FriendList.GetFriendInfoByIndex(i)
        if a and Plain(a.connected) then Learn(a.name, a.guid, a.area, a.level) end
    end
end

-- Ask the server for a fresh guild list now and then, so its zones stay true.
local function AskGuild()
    if IsInGuild() and not InCombatLockdown() and C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end
end

local function ReadWho(f)
    if not (C_FriendList and C_FriendList.GetNumWhoResults and C_FriendList.GetWhoInfo) then return end
    for i = 1, C_FriendList.GetNumWhoResults() or 0 do
        local a = C_FriendList.GetWhoInfo(i)
        if a then Learn(a.fullName, nil, a.area, a.level) end
    end
    -- An answer that went to the Who list instead of chat: say it, if we asked.
    local asked = f.asked
    if not asked then return end
    f:After(0.3, function()
        if f.asked ~= asked then return end
        f.asked = nil
        local zone = Chat.ZoneOf(asked)
        if zone then Say(("%s is in %s."):format(asked, zone)) end
    end)
end

-- Short /who answers are lines of chat. Read with the game's own wording, when the zone comes last in it.
local whoLines
local function ReadWhoLine(f, msg)
    msg = Text(msg)
    if not msg or not msg:find("|Hplayer:", 1, true) then return end
    if not whoLines then
        whoLines = {}
        for _, key in ipairs({ "WHO_LIST_GUILD_FORMAT", "WHO_LIST_FORMAT" }) do
            local text = _G[key]
            if type(text) == "string" and text:find("^|Hplayer:%%s|h") and text:find("%%s$") and not text:find("%%%d%$") then
                text = text:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%d", "%%d+"):gsub("%%s", ".-")
                whoLines[#whoLines + 1] = "^|Hplayer:([^|:]+)[^|]*" .. text:sub(#"|Hplayer:.-" + 1, -3) .. "([^|]+)$"
            end
        end
    end
    for _, p in ipairs(whoLines) do
        local name, zone = msg:match(p)
        if name then
            Learn(name, nil, zone, tonumber(msg:match("|h: %D*(%d+)")))
            f.asked = nil
            return
        end
    end
end

---------------------------------------------------------------------------
-- Zones: other ConvrgeForever users
---------------------------------------------------------------------------
local SHARED = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true }
local ANSWER_GAP = 120

local function Channels()
    local list = {}
    if IsInGuild() then list[1] = "GUILD" end
    if IsInGroup(INSTANCE) then list[#list + 1] = "INSTANCE_CHAT"
    elseif IsInRaid() then list[#list + 1] = "RAID"
    elseif IsInGroup() then list[#list + 1] = "PARTY" end
    return list
end

local function SendZone(f, channel)
    local zone = f:Opt("share") and Text(GetRealZoneText())
    if not zone then return end
    for _, c in ipairs(Channels()) do
        local last = f.sent[c]
        if (not channel or c == channel) and not (last and last.zone == zone and GetTime() - last.at < 10) then
            f.sent[c] = { zone = zone, at = GetTime() }
            CF.Comms.Send("zone", zone, c)
        end
    end
end

local function ShareSoon(f)
    if f.sharing or not f:Opt("share") then return end
    f.sharing = true
    f:After(3, function() f.sharing = nil; SendZone(f) end)
end

local function AskOthers(f)
    if not f:Opt("ask") or f.askedAt and GetTime() - f.askedAt < 30 then return end
    f.askedAt = GetTime()
    for _, c in ipairs(Channels()) do CF.Comms.Send("zoneask", "", c) end
end

local function Listen(f)
    if f.listening then return end
    f.listening = true
    CF.Comms.On("zone", function(zone, sender, channel)
        if not f.active or not f:Opt("ask") or not SHARED[channel] or IsMe(sender) then return end
        if #zone > 60 or zone:find("[%c|]") or strtrim(zone) == "" then return end
        Learn(sender, nil, zone)
    end)
    CF.Comms.On("zoneask", function(_, sender, channel)
        if not f.active or not f:Opt("share") or not SHARED[channel] or IsMe(sender) then return end
        if GetTime() - (f.answered[channel] or -ANSWER_GAP) < ANSWER_GAP then return end
        f.answered[channel] = GetTime()
        -- Not everyone in the guild at once.
        f:After(math.random(1, 8), function() SendZone(f, channel) end)
    end)
end

---------------------------------------------------------------------------
-- Zones: showing them
---------------------------------------------------------------------------
local SHOW_IN = {}
for _, t in ipairs({ "WHISPER", "WHISPER_INFORM", "GUILD", "OFFICER", "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER",
    "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER", "CHANNEL" }) do SHOW_IN["CHAT_MSG_" .. t] = true end

local function ZoneName(event, shown, _, name, _, _, _, _, zoneChannel, _, base, _, _, guid)
    local f = zones
    if not f.active or not SHOW_IN[Plain(event) or ""] or type(Plain(shown)) ~= "string" then return nil end
    name, guid = Text(name), Text(guid)
    if IsMe(name, guid) then return nil end
    if Plain(zoneChannel) == 1 then
        -- "General - Durotar": everyone in it is there, so remember it but don't repeat it.
        local here = Text(base) and base:match("^.- %- (.+)$")
        if here then Learn(name, guid, here) end
        return nil
    end
    local zone, level = Chat.ZoneOf(name, guid)
    if not zone then return nil end
    if level and f:Opt("level") then zone = level .. ", " .. zone end
    return shown .. " |cff9d9d9d(" .. zone .. ")|r"
end

local function CanWho()
    if not (C_FriendList and C_FriendList.SendWho and EventRegistry and EventRegistry.RegisterCallback) then return false end
    local rule = C_GameRules and C_GameRules.IsGameRuleActive and Enum and Enum.GameRule and Enum.GameRule.IngameWhoListDisabled
    return not (rule and C_GameRules.IsGameRuleActive(rule))
end

local LINK = "addon:ConvrgeForever:where:"

local function WhereLink(_, _, text, name, ...)
    local plain, who = Text(text), Text(name)
    if not (plain and who and zones.active and zones:Opt("link")) or who:find("[|:]") or not CanWho() then return false end
    if Chat.ZoneOf(who, Text((select(10, ...)))) then return false end
    return false, plain .. " |cff4fc3f7|H" .. LINK .. who .. "|h[Where?]|h|r", name, ...
end

-- The game only takes a /who from a click, and this is one.
local function LinkClicked(f, link)
    link = Text(link)
    if not f.active or not link or link:sub(1, #LINK) ~= LINK or not CanWho() then return end
    local name = link:sub(#LINK + 1)
    if GetTime() - (f.whoAt or -5) < 5 then Say("One moment, the game allows one search every few seconds.") return end
    f.whoAt, f.asked = GetTime(), name:gsub("%-", " ")
    local target = C_NameUtil and C_NameUtil.ReplaceSurnameSeparatorWithLinkSeparator
        and C_NameUtil.ReplaceSurnameSeparatorWithLinkSeparator(name) or name
    C_FriendList.SendWho((WHO_TAG_EXACT or WHO_TAG_NAME or "n-") .. target, Enum.SocialWhoOrigin and Enum.SocialWhoOrigin.Item)
end

-- The Group Finder knows where each leader is but doesn't show it. The game writes this
-- line anew each time, so adding to it is safe and is gone at the next update.
local function GroupRow(f, row)
    if not f:Opt("finder") or not C_LFGList.GetSearchResultLeaderInfo then return end
    local id = row and Plain(row.resultID)
    local leader = id and Plain(C_LFGList.GetSearchResultLeaderInfo(id))
    local zone = leader and Text(leader.areaName)
    if not zone then return end
    Learn(leader.name, nil, zone, leader.level)
    local line = row.ActivityName
    local text = line and Text(line:GetText())
    if text then line:SetText(text .. " |cff9d9d9d(" .. zone .. ")|r") end
end
local function HookFinder(f)
    if LFGBrowseSearchEntry_Update then f:Hook(nil, "LFGBrowseSearchEntry_Update", GroupRow) end
end

local function ZonesStart(f)
    AskGuild()
    f:After(4, function() SendZone(f); AskOthers(f) end)
end

zones = Feature({
    key = "chatZones", label = "Zones in chat", group = "People",
    tip = "Shows where people are next to their name, when the game has told us: guild, friends, your group, General chat and /who searches you did. Nobody else's zone can be known.",
    options = {
        { key = "level", label = "Show their level too", default = false },
        { key = "minutes", label = "Forget after (minutes)", kind = "stepper", min = 1, max = 60, big = 5, default = 10 },
        { key = "link", label = "A \"Where?\" link on whispers", default = false,
          tip = "Shown when the zone isn't known. Click it to look that person up with one /who." },
        { key = "finder", label = "Leaders' zones in the Group Finder", default = false },
        { key = "ask", label = "Ask other players", default = false,
          tip = "Asks ConvrgeForever users in your guild and group for their zone. Only those who share it answer." },
        { key = "share", label = "Share my zone", default = false,
          tip = "Tells ConvrgeForever users in your guild and group which zone you're in. Only the zone's name." },
    },
    events = {
        PLAYER_ENTERING_WORLD = ZonesStart,
        GUILD_ROSTER_UPDATE = ReadGuild,
        FRIENDLIST_UPDATE = ReadFriends,
        WHO_LIST_UPDATE = ReadWho,
        CHAT_MSG_SYSTEM = ReadWhoLine,
        ZONE_CHANGED_NEW_AREA = ShareSoon,
        GROUP_JOINED = function(f) f:After(3, function() SendZone(f); AskOthers(f) end) end,
        ADDON_LOADED = HookFinder,
    },
    Enable = function(f)
        f.sent, f.answered = {}, {}
        f.sharing, f.asked, f.guildAt, f.askedAt = nil, nil, nil, nil
        if f:Opt("ask") or f:Opt("share") then Listen(f) end
        if ChatFrameUtil and ChatFrameUtil.AddSenderNameFilter then ChatFrameUtil.AddSenderNameFilter(ZoneName) end
        Filter(true, "CHAT_MSG_WHISPER", WhereLink)
        if EventRegistry and EventRegistry.RegisterCallback then EventRegistry:RegisterCallback("SetItemRef", LinkClicked, f) end
        HookFinder(f)
        ReadGuild(f)
        ReadFriends()
        ZonesStart(f)
        f:Every(60, function()
            AskGuild()
            if f:Opt("ask") and GetTime() - (f.askedAt or 0) >= f:Opt("minutes") * 60 then AskOthers(f) end
        end)
    end,
    Changed = function(f, option)
        if option == "share" or option == "ask" then
            if f:Opt("ask") or f:Opt("share") then Listen(f) end
            if option == "share" then ShareSoon(f) else AskOthers(f) end
        end
    end,
    Disable = function()
        if ChatFrameUtil and ChatFrameUtil.RemoveSenderNameFilter then ChatFrameUtil.RemoveSenderNameFilter(ZoneName) end
        Filter(false, "CHAT_MSG_WHISPER", WhereLink)
        if EventRegistry and EventRegistry.UnregisterCallback then EventRegistry:UnregisterCallback("SetItemRef", zones) end
        where, whereCount = {}, 0
    end,
})

---------------------------------------------------------------------------
-- Thanks for the buff
---------------------------------------------------------------------------
local LONG = 60       -- seconds: shorter ones are heals over time, shields and the like
local THANKS = "Thank you, %s!"

local function ThanksAllowed(f)
    if f.refused or not CF.AurasReadable() or UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then return false end
    if Plain(UnitIsAFK("player")) or IsInInstance() then return false end
    return not (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown())
end

-- Full name and first name of a player we have a GUID for.
local function PlayerByGUID(guid)
    local unit = UnitTokenFromGUID and Text(UnitTokenFromGUID(guid))
    local name, second
    if unit then name, second = UnitName(unit)
    elseif GetPlayerInfoByGUID then name, second = select(6, GetPlayerInfoByGUID(guid)) end
    name, second = Text(name), Text(second)
    if not name or name == UNKNOWNOBJECT then return nil end
    if not second or name:find(" ", 1, true) then return name, name:match("^%S+") end
    local unique = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    return name .. (unique and " " or "-") .. second, name
end

local function Thank(f, guid)
    f.waiting[guid] = nil
    if not ThanksAllowed(f) then return end
    local name, first = PlayerByGUID(guid)
    if not name then return end
    f.thanked[guid] = GetTime()
    f.sending = GetTime()
    if f:Opt("how") == "whisper" then
        local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
        local text = strtrim(f:Opt("text") or "")
        if text == "" then text = THANKS end
        if send then send((text:gsub("%%s", function() return first end)):sub(1, 255), "WHISPER", nil, name) end
    elseif C_ChatInfo and C_ChatInfo.PerformEmote then C_ChatInfo.PerformEmote("THANK", name)
    elseif DoEmote then DoEmote("THANK", name) end
end

local function Caster(aura)
    local id = Number(aura.auraInstanceID)
    local guid = id and C_UnitAuras and C_UnitAuras.GetAuraCasterGUID and Text(C_UnitAuras.GetAuraCasterGUID("player", id))
    if guid then return guid end
    local unit = Text(aura.sourceUnit)
    return unit and Text(UnitGUID(unit))
end

local function NewBuffs(f, unit, info)
    if Plain(unit) ~= "player" then return end
    info = Plain(info)
    if type(info) ~= "table" or Plain(info.isFullUpdate) then return end
    local added = Plain(info.addedAuras)
    if type(added) ~= "table" or not ThanksAllowed(f) or GetTime() < f.quietUntil then return end
    for _, aura in ipairs(added) do
        local a = Plain(aura)
        local length = a and Number(a.duration)
        if length and Plain(a.isHelpful) and (length >= LONG or f:Opt("short")) then
            local guid = Caster(a)
            if guid and guid:find("^Player%-") and guid ~= Plain(UnitGUID("player")) and not f.waiting[guid]
                and GetTime() - (f.thanked[guid] or -1e6) >= f:Opt("minutes") * 60
                and (f:Opt("group") or not GroupUnit(guid)) then
                -- A moment later, so two buffs in a row get one thank-you.
                f.waiting[guid] = true
                f:After(2, function() Thank(f, guid) end)
            end
        end
    end
end

-- If the client won't take it from an addon, stop trying.
local function Refused(f, addon)
    if Plain(addon) ~= CF.name or not f.sending or GetTime() - f.sending > 1 or f.refused then return end
    f.refused = true
    Say("The game didn't let us send that thank-you, so there won't be more until you switch this off and on.")
end

Feature({
    key = "buffThanks", label = "Thank people for buffs", group = "People",
    tip = "When someone passing by buffs you, says thanks. Not in combat, dungeons, raids or battlegrounds, or while you're away.",
    options = {
        { key = "how", label = "With", kind = "choice", default = "emote", choices = { { "emote", "/thank" }, { "whisper", "A whisper" } } },
        { key = "text", label = "Whisper", kind = "text", width = 280, default = THANKS, tip = "%s is their first name.",
          when = function(f) return f:Opt("how") == "whisper" end },
        { key = "minutes", label = "Minutes until the same person again", kind = "stepper", min = 1, max = 240, step = 1, big = 10, default = 30 },
        { key = "group", label = "Thank people in my group too", default = false },
        { key = "short", label = "Also for short ones", default = false, tip = "Buffs under a minute, like heals over time and shields." },
    },
    events = {
        UNIT_AURA = NewBuffs,
        PLAYER_ENTERING_WORLD = function(f) f.quietUntil = GetTime() + 5 end,
        ADDON_ACTION_BLOCKED = Refused,
        ADDON_ACTION_FORBIDDEN = Refused,
    },
    Enable = function(f)
        f.waiting, f.thanked, f.quietUntil, f.sending, f.refused = {}, f.thanked or {}, 0, nil, nil
    end,
})

---------------------------------------------------------------------------
-- Names over heads: the game's own settings. Each option leaves them alone
-- until it's set, and what you had is kept in db.cvars like in Everyday.
---------------------------------------------------------------------------
local NAMES = {
    own = { "UnitNameOwn" },
    friends = { "UnitNameFriendlyPlayerName" },
    enemies = { "UnitNameEnemyPlayerName" },
    pets = { "UnitNameFriendlyMinionName", "UnitNameFriendlyPetName", "UnitNameEnemyMinionName", "UnitNameEnemyPetName" },
    titles = { "UnitNamePlayerPVPTitle" },
    guild = { "UnitNamePlayerGuild" },
}
-- The same four settings the game's own NPC names menu writes.
local NPC_CVARS = { "UnitNameFriendlySpecialNPCName", "UnitNameHostleNPC", "UnitNameInteractiveNPC", "UnitNameNPC" }
local NPCS = { none = "0000", quest = "1000", hostile = "1100", all = "0001" }

local function WantedNames(f)
    local want = {}
    if not f.active then return want end
    for option, cvars in pairs(NAMES) do
        local v = f:Opt(option)
        if v == "show" or v == "hide" then
            for _, cvar in ipairs(cvars) do want[cvar] = v == "show" and "1" or "0" end
        end
    end
    local set = NPCS[f:Opt("npcs")]
    for i, cvar in ipairs(set and NPC_CVARS or {}) do want[cvar] = set:sub(i, i) end
    return want
end

local function ApplyNames(f)
    CF.AfterCombat("ui.cvars." .. f.key, function()
        local want = WantedNames(f)
        local all = M.db.cvars or {}
        local mine = all[f.key] or {}
        for cvar, old in pairs(CF.DeepCopy(mine)) do
            if want[cvar] == nil then
                SetCVar(cvar, old)
                mine[cvar] = nil
            end
        end
        for cvar, value in pairs(want) do
            local now = GetCVar(cvar)
            if now ~= nil then
                if mine[cvar] == nil then mine[cvar] = now end
                if now ~= value then SetCVar(cvar, value) end
            end
        end
        all[f.key] = next(mine) and mine or nil
        M.db.cvars = all
    end)
end

local function NameOption(key, label)
    return { key = key, label = label, kind = "choice", default = "leave",
        choices = { { "leave", "As it is" }, { "show", "Show" }, { "hide", "Hide" } } }
end

local names = Feature({
    key = "overheadNames", label = "Names over heads", group = "Names",
    tip = "The game's own settings for names, in one place. Your settings come back when you switch this off.",
    options = {
        NameOption("own", "Your own name"),
        NameOption("friends", "Friendly players"),
        NameOption("enemies", "Enemy players"),
        { key = "npcs", label = "NPCs", kind = "choice", default = "leave",
          choices = { { "leave", "As it is" }, { "none", "None" }, { "quest", "Quest" }, { "hostile", "Quest and hostile" }, { "all", "All" } } },
        NameOption("pets", "Pets"),
        NameOption("titles", "Players' titles"),
        NameOption("guild", "Guild names"),
    },
    Enable = ApplyNames, Changed = ApplyNames, Disable = ApplyNames,
})

-- Switched off by a new profile, or with the whole module: put things back here.
CF.On("PLAYER_ENTERING_WORLD", function()
    if not names.active and M.db.cvars and M.db.cvars[names.key] then ApplyNames(names) end
end)
