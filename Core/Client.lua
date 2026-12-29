-- Talking to the game safely: values the client hides, events, work that has to
-- wait for combat to end, and a log of our own errors for /cf report. Loaded
-- first, so everything else can use it.
--
-- Hidden ("secret") values: in combat, encounters and PvP the client can hand
-- addons values that error when compared, joined to text or calculated with.
--   CF.IsSecret(v)        is it one of those
--   CF.Plain(v)           v, or nil when it's hidden
--   CF.Read(fn, ...)      "value", v   |   "hidden"   |   "none"
--   CF.Restricted()       an addon restriction is on (or starting): auras may be hidden
--   CF.AurasReadable()    out of combat and unrestricted: buffs read now can be trusted
-- Never treat "hidden" as "missing": say it's unknown instead.

local ADDON, CF = ...

CF.IsSecret = issecretvalue or function() return false end
local IsSecret = CF.IsSecret

function CF.Plain(v)
    if v == nil or IsSecret(v) then return nil end
    return v
end

function CF.Read(fn, ...)
    if type(fn) ~= "function" then return "none" end
    local ok, v = pcall(fn, ...)
    if not ok then return "none" end
    if IsSecret(v) then return "hidden" end
    if v == nil then return "none" end
    return "value", v
end

-- Anything but "Inactive" counts: while a restriction is activating it isn't
-- enforced yet, but values may already be hidden. nil when the client can't say.
-- skipMap: leave out the one that stands for being in an instance at all.
local function RestrictionOn(skipMap)
    local RA = C_RestrictedActions
    if not (RA and RA.GetAddOnRestrictionState and Enum and Enum.AddOnRestrictionType) then return nil end
    local inactive = Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive or 0
    for _, t in pairs(Enum.AddOnRestrictionType) do
        if t ~= Enum.AddOnRestrictionType.Chat and not (skipMap and t == Enum.AddOnRestrictionType.Map) then
            local ok, state = pcall(RA.GetAddOnRestrictionState, t)
            if ok and state ~= inactive then return true end
        end
    end
    return false
end

function CF.Restricted()
    local on = RestrictionOn()
    if on == nil then return InCombatLockdown() and true or false end
    return on
end

function CF.AurasReadable()
    if InCombatLockdown() then return false end
    -- In an instance between fights the client may say openly that auras aren't hidden.
    local S = C_Secrets
    local hidden = S and S.ShouldAurasBeSecret and CF.Plain(S.ShouldAurasBeSecret())
    if hidden then return false end
    return not RestrictionOn(hidden == false)
end

---------------------------------------------------------------------------
-- Errors: kept for /cf report, and still handed to the game's error handler
---------------------------------------------------------------------------
CF.log = {}
local LOG_MAX = 30

function CF.Caught(label, err)
    local text = label .. ": " .. tostring(err)
    for _, e in ipairs(CF.log) do
        if e.text == text then e.n = e.n + 1; return end   -- once is enough for the handler
    end
    if #CF.log >= LOG_MAX then table.remove(CF.log, 1) end
    CF.log[#CF.log + 1] = { text = text, n = 1 }
    local handler = geterrorhandler and geterrorhandler()
    if handler then handler(text) end
end

-- Runs fn(...); an error is logged instead of stopping the caller. Returns ok, result.
function CF.Try(label, fn, ...)
    local ok, r, second, third = pcall(fn, ...)
    if not ok then CF.Caught(label, r) end
    return ok, r, second, third
end

---------------------------------------------------------------------------
-- Events: CF.On(event, fn) calls fn(...) with the event's arguments
---------------------------------------------------------------------------
local bus = CreateFrame("Frame")
local handlers = {}   -- [event] = { fn, ... }

-- Returns false when the client doesn't know the event.
function CF.On(event, fn)
    local list = handlers[event]
    if not list then
        if not pcall(bus.RegisterEvent, bus, event) then return false end
        list = {}
        handlers[event] = list
    end
    list[#list + 1] = fn
    return true
end

function CF.Off(event, fn)
    local list = handlers[event]
    if not list then return end
    -- A new list, so an event being handled right now isn't disturbed.
    local new = {}
    for _, f in ipairs(list) do if f ~= fn then new[#new + 1] = f end end
    if #new == 0 then
        handlers[event] = nil
        bus:UnregisterEvent(event)
    else
        handlers[event] = new
    end
end

bus:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if not list then return end
    for i = 1, #list do CF.Try(event, list[i], ...) end
end)

---------------------------------------------------------------------------
-- After combat: protected frames can't be moved, shown or set up in combat
---------------------------------------------------------------------------
local waiting, order = {}, {}

-- Runs fn now, or when combat ends. A newer call with the same key replaces the
-- one waiting. Returns true when it ran right away.
function CF.AfterCombat(key, fn)
    if not InCombatLockdown() then
        waiting[key] = nil
        CF.Try(key, fn)
        return true
    end
    if not waiting[key] then order[#order + 1] = key end
    waiting[key] = fn
    return false
end

CF.On("PLAYER_REGEN_ENABLED", function()
    local run, keys = waiting, order
    waiting, order = {}, {}
    for _, key in ipairs(keys) do
        if run[key] then CF.Try(key, run[key]) end
    end
end)

---------------------------------------------------------------------------
-- /cf report
---------------------------------------------------------------------------
-- About how many KB a saved table takes. Texts used twice are counted once.
local function Size(root)
    local seen, todo, n, bytes = { [root] = true }, { root }, 1, 0
    local function See(v)
        local t = type(v)
        if t ~= "table" and t ~= "string" or seen[v] then return end
        seen[v] = true
        if t == "string" then bytes = bytes + 24 + #v else n = n + 1; todo[n] = v end
    end
    while n > 0 do
        local t = todo[n]
        todo[n], n = nil, n - 1
        bytes = bytes + 64
        for k, v in next, t do bytes = bytes + 40; See(k); See(v) end
    end
    return bytes / 1024
end

-- What the addon takes, without what was used up and waits to be cleaned (cleaning makes the game
-- stop for a moment, so never in combat), and the saved data that's big.
local function Memory(Add)
    if UpdateAddOnMemoryUsage and GetAddOnMemoryUsage and not InCombatLockdown() then
        UpdateAddOnMemoryUsage()
        local before = CF.Plain(GetAddOnMemoryUsage("ConvrgeForever")) or 0
        collectgarbage()
        UpdateAddOnMemoryUsage()
        local after = CF.Plain(GetAddOnMemoryUsage("ConvrgeForever")) or 0
        Add("Memory: %.1f MB in use, %.1f MB before cleaning up", after / 1024, before / 1024)
    end
    local list, all = {}, 0
    for where, db in pairs({ [""] = ConvrgeForeverDB or {}, [" (character)"] = ConvrgeForeverCharDB or {} }) do
        for key, v in pairs(db) do
            local kb = type(v) == "table" and Size(v) or 0
            all = all + kb
            if kb >= 50 then list[#list + 1] = { tostring(key) .. where, kb } end
        end
    end
    table.sort(list, function(a, b) return a[2] > b[2] end)
    for i, e in ipairs(list) do list[i] = ("%s %.1f"):format(e[1], e[2] / 1024) end
    Add("Saved data: about %.1f MB%s", all / 1024, #list > 0 and " (" .. table.concat(list, ", ") .. ")" or "")
end

function CF.Report()
    local out = {}
    local function Add(...) out[#out + 1] = string.format(...) end
    local v, build = GetBuildInfo()
    Add("ConvrgeForever %s, client %s (%s), %s", CF.version, tostring(v), tostring(build), GetLocale and GetLocale() or "?")
    Add("EllesmereUI: %s", CF.AddOnLoaded("EllesmereUI") and (CF.W.EUI() and "yes, using its skin" or "yes, using our own look") or "no")
    Add("Secret values right now: %s", CF.Restricted() and "yes" or "no")
    for _, key in ipairs(CF.moduleOrder) do
        local m = CF.modules[key]
        local on = {}
        for _, f in ipairs(m.features or {}) do
            if f.db and f.db.on then on[#on + 1] = f.key .. (f.failed and " (failed)" or "") end
        end
        Add("%s: %s%s", key, m.failed and "FAILED" or m.running and "on" or "off",
            #on > 0 and (" [" .. table.concat(on, ", ") .. "]") or "")
    end
    CF.Try("report memory", Memory, Add)
    Add("Errors: %d", #CF.log)
    for _, e in ipairs(CF.log) do Add("  x%d %s", e.n, e.text) end
    return table.concat(out, "\n")
end
