-- The fight probe's recordings (Probe.lua makes them): written out as short plain text once a fight is over, kept, and
-- shown on a page with buttons to copy them. Only the text is kept, so a night takes little room.
--
--   P.Store()              ConvrgeForeverDB.raid.probe = { recs, n, copied, session, open }
--                          recs[i] = { n, at, kind, name, zone, inst, id, diff, size, length, ok, kill, text }
--   P.Keep(record)         files a finished one; the oldest go when there are too many
--   P.Write(record)        its text
--   P.Copy(all)            the next part to paste, as text, and how many recordings are left after it
--   P.Session()            what the client has and says about itself, once per login

local _, CF = ...
local W = CF.W
local M, R = CF.modules.raid, CF.Raid
local P = R.Probe
local floor = math.floor

local MAX_RECS, MAX_TEXT = 40, 300000       -- letters of text all together
local PER_BOSS, PER_VISIT = 3, 3            -- pulls of one boss, and fights without a boss in one place
local PART = 30000                          -- letters to paste in one go
local HOURS = 3600

function P.Store()
    if not M.db then return nil end
    local s = M.db.probe
    if type(s) ~= "table" then s = {}; M.db.probe = s end
    if type(s.recs) ~= "table" then s.recs = {} end
    s.n, s.copied = tonumber(s.n) or 0, tonumber(s.copied) or 0
    return s
end

function P.Last() local s = P.Store(); return s and s.recs[#s.recs] end

function P.SeenLately(inst)
    for _, e in ipairs(P.Store().recs) do
        if e.kind == "out" and e.inst == inst and time() - e.at < 3 * HOURS then return true end
    end
end

---------------------------------------------------------------------------
-- Writing it out
---------------------------------------------------------------------------
local LETTER = { "v", "h", "-", "x" }
P.LEGEND = "v = readable, h = hidden, - = empty, x = refused; a number after a letter = how often, no number = every time. "
    .. "E events: who x times [fields]. L looks every 2 s: who x looks: what. Q what the client says it hides: y yes, n no. "
    .. "D hidden values given to a frame: did it draw. I readable spell IDs x times. T timeline: second+length s(ource) v(severity) #spell >ended second, state. "
    .. "C boss casts: second#spell. K interrupts. M addon messages: result codes, back = came back. R restrictions: second type state."

-- { 3, 0, 1 } as "v3-1", or one letter when it was the same all n times
local function Tally(c, from, to, n)
    local out, total, sorts, one = "", 0, 0, nil
    for i = from, to do
        local v = c[i] or 0
        if v > 0 then
            one = LETTER[i - from + 1]
            out, total, sorts = out .. one .. v, total + v, sorts + 1
        end
    end
    return sorts == 1 and total == n and one or out
end

local function Sorted(t, less)
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    table.sort(keys, less or function(a, b) return tostring(a) < tostring(b) end)
    return keys
end

local ORDER = { me = 1, pet = 2, group = 3, boss = 4, target = 5, focus = 6, plate = 7, other = 8, hidden = 9 }
local function ByKind(a, b) return (ORDER[a] or 20) < (ORDER[b] or 20) or (ORDER[a] or 20) == (ORDER[b] or 20) and a < b end

local function Looks(g, n)
    local out = {}
    for _, what in ipairs(Sorted(g)) do
        out[#out + 1] = what .. " " .. Tally(g[what], 1, 4, n)
    end
    return table.concat(out, ", ")
end

local function Counts(t)
    local out = {}
    for _, k in ipairs(Sorted(t)) do
        if type(t[k]) == "number" then out[#out + 1] = ("%s x%d"):format(k, t[k]) end
    end
    return table.concat(out, ", ")
end

local WHAT = { boss = "BOSS", fight = "FIGHT", bg = "BATTLEGROUND", out = "ENTERED", test = "TEST" }
local TYPES = { [0] = "combat", "encounter", "challenge", "match", "map", "chat" }
local STATES = { [0] = "off", "starting", "on" }

function P.Clock(s) s = floor(s or 0); return ("%d:%02d"):format(s / 60, s % 60) end

function P.Write(r)
    local out = {}
    local function Add(...) out[#out + 1] = string.format(...) end
    local function List(letter, t, fn)
        if #t == 0 then return end
        local s = {}
        for i, v in ipairs(t) do s[i] = fn(v) end
        out[#out + 1] = letter .. " " .. table.concat(s, " ")
    end

    Add("len %s, combat %ds, group %d%s%s%s%s", P.Clock(r.last), r.combat or 0, r.group or 0,
        r.reloads and (", reloads " .. r.reloads) or "", r.why and (", " .. r.why) or "", r.match and (", match " .. r.match .. "s") or "",
        r.ticks and (", look %.2f ms, worst %.2f"):format(r.ms / r.ticks, r.msMax) or "")
    local states = {}
    for i = 0, 5 do states[#states + 1] = TYPES[i] .. " " .. (STATES[r.states[i + 1]] or "?") end
    Add("R start: %s", table.concat(states, ", "))
    List("R", r.res, function(e) return ("%s %s %s;"):format(e[1], TYPES[e[2]] or "?", STATES[e[3]] or "?") end)
    List("R messages locked:", r.lock, function(e) return e[1] .. (e[2] == 1 and " yes;" or " no;") end)

    local yn = {}
    for _, k in ipairs(Sorted(r.yn)) do
        local c, s = r.yn[k], ""
        for i, letter in ipairs({ "y", "n", "h", "-" }) do if c[i] > 0 then s = s .. letter .. c[i] end end
        yn[#yn + 1] = k .. " " .. s
    end
    if #yn > 0 then Add("Q %s", table.concat(yn, ", ")) end

    for _, event in ipairs(Sorted(r.ev)) do
        local fields, parts = P.FIELDS[event] or {}, {}
        for _, kind in ipairs(Sorted(r.ev[event], ByKind)) do
            local c = r.ev[event][kind]
            local s = {}
            for i, name in ipairs(fields) do
                s[#s + 1] = name .. " " .. Tally(c, i * 3 - 1, i * 3 + 1, c[1])
            end
            parts[#parts + 1] = (kind == "all" and "" or kind .. " ") .. "x" .. c[1] .. (#s > 0 and " [" .. table.concat(s, ", ") .. "]" or "")
        end
        Add("E %s: %s", event, table.concat(parts, "; "))
    end
    for _, kind in ipairs(Sorted(r.filtered, ByKind)) do Add("E for %s only: %s", kind, Counts(r.filtered[kind])) end

    for _, kind in ipairs(Sorted(r.sm, ByKind)) do Add("L %s x%d: %s", kind, r.looks[kind] or 0, Looks(r.sm[kind], r.looks[kind])) end
    if next(r.draw) then
        local ok, no = {}, {}
        for _, k in ipairs(Sorted(r.draw)) do
            if r.draw[k] == "ok" then ok[#ok + 1] = k else no[#no + 1] = k .. " (" .. r.draw[k] .. ")" end
        end
        if #ok > 0 then Add("D drew: %s", table.concat(ok, ", ")) end
        if #no > 0 then Add("D refused: %s", table.concat(no, "; ")) end
    end

    for _, kind in ipairs(Sorted(r.ids, ByKind)) do
        local t, s = r.ids[kind], {}
        for _, id in ipairs(Sorted(t, function(a, b)
            if type(a) ~= type(b) then return type(a) == "number" end
            return a < b
        end)) do
            if id ~= "n" then s[#s + 1] = t[id] > 1 and id .. "x" .. t[id] or tostring(id) end
        end
        Add("I %s: %s", kind, table.concat(s, " "))
    end
    if next(r.creatures) then Add("I creatures: %s", table.concat(Sorted(r.creatures), " ")) end

    if next(r.timeline) then Add("T given: %s", Looks(r.timeline)) end
    if next(r.timelineAsk) then Add("T asked: %s", Looks(r.timelineAsk)) end
    List("T", r.tl, function(e)
        return ("%s+%ss%dv%d%s%s"):format(e[1], e[2], e[3], e[4], e[5] > 0 and "#" .. e[5] or "", e[6] and (">" .. e[6] .. "," .. e[7]) or "")
    end)
    if next(r.warning) then Add("T warnings: %s", Looks(r.warning)) end
    List("T warned:", r.warn, function(e) return ("%s+%sv%d"):format(e[1], e[2], e[3]) end)
    List("C", r.casts, function(e) return e[1] .. (e[2] > 0 and "#" .. e[2] or "") end)
    List("C yells and emotes:", r.yells, tostring)
    List("C boss mod bars:", r.bars, function(e) return ("%s+%s%s"):format(e[1], e[2], e[3] ~= 0 and "#" .. e[3] or "") end)

    if r.kick.n then
        Add("K x%d: %s; %s", r.kick.n, Looks(r.kick.sm, r.kick.n), Counts({ ["by me"] = r.kick.me, ["by group"] = r.kick.group, ["by other"] = r.kick.other,
            ["just before: nobody cast"] = r.kick.near0, ["one did"] = r.kick.near1, ["several did"] = r.kick.near2, ["I did"] = r.kick.mine }))
    end
    local c, m = r.comm, {}
    if c.self then m[#m + 1] = "to myself " .. Counts(c.self) end
    if c.back then for i, n in pairs(c.back) do m[#m + 1] = ("back (name written way %d) x%d"):format(i, n) end end
    if c.group then m[#m + 1] = "to group " .. Counts(c.group) end
    if c.echo then m[#m + 1] = "my group message back x" .. c.echo end
    if c.fromOthers then m[#m + 1] = "from another probe x" .. c.fromOthers end
    if c.hidden then m[#m + 1] = "arrived with a hidden prefix x" .. c.hidden end
    if #m > 0 then Add("M %s", table.concat(m, "; ")) end

    if next(r.blocked) then Add("! the game blocked: %s", Counts(r.blocked)) end
    for _, k in ipairs(Sorted(r.bad)) do Add("! %s x%d: %s", k, r.bad[k][1], r.bad[k][2]) end
    return table.concat(out, "\n")
end

function P.Heading(e)
    return ("== %d %s %s%s | %s (%s) | %s%s%s%s"):format(e.n, WHAT[e.kind] or "?", e.name or "",
        e.id and (" (" .. e.id .. ")") or "", e.zone or "?", tostring(e.inst or "?"), date("%Y-%m-%d %H:%M", e.at),
        e.diff and (" | difficulty " .. e.diff .. ", size " .. (e.size or "?")) or "",
        e.ok and (e.ok == 1 and " | killed" or " | not killed") or "", e.kill and " | BOSS_KILL came" or "")
end

---------------------------------------------------------------------------
-- What the client has
---------------------------------------------------------------------------
local function Version(addon)
    local get = C_AddOns and C_AddOns.GetAddOnMetadata
    return CF.AddOnLoaded(addon) and (get and R.Ask(get, addon, "Version") or "yes") or "no"
end
local function Said(v) if v == nil then return "?" end return tostring(v) end

-- Every function the probe asks, to list those this client doesn't have.
local NEEDS = "UnitCastingInfo UnitChannelInfo UnitCastingDuration UnitChannelDuration UnitSpellTargetName UnitSpellTargetClass UnitCreatureID "
    .. "UnitHealthPercent UnitPowerPercent UnitGetTotalAbsorbs UnitThreatSituation UnitDetailedThreatSituation UnitTokenFromGUID UnitNameFromGUID "
    .. "UnitClassFromGUID C_UnitAuras.GetUnitAuraInstanceIDs C_UnitAuras.GetAuraDataByAuraInstanceID C_UnitAuras.GetAuraDuration "
    .. "C_UnitAuras.GetAuraApplicationDisplayCount C_Spell.GetSpellCooldown C_Spell.GetSpellCooldownDuration C_Spell.IsSpellImportant "
    .. "C_LossOfControl.GetActiveLossOfControlDataCountByUnit C_LossOfControl.GetActiveLossOfControlDuration C_DamageMeter.GetCombatSessionFromType "
    .. "C_EncounterTimeline.GetEventInfo C_EncounterTimeline.GetEventTimer C_EncounterTimeline.AddScriptEvent C_EncounterEvents.GetEventList "
    .. "C_InstanceEncounter.IsEncounterInProgress C_Secrets.ShouldUnitSpellCastBeSecret C_VoiceChat.SpeakText C_CurveUtil.CreateCurve issecretvalue"

local told
function P.Session()
    if told then return end
    told = true
    local s = P.Store()
    local out = {}
    local function Add(...) out[#out + 1] = string.format(...) end
    local v, build = GetBuildInfo()
    Add("S ConvrgeForever %s, client %s (%s), %s, %s, level %s", CF.version, Said(v), Said(build), GetLocale and GetLocale() or "?",
        Said(CF.Plain((select(2, UnitClass("player"))))), Said(R.Ask(UnitLevel, "player")))
    local T, N, E, X, V, D = C_EncounterTimeline, C_EncounterWarnings, C_EncounterEvents, C_Secrets, C_CooldownViewer, C_DamageMeter
    local cvar = C_CVar and C_CVar.GetCVar or GetCVar
    local events = R.Ask(E and E.GetEventList)
    Add("S timeline: here %s, available %s, on %s, window loaded %s, setting %s; warnings: here %s, available %s, on %s, setting %s; %s events listed",
        Said(T ~= nil), Said(R.Ask(T and T.IsFeatureAvailable)), Said(R.Ask(T and T.IsFeatureEnabled)), Said(CF.AddOnLoaded("Blizzard_EncounterTimeline")),
        Said(R.Ask(cvar, "encounterTimelineEnabled")), Said(N ~= nil), Said(R.Ask(N and N.IsFeatureAvailable)), Said(R.Ask(N and N.IsFeatureEnabled)),
        Said(R.Ask(cvar, "encounterWarningsEnabled")), type(events) == "table" and #events or "?")
    Add("S hiding built in %s, combat log closed to addons %s, cooldown manager %s, damage meter %s", Said(R.Ask(X and X.HasSecretRestrictions)),
        Said(R.Ask(C_CombatLog and C_CombatLog.IsCombatLogRestricted)), Said(R.Ask(V and V.IsCooldownViewerAvailable)), Said(R.Ask(D and D.IsDamageMeterAvailable)))
    local dbm, bw = _G.DBM, _G.BigWigsLoader
    Add("S DBM %s, callbacks %s; BigWigs %s, messages %s; EllesmereUI %s", Version("DBM-Core"), Said(type(dbm) == "table" and dbm.RegisterCallback ~= nil),
        Version("BigWigs"), Said(type(bw) == "table" and bw.RegisterMessage ~= nil), Version("EllesmereUI"))
    -- How each spell is treated as a cast, an aura and a cooldown: 0 never hidden, 1 always, 2 depends
    if X and X.GetSpellCastSecrecy then
        local by = {}
        for _, id in ipairs(P.SPELLS) do
            local key = ("%s%s%s"):format(Said(R.Ask(X.GetSpellCastSecrecy, id)), Said(R.Ask(X.GetSpellAuraSecrecy, id)), Said(R.Ask(X.GetSpellCooldownSecrecy, id)))
            by[key] = (by[key] and by[key] .. " " or "") .. id
        end
        local parts = {}
        for _, key in ipairs(Sorted(by)) do parts[#parts + 1] = key .. ": " .. by[key] end
        Add("S spells as cast, aura, cooldown (0 never hidden, 1 always, 2 depends): %s", table.concat(parts, "; "))
        local power = {}
        for i = 0, 4 do power[#power + 1] = i .. "=" .. Said(R.Ask(X.GetPowerTypeSecrecy, i)) end
        Add("S power types: %s", table.concat(power, " "))
    end
    local gone = {}
    for path in NEEDS:gmatch("%S+") do
        local a, b = path:match("^([^.]+)%.?(.*)$")
        local t = _G[a]
        if b ~= "" then t = type(t) == "table" and t[b] or nil end
        if t == nil then gone[#gone + 1] = path end
    end
    if #gone > 0 then Add("S functions not there: %s", table.concat(gone, " ")) end
    s.session = table.concat(out, "\n")
end

---------------------------------------------------------------------------
-- Keeping it
---------------------------------------------------------------------------
local function Shortest(recs, same, keep)
    local n, at = 0, nil
    for i, e in ipairs(recs) do
        if same(e) then
            n = n + 1
            if not at or e.length < recs[at].length then at = i end
        end
    end
    if n > keep then table.remove(recs, at); return true end
end

local function Trim(recs, new)
    if new.kind == "boss" then Shortest(recs, function(e) return e.kind == "boss" and e.id == new.id and e.inst == new.inst end, PER_BOSS)
    elseif new.kind == "fight" then
        Shortest(recs, function(e) return e.kind == "fight" and e.inst == new.inst and new.at - e.at < 3 * HOURS end, PER_VISIT)
    elseif new.kind == "test" then
        Shortest(recs, function(e) return e.kind == "test" end, 1)
    end
    local all = 0
    for _, e in ipairs(recs) do all = all + #e.text end
    while #recs > 1 and (#recs > MAX_RECS or all > MAX_TEXT) do
        local at = 1
        for i, e in ipairs(recs) do if e.kind ~= "boss" and i < #recs then at = i break end end    -- bosses go last
        all = all - #recs[at].text
        table.remove(recs, at)
    end
end

function P.Keep(r)
    local s = P.Store()
    local ok, text = pcall(P.Write, r)
    s.n = s.n + 1
    local e = { n = s.n, at = r.wall, kind = r.kind, name = r.name, zone = r.zone, inst = r.inst, id = r.id, diff = r.diff, size = r.size,
        length = r.last, ok = r.ok, kill = r.kill, text = ok and text or "couldn't be written out" }
    s.recs[#s.recs + 1] = e
    Trim(s.recs, e)
    if P.feature:Opt("tell") then
        CF.Print(("fight probe saved %s, %s."):format(P.Title(e), P.Clock(e.length)), "Raid Tools")
    end
    P.Changed()
end

function P.Title(e)
    if e.kind == "boss" then return e.name or "a boss" end
    return (e.kind == "fight" and "a fight in %s" or e.kind == "bg" and "%s" or e.kind == "out" and "a look at %s before fighting"
        or "a try-out in %s"):format(e.zone or "?")
end

---------------------------------------------------------------------------
-- Copying
---------------------------------------------------------------------------
local function Head()
    local unknown = Sorted(P.unknown)
    return "CFPROBE1\n" .. P.LEGEND .. "\n" .. (P.Store().session or "S nothing recorded yet")
        .. (#unknown > 0 and "\nS events not there: " .. table.concat(unknown, " ") or "") .. (P.broken and "\n! probe: " .. P.broken or "")
end
local function Text(e) return P.Heading(e) .. "\n" .. e.text end

function P.CopyOne(e) return Head() .. "\n" .. Text(e) end

function P.Copy(all)
    local s = P.Store()
    if all then s.copied = 0 end
    local out, size, left = { Head() }, 0, 0
    for _, e in ipairs(s.recs) do
        if e.n > s.copied then
            local t = Text(e)
            if left == 0 and (size == 0 or size + #t <= PART) then
                out[#out + 1], size = t, size + #t
            else left = left + 1 end
        end
    end
    local taken = #out - 1
    if taken == 0 then return nil, 0 end
    -- They go in order, so the last one taken marks how far we are.
    local n = 0
    for _, e in ipairs(s.recs) do
        if e.n > s.copied then n = n + 1; if n == taken then s.copied = e.n break end end
    end
    return table.concat(out, "\n"), left
end

local function ShowCopy(all)
    local text, left = P.Copy(all)
    if not text then return CF.Print("nothing new to copy.", "Raid Tools") end
    W.TextBox("Fight Probe", left > 0 and ("Press Ctrl-C and paste it. %d more after this: press Copy new again."):format(left)
        or "Press Ctrl-C to copy it, then paste it where it's wanted.", text)
    P.Changed()
end

---------------------------------------------------------------------------
-- The pages
---------------------------------------------------------------------------
M.pages[#M.pages + 1] = CF.FeaturePage("raid", { key = "probe", label = "Fight Probe",
    note = "To learn what the game lets an addon see in a fight. Switch it on for a raid night and play as usual; it looks and counts, nothing more. "
        .. "What it recorded is under Recordings." })

local shown
function P.Changed() if shown and shown:IsVisible() then P.Refresh(shown) end end

function P.Refresh(p)
    local s, r = P.Store(), P.Recording()
    local new, data = 0, {}
    for i = #s.recs, 1, -1 do
        local e = s.recs[i]
        local fresh = e.n > s.copied
        if fresh then new = new + 1 end
        local title = P.Title(e)
        data[#data + 1] = {
            title = title:sub(1, 1):upper() .. title:sub(2),
            sub = ("%s%s"):format(date("%d %b, %H:%M", e.at), e.kind == "boss" and ", " .. (e.zone or "?") or ""),
            value = P.Clock(e.length),
            below = e.ok and (e.ok == 1 and "killed" or "not killed") or "",
            tag = fresh and { "not copied", W.GOLD[1], W.GOLD[2], W.GOLD[3] } or nil,
            button = { "Copy", function() W.TextBox(title, "Press Ctrl-C to copy it, then paste it where it's wanted.", P.CopyOne(e)) end },
        }
    end
    p.state:SetText(not P.feature.active and "The fight probe is off." or r and "Recording now."
        or "Waiting for a fight in a dungeon, raid or battleground.")
    p.list:SetData(data, "Nothing recorded yet. Switch the fight probe on and go fight something.")
    p.new.text:SetText(new > 0 and ("Copy new (%d)"):format(new) or "Copy new")
end

M.pages[#M.pages + 1] = {
    key = "probeLog", label = "Recordings",
    build = function(p)
        shown = p
        p.new = W.Primary(W.Button(p, "Copy new", 120, 24, function() ShowCopy() end))
        p.new:SetPoint("TOPLEFT")
        p.all = W.Button(p, "Copy all", 90, 24, function() ShowCopy(true) end)
        p.all:SetPoint("LEFT", p.new, "RIGHT", 8, 0)
        p.clear = W.Button(p, "Clear", 70, 24, function()
            W.Confirm("Delete all recordings of the fight probe?", "Delete", function() P.Clear() end)
        end)
        p.clear:SetPoint("LEFT", p.all, "RIGHT", 8, 0)
        p.state = W.Text(p, 11, 0.6, 0.6, 0.6)
        W.Span(p.state, p, 0, 34)
        p.list = W.Rows(p, 40, 8)
        p.list:SetPoint("TOPLEFT", 0, -58)
        p.list:SetPoint("BOTTOMRIGHT")
    end,
    refresh = function(p) shown = p; P.Refresh(p) end,
}

function P.Clear()
    local s = P.Store()
    s.recs, s.copied = {}, s.n
    P.Changed()
end

R.usage[#R.usage + 1] = "probe  - the fight probe; probe copy: its new recordings as text; probe test: try it for 20 seconds"
R.commands.probe = function(rest)
    rest = strtrim(rest or ""):lower()
    if rest == "copy" then ShowCopy()
    elseif rest == "test" then P.Try()
    else CF.Open("raid", "probe") end
end
