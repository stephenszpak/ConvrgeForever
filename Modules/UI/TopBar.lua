-- Interface: the top bar. One slim bar along the top or bottom edge of the screen,
-- made of pieces that each say one thing: friends online, the time, bag space... An icon and a
-- number each, the time in the middle; or in words. As wide as the game's experience bar to begin with.
-- Names were checked against the 1.60.1 interface code.
--
--   CF.TopBar.Frame()       the bar and the edge of the screen it's at ("TOP", "BOTTOM" or nil), while it's switched on
--   CF.TopBar.Guest(on)     experience is drawn along the bar: its own piece then says the level, at the left
--   CF.TopBar.OnChange(fn)  the bar was moved, sized, shown, hidden or switched

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain

local KEY = "ui.topbar"
local GREY = W.GREY
local MAX_NAMES = 25        -- in a tooltip

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function Num(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then return nil end
    return Plain(a), Plain(b), Plain(c), Plain(d)
end

-- With icons a piece only says its number: the icon says what it's of.
local icons
local function Label(name, value) return icons and tostring(value) or W.C(GREY, name) .. " " .. value end

local function Money(copper)
    local G = CF.modules.gold
    if G and G.Money then return G.Money(copper) end
    return GetCoinTextureString and GetCoinTextureString(copper) or tostring(copper)
end

-- Opens or closes one of the game's windows. The game doesn't let addons do that in combat.
local function Window(name, ...)
    local fn = _G[name]
    if type(fn) == "function" and not InCombatLockdown() then CF.Try("topbar " .. name, fn, ...) end
end

local function Title(tt, text) tt:SetText(text, 1, 1, 1) end
local function Line(tt, left, right, r, g, b) tt:AddDoubleLine(left, right, 0.7, 0.7, 0.7, r or 1, g or 1, b or 1) end
local function Hint(tt, text) tt:AddLine(" "); tt:AddLine(text, 0.4, 0.8, 1) end

local function ClassColor(file)
    local c = file and RAID_CLASS_COLORS and RAID_CLASS_COLORS[file]
    if c then return c.r, c.g, c.b end
    return 0.9, 0.9, 0.9
end

-- Adds people to a tooltip: { name, place, class file, level, note }
local function People(tt, list)
    for i, p in ipairs(list) do
        if i > MAX_NAMES then
            tt:AddLine(("and %d more"):format(#list - MAX_NAMES), 0.6, 0.6, 0.6)
            return
        end
        local r, g, b = ClassColor(p.class)
        local name = p.level and p.level > 0 and ("%d  %s"):format(p.level, p.name) or p.name
        tt:AddDoubleLine(name .. (p.note and W.C(GREY, "  " .. p.note) or ""), p.place or "", r, g, b, 0.7, 0.7, 0.7)
    end
end

local function Away(afk, dnd)
    if Plain(afk) then return "away" end
    if Plain(dnd) then return "busy" end
end

---------------------------------------------------------------------------
-- Friends and guild
---------------------------------------------------------------------------
-- Everyone online once, even when they're a Battle.net and a character friend.
local function Friends()
    local list, seen = {}, {}
    local _, online = Num(BNGetNumFriends)          -- the ones online come first
    for i = 1, C_BattleNet and C_BattleNet.GetFriendAccountInfo and online or 0 do
        local a = C_BattleNet.GetFriendAccountInfo(i)
        if a then
            local g = Plain(a.gameAccountInfo) or {}
            local char, account = Plain(g.characterName), Plain(a.accountName)
            if char == "" then char = nil end
            local guid = Plain(g.playerGuid)
            if guid then seen[guid] = true end
            list[#list + 1] = {
                name = char and account and char .. " (" .. account .. ")" or char or account or "?",
                place = Plain(g.areaName) or Plain(g.richPresence), class = Plain(g.classFilename),
                level = Plain(g.characterLevel), note = Away(a.isAFK, a.isDND),
            }
        end
    end
    local FL = C_FriendList
    for i = 1, FL and FL.GetFriendInfoByIndex and Num(FL.GetNumOnlineFriends) or 0 do
        local c = FL.GetFriendInfoByIndex(i)
        local guid = c and Plain(c.guid)
        if c and Plain(c.connected) and not (guid and seen[guid]) then
            local _, class = Num(GetPlayerInfoByGUID, guid)
            list[#list + 1] = { name = Plain(c.name) or "?", place = Plain(c.area), class = class, level = Plain(c.level),
                note = Away(c.afk, c.dnd) }
        end
    end
    return list
end

local function AskRoster()
    if IsInGuild() and C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end
end

local function Guild()
    local list = {}
    if not GetGuildRosterInfo then return list end
    for i = 1, Num(GetNumGuildMembers) or 0 do
        local name, _, _, level, _, zone, _, _, on, status, class = GetGuildRosterInfo(i)
        name, status = Plain(name), Plain(status)
        if name and Plain(on) then
            list[#list + 1] = { name = Ambiguate and Ambiguate(name, "guild") or name, place = Plain(zone), class = Plain(class),
                level = Plain(level), note = Away(status == 1, status == 2) }
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

---------------------------------------------------------------------------
-- You
---------------------------------------------------------------------------
local function Professions()
    local list = {}
    if not (GetProfessions and GetProfessionInfo) then return list end
    local ids = { GetProfessions() }
    for i = 1, 6 do     -- two main ones, then the rest; gaps are nil
        if ids[i] then
            local name, icon, rank, max = GetProfessionInfo(ids[i])
            if Plain(name) and Plain(rank) then
                list[#list + 1] = { name = name, icon = Plain(icon) or 134400, rank = rank, max = Plain(max) or 0, main = i <= 2 }
            end
        end
    end
    return list
end

local Bags, Durability = CF.Items.BagSpace, CF.Items.Durability

local function WearColor(pct)
    if pct < 25 then return W.RED elseif pct < 50 then return W.YELLOW end
    return "ffffff"
end

-- Experience now and needed, and rested. nil at the top level, or when it can't be told.
local function Experience()
    local U = GameRulesUtil
    if U and U.IsPlayerAtEffectiveMaxLevel and U.IsPlayerAtEffectiveMaxLevel() then return nil end
    if Num(IsXPUserDisabled) then return nil end
    local now, max = Num(UnitXP, "player"), Num(UnitXPMax, "player")
    if not now or not max or max <= 0 then return nil end
    return now, max, Num(GetXPExhaustion) or 0
end

---------------------------------------------------------------------------
-- Clock and speed
---------------------------------------------------------------------------
local function Hour(h, m, h24)
    if h24 then return ("%02d:%02d"):format(h, m) end
    return ("%d:%02d %s"):format((h + 11) % 12 + 1, m, h < 12 and "am" or "pm")
end
local function LocalTime() return tonumber(date("%H")), tonumber(date("%M")) end

local function Clock(f, server)
    local h, m
    if server then h, m = Num(GetGameTime) else h, m = LocalTime() end
    return h and m and Hour(h, m, f:Opt("h24"))
end

local function Until(seconds)
    local h, m = math.floor(seconds / 3600), math.floor(seconds / 60) % 60
    if h >= 24 then return ("%d d %d h"):format(math.floor(h / 24), h % 24) end
    return ("%d h %d m"):format(h, m)
end

-- Reading every addon's memory can make the game stutter, so only while you're
-- looking at it, not in combat, and not again right away.
local memoryAt
local function Memory()
    if not (UpdateAddOnMemoryUsage and GetAddOnMemoryUsage and C_AddOns and C_AddOns.GetNumAddOns) then return end
    if not InCombatLockdown() and (not memoryAt or GetTime() - memoryAt > 10) then
        memoryAt = GetTime()
        UpdateAddOnMemoryUsage()
    end
    if not memoryAt then return end
    local list, total = {}, 0
    for i = 1, C_AddOns.GetNumAddOns() do
        local kb = C_AddOns.IsAddOnLoaded(i) and Num(GetAddOnMemoryUsage, i) or 0
        if kb > 0 then
            local name, title = C_AddOns.GetAddOnInfo(i)
            list[#list + 1] = { title or name, kb }
            total = total + kb
        end
    end
    table.sort(list, function(a, b) return a[2] > b[2] end)
    return list, total
end
local function Size(kb) return kb >= 1024 and ("%.1f MB"):format(kb / 1024) or ("%d KB"):format(kb) end

local function CountAddOns()
    local n = 0
    for i = 1, C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns() or 0 do
        if C_AddOns.IsAddOnLoaded(i) then n = n + 1 end
    end
    return n
end

---------------------------------------------------------------------------
-- The pieces, in order. side is where each goes when they're spread out;
-- text(f) returns nil when there's nothing to say.
---------------------------------------------------------------------------
local PIECES = {
    { key = "friends", label = "Friends online", side = "LEFT", icon = "friends",
        events = { "FRIENDLIST_UPDATE", "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE", "BN_FRIEND_INFO_CHANGED" },
        text = function() return Label("Friends", #Friends()) end,
        tip = function(_, tt)
            local list = Friends()
            Title(tt, "Friends online")
            if #list == 0 then tt:AddLine("Nobody right now", 0.7, 0.7, 0.7) end
            People(tt, list)
            Hint(tt, "Click: friends list")
        end,
        click = function() Window("ToggleFriendsFrame") end },
    { key = "guild", label = "Guild online", side = "LEFT", icon = "guild", events = { "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE" },
        text = function()
            if not IsInGuild() then return nil end
            local _, online = Num(GetNumGuildMembers)
            return Label("Guild", online or "?")
        end,
        tip = function(_, tt)
            AskRoster()
            Title(tt, Num(GetGuildInfo, "player") or "Guild")
            People(tt, Guild())
            Hint(tt, "Click: guild window")
        end,
        click = function() Window("ToggleGuildFrame") end },
    { key = "professions", label = "Professions", side = "LEFT", events = { "SKILL_LINES_CHANGED" },
        text = function()
            local parts = {}
            for _, p in ipairs(Professions()) do
                if p.main then parts[#parts + 1] = ("|T%s:0|t %d"):format(p.icon, p.rank) end
            end
            if #parts == 0 then return nil end
            return table.concat(parts, "  ")
        end,
        tip = function(_, tt)
            Title(tt, "Professions")
            for _, p in ipairs(Professions()) do
                Line(tt, ("|T%s:0|t %s"):format(p.icon, p.name), ("%d / %d"):format(p.rank, p.max))
            end
            Hint(tt, "Click: professions book")
        end,
        click = function() Window("ToggleProfessionsBook") end },
    { key = "addons", label = "Addons", side = "LEFT", icon = "puzzle", events = { "ADDON_LOADED" },
        tooltip = "Their memory is read only while you hover over it.",
        text = function() return Label("Addons", CountAddOns()) end,
        tip = function(_, tt)
            Title(tt, "Addon memory")
            local list, total = Memory()
            if not list then tt:AddLine("Not read in combat", 0.7, 0.7, 0.7) end
            for i, a in ipairs(list or {}) do
                if i > 15 then break end
                Line(tt, a[1], Size(a[2]))
            end
            if list then tt:AddLine(" "); Line(tt, ("All %d"):format(#list), Size(total)) end
            Hint(tt, "Click: addon list")
        end,
        click = function()
            if AddonList then Window(AddonList:IsShown() and "HideUIPanel" or "ShowUIPanel", AddonList) end
        end },
    { key = "clock", label = "Clock", side = "MIDDLE", tick = true,
        text = function(f) return Clock(f, f:Opt("time") == "SERVER") end,
        tip = function(f, tt)
            Title(tt, date("%A, %d %B"))
            Line(tt, "Your time", Clock(f) or "?")
            Line(tt, "Server time", Clock(f, true) or "?")
            local C = C_DateAndTime
            local day, week = C and Num(C.GetSecondsUntilDailyReset), C and Num(C.GetSecondsUntilWeeklyReset)
            if day and day > 0 then Line(tt, "Daily reset in", Until(day)) end
            if week and week > 0 then Line(tt, "Weekly reset in", Until(week)) end
            Hint(tt, "Click: stopwatch and alarm\nRight-click: switch between your time and server time")
        end,
        click = function(f, button)
            if button == "RightButton" then
                f:SetOpt("time", f:Opt("time") == "SERVER" and "LOCAL" or "SERVER")
            else
                Window("ToggleTimeManager")
            end
        end },
    { key = "speed", label = "FPS and latency", side = "LEFT", icon = "speed", tick = true,
        text = function()
            local _, _, home, world = Num(GetNetStats)
            return ("%d %s  %d %s"):format(Num(GetFramerate) or 0, W.C(GREY, "fps"), world or home or 0, W.C(GREY, "ms"))
        end,
        tip = function(_, tt)
            local down, up, home, world = Num(GetNetStats)
            Title(tt, "Speed")
            Line(tt, "Frames a second", ("%d"):format(Num(GetFramerate) or 0))
            Line(tt, "Latency, home (chat, auctions)", ("%d ms"):format(home or 0))
            Line(tt, "Latency, world (combat, players)", ("%d ms"):format(world or 0))
            Line(tt, "Download", ("%.1f KB/s"):format(down or 0))
            Line(tt, "Upload", ("%.1f KB/s"):format(up or 0))
        end },
    { key = "gold", label = "Gold", side = "RIGHT", events = { "PLAYER_MONEY" },
        text = function()
            local c = Num(GetMoney)
            return c and Money(c)
        end,
        tip = function(_, tt)
            local G = CF.modules.gold
            Title(tt, "Gold")
            if not (G and G.running) then
                Line(tt, "This character", Money(Num(GetMoney) or 0))
                Hint(tt, "Switch on our Gold module to see what you earn and what your other characters hold.")
                return
            end
            local today = G.DayTotals(G.DayKey(), G.PlayerKey())
            Line(tt, "This session", G.Money(G.Net(G.Session()), true))
            Line(tt, "Earned today", G.Money(today.earned))
            Line(tt, "Spent today", G.Money(today.spent))
            local total, chars = G.Wealth(G.SideSel() or G.PlayerKey())
            tt:AddLine(" ")
            for i, c in ipairs(chars) do
                if i > 10 then break end
                local r, g, b = ClassColor(c.class)
                tt:AddDoubleLine(G.CharName(c.key), c.money and G.Money(c.money) or "?", r, g, b, 1, 1, 1)
            end
            if #chars > 1 then Line(tt, "Together", G.Money(total)) end
            Hint(tt, "Click: our Gold page")
        end,
        click = function()
            local G = CF.modules.gold
            if G and G.running then CF.Open("gold", "session") end
        end },
    { key = "bags", label = "Bag space", side = "RIGHT", icon = "bags", events = { "BAG_UPDATE_DELAYED" },
        text = function()
            local free, total = Bags()
            if total == 0 then return nil end
            local text = ("%d/%d"):format(free, total)
            return Label("Bags", free <= 2 and W.C(W.RED, text) or text)
        end,
        tip = function(_, tt)
            local free, total, each = Bags()
            Title(tt, ("%d of %d slots free"):format(free, total))
            for _, b in ipairs(each) do Line(tt, b.name, ("%d / %d"):format(b.free, b.slots)) end
            Hint(tt, "Click: bags")
        end,
        click = function() Window("ToggleAllBags") end },
    { key = "durability", label = "Durability", side = "RIGHT", icon = "anvil", events = { "UPDATE_INVENTORY_DURABILITY", "PLAYER_EQUIPMENT_CHANGED" },
        text = function()
            local low = Durability()
            return low and Label("Gear", W.C(WearColor(low), ("%d%%"):format(low)))
        end,
        tip = function(_, tt)
            local _, each = Durability()
            Title(tt, "Durability")
            for _, e in ipairs(each) do
                local item = Plain(GetInventoryItemLink("player", e.slot)) or "Slot " .. e.slot
                Line(tt, item, W.C(WearColor(e.pct), ("%d%%"):format(e.pct)))
            end
            Hint(tt, "Click: character window")
        end,
        click = function() Window("ToggleCharacter", "PaperDollFrame") end },
    { key = "xp", label = "Experience", side = "RIGHT", icon = "progress",
        events = { "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "PLAYER_LEVEL_UP", "PLAYER_UPDATE_RESTING", "ENABLE_XP_GAIN", "DISABLE_XP_GAIN" },
        tooltip = "Gone at the top level.",
        text = function()
            local now, max, rested = Experience()
            if not now then return nil end
            if CF.TopBar.guest then return Label("Level", Num(UnitLevel, "player") or "?") end
            local text = Label("XP", ("%.1f%%"):format(now / max * 100))
            if rested > 0 then text = text .. W.C("6699ff", (" +%d%%"):format(rested / max * 100)) end
            return text
        end,
        tip = function(_, tt)
            local now, max, rested = Experience()
            if not now then return end
            local function Big(n) return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n) end
            Title(tt, "Experience")
            Line(tt, "This level", ("%s / %s"):format(Big(now), Big(max)))
            Line(tt, "Still to go", Big(max - now))
            Line(tt, "Rested", rested > 0 and ("%s (%d%%)"):format(Big(rested), rested / max * 100) or "none", 0.4, 0.6, 1)
            if IsResting() then tt:AddLine("Resting here", 0.4, 0.6, 1) end
        end },
}

---------------------------------------------------------------------------
-- The bar
---------------------------------------------------------------------------
local bar
local Redraw
local DIAMOND = "Interface\\AddOns\\ConvrgeForever\\Media\\Diamond"

local Top = { heard = {} }
CF.TopBar = Top
function Top.OnChange(fn) Top.heard[#Top.heard + 1] = fn end
local function Tell() for _, fn in ipairs(Top.heard) do CF.Try("topbar", fn) end end
function Top.Guest(on)
    on = on and true or false
    if (Top.guest or false) == on then return end
    Top.guest = on
    local f = CF:Feature("ui", "topbar")
    if f and f.active and bar then Redraw(f) end
end

local EXP_BAR = 804         -- the game's, on its own (STATUS_BAR_MANAGER_WIDTH)
local function Full(f) return f:Opt("full") end

local function Place(f)
    local edge = f:Opt("edge")
    bar:ClearAllPoints()
    if Full(f) then
        bar:SetPoint(edge .. "LEFT", UIParent, edge .. "LEFT", 0, 0)
        bar:SetPoint(edge .. "RIGHT", UIParent, edge .. "RIGHT", 0, 0)
        return
    end
    local saved = CF.db.layout and CF.db.layout.points and CF.db.layout.points[KEY]
    local pt = saved or { edge, edge, 0, 0 }
    bar:SetWidth(math.min(UIParent:GetWidth(), f:Opt("wide")))
    bar:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
end

-- Lines the pieces up in their groups. Hidden ones take no room.
local function Arrange(f)
    local guest = Top.guest
    local groups, widths = { LEFT = {}, MIDDLE = {}, RIGHT = {} }, { LEFT = 0, MIDDLE = 0, RIGHT = 0 }
    local all = f:Opt("group")
    for _, p in ipairs(PIECES) do
        local b = bar.pieces[p.key]
        if b and b:IsShown() then
            local level = guest and p.key == "xp"
            local side = groups[all] and all or level and "LEFT" or p.side
            if level then table.insert(groups[side], 1, b) else table.insert(groups[side], b) end
            widths[side] = widths[side] + b:GetWidth()
        end
    end
    -- The middle gives way when a side needs the room.
    local half, m = bar:GetWidth() / 2, widths.MIDDLE / 2
    local mid = math.max(-half + widths.LEFT + 6 + m, math.min(half - widths.RIGHT - 6 - m, 0))
    local from = { LEFT = 6, MIDDLE = mid - m, RIGHT = -6 - widths.RIGHT }
    local to = { LEFT = "LEFT", MIDDLE = "CENTER", RIGHT = "RIGHT" }
    for side, list in pairs(groups) do
        local x = from[side]
        for _, b in ipairs(list) do
            b:ClearAllPoints()
            b:SetPoint("LEFT", bar, to[side], x, 0)
            x = x + b:GetWidth()
        end
    end
end

local function ShowTip(f, b, p)
    if not p.tip then return end
    local top = select(2, bar:GetCenter())
    top = top and top > UIParent:GetHeight() / 2
    GameTooltip:SetOwner(b, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    GameTooltip:SetPoint(top and "TOP" or "BOTTOM", b, top and "BOTTOM" or "TOP", 0, top and -4 or 4)
    CF.Try("topbar tooltip", p.tip, f, GameTooltip)
    GameTooltip:Show()
end

local function MakePiece(f, p)
    local b = CreateFrame("Button", nil, bar)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
    b.text:SetWordWrap(false)
    if p.icon then b.icon = W.Icon(b, p.icon, 16) end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    b:RegisterForClicks("AnyUp")
    b:SetScript("OnClick", function(self, button)
        if not p.click then return end
        GameTooltip:Hide()
        p.click(f, button)
    end)
    b:SetScript("OnEnter", function(self) ShowTip(f, self, p) end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:Hide()
    bar.pieces[p.key] = b
    return b
end

-- Writes one piece again. Returns true when the bar needs lining up.
local function Draw(f, p)
    local b = bar.pieces[p.key]
    local on = f:Opt(p.key)
    if not on and not b then return end
    b = b or MakePiece(f, p)
    local ok, text = true, nil
    if on then ok, text = CF.Try("topbar " .. p.key, p.text, f) end
    if not ok then text = nil end
    local was, width = b:IsShown(), b:GetWidth()
    b:SetShown(text and true or false)
    if text then
        b.text:SetText(text)
        b:SetWidth(math.ceil(b.text:GetStringWidth()) + (b.icon and icons and f:Opt("size") + 21 or 14))
    end
    return was ~= b:IsShown() or (text and width ~= b:GetWidth())
end

-- Events come in bursts, so a piece is written once, a moment later.
local function Soon(f, key)
    if not f:Opt(key) then return end
    f.dirty[key] = true
    if f.soon then return end
    f.soon = true
    f:After(0.2, function()
        f.soon = nil
        local move
        for _, p in ipairs(PIECES) do
            if f.dirty[p.key] and Draw(f, p) then move = true end
        end
        wipe(f.dirty)
        if move then Arrange(f) end
    end)
end

local function Restyle(f)
    local look = D.Look()
    local a, size = f:Opt("opacity") / 100, f:Opt("size")
    icons = f:Opt("style") == "icons"
    look.bg, look.border = { look.bg[1], look.bg[2], look.bg[3], a }, { 0, 0, 0, a }
    D.Paint(bar, look)
    bar:SetHeight(f:Opt("height"))
    bar.shade = look.bg
    bar.line:SetShown(not Top.guest)        -- experience is the line then
    bar.line:SetColorTexture(look.accent[1], look.accent[2], look.accent[3], math.min(1, a + 0.2))
    bar.line:ClearAllPoints()
    local inner = f:Opt("edge") == "TOP" and "BOTTOM" or "TOP"
    bar.line:SetPoint(inner .. "LEFT")
    bar.line:SetPoint(inner .. "RIGHT")
    for key, b in pairs(bar.pieces) do
        D.SetFont(b.text, look, icons and key == "clock" and size + 5 or size)
        b.text:ClearAllPoints()
        if b.icon then
            b.icon:SetShown(icons)
            b.icon:SetSize(size + 4, size + 4)
            b.icon:SetPoint("LEFT", 6, 0)
            if key == "xp" and Top.guest then
                b.icon:SetTexture(DIAMOND)
                b.icon:SetTexCoord(0, 1, 0, 1)
                b.icon:SetVertexColor(look.accent[1], look.accent[2], look.accent[3])
            else
                if key == "xp" then W.SetIcon(b.icon, "progress") end
                b.icon:SetVertexColor(unpack(W.TEXT2))
            end
        end
        if b.icon and icons then b.text:SetPoint("LEFT", b.icon, "RIGHT", 5, 0) else b.text:SetPoint("CENTER") end
        b.text:SetTextColor(look.text[1], look.text[2], look.text[3])
        b.text:SetShadowOffset(1, -1)
        b:SetHeight(f:Opt("height"))
    end
end

local function Show(f)
    bar:SetShown(f.active and not (f:Opt("hideCombat") and InCombatLockdown()) or false)
end

function Redraw(f)
    for _, p in ipairs(PIECES) do
        if f:Opt(p.key) and not bar.pieces[p.key] then MakePiece(f, p) end
    end
    Restyle(f)      -- fonts first: widths are measured with them
    for _, p in ipairs(PIECES) do Draw(f, p) end
    Place(f)
    Arrange(f)
    Show(f)
    Tell()
end

local options = {
    { key = "edge", label = "Edge of the screen", kind = "choice", choices = { { "TOP", "Top" }, { "BOTTOM", "Bottom" } }, default = "TOP" },
    { key = "style", label = "Looks", kind = "choice", choices = { { "icons", "Icons and numbers" }, { "words", "Words" } }, default = "icons" },
    { key = "wide", label = "Width", kind = "stepper", min = 300, max = 2600, step = 10, big = 100, default = EXP_BAR,
      tip = "804 is the game's experience bar.", when = function(f) return not f:Opt("full") end },
    { key = "full", label = "As wide as the screen", default = false, tip = "Otherwise it can be moved with /cf move." },
    { key = "height", label = "Height", kind = "stepper", min = 14, max = 48, step = 1, big = 5, default = 28, was = 20 },
    { key = "size", label = "Text size", kind = "stepper", min = 8, max = 24, step = 1, big = 4, default = 12 },
    { key = "opacity", label = "Background, %", kind = "stepper", min = 0, max = 100, step = 5, big = 25, default = 70 },
    { key = "hideCombat", label = "Hide in combat", default = false },
    { key = "group", label = "Line them up", kind = "choice", default = "SPREAD",
      choices = { { "SPREAD", "Spread out" }, { "LEFT", "Left" }, { "MIDDLE", "Middle" }, { "RIGHT", "Right" } } },
    { key = "time", label = "Clock shows", kind = "choice", choices = { { "LOCAL", "Your time" }, { "SERVER", "Server time" } }, default = "LOCAL" },
    { key = "h24", label = "24-hour clock", default = true },
}
local events = {
    PLAYER_ENTERING_WORLD = function(f)
        AskRoster()
        for _, p in ipairs(PIECES) do Soon(f, p.key) end
    end,
    PLAYER_REGEN_DISABLED = function(f) if f:Opt("hideCombat") then bar:Hide() end end,
    PLAYER_REGEN_ENABLED = Show,
    UI_SCALE_CHANGED = function(f) Place(f); Tell() end,
    DISPLAY_SIZE_CHANGED = function(f) Place(f); Tell() end,
}
for _, p in ipairs(PIECES) do
    options[#options + 1] = { key = p.key, label = p.label, default = true, tip = p.tooltip }
    for _, e in ipairs(p.events or {}) do
        events[e] = function(f) Soon(f, p.key) end
    end
end

CF:NewFeature("ui", {
    key = "topbar", label = "Top bar", page = "topbar",
    tip = "A slim bar with what you like to keep an eye on. Hover for more, click to open the window it's about. "
        .. "EllesmereUI's Data Bars does much the same: one of the two is enough.",
    options = options, events = events, version = 2,
    Enable = function(f)
        f.dirty, f.soon = {}, nil
        if not bar then
            bar = CreateFrame("Frame", "ConvrgeForeverTopBar", UIParent, "BackdropTemplate")
            bar:SetFrameStrata("BACKGROUND")    -- behind the game's own frames, so it never covers them
            bar.pieces = {}
            bar.line = bar:CreateTexture(nil, "BORDER")
            bar.line:SetHeight(1)
            bar:HookScript("OnShow", Tell)
            bar:HookScript("OnHide", Tell)
            function Top.Frame()
                if not f.active then return nil end
                local saved = CF.db.layout and CF.db.layout.points and CF.db.layout.points[KEY]
                if Full(f) or not saved then return bar, f:Opt("edge") end
                return bar, CF.Layout.EdgeOf(saved, 90)
            end
            W.OnSkinChanged(function() if f.active then Redraw(f) end end)
            CF.Layout.Register(KEY, {
                frame = bar, label = "Top bar", default = { "TOP", "TOP", 0, 0 }, fixedSize = true,
                active = function() return f.active and not Full(f) end,
                changed = function() if f.active then Place(f); Tell() end end,
            })
        end
        f.bar = bar
        AskRoster()
        Redraw(f)
        f:Every(2, function()
            if not bar:IsShown() then return end
            local move
            for _, p in ipairs(PIECES) do
                if p.tick and f:Opt(p.key) and Draw(f, p) then move = true end
            end
            if move then Arrange(f) end
        end)
        f:Every(60, function() if f:Opt("guild") then AskRoster() end end)
    end,
    Changed = function(f, option)
        -- A place picked at one edge means nothing at the other.
        if option == "edge" and CF.db.layout and CF.db.layout.points then CF.db.layout.points[KEY] = nil end
        Redraw(f)
    end,
    Disable = function() if bar then bar:Hide(); Tell() end end,
})
