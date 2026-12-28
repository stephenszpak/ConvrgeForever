-- Training & Talents: weapon skills, and the books that teach a warlock's demons (page skills).
--
--   R.Skills.Get(line)       a weapon skill you have: { line, name, rank, max, extra }, or nil
--   R.Skills.Rows(show)      "worn", "known" or "learn" (known, and what you could still learn)
--   R.Skills.Masters(line)   who teaches one on your side: { npc, name, map, x, y, side, cost, seen, yards }
--   R.Books.Missing(demon)   books it lacks, by its skill line; nil when we haven't seen what it knows
--   R.Books.Sellers(book)    who sells one on your side, the nearest first
--
-- Who can learn what is the game's own table. What each weapon master teaches and who sells
-- a book is only known from Classic, so it says that until you've seen it: db.masters[npcID] =
-- { name, map, x, y, side, teach = { [skill line] = cost } } is written when you talk to one.
-- What a demon knows is only readable while it's out: char.demons[its skill line] =
-- { [ability] = highest rank }. SkillData.lua holds the rest (tools/training_skills.py).

local _, CF = ...
local W, H, R, Plain = CF.W, CF.HUD, CF.Training, CF.Plain
local T = setmetatable({}, { __index = function(_, k) return CF.Map[k] end })     -- loaded after this, and the arrow replaces its Go
local M = CF.modules.training
local DATA = CF.SKILLDATA
local floor = math.floor
M.defaults.masters = {}
M.charDefaults.demons = {}

local S, K = {}, {}
R.Skills, R.Books = S, K
local DEFENSE, UNARMED, FERAL = 95, 162, 3014

local function Say(msg) CF.Print(msg, "Skills") end
local function Money(copper) return CF.Loot.Money(copper) end
local function Level() return Plain(UnitLevel("player")) or 1 end
local function SpellName(id) return id and C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id)) or nil end
local function HasBit(mask, bit) return floor(mask / 2 ^ bit) % 2 == 1 end

local function MySide()
    local faction = Plain(UnitFactionGroup("player"))
    return faction == "Alliance" and "A" or faction == "Horde" and "H" or nil
end

-- fn(cells) for each row of a list in SkillData.lua.
local function Each(text, fn)
    for row in text:gmatch("[^;]+") do fn({ strsplit("~", row) }) end
end

---------------------------------------------------------------------------
-- Places to go, shared by both lists
---------------------------------------------------------------------------
local function Friendly(e)
    local side = MySide()
    return e.side == "B" or not side or e.side == side
end

-- The nearest first, then those too far to say.
local function ByDistance(places)
    for _, e in ipairs(places) do e.yards = (T.Yards(e.map, e.x, e.y)) end
    table.sort(places, function(a, b)
        if (a.yards ~= nil) ~= (b.yards ~= nil) then return a.yards ~= nil end
        if a.yards and a.yards ~= b.yards then return a.yards < b.yards end
        return a.name < b.name
    end)
    return places
end

local function Where(e) return e.name .. ", " .. (T.MapName(e.map) or "somewhere else") end

local function Go(places)
    local e = places[1]
    if not e then return Say("nobody we know of on your side.") end
    if T.Go(e.map, e.x, e.y, e.name) == false then return Say("the game takes no waypoint there. It's " .. Where(e) .. ".") end
    Say("the way to " .. Where(e) .. ".")
end

local function AddPlaces(tt, places, line)
    for i = 1, math.min(#places, 6) do
        local e = places[i]
        tt:AddDoubleLine(Where(e), line(e), 1, 1, 1, 0.7, 0.7, 0.7)
    end
end
local function Distance(e) return e.yards and ("%d yards"):format(e.yards) or "" end

---------------------------------------------------------------------------
-- Weapon skills
---------------------------------------------------------------------------
-- Weapon kinds (Enum.ItemWeaponSubclass) and the skill each is fought with. Fist weapons use Unarmed.
local SKILL_OF = { [0] = 44, [1] = 172, [2] = 45, [3] = 46, [4] = 54, [5] = 160, [6] = 229, [7] = 43, [8] = 55, [10] = 136,
    [13] = UNARMED, [15] = 173, [16] = 176, [18] = 226, [19] = 228 }
local WEAPON = 2
local MAIN, OFF, RANGED = 16, 17, 18

local skills, order, masters        -- taken apart when first needed

local function Load()
    if skills then return end
    skills, order, masters = {}, {}, {}
    Each(DATA.SKILLS, function(c)
        local s = { line = tonumber(c[1]), spell = tonumber(c[2]), cost = tonumber(c[3]), level = tonumber(c[4]), english = c[5], rules = {} }
        skills[s.line], order[#order + 1] = s, s
    end)
    Each(DATA.RULES, function(c)
        for i = 1, #c do c[i] = tonumber(c[i]) end
        local rules = skills[c[1]].rules
        rules[#rules + 1] = c
    end)
    Each(DATA.MASTERS, function(c)
        local e = { npc = tonumber(c[1]), side = c[2], map = tonumber(c[3]), x = c[4] / 1000, y = c[5] / 1000, name = c[6], teach = {} }
        for line in c[7]:gmatch("%d+") do e.teach[tonumber(line)] = true end
        masters[#masters + 1] = e
    end)
end

function S.Get(line)
    local get = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
    local info = get and get(line)
    local rank, top = info and H.Number(info.rank), info and H.Number(info.maxRank)
    if not rank or not top or rank < 1 then return end
    return { line = line, name = Plain(info.name) or skills and skills[line] and skills[line].english or "?", rank = rank, max = top,
        extra = (H.Number(info.modifier) or 0) + (H.Number(info.tempPoints) or 0) }
end

-- Whether your class and race can ever use it, and from which level. nil: they can't.
function S.CanLearn(line)
    Load()
    local _, _, class = UnitClass("player")
    local _, _, race = UnitRace("player")
    class, race = Plain(class), Plain(race)
    if not class or not race then return end
    local bit = DATA.RACE_BIT[race] or race - 1
    for _, r in ipairs(skills[line].rules) do
        if HasBit(r[2], class - 1) and HasBit(bit < 32 and r[3] or r[4], bit % 32) then
            return math.max(r[6], skills[line].level or 0)
        end
    end
end

function S.Masters(line)
    Load()
    local out, byID = {}, {}
    for _, e in ipairs(masters) do
        if e.teach[line] then
            local p = { npc = e.npc, name = e.name, map = e.map, x = e.x, y = e.y, side = e.side, cost = skills[line].cost }
            byID[e.npc], out[#out + 1] = p, p
        end
    end
    for npc, e in pairs(M.db.masters) do
        if e.teach[line] then
            local p = byID[npc]
            if not p then
                p = { npc = npc, name = e.name, map = e.map, x = e.x, y = e.y, side = e.side }
                out[#out + 1] = p
            end
            p.cost, p.seen = e.teach[line], true
        end
    end
    for i = #out, 1, -1 do if not Friendly(out[i]) then table.remove(out, i) end end
    return ByDistance(out)
end

local function WornLines()
    local lines = {}
    for _, slot in ipairs({ MAIN, OFF, RANGED }) do
        local id = Plain(GetInventoryItemID("player", slot))
        local _, _, _, _, _, class, kind = C_Item.GetItemInfoInstant(id or 0)
        if id and class == WEAPON and SKILL_OF[kind] then lines[SKILL_OF[kind]] = true
        elseif slot == MAIN and not id then lines[UNARMED] = true end
    end
    lines[FERAL] = true     -- only druids have it
    return lines
end

function S.Rows(show)
    Load()
    local out, worn = {}, show == "worn" and WornLines()
    for _, s in ipairs(order) do
        local got = S.Get(s.line)
        if got then
            -- One that has no ranks (Fist Weapons) is only something you can or can't do.
            if got.max > 1 and (not worn or worn[s.line] or s.line == DEFENSE) then out[#out + 1] = got end
        elseif show == "learn" and s.cost then
            local level = S.CanLearn(s.line)
            if level then out[#out + 1] = { line = s.line, name = SpellName(s.spell) or s.english, learn = true, level = level } end
        end
    end
    table.sort(out, function(a, b)
        if (a.learn or false) ~= (b.learn or false) then return not a.learn end
        if (a.line == DEFENSE) ~= (b.line == DEFENSE) then return a.line == DEFENSE end
        return a.name < b.name
    end)
    return out
end

-- Green at the highest it can be now, then yellow, orange and red the further it's behind.
local function Color(rank, max)
    local short = max > 0 and (max - rank) / max or 0
    if short <= 0 then return { 0.25, 0.7, 0.3 } elseif short <= 0.05 then return { 0.75, 0.68, 0.2 } elseif short <= 0.2 then return { 0.8, 0.45, 0.15 } end
    return { 0.75, 0.22, 0.2 }
end
local LEARN = { 0.3, 0.3, 0.3 }

local function RankText(s)
    return ("%d%s/%d"):format(s.rank, s.extra ~= 0 and ("%+d"):format(s.extra) or "", s.max)
end

-- What a weapon master offers, and where they stand.
local function ReadMaster()
    if not (GetNumTrainerServices and GetTrainerServiceInfo and GetTrainerServiceCost) then return end
    local guid = Plain(UnitGUID("npc"))
    local npc = guid and tonumber((select(6, strsplit("-", guid))))
    if not npc then return end
    Load()
    local names = {}
    for _, s in ipairs(order) do
        local name = s.cost and SpellName(s.spell)
        if name then names[strtrim(name):lower()] = s.line end
    end
    local teach
    for i = 1, Plain(GetNumTrainerServices()) or 0 do
        local name = Plain((GetTrainerServiceInfo(i)))
        local line = name and names[strtrim(name):lower()]
        if line then
            teach = teach or {}
            teach[line] = H.Number((GetTrainerServiceCost(i))) or 0
        end
    end
    if not teach then return end
    local e = M.db.masters[npc]
    if not e then
        local map, x, y = T.Where()
        local name = Plain((UnitName("npc")))
        if not (map and x and name) then return end
        e = { name = name, map = map, x = x, y = y, side = MySide() or "B", teach = {} }
        M.db.masters[npc] = e
    end
    for line, cost in pairs(teach) do e.teach[line] = cost end      -- the list may be filtered: only ever add
end

---------------------------------------------------------------------------
-- The list of weapon skills
---------------------------------------------------------------------------
local skillWindow
local function SkillRows()
    local rows = {}
    for _, s in ipairs(S.Rows("learn")) do
        if s.learn then
            local places = S.Masters(s.line)
            local first = places[1]
            local soon = s.level > Level()
            rows[#rows + 1] = {
                cols = { s.name, soon and "Level " .. s.level or "Not learned", first and Where(first) or "Nobody known" },
                r = 0.65, g = 0.65, b = 0.65,
                tip = function(tt)
                    tt:SetText(s.name, 1, 1, 1)
                    if #places == 0 then return tt:AddLine("We don't know who teaches it on your side.", 0.7, 0.7, 0.7, true) end
                    local old
                    AddPlaces(tt, places, function(e)
                        old = old or not e.seen
                        return strtrim((e.cost and Money(e.cost) or "") .. "  " .. Distance(e))
                    end)
                    if old then tt:AddLine("As it was in Classic, until you've talked to them.", 0.6, 0.6, 0.6, true) end
                    tt:AddLine("Click for the way to the first one.", 0.6, 0.6, 0.6)
                end,
                onClick = function() Go(places) end,
            }
        else
            local c = Color(s.rank, s.max)
            local function Hex(v) return floor(math.min(1, v * 1.25) * 255) end     -- lighter than on a bar, to be read
            rows[#rows + 1] = { cols = { s.name, W.C(("%02x%02x%02x"):format(Hex(c[1]), Hex(c[2]), Hex(c[3])), RankText(s)), "" } }
        end
    end
    return rows
end

local function OpenSkills()
    skillWindow = CF.modules.gear.RowWindow("WeaponSkills", {
        title = "Weapon skills",
        columns = { { 120 }, { 80 }, { 160 } },
        rows = SkillRows,
        empty = "The game doesn't show your skills right now.",
        hint = "Grey ones are weapons your class and race can still learn. Hover for who teaches them and what it costs, click for the way there.",
        buttons = {},
    })
    skillWindow:Open()
end

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
local stack

local function Fill(s, list)
    local n = math.min(#list, s.f:Opt("max"))
    for i = 1, n do
        local e, r = list[i], s:Row(i)
        r.label:SetText(e.name)
        r.value:SetText(e.learn and (e.level > Level() and "level " .. e.level or "not learned") or RankText(e))
        r:Style({ color = e.learn and LEARN or Color(e.rank, e.max) })
        r:Set(e.learn and 0 or e.max > 0 and e.rank / e.max or 0)
    end
    s:Fit(n)
end

-- Without what the options leave out
local function Pick(f, list)
    for i = #list, 1, -1 do
        local e = list[i]
        if e.line == DEFENSE and not f:Opt("defense") or f:Opt("hideFull") and not e.learn and e.rank >= e.max then table.remove(list, i) end
    end
    return list
end

local function DrawSkills(s)
    if not H.Where(s.f) then return s:Fit(0) end
    Fill(s, Pick(s.f, S.Rows(s.f:Opt("show"))))
end

local function SampleSkills(s)
    local list = { { name = "Defense", rank = 300, max = 300, extra = 0, line = DEFENSE }, { name = "Swords", rank = 291, max = 300, extra = 0 },
        { name = "Bows", rank = 212, max = 300, extra = 0 } }
    if s.f:Opt("show") ~= "worn" then list[4] = { name = "Daggers", rank = 300, max = 300, extra = 0 } end
    if s.f:Opt("show") == "learn" then list[5] = { name = "Polearms", learn = true, level = 1, rank = 0, max = 0, extra = 0 } end
    Fill(s, Pick(s.f, list))
end

local function Soon(f)
    if f.waiting then return end
    f.waiting = true
    f:After(0.3, function()
        f.waiting = nil
        stack:Update()
        if skillWindow and skillWindow:IsShown() then skillWindow:Refresh() end
    end)
end

CF:NewFeature("training", {
    key = "weaponSkills", page = "skills", group = "Weapons",
    label = "Weapon skills on screen",
    tip = "A small panel with your weapon skills and defense, out of the highest they can be at your level. Move it with /cf move. The list also has what you could still learn, who teaches it and what it costs.",
    options = H.StackOptions({
        { key = "show", label = "Show", kind = "choice", default = "worn",
            choices = { { "worn", "Weapons you wear" }, { "known", "All you know" }, { "learn", "Also what you could learn" } } },
        { key = "defense", label = "Defense", default = true },
        { key = "hideFull", label = "Leave out those at their highest", default = false },
        { kind = "button", label = "Open the list", width = 140, click = OpenSkills, tip = "Also /cf weapons" },
    }, { max = 8, width = 170 }),
    events = {
        SKILL_LINES_CHANGED = Soon, PLAYER_EQUIPMENT_CHANGED = Soon, PLAYER_LEVEL_UP = Soon, PLAYER_ENTERING_WORLD = Soon, ZONE_CHANGED_NEW_AREA = Soon,
        TRAINER_SHOW = function(f) ReadMaster(); Soon(f) end,
        TRAINER_UPDATE = function(f) ReadMaster(); Soon(f) end,
    },
    Enable = function(f)
        f.waiting = nil
        if not stack then
            stack = H.Stack(f, "training.skills", {
                label = "Weapon skills", default = { "LEFT", "LEFT", 40, -160 }, draw = DrawSkills,
                sample = SampleSkills,
            })
        end
        stack:Style()
    end,
    Changed = function() stack:Style() end,
    Sample = function(f, stage) return H.Stack(f, nil, { sample = SampleSkills }, stage) end,
    Disable = function() if stack then stack:Update() end end,
})
R.Command("weapons", OpenSkills, "/cf weapons (weapon skills, and who teaches them)")

---------------------------------------------------------------------------
-- Books for a warlock's demons
---------------------------------------------------------------------------
local DEMONS = { { 188, "Imp" }, { 204, "Voidwalker" }, { 205, "Succubus or Incubus" }, { 189, "Felhunter" } }
local books, bySpell, byName, sellers

local function LoadBooks()
    if books then return end
    books, bySpell, sellers = {}, {}, {}
    Each(DATA.BOOKS, function(c)
        local b = { item = tonumber(c[1]), spell = tonumber(c[2]), demon = tonumber(c[3]), level = tonumber(c[4]), price = tonumber(c[5]),
            sold = tonumber(c[6]), ability = c[7], rank = tonumber(c[8]) }
        books[#books + 1], bySpell[b.spell] = b, b
    end)
    Each(DATA.SELLERS, function(c)
        sellers[#sellers + 1] = { npc = tonumber(c[1]), side = c[2], map = tonumber(c[3]), x = c[4] / 1000, y = c[5] / 1000, name = c[6] }
    end)
end

-- The book a spell of the demon's comes from, by its name and rank when the game gives no ID.
local function BookOf(info)
    local id = Plain(info.spellID)
    if id and (bySpell[id] or DATA.STARTS[id]) then return bySpell[id], DATA.STARTS[id] end
    if not byName then
        byName = {}
        for _, b in ipairs(books) do
            local name = SpellName(b.spell)
            if name then byName[name .. (b.rank or "")] = b end
        end
        if not next(byName) then byName = nil return end
    end
    local name, sub = Plain(info.name), Plain(info.subName)
    return name and byName[name .. ((sub or ""):match("%d+") or "")] or nil
end

-- What the demon that's out knows. Returns its skill line.
local function ReadDemon()
    local C, bank = C_SpellBook, Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
    if InCombatLockdown() or not (C and bank and C.HasPetSpells and C.GetSpellBookItemInfo) then return end
    LoadBooks()
    local demon, known = nil, {}
    for i = 1, H.Number((C.HasPetSpells())) or 0 do
        local info = C.GetSpellBookItemInfo(i, bank)
        if info then
            local b, starts = BookOf(info)
            demon = demon or starts or b and b.demon
            if b then known[b.ability] = math.max(known[b.ability] or 0, b.rank or 1) end
        end
    end
    if not demon then return end        -- no demon, or one that no book is for
    M.char.demons[demon] = known
    return demon
end

function K.Missing(demon)
    LoadBooks()
    local known = M.char.demons[demon]
    if not known then return end
    local out = {}
    for _, b in ipairs(books) do
        if b.demon == demon and (b.rank or 1) > (known[b.ability] or 0) then out[#out + 1] = b end
    end
    table.sort(out, function(a, b)
        if a.level ~= b.level then return a.level < b.level end
        return a.item < b.item
    end)
    return out
end

function K.Sellers(book)
    LoadBooks()
    local out = {}
    for i, e in ipairs(sellers) do
        if HasBit(book.sold, i - 1) and Friendly(e) then out[#out + 1] = e end
    end
    return ByDistance(out)
end

local function BookName(b) return (SpellName(b.spell) or b.ability) .. (b.rank and " " .. b.rank or "") end

local bookWindow
local function BookRows(win)
    local rows, level = {}, Level()
    for _, d in ipairs(DEMONS) do
        local missing = K.Missing(d[1])
        if not missing then
            rows[#rows + 1] = { cols = { d[2], "", "", "Not known" }, r = 0.65, g = 0.65, b = 0.65, tip = function(tt)
                tt:SetText(d[2], 1, 1, 1)
                tt:AddLine("We haven't seen what this demon knows. Summon it once while this is on.", 0.7, 0.7, 0.7, true)
            end }
        end
        for _, b in ipairs(missing or {}) do
            local later = b.level > level
            if not later or win.later then
                rows[#rows + 1] = {
                    cols = { BookName(b), d[2], tostring(b.level), Money(b.price) },
                    r = later and 0.55, g = later and 0.55, b = later and 0.55,
                    tip = function(tt)
                        tt:SetItemByID(b.item)
                        tt:AddLine(" ")
                        local places = K.Sellers(b)
                        if #places == 0 then tt:AddLine("We don't know who sells it on your side.", 0.7, 0.7, 0.7, true) return end
                        tt:AddLine("Sold by (as in Classic)", 0.6, 0.6, 0.6)
                        AddPlaces(tt, places, Distance)
                    end,
                    onClick = function() Go(K.Sellers(b)) end,
                }
            end
        end
    end
    return rows
end

local function OpenBooks()
    ReadDemon()
    bookWindow = CF.modules.gear.RowWindow("DemonBooks", {
        title = "Books your demons lack",
        columns = { { 130 }, { 80 }, { 34, "RIGHT" }, { 90, "RIGHT" } },
        rows = BookRows,
        empty = "Your demons know everything they can at your level.",
        hint = "Every rank above the one a demon knows, with the level it needs and its price. We know what a demon has learned from the last time it was out. Click for the way to the nearest seller.",
        buttons = { { "Show or hide later ones", 170, function(win) win.later = not win.later end } },
    })
    bookWindow:Open()
end

-- After a level: what can be bought since.
local function TellBooks(level)
    local names, price = {}, 0
    for _, d in ipairs(DEMONS) do
        for _, b in ipairs(K.Missing(d[1]) or {}) do
            if b.level == level then
                names[#names + 1] = BookName(b)
                price = price + b.price
            end
        end
    end
    if #names > 0 then Say(("new books for your demons: %s. Together %s, /cf demonbooks shows where."):format(table.concat(names, ", "), Money(price))) end
end

if select(2, UnitClass("player")) == "WARLOCK" then
    local function Read(f)
        if f.waiting then return end
        f.waiting = true
        f:After(1, function()       -- a new demon's spells come in a little after it
            f.waiting = nil
            CF.AfterCombat("training.demons", function()
                if f.active and ReadDemon() and bookWindow and bookWindow:IsShown() then bookWindow:Refresh() end
            end)
        end)
    end
    CF:NewFeature("training", {
        key = "demonBooks", page = "skills", group = "Demons",
        label = "Books for your demons",
        tip = "Keeps track of what each of your demons has learned, and lists the grimoires it still lacks: the level each needs, its price and who sells it. Summon each demon once so we can see what it knows.",
        options = {
            { key = "tell", label = "Tell me after a level about new books", default = true },
            { kind = "button", label = "Open the list", width = 140, click = OpenBooks, tip = "Also /cf demonbooks" },
        },
        events = {
            UNIT_PET = function(f, unit) if Plain(unit) == "player" then Read(f) end end,
            SPELLS_CHANGED = Read,
            PLAYER_LEVEL_UP = function(f, level)
                level = H.Number(level)
                if level and f:Opt("tell") then f:After(4, function() TellBooks(level) end) end
            end,
        },
        Enable = function(f) f.waiting = nil; Read(f) end,
        Disable = function() if bookWindow then bookWindow:Hide() end end,
    })
    R.Command("demonbooks", OpenBooks, "/cf demonbooks (books your demons lack)")
end
