-- Consumables: what you're missing before a pull, and the crafts that only work once in a while.
--
--   buffRemind            icons for food, flask, elixirs and weapon enchants of your raid kit, scrolls,
--                         your class's own buffs, and the buffs others in your group could give
--   professionCooldowns   when transmutes, Mooncloth and the like are ready, on every character:
--       ConvrgeForeverDB.consumes.crafts[charKey] = { name, class, guid, ready = { [craft] = time() it's
--       ready, 0 = whenever }, told = { [craft] = the time that was said } }    charKey as in Time Played
--
-- Buffs are only read out of combat while the game hides nothing (CF.AurasReadable). Otherwise no
-- icon shows: not knowing isn't the same as missing. The icons are secure buttons, so they're only
-- changed out of combat, and a state driver hides them as a fight starts.
--
-- Spells, ranks and cooldowns: this client's tables (wago.tools, build 1.60.1.71619).

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local M, L = CF.modules.consumes, CF.Loot
M.pages[#M.pages + 1] = CF.FeaturePage("consumes", { key = "remind", label = "Reminders" })

local CLASS = select(2, UnitClass("player"))

---------------------------------------------------------------------------
-- Class buffs. Ranks from low to high; `more`: other spells that leave the same buff.
---------------------------------------------------------------------------
local MANA = { PRIEST = true, MAGE = true, WARLOCK = true, DRUID = true, SHAMAN = true, PALADIN = true, HUNTER = true }

-- Ones cast on others. level: when the class learns it.
local SHARED = {
    { key = "fort", class = "PRIEST", level = 1, label = "Fortitude",
        ranks = { 1243, 1244, 1245, 2791, 10937, 10938 }, more = { 21562, 21564 } },
    { key = "spirit", class = "PRIEST", level = 30, label = "Divine Spirit", mana = true,
        ranks = { 14752, 14818, 14819, 27841 }, more = { 27681 } },
    { key = "shadow", class = "PRIEST", level = 30, label = "Shadow Protection", off = true,
        ranks = { 976, 10957, 10958 }, more = { 27683 } },
    { key = "wild", class = "DRUID", level = 1, label = "Mark of the Wild",
        ranks = { 1126, 5232, 6756, 5234, 8907, 9884, 9885 }, more = { 21849, 21850 } },
    { key = "intellect", class = "MAGE", level = 1, label = "Arcane Intellect", mana = true,
        ranks = { 1459, 1460, 1461, 10156, 10157 }, more = { 23028 } },
    { key = "blessing", class = "PALADIN", level = 4, label = "Blessing",
        ranks = { 20217 }, more = { 19740, 19834, 19835, 19836, 19837, 19838, 25291, 25782, 25916,       -- Might
            19742, 19850, 19852, 19853, 19854, 25290, 25894, 25918, 25898 } },                          -- Wisdom, Greater Kings
}

-- Ones on yourself: any of the kinds counts. The click casts the kind you had last, else the
-- first you know. enchant: it's on your weapon. Paladins have their own page under Class.
local OWN = {
    DRUID = { { key = "thorns", label = "Thorns", off = true, kinds = { { 467, 782, 1075, 8914, 9756, 9910 } } } },
    PRIEST = { { key = "innerFire", label = "Inner Fire", kinds = { { 588, 7128, 602, 1006, 10951, 10952 } } } },
    MAGE = { { key = "armor", label = "Armor", kinds = { { 7302, 7320, 10219, 10220 }, { 6117, 22782, 22783 }, { 168, 7300, 7301 } } } },
    WARLOCK = { { key = "armor", label = "Armor", kinds = { { 706, 1086, 11733, 11734, 11735 }, { 403619 }, { 687, 696 } } } },
    WARRIOR = { { key = "shout", label = "Battle Shout", off = true, kinds = { { 6673, 5242, 6192, 11549, 11550, 11551, 25289 } } } },
    HUNTER = {
        { key = "aspect", label = "Aspect", kinds = { { 13165, 14318, 14319, 14320, 14321, 14322, 25296 }, { 469145 }, { 13163 },
            { 13161, 1299445, 1299446, 1299447 }, { 5118 }, { 13159 }, { 20043, 20190 }, { 415423 } } },
        { key = "trueshot", label = "Trueshot Aura", kinds = { { 1299346, 1299348, 19506, 20905, 20906 } } },
    },
    SHAMAN = {
        { key = "shield", label = "Shield", kinds = { { 324, 325, 905, 945, 8134, 10431, 10432 }, { 408510 }, { 408514 } } },
        { key = "imbue", label = "Weapon imbue", enchant = true, kinds = { { 8232, 8235, 10486, 16362 },
            { 8024, 8027, 8030, 16339, 16341, 16342 }, { 8033, 8038, 10456, 16355, 16356 },
            { 8017, 8018, 8019, 10399, 16314, 16315, 16316 } } },
    },
}

-- Scrolls, strongest first: { item, the buff it gives }. A class buff in `beaten` does the same, better.
local SCROLLS = {
    { "Stamina", { { 10307, 12178 }, { 4422, 8101 }, { 1711, 8100 }, { 1180, 8099 } }, beaten = "fort" },
    { "Intellect", { { 10308, 12176 }, { 4419, 8098 }, { 2290, 8097 }, { 955, 8096 } }, beaten = "intellect" },
    { "Spirit", { { 10306, 12177 }, { 4424, 8114 }, { 1712, 8113 }, { 1181, 8112 } }, beaten = "spirit" },
    { "Strength", { { 10310, 12179 }, { 4426, 8120 }, { 2289, 8119 }, { 954, 8118 } } },
    { "Agility", { { 10309, 12174 }, { 4425, 8117 }, { 1477, 8116 }, { 3012, 8115 } } },
    { "Armor", { { 10305, 12175 }, { 4421, 8095 }, { 1478, 8094 }, { 3013, 8091 } } },
}

local function Join(a, b)
    local out = {}
    for _, id in ipairs(a) do out[#out + 1] = id end
    for _, id in ipairs(b or {}) do out[#out + 1] = id end
    return out
end
local sharedBy = {}
for _, b in ipairs(SHARED) do b.all = Join(b.ranks, b.more); sharedBy[b.key] = b end

---------------------------------------------------------------------------
-- Reading
---------------------------------------------------------------------------
local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end

-- "on", seconds left | "off" | "unknown"
local function OnMe(spells, wellFed)
    for _, id in ipairs(spells) do if M.SecretAura(id) then return "unknown" end end
    return M.AuraStatus(spells, wellFed)
end

local function OnUnit(unit, spells)
    local get = C_UnitAuras and C_UnitAuras.GetUnitAuraBySpellID
    if not get then return "unknown" end
    for _, id in ipairs(spells) do
        local ok, a = pcall(get, unit, id)
        if not ok or CF.IsSecret(a) then return "unknown" end
        if a then return "on" end
    end
    return "off"
end

local function Knows(id)
    local book = C_SpellBook
    for _, fn in ipairs({ book and book.IsSpellKnown or false, IsPlayerSpell or false, IsSpellKnown or false }) do
        if fn then
            local ok, v = pcall(fn, id)
            if ok and Plain(v) then return true end
        end
    end
    return false
end

-- The highest rank you know.
local function Best(ranks)
    for i = #ranks, 1, -1 do if Knows(ranks[i]) then return ranks[i] end end
end

local function SpellName(id) return C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id)) end
local function SpellIcon(id) return C_Spell and C_Spell.GetSpellTexture and Plain((C_Spell.GetSpellTexture(id))) end

local function InBags(id) return (Num(C_Item.GetItemCount(id)) or 0) > 0 end

local function Usable(id)
    local level, need = Num(UnitLevel("player")), Num((select(5, C_Item.GetItemInfo(id))))
    return not (level and need and need > level)
end

local function HasWeapon(hand)
    local id = Plain(GetInventoryItemID("player", hand))
    return id and Plain((select(6, C_Item.GetItemInfoInstant(id)))) == (Enum.ItemClass and Enum.ItemClass.Weapon or 2) or false
end

-- The others in the group who are here and alive: { unit, class, level }.
local function Members()
    local out, raid = {}, Plain(IsInRaid())
    for i = 1, raid and Num(GetNumGroupMembers()) or Plain(IsInGroup()) and 4 or 0 do
        local unit = (raid and "raid" or "party") .. i
        if Plain(UnitExists(unit)) and Plain(UnitIsUnit(unit, "player")) == false and Plain(UnitIsConnected(unit))
            and Plain(UnitIsDeadOrGhost(unit)) == false then
            out[#out + 1] = { unit = unit, class = Plain((select(2, UnitClass(unit)))), level = Num(UnitLevel(unit)) }
        end
    end
    return out
end

---------------------------------------------------------------------------
-- What's missing
---------------------------------------------------------------------------
local remind
local dismissed = {}        -- right-clicked: quiet until the next loading screen

-- Rows: { key, label, icon, left = seconds, spell, unit, item, hand = 16|17, note }
local function Missing(f)
    local out, soon = {}, f:Opt("before") * 60
    local function Add(row) if not dismissed[row.key] then out[#out + 1] = row end end
    -- Gone, or about to be. The second value is how long it still has.
    local function Lacks(status, left)
        if status == "off" then return true end
        if status == "on" and left and left < soon then return true, left end
        return false
    end
    local function AddItem(key, label, item, left, hand)
        if item and not InBags(item) then item = nil end
        if not item and f:Opt("carried") then return end
        Add({ key = key, label = label, item = item, left = left, hand = hand,
            icon = item and Plain(C_Item.GetItemIconByID(item)) or key == "food" and "Interface\\Icons\\INV_Misc_Food_11"
                or Plain(C_Item.GetItemIconByID(tonumber(key:match("%d+")) or 0)),
            note = not item and "None in your bags." or nil })
    end

    -- The raid kit
    local meal
    for _, s in ipairs(M.KitRows()) do
        local pick
        for _, id in ipairs(s.entry.ids) do if not pick and InBags(id) then pick = id end end
        local first = s.entry.ids[1]
        if s.cat == "food" then
            meal = meal or pick
        elseif (s.cat == "flask" and f:Opt("flask")) or (s.cat == "elixir" and f:Opt("elixir")) then
            local gone, left = Lacks(s.aura, s.left)
            if gone then AddItem("kit" .. first, s.cat == "flask" and "Flask" or "Elixir", pick, left) end
        elseif s.kind == "weapon" and f:Opt("weapon") then
            local hand = s.entry.slot == "oh" and 17 or 16
            local gone, left = Lacks(s.aura, s.left)
            if gone and HasWeapon(hand) then
                AddItem("kit" .. first .. "hand" .. hand, hand == 17 and "Off hand" or "Weapon", pick, left, hand)
            end
        end
    end
    if f:Opt("food") then
        local gone, left = Lacks(M.AuraStatus({}, true))
        if gone then
            if not meal then        -- not in the kit: whatever buff food needs the highest level
                local best = -1
                L.EachStack(function(info)
                    local x = L.FoodFacts(info.itemID)
                    if x and x.buff and x.needs > best and x.needs <= (Num(UnitLevel("player")) or 0) then meal, best = info.itemID, x.needs end
                end)
            end
            AddItem("food", "Food", meal, left)
        end
    end
    if f:Opt("scroll") then
        for _, s in ipairs(SCROLLS) do
            local spells, item = {}, nil
            for _, x in ipairs(s[2]) do
                spells[#spells + 1] = x[2]
                if not item and InBags(x[1]) and Usable(x[1]) then item = x[1] end
            end
            local gone, left = false, nil
            if item then gone, left = Lacks(OnMe(spells)) end
            if gone and s.beaten and OnMe(sharedBy[s.beaten].all) ~= "off" then gone = false end
            if gone then AddItem("scroll" .. s[1], s[1], item, left) end
        end
    end

    -- Your own
    local char = M.char
    char.lastBuff = char.lastBuff or {}
    for _, b in ipairs(OWN[CLASS] or {}) do
        if f:Opt("own") and f:Opt("own_" .. b.key .. CLASS) then
            local cast, status, left
            if b.enchant then
                if HasWeapon(16) then
                    local _, secs = next(M.WeaponEnchants().mh)
                    status, left = secs and "on" or "off", Num(secs)
                    -- The imbue your gear set asks for, if it does
                    local gear = CF.modules.gear
                    local want = gear and gear.running and gear.WantedImbue and gear.WantedImbue()
                    for _, ranks in ipairs(b.kinds) do
                        local id = want and Best(ranks)
                        if id and SpellName(id) == want then cast = id end
                    end
                end
            else
                for i, ranks in ipairs(b.kinds) do
                    local now, secs = OnMe(ranks)
                    if now == "on" then
                        char.lastBuff[b.key] = i
                        status, left = now, secs
                        break
                    end
                    if status ~= "unknown" then status = now end
                end
            end
            local gone, secs = Lacks(status, left)
            if gone then
                cast = cast or Best(b.kinds[char.lastBuff[b.key] or 1] or {})
                for _, ranks in ipairs(b.kinds) do cast = cast or Best(ranks) end
                if cast then Add({ key = b.key, label = SpellName(cast) or b.label, icon = SpellIcon(cast), left = secs, spell = cast, unit = "player" }) end
            end
        end
    end

    -- Ones that go on others, from you or to you
    local group = Members()
    for _, b in ipairs(SHARED) do
        if f:Opt("shared_" .. b.key) then
            local mine = b.class == CLASS and b.key ~= "blessing"
            local cast = mine and f:Opt("own") and Best(b.ranks)
            local gone, left = false, nil
            if not b.mana or MANA[CLASS] then gone, left = Lacks(OnMe(b.all)) end
            if cast then
                local label, icon = b.label, SpellIcon(cast)
                if gone then
                    Add({ key = b.key, label = label, icon = icon, left = left, spell = cast, unit = "player" })
                elseif f:Opt("others") then
                    local n, first = 0, nil
                    for _, g in ipairs(group) do
                        if (not b.mana or (g.class and MANA[g.class])) and Plain(UnitIsVisible(g.unit)) and OnUnit(g.unit, b.all) == "off" then
                            n, first = n + 1, first or g.unit
                        end
                    end
                    if first then
                        local name = Plain((UnitName(first)))
                        Add({ key = b.key, label = label, icon = icon, spell = cast, unit = first, count = n,
                            note = ("%s of your group %s it. A click casts it on %s."):format(n, n == 1 and "needs" or "need", name or "the first") })
                    end
                end
            elseif gone and not mine and f:Opt("raid") then
                for _, g in ipairs(group) do
                    if g.class == b.class and g.level and g.level >= b.level then
                        Add({ key = b.key, label = b.label, icon = SpellIcon(b.ranks[1]), left = left,
                            note = "Someone in your group may be able to give you this." })
                        break
                    end
                end
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- When and where
---------------------------------------------------------------------------
local moment, checking = 0, 0       -- until then: a ready check or a door just passed; a ready check

local function MayShow(f)
    if InCombatLockdown() or not CF.AurasReadable() then return false end
    if Plain(UnitIsDeadOrGhost("player")) or Plain(UnitOnTaxi("player")) then return false end
    if f:Opt("group") and not Plain(IsInGroup()) then return false end
    if not CF.HUD.Where(f) then return false end
    local now = GetTime()
    if now < checking then return true end
    if f:Opt("when") == "MOMENTS" and now >= moment then return false end
    if not f:Opt("resting") and Plain(IsResting()) then return false end
    return f:Opt("mounted") or not Plain(IsMounted())
end

---------------------------------------------------------------------------
-- The icons
---------------------------------------------------------------------------
local GAP, MAX = 8, 12
local box
local icons = {}
local previewing = false
local Soon

local function Tip(b)
    local r = b.row
    if not r then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if r.item then GameTooltip:SetItemByID(r.item)
    elseif r.spell and GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(r.spell)
    else GameTooltip:SetText(r.label, 1, 1, 1) end
    if r.left then GameTooltip:AddLine(M.ShortTime(r.left) .. " left.", 1, 0.8, 0.3) end
    if r.note then GameTooltip:AddLine(r.note, 0.7, 0.7, 0.7, true) end
    GameTooltip:AddLine((r.spell and "Click to cast it. " or r.item and "Click to use it. " or "")
        .. "Right-click: not until the next loading screen.", 0.4, 0.8, 1, true)
    GameTooltip:Show()
end

local function MakeIcon(i)
    local b = CreateFrame("Button", "ConvrgeForeverBuffRemind" .. i, box, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.icon = D.Icon(b)
    b.icon:SetPoint("CENTER")
    b.label = b.icon.over:CreateFontString(nil, "OVERLAY")
    b.label:SetPoint("TOP", b.icon, "BOTTOM", 0, -2)
    b.label:SetWordWrap(false)
    b:SetScript("OnEnter", Tip)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:SetScript("PostClick", function(self, button, down)
        if button == "RightButton" and not down and self.row and not previewing then
            dismissed[self.row.key] = true
            GameTooltip:Hide()
            Soon(remind)
        end
    end)
    b:Hide()
    icons[i] = b
end

local SAMPLE = {
    { key = "food", label = "Food", icon = "Interface\\Icons\\INV_Misc_Food_11" },
    { key = "flask", label = "Flask", icon = "Interface\\Icons\\INV_Potion_62", left = 90 },
    { key = "fort", label = "Fortitude", icon = "Interface\\Icons\\Spell_Holy_WordFortitude" },
}

-- Only out of combat.
local function Apply()
    if not box then return end
    local f = remind
    local rows = previewing and f.active and SAMPLE or f.active and MayShow(f) and Missing(f) or {}
    local size, small, look = f:Opt("size"), f:Opt("textSize"), D.Look()
    local step = math.max(size, f:Opt("labels") and small * 5 or 0) + GAP
    local n = math.min(#rows, MAX)
    for i = #icons + 1, n do MakeIcon(i) end
    for i, b in ipairs(icons) do
        local r = i <= n and rows[i] or nil
        b.row = r
        b:SetAttribute("type1", r and not previewing and (r.spell and "spell" or r.item and "item") or nil)
        b:SetAttribute("spell", r and r.spell and (SpellName(r.spell) or r.spell) or nil)
        b:SetAttribute("unit", r and r.unit or nil)
        b:SetAttribute("item", r and r.item and "item:" .. r.item or nil)
        b:SetAttribute("target-slot", r and r.hand or nil)
        if r then
            b:SetSize(size, size)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", box, "TOPLEFT", (i - 1) * step + (step - GAP - size) / 2, 0)
            b.icon:Style(size, r.spell and look.accent or nil)
            b.icon:SetIcon(r.icon)
            b.icon.tex:SetDesaturated(not (r.spell or r.item) and not previewing)
            b.icon.count:SetText(r.left and M.ShortTime(r.left) or r.count and tostring(r.count) or "")
            D.SetFont(b.label, look, small, "OUTLINE")
            b.label:SetWidth(step - 2)
            b.label:SetText(f:Opt("labels") and r.label or "")
        end
        b:SetShown(r ~= nil)
    end
    if n > 0 then
        box:SetSize(n * step - GAP, size + (f:Opt("labels") and small + 4 or 0))
        if not box.driven then
            box.driven = true
            RegisterStateDriver(box, "visibility", "[combat] hide; show")
        end
        box:Show()
    else
        if box.driven then box.driven = nil; UnregisterStateDriver(box, "visibility") end
        box:Hide()
    end
end
local function Refresh() CF.AfterCombat("consumes.remind", Apply) end

function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.4, function() f.soon = nil; if not InCombatLockdown() then Apply() end end)
end

local function Moment(f, seconds)
    moment = GetTime() + seconds
    Soon(f)
    f:After(seconds + 0.1, Soon)
end

---------------------------------------------------------------------------
-- buffRemind
---------------------------------------------------------------------------
local options = {
    { key = "food", label = "Food (Well Fed)", default = true },
    { key = "flask", label = "The flask in your raid kit", default = true },
    { key = "elixir", label = "The elixirs in your raid kit", default = true },
    { key = "weapon", label = "Oils, stones and poisons in your raid kit", default = true },
    { key = "scroll", label = "Scrolls you carry", default = true, tip = "Only while the class buff that does the same isn't on you." },
    { key = "carried", label = "Only what you have in your bags", default = true },
    { key = "own", label = "Buffs you can cast on yourself and others", default = true },
}
for _, b in ipairs(OWN[CLASS] or {}) do
    options[#options + 1] = { key = "own_" .. b.key .. CLASS, label = b.label, default = not b.off,
        when = function(f) return f:Opt("own") end }
end
for _, o in ipairs({
    { key = "others", label = "Say when others in your group lack yours", default = true, when = function(f) return f:Opt("own") end },
    { key = "raid", label = "Buffs others in your group could give you", default = true,
        tip = "Goes by their class and level. It can't tell who learned Divine Spirit, or which blessing you'd like." },
}) do options[#options + 1] = o end
for _, b in ipairs(SHARED) do
    options[#options + 1] = { key = "shared_" .. b.key, label = b.label, default = not b.off,
        when = function(f) return f:Opt("raid") or b.class == CLASS and f:Opt("own") end }
end
for _, o in ipairs({
    { key = "before", label = "Also when it ends within (minutes)", kind = "stepper", min = 0, max = 10, step = 1, big = 5, default = 2 },
    { key = "when", label = "When", kind = "choice", default = "ALWAYS",
        choices = { { "ALWAYS", "Out of combat" }, { "MOMENTS", "Only at a ready check or entering an instance" } } },
    { key = "readyCheck", label = "At a ready check, also in cities and mounted", default = true },
    { key = "entering", label = "On entering an instance", default = true, when = function(f) return f:Opt("when") == "MOMENTS" end },
    { key = "seconds", label = "For this many seconds", kind = "stepper", min = 10, max = 300, step = 5, big = 30, default = 60 },
}) do options[#options + 1] = o end
CF.HUD.WhereOptions(options)
for _, o in ipairs({
    { key = "group", label = "Only in a group", default = false },
    { key = "resting", label = "Also in inns and cities", default = false },
    { key = "mounted", label = "Also while mounted", default = false },
    { key = "labels", label = "Names under the icons", default = true },
    { key = "size", label = "Icon size", kind = "stepper", min = 20, max = 64, step = 1, big = 4, default = 40 },
    { key = "textSize", label = "Text size", kind = "stepper", min = 8, max = 18, step = 1, big = 4, default = 11 },
}) do options[#options + 1] = o end

remind = CF:NewFeature("consumes", {
    key = "buffRemind", label = "Buff reminders", page = "remind",
    tip = "Icons for the buffs you're missing, out of combat. Click one to cast or use it; right-click hides it until the next loading "
        .. "screen. Nothing shows while the game hides buffs (fights, boss encounters, battlegrounds), since missing can't be told from hidden.",
    options = options,
    events = {
        BAG_UPDATE_DELAYED = Soon, GROUP_ROSTER_UPDATE = Soon, PLAYER_REGEN_ENABLED = Soon, WEAPON_ENCHANT_CHANGED = Soon,
        PLAYER_UPDATE_RESTING = Soon, PLAYER_MOUNT_DISPLAY_CHANGED = Soon, PLAYER_ALIVE = Soon, PLAYER_UNGHOST = Soon, PLAYER_DEAD = Soon,
        PLAYER_EQUIPMENT_CHANGED = Soon, SPELLS_CHANGED = Soon, ZONE_CHANGED_NEW_AREA = Soon, ADDON_RESTRICTION_STATE_CHANGED = Soon,
        PLAYER_CONTROL_GAINED = Soon,
        READY_CHECK = function(f)
            if not f:Opt("readyCheck") then return end
            checking = GetTime() + f:Opt("seconds")
            Moment(f, f:Opt("seconds"))
        end,
        PLAYER_ENTERING_WORLD = function(f)
            wipe(dismissed)
            if f:Opt("entering") and Plain((IsInInstance())) then Moment(f, f:Opt("seconds")) else Soon(f) end
        end,
    },
    Enable = function(f)
        f.soon, moment, checking = nil, 0, 0
        CF.AfterCombat("consumes.remind", function()
            if not f.active then return end
            if not box then
                box = CreateFrame("Frame", "ConvrgeForeverBuffRemind", UIParent)
                box:SetFrameStrata("MEDIUM")
                box:SetClampedToScreen(true)
                box:SetSize(40, 40)
                box:Hide()
                f.auras = CreateFrame("Frame")
                f.auras:SetScript("OnEvent", function() if f.active and not InCombatLockdown() then Soon(f) end end)
                CF.Layout.Register("consumes.remind", {
                    frame = box, label = "Buff reminders", default = { "CENTER", "CENTER", 0, 200 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on; Refresh() end,
                })
            end
            f.auras:RegisterUnitEvent("UNIT_AURA", "player")
            Apply()
        end)
        -- Buffs run out quietly, and other people's aren't listened to one by one.
        f:Every(8, function() if not previewing and MayShow(f) then Soon(f) end end)
    end,
    Changed = Refresh,
    Disable = function(f)
        if f.auras then f.auras:UnregisterAllEvents() end
        Refresh()
    end,
})
W.OnSkinChanged(function() if remind.active then Refresh() end end)

---------------------------------------------------------------------------
-- Profession cooldowns
---------------------------------------------------------------------------
local H = 3600
-- spells: { [recipe] = seconds }. Transmutes share one cooldown.
local CRAFTS = {
    { key = "transmute", label = "Transmute", icon = 17187, spells = {
        [17187] = 47 * H, [1317279] = 47 * H, [17559] = 23 * H, [17560] = 23 * H, [17561] = 23 * H, [17562] = 23 * H, [17563] = 23 * H,
        [17564] = 23 * H, [17565] = 23 * H, [17566] = 23 * H, [22430] = 2 * H } },
    { key = "mooncloth", label = "Mooncloth", icon = 18560, spells = { [18560] = 95 * H } },
    { key = "saltShaker", label = "Salt Shaker", item = 15846, spells = { [19566] = 71 * H } },
    { key = "snowmaster", label = "Snowmaster 9000", item = 17716, spells = { [21935] = 23 * H }, off = true },
}
local craftBy, spellCraft = {}, {}
for _, c in ipairs(CRAFTS) do
    craftBy[c.key] = c
    for id, secs in pairs(c.spells) do
        spellCraft[id] = c
        c.longest = math.max(c.longest or 0, secs)
    end
end

local crafts, list

local function Records() M.db.crafts = M.db.crafts or {}; return M.db.crafts end

local function MyKey()
    local name, rules = CF.PlayerName(), CF.Ruleset()
    return name and rules and CF.KeyName(name) .. "-" .. rules
end

local function Record()
    local key = MyKey()
    if not key then return nil end
    local all, guid = Records(), Plain(UnitGUID("player"))
    local r = all[key]
    if not r then
        for k, old in pairs(all) do
            if guid and old.guid == guid then r = old; all[k] = nil break end       -- saved under an older key
        end
        r = r or { ready = {}, told = {} }
        all[key] = r
    end
    r.name, r.class, r.guid = CF.PlayerName(), CLASS, guid or r.guid
    return r, key
end

-- Seconds until a cooldown ends, 0 when it's ready, nil when hidden or not known.
local function Left(start, duration)
    start, duration = Num(start), Num(duration)
    if not (start and duration) then return nil end
    if duration < 60 then return 0 end                      -- the global cooldown
    if start > GetTime() + 1 then start = start - 2 ^ 32 / 1000 end     -- started before the computer's clock wrapped
    return math.max(0, start + duration - GetTime())
end

local function SpellLeft(id)
    local get = C_Spell and C_Spell.GetSpellCooldown
    if not get then return nil end
    local ok, c = pcall(get, id)
    if ok and type(c) == "table" and not CF.IsSecret(c) then return Left(c.startTime, c.duration) end
end

-- What the open profession window says about a recipe: known, seconds left.
local function FromWindow(id)
    local T = C_TradeSkillUI
    if not (T and T.GetRecipeInfo and T.GetRecipeCooldown) then return nil end
    local ok, info = pcall(T.GetRecipeInfo, id)
    if not ok or type(info) ~= "table" or not Plain(info.learned) then return nil end
    local ok2, left = pcall(T.GetRecipeCooldown, id)
    if not ok2 or CF.IsSecret(left) then return true end
    return true, Num(left) or 0
end

-- A cooldown the game shows always counts. A "ready" over one we have only counts when the
-- profession window says it: elsewhere a cooldown may simply not be loaded yet.
local function Note(r, key, left, sure)
    local was = r.ready[key]
    if left and left > 0 then
        local ends = math.floor(time() + left)
        if not was or math.abs(ends - was) > 5 then r.ready[key] = ends end
    elseif sure and was and was > time() then
        r.ready[key] = 0
    elseif not was then
        r.ready[key] = 0
    end
end

local function ReadCrafts()
    if InCombatLockdown() then return end
    local r, key = Record()
    if not r then return end
    for _, c in ipairs(CRAFTS) do
        local has, longest, sure = r.ready[c.key] ~= nil, nil, false
        if c.item then
            if InBags(c.item) or (PlayerHasToy and Plain(PlayerHasToy(c.item))) then
                has = true
                local get = C_Container.GetItemCooldown or C_Item.GetItemCooldown
                if get then longest = Left(get(c.item)) end
            end
        else
            for id in pairs(c.spells) do
                local learned, left = FromWindow(id)
                if learned then
                    has = true
                    sure = sure or left ~= nil
                elseif Knows(id) then has = true end
                left = left or SpellLeft(id)
                if left then longest = math.max(longest or 0, left) end
            end
        end
        if has then Note(r, c.key, longest, sure) end
    end
    if not next(r.ready) then Records()[key] = nil end
end

---------------------------------------------------------------------------
-- The list and the alert
---------------------------------------------------------------------------
local function LongTime(sec)
    if sec >= 86400 then return ("%dd %dh"):format(math.floor(sec / 86400), math.floor(sec % 86400 / 3600)) end
    if sec >= 3600 then return ("%dh %dm"):format(math.floor(sec / 3600), math.floor(sec % 3600 / 60)) end
    return ("%dm"):format(math.max(1, math.floor(sec / 60)))
end

local function CraftIcon(c) return c.item and Plain(C_Item.GetItemIconByID(c.item)) or c.icon and SpellIcon(c.icon) end

-- Everything followed: { c, r, key, ends, mine }, ready ones first.
local function Followed(f)
    local out, me = {}, MyKey()
    for key, r in pairs(Records()) do
        if key == me or f:Opt("alts") then
            for _, c in ipairs(CRAFTS) do
                local ends = r.ready[c.key]
                if ends and f:Opt("craft_" .. c.key) then out[#out + 1] = { c = c, r = r, key = key, ends = ends, mine = key == me } end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.ends ~= b.ends then return a.ends < b.ends end
        if a.key ~= b.key then return a.key < b.key end
        return a.c.key < b.c.key
    end)
    return out
end

local Draw

local function Rows(f)
    local rows, now = {}, time()
    for _, x in ipairs(Followed(f)) do
        local left = x.ends - now
        if left > 0 or not f:Opt("hideReady") then
            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[x.r.class or ""]
            rows[#rows + 1] = {
                label = x.mine and x.c.label or ("%s: %s"):format(x.r.name or "?", x.c.label), icon = CraftIcon(x.c),
                value = left > 0 and LongTime(left) or W.C(W.GREEN, "Ready"),
                fraction = left > 0 and 1 - math.min(1, left / x.c.longest) or 1,
                color = color and { color.r, color.g, color.b },
                tip = function(tt)
                    tt:SetText(x.c.label, 1, 1, 1)
                    tt:AddLine(x.r.name or "?", 0.7, 0.7, 0.7)
                    if left > 0 then tt:AddLine("Ready " .. date("%a %d %b, %H:%M", x.ends), 1, 1, 1)
                    else tt:AddLine("As far as we know: it's looked at while you play that character.", 0.7, 0.7, 0.7, true) end
                    tt:AddLine("Right-click to take it off the list.", 0.4, 0.8, 1, true)
                end,
                click = function(button)
                    if button ~= "RightButton" then return end
                    x.r.ready[x.c.key] = nil
                    if not next(x.r.ready) and not x.mine then Records()[x.key] = nil end
                    Draw(f)
                end,
            }
        end
    end
    return rows
end

function Draw(f)
    if not list then return end
    local show = f:Opt("show")
    local rows = show ~= "NEVER" and not InCombatLockdown() and (show ~= "RESTING" or Plain(IsResting())) and Rows(f) or {}
    list:Fill(rows)
    list:Show(#rows > 0)
end

-- Says what came off cooldown, once each time.
local function Alert(f)
    if not f:Opt("alert") or InCombatLockdown() then return end
    local said = {}
    for _, x in ipairs(Followed(f)) do
        if x.ends > 0 and x.ends <= time() and x.r.told[x.c.key] ~= x.ends then
            x.r.told[x.c.key] = x.ends
            said[#said + 1] = { text = x.mine and x.c.label or ("%s (%s)"):format(x.c.label, x.r.name or "?"), icon = CraftIcon(x.c) }
        end
    end
    if #said == 0 then return end
    local names = {}
    for i, s in ipairs(said) do names[i] = s.text end
    CF.Print("ready again: " .. table.concat(names, ", ") .. ".", "Professions")
    CF.Alerts.Show({ key = "consumes.crafts", icon = said[1].icon, seconds = 6, color = { 0.4, 1, 0.4 },
        text = "Ready: " .. said[1].text .. (#said > 1 and (" and %d more"):format(#said - 1) or ""),
        sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
end

local function Look(f) ReadCrafts(); Alert(f); Draw(f) end
local function LookSoon(f)
    if f.soon or InCombatLockdown() then return end
    f.soon = true
    f:After(1, function() f.soon = nil; Look(f) end)
end

local function Made(f, unit, _, spell)
    spell = Plain(spell)
    local c = Plain(unit) == "player" and spell and spellCraft[spell]
    if not c then return end
    local r = Record()
    if not r then return end
    -- By the table for now; the game's own answer a moment later wins.
    r.ready[c.key] = time() + c.spells[spell]
    f:After(2, Look)
end

options = {}
for _, c in ipairs(CRAFTS) do options[#options + 1] = { key = "craft_" .. c.key, label = c.label, default = not c.off } end
for _, o in ipairs({
    { key = "alts", label = "Your other characters too", default = true, tip = "Each is looked at while you play it with this on." },
    { key = "alert", label = "Say when one is ready", default = true },
    { key = "sound", label = "With a sound", default = false, when = function(f) return f:Opt("alert") end },
    { key = "show", label = "Show the list", kind = "choice", default = "ALWAYS",
        choices = { { "ALWAYS", "Out of combat" }, { "RESTING", "In inns and cities" }, { "NEVER", "Never" } } },
    { key = "hideReady", label = "Leave out what's ready", default = false },
    { key = "bars", label = "Bars", default = true },
    { key = "lock", label = "Lock the list in place", default = false },
    { key = "width", label = "Width", kind = "stepper", min = 120, max = 500, step = 10, big = 50, default = 220 },
    { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 11 },
}) do options[#options + 1] = o end

crafts = CF:NewFeature("consumes", {
    key = "professionCooldowns", label = "Profession cooldowns", page = "remind",
    tip = "Follows transmutes, Mooncloth and the Salt Shaker on all your characters, and says when one is ready. If one is missing, "
        .. "open that profession once.",
    options = options,
    events = {
        PLAYER_ENTERING_WORLD = function(f) f:After(8, Look) end,
        UNIT_SPELLCAST_SUCCEEDED = Made,
        TRADE_SKILL_SHOW = LookSoon, TRADE_SKILL_LIST_UPDATE = LookSoon, BAG_UPDATE_COOLDOWN = LookSoon,
        PLAYER_UPDATE_RESTING = Draw, PLAYER_REGEN_DISABLED = Draw, PLAYER_REGEN_ENABLED = LookSoon,
    },
    Enable = function(f)
        f.soon = nil
        if not list then
            list = CF.Progress.ListWindow(f, "consumes.crafts", {
                label = "Profession cooldowns", default = { "TOPLEFT", "TOPLEFT", 20, -260 },
                sample = function()
                    return {
                        { label = "Transmute", value = W.C(W.GREEN, "Ready"), fraction = 1, icon = SpellIcon(17187) },
                        { label = "Mooncloth", value = "2d 4h", fraction = 0.45, icon = SpellIcon(18560) },
                    }
                end,
            })
        end
        list:Style()
        f:After(2, Look)
        f:Every(30, function() Alert(f); Draw(f) end)
    end,
    Changed = function(f) list:Style(); Draw(f) end,
    Disable = function() if list then list:Show(false) end end,
})
