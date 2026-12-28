-- Upgrades & Best In Slot: one number for a character's gear.
--
-- The gear score, our own sum and an open one:
--
--     score = 10 x (sum of item level x quality x share over all slots) / (sum of the shares)
--
--   quality   poor 0.6, common 0.7, uncommon 0.85, rare 1, epic 1.15, legendary 1.3
--   share     how much a slot counts, in SHARE below: big armor pieces and each hand 10, the other armor 8,
--             neck, back, wrists, rings and trinkets 6, ranged 4
--   An empty slot is 0. A two-handed weapon counts for both hands.
--
-- So rare gear of item level 60 in every slot is 600. It knows nothing of stats, spec or enchants.
--
--   X.GearScore(unit or items)   the score, whether all of it could be read, and the average item level.
--                                items = { [slot] = link or item ID }. nil: nothing could be read
--   X.ScoreColor(share)          r, g, b for a score as a share of what it's held against
--   X.Seen(unit)                 what is known about a player: { name, class, level, score, average, missing, at, from =
--                                "read" | "told" }
--
-- Other players' gear is read by inspecting them: one at a time, seconds apart, never in combat, and never while the
-- player's own inspect window is open. Whoever else asks the game to inspect goes first. In a group and guild the
-- numbers also travel between users of this, while it's on and the player wants it:
--   "[?]1:<score>:<average x 10>:<enchants missing>:<level>:<class>", a "?" asks the others for theirs.
--
-- Saved: db.scores[charKey] = { name, class, realm, level, score, average, t } for the player's own characters

local _, CF = ...
local X = CF.Best
local M = CF.modules.best
local W, Plain = CF.W, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local TOPIC = "gearscore"
local FRESH, STALE = 10 * 60, 45 * 60       -- how long what was read of somebody is good; when it's forgotten
local PACE, ANSWER, GIVEWAY = 2.5, 4, 5     -- seconds between two inspections, to wait for one, after somebody else's
local TOP, MOST = 60, 2000

local QUALITY = { [0] = 0.6, 0.7, 0.85, 1, 1.15, 1.3 }
local SHARE = { [1] = 10, [5] = 10, [7] = 10, [16] = 10, [17] = 10, [3] = 8, [6] = 8, [8] = 8, [10] = 8,
    [2] = 6, [9] = 6, [11] = 6, [12] = 6, [13] = 6, [14] = 6, [15] = 6, [18] = 4 }
local ALL = 0
for _, n in pairs(SHARE) do ALL = ALL + n end

local feature
local seen = {}             -- [guid] = what was read
local told = {}             -- [name] = what they said about themselves
local Draw

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    return ok and Plain(v) or nil
end

---------------------------------------------------------------------------
-- The sum
---------------------------------------------------------------------------
-- Level and quality of a link or an item ID, from the game, else from our own list.
local function Facts(item)
    local known = type(item) == "number" and X.Item and X.Item(item) or nil
    return X.Level(item) or known and Num(known.level), X.Quality(item) or known and Num(known.quality)
end

local function Sum(items)
    local sum, whole = 0, true
    for slot, share in pairs(SHARE) do
        local item = items[slot]
        if not item and slot == 17 and items[16] and Plain((select(4, C_Item.GetItemInfoInstant(items[16])))) == "INVTYPE_2HWEAPON" then item = items[16] end
        if item then
            local level, quality = Facts(item)
            if level and quality then sum = sum + level * (QUALITY[quality] or 1) * share else whole = false end
        end
    end
    return floor(sum / ALL * 10 + 0.5), whole
end

function X.GearScore(what)
    local items, waiting = what, false
    if type(what) == "string" then items, waiting = X.Worn(what) end
    if type(items) ~= "table" or not next(items) then return nil, false end
    local score, whole = Sum(items)
    return score, whole and not waiting, X.Average(items)
end

function X.ScoreColor(share)
    if share >= 0.95 then return 0.4, 0.87, 0.4 elseif share >= 0.8 then return 1, 0.85, 0.3 end
    return 1, 0.5, 0.4
end

---------------------------------------------------------------------------
-- Who
---------------------------------------------------------------------------
-- First name and surname, as in Progress' Group.lua.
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
local function GUID(unit) local g = Plain(UnitGUID(unit)); return type(g) == "string" and g or nil end

local function IsMe(unit)
    local a, b = GUID(unit), GUID("player")
    return unit == "player" or a ~= nil and a == b
end

-- The others in the group: { unit, guid, name }
local function Members()
    local list, raid = {}, IsInRaid()
    for i = 1, raid and (GetNumGroupMembers() or 0) or IsInGroup() and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitExists(unit)) and not IsMe(unit) then list[#list + 1] = { unit = unit, guid = GUID(unit), name = FullName(unit) } end
    end
    return list
end

local function CharKey()
    local name, ruleset = CF.PlayerName(), CF.Ruleset()
    return name and ruleset and CF.KeyName(name) .. "-" .. ruleset or nil
end

local function Read(unit)
    local items, waiting = X.Worn(unit)
    if not next(items) then return nil end
    local score, whole = Sum(items)
    local level = Num(UnitLevel(unit))
    if level and level < 1 then level = nil end
    return { name = FullName(unit), class = Plain((select(2, UnitClass(unit)))), level = level, score = score, average = X.Average(items),
        missing = X.Unenchanted and #X.Unenchanted(items, level or TOP) or nil, at = GetTime(), from = "read" }, whole and not waiting
end

local mine
local function Mine()
    if not mine then
        local r, whole = Read("player")
        if not r then return nil end
        r.name = CF.PlayerName() or r.name
        if not whole then return r end
        mine = r
        local key = CharKey()
        if key then
            M.db.scores = M.db.scores or {}
            M.db.scores[key] = { name = r.name, class = r.class, realm = CF.Ruleset(), level = r.level, score = r.score, average = r.average, t = time() }
        end
    end
    return mine
end

local function Known(guid, name)
    local r = guid and seen[guid]
    local t = name and told[Tidy(name)]
    if r and t and t.at > r.at + FRESH then return t end        -- they changed since
    return r or t
end
function X.Seen(unit)
    if IsMe(unit) then return Mine() end
    return Known(GUID(unit), FullName(unit))
end

---------------------------------------------------------------------------
-- What a score is held against
---------------------------------------------------------------------------
local best = {}             -- [spec .. level] = score of the best we know, false: being worked out or not known
local function BestFor(class, level)
    local spec
    if class == Plain((select(2, UnitClass("player")))) then spec = X.Spec and X.Spec()
    else
        local list = X.Specs and class and X.Specs(class)
        spec = list and list[1] and list[1].key
    end
    if not (spec and level and X.Rank) then return nil end
    local key = spec .. level
    if best[key] ~= nil then return best[key] or nil end
    if InCombatLockdown() or not feature.active then return nil end
    best[key] = false
    -- A slot at a time: going through every item of every slot at once would be felt.
    local at, items = 0, {}
    local function Step()
        if InCombatLockdown() then return feature:After(5, Step) end
        at = at + 1
        local slot = X.GEAR[at]
        if not slot then
            if next(items) then best[key] = X.GearScore(items) or false end
            if Draw then Draw() end
            return
        end
        local place = (slot == 12 or slot == 14) and 2 or 1
        local ok, list = CF.Try("gear score", X.Rank, slot, spec, { level = level })
        local top = ok and list and list[place]
        local item = top and top.item
        if type(item) == "table" then item = item.id end
        items[slot] = item
        feature:After(0.05, Step)
    end
    feature:After(0, Step)
end

-- The number to compare with, and what to call it; nil when there's none.
local function Yardstick(r, guid)
    local how = feature:Opt("against")
    if how == "GROUP" then
        local sum, n, us = 0, 0, false
        for _, m in ipairs(Members()) do
            local k = Known(m.guid, m.name)
            if m.guid and m.guid == guid then us = true end
            if k then sum, n = sum + k.score, n + 1 end
        end
        local me = Mine()
        if me then sum, n = sum + me.score, n + 1 end
        if guid and guid == GUID("player") then us = true end
        if n >= 2 and us then return sum / n, "your group" end
    elseif how == "OWN" then
        local sum, n = 0, 0
        for key, c in pairs(M.db.scores or {}) do
            if key ~= CharKey() and type(c.score) == "number" then sum, n = sum + c.score, n + 1 end
        end
        if n > 0 then return sum / n, n == 1 and "your other character" or "your other characters" end
    elseif how == "BEST" then
        local top = BestFor(r.class, r.level)
        if top and top > 0 then return top, "the best we know at that level" end
    end
end

-- "+8% on your group", and its color
local function Grade(r, guid)
    local with, what = Yardstick(r, guid)
    if not with or with <= 0 then return nil end
    local share = r.score / with
    if feature:Opt("against") == "BEST" then return ("%d%% of %s"):format(floor(share * 100 + 0.5), what), share, ("%d%%"):format(floor(share * 100 + 0.5)) end
    local off = floor((share - 1) * 100 + 0.5)
    if off == 0 then return "same as " .. what, share, "0%" end
    return ("%d%% %s %s"):format(math.abs(off), off > 0 and "above" or "below", what), share, ("%+d%%"):format(off)
end

---------------------------------------------------------------------------
-- Tooltips of players
---------------------------------------------------------------------------
local shown = setmetatable({}, { __mode = "k" })        -- [tooltip] = the player it's about; false once it has our lines

local function Lines(tt, r, guid)
    local score = ("%d"):format(r.score)
    if r.from == "told" then score = score .. " |cff999999(theirs)|r" elseif r.part then score = score .. " |cff999999or more|r" end
    local text, share = Grade(r, guid)
    local cr, cg, cb = 1, 1, 1
    if share then cr, cg, cb = X.ScoreColor(share) end
    tt:AddDoubleLine("Gear score", score, 0.6, 0.8, 1, cr, cg, cb)
    if feature:Opt("itemLevel") then tt:AddDoubleLine("Average item level", ("%.1f"):format(r.average), 0.6, 0.8, 1, 1, 1, 1) end
    if text then tt:AddLine(text:sub(1, 1):upper() .. text:sub(2), 0.65, 0.65, 0.65) end
    if feature:Opt("enchants") and (r.missing or 0) > 0 then
        tt:AddLine(("%d %s no enchant"):format(r.missing, r.missing == 1 and "piece has" or "pieces have"), 1, 0.6, 0.4)
    end
end

local function OnUnit(tt, data)
    if not feature.active or not feature:Opt("tooltip") then return end
    local guid = Plain(data.guid)
    if type(guid) ~= "string" or guid:sub(1, 7) ~= "Player-" or shown[tt] == guid then return end
    if shown[tt] == nil then tt:HookScript("OnTooltipCleared", function(self) shown[self] = "" end) end
    shown[tt] = guid
    local unit = Call(UnitTokenFromGUID, guid)
    local r = guid == GUID("player") and Mine() or Known(guid, unit and FullName(unit))
    if r then Lines(tt, r, guid) else feature.waits = { tt, guid } end
end

-- It was just read, and the tooltip is still about that player.
local function LateLines(guid)
    local w = feature.waits
    if not w or w[2] ~= guid then return end
    feature.waits = nil
    local tt = w[1]
    if shown[tt] == guid and seen[guid] and tt:IsShown() then Lines(tt, seen[guid], guid); tt:Show() end
end

---------------------------------------------------------------------------
-- Inspecting, one at a time
---------------------------------------------------------------------------
local asked                 -- { guid, unit, at, reads }: the one being asked about
local mineNow, elsewhere = false, 0
local near, tries = {}, {}  -- [guid] = unit and when it was seen; [guid] = when it may be tried again
local wanted                -- the window asked for everybody
local waiting               -- a step is coming

local function WindowOpen()
    if InspectFrame and InspectFrame:IsShown() then return true end
    return PlayerSpellsFrame and PlayerSpellsFrame.IsInspecting and PlayerSpellsFrame:IsShown() and Call(PlayerSpellsFrame.IsInspecting, PlayerSpellsFrame) and true or false
end

local function CanAsk(unit)
    return Call(UnitIsVisible, unit) and Call(CanInspect, unit) and (not CheckInteractDistance or Call(CheckInteractDistance, unit, 1)) and true or false
end

local function Due(guid)
    local r, now = seen[guid], GetTime()
    if r and not r.part and now - r.at < FRESH then return false end
    return now >= (tries[guid] or 0)
end

-- Who's next, and whether somebody is only out of reach.
local function Next(f)
    local later = false
    if wanted or f:Opt("group") then
        for _, m in ipairs(Members()) do
            if m.guid and Due(m.guid) then
                if CanAsk(m.unit) then return m.unit, m.guid end
                later = true
            elseif m.guid and not seen[m.guid] then later = true end
        end
    end
    if f:Opt("nearby") then
        local now = GetTime()
        for guid, n in pairs(near) do
            if now - n.at > 30 then near[guid] = nil
            elseif Due(guid) and GUID(n.unit) == guid and CanAsk(n.unit) then return n.unit, guid end
        end
    end
    return nil, nil, later
end

local Step
local function Soon(f, seconds)
    local at = GetTime() + seconds
    if waiting and waiting <= at then return end
    waiting = at
    f:After(seconds, function() if waiting == at then waiting = nil; Step(f) end end)
end

function Step(f)
    if type(NotifyInspect) ~= "function" or InCombatLockdown() then return end     -- goes on after combat
    local now = GetTime()
    if asked then
        if now - asked.at < ANSWER then return Soon(f, 1) end
        tries[asked.guid] = now + 60          -- no answer
        asked = nil
    end
    local unit, guid, later = Next(f)
    if unit then
        if WindowOpen() or now - elsewhere < GIVEWAY then return Soon(f, GIVEWAY) end
        asked = { guid = guid, unit = unit, at = now, reads = 0 }
        mineNow = true
        local ok = pcall(NotifyInspect, unit)
        mineNow = false
        if not ok then tries[guid], asked = now + 300, nil end
        return Soon(f, PACE)
    end
    if later then Soon(f, 15) else wanted = nil end
end

local function Keep(f, guid, r, whole)
    r.part = not whole or nil
    seen[guid] = r
    LateLines(guid)
    if Draw then Draw() end
end

-- The game has somebody's gear: ours to ask for, or anyone's.
local function Ready(f, guid)
    guid = Plain(guid)
    if type(guid) ~= "string" or guid == GUID("player") then return end
    local unit = asked and asked.guid == guid and asked.unit or Call(UnitTokenFromGUID, guid)
    if not unit or InCombatLockdown() then return end
    local reads = 0
    local function Look()
        if InCombatLockdown() or GUID(unit) ~= guid then return end
        local r, whole = Read(unit)
        reads = reads + 1
        -- Links and items come in one after another.
        if (not r or not whole) and reads < 4 then return f:After(0.6, Look) end
        if asked and asked.guid == guid then asked = nil end
        if r then
            Keep(f, guid, r, whole)
            if not whole then tries[guid] = GetTime() + 60 end
        else tries[guid] = GetTime() + 120 end
    end
    f:After(0.2, Look)
end

local function Near(f, unit)
    unit = Plain(unit)
    if not f:Opt("nearby") or type(unit) ~= "string" or InCombatLockdown() then return end
    if Call(UnitIsPlayer, unit) ~= true then return end
    local guid = GUID(unit)
    if not guid or IsMe(unit) then return end
    near[guid] = { unit = unit, at = GetTime() }
    if Due(guid) then Soon(f, 0.3) end
end

---------------------------------------------------------------------------
-- Telling each other
---------------------------------------------------------------------------
local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2
local function GroupChannel()
    if not IsInGroup() then return nil end
    return IsInGroup(INSTANCE) and "INSTANCE_CHAT" or IsInRaid() and "RAID" or "PARTY"
end

local last = {}             -- [channel] = { text, at }
local function Tell(f, channel, ask, answer)
    local r = channel and Mine()
    if not (r and r.level and r.class) then return end
    local text = ("1:%d:%d:%s:%d:%s"):format(r.score, floor(r.average * 10 + 0.5), r.missing or "", r.level, r.class)
    local l = last[channel]
    if not ask and l and (l.text == text and not answer or GetTime() - l.at < 20) then return end
    if CF.Comms.Send(TOPIC, (ask and "?" or "") .. text, channel) then last[channel] = { text = text, at = GetTime() } end
end

local function TellSoon(f, ask, answer)
    if ask then f.ask = true end
    if answer then f.answer = true end
    if f.telling then return end
    f.telling = true
    f:After(2 + math.random() * (IsInRaid() and 10 or 3), function()
        local a, b = f.ask, f.answer
        f.telling, f.ask, f.answer = nil, nil, nil
        if f:Opt("tellGroup") then Tell(f, GroupChannel(), a, b) end
        if f:Opt("tellGuild") and Call(IsInGuild) then Tell(f, "GUILD") end
    end)
end

local CLASSES = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true, SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }
local GROUP = { PARTY = true, RAID = true, INSTANCE_CHAT = true }

local function Parse(text)
    if type(text) ~= "string" or #text > 60 then return nil end
    local ask, score, average, missing, level, class = text:match("^(%??)1:(%d+):(%d+):(%d*):(%d+):(%u+)$")
    score, average, level = tonumber(score), tonumber(average), tonumber(level)
    if not (score and average and level and CLASSES[class]) then return nil end
    missing = tonumber(missing)
    if score > MOST or average > 1500 or level < 1 or level > max(TOP, Call(GetMaxPlayerLevel) or 0) or (missing or 0) > #X.GEAR then return nil end
    -- The best quality there is on every piece: more than that can't be right.
    if score > average * QUALITY[5] * 1.5 + 5 then return nil end
    return { score = score, average = average / 10, missing = missing, level = level, class = class, at = GetTime(), from = "told" }, ask == "?"
end

local function Heard(f, text, sender, channel)
    if not (GROUP[channel] and f:Opt("tellGroup") or channel == "GUILD" and f:Opt("tellGuild")) then return end
    local r, ask = Parse(text)
    if not r then return end
    local key, me = Tidy(sender), CF.PlayerName()
    if me and Tidy(me) == key then return end
    if GROUP[channel] then
        -- Only somebody who's here, and a first name alone only when it fits one of them.
        local found
        for _, m in ipairs(Members()) do
            local name = m.name and Tidy(m.name)
            if name == key then found = m break end
            if name and name:match("^%S+") == key:match("^%S+") and not (key:find(" ", 1, true) and name:find(" ", 1, true)) then
                if found then return end
                found = m
            end
        end
        if not found then return end
        local level = Num(UnitLevel(found.unit))
        if level and level > 0 and level ~= r.level then return end
        key, r.name = Tidy(found.name), found.name
        r.class = Plain((select(2, UnitClass(found.unit)))) or r.class
    else r.name = sender end
    told[key] = r
    if ask then TellSoon(f, nil, true) end
    if Draw then Draw() end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local win
local COLS = { { 130, "LEFT", flex = true }, { 52, "RIGHT" }, { 60, "RIGHT" }, { 60, "RIGHT" }, { 72, "RIGHT" }, { 60, "RIGHT" } }

local function Ago(at)
    local n = floor((GetTime() - at) / 60)
    return n < 1 and "now" or n < 60 and n .. " min" or floor(n / 60) .. " h"
end

local function Rows()
    local list = {}
    local me = Mine()
    list[1] = { r = me, name = CF.PlayerName() or "You", guid = GUID("player"), class = Plain((select(2, UnitClass("player")))) }
    for _, m in ipairs(Members()) do
        list[#list + 1] = { r = Known(m.guid, m.name), name = m.name or "?", guid = m.guid, class = Plain((select(2, UnitClass(m.unit)))), unit = m.unit }
    end
    table.sort(list, function(a, b)
        local x, y = a.r and a.r.score or -1, b.r and b.r.score or -1
        if x ~= y then return x > y end
        return a.name < b.name
    end)
    local rows, sum, levels, n = {}, 0, 0, 0
    for _, m in ipairs(list) do
        local r = m.r
        local c = m.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
        local name = c and c.colorStr and ("|c%s%s|r"):format(c.colorStr, m.name) or m.name
        if r then
            sum, levels, n = sum + r.score, levels + r.average, n + 1
            local text, share, short = Grade(r, m.guid)
            if share then
                local cr, cg, cb = X.ScoreColor(share)
                short = ("|cff%02x%02x%02x%s|r"):format(cr * 255, cg * 255, cb * 255, short)
            end
            rows[#rows + 1] = { cols = { name, r.score .. (r.part and "+" or ""), ("%.1f"):format(r.average), r.missing and tostring(r.missing) or "?", short or "",
                r.from == "told" and "theirs" or Ago(r.at) },
                tip = function(tt)
                    tt:SetText(m.name, c and c.r or 1, c and c.g or 1, c and c.b or 1)
                    Lines(tt, r, m.guid)
                    if r.from == "told" then tt:AddLine("What their own ConvrgeForever says", 0.6, 0.6, 0.6)
                    elseif r.part then tt:AddLine("Some of it couldn't be read", 0.6, 0.6, 0.6) end
                end }
        else
            rows[#rows + 1] = { cols = { name, "?", "", "", "", asked and m.guid == asked.guid and "asking" or "" }, r = 0.6, g = 0.6, b = 0.6 }
        end
    end
    return rows, n > 0 and sum / n or nil, n > 0 and levels / n or nil, #list - n
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverGearScores", UIParent, "BackdropTemplate")
    w:SetSize(500, 330)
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
    tinsert(UISpecialFrames, "ConvrgeForeverGearScores")
    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Gear Scores")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)
    w.again = W.Button(w, "Read again", 90, 20, function()
        for _, m in ipairs(Members()) do if m.guid then seen[m.guid], tries[m.guid] = nil, nil end end
        mine, wanted = nil, true
        if IsInGroup() then TellSoon(feature, true) end
        Soon(feature, 0.1)
        Draw()
    end)
    w.again:SetPoint("TOPRIGHT", -36, -8)
    W.Tooltip(w.again, "Reads everyone's gear once more, one after another. They have to be close by, and nobody is read in combat.")
    w.head = W.ListHeader(w, COLS, { "Name", "Score", "Item level", "No enchant", "Compared", "Read" })
    w.head:SetPoint("TOPLEFT", 14, -40)
    w.head:SetPoint("TOPRIGHT", -14, -40)
    w.list = W.List(w, COLS, 20, 11)
    w.list:SetPoint("TOPLEFT", 14, -60)
    w.list:SetPoint("BOTTOMRIGHT", -14, 34)
    w.sum = W.Text(w, 11, 0.7, 0.7, 0.7)
    w.sum:SetPoint("BOTTOMLEFT", 14, 12)
    w.sum:SetPoint("BOTTOMRIGHT", -14, 12)
    w:SetScript("OnShow", function() Draw() end)
    W.ApplySkin(w)
    return w
end

local drawing
function Draw()
    if drawing or not (win and win:IsShown()) then return end
    drawing = true
    feature:After(0.1, function()
        drawing = nil
        if not win:IsShown() then return end
        local rows, score, level, unknown = Rows()
        win.list:SetData(rows)
        local text = score and ("Average: %d, item level %.1f."):format(floor(score + 0.5), level) or ""
        if unknown > 0 then text = text .. (" %d not read yet: come closer, out of combat."):format(unknown) end
        win.sum:SetText(text)
    end)
end

X.Command("score", function()
    if not feature.active then return CF.Print("Gear score is off: switch it on in /cf > Upgrades & Best In Slot > Gear Score.", M.title) end
    win = win or MakeWindow()
    win:SetShown(not win:IsShown())
    if win:IsShown() then
        wanted = true
        Soon(feature, 0.1)
        if IsInGroup() then TellSoon(feature, true) end
    end
end, "/cf score")

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function Roster(f)
    local now, group = GetTime(), IsInGroup() and true or false
    for guid, r in pairs(seen) do if now - r.at > STALE then seen[guid] = nil end end
    for name, r in pairs(told) do if now - r.at > STALE then told[name] = nil end end
    if group and not f.inGroup then TellSoon(f, true) end
    f.inGroup = group
    if group then Soon(f, 3) else wanted = nil end
    Draw()
end

local function Changed(f)
    mine = nil
    if f.reading then return end
    f.reading = true
    f:After(1.5, function() f.reading = nil; Mine(); TellSoon(f); Draw() end)
end

local hooked
feature = CF:NewFeature("best", {
    key = "gearScore", page = "score", label = "Gear score",
    tip = "One number for a character's gear, on players' tooltips and for your whole group in /cf score. It only adds up item level and quality: "
        .. "it says nothing about how well someone plays, or whether their stats suit them.",
    options = {
        { label = "10 x item level x quality (rare 1, epic 1.15), averaged over all slots.", kind = "note" },
        { label = "Head, chest, legs and each hand count most, ranged least; empty is 0.", kind = "note" },
        { label = "Two-handed weapons count for both hands. All rare of level 60 is 600.", kind = "note" },
        { key = "tooltip", label = "On players' tooltips", default = true },
        { key = "itemLevel", label = "With their average item level", default = true, when = function(f) return f:Opt("tooltip") end },
        { key = "enchants", label = "Say how many pieces have no enchant", default = true, when = function(f) return f:Opt("tooltip") end },
        { key = "against", label = "Compare with", kind = "choice", default = "GROUP",
            choices = { { "GROUP", "My group's average" }, { "OWN", "My other characters" }, { "BEST", "The best for that level" }, { "NONE", "Nothing" } } },
        { key = "group", label = "Read my group's gear by itself", default = true,
            tip = "Inspects one member at a time, seconds apart, when they're close and nobody is fighting. Never while you're inspecting someone yourself." },
        { key = "nearby", label = "Read players I point at, target or see a nameplate of", default = false,
            tip = "The same way. Without it, the score of someone outside your group shows once you've inspected them." },
        { key = "tellGroup", label = "Share mine with my group", default = true, tip = "Only other ConvrgeForever users get it, and you see theirs from any distance." },
        { key = "tellGuild", label = "Share mine with my guild", default = false },
        { label = "Show my group", kind = "button", width = 130, click = function() X.commands.score("") end, when = function(f) return f.active end },
    },
    events = {
        INSPECT_READY = Ready,
        GROUP_ROSTER_UPDATE = Roster,
        PLAYER_ENTERING_WORLD = function(f) Changed(f); Roster(f) end,
        PLAYER_REGEN_ENABLED = function(f) Soon(f, 3) end,
        PLAYER_EQUIPMENT_CHANGED = Changed,
        PLAYER_LEVEL_UP = Changed,
        UPDATE_MOUSEOVER_UNIT = function(f) Near(f, "mouseover") end,
        PLAYER_TARGET_CHANGED = function(f) Near(f, "target") end,
        NAME_PLATE_UNIT_ADDED = Near,
    },
    Enable = function(f)
        asked, waiting, wanted, mine, drawing, elsewhere = nil, nil, nil, nil, nil, 0
        f.telling, f.ask, f.answer, f.reading, f.inGroup, f.waits = nil, nil, nil, nil, nil, nil
        wipe(near); wipe(tries); wipe(last)
        for key, v in pairs(best) do if not v then best[key] = nil end end
        f:Hook(nil, "NotifyInspect", function()
            if mineNow then return end
            elsewhere, asked = GetTime(), nil           -- the player or another addon wants to know: the game answers one at a time
        end)
        if not hooked then
            hooked = true
            CF.Tips.On("Unit", OnUnit)
            CF.Comms.On(TOPIC, function(...) if f.active then Heard(f, ...) end end)
            if X.OnChange then X.OnChange(function() wipe(best) end) end
        end
        Changed(f)
        Roster(f)
    end,
    Changed = function(f, key)
        if key == "tellGroup" or key == "tellGuild" then TellSoon(f, key == "tellGroup") end
        if key == "group" or key == "nearby" then Soon(f, 0.5) end
        Draw()
    end,
    Disable = function()
        if win then win:Hide() end
        asked, waiting = nil, nil
        wipe(near)
        wipe(told)
    end,
})
