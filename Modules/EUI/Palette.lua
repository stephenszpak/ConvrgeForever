-- EllesmereUI colors: paints EllesmereUI in one of our themes, and puts its own colors back.
--
-- These are another addon's saved settings, so for every value we change:
--   * what was there is saved first, in ConvrgeForeverDB.eui.colors (outside the
--     feature's options and our profiles), per EllesmereUI profile: { was, set }
--   * it's only ours while it still reads as we set it. Anything else is the
--     player's own change: marked `theirs`, never painted over and never "restored"
--   * a profile EllesmereUI copied, renamed or synced from a painted one gets that
--     one's originals (Adopt), so our colors are never taken for the player's
-- Everything happens out of combat, through EllesmereUI's own refresh functions.

local _, CF = ...
if not EllesmereUI then return end
local EUI = EllesmereUI
local M = CF.modules.eui

local function Say(msg) CF.Print(msg, "EllesmereUI") end

---------------------------------------------------------------------------
-- What gets painted
---------------------------------------------------------------------------
-- An item is a few settings that belong together, saved and put back as one:
--   tier      which "how much" choices include it
--   folder    the EllesmereUI module whose profile data has it (nil: the profile itself;
--             account = true: shared by every profile)
--   path      where in there
--   want      fn(c, base) -> { setting = value }; c = the colors below, base = what was there
--   gone      settings that must be absent
--   refresh   name of the function that redraws it
local ITEMS, REFRESH = {}, {}

local function Mix(a, b, t)
    return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

-- A color setting: ours for r, g and b, anything else in the table (opacity) as it was.
local function Color(c, base)
    local t = type(base) == "table" and CF.DeepCopy(base) or {}
    t.r, t.g, t.b = c[1], c[2], c[3]
    return t
end

local function Flat(c) return { bgR = c.back[1], bgG = c.back[2], bgB = c.back[3] } end
local function Gradient(c, base)
    return { bgGradientEnabled = true, bgGradientDir = "VERTICAL", bgGradientColor = Color(c.far, base.bgGradientColor) }
end

local function Item(t) ITEMS[#ITEMS + 1] = t end

Item({ id = "accent", tier = "windows", refresh = "accent", want = function(c, base)
    local t = type(base.euiAccent) == "table" and CF.DeepCopy(base.euiAccent) or {}
    t.custom, t.useClass = Color(c.accent, t.custom), false
    return { euiAccent = t }
end })
Item({ id = "windows", tier = "windows", account = true, refresh = "windows", gone = { "blizzWindowLegacyBackgrounds" },
    want = function(c, base)
        local color = Color(c.back, base.blizzWindowModernDefault)
        color.a = color.a or 0.97
        return { blizzWindowBackground = "custom", blizzWindowModernDefault = color }
    end })
Item({ id = "tooltip", tier = "windows", account = true, refresh = "tooltip",
    want = function(c, base) return { tooltipBgColor = Color(c.back, base.tooltipBgColor) } end })

for _, p in ipairs({ { "chat", "EllesmereUIChat", "chat" }, { "quests", "EllesmereUIQuestTracker", "questTracker" } }) do
    Item({ id = p[1], tier = "panels", folder = p[2], path = { p[3] }, refresh = p[1], want = Flat })
    Item({ id = p[1] .. "Gradient", tier = "panels", folder = p[2], path = { p[3] }, refresh = p[1], gradient = true, want = Gradient })
end
Item({ id = "meters", tier = "panels", folder = "EllesmereUIDamageMeters", path = { "dm" }, refresh = "meters",
    want = function(c, base)
        local t = Flat(c)
        t.hdrBgColor = Color(c.panel, base.hdrBgColor)
        return t
    end })

for _, bar in ipairs({ "health", "primary", "castBar", "gcdBar", "swingTimer" }) do
    local folder, path = "EllesmereUIResourceBars", { bar }
    Item({ id = "bar." .. bar, tier = "bars", folder = folder, path = path, refresh = "bars", want = Flat })
    if bar == "castBar" or bar == "gcdBar" then
        Item({ id = "fill." .. bar, tier = "bars", folder = folder, path = path, refresh = "bars",
            want = function(c) return { fillR = c.accent[1], fillG = c.accent[2], fillB = c.accent[3] } end })
        Item({ id = "fillGradient." .. bar, tier = "bars", folder = folder, path = path, refresh = "bars", gradient = true,
            want = function(c) return { gradientEnabled = true, gradientDir = "HORIZONTAL",
                gradientR = c.accent2[1], gradientG = c.accent2[2], gradientB = c.accent2[3] } end })
    else
        Item({ id = "barGradient." .. bar, tier = "bars", folder = folder, path = path, refresh = "bars", gradient = true, want = Gradient })
    end
end

for _, unit in ipairs({ "player", "target", "focus", "boss", "pet", "totPet", "targettarget", "focustarget" }) do
    local tier, folder, path = unit == "target" and "target" or "units", "EllesmereUIUnitFrames", { unit }
    Item({ id = "unit." .. unit, tier = tier, folder = folder, path = path, refresh = "units",
        want = function(c, base) return { customBgColor = Color(c.back, base.customBgColor) } end })
    Item({ id = "unitGradient." .. unit, tier = tier, folder = folder, path = path, refresh = "units", gradient = true,
        gone = { "bgGradientEndMode" }, want = Gradient })
end
-- One color for every unit's cast bar, so it goes with the target frame.
Item({ id = "unitCast", tier = "target", folder = "EllesmereUIUnitFrames", path = {}, refresh = "units",
    want = function(c, base) return { castbarColor = Color(c.accent, base.castbarColor) } end })

local ITEM = {}
for _, it in ipairs(ITEMS) do it.path = it.path or {}; ITEM[it.id] = it end

local SCOPES = {
    all = { windows = true, panels = true, bars = true, units = true, target = true },
    noTarget = { windows = true, panels = true, bars = true, units = true },
    noUnits = { windows = true, panels = true, bars = true },
    noUnitsBars = { windows = true, panels = true },
    windows = { windows = true },
}

-- In this order: the accent first, since the others may read it.
local ORDER = { "accent", "windows", "tooltip", "chat", "quests", "meters", "bars", "units" }
REFRESH.accent = function() return EUI.RefreshAccent end
REFRESH.windows = function() return EUI._WSkinRefreshStyles end
REFRESH.tooltip = function() return EUI.SyncAuraTooltipSkin end
REFRESH.chat = function() return _G._ECHAT_RefreshAll end
REFRESH.quests = function() return _G._EQT_RefreshAll end
REFRESH.meters = function() return _G._EDM_Apply end
REFRESH.bars = function() return _G._ERB_Apply end
REFRESH.units = function() return _G._EUF_ReloadFrames end

local function Redraw(touched)
    for _, name in ipairs(ORDER) do
        local fn = touched[name] and REFRESH[name]()
        if type(fn) == "function" then CF.Try("EllesmereUI colors", fn) end
    end
end

---------------------------------------------------------------------------
-- Reading and writing EllesmereUI's settings
---------------------------------------------------------------------------
local function Profiles()
    local db = _G.EllesmereUIDB
    return type(db) == "table" and type(db.profiles) == "table" and db.profiles or nil
end
local function Active()
    return _G.EllesmereUIDB and _G.EllesmereUIDB.activeProfile or "Default"
end

local function Registered(folder)
    for _, db in ipairs(EUI.Lite and EUI.Lite._dbRegistry or {}) do if db.folder == folder then return db end end
end

local function Walk(t, path, create)
    for _, k in ipairs(path) do
        if type(t) ~= "table" then return end
        if t[k] == nil and create then t[k] = {} end
        t = t[k]
    end
    return type(t) == "table" and t or nil
end

-- The table an item's settings are in, for a profile.
local function Box(it, profile, create)
    if it.account then return _G.EllesmereUIDB end
    local p = Profiles() and Profiles()[profile]
    if type(p) ~= "table" then return end
    if not it.folder then return p end
    if not (type(p.addons) == "table" and type(p.addons[it.folder]) == "table") then
        if not create then return end
        p.addons = type(p.addons) == "table" and p.addons or {}
        p.addons[it.folder] = {}
    end
    return Walk(p.addons[it.folder], it.path, create)
end

-- EllesmereUI drops settings that equal its defaults when it saves, so a missing one
-- (or a missing part of a color) means the default.
local function Fill(v, default)
    if v == nil then return default end
    if type(v) ~= "table" or type(default) ~= "table" then return v end
    local out = {}
    for k, d in pairs(default) do out[k] = d end
    for k, x in pairs(v) do out[k] = x end
    return out
end
local function Default(it, key)
    local db = it.folder and Registered(it.folder)
    local t = db and Walk(db._profileDefaults, it.path)
    return t and t[key]
end
local function Now(it, profile, key)
    local box = Box(it, profile)
    return Fill(box and box[key], Default(it, key))
end

local function Same(a, b)
    if type(a) == "number" and type(b) == "number" then return math.abs(a - b) < 0.001 end
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not Same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

-- rec = { keys = { setting names }, was = { ... }, set = { ... } }: a setting missing
-- from was or set was, or should be, absent.
local function Holds(it, profile, rec, side)
    for _, k in ipairs(rec.keys) do
        if not Same(Now(it, profile, k), Fill(rec[side][k], Default(it, k))) then return false end
    end
    return true
end
local function Write(it, profile, rec, side)
    local box = Box(it, profile, true)
    if not box then return end
    for _, k in ipairs(rec.keys) do box[k] = CF.DeepCopy(rec[side][k]) end
    return true
end

---------------------------------------------------------------------------
-- What we've changed
---------------------------------------------------------------------------
-- store = { profiles = { [name] = { [item id] = rec } }, account = { [id] = rec }, known = { [name] = true } }
local function Store(create)
    local db = M.db
    if not db then return end
    if not db.colors and create then db.colors = { profiles = {}, account = {}, known = {} } end
    return db.colors
end
local function Records(store, it, profile, create)
    if it.account then return store.account end
    if create and not store.profiles[profile] then store.profiles[profile] = {} end
    return store.profiles[profile]
end

local function Synced(folder, a, b)
    local s = _G.EllesmereUIDB.syncedModules
    s = type(s) == "table" and s[folder]
    return type(s) == "table" and s[a] and s[b]
end

local function AtDefault(it, rec)
    for _, k in ipairs(rec.keys) do
        if not Same(Fill(rec.set[k], Default(it, k)), Default(it, k)) then return false end
    end
    return true
end

-- Which of `from`'s records `profile` still shows. Enough of them, and it's a copy.
local function Matches(profile, records, folder)
    local hit, miss, telling = {}, {}, false
    for id, rec in pairs(records) do
        local it = ITEM[id]
        if it and not rec.theirs and (not folder or it.folder == folder) then
            if Holds(it, profile, rec, "set") then
                hit[#hit + 1] = id
                if not AtDefault(it, rec) then telling = true end
            else
                miss[#miss + 1] = id
            end
        end
    end
    return telling and #hit >= #miss and hit or nil, miss
end

local function Adopt(store)
    local all, active = Profiles(), Active()
    for name in pairs(all) do
        if type(name) == "string" and not store.known[name] and not store.profiles[name] then
            for from, records in pairs(store.profiles) do
                local hit, miss = Matches(name, records)
                if hit then
                    local mine = {}
                    for _, id in ipairs(hit) do mine[id] = CF.DeepCopy(records[id]) end
                    for _, id in ipairs(miss) do mine[id] = CF.DeepCopy(records[id]); mine[id].theirs = true end
                    store.profiles[name] = mine
                    break
                end
            end
        end
    end
    -- A module shared between profiles arrives with the colors of the one just left.
    if all[active] then
        for from, records in pairs(store.profiles) do
            local folders = {}
            for id in pairs(records) do if ITEM[id] and ITEM[id].folder then folders[ITEM[id].folder] = true end end
            for folder in pairs(from ~= active and folders or {}) do
                if Synced(folder, from, active) then
                    for _, id in ipairs(Matches(active, records, folder) or {}) do
                        local mine = Records(store, ITEM[id], active, true)
                        if not mine[id] or not Holds(ITEM[id], active, mine[id], "set") then mine[id] = CF.DeepCopy(records[id]) end
                    end
                end
            end
        end
    end
    for name in pairs(store.profiles) do if not all[name] then store.profiles[name] = nil end end
    for name in pairs(store.known) do if not all[name] then store.known[name] = nil end end
    for name in pairs(all) do store.known[name] = true end
end

---------------------------------------------------------------------------
-- Painting and putting back
---------------------------------------------------------------------------
local function PutBack(it, profile, records, touched)
    local rec = records[it.id]
    if not rec then return end
    if not rec.theirs and (rec.pending or Holds(it, profile, rec, "set")) then
        if Write(it, profile, rec, "was") and (it.account or profile == Active()) then touched[it.refresh] = true end
    end
    records[it.id] = nil
end

local function Colors(f)
    local key = f:Opt("theme")
    local t = CF.Themes.Get(key ~= "window" and key or nil)
    local back = f:Opt("deeper") and Mix(t.bg, { 0, 0, 0 }, 0.4) or t.bg
    return { back = back, panel = t.panel, accent = t.accent, accent2 = t.accent2, far = Mix(back, t.accent2, 0.35) }
end

-- Set aside while one of EllesmereUI's own per-spec or conditional overrides has the setting.
local function Overridden(it, keys)
    if not (it.folder and EUI.SpecOverrides_IsCaptured) then return false end
    for _, k in ipairs(keys) do
        local path = { unpack(it.path) }
        path[#path + 1] = k
        local ok, held = pcall(EUI.SpecOverrides_IsCaptured, it.folder, unpack(path))
        if ok and held then return true end
    end
    return false
end

-- take: "windows the player changed since" are painted again, with their colors as the new originals.
local function Paint(f, take)
    local store, profile, touched = Store(true), Active(), {}
    if not (Profiles() and Profiles()[profile]) then return end
    Adopt(store)
    local c, scope = Colors(f), SCOPES[f:Opt("scope")] or SCOPES.windows
    for _, it in ipairs(ITEMS) do
        local records = Records(store, it, profile, true)
        local rec = records[it.id]
        if rec and (rec.theirs or not Holds(it, profile, rec, "set")) and not rec.pending then
            if take then rec, records[it.id] = nil, nil else rec.theirs = true end
        end
        if not (scope[it.tier] and (not it.gradient or f:Opt("gradient"))) then
            PutBack(it, profile, records, touched)
        elseif not (rec and rec.theirs) and Box(it, profile) and type(REFRESH[it.refresh]()) == "function"
            and (not it.folder or Registered(it.folder)) then
            local box, base = Box(it, profile), rec and rec.was
            local want = it.want(c, base or box)
            local new = { keys = {}, was = {}, set = want, pending = true }
            for k in pairs(want) do new.keys[#new.keys + 1] = k end
            for _, k in ipairs(it.gone or {}) do new.keys[#new.keys + 1] = k end
            table.sort(new.keys)
            for _, k in ipairs(new.keys) do new.was[k] = CF.DeepCopy((base or box)[k]) end
            if not Overridden(it, new.keys) and not Holds(it, profile, new, "set") then
                records[it.id] = new        -- saved before anything is written
                Write(it, profile, new, "set")
                new.pending = nil
                touched[it.refresh] = true
            end
        end
    end
    Redraw(touched)
end

local function Restore()
    local store = Store()
    if not store or not Profiles() then return end
    local touched = {}
    Adopt(store)
    for _, it in ipairs(ITEMS) do
        if it.account then
            PutBack(it, nil, store.account, touched)
        else
            for profile, records in pairs(store.profiles) do PutBack(it, profile, records, touched) end
        end
    end
    M.db.colors = nil
    Redraw(touched)
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local feature
local wantTake, replaced = false, false

-- The one way in: does whatever the switch says once it's allowed to.
local function Work()
    if not feature.active then
        if Store() then Restore() end
        return
    end
    -- Their settings are a stand-in copy while an override is being edited.
    if EUI.SpecOverrides_EditSessionActive and EUI.SpecOverrides_EditSessionActive() then
        return feature:After(5, Work)
    end
    local store = Store()
    if replaced and store then
        -- An imported profile took the place of this one: what it holds now is the original.
        for id, rec in pairs(store.profiles[Active()] or {}) do
            if not (ITEM[id] and Holds(ITEM[id], Active(), rec, "set")) then store.profiles[Active()][id] = nil end
        end
    end
    replaced = false
    local take = wantTake
    wantTake = false
    Paint(feature, take)
end
local function Go() CF.AfterCombat("euiColors", Work) end

local queued = false
local function Later(f)
    if queued or not f:Opt("again") then return end
    queued = true
    -- EllesmereUI redraws in steps after a switch: wait for it to finish.
    C_Timer.After(1, function() queued = false; if f.active then Go() end end)
end

local themes = { { "window", "Same as our window" } }
for _, t in ipairs(CF.Themes.list) do themes[#themes + 1] = { t.key, t.label } end

local early = true

feature = CF:NewFeature("eui", {
    key = "colors", page = "colors",
    label = "Color EllesmereUI from a theme",
    tip = "Its accent, windows, tooltips, chat, quest tracker, damage meters, resource bars and unit frames take one theme. "
        .. "Its own colors are saved first, for each of its profiles, and come back when you switch this off.",
    options = {
        { key = "theme", label = "Theme", kind = "choice", choices = themes, default = "window" },
        { key = "scope", label = "How much", kind = "choice", default = "windows", choices = {
            { "all", "Everything" },
            { "noTarget", "All but the target frame" },
            { "noUnits", "All but unit frames" },
            { "noUnitsBars", "All but unit frames and resource bars" },
            { "windows", "Windows only" } },
            tip = "The accent color is always included, and parts of EllesmereUI that follow its accent change with it." },
        { key = "deeper", label = "Darker backgrounds", kind = "check", default = false },
        { key = "gradient", label = "Gradient backgrounds", kind = "check", default = false,
            tip = "For chat, the quest tracker, resource bars and unit frames. The others have no gradient of their own." },
        { key = "again", label = "Apply again after its profile changes", kind = "check", default = true,
            tip = "Off: a profile keeps its own colors until you press Apply with it in use." },
        { key = "apply", label = "Apply", kind = "button",
            tip = "Paints the EllesmereUI profile you're using now, including colors you've changed in EllesmereUI since.",
            click = function(f)
                wantTake = true
                if f.active then Go() else f:Set(true) end
            end },
        { key = "back", label = "Put EllesmereUI's colors back", kind = "button",
            tip = "Every profile gets the colors it had. Ones you changed yourself since then are kept.",
            click = function(f)
                local had = Store() ~= nil
                if f.db.on then f:Set(false) else Go() end
                if had then Say(InCombatLockdown() and "its colors come back after combat." or "its colors are back.") end
            end },
        { kind = "note", label = "Left alone: class and power colors, health and power fills, Dark Mode, raid frames, action bars, "
            .. "nameplates, the minimap and bags. A color you change in EllesmereUI yourself stays yours. "
            .. "Put its colors back before you remove ConvrgeForever." },
    },
    Enable = function(f)
        f:Hook(EUI, "SwitchProfile", Later)
        f:Hook(EUI, "RefreshAllAddons", Later)
        f:Hook(EUI, "ApplyProfileData", function() replaced = true; Later(f) end)
        f:Hook(CF.Themes, "Use", function() if f:Opt("theme") == "window" then Go() end end)
        if early then Later(f) else Go() end
    end,
    Disable = function() wantTake = false; Go() end,
    Changed = function(_, key) if key ~= "again" then Go() end end,
})

-- Switched off without a chance to clean up (the module turned off, another of our
-- profiles, a reload in combat): put things right at login.
CF.On("PLAYER_LOGIN", function()
    C_Timer.After(2, function()
        early = false
        if not feature.active and Store() then Go() end
    end)
end)
