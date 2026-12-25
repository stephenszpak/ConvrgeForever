-- Interface: minimap buttons, the game's windows and settings.
-- Frame, function and setting names were checked against the 1.60.1 client.

local _, CF = ...
local W, D, Plain = CF.W, CF.Display, CF.Plain
local M = CF.modules.ui

local function Say(msg) CF.Print(msg, "Interface") end

-- True once you're in the world: a message about something you just clicked is fine
-- then, but not at every login.
local inWorld = false

---------------------------------------------------------------------------
-- Minimap buttons: other addons' buttons, kept in a drawer
---------------------------------------------------------------------------
local OWN_BUTTON = "ConvrgeForeverMinimapButton"
local CELL, COLUMNS = 34, 5
local SQUARE = 24

local drawer, opener
local taken, order = {}, {}     -- [button] = where it was, and the buttons in the order they came
local busy = false              -- we're the ones moving a button

-- EllesmereUI's minimap has its own group for these buttons.
local function EllesmereMinimap() return CF.AddOnLoaded("EllesmereUIMinimap") end

local function Lib()
    local ok, lib = pcall(function() return LibStub and LibStub("LibDBIcon-1.0", true) end)
    return ok and type(lib) == "table" and lib or nil
end

local function Points(frame, skip)
    local list = {}
    for i = 1, frame:GetNumPoints() do
        local p = { frame:GetPoint(i) }
        if p[1] and p[2] ~= skip then list[#list + 1] = p end
    end
    return list
end

local function SetPoints(frame, list, scale)
    frame:ClearAllPoints()
    for _, p in ipairs(list) do frame:SetPoint(p[1], p[2], p[3], (p[4] or 0) * (scale or 1), (p[5] or 0) * (scale or 1)) end
end

-- Pins on the map have numbered names, and the game's own frames secure ones.
local function LooksLikeButton(b)
    if (b.IsForbidden and b:IsForbidden()) or (b.IsProtected and b:IsProtected()) then return false end
    local name = b:GetName()
    if type(name) ~= "string" or name:find("%d$") or name:find("Pin") or name:find("^ConvrgeForever") or name:find("^EllesmereUI") then
        return false
    end
    if issecurevariable and issecurevariable(_G, name) then return false end
    local w, h = b:GetSize()
    if w < 16 or h < 16 or w > 50 or h > 50 then return false end
    return b:IsObjectType("Button") or (b:GetScript("OnMouseUp") or b:GetScript("OnMouseDown")) and true or false
end

local function Found(f)
    local list, seen = {}, {}
    local function Add(b)
        if b and not seen[b] and b ~= opener then seen[b] = true; list[#list + 1] = b end
    end
    local lib = Lib()
    if lib and lib.GetButtonList and lib.GetMinimapButton then
        for _, name in ipairs(lib:GetButtonList()) do
            local b = lib:GetMinimapButton(name)
            if b and not (b.IsProtected and b:IsProtected()) then Add(b) end
        end
    end
    for _, parent in pairs({ Minimap or false, MinimapBackdrop or false, MinimapCluster or false }) do
        if parent then
            for _, b in ipairs({ parent:GetChildren() }) do
                if LooksLikeButton(b) then Add(b) end
            end
        end
    end
    if f:Opt("own") then Add(_G[OWN_BUTTON]) end
    return list
end

-- The ones their own addon wants seen.
local function Wanted()
    local list = {}
    for _, b in ipairs(order) do if b:IsShown() then list[#list + 1] = b end end
    return list
end

local function PlaceButton(b, i)
    local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
    b:ClearAllPoints()
    b:SetPoint("CENTER", drawer, "TOPLEFT", 6 + CELL * (column + 0.5), -(6 + CELL * (row + 0.5)))
end

local function ArrangeDrawer()
    local list = Wanted()
    busy = true
    for i, b in ipairs(list) do PlaceButton(b, i) end
    busy = false
    local columns = math.max(1, math.min(COLUMNS, #list))
    drawer:SetSize(columns * CELL + 12, math.max(1, math.ceil(#list / COLUMNS)) * CELL + 12)
    opener:SetShown(#list > 0)
    if #list == 0 then drawer:Hide() end
end

local function Take(f, b)
    local home = { parent = b:GetParent(), points = Points(b), strata = b:GetFrameStrata(), level = b:GetFrameLevel(),
        alpha = b:GetAlpha(), drag = b:GetScript("OnDragStart") }
    taken[b] = home
    order[#order + 1] = b
    busy = true
    b:SetParent(drawer)
    b:SetFrameStrata(drawer:GetFrameStrata())
    b:SetFrameLevel(drawer:GetFrameLevel() + 5)
    b:SetAlpha(1)
    b:SetScript("OnDragStart", nil)     -- dragging it would change its place on the map
    busy = false
    -- Its addon may place it again: that's where it goes back to, but for now it stays here.
    f:Hook(b, "SetPoint", function()
        if busy or not taken[b] then return end
        taken[b].points = Points(b, drawer)
        ArrangeDrawer()
    end)
end

local function GiveBack(b)
    local home = taken[b]
    taken[b] = nil
    for i, o in ipairs(order) do if o == b then table.remove(order, i) break end end
    if b:GetParent() ~= drawer then return end      -- someone else has it now
    busy = true
    b:SetParent(home.parent)
    b:SetFrameStrata(home.strata)
    b:SetFrameLevel(home.level)
    b:SetAlpha(home.alpha)
    b:SetScript("OnDragStart", home.drag)
    SetPoints(b, home.points)
    busy = false
end

local function Collect(f)
    if EllesmereMinimap() then return end
    for _, b in ipairs(Found(f)) do if not taken[b] then Take(f, b) end end
    ArrangeDrawer()
end

-- Buttons turn up a while after their addon loads.
local function CollectSoon(f)
    if f.soon then return end
    f.soon = true
    f:After(1, function() f.soon = nil; Collect(f) end)
end

local SIDES = {
    LEFT = { "TOPRIGHT", "TOPLEFT", -4, 0 }, RIGHT = { "TOPLEFT", "TOPRIGHT", 4, 0 },
    DOWN = { "TOPRIGHT", "BOTTOMRIGHT", 0, -4 }, UP = { "BOTTOMRIGHT", "TOPRIGHT", 0, 4 },
}

local function PlaceOpener(f)
    local a, r = math.rad(f:Opt("angle")), Minimap:GetWidth() / 2 + 5
    opener:ClearAllPoints()
    opener:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
    local s = SIDES[f:Opt("side")] or SIDES.LEFT
    drawer:ClearAllPoints()
    drawer:SetPoint(s[1], opener, s[2], s[3], s[4])
end

local function RestyleDrawer()
    local look = D.Look()
    D.Paint(drawer, look)
    D.Paint(opener, look)
    for _, t in ipairs(opener.dots) do t:SetColorTexture(look.accent[1], look.accent[2], look.accent[3], 1) end
end

local function MakeDrawer(f)
    drawer = CreateFrame("Frame", "ConvrgeForeverDrawer", UIParent, "BackdropTemplate")
    drawer:SetFrameStrata("HIGH")
    drawer:SetClampedToScreen(true)
    drawer:EnableMouse(true)
    drawer:Hide()
    drawer:SetScript("OnShow", function(self) self.left = f:Opt("seconds") end)
    drawer:SetScript("OnUpdate", function(self, elapsed)
        if f:Opt("seconds") <= 0 then return end
        if self:IsMouseOver() or opener:IsMouseOver() then
            self.left = f:Opt("seconds")
            return
        end
        self.left = self.left - elapsed
        if self.left <= 0 then self:Hide() end
    end)

    opener = CreateFrame("Button", "ConvrgeForeverDrawerButton", Minimap, "BackdropTemplate")
    opener:SetSize(SQUARE, SQUARE)
    opener:SetFrameStrata("MEDIUM")
    opener:SetFrameLevel(9)
    opener.dots = {}
    for i = 0, 3 do
        local t = opener:CreateTexture(nil, "ARTWORK")
        t:SetSize(5, 5)
        t:SetPoint("CENTER", i % 2 == 0 and -4 or 4, i < 2 and 4 or -4)
        opener.dots[i + 1] = t
    end
    opener:RegisterForDrag("LeftButton")
    opener:SetScript("OnClick", function()
        ArrangeDrawer()
        drawer:SetShown(not drawer:IsShown())
    end)
    opener:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local s = Minimap:GetEffectiveScale()
            f.db.angle = math.floor(math.deg(math.atan2(cy / s - my, cx / s - mx)) + 0.5) % 360
            PlaceOpener(f)
        end)
    end)
    opener:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    opener:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Minimap buttons")
        GameTooltip:AddLine(("Click: %d in here"):format(#Wanted()), 0.8, 0.8, 0.8)
        GameTooltip:AddLine("Drag: move", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    opener:SetScript("OnLeave", GameTooltip_Hide)
    W.OnSkinChanged(RestyleDrawer)
    RestyleDrawer()
end

CF:NewFeature("ui", {
    key = "minimapButtons", label = "Tidy minimap buttons", page = "windows", group = "Minimap",
    tip = "Puts other addons' minimap buttons in a small drawer, opened with one button. The game's own buttons stay put. "
        .. "Does nothing with EllesmereUI's minimap, which groups them itself.",
    options = {
        { key = "side", label = "Opens to the", kind = "choice", default = "LEFT",
          choices = { { "LEFT", "Left" }, { "RIGHT", "Right" }, { "DOWN", "Bottom" }, { "UP", "Top" } } },
        { key = "seconds", label = "Close after, seconds", kind = "stepper", min = 0, max = 30, step = 1, big = 5, default = 3 },
        { kind = "note", label = "Counted from when the mouse leaves it. 0 keeps it open until you click again." },
        { key = "own", label = "Our own button too", default = false },
        { key = "angle", label = "Place around the minimap", kind = "stepper", min = 0, max = 359, step = 5, big = 45, default = 225 },
    },
    events = { PLAYER_ENTERING_WORLD = CollectSoon, ADDON_LOADED = CollectSoon },
    Enable = function(f)
        f.soon = nil
        if not Minimap then return end
        if EllesmereMinimap() then
            if inWorld then Say("EllesmereUI's minimap already groups these buttons, so this has nothing to do.") end
            return
        end
        if not drawer then MakeDrawer(f) end
        PlaceOpener(f)
        Collect(f)
        local lib = Lib()
        if lib and lib.RegisterCallback and not f.listening then
            f.listening = true
            pcall(lib.RegisterCallback, f, "LibDBIcon_IconCreated", function() if f.active then CollectSoon(f) end end)
        end
    end,
    Changed = function(f, option)
        if not drawer or EllesmereMinimap() then return end
        local own = _G[OWN_BUTTON]
        if option == "own" and own and taken[own] and not f:Opt("own") then GiveBack(own) end
        PlaceOpener(f)
        Collect(f)
    end,
    Disable = function()
        if not drawer then return end
        for i = #order, 1, -1 do GiveBack(order[i]) end
        drawer:Hide()
        opener:Hide()
    end,
})

---------------------------------------------------------------------------
-- The game's windows: move and resize
---------------------------------------------------------------------------
-- The game places most of these itself each time one opens. We let it, and then put
-- the window where you left it: nothing of the game's is replaced or written to.
-- Never in combat, when some of them are protected; they're placed when it ends.
--
-- Left out: settings, shop, Edit Mode and the game menu (they hold protected buttons),
-- and the loot window, which Edit Mode moves.
--
-- noScale: a map, whose pins would be worked out again by our code. sized: the game
-- sets its scale itself, each time. bag: one bag's window.
local WINDOWS = {
    CharacterFrame = {}, PlayerSpellsFrame = {}, ProfessionsBookFrame = {}, ProfessionsFrame = {},
    WorldMapFrame = { noScale = true }, FlightMapFrame = { noScale = true }, TaxiFrame = {}, QuestLogPopupDetailFrame = {},
    FriendsFrame = {}, SocialUIFrame = {}, CommunitiesFrame = {}, RaidParentFrame = {},
    LFGParentFrame = {}, PVEFrame = {}, LegacySystemFrame = {},
    AchievementFrame = { header = true }, CollectionsJournal = {}, EncounterJournal = {}, TransmogFrame = {},
    MerchantFrame = {}, MailFrame = {}, OpenMailFrame = {}, AuctionHouseFrame = {}, BankFrame = {}, GuildBankFrame = {},
    TradeFrame = {}, GossipFrame = {}, QuestFrame = {}, ClassTrainerFrame = {}, PetStableFrame = {}, ItemTextFrame = {},
    TabardFrame = {}, PetitionFrame = {}, GuildRegistrarFrame = {}, InspectFrame = {}, DressUpFrame = {},
    ItemSocketingFrame = {}, MacroFrame = {}, CooldownViewerSettings = {}, HelpFrame = {}, AddonList = {}, TimeManagerFrame = {},
    ContainerFrameCombinedBags = { sized = true },
}
for i = 1, 7 do WINDOWS["ContainerFrame" .. i] = { sized = true, bag = true } end

local MIN_SCALE, MAX_SCALE = 0.5, 2
local windows = {}      -- [frame] = { name, handle, home, and the game's own points, pointScale, scale }
local moving = false    -- we're the ones moving a window
local dragged           -- { frame, dx, dy }

-- EllesmereUI's Shifter moves the same windows, and the Gamepad UI docks them.
local function WindowsTaken()
    local E = EllesmereUIDB
    if CF.AddOnLoaded("EllesmereUIQoL") and type(E) == "table" and E.shifterEnabled then return "shifter" end
    if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return "gamepad" end
end

local function Places()
    M.db.windows = M.db.windows or {}
    return M.db.windows
end

-- Bag windows are handed out in the order bags are opened, so they go by the bag.
local function PlaceKey(frame, w)
    if not WINDOWS[w.name].bag then return w.name end
    local id = frame.GetBagID and Plain(frame:GetBagID())
    return id and "Bag" .. id
end

local function Saved(frame, w)
    local key = PlaceKey(frame, w)
    return key and M.db.windows and M.db.windows[key]
end

local function Maximized(frame) return frame.IsMaximized and frame:IsMaximized() and true or false end

-- Puts a window where it was left. x and y are its top left corner from the
-- screen's, in screen units, so they hold at any size.
local function PlaceWindow(f, frame)
    local w = windows[frame]
    if not f.active or moving or not Saved(frame, w) or WindowsTaken() then return end
    CF.AfterCombat("ui.window." .. w.name, function()
        local p = Saved(frame, w)
        if not f.active or not p or Maximized(frame) then return end
        local s = WINDOWS[w.name].noScale and frame:GetScale() or p.scale or w.scale or frame:GetScale()
        moving, w.home = true, false
        frame:SetScale(s)
        local unit = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
        local x = math.max(80 - frame:GetWidth() * unit, math.min(sw - 80, p.x))      -- some of its title always stays in reach
        local y = math.max(40 - sh, math.min(0, p.y))
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x / unit, y / unit)
        moving = false
    end)
end

-- Remembers where the game puts it, for when it's put back, and the scale it had in mind.
local function NoteHome(frame, w)
    w.points, w.pointScale = Points(frame), WINDOWS[w.name].sized and w.scale or frame:GetScale()
    w.home = true
end

local function Corner(frame)
    local s = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, top = frame:GetLeft(), frame:GetTop()
    if not left or not top then return nil end
    return left * s, top * s - UIParent:GetHeight()
end

local function SavePlace(frame, x, y, scale)
    local w = windows[frame]
    local key = PlaceKey(frame, w)
    if not key then return end
    local p = Places()[key] or {}
    p.x, p.y, p.scale = math.floor(x + 0.5), math.floor(y + 0.5), scale or p.scale
    Places()[key] = p
end

-- Back to where the game has it, leaving what's saved alone.
local function SendHome(frame)
    local w = windows[frame]
    CF.AfterCombat("ui.window." .. w.name, function()
        if Maximized(frame) then return end
        moving = true
        local scale = w.scale or frame:GetScale()
        frame:SetScale(scale)
        if w.points and #w.points > 0 then SetPoints(frame, w.points, (w.pointScale or scale) / scale) end
        moving, w.home = false, true
    end)
end

local function ResetWindow(frame)
    local w = windows[frame]
    local key = PlaceKey(frame, w)
    if not key or not Places()[key] then return end
    Places()[key] = nil
    SendHome(frame)
end

local function StopDrag()
    if not dragged then return end
    local frame = dragged.frame
    dragged = nil
    windows[frame].handle:SetScript("OnUpdate", nil)
end

local function CursorAt()
    local x, y = GetCursorPosition()
    local s = UIParent:GetEffectiveScale()
    return x / s, y / s
end

local function StartDrag(f, frame)
    if InCombatLockdown() or Maximized(frame) or WindowsTaken() then return end
    local x, y = Corner(frame)
    if not x then return end
    local cx, cy = CursorAt()
    dragged = { frame = frame, dx = x - cx, dy = y - cy }
    windows[frame].handle:SetScript("OnUpdate", function()
        if InCombatLockdown() then return StopDrag() end
        local nx, ny = CursorAt()
        if nx == cx and ny == cy then return end        -- a click on the title isn't a move
        cx, cy = nx, ny
        SavePlace(frame, nx + dragged.dx, ny + dragged.dy)
        PlaceWindow(f, frame)
    end)
end

local function Resize(f, frame, delta)
    if InCombatLockdown() or Maximized(frame) or WindowsTaken() then return end
    if WINDOWS[windows[frame].name].noScale then return end
    local x, y = Corner(frame)
    if not x then return end
    local s = math.floor((frame:GetScale() + delta * 0.05) * 20 + 0.5) / 20
    SavePlace(frame, x, y, math.max(MIN_SCALE, math.min(MAX_SCALE, s)))
    PlaceWindow(f, frame)
end

-- An unseen strip over the title, clear of the portrait and the buttons in the corner.
local function MakeHandle(f, frame)
    local def, host = WINDOWS[windows[frame].name], frame.BorderFrame or frame
    local title = host.TitleContainer
    local h = CreateFrame("Frame", nil, host)
    if def.header and frame.Header then
        h:SetSize(260, 44)
        h:SetPoint("TOP", frame.Header, "TOP", 0, -20)
    else
        h:SetPoint("TOPLEFT", host, "TOPLEFT", 60, 0)
        h:SetPoint("TOPRIGHT", host, "TOPRIGHT", -50, 0)
        h:SetHeight(24)
    end
    h:SetFrameLevel((title and title:GetFrameLevel() or host:GetFrameLevel() + 510) + 1)
    h:EnableMouse(true)
    h:EnableMouseWheel(true)
    h:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then StartDrag(f, frame) end
    end)
    h:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then StopDrag()
        elseif button == "RightButton" and IsControlKeyDown() and not InCombatLockdown() then ResetWindow(frame) end
    end)
    h:SetScript("OnHide", StopDrag)
    h:SetScript("OnMouseWheel", function(_, delta) if IsControlKeyDown() then Resize(f, frame, delta) end end)
    return h
end

local function Adopt(f, name)
    local frame = _G[name]
    if type(frame) ~= "table" or not frame.HookScript or (frame.IsForbidden and frame:IsForbidden()) then return end
    local w = windows[frame]
    if not w then
        w = { name = name, scale = frame:GetScale() }
        windows[frame] = w
        w.handle = MakeHandle(f, frame)
        frame:HookScript("OnShow", function() PlaceWindow(f, frame) end)
        NoteHome(frame, w)
        f:Hook(frame, "SetPoint", function()
            if moving then return end
            NoteHome(frame, w)
            PlaceWindow(f, frame)
        end)
        f:Hook(frame, "SetScale", function(_, _, scale)
            if moving then return end
            w.scale = Plain(scale) or w.scale
            PlaceWindow(f, frame)
        end)
    end
    w.handle:SetShown(not WindowsTaken())
    PlaceWindow(f, frame)
end

-- Handles are made out of combat: some of these windows are protected then.
local function AdoptAll(f)
    CF.AfterCombat("ui.windows", function()
        if not f.active then return end
        for name in pairs(WINDOWS) do Adopt(f, name) end
    end)
end

CF:NewFeature("ui", {
    key = "moveWindows", label = "Move the game's windows", page = "windows", group = "Game windows",
    tip = "Drag the character, spellbook, map, friends, vendor, mail, auction, bag and other windows by their title. "
        .. "They open where you left them. Not in combat. Stands aside for EllesmereUI's Shifter and for the Gamepad UI.",
    options = {
        { kind = "note", label = "Ctrl and mouse wheel on the title: bigger or smaller (not the maps)." },
        { kind = "note", label = "Ctrl and right-click on the title: put that window back." },
        { kind = "button", label = "Put all windows back", width = 170, click = function(f)
            if not M.db.windows or not next(M.db.windows) then return Say("No window has been moved.") end
            W.Confirm("Put every game window back to its own place and size?", "Put back", function()
                M.db.windows = nil
                for frame in pairs(windows) do SendHome(frame) end
            end)
        end },
    },
    events = {
        PLAYER_ENTERING_WORLD = AdoptAll,
        ADDON_LOADED = AdoptAll,        -- many windows are loaded the first time you open them
        PLAYER_REGEN_DISABLED = StopDrag,
    },
    Enable = function(f)
        local by = WindowsTaken()
        if by and inWorld then
            Say(by == "shifter" and "EllesmereUI's Shifter already moves these windows, so this stands aside."
                or "The Gamepad UI places windows itself, so this stands aside.")
        end
        -- Where the game has put them since this was last on.
        for frame, w in pairs(windows) do
            if w.home and not Maximized(frame) then
                w.scale = frame:GetScale()
                NoteHome(frame, w)
            end
        end
        AdoptAll(f)
    end,
    Disable = function()
        StopDrag()
        for frame, w in pairs(windows) do
            w.handle:Hide()
            if Saved(frame, w) then SendHome(frame) end
        end
    end,
})

---------------------------------------------------------------------------
-- Console settings (CVars)
---------------------------------------------------------------------------
-- What you change here is your choice and stays when this is switched off. The value
-- from before the first change is kept in db.cvarBefore[name], to go back to.
local C = {}        -- the window's workings
local cvarFrame

local function CVarInfo(name)
    local fn = C_CVar and C_CVar.GetCVarInfo or GetCVarInfo
    if not fn then return nil end
    local ok, value, default, account, character, locked, secure, readOnly = pcall(fn, name)
    if not ok or Plain(value) == nil then return nil end
    return { name = name, value = tostring(value), default = tostring(Plain(default) or ""), account = account, character = character,
        locked = locked or readOnly, secure = secure }
end

-- Why it can't be changed right now, or nil.
local function Blocked(info)
    if info.locked then return "The game doesn't let this one be changed." end
    if info.secure and InCombatLockdown() then return "This one can't be changed in combat." end
end

function C.All()
    if C.list then return C.list end
    local get = ConsoleGetAllCommands or C_Console and C_Console.GetAllCommands
    local kind = Enum and Enum.ConsoleCommandType and Enum.ConsoleCommandType.Cvar or 0
    local list, seen = {}, {}
    for _, c in ipairs(get and get() or {}) do
        if c.commandType == kind and c.command and not seen[c.command:lower()] then
            seen[c.command:lower()] = true
            list[#list + 1] = { name = c.command, help = c.help or "", find = (c.command .. " " .. (c.help or "")):lower() }
        end
    end
    table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
    if #list > 0 then C.list = list end
    return list
end

local function Pins() M.db.cvarPins = M.db.cvarPins or {}; return M.db.cvarPins end
local function Before() M.db.cvarBefore = M.db.cvarBefore or {}; return M.db.cvarBefore end

-- The settings to list: pinned first. show is "all", "changed" (not at its default) or "mine".
function C.Find(text, show)
    local words, pinned, rest = {}, {}, {}
    for word in (text or ""):lower():gmatch("%S+") do words[#words + 1] = word end
    local pins, mine = Pins(), Before()
    for _, c in ipairs(C.All()) do
        local fits = true
        for _, word in ipairs(words) do if not c.find:find(word, 1, true) then fits = false break end end
        if fits and show == "mine" and mine[c.name] == nil then fits = false end
        local info = fits and CVarInfo(c.name)
        if info and show == "changed" and info.value == info.default then info = nil end
        if info then
            info.help = c.help
            table.insert(pins[c.name] and pinned or rest, info)
        end
    end
    for _, info in ipairs(rest) do pinned[#pinned + 1] = info end
    return pinned
end

-- Changes a setting and says so. Returns true when the game took it.
function C.Set(name, value)
    local info = CVarInfo(name)
    if not info then return false end
    local why = Blocked(info)
    if why then Say(why); return false end
    if value == info.value then return true end
    pcall(C_CVar and C_CVar.SetCVar or SetCVar, name, value)
    local now = CVarInfo(name)
    if not now or now.value == info.value then
        Say(("The game didn't take %s for %s."):format(value, name))
        return false
    end
    local before = Before()
    if before[name] == nil then before[name] = info.value elseif before[name] == now.value then before[name] = nil end
    Say(("%s: %s is now %s (default %s)."):format(name, info.value, now.value, now.default == "" and "empty" or now.default))
    return true
end

function C.Refresh()
    local f = cvarFrame
    if not f or not f:IsShown() then return end
    local pins, data = Pins(), {}
    for _, info in ipairs(C.Find(f.search:GetText(), f.show)) do
        local changed, item = info.value ~= info.default, nil
        item = {
            cols = { (pins[info.name] and "* " or "") .. info.name, info.value, info.default,
                info.locked and "read-only" or info.secure and "protected" or "" },
            mark = info.name == f.picked, onClick = function() C.Pick(info.name) end,
            tip = function(tt)
                tt:SetText(info.name, 1, 1, 1)
                if info.help ~= "" then tt:AddLine(info.help, 0.8, 0.8, 0.8, true) end
            end,
        }
        if changed then item.r, item.g, item.b = 1, 0.82, 0.3 end
        data[#data + 1] = item
    end
    f.list:SetData(data, #C.All() == 0 and "The game gave no list of its settings." or "Nothing found")
    C.Detail()
end

function C.Pick(name)
    cvarFrame.picked = name
    local info = CVarInfo(name)
    cvarFrame.value:SetText(info and info.value or "")
    C.Refresh()
end

function C.Detail()
    local f = cvarFrame
    local info = f.picked and CVarInfo(f.picked)
    for _, w in ipairs({ f.value, f.set, f.default, f.undo, f.pin }) do w:SetShown(info and true or false) end
    if not info then
        f.name:SetText("Click a setting to change it")
        f.help:SetText("")
        return
    end
    local help = ""
    for _, c in ipairs(C.All()) do if c.name == info.name then help = c.help end end
    local kept = info.account and "Kept with your account." or info.character and "Kept with your character." or "Kept on this computer."
    f.name:SetText(info.name)
    f.help:SetText((help ~= "" and help .. " " or "") .. kept .. " " .. W.C(W.YELLOW, Blocked(info) or ""))
    local free = not Blocked(info)
    f.set:SetAlpha(free and 1 or 0.4)
    f.default:SetAlpha(free and info.value ~= info.default and 1 or 0.4)
    f.undo:SetAlpha(free and Before()[info.name] ~= nil and 1 or 0.4)
    f.pin.text:SetText(Pins()[info.name] and "Unpin" or "Pin")
end

function C.Build()
    local f = CreateFrame("Frame", "ConvrgeForeverCVars", UIParent, "BackdropTemplate")
    f:SetSize(680, 520)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverCVars")
    f:Hide()
    f.show = "all"
    local title = W.Text(f, 14, 1, 1, 1)
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Console settings")
    f.close = W.Button(f, "x", 22, 22, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)

    f.search = W.EditBox(f, 230, "Search names and descriptions", function() C.Refresh() end)
    f.search:SetPoint("TOPLEFT", 14, -40)
    f.filter = W.Choice(f, "Show", { { "all", "All" }, { "changed", "Not at default" }, { "mine", "Changed here" } },
        function() return f.show end, function(v) f.show = v; f.list.offset = 0; C.Refresh() end)
    f.filter:SetPoint("LEFT", f.search, "RIGHT", 16, 0)

    local columns = { { 280, "LEFT", flex = true }, { 120, "LEFT" }, { 120, "LEFT" }, { 70, "LEFT" } }
    local header = W.ListHeader(f, columns, { "Setting", "Now", "Default", "" })
    header:SetPoint("TOPLEFT", 14, -74)
    header:SetPoint("TOPRIGHT", -14, -74)
    f.list = W.List(f, columns, 20, 15)
    f.list:SetPoint("TOPLEFT", 14, -94)
    f.list:SetPoint("BOTTOMRIGHT", -14, 104)

    f.name = W.AccentText(f, 13)
    f.name:SetPoint("BOTTOMLEFT", 14, 80)
    f.help = W.Text(f, 11, 0.7, 0.7, 0.7)
    W.Span(f.help, f, 14, 44, "BOTTOM", 14)
    f.help:SetHeight(30)
    f.value = W.EditBox(f, 200, "", nil)
    f.value:SetPoint("BOTTOMLEFT", 14, 12)
    local function Set(value) if value and C.Set(f.picked, value) then C.Pick(f.picked) end end
    f.value:SetScript("OnEnterPressed", function(self) self:ClearFocus(); Set(self:GetText()) end)
    f.set = W.Button(f, "Change", 80, 24, function() f.value:ClearFocus(); Set(f.value:GetText()) end)
    f.set:SetPoint("LEFT", f.value, "RIGHT", 8, 0)
    f.default = W.Button(f, "Default", 80, 24, function()
        local info = CVarInfo(f.picked)
        Set(info and info.default)
    end)
    f.default:SetPoint("LEFT", f.set, "RIGHT", 8, 0)
    f.undo = W.Button(f, "As before", 80, 24, function() Set(Before()[f.picked]) end)
    f.undo:SetPoint("LEFT", f.default, "RIGHT", 8, 0)
    W.Tooltip(f.undo, "The value it had before you first changed it here.")
    f.pin = W.Button(f, "Pin", 70, 24, function()
        Pins()[f.picked] = not Pins()[f.picked] and true or nil
        C.Refresh()
    end)
    f.pin:SetPoint("LEFT", f.undo, "RIGHT", 8, 0)
    W.Tooltip(f.pin, "Pinned settings are always at the top.")
    f:SetScript("OnShow", C.Refresh)
    cvarFrame = f
    W.ApplySkin(f)
end

function C.Open()
    if not cvarFrame then C.Build() end
    cvarFrame:Show()
    cvarFrame:Raise()
end
CF.OpenCVars = C.Open       -- for the tests, and anything that wants to open it

local function CVarsChanged(f)
    if not (cvarFrame and cvarFrame:IsShown()) or f.soon then return end
    f.soon = true
    f:After(0.2, function() f.soon = nil; C.Refresh() end)
end

CF:NewFeature("ui", {
    key = "cvars", label = "Console settings window", page = "windows", group = "Game settings",
    tip = "Every hidden setting the game has (its CVars), with a search, the default, and pins for the ones you use. "
        .. "What you change stays changed.",
    options = {
        { kind = "button", label = "Open", width = 100, click = function(f) if f.active then C.Open() end end,
          when = function(f) return f.active end },
    },
    events = {
        CVAR_UPDATE = CVarsChanged,
        PLAYER_REGEN_DISABLED = CVarsChanged,       -- what's protected can't be changed now, and can again after
        PLAYER_REGEN_ENABLED = CVarsChanged,
    },
    Enable = function(f) f.soon = nil end,
    Disable = function() if cvarFrame then cvarFrame:Hide() end end,
})

---------------------------------------------------------------------------
-- HDR
---------------------------------------------------------------------------
-- The game has these settings but no page for them. The player's own values are kept
-- in db.cvars.hdr while we hold them, like the Everyday module does.
local HDR = { "HDROutput", "HDRFactor", "useHDRBrightness", "HDRBrightness", "useHDRPeakBrightness", "HDRPeakBrightness" }

local function HDRWanted(f)
    local want = { HDROutput = "1", HDRFactor = ("%.2f"):format(f:Opt("factor") / 100) }
    if f:Opt("ownBrightness") then want.useHDRBrightness, want.HDRBrightness = "1", tostring(f:Opt("brightness")) end
    if f:Opt("ownPeak") then want.useHDRPeakBrightness, want.HDRPeakBrightness = "1", tostring(f:Opt("peak")) end
    return want
end

local function ApplyHDR(f)
    CF.AfterCombat("ui.hdr", function()
        local want = f.active and HDRWanted(f) or {}
        M.db.cvars = M.db.cvars or {}
        local mine = M.db.cvars.hdr or {}
        for _, name in ipairs(HDR) do
            local now = GetCVar(name)
            if now ~= nil then
                if want[name] then
                    if mine[name] == nil then mine[name] = now end
                    if tonumber(now) ~= tonumber(want[name]) then SetCVar(name, want[name]) end
                elseif mine[name] ~= nil then
                    SetCVar(name, mine[name])
                    mine[name] = nil
                end
            end
        end
        M.db.cvars.hdr = next(mine) and mine or nil
    end)
end

CF:NewFeature("ui", {
    key = "hdr", label = "HDR", page = "windows", group = "Game settings",
    tip = "Brighter highlights and deeper colors, for a screen that can do HDR with HDR switched on in your computer's display settings. "
        .. "Switched off, your own settings come back.",
    options = {
        { key = "factor", label = "Highlights, % of normal white", kind = "stepper", min = 100, max = 1000, step = 10, big = 50, default = 200,
          tip = "Never more than your screen can show." },
        { key = "ownBrightness", label = "Set the brightness myself", default = false, tip = "Otherwise it's taken from your screen." },
        { key = "brightness", label = "Brightness, nits", kind = "stepper", min = 80, max = 500, step = 1, big = 10, default = 203,
          when = function(f) return f:Opt("ownBrightness") end },
        { key = "ownPeak", label = "Set my screen's peak brightness myself", default = false, tip = "For a screen that reports it wrong." },
        { key = "peak", label = "Peak, nits", kind = "stepper", min = 200, max = 4000, step = 50, big = 200, default = 400,
          when = function(f) return f:Opt("ownPeak") end },
        { kind = "note", label = "No difference? The graphics may need a restart." },
        { kind = "button", label = "Restart graphics", width = 130, tip = "The screen goes black for a moment.",
          click = function() if RestartGx and not InCombatLockdown() then RestartGx() end end },
        { kind = "button", label = "What's in use now?", width = 150, click = function()
            if GetCVar("HDROutput") == nil then return Say("This client has no HDR settings.") end
            local function Own(use, name) return GetCVar(use) == "1" and GetCVar(name) .. " nits" or "from your screen" end
            Say(("HDR is %s. Highlights %d%%, brightness %s, peak %s."):format(GetCVar("HDROutput") == "1" and "on" or "off",
                (tonumber(GetCVar("HDRFactor")) or 0) * 100, Own("useHDRBrightness", "HDRBrightness"),
                Own("useHDRPeakBrightness", "HDRPeakBrightness")))
        end },
    },
    Enable = ApplyHDR, Changed = ApplyHDR, Disable = ApplyHDR,
})

---------------------------------------------------------------------------
-- Game menu button
---------------------------------------------------------------------------
-- The menu makes its buttons anew each time it opens, log out among them, from a pool
-- and a layout we keep out of. Ours belongs to the screen and only hangs below the menu.
local menuButton

local function PlaceMenuButton(f)
    if not (f.active and GameMenuFrame and GameMenuFrame:IsShown()) then return menuButton:Hide() end
    -- The Gamepad UI has its button hints under the menu.
    local above = InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled()
    menuButton:SetScale(GameMenuFrame:GetEffectiveScale() / UIParent:GetEffectiveScale())
    menuButton:ClearAllPoints()
    menuButton:SetPoint(above and "BOTTOM" or "TOP", GameMenuFrame, above and "TOP" or "BOTTOM", 0, above and 16 or -4)
    menuButton:Show()
end

CF:NewFeature("ui", {
    key = "gameMenu", label = "Button on the game menu", page = "windows", group = "Game settings",
    tip = "Opens this window from the Escape menu. It sits just below the menu.",
    Enable = function(f)
        if not GameMenuFrame then return end
        if not menuButton then
            local ok, b = pcall(CreateFrame, "Button", "ConvrgeForeverMenuButton", UIParent, "MainMenuFrameButtonTemplate")
            if ok and b then
                b:SetText("ConvrgeForever")
                b:SetSize(200, 36)
            else
                b = W.Button(UIParent, "ConvrgeForever", 200, 30)
            end
            menuButton = b
            b:SetFrameStrata("DIALOG")
            b:SetScript("OnClick", function()
                -- Closing the menu is the game's to do in combat.
                if InCombatLockdown() then return Say("Not in combat. /cf works, though.") end
                HideUIPanel(GameMenuFrame)
                CF.Open("home", "home")
            end)
            local function Skin() if W.EUI() and W.skin.Button then pcall(W.skin.Button, b) end end
            W.OnSkinChanged(Skin)
            Skin()
            GameMenuFrame:HookScript("OnShow", function() PlaceMenuButton(f) end)
            GameMenuFrame:HookScript("OnHide", function() b:Hide() end)
        end
        PlaceMenuButton(f)
    end,
    Disable = function() if menuButton then menuButton:Hide() end end,
})

---------------------------------------------------------------------------
-- Switched off by a new profile, or with the whole module: nothing told the
-- features, so what HDR left behind is put back here.
CF.On("PLAYER_ENTERING_WORLD", function()
    inWorld = true
    local hdr = CF:Feature("ui", "hdr")
    if M.db and M.db.cvars and M.db.cvars.hdr and not hdr.active then ApplyHDR(hdr) end
end)
