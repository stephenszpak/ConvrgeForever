-- Journal & discovery: quests where you play. Pins for who gives and takes them and where to look, lines on
-- tooltips, a mark on the nameplates of what a quest wants, and your group's progress.
--
--   J.PartyProgress(id)       { { name, text, ready, have = { [line of the log] = { have, count } } }, ... }
--   J.UnitQuests(unit)        what's left of the first unfinished thing a quest of yours wants it for, and the quest;
--                             0 when only the game knows; nil when no quest does

local _, CF = ...
local J, W = CF.Journal, CF.W
local M = CF.modules.journal
local T = setmetatable({}, { __index = function(_, k) return CF.Map[k] end })      -- Map & travel loads after us
local Plain = CF.Plain
local OFFER, HAND = "Interface\\GossipFrame\\AvailableQuestIcon", "Interface\\GossipFrame\\ActiveQuestIcon"
local DOT = "Interface\\AddOns\\ConvrgeForever\\Media\\Dot"
local PAGE = "quests"

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Ask(t, name, ...)
    local fn = t and t[name]
    if type(fn) ~= "function" then return nil end
    return Plain((fn(...)))
end

---------------------------------------------------------------------------
-- Pins
---------------------------------------------------------------------------
-- What the game's own map shows by itself: quests of yours it has a place for, and the givers it's told of.
local function GameShows(map)
    local own, offers = {}, {}
    if GetCVarBool("questPOI") then
        for _, q in ipairs(Ask(C_QuestLog, "GetQuestsOnMap", map) or {}) do
            local id = Num(q.questID)
            if id and not Plain(q.isMapIndicatorQuest) then own[id] = true end
        end
    end
    for _, q in ipairs(Ask(C_QuestLine, "GetAvailableQuestLines", map) or {}) do
        local id = Num(q.questID)
        if id and not Plain(q.isHidden) then offers[id] = true end
    end
    for _, id in ipairs(Ask(C_QuestLine, "GetForceVisibleQuests", map) or {}) do if Num(id) then offers[id] = true end end
    return own, offers
end

-- People on this map with something to say: { { x, y, name, open = { ids }, ready = { ids } } }
local function PeopleOn(f, map, own, offers)
    local list, at = {}, {}
    local function Add(p, kind, id)
        if not p or p.map ~= map or not p.x then return end
        local key = p.key or ("%.3f:%.3f"):format(p.x, p.y)
        local row = at[key]
        if not row then
            row = { map = map, x = p.x, y = p.y, name = p.name, open = {}, ready = {} }
            at[key], list[#list + 1] = row, row
        end
        table.insert(row[kind], id)
    end
    if f:Opt("givers") then
        for _, id in ipairs(J.QuestsGivenOn(map)) do
            if not offers[id] and J.QuestState(id) == "open" then
                local q = J.Quest(id)
                if not (f:Opt("hideGrey") and J.IsGrey(q.level)) and not (q.repeatable and f:Opt("hideRepeat")) then
                    for _, p in ipairs(q.givers) do Add(p, "open", id) end
                end
            end
        end
    end
    if f:Opt("enders") then
        for id, e in pairs(J.Log()) do
            local q = e.ready and not own[id] and J.Quest(id)
            if q then for _, p in ipairs(q.enders) do Add(p, "ready", id) end end
        end
    end
    for _, row in ipairs(list) do table.sort(row.ready) end
    return list
end

-- Where to look for what your quests still want: { { p = place, name, id, i } }, close ones of one quest as one.
local function AreasOn(map, own)
    local out = {}
    for id, e in pairs(J.Log()) do
        local q = not e.ready and not own[id] and J.Quest(id)
        for i, need in ipairs(q and q.needs or {}) do
            local _, _, done = J.Progress(id, i)
            local mine = {}
            for _, key in ipairs(not done and need.from or {}) do
                local who = J.Who(key)
                for _, p in ipairs(who and who.places or {}) do
                    if p.map == map and p.x and #mine < 4 then
                        local near
                        for _, o in ipairs(mine) do near = near or (o.p.n - p.n) ^ 2 + (o.p.w - p.w) ^ 2 < 150 ^ 2 end
                        if not near then mine[#mine + 1] = { p = p, name = who.name, id = id, i = i } end
                    end
                end
            end
            for _, a in ipairs(mine) do out[#out + 1] = a end
        end
    end
    table.sort(out, function(a, b) if a.id ~= b.id then return a.id < b.id end if a.i ~= b.i then return a.i < b.i end return a.p.n > b.p.n end)
    return out
end

local function NeedText(id, i)
    local need = J.Quest(id).needs[i]
    local have, count = J.Progress(id, i)
    return (need.name or "Something to do") .. (have and ("  %d/%d"):format(have, count) or need.count > 1 and "  x" .. need.count or "")
end
local function PersonTip(row, tip)
    tip:AddLine(row.name or "Somebody", 1, 1, 1)
    for _, id in ipairs(row.ready) do tip:AddLine("Hand in: " .. J.QuestName(id), 1, 0.82, 0) end
    for n, id in ipairs(row.open) do
        if n > 12 then tip:AddLine(("and %d more"):format(#row.open - 12), 0.6, 0.6, 0.6) break end
        local q = J.Quest(id)
        tip:AddLine((q.level and "[" .. q.level .. (q.group and "+" or "") .. "] " or "") .. q.name, 1, 1, 0.6)
    end
    tip:AddLine("Click for a waypoint, right-click for the quest", 0.4, 0.8, 0.4)
end
local function AreaTip(a, tip)
    tip:AddLine(J.QuestName(a.id), 1, 0.82, 0)
    tip:AddLine(NeedText(a.id, a.i), 1, 1, 1)
    if a.name then tip:AddLine("Around here: " .. a.name .. " (from Classic)", 0.7, 0.7, 0.7) end
    tip:AddLine("Click for a waypoint, right-click for the quest", 0.4, 0.8, 0.4)
end
local function Press(map, x, y, name, id, button)
    if button == "RightButton" then if J.OpenQuests then J.OpenQuests(id) end return end
    if T.Go(map, x, y, name) == false then CF.Print("The game takes no waypoint on that map.", M.title) end
end
local function PersonPress(row, button) Press(row.map, row.x, row.y, row.name, row.ready[1] or row.open[1], button) end
local function AreaPress(a, button) Press(a.p.map, a.p.x, a.p.y, a.name, a.id, button) end

local layer, mini
local function DrawPins(l, map)
    local f = l.feature
    local size = f:Opt("size")
    local own, offers = GameShows(map)
    if f:Opt("areas") then
        local _, n0, w0 = T.ToWorld(map, 0, 0)
        local _, n1, w1 = T.ToWorld(map, 1, 1)
        for _, a in ipairs(AreasOn(map, own)) do
            if n0 and n1 then
                local r = math.max(60, a.p.r)
                local rx, ry = r / (w0 - w1), r / (n0 - n1)
                local t = l:Texture(a.p.x - rx, a.p.y - ry, rx * 2, ry * 2)
                t:SetTexture(DOT)
                t:SetVertexColor(0.35, 0.65, 1, 0.22)
            end
            local pin = l:Pin(a.p.x, a.p.y, math.max(8, size * 0.6))
            pin.icon:SetTexture(DOT)
            pin.icon:SetVertexColor(0.35, 0.65, 1)
            pin.data = a
            pin.OnTip = function(p, tip) AreaTip(p.data, tip) end
            pin.OnPress = function(p, button) AreaPress(p.data, button) end
        end
    end
    for _, row in ipairs(PeopleOn(f, map, own, offers)) do
        local pin = l:Pin(row.x, row.y, size)
        pin.icon:SetTexture(#row.ready > 0 and HAND or OFFER)
        pin.data = row
        pin.OnTip = function(p, tip) PersonTip(p.data, tip) end
        pin.OnPress = function(p, button) PersonPress(p.data, button) end
    end
end

local function Around(f)
    if not mini then return end
    local map, list = f:Opt("mini") and T.Where() or nil, {}
    if map then
        for _, row in ipairs(PeopleOn(f, map, {}, {})) do
            local c, n, w = T.ToWorld(map, row.x, row.y)
            if c then
                list[#list + 1] = { c, n, w, icon = #row.ready > 0 and HAND or OFFER, size = f:Opt("miniSize"), row = row,
                    tip = function(e, tip) PersonTip(e.row, tip) end, press = function(e, button) PersonPress(e.row, button) end }
            end
        end
        for _, a in ipairs(f:Opt("areas") and AreasOn(map, {}) or {}) do
            list[#list + 1] = { a.p.c, a.p.n, a.p.w, icon = DOT, color = { 0.35, 0.65, 1 }, size = f:Opt("miniSize") * 0.6, row = a,
                tip = function(e, tip) AreaTip(e.row, tip) end, press = function(e, button) AreaPress(e.row, button) end }
        end
    end
    mini:Set(list)
end
local function Redraw(f)
    if f.drawing then return end
    f.drawing = true
    f:After(0.3, function() f.drawing = nil; layer:Refresh(); Around(f) end)
end

CF:NewFeature("journal", {
    key = "questPins", label = "Quests on the map", page = PAGE, group = "Where you play",
    tip = "Pins on the world map for who has a quest you can take, who takes one you've finished, and where to look for what a quest still wants. "
        .. "What the game's own map already shows is left to it. Click a pin for a waypoint, right-click for the quest. Places are WoW Classic's until you've talked to somebody.",
    options = {
        { key = "givers", label = "Quests you can take", default = true },
        { key = "enders", label = "Quests to hand in", default = true },
        { key = "areas", label = "Where to look for what they want", default = true },
        { key = "hideGrey", label = "Not the low-level ones", default = true },
        { key = "hideRepeat", label = "Not the repeatable ones", default = true },
        { key = "size", label = "Size", kind = "stepper", min = 10, max = 32, step = 1, big = 4, default = 18 },
        { key = "mini", label = "On the minimap too, when you're near", default = false,
          tip = "The game marks people close to you by itself, so some would be there twice." },
        { key = "miniSize", label = "Size on the minimap", kind = "stepper", min = 8, max = 24, step = 1, big = 4, default = 14, when = function(f) return f:Opt("mini") end },
    },
    events = { ZONE_CHANGED_NEW_AREA = function(f) Around(f) end, ZONE_CHANGED = function(f) Around(f) end, ZONE_CHANGED_INDOORS = function(f) Around(f) end,
        PLAYER_ENTERING_WORLD = function(f) Redraw(f) end },
    Enable = function(f)
        f.drawing = nil
        if not layer then
            layer, mini = T.Layer(f, DrawPins, { at = "QUEST_OFFER" }), T.Mini(f)
            J.OnQuests(function() if f.active then Redraw(f) end end)
        end
        Redraw(f)
    end,
    Changed = function(f) Redraw(f) end,
    Disable = function() if layer then layer:Refresh(); mini:Clear() end end,
})

---------------------------------------------------------------------------
-- Your group's progress
---------------------------------------------------------------------------
-- "[?]<id>[r]:<have>/<count>,<have>/<count>;<id>..." in the order of the quest log's own lines; a "?" asks the
-- others for theirs. Only in a party: quests don't count in raids. Newer text replaces what's still waiting to go.
local TOPIC, MAX_QUESTS, MAX_LINES = "quest", 35, 10
local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2
local share
local peers = {}        -- [key of the name] = { name, quests = { [id] = { ready, have = { { have, count } } } } }

local function Tidy(name)
    if Ambiguate then name = Ambiguate(name, "none") end
    return (name:gsub("%-", " "):lower())
end
local function Members()
    local out = {}
    for i = 1, IsInGroup() and not IsInRaid() and 4 or 0 do
        local unit = "party" .. i
        local name = Plain(UnitExists(unit)) and CF.Crafts.FullName(unit)
        if name then out[#out + 1] = { name = name, key = Tidy(name), class = select(2, UnitClass(unit)) } end
    end
    return out
end
-- A name without its surname only counts when it fits one person.
local function MemberBySender(sender)
    sender = Tidy(sender)
    local found
    for _, m in ipairs(Members()) do
        if m.key == sender then return m end
        if m.key:match("^%S+") == sender:match("^%S+") and not (m.key:find(" ", 1, true) and sender:find(" ", 1, true)) then
            if found then return nil end
            found = m
        end
    end
    return found
end
local function Channel()
    if not IsInGroup() or IsInRaid() then return nil end
    return IsInGroup(INSTANCE) and "INSTANCE_CHAT" or "PARTY"
end

local function Mine()
    local ids, out = {}, {}
    for id in pairs(J.Log()) do ids[#ids + 1] = id end
    table.sort(ids)
    for n, id in ipairs(ids) do
        if n > MAX_QUESTS then break end
        local e, lines = J.Log()[id], {}
        for i, o in ipairs(e.objectives) do
            if i <= MAX_LINES then lines[i] = ("%d/%d"):format(math.min(o.have or (o.done and 1 or 0), 99999), math.min(o.count or 1, 99999)) end
        end
        out[#out + 1] = id .. (e.ready and "r" or "") .. ":" .. table.concat(lines, ",")
    end
    return table.concat(out, ";")
end

local function Parse(text)
    if type(text) ~= "string" or #text > 6000 then return nil end
    local ask, rest = text:match("^(%??)(.*)$")
    local quests, n = {}, 0
    for part in rest:gmatch("[^;]+") do
        local id, ready, lines = part:match("^(%d+)(r?):([%d/,]*)$")
        id = tonumber(id)
        n = n + 1
        if not id or id < 1 or id > 999999 or n > MAX_QUESTS then return nil end
        local q = { ready = ready == "r", have = {} }
        for have, count in lines:gmatch("(%d+)/(%d+)") do
            have, count = tonumber(have), tonumber(count)
            if #q.have >= MAX_LINES or have > 99999 or count < 1 or count > 99999 then return nil end
            q.have[#q.have + 1] = { math.min(have, count), count }
        end
        quests[id] = q
    end
    return quests, ask == "?"
end

local function Send(f)
    if f.sending then return end
    f.sending = true
    f:After(f.sentAt and math.max(0.5, 6 - (GetTime() - f.sentAt)) or 1 + math.random(), function()
        f.sending = nil
        local channel = Channel()
        local text = channel and Mine()
        if not channel or text == f.sent and not f.ask and not f.asked then return end
        if CF.Comms.Send(TOPIC, (f.ask and "?" or "") .. text, channel) then f.sent, f.sentAt, f.ask, f.asked = text, GetTime(), nil, nil end
    end)
end
local function Heard(text, sender, channel)
    local f = share
    if not f.active or channel ~= "PARTY" and channel ~= "INSTANCE_CHAT" or not Channel() then return end
    local quests, ask = Parse(text)
    local m = quests and MemberBySender(sender)
    if not m then return end
    peers[m.key] = { name = m.name, quests = quests }
    if ask then f.asked = true; Send(f) end
    if J.OnParty then J.OnParty() end
end

local function CheckGroup(f)
    local here, members = {}, Members()
    for _, m in ipairs(members) do here[m.key] = true end
    for key in pairs(peers) do if not here[key] then peers[key] = nil end end
    local new = #members > (f.count or 0)
    f.count = #members
    if #members == 0 then f.sent = nil elseif new then f.ask, f.sent = true, nil; Send(f) end
end

function J.PartyProgress(id)
    local out = {}
    if not share.active then return out end
    for _, m in ipairs(Members()) do
        local q = peers[m.key] and peers[m.key].quests[id]
        if q then
            local parts = {}
            for i, h in ipairs(q.have) do parts[i] = h[1] .. "/" .. h[2] end
            local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[m.class]
            out[#out + 1] = { name = c and c.colorStr and "|c" .. c.colorStr .. m.name .. "|r" or m.name, ready = q.ready, have = q.have,
                text = q.ready and W.C(W.GREEN, "ready to hand in") or #parts > 0 and table.concat(parts, ", ") or "on it" }
        end
    end
    return out
end

share = CF:NewFeature("journal", {
    key = "shareProgress", label = "Share quest progress with your group", page = PAGE, group = "Where you play",
    tip = "Tells the others in your party how far you are with your quests, and shows theirs in the quest list and on tooltips. They need ConvrgeForever with this on too. Not in raids.",
    events = { GROUP_ROSTER_UPDATE = CheckGroup, PLAYER_ENTERING_WORLD = CheckGroup },
    Enable = function(f)
        f.sending, f.sent, f.sentAt, f.count = nil, nil, nil, nil
        if not f.ready then
            f.ready = true
            CF.Comms.On(TOPIC, Heard)
            J.OnQuests(function() if f.active and Channel() then Send(f) end end)
        end
        CheckGroup(f)
    end,
    Disable = function() wipe(peers) end,
})

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------
-- Quests the game's own lines on this tooltip are about, and whether it names your group itself.
local function Told(data)
    local types, ids, names, group = Enum.TooltipDataLineType, {}, {}, false
    for _, line in ipairs(Plain(data.lines) or {}) do
        local kind, text = Plain(line.type), Text(line.leftText)
        if kind and kind == types.QuestTitle then
            local id = Num(line.id)
            if id then ids[id] = true end
            if text then names[text:lower()] = true end
        elseif kind and kind == types.QuestPlayer then group = true
        elseif text then names[text:lower()] = true end
    end
    return function(id) return ids[id] or names[J.QuestName(id):lower()] end, group
end

local function PartyLines(tt, id, i)
    local n = i and J.ObjectiveAt(id, i)
    for _, p in ipairs(J.PartyProgress(id)) do
        local h = n and p.have[n]
        tt:AddLine("   " .. p.name .. "  " .. (p.ready and p.text or h and h[1] .. "/" .. h[2] or p.text), 0.8, 0.8, 0.8)
    end
end

-- The things quests of yours still want, for which Fits(need) is true.
local function Wanted(f, tt, ids, told, group, Fits)
    for _, id in ipairs(ids) do
        local e = J.Log()[id]
        if e and not e.ready then
            for i, need in ipairs(J.Quest(id).needs) do
                local have, count, done = J.Progress(id, i)
                if Fits(need) and not done then
                    local said = told(id)
                    if not said then
                        tt:AddLine(J.QuestName(id), 1, 0.82, 0)
                        tt:AddLine(" - " .. (need.name or "Wanted") .. (have and (": %d/%d"):format(have, count) or ""), 1, 1, 1)
                    end
                    if f:Opt("group") and not group and share.active then PartyLines(tt, id, i) end
                end
            end
        end
    end
end

local function UnitTip(f, tt, data)
    local npc = CF.Tips.NpcID(data.guid)
    if not npc then return end
    local told, group = Told(data)
    local all, key = J.QuestsFor(npc), tostring(npc)
    Wanted(f, tt, all.wanted, told, group, function(need)
        for _, k in ipairs(need.from or {}) do if k == key then return true end end
    end)
    if not f:Opt("people") then return end
    for _, id in ipairs(all.takes) do
        local e = J.Log()[id]
        if e and e.ready and not told(id) then tt:AddLine("Takes: " .. J.QuestName(id), 1, 0.82, 0) end
    end
    local n = 0
    for _, id in ipairs(all.gives) do
        if not told(id) and J.QuestState(id) == "open" then
            n = n + 1
            local q = J.Quest(id)
            if n <= 5 then tt:AddLine(("Gives: %s%s"):format(q.name, q.level and " (" .. q.level .. ")" or ""), 1, 1, 0.6) end
        end
    end
    if n > 5 then tt:AddLine(("and %d more"):format(n - 5), 0.6, 0.6, 0.6) end
end

local function ItemTip(f, tt, data)
    local item = Num(data.id)
    local ids = item and J.QuestsForItem(item) or {}
    if #ids == 0 then return end
    local told, group = Told(data)
    Wanted(f, tt, ids, told, group, function(need) return need.kind == "item" and need.id == item end)
    if not f:Opt("ahead") then return end
    local n = 0
    for _, id in ipairs(ids) do
        local q, state = J.Quest(id), J.QuestState(id)
        if (state == "open" or state == "later") and not q.event and not told(id) and n < 3 then
            n = n + 1
            local count = 1
            for _, need in ipairs(q.needs) do if need.kind == "item" and need.id == item then count = need.count end end
            tt:AddLine(("Wanted for %s%s%s"):format(q.name, q.level and " (" .. q.level .. ")" or "", count > 1 and ": " .. count or ""), 0.7, 0.7, 0.5)
        end
    end
end

CF:NewFeature("journal", {
    key = "questTooltips", label = "Quests on tooltips", page = PAGE, group = "Where you play",
    tip = "Says on creatures and items which of your quests want them and how far you are, on people which quests they have for you, and on items which later quest will ask for them. "
        .. "What the game writes there itself isn't repeated.",
    options = {
        { key = "people", label = "What people give and take", default = true },
        { key = "ahead", label = "Items a later quest wants", default = true },
        { key = "group", label = "Your group's progress", default = true, tip = "Needs \"Share quest progress with your group\", for you and for them." },
    },
    Enable = function(f)
        if f.ready then return end
        f.ready = true
        CF.Tips.On("Unit", function(tt, data) if f.active then UnitTip(f, tt, data) end end)
        CF.Tips.On("Item", function(tt, data) if f.active then ItemTip(f, tt, data) end end)
    end,
})

---------------------------------------------------------------------------
-- Nameplates
---------------------------------------------------------------------------
-- What the game's own tooltip of the unit says is left, for quests we have no list for.
local function FromTooltip(unit)
    local data = Ask(C_TooltipInfo, "GetUnit", unit)
    local types, id, any = Enum.TooltipDataLineType, nil, nil
    for _, line in ipairs(data and Plain(data.lines) or {}) do
        local kind = Plain(line.type)
        if kind and kind == types.QuestTitle then
            id = Num(line.id)
        elseif kind and kind == types.QuestObjective and (not id or J.Log()[id]) then
            local text = Text(line.leftText)
            local have, count = (text or ""):match("(%d+)%s*/%s*(%d+)")
            if Plain(line.completed) ~= true and not (have and tonumber(have) >= tonumber(count)) then
                any = true
                if have then return tonumber(count) - tonumber(have), id end
            end
        end
    end
    if any then return 0, id end
end

function J.UnitQuests(unit)
    local ok, guid = pcall(UnitGUID, unit)
    local npc = ok and CF.Tips.NpcID(guid)
    if npc then
        local key = tostring(npc)
        for _, id in ipairs(J.QuestsFor(npc).wanted) do
            local e = J.Log()[id]
            for i, need in ipairs(e and not e.ready and J.Quest(id).needs or {}) do
                for _, k in ipairs(need.from or {}) do
                    local have, count, done = J.Progress(id, i)
                    if k == key and not done and have then return count - have, id end
                end
            end
        end
    end
    if Ask(C_QuestLog, "UnitIsRelatedToActiveQuest", unit) then return FromTooltip(unit) end
end

local marks, shown = {}, {}         -- [nameplate frame] = our mark; [unit] = its nameplate
local SIDE = { right = { "LEFT", "RIGHT", 2, 0 }, left = { "RIGHT", "LEFT", -2, 0 }, top = { "BOTTOM", "TOP", 0, 2 } }

local function Mark(f, unit)
    local plate = shown[unit]
    if not plate then return end
    local left = J.UnitQuests(unit)
    local m = marks[plate]
    if not left then if m then m:Hide() end return end
    if not m then
        m = CreateFrame("Frame", nil, plate)
        m:EnableMouse(false)
        m.icon = m:CreateTexture(nil, "OVERLAY")
        m.icon:SetAllPoints()
        m.icon:SetTexture(OFFER)
        m.count = m:CreateFontString(nil, "OVERLAY")
        marks[plate] = m
    end
    local size, at = f:Opt("size"), SIDE[f:Opt("side")] or SIDE.right
    m:SetSize(size, size)
    m:ClearAllPoints()
    m:SetPoint(at[1], plate, at[2], at[3], at[4])
    CF.Display.SetFont(m.count, CF.Display.Look(), math.max(8, math.floor(size * 0.7)), "OUTLINE")
    m.count:ClearAllPoints()
    m.count:SetPoint("LEFT", m, "RIGHT", 0, 0)
    m.count:SetText(f:Opt("count") and left > 0 and tostring(left) or "")
    m:Show()
end
local function Added(f, unit)
    unit = Text(unit)
    local plate = unit and Ask(C_NamePlate, "GetNamePlateForUnit", unit)      -- nil for the ones addons may not touch
    if not plate or plate.IsForbidden and plate:IsForbidden() then return end
    shown[unit] = plate
    Mark(f, unit)
end
local function Removed(_, unit)
    unit = Text(unit)
    local m = unit and marks[shown[unit]]
    if m then m:Hide() end
    if unit then shown[unit] = nil end
end

CF:NewFeature("journal", {
    key = "questNameplates", label = "Quest mark on nameplates", page = PAGE, group = "Where you play",
    tip = "A mark on the nameplate of what one of your quests still wants, with how many are left.",
    options = {
        { key = "count", label = "How many are left", default = true },
        { key = "side", label = "Where", kind = "choice", choices = { { "left", "Left" }, { "right", "Right" }, { "top", "Above" } }, default = "right" },
        { key = "size", label = "Size", kind = "stepper", min = 8, max = 40, step = 1, big = 4, default = 18 },
    },
    events = { NAME_PLATE_UNIT_ADDED = Added, NAME_PLATE_UNIT_REMOVED = Removed },
    Enable = function(f)
        if not f.ready then
            f.ready = true
            J.OnQuests(function() if f.active then for unit in pairs(shown) do Mark(f, unit) end end end)
        end
        for i = 1, 40 do Added(f, "nameplate" .. i) end
    end,
    Changed = function(f) for unit in pairs(shown) do Mark(f, unit) end end,
    Disable = function()
        for _, m in pairs(marks) do m:Hide() end
        wipe(shown)
    end,
})
