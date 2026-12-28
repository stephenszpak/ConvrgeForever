-- Time Played: adds up /played across every character on the account, on
-- every ruleset. Each login asks the server once (RequestTimePlayed) and keeps
-- the answer; the chat line it prints is hidden while we're the ones asking.
--
--   ConvrgeForeverDB.played.chars[charKey] = { name, realm, class, faction, level,
--       total, levelTime, seen, excluded, manual }
-- charKey is "<full name>-<CF.Ruleset()>", like Gold's (full name = first name and
-- surname, CF.PlayerName; keys from before surnames were used are taken over): the ruleset's name, or
-- "#<server ID>" when the client gives none. `guid` lets a character find its
-- entry again under a new key. `total` is in seconds;
-- `seen` is the time() it was recorded. The logged-in character's total keeps
-- counting from the last answer (M.Total), and is saved that way at logout.
-- `excluded` leaves a character out of the total; `manual` marks a time typed in
-- on the page (the next real /played for that character replaces it).
-- The server only answers for the logged-in character, so an alt is counted
-- once it has been logged into. Alts Gold or Stash already know about but we
-- haven't read yet are listed as "not read" (M.Pending); `hidden[charKey]`
-- keeps a removed one off that list until it logs in again.

local _, CF = ...
local W = CF.W
local C, GREY, GREEN, YELLOW = W.C, W.GREY, W.GREEN, W.YELLOW

local M = CF:NewModule("played", {
    title = "Time Played",
    short = "/played added up across all your characters",
    description = "Adds up /played across all your characters on every ruleset. Each character is read once at login.",
    defaults = {
        chars = {},          -- see the header
        hidden = {},         -- [charKey] = true: removed, don't list as not read
        askOnLogin = true,
        quiet = true,        -- hide the chat line when we ask
    },
})

local playerKey
local answeredAt          -- GetTime() of the last answer for this character
local asking              -- true between our request and its answer
local muted               -- chat frames we unregistered TIME_PLAYED_MSG from

local function Print(msg) CF.Print(msg, "Time Played") end

local function Plain(v)
    if v == nil or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end

---------------------------------------------------------------------------
-- Formatting and parsing
---------------------------------------------------------------------------
function M.Format(sec, short)
    sec = math.floor(sec or 0)
    local d = math.floor(sec / 86400)
    local h = math.floor(sec / 3600) % 24
    local m = math.floor(sec / 60) % 60
    if d > 0 then
        return short and ("%dd %dh"):format(d, h) or ("%dd %dh %dm"):format(d, h, m)
    elseif h > 0 then
        return ("%dh %dm"):format(h, m)
    end
    return ("%dm"):format(m)
end

-- "12d 4h 30m", "4h", "90m", "1d4h" or a plain number of hours. Returns seconds or nil.
function M.Parse(text)
    text = strtrim((text or ""):lower())
    if text == "" then return nil end
    local plain = tonumber(text)
    if plain then return plain >= 0 and math.floor(plain * 3600) or nil end
    local total, any = 0, false
    local rest = text:gsub("(%d+%.?%d*)%s*([dhms])%a*", function(n, unit)
        any = true
        n = tonumber(n)
        if unit == "d" then total = total + n * 86400
        elseif unit == "h" then total = total + n * 3600
        elseif unit == "m" then total = total + n * 60
        else total = total + n end
        return ""
    end)
    if not any or strtrim(rest:gsub(",", "")) ~= "" then return nil end
    return math.floor(total)
end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------
local playerName, playerRealm, playerGUID

local function PlayerKey()
    if playerKey then return playerKey end
    local name, first = CF.PlayerName()
    if not name then return end
    local guid = Plain(UnitGUID("player"))
    if type(guid) ~= "string" then guid = nil end
    local realm = CF.Ruleset()
    if not realm then return nil end   -- try again later
    playerKey = CF.KeyName(name) .. "-" .. realm
    playerName, playerRealm, playerGUID = name, realm, guid

    -- Take over this character's entry if it was saved under another key: the same
    -- GUID, or (with no GUID saved) an older first-name key, with the ruleset or
    -- without it (saved while the ruleset was ""), of the same class and faction.
    local chars = M.db.chars
    if not chars[playerKey] then
        local from
        if guid then
            for k, c in pairs(chars) do
                if c.guid == guid then from = k; break end
            end
        end
        if not from then
            local _, class = UnitClass("player")
            class = Plain(class)
            local faction = Plain(UnitFactionGroup("player"))
            for _, k in ipairs({ CF.KeyName(first) .. "-" .. realm, CF.KeyName(first) .. "-" }) do
                local old = chars[k]
                if k ~= playerKey and old and not old.guid
                    and (not old.class or old.class == class) and (not old.faction or old.faction == faction) then
                    from = k
                    break
                end
            end
        end
        if from then chars[playerKey], chars[from] = chars[from], nil end
    end
    return playerKey
end
M.PlayerKey = PlayerKey

function M.CharName(key) return (key or "?"):match("^(.-)%-") or key or "?" end

-- A character's time, counting on from the last answer if it's the one logged in.
function M.TimeOf(key, c)
    c = c or M.db.chars[key]
    if not c then return 0 end
    local t = c.total or 0
    if key == playerKey and answeredAt and not c.manual then
        t = t + math.max(0, GetTime() - answeredAt)
    end
    return t
end

-- The logged-in character's /played now: total and time on this level, both nil
-- until the server has answered since login. (Progress counts on from these.)
function M.Current()
    local c = playerKey and M.db.chars[playerKey]
    if not (c and answeredAt and not c.manual) then return nil end
    return M.TimeOf(playerKey, c), c.levelTime and c.levelTime + math.max(0, GetTime() - answeredAt) or nil
end

-- A character's ruleset as players see it, or nil when it wasn't saved.
function M.Ruleset(c)
    return c and type(c.realm) == "string" and c.realm ~= "" and CF.RulesetLabel(c.realm) or nil
end

-- Total over counted characters: seconds, characters, rulesets (named ones only).
function M.Total()
    local sum, n, realms, nRealms = 0, 0, {}, 0
    for key, c in pairs(M.db.chars) do
        if not c.excluded then
            local t = M.TimeOf(key, c)
            sum = sum + t
            n = n + 1
            local realm = M.Ruleset(c)
            if realm then
                if not realms[realm] then realms[realm] = 0; nRealms = nRealms + 1 end
                realms[realm] = realms[realm] + t
            end
        end
    end
    return sum, n, nRealms, realms
end

-- "across 3 characters on 2 rulesets" (the ruleset part only when they're known).
function M.Summary(n, nRealms)
    local text = ("across %d character%s"):format(n, n == 1 and "" or "s")
    if nRealms > 0 then text = text .. (" on %d ruleset%s"):format(nRealms, nRealms == 1 and "" or "s") end
    return text
end

-- Characters sorted by time, most first: { key, c, time }.
function M.Characters()
    local list = {}
    for key, c in pairs(M.db.chars) do
        list[#list + 1] = { key = key, c = c, time = M.TimeOf(key, c) }
    end
    table.sort(list, function(a, b)
        if a.time ~= b.time then return a.time > b.time end
        return a.key < b.key
    end)
    return list
end

-- Characters other modules have seen (Gold's ledger, Stash's inventories) that
-- have no /played yet: { key, name, realm, class, faction }, sorted by name.
-- Read from the saved tables directly, so it works whatever those modules show.
local function Known(v) return type(v) == "string" and v ~= "" and v ~= UNKNOWNOBJECT and v ~= "Unknown" end

function M.Pending()
    local found, list = {}, {}
    local function Add(name, realm, class, faction)
        if not Known(name) or type(realm) ~= "string" then return end
        local key = name .. "-" .. realm
        if M.db.chars[key] or M.db.hidden[key] then return end
        -- Saved without a ruleset or by first name only (Gold, before those were
        -- fixed): skip it if a character of that name is read already.
        for _, c in pairs(M.db.chars) do
            if type(c.name) == "string" and (c.name == name or c.name:match("^[^%s%-]+") == name)
                and (realm == "" or c.realm == realm) then
                return
            end
        end
        local e = found[key]
        if not e then
            e = { key = key, name = name, realm = realm }
            found[key] = e
            list[#list + 1] = e
        end
        e.class = e.class or class
        e.faction = e.faction or faction
    end
    local saved = CF.db or {}
    local gold = type(saved.gold) == "table" and saved.gold.chars
    if type(gold) == "table" then
        for key, c in pairs(gold) do
            local name, realm = tostring(key):match("^(.-)%-(.*)$")
            if type(c) == "table" then Add(name, realm, c.class, c.faction) end
        end
    end
    local stash = type(saved.stash) == "table" and saved.stash.realms
    if type(stash) == "table" then
        for realm, factions in pairs(stash) do
            if type(factions) == "table" then
                for faction, chars in pairs(factions) do
                    if type(chars) == "table" then
                        for name, d in pairs(chars) do
                            Add(name, realm, type(d) == "table" and d.class or nil,
                                (faction == "Alliance" or faction == "Horde") and faction or nil)
                        end
                    end
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.key < b.key end)
    return list
end

local function Record(total, levelTime)
    local key = PlayerKey()
    if not key then return end
    local c = M.db.chars[key] or {}
    M.db.chars[key] = c
    c.name, c.realm, c.guid = playerName, playerRealm, playerGUID or c.guid
    local _, classFile = UnitClass("player")
    c.class = Plain(classFile) or c.class
    c.faction = Plain(UnitFactionGroup("player")) or c.faction
    c.level = Plain(UnitLevel("player")) or c.level
    c.total, c.levelTime = total, levelTime
    c.seen, c.manual = time(), nil
    M.db.hidden[key] = nil
    answeredAt = GetTime()
end

function M.Remove(key)
    M.db.chars[key] = nil
    M.db.hidden[key] = true
    if key == playerKey then answeredAt = nil end
end

function M.SetTime(key, sec)
    local c = M.db.chars[key]
    if not c then
        -- A character not read yet: start its entry from what we know of it.
        for _, e in ipairs(M.Pending()) do
            if e.key == key then
                c = { name = e.name, realm = e.realm, class = e.class, faction = e.faction }
                M.db.chars[key] = c
                break
            end
        end
    end
    if not c then return end
    c.total, c.manual, c.seen = sec, true, time()
    if key == playerKey then answeredAt = nil end
end

---------------------------------------------------------------------------
-- Asking the server, quietly
---------------------------------------------------------------------------
-- Chat frames print TIME_PLAYED_MSG themselves. While our own request is out,
-- they stop listening for it, and start again right after the answer (or after
-- a few seconds if none comes), so a /played you type still shows.
local function ChatFrames()
    local list, seen = {}, {}
    local function Add(f)
        if f and not seen[f] and f.IsEventRegistered then seen[f] = true; list[#list + 1] = f end
    end
    for i = 1, (NUM_CHAT_WINDOWS or 10) do Add(_G["ChatFrame" .. i]) end
    if type(CHAT_FRAMES) == "table" then
        for _, name in ipairs(CHAT_FRAMES) do Add(_G[name]) end
    end
    return list
end

local function Mute()
    if muted then return end
    muted = {}
    for _, f in ipairs(ChatFrames()) do
        local ok, on = pcall(f.IsEventRegistered, f, "TIME_PLAYED_MSG")
        if ok and on then
            f:UnregisterEvent("TIME_PLAYED_MSG")
            muted[#muted + 1] = f
        end
    end
end

local function Unmute()
    if not muted then return end
    for _, f in ipairs(muted) do f:RegisterEvent("TIME_PLAYED_MSG") end
    muted = nil
end

-- An answer has arrived: chat frames may hear the next one.
function M.Answered()
    if not asking then return end
    asking = false
    C_Timer.After(0, Unmute)   -- after the chat frames would have handled this one
end

-- hush: no chat line whatever the setting, for other modules (works with this one off).
function M.Ask(loud, hush)
    if not RequestTimePlayed then return end
    asking = true
    if hush or (M.db.quiet and not loud) then Mute() end
    RequestTimePlayed()
    C_Timer.After(8, function()
        asking = false
        Unmute()
    end)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
function M:OnLogin()
    PlayerKey()
    local f = CreateFrame("Frame")
    f:RegisterEvent("TIME_PLAYED_MSG")
    f:RegisterEvent("PLAYER_LEVEL_UP")
    f:RegisterEvent("PLAYER_LOGOUT")
    f:SetScript("OnEvent", function(_, event, a, b)
        if event == "TIME_PLAYED_MSG" then
            -- Any answer counts, ours or one somebody else asked for.
            a, b = Plain(a), Plain(b)
            if a then Record(a, b) end
            M.Answered()
            CF.RefreshCurrent()
        elseif event == "PLAYER_LEVEL_UP" then
            local c = playerKey and M.db.chars[playerKey]
            if c then
                c.level = Plain(a) or c.level
                if answeredAt and not c.manual then     -- a new level: its time starts at 0
                    c.total, c.levelTime, answeredAt = M.TimeOf(playerKey, c), 0, GetTime()
                end
            end
        elseif event == "PLAYER_LOGOUT" then
            -- Save the time counted since the last answer.
            local c = playerKey and M.db.chars[playerKey]
            if c and answeredAt and not c.manual then
                c.total = M.TimeOf(playerKey, c)
                if c.levelTime then c.levelTime = c.levelTime + math.max(0, GetTime() - answeredAt) end
                c.seen = time()
            end
            Unmute()
        end
    end)
    -- A moment after login, so the chat frames and other addons are set up.
    if self.db.askOnLogin then C_Timer.After(6, function() M.Ask() end) end
end

function M:slash(msg)
    local cmd = strtrim(msg or ""):lower()
    if cmd == "help" then
        CF.Print("commands:", "Time Played")
        print("   /cf played  - total time played on all your characters")
        print("   /cf played now  - ask the server for this character's /played again")
        print("   /cf played list  - open the Time Played page")
        print("   /cf played debug  - show how this character is saved")
        return
    elseif cmd == "now" then
        M.Ask(true)
        return
    elseif cmd == "debug" then
        local guid = UnitGUID("player")
        local function Show(v)
            if issecretvalue and issecretvalue(v) then return "(secret)" end
            return ("%q"):format(tostring(v))
        end
        CF.Print("debug:", "Time Played")
        local first, surname = UnitName("player")
        print("   name " .. Show(first) .. ", surname " .. Show(surname) .. ", unique names "
            .. Show(RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()) .. ", full " .. Show(CF.PlayerName()))
        print("   GetRealmName " .. Show(GetRealmName())
            .. ", normalized " .. Show(GetNormalizedRealmName and GetNormalizedRealmName()))
        print("   GUID " .. Show(guid) .. ", ruleset " .. Show(CF.Ruleset()) .. ", key " .. Show(PlayerKey()))
        local keys = {}
        for k in pairs(M.db.chars) do keys[#keys + 1] = Show(k) end
        table.sort(keys)
        print("   saved: " .. (#keys > 0 and table.concat(keys, ", ") or "none"))
        return
    elseif cmd == "list" then
        CF.Open("played")
        return
    end
    local sum, n, nRealms = M.Total()
    Print(("%s %s."):format(M.Format(sum), M.Summary(n, nRealms)))
    local pending = #M.Pending()
    if pending > 0 then
        print(("   %d more character%s not read yet: log into %s once to add %s."):format(pending,
            pending == 1 and "" or "s", pending == 1 and "it" or "each", pending == 1 and "it" or "them"))
    end
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local COLS = {
    { 160, "LEFT", flex = true },  -- character
    { 110, "LEFT" },               -- ruleset
    { 40, "RIGHT" },               -- level
    { 110, "RIGHT" },              -- played
    { 90, "RIGHT" },               -- updated
}

local function ClassColored(c)
    local color = c.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
    local name = c.name or "?"
    if color and color.colorStr then return "|c" .. color.colorStr .. name .. "|r" end
    return name
end

local function Ago(t)
    if not t then return "-" end
    local days = math.floor((time() - t) / 86400)
    if days <= 0 then return "today" end
    if days == 1 then return "yesterday" end
    if days < 60 then return days .. " days ago" end
    return date("%b %d %Y", t)
end

local function BuildPage(p)
    local db = M.db
    p.total = W.Text(p, 20, 1, 1, 1)
    p.total:SetPoint("TOPLEFT", 0, 0)
    p.totalSub = W.Text(p, 12, 0.6, 0.6, 0.6)
    p.totalSub:SetPoint("TOPLEFT", 0, -28)

    p.checks = {
        W.Check(p, "Ask for /played at each login", function() return db.askOnLogin end,
            function(v) db.askOnLogin = v end,
            "Each character's time is read once, a few seconds after you log in."),
        W.Check(p, "Hide the /played chat message when ConvrgeForever asks", function() return db.quiet end,
            function(v) db.quiet = v end,
            "Only the answer to our own request is hidden. Typing /played still prints as usual."),
    }
    p.checks[1]:SetPoint("TOPLEFT", 0, -52)
    p.checks[2]:SetPoint("TOPLEFT", 0, -74)

    p.hdr = W.ListHeader(p, COLS, { "Character", "Ruleset", "Level", "Played", "Updated" })
    p.hdr:SetPoint("TOPLEFT", 0, -104)
    p.hdr:SetPoint("TOPRIGHT", 0, -104)
    p.list = W.List(p, COLS, 22, 10)
    p.list:SetPoint("TOPLEFT", 0, -124)
    p.list:SetPoint("BOTTOMRIGHT", 0, 66)

    -- Actions on the selected character
    p.selLabel = W.Text(p, 12)
    p.selLabel:SetPoint("BOTTOMLEFT", 0, 42)
    p.selLabel:SetPoint("BOTTOMRIGHT", 0, 42)

    p.count = W.Button(p, "Leave out of total", 140, 24, function()
        local c = p.selected and db.chars[p.selected]
        if not c then return end   -- not read yet: nothing counted to leave out
        c.excluded = not c.excluded or nil
        CF.RefreshCurrent()
    end)
    p.count:SetPoint("BOTTOMLEFT", 0, 8)
    W.Tooltip(p.count, "A character left out stays in the list, greyed, but isn't added to the total.")

    p.remove = W.Button(p, "Remove", 80, 24, function()
        if not p.selected then return end
        local c = db.chars[p.selected]
        Print("removed " .. ((c and c.name) or M.CharName(p.selected)) .. ".")
        M.Remove(p.selected)
        p.selected = nil
        CF.RefreshCurrent()
    end)
    p.remove:SetPoint("LEFT", p.count, "RIGHT", 6, 0)
    W.Tooltip(p.remove, "Forget this character, e.g. one you've deleted or transferred. "
        .. "A character you log into again is added back.")

    p.edit = W.EditBox(p, 110, "e.g. 12d 4h")
    p.edit:SetPoint("LEFT", p.remove, "RIGHT", 16, 0)
    local function Apply()
        if not p.selected then return end
        local sec = M.Parse(p.edit:GetText())
        if not sec then
            Print("type a time like 12d 4h 30m, 6h or 90m.")
            return
        end
        M.SetTime(p.selected, sec)
        p.edit:SetText("")
        p.edit:ClearFocus()
        CF.RefreshCurrent()
    end
    p.edit:SetScript("OnEnterPressed", Apply)
    p.set = W.Button(p, "Set time", 80, 24, Apply)
    p.set:SetPoint("LEFT", p.edit, "RIGHT", 6, 0)
    W.Tooltip(p.set, "Type a time (12d 4h 30m, 6h, 90m) to correct a character's /played. "
        .. "The next /played that character gets at login replaces it.")

    p.ask = W.Button(p, "Ask now", 80, 24, function() M.Ask() end)
    p.ask:SetPoint("BOTTOMRIGHT", 0, 8)
    W.Tooltip(p.ask, "Read this character's /played again.")
end

local function RefreshPage(p)
    local db = M.db
    for _, c in ipairs(p.checks) do c.Refresh() end
    local sum, n, nRealms = M.Total()
    p.total:SetText(M.Format(sum))
    local pending = M.Pending()
    local sub = M.Summary(n, nRealms)
    if #pending > 0 then
        sub = sub .. C(YELLOW, ("  ·  %d not read yet (log into each once)"):format(#pending))
    end
    p.totalSub:SetText(sub)

    local pendingByKey = {}
    for _, e in ipairs(pending) do pendingByKey[e.key] = e end
    if p.selected and not (db.chars[p.selected] or pendingByKey[p.selected]) then p.selected = nil end
    local rows = {}
    for _, e in ipairs(M.Characters()) do
        local c, key = e.c, e.key
        local name = ClassColored(c)
        if key == playerKey then name = name .. C(GREEN, "  you") end
        if c.manual then name = name .. C(YELLOW, "  edited") end
        local grey = c.excluded and 0.45 or nil
        rows[#rows + 1] = {
            cols = { name, M.Ruleset(c) or "-", c.level and tostring(c.level) or "-",
                M.Format(e.time), Ago(c.seen) },
            r = grey, g = grey, b = grey,
            mark = key == p.selected,
            onClick = function()
                p.selected = (p.selected ~= key) and key or nil
                CF.RefreshCurrent()
            end,
            tip = function(tt)
                tt:SetText(c.name or key, 1, 1, 1)
                tt:AddDoubleLine("Ruleset", M.Ruleset(c) or "unknown", 0.8, 0.8, 0.8, 1, 1, 1)
                tt:AddDoubleLine("Played", M.Format(e.time), 0.8, 0.8, 0.8, 1, 1, 1)
                if c.levelTime then
                    tt:AddDoubleLine("This level", M.Format(c.levelTime), 0.8, 0.8, 0.8, 1, 1, 1)
                end
                if c.excluded then tt:AddLine("Left out of the total.", 1, 0.8, 0.2) end
                if c.manual then tt:AddLine("Time typed in by hand.", 1, 0.8, 0.2) end
            end,
        }
    end
    for _, c in ipairs(pending) do
        local key = c.key
        rows[#rows + 1] = {
            cols = { ClassColored(c) .. C(GREY, "  not read"), M.Ruleset(c) or "-", "-", C(GREY, "-"), C(GREY, "log in once") },
            r = 0.55, g = 0.55, b = 0.55,
            mark = key == p.selected,
            onClick = function()
                p.selected = (p.selected ~= key) and key or nil
                CF.RefreshCurrent()
            end,
            tip = function(tt)
                tt:SetText(c.name, 1, 1, 1)
                tt:AddDoubleLine("Ruleset", M.Ruleset(c) or "unknown", 0.8, 0.8, 0.8, 1, 1, 1)
                tt:AddLine("No /played yet. The game only tells an addon the time of the character "
                    .. "you're logged into, so log into this one once (or type its time below).", 1, 0.8, 0.2, true)
            end,
        }
    end
    p.list:SetData(rows, "No characters yet. Each character is added the next time you log into it.")

    local sel = p.selected and (db.chars[p.selected] or pendingByKey[p.selected])
    local isPending = sel and not db.chars[p.selected]
    if sel then
        p.selLabel:SetText("Selected: " .. ClassColored(sel) .. (M.Ruleset(sel) and C(GREY, " (" .. M.Ruleset(sel) .. ")") or "")
            .. (isPending and C(GREY, ": not read yet") or ""))
    else
        p.selLabel:SetText(C(GREY, "Click a character to leave it out, remove it or set its time."))
    end
    p.count.text:SetText(sel and sel.excluded and "Count in total" or "Leave out of total")
    p.count:SetAlpha(sel and not isPending and 1 or 0.4)
    for _, b in ipairs({ p.remove, p.set }) do b:SetAlpha(sel and 1 or 0.4) end
end

M.pages = {
    { key = "played", label = "Time Played", build = BuildPage, refresh = RefreshPage, live = true },
}
