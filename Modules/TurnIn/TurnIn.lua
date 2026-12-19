-- Turn-ins module: hands in repeatable item quests (scourgestones, Alterac
-- Valley supplies, coins, feathers...) when you talk to the NPC with the items
-- in your bags.
--
-- How a hand-in goes:
--   GOSSIP_SHOW / QUEST_GREETING  the NPC's list: pick the first switched-on
--                                 turn-in you have every item for
--   QUEST_PROGRESS                that quest's "items needed" page: Complete
--   QUEST_COMPLETE                the reward page: take the reward (one at most;
--                                 a choice of rewards or a gold cost waits for you)
-- Each talk hands in once; talk to the NPC again for the next one (opening an
-- NPC needs a click, which addons can't do).
--
-- NaowhForever's "Hand In Quests" (QoL > Questing & Group) also presses
-- Complete and takes the reward, so while it's on we leave those two steps to it
-- and only pick the right quest from the NPC's list (naowh `partial`).
--
-- Repeatables you hand in by hand are added to the list ("Learned"): a quest the
-- NPC marks repeatable, whose required items were read when it opened, and that
-- you then handed in yourself.

local _, CF = ...
local W = CF.W
local C, GREEN, YELLOW, GREY = W.C, W.GREEN, W.YELLOW, W.GREY
local D = CF.TURNIN

local M = CF:NewModule("turnin", {
    title = "Turn-ins",
    description = "Hands in repeatable item quests, like scourgestones and Alterac Valley turn-ins, when you talk to the NPC.",
    group = "world",
    naowh = { addon = "NaowhForever_QoL", feature = "Hand In Quests", where = "Quality of Life > Questing & Group",
        partial = true,
        on = function(get) return get("QoLSettings", "enabled") and get("QoLSettings", "questTurnIn") end },
    defaults = {
        enabled = true,
        announce = true,
        learn = true,
        skipKey = "SHIFT",     -- hold it to do everything by hand: "SHIFT" | "CTRL" | "ALT" | "NONE"
        onlyReady = false,     -- page: only list what you can hand in now
        on = {},               -- [name] = true/false: your choice, over the turn-in's default
        reqs = {},             -- [name] = { { itemID, count }, ... } as the game showed them
        learned = {},          -- [name] = { ids = { questID }, items = { { itemID, count, name } } }
        done = {},             -- [name] = hand-ins counted by us
    },
})

local db
local entries = {}       -- catalogue then learned, each { name, ids, group, items, faction, off, why, learned }
local byName, byID = {}, {}

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local function Index(e)
    entries[#entries + 1] = e
    byName[e.name] = e
    for _, alt in ipairs(e.alt or {}) do byName[alt] = e end
    for _, id in ipairs(e.ids or {}) do byID[id] = e end
end

local function Rebuild()
    wipe(entries); wipe(byName); wipe(byID)
    for _, e in ipairs(D.TURNINS) do Index(e) end
    for name, l in pairs(db.learned) do
        if not byName[name] then
            Index({ name = name, ids = l.ids or {}, items = l.items or {}, group = "Learned", learned = true })
        end
    end
end

local function Find(questID, title)
    if questID and byID[questID] then return byID[questID] end
    if type(title) == "string" then return byName[title] end
end

local function IsOn(e)
    local v = db.on[e.name]
    if v == nil then return not e.off end
    return v
end

local function Reqs(e)
    return db.reqs[e.name] or e.items
end

local function Count(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID) or 0 end
    return GetItemCount and GetItemCount(itemID) or 0
end

-- How many times you can hand it in with what's in your bags.
local function Times(e)
    local reqs = Reqs(e)
    if not reqs or #reqs == 0 then return 0 end
    local times
    for _, r in ipairs(reqs) do
        local n = math.floor(Count(r[1]) / math.max(1, r[2]))
        times = times and math.min(times, n) or n
    end
    return times or 0
end
M.Times = Times

-- True for a quest on our list: the Quality of Life module's quest automation
-- leaves those to us, switched on or off.
function M.Owns(questID, title)
    return Find(questID, title) ~= nil
end

local function MyFaction()
    return UnitFactionGroup("player")
end

---------------------------------------------------------------------------
-- Handing in
---------------------------------------------------------------------------
local KEYS = { SHIFT = IsShiftKeyDown, CTRL = IsControlKeyDown, ALT = IsAltKeyDown }

local function Skipped()
    local held = KEYS[db.skipKey]
    return held and held() and true or false
end

local function Active()
    return db.enabled and not Skipped()
end

local repeatable = {}    -- [questID] = true: the NPC's list marked it repeatable (this session)
local seenReqs = {}      -- [questID] = { name, items } read on its progress page, for learning
local ours, oursAt       -- the turn-in we picked or took the reward for, and when

local function Mine(name)
    ours, oursAt = name, GetTime()
    M.pickedAt = oursAt    -- the Quality of Life module's quest picking waits a moment after ours
end

-- The first switched-on turn-in you have the items for, from an NPC's list.
local function Pick(list)
    for _, e in ipairs(entries) do
        if IsOn(e) and Times(e) > 0 then
            for _, q in ipairs(list) do
                if Find(q.questID, q.title) == e then
                    Mine(e.name)
                    return q
                end
            end
        end
    end
end

local function OnGossip()
    local avail = C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests() or {}
    local act = C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests() or {}
    for _, q in ipairs(avail) do
        if q.questID and q.repeatable then repeatable[q.questID] = true end
    end
    if not Active() then return end
    local q = Pick(act)
    if q and q.questID then return C_GossipInfo.SelectActiveQuest(q.questID) end
    q = Pick(avail)
    if q and q.questID then return C_GossipInfo.SelectAvailableQuest(q.questID) end
end

-- The old-style quest list some NPCs show instead of gossip.
local function OnGreeting()
    local avail, act = {}, {}
    for i = 1, (GetNumAvailableQuests and GetNumAvailableQuests() or 0) do
        local _, _, isRepeatable, _, questID = GetAvailableQuestInfo(i)
        if questID and isRepeatable then repeatable[questID] = true end
        avail[#avail + 1] = { index = i, title = GetAvailableTitle(i), questID = questID }
    end
    for i = 1, (GetNumActiveQuests and GetNumActiveQuests() or 0) do
        local title = GetActiveTitle(i)
        act[#act + 1] = { index = i, title = title, questID = GetActiveQuestID and GetActiveQuestID(i) or nil }
    end
    if not Active() then return end
    local q = Pick(act)
    if q then return SelectActiveQuest(q.index) end
    q = Pick(avail)
    if q then return SelectAvailableQuest(q.index) end
end

-- The required items on the open progress page: { { itemID, count, name } }, or nil if unreadable.
local function ReadRequired()
    local out = {}
    for i = 1, (GetNumQuestItems() or 0) do
        local name, _, count, _, _, itemID = GetQuestItemInfo("required", i)
        if not (itemID and count) then return end
        out[#out + 1] = { itemID, count, name }
    end
    if #out > 0 then return out end
end

local function SameReqs(a, b)
    if not (a and b) or #a ~= #b then return false end
    for i = 1, #a do
        if a[i][1] ~= b[i][1] or a[i][2] ~= b[i][2] then return false end
    end
    return true
end

local function OnProgress()
    local questID, title = GetQuestID(), GetTitleText()
    local e = Find(questID, title)
    local reqs = ReadRequired()
    if e and reqs and not SameReqs(reqs, e.items) then
        db.reqs[e.name] = reqs       -- what the game asks for wins over our data
    elseif e and reqs then
        db.reqs[e.name] = nil
    end
    if not e and reqs and questID and repeatable[questID] and type(title) == "string" and title ~= "" then
        seenReqs[questID] = { name = title, items = reqs }
    end
    if not (e and IsOn(e) and Active()) or M.naowhActive then return end
    if IsQuestCompletable() then CompleteQuest() end
end

local function OnComplete()
    local e = Find(GetQuestID(), GetTitleText())
    if not (e and IsOn(e) and Active()) or M.naowhActive then return end
    if (GetQuestMoneyToGet() or 0) > 0 then return end
    local choices = GetNumQuestChoices() or 0
    if choices > 1 then
        CF.Print(e.name .. " has a choice of rewards: pick one yourself.", "Turn-ins")
        return
    end
    Mine(e.name)
    GetQuestReward(choices)
end

local function OnTurnedIn(questID)
    local isOurs = ours and GetTime() - oursAt < 30
    local e = byID[questID]
    if not e and isOurs then e = byName[ours] end
    if not e and db.learn and seenReqs[questID] then
        local s = seenReqs[questID]
        if not byName[s.name] then
            db.learned[s.name] = { ids = { questID }, items = s.items }
            Rebuild()
            e = byName[s.name]
            CF.Print(("added %s to your turn-ins. Next time it's handed in for you (/cf turnin to change that).")
                :format(s.name), "Turn-ins")
        end
    end
    seenReqs[questID] = nil
    if not e then return end
    local l = db.learned[e.name]
    if l and questID then
        local known
        for _, id in ipairs(l.ids) do if id == questID then known = true end end
        if not known then l.ids[#l.ids + 1] = questID; byID[questID] = e end
    end
    db.done[e.name] = (db.done[e.name] or 0) + 1
    if isOurs and ours == e.name and db.announce then
        -- The items leave your bags a moment later.
        C_Timer.After(0.5, function()
            local left = Times(e)
            CF.Print(("handed in %s%s"):format(e.name,
                left > 0 and C(GREEN, (" · %d more ready, talk to them again"):format(left)) or ""), "Turn-ins")
        end)
    end
    ours = nil
    C_Timer.After(0.6, CF.RefreshCurrent)
end

function M:OnLogin()
    db = self.db
    Rebuild()
    local f = CreateFrame("Frame")
    for _, ev in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_TURNED_IN" }) do
        f:RegisterEvent(ev)
    end
    f:SetScript("OnEvent", function(_, event, a)
        if event == "GOSSIP_SHOW" then OnGossip()
        elseif event == "QUEST_GREETING" then OnGreeting()
        elseif event == "QUEST_PROGRESS" then OnProgress()
        elseif event == "QUEST_COMPLETE" then OnComplete()
        elseif event == "QUEST_TURNED_IN" then OnTurnedIn(a)
        end
    end)
end

function M:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "on" or msg == "off" then
        db.enabled = (msg == "on")
        CF.Print("automatic hand-ins " .. msg, "Turn-ins")
    elseif msg == "help" then
        CF.Print("/cf turnin - open the page · /cf turnin on|off - hand in automatically or not", "Turn-ins")
    else
        CF.Open("turnin")
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local SKIP_KEYS = { { "SHIFT", "Shift" }, { "CTRL", "Ctrl" }, { "ALT", "Alt" }, { "NONE", "None" } }
local COLUMNS = { { 34, "LEFT" }, { 220, "LEFT", flex = true }, { 120, "LEFT" }, { 170, "LEFT" },
    { 52, "RIGHT" }, { 52, "RIGHT" } }

local function ItemLabel(r)
    return C_Item.GetItemNameByID(r[1]) or r[3] or ("item " .. r[1])
end

local function Needs(e)
    local parts = {}
    for _, r in ipairs(Reqs(e) or {}) do parts[#parts + 1] = r[2] .. " " .. ItemLabel(r) end
    return table.concat(parts, ", ")
end

local function RowTip(e)
    return function(tt)
        tt:SetText(e.name, 1, 1, 1)
        tt:AddLine(e.group .. (e.faction and (" · " .. e.faction) or ""), 0.6, 0.6, 0.6)
        for _, r in ipairs(Reqs(e) or {}) do
            local have = Count(r[1])
            local ok = have >= r[2]
            tt:AddDoubleLine(ItemLabel(r), have .. " / " .. r[2], 0.85, 0.85, 0.85,
                ok and 0.4 or 1, ok and 0.87 or 0.4, 0.4)
        end
        if e.why then tt:AddLine(e.why, 1, 0.8, 0.2, true) end
        if e.learned then tt:AddLine("Learned: you handed this one in yourself.", 0.6, 0.6, 0.6, true) end
        tt:AddLine("Click to switch it " .. (IsOn(e) and "off" or "on") .. ".", 0.55, 0.55, 0.55)
    end
end

local function BuildPage(p)
    local function changed() CF.RefreshCurrent() end
    W.Header(p, "Turn-ins"):SetPoint("TOPLEFT", 0, 0)
    p.checks = {
        W.Check(p, "Hand in automatically", function() return db.enabled end,
            function(v) db.enabled = v end,
            "When you talk to an NPC with a turn-in below switched on and its items in your bags, it's picked and handed in. Talk to them again for the next one.",
            changed),
        W.Check(p, "Chat message on each hand-in", function() return db.announce end,
            function(v) db.announce = v end, nil, changed),
        W.Check(p, "Add repeatables I hand in myself", function() return db.learn end,
            function(v) db.learn = v end,
            "A repeatable quest that's not listed is added (switched on) once you hand it in by hand.", changed),
        W.Check(p, "Only show what I can hand in now", function() return db.onlyReady end,
            function(v) db.onlyReady = v end, nil, changed),
    }
    p.checks[1]:SetPoint("TOPLEFT", 0, -24)
    p.checks[2]:SetPoint("TOPLEFT", 0, -48)
    p.checks[3]:SetPoint("TOPLEFT", 260, -24)
    p.checks[4]:SetPoint("TOPLEFT", 260, -48)
    p.skip = W.Choice(p, "Hold to skip", SKIP_KEYS, function() return db.skipKey end,
        function(v) db.skipKey = v end, changed)
    p.skip:SetPoint("TOPLEFT", 0, -74)
    W.Tooltip(p.skip, "Hold this key as you talk to the NPC to do it all by hand.")

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 102, nil, 10)

    p.head = W.ListHeader(p, COLUMNS, { "", "Turn-in", "Group", "Needs", "Ready", "Done" })
    p.head:SetPoint("TOPLEFT", 0, -136)
    p.head:SetPoint("TOPRIGHT", 0, -136)
    p.list = W.List(p, COLUMNS, 20, 12)
    p.list:SetPoint("TOPLEFT", 0, -156)
    p.list:SetPoint("BOTTOMRIGHT", 0, 0)
end

local function GroupRank(g)
    for i, name in ipairs(D.GROUPS) do if name == g then return i end end
    return #D.GROUPS + 1
end

local function RefreshPage(p)
    for _, c in ipairs(p.checks) do c.Refresh() end
    p.skip.Refresh()

    local note
    if M.naowhActive then
        note = "NaowhForever's Hand In Quests is on, so it presses Complete and takes the reward; this picks the right turn-in from the NPC."
        if CF.NaowhSetting("QoLSettings", "questAccept") and CF.NaowhSetting("QoLSettings", "questGossip") then
            note = note .. " Its Accept Quests with Pick Quests From NPCs can open the first quest on offer instead: "
                .. "turn one of them off in /nf if that happens."
        end
    else
        note = "A choice of rewards or a gold cost is left for you. Click a row to switch it on or off."
    end
    p.note:SetText(note)

    local faction = MyFaction()
    local order = {}
    for i, e in ipairs(entries) do order[e] = i end
    local list = {}
    for _, e in ipairs(entries) do
        if not (e.faction and faction and e.faction ~= faction) then list[#list + 1] = e end
    end
    table.sort(list, function(a, b)
        local ga, gb = GroupRank(a.group), GroupRank(b.group)
        if ga ~= gb then return ga < gb end
        return order[a] < order[b]
    end)

    local rows = {}
    for _, e in ipairs(list) do
        local times = Times(e)
        if not db.onlyReady or times > 0 then
            local on = IsOn(e)
            local done = db.done[e.name]
            rows[#rows + 1] = {
                cols = { on and C(GREEN, "on") or C(GREY, "off"), e.name, e.group, Needs(e),
                    times > 0 and C(on and GREEN or YELLOW, times .. "x") or C(GREY, "-"),
                    done and tostring(done) or C(GREY, "-") },
                r = on and 0.9 or 0.55, g = on and 0.9 or 0.55, b = on and 0.9 or 0.55,
                mark = on and times > 0,
                tip = RowTip(e),
                onClick = function()
                    db.on[e.name] = not on
                    if db.on[e.name] == not e.off then db.on[e.name] = nil end
                    CF.RefreshCurrent()
                end,
            }
        end
    end
    p.list:SetData(rows, db.onlyReady and "Nothing to hand in from your bags right now." or "No turn-ins.")
end

M.pages = {
    { key = "turnin", label = "Turn-ins", build = BuildPage, refresh = RefreshPage, live = true },
}
