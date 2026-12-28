-- For tools/preview.py: the test client's frames, laid out as the game would (every anchor
-- counts) and written out as a list of things to draw. MEASURE(text, size, bold) and
-- WRAP(text, size, width) come from Python.
local F = T.F
local INF = math.huge

---------------------------------------------------------------------------
-- What the test client doesn't keep
---------------------------------------------------------------------------
local old = getmetatable(UIParent).__index
T.regions = setmetatable({}, { __mode = "k" })
local seq = 0
local function Keep(parent, child, layer, sub)
    seq = seq + 1
    child._seq, child._layer, child._sub = seq, layer or "ARTWORK", sub or 0
    parent._kids = parent._kids or {}
    table.insert(parent._kids, child)
    return child
end
for _, n in ipairs({ "CreateTexture", "CreateMaskTexture", "CreateFontString", "CreateLine" }) do
    local make = F[n]
    F[n] = function(self, _, layer, _, sub) return Keep(self, make(self), layer, sub) end
end
function F:SetColorTexture(r, g, b, a) self._color, self._tex = { r, g, b, a or 1 }, nil end
local setTexture = F.SetTexture
function F:SetTexture(t) self._color = nil; self._atlas = nil; return setTexture(self, t) end
function F:SetAtlas(a) self._atlas = a end
function F:SetVertexColor(r, g, b, a) self._vertex = { r, g, b, a or 1 } end
function F:SetTexCoord(...) if select("#", ...) == 4 then self._coord = { ... } end end
function F:SetGradient(way, a, b) self._gradient = { way, a, b } end
function F:SetThickness(n) self._thick = n end
function F:SetStartPoint(p, to, x, y) self._from = { p, to, x or 0, y or 0 } end
function F:SetEndPoint(p, to, x, y) self._to = { p, to, x or 0, y or 0 } end
function F:SetRotation(r) self._turn = r end
function F:SetDrawLayer(l, s) self._layer, self._sub = l, s or 0 end
function F:AddMaskTexture(m) self._mask = m end
function F:SetDesaturated(on) self._grey = on end
function F:SetTextColor(r, g, b, a) self._textColor = { r, g, b, a or 1 } end
function F:GetTextColor() local c = self._textColor or { 1, 1, 1, 1 } return c[1], c[2], c[3], c[4] end
function F:SetJustifyH(j) self._justify = j end
function F:SetJustifyV(j) self._justifyV = j end
function F:SetTextInsets(l, r) self._insets = { l, r } end
function F:SetWordWrap(on) self._wrap = on end
function F:SetBackdrop(b) self._backdrop = b end
function F:SetBackdropColor(r, g, b, a) self._bg = { r, g, b, a or 1 } end
function F:SetBackdropBorderColor(r, g, b, a) self._edge = { r, g, b, a or 1 } end
function F:SetFrameStrata(s) self._strata = s end
function F:GetFrameStrata() return self._strata or self._parent and self._parent:GetFrameStrata() or "MEDIUM" end
function F:SetStatusBarColor(r, g, b, a) self._barColor = { r, g, b, a or 1 } end
function F:SetOrientation(o) self._way = o end
function F:GetOrientation() return self._way or "HORIZONTAL" end
function F:GetStatusBarTexture()        -- as wide or high as the filled part, see Rect
    if self._kind ~= "StatusBar" then return end
    if not self._fill then self._fill = CreateFrame("Frame"); self._fill._barOf = self end
    return self._fill
end
function F:SetAllPoints(to)
    to = type(to) == "table" and to or self._parent
    self._points = { { "TOPLEFT", to, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", to, "BOTTOMRIGHT", 0, 0 } }
end
function CreateColor(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end
local make = CreateFrame
function CreateFrame(kind, name, parent, template, ...)
    local f = make(kind, name, parent, template, ...)
    if parent then
        Keep(parent, f)
        f._level = parent._level + 1
    end
    return f
end

-- What's on a frame moves up and down with it, and goes along to a new parent.
local function Lift(f, by)
    f._level = f._level + by
    for _, k in ipairs(f._kids or {}) do if k._scripts and k._kind ~= "Texture" and k._kind ~= "FontString" then Lift(k, by) end end
end
function F:SetFrameLevel(l) Lift(self, l - self._level) end
function F:SetParent(p)
    if p == self._parent then return end
    for i, k in ipairs(self._parent and self._parent._kids or {}) do if k == self then table.remove(self._parent._kids, i) break end end
    self._parent = p
    p._kids = p._kids or {}
    table.insert(p._kids, self)
    Lift(self, p._level + 1 - self._level)
end

---------------------------------------------------------------------------
-- Sizes and places
---------------------------------------------------------------------------
local X = { LEFT = 0, TOPLEFT = 0, BOTTOMLEFT = 0, RIGHT = 1, TOPRIGHT = 1, BOTTOMRIGHT = 1 }
local Y = { TOP = 1, TOPLEFT = 1, TOPRIGHT = 1, BOTTOM = 0, BOTTOMLEFT = 0, BOTTOMRIGHT = 0 }
local pass, busy = 0, {}
function T.part(sb)      -- how much of a status bar is filled
    local lo, hi = sb:GetMinMaxValues()
    return hi > lo and math.max(0, math.min(1, (sb:GetValue() - lo) / (hi - lo))) or 0
end
function T.moved() pass = pass + 1 end

local function Size(self) local _, s = self:GetFont(); return s or 12 end
local function Bold(self) local p = self:GetFont(); return tostring(p):match("ConvrgeForever\\Media\\(.+%.ttf)$") or tostring(p):lower():find("bold") and true or false end
function F:GetUnboundedStringWidth() return self._text and self._text ~= SECRET and MEASURE(self._text, Size(self), Bold(self)) or 0 end
function F:GetStringWidth()
    local w = self:GetUnboundedStringWidth()
    return self._w > 0 and self._wrap ~= false and math.min(w, self._w) or w
end

-- left, bottom, right, top in screen units
local function Rect(f)
    if f == UIParent or f == WorldFrame then return 0, 0, f._w, f._h end
    if f._at == pass and f._rect then return unpack(f._rect) end
    if f._barOf then
        local l, b, r, t = Rect(f._barOf)
        if not l then return end
        local v = T.part(f._barOf)
        if f._barOf:GetOrientation() == "VERTICAL" then return l, b, r, b + (t - b) * v end
        return l, b, l + (r - l) * v, t
    end
    if busy[f] then return end
    busy[f] = true
    local s = f:GetEffectiveScale()
    local xs, ys = {}, {}
    local first = true
    for _, p in ipairs(f._points) do
        local to = p[2] or f._parent or UIParent
        local l, b, r, t = Rect(to)
        if l then
            local fx, fy, tx, ty = X[p[1]] or 0.5, Y[p[1]] or 0.5, X[p[3]] or 0.5, Y[p[3]] or 0.5
            local x, y = l + (r - l) * tx + p[4] * s, b + (t - b) * ty + p[5] * s
            xs[fx] = xs[fx] or x
            ys[fy] = ys[fy] or y
            first = false
        end
    end
    local w, h = f._w, f._h
    local function Span(at, size)
        if at[0] and at[1] then return at[0], at[1] end
        if at[0] and at[0.5] then return at[0], at[0] + 2 * (at[0.5] - at[0]) end
        if at[0] then return at[0], at[0] + size end
        if at[1] then return at[1] - size, at[1] end
        if at[0.5] then return at[0.5] - size / 2, at[0.5] + size / 2 end
    end
    if f._kind == "FontString" and w == 0 then w = F.GetUnboundedStringWidth(f) end
    if f._scrollOf then
        local l, _, _, t = Rect(f._scrollOf)
        if l then xs, ys, first = { [0] = l }, { [1] = t + (f._scrollOf._scroll or 0) * s }, false end
    end
    local l, r = Span(xs, w * s)
    if f._kind == "FontString" and h == 0 and l then
        h = Size(f) * 1.17 * (f._wrap ~= false and WRAP(f._text ~= SECRET and f._text or "", Size(f), (r - l) / s, Bold(f)) or 1)
    end
    local b, t = Span(ys, h * s)
    busy[f] = nil
    if first or not l or not b then f._rect = nil return end
    f._at, f._rect = pass, { l, b, r, t }
    return l, b, r, t
end
T.Rect = Rect
function F:GetRect()
    local l, b, r, t = Rect(self)
    if not l then return end
    local s = self:GetEffectiveScale()
    return l / s, b / s, (r - l) / s, (t - b) / s
end
function F:GetWidth()
    if self == UIParent then return self._w end
    local n = {}
    for _, p in ipairs(self._points) do n[X[p[1]] or 0.5] = true end
    if self._kind == "FontString" and self._w == 0 and not (n[0] and n[1]) then return self:GetUnboundedStringWidth() end
    if not (n[0] and n[1]) and not (n[0] and n[0.5]) then return self._w end
    local l, _, r = Rect(self)
    return l and (r - l) / self:GetEffectiveScale() or self._w
end
function F:GetHeight()
    if self == UIParent then return self._h end
    local n = {}
    for _, p in ipairs(self._points) do n[Y[p[1]] or 0.5] = true end
    if not (n[0] and n[1]) and self._kind ~= "FontString" then return self._h end
    local _, b, _, t = Rect(self)
    return b and (t - b) / self:GetEffectiveScale() or self._h
end
function F:GetStringHeight()
    return Size(self) * 1.17 * (self._wrap ~= false and WRAP(self._text ~= SECRET and self._text or "", Size(self), math.max(1, self:GetWidth()), Bold(self)) or 1)
end
function F:IsTruncated() return self:GetUnboundedStringWidth() > self:GetWidth() + 1 end
for _, n in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetHeight", "SetScale", "SetAllPoints", "SetText", "SetFont", "SetVerticalScroll" }) do
    local fn = F[n]
    F[n] = function(...) pass = pass + 1; return fn(...) end
end
local child = F.SetScrollChild
function F:SetScrollChild(c) c._scrollOf = self; child(self, c) end

-- The game tells a frame its size changed however that came about.
function T.settle()
    for _ = 1, 12 do
        local again
        for _, f in ipairs(T.frames) do
            local fn = f._scripts.OnSizeChanged
            if fn and f:IsVisible() then
                local w, h = f:GetSize()
                if f._lw ~= w or f._lh ~= h then
                    f._lw, f._lh, again = w, h, true
                    T.try("OnSizeChanged", fn, f, w, h)
                end
            end
        end
        if not again then return end
    end
end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local STRATA = { BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8 }
local LAYER = { BACKGROUND = 1, BORDER = 2, ARTWORK = 3, OVERLAY = 4, HIGHLIGHT = 5 }
function T.draw()
    local out = {}
    local function Color(c) return c and ("%.3f,%.3f,%.3f,%.3f"):format(c[1] or 1, c[2] or 1, c[3] or 1, c[4] or 1) or "" end
    local function Put(f, order, layer, kind, rect, clip, alpha, t)
        t.kind, t.alpha, t.clip = kind, alpha, clip
        t.l, t.b, t.r, t.t = unpack(rect)
        t.o1, t.o2, t.o3, t.o4 = order[1], order[2], layer, f._seq or 0
        t.own = order[3]
        out[#out + 1] = t
    end
    local function Walk(f, alpha, clip)
        if not f._shown then return end
        alpha = alpha * f._alpha
        if alpha <= 0 then return end
        local order = { STRATA[f:GetFrameStrata()] or 3, f._level, f._seq or 0 }
        local l, b, r, t = Rect(f)
        if l and f._backdrop and r > l and t > b then
            Put(f, order, 0, "backdrop", { l, b, r, t }, clip, alpha, { bg = f._backdrop.bgFile and Color(f._bg or { 1, 1, 1, 1 }) or "", edge = f._backdrop.edgeFile and Color(f._edge or { 1, 1, 1, 1 }) or "" })
        end
        if l and f._kind == "EditBox" and f._text and f._text ~= "" then
            local s = f:GetEffectiveScale()
            local i = f._insets or { 0, 0 }
            Put(f, order, 4, "text", { l + i[1] * s, b, r - i[2] * s, t }, clip, alpha, { text = f._text, size = Size(f) * s, bold = Bold(f), color = Color(f._textColor),
                justify = f._justify or "LEFT", wrap = false, outline = false, top = false })
        end
        if l and f._kind == "StatusBar" then
            if T.part(f) > 0 then Put(f, order, 3, "texture", { Rect(f:GetStatusBarTexture()) }, clip, alpha, { color = Color(f._barColor or { 1, 1, 1, 1 }),
                file = "", atlas = "", vertex = Color(), coord = "", turn = 0, grey = false, mask = false, way = "", from = "", to = "" }) end
        end
        local inside = clip
        if f._kind == "ScrollFrame" and l then
            inside = clip and { math.max(l, clip[1]), math.max(b, clip[2]), math.min(r, clip[3]), math.min(t, clip[4]) } or { l, b, r, t }
        end
        for _, k in ipairs(f._kids or {}) do
            local kind = k._kind
            if kind == "Texture" or kind == "FontString" then
                local x1, y1, x2, y2 = Rect(k)
                if x1 and k._shown and k._alpha > 0 and k._layer ~= "HIGHLIGHT" and x2 > x1 and y2 > y1 then
                    local layer = (LAYER[k._layer] or 3) + (k._sub or 0) / 20
                    if kind == "FontString" then
                        if k._text and k._text ~= SECRET and k._text ~= "" then
                            local _, _, flags = k:GetFont()
                            Put(k, order, layer + 0.5, "text", { x1, y1, x2, y2 }, clip, alpha * k._alpha, { text = k._text, size = Size(k) * k:GetEffectiveScale(), bold = Bold(k),
                                color = Color(k._textColor), justify = k._justify or "CENTER", wrap = k._wrap ~= false, outline = tostring(flags or ""):find("OUTLINE") and true or false, top = k._justifyV == "TOP" })
                        end
                    else
                        local g = k._gradient
                        Put(k, order, layer, "texture", { x1, y1, x2, y2 }, clip, alpha * k._alpha, { color = Color(k._color), file = k._tex ~= nil and tostring(k._tex) or "", atlas = k._atlas or "",
                            vertex = Color(k._vertex), coord = k._coord and table.concat(k._coord, ",") or "", turn = k._turn or 0, grey = k._grey and true or false, mask = k._mask and true or false,
                            way = g and g[1] or "", from = g and Color({ g[2].r, g[2].g, g[2].b, g[2].a }) or "", to = g and Color({ g[3].r, g[3].g, g[3].b, g[3].a }) or "" })
                    end
                end
            elseif kind == "Line" then
                if k._shown and k._from and k._to then
                    local function At(e)
                        local l1, b1, r1, t1 = Rect(e[2])
                        local sc = e[2]:GetEffectiveScale()
                        return l1 + (r1 - l1) * (X[e[1]] or 0.5) + e[3] * sc, b1 + (t1 - b1) * (Y[e[1]] or 0.5) + e[4] * sc
                    end
                    local x1, y1 = At(k._from)
                    local x2, y2 = At(k._to)
                    Put(k, order, (LAYER[k._layer] or 3), "line", { math.min(x1, x2), math.min(y1, y2), math.max(x1, x2), math.max(y1, y2) }, clip, alpha * k._alpha,
                        { color = Color(k._color), x1 = x1, y1 = y1, x2 = x2, y2 = y2, thick = (k._thick or 1) * k:GetEffectiveScale() })
                end
            elseif kind ~= "MaskTexture" and kind ~= "AnimationGroup" then
                Walk(k, alpha, k._scrollOf == f and inside or f._kind == "ScrollFrame" and clip or inside)
            end
        end
    end
    Walk(UIParent, 1, nil)
    return out
end
