-- before: ConvrgeForeverDB = { modules = { journal = true } } T_CLASS = "WARRIOR"; T.class = "WARRIOR"
-- Where gear drops, on its tooltip; and a boss's loot at the cursor.
local CF = CF_NS
local J, X = CF.Journal, CF.Best
rawset(Enum, "TooltipDataType", { Item = 0, Unit = 2 })
local hooks = {}
TooltipDataProcessor.AddTooltipPostCall = function(kind, fn) if kind == 0 then hooks[#hooks + 1] = fn end end
C_Item.GetItemInfoInstant = function(l) return X.ItemID(l) or l, "", "", l == 5 and "" or "INVTYPE_NECK", 134400, 4, 0 end
UnitLevel = function() return 60 end
GetCursorPosition = function() return 100, 100 end
CF_NS.Journal.LEFT_OUT = {}      -- these tests use Molten Core
T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(2)
local f = CF:Feature("journal", "itemSources"); f:Set(true); f:Set(false); f:Set(true)
assert(#hooks >= 1)
local tt = CreateFrame("GameTooltip", "DropTip", UIParent)
local lines = {}
tt.AddLine = function(_, text) lines[#lines + 1] = text end
local function Tip(id)
    lines = {}; if tt._scripts.OnTooltipCleared then tt._scripts.OnTooltipCleared(tt) end
    for _, fn in ipairs(hooks) do fn(tt, { id = id }); fn(tt, { id = id }) end
    return table.concat(lines, "\n")
end
local text = Tip(18814)
assert(text:find("^Drops from Ragnaros %(Molten Core%), [%d.]+%%$"), text)
assert(Tip(5) == "" and Tip(987654) == "")
f:SetOpt("show", "SHIFT"); assert(Tip(18814) == ""); f:SetOpt("show", "ALWAYS"); f:Set(false); assert(Tip(18814) == "")

-- The panel
local guid, name, dead, over = "Creature-0-1-409-1-11502-0001", "Ragnaros", false, false
UnitExists = function(u) return u == "target" and guid ~= nil or u == "mouseover" and over or u == "player" end
UnitGUID = function(u) return u == "player" and "Player-1-1" or guid end
UnitName = function(u) if u == "player" then return "Tester" end return name end
UnitIsPlayer = function() return false end; UnitIsDead = function() return dead end
local loot = CF:Feature("journal", "bossLoot"); loot:Set(true); T.run(20, 0.05)
T.fire("PLAYER_TARGET_CHANGED"); T.run(5, 0.05)
local panel = J.BossLootPanel()
assert(panel:IsShown() and panel.boss.name == "Ragnaros" and panel.rows[1]:IsShown() and panel.rows[1].id)
for n = 1, 8 do local r = panel.rows[n]; local g = r:IsShown() and J.LootWorth(r.id); assert(not g or not g.why or g.late, "a warrior can use it") end
panel.rows[1]._scripts.OnEnter(panel.rows[1]); panel.rows[1]._scripts.OnClick(panel.rows[1]); assert(not panel:IsShown())
dead = true; T.fire("PLAYER_TARGET_CHANGED"); assert(not panel:IsShown()); dead = false
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.fire("PLAYER_TARGET_CHANGED"); assert(not panel:IsShown(), "not in a fight")
ConvrgeForeverBossLoot._scripts.OnClick(ConvrgeForeverBossLoot); assert(panel:IsShown(), "the key does"); T.run(1)
ConvrgeForeverBossLoot._scripts.OnClick(ConvrgeForeverBossLoot); assert(not panel:IsShown())
-- Hidden names: only the fight you were last in, and only inside
guid, name = SECRET, SECRET
T.fire("ENCOUNTER_START", 672, "Ragnaros", 9, 40)
ConvrgeForeverBossLoot._scripts.OnClick(ConvrgeForeverBossLoot); assert(not panel:IsShown())
IsInInstance = function() return true, "raid" end
ConvrgeForeverBossLoot._scripts.OnClick(ConvrgeForeverBossLoot); assert(panel:IsShown())
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); panel:Hide()
-- Under the mouse: gone with it
guid, name, over = "Creature-0-1-1-1-1-1", "Ragnaros", true; loot:SetOpt("when", "HOVER")
T.fire("PLAYER_TARGET_CHANGED"); assert(not panel:IsShown())
T.fire("UPDATE_MOUSEOVER_UNIT"); assert(panel:IsShown() and panel.hover, "by name")
over = false; panel._scripts.OnUpdate(panel, 1); assert(not panel:IsShown())
name, over = "Kobold", true; T.fire("UPDATE_MOUSEOVER_UNIT"); assert(not panel:IsShown())
loot:Set(false)
