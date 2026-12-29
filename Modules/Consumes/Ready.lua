-- Consumables: Raid Ready, a short checklist of what your raid kit still lacks and where it is.
--
--   raidReady    a movable window (/cf ready): what's short in your bags and how much of that is in your bank,
--                in your mail, on other characters or still to buy; buffs and weapon enchants that are off;
--                worn gear. By itself on entering a raid or dungeon and at a ready check, never in combat.
--
--   M.Ready.Lines(f)     { line, ... }, how many are missing, how many can't be seen
--       line = { state = "bad" | "there" | "unknown" | "ok", item, icon, name, value, sub, tip = { text, ... } }
--   M.Ready.Open(by)     by = "hand", or anything else for "only if something's missing"
--   M.Ready.Close(), M.Ready.Shown()
--   M.Ready.InMail(ids)  how many of these items this character's mail held at the last visit, and time() of it
--
-- The kit, its counts and its buffs are Consumables.lua's own rows (M.KitRows, M.OnRefresh): nothing is counted twice.
-- A buff the game hides is "unknown", never missing.
--
-- Saved per character in ConvrgeForeverCharDB.consumes (made here, so it's data and no setting):
--   mail = { seen = time(), items = { [itemID] = { { n, ends = time() it runs out }, ... } } }
-- Loot & Bags remembers how much mail there is, not which items, so the inbox is read here while this is on.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local M = CF.modules.consumes
local R = {}
M.Ready = R
M.pages[#M.pages + 1] = CF.FeaturePage("consumes", { key = "ready", label = "Raid Ready" })

local KEY = "consumes.ready"
local PAD, HEAD, GAP = 6, 24, 1
local AGAIN = 600                       -- seconds before the same instance opens it again
local ORDER = { bad = 1, there = 2, unknown = 3, ok = 4 }
local COLOR = { bad = { 1, 0.42, 0.42 }, unknown = { 0.62, 0.65, 0.69 }, ok = { 0.45, 0.85, 0.5 } }
local SIGN = { ok = "Interface\\RaidFrame\\ReadyCheck-Ready", unknown = "Interface\\RaidFrame\\ReadyCheck-Waiting" }

local ready                             -- the feature
local view                              -- the window
local openBy                            -- "hand", "itself" or nil
local visited = {}                      -- [instance ID] = GetTime() it was last looked at on entering
local previewing = false

---------------------------------------------------------------------------
-- What's in the mail
---------------------------------------------------------------------------
local mailOpened

local function ReadMail(f)
    if not (mailOpened and GetInboxNumItems and GetInboxHeaderInfo and GetInboxItem) then return end
    local n = Plain((GetInboxNumItems()))
    if type(n) ~= "number" then return end
    -- Right after opening, the list is empty until the server answers.
    if n == 0 and GetTime() - mailOpened < 2 then
        if not f.mailAgain then
            f.mailAgain = true
            f:After(2.5, function() f.mailAgain = nil; ReadMail(f) end)
        end
        return
    end
    local items = {}
    for i = 1, n do
        local cod, days = select(6, GetInboxHeaderInfo(i))
        cod, days = Plain(cod), Plain(days)
        if type(days) == "number" and cod == 0 then
            for a = 1, ATTACHMENTS_MAX_RECEIVE or 16 do
                local _, id, _, count = GetInboxItem(i, a)
                id, count = Plain(id), Plain(count)
                if type(id) == "number" and type(count) == "number" then
                    items[id] = items[id] or {}
                    table.insert(items[id], { n = count, ends = time() + math.floor(days * 86400) })
                end
            end
        end
    end
    M.char.mail = { seen = time(), items = items }
    M.QueueRefresh()
end

function R.InMail(ids)
    local mail, n = M.char.mail, 0
    if type(mail) ~= "table" or type(mail.items) ~= "table" then return 0 end
    for _, id in ipairs(ids) do
        for _, m in ipairs(mail.items[id] or {}) do
            if m.ends > time() then n = n + m.n end
        end
    end
    return n, mail.seen
end

---------------------------------------------------------------------------
-- The lines
---------------------------------------------------------------------------
local function Money(copper)
    return GetMoneyString and GetMoneyString(copper, true) or ("%dg"):format(math.floor(copper / 10000))
end

local function GearLine(f)
    local low, each = CF.Items.Durability()
    if not low then return nil end
    local limit, broken, worn = f:Opt("durability"), 0, 0
    for _, g in ipairs(each) do
        if g.pct <= 0 then broken = broken + 1 elseif g.pct < limit then worn = worn + 1 end
    end
    local line = { state = (broken > 0 or worn > 0) and "bad" or "ok", name = "Gear", value = ("%d%%"):format(math.floor(low)),
        icon = "Interface\\Icons\\Trade_BlackSmithing", tip = {} }
    if broken > 0 then line.sub = broken .. " broken" .. (worn > 0 and (", %d under %d%%"):format(worn, limit) or "")
    elseif worn > 0 then line.sub = ("%d under %d%%"):format(worn, limit) end
    for _, g in ipairs(each) do
        if (g.pct <= 0 or g.pct < limit) and #line.tip < 8 then
            local id = Plain(GetInventoryItemID("player", g.slot))
            line.tip[#line.tip + 1] = ("%s: %d%%"):format(id and M.ItemLabel(id) or "Slot " .. g.slot, math.floor(g.pct))
        end
    end
    return line
end

-- One line per item, also when the kit and the raid's extras, or both weapons, ask for the same one.
local function ItemLines(f, rows)
    local list, by = {}, {}
    for _, s in ipairs(rows) do
        local want = s.entry.want or 0
        local x = by[s.item]
        if not x then
            x = { s = s, want = 0, off = false, unknown = false, on = false }
            by[s.item] = x
            list[#list + 1] = x
        end
        if want > x.want then x.want, x.s = want, s end
        if f:Opt("buffs") and (s.kind == "aura" or s.kind == "weapon") then
            x.kind = s.kind
            if s.aura == "off" then x.off = true
            elseif s.aura == "on" and not s.stale then x.on = true
            else x.unknown = true end
        end
    end
    return list
end

local function ItemLine(f, x)
    local s, id = x.s, x.s.item
    local need, parts, tip = math.max(0, x.want - s.bags), {}, {}
    local bank = math.min(need, s.bank)
    local held, seen = R.InMail(s.entry.ids)
    local mail = math.min(need - bank, held)
    local left = need - bank - mail
    local alts = f:Opt("alts") and math.min(left, s.alts) or 0
    local function Say(short, long) parts[#parts + 1] = short; tip[#tip + 1] = long end
    if x.off then
        Say(x.kind == "weapon" and "Not on your weapon" or "Buff missing", x.kind == "weapon" and "It isn't on your weapon." or "You don't have its buff.")
    elseif x.unknown and not x.on then
        Say("Buff unknown", "Whether its buff is on you can't be seen now: the game hides it.")
    end
    if bank > 0 then Say(bank .. " in bank", ("%d in your bank"):format(s.bank)) end
    if mail > 0 then Say(mail .. " in mail, last seen", ("%d in your mail, as last seen %s"):format(held, date("%d %b, %H:%M", seen))) end
    if alts > 0 then Say(alts .. " on alts", ("%d on your other characters or in the Warband bank"):format(s.alts)) end
    left = left - alts
    if left > 0 then
        local info = CF.CONSUMES.ITEMS[id]
        if info and info.noBuy then
            Say(left .. " to get", ("%d still to get: it can't be bought"):format(left))
        else
            local price, from = nil, nil
            if f:Opt("prices") then price, from = CF.Items.Price(id) end
            Say(left .. " to buy" .. (price and ", " .. Money(price * left) or ""),
                ("%d still to buy"):format(left) .. (price and (", about %s (%s)"):format(Money(price * left), from) or ""))
        end
    end
    local state = "ok"
    if x.off or need > bank + mail then state = "bad"
    elseif need > 0 then state = "there"
    elseif x.unknown and not x.on then state = "unknown" end
    if #s.entry.ids > 1 then tip[#tip + 1] = ("Any of %d kinds counts."):format(#s.entry.ids) end
    return { state = state, item = id, icon = Plain(C_Item.GetItemIconByID(id)), name = M.ItemLabel(id),
        value = x.want > 0 and ("%d/%d"):format(s.bags, x.want) or "", sub = #parts > 0 and table.concat(parts, ", ") or nil, tip = tip }
end

function R.Lines(f, rows)
    local all, missing, unknown = {}, 0, 0
    if f:Opt("gear") then all[1] = GearLine(f) end
    for _, x in ipairs(ItemLines(f, rows or M.KitRows())) do all[#all + 1] = ItemLine(f, x) end
    local out = {}
    for i, line in ipairs(all) do
        line.at = i
        if line.state == "bad" or line.state == "there" then missing = missing + 1 end
        if line.state == "unknown" then unknown = unknown + 1 end
        if line.state ~= "ok" or f:Opt("show") == "ALL" then out[#out + 1] = line end
    end
    table.sort(out, function(a, b)
        if a.state ~= b.state then return ORDER[a.state] < ORDER[b.state] end
        return a.at < b.at
    end)
    return out, missing, unknown
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
-- Drawn by the same code on the game screen and beside the settings; `stage` is given for the second.
local function MakeView(f, stage)
    local v = { rows = {} }
    local frame = CreateFrame("Frame", not stage and "ConvrgeForeverRaidReady" or nil, stage or UIParent, "BackdropTemplate")
    v.frame = frame
    v.title = W.Text(frame, 13, 1, 1, 1)
    v.title:SetPoint("TOPLEFT", PAD + 2, -PAD)
    v.close = W.Button(frame, "x", 18, 18, function() if not stage then R.Close() end end)
    v.close:SetPoint("TOPRIGHT", -4, -4)
    v.sum = W.Text(frame, 11)
    v.sum:SetPoint("RIGHT", v.close, "LEFT", -6, 0)
    v.sum:SetJustifyH("RIGHT")
    v.more = W.Text(frame, 11, 0.6, 0.63, 0.67)

    local function NewRow(i)
        local r = CreateFrame("Frame", nil, frame)
        r.icon = D.Icon(r)
        r.icon:SetPoint("LEFT", 2, 0)
        r.sign = r:CreateTexture(nil, "OVERLAY")
        r.sign:SetPoint("RIGHT", -2, 0)
        for _, k in ipairs({ "name", "sub", "value" }) do
            r[k] = r:CreateFontString(nil, "OVERLAY")
            r[k]:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
            r[k]:SetWordWrap(false)
            r[k]:SetJustifyH(k == "value" and "RIGHT" or "LEFT")
        end
        if not stage then
            CF.Layout.Drag(r, frame, KEY, function() return f:Opt("lock") end)
            r:SetScript("OnEnter", function(self)
                local line = self.line
                if not line then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if line.item then GameTooltip:SetItemByID(line.item) else GameTooltip:SetText(line.name, 1, 1, 1) end
                for _, text in ipairs(line.tip or {}) do GameTooltip:AddLine(text, 1, 0.82, 0.3, true) end
                GameTooltip:Show()
            end)
            r:SetScript("OnLeave", GameTooltip_Hide)
        end
        v.rows[i] = r
        return r
    end

    function v:Fill(lines, missing, unknown)
        self.lines, self.missing, self.unknown = lines, missing, unknown
        local look, size, width = D.Look(), f:Opt("size"), f:Opt("width")
        local small, high = math.max(8, size - 2), size * 2 + 8
        D.Paint(frame, look)
        D.SetFont(self.title, look, size + 1)
        D.SetFont(self.sum, look, small)
        D.SetFont(self.more, look, small)
        self.title:SetText("Raid Ready")
        self.sum:SetText(missing > 0 and missing .. " missing" or unknown > 0 and unknown .. " unknown" or "All there")
        local c = missing > 0 and COLOR.bad or unknown > 0 and COLOR.unknown or COLOR.ok
        self.sum:SetTextColor(c[1], c[2], c[3])
        local y, most = HEAD + PAD, f:Opt("most")
        for i = 1, math.max(#self.rows, math.min(#lines, most)) do
            local line = i <= most and lines[i] or nil
            local r = self.rows[i] or NewRow(i)
            r.line = line
            r:SetShown(line ~= nil)
            if line then
                local color = line.state == "there" and f:Opt("thereColor") or COLOR[line.state]
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", PAD, -y)
                r:SetSize(width - 2 * PAD, high)
                r.icon:Style(high - 6)
                r.icon:SetIcon(line.icon)
                r.sign:SetSize(size + 2, size + 2)
                r.sign:SetTexture(SIGN[line.state])
                r.sign:SetShown(SIGN[line.state] ~= nil)
                D.SetFont(r.name, look, size)
                D.SetFont(r.sub, look, small)
                D.SetFont(r.value, look, size)
                r.value:SetText(line.value or "")
                r.name:SetText(line.name)
                r.sub:SetText(line.sub or "")
                r.value:SetTextColor(color[1], color[2], color[3])
                r.name:SetTextColor(1, 1, 1)
                r.sub:SetTextColor(color[1], color[2], color[3])
                local left, right = high + 2, SIGN[line.state] and size + 8 or 4
                local up = line.sub and size / 2 + 1 or 0
                r.value:ClearAllPoints()
                r.value:SetPoint("RIGHT", -right, up)
                r.name:ClearAllPoints()
                r.name:SetPoint("LEFT", left, up)
                r.name:SetPoint("RIGHT", r.value, "LEFT", -6, 0)
                r.sub:ClearAllPoints()
                r.sub:SetPoint("LEFT", left, -size / 2 - 1)
                r.sub:SetPoint("RIGHT", -right, -size / 2 - 1)
                y = y + high + GAP
            end
        end
        local over = #lines - most
        self.more:SetShown(over > 0 or #lines == 0)
        self.more:ClearAllPoints()
        self.more:SetPoint("TOPLEFT", PAD + 2, -y - 2)
        self.more:SetText(over > 0 and ("and %d more"):format(over) or #lines == 0 and "Nothing is missing from your raid kit." or "")
        if over > 0 or #lines == 0 then y = y + small + 6 end
        frame:SetSize(width, y + PAD)
    end
    return v
end

local SAMPLE = {
    { state = "bad", name = "Gear", value = "0%", sub = "1 broken, 2 under 40%", icon = "Interface\\Icons\\Trade_BlackSmithing" },
    { state = "bad", name = "Greater Fire Protection Potion", value = "1/4", sub = "1 in bank, 2 to buy", icon = "Interface\\Icons\\INV_Potion_24" },
    { state = "there", name = "Flask of Supreme Power", value = "0/2", sub = "2 in mail, last seen", icon = "Interface\\Icons\\INV_Potion_41" },
    { state = "unknown", name = "Elixir of the Mongoose", value = "5/5", sub = "Buff unknown", icon = "Interface\\Icons\\INV_Potion_32" },
    { state = "ok", name = "Major Mana Potion", value = "10/10", icon = "Interface\\Icons\\INV_Potion_76" },
}
-- What the options would leave of the made-up lines.
local function Sample(f)
    local out, missing, unknown = {}, 0, 0
    for i, line in ipairs(SAMPLE) do
        if not (i == 1 and not f:Opt("gear") or line.state == "unknown" and not f:Opt("buffs") or line.state == "ok" and f:Opt("show") ~= "ALL") then
            out[#out + 1] = line
            if line.state == "bad" or line.state == "there" then missing = missing + 1 elseif line.state == "unknown" then unknown = unknown + 1 end
        end
    end
    return out, missing, unknown
end

local function Show()
    if not view then return end
    local on = ready.active and (previewing or openBy ~= nil and not InCombatLockdown()) or false
    view.frame:SetShown(on)
end

function R.Shown() return view ~= nil and view.frame:IsShown() end

function R.Close()
    openBy = nil
    if ready.active then ready.turn = (ready.turn or 0) + 1 end
    Show()
end

-- Closed by itself a few seconds after all is there, or when nobody used it.
local function CloseIn(f, seconds)
    f.turn = (f.turn or 0) + 1
    local turn = f.turn
    f:After(seconds, function()
        if f.turn ~= turn or not openBy then return end
        if view.frame:IsMouseOver() then CloseIn(f, 5) else R.Close() end
    end)
end

local function Draw(f, rows)
    if previewing then return view:Fill(Sample(f)) end
    if not openBy or InCombatLockdown() then return end
    local had = view.missing
    local lines, missing, unknown = R.Lines(f, rows)
    view:Fill(lines, missing, unknown)
    if missing == 0 and unknown == 0 and (had or 0) > 0 and f:Opt("closeDone") then CloseIn(f, 4) end
end

function R.Open(by)
    if not ready.active then
        return CF.Print("switch Raid Ready on first, in /cf > Consumables > Raid Ready.", M.title)
    end
    if InCombatLockdown() then
        if by == "hand" then CF.Print("not in combat.", M.title) end
        return
    end
    if by ~= "hand" then
        if openBy == "hand" then return end
        if select(2, R.Lines(ready)) == 0 then return end
    end
    openBy = by == "hand" and "hand" or "itself"
    view.missing = nil
    ready.turn = (ready.turn or 0) + 1
    Draw(ready)
    Show()
    if openBy == "itself" and ready:Opt("seconds") > 0 then CloseIn(ready, ready:Opt("seconds")) end
end

local function Entered(f, _, reloading)
    if reloading then return end
    f:After(4, function()
        local _, kind, _, _, _, _, _, id = GetInstanceInfo()
        kind, id = Plain(kind), Plain(id)
        if not (kind == "raid" and f:Opt("raids") or kind == "party" and f:Opt("dungeons")) then return end
        if id and visited[id] and GetTime() - visited[id] < AGAIN then return end      -- running back after a wipe
        if id then visited[id] = GetTime() end
        R.Open("entering")
    end)
end

ready = CF:NewFeature("consumes", {
    key = "raidReady", label = "Raid Ready", page = "ready",
    tip = "A checklist of what your raid kit and this raid's extras still lack, with where it is: your bank, your mail, your other characters "
        .. "or still to buy. Also worn gear and missing buffs. Open it with /cf ready. It's never up in combat, and a buff the game hides is "
        .. "shown as unknown. Your mail is read while you're at a mailbox.",
    options = {
        { label = "Show it now", kind = "button", width = 110, click = function() R.Open("hand") end, when = function(f) return f.active end },
        { key = "show", label = "List", kind = "choice", default = "MISSING", choices = { { "MISSING", "Only what's missing" }, { "ALL", "Everything in the kit" } } },
        { key = "buffs", label = "Buffs and weapon enchants", default = true },
        { key = "prices", label = "What it costs to buy", default = true, tip = "From the prices already known. Nothing is searched for." },
        { key = "alts", label = "What your other characters have", default = true, tip = "Needs Stash, which remembers their bags and banks." },
        { key = "gear", label = "Worn gear", default = true },
        { key = "durability", label = "Below this durability (percent)", kind = "stepper", min = 5, max = 100, step = 5, big = 20, default = 40,
            when = function(f) return f:Opt("gear") end },
        { key = "raids", label = "On entering a raid", chip = "Raids", default = true },
        { key = "dungeons", label = "On entering a dungeon", chip = "Dungeons", default = false },
        { key = "check", label = "At a ready check", chip = "Ready checks", default = true },
        { key = "seconds", label = "Then close after (seconds, 0 = stays)", kind = "stepper", min = 0, max = 300, step = 5, big = 30, default = 60 },
        { key = "closeDone", label = "Close it once everything is there", default = true },
        { key = "width", label = "Width", kind = "stepper", min = 200, max = 500, step = 10, big = 50, default = 290 },
        { key = "size", label = "Text size", kind = "stepper", min = 9, max = 18, step = 1, big = 3, default = 12 },
        { key = "most", label = "Lines at most", kind = "stepper", min = 3, max = 30, step = 1, big = 5, default = 10 },
        { key = "thereColor", label = "In your bank or mail", kind = "color", default = { 1, 0.82, 0.3 } },
        { key = "lock", label = "Lock it in place", default = false },
    },
    events = {
        PLAYER_ENTERING_WORLD = Entered,
        READY_CHECK = function(f) if f:Opt("check") then R.Open("check") end end,      -- who asked may be hidden: not needed
        PLAYER_REGEN_DISABLED = function()
            if openBy == "itself" then R.Close() end
            Show()
        end,
        PLAYER_REGEN_ENABLED = function(f) if openBy then Draw(f); Show() end end,
        UPDATE_INVENTORY_DURABILITY = function() if openBy then M.QueueRefresh() end end,
        MAIL_SHOW = function(f) mailOpened = GetTime(); ReadMail(f) end,
        MAIL_INBOX_UPDATE = ReadMail,
        MAIL_CLOSED = function() mailOpened = nil end,
    },
    Enable = function(f)
        f.mailAgain, openBy = nil, nil
        if not view then
            view = MakeView(f)
            local frame = view.frame
            frame:SetFrameStrata("MEDIUM")
            frame:SetClampedToScreen(true)
            frame:SetMovable(true)
            frame:Hide()
            CF.Layout.Drag(frame, frame, KEY, function() return f:Opt("lock") end)
            frame:SetScript("OnHide", function() CF.Layout.DragStop(frame, KEY) end)
            view:Fill({}, 0, 0)
            CF.Layout.Register(KEY, {
                frame = frame, label = "Raid Ready", default = { "RIGHT", "RIGHT", -280, 60 }, place = true, fixedSize = true, edge = "TOP",
                active = function() return f.active end,
                preview = function(on) previewing = on and f.active or false; Draw(f); Show() end,
            })
            M.OnRefresh(function() if f.active and openBy then Draw(f, M.LastRows()) end end)
        end
    end,
    Changed = function(f) Draw(f) end,
    Sample = function(f, stage)
        local v = MakeView(f, stage)
        function v:Draw() self:Fill(Sample(f)) end
        return v
    end,
    Disable = function() openBy, previewing, mailOpened = nil, false, nil; Show() end,
})
W.OnSkinChanged(function() if ready.active and (openBy or previewing) then Draw(ready) end end)

M.commands.ready = { "what your raid kit still lacks, and where it is (also /cf ready)", function()
    if R.Shown() then R.Close() else R.Open("hand") end
end }
CF.words.ready = CF.words.ready or "consumes"
