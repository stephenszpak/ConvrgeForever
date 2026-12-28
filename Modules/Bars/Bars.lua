-- Bars & Macros: what's on your action bars, and macros. This file is the module, its pages and
-- what the features share; the features are in the other files here, each made with
-- CF:NewFeature("bars", { page = ... }).
--
--   B.Action(slot)        { kind, id, sub } as GetActionInfo gives it, or nil when the slot is empty
--   B.Spells()            your spellbook: { { id, name, rank, icon, passive, low, slot }, ... };
--                         low = you know a higher rank
--   B.Base(id)            a spell's lowercase name, the same for every rank
--   B.Ready()             out of combat, nothing on the cursor and no macro window open: bars and
--                         macros may be changed now. Else nil and why, in words
--   B.When(key, fn)       runs fn as soon as B.Ready() (the last fn of a key wins)
--   B.FindMacro(name)     index, icon, body, whether it's this character's
--   B.WriteMacro(m)       makes or updates a macro of ours: m = { name, icon, body, char }. Returns
--                         "made", "same", "changed" | nil and "edited" (the player changed it, or it
--                         was never ours), "full", "long" or "busy". B.WriteMacro(m, true) takes over an edited one
--   B.ForgetMacro(name)   deletes one of ours, unless the player changed it
--
-- Macros are known by name, since the game renumbers them whenever one comes or goes. What we
-- wrote last is in db.macros[name] or char.macros[name]: a macro that says something else was
-- changed by the player and is left alone.

local _, CF = ...
local Plain = CF.Plain
local M = CF:NewModule("bars", {
    title = "Bars & Macros",
    short = "Saved action bars, unused spells and macros",
    description = "Save and load your action bars, find spells that are on no bar, macros that keep themselves up to date, and a macro library.",
    group = "character",
    offByDefault = true,
    defaults = { macros = {} },
    charDefaults = { macros = {} },
})
local B = {}
CF.Bars = B

M.pages = {}
for _, t in ipairs({
    { "sets", "Bar sets" },
    { "spells", "Spells" },
    { "macros", "Kept macros" },
    { "library", "Library" },
}) do
    M.pages[#M.pages + 1] = CF.FeaturePage("bars", { key = t[1], label = t[2] })
end

B.SLOTS = 180           -- action slots worth looking at; what isn't there reads as empty
B.MACRO_MAX = 255       -- letters in a macro
B.NAME_MAX = 16         -- and in its name

---------------------------------------------------------------------------
-- Bars and spells
---------------------------------------------------------------------------
function B.Action(slot)
    local kind, id, sub = GetActionInfo(slot)
    kind, id = Plain(kind), Plain(id)
    if kind then return { kind = kind, id = id, sub = Plain(sub) } end
end

function B.Base(id)
    local name = id and C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id))
    return name and name:lower() or nil
end

function B.Spells()
    local out, S = {}, C_SpellBook
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    local types = Enum and Enum.SpellBookItemType
    if not (S and S.GetNumSpellBookSkillLines and S.GetSpellBookSkillLineInfo and S.GetSpellBookItemInfo and bank and types) then return out end
    for line = 1, S.GetNumSpellBookSkillLines() or 0 do
        local info = S.GetSpellBookSkillLineInfo(line)
        for i = 1, info and info.numSpellBookItems or 0 do
            local slot = info.itemIndexOffset + i
            local item = S.GetSpellBookItemInfo(slot, bank)
            if item and item.itemType == types.Spell and item.name then
                out[#out + 1] = { id = item.actionID, name = item.name, rank = tonumber((item.subName or ""):match("%d+")), icon = item.iconID,
                    passive = item.isPassive, low = S.IsSpellBookItemLowRank and S.IsSpellBookItemLowRank(slot, bank) or false,
                    slot = slot, line = info.name, offSpec = item.isOffSpec }
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- When things may be changed
---------------------------------------------------------------------------
function B.Ready()
    if InCombatLockdown() then return nil, "not in combat" end
    if MacroFrame and MacroFrame:IsShown() then return nil, "close the macro window first" end
    if GetCursorInfo and GetCursorInfo() then return nil, "put down what's on your cursor first" end
    return true
end

local waiting, frame = {}, nil
function B.When(key, fn)
    if B.Ready() then waiting[key] = nil; return fn() end
    waiting[key] = fn
    if not frame then
        frame = CreateFrame("Frame")
        local since = 0
        frame:SetScript("OnUpdate", function(self, dt)
            since = since + dt
            if since < 0.5 then return end
            since = 0
            if not B.Ready() then return end
            local todo = waiting
            waiting = {}
            self:Hide()
            for k, f in pairs(todo) do CF.Try("bars." .. k, f) end
            if next(waiting) then self:Show() end
        end)
    end
    frame:Show()
end
function B.Forget(key) waiting[key] = nil end

---------------------------------------------------------------------------
-- Macros
---------------------------------------------------------------------------
local function Limits()
    local C = Constants and Constants.MacroConsts
    return C and C.MAX_ACCOUNT_MACROS or 120, C and C.MAX_CHARACTER_MACROS or 30
end
B.MacroLimits = Limits

-- This character's before the account's, or only one of them (char = true/false).
function B.FindMacro(name, char)
    local account, own = Limits()
    local nAccount, nChar = GetNumMacros()
    local function In(from, n)
        for i = from, from + (n or 0) - 1 do
            local got, icon, body = GetMacroInfo(i)
            if got == name then return i, icon, body or "", from > account end
        end
    end
    local i, icon, body, mine
    if char ~= false then i, icon, body, mine = In(account + 1, math.min(nChar or 0, own)) end
    if not i and char ~= true then i, icon, body, mine = In(1, math.min(nAccount or 0, account)) end
    return i, icon, body, mine
end

local function Ours(char) return char and M.char.macros or M.db.macros end
-- The game may trim or change line ends: only the text counts.
local function Same(a, b) return strtrim((a or ""):gsub("\r", "")) == strtrim((b or ""):gsub("\r", "")) end

function B.WriteMacro(m, takeOver)
    if not B.Ready() then return nil, "busy" end
    if #m.body > B.MACRO_MAX or #m.name > B.NAME_MAX then return nil, "long" end
    local char = m.char and true or false
    local ours = Ours(char)
    local index, _, body = B.FindMacro(m.name, char)
    if index then
        local mine = ours[m.name] ~= nil and Same(body, ours[m.name])
        if not mine and not takeOver then return nil, "edited" end
        if Same(body, m.body) and not m.newIcon then ours[m.name] = m.body return "same" end
        EditMacro(index, nil, m.icon, m.body)       -- nil: that part stays
        ours[m.name] = m.body
        return "changed"
    end
    local account, own = Limits()
    local nAccount, nChar = GetNumMacros()
    if char and (nChar or 0) >= own or not char and (nAccount or 0) >= account then return nil, "full" end
    if not CreateMacro(m.name, m.icon or 134400, m.body, char) then return nil, "full" end
    ours[m.name] = m.body
    return "made"
end

function B.ForgetMacro(name, char)
    if not B.Ready() then return nil, "busy" end
    char = char and true or false
    local ours = Ours(char)
    local index, _, body = B.FindMacro(name, char)
    if index and ours[name] and not Same(body, ours[name]) then return nil, "edited" end
    if index and ours[name] then DeleteMacro(index) end
    ours[name] = nil
    return true
end
