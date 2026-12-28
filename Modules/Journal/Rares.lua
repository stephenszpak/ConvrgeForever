-- Journal & Discovery: rare creatures. Pins, a list, and a call when one is near.
--
-- Works with no feature on:
--   J.Rares(map)       see Journal.lua; also id (the same as npc), top (highest level), elite, classic = true when its
--                      places are only Classic's, back = { from, to } minutes until it's up again in Classic,
--                      loot = { itemIDs } known from Classic, map, learned = true when only you have seen it
--   J.Rare(npcID)      one of them, or nil
--   J.AllRares()       every one, dungeons included (those have dungeon = the instance's map, and no spots)
--   J.SmallWindow(name, title, w, h)   a plain movable window of ours, closed by Escape
--
-- The list is RareData.lua's. While a feature here is on, rares you meet are added to it, and so is where they stood:
--   db.raresMet[npcID] = "name~level~r or e~map:xxxyyy,map:xxxyyy"     (three digits each, like the data)
--   db.raresDown[ruleset][npcID] = server time one was last found dead by any of your characters
--   db.raresBack[npcID] = seconds: the shortest time after that it stood there again
-- There's no combat log for addons, so a death is known from the loot window or from having it as your target.
-- Whoever killed it, and which copy of the zone it was in, isn't known.

local _, CF = ...
local J, T, W = CF.Journal, CF.Map, CF.W
local M = CF.modules.journal
local Plain, Number, D = CF.Plain, T.Number, CF.RARES
local C, GREY, YELLOW = W.C, W.GREY, W.YELLOW
local floor, max, min = math.floor, math.max, math.min

local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local MOST_MET, MOST_SPOTS = 400, 6

local function Say(text) CF.Print(text, "Rares") end

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
local byID, byName, byMap, all

local function Spots(text)
    local out = {}
    for x, y in text:gmatch("(%d%d%d)(%d%d%d)") do out[#out + 1] = { x / 1000, y / 1000 } end
    return out
end

local function Add(r, key)
    byMap[key] = byMap[key] or {}
    table.insert(byMap[key], r)
    all[#all + 1] = r
    -- One that walks through two zones is there once for each.
    byID[r.npc] = byID[r.npc] or r
    if not byName[r.name] then byName[r.name] = r end
end

local function MetRow(id, text)
    local name, level, rank, places = strsplit("~", text)
    if not (name and places) then return end
    local bySpot = {}
    for map, spot in places:gmatch("(%d+):(%d%d%d%d%d%d)") do
        map = tonumber(map)
        bySpot[map] = (bySpot[map] or "") .. spot
    end
    return name, tonumber(level), rank, bySpot
end

local function Read()
    if all then return end
    byID, byName, byMap, all = {}, {}, {}, {}
    for _, list in ipairs({ D.ZONES, D.DUNGEONS }) do
        for map, text in pairs(list) do
            for row in text:gmatch("[^;]+") do
                local id, name, low, high, rank, spots, back, loot = strsplit("~", row)
                local from, to = back:match("(%d+)%-(%d+)")
                local r = { npc = tonumber(id), id = tonumber(id), name = name, level = tonumber(low), top = tonumber(high) or tonumber(low),
                    elite = rank:sub(1, 1) == "e", classic = rank:sub(2) == "*" or nil, spots = Spots(spots), loot = {},
                    back = from and { tonumber(from), tonumber(to) } or nil }
                for item in (loot or ""):gmatch("%d+") do r.loot[#r.loot + 1] = tonumber(item) end
                if list == D.ZONES then r.map = map else r.dungeon = map end
                Add(r, list == D.ZONES and map or "i" .. map)
            end
        end
    end
    -- What you've met over it.
    for id, text in pairs(M.db and M.db.raresMet or {}) do
        local name, level, rank, places = MetRow(id, text)
        for map, spots in pairs(places or {}) do
            local old
            for _, r in ipairs(byMap[map] or {}) do if r.npc == id then old = r end end
            if old then
                for _, s in ipairs(Spots(spots)) do table.insert(old.spots, s) end
            elseif not (byID[id] and byID[id].dungeon) then
                Add({ npc = id, id = id, name = name, level = level, top = level, elite = rank == "e", spots = Spots(spots), loot = {}, map = map, learned = true }, map)
            end
        end
    end
    for _, list in pairs(byMap) do
        table.sort(list, function(a, b) if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) < (b.level or 0) end return a.name < b.name end)
    end
end

local function Down(id)
    local mine = M.db and M.db.raresDown and M.db.raresDown[CF.Ruleset() or ""]
    return mine and mine[id] or nil
end

function J.Rare(id) Read(); local r = byID[id]; if r then r.killed = Down(id) end return r end
function J.AllRares()
    Read()
    for _, r in ipairs(all) do r.killed = Down(r.npc) end
    return all
end
function J.Rares(map)
    Read()
    local list = byMap[map] or {}
    for _, r in ipairs(list) do r.killed = Down(r.npc) end
    return list
end

---------------------------------------------------------------------------
-- In words
---------------------------------------------------------------------------
local function Level(r)
    if not r.level or r.level < 0 then return "??" end
    return r.top and r.top > r.level and r.level .. "-" .. r.top or tostring(r.level)
end
local function Rank(r) return r.elite and "rare elite" or "rare" end
local function Span(seconds)
    if seconds < 5400 then return ("%d min"):format(max(1, floor(seconds / 60 + 0.5))) end
    if seconds < 172800 then return ("%d h"):format(floor(seconds / 3600 + 0.5)) end
    return ("%d days"):format(floor(seconds / 86400 + 0.5))
end
local function Ago(t) return Span(max(0, GetServerTime() - t)) .. " ago" end

local function Place(r)
    if r.map then return T.MapName(r.map) or "Map " .. r.map end
    local X = CF.Best
    for _, p in ipairs(X and X.Places and X.Places() or {}) do if p.map == r.dungeon then return (p.name:gsub(" %- .*", "")) end end
    return GetRealZoneText and Plain(GetRealZoneText(r.dungeon)) or "Dungeon"
end

local function Tip(tt, r)
    tt:SetText(r.name, 1, 1, 1)
    tt:AddLine(("Level %s, %s"):format(Level(r), Rank(r)), 0.8, 0.8, 0.8)
    if r.learned then tt:AddLine("Not in our list: you met it here.", 0.6, 0.6, 0.6)
    elseif r.classic then tt:AddLine("This place is only known from Classic.", 0.6, 0.6, 0.6)
    elseif #r.spots > 1 then tt:AddLine(("Seen in %d places."):format(#r.spots), 0.8, 0.8, 0.8) end
    if r.killed then tt:AddLine("Found dead " .. Ago(r.killed) .. ".", 1, 0.82, 0) end
    local own = M.db and M.db.raresBack and M.db.raresBack[r.npc]
    if own then tt:AddLine("You've seen it back within " .. Span(own) .. ".", 0.8, 0.8, 0.8) end
    if r.back then
        tt:AddLine(("Back after %s in Classic."):format(r.back[1] == r.back[2] and Span(r.back[1] * 60) or Span(r.back[1] * 60) .. " to " .. Span(r.back[2] * 60)), 0.6, 0.6, 0.6)
    end
    if #r.loot > 0 then
        tt:AddLine("May drop (known from Classic):", 0.6, 0.6, 0.6)
        for _, id in ipairs(r.loot) do tt:AddLine("  " .. W.ItemName(id)) end
    end
end

-- Its place nearest to you, and how far that is.
local function Nearest(r)
    local best, yards
    for _, s in ipairs(r.spots) do
        local far = T.Yards(r.map, s[1], s[2])
        if far and (not yards or far < yards) then best, yards = s, far end
    end
    return best or r.spots[1], yards
end

local function Go(r, spot)
    if r.dungeon then
        local X = CF.Best
        for _, p in ipairs(X and X.Places and X.GoToPlace and X.Places() or {}) do if p.map == r.dungeon then return X.GoToPlace(p) end end
        return Say("nobody has told us where that entrance is yet.")
    end
    spot = spot or Nearest(r)
    if not spot or T.Go(r.map, spot[1], spot[2], r.name) == false then Say("the game takes no waypoint there.") end
end

---------------------------------------------------------------------------
-- What you meet
---------------------------------------------------------------------------
local pins, alert, window
local redraw = {}               -- fn() after a death or a new rare
local lastAlive, corpses = {}, {}

local function Changed() for _, fn in ipairs(redraw) do CF.Try("rares", fn) end end

local function Creature(guid)
    guid = Plain(guid)
    local kind, _, _, _, _, id = strsplit("-", type(guid) == "string" and guid or "")
    return kind == "Creature" and tonumber(id) or nil
end

local function Killed(id, guid)
    if guid and corpses[guid] then return end
    if guid then corpses[guid] = true end
    local key = CF.Ruleset() or ""
    M.db.raresDown = M.db.raresDown or {}
    local mine = M.db.raresDown[key] or {}
    M.db.raresDown[key] = mine
    local now = GetServerTime()
    for npc, t in pairs(mine) do if now - t > 7 * 86400 then mine[npc] = nil end end
    if mine[id] and now - mine[id] < 300 then return end        -- the same one, looked at again
    mine[id] = now
    Changed()
end

-- One that stands where we didn't know it to.
local function Meet(id, name, level, rank)
    local map, x, y = T.Where()
    if not (map and x and name) or IsInInstance() or name:find("[~|]") then return end
    for _, r in ipairs(J.Rares(map)) do
        if r.npc == id then
            for _, s in ipairs(r.spots) do if (s[1] - x) ^ 2 + (s[2] - y) ^ 2 < 0.05 ^ 2 then return end end
        end
    end
    if byID[id] and byID[id].dungeon then return end
    local met = M.db.raresMet or {}
    M.db.raresMet = met
    local spot = ("%d:%03d%03d"):format(map, min(999, floor(x * 1000 + 0.5)), min(999, floor(y * 1000 + 0.5)))
    if met[id] then
        local _, n = met[id]:gsub(":", "")
        if n >= MOST_SPOTS then return end
        met[id] = met[id] .. "," .. spot
    else
        local n = 0
        for _ in pairs(met) do n = n + 1 end
        if n >= MOST_MET then return end
        met[id] = table.concat({ name, level or -1, rank, spot }, "~")
    end
    all = nil
    Changed()
end

local Call          -- the alert

local RANKS = { rare = "r", rareelite = "e" }
local function Look(unit)
    if not Plain(UnitExists(unit)) then return end
    local rank = RANKS[Plain(UnitClassification(unit)) or ""]
    if not rank or Plain(UnitIsPlayer(unit)) or Plain(UnitPlayerControlled(unit)) then return end       -- a tamed one is a pet
    local guid, name = Plain(UnitGUID(unit)), Plain(UnitName(unit))
    Read()
    local id = Creature(guid) or name and byName[name] and byName[name].npc
    if Plain(UnitIsDead(unit)) then
        if id then Killed(id, guid) end
        return
    end
    local level = Number(UnitLevel(unit))
    if id then
        local down, now = Down(id), GetServerTime()
        if down and now - down >= 300 then
            M.db.raresBack = M.db.raresBack or {}
            M.db.raresBack[id] = min(M.db.raresBack[id] or math.huge, now - down)
        end
        if not lastAlive[id] or GetTime() - lastAlive[id] > 60 then
            lastAlive[id] = GetTime()
            Meet(id, name or byID[id] and byID[id].name, level, rank)
        end
    end
    if alert.active and Plain(UnitCanAttack("player", unit)) then Call({ npc = id, name = name or id and byID[id] and byID[id].name, level = level, elite = rank == "e" }) end
end

local WATCH = {
    PLAYER_TARGET_CHANGED = function(f)
        Look("target")
        -- Your target can die under you, and nothing else tells.
        if f.watching or not RANKS[Plain(UnitClassification("target")) or ""] then return end
        f.watching = f:Every(1, function()
            if Plain(UnitExists("target")) and RANKS[Plain(UnitClassification("target")) or ""] then
                if Plain(UnitIsDead("target")) then Look("target") end
            elseif f.watching then
                f.watching:Cancel()
                f.watching = nil
            end
        end)
    end,
    UPDATE_MOUSEOVER_UNIT = function() Look("mouseover") end,
    NAME_PLATE_UNIT_ADDED = function(_, unit) unit = Plain(unit); if unit then Look(unit) end end,
    PLAYER_SOFT_ENEMY_CHANGED = function() Look("softenemy") end,
    LOOT_OPENED = function()
        if not GetLootSourceInfo then return end
        Read()
        for i = 1, Number(GetNumLootItems()) or 0 do
            local guid = Plain((GetLootSourceInfo(i)))
            local id = Creature(guid)
            if id and byID[id] then Killed(id, guid) end
        end
    end,
    -- The client's own list of these is all but empty, but one could be added without a patch.
    VIGNETTE_MINIMAP_UPDATED = function(_, guid, on)
        local info = Plain(on) and C_VignetteInfo.GetVignetteInfo and Plain(guid) and C_VignetteInfo.GetVignetteInfo(guid)
        local name = info and Plain(info.name)
        Read()
        local r = name and byName[name]
        if r and alert.active and not Plain(info.isDead) then Call({ npc = r.npc, name = name, level = r.level, elite = r.elite }) end
    end,
}
local function With(more)
    local events = {}
    for k, v in pairs(WATCH) do events[k] = v end
    for k, v in pairs(more or {}) do events[k] = v end
    return events
end

---------------------------------------------------------------------------
-- Pins
---------------------------------------------------------------------------
local layer, mini, miniMap

local function Faded(f, r) return r.killed and GetServerTime() - r.killed < f:Opt("hours") * 3600 end
local function Wanted(f, r)
    if r.classic and not f:Opt("classic") then return false end
    if f:Opt("killed") == "HIDE" and Faded(f, r) then return false end
    local mine = Number(UnitLevel("player")) or 0
    return not f:Opt("mine") or not r.level or r.level < 0 or r.level <= mine + 3
end

local function Draw(l, map)
    local f = pins
    for _, r in ipairs(J.Rares(map)) do
        if Wanted(f, r) then
            for _, s in ipairs(r.spots) do
                local pin = l:Pin(s[1], s[2], f:Opt("size"))
                pin.icon:SetTexture(SKULL)
                if not r.elite then pin.icon:SetVertexColor(0.75, 0.85, 1) end
                if f:Opt("killed") == "PALE" and Faded(f, r) then pin:SetAlpha(0.35); pin.icon:SetDesaturated(true) end
                pin.data = r
                pin.OnTip = function(p, tt) Tip(tt, p.data); tt:AddLine("Click for a waypoint.", 0.55, 0.55, 0.55) end
                pin.OnPress = function(p, button) if button == "LeftButton" then Go(p.data, s) end end
            end
        end
    end
end

local function Around(f, again)
    local map = f:Opt("mini") and not IsInInstance() and T.Where() or nil
    if map == miniMap and not again then return end
    miniMap = map
    local list = {}
    for _, r in ipairs(map and J.Rares(map) or {}) do
        if Wanted(f, r) then
            for _, s in ipairs(r.spots) do
                local c, n, w = T.ToWorld(map, s[1], s[2])
                if c then
                    list[#list + 1] = { c, n, w, icon = SKULL, size = 14, rare = r, alpha = f:Opt("killed") == "PALE" and Faded(f, r) and 0.35 or 1,
                        color = not r.elite and { 0.75, 0.85, 1 } or nil,
                        tip = function(e, tt) Tip(tt, e.rare) end, press = function(e, button) if button == "LeftButton" then Go(e.rare, s) end end }
                end
            end
        end
    end
    mini:Set(list)
end

local function Again()
    if not pins.active then return end
    layer:Refresh()
    Around(pins, true)
end
redraw[#redraw + 1] = Again

local LIST = { label = "Open the list", kind = "button", width = 120, click = function() J.OpenRares() end }

pins = CF:NewFeature("journal", {
    key = "rarePins", label = "Rares on the map", page = "rares",
    tip = "Skulls on the map of a zone where rare creatures turn up, bluish for those that aren't elite. Click one for a waypoint. "
        .. "/cf rares lists them all. Rares that are new in WoW Forever are added once you've met them.",
    options = {
        { key = "mini", label = "On the minimap too", default = true },
        { key = "size", label = "Size", kind = "stepper", min = 10, max = 32, step = 1, big = 4, default = 16 },
        { key = "mine", label = "Only those up to 3 levels above me", default = false },
        { key = "classic", label = "Also places only known from Classic", default = true },
        { key = "killed", label = "After it was found dead", kind = "choice", choices = { { "PALE", "Pale" }, { "HIDE", "Hidden" }, { "SAME", "No change" } }, default = "PALE",
          tip = "By any of your characters on this ruleset: looted, or dead while you had it as your target." },
        { key = "hours", label = "For how many hours", kind = "stepper", min = 1, max = 72, step = 1, big = 6, default = 12 },
        LIST,
    },
    events = With({
        ZONE_CHANGED_NEW_AREA = function(f) Around(f) end,
        PLAYER_ENTERING_WORLD = function(f) Around(f) end,
    }),
    Enable = function(f)
        f.watching = nil
        layer = layer or T.Layer(f, Draw, { at = "AREA_POI" })
        mini = mini or T.Mini(f)
        Again()
        f:Every(120, Again)         -- what's pale doesn't stay so
    end,
    Changed = Again,
    Disable = function()
        if layer then layer:Refresh() end
        if mini then mini:Clear() end
        miniMap = nil
    end,
})

---------------------------------------------------------------------------
-- One is near
---------------------------------------------------------------------------
local button, called = nil, {}
local previewing = false
local STAY = 45         -- seconds the button is up

local MARKS = { { 0, "None" } }
for i, name in ipairs({ "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }) do MARKS[i + 1] = { i, name } end

local function MakeButton()
    button = CreateFrame("Button", "ConvrgeForeverRareButton", UIParent, "SecureActionButtonTemplate")
    button:SetSize(240, 28)
    button:SetFrameStrata("HIGH")
    button:SetClampedToScreen(true)
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "macro")
    local face = CreateFrame("Frame", nil, button, "BackdropTemplate")
    face:SetAllPoints()
    face:EnableMouse(false)
    button.text = face:CreateFontString(nil, "OVERLAY")
    button.text:SetPoint("LEFT", 8, 0)
    button.text:SetPoint("RIGHT", -8, 0)
    button.text:SetWordWrap(false)
    function button.Style()
        local look = CF.Display.Look()
        CF.Display.SetFont(button.text, look, 13)
        CF.Display.Paint(face, look)
    end
    W.OnSkinChanged(button.Style)
    button.Style()
    button:Hide()
    CF.Layout.Register("journal.rare", { frame = button, label = "Target the rare", default = { "TOP", "TOP", 0, -180 }, place = true,
        active = function() return alert.active and alert:Opt("button") end,
        preview = function(on)
            previewing = on
            if InCombatLockdown() then return end
            if on then button.text:SetText("Target: Sample Rare") end
            button:SetShown(on)
        end })
end

local function PutAway()
    if button and not previewing then CF.AfterCombat("journal.rarebutton", function() if not previewing then button:Hide() end end) end
end

-- What it targets can only be set out of combat, so a rare found in a fight has no button.
local function Offer(name)
    if InCombatLockdown() or previewing or name:find("[\n;%[%]|]") then return end
    if not button then MakeButton() end
    local text, mark = "/targetexact " .. name, alert:Opt("mark")
    if mark > 0 then text = text .. "\n/tm [exists,nodead,harm] " .. mark end
    button:SetAttribute("macrotext", text)
    button.text:SetText("Target: " .. name)
    button:Show()
    button.run = (button.run or 0) + 1
    local run = button.run
    alert:After(STAY, function() if button.run == run then PutAway() end end)
end

-- The horns of the battlegrounds, when a side takes the flag. The game has no names for them, so by sound kit ID.
local HORNS = { HORDE = 8212, ALLIANCE = 8174 }
local SOUNDS = { { "ENEMY", "Enemy's battleground horn" }, { "HORDE", "Horde horn" }, { "ALLIANCE", "Alliance horn" }, { "RAID_WARNING", "Raid warning" }, { "READY_CHECK", "Ready check" }, { "MAP_PING", "Ping" }, { "NONE", "None" } }

local function SoundOf(key)
    if key == "ENEMY" then key = UnitFactionGroup("player") == "Horde" and "ALLIANCE" or "HORDE" end
    return HORNS[key] or SOUNDKIT and SOUNDKIT[key] or nil
end

local function Show(r)
    local inside, sound = IsInInstance(), alert:Opt("sound")
    CF.Alerts.Show({
        key = "journal.rare", icon = "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01", color = { 0.75, 0.85, 1 }, seconds = 8,
        text = r.name and ("%s, level %s %s"):format(r.name, Level(r), Rank(r)) or ("A %s is near, level %s"):format(Rank(r), Level(r)),
        sound = sound ~= "NONE" and (not inside or alert:Opt("dungeonSound")) and SoundOf(sound) or nil,
    })
    if r.name and alert:Opt("button") then Offer(r.name) end
end

function Call(r)
    if IsInInstance() and not alert:Opt("dungeons") then return end
    local key, now = r.npc or r.name or "hidden", GetTime()
    if called[key] and now - called[key] < alert:Opt("minutes") * 60 then return end
    if r.npc and not alert:Opt("again") then
        local down = Down(r.npc)
        if down and GetServerTime() - down < 86400 then return end
    end
    called[key] = now
    Show(r)
end

alert = CF:NewFeature("journal", {
    key = "rareAlert", label = "Tell me when a rare is near", page = "rares", version = 2,
    tip = "When a rare gets a nameplate, or you target it or point at it. It says which one and its level, and out of combat puts up a button to target it. "
        .. "How far away that works depends on how far your nameplates show. Move both with /cf move.",
    options = {
        { key = "sound", label = "Sound", kind = "choice", choices = SOUNDS, default = "ENEMY", was = "RAID_WARNING" },
        { key = "button", label = "A button to target it", default = true, tip = "It can't be put up during a fight." },
        { key = "mark", label = "Put a mark on it with that click", kind = "choice", choices = MARKS, default = 0,
          tip = "In a raid only its leader and assistants can." },
        { key = "minutes", label = "Not again for (minutes)", kind = "stepper", min = 1, max = 60, step = 1, big = 5, default = 10 },
        { key = "again", label = "Also those found dead in the last day", default = true },
        { key = "dungeons", label = "In dungeons too", default = true },
        { key = "dungeonSound", label = "With the sound there", default = false, when = function(f) return f:Opt("dungeons") end },
        { label = "Try it", kind = "button", width = 80, click = function() Show({ name = "Sample Rare", level = 23 }) end, when = function(f) return f.active end },
        LIST,
    },
    events = With(),
    Enable = function(f) called = {}; f.watching = nil; if button then button.Style() end end,
    Disable = function() CF.Alerts.Hide("journal.rare"); PutAway() end,
})

---------------------------------------------------------------------------
-- The list
---------------------------------------------------------------------------
function J.SmallWindow(name, title, width, height)
    local w = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    w:SetSize(width, height)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetToplevel(true)           -- a click or opening it brings it to the front, whole
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, name)
    w.title = W.Text(w, 16, 1, 1, 1, "title")
    w.title:SetPoint("TOPLEFT", 14, -12)
    w.title:SetText(W.Title(title))
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)
    w:SetScript("OnShow", function(self) self:Refresh() end)
    function w:Open()
        if self:IsShown() then self:Refresh() else self:Show() end
        W.ApplySkin(self)
    end
    return w
end

local COLS = { { 170, "LEFT" }, { 56, "CENTER" }, { 130, "LEFT" }, { 170, "LEFT", flex = true }, { 70, "LEFT" }, { 60, "RIGHT" } }
local show = "ZONE"

local function Row(r)
    local _, yards = nil, nil
    if r.map then _, yards = Nearest(r) end
    local loot = r.loot[1] and W.ItemName(r.loot[1]) .. (#r.loot > 1 and C(GREY, "  +" .. #r.loot - 1) or "") or ""
    return {
        cols = { r.name, Level(r) .. (r.elite and "+" or ""), Place(r), loot, r.killed and Span(GetServerTime() - r.killed) or "",
            yards and floor(yards + 0.5) .. " yd" or "" },
        yards = yards, mark = r.killed == nil and yards ~= nil and yards < 300,
        onClick = function() Go(r) end,
        tip = function(tt) Tip(tt, r); tt:AddLine(r.dungeon and "Click for a waypoint to the dungeon." or "Click for a waypoint to its nearest place.", 0.55, 0.55, 0.55) end,
    }
end

local function MakeWindow()
    local w = J.SmallWindow("ConvrgeForeverRares", "Rares", 720, 460)
    w.box = W.EditBox(w, 220, "name, zone or loot", function() w:Refresh() end)
    w.box:SetPoint("TOPLEFT", 14, -40)
    w.pick = W.Choice(w, "", { { "ZONE", "This zone" }, { "MINE", "My level" }, { "ALL", "All" } }, function() return show end, function(v) show = v; w.list.offset = 0; w:Refresh() end)
    w.pick:SetPoint("TOPLEFT", 250, -40)
    if select(2, UnitClass("player")) == "HUNTER" then
        w.tame = W.Button(w, "Rares to tame", 120, 22, function() CF.Open("class", "rares") end)
        w.tame:SetPoint("TOPRIGHT", -40, -8)
    end
    w.head = W.ListHeader(w, COLS, { "Rare", "Level", "Where", "May drop (Classic)", "Found dead", "Distance" })
    w.head:SetPoint("TOPLEFT", 14, -74)
    w.head:SetPoint("TOPRIGHT", -14, -74)
    w.list = W.List(w, COLS, 20, 14)
    w.list:SetPoint("TOPLEFT", 14, -94)
    w.list:SetPoint("BOTTOMRIGHT", -14, 32)
    w.note = W.Text(w, 11, 0.6, 0.6, 0.6)
    w.note:SetPoint("BOTTOMLEFT", 14, 12)
    function w:Refresh()
        self.pick.Refresh()
        local text, rows = strtrim(self.box:GetText() or ""):lower(), {}
        local map, level = T.Where(), Number(UnitLevel("player")) or 1
        local list = J.AllRares()
        if text == "" and show == "ZONE" then
            local instance = IsInInstance() and Number((select(8, GetInstanceInfo())))
            list = J.Rares(instance and "i" .. instance or map or 0)
        end
        for _, r in ipairs(list) do
            local ok
            if text ~= "" then
                ok = r.name:lower():find(text, 1, true) or Place(r):lower():find(text, 1, true)
                for _, id in ipairs(r.loot) do ok = ok or (Plain(C_Item.GetItemNameByID(id)) or ""):lower():find(text, 1, true) end
            else
                ok = show ~= "MINE" or r.level and r.level >= level - 5 and r.level <= level + 3
            end
            if ok then rows[#rows + 1] = Row(r) end
        end
        if text ~= "" or show ~= "ZONE" then
            table.sort(rows, function(a, b)
                if (a.yards ~= nil) ~= (b.yards ~= nil) then return a.yards ~= nil end
                if a.yards and a.yards ~= b.yards then return a.yards < b.yards end
                if a.cols[3] ~= b.cols[3] then return a.cols[3] < b.cols[3] end
                return a.cols[1] < b.cols[1]
            end)
        end
        self.list:SetData(rows, text ~= "" and "Nothing like that in our list." or "None known here. Ones that are new in WoW Forever are added once you've met them.")
        self.note:SetText(("%d  ·  + is an elite  ·  distances are in a straight line"):format(#rows))
    end
    redraw[#redraw + 1] = function() if w:IsShown() then w:Refresh() end end
    return w
end

function J.OpenRares(text)
    if not M.running then return Say("switch Journal & Discovery on first, in /cf > Modules.") end
    window = window or MakeWindow()
    window.box:SetText(text or "")
    window:Open()
end

J.Command("rares", function(rest) J.OpenRares(rest) end, "/cf rares")
