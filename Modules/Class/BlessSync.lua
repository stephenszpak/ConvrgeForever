-- Talking to paladins (and raid leaders) who use PallyPower: only the text of its messages, on its
-- own channel. Paladin.lua decides what they mean for the blessing bar. What's written here comes
-- from what its WoW Forever version sends and takes, not from its code.
--
--   S.Read(text)          { kind = ... } or nil:
--     ask                 somebody wants everyone's rows
--     self  can, row      the sender's blessings: what they know, and class by class
--     set   name, row     that paladin's blessings, only the classes in it
--     who   list          exceptions: { giver, name, code | false }
--     aura  name, aura    that paladin's aura (false is none)
--     free  on            anyone may change the sender's blessings
--     clear               all blessings are taken back
--   S.Self, S.Aura, S.Who, S.Set, S.State: texts to send
--
-- There, blessings and classes are numbers, a class with nothing set is 0 (nobody works it out by
-- itself), and spaces in names are "_" in exceptions only.

local _, CF = ...
local S = {}
CF.Class.BlessSync = S

S.PREFIX, S.ASK = "PLPWR", "REQ"

local CLASS = { "WARRIOR", "ROGUE", "PRIEST", "DRUID", "PALADIN", "HUNTER", "MAGE", "WARLOCK", "SHAMAN" }
local CODE = { "W", "M", "K" }          -- 4 to 6 are blessings this game doesn't have
local AURA = { "devotion", "retribution", "concentration", "shadow", "frost", "fire" }
local SLOTS, AURA_SLOTS = 6, 7
S.CLASSES, S.CODES, S.AURAS = CLASS, CODE, AURA

local CLASS_ID, CODE_ID, AURA_ID = {}, {}, {}
for i, v in ipairs(CLASS) do CLASS_ID[v] = i end
for i, v in ipairs(CODE) do CODE_ID[v] = i end
for i, v in ipairs(AURA) do AURA_ID[v] = i end

local function Code(digit) return CODE[tonumber(digit) or 0] or "N" end

-- Nine digits, a class each.
local function Row(digits)
    local row = {}
    for i, class in ipairs(CLASS) do row[class] = Code(digits:sub(i, i)) end
    return row
end
local function Digits(row)
    local s = ""
    for _, class in ipairs(CLASS) do s = s .. (CODE_ID[row[class]] or "n") end
    return s
end

-- Two characters a spell: its rank, then talent points (there are none here). ranks: [name] = rank
local function Ranks(names, slots, ranks)
    local s = ""
    for i = 1, slots do
        local rank = names[i] and ranks[names[i]]
        s = s .. (rank and ("%x0"):format(rank) or "nn")
    end
    return s
end

function S.Read(text)
    if type(text) ~= "string" or #text > 255 then return nil end
    if text == S.ASK then return { kind = "ask" } end
    if text:find("^CLEAR") then return { kind = "clear" } end
    local ranks, digits = text:match("^SELF ([%xn]+)@([%dn]*)$")
    if ranks then
        local can = ""
        for i, code in ipairs(CODE) do
            if ranks:sub(i * 2 - 1, i * 2 - 1):find("%x") then can = can .. code end
        end
        return { kind = "self", can = can, row = Row(digits) }
    end
    local name, class, code = text:match("^ASSIGN (.+) (%d+) (%d+)$")
    if name then
        class = CLASS[tonumber(class)]
        return class and { kind = "set", name = name, row = { [class] = Code(code) } } or nil
    end
    name, digits = text:match("^PASSIGN (.+)@([%dn]*)$")
    if name then return { kind = "set", name = name, row = Row(digits) } end
    name, code = text:match("^MASSIGN (.+) (%d+)$")
    if name then return { kind = "set", name = name, row = Row(code:rep(#CLASS):sub(1, #CLASS)) } end
    if text:find("^NASSIGN ") then
        local list = {}
        for item in text:sub(9):gmatch("[^@]+") do
            local giver, _, to, id = item:match("^(%S+) (%d+) (%S+) (%d+)$")
            if giver then list[#list + 1] = { (giver:gsub("_", " ")), (to:gsub("_", " ")), CODE[tonumber(id)] or false } end
        end
        return #list > 0 and { kind = "who", list = list } or nil
    end
    local aura
    name, aura = text:match("^AASSIGN (.+) (%d+)$")
    if name then return { kind = "aura", name = name, aura = AURA[tonumber(aura)] or false } end
    local free = text:match("^FREEASSIGN (%u+)")
    if free then return { kind = "free", on = free == "YES" } end
end

function S.Self(ranks, row) return "SELF " .. Ranks(CODE, SLOTS, ranks) .. "@" .. Digits(row) end
function S.Aura(ranks, aura) return "ASELF " .. Ranks(AURA, AURA_SLOTS, ranks) .. "@" .. (AURA_ID[aura] or 0) end
function S.Set(name, class, code) return ("ASSIGN %s %d %d"):format(name, CLASS_ID[class], CODE_ID[code] or 0) end
-- Symbols of Kings, and that only a leader may change ours. The rest is about cooldowns: not shared.
function S.State(symbols) return ("FREEASSIGN NO | SYMCOUNT %d | COOLDOWNS:n:n:n:n"):format(symbols) end
-- Exceptions, a few to a message. list: { { name, class, code | nil to take it back } }
function S.Who(me, list)
    local out, part = {}, {}
    local function Close()
        if #part > 0 then out[#out + 1] = "NASSIGN " .. table.concat(part, "@") end
        part = {}
    end
    for _, e in ipairs(list) do
        part[#part + 1] = ("%s %d %s %d"):format((me:gsub(" ", "_")), CLASS_ID[e[2]], (e[1]:gsub(" ", "_")), CODE_ID[e[3]] or 0)
        if #part == 3 then Close() end
    end
    Close()
    return out
end
