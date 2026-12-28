-- Class module: one window section with quality-of-life tools for the class
-- you're playing. Each tool is a "feature" added by a class file:
--
--   CF.Class.Add("SHAMAN", {
--       key, label            tab key and label; settings live in db.class[key] / char.class[key]
--       defaults, charDefaults
--       settings              as in a module: positions and the like, see Profiles.lua
--       OnLogin(f)            start it (f.db, f.char are its saved tables)
--       build(p), refresh(p), live   the tab, as in a module's pages
--       slash(f, args)        "/cf class <key> ..."
--   })
--
-- Newer tools are feature cards (Core/Features.lua) on a tab of their own:
--
--   if CF.Class.Page({ "DRUID", "ROGUE" }, { key, label, summary, note }) then
--       CF:NewFeature("class", { page = key, ... })
--   end
--
-- Only features for your class are kept, and the section only appears when
-- your class has at least one. The section is named after your class.

local _, CF = ...
local W = CF.W

local className, classToken = UnitClass("player")
local features = {}

local M   -- created with the first feature for this class

CF.Class = {}

-- Makes the section with the first thing in it for this class.
local function Ensure()
    if M then return end
    M = CF:NewModule("class", {
        title = className or "Class",
        short = "Reminders and tools for your class",
        description = "Tools for your class.",
        defaults = {},
        charDefaults = {},
        pages = {},
        settings = {},
    })
    CF.Class.module = M

    function M:OnLogin()
        for _, feat in ipairs(features) do
            feat.db, feat.char = self.db[feat.key], self.char[feat.key]
            if feat.OnLogin then feat:OnLogin() end
        end
    end

    function M:slash(msg)
        local key, rest = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
        key = (key or ""):lower()
        for _, feat in ipairs(features) do
            if feat.key == key then
                if feat.slash then feat:slash(rest) else CF.Open("class", key) end
                return
            end
        end
        if key == "help" then
            CF.Print("commands:", className)
            print("   /cf class  - open the " .. (className or "class") .. " section")
            for _, feat in ipairs(features) do
                print("   /cf class " .. feat.key .. "  - " .. feat.label)
            end
            return
        end
        CF.Open("class")
    end
end

local labels = {}
local function Describe(label)
    labels[#labels + 1] = label
    M.description = "Tools for your class: " .. table.concat(labels, ", ") .. "."
end

function CF.Class.Add(class, f)
    if class ~= classToken then return end
    Ensure()
    features[#features + 1] = f
    M.defaults[f.key] = f.defaults or {}
    M.charDefaults[f.key] = f.charDefaults or {}
    for path, kind in pairs(f.settings or {}) do M.settings[f.key .. "." .. path] = kind end
    M.pages[#M.pages + 1] = { key = f.key, label = f.label, build = f.build, refresh = f.refresh, live = f.live }
    Describe(f.summary or f.label)
end

function CF.Class.Page(classes, def)
    local mine = classes == "ALL"
    for _, class in ipairs(mine and {} or classes) do mine = mine or class == classToken end
    if not mine then return false end
    Ensure()
    M.pages[#M.pages + 1] = CF.FeaturePage("class", def)
    Describe(def.summary or def.label)
    return true
end

function CF.Class.Token() return classToken end
