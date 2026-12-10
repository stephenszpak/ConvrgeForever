-- Hunter: pet abilities, where to tame the beasts that teach them, rare pets.
--
-- Three tabs in the Class section:
--   Pet        your pet's family, level, loyalty, happiness and training points,
--              then each ability its family learns: the rank you know, the rank
--              the pet has, the best rank for its level and what to do next.
--   Taming     ranks you don't know yet, each with the beasts that teach it.
--   Rare pets  every rare tameable beast, plus a few sought-after ones.
--
-- What you know: the Beast Training window is read whenever it opens (as a
-- craft window or as a trainer window: reports disagree, so both are read),
-- and "You have learned ..." messages add to it. Saved per character in
-- ConvrgeForeverCharDB.class.pet.known[ability][rank].
--
-- Who teaches what isn't something the game tells addons, so it's learned:
--   * right after Tame Beast, the new pet's spellbook is what that beast knows
--     in the wild: ConvrgeForeverDB.class.pet.teachers[npcID] = { [ability] = rank }
--     and .checked[npcID] = true (so it's no longer a "beast to check").
--   * "You have learned X (Rank N)" with a pet out: that pet's beast teaches it.
-- HunterData.lua's TEACHERS seed it. Beasts not checked yet whose family and
-- level fit a rank are listed as "check": a beast usually knows the highest
-- rank its level allows, so one at or above the rank's level and below the
-- next rank's is likely to have it.
--
-- Unit APIs can return secret values on this client: GUIDs are checked with
-- issecretvalue before use, and nothing is read in combat.

local _, CF = ...
local W = CF.W
local H = CF.HUNTER
local C, GREEN, YELLOW, RED, GREY = W.C, W.GREEN, W.YELLOW, W.RED, W.GREY

local IsSecret = issecretvalue or function() return false end
local format = string.format

local db, char           -- the Pet tab's saved tables: the shared store
local tamingDB, raresDB, raresChar

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function Plain(v)
    if v == nil or IsSecret(v) then return nil end
    return v
end

local function Call(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c, d, e, f, g = pcall(fn, ...)
    if ok then return a, b, c, d, e, f, g end
end

-- "Creature-0-...-npcID-spawn" / "Pet-0-...-npcID-..." -> npcID
local function NpcID(guid)
    guid = Plain(guid)
    if type(guid) ~= "string" then return end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "Creature" or kind == "Pet" then return tonumber(id) end
end

local function Family(name)
    name = Plain(name)
    if not name then return end
    return H.FAMILY_ALIAS[name] or name
end

-- Ability names, longest first, so "Demoralizing Screech" wins over a shorter match.
local ABILITY_NAMES = {}
for name in pairs(H.ABILITIES) do ABILITY_NAMES[#ABILITY_NAMES + 1] = name end
table.sort(ABILITY_NAMES, function(a, b) return #a > #b end)

local function RankOf(text)
    text = Plain(text)
    return text and tonumber(tostring(text):match("(%d+)")) or 1
end

-- Pet level each rank needs: the data file, then what Beast Training showed.
local function Levels(ab)
    local out = {}
    local def = H.ABILITIES[ab]
    for r, l in ipairs(def and def.levels or {}) do out[r] = l end
    for r, l in pairs(db.levels[ab] or {}) do out[r] = l end
    return out
end

local function NumRanks(ab)
    local n = 0
    for r in pairs(Levels(ab)) do n = math.max(n, r) end
    return n
end

local function RankLabel(ab, r)
    if NumRanks(ab) <= 1 and r == 1 then return ab end
    return ab .. " " .. r
end

local function Knows(ab, r) return char.known[ab] and char.known[ab][r] or false end

local function KnownRank(ab)
    local best = 0
    for r in pairs(char.known[ab] or {}) do best = math.max(best, r) end
    return best
end

-- Abilities a family learns: Growl and Cower, the data file's list, then what was seen in play.
local function FamilyAbilities(fam)
    local list, seen = {}, {}
    local function add(ab) if not seen[ab] then seen[ab] = true; list[#list + 1] = ab end end
    for _, ab in ipairs(H.EVERY_FAMILY) do add(ab) end
    for _, ab in ipairs(H.FAMILIES[fam] or {}) do add(ab) end
    local learned = {}
    for ab in pairs(db.families[fam] or {}) do learned[#learned + 1] = ab end
    table.sort(learned)
    for _, ab in ipairs(learned) do add(ab) end
    return list
end

local function CanLearn(fam, ab)
    for _, x in ipairs(FamilyAbilities(fam)) do if x == ab then return true end end
    return false
end

local function Zone(id)
    local z = H.ZONES[id]
    return z and z[1] or "?", z and z[2]
end

local function BeastLevel(b)
    if b[3] == b[4] then return tostring(b[3]) end
    return b[3] .. "-" .. b[4]
end

local CLASS_LABEL = { r = "rare", e = "elite", re = "rare elite" }

-- Teaches: the data file's seed, then what was learned (learned wins).
local function Teaches(npcID)
    local learned, seed = db.teachers[npcID], H.TEACHERS[npcID]
    if not learned and not seed then return end
    local out = {}
    for ab, r in pairs(seed or {}) do out[ab] = r end
    for ab, r in pairs(learned or {}) do out[ab] = r end
    return out
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local function PetInfo()
    if not Plain(UnitExists("pet")) then return end
    local info = {
        name = Plain(UnitName("pet")),
        family = Family(UnitCreatureFamily("pet")),
        level = Plain(UnitLevel("pet")),
        npcID = NpcID(UnitGUID("pet")),
    }
    if not info.family then return end
    local happy = Plain(Call(GetPetHappiness))
    info.happiness = happy
    local loyalty = Plain(Call(_G.GetPetLoyalty))
    info.loyalty = loyalty
    local total, spent
    if C_PetInfo and C_PetInfo.GetPetTrainingPoints then
        total, spent = Call(C_PetInfo.GetPetTrainingPoints)
        if type(total) == "table" then total, spent = total.total or total.totalPoints, total.spent or total.used end
    end
    if total == nil then total, spent = Call(_G.GetPetTrainingPoints) end
    info.tpTotal, info.tpSpent = Plain(total), Plain(spent)
    return info
end

-- The pet's spellbook: { [ability] = highest rank }, or nil if it can't be read.
local function PetSpells()
    local out, n = {}, nil
    local SB = C_SpellBook
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
    local getName
    if SB and SB.HasPetSpells and SB.GetSpellBookItemName and bank then
        n = Call(SB.HasPetSpells)
        getName = function(i) return Call(SB.GetSpellBookItemName, i, bank) end
    elseif _G.HasPetSpells then
        n = Call(_G.HasPetSpells)
        local book = _G.BOOKTYPE_PET or "pet"
        getName = function(i)
            if _G.GetSpellBookItemName then return Call(_G.GetSpellBookItemName, i, book) end
            return Call(_G.GetSpellName, i, book)
        end
    end
    n = Plain(n)
    if type(n) ~= "number" then return end
    for i = 1, n do
        local name, sub = getName(i)
        name = Plain(name)
        if name and H.ABILITIES[name] then
            local r = RankOf(sub)
            out[name] = math.max(out[name] or 0, r)
        end
    end
    return out
end

local petSpells = {}   -- what the current pet has, refreshed out of combat

local function Changed()
    CF.RefreshCurrent()
end

local function NoteFamily(fam, spells)
    if not fam then return end
    for ab in pairs(spells) do
        if not CanLearn(fam, ab) then
            db.families[fam] = db.families[fam] or {}
            db.families[fam][ab] = true
        end
    end
end

local function ReadPet()
    if InCombatLockdown() then return end
    local info = PetInfo()
    local spells = info and PetSpells()
    petSpells = spells or {}
    if info then
        char.lastFamily, char.lastLevel = info.family, info.level
        if spells then NoteFamily(info.family, spells) end
    end
end

local function MarkKnown(ab, r, cost, level)
    char.known[ab] = char.known[ab] or {}
    local new = not char.known[ab][r]
    char.known[ab][r] = true
    if cost then
        db.costs[ab] = db.costs[ab] or {}
        db.costs[ab][r] = cost
    end
    if level and level > 0 and not (H.ABILITIES[ab] and H.ABILITIES[ab].levels[r]) then
        db.levels[ab] = db.levels[ab] or {}
        db.levels[ab][r] = level
    end
    return new
end

-- Beast Training, if it's a craft window.
local function ScanCraft()
    local skill = Call(_G.GetCraftDisplaySkillLine) or Call(_G.GetCraftName)
    if skill ~= "Beast Training" then return end
    local n = Plain(Call(_G.GetNumCrafts)) or 0
    for i = 1, n do
        local name, sub, kind, _, _, cost, level = Call(_G.GetCraftInfo, i)
        name = Plain(name)
        if name and kind ~= "header" and H.ABILITIES[name] then
            MarkKnown(name, RankOf(sub), Plain(cost), Plain(level))
        end
    end
    db.source = "craft"
    char.scanned = time()
    Changed()
end

-- Beast Training, if it's a trainer window. You open it yourself, so there's no NPC.
local function ScanTrainer()
    if Plain(UnitExists("npc")) then return end
    local n = Plain(Call(_G.GetNumTrainerServices)) or 0
    local any = false
    for i = 1, n do
        local name, sub, kind = Call(_G.GetTrainerServiceInfo, i)
        name = Plain(name)
        if name and kind ~= "header" and H.ABILITIES[name] then
            any = true
            MarkKnown(name, RankOf(sub), nil, Plain(Call(_G.GetTrainerServiceLevelReq, i)))
        end
    end
    if any then
        db.source = "trainer"
        char.scanned = time()
        Changed()
    end
end

-- "You have learned a new spell: Bite (Rank 8)." and the like.
-- The spell name has to match exactly, so Mongoose Bite never counts as Bite.
local function OnSystemMessage(msg)
    msg = Plain(msg)
    if type(msg) ~= "string" or not msg:find("learned") or msg:find("^Your pet") then return end
    msg = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("[%[%]]", "")
    local spell, rank = msg:match(":%s*(.-)%s*%(Rank (%d+)%)")
    if not spell then spell, rank = msg:match("learned%s+(.-)%s*%(Rank (%d+)%)") end
    if not spell then spell = msg:match(":%s*(.-)%.?$") or msg:match("learned%s+(.-)%.?$") end
    spell = spell and strtrim(spell)
    if not (spell and H.ABILITIES[spell]) then return end
    local r = tonumber(rank) or 1
    MarkKnown(spell, r)
    local npc = NpcID(UnitGUID("pet"))
    if npc then
        db.teachers[npc] = db.teachers[npc] or {}
        db.teachers[npc][spell] = math.max(db.teachers[npc][spell] or 0, r)
    end
    Changed()
end

---------------------------------------------------------------------------
-- Taming: read the new pet's spellbook to see what that beast teaches
---------------------------------------------------------------------------
local tamedAt

local function Lacking(teaches)
    local out = {}
    for ab, r in pairs(teaches or {}) do
        if not Knows(ab, r) then out[#out + 1] = RankLabel(ab, r) end
    end
    table.sort(out)
    return out
end

local function CheckTamed(tries)
    if InCombatLockdown() then return end
    local info = PetInfo()
    local spells = info and info.npcID and PetSpells()
    if (not spells or not next(spells)) and tries < 4 then
        C_Timer.After(1, function() CheckTamed(tries + 1) end)
        return
    end
    if not spells then tamedAt = nil; return end
    tamedAt = nil
    local npc = info.npcID
    db.teachers[npc] = db.teachers[npc] or {}
    for ab, r in pairs(spells) do db.teachers[npc][ab] = r end
    db.checked[npc] = true
    NoteFamily(info.family, spells)
    if H.BEASTS[npc] then raresChar.tamed[npc] = true end
    petSpells = spells

    local beast = H.BEASTS[npc]
    local name = (beast and beast[1]) or info.name or "Your new pet"
    if db.alert then
        local lack = Lacking(spells)
        if #lack > 0 then
            CF.Print(("%s can teach you %s. Keep it out and fight with it until you learn %s.")
                :format(name, table.concat(lack, ", "), #lack > 1 and "them" or "it"), "Pet")
        else
            CF.Print(("%s doesn't know any rank you're missing."):format(name), "Pet")
        end
    end
    Changed()
end

---------------------------------------------------------------------------
-- Waypoints
---------------------------------------------------------------------------
local mapIDs

local function MapIDForZone(name)
    if not (C_Map and C_Map.GetMapChildrenInfo) then return end
    if not mapIDs then
        mapIDs = {}
        for _, root in ipairs({ 947, 1414, 1415, 12, 13 }) do
            local kids = Call(C_Map.GetMapChildrenInfo, root, nil, true)
            for _, m in ipairs(kids or {}) do
                if m.name and not mapIDs[m.name] then mapIDs[m.name] = m.mapID end
            end
        end
    end
    return mapIDs[name]
end

local function Waypoint(npcID)
    local b = H.BEASTS[npcID]
    if not b then return end
    local zone, where = Zone(b[6])
    if where == "D" or not b[7] then
        CF.Print(("%s is inside %s."):format(b[1], zone), "Pet")
        return
    end
    local x, y = b[7], b[8]
    local spot = ("%s (%s %.1f, %.1f)"):format(b[1], zone, x, y)
    local map = MapIDForZone(zone)
    if map and _G.TomTom and _G.TomTom.AddWaypoint then
        Call(_G.TomTom.AddWaypoint, _G.TomTom, map, x / 100, y / 100, { title = b[1] })
        CF.Print("TomTom waypoint: " .. spot, "Pet")
    elseif map and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(map) and UiMapPoint then
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(map, x / 100, y / 100))
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
        CF.Print("Map pin: " .. spot, "Pet")
    else
        CF.Print(spot, "Pet")
    end
end

---------------------------------------------------------------------------
-- Tooltip line and target alert
---------------------------------------------------------------------------
local function TooltipLines(npcID)
    local teaches = Teaches(npcID)
    if teaches then
        local lack = Lacking(teaches)
        if #lack > 0 then return C(GREEN, "Teaches you " .. table.concat(lack, ", ")) end
        local all = {}
        for ab, r in pairs(teaches) do all[#all + 1] = RankLabel(ab, r) end
        table.sort(all)
        if #all > 0 then return C(GREY, "Teaches " .. table.concat(all, ", ") .. " (known)") end
        return C(GREY, "Teaches nothing")
    end
end

local function OnTooltipUnit(tt, data)
    if not db or not db.tooltip or InCombatLockdown() then return end
    local guid = data and Plain(data.guid)
    if not guid then
        local _, unit = Call(tt.GetUnit, tt)
        unit = Plain(unit)
        guid = unit and UnitGUID(unit)
    end
    local npc = NpcID(guid)
    if not npc or not H.BEASTS[npc] then return end
    local line = TooltipLines(npc)
    if line then tt:AddLine(line) end
end

local alerted = {}
local function OnTarget()
    if not db.alert or InCombatLockdown() then return end
    local npc = NpcID(UnitGUID("target"))
    local b = npc and H.BEASTS[npc]
    if not b or (alerted[npc] and GetTime() - alerted[npc] < 120) then return end
    local lack = Lacking(Teaches(npc))
    local rare = (b[5] == "r" or b[5] == "re") and not raresChar.tamed[npc]
    if #lack == 0 and not rare then return end
    alerted[npc] = GetTime()
    if #lack > 0 then
        CF.Print(("%s teaches %s, which you don't have yet."):format(b[1], table.concat(lack, ", ")), "Pet")
    else
        CF.Print(("Rare pet: %s (%s, level %s)."):format(b[1], b[2], BeastLevel(b)), "Pet")
    end
end

---------------------------------------------------------------------------
-- What's missing, and who teaches it (Taming tab)
---------------------------------------------------------------------------
local function MyZone()
    return Plain(GetRealZoneText and GetRealZoneText()) or ""
end

-- 0 your zone, 1 same continent, 2 elsewhere, 3 dungeon
local function Nearness(b, myZone, myCont)
    local name, where = Zone(b[6])
    if name == myZone then return 0 end
    if where == "D" then return 3 end
    if myCont and where == myCont then return 1 end
    return 2
end

local function MyContinent(myZone)
    for _, z in pairs(H.ZONES) do
        if z[1] == myZone then return z[2] end
    end
end

-- Families that learn an ability.
local function FamiliesFor(ab)
    local out = {}
    for fam in pairs(H.FAMILIES) do
        if CanLearn(fam, ab) then out[fam] = true end
    end
    return out
end

local MAX_TO_CHECK = 8

-- Every rank still to find: { ab, r, level, teachers = { { npc, sure } } }
local function MissingRanks(opt)
    local info = PetInfo()
    local fam = info and info.family or char.lastFamily
    local petLevel = info and info.level or char.lastLevel
    local myZone = MyZone()
    local myCont = MyContinent(myZone)

    local abilities = {}
    if opt.scope == "pet" and fam then
        abilities = FamilyAbilities(fam)
    else
        for _, ab in ipairs(ABILITY_NAMES) do abilities[#abilities + 1] = ab end
        table.sort(abilities)
    end

    local confirmed = {}   -- [ab][r] = { npc... }
    local function addConfirmed(npc, teaches)
        for ab, r in pairs(teaches) do
            confirmed[ab] = confirmed[ab] or {}
            confirmed[ab][r] = confirmed[ab][r] or {}
            table.insert(confirmed[ab][r], npc)
        end
    end
    local teaches = {}     -- [npc] = what it teaches, worked out once per refresh
    for npc in pairs(H.BEASTS) do
        local t = Teaches(npc)
        if t then teaches[npc] = t; addConfirmed(npc, t) end
    end

    local out = {}
    for _, ab in ipairs(abilities) do
        local levels = Levels(ab)
        -- Any beast that knows a rank teaches it to you, whatever its family.
        local fams = FamiliesFor(ab)
        local n = NumRanks(ab)
        -- Only ranks above the best you have: nobody needs Bite 3 once they know Bite 5.
        -- With "ranks my pet's level allows", only the best of those: that's the one to go for.
        local from = KnownRank(ab) + 1
        if opt.usable and petLevel then
            local top = 0
            for r = 1, n do if levels[r] and levels[r] <= petLevel then top = r end end
            from = math.max(from, top)
        end
        for r = from, n do
            local lvl = levels[r]
            local usable = not (opt.usable and petLevel and lvl and lvl > petLevel)
            if lvl and usable then
                local entry = { ab = ab, r = r, level = lvl, teachers = {} }
                for _, npc in ipairs(confirmed[ab] and confirmed[ab][r] or {}) do
                    local b = H.BEASTS[npc]
                    if b then
                        entry.teachers[#entry.teachers + 1] = { npc = npc, sure = true, near = Nearness(b, myZone, myCont) }
                    end
                end
                if opt.likely then
                    local nextLvl = levels[r + 1] or (lvl + 8)
                    for npc, b in pairs(H.BEASTS) do
                        if fams[b[2]] and not db.checked[npc] and not teaches[npc]
                            and b[4] >= lvl and b[3] < nextLvl then
                            entry.teachers[#entry.teachers + 1] = { npc = npc, sure = false, near = Nearness(b, myZone, myCont) }
                        end
                    end
                end
                if opt.zoneOnly then
                    local kept = {}
                    for _, t in ipairs(entry.teachers) do if t.near == 0 then kept[#kept + 1] = t end end
                    entry.teachers = kept
                end
                table.sort(entry.teachers, function(a, b)
                    if a.sure ~= b.sure then return a.sure end
                    if a.near ~= b.near then return a.near < b.near end
                    local ba, bb = H.BEASTS[a.npc], H.BEASTS[b.npc]
                    if ba[3] ~= bb[3] then return ba[3] < bb[3] end
                    return ba[1] < bb[1]
                end)
                -- Keep every known teacher, but only the nearest few beasts to check.
                local kept, maybe = {}, 0
                for _, t in ipairs(entry.teachers) do
                    if t.sure then
                        kept[#kept + 1] = t
                    elseif maybe < MAX_TO_CHECK then
                        kept[#kept + 1] = t
                        maybe = maybe + 1
                    else
                        entry.more = (entry.more or 0) + 1
                    end
                end
                entry.teachers = kept
                if #entry.teachers > 0 or not opt.zoneOnly then out[#out + 1] = entry end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.level ~= b.level then return a.level < b.level end
        if a.ab ~= b.ab then return a.ab < b.ab end
        return a.r < b.r
    end)
    return out
end

---------------------------------------------------------------------------
-- Pet tab
---------------------------------------------------------------------------
local HAPPY = { C(RED, "unhappy"), C(YELLOW, "content"), C(GREEN, "happy") }

local PET_COLS = { { 140 }, { 44, "CENTER" }, { 44, "CENTER" }, { 44, "CENTER" }, { 44, "RIGHT" }, { 200, flex = true } }

local F = {
    key = "pet",
    label = "Pet",
    summary = "pet abilities",
    live = true,
    defaults = {
        tooltip = true,     -- "Teaches you ..." on beasts
        alert = true,       -- chat line when you target a teacher or a rare, and after taming
        teachers = {},      -- [npcID] = { [ability] = rank }: learned in play
        checked = {},       -- [npcID] = true: tamed and its spellbook read
        costs = {},         -- [ability][rank] = training points, from Beast Training
        levels = {},        -- [ability][rank] = pet level, from Beast Training (new abilities)
        families = {},      -- [family][ability] = true: seen on a pet, missing from the data file
    },
    charDefaults = {
        known = {},         -- [ability][rank] = true
    },
}

function F:OnLogin()
    db, char = self.db, self.char

    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "UNIT_PET", "PET_BAR_UPDATE", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED",
        "CRAFT_SHOW", "CRAFT_UPDATE", "TRAINER_SHOW", "TRAINER_UPDATE", "CHAT_MSG_SYSTEM",
        "PLAYER_TARGET_CHANGED", "UNIT_HAPPINESS", "PLAYER_ENTERING_WORLD" }) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    ev:SetScript("OnEvent", function(_, event, arg1, _, arg3)
        if event == "CRAFT_SHOW" or event == "CRAFT_UPDATE" then
            ScanCraft()
        elseif event == "TRAINER_SHOW" or event == "TRAINER_UPDATE" then
            ScanTrainer()
        elseif event == "CHAT_MSG_SYSTEM" then
            OnSystemMessage(arg1)
        elseif event == "PLAYER_TARGET_CHANGED" then
            OnTarget()
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            local spellID = Plain(arg3)
            local name = spellID and C_Spell and C_Spell.GetSpellName and Plain(C_Spell.GetSpellName(spellID))
            if spellID == 1515 or name == "Tame Beast" then tamedAt = GetTime() end
        else
            if event == "UNIT_PET" and arg1 ~= "player" then return end
            if tamedAt and GetTime() - tamedAt < 30 and (event == "UNIT_PET" or event == "SPELLS_CHANGED") then
                C_Timer.After(0.5, function() CheckTamed(0) end)
            end
            ReadPet()
            Changed()
        end
    end)

    if TooltipDataProcessor and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt, data)
            if tt == GameTooltip then OnTooltipUnit(tt, data) end
        end)
    elseif GameTooltip:HasScript("OnTooltipSetUnit") then
        GameTooltip:HookScript("OnTooltipSetUnit", OnTooltipUnit)
    end
end

function F:slash(msg)
    msg = strtrim(msg or ""):lower()
    if msg == "reset" then
        wipe(char.known)
        CF.Print("Forgot which ranks you know. Open Beast Training to read them again.", "Pet")
    end
    CF.Open("class", "pet")
end

function F.build(p)
    W.Header(p, "Your pet"):SetPoint("TOPLEFT", 0, 0)
    p.info = W.Text(p, 12)
    W.Span(p.info, p, 0, 22, nil, 10)
    p.tp = W.Text(p, 12)
    W.Span(p.tp, p, 0, 40, nil, 10)

    p.hdr = W.ListHeader(p, PET_COLS, { "Ability", "You", "Pet", "Best", "TP", "Next step" })
    p.hdr:SetPoint("TOPLEFT", 0, -64)
    p.hdr:SetPoint("TOPRIGHT", 0, -64)
    p.list = W.List(p, PET_COLS, 20, 10)
    p.list:SetPoint("TOPLEFT", 0, -84)
    p.list:SetPoint("BOTTOMRIGHT", 0, 126)

    p.items = {}
    local function Add(w, y)
        w:SetPoint("BOTTOMLEFT", 0, y)
        p.items[#p.items + 1] = w
    end
    Add(W.Check(p, "Show what a beast teaches in its tooltip", function() return db.tooltip end,
        function(v) db.tooltip = v end,
        "Only for beasts known to teach a rank: from taming them, or from learning a rank while they were your pet."), 96)
    Add(W.Check(p, "Chat alert for teachers, rare beasts and a new pet's ranks", function() return db.alert end,
        function(v) db.alert = v end,
        "When you target a beast that teaches a rank you're missing, or a rare you haven't tamed, and right after you tame."), 72)

    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 0, "BOTTOM", 10)
    p.note:SetText("\"You\" is the rank you've learned, read from the Beast Training window each time you open it. "
        .. "\"Best\" is the highest rank your pet's level allows. Training point costs show once Beast Training "
        .. "has listed them. Abilities new on WoW Forever (Sonic Blast, Swipe, Mine!...) have no rank levels "
        .. "until Beast Training shows them. /cf class pet reset forgets what you know.")
end

function F.refresh(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    if not InCombatLockdown() then ReadPet() end
    local info = PetInfo()
    local fam = info and info.family or char.lastFamily
    local level = info and info.level or char.lastLevel

    if info then
        local bits = { (info.name or "Your pet") .. ": " .. info.family .. ", level " .. (info.level or "?") }
        if info.happiness then bits[#bits + 1] = HAPPY[info.happiness] or tostring(info.happiness) end
        if info.loyalty then bits[#bits + 1] = "loyalty " .. tostring(info.loyalty) end
        p.info:SetText(table.concat(bits, "  ·  "))
        if info.tpTotal then
            local free = info.tpTotal - (info.tpSpent or 0)
            p.tp:SetText(("Training points: %s free of %d"):format(C(free > 0 and GREEN or GREY, free), info.tpTotal))
        else
            p.tp:SetText(C(GREY, "Training points: not readable on this client"))
        end
    elseif fam then
        p.info:SetText(C(GREY, ("No pet out. Showing your last one: %s, level %s."):format(fam, level or "?")))
        p.tp:SetText("")
    else
        p.info:SetText(C(GREY, "Call your pet to see what it can learn."))
        p.tp:SetText("")
    end

    local data = {}
    if fam then
        for _, ab in ipairs(FamilyAbilities(fam)) do
            local levels = Levels(ab)
            local n = NumRanks(ab)
            local you = KnownRank(ab)
            local has = info and petSpells[ab] or nil
            -- best: the highest rank the pet's level allows; teach: the highest of those you know.
            local best, teach = 0, 0
            for r = 1, n do
                if levels[r] and level and levels[r] <= level then
                    best = r
                    if Knows(ab, r) then teach = r end
                end
            end
            local cost = teach > 0 and db.costs[ab] and db.costs[ab][teach]

            local step, r, g, b
            if n == 0 then
                step, r, g, b = C(GREY, "ranks not known yet"), 0.7, 0.7, 0.7
            elseif best == 0 then
                step = C(GREY, ("pet level %d for rank 1"):format(levels[1] or 0))
            elseif info and (has or 0) < teach then
                step = C(YELLOW, ("teach rank %d at Beast Training"):format(teach))
            elseif you < best then
                step = C(RED, ("find rank %d (Taming tab)"):format(best))
            elseif info then
                step = C(GREEN, "up to date")
            else
                step = C(GREEN, "you know the best rank")
            end
            local abLabel = ab
            if H.ABILITIES[ab] and H.ABILITIES[ab].new then abLabel = ab .. C(GREY, " (new)") end
            data[#data + 1] = {
                cols = { abLabel, you > 0 and tostring(you) or C(GREY, "-"),
                    info and (has and tostring(has) or C(GREY, "-")) or C(GREY, "?"),
                    best > 0 and tostring(best) or C(GREY, "-"),
                    cost and tostring(cost) or C(GREY, "?"), step },
                r = r, g = g, b = b,
                tip = function(tt)
                    tt:SetText(ab, 1, 1, 1)
                    for i = 1, n do
                        local lv = levels[i]
                        local c = db.costs[ab] and db.costs[ab][i]
                        local line = ("Rank %d: pet level %s%s"):format(i, lv or "?", c and (", " .. c .. " TP") or "")
                        if Knows(ab, i) then tt:AddLine(line .. "  (known)", 0.4, 0.87, 0.4)
                        else tt:AddLine(line, 0.7, 0.7, 0.7) end
                    end
                    if n == 0 then tt:AddLine("Open Beast Training to read its ranks.", 0.7, 0.7, 0.7, true) end
                end,
                onClick = function() CF.Open("class", "taming") end,
            }
        end
    end
    p.list:SetData(data, fam and "" or "No pet seen yet.")
end

CF.Class.Add("HUNTER", F)

---------------------------------------------------------------------------
-- Taming tab
---------------------------------------------------------------------------
local TAME_COLS = { { 130 }, { 34, "RIGHT" }, { 170, flex = true }, { 54, "CENTER" }, { 140 }, { 70, "RIGHT" } }

local T = {
    key = "taming",
    label = "Taming",
    summary = "where to tame teachers",
    defaults = {
        scope = "pet",      -- "pet": your pet's family; "all": every ability
        usable = true,      -- only ranks your pet's level allows
        zoneOnly = false,
        likely = true,      -- add beasts to check (family and level fit)
    },
}

function T:OnLogin() tamingDB = self.db end

function T.build(p)
    p.items = {}
    local function Add(w, x, y) w:SetPoint("TOPLEFT", x, y); p.items[#p.items + 1] = w end
    Add(W.Choice(p, "Show", { { "pet", "My pet" }, { "all", "Every family" } },
        function() return tamingDB.scope end, function(v) tamingDB.scope = v end, Changed), 0, 0)
    Add(W.Check(p, "Ranks my pet's level allows", function() return tamingDB.usable end,
        function(v) tamingDB.usable = v end, nil, Changed), 0, -28)
    Add(W.Check(p, "Only my zone", function() return tamingDB.zoneOnly end,
        function(v) tamingDB.zoneOnly = v end, nil, Changed), 220, -28)
    Add(W.Check(p, "Beasts to check", function() return tamingDB.likely end,
        function(v) tamingDB.likely = v end,
        "Beasts nobody has confirmed yet whose family and level fit the rank. Tame one and the addon reads "
        .. "what it knows: it then shows as a teacher, or drops off the list.", Changed), 360, -28)

    p.hdr = W.ListHeader(p, TAME_COLS, { "Rank", "Lvl", "Beast", "Level", "Zone", "Where" })
    p.hdr:SetPoint("TOPLEFT", 0, -58)
    p.hdr:SetPoint("TOPRIGHT", 0, -58)
    p.list = W.List(p, TAME_COLS, 20, 12)
    p.list:SetPoint("TOPLEFT", 0, -78)
    p.list:SetPoint("BOTTOMRIGHT", 0, 52)
    p.status = W.Text(p, 12)
    p.status:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 8, -6)
    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 0, "BOTTOM", 10)
    p.note:SetText("White: known to teach the rank. Grey: worth checking. Click a beast for a map pin "
        .. "(TomTom if you have it). Beast levels and spawns are from WoW Forever's database.")
end

function T.refresh(p)
    for _, w in ipairs(p.items) do w.Refresh() end
    local missing = MissingRanks(tamingDB)
    local data, ranks, sure = {}, 0, 0
    for _, e in ipairs(missing) do
        ranks = ranks + 1
        local label = RankLabel(e.ab, e.r)
        if #e.teachers == 0 then
            data[#data + 1] = { cols = { label, tostring(e.level), C(GREY, "no beast known yet"), "", "", "" } }
        end
        local anySure = false
        for i, t in ipairs(e.teachers) do
            local b = H.BEASTS[t.npc]
            local zone, where = Zone(b[6])
            local spot = (where == "D" and "inside") or (b[7] and ("%.0f, %.0f"):format(b[7], b[8])) or ""
            local cls = CLASS_LABEL[b[5]]
            local name = b[1] .. (cls and C(YELLOW, " (" .. cls .. ")") or "")
            if t.sure then anySure = true end
            local c = t.sure and 0.95 or 0.6
            data[#data + 1] = {
                cols = { i == 1 and label or "", i == 1 and tostring(e.level) or "", name, BeastLevel(b), zone, spot },
                r = c, g = c, b = c, mark = t.near == 0,
                onClick = function() Waypoint(t.npc) end,
                tip = function(tt)
                    tt:SetText(b[1], 1, 1, 1)
                    tt:AddLine(("%s, level %s%s"):format(b[2], BeastLevel(b), cls and (", " .. cls) or ""), 0.8, 0.8, 0.8)
                    tt:AddLine(zone .. (b[7] and ("  %.1f, %.1f"):format(b[7], b[8]) or ""), 0.8, 0.8, 0.8)
                    if t.sure then
                        tt:AddLine("Teaches " .. label .. ".", 0.4, 0.87, 0.4)
                    else
                        tt:AddLine("Might teach " .. label .. ": its family and level fit. Tame it to find out.", 0.7, 0.7, 0.7, true)
                    end
                    tt:AddLine("Click for a map pin.", 0.55, 0.55, 0.55)
                end,
            }
        end
        if e.more then
            data[#data + 1] = { cols = { "", "", C(GREY, ("+%d more beasts to check further away"):format(e.more)), "", "", "" } }
        end
        if anySure then sure = sure + 1 end
    end
    local info = PetInfo()
    local fam = info and info.family or char.lastFamily
    local empty
    if tamingDB.scope == "pet" and not fam then
        empty = "Call your pet, or switch to Every family."
    elseif not char.scanned then
        empty = "Open Beast Training once so the addon knows which ranks you have."
    else
        empty = "Nothing missing here."
    end
    p.list:SetData(data, empty)
    p.status:SetText(ranks == 0 and "" or ("%d ranks to find, %d with a known teacher%s"):format(ranks, sure,
        char.scanned and "" or C(YELLOW, "  ·  open Beast Training so it knows what you have")))
end

CF.Class.Add("HUNTER", T)

---------------------------------------------------------------------------
-- Rare pets tab
---------------------------------------------------------------------------
local RARE_COLS = { { 22, "CENTER" }, { 160 }, { 90 }, { 54, "CENTER" }, { 140 }, { 160, flex = true } }

local R = {
    key = "rares",
    label = "Rare pets",
    summary = "rare pets",
    defaults = { hideTamed = false },
    charDefaults = { tamed = {} },   -- [npcID] = true
}

function R:OnLogin() raresDB, raresChar = self.db, self.char end

local rareList
local function RareList()
    if rareList then return rareList end
    rareList = {}
    local seen = {}
    for npc, b in pairs(H.BEASTS) do
        if b[5] == "r" or b[5] == "re" then rareList[#rareList + 1] = npc; seen[npc] = true end
    end
    for _, npc in ipairs(H.NOTABLE) do
        if not seen[npc] and H.BEASTS[npc] then rareList[#rareList + 1] = npc end
    end
    table.sort(rareList, function(a, b)
        local x, y = H.BEASTS[a], H.BEASTS[b]
        if x[3] ~= y[3] then return x[3] < y[3] end
        return x[1] < y[1]
    end)
    return rareList
end

function R.build(p)
    p.hide = W.Check(p, "Hide the ones I've tamed", function() return raresDB.hideTamed end,
        function(v) raresDB.hideTamed = v end, nil, Changed)
    p.hide:SetPoint("TOPLEFT", 0, 0)
    p.hdr = W.ListHeader(p, RARE_COLS, { "", "Beast", "Family", "Level", "Zone", "Notes" })
    p.hdr:SetPoint("TOPLEFT", 0, -28)
    p.hdr:SetPoint("TOPRIGHT", 0, -28)
    p.list = W.List(p, RARE_COLS, 20, 14)
    p.list:SetPoint("TOPLEFT", 0, -48)
    p.list:SetPoint("BOTTOMRIGHT", 0, 34)
    p.note = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.note, p, 0, 0, "BOTTOM", 10)
    p.note:SetText("Click for a map pin (TomTom if you have it). Shift-click to mark one tamed; taming one marks it "
        .. "by itself. Levels and spawns are from WoW Forever's database.")
end

function R.refresh(p)
    p.hide.Refresh()
    local myZone = MyZone()
    local data = {}
    for _, npc in ipairs(RareList()) do
        local b = H.BEASTS[npc]
        local tamed = raresChar.tamed[npc]
        if not (tamed and raresDB.hideTamed) then
            local zone = Zone(b[6])
            local cls = CLASS_LABEL[b[5]]
            local note = H.RARES[npc] or ""
            if cls == "rare elite" and note == "" then note = "Rare elite" end
            if b[5] == "e" and note == "" then note = "Elite" end
            data[#data + 1] = {
                cols = { tamed and "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t" or "", b[1], b[2], BeastLevel(b), zone, note },
                mark = zone == myZone,
                r = tamed and 0.55 or nil, g = tamed and 0.55 or nil, b = tamed and 0.55 or nil,
                onClick = function()
                    if IsShiftKeyDown() then
                        raresChar.tamed[npc] = not tamed or nil
                        Changed()
                    else
                        Waypoint(npc)
                    end
                end,
                tip = function(tt)
                    tt:SetText(b[1], 1, 1, 1)
                    tt:AddLine(("%s, level %s%s"):format(b[2], BeastLevel(b), cls and (", " .. cls) or ""), 0.8, 0.8, 0.8)
                    tt:AddLine(zone .. (b[7] and ("  %.1f, %.1f"):format(b[7], b[8]) or ""), 0.8, 0.8, 0.8)
                    if H.RARES[npc] then tt:AddLine(H.RARES[npc], 1, 0.82, 0, true) end
                    local line = TooltipLines(npc)
                    if line then tt:AddLine(line) end
                    tt:AddLine("Click for a map pin, shift-click to mark tamed.", 0.55, 0.55, 0.55)
                end,
            }
        end
    end
    p.list:SetData(data, "You've tamed them all.")
end

CF.Class.Add("HUNTER", R)
