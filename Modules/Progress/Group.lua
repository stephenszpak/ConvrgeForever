-- Progress: your group's experience, and the small window of rows it shares with
-- the watch list.
--
--   P.ListWindow(f, key, { label, default, sample, drop })
--       a movable window of rows for feature f, which has the options width, size,
--       bars, lock and maybe solid. sample() gives rows for the layout editor.
--       :Style()        after an option changed
--       :Fill(rows)     { { label, value, fraction, extra, color, text = { r, g, b }, icon, tip = fn(tt), click = fn(button) } }
--                       fraction nil = no bar; extra = how much further (rested), also a fraction
--
-- The client only knows your own experience (UnitXP answers for "player"), so the
-- rest of the group's comes from their own ConvrgeForever, through CF.Comms:
--   "[?]<level>:<now>:<needed>:<rested>"     needed 0 = no experience to gain;
--                                            a "?" asks the others for theirs

local _, CF = ...
local P = CF.Progress
local W, D, Plain = CF.W, CF.Display, CF.Plain

---------------------------------------------------------------------------
-- A window of rows
---------------------------------------------------------------------------
local PAD, GAP = 3, 1

function P.ListWindow(f, key, def)
    local w = { rows = {} }
    local frame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    w.frame = frame
    frame:SetFrameStrata("LOW")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:Hide()

    local look, shown, last, previewing = nil, 0, {}, false
    local over = false

    -- With "solid" on, the background is faint until the mouse is over it.
    local function Paint()
        local faint = f:Opt("solid") and not over
        local bg, e = look.bg, look.border
        W.Paint(frame, bg[1], bg[2], bg[3], faint and 0.15 or bg[4], e[1], e[2], e[3], faint and 0.15 or e[4] or 1)
    end
    local function Hover(on)
        if on == over then return end
        over = on
        Paint()
    end

    local function DragStart() if not f:Opt("lock") then frame.moving = true; frame:StartMoving() end end
    local function DragStop()
        if not frame.moving then return end
        frame.moving = nil
        frame:StopMovingOrSizing()
        local x, y, width, height = frame:GetRect()
        if not x then return end
        local s = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local pt = { CF.Layout.Anchor(x * s, y * s, width * s, height * s, UIParent:GetWidth(), UIParent:GetHeight(),
            frame:GetScale(), "TOP") }
        CF.db.layout.points[key] = pt
        frame:ClearAllPoints()
        frame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
    end
    local function Mouse(b)
        b:SetScript("OnDragStart", DragStart)
        b:SetScript("OnDragStop", DragStop)
        if def.drop then b:SetScript("OnReceiveDrag", def.drop) end
    end
    Mouse(frame)
    frame:SetScript("OnEnter", function() Hover(true) end)
    frame:SetScript("OnLeave", function() Hover(frame:IsMouseOver() and true or false) end)
    frame:SetScript("OnHide", function() over = false; DragStop() end)

    local function StyleRow(r)
        local size = f:Opt("size")
        r:SetHeight(size + 6)
        r.icon:SetSize(size + 4, size + 4)
        if look.style == "eui" and W.skin and W.skin.ApplyBarFill then
            pcall(W.skin.ApplyBarFill, r.sb, true)
        else
            r.sb:SetStatusBarTexture(look.texture)
        end
        for _, fs in ipairs({ r.label, r.value }) do
            D.SetFont(fs, look, size)
            fs:SetShadowOffset(1, -1)
        end
    end

    local function NewRow(i)
        local r = CreateFrame("Button", nil, frame)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetPoint("LEFT", 1, 0)
        r.sb = CreateFrame("StatusBar", nil, r)
        r.sb:SetMinMaxValues(0, 1)
        r.sb:SetPoint("BOTTOMRIGHT")
        r.sb:SetFrameLevel(r:GetFrameLevel())
        r.back = r.sb:CreateTexture(nil, "BACKGROUND")
        r.back:SetAllPoints()
        r.back:SetColorTexture(1, 1, 1, 0.06)
        r.extra = r.sb:CreateTexture(nil, "BORDER")
        r.over = CreateFrame("Frame", nil, r)       -- texts go above the bar
        r.over:SetAllPoints()
        r.over:SetFrameLevel(r.sb:GetFrameLevel() + 2)
        for _, k in ipairs({ "value", "label" }) do
            r[k] = r.over:CreateFontString(nil, "OVERLAY")
            r[k]:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
            r[k]:SetWordWrap(false)
        end
        r.value:SetPoint("RIGHT", -4, 0)
        r.value:SetJustifyH("RIGHT")
        r.label:SetJustifyH("LEFT")
        r.label:SetPoint("RIGHT", r.value, "LEFT", -4, 0)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r:RegisterForDrag("LeftButton")
        Mouse(r)
        r:SetScript("OnClick", function(self, button)
            if def.drop and CursorHasItem() then def.drop() return end
            if self.item and self.item.click then GameTooltip:Hide(); self.item.click(button) end
        end)
        r:SetScript("OnEnter", function(self)
            Hover(true)
            if not (self.item and self.item.tip) then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            CF.Try(key .. " tooltip", self.item.tip, GameTooltip)
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip_Hide(); Hover(frame:IsMouseOver() and true or false) end)
        StyleRow(r)
        w.rows[i] = r
        return r
    end

    local function FillRow(r, item, y)
        local size, width = f:Opt("size"), f:Opt("width") - 2 * PAD
        r.item = item
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, -y)
        r:SetWidth(width)
        local left = item.icon and size + 7 or 0
        r.icon:SetShown(item.icon and true or false)
        r.icon:SetTexture(item.icon)
        r.label:SetPoint("LEFT", left + 4, 0)
        r.label:SetText(item.label)
        local t = item.text or look.text
        r.label:SetTextColor(t[1], t[2], t[3])
        r.value:SetText(item.value or "")
        r.value:SetTextColor(look.text[1], look.text[2], look.text[3])
        local bar = f:Opt("bars") ~= false and item.fraction
        r.sb:SetShown(bar and true or false)
        if bar then
            local c = item.color or look.accent
            local full = width - left
            bar = math.max(0, math.min(1, bar))
            r.sb:SetPoint("TOPLEFT", left, 0)
            r.sb:SetValue(bar)
            r.sb:SetStatusBarColor(c[1], c[2], c[3], 0.75)
            local more = math.min(1 - bar, item.extra or 0)
            r.extra:SetShown(more > 0)
            if more > 0 then
                r.extra:SetColorTexture(0.35, 0.55, 1, 0.45)
                r.extra:ClearAllPoints()
                r.extra:SetPoint("TOPLEFT", full * bar, 0)
                r.extra:SetSize(math.max(1, full * more), size + 6)
            end
        end
        r:Show()
    end

    local function Draw(list)
        local y = PAD
        for i, item in ipairs(list) do
            FillRow(w.rows[i] or NewRow(i), item, y)
            y = y + f:Opt("size") + 6 + GAP
        end
        for i = #list + 1, shown do w.rows[i]:Hide() end
        shown = #list
        frame:SetSize(f:Opt("width"), math.max(10, y - GAP + PAD))
    end

    function w:Fill(list)
        last = list
        if not previewing then Draw(list) end
    end
    function w:Style()
        look = D.Look()
        Paint()
        for _, r in ipairs(self.rows) do StyleRow(r) end
        Draw(previewing and def.sample() or last)
    end
    function w:Show(on)
        self.want = on and true or false
        frame:SetShown(self.want or previewing)
    end

    look = D.Look()
    W.OnSkinChanged(function() if f.active then w:Style() end end)
    CF.Layout.Register(key, {
        frame = frame, label = def.label, default = def.default, place = true, fixedSize = true, edge = "TOP",
        active = function() return f.active end,
        preview = function(on)
            previewing = on and f.active or false
            if previewing then Draw(def.sample()) else Draw(last) end
            frame:SetShown((previewing or w.want) and f.active or false)
        end,
    })
    return w
end

---------------------------------------------------------------------------
-- The group
---------------------------------------------------------------------------
local TOPIC = "groupxp"
local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2
local TOP_LEVEL = 60                    -- when the client won't say
local BIG = 100000000

-- A message goes out at most this often, after a random wait so a whole group
-- doesn't answer in the same moment.
local PACE = { party = { gap = 10, spread = 3 }, raid = { gap = 60, spread = 20 } }

local function Num(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    v = ok and Plain(v) or nil
    return type(v) == "number" and v or nil
end

local function TopLevel() return Num(GetMaxPlayerLevel) or TOP_LEVEL end

-- First name and surname, as in Modules/QoL/Group.lua.
local function FullName(unit)
    local name, second = UnitName(unit)
    name, second = Plain(name), Plain(second)
    if type(name) ~= "string" or name == "" or name == UNKNOWNOBJECT then return nil end
    if type(second) ~= "string" or second == "" then return name end
    local unique = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    local sep = Constants and Constants.CharacterNameSeparatorConsts
    return name .. (unique and (sep and sep.CHARACTERNAME_SURNAME_SEPARATOR or " ") or "-") .. second
end

local function Tidy(name) return (name:gsub("%-", " "):lower()) end

local function IsMe(unit)
    local me = Plain(UnitIsUnit(unit, "player"))
    if me ~= nil and me ~= false then return true end
    return FullName(unit) ~= nil and FullName(unit) == FullName("player")
end

-- The others in the group: { unit, name, key }.
local function Members()
    local list = {}
    local raid = IsInRaid()
    for i = 1, raid and GetNumGroupMembers() or IsInGroup() and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitExists(unit)) and not IsMe(unit) then
            local name = FullName(unit)
            list[#list + 1] = { unit = unit, name = name, key = name and Tidy(name) }
        end
    end
    return list
end

-- Who sent this. A name without its surname only counts when it fits one person.
local function MemberBySender(sender)
    sender = Tidy(sender)
    local first, found = sender:match("^%S+"), nil
    for _, m in ipairs(Members()) do
        if m.key == sender then return m end
        if m.key and m.key:match("^%S+") == first and not (m.key:find(" ", 1, true) and sender:find(" ", 1, true)) then
            if found then return nil end
            found = m
        end
    end
    return found
end

---------------------------------------------------------------------------
-- What we send
---------------------------------------------------------------------------
-- Where it goes; nil when alone, or in a raid without that option.
local function Channel(f)
    if not IsInGroup() then return nil end
    local raid = IsInRaid()
    if raid and not f:Opt("raids") then return nil end
    return IsInGroup(INSTANCE) and "INSTANCE_CHAT" or raid and "RAID" or "PARTY"
end

local function Mine()
    local level = Num(UnitLevel, "player")
    if not level or level < 1 then return nil end
    local now, need, rested = P.XP()
    if not now then
        -- Nothing to gain, or just not known right now?
        if level < TopLevel() and not (IsXPUserDisabled and Plain(IsXPUserDisabled())) then return nil end
        now, need, rested = 0, 0, 0
    end
    return { level = level, now = math.floor(now), need = math.floor(need), rested = math.floor(rested) }
end

-- Worth telling the others? Half a percent of the level, or rest starting, running out or growing by a tenth.
local function Differs(a, b)
    if not a or a.level ~= b.level or a.need ~= b.need then return true end
    if b.need == 0 then return false end
    return math.abs(a.now - b.now) >= b.need / 200 or (a.rested > 0) ~= (b.rested > 0)
        or math.abs(a.rested - b.rested) >= b.need / 10
end

local function Locked()
    return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() and true or false
end

local Flush
local function Tell(f)
    if f.waiting or not Channel(f) then return end
    f.waiting = true
    local pace = PACE[IsInRaid() and "raid" or "party"]
    local wait = f.sentAt and math.max(0, pace.gap - (GetTime() - f.sentAt)) or 0
    f:After(wait + math.random() * pace.spread, Flush)
end

function Flush(f)
    f.waiting = nil
    local channel = Channel(f)
    if not channel then return end
    if Locked() then        -- try again later; by then it's newer too
        f.waiting = true
        f:After(5, Flush)
        return
    end
    local me = Mine()
    if not me or not (f.ask or f.asked or Differs(f.sent, me)) then return end
    local text = ("%s%d:%d:%d:%d"):format(f.ask and "?" or "", me.level, me.now, me.need, me.rested)
    if CF.Comms.Send(TOPIC, text, channel) then
        f.sent, f.sentAt, f.ask, f.asked = me, GetTime(), nil, nil
    end
end

---------------------------------------------------------------------------
-- What arrives
---------------------------------------------------------------------------
local function Parse(text)
    if type(text) ~= "string" or #text > 48 then return nil end
    local ask, level, now, need, rested = text:match("^(%??)(%d+):(%d+):(%d+):(%d+)$")
    level, now, need, rested = tonumber(level), tonumber(now), tonumber(need), tonumber(rested)
    if not (level and now and need and rested) then return nil end
    if level < 1 or level > math.max(TopLevel(), TOP_LEVEL) or need > BIG or now > need or rested > BIG then return nil end
    return { level = level, now = now, need = need, rested = rested, at = GetTime() }, ask == "?"
end

local CHANNELS = { PARTY = true, RAID = true, INSTANCE_CHAT = true }
local Redraw, Soon

local function Heard(f, text, sender, channel)
    if not CHANNELS[channel] or not Channel(f) then return end
    local info, ask = Parse(text)
    if not info then return end
    local m = MemberBySender(sender)
    if not (m and m.key) then return end
    f.peers[m.key] = info
    if ask then f.asked = true; Tell(f) end
    Soon(f)
end

-- A member's level, experience now, needed and rested; only the level when that's all there is.
local function Known(f, m)
    local level = Num(UnitLevel, m.unit)
    if level and level < 1 then level = nil end
    local p = m.key and f.peers[m.key]
    if p and (not level or p.level == level) then return p.level, p.now, p.need, p.rested, p.at end
    return level
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local win
local function Big(n) return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n) end

local function ClassColor(unit)
    local _, class = UnitClass(unit)
    class = Plain(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return { c.r, c.g, c.b } end
end

local function Row(name, color, level, now, need, rested, note, away)
    local row = { label = ("%s  %s"):format(level or "?", name), text = away and { 0.5, 0.5, 0.5 } or color }
    local gains = need and need > 0
    if gains then
        row.fraction, row.extra = now / need, rested / need
        row.value = ("%d%%"):format(math.floor(now / need * 100)) .. (rested > 0 and W.C("6699ff", " +") or "")
        row.color = rested > 0 and { 0.25, 0.45, 0.85 } or { 0.5, 0.25, 0.65 }
    elseif level and level >= TopLevel() then
        row.value = W.C(W.GREY, "top level")
    end
    row.tip = function(tt)
        tt:SetText(name, 1, 1, 1)
        tt:AddDoubleLine("Level", tostring(level or "?"), 0.7, 0.7, 0.7, 1, 1, 1)
        if gains then
            tt:AddDoubleLine("This level", ("%s / %s"):format(Big(now), Big(need)), 0.7, 0.7, 0.7, 1, 1, 1)
            tt:AddDoubleLine("Still to go", Big(need - now), 0.7, 0.7, 0.7, 1, 1, 1)
            tt:AddDoubleLine("Rested", rested > 0 and ("%s (%d%%)"):format(Big(rested), rested / need * 100) or "none",
                0.7, 0.7, 0.7, 0.4, 0.6, 1)
        end
        if away then tt:AddLine("Offline", 0.6, 0.6, 0.6) end
        if note then tt:AddLine(note, 0.6, 0.6, 0.6, true) end
    end
    return row
end

local function Rows(f)
    local rows, below = {}, false
    local top = TopLevel()
    local me = Mine()
    if not me or me.level < top then below = true end
    if f:Opt("self") then
        rows[1] = Row(FullName("player") or "You", ClassColor("player"), me and me.level, me and me.now, me and me.need, me and me.rested)
    end
    for _, m in ipairs(Members()) do
        local level, now, need, rested, at = Known(f, m)
        if not level or level < top then below = true end
        local note
        if at then
            local mins = math.floor((GetTime() - at) / 60)
            note = mins >= 1 and ("Heard %d min ago"):format(mins) or nil
        elseif not level or level < top then
            note = "Their progress shows when they use this too."
        end
        rows[#rows + 1] = Row(m.name or "Unknown", ClassColor(m.unit), level, now, need, rested, note, Plain(UnitIsConnected and UnitIsConnected(m.unit)) == false)
    end
    return rows, below
end

function Redraw(f)
    if not Channel(f) then win:Show(false) return end
    local rows, below = Rows(f)
    win:Fill(rows)
    win:Show(#rows > 0 and (below or not f:Opt("hideTop")))
end

function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Redraw(f) end)
end

-- Joined or left a group, or it changed kind: what was heard is only good for this one.
local function CheckGroup(f)
    local channel = Channel(f)
    if channel ~= f.channel then
        if not IsInGroup() then wipe(f.peers) end
        f.channel, f.sent = channel, nil
        f.ask = channel and true or nil
        if channel then Tell(f) end
    elseif channel then
        local here = {}
        for _, m in ipairs(Members()) do
            if not m.key then here = nil break end      -- a name isn't known yet: don't forget anyone
            here[m.key] = true
        end
        for key in pairs(here and f.peers or {}) do if not here[key] then f.peers[key] = nil end end
    end
    Soon(f)
end

local function Gained(f) Tell(f); Soon(f) end

CF:NewFeature("progress", {
    key = "groupXP", label = "Group XP", page = "group",
    tip = "A small window with everyone's level and how far along it they are. The game only tells us their level, so progress shows for "
        .. "people who switched this on too. While it's on, your level, experience and rested experience are sent to your group.",
    options = {
        { key = "self", label = "Show yourself", default = true },
        { key = "raids", label = "Also in raids", default = false, tip = "Off, nothing is sent or shown in a raid." },
        { key = "hideTop", label = "Hide when everyone is at the top level", default = true },
        { key = "bars", label = "Progress bars", default = true },
        { key = "lock", label = "Lock the window", default = false, tip = "Unlocked, drag it where you want it. /cf move works too." },
        { key = "width", label = "Width", kind = "stepper", min = 120, max = 400, step = 10, big = 50, default = 200 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
    },
    events = {
        GROUP_ROSTER_UPDATE = CheckGroup,
        PLAYER_ENTERING_WORLD = CheckGroup,
        UNIT_NAME_UPDATE = Soon,
        UNIT_CONNECTION = Soon,
        UNIT_LEVEL = Soon,
        PLAYER_XP_UPDATE = Gained,
        PLAYER_LEVEL_UP = Gained,
        UPDATE_EXHAUSTION = Gained,
        ENABLE_XP_GAIN = Gained,
        DISABLE_XP_GAIN = Gained,
    },
    Enable = function(f)
        f.peers, f.soon, f.waiting, f.channel, f.sent, f.ask, f.asked = {}, nil, nil, nil, nil, nil, nil
        if not win then
            win = P.ListWindow(f, "progress.group", {
                label = "Group XP", default = { "TOPLEFT", "TOPLEFT", 20, -260 },
                sample = function()
                    return {
                        Row("Anna Reed", { 0.96, 0.55, 0.73 }, 24, 700, 1000, 200),
                        Row("Bram Stone", { 0.78, 0.61, 0.43 }, 23, 350, 1000, 0),
                        Row("Cora Vale", { 0.41, 0.8, 0.94 }, 25),
                    }
                end,
            })
            CF.Comms.On(TOPIC, function(...) if f.active then Heard(f, ...) end end)
        end
        f.window = win
        win:Style()
        CheckGroup(f)
        Redraw(f)
    end,
    Changed = function(f)
        win:Style()
        CheckGroup(f)
        Redraw(f)
    end,
    Disable = function(f) win:Show(false); f.peers = {} end,
})
