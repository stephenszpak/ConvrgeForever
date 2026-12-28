-- Interface: tooltips. ID numbers, a card to copy a name or link from, and what a
-- spell gives for its mana.
--
-- CF.Tips, shared with Creatures.lua:
--   Tips.On(kind, fn)               fn(tooltip, data) after the game filled a tooltip of
--                                   that Enum.TooltipDataType name
--   Tips.Details(f, tt, what, fn)   runs fn(tt) now, or when the key in f's "show" option
--                                   goes down while the tooltip is up; "hint" says so on it
--   Tips.NpcID(guid)

local _, CF = ...
local W, Q = CF.W, CF.QoL
local M = CF.modules.ui
local Plain = CF.Plain
local Tips = {}
CF.Tips = Tips

local GREY = { 0.55, 0.55, 0.55 }
local PAGE = "tooltips"

---------------------------------------------------------------------------
-- Tooltips as the game fills them
---------------------------------------------------------------------------
-- What we know about each tooltip until it's cleared: { lines, waiting, subject }.
local state = setmetatable({}, { __mode = "k" })

local function State(tt)
    if not state[tt] then
        state[tt] = { lines = {} }
        tt:HookScript("OnTooltipCleared", function(self) state[self] = { lines = {} } end)
    end
    return state[tt]
end

local function Usable(tt)
    return tt and tt.AddDoubleLine and not (tt.IsForbidden and tt:IsForbidden())
end

function Tips.On(kind, fn)
    local T = Enum and Enum.TooltipDataType
    if not (T and T[kind] and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall) then return end
    TooltipDataProcessor.AddTooltipPostCall(T[kind], function(tt, data)
        if Usable(tt) and not CF.IsSecret(data) and type(data) == "table" then CF.Try("tooltip", fn, tt, data) end
    end)
end

-- The quest log writes its tooltips by hand.
local function OnQuestLog(fn)
    if not (EventRegistry and EventRegistry.RegisterCallback) then return end
    EventRegistry:RegisterCallback("QuestMapLogTitleButton.OnEnter", function(_, _, questID)
        if Usable(GameTooltip) then CF.Try("tooltip", fn, GameTooltip, questID) end
    end, {})
end

-- Some tooltips are run twice for one thing: a line is only added once.
local function Once(tt, line)
    local lines = State(tt).lines
    if lines[line] then return false end
    lines[line] = true
    return true
end

function Tips.NpcID(guid)
    guid = Plain(guid)
    if type(guid) ~= "string" then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" or kind == "Pet" then return tonumber(id) end
end

-- Choices for a "show" option.
Tips.SHOW = { { "ALWAYS", "Always" }, { "SHIFT", "Hold Shift" }, { "CTRL", "Hold Ctrl" }, { "ALT", "Hold Alt" } }
local KEYNAME = { SHIFT = "Shift", CTRL = "Ctrl", ALT = "Alt" }

function Tips.Details(f, tt, what, fn)
    local key = f:Opt("show")
    if key == "ALWAYS" or Q.Held(key) then return fn(tt) end
    local s = State(tt)
    s.waiting = s.waiting or {}
    s.waiting[f] = { key = key, fn = fn }
    if f:Opt("hint") and Once(tt, "hint" .. f.key) then
        tt:AddLine(("Hold %s for %s"):format(KEYNAME[key] or key, what), GREY[1], GREY[2], GREY[3])
    end
end

CF.On("MODIFIER_STATE_CHANGED", function()
    for tt, s in pairs(state) do
        if s.waiting and Usable(tt) and tt:IsShown() then
            local added
            for f, w in pairs(s.waiting) do
                if f.active and Q.Held(w.key) then
                    s.waiting[f] = nil
                    CF.Try(f.key, w.fn, tt)
                    added = true
                end
            end
            if added then tt:Show() end      -- makes room for the new lines
        end
    end
end)

-- Hooks into tooltips can't be taken back, so they're made when first needed.
local function FirstTime(f, fn)
    if f.ready then return end
    f.ready = true
    fn()
end

---------------------------------------------------------------------------
-- IDs
---------------------------------------------------------------------------
local function AddID(tt, label, id)
    id = Plain(id)
    if not id or not Once(tt, label .. id) then return end
    tt:AddDoubleLine(label, tostring(id), GREY[1], GREY[2], GREY[3], 0.85, 0.85, 0.85)
    return true
end

CF:NewFeature("ui", {
    key = "tooltipIDs", label = "IDs on tooltips", page = PAGE, group = "Looking things up",
    tip = "Adds the game's ID numbers to tooltips. Where the game hides them, nothing is added.",
    options = {
        { key = "spell", label = "Spells", default = true },
        { key = "item", label = "Items", default = true },
        { key = "npc", label = "NPCs", default = true },
        { key = "quest", label = "Quests", default = true },
    },
    Enable = function(f)
        FirstTime(f, function()
            local function On(kind, label, opt, get)
                Tips.On(kind, function(tt, data)
                    if f.active and f:Opt(opt) then AddID(tt, label, get(data)) end      -- the game shows the tooltip after this
                end)
            end
            local function ID(d) return d.id end
            On("Spell", "Spell ID", "spell", ID)
            On("UnitAura", "Spell ID", "spell", ID)
            On("Item", "Item ID", "item", ID)
            On("Unit", "NPC ID", "npc", function(d) return Tips.NpcID(d.guid) end)
            On("Quest", "Quest ID", "quest", ID)
            OnQuestLog(function(tt, questID)
                if f.active and f:Opt("quest") and AddID(tt, "Quest ID", questID) then tt:Show() end
            end)
        end)
    end,
})

-- This switch began in Everyday. Whatever it was set to there is taken over, and if
-- it was running, Interface is switched on for it: nothing else there runs until it's
-- picked. If something else is picked already, Interface was switched off on purpose.
local migrate = M.Migrate
function M.Migrate(self)
    if migrate then migrate(self) end
    local from = CF.db.qol and CF.db.qol.features
    local old = from and from.tooltipIDs
    if type(old) ~= "table" then return end
    from.tooltipIDs = nil
    for k, v in pairs(old) do self.db.features.tooltipIDs[k] = v end
    if not old.on or CF.db.modules.qol == false or CF.db.modules.ui ~= false then return end
    for key, saved in pairs(self.db.features) do
        if key ~= "tooltipIDs" and type(saved) == "table" and saved.on then return end
    end
    CF.db.modules.ui = true
end

---------------------------------------------------------------------------
-- Copy card
---------------------------------------------------------------------------
local LINK = "https://www.wowhead.com/forever/%s=%d"

local function FirstLine(data)
    local lines = Plain(data.lines)
    local first = type(lines) == "table" and Plain(lines[1])
    local text = type(first) == "table" and Plain(first.leftText)
    return type(text) == "string" and text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") or nil
end

local function Subject(kind, id, name)
    id = Plain(id)
    if type(id) ~= "number" then return nil end
    name = Plain(name)
    if not name or name == "" then
        if kind == "spell" then name = C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id))
        elseif kind == "item" then name = C_Item.GetItemNameByID and Plain(C_Item.GetItemNameByID(id))
        elseif kind == "quest" then name = C_QuestLog.GetTitleForQuestID and Plain(C_QuestLog.GetTitleForQuestID(id)) end
    end
    return { kind = kind, id = id, name = name or "", link = LINK:format(kind, id) }
end

-- What a tooltip that's up is about, else (for the command) the target.
local function Current(target)
    for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
        if Usable(tt) and tt:IsShown() and state[tt] and state[tt].subject then return state[tt].subject end
    end
    if target and UnitExists("target") then
        return Subject("npc", Tips.NpcID(UnitGUID("target")), (UnitName("target")))
    end
end

local card
local FIELDS = { { "link", "Link" }, { "name", "Name" }, { "id", "ID" } }

local function Card()
    if card then return card end
    card = CreateFrame("Frame", "ConvrgeForeverCopyCard", UIParent, "BackdropTemplate")
    card:SetSize(430, 156)
    card:SetPoint("CENTER", 0, 120)
    card:SetFrameStrata("DIALOG")
    card:SetClampedToScreen(true)
    card:EnableMouse(true)
    card:SetMovable(true)
    card:RegisterForDrag("LeftButton")
    card:SetScript("OnDragStart", card.StartMoving)
    card:SetScript("OnDragStop", card.StopMovingOrSizing)
    W.Flat(card, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverCopyCard")
    card.title = W.Text(card, 16, 1, 1, 1, "title")
    card.title:SetPoint("TOPLEFT", 14, -12)
    card.boxes = {}
    for i, d in ipairs(FIELDS) do
        local label = W.Text(card, 12, 0.7, 0.7, 0.7)
        label:SetPoint("TOPLEFT", 14, -44 - (i - 1) * 28)
        label:SetText(d[2])
        local e = W.EditBox(card, 350, "", nil)
        e:SetPoint("TOPLEFT", 62, -38 - (i - 1) * 28)
        e:HookScript("OnTextChanged", function(self, byPlayer)      -- for copying only
            if byPlayer and self.full then self:SetText(self.full); self:HighlightText() end
        end)
        e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        e:SetScript("OnEscapePressed", function() card:Hide() end)
        e:SetScript("OnEnterPressed", function() card:Hide() end)
        e:SetScript("OnTabPressed", function() card.boxes[FIELDS[i % #FIELDS + 1][1]]:SetFocus() end)
        e:SetScript("OnKeyDown", function(_, key)
            -- Copied. Held down from opening the card, it doesn't count yet.
            if key == "C" and IsControlKeyDown() and GetTime() - card.at > 0.4 then
                C_Timer.After(0.1, function() card:Hide() end)
            end
        end)
        card.boxes[d[1]] = e
    end
    card.hint = W.Text(card, 11, 0.55, 0.55, 0.55)
    card.hint:SetPoint("BOTTOMLEFT", 14, 12)
    card.hint:SetText("Ctrl-C copies and closes. Tab goes to the next one.")
    card:Hide()
    W.ApplySkin()
    return card
end

local KINDS = { spell = "Spell", item = "Item", npc = "NPC", quest = "Quest" }
local function ShowCard(s, first)
    local c = Card()
    c.at = GetTime()
    c.title:SetText(KINDS[s.kind])
    for _, d in ipairs(FIELDS) do
        local e = c.boxes[d[1]]
        e.full = tostring(s[d[1]])
        e:SetText(e.full)
        if e.SetCursorPosition then e:SetCursorPosition(0) end
    end
    c:Show()
    c.boxes[first]:SetFocus()
    c.boxes[first]:HighlightText()
end

-- Listens to keys and always lets them through, so no binding is ever lost to it.
-- The one press that opens the card is kept, unless that combination is bound to
-- something: the game would take Ctrl-C for C when Ctrl-C does nothing. What a frame
-- lets through can't be changed in combat, so it's put back before anything else.
local catcher
local function LetThrough()
    if catcher and catcher.keeping and not InCombatLockdown() then
        catcher.keeping = nil
        catcher:SetPropagateKeyboardInput(true)
    end
end

local function KeyLabel(f)
    local mod, key = KEYNAME[f:Opt("modifier")], strtrim(f:Opt("key")):upper()
    return (mod and mod .. "-" or "") .. key
end

local function OnKey(f, key)
    if not f.active or InCombatLockdown() or key ~= strtrim(f:Opt("key")):upper() then return end
    if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then return end
    local want = f:Opt("modifier")
    for mod in pairs(KEYNAME) do if Q.Held(mod) ~= (mod == want) then return end end
    local s = Current()
    if not s then return end
    local bound = GetBindingAction and GetBindingAction((want ~= "NONE" and want .. "-" or "") .. key)
    if bound == "" then
        catcher.keeping = true
        catcher:SetPropagateKeyboardInput(false)
        C_Timer.After(0, LetThrough)
    end
    ShowCard(s, f:Opt("first"))
end

local function Listen(f)
    CF.AfterCombat("ui.copy", function()
        if not f.active then
            if catcher then catcher:EnableKeyboard(false); catcher:Hide() end
            return
        end
        if not catcher then
            catcher = CreateFrame("Frame", nil, UIParent)
            catcher:SetScript("OnKeyDown", function(_, key) CF.Try(f.key, OnKey, f, key) end)
        end
        catcher:SetPropagateKeyboardInput(true)
        catcher:EnableKeyboard(true)
        catcher:Show()
    end)
end

local copy = CF:NewFeature("ui", {
    key = "copyCard", label = "Copy card", page = PAGE, group = "Looking things up",
    tip = "Press a key on a tooltip for a small box with the name, ID and Wowhead link, ready to copy. "
        .. "Not in combat. \"/cf ui copy\" does the same for your target.",
    options = {
        { key = "modifier", label = "Hold", kind = "choice", choices = Q.SKIP_KEYS, default = "CTRL" },
        { key = "key", label = "And press", kind = "text", width = 60, default = "C",
          tip = "One key, such as C or F9. If it already does something in the game, it still does that too." },
        { key = "hint", label = "Mention the key on tooltips", default = false },
        { key = "first", label = "Selected first", kind = "choice", choices = { { "link", "Link" }, { "name", "Name" }, { "id", "ID" } }, default = "link" },
        { label = "Show a sample", kind = "button", click = function(f) ShowCard(Subject("item", 6948, nil), f:Opt("first")) end },
    },
    events = {
        PLAYER_REGEN_DISABLED = function() LetThrough() end,      -- the lockdown starts just after this
    },
    Enable = function(f)
        FirstTime(f, function()
            local function Note(tt, s)
                local t = State(tt)
                if not f.active or t.subject or not s then return end      -- the first is what it's about
                t.subject = s
                if f:Opt("hint") and tt == GameTooltip and Once(tt, "hint" .. f.key) then
                    tt:AddLine(KeyLabel(f) .. " to copy", GREY[1], GREY[2], GREY[3])
                    return true
                end
            end
            local function On(kind, what)
                Tips.On(kind, function(tt, data) Note(tt, Subject(what, data.id, FirstLine(data))) end)
            end
            On("Spell", "spell"); On("UnitAura", "spell"); On("Item", "item"); On("Quest", "quest")
            Tips.On("Unit", function(tt, data) Note(tt, Subject("npc", Tips.NpcID(data.guid), FirstLine(data))) end)
            OnQuestLog(function(tt, questID) if Note(tt, Subject("quest", questID)) then tt:Show() end end)
        end)
        Listen(f)
    end,
    Disable = function(f) Listen(f); if card then card:Hide() end end,
})

---------------------------------------------------------------------------
-- What a spell gives for its mana
---------------------------------------------------------------------------
-- The amount is read from the spell's own description, which on WoW Forever counts
-- your spell power, talents and what a low rank loses at your level. SPELL_ROWS, at
-- the end of this file, says which number it is and what it is without any of that,
-- and an amount that can't be right by that is dropped. Mana and cast time are the
-- client's, so they include your talents.
local SPELL_ROWS
local spells

local function Row(id)
    if not spells then
        spells = {}
        for sid, kind, rest in SPELL_ROWS:gmatch("(%d+)=(%a),([^;]+);") do
            spells[tonumber(sid)] = { kind = kind, rest = rest }
        end
    end
    local r = spells[id]
    if r and r.rest then
        local n = {}
        for v in r.rest:gmatch("[^,]+") do n[#n + 1] = tonumber(v) end
        r.slot, r.base, r.per, r.times, r.overSlot, r.over, r.level, r.max, r.channel, r.own = unpack(n)
        r.rest = nil
    end
    return r
end

-- The numbers in a description, in order; "42 to 50" is one, its middle.
function Tips.Values(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("(%d),(%d%d%d)", "%1%2")
    local out, i = {}, 1
    while true do
        local a, b, num = text:find("(%d+%.?%d*)", i)
        if not a then return out end
        local v = tonumber((num:gsub("%.$", "")))
        i = b + 1
        local _, e, high = text:find("^ to (%d+)", i)
        if high and tonumber(high) >= v then v, i = (v + tonumber(high)) / 2, e + 1 end
        out[#out + 1] = v
    end
end

-- The most spell power that could be in it, or nil when that's hidden.
local function Bonus(kind)
    if kind == "h" then return GetSpellBonusHealing and Plain(GetSpellBonusHealing()) end
    if not GetSpellBonusDamage then return nil end
    local best = 0
    for school = 2, 7 do
        local n = Plain(GetSpellBonusDamage(school))
        if not n then return nil end
        best = math.max(best, n)
    end
    return best
end

local function Believable(read, base, bonus)
    return read and read >= base * 0.85 - 1 and read <= base * 2 + bonus * 2 + 5
end

local function Mana(id)
    local costs = C_Spell and C_Spell.GetSpellPowerCost and Plain(C_Spell.GetSpellPowerCost(id))
    for _, c in ipairs(type(costs) == "table" and costs or {}) do
        local n = Plain(c.type) == 0 and Plain(c.cost)
        if n and n > 0 then return n end
    end
end

-- { kind, amount, mana, secs } for one cast on one target, or nil when it isn't known.
-- alone: the spell by itself, without your spell power and talents.
function Tips.Efficiency(id, alone)
    local r = Row(id)
    local mana = r and Mana(id)
    if not mana then return nil end
    local info = Plain(C_Spell.GetSpellInfo(id))
    local cast = type(info) == "table" and Plain(info.castTime)
    if not cast then return nil end
    local level = Plain(UnitLevel("player")) or r.level
    if r.max > 0 then level = math.min(level, r.max) end
    local base = r.base + r.per * math.max(0, level - r.level)
    local direct, over = base, r.over
    if not alone then
        local text = C_Spell.GetSpellDescription and Plain(C_Spell.GetSpellDescription(id))
        if not text or text == "" then
            if C_Spell.RequestLoadSpellData then C_Spell.RequestLoadSpellData(id) end
            return nil
        end
        local bonus = Bonus(r.kind)
        -- Texts that work the number out themselves leave spell power out of it.
        if not bonus or (r.own == 1 and bonus > 0) then return nil end
        local v = Tips.Values(text)
        if r.slot > 0 then
            direct = v[r.slot]
            if not Believable(direct, base, bonus) then return nil end
        end
        if r.overSlot > 0 then
            over = v[r.overSlot]
            if not Believable(over, r.over, bonus) then return nil end
        end
    end
    return {
        kind = r.kind, mana = mana, amount = direct * r.times + over,
        secs = r.channel > 0 and r.channel or math.max(1.5, cast / 1000),      -- a cast can't take less than the global cooldown
    }
end

local WORD = { h = "Healing", d = "Damage", a = "Absorb" }

local function AddEfficiency(f, tt, id)
    local e = Tips.Efficiency(id, not f:Opt("mine"))
    if not e or not f:Opt(e.kind == "d" and "damage" or "healing") or not Once(tt, "mana" .. id) then return end
    local word, fmt = WORD[e.kind], "%." .. f:Opt("decimals") .. "f"
    local parts = {}
    local function Add(opt, v, per) if f:Opt(opt) then parts[#parts + 1] = { fmt:format(v), per } end end
    Add("perMana", e.amount / e.mana, "per mana")
    Add("perSecond", e.amount / e.secs, "per second")
    Add("perBoth", e.amount / e.mana / e.secs, "per mana per second")
    if #parts == 0 then return end
    if f:Opt("style") == "ONE" then
        local text = {}
        for i, p in ipairs(parts) do text[i] = W.C("ffffff", p[1]) .. " " .. p[2] end
        tt:AddLine(word .. ": " .. table.concat(text, ", "), GREY[1], GREY[2], GREY[3], true)
    else
        for _, p in ipairs(parts) do tt:AddDoubleLine(word .. " " .. p[2], p[1], GREY[1], GREY[2], GREY[3], 1, 1, 1) end
    end
end

---------------------------------------------------------------------------
-- The report: every rank you know, side by side
---------------------------------------------------------------------------
local function Knows(id)
    local B = C_SpellBook
    if B and B.IsSpellKnownOrInSpellBook then return Plain(B.IsSpellKnownOrInSpellBook(id)) end
    return IsPlayerSpell and Plain(IsPlayerSpell(id))
end

local COLS = {
    { 130, "LEFT", "Spell", "name", flex = true }, { 34, "RIGHT", "Rank", "rank" }, { 46, "RIGHT", "Mana", "mana" },
    { 40, "RIGHT", "Secs", "secs" }, { 60, "RIGHT", "Amount", "amount" }, { 62, "RIGHT", "/ mana", "perMana" },
    { 62, "RIGHT", "/ second", "perSecond" }, { 74, "RIGHT", "/ mana / sec", "perBoth" },
}
local report
local show, sortBy, down = "h", "perMana", true

-- rows for a kind: "h" (healing and absorbs) or "d"
function Tips.Report(kind, by, descending, alone)
    Row(0)
    local rows, waiting = {}, 0
    for id, r in pairs(spells) do
        if (r.kind == "d") == (kind == "d") and Knows(id) then
            local e = Tips.Efficiency(id, alone)
            if e then
                e.id = id
                e.name = Plain(C_Spell.GetSpellName(id)) or "?"
                e.rank = tonumber((Plain(C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(id)) or ""):match("%d+")) or 0
                e.perMana, e.perSecond, e.perBoth = e.amount / e.mana, e.amount / e.secs, e.amount / e.mana / e.secs
                rows[#rows + 1] = e
            else
                waiting = waiting + 1
            end
        end
    end
    table.sort(rows, function(a, b)
        if a[by] ~= b[by] then
            if descending then return a[by] > b[by] end
            return a[by] < b[by]
        end
        if a.name ~= b.name then return a.name < b.name end
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.id < b.id
    end)
    return rows, waiting
end

local function FillReport()
    local f = CF:Feature("ui", "manaValue")
    local rows, left = Tips.Report(show, sortBy, down, not f:Opt("mine"))
    local fmt = "%." .. f:Opt("decimals") .. "f"
    local data = {}
    for i, e in ipairs(rows) do
        data[i] = {
            cols = { e.name, e.rank > 0 and e.rank or "", e.mana, ("%.1f"):format(e.secs), ("%.0f"):format(e.amount),
                fmt:format(e.perMana), fmt:format(e.perSecond), fmt:format(e.perBoth) },
            tip = function(tt) if tt.SetSpellByID then tt:SetSpellByID(e.id) end end,
        }
    end
    report.list:SetData(data, "None of your spells of this kind have an amount we can read.")
    report.note:SetText((f:Opt("mine") and "With your spell power and talents" or "The spells alone, without your spell power and talents")
        .. ". One cast on one target." .. (left > 0 and (" %d left out: their amount isn't known for sure."):format(left) or ""))
    for _, h in ipairs(report.heads) do
        local on = h.key == sortBy
        h.text:SetTextColor(on and 1 or 0.55, on and 1 or 0.55, on and 1 or 0.55)
    end
    for _, b in ipairs(report.kinds) do b.Refresh() end
end

local function OpenReport()
    if not report then
        local f = CreateFrame("Frame", "ConvrgeForeverManaReport", UIParent, "BackdropTemplate")
        report = f
        f:Hide()
        f:SetSize(680, 440)
        f:SetPoint("CENTER")
        f:SetFrameStrata("HIGH")
        f:SetClampedToScreen(true)
        f:EnableMouse(true)
        f:SetMovable(true)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving)
        f:SetScript("OnDragStop", f.StopMovingOrSizing)
        W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
        tinsert(UISpecialFrames, "ConvrgeForeverManaReport")
        local title = W.Text(f, 16, 1, 1, 1, "title")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText("What Your Spells Give For Their Mana")
        f.note = W.Text(f, 11, 0.6, 0.6, 0.6)
        W.Span(f.note, f, 14, 34, nil, 14)
        local kind = W.Choice(f, "", { { "h", "Healing" }, { "d", "Damage" } }, function() return show end,
            function(v) show = v; FillReport() end)
        kind:SetPoint("BOTTOMLEFT", 4, 12)
        f.kinds = { kind }
        local close = W.Button(f, "Close", 100, 22, function() f:Hide() end)
        close:SetPoint("BOTTOMRIGHT", -14, 12)

        f.list = W.List(f, COLS, 20, 16)
        f.list:SetPoint("TOPLEFT", 14, -84)
        f.list:SetPoint("BOTTOMRIGHT", -14, 44)
        -- Column titles that sort, laid out as the list lays out its cells.
        f.heads = {}
        local x, others = 8, 8 + 6 * #COLS
        for i, c in ipairs(COLS) do if i > 1 then others = others + c[1] end end
        for i, c in ipairs(COLS) do
            local w = i == 1 and (680 - 28 - 8 - others) or c[1]
            local h = CreateFrame("Button", nil, f)
            h:SetSize(w, 20)
            h:SetPoint("TOPLEFT", 14 + x, -62)
            h.key = c[4]
            h.text = W.Text(h, 11)
            h.text:SetPoint(c[2])
            h.text:SetText(c[3])
            h:SetScript("OnClick", function()
                if sortBy == h.key then down = not down else sortBy, down = h.key, h.key ~= "name" end
                FillReport()
            end)
            f.heads[i] = h
            x = x + w + 6
        end
        local function Soon()
            if not f:IsShown() or f.soon then return end
            f.soon = true
            C_Timer.After(0.5, function() f.soon = nil; if f:IsShown() then CF.Try("mana report", FillReport) end end)
        end
        for _, e in ipairs({ "SPELLS_CHANGED", "SPELL_TEXT_UPDATE", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP" }) do CF.On(e, Soon) end
        W.ApplySkin()
    end
    FillReport()
    report:Show()
end

local PER = "One cast on one target. Anything that can't be read for sure is left out."
CF:NewFeature("ui", {
    key = "manaValue", label = "Mana efficiency on spells", page = PAGE, group = "Spells",
    tip = "What a healing or damage spell gives for its mana, on its tooltip. " .. PER,
    options = {
        { key = "perMana", label = "Per mana", default = true },
        { key = "perSecond", label = "Per second", default = true, tip = "Of casting or channeling, at least 1.5 seconds: the global cooldown." },
        { key = "perBoth", label = "Per mana per second", default = false },
        { key = "healing", label = "On healing spells and shields", default = true },
        { key = "damage", label = "On damage spells", default = true },
        { key = "mine", label = "Include my spell power and talents", default = true,
          tip = "The game's own description of a spell counts both, so they come together. Off: the spell alone. Mana and cast time are always yours." },
        { key = "style", label = "Style", kind = "choice", choices = { { "LINES", "A line each" }, { "ONE", "One line" } }, default = "LINES" },
        { key = "decimals", label = "Decimals", kind = "stepper", min = 0, max = 3, step = 1, big = 1, default = 2 },
        { key = "show", label = "Show", kind = "choice", choices = Tips.SHOW, default = "ALWAYS" },
        { key = "hint", label = "Mention the key on tooltips", default = true, when = function(f) return f:Opt("show") ~= "ALWAYS" end },
        { label = "Preview", kind = "button", width = 90, tip = "The tooltip of your best spell for its mana.", click = function(f)
            local rows = Tips.Report("h", "perMana", true, not f:Opt("mine"))
            if #rows == 0 then rows = Tips.Report("d", "perMana", true, not f:Opt("mine")) end
            if #rows == 0 then return CF.Print("None of your spells have an amount we can read.", "Tooltips") end
            GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR")
            GameTooltip:SetSpellByID(rows[1].id)
            GameTooltip:Show()
        end, when = function(f) return f.active end },
        { label = "Compare my spells", kind = "button", click = OpenReport },
    },
    Enable = function(f)
        FirstTime(f, function()
            Tips.On("Spell", function(tt, data)
                local id = Plain(data.id)
                if not f.active or not id or not Row(id) or not Tips.Efficiency(id, not f:Opt("mine")) then return end
                Tips.Details(f, tt, "mana efficiency", function(t) AddEfficiency(f, t, id) end)
            end)
        end)
    end,
})

---------------------------------------------------------------------------
-- /cf ui copy, /cf ui mana
---------------------------------------------------------------------------
-- Also for "/cf copy": the target, or whatever a tooltip is showing.
function Tips.Copy()
    local s = Current(true)
    if s then return ShowCard(s, copy:Opt("first")) end
    CF.Print("Point at something or target it first. In some places the game hides what it is.", "Tooltips")
end

local slash = M.slash
function M.slash(self, args)
    local cmd = strtrim(args or ""):lower()
    if cmd == "copy" then return Tips.Copy() end
    if cmd == "mana" then return OpenReport() end
    if slash then return slash(self, args) end
    print("   /cf ui copy  - name, ID and link of your target or the tooltip")
    print("   /cf ui mana  - compare your spells by mana")
end

---------------------------------------------------------------------------
-- Which number in a spell's description is its amount. Made by
-- tools/spell_amounts.py from the game's own spell tables; don't edit by hand.
---------------------------------------------------------------------------
-- BEGIN SPELLS (build 1.60.1.71619)
SPELL_ROWS = [[
10=d,0,0,0,1,1,192,20,25,8,1;17=a,1,57,1,1,0,0,6,11,0,0;116=d,1,19,0.2,1,0,0,4,8,0,1;120=d,1,97,0.8,1,0,0,26,31,0,1;
122=d,1,20,0.5,1,0,0,10,15,0,1;133=d,1,20,0.2,1,2,2,1,5,0,0;136=h,1,25,0,5,0,0,12,0,5,0;139=h,0,0,0,1,1,45,8,13,0,0;
143=d,1,36,0.3,1,2,3,6,10,0,0;145=d,1,58,0.7,1,2,6,12,16,0,0;172=d,0,0,0,1,1,40,4,9,0,0;205=d,1,29,0.3,1,0,0,8,12,0,1;
331=h,1,39,0.7,1,0,0,1,5,0,0;332=h,1,71,1,1,0,0,6,11,0,0;339=d,0,0,0,1,1,20,8,0,0,0;348=d,1,8,0.7,1,2,15,1,5,0,1;
403=d,1,16,0.1,1,0,0,1,6,0,0;421=d,1,215,1.4,1,0,0,32,37,0,0;529=d,1,30,0.1,1,0,0,8,13,0,0;
543=a,1,211,0,1,0,0,20,0,0,0;547=h,1,131,1.5,1,0,0,12,17,0,0;548=d,1,52,0.3,1,0,0,14,19,0,0;
585=d,1,15,0.1,1,0,0,1,6,0,0;589=d,0,0,0,1,1,30,4,0,0,0;591=d,1,27,0.3,1,0,0,6,11,0,0;592=a,1,112,1.6,1,0,0,12,17,0,0;
594=d,0,0,0,1,1,60,10,0,0,0;596=h,1,178,0.8,1,0,0,30,39,0,0;598=d,1,45,0.5,1,0,0,14,19,0,0;
600=a,1,200,2.1,1,0,0,18,23,0,0;603=d,1,1742,0,1,0,0,60,0,0,0;635=h,1,43,0.8,1,0,0,1,5,0,0;
639=h,1,83,1.1,1,0,0,6,11,0,0;647=h,1,155,1.7,1,0,0,14,19,0,0;686=d,1,13,0.2,1,0,0,1,5,0,0;
689=d,1,12,0,5,0,0,14,19,5,0;695=d,1,23,0.3,1,0,0,6,11,0,0;699=d,1,17,0,5,0,0,22,27,5,0;705=d,1,40,0.6,1,0,0,12,17,0,0;
707=d,1,17,0.8,1,2,30,10,15,0,1;709=d,1,26,0,5,0,0,30,35,5,0;740=h,2,87,0.6,5,0,0,30,36,10,0;
774=h,0,0,0,1,1,32,4,9,0,0;837=d,1,46,0.5,1,0,0,14,18,0,1;865=d,1,34,0.5,1,0,0,26,31,0,1;
879=d,1,79,1.2,1,0,0,20,25,0,0;913=h,1,256,2.3,1,0,0,18,23,0,0;915=d,1,73,0.5,1,0,0,20,25,0,0;
930=d,1,348,2.2,1,0,0,40,45,0,0;939=h,1,342,2.7,1,0,0,24,29,0,0;943=d,1,109,0.7,1,0,0,26,31,0,0;
959=h,1,484,3.3,1,0,0,32,37,0,0;970=d,0,0,0,1,1,108,18,0,0,0;980=d,0,0,0,1,1,72,8,0,0,0;984=d,1,60,0.7,1,0,0,22,27,0,0;
992=d,0,0,0,1,1,180,26,0,0,0;996=h,1,265,1,1,0,0,40,49,0,0;1004=d,1,81,1,1,0,0,30,35,0,0;
1026=h,1,287,2.4,1,0,0,22,27,0,0;1058=h,0,0,0,1,1,48,10,15,0,0;1062=d,0,0,0,1,1,45,18,0,0,0;
1064=h,1,251,2.5,1,0,0,40,45,0,0;1088=d,1,58,0.8,1,0,0,20,25,0,0;1094=d,1,32,1.2,1,2,60,20,25,0,1;
1106=d,1,78,1.2,1,0,0,28,33,0,0;1120=d,0,0,0,1,1,85,10,0,15,0;1430=h,0,0,0,1,1,92,16,21,0,0;
1449=d,1,32,0.4,1,0,0,14,19,0,0;1510=d,1,70,0,6,0,0,40,0,6,0;1949=d,1,82,0.4,15,0,0,30,40,15,0;
1978=d,0,0,0,1,1,15,4,0,0,0;2050=h,1,51,0.3,1,0,0,1,3,0,0;2052=h,1,94,0.7,1,0,0,4,9,0,0;
2053=h,1,163,1.2,1,0,0,10,15,0,0;2054=h,1,270,2,1,0,0,16,21,0,0;2055=h,1,375,2.9,1,0,0,22,27,0,0;
2060=h,1,844,5.1,1,0,0,40,45,0,0;2061=h,1,194,1.9,1,0,0,20,25,0,0;2090=h,0,0,0,1,1,128,22,27,0,0;
2091=h,0,0,0,1,1,168,28,33,0,0;2120=d,1,60,0.6,1,2,44,16,21,0,1;2121=d,1,109,0.8,1,2,84,24,29,0,1;
2136=d,1,31,0.7,1,0,0,6,11,0,0;2137=d,1,63,1.1,1,0,0,14,19,0,0;2138=d,1,109,1.5,1,0,0,22,27,0,0;
2767=d,0,0,0,1,1,288,34,0,0,0;2812=d,1,395,1.6,1,0,0,50,54,0,0;2860=d,1,428,2.7,1,0,0,48,53,0,0;
2912=d,1,113,1.8,1,0,0,20,25,0,0;2941=d,1,56,1.5,1,2,95,30,35,0,1;2944=d,0,0,0,1,1,128,20,0,0,0;
2948=d,1,44,0.9,1,0,0,22,26,0,0;2974=d,1,5,0,1,0,0,12,0,0,0;3044=d,1,18,0,1,0,0,6,0,0,0;3111=h,1,47.5,0,5,0,0,20,0,5,0;
3140=d,1,87,1,1,2,12,18,22,0,0;3472=h,1,646,3.8,1,0,0,38,43,0,0;3627=h,0,0,0,1,1,204,34,39,0,0;
3661=h,1,85,0,5,0,0,28,0,5,0;3662=h,1,128.75,0,5,0,0,36,0,5,0;3747=a,1,294,2.6,1,0,0,24,29,0,0;
5143=d,1,27,0.2,3,0,0,8,12,3,0;5144=d,1,38,0.3,4,0,0,16,20,4,0;5145=d,1,53,0.5,5,0,0,24,28,5,0;
5176=d,1,15,0.2,1,0,0,1,5,0,0;5177=d,1,21,0.3,1,0,0,6,12,0,0;5178=d,1,30,0.5,1,0,0,14,20,0,0;
5179=d,1,37,0.6,1,0,0,22,28,0,0;5180=d,1,45,0.7,1,0,0,30,36,0,0;5185=h,1,44,0.8,1,0,0,1,5,0,0;
5186=h,1,100,1.3,1,0,0,8,13,0,0;5187=h,1,201,1.9,1,0,0,14,19,0,0;5188=h,1,362,2.7,1,0,0,20,25,0,0;
5189=h,1,546,3.5,1,0,0,26,31,0,0;5195=d,0,0,0,1,1,72,28,0,0,0;5196=d,0,0,0,1,1,112,38,0,0,0;
5570=d,0,0,0,1,2,48,20,0,0,0;5614=d,1,141,1.6,1,0,0,28,33,0,0;5615=d,1,202,2,1,0,0,36,41,0,0;
5676=d,1,23,0.6,1,0,0,18,24,0,0;5740=d,0,0,0,1,1,160,20,25,8,1;6041=d,1,148,1,1,0,0,32,37,0,0;
6060=d,1,94,1.1,1,0,0,38,43,0,0;6063=h,1,523,4,1,0,0,28,33,0,0;6064=h,1,651,4.5,1,0,0,34,39,0,0;
6065=a,1,378,3,1,0,0,30,35,0,0;6066=a,1,478,3.4,1,0,0,36,41,0,0;6074=h,0,0,0,1,1,75,14,19,0,0;
6075=h,0,0,0,1,1,125,20,25,0,0;6076=h,0,0,0,1,1,160,26,31,0,0;6077=h,0,0,0,1,1,205,32,37,0,0;
6078=h,0,0,0,1,1,270,38,43,0,0;6131=d,1,53,0.5,1,0,0,40,45,0,1;6141=d,0,0,0,1,1,336,28,33,8,1;
6217=d,0,0,0,1,1,168,28,0,0,0;6219=d,0,0,0,1,1,364,34,39,8,1;6222=d,0,0,0,1,1,65,14,19,0,0;
6223=d,0,0,0,1,1,132,24,29,0,0;6229=a,1,290,0,1,0,0,0,0,0,0;6353=d,1,377,1.7,1,0,0,48,54,0,0;
6778=h,1,707,4,1,0,0,32,37,0,0;6780=d,1,54,0.9,1,0,0,38,44,0,0;6789=d,2,272,2.2,1,0,0,42,48,0,0;
7322=d,1,70,0.8,1,0,0,20,24,0,1;7641=d,1,101,1.2,1,0,0,36,41,0,0;7648=d,0,0,0,1,1,168,34,39,0,0;
7651=d,1,34,0,5,0,0,38,43,5,0;8004=h,1,153,1.7,1,0,0,20,25,0,0;8005=h,1,685,3.9,1,0,0,40,45,0,0;
8008=h,1,224,2.1,1,0,0,28,33,0,0;8010=h,1,304,2.5,1,0,0,36,41,0,0;8042=d,1,20,0.5,1,0,0,4,9,0,0;
8044=d,1,36,0.7,1,0,0,8,13,0,0;8045=d,1,67,0.9,1,0,0,14,19,0,0;8046=d,1,130,1.1,1,0,0,24,29,0,0;
8050=d,1,25,0.8,1,2,28,10,15,0,0;8052=d,1,51,1,1,2,48,18,23,0,0;8053=d,1,95,1.2,1,2,96,28,33,0,0;
8056=d,1,98,0.9,1,0,0,20,25,0,0;8058=d,1,222,1.3,1,0,0,34,39,0,0;8092=d,1,39,0.6,1,0,0,10,15,0,0;
8102=d,1,68,0.9,1,0,0,16,21,0,0;8103=d,1,101,1.1,1,0,0,22,27,0,0;8104=d,1,151,1.4,1,0,0,28,33,0,0;
8105=d,1,196,1.6,1,0,0,34,39,0,0;8106=d,1,258,1.9,1,0,0,40,45,0,0;8288=d,0,0,0,1,1,170,24,0,15,0;
8289=d,0,0,0,1,1,270,38,0,15,0;8400=d,1,136,1.6,1,2,16,24,28,0,0;8401=d,1,173,2,1,2,24,30,34,0,0;
8402=d,1,211,2.6,1,2,24,36,40,0,0;8406=d,1,104,1.3,1,0,0,26,30,0,1;8407=d,1,134,1.7,1,0,0,32,36,0,1;
8408=d,1,181,2,1,0,0,38,42,0,1;8412=d,1,178,2,1,0,0,30,35,0,0;8413=d,1,257,2.4,1,0,0,38,43,0,0;
8416=d,1,75,0.7,5,0,0,32,36,5,0;8417=d,1,107,0.8,5,0,0,40,44,5,0;8422=d,1,173,1,1,2,132,32,37,0,1;
8423=d,1,246,1.3,1,2,188,40,45,0,1;8427=d,0,0,0,1,1,496,36,41,8,1;8437=d,1,55,0.6,1,0,0,22,27,0,0;
8438=d,1,94,0.9,1,0,0,30,35,0,0;8439=d,1,135,0.9,1,0,0,38,43,0,0;8444=d,1,62,1.1,1,0,0,28,32,0,0;
8445=d,1,77,1.1,1,0,0,34,38,0,0;8446=d,1,104,1.3,1,0,0,40,44,0,0;8457=a,1,369,0,1,0,0,30,0,0,0;
8458=a,1,602,0,1,0,0,40,0,0,0;8492=d,1,144,1,1,0,0,34,39,0,1;8903=h,1,898,4.5,1,0,0,38,43,0,0;
8905=d,1,68,0.9,1,0,0,46,52,0,0;8910=h,0,0,0,1,1,284,40,45,0,0;8918=h,2,129,0.7,5,0,0,40,46,10,0;
8921=d,1,8,0.5,1,2,12,4,9,0,0;8924=d,1,13,0.8,1,2,24,10,15,0,0;8925=d,1,22,1,1,2,36,16,21,0,0;
8926=d,1,32,1.5,1,2,52,22,27,0,0;8927=d,1,47,1.5,1,2,76,28,33,0,0;8928=d,1,59,1.6,1,2,92,34,39,0,0;
8929=d,1,73,1.7,1,2,124,40,45,0,0;8936=h,1,87,1.8,1,2,91,12,17,0,0;8938=h,1,164,2.5,1,2,154,18,23,0,0;
8939=h,1,235,3.1,1,2,224,24,29,0,0;8940=h,1,311,3.6,1,2,294,30,35,0,0;8941=h,1,394,4.1,1,2,364,36,41,0,0;
8949=d,1,154,2.1,1,0,0,26,32,0,0;8950=d,1,201,2.2,1,0,0,34,40,0,0;8951=d,1,277,2.5,1,0,0,42,48,0,0;
9472=h,1,249,2.2,1,0,0,26,31,0,0;9473=h,1,312,2.5,1,0,0,32,37,0,0;9474=h,1,383,2.8,1,0,0,38,43,0,0;
9750=h,1,504,4.7,1,2,476,42,47,0,0;9758=h,1,1173,5.2,1,0,0,44,49,0,0;9833=d,1,91,2.7,1,2,156,46,51,0,0;
9834=d,1,111,2.1,1,2,196,52,57,0,0;9835=d,1,135,2.3,1,2,240,58,63,0,0;9839=h,0,0,0,1,1,376,46,51,0,0;
9840=h,0,0,0,1,1,496,52,57,0,0;9841=h,0,0,0,1,1,644,58,63,0,0;9852=d,0,0,0,1,1,168,48,0,0,0;
9853=d,0,0,0,1,1,234,58,0,0,0;9856=h,1,645,5.3,1,2,616,48,53,0,0;9857=h,1,817,6,1,2,791,54,59,0,0;
9858=h,1,1021,6.8,1,2,994,60,65,0,0;9862=h,2,196,0.9,5,0,0,50,56,10,0;9863=h,2,285,1,5,0,0,60,66,10,0;
9875=d,1,372,3,1,0,0,50,56,0,0;9876=d,1,471,3.2,1,0,0,58,64,0,0;9888=h,1,1516,5.9,1,0,0,50,55,0,0;
9889=h,1,1920,6.6,1,0,0,56,61,0,0;9912=d,1,91,1,1,0,0,54,60,0,0;10148=d,1,266,2.5,1,2,32,42,46,0,0;
10149=d,1,339,2.7,1,2,40,48,52,0,0;10150=d,1,423,3.1,1,2,48,54,58,0,0;10151=d,1,510,3.4,1,2,56,60,64,0,0;
10159=d,1,204,1.2,1,0,0,42,47,0,1;10160=d,1,267,1.3,1,0,0,50,55,0,1;10161=d,1,340,1.5,1,0,0,58,63,0,1;
10179=d,1,244,2.3,1,0,0,44,48,0,1;10180=d,1,308,2.6,1,0,0,50,54,0,1;10181=d,1,386,2.9,1,0,0,56,60,0,1;
10185=d,0,0,0,1,1,696,44,49,8,1;10186=d,0,0,0,1,1,912,52,57,8,1;10187=d,0,0,0,1,1,1168,60,65,8,1;
10197=d,1,361,2.8,1,0,0,46,51,0,0;10199=d,1,477,3.3,1,0,0,54,59,0,0;10201=d,1,183,1.1,1,0,0,46,51,0,0;
10202=d,1,242,1.3,1,0,0,54,59,0,0;10205=d,1,130,1.6,1,0,0,46,50,0,0;10206=d,1,168,1.7,1,0,0,52,56,0,0;
10207=d,1,199,1.9,1,0,0,58,62,0,0;10211=d,1,147,0.9,5,0,0,48,52,5,0;10212=d,1,193,1,5,0,0,56,60,5,0;
10215=d,1,325,1.5,1,2,256,48,53,0,1;10216=d,1,417,1.7,1,2,332,56,61,0,1;10223=a,1,768,0,1,0,0,50,0,0,0;
10225=a,1,913,0,1,0,0,60,0,0,0;10230=d,1,73,0.5,1,0,0,54,59,0,1;10312=d,1,291,2.4,1,0,0,44,49,0,0;
10313=d,1,384,2.8,1,0,0,52,57,0,0;10314=d,1,502,3.2,1,0,0,60,65,0,0;10318=d,1,533,1.9,1,0,0,60,64,0,0;
10328=h,1,899,4.6,1,0,0,46,51,0,0;10329=h,1,1217,5.2,1,0,0,54,59,0,0;10391=d,1,194,1,1,0,0,38,43,0,0;
10392=d,1,240,1.5,1,0,0,44,49,0,0;10395=h,1,972,4.7,1,0,0,48,53,0,0;10396=h,1,1344,5.5,1,0,0,56,61,0,0;
10412=d,1,242,1.3,1,0,0,36,41,0,0;10413=d,1,383,1.6,1,0,0,48,53,0,0;10414=d,1,531,3.4,1,0,0,60,65,0,0;
10447=d,1,164,1.4,1,2,168,40,45,0,0;10448=d,1,245,1.7,1,2,256,52,57,0,0;10466=h,1,426,3,1,0,0,44,49,0,0;
10467=h,1,608,3.6,1,0,0,52,57,0,0;10468=h,1,820,4.2,1,0,0,60,65,0,0;10472=d,1,355,1.5,1,0,0,46,51,0,0;
10473=d,1,506,1.8,1,0,0,58,63,0,0;10605=d,1,510,3.3,1,0,0,56,61,0,0;10622=h,1,335,2.8,1,0,0,46,51,0,0;
10623=h,1,490,3.3,1,0,0,54,59,0,0;10797=d,0,0,0,1,1,162,10,16,6,0;10892=d,0,0,0,1,1,426,42,0,0,0;
10893=d,0,0,0,1,1,582,50,0,0,0;10894=d,0,0,0,1,1,762,58,0,0,0;10898=a,1,564,3.6,1,0,0,42,47,0,0;
10899=a,1,680,3.9,1,0,0,48,53,0,0;10900=a,1,801,4.2,1,0,0,54,59,0,0;10901=a,1,928,4.3,1,0,0,60,65,0,0;
10915=h,1,507,3.3,1,0,0,44,49,0,0;10916=h,1,644,3.7,1,0,0,50,55,0,0;10917=h,1,825,4.2,1,0,0,56,61,0,0;
10927=h,0,0,0,1,1,370,44,49,0,0;10928=h,0,0,0,1,1,510,50,55,0,0;10929=h,0,0,0,1,1,670,56,61,0,0;
10933=d,1,126,1.1,1,0,0,46,51,0,0;10934=d,1,170,1.3,1,0,0,54,59,0,0;10945=d,1,324,2.1,1,0,0,46,51,0,0;
10946=d,1,405,2.4,1,0,0,52,57,0,0;10947=d,1,485,2.6,1,0,0,58,63,0,0;10960=h,1,401,1.3,1,0,0,50,59,0,0;
10961=h,1,583,1.5,1,0,0,60,69,0,0;10963=h,1,1099,5.8,1,0,0,46,51,0,0;10964=h,1,1403,6.6,1,0,0,52,57,0,0;
10965=h,1,1782,7.5,1,0,0,58,63,0,0;11113=d,1,163,1,1,0,0,30,36,0,0;11366=d,1,122,1.7,1,2,44,20,24,0,0;
11659=d,1,141,1.4,1,0,0,44,49,0,0;11660=d,1,191,1.6,1,0,0,52,57,0,0;11661=d,1,251,1.8,1,0,0,60,65,0,0;
11665=d,1,72,1.6,1,2,125,40,45,0,1;11667=d,1,106,1.9,1,2,190,50,55,0,1;11668=d,1,146,2.3,1,2,260,60,65,0,1;
11671=d,0,0,0,1,1,240,44,49,0,0;11672=d,0,0,0,1,1,342,54,59,0,0;11675=d,0,0,0,1,1,420,52,0,15,0;
11677=d,0,0,0,1,1,596,46,51,8,1;11678=d,0,0,0,1,1,880,58,63,8,1;11683=d,1,137,0.5,15,0,0,42,52,15,0;
11684=d,1,206,0.7,15,0,0,54,64,15,0;11699=d,1,43,0,5,0,0,46,51,5,0;11700=d,1,51,0,5,0,0,54,59,5,0;
11711=d,0,0,0,1,1,252,38,0,0,0;11712=d,0,0,0,1,1,396,48,0,0,0;11713=d,0,0,0,1,1,552,58,0,0,0;
11739=a,1,470,0,1,0,0,0,0,0,0;11740=a,1,675,0,1,0,0,0,0,0,0;12505=d,1,149,1.9,1,2,56,24,30,0,0;
12522=d,1,212,2.3,1,2,76,30,36,0,0;12523=d,1,272,2.7,1,2,100,36,42,0,0;12524=d,1,345,3,1,2,124,42,48,0,0;
12525=d,1,437,3.3,1,2,152,48,54,0,0;12526=d,1,534,3.8,1,2,184,54,60,0,0;13018=d,1,212,1.2,1,0,0,36,42,0,0;
13019=d,1,293,1.4,1,0,0,44,50,0,0;13020=d,1,389,1.6,1,0,0,52,58,0,0;13021=d,1,493,1.9,1,0,0,60,66,0,0;
13542=h,1,177.5,0,5,0,0,44,0,5,0;13543=h,1,236.25,0,5,0,0,52,0,5,0;13544=h,1,306.25,0,5,0,0,60,0,5,0;
13549=d,0,0,0,1,1,35,10,0,0,0;13550=d,0,0,0,1,1,70,18,0,0,0;13551=d,0,0,0,1,1,130,26,0,0,0;
13552=d,0,0,0,1,1,200,34,0,0,0;13553=d,0,0,0,1,1,290,42,0,0,0;13554=d,0,0,0,1,1,375,50,0,0,0;
13555=d,0,0,0,1,1,500,58,0,0,0;13795=d,0,0,0,1,1,105,16,22,0,0;13813=d,1,115,0.8,1,2,150,34,40,0,0;
14267=d,1,25,0,1,0,0,38,0,0,0;14268=d,1,50,0,1,0,0,60,0,0,0;14281=d,1,25,0,1,0,0,12,0,0,0;
14282=d,1,35,0,1,0,0,20,0,0,0;14283=d,1,60,0,1,0,0,28,0,0,0;14284=d,1,84,0,1,0,0,36,0,0,0;
14285=d,1,122,0,1,0,0,44,0,0,0;14286=d,1,154,0,1,0,0,52,0,0,0;14287=d,1,196,0,1,0,0,60,0,0,0;
14294=d,1,91,0,6,0,0,50,0,6,0;14295=d,1,112,0,6,0,0,58,0,6,0;14302=d,0,0,0,1,1,215,26,32,0,0;
14303=d,0,0,0,1,1,340,36,42,0,0;14304=d,0,0,0,1,1,510,46,52,0,0;14305=d,0,0,0,1,1,690,56,62,0,0;
14316=d,1,163,1,1,2,240,44,50,0,0;14317=d,1,229,1.2,1,2,330,54,60,0,0;14914=d,1,54,1.3,1,2,20,20,24,0,0;
15207=d,1,295,1.6,1,0,0,50,55,0,0;15208=d,1,353,2.1,1,0,0,56,61,0,0;15261=d,1,208,2,1,2,75,60,66,0,0;
15262=d,1,63,1.4,1,2,25,24,30,0,0;15263=d,1,80,1.5,1,2,30,30,36,0,0;15264=d,1,92,1.5,1,2,35,36,42,0,0;
15265=d,1,106,1.5,1,2,45,42,48,0,0;15266=d,1,139,1.7,1,2,50,48,54,0,0;15267=d,1,173,1.9,1,2,65,54,60,0,0;
15407=d,0,0,0,1,1,63,20,28,3,0;16914=d,1,68,0.2,10,0,0,40,46,10,0;17311=d,0,0,0,1,1,102,28,36,3,0;
17312=d,0,0,0,1,1,153,36,44,3,0;17313=d,0,0,0,1,1,225,44,52,3,0;17314=d,0,0,0,1,1,294,52,60,3,0;
17401=d,1,98,0.2,10,0,0,50,56,10,0;17402=d,1,132,0.3,10,0,0,60,66,10,0;17877=d,1,66,0.9,1,0,0,20,24,0,0;
17919=d,1,33,0.7,1,0,0,26,32,0,0;17920=d,1,44,0.8,1,0,0,34,40,0,0;17921=d,1,62,0.9,1,0,0,42,48,0,0;
17922=d,1,85,1,1,0,0,50,56,0,0;17923=d,1,114,1.2,1,0,0,58,64,0,0;17924=d,1,431,1.9,1,0,0,56,62,0,0;
17925=d,2,359,2.6,1,0,0,50,56,0,0;17926=d,2,454,3,1,0,0,58,64,0,0;17962=d,1,146,1,1,0,0,40,46,0,0;
18265=d,1,11,0,10,0,0,30,38,0,0;18807=d,0,0,0,1,1,390,60,68,3,0;18809=d,1,647,5.1,1,2,212,60,66,0,0;
18867=d,1,80,1,1,0,0,24,30,0,0;18868=d,1,118,1.3,1,0,0,32,38,0,0;18869=d,1,148,1.3,1,0,0,40,46,0,0;
18870=d,1,203,1.6,1,0,0,48,54,0,0;18871=d,1,266,1.8,1,0,0,56,62,0,0;18879=d,1,19,0,10,0,0,38,48,0,0;
18880=d,1,29,0,10,0,0,48,58,0,0;18881=d,1,41,0,10,0,0,58,68,0,0;18930=d,1,194,1.1,1,0,0,48,54,0,0;
18931=d,1,239,1.2,1,0,0,54,60,0,0;18932=d,1,282,1.3,1,0,0,60,66,0,0;19276=d,0,0,0,1,1,232,28,0,0,0;
19277=d,0,0,0,1,1,344,36,0,0,0;19278=d,0,0,0,1,1,488,44,0,0,0;19279=d,0,0,0,1,1,656,52,0,0,0;
19280=d,0,0,0,1,1,848,60,0,0,0;19296=d,0,0,0,1,1,300,18,24,6,0;19299=d,0,0,0,1,1,528,26,32,6,0;
19302=d,0,0,0,1,1,762,34,40,6,0;19303=d,0,0,0,1,1,1068,42,48,6,0;19304=d,0,0,0,1,1,1440,50,56,6,0;
19305=d,0,0,0,1,1,1800,58,64,6,0;19750=h,1,46,1,1,0,0,20,25,0,0;19939=h,1,66,1.3,1,0,0,26,31,0,0;
19940=h,1,101,1.6,1,0,0,34,39,0,0;19941=h,1,151,1.9,1,0,0,42,47,0,0;19942=h,1,223,2.2,1,0,0,50,55,0,0;
19943=h,1,303,2.6,1,0,0,58,63,0,0;20116=d,0,0,0,1,1,24,30,0,0,1;20922=d,0,0,0,1,1,48,40,0,0,1;
20923=d,0,0,0,1,1,64,50,0,0,1;20924=d,0,0,0,1,1,96,60,0,0,1;24239=d,1,498,3.1,1,0,0,60,65,0,0;
24274=d,1,388,2.7,1,0,0,52,57,0,0;24275=d,1,288,2.4,1,0,0,44,49,0,0;24974=d,0,0,0,1,2,90,30,0,0,0;
24975=d,0,0,0,1,2,120,40,0,0,0;24976=d,0,0,0,1,2,150,50,0,0,0;24977=d,0,0,0,1,2,186,60,0,0,0;
25292=h,1,1580,5.8,1,0,0,60,65,0,0;25295=d,0,0,0,1,1,675,60,0,0,0;25297=h,1,2332,7.3,1,0,0,60,65,0,0;
25298=d,1,533,3.4,1,0,0,60,66,0,0;25299=h,0,0,0,1,1,776,60,65,0,0;25304=d,1,475,3.2,1,0,0,60,64,0,1;
25306=d,1,546,3.4,1,2,60,60,64,0,0;25307=d,1,268,1.9,1,0,0,60,65,0,0;25309=d,1,158,2.3,1,2,275,60,65,0,1;
25311=d,0,0,0,1,1,438,60,65,0,0;25314=h,1,1960,8.1,1,0,0,60,65,0,0;25315=h,0,0,0,1,1,830,60,65,0,0;
25316=h,1,649,1.6,1,0,0,60,69,0,0;25345=d,1,236,1.1,5,0,0,56,60,5,0;25357=h,1,1615,5.5,1,0,0,60,65,0,0;
26573=d,0,0,0,1,1,16,20,0,0,1;28610=a,1,920,0,1,0,0,0,0,0,0;29228=d,1,292,3.8,1,2,320,60,67,0,0;
400574=d,1,36,0.6,1,0,0,20,28,0,0;400616=d,1,115,1.4,1,0,0,0,27,0,0;400618=d,1,28,0.6,1,0,0,0,11,0,0;
400619=d,1,64,1,1,0,0,0,19,0,0;400620=d,1,185,1.8,1,0,0,0,35,0,0;400621=d,1,266,2.2,1,0,0,0,43,0,0;
400622=d,1,363,2.6,1,0,0,0,51,0,0;400623=d,1,470,3,1,0,0,0,59,0,0;400640=d,1,36,0.4,1,0,0,28,32,0,0;
401502=d,1,100,1.3,1,3,27,40,48,0,0;403677=d,1,10,0,15,0,0,0,19,0,0;403685=d,1,17,0,15,0,0,0,27,0,0;
403686=d,1,29,0,15,0,0,0,35,0,0;403687=d,1,41,0,15,0,0,0,43,0,0;403688=d,1,55,0,15,0,0,0,51,0,0;
403689=d,1,71,0,15,0,0,0,59,0,0;403835=d,2,4,0.13,1,0,0,0,5,0,0;403839=d,2,8,0.2,1,0,0,0,11,0,0;
403840=d,2,17,0.3,1,0,0,0,17,0,0;403841=d,2,30,0.4,1,0,0,0,25,0,0;403842=d,2,50,0.53,1,0,0,0,33,0,0;
403843=d,2,72,0.63,1,0,0,0,41,0,0;403844=d,2,99,0.77,1,0,0,0,49,0,0;403848=d,2,127,0.87,1,0,0,0,57,0,0;
403851=d,2,160,1,1,0,0,0,65,0,0;403852=d,2,170,1.03,1,0,0,0,65,0,0;408120=h,0,0,0,1,1,280,40,48,0,0;
408341=d,1,33,0.4,1,0,0,12,0,0,0;408342=d,1,55,0.6,1,0,0,22,0,0,0;408343=d,1,130,0.9,1,0,0,32,0,0,0;
408344=d,1,179,1.1,1,0,0,42,0,0,0;408345=d,1,239,1.3,1,0,0,52,0,0,0;408521=h,0,0,0,1,1,445,40,48,0,0;
412758=d,1,97,1.1,1,0,0,40,49,0,0;415068=d,1,90,1.2,1,0,0,0,25,0,0;415069=d,1,162,1.6,1,0,0,0,33,0,0;
415070=d,1,231,2,1,0,0,0,41,0,0;415071=d,1,323,2.4,1,0,0,0,49,0,0;415072=d,1,416,2.8,1,0,0,0,57,0,0;
415073=d,1,534,3.2,1,0,0,0,65,0,0;425268=h,0,0,0,1,1,45,0,13,0,0;425269=h,0,0,0,1,1,100,0,19,0,0;
425270=h,0,0,0,1,1,175,0,25,0,0;425271=h,0,0,0,1,1,245,0,31,0,0;425272=h,0,0,0,1,1,315,0,37,0,0;
425273=h,0,0,0,1,1,400,0,43,0,0;425274=h,0,0,0,1,1,510,0,49,0,0;425275=h,0,0,0,1,1,650,0,55,0,0;
425276=h,0,0,0,1,1,810,0,61,0,0;425277=h,0,0,0,1,1,970,0,65,0,0;1237312=d,1,182,1.7,1,3,39,50,58,0,0;
1237313=d,1,292,2.1,1,3,57,60,68,0,0;1238214=h,0,0,0,1,1,420,50,58,0,0;1238215=h,0,0,0,1,1,679,60,68,0,0;
1239242=h,0,0,0,1,1,575,50,58,0,0;1239243=h,0,0,0,1,1,805,60,68,0,0;1239696=d,1,89,0.9,1,0,0,30,38,0,0;
1239697=d,1,115,1.1,1,0,0,40,48,0,0;1239699=d,1,192,1.5,1,0,0,50,58,0,0;1239700=d,1,269,1.8,1,0,0,60,68,0,0;
1240044=d,1,45,0.5,1,0,0,34,40,0,0;1240045=d,1,79,0.7,1,0,0,42,48,0,0;1240046=d,1,98,0.7,1,0,0,48,56,0,0;
1240047=d,1,145,0.9,1,0,0,56,64,0,0;1277331=d,1,46,0,1,0,0,20,29,0,0;1277332=d,1,93,0,1,0,0,30,39,0,0;
1277333=d,1,140,0,1,0,0,40,49,0,0;1277334=d,1,214,0,1,0,0,50,59,0,0;1277335=d,1,289,0,1,0,0,60,69,0,0;
1293812=d,1,145,1.3,1,0,0,50,59,0,0;1293813=d,1,217,1.4,1,0,0,60,69,0,0;1293817=d,1,95,0.9,1,0,0,25,30,0,0;
1293818=d,1,122,0.9,1,0,0,32,38,0,0;1312002=d,1,28,0.35,1,0,0,20,26,0,0;1316697=d,2,25.2,1.75,6,0,0,40,60,6,0;
1326079=d,1,143,1.7,1,0,0,25,35,0,0;
]]
-- END SPELLS
