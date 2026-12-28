-- before: ConvrgeForeverDB = { modules = { qol = true } }
-- Bar styles: a flat gradient by default even with EllesmereUI's skin, its bar texture only when picked.
local CF, W, D = CF_NS, CF_NS.W, CF_NS.Display
CreateColor = function(r, g, b, a) return { r, g, b, a } end
local old, layers = CreateFrame, {}
CreateFrame = function(kind, ...)
    local f = old(kind, ...)
    if kind == "StatusBar" then
        local make = f.CreateTexture
        f.CreateTexture = function(self, ...)
            local t = make(self, ...)
            t.SetGradient = function(x, way, a, b) x.way, x.from, x.to = way, a, b end
            layers[self] = t
            return t
        end
        f.SetStatusBarTexture = function(self, t) self.tex = t end
        f.SetOrientation = function(self, o) self.way = o end
        f.GetOrientation = function(self) return self.way or "HORIZONTAL" end
    end
    return f
end
T.fire("PLAYER_LOGIN"); T.run(1)
local g, glossy = CF.db.general, 0
W.skin = { IsEnabled = function() return true end, GetAccentColor = function() return 0.1, 0.2, 0.3 end,
    GetFont = function() return "eui.ttf", "" end, GetPanelColor = function() return 0.1, 0.1, 0.1, 1 end,
    ApplyBarFill = function(sb) glossy = glossy + 1; sb.tex = "glossy" end }
local eui, on = W.EUI, true
W.EUI = function() return on end
local there = W.EUIThere
W.EUIThere = W.EUI

local bar = D.Bar(UIParent)
local t = layers[bar.sb]
assert(D.Look().style == "eui" and D.Look().bar == "fade" and glossy == 0 and bar.sb.tex == W.WHITE, "not their texture unless asked")
assert(t:IsShown() and t.way == "HORIZONTAL" and t.from[4] > 0.5 and t.to[4] == 0, "dark at the start, the full color at the end")

local function Use(key) g.barStyle = key; W.FireSkinChanged() end
Use("shade"); assert(t.way == "VERTICAL" and t:IsShown())
bar.sb:SetOrientation("VERTICAL"); bar:Restyle(); assert(t.way == "HORIZONTAL", "across a standing bar")
Use("fade"); assert(t.way == "VERTICAL", "along a standing bar")
Use("solid"); assert(not t:IsShown() and bar.sb.tex == W.WHITE)
Use("eui"); assert(glossy > 0 and bar.sb.tex == "glossy" and not t:IsShown())
on = false; Use("eui"); assert(D.Look().bar == "fade" and bar.sb.tex == W.WHITE and t:IsShown(), "without EllesmereUI there's nothing to match")
on = true; Use("nonsense"); assert(D.BarStyle() == "fade")
Use(nil); assert(D.Look("eui").bar == "eui" and D.Look("plain").bar == "fade", "BG Timers can still ask for theirs by name")
W.EUI, W.EUIThere = eui, there
