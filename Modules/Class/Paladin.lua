-- Paladin: the blessing bar. One button per class in the group (left click a greater blessing,
-- right click a single one, on the next one who needs it), one for whatever is next, and your
-- aura, seal and Righteous Fury. What a button casts, and on whom, is only set out of combat.
--
-- Who gives what: each paladin has a row, class by class. What nobody set by hand is worked out
-- the same way on everyone's client (Plan), from who the paladins are and what they can cast. A
-- row set by hand is shared between ConvrgeForever users on the topic "bless":
--   "<?|!>:<can>:<CLASS><code>,..."   my row; a "?" asks for the others'
--   "S:<CLASS><code>:<paladin>"       the leader (or an assistant) sets that paladin's
-- PallyPower users get and send theirs on its channel (BlessSync.lua). It works nothing out by
-- itself, so it's told what our row comes to, and a class it has nothing for is N.
-- Codes: M Might, W Wisdom, K Kings, N none, A work it out. A class not in a row is A.
--
-- On this client (build 1.60.1.71619) blessings and greater blessings both last an hour, there's
-- one per paladin on each person, and Salvation, Sanctuary and Light are gone.
--
-- Saved per character: char.blessings = { mine = { [class] = code }, who = { [name] = code },
-- noted = { [paladin] = { [class] = code } } }: noted is what you wrote down for paladins
-- without an addon to share with. led = { row = { [class] = code }, who = { [name] = code | "A" }, aura }
-- is what a PallyPower raid leader gave you: it goes before your own and is gone with the group.

local _, CF = ...
local Class = CF.Class

if not Class.Page({ "PALADIN" }, { key = "blessings", label = "Blessings", summary = "blessings" }) then return end

local W, D, Plain, Sync = CF.W, CF.Display, CF.Plain, Class.BlessSync
local C, Known = W.C, Class.Known

---------------------------------------------------------------------------
-- Spells: every rank with the level it's learned at
---------------------------------------------------------------------------
local BLESS = {
    M = { label = "Might", ids = { 19740, 19834, 19835, 19836, 19837, 19838, 25291 }, levels = { 4, 12, 22, 32, 42, 52, 60 },
        greater = { 25782, 25916 }, greaterLevels = { 52, 60 } },
    W = { label = "Wisdom", ids = { 19742, 19850, 19852, 19853, 19854, 25290 }, levels = { 14, 24, 34, 44, 54, 60 },
        greater = { 25894, 25918 }, greaterLevels = { 54, 60 } },
    K = { label = "Kings", ids = { 20217 }, levels = { 20 }, greater = { 25898 }, greaterLevels = { 60 } },
}
local CODES = { "M", "W", "K" }
local ORDER = { "A", "M", "W", "K", "N" }                 -- what a click goes through
local SYMBOL = 21177                                       -- Symbol of Kings, one per greater blessing
local AURAS = {
    { "devotion", "Devotion Aura", 465, 10290, 643, 10291, 1032, 10292, 10293 },
    { "retribution", "Retribution Aura", 7294, 10298, 10299, 10300, 10301 },
    { "concentration", "Concentration Aura", 19746 },
    { "shadow", "Shadow Resistance Aura", 19876, 19895, 19896 },
    { "frost", "Frost Resistance Aura", 19888, 19897, 19898 },
    { "fire", "Fire Resistance Aura", 19891, 19899, 19900 },
}
local SEALS = {
    { "righteousness", "Seal of Righteousness", 20154, 21084, 20287, 20288, 20289, 20290, 20291, 20292, 20293 },
    { "crusader", "Seal of the Crusader", 21082, 20162, 20305, 20306, 20307, 20308 },
    { "command", "Seal of Command", 20375, 20915, 20918, 20919, 20920 },
    { "fury", "Seal of Fury", 1311649, 1311656, 20163, 20419, 20421, 20422, 20423 },
    { "justice", "Seal of Justice", 20164 },
    { "light", "Seal of Light", 20165, 20347, 20348, 20349 },
    { "wisdom", "Seal of Wisdom", 20166, 20356, 20357 },
    { "martyrdom", "Seal of Martyrdom", 407798 },
}
local FURY = { "rf", "Righteous Fury", 25780, 407627 }

-- What a class wants, best first. Might here is melee attack power only, so it's a hunter's last.
local CLASSES = { "WARRIOR", "ROGUE", "HUNTER", "DRUID", "SHAMAN", "PALADIN", "PRIEST", "MAGE", "WARLOCK" }
local WISH = {
    WARRIOR = { "M", "K" }, ROGUE = { "M", "K" }, HUNTER = { "K", "W", "M" }, DRUID = { "W", "K", "M" }, SHAMAN = { "W", "K", "M" },
    PALADIN = { "W", "K", "M" }, PRIEST = { "W", "K" }, MAGE = { "W", "K" }, WARLOCK = { "K", "W" },
}
local ROLE = { TANK = { "K", "M" }, HEALER = { "W", "K" } }

local function Name(id) return Plain(C_Spell.GetSpellName(id)) end
local function Icon(id) return Plain(C_Spell.GetSpellTexture(id)) or 134400 end
local function ClassName(token) return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token:sub(1, 1) .. token:sub(2):lower() end
local function ClassColor(token)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    return c and { c.r, c.g, c.b } or { 1, 1, 1 }
end

-- The highest rank you know that takes on someone of this level: a blessing works on
-- people up to ten levels below the one it's learned at.
local function Rank(ids, levels, level)
    for i = #ids, 1, -1 do
        if Known(ids[i]) and (not level or level < 1 or levels[i] - 10 <= level) then return ids[i] end
    end
end

---------------------------------------------------------------------------
-- The group
---------------------------------------------------------------------------
local INSTANCE = LE_PARTY_CATEGORY_INSTANCE or 2
local feature
local roster, byUnit, paladins = {}, {}, {}
-- roster: { unit, name, key, class, role, group, me, state, left, at }; paladins: keys, sorted
local heard = {}      -- [paladin key] = { can = "MWK", row = { [class] = code }, pp, free } from their client (pp: PallyPower's)

local function FullName(unit)
    if unit == "player" then return CF.PlayerName() end
    local name, second = UnitName(unit)
    name, second = Plain(name), Plain(second)
    if type(name) ~= "string" or name == "" or name == UNKNOWNOBJECT then return nil end
    if type(second) ~= "string" or second == "" then return name end
    local unique = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    local sep = Constants and Constants.CharacterNameSeparatorConsts
    return name .. (unique and (sep and sep.CHARACTERNAME_SURNAME_SEPARATOR or " ") or "-") .. second
end
local function Key(name) return (name:gsub("%-", " "):lower()) end

local function MyKey()
    local n = CF.PlayerName()
    return n and Key(n) or "?"
end

-- Who sent this. A name without its surname only counts when it fits one person.
local function ByName(sender)
    sender = Key(sender)
    local first, found = sender:match("^%S+"), nil
    for _, m in ipairs(roster) do
        if m.key == sender then return m end
        if m.key:match("^%S+") == first and not (m.key:find(" ", 1, true) and sender:find(" ", 1, true)) then
            if found then return nil end
            found = m
        end
    end
    return found
end

local function Data()
    local c = feature.module.char
    c.blessings = c.blessings or {}
    local d = c.blessings
    d.mine, d.who, d.noted = d.mine or {}, d.who or {}, d.noted or {}
    return d
end

local can             -- kept until the next look at the group
local function MyCan()
    if can then return can end
    local s = ""
    for _, code in ipairs(CODES) do
        local b = BLESS[code]
        if Rank(b.ids, b.levels) then s = s .. code end
    end
    can = s
    return s
end

local function ReadRoster()
    local old = {}
    for _, m in ipairs(roster) do old[m.key] = m end
    roster, byUnit, paladins = {}, {}, {}
    local raid = Plain(IsInRaid())
    local function Add(unit, group)
        if not Plain(UnitExists(unit)) then return end
        local name, _, class = FullName(unit), UnitClass(unit)
        class = Plain(class)
        if not name or not WISH[class] then return end
        local key = Key(name)
        local was = old[key]
        local m = { unit = unit, name = name, key = key, class = class, group = group, me = key == MyKey(),
            role = Plain(UnitGroupRolesAssigned and UnitGroupRolesAssigned(unit)), level = Plain(UnitLevel(unit)) }
        if was then m.state, m.left, m.at, m.had = was.state, was.left, was.at, was.had end
        roster[#roster + 1], byUnit[unit] = m, m
        if class == "PALADIN" then paladins[#paladins + 1] = key end
    end
    if raid then
        for i = 1, Plain(GetNumGroupMembers()) or 0 do
            local group = GetRaidRosterInfo and select(3, GetRaidRosterInfo(i))
            Add("raid" .. i, Plain(group))
        end
    else
        Add("player")
        for i = 1, Plain(IsInGroup()) and 4 or 0 do Add("party" .. i) end
    end
    table.sort(paladins)
    for key in pairs(heard) do
        local m = ByName(key)
        if not (m and m.key == key and m.class == "PALADIN") then heard[key] = nil end
    end
end

---------------------------------------------------------------------------
-- Who gives what
---------------------------------------------------------------------------
-- What a paladin's row says for a class, nil when it's to be worked out.
local function RowOf(key, class)
    local d = Data()
    local row
    if key == MyKey() then
        row = d.led and d.led.row[class] and d.led.row or d.mine
    elseif heard[key] then row = heard[key].row else row = d.noted[key] end
    local code = row and row[class]
    return code ~= "A" and code or nil
end

local function CanCast(key, code)
    if key == MyKey() then return MyCan():find(code, 1, true) ~= nil end
    return not heard[key] or heard[key].can:find(code, 1, true) ~= nil
end

-- { [paladin] = code } for a class: what's set by hand first, then each paladin in turn takes
-- the best that's left.
local function Plan(class, wish)
    local out, taken = {}, {}
    for _, key in ipairs(paladins) do
        local code = RowOf(key, class)
        if code then out[key] = code; taken[code] = true end
    end
    for _, key in ipairs(paladins) do
        if not out[key] then
            for _, code in ipairs(wish) do
                if not taken[code] and CanCast(key, code) then out[key] = code; taken[code] = true; break end
            end
        end
    end
    return out
end

local plans = {}      -- [class or role .. class] = Plan(...), until something changes
local function Mine(class, role)
    local id = (role or "") .. class
    plans[id] = plans[id] or Plan(class, role and ROLE[role] or WISH[class])
    local code = plans[id][MyKey()]
    return code and BLESS[code] and MyCan():find(code, 1, true) and code or nil
end

-- What I give this person, and whether that's something else than their class gets.
local function For(m)
    local class = Mine(m.class)
    local d = Data()
    local who = d.led and d.led.who[m.key] or d.who[m.key]
    if who == "N" then return nil, true end
    if who and BLESS[who] and MyCan():find(who, 1, true) then return who, who ~= class end
    if feature:Opt("roles") and ROLE[m.role] and WISH[m.class] and not RowOf(MyKey(), m.class) then
        local code = Mine(m.class, m.role)
        if code then return code, code ~= class end
    end
    return class, false
end

---------------------------------------------------------------------------
-- Who has it. state: "on", "soon" (runs out before long), "missing", "unknown" (hidden or
-- out of sight), "away" (offline or dead). What was seen stays while buffs are hidden.
---------------------------------------------------------------------------
local HOUR = 3600
local hidden = false

-- Can this blessing be read? The game may hide some spells' buffs and not others.
local function Readable(code)
    local S, b = C_Secrets, BLESS[code]
    if not (S and S.ShouldSpellAuraBeSecret) then return not Class.AurasHidden() end
    for _, list in ipairs({ b.ids, b.greater }) do
        for _, id in ipairs(list) do if Plain(S.ShouldSpellAuraBeSecret(id)) ~= false then return false end end
    end
    return true
end

local function Seconds(m) return m.left and m.left - (GetTime() - m.at) end

local function Judge(m)
    if m.state == "on" or m.state == "soon" then
        local left = Seconds(m)
        if left then m.state = left <= 0 and "missing" or left < feature:Opt("soon") * 60 and "soon" or "on" end
    end
end

local function ReadMember(m, readable)
    m.code, m.special = For(m)
    if not m.code then m.state = nil return end
    if Plain(UnitIsConnected(m.unit)) == false or Plain(UnitIsDeadOrGhost(m.unit)) then m.state = "away" return end
    if m.had ~= m.code then m.state, m.had = "unknown", m.code end       -- what was seen was another blessing
    if m.state == "away" or not m.state then m.state = "unknown" end
    if readable[m.code] == nil then readable[m.code] = Readable(m.code) end
    if not readable[m.code] then hidden = true return Judge(m) end
    if not m.me and not Plain(UnitIsVisible(m.unit)) then return Judge(m) end
    local get, b = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName, BLESS[m.code]
    if not get then m.state = "unknown" return end
    local best
    for _, id in ipairs({ b.greater[1], b.ids[1] }) do
        local name = Name(id)
        if not name then m.state = "unknown" return end
        local a = get(m.unit, name, "HELPFUL")
        if a then
            if CF.IsSecret(a) or CF.IsSecret(a.expirationTime) then hidden = true return Judge(m) end
            local ends = Plain(a.expirationTime) or 0
            local left = ends > 0 and ends - GetTime() or HOUR
            if left > (best or -1) then
                best = left
                local whole = ends > 0 and Plain(a.duration)
                m.whole = type(whole) == "number" and whole > 0 and whole or HOUR
            end
        end
    end
    m.left, m.at = best, GetTime()
    m.state = best and "on" or "missing"
    Judge(m)
end

-- Raid groups past the ones you set aren't ours to bless.
local function Counts(m) return m.state ~= nil and (not m.group or m.group <= feature:Opt("groups")) end
local function Needs(m) return m.state == "missing" or m.state == "soon" end

---------------------------------------------------------------------------
-- What a click does: { spell, unit, name }
---------------------------------------------------------------------------
local function InRange(id, m)
    if m.me then return true end
    local fn = C_Spell.IsSpellInRange
    return fn and Plain(fn(id, m.unit))
end

-- Who first: in range, then in need, then whoever's runs out soonest.
local function Better(a, ra, b, rb)
    if not b then return true end
    if ra ~= rb then return ra end
    if Needs(a) ~= Needs(b) then return Needs(a) end
    return (a.state == "missing" and -1 or Seconds(a) or HOUR) < (b.state == "missing" and -1 or Seconds(b) or HOUR)
end

local function Single(list)
    local best, bestRange, bestID
    for _, m in ipairs(list) do
        local b = BLESS[m.code]
        local id = m.state ~= "away" and Rank(b.ids, b.levels, m.level)
        if id then
            local r = InRange(id, m) == true
            if Better(m, r, best, bestRange) then best, bestRange, bestID = m, r, id end
        end
    end
    return best and { spell = bestID, unit = best.unit, name = best.name, needs = Needs(best), near = bestRange }
end

local function Greater(list, code)
    if not code or (Plain(C_Item.GetItemCount(SYMBOL)) or 0) < 1 then return nil end
    local b, n, best, bestRange, bestID, all = BLESS[code], 0, nil, nil, nil, true
    local needs = false
    for _, m in ipairs(list) do
        if not m.special and m.state ~= "away" then
            n = n + 1
            needs = needs or Needs(m)
            local id = Rank(b.greater, b.greaterLevels, m.level)
            local r = id and InRange(id, m) == true
            all = all and r
            if id and Better(m, r, best, bestRange) then best, bestRange, bestID = m, r, id end
        elseif m.state == "away" then
            all = false
        end
    end
    if not best or n < feature:Opt("many") or (feature:Opt("wait") and not all) then return nil end
    return { spell = bestID, unit = best.unit, name = best.name, needs = needs, near = bestRange, greater = true }
end

---------------------------------------------------------------------------
-- The bar
---------------------------------------------------------------------------
local bar, view
local buttons, order = {}, {}      -- by key; the ones showing, in order
local previewing = false
local groups = {}                  -- [class] = { list, code, missing, soon, unknown, left, greater, single }
local EXTRAS = { "aura", "seal", "rf", "next" }      -- yours, then the group's
local NEXT = "ConvrgeForeverBlessNext"
_G["BINDING_NAME_CLICK " .. NEXT .. ":LeftButton"] = "Next blessing"

local function Clock(left)
    if left >= 90 then return math.floor(left / 60 + 0.5) .. "m" end
    return math.max(0, math.ceil(left)) .. "s"
end

-- Someone with a blessing of their own is put right after their class got its greater one.
local function Gather()
    hidden, plans, can = false, {}, nil
    wipe(groups)
    local readable = {}
    for _, m in ipairs(roster) do
        ReadMember(m, readable)
        if Counts(m) then
            local g = groups[m.class]
            if not g then
                g = { list = {}, missing = 0, soon = 0, unknown = 0 }
                groups[m.class] = g
            end
            g.list[#g.list + 1] = m
            if m.state == "missing" or m.state == "soon" or m.state == "unknown" then g[m.state] = g[m.state] + 1 end
            local left = (m.state == "on" or m.state == "soon") and Seconds(m)
            if left and (not g.left or left < g.left) then g.left, g.whole = left, m.whole end
        end
    end
    for class, g in pairs(groups) do
        g.code = Mine(class)
        g.greater, g.single = Greater(g.list, g.code), Single(g.list)
    end
end

-- Whatever is next over all classes: greater ones first if you want those, someone in range first.
local function Next(greater)
    local far
    for pass = greater and 1 or 2, 2 do
        for _, class in ipairs(CLASSES) do
            local g = groups[class]
            local c = g and (pass == 1 and g.greater or pass == 2 and g.single)
            if c and c.needs then
                if c.near then return c end
                far = far or c
            end
        end
    end
    return far
end

local function SetCast(b, n, c)
    local id, unit = c and c.spell, c and c.unit
    local kind = id and "spell" or nil
    if b["id" .. n] == id and b["unit" .. n] == unit then return end
    b["id" .. n], b["unit" .. n] = id, unit
    b:SetAttribute("type" .. n, kind)
    b:SetAttribute("spell" .. n, id)
    b:SetAttribute("unit" .. n, unit)
end

local GOOD, GOLD, BAD, NONE = { 0.525, 0.827, 0.569 }, { 0.890, 0.710, 0.361 }, { 0.886, 0.341, 0.298 }, { 0.17, 0.2, 0.24 }
local COLORS = { on = GOOD, soon = GOLD, missing = BAD, unknown = NONE }
local PAD, LINE, SIDE, SPLIT = 8, 3, 20, 13  -- around the buttons, the strip's height, the button at the end, and between yours and the group's

-- What a button says: under it a strip for the time left and the time, and in its corner how many need it.
-- part: of the time, 0 to 1. grey: what's missing has no color of its own.
local function Paint(b, state, count, text, part, grey)
    local c, size = COLORS[state], feature:Opt("size")
    if b.state ~= state then
        b.state = state
        b.icon:Style(size, (state == "missing" or state == "soon") and { c[1], c[2], c[3], 1 } or { 0, 0, 0, 1 })
        D.SetFont(b.icon.count, D.Look(), math.max(9, math.floor(size * 0.3)))
        b.icon.tex:SetDesaturated(state == "unknown" or state == "missing" and grey or false)
        local dim = state == "missing" and grey and 0.7 or 1
        b.icon.tex:SetVertexColor(dim, dim, dim)
        b.strip:SetColorTexture(c[1], c[2], c[3], 1)
        b.badge:SetColorTexture(c[1], c[2], c[3], 1)
        if state == "soon" then b.icon.count:SetTextColor(0.1, 0.08, 0.04) else b.icon.count:SetTextColor(1, 1, 1) end
        if state == "missing" then b.time:SetTextColor(1, 0.66, 0.62)
        elseif state == "soon" then b.time:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
        else b.time:SetTextColor(unpack(W.TEXT)) end
    end
    b.icon.count:SetText(count or "")
    b.badge:SetShown(count ~= nil)
    if count then b.badge:SetWidth(math.max(b.badge:GetHeight(), math.ceil(b.icon.count:GetUnboundedStringWidth()) + 6)) end
    part = state == "missing" and 1 or state == "unknown" and 0 or part or 1
    b.strip:SetShown(part > 0)
    b.strip:SetWidth(math.max(1, size * math.min(1, part)))
    b.time:SetText(feature:Opt("time") and text or "")
    -- A word that would run into its neighbor's: the strip and the number say it too.
    if b.time:GetUnboundedStringWidth() > size + math.max(4, feature:Opt("gap")) then b.time:SetText("") end
end

-- Is one of these on you, and for how long: true, seconds, out of how many | false | nil when it can't be known.
local function OnMe(entry)
    if Class.AurasHidden() then return nil end
    local name = Name(entry[3])
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
    if not name or not get then return nil end
    local a = get("player", name, "HELPFUL")
    if not a then return false end
    if CF.IsSecret(a) or CF.IsSecret(a.expirationTime) then return nil end
    local ends = Plain(a.expirationTime) or 0
    return true, ends > 0 and ends - GetTime() or nil, Plain(a.duration)
end

local function Entry(list, key)
    for _, e in ipairs(list) do if e[1] == key and Known(unpack(e, 3)) then return e end end
end

-- Looks: fine at any time. In a fight times run on from what was last seen.
local function Show()
    for _, b in ipairs(order) do
        if b.class then
            local g = groups[b.class]
            if g then
                local need = g.missing + g.soon
                local state = g.missing > 0 and "missing" or g.soon > 0 and "soon" or g.unknown > 0 and "unknown" or "on"
                b.icon:SetIcon(Icon(BLESS[g.code or g.list[1].code].ids[1]))
                Paint(b, state, need > 0 and tostring(need) or state == "unknown" and "?" or nil,
                    state == "missing" and "Missing" or state == "unknown" and "Hidden" or g.left and Clock(g.left) or nil,
                    g.left and g.left / (g.whole or HOUR), true)
            end
        elseif b.kind == "next" then
            local c = Next(feature:Opt("greater"))
            b.icon:SetIcon(Icon(c and c.spell or BLESS.K.ids[1]))
            Paint(b, c and (c.near and "missing" or "soon") or "on", nil, c and c.name:match("^%S+"):sub(1, 6) or "Done")
            b.icon.tex:SetDesaturated(c == nil)
            b.icon.tex:SetAlpha(c and 1 or 0.5)
        elseif b.entry then
            local on, left, whole = OnMe(b.entry)
            local other
            if on == false and b.second then on, left, whole = OnMe(b.second); other = on end
            b.icon:SetIcon(Icon((other and b.second or b.entry)[3]))
            -- In a fight the client itself draws it over the button, if it's on you.
            Paint(b, on and "on" or on == nil and "unknown" or "missing", on == nil and not view and "?" or nil,
                on == false and "Missing" or on == nil and not view and "Hidden" or left and not b.drawn and Clock(left) or nil,
                left and type(whole) == "number" and whole > 0 and left / whole, true)
        end
        b:SetAlpha(hidden and b.class and 0.75 or 1)
    end
end

local function Tip(b)
    if not feature:Opt("tips") or not GameTooltip then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    local function Line(what, c)
        if not c then return end
        local name = Name(c.spell) or "?"
        GameTooltip:AddLine(("%s: %s on %s%s"):format(what, name, c.name, c.near and "" or " (out of range)"), 0.4, 0.8, 1)
    end
    if b.class and groups[b.class] then
        local g, c = groups[b.class], ClassColor(b.class)
        GameTooltip:SetText(ClassName(b.class), c[1], c[2], c[3])
        if g.code then
            local d = Data()
            GameTooltip:AddLine(("Blessing of %s%s"):format(BLESS[g.code].label, d.led and d.led.row[b.class] and " (set by the raid leader)"
                or not RowOf(MyKey(), b.class) and " (automatic)" or ""), 1, 0.82, 0)
        end
        for _, m in ipairs(g.list) do
            local left = Seconds(m)
            local text = m.state == "missing" and C(W.RED, "missing") or m.state == "away" and C(W.GREY, "offline or dead")
                or m.state == "unknown" and C(W.GREY, "out of sight") or C(m.state == "soon" and W.YELLOW or W.GREEN, left and Clock(left) or "on")
            GameTooltip:AddDoubleLine(m.name .. (m.special and C(W.GREY, "  " .. BLESS[m.code].label) or ""), text, 1, 1, 1)
        end
        if hidden then GameTooltip:AddLine("Last known before combat.", 0.6, 0.6, 0.6) end
        if not InCombatLockdown() then
            if g.greater then Line("Click", g.greater); Line("Right-click", g.single) else Line("Click", g.single) end
            GameTooltip:AddLine("Shift-scroll to change the blessing.", 0.6, 0.6, 0.6)
        end
    elseif b.kind == "next" then
        local c = Next(feature:Opt("greater"))
        GameTooltip:SetText("Next blessing", 1, 1, 1)
        if c then Line("Click", c) else GameTooltip:AddLine("Everyone in sight is buffed.", 0.7, 0.7, 0.7) end
        GameTooltip:AddLine(("Symbols of Kings: %d"):format(Plain(C_Item.GetItemCount(SYMBOL)) or 0), 0.7, 0.7, 0.7)
    elseif b.entry then
        GameTooltip:SetText(Name(b.entry[3]) or b.entry[2], 1, 1, 1)
        if b.kind == "rf" then GameTooltip:AddLine("Right-click to cancel it.", 0.4, 0.8, 1)
        elseif b.second then GameTooltip:AddLine("Right-click: " .. (Name(b.second[3]) or b.second[2]), 0.4, 0.8, 1) end
    end
    GameTooltip:Show()
end

local function MakeButton(key, name)
    local b = CreateFrame("Button", name, bar, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.icon = D.Icon(b)
    b.icon:SetPoint("CENTER")
    b.time = b.icon.over:CreateFontString(nil, "OVERLAY")
    b.time:SetPoint("TOP", b, "BOTTOM", 0, -LINE - 5)
    b.time:SetWordWrap(false)
    b.label = b.icon.over:CreateFontString(nil, "OVERLAY")
    b.track = b:CreateTexture(nil, "BACKGROUND")
    b.track:SetColorTexture(1, 1, 1, 0.18)
    b.track:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -3)
    b.track:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -3)
    b.track:SetHeight(LINE)
    b.strip = b:CreateTexture(nil, "ARTWORK")
    b.strip:SetPoint("TOPLEFT", b.track)
    b.strip:SetHeight(LINE)
    b.badge = b.icon.over:CreateTexture(nil, "ARTWORK")
    b.badge:SetPoint("TOPRIGHT", b, 5, 5)
    b.icon.count:ClearAllPoints()
    b.icon.count:SetPoint("CENTER", b.badge)
    b.crestBack = b.icon.over:CreateTexture(nil, "BACKGROUND")      -- which class it's for
    b.crestBack:SetPoint("TOPLEFT", b, -2, 2)
    b.crest = b.icon.over:CreateTexture(nil, "ARTWORK")
    b.crest:SetPoint("TOPLEFT", b.crestBack, 1, -1)
    b.crest:SetPoint("BOTTOMRIGHT", b.crestBack, -1, 1)
    b:SetScript("OnEnter", Tip)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:Hide()
    buttons[key] = b
    return b
end

local ToggleWindow, DrawWindow, Scroll

local function MakeBar()
    bar = CreateFrame("Frame", "ConvrgeForeverBlessings", UIParent, "BackdropTemplate")
    bar:SetFrameStrata("LOW")
    bar:SetClampedToScreen(true)
    bar:SetSize(32, 32)
    bar:Hide()
    for _, key in ipairs(EXTRAS) do MakeButton(key, key == "next" and NEXT or nil).kind = key end
    for _, class in ipairs(CLASSES) do
        local b = MakeButton(class)
        b.class = class
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel", function(self, delta) Scroll(self, delta) end)
        local atlas = GetClassAtlas and Plain(GetClassAtlas(class))
        if atlas then b.crest:SetAtlas(atlas) end
        b.crested = atlas ~= nil
        b.crestBack:SetColorTexture(unpack(ClassColor(class)))
    end
    bar.list = W.IconButton(bar, "list", SIDE, function() ToggleWindow() end, "Assignments")
    bar.split = bar:CreateTexture(nil, "ARTWORK")
    bar.split:SetColorTexture(1, 1, 1, 0.15)
    bar.split:SetWidth(1)
    view = Class.AuraView(bar, "player")
end

-- Should there be a bar at all?
local function Here()
    if Plain(IsInRaid()) then return true end
    return feature:Opt(Plain(IsInGroup()) and "party" or "solo")
end

-- Clicks: out of combat only.
local function Casts()
    for _, b in ipairs(order) do
        local g = b.class and groups[b.class]
        if g then
            SetCast(b, 1, feature:Opt("greater") and g.greater or g.single)
            SetCast(b, 2, g.single)
        elseif b.kind == "next" then
            SetCast(b, 1, Next(feature:Opt("greater")))
            SetCast(b, 2, Next(false))
        end
    end
end

local function MyAura()
    local led = Data().led
    return led and led.aura and Entry(AURAS, led.aura) and led.aura or feature:Opt("aura1")
end

local function SetSelf(b, n, entry, kind)
    b:SetAttribute("type" .. n, entry and (kind or "spell") or nil)
    b:SetAttribute("spell" .. n, entry and Name(entry[3]) or nil)       -- by name: the highest rank you know
    b:SetAttribute("unit" .. n, entry and "player" or nil)
end

-- Which buttons there are, and where. Out of combat only.
local function Arrange()
    local f = feature
    wipe(order)
    local on = f.active and (previewing or Here())
    if on then
        for _, key in ipairs(EXTRAS) do
            local b = buttons[key]
            b.entry, b.second = nil, nil
            if key == "aura" then b.entry, b.second = Entry(AURAS, MyAura()), Entry(AURAS, f:Opt("aura2"))
            elseif key == "seal" then b.entry, b.second = Entry(SEALS, f:Opt("seal1")), Entry(SEALS, f:Opt("seal2"))
            elseif key == "rf" then b.entry = Entry({ FURY }, "rf") end
            if key ~= "next" then
                SetSelf(b, 1, b.entry)
                if key == "rf" then SetSelf(b, 2, b.entry, "cancelaura") else SetSelf(b, 2, b.second) end
            end
            if f:Opt(key) and (key == "next" or b.entry) then order[#order + 1] = b end
        end
        for _, class in ipairs(CLASSES) do
            local g = groups[class]
            if f:Opt("classes") and g and not (f:Opt("hideDone") and g.missing + g.soon + g.unknown == 0) then order[#order + 1] = buttons[class] end
        end
    end
    local shown = {}
    local size, gap, per = f:Opt("size"), f:Opt("gap"), f:Opt("perRow")
    local words = math.max(9, math.floor(size * 0.3))
    local foot = LINE + 3 + (f:Opt("time") and words + 4 or 0)         -- the strip and the time
    local high = size + foot + (f:Opt("labels") and 11 or 0)
    local step = high + math.max(gap, 4)
    local look = D.Look()
    D.Paint(bar, look, { 0, 0, 0, 0 })
    -- A line between your own buttons and the group's, when they share a row.
    local own = 0
    for _, b in ipairs(order) do if b.entry then own = own + 1 end end
    local split = own > 0 and own < per and own < #order
    bar.split:SetShown(split)
    if split then
        bar.split:ClearAllPoints()
        bar.split:SetPoint("TOP", bar, "TOPLEFT", PAD + own * (size + gap) - gap + math.floor((gap + SPLIT) / 2), -PAD)
        bar.split:SetHeight(high - 3)
    end
    local crest = math.max(12, math.floor(size * 0.42))
    for i, b in ipairs(order) do
        shown[b] = true
        local col, row = (i - 1) % per, math.floor((i - 1) / per)
        b.x, b.y = PAD + col * (size + gap) + (split and row == 0 and col >= own and SPLIT or 0), -PAD - row * step
        b.crest:SetShown(b.crested and f:Opt("crest") or false)
        b.crestBack:SetShown(b.crested and f:Opt("crest") or false)
        b.crestBack:SetSize(crest, crest)
        b:SetSize(size, size)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", bar, "TOPLEFT", b.x, b.y)
        b.state = nil
        D.SetFont(b.time, look, words)
        b.time:SetShadowOffset(1, -1)
        b.badge:SetHeight(math.max(12, math.floor(size * 0.38)))
        b.icon.count:SetShadowOffset(0, 0)
        b.label:ClearAllPoints()
        b.label:SetPoint("TOP", b, "BOTTOM", 0, -foot)
        D.SetFont(b.label, look, 9, "OUTLINE")
        b.label:SetText(f:Opt("labels") and (b.class and ClassName(b.class):sub(1, 6) or b.kind == "next" and "Next") or "")
        if b.class then b.label:SetTextColor(unpack(ClassColor(b.class))) end
        b:Show()
    end
    for _, b in pairs(buttons) do
        if not shown[b] then
            b:Hide()
            SetCast(b, 1, nil)
            SetCast(b, 2, nil)
        end
    end
    -- Your aura, seal and Righteous Fury in combat: drawn over the button by the client.
    f.stale = view ~= nil and Class.AurasHidden() or nil     -- the client's own icons can't be changed then
    if view then
        for i, key in ipairs({ "aura", "seal", "rf" }) do
            local b = buttons[key]
            if shown[b] then
                local ids = {}
                for _, e in ipairs(key == "aura" and AURAS or key == "seal" and SEALS or { FURY }) do
                    for n = 3, #e do ids[e[n]] = true end
                end
                -- The client writes the time, then; ours would be a second one.
                b.drawn = view:Slot(i, { filter = "HELPFUL", ids = ids, x = b.x, y = b.y, size = size,
                    time = key ~= "aura" and f:Opt("time"), under = 5, below = LINE + 5, words = words })
            else
                view:Off(i)
            end
        end
        view:On(#order > 0)
    end
    local cols, lines = math.min(per, math.max(1, #order)), math.max(1, math.ceil(#order / per))
    local wide, tall = PAD * 2 + cols * (size + gap) - gap + (split and SPLIT or 0), PAD * 2 - 3 + (lines - 1) * step + high
    local list = f:Opt("listButton")
    bar:SetSize(wide + (list and SIDE + PAD - 4 or 0), tall)
    bar.list:ClearAllPoints()
    bar.list:SetPoint("TOPLEFT", bar, "TOPLEFT", wide - 2, -PAD - (size - SIDE) / 2)
    bar.list:SetShown(list)
    if #order > 0 and f:Opt("combat") == "OUT" and not previewing then
        if not bar.driven then bar.driven = true; RegisterStateDriver(bar, "visibility", "[combat] hide; show") end
    else
        if bar.driven then bar.driven = nil; UnregisterStateDriver(bar, "visibility") end
        bar:SetShown(#order > 0)
    end
end

-- Which classes have a button, to only rearrange when that changes.
local function Shape()
    local s = Here() and "" or "-"
    for _, class in ipairs(CLASSES) do
        local g = groups[class]
        s = s .. (g and not (feature:Opt("hideDone") and g.missing + g.soon + g.unknown == 0) and "1" or "0")
    end
    return s
end

local TellThem
local function Update()
    local f = feature
    f.dirty = nil
    if not f.active or not bar then return end
    Gather()
    if not InCombatLockdown() then
        local shape = Shape()
        if f.shape ~= shape then f.shape = shape; Arrange() end
        Casts()
    end
    Show()
    TellThem(f)
    if DrawWindow then DrawWindow() end
end

local function Refresh()        -- everything over again, after a setting or your spells changed
    CF.AfterCombat("class.blessings", function()
        if not bar then return end
        feature.shape = nil
        if feature.active then ReadRoster(); Update() else Arrange() end
    end)
end

local function Soon(f)
    if f.dirty then return end
    f.dirty = true
    f:After(InCombatLockdown() and 1 or 0.2, Update)
end

---------------------------------------------------------------------------
-- Sharing rows
---------------------------------------------------------------------------
local TOPIC = "bless"

local function Channel()
    if not Plain(IsInGroup()) then return nil end
    return IsInGroup(INSTANCE) and "INSTANCE_CHAT" or Plain(IsInRaid()) and "RAID" or "PARTY"
end

---------------------------------------------------------------------------
-- PallyPower's users
---------------------------------------------------------------------------
local NEWS = 1            -- at least so long before a change goes out, so a leader's clicks come as one

local function RankNo(ids)
    for i = #ids, 1, -1 do if Known(ids[i]) then return i end end
end

-- What they're told: my row as it comes to, and who gets something else.
local function MyNews()
    local row, who = {}, {}
    for _, class in ipairs(CLASSES) do row[class] = Mine(class) end
    for _, m in ipairs(roster) do
        local code, special = For(m)
        if special and code then who[m.name] = { m.name, m.class, code } end
    end
    return row, who
end

local function Sign(row, who)
    local digits, s = "", {}
    for _, class in ipairs(CLASSES) do digits = digits .. (row[class] or "-") end
    for name, e in pairs(who) do s[#s + 1] = name .. "=" .. e[3] end
    table.sort(s)
    return digits .. ":" .. table.concat(s, ",") .. ":" .. (feature:Opt("aura") and MyAura() or "")
end

local function Send(f)
    local channel = Channel()
    if not channel or not f.active or not f:Opt("share") or not f:Opt("pallypower") then return end
    local row, who = MyNews()
    local n = 0
    local function Out(text) n = n + 1; CF.Comms.Raw(Sync.PREFIX, "bless" .. n, text, channel) end
    local ranks, auras = {}, {}
    for code, b in pairs(BLESS) do ranks[code] = RankNo(b.ids) end
    for _, e in ipairs(AURAS) do auras[e[1]] = RankNo({ unpack(e, 3) }) end
    Out(Sync.Self(ranks, row))
    Out(Sync.Aura(auras, f:Opt("aura") and MyAura() or nil))
    local list = {}
    for _, e in pairs(who) do list[#list + 1] = e end
    for name, e in pairs(f.told or {}) do if not who[name] then list[#list + 1] = { name, e[2] } end end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    for _, text in ipairs(Sync.Who(CF.PlayerName(), list)) do Out(text) end
    Out(Sync.State(Plain(C_Item.GetItemCount(SYMBOL)) or 0))
    if f.askThem then CF.Comms.Raw(Sync.PREFIX, "ask", Sync.ASK, channel) end
    f.askThem, f.told, f.sign = nil, who, Sign(row, who)
end

-- why: "ask" for theirs too, "answer" when somebody asked, nil when only news is worth a message.
function TellThem(f, why)
    if not f:Opt("share") or not f:Opt("pallypower") or not Channel() then return end
    if f.unsent and not CF.Comms.Locked() then f.unsent = nil; why = "ask" end
    if not why and (not f.theirs or f.sign == Sign(MyNews())) then return end
    if why == "ask" then f.askThem = true end
    if CF.Comms.Locked() then f.unsent = true return end
    if f.sending then return end
    f.sending = true
    f:After(NEWS + math.random() * 2, function() f.sending = nil; Send(f) end)
end

local function Tell(f, ask)
    f.ask = f.ask or ask
    if ask then TellThem(f, "ask") end
    if f.telling or not f:Opt("share") or not Channel() then return end
    f.telling = true
    f:After(0.5 + math.random() * 2, function()
        f.telling = nil
        local channel, row = Channel(), {}
        if not channel then return end
        for _, class in ipairs(CLASSES) do
            local code = Data().mine[class]
            if code and code ~= "A" then row[#row + 1] = class .. code end
        end
        CF.Comms.Send(TOPIC, ("%s:%s:%s"):format(f.ask and "?" or "!", MyCan(), table.concat(row, ",")), channel)
        f.ask = nil
    end)
end

local function Leads(m)
    if Plain(UnitIsGroupLeader and UnitIsGroupLeader(m.unit)) then return true end
    return Plain(IsInRaid()) and UnitIsGroupAssistant and Plain(UnitIsGroupAssistant(m.unit)) and true or false
end

local function Led()
    local d = Data()
    d.led = d.led or { row = {}, who = {} }
    return d.led
end

-- One line for all a leader changes at once.
local function Say(f, m)
    if f.saying then return end
    f.saying = true
    f:After(1.5, function() f.saying = nil; CF.Print(("%s set your blessings with PallyPower."):format(m.name)) end)
end

local function HeardThem(f, text, sender, channel)
    if not f.active or not f:Opt("share") or not f:Opt("pallypower")
        or not (channel == "RAID" or channel == "PARTY" or channel == "INSTANCE_CHAT" or channel == "WHISPER") then return end
    local msg, m = Sync.Read(text), ByName(sender)
    if not msg or not m or m.me then return end
    local leads, from = Leads(m), heard[m.key]
    local mayMe = leads and f:Opt("accept")
    if not (from and not from.pp) then f.theirs = true end
    -- Whose blessings the sender may change: their own, everyone's as leader, and those open to all.
    local function May(to)
        local h = to and heard[to.key]
        return h and h.pp and (to == m or leads or h.free) and h or nil
    end
    if msg.kind == "ask" then
        TellThem(f, "answer")
    elseif msg.kind == "self" then
        if m.class ~= "PALADIN" or from and not from.pp then return end       -- ConvrgeForever's own row says more
        heard[m.key] = { can = msg.can, row = msg.row, pp = true, free = from and from.free }
    elseif msg.kind == "free" then
        if from and from.pp then from.free = msg.on end
        return
    elseif msg.kind == "set" then
        local to = ByName(msg.name)
        if to and to.me then
            if not mayMe then f.sign = nil return Soon(f) end                 -- tell them what it still is
            for class, code in pairs(msg.row) do Led().row[class] = code end
            Say(f, m)
        else
            local h = May(to)
            if not h then return end
            for class, code in pairs(msg.row) do h.row[class] = code end
        end
    elseif msg.kind == "who" then
        local any
        for _, e in ipairs(msg.list) do
            local giver, to = ByName(e[1]), ByName(e[2])
            if giver and giver.me and to and mayMe then Led().who[to.key] = e[3] or "A"; any = true end
        end
        if not any then return end
        Say(f, m)
    elseif msg.kind == "aura" then
        local to = ByName(msg.name)
        if not (to and to.me and mayMe) then return end
        Led().aura = msg.aura or nil
        Say(f, m)
        Refresh()
        return
    elseif msg.kind == "clear" then
        if mayMe then Data().led = nil; Refresh() end
        for _, h in pairs(heard) do
            if h.pp and (leads or h.free) then for class in pairs(WISH) do h.row[class] = "N" end end
        end
    end
    Soon(f)
end

local CODE = { A = true, N = true, M = true, W = true, K = true }

local function Heard(f, text, sender, channel)
    if not f.active or not f:Opt("share") or #text > 300 or not (channel == "RAID" or channel == "PARTY" or channel == "INSTANCE_CHAT") then return end
    local m = ByName(sender)
    if not m or m.me then return end
    local class, code, to = text:match("^S:(%u+)(%u):(.+)$")
    if class then
        if WISH[class] and CODE[code] and Key(to) == MyKey() and f:Opt("accept") and Leads(m) then
            Data().mine[class] = code ~= "A" and code or nil
            if Data().led then Data().led.row[class] = nil end
            CF.Print(("%s set your blessing for %s: %s."):format(m.name, ClassName(class):lower() .. "s",
                BLESS[code] and BLESS[code].label or code == "N" and "none" or "automatic"))
            Tell(f)
            Soon(f)
        end
        return
    end
    local ask, can, rest = text:match("^([%?!]):([MWK]*):([%u,]*)$")
    if not ask or m.class ~= "PALADIN" then return end
    local row = {}
    for item in rest:gmatch("[^,]+") do
        class, code = item:match("^(%u+)(%u)$")
        if class and WISH[class] and CODE[code] then row[class] = code end
    end
    heard[m.key] = { can = can, row = row }
    if ask == "?" then Tell(f) end
    Soon(f)
end

---------------------------------------------------------------------------
-- The window: rows of paladins by class, and people who get something else
---------------------------------------------------------------------------
local win
local CELL, ROWH, NAMEW = 30, 26, 200

local THEIRS = { "N", "M", "W", "K" }        -- PallyPower works nothing out
local function Turn(code, order, back)
    order = order or ORDER
    for i, c in ipairs(order) do
        if c == (code or "A") then return order[(i - 1 + (back and -1 or 1)) % #order + 1] end
    end
    return order[1]
end

local function SetRow(key, class, code)
    local d = Data()
    if key == MyKey() then
        if d.led then d.led.row[class] = nil end
        d.mine[class] = code ~= "A" and code or nil
        Tell(feature)
    elseif heard[key] then
        local m, me = ByName(key), ByName(MyKey())
        local theirs = heard[key].pp
        if not (m and me and (Leads(me) or theirs and heard[key].free) and Channel()) then
            CF.Print("only the leader or an assistant can change another paladin's blessings.")
            return
        end
        heard[key].row[class] = code       -- until their own row comes back
        if theirs then
            CF.Comms.Raw(Sync.PREFIX, "set" .. key .. class, Sync.Set(m.name, class, code), Channel())
        else
            CF.Comms.Send(TOPIC, ("S:%s%s:%s"):format(class, code, m.name), Channel())
        end
    else
        d.noted[key] = d.noted[key] or {}
        d.noted[key][class] = code ~= "A" and code or nil
    end
    Refresh()
end

-- Shift and the wheel over a class: the next blessing you know, or automatic.
function Scroll(b, delta)
    if InCombatLockdown() or not IsShiftKeyDown() then return end
    local order = { "A" }
    for _, code in ipairs(CODES) do if MyCan():find(code, 1, true) then order[#order + 1] = code end end
    SetRow(MyKey(), b.class, Turn(RowOf(MyKey(), b.class), order, delta > 0))
    if GameTooltip and GameTooltip:IsOwned(b) then Tip(b) end
end

local function Cell(parent)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(CELL - 4, ROWH - 4)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    W.Flat(b, 0.12, 0.12, 0.12, 1, 0.24, 0.24, 0.24, 1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.icon:SetPoint("CENTER")
    b.icon:SetSize(ROWH - 8, ROWH - 8)
    b.text = W.Text(b, 11, 0.6, 0.6, 0.6)
    b.text:SetPoint("CENTER")
    b:SetScript("OnClick", function(self, button) if self.click then self.click(button == "RightButton") end end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.tip or "", 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    -- set: by hand; code: what it comes to
    function b:Put(set, code)
        self.icon:SetShown(BLESS[code] ~= nil)
        if BLESS[code] then self.icon:SetTexture(Icon(BLESS[code].ids[1])) end
        self.icon:SetAlpha(set and 1 or 0.45)
        self.text:SetText(BLESS[code] and "" or set == "N" and "x" or "-")
    end
    return b
end

local function MakeWindow()
    win = CreateFrame("Frame", "ConvrgeForeverBlessingsWindow", UIParent, "BackdropTemplate")
    win:SetFrameStrata("DIALOG")
    win:SetSize(NAMEW + #CLASSES * CELL + 34, 420)
    win:SetPoint("CENTER")
    W.Flat(win, 0.07, 0.07, 0.07, 0.97, 0.22, 0.22, 0.22, 1)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    tinsert(UISpecialFrames, "ConvrgeForeverBlessingsWindow")
    local title = W.Header(win, "Blessing Assignments")
    title:SetPoint("TOPLEFT", 12, -10)
    W.Button(win, "x", 20, 20, function() win:Hide() end):SetPoint("TOPRIGHT", -8, -7)
    local hint = W.Text(win, 11, 0.6, 0.6, 0.6)
    W.Span(hint, win, 12, 30, nil, 12)
    hint:SetText("Click a square to change it, right-click to reset. Faded blessings are automatic, x is none. Paladins "
        .. "marked (notes) don't share theirs: enter them yourself.")
    win.scroll = W.Scroll(win)
    win.scroll:SetPoint("TOPLEFT", 12, -74)
    win.scroll:SetPoint("BOTTOMRIGHT", -8, 44)
    win.rows, win.heads = {}, {}
    local body = win.scroll.body
    for i, class in ipairs(CLASSES) do
        local c = ClassColor(class)
        local t = W.Text(body, 10, c[1], c[2], c[3])
        t:SetPoint("TOPLEFT", NAMEW + (i - 1) * CELL, 0)
        t:SetText(ClassName(class):sub(1, 4))
        win.heads[i] = t
    end
    win.people = W.Header(body, "Player exceptions")
    local reset = W.Button(win, "Reset all", 130, 22, function()
        W.Confirm("Clear every manual assignment, for classes and players?", "Clear", function()
            local d = Data()
            wipe(d.mine); wipe(d.who); wipe(d.noted)
            d.led = nil
            Tell(feature)
            Refresh()
        end)
    end)
    reset:SetPoint("BOTTOMLEFT", 12, 12)
    win.locked = W.Text(win, 11, W.GOLD[1], W.GOLD[2], W.GOLD[3])
    win.locked:SetPoint("LEFT", reset, "RIGHT", 12, 0)
    win.locked:SetText("Sync is blocked in here. Set blessings before you zone in.")
    win:SetScript("OnShow", function() DrawWindow() end)
    win:Hide()
    W.ApplySkin()
end

local function WindowRow(n, y, cells)
    local r = win.rows[n]
    if not r then
        r = CreateFrame("Frame", nil, win.scroll.body)
        r:SetSize(NAMEW + #CLASSES * CELL, ROWH)
        r.name = W.Text(r, 12)
        r.name:SetPoint("LEFT")
        r.name:SetWidth(NAMEW - 8)
        r.cells = {}
        win.rows[n] = r
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", 0, -y)
    r:Show()
    for i = 1, math.max(cells, #r.cells) do
        if not r.cells[i] then
            r.cells[i] = Cell(r)
            r.cells[i]:SetPoint("LEFT", NAMEW + (i - 1) * CELL, 0)
        end
        r.cells[i]:SetShown(i <= cells)
    end
    return r
end

local WORD = { M = "Might", W = "Wisdom", K = "Kings", N = "none" }

function DrawWindow()
    if not (win and win:IsShown()) then return end
    win.locked:SetShown(feature:Opt("share") and Channel() ~= nil and CF.Comms.Locked())
    local led = Data().led
    local y, n = 18, 0
    local wide = {}
    for _, class in ipairs(CLASSES) do wide[class] = Plan(class, WISH[class]) end
    for _, key in ipairs(paladins) do
        n = n + 1
        local m, r = ByName(key), WindowRow(n, y, #CLASSES)
        local note = key == MyKey() and " (you)" or not heard[key] and C(W.GREY, " (notes)") or heard[key].pp and C(W.GREY, " (PallyPower)") or ""
        r.name:SetText((m and m.name or key) .. note)
        r.name:SetTextColor(unpack(ClassColor("PALADIN")))
        for i, class in ipairs(CLASSES) do
            local b, set, code = r.cells[i], RowOf(key, class), wide[class][key]
            b:Put(set, code)
            b.tip = ("%s for %ss: %s%s"):format(m and m.name or key, ClassName(class):lower(), WORD[code] or "none",
                key == MyKey() and led and led.row[class] and " (set by the raid leader)" or set and "" or " (automatic)")
            local theirs = heard[key] and heard[key].pp
            b.click = function(reset) SetRow(key, class, reset and (theirs and "N" or "A") or Turn(set, theirs and THEIRS)) end
        end
        y = y + ROWH
    end
    y = y + 10
    win.people:ClearAllPoints()
    win.people:SetPoint("TOPLEFT", 0, -y)
    y = y + 20
    for _, m in ipairs(roster) do
        n = n + 1
        local r, set = WindowRow(n, y, 1), led and led.who[m.key] or Data().who[m.key]
        if set == "A" then set = nil end
        r.name:SetText(m.name)
        r.name:SetTextColor(unpack(ClassColor(m.class)))
        local b, code = r.cells[1], For(m)
        b:Put(set, code or "N")
        b.tip = ("Your blessing for %s: %s%s"):format(m.name, WORD[code] or "none", set and "" or " (class or role default)")
        b.click = function(reset)
            local new = reset and "A" or Turn(set)
            if led then led.who[m.key] = nil end
            Data().who[m.key] = new ~= "A" and new or nil
            Refresh()
        end
        y = y + ROWH
    end
    for i = n + 1, #win.rows do win.rows[i]:Hide() end
    win.scroll:SetContentHeight(y)
end

function ToggleWindow()
    if not win then MakeWindow() end
    if not feature.active then CF.Print("turn on the blessing bar first.") return end
    win:SetShown(not win:IsShown())
end

---------------------------------------------------------------------------
-- The card
---------------------------------------------------------------------------
local function Choices(list)
    local out = {}
    for _, e in ipairs(list) do out[#out + 1] = { e[1], e[2] } end
    out[#out + 1] = { "none", "Nothing" }
    return out
end

local function Roster(f)
    if f.reading then return end
    f.reading = true
    f:After(0.5, function()
        f.reading = nil
        local before, was = table.concat(paladins, ","), f.grouped
        f.grouped = Channel() ~= nil
        ReadRoster()
        Update()
        if table.concat(paladins, ",") ~= before or f.grouped and not was then Tell(f, true) end
    end)
end

-- What a leader set is for that group only.
local function Alone(f)
    if Channel() then return end
    heard, f.theirs, f.told, f.sign, f.unsent = {}, nil, nil, nil, nil
    if Data().led then Data().led = nil; Refresh() end
end

local function Wide(f) return f:Opt("greater") end

feature = CF:NewFeature("class", {
    key = "blessings", label = "Blessing bar", page = "blessings", version = 2,
    tip = "A button per class: left-click for a Greater Blessing, right-click for a single one. Shows who's missing it and "
        .. "time left.",
    options = {
        { label = "Assignments...", kind = "button", width = 150, click = function() ToggleWindow() end },
        { key = "classes", label = "Class buttons", default = true },
        { key = "next", label = "Next blessing button", default = true, tip = "Buffs whoever needs it next. Set a key in "
            .. "Options > Keybindings > AddOns." },
        { key = "aura", label = "Aura button", default = true },
        { key = "aura1", label = "Aura", kind = "choice", choices = Choices(AURAS), default = "devotion", when = function(f) return f:Opt("aura") end },
        { key = "aura2", label = "Right-click aura", kind = "choice", choices = Choices(AURAS), default = "retribution", when = function(f) return f:Opt("aura") end },
        { key = "seal", label = "Seal button", default = true },
        { key = "seal1", label = "Seal", kind = "choice", choices = Choices(SEALS), default = "righteousness", when = function(f) return f:Opt("seal") end },
        { key = "seal2", label = "Right-click seal", kind = "choice", choices = Choices(SEALS), default = "wisdom", when = function(f) return f:Opt("seal") end },
        { key = "rf", label = "Righteous Fury button", default = false },
        { key = "greater", label = "Prefer Greater Blessings", default = true, tip = "Requires Symbol of Kings. When off, "
            .. "every click casts a single blessing." },
        { key = "many", label = "Min players for a Greater Blessing", kind = "stepper", min = 1, max = 8, step = 1, default = 2, when = Wide },
        { key = "wait", label = "Only cast Greater Blessings when the whole class is in range", default = false, when = Wide },
        { key = "soon", label = "Rebuff when under (min)", kind = "stepper", min = 1, max = 50, step = 1, big = 5, default = 10 },
        { key = "roles", label = "Kings for tanks, Wisdom for healers", default = true, tip = "Uses assigned group roles, "
            .. "except for classes you've set manually." },
        { key = "groups", label = "Raid groups to buff", kind = "stepper", min = 1, max = 8, step = 1, default = 8, tip = "Players "
            .. "in later groups are ignored." },
        { key = "share", label = "Sync with other paladins", default = true },
        { key = "pallypower", label = "Sync with PallyPower", default = true, tip = "Shares assignments with paladins and "
            .. "raid leaders who use PallyPower.", when = function(f) return f:Opt("share") end },
        { key = "accept", label = "Let the raid leader change my assignments", default = true, when = function(f) return f:Opt("share") end },
        { key = "party", label = "Show in a party", chip = "In a party", default = true },
        { key = "solo", label = "Show while solo", chip = "Alone", default = false },
        { key = "combat", label = "Visibility", kind = "choice", choices = { { "ALWAYS", "Always" }, { "OUT", "Out of combat" } }, default = "ALWAYS" },
        { key = "hideDone", label = "Hide fully buffed classes", default = false },
        { key = "crest", label = "Show class icons", default = true },
        { key = "time", label = "Show time left", default = true },
        { key = "labels", label = "Show names under buttons", default = false },
        { key = "tips", label = "Tooltips", default = true },
        { key = "listButton", label = "Assignments button", default = true },
        { key = "size", label = "Size", kind = "stepper", min = 18, max = 64, step = 1, big = 4, default = 34 },
        { key = "gap", label = "Spacing", kind = "stepper", min = 0, max = 20, step = 1, big = 2, default = 10, was = 3 },
        { key = "perRow", label = "Buttons per row", kind = "stepper", min = 1, max = 13, step = 1, big = 2, default = 13 },
        { kind = "note", label = "Move the bar with /cf move." },
    },
    events = {
        GROUP_ROSTER_UPDATE = Roster, PLAYER_ROLES_ASSIGNED = Roster,
        PLAYER_ENTERING_WORLD = function(f) Roster(f); f:After(15, function() Alone(f) end) end,
        GROUP_LEFT = function(f) f:After(1, function() Alone(f); Roster(f) end) end,
        UNIT_AURA = function(f, unit)
            unit = Plain(unit)
            if unit and (byUnit[unit] or unit == "player") then Soon(f) end
        end,
        SPELLS_CHANGED = function(f) f:After(1, Refresh) end,
        PLAYER_REGEN_DISABLED = Soon, PLAYER_REGEN_ENABLED = Soon, BAG_UPDATE_DELAYED = Soon,
        ADDON_RESTRICTION_STATE_CHANGED = function(f)
            Soon(f)
            if f.stale then f:After(0.5, function() if f.stale and not Class.AurasHidden() then Refresh() end end) end
        end,
    },
    Enable = function(f)
        f.dirty, f.reading, f.telling, f.shape, f.ask = nil, nil, nil, nil, nil
        f.sending, f.saying, f.askThem, f.theirs, f.told, f.sign, f.unsent = nil, nil, nil, nil, nil, nil, nil
        if not f.listening then
            f.listening = true
            CF.Comms.On(TOPIC, function(...) Heard(f, ...) end)
            CF.Comms.Hear(Sync.PREFIX, function(...) HeardThem(f, ...) end)
            W.OnSkinChanged(function() if f.active then Refresh() end end)
        end
        CF.AfterCombat("class.blessings", function()
            if not f.active then return end
            if not bar then
                MakeBar()
                CF.Layout.Register("class.blessings", {
                    frame = bar, label = "Blessing bar", default = { "BOTTOM", "BOTTOM", 0, 230 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on and f.active or false; Refresh() end,
                })
            end
            f.shape = nil
            ReadRoster()
            Update()
            Tell(f, true)
        end)
        -- People walk in and out of range, and time passes.
        f:Every(1, function() if bar and bar:IsShown() and not f.dirty then Update() end end)
    end,
    Changed = function(f, option)
        if option == "share" or option == "pallypower" then heard = {}; Tell(f, true) end
        Refresh()
    end,
    Disable = function()
        if win then win:Hide() end
        heard = {}
        Refresh()
    end,
})
