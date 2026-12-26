-- Upgrades & best in slot: what a piece of gear would do for you, on its tooltip.
--
--   X.Judge(link, spec, known)   what an item is to a spec (yours when left out), kept until spec, weights or
--                                worn gear change:
--                                  { percent, gain, slot, over, unknown }  against what's worn (X.Compare)
--                                  { why, level }   can't be used: a few words; level when only that is missing
--                                  { worn = true }  it's on you
--                                false: not gear. nil: the game is still loading it.
--                                known: only what was worked out before, for use in combat
--   X.SlotsOf(item)              the slots it can go in, from its kind; both = true for two-handed
--   X.OnJudge(fn)                fn() when what was kept is thrown away
--
-- Your other characters: what they wore when they were last played while this was on.
-- Saved: db.chars[charKey] = { name, class, realm, side, spec, level, gear = { [slot] = link }, t }

local _, CF = ...
local X = CF.Best
local M = CF.modules.best
local W, Plain = CF.W, CF.Plain

local GREEN, GREY, RED, NOTE = { 0.4, 0.87, 0.4 }, { 0.65, 0.65, 0.65 }, { 1, 0.45, 0.45 }, { 0.6, 0.8, 1 }
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16, both = true }, INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 }, INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 },
    INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local LAST = 18

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function ID(item) return type(item) == "number" and item or type(item) == "string" and tonumber(item:match("item:(%d+)")) or nil end

function X.SlotsOf(item)
    local loc = item and Plain((select(4, C_Item.GetItemInfoInstant(item))))
    return loc and SLOTS[loc] or nil
end

---------------------------------------------------------------------------
-- Judging, once per item and spec
---------------------------------------------------------------------------
local kept, count = {}, 0           -- [spec][link] = the answer
local watchers = {}
local function Forget()
    wipe(kept)
    count = 0
    for _, fn in ipairs(watchers) do CF.Try("upgrades", fn) end
end
function X.OnJudge(fn) watchers[#watchers + 1] = fn end
local listening
-- The first question starts it: every file here has loaded by then.
local function Listen()
    if listening then return end
    listening = true
    if X.OnChange then X.OnChange(Forget) end
    CF.On("PLAYER_LEVEL_UP", Forget)
    CF.On("SKILL_LINES_CHANGED", function() if not InCombatLockdown() then Forget() end end)       -- a weapon skill learned
end

-- ID and random suffix: what makes two pieces the same.
local function Same(a, b)
    if ID(a) ~= ID(b) then return false end
    local at = "item:%d+:[^:]*:[^:]*:[^:]*:[^:]*:[^:]*:(%-?%d+)"
    return (tostring(a):match(at) or "0") == (tostring(b):match(at) or "0")
end
-- With two slots it could go in (rings), a second one may still be an upgrade.
local function Worn(link)
    for _, slot in ipairs(X.SlotsOf(link)) do
        local on = Text(GetInventoryItemLink("player", slot))
        if not (on and Same(on, link)) then return false end
    end
    return true
end

local function Judged(link, spec)
    if not X.SlotsOf(link) then return false end
    local name, _, _, _, need = C_Item.GetItemInfo(link)
    if not Plain(name) then return nil end
    need = Num(need) or 0
    local level = Num(UnitLevel("player")) or 0
    local ok, why, kind = X.Usable(link, spec)
    if not ok then return { why = why or "It can't be used.", level = kind == "level" and need > level and need or nil } end
    if spec == X.Spec() and Worn(link) then return { worn = true } end
    local c = X.Compare(link, spec)
    if not c then return nil end
    if c.worn then return { worn = true } end
    return { percent = Num(c.percent), gain = Num(c.gain) or 0, slot = c.slot, over = c.over, unknown = c.unknown and true or nil,
        level = need > level and need or nil }
end

function X.Judge(link, spec, known)
    if not (X.Spec and X.Usable and X.Compare) then return nil end
    spec = spec or X.Spec()
    if not (link and spec) then return nil end
    Listen()
    local of = kept[spec]
    if of and of[link] ~= nil then return of[link] end
    if known then return nil end
    local ok, out = CF.Try("upgrades", Judged, link, spec)
    if not ok then out = false end
    if out == nil then return nil end
    if count > 1500 then wipe(kept); count = 0 end        -- the auction house has thousands
    kept[spec] = kept[spec] or {}
    kept[spec][link], count = out, count + 1
    return out
end

---------------------------------------------------------------------------
-- Your other characters
---------------------------------------------------------------------------
local feature

local function CharKey()
    local name, ruleset = CF.PlayerName(), CF.Ruleset()
    return name and ruleset and CF.KeyName(name) .. "-" .. ruleset or nil
end

local function Chars() M.db.chars = M.db.chars or {}; return M.db.chars end

local function Snapshot()
    local key, spec = CharKey(), X.Spec and X.Spec()
    if not (key and spec) then return end
    local gear = {}
    for slot = 1, LAST do
        if slot ~= 4 then gear[slot] = Text(GetInventoryItemLink("player", slot)) end
    end
    if not next(gear) then return end           -- not there yet right after logging in
    Chars()[key] = { name = CF.PlayerName(), class = Plain((select(2, UnitClass("player")))), realm = CF.Ruleset(),
        side = Plain((UnitFactionGroup("player"))), spec = spec, level = Num(UnitLevel("player")), gear = gear, t = time() }
end
local function SnapshotSoon(f)
    if f.saving then return end
    f.saving = true
    f:After(2, function() f.saving = nil; Snapshot() end)
end

local function Kind(link) return link and Plain((select(4, C_Item.GetItemInfoInstant(link)))) or nil end

-- What it would add to a saved character: a share of all their gear. nil: no use, or it can't be told.
local function ForChar(c, link)
    local need = Num((select(5, C_Item.GetItemInfo(link))))
    if not need or not c.level or need > c.level then return nil end
    local ok = X.Usable(link, c.spec, c.level)
    if not ok then return nil end
    local new, slots, id = X.Score(link, c.spec, c.level), X.SlotsOf(link), ID(link)
    if not (new and slots) then return nil end
    local total, at = 0, {}
    for slot, on in pairs(c.gear) do
        at[slot] = X.Score(on, c.spec, c.level)
        if not at[slot] then return nil end        -- still loading, or not known any more
        if ID(on) == id then return nil end
        total = total + at[slot]
    end
    local was
    if slots.both then was = (at[16] or 0) + (at[17] or 0)
    else
        local twoHanded = Kind(c.gear[16]) == "INVTYPE_2HWEAPON"
        for _, slot in ipairs(slots) do
            if (slot == 16 or slot == 17) and twoHanded then return nil end         -- one hand against two says nothing
            -- A second one-hander only for who holds two already
            if not (slot == 17 and Kind(link) == "INVTYPE_WEAPON" and not (Kind(c.gear[17]) or ""):find("WEAPON")) then
                was = math.min(was or math.huge, at[slot] or 0)
            end
        end
    end
    if not was then return nil end
    return new - was, total > 0 and (new - was) / total * 100 or nil
end

-- { { name, class, spec, gain, percent }, ... } for whom it's better, the most first
local others = {}
function X.ForOthers(link)
    if others[link] then return others[link] end
    local out, me, realm, side = {}, CharKey(), CF.Ruleset(), Plain((UnitFactionGroup("player")))
    if not (X.Usable and X.Score) then return out end
    for key, c in pairs(Chars()) do
        if key ~= me and c.realm == realm and c.side == side and type(c.gear) == "table" and c.spec then
            local gain, percent = ForChar(c, link)
            if gain and gain > 0 and (not percent or percent >= 0.05) then
                out[#out + 1] = { name = c.name or key, class = c.class, spec = c.spec, gain = gain, percent = percent }
            end
        end
    end
    table.sort(out, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.name < b.name end)
    others[link] = out
    return out
end
X.OnJudge(function() wipe(others) end)

---------------------------------------------------------------------------
-- The lines
---------------------------------------------------------------------------
local function SpecName(key)
    for _, s in ipairs(X.Specs(key:match("^(%u+)"))) do if s.key == key then return s.name end end
    return key
end
local function ClassName(class)
    local names = LOCALIZED_CLASS_NAMES_MALE
    return type(names) == "table" and class and names[class] or class and class:sub(1, 1) .. class:sub(2):lower() or ""
end
-- "Fire Mage"
function X.SpecLabel(key)
    local name, class = SpecName(key), ClassName(key:match("^(%u+)"))
    return name:find(class, 1, true) and name or name .. " " .. class
end

function X.GainText(j)
    if j.percent then
        if math.abs(j.percent) < 0.05 then return "About the same", GREY end
        return ("%+.1f%%"):format(j.percent), j.percent > 0 and GREEN or RED
    end
    if j.gain == 0 then return "About the same", GREY end
    return j.gain > 0 and "Better" or "Worse", j.gain > 0 and GREEN or RED
end

local function Over(j)
    if not j.over then return " (nothing there now)" end
    local name = Plain((C_Item.GetItemInfo(j.over)))
    return name and (" (over %s)"):format(name) or ""
end

-- Whether the tooltip's item can't leave you: it's bound, or will be. The second value: it's one you have on.
local function Bound(tt, link)
    local info = tt.GetProcessingTooltipInfo and tt:GetProcessingTooltipInfo() or tt.GetPrimaryTooltipInfo and tt:GetPrimaryTooltipInfo()
    if type(info) == "table" and not CF.IsSecret(info) then
        local from, args = Plain(info.getterName), Plain(info.getterArgs)
        if from == "GetInventoryItem" then return true, type(args) == "table" and Plain(args[1]) == "player" end
        if from == "GetBagItem" and type(args) == "table" and Num(args[1]) and Num(args[2]) then
            local item = C_Container.GetContainerItemInfo(Num(args[1]), Num(args[2]))
            if item and Plain(item.isBound) ~= false then return true end
        end
    end
    local kind = Num((select(14, C_Item.GetItemInfo(link))))
    return kind == 1 or kind == 4               -- binds when picked up, quest item
end

local function Line(tt, text, c) tt:AddLine(text, c[1], c[2], c[3]) end

local function Mine(f, tt, link, id, spec, on)
    local j = X.Judge(link, spec, InCombatLockdown())
    if not j then return end
    if j.why and not j.level then
        if f:Opt("why") then Line(tt, ("%s: %s"):format(X.SpecLabel(spec), j.why), GREY) end
        return
    end
    if j.why then
        Line(tt, ("For %s at level %d"):format(X.SpecLabel(spec), j.level), GREY)
    elseif not j.worn and not on then
        local text, c = X.GainText(j)
        text = ("%s for %s%s"):format(text, X.SpecLabel(spec), Over(j))
        if j.level then text = ("At level %d: %s"):format(j.level, text) end
        Line(tt, text, c)
        if j.unknown then Line(tt, "plus an effect we can't weigh", GREY) end
    end
    if f:Opt("rank") and X.Place then
        if j.place == nil then local ok, n = CF.Try("best in slot", X.Place, id, spec); j.place = ok and Num(n) or false end
        if j.place then Line(tt, j.place == 1 and "The best we know for this slot" or ("Number %d we know for this slot"):format(j.place), NOTE) end
    end
end

local function Specs(tt, link, spec)
    if InCombatLockdown() then return end
    local found = {}
    for _, s in ipairs(X.Specs(spec:match("^(%u+)"))) do
        if s.key ~= spec then
            local j = X.Judge(link, s.key)
            if j and j.percent and j.percent >= 0.05 and not j.level then found[#found + 1] = { s.name, j.percent } end
        end
    end
    table.sort(found, function(a, b) return a[2] > b[2] end)
    for i = 1, math.min(3, #found) do Line(tt, ("%+.1f%% for %s"):format(found[i][2], found[i][1]), GREY) end
end

local function Others(tt, link)
    if InCombatLockdown() and not others[link] then return end
    local list = X.ForOthers(link)
    for i = 1, math.min(4, #list) do
        local o = list[i]
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[o.class]
        tt:AddLine(("%s for %s, %s"):format(o.percent and ("%+.1f%%"):format(o.percent) or "Better", o.name, SpecName(o.spec)), c and c.r or 1, c and c.g or 1, c and c.b or 1)
    end
end

local drawn = setmetatable({}, { __mode = "k" })
local function Draw(tt, data)
    local f = feature
    if not f.active or tt == ShoppingTooltip1 or tt == ShoppingTooltip2 or tt == ItemRefShoppingTooltip1 or tt == ItemRefShoppingTooltip2 then return end
    local id = Num(data.id)
    if not id or not X.SlotsOf(id) or drawn[tt] == id then return end          -- some tooltips are run twice for one item
    if drawn[tt] == nil then tt:HookScript("OnTooltipCleared", function(self) drawn[self] = 0 end) end
    drawn[tt] = id
    local link, spec = Text(data.hyperlink) or "item:" .. id, X.Spec and X.Spec()
    if not (spec and X.Usable and X.Compare) then return end
    CF.Tips.Details(f, tt, "what it's worth to you", function(to)
        local bound, on = Bound(to, link)
        Mine(f, to, link, id, spec, on)
        if f:Opt("specs") then Specs(to, link, spec) end
        if f:Opt("alts") and not bound then Others(to, link) end
        local want = f:Opt("wanted") and X.Wanted and X.Wanted(id)
        if want then Line(to, type(want) == "string" and want or "On your list", { 1, 0.82, 0 }) end
    end)
end

local hooked
feature = CF:NewFeature("best", {
    key = "upgradeTips", page = "upgrades", label = "Upgrades on tooltips",
    tip = "What a piece of gear would add to all you're wearing, as a percentage, by the stat weights of your spec. They're our own estimates, or yours if you "
        .. "changed them, and effects they can't weigh are said.",
    options = {
        { key = "show", label = "Show", kind = "choice", default = "ALWAYS", choices = CF.Tips.SHOW },
        { key = "hint", label = "Mention the key on tooltips", default = false, when = function(f) return f:Opt("show") ~= "ALWAYS" end },
        { key = "why", label = "Say why you can't use something", default = true },
        { key = "specs", label = "Also your class's other specs, when it's better for them", default = false },
        { key = "alts", label = "Also my other characters", default = false,
          tip = "Against what they wore when you last played them with this on: same ruleset and side, and only what can still be traded or mailed." },
        { key = "rank", label = "Its place among the best we know for the slot", default = true },
        { key = "wanted", label = "Say when it's on my best in slot list", default = true },
        { label = "Forget the other characters' gear", kind = "button", width = 230, click = function()
            local me = CharKey()
            for key in pairs(Chars()) do if key ~= me then Chars()[key] = nil end end
            wipe(others)
        end },
    },
    events = { PLAYER_EQUIPMENT_CHANGED = SnapshotSoon, PLAYER_LEVEL_UP = SnapshotSoon, PLAYER_ENTERING_WORLD = SnapshotSoon },
    Enable = function(f)
        f.saving = nil
        if not hooked then
            hooked = true
            CF.Tips.On("Item", Draw)
            X.OnJudge(function() if f.active then SnapshotSoon(f) end end)      -- a new spec
        end
        SnapshotSoon(f)
    end,
})
