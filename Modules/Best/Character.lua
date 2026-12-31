-- Upgrades & Best In Slot: our part of the character window: gear score, the stats that count for your spec and
-- how much each does for you, what's missing to a cap, set bonuses, missing enchants and where the most is to gain.
-- It stands where the game's list of stats is, or beside the window. The window's flat look is here too.
--
--   X.Dock(panel, win, side)     puts a panel beside one of the game's windows: "right", "left" or "auto"
--   X.Fold(key)                  is that panel folded away; X.Fold(key, on) says so (saved in db.folded)
--   X.SpecName(key)              "Fire"
--   X.StatName(stat), X.StatNow(stat)   words, and what you have now: a number and its text, nil while hidden
--   X.MyLevel(items)             your average item level
--   X.CapList(role)              { { name, now, need, note }, ... } against raid bosses or targets of your level
--
-- Stats are hidden from addons in a fight: the panel then keeps what it showed and says so. It's a
-- child of the game's list of stats (or of the window), so it comes and goes with that, and covers it rather than
-- taking it away. The flat look only makes the window's own art see-through, and gives it back.

local _, CF = ...
local X, W, Plain = CF.Best, CF.W, CF.Plain
local M = CF.modules.best
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local C = W.C

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end
local function Call(name, ...)
    local fn = _G[name]
    if type(fn) ~= "function" then return nil end
    return fn(...)
end
local function One(n) return (("%.1f"):format(n):gsub("%.0$", "")) end
local function Hint(tt, text) tt:AddLine(text, 0.4, 0.8, 1, true) end
local function Class() return Plain((select(2, UnitClass("player")))) end

---------------------------------------------------------------------------
-- Beside a window
---------------------------------------------------------------------------
local GAP = 4
-- Its side tabs stick out, unless something moved them.
local function RightEdge(win)
    local edge = Num(win:GetRight())
    local tabs = win.ModeTabs and win.ModeTabs.Tabs
    for _, tab in ipairs(edge and type(tabs) == "table" and tabs or {}) do
        local r = tab:IsShown() and Num(tab:GetRight())
        if r then edge = max(edge, r) end
    end
    return edge
end
-- The other window of the two, when it stands on that side.
local function Taken(win, side)
    local other = win == CharacterFrame and InspectFrame or CharacterFrame
    if not (other and other ~= win and other:IsVisible()) then return false end
    local a, b = Num(win:GetCenter()), Num(other:GetCenter())
    if not a or not b then return false end
    if side == "right" then return b > a end
    return b < a
end
function X.Dock(panel, win, side)
    local left, right, edge = Num(win:GetLeft()), Num(win:GetRight()), RightEdge(win)
    local width = panel:GetWidth()
    if side ~= "left" and side ~= "right" then
        local screen = (Num(UIParent:GetWidth()) or 0) * UIParent:GetEffectiveScale() / win:GetEffectiveScale()
        local fitsRight = edge and edge + GAP + width <= screen
        local fitsLeft = left and left - GAP - width >= 0
        if fitsRight and not Taken(win, "right") then side = "right"
        elseif fitsLeft and not Taken(win, "left") then side = "left"
        else side = (fitsRight or not fitsLeft) and "right" or "left" end
    end
    panel:ClearAllPoints()
    if side == "left" then panel:SetPoint("TOPRIGHT", win, "TOPLEFT", -GAP, 0)
    else panel:SetPoint("TOPLEFT", win, "TOPRIGHT", (edge and right and edge - right or 0) + GAP, 0) end
end

function X.Fold(key, on)
    if on ~= nil then
        M.db.folded = M.db.folded or {}
        M.db.folded[key] = on or nil
    end
    return M.db.folded and M.db.folded[key] or false
end

function X.SpecName(key)
    if not key then return nil end
    local class = key:match("^(%u+)")
    for _, s in ipairs(X.Specs and class and X.Specs(class) or {}) do if s.key == key then return s.name, s end end
end

---------------------------------------------------------------------------
-- Stats
---------------------------------------------------------------------------
local function Percent(n) return n, One(n) .. "%" end
local function Whole(n) return n, ("%d"):format(floor(n + 0.5)) end
local function Sum3(a, b, c)
    a, b, c = Num(a), Num(b), Num(c)
    return a and b and c and a + b + c
end
local function Attribute(i)
    return function() return Num((select(2, UnitStat("player", i)))), Whole end
end
local function School(i) return function() return Num(Call("GetSpellBonusDamage", i)), Whole end end
local function AnySchool()
    local least
    for i = 2, 7 do
        local n = Num(Call("GetSpellBonusDamage", i))
        if not n then return nil end
        least = least and min(least, n) or n
    end
    return least, Whole
end
-- The best of melee, ranged and spells, as the game's own list shows it, or only one of them.
local HITS = { melee = { "CR_HIT_MELEE", "GetHitModifier" }, ranged = { "CR_HIT_RANGED", "GetRangedHitModifier" }, spell = { "CR_HIT_SPELL", "GetSpellHitModifier" } }
local function Hit(kind)
    local rating = _G[HITS[kind][1]]
    local extra, own = rating and Num(Call("GetCombatRatingBonus", rating)) or 0, Num(Call(HITS[kind][2]))
    return own and own + extra
end
local CRITS = { melee = "GetCritChance", ranged = "GetRangedCritChance", spell = "GetSpellCritChance" }

-- Which of the three a spec's hits are.
local function Kind()
    local _, s = X.SpecName(X.Spec and X.Spec())
    local role = s and s.role
    if role == "caster" or role == "healer" then return "spell", role elseif role == "ranged" then return "ranged", role end
    return "melee", role
end

local STATS = {
    STR = Attribute(1), AGI = Attribute(2), STA = Attribute(3),
    INT = Attribute(4), SPI = Attribute(5),
    AP = function() return Sum3(Call("UnitAttackPower", "player")), Whole end,
    RAP = function() return Sum3(Call("UnitRangedAttackPower", "player")), Whole end,
    DMG = AnySchool,
    HEAL = function() return Num(Call("GetSpellBonusHealing")), Whole end,
    HOLY = School(2), FIRE = School(3), NATURE = School(4),
    FROST = School(5), SHADOW = School(6), ARCANE = School(7),
    HIT = function() return Hit(Kind()), Percent end,
    CRIT = function() return Num(Call(CRITS[Kind()])), Percent end,
    HASTE = function()
        local kind = Kind()
        if kind == "spell" then return Num(Call("UnitSpellHaste", "player")), Percent end
        if kind == "melee" then return Num(Call("GetMeleeHaste")), Percent end
        local a, b = Call("GetRangedHaste")
        a, b = Num(a), Num(b)
        return a and a + (b or 0), Percent
    end,
    EXP = function() return Num((Call("GetExpertise"))), Percent end,
    MP5 = function()
        local _, casting = Call("GetManaRegen")
        casting = Num(casting)
        return casting and casting * 5, Whole
    end,
    DEF = function()
        local a, b = Call("UnitDefenseSkill", "player")
        a, b = Num(a), Num(b)
        return a and b and a + b, Whole
    end,
    DODGE = function() return Num(Call("GetDodgeChance")), Percent end,
    PARRY = function() return Num(Call("GetParryChance")), Percent end,
    BLOCK = function() return Num(Call("GetBlockChance")), Percent end,
    BLOCKVALUE = function() return Num(Call("GetShieldBlock")), Whole end,
    PIERCE = function() return Num(Call("GetSpellPenetration")), Whole end,
    ARP = function() return Num(Call("GetArmorPenetration")), Whole end,
    armor = function() return Num((select(2, Call("UnitArmor", "player")))), Whole end,
}
-- Without the "1%" the weights are per.
function X.StatName(stat) return ((X.STAT_NAMES and X.STAT_NAMES[stat] or stat):gsub(", 1%%$", "")) end
-- The game's average of what you wear, else our own sum.
function X.MyLevel(items) return Num((select(2, Call("GetAverageItemLevel")))) or X.Average(items) end

function X.StatNow(stat)
    local s = STATS[stat]
    if not s then return nil end
    local n, form = s()
    if not n then return nil end
    return form(n)
end

---------------------------------------------------------------------------
-- Caps
---------------------------------------------------------------------------
-- What it takes to never miss is in the game's own tooltip of the hit stat, per class: against raid
-- bosses, then against your level; melee, spells and, for those who can, a weapon in each hand.
local MISS = { boss = { melee = 8, spell = 17, dual = 27 }, level = { melee = 5, spell = 4, dual = 24 } }
local function Misses()
    local text = _G["CR_" .. (Class() or "") .. "_HIT_CAP_TOOLTIP"] or CR_DEFAULT_HIT_CAP_TOOLTIP
    local n = {}
    for v in (type(text) == "string" and text or ""):gmatch("(%d+[%.,]?%d*)%%%%") do n[#n + 1] = tonumber((v:gsub(",", "."))) end
    if #n == 6 then return { boss = { melee = n[1], spell = n[2], dual = n[3] }, level = { melee = n[4], spell = n[5], dual = n[6] } } end
    if #n == 4 then return { boss = { melee = n[1], spell = n[2] }, level = { melee = n[3], spell = n[4] } } end
    return MISS
end

local feature
function X.CapList(role)
    local out, kind = {}, Kind()
    local level = Num(UnitLevel("player")) or 60
    local against = feature:Opt("against")
    if against == "auto" then against = level >= 60 and "boss" or "level" end
    local boss = against == "boss"
    local whom = boss and "a raid boss" or "a target of your level"
    local miss = Misses()[against]
    if role ~= "healer" then
        local now = Hit(kind)
        if kind == "spell" then
            out[1] = { name = "Spell hit", now = now, need = miss.spell, percent = true,
                note = ("Spell hit needed to never miss %s. Talents that only affect some spells may not be included."):format(whom) }
        else
            local note = ("Hit needed to never miss %s."):format(whom)
            if kind == "melee" and Plain(Call("IsDualWielding")) and miss.dual then
                note = note .. (" That covers abilities while dual wielding; auto attacks need %s%%."):format(One(miss.dual))
            end
            out[1] = { name = "Hit", now = now, need = miss.melee, percent = true, note = note }
        end
        if kind == "melee" then
            -- The game's expertise tooltip: 6.5% dodge for a raid boss, 5% at your level.
            out[2] = { name = "Expertise", now = Num((Call("GetExpertise"))), need = boss and 6.5 or 5, percent = true,
                note = ("Expertise needed so %s can't dodge you. It can still parry from the front."):format(whom) }
        end
    end
    if role == "tank" then
        -- The game's own sums (PaperDollFrameStats): 5% to be hit critically, 0.04% less per point of
        -- defense above the attacker's weapon skill, which is five times its level.
        local a, b = Call("UnitDefenseSkill", "player")
        a, b = Num(a), Num(b)
        out[#out + 1] = { name = "Defense", now = a and b and a + b, need = (level + (boss and 3 or 0)) * 5 + 125,
            note = ("At this value %s can't crit you."):format(whom) }
    end
    return out
end

---------------------------------------------------------------------------
-- Where the most is to gain
---------------------------------------------------------------------------
-- { slot, id, percent } for the slots where our list has something better, most first. Going through the
-- lists takes a while, so it's a slot at a time.
local gains, scan
local function Best(slot, spec, worn)
    local best
    for i, e in ipairs(X.Rank(slot, spec) or {}) do
        if i > 6 then break end
        local id = type(e.item) == "table" and e.item.id or e.item
        if type(id) == "number" and not worn[id] then
            local c = X.Compare(id, spec)
            if c and (c.percent or 0) > 0 and (not best or c.percent > best.percent) then
                best = { slot = slot, id = id, percent = c.percent }
            end
        end
    end
    return best
end
local function Scan(f, done)
    local spec = X.Spec and X.Spec()
    if not (spec and X.Rank and X.Compare) then return end
    local at, found, worn = 0, {}, {}
    local mine = {}
    scan = mine
    for _, link in pairs((X.Worn("player"))) do worn[X.LinkID(link)] = true end
    local function Step()
        if scan ~= mine then return end
        if InCombatLockdown() then return f:After(5, Step) end
        at = at + 1
        local slot = X.GEAR[at]
        if not slot then
            table.sort(found, function(a, b) if a.percent ~= b.percent then return a.percent > b.percent end return a.slot < b.slot end)
            gains, scan = found, nil
            return done(f)
        end
        if slot ~= 12 and slot ~= 14 then       -- both rings and both trinkets are compared at once
            local ok, g = CF.Try("biggest upgrades", Best, slot, spec, worn)
            if ok and g then found[#found + 1] = g end
        end
        f:After(0.03, Step)
    end
    f:After(0.2, Step)
end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
local panel, sheet      -- the frame, and the rows in it
local kept              -- what was read last out of combat
local all = false       -- the tab with every stat
local WIDTH = 233       -- as wide as the game's own list
local TOP, FOOT = 78, 34

-- A weight says nothing by itself, so it's put in the stat your role's weights are measured in: "1% dodge is worth as much
-- as 11.3 stamina." With weights of your own that leave that stat out, your top stat takes its place.
local MEASURE = { tank = "STA", healer = "HEAL", caster = "DMG", melee = "AP", ranged = "AP" }

local function Read(f)
    if InCombatLockdown() or CF.IsSecret((UnitStat("player", 1))) then return kept end
    local k = { items = X.Worn("player"), stats = {} }
    k.level = Num(UnitLevel("player")) or 0
    k.spec = X.Spec and X.Spec() or nil
    k.specName = X.SpecName(k.spec)
    local _, spec = X.SpecName(k.spec)
    if X.GearScore then k.score, k.whole = X.GearScore("player") end
    k.average = X.MyLevel(k.items)
    local weights, order = k.spec and X.Weights and X.Weights(k.spec) or {}, {}
    for stat, worth in pairs(weights) do
        if STATS[stat] and type(worth) == "number" and worth > 0 then order[#order + 1] = stat end
    end
    table.sort(order, function(a, b) if weights[a] ~= weights[b] then return weights[a] > weights[b] end return a < b end)
    for i = 1, min(#order, f:Opt("many")) do
        local n, text = X.StatNow(order[i])
        if text then k.stats[#k.stats + 1] = { order[i], text, weights[order[i]], n * weights[order[i]], n } end
    end
    k.most = 0
    local top
    for _, s in ipairs(k.stats) do if s[4] > k.most then k.most, top = s[4], s[1] end end
    k.measure = spec and MEASURE[spec.role]
    if not (k.measure and (weights[k.measure] or 0) > 0) then k.measure = top end
    k.measureWeight = weights[k.measure]
    k.limits = k.spec and X.Caps and X.Caps(k.spec) or {}
    k.all = {}
    for _, stat in ipairs(X.STAT_ORDER or {}) do
        local n, text = X.StatNow(stat)
        if text and n > 0 then k.all[#k.all + 1] = { stat, text } end
    end
    k.caps = X.CapList(spec and spec.role)
    k.sets = X.WornSets(k.items)
    k.bare = X.Unenchanted(k.items, k.level)
    kept = k
    return k
end

local function GoTo(slot)
    if X.OpenSlot then X.OpenSlot(slot) else CF.Open("best", "lists") end
end
X.GoToSlot = GoTo

-- Rows both panels share.
function X.SetRows(rows, sets)
    if #sets == 0 then return end
    rows[#rows + 1] = { header = true, text = "Sets" }
    for _, s in ipairs(sets) do
        rows[#rows + 1] = { text = s.name, value = ("%d of %d"):format(s.have, s.size), tip = function(tt)
            tt:AddLine(s.name, 1, 0.82, 0)
            for _, b in ipairs(s.bonus) do
                local on = b.n <= s.have
                tt:AddLine(("%d pieces: %s"):format(b.n, X.BonusText(b)), on and 0.4 or 0.6, on and 0.87 or 0.6, on and 0.4 or 0.6, true)
            end
            if s.next then tt:AddLine(("%d more for the next bonus"):format(s.next - s.have), 1, 1, 1) end
        end }
    end
end
function X.BonusText(b)
    local out = {}
    for stat, n in pairs(b.stats or {}) do
        if type(n) == "number" then out[#out + 1] = ("%s +%s"):format(X.StatName(stat), One(n)) end
    end
    table.sort(out)
    for _, e in ipairs(b.unknown or {}) do out[#out + 1] = type(e) == "table" and tostring(e.text or e[1] or "") or tostring(e) end
    return #out > 0 and table.concat(out, ", ") or "unknown effect"
end
function X.BareRows(rows, bare, items, click)
    if #bare == 0 then return end
    rows[#rows + 1] = { header = true, text = "No Enchant", value = #bare }
    for _, slot in ipairs(bare) do
        rows[#rows + 1] = { text = X.SlotName(slot), click = click and function() click(slot) end or nil, tip = function(tt)
            tt:SetHyperlink(items[slot])
            if click then Hint(tt, "Click to view BiS for this slot") end
        end }
    end
end

local function CapRow(c)
    local unit = c.percent and "%" or ""
    if not c.now then return { text = c.name, value = "?" } end
    local lacks = c.need - c.now
    local value = ("%s%s of %s%s"):format(One(c.now), unit, One(c.need), unit)
    return { text = c.name, value = C(lacks <= 0.04 and W.GREEN or W.YELLOW, value), tip = function(tt)
        tt:AddLine(c.name, 1, 0.82, 0)
        tt:AddLine(c.note, 1, 1, 1, true)
        if lacks > 0.04 then tt:AddLine(("%s%s missing"):format(One(lacks), unit), 1, 0.8, 0.2)
        elseif lacks < -0.04 then tt:AddLine(("%s%s over the cap"):format(One(-lacks), unit), 0.4, 0.87, 0.4) end
    end }
end

local function Small(stat) return (X.StatName(stat):gsub("^%u", string.lower)) end
local function Amount(n) return One(n) == "0" and ("%.2f"):format(n) or One(n) end
local function StatTip(tt, k, s)
    local stat, text, weight, total = s[1], s[2], s[3], s[4]
    local base, each = k.measure, k.measureWeight
    if not base then return end
    if stat == base then
        return tt:AddLine(("The baseline for %s: your other stats are compared to it."):format(k.specName or "your spec"), 1, 1, 1, true)
    end
    local cap = (stat == "HIT" or stat == "EXP") and k.limits[stat] or nil      -- defense's is counted from gear alone
    local over = cap and s[5] > cap[1]
    tt:AddLine(("1%s %s is worth as much as %s %s%s."):format(text:find("%%$") and "%" or "", Small(stat), Amount(weight / each), Small(base),
        cap and ", up to the cap" or ""), 1, 1, 1, true)
    -- Past the cap a point does less, so the sum would promise too much
    if total > 0 and not over then
        tt:AddLine(("Your %s adds up to %s %s."):format(text, Amount(total / each), Small(base)), 1, 1, 1, true)
    end
end

local function Rows(f, k)
    local rows = {}
    if InCombatLockdown() then rows[1] = { text = C(W.YELLOW, k and "In combat: showing earlier values" or "Updates after combat") } end
    if not k then return rows end
    if all then
        rows[#rows + 1] = { header = true, text = "All Stats" }
        for _, s in ipairs(k.all) do rows[#rows + 1] = { text = X.StatName(s[1]), value = s[2] } end
        return rows
    end
    if f:Opt("stats") and #k.stats > 0 then
        rows[#rows + 1] = { header = true, text = "BiS for " .. (k.specName or "you"), value = C(W.GREY, "you"), click = function() CF.Open("best", "weights") end,
            tip = function(tt)
                tt:AddLine(k.specName or k.spec, 1, 0.82, 0)
                tt:AddLine("Bars show how much each stat contributes relative to your top stat, based on your stat weights.", 1, 1, 1, true)
                Hint(tt, "Click to view stat weights")
            end }
        for _, s in ipairs(k.stats) do
            rows[#rows + 1] = { text = X.StatName(s[1]), value = s[2], bar = k.most > 0 and max(0, s[4] / k.most) or 0, tip = function(tt)
                tt:AddLine(X.StatName(s[1]), 1, 0.82, 0)
                StatTip(tt, k, s)
            end }
        end
    end
    if f:Opt("caps") and #k.caps > 0 then
        rows[#rows + 1] = { header = true, text = "Caps" }
        for _, c in ipairs(k.caps) do rows[#rows + 1] = CapRow(c) end
    end
    if f:Opt("gains") and gains and #gains > 0 then
        rows[#rows + 1] = { header = true, text = "Biggest Upgrades" }
        for i = 1, min(#gains, f:Opt("manyGains")) do
            local g = gains[i]
            rows[#rows + 1] = { text = X.SlotName(g.slot):gsub(" 1$", ""), value = C(W.GREEN, "+" .. One(g.percent) .. "%"), click = function() GoTo(g.slot) end,
                tip = function(tt)
                    tt:SetHyperlink("item:" .. g.id)
                    Hint(tt, "The top score in our lists for this slot. Click to view the list")
                end }
        end
    end
    if f:Opt("enchants") then X.BareRows(rows, k.bare, k.items, GoTo) end
    if f:Opt("sets") then X.SetRows(rows, k.sets) end
    return rows
end

-- The game's list of stats, while it's there to stand on
local function Pane()
    local p = _G.CharacterStatsPaneScrollBox
    return p and p.GetRight and p or nil
end

local function MakePanel(f)
    panel = CreateFrame("Frame", "ConvrgeForeverGearPanel", PaperDollFrame, "BackdropTemplate")
    W.Flat(panel, 0.067, 0.067, 0.067, 1, 0.17, 0.17, 0.17, 1)
    panel:EnableMouse(true)
    panel.head = W.AccentText(panel, 11)
    panel.head:SetPoint("TOP", 0, -10)
    panel.head:SetText("GEAR SCORE")
    panel.score = W.AccentText(panel, 28)
    panel.score:SetPoint("TOP", 0, -22)
    panel.level = W.Text(panel, 11, 0.65, 0.68, 0.72)
    panel.level:SetPoint("TOP", 0, -57)
    panel.over = CreateFrame("Frame", nil, panel)
    panel.over:SetPoint("TOPLEFT", 40, 0)
    panel.over:SetPoint("BOTTOMRIGHT", panel, "TOPRIGHT", -40, -TOP)
    panel.over:EnableMouse(true)
    W.Tooltip(panel.over, "Our own score, based on the item level and quality of your gear.")
    panel.fold = W.IconButton(panel, "close", 20, function() X.Fold("character", true); f:Draw() end, "Hide: show the "
        .. "default stats")
    panel.fold:SetPoint("TOPRIGHT", -5, -6)
    panel.scroll = W.Scroll(panel)
    panel.scroll:SetPoint("BOTTOMRIGHT", -4, FOOT)
    sheet = CF.Crafts.Sheet(panel.scroll.body, WIDTH - 16)
    sheet:SetBackdrop(nil)
    sheet:SetPoint("TOPLEFT")
    panel.tabs = W.Tabs(panel, { { "spec", "Your spec" }, { "all", "All stats" } }, function(key) all = key == "all"; f:Draw() end)
    panel.tabs:SetPoint("BOTTOMLEFT", 8, 5)
    -- Put away, a small button stays to bring it back.
    panel.back = W.IconButton(PaperDollFrame, "progress", 26, function() X.Fold("character", false); f:Draw() end, "Your "
        .. "gear: score, stats, caps and upgrades")
    panel.back:SetFrameLevel(PaperDollFrame:GetFrameLevel() + 520)
    W.OnAccent(function(r, g, b) panel.back:Tint(r, g, b) end)
    -- The best there is for you, on the strip above the model
    panel.best = CreateFrame("Button", nil, PaperDollFrame)
    panel.best:SetSize(104, 20)
    panel.best:SetFrameLevel(PaperDollFrame:GetFrameLevel() + 520)
    local cup = W.Icon(panel.best, "best", 15, 1, 0.70, 0.28)
    cup:SetPoint("LEFT")
    local text = W.AccentText(panel.best, 12)
    text:SetPoint("LEFT", cup, "RIGHT", 5, 0)
    text:SetText("BiS List")
    panel.best:SetScript("OnClick", function() if X.OpenLists then X.OpenLists() else CF.Open("best", "lists") end end)
    W.Tooltip(panel.best, "BiS picks for each slot and where to get them")
end

-- Where the game's list is, or beside the window as high as that.
local function PlacePanel(f)
    local pane = f:Opt("place") == "inside" and Pane()
    panel.inside = pane and true or false
    panel:SetParent(pane or PaperDollFrame)
    panel:SetFrameLevel((pane or PaperDollFrame):GetFrameLevel() + (pane and 60 or 5))
    panel:ClearAllPoints()
    if pane then panel:SetAllPoints(pane)
    else
        panel:SetSize(WIDTH, max(320, Num(CharacterFrame:GetHeight()) or 420))
        X.Dock(panel, CharacterFrame, f:Opt("place"))
    end
    panel.back:ClearAllPoints()
    if pane then
        panel.back:SetParent(pane)
        panel.back:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -2, 24)
    else
        panel.back:SetParent(PaperDollFrame)
        panel.back:SetPoint("TOPRIGHT", CharacterFrame, "TOPRIGHT", -30, 0)
    end
    local strip = _G.CharacterFrameLeftPaneHost
    panel.best:ClearAllPoints()
    panel.best:SetPoint("TOPLEFT", strip or CharacterFrame, "TOPLEFT", 14, strip and -8 or -30)
end

local function Draw(f)
    local open = PaperDollFrame and PaperDollFrame:IsVisible()
    if not (f.active and open) then
        if panel and not f.active then panel:Hide(); panel.back:Hide(); panel.best:Hide() end
        return
    end
    if not panel then
        MakePanel(f)
        W.ApplySkin()
    end
    PlacePanel(f)
    local folded = X.Fold("character")
    panel:SetShown(not folded)
    panel.back:SetShown(folded)
    panel.best:SetShown(f:Opt("bisButton") and X.BIS ~= nil and X.BIS.list ~= nil and X.BIS.list.active or false)
    if folded then return end
    local k = Read(f)
    local score = f:Opt("score") and k and k.score
    panel.head:SetShown(score and true or false)
    panel.score:SetText(score and score .. (k.whole and "" or "+") or "")
    panel.level:SetText(k and ("Average item level %s"):format(One(floor(k.average * 10) / 10)) or "")
    panel.level:ClearAllPoints()
    panel.level:SetPoint("TOP", 0, score and -57 or -10)
    panel.scroll:SetPoint("TOPLEFT", 4, -(score and TOP or 30))
    panel.tabs.list[1].text:SetText(k and k.specName or "Your spec")
    panel.tabs:Select(all and "all" or "spec")
    panel.tabs:Place(WIDTH - 12)
    local rows = Rows(f, k)
    for _, r in ipairs(rows) do if r.header then r.text = r.text:upper() end end
    sheet:Fill(rows)
    panel.scroll:SetContentHeight(sheet:GetHeight())
    if f:Opt("gains") and not gains and not scan and not InCombatLockdown() then Scan(f, Draw) end
end

local function Soon(f)
    if f.soon or not (PaperDollFrame and PaperDollFrame:IsVisible()) then return end
    f.soon = true
    f:After(0.2, function() f.soon = nil; Draw(f) end)
end
local function Changed(f) gains, scan = nil, nil; Soon(f) end

-- A frame of ours in the window tells us when it opens.
local function Attach(f)
    if PaperDollFrame and not f.host then
        f.host = CreateFrame("Frame", nil, PaperDollFrame)
        f.host:SetScript("OnShow", function() if f.active then Draw(f) end end)
    end
    Draw(f)
end

feature = CF:NewFeature("best", {
    key = "characterPanel", version = 2, label = "Character window panel", page = "character", group = "Character "
        .. "& Inspect Windows",
    tip = "Shows gear score, key stats, caps, set bonuses, missing enchants and your biggest upgrades over the default stats.",
    options = {
        { key = "place", label = "Position", kind = "choice", default = "inside",
            choices = { { "inside", "Over the default stats" }, { "auto", "Beside, wherever there's room" }, { "right", "Beside, right" }, { "left", "Beside, left" } } },
        { key = "bisButton", label = "BiS list button", default = true },
        { key = "score", label = "Gear score", default = true },
        { key = "stats", label = "Key stats for your spec", default = true },
        { key = "many", label = "Number of stats", kind = "stepper", min = 2, max = 16, step = 1, big = 3, default = 10, was = 6, when = function(f) return f:Opt("stats") end },
        { key = "caps", label = "Caps", default = true },
        { key = "against", label = "Caps against", kind = "choice", default = "auto",
            choices = { { "auto", "Raid bosses at 60" }, { "boss", "Raid bosses" }, { "level", "Current level" } }, when = function(f) return f:Opt("caps") end },
        { key = "sets", label = "Set bonuses", default = true },
        { key = "enchants", label = "Missing enchants", default = true },
        { key = "gains", label = "Slots with the biggest upgrades", default = true, tip = "Click one to view its BiS list." },
        { key = "manyGains", label = "Number of slots", kind = "stepper", min = 1, max = 8, step = 1, big = 2, default = 3, when = function(f) return f:Opt("gains") end },
    },
    events = {
        PLAYER_EQUIPMENT_CHANGED = Changed, PLAYER_LEVEL_UP = Changed, UNIT_STATS = Soon, UNIT_AURA = function(f, unit) if Plain(unit) == "player" then Soon(f) end end,
        GET_ITEM_INFO_RECEIVED = Soon, PLAYER_REGEN_ENABLED = Soon,
        -- The game says it's a fight a moment later.
        PLAYER_REGEN_DISABLED = Soon,
        INSPECT_READY = Soon, PLAYER_ENTERING_WORLD = Attach,
    },
    Draw = Draw,
    Enable = function(f)
        f.soon, gains, scan = nil, nil, nil
        if X.OnChange and not f.listens then
            f.listens = true
            X.OnChange(function() if f.active then Changed(f) end end)
        end
        Attach(f)
    end,
    Changed = Draw,
    Disable = function(f) scan = nil; Draw(f) end,
})

---------------------------------------------------------------------------
-- The flat look
---------------------------------------------------------------------------
-- The window's own art, made see-through over a plain dark back. EllesmereUI's skin does the whole window its
-- own way, so ours stays out while that's on.
local skin, back
local faded = {}        -- [region or frame] = its opacity before
local function Art()
    local list, frame = {}, CharacterFrame
    local function Add(o) if type(o) == "table" and o.SetAlpha then list[#list + 1] = o end end
    local function Regions(o) for _, x in ipairs(type(o) == "table" and { o:GetRegions() } or {}) do if x:IsObjectType("Texture") then Add(x) end end end
    Add(frame.NineSlice); Add(frame.PortraitContainer); Add(frame.Bg); Add(frame.TopTileStreaks)
    Regions(frame.LeftPaneHost); Regions(frame.RightPaneHost)
    for _, child in ipairs(type(frame.RightPaneHost) == "table" and { frame.RightPaneHost:GetChildren() } or {}) do Regions(child) end
    Add(PaperDollFrame.TopBackgroundStripHost)
    local scene = _G.CharacterModelScene
    for _, k in ipairs({ "BackgroundTopLeft", "BackgroundTopRight", "BackgroundBotLeft", "BackgroundBotRight", "BackgroundOverlay" }) do Add(scene and scene[k]) end
    for _, slot in ipairs(X.GEAR) do Add(_G[X.SlotButton("Character", slot) .. "Frame"]) end
    Add(_G.CharacterShirtSlotFrame); Add(_G.CharacterTabardSlotFrame)
    return list
end
local function Dress(f)
    if not (CharacterFrame and PaperDollFrame) then return end
    local on = f.active and not W.EUIThere()
    if on and not back then
        back = CreateFrame("Frame", nil, CharacterFrame, "BackdropTemplate")
        back:SetAllPoints(CharacterFrame)
        back:SetFrameLevel(CharacterFrame:GetFrameLevel())
        W.Flat(back, 0.067, 0.067, 0.067, 0.97, 0.2, 0.2, 0.2, 1)
        local line = back:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 1, 1, 0.07)
        line:SetHeight(1)
        line:SetPoint("TOPLEFT", 1, -22)
        line:SetPoint("TOPRIGHT", -1, -22)
        back.watch = CreateFrame("Frame", nil, CharacterFrame)
        back.watch:SetScript("OnShow", function() if skin.active then Dress(skin) end end)
        W.OnSkinChanged(function() Dress(skin) end)
    end
    if back then back:SetShown(on) end
    if on then
        for _, o in ipairs(Art()) do
            local a = Num(o:GetAlpha())
            if a and a > 0 then faded[o] = a; o:SetAlpha(0) end
        end
    else
        for o, a in pairs(faded) do o:SetAlpha(a) end
        wipe(faded)
    end
end
skin = CF:NewFeature("best", {
    key = "characterSkin", label = "Dark character window", page = "character", group = "Character & Inspect Windows",
    tip = "Replaces the default window art with a dark background in your theme's color. Not used with EllesmereUI's skin.",
    events = { PLAYER_ENTERING_WORLD = Dress },
    Enable = Dress, Disable = Dress,
})
