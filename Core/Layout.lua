-- Layout: one place to move everything we draw on the game screen (/cf move).
--
-- A module registers each thing it draws once its settings are loaded:
--
--   CF.Layout.Register("gold.widget", {
--       frame, label
--       default   { point, relPoint, x, y } on UIParent
--       get, set  read / store the saved position in that same form (nil = default).
--                 Left out, it's kept in db.layout.points[key].
--       place     true: put it there now, and again whenever it moves (else the
--                 module placed it itself and only edits here move it)
--       fixedSize true: it can't be scaled here (it has its own size settings)
--       edge      "TOP" | "BOTTOM": the edge that stays put when its height changes
--       active    fn: false leaves it out of the editor (its feature is off)
--       preview   fn(on): show sample content while the editor is open
--       changed   fn: called after it moved or was scaled
--   })
--
-- Sizes and positions below are in UIParent units: left, bottom, width, height.
-- The editor lays a handle over every element. Drag to move (with snapping), click
-- to select, Shift-click for several, arrow keys to nudge, mouse wheel to scale.
-- It closes when combat starts, since some of these frames can't move in combat.

local _, CF = ...
local W = CF.W
local L = {}
CF.Layout = L

local elements, byKey = {}, {}
local editor

local MIN_SCALE, MAX_SCALE = 0.5, 2
local SNAP = 6

local function Store()
    local s = CF.db.layout
    if not s then s = {}; CF.db.layout = s end
    s.points, s.scale, s.saved = s.points or {}, s.scale or {}, s.saved or {}
    return s
end

-- Lets a registered frame be dragged where it stands, without the editor: b (the frame itself, or a button on it)
-- takes the mouse. locked() true: not now.
function L.Drag(b, frame, key, locked, edge)
    b:EnableMouse(true)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() if not (locked and locked()) then frame.moving = true; frame:StartMoving() end end)
    b:SetScript("OnDragStop", function() L.DragStop(frame, key, edge) end)
end
function L.DragStop(frame, key, edge)
    if not frame.moving then return end
    frame.moving = nil
    frame:StopMovingOrSizing()
    local x, y, width, height = frame:GetRect()
    if not x then return end
    local s = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local pt = { L.Anchor(x * s, y * s, width * s, height * s, UIParent:GetWidth(), UIParent:GetHeight(), frame:GetScale(), edge or "TOP") }
    Store().points[key] = pt
    frame:ClearAllPoints()
    frame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
end

---------------------------------------------------------------------------
-- Positions
---------------------------------------------------------------------------
local function Third(center, size)
    if center < size / 3 then return -1 elseif center > size * 2 / 3 then return 1 end
    return 0
end
local HNAME, VNAME = { [-1] = "LEFT", [0] = "", [1] = "RIGHT" }, { [-1] = "BOTTOM", [0] = "", [1] = "TOP" }
local function PointName(v, h)
    local n = VNAME[v] .. HNAME[h]
    return n == "" and "CENTER" or n
end

-- The anchor for a rectangle on a screen of sw x sh: tied to the nearest corner,
-- edge or the center, so it stays there at another resolution. Offsets come back
-- in the frame's own scale, as SetPoint takes them.
function L.Anchor(x, y, w, h, sw, sh, scale, edge)
    local hs, vs = Third(x + w / 2, sw), Third(y + h / 2, sh)
    local vf = edge == "TOP" and 1 or edge == "BOTTOM" and -1 or vs
    local dx = (x + w * (hs + 1) / 2) - sw * (hs + 1) / 2
    local dy = (y + h * (vf + 1) / 2) - sh * (vs + 1) / 2
    local function R(n) return math.floor(n / scale * 10 + 0.5) / 10 end
    return PointName(vf, hs), PointName(vs, hs), R(dx), R(dy)
end

-- How far to nudge a move so an edge or the middle lines up with one of the
-- lines (a list of numbers). edges = the moving element's own lines.
function L.Snap(edges, lines, within)
    local best
    for _, e in ipairs(edges) do
        for _, l in ipairs(lines) do
            local d = l - e
            if math.abs(d) <= within and (not best or math.abs(d) < math.abs(best)) then best = d end
        end
    end
    return best or 0
end

local function Scale(e) return Store().scale[e.key] or 1 end

local function Saved(e)
    if e.get then return e.get() end
    return Store().points[e.key]
end

local function Save(e, pt)
    if e.set then e.set(pt) else Store().points[e.key] = pt end
end

local function Place(e)
    CF.AfterCombat("layout:" .. e.key, function()
        local pt = Saved(e) or e.default
        e.frame:SetScale(Scale(e))
        e.frame:ClearAllPoints()
        e.frame:SetPoint(pt[1], UIParent, pt[2], pt[3], pt[4])
        if e.changed then e.changed() end
    end)
end

-- Puts a registered frame back at its own place.
function L.Place(key) if byKey[key] then Place(byKey[key]) end end
-- "TOP" or "BOTTOM" for a place near the middle of that edge of the screen, else nil
function L.EdgeOf(pt, within)
    if pt[2] == "TOP" and pt[1]:find("TOP") and pt[4] > -within then return "TOP" end
    if pt[2] == "BOTTOM" and pt[1]:find("BOTTOM") and pt[4] < within then return "BOTTOM" end
end

function L.Register(key, e)
    e.key = key
    if not byKey[key] then elements[#elements + 1] = e end
    for i, old in ipairs(elements) do if old.key == key then elements[i] = e end end
    byKey[key] = e
    if e.place or Scale(e) ~= 1 then Place(e) end
    return e
end

local function Rect(e)
    local f = e.frame
    local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local x, y, w, h = f:GetRect()
    if not x then return nil end
    return { x * s, y * s, w * s, h * s }
end

local function MoveTo(e, x, y, w, h)
    local pt = { L.Anchor(x, y, w, h, UIParent:GetWidth(), UIParent:GetHeight(), Scale(e), e.edge) }
    Save(e, pt)
    Place(e)
end

-- Every position and scale, by key: for undo and saved layouts.
local function Capture()
    local t = {}
    for _, e in ipairs(elements) do
        local s = Scale(e)
        t[e.key] = { pt = CF.DeepCopy(Saved(e)), scale = s ~= 1 and s or nil }
    end
    return t
end

local function Restore(t)
    for key, v in pairs(t) do
        local e = byKey[key]
        if e then
            Save(e, CF.DeepCopy(v.pt))
            Store().scale[key] = v.scale
            Place(e)
        end
    end
end

function L.Reset(key)
    for _, e in ipairs(elements) do
        if not key or e.key == key then
            Save(e, nil)
            Store().scale[e.key] = nil
            Place(e)
        end
    end
    if editor and editor:IsShown() then L.Refresh() end
end

function L.SaveAs(name) Store().saved[name] = Capture() end
function L.Load(name)
    local t = Store().saved[name]
    if not t then return false end
    L.PushUndo()
    Restore(t)
    if editor and editor:IsShown() then L.Refresh() end
    return true
end
function L.Delete(name) Store().saved[name] = nil end
function L.Names()
    local n = {}
    for name in pairs(Store().saved) do n[#n + 1] = name end
    table.sort(n)
    return n
end

---------------------------------------------------------------------------
-- Editor
---------------------------------------------------------------------------
local selected = {}      -- [element] = true
local undo = {}
local snapping = true
local dragging           -- { x, y, rects = { [element] = rect } }

function L.PushUndo()
    undo[#undo + 1] = Capture()
    if #undo > 40 then table.remove(undo, 1) end
end

function L.Undo()
    local t = table.remove(undo)
    if not t then return end
    Restore(t)
    L.Refresh()
end

local function Cursor()
    local x, y = GetCursorPosition()
    local s = UIParent:GetEffectiveScale()
    return x / s, y / s
end

local function PlaceHandle(e, r)
    local h = e.handle
    local w, hh = math.max(r[3], 40), math.max(r[4], 16)
    h:ClearAllPoints()
    h:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", r[1] - (w - r[3]) / 2, r[2] - (hh - r[4]) / 2)
    h:SetSize(w, hh)
end

local function One()
    local only
    for e in pairs(selected) do
        if only then return nil end
        only = e
    end
    return only
end

local function UpdateInfo()
    local e = One()
    local text
    if e then
        local r = Rect(e) or { 0, 0, 0, 0 }
        text = ("%s   ·   %d, %d   ·   %d%%"):format(e.label, r[1] + 0.5, r[2] + 0.5, Scale(e) * 100 + 0.5)
    elseif next(selected) then
        text = "Multiple selected"
    else
        text = "Click an element to select it"
    end
    editor.info:SetText(text)
    editor.undo:SetAlpha(#undo > 0 and 1 or 0.4)
    editor.snap.text:SetText(snapping and "Snap: on" or "Snap: off")
end

local function PaintHandles()
    local r, g, b = W.Accent()
    for _, e in ipairs(elements) do
        if e.handle then
            local on = selected[e]
            W.Flat(e.handle, r, g, b, on and 0.4 or 0.15, r, g, b, on and 1 or 0.5)
        end
    end
end

local function Select(e, add)
    if not add then
        if selected[e] then return end   -- so a group can be dragged by any of its members
        wipe(selected)
        selected[e] = true
    else
        selected[e] = (not selected[e]) and true or nil
    end
    PaintHandles()
    UpdateInfo()
end

local function Lines()
    local xs, ys = { 0, UIParent:GetWidth() / 2, UIParent:GetWidth() }, { 0, UIParent:GetHeight() / 2, UIParent:GetHeight() }
    for _, e in ipairs(elements) do
        if e.handle and e.handle:IsShown() and not selected[e] then
            local r = Rect(e)
            if r then
                xs[#xs + 1] = r[1]; xs[#xs + 1] = r[1] + r[3] / 2; xs[#xs + 1] = r[1] + r[3]
                ys[#ys + 1] = r[2]; ys[#ys + 1] = r[2] + r[4] / 2; ys[#ys + 1] = r[2] + r[4]
            end
        end
    end
    return xs, ys
end

local function MoveSelected(rects, dx, dy)
    for e, r in pairs(rects) do
        MoveTo(e, r[1] + dx, r[2] + dy, r[3], r[4])
        PlaceHandle(e, { r[1] + dx, r[2] + dy, r[3], r[4] })
    end
    UpdateInfo()
end

local function SelectedRects()
    local rects = {}
    for e in pairs(selected) do rects[e] = Rect(e) end
    return rects
end

local function DragTo()
    if not dragging then return end
    local x, y = Cursor()
    local dx, dy = x - dragging.x, y - dragging.y
    if snapping and not IsAltKeyDown() then
        local r = dragging.rects[dragging.lead]
        if r then
            dx = dx + L.Snap({ r[1] + dx, r[1] + r[3] / 2 + dx, r[1] + r[3] + dx }, dragging.xs, SNAP)
            dy = dy + L.Snap({ r[2] + dy, r[2] + r[4] / 2 + dy, r[2] + r[4] + dy }, dragging.ys, SNAP)
        end
    end
    MoveSelected(dragging.rects, dx, dy)
end

function L.Nudge(dx, dy)
    if not next(selected) then return end
    L.PushUndo()
    MoveSelected(SelectedRects(), dx, dy)
end

-- Scales around the middle, so it doesn't wander off.
function L.Rescale(step)
    if not next(selected) then return end
    L.PushUndo()
    for e in pairs(selected) do
        local r = Rect(e)
        local old = Scale(e)
        local new = math.max(MIN_SCALE, math.min(MAX_SCALE, math.floor((old + step) * 20 + 0.5) / 20))
        if r and new ~= old and not e.fixedSize then
            Store().scale[e.key] = new ~= 1 and new or nil
            local w, h = r[3] * new / old, r[4] * new / old
            MoveTo(e, r[1] + (r[3] - w) / 2, r[2] + (r[4] - h) / 2, w, h)
        end
    end
    L.Refresh()
end

local function MakeHandle(e)
    local h = CreateFrame("Button", nil, editor, "BackdropTemplate")
    h:SetFrameLevel(editor:GetFrameLevel() + 5)
    h:RegisterForDrag("LeftButton")
    h.text = W.Text(h, 11, 1, 1, 1)
    h.text:SetPoint("CENTER")
    h.text:SetText(e.label)
    h:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then Select(e, IsShiftKeyDown()) end
    end)
    h:SetScript("OnClick", function()
        if not IsShiftKeyDown() and not dragging then
            wipe(selected)
            Select(e)
        end
    end)
    h:SetScript("OnDragStart", function()
        if not selected[e] then return end
        L.PushUndo()
        local x, y = Cursor()
        local xs, ys = Lines()
        dragging = { x = x, y = y, lead = e, rects = SelectedRects(), xs = xs, ys = ys }
    end)
    h:SetScript("OnDragStop", function() DragTo(); dragging = nil end)
    h:EnableMouseWheel(true)
    h:SetScript("OnMouseWheel", function(_, delta) Select(e); L.Rescale(delta * 0.05) end)
    W.Tooltip(h, e.label .. "\n\nDrag: move (hold Alt to ignore snapping)\nShift-click: select multiple\nArrow keys: nudge "
        .. "(Shift for 10)\nMouse wheel: resize")
    e.handle = h
end

function L.Refresh()
    if not editor then return end
    for _, e in ipairs(elements) do
        local on = not e.active or e.active()
        local r = on and Rect(e)
        if r then
            if not e.handle then MakeHandle(e) end
            PlaceHandle(e, r)
            e.handle:Show()
        elseif e.handle then
            e.handle:Hide()
            selected[e] = nil
        end
    end
    PaintHandles()
    UpdateInfo()
end

local ARROWS = { UP = { 0, 1 }, DOWN = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }

local function CreateEditor()
    local f = CreateFrame("Frame", "ConvrgeForeverLayout", UIParent)
    f:SetAllPoints(UIParent)
    f:SetFrameStrata("FULLSCREEN")
    f:Hide()
    editor = f
    local dim = f:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetColorTexture(0, 0, 0, 0.35)
    for _, v in ipairs({ true, false }) do   -- the middle of the screen
        local t = f:CreateTexture(nil, "BORDER")
        t:SetColorTexture(1, 1, 1, 0.15)
        if v then t:SetPoint("TOP"); t:SetPoint("BOTTOM"); t:SetWidth(1)
        else t:SetPoint("LEFT"); t:SetPoint("RIGHT"); t:SetHeight(1) end
    end

    local bar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    bar:SetSize(560, 62)
    bar:SetPoint("TOP", 0, -60)
    bar:SetFrameLevel(f:GetFrameLevel() + 30)
    bar:SetMovable(true)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", bar.StartMoving)
    bar:SetScript("OnDragStop", bar.StopMovingOrSizing)
    W.Flat(bar, 0.067, 0.067, 0.067, 0.96, 0.25, 0.25, 0.25, 1)
    f.info = W.Text(bar, 12, 1, 1, 1)
    f.info:SetPoint("TOPLEFT", 12, -9)
    local x = 12
    local function Add(label, w, fn, tip)
        local b = W.Button(bar, label, w, 22, fn)
        b:SetPoint("BOTTOMLEFT", x, 8)
        if tip then W.Tooltip(b, tip) end
        x = x + w + 6
        return b
    end
    f.undo = Add("Undo", 60, L.Undo, "Or press Ctrl-Z.")
    f.snap = Add("Snap: on", 74, function() snapping = not snapping; UpdateInfo() end,
        "Snap to the screen's edges, its center and other elements.")
    Add("-", 24, function() L.Rescale(-0.05) end, "Smaller")
    Add("+", 24, function() L.Rescale(0.05) end, "Bigger")
    Add("Reset selected", 104, function()
        L.PushUndo()
        for e in pairs(selected) do L.Reset(e.key) end
    end)
    Add("Reset all", 74, function() L.PushUndo(); L.Reset() end)
    local done = W.Button(bar, "Done", 80, 22, function() L.Close() end)
    done:SetPoint("BOTTOMRIGHT", -12, 8)

    f:SetScript("OnUpdate", DragTo)
    f:SetScript("OnMouseDown", function() wipe(selected); PaintHandles(); UpdateInfo() end)
    f:EnableMouse(true)
    f:EnableKeyboard(true)
    f:SetScript("OnKeyDown", function(self, key)
        local a = ARROWS[key]
        local ours = true
        if a then
            local n = IsShiftKeyDown() and 10 or 1
            L.Nudge(a[1] * n, a[2] * n)
        elseif key == "ESCAPE" then
            L.Close()
        elseif key == "Z" and IsControlKeyDown() then
            L.Undo()
        else
            ours = false
        end
        if not InCombatLockdown() then self:SetPropagateKeyboardInput(not ours) end
    end)
end

function L.IsOpen() return editor and editor:IsShown() or false end

function L.Open()
    if L.IsOpen() then return end
    if InCombatLockdown() then CF.Print("can't move elements in combat.") return end
    if not editor then CreateEditor() end
    wipe(selected)
    wipe(undo)
    for _, e in ipairs(elements) do
        if e.preview and (not e.active or e.active()) then CF.Try("preview " .. e.key, e.preview, true) end
    end
    editor:Show()
    L.Refresh()
    -- Previews can size themselves a frame later.
    C_Timer.After(0.1, function() if L.IsOpen() then L.Refresh() end end)
end

function L.Close()
    if not L.IsOpen() then return end
    dragging = nil
    editor:Hide()
    for _, e in ipairs(elements) do
        if e.preview then CF.Try("preview " .. e.key, e.preview, false) end
    end
    if CF.RefreshCurrent then CF.RefreshCurrent() end
end

function L.Toggle() if L.IsOpen() then L.Close() else L.Open() end end

CF.On("PLAYER_REGEN_DISABLED", function() L.Close() end)
