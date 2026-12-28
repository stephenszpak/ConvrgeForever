-- Controller: abilities on the face buttons without holding a trigger.
--
-- WoW Forever's Gamepad UI keeps A / B / X / Y (no trigger held) for Jump, Back,
-- Interact and Inspect, and nothing in its settings changes that. Each button set
-- up here is bound to a secure button of ours with an override binding, and at
-- every press a secure snippet decides, in combat too:
--   * a trigger held, a targeting bar open (LB / RB), or a pet or stance bar in
--     the way: the press goes to the game's own button, as if we weren't there
--   * otherwise, if the button's condition holds ("enemy targeted"...): the ability
--   * otherwise the game's button (Jump, Back, Interact, Inspect)
-- The bindings aren't priority ones, so open windows (which bind A / B... with
-- priority) still get their buttons, and a state driver drops them in vehicles.
-- Buttons that aren't set up are never touched.
--
-- Stick presses and back paddles have no place on the game's bars: they can hold
-- an ability, or one of the four game actions to give Jump and the rest a new home.
--
-- Saved per character: char.buttons[code] = { kind, value, name, icon, id, when }
--   kind   "spell" (value = name), "item" (item ID), "macro" (name),
--          "native" ("jump", "back", "interact", "inspect")
--   when   "enemy", "combat" or "always" (sticks and paddles are always "always")

local _, CF = ...
local W = CF.W
local C, GREEN, YELLOW, GREY = W.C, W.GREEN, W.YELLOW, W.GREY

local M = CF:NewModule("controller", {
    title = "Controller",
    short = "Cast from A, B, X and Y without a trigger",
    description = "Cast from A, B, X and Y without holding a trigger, for WoW Forever's Gamepad UI.",
    group = "character",
    offByDefault = true,
    defaults = {
        showIcons = true,    -- ability icons over the game's face buttons
        softTarget = false,  -- a highlighted (soft) enemy counts as targeted
    },
    charDefaults = { buttons = {} },
})

local db, char

-- slot: the button's place on a gamepad bar (GAMEPADACTIONBUTTON<slot>); key: its
-- usual binding key, used when the game doesn't tell. native: what it does with
-- no trigger held.
local BUTTONS = {
    { code = "A", slot = 8, key = "PAD1", label = "A", alt = "Cross", native = "jump" },
    { code = "B", slot = 7, key = "PAD2", label = "B", alt = "Circle", native = "back" },
    { code = "X", slot = 5, key = "PAD3", label = "X", alt = "Square", native = "interact" },
    { code = "Y", slot = 6, key = "PAD4", label = "Y", alt = "Triangle", native = "inspect" },
    { code = "L3", key = "PADLSTICK", label = "L3", alt = "left stick press" },
    { code = "R3", key = "PADRSTICK", label = "R3", alt = "right stick press" },
    { code = "P1", key = "PADPADDLE1", label = "Paddle 1", alt = "back paddle" },
    { code = "P2", key = "PADPADDLE2", label = "Paddle 2", alt = "back paddle" },
    { code = "P3", key = "PADPADDLE3", label = "Paddle 3", alt = "back paddle" },
    { code = "P4", key = "PADPADDLE4", label = "Paddle 4", alt = "back paddle" },
}
local BY_CODE = {}
for _, b in ipairs(BUTTONS) do BY_CODE[b.code] = b end

local NATIVE = {
    { "jump", "Jump", 8, "Interface\\Icons\\Ability_Rogue_Sprint" },
    { "interact", "Interact", 5, "Interface\\Icons\\INV_Misc_Bag_10" },
    { "back", "Back", 7, "Interface\\Icons\\Spell_ChargeNegative" },
    { "inspect", "Inspect", 6, "Interface\\Icons\\INV_Misc_Spyglass_03" },
}
local NATIVE_BY_KEY = {}
for _, n in ipairs(NATIVE) do NATIVE_BY_KEY[n[1]] = n end

local WHEN = { { "enemy", "Target" }, { "combat", "Combat" }, { "always", "Always" } }
local WHEN_TEXT = { enemy = "enemy targeted", combat = "in combat", always = "always" }

-- Addons that take over the same buttons.
local OTHERS = { "ConsolePort", "ForeverControllerTweaks", "GamepadUnlocked", "PadForge" }

-- Bars of the game's PageUnit.actionBars that a press can belong to.
local BARS = {
    top = "topBar", left = "leftBar", right = "rightBar", bottom = "bottomBar",
    friendly = "friendlyTargetingBar", hostile = "hostileTargetingBar", shortcuts = "shortcutsBar",
    possess = "possessBar", stance = "stanceBar",
}

local function Plain(v)
    if v == nil or (issecretvalue and issecretvalue(v)) then return nil end
    return v
end

-- pcall that gives nil instead of an error or a secret value.
local function Call(fn, ...)
    if not fn then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok then return nil end
    return Plain(a), Plain(b), Plain(c)
end

---------------------------------------------------------------------------
-- What the buttons hold
---------------------------------------------------------------------------
local function WhenOf(b, e)
    if not b.slot then return "always" end
    return WHEN_TEXT[e.when] and e.when or "enemy"
end

-- The macro conditional a button casts on, nil for always.
local function Condition(b, e)
    local when = WhenOf(b, e)
    if when == "always" then return nil end
    return (when == "combat" and "[combat]1;" or "") .. "[harm,nodead]1;"
        .. (db.softTarget and "[@softenemy,harm,nodead]1;" or "")
end

local function SpellIcon(e)
    return Call(C_Spell and C_Spell.GetSpellTexture, e.value) or Call(C_Spell and C_Spell.GetSpellTexture, e.id)
end

local function Icon(e)
    if e.kind == "native" then return NATIVE_BY_KEY[e.value] and NATIVE_BY_KEY[e.value][4] end
    local icon
    if e.kind == "spell" then icon = SpellIcon(e)
    elseif e.kind == "item" then icon = Call(C_Item and C_Item.GetItemIconByID, e.value)
    elseif e.kind == "macro" and GetMacroInfo then icon = select(2, Call(GetMacroInfo, e.value)) end
    return icon or e.icon or 134400
end

local function Label(e)
    if e.kind == "item" then return Call(C_Item and C_Item.GetItemNameByID, e.value) or e.name or ("item " .. e.value) end
    if e.kind == "macro" then return e.name .. " (macro)" end
    return e.name or tostring(e.value)
end

-- A name with "(" in it could be read as "Name(Rank)", so those go by ID.
local function SpellAttribute(e)
    if e.id and tostring(e.value):find("(", 1, true) then return e.id end
    return e.value
end

---------------------------------------------------------------------------
-- The game's gamepad frames
---------------------------------------------------------------------------
local function GamepadUI()
    return InputUtil and Call(InputUtil.IsGamepadUIEnabled) and true or false
end

local function ActionBars()
    local f = _G.GamepadMainActionBarFrame
    return f and f.PageUnit and f.PageUnit.actionBars
end

local function BarButton(bars, bar, slot)
    local b = bars and bars[bar]
    return b and b.actionButtons and b.actionButtons[slot]
end

local function NativeButton(action)
    local n = NATIVE_BY_KEY[action]
    return n and BarButton(ActionBars(), "topBar", n[3])
end

local function PadKey(binding)
    for try = 1, 2 do
        local a, b, c
        -- The game's own bars ask with the 1.
        if try == 1 then a, b, c = Call(GetBindingKey, binding, 1) else a, b, c = Call(GetBindingKey, binding) end
        for i = 1, 3 do
            local k = i == 1 and a or i == 2 and b or i == 3 and c
            if type(k) == "string" and k:find("^PAD") then return k end
        end
    end
end

local function KeyOf(b)
    return b.slot and PadKey("GAMEPADACTIONBUTTON" .. b.slot) or b.key
end

-- The button's glyph for the controller in use, or nil.
local function Glyph(b)
    local text = Call(GetBindingText, KeyOf(b), true)
    if type(text) == "string" and text:find("|A") then return text end
end

local function OtherAddon()
    for _, name in ipairs(OTHERS) do
        if CF.AddOnLoaded(name) then return name end
    end
end

-- Which of our layers an override bar (pet, stance) sits on: its anchor's bar.
local function LayerOf(bars, override)
    local bar = bars[override]
    local anchor = bar and bar:GetParent()
    if not anchor then return nil end
    for _, layer in ipairs({ "top", "left", "right", "bottom" }) do
        local normal = bars[BARS[layer]]
        if normal and normal:GetParent() == anchor then return layer end
    end
end

---------------------------------------------------------------------------
-- Secure part
---------------------------------------------------------------------------
-- Runs before every press and release of one of our buttons. A press on the game's
-- side is passed on with /click (down, then up on the release, so holding Interact
-- to loot all and holding Jump still work). A macro can't /click a button that
-- runs a macro itself, so a player's macro on the game's bar is fired as its slot.
local PRESS = [[
    if not down then
        if not self:GetAttribute("cf-held") then return false end
        self:SetAttribute("cf-held", nil)
        local click = self:GetAttribute("cf-click")
        if click then self:SetAttribute("macrotext", "/click " .. click .. " LeftButton") end
        return
    end

    local bar, native
    if self:GetAttribute("cf-bars") then
        local state = GetGamePadState()
        local held = state and state.buttons
        local left = held and held[self:GetAttribute("cf-leftmod") or 0]
        local right = held and held[self:GetAttribute("cf-rightmod") or 0]
        local layer = left and right and "bottom" or left and "left" or right and "right" or "top"

        if layer == "top" then
            for i = 1, 3 do
                local name = i == 1 and "friendly" or i == 2 and "hostile" or "shortcuts"
                local ref = self:GetFrameRef("bar-" .. name)
                if not bar and ref and ref:IsShown() then bar = name end
            end
        end
        for i = 1, 2 do
            local name = i == 1 and "possess" or "stance"
            local ref = self:GetAttribute("cf-layer-" .. name) == layer and self:GetFrameRef("bar-" .. name)
            if not bar and ref and ref:IsShown() then bar = name end
        end
        if not bar then
            local ref = self:GetFrameRef("bar-" .. layer)
            if ref and ref:IsShown() then
                bar = layer
            elseif layer == "top" and self:GetAttribute("cf-petpage") and SecureCmdOptionParse("[pet]1") then
                -- The pet page: the game hides every bar there and gives the buttons to the pet.
                bar = "possess"
            elseif self:GetAttribute("cf-layer-stance") == layer and (GetBonusBarOffset() or 0) > 0 then
                -- An empty stance bar is hidden, and so is the bar it covers: do nothing.
                return false
            else
                bar = layer
            end
        end
        native = self:GetFrameRef("button-" .. bar)
    end

    local kind = self:GetAttribute("cf-kind")
    local cond = self:GetAttribute("cf-cond")
    local cast = kind and (not bar or bar == "top") and (not cond or SecureCmdOptionParse(cond) == "1")
    local click, slot

    if cast and kind == "native" then
        click = self:GetAttribute("cf-value")
    elseif not cast then
        if not native then return false end
        click = native:GetName()
        local id = bar ~= "possess" and native:GetID() or 0
        if id > 0 and GetActionInfo(id) == "macro" then click, slot = nil, id end
    end

    self:SetAttribute("cf-held", true)
    self:SetAttribute("cf-click", click)
    self:SetAttribute("macro", nil)
    self:SetAttribute("macrotext", nil)
    self:SetAttribute("typerelease", nil)
    if click then
        self:SetAttribute("type", "macro")
        self:SetAttribute("typerelease", "macro")
        self:SetAttribute("macrotext", "/click " .. click .. " LeftButton 1")
    elseif slot then
        self:SetAttribute("type", "action")
        self:SetAttribute("typerelease", "actionrelease")
        self:SetAttribute("action", slot)
    else
        self:SetAttribute("type", kind)
        self:SetAttribute(kind, self:GetAttribute("cf-value"))
    end
]]

-- On the header: binds the keys, or lets them all go.
local BIND = [[
    self:ClearBindings()
    local on = self:GetAttribute("cf-on") and self:GetAttribute("state-pad") == "on"
    for i = 1, self:GetAttribute("cf-count") do
        local key = self:GetAttribute("cf-key" .. i)
        if on and key then
            self:SetBindingClick(false, key, self:GetAttribute("cf-button" .. i), "LeftButton")
        else
            local button = self:GetFrameRef("button" .. i)
            if button then button:SetAttribute("cf-held", nil) end
        end
    end
]]
local DRIVER = "[vehicleui][overridebar][possessbar][bonusbar:5][petbattle] off; on"

local header
local secure = {}     -- code -> our button
local bound           -- the keys bound last, as text
local pending         -- Apply asked for in combat
local status = "off"  -- "on", "off" (nothing set), "gamepad" (UI off), "frames", "other"

local function Setup()
    if header then return end
    header = CreateFrame("Frame", "ConvrgeControllerHeader", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("cf-count", #BUTTONS)
    header:SetAttribute("cf-bind", BIND)
    for i, b in ipairs(BUTTONS) do
        local s = CreateFrame("Button", "ConvrgeController" .. b.code, UIParent, "SecureActionButtonTemplate")
        s:SetSize(1, 1)
        s:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
        s:SetAlpha(0)
        s:EnableMouse(false)
        s:RegisterForClicks("AnyDown", "AnyUp")
        s:SetAttribute("pressAndHoldAction", true)   -- act on the press, "typerelease" on the release
        header:WrapScript(s, "OnClick", PRESS)
        SecureHandlerSetFrameRef(header, "button" .. i, s)
        header:SetAttribute("cf-button" .. i, s:GetName())
        secure[b.code] = s
    end
    header:SetAttribute("_onstate-pad", [[ self:RunAttribute("cf-bind") ]])
    RegisterStateDriver(header, "pad", DRIVER)
end

-- The index GetGamePadState().buttons uses for a trigger's binding key.
local function HeldIndex(binding, fallback)
    local i = Call(C_GamePad and C_GamePad.ButtonBindingToIndex, PadKey(binding) or fallback)
    return i and i + 1 or nil
end

-- Points one secure button at the game's buttons for its slot. false if the game's
-- frames aren't there yet (or aren't what we expect).
local function Aim(s, slot, bars)
    for layer, key in pairs(BARS) do
        local bar, button = bars[key], BarButton(bars, key, slot)
        if bar and button and button:GetName() and bar:IsProtected() and button:IsProtected() then
            SecureHandlerSetFrameRef(s, "bar-" .. layer, bar)
            SecureHandlerSetFrameRef(s, "button-" .. layer, button)
        elseif layer == "top" or layer == "left" or layer == "right" or layer == "bottom" then
            return false
        end
    end
    s:SetAttribute("cf-bars", true)
    s:SetAttribute("cf-leftmod", HeldIndex("GAMEPADLEFTMOD", "PADLTRIGGER"))
    s:SetAttribute("cf-rightmod", HeldIndex("GAMEPADRIGHTMOD", "PADRTRIGGER"))
    if not (s:GetAttribute("cf-leftmod") and s:GetAttribute("cf-rightmod")) then return false end
    local possess = LayerOf(bars, "possessBar")
    s:SetAttribute("cf-layer-possess", possess)
    s:SetAttribute("cf-layer-stance", LayerOf(bars, "stanceBar"))
    local special = Enum.GamepadPossessBarOverride and Enum.GamepadPossessBarOverride.SpecialPageTopBar or 1
    s:SetAttribute("cf-petpage", possess == "top" and tonumber(Call(GetCVar, "GamepadPossessBarOverride")) == special or nil)
    return true
end

-- Writes everything to the secure buttons. Out of combat only: asked for in
-- combat, it runs when the fight ends.
local function Apply()
    if InCombatLockdown() then pending = true; return end
    pending = nil
    local any = next(char.buttons) ~= nil
    local bars = ActionBars()
    if not any then status = "off"
    elseif OtherAddon() then status = "other"
    elseif not GamepadUI() then status = "gamepad"
    elseif not bars then status = "frames"
    else status = "on" end
    if status ~= "on" and not header then return end

    Setup()
    local plan = {}
    for i, b in ipairs(BUTTONS) do
        local s, e, key = secure[b.code], char.buttons[b.code], nil
        if e and status == "on" then
            local value = e.value
            if e.kind == "spell" then value = SpellAttribute(e)
            elseif e.kind == "item" then value = "item:" .. e.value
            elseif e.kind == "native" then
                local n = NativeButton(e.value)
                value = n and n:GetName()
            end
            if value and (not b.slot or Aim(s, b.slot, bars)) then
                s:SetAttribute("cf-kind", e.kind)
                s:SetAttribute("cf-value", value)
                s:SetAttribute("cf-cond", Condition(b, e))
                key = KeyOf(b)
            else
                status = "frames"
            end
        end
        header:SetAttribute("cf-key" .. i, key)
        plan[i] = key or "-"
    end
    header:SetAttribute("cf-on", status == "on" or nil)
    -- Rebinding a key that's held down could lose its release, and may fire
    -- UPDATE_BINDINGS, so only when the keys really changed.
    plan = status .. " " .. table.concat(plan, " ")
    if plan ~= bound then
        bound = plan
        header:Execute([[ self:RunAttribute("cf-bind") ]])
    end
end

---------------------------------------------------------------------------
-- Icons over the game's face buttons
---------------------------------------------------------------------------
-- Not secure, and never written to the game's button: a child frame on top of it,
-- so it follows the button's size and visibility.
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local icons = {}

local function MakeIcon(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    f:SetFrameLevel(parent:GetFrameLevel() + 3)
    f:EnableMouse(false)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetPoint("TOPLEFT", 3, -3)
    f.bg:SetPoint("BOTTOMRIGHT", -3, 3)
    f.bg:SetColorTexture(0, 0, 0, 1)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("TOPLEFT", 4, -4)
    f.icon:SetPoint("BOTTOMRIGHT", -4, 4)
    f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.mask = f:CreateMaskTexture()
    f.mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    f.mask:SetAllPoints(f.bg)
    f.bg:AddMaskTexture(f.mask)
    f.icon:AddMaskTexture(f.mask)
    f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    f.cd:SetAllPoints(f.icon)
    f.cd:SetSwipeTexture(MASK)
    f.cd:SetDrawEdge(false)
    f.cd:SetDrawBling(false)
    return f
end

-- The spell a button would cast right now, for its cooldown and range.
local function SpellOf(e)
    if e.kind == "spell" then return e.value end
    if e.kind == "macro" then return Call(GetMacroSpell, e.value) end
end

local function UpdateCooldown(f, e)
    local spell = SpellOf(e)
    if spell and C_Spell.GetSpellCooldownDuration and f.cd.SetCooldownFromDurationObject then
        local ok, d = pcall(C_Spell.GetSpellCooldownDuration, spell)
        if ok and d and pcall(f.cd.SetCooldownFromDurationObject, f.cd, d, true) then return end
    elseif e.kind == "item" then
        local start, duration = Call(C_Container and C_Container.GetItemCooldown, e.value)
        if start and duration and duration > 0 then f.cd:SetCooldown(start, duration); return end
    end
    f.cd:Clear()
end

local function UpdateIcon(b)
    local e, f = char.buttons[b.code], icons[b.code]
    local cond = e and Condition(b, e)
    if not (e and db.showIcons and status == "on" and (not cond or Call(SecureCmdOptionParse, cond) == "1")) then
        if f then f:Hide() end
        return
    end
    if not f then
        local parent = BarButton(ActionBars(), "topBar", b.slot)
        if not parent then return end
        f = MakeIcon(parent)
        icons[b.code] = f
    end
    f.icon:SetTexture(Icon(e))
    UpdateCooldown(f, e)
    -- Grey: can't be used; blue: not enough mana; red: out of range.
    local r, g, bl = 1, 1, 1
    local spell = SpellOf(e)
    if spell then
        local usable, noPower = Call(C_Spell.IsSpellUsable, spell)
        if noPower then r, g, bl = 0.4, 0.4, 1
        elseif usable == false then r, g, bl = 0.4, 0.4, 0.4
        elseif Call(C_Spell.IsSpellInRange, spell) == false then r, g, bl = 0.9, 0.25, 0.25 end
    end
    f.icon:SetVertexColor(r, g, bl)
    f:Show()
end

local function UpdateIcons()
    for _, b in ipairs(BUTTONS) do
        if b.slot then UpdateIcon(b) end
    end
end

---------------------------------------------------------------------------
-- Changing a button
---------------------------------------------------------------------------
local ticker
local function Changed()
    Apply()
    UpdateIcons()
    if status == "on" and not ticker then ticker = C_Timer.NewTicker(0.2, UpdateIcons)
    elseif status ~= "on" and ticker then ticker:Cancel(); ticker = nil end
    CF.RefreshCurrent()
end

local function Set(code, entry)
    if entry then
        local old = char.buttons[code]
        entry.when = old and old.when or (entry.kind == "native" and "always" or "enemy")
        if entry.kind == "native" then entry.when = "always" end
    end
    char.buttons[code] = entry
    Changed()
    if InCombatLockdown() then CF.Print("saved, it takes effect when you leave combat.", "Controller") end
end

local function SpellEntry(id)
    local info = Call(C_Spell and C_Spell.GetSpellInfo, id)
    if type(info) ~= "table" or not info.name then return nil end
    return { kind = "spell", value = info.name, name = info.name, id = info.spellID or id, icon = info.iconID }
end

local function ItemEntry(id)
    return { kind = "item", value = id, name = Call(C_Item.GetItemNameByID, id), icon = Call(C_Item.GetItemIconByID, id) }
end

local function MacroEntry(index)
    local name, icon = Call(GetMacroInfo, index)
    if not name then return nil end
    return { kind = "macro", value = name, name = name, icon = icon }
end

-- What's on the cursor, dropped on a button of the page. True if it was taken.
local function Drop(code)
    local kind, a, _, spellID = GetCursorInfo()
    local e
    if kind == "spell" then e = spellID and SpellEntry(spellID)
    elseif kind == "item" then e = ItemEntry(a)
    elseif kind == "macro" then e = MacroEntry(a) end
    if not e then return kind ~= nil end
    ClearCursor()
    Set(code, e)
    return true
end

---------------------------------------------------------------------------
-- Things to pick from
---------------------------------------------------------------------------
local function ListSpells()
    local out, seen = {}, {}
    local SB, bank = C_SpellBook, Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    if not (SB and bank and SB.GetNumSpellBookSkillLines) then return out end
    for line = 1, Call(SB.GetNumSpellBookSkillLines) or 0 do
        local info = Call(SB.GetSpellBookSkillLineInfo, line)
        if info and not info.shouldHide and not info.offSpecID then
            for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local s = Call(SB.GetSpellBookItemInfo, i, bank)
                local name = s and Plain(s.name)
                if name and s.itemType == Enum.SpellBookItemType.Spell and not s.isPassive and not s.isOffSpec then
                    local e = seen[name]
                    if not e then
                        e = { kind = "spell", value = name, name = name, group = info.name }
                        seen[name] = e
                        out[#out + 1] = e
                    end
                    e.id, e.icon = s.spellID or s.actionID, s.iconID   -- the last one is the highest rank
                end
            end
        end
    end
    return out
end

local function ListMacros()
    local out = {}
    local global, own = Call(GetNumMacros)
    local first = MAX_ACCOUNT_MACROS or 120
    for i = 1, global or 0 do out[#out + 1] = MacroEntry(i) end
    for i = first + 1, first + (own or 0) do out[#out + 1] = MacroEntry(i) end
    return out
end

local function ListItems()
    local out, seen = {}, {}
    local function Add(id)
        if id and not seen[id] and Call(C_Item.GetItemSpell, id) then
            seen[id] = true
            out[#out + 1] = ItemEntry(id)
        end
    end
    for slot = 1, 19 do Add(Call(GetInventoryItemID, "player", slot)) end
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, Call(C_Container.GetContainerNumSlots, bag) or 0 do
            Add(Call(C_Container.GetContainerItemID, bag, slot))
        end
    end
    return out
end

local function ListNative()
    local out = {}
    for _, n in ipairs(NATIVE) do out[#out + 1] = { kind = "native", value = n[1], name = n[2], icon = n[4] } end
    return out
end

local SOURCES = {
    { "spell", "Spells", ListSpells }, { "macro", "Macros", ListMacros },
    { "item", "Items", ListItems }, { "native", "Game", ListNative },
}

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local selected, source, filter = "B", "spell", ""
local LEFT_COLS = { { 74, "LEFT" }, { 100, "LEFT", flex = true }, { 88, "LEFT" } }
local RIGHT_COLS = { { 18, "LEFT" }, { 120, "LEFT", flex = true } }

local function IconText(icon) return icon and ("|T" .. icon .. ":14:14:0:0:64:64:5:59:5:59|t") or "" end

local function ButtonName(b)
    local g = Glyph(b)
    return g and (g .. " " .. b.label) or b.label
end

local function BuildPage(p)
    W.Header(p, "Controller"):SetPoint("TOPLEFT", 0, 0)
    p.state = W.Text(p, 12)
    W.Span(p.state, p, 0, 22, nil, 10)
    p.checks = {
        W.Check(p, "Show my abilities on the gamepad bar", function() return db.showIcons end,
            function(v) db.showIcons = v end,
            "Puts the ability's icon, cooldown and range over the A, B, X and Y circles while pressing them would cast it.",
            Changed),
        W.Check(p, "A highlighted enemy counts too", function() return db.softTarget end,
            function(v) db.softTarget = v end,
            "The Gamepad UI highlights the enemy in front of you before you target it. With this on, that's enough to cast, "
                .. "but Jump and Interact also stop working whenever an enemy is in front of you.",
            Changed),
    }
    p.checks[1]:SetPoint("TOPLEFT", 0, -58)
    p.checks[2]:SetPoint("TOPLEFT", 280, -58)

    p.when = W.Choice(p, "Cast", WHEN,
        function()
            local e = char.buttons[selected]
            return e and WhenOf(BY_CODE[selected], e)
        end,
        function(v)
            local e = char.buttons[selected]
            if e and e.kind ~= "native" then e.when = v end
        end, Changed)
    p.when:SetPoint("TOPLEFT", 0, -86)
    p.when:SetWidth(240)
    W.Tooltip(p.when, "Target: only with a living enemy targeted. Combat: also whenever you're in combat (for heals and buffs). Always: the button no longer does its game action.")
    p.clear = W.Button(p, "Clear", 60, 20, function() Set(selected, nil) end)
    p.clear:SetPoint("LEFT", p.when, "LEFT", 250, 0)
    W.Tooltip(p.clear, "Gives the button back to the game.")

    p.source = {}
    local prev
    for _, s in ipairs(SOURCES) do
        local b = W.Button(p, s[2], 56, 20, function() source = s[1]; CF.RefreshCurrent() end)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", p, "TOP", 8, -116) end
        b.bar = W.AccentTexture(b)
        b.bar:SetHeight(2)
        b.bar:SetPoint("BOTTOMLEFT", 1, 1)
        b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
        b.key = s[1]
        p.source[#p.source + 1] = b
        prev = b
    end
    p.search = W.EditBox(p, 180, "Find...", function(text)
        filter = strtrim(text or ""):lower()
        if p.pick then CF.RefreshCurrent() end
    end)
    p.search:SetPoint("TOPLEFT", p, "TOP", 8, -140)
    p.search:SetPoint("TOPRIGHT", 0, -140)

    p.head = W.ListHeader(p, LEFT_COLS, { "Button", "Does", "When" })
    p.head:SetPoint("TOPLEFT", 0, -118)
    p.head:SetPoint("TOPRIGHT", p, "TOP", -8, -118)
    p.list = W.List(p, LEFT_COLS, 22, #BUTTONS)
    p.list:SetPoint("TOPLEFT", 0, -138)
    p.list:SetPoint("TOPRIGHT", p, "TOP", -8, -138)
    for _, row in ipairs(p.list.rows) do
        row:SetScript("OnReceiveDrag", function(self) if self.item then Drop(self.item.code) end end)
    end
    p.help = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.help:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 0, -8)
    p.help:SetPoint("TOPRIGHT", p.list, "BOTTOMRIGHT", 0, -8)
    p.help:SetWordWrap(true)
    p.help:SetText("Click a button, then what it should do on the right, or drop a spell, item or macro on it. "
        .. "With a trigger or shoulder held, every button works as the game has it.")

    p.pick = W.List(p, RIGHT_COLS, 20, 12)
    p.pick:SetPoint("TOPLEFT", p, "TOP", 8, -170)
    p.pick:SetPoint("BOTTOMRIGHT", 0, 0)
end

-- The game actions that no button does any more.
local function LostActions()
    local lost = {}
    for _, b in ipairs(BUTTONS) do
        local e = char.buttons[b.code]
        if b.native and e and WhenOf(b, e) == "always" and e.value ~= b.native then
            local found
            for code, other in pairs(char.buttons) do
                if BY_CODE[code] and other.kind == "native" and other.value == b.native then found = true end
            end
            if not found then lost[#lost + 1] = NATIVE_BY_KEY[b.native][2] end
        end
    end
    return lost
end

local function StateText()
    if pending then return C(YELLOW, "Your changes take effect when you leave combat.") end
    if status == "other" then
        return C(YELLOW, OtherAddon() .. " is running and sets up the same buttons, so this is paused. Turn it off to use this.")
    elseif status == "gamepad" or not GamepadUI() then
        return C(YELLOW, "The Gamepad UI is off. Turn it on in Options > Gamepad > Enable Gamepad UI.")
    elseif status == "frames" then
        return C(YELLOW, "The game's gamepad bars weren't found, so nothing is changed. Try /reload.")
    elseif status == "off" then
        return C(GREY, "Nothing set yet: every button does what the game gives it.")
    end
    local lost = LostActions()
    if #lost > 0 then
        return C(YELLOW, table.concat(lost, " and ") .. (#lost == 1 and " isn't" or " aren't")
            .. " on any button now. Put it on a stick press or paddle from Game, or cast on Target instead of Always.")
    end
    return C(GREEN, "On.") .. " No trigger needed for the buttons below."
end

local function ButtonTip(b, e)
    return function(tt)
        tt:SetText(b.label .. " (" .. b.alt .. ")", 1, 1, 1)
        if e then
            tt:AddLine(Label(e) .. ", " .. WHEN_TEXT[WhenOf(b, e)], 0.4, 0.87, 0.4)
            if b.native and WhenOf(b, e) ~= "always" then
                tt:AddLine("Otherwise " .. NATIVE_BY_KEY[b.native][2] .. ".", 0.8, 0.8, 0.8)
            end
        end
        if not b.slot then
            local action = Call(GetBindingAction, KeyOf(b))
            if action and action ~= "" then
                tt:AddLine("The game's key binding: " .. (Call(GetBindingName, action) or action)
                    .. (e and " (replaced)" or ""), 0.8, 0.8, 0.8, true)
            end
            tt:AddLine("No game action to fall back on, so it always does what you set.", 0.55, 0.55, 0.55, true)
        end
    end
end

local function RefreshPage(p)
    for _, c in ipairs(p.checks) do c.Refresh() end
    p.state:SetText(StateText())

    local rows = {}
    for _, b in ipairs(BUTTONS) do
        local e = char.buttons[b.code]
        local does = e and (IconText(Icon(e)) .. " " .. Label(e))
            or C(GREY, b.native and NATIVE_BY_KEY[b.native][2] or "-")
        rows[#rows + 1] = {
            cols = { ButtonName(b), does, e and WHEN_TEXT[WhenOf(b, e)] or "" },
            code = b.code, mark = b.code == selected, tip = ButtonTip(b, e),
            onClick = function()
                if not Drop(b.code) then selected = b.code; CF.RefreshCurrent() end
            end,
        }
    end
    p.list:SetData(rows)

    local current = char.buttons[selected]
    p.when:SetShown(current and BY_CODE[selected].slot and current.kind ~= "native" and true or false)
    p.when.Refresh()
    p.clear:ClearAllPoints()
    if p.when:IsShown() then p.clear:SetPoint("LEFT", p.when, "LEFT", 250, 0) else p.clear:SetPoint("TOPLEFT", 0, -87) end
    p.clear:SetShown(current ~= nil)

    local picks, list = {}, nil
    for _, b in ipairs(p.source) do
        b.bar:SetShown(b.key == source)
        local c = b.key == source and 1 or 0.55
        b.text:SetTextColor(c, c, c)
    end
    for _, s in ipairs(SOURCES) do if s[1] == source then list = s[3]() end end
    for _, e in ipairs(list) do
        local name = Label(e)
        if filter == "" or name:lower():find(filter, 1, true) then
            picks[#picks + 1] = {
                cols = { IconText(e.icon or Icon(e)), name },
                mark = current and current.kind == e.kind and current.value == e.value,
                itemID = e.kind == "item" and e.value or nil,
                tip = e.kind == "spell" and e.id and function(tt) tt:SetSpellByID(e.id) end or nil,
                onClick = function()
                    e.group = nil
                    Set(selected, e)
                end,
            }
        end
    end
    p.pick:SetData(picks, filter ~= "" and "Nothing matches." or "Nothing here to pick.")
end

M.pages = {
    { key = "controller", label = "Controller", build = BuildPage, refresh = RefreshPage },
}

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------
function M:OnLogin()
    db, char = self.db, self.char
    for code, e in pairs(char.buttons) do
        if not BY_CODE[code] or type(e) ~= "table" or not e.kind or e.value == nil then char.buttons[code] = nil end
    end

    local queued
    local function Later()
        if queued then return end
        queued = true
        C_Timer.After(0.5, function() queued = false; Changed() end)
    end

    local f = CreateFrame("Frame")
    for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "PLAYER_TARGET_CHANGED",
        "PLAYER_SOFT_ENEMY_CHANGED", "UPDATE_BINDINGS", "UPDATE_MACROS", "INPUT_DEVICE_INTERFACE_TRANSITION",
        "GAME_PAD_CONNECTED", "GAME_PAD_ACTIVE_CHANGED", "GAMEPAD_POSSESS_BAR_OVERRIDE_CHANGED",
        "GAMEPAD_STANCE_BAR_OVERRIDE_CHANGED", "CVAR_UPDATE" }) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function(_, event, arg)
        if event == "PLAYER_REGEN_ENABLED" then
            if pending then Changed() else UpdateIcons() end
        elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_SOFT_ENEMY_CHANGED" then
            UpdateIcons()
        elseif event == "CVAR_UPDATE" then
            arg = Plain(arg)
            if type(arg) == "string" and arg:lower():find("gamepad", 1, true) then Later() end
        else
            Later()
        end
    end)
end

function M:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "status" then
        CF.Print(StateText(), "Controller")
        for _, b in ipairs(BUTTONS) do
            local e = char.buttons[b.code]
            if e then print("  " .. b.label .. " [" .. KeyOf(b) .. "]: " .. Label(e) .. ", " .. WHEN_TEXT[WhenOf(b, e)]) end
        end
    elseif msg == "help" then
        CF.Print("/cf controller - open the page · /cf controller status - what each button does", "Controller")
    else
        CF.Open("controller")
    end
end
