-- ConvrgeForever core: module registry, saved variables, migration, slash commands.
--
-- A module is registered with CF:NewModule(key, def). Fields a module can set:
--   title, short, description  shown in the window and on the Modules page: short is what it does in one line of
--                              at most 50 letters, description the whole of it, for the tooltip and the search
--   defaults, charDefaults     account-wide / per-character saved settings
--   offByDefault               true: off until the player turns it on under Modules
--   legacyAddon                name of the standalone addon this module replaces
--   Migrate(self)              copy data from the legacy addon's saved variables (runs once)
--   OnLogin(self)              start the module (hooks, events); only called when enabled
--   pages                      { { key, label, build(page), refresh(page), live } ... }
--   slash(self, args)          handler for "/cf <key> ..."
--   settings                   saved values with no default that are settings, not data: see Profiles.lua
--   offByDefault               starts off (every module added from now on should)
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

local Plain = CF.Plain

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
        elseif type(v) == "table" and #v == 0 and type(t[k]) == "table" then     -- a list is one value: what was taken off stays off
            ApplyDefaults(t[k], v)
        end
    end
end

local GENERAL_DEFAULTS = {
    minimap = { hide = false, angle = 200 },
    menuButton = { hide = false },      -- on the Escape menu
    pins = { "kit", "bis", "characters" },   -- the cards at the top of Home
    -- accent = { r, g, b }, else accentFrom = "class" | "theme" (W.AccentFrom), euiLook = true
}

local function AddOnLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
    return _G.IsAddOnLoaded and _G.IsAddOnLoaded(name)
end
CF.AddOnLoaded = AddOnLoaded

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
-- Gives every module its saved tables, with defaults for whatever isn't there.
-- Runs at login and again when a profile is put in place.
function CF.FillDefaults()
    local db, char = CF.db, CF.char
    db.general = db.general or {}
    db.modules = db.modules or {}
    ApplyDefaults(db.general, GENERAL_DEFAULTS)
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        db[key] = db[key] or {}
        char[key] = char[key] or {}
        ApplyDefaults(db[key], m.defaults or {})
        ApplyDefaults(char[key], m.charDefaults or {})
        m.db, m.char = db[key], char[key]
        CF.LoadFeatures(m)
        if m.offByDefault and db.modules[key] == nil then db.modules[key] = false end
    end
end

-- Older versions paused a module while another addon did the same job, and kept
-- a "...Noted" list of the ones it had paused. Nothing is paused any more, so
-- those start switched off: the two would fight over the same gear and keys.
local function RetirePaused(db)
    for k, list in pairs(db.general) do
        if type(k) == "string" and k:match("Noted$") then
            db.general[k] = nil
            local names = {}
            for key in pairs(type(list) == "table" and list or {}) do
                if CF.modules[key] then
                    db.modules[key] = false
                    names[#names + 1] = CF.modules[key].title
                end
            end
            if #names > 0 then
                table.sort(names)
                CF.Print(("%s stood aside for another addon until now, so it's switched off. To use ours, turn the other "
                    .. "addon's version off, then switch it on in /cf > Modules and reload."):format(table.concat(names, ", ")))
            end
            return
        end
    end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
    local fresh = ConvrgeForeverDB == nil
    ConvrgeForeverDB = ConvrgeForeverDB or {}
    ConvrgeForeverCharDB = ConvrgeForeverCharDB or {}
    local db = ConvrgeForeverDB
    CF.db, CF.char = db, ConvrgeForeverCharDB
    CF.FillDefaults()
    if fresh then
        -- Nothing runs until it's picked: InitWindow opens the list.
        for _, key in ipairs(CF.moduleOrder) do db.modules[key] = false end
        CF.fresh = true
    end
    RetirePaused(db)
    CF.Try("profiles", CF.Profiles.Login)

    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        if m.Migrate then CF.Try(key .. " import", m.Migrate, m) end

        if m.legacyAddon and AddOnLoaded(m.legacyAddon) then
            -- Running both would double up tooltips, hooks and buttons.
            m.blockedByLegacy = true
            CF.Print(("%s is still enabled, so the %s module is paused. Its data has been imported: "
                .. "disable %s in your AddOns list and /reload."):format(m.legacyAddon, m.title, m.legacyAddon))
        elseif CF:IsModuleEnabled(key) and (m.OnLogin or m.features) then
            m.running = true
            -- One module failing to start doesn't stop the others.
            if m.OnLogin and not CF.Try(key, m.OnLogin, m) then m.failed = true end
            CF.StartFeatures(m)
        end
    end

    if CF.InitWindow then CF.InitWindow() end
end)

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
CF.words = {}      -- [word] = module: "/cf way 52 41" is "/cf map way 52 41"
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
    if cmd == "move" then return CF.Layout.Toggle() end
    if cmd == "copy" then return CF.Tips.Copy() end
    if cmd == "off" then return CF.AskAllOff() end
    if cmd == "report" then
        return CF.W.TextBox("Report", "Press Ctrl-C to copy it, then paste it where it's wanted.", CF.Report())
    end
    if CF.words[cmd] then cmd, rest = CF.words[cmd], cmd .. " " .. rest end
    local m = CF.modules[cmd]
    if m and m.slash then
        if m.running then
            m:slash(rest or "")
        else
            CF.Print(m.title .. " module is off (enable it in /cf > Modules).")
        end
        return
    end
    CF.Print("commands:")
    print("   /cf  - open the window")
    print("   /cf move  - move and resize everything on screen")
    print("   /cf copy  - copy a name, ID and link from the tooltip or your target")
    print("   /cf off  - switch everything off")
    print("   /cf report  - settings and errors, to copy")
    for _, key in ipairs(CF.moduleOrder) do
        local mod = CF.modules[key]
        if mod.slash then print("   /cf " .. key .. " help  - " .. mod.title .. " commands") end
    end
end
