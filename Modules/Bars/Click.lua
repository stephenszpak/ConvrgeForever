-- Bars & macros: click casting button (page library).
--
-- The game has click casting of its own (Blizzard_ClickBindingUI): spells and macros on mouse
-- buttons over unit frames. This is a button that opens its window, and a list of what's bound.
--
-- The button is secure and types the game's own chat command. Opened by addon code instead, the
-- window might not be allowed to save. So the button is never put inside the spellbook or macro
-- window (that would lock those in combat): it lies next to them, and is gone in combat.

local _, CF = ...
local B, W, D, Plain = CF.Bars, CF.W, CF.Display, CF.Plain

local KEY = "bars.clickCast"
local DEFAULT = { "CENTER", "CENTER", 0, -160 }

---------------------------------------------------------------------------
-- What's bound
---------------------------------------------------------------------------
local MOUSE = { LeftButton = "Left click", RightButton = "Right click", MiddleButton = "Middle click" }
local function ButtonName(button, modifiers)
    local n = button:match("^Button(%d+)$")
    local text = MOUSE[button] or n and ({ "Left click", "Right click", "Middle click" })[tonumber(n)] or n and "Mouse button " .. n or button
    local mods = ""
    if type(modifiers) == "number" and modifiers ~= 0 then
        mods = type(GetStringFromModifiers) == "function" and GetStringFromModifiers(modifiers) or "With a key held"
    end
    return mods ~= "" and mods .. " + " .. text or text
end

-- { { button, what, kind }, ... }, or nil when the client has no click casting.
function B.ClickBindings()
    local C, T = C_ClickBindings, Enum and Enum.ClickBindingType
    if not (C and C.GetProfileInfo and T) then return nil end
    local out = {}
    for _, b in ipairs(C.GetProfileInfo() or {}) do
        local kind, id, button = Plain(b.type), Plain(b.actionID), Plain(b.button)
        local what, label
        if kind == T.Spell or kind == T.PetAction then
            what = C_Spell.GetSpellName(id)
            label = kind == T.Spell and "Spell" or "Pet"
        elseif kind == T.Macro then
            what, label = GetMacroInfo(id), "Macro"
        elseif kind == T.Interaction then
            what, label = id == Enum.ClickBindingInteraction.Target and "Target" or "Open the menu", "Game"
        end
        if button and label then
            out[#out + 1] = { button = ButtonName(button, Plain(b.modifiers)), what = Plain(what) or "?", kind = label }
        end
    end
    return out
end

local function Command()
    local s = SLASH_CLICKCASTING1
    return type(s) == "string" and s:sub(1, 1) == "/" and s or nil
end

local function OpenList()
    CF.modules.gear.RowWindow("ClickCast", {
        title = "Click casting",
        columns = { { 150 }, { 150 }, { 50 } },
        rows = function()
            local rows = {}
            for _, b in ipairs(B.ClickBindings() or {}) do rows[#rows + 1] = { cols = { b.button, b.what, b.kind } } end
            return rows
        end,
        empty = B.ClickBindings() and "Nothing is bound yet, so the game's usual clicks apply." or "This client has no click casting.",
        hint = "What the game casts when you click a unit frame. Change it in the game's own window: "
            .. (Command() and "type " .. Command() .. " or use the button." or "use the button, or Options, Keybindings."),
    }):Open()
end

---------------------------------------------------------------------------
-- The button
---------------------------------------------------------------------------
local button, preview, ticker
local hooked = {}

local function Style()
    local look = D.Look()
    D.Paint(button, look)
    D.SetFont(button.text, look, 12)
end

local function Window()
    for _, name in ipairs({ "PlayerSpellsFrame", "MacroFrame" }) do
        local w = _G[name]
        if w and w:IsVisible() and w:GetRect() then return w end
    end
end

-- Below the window's lower left corner, or inside it when that's off the screen.
local function Follow(w)
    local x, y = w:GetRect()
    local s = w:GetEffectiveScale() / button:GetEffectiveScale()
    x, y = x * s, y * s
    if y > 28 then y = y - 26 else y = y + 4 end
    if button.x == x and button.y == y then return end
    button.x, button.y = x, y
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
end

local Update
Update = function(f)
    if not button then return end
    CF.AfterCombat("bars.clickCast", function()
        local follow = f.active and f:Opt("where") == "windows" and not preview
        local w = follow and Window()
        if w then
            Follow(w)
        elseif not follow then
            local pt = CF.db.layout and CF.db.layout.points and CF.db.layout.points[KEY] or DEFAULT
            button.x = nil
            button:ClearAllPoints()
            button:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
        end
        button:SetShown(f.active and (w or not follow) and true or false)
        -- The windows can be dragged; nobody needs to look while they're shut.
        if w and not ticker then
            ticker = f:Every(0.2, function() if not InCombatLockdown() then Update(f) end end)
        elseif not w and ticker then
            ticker:Cancel()
            ticker = nil
        end
    end)
end

local function HookWindows(f)
    for _, name in ipairs({ "PlayerSpellsFrame", "MacroFrame" }) do
        local w = _G[name]
        if w and not hooked[name] then
            hooked[name] = true
            local function Changed() if f.active then Update(f) end end
            w:HookScript("OnShow", Changed)
            w:HookScript("OnHide", Changed)
        end
    end
end

local function Make(f)
    button = CreateFrame("Button", "ConvrgeForeverClickCast", UIParent, "SecureActionButtonTemplate, BackdropTemplate")
    button:SetSize(104, 22)
    button:SetFrameStrata("HIGH")
    button:SetClampedToScreen(true)
    button:RegisterForClicks("AnyUp", "AnyDown")
    button.text = button:CreateFontString(nil, "OVERLAY")
    button.text:SetPoint("CENTER")
    Style()
    button.text:SetText("Click casting")
    if Command() then
        button:SetAttribute("type", "macro")
        button:SetAttribute("macrotext", Command())
    else
        button:SetScript("PostClick", function(_, _, down)
            if not down and not InCombatLockdown() and ToggleClickBindingFrame then ToggleClickBindingFrame() end
        end)
    end
    W.Tooltip(button, "Opens the game's own click casting: spells and macros on mouse buttons over unit frames.")
    CF.Layout.Register(KEY, {
        frame = button, label = "Click casting button", default = DEFAULT,
        active = function() return f.active and f:Opt("where") == "own" end,
        preview = function(on) preview = on; Update(f) end,
    })
    W.OnSkinChanged(function() if button then Style() end end)
end

CF:NewFeature("bars", {
    key = "clickCast", page = "library", group = "Click casting",
    label = "Click casting button",
    tip = "The game can cast spells and macros when you click a unit frame. This button opens its window for that. It's hidden in combat.",
    options = {
        { key = "where", kind = "choice", label = "Where", default = "windows",
            choices = { { "windows", "By the spellbook and macros" }, { "own", "Its own place (/cf move)" } } },
        { kind = "button", label = "Show what's bound", width = 150, click = OpenList },
    },
    events = {
        ADDON_LOADED = function(f) HookWindows(f) end,      -- both windows load when first opened
        PLAYER_REGEN_DISABLED = function()      -- just before it can't be hidden any more
            if ticker then ticker:Cancel(); ticker = nil end
            if button and not InCombatLockdown() then button:Hide() end
        end,
        PLAYER_REGEN_ENABLED = function(f) Update(f) end,
    },
    Enable = function(f)
        if not (C_ClickBindings and (Command() or ToggleClickBindingFrame)) then return end
        CF.AfterCombat("bars.clickCast.make", function()
            if not button then Make(f) end
            HookWindows(f)
            Update(f)
        end)
    end,
    Changed = Update,
    Disable = function(f) ticker = nil; Update(f) end,
})
