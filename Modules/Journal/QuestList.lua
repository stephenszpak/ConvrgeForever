-- Journal & Discovery: the window of /cf quests. Every quest by zone, how it stands for you, what comes before and
-- after it, who has it and where, and what you've done with the date.
--
--   J.OpenQuests(text or id)   opens it, on a search or on a quest; the page in the settings while it's off
--   J.ZoneCount(zone)          done, how many there are for your side, race and class (without repeatable ones and events)
--   J.Chain(id)                { { id, step }, ... } what leads to it, it, and what follows

local _, CF = ...
local J, W = CF.Journal, CF.W
local T = setmetatable({}, { __index = function(_, k) return CF.Map[k] end })      -- Map & Travel loads after us
local M = CF.modules.journal
local Plain, D = CF.Plain, CF.QuestData
local GREEN, GREY, RED, GOLD = W.GREEN, W.GREY, W.RED, "ffd100"

local win, feature, Draw
local zone, chosen, search          -- what's looked at
local function Say(msg) CF.Print(msg, M.title) end

---------------------------------------------------------------------------
-- Counting a zone, without taking every quest apart
---------------------------------------------------------------------------
local forMe = {}                    -- [id] = false, or what it's instead of ("" for nothing)
local function ForMe()
    if forMe.ready then return forMe end
    local side = (Plain((UnitFactionGroup("player"))) or ""):sub(1, 1)
    local class, race = select(2, UnitClass("player")), Plain((select(3, UnitRace("player")))) or 0
    local bits = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
    local function Has(mask, bit) return bit and math.floor(mask / bit) % 2 == 1 end
    for _, text in pairs(D.QUESTS) do
        for id, rest in text:gmatch("(%d+)~([^\n]*)") do
            rest = rest:match("^[^~]*~[^~]*~[^~]*~[^~]*~[^~]*~[^~]*~(.*)$") or ""
            rest = " " .. rest .. " "
            local mine = not (rest:find(side == "A" and " H " or " A ", 1, true) or rest:find(" e ", 1, true) or rest:find(" r ", 1, true))
            local c, m = rest:match(" c(%d+)"), rest:match(" m(%d+)")
            -- new ones whose side isn't known would leave a zone unfinished for ever
            if rest:find(" N ", 1, true) and not (rest:find(" A ", 1, true) or rest:find(" H ", 1, true)) then mine = false end
            if c and not Has(tonumber(c), bits[class]) or m and not (race > 0 and race < 9 and Has(tonumber(m), 2 ^ (race - 1))) then mine = false end
            forMe[tonumber(id)] = mine and (rest:match(" x([%d,]+)") or "")
        end
    end
    forMe.ready = true
    return forMe
end

function J.ZoneCount(key)
    local mine, done, all = ForMe(), 0, 0
    for _, id in ipairs(J.QuestsIn(key)) do
        local instead = mine[id]
        if instead then
            local counts, have = true, J.QuestDone(id)
            for other in instead:gmatch("%d+") do       -- one of several: they count as one
                other = tonumber(other)
                if mine[other] then
                    have = have or J.QuestDone(other)
                    if other < id then counts = false end
                end
            end
            if counts then all = all + 1; if have then done = done + 1 end end
        end
    end
    return done, all
end

---------------------------------------------------------------------------
-- Chains
---------------------------------------------------------------------------
function J.Chain(id)
    local steps, order = { [id] = 0 }, { id }
    local function Walk(from, way)
        local at = { from }
        for step = 1, 30 do
            local nextOnes = {}
            for _, n in ipairs(at) do
                local q = J.Quest(n)
                for _, other in ipairs(q and (way < 0 and q.before or q.after) or {}) do
                    if steps[other] == nil and J.QuestIsRow(other) and J.QuestState(other) ~= "never" then
                        steps[other] = step * way
                        order[#order + 1], nextOnes[#nextOnes + 1] = other, other
                    end
                end
            end
            if #nextOnes == 0 or #order > 60 then return end
            at = nextOnes
        end
    end
    Walk(id, -1)
    Walk(id, 1)
    table.sort(order, function(a, b) if steps[a] ~= steps[b] then return steps[a] < steps[b] end return a < b end)
    local out, first = {}, steps[order[1]]
    for i, n in ipairs(order) do out[i] = { id = n, step = steps[n] - first + 1 } end
    return out
end

---------------------------------------------------------------------------
-- The list of a zone, or what a search finds
---------------------------------------------------------------------------
local FILTERS = { { "all", "Everything" }, { "open", "Available" }, { "later", "Later" }, { "log", "In My Log" }, { "done", "Done" },
    { "repeatable", "Repeatable" }, { "dungeon", "Dungeons & Raids" }, { "group", "Group quests" } }

local STATES = {
    open = { "available", GREEN }, active = { "in your log", GOLD }, ready = { "ready to turn in", GOLD },
    done = { "done", GREY }, never = { "not for you", RED },
}
local function StateText(state, why)
    local s = STATES[state]
    return s and W.C(s[2], s[1]) or W.C(GREY, why and why:sub(1, 1):lower() .. why:sub(2) or "later")
end

local function Shown(q, state)
    local f = feature
    local what = f:Opt("filter")
    if what == "open" and state ~= "open" or what == "later" and state ~= "later" or what == "done" and state ~= "done"
        or what == "log" and state ~= "active" and state ~= "ready" or what == "repeatable" and not q.repeatable
        or what == "dungeon" and not (q.dungeon or q.raid) or what == "group" and not (q.group or q.dungeon or q.raid) then return false end
    if state == "done" and what ~= "done" and f:Opt("hideDone") then return false end
    if state == "never" and f:Opt("hideOthers") then return false end
    if f:Opt("hideGrey") and state ~= "active" and state ~= "ready" and state ~= "done" and J.IsGrey(q.level) then return false end
    return true
end

local function Find(text)
    text = strtrim(text):lower()
    local out, number = {}, tonumber(text)
    J.QuestIDs(function(id, name) if id == number or #text > 1 and name:lower():find(text, 1, true) then out[#out + 1] = id end end)
    return out
end

-- Quests that follow another in the list stand under it.
local function Order(ids)
    local rows, listed = {}, {}
    for _, id in ipairs(ids) do
        local q = J.Quest(id)
        local state, why = J.QuestState(id)
        if q and Shown(q, state) then listed[id] = { q = q, state = state, why = why } end
    end
    local tops = {}
    for id, e in pairs(listed) do
        local under
        for _, b in ipairs(e.q.before) do under = under or listed[b] and b ~= id end
        if not under then tops[#tops + 1] = id end
    end
    local function Sort(list)
        table.sort(list, function(a, b)
            local x, y = listed[a].q.level or 0, listed[b].q.level or 0
            if x ~= y then return x < y end
            return a < b
        end)
    end
    local used = {}
    local function Put(id, depth)
        if used[id] then return end
        used[id] = true
        local e = listed[id]
        e.id, e.depth = id, depth
        rows[#rows + 1] = e
        local under = {}
        for _, a in ipairs(e.q.after) do if listed[a] and not used[a] then under[#under + 1] = a end end
        Sort(under)
        for _, a in ipairs(under) do Put(a, depth + 1) end
    end
    Sort(tops)
    for _, id in ipairs(tops) do Put(id, 0) end
    for id in pairs(listed) do Put(id, 0) end       -- a circle of them has no top
    return rows
end

local function LevelText(q)
    if not q.level then return "" end
    local c = GetQuestDifficultyColor and GetQuestDifficultyColor(q.level)
    local text = q.level .. (q.raid and "r" or q.dungeon and "d" or q.group and "+" or "")
    return c and c.r and W.C(("%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255), text) or text
end

---------------------------------------------------------------------------
-- The way to somebody
---------------------------------------------------------------------------
local function Go(place, name)
    if not place or not place.map then return Say(("The location of %s isn't known yet."):format(name or "that")) end
    if not place.x then return Say(("%s is in %s."):format(name or "That", J.ZoneName(place.map))) end
    if T.Go(place.map, place.x, place.y, name) == false then Say("Can't set a waypoint on that map.") end
end
J.GoToPlace = Go

-- The nearest of the places of some creatures or objects.
local function Nearest(keys)
    local best, yards, name
    for _, key in ipairs(keys or {}) do
        local who = J.Who(key)
        for _, p in ipairs(who and who.places or {}) do
            local far = p.x and T.Yards(p.map, p.x, p.y)
            if not best or far and (not yards or far < yards) then best, yards, name = p, far or yards, who.name end
        end
    end
    return best, name
end

local function At(p)
    if not p or not p.map then return p and p.where and W.C(GREY, "  " .. p.where) or "" end
    if not p.x then return W.C(GREY, "  " .. J.ZoneName(p.map)) end
    return W.C(GREY, ("  %s %d, %d"):format(J.ZoneName(p.map), p.x * 100 + 0.5, p.y * 100 + 0.5))
end

---------------------------------------------------------------------------
-- One quest
---------------------------------------------------------------------------
local function Date(t) return date("%d %b %Y", t) end

local function DetailRows(id)
    local q, rows = J.Quest(id), {}
    if not q then return rows end
    local state, why = J.QuestState(id)
    local function Add(text, more)
        local row = more or {}
        row.cols = { text }
        rows[#rows + 1] = row
        return row
    end
    local function Head(text) Add(" "); Add(W.C(GOLD, text)) end
    Add(W.C(GOLD, q.name))
    Add(("%s%s"):format(q.level and "Level " .. q.level or "", q.need and q.need > 1 and ", requires level " .. q.need or "")
        .. (q.raid and ", raid" or q.dungeon and ", dungeon" or q.group and ", group" or "") .. (q.repeatable and ", repeatable" or ""))
    Add(StateText(state, why) .. (state == "never" and W.C(GREY, " (" .. why .. ")") or ""))
    local at = M.char.questDates and M.char.questDates[id]
    if type(at) == "number" then Add(W.C(GREY, "Turned in on " .. Date(at))) end
    for _, side in ipairs({ { "From", q.givers, q.giver }, { "To", q.enders, q.ender } }) do
        local list = #side[2] > 0 and side[2] or { side[3] }
        for i, p in ipairs(list) do
            local name = p.name or p.item and "an item" or "somebody"
            Add((i == 1 and side[1] .. ": " or "      ") .. name .. At(p), { itemID = p.item, onClick = function()
                if p.item then
                    local place, who = Nearest(J.Carriers(p.item))
                    if place then Go(place, who) else Say("Started by an item: " .. name .. ".") end
                else Go(p, name) end
            end })
        end
    end
    if #q.needs > 0 then
        Head("Objectives")
        for i, need in ipairs(q.needs) do
            local have, count, done = J.Progress(id, i)
            local name = need.name or need.kind == "item" and "Item " .. need.id or "See the quest log for objectives"
            local text = name .. (have and W.C(done and GREEN or GREY, ("  %d/%d"):format(have, count)) or need.count > 1 and "  x" .. need.count or "")
            Add(text, { itemID = need.kind == "item" and need.id or nil, onClick = function()
                local place, who = Nearest(need.from)
                Go(place, who or name)
            end })
            if need.kind == "item" then
                for _, key in ipairs(need.from or {}) do
                    local who = J.Who(key)
                    if who then Add(W.C(GREY, "    from ") .. who.name, { onClick = function() Go((Nearest({ key })), who.name) end }) end
                end
            end
        end
    end
    local party = J.PartyProgress and J.PartyProgress(id) or {}
    if #party > 0 then
        Head("Your group")
        for _, p in ipairs(party) do Add(p.name .. "  " .. p.text) end
    end
    local chain = J.Chain(id)
    if #chain > 1 then
        Head("Steps")
        for _, s in ipairs(chain) do
            local st = J.QuestState(s.id)
            Add(("%d. %s  %s"):format(s.step, J.QuestName(s.id), StateText(st)), { mark = s.id == id, onClick = function() chosen = s.id; Draw() end })
        end
    end
    if #q.rewards > 0 then
        Head("Rewards")
        for _, item in ipairs(q.rewards) do Add(W.ItemName(item), { itemID = item }) end
    end
    Add(" ")
    Add(W.C(GREY, q.learned and "Recorded while playing" or q.new and "New in WoW Forever; the rest is recorded as you play" or q.changed and "Updated in WoW Forever; other details are from Classic" or "NPCs, "
        .. "locations and steps are from Classic"))
    return rows
end

---------------------------------------------------------------------------
-- What you've done
---------------------------------------------------------------------------
local function HistoryRows(text)
    local rows, seen, unnamed = {}, {}, 0
    local dates = M.char.questDates or {}
    text = strtrim(text or ""):lower()
    local function Add(id)
        if seen[id] then return end
        seen[id] = true
        local row = J.QuestIsRow(id)
        local name = J.QuestName(id)
        if not row and name == "Quest " .. id then unnamed = unnamed + 1 return end
        if text ~= "" and not name:lower():find(text, 1, true) then return end
        local at = type(dates[id]) == "number" and dates[id] or 0
        rows[#rows + 1] = { at = at, id = id, cols = { at > 0 and Date(at) or "before", name, row and J.ZoneName(J.QuestZone(id)) or "" },
            onClick = row and function() chosen, win.tab = id, "quests"; zone = J.QuestZone(id); search = nil; win.search:SetText(""); Draw() end or nil }
    end
    for _, id in ipairs(C_QuestLog.GetAllCompletedQuestIDs and Plain(C_QuestLog.GetAllCompletedQuestIDs()) or {}) do Add(id) end
    for id in pairs(dates) do if type(id) == "number" then Add(id) end end
    table.sort(rows, function(a, b) if a.at ~= b.at then return a.at > b.at end return a.id > b.id end)
    return rows, unnamed
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local ZONES, QUESTS, DETAIL = { { 130, "LEFT", flex = true }, { 52, "RIGHT" } }, { { 30, "RIGHT" }, { 170, "LEFT", flex = true }, { 120, "LEFT" } }, { { 200, "LEFT", flex = true } }
local HISTORY = { { 90, "LEFT" }, { 260, "LEFT", flex = true }, { 200, "LEFT" } }
local TABS = { { "quests", "Quests" }, { "history", "Completed" } }

local function MyZone()
    local map = T.Where()
    if map and D.QUESTS[map] then return map end
    local _, _, _, _, _, _, _, instance = GetInstanceInfo()
    local key = instance and "i" .. tostring(Plain(instance))
    return key and D.QUESTS[key] and key or map and #J.QuestsIn(map) > 0 and map or nil
end

local function DrawZones()
    local here, rows, zones = MyZone(), {}, J.QuestZones()
    local function Add(key)
        local done, all = J.ZoneCount(key)
        rows[#rows + 1] = { cols = { J.ZoneName(key) .. (key == here and W.C(GREEN, "  here") or ""), all > 0 and W.C(done == all and GREEN or GREY, done .. "/" .. all) or "" },
            mark = not search and key == zone, onClick = function() zone, search = key, nil; win.search:SetText(""); win.quests.offset = 0; Draw() end }
    end
    if here then Add(here) end
    for _, key in ipairs(zones) do if key ~= here then Add(key) end end
    win.zones:SetData(rows)
end

local function DrawQuests()
    local rows = {}
    local ids = search and Find(search) or zone and J.QuestsIn(zone) or {}
    local found = #ids
    while #ids > 400 do table.remove(ids) end       -- only a search of a letter or two finds that many
    for _, e in ipairs(Order(ids)) do
        rows[#rows + 1] = { cols = { LevelText(e.q), ("   "):rep(math.min(e.depth, 6)) .. e.q.name, StateText(e.state, e.why) }, mark = e.id == chosen, id = e.id,
            r = e.state == "done" and 0.55 or nil, g = e.state == "done" and 0.55 or nil, b = e.state == "done" and 0.55 or nil,
            onClick = function() chosen = e.id; Draw() end }
    end
    win.quests:SetData(rows, search and "No matching quests" .. (found > 0 and "with these filters." or ".") or "No "
        .. "quests match these filters.")
    win.note:SetText(("%d shown%s. Classic quests that are still in WoW Forever and its new dungeon quests; others are added as you find them."):format(#rows, search and " of " .. found or ""))
end

function Draw()
    if not (win and win:IsShown()) then return end
    for _, t in ipairs(win.tabs) do t.bar:SetShown(t.key == win.tab); t.text:SetTextColor(1, 1, 1, t.key == win.tab and 1 or 0.6) end
    local quests = win.tab == "quests"
    for _, w in ipairs(win.questParts) do w:SetShown(quests) end
    win.history:SetShown(not quests); win.historyHead:SetShown(not quests)
    for _, w in ipairs(win.controls) do w.Refresh() end
    if quests then
        zone = zone or MyZone() or J.QuestZones()[1]
        DrawZones()
        DrawQuests()
        win.detail:SetData(chosen and DetailRows(chosen) or {}, "Select a quest.")
    else
        local rows, unnamed = HistoryRows(win.search:GetText())
        win.history:SetData(rows, "No quests completed yet.")
        win.note:SetText(("%d quests. Dates are recorded from when you enabled this module."):format(#rows)
            .. (unnamed > 0 and (" %d more have no name available."):format(unnamed) or ""))
    end
end

local soon
local function DrawSoon()
    if soon or not (win and win:IsShown()) then return end
    soon = true
    C_Timer.After(0.2, function() soon = nil; Draw() end)
end

local function Make()
    win = CF.Crafts.NewWindow("ConvrgeForeverQuestList", "Quests", 940, 580)
    win.tab, win.tabs = "quests", {}
    local prev
    for _, t in ipairs(TABS) do
        local b = W.Button(win, t[2], 120, 22, function() win.tab = t[1]; Draw() end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", 14, -36) end
        b.key, b.bar = t[1], W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        win.tabs[#win.tabs + 1], prev = b, b
    end
    win.search = W.EditBox(win, 240, "Search all quests", function(text)
        search = strtrim(text) ~= "" and text or nil
        DrawSoon()
    end)
    win.search:SetPoint("LEFT", prev, "RIGHT", 14, 0)
    local f = feature
    local function Check(key, label, x)
        local c = W.Check(win, label, function() return f:Opt(key) end, function(v) f:SetOpt(key, v) end)
        c:SetPoint("TOPLEFT", x, -64)
        return c
    end
    local filter = W.Pick(win, "Show", FILTERS, function() return f:Opt("filter") end, function(v) f:SetOpt("filter", v) end)
    filter:SetPoint("TOPLEFT", 14, -64)
    win.controls = { filter, Check("hideDone", "Hide completed", 240), Check("hideOthers", "Hide unavailable to me", 350), Check("hideGrey", "Hide "
        .. "low level", 540) }

    win.zones = W.List(win, ZONES, 20, 20)
    win.zones:SetPoint("TOPLEFT", 14, -94)
    win.zones:SetPoint("BOTTOMLEFT", 14, 34)
    win.zones:SetWidth(210)
    win.quests = W.List(win, QUESTS, 20, 20)
    win.quests:SetPoint("TOPLEFT", 234, -94)
    win.quests:SetPoint("BOTTOMRIGHT", -314, 34)
    win.detail = W.List(win, DETAIL, 18, 22)
    win.detail:SetPoint("TOPRIGHT", -14, -94)
    win.detail:SetPoint("BOTTOMRIGHT", -14, 34)
    win.detail:SetWidth(290)
    win.questParts = { win.zones, win.quests, win.detail, unpack(win.controls) }

    win.historyHead = W.ListHeader(win, HISTORY, { "Turned in", "Quest", "Zone" })
    win.historyHead:SetPoint("TOPLEFT", 14, -66)
    win.historyHead:SetPoint("TOPRIGHT", -14, -66)
    win.history = W.List(win, HISTORY, 20, 20)
    win.history:SetPoint("TOPLEFT", 14, -86)
    win.history:SetPoint("BOTTOMRIGHT", -14, 34)
    win.note = W.Text(win, 10, 0.6, 0.6, 0.6)
    win.note:SetPoint("BOTTOMLEFT", 14, 12)
    win.note:SetPoint("BOTTOMRIGHT", -14, 12)
    win.note:SetJustifyH("LEFT")
    win.note:SetWordWrap(false)
    win:SetScript("OnShow", function() Draw() end)
    W.ApplySkin()
end

function J.OpenQuests(what)
    if not feature.active then CF.Open("journal", "quests") return false end
    if not win then Make() end
    win.tab = "quests"
    local id = type(what) == "number" and what or nil
    if id then
        chosen, zone, search = id, J.QuestZone(id) or zone, nil
        win.search:SetText("")
    elseif what and strtrim(what) ~= "" then
        win.search:SetText(what)
        search = what
    elseif not win:IsShown() then
        zone = MyZone() or zone
    end
    if win:IsShown() then Draw() else win:Show() end
    return true
end
J.OnParty = DrawSoon       -- somebody's progress came in (QuestMarks.lua)
function J.QuestWindow() return win end      -- for tests

local function Toggle() if win and win:IsShown() then win:Hide() else J.OpenQuests() end end
J.Command("quests", function(rest)
    rest = strtrim(rest or "")
    if rest == "" then Toggle() else J.OpenQuests(rest) end
end, "/cf quests [name]")

local key = CreateFrame("Button", "ConvrgeForeverQuests", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", Toggle)
_G["BINDING_NAME_CLICK ConvrgeForeverQuests:LeftButton"] = "Open the quest list"

feature = CF:NewFeature("journal", {
    key = "questList", label = "Quest list", page = "quests", group = "Quests",
    tip = "Browse every quest by zone with requirements, chains, NPCs and waypoints. Opens with /cf quests.",
    options = {
        { label = "Open", kind = "button", width = 100, click = function() J.OpenQuests() end, when = function(f) return f.active end },
        { key = "filter", label = "Show", kind = "choice", choices = FILTERS, default = "all" },
        { key = "hideDone", label = "Hide completed quests", default = true },
        { key = "hideOthers", label = "Hide quests for other factions, classes and races", default = true },
        { key = "hideGrey", label = "Hide low-level quests", default = false, tip = "Quests that no longer give XP." },
    },
    Enable = function(f)
        if not f.listening then
            f.listening = true
            J.OnQuests(function() if f.active then DrawSoon() end end)
        end
    end,
    Changed = function() DrawSoon() end,
    Disable = function() if win then win:Hide() end end,
})
