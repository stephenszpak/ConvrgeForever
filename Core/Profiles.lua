-- Profiles: named copies of every setting (not data: item counts, gold history
-- and the like are left alone). Each character uses one; the settings in
-- ConvrgeForeverDB are always the active profile's, and they're swapped at login
-- when this character uses a different one. A swap in the window needs a reload.
--
--   ConvrgeForeverDB.profiles = { active = name, list = { [name] = values }, chars = { [GUID] = name } }
--   values = { ["gold.widget.show"] = true, ["qol.features"] = { ... }, ["modules"] = { ... } }
--
-- Which saved values are settings: every default of a module that isn't an empty
-- table (those hold data), its features, and what it lists in
--   settings = { ["widget.pos"] = "point", ["on"] = "flags" }
-- for the ones with no default to go by: a "point" is a position { point, relPoint,
-- x, y }, "flags" is { [name] = true/false }.

local _, CF = ...
local P = {}
CF.Profiles = P

local DEFAULT = "Default"

---------------------------------------------------------------------------
-- Which values are settings
---------------------------------------------------------------------------
local GENERAL = {
    { path = "general.minimap.hide", like = false },
    { path = "general.minimap.angle", like = 200 },
    { path = "general.menuButton.hide", like = false },
    { path = "general.pins", like = { "" } },
    { path = "general.accent", like = { 1, 1, 1 }, optional = true },
    { path = "general.accentFrom", like = "", optional = true },
    { path = "general.euiLook", like = false, optional = true },
    { path = "general.theme", like = "", optional = true },
    { path = "general.font", like = "", optional = true },
    { path = "general.gradient", like = false, optional = true },
    { path = "general.barStyle", like = "", optional = true },
    { path = "layout.scale", kind = "numbers" },
    { path = "layout.points", kind = "points" },
    { path = "modules", kind = "flags" },
}

local function Walk(out, prefix, defaults)
    for k, v in pairs(defaults) do
        if type(k) == "string" then
            local path = prefix .. "." .. k
            if type(v) ~= "table" or #v > 0 then
                out[#out + 1] = { path = path, like = v }
            elseif next(v) then
                Walk(out, path, v)
            end
        end
    end
end

function P.Settings()
    local out = {}
    for _, s in ipairs(GENERAL) do out[#out + 1] = s end
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        Walk(out, key, m.defaults or {})
        for path, kind in pairs(m.settings or {}) do out[#out + 1] = { path = key .. "." .. path, kind = kind } end
        if m.features then out[#out + 1] = { path = key .. ".features", kind = "features", module = m } end
    end
    return out
end

local function Get(path)
    local t = CF.db
    for k in path:gmatch("[^.]+") do
        if type(t) ~= "table" then return nil end
        t = t[k]
    end
    return t
end

local function Put(path, v)
    local t, last = CF.db, nil
    for k in path:gmatch("[^.]+") do
        if last then
            if type(t[last]) ~= "table" then
                if v == nil then return end
                t[last] = {}
            end
            t = t[last]
        end
        last = k
    end
    t[last] = v
end

---------------------------------------------------------------------------
-- Checking values that came from a text
---------------------------------------------------------------------------
local POINTS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }

local function IsPoint(v)
    return type(v) == "table" and POINTS[v[1]] and POINTS[v[2]] and type(v[3]) == "number" and type(v[4]) == "number"
end
local function Every(v, test)
    if type(v) ~= "table" then return false end
    for k, x in pairs(v) do if type(k) ~= "string" or not test(x) then return false end end
    return true
end
local function Alike(v, like)
    if type(v) ~= type(like) then return false end
    if type(like) ~= "table" then return true end
    for i, x in ipairs(like) do if type(v[i]) ~= type(x) then return false end end
    return true
end

local KIND = {
    point = IsPoint,
    points = function(v) return Every(v, IsPoint) end,
    flags = function(v) return Every(v, function(x) return type(x) == "boolean" end) end,
    numbers = function(v) return Every(v, function(x) return type(x) == "number" and x >= 0.5 and x <= 2 end) end,
    features = function(v) return Every(v, function(x) return type(x) == "table" end) end,
}

-- Keeps only the settings we know, of the right type.
local function Clean(values)
    local out, dropped = {}, 0
    local known = {}
    for _, s in ipairs(P.Settings()) do known[s.path] = s end
    for path, v in pairs(values) do
        local s = known[path]
        local ok = s and (s.kind and KIND[s.kind](v) or (not s.kind and Alike(v, s.like)))
        if ok and s.kind == "features" then
            local list = {}
            for key, opts in pairs(v) do
                local f = s.module.featureByKey[key]
                if f then
                    local t = { on = opts.on == true, version = type(opts.version) == "number" and opts.version or nil }
                    for _, o in ipairs(f.options or {}) do
                        if o.key and o.default ~= nil and Alike(opts[o.key], o.default) then t[o.key] = opts[o.key] end
                    end
                    list[key] = t
                end
            end
            v = list
        end
        if ok then out[path] = v else dropped = dropped + 1 end
    end
    return out, dropped
end

---------------------------------------------------------------------------
-- Copying settings out and back
---------------------------------------------------------------------------
-- into: an older copy to update. Settings this character doesn't have (another
-- class's tools) keep what's in it.
function P.Capture(into)
    into = into or {}
    local modules = into.modules or {}
    for _, s in ipairs(P.Settings()) do into[s.path] = CF.DeepCopy(Get(s.path)) end
    -- A module nobody has touched isn't in db.modules, and that means on: say so.
    -- "class" only exists while a class with tools is logged in, but has to be kept.
    for _, key in ipairs(CF.moduleOrder) do modules[key] = CF:IsModuleEnabled(key) end
    modules.class = CF:IsModuleEnabled("class")
    into.modules = modules
    return into
end

-- Settings the copy doesn't have go back to their defaults.
function P.Restore(values)
    local all = P.Settings()
    for _, s in ipairs(all) do Put(s.path, CF.DeepCopy(values[s.path])) end
    CF.FillDefaults()
    -- A module the profile says nothing about is newer than the profile: off.
    local on = values.modules or {}
    for _, key in ipairs(CF.moduleOrder) do CF.db.modules[key] = on[key] == true end
end

---------------------------------------------------------------------------
-- Profiles
---------------------------------------------------------------------------
local function Store()
    local s = CF.db.profiles
    if type(s) ~= "table" then s = {}; CF.db.profiles = s end
    s.active, s.list, s.chars = s.active or DEFAULT, s.list or {}, s.chars or {}
    s.list[s.active] = s.list[s.active] or {}
    return s
end

local function Me() return CF.Plain(UnitGUID("player")) end

function P.Active() return Store().active end
function P.Names()
    local n = {}
    for name in pairs(Store().list) do n[#n + 1] = name end
    table.sort(n)
    return n
end
function P.UsedBy(name)
    local n = 0
    for _, p in pairs(Store().chars) do if p == name then n = n + 1 end end
    return n
end

local function Swap(name)
    local s = Store()
    if s.active == name then return false end
    s.list[s.active] = P.Capture(s.list[s.active])
    P.Restore(s.list[name])
    s.active = name
    return true
end

-- At login, before any module starts.
function P.Login()
    local s, me = Store(), Me()
    local mine = me and s.chars[me]
    if mine and s.list[mine] then
        if Swap(mine) then CF.Print("using your " .. mine .. " profile.") end
    elseif me then
        s.chars[me] = s.active
    end
end

-- This character uses another profile from now on. Reload after it.
function P.Use(name)
    local s, me = Store(), Me()
    if not s.list[name] then return false end
    if me then s.chars[me] = name end
    return Swap(name)
end

local function CleanName(name)
    name = strtrim(name or ""):gsub("[|%c]", ""):sub(1, 30)
    return name ~= "" and name or nil
end

-- A new profile starts as a copy of the settings you have now.
function P.New(name, values)
    name = CleanName(name)
    if not name then return nil, "Enter a name first." end
    local s = Store()
    if s.list[name] then return nil, "There's already a profile named " .. name .. "." end
    s.list[name] = values or P.Capture()
    return name
end

function P.Delete(name)
    local s = Store()
    if name == s.active then return nil, "That's the active profile." end
    s.list[name] = nil
    for guid, p in pairs(s.chars) do if p == name then s.chars[guid] = nil end end
    return true
end

-- Every module and feature off; options, positions and data are kept.
function P.AllOff()
    for _, key in ipairs(CF.moduleOrder) do
        CF.db.modules[key] = false
        for _, f in pairs(CF.db[key] and CF.db[key].features or {}) do if type(f) == "table" then f.on = false end end
    end
end

---------------------------------------------------------------------------
-- As text: "CF1:<checksum>:<base64>"
---------------------------------------------------------------------------
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local FROM = {}
for i = 1, 64 do FROM[B64:byte(i)] = i - 1 end

local function Encode64(s)
    local out = {}
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        for j = 3, 0, -1 do
            local d = math.floor(n / 64 ^ j) % 64
            out[#out + 1] = (j == 1 and not b or j == 0 and not c) and "=" or B64:sub(d + 1, d + 1)
        end
    end
    return table.concat(out)
end

local function Decode64(s)
    if #s % 4 ~= 0 or s:find("[^%w+/=]") then return nil end
    local out = {}
    for i = 1, #s, 4 do
        local n, pad = 0, 0
        for j = 0, 3 do
            local c = s:byte(i + j)
            if c == 61 then pad = pad + 1; n = n * 64
            else n = n * 64 + FROM[c] end
        end
        local t = string.char(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
        out[#out + 1] = t:sub(1, 3 - pad)
    end
    return table.concat(out)
end

local function Sum(s)
    local a, b = 1, 0
    for i = 1, #s do a = (a + s:byte(i)) % 65521; b = (b + a) % 65521 end
    return ("%04x%04x"):format(b, a)
end

-- T, F, n<number>; s<length>:<text> and {<key><value>...}
local function Write(v, out)
    local t = type(v)
    if t == "boolean" then out[#out + 1] = v and "T" or "F"
    elseif t == "number" then out[#out + 1] = ("n%.14g;"):format(v)
    elseif t == "string" then out[#out + 1] = "s" .. #v .. ":" .. v
    elseif t == "table" then
        out[#out + 1] = "{"
        for k, x in pairs(v) do
            if type(x) ~= "function" and type(x) ~= "userdata" then Write(k, out); Write(x, out) end
        end
        out[#out + 1] = "}"
    else error("can't write a " .. t) end
end

-- Read returns value, next position; nothing when the text is broken. Never runs the text as code.
local function Read(s, i, depth)
    local c = s:sub(i, i)
    if c == "T" then return true, i + 1 elseif c == "F" then return false, i + 1 end
    if c == "n" then
        local num, stop = s:match("^n([%d%.eE+-]+);()", i)
        num = tonumber(num)
        if num and num == num and math.abs(num) < 1e15 then return num, stop end
    elseif c == "s" then
        local len, from = s:match("^s(%d+):()", i)
        len = tonumber(len)
        if len and from + len - 1 <= #s then return s:sub(from, from + len - 1), from + len end
    elseif c == "{" and depth < 8 then
        local t = {}
        i = i + 1
        while s:sub(i, i) ~= "}" do
            local k, v
            k, i = Read(s, i, depth + 1)
            if i == nil or type(k) == "table" then return nil end
            v, i = Read(s, i, depth + 1)
            if i == nil then return nil end
            t[k] = v
        end
        return t, i + 1
    end
    return nil
end

-- Any table of plain values as text to share, and back. tag says what kind it is. Unpack returns
-- the table, or nil and "kind" (something else) or "broken". What's in it is somebody else's: check it.
function P.Pack(tag, value)
    local out = {}
    Write(value, out)
    local text = table.concat(out)
    return tag .. ":" .. Sum(text) .. ":" .. Encode64(text)
end
function P.Unpack(tag, text)
    text = (text or ""):gsub("%s+", "")
    if #text > 400000 then return nil, "kind" end
    local kind, sum, body = text:match("^(%w+):(%x+):(.+)$")
    if kind ~= tag then return nil, "kind" end
    local raw = Decode64(body)
    if not raw or Sum(raw) ~= sum then return nil, "broken" end
    local t, stop = Read(raw, 1, 0)
    if type(t) ~= "table" or stop ~= #raw + 1 then return nil, "broken" end
    return t
end

function P.Export(name)
    local s = Store()
    local values = name == s.active and P.Capture(CF.DeepCopy(s.list[name])) or s.list[name]
    return P.Pack("CF1", { name = name, values = values })
end

-- Returns name, values, how many settings were left out; or nil and why.
function P.Read(text)
    local t, why = P.Unpack("CF1", text)
    if why == "kind" then return nil, "That isn't a ConvrgeForever profile." end
    if not t or type(t.values) ~= "table" then
        return nil, "The text is damaged or cut off. Copy all of it and try again."
    end
    local values, dropped = Clean(t.values)
    return CleanName(type(t.name) == "string" and t.name) or "Imported", values, dropped
end

-- Adds it as a new profile, renaming it when the name is taken.
function P.Import(text)
    local name, values, dropped = P.Read(text)
    if not name then return nil, values end
    local base, n = name, 2
    while Store().list[name] do name = base:sub(1, 26) .. " " .. n; n = n + 1 end
    P.New(name, values)
    return name, dropped
end
