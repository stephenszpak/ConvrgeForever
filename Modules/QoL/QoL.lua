-- Quality of Life module: small everyday automations and switches, each on its
-- own tab row with its options under it. The features themselves are added by
-- Automation.lua and Interface.lua with Q.Add(tab, feature):
--
--   Q.Add("loot", {
--       key        switch name: db.on[key]
--       label, tip
--       default    starts on or off
--       naowh      NaowhForever's own switch for the same job (a QoLSettings key).
--                  While that one is on, ours does nothing, so the two never sell,
--                  accept or hand in twice. Turning theirs off hands it to ours,
--                  no reload needed.
--       col        1 or 2: which column of the tab it goes in
--       options    { { key, label, tip, kind = "check"|"choice"|"stepper"|"text", default, ... } }
--                  stored flat in db[option key]
--       events     { EVENT = function(f, ...) end }   only called while the feature is active
--       Enable(f), Disable(f)   for hooks that need undoing (muting, hiding frames)
--   })
--
-- Settings are account-wide (ConvrgeForeverDB.qol). On-screen texts (combat
-- alert, durability...) come from Q.Display and are moved with /cf qol move.

local _, CF = ...
local W = CF.W
local C, GREY = W.C, W.GREY

local Q = {}
CF.QoL = Q

local TABS = {
    { key = "loot",      label = "Loot",      title = "Vendors & Loot",
      note = "Repairs, sells and loots for you." },
    { key = "quests",    label = "Quests",    title = "Quests",
      note = "Repeatable quests are left to the Turn-ins module. Hold the skip key as you talk to an NPC to do it all by hand." },
    { key = "group",     label = "Group",     title = "Group",
      note = "Friends, guild members and your group count as people you know." },
    { key = "interface", label = "Interface", title = "Interface",
      note = "Hiding and muting is undone as soon as you switch it off." },
    { key = "alerts",    label = "Alerts",    title = "On-screen alerts",
      note = "Texts on screen. Unlock them to drag them where you want (/cf qol move)." },
}
local tabByKey = {}
for _, t in ipairs(TABS) do t.features = {}; tabByKey[t.key] = t end

local features, byKey = {}, {}
local M = CF:NewModule("qol", {
    title = "Quality of Life",
    description = "Auto repair and sell junk, quest accept and hand-in, summons and resurrections, faster loot, tooltip IDs, less clutter and on-screen alerts.",
    defaults = { on = {}, pos = {} },
})
Q.module = M

function Q.Add(tab, f)
    local t = tabByKey[tab]
    f.tab = tab
    t.features[#t.features + 1] = f
    features[#features + 1] = f
    byKey[f.key] = f
    M.defaults.on[f.key] = f.default and true or false
    for _, o in ipairs(f.options or {}) do M.defaults[o.key] = o.default end
    return f
end

---------------------------------------------------------------------------
-- Helpers for the features
---------------------------------------------------------------------------
-- A value the client may hand out as a secret (names, chat text): nil then.
function Q.Plain(v)
    if v == nil or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end

local MODS = { SHIFT = IsShiftKeyDown, CTRL = IsControlKeyDown, ALT = IsAltKeyDown }
function Q.Held(key)
    local fn = MODS[key]
    return fn and fn() and true or false
end

Q.SKIP_KEYS = { { "SHIFT", "Shift" }, { "CTRL", "Ctrl" }, { "ALT", "Alt" }, { "NONE", "None" } }

function Q.Say(msg) CF.Print(msg, "QoL") end

-- Someone you know: a friend, a guild member or someone in your group.
function Q.Known(name, guid)
    guid, name = Q.Plain(guid), Q.Plain(name)
    if guid then
        if C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(guid) then return true end
        if IsGuildMember and IsGuildMember(guid) then return true end
        if C_BattleNet and C_BattleNet.GetGameAccountInfoByGUID and C_BattleNet.GetGameAccountInfoByGUID(guid) then return true end
    end
    if name then
        local short = Ambiguate and Ambiguate(name, "none") or name
        if UnitInParty(short) or UnitInRaid(short) then return true end
        if C_FriendList and C_FriendList.GetFriendInfo and C_FriendList.GetFriendInfo(short) then return true end
    end
    return false
end

-- Hides a game popup by its name, whichever popup API the client has.
function Q.HidePopup(which)
    if StaticPopup_Hide then StaticPopup_Hide(which) end
end

-- The visible game popup of that kind, or nil.
function Q.FindPopup(which)
    if StaticPopup_FindVisible then
        local d = StaticPopup_FindVisible(which)
        if d then return d end
    end
    for i = 1, 4 do
        local d = _G["StaticPopup" .. i]
        if d and d:IsShown() and d.which == which then return d end
    end
end

---------------------------------------------------------------------------
-- NaowhForever's twin switches
---------------------------------------------------------------------------
local naowhCache, naowhAt = {}, {}

-- True while NaowhForever's switch with this QoLSettings key is on.
function Q.NaowhOn(key)
    if not key or not CF.Naowh() or not CF.AddOnLoaded("NaowhForever_QoL") then return false end
    local now = GetTime()
    if naowhAt[key] and now - naowhAt[key] < 2 then return naowhCache[key] end
    local on = CF.NaowhSetting("QoLSettings", "enabled") and CF.NaowhSetting("QoLSettings", key) and true or false
    naowhCache[key], naowhAt[key] = on, now
    return on
end

local db

local function Wanted(f)
    return M.running and db.on[f.key] and not Q.NaowhOn(f.naowh)
end
Q.Active = function(key) local f = byKey[key]; return f and Wanted(f) or false end
Q.Opt = function(key) return db and db[key] end

---------------------------------------------------------------------------
-- Events and switching features on and off
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
local registered = {}

local function Apply()
    if not db then return end
    local need = {}
    for _, f in ipairs(features) do
        local on = Wanted(f) and true or false
        if on ~= (f.active or false) then
            f.active = on
            if on and f.Enable then f:Enable() elseif not on and f.Disable then f:Disable() end
        end
        if on then for ev in pairs(f.events or {}) do need[ev] = true end end
    end
    for ev in pairs(need) do
        if not registered[ev] then
            if pcall(events.RegisterEvent, events, ev) then registered[ev] = true end
        end
    end
    for ev in pairs(registered) do
        if not need[ev] then events:UnregisterEvent(ev); registered[ev] = nil end
    end
end
Q.Apply = Apply

events:SetScript("OnEvent", function(_, ev, ...)
    for _, f in ipairs(features) do
        local fn = f.active and f.events and f.events[ev]
        if fn then
            local ok, err = pcall(fn, f, ...)
            if not ok then geterrorhandler()(err) end
        end
    end
end)

function M:OnLogin()
    db = self.db
    Q.db = db
    for _, f in ipairs(features) do f.db = db end
    Apply()
    -- NaowhForever's settings can change at any time (and its QoL part loads on
    -- its own), so ours follows them.
    local watch = CreateFrame("Frame")
    watch:RegisterEvent("PLAYER_ENTERING_WORLD")
    watch:RegisterEvent("ADDON_LOADED")
    watch:SetScript("OnEvent", function() wipe(naowhAt); Apply() end)
    C_Timer.NewTicker(5, Apply)
end

---------------------------------------------------------------------------
-- On-screen texts
---------------------------------------------------------------------------
local displays = {}
local unlocked = false

-- A movable line of text: Q.Display(name, label, point, x, y, size)
function Q.Display(name, label, point, x, y, size)
    local f = CreateFrame("Frame", "ConvrgeQoL" .. name, UIParent, "BackdropTemplate")
    f:SetSize(260, (size or 22) + 10)
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(false)
    f:RegisterForDrag("LeftButton")
    f.text = f:CreateFontString(nil, "OVERLAY")
    f.text:SetFont(W.FontPath(), size or 22, "OUTLINE")
    f.text:SetPoint("CENTER")
    f.name, f.label, f.def = name, label, { point, x, y }
    f:SetScript("OnDragStart", function(self) if unlocked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, px, py = self:GetPoint()
        db.pos[name] = { p, rp, px, py }
    end)
    function f:Place()
        self:ClearAllPoints()
        local s = db and db.pos[name]
        if s then self:SetPoint(s[1], UIParent, s[2], s[3], s[4])
        else self:SetPoint(point, UIParent, point, x, y) end
    end
    -- Shows a message; with secs it fades out after that long.
    function f:Say(msg, r, g, b, secs)
        if unlocked then return end
        if not self.placed then self.placed = true; self:Place() end
        self.text:SetText(msg)
        self.text:SetTextColor(r or 1, g or 1, b or 1)
        self:SetAlpha(1)
        self:Show()
        self.token = (self.token or 0) + 1
        if secs then
            local token = self.token
            C_Timer.After(secs, function()
                if self.token == token and not unlocked then UIFrameFadeOut(self, 0.4, 1, 0) end
            end)
            C_Timer.After(secs + 0.5, function()
                if self.token == token and not unlocked then self:Hide() end
            end)
        end
    end
    function f:Clear()
        if unlocked then return end
        self.token = (self.token or 0) + 1
        self:Hide()
    end
    f:Hide()
    displays[#displays + 1] = f
    return f
end

function Q.Unlocked() return unlocked end

function Q.SetUnlocked(v)
    unlocked = v and true or false
    for _, f in ipairs(displays) do
        f:Place()
        f:EnableMouse(unlocked)
        if unlocked then
            W.Flat(f, 0, 0, 0, 0.6, 0.3, 0.6, 1, 1)
            f.text:SetText(f.label)
            f.text:SetTextColor(1, 1, 1)
            f:SetAlpha(1)
            f:Show()
        else
            f:SetBackdrop(nil)
            f:Hide()
        end
    end
    if not unlocked then
        for _, feat in ipairs(features) do
            if feat.active and feat.Redraw then feat:Redraw() end
        end
    end
end

function Q.ResetPositions()
    wipe(db.pos)
    for _, f in ipairs(displays) do f:Place() end
end

---------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------
local ROW, INDENT, COL2 = 24, 22, 290

local function Changed()
    Apply()
    for _, f in ipairs(features) do
        if f.active and f.Redraw then f:Redraw() end
    end
    CF.RefreshCurrent()
end

local function TextOption(p, o)
    local f = CreateFrame("Frame", nil, p)
    f:SetSize(260, 24)
    local l = W.Text(f, 12)
    l:SetPoint("LEFT")
    l:SetText(o.label)
    W.Note(o.label)
    local e = W.EditBox(f, o.width or 150, o.placeholder, function(text)
        if f.ready then db[o.key] = text end
    end)
    e:SetPoint("LEFT", l, "RIGHT", 8, 0)
    if o.tip then W.Tooltip(e, o.tip) end
    f.Refresh = function()
        if not e:HasFocus() then
            f.ready = false
            e:SetText(db[o.key] or "")
            f.ready = true
        end
    end
    return f
end

local function BuildTab(tab)
    return function(p)
        W.Header(p, tab.title):SetPoint("TOPLEFT", 0, 0)
        p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
        p.tab = tab
        p.note:SetText(tab.note or "")
        W.Span(p.note, p, 0, 22, nil, 10)
        p.widgets, p.mains = {}, {}
        local y = { 52, 52 }
        for _, f in ipairs(tab.features) do
            local col = f.col or 1
            local x = col == 1 and 0 or COL2
            local c = W.Check(p, f.label, function() return db.on[f.key] end,
                function(v) db.on[f.key] = v end, f.tip, Changed)
            c:SetPoint("TOPLEFT", x, -y[col])
            c.feature = f
            y[col] = y[col] + ROW
            p.widgets[#p.widgets + 1] = c
            p.mains[#p.mains + 1] = c
            for _, o in ipairs(f.options or {}) do
                local get = function() return db[o.key] end
                local set = function(v) db[o.key] = v end
                local w
                if o.kind == "choice" then
                    w = W.Choice(p, o.label, o.values, get, set, Changed)
                    if o.tip then W.Tooltip(w, o.tip) end
                elseif o.kind == "stepper" then
                    w = W.Stepper(p, o.label, o.min, o.max, o.step or 1, o.big or 5, get, set, Changed)
                    if o.tip then W.Tooltip(w, o.tip) end
                elseif o.kind == "text" then
                    w = TextOption(p, o)
                else
                    w = W.Check(p, o.label, get, set, o.tip, Changed)
                end
                w:SetPoint("TOPLEFT", x + INDENT, -y[col])
                y[col] = y[col] + ROW
                p.widgets[#p.widgets + 1] = w
            end
            y[col] = y[col] + 4
        end
        if tab.extra then tab.extra(p, math.max(y[1], y[2]) + 6) end
    end
end

local function RefreshTab(p)
    for _, w in ipairs(p.widgets) do if w.Refresh then w.Refresh() end end
    local waiting = false
    for _, c in ipairs(p.mains) do
        local f = c.feature
        local text = f.label
        if Q.NaowhOn(f.naowh) then
            text = C(GREY, text .. "  (NF)")
            waiting = true
        end
        c.label:SetText(text)
        c.Refresh()
    end
    p.note:SetText((p.tab.note or "") .. (waiting
        and "  (NF): NaowhForever's own switch for it is on, so ours waits; turn theirs off in /nf to use ours." or ""))
end

-- The Alerts tab's move buttons.
tabByKey.alerts.extra = function(p, y)
    p.move = W.Button(p, "Unlock to move", 140, 22, function()
        Q.SetUnlocked(not unlocked)
        CF.RefreshCurrent()
    end)
    p.move:SetPoint("TOPLEFT", 0, -y)
    p.reset = W.Button(p, "Reset positions", 140, 22, function() Q.ResetPositions() end)
    p.reset:SetPoint("LEFT", p.move, "RIGHT", 8, 0)
    p.moveRefresh = function() p.move.text:SetText(unlocked and "Lock" or "Unlock to move") end
end

M.pages = {}
for _, t in ipairs(TABS) do
    M.pages[#M.pages + 1] = {
        key = t.key, label = t.label, build = BuildTab(t),
        refresh = function(p)
            RefreshTab(p)
            if p.moveRefresh then p.moveRefresh() end
        end,
    }
end

function M:slash(msg)
    local cmd = strtrim(msg or ""):lower()
    if cmd == "move" or cmd == "unlock" or cmd == "lock" then
        Q.SetUnlocked(cmd == "unlock" or (cmd == "move" and not unlocked))
        Q.Say(unlocked and "On-screen texts unlocked: drag them, then /cf qol move again to lock."
            or "On-screen texts locked.")
        return
    end
    if cmd == "help" then
        CF.Print("commands:", "Quality of Life")
        print("   /cf qol  - open the Quality of Life section")
        print("   /cf qol move  - unlock or lock the on-screen texts")
        return
    end
    CF.Open("qol")
end
