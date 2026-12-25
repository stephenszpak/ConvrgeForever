-- Everyday: screen clutter, muted sounds and on-screen reminders.
-- Frame, event and API names were checked against the 1.60.1 interface code.

local _, CF = ...
local Q = CF.QoL
local M = CF.modules.qol
local Plain = CF.Plain

---------------------------------------------------------------------------
-- Things we change in the game, and how each is put back
---------------------------------------------------------------------------
-- Game settings (CVars). What the player had is kept in db.cvars[feature][cvar],
-- outside the feature's own settings, so it stays with the account and not with a
-- profile. It's there only while we hold the setting.
local function RestoreCVars(key)
    local all = M.db.cvars
    for cvar, value in pairs(all and all[key] or {}) do SetCVar(cvar, value) end
    if all then all[key] = nil end
end

local function HoldCVars(f)
    CF.AfterCombat("qol.cvars." .. f.key, function()
        if not f.active then return RestoreCVars(f.key) end
        M.db.cvars = M.db.cvars or {}
        local mine = M.db.cvars[f.key] or {}
        M.db.cvars[f.key] = mine
        for cvar, value in pairs(f.cvars) do
            local now = GetCVar(cvar)
            if now ~= nil then      -- nil: this client has no such setting
                if mine[cvar] == nil then mine[cvar] = now end
                if now ~= value then SetCVar(cvar, value) end
            end
        end
    end)
end

-- Stops a game frame hearing some events. Bring(f) gives them back.
local function Silence(f, frame, events)
    f.silenced = f.silenced or {}
    if not frame then return end
    for _, event in ipairs(events) do
        local ok, on = pcall(frame.IsEventRegistered, frame, event)
        if ok and on then
            frame:UnregisterEvent(event)
            f.silenced[#f.silenced + 1] = { frame, event }
        end
    end
end
local function Bring(f)
    for _, s in ipairs(f.silenced or {}) do s[1]:RegisterEvent(s[2]) end
    f.silenced = nil
end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------
-- What each tooltip already shows: some run twice for one item.
local shown = setmetatable({}, { __mode = "k" })

local function AddID(tt, label, id)
    id = Plain(id)
    if not id or not tt or not tt.AddDoubleLine or (tt.IsForbidden and tt:IsForbidden()) then return end
    if not shown[tt] then
        shown[tt] = {}
        tt:HookScript("OnTooltipCleared", function(self) wipe(shown[self]) end)
    end
    local line = label .. id
    if shown[tt][line] then return end
    shown[tt][line] = true
    tt:AddDoubleLine(label, tostring(id), 0.55, 0.55, 0.55, 0.85, 0.85, 0.85)
    return true
end

local function NpcID(guid)
    guid = Plain(guid)
    if type(guid) ~= "string" then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" or kind == "Pet" then return tonumber(id) end
end

CF:NewFeature("qol", {
    key = "tooltipIDs", label = "IDs on tooltips", page = "interface", group = "Tooltips",
    tip = "Adds the game's ID numbers to tooltips. Handy for looking things up.",
    options = {
        { key = "spell", label = "Spells", default = true },
        { key = "item", label = "Items", default = true },
        { key = "npc", label = "NPCs", default = true },
        { key = "quest", label = "Quests", default = true },
    },
    Enable = function(f)
        if f.hooked then return end
        f.hooked = true
        local T = Enum and Enum.TooltipDataType
        local function On(kind, label, opt, get)
            if not (kind and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall) then return end
            TooltipDataProcessor.AddTooltipPostCall(kind, function(tt, data)
                if not f.active or not f:Opt(opt) or CF.IsSecret(data) or type(data) ~= "table" then return end
                AddID(tt, label, get(data))      -- the game shows the tooltip after this
            end)
        end
        local function ID(d) return d.id end
        if T then
            On(T.Spell, "Spell ID", "spell", ID)
            On(T.UnitAura, "Spell ID", "spell", ID)
            On(T.Item, "Item ID", "item", ID)
            On(T.Unit, "NPC ID", "npc", function(d) return NpcID(d.guid) end)
            On(T.Quest, "Quest ID", "quest", ID)
        end
        -- The quest log writes its tooltips by hand.
        if EventRegistry and EventRegistry.RegisterCallback then
            EventRegistry:RegisterCallback("QuestMapLogTitleButton.OnEnter", function(_, _, questID)
                if f.active and f:Opt("quest") and AddID(GameTooltip, "Quest ID", questID) then GameTooltip:Show() end
            end, f)
        end
    end,
})

---------------------------------------------------------------------------
-- Clutter
---------------------------------------------------------------------------
-- The red messages worth keeping, by the game's name for them.
local IMPORTANT = {}
for _, name in ipairs({
    "ERR_INV_FULL", "ERR_BAG_FULL", "ERR_BANK_FULL", "ERR_QUEST_LOG_FULL", "ERR_QUEST_FAILED_BAG_FULL_S",
    "ERR_ITEM_MAX_COUNT", "ERR_TRADE_BAG_FULL", "ERR_EQUIPMENT_MANAGER_BAGS_FULL", "ERR_NOT_ENOUGH_MONEY",
    "ERR_MUST_REPAIR_DURABILITY", "ERR_QUEST_FAILED_MAX_COUNT_S", "ERR_LOGOUT_FAILED",
}) do IMPORTANT[name] = true end

local function IsImportant(name, message)
    if IMPORTANT[name or ""] then return true end
    for key in pairs(IMPORTANT) do if _G[key] == message then return true end end
    return false
end

CF:NewFeature("qol", {
    key = "hideErrors", label = "Hide red error text", page = "interface", group = "Clutter",
    tip = "No more \"Out of range\" and \"Not enough rage\" in the middle of the screen.",
    options = {
        { key = "important", label = "Keep the important ones", default = true,
          tip = "Full bags, a full quest log, not enough money, gear that needs repair and the like." },
        { key = "sounds", label = "Keep their sounds", default = true,
          tip = "The error sounds, and your character saying \"I can't do that yet\"." },
    },
    events = {
        -- The game's own frame doesn't hear this while we're on.
        UI_ERROR_MESSAGE = function(f, kind, message)
            kind, message = Plain(kind), Plain(message)
            if not kind then return end
            local blocked = BLACK_LISTED_MESSAGE_TYPES
            if blocked and blocked[kind] then return end
            local name, sound, voice
            if GetGameMessageInfo then name, sound, voice = GetGameMessageInfo(kind) end
            if message and f:Opt("important") and UIErrorsFrame and IsImportant(name, message) then
                UIErrorsFrame:AddMessage(message, 1, 0.1, 0.1, 1, kind)
            end
            if f:Opt("sounds") and GetTime() - (f.heard[kind] or -10) > 3 then
                f.heard[kind] = GetTime()
                if voice and C_Sound and C_Sound.PlayVocalErrorSound then C_Sound.PlayVocalErrorSound(voice)
                elseif sound then PlaySound(sound) end
            end
        end,
    },
    Enable = function(f)
        f.heard = {}
        Silence(f, UIErrorsFrame, { "UI_ERROR_MESSAGE" })
    end,
    Disable = Bring,
})

-- Achievements include WoW Forever's legacy challenges.
local ACHIEVEMENT_ALERTS = { "ACHIEVEMENT_EARNED", "CRITERIA_EARNED" }
local LOOT_ALERTS = { "LOOT_ITEM_ROLL_WON", "SHOW_LOOT_TOAST", "SHOW_LOOT_TOAST_UPGRADE", "SHOW_LOOT_TOAST_LEGENDARY_LOOTED",
    "SHOW_PVP_FACTION_LOOT_TOAST", "SHOW_RATED_PVP_REWARD_TOAST" }
local OTHER_ALERTS = { "LFG_COMPLETION_REWARD", "SCENARIO_COMPLETED", "NEW_RECIPE_LEARNED", "SKILL_LINE_SPECS_UNLOCKED",
    "QUEST_TURNED_IN", "QUEST_LOOT_RECEIVED", "NEW_PET_ADDED", "NEW_MOUNT_ADDED", "NEW_TOY_ADDED", "NEW_WARBAND_SCENE_ADDED",
    "TRANSMOG_COSMETIC_COLLECTION_SOURCE_ADDED", "TRANSMOG_COLLECTION_SOURCE_ADDED", "PERKS_PROGRAM_CURRENCY_AWARDED",
    "PERKS_ACTIVITY_COMPLETED", "INITIATIVE_TASK_COMPLETED" }

local function QuietAlerts(f)
    Bring(f)
    if not f:Opt("keepAchievements") then Silence(f, AlertFrame, ACHIEVEMENT_ALERTS) end
    if not f:Opt("keepLoot") then Silence(f, AlertFrame, LOOT_ALERTS) end
    Silence(f, AlertFrame, OTHER_ALERTS)
end

CF:NewFeature("qol", {
    key = "hideAlerts", label = "Hide alert pop-ups", page = "interface", group = "Clutter",
    tip = "The boxes that slide in at the bottom for achievements, loot, new recipes, mounts and so on.",
    options = {
        { key = "keepAchievements", label = "Still show achievements and legacy challenges", default = false },
        { key = "keepLoot", label = "Still show loot you won", default = false },
    },
    Enable = QuietAlerts, Changed = QuietAlerts, Disable = Bring,
})

CF:NewFeature("qol", {
    key = "hideToasts", label = "Hide event banners", page = "interface", group = "Clutter",
    tip = "The wide banners at the top of the screen, such as level ups and newly found flight points.",
    options = { { key = "chat", label = "Write them in chat instead", default = false } },
    events = {
        -- The game keeps them in a queue: take them off it, or they'd all come at once later.
        DISPLAY_EVENT_TOASTS = function(f)
            local T = C_EventToastManager
            if not (EventToastManagerFrame and T and T.GetNextToastToDisplay and T.RemoveCurrentToast) then return end
            for _ = 1, 20 do
                local toast = T.GetNextToastToDisplay()
                if not toast then return end
                T.RemoveCurrentToast()
                if f:Opt("chat") then
                    local words = {}
                    for _, s in ipairs({ Plain(toast.title) or "", Plain(toast.subtitle) or "" }) do
                        if s ~= "" then words[#words + 1] = s end
                    end
                    if #words > 0 then Q.Say(table.concat(words, ": ")) end
                end
            end
        end,
    },
    Enable = function(f) Silence(f, EventToastManagerFrame, { "DISPLAY_EVENT_TOASTS" }) end,
    Disable = Bring,
})

CF:NewFeature("qol", {
    key = "hideZoneText", label = "Hide zone names on screen", page = "interface", group = "Clutter",
    tip = "The big names that fade in as you travel.",
    Enable = function(f)
        for _, frame in pairs({ ZoneTextFrame, SubZoneTextFrame }) do
            if not f.hooked then frame:HookScript("OnShow", function(self) if f.active then self:Hide() end end) end
            frame:Hide()
        end
        f.hooked = true
    end,
})

CF:NewFeature("qol", {
    key = "hideScreenshot", label = "Hide \"Screen captured\"", page = "interface", group = "Clutter",
    tip = "Keeps those words out of your next screenshot. You're still told if one fails.",
    Enable = function(f) Silence(f, ActionStatus, { "SCREENSHOT_SUCCEEDED" }) end,
    Disable = Bring,
})

-- The bar stays where it is, unseen and out of the mouse's way: hiding it for real
-- would get into Edit Mode's layout.
local function EachMouseFrame(frame, fn)
    if frame:IsMouseEnabled() then fn(frame) end
    for _, child in ipairs({ frame:GetChildren() }) do EachMouseFrame(child, fn) end
end
local function BagBar(f)
    CF.AfterCombat("qol.bagbar", function()
        if not BagsBar then return end
        if f.active then
            f.mouse = f.mouse or {}
            BagsBar:SetAlpha(0)
            EachMouseFrame(BagsBar, function(b)
                f.mouse[#f.mouse + 1] = b
                b:EnableMouse(false)
            end)
        elseif f.mouse then
            BagsBar:SetAlpha(1)
            for _, b in ipairs(f.mouse) do b:EnableMouse(true) end
            f.mouse = nil
        end
    end)
end

CF:NewFeature("qol", {
    key = "hideBagBar", label = "Hide the bag bar", page = "interface", group = "Clutter",
    tip = "Your bags still open with their keys. Switch this off for a moment to change a bag.",
    events = { PLAYER_ENTERING_WORLD = BagBar },
    Enable = BagBar, Disable = BagBar,
})

CF:NewFeature("qol", {
    key = "hideTutorials", label = "Turn off tutorials", page = "interface", group = "Clutter",
    tip = "No tutorial windows or yellow hint boxes. Off again, your own tutorial settings come back.",
    cvars = { showTutorials = "0", showNPETutorials = "0", hideHelptips = "1" },
    Enable = HoldCVars, Disable = HoldCVars,
})

CF:NewFeature("qol", {
    key = "noDrunkBlur", label = "No blur when drunk", page = "interface", group = "Clutter",
    tip = "Keeps the screen sharp after a few drinks. It also turns off the game's soft glow, which is the same setting.",
    cvars = { ffxGlow = "0" },
    events = { PLAYER_ENTERING_WORLD = HoldCVars },      -- the game forgets this one
    Enable = HoldCVars, Disable = HoldCVars,
})

---------------------------------------------------------------------------
-- Cinematics and movies
---------------------------------------------------------------------------
-- Movies have a number. A cinematic doesn't, so it's known by where it played.
local function CinematicKey()
    local zone = Plain(GetRealZoneText()) or ""
    if zone == "" then return nil end
    return ("scene:%s:%s:%s"):format(tostring(select(8, GetInstanceInfo())), zone, Plain(GetSubZoneText()) or "")
end

-- Is this one to be skipped? Also remembers that it has been seen.
local function Skip(f, key)
    M.db.seenMovies = M.db.seenMovies or {}
    local seen = key and M.db.seenMovies[key]
    if key then M.db.seenMovies[key] = true end
    if Q.Held(f:Opt("watchKey")) then return false end
    return seen or not f:Opt("onlySeen")
end

CF:NewFeature("qol", {
    key = "skipCinematics", label = "Skip cinematics and movies", page = "interface", group = "Cinematics",
    tip = "Ends them as they start. Ones that start in combat are left to play.",
    options = {
        { key = "onlySeen", label = "Only ones you've already seen", default = true,
          tip = "Counted from when you switch this on." },
        { key = "watchKey", label = "Hold to watch", kind = "choice", choices = Q.SKIP_KEYS, default = "SHIFT" },
    },
    events = {
        CINEMATIC_START = function(f, canCancel)
            -- Anything else is a vehicle's camera, and "cancelling" it would throw you out.
            local scene = not canCancel and IsInCinematicScene and IsInCinematicScene()
            if not canCancel and not scene then return end
            if not Skip(f, CinematicKey()) then return end
            f:After(0, function()
                if InCombatLockdown() then return end
                if not scene then
                    if StopCinematic then StopCinematic() end
                elseif CanCancelScene and CanCancelScene() and CancelScene then
                    CancelScene()
                end
            end)
        end,
        PLAY_MOVIE = function(f, id)
            id = Plain(id)
            if not Skip(f, id and "movie:" .. id) then return end
            f:After(0, function()
                -- Ending one brings the whole interface back, which we may not do in combat.
                if InCombatLockdown() or not (MovieFrame and MovieFrame:IsShown()) then return end
                if MovieFrame.FinishMovie then MovieFrame:FinishMovie() end
            end)
        end,
    },
})

---------------------------------------------------------------------------
-- Sounds: file IDs from the game's file list and sound tables (wago.tools)
---------------------------------------------------------------------------
local SOUNDS = {
    { "fizzle", "Spell fizzles", true, { 569772, 569773, 569774, 569775, 569776 } },    -- sound/spells/fizzle
    { "auction", "Auction house opening and closing", false, { 567482, 567499 } },      -- sound/interface/auctionwindow*
    { "strider", "Mechanostriders", false, { 555123, 555124, 555125, 555126, 555127, 555128, 555129, 555130, 555131,
        555132, 555133 } },                                                             -- sound/creature/mechastrider
    { "wolf", "Ghost Wolf", false, { 569026 } },                                        -- sound/spells/spiritwolf.ogg
    -- The /chicken emote for every race and sex (EmotesTextSound, emote 22).
    { "chicken", "The chicken emote", false, { 539805, 539884, 540270, 540272, 540538, 540738, 540867, 540948, 541159, 541229,
        542517, 542609, 542805, 542903, 543086, 543087, 8036411, 8036413, 8036415, 8062211, 8062213, 8062215 } },
}

-- A muted file stays muted through a reload, so db.muted keeps count of ours.
local function MuteSounds(f)
    if not (MuteSoundFile and UnmuteSoundFile) then return end
    M.db.muted = M.db.muted or {}
    for _, s in ipairs(SOUNDS) do
        local want = f.active and f:Opt(s[1])
        if want or M.db.muted[s[1]] then
            for _, id in ipairs(s[4]) do (want and MuteSoundFile or UnmuteSoundFile)(id) end
        end
        M.db.muted[s[1]] = want and true or nil
    end
end

local soundOptions = {}
for i, s in ipairs(SOUNDS) do soundOptions[i] = { key = s[1], label = s[2], default = s[3] } end
CF:NewFeature("qol", {
    key = "muteSounds", label = "Mute sounds", page = "interface", group = "Sounds",
    tip = "Silences just the ones you tick.",
    options = soundOptions,
    Enable = MuteSounds, Changed = MuteSounds, Disable = MuteSounds,
})

-- Switched off by a new profile, or with the whole module: nothing told the features,
-- so what they left behind is put back here.
CF.On("PLAYER_ENTERING_WORLD", function()
    for key in pairs(CF.DeepCopy(M.db.cvars or {})) do
        local f = CF:Feature("qol", key)
        if not (f and f.active) then CF.AfterCombat("qol.cvars." .. key, function() RestoreCVars(key) end) end
    end
    local mute = CF:Feature("qol", "muteSounds")
    if not mute.active and next(M.db.muted or {}) then MuteSounds(mute) end
end)

---------------------------------------------------------------------------
-- On screen
---------------------------------------------------------------------------
-- The feature's line of text, made the first time it's switched on.
local function Screen(f, key, label, point, size)
    f.text = f.text or CF.Display.Text(key, {
        label = label, point = point, size = size, active = function() return f.active end,
    })
    f.text:SetSizeOf(f:Opt("size") or size)
    return f.text
end
local function ClearText(f) if f.text then f.text:Clear() end end

local function SizeOption(default)
    return { key = "size", label = "Text size", kind = "stepper", min = 10, max = 60, step = 1, big = 5, default = default }
end

local ALERT_SOUNDS = { READY = { "READY_CHECK", 8960 }, WARNING = { "RAID_WARNING", 8959 }, ALARM = { "ALARM_CLOCK_WARNING_2", 12867 } }

local function CombatFlash(f, which)
    local words, c = f:Opt(which), f:Opt(which .. "Color")
    if words ~= "" then f.text:Say(words, c[1], c[2], c[3], f:Opt("seconds")) else f.text:Clear() end
    local s = ALERT_SOUNDS[f:Opt(which .. "Sound")]
    if s then PlaySound(SOUNDKIT and SOUNDKIT[s[1]] or s[2], "Master") end
end

local SOUND_CHOICES = { { "NONE", "None" }, { "READY", "Ready check" }, { "WARNING", "Raid warning" }, { "ALARM", "Alarm clock" } }
CF:NewFeature("qol", {
    key = "combatAlert", label = "Combat alert", page = "alerts", group = "Combat",
    tip = "A flash of text as you enter and leave combat.",
    options = {
        { key = "enter", label = "Entering", kind = "text", width = 160, default = "Combat", tip = "Leave it empty for no text." },
        { key = "enterColor", label = "Color when entering", kind = "color", default = { 1, 0.3, 0.3 } },
        { key = "enterSound", label = "Sound when entering", kind = "choice", choices = SOUND_CHOICES, default = "NONE" },
        { key = "leave", label = "Leaving", kind = "text", width = 160, default = "Out of combat", tip = "Leave it empty for no text." },
        { key = "leaveColor", label = "Color when leaving", kind = "color", default = { 0.4, 0.9, 0.4 } },
        { key = "leaveSound", label = "Sound when leaving", kind = "choice", choices = SOUND_CHOICES, default = "NONE" },
        SizeOption(26),
        { key = "seconds", label = "Seconds on screen", kind = "stepper", min = 1, max = 10, default = 2 },
        { label = "Try it", kind = "button", width = 80, click = function(f) if f.active then CombatFlash(f, "enter") end end,
          when = function(f) return f.active end },
    },
    events = {
        PLAYER_REGEN_DISABLED = function(f) CombatFlash(f, "enter") end,
        PLAYER_REGEN_ENABLED = function(f) CombatFlash(f, "leave") end,
    },
    Enable = function(f) Screen(f, "qol.combat", "Combat alert", { "CENTER", "CENTER", 0, 150 }, 26) end,
    Changed = function(f) f.text:SetSizeOf(f:Opt("size")) end,
    Disable = ClearText,
})

local function Clock(s)
    s = math.max(0, math.floor(s))
    return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end

local function StopTimer(f)
    if f.ticker then f.ticker:Cancel() end
    f.ticker, f.began = nil, nil
end

local function DrawTimer(f, secs, r, g, b, hold)
    f.text:Say(f:Opt("onlyTime") and Clock(secs) or "Combat " .. Clock(secs), r, g, b, hold)
end

CF:NewFeature("qol", {
    key = "combatTimer", label = "Combat timer", page = "alerts", group = "Combat",
    tip = "How long the fight has lasted.",
    options = {
        { key = "instances", label = "Only in dungeons and raids", default = false },
        { key = "chat", label = "Say the fight's length in chat", default = false, tip = "Only you see it." },
        { key = "onlyTime", label = "Just the time, without \"Combat\"", default = false },
        { key = "linger", label = "Seconds it stays after a fight", kind = "stepper", min = 0, max = 60, step = 1, big = 5, default = 5 },
        SizeOption(20),
    },
    events = {
        PLAYER_REGEN_DISABLED = function(f)
            StopTimer(f)
            if f:Opt("instances") then
                local _, kind = IsInInstance()
                if kind ~= "party" and kind ~= "raid" then return f.text:Clear() end
            end
            f.began = GetTime()
            local function Draw() DrawTimer(f, GetTime() - f.began, 1, 0.85, 0.3) end
            Draw()
            f.ticker = f:Every(0.25, Draw)
        end,
        PLAYER_REGEN_ENABLED = function(f)
            if not f.began then return end
            local secs = GetTime() - f.began
            StopTimer(f)
            if f:Opt("linger") > 0 then DrawTimer(f, secs, 0.7, 0.7, 0.7, f:Opt("linger")) else f.text:Clear() end
            if f:Opt("chat") and secs >= 1 then Q.Say("That fight lasted " .. Clock(secs) .. ".") end
        end,
    },
    Enable = function(f) Screen(f, "qol.timer", "Combat timer", { "CENTER", "CENTER", 0, 110 }, 20) end,
    Changed = function(f) f.text:SetSizeOf(f:Opt("size")) end,
    Disable = function(f) StopTimer(f); ClearText(f) end,
})

-- The most worn piece you're wearing, in percent. nil when nothing wears or it can't be read.
local function LowestDurability()
    local low
    for slot = 1, 19 do
        local now, full = GetInventoryItemDurability(slot)
        now, full = Plain(now), Plain(full)
        if now and full and full > 0 then low = math.min(low or 100, now / full * 100) end
    end
    return low
end

local function DrawDurability(f)
    f.text:SetSizeOf(f:Opt("size"))
    local low = LowestDurability()
    if not low or (f:Opt("quietCombat") and InCombatLockdown()) then return f.text:Clear() end
    local pct = math.floor(low)
    if low < f:Opt("below") then
        f.text:Say(pct == 0 and "Broken gear: repair it" or ("Durability %d%%: time to repair"):format(pct), 1, low < 10 and 0.3 or 0.6, 0.3)
    elseif f:Opt("always") then
        f.text:Say(("Durability %d%%"):format(pct), 0.8, 0.8, 0.8)
    else
        f.text:Clear()
    end
end

CF:NewFeature("qol", {
    key = "durability", label = "Low durability warning", page = "alerts", group = "Reminders",
    tip = "Goes by your most worn piece, and clears once you repair.",
    options = {
        { key = "below", label = "Warn below %", kind = "stepper", min = 5, max = 100, step = 5, big = 20, default = 25 },
        { key = "always", label = "Always show the percent", default = false },
        { key = "quietCombat", label = "Hide in combat", default = false },
        SizeOption(18),
    },
    events = {
        UPDATE_INVENTORY_DURABILITY = DrawDurability,
        PLAYER_EQUIPMENT_CHANGED = DrawDurability,
        PLAYER_ENTERING_WORLD = DrawDurability,
        -- Combat has begun for us even if the lockdown hasn't.
        PLAYER_REGEN_DISABLED = function(f) if f:Opt("quietCombat") then f.text:Clear() end end,
        PLAYER_REGEN_ENABLED = DrawDurability,
    },
    Enable = function(f)
        Screen(f, "qol.durability", "Durability warning", { "TOP", "TOP", 0, -150 }, 18)
        DrawDurability(f)
    end,
    Changed = DrawDurability,
    Disable = ClearText,
})

local function UnspentTalents()
    local C, S = C_ClassTalents, C_SpecializationInfo
    if C and C.HasUnspentTalentPoints then
        if S and S.CanPlayerUseTalentUI and not S.CanPlayerUseTalentUI() then return 0 end
        local any, class, spec = C.HasUnspentTalentPoints()
        if not Plain(any) then return 0 end
        return (Plain(class) or 0) + (Plain(spec) or 0)
    end
    return UnitCharacterPoints and Plain(UnitCharacterPoints("player")) or 0
end

-- Legacy points are a talent currency shared by the three legacy trees. The season
-- caps how many can be spent, so points over the cap aren't worth a reminder.
local function UnspentLegacy()
    local C, K = C_Traits, Constants and Constants.LegacyConsts
    if not (K and C and C.GetConfigIDByTreeID and C.GetTreeCurrencyInfo) then return 0 end
    local tree = K.LEGACY_TREE_PROFESSIONS_ID
    local config = tree and C.GetConfigIDByTreeID(tree)
    if not config then return 0 end      -- not unlocked yet
    for _, c in ipairs(C.GetTreeCurrencyInfo(config, tree, true) or {}) do
        if c.traitCurrencyID == K.LEGACY_POINTS_TRAIT_CURRENCY_ID then
            local left, cap = Plain(c.quantity) or 0, Plain(c.maxQuantity) or 0
            if cap > 0 then left = math.min(left, cap - (Plain(c.spent) or 0)) end
            return math.max(0, left)
        end
    end
    return 0
end

local function DrawPoints(f)
    f.text:SetSizeOf(f:Opt("size"))
    if InCombatLockdown() then return end
    local parts = {}
    local function Add(n, what) if n > 0 then parts[#parts + 1] = ("%d %s point%s"):format(n, what, n == 1 and "" or "s") end end
    if f:Opt("talents") then Add(UnspentTalents(), "talent") end
    if f:Opt("legacy") then Add(UnspentLegacy(), "legacy") end
    if #parts > 0 then f.text:Say(table.concat(parts, " and ") .. " to spend", 0.4, 0.8, 1) else f.text:Clear() end
end
-- These events come in bursts, some a moment before the points are there.
local function PointsSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.5, function() f.soon = nil; DrawPoints(f) end)
end

CF:NewFeature("qol", {
    key = "unspentPoints", label = "Unspent points reminder", page = "alerts", group = "Reminders",
    tip = "Stays up while you have points to spend. Hidden in combat.",
    options = {
        { key = "talents", label = "Talent points", default = true },
        { key = "legacy", label = "Legacy points", default = true, tip = "As many as this season lets you spend." },
        SizeOption(18),
    },
    events = {
        PLAYER_ENTERING_WORLD = PointsSoon, PLAYER_LEVEL_UP = PointsSoon, CHARACTER_POINTS_CHANGED = PointsSoon,
        PLAYER_TALENT_UPDATE = PointsSoon, TRAIT_CONFIG_UPDATED = PointsSoon, TRAIT_TREE_CURRENCY_INFO_UPDATED = PointsSoon,
        MAJOR_FACTION_RENOWN_LEVEL_CHANGED = PointsSoon,
        PLAYER_REGEN_DISABLED = ClearText,
        PLAYER_REGEN_ENABLED = PointsSoon,
    },
    Enable = function(f)
        f.soon = nil
        Screen(f, "qol.points", "Unspent points", { "TOP", "TOP", 0, -180 }, 18)
        DrawPoints(f)
    end,
    Changed = DrawPoints,
    Disable = ClearText,
})
