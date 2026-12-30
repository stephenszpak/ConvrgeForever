-- Bars & Macros: macros that keep themselves up to date (page macros).
--
-- Each feature keeps one macro of this character's (food can have a second one for drink). It's
-- worked out again a moment after bags, level, trinkets or the group change, and only written when
-- the text is different, through B.WriteMacro. They're ours: one that says something else is updated
-- too, and what it said is kept first. (The game saves macros apart from our settings, so after a
-- crash or on a second computer our own text can look like an edit.) Only one the player deleted, or
-- put back with "Restore mine", is left alone until they click on its card.
--
-- Per character, in char.kept[macro name]: before, after (the player's own lines), old (texts a
-- macro had before it was taken over, newest last), last (the item it used last, for its icon),
-- mine (true once the player restored their own text).
-- Spells named in an option are in char.keptSpells, since they belong to a class.

local _, CF = ...
local W, L, B, Plain = CF.W, CF.Loot, CF.Bars, CF.Plain
local M = CF.modules.bars

local KEPT = {}         -- [feature key] = { names = { ... }, Build = fn(f) }
local status = {}       -- [macro name] = { state, note }
local RefreshPage

local function Saved(name)
    local all = M.char.kept or {}
    M.char.kept = all
    all[name] = all[name] or {}
    return all[name]
end

---------------------------------------------------------------------------
-- What's in the bags
---------------------------------------------------------------------------
-- Why something in your bags isn't for a macro, or nil. Conjured things are gone at logout anyway.
local NOT_KIT = { kept = true, tool = true, quest = true, set = true, turnin = true, trinketQueue = true, ellesmere = true }
local function Spared(f, id, bag, slot, conjured)
    if conjured then return nil end
    if f:Opt("kept") and CF.Protect.Kept(id) then return "on your keep list" end
    if f:Opt("kit") then
        local why, name = CF.Protect.Why(id, bag, slot, NOT_KIT)
        if name == "kit" then return why end
    end
end

-- Of two that restore the same: the conjured one, then a plain one, then one that gives a buff.
local function Rank(x) return x and (x.conjured and 2 or x.buff and 0) or 1 end

-- want(x, id) names what an item could be used as (or nil) and how good it is at that. Returns
-- the best of each ({ id, amount, conjured }), what was left alone although it's better, and
-- whether the bags could be read at all.
local function Best(f, want)
    local best, spared, seen = {}, {}, false
    if not (L and L.EachID and L.FoodFacts) then return best, nil, false end
    local level, skill = Plain(UnitLevel("player")) or 1, L.FirstAid and L.FirstAid()
    L.EachID(function(id, bag, slot)
        seen = true
        local x = L.FoodFacts(id)
        if x then
            if x.bandage then
                if skill and x.needs > skill then return end
            elseif x.needs > level then
                return
            end
        end
        local as, amount, also = want(x, id)
        if not as then return end
        if C_PlayerInfo and C_PlayerInfo.CanUseItem and Plain(C_PlayerInfo.CanUseItem(id)) == false then return end
        local why = Spared(f, id, bag, slot, x and x.conjured)
        local function Take(kind, n)
            local list = why and spared or best
            local old = list[kind]
            local rank = Rank(x)
            if not old or n > old.amount or (n == old.amount and (rank > old.rank or rank == old.rank and id < old.id)) then
                list[kind] = { id = id, amount = n, rank = rank, why = why }
            end
        end
        Take(as, amount)
        if also then Take(also, x[also]) end
    end)
    local note
    for kind, s in pairs(spared) do
        if not best[kind] or s.amount > best[kind].amount then
            note = ("Skipped: %s, %s."):format(Plain((C_Item.GetItemInfo(s.id))) or "something better", s.why)
        end
    end
    return best, note, seen
end

local RUNES = { [20520] = 1, [12662] = 2 }      -- Dark Rune, Demonic Rune (only you can use that one)

---------------------------------------------------------------------------
-- Putting a macro together. A part is { text, drop, what }: when it's all too long, parts with a
-- `drop` are left out whole, the highest number first and the last of those first.
---------------------------------------------------------------------------
local OWN_BEFORE, OWN_AFTER, SHOW, EXTRA = 2, 3, 1, 4

local function Lines(text)
    local out = {}
    for line in (text or ""):gsub("\r", "\n"):gmatch("[^\n]+") do
        line = strtrim(line)
        if line ~= "" then out[#out + 1] = line end
    end
    return out
end

local function Length(parts)
    local n = -1
    for _, p in ipairs(parts) do n = n + #p[1] + 1 end
    return math.max(0, n)
end

-- show is what #showtooltip names ("" for whatever comes first).
local function Whole(show, parts, before, after)
    local out, own = {}, false
    for _, line in ipairs(Lines(before)) do
        if line:lower():find("^#show") then own = true end
        out[#out + 1] = { line, OWN_BEFORE, "your line " .. line }
    end
    if not own then table.insert(out, 1, { strtrim("#showtooltip " .. show), SHOW, "the tooltip line" }) end
    for _, p in ipairs(parts) do out[#out + 1] = p end
    for _, line in ipairs(Lines(after)) do out[#out + 1] = { line, OWN_AFTER, "your line " .. line } end
    return out
end

-- The text, and what had to be left out. nil when it can't be made to fit.
local function Fit(parts)
    local left = {}
    while Length(parts) > B.MACRO_MAX do
        local at
        for i, p in ipairs(parts) do if p[2] and (not at or p[2] >= parts[at][2]) then at = i end end
        if not at then return nil end
        left[#left + 1] = parts[at][3]
        table.remove(parts, at)
    end
    local text = {}
    for i, p in ipairs(parts) do text[i] = p[1] end
    return table.concat(text, "\n"), #left > 0 and "No room for " .. table.concat(left, ", ") .. "." or nil
end

local function Item(x) return "item:" .. x.id end

-- Two items: one per press in that order, or both at once.
local function UseBoth(parts, a, b, both)
    a, b = a or b, a and b
    if not a then return end
    if not b then
        parts[1] = { "/use " .. Item(a) }
        return Item(a)
    elseif both then
        parts[1], parts[2] = { "/use " .. Item(a) }, { "/use " .. Item(b) }
        return Item(a)
    end
    parts[1] = { ("/castsequence [nomod:shift] reset=combat/120 %s, %s"):format(Item(a), Item(b)) }
    parts[2] = { "/use [mod:shift] " .. Item(b), EXTRA, "the Shift modifier" }
    return ""
end

local function Join(a, b) return a and b and a .. " " .. b or a or b end

-- With nothing left, the icon of what it used last stays (shown is an item or a tooltip text).
local function Shown(name, show, item)
    if item then Saved(name).last = item.id end
    if show then return show end
    local last = Saved(name).last
    return last and "item:" .. last or ""
end

-- A spell the player typed, conditions included; and a word when the game doesn't know it.
local function Spell(f, key)
    local text = strtrim((f:Opt(key) or ""):gsub("[\r\n]", " "))
    if text == "" then return nil end
    local name = strtrim((text:gsub("%b[]", ""):gsub("%b()", "")))
    local known = name ~= "" and (not (C_Spell and C_Spell.GetSpellInfo) or C_Spell.GetSpellInfo(name))
    return text, not known and ("You don't know a spell called %s."):format(name) or nil
end

---------------------------------------------------------------------------
-- Keeping them
---------------------------------------------------------------------------
-- What a feature's macros should be now: { name, show, parts, note, blind }. blind = the bags
-- couldn't be read, so a macro that's there stays as it is.
local function Build(f) return KEPT[f.key].Build(f) end
local function Entry(f, name)
    for _, e in ipairs(Build(f)) do if e.name == name then return e end end
end

local GOOD = { made = true, changed = true, same = true }
local function Say(text) CF.Print(text, M.title) end

-- What a macro said before we wrote over it, the last few only.
local OLD_MAX = 5
local function Remember(own, text)
    local old = own.old or {}
    own.old = old
    for i = #old, 1, -1 do if old[i] == text then table.remove(old, i) end end
    old[#old + 1] = text
    if #old > OLD_MAX then table.remove(old, 1) end
end

local function Write(e)
    local own, name = Saved(e.name), e.name
    local _, _, there = B.FindMacro(name, true)
    if not there and (M.char.macros[name] or own.mine) then return "gone" end
    if own.mine then return "theirs" end
    if e.blind and there then return "same", "Your bags can't be read right now." end
    local body, left = Fit(Whole(e.show, e.parts, own.before, own.after))
    if not body then return "long" end
    local macro = { name = name, body = body, char = true }
    local ok, why = B.WriteMacro(macro)
    if not ok and why == "edited" then
        ok, why = B.WriteMacro(macro, true)
        if ok == "changed" and strtrim(there) ~= "" then
            Remember(own, there)
            Say(("%s had different text and was updated. Restore mine on its card brings that back."):format(name))
        end
    end
    return ok or why, Join(e.note, left)
end

local function Update(f)
    if not f.active then return end
    local ready, why = B.Ready()
    for _, e in ipairs(ready and Build(f) or {}) do
        local state, note = Write(e)
        status[e.name] = { state, note }
    end
    if not ready then
        for _, name in ipairs(KEPT[f.key].names) do status[name] = { "busy", why } end
    end
    RefreshPage()
    return ready
end

local function Now(f)
    if not Update(f) then B.When("kept." .. f.key, function() Update(f) end) end
end

-- Once, after things have been quiet for a moment.
local function Soon(f)
    f.turn = (f.turn or 0) + 1
    local turn = f.turn
    f:After(0.7, function() if f.turn == turn then Now(f) end end)
end

-- For a click: nothing happens later that the player has forgotten about.
local function Free()
    local ok, why = B.Ready()
    if not ok then Say(("Not now: %s."):format(why)) end
    return ok
end

local function PickUp(name)
    if not Free() then return end
    local index = B.FindMacro(name, true)
    if not index then return end
    PickupMacro(index)
    local kind, id = GetCursorInfo()
    if kind ~= "macro" or id ~= index then ClearCursor() end
end

local function MakeAgain(f, name)
    if not Free() then return end
    if not B.FindMacro(name, true) then M.char.macros[name], Saved(name).mine = nil, nil end
    Now(f)
end

local function TakeOver(f, name)
    local _, _, before = B.FindMacro(name, true)
    if not before then return MakeAgain(f, name) end
    W.Confirm(("Replace the text of your macro %s? Your version is saved and can be restored with a button here."):format(name),
        "Replace", function()
            if not f.active or not Free() then return end
            local _, _, now = B.FindMacro(name, true)
            local e = now and Entry(f, name)
            if not e then return end
            if now ~= before then return Say(("%s changed in the meantime, so it was skipped."):format(name)) end
            local own = Saved(name)
            local mine = own.mine
            own.mine = nil
            local state, note = Write(e)
            if not GOOD[state] then own.mine = mine end
            status[name] = { state, note }
            RefreshPage()
        end)
end

local function PutBack(name)
    local old = Saved(name).old
    if not (old and #old > 0) or not Free() then return end
    local ok, why = B.WriteMacro({ name = name, body = old[#old], char = true })
    if not ok then return Say(why == "edited" and ("%s was changed since, so it was skipped."):format(name)
        or ("%s couldn't be restored."):format(name)) end
    old[#old] = nil
    M.char.macros[name], Saved(name).mine = nil, true       -- the player's again
    status[name] = { "theirs" }
    RefreshPage()
end

local function Delete(name)
    if not Free() then return end
    local ok = B.ForgetMacro(name, true)
    if not ok then Say(("You edited %s, so it's yours now. Delete it in the macro window if you don't want it."):format(name)) end
    if ok then status[name] = nil end
    RefreshPage()
end

---------------------------------------------------------------------------
-- The player's own lines
---------------------------------------------------------------------------
-- Checks and saves them: a problem in words, or nothing.
local function SetLines(f, name, where, text)
    local e = f.active and Entry(f, name)
    if not e then return "This macro isn't being updated right now." end
    local lines, own = Lines(text), Saved(name)
    for i, line in ipairs(lines) do
        if not line:find("^[/#]") then return ("Line %d doesn't start with / or #, so you'd say it in chat."):format(i) end
    end
    local new = table.concat(lines, "\n")
    local over = Length(Whole(e.show, e.parts, where == "before" and new or own.before, where == "after" and new or own.after)) - B.MACRO_MAX
    if over > 0 then return ("%d characters too long: the limit is %d."):format(over, B.MACRO_MAX) end
    own[where] = new ~= "" and new or nil
    Now(f)
end

local function EditLines(f, name, where)
    local e = f.active and Entry(f, name)
    if not e then return end
    local own = Saved(name)
    local other = Length(Whole(e.show, e.parts, where == "after" and own.before or nil, where == "before" and own.after or nil))
    local function Hint(text)
        text = table.concat(Lines(text), "\n")
        local left = B.MACRO_MAX - other - (text ~= "" and #text + 1 or 0)
        return left >= 0 and ("%d characters left. If the macro runs out of room, your lines are dropped from the bottom up."):format(left)
            or W.C(W.YELLOW, ("%d characters too long."):format(-left))
    end
    local function Accept(text) return SetLines(f, name, where, text) end
    local box = W.TextBox(("%s: lines %s it"):format(name, where), Hint(own[where]), own[where], Accept)
    box.ok.text:SetText("Save")
    if not box.keptHook then
        box.keptHook = true
        box.edit:HookScript("OnTextChanged", function(self) if box.keptHint then box.keptHint(self:GetText()) end end)
        box:HookScript("OnHide", function() box.keptHint = nil end)
    end
    box.keptHint = function(text) if box.onAccept == Accept then box.hint:SetText(Hint(text)) end end
end

---------------------------------------------------------------------------
-- On the cards: each macro's state, its text and its buttons
---------------------------------------------------------------------------
local STATES = {
    made = "Up to date.", changed = "Up to date.", same = "Up to date.",
    theirs = "You restored your own text, so it no longer updates.",
    gone = "You deleted or renamed this macro, so it wasn't recreated.",
    long = "Too long for a macro, so it wasn't updated. Shorten your lines.",
}
local function StateText(f, name, needed)
    local s = status[name]
    if not f.active or not needed then return W.C(W.YELLOW, "No longer updating. It's kept in case it's on your bars.") end
    if not s then return "Preparing." end
    if s[1] == "busy" then
        return W.C(W.YELLOW, s[2] == "not in combat" and "Waiting for combat to end." or ("Waiting: %s."):format(s[2] or "?"))
    end
    local text = STATES[s[1]]
    if s[1] == "full" then
        text = ("All %d macro slots on this character are full. Delete one, then create it here."):format((select(2, B.MacroLimits())))
    end
    text = GOOD[s[1]] and text or W.C(W.YELLOW, text or "It couldn't be updated.")
    return s[2] and text .. " " .. s[2] or text
end

local PAD, INSET = 32, 10
local function MakeRow(panel, f, name)
    local r = CreateFrame("Frame", nil, panel)
    r.head = W.Text(r, 12)
    r.head:SetPoint("TOPLEFT")
    r.state = W.Text(r, 11, 0.6, 0.6, 0.6)
    r.box = CreateFrame("Frame", nil, r, "BackdropTemplate")
    W.Flat(r.box, 0.05, 0.05, 0.05, 1, 0.2, 0.2, 0.2, 1)
    r.text = W.Text(r.box, 11, 0.8, 0.8, 0.8)
    W.Span(r.text, r.box, 8, 6, nil, 8)
    local function Button(label, w, click, tip)
        local b = W.Button(r, label, w, 20, click)
        W.Tooltip(b, tip)
        return b
    end
    r.pick = Button("Pick up", 80, function() PickUp(name) end, "Puts it on your cursor so you can place it on your bars.")
    r.pick:RegisterForDrag("LeftButton")
    r.pick:SetScript("OnDragStart", function() PickUp(name) end)
    r.before = Button("Lines before", 100, function() EditLines(f, name, "before") end, "Your own lines at the start of "
        .. "this macro, for this character.")
    r.after = Button("Lines after", 100, function() EditLines(f, name, "after") end, "Your own lines at the end of this "
        .. "macro, for this character.")
    r.take = Button("Overwrite", 110, function() TakeOver(f, name) end, "Replaces your macro's text after confirming. "
        .. "Your version is saved.")
    r.make = Button("Create", 110, function() MakeAgain(f, name) end, "Creates the macro.")
    r.back = Button("Restore mine", 110, function() PutBack(name) end, "Restores your original text and stops updating "
        .. "the macro.")
    r.delete = Button("Delete macro", 110, function() Delete(name) end, "Deletes this macro. Any action button using it "
        .. "stops working.")

    function r:Place(width, needed)
        local s = f.active and needed and status[name]
        local state = s and s[1]
        local _, _, body = B.FindMacro(name, true)
        local ours = M.char.macros[name] ~= nil
        self:SetWidth(width)
        self.head:SetText(body and ("%s (%d of %d characters)"):format(name, #body, B.MACRO_MAX) or name)
        W.Span(self.state, self, 0, 17, nil, 0)
        self.state:SetText(StateText(f, name, needed))
        local y = 17 + math.max(12, self.state:GetStringHeight()) + 5
        self.box:SetShown(body ~= nil)
        if body then
            self.box:ClearAllPoints()
            self.box:SetPoint("TOPLEFT", 0, -y)
            self.box:SetWidth(width)
            self.text:SetText((body:gsub("|", "||")))
            local h = math.max(12, self.text:GetStringHeight()) + 12
            self.box:SetHeight(h)
            y = y + h + 6
        end
        local keeping, old = f.active and needed, Saved(name).old
        self.pick:SetShown(body ~= nil)
        self.before:SetShown(keeping)
        self.after:SetShown(keeping)
        self.take:SetShown(body ~= nil and state == "theirs")
        self.make:SetShown(state == "gone" or state == "full")
        self.back:SetShown(ours and body ~= nil and old ~= nil and #old > 0)
        self.delete:SetShown(not keeping and ours)
        local x = 0
        for _, b in ipairs({ self.pick, self.before, self.after, self.take, self.make, self.back, self.delete }) do
            if b:IsShown() then
                local w = b:GetWidth()
                if x > 0 and x + w > width then x, y = 0, y + 24 end
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", x, -y)
                x = x + w + 6
            end
        end
        y = y + 24
        self:SetHeight(y)
        return y
    end
    return r
end

local function AddPanel(c)
    local f = c.feature
    local panel, Layout = CreateFrame("Frame", nil, c), c.Layout
    c.kept, panel.rows = panel, {}
    function c:Layout(width)
        local top = Layout(self, width)
        local needed, y, inner = {}, 0, math.max(120, width - PAD - INSET)
        if M.char and M.char.macros then
            for _, e in ipairs(f.active and Build(f) or {}) do needed[e.name] = true end
            for _, name in ipairs(KEPT[f.key].names) do
                local r = panel.rows[name]
                local show = needed[name] or M.char.macros[name] ~= nil and B.FindMacro(name, true) ~= nil
                if show and not r then
                    r = MakeRow(panel, f, name)
                    panel.rows[name] = r
                    W.ApplySkin()
                end
                if r then r:SetShown(show and true or false) end
                if show then
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", 0, -y)
                    y = y + r:Place(inner, needed[name] or false) + 8
                end
            end
        end
        panel:SetShown(y > 0)
        if y == 0 then return top end
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", PAD, -(top + 2))
        panel:SetSize(inner, y)
        self:SetHeight(top + 2 + y)
        return top + 2 + y
    end
end

local shown
for _, page in ipairs(M.pages) do
    if page.key == "macros" then
        local build = page.build
        function page.build(p)
            build(p)
            for _, c in ipairs(p.cards) do if KEPT[c.feature.key] then AddPanel(c) end end
            shown = { p = p, page = page }
            p.Layout()
        end
    end
end
function RefreshPage()
    if shown and shown.p:IsVisible() then shown.page.refresh(shown.p) end
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
local KEPT_OPTION = { key = "kept", label = "Skip items on your keep list", default = true }
local KIT_OPTION = { key = "kit", label = "Save your raid kit", default = false, was = true,
    tip = "Skips potions and food in your Consumables kit. Conjured items are always used." }

-- def: names, Build, OWN = { [option] = true } for options saved per character, and a feature's fields.
local function Keep(def)
    KEPT[def.key] = { names = def.names, Build = def.Build }
    local OWN = def.OWN or {}
    local f = CF:NewFeature("bars", {
        version = def.version, key = def.key, label = def.label, page = "macros", group = def.group, tip = def.tip, options = def.options,
        events = def.events,
        Enable = function(f)
            f.fed = nil
            Soon(f)
        end,
        Changed = Soon,
        Disable = function(f)
            B.Forget("kept." .. f.key)
            for _, name in ipairs(def.names) do status[name] = nil end
        end,
    })
    f.names = def.names         -- the library doesn't save over these
    if next(OWN) then
        function f:Opt(key)
            if OWN[key] then return M.char and M.char.keptSpells and M.char.keptSpells[f.key .. "." .. key] or "" end
            return self.db and self.db[key]
        end
        local Set = f.SetOpt
        function f:SetOpt(key, v)
            if not OWN[key] then return Set(self, key, v) end
            M.char.keptSpells = M.char.keptSpells or {}
            M.char.keptSpells[f.key .. "." .. key] = v ~= "" and v or nil
            if self.active then self:Changed(key) end
        end
    end
    return f
end

local BAGS = { BAG_UPDATE_DELAYED = Soon, PLAYER_LEVEL_UP = Soon, SPELLS_CHANGED = Soon, UPDATE_MACROS = Soon }
local function With(events)
    for event, fn in pairs(BAGS) do events[event] = events[event] or fn end
    return events
end
local ORDER_TIP = "Uses one item per press, or the second with Shift. Resets after combat or two minutes idle."
local function PerPress() return { key = "press", label = "Each press uses", kind = "choice", default = "ONE", tip = ORDER_TIP,
    choices = { { "ONE", "One, then the other" }, { "BOTH", "Both at once" } } } end

Keep({
    version = 2, key = "healthMacro", label = "Health macro", names = { "CF Health" }, events = BAGS, OWN = { heal = true },
    tip = "Uses your best healthstone and healing potion. Updates out of combat, ready to drag to your bars.",
    options = {
        { key = "first", label = "Use first", kind = "choice", choices = { { "STONE", "Healthstone" }, { "POTION", "Potion" } }, default = "STONE" },
        PerPress(),
        { key = "heal", label = "Then heal yourself with", kind = "text", placeholder = "Spell name", tip = "Saved per "
            .. "character. Leave blank for none." },
        { key = "healWhen", label = "Cast it", kind = "choice", choices = { { "ALWAYS", "On every press" }, { "EMPTY", "Only "
            .. "when out of both" } },
            default = "EMPTY", when = function(f) return f:Opt("heal") ~= "" end,
            tip = "Checked out of combat, so it can't change mid-fight." },
        KIT_OPTION, KEPT_OPTION,
    },
    Build = function(f)
        local best, note, seen = Best(f, function(x)
            if x and x.stone then return "stone", x.stone elseif x and x.health then return "health", x.health end
        end)
        local parts, a, b = {}, best.stone, best.health
        if f:Opt("first") == "POTION" then a, b = b, a end
        local show = UseBoth(parts, a, b, f:Opt("press") == "BOTH")
        local heal, unknown = Spell(f, "heal")
        if heal and (not show or f:Opt("healWhen") == "ALWAYS") then
            parts[#parts + 1] = { "/cast " .. (heal:find("^%[") and "" or "[@player] ") .. heal }
            show = show or heal
        end
        if not (a or b) then note = Join("No healthstone or healing potion to use.", note) end
        return { { name = "CF Health", show = Shown("CF Health", show, a or b), parts = parts, note = Join(note, unknown), blind = not seen } }
    end,
})

Keep({
    version = 2, key = "manaMacro", label = "Mana macro", names = { "CF Mana" }, events = BAGS,
    tip = "Uses your mana gem or a rune, plus your best mana potion.",
    options = {
        { key = "first", label = "Use first", kind = "choice", choices = { { "GEM", "Gem or rune" }, { "POTION", "Potion" } }, default = "GEM" },
        PerPress(),
        { key = "runes", label = "Use Dark and Demonic Runes if you have no gem", default = true, tip = "These cost health." },
        KIT_OPTION, KEPT_OPTION,
    },
    Build = function(f)
        local best, note, seen = Best(f, function(x, id)
            if x and x.mana then return x.conjured and "gem" or "potion", x.mana end
            if RUNES[id] and f:Opt("runes") then return "rune", RUNES[id] end
        end)
        local parts, a, b = {}, best.gem or best.rune, best.potion
        if f:Opt("first") == "POTION" then a, b = b, a end
        local show = UseBoth(parts, a, b, f:Opt("press") == "BOTH")
        if not show then note = Join("No mana gem, rune or potion to use.", note) end
        return { { name = "CF Mana", show = Shown("CF Mana", show, a or b), parts = parts, note = note, blind = not seen } }
    end,
})

-- "on" or "off"; nil while the client hides buffs, which says nothing.
local function Fed()
    local consumes = CF.modules.consumes
    local s = consumes and consumes.AuraStatus and consumes.AuraStatus({}, true)
    return s ~= "unknown" and s or nil
end
local NO_MANA = { WARRIOR = true, ROGUE = true }

Keep({
    version = 2, key = "foodMacro", label = "Food macro", names = { "CF Food", "CF Drink" },
    tip = "Uses the best food and water in your bags for your level.",
    options = {
        { key = "drink", label = "Water", kind = "choice", default = "WITH",
            choices = { { "WITH", "Same macro" }, { "OWN", "Separate macro" }, { "NO", "Food only" } } },
        { key = "conjured", label = "Prefer conjured, even if it restores less", default = false, was = true,
            tip = "As long as it restores at least half as much as your best. Conjured always wins ties." },
        { key = "buffs", label = "Use Well Fed food when it restores more", default = true,
            tip = "Or when it's all you have. When off, buff food is saved." },
        { key = "fedFirst", label = "Eat buff food first when not Well Fed", default = false,
            tip = "Switches to regular food once you have the buff." },
        KIT_OPTION, KEPT_OPTION,
    },
    events = With({
        UNIT_AURA = function(f, unit)
            if Plain(unit) ~= "player" or not f:Opt("fedFirst") then return end
            local now = Fed()
            if now and now ~= f.fed then Soon(f) end
        end,
        PLAYER_REGEN_ENABLED = function(f) if f:Opt("fedFirst") then Soon(f) end end,
    }),
    Build = function(f)
        if f:Opt("fedFirst") then f.fed = Fed() or f.fed end
        local hungry = f:Opt("fedFirst") and f.fed == "off"
        local mode = f:Opt("drink")
        local thirsty = mode ~= "NO" and not NO_MANA[select(2, UnitClass("player")) or ""]
        local best, note, seen = Best(f, function(x)
            if not x then return nil end
            if x.buff then
                if x.food and hungry then return "buff", x.food end
                if not f:Opt("buffs") then return nil end
            end
            local pre = f:Opt("conjured") and x.conjured and "c" or ""
            if x.food then return pre .. "food", x.food, x.water and thirsty and pre == "" and "water" or nil end
            if x.water and thirsty then return pre .. "water", x.water end
        end)
        local function Of(kind)
            local c, b = best["c" .. kind], best[kind]
            return c and (not b or c.amount * 2 >= b.amount) and c or b
        end
        local food, water = best.buff or Of("food"), thirsty and Of("water") or nil
        local list = { { name = "CF Food", parts = {}, note = note, blind = not seen } }
        local function Fill(e, x, y)
            local show
            if x then e.parts[1], show = { "/use " .. Item(x) }, Item(x) end
            if y and not (x and x.id == y.id) then
                e.parts[#e.parts + 1] = { "/use " .. Item(y) }
                show = show or Item(y)
            end
            e.show = Shown(e.name, show, x or y)
        end
        if mode == "OWN" and thirsty then
            list[2] = { name = "CF Drink", parts = {}, blind = not seen }
            Fill(list[2], water)
            if not water then list[2].note = "No water to drink." end
            water = nil
        end
        Fill(list[1], food, water)
        if not food then list[1].note = Join("No food to eat.", note) end
        return list
    end,
})

local WHO = {
    SELF = "[@player] ",
    TARGET = "[@target,help,nodead][@player] ",
    MOUSE = "[@mouseover,help,nodead][@target,help,nodead][@player] ",
}
Keep({
    version = 2, key = "bandageMacro", label = "Bandage macro", names = { "CF Bandage" }, events = With({ SKILL_LINES_CHANGED = Soon }),
    tip = "Uses the best bandage your First Aid allows.",
    options = {
        { key = "who", label = "Bandage", kind = "choice", default = "TARGET", tip = "Only living friendly targets, "
            .. "otherwise yourself.",
            choices = { { "SELF", "Yourself" }, { "TARGET", "Friendly target, then self" }, { "MOUSE", "Mouseover, "
                .. "target, then self" } } },
        KIT_OPTION, KEPT_OPTION,
    },
    Build = function(f)
        local best, note, seen = Best(f, function(x) if x and x.bandage then return "bandage", x.bandage end end)
        local x = best.bandage
        local parts = x and { { "/use " .. (WHO[f:Opt("who")] or WHO.SELF) .. Item(x) } } or {}
        if not x then note = Join("No bandage you can use.", note) end
        return { { name = "CF Bandage", show = Shown("CF Bandage", x and Item(x), x), parts = parts, note = note, blind = not seen } }
    end,
})

-- Whether what's in a trinket slot can be used: false only when that's certain.
local function HasUse(slot)
    local id = Plain(GetInventoryItemID("player", slot))
    if not id then return false end
    if not C_Item.GetItemSpell or Plain((C_Item.GetItemSpell(id))) then return true end
    return C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(id) or false
end
Keep({
    key = "trinketMacro", label = "Trinket macro", names = { "CF Trinkets" }, OWN = { spell = true },
    events = { PLAYER_EQUIPMENT_CHANGED = Soon, SPELLS_CHANGED = Soon, UPDATE_MACROS = Soon },
    tip = "Uses your on-use trinkets, alone or before a spell. If they share a cooldown, press again for the second.",
    options = {
        { key = "which", label = "Trinkets", kind = "choice", choices = { { "BOTH", "Both" }, { "TOP", "Top" }, { "BOTTOM", "Bottom" } }, default = "BOTH" },
        { key = "fight", label = "Only in combat", default = false },
        { key = "spell", label = "Then cast", kind = "text", placeholder = "Spell name", tip = "Saved per character. Leave "
            .. "blank for none." },
    },
    Build = function(f)
        local which, parts, show = f:Opt("which"), {}, nil
        for slot, not_ in pairs({ [13] = "BOTTOM", [14] = "TOP" }) do
            if which ~= not_ and HasUse(slot) then parts[#parts + 1] = { ("/use %s%d"):format(f:Opt("fight") and "[combat] " or "", slot), slot = slot } end
        end
        table.sort(parts, function(a, b) return a.slot < b.slot end)
        local note = #parts == 0 and "Neither trinket has an on-use effect." or nil
        if parts[1] then show = tostring(parts[1].slot) end
        local spell, unknown = Spell(f, "spell")
        if spell then
            parts[#parts + 1] = { "/cast " .. spell }
            show = spell
        end
        return { { name = "CF Trinkets", show = show or which == "BOTTOM" and "14" or "13", parts = parts, note = Join(note, unknown) } }
    end,
})

local MARKS = { { 0, "None" } }
for i, name in ipairs({ "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }) do MARKS[i + 1] = { i, name } end

local function GroupChat(want)
    if want == "NO" or not IsInGroup() then return nil end
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) then return SLASH_INSTANCE_CHAT1 or "/i" end
    return want == "GROUP" and IsInRaid() and "/ra" or "/p"
end
Keep({
    key = "focusMacro", label = "Focus macro", names = { "CF Focus" },
    events = {
        UPDATE_MACROS = Soon,
        GROUP_ROSTER_UPDATE = function(f) if f:Opt("announce") ~= "NO" then Soon(f) end end,
    },
    tip = "Sets your focus target, and can mark it and announce it to your group.",
    options = {
        { key = "mouse", label = "Use mouseover first", default = true },
        { key = "clear", label = "Shift clears your focus", default = true },
        { key = "mark", label = "Mark it with", kind = "choice", choices = MARKS, default = 0, tip = "Raids require lead "
            .. "or assist." },
        { key = "announce", label = "Announce to group", kind = "choice", default = "NO",
            choices = { { "NO", "No" }, { "PARTY", "Party" }, { "GROUP", "Raid when in one" } },
            tip = "Announced on every press. Only added while you're in a group." },
    },
    Build = function(f)
        local parts, on = {}, f:Opt("mouse") and "[@mouseover,exists][@target]" or "[@target]"
        if f:Opt("clear") then parts = { { "/clearfocus [mod:shift]" }, { "/stopmacro [mod:shift]" } } end
        parts[#parts + 1] = { "/focus " .. on }
        local mark = f:Opt("mark")
        if mark > 0 then parts[#parts + 1] = { ("/tm %s !%d"):format(on, mark), EXTRA, "the mark" } end     -- !: pressed again, it stays
        local chat = GroupChat(f:Opt("announce"))
        if chat then
            parts[#parts + 1] = { ("%s Focus: %s%s"):format(chat, f:Opt("mouse") and "%f" or "%t", mark > 0 and " {rt" .. mark .. "}" or ""),
                EXTRA, "the announcement" }
        end
        return { { name = "CF Focus", show = "", parts = parts } }
    end,
})

CF.Protect.OnChange(function()
    for key in pairs(KEPT) do
        local f = CF:Feature("bars", key)
        if f.active and f:Opt("kept") then Soon(f) end
    end
end)

B.Kept = { SetLines = SetLines, TakeOver = TakeOver, PutBack = PutBack, MakeAgain = MakeAgain, PickUp = PickUp, Delete = Delete,
    Status = function(name) return status[name] and status[name][1], status[name] and status[name][2] end }
