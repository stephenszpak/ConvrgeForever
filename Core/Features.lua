-- Features: small switches inside a module, each off until the player turns it
-- on, and switched on or off at once without a reload.
--
--   CF:NewFeature("qol", {
--       key, label, tip
--       page      the module page its card is on (see CF.FeaturePage)
--       group     heading over it on that page
--       options   { { key, label, tip, kind, default, ... }, ... }
--                 kind = "check" | "choice" (choices = { { value, label } })
--                      | "stepper" (min, max, step, big) | "color" ({ r, g, b })
--                      | "text" (width) | "button" (click = fn(f)) | "note" | "head" (a heading)
--                 chip = a short name: a switch for a place it shows, drawn as a chip among its like
--                 when = fn(f): the option is greyed out while it returns false
--                 was = an older default: see `version`
--                 With nine or more, sort them into groups in Groups.lua
--       version   2 or more: goes up when defaults change. Whoever still has an option's `was`
--                 gets its new default, once
--       events    { EVENT = function(f, ...) end }   only while it's on
--       Enable(f), Disable(f)    for anything that has to be set up and undone
--       Changed(f, option)       an option changed while it's on
--       Sample(f, stage)         a copy of it for the preview beside its settings: see Preview.lua
--   })
--
-- There's no way to ship one switched on: that's the point (tools/tests checks it).
--
-- In a feature: f:Opt("key"), f:SetOpt("key", v), f.active, and these, which stop
-- by themselves when it's switched off:
--   f:After(seconds, fn)   f:Every(seconds, fn)   f:Hook(table or nil, "Name", fn)
--
-- Saved in ConvrgeForeverDB[module].features[key] = { on, <option> = value }.

local _, CF = ...

local F = {}
F.__index = F

function CF:NewFeature(moduleKey, def)
    local m = assert(self.modules[moduleKey], "no module " .. tostring(moduleKey))
    assert(def.key and def.label, "a feature needs a key and a label")
    assert(def.on == nil and def.default == nil, def.key .. ": features always start off")
    m.features, m.featureByKey = m.features or {}, m.featureByKey or {}
    assert(not m.featureByKey[def.key], "two features called " .. def.key)
    def.module = m
    def.run = 0     -- goes up on every switch, so older timers and hooks know they're done
    setmetatable(def, F)
    m.features[#m.features + 1] = def
    m.featureByKey[def.key] = def
    return def
end

function CF:Feature(moduleKey, key)
    local m = self.modules[moduleKey]
    return m and m.featureByKey and m.featureByKey[key]
end

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------
-- Is a saved value still an older default? Colors are tables, so what's in them counts;
-- with more than one older default, `was` is a list of those colors.
local function Was(v, was)
    if type(was) == "table" and type(was[1]) == "table" then
        for _, w in ipairs(was) do if Was(v, w) then return true end end
        return false
    end
    if type(was) ~= "table" or type(v) ~= "table" then return v == was end
    for k in pairs(was) do if v[k] ~= was[k] then return false end end
    for k in pairs(v) do if was[k] == nil then return false end end
    return true
end

-- Points every feature of a module at its saved settings, with defaults filled in.
function CF.LoadFeatures(m)
    if not m.features then return end
    m.db.features = m.db.features or {}
    for _, f in ipairs(m.features) do
        local db = m.db.features[f.key]
        if type(db) ~= "table" then db = {}; m.db.features[f.key] = db end
        db.on = db.on == true
        for _, o in ipairs(f.options or {}) do
            if f.version and (db.version or 1) < f.version and o.was ~= nil and Was(db[o.key], o.was) then db[o.key] = nil end
            if o.key and o.default ~= nil and type(db[o.key]) ~= type(o.default) then db[o.key] = CF.DeepCopy(o.default) end
        end
        if f.version then db.version = f.version end
        f.db = db
    end
end

function F:Opt(key) return self.db and self.db[key] end

function F:SetOpt(key, v)
    self.db[key] = v
    if self.active and self.Changed then CF.Try(self.key, self.Changed, self, key) end
    if CF.Preview then CF.Preview.Changed(self) end
end

---------------------------------------------------------------------------
-- On and off
---------------------------------------------------------------------------
function F:Apply()
    local want = self.db and self.db.on and self.module.running and not self.failed or false
    if want == (self.active or false) then return end
    self.active = want
    self.run = self.run + 1
    if want then
        self.bound = {}
        for event, fn in pairs(self.events or {}) do
            local handler = function(...) if self.active then fn(self, ...) end end
            if CF.On(event, handler) then self.bound[event] = handler end
        end
        if self.Enable then
            local ok = CF.Try(self.key, self.Enable, self)
            if not ok then
                -- Half set up is worse than off. It stays ticked, and gets another go after a reload.
                self.failed = true
                self:Apply()
            end
        end
    else
        for event, handler in pairs(self.bound or {}) do CF.Off(event, handler) end
        self.bound = nil
        if self.Disable then CF.Try(self.key, self.Disable, self) end
    end
end

function F:Set(on)
    if not self.db then return end
    self.db.on = on and true or false
    if on then self.failed = nil end
    self:Apply()
    if CF.UpdateNav then CF.UpdateNav() end      -- the window counts what's on
end

function CF.StartFeatures(m)
    for _, f in ipairs(m.features or {}) do f:Apply() end
end

---------------------------------------------------------------------------
-- Helpers that end with the feature
---------------------------------------------------------------------------
function F:After(seconds, fn)
    local run = self.run
    C_Timer.After(seconds, function() if self.active and self.run == run then CF.Try(self.key, fn, self) end end)
end

function F:Every(seconds, fn)
    local run, ticker = self.run, nil
    ticker = C_Timer.NewTicker(seconds, function()
        if self.active and self.run == run then CF.Try(self.key, fn, self) else ticker:Cancel() end
    end)
    return ticker
end

-- hooksecurefunc can't be undone, so each is made once and does nothing while off.
function F:Hook(t, name, fn)
    self.hooks = self.hooks or {}
    local id = tostring(t) .. "." .. name
    if self.hooks[id] ~= nil then self.hooks[id] = fn return true end
    if type((t or _G)[name]) ~= "function" then return false end
    self.hooks[id] = fn
    local function Run(...) if self.active then CF.Try(self.key, self.hooks[id], self, ...) end end
    if t then hooksecurefunc(t, name, Run) else hooksecurefunc(name, Run) end
    return true
end
