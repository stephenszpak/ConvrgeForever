-- Bars & macros: ready-made macros, a macro builder, your own collection, and sharing (page library).
-- One window with a list on the left and one macro on the right: its name, full text, what's wrong
-- with it, and the buttons that save it. The macros themselves are in LibraryData.lua.
--
--   L.Make(entry)          a library macro for this character: { name, body, tip, icon, missing, short }
--   L.Build(spec)          text for what's picked in the builder, and the lines left out to make it fit
--   L.Problems(spec)       what doesn't make sense in those picks, in words
--   L.Check(body)          { { kind = "bad"|"warn"|"note", text }, ... } for any macro text
--   L.Save(m, char, sure)  to the game's macros. Returns true and words, nil and words, or "ask" and
--                          the text of the macro it would replace; pass that back as sure
--   L.Collect(m)           into db.myMacros = { { name, icon, body }, ... }, which every character sees
--   L.Export(list), L.Import(text)
--
-- A macro saved from here is the player's own from then on: we don't list it as one of ours (see
-- Bars.lua), so nothing of ours ever changes it without asking. The one it replaces goes into the
-- collection first. Macros from other people only go anywhere by a click, one at a time, with the
-- whole text on screen.

local _, CF = ...
local W, Plain = CF.W, CF.Plain
local B, D = CF.Bars, CF.MacroLibrary
local M = CF.modules.bars
local L = { inbox = {} }        -- inbox: shared with you and not kept yet
B.Library = L

local QUESTION = 134400         -- with this icon the game shows the spell's or item's own
local TAG, TOPIC = "CFM", "macro"
local MAX_SHARED, MAX_BODY = 40, 255

local library, builder, share   -- the features
local win                       -- the window, once it's been open
local cur                       -- the macro on the right: { name, icon, body, tip, kept = entry, inbox = entry, extra }

local function Clean(name) return strtrim((tostring(name or ""):gsub("[%c|]", ""))) end
local function Body(text) return strtrim((tostring(text or ""):gsub("\r\n?", "\n"))) end
local function IconOf(body, icon) return body:find("^%s*#show") and QUESTION or tonumber(icon) or QUESTION end

---------------------------------------------------------------------------
-- What you know
---------------------------------------------------------------------------
local book = {}     -- lowercase name -> { name, icon, pet }

local function ReadBook()
    book = {}
    for _, s in ipairs(B.Spells()) do
        if not s.passive then book[s.name:lower()] = { name = s.name, icon = s.icon } end
    end
    local S, bank = C_SpellBook, Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
    local n = S and bank and S.HasPetSpells and S.GetSpellBookItemName and Plain(S.HasPetSpells()) or 0
    for i = 1, tonumber(n) or 0 do
        local name = Plain((S.GetSpellBookItemName(i, bank)))
        if name and not book[name:lower()] then
            book[name:lower()] = { name = name, icon = S.GetSpellBookItemTexture and S.GetSpellBookItemTexture(i, bank), pet = true }
        end
    end
end

local function SpellName(id) return C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id)) or nil end
local function SpellIcon(id) return C_Spell and C_Spell.GetSpellTexture and Plain((C_Spell.GetSpellTexture(id))) or nil end

-- { index, name, base } for each form or stance on your bar
local function Forms()
    local out = {}
    for i = 1, GetNumShapeshiftForms and GetShapeshiftFormInfo and Plain(GetNumShapeshiftForms()) or 0 do
        local id = Plain((select(4, GetShapeshiftFormInfo(i))))
        local name = id and SpellName(id)
        if name then out[#out + 1] = { index = i, name = name, base = name:lower() } end
    end
    return out
end

local function Mount()
    local J = C_MountJournal
    if not (J and J.GetMountIDs and J.GetMountInfoByID) then return nil end
    local first
    for _, id in ipairs(J.GetMountIDs() or {}) do
        local name, _, icon, _, usable, _, favorite, _, _, hidden, collected = J.GetMountInfoByID(id)
        if name and collected and not hidden then
            if favorite then return name, icon end
            if usable and not first then first = { name, icon } end
        end
    end
    if first then return first[1], first[2] end
end

---------------------------------------------------------------------------
-- The library
---------------------------------------------------------------------------
-- The level still to reach for a spell, 0 when it only has to be learned
local function LevelFor(id)
    local level = D.SPELLS[id] or 0
    return level > (Plain(UnitLevel("player")) or 0) and level or 0
end

function L.Make(entry)
    local out = { key = entry[1], who = entry[2], name = entry[3], tip = entry[5] }
    local forms, level = {}, 0
    for _, f in ipairs(Forms()) do forms[f.base] = f.index end

    local function Spell(kind, ids)
        local list, id = {}, nil
        for n in ids:gmatch("%d+") do list[#list + 1] = tonumber(n) end
        for _, n in ipairs(list) do
            local name = SpellName(n)
            if name and book[name:lower()] and (kind ~= "form" or forms[name:lower()]) then id = n end
        end
        if not id then
            id = list[1]
            level = math.max(level, LevelFor(id))
            out.missing = level > 0 and "level " .. level or kind == "pet" and "needs the pet" or out.missing or "not learned"
        end
        local name = SpellName(id) or "?"
        if kind == "form" then return tostring(forms[name:lower()] or 1) end
        out.icon = SpellIcon(id) or out.icon        -- the last spell is the one it's about
        return name
    end

    local lines = {}
    for line in entry[4]:gmatch("[^\n]+") do
        local optional = line:sub(1, 1) == "?"
        if optional then line = line:sub(2) end
        for name, set in pairs(D.SETS) do line = line:gsub("{" .. name .. "}", function() return set end) end
        line = line:gsub("{form:([%d|]+)}", function(ids) return Spell("form", ids) end)
        line = line:gsub("{pet:([%d|]+)}", function(ids) return Spell("pet", ids) end)
        line = line:gsub("{([%d|]+)}", function(ids) return Spell("spell", ids) end)
        line = line:gsub("{mount}", function()
            local name, icon = Mount()
            if not name then out.missing = "no mount found" end
            out.icon = icon
            return name or "?"
        end)
        lines[#lines + 1] = { line, optional }
    end
    if not entry[4]:find("^#") then table.insert(lines, 1, { "#showtooltip" }) end

    local function Join()
        local t = {}
        for i, l in ipairs(lines) do t[i] = l[1] end
        return table.concat(t, "\n")
    end
    out.body = Join()
    for i = #lines, 1, -1 do
        if #out.body <= MAX_BODY then break end
        if lines[i][2] then
            out.short = out.short or {}
            table.insert(out.short, lines[i][1])
            table.remove(lines, i)
            out.body = Join()
        end
    end
    return out
end

---------------------------------------------------------------------------
-- The builder
---------------------------------------------------------------------------
local WHO = {
    { "", "nobody else" }, { "target", "your target" }, { "mouseover", "whoever is under your mouse" }, { "focus", "your focus" },
    { "me", "yourself" }, { "pet", "your pet" }, { "targettarget", "your target's target" }, { "cursor", "the ground at your mouse" },
}
local SIDE = { { "", "Anyone" }, { "enemy", "Enemies" }, { "friend", "Friends" }, { "dead", "Dead friends" } }
local COMBAT = { { "", "Always" }, { "combat", "In combat" }, { "nocombat", "Out of it" } }
local KEYS = { { "", "Doesn't matter" }, { "nomod", "None" }, { "mod:shift", "Shift" }, { "mod:ctrl", "Ctrl" }, { "mod:alt", "Alt" } }
local TESTS = { enemy = "harm,nodead", friend = "help,nodead", dead = "help,dead" }

local function Word(list, v) for _, o in ipairs(list) do if o[1] == v then return o[2] end end end

function L.NewSpec() return { who = { "target", "", "" }, side = "", combat = "", key = "", form = "", tooltip = true } end

local function Who(spec)
    local out = {}
    for i = 1, 3 do if (spec.who[i] or "") ~= "" then out[#out + 1] = spec.who[i] end end
    if #out == 0 then out[1] = "target" end
    return out
end

local function Bracket(...)
    local t = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v and v ~= "" then t[#t + 1] = v end
    end
    return table.concat(t, ",")
end

-- When it gets too long these are left out, in this order.
local DROP = { { "tooltip", "the tooltip line" }, { "bottom", "the bottom trinket" }, { "top", "the top trinket" }, { "attack", "starting your attack" } }

function L.Build(spec)
    if not spec.what then return "", {} end
    local when = Bracket(spec.combat, spec.key, spec.form)
    local whos, conds, plain = Who(spec), {}, true
    for i, who in ipairs(whos) do
        local unit = who == "me" and "@player" or who ~= "target" and "@" .. who or ""
        local test = who ~= "me" and who ~= "cursor" and (TESTS[spec.side] or unit ~= "" and "exists") or ""
        if who == "target" and test == "" and i < #whos then test = "exists" end
        local c = Bracket(unit, test, when)
        if c ~= "" then plain = false end
        conds[i] = "[" .. c .. "]"
    end
    local function With(cmd, extra, arg)
        local c = Bracket(extra, when)
        return cmd .. (c ~= "" and " [" .. c .. "]" or "") .. (arg and " " .. arg or "")
    end

    local function Text(without)
        local t = {}
        if spec.tooltip and not without.tooltip then t[#t + 1] = "#showtooltip" end
        if spec.stop then t[#t + 1] = With("/stopcasting") end
        if spec.leave then t[#t + 1] = With("/cancelform") end
        if spec.attack and not without.attack then t[#t + 1] = With("/startattack", "harm,nodead") end
        if spec.top and not without.top then t[#t + 1] = With("/use", nil, "13") end
        if spec.bottom and not without.bottom then t[#t + 1] = With("/use", nil, "14") end
        t[#t + 1] = (spec.item and "/use " or "/cast ") .. (plain and "" or table.concat(conds) .. " ") .. (spec.item and "item:" .. spec.item or spec.what)
        return table.concat(t, "\n")
    end
    local without, dropped = {}, {}
    local body = Text(without)
    for _, d in ipairs(DROP) do
        if #body <= MAX_BODY then break end
        if spec[d[1]] then
            without[d[1]] = true
            dropped[#dropped + 1] = d[2]
            body = Text(without)
        end
    end
    return body, dropped
end

function L.Problems(spec)
    local out, whos, seen = {}, Who(spec), {}
    if not spec.what then return { "Pick a spell or an item first." } end
    for i, who in ipairs(whos) do
        if seen[who] then out[#out + 1] = ("%s is there twice."):format((Word(WHO, who):gsub("^%l", string.upper))) end
        seen[who] = true
        if (who == "me" or who == "cursor") and i < #whos then
            out[#out + 1] = ("%s always works, so whoever comes after that is never reached."):format((Word(WHO, who):gsub("^%l", string.upper)))
        end
    end
    if seen.me and spec.side == "enemy" then out[#out + 1] = "You aren't your own enemy: with \"yourself\" in the list it would still be used on you." end
    if seen.me and spec.side == "dead" then out[#out + 1] = "\"Yourself\" doesn't go with dead friends." end
    if seen.cursor and spec.side ~= "" then out[#out + 1] = "The ground is nobody's friend or enemy, so that choice does nothing there." end
    if spec.leave and spec.form:find("^form:") then
        out[#out + 1] = "It leaves your form and also needs one. The first press takes you out, and after that it does nothing."
    end
    return out
end

function L.Describe(spec)
    if not spec.what then return "Pick a spell or an item, and the text is written as you go." end
    local t, whos = {}, Who(spec)
    for i, who in ipairs(whos) do t[i] = Word(WHO, who) end
    local s = (spec.item and "Uses %s on %s" or "Casts %s on %s"):format(spec.what, table.concat(t, ", else "))
    if spec.side ~= "" then s = s .. (" (%s only)"):format(Word(SIDE, spec.side):lower()) end
    if spec.combat ~= "" then s = s .. (spec.combat == "combat" and ", in combat" or ", out of combat") end
    if spec.key ~= "" then s = s .. (spec.key == "nomod" and ", with no key held" or ", with " .. Word(KEYS, spec.key) .. " held") end
    if spec.formName and spec.form ~= "" then s = s .. ", " .. spec.formName end
    return s .. "."
end

---------------------------------------------------------------------------
-- Checking a text
---------------------------------------------------------------------------
local function Set(words)
    local t = {}
    for w in words:gmatch("%S+") do t[w] = true end
    return t
end

-- The game's words for a command: English always works, the client's own language too.
local function Command(key, english)
    local t = Set(english)
    for i = 1, 12 do
        local w = _G["SLASH_" .. key .. i]
        if type(w) == "string" then t[w:lower()] = true end
    end
    return t
end

local MACRO = {
    CAST = "/cast /spell", USE = "/use", CASTSEQUENCE = "/castsequence", CASTRANDOM = "/castrandom", USERANDOM = "/userandom", USE_TOY = "/usetoy",
    STOPCASTING = "/stopcasting", STOPATTACK = "/stopattack", STARTATTACK = "/startattack", STOPSPELLTARGET = "/stopspelltarget",
    STOPMACRO = "/stopmacro", CANCELAURA = "/cancelaura", CANCELFORM = "/cancelform", CANCELQUEUEDSPELL = "/cancelqueuedspell /cqs",
    DISMOUNT = "/dismount", LEAVEVEHICLE = "/leavevehicle", EQUIP = "/equip /eq", EQUIP_TO_SLOT = "/equipslot", EQUIP_SET = "/equipset",
    CHANGEACTIONBAR = "/changeactionbar", SWAPACTIONBAR = "/swapactionbar", TARGET = "/target /tar", TARGET_EXACT = "/targetexact",
    TARGET_NEAREST_ENEMY = "/targetenemy", TARGET_NEAREST_ENEMY_PLAYER = "/targetenemyplayer", TARGET_NEAREST_FRIEND = "/targetfriend",
    TARGET_NEAREST_FRIEND_PLAYER = "/targetfriendplayer", TARGET_NEAREST_PARTY = "/targetparty", TARGET_NEAREST_RAID = "/targetraid",
    CLEARTARGET = "/cleartarget", TARGET_LAST_TARGET = "/targetlasttarget", TARGET_LAST_ENEMY = "/targetlastenemy", TARGET_LAST_FRIEND = "/targetlastfriend",
    ASSIST = "/assist /a", FOCUS = "/focus", CLEARFOCUS = "/clearfocus", PET_ATTACK = "/petattack", PET_FOLLOW = "/petfollow", PET_STAY = "/petstay",
    PET_MOVE_TO = "/petmoveto", PET_PASSIVE = "/petpassive", PET_DEFENSIVE = "/petdefensive", PET_AGGRESSIVE = "/petaggressive", PET_ASSIST = "/petassist",
    PET_AUTOCASTON = "/petautocaston", PET_AUTOCASTOFF = "/petautocastoff", PET_AUTOCASTTOGGLE = "/petautocasttoggle", PET_DISMISS = "/petdismiss",
    TARGET_MARKER = "/tm /targetmarker", WORLD_MARKER = "/wm /worldmarker", CLEAR_WORLD_MARKER = "/cwm /clearworldmarker", FOLLOW = "/follow /f",
    RANDOMFAVORITEPET = "/randomfavoritepet /rfp", RANDOMPET = "/randompet",
}
local CASTS = { CAST = true, USE = true, CASTSEQUENCE = true }
local NO_CONDITIONS = { FOLLOW = true, RANDOMPET = true }
local CONDITIONS = Set("exists help harm dead party raid group combat mod modifier stance form stealth mounted swimming indoors outdoors "
    .. "flyable flying advflyable channeling channelling equipped worn pet btn button bar actionbar spec talent known pvpcombat vehicleui "
    .. "unithasvehicleui canexitvehicle petbattle possessbar overridebar extrabar shapeshift bonusbar resting pvptalent")
local CODE_WARNING = "runs code. It can do anything an addon can, so only keep it if you know what it does and who wrote it."
local RISKY = {
    SCRIPT = { "/script /run", CODE_WARNING }, DUMP = { "/dump", CODE_WARNING },
    CONSOLE = { "/console", "changes one of the game's own settings, and it stays changed." },
}
local SOCIAL = {
    GUILD_LEAVE = "/gquit /guildquit", GUILD_DISBAND = "/gdisband /guilddisband", GUILD_UNINVITE = "/gremove /guildremove", GUILD_LEADER = "/gleader /guildleader",
    GUILD_PROMOTE = "/gpromote /guildpromote", GUILD_DEMOTE = "/gdemote /guilddemote", GUILD_INVITE = "/ginvite /guildinvite", GUILD_MOTD = "/gmotd /guildmotd",
    UNINVITE = "/uninvite /kick /u", PROMOTE = "/promote /pr", INVITE = "/invite /inv", LOGOUT = "/logout /camp", QUIT = "/quit /exit", TRADE = "/trade",
    LEAVE = "/leave", JOIN = "/join", RELOAD = "/reload", ENABLE_ADDONS = "/enableaddons", DISABLE_ADDONS = "/disableaddons", IGNORE = "/ignore",
    FRIENDS = "/friend", REMOVEFRIEND = "/removefriend", ABANDON = "/abandon", DUEL = "/duel", MAKGORA = "/makgora",
}
local CHAT = { SAY = "/say /s", YELL = "/yell /y /sh", PARTY = "/party /p", RAID = "/raid /ra", RAID_WARNING = "/rw", GUILD = "/guild /g", OFFICER = "/officer /o",
    WHISPER = "/whisper /w /tell /t", REPLY = "/reply /r", EMOTE = "/emote /e /em /me", INSTANCE_CHAT = "/instance /i", BATTLEGROUND = "/bg" }
local BUTTONS = { "^ActionButton%d+$", "^MultiBar%a*Button%d+$", "^StanceButton%d+$", "^PetActionButton%d+$", "^Convrge%w+$" }

local commands
local function Commands()
    if commands then return commands end
    commands = {}
    local function Fill(list, make)
        for key, v in pairs(list) do
            for w in pairs(Command(key, type(v) == "table" and v[1] or v)) do commands[w] = make(key, v) end
        end
    end
    Fill(CHAT, function() return { chat = true } end)
    Fill(SOCIAL, function() return { social = true } end)
    Fill(MACRO, function(key) return { key = key } end)
    Fill(RISKY, function(_, v) return { risk = v[2] } end)
    Fill({ CLICK = "/click" }, function() return { click = true } end)
    return commands
end

local function HasItem(name) return C_Item and C_Item.GetItemCount and (Plain((C_Item.GetItemCount(name))) or 0) > 0 end

local function CheckConditions(line, Say)
    local rest = line:gsub("%b[]", "")
    if rest:find("[%[%]]") then Say("bad", "a [ or a ] is missing.") return false end
    for block in line:gmatch("%[(.-)%]") do
        for c in (block .. ","):gmatch("([^,]*),") do
            c = strtrim(c):lower()
            local word = c:match("^[^:/]+") or ""
            if c ~= "" and not c:find("^@") and not c:find("^target%s*=") and not CONDITIONS[word] and not CONDITIONS[word:match("^no(.+)$") or ""] then
                Say("bad", ("\"%s\" isn't a condition the game knows, so that part never works."):format(c))
            end
        end
    end
    return true
end

local function CheckSpells(key, line, Say)
    for part in (line:gsub("%[.-%]", "") .. ";"):gmatch("([^;]*);") do
        if key == "CASTSEQUENCE" then part = part:gsub("^%s*reset=%S+", "") end
        for name in (key == "CASTSEQUENCE" and part .. "," or part .. "\0"):gmatch(key == "CASTSEQUENCE" and "([^,]*)," or "([^%z]*)%z") do
            name = strtrim(name):gsub("^!", "")
            local base = strtrim((name:gsub("%b()%s*$", "")))
            if name ~= "" and not name:find("^%d+%s*%d*$") and not name:find("^item:%d+") and not book[name:lower()] and not book[base:lower()]
                and not HasItem(name) and name ~= Mount() then
                Say("note", ("this character has no spell or item called %s right now."):format(name))
            end
        end
    end
end

function L.Check(body)
    local out, n = {}, 0
    body = Body(body)
    if body == "" then return out end
    if #body > MAX_BODY then
        out[1] = { kind = "bad", text = ("It's %d letters too long. The game takes %d."):format(#body - MAX_BODY, MAX_BODY) }
    end
    for line in (body .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        line = strtrim(line)
        local at = n
        local function Say(kind, text) out[#out + 1] = { kind = kind, text = ("Line %d: %s"):format(at, text), line = at } end
        local cmd, rest = line:match("^(/%S+)%s*(.*)$")
        if line == "" or line:find("^#") then
            -- a comment, or the tooltip line
        elseif not cmd then
            Say("bad", "it doesn't start with a /, so your character would say it out loud.")
        else
            local c = Commands()[cmd:lower()]
            if not c then
                local bare = cmd:match("^(/%a+)%[")
                if cmd:find("^/%d+$") then Say("warn", "writes in a chat channel.")
                elseif bare and Commands()[bare:lower()] then Say("bad", ("put a space after %s."):format(bare))
                else Say("warn", ("%s isn't one of the game's macro commands. It belongs to an addon, or does nothing."):format(cmd)) end
            elseif c.risk then Say("warn", cmd .. " " .. c.risk)
            elseif c.chat then Say("warn", cmd .. " writes in chat for others to read.")
            elseif c.social then Say("warn", cmd .. " does more than fight: it changes something about your group, guild, friends or session.")
            elseif c.click then
                for part in (rest:gsub("%[.-%]", "") .. ";"):gmatch("([^;]*);") do
                    local frame = strtrim(part):match("^%S+")
                    local fine = not frame
                    for _, p in ipairs(BUTTONS) do fine = fine or frame:find(p) ~= nil end
                    if not fine then Say("warn", ("/click presses a button called %s. Make sure you know what that one does."):format(frame)) end
                end
                CheckConditions(rest, Say)
            else
                local whole = NO_CONDITIONS[c.key] or CheckConditions(rest, Say)
                if whole and CASTS[c.key] then CheckSpells(c.key, rest, Say) end
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- The collection, and the game's macros
---------------------------------------------------------------------------
local function Mine()
    M.db.myMacros = M.db.myMacros or {}
    return M.db.myMacros
end
L.Mine = Mine

-- Returns the entry, and whether it's new.
function L.Collect(m)
    local body, name = Body(m.body), Clean(m.name)
    for _, e in ipairs(Mine()) do if e.name == name and e.body == body then return e, false end end
    local e = { name = name, icon = IconOf(body, m.icon), body = body }
    table.insert(Mine(), e)
    return e, true
end

function L.Forget(entry)
    for i, e in ipairs(Mine()) do if e == entry then table.remove(Mine(), i) return true end end
end

-- What's in the game now: { { name, icon, body, char }, ... }
function L.InGame()
    local out, account = {}, B.MacroLimits()
    local nAccount, nChar = GetNumMacros()
    local function Read(from, n, char)
        for i = from, from + (n or 0) - 1 do
            local name, icon, body = GetMacroInfo(i)
            if name then out[#out + 1] = { name = name, icon = IconOf(body or "", icon), body = Body(body), char = char } end
        end
    end
    Read(account + 1, nChar, true)
    Read(1, nAccount, false)
    return out
end

function L.CopyGame()
    local n = 0
    for _, m in ipairs(L.InGame()) do if m.body ~= "" and select(2, L.Collect(m)) then n = n + 1 end end
    return n
end

local function KeptBy(name)
    for _, f in ipairs(M.features or {}) do
        for _, n in ipairs(f.active and type(f.names) == "table" and f.names or {}) do if n == name then return f.label end end
    end
end

function L.Save(m, char, sure)
    local name, body = Clean(m.name), Body(m.body)
    char = char and true or false
    if name == "" then return nil, "Give it a name first." end
    if #name > B.NAME_MAX then return nil, ("That name is too long: %d letters at most."):format(B.NAME_MAX) end
    if body == "" then return nil, "There's no text to save." end
    if #body > MAX_BODY then return nil, ("It's %d letters too long for the game."):format(#body - MAX_BODY) end
    local kept = KeptBy(name)
    if kept then return nil, ("%s is kept up to date by \"%s\". Give this one another name."):format(name, kept) end
    local ready, why = B.Ready()
    if not ready then return nil, ("Can't save it now: %s."):format(why) end

    local index, icon, old = B.FindMacro(name, char)
    if index and Body(old) == body then return true, ("%s is already saved."):format(name) end
    if index then
        if sure ~= old then return "ask", old end
        if Body(old) ~= "" then L.Collect({ name = name, icon = icon, body = old }) end
    end
    local ok, problem = B.WriteMacro({ name = name, icon = IconOf(body, m.icon), body = body, char = char }, index ~= nil)
    if not ok then
        if problem == "full" then
            local account, own = B.MacroLimits()
            return nil, ("There's no room: the game keeps %d macros %s. Delete one, or keep this one in My macros."):format(
                char and own or account, char and "per character" or "for all characters")
        end
        return nil, "Couldn't save it. Try again in a moment."
    end
    (char and M.char or M.db).macros[name] = nil        -- the player's own from here on
    return true, ("Saved %s %s."):format(name, char and "for this character" or "for all characters")
end

-- On the cursor, to drop on a bar. Only a macro that's saved with this very text.
function L.PickUp(m)
    local ready, why = B.Ready()
    if not ready then return nil, ("Can't pick it up now: %s."):format(why) end
    local name, body = Clean(m.name), Body(m.body)
    for _, char in ipairs({ true, false }) do
        local index, _, text = B.FindMacro(name, char)
        if index and Body(text) == body then
            PickupMacro(index)
            local kind, id = GetCursorInfo()
            if kind == "macro" and (id == nil or id == index) then return true, "Drop it on a bar." end
            ClearCursor()
            return nil, "The game wouldn't let go of it. Try again."
        end
    end
    return nil, "Save it first, then drag it to a bar."
end

---------------------------------------------------------------------------
-- Text to share
---------------------------------------------------------------------------
-- Codes in a text could hide part of it from the reader.
local function Hides(body) return body:find("|[^|]") ~= nil or body:find("[%z\1-\9\11-\31]") ~= nil end

local function Read(v)
    if type(v) ~= "table" or type(v.name) ~= "string" or type(v.body) ~= "string" then return nil end
    local body, name = Body(v.body), Clean(v.name)
    if body == "" or #body > MAX_BODY or Hides(body) or #name > 60 then return nil end
    while #name > B.NAME_MAX do         -- whole letters off the end
        local cut = name:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
        if cut == name then return nil end      -- not text at all
        name = cut
    end
    local icon = type(v.icon) == "number" and v.icon % 1 == 0 and v.icon > 0 and v.icon < 1e8 and v.icon or QUESTION
    return { name = name ~= "" and name or "Macro", icon = icon, body = body }
end

function L.Export(list)
    local out = {}
    for _, m in ipairs(list) do
        if #out < MAX_SHARED and Body(m.body) ~= "" and not Hides(Body(m.body)) then
            out[#out + 1] = { name = Clean(m.name), icon = IconOf(m.body, m.icon), body = Body(m.body) }
        end
    end
    if #out == 0 then return nil end
    return CF.Profiles.Pack(TAG, { list = out }), #out
end

-- Returns the macros and how many were left out, or nil and why.
function L.Import(text)
    local t, why = CF.Profiles.Unpack(TAG, text)
    if why == "kind" then return nil, "That isn't a macro shared from ConvrgeForever." end
    if not t or type(t.list) ~= "table" then return nil, "The text is damaged or cut off. Copy all of it and try again." end
    local out, bad = {}, 0
    for i = 1, MAX_SHARED do
        if t.list[i] ~= nil then
            local m = Read(t.list[i])
            if m then out[#out + 1] = m else bad = bad + 1 end
        end
    end
    if #out == 0 then return nil, "There's no usable macro in it." end
    return out, bad
end

---------------------------------------------------------------------------
-- Offering one to somebody
---------------------------------------------------------------------------
local WAIT, FROM_ONE, MOST = 10, 30, 8     -- seconds between offers, between two from the same player, waiting at once
local lastOffer, asked, heardFrom = -100, nil, {}

local function GroupChannel()
    if not Plain(IsInGroup()) then return nil end
    return Plain(IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2)) and "INSTANCE_CHAT" or Plain(IsInRaid()) and "RAID" or "PARTY"
end

-- { { name, guid, channel }, ... }: your group, and your target when they're in your guild
function L.Receivers()
    local out, seen, channel = {}, { [Plain(UnitGUID("player")) or ""] = true }, GroupChannel()
    local function Add(unit, how)
        local guid, name = Plain(UnitGUID(unit)), Plain((UnitName(unit)))
        if type(guid) == "string" and name and not seen[guid] and Plain(UnitIsPlayer(unit)) then
            seen[guid] = true
            out[#out + 1] = { name = name, guid = guid, channel = how }
        end
    end
    if channel then
        local raid = Plain(IsInRaid())
        for i = 1, raid and 40 or 4 do Add((raid and "raid" or "party") .. i, channel) end
    end
    if UnitIsInMyGuild and Plain(UnitIsInMyGuild("target")) then Add("target", "GUILD") end
    return out
end

function L.Offer(m, to)
    if not (share.active and to) then return nil, "Macro sharing is off." end
    local now = GetTime()
    if now - lastOffer < WAIT then return nil, ("Wait %d seconds before the next one."):format(math.ceil(WAIT - (now - lastOffer))) end
    local one, me = Read({ name = m.name, icon = m.icon, body = m.body }), Plain(UnitGUID("player"))
    if not one then return nil, "This one can't be sent: it's empty, too long or has special codes in it." end
    if not me then return nil, "The game doesn't let addons do that right now. Try again later." end
    one.to, one.from = to.guid, me
    if not CF.Comms.Send(TOPIC, CF.Profiles.Pack(TAG, one), to.channel) then return nil, "Couldn't send it." end
    lastOffer, asked = now, { guid = to.guid, name = to.name }
    local this = asked
    share:After(12, function()
        if asked ~= this then return end
        asked = nil
        L.Status(("%s hasn't answered. They may not have ConvrgeForever, or macro sharing turned on."):format(to.name))
    end)
    return true, ("Offered %s to %s."):format(one.name, to.name)
end

local OK_FROM = { PARTY = true, RAID = true, INSTANCE_CHAT = true, GUILD = true }

local function Heard(text, sender, channel)
    if not (share.active and OK_FROM[channel]) or #text > 1200 then return end
    local t, me = CF.Profiles.Unpack(TAG, text), Plain(UnitGUID("player"))
    if not t or not me or t.to ~= me or type(t.from) ~= "string" or t.from == me then return end
    if t.got == true then
        if asked and asked.guid == t.from then
            L.Status(("%s got it and can look at it now."):format(asked.name))
            asked = nil
        end
        return
    end
    if not share:Opt("accept") then return end
    local now = GetTime()
    if heardFrom[sender] and now - heardFrom[sender] < FROM_ONE then return end
    heardFrom[sender] = now
    local m = Read(t)
    if not m then return end
    local offers = 0
    for _, x in ipairs(L.inbox) do
        if x.offer then offers = offers + 1 end
        if x.body == m.body and x.name == m.name then return end
    end
    if offers >= MOST then return end
    m.from, m.offer = Clean(sender:match("^[^%-]+") or sender):sub(1, 40), true
    table.insert(L.inbox, m)
    CF.Comms.Send(TOPIC, CF.Profiles.Pack(TAG, { to = t.from, from = me, got = true }), channel)
    CF.Print(("%s offers you a macro: %s. Look at it with /cf bars shared."):format(m.from, m.name))
    CF.AfterCombat("bars.offer", function()
        if not (share.active and share:Opt("ask")) or L.inbox[#L.inbox] ~= m then return end
        W.Confirm(("%s offers you the macro \"%s\". Nothing is saved unless you do it."):format(m.from, m.name), "Look at it", function()
            L.Open("share")
            L.Show(m)
        end)
    end)
    L.Refresh()
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local TABS = {
    { "library", "Ready-made", function() return library.active end },
    { "builder", "Build one", function() return builder.active end },
    { "mine", "My macros", function() return builder.active or share.active end },
    { "share", "Share", function() return share.active end },
}
local LEFT, HEIGHT = 372, 540
local ACCOUNT_WORD, CHAR_WORD = "all characters", "this character"
local ticks = {}            -- "name\nbody" -> true, on the Share tab
local spec = L.NewSpec()
local GREY = { 0.5, 0.5, 0.5 }
local COLOR = { bad = W.RED, warn = W.YELLOW, note = W.GREY }

local function TickKey(m) return m.name .. "\n" .. m.body end
function L.Status(text) if win then win.status:SetText(text or "") elseif text then CF.Print(text) end end

-- Puts a macro on the right.
function L.Show(m, keepText)
    cur = m and { name = m.name, icon = m.icon, body = m.body, tip = m.tip, extra = m.extra, kept = m.kept, inbox = m.offer ~= nil and m or m.inbox } or nil
    if m and m.short then cur.extra = { "Left out to make it fit: " .. table.concat(m.short, ", ") } end
    if not win then return end
    win.filling = true
    win.name:SetText(cur and cur.name or "")
    if not keepText then win.body:SetText(cur and cur.body or "") end
    win.filling = false
    L.Status("")
    L.RefreshDetail()
end

function L.RefreshDetail()
    if not win then return end
    local w, on = win, cur ~= nil
    w.right:SetShown(on)
    w.hint:SetShown(not on)
    if not on then return end
    w.pick.icon:SetTexture(cur.icon or QUESTION)
    w.tip:SetText(cur.tip or (cur.inbox and cur.inbox.from and "From " .. cur.inbox.from .. ". Read it before you keep it.")
        or (cur.inbox and "Shared with you. Read it before you keep it.") or "")
    local left = MAX_BODY - #Body(cur.body)
    w.left:SetText(left >= 0 and ("%d letters left"):format(left) or W.C(W.RED, ("%d letters too many"):format(-left)))
    local t = {}
    for _, text in ipairs(cur.extra or {}) do t[#t + 1] = W.C(W.YELLOW, text) end
    for _, c in ipairs(L.Check(cur.body)) do t[#t + 1] = W.C(COLOR[c.kind], c.text) end
    w.check:SetText(#t > 0 and table.concat(t, "\n") or cur.body ~= "" and W.C(W.GREEN, "Nothing wrong with it.") or "")
    w.notes:SetContentHeight((w.check:GetStringHeight() or 0) + 4)
    w.keep.text:SetText(cur.kept and "Save changes" or "Keep in My macros")
    w.keep:SetShown(builder.active or share.active)
    w.copy:SetShown(share.active and not cur.inbox)
    w.offer:SetShown(share.active and not cur.inbox)
    w.remove:SetShown(cur.kept ~= nil or cur.inbox ~= nil)
    w.remove.text:SetText(cur.inbox and "Throw away" or "Remove")
end

local function SaveTo(char)
    if not cur then return end
    local ok, words = L.Save(cur, char)
    if ok ~= "ask" then L.Status(words); L.Refresh() return end
    local m = { name = cur.name, icon = cur.icon, body = cur.body }
    W.Confirm(("You already have a macro called %s for %s. Replace its text? The old one goes to My macros."):format(
        Clean(m.name), char and CHAR_WORD or ACCOUNT_WORD), "Replace", function()
        local done, text = L.Save(m, char, words)
        L.Status(done == "ask" and "That macro changed meanwhile, so it was left alone. Try again." or text)
        L.Refresh()
    end)
end

local function DropInbox(m)
    for i, x in ipairs(L.inbox) do
        if x == m then
            table.remove(L.inbox, i)
            return L.inbox[i] or L.inbox[i - 1]
        end
    end
end

local function Keep()
    if not cur then return end
    local name, body = Clean(cur.name), Body(cur.body)
    if name == "" or body == "" then return L.Status("It needs a name and a text.") end
    if #name > B.NAME_MAX then return L.Status(("That name is too long: %d letters at most."):format(B.NAME_MAX)) end
    if cur.kept then
        cur.kept.name, cur.kept.icon, cur.kept.body = name, IconOf(body, cur.icon), body
        L.Status("Saved.")
    else
        local from = cur.inbox
        local entry = L.Collect(cur)
        if from then
            local nextOne = DropInbox(from)
            L.Show(nextOne)
        else
            cur.kept = win.tab == "mine" and entry or nil
        end
        L.Status(("%s is in My macros, for every character."):format(name))
    end
    L.Refresh()
end

local function Remove()
    if not cur then return end
    if cur.inbox then
        L.Show(DropInbox(cur.inbox))
        return L.Refresh()
    end
    local entry = cur.kept
    if not entry then return end
    W.Confirm(("Remove %s from My macros? Macros saved in the game stay."):format(entry.name), "Remove", function()
        L.Forget(entry)
        if cur and cur.kept == entry then L.Show(nil) end
        L.Refresh()
    end)
end

local function OfferMenu(button)
    local list = L.Receivers()
    if #list == 0 then return L.Status("Nobody to offer it to. Join a group, or target someone from your guild.") end
    local function Send(to) L.Status(select(2, L.Offer(cur, to))) end
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return Send(list[1]) end
    MenuUtil.CreateContextMenu(button, function(_, root)
        root:CreateTitle("Offer it to")
        for _, to in ipairs(list) do root:CreateButton(to.name, function() Send(to) end) end
    end)
end

local function CopyOut(list)
    local text, n = L.Export(list)
    if not text then return L.Status("Nothing to share yet: tick a macro first.") end
    W.TextBox("Share", ("%s. Press Ctrl+C to copy it.%s"):format(n == 1 and "1 macro" or n .. " macros",
        n < #list and (" %d left out: empty, or with codes that would hide text."):format(#list - n) or ""), text)
end

function L.AskImport()
    W.TextBox("Macros from someone else", "Paste the text here. You'll see every macro in full before anything is kept.", "", function(text)
        local list, why = L.Import(text)
        if not list then return why end
        for i = #L.inbox, 1, -1 do if not L.inbox[i].offer then table.remove(L.inbox, i) end end
        for i, m in ipairs(list) do m.offer = false; table.insert(L.inbox, i, m) end
        L.Open("share")
        L.Show(list[1])
        if why > 0 then L.Status(("%d left out: broken, too long, or with codes that would hide text."):format(why)) end
    end)
end

---------------------------------------------------------------------------
-- Left: the lists
---------------------------------------------------------------------------
local function ClassName(token)
    return token == "ALL" and "Everyone" or LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token:sub(1, 1) .. token:sub(2):lower()
end

local function Title(text) return { cols = { W.C("ffffff", text), "" } } end
local function RowTip(m)
    return function(tip)
        tip:SetText(m.name, 1, 1, 1)
        if m.tip then tip:AddLine(m.tip, 0.9, 0.9, 0.9, true) end
        tip:AddLine(m.body, 0.6, 0.8, 1, true)
    end
end

function L.LibraryRows(everyClass, search)
    local rows, mine = {}, select(2, UnitClass("player"))
    local groups = { mine, "ALL" }
    if everyClass then
        for _, c in ipairs({ "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }) do
            if c ~= mine then groups[#groups + 1] = c end
        end
    end
    search = strtrim(search or ""):lower()
    for _, group in ipairs(groups) do
        local first = true
        for _, entry in ipairs(D.MACROS) do
            if (" " .. entry[2] .. " "):find(" " .. group .. " ", 1, true) then
                local m = L.Make(entry)
                if search == "" or (m.name .. " " .. m.body .. " " .. m.tip):lower():find(search, 1, true) then
                    if first then rows[#rows + 1] = Title(ClassName(group)); first = false end
                    local c = m.missing and GREY or { 0.9, 0.9, 0.9 }
                    rows[#rows + 1] = { cols = { m.name, m.missing or "" }, r = c[1], g = c[2], b = c[3], macro = m, tip = RowTip(m),
                        mark = cur ~= nil and cur.key == m.key, onClick = function()
                            if m.missing then m.extra = { ("You can't use this one yet: %s."):format(m.missing) } end
                            L.Show(m)
                            cur.key = m.key
                            L.Refresh()
                        end }
                end
            end
        end
    end
    return rows
end

function L.OwnRows(ticking)
    local rows = {}
    local function Section(title, list, prepare)
        if #list == 0 then return end
        rows[#rows + 1] = Title(title)
        for _, m in ipairs(list) do
            local show, note = prepare(m)
            local key = TickKey(m)
            local tickable = ticking and m.offer == nil
            rows[#rows + 1] = { cols = { (tickable and (ticks[key] and W.C(W.GREEN, "+ ") or W.C(W.GREY, "- ")) or "") .. m.name, note or "" }, macro = m, tip = RowTip(m),
                mark = cur ~= nil and (cur.kept == m or cur.inbox == m or cur.row == key), onClick = function()
                    if tickable then ticks[key] = not ticks[key] or nil end
                    L.Show(show)
                    cur.row = not cur.kept and not cur.inbox and key or nil
                    L.Refresh()
                end }
        end
    end
    Section("Shared with you", L.inbox, function(m) return m, m.from or "new" end)
    Section("My macros", Mine(), function(m) return { name = m.name, icon = m.icon, body = m.body, kept = m }, "" end)
    Section("In the game", L.InGame(), function(m) return m, m.char and CHAR_WORD or ACCOUNT_WORD end)
    return rows
end

---------------------------------------------------------------------------
-- Left: the builder
---------------------------------------------------------------------------
local function Rebuild()
    local body, dropped = L.Build(spec)
    local extra = spec.what and L.Problems(spec) or {}
    if #dropped > 0 then extra[#extra + 1] = "Left out to make it fit: " .. table.concat(dropped, ", ") .. "." end
    local named = cur and cur.named
    local name = named or spec.what and Clean(spec.what):sub(1, B.NAME_MAX):gsub("[\194-\244][\128-\191]*$", function(s)
        return #s >= (s:byte() >= 240 and 4 or s:byte() >= 224 and 3 or 2) and s or ""      -- not half a letter
    end) or ""
    L.Show({ name = name, icon = spec.icon or QUESTION, body = body, tip = L.Describe(spec), extra = extra })
    cur.named = named
    if win then win.builder:Refresh() end
end
L.Rebuild = Rebuild

function L.Spec() return spec end
function L.PickSpell(name, icon) spec.what, spec.item, spec.icon = name, nil, icon; Rebuild() end
function L.PickItem(id)
    local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or "item " .. id
    spec.what, spec.item, spec.icon = name, id, C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
    Rebuild()
end

-- Something from the spellbook or a bag dropped on the builder
function L.TakeCursor()
    if not GetCursorInfo then return end
    local kind, id, _, spellID = GetCursorInfo()
    kind, id, spellID = Plain(kind), Plain(id), Plain(spellID)
    local name = kind == "spell" and spellID and SpellName(spellID)
    if name then
        ClearCursor()
        L.PickSpell(name, SpellIcon(spellID))
    elseif kind == "item" and tonumber(id) then
        ClearCursor()
        L.PickItem(id)
    elseif kind then
        L.Status("Drop a spell or an item here.")
    end
end

local function Matches(text)
    local rows, seen = {}, {}
    text = strtrim(text or ""):lower()
    for key, s in pairs(book) do
        if text == "" or key:find(text, 1, true) then rows[#rows + 1] = { name = s.name, icon = s.icon, note = s.pet and "pet" or "spell" } end
    end
    if #text >= 2 and CF.Loot and CF.Loot.EachStack and C_Item.GetItemSpell then
        CF.Loot.EachStack(function(info)
            local id = info.itemID
            local name = not seen[id] and C_Item.GetItemNameByID(id)
            if name and name:lower():find(text, 1, true) and C_Item.GetItemSpell(id) then
                seen[id] = true
                rows[#rows + 1] = { name = name, item = id, note = "item" }
            end
        end)
    end
    table.sort(rows, function(a, b) return a.name < b.name end)
    return rows
end

local function FormChoices()
    local out = { { "", "Doesn't matter" } }
    local forms, class = Forms(), select(2, UnitClass("player"))
    if #forms > 0 and class ~= "WARRIOR" then out[2] = { "noform", "in no form" } end
    for _, f in ipairs(forms) do out[#out + 1] = { "form:" .. f.index, "in " .. f.name } end
    if class == "ROGUE" or class == "DRUID" then
        out[#out + 1] = { "stealth", "while hidden" }
        out[#out + 1] = { "nostealth", "while not hidden" }
    end
    return out
end

local function MakeBuilder(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetAllPoints()
    p.widgets = {}
    p.search = W.EditBox(p, 200, "Spell or item...", function() if p.list then p:RefreshMatches() end end)
    p.search:SetPoint("TOPLEFT")
    p.search:SetPoint("TOPRIGHT")
    W.Tooltip(p.search, "Type part of a name and click it below, or drop a spell or an item anywhere on this window.")
    p.list = W.List(p, { { 230 }, { 50, "RIGHT" } }, 18, 6)
    p.list:SetPoint("TOPLEFT", 0, -30)
    p.list:SetPoint("TOPRIGHT", 0, -30)
    function p:RefreshMatches()
        local rows = {}
        for i, m in ipairs(Matches(self.search:GetText())) do
            rows[i] = { cols = { m.name, W.C(W.GREY, m.note) }, mark = m.name == spec.what,
                onClick = function() if m.item then L.PickItem(m.item) else L.PickSpell(m.name, m.icon) end end }
        end
        self.list:SetData(rows, "Nothing by that name.")
    end

    local y = -148
    local function Row(w, x, stay)
        w:SetPoint("TOPLEFT", x or 0, y)
        p.widgets[#p.widgets + 1] = w
        if not stay then y = y - 25 end
        return w
    end
    for i, label in ipairs({ "On", "Else on", "Else on" }) do
        local options = WHO
        if i == 1 then options = { unpack(WHO, 2) } end
        Row(W.Pick(p, label, options, function() return spec.who[i] or "" end, function(v) spec.who[i] = v end, Rebuild))
    end
    Row(W.Pick(p, "Only", SIDE, function() return spec.side end, function(v) spec.side = v end, Rebuild))
    Row(W.Choice(p, "Combat", COMBAT, function() return spec.combat end, function(v) spec.combat = v end, Rebuild))
    Row(W.Pick(p, "Key held", KEYS, function() return spec.key end, function(v) spec.key = v end, Rebuild))
    p.forms = { { "", "Doesn't matter" } }
    p.form = Row(W.Pick(p, "Form", p.forms, function() return spec.form end, function(v)
        spec.form, spec.formName = v, Word(p.forms, v)
    end, Rebuild))
    y = y - 4
    local function Check(label, key, tip, x, stay)
        Row(W.Check(p, label, function() return spec[key] end, function(v) spec[key] = v or nil end, tip, Rebuild), x, stay)
    end
    Check("Start your attack", "attack", "Also starts hitting your target.", 0, true)
    Check("Stop casting first", "stop", "Cuts off what you're casting, so this goes off right away.", 180)
    Check("Top trinket", "top", "Uses your top trinket along with it.", 0, true)
    Check("Leave your form first", "leave", "Takes you out of a form. It can take a second press.", 180)
    Check("Bottom trinket", "bottom", "Uses your bottom trinket along with it.", 0, true)
    Check("Show the spell's tooltip", "tooltip", "The button shows the spell's icon, tooltip and cooldown.", 180)
    local again = W.Button(p, "Start over", 100, 22, function()
        spec, cur = L.NewSpec(), nil
        p.search:SetText("")
        Rebuild()
    end)
    again:SetPoint("BOTTOMLEFT")

    function p:Refresh()
        local forms = FormChoices()
        wipe(self.forms)
        for i, f in ipairs(forms) do self.forms[i] = f end
        self.form:SetShown(#forms > 1)
        for _, w in ipairs(self.widgets) do w.Refresh() end
        self:RefreshMatches()
    end
    return p
end

---------------------------------------------------------------------------
-- Putting it together
---------------------------------------------------------------------------
local function MakeDetail(w)
    local r = CreateFrame("Frame", nil, w)
    r:SetPoint("TOPLEFT", LEFT + 28, -72)
    r:SetPoint("BOTTOMRIGHT", -14, 34)
    w.right = r

    w.pick = CreateFrame("Button", nil, r, "BackdropTemplate")
    w.pick:SetSize(36, 36)
    w.pick:SetPoint("TOPLEFT")
    W.Flat(w.pick, 0.04, 0.04, 0.04, 1, 0.26, 0.26, 0.26, 1)
    w.pick.icon = w.pick:CreateTexture(nil, "ARTWORK")
    w.pick.icon:SetPoint("TOPLEFT", 1, -1)
    w.pick.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    w.pick:RegisterForDrag("LeftButton")
    local function Drag() if cur then L.Status(select(2, L.PickUp(cur))) end end
    w.pick:SetScript("OnDragStart", Drag)
    w.pick:SetScript("OnClick", Drag)
    W.Tooltip(w.pick, "Once it's saved, drag this to a bar.")

    w.name = W.EditBox(r, 200, "Name", function(text)
        if w.filling or not cur then return end
        cur.name, cur.named = text, text ~= "" and text or nil
    end)
    w.name:SetPoint("LEFT", w.pick, "RIGHT", 8, 0)
    if w.name.SetMaxLetters then w.name:SetMaxLetters(B.NAME_MAX) end
    w.left = W.Text(r, 11, 0.6, 0.6, 0.6)
    w.left:SetPoint("LEFT", w.name, "RIGHT", 10, 0)
    w.tip = W.Text(r, 12, 0.8, 0.8, 0.8)
    W.Span(w.tip, r, 0, 44)

    local back = CreateFrame("Frame", nil, r, "BackdropTemplate")
    back:SetPoint("TOPLEFT", 0, -96)
    back:SetPoint("TOPRIGHT", 0, -96)
    back:SetHeight(132)
    W.Flat(back, 0.03, 0.03, 0.03, 1, 0.2, 0.2, 0.2, 1)
    local s = CreateFrame("ScrollFrame", nil, back)
    s:SetPoint("TOPLEFT", 6, -6)
    s:SetPoint("BOTTOMRIGHT", -6, 6)
    local e = CreateFrame("EditBox", nil, s)
    e:SetMultiLine(true)
    e:SetAutoFocus(false)
    e:SetFont((w.tip:GetFont()) or "Fonts\\ARIALN.TTF", 12, "")
    e:SetTextColor(0.9, 0.9, 0.9)
    e:SetWidth(340)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnTextChanged", function(self)
        if w.filling or not cur then return end
        cur.body = self:GetText()
        L.RefreshDetail()
    end)
    s:SetScrollChild(e)
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(self, delta)
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), self:GetVerticalScroll() - delta * 30)))
    end)
    back:EnableMouse(true)
    back:SetScript("OnMouseDown", function() e:SetFocus() end)
    w.body = e

    -- A long list of warnings scrolls, so none of them can hide below the edge.
    w.notes = W.Scroll(r)
    w.notes:SetPoint("TOPLEFT", 0, -236)
    w.notes:SetPoint("BOTTOMRIGHT", 0, 56)
    w.check = W.Text(w.notes.body, 11)
    W.Span(w.check, w.notes.body)

    local function Button(label, width, x, y, fn, tip)
        local b = W.Button(r, label, width, 22, fn)
        b:SetPoint("BOTTOMLEFT", x, y)
        if tip then W.Tooltip(b, tip) end
        return b
    end
    w.account = Button("Save for all", 100, 0, 28, function() SaveTo(false) end, "Saves it with the game's macros that all your characters see.")
    w.own = Button("Save for this one", 116, 106, 28, function() SaveTo(true) end, "Saves it with the game's macros of this character.")
    w.keep = Button("Keep in My macros", 130, 228, 28, Keep, "Keeps it in a list of your own: every character can see it, and it takes none of the game's macro slots.")
    w.copy = Button("Copy as text", 100, 0, 0, function() CopyOut({ cur }) end, "Text you can send to anyone with ConvrgeForever.")
    w.offer = Button("Offer to...", 116, 106, 0, OfferMenu, "Shows it to someone in your group, or to your target if they're in your guild. They decide whether to keep it.")
    w.remove = Button("Remove", 130, 228, 0, Remove)
end

local function MakeList(parent, columns)
    local p = CreateFrame("Frame", nil, parent)
    p:SetAllPoints()
    p.list = W.List(p, columns, 20, 10)
    p.list:SetPoint("TOPLEFT", 0, -30)
    p.list:SetPoint("BOTTOMRIGHT", 0, 30)
    return p
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverMacros", UIParent, "BackdropTemplate")
    w:SetSize(LEFT * 2 + 42, HEIGHT)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverMacros")
    local title = W.Text(w, 14, 1, 1, 1)
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Macros")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    w.tabs = {}
    for i, t in ipairs(TABS) do
        local b = W.Button(w, t[2], 100, 22, function() L.Open(t[1]) end)
        b.bar = W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        w.tabs[i] = b
    end
    local area = CreateFrame("Frame", nil, w)
    area:SetPoint("TOPLEFT", 14, -72)
    area:SetPoint("BOTTOMLEFT", 14, 34)
    area:SetWidth(LEFT)

    local lib = MakeList(area, { { 210 }, { 130, "RIGHT" } })
    lib.search = W.EditBox(lib, 170, "Search", function() if lib:IsShown() and not w.filling then L.Refresh() end end)
    lib.search:SetPoint("TOPLEFT")
    lib.every = W.Check(lib, "Other classes too", function() return w.everyClass end, function(v) w.everyClass = v end, nil, function() L.Refresh() end)
    lib.every:SetPoint("LEFT", lib.search, "RIGHT", 12, 0)
    lib.list:SetPoint("BOTTOMRIGHT")
    function lib:Refresh() self.list:SetData(L.LibraryRows(w.everyClass, self.search:GetText()), "No macro like that.") end

    local mine = MakeList(area, { { 230 }, { 110, "RIGHT" } })
    mine.list:SetPoint("TOPLEFT")
    mine.copy = W.Button(mine, "Copy the game's macros here", 200, 22, function()
        local n = L.CopyGame()
        L.Status(n == 0 and "They're all here already." or n == 1 and "Copied 1 macro." or ("Copied %d macros."):format(n))
        L.Refresh()
    end)
    mine.copy:SetPoint("BOTTOMLEFT")
    W.Tooltip(mine.copy, "A copy of all your macros in the list, as a backup and for your other characters. The game's own stay as they are.")
    mine.new = W.Button(mine, "Empty macro", 110, 22, function() L.Show({ name = "New macro", icon = QUESTION, body = "#showtooltip\n/cast " }) end)
    mine.new:SetPoint("LEFT", mine.copy, "RIGHT", 6, 0)
    function mine:Refresh() self.list:SetData(L.OwnRows(false), "Nothing yet. Keep a macro here, or copy the ones you have in the game.") end

    local sh = MakeList(area, { { 230 }, { 110, "RIGHT" } })
    sh.note = W.Text(sh, 11, 0.6, 0.6, 0.6)
    W.Span(sh.note, sh, 0, 0)
    sh.note:SetText("Click macros to tick them (+), then make a text out of them. What you paste shows up on top.")
    sh.make = W.Button(sh, "Text from ticked", 130, 22, function()
        local list, seen = {}, {}
        for _, row in ipairs(L.OwnRows(true)) do
            local m = row.macro
            local key = m and TickKey(m)
            if key and ticks[key] and not seen[key] and m.offer == nil then seen[key] = true; list[#list + 1] = m end
        end
        CopyOut(list)
    end)
    sh.make:SetPoint("BOTTOMLEFT")
    sh.paste = W.Button(sh, "Paste a text", 110, 22, L.AskImport)
    sh.paste:SetPoint("LEFT", sh.make, "RIGHT", 6, 0)
    function sh:Refresh() self.list:SetData(L.OwnRows(true), "You have no macros yet.") end

    w.pages = { library = lib, builder = MakeBuilder(area), mine = mine, share = sh }
    w.builder = w.pages.builder
    w.hint = W.Text(w, 12, 0.5, 0.5, 0.5)
    w.hint:SetPoint("TOPLEFT", LEFT + 28, -80)
    w.hint:SetText("Pick a macro on the left.")
    MakeDetail(w)
    w.status = W.Text(w, 11, 0.8, 0.8, 0.8)
    W.Span(w.status, w, 14, 12, "BOTTOM", 14)

    local function Drop() if w.tab == "builder" and GetCursorInfo and GetCursorInfo() then L.TakeCursor() end end
    w:SetScript("OnReceiveDrag", Drop)
    w:SetScript("OnMouseUp", Drop)
    w:SetScript("OnEvent", function(self)
        if self.soon then return end
        self.soon = true
        C_Timer.After(0.5, function() self.soon = nil; if self:IsShown() then L.Refresh() end end)
    end)
    w:SetScript("OnShow", function(self)
        for _, ev in ipairs({ "SPELLS_CHANGED", "UPDATE_MACROS", "UPDATE_SHAPESHIFT_FORMS", "PET_BAR_UPDATE" }) do pcall(self.RegisterEvent, self, ev) end
    end)
    w:SetScript("OnHide", function(self)
        self:UnregisterAllEvents()
        for _, box in ipairs({ self.name, self.body, lib.search, self.builder.search }) do box:ClearFocus() end
    end)
    w:Hide()
    return w
end

function L.Refresh()
    if not (win and win:IsShown()) then return end
    ReadBook()
    local x = 80
    for i, t in ipairs(TABS) do
        local b, on = win.tabs[i], t[3]()
        b:SetShown(on)
        b.bar:SetShown(win.tab == t[1])
        if on then
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", x, -36)
            x = x + 106
        end
        win.pages[t[1]]:SetShown(win.tab == t[1])
    end
    win.pages[win.tab]:Refresh()
    L.RefreshDetail()
end

-- tab: "library", "builder", "mine" or "share"; without one, the first that's on
function L.Open(tab)
    local first
    for _, t in ipairs(TABS) do
        if t[3]() then
            first = first or t[1]
            if t[1] == tab then first = tab break end
        end
    end
    if not first then return CF.Open("bars", "library") end
    win = win or MakeWindow()
    local moved = win.tab ~= first
    win.tab = first
    win:Show()
    if moved then L.Show(nil) end
    L.Refresh()
    if moved and first == "builder" then Rebuild() end
    W.ApplySkin(win)
end

---------------------------------------------------------------------------
-- The features
---------------------------------------------------------------------------
local function Off()
    if not win then return end
    local open
    for _, t in ipairs(TABS) do if t[3]() then open = open or t[1] end end
    if not open then win:Hide() return end
    if win:IsShown() then L.Open(win.tab) end       -- another tab when this one just went away
end

library = CF:NewFeature("bars", {
    key = "macroLibrary", label = "Ready-made macros", page = "library",
    tip = "Useful macros for your class and for everyone, in your game's language: heals under your mouse, interrupts on your focus, the right stance first and more. Read one, save it, drag it to a bar.",
    options = { { kind = "button", label = "Open the macros", click = function() L.Open("library") end } },
    Enable = L.Refresh, Disable = Off,
})

builder = CF:NewFeature("bars", {
    key = "macroBuilder", label = "Macro builder", page = "library",
    tip = "Pick a spell, who it goes on and when, and the macro is written for you. It says in words what's wrong with one. Your own list of macros works on every character and takes none of the game's slots.",
    options = {
        { kind = "button", label = "Build a macro", click = function() L.Open("builder") end },
        { kind = "button", label = "My macros", click = function() L.Open("mine") end },
    },
    Enable = L.Refresh, Disable = Off,
})

share = CF:NewFeature("bars", {
    key = "macroShare", label = "Share macros", page = "library",
    tip = "Turn macros into text to send to someone, and look through what you get before you keep any of it. You can also offer one straight to someone in your group or guild who uses this too.",
    options = {
        { key = "accept", label = "Let your group and guild offer you macros", kind = "check", default = true, tip = "Nothing is saved unless you do it." },
        { key = "ask", label = "Ask when an offer comes in", kind = "check", default = true, when = function(f) return f:Opt("accept") end,
            tip = "A small question on screen, never in combat. Without it there's only a line in chat." },
        { kind = "button", label = "Open sharing", click = function() L.Open("share") end },
        { kind = "button", label = "Paste a text", click = function() L.AskImport() end },
    },
    Enable = function()
        if not L.listening then L.listening = true; CF.Comms.On(TOPIC, Heard) end
        L.Refresh()
    end,
    Disable = function()
        asked = nil
        for i = #L.inbox, 1, -1 do L.inbox[i] = nil end
        Off()
    end,
})
L.Heard = Heard

---------------------------------------------------------------------------
-- /cf bars library, build, mine, shared
---------------------------------------------------------------------------
local COMMANDS = { library = "library", build = "builder", mine = "mine", shared = "share" }
local before = M.slash
function M:slash(msg)
    local tab = COMMANDS[strtrim(msg or ""):lower()]
    if tab then return L.Open(tab) end
    if before then before(self, msg) else CF.Open("bars") end
    if not before and strtrim(msg or "") ~= "" or strtrim(msg or "") == "help" then CF.Print("macros: /cf bars library, /cf bars build, /cf bars mine, /cf bars shared", M.title) end
end
