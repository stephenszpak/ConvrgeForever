-- ConvrgeForever core: module registry, saved variables, migration, slash commands.
--
-- A module is registered with CF:NewModule(key, def). Fields a module can set:
--   title, description         shown in the window and on the General page
--   defaults, charDefaults     account-wide / per-character saved settings
--   offByDefault               true: off until the player turns it on under General
--   legacyAddon                name of the standalone addon this module replaces
--   Migrate(self)              copy data from the legacy addon's saved variables (runs once)
--   OnLogin(self)              start the module (hooks, events); only called when enabled
--   pages                      { { key, label, build(page), refresh(page), live } ... }
--   slash(self, args)          handler for "/cf <key> ..."
--   naowh                      the NaowhForever feature that does the same job (see "NaowhForever" below):
--                              { addon, feature, where, on = function(get) ... end, partial }
-- After login, module.db and module.char point at its saved tables.

local ADDON, CF = ...
_G.ConvrgeForever = CF   -- lets you poke at it with /dump ConvrgeForever

CF.name = ADDON
CF.version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version")) or "1.0.0"
CF.modules, CF.moduleOrder = {}, {}

function CF.Print(msg, tag)
    print("|cff4fc3f7Convrge|r" .. (tag and ("|cff888888 · " .. tag .. "|r") or "") .. ": " .. msg)
end

function CF:NewModule(key, def)
    def.key = key
    self.modules[key] = def
    self.moduleOrder[#self.moduleOrder + 1] = key
    return def
end

function CF:IsModuleEnabled(key)
    return self.db and self.db.modules[key] ~= false
end

-- A module is "running" when it was started this session.
function CF:IsModuleRunning(key)
    local m = self.modules[key]
    return m and m.running
end

---------------------------------------------------------------------------
-- Saved variable helpers
---------------------------------------------------------------------------
local function DeepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = DeepCopy(x) end
    return t
end
CF.DeepCopy = DeepCopy

---------------------------------------------------------------------------
-- Ruleset
---------------------------------------------------------------------------
-- WoW Forever has rulesets, not realms, and GetRealmName() can return "" there.
-- CF.Ruleset() is what saved data is keyed by: the ruleset's name when the client
-- gives one, else "#<server ID>" from the player's GUID (the same for every
-- character on that ruleset). nil until either is known. Data saved under ""
-- before this existed is moved by each module when its character logs in.
local ruleset

local function Plain(v)
    if v == nil or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end

function CF.Ruleset()
    if ruleset then return ruleset end
    local r = Plain(GetRealmName and GetRealmName())
    if (type(r) ~= "string" or r == "") and GetNormalizedRealmName then r = Plain(GetNormalizedRealmName()) end
    if type(r) ~= "string" or r == "" then
        local guid = Plain(UnitGUID("player"))
        local server = type(guid) == "string" and guid:match("^Player%-(%d+)%-")
        r = server and ("#" .. server) or nil
    end
    ruleset = r
    return r
end

-- WoW Forever names are a first name plus a surname, unique per region, so two
-- characters can share a first name ("Convrge Janedoe", "Convrge Bloodmoon").
-- Returns the full name and the first name of the logged-in character, or nil
-- while the game still calls it "Unknown". Stash keys characters by the full name.
function CF.PlayerName()
    local name, surname = UnitName("player")
    name, surname = Plain(name), Plain(surname)
    if type(name) ~= "string" or name == "" or name == UNKNOWNOBJECT or name == "Unknown" then return nil end
    if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() and type(surname) == "string" and surname ~= "" then
        local sep = Constants and Constants.CharacterNameSeparatorConsts
            and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or " "
        return name .. sep .. surname, name
    end
    return name, name
end

-- A name as it goes into "Name-<ruleset>" keys: those split at the first "-".
function CF.KeyName(name)
    return (name:gsub("%-", " "))
end

-- What players see for a saved ruleset key.
function CF.RulesetLabel(r)
    if type(r) ~= "string" or r == "" then return "?" end
    local id = r:match("^#(%d+)$")
    if id then return "Ruleset " .. id end
    return r
end

local function ApplyDefaults(t, defaults)
    for k, v in pairs(defaults) do
        if t[k] == nil then
            t[k] = DeepCopy(v)
        elseif type(v) == "table" and type(t[k]) == "table" then
            ApplyDefaults(t[k], v)
        end
    end
end

local GENERAL_DEFAULTS = {
    minimap = { hide = false, angle = 200 },
    -- accent = { r, g, b }   (only used when EllesmereUI isn't theming the window)
}

local function AddOnLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
    return _G.IsAddOnLoaded and _G.IsAddOnLoaded(name)
end
CF.AddOnLoaded = AddOnLoaded

---------------------------------------------------------------------------
-- NaowhForever
--
-- ConvrgeForever is a companion to NaowhForever: a module whose job a
-- NaowhForever feature already does declares it in `naowh`, and when that
-- feature is switched on the two never run together. A full module is paused
-- (theirs wins, ours keeps its saved data); a `partial` one keeps running with
-- `module.naowhActive` set and drops only the part NaowhForever covers.
--   naowh = { addon = "NaowhForever_QoL", feature = "One-Key Fishing",
--             where = "Quality of Life", on = function(get) ... end, partial = false }
-- `on(get)` reads NaowhForever's settings with get(store, key). Those stores
-- (`_G.NaowhForever.QoLSettings`, `.PvPSettings`) aren't a public API, so every
-- read is guarded and a failed one reads as "not covered".
---------------------------------------------------------------------------
function CF.Naowh()
    if not AddOnLoaded("NaowhForever") then return end
    local ns = _G.NaowhForever
    if type(ns) == "table" then return ns end
end

function CF.NaowhSetting(store, key)
    local ns = CF.Naowh()
    local s = ns and ns[store]
    if type(s) ~= "table" or type(s.Get) ~= "function" then return end
    local ok, value = pcall(s.Get, key)
    if ok then return value end
end

-- True when the module's NaowhForever twin is loaded and switched on.
function CF.NaowhCovers(m)
    local n = m.naowh
    if not (n and CF.Naowh() and AddOnLoaded(n.addon)) then return false end
    local ok, on = pcall(n.on, CF.NaowhSetting)
    return ok and on and true or false
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
    ConvrgeForeverDB = ConvrgeForeverDB or {}
    ConvrgeForeverCharDB = ConvrgeForeverCharDB or {}
    local db, char = ConvrgeForeverDB, ConvrgeForeverCharDB
    db.general = db.general or {}
    db.modules = db.modules or {}
    ApplyDefaults(db.general, GENERAL_DEFAULTS)
    db.general.naowhNoted = db.general.naowhNoted or {}   -- [key] = true once the pause was announced
    CF.db, CF.char = db, char

    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        db[key] = db[key] or {}
        char[key] = char[key] or {}
        ApplyDefaults(db[key], m.defaults or {})
        ApplyDefaults(char[key], m.charDefaults or {})
        m.db, m.char = db[key], char[key]
        if m.offByDefault and db.modules[key] == nil then db.modules[key] = false end

        if m.Migrate then m:Migrate() end

        if m.legacyAddon and AddOnLoaded(m.legacyAddon) then
            -- Running both would double up tooltips, hooks and buttons.
            m.blockedByLegacy = true
            CF.Print(("%s is still enabled, so the %s module is paused. Its data has been imported: "
                .. "disable %s in your AddOns list and /reload."):format(m.legacyAddon, m.title, m.legacyAddon))
        elseif CF:IsModuleEnabled(key) and m.OnLogin then
            m.naowhActive = CF.NaowhCovers(m)
            if m.naowhActive and not m.naowh.partial then
                -- Both would swap the same gear, cast the same pole or draw the same bars.
                m.pausedForNaowh = true
                if not db.general.naowhNoted[key] then
                    db.general.naowhNoted[key] = true
                    CF.Print(("NaowhForever's %s is on, so the %s module is paused and its data kept. "
                        .. "To use ours instead, turn %s off in /nf (%s) and reload.")
                        :format(m.naowh.feature, m.title, m.naowh.feature, m.naowh.where))
                end
            else
                db.general.naowhNoted[key] = nil
                m.running = true
                m:OnLogin()
            end
        end
    end

    if CF.InitWindow then CF.InitWindow() end
end)

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_CONVRGEFOREVER1 = "/cf"
SLASH_CONVRGEFOREVER2 = "/convrge"
SlashCmdList.CONVRGEFOREVER = function(msg)
    msg = strtrim(msg or "")
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()

    if cmd == "" then
        if CF.ToggleUI then CF.ToggleUI() end
        return
    end
    local m = CF.modules[cmd]
    if m and m.slash then
        if m.running then
            m:slash(rest or "")
        elseif m.pausedForNaowh then
            CF.Print(("%s is paused while NaowhForever's %s is on."):format(m.title, m.naowh.feature))
        else
            CF.Print(m.title .. " module is off (enable it in /cf > General).")
        end
        return
    end
    CF.Print("commands:")
    print("   /cf  - open the window")
    for _, key in ipairs(CF.moduleOrder) do
        local mod = CF.modules[key]
        if mod.slash then print("   /cf " .. key .. " help  - " .. mod.title .. " commands") end
    end
end
