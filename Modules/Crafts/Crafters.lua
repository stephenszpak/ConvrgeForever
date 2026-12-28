-- Professions: who can make what. Your characters' recipes, your guild's (from members who
-- share theirs through ConvrgeForever too), and a helper for when somebody asks you for a craft.
--
-- For the other files here:
--   K.NewWindow(name, title, w, h)   a small movable window; a drag moves it, Escape shuts it
--   K.FullName(unit)                 first name and surname of a player, or nil
--   K.Whisper(name, text)            opens the chat box with a whisper in it. It never sends.
--   K.Crafters (C):
--     C.Mine()          { { key, name, class, you, lines = { [line] = { rank, max, set } } }, ... }; set[spellID] is
--                       true for what's known, or set is nil while that window wasn't seen yet
--     C.Guild()         the same for the guild; name, online (nil: can't say), class
--     C.State(c, r)     "known", "can", "later", "maybe" (skill is enough, recipes not read yet), or nil
--     C.Has(line)       has any of your characters this profession
--
-- Saved: db.crafters[charKey] = { name, realm, faction, class, seen, lines = { [line] = { rank, max, ids } } }
--        db.guild["<guild>-<ruleset>"][name] = { name, seen, lines = { [line] = { rank, hash, ids } } }
-- ids is a sorted list of spell IDs as differences in base 36; "+n" stands for n more, each one higher.

local _, CF = ...
local K = CF.Crafts
local M = CF.modules.crafts
local W, D, Plain = CF.W, CF.Display, CF.Plain
local C = {}
K.Crafters = C

local PAGE = "crafters"
local RECIPE_CLASS = 9
local alts, guild, orders        -- the features
local win

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

---------------------------------------------------------------------------
-- Small shared pieces
---------------------------------------------------------------------------
function K.NewWindow(name, title, w, h)
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)           -- a click or opening it brings it to the front, whole
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    W.Flat(f, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    f:Hide()
    tinsert(UISpecialFrames, name)
    f.title = W.Text(f, 16, 1, 1, 1, "title")
    f.title:SetPoint("TOPLEFT", 14, -12)
    f.title:SetText(W.Title(title))
    f.close = W.Button(f, "x", 22, 20, function() f:Hide() end)
    f.close:SetPoint("TOPRIGHT", -8, -8)
    return f
end

function K.FullName(unit)
    local name, second = UnitName(unit)
    name, second = Text(name), Text(second)
    if not name or name == UNKNOWNOBJECT then return nil end
    if not second then return name end
    local unique = RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()
    local sep = Constants and Constants.CharacterNameSeparatorConsts
    return name .. (unique and (sep and sep.CHARACTERNAME_SURNAME_SEPARATOR or " ") or "-") .. second
end

function K.Whisper(name, text)
    if ChatFrameUtil and ChatFrameUtil.SendTellWithMessage then return ChatFrameUtil.SendTellWithMessage(name, text) end
    local open = ChatFrameUtil and ChatFrameUtil.OpenChat or ChatFrame_OpenChat
    if open then open(("/w %s %s"):format(name, text)) end
end

-- Names come as "Anna Reed", or "Anna-Reed" in links and from the server: one spelling for keys.
local function NameKey(name)
    if Ambiguate then name = Ambiguate(name, "none") end
    return (name:gsub("%-", " "):lower())
end

local function Class(name, class)
    local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return color and color.colorStr and "|c" .. color.colorStr .. name .. "|r" or name
end

---------------------------------------------------------------------------
-- Lists of spells as short text
---------------------------------------------------------------------------
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function To36(n)
    local s = ""
    repeat
        local d = n % 36
        s = DIGITS:sub(d + 1, d + 1) .. s
        n = (n - d) / 36
    until n == 0
    return s
end

function C.Pack(ids)
    table.sort(ids)
    local out, last, run = {}, 0, 0
    local function EndRun()
        if run > 0 then out[#out + 1] = "+" .. To36(run) end
        run = 0
    end
    for _, id in ipairs(ids) do
        if id == last + 1 and #out > 0 then
            run = run + 1
        elseif id ~= last then
            EndRun()
            out[#out + 1] = To36(id - last)
        end
        last = id
    end
    EndRun()
    return table.concat(out, " ")
end

local MAX_ID, MAX_IDS = 9999999, 700
-- A set of the spells and how many; nil when the text isn't such a list.
function C.Unpack(text)
    local set, n, last = {}, 0, 0
    if type(text) ~= "string" or text:find("[^%w%+ ]") then return nil end
    for plus, word in text:gmatch("(%+?)([%w]+)") do
        local v = #word <= 6 and tonumber(word, 36)
        if not v or v < 1 then return nil end
        for _ = 1, plus == "+" and v or 1 do
            last = last + (plus == "+" and 1 or v)
            n = n + 1
            if last > MAX_ID or n > MAX_IDS then return nil end
            set[last] = true
        end
    end
    return set, n
end

local unpacked = setmetatable({}, { __mode = "v" })
local function SetOf(ids)
    if not ids then return nil end
    local set = unpacked[ids]
    if not set then set = C.Unpack(ids) or {}; unpacked[ids] = set end
    return set
end

local function Hash(text)
    local h = 7
    for i = 1, #text do h = (h * 31 + text:byte(i)) % 1073741789 end
    return To36(h)
end

---------------------------------------------------------------------------
-- This character
---------------------------------------------------------------------------
local function CharKey()
    local name, r = CF.PlayerName(), CF.Ruleset()
    return name and r and CF.KeyName(name) .. "-" .. r or nil
end

-- { [line] = { rank, max, ids } }; ids is nil for a profession whose window wasn't opened yet.
-- nil when the game doesn't say what professions there are.
local function Now()
    if not (K.Rank and GetProfessions) then return nil end
    local any
    for i = 1, 8 do if select(i, GetProfessions()) then any = true end end
    if not any then return nil end
    local out = {}
    for _, line in ipairs(K.LINES) do
        local rank, cap = K.Rank(line)
        if rank then
            local ids
            if K.Seen(line) then
                ids = {}
                for _, r in ipairs(K.List(line)) do if K.Known(r.id) then ids[#ids + 1] = r.id end end
            end
            out[line] = { rank = rank, max = cap, ids = ids and C.Pack(ids) or nil }
        end
    end
    return out
end

local mineCache, tips = nil, {}
local function Forget() mineCache = nil; wipe(tips) end

local function Save()
    local key, now = CharKey(), Now()
    Forget()
    if not (key and now) then return end
    M.db.crafters = M.db.crafters or {}
    local c = M.db.crafters[key] or {}
    for line, l in pairs(now) do l.ids = l.ids or c.lines and c.lines[line] and c.lines[line].ids end
    c.name, c.realm, c.class, c.seen, c.lines = CF.PlayerName(), CF.Ruleset(), Plain((select(2, UnitClass("player")))), time(), now
    c.faction = Plain((UnitFactionGroup("player")))
    M.db.crafters[key] = c
end

---------------------------------------------------------------------------
-- Your characters
---------------------------------------------------------------------------
-- Time Played's Characters page knows the skills of characters whose recipes weren't read yet.
local function FromSheets(c, sheet)
    for _, k in ipairs(type(sheet.skills) == "table" and sheet.skills or {}) do
        for _, line in ipairs(K.LINES) do
            if k.name == K.LineName(line) and not c.lines[line] then c.lines[line] = { rank = k.rank, max = k.max } end
        end
    end
end

function C.Mine()
    if mineCache then return mineCache end
    local list, byKey, me = {}, {}, CharKey()
    local realm, faction, all = CF.Ruleset(), Plain((UnitFactionGroup("player"))), alts and alts:Opt("all")
    local function Add(key, s)
        if key ~= me and not all and (s.realm ~= realm or (s.faction and faction and s.faction ~= faction)) then return nil end
        local c = byKey[key]
        if not c then
            c = { key = key, name = s.name or key:match("^[^%-]+"), class = s.class, you = key == me, lines = {} }
            byKey[key], list[#list + 1] = c, c
        end
        return c
    end
    for key, s in pairs(M.db and M.db.crafters or {}) do
        local c = Add(key, s)
        for line, l in pairs(c and s.lines or {}) do c.lines[line] = { rank = l.rank or 0, max = l.max, set = SetOf(l.ids) } end
    end
    local sheets = CF.db and type(CF.db.played) == "table" and CF.db.played.sheets
    for key, s in pairs(type(sheets) == "table" and sheets or {}) do
        local c = Add(key, s)
        if c then FromSheets(c, s) end
    end
    table.sort(list, function(a, b)
        if a.you ~= b.you then return a.you end
        if a.name ~= b.name then return a.name < b.name end
        return a.key < b.key
    end)
    mineCache = list
    return list
end

function C.Has(line)
    if K.Rank and K.Rank(line) then return true end
    for _, c in ipairs(C.Mine()) do if c.lines[line] then return true end end
    return false
end

function C.State(c, r)
    local l = c.lines[r.line]
    if not l then return nil end
    if l.set and l.set[r.id] then return "known" end
    if (l.rank or 0) < (r.learn or 0) and not r.guess then return "later" end
    return l.set and "can" or "maybe"
end

---------------------------------------------------------------------------
-- The guild: who's in it, and what they shared
---------------------------------------------------------------------------
local roster, rosterAt = nil, 0
-- { [name key] = { name, class, online } }, or nil while the game hasn't sent it.
local function Roster()
    if roster and GetTime() - rosterAt < 10 then return roster end
    if not (IsInGuild() and GetNumGuildMembers and GetGuildRosterInfo) then return nil end
    local out, any = {}, false
    for i = 1, Num((GetNumGuildMembers())) or 0 do
        local name, _, _, _, _, _, _, _, online, _, class = GetGuildRosterInfo(i)
        name = Text(name)
        if name then out[NameKey(name)] = { name = name, class = Text(class), online = Plain(online) and true or false }; any = true end
    end
    if not any then
        if C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end
        return nil
    end
    roster, rosterAt = out, GetTime()
    return out
end

-- What members of this guild shared; nil outside a guild.
local function Shared(make)
    local name = IsInGuild() and GetGuildInfo and Text((GetGuildInfo("player")))
    if not (name and M.db) then return nil end
    local key = name .. "-" .. (CF.Ruleset() or "?")
    if make then
        M.db.guild = M.db.guild or {}
        M.db.guild[key] = M.db.guild[key] or {}
    end
    return M.db.guild and M.db.guild[key]
end

function C.Guild()
    local list, who = {}, Roster()
    if not (guild and guild.active) then return list end
    for key, m in pairs(Shared() or {}) do
        local member = who and who[key]
        if not who or member then
            local c = { key = key, name = m.name, class = member and member.class, guild = true, lines = {} }
            if member then c.online = member.online end
            for line, l in pairs(m.lines) do c.lines[line] = { rank = l.rank, set = SetOf(l.ids) } end
            list[#list + 1] = c
        end
    end
    table.sort(list, function(a, b)
        if (a.online or false) ~= (b.online or false) then return a.online or false end
        return a.name < b.name
    end)
    return list
end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------
local byRecipeItem
local function RecipeOf(item)
    if not byRecipeItem then
        byRecipeItem = {}
        for _, line in ipairs(K.LINES) do
            for _, r in ipairs(K.List(line)) do
                for _, s in ipairs(r.sources or {}) do if s.item then byRecipeItem[s.item] = r end end
            end
        end
    end
    return byRecipeItem[item]
end

local function Names(list, most)
    if #list <= most then return table.concat(list, ", ") end
    return table.concat(list, ", ", 1, most) .. (" and %d more"):format(#list - most)
end

local function Lines(item)
    local out = {}
    local function Line(label, list, r, g, b) if #list > 0 then out[#out + 1] = { label .. ": " .. Names(list, 5), r, g, b } end end
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(item)
    local taught = class == RECIPE_CLASS and RecipeOf(item)
    local made = taught and { taught } or K.ByItem(item)
    if #made == 0 then return out end
    if alts.active and alts:Opt("tooltip") then
        local known, can, later = {}, {}, {}
        for _, c in ipairs(C.Mine()) do
            local best, recipe
            for _, r in ipairs(made) do
                local s = C.State(c, r)
                if s == "known" or not best then best, recipe = s, r end
            end
            local skill = best and ("%s %d"):format(K.LineName(recipe.line), c.lines[recipe.line].rank)
            local name = c.you and "you" or c.name
            if best == "known" then known[#known + 1] = name
            elseif taught and best == "can" then can[#can + 1] = ("%s (%s)"):format(name, skill)
            elseif taught and best == "maybe" then can[#can + 1] = ("%s (%s, recipes not read yet)"):format(name, skill)
            elseif taught and best == "later" then later[#later + 1] = ("%s (%s, needs %d)"):format(name, skill, recipe.learn) end
        end
        Line(taught and "Known by" or "Made by", known, 0.4, 0.8, 1)
        Line("Can learn", can, 0.4, 0.87, 0.4)
        Line("Later", later, 0.7, 0.7, 0.7)
    end
    if guild.active and guild:Opt("tooltip") then
        local names = {}
        for _, c in ipairs(C.Guild()) do
            for _, r in ipairs(made) do
                if C.State(c, r) == "known" then names[#names + 1] = c.name .. (c.online and " (online)" or "") break end
            end
        end
        Line("In your guild", names, 0.25, 1, 0.25)
    end
    return out
end

local hooked
local function HookTips()
    if hooked or not CF.Tips then return end
    hooked = true
    CF.Tips.On("Item", function(tt, data)
        local id = Num(data.id)
        if not id or not (alts.active or guild.active) then return end
        local t = tips[id]
        if not t or GetTime() - t.at > 30 then t = Lines(id); t.at = GetTime(); tips[id] = t end
        for _, l in ipairs(t) do tt:AddLine(l[1], l[2], l[3], l[4], true) end
    end)
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local MOST = 60
local gameList          -- what the game's own guild list said: { r = recipe, { name, full, online, class }, ... }

local function Find(text)
    local id = tonumber(text:match("|Hitem:(%d+)") or text:match("^(%d+)$"))
    if id then
        local r = RecipeOf(id)
        return r and { r } or K.ByItem(id)
    end
    local spell = tonumber(text:match("|H%a+:(%d+)"))
    if spell then return { K.Get(spell) } end
    local words, out = text:lower(), {}
    for _, line in ipairs(K.LINES) do
        for _, r in ipairs(K.List(line)) do
            if r.name:lower():find(words, 1, true) then
                out[#out + 1] = r
                if #out > MOST then return out, true end
            end
        end
    end
    return out
end
C.Find = Find

-- Any request goes into the chat box, for the player to change and send.
local function Ask(name, r)
    local link = r.item and Plain((select(2, C_Item.GetItemInfo(r.item)))) or r.name
    K.Whisper(name, (guild:Opt("text"):gsub("%%s", function() return link end)))
end

local function Where(c)
    if c.you then return W.C(W.GREEN, "you") end
    if not c.guild then return "yours" end
    if c.online == nil then return W.C(W.GREY, "guild") end
    return c.online and W.C(W.GREEN, "online") or W.C(W.GREY, "offline")
end

local STATE = { can = "could learn it", maybe = "could learn it", later = "needs more skill" }

-- Rows for a search; also what the search found.
local function Rows(text)
    local rows, everyone = {}, {}
    for _, c in ipairs(alts.active and C.Mine() or {}) do everyone[#everyone + 1] = c end
    for _, c in ipairs(C.Guild()) do everyone[#everyone + 1] = c end
    if text == "" then
        for _, c in ipairs(everyone) do
            for _, line in ipairs(K.LINES) do
                local l = c.lines[line]
                if l then
                    local n = 0
                    for _ in pairs(l.set or {}) do n = n + 1 end
                    rows[#rows + 1] = { cols = { Class(c.name, c.class), ("%s %d"):format(K.LineName(line), l.rank), l.set and n .. " recipes" or W.C(W.GREY, "not read yet"), Where(c) },
                        tip = not l.set and function(tt) tt:SetText("Open that window once on this character.") end or nil }
                end
            end
        end
        return rows, {}
    end
    local found, more = Find(text)
    for _, r in ipairs(found) do
        local before = #rows
        for pass = 1, 2 do
            for _, c in ipairs(everyone) do
                local s = C.State(c, r)
                if s and (s == "known") == (pass == 1) and (pass == 1 or not c.guild and #found <= 5) then
                    rows[#rows + 1] = { cols = { r.name, K.LineName(r.line), Class(c.name, c.class) .. (pass == 2 and W.C(W.GREY, "  " .. STATE[s]) or ""), Where(c) },
                        itemID = r.item, onClick = c.guild and function() Ask(c.name, r) end or nil }
                end
            end
        end
        if gameList and gameList.r == r then
            for _, g in ipairs(gameList) do
                rows[#rows + 1] = { cols = { r.name, K.LineName(r.line), Class(g.name, g.class), g.online and W.C(W.GREEN, "online") or W.C(W.GREY, "offline") },
                    itemID = r.item, onClick = function() Ask(g.full, r) end }
            end
        end
        if #rows == before and #found <= 5 then
            rows[#rows + 1] = { cols = { r.name, K.LineName(r.line), W.C(W.GREY, "nobody we know of"), "" }, itemID = r.item }
        end
    end
    return rows, found, more
end
C.Rows = Rows

local function GameLists()
    local U = C_TradeSkillUI
    return IsInGuild() and U and U.IsGuildTradeSkillsEnabled and Plain(U.IsGuildTradeSkillsEnabled()) == true
        and C_GuildInfo and C_GuildInfo.QueryGuildMembersForRecipe ~= nil
end

local COLUMNS = { { 180, "LEFT", flex = true }, { 120, "LEFT" }, { 170, "LEFT" }, { 60, "LEFT" } }
local function Window()
    if win then return win end
    win = K.NewWindow("ConvrgeForeverCrafters", "Who can make it", 600, 440)
    win.box = W.EditBox(win, 320, "Item or recipe, or Shift-click a link", function() win:Refresh() end)
    win.box:SetPoint("TOPLEFT", 14, -38)
    win.game = W.Button(win, "Game's guild list", 130, 22, function()
        local r = win.only
        if r and GameLists() then
            gameList = { r = r }
            C_GuildInfo.QueryGuildMembersForRecipe(r.line, r.id)     -- answered by GUILD_RECIPE_KNOWN_BY_MEMBERS
        end
    end)
    win.game:SetPoint("LEFT", win.box, "RIGHT", 8, 0)
    W.Tooltip(win.game, "Asks the game who in your guild knows this recipe. They don't need ConvrgeForever for it.")
    local head = W.ListHeader(win, COLUMNS, { "Recipe", "Profession", "Who", "" })
    head:SetPoint("TOPLEFT", 14, -70)
    head:SetPoint("TOPRIGHT", -14, -70)
    win.head = head
    win.list = W.List(win, COLUMNS, 20, 15)
    win.list:SetPoint("TOPLEFT", 14, -90)
    win.list:SetPoint("BOTTOMRIGHT", -14, 34)
    win.note = W.Text(win, 11, 0.6, 0.6, 0.6)
    W.Span(win.note, win, 14, 12, "BOTTOM", 14)
    function win:Refresh()
        local text = strtrim(self.box:GetText() or "")
        local rows, found, more = Rows(text)
        self.only = #found == 1 and found[1] or nil
        self.game:SetShown(self.only and guild.active and GameLists() or false)
        self.list:SetData(rows, text == "" and "Nobody yet. Open your profession windows once on each character." or "No recipe by that name.")
        self.note:SetText(more and "More than fit here: type a little more." or guild.active and "Click a guild member to write to them. Nothing is sent by itself."
            or "Guild members show up here with Guild crafters on.")
    end
    win.box:HookScript("OnReceiveDrag", function(self)
        local kind, _, link = GetCursorInfo()
        if kind == "item" and Text(link) then ClearCursor(); self:SetText(link:match("%[(.-)%]") or link) end
    end)
    if type(HandleModifiedItemClick) == "function" then
        hooksecurefunc("HandleModifiedItemClick", function(link)
            link = Text(link)
            if not (link and win:IsShown() and win.box:HasFocus() and IsShiftKeyDown()) then return end
            win.box:SetText(link:match("|Hitem:(%d+)") or link:match("%[(.-)%]") or "")
        end)
    end
    return win
end

local function Refresh()
    if win and win:IsShown() then win:Refresh() end
end

function C.Open(text)
    if not (alts.active or guild.active) then
        CF.Print("switch on Your characters' recipes or Guild crafters first.", M.title)
        return CF.Open("crafts", PAGE)
    end
    local w = Window()
    w.box:SetText(text or "")
    w:Refresh()
    w:Show()
    W.ApplySkin(w)
end
K.Command("crafters", function(rest) C.Open(rest) end, "/cf crafters <item or recipe> (who can make it)")

local function OpenButton(f) return { label = "Look somebody up", kind = "button", click = function() C.Open() end, when = function() return f().active end } end

alts = CF:NewFeature("crafts", {
    key = "altRecipes", label = "Your characters' recipes", page = PAGE,
    tip = "Remembers which recipes each of your characters knows, from their profession windows. Tooltips then say who can make an item and "
        .. "who could still learn a recipe, and /cf crafters looks it up.",
    options = {
        OpenButton(function() return alts end),
        { key = "tooltip", label = "On tooltips", default = true },
        { key = "all", label = "Also characters on other rulesets and of the other faction", default = false },
        { kind = "note", label = "Open each profession window once per character. After that it keeps up by itself." },
        { label = "Forget them all", kind = "button", width = 120, click = function()
            W.Confirm("Forget the recipes of all your characters? Each is read again when its profession windows are opened.", "Forget", function()
                M.db.crafters = nil
                Save()
                Refresh()
            end)
        end },
    },
    Enable = function(f)
        HookTips()
        f:After(3, function() Save(); Refresh() end)
    end,
    Changed = function() Forget(); Refresh() end,
    Disable = function() Forget(); Refresh() end,
})

---------------------------------------------------------------------------
-- Sharing with the guild
---------------------------------------------------------------------------
-- crafters   "1;<line>:<rank>:<hash>;..." what I have, with "1?" asking the others for theirs
-- craftask   "1;<name>;<line>,<line>"     may I have these lists of yours
-- craftlist  "1;<line>;<rank>;<hash>;<ids>"
-- Lists go to the whole guild, so one question is enough for everyone, and only when they changed.
local HAVE, ASK, LIST = "crafters", "craftask", "craftlist"
local SAY_EVERY, LIST_EVERY, ASK_EVERY = 60, 120, 90
local MAX_MEMBERS, MAX_AGE, PER_MINUTE = 400, 60 * 86400, 40
local LINES = {}
for _, line in ipairs(K.LINES or {}) do LINES[line] = true end

local heard, wanted, asked, sentList, owed = {}, {}, {}, {}, {}
local saidAt, said, talking

local function CanTalk() return guild.active and IsInGuild() and Shared(true) ~= nil end

local function MyLines()
    local out = {}
    for line, l in pairs(Now() or {}) do
        if l.ids and l.ids ~= "" and (guild:Opt("minor") or line ~= 185 and line ~= 129) then
            out[line] = { rank = l.rank, ids = l.ids, hash = Hash(l.ids) }
        end
    end
    return out
end

local function Say(asking)
    if not CanTalk() then return end
    local parts, mine = {}, MyLines()
    for _, line in ipairs(K.LINES) do
        local l = mine[line]
        if l then parts[#parts + 1] = ("%d:%d:%s"):format(line, l.rank, l.hash) end
    end
    local text = table.concat(parts, ";")
    if text == "" and not asking then return end
    saidAt, said = GetTime(), text
    CF.Comms.Send(HAVE, (asking and "1?;" or "1;") .. text, "GUILD")
end

-- Everyone answers a newcomer, so each waits a random while, and not more than once a minute.
local function SaySoon(low, high)
    if guild.saying then return end
    guild.saying = true
    local wait = math.max(low + math.random() * (high - low), saidAt and saidAt + SAY_EVERY - GetTime() or 0)
    guild:After(wait, function() guild.saying = nil; Say() end)
end

-- One message at a time: first what others asked us for, then what we'd like to know.
local function Talk()
    if talking then return end
    talking = true
    guild:After(3 + math.random() * 6, function()
        talking = nil
        if not CanTalk() then return end
        local now = GetTime()
        for line in pairs(owed) do
            owed[line] = nil
            local l = MyLines()[line]
            if l and not (sentList[line] and now - sentList[line] < LIST_EVERY) then
                sentList[line] = now
                CF.Comms.Send(LIST, ("1;%d;%d;%s;%s"):format(line, l.rank, l.hash, l.ids), "GUILD")
                break
            end
        end
        for key, w in pairs(wanted) do
            local lines = {}
            for line in pairs(w.lines) do
                if not asked[key .. line] or now - asked[key .. line] > ASK_EVERY then lines[#lines + 1] = line; asked[key .. line] = now end
            end
            w.tries = w.tries + 1
            if w.tries > 3 then wanted[key] = nil end
            if #lines > 0 then
                table.sort(lines)
                CF.Comms.Send(ASK, ("1;%s;%s"):format(w.name, table.concat(lines, ",")), "GUILD")
                break
            end
        end
        if next(owed) then Talk() elseif next(wanted) then guild:After(30, Talk) end
    end)
end

-- The sender's key when the message may be used: from the guild, a member, and not a flood of them.
local function From(sender, channel)
    if not CanTalk() or channel ~= "GUILD" or #sender > 60 then return nil end
    local key, me = NameKey(sender), CF.PlayerName()
    if me and key == NameKey(me) then return nil end
    local who = Roster()
    if who and not who[key] then return nil end
    local h, now = heard[key], GetTime()
    if not h or now - h.at > 60 then h = { at = now, n = 0 }; heard[key] = h end
    h.n = h.n + 1
    if h.n > PER_MINUTE then return nil end
    return key, who and who[key].name or (Ambiguate and Ambiguate(sender, "none") or sender)
end

local function Rank(text)
    local n = tonumber(text)
    return n and n >= 0 and n <= 999 and n == math.floor(n) and n or nil
end

local function Member(key, name)
    local all = Shared(true)
    if not all[key] then
        local n, oldest = 0, nil
        for k, m in pairs(all) do
            n = n + 1
            if not oldest or m.seen < all[oldest].seen then oldest = k end
        end
        if n >= MAX_MEMBERS then all[oldest] = nil end
        all[key] = { lines = {} }
    end
    all[key].name, all[key].seen = name, time()
    return all[key]
end

local function OnHave(text, sender, channel)
    local key, name = From(sender, channel)
    local asking, rest = text:match("^1(%??);([%w:;]*)$")
    if not (key and rest) or #rest > 400 then return end
    if asking == "?" then SaySoon(2, 25) end
    local now, m = {}, nil
    for part in rest:gmatch("[^;]+") do
        local line, rank, hash = part:match("^(%d+):(%d+):(%w+)$")
        line, rank = tonumber(line), Rank(rank)
        if not (line and LINES[line] and rank and #hash <= 8) then return end
        now[line] = { rank, hash }
    end
    if not next(now) and not Shared()[key] then return end
    m = Member(key, name)
    wanted[key] = nil
    for line in pairs(m.lines) do if not now[line] then m.lines[line] = nil end end
    for line, l in pairs(now) do
        local old = m.lines[line]
        if old and old.hash == l[2] then
            old.rank = l[1]
        else
            wanted[key] = wanted[key] or { name = name, lines = {}, tries = 0 }
            wanted[key].lines[line] = true
        end
    end
    if wanted[key] then Talk() end
    Forget()
    Refresh()
end

local function OnAsk(text, sender, channel)
    if not From(sender, channel) then return end
    local name, lines = text:match("^1;([^;]+);([%d,]+)$")
    if not name or #name > 60 or #lines > 80 then return end
    local key, me = NameKey(name), CF.PlayerName()
    local mine = me and key == NameKey(me)
    for line in lines:gmatch("%d+") do
        line = tonumber(line)
        if LINES[line] then
            asked[key .. line] = GetTime()      -- so nobody else has to
            if mine then owed[line] = true end
        end
    end
    if mine and next(owed) then Talk() end
end

local function OnList(text, sender, channel)
    local key, name = From(sender, channel)
    if not key or #text > 6000 then return end
    local line, rank, hash, ids = text:match("^1;(%d+);(%d+);(%w+);([%w%+ ]+)$")
    line, rank = tonumber(line), Rank(rank)
    if not (line and LINES[line] and rank) or Hash(ids) ~= hash then return end
    local set = C.Unpack(ids)
    if not set then return end
    -- Only recipes of that profession that we know of too.
    local good = {}
    for id in pairs(set) do
        local r = K.Get(id)
        if r and r.line == line then good[#good + 1] = id end
    end
    Member(key, name).lines[line] = { rank = rank, hash = hash, ids = C.Pack(good) }
    if wanted[key] then
        wanted[key].lines[line] = nil
        if not next(wanted[key].lines) then wanted[key] = nil end
    end
    Forget()
    Refresh()
end

-- People who left the guild, and those not heard from in two months.
local function Tidy()
    local all, who = Shared(), Roster()
    for key, m in pairs(all or {}) do
        if type(m) ~= "table" or type(m.lines) ~= "table" or time() - (m.seen or 0) > MAX_AGE or (who and not who[key]) then all[key] = nil end
    end
end

local listening
guild = CF:NewFeature("crafts", {
    key = "guildCrafters", label = "Guild crafters", page = PAGE,
    tip = "Shares your recipes with guild members who have this on too, and shows theirs. While it's off nothing is sent, and what "
        .. "others send isn't kept.",
    options = {
        OpenButton(function() return guild end),
        { key = "tooltip", label = "On tooltips", default = true },
        { key = "minor", label = "Share cooking and first aid too", default = true },
        { key = "text", label = "What to ask", kind = "text", width = 300, default = "Hi! Could you make %s for me?",
          tip = "%s becomes the item. It's put in your chat box: sending it is up to you." },
        { label = "Forget what I got", kind = "button", width = 130, click = function()
            M.db.guild = nil
            Forget()
            Refresh()
            if guild.active then Say(true) end
        end },
    },
    events = {
        GUILD_ROSTER_UPDATE = function() if win and win:IsShown() then roster = nil; Refresh() end end,
        GUILD_RECIPE_KNOWN_BY_MEMBERS = function()
            if not (gameList and GetGuildRecipeInfoPostQuery and GetGuildRecipeMember) then return end
            local _, id, n = GetGuildRecipeInfoPostQuery()
            if Num(id) ~= gameList.r.id then return end
            wipe(gameList)
            gameList.r = K.Get(Num(id))
            for i = 1, math.min(Num(n) or 0, 200) do
                local name, full, class, online = GetGuildRecipeMember(i)
                name, full = Text(name), Text(full)
                if name then gameList[#gameList + 1] = { name = name, full = full or name, class = Text(class), online = Plain(online) and true or false } end
            end
            Refresh()
        end,
    },
    Enable = function(f)
        HookTips()
        for _, t in ipairs({ heard, wanted, asked, sentList, owed }) do wipe(t) end
        saidAt, said, talking, f.saying = nil, nil, nil, nil
        if not listening then
            listening = true
            CF.Comms.On(HAVE, function(...) if guild.active then OnHave(...) end end)
            CF.Comms.On(ASK, function(...) if guild.active then OnAsk(...) end end)
            CF.Comms.On(LIST, function(...) if guild.active then OnList(...) end end)
        end
        Roster()        -- asks for it when it isn't there
        f:After(12 + math.random() * 15, function() Tidy(); Say(true) end)
    end,
    Changed = function(f, key)
        Forget()
        if key == "minor" then SaySoon(3, 6) end
    end,
    Disable = function() Forget(); Refresh() end,
})

-- New recipes and skill points. Bags count as a change too, so not on every one.
local due = false
local function Changed()
    due = false
    if alts.active then Save(); Refresh() end
    if guild.active and saidAt and IsInGuild() then
        local parts, mine = {}, MyLines()
        for _, line in ipairs(K.LINES) do if mine[line] then parts[#parts + 1] = ("%d:%d:%s"):format(line, mine[line].rank, mine[line].hash) end end
        if #parts > 0 and table.concat(parts, ";") ~= said then SaySoon(20, 40) end
    end
end
if K.OnChange then
    K.OnChange(function()
        if due or not (alts.active or guild.active) then return end
        due = true
        C_Timer.After(3, function() CF.Try("crafts", Changed) end)
    end)
end

---------------------------------------------------------------------------
-- Somebody asks for a craft
---------------------------------------------------------------------------
local recent, card, shown = {}, nil, nil
local previewing = false
local ASKING = { "can you", "could you", "can u", "are you able", "make", "craft", "enchant", "%?" }
local TARGET_SLOTS = 6

-- The recipe a message is about, how many, and whether this character knows it.
local function Request(text)
    local best, known
    local function Try(r)
        if not r or not K.Rank(r.line) then return end
        local k = K.Known(r.id) == true
        if not best or (k and not known) then best, known = r, k end
    end
    for kind, id in text:gmatch("|H(%a+):(%d+)") do
        id = tonumber(id)
        if kind == "item" then
            for _, r in ipairs(K.ByItem(id)) do Try(r) end
        elseif kind == "enchant" or kind == "spell" then
            Try(K.Get(id))
        end
    end
    local words = text:gsub("|H.-|h.-|h", " "):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower()
    if not best then
        local asks
        for _, p in ipairs(ASKING) do asks = asks or words:find(p) ~= nil end
        if not asks then return nil end
        for _, line in ipairs(K.Mine()) do
            for _, r in ipairs(K.List(line)) do
                local name = r.name:lower()
                if #name >= 5 and (not best or #name > #best.name) and words:find(name, 1, true) and K.Known(r.id) == true then best, known = r, true end
            end
        end
    end
    local n = tonumber(words:match("(%d+)%s?x%f[%A]") or words:match("%f[%a]x%s?(%d+)"))
    return best, known, n and math.max(1, math.min(n, 20)) or 1
end
C.Request = Request

local function InTrade(item)
    if not (shown and shown.trading and GetTradeTargetItemInfo) then return 0 end
    local n = 0
    for i = 1, TARGET_SLOTS do
        local _, _, count, _, _, _, id = GetTradeTargetItemInfo(i)
        if Num(id) == item then n = n + (Num(count) or 1) end
    end
    return n
end

local function Money(copper) return CF.Loot.Money(math.floor(copper + 0.5)) end

-- What to ask for it, in words; nil with tips switched off.
local function Tip(r, n)
    local how = orders:Opt("tip")
    if how == "NONE" then return nil end
    if how == "FIXED" then return "Tip: " .. Money(orders:Opt("silver") * 100) end
    local cost, unknown = K.Cost(r, n)
    if cost == 0 then return "Tip: no price known for the materials" end
    local text = ("Tip: %s%s (%d%% of %s)"):format(#unknown > 0 and "at least " or "", Money(cost * orders:Opt("percent") / 100), orders:Opt("percent"), Money(cost))
    return #unknown > 0 and text .. (", no price for %d of them"):format(#unknown) or text
end
C.Tip = Tip

local function Reagents(o)
    local parts = {}
    for _, g in ipairs(o.r.reagents) do parts[#parts + 1] = ("%dx %s"):format(g[2] * o.n, Plain(C_Item.GetItemNameByID(g[1])) or "item " .. g[1]) end
    return ("For %s%s: %s"):format(o.n > 1 and o.n .. "x " or "", o.r.name, table.concat(parts, ", "))
end

local ROWS = 8
local function DrawCard()
    if not card then return end
    local o = shown
    if not o then card:SetShown(previewing) return end
    card.title:SetText(("%s: %s%s"):format(o.who, o.n > 1 and o.n .. "x " or "", o.r.name))
    card.state:SetText(o.known and W.C(W.GREEN, "You can make it.") or W.C(W.RED, "You don't know this one."))
    local y = 48
    for i = 1, ROWS do
        local g, fs = o.r.reagents[i], card.rows[i]
        fs:SetShown(g ~= nil)
        if g then
            local need, mine, trade = g[2] * o.n, (K.Have(g[1])), InTrade(g[1])
            local color = trade >= need and W.GREEN or trade + mine >= need and "e6e6e6" or W.RED
            fs:SetText(W.C(color, ("%dx %s"):format(need, W.ItemName(g[1]))) .. W.C(W.GREY, ("   you have %d%s"):format(mine, o.trading and ", in the trade " .. trade or "")))
            y = y + 16
        end
    end
    local tip = Tip(o.r, o.n)
    card.tip:SetShown(tip ~= nil)
    if tip then
        card.tip:ClearAllPoints()
        card.tip:SetPoint("TOPLEFT", 10, -(y + 4))
        card.tip:SetPoint("TOPRIGHT", -10, -(y + 4))
        card.tip:SetText(tip)
        y = y + 20
    end
    card:SetHeight(y + 38)
    D.Paint(card, D.Look())
    card:Show()
end

local function MakeCard()
    if card then return end
    card = CreateFrame("Frame", "ConvrgeForeverCraftOrder", UIParent, "BackdropTemplate")
    card:SetSize(330, 120)
    card:SetFrameStrata("HIGH")
    card:EnableMouse(true)
    card:Hide()
    card.title, card.state, card.tip, card.rows = W.Text(card, 13, 1, 1, 1), W.Text(card, 11), W.Text(card, 11, 1, 0.8, 0.2), {}
    card.title:SetPoint("TOPLEFT", 10, -10)
    card.title:SetPoint("TOPRIGHT", -34, -10)
    card.state:SetPoint("TOPLEFT", 10, -28)
    card.state:SetPoint("TOPRIGHT", -10, -28)
    for i = 1, ROWS do
        local fs = W.Text(card, 11)
        fs:SetPoint("TOPLEFT", 10, -(46 + (i - 1) * 16))
        fs:SetPoint("TOPRIGHT", -10, -(46 + (i - 1) * 16))
        card.rows[i] = fs
    end
    card.close = W.Button(card, "x", 22, 20, function() shown = nil; DrawCard() end)
    card.close:SetPoint("TOPRIGHT", -6, -6)
    card.chat = W.Button(card, "Materials to chat", 130, 22, function() if shown then K.Whisper(shown.to, Reagents(shown)) end end)
    card.chat:SetPoint("BOTTOMLEFT", 10, 8)
    W.Tooltip(card.chat, "Puts the list into a whisper. You send it yourself.")
    card.recipe = W.Button(card, "Open recipe", 110, 22, function()
        if shown and C_TradeSkillUI and C_TradeSkillUI.OpenRecipe then C_TradeSkillUI.OpenRecipe(shown.r.id) end
    end)
    card.recipe:SetPoint("LEFT", card.chat, "RIGHT", 8, 0)
    CF.Layout.Register("crafts.order", { frame = card, label = "Craft requests", default = { "RIGHT", "RIGHT", -260, 60 }, place = true, edge = "TOP",
        active = function() return orders.active end,
        preview = function(on)
            previewing = on
            if on and not shown then
                card.title:SetText("Craft Requests")
                card.state:SetText("")
                for _, fs in ipairs(card.rows) do fs:Hide() end
                card.tip:Hide()
                D.Paint(card, D.Look())
                card:Show()
            else
                DrawCard()
            end
        end })
    W.ApplySkin(card)
end

local function Show(o)
    MakeCard()
    shown = o
    DrawCard()
end

local function OnWhisper(_, text, sender)
    text, sender = Text(text), Text(sender)      -- hidden during encounters
    if not (text and sender) then return end
    local r, known, n = Request(text)
    if not r or not (known or orders:Opt("unknown")) then return end
    local o = { to = sender, who = Ambiguate and Ambiguate(sender, "short") or sender, r = r, known = known, n = n, at = GetTime() }
    recent[NameKey(sender)] = o
    if not InCombatLockdown() then Show(o) end
end

local function TradeChanged() if shown and shown.trading then DrawCard() end end

orders = CF:NewFeature("crafts", {
    key = "craftOrders", label = "Craft requests", page = PAGE,
    tip = "When somebody whispers you an item or asks for one you can make, a small card shows the materials, what the trade window "
        .. "already holds and a suggested tip. It comes back when you open a trade with them.",
    options = {
        { key = "unknown", label = "Also for what I can't make", default = false, tip = "Only for links, and only for your own professions." },
        { key = "tip", label = "Suggested tip", kind = "choice", default = "PERCENT", choices = { { "NONE", "None" }, { "PERCENT", "Share of the materials" }, { "FIXED", "Set amount" } } },
        { key = "percent", label = "Percent", kind = "stepper", min = 1, max = 100, step = 1, big = 5, default = 10, when = function(f) return f:Opt("tip") == "PERCENT" end },
        { key = "silver", label = "Amount (silver)", kind = "stepper", min = 5, max = 10000, step = 5, big = 100, default = 50, when = function(f) return f:Opt("tip") == "FIXED" end },
        { kind = "note", label = "Links work in any language, questions in English. Not in combat or during boss fights." },
    },
    events = {
        CHAT_MSG_WHISPER = OnWhisper,
        TRADE_SHOW = function()
            local who = K.FullName("NPC")
            local o = who and recent[NameKey(who)]
            if o and GetTime() - o.at < 3600 then o.trading = true; Show(o) end
        end,
        TRADE_UPDATE = TradeChanged, TRADE_TARGET_ITEM_CHANGED = TradeChanged, BAG_UPDATE_DELAYED = function() if shown then DrawCard() end end,
        TRADE_CLOSED = function() if shown then shown.trading = nil; DrawCard() end end,
        PLAYER_REGEN_DISABLED = function() if card and shown then card:Hide() end end,
        PLAYER_REGEN_ENABLED = function() if shown then DrawCard() end end,
        GET_ITEM_INFO_RECEIVED = function(f)
            if not shown or f.soon then return end
            f.soon = true
            f:After(0.5, function() f.soon = nil; DrawCard() end)
        end,
    },
    Enable = function(f) f.soon = nil end,
    Changed = function() DrawCard() end,
    Disable = function() shown = nil; wipe(recent); DrawCard() end,
})
