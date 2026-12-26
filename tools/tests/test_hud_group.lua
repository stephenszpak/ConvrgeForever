-- before: ConvrgeForeverDB = { modules = { hud = true } }
-- Co-tank frame, healers' mana, and the game's damage meter dressed and put back.
local CF = CF_NS
local meta = getmetatable(UIParent)
local index = meta.__index
local SetPoint, Shown = index(UIParent, "SetPoint"), index(UIParent, "SetShown")
meta.__index = function(t, k)
    if k == "SetFormattedText" then return function(self, f, ...) self:SetText((...) == SECRET and SECRET or f:format(...)) end end
    -- The co-tank button is protected: nothing about it may change in combat.
    if t == ConvrgeForeverCoTank and (k == "SetPoint" or k == "SetShown" or k == "Show" or k == "Hide" or k == "SetSize" or k == "ClearAllPoints") then
        assert(not T.combat, k .. " on a protected frame in combat")
    end
    return index(t, k)
end
local drivers = {}
RegisterStateDriver = function(f, k, v) assert(not T.combat); drivers[f] = v end
UnregisterStateDriver = function(f) assert(not T.combat); drivers[f] = nil end
local roles, names = { player = "TANK", party1 = "DAMAGER", party2 = "TANK", party3 = "HEALER" },
    { player = "Tester", party1 = "Anna", party2 = "Bram", party3 = "Mira", party4 = "Doran" }
local class = { party3 = "PRIEST", party4 = "DRUID" }
local group = true
UnitExists = function(u) return names[u] ~= nil end
UnitName = function(u) return names[u], u == "party2" and "Stone" or nil end
UnitClass = function(u) return "x", class[u] or "WARRIOR", 1 end
UnitGroupRolesAssigned = function(u) return roles[u] or "NONE" end
UnitIsConnected = function() return true end
IsInGroup = function() return group end
UnitHealth = function() return SECRET end
UnitPower = UnitHealth
UnitHealthPercent = UnitHealth
UnitPowerPercent = UnitHealth
CurveConstants = { ScaleTo100 = {} }
local ids = { 11, 12 }
C_UnitAuras.GetUnitAuraInstanceIDs = function() return ids end
C_UnitAuras.GetAuraDataByAuraInstanceID = function() return { icon = SECRET } end
C_UnitAuras.GetAuraApplicationDisplayCount = function(_, id) return id == 11 and SECRET or "" end
C_UnitAuras.GetAuraDuration = function() return {} end
local drinks = {}
C_UnitAuras.GetAuraDataBySpellName = function(u, name) assert(name == "Spell 430"); return drinks[u] end

T.fire("PLAYER_LOGIN")
local t, h, d = CF:Feature("hud", "coTank"), CF:Feature("hud", "healerMana"), CF:Feature("hud", "damageMeter")
T.run(1); assert(not ConvrgeForeverCoTank, "off makes nothing")

---------------------------------------------------------------------------
-- The other tank
---------------------------------------------------------------------------
t:Set(true)
local b = t.button
assert(t.unit == "party2" and b:GetAttribute("unit") == "party2" and b:GetAttribute("type1") == "target")
assert(drivers[b] == "[@party2,exists] show; hide" and b.inner:IsShown())
assert(b.bar.label:GetText() == "Bram" and b.bar.sb:GetValue() == SECRET and b.bar.value:GetText() == SECRET)
assert(b.icons[1]:IsShown() and b.icons[2]:IsShown() and not b.icons[3]:IsShown())
assert(b.icons[1].tex:GetTexture() == SECRET and b.icons[1].count:GetText() == SECRET)

-- In combat the drawing goes on, and nothing protected moves
T.combat = true
ids = { 11 }; T.fire("UNIT_AURA", "party2"); assert(not b.icons[2]:IsShown())
ids = SECRET; T.fire("UNIT_AURA", "party2")
assert(b.icons[1]:IsShown() and b.icons[1].tex:GetTexture() == 134400, "hidden debuffs are said to be unknown")
UnitIsDeadOrGhost = function(u) return u == "party2" end
T.fire("UNIT_HEALTH", "party2"); assert(b.bar.value:GetText() == "Dead")
UnitIsDeadOrGhost = function() return false end
roles.party1, roles.party2 = "TANK", "DAMAGER"
T.fire("GROUP_ROSTER_UPDATE"); T.run(1); assert(t.unit == "party2", "waits for the end of combat")
t:SetOpt("width", 200); T.run(1)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)
assert(t.unit == "party1" and b:GetAttribute("unit") == "party1" and b:GetWidth() == 200)

roles.player = "HEALER"; T.fire("PLAYER_ROLES_ASSIGNED"); T.run(1); assert(not t.unit and not drivers[b] and not b:IsShown())
t:SetOpt("onlyTank", false); assert(t.unit == "party1")
t:SetOpt("name", "bram stone"); assert(t.unit == "party2"); t:SetOpt("name", "nobody"); assert(not t.unit)
CF.Layout.Open(); assert(b:IsShown() and b.bar.value:GetText() == "72%"); CF.Layout.Close(); assert(not b:IsShown())
t:SetOpt("name", "")
T.combat = true; t:Set(false); assert(not b.inner:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(not b:IsShown() and not drivers[b])

---------------------------------------------------------------------------
-- Healers
---------------------------------------------------------------------------
roles.player = "TANK"
h:Set(true)
local s = h.stack
assert(s.count == 1 and s.rows[1].label:GetText() == "Mira" and s.rows[1].sb:GetValue() == SECRET and s.rows[1].value:GetText() == SECRET)
assert(s.rows[1].icon:GetAlpha() == 0)
drinks.party3 = {}; T.run(1); assert(s.rows[1].icon:GetAlpha() == 1)
drinks.party3 = SECRET; T.run(1); assert(s.rows[1].icon:GetAlpha() == 0, "unknown isn't a mark")
roles = {}; T.fire("GROUP_ROSTER_UPDATE"); assert(s.count == 2, "nobody has a role: by class")
roles.party1 = "TANK"; T.fire("GROUP_ROSTER_UPDATE"); assert(s.count == 0 and not h.ticker, "roles, but no healer")
h:SetOpt("who", "classes"); assert(s.count == 2 and h.ticker)
group = false; T.fire("GROUP_ROSTER_UPDATE"); assert(s.count == 0 and not h.ticker)
h:Set(false); assert(not s.panel:IsShown())

---------------------------------------------------------------------------
-- The game's damage meter
---------------------------------------------------------------------------
d:Set(true); d:Set(false)       -- not there: nothing happens
local function Piece(p) local x = CreateFrame("Frame", nil, p); return x end
local function Entry(p)
    local e = Piece(p)
    e.StatusBar = CreateFrame("StatusBar", nil, e)
    local tex = e.StatusBar:CreateTexture(); tex:SetTexture("theirs")
    e.StatusBar.GetStatusBarTexture = function() return tex end
    e.StatusBar.SetStatusBarTexture = function(_, x) tex:SetTexture(x) end
    e.StatusBar.Background, e.StatusBar.BackgroundEdge = e.StatusBar:CreateTexture(), e.StatusBar:CreateTexture()
    e.StatusBar.Name, e.StatusBar.Value = e.StatusBar:CreateFontString(), e.StatusBar:CreateFontString()
    e.StatusBar.Name:SetFont("theirs", 13, "")
    return e
end
local function Window()
    local w = Piece(UIParent)
    w.Header, w.MinimizeContainer = w:CreateTexture(), Piece(w)
    local box = w.MinimizeContainer
    box.Background, box.ScrollBox, box.LocalPlayerEntry = box:CreateTexture(), Piece(box), Entry(box)
    w.SessionTimer, box.NotActive = w:CreateFontString(), box:CreateFontString()
    w.SessionDropdown, w.DamageMeterTypeDropdown = Piece(w), Piece(w)
    w.SessionDropdown.SessionName, w.DamageMeterTypeDropdown.TypeName = w:CreateFontString(), w:CreateFontString()
    local source = Piece(box)
    box.SourceWindow, source.Background, source.ScrollBox = source, source:CreateTexture(), Piece(source)
    source.ScrollBox.ForEachFrame = function() end
    w.entries = { Entry(box) }
    box.ScrollBox.ForEachFrame = function(_, fn) for _, e in ipairs(w.entries) do fn(e) end end
    w.GetBackgroundAlpha = function() return 0.7 end
    w.UpdateBackground = function() box.Background:SetAlpha(0.7) end
    w.InitEntry = function(_, e) e.StatusBar.Background:SetAlpha(1) end
    w.SetupEntry = function() end
    return w
end
local wins = { Window() }
DamageMeter = { ForEachSessionWindow = function(_, fn) for _, w in ipairs(wins) do fn(w) end end, SetupSessionWindow = function() wins[2] = wins[2] or Window() end }
local w, bar = wins[1], wins[1].entries[1].StatusBar
d:Set(true)
assert(w.Header:GetAlpha() == 0 and w.MinimizeContainer.Background:GetAlpha() == 0)
assert(bar:GetStatusBarTexture():GetTexture() ~= "theirs" and bar.Name:GetFont() ~= "theirs" and bar.Background:GetAlpha() == 0)
w:InitEntry(w.entries[1], SECRET); w:UpdateBackground()
assert(bar.Background:GetAlpha() == 0 and w.MinimizeContainer.Background:GetAlpha() == 0, "they set it back, we don't let it show")
w.entries[2] = Entry(w); w:InitEntry(w.entries[2])
assert(w.entries[2].StatusBar:GetStatusBarTexture():GetTexture() ~= "theirs", "new rows too")
DamageMeter:SetupSessionWindow(); assert(wins[2].Header:GetAlpha() == 0, "new windows too")
d:Set(false)
assert(w.Header:GetAlpha() == 1 and w.MinimizeContainer.Background:GetAlpha() == 0.7 and bar.Background:GetAlpha() == 1)
assert(bar:GetStatusBarTexture():GetTexture() == "theirs" and bar.Name:GetFont() == "theirs")
w:InitEntry(w.entries[1]); assert(bar.Background:GetAlpha() == 1, "off means off")
d:Set(true); assert(bar:GetStatusBarTexture():GetTexture() ~= "theirs" and w.Header:GetAlpha() == 0)
