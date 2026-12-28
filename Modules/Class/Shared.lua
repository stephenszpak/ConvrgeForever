-- Class tools that several classes share: pets, tracking, stealth and the five second rule.
--
--   CF.Class.Known(...)            does the player know any of these spells
--   CF.Class.ManaCost(spellID)     its mana cost: a number, "hidden", or nil when it has none
--   CF.Class.FiveSeconds(page)     makes the five second rule's card on that page; returns
--                                  { Attach = fn(statusbar or nil) }: draw on that bar instead

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local Class = CF.Class
local TOKEN = Class.Token()
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

if not Class.Page("ALL", { key = "shared", label = "Reminders", summary = "reminders" }) then return end

function Class.Known(...)
    local B = C_SpellBook
    local fn = B and (B.IsSpellKnown or B.IsSpellKnownOrInSpellBook) or IsPlayerSpell
    if not fn then return false end
    for i = 1, select("#", ...) do
        if Plain(fn((select(i, ...)))) then return true end
    end
    return false
end
local Known = Class.Known

function Class.ManaCost(spellID)
    local costs = spellID and C_Spell.GetSpellPowerCost and C_Spell.GetSpellPowerCost(spellID)
    if type(costs) ~= "table" then return nil end
    for _, c in ipairs(costs) do
        local needs = Plain(c.requiredAuraID)
        if Plain(c.type) == MANA and not (needs and needs ~= 0 and Plain(c.hasRequiredAura) == false) then
            if CF.IsSecret(c.cost) then return "hidden" end
            if c.cost and c.cost > 0 then return c.cost end
        end
    end
end

-- "world", "dungeons" (raids too) or "battlegrounds"
local function Place()
    local inside, kind = IsInInstance()
    kind = Plain(kind)
    if not Plain(inside) then return "world" end
    return (kind == "pvp" or kind == "arena") and "battlegrounds" or "dungeons"
end

local function Away()
    return Plain(UnitIsDeadOrGhost("player")) or Plain(UnitOnTaxi("player")) or (UnitInVehicle and Plain(UnitInVehicle("player")))
end

---------------------------------------------------------------------------
-- A notice: an icon over a line of text, and a second line whose opacity may be hidden
---------------------------------------------------------------------------
local function Notice(f, key, label, y, sample)
    local n = CreateFrame("Frame", nil, UIParent)
    n:SetFrameStrata("HIGH")
    n:EnableMouse(false)
    n:Hide()
    n.icon = D.Icon(n)
    n.icon:SetPoint("TOP")
    n.text, n.low = n:CreateFontString(nil, "OVERLAY"), n:CreateFontString(nil, "OVERLAY")
    n.low:SetPoint("TOP", n.text, "BOTTOM", 0, -2)
    function n:Restyle()
        local look, size, icon = D.Look(), f:Opt("size") or 20, f:Opt("icon")
        local big = math.floor(size * 1.7)
        D.SetFont(self.text, look, size, "OUTLINE")
        D.SetFont(self.low, look, size, "OUTLINE")
        self.icon:Style(big)
        self.icon:SetShown(icon and true or false)
        self.text:ClearAllPoints()
        self.text:SetPoint("TOP", 0, icon and -(big + 4) or 0)
        self:SetSize(220, size * 2 + 6 + (icon and big + 4 or 0))
    end
    W.OnSkinChanged(function() n:Restyle() end)
    n:Restyle()
    CF.Layout.Register(key, {
        frame = n, label = label, default = { "CENTER", "CENTER", 0, y }, place = true,
        active = function() return f.active end,
        preview = function(on)
            n.previewing = on
            if on then
                n.text:SetText(sample(f))
                n.text:SetTextColor(1, 1, 1)
                n.low:SetText("")
                n.icon:SetAlpha(1)
                n:Show()
            else
                f:Refresh()
            end
        end,
    })
    return n
end

---------------------------------------------------------------------------
-- Pet tracker
---------------------------------------------------------------------------
local PETS = {
    HUNTER = { icon = 132161, spells = { 883 } },
    WARLOCK = { icon = 136218, spells = { 688, 697, 712, 713, 691 } },
}
local SACRIFICE = 18788
local SACRIFICED = { 18789, 18790, 18791, 18792 }   -- the buff each demon leaves
local ORANGE, RED = { 1, 0.65, 0.2 }, { 1, 0.3, 0.3 }

-- Has the warlock given the demon up for its buff? Read whenever it can be; in a fight the
-- cast itself is what tells us.
local function Sacrificed(f)
    if TOKEN ~= "WARLOCK" then return false end
    if CF.AurasReadable() and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        f.gaveUp = false
        for _, id in ipairs(SACRIFICED) do
            if C_UnitAuras.GetPlayerAuraBySpellID(id) ~= nil then f.gaveUp = true end
        end
    end
    return f.gaveUp
end

local function PetPassive()
    if not GetPetActionInfo then return false end
    for i = 1, NUM_PET_ACTION_SLOTS or 10 do
        local name, _, _, active = GetPetActionInfo(i)
        if Plain(name) == "PET_MODE_PASSIVE" then return Plain(active) and true or false end
    end
    return false
end

-- 1 unhappy, 2 content, 3 happy
local function PetMood()
    local fn = C_PetInfo and C_PetInfo.GetPetHappiness or GetPetHappiness
    return fn and Plain((fn()))
end

local function MakePetTracker(kind)
    local curve, curveAt      -- turns the pet's health into 1 (low) or 0 without us knowing it
    local watcher

    -- 1 when low, 0 when not; hidden on this client, so it only ever goes to SetAlpha.
    local function LowAlpha(at)
        if UnitHealthPercent and C_CurveUtil and C_CurveUtil.CreateCurve then
            if curveAt ~= at then
                curve, curveAt = C_CurveUtil.CreateCurve(), at
                curve:SetType(Enum.LuaCurveType.Step)
                curve:AddPoint(0, 1)
                curve:AddPoint(at / 100, 0)
            end
            return UnitHealthPercent("pet", true, curve)
        end
        local hp, most = Plain(UnitHealth("pet")), Plain(UnitHealthMax("pet"))
        return hp and most and most > 0 and hp / most * 100 < at and 1 or 0
    end

    local function Quiet(f)
        if Plain(IsMounted()) and f:Opt("mounted") then return true end
        if Away() then return true end
        if f:Opt("combat") and not InCombatLockdown() then return true end
        return f:Opt("instances") and Place() ~= "dungeons"
    end

    local options = {
        { key = "passive", label = "Warn while it's on passive", default = true },
        { key = "low", label = "Warn when its health is low", default = true,
            tip = "The game hides health from addons, so this can only be a text: no sound." },
        { key = "lowAt", label = "Low is under (%)", kind = "stepper", min = 5, max = 90, step = 5, default = 35,
            when = function(f) return f:Opt("low") end },
        { key = "combat", label = "Only in combat", default = false },
        { key = "instances", label = "Only in dungeons and raids", default = false },
        { key = "mounted", label = "Hide while mounted", default = true },
        { key = "icon", label = "Show an icon", default = true },
        { key = "size", label = "Text size", kind = "stepper", min = 10, max = 48, step = 1, big = 4, default = 20 },
        { key = "missingText", label = "No pet", kind = "text", default = "No pet" },
        { key = "passiveText", label = "Passive", kind = "text", default = "Pet is passive" },
        { key = "lowText", label = "Low health", kind = "text", default = "Pet's health is low" },
    }
    if TOKEN == "HUNTER" then
        table.insert(options, 1, { key = "unhappy", label = "Warn while it's unhappy", default = true })
        options[#options + 1] = { key = "unhappyText", label = "Unhappy", kind = "text", default = "Pet is unhappy" }
    end

    local function Soon(f, wait)
        f.quietUntil = GetTime() + wait
        f:Refresh()
        f:After(wait + 0.1, f.Refresh)
    end

    CF:NewFeature("class", {
        key = "petTracker", label = "Pet tracker", page = "shared",
        tip = "Says so when your pet is gone or dead, on passive, unhappy or low on health. Move it with /cf move.",
        options = options,
        Refresh = function(f)
            local n = f.notice
            if not n or n.previewing then return end
            local problems, low = nil, false
            if f.active and not Quiet(f) and Known(unpack(kind.spells)) then
                if not Plain(UnitExists("pet")) or Plain(UnitIsDead("pet")) then
                    if GetTime() >= (f.quietUntil or 0) and not Sacrificed(f) then problems = f:Opt("missingText") end
                else
                    if f:Opt("unhappy") and PetMood() == 1 then problems = f:Opt("unhappyText") end
                    if f:Opt("passive") and PetPassive() then
                        problems = (problems and problems .. "\n" or "") .. f:Opt("passiveText")
                    end
                    low = f:Opt("low")
                end
            end
            n:SetShown((problems or low) and true or false)
            if not n:IsShown() then return end
            n.text:SetText(problems or "")
            n.text:SetTextColor(unpack(problems == f:Opt("missingText") and RED or ORANGE))
            n.low:SetText(low and f:Opt("lowText") or "")
            n.low:SetTextColor(unpack(RED))
            local alpha = low and LowAlpha(f:Opt("lowAt")) or 0
            n.low:SetAlpha(alpha)
            n.icon:SetAlpha(problems and 1 or alpha)
        end,
        events = {
            UNIT_PET = function(f, unit) if Plain(unit) == "player" then Soon(f, 1.5) end end,
            PLAYER_MOUNT_DISPLAY_CHANGED = function(f) Soon(f, 3) end,   -- it comes back a moment after you get off
            PLAYER_ENTERING_WORLD = function(f) Soon(f, 4) end,
            PLAYER_CONTROL_GAINED = function(f) Soon(f, 3) end,
            PLAYER_ALIVE = function(f) Soon(f, 3) end,
            PLAYER_UNGHOST = function(f) Soon(f, 3) end,
            PLAYER_DEAD = function(f) f:Refresh() end,
            PET_BAR_UPDATE = function(f) f:Refresh() end,
            UNIT_HAPPINESS = function(f) f:Refresh() end,
            PLAYER_REGEN_DISABLED = function(f) f:Refresh(); f:After(0.1, f.Refresh) end,   -- it's only official a moment later
            PLAYER_REGEN_ENABLED = function(f) f:Refresh() end,
        },
        Enable = function(f)
            if not f.notice then
                f.notice = Notice(f, "class.pet", "Pet tracker", 130, function() return f:Opt("missingText") end)
                f.notice.icon:SetIcon(kind.icon)
                watcher = CreateFrame("Frame")
                watcher:SetScript("OnEvent", function(_, event, _, _, spell)
                    if event == "UNIT_SPELLCAST_SUCCEEDED" then
                        if CF.IsSecret(spell) and Known(SACRIFICE) or Plain(spell) == SACRIFICE then f.gaveUp = true end
                    else
                        f:Refresh()
                    end
                end)
            end
            watcher:RegisterUnitEvent("UNIT_HEALTH", "pet")
            watcher:RegisterUnitEvent("UNIT_MAXHEALTH", "pet")
            if TOKEN == "WARLOCK" then watcher:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player") end
            f.notice:Restyle()
            Soon(f, 1.5)
            f:Every(5, f.Refresh)      -- moods and stances don't always announce themselves
        end,
        Disable = function(f)
            if watcher then watcher:UnregisterAllEvents() end
            f:Refresh()
        end,
        Changed = function(f) f.notice:Restyle(); f:Refresh() end,
    })
end
if PETS[TOKEN] then MakePetTracker(PETS[TOKEN]) end

---------------------------------------------------------------------------
-- Tracking
---------------------------------------------------------------------------
local FIND_TREASURE, TRACK_HUMANOIDS_CAT, CAT = 2481, 5225, 1
local LABELS = {
    [1494] = "Beasts", [19883] = "Humanoids", [19884] = "Undead", [19885] = "Hidden", [19880] = "Elementals", [19878] = "Demons",
    [19882] = "Giants", [19879] = "Dragonkin", [TRACK_HUMANOIDS_CAT] = "Humanoids", [5500] = "Demons", [5502] = "Undead",
    [2580] = "Minerals", [2383] = "Herbs", [43308] = "Fish",
}
local BY_CLASS = {
    HUNTER = { 1494, 19883, 19884, 19885, 19880, 19878, 19882, 19879 },
    DRUID = { TRACK_HUMANOIDS_CAT }, WARLOCK = { 5500 }, PALADIN = { 5502 },
}
local FISH, HERBS, MINERALS = 43308, 2383, 2580
local LATER_RANK = { [8388] = 2580, [8387] = 2383 }
local TRACKERS = {}
for _, id in ipairs(BY_CLASS[TOKEN] or {}) do TRACKERS[#TRACKERS + 1] = id end
for _, id in ipairs({ 2580, 2383, FISH }) do TRACKERS[#TRACKERS + 1] = id end

do
    local choices = { { "OFF", "No reminder" }, { "ANY", "Any tracking" }, { "GATHER", "Herbs or minerals" } }
    for _, id in ipairs(TRACKERS) do choices[#choices + 1] = { tostring(id), LABELS[id] } end

    -- Settings are shared by your characters, but what there is to track isn't: a set per class.
    local options = {}
    for _, p in ipairs({ { "world", "Out in the world", "ANY" }, { "dungeons", "Dungeons and raids", "OFF" },
        { "battlegrounds", "Battlegrounds", "OFF" } }) do
        options[#options + 1] = { key = p[1] .. TOKEN, label = p[2], kind = "choice", choices = choices, default = p[3] }
    end
    local _, race = UnitRace("player")
    if race == "Dwarf" then
        options[#options + 1] = { key = "treasure", label = "Find Treasure as well", default = true,
            tip = "It works beside any other tracking, so it gets a reminder of its own." }
    end
    options[#options + 1] = { key = "gather", label = "Any tracking: offer herbs or minerals first", default = false,
        tip = "When nothing is on, the button offers what your gathering profession tracks before anything else. If you have both, the one you used last." }
    options[#options + 1] = { key = "fish", label = "Any tracking: offer Find Fish too", default = false,
        tip = "Find Fish always counts as tracking while it's on. This lets the button switch it on when you know nothing better." }
    options[#options + 1] = { key = "resting", label = "Not in cities and inns", default = true }
    options[#options + 1] = { key = "size", label = "Size", kind = "stepper", min = 20, max = 80, step = 2, big = 8, default = 40 }

    local button, previewing

    -- What's switched on, by spell; nil when the client won't say.
    local function Active()
        local M = C_Minimap
        if not (M and M.GetNumTrackingTypes and M.GetTrackingInfo) then return nil end
        local on = {}
        for i = 1, Plain(M.GetNumTrackingTypes()) or 0 do
            local info = M.GetTrackingInfo(i)
            if type(info) == "table" and Plain(info.type) == "spell" then
                local id = Plain(info.spellID)
                if not id or CF.IsSecret(info.active) then return nil end
                if info.active then on[LATER_RANK[id] or id] = true end
            end
        end
        return on
    end

    -- Track Humanoids is a cat's: no use offering it in another form.
    local function CanUse(id)
        if id == TRACK_HUMANOIDS_CAT and not (GetShapeshiftFormID and Plain(GetShapeshiftFormID()) == CAT) then return false end
        return Known(id) or (id == 2580 and Known(8388)) or (id == 2383 and Known(8387))
    end

    -- Herbs or minerals: the one used last, else whichever you know.
    local function Gathering(store)
        if store.lastGathering and CanUse(store.lastGathering) then return store.lastGathering end
        return CanUse(HERBS) and HERBS or CanUse(MINERALS) and MINERALS or nil
    end

    local function Offer(f)
        if not f.active or InCombatLockdown() or Away() or Plain(IsMounted()) then return nil end
        if f:Opt("resting") and Plain(IsResting()) then return nil end
        local want = f:Opt(Place() .. TOKEN)
        if want == "OFF" then return nil end
        local on = Active()
        if not on then return nil end
        local store = Class.module.char
        local any
        for id in pairs(on) do
            if id ~= FIND_TREASURE then any = true end
            if LABELS[id] and id ~= FISH then store.lastTracking = id end
        end
        for _, t in ipairs({ HERBS, MINERALS }) do if on[t] then store.lastGathering = t end end
        local id, gather = tonumber(want), Gathering(store)
        if id and CanUse(id) then
            if not on[id] then return id end
        elseif want == "GATHER" and gather then
            if not (on[HERBS] or on[MINERALS]) then return gather end
        elseif not any then
            if f:Opt("gather") and gather then return gather end
            if store.lastTracking and CanUse(store.lastTracking) then return store.lastTracking end
            for _, t in ipairs(TRACKERS) do if (t ~= FISH or f:Opt("fish")) and CanUse(t) then return t end end
        end
        if f:Opt("treasure") and not on[FIND_TREASURE] and Known(FIND_TREASURE) then return FIND_TREASURE end
    end

    local function SpellName(id) return Plain(C_Spell.GetSpellName(id)) end

    local function MakeButton(f)
        local b = CreateFrame("Button", "ConvrgeForeverTracking", UIParent, "SecureActionButtonTemplate")
        b:SetFrameStrata("MEDIUM")
        b:RegisterForClicks("AnyUp", "AnyDown")
        b:SetAttribute("type1", "spell")
        b.icon = D.Icon(b)
        b.icon:SetPoint("CENTER")
        b.text = b:CreateFontString(nil, "OVERLAY")
        b.text:SetPoint("TOP", b, "BOTTOM", 0, -4)
        b:SetScript("PostClick", function(_, which, down)
            if which == "RightButton" and not down then f.notNow = b.spell; f:Refresh() end
        end)
        b:SetScript("OnEnter", function()
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:SetText(b.text:GetText() or "", 1, 1, 1)
            GameTooltip:AddLine("Click: switch it on.\nRight-click: not now.", 0.7, 0.7, 0.7)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", GameTooltip_Hide)
        b:Hide()
        CF.Layout.Register("class.tracking", {
            frame = b, label = "Tracking reminder", default = { "CENTER", "CENTER", 220, 60 }, place = true, fixedSize = true,
            active = function() return f.active end,
            preview = function(on) previewing = on; f:Refresh() end,
        })
        return b
    end

    -- The button is secure, so all of this waits for the end of a fight. While it's up a state
    -- driver takes it away when one starts.
    local function Apply(f)
        if not button then
            if not f.active then return end
            button = MakeButton(f)
            W.OnSkinChanged(function() f:Refresh() end)
        end
        local id = Offer(f)
        if not id then f.notNow = nil elseif id == f.notNow then id = nil end
        local spell = id or previewing and (TRACKERS[1])
        local size = f:Opt("size") or 40
        button:SetSize(size, size)
        button.icon:Style(size)
        D.SetFont(button.text, D.Look(), 12, "OUTLINE")
        button.spell = id
        button:SetAttribute("spell", id and SpellName(id) or nil)
        if spell then
            button.icon:SetIcon(Plain(C_Spell.GetSpellTexture(spell)))
            button.text:SetText((SpellName(spell) or LABELS[spell] or "Tracking") .. " is off")
        end
        local show = spell and true or false
        if show and not previewing then
            RegisterStateDriver(button, "visibility", "[combat] hide; show")
        else
            UnregisterStateDriver(button, "visibility")
        end
        button:SetShown(show)
    end

    local function Soon(f)
        if f.soon then return end
        f.soon = true
        f:After(0.5, function() f.soon = nil; f:Refresh() end)
    end

    CF:NewFeature("class", {
        key = "tracking", label = "Tracking reminder", page = "shared",
        tip = "A button that shows up when your tracking is off, or isn't the one you picked for where you are. A click switches it on, "
            .. "a right-click puts it away for now. Not in combat, and only for tracking this character knows.",
        options = options,
        Refresh = function(f) CF.AfterCombat("class.tracking", function() Apply(f) end) end,
        events = {
            MINIMAP_UPDATE_TRACKING = Soon, SPELLS_CHANGED = Soon, PLAYER_REGEN_ENABLED = Soon, PLAYER_UPDATE_RESTING = Soon,
            PLAYER_MOUNT_DISPLAY_CHANGED = Soon, UPDATE_SHAPESHIFT_FORM = Soon, PLAYER_ALIVE = Soon, PLAYER_UNGHOST = Soon,
            PLAYER_DEAD = Soon, PLAYER_CONTROL_LOST = Soon, PLAYER_CONTROL_GAINED = Soon,
            PLAYER_ENTERING_WORLD = function(f) f.notNow = nil; Soon(f) end,
        },
        Enable = function(f) f.soon = nil; Soon(f) end,
        Disable = function(f) f:Refresh() end,
        Changed = function(f) f:Refresh() end,
    })
end

---------------------------------------------------------------------------
-- Stealth reminder
---------------------------------------------------------------------------
local STEALTH = { ROGUE = { 1784, 1785, 1786, 1787 }, DRUID = { 5215, 6783, 9913 } }

if STEALTH[TOKEN] then
    local ranks = STEALTH[TOKEN]
    local options = {
        { key = "group", label = "Only in a group", default = false },
        { key = "resting", label = "Hide while resting", default = true },
        { key = "stealthed", label = "Show while stealthed too", default = false },
        { key = "icon", label = "Show an icon with its cooldown", default = true },
        { key = "size", label = "Text size", kind = "stepper", min = 10, max = 48, step = 1, big = 4, default = 20 },
        { key = "outText", label = "Out of stealth", kind = "text", default = "Not stealthed" },
        { key = "inText", label = "Stealthed", kind = "text", default = "Stealthed" },
    }
    if TOKEN == "DRUID" then table.insert(options, 1, { key = "cat", label = "Only in Cat Form", default = true }) end

    local function Cooldown(f)
        if not (f.notice and f.notice:IsShown() and f:Opt("icon")) then return end
        local cd = C_Spell.GetSpellCooldown and C_Spell.GetSpellCooldown(ranks[1])
        local start, long = Plain(cd and cd.startTime), Plain(cd and cd.duration)
        if not (start and long) then return end
        if long <= 1.5 then start, long = 0, 0 end      -- only the global cooldown
        f.notice.icon:SetCooldown(start, long)
    end
    local function Refresh(f) f:Refresh() end

    CF:NewFeature("class", {
        key = "stealth", label = "Stealth reminder", page = "shared",
        tip = "A line on screen while you're out of combat and not stealthed. Move it with /cf move.",
        options = options,
        Refresh = function(f)
            local n = f.notice
            if not n or n.previewing then return end
            local hidden = Plain(IsStealthed and IsStealthed())
            local show = f.active and hidden ~= nil and Known(unpack(ranks)) and not Away() and not Plain(IsMounted())
                and not (f:Opt("group") and not Plain(IsInGroup())) and not (f:Opt("resting") and Plain(IsResting()))
            if show and hidden then show = f:Opt("stealthed")
            elseif show then
                show = not InCombatLockdown()
                    and not (f:Opt("cat") and not (GetShapeshiftFormID and Plain(GetShapeshiftFormID()) == CAT))
            end
            n:SetShown(show and true or false)
            if not show then return end
            n.text:SetText(f:Opt(hidden and "inText" or "outText"))
            n.text:SetTextColor(unpack(hidden and { 0.5, 1, 0.5 } or ORANGE))
            Cooldown(f)
        end,
        events = {
            UPDATE_STEALTH = Refresh, PLAYER_REGEN_DISABLED = function(f)
                if f.notice and not f.notice.previewing and not Plain(IsStealthed and IsStealthed()) then f.notice:Hide() end
            end,
            PLAYER_REGEN_ENABLED = Refresh, PLAYER_UPDATE_RESTING = Refresh, UPDATE_SHAPESHIFT_FORM = Refresh,
            GROUP_ROSTER_UPDATE = Refresh, PLAYER_MOUNT_DISPLAY_CHANGED = Refresh, PLAYER_ENTERING_WORLD = Refresh, PLAYER_DEAD = Refresh,
            PLAYER_ALIVE = Refresh, PLAYER_UNGHOST = Refresh, PLAYER_CONTROL_LOST = Refresh, PLAYER_CONTROL_GAINED = Refresh,
            SPELLS_CHANGED = Refresh, SPELL_UPDATE_COOLDOWN = Cooldown,
        },
        Enable = function(f)
            if not f.notice then
                f.notice = Notice(f, "class.stealth", "Stealth reminder", 90, function() return f:Opt("outText") end)
                f.notice.icon:SetIcon(Plain(C_Spell.GetSpellTexture(ranks[1])))
            end
            f.notice:Restyle()
            f:Refresh()
        end,
        Disable = function(f) f:Refresh() end,
        Changed = function(f) f.notice:Restyle(); f:Refresh() end,
    })
end

---------------------------------------------------------------------------
-- Five second rule: mana from Spirit stops for five seconds after a spell that cost mana,
-- then comes back every two seconds. Mana itself may be hidden, so this goes by the cast,
-- the spell's cost and when the game says mana changed.
---------------------------------------------------------------------------
local PAUSE, TICK = 5, 2

function Class.FiveSeconds(page)
    local F = {}
    local f
    local own, draw, events, host
    local spentAt, tickAt, aliveAt, strays, lastMana = nil, nil, 0, 0, nil
    local shown, previewing      -- the tenths now in the countdown

    local function Anchor(own, draw, h)
        draw:SetParent(h or own)
        draw:ClearAllPoints()
        draw:SetAllPoints(h or own)
        draw:SetFrameLevel((h or own):GetFrameLevel() + 3)
        draw.line:ClearAllPoints()
        if h then
            draw.line:SetPoint("TOPLEFT", draw, "BOTTOMLEFT", 0, -2)
            draw.line:SetPoint("TOPRIGHT", draw, "BOTTOMRIGHT", 0, -2)
            draw.line:SetHeight(f:Opt("height"))
        else
            draw.line:SetPoint("TOPLEFT", 1, -1)
            draw.line:SetPoint("BOTTOMRIGHT", -1, 1)
        end
        draw.count:ClearAllPoints()
        draw.count:SetPoint("LEFT", draw, "RIGHT", 5, 0)
    end

    local function Stop()
        if not draw then return end
        draw:SetScript("OnUpdate", nil)
        draw:Hide()
        if own then own:SetShown(previewing and not host or false) end
    end

    local function Step()
        local now = GetTime()
        local left = spentAt and spentAt + PAUSE - now or 0
        if left > 0 then
            draw.spark:Hide()
            draw.line:SetValue(left)
            local tenths = math.floor(left * 10)
            if tenths ~= shown and f:Opt("count") then
                shown = tenths
                draw.count:SetFormattedText("%.1f", left)
            end
            return
        end
        if spentAt then
            spentAt, shown = nil, nil
            aliveAt = now          -- mana should start coming in: give it time to
            draw.line:SetValue(0)
            draw.count:SetText("")
        end
        if f:Opt("spark") and tickAt and now - aliveAt < TICK * 2.3 then
            draw.spark:Show()
            draw.spark:SetPoint("CENTER", draw, "LEFT", (now - tickAt) % TICK / TICK * draw:GetWidth(), 0)
        else
            Stop()     -- mana is full, or it isn't known when it comes
        end
    end

    local function Start()
        if not (f.active and draw) or previewing then return end
        draw:Show()
        if not host then own:Show() end
        draw.line:SetShown(f:Opt("line"))
        draw:SetScript("OnUpdate", Step)
        Step()
    end

    local function Dress(own, draw, host)
        local look = D.Look()
        own:SetSize(f:Opt("width"), math.max(4, f:Opt("height") + 2))
        D.Paint(own, look)
        D.Fill(draw.line, look)
        local c = f:Opt("color")
        draw.line:SetStatusBarColor(c[1], c[2], c[3], 1)
        draw.spark:SetSize(2, (host and host:GetHeight() or own:GetHeight()) + 4)
        D.SetFont(draw.count, look, 12, "OUTLINE")
        Anchor(own, draw, host)
    end
    local function Restyle() if own then Dress(own, draw, host) end end

    -- One arrival of mana. Those on the beat keep it exact; two in a row off it move it.
    local function Tick(now)
        aliveAt = now
        if tickAt then
            local off = (now - tickAt) % TICK
            if off > 0.3 and off < TICK - 0.3 then
                strays = strays + 1
                if strays < 2 then return end
            end
        end
        tickAt, strays = now, 0
    end

    local function OnEvent(_, event, _, kind, spell)
        local now = GetTime()
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            local id = Plain(spell)
            if id and Class.ManaCost(id) then
                spentAt, shown = now, nil
                if not f:Opt("count") then draw.count:SetText("") end
                Start()
            end
            return
        end
        if Plain(kind) ~= "MANA" then return end
        local mana = Plain(UnitPower("player", MANA))
        local before = lastMana
        lastMana = mana
        if mana then
            if not before or mana <= before then return end
            local most = Plain(UnitPowerMax("player", MANA))
            Tick(now)
            if most and mana >= most then aliveAt = 0 return end
        elseif spentAt then
            return      -- hidden: it may be the spell being paid for
        else
            Tick(now)
        end
        if f:Opt("spark") and not draw:GetScript("OnUpdate") then Start() end
    end

    local function Parts(parent)
        local own = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        own:EnableMouse(false)
        own:Hide()
        local draw = CreateFrame("Frame", nil, own)
        draw:Hide()
        draw.line = CreateFrame("StatusBar", nil, draw)
        draw.line:SetStatusBarTexture(W.WHITE)
        draw.line:SetMinMaxValues(0, PAUSE)
        draw.over = CreateFrame("Frame", nil, draw)
        draw.over:SetAllPoints()
        draw.over:SetFrameLevel(draw:GetFrameLevel() + 5)
        draw.spark = draw.over:CreateTexture(nil, "OVERLAY")
        draw.spark:SetColorTexture(1, 1, 1, 0.9)
        draw.count = draw.over:CreateFontString(nil, "OVERLAY")
        return own, draw
    end

    -- A copy for the preview: the five seconds, then two arrivals of mana, over and over.
    local function Sample(_, stage)
        local o, d = Parts(stage)
        local copy = { frame = o }
        function copy:Draw()
            Dress(o, d, nil)
            o:Show()
            d:Show()
            d.line:SetShown(f:Opt("line"))
            self:Tick(GetTime())
        end
        function copy:Size() return f:Opt("width") + 80, math.max(24, o:GetHeight()) end      -- the countdown is beside it
        function copy:Tick(now)
            local t = now % (PAUSE + 2 * TICK)
            local left = math.max(0, PAUSE - t)
            d.line:SetValue(left)
            d.count:SetText(f:Opt("count") and left > 0 and ("%.1f"):format(left) or "")
            d.spark:SetShown(left == 0 and f:Opt("spark"))
            d.spark:SetPoint("CENTER", d, "LEFT", (t - PAUSE) % TICK / TICK * f:Opt("width"), 0)
        end
        return copy
    end

    local function Make()
        own, draw = Parts(UIParent)
        events = CreateFrame("Frame")
        events:SetScript("OnEvent", OnEvent)
        F.draw, F.own = draw, own
        Restyle()
        W.OnSkinChanged(Restyle)
        CF.Layout.Register("class.fiveSeconds", {
            frame = own, label = "Five second rule", default = { "CENTER", "CENTER", 0, -205 }, place = true,
            active = function() return f.active and not host end,
            preview = function(on)
                previewing = on
                Stop()
                if on and not host then
                    draw:Show(); draw.line:Show(); draw.spark:Hide()
                    draw.line:SetValue(3)
                    draw.count:SetText(f:Opt("count") and "3.0" or "")
                elseif not on then
                    draw.count:SetText("")
                    if spentAt then Start() end
                end
            end,
        })
    end

    f = CF:NewFeature("class", {
        key = "fiveSeconds", label = "Five second rule", page = page,
        tip = "Mana from Spirit stops for five seconds after a spell that cost mana. This shows how long is left, and then when the next "
            .. "mana comes in, worked out from when it came before."
            .. (page == "druid" and " It's drawn on the mana bar when that's on, else on a bar of its own." or " Move it with /cf move."),
        options = {
            { key = "line", label = "A line that runs out", default = true },
            { key = "count", label = "Countdown", default = true },
            { key = "spark", label = "Spark for the next mana", default = true },
            { key = "color", label = "Line color", kind = "color", default = { 0.95, 0.75, 0.25 } },
            { key = "height", label = "Line height", kind = "stepper", min = 1, max = 20, step = 1, big = 4, default = 4 },
            { key = "width", label = "Width of its own bar", kind = "stepper", min = 60, max = 500, step = 5, big = 20, default = 200 },
        },
        Sample = Sample,
        Enable = function()
            if not own then Make() end
            spentAt, tickAt, lastMana = nil, nil, Plain(UnitPower("player", MANA))
            Restyle()
            events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
            events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
        end,
        Disable = function()
            if events then events:UnregisterAllEvents() end
            Stop()
        end,
        Changed = function()
            Restyle()
            draw.count:SetText("")
            if draw:GetScript("OnUpdate") then Start() end
        end,
    })

    -- Draw on this status bar from now on, or on our own again (nil).
    function F.Attach(bar)
        if host == bar then return end
        host = bar
        if not own then return end
        Restyle()
        local running = draw:GetScript("OnUpdate")
        Stop()
        if running then Start() end
    end
    F.Restyle = Restyle
    return F
end

if TOKEN ~= "DRUID" and TOKEN ~= "WARRIOR" and TOKEN ~= "ROGUE" then Class.fiveSeconds = Class.FiveSeconds("shared") end
