-- The market's panel: ours, beside the auction house (or over it), with a tab for each thing
-- the other files here do. It's our own frame: nothing of the game's window is changed or
-- written into, so it lives next to other addons that add to that window.
--
--   A.Tab{ key, label, order, build = fn(page), show = fn(page), hide = fn(page), when = fn() }
--       a tab, lowest order first (10, 20, ...). build runs once, the first time the tab is
--       opened; page is a frame that fills the panel, about 360 wide and 440 high, more with
--       options or on other screens: anchor to its edges. show runs each time the tab comes up,
--       hide when it goes. when: the tab is only there while it returns true (its feature is on).
--   A.OpenTab(key)      opens the panel at a tab (nil: the last one). Away from the auction house it's a
--                       window of its own, so check A.Open() before asking the auction house anything.
--                       Returns true when it opened
--   A.TabShown(key)     is that tab on the screen now
--   A.PanelChanged()    call when a tab's when() may say something else (it's looked at twice a second anyway)

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W = CF.W

local GAP, STRIP, HEAD, TAB_H, LEAST = 4, 22, 30, 22, 280
local tabs, byKey = {}, {}
local win, strip
local current       -- the tab whose page shows
local feature

local function Say(msg) CF.Print(msg, M.title) end
-- What it remembers isn't a setting: the last tab, and folded away or not.
local function Saved()
    M.db.panel = M.db.panel or {}
    return M.db.panel
end
local function Window()
    local f = AuctionHouseFrame
    return f and f:IsShown() and f or nil
end

---------------------------------------------------------------------------
-- Tabs
---------------------------------------------------------------------------
function A.Tab(def)
    assert(def.key and def.label and def.build, "a tab needs a key, a label and build")
    assert(not byKey[def.key], "two tabs called " .. def.key)
    byKey[def.key] = def
    tabs[#tabs + 1] = def
    def.at = #tabs
    table.sort(tabs, function(a, b)
        if (a.order or 100) ~= (b.order or 100) then return (a.order or 100) < (b.order or 100) end
        return a.at < b.at
    end)
end

local function There(t)
    if not t then return false end
    if not t.when then return true end
    local ok, yes = CF.Try("market tab " .. t.key, t.when)
    return ok and yes and true or false
end

local function Leave()
    local t = current
    current = nil
    if not t then return end
    t.page:Hide()
    if t.hide then CF.Try("market tab " .. t.key, t.hide, t.page) end
end

local function Enter(t)
    if current == t then return end
    Leave()
    if not t then return end
    if not t.page then
        t.page = CreateFrame("Frame", nil, win.body)
        t.page:SetAllPoints()
        CF.Try("market tab " .. t.key, t.build, t.page)
        W.ApplySkin(win)
    end
    current = t
    Saved().tab = t.key
    t.page:Show()
    if t.show then CF.Try("market tab " .. t.key, t.show, t.page) end
end

function A.TabShown(key) return current ~= nil and current.key == key and win:IsVisible() end

-- The row of tabs, on as many lines as they need.
local function DrawTabs()
    local width, x, y, n = win:GetWidth() - 20, 0, 0, 0
    local first, there
    for _, t in ipairs(tabs) do
        if There(t) then
            first = first or t
            there = there or t == current
            n = n + 1
            local b = win.tabs[n]
            if not b then
                b = W.Button(win, "", 60, TAB_H, function(self) A.OpenTab(self.key) end)
                b.bar = W.AccentTexture(b)
                b.bar:SetHeight(2)
                b.bar:SetPoint("BOTTOMLEFT", 1, 1)
                b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
                win.tabs[n] = b
            end
            b.key = t.key
            b.text:SetText(t.label)
            local w = math.ceil(b.text:GetStringWidth()) + 18
            if x > 0 and x + w > width then x, y = 0, y + TAB_H + 3 end
            b:SetWidth(w)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", win, "TOPLEFT", 10 + x, -HEAD - y)
            b.bar:SetShown(t == current)
            local c = t == current and 1 or 0.6
            b.text:SetTextColor(c, c, c)
            b:Show()
            x = x + w + 3
        end
    end
    for i = n + 1, #win.tabs do win.tabs[i]:Hide() end
    win.none:SetShown(n == 0)
    win.body:ClearAllPoints()
    win.body:SetPoint("TOPLEFT", 10, -HEAD - y - TAB_H - 8)
    win.body:SetPoint("BOTTOMRIGHT", -10, 10)
    return first, there
end

-- Which tabs there are changes with the features that are on.
local function Update()
    if not (win and win:IsShown()) then return end
    local first, there = DrawTabs()
    if not there then
        local last = byKey[Saved().tab]
        Enter(There(last) and last or first)
        DrawTabs()
    end
end

---------------------------------------------------------------------------
-- Where it goes
---------------------------------------------------------------------------
-- Beside the auction house where there's room for it: right, else left, else over its right part.
-- Sizes are in our own scale; other addons may have scaled the game's window.
local function Dock(frame, ah, want, least)
    local ours, theirs = UIParent:GetEffectiveScale(), ah:GetEffectiveScale()
    local left, right = ah:GetLeft(), ah:GetRight()
    local screen = UIParent:GetWidth()
    left, right = (left or 0) * theirs / ours, (right or 0) * theirs / ours
    local width = want
    frame:ClearAllPoints()
    if screen - right - GAP >= least then
        width = math.min(want, screen - right - GAP)
        frame:SetPoint("TOPLEFT", ah, "TOPRIGHT", GAP, 0)
        frame:SetPoint("BOTTOMLEFT", ah, "BOTTOMRIGHT", GAP, 0)
    elseif left - GAP >= least then
        width = math.min(want, left - GAP)
        frame:SetPoint("TOPRIGHT", ah, "TOPLEFT", -GAP, 0)
        frame:SetPoint("BOTTOMRIGHT", ah, "BOTTOMLEFT", -GAP, 0)
    else
        frame:SetPoint("TOPRIGHT", ah, "TOPRIGHT", 0, 0)
        frame:SetPoint("BOTTOMRIGHT", ah, "BOTTOMRIGHT", 0, 0)
        width = math.min(want, math.max(least, right - left))
    end
    frame:SetWidth(width)
end

local function Place()
    local ah = Window()
    if ah and Saved().folded then
        win:Hide()
        strip:ClearAllPoints()
        if (ah:GetRight() or 0) * ah:GetEffectiveScale() / UIParent:GetEffectiveScale() + GAP + STRIP <= UIParent:GetWidth() then
            strip:SetPoint("TOPLEFT", ah, "TOPRIGHT", GAP, -30)
        else
            strip:SetPoint("TOPRIGHT", ah, "TOPRIGHT", 0, -30)
        end
        strip:Show()
        return
    end
    if strip then strip:Hide() end
    win.fold.text:SetText(ah and "<" or "x")
    if not ah then
        win:ClearAllPoints()
        win:SetPoint("CENTER")
        win:SetSize(math.min(feature:Opt("width"), UIParent:GetWidth() - 20), math.min(540, UIParent:GetHeight() - 20))
    elseif feature:Opt("fullWindow") then
        win:ClearAllPoints()
        win:SetPoint("TOPLEFT", ah, "TOPLEFT", 0, 0)
        win:SetPoint("BOTTOMRIGHT", ah, "BOTTOMRIGHT", 0, 0)
        win:SetWidth(ah:GetWidth())
    else
        Dock(win, ah, feature:Opt("width"), LEAST)
    end
    win:Show()
end

local function Fold(on)
    Saved().folded = on and true or nil
    Place()
    Update()
end

-- What the window is beside may be moved or closed by anything, so it's looked at now and then.
local function Look(self, elapsed)
    self.wait = (self.wait or 0) - elapsed
    if self.wait > 0 then return end
    self.wait = 0.5
    local ah = Window()
    if self.docked and not ah then return self:Hide() end
    local at = ah and table.concat({ math.floor(ah:GetLeft() or 0), math.floor(ah:GetRight() or 0), ah:GetEffectiveScale(), UIParent:GetWidth() }, " ")
    if at ~= self.at then
        self.at, self.docked = at, ah ~= nil
        Place()
    end
    Update()
end

local function Make()
    if win then return end
    win = CreateFrame("Frame", "ConvrgeForeverMarketPanel", UIParent, "BackdropTemplate")
    win:Hide()
    win:SetSize(380, 538)
    win:SetFrameStrata("HIGH")
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    W.Flat(win, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    tinsert(UISpecialFrames, "ConvrgeForeverMarketPanel")
    win.title = W.Text(win, 14, 1, 1, 1)
    win.title:SetPoint("TOPLEFT", 12, -9)
    win.title:SetText(M.title)
    win.fold = W.Button(win, "<", 22, 20, function() if Window() then Fold(true) else win:Hide() end end)
    win.fold:SetPoint("TOPRIGHT", -8, -6)
    W.Tooltip(win.fold, "Fold it away, or close it when you're not at the auction house")
    win.gear = W.Button(win, "Settings", 66, 20, function() CF.Open("market", "selling") end)
    win.gear:SetPoint("RIGHT", win.fold, "LEFT", -4, 0)
    win.tabs = {}
    win.body = CreateFrame("Frame", nil, win)
    win.none = W.Text(win, 12, 0.6, 0.6, 0.6)
    W.Span(win.none, win, 14, 66, nil, 14)
    win.none:SetText("Nothing to show yet: switch on what you want to use here under Settings.")
    win:SetScript("OnUpdate", Look)
    win:SetScript("OnSizeChanged", function(self) if self:IsShown() then DrawTabs() end end)
    win:SetScript("OnHide", Leave)

    strip = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    strip:Hide()
    strip:SetSize(STRIP, 120)
    strip:SetFrameStrata("HIGH")
    W.Flat(strip, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    strip.text = W.AccentText(strip, 12)
    strip.text:SetPoint("CENTER")
    strip.text:SetJustifyH("CENTER")
    strip.text:SetText(">\n\nM\na\nr\nk\ne\nt")
    strip.text:SetWordWrap(true)
    strip:SetScript("OnClick", function() Fold(false) end)
    strip:SetScript("OnUpdate", function(self, elapsed)
        self.wait = (self.wait or 0) - elapsed
        if self.wait > 0 then return end
        self.wait = 0.5
        if not Window() then self:Hide() end
    end)
    W.Tooltip(strip, "Open the market's panel")
end

---------------------------------------------------------------------------
-- Opening and closing
---------------------------------------------------------------------------
local function Open()
    Make()
    win.docked, win.at = Window() ~= nil, nil
    Place()
    Update()
end

local function Shut()
    if win then win:Hide() end
    if strip then strip:Hide() end
end

function A.OpenTab(key)
    if not feature.active then
        Say("the panel is off: switch it on first, on this page.")
        CF.Open("market", "selling")
        return false
    end
    local t = byKey[key or Saved().tab]
    if key and not There(t) then
        Say(t and ("%s is off: switch it on under /cf market."):format(t.label) or "there's no tab called " .. tostring(key) .. ".")
        return false
    end
    Saved().folded = nil
    if t then Saved().tab = t.key end
    Open()
    if There(t) then Enter(t) end
    DrawTabs()
    return win:IsShown()
end
A.PanelChanged = Update

local function Toggle()
    if win and win:IsShown() then
        if Window() then Fold(true) else win:Hide() end
        return
    end
    A.OpenTab()
end

feature = CF:NewFeature("market", {
    key = "panel", page = "selling", label = "Panel at the auction house",
    tip = "A panel of our own beside the auction house, with a tab for each thing you switch on: selling, your auctions, what you watch, the ledger. Fold it away and it stays that way. It opens anywhere with /cf ah or a key (Options, Keybindings, AddOns).",
    events = {
        -- The game's window is loaded and shown by this same event.
        AUCTION_HOUSE_SHOW = function(f) f:After(0, function() if Window() then Open() end end) end,
        AUCTION_HOUSE_CLOSED = Shut,
    },
    options = {
        { key = "fullWindow", label = "Over the whole auction house window", kind = "check", default = false,
            tip = "Room for more at once. Fold it away to see the game's window." },
        { key = "width", label = "Width", kind = "stepper", min = 300, max = 700, step = 10, big = 50, default = 380,
            when = function(f) return not f:Opt("fullWindow") end },
    },
    Enable = function() if Window() then Open() end end,
    Disable = Shut,
    Changed = function() if win and win:IsShown() then Place(); Update() end end,
})

A.Command("ah", Toggle, "/cf ah (the market's panel)")

local key = CreateFrame("Button", "ConvrgeForeverMarket", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", Toggle)
_G["BINDING_NAME_CLICK ConvrgeForeverMarket:LeftButton"] = "Open The market"
