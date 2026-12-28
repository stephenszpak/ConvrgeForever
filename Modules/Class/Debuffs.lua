-- Raid debuffs on your target: a row of icons, one for each debuff the classes in your
-- group can give, saying which are up and which are missing.
--
--   CF.Class.AurasHidden()          is the client hiding auras right now
--   CF.Class.AuraView(parent, unit) icons the client draws by itself, or nil when it can't:
--       :Slot(i, { filter, ids = { [spellID] = true }, x, y, size, time, stacks, under, blink })
--                      shows the aura with one of these IDs there. Out of combat only
--       :Off(i)        :On(bool)      :Refresh() after the unit changed
--
-- In combat the client hides auras from addons, but it has a frame of its own that finds an
-- aura by spell ID and draws it without telling us ("CustomAuraContainerTemplate", in
-- Blizzard_AuraContainer; debuffs only on units you can't help). So each icon here is drawn
-- as "missing", and in combat the client covers it with the debuff when it's up. What the
-- player sees is right, and nothing here ever learns it: no sound or alert can hang on it.
-- A frame that holds one of these can't be moved, sized or hidden in combat.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local Class = CF.Class

function Class.AurasHidden()
    local S = C_Secrets
    if S and S.ShouldAurasBeSecret then
        local v = Plain(S.ShouldAurasBeSecret())
        if v ~= nil then return v end
    end
    return not CF.AurasReadable()
end

---------------------------------------------------------------------------
-- Icons the client draws
---------------------------------------------------------------------------
local RED, WHITE = { 1, 0.25, 0.25 }, { 1, 1, 1 }

-- The color of the time left: red under so many seconds, going faint every half second to blink.
local function Curve(under, blink)
    if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor) then return nil end
    local c = C_CurveUtil.CreateColorCurve()
    c:SetType(Enum.LuaCurveType.Step)
    for i = 0, under * 2 - 1 do c:AddPoint(i / 2, CreateColor(RED[1], RED[2], RED[3], blink and i % 2 == 0 and 0.15 or 1)) end
    c:AddPoint(under, CreateColor(1, 1, 1, 1))
    return c
end

local function BuildSlot(s, b)
    s.b = b
    b:EnableMouse(false)
    s.back = b:CreateTexture(nil, "BACKGROUND")   -- hides the "missing" icon under it
    s.back:SetAllPoints()
    s.back:SetColorTexture(0, 0, 0, 1)
    s.icon = b:CreateTexture(nil, "ARTWORK")
    s.icon:SetPoint("TOPLEFT", 1, -1)
    s.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    s.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b:SetIcon(s.icon)
    s.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    s.cd:SetAllPoints(s.icon)
    s.cd:SetHideCountdownNumbers(true)
    b:SetDurationCooldown(s.cd)
    s.over = CreateFrame("Frame", nil, b)
    s.over:SetAllPoints()
    s.over:SetFrameLevel(s.cd:GetFrameLevel() + 2)
    s.time = s.over:CreateFontString(nil, "OVERLAY")
    s.time:SetPoint("CENTER")
    s.count = s.over:CreateFontString(nil, "OVERLAY")
    s.count:SetPoint("BOTTOMRIGHT", -2, 2)
end

local function StyleSlot(s, o)
    local b, look = s.b, D.Look()
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", o.x, o.y)
    b:SetSize(o.size, o.size)
    D.SetFont(s.time, look, math.max(9, math.floor(o.size * 0.4)), "OUTLINE")
    D.SetFont(s.count, look, math.max(9, math.floor(o.size * 0.36)), "OUTLINE")
    s.time:SetShown(o.time and true or false)
    if o.time then
        local curve = Curve(o.under or 0, o.blink)
        b:SetDurationText(s.time, curve and { textColor = { curve = curve, property = Enum.DurationTextBindingProperty.RemainingDuration } } or nil)
    else
        b:ClearDurationText()
    end
    if o.stacks then b:SetApplicationCount(s.count) else b:ClearApplicationCount(); s.count:SetText("") end
end

function Class.AuraView(parent, unit)
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    if not ok or not c or type(c.AddAuraSlot) ~= "function" then return nil end
    c:SetAllPoints(parent)
    c:SetFrameLevel(parent:GetFrameLevel() + 20)
    c:EnableMouse(false)
    c:SetUnit(unit)
    local v, slots = { frame = c }, {}

    function v:Slot(i, o)
        local s, key = slots[i], "slot" .. i
        local fine = pcall(function()
            if not s then
                s = {}
                c:AddAuraSlot(key, o.filter, { candidateFilters = { includeSpellIDs = o.ids },
                    initializeFrame = function(b) BuildSlot(s, b); StyleSlot(s, o) end })
                assert(s.b)
                slots[i] = s
            else
                c:SetAuraSlotFilterString(key, o.filter)
                c:SetAuraSlotCandidateFilters(key, { includeSpellIDs = o.ids })
                c:SetAuraSlotEnabled(key, true)
                StyleSlot(s, o)
            end
        end)
        if s then s.on = fine end
        return fine
    end
    function v:Off(i)
        if slots[i] and slots[i].on then
            slots[i].on = false
            pcall(c.SetAuraSlotEnabled, c, "slot" .. i, false)
        end
    end
    function v:On(on)
        on = on and true or false
        if self.on ~= on then self.on = on; pcall(c.SetEnabled, c, on) end
    end
    function v:Refresh() pcall(c.UpdateAllAuras, c) end
    return v
end

---------------------------------------------------------------------------
-- The debuffs: every rank, from this client's spell tables (build 1.60.1.71619). Some work
-- differently here than they used to: Curse of the Elements covers all magic and there is no
-- Curse of Shadow; Scorch, Winter's Chill and Shadow Weaving only help the one who cast them,
-- so those are shown to that player alone.
-- limit: one per caster, so one warlock is one icon for all the curses you ticked.
---------------------------------------------------------------------------
local LIST = {
    { key = "armor", label = "Sunder or Expose Armor", on = true, classes = { "WARRIOR", "ROGUE" },
        ids = { 7386, 7405, 8380, 11596, 11597, 8647, 8649, 8650, 11197, 11198 } },
    { key = "faerie", label = "Faerie Fire", on = true, classes = { "DRUID" }, ids = { 770, 778, 9749, 9907 } },
    { key = "elements", label = "Curse of the Elements", on = true, classes = { "WARLOCK" }, limit = "curse",
        ids = { 440892, 1311676, 1311677, 1311680 } },
    { key = "recklessness", label = "Curse of Recklessness", on = true, classes = { "WARLOCK" }, limit = "curse",
        ids = { 704, 7658, 7659, 11717 } },
    { key = "weakness", label = "Curse of Weakness", classes = { "WARLOCK" }, limit = "curse",
        ids = { 702, 1108, 6205, 7646, 11707, 11708 } },
    { key = "tongues", label = "Curse of Tongues", classes = { "WARLOCK" }, limit = "curse", ids = { 1714, 11719 } },
    { key = "wisdom", label = "Judgement of Wisdom", on = true, classes = { "PALADIN" }, limit = "judgement",
        ids = { 20186, 20354, 20355 } },
    { key = "light", label = "Judgement of Light", on = true, classes = { "PALADIN" }, limit = "judgement",
        ids = { 20185, 20344, 20345, 20346 } },
    { key = "crusader", label = "Judgement of the Crusader", classes = { "PALADIN" }, limit = "judgement",
        ids = { 21183, 20188, 20300, 20301, 20302, 20303 } },
    { key = "justice", label = "Judgement of Justice", classes = { "PALADIN" }, limit = "judgement", ids = { 20184 } },
    { key = "clap", label = "Thunder Clap", on = true, classes = { "WARRIOR" }, ids = { 6343, 8198, 8204, 8205, 11580, 11581 } },
    { key = "demo", label = "Demoralizing Shout or Roar", on = true, classes = { "WARRIOR", "DRUID" },
        ids = { 1160, 6190, 11554, 11555, 11556, 99, 1735, 9490, 9747, 9898 } },
    { key = "mark", label = "Hunter's Mark", on = true, classes = { "HUNTER" }, ids = { 1130, 14323, 14324, 14325 } },
    { key = "hit", label = "Insect Swarm or Scorpid Sting", classes = { "DRUID", "HUNTER" },
        ids = { 5570, 24974, 24975, 24976, 24977, 3043 } },
}
-- Your own stacks: talent, then the debuff.
local OWN = {
    { class = "MAGE", talent = 11095, ids = { 22959 } },
    { class = "MAGE", talent = 11180, ids = { 12579 } },
    { class = "PRIEST", talent = 15257, ids = { 15258 } },
}

local GAP = 3
local bar, base, view, feature
local icons = {}          -- frames, by position
local rows = {}           -- what each shows: { texture, ids = { [id] = true }, filter, mine, drawn }
local up = {}             -- reused: [row] = the aura on the target
local previewing, hiding = false, false

local function Texture(id) return Plain(C_Spell.GetSpellTexture(id)) or 134400 end

-- How many of each class are in the group. A class that can't be read isn't counted.
local function Classes()
    local n = {}
    local raid = Plain(IsInRaid())
    local function Add(unit)
        local _, class = UnitClass(unit)
        class = Plain(class)
        if class then n[class] = (n[class] or 0) + 1 end
    end
    if not raid then Add("player") end
    for i = 1, raid and (Plain(GetNumGroupMembers()) or 0) or Plain(IsInGroup()) and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitExists(unit)) then Add(unit) end
    end
    return n
end

local function Row(e, filter)
    local r = { texture = Texture(e.ids[1]), ids = {}, filter = filter or "HARMFUL", mine = filter ~= nil }
    for _, id in ipairs(e.ids) do r.ids[id] = true end
    return r
end

-- The rows for this group, or every ticked one for the preview.
local function Pick(f, all)
    local n, out, limited = Classes(), {}, {}
    for _, e in ipairs(LIST) do
        local have = 0
        for _, class in ipairs(e.classes) do have = have + (n[class] or 0) end
        if f:Opt(e.key) and (have > 0 or all) then
            local l = e.limit and limited[e.limit]
            if l and l.n >= have and not all then      -- no caster left for one more: either will do
                for _, id in ipairs(e.ids) do l.row.ids[id] = true end
            else
                local r = Row(e)
                out[#out + 1] = r
                if e.limit then limited[e.limit] = { row = r, n = (l and l.n or 0) + 1 } end
            end
        end
    end
    if f:Opt("own") then
        for _, e in ipairs(OWN) do
            if e.class == Class.Token() and Class.Known(e.talent) then out[#out + 1] = Row(e, "HARMFUL|PLAYER") end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local function Clock(left)
    if left >= 90 then return math.floor(left / 60 + 0.5) .. "m" end
    return tostring(math.ceil(left))
end

local function Tick(f, ic)
    local a = ic.aura
    if not a then return end
    local left = a.ends - GetTime()
    if left <= 0 then ic.time:SetText("") return end
    local low = left < f:Opt("under")
    local c = low and RED or WHITE
    ic.time:SetText(f:Opt("time") and Clock(left) or "")
    ic.time:SetTextColor(c[1], c[2], c[3])
    ic:SetAlpha(low and f:Opt("blink") and math.floor(GetTime() * 2) % 2 == 0 and 0.35 or 1)
end

-- state: "up", "missing", or "unknown"
local function Set(f, i, state, a)
    local ic, r = icons[i], rows[i]
    local red = state == "missing" and f:Opt("highlight")
    if ic.state ~= state or ic.red ~= red then
        ic.state, ic.red = state, red
        ic.tex:SetDesaturated(state ~= "up")
        ic:Style(f:Opt("size"), red and { 1, 0.2, 0.2, 1 } or nil)
        ic.tex:SetVertexColor(1, red and 0.55 or 1, red and 0.55 or 1)
    end
    ic:SetAlpha((state == "up" or red) and 1 or 0.4)
    ic:SetIcon(a and a.icon or r.texture)
    ic.aura = a and a.ends > 0 and a or nil
    if ic.aura then ic:SetCooldown(a.ends - a.duration, a.duration) else ic:SetCooldown(0, 0) end
    ic.count:SetText(state == "unknown" and "?" or a and f:Opt("stacks") and a.stacks > 1 and tostring(a.stacks) or "")
    ic.time:SetText("")
    if ic.aura then Tick(f, ic) end
end

-- Reads the target's debuffs into up. Returns false when one of them can't be read.
local function Scan()
    wipe(up)
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not get then return false end
    for i = 1, 80 do
        local ok, a = pcall(get, "target", i, "HARMFUL")
        if not ok or CF.IsSecret(a) then return false end
        if not a then break end
        local id = a.spellId
        if CF.IsSecret(id) or CF.IsSecret(a.expirationTime) then return false end
        for n, r in ipairs(rows) do
            if r.ids[id] and (not r.mine or Plain(a.isFromPlayerOrPlayerPet) or Plain(a.sourceUnit) == "player") then
                local ends = Plain(a.expirationTime) or 0
                if not up[n] or ends > up[n].ends then
                    up[n] = { ends = ends, duration = Plain(a.duration) or 0, stacks = Plain(a.applications) or 0, icon = Plain(a.icon) }
                end
            end
        end
    end
    return true
end

local function Wanted(f)
    if #rows == 0 or not CF.HUD.Where(f) then return false end
    if not f:Opt("solo") and not Plain(IsInGroup()) then return false end
    if not Plain(UnitExists("target")) or Plain(UnitIsDead("target")) or not Plain(UnitCanAttack("player", "target")) then return false end
    if f:Opt("elites") then
        local kind = Plain(UnitClassification("target"))
        if kind == "normal" or kind == "trivial" or kind == "minus" then return false end
    end
    return true
end

local function Draw(f)
    if not base then return end
    f.dirty = nil
    local show = f.active and not previewing and Wanted(f) or false
    if view then view:On(show) end
    base:SetShown(show or previewing)
    if previewing then
        for i in ipairs(rows) do
            local now = GetTime()
            Set(f, i, i % 3 == 2 and "missing" or "up", i % 3 ~= 2 and { ends = now + i * 7, duration = 30 + i * 7, stacks = i == 1 and 5 or 0 } or nil)
        end
        return
    end
    if not show then return end
    hiding = Class.AurasHidden() or not Scan()
    for i, r in ipairs(rows) do
        if not hiding then
            Set(f, i, up[i] and "up" or "missing", up[i])
        else
            -- The client draws the debuff over this when it's up. Without that, nobody knows.
            Set(f, i, r.drawn and "missing" or "unknown")
        end
    end
end

local function Soon(f)
    if f.dirty then return end
    f.dirty = true
    f:After(0.1, Draw)
end

-- Which icons, where and how big. Out of combat only.
local function Apply()
    local f = feature
    if not bar then return end
    if not f.active then bar:Hide() return end
    f.stale = view ~= nil and Class.AurasHidden() or nil     -- the client's own icons can't be changed then
    rows = Pick(f, previewing)
    local size, down = f:Opt("size"), f:Opt("direction") == "DOWN"
    for i, r in ipairs(rows) do
        local ic = icons[i]
        if not ic then
            ic = D.Icon(base)
            ic.time = ic.over:CreateFontString(nil, "OVERLAY")
            ic.time:SetPoint("CENTER")
            icons[i] = ic
        end
        local at = (i - 1) * (size + GAP)
        ic.state = nil
        ic:Style(size)
        D.SetFont(ic.time, D.Look(), math.max(9, math.floor(size * 0.4)), "OUTLINE")
        ic:ClearAllPoints()
        ic:SetPoint("TOPLEFT", down and 0 or at, down and -at or 0)
        ic:Show()
        if view then
            r.drawn = view:Slot(i, { filter = r.filter, ids = r.ids, x = down and 0 or at, y = down and -at or 0, size = size,
                time = f:Opt("time"), stacks = f:Opt("stacks"), under = f:Opt("under"), blink = f:Opt("blink") })
        end
    end
    for i = #rows + 1, #icons do
        icons[i]:Hide()
        icons[i].aura = nil
        if view then view:Off(i) end
    end
    local long = math.max(size, #rows * (size + GAP) - GAP)
    bar:SetSize(down and size or long, down and long or size)
    bar:Show()
    Draw(f)
end
local function Refresh() CF.AfterCombat("class.raidDebuffs", Apply) end

local function Target(f)
    if view then view:Refresh() end
    Draw(f)
end

local function Every(f)
    if not base:IsShown() or previewing or hiding then return end
    for i in ipairs(rows) do
        if icons[i].aura then Tick(f, icons[i]) end
    end
end

local function Group(f)
    if f.grouping then return end
    f.grouping = true
    f:After(1, function() f.grouping = nil; Refresh() end)
end

if not Class.Page("ALL", { key = "debuffs", label = "Raid debuffs", summary = "raid debuffs" }) then return end

local options = {}
for _, e in ipairs(LIST) do options[#options + 1] = { key = e.key, label = e.label, default = e.on or false } end
for _, o in ipairs({
    { key = "own", label = "Your own Scorch, Winter's Chill or Shadow Weaving stacks", default = true,
        tip = "They only help the one who cast them, so only yours count. Needs the talent." },
    { key = "highlight", label = "Mark missing ones red", default = true },
    { key = "stacks", label = "Stacks", default = true },
    { key = "time", label = "Time left", default = true },
    { key = "under", label = "Red under (seconds)", kind = "stepper", min = 0, max = 30, step = 1, big = 5, default = 5,
        when = function(f) return f:Opt("time") end },
    { key = "blink", label = "Blink while it's red", default = true, when = function(f) return f:Opt("time") end },
    { key = "size", label = "Size", kind = "stepper", min = 16, max = 64, step = 1, big = 4, default = 30 },
    { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
    { key = "solo", label = "Show when you're alone", chip = "Alone", default = false },
    { key = "elites", label = "Only on elites and bosses", default = false },
}) do options[#options + 1] = o end
CF.HUD.WhereOptions(options)

feature = CF:NewFeature("class", {
    key = "raidDebuffs", label = "Raid debuffs on your target", page = "debuffs",
    tip = "Which debuffs your target has and which are missing, out of those your group's classes can give. A warlock can keep up one "
        .. "curse and a paladin one judgement, so with one of them any you ticked will do. In combat the game hides debuffs from addons "
        .. "and draws them here itself, so nothing can sound when one runs out. A \"?\" means it can't be known. Move it with /cf move.",
    options = options,
    events = {
        PLAYER_TARGET_CHANGED = Target,
        UNIT_AURA = function(f, unit) if Plain(unit) == "target" then Soon(f) end end,
        UNIT_FLAGS = function(f, unit) if Plain(unit) == "target" then Soon(f) end end,
        UNIT_FACTION = function(f, unit) if Plain(unit) == "target" then Soon(f) end end,
        PLAYER_REGEN_DISABLED = Soon, PLAYER_REGEN_ENABLED = Soon,
        ADDON_RESTRICTION_STATE_CHANGED = function(f)
            Soon(f)
            if f.stale then f:After(0.5, function() if f.stale and not Class.AurasHidden() then Refresh() end end) end
        end,
        GROUP_ROSTER_UPDATE = Group, PLAYER_ENTERING_WORLD = Group, SPELLS_CHANGED = Group,
    },
    Enable = function(f)
        f.dirty, f.grouping = nil, nil
        CF.AfterCombat("class.raidDebuffs", function()
            if not f.active then return end
            if not bar then
                bar = CreateFrame("Frame", "ConvrgeForeverRaidDebuffs", UIParent)
                bar:SetFrameStrata("LOW")
                bar:EnableMouse(false)
                bar:SetSize(30, 30)
                base = CreateFrame("Frame", nil, bar)
                base:SetAllPoints()
                base:Hide()
                view = Class.AuraView(bar, "target")
                CF.Layout.Register("class.raidDebuffs", {
                    frame = bar, label = "Raid debuffs", default = { "CENTER", "CENTER", 0, -190 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on and f.active or false; Refresh() end,
                })
                W.OnSkinChanged(function() if f.active then Refresh() end end)
            end
            Apply()
        end)
        f:Every(0.25, function() if base then Every(f) end end)
    end,
    Changed = function(f) Draw(f); Refresh() end,
    Disable = function()
        if base then base:Hide() end
        if view then view:On(false) end
        Refresh()
    end,
})
