-- What an item gives: its stats, set bonuses and what its effects come to on average, whether you
-- can use it, and what you're wearing.
--
--   X.Stats(item)            by ID or link: { STAT = n, dps, speed, armor, set, unknown = { text, ... },
--                            average = { text, ... } }; nil while the game loads it. Don't change it: it's kept.
--                            An enchant on a link is left out: it can be put on the next piece as well.
--   X.Usable(item, spec)     true; or false, why, "class"|"type"|"skill"|"level"
--   X.Slots(item, spec)      the slots it could go in, main hand first; its hand ("two", "one", ...; see Items.lua)
--   X.MyGear()               { [slot] = link } of your own gear, kept until it changes. Don't change it.
--   X.STAT_NAMES[STAT], X.STAT_ORDER
--
-- The stats: STR AGI STA INT SPI, AP (melee and ranged), RAP, FAP (in forms), DMG and HEAL (spell damage and
-- healing), FIRE FROST ARCANE SHADOW NATURE HOLY (damage of one school), HIT CRIT HASTE EXP DODGE PARRY BLOCK
-- (percent), BLOCKVALUE DEF MP5 HP5 PIERCE (resistance) ARP (armor) WDMG HEALTH MANA, and resistances RFIRE
-- RFROST RARCANE RSHADOW RNATURE RHOLY RALL. On WoW Forever hit, critical strike and the like are plain
-- percent on the item, the same for weapons and spells, and there are no ratings to convert.
--
-- The client is asked with C_TooltipInfo, whose lines it builds from its TOOLTIP_ITEM_STAT_... strings, so
-- they're read back with the same strings in any language. Effects are English only.

local _, CF = ...
local X = CF.Best
local Plain = CF.Plain

local NAMES = {
    { "STR", "Strength" }, { "AGI", "Agility" }, { "STA", "Stamina" }, { "INT", "Intellect" }, { "SPI", "Spirit" },
    { "AP", "Attack power" }, { "RAP", "Ranged attack power" }, { "FAP", "Attack power in forms" }, { "DMG", "Spell damage" }, { "HEAL", "Healing" },
    { "FIRE", "Fire damage" }, { "FROST", "Frost damage" }, { "ARCANE", "Arcane damage" }, { "SHADOW", "Shadow damage" },
    { "NATURE", "Nature damage" }, { "HOLY", "Holy damage" }, { "HIT", "Hit, 1%" }, { "CRIT", "Critical strike, 1%" }, { "HASTE", "Haste, 1%" },
    { "EXP", "Expertise, 1%" }, { "MP5", "Mana per 5 sec" }, { "HP5", "Health per 5 sec" }, { "PIERCE", "Spell piercing" }, { "ARP", "Armor piercing" },
    { "DEF", "Defense" }, { "DODGE", "Dodge, 1%" }, { "PARRY", "Parry, 1%" }, { "BLOCK", "Block, 1%" }, { "BLOCKVALUE", "Block value" },
    { "armor", "Armor" }, { "HEALTH", "Health" }, { "MANA", "Mana" }, { "WDMG", "Weapon damage" },
    { "dps", "Weapon damage per second" }, { "swing", "Weapon damage per hit" }, { "odps", "Off hand damage per second" },
    { "rdps", "Ranged damage per second" }, { "rswing", "Ranged damage per hit" },
    { "RALL", "All resistances" }, { "RFIRE", "Fire resistance" }, { "RFROST", "Frost resistance" }, { "RARCANE", "Arcane resistance" },
    { "RSHADOW", "Shadow resistance" }, { "RNATURE", "Nature resistance" }, { "RHOLY", "Holy resistance" },
}
X.STAT_NAMES, X.STAT_ORDER = {}, {}
for i, n in ipairs(NAMES) do X.STAT_NAMES[n[1]] = n[2]; X.STAT_ORDER[i] = n[1] end

---------------------------------------------------------------------------
-- Reading the client's tooltip lines
---------------------------------------------------------------------------
-- { stats, one of the client's strings, its English }: a stat per number, "A+B" when one number is for both.
local TIP = "TOOLTIP_ITEM_STAT_%s_INCREASE"
local LINES = {
    { "STR", "ITEM_MOD_STRENGTH", "%c%s Strength" }, { "AGI", "ITEM_MOD_AGILITY", "%c%s Agility" },
    { "STA", "ITEM_MOD_STAMINA", "%c%s Stamina" }, { "INT", "ITEM_MOD_INTELLECT", "%c%s Intellect" },
    { "SPI", "ITEM_MOD_SPIRIT", "%c%s Spirit" }, { "HEALTH", "ITEM_MOD_HEALTH", "%c%s Health" }, { "MANA", "ITEM_MOD_MANA", "%c%s Mana" },
    { "armor", "ARMOR_TEMPLATE", "%s Armor" }, { "armor", TIP:format("ARMOR"), "+%1$d Armor" }, { "BLOCKVALUE", "SHIELD_BLOCK_TEMPLATE", "%s Block" },
    { "dps", "DPS_TEMPLATE", "(%s damage per second)" },
    { "RALL", "ITEM_RESIST_ALL", "%c%d to All Resistances" },
    { "DMG+HEAL", "SPELL_POWER", "Equip: Increases damage and healing done by magical spells and effects by up to %1$d." },
    { "HEAL", "SPELL_HEALING", "Equip: Increases healing done by magical spells and effects by up to %1$d." },
    { "DMG", "SPELL_DAMAGE", "Equip: Increases damage done by magical spells and effects by up to %1$d." },
    { "HEAL,DMG", "SPELL_HEALING_INCREASE_DAMAGE", "Equip: Increases healing done by up to %1$d and damage done by up to %2$d for all magical spells and effects." },
    { "WDMG", "WEAPON_DAMAGE", "Equip: +%1$d Weapon Damage." }, { "HIT", "HIT_PERCENT", "Equip: Improves your chance to hit by %1$.1f%%." },
    { "CRIT", "CRIT_PERCENT", "Equip: Improves your chance to get a critical strike by %1$.1f%%." },
    { "MP5", "MANA_REGEN", "Equip: Restores %1$d Mana per 5 sec." }, { "HP5", "HEALTH_REGEN", "Equip: Restores %1$d Health per 5 sec." },
    { "DEF", "DEFENSE", "Equip: Increased Defense +%1$d." }, { "BLOCKVALUE", "BLOCK_VALUE", "Equip: Increases the Block Value of your shield by %1$d." },
    { "BLOCK", "BLOCK_CHANCE", "Equip: Increases your chance to Block attacks with a shield by %1$.1f%%." },
    { "PIERCE", "SPELL_PENETRATION", "Equip: Your spells pierce %1$d Magical Resistance." }, { "ARP", "ARMOR_PENETRATION", "Equip: Your attacks pierce up to %1$d Armor." },
    { "AP", "ATTACK_POWER", "Equip: +%1$d Attack Power." }, { "RAP", "RANGED_ATTACK_POWER", "Equip: +%1$d Ranged Attack Power." },
    { "EXP", "EXPERTISE_PCT", "Equip: Reduces chance to be Dodged or Parried by %1$.1f%%." },
    { "HASTE", "HASTE_PCT", "Equip: Increases your attack speed and casting speed by %1$.1f%%." },
    { "DODGE", "DODGE_PCT", "Equip: Increases your chance to Dodge an attack by %1$.1f%%." }, { "PARRY", "PARRY_PCT", "Equip: Increases your chance to Parry an attack by %1$.1f%%." },
    -- No string of the client's for these
    { "FAP", nil, "Equip: +%1$d Attack Power in Cat, Bear, and Dire Bear forms only." },
    { "CRIT", nil, "Equip: Improves your chance to get a critical strike with spells by %1$.1f%%." },
    { "CRIT", nil, "Equip: Improves your chance to get a critical strike with melee attacks by %1$.1f%%." },
    { "HIT", nil, "Equip: Improves your chance to hit with spells by %1$.1f%%." },
    { "MP5", nil, "Restores +%1$d mana per 5 sec." }, { "HP5", nil, "Restores +%1$d health per 5 sec." }, { "RAP", nil, "+%1$d Ranged Attack Power" },
}
for i, s in ipairs({ "HOLY", "FIRE", "NATURE", "FROST", "SHADOW", "ARCANE" }) do
    local name = s:sub(1, 1) .. s:sub(2):lower()
    LINES[#LINES + 1] = { s, s .. "_DAMAGE", "Equip: Increases damage done by " .. name .. " spells and effects by up to %1$d." }
    LINES[#LINES + 1] = { "R" .. s, function() local n = _G["RESISTANCE" .. i .. "_NAME"]; return type(n) == "string" and "+%1$d " .. n or nil end, "+%1$d " .. name .. " Resistance" }
end

-- "1.0" and "1,0" are one, "1,234" and "1.234" a thousand and some.
local function Number(s)
    s = s:gsub("[%s\194\160]", "")
    local whole, rest = s:match("^(%d+)[.,](%d%d?)$")
    if whole then return tonumber(whole .. "." .. rest) end
    return tonumber((s:gsub("[.,]", "")))
end

-- A string for formatting turned into a pattern that reads the line back: every number is caught.
local function Pattern(text)
    text = text:lower():gsub("%%%%", "\1"):gsub("%%%d?%$?c", "\2"):gsub("%+", "\2"):gsub("%%%d?%$?[%d.]*[sdf]", "\3")
    text = text:gsub("[%^%$%(%)%%%.%[%]%*%-%?]", "%%%0")
    -- A plus sign may or may not be written
    return "^" .. text:gsub("\1", "%%%%"):gsub("\2", "%%+?"):gsub("\3", "(%%d[%%d.,]*)"):gsub("%%%.$", "%%.?") .. "$"
end

local patterns, equip, use, proc, speedWord
local function Prepare()
    patterns = {}
    local seen = {}
    local function Add(stats, text)
        if type(text) ~= "string" then return end
        local p = Pattern(text)
        if seen[p] then return end
        seen[p] = true
        local keys = {}
        for part in stats:gmatch("[^,]+") do
            local both = {}
            for k in part:gmatch("[^+]+") do both[#both + 1] = k end
            keys[#keys + 1] = both
        end
        patterns[#patterns + 1] = { p, keys }
    end
    for _, l in ipairs(LINES) do
        if type(l[2]) == "function" then Add(l[1], l[2]())
        elseif l[2] then Add(l[1], _G[TIP:format(l[2])] or _G[l[2]]) end
        Add(l[1], l[3])
    end
    local function Word(name, english) return ((type(_G[name]) == "string" and _G[name] or english):lower()) end
    equip, use, proc = Word("ITEM_SPELL_TRIGGER_ONEQUIP", "Equip:"), Word("ITEM_SPELL_TRIGGER_ONUSE", "Use:"), Word("ITEM_SPELL_TRIGGER_ONPROC", "Chance on hit:")
    speedWord = Word("SPEED", "Speed")
end

local function Clean(text)
    return strtrim((text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("[\r\n]+", " ")))
end

-- Adds one line of a tooltip to stats. Returns true when it was one of them, or the text of an effect.
function X.ReadLine(text, stats)
    if not patterns then Prepare() end
    text = Clean(text)
    local low = text:lower()
    for _, p in ipairs(patterns) do
        local a, b = low:match(p[1])
        if a then
            for i, keys in ipairs(p[2]) do
                local v = Number(i == 1 and a or b or "")
                for _, k in ipairs(keys) do stats[k] = (stats[k] or 0) + (v or 0) end
            end
            return true
        end
    end
    local speed = low:match("^" .. speedWord .. " ([%d.,]+)$")
    if speed then stats.speed = Number(speed) return true end
    for _, start in ipairs({ equip, use, proc }) do
        if low:sub(1, #start) == start then return false, text end
    end
    return false
end

---------------------------------------------------------------------------
-- Effects
---------------------------------------------------------------------------
-- What a "Use:" gives while it lasts, when the text has it as plain numbers.
local GIVES = {
    { "increases damage and healing done by magical spells and effects by up to (%d+)", "DMG", "HEAL" },
    { "increases healing done by magical spells and effects by up to (%d+)", "HEAL" },
    { "increases damage done by magical spells and effects by up to (%d+)", "DMG" },
    { "increases your melee and ranged attack power by (%d+)", "AP" }, { "increases attack power by (%d+)", "AP" }, { "%+(%d+) attack power", "AP" },
    { "increases your attack speed and casting speed by (%d+)%%", "HASTE" }, { "increases the critical hit chance of spells by (%d+)%%", "CRIT" },
    { "increases the block value of your shield by (%d+)", "BLOCKVALUE" }, { "increases your block value by (%d+)", "BLOCKVALUE" },
    { "increases spirit by (%d+)", "SPI" }, { "increases armor by (%d+)", "armor" }, { "increases your armor by (%d+)", "armor" }, { "increases your dodge chance by (%d+)%%", "DODGE" },
    { "increases your block chance by (%d+)%%", "BLOCK" }, { "increases all attributes by (%d+)", "STR", "AGI", "STA", "INT", "SPI" },
}
-- With these it isn't that plain: it wears off, needs something, or costs something too.
local CATCH = { "reduced by", "decreas", "every time", "your next", "the next", "stacking", "stacks", "doubled", "chance", "after", "while", "wears", "party" }
local UNIT = { sec = 1, min = 60, hour = 3600, hours = 3600, hrs = 3600, hr = 3600, day = 86400, days = 86400 }

local function Cooldown(low)
    local text = low:match("%(([^()]+) cooldown%)")
    if not text then return nil end
    local s = 0
    for n, unit in text:gmatch("(%d+) (%a+)") do s = s + n * (UNIT[unit] or 0) end
    return s > 0 and s or nil
end

-- What an effect comes to if it's used as often as it can be: { STAT = n }, or nil when the text doesn't tell.
function X.EffectAverage(text)
    local low = text:lower()
    local every = Cooldown(low)
    if not every or not low:find("^use:") then return nil end
    for _, w in ipairs(CATCH) do if low:find(w, 1, true) then return nil end end
    local a, b = low:match("^use: restores (%d+) to (%d+) mana")
    a = a or low:match("^use: restores (%d+) mana%.")
    if a then return { MP5 = (a + (b or a)) / 2 * 5 / every } end
    local lasts = tonumber(low:match("for (%d+) sec"))
    if not lasts then return nil end
    for _, g in ipairs(GIVES) do
        local from, _, n = low:find(g[1])
        if n and from <= 6 then
            local out = {}
            for i = 2, #g do out[g[i]] = n * math.min(1, lasts / every) end
            -- "... and defense skill by 5": half of it is still unknown
            return out, low:find("for " .. lasts .. " sec", 1, true) and not low:find(" and .- by .-%d", select(2, low:find(g[1])))
        end
    end
end

-- Puts effects into stats: what they come to on average, and the rest as unknown.
function X.AddEffects(stats, texts)
    for _, text in ipairs(texts or {}) do
        local avg, all = X.EffectAverage(text)
        for k, v in pairs(avg or {}) do stats[k] = (stats[k] or 0) + v end
        if avg then stats.average = stats.average or {}; table.insert(stats.average, text) end
        if not avg or all == false then stats.unknown = stats.unknown or {}; table.insert(stats.unknown, text) end
    end
end

---------------------------------------------------------------------------
-- An item's stats
---------------------------------------------------------------------------
local FROM_API = { STR = "ITEM_MOD_STRENGTH_SHORT", AGI = "ITEM_MOD_AGILITY_SHORT", STA = "ITEM_MOD_STAMINA_SHORT", INT = "ITEM_MOD_INTELLECT_SHORT",
    SPI = "ITEM_MOD_SPIRIT_SHORT", armor = "RESISTANCE0_NAME", dps = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" }
local cache, asked = {}, {}

function X.ItemID(item)
    return type(item) == "number" and item or type(item) == "string" and tonumber(item:match("item:(%d+)")) or nil
end

-- The link's item without enchant and gems, and whether it's no more than the plain item.
local function Bare(link)
    local text = link:match("(item:[%-%d:]+)")
    if not text then return nil end
    local f = { strsplit(":", text) }
    for i = 3, 7 do if f[i] then f[i] = "" end end
    -- 8 a random suffix, 13 and on bonuses
    local plain = (f[8] or "") == "" or f[8] == "0"
    plain = plain and ((f[14] or "") == "" or f[14] == "0")
    f[9] = f[9] and ""
    return table.concat(f, ":"), plain
end

local function Ask(id)
    if not asked[id] or GetTime() - asked[id] > 5 then
        asked[id] = GetTime()
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    end
end

-- From the client: stats, or nil when it doesn't have the item yet.
local function FromClient(id, link)
    if C_Item.IsItemDataCachedByID and not Plain(C_Item.IsItemDataCachedByID(id)) then Ask(id) return nil end
    local T = C_TooltipInfo
    local tip = T and (link and T.GetHyperlink and T.GetHyperlink(link) or T.GetItemByID and T.GetItemByID(id))
    if not tip or not tip.lines or #tip.lines < 2 then Ask(id) return nil end
    local s, texts = {}, {}
    for i, line in ipairs(tip.lines) do
        for _, key in ipairs({ "leftText", "rightText" }) do
            local text = Plain(line[key])
            if i > 1 and type(text) == "string" and text ~= "" then
                local _, effect = X.ReadLine(text, s)
                if effect then texts[#texts + 1] = effect end
            end
        end
    end
    -- What the lines don't give, in case one of them couldn't be read
    local api = C_Item.GetItemStats and C_Item.GetItemStats(link or "item:" .. id)
    if type(api) == "table" then
        for stat, key in pairs(FROM_API) do
            local v = Plain(api[key])
            if not s[stat] and type(v) == "number" and v > 0 then s[stat] = v end
        end
    end
    X.AddEffects(s, texts)
    s.set = Plain((select(16, C_Item.GetItemInfo(id)))) or nil
    return s
end

function X.Stats(item)
    local id = X.ItemID(item)
    if not id then return nil end
    local link, plain = nil, true
    if type(item) == "string" then link, plain = Bare(item) end
    local key = plain and id or link
    if cache[key] then return cache[key] end
    -- Our list was read from the same tooltips, and saves asking the game for thousands of items.
    local it = plain and X.Item(id)
    local s = it and X.ItemStats(it) or FromClient(id, not plain and link or nil)
    cache[key] = s
    return s
end

---------------------------------------------------------------------------
-- Who can use what
---------------------------------------------------------------------------
-- By class, from the game's SkillRaceClassInfo table. Weapons by Enum.ItemWeaponSubclass.
local AXE, AXE2, BOW, GUN, MACE, MACE2, POLE, SWORD, SWORD2, STAFF, FIST, DAGGER, THROWN, CROSSBOW, WAND = 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18, 19
local function Set(...) local t = {}; for i = 1, select("#", ...) do t[select(i, ...)] = true end return t end
local WEAPONS = {
    WARRIOR = Set(AXE, AXE2, BOW, GUN, MACE, MACE2, POLE, SWORD, SWORD2, STAFF, FIST, DAGGER, THROWN, CROSSBOW),
    PALADIN = Set(AXE, AXE2, MACE, MACE2, POLE, SWORD, SWORD2),
    HUNTER = Set(AXE, AXE2, BOW, GUN, POLE, SWORD, SWORD2, STAFF, FIST, DAGGER, THROWN, CROSSBOW),
    ROGUE = Set(AXE, BOW, GUN, MACE, SWORD, FIST, DAGGER, THROWN, CROSSBOW),
    PRIEST = Set(MACE, STAFF, DAGGER, WAND), MAGE = Set(SWORD, STAFF, DAGGER, WAND), WARLOCK = Set(SWORD, STAFF, DAGGER, WAND),
    SHAMAN = Set(AXE, AXE2, MACE, MACE2, STAFF, FIST, DAGGER),
    DRUID = Set(MACE, MACE2, POLE, STAFF, FIST, DAGGER),
}
local HEAVIEST = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
local WEIGHT = { cloth = 1, leather = 2, mail = 3, plate = 4 }
local RELIC = { libram = "PALADIN", idol = "DRUID", totem = "SHAMAN" }
local SHIELDS = { WARRIOR = true, PALADIN = true, SHAMAN = true }
local DUAL = { ROGUE = 10, WARRIOR = 20, HUNTER = 20, SHAMAN = 40 }        -- shamans by a talent, so their specs say
local NEW = { [3] = 40, [4] = 40 }      -- plate, and mail for hunters and shamans, from level 40
X.WEAPONS = { AXE = AXE, AXE2 = AXE2, BOW = BOW, GUN = GUN, MACE = MACE, MACE2 = MACE2, POLE = POLE, SWORD = SWORD, SWORD2 = SWORD2,
    STAFF = STAFF, FIST = FIST, DAGGER = DAGGER, THROWN = THROWN, CROSSBOW = CROSSBOW, WAND = WAND }

local LOC = { INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11 }, INVTYPE_TRINKET = { 13 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16, "one" }, INVTYPE_2HWEAPON = { 16, "two" }, INVTYPE_WEAPONMAINHAND = { 16, "main" },
    INVTYPE_WEAPONOFFHAND = { 17, "off" }, INVTYPE_SHIELD = { 17, "shield" }, INVTYPE_HOLDABLE = { 17, "held" }, INVTYPE_RANGED = { 18 },
    INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 } }
local ARMOR = { "cloth", "leather", "mail", "plate", nil, nil, "libram", "idol", "totem" }

-- An item as X.Item gives it; one we don't list is made up from what the client knows.
local others = {}
function X.Describe(item)
    local id = X.ItemID(item)
    if not id then return nil end
    local it = X.Item(id) or others[id]
    if it then return it end
    local _, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(id)
    local at = LOC[loc]
    if not at then return nil end
    it = { id = id, slot = at[1], hand = at[2], type = class == 2 and sub or class == 4 and loc ~= "INVTYPE_CLOAK" and ARMOR[sub] or nil, other = true }
    local name, _, quality, level, need = C_Item.GetItemInfo(id)
    if not name then Ask(id) return it end
    it.name, it.quality, it.level, it.need = name, quality, level, need or 0
    it.about = it.need > 1 and it.need or math.max(1, math.min(60, (level or 1) - 5))
    others[id] = it
    return it
end

local function Class(spec)
    return spec and spec:match("^%u+") or select(2, UnitClass("player"))
end
local function Level(spec)
    local mine = select(2, UnitClass("player"))
    return Class(spec) == mine and Plain(UnitLevel("player")) or 60
end

function X.DualWields(spec, level)
    local class = Class(spec)
    local at = DUAL[class]
    if not at or (level or Level(spec)) < at then return false end
    if class == "SHAMAN" and spec ~= "SHAMAN.enhancement" then return false end
    -- Those who fight with a shield or two hands
    local s = spec and X.SpecInfo(spec)
    return not (s and (s.block or s.hand == "two"))
end

-- level: another than your own to judge by
function X.Usable(item, spec, level)
    local it = X.Describe(item)
    if not it then return false, "It isn't something to wear.", "type" end
    local class = Class(spec)
    level = level or Level(spec)
    if it.classes and not it.classes[class] then return false, "It's for another class.", "class" end
    local side = Plain((UnitFactionGroup("player")))
    if it.side and (side == "Alliance" or side == "Horde") and it.side ~= side then return false, "It's for the other faction.", "class" end
    local t = it.type
    if WEIGHT[t] then
        if WEIGHT[t] > HEAVIEST[class] then return false, "Your class can't wear " .. t .. ".", "type" end
        if WEIGHT[t] == HEAVIEST[class] and level < (NEW[WEIGHT[t]] or 0) then return false, "You can wear " .. t .. " from level 40.", "skill" end
    elseif RELIC[t] then
        if RELIC[t] ~= class then return false, "It's for another class.", "class" end
    elseif it.hand == "shield" then
        if not SHIELDS[class] then return false, "Your class can't use shields.", "type" end
    elseif type(t) == "number" and it.slot >= 16 and not WEAPONS[class][t] then
        return false, "Your class can't use this kind of weapon.", "type"
    end
    if it.hand == "off" and not X.DualWields(spec, level) then return false, "You can't fight with two weapons.", "skill" end
    if (it.need or 0) > level then return false, "It needs level " .. it.need .. ".", "level" end
    return true
end

function X.Slots(item, spec)
    local it = X.Describe(item)
    if not it then return nil end
    if it.slot == 11 then return { 11, 12 }, nil end
    if it.slot == 13 then return { 13, 14 }, nil end
    if it.hand == "one" and X.DualWields(spec) then return { 16, 17 }, "one" end
    return { it.slot }, it.hand
end

---------------------------------------------------------------------------
-- What you're wearing
---------------------------------------------------------------------------
local worn
function X.MyGear()
    if not worn then
        worn = {}
        for slot = 1, 18 do
            local link = slot ~= 4 and Plain(GetInventoryItemLink("player", slot))
            if link then worn[slot] = link end
        end
    end
    return worn
end
function X.ForgetWorn() worn = nil end
