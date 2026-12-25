-- before: EllesmereUI = {}; ConvrgeForeverDB = { modules = { eui = true }, eui = { colors = { known = { Default = true }, profiles = { Default = { accent = { keys = { "euiAccent" }, was = {}, set = { euiAccent = { useClass = false, custom = { r = 0.1, g = 0.2, b = 0.3 } } } } } }, account = { tooltip = { keys = { "tooltipBgColor" }, was = {}, set = { tooltipBgColor = { r = 0.1, g = 0.1, b = 0.1 } } } } } } }
-- EllesmereUI: coloring it from a theme and putting it back, leftover art, extra skins.
local CF = CF_NS
local EUI = EllesmereUI

---------------------------------------------------------------------------
-- A stand-in for EllesmereUI's saved settings
---------------------------------------------------------------------------
local BLACK = { r = 0.067, g = 0.067, b = 0.067 }
local function Unit() return { customBgColor = CF.DeepCopy(BLACK), size = 10 } end
local function Bar() return { bgR = 0, bgG = 0, bgB = 0, bgA = 0.7 } end
local DEFAULTS = {
    EllesmereUIChat = { chat = { bgR = 0.03, bgG = 0.045, bgB = 0.05, bgAlpha = 0.8 } },
    EllesmereUIUnitFrames = { player = Unit(), target = Unit(), castbarColor = { r = 0.114, g = 0.655, b = 0.514 } },
    EllesmereUIResourceBars = { health = Bar(), castBar = { bgR = 0, bgG = 0, bgB = 0, fillR = 0.9, fillG = 0.7, fillB = 0.3 } },
    EllesmereUIDamageMeters = { dm = { bgR = 0, bgG = 0, bgB = 0, hdrBgColor = { r = 0.1, g = 0.1, b = 0.1, a = 0.5 } } },
}
local function Merge(t, d)
    for k, v in pairs(d) do
        if type(v) == "table" then t[k] = t[k] == nil and {} or t[k]; Merge(t[k], v) elseif t[k] == nil then t[k] = v end
    end
end
local function Strip(t, d)
    for k, v in pairs(d) do
        if type(v) == "table" and type(t[k]) == "table" then
            Strip(t[k], v)
            if not next(t[k]) then t[k] = nil end
        elseif t[k] == v then t[k] = nil end
    end
end
EllesmereUIDB = { activeProfile = "Default", tooltipBgColor = { r = 0.1, g = 0.1, b = 0.1 }, profiles = {
    Default = { euiAccent = { useClass = false, custom = { r = 0.1, g = 0.2, b = 0.3 } }, addons = {
        EllesmereUIUnitFrames = { player = { customBgColor = { r = 0.3, g = 0.2, b = 0.1 } } } } },
    Healer = { euiAccent = { useClass = true }, addons = { EllesmereUIChat = { chat = { bgR = 0.5 } } } },
} }
local DB = EllesmereUIDB
EUI.Lite = { _dbRegistry = {} }
local function Load()       -- defaults are filled in for the profile in use only
    for folder, d in pairs(DEFAULTS) do
        local addons = DB.profiles[DB.activeProfile].addons
        addons[folder] = addons[folder] or {}
        Merge(addons[folder], d)
        local reg
        for _, r in ipairs(EUI.Lite._dbRegistry) do if r.folder == folder then reg = r end end
        if not reg then reg = { folder = folder, _profileDefaults = d }; table.insert(EUI.Lite._dbRegistry, reg) end
        reg.profile = addons[folder]
    end
end
local function Unload()
    for folder, d in pairs(DEFAULTS) do
        local addons = DB.profiles[DB.activeProfile].addons
        if addons[folder] then
            Strip(addons[folder], d)
            if not next(addons[folder]) then addons[folder] = nil end
        end
    end
end
Load()
local redraws = 0
local function Redrawn() assert(not T.combat, "nothing is redrawn in combat"); redraws = redraws + 1 end
for _, k in ipairs({ "RefreshAccent", "_WSkinRefreshStyles", "SyncAuraTooltipSkin" }) do EUI[k] = Redrawn end
_ECHAT_RefreshAll, _EDM_Apply, _ERB_Apply, _EUF_ReloadFrames = Redrawn, Redrawn, Redrawn, Redrawn
EUI.RefreshAllAddons = function() end
EUI.ApplyProfileData = function() end
EUI.SwitchProfile = function(name) Unload(); DB.activeProfile = name; Load(); EUI.RefreshAllAddons() end

-- The skinning calls, writing down what they were given.
local calls = {}
local function Called(fn, frame) for _, c in ipairs(calls) do if c[1] == fn and c[2] == frame then return true end end end
local registered = {}
EUI.RegisterSkin = function(name, fn)
    registered[name] = true
    fn(setmetatable({}, { __index = function(_, k) return function(a) calls[#calls + 1] = { k, a } end end }))
end
local styles = { charsheet = "eui", inspect = "eui", playerspells = "eui", legacysystem = "eui" }
EUI.GetBlizzWindowStyle = function(k) return styles[k] end

local function Equal(a, b, at)
    at = at or "db"
    if type(a) ~= "table" or type(b) ~= "table" then return a == b, at .. ": " .. tostring(a) .. " / " .. tostring(b) end
    for k, v in pairs(a) do local ok, w = Equal(v, b[k], at .. "." .. tostring(k)); if not ok then return ok, w end end
    for k in pairs(b) do if a[k] == nil then return false, at .. "." .. tostring(k) .. " is extra" end end
    return true
end
local function Combat(on) T.combat = on; T.fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED") end
local function P(name) return DB.profiles[name or DB.activeProfile] end
local function A(folder, name) return P(name).addons["EllesmereUI" .. folder] end
local function Is(c, want) return c and math.abs(c.r - want[1]) < 0.001 and math.abs(c.g - want[2]) < 0.001 and math.abs(c.b - want[3]) < 0.001 end

---------------------------------------------------------------------------
-- Left on by a session that couldn't clean up
---------------------------------------------------------------------------
T.fire("PLAYER_LOGIN")
local function F(k) return assert(CF:Feature("eui", k), k) end
local f = F("colors")
assert(not f.active)
T.run(3)
assert(P().euiAccent == nil and DB.tooltipBgColor == nil, "colors left over are put back at login, down to nothing at all")
assert(CF.db.eui.colors == nil)

---------------------------------------------------------------------------
-- Colors
---------------------------------------------------------------------------
P().euiAccent = nil
local before = CF.DeepCopy(DB)
local theme = CF.Themes.list[3]
f:SetOpt("theme", theme.key); f:SetOpt("scope", "all"); f:SetOpt("gradient", true)
EUI.SwitchProfile("Healer"); EUI.SwitchProfile("Default"); T.run(5)
assert(Equal(DB, before), "nothing changes while it's off")

redraws = 0
f:Set(true)
assert(redraws > 5)
assert(Is(P().euiAccent.custom, theme.accent) and P().euiAccent.useClass == false)
assert(DB.blizzWindowBackground == "custom" and Is(DB.blizzWindowModernDefault, theme.bg) and DB.blizzWindowModernDefault.a == 0.97)
assert(Is(A("UnitFrames").target.customBgColor, theme.bg) and A("UnitFrames").target.size == 10)
assert(A("Chat").chat.bgGradientEnabled and A("Chat").chat.bgAlpha == 0.8)
assert(A("DamageMeters").dm.hdrBgColor.a == 0.5, "opacity is kept")
assert(A("ResourceBars").castBar.fillR == theme.accent[1])
assert(Equal(P("Healer"), before.profiles.Healer), "other profiles aren't touched")

f:Set(false)
local ok, where = Equal(DB, before); assert(ok, where)
assert(CF.db.eui.colors == nil, "and nothing is remembered")

-- Parts
f:SetOpt("scope", "noTarget"); f:Set(true)
assert(Is(A("UnitFrames").target.customBgColor, { 0.067, 0.067, 0.067 }) and Is(A("UnitFrames").player.customBgColor, theme.bg))
assert(Is(A("UnitFrames").castbarColor, { 0.114, 0.655, 0.514 }))
f:SetOpt("scope", "noUnits")
assert(Equal(A("UnitFrames"), before.profiles.Default.addons.EllesmereUIUnitFrames), "unit frames go back when they're left out")
assert(A("ResourceBars").health.bgGradientEnabled)
f:SetOpt("gradient", false)
assert(A("ResourceBars").health.bgGradientEnabled == nil and A("Chat").chat.bgGradientColor == nil)
f:SetOpt("scope", "windows")
assert(Equal(P().addons, before.profiles.Default.addons) and Is(DB.tooltipBgColor, theme.bg))
f:SetOpt("deeper", true)
assert(DB.tooltipBgColor.r < theme.bg[1]); f:SetOpt("deeper", false)

-- Two themes later the originals are still the player's
f:SetOpt("scope", "all"); f:SetOpt("theme", "window"); CF.Themes.Use(CF.Themes.list[4].key)
assert(Is(P().euiAccent.custom, CF.Themes.list[4].accent), "follows our window's theme")
f:SetOpt("theme", theme.key)

-- A color the player changes afterwards is theirs
A("UnitFrames").target.customBgColor = { r = 1, g = 0, b = 0 }
P().euiAccent.custom = { r = 0, g = 0, b = 1 }
f:SetOpt("theme", CF.Themes.list[5].key)
assert(Is(A("UnitFrames").target.customBgColor, { 1, 0, 0 }) and Is(P().euiAccent.custom, { 0, 0, 1 }), "kept when painting again")
f:Set(false)
assert(Is(A("UnitFrames").target.customBgColor, { 1, 0, 0 }) and Is(P().euiAccent.custom, { 0, 0, 1 }), "and when putting back")
assert(Is(A("UnitFrames").player.customBgColor, { 0.3, 0.2, 0.1 }))

-- Apply takes them over, and Put back gives the player's own ones back
local function Press(key) for _, o in ipairs(f.options) do if o.key == key then o.click(f) end end end
Press("apply"); assert(f.active)
A("UnitFrames").player.customBgColor = { r = 0, g = 1, b = 0 }
Press("apply")
assert(not Is(A("UnitFrames").player.customBgColor, { 0, 1, 0 }))
Press("back")
assert(not f.active and not f.db.on and Is(A("UnitFrames").player.customBgColor, { 0, 1, 0 }))
DB.profiles.Default = CF.DeepCopy(before.profiles.Default); Load()

-- Combat: nothing is written until it ends
Combat(true)
f:Set(true); f:SetOpt("theme", theme.key)
ok, where = Equal(DB, before); assert(ok, where)
Combat(false)
assert(Is(P().euiAccent.custom, theme.accent))
Combat(true); f:Set(false)
assert(P().euiAccent)
Combat(false)
ok, where = Equal(DB, before); assert(ok, where)

-- A reload while it's on: EllesmereUI drops what equals its defaults and fills it in again
CF.Themes.list[#CF.Themes.list + 1] = { key = "mix", label = "Mix", bg = { 0.067, 0.5, 0.067 }, panel = { 0.1, 0.2, 0.3 },
    border = { 1, 1, 1 }, accent = { 0.9, 0.1, 0.1 }, accent2 = { 0.1, 0.1, 0.9 } }
f:SetOpt("theme", "mix"); f:Set(true)
Unload(); Load()
f.active = false; f:Apply()
assert(Is(A("UnitFrames").target.customBgColor, { 0.067, 0.5, 0.067 }))

-- Profile switch while on
EUI.SwitchProfile("Healer")
assert(P().euiAccent.useClass == true)
T.run(2)
assert(Is(P().euiAccent.custom, { 0.9, 0.1, 0.1 }) and A("Chat").chat.bgG == 0.5, "painted after the switch")
f:Set(false)
Unload(); DB.activeProfile = "Default"; Load()
Unload(); DB.activeProfile = "Healer"; Unload(); DB.activeProfile = "Default"
local clean = CF.DeepCopy(before); DB.activeProfile = "Default"
local live = DB; DB = clean; Unload(); DB = live
ok, where = Equal(DB, clean); assert(ok, "both profiles are as they were: " .. tostring(where))
Load()

-- With "again" off a new profile keeps its colors
f:SetOpt("again", false); f:Set(true)
EUI.SwitchProfile("Healer"); T.run(3)
assert(P().euiAccent.useClass == true)
EUI.SwitchProfile("Default"); f:SetOpt("again", true)

-- A copy of a painted profile, and a renamed one, get the originals too
DB.profiles.Copy = CF.DeepCopy(DB.profiles.Default)
EUI.SwitchProfile("Copy"); T.run(2)
DB.profiles.Renamed = DB.profiles.Default; DB.profiles.Default = nil
EUI.SwitchProfile("Renamed"); T.run(2)
f:Set(false)
assert(P("Copy").euiAccent == nil and P("Renamed").euiAccent == nil)
assert(Is(A("UnitFrames", "Copy").player.customBgColor, { 0.3, 0.2, 0.1 }) and Is(A("UnitFrames").player.customBgColor, { 0.3, 0.2, 0.1 }))
DB.profiles.Default, DB.profiles.Renamed, DB.profiles.Copy = DB.profiles.Renamed, nil, nil
DB.activeProfile = "Default"

-- An untouched new profile isn't taken for a copy, even when the theme equals its defaults
CF.Themes.list[#CF.Themes.list + 1] = { key = "plain", label = "Plain", bg = { 0.067, 0.067, 0.067 }, panel = { 0.1, 0.1, 0.1 },
    border = { 1, 1, 1 }, accent = { 0.9, 0.9, 0.1 }, accent2 = { 0.1, 0.1, 0.9 } }
f:SetOpt("theme", "plain"); f:SetOpt("gradient", false); f:Set(true)
DB.profiles.New = { addons = {} }
EUI.SwitchProfile("New"); T.run(2)
f:Set(false)
assert(Is(A("UnitFrames").player.customBgColor, { 0.067, 0.067, 0.067 }) and P().euiAccent == nil)
EUI.SwitchProfile("Default"); DB.profiles.New = nil

-- A module shared between two profiles carries our colors over with it
f:SetOpt("theme", "mix")
DB.syncedModules = { EllesmereUIUnitFrames = { Default = true, Healer = true } }
f:Set(true)
EUI.SwitchProfile("Healer")
P().addons.EllesmereUIUnitFrames = CF.DeepCopy(DB.profiles.Default.addons.EllesmereUIUnitFrames); Load()
T.run(2); f:Set(false)
assert(Is(A("UnitFrames").player.customBgColor, { 0.3, 0.2, 0.1 }), "with the originals of the profile they came from")
EUI.SwitchProfile("Default"); DB.syncedModules = nil

-- Settings an EllesmereUI override owns are left to it, and it waits while one is edited
EUI.SpecOverrides_IsCaptured = function(folder, a) return folder == "EllesmereUIUnitFrames" and a == "player" end
local editing = true
EUI.SpecOverrides_EditSessionActive = function() return editing end
f:Set(true)
assert(P().euiAccent == nil)
editing = false; T.run(6)
assert(P().euiAccent and Is(A("UnitFrames").player.customBgColor, { 0.3, 0.2, 0.1 }))
f:Set(false)

-- An import takes the place of the profile in use: what it brings is the new original
EUI.SpecOverrides_IsCaptured = nil
f:Set(true)
P().addons.EllesmereUIChat.chat.bgR = 0.77
EUI.ApplyProfileData({}); T.run(2)
assert(A("Chat").chat.bgR ~= 0.77)
f:Set(false)
assert(A("Chat").chat.bgR == 0.77)

---------------------------------------------------------------------------
-- Leftover art
---------------------------------------------------------------------------
local function Frame(name) local fr = CreateFrame("Frame", name, UIParent); return fr end
local honor = Frame("PVPRankFrame")
honor.MainInfoFrame = Frame(); honor.MainInfoFrame.Line = honor:CreateTexture()
local book = Frame(); book.BookBGLeft = book:CreateTexture(); book.BookBGLeft:SetAlpha(0.1)
PlayerSpellsFrame = Frame(); PlayerSpellsFrame.SpellBookFrame = book
local line, page = honor.MainInfoFrame.Line, book.BookBGLeft

local art = F("art")
assert(line:GetAlpha() == 1)
art:Set(true)
assert(line:GetAlpha() == 0 and page:GetAlpha() == 0)
page:SetAlpha(0.1); book:GetScript("OnShow")(book); T.run(1)
assert(page:GetAlpha() == 0, "hidden again after EllesmereUI's own pass")
art:SetOpt("honor", false)
assert(line:GetAlpha() == 1 and page:GetAlpha() == 0)
art:Set(false)
assert(page:GetAlpha() == 0.1, "back to what it was")
book:GetScript("OnShow")(book); T.run(1); assert(page:GetAlpha() == 0.1)
styles.playerspells = "off"; art:Set(true)
assert(page:GetAlpha() == 0.1, "not in a window with Blizzard's look"); art:Set(false)

---------------------------------------------------------------------------
-- More skins
---------------------------------------------------------------------------
local function Kids(fr, ...) local list = { ... }; fr.GetChildren = function() return unpack(list) end end
local raid = Frame("RaidInfoFrame")
local button = CreateFrame("Button", nil, raid); button.Left, button.Middle, button.Right = {}, {}, {}
local tick = CreateFrame("CheckButton", nil, raid)
Kids(raid, button, tick)
Frame("TabardFrame")
local control = Frame("GuildControlUI")
local rows = 0
GuildControlUI_RankOrder_Update = function() rows = rows + 1 end

local skins = F("skins")
assert(not registered["ConvrgeForever game windows"] and #calls == 0, "not even registered while it's off")
skins:SetOpt("tabard", false)
Combat(true); skins:Set(true); assert(#calls == 0, "not in combat"); Combat(false)
assert(Called("Shell", raid) and Called("Button", button) and Called("Checkbox", tick))
assert(not Called("Shell", TabardFrame), "unticked ones are left alone")
assert(not Called("Shell", control), "nor ones that aren't loaded")
T.addons = { Blizzard_GuildControlUI = true }; T.fire("ADDON_LOADED", "Blizzard_GuildControlUI"); T.run(1)
assert(Called("Shell", control))
local box = CreateFrame("EditBox", nil, control); Kids(control, box)
GuildControlUI_RankOrder_Update()
assert(rows == 1 and Called("EditBox", box), "rows made later are skinned as well")
local n = #calls
T.fire("ADDON_LOADED", "Other"); T.run(1)
assert(#calls == n, "each window once")

-- The rest of them, with the parts that need more than the usual
local bank = Frame("GuildBankFrame")
local slot, tab = Frame(), Frame()
local column = Frame(); column.Buttons = { slot }
tab.Button = CreateFrame("CheckButton", nil, tab); tab.Button.IconTexture = tab:CreateTexture()
bank.Columns, bank.BankTabs = { column }, { tab }
Kids(bank, column, tab); Kids(column, slot); Kids(tab, tab.Button)
local info = CreateFrame("EditBox", "GuildBankTabInfoEditBox", bank)
local score = Frame("PVPMatchScoreboard")
score.TabGroup = Frame(); score.TabGroup.Tab1 = CreateFrame("Button")
for _, name in ipairs({ "ChannelFrame", "CreateChannelPopup", "ChatConfigFrame", "PetitionFrame", "GuildRegistrarFrame" }) do Frame(name) end
PetitionFrameMemberName1 = PetitionFrame:CreateFontString()
T.addons.Blizzard_GuildBankUI = true; T.fire("ADDON_LOADED", "Blizzard_GuildBankUI"); T.run(1)
assert(Called("ItemButton", slot) and Called("SquareIcon", tab.Button.IconTexture) and not Called("Checkbox", tab.Button))
assert(not Called("EditBox", info))
assert(Called("Tab", score.TabGroup.Tab1) and Called("White", PetitionFrameMemberName1))
for _, fr in ipairs({ bank, score, ChannelFrame, CreateChannelPopup, ChatConfigFrame, PetitionFrame, GuildRegistrarFrame }) do
    assert(Called("Shell", fr))
end
skins:SetOpt("tabard", true); assert(Called("Shell", TabardFrame), "ticking one skins it at once")

skins:Set(false)
assert(T.printed[#T.printed]:find("/reload", 1, true))
