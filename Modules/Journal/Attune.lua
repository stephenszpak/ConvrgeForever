-- Journal & Discovery: keys and the ways into dungeons and raids, step by step.
--
--   J.Chains()               the ones for your side: { key, name, steps, item, note, ... }
--   J.ChainState(chain)      { done, at = the step you're on, n = steps done, steps = { { done, state, text }, ... } }
--   J.ChainStep(chain, i)    its name, what to do, and where: { map, x, y } or { place = instance map }
--   J.OpenChains(key)        the window, at one of them
--   J.AddChain(chain, feature)   Collections.lua adds the sleeping bag's
--
-- A step is one of
--   { quest = id, also = { ids that count too }, hint, from = { map, x, y }, at = { map, x, y }, place = instance map }
--   { item = id, count, hint, place }
--   { faction = id, name, standing (4 neutral to 8 exalted), hint, at }
-- free = true: having it doesn't say the steps before it are behind you (they can be done in any order).
-- Everything else that's further on does: shards are gone once they're a gem. gather = true: a quest that asks for the
-- steps before it, so only having done it says so, not having it in the log.
--
-- Each quest and item here is in WoW Forever under that ID (tools/journal_extras.py checks the quests). The order, and
-- what drops where, is Classic's, or for what's new WoW Forever's as public guides told it in December 2026. Names and
-- people come from J.Quest.
-- Saved for all characters: db.attune[charKey] = { name, class, side, seen, at = { [chain key] = "done" or "3/16" } }.

local _, CF = ...
local J, T, W, D = CF.Journal, CF.Map, CF.W, CF.Display
local M = CF.modules.journal
local Plain, Number, DATA = CF.Plain, T.Number, CF.JOURNAL_EXTRAS
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW

local BRD, SPIRE, STANDINGS = 230, 229, { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
local LAKE = { 1452, 0.529, 0.404 }         -- the Watchers' ruin on Lake Kel'Theril

local function Q(id, hint, more)
    local s = more or {}
    s.quest, s.hint = id, hint
    return s
end
local function I(id, hint, more)
    local s = more or {}
    s.item, s.hint = id, hint
    return s
end

local CHAINS = {
    { key = "onyxia", name = "Onyxia's Lair", side = "A", item = 16309, raid = 249,
      steps = {
          Q(4182), Q(4183), Q(4184), Q(4185), Q(4186), Q(4223), Q(4224), Q(4241, "He's in the Detention Block of Blackrock "
              .. "Depths.", { place = BRD }), Q(4242),
          Q(4264, "Drops from any mob in Blackrock Depths. Take it to Windsor.", { place = BRD }),
          Q(4282, "Drops from General Angerforge and Golem Lord Argelmach.", { place = BRD }),
          Q(4322, "Escort through Blackrock Depths: get your whole group ready first.", { place = BRD }),
          Q(6402), Q(6403), Q(6501), Q(6502, "Drops from General Drakkisath in Upper Blackrock Spire.", { place = SPIRE }),
      } },
    { key = "onyxia", name = "Onyxia's Lair", side = "H", item = 16309, raid = 249,
      steps = {
          Q(4903, "Omokk, Voone and Wyrmthalak in Lower Blackrock Spire, plus the documents near one of them.", { place = SPIRE }), Q(4941),
          Q(4974, "Kill Warchief Rend Blackhand in Upper Blackrock Spire.", { place = SPIRE }), Q(6566), Q(6567, "He wanders the "
              .. "roads between Desolace and Feralas."), Q(6568),
          Q(6569, "Collect 20 eyes from dragonkin in Upper Blackrock Spire.", { place = SPIRE }), Q(6570, "Equip the amulet "
              .. "before you talk to him."),
          Q(6582, "Scryer, in Mazthoril, Winterspring.", { free = true, at = { 1452, 0.532, 0.556 } }), Q(6583, "Somnus, Swamp of Sorrows.", { free = true, at = { 1435, 0.806, 0.604 } }),
          Q(6584, "Chronalis, at the Caverns of Time.", { free = true, at = { 1446, 0.645, 0.504 } }), Q(6585, "Axtroz, at Grim Batol.", { at = { 1437, 0.83, 0.486 } }), Q(6601),
          Q(6602, "Drops from General Drakkisath in Upper Blackrock Spire.", { place = SPIRE }),
      } },
    { key = "deeps", name = "The Barrow Deeps: Last Three Bosses", item = 277136, raid = 3052, new = true,
      note = "Anyone can enter. One brooch per group opens the door to the last three bosses.",
      steps = {
          I(277172, "Chillhowl", { free = true, place = 3052 }), I(277179, "Amethrax", { free = true, place = 3052 }), I(277175, "Elder Tangleclaw", { free = true, place = 3052 }),
          I(277174, "Khalith the Dreadspinner", { free = true, place = 3052 }), I(277178, "Well of Sorrow", { free = true, place = 3052 }),
          I(277154, "Combine the five shards. Each boss drops one, so one player should loot them all."),
          Q(96265, "Started by the gem. Thera Duskwhisper is next to the quartermaster.", { at = LAKE }),
          { faction = 2819, name = "The Watchers", standing = 6, hint = "Earned from all kills in the raid; trash stops at "
              .. "Friendly.", free = true, place = 3052 },
          I(277153, "Sold by the Watchers' quartermaster at Honored.", { free = true, at = LAKE }), I(12360, "Alchemy", { free = true, count = 2 }),
          I(16203, "Enchanting", { free = true }), Q(96266, "Thera Duskwhisper again.", { at = LAKE, gather = true }),
      } },
    { key = "hyjal", name = "Hyjal Summit", raid = 2981, new = true, steps = {}, note = "No known attunement or key. The "
        .. "raid is at the top of Mount Hyjal." },
    { key = "spire", name = "Upper Blackrock Spire", item = 12344, note = "Only one per group needed.",
      steps = {
          I(12219, "Any mob in Lower Blackrock Spire", { free = true, place = SPIRE }), I(12336, "Highlord Omokk", { free = true, place = SPIRE }),
          I(12335, "War Master Voone", { free = true, place = SPIRE }), I(12337, "Overlord Wyrmthalak", { free = true, place = SPIRE }),
          Q(4742, "Talk to the Scarshield Infiltrator in the upper orc area of Lower Blackrock Spire.", { place = SPIRE, gather = true }),
          Q(4743, "Place the seal by Emberstrife, bring him to 10% health, mind control him with the orb and breathe on it.", { at = { 1445, 0.566, 0.876 } }),
      } },
    { key = "scholomance", name = "Scholomance", side = "A", item = 13704,
      steps = { Q(5092), Q(5097), Q(5533), Q(5537), Q(5538), Q(5801, "Fire Plume Ridge, Un'Goro Crater."), Q(5803, "Araj "
          .. "the Summoner, in Andorhal."), Q(5505) } },
    { key = "scholomance", name = "Scholomance", side = "H", item = 13704,
      steps = { Q(5096), Q(5098), Q(838), Q(964), Q(5514), Q(5802, "Fire Plume Ridge, Un'Goro Crater."), Q(5804, "Araj the "
          .. "Summoner, in Andorhal."), Q(5511) } },
    { key = "depths", name = "Blackrock Depths: Shadowforge Doors", item = 11000,
      steps = { Q(3801, "Franclorn only talks to you while you're dead."), Q(3802, "Drops from Fineous Darkvire. Bring "
          .. "the hammer to the statue inside.", { place = BRD }) } },
    { key = "diremaul", name = "Dire Maul: West and North", item = 18249, steps = { I(18249, "Chase down Pusillin in Dire "
        .. "Maul East.", { place = 429 }) } },
    { key = "maraudon", name = "Maraudon: Portal to the Center", item = 17191,
      steps = { Q(7044, "Dropped by Noxxion and Lord Vyletongue, one half each.", { place = 349 }), Q(7046, "Help Celebras, then talk to him.", { place = 349 }) } },
    { key = "monastery", name = "Scarlet Monastery: Armory and Cathedral", item = 7146, steps = { I(7146, "In the "
        .. "strongbox next to Arcanist Doan, in the Library.", { place = 189 }) } },
    { key = "gnomeregan", name = "Gnomeregan: Workshop Door", item = 6893, steps = { I(6893, "Electrocutioner 6000", { place = 90 }) } },
    { key = "core", name = "Molten Core: Lothos' Shortcut", raid = 409, steps = { Q(7848, "The fragment is in Blackrock Depths, "
        .. "next to the Molten Core entrance.", { also = { 7487 }, place = BRD }) } },
    { key = "wing", name = "Blackwing Lair: Orb Shortcut", raid = 469,
      steps = { Q(7761, "The letter drops from the Scarshield Quartermaster outside Blackrock Spire. The orb is behind "
          .. "General Drakkisath.", { place = SPIRE }) } },
    { key = "naxxramas", name = "Naxxramas", raid = 533,
      steps = { { faction = 529, name = "Argent Dawn", standing = 6, hint = "Higher reputation lowers the cost. It's free "
          .. "at Exalted." }, Q(9121, "One "
          .. "of three, based on your reputation.", { also = { 9122, 9123 } }) } },
}

local extra, active = {}, {}        -- chains of other files, and which feature shows them
function J.AddChain(chain, feature) extra[#extra + 1] = chain; active[chain] = feature end

function J.Chains()
    local side, out = (Plain(UnitFactionGroup("player")) or ""):sub(1, 1), {}
    for _, list in ipairs({ CHAINS, extra }) do
        for _, c in ipairs(list) do if (not c.side or c.side == side) and not (J.LEFT_OUT and J.LEFT_OUT[c.raid]) then out[#out + 1] = c end end
    end
    return out
end
local function Find(key) for _, c in ipairs(J.Chains()) do if c.key == key then return c end end end

---------------------------------------------------------------------------
-- How far along
---------------------------------------------------------------------------
local function Have(item) return Number(C_Item.GetItemCount(item, true)) or 0 end
local function Finished(id) return Plain(C_QuestLog.IsQuestFlaggedCompleted(id)) == true end
local function QuestState(id)
    if Finished(id) then return "done" end
    if J.QuestState then
        local state, why = J.QuestState(id)
        return state == "done" and "open" or state, why
    end
    return "open"
end
local function Standing(id)
    local d = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
    return d and Number(d.reaction)
end

local WORDS = { active = "in progress", ready = "ready to turn in", open = "available" }
local function StepState(s)
    if s.quest then
        for _, id in ipairs(s.also or {}) do if Finished(id) then return true, "done" end end
        local state, why = QuestState(s.quest)
        for _, id in ipairs(s.also or {}) do
            local other = QuestState(id)
            if other == "active" or other == "ready" then state, why = other, nil end
        end
        return state == "done", state, WORDS[state] or why
    elseif s.item then
        local n, need = Have(s.item), s.count or 1
        return n >= need, n >= need and "done" or "open", need > 1 and n .. " of " .. need or n >= need and "obtained" or "needed"
    end
    local now = Standing(s.faction)
    return now ~= nil and now >= s.standing, "open", ("%s of %s"):format(now and STANDINGS[now] or "Not met", STANDINGS[s.standing])
end

function J.ChainState(chain)
    local out, behind = { n = 0, steps = {} }, 0
    local owned = chain.item and Have(chain.item) > 0
    for i, s in ipairs(chain.steps) do
        local done, state, text = StepState(s)
        out.steps[i] = { done = done or owned or false, state = state, text = text }
        if not s.free and (done or not s.gather and (state == "active" or state == "ready")) then behind = i end
    end
    for i, s in ipairs(out.steps) do
        if i < behind then s.done = true end
        if s.done then out.n = out.n + 1 elseif not out.at then out.at = i end
        if s.done then s.text = nil end
    end
    out.done = #chain.steps > 0 and (owned or not out.at) or false
    if out.done then out.at = nil end
    return out
end

local function StepName(s)
    if s.quest then
        local q = J.Quest and J.Quest(s.quest)
        return DATA.NAMES[s.quest] or q and q.name or Plain(C_QuestLog.GetTitleForQuestID(s.quest)) or "Quest " .. s.quest
    elseif s.item then
        return (s.count and s.count .. " x " or "") .. (Plain(C_Item.GetItemNameByID(s.item)) or "Item " .. s.item)
    end
    return ("%s with %s"):format(STANDINGS[s.standing], s.name)
end

function J.ChainStep(chain, i, state)
    local s = chain.steps[i]
    state = state or J.ChainState(chain).steps[i]
    local q = s.quest and J.Quest and J.Quest(s.quest)
    local taken = state.state == "active" or state.state == "ready"
    local who = q and (state.state == "ready" and q.ender or not taken and q.giver) or nil
    local where
    if s.quest and not taken then where = s.from or who and who.map and who.x and { who.map, who.x, who.y } or s.place and { place = s.place } or s.at
    elseif state.state == "ready" and who and who.map and who.x then where = { who.map, who.x, who.y }
    else where = s.at or s.place and { place = s.place } or q and q.ender and q.ender.map and q.ender.x and { q.ender.map, q.ender.x, q.ender.y } end
    local text = s.hint
    if who and who.name then text = (taken and "To " or "From ") .. who.name .. (s.hint and ".  " .. s.hint or "") end
    return StepName(s), text, where
end

local function Instance(map)
    local list = J.InstancesAt and J.InstancesAt(map)
    return list and list[1]
end
local function PlaceName(where)
    if not where then return nil end
    if where.place then local i = Instance(where.place); return i and (i.name:gsub(" %- .*", "")) end
    return ("%s %.0f, %.0f"):format(T.MapName(where[1]) or "?", where[2] * 100, where[3] * 100)
end

local function Say(text) CF.Print(text, "Attunements") end
local function Go(where, name)
    if not where then return Say("that location isn't known yet.") end
    if where.place then
        local i = Instance(where.place)
        if i and J.GoToInstance then return J.GoToInstance(i) end
        return Say("that entrance isn't known yet.")
    end
    if T.Go(where[1], where[2], where[3], name) == false then Say("can't set a waypoint there.") end
end

---------------------------------------------------------------------------
-- Every character's
---------------------------------------------------------------------------
local function Key()
    local name = CF.PlayerName()
    return name and CF.KeyName(name) .. "-" .. (CF.Ruleset() or "")
end
local function Record()
    local key = Key()
    if not key then return end
    M.db.attune = M.db.attune or {}
    local at = {}
    for _, c in ipairs(J.Chains()) do
        if #c.steps > 0 then
            local s = J.ChainState(c)
            if s.done then at[c.key] = "done" elseif s.n > 0 then at[c.key] = s.n .. "/" .. #c.steps end
        end
    end
    M.db.attune[key] = { name = CF.PlayerName(), class = select(2, UnitClass("player")), side = Plain(UnitFactionGroup("player")), seen = GetServerTime(), at = at }
end
local function Others(chain)
    local out, me = {}, Key()
    for key, s in pairs(M.db and M.db.attune or {}) do
        if key ~= me and s.at and s.at[chain.key] then out[#out + 1] = { name = s.name or key, class = s.class, at = s.at[chain.key] } end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

---------------------------------------------------------------------------
-- The panel on screen
---------------------------------------------------------------------------
local feature
local panel, window
local previewing = false

local function Followed()
    local c = M.char and M.char.attuneFollow and Find(M.char.attuneFollow)
    local f = c and (active[c] or feature)
    if c and f.active then return c, f end
end

local function MakePanel()
    panel = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    panel:SetSize(260, 62)
    panel:SetFrameStrata("LOW")
    panel:SetClampedToScreen(true)
    panel:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    for i, y in ipairs({ -6, -22, -38 }) do
        local t = panel:CreateFontString(nil, "OVERLAY")
        t:SetPoint("TOPLEFT", 8, y)
        t:SetPoint("TOPRIGHT", -8, y)
        t:SetJustifyH("LEFT")
        t:SetWordWrap(false)
        panel[i] = t
    end
    panel:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(self[1]:GetText() or "", 1, 1, 1)
        for i = 2, 3 do if self[i]:GetText() then GameTooltip:AddLine(self[i]:GetText(), 0.8, 0.8, 0.8, true) end end
        GameTooltip:AddLine("Click for a waypoint, right-click for all steps.", 0.4, 0.8, 1)
        GameTooltip:Show()
    end)
    panel:SetScript("OnLeave", GameTooltip_Hide)
    panel:SetScript("OnClick", function(self, button)
        if button == "RightButton" then J.OpenChains(self.key) elseif self.where or self.key then Go(self.where, self.name) end
    end)
    CF.Layout.Register("journal.attune", { frame = panel, label = "Attunement Steps", default = { "TOPRIGHT", "TOPRIGHT", -40, -320 }, place = true, edge = "TOP",
        active = function() return Followed() ~= nil end,
        preview = function(on) previewing = on; J.DrawChains() end })
end

local offered
local function Offer(where, name)
    local Way = T.Way
    if not (Way and Way.Offer) then return end
    if where and where[1] then
        offered = true
        Way.Offer("attunement", 8, where[1], where[2], where[3], name)
    elseif offered then
        offered = nil
        Way.Offer("attunement")
    end
end

local function DrawPanel()
    local c, f = Followed()
    if not c and not previewing then
        if panel then panel:Hide() end
        return Offer()
    end
    if not panel then MakePanel() end
    local look = D.Look()
    D.Paint(panel, look)
    for i = 1, 3 do D.SetFont(panel[i], look, i == 1 and 13 or 11) end
    panel[1]:SetTextColor(look.accent[1], look.accent[2], look.accent[3])
    panel[3]:SetTextColor(0.7, 0.7, 0.7)
    if not c then
        panel[1]:SetText("Onyxia's Lair  3 of 16"); panel[2]:SetText("The True Masters"); panel[3]:SetText("From Magistrate Solomon")
        return panel:Show()
    end
    local s = J.ChainState(c)
    panel.key, panel.where = c.key, nil
    panel[1]:SetText(("%s  %d of %d"):format(c.name, s.n, #c.steps))
    if s.at then
        local name, text, where = J.ChainStep(c, s.at, s.steps[s.at])
        panel.name, panel.where = name, where
        panel[2]:SetText(name .. (s.steps[s.at].text and C(GREY, "  " .. s.steps[s.at].text) or ""))
        panel[3]:SetText(text or PlaceName(where) or "")
    else
        panel[2]:SetText(s.done and C(GREEN, "Done") or c.note or "")
        panel[3]:SetText("")
    end
    Offer(f:Opt("arrow") and panel.where or nil, panel.name)
    panel:SetShown(f:Opt("panel") or previewing)
end

function J.DrawChains()
    if not (M.db and M.char) then return end
    DrawPanel()
    if window and window:IsShown() then window:Refresh() end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local chosen
local LEFT, RIGHT = { { 180, "LEFT", flex = true }, { 56, "RIGHT" } }, { { 20, "CENTER" }, { 190, "LEFT" }, { 200, "LEFT", flex = true }, { 130, "LEFT" } }
local TICK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:13|t"

local function MakeWindow()
    local w = J.SmallWindow("ConvrgeForeverAttune", "Attunements & Keys", 820, 460)
    w.left = W.List(w, LEFT, 20, 17)
    w.left:SetPoint("TOPLEFT", 14, -40)
    w.left:SetPoint("BOTTOMRIGHT", w, "BOTTOMLEFT", 284, 14)
    w.name = W.Text(w, 13, 1, 1, 1)
    w.name:SetPoint("TOPLEFT", 298, -42)
    w.name:SetPoint("TOPRIGHT", -14, -42)
    w.name:SetJustifyH("LEFT")
    w.note = W.Text(w, 11, 0.65, 0.65, 0.65)
    w.note:SetPoint("TOPLEFT", 298, -60)
    w.note:SetPoint("TOPRIGHT", -14, -60)
    w.note:SetJustifyH("LEFT")
    w.list = W.List(w, RIGHT, 20, 14)
    w.list:SetPoint("TOPLEFT", 298, -92)
    w.list:SetPoint("BOTTOMRIGHT", -14, 66)
    w.others = W.Text(w, 11, 0.65, 0.65, 0.65)
    w.others:SetPoint("BOTTOMLEFT", 298, 46)
    w.others:SetPoint("BOTTOMRIGHT", -14, 46)
    w.others:SetJustifyH("LEFT")
    w.others:SetWordWrap(false)
    w.go = W.Button(w, "Waypoint to the next step", 180, 22, function()
        local s = J.ChainState(chosen)
        if s.at then local name, _, where = J.ChainStep(chosen, s.at, s.steps[s.at]); Go(where, name) end
    end)
    w.go:SetPoint("BOTTOMLEFT", 298, 14)
    w.follow = W.Button(w, "Follow", 160, 22, function()
        M.char.attuneFollow = M.char.attuneFollow ~= chosen.key and chosen.key or nil
        J.DrawChains()
    end)
    w.follow:SetPoint("BOTTOMLEFT", 486, 14)
    function w:Refresh()
        chosen = Find(chosen and chosen.key or M.char.attuneFollow) or J.Chains()[1]
        local X, rows = CF.Best, {}
        for _, c in ipairs(J.Chains()) do
            local s = J.ChainState(c)
            rows[#rows + 1] = { mark = c == chosen, onClick = function() chosen = c; w.list.offset = 0; w:Refresh() end,
                cols = { c.name, #c.steps == 0 and "none" or s.done and TICK or s.n .. "/" .. #c.steps } }
        end
        self.left:SetData(rows)
        local c, s = chosen, J.ChainState(chosen)
        self.name:SetText(c.name .. (s.done and "  " .. TICK or ""))
        local note = { c.new and "Based on public guides from December 2026." or "Classic quest order; WoW Forever still has "
            .. "these quests and items." }
        if c.note then table.insert(note, 1, c.note) end
        if c.raid and X and X.IsOpen and not X.IsOpen({ map = c.raid }) then table.insert(note, 1, "This raid isn't open yet.") end
        self.note:SetText(table.concat(note, "  "))
        rows = {}
        for i, step in ipairs(c.steps) do
            local st = s.steps[i]
            local name, text, where = J.ChainStep(c, i, st)
            rows[i] = { mark = i == s.at, onClick = function() Go(where, name) end,
                cols = { st.done and TICK or tostring(i), name, text or "", st.done and "" or st.text or "" },
                r = st.done and 0.55 or nil, g = st.done and 0.55 or nil, b = st.done and 0.55 or nil,
                tip = function(tt)
                    tt:SetText(name, 1, 1, 1)
                    if text then tt:AddLine(text, 0.8, 0.8, 0.8, true) end
                    if not st.done and st.text then tt:AddLine(st.text, 1, 0.82, 0) end
                    local at = PlaceName(where)
                    if at then tt:AddLine(at .. ". Click for a waypoint.", 0.55, 0.55, 0.55) end
                end }
        end
        self.list:SetData(rows, c.note or "Nothing left to do.")
        local names = {}
        for _, o in ipairs(Others(c)) do names[#names + 1] = o.name .. " " .. (o.at == "done" and C(GREEN, "done") or C(YELLOW, o.at)) end
        self.others:SetText(#names > 0 and "Your alts:  " .. table.concat(names, ", ") or "")
        self.go:SetEnabled(s.at ~= nil)
        local able = (active[c] or feature).active and #c.steps > 0
        self.follow:SetEnabled(able)
        self.follow.text:SetText(M.char.attuneFollow == c.key and "Stop tracking" or "Track")
    end
    return w
end

function J.OpenChains(key)
    if not M.running then return Say("turn on Journal & Discovery first, in /cf > Modules.") end
    if key then chosen = Find(key) or chosen end
    window = window or MakeWindow()
    window:Open()
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
-- Shared with the sleeping bag's: whichever is on keeps things up to date.
local listening
J.ChainUse = {
    events = function()
        local function Soon(f)
            if f.soon then return end
            f.soon = true
            f:After(0.5, function() f.soon = nil; J.DrawChains() end)
        end
        return { BAG_UPDATE_DELAYED = Soon, UPDATE_FACTION = Soon, QUEST_TURNED_IN = Soon, QUEST_ACCEPTED = Soon,
            PLAYER_ENTERING_WORLD = function(f) f:After(4, function() Record(); J.DrawChains() end) end,
            PLAYER_LOGOUT = Record }
    end,
    Enable = function(f)
        f.soon = nil
        if not listening and J.OnQuests then
            listening = true
            J.OnQuests(function() if Followed() or window and window:IsShown() then J.DrawChains() end end)
        end
        f:After(3, function() Record(); J.DrawChains() end)
        J.DrawChains()
    end,
    Disable = function() J.DrawChains() end,
    options = function(open)
        return {
            { label = open[1], kind = "button", width = 150, click = open[2] },
            { key = "panel", label = "Show the next step on screen", default = true, tip = "Click Track "
                .. "in the attunement window to choose one." },
            { key = "arrow", label = "Point the waypoint arrow to it", default = true, tip = "When you have no waypoint "
                .. "set. Requires Waypoint arrow in Map & Travel." },
        }
    end,
}

feature = CF:NewFeature("journal", {
    key = "attunements", label = "Attunements and keys", page = "collections",
    tip = "Tracks attunements and keys step by step for all your characters. Opens with /cf attune.",
    options = J.ChainUse.options({ "View all", function() J.OpenChains() end }),
    events = J.ChainUse.events(), Enable = J.ChainUse.Enable, Disable = J.ChainUse.Disable, Changed = J.ChainUse.Disable,
})

J.Command("attune", function() J.OpenChains() end, "/cf attune")
