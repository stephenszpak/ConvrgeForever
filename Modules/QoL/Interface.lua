-- Quality of Life: tooltips, less clutter, muted sounds and on-screen alerts.
-- Each is a Q.Add feature (see QoL.lua); `naowh` names NaowhForever's switch
-- for the same job, and ours waits while that one is on.

local _, CF = ...
local Q = CF.QoL
local Plain = Q.Plain

---------------------------------------------------------------------------
-- Tooltip IDs
---------------------------------------------------------------------------
local tipHooked

local function AddID(tt, label, id)
    id = Plain(id)
    if not id or not tt or not tt.AddLine or (tt.IsForbidden and tt:IsForbidden()) then return end
    local line = label .. " " .. tostring(id)
    if tt.cfIDLine == line then return end      -- some tooltips run the hook twice
    tt.cfIDLine = line
    tt:AddDoubleLine(label, tostring(id), 0.55, 0.55, 0.55, 0.85, 0.85, 0.85)
    tt:Show()
end

local function NpcID(guid)
    guid = Plain(guid)
    if type(guid) ~= "string" then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

local function HookTooltips()
    if tipHooked or not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType) then
        return
    end
    tipHooked = true
    local T = Enum.TooltipDataType
    local function On(kind, label, opt, getID)
        if not kind then return end
        TooltipDataProcessor.AddTooltipPostCall(kind, function(tt, data)
            if not Q.Active("tooltipIDs") or not Q.Opt(opt) or type(data) ~= "table" then return end
            AddID(tt, label, getID(data))
        end)
    end
    On(T.Spell, "Spell ID", "idSpell", function(d) return d.id end)
    On(T.Item, "Item ID", "idItem", function(d) return d.id end)
    On(T.Unit, "NPC ID", "idNPC", function(d) return NpcID(d.guid) end)
    On(T.Quest, "Quest ID", "idQuest", function(d) return d.id end)
    for _, tt in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tt then tt:HookScript("OnTooltipCleared", function(self) self.cfIDLine = nil end) end
    end
end

Q.Add("interface", {
    key = "tooltipIDs", label = "IDs on tooltips", default = true, naowh = "tooltipDisplay",
    tip = "Spell, item, NPC and quest IDs at the bottom of tooltips, where the game lets them be read.",
    options = {
        { key = "idSpell", label = "Spells", default = true },
        { key = "idItem", label = "Items", default = true },
        { key = "idNPC", label = "NPCs", default = true },
        { key = "idQuest", label = "Quests", default = true },
    },
    Enable = HookTooltips,
})

---------------------------------------------------------------------------
-- Clutter
---------------------------------------------------------------------------
Q.Add("interface", {
    key = "hideErrors", label = "Hide red error text", default = false, naowh = "hideErrors",
    tip = "No more \"Not enough rage\" and \"Out of range\" in the middle of the screen.",
    Enable = function() if UIErrorsFrame then UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE") end end,
    Disable = function() if UIErrorsFrame then UIErrorsFrame:RegisterEvent("UI_ERROR_MESSAGE") end end,
})

local zoneHooked
local function HideIfActive(self) if Q.Active("hideZoneText") then self:Hide() end end
Q.Add("interface", {
    key = "hideZoneText", label = "Hide zone names on screen", default = false, naowh = "hideZoneText",
    tip = "The zone and subzone names that fade in as you travel.",
    Enable = function()
        if zoneHooked then return end
        zoneHooked = true
        for _, f in ipairs({ ZoneTextFrame, SubZoneTextFrame }) do
            if f then f:HookScript("OnShow", HideIfActive) end
        end
    end,
})

local SCREENSHOT_EVENTS = { "SCREENSHOT_SUCCEEDED", "SCREENSHOT_FAILED", "SCREENSHOT_STARTED" }
Q.Add("interface", {
    key = "hideScreenshot", label = "Hide \"Screen captured\"", default = false, naowh = "hideScreenshot",
    tip = "Keeps the text off your screenshots.",
    Enable = function()
        if not ActionStatus then return end
        for _, ev in ipairs(SCREENSHOT_EVENTS) do pcall(ActionStatus.UnregisterEvent, ActionStatus, ev) end
    end,
    Disable = function()
        if not ActionStatus then return end
        for _, ev in ipairs(SCREENSHOT_EVENTS) do pcall(ActionStatus.RegisterEvent, ActionStatus, ev) end
    end,
})

local movieHooked
Q.Add("interface", {
    key = "skipCinematics", label = "Skip cinematics", default = false, naowh = "skipCinematics",
    tip = "Skips in-game cinematics and movies as they start.",
    events = {
        CINEMATIC_START = function()
            C_Timer.After(0.1, function()
                if CinematicFrame_CancelCinematic then CinematicFrame_CancelCinematic()
                elseif StopCinematic then StopCinematic() end
            end)
        end,
    },
    Enable = function()
        if movieHooked or not MovieFrame then return end
        movieHooked = true
        MovieFrame:HookScript("OnShow", function(self)
            if not Q.Active("skipCinematics") then return end
            if self.StopMovie then self:StopMovie() end
            if GameMovieFinished then GameMovieFinished() end
        end)
    end,
})

---------------------------------------------------------------------------
-- Mute sounds (file IDs from the game's file list on wago.tools)
---------------------------------------------------------------------------
local function MuteFeature(key, label, tip, naowh, files)
    local function Each(fn) if fn then for _, id in ipairs(files) do fn(id) end end end
    Q.Add("interface", {
        key = key, label = label, tip = tip, default = false, naowh = naowh, col = 2,
        Enable = function() Each(MuteSoundFile) end,
        Disable = function() Each(UnmuteSoundFile) end,
    })
end

MuteFeature("muteFizzle", "Mute spell fizzle", "The fizzle when a cast is interrupted or fails.", "muteFizzle",
    { 569772, 569773, 569774, 569775, 569776 })          -- sound/spells/fizzle/fizzle{holy,fire,nature,frost,shadow}a.ogg
MuteFeature("muteAuction", "Mute the auction house", "The sounds as the auction house window opens and closes.",
    "muteAuctionHouse", { 567482, 567499 })               -- sound/interface/auctionwindow{open,close}.ogg
MuteFeature("muteStrider", "Mute mechanostriders", "Mechanostrider mount and creature sounds.", "muteMechanostrider",
    { 555123, 555124, 555125, 555126, 555127, 555128, 555129, 555130, 555131, 555132, 555133 })   -- sound/creature/mechastrider/*

---------------------------------------------------------------------------
-- On-screen alerts
---------------------------------------------------------------------------
local combatText = Q.Display("CombatAlert", "Combat alert", "CENTER", 0, 150, 26)

Q.Add("alerts", {
    key = "combatAlert", label = "Combat alert", default = true, naowh = "combatAlert",
    tip = "A short flash of text as you enter and leave combat.",
    events = {
        PLAYER_REGEN_DISABLED = function() combatText:Say("+ Combat", 1, 0.3, 0.3, 1.2) end,
        PLAYER_REGEN_ENABLED = function() combatText:Say("- Combat", 0.4, 0.9, 0.4, 1.2) end,
    },
    Disable = function() combatText:Clear() end,
})

local timerText = Q.Display("CombatTimer", "Combat timer", "CENTER", 0, 110, 18)
local fightStart
local ticker

local function Clock(s)
    s = math.max(0, math.floor(s))
    return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end

local function TimerWanted(f)
    return not f.db.combatTimerInstance or IsInInstance()
end

Q.Add("alerts", {
    key = "combatTimer", label = "Combat timer", default = false, naowh = "combatTimer",
    tip = "How long the fight has run, on screen while you fight.",
    options = {
        { key = "combatTimerInstance", label = "Only in dungeons and raids", default = false },
        { key = "combatTimerChat", label = "Say the fight's length in chat", default = false },
    },
    events = {
        PLAYER_REGEN_DISABLED = function(f)
            if not TimerWanted(f) then return end
            fightStart = GetTime()
            timerText:Say("0:00", 1, 0.85, 0.3)
            if ticker then ticker:Cancel() end
            ticker = C_Timer.NewTicker(0.25, function()
                if fightStart then timerText.text:SetText(Clock(GetTime() - fightStart)) end
            end)
        end,
        PLAYER_REGEN_ENABLED = function(f)
            if ticker then ticker:Cancel(); ticker = nil end
            if not fightStart then return end
            local secs = GetTime() - fightStart
            fightStart = nil
            timerText:Say(Clock(secs), 0.7, 0.7, 0.7, 3)
            if f.db.combatTimerChat and secs >= 1 then Q.Say("Fight lasted " .. Clock(secs) .. ".") end
        end,
    },
    Disable = function()
        if ticker then ticker:Cancel(); ticker = nil end
        fightStart = nil
        timerText:Clear()
    end,
})

-- Lowest durability percent over your equipped gear, or nil with nothing that wears.
local function LowestDurability()
    local low
    for slot = 1, 19 do
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and max > 0 then
            local pct = cur / max * 100
            if not low or pct < low then low = pct end
        end
    end
    return low
end

local durText = Q.Display("Durability", "Durability warning", "TOP", 0, -180, 18)

Q.Add("alerts", {
    key = "durability", label = "Low durability warning", default = false, naowh = "durability", col = 2,
    tip = "Text on screen while any piece of your gear is below the threshold. Hidden in combat.",
    options = {
        { key = "durabilityBelow", label = "Warn below %", kind = "stepper", min = 5, max = 90, step = 5, big = 20,
          default = 20 },
    },
    events = {
        UPDATE_INVENTORY_DURABILITY = function(f) f:Redraw() end,
        PLAYER_EQUIPMENT_CHANGED = function(f) f:Redraw() end,
        PLAYER_ENTERING_WORLD = function(f) f:Redraw() end,
        PLAYER_REGEN_DISABLED = function() durText:Clear() end,
        PLAYER_REGEN_ENABLED = function(f) f:Redraw() end,
    },
    Enable = function(f) f:Redraw() end,
    Disable = function() durText:Clear() end,
    Redraw = function(f)
        if InCombatLockdown() then return end
        local low = LowestDurability()
        if low and low < (f.db.durabilityBelow or 20) then
            durText:Say(("Durability %d%%: repair soon"):format(math.floor(low)), 1, low < 10 and 0.3 or 0.6, 0.3)
        else
            durText:Clear()
        end
    end,
})

local talentText = Q.Display("TalentPoints", "Talent points", "TOP", 0, -210, 16)

local function UnspentTalents()
    if UnitCharacterPoints then
        local n = UnitCharacterPoints("player")
        if type(n) == "number" then return n end
    end
    if GetUnspentTalentPoints then
        local ok, n = pcall(GetUnspentTalentPoints)
        if ok and type(n) == "number" then return n end
    end
    return 0
end

Q.Add("alerts", {
    key = "talentPoints", label = "Unspent talent points", default = false, naowh = "talentPoints", col = 2,
    tip = "Text on screen while you have talent points to spend. Hidden in combat.",
    events = {
        CHARACTER_POINTS_CHANGED = function(f) f:Redraw() end,
        PLAYER_LEVEL_UP = function(f) C_Timer.After(1, function() f:Redraw() end) end,
        PLAYER_ENTERING_WORLD = function(f) f:Redraw() end,
        PLAYER_REGEN_DISABLED = function() talentText:Clear() end,
        PLAYER_REGEN_ENABLED = function(f) f:Redraw() end,
    },
    Enable = function(f) f:Redraw() end,
    Disable = function() talentText:Clear() end,
    Redraw = function()
        if InCombatLockdown() then return end
        local n = UnspentTalents()
        if n > 0 then
            talentText:Say(n == 1 and "1 talent point to spend" or (n .. " talent points to spend"), 0.4, 0.8, 1)
        else
            talentText:Clear()
        end
    end,
})
