-- before: ConvrgeForeverDB = { modules = { hud = true } }; T.class = "ROGUE"
-- Recent casts and the summary after a fight, the focus cast bar with plain and hidden
-- values, and the spell queue window.
local CF = CF_NS
local function Get(key) return assert(CF:Feature("hud", key), key) end
local function Near(a, b, what) assert(math.abs(a - b) < 0.02, ("%s: %s, not %s"):format(what, tostring(a), tostring(b))) end

-- Bars whose fill can be anchored to, and what's given to them when it's hidden
local Create = CreateFrame
CreateFrame = function(kind, ...)
    local f = Create(kind, ...)
    local function FromBoolean(self, v, yes, no) self.fromHidden = { v, yes, no } end
    f.SetAlphaFromBoolean = FromBoolean
    if kind == "StatusBar" then
        local fill = Create("Frame", nil, f)
        fill.SetVertexColor = function(self, ...) self.color = { ... } end
        fill.SetVertexColorFromBoolean = FromBoolean
        f.GetStatusBarTexture = function() return fill end
        f.CreateTexture = function(self) local t = Create("Texture", nil, self); t.SetAlphaFromBoolean = FromBoolean; return t end
    end
    return f
end
CreateColor = function(...) return { ... } end
local cvars = { SpellQueueWindow = "400" }
GetCVar = function(k) return cvars[k] end
SetCVar = function(k, v) cvars[k] = v end
local latency = 80
GetNetStats = function() return 0, 0, 20, latency end
local cd = {}       -- [spell] = cooldown info
C_Spell.GetSpellCooldown = function(id) return cd[id] end
C_Spell.IsAutoRepeatSpell = function(id) return id == 75 end
C_Spell.GetSpellInfo = function(n) return { name = n, spellID = 1766 } end
C_SpellBook = { IsSpellKnown = function(id) return id == 1766 end }
T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD")

---------------------------------------------------------------------------
-- Recent casts
---------------------------------------------------------------------------
local gcd = Get("gcd")
local n = 0
local function Sent(id, hidden) n = n + 1; T.fire("UNIT_SPELLCAST_SENT", "player", "Foe", hidden and SECRET or "cast" .. n, id) return hidden and SECRET or "cast" .. n end
local function Instant(id, hidden) local c = Sent(id, hidden); T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", c, id) end
gcd:Set(true)
local box
for _, f in ipairs(T.frames) do for i = 1, 1 do local p = f._points[i]; if p and p[5] == -260 then box = f end end end
assert(box and not box:IsShown())
Instant(10); assert(not box:IsShown(), "only in combat")
T.combat = true; T.fire("PLAYER_REGEN_DISABLED")
T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "proc", 11); assert(not box:IsShown(), "nobody asked for that one")
Instant(75); assert(not box:IsShown(), "Auto Shot")
gcd:SetOpt("hidden", "Bandage, spell 12"); Instant(12); assert(not box:IsShown(), "left out by name")
Instant(10); assert(box:IsShown() and box:GetScript("OnUpdate"))
T.run(12); assert(not box:IsShown() and not box:GetScript("OnUpdate"), "all of it has moved off")
Instant(SECRET, true); assert(box:IsShown(), "a hidden cast still shows")
T.run(12)
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(1)

-- A 20 second fight: 1 second casts at 0 and 4, a 3 second cast at 10
gcd:SetOpt("summary", true)
cd[61304] = { startTime = 0, duration = 0 }
T.combat = true; T.fire("PLAYER_REGEN_DISABLED")
Instant(10); T.run(4); Instant(10); T.run(6)
UnitCastingInfo = function(u) if u == "player" then return "Heal", "Heal", 1, T.now * 1000, (T.now + 3) * 1000 end end
Sent(20); T.fire("UNIT_SPELLCAST_START", "player", "cast" .. n, 20); UnitCastingInfo = nil
T.run(3); T.fire("UNIT_SPELLCAST_STOP", "player"); T.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast" .. n, 20)
T.run(7); T.combat = false; T.fire("PLAYER_REGEN_ENABLED")
local said = T.printed[#T.printed]
assert(said:find("25%% of 20 s") and said:find("Idle for 15 s") and said:find("longest gap was 7.0 s"), said)
local before = #T.printed
T.fire("PLAYER_REGEN_DISABLED"); T.run(3); T.fire("PLAYER_REGEN_ENABLED"); assert(#T.printed == before, "too short to talk about")
CF.Layout.Open(); assert(box:IsShown()); CF.Layout.Close(); assert(not box:IsShown())
gcd:Set(false); Instant(10); assert(not box:IsShown())

---------------------------------------------------------------------------
-- The focus's cast
---------------------------------------------------------------------------
local focus, F = Get("focusCast"), CF.HUD.FocusCast
local cast, channel, foe
UnitCastingInfo = function(u) if u == "focus" and cast then return unpack(cast, 1, 9) end end
UnitChannelInfo = function(u) if u == "focus" and channel then return unpack(channel, 1, 8) end end
UnitCanAttack = function() return foe end
UnitSpellTargetName = function() return SECRET end
UnitNameFromGUID = function(g) return g == SECRET and SECRET or "Stabby" end
local left = 2
C_Spell.GetSpellCooldownDuration = function(_, own) assert(own, "without the global cooldown"); return { GetRemainingDuration = function() return left end } end
foe = true
focus:Set(true)
assert(F.kick == 1766 and not F.box:IsShown())
local function Begin(shield)
    cast = { "Fireball", "Fireball", 1, T.now * 1000, (T.now + 4) * 1000, false, "g", shield, 133 }
    T.fire("UNIT_SPELLCAST_START", "focus")
end
cd[1766] = { isActive = false }
Begin(false); T.run(1)
assert(F.box:IsShown() and F.bar.label._text == "Fireball" and F.bar.value._text == "3.0" and F.target._text == SECRET)
Near((F.bar.sb._value - F.bar.sb._min) / (F.bar.sb._max - F.bar.sb._min), 0.25, "a second in")
assert(F.ready == true and not F.mark:IsShown())
cd[1766] = { isActive = true, isOnGCD = false }; T.fire("SPELL_UPDATE_COOLDOWN"); T.run(0.25)
assert(F.ready == false and F.mark:IsShown() and F.mark._max == 4 and F.mark._value == 2, "back in two of the four seconds")
cd[1766] = { isActive = true, isOnGCD = true }; T.fire("SPELL_UPDATE_COOLDOWN"); assert(F.ready and not F.mark:IsShown())
T.fire("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", "focus"); assert(F.shield:GetAlpha() == 1)
focus:SetOpt("hideShielded", true); T.fire("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", "focus"); assert(F.body:GetAlpha() == 0)
T.fire("UNIT_SPELLCAST_INTERRUPTIBLE", "focus"); assert(F.body:GetAlpha() == 1); focus:SetOpt("hideShielded", false)
cast = nil; T.fire("UNIT_SPELLCAST_INTERRUPTED", "focus", "g", 133, "Player-1"); T.fire("UNIT_SPELLCAST_STOP", "focus")
assert(F.box:IsShown() and F.bar.label._text == "Interrupted by Stabby")
T.run(1.5); assert(not F.box:IsShown() and not F.box:GetScript("OnUpdate"))
Begin(false); cast = nil; T.fire("UNIT_SPELLCAST_STOP", "focus"); assert(not F.box:IsShown())

-- Friends, and an interrupt on cooldown
foe = false; Begin(false); assert(not F.box:IsShown(), "a friend"); foe = SECRET; Begin(false); assert(F.box:IsShown(), "can't tell"); foe = true
focus:SetOpt("hideNotReady", true); cd[1766] = { isActive = true }; T.fire("SPELL_UPDATE_COOLDOWN"); assert(F.box:GetAlpha() == 0)
cd[1766] = { isActive = false }; T.run(0.25); assert(F.box:GetAlpha() == 1, "noticed without an event")

-- Everything hidden: it goes to the bar as it is and is never looked at
local real = type
local hiddenNumbers = false
type = function(v) if hiddenNumbers and v == SECRET then return "number" end return real(v) end
T.combat = true; hiddenNumbers = true
UnitCastingDuration = function() return { GetRemainingDuration = function() return SECRET end, GetTotalDuration = function() return SECRET end } end
cd[1766] = { isActive = true }; left = SECRET
focus:SetOpt("hideNotReady", false)
cast = { SECRET, SECRET, SECRET, SECRET, SECRET, false, SECRET, SECRET, SECRET }
local formatted
F.bar.value.SetFormattedText = function(_, f, v) formatted = v end
T.fire("UNIT_SPELLCAST_START", "focus"); T.run(0.5)
assert(F.box:IsShown() and F.bar.sb._min == SECRET and F.bar.sb._max == SECRET and F.bar.label._text == SECRET)
assert(formatted == SECRET and F.shield.fromHidden[1] == SECRET and F.body.fromHidden[1] == SECRET)
assert(F.mark:IsShown() and F.mark._value == SECRET and F.mark._max == SECRET)
T.sound = nil; focus:SetOpt("sound", "ping"); T.fire("UNIT_SPELLCAST_START", "focus"); assert(not T.sound, "interrupt not ready")
cd[1766] = { isActive = false }; T.fire("UNIT_SPELLCAST_START", "focus"); assert(T.sound)
-- A channel that ends by itself isn't called interrupted when that's hidden
cast, channel = nil, { SECRET, SECRET, SECRET, SECRET, SECRET, false, SECRET, SECRET }
T.fire("UNIT_SPELLCAST_CHANNEL_START", "focus"); assert(F.box:IsShown() and F.kind == "channel")
channel = nil; T.fire("UNIT_SPELLCAST_CHANNEL_STOP", "focus", SECRET, SECRET, SECRET); assert(not F.box:IsShown())
hiddenNumbers = false; type = real; T.combat = false
channel = { "Drain", "Drain", 1, T.now * 1000, (T.now + 4) * 1000, false, false, 1 }
T.fire("PLAYER_FOCUS_CHANGED"); T.run(1); Near(F.bar.sb._value / F.bar.sb._max, 0.75, "a channel empties")
CF.Layout.Open(); assert(F.bar.label._text == "Focus cast"); CF.Layout.Close(); assert(F.bar.label._text == "Drain")
focus:Set(false); assert(not F.box:IsShown()); T.fire("UNIT_SPELLCAST_CHANNEL_START", "focus"); assert(not F.box:IsShown())

---------------------------------------------------------------------------
-- The spell queue window
---------------------------------------------------------------------------
local queue = Get("spellQueue")
queue:Set(true)
assert(cvars.SpellQueueWindow == "230" and CF.db.hud.cvars.spellQueue.SpellQueueWindow == "400", "80 and 150")
latency = 95; T.run(300); assert(cvars.SpellQueueWindow == "230", "too small a change")
latency = 0; T.run(300); assert(cvars.SpellQueueWindow == "230", "unknown: left alone")
latency = 700; T.run(300); assert(cvars.SpellQueueWindow == "400", "never above the game's most")
queue:SetOpt("mode", "own"); assert(cvars.SpellQueueWindow == "250")
T.combat = true; queue:SetOpt("ms", 100); assert(cvars.SpellQueueWindow == "250", "after combat")
T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); assert(cvars.SpellQueueWindow == "100")
queue:Set(false); assert(cvars.SpellQueueWindow == "400" and not CF.db.hud.cvars, "yours is back")
-- Switched off by a new profile: nothing told the feature
CF.db.hud.cvars = { spellQueue = { SpellQueueWindow = "333" }, other = { a = "1" } }
T.fire("PLAYER_ENTERING_WORLD"); assert(cvars.SpellQueueWindow == "333" and CF.db.hud.cvars.other, "only our own")
