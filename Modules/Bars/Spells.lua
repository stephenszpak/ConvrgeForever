-- Bars & macros: spells on no bar, new ranks, new spells (page spells).
--
--   B.Casts(body, fn)     every spell or item a macro casts: fn(name, rank text or nil, from, to, line's
--                         command); from and to are where "Name(Rank 3)" is in the body
--   B.SlotName(slot)      "Bar 2, button 3"
--   B.OnBars()            what the bars hold: { ids = { [spellID] = true }, names = { [base] = true } },
--                         macros, stances and flyouts included
--   B.MissingSpells(all)  spells of your book on no bar (all: every rank counts by itself)
--   B.RankPlan(news)      what a new rank would replace (see there)
--   B.ApplyRanks(plan)    replaces it; the change before it can be put back with B.UndoRanks()
--   B.NewsPlan(news)      B.RankPlan(news), without macros if the New ranks card leaves them out
--   B.PutRanks(plan)      B.ApplyRanks and B.UndoRanks, saying in chat what changed (PutRanks returns
--   B.PutBack()           in how many places)
--   B.OpenRanks()         the window of lower ranks on the bars
--   B.ForgetKept()        nothing is kept on purpose any more; how many things were
--   B.Grab(id)            a spell onto the cursor from a click or drag, or off it again
--   B.Offered(news)       set by the "You just learned" window (Modules/Training/Learned.lua): true
--                         when it offers these ranks itself, so New ranks doesn't ask as well
--
-- Per character, in char.spells:
--   ignore[base]     left out of the list of spells on no bar
--   keep[base]       every rank of this spell stays where it is
--   keepSlot[slot]   = spell ID: that rank stays in that slot, for as long as it's there
--   undo             { slots = { { slot, from, to } }, macros = { { name, char, old, new } } }

local _, CF = ...
local B, W, Plain = CF.Bars, CF.W, CF.Plain
local M = CF.modules.bars

local function Say(msg) CF.Print(msg, "Bars & macros") end

local function Store()
    local s = M.char.spells or {}
    M.char.spells = s
    s.ignore, s.keep, s.keepSlot = s.ignore or {}, s.keep or {}, s.keepSlot or {}
    return s
end

---------------------------------------------------------------------------
-- Reading macros
---------------------------------------------------------------------------
-- The commands that cast, in the client's language too.
local casting
local function Casting(cmd)
    if cmd:sub(1, 1) == "#" then return true end
    if not casting then
        casting = { ["/cast"] = true, ["/use"] = true, ["/castsequence"] = true, ["/castrandom"] = true, ["/userandom"] = true }
        for _, name in ipairs({ "CAST", "USE", "CASTSEQUENCE", "CASTRANDOM", "USERANDOM" }) do
            for i = 1, 9 do
                local s = _G["SLASH_" .. name .. i]
                if type(s) == "string" then casting[s:lower()] = true end
            end
        end
    end
    return casting[cmd]
end

function B.Casts(body, fn)
    local at = 1
    while at <= #body do
        local stop = body:find("\n", at, true) or #body + 1
        local cmd, p = body:sub(at, stop - 1):match("^%s*([/#]%S+)%s+()")
        cmd = cmd and cmd:lower()
        if cmd and Casting(cmd) then
            p = at + p - 1
            while p < stop do
                -- In front of a name: spaces, [conditions], reset=..., and ! for "don't switch it off"
                local next_ = body:match("^[%s,;!]+()", p) or body:match("^%b[]()", p) or body:match("^reset=%S+()", p)
                if next_ then
                    p = next_
                else
                    local last = (body:find("[,;\n]", p) or #body + 1) - 1
                    local text = strtrim(body:sub(p, last))
                    if text ~= "" then
                        -- "(Rank 3)" is a rank, "(Feral)" is part of the name, and "()" says nothing
                        local name, rank = text:match("^(.*%S)%s*%(([^()]*%d[^()]*)%)$")
                        name = name or text:match("^(.*%S)%s*%(%)$") or text
                        fn(name, rank, p, p + #text - 1, cmd)
                    end
                    p = last + 2
                end
            end
        end
        at = stop + 1
    end
end

local function RankText(id)
    local s = id and C_Spell and C_Spell.GetSpellSubtext and Plain(C_Spell.GetSpellSubtext(id))
    return s and s ~= "" and s or nil
end

---------------------------------------------------------------------------
-- What's on the bars
---------------------------------------------------------------------------
-- Which button a slot is, numbered as in the game's options. The slots of the first bar's
-- other pages and of stances come between them.
local BARS = { [1] = 1, [6] = 2, [5] = 3, [3] = 4, [4] = 5, [13] = 6, [14] = 7, [15] = 8 }
function B.SlotName(slot)
    local page, button = math.floor((slot - 1) / 12) + 1, (slot - 1) % 12 + 1
    local bar = BARS[page] and "Bar " .. BARS[page] or page == 2 and "Bar 1, page 2"
        or page >= 7 and page <= 10 and "Stance bar " .. page - 6 or "Page " .. page
    return bar .. ", button " .. button
end

-- The text of the macro in a slot. Its number can't be trusted: a macro that shows a spell
-- may give that spell's ID instead.
local function MacroBody(slot, a)
    local get = C_ActionBar and C_ActionBar.GetActionText
    local name = get and Plain(get(slot))
    if name and name ~= "" then return (select(3, B.FindMacro(name))) end
    if a.sub ~= "spell" and a.sub ~= "item" and a.id then return (select(3, GetMacroInfo(a.id))) end
end

function B.OnBars()
    local ids, names, book = {}, {}, {}
    for _, s in ipairs(B.Spells()) do
        local base = s.name:lower()
        local best = book[base]
        if not best or (s.rank or 0) > (best.rank or 0) then book[base] = s end
    end
    local function Add(id)
        id = Plain(id)
        if type(id) ~= "number" or id <= 0 then return end
        ids[id] = true
        local base = B.Base(id)
        if base then names[base] = true end
    end
    local function InMacro(name, rank, _, _, cmd)
        if cmd:sub(1, 1) == "#" then return end     -- only shows it
        local id = tonumber(name)
        if id then return id > 19 and Add(id) end       -- up to 19 it's something you wear
        name = name:lower()
        names[name] = true
        if rank then ids[name .. "(" .. rank:lower() .. ")"] = true
        elseif book[name] then ids[book[name].id] = true end        -- no rank: the highest
    end
    for slot = 1, B.SLOTS do
        local a = B.Action(slot)
        if a and a.kind == "spell" then
            Add(a.id)
        elseif a and a.kind == "macro" then
            if a.sub == "spell" then Add(a.id) end
            local body = MacroBody(slot, a)
            if body then B.Casts(body, InMacro) end
        elseif a and a.kind == "flyout" and a.id and GetFlyoutInfo and GetFlyoutSlotInfo then
            for i = 1, Plain(select(3, GetFlyoutInfo(a.id))) or 0 do Add((GetFlyoutSlotInfo(a.id, i))) end
        end
    end
    for i = 1, GetNumShapeshiftForms and Plain(GetNumShapeshiftForms()) or 0 do
        Add((select(4, GetShapeshiftFormInfo(i))))
    end
    return { ids = ids, names = names }
end

function B.MissingSpells(all)
    local on, best, out = B.OnBars(), {}, {}
    local book = B.Spells()
    for _, s in ipairs(book) do
        local base = s.name:lower()
        if not best[base] or (s.rank or 0) > (best[base].rank or 0) then best[base] = s end
    end
    local seen = {}
    for _, s in ipairs(book) do
        local base = s.name:lower()
        if not s.passive and not s.offSpec and not seen[s.id] then
            seen[s.id] = true
            local there
            if all then
                local text = RankText(s.id)
                there = on.ids[s.id] or text and on.ids[base .. "(" .. text:lower() .. ")"]
            else
                there = on.names[base] or best[base] ~= s
            end
            if not there then out[#out + 1] = s end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- Picking up and placing
---------------------------------------------------------------------------
local function Held(id)
    local kind, _, _, spell = GetCursorInfo()
    return kind == "spell" and spell == id
end

-- Puts exactly that rank on the cursor, or nothing.
local function PickUp(id)
    if C_Spell and C_Spell.PickupSpell then pcall(C_Spell.PickupSpell, id) end
    if Held(id) then return true end
    ClearCursor()
    for _, s in ipairs(B.Spells()) do
        if s.id == id and C_SpellBook.PickupSpellBookItem then
            pcall(C_SpellBook.PickupSpellBookItem, s.slot, Enum.SpellBookSpellBank.Player)
            if Held(id) then return true end
            ClearCursor()
        end
    end
end

local function SpellIn(slot)
    local a = B.Action(slot)
    return a and a.kind == "spell" and a.id or nil
end

-- One spell for another, only while the slot still holds the first.
local function Swap(slot, from, to)
    if SpellIn(slot) ~= from or not PickUp(to) then return false end
    pcall(PlaceAction, slot)
    ClearCursor()
    return SpellIn(slot) == to
end

---------------------------------------------------------------------------
-- New ranks
---------------------------------------------------------------------------
local pushed = {}       -- [spellID] = slot: copies the game put on a bar by itself this session

-- Each spell with ranks: base -> { its book entries, lowest rank first }
local function Families()
    local fam = {}
    for _, s in ipairs(B.Spells()) do
        if s.rank and not s.passive then
            local base = s.name:lower()
            fam[base] = fam[base] or {}
            table.insert(fam[base], s)
        end
    end
    for _, list in pairs(fam) do table.sort(list, function(a, b) return a.rank < b.rank end) end
    return fam
end

-- news = { [spellID] = true }: only what those replace, which is the rank that was your highest
-- until then; a lower one was already there on purpose. Without news: every slot with a lower
-- rank, each with why it stays (`why`), if it does.
-- { slots = { { slot, from, to, why } }, macros = { { name, char, old, new } }, skipped = { macro names } }
-- from and to are entries of B.Spells().
function B.RankPlan(news)
    local char, fam, holds = Store(), Families(), {}
    local family = {}
    for base, list in pairs(fam) do for _, s in ipairs(list) do family[s.id] = { base = base, spell = s } end end
    for slot = 1, B.SLOTS do
        local id = SpellIn(slot)
        local e = id and family[id]
        if e and not (news and pushed[id] == slot) then
            holds[e.base] = holds[e.base] or {}
            table.insert(holds[e.base], { slot = slot, spell = e.spell })
        end
    end
    local plan, change = { slots = {}, macros = {}, skipped = {} }, {}
    for base, list in pairs(fam) do
        local top, before = list[#list], nil
        for _, s in ipairs(list) do if news and not news[s.id] then before = s end end
        if not news or news[top.id] and before and before.rank < top.rank and not char.keep[base] then
            change[base] = news and { before = before, top = top } or nil
            local highest = 0
            for _, h in ipairs(holds[base] or {}) do highest = math.max(highest, h.spell.rank) end
            for _, h in ipairs(holds[base] or {}) do
                local why = char.keep[base] and "spell" or char.keepSlot[h.slot] == h.spell.id and "slot"
                    or h.spell.rank < highest and "beside" or nil
                if h.spell.rank < top.rank and (not news or not why and h.spell.rank == before.rank and highest == before.rank) then
                    plan.slots[#plan.slots + 1] = { slot = h.slot, from = h.spell, to = top, why = why }
                end
            end
        end
    end
    table.sort(plan.slots, function(a, b) return a.slot < b.slot end)
    if not next(change) then return plan end

    local account = B.MacroLimits()
    local nAccount, nChar = GetNumMacros()
    local count = {}
    local function Each(fn)
        for i = 1, nAccount or 0 do fn(i, false) end
        for i = account + 1, account + (nChar or 0) do fn(i, true) end
    end
    local function Key(name, own) return (own and "c:" or "a:") .. name end
    Each(function(i, own)
        local name = GetMacroInfo(i)
        if name then count[Key(name, own)] = (count[Key(name, own)] or 0) + 1 end
    end)
    Each(function(i, own)
        local name, _, body = GetMacroInfo(i)
        if not name or not body then return end
        local edits, hasTop = {}, {}
        B.Casts(body, function(spell, rank, from, to)
            local c = rank and change[spell:lower()]
            local was, now = c and RankText(c.before.id), c and RankText(c.top.id)
            if not (was and now) then return end
            if rank:lower() == now:lower() then hasTop[c] = true
            elseif rank:lower() == was:lower() then
                -- Only the rank changes; the name stays as it was typed.
                edits[#edits + 1] = { c = c, from = to - #rank, to = to - 1, text = now }
            end
        end)
        local new, any = body, false
        for n = #edits, 1, -1 do
            local e = edits[n]
            if not hasTop[e.c] then new, any = new:sub(1, e.from - 1) .. e.text .. new:sub(e.to + 1), true end
        end
        if not any then return end
        if #new > B.MACRO_MAX or #name > B.NAME_MAX or count[Key(name, own)] > 1 then
            plan.skipped[#plan.skipped + 1] = name
        else
            plan.macros[#plan.macros + 1] = { name = name, char = own, old = body, new = new }
        end
    end)
    return plan
end

-- Writes a macro that may be the player's, without making it one of ours.
local function Rewrite(m, from, to)
    local _, _, body = B.FindMacro(m.name, m.char)
    if body ~= from then return false end
    local ours = m.char and M.char.macros or M.db.macros
    local record = ours[m.name]
    local ok = B.WriteMacro({ name = m.name, body = to, char = m.char }, true)
    -- One of ours that the player had changed still counts as changed.
    if record == nil or strtrim(record) ~= strtrim(from) then ours[m.name] = record end
    return ok and true or false
end

-- Returns how many slots and macros changed, and what couldn't be, in words.
function B.ApplyRanks(plan)
    local slots, macros, problems, undo = 0, 0, {}, { slots = {}, macros = {} }
    local char = Store()
    local before = char.undo
    char.undo = undo        -- filled before each change
    for _, s in ipairs(plan.slots) do
        if not s.why then
            undo.slots[#undo.slots + 1] = { slot = s.slot, from = s.from.id, to = s.to.id }
            if Swap(s.slot, s.from.id, s.to.id) then
                slots = slots + 1
            else
                table.remove(undo.slots)
                problems[#problems + 1] = ("%s (%s)"):format(s.from.name, B.SlotName(s.slot))
            end
        end
    end
    for _, m in ipairs(plan.macros) do
        undo.macros[#undo.macros + 1] = { name = m.name, char = m.char, old = m.old, new = m.new }
        if Rewrite(m, m.old, m.new) then
            macros = macros + 1
        else
            table.remove(undo.macros)
            problems[#problems + 1] = "macro " .. m.name
        end
    end
    for _, name in ipairs(plan.skipped) do problems[#problems + 1] = "macro " .. name end
    if slots + macros == 0 then char.undo = before end
    return slots, macros, problems
end

function B.UndoRanks()
    local ready, why = B.Ready()
    if not ready then return nil, why end
    local char = Store()
    local u = char.undo
    if not u then return nil, "nothing to put back" end
    local done, left = 0, {}
    for _, s in ipairs(u.slots) do
        if Swap(s.slot, s.to, s.from) then done = done + 1 else left[#left + 1] = B.SlotName(s.slot) end
    end
    for _, m in ipairs(u.macros) do
        if Rewrite(m, m.new, m.old) then done = done + 1 else left[#left + 1] = "macro " .. m.name end
    end
    char.undo = nil
    return done, left
end

local function Places(slots, macros)
    local t = {}
    if slots > 0 then t[#t + 1] = slots == 1 and "1 button" or slots .. " buttons" end
    if macros > 0 then t[#t + 1] = macros == 1 and "1 macro" or macros .. " macros" end
    return table.concat(t, " and ")
end

local function Report(slots, macros, problems)
    if slots + macros > 0 then
        Say("new ranks are on " .. Places(slots, macros) .. ". \"Put the last change back\" on the New ranks card undoes it.")
    end
    if #problems > 0 then Say("left as they were: " .. table.concat(problems, ", ") .. ".") end
end

local function Undo()
    local done, left = B.UndoRanks()
    if not done then return Say(left .. ".") end
    Say(done == 1 and "put 1 place back." or ("put %d places back."):format(done))
    if #left > 0 then Say("changed since, so left alone: " .. table.concat(left, ", ") .. ".") end
end

function B.PutRanks(plan)
    local slots, macros, problems = B.ApplyRanks(plan)
    Report(slots, macros, problems)
    return slots + macros
end
B.PutBack = Undo

function B.ForgetKept()
    local char, n = Store(), 0
    for _, t in ipairs({ char.keep, char.keepSlot }) do
        for k in pairs(t) do t[k] = nil; n = n + 1 end
    end
    return n
end

---------------------------------------------------------------------------
-- The window of lower ranks
---------------------------------------------------------------------------
local WHY = { slot = "Stays here", spell = "Every rank stays", beside = "Stays, a higher rank is there too" }

local function RankRows(f)
    local rows, char = {}, Store()
    for _, s in ipairs(B.RankPlan().slots) do
        local base, id = s.from.name:lower(), s.from.id
        rows[#rows + 1] = {
            cols = { B.SlotName(s.slot), s.from.name, s.from.rank, s.to.rank, s.why and WHY[s.why] or W.C(W.YELLOW, "Lower rank") },
            tip = function(tt) if tt.SetSpellByID then tt:SetSpellByID(id) end end,
            onClick = function()
                if s.why == "slot" then char.keepSlot[s.slot], char.keep[base] = nil, true
                elseif s.why == "spell" then char.keepSlot[s.slot], char.keep[base] = nil, nil
                else char.keepSlot[s.slot] = id end
                f:Refresh()
            end,
        }
    end
    return rows
end

local function RankWindow()
    return CF.modules.gear.RowWindow("LowRanks", {
        title = "Lower ranks on your bars",
        columns = { { 130 }, { 100 }, { 34, "RIGHT" }, { 34, "RIGHT" }, { 110 } },
        rows = RankRows,
        empty = "Every spell on your bars is the highest rank you know.",
        hint = "Click a row to keep that rank in that place, click again to keep every rank of the spell, and once more to undo that. Macros aren't touched here.",
        buttons = {
            { "Use the highest rank", 170, function()
                local ready, why = B.Ready()
                if not ready then return Say(why .. ".") end
                local plan = B.RankPlan()
                local n = 0
                for _, s in ipairs(plan.slots) do if not s.why then n = n + 1 end end
                if n == 0 then return Say("there's nothing to replace.") end
                Report(B.ApplyRanks(plan))
            end },
            { "Put it back", 110, Undo },
        },
    })
end

function B.OpenRanks() RankWindow():Open() end

---------------------------------------------------------------------------
-- Learning a new rank
---------------------------------------------------------------------------
function B.NewsPlan(ids)
    local plan = B.RankPlan(ids)
    if CF:Feature("bars", "newRanks"):Opt("macros") == false then plan.macros, plan.skipped = {}, {} end
    return plan
end

local news, newsAt = {}, 0

local function Settle(f)
    local learned = news
    -- The plan is worked out again each time: a lot can happen before the answer.
    local function Go()
        if not f.active then return end
        B.PutRanks(B.NewsPlan(learned))
        for id in pairs(learned) do learned[id] = nil end
    end
    B.When("newRanks", function()
        if not f.active then return end
        local plan = B.NewsPlan(learned)
        if #plan.slots + #plan.macros == 0 then
            if #plan.skipped > 0 then
                Say("these macros name an older rank and can't be changed (too long, or two share the name): "
                    .. table.concat(plan.skipped, ", ") .. ".")
            end
            return
        end
        if f:Opt("how") == "auto" then return Go() end
        if B.Offered and B.Offered(learned) then return end
        local names, seen = {}, {}
        for _, s in ipairs(plan.slots) do
            local text = ("%s %d instead of %d"):format(s.to.name, s.to.rank, s.from.rank)
            if not seen[text] then seen[text] = true; names[#names + 1] = text end
        end
        for _, m in ipairs(plan.macros) do names[#names + 1] = "macro " .. m.name end
        local more = #names - 6
        W.Confirm(("You learned new ranks. Put them on %s?\n\n%s%s"):format(Places(#plan.slots, #plan.macros),
            table.concat(names, "\n", 1, math.min(6, #names)), more > 0 and ("\nand %d more"):format(more) or ""),
            "Replace", function() B.When("newRanks", Go) end)
    end)
end

local function Pushed(id, slot)
    id, slot = Plain(id), Plain(slot)
    if type(id) == "number" and type(slot) == "number" and slot > 0 then pushed[id] = slot return id, slot end
    return type(id) == "number" and id or nil
end

CF:NewFeature("bars", {
    key = "newRanks", page = "spells", group = "Learning spells",
    label = "New ranks",
    tip = "When you learn a higher rank, it takes the place of the rank that was your highest, on your bars and in macros that name it. Lower ranks you use on purpose stay.",
    options = {
        { key = "how", kind = "choice", label = "Replace", default = "ask", choices = { { "ask", "Ask me first" }, { "auto", "By itself" } } },
        { key = "macros", label = "In macros too", default = true, tip = "Changes only the rank, in macros such as /cast Heal(Rank 2). A macro that doesn't name a rank always casts the highest." },
        { kind = "button", label = "Lower ranks on your bars", width = 200, click = B.OpenRanks,
            tip = "See each lower rank that's on a bar, and choose the ones to keep." },
        { kind = "button", label = "Put the last change back", width = 200, click = Undo },
    },
    events = {
        LEARNED_SPELL_IN_SKILL_LINE = function(f, id)
            id = Plain(id)
            if type(id) ~= "number" then return end
            -- What you said no to isn't asked about again with the next spell, a while later.
            if GetTime() - newsAt > 60 then news = {} end
            newsAt = GetTime()
            news[id] = true
            f.turn = (f.turn or 0) + 1
            local turn = f.turn
            f:After(3, function() if f.turn == turn then Settle(f) end end)
        end,
        SPELL_PUSHED_TO_ACTIONBAR = function(_, id, slot) Pushed(id, slot) end,
    },
    Disable = function() B.Forget("newRanks"); news = {} end,
})

---------------------------------------------------------------------------
-- Spells on no bar
---------------------------------------------------------------------------
local list
local function Grab(id)
    if GetCursorInfo() then return ClearCursor() end        -- a second click puts it down
    local ready, why = B.Ready()
    if not ready then return Say(why .. ".") end
    if not PickUp(id) then Say("that spell can't be picked up.") end
end
B.Grab = Grab

local function MissingRows(w)
    local f, char = CF:Feature("bars", "spellsOffBars"), Store()
    local rows = {}
    for _, s in ipairs(B.MissingSpells(f:Opt("ranks"))) do
        local base = s.name:lower()
        local ignored = char.ignore[base]
        if not ignored or w.showIgnored then
            rows[#rows + 1] = {
                cols = { ("|T%s:16|t %s"):format(tostring(s.icon or 134400), s.name), s.rank and "Rank " .. s.rank or "", ignored and "Ignored" or s.line or "" },
                r = ignored and 0.5, g = ignored and 0.5, b = ignored and 0.5,
                spell = s.id, base = base,
                tip = function(tt) if tt.SetSpellByID then tt:SetSpellByID(s.id) end end,
            }
        end
    end
    return rows
end

local function MissingWindow()
    if list then return list end
    list = CF.modules.gear.RowWindow("OffBars", {
        title = "Spells on no bar",
        columns = { { 200 }, { 60 }, { 90 } },
        rows = MissingRows,
        empty = "Every spell you know is on a bar.",
        hint = "Click or drag a spell to pick it up, then put it on a bar. Right-click ignores a spell, or brings it back. Spells in macros on your bars count as on a bar.",
        buttons = {
            { "Show or hide ignored", 170, function(w) w.showIgnored = not w.showIgnored end },
        },
    })
    for _, row in ipairs(list.list.rows) do
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:RegisterForDrag("LeftButton")
        row:SetScript("OnDragStart", function(self) if self.item and not GetCursorInfo() then Grab(self.item.spell) end end)
        row:SetScript("OnClick", function(self, button)
            local item = self.item
            if not item then return end
            if button == "RightButton" then
                local ignore = Store().ignore
                ignore[item.base] = not ignore[item.base] or nil
                list:Refresh()
            else
                Grab(item.spell)
            end
        end)
    end
    return list
end

-- Bars change in bursts, so the window follows once they're done.
local function Changed(f)
    if f.waiting or not (list and list:IsShown()) then return end
    f.waiting = true
    f:After(0.5, function() f.waiting = nil; if list:IsShown() then list:Refresh() end end)
end

local learned = {}
local function TellLearned(f)
    local ids, names, ignore = learned, {}, Store().ignore
    learned = {}
    for _, s in ipairs(B.MissingSpells(f:Opt("ranks"))) do
        if ids[s.id] and not ignore[s.name:lower()] then names[#names + 1] = s.name .. (s.rank and (" (Rank %d)"):format(s.rank) or "") end
    end
    if #names > 0 then Say("learned, but on no bar: " .. table.concat(names, ", ") .. ".") end
end

CF:NewFeature("bars", {
    key = "spellsOffBars", page = "spells", group = "Your spells",
    label = "Spells on no bar",
    tip = "A list of the spells you know that aren't on any bar, nor in a macro that's on one. Passive ones are left out.",
    options = {
        { key = "ranks", label = "Count every rank by itself", default = false, tip = "Off: a spell with any of its ranks on a bar isn't listed." },
        { key = "chat", label = "Tell me when I learn one", default = true, tip = "A line in chat after you learn a spell that isn't on a bar." },
        { kind = "button", label = "Open the list", width = 140, click = function() MissingWindow():Open() end },
    },
    events = {
        LEARNED_SPELL_IN_SKILL_LINE = function(f, id)
            id = Plain(id)
            if type(id) ~= "number" or not f:Opt("chat") then return end
            learned[id] = true
            f.turn = (f.turn or 0) + 1
            local turn = f.turn
            f:After(5, function() if f.turn == turn then TellLearned(f) end end)     -- the game may still place it
        end,
        ACTIONBAR_SLOT_CHANGED = Changed,
        SPELLS_CHANGED = Changed,
        UPDATE_MACROS = Changed,
    },
    Enable = function(f) f.waiting = nil end,
    Changed = function() if list and list:IsShown() then list:Refresh() end end,
    Disable = function() learned = {}; if list then list:Hide() end end,
})

---------------------------------------------------------------------------
-- No new spells on the bars by themselves
---------------------------------------------------------------------------
-- The setting's name on this client isn't in Blizzard's interface code, so it's used only when
-- it answers. The interface's own way to refuse a spell flying onto a bar (AbortSpellIntro) comes
-- second, and one that lands all the same is taken off, in the slot the game named.
local PUSH = "AutoPushSpellToActionBar"

local function HoldPush(f)
    CF.AfterCombat("bars.cvars.noAutoPush", function()
        local all = M.db.cvars or {}
        local mine = all.noAutoPush or {}
        if f.active then
            local now = GetCVar(PUSH)
            if now ~= nil then
                if mine[PUSH] == nil then mine[PUSH] = now end
                if now ~= "0" then SetCVar(PUSH, "0") end
            end
        elseif mine[PUSH] ~= nil then
            SetCVar(PUSH, mine[PUSH])
            mine = {}
        end
        all.noAutoPush = next(mine) and mine or nil
        M.db.cvars = next(all) and all or nil
    end)
end

-- Switched off by a profile, or with the whole module: nothing told the feature.
CF.On("PLAYER_ENTERING_WORLD", function()
    local f = CF:Feature("bars", "noAutoPush")
    if M.db and M.db.cvars and M.db.cvars.noAutoPush and not f.active then HoldPush(f) end
end)

local function TakeOff(id, slot)
    if SpellIn(slot) ~= id then return end
    PickupAction(slot)
    if not Held(id) then PlaceAction(slot) end      -- something else after all: back it goes
    ClearCursor()
    pushed[id] = nil
end

CF:NewFeature("bars", {
    key = "noAutoPush", page = "spells", group = "Learning spells",
    label = "Keep new spells off my bars",
    tip = "Stops the game putting a spell you just learned on a free button by itself. Your own setting comes back when you switch this off.",
    events = {
        SPELL_PUSHED_TO_ACTIONBAR = function(f, spell, at)
            local id, slot = Pushed(spell, at)
            if not id then return end
            if C_SpellBook and C_SpellBook.AbortSpellIntro then pcall(C_SpellBook.AbortSpellIntro, id) end
            if not slot then return end
            -- Only a slot that was free, or that the game has just filled.
            local now = B.Action(slot)
            if now and not (now.kind == "spell" and now.id == id) then return end
            f:After(2.5, function()
                B.When("push" .. slot, function() if f.active then TakeOff(id, slot) end end)
            end)
        end,
    },
    Enable = HoldPush, Disable = HoldPush,
})
