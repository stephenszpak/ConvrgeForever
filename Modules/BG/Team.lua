-- PvP: the enemy team, a list on the screen in battlegrounds. Click a name to target that player.
--
-- Names, classes and races come from the scoreboard, which never hides those. Its numbers, talents and roles are hidden
-- during a match, and so is health, so who heals and who is dead isn't shown. The scoreboard can be filtered in the
-- game's own window; that filter is left alone, and who was known stays listed while it hides the enemy.
--
-- The rows are secure macro buttons. Which player each is for, and in what order, only changes out of combat: whoever
-- leaves during a fight is greyed out where they stand, and whoever joins is counted in the title until it's over.
-- Everything drawn on a row is on its bar, which isn't protected.

local _, CF = ...
local W, D, Plain, BG = CF.W, CF.Display, CF.Plain, CF.BG
local KEY = "bg.enemyTeam"

local PAD, GAP, HEAD = 3, 1, 18
local GREY = { 0.45, 0.45, 0.45 }

local function Text(v)
    v = Plain(v)
    return type(v) == "string" and v ~= "" and v or nil
end
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return Plain(v) end
end

local function ClassColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return 0.7, 0.7, 0.7
end

local function SetClassIcon(t, class)
    local atlas = class and Ask(GetClassAtlas, class)
    if atlas then t:SetAtlas(atlas) end
    t:SetAlpha(atlas and 1 or 0)
end

---------------------------------------------------------------------------
-- Who's on the enemy team
---------------------------------------------------------------------------
local known = {}        -- [name] = { name, class, race, gone = true, seen = the reading they were last in }
local reading = 0

-- True when somebody came or went.
local function Read()
    local n, get = Ask(GetNumBattlefieldScores), C_PvP and C_PvP.GetScoreInfo
    if type(n) ~= "number" or not get then return false end
    local side, found, whole, changed = BG.MySide(), 0, true, false
    reading = reading + 1
    for i = 1, n do
        local info = Ask(get, i)
        local name = type(info) == "table" and Text(info.name)
        local faction = name and Plain(info.faction)
        if not (name and faction) then
            whole = false
        elseif faction ~= side then
            found = found + 1
            local e = known[name]
            if not e then e = { name = name }; known[name] = e; changed = true end
            if e.gone then e.gone = nil; changed = true end
            e.class, e.race, e.seen = Text(info.classToken) or e.class, Text(info.raceName) or e.race, reading
        end
    end
    -- None at all is the scoreboard's filter, unless the game says their team is empty.
    if found == 0 then
        local team = Ask(C_PvP.GetTeamInfo, 1 - side)
        whole = whole and type(team) == "table" and Plain(team.size) == 0
    end
    if whole then
        for _, e in pairs(known) do
            if e.seen ~= reading and not e.gone then e.gone = true; changed = true end
        end
    end
    return changed
end

local SORT = {
    name = function(a, b) return a.name < b.name end,
    class = function(a, b)
        local x, y = a.class or "~", b.class or "~"
        if x ~= y then return x < y end
        return a.name < b.name
    end,
}

---------------------------------------------------------------------------
-- The list. The preview beside the settings is one too, without secure buttons.
---------------------------------------------------------------------------
local function Tip(self)
    local e = self.who
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(e.name, ClassColor(e.class))
    if e.race then GameTooltip:AddLine(e.race, 1, 1, 1) end
    GameTooltip:AddLine(e.gone and "Left the battleground." or "Click to target.", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end

local function MakeList(f, parent, secure)
    local v = { rows = {}, order = {}, classes = {} }
    v.frame = CreateFrame("Frame", secure and "ConvrgeForeverEnemyTeam" or nil, parent, "BackdropTemplate")
    v.frame:Hide()
    v.art = CreateFrame("Frame", nil, v.frame)
    v.art:SetAllPoints()
    v.title = v.art:CreateFontString(nil, "OVERLAY")
    v.title:SetPoint("TOPLEFT", PAD + 2, -PAD - 1)
    v.title:SetPoint("TOPRIGHT", -PAD - 2, -PAD - 1)
    v.title:SetJustifyH("LEFT")
    v.title:SetWordWrap(false)
    v.title:SetHeight(HEAD - 4)
    v.counts = CreateFrame("Frame", nil, v.art, "BackdropTemplate")
    v.counts:SetPoint("TOPLEFT", v.frame, "BOTTOMLEFT", 0, -2)
    v.counts:SetPoint("TOPRIGHT", v.frame, "BOTTOMRIGHT", 0, -2)
    v.counts.cells = {}

    local function Row(i)
        local b = v.rows[i]
        if b then return b end
        b = CreateFrame("Button", nil, v.frame, secure and "SecureActionButtonTemplate" or nil)
        if secure then
            b:RegisterForClicks("AnyUp", "AnyDown")
            b:SetAttribute("type1", "macro")
            b:HookScript("OnEnter", Tip)
            b:HookScript("OnLeave", GameTooltip_Hide)
        end
        b.bar = D.Bar(b)
        b.bar:SetPoint("TOPLEFT")
        b.bar:Set(1)
        b.mark = b.bar.sb:CreateTexture(nil, "OVERLAY")
        b.mark:SetColorTexture(1, 1, 1, 1)
        b.mark:SetWidth(3)
        b.mark:SetPoint("TOPRIGHT")
        b.mark:SetPoint("BOTTOMRIGHT")
        v.rows[i] = b
        return b
    end

    -- Who each row is for, where the rows are and how big. For the real list out of combat only.
    function v:Arrange(list)
        self.order = list
        local n = math.min(#list, f:Opt("rows"))
        self.shown = n
        local width, height, head = f:Opt("width"), f:Opt("height"), f:Opt("title") and HEAD or 0
        local cols = math.max(1, math.min(f:Opt("columns"), n))
        local down = math.max(1, math.ceil(n / cols))
        for i = 1, n do
            local b = Row(i)
            b.who = list[i]
            if secure then b:SetAttribute("macrotext1", self.sample and "" or "/targetexact " .. list[i].name) end
            b:SetSize(width, height)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", PAD + math.floor((i - 1) / down) * (width + GAP), -PAD - head - (i - 1) % down * (height + GAP))
            b.bar:Style({ width = width, height = height, icon = f:Opt("icons") and true or false })
            b:Show()
        end
        for i = n + 1, #self.rows do
            local b = self.rows[i]
            if secure then b:SetAttribute("macrotext1", "") end
            b.who = nil
            b:Hide()
        end
        self.frame:SetSize(cols * (width + GAP) - GAP + 2 * PAD, down * (height + GAP) - GAP + head + 2 * PAD)
        self.frame:SetShown(n > 0)
        self:Draw()
    end

    -- How many of each class, as many to a line as fit
    local function DrawCounts(self, list)
        local c = self.counts
        c:SetShown(f:Opt("counts") and self.shown > 0)
        if not c:IsShown() then return end
        local n, by = 0, self.classes
        wipe(by)
        for _, e in ipairs(list) do
            if not e.gone and e.class then
                if not by[e.class] then n = n + 1; by[n] = e.class end
                by[e.class] = (by[e.class] or 0) + 1
            end
        end
        table.sort(by)
        local size, look = 16, D.Look()
        local each = size + 20
        local fit = math.max(1, math.floor((self.frame:GetWidth() - 2 * PAD) / each))
        for i = 1, math.max(n, #c.cells) do
            local cell = c.cells[i]
            if not cell then
                cell = { icon = c:CreateTexture(nil, "ARTWORK"), text = c:CreateFontString(nil, "OVERLAY") }
                cell.icon:SetSize(size, size)
                cell.text:SetPoint("LEFT", cell.icon, "RIGHT", 3, 0)
                c.cells[i] = cell
            end
            cell.icon:SetShown(i <= n)
            cell.text:SetShown(i <= n)
            if i <= n then
                cell.icon:SetPoint("TOPLEFT", PAD + (i - 1) % fit * each, -PAD - math.floor((i - 1) / fit) * (size + 2))
                SetClassIcon(cell.icon, by[i])
                D.SetFont(cell.text, look, 12)
                cell.text:SetText(by[by[i]])
                cell.text:SetTextColor(ClassColor(by[i]))
            end
        end
        c:SetHeight(math.max(1, math.ceil(n / fit)) * (size + 2) - 2 + 2 * PAD)
        D.Paint(c, look)
    end

    -- What can change at any time: colors, who left, the count.
    function v:Draw(all)
        local look = D.Look()
        D.Paint(self.frame, look)
        self.frame:SetAlpha(f:Opt("opacity") / 100)
        for i = 1, self.shown or 0 do
            local b = self.rows[i]
            local e, bar = b.who, b.bar
            local r, g, bl = ClassColor(e.class)
            if e.gone then r, g, bl = GREY[1], GREY[2], GREY[3] end
            if f:Opt("classRow") then
                bar.sb:SetStatusBarColor(r * 0.65, g * 0.65, bl * 0.65, 1)      -- white has to be readable on it
                bar.label:SetTextColor(1, 1, 1)
            else
                bar.sb:SetStatusBarColor(0.16, 0.16, 0.17, 1)
                bar.label:SetTextColor(r, g, bl)
            end
            bar.label:SetText(f:Opt("firstOnly") and e.name:match("^[^%s%-]+") or e.name)
            bar.value:SetText(e.gone and "left" or f:Opt("race") and e.race or "")
            bar.value:SetTextColor(0.85, 0.85, 0.85)
            bar:SetAlpha(e.gone and 0.5 or 1)
            if f:Opt("icons") then SetClassIcon(bar.icon, e.class) end
        end
        self:DrawTarget()

        local here, new = 0, 0
        for _, e in ipairs(self.order) do
            if not e.gone then here = here + 1 end
            e.listed = true
        end
        if all then
            for _, e in pairs(all) do if not (e.gone or e.listed) then new = new + 1 end end
        end
        for _, e in ipairs(self.order) do e.listed = nil end
        D.SetFont(self.title, look, 12)
        local text = "Enemy Team  " .. W.C(W.GREY, here)
        if new > 0 then text = text .. "  " .. W.C(W.YELLOW, ("+%d new"):format(new))
        elseif #self.order > (self.shown or 0) then text = text .. W.C(W.GREY, (", %d shown"):format(self.shown or 0)) end
        self.title:SetText(text)
        self.title:SetShown(f:Opt("title") and true or false)
        DrawCounts(self, self.order)
    end

    function v:DrawTarget()
        for i = 1, self.shown or 0 do
            local b = self.rows[i]
            local name = b.who.name
            local yours = f:Opt("target") and self.target and (name == self.target or name:sub(1, #self.target + 1) == self.target .. "-") or false
            b.mark:SetShown(yours)
            D.Paint(b.bar, D.Look(), yours and { 1, 1, 1, 1 } or nil)
        end
    end
    return v
end

local SAMPLE = {}
for i, e in ipairs({ { "DRUID", "Night Elf", "Elun Mossglen" }, { "HUNTER", "Dwarf", "Bram Ironsight" }, { "MAGE", "Gnome", "Tilly Sparkwell" },
    { "MAGE", "Human", "Cora Vale" }, { "PALADIN", "Human", "Aldric Dawnford" }, { "PRIEST", "Human", "Wren Ashby" },
    { "ROGUE", "Night Elf", "Shade Willow" }, { "WARLOCK", "Gnome", "Fizz Emberwick" }, { "WARRIOR", "Dwarf", "Durgan Stonefist" },
    { "WARRIOR", "Human", "Marcus Hale" } }) do
    SAMPLE[i] = { class = e[1], race = e[2], name = e[3], gone = i == 7 or nil }
end

local function ShowSample(f, v)
    v.sample, v.target = true, "Cora Vale"
    local list = {}
    for i, e in ipairs(SAMPLE) do list[i] = e end
    table.sort(list, SORT[f:Opt("sort")] or SORT.class)
    v:Arrange(list)
end

---------------------------------------------------------------------------
-- In a battleground
---------------------------------------------------------------------------
local team

local function Arrange()
    local v = team.list
    if not v then
        if not team.active then return end
        v = MakeList(team, UIParent, true)
        team.list = v
        v.frame:SetFrameStrata("LOW")
        v.frame:SetClampedToScreen(true)
        CF.Layout.Register(KEY, {
            frame = v.frame, label = "Enemy team", default = { "RIGHT", "RIGHT", -260, 60 }, place = true, fixedSize = true, edge = "TOP",
            active = function() return team.active end,
            preview = function(on)
                team.preview = on and team.active and not team.inside or false
                CF.AfterCombat(KEY, Arrange)
            end,
        })
        W.OnSkinChanged(function() if team.active then v:Draw(known) end end)
    end
    if team.active and team.preview then return ShowSample(team, v) end
    local list = {}
    if team.active then
        for name, e in pairs(known) do
            if e.gone then known[name] = nil else list[#list + 1] = e end
        end
        table.sort(list, SORT[team:Opt("sort")] or SORT.class)
    end
    v.sample, v.target = nil, team.target
    v:Arrange(list)
end

local function Update()
    if team.list and InCombatLockdown() then
        if team.inside then team.list:Draw(known) else team.list.frame:SetAlpha(0) end      -- it can't be hidden yet
    end
    CF.AfterCombat(KEY, Arrange)
end

local function Target()
    local name
    if Ask(UnitIsPlayer, "target") then
        local first, second = UnitName("target")
        name, second = Text(first), Text(second)
        if name and second then
            name = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() and name .. (Constants and Constants.CharacterNameSeparatorConsts
                and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or " ") .. second or name .. "-" .. second
        end
    end
    team.target = name
    local v = team.list
    if v and not v.sample then v.target = name; v:DrawTarget() end
end

-- The scoreboard's event comes every frame while the game's window is open: once a second is plenty.
local function Scores()
    if team.soon then return end
    team.soon = true
    team:After(1, function()
        team.soon = nil
        if team.inside and Read() then Update() end
    end)
end

local LISTEN = { UPDATE_BATTLEFIELD_SCORE = Scores, PLAYER_TARGET_CHANGED = Target }

local function Place(f, again)
    local map = f.active and BG.Here() or nil
    if map == f.inside and not again then return end
    if (map ~= nil) ~= (f.inside ~= nil) then
        for event, fn in pairs(LISTEN) do if map then CF.On(event, fn) else CF.Off(event, fn) end end
        if f.ticker then f.ticker:Cancel(); f.ticker = nil end
        if map then f.ticker = f:Every(8, function() BG.AskScores(4) end) end
    end
    f.inside = map
    wipe(known)
    f.target = nil
    if map then
        Target()
        BG.AskScores(1)
        Scores()
    end
    Update()
end

team = CF:NewFeature("bg", {
    key = "enemyTeam", label = "Enemy Team", page = "battles",
    tip = "In a battleground, a list of the enemy players with their class. Click one to target them. The list changes only out of combat: "
        .. "during a fight, whoever leaves is greyed out and whoever joins is counted at the top. The game hides health and roles in "
        .. "battlegrounds, so who heals isn't shown.",
    options = {
        { key = "sort", label = "In order of", kind = "choice", default = "class", choices = { { "class", "Class" }, { "name", "Name" } } },
        { key = "icons", label = "Class icons", default = true },
        { key = "race", label = "Race", default = false },
        { key = "firstOnly", label = "First names only", default = false, tip = "Two players can share a first name. A click still picks the right one." },
        { key = "classRow", label = "Rows in class color", default = true, tip = "Off: dark rows, with the names in class color." },
        { key = "target", label = "Mark your target", default = true },
        { key = "title", label = "Title with how many there are", default = true },
        { key = "counts", label = "How many of each class", default = true, tip = "A line below the list." },
        { key = "rows", label = "Players at most", kind = "stepper", min = 5, max = 40, step = 1, big = 5, default = 40 },
        { key = "columns", label = "Columns", kind = "stepper", min = 1, max = 4, step = 1, big = 1, default = 1 },
        { key = "width", label = "Width", kind = "stepper", min = 80, max = 300, step = 5, big = 25, default = 160 },
        { key = "height", label = "Height of a row", kind = "stepper", min = 12, max = 32, step = 1, big = 4, default = 18 },
        { key = "opacity", label = "Opacity", kind = "stepper", min = 20, max = 100, step = 5, big = 20, default = 100 },
        { label = "Move it with /cf move.", kind = "note" },
    },
    events = {
        PLAYER_ENTERING_WORLD = function(f) Place(f, true) end,
        ZONE_CHANGED_NEW_AREA = function(f) Place(f) end,
    },
    Enable = function(f)
        f.soon = nil
        Place(f, true)
    end,
    Disable = function(f)
        f.preview = false
        Place(f, true)
    end,
    Changed = Update,
    Sample = function(f, stage)
        local v = MakeList(f, stage)
        return { frame = v.frame, Draw = function() ShowSample(f, v) end,
            Size = function()
                local w, h = v.frame:GetSize()
                return w, h + (f:Opt("counts") and v.counts:GetHeight() * 2 + 4 or 0)     -- it hangs below, and the list is centered
            end }
    end,
})
