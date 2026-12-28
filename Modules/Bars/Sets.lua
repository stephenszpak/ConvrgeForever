-- Bars & Macros: action bar sets (page sets). Saves what's on your bars under a name and puts
-- it back later, on this character or another one of the class.
--
--   db.sets[i] = { id, name, class, by, t, level, pad, actions, macros, binds, owner }
--     actions[key] = { k = "spell", id, name, rank, top }    top: it was your highest rank
--                    { k = "item"|"mount"|"flyout"|"pet", id, name }, { k = "gear", name }
--                    { k = "macro", name, char, m }          m: its place in macros
--                    { k = "?" }                             can't be saved: that button is always left alone
--     macros[i] = { name, icon, body, char }                 the macros on those buttons
--     binds[command] = { key, key }
--     owner: the character whose bars it is, for the sets saved at logout
--   db.removedSets[i] = { set, t, why }                      the last few deleted or replaced
--   char.barBackups[i] = { snap, t, why, made, pending }     your bars before the last few loads, newest first
--   char.barPending = { group, slots = { [key] = action } }  spells to add once you know them
--
-- key is the action slot; the gamepad bars, which the game keeps in slots of their own, count
-- from 1001. Your two talent groups have bars of their own, so a backup remembers its group.
--
-- For Auto.lua:  S.Can(), S.Capture(how), S.Plan(set, how), S.Load(set, how, why), S.How(),
-- S.EXACT, S.Sig(snap), S.Get(id), S.Mine(), S.Words(result), S.Open(id)

local _, CF = ...
local B, W, Plain = CF.Bars, CF.W, CF.Plain
local M = CF.modules.bars
local S = {}
B.Sets = S

local PAD = 1000            -- keys above this are the gamepad's slots
local BACKUPS, REMOVED = 6, 5
local TAG = "CFB1"
local feature, win

local function Say(msg) CF.Print(msg, "Bar sets") end
local function List(t, key) t[key] = t[key] or {} return t[key] end
local function Class() local _, c = UnitClass("player") return Plain(c) end
local function Group()
    local I = C_SpecializationInfo
    return I and I.GetActiveSpecGroup and Plain(I.GetActiveSpecGroup()) or 1
end
S.Group = Group

---------------------------------------------------------------------------
-- Is the world there, and the spellbook read?
---------------------------------------------------------------------------
local loading, entered, lastCount, countAt = false, nil, nil, 0
CF.On("LOADING_SCREEN_ENABLED", function() loading = true end)
CF.On("LOADING_SCREEN_DISABLED", function() loading = false end)
CF.On("PLAYER_LEAVING_WORLD", function() loading = true end)
CF.On("PLAYER_ENTERING_WORLD", function() loading, entered = false, GetTime() end)

-- For a while after a loading screen the book must also have stopped growing: a spell
-- that isn't in it yet would count as one you don't know.
function S.Loaded()
    if loading or not entered then return false end
    local n, now = #B.Spells(), GetTime()
    if n ~= lastCount then lastCount, countAt = n, now end
    if n == 0 then return false end
    return now - entered >= 15 or now - math.max(entered, countAt) >= 2
end

-- May bars be changed right now? Else nil and why, in words.
function S.Can()
    if not S.Loaded() then return nil, "your spells are still loading, try again in a moment" end
    return B.Ready()
end

---------------------------------------------------------------------------
-- Slots
---------------------------------------------------------------------------
-- The bars of vehicles and the like, and the totem bar, aren't ours to fill.
local function SpecialPages()
    local out = {}
    for _, name in ipairs({ "GetVehicleBarIndex", "GetOverrideBarIndex", "GetTempShapeshiftBarIndex", "GetExtraBarIndex", "GetMultiCastBarIndex" }) do
        local kind, page = CF.Read(C_ActionBar and C_ActionBar[name])
        if kind == "value" then out[page] = true end
    end
    return out
end

local function FirstPad()
    local G = C_GamepadUI
    local kind, first = CF.Read(G and G.IsValidGamepadActionStorageSlotIndex and G.GetFirstGamepadActionStorageSlotIndex)
    return kind == "value" and type(first) == "number" and first > B.SLOTS and first or nil
end

-- Every key there is on this client, in order, and how many of them are the gamepad's.
local function Keys()
    local out, skip, first, pad = {}, SpecialPages(), FirstPad(), 0
    for slot = 1, B.SLOTS do
        if not skip[math.floor((slot - 1) / 12) + 1] then out[#out + 1] = slot end
    end
    while first and pad < 500 do
        local kind, ok = CF.Read(C_GamepadUI.IsValidGamepadActionStorageSlotIndex, first + pad)
        if kind ~= "value" or not ok then break end
        pad = pad + 1
        out[#out + 1] = PAD + pad
    end
    return out, pad
end

local function Slot(key)
    if key <= B.SLOTS then return key end
    local first = FirstPad()
    return first and first + key - PAD - 1
end

local BAR = { [1] = "Action Bar 1", [2] = "Action Bar 1, page 2", [6] = "Action Bar 2", [5] = "Action Bar 3", [3] = "Action Bar 4",
    [4] = "Action Bar 5", [13] = "Action Bar 6", [14] = "Action Bar 7", [15] = "Action Bar 8" }
local ORDER = { 1, 2, 6, 5, 3, 4, 13, 14, 15, 7, 8, 9, 10, 11, 12 }
local function Where(key)
    if key > PAD then return "Gamepad bars", key - PAD end
    local page = math.floor((key - 1) / 12) + 1
    return BAR[page] or page <= 10 and ("Stance or form bar %d"):format(page - 6) or ("Bar page %d"):format(page), (key - 1) % 12 + 1
end

local function InOrder(keys)
    local rank = {}
    for i, page in ipairs(ORDER) do rank[page] = i end
    local function N(k) return k > PAD and 1e6 + k or rank[math.floor((k - 1) / 12) + 1] * 100 + (k - 1) % 12 end
    table.sort(keys, function(a, b) return N(a) < N(b) end)
    return keys
end

---------------------------------------------------------------------------
-- What you know and have
---------------------------------------------------------------------------
local function SpellName(id)
    return C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(id)) or nil
end

local function Book()
    local book = { id = {}, name = {} }
    for _, s in ipairs(B.Spells()) do
        if not s.offSpec and not s.passive then
            local name = s.name:lower()
            if not s.rank and C_Spell.GetSpellSubtext then
                s.rank = tonumber((Plain(C_Spell.GetSpellSubtext(s.id)) or ""):match("%d+"))
            end
            book.id[s.id] = s
            book.name[name] = book.name[name] or {}
            table.insert(book.name[name], s)
        end
    end
    return book
end

local function Macros()
    local out = {}
    local account = B.MacroLimits()
    local nAccount, nChar = GetNumMacros()
    for i = 1, (nAccount or 0) + (nChar or 0) do
        local index = i <= (nAccount or 0) and i or account + i - nAccount
        local name, icon, body = GetMacroInfo(index)
        if name then out[#out + 1] = { index = index, name = name, icon = icon, body = body or "", char = index > account } end
    end
    return out
end

local function Clean(s) return strtrim((s or ""):gsub("\r", "")) end
local function Narrow(list, test)
    local out = {}
    for _, m in ipairs(list) do if test(m) then out[#out + 1] = m end end
    return #out > 0 and out or list
end
-- One of several macros: any will do when they all say the same.
local function Only(list)
    for _, m in ipairs(list) do if Clean(m.body) ~= Clean(list[1].body) then return nil end end
    return list[1]
end

-- The macro a set means: by name, and by its text and place when several share the name.
-- Returns it, or nil and "none" or "twins".
local function PickMacro(macros, want, body)
    local list = {}
    for _, m in ipairs(macros) do if m.name == want.name then list[#list + 1] = m end end
    if #list == 0 then return nil, "none" end
    if body then list = Narrow(list, function(m) return Clean(m.body) == Clean(body) end) end
    list = Narrow(list, function(m) return m.char == (want.char or false) end)
    local m = Only(list)
    return m, not m and "twins" or nil
end

---------------------------------------------------------------------------
-- Reading a button
---------------------------------------------------------------------------
local function Look() return { book = Book(), macros = Macros() } end

local function ActionBar(name, slot)
    local kind, v = CF.Read(C_ActionBar and C_ActionBar[name] or _G[name], slot)
    return kind, v
end

-- A macro's number in GetActionInfo can be the spell it casts instead, so it's known by the
-- name on the button.
local function ReadMacro(slot, a, macros)
    local _, name = ActionBar("GetActionText", slot)
    local list = {}
    for _, m in ipairs(macros) do if m.name == name then list[#list + 1] = m end end
    if #list == 0 then return { k = "?" } end
    if #list > 1 and (a.sub == nil or a.sub == "") then
        list = Narrow(list, function(m) return m.index == a.id end)
    end
    if #list > 1 and not Only(list) then
        local _, icon = ActionBar("GetActionTexture", slot)
        list = Narrow(list, function(m) return m.icon == icon end)
    end
    local m = Only(list)
    if not m then return { k = "?", name = "macro " .. name } end
    return { k = "macro", name = m.name, char = m.char, body = m.body, icon = m.icon }
end

-- nil only when the button is empty for sure.
local function ReadSlot(key, look)
    local slot = Slot(key)
    if not slot then return { k = "?" } end
    local a = B.Action(slot)
    if not a then
        local kind, has = ActionBar("HasAction", slot)
        if kind == "hidden" or has == true then return { k = "?" } end
        return nil
    end
    if a.kind == "macro" then return ReadMacro(slot, a, look.macros) end
    if a.kind == "equipmentset" then
        local name = a.id
        if type(name) == "number" and C_EquipmentSet and C_EquipmentSet.GetEquipmentSetInfo then name = Plain((C_EquipmentSet.GetEquipmentSetInfo(name))) end
        return type(name) == "string" and { k = "gear", name = name } or { k = "?" }
    end
    if type(a.id) ~= "number" then return { k = "?" } end
    if a.kind == "spell" then
        if a.sub == "assistedcombat" then return { k = "?" } end
        if a.sub == "pet" then return { k = "pet", id = a.id, name = SpellName(a.id) } end
        local s = look.book.id[a.id]
        local rank = s and s.rank or C_Spell.GetSpellSubtext and tonumber((Plain(C_Spell.GetSpellSubtext(a.id)) or ""):match("%d+")) or nil
        return { k = "spell", id = a.id, name = SpellName(a.id) or s and s.name, rank = rank, top = s and not s.low or nil }
    end
    if a.kind == "item" then return { k = "item", id = a.id, name = Plain(C_Item.GetItemNameByID(a.id)) } end
    if a.kind == "summonmount" then return { k = "mount", id = a.id } end
    if a.kind == "flyout" then
        local kind, name = CF.Read(GetFlyoutInfo or C_Flyout and C_Flyout.GetFlyoutInfo, a.id)
        return { k = "flyout", id = a.id, name = kind == "value" and type(name) == "string" and name or nil }
    end
    return { k = "?" }
end

local function Label(a)
    if a.k == "spell" or a.k == "pet" then
        return (SpellName(a.id) or a.name or "spell " .. a.id) .. (a.rank and (" (Rank %d)"):format(a.rank) or "")
    elseif a.k == "item" then return Plain(C_Item.GetItemNameByID(a.id)) or a.name or "item " .. a.id
    elseif a.k == "macro" then return "macro " .. a.name
    elseif a.k == "gear" then return "gear set " .. a.name
    elseif a.k == "mount" then return "a mount"
    elseif a.k == "flyout" then return a.name or "a spell menu" end
    return a.name or "something that can't be saved"
end

---------------------------------------------------------------------------
-- Key bindings
---------------------------------------------------------------------------
local function Binds()
    local out = {}
    for i = 1, GetNumBindings and GetNumBindings() or 0 do
        local command, _, k1, k2 = GetBinding(i)
        command = Plain(command)
        if type(command) == "string" and not command:find("^HEADER") then out[command] = { Plain(k1) or Plain(k2), Plain(k1) and Plain(k2) } end
    end
    return out
end

local function Context(command)
    local C = C_KeyBindings
    return C and C.GetBindingContextForAction and C.GetBindingContextForAction(command) or nil
end

-- The commands whose keys would change. The game menu always keeps a key.
local function BindChanges(want)
    local out, now = {}, Binds()
    for command, keys in pairs(want or {}) do
        local have = now[command]
        if have and (have[1] ~= keys[1] or have[2] ~= keys[2]) and not (command == "TOGGLEGAMEMENU" and not keys[1]) then
            out[#out + 1] = { command = command, want = keys, have = have }
        end
    end
    table.sort(out, function(a, b) return a.command < b.command end)
    return out
end

-- What every key about to be touched does now, for commands that aren't in the game's list.
local function KeysNow(changes)
    local out = {}
    for _, c in ipairs(changes) do
        for _, key in ipairs(c.want) do
            local now = GetBindingAction and Plain(GetBindingAction(key, false, Context(c.command)))
            if now and now ~= "" then out[key] = now end
        end
    end
    return out
end

local function SetBinds(changes, keys)
    local failed = 0
    for _, c in ipairs(changes) do
        for i = 1, 2 do if c.have[i] then SetBinding(c.have[i], nil, Context(c.command)) end end
    end
    for _, c in ipairs(changes) do
        for i = 1, 2 do if c.want[i] and not SetBinding(c.want[i], c.command, Context(c.command)) then failed = failed + 1 end end
    end
    for key, command in pairs(keys or {}) do
        if (Plain(GetBindingAction(key)) or "") == "" then SetBinding(key, command, Context(command)) end
    end
    SaveBindings(GetCurrentBindingSet())
    return failed
end

local function BindName(command) return Plain(_G["BINDING_NAME_" .. command]) or command end

---------------------------------------------------------------------------
-- Your bars as they are
---------------------------------------------------------------------------
-- how: { macros = bool, binds = bool }. Also returns how many buttons hold something, and
-- the ones that can't be saved.
function S.Capture(how)
    local look, keys, pad = Look(), Keys()
    local snap = { actions = {}, pad = pad, t = time(), class = Class(), level = Plain(UnitLevel("player")), group = Group() }
    local n, unsaved, at = 0, {}, {}
    if how.macros then snap.macros = {} end
    for _, key in ipairs(keys) do
        local a = ReadSlot(key, look)
        if a then
            n = n + 1
            if a.k == "?" then unsaved[#unsaved + 1] = key end
            if a.k == "macro" then
                local id = a.name .. (a.char and "\1" or "\2") .. a.body
                if snap.macros and not at[id] then
                    snap.macros[#snap.macros + 1] = { name = a.name, icon = a.icon, body = a.body, char = a.char }
                    at[id] = #snap.macros
                end
                a = { k = "macro", name = a.name, char = a.char, m = at[id] }
            end
            snap.actions[key] = a
        end
    end
    if how.binds then snap.binds = Binds() end
    return snap, n, unsaved
end

-- The same text for the same buttons, whatever numbers the macros have.
function S.Sig(snap)
    local keys, out = {}, {}
    for key in pairs(snap.actions) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local a = snap.actions[key]
        out[#out + 1] = key .. a.k .. tostring(a.id or a.name or "")
    end
    return table.concat(out, ";")
end

---------------------------------------------------------------------------
-- What an action in a set comes to on this character
---------------------------------------------------------------------------
local function Best(list, most)
    local best
    for _, s in ipairs(list) do
        if not most or (s.rank or 0) <= most then
            if not best then best = s
            elseif (s.rank or 0) ~= (best.rank or 0) then if (s.rank or 0) > (best.rank or 0) then best = s end
            elseif (best.low and not s.low) or (best.low == s.low and s.id > best.id) then best = s end
        end
    end
    return best
end

local function BookEntry(kind, id, bank)
    local C, types, banks = C_SpellBook, Enum.SpellBookItemType, Enum.SpellBookSpellBank
    if bank == "Pet" then
        local n = C.HasPetSpells and Plain(C.HasPetSpells()) or 0
        for i = 1, n do
            local item = C.GetSpellBookItemInfo(i, banks.Pet)
            if item and (Plain(item.spellID) == id or Plain(item.actionID) == id) then return i, banks.Pet end
        end
        return
    end
    for line = 1, C.GetNumSpellBookSkillLines() or 0 do
        local info = C.GetSpellBookSkillLineInfo(line)
        for i = 1, info and info.numSpellBookItems or 0 do
            local item = C.GetSpellBookItemInfo(info.itemIndexOffset + i, banks.Player)
            if item and item.itemType == types[kind] and item.actionID == id then return info.itemIndexOffset + i, banks.Player end
        end
    end
end

-- Returns a target ({ k, id, name, ... }), or nil, why in words, and whether it can come later.
local function Resolve(want, set, how, look)
    if want.k == "spell" then
        local s = look.book.id[want.id]
        local list = look.book.name[B.Base(want.id) or (want.name or ""):lower()]
        if list and (how.ranks == "ALL" or how.ranks == "SMART" and want.top) then
            s = Best(list)
        elseif not s and list then
            s = want.rank and Best(list, want.rank) or Best(list)
        end
        if s then return { k = "spell", id = s.id, name = s.name, rank = s.rank, slot = s.slot, bank = Enum.SpellBookSpellBank.Player } end
        local kind, known = CF.Read(C_SpellBook and C_SpellBook.IsSpellKnown, want.id)
        if kind == "value" and known == true then return { k = "spell", id = want.id, name = want.name } end
        return nil, "you don't know it yet", true
    elseif want.k == "item" then
        if C_Item.DoesItemExistByID and not C_Item.DoesItemExistByID(want.id) then return nil, "there's no such item" end
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(want.id) end
        return { k = "item", id = want.id }
    elseif want.k == "macro" then
        local saved = set.macros and set.macros[want.m]
        local m, why = PickMacro(look.macros, want, saved and saved.body)
        if m then
            return { k = "macro", name = m.name, char = m.char, body = m.body, differs = saved and Clean(saved.body) ~= Clean(m.body) }
        elseif why == "twins" then
            return nil, "you have several macros with that name"
        elseif not (saved and how.macros) then
            return nil, "you have no macro with that name"
        end
        return { k = "macro", name = saved.name, char = saved.char or false, body = saved.body, make = saved }
    elseif want.k == "gear" then
        for _, id in ipairs(C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs and C_EquipmentSet.GetEquipmentSetIDs() or {}) do
            if Plain((C_EquipmentSet.GetEquipmentSetInfo(id))) == want.name then return { k = "gear", id = id, name = want.name } end
        end
        return nil, "you have no gear set with that name"
    elseif want.k == "mount" then
        local J = C_MountJournal
        if not (J and J.GetMountInfoByID) then return nil, "mounts can't be placed here" end
        local _, spell, _, _, _, _, _, _, _, _, have = J.GetMountInfoByID(want.id)
        if not Plain(spell) or Plain(have) == false then return nil, "you don't have it" end
        return { k = "mount", id = want.id, spell = spell }
    elseif want.k == "flyout" or want.k == "pet" then
        local slot, bank
        if want.k == "pet" then slot, bank = BookEntry(nil, want.id, "Pet") else slot, bank = BookEntry("Flyout", want.id) end
        if not slot then return nil, want.k == "pet" and "your pet isn't here or doesn't know it" or "you don't have it" end
        return { k = want.k, id = want.id, name = want.name, slot = slot, bank = bank }
    end
    return nil, "it can't be placed"
end

local function Same(have, t)
    if not have or have.k ~= t.k then return false end
    if t.k == "macro" then return have.name == t.name and have.char == t.char and Clean(have.body) == Clean(t.body) end
    if t.k == "gear" then return have.name == t.name end
    return have.id == t.id
end

---------------------------------------------------------------------------
-- What loading a set would do
---------------------------------------------------------------------------
S.EXACT = { exact = true, ranks = "SAME", clear = true, macros = true }     -- for backups: exactly as it was

function S.How()
    local f = feature
    return { ranks = f:Opt("ranks") or "SMART", clear = f:Opt("clear") ~= false, macros = f:Opt("macros") ~= false,
        binds = f:Opt("binds") == true, fill = f:Opt("fill") ~= false }
end

-- { place = { { key, target, want } }, clear = { { key, have } }, left = { { key, want, why, later } },
--   later = { [key] = want }, make = { macros }, binds = changes, unknown, differs = { [name] = true }, n }
function S.Plan(set, how)
    local look = Look()
    local keys, pad = Keys()
    local p = { place = {}, clear = {}, left = {}, later = {}, make = {}, binds = {}, differs = {}, unknown = 0 }
    local account, own = B.MacroLimits()
    local nAccount, nChar = GetNumMacros()
    local room = { [false] = account - (nAccount or 0), [true] = own - (nChar or 0) }
    local making = {}
    p.shorter = (set.pad or 0) > pad
    for _, key in ipairs(InOrder(keys)) do
        local want, have = set.actions[key], ReadSlot(key, look)
        local function Leave(why, later)
            p.left[#p.left + 1] = { key = key, want = want, why = why, later = later }
            if later then p.later[key] = want end
        end
        if key > PAD and key - PAD > (set.pad or 0) then
            -- the set knows nothing about this one
        elseif not want then
            if have and have.k ~= "?" and how.clear then p.clear[#p.clear + 1] = { key = key, have = have } end
        elseif want.k == "?" then
            p.unknown = p.unknown + 1
        else
            local t, why, later = Resolve(want, set, how, look)
            if t and t.differs then p.differs[t.name] = true end
            if not t then
                Leave(why, later)
            elseif not Same(have, t) then
                if have and have.k == "?" then
                    Leave("what's there now can't be saved first, so it stays")
                elseif t.make and not making[t.make] and room[t.char] <= 0 then
                    Leave("there's no room for another macro")
                else
                    if t.make and not making[t.make] then
                        making[t.make] = true
                        room[t.char] = room[t.char] - 1
                        p.make[#p.make + 1] = t.make
                    end
                    p.place[#p.place + 1] = { key = key, target = t, want = want }
                end
            end
        end
    end
    if set.binds and (how.binds or how.exact) then p.binds = BindChanges(set.binds) end
    p.n = #p.place + #p.clear + #p.binds
    return p
end

-- "Action Bar 1: 1 Fireball, 2 Frostbolt" lines
local function ByBar(list, text)
    local out, bars = {}, {}
    for _, e in ipairs(list) do
        local bar, n = Where(e.key)
        if not bars[bar] then
            bars[bar] = {}
            out[#out + 1] = { bar, bars[bar] }
        end
        table.insert(bars[bar], n .. " " .. text(e))
    end
    for i, e in ipairs(out) do out[i] = "   " .. e[1] .. ": " .. table.concat(e[2], ", ") end
    return table.concat(out, "\n")
end

local function Count(n, one, many) return n == 1 and "1 " .. one or n .. " " .. (many or one .. "s") end

function S.Preview(p)
    local out = {}
    local function Add(...) for _, s in ipairs({ ... }) do out[#out + 1] = s end end
    if p.n == 0 then Add(W.C(W.GREEN, #p.left == 0 and "Your bars already look like this." or "Nothing to change right now.")) end
    if #p.place > 0 then Add(W.C(W.YELLOW, Count(#p.place, "button") .. " will change:"), ByBar(p.place, function(e) return Label(e.target) end)) end
    if #p.clear > 0 then Add(W.C(W.YELLOW, Count(#p.clear, "button") .. " will be emptied:"), ByBar(p.clear, function(e) return Label(e.have) end)) end
    if #p.make > 0 then
        local names = {}
        for _, m in ipairs(p.make) do names[#names + 1] = m.name end
        Add(W.C(W.YELLOW, Count(#p.make, "macro") .. " will be made:"), "   " .. table.concat(names, ", "))
    end
    if #p.binds > 0 then
        Add(W.C(W.YELLOW, "Keys that will change") .. ((GetCurrentBindingSet and GetCurrentBindingSet() == 1) and " (for all your characters without their own):" or ":"))
        for _, c in ipairs(p.binds) do Add(("   %s: %s instead of %s"):format(BindName(c.command), S.KeyText(c.want), S.KeyText(c.have))) end
    end
    if #p.left > 0 then
        Add(W.C(W.RED, Count(#p.left, "button") .. " can't be filled and will stay as is:"),
            ByBar(p.left, function(e) return Label(e.want) .. " (" .. e.why .. ")" end))
    end
    if next(p.differs) then
        local names = {}
        for name in pairs(p.differs) do names[#names + 1] = name end
        table.sort(names)
        Add("Yours say something else than the set's, and yours are used: macro " .. table.concat(names, ", ") .. ".")
    end
    if p.unknown > 0 then Add(Count(p.unknown, "button") .. " held something that can't be saved, and will stay as is.") end
    if p.shorter then Add("The gamepad bars in this set aren't there on this client.") end
    return table.concat(out, "\n")
end
function S.KeyText(keys)
    if not keys[1] then return "no key" end
    return keys[2] and keys[1] .. " and " .. keys[2] or keys[1]
end

---------------------------------------------------------------------------
-- Doing it
---------------------------------------------------------------------------
local function Holds(t)
    local kind, a, _, c, d = GetCursorInfo()
    kind, a, c, d = Plain(kind), Plain(a), Plain(c), Plain(d)
    if t.k == "spell" then return kind == "spell" and (c == t.id or d == t.id)
    elseif t.k == "pet" then return kind == "petaction" and a == t.id or kind == "spell" and c == t.id
    elseif t.k == "item" then return kind == "item" and a == t.id
    elseif t.k == "macro" then
        if kind ~= "macro" then return false end
        local name, _, body = GetMacroInfo(a)
        return name == t.name and Clean(body) == Clean(t.body)
    elseif t.k == "gear" then return kind == "equipmentset" and (a == t.name or a == t.id)
    elseif t.k == "mount" then return kind == "mount" or kind == "spell" and c == t.spell
    elseif t.k == "flyout" then return kind == "flyout" end
end

local function PickUp(t)
    if t.k == "macro" then
        local m = PickMacro(Macros(), t, t.body)       -- looked up each time: numbers change
        if m then PickupMacro(m.index) end
    elseif t.k == "item" then C_Item.PickupItem(t.id)
    elseif t.k == "gear" then C_EquipmentSet.PickupEquipmentSet(t.id)
    elseif t.k == "mount" then C_Spell.PickupSpell(t.spell)
    elseif t.slot then C_SpellBook.PickupSpellBookItem(t.slot, t.bank)
    else C_Spell.PickupSpell(t.id) end
end

-- Puts one thing on one button. Whatever happens, the cursor is empty afterwards.
local function Put(key, t, look)
    ClearCursor()
    local ok = pcall(PickUp, t)
    local why
    if not ok or not Holds(t) then
        why = "the game didn't hand it over"
    else
        ok = pcall(PlaceAction, Slot(key))
        ClearCursor()
        if not ok or not Same(ReadSlot(key, look), t) then why = "the game didn't take it" end
    end
    ClearCursor()
    return why == nil, why
end

local function Empty(key)
    ClearCursor()
    local ok = pcall(PickupAction, Slot(key))
    ClearCursor()
    return ok and ReadSlot(key, { book = { id = {}, name = {} }, macros = {} }) == nil
end

function S.Backups() return List(M.char, "barBackups") end

local function PushBackup(b)
    local list = S.Backups()
    -- The same bars twice would only push older ones out.
    if list[1] and not b.snap.binds and not next(b.made) and S.Sig(list[1].snap) == S.Sig(b.snap) and list[1].snap.group == b.snap.group then
        table.remove(list, 1)
    end
    table.insert(list, 1, b)
    while #list > BACKUPS do table.remove(list) end
end
S.PushBackup = PushBackup

-- Loads a set (or a backup). why: what the backup made first is called, "before ...".
-- Returns { n = buttons changed, failed = { { key, want, why } }, plan }, or nil and why not.
-- It all happens in one go, so neither combat nor a loading screen can come in between.
function S.Load(set, how, why)
    local can, reason = S.Can()
    if not can then return nil, reason end
    if set.class and set.class ~= Class() then return nil, "it's for another class" end
    if how.exact and set.group and set.group ~= Group() then
        return nil, "those are the bars of your other talents, switch to them first"
    end
    local p = S.Plan(set, how)
    local r = { n = 0, failed = {}, plan = p }
    local function Fail(key, want, reason2) r.failed[#r.failed + 1] = { key = key, want = want, why = reason2 } end
    for _, e in ipairs(p.left) do Fail(e.key, e.want, e.why) end
    if p.n > 0 then
        local b = { snap = S.Capture({ macros = true, binds = #p.binds > 0 }), t = time(), why = why, made = {}, pending = M.char.barPending }
        if #p.binds > 0 then b.snap.keys = KeysNow(p.binds) end
        PushBackup(b)
        for _, m in ipairs(p.make) do
            local ok, done = pcall(B.WriteMacro, { name = m.name, icon = m.icon, body = m.body, char = m.char })
            if ok and done == "made" then b.made[#b.made + 1] = { name = m.name, char = m.char } end
        end
        local look = Look()             -- the new macros are in it
        for _, e in ipairs(p.place) do
            local ok, bad = Put(e.key, e.target, look)
            if ok then r.n = r.n + 1 else Fail(e.key, e.want, bad) end
        end
        for _, e in ipairs(p.clear) do
            if Empty(e.key) then r.n = r.n + 1 else Fail(e.key, e.have, "it couldn't be taken off") end
        end
        if #p.binds > 0 then
            local ok, bad = CF.Try("key bindings", SetBinds, p.binds, set.keys)
            if not ok then pcall(LoadBindings, GetCurrentBindingSet()) end      -- nothing was saved: back to what was
            r.binds, r.badBinds = #p.binds, ok and bad or #p.binds
        end
        r.backup = b
    end
    M.char.barPending = how.fill and next(p.later) and { group = Group(), slots = CF.DeepCopy(p.later) } or nil
    S.Changed()
    return r
end

-- A result in one or two sentences.
function S.Words(r)
    local out = { r.n == 0 and not r.binds and "nothing had to change" or Count(r.n, "button") .. " changed" }
    if r.binds then out[1] = out[1] .. ", " .. Count(r.binds, "key binding") .. " too" end
    if (r.badBinds or 0) > 0 then out[#out + 1] = Count(r.badBinds, "key") .. " couldn't be set" end
    if #r.failed > 0 then
        local names, seen = {}, {}
        for _, e in ipairs(r.failed) do
            local text = Label(e.want) .. " (" .. e.why .. ")"
            if not seen[text] then seen[text] = true; names[#names + 1] = text end
        end
        local more = #names - 5
        out[#out + 1] = "left alone: " .. table.concat(names, ", ", 1, math.min(5, #names)) .. (more > 0 and (" and %d more"):format(more) or "")
    end
    if M.char.barPending then out[#out + 1] = "spells you learn later fill their button if it's still empty" end
    return table.concat(out, ". ") .. "."
end

-- This character's macros that a load made go again with it, unless they're in use or were
-- changed. The ones every character has stay: another one may have them on its bars.
function S.Tidy(made)
    local used = {}
    for _, a in pairs(S.Capture({}).actions) do if a.k == "macro" then used[a.name] = true end end
    for _, m in ipairs(made or {}) do if m.char and not used[m.name] then B.ForgetMacro(m.name, m.char) end end
end

-- Puts a backup back. It gives its place in the list to the bars you have now, so doing it
-- again goes back once more.
function S.Restore(b)
    local list = S.Backups()
    local at
    for i, x in ipairs(list) do if x == b then at = i end end
    if not at then return nil, "it's not there any more" end
    local can, why = S.Can()
    if not can then return nil, why end
    if b.snap.group and b.snap.group ~= Group() then return nil, "those are the bars of your other talents, switch to them first" end
    table.remove(list, at)
    local r
    r, why = S.Load(b.snap, S.EXACT, "before putting earlier bars back")
    if not r or #r.failed > 0 or (r.badBinds or 0) > 0 then
        table.insert(list, math.min(#list + 1, r and 2 or at), b)   -- not all of it is back: keep it
        while #list > BACKUPS do table.remove(list) end
        if not r then return nil, why end
    end
    M.char.barPending = b.pending
    S.Tidy(b.made)
    S.Changed()
    return r
end

function S.Undo()
    local b = S.Backups()[1]
    if not b then return nil, "there's nothing to undo" end
    return S.Restore(b)
end

---------------------------------------------------------------------------
-- The sets
---------------------------------------------------------------------------
local function Sets() return List(M.db, "sets") end

function S.Mine()
    local out, class = {}, Class()
    for _, s in ipairs(Sets()) do if s.class == class then out[#out + 1] = s end end
    table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
    return out
end
function S.Get(id)
    for _, s in ipairs(Sets()) do if s.id == id and s.class == Class() then return s end end
end
local function Named(name, class)
    for _, s in ipairs(Sets()) do if s.class == (class or Class()) and s.name:lower() == name:lower() then return s end end
end
S.Named = Named

local function CleanName(name)
    name = strtrim(type(name) == "string" and name:gsub("[|%c]", "") or "")
    if #name > 40 then name = strtrim((name:sub(1, 40):gsub("[\192-\255][\128-\191]*$", ""))) end
    return name ~= "" and name or nil
end
local function FreeName(name, class)
    local base, n = name, 2
    while Named(name, class) do name = base .. " " .. n; n = n + 1 end
    return name
end

local function Keep(set, why)
    local list = List(M.db, "removedSets")
    table.insert(list, 1, { set = set, t = time(), why = why })
    while #list > REMOVED do table.remove(list) end
end

local function AddSet(set)
    M.db.nextSet = (M.db.nextSet or 0) + 1
    set.id = M.db.nextSet
    table.insert(Sets(), set)
    return set
end

-- Writes the bars in snap to a set, a new one or `old`, which is kept among the removed ones.
local function Store(name, snap, old)
    snap.group = nil
    snap.name, snap.by = name, CF.PlayerName()
    if not old then return AddSet(snap) end
    snap.id, snap.owner = old.id, old.owner
    for i, s in ipairs(Sets()) do if s == old then Sets()[i] = snap end end
    return snap
end

-- replace: a set of that name may be replaced. Returns the set, or nil and why ("taken" when it needs asking).
function S.Save(name, replace)
    name = CleanName(name)
    if not name then return nil, "give it a name first" end
    if not S.Loaded() then return nil, "your spells are still loading, try again in a moment" end
    if InCombatLockdown() then return nil, "not in combat" end
    local old = Named(name)
    if old and not replace then return nil, "taken" end
    local how = S.How()
    local snap, n, unsaved = S.Capture(how)
    if n == 0 then return nil, "your bars are empty" end
    if old then Keep(CF.DeepCopy(old), "replaced") end
    local set = Store(name, snap, old)
    if old then set.owner = nil end                 -- saved by hand now: logging out leaves it alone
    S.Changed()
    return set, n, unsaved
end

function S.Rename(set, name)
    name = CleanName(name)
    if not name then return nil, "give it a name first" end
    local other = Named(name, set.class)
    if other and other ~= set then return nil, "there's already a set with that name" end
    set.name, set.owner = name, nil
    S.Changed()
    return true
end

function S.Delete(set)
    for i, s in ipairs(Sets()) do
        if s == set then
            table.remove(Sets(), i)
            Keep(set, "deleted")
            break
        end
    end
    S.Changed()
end

local function GetBack(r)
    local list = List(M.db, "removedSets")
    for i, x in ipairs(list) do if x == r then table.remove(list, i) break end end
    r.set.name = FreeName(r.set.name, r.set.class)
    r.set.owner = nil
    local taken
    for _, s in ipairs(Sets()) do if s.id == r.set.id then taken = true end end
    if taken then AddSet(r.set) else table.insert(Sets(), r.set) end
    S.Changed()
    return r.set
end

---------------------------------------------------------------------------
-- As text
---------------------------------------------------------------------------
function S.Export(set)
    return CF.Profiles.Pack(TAG, { name = set.name, class = set.class, level = set.level, pad = set.pad,
        actions = set.actions, macros = set.macros, binds = set.binds })
end

local function Whole(v, from, to) return type(v) == "number" and v % 1 == 0 and v >= from and v <= to end
local function Text(v, most) return type(v) == "string" and #v <= most and not v:find("[%c|]") and v or nil end

-- Somebody else's text: only what we know, of the right type and size, is taken over.
-- Returns the set, how many things were left out; or nil and why.
function S.Read(text)
    local t, why = CF.Profiles.Unpack(TAG, text)
    if why == "kind" then return nil, "That isn't a bar set." end
    if not t or type(t.actions) ~= "table" or not (Text(t.class, 20) and t.class:find("^%u+$")) then
        return nil, "The text is damaged or cut off. Copy all of it and try again."
    end
    local set, out = { name = CleanName(t.name) or "Imported", class = t.class, t = time(), actions = {}, shared = true }, 0
    set.level = Whole(t.level, 1, 100) and t.level or nil
    set.pad = Whole(t.pad, 0, 500) and t.pad or 0
    local at = {}
    if type(t.macros) == "table" then
        set.macros = {}
        for i, m in pairs(t.macros) do
            local fine = Whole(i, 1, 200) and type(m) == "table" and Text(m.name, B.NAME_MAX) and m.name ~= ""
                and type(m.body) == "string" and #m.body <= B.MACRO_MAX and not m.body:gsub("[\r\n\t]", ""):find("%c")
            if fine then
                set.macros[#set.macros + 1] = { name = m.name, body = m.body, icon = Whole(m.icon, 1, 1e9) and m.icon or 134400, char = m.char == true }
                at[i] = #set.macros
            else out = out + 1 end
        end
    end
    for key, a in pairs(t.actions) do
        local k = type(a) == "table" and a.k
        local new
        if not (Whole(key, 1, B.SLOTS) or Whole(key, PAD + 1, PAD + set.pad)) then k = nil end
        if k == "?" then new = { k = "?" }
        elseif k == "spell" or k == "item" or k == "mount" or k == "flyout" or k == "pet" then
            if Whole(a.id, 1, 4294967295) then
                new = { k = k, id = a.id, name = Text(a.name, 100), rank = Whole(a.rank, 1, 99) and a.rank or nil, top = a.top == true or nil }
            end
        elseif k == "gear" and Text(a.name, 60) then new = { k = k, name = a.name }
        elseif k == "macro" and Text(a.name, B.NAME_MAX) and a.name ~= "" then new = { k = k, name = a.name, char = a.char == true, m = at[a.m or 0] } end
        if new then set.actions[key] = new else out = out + 1 end
    end
    if type(t.binds) == "table" then
        set.binds = {}
        for command, keys in pairs(t.binds) do
            local k1, k2 = type(keys) == "table" and keys[1] or nil, type(keys) == "table" and keys[2] or nil
            local function Key(k) return k == nil or (Text(k, 40) and k ~= "" and not k:find("%s")) end
            if Text(command, 100) and type(keys) == "table" and Key(k1) and Key(k2) then set.binds[command] = { k1 or k2, k1 and k2 }
            else out = out + 1 end
        end
    end
    if not next(set.actions) then return nil, "There are no buttons in it." end
    return set, out
end

local RISKY = {
    script = "runs code", run = "runs code", dump = "runs code", console = "changes the game's own settings",
    click = "presses another button of your interface",
}
-- What a macro does beyond casting and using, in words, or nil.
function S.Risk(body)
    local out, seen = {}, {}
    for word in body:lower():gmatch("/(%a+)") do
        local why = RISKY[word]
        if why and not seen[why] then seen[why] = true; out[#out + 1] = "/" .. word .. " " .. why end
    end
    return #out > 0 and table.concat(out, ", ") or nil
end

-- Everything in a set, macros in full.
function S.Describe(set, dropped)
    local out = { ("%s, a set for a level %s %s"):format(set.name, set.level or "?", set.class:sub(1, 1) .. set.class:sub(2):lower()) }
    local list, risks = {}, 0
    for key, a in pairs(set.actions) do if a.k ~= "?" then list[#list + 1] = key end end
    InOrder(list)
    for i, key in ipairs(list) do list[i] = { key = key } end
    out[#out + 1] = "\nBUTTONS\n" .. ByBar(list, function(e) return Label(set.actions[e.key]) end)
    if set.macros and #set.macros > 0 then
        out[#out + 1] = "\nMACROS"
        for _, m in ipairs(set.macros) do
            local risk = S.Risk(m.body)
            if risk then risks = risks + 1 end
            out[#out + 1] = "--- " .. m.name .. (risk and ("   CAREFUL: " .. risk .. ". Only keep it if you trust who made it.") or "")
            out[#out + 1] = (m.body:gsub("|", "||"))
        end
    end
    if set.binds and next(set.binds) then
        out[#out + 1] = "\nKEYS (only used with \"Keep my key bindings with a set\" on)"
        local cmds = {}
        for c in pairs(set.binds) do cmds[#cmds + 1] = c end
        table.sort(cmds)
        for _, c in ipairs(cmds) do if set.binds[c][1] then out[#out + 1] = BindName(c) .. ": " .. S.KeyText(set.binds[c]) end end
    end
    if (dropped or 0) > 0 then out[#out + 1] = "\n" .. Count(dropped, "thing") .. " in the text made no sense and was left out." end
    return table.concat(out, "\n"), risks
end

function S.Import(set)
    set.name = FreeName(set.name, set.class)
    AddSet(set)
    S.Changed()
    return set
end

local function AskImport()
    W.TextBox("Import A Bar Set", "Paste the text here. You'll see what's in it before anything is kept.", "", function(text)
        local set, dropped = S.Read(text)
        if not set then return dropped end
        local all, risks = S.Describe(set, dropped)
        C_Timer.After(0, function()
            local f = W.TextBox("Keep this set?", risks > 0 and W.C(W.RED, Count(risks, "macro") .. " in it can do more than cast. Look at the lines marked CAREFUL.")
                or "This is everything in it. Nothing on your bars changes until you load it.", all, function()
                S.Import(set)
                Say(("%s is kept.%s"):format(set.name, set.class ~= Class() and " You'll find it on your characters of that class." or ""))
                if win and win:IsShown() and set.class == Class() then win:Pick(set) end
            end)
            f.ok.text:SetText("Keep it")
        end)
    end)
end
S.AskImport = AskImport

---------------------------------------------------------------------------
-- Spells learned later, and saving at logout
---------------------------------------------------------------------------
-- Only buttons that are still empty are filled.
local function Fill(f)
    local todo = M.char.barPending
    if not (f.active and f:Opt("fill") and todo and todo.group == Group() and S.Can()) then return end
    local look, how, placed, keys = Look(), S.How(), {}, {}
    for key in pairs(todo.slots) do keys[#keys + 1] = key end
    for _, key in ipairs(InOrder(keys)) do
        local t = Resolve(todo.slots[key], {}, how, look)
        if t then
            local have = ReadSlot(key, look)
            if Same(have, t) then
                todo.slots[key] = nil
            elseif not have and Put(key, t, look) then
                todo.slots[key] = nil
                local bar, n = Where(key)
                placed[#placed + 1] = ("%s (%s, button %d)"):format(Label(t), bar, n)
            end
        end
    end
    if not next(todo.slots) then M.char.barPending = nil end
    if #placed > 0 then Say("new on your bars: " .. table.concat(placed, ", ") .. ".") end
end

local function FillSoon(f)
    if f.filling or not M.char.barPending then return end
    f.filling = true
    f:After(3, function()
        f.filling = nil
        if not S.Loaded() then return FillSoon(f) end
        B.When("barFill", function() Fill(f) end)
    end)
end

-- The bars as last seen in peace, so that logging out doesn't depend on what can still be read then.
local function Remember(f)
    if f.reading or not f:Opt("logout") then return end
    f.reading = true
    f:After(4, function()
        f.reading = nil
        if not S.Loaded() or InCombatLockdown() then return Remember(f) end
        local snap, n = S.Capture(S.How())
        f.live = n > 0 and snap or nil
    end)
end

local function Logout(f)
    -- Bars Auto.lua put there for an instance aren't yours to keep.
    local auto = CF:Feature("bars", "barAuto")
    if not f:Opt("logout") or M.char.barHeld or auto.active and M.char.barDone then return end
    if f.live and f.reading and #B.Spells() > 0 then        -- changed a moment ago
        local ok, snap, n = pcall(S.Capture, S.How())
        if ok and n > 0 then f.live = snap end
    end
    if not f.live then return end
    local name, me = CF.PlayerName(), CF.Plain(UnitGUID("player"))
    if not (name and me) then return end
    local old
    for _, s in ipairs(Sets()) do if s.owner == me then old = s end end
    if old and S.Sig(old) == S.Sig(f.live) and not f.live.binds then return end
    local set = Store(old and old.name or FreeName(name), f.live, old)
    set.owner = me
end

local function Touched(f)
    Remember(f)
    if win and win:IsShown() and not f.drawing and not InCombatLockdown() then
        f.drawing = true
        f:After(0.5, function() f.drawing = nil; S.Changed() end)
    end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
function S.Changed() if win and win:IsShown() then win:Refresh() end end

local function Ago(t) return date("%d %b, %H:%M", t) end
local function Total(set)
    local n = 0
    for _ in pairs(set.actions) do n = n + 1 end
    return n
end

local function MakeWindow()
    local w = CreateFrame("Frame", "ConvrgeForeverBarSets", UIParent, "BackdropTemplate")
    w:SetSize(560, 600)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverBarSets")
    w.view = "sets"

    local title = W.Text(w, 16, 1, 1, 1, "title")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Bar Sets")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)

    local function Tell(text) w.hint:SetText(text or "") end
    local function Problem(why) Tell(W.C(W.YELLOW, why:sub(1, 1):upper() .. why:sub(2) .. ".")) end

    w.pickView = W.Choice(w, "Show", { { "sets", "Sets" }, { "earlier", "Earlier bars" } }, function() return w.view end,
        function(v) w.view = v; w.picked = nil; Tell(); w:Refresh() end)
    w.pickView:SetPoint("TOPLEFT", 14, -38)

    local function Save()
        local name = w.box:GetText()
        local function Done(replace)
            local set, n, unsaved = S.Save(name, replace)
            if not set then return n end
            w.view, w.picked = "sets", set
            w.box:SetText("")
            w.box:ClearFocus()
            w:Refresh()
            Tell(("%s is saved, %s."):format(set.name, Count(n, "button"))
                .. (#unsaved > 0 and (" %s hold something that can't be saved."):format(Count(#unsaved, "button")) or ""))
        end
        local why = Done(false)
        if why == "taken" then
            W.Confirm(("Replace the set %s with the bars you have now?"):format(strtrim(name)), "Replace", function()
                why = Done(true)
                if why then Problem(why) end
            end)
        elseif why then Problem(why) end
    end
    w.import = W.Button(w, "Import", 76, 24, AskImport)
    w.import:SetPoint("TOPRIGHT", -14, -66)
    w.save = W.Button(w, "Save my bars", 110, 24, Save)
    w.save:SetPoint("RIGHT", w.import, "LEFT", -6, 0)
    w.box = W.EditBox(w, 200, "Name for the bars you have now")
    w.box:SetPoint("TOPLEFT", 14, -66)
    w.box:SetPoint("TOPRIGHT", -212, -66)
    w.box:SetScript("OnEnterPressed", Save)
    w.hint = W.Text(w, 11, 0.6, 0.6, 0.6)
    W.Span(w.hint, w, 14, 96, nil, 14)

    local cols = { { 230, "LEFT", flex = true }, { 90, "RIGHT" }, { 110, "RIGHT" } }
    w.head = W.ListHeader(w, cols, { "Name", "Buttons", "Saved" })
    w.head:SetPoint("TOPLEFT", 14, -128)
    w.head:SetPoint("TOPRIGHT", -14, -128)
    w.list = W.List(w, cols, 20, 7)
    w.list:SetPoint("TOPLEFT", 14, -148)
    w.list:SetPoint("TOPRIGHT", -14, -148)

    -- What the picked one would do
    w.what = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.what:SetPoint("TOPLEFT", 14, -298)
    w.scroll = W.Scroll(w)
    w.scroll:SetPoint("TOPLEFT", 14, -316)
    w.scroll:SetPoint("BOTTOMRIGHT", -14, 116)
    w.text = W.Text(w.scroll.body, 12)
    W.Span(w.text, w.scroll.body, 0, 0, nil, 4)

    local function Button(label, width, fn, prev)
        local b = W.Button(w, label, width, 24, function() if w.picked then fn(w.picked) end end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("BOTTOMLEFT", 14, 82) end
        return b
    end
    w.load = Button("Load", 90, function(x)
        if x.set then
            w.view, w.picked = "sets", GetBack(x)
            w:Refresh()
            return Tell(w.picked.name .. " is back in your sets.")
        end
        local r, why
        if x.snap then r, why = S.Restore(x) else r, why = S.Load(x, S.How(), "before loading " .. x.name) end
        if not r then return Problem(why) end
        local words = S.Words(r)
        Tell(words:sub(1, 1):upper() .. words:sub(2))
        Say((x.snap and "earlier bars put back: " or x.name .. " loaded: ") .. words)
        if x.snap then w.picked = nil; w:Refresh() end
    end)
    W.Tooltip(w.load, "Does what's listed above. Your bars are kept first, under Earlier bars.")
    w.share = Button("Share", 70, function(x)
        W.TextBox("Share " .. x.name, "Press Ctrl-C to copy it.", S.Export(x))
    end, w.load)
    w.delete = Button("Delete", 70, function(x)
        W.Confirm(("Delete the set %s? The last few are kept under Earlier bars."):format(x.name), "Delete", function()
            S.Delete(x)
            w.picked = nil
            w:Refresh()
        end)
    end, w.share)
    w.rename = Button("Rename", 74, function(x)
        local ok, why = S.Rename(x, w.box:GetText())
        if not ok then return Problem(why == "give it a name first" and "type the new name in the box at the top first" or why) end
        w.box:SetText("")
        Tell("It's called " .. x.name .. " now.")
    end, w.delete)
    W.Tooltip(w.rename, "Uses the name typed in the box at the top.")
    w.undo = W.Button(w, "Undo the last load", 140, 24, function()
        local r, why = S.Undo()
        if not r then return Problem(why) end
        local words = S.Words(r)
        Tell(words:sub(1, 1):upper() .. words:sub(2))
        Say("undone: " .. words)
    end)
    w.undo:SetPoint("BOTTOMRIGHT", -14, 82)

    function w:Pick(set)
        self.view, self.picked = "sets", set
        self:Refresh()
    end

    function w:Refresh()
        local rows, kept = {}, false
        local function Row(x, name, n, t)
            self.picked = self.picked or x
            local on = self.picked == x
            kept = kept or on
            rows[#rows + 1] = { cols = { name, n, t }, mark = on, onClick = function() self.picked = x; Tell(); self:Refresh() end }
        end
        if self.view == "sets" then
            for _, s in ipairs(S.Mine()) do
                Row(s, s.name .. (s.owner and W.C("888888", "  saved at logout") or s.shared and W.C("888888", "  imported") or ""), Total(s), Ago(s.t))
            end
        else
            for _, b in ipairs(S.Backups()) do
                Row(b, "Your bars " .. (b.why or "") .. (b.snap.group ~= Group() and W.C("888888", "  other talents") or ""), Total(b.snap), Ago(b.t))
            end
            for _, r in ipairs(List(M.db, "removedSets")) do
                if r.set.class == Class() then Row(r, ("%s, %s"):format(r.set.name, r.why), Total(r.set), Ago(r.t)) end
            end
        end
        if not kept then
            self.picked = nil
            if #rows > 0 then return self:Refresh() end
        end
        self.list:SetData(rows, self.view == "sets" and "No sets for this class yet. Type a name above and save your bars." or "Your bars before each load are kept here.")
        self.pickView.Refresh()
        local x = self.picked
        local set = x and (x.snap or not x.set and x)
        for _, b in ipairs({ self.share, self.delete, self.rename }) do b:SetShown(x and self.view == "sets" or false) end
        self.load:SetShown(x ~= nil)
        self.undo:SetShown(#S.Backups() > 0)
        self.load.text:SetText(self.view == "sets" and "Load" or set and "Put back" or "Get it back")
        self.what:SetText(set and "What loading it does now" or "")
        local text = ""
        if set and set.group and x.snap and set.group ~= Group() then
            text = "These are the bars of your other talents. Switch to them first."
        elseif set and not S.Loaded() then
            text = "Your spells are still loading."
        elseif set then
            text = S.Preview(S.Plan(set, x.snap and S.EXACT or S.How()))
        end
        self.text:SetText(text)
        self.scroll:SetContentHeight(self.text:GetStringHeight() + 8)
        if S.AutoPanel then
            self.auto = self.auto or S.AutoPanel(self)
            self.auto:Show(set and self.view == "sets" and x or nil)
        end
    end
    w:SetScript("OnShow", function(self) Tell(); self:Refresh() end)
    w:SetScript("OnHide", function(self) self.box:ClearFocus() end)
    return w
end

-- Opens the window, with a set picked if you give one.
function S.Open(set)
    local auto = CF:Feature("bars", "barAuto")
    if not (feature.active or auto and auto.active) then CF.Print("switch Bar sets on first, in /cf > Bars & Macros.") return end
    win = win or MakeWindow()
    if set then win.view, win.picked = "sets", set end
    if win:IsShown() then win:Refresh() else win:Show() end
    W.ApplySkin(win)
    return win
end

---------------------------------------------------------------------------
-- /cf bars. B.commands[word] = fn(rest) and B.usage: the other files here may add theirs.
---------------------------------------------------------------------------
B.commands, B.usage = B.commands or {}, B.usage or {}
if not M.slash then
    function M:slash(msg)
        local word, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
        local fn = B.commands[word:lower()]
        if fn then fn(rest) elseif word == "" then CF.Open("bars") else CF.Print(table.concat(B.usage, ", "), M.title) end
    end
end
tinsert(B.usage, "/cf bars sets (the list), /cf bars save <name>, /cf bars load <name> (shows it first), /cf bars undo")
local function Command(fn)
    return function(rest)
        if feature.active then fn(rest) else CF.Print("switch Bar sets on first, in /cf > Bars & Macros.") end
    end
end
B.commands.sets = Command(function() S.Open() end)
B.commands.save = Command(function(name)
    local set, n = S.Save(name)
    if set then Say(("%s saved, %s."):format(set.name, Count(n, "button")))
    else Say((n == "taken" and "there's already a set with that name: replace it in /cf bars sets" or n) .. ".") end
end)
B.commands.load = Command(function(name)
    local set = Named(strtrim(name))
    if set then S.Open(set) else Say("there's no set with that name.") end
end)
B.commands.undo = Command(function()
    local r, why = S.Undo()
    Say(r and "undone: " .. S.Words(r) or why .. ".")
end)

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
feature = CF:NewFeature("bars", {
    key = "barSets", label = "Bar sets", page = "sets",
    tip = "Save your action bars under a name and load them later, here or on another character of your class. "
        .. "You see what will change first, and your bars are kept before every load, so you can undo it.",
    options = {
        { label = "Open the list", kind = "button", width = 130, click = function() S.Open() end, when = function(f) return f.active end },
        { key = "ranks", label = "Spell ranks", kind = "choice", default = "SMART",
          choices = { { "SMART", "Highest, except lower ranks picked on purpose" }, { "ALL", "Always your highest" }, { "SAME", "As saved" } },
          tip = "A spell counts as picked on purpose when you knew a higher rank as you saved the set." },
        { key = "clear", label = "Also empty the buttons that are empty in the set", default = true },
        { key = "macros", label = "Keep the macros on my bars with a set", default = true,
          tip = "A macro you no longer have is made again when you load the set. One of yours with the same name is never changed." },
        { key = "binds", label = "Keep my key bindings with a set", default = false,
          tip = "Loading a set saved with this on also sets its keys. Unless you use character key bindings, that's for all your characters." },
        { key = "fill", label = "Fill in spells as I learn them", default = true,
          tip = "After loading a set, spells you didn't know yet go on their button once you learn them, if it's still empty." },
        { key = "logout", label = "Save my bars when I log out", default = false,
          tip = "Kept as one set with your character's name, which is replaced every time. Rename it to keep it as it is." },
    },
    events = {
        SPELLS_CHANGED = FillSoon,
        LEARNED_SPELL_IN_SKILL_LINE = FillSoon,
        PLAYER_ENTERING_WORLD = function(f) FillSoon(f); Remember(f) end,
        ACTIVE_TALENT_GROUP_CHANGED = function(f) f.live = nil; FillSoon(f); Touched(f) end,
        ACTIONBAR_SLOT_CHANGED = Touched,
        UPDATE_MACROS = Touched,
        UPDATE_BINDINGS = function(f) if f:Opt("binds") then Touched(f) end end,
        PLAYER_LOGOUT = Logout,
    },
    Enable = function(f)
        f.filling, f.reading, f.drawing, f.live = nil, nil, nil, nil
        FillSoon(f)
        Remember(f)
        -- Left over from a profile that loads sets by itself, which this one doesn't.
        f:After(20, function() if not CF:Feature("bars", "barAuto").active then S.DropHeld() end end)
    end,
    Changed = function(f) FillSoon(f); Remember(f); S.Changed() end,
    Disable = function()
        B.Forget("barFill")
        if win then win:Hide() end
    end,
})
