-- A stand-in for the WoW Forever client, just enough to load the addon outside
-- the game: frames that remember their size, points, scripts and events, and the
-- API calls the modules make at login and while their pages are drawn. Anything
-- not listed is nil, as a missing API would be. Loaded by run.py.

T = { printed = {}, errors = {}, timers = {}, now = 1000, combat = false }

local real = { print = print }
function print(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    T.printed[#T.printed + 1] = table.concat(t, " ")
end
function T.say(...) real.print(...) end

SECRET = setmetatable({}, { __tostring = function() error("a secret value was used as text") end })
function issecretvalue(v) return v == SECRET end

---------------------------------------------------------------------------
-- Lua extras the client adds
---------------------------------------------------------------------------
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
table.wipe = wipe
tinsert, tremove = table.insert, table.remove
function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
string.trim = strtrim
function strsplit(sep, s, n)
    local out, from = {}, 1
    while not n or #out < n - 1 do
        local i = s:find(sep, from, true)
        if not i then break end
        out[#out + 1] = s:sub(from, i - 1)
        from = i + #sep
    end
    out[#out + 1] = s:sub(from)
    return unpack(out)
end
strlower, strupper, strfind, strmatch, strsub, format = string.lower, string.upper, string.find, string.match, string.sub, string.format
gsub, gmatch, strlen, strbyte, strchar = string.gsub, string.gmatch, string.len, string.byte, string.char
floor, ceil, max, min, abs, sqrt, mod = math.floor, math.ceil, math.max, math.min, math.abs, math.sqrt, math.fmod
sin, cos, random, sort = math.sin, math.cos, math.random, table.sort
date, time = os.date, os.time
bit = bit or { band = function(a, b)
    local r, p = 0, 1
    while a > 0 and b > 0 do
        if a % 2 == 1 and b % 2 == 1 then r = r + p end
        a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2
    end
    return r
end, bxor = function(a, b)
    local r, p = 0, 1
    while a > 0 or b > 0 do
        if a % 2 ~= b % 2 then r = r + p end
        a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2
    end
    return r
end }
function CopyTable(t, shallow) local c = {}; for k, v in pairs(t) do c[k] = type(v) == "table" and not shallow and CopyTable(v) or v end return c end
function hooksecurefunc(t, name, fn)
    if type(t) == "string" then t, name, fn = _G, t, name end
    local old = assert(t[name], "hooksecurefunc: no function " .. tostring(name))
    t[name] = function(...)
        local r = { old(...) }
        fn(...)
        return unpack(r)
    end
end
function geterrorhandler() return function(e) T.errors[#T.errors + 1] = tostring(e) end end
function securecallfunction(fn, ...) return fn(...) end
debugstack = function() return "" end

---------------------------------------------------------------------------
-- Time
---------------------------------------------------------------------------
function GetTime() return T.now end
function GetServerTime() return os.time() end
C_Timer = {}
function C_Timer.NewTimer(sec, fn)
    local t = { at = T.now + sec, fn = fn }
    function t:Cancel() self.dead = true end
    function t:IsCancelled() return self.dead end
    T.timers[#T.timers + 1] = t
    return t
end
function C_Timer.After(sec, fn) C_Timer.NewTimer(sec, fn) end
function C_Timer.NewTicker(sec, fn, n)
    local t = C_Timer.NewTimer(sec, fn)
    t.every, t.left = sec, n
    return t
end

---------------------------------------------------------------------------
-- Frames
---------------------------------------------------------------------------
local frames = {}
T.frames = frames
local F = {}
T.F = F        -- for tools/preview.py, which measures and draws for real
-- Methods we don't model do nothing; plain fields read as nil.
local META = { __index = function(_, k)
    if F[k] then return F[k] end
    if type(k) == "string" and k:match("^%u%l") and not k:match("^OnUp") then return function() end end
end }
local function New(kind, parent)
    return setmetatable({ _kind = kind, _parent = parent, _w = 0, _h = 0, _shown = true, _points = {}, _scripts = {},
        _events = {}, _scale = 1, _alpha = 1, _level = 1, _attr = {} }, META)
end
function F:GetObjectType() return self._kind end
function F:IsObjectType(k) return self._kind == k end
function F:GetParent() return self._parent end
function F:SetParent(p) self._parent = p end
function F:GetName() return self._name end
function F:SetID(id) self._id = id end
function F:GetID() return self._id or 0 end
function F:SetSize(w, h) self:SetWidth(w); self:SetHeight(h or w) end
local function Sized(self)
    local fn = self._scripts.OnSizeChanged
    if fn then fn(self, self._w, self._h) end
end
function F:SetWidth(w) assert(type(w) == "number", "SetWidth needs a number"); if w ~= self._w then self._w = w; Sized(self) end end
function F:SetHeight(h) assert(type(h) == "number", "SetHeight needs a number"); if h ~= self._h then self._h = h; Sized(self) end end
-- A frame sized by its anchors gets its parent's size: close enough for layouts.
function F:GetWidth() return (self._w > 0 or not self._parent) and self._w or self._parent:GetWidth() end
function F:GetHeight() return (self._h > 0 or not self._parent) and self._h or self._parent:GetHeight() end
function F:GetSize() return self:GetWidth(), self:GetHeight() end
function F:SetPoint(p, a, b, c, d)
    assert(type(p) == "string", "SetPoint needs a point name")
    if type(a) == "number" or a == nil then a, b, c, d = nil, nil, a, b
    elseif type(b) == "number" then b, c, d = nil, b, c end
    for i, pt in ipairs(self._points) do if pt[1] == p then table.remove(self._points, i) break end end
    self._points[#self._points + 1] = { p, a or self._parent, b or p, c or 0, d or 0 }
end
function F:ClearAllPoints() self._points = {} end
function F:SetAllPoints() end
function F:GetNumPoints() return #self._points end
function F:GetPoint(i) local p = self._points[i or 1]; if p then return unpack(p) end end
-- Position on the screen, for frames anchored by one point to the screen.
local H = { LEFT = 0, RIGHT = 1 }
local V = { BOTTOM = 0, TOP = 1 }
local function Frac(p)
    local x, y = 0.5, 0.5
    for k, v in pairs(H) do if p:find(k) then x = v end end
    for k, v in pairs(V) do if p:find(k) then y = v end end
    return x, y
end
function F:GetRect()
    local p = self._points[1]
    if self == UIParent then return 0, 0, self._w, self._h end
    local w, h = self:GetWidth(), self:GetHeight()
    if not p then return end
    local rel = p[2] or UIParent
    local rx, ry, rw, rh = rel:GetRect()
    if not rx then return end
    local s = self:GetEffectiveScale() / rel:GetEffectiveScale()
    local fx, fy = Frac(p[3])
    local ox, oy = Frac(p[1])
    return (rx + rw * fx) / s + p[4] - w * ox, (ry + rh * fy) / s + p[5] - h * oy, w, h
end
function F:GetLeft() return (self:GetRect()) end
function F:GetBottom() return (select(2, self:GetRect())) end
function F:GetRight() local x, _, w = self:GetRect(); return x and x + w end
function F:GetTop() local x, y, _, h = self:GetRect(); return x and y + h end
function F:GetCenter() local x, y, w, h = self:GetRect(); if x then return x + w / 2, y + h / 2 end end
function F:SetScale(s) assert(s > 0, "SetScale needs more than 0"); self._scale = s end
function F:GetScale() return self._scale end
function F:GetEffectiveScale() return self._scale * (self._parent and self._parent:GetEffectiveScale() or 1) end
function F:Show() if not self._shown then self._shown = true; local fn = self._scripts.OnShow; if fn then fn(self) end end end
function F:Hide() if self._shown then self._shown = false; local fn = self._scripts.OnHide; if fn then fn(self) end end end
function F:SetShown(v) if v then self:Show() else self:Hide() end end
function F:IsShown() return self._shown end
function F:IsVisible() return self._shown and (not self._parent or self._parent:IsVisible()) end
function F:SetAlpha(a) self._alpha = a end
function F:GetAlpha() return self._alpha end
function F:SetFrameLevel(l) self._level = l end
function F:GetFrameLevel() return self._level end
function F:GetFrameStrata() return "MEDIUM" end
function F:SetScript(k, fn) self._scripts[k] = fn end
function F:GetScript(k) return self._scripts[k] end
function F:HasScript() return true end
function F:HookScript(k, fn)
    local old = self._scripts[k]
    self._scripts[k] = old and function(...) old(...); fn(...) end or fn
end
function F:RegisterEvent(e) self._events[e] = true; return true end
function F:RegisterUnitEvent(e) self._events[e] = true; return true end
function F:UnregisterEvent(e) self._events[e] = nil end
function F:UnregisterAllEvents() self._events = {} end
function F:IsEventRegistered(e) return self._events[e] end
-- Refused in combat on every frame, protected or not.
function F:SetPropagateMouseMotion(v) assert(not T.combat, "SetPropagateMouseMotion in combat"); self._through = v end
function F:SetPropagateMouseClicks() assert(not T.combat, "SetPropagateMouseClicks in combat") end
function F:SetPassThroughButtons() assert(not T.combat, "SetPassThroughButtons in combat") end
function F:SetAttribute(k, v) assert(not T.combat, "SetAttribute in combat"); self._attr[k] = v end
function F:GetAttribute(k) return self._attr[k] end
function F:IsMouseOver() return false end
function F:EnableMouse(on) self._mouse = on and true or false end
function F:IsEnabled() return true end
function F:HasFocus() return false end
function F:Click(b) local fn = self._scripts.OnClick; if fn then fn(self, b or "LeftButton") end end
-- Text
function F:SetText(t) assert(t ~= SECRET or true); self._text = t ~= nil and (t == SECRET and t or tostring(t)) or nil
    if self._kind == "EditBox" and self._scripts.OnTextChanged then self._scripts.OnTextChanged(self, false) end end
function F:SetFormattedText(f, ...)
    for i = 1, select("#", ...) do if select(i, ...) == SECRET then return self:SetText(SECRET) end end    -- the game takes hidden values here
    self:SetText(f:format(...))
end
function F:GetText() return self._text or (self._kind == "EditBox" and "" or nil) end
function F:GetStringWidth() return #(self._text == SECRET and "" or self._text or "") * 6 end
function F:GetStringHeight() return 12 * math.max(1, math.ceil(self:GetStringWidth() / math.max(60, self:GetWidth()))) end
function F:GetUnboundedStringWidth() return self:GetStringWidth() end
function F:SetFont(p, s, f) assert(type(s) == "number", "SetFont needs a size"); self._font = { p, s, f }; return true end
function F:GetFont() if self._font then return unpack(self._font) end return "Fonts\\X.TTF", 12, "" end
function F:IsTruncated() return false end
function F:GetNumber() return tonumber(self._text) or 0 end
-- Values
function F:SetMinMaxValues(a, b) self._min, self._max = a, b end
function F:GetMinMaxValues() return self._min or 0, self._max or 1 end
function F:SetValue(v) self._value = v; local fn = self._scripts.OnValueChanged; if fn then fn(self, v) end end
function F:GetValue() return self._value or 0 end
function F:Drag(v) self._value = v; local fn = self._scripts.OnValueChanged; if fn then fn(self, v, true) end end      -- by the mouse
function F:SetVerticalScroll(v) self._scroll = v end
function F:GetVerticalScroll() return self._scroll or 0 end
function F:SetScrollChild(c) self._child = c end
function F:GetScrollChild() return self._child end
function F:GetVerticalScrollRange() return self._child and math.max(0, self._child:GetHeight() - self:GetHeight()) or 0 end
function F:SetTexture(t) self._tex = t; return true end
function F:GetTexture() return self._tex end
-- Children
function F:CreateFontString() return New("FontString", self) end
function F:CreateTexture() return New("Texture", self) end
function F:CreateMaskTexture() return New("MaskTexture", self) end
function F:CreateLine() return New("Line", self) end
function F:CreateAnimationGroup() local g = New("AnimationGroup", self); g._playing = false; return g end
function F:CreateAnimation() return New("Animation", self) end
function F:Play() self._playing = true end
function F:Stop() self._playing = false end
function F:IsPlaying() return self._playing end
function F:GetChildren() end
function F:GetRegions() end
function F:GetNumChildren() return 0 end

function CreateFrame(kind, name, parent)
    local f = New(kind, parent)
    f._name = name
    if name then _G[name] = f end
    frames[#frames + 1] = f
    return f
end
UIParent = CreateFrame("Frame", "UIParent")
UIParent:SetSize(1920, 1080)
WorldFrame = CreateFrame("Frame", "WorldFrame")
WorldFrame:SetSize(1920, 1080)
Minimap = CreateFrame("Frame", "Minimap", UIParent)
Minimap:SetSize(140, 140)
Minimap:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -20)
GameTooltip = CreateFrame("GameTooltip", "GameTooltip", UIParent)
ItemRefTooltip = CreateFrame("GameTooltip", "ItemRefTooltip", UIParent)
GameTooltip_Hide = function() GameTooltip:Hide() end
UISpecialFrames, SlashCmdList, StaticPopupDialogs = {}, {}, {}
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
T.popups = {}
function StaticPopup_Show(which, a, b, data)
    T.popups[#T.popups + 1] = { which = which, data = data }
    return CreateFrame("Frame")
end
StaticPopup_Hide = function() end
function PlaySound(id) T.sound = id end
UIFrameFadeOut = function(f) f:SetAlpha(0) end
UIFrameFadeIn = function(f) f:SetAlpha(1) end
function RegisterStateDriver() end
function UnregisterStateDriver() end
function RegisterAttributeDriver() end
function SetOverrideBindingClick() end
function SetOverrideBinding() end
function ClearOverrideBindings() end
function GetBindingKey() end
function GetBindingText(k) return k end
function GetCursorPosition() return T.x or 0, T.y or 0 end
function IsShiftKeyDown() return T.shift end
function IsControlKeyDown() return T.ctrl end
function IsAltKeyDown() return T.alt end
function IsMouseButtonDown() return false end
function IsMouselooking() return false end
function MouselookStart() end
function MouselookStop() end
function ReloadUI() T.reloaded = (T.reloaded or 0) + 1 end

---------------------------------------------------------------------------
-- The player and the world
---------------------------------------------------------------------------
UNKNOWNOBJECT = "Unknown"
T.class = T_CLASS or "SHAMAN"
function InCombatLockdown() return T.combat end
function GetRealmName() return "" end
function GetNormalizedRealmName() return nil end
function UnitGUID(u) return u == "player" and "Player-70-0000ABCD" or nil end
function UnitName(u) if u == "player" then return "Tester" end end
function UnitFullName() return "Tester", "" end
function UnitClass(u) if u == "player" then return T.class:sub(1, 1) .. T.class:sub(2):lower(), T.class, 7 end end
function UnitRace() return "Orc", "Orc", 2 end
function UnitLevel() return 60 end
function UnitFactionGroup() return "Horde", "Horde" end
function UnitExists() return false end
function UnitCastingInfo() end
-- Action bars, the cursor and macros: T.actions[slot] = { kind, id, sub }; T.macros.account / .char = { { name, icon, body } }.
-- The game keeps macros sorted by name, so numbers change; character macros start at 121.
T.actions, T.macros, T.cursor = {}, { account = {}, char = {} }, nil
function GetActionInfo(slot) local a = T.actions[slot]; if a then return a[1], a[2], a[3] end end
function GetCursorInfo() if T.cursor then return unpack(T.cursor) end end
function ClearCursor() T.cursor = nil end
local function Free(what) assert(not T.combat, what .. " in combat") end
function PickupAction(slot) Free("PickupAction"); T.cursor, T.actions[slot] = T.actions[slot], T.cursor end
function PlaceAction(slot)
    Free("PlaceAction")
    local c = T.cursor
    if not c then return end
    T.cursor = T.actions[slot]
    T.actions[slot] = c[1] == "spell" and c[4] and { "spell", c[4], "spell" } or c
end
function PickupMacro(i) Free("PickupMacro"); T.cursor = { "macro", type(i) == "number" and i or GetMacroIndexByName(i) } end
function PickupItem(id) Free("PickupItem"); T.cursor = { "item", id } end
local function Macros(i) if i > 120 then return T.macros.char, i - 120 end return T.macros.account, i end
local function Sort(list) table.sort(list, function(a, b) return a[1] < b[1] end) end
function GetNumMacros() return #T.macros.account, #T.macros.char end
function GetMacroInfo(i)
    if type(i) == "string" then i = GetMacroIndexByName(i) end
    local list, n = Macros(i)
    if list[n] then return unpack(list[n]) end
end
function GetMacroIndexByName(name)
    for n, m in ipairs(T.macros.char) do if m[1] == name then return n + 120 end end
    for n, m in ipairs(T.macros.account) do if m[1] == name then return n end end
    return 0
end
local function Moved(change)       -- bars follow a macro to its new number
    local at = {}
    for slot, a in pairs(T.actions) do if a[1] == "macro" then local l, n = Macros(a[2]); at[slot] = l[n] end end
    local out = change()
    for slot, m in pairs(at) do
        T.actions[slot] = nil
        for from, l in pairs({ [0] = T.macros.account, [120] = T.macros.char }) do
            for n, x in ipairs(l) do if x == m then T.actions[slot] = { "macro", from + n } end end
        end
    end
    return out
end
function CreateMacro(name, icon, body, char)
    Free("CreateMacro")
    assert(#name <= 16 and #body <= 255, "macro too long")
    return Moved(function()
        local list = char and T.macros.char or T.macros.account
        list[#list + 1] = { name, icon, body }
        Sort(list)
        return GetMacroIndexByName(name)
    end)
end
function EditMacro(i, name, icon, body)
    Free("EditMacro")
    return Moved(function()
        local list, n = Macros(i)
        local m = assert(list[n], "no such macro")
        m[1], m[2], m[3] = name or m[1], icon or m[2], body or m[3]
        Sort(list)
        return GetMacroIndexByName(m[1])
    end)
end
function DeleteMacro(i) Free("DeleteMacro"); Moved(function() local list, n = Macros(i); table.remove(list, n) end) end
function UnitChannelInfo() end
function UnitPowerType() return 0, "MANA" end
UnitIsPlayer, UnitIsDead, UnitIsDeadOrGhost, UnitInParty, UnitInRaid, UnitIsAFK, UnitOnTaxi, UnitAffectingCombat, UnitIsUnit =
    UnitExists, UnitExists, UnitExists, UnitExists, UnitExists, UnitExists, UnitExists, UnitExists, UnitExists
function UnitHealth() return 100 end
UnitHealthMax, UnitPower, UnitPowerMax = UnitHealth, UnitHealth, UnitHealth
function UnitCreatureType() end
function UnitCreatureFamily() end
function UnitClassification() return "normal" end
function UnitPlayerControlled() return false end
function UnitCanAttack() return true end
function UnitPosition() end
function UnitGroupRolesAssigned() return "NONE" end
function GetPlayerFacing() end
function GetUnitSpeed() return 0, 7, 7, 4.7 end
function IsMounted() return false end
function IsFlying() return false end
function IsSwimming() return false end
function IsInInstance() return false, "none" end
function IsInGroup() return false end
function IsInRaid() return false end
function IsInGuild() return false end
function IsResting() return false end
function IsFalling() return false end
function GetNumGroupMembers() return 0 end
function GetInstanceInfo() return "Durotar", "none", 0, "", 0, 0, false, 1 end
function GetZoneText() return "Durotar" end
function GetRealZoneText() return "Durotar" end
function GetSubZoneText() return "Razor Hill" end
function GetMinimapZoneText() return "Razor Hill" end
function GetMoney() return 123456 end
function GetCoinTextureString(c) return c .. "c" end
function GetInventoryItemID() end
function GetInventoryItemLink() end
function GetInventoryItemTexture() end
function GetInventoryItemQuality() end
function GetInventoryItemCooldown() return 0, 0, 1 end
function GetInventoryItemDurability() end
function GetInventorySlotInfo() return 1, "" end
function IsInventoryItemLocked() return false end
function GetItemCount() return 0 end
function GetWeaponEnchantInfo() return false end
function GetTotemInfo() return false, "", 0, 0 end
function GetSkillLineInfo() end
function GetNumSkillLines() return 0 end
function GetProfessions() end
function GetProfessionInfo() end
function GetNumTalentTabs() return 3 end
function GetTalentTabInfo() return "Tab", nil, 0 end
function GetActiveTalentGroup() return 1 end
function GetNumTalents() return 0 end
function GetBattlefieldStatus() return "none" end
function GetMaxBattlefieldID() return 3 end
function GetNumBattlefieldScores() return 0 end
function RequestTimePlayed() end
function GetLocale() return "enUS" end
function GetBuildInfo() return "1.60.1", "71619", "Dec 17 2026", 16001 end
function GetCVar() return "0" end
function GetCVarBool() return false end
function SetCVar() end
function GetNumLootItems() return 0 end
function GetGameTime() return 12, 0 end
function CursorHasItem() return false end
function UseContainerItem() end
function ChatFrame_AddMessageEventFilter() end
function ChatFrame_RemoveMessageEventFilter() end
function GetNumBuybackItems() return 0 end
function GetFramerate() return 60 end
function IsSpellKnown() return false end
function IsPlayerSpell() return false end
function GetSpellInfo(id) return "Spell " .. tostring(id) end
function GetNumBindings() return 0 end
RAID_CLASS_COLORS = setmetatable({
    WARRIOR = { r = 0.776, g = 0.608, b = 0.427, colorStr = "ffc69b6d" }, PALADIN = { r = 0.957, g = 0.549, b = 0.729, colorStr = "fff48cba" },
    HUNTER = { r = 0.667, g = 0.827, b = 0.447, colorStr = "ffaad372" }, ROGUE = { r = 1, g = 0.957, b = 0.408, colorStr = "fffff468" },
    PRIEST = { r = 1, g = 1, b = 1, colorStr = "ffffffff" }, SHAMAN = { r = 0, g = 0.439, b = 0.867, colorStr = "ff0070dd" },
    MAGE = { r = 0.247, g = 0.780, b = 0.922, colorStr = "ff3fc7eb" }, WARLOCK = { r = 0.529, g = 0.533, b = 0.933, colorStr = "ff8788ee" },
    DRUID = { r = 1, g = 0.486, b = 0.039, colorStr = "ffff7c0a" } }, { __index = function() return { r = 1, g = 1, b = 1, colorStr = "ffffffff" } end })
NUM_BAG_SLOTS, NUM_CHAT_WINDOWS, NUM_TOTAL_EQUIPPED_BAG_SLOTS = 4, 1, 5
DEFAULT_CHAT_FRAME = CreateFrame("Frame", "ChatFrame1", UIParent)
SOUNDKIT = setmetatable({}, { __index = function() return 1 end })
Enum = setmetatable({}, { __index = function(t, k)
    local e = setmetatable({}, { __index = function(e2, k2) if k2 == nil then return end rawset(e2, k2, 1); return 1 end })
    rawset(t, k, e)
    return e
end })
rawset(Enum, "AddOnRestrictionType", { Combat = 0, Encounter = 1, Map = 4, Chat = 5 })
rawset(Enum, "AddOnRestrictionState", { Inactive = 0, Activating = 1, Active = 2 })
rawset(Enum, "TrainerType", { General = 0, TalentsObsolete = 1, Tradeskills = 2, Pet = 3 })
C_RestrictedActions = { GetAddOnRestrictionState = function(t) return (T.restricted == t) and 2 or 0 end }
C_AddOns = { IsAddOnLoaded = function(n) return T.addons and T.addons[n] or false end, GetAddOnMetadata = function() return "1.0.0" end }
C_Item = {
    GetItemInfo = function(id) return "Item " .. id, "|Hitem:" .. id .. "|h[Item]|h", 1, 1, 1, "", "", 1, "", 134400, 25 end,
    GetItemNameByID = function(id) return "Item " .. id end,
    GetItemInfoInstant = function(id) return id, "", "", "", 134400, 0, 0 end,
    GetItemIconByID = function() return 134400 end,
    GetItemCount = function() return 0 end,
    GetItemQualityColor = function() return 1, 1, 1, "ffffffff" end,
    RequestLoadItemDataByID = function() end,
    GetItemCooldown = function() return 0, 0, 1 end,
    DoesItemExistByID = function() return true end,
}
C_Container = {
    GetContainerNumSlots = function() return 0 end, GetContainerItemInfo = function() end, GetContainerItemID = function() end,
    GetContainerItemLink = function() end, GetContainerNumFreeSlots = function() return 0, 0 end, GetContainerItemCooldown = function() return 0, 0, 1 end,
}
-- The map: T.map (where the player is), T.pos = { x, y } on it, T.rects[map] = { continent, north, west,
-- height, width } in yards (top left corner). T.OpenMap(map) and T.ShutMap() open and close the world map.
function CreateVector2D(x, y) return { x = x, y = y, GetXY = function(v) return v.x, v.y end } end
UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { uiMapID = map, position = CreateVector2D(x, y) } end }
T.rects = { [1411] = { 1, 1800, -1962.5, 3525, 5287.5 }, [1413] = { 1, 1612.5, 2622.9, 6756.25, 10133.3 }, [1429] = { 0, -7939.6, 1535.4, 2314.6, 3470.8 } }
T.mapNames = { [1411] = "Durotar", [1413] = "The Barrens", [1429] = "Elwynn Forest", [1414] = "Kalimdor", [1415] = "Eastern Kingdoms" }
C_Map = {
    GetBestMapForUnit = function() return T.map end,
    GetMapInfo = function(id) return T.mapNames[id] and { mapID = id, name = T.mapNames[id], mapType = id > 1413 and id < 1416 and 2 or 3, parentMapID = id == 1429 and 1415 or 1414 } or nil end,
    GetMapChildrenInfo = function() return {} end,
    GetPlayerMapPosition = function(map) return map == T.map and T.pos and CreateVector2D(T.pos[1], T.pos[2]) or nil end,
    GetWorldPosFromMapPos = function(map, v)
        local r = T.rects[map]
        if r then return r[1], CreateVector2D(r[2] - v.y * r[4], r[3] - v.x * r[5]) end
    end,
    CanSetUserWaypointOnMap = function(map) return T.rects[map] ~= nil end,
    SetUserWaypoint = function(p) T.userWaypoint = p; T.fire("USER_WAYPOINT_UPDATED") end,
    ClearUserWaypoint = function() T.userWaypoint, T.superTracked = nil, nil; T.fire("USER_WAYPOINT_UPDATED") end,
    HasUserWaypoint = function() return T.userWaypoint ~= nil end, GetUserWaypoint = function() return T.userWaypoint end,
}
-- Zone maps' art: T.art[map] = its art ID. T.explored[map] = what GetExploredMapTextures gives.
T.art, T.explored = {}, {}
C_Map.GetMapArtID = function(map) return T.art[map] end
C_Map.GetMapArtLayers = function() return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end
C_MapExplorationInfo = { GetExploredMapTextures = function(map) return T.explored[map] end }
-- What the game tracks: T.superTracked is its pin on the map, T.trackedQuest a quest; one at a time.
C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) T.superTracked = on; if on then T.trackedQuest = nil end; T.fire("SUPER_TRACKING_CHANGED") end,
    IsSuperTrackingUserWaypoint = function() return T.superTracked or false end,
    SetSuperTrackedQuestID = function(id) T.trackedQuest = id > 0 and id or nil; T.superTracked = nil; T.fire("SUPER_TRACKING_CHANGED") end,
    GetSuperTrackedQuestID = function() return T.trackedQuest end,
    IsSuperTrackingAnything = function() return (T.superTracked or T.trackedQuest) and true or false end }
C_Minimap = { GetViewRadius = function() return T.viewRadius or 200 end }
WorldMapFrame = CreateFrame("Frame", "WorldMapFrame", UIParent)
WorldMapFrame:Hide()
WorldMapFrame:SetSize(702, 534)
WorldMapFrame.BorderFrame = CreateFrame("Frame", nil, WorldMapFrame)
WorldMapFrame.BorderFrame.TitleContainer = CreateFrame("Frame", nil, WorldMapFrame.BorderFrame)
WorldMapFrame.ScrollContainer = CreateFrame("Frame", nil, WorldMapFrame)
WorldMapFrame.ScrollContainer.Child = CreateFrame("Frame", nil, WorldMapFrame.ScrollContainer)
WorldMapFrame.ScrollContainer.Child:SetSize(1002, 668)
function WorldMapFrame:GetCanvas() return self.ScrollContainer.Child end
function WorldMapFrame:GetCanvasContainer() return self.ScrollContainer end
WorldMapFrame.levels = { PIN_FRAME_LEVEL_MAP_EXPLORATION = 2002, PIN_FRAME_LEVEL_DIG_SITE = 2012, PIN_FRAME_LEVEL_AREA_POI = 2022, PIN_FRAME_LEVEL_MAP_LINK = 2025, PIN_FRAME_LEVEL_WAYPOINT_LOCATION = 2900,
    GetFrameLevelStart = function(l, k) return l[k] or 2000 end }
function WorldMapFrame:GetPinFrameLevelsManager() return self.levels end
function WorldMapFrame:GetCanvasScale() return T.zoom or 1 end
function WorldMapFrame:GetMapID() return T.shownMap end
function WorldMapFrame:SetMapID(map) T.shownMap = map; self:OnMapChanged() end
function WorldMapFrame:OnMapChanged() end
function WorldMapFrame:OnCanvasSizeChanged() end
function WorldMapFrame:OnCanvasScaleChanged() end
function T.OpenMap(map) T.shownMap = map or T.map; WorldMapFrame:Show(); WorldMapFrame:OnMapChanged() end
function T.ShutMap() WorldMapFrame:Hide() end
C_Spell = { GetSpellName = function(id) return "Spell " .. id end, GetSpellInfo = function(id) return { name = "Spell " .. id, iconID = 134400, spellID = id } end,
    GetSpellTexture = function() return 134400 end }
C_UnitAuras = { GetPlayerAuraBySpellID = function() end, GetAuraDataBySpellName = function() end, GetAuraDataByIndex = function() end }
C_QuestLog = { GetNumQuestLogEntries = function() return 0, 0 end, GetInfo = function() end, GetQuestTagInfo = function() end,
    IsQuestFlaggedCompleted = function() return false end, GetTitleForQuestID = function() end }
C_EquipmentSet = { GetEquipmentSetIDs = function() return {} end, GetEquipmentSetInfo = function() end }
C_LFGList = { GetAvailableCategories = function() return {} end, GetAvailableActivities = function() return {} end,
    GetSearchResults = function() return 0, {} end }
C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end,
    InChatMessagingLockdown = function() return T.locked or false end,
    SendAddonMessage = function(p, m, c, to) T.sent = T.sent or {}; T.sent[#T.sent + 1] = { p, m, c, to }; return 0 end }
C_UIWidgetManager = { GetTopCenterWidgetSetID = function() return 1 end, GetAllWidgetsBySetID = function() return {} end }
C_AreaPoiInfo = { GetAreaPOIForMap = function() return {} end }
C_CurrencyInfo = { GetCurrencyInfo = function() end }
C_TooltipInfo = { GetItemByID = function() end }
TooltipDataProcessor = { AddTooltipPostCall = function() end }
C_VignetteInfo = { GetVignettes = function() return {} end }
C_NamePlate = { GetNamePlates = function() return {} end }

-- The auction house. T.ah.goods[itemID] = { { price, quantity, mine, others, owners }, ... } for what stacks, T.ah.gear[itemID] =
-- { { price, suffix, quantity, mine, level, bid }, ... } for the rest (price nil: only a bid). Answers come T.ah.delay
-- seconds after a question; T.ah.asked lists the questions ({ name, itemID or keys or query }), T.ah.did what was posted,
-- bought or cancelled. T.ah.silent[itemID]: never answers; .unknown[itemID]: the client doesn't know the item yet
-- (T.LearnItem(id) tells it); .busy: the game takes no questions; .page: results per page. T.ah.owned = own auctions
-- (OwnedAuctionInfo); T.ah.replica = { { itemID, count, buyout, link }, ... } what a full scan gives. T.OpenAH(), T.ShutAH().
-- T.ah.leveled[id] = level: no gear, but listed under a level (rows in T.ah.gear); other keys get no answer,
-- or with T.ah.lenient an answer under the right one.
function T.NewAH()
    T.ah = { goods = {}, gear = {}, silent = {}, unknown = {}, leveled = {}, asked = {}, did = {}, owned = {}, bids = {}, replica = {}, page = 50, delay = 0.1, shown = {}, nextID = 9000, browse = {} }
    return T.ah
end
T.NewAH()
rawset(Enum, "AuctionHouseSortOrder", { Price = 0, Name = 1, Level = 2, Bid = 3, Buyout = 4, TimeRemaining = 5 })
rawset(Enum, "ItemCommodityStatus", { Unknown = 0, Item = 1, Commodity = 2 })
rawset(Enum, "AuctionStatus", { Active = 0, Sold = 1 })
local function AHSoon(fn) C_Timer.After(T.ah.delay, function() if T.ah.open then fn() end end) end
local function AHAsk(name, what) T.ah.asked[#T.ah.asked + 1] = { name, what } end
local function AHDo(...) T.ah.did[#T.ah.did + 1] = { ... } end
local function AHKey(id, level, suffix, pet) return { itemID = id, itemLevel = level or 0, itemSuffix = suffix or 0, battlePetSpeciesID = pet or 0 } end
local function AHSame(k) return k.itemID .. ":" .. (k.itemLevel or 0) .. ":" .. (k.itemSuffix or 0) end
-- Rows of an item key; a key without level and suffix finds every kind, as the sell search does.
local function AHGear(k)
    local out = {}
    for i, r in ipairs(T.ah.gear[k.itemID] or {}) do
        if ((k.itemSuffix or 0) == 0 and (k.itemLevel or 0) == 0) or (r[2] or 0) == (k.itemSuffix or 0) then r.id = r.id or k.itemID * 100 + i; out[#out + 1] = r end
    end
    table.sort(out, function(a, b) return (a[1] or math.huge) < (b[1] or math.huge) end)
    return out
end
local function AHGoods(id)
    local out = {}
    for i, r in ipairs(T.ah.goods[id] or {}) do r.id = r.id or id * 100 + i; out[i] = r end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end
local function AHSearch(name, sell)
    return function(k)
        AHAsk(name, k.itemID)
        if T.ah.silent[k.itemID] then return end
        local level = T.ah.leveled[k.itemID]
        if level and level ~= k.itemLevel then
            if not T.ah.lenient then return end
            k = AHKey(k.itemID, level)
        end
        AHSoon(function()
            if T.ah.goods[k.itemID] or not T.ah.gear[k.itemID] and not T.ah.gearIDs then
                T.ah.shown[k.itemID] = T.ah.page
                T.fire("COMMODITY_SEARCH_RESULTS_UPDATED", k.itemID)
            else
                T.ah.shown[AHSame(k)] = T.ah.page
                T.fire("ITEM_SEARCH_RESULTS_UPDATED", AHKey(k.itemID, k.itemLevel, k.itemSuffix))
            end
        end)
    end
end
local function AHOwners(r) return r.owners or r[3] and (r[4] and { "player", "Other" } or { "player" }) or { "Other" } end
-- What a browse question finds, as BrowseResultInfo.
local function AHBuckets(keys)
    local out, want = {}, nil
    if keys then want = {}; for _, k in ipairs(keys) do want[k.itemID .. ":" .. (k.itemSuffix or 0)] = true end end
    for id in pairs(T.ah.goods) do
        local rows, n = AHGoods(id), 0
        for _, r in ipairs(rows) do n = n + r[2] end
        if #rows > 0 and (not want or want[id .. ":0"]) then out[#out + 1] = { itemKey = AHKey(id), totalQuantity = n, minPrice = rows[1][1], containsOwnerItem = false } end
    end
    for id, list in pairs(T.ah.gear) do
        local by = {}
        for _, r in ipairs(list) do
            local s = r[2] or 0
            local b = by[s]
            if not b and (not want or want[id .. ":" .. s]) then b = { itemKey = AHKey(id, T.ah.leveled[id] or r[5] or 20, s), totalQuantity = 0, containsOwnerItem = false }; by[s] = b; out[#out + 1] = b end
            if b then b.totalQuantity = b.totalQuantity + (r[3] or 1); if r[1] then b.minPrice = math.min(b.minPrice or r[1], r[1]) end end
        end
        for _, b in pairs(by) do b.minPrice = b.minPrice or 1 end
    end
    table.sort(out, function(a, b) if a.itemKey.itemID ~= b.itemKey.itemID then return a.itemKey.itemID < b.itemKey.itemID end return a.itemKey.itemSuffix < b.itemKey.itemSuffix end)
    return out
end
local function AHBrowse(keys)
    AHSoon(function() T.ah.browse, T.ah.browsed = AHBuckets(keys), T.ah.page; T.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED") end)
end
C_AuctionHouse = {
    SupportsCopperValues = function() return true end,
    IsThrottledMessageSystemReady = function() return not T.ah.busy end,
    MakeItemKey = AHKey,
    GetItemKeyInfo = function(k)
        if T.ah.unknown[k.itemID] then return nil end
        return { itemID = k.itemID, itemName = "Item " .. k.itemID, quality = 1, iconFileID = 134400, battlePetSpeciesID = 0, isPet = false,
            isCommodity = not T.ah.gear[k.itemID], isEquipment = T.ah.gear[k.itemID] ~= nil and not T.ah.leveled[k.itemID] }
    end,
    SendSearchQuery = AHSearch("SendSearchQuery"), SendSellSearchQuery = AHSearch("SendSellSearchQuery"),
    HasSearchResults = function(k) return (T.ah.shown[k.itemID] or T.ah.shown[AHSame(k)]) ~= nil end,
    GetNumCommoditySearchResults = function(id) return math.min(T.ah.shown[id] or 0, #AHGoods(id)) end,
    GetCommoditySearchResultsQuantity = function(id) local n = 0; for _, r in ipairs(AHGoods(id)) do n = n + r[2] end return n end,
    GetCommoditySearchResultInfo = function(id, i)
        local r = i <= (T.ah.shown[id] or 0) and AHGoods(id)[i]
        if r then
            return { itemID = id, quantity = r[2], unitPrice = r[1], auctionID = r.id, owners = AHOwners(r), totalNumberOfOwners = #AHOwners(r), timeLeftSeconds = r.left or 7200,
                numOwnerItems = r[3] and (r[4] and 1 or r[2]) or 0, containsOwnerItem = r[3] and true or false, containsAccountItem = false }
        end
    end,
    HasFullCommoditySearchResults = function(id) return (T.ah.shown[id] or 0) >= #AHGoods(id) end,
    RequestMoreCommoditySearchResults = function(id)
        AHAsk("RequestMoreCommoditySearchResults", id)
        if (T.ah.shown[id] or 0) >= #AHGoods(id) then return true end
        AHSoon(function() T.ah.shown[id] = (T.ah.shown[id] or 0) + T.ah.page; T.fire("COMMODITY_SEARCH_RESULTS_ADDED", id) end)
        return false
    end,
    GetNumItemSearchResults = function(k) return math.min(T.ah.shown[AHSame(k)] or 0, #AHGear(k)) end,
    GetItemSearchResultsQuantity = function(k) local n = 0; for _, r in ipairs(AHGear(k)) do n = n + (r[3] or 1) end return n end,
    GetItemSearchResultInfo = function(k, i)
        local r = i <= (T.ah.shown[AHSame(k)] or 0) and AHGear(k)[i]
        if r then
            return { itemKey = AHKey(k.itemID, T.ah.leveled[k.itemID] or r[5] or 20, r[2]), owners = AHOwners({ owners = r.owners, nil, nil, r[4] }), totalNumberOfOwners = 1, timeLeft = 2, timeLeftSeconds = r.left, auctionID = r.id,
                quantity = r[3] or 1, itemLink = r.link or ("|Hitem:%d::::::%s::60|h[Item %d]|h"):format(k.itemID, r[2] or "", k.itemID), containsOwnerItem = r[4] and true or false, containsAccountItem = false,
                containsSocketedItem = false, minBid = r[6], bidAmount = nil, buyoutAmount = r[1] }
        end
    end,
    HasFullItemSearchResults = function(k) return (T.ah.shown[AHSame(k)] or 0) >= #AHGear(k) end,
    RequestMoreItemSearchResults = function(k)
        AHAsk("RequestMoreItemSearchResults", k.itemID)
        local s = AHSame(k)
        if (T.ah.shown[s] or 0) >= #AHGear(k) then return true end
        AHSoon(function() T.ah.shown[s] = (T.ah.shown[s] or 0) + T.ah.page; T.fire("ITEM_SEARCH_RESULTS_ADDED", AHKey(k.itemID, k.itemLevel, k.itemSuffix)) end)
        return false
    end,
    RefreshCommoditySearchResults = function(id) AHSearch("RefreshCommoditySearchResults")(AHKey(id)) end,
    RefreshItemSearchResults = function(k) AHSearch("RefreshItemSearchResults")(k) end,
    SearchForItemKeys = function(keys) assert(#keys <= 100, "too many item keys"); AHAsk("SearchForItemKeys", keys); AHBrowse(keys) end,
    SendBrowseQuery = function(q) AHAsk("SendBrowseQuery", q); AHBrowse() end,
    SearchForFavorites = function() AHAsk("SearchForFavorites"); AHBrowse({}) end,
    HasFavorites = function() return false end,
    GetBrowseResults = function() local t = {}; for i = 1, math.min(T.ah.browsed or 0, #T.ah.browse) do t[i] = T.ah.browse[i] end return t end,
    HasFullBrowseResults = function() return (T.ah.browsed or 0) >= #T.ah.browse end,
    RequestMoreBrowseResults = function()
        AHAsk("RequestMoreBrowseResults")
        AHSoon(function()
            local new, from = {}, T.ah.browsed or 0
            T.ah.browsed = from + T.ah.page
            for i = from + 1, math.min(T.ah.browsed, #T.ah.browse) do new[#new + 1] = T.ah.browse[i] end
            T.fire("AUCTION_HOUSE_BROWSE_RESULTS_ADDED", new)
        end)
    end,
    ReplicateItems = function() AHAsk("ReplicateItems"); if not T.ah.noReplica then AHSoon(function() T.ah.replicated = true; T.fire("REPLICATE_ITEM_LIST_UPDATE") end) end end,
    GetNumReplicateItems = function() return T.ah.replicated and #T.ah.replica or 0 end,
    GetReplicateItemInfo = function(i)
        local r = T.ah.replicated and T.ah.replica[i + 1]
        if r then return "Item " .. r[1], 134400, r[2], 1, true, 1, "", 1, 0, r[3] or 0, 0, nil, nil, nil, nil, 0, r[1], true end
    end,
    GetReplicateItemLink = function(i) local r = T.ah.replicated and T.ah.replica[i + 1]; return r and (r[4] == nil and "|Hitem:" .. r[1] .. "|h[Item]|h" or r[4] or nil) end,
    GetReplicateItemTimeLeft = function() return 3 end,
    CalculateCommodityDeposit = function(id, duration, n) return T.ah.deposit and T.ah.deposit * n * duration or nil end,
    CalculateItemDeposit = function(_, duration, n) return T.ah.deposit and T.ah.deposit * n * duration or nil end,
    QueryOwnedAuctions = function() AHAsk("QueryOwnedAuctions"); AHSoon(function() T.fire("OWNED_AUCTIONS_UPDATED") end) end,
    GetOwnedAuctions = function() return T.ah.owned end, GetNumOwnedAuctions = function() return #T.ah.owned end,
    GetOwnedAuctionInfo = function(i) return T.ah.owned[i] end, HasFullOwnedAuctionResults = function() return true end,
    QueryBids = function() AHAsk("QueryBids"); AHSoon(function() T.fire("BIDS_UPDATED") end) end,
    GetBids = function() return T.ah.bids end, GetNumBids = function() return #T.ah.bids end, GetBidInfo = function(i) return T.ah.bids[i] end,
    IsSellItemValid = function() return true end, CanCancelAuction = function() return true end, GetCancelCost = function() return 0 end,
    GetItemCommodityStatus = function(loc) local id = C_Container.GetContainerItemID(loc.bagID, loc.slotIndex); return id and (T.ah.gear[id] and 1 or 2) or 0 end,
    GetItemKeyFromItem = function(loc) local id = C_Container.GetContainerItemID(loc.bagID, loc.slotIndex); return AHKey(id, T.ah.leveled[id]) end,
    GetAvailablePostCount = function(loc) local i = C_Container.GetContainerItemInfo(loc.bagID, loc.slotIndex); return i and i.stackCount or 0 end,
    CloseAuctionHouse = function() T.ShutAH() end, CancelSell = function() end, CancelCommoditiesPurchase = function() AHDo("CancelCommoditiesPurchase") end,
}
local function AHPosted() T.ah.nextID = T.ah.nextID + 1; local id = T.ah.nextID; AHSoon(function() T.fire("AUCTION_HOUSE_AUCTION_CREATED", id) end) end
-- T.ah.warn: a posting has to be confirmed first.
function C_AuctionHouse.PostCommodity(loc, duration, n, price) AHDo("PostCommodity", loc, duration, n, price); if T.ah.warn then return true end AHPosted(); return false end
function C_AuctionHouse.PostItem(loc, duration, n, bid, buyout) AHDo("PostItem", loc, duration, n, bid, buyout); if T.ah.warn then return true end AHPosted(); return false end
function C_AuctionHouse.ConfirmPostCommodity(...) AHDo("ConfirmPostCommodity", ...); AHPosted() end
function C_AuctionHouse.ConfirmPostItem(...) AHDo("ConfirmPostItem", ...); AHPosted() end
function C_AuctionHouse.CancelAuction(id)
    AHDo("CancelAuction", id)
    AHSoon(function()
        for i, o in ipairs(T.ah.owned) do if o.auctionID == id then table.remove(T.ah.owned, i) break end end
        T.fire("AUCTION_CANCELED", id)
    end)
end
function C_AuctionHouse.PlaceBid(id, amount) AHDo("PlaceBid", id, amount); AHSoon(function() T.fire("AUCTION_HOUSE_PURCHASE_COMPLETED", id) end) end
-- T.ah.quote: seconds the asked price holds. T.ah.fail: what's paid for or bid on doesn't go through.
function C_AuctionHouse.GetQuoteDurationRemaining() return T.ah.quote or 30 end
function C_AuctionHouse.GetAuctionInfoByID(id)
    for item, list in pairs(T.ah.gear) do for _, r in ipairs(list) do if r.id == id then return { itemKey = AHKey(item, r[5], r[2]), buyoutAmount = r[1] } end end end
end
local function AHQuote(id, n)      -- copper for n of them, nil when there aren't so many
    local sum = 0
    for _, r in ipairs(AHGoods(id)) do local take = math.min(n, r[2]); sum, n = sum + take * r[1], n - take end
    return n <= 0 and sum or nil
end
function C_AuctionHouse.StartCommoditiesPurchase(id, n)
    AHDo("StartCommoditiesPurchase", id, n)
    AHSoon(function()
        local sum = AHQuote(id, n)
        if sum then T.fire("COMMODITY_PRICE_UPDATED", math.ceil(sum / n), sum) else T.fire("COMMODITY_PRICE_UNAVAILABLE") end
    end)
end
function C_AuctionHouse.ConfirmCommoditiesPurchase(id, n)
    AHDo("ConfirmCommoditiesPurchase", id, n)
    AHSoon(function() T.fire("COMMODITY_PURCHASE_SUCCEEDED"); T.fire("COMMODITY_PURCHASED", id, n) end)
end
function T.LearnItem(id) T.ah.unknown[id] = nil; T.fire("ITEM_KEY_ITEM_INFO_RECEIVED", id) end
function T.OpenAH()
    if not AuctionHouseFrame then
        CreateFrame("Frame", "AuctionHouseFrame", UIParent):SetSize(800, 538)
        AuctionHouseFrame:SetPoint("CENTER")
    end
    T.ah.open = true
    AuctionHouseFrame:Show()
    T.fire("AUCTION_HOUSE_SHOW")
end
function T.ShutAH() T.ah.open = false; if AuctionHouseFrame then AuctionHouseFrame:Hide() end T.fire("AUCTION_HOUSE_CLOSED") end

---------------------------------------------------------------------------
-- Bags to move things in. T.Bags(items, bags) sets them up: items[id] = { name, quality, class, subclass, equip, stack, level,
-- bind type }, bags[bag] = { size = n, family = bits, [slot] = { id, count, bound =, new =, locked = } }. T.bags is that table;
-- T.Give(bag, slot, stack) changes a slot and says so. Two pickups move, swap or merge, after 0.1 s; T.moves counts them.
-- The game's bag frames and functions (T.GameBags()) only remember whether they're open.
---------------------------------------------------------------------------
function T.Give(bag, slot, stack) T.bags[bag][slot] = stack; T.fire("BAG_UPDATE", bag); T.fire("BAG_UPDATE_DELAYED") end
function T.Bags(items, bags)
    T.items, T.bags, T.moves = items, bags, 0
    local held
    local function At(b, s) return T.bags[b] and T.bags[b][s] or nil end
    local function Link(id) return "|cffffffff|Hitem:" .. id .. "|h[" .. items[id][1] .. "]|h|r" end
    local function ID(v) return type(v) == "number" and v or tonumber(tostring(v):match("item:(%d+)")) end
    local C = C_Container
    C.GetContainerNumSlots = function(b) return T.bags[b] and T.bags[b].size or 0 end
    C.GetContainerNumFreeSlots = function(b)
        local bag, n = T.bags[b], 0
        if not bag then return 0, 0 end
        for s = 1, bag.size do if not bag[s] then n = n + 1 end end
        return n, bag.family or 0
    end
    C.GetContainerItemInfo = function(b, s)
        local i = At(b, s)
        return i and { itemID = i[1], stackCount = i[2] or 1, quality = items[i[1]][2], isBound = i.bound or false, isLocked = i.locked or false,
            hasNoValue = false, hasLoot = false, hyperlink = Link(i[1]), iconFileID = 134400, isFiltered = i.filtered or false }
    end
    C.GetContainerItemID = function(b, s) local i = At(b, s); return i and i[1] end
    C.GetContainerItemLink = function(b, s) local i = At(b, s); return i and Link(i[1]) end
    C.ContainerIDToInventoryID = function(b) return 30 + b end
    C.PickupContainerItem = function(b, s)
        assert(not T.combat, "moved in combat")
        local i = At(b, s)
        if not held then
            if i and not i.locked then held = { b, s, i }; T.cursor = { "item", i[1], Link(i[1]) } end
            return
        end
        local fb, fs, fi = held[1], held[2], held[3]
        held, T.cursor = nil, nil
        if fb == b and fs == s then return end
        local family = T.bags[b].family or 0
        assert(family == 0 or bit.band(items[fi[1]].family or 0, family) ~= 0, "put in a bag that doesn't take it")
        family = T.bags[fb].family or 0
        assert(not i or family == 0 or bit.band(items[i[1]].family or 0, family) ~= 0, "swapped into a bag that doesn't take it")
        T.moves = T.moves + 1
        fi.locked = true
        if i then i.locked = true end
        T.fire("ITEM_LOCK_CHANGED", b, s)
        C_Timer.After(0.1, function()
            fi.locked = nil
            if i then i.locked = nil end
            local most = items[fi[1]][6] or 1
            if i and i[1] == fi[1] and (i[2] or 1) < most then
                local n = math.min(most - i[2], fi[2])
                i[2], fi[2] = i[2] + n, fi[2] - n
                if fi[2] == 0 then T.bags[fb][fs] = nil end
            else T.bags[b][s], T.bags[fb][fs] = fi, i end
            T.fire("ITEM_LOCK_CHANGED", b, s); T.fire("BAG_UPDATE", b); T.fire("BAG_UPDATE", fb); T.fire("BAG_UPDATE_DELAYED")
        end)
    end
    C.SortBags = function() T.gameSorts = (T.gameSorts or 0) + 1 end
    C.SetItemSearch = function(text) T.itemSearch = text end
    ClearCursor = function() held, T.cursor = nil, nil end
    CursorHasItem = function() return T.cursor ~= nil and T.cursor[1] == "item" end
    C_NewItems = { IsNewItem = function(b, s) local i = At(b, s); return i and i.new or false end, RemoveNewItem = function(b, s) local i = At(b, s); if i then i.new = nil end end }
    C_Item.GetItemInfo = function(v)
        local i = items[ID(v)]
        if i then return i[1], Link(ID(v)), i[2], i[7] or 1, 1, "", "", i[6] or 1, i[5], 134400, 25, i[3], i[4], i[8] or 0 end
    end
    C_Item.GetItemInfoInstant = function(v) local id = ID(v); local i = items[id]; if i then return id, "Kind" .. i[3], "", i[5], 134400, i[3], i[4] end end
    C_Item.GetDetailedItemLevelInfo = function(v) local i = items[ID(v)]; return i and i[7] or 1 end
    C_Item.GetItemFamily = function(v) local i = items[ID(v)]; return i and i.family or 0 end
end
function T.GameBags()
    NUM_CONTAINER_FRAMES = 6
    local f = CreateFrame("Frame", "ContainerFrameCombinedBags", UIParent)
    f:Hide()
    for i = 1, 6 do CreateFrame("Frame", "ContainerFrame" .. i, UIParent):Hide() end
    function OpenBag() f:Show() end
    function CloseBag() f:Hide() end
    function OpenBackpack() OpenBag(0) end
    function CloseBackpack() f:Hide() end
    function ToggleBackpack() if f:IsShown() then f:Hide() else OpenBackpack() end end
    function ToggleBag() ToggleBackpack() end
    local opener
    function OpenAllBags(frame) if f:IsShown() then return end opener = opener or frame and frame:GetName(); OpenBackpack() end
    function CloseAllBags(frame) if frame and frame:GetName() ~= opener then return end opener = nil; CloseBackpack() end
    -- With single bags the game closes what's open and opens all again unless all of them were: once more in this one if told so.
    function ToggleAllBags() local open = f:IsShown(); CloseBackpack(); if not open or T.partly then OpenBackpack() end end
end

---------------------------------------------------------------------------
-- The game's profession window. T.GameProfessions(line) makes it and C_TradeSkillUI; hiding it ends the trade skill, as in the
-- game. T.trade = { line, made = { "id x n" or "id > item GUID" }, asked = { recipe IDs opened }, tracked = {}, needs[id] =
-- { { name, met } }, cooldown[id], cats[id] = { name, order }, targets = { item GUID = item ID }, linked }.
-- T.OpenTrade(line), T.ShutTrade(). T.book: it opens on the page with all professions.
---------------------------------------------------------------------------
rawset(Enum, "TradeskillRecipeType", { Item = 1, Salvage = 2, Enchant = 3, Recraft = 4, Gathering = 5 })
function T.GameProfessions(line)
    local t = { line = 0, made = {}, asked = {}, tracked = {}, needs = {}, cooldown = {}, cats = {}, targets = {} }
    T.trade = t
    local f = CreateFrame("Frame", "ProfessionsFrame", UIParent)
    f:SetSize(750, 594)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -116)
    f.CraftingPage, f.BookPage = CreateFrame("Frame", nil, f), CreateFrame("Frame", nil, f)
    f.CraftingPage.SchematicForm = CreateFrame("Frame", nil, f.CraftingPage)
    f.CraftingPage.SchematicForm.GetRecipeInfo = function() return { recipeID = t.asked[#t.asked] } end
    f.CraftingPage.SchematicForm.Init = function() end
    f.CraftingPage.RecipeList = { ScrollBox = CreateFrame("Frame", nil, f.CraftingPage) }
    f.CraftingPage.RecipeList.ScrollBox.GetFrames = function() return {} end
    f.CraftingPage.RecipeList.ScrollBox.Update = function() end
    f.BookPage:Hide()
    f:Hide()
    f:SetScript("OnHide", function() C_TradeSkillUI.CloseTradeSkill() end)
    C_TradeSkillUI = {
        GetBaseProfessionInfo = function() return { professionID = t.line } end, GetRemainingRecasts = function() return 0 end,
        IsTradeSkillLinked = function() return t.linked or false end,
        OpenTradeSkill = function(l) T.OpenTrade(l); return true end, OpenRecipe = function(id) t.asked[#t.asked + 1] = id; T.fire("OPEN_RECIPE_RESPONSE", id, t.line, t.line) end,
        CloseTradeSkill = function() if t.line == 0 then return end t.line = 0; T.fire("TRADE_SKILL_CLOSE"); f:Hide() end,
        CraftRecipe = function(id, n) t.made[#t.made + 1] = id .. " x " .. n end,
        CraftEnchant = function(id, _, _, at) t.made[#t.made + 1] = id .. " > " .. at.guid end,
        GetRecipeInfo = function(id) return { recipeID = id, categoryID = t.cats[id] and id, canCreateMultiple = true } end,
        GetCategoryInfo = function(id) return t.cats[id] and { name = t.cats[id][1], uiOrder = t.cats[id][2] } end,
        GetRecipeRequirements = function(id) return t.needs[id] or {} end, GetRecipeCooldown = function(id) return t.cooldown[id], false, 0, 0 end,
        GetRecipeDescription = function() return "" end,
        IsRecipeTracked = function(id) return t.tracked[id] or false end, SetRecipeTracked = function(id, on) t.tracked[id] = on or nil end,
        GetEnchantItems = function() local out = {}; for guid in pairs(t.targets) do out[#out + 1] = guid end return out end,
    }
    C_Item.GetItemLocation = function(guid) return t.targets[guid] and { guid = guid } end
    C_Item.GetItemID = function(at) return t.targets[at.guid] end
    function T.OpenTrade(l)
        t.line = l
        f.BookPage:SetShown(T.book or false)
        f.CraftingPage:SetShown(not T.book)
        f:Show()
        T.fire("TRADE_SKILL_SHOW"); T.fire("TRADE_SKILL_LIST_UPDATE")
    end
    function T.ShutTrade() f:Hide() end
    return f
end

---------------------------------------------------------------------------
-- What tests drive
---------------------------------------------------------------------------
-- Run fn; anything it raises is kept as an error with its label.
function T.try(label, fn, ...)
    local args = { ... }
    local ok, err = xpcall(function() return fn(unpack(args)) end, function(e)
        return tostring(e) .. "\n" .. debug.traceback("", 2)
    end)
    if not ok then T.errors[#T.errors + 1] = label .. ": " .. err end
    return ok
end
function T.fire(event, ...)
    for _, f in ipairs({ unpack(frames) }) do
        if f._events[event] and f._scripts.OnEvent then T.try(event, f._scripts.OnEvent, f, event, ...) end
    end
end
-- Let sec seconds pass: timers, tickers and OnUpdate of visible frames.
function T.run(sec, step)
    step = step or 0.25
    for _ = 1, math.ceil(sec / step) do
        T.now = T.now + step
        local due = {}
        for i = #T.timers, 1, -1 do
            local t = T.timers[i]
            if t.dead then table.remove(T.timers, i)
            elseif t.at <= T.now then
                due[#due + 1] = t
                if t.every then
                    t.at = t.at + t.every
                    if t.left then t.left = t.left - 1; if t.left <= 0 then table.remove(T.timers, i) end end
                else table.remove(T.timers, i) end
            end
        end
        for i = #due, 1, -1 do T.try("timer", due[i].fn, due[i]) end
        for _, f in ipairs({ unpack(frames) }) do
            if f._scripts.OnUpdate and f:IsVisible() then T.try("OnUpdate " .. (f._name or "?"), f._scripts.OnUpdate, f, step) end
        end
    end
end
