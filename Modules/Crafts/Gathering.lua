-- Professions: gathering. The skill herbs and ore need on the minimap's tooltip, and word of
-- it when your skill reaches a new one. What there is to gather, where and from which skill, is
-- Map & travel's (CF.Map.Nodes, which works with that section off). The reminder to switch
-- tracking on is in Class, Reminders.
--
-- Saved: char.gatherSkill[kind] = the skill already told about

local _, CF = ...
local M = CF.modules.crafts
local Plain = CF.Plain

local PAGE = "gathering"
local KINDS = { { "herb", "Herbalism" }, { "ore", "Mining" } }

local function Nodes() return CF.Map and CF.Map.Nodes end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------
-- Names as the minimap writes them: several in one text, with icons and colors.
local function Split(text)
    text = text:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", "\n")
    local out = {}
    for name in text:gmatch("[^\n]+") do out[#out + 1] = strtrim(name) end
    return out
end

local function LineText(tt, i)
    local name = tt.GetName and tt:GetName()
    local fs = name and _G[name .. "TextLeft" .. i]
    local text = fs and Plain(fs:GetText())
    return type(text) == "string" and text or nil
end

-- What a tooltip says under the names. Skips what's there already: the game may run one twice.
local function AddSkills(f, tt)
    local N = Nodes()
    if not (N and tt.NumLines and tt.AddLine) then return end
    local nodes, seen, there = {}, {}, {}
    for i = 1, Plain(tt:NumLines()) or 0 do
        local text = LineText(tt, i)
        if text then
            there[text] = true
            for _, name in ipairs(Split(text)) do
                local node = N.Get(name)
                if node and (node.kind == "herb" or node.kind == "ore") and not seen[node] and (f:Opt("others") or N.Mine(node)) then
                    seen[node] = true
                    nodes[#nodes + 1] = node
                end
            end
        end
    end
    local added
    for _, node in ipairs(nodes) do
        local needs = N.Needs(node)
        local text = needs and (#nodes > 1 and N.Title(node) .. ": " .. needs or needs)
        if text and not there[text] then
            local r, g, b = N.Color(node)
            tt:AddLine(text, r, g, b)
            added = true
        end
    end
    if added then tt:Show() end     -- makes room for the lines
end

local hooked
CF:NewFeature("crafts", {
    key = "nodeTooltips", label = "Skill needed on herbs and ore", page = PAGE,
    tip = "The minimap's tooltip for a herb or a vein says which skill it needs, in the color of your chance for a skill point: orange, "
        .. "yellow, green or grey, and red when it's too hard for you.",
    options = {
        { key = "world", label = "Also when I point at one in the world", default = true },
        { key = "others", label = "Also for professions I don't have", default = true },
        { label = "Tracking reminder", kind = "button", width = 150, click = function() CF.Open("class", "shared") end,
          tip = "Finding herbs, minerals or fish switched off? The reminder for that is in the class section, under Reminders." },
    },
    Enable = function(f)
        if hooked or not CF.Tips then return end
        hooked = true
        CF.Tips.On("MinimapMouseover", function(tt) if f.active then AddSkills(f, tt) end end)
        CF.Tips.On("Object", function(tt) if f.active and f:Opt("world") then AddSkills(f, tt) end end)
    end,
})

---------------------------------------------------------------------------
-- A new herb or ore
---------------------------------------------------------------------------
local CONTINENTS = { 1414, 1415 }

-- fn(names) with up to three zones that have the most spots, a zone at a time so nothing stutters.
local function Zones(f, node, fn)
    local N, maps, best, at = Nodes(), {}, {}, 0
    for _, continent in ipairs(CONTINENTS) do
        for _, info in ipairs(C_Map.GetMapChildrenInfo and C_Map.GetMapChildrenInfo(continent, Enum.UIMapType and Enum.UIMapType.Zone or 3) or {}) do
            if Plain(info.mapID) and Plain(info.name) then maps[#maps + 1] = info end
        end
    end
    local function Next()
        at = at + 1
        local info = maps[at]
        if info then
            local n = 0
            for _, s in ipairs(N.Spots(info.mapID)) do
                for _, x in ipairs(s.nodes) do if x == node then n = n + 1 end end
            end
            if n > 0 then best[#best + 1] = { info.name, n } end
            return f:After(0.05, Next)
        end
        table.sort(best, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
        local names = {}
        for i = 1, math.min(3, #best) do names[i] = best[i][1] end
        fn(names)
    end
    Next()
end

local function Tell(f, node, kind)
    local N = Nodes()
    local title = N.Title(node)
    CF.Alerts.Show({ key = "gather:" .. node.name, text = ("You can gather %s now"):format(title), icon = N.Icon(node),
        color = { 0.4, 0.87, 0.4 }, seconds = 6, sound = f:Opt("sound") and SOUNDKIT and SOUNDKIT.MAP_PING or nil })
    if not f:Opt("zones") then return end
    Zones(f, node, function(names)
        CF.Print(#names > 0 and ("%s (%s %d): most of it is in %s."):format(title, kind, node.skill, table.concat(names, ", "))
            or ("%s (%s %d): no known places."):format(title, kind, node.skill), M.title)
    end)
end

local function Check(f)
    local N = Nodes()
    if not (N and M.char) then return end
    M.char.gatherSkill = M.char.gatherSkill or {}
    local told = M.char.gatherSkill
    for _, k in ipairs(KINDS) do
        local rank, bonus = N.Skill(k[1])
        if rank then
            local now, before = rank + (bonus or 0), told[k[1]]
            if before and now > before then
                for _, node in ipairs(N.list) do
                    if node.kind == k[1] and node.skill > before and node.skill <= now then Tell(f, node, k[2]) end
                end
            end
            -- The highest so far: taking gear with skill off and on again isn't news.
            told[k[1]] = math.max(now, before or 0)
        else
            told[k[1]] = nil        -- given up: start over with whatever comes
        end
    end
end

CF:NewFeature("crafts", {
    key = "newNodes", label = "New herbs and ore you can gather", page = PAGE,
    tip = "Tells you when your Herbalism or Mining gets high enough for another herb or vein.",
    options = {
        { key = "zones", label = "Say in chat where it grows", default = true, tip = "The zones with the most known spots, from public databases." },
        { key = "sound", label = "With a sound", default = true },
    },
    events = {
        SKILL_LINES_CHANGED = function(f)
            if f.soon then return end
            f.soon = true
            f:After(0.5, function() f.soon = nil; Check(f) end)
        end,
    },
    Enable = function(f)
        f.soon = nil
        f:After(3, function() Check(f) end)
    end,
})
