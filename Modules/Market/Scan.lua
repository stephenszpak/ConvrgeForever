-- The Market: reading the whole auction house, and sharing prices with the guild.
--
--   scan          a button under the auction house. A full scan is one question for everything (ReplicateItems),
--                 allowed every 15 minutes for all addons together; in between, and when it's preferred, the
--                 browse pages are read one after another. Full scans other addons ask for are read along
--   guildPrices   prices to and from guild members who have this on too
--
--   A.Scan.Start(), .Stop(), .Running(), .Wait()    seconds until a full scan is allowed again
--
-- Saved: db.fullScanAt = time() of the last full scan anybody asked for (the account's, like the limit)
--
-- Guild messages, topic "prices": "h~<id>" says somebody listens; "p~<id>~<side>~<item>.<suffix>.<low>.<usual>.
-- <quantity>.<minutes ago>;..." in base 36, a dozen items at a time. Nothing is sent until somebody listens.

local _, CF = ...
local A = CF.Market
local M = CF.modules.market
local W, Plain = CF.W, CF.Plain
local floor, max, min = math.floor, math.max, math.min
local S = {}
A.Scan = S

local PAGE = "prices"
local LIMIT = 15 * 60
local ANSWER = 90                   -- seconds the game gets for a full scan before we give up
local WEAPON, ARMOR = 2, 4
local PASSES = 20                   -- seconds to wait for item links that load late
-- Item classes, for reading page by page: a search somebody disturbs only costs one of them.
local CLASSES = { 0, 1, 2, 4, 5, 6, 7, 9, 11, 12, 13, 15 }

local scan              -- the feature
local job               -- the scan that's running: { kind, step = text, part = 0..1, over }
local other             -- another addon asked for a full scan: GetTime() then
local box

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end
local function Draw() if box and box:IsShown() then box:Update() end end

function S.Running() return job ~= nil end
function S.Wait()
    local at = M.db and M.db.fullScanAt
    local left = at and at + LIMIT - time() or 0
    return left > 0 and left <= LIMIT and left or 0
end

local function End(j, why)
    if j.over then return end
    j.over = true
    if job == j then job = nil end
    if j.ask then A.Stop(j.ask) end
    if why then
        Say(why)
    else
        A.ScannedAt(time())
        if scan:Opt("say") then Say(("prices of %d items read%s."):format(j.items or 0, (j.left or 0) > 0 and (", %d auctions left out because the game didn't say what they were"):format(j.left) or "")) end
    end
    Draw()
end
function S.Stop() if job then End(job, "the scan was stopped. Nothing it hadn't finished was kept.") end end

---------------------------------------------------------------------------
-- A full scan
---------------------------------------------------------------------------
-- Some work every frame: fn() does one thing and returns true when all is done.
local function Spread(j, fn, done)
    local function Go()
        if j.over then return end
        local stop = debugprofilestop and debugprofilestop() + 8
        for i = 1, 100000 do
            local ok, finished = CF.Try("scan", fn)
            if not ok then return End(j, "the scan stopped at an error, see /cf report.") end
            if finished then return done() end
            if stop and debugprofilestop() > stop or not stop and i >= 500 then break end
        end
        C_Timer.After(0, Go)
    end
    Go()
end

local function Save(j)
    local keys, at = {}, 0
    for key in pairs(j.found) do keys[#keys + 1] = key end
    j.items = #keys
    if #keys == 0 then return End(j, "the auction house sent nothing. Try again later.") end
    local now = time()
    Spread(j, function()
        at = at + 1
        local key = keys[at]
        if not key then return true end
        local flat, rows, n = j.found[key], {}, 0
        for i = 1, #flat, 2 do rows[#rows + 1] = { price = flat[i], quantity = flat[i + 1] }; n = n + flat[i + 1] end
        table.sort(rows, function(a, b) return a.price < b.price end)
        A.Saw(key, rows[1].price, n, A.Usual(rows), "scan", now)
        j.found[key] = nil
        j.part = 0.9 + 0.1 * at / #keys
    end, function() End(j) end)
end

local AskAgain = {}
-- One auction into j.found. Returns false when its link hasn't loaded.
local function Take(j, i)
    local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id = C_AuctionHouse.GetReplicateItemInfo(i)
    count, buyout, id = Num(count), Num(buyout), Num(id)
    if not (id and id > 0) then return false end
    if not (count and count > 0 and buyout and buyout > 0) then return true end      -- only a bid
    local key = id
    local class = select(6, C_Item.GetItemInfoInstant(id))
    if class == WEAPON or class == ARMOR then      -- it may be "of the" something, and only its link says so
        local link = Plain(C_AuctionHouse.GetReplicateItemLink(i))
        if type(link) ~= "string" then
            if not AskAgain[id] and C_Item.RequestLoadItemDataByID then AskAgain[id] = true; C_Item.RequestLoadItemDataByID(id) end
            return false
        end
        key = A.Key(link) or id
    end
    local list = j.found[key]
    if not list then list = {}; j.found[key] = list end
    list[#list + 1] = buyout / count
    list[#list + 1] = count
    return true
end

local function Late(j, list, pass)
    if #list == 0 or pass > PASSES then
        j.left = #list
        return Save(j)
    end
    j.step = "Waiting for item names"
    Draw()
    C_Timer.After(1, function()
        if j.over then return end
        local still, at = {}, 0
        Spread(j, function()
            at = at + 1
            local i = list[at]
            if not i then return true end
            if not Take(j, i) then still[#still + 1] = i end
        end, function() Late(j, still, pass + 1) end)
    end)
end

local function Read(j)
    local n, at, late = Num(C_AuctionHouse.GetNumReplicateItems()) or 0, 0, {}
    j.reading, j.step, j.found = true, "Reading auctions", {}
    wipe(AskAgain)
    if n == 0 then return End(j, "the auction house sent nothing. Try again later.") end
    Spread(j, function()
        if at >= n then return true end
        if not Take(j, at) then late[#late + 1] = at end
        at = at + 1
        j.part = 0.9 * at / n
        if at % 2000 == 0 then Draw() end
    end, function() Late(j, late, 1) end)
end

local Pages

local function Full()
    local j = { kind = "full", step = "Waiting for the auction house", part = 0 }
    job = j
    local tries = 0
    local function Send()
        if j.over then return end
        tries = tries + 1
        -- After the question on its way, and when the game is ready for the next.
        local ready = not C_AuctionHouse.IsThrottledMessageSystemReady or C_AuctionHouse.IsThrottledMessageSystemReady()
        if not ready and tries < 60 then return C_Timer.After(0.25, Send) end
        j.sent = true
        C_AuctionHouse.ReplicateItems()
        C_Timer.After(ANSWER, function()
            if j.over or j.reading then return end
            End(j, "the auction house didn't answer a full scan. Reading it page by page instead.")
            if A.Open() and scan.active then Pages() end
        end)
    end
    Send()
    Draw()
end

---------------------------------------------------------------------------
-- Page by page
---------------------------------------------------------------------------
function Pages()
    local j = { kind = "pages", step = "Reading pages", part = 0, items = 0 }
    job = j
    local seen = {}
    local function Class(n)
        if j.over then return end
        if n > #CLASSES then
            if j.items == 0 then return End(j, "the auction house sent nothing. Try again later.") end
            return End(j)
        end
        j.part = (n - 1) / #CLASSES
        Draw()
        j.ask = A.Browse({
            query = { itemClassFilters = { { classID = CLASSES[n] } } },
            page = function(new)
                for _, r in ipairs(new) do
                    if not seen[r.key] then seen[r.key] = true; j.items = j.items + 1 end
                    A.Saw(r.key, r.price, r.quantity, nil, "scan")
                end
                j.part = min(n / #CLASSES, j.part + 0.02)
                Draw()
            end,
            done = function() j.ask = nil; Class(n + 1) end,
            failed = function(why)
                j.ask = nil
                if why == "stopped" or j.over then return end
                if why == "closed" then return End(j, "the scan stopped when the auction house closed. What it had read is kept.") end
                j.failed = (j.failed or 0) + 1
                if j.failed > 3 then return End(j, "the auction house stopped answering. What the scan had read is kept.") end
                Class(n + 1)
            end,
        })
    end
    Class(1)
end

---------------------------------------------------------------------------
-- Starting one
---------------------------------------------------------------------------
function S.Start()
    if job then return end
    if not scan.active then return Say("switch on Scan the auction house first, in /cf > The Market.") end
    if not A.Open() then return Say("open the auction house first.") end
    if scan:Opt("pages") or S.Wait() > 0 or not C_AuctionHouse.ReplicateItems then Pages() else Full() end
end
A.Command("scan", S.Start, "/cf market scan (at the auction house)")

local function Clock(s) return ("%d:%02d"):format(floor(s / 60), floor(s % 60)) end

local function MakeBox()
    box = CreateFrame("Frame", nil, _G.AuctionHouseFrame or UIParent, "BackdropTemplate")
    box:SetSize(330, 28)
    if _G.AuctionHouseFrame then box:SetPoint("TOPRIGHT", _G.AuctionHouseFrame, "BOTTOMRIGHT", 0, -2) else box:SetPoint("TOP", 0, -20) end
    W.Flat(box, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    box.fill = W.AccentTexture(box, "BORDER")
    box.fill:SetPoint("BOTTOMLEFT", 1, 1)
    box.fill:SetHeight(2)
    box.go = W.Button(box, "Full scan", 92, 20, function() if job then S.Stop() else S.Start() end end)
    box.go:SetPoint("RIGHT", -4, 0)
    box.go:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:AddLine(job and "Stop the scan" or "Read every price here", 1, 1, 1)
        GameTooltip:AddLine("A full scan takes a minute and is allowed every 15 minutes, for all your addons and characters together. "
            .. "Until then the pages are read one by one, which takes longer and uses the game's Browse list.", 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    box.go:HookScript("OnLeave", GameTooltip_Hide)
    box.text = W.Text(box, 11, 0.8, 0.8, 0.8)
    box.text:SetPoint("LEFT", 8, 0)
    box.text:SetPoint("RIGHT", box.go, "LEFT", -6, 0)
    box.text:SetJustifyH("LEFT")
    box.text:SetWordWrap(false)
    function box:Update()
        local wait, at = S.Wait(), A.ScannedAt()
        local pages = scan:Opt("pages") or wait > 0
        self.go.text:SetText(job and "Stop" or pages and "Scan pages" or "Full scan")
        self.fill:SetShown(job ~= nil and job.part > 0)
        if job then
            self.fill:SetWidth(max(1, 328 * min(1, job.part)))
            self.text:SetText(("%s, %d%%"):format(job.step, job.part * 100))
        else
            self.text:SetText((at and "Prices read " .. A.Age(at) .. " ago." or "No prices read yet.")
                .. (wait > 0 and not scan:Opt("pages") and " Full scan again in " .. Clock(wait) or ""))
        end
    end
    local since = 0
    box:SetScript("OnUpdate", function(self, elapsed)
        since = since + elapsed
        if since >= 0.5 then since = 0; self:Update() end
    end)
    W.ApplySkin(box)
end

local function Show(f)
    if not f.active or not A.Open() then if box then box:Hide() end return end
    if not box then
        if not _G.AuctionHouseFrame and (f.waited or 0) < 5 then      -- the game loads it when it opens
            f.waited = (f.waited or 0) + 1
            return f:After(0.2, Show)
        end
        MakeBox()
    end
    box:Show()
    box:Update()
end

local function Opened()
    if not scan.active then return end
    Show(scan)
    if not scan:Opt("auto") or job then return end
    scan:After(2, function(f)
        local at = A.ScannedAt()
        if job or not A.Open() or not f:Opt("auto") or at and time() - at < f:Opt("hours") * 3600 then return end
        if f:Opt("pages") or S.Wait() == 0 then S.Start() end
    end)
end
A.OnOpen(Opened)
A.OnClose(function()
    if job and not (job.kind == "full" and job.found and job.part >= 0.9) then
        End(job, "the scan stopped when the auction house closed." .. (job.kind == "pages" and " What it had read is kept." or ""))
    end
    if box then box:Hide() end
end)

local hooked
scan = CF:NewFeature("market", {
    key = "scan", label = "Scan the auction house", page = PAGE, group = "Your prices",
    tip = "A button under the auction house that reads every price. They're kept for three weeks, for each ruleset and side, and used "
        .. "all over: tooltips, bags, professions, selling. Searches you make with our tools keep them fresh too.",
    options = {
        { key = "pages", label = "Page by page only", default = false,
          tip = "Never asks for a full scan, which some computers stutter on. Slower, and it uses the game's Browse list." },
        { key = "auto", label = "Scan by itself when I open the auction house", default = false },
        { key = "hours", label = "When the last one is older than (hours)", kind = "stepper", min = 1, max = 72, step = 1, big = 6, default = 12,
          when = function(f) return f:Opt("auto") end },
        { key = "capture", label = "Read along when another addon does a full scan", default = true },
        { key = "say", label = "Say in chat when it's done", default = true },
        { key = "first", label = "If other addons know a price too", kind = "choice", default = "OURS",
          choices = { { "OURS", "Ours first" }, { "THEIRS", "Theirs first" } },
          tip = "Auctionator and TSM are asked for prices we don't have, or for all of them first. This counts with the switch off too." },
    },
    events = {
        REPLICATE_ITEM_LIST_UPDATE = function(f)
            if job then
                if job.kind == "full" and job.sent and not job.reading then Read(job) end
                return
            end
            if not other or GetTime() - other > 300 or not f:Opt("capture") then return end
            other = nil
            job = { kind = "full", step = "Reading another addon's scan", part = 0, sent = true }
            Read(job)
        end,
    },
    Enable = function(f)
        if not hooked and C_AuctionHouse and C_AuctionHouse.ReplicateItems then
            hooked = true
            hooksecurefunc(C_AuctionHouse, "ReplicateItems", function()
                if M.db then M.db.fullScanAt = time() end
                other = not (job and job.kind == "full") and GetTime() or nil
            end)
        end
        f.waited = nil
        Show(f)
    end,
    Changed = Draw,
    Disable = function(f)
        if job then End(job, "the scan was stopped.") end
        if box then box:Hide() end
    end,
})

---------------------------------------------------------------------------
-- Prices with the guild
---------------------------------------------------------------------------
local TOPIC, BATCH, EVERY = "prices", 12, 12          -- items in a message, seconds between messages
local MOST = 300                    -- items sent after a scan, the most traded ones
local FROM_ONE = 400                -- items taken from one player in ten minutes
local OLDEST = 6 * 60               -- minutes
local TOO_MUCH = 100000000          -- 10,000 gold for one
local OFF = 5                       -- times more or less than what we know
local me = tostring(math.random(100000, 999999))
local heard, said = nil, nil         -- GetTime() of the last sign of a listener, and of our last hello
local fresh, sending = {}, {}
local from = {}                     -- [sender] = { at, n }

local function Send(text)
    if IsInGuild() then CF.Comms.Send(TOPIC, text, "GUILD") end
end
local function Hello() said = GetTime(); Send("h~" .. me) end

local function Entry(key)
    local low, at, source = A.Price(key)
    if not low or source == "guild" then return nil end
    local age = floor((time() - at) / 60)
    if age > 60 then return nil end
    local h = A.History(key)
    local today = h[#h]
    local id, suffix = A.ItemID(key), type(key) == "string" and key:match(":(%-?%d+)$") or ""
    local P = A.Pack36
    return table.concat({ P(id), suffix, P(low), P(today[3]), P(today[4]), P(max(0, age)) }, ".")
end

local function Share(f)
    if not heard or GetTime() - heard > 3600 or not IsInGuild() then return end
    if #sending == 0 and next(fresh) then
        for key in pairs(fresh) do
            local h = A.History(key)
            sending[#sending + 1] = { key, h[#h] and h[#h][4] or 0 }
        end
        wipe(fresh)
        table.sort(sending, function(a, b) return a[2] < b[2] end)          -- taken from the end
        while #sending > MOST do table.remove(sending, 1) end
    end
    local out = {}
    while #out < BATCH and #sending > 0 do
        local e = Entry(table.remove(sending)[1])
        if e then out[#out + 1] = e end
    end
    if #out > 0 then Send(("p~%s~%s~%s"):format(me, (A.Side() or "?"):sub(1, 1), table.concat(out, ";"))) end
end

-- What somebody else says, checked: does the item exist, is it a price, does it fit what we know.
local function Believable(key, id, low, usual, n, age)
    if not C_Item.GetItemInfoInstant(id) then return false end
    if low < 1 or low > TOO_MUCH or usual < low / OFF or usual > low * OFF * 2 or n > 10000000 or age > OLDEST then return false end
    local known = A.Average(key)
    if not known then
        local price, at = A.Price(key)
        if price and time() - at < 7 * 86400 then known = price end
    end
    if known then return low >= known / OFF and low <= known * OFF end
    return true
end

local function Got(f, text, sender)
    local id, side, list = text:match("^p~(%d+)~(%a)~(.+)$")
    local hello = not id and text:match("^h~(%d+)$")
    if (id or hello) == me or not (id or hello) then return end
    heard = GetTime()
    if hello then
        if not said or GetTime() - said > 600 then
            said = GetTime()
            f:After(2 + math.random() * 10, Hello)
        end
        return
    end
    if side ~= (A.Side() or "?"):sub(1, 1) then return end
    local who = from[sender]
    if not who or GetTime() - who.at > 600 then who = { at = GetTime(), n = 0 }; from[sender] = who end
    local count = 0
    for e in list:gmatch("[^;]+") do
        count, who.n = count + 1, who.n + 1
        if count > BATCH or who.n > FROM_ONE then return end
        local item, suffix, low, usual, n, age = e:match("^(%w+)%.(%-?%d*)%.(%w+)%.(%w+)%.(%w+)%.(%w+)$")
        if item and #item <= 5 and #suffix <= 7 and #low <= 8 and #usual <= 8 and #n <= 6 and #age <= 3 then
            local U = A.Unpack36
            item, low, usual, n, age = U(item), U(low), U(usual), U(n), U(age)
            local key = tonumber(suffix) and tonumber(suffix) ~= 0 and item .. ":" .. tonumber(suffix) or item
            if Believable(key, item, low, usual, n, age) then A.Saw(key, low, n, usual, "guild", time() - age * 60) end
        end
    end
end

local listening
CF:NewFeature("market", {
    key = "guildPrices", label = "Share prices with your guild", page = PAGE, group = "Your prices",
    tip = "Sends what you read at the auction house to guild members who have this on too, a few items at a time, and takes theirs when it's "
        .. "newer. Prices far from what you know are thrown away, and theirs are marked on tooltips.",
    events = { PLAYER_GUILD_UPDATE = function(f) if IsInGuild() and not said then f:After(5, Hello) end end },
    Enable = function(f)
        if not listening then
            listening = true
            CF.Comms.On(TOPIC, function(text, sender, channel)
                if f.active and channel == "GUILD" then Got(f, text, sender) end
            end)
        end
        heard, said = nil, nil
        wipe(fresh); wipe(sending)
        A.Share = function(key) fresh[key] = true end
        f:After(5, function() if IsInGuild() then Hello() end end)
        f:Every(EVERY, Share)
    end,
    Disable = function() A.Share = nil; wipe(fresh); wipe(sending) end,
})
