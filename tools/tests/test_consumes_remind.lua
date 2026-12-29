-- before: T_CLASS = "PRIEST"; T.class = "PRIEST"; ConvrgeForeverDB = { modules = { consumes = true } }
-- Buff reminders (missing only when that's certain) and profession cooldowns.
local CF = CF_NS
local M, f = CF.modules.consumes, CF:Feature("consumes", "buffRemind")
local count, mine, theirs, group = {}, {}, {}, nil
C_Item.GetItemCount = function(id) return count[id] or 0 end
C_UnitAuras.GetPlayerAuraBySpellID = function(id) return mine[id] and { expirationTime = mine[id] } end
C_UnitAuras.GetAuraDataByIndex = function() end
C_UnitAuras.GetUnitAuraBySpellID = function(_, id) return theirs[id] and {} end
C_SpellBook = { IsSpellKnown = function(id) return id == 1243 or id == 1244 or id == 588 end }
function IsInGroup() return group ~= nil end
function UnitExists(u) return u == "player" or u == "party1" and group ~= nil end
function UnitIsUnit(a, b) return a == b end
function UnitIsConnected() return true end
function UnitIsVisible() return true end
function UnitIsDeadOrGhost() return false end
function UnitClass(u) if u == "player" then return "Priest", "PRIEST", 5 end if u == "party1" then return group, group, 11 end end
local function Rows()
    local out = {}
    if not (_G.ConvrgeForeverBuffRemind and _G.ConvrgeForeverBuffRemind:IsShown()) then return out end
    for i = 1, 12 do
        local b = _G["ConvrgeForeverBuffRemind" .. i]
        if b and b:IsShown() then out[b.row.key] = b; out[#out + 1] = b end
    end
    return out
end
local function Now() T.fire("PLAYER_REGEN_ENABLED"); T.run(1); return Rows() end

T.fire("PLAYER_LOGIN"); T.run(1)
f:Set(true)
local r = Now()
assert(r.fort and r.innerFire and #r == 2, "own buffs you know, nothing you don't carry: " .. #r)
assert(r.fort:GetAttribute("type1") == "spell" and r.fort:GetAttribute("spell") == "Spell 1244" and r.fort:GetAttribute("unit") == "player")
mine[1243], mine[588] = 0, T.now + 600
assert(#Now() == 0)
mine[588] = T.now + 60
r = Now(); assert(#r == 1 and r.innerFire.icon.count:GetText() ~= "", "about to end")
f:SetOpt("before", 0); assert(#Now() == 0)

-- Not known is never missing.
mine = {}
C_Secrets = { ShouldSpellAuraBeSecret = function() return true end }; assert(#Now() == 0); C_Secrets = nil
T.restricted = 1; assert(#Now() == 0); T.restricted = nil
assert(#Now() == 2)
T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.fire("BAG_UPDATE_DELAYED"); T.run(10); T.combat = false

-- Items: food, a scroll that a better buff makes useless
mine[1244], mine[588] = 0, 0
count[13931], count[954], count[1180] = 3, 1, 1
r = Now()
assert(r.food and r.food:GetAttribute("item") == "item:13931" and r.scrollStrength and not r.scrollStamina and #r == 2)
count[954], count[1180] = nil, nil

-- The group: what others could give, and who lacks yours
f:SetOpt("food", false)
group = "DRUID"
r = Now()
assert(r.wild and not r.wild:GetAttribute("type1") and r.fort and r.fort:GetAttribute("unit") == "party1" and #r == 2)
theirs[10938], mine[21850] = true, 0
assert(#Now() == 0)
mine[21850] = nil
r = Now(); assert(#r == 1)
r.wild:GetScript("PostClick")(r.wild, "RightButton", false); T.run(1); assert(#Rows() == 0, "put off")
T.fire("PLAYER_ENTERING_WORLD"); T.run(1); assert(#Rows() == 1)

-- When and where
IsResting = function() return true end
assert(#Now() == 0)
T.fire("READY_CHECK"); T.run(1); assert(#Rows() == 1, "a ready check, even in an inn")
T.run(70); assert(#Rows() == 0)
IsResting = function() return false end
f:SetOpt("when", "MOMENTS"); assert(#Now() == 0)
IsInInstance = function() return true, "party" end
T.fire("PLAYER_ENTERING_WORLD"); T.run(1); assert(#Rows() == 1); T.run(70); assert(#Rows() == 0)
f:SetOpt("when", "ALWAYS"); f:SetOpt("dungeons", false); assert(#Now() == 0)
f:Set(false); T.run(1); assert(#Rows() == 0)

-- Profession cooldowns
local c = CF:Feature("consumes", "professionCooldowns")
local clock, cool = os.time(), {}
time = function() return math.floor(clock + T.now) end
T.now = 100000
C_Spell.GetSpellCooldown = function(id) local x = cool[id]; return x or { startTime = 0, duration = 0 } end
local other = { name = "Alt", class = "MAGE", ready = { mooncloth = time() + 100 }, told = {} }
M.db.crafts = { ["Alt-#70"] = other }
c:Set(true); T.run(3)
local key = "Tester-#70"
assert(not M.db.crafts[key], "no such profession")
C_SpellBook.IsSpellKnown = function(id) return id == 17187 or id == 17559 end
T.fire("TRADE_SKILL_SHOW"); T.run(2)
assert(M.db.crafts[key].ready.transmute == 0 and not M.db.crafts[key].ready.mooncloth)
-- Made one: the table's time, then the game's.
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 17187)
assert(M.db.crafts[key].ready.transmute == time() + 47 * 3600)
cool[17187] = { startTime = T.now, duration = 40 }; T.run(3)
assert(M.db.crafts[key].ready.transmute > time() + 1000, "a short one is the global cooldown")
cool[17559] = { startTime = T.now, duration = 400 }; T.fire("TRADE_SKILL_SHOW"); T.run(2)
local ends = M.db.crafts[key].ready.transmute
assert(math.abs(ends - time() - 398) <= 2)
cool[17559] = { startTime = SECRET, duration = SECRET }; T.fire("TRADE_SKILL_SHOW"); T.run(2)
assert(M.db.crafts[key].ready.transmute == ends, "hidden: kept")
cool = {}
local function Said(what)
    local n = 0
    for _, l in ipairs(T.printed) do if l:find("off cooldown: " .. what, 1, true) then n = n + 1 end end
    return n
end
assert(Said("Mooncloth (Alt)") == 0)
T.run(130, 1); assert(Said("Mooncloth (Alt)") == 1 and Said("Transmute") == 0)
T.run(400, 1); assert(Said("Transmute") == 1 and Said("Mooncloth (Alt)") == 1, "once each")
-- The profession window knows for sure.
M.db.crafts[key].ready.transmute = time() + 9999
C_TradeSkillUI = { GetRecipeInfo = function(id) return { learned = id == 17187 } end, GetRecipeCooldown = function() end }
T.fire("TRADE_SKILL_LIST_UPDATE"); T.run(2); assert(M.db.crafts[key].ready.transmute == 0)
CF.Open("consumes", "remind")
c:Set(false)

-- EllesmereUI's reminders
EllesmereUI = {}
_EABR_AceDB = { profile = { display = {} } }
T.addons = { EllesmereUI = true, EllesmereUIAuraBuffReminders = true }
local e = CF.Overlaps.For("consumes", "buffRemind")
f:Set(true); assert(CF.Overlaps.State(e) == "both")
assert(CF.Overlaps.UseOurs(e) and _EABR_AceDB.profile.display.remindersEnabled == false and CF.Overlaps.State(e) == "ours")
