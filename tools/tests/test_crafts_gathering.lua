-- before: ConvrgeForeverDB = { modules = { crafts = true, map = false } }
-- The skill on herbs and ore, and word of new ones.
local CF = CF_NS
local herb, bonus = 60, 0
GetProfessions = function() if herb then return 1 end end
GetProfessionInfo = function() return "Herbalism", 1, herb, 150, 1, 1, 182, bonus end
local hooks = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) hooks[kind] = hooks[kind] or {}; table.insert(hooks[kind], fn) end
rawset(Enum, "TooltipDataType", { Item = 0, MinimapMouseover = 21, Object = 9 })
C_Map.GetMapChildrenInfo = function(c) return c == 1414 and { { mapID = 1411, name = "Durotar" }, { mapID = 1413, name = "The Barrens" } } or {} end
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)

local f = CF:Feature("crafts", "nodeTooltips")
f:Set(true)
local texts, colors
local tt = { AddDoubleLine = function() end, HookScript = function() end, GetName = function() return "TestTip" end, Show = function() end, NumLines = function() return #texts end,
    AddLine = function(_, s, r, g, b) texts[#texts + 1] = s; colors[s] = { r, g, b }; _G["TestTipTextLeft" .. #texts] = { GetText = function() return s end } end }
local function Tip(kind, ...)
    texts, colors = {}, {}
    for _, s in ipairs({ ... }) do tt:AddLine(s) end
    for _ = 1, 2 do for _, fn in ipairs(hooks[kind]) do fn(tt, {}) end end     -- twice, as the game may
    return texts
end
assert(#Tip(21, "Briarthorn") == 2 and texts[2] == "Herbalism 70" and colors["Herbalism 70"][1] == 1, "red: too hard")
Tip(21, "|T134:0|tPeacebloom\n|cffffffffCopper Vein|r\nPeacebloom"); assert(#texts == 3 and texts[2] == "Peacebloom: Herbalism 1" and texts[3] == "Copper Vein: Mining 1")
assert(#Tip(21, "Some Player") == 1 and #Tip(21, SECRET) == 1)
f:SetOpt("others", false); assert(#Tip(21, "Copper Vein") == 1); f:SetOpt("others", true)
assert(#Tip(9, "Peacebloom") == 2); f:SetOpt("world", false); assert(#Tip(9, "Peacebloom") == 1 and #Tip(21, "Peacebloom") == 2)
f:Set(false); assert(#Tip(21, "Peacebloom") == 1)

local n = CF:Feature("crafts", "newNodes")
n:Set(true); T.run(4)
local function Up(v) herb = v; T.printed = {}; T.fire("SKILL_LINES_CHANGED"); T.run(1); local s = {}; for _, a in ipairs(CF.Alerts.Up()) do s[#s + 1] = a.text end; return table.concat(s, ";") end
assert(#CF.Alerts.Up() == 0 and CF.char.crafts.gatherSkill.herb == 60, "nothing new at first")
assert(Up(69) == "" and Up(70) == "You can gather Briarthorn now"); T.run(1)
assert(table.concat(T.printed):find("Briarthorn %(Herbalism 70%): most of it is in The Barrens"), table.concat(T.printed))
T.run(10); bonus = 15; assert(Up(70) == "You can gather Stranglekelp now"); T.run(10)
bonus = 0; assert(Up(70) == ""); bonus = 15; assert(Up(70) == "", "gear on and off is no news")
CF.Open("crafts", "gathering")
