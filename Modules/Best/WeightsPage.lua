-- The "Stat weights" page: the feature that lets your own numbers count, the editor under the cards, and
-- weights as text: ours, and the public "( Pawn: v1: ... )" format many sites give.
--
--   X.ExportWeights(spec, pawn)   text
--   X.ImportWeights(text, spec)   how many were taken, and the spec they went to; or nil and why

local _, CF = ...
local M, X = CF.modules.best, CF.Best
local W = CF.W


local TAG, MOST = "CFW1", 10000

---------------------------------------------------------------------------
-- As text
---------------------------------------------------------------------------
-- The names of that format, in lower case; the first of each stat is the one written.
local PAWN = {
    { "Strength", "STR" }, { "Agility", "AGI" }, { "Stamina", "STA" }, { "Intellect", "INT" }, { "Spirit", "SPI" }, { "Ap", "AP" }, { "Rap", "RAP" },
    { "FeralAp", "FAP" }, { "SpellDamage", "DMG" }, { "Healing", "HEAL" }, { "SpellPower", "DMG", "HEAL" }, { "FireSpellDamage", "FIRE" },
    { "FrostSpellDamage", "FROST" }, { "ArcaneSpellDamage", "ARCANE" }, { "ShadowSpellDamage", "SHADOW" }, { "NatureSpellDamage", "NATURE" },
    { "HolySpellDamage", "HOLY" }, { "Hit", "HIT" }, { "Crit", "CRIT" }, { "Haste", "HASTE" }, { "Expertise", "EXP" }, { "Mp5", "MP5" }, { "Hp5", "HP5" },
    { "SpellPenetration", "PIERCE" }, { "ArmorPenetration", "ARP" }, { "Defense", "DEF" }, { "Dodge", "DODGE" }, { "Parry", "PARRY" }, { "Block", "BLOCK" },
    { "BlockValue", "BLOCKVALUE" }, { "Armor", "armor" }, { "Health", "HEALTH" }, { "Mana", "MANA" }, { "MainHandDps", "dps" }, { "OffHandDps", "odps" },
    { "RangedDps", "rdps" }, { "Dps", "dps" }, { "MeleeDps", "dps" }, { "AllResist", "RALL" }, { "FireResist", "RFIRE" }, { "FrostResist", "RFROST" },
    { "ArcaneResist", "RARCANE" }, { "ShadowResist", "RSHADOW" }, { "NatureResist", "RNATURE" }, { "SpellHit", "HIT" }, { "SpellCrit", "CRIT" }, { "SpellHaste", "HASTE" },
}
local fromPawn, toPawn = {}, {}
for _, p in ipairs(PAWN) do
    fromPawn[p[1]:lower()] = p
    if not p[3] and not toPawn[p[2]] then toPawn[p[2]] = p[1] end
end

local function Fine(v) return type(v) == "number" and v == v and v >= 0 and v <= MOST end

function X.ExportWeights(spec, pawn)
    local w, s = X.Weights(spec), X.SpecInfo(spec)
    if not pawn then return CF.Profiles.Pack(TAG, { spec = spec, w = CF.DeepCopy(w) }) end
    local out = { "Class=" .. s.class:sub(1, 1) .. s.class:sub(2):lower() }
    for _, stat in ipairs(X.STAT_ORDER) do
        if w[stat] and toPawn[stat] then out[#out + 1] = ("%s=%s"):format(toPawn[stat], tostring(w[stat])) end
    end
    return ('( Pawn: v1: "%s": %s )'):format("ConvrgeForever " .. s.name, table.concat(out, ", "))
end

function X.ImportWeights(text, spec)
    text = strtrim(text or "")
    if #text > 20000 then return nil, "That's too long to be stat weights." end
    local take, n = {}, 0
    local list = text:match('^%(%s*[Pp]awn:%s*v1:%s*"[^"]*":%s*(.-)%s*%)$')
    if list then
        for name, v in list:gmatch("(%w+)%s*=%s*([^,%s]+)") do
            if name:lower() == "class" then
                if v:upper() ~= X.SpecInfo(spec).class then return nil, "Those are for another class." end
            else
                local p = fromPawn[name:lower()] or fromPawn[(name:lower():gsub("rating$", ""))]
                v = tonumber(v)
                if p and Fine(v) then
                    for i = 2, #p do if not take[p[i]] then take[p[i]] = v; n = n + 1 end end
                end
            end
        end
    else
        local t, why = CF.Profiles.Unpack(TAG, text)
        if not t then return nil, why == "broken" and "The text is damaged or cut off. Copy all of it and try again." or "Those aren't stat weights." end
        local s = type(t.spec) == "string" and X.SpecInfo(t.spec)
        if not s or type(t.w) ~= "table" then return nil, "Those aren't stat weights." end
        if s.class ~= X.SpecInfo(spec).class then return nil, "Those are for another class." end
        spec = t.spec
        for stat, v in pairs(t.w) do if X.STAT_NAMES[stat] and Fine(v) then take[stat] = v; n = n + 1 end end
    end
    if n == 0 then return nil, "There's no stat in there we know." end
    -- What the text doesn't name counts for nothing, or it would be mixed with ours
    for stat in pairs(X.Defaults(spec)) do if take[stat] == nil then take[stat] = 0 end end
    M.db.own = M.db.own or {}
    M.db.own[spec] = take
    X.Changed()
    return n, spec
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local weights = CF:NewFeature("best", {
    key = "weights", label = "My own stat weights", page = "weights",
    tip = "Lets the numbers you change below count, everywhere gear is compared. Off, it's ours for your talents. Ours are estimates worked out from the game's rules.",
    options = {
        { key = "stage", label = "At level 60, weigh for", kind = "choice", default = "raids",
            choices = { { "raids", "Raids" }, { "dungeons", "Dungeons" }, { "pvp", "Battlegrounds" } },
            tip = "How much hit you need, and how much staying alive counts." },
    },
    Enable = function() X.Changed() end, Disable = function() X.Changed() end, Changed = function() X.Changed() end,
})
X.UseWeights(weights)

---------------------------------------------------------------------------
-- The editor, under the cards
---------------------------------------------------------------------------
local ROW, COL = 24, 260
local showing, all          -- the spec in the editor (nil: yours), every stat or only those that count
local page

local function Shown() return showing or X.Spec() end
local function TurnOn() if not weights.active then weights:Set(true) end end
local function Text(v) return v and (("%.2f"):format(v):gsub("%.?0+$", "")) or "0" end

local function Row(ed, i)
    local r = CreateFrame("Frame", nil, ed)
    r:SetSize(COL, ROW)
    r.name = W.Text(r, 12)
    r.name:SetPoint("LEFT")
    r.name:SetWidth(150)
    r.name:SetJustifyH("LEFT")
    r.box = W.EditBox(r, 56, "", function(text)
        local v = tonumber(((text or ""):gsub(",", ".")))
        if not r.stat or not r.box:HasFocus() or not Fine(v) then return end
        if v ~= X.Weights(Shown())[r.stat] then TurnOn(); X.SetWeight(Shown(), r.stat, v); r.Mark() end
    end)
    r.box:SetPoint("LEFT", 154, 0)
    r.back = W.Button(r, "x", 20, 18, function() X.SetWeight(Shown(), r.stat, nil); page.Fill() end)
    r.back:SetPoint("LEFT", 216, 0)
    W.Tooltip(r.back, "Back to ours")
    function r.Mark() r.back:SetShown(weights.active and X.IsOwn(Shown(), r.stat) or false) end
    ed.rows[i] = r
    return r
end

local function Editor(body)
    local ed = CreateFrame("Frame", nil, body)
    ed.rows = {}
    ed.head = W.Header(ed, "Your weights")
    ed.head:SetPoint("TOPLEFT")
    local choices = { { "", "By my talents" } }
    for _, s in ipairs(X.Specs()) do choices[#choices + 1] = { s.key, s.name } end
    ed.pick = W.Pick(ed, "I play", choices, function() return M.char and M.char.spec or "" end,
        function(v) showing = nil; X.SetSpec(v ~= "" and v or nil); page.Fill() end)
    ed.pick:SetPoint("TOPLEFT", 0, -24)
    local others = {}
    for _, s in ipairs(X.Specs()) do others[#others + 1] = { s.key, s.name } end
    ed.show = W.Pick(ed, "Show", others, Shown, function(v) showing = v; page.Fill() end)
    ed.show:SetPoint("TOPLEFT", 0, -50)
    ed.note = W.Text(ed, 11, 0.6, 0.6, 0.6)
    W.Span(ed.note, ed, 0, 78, nil, 6)
    ed.heal = W.Text(ed, 11, 0.8, 0.8, 0.8)

    local x = 0
    local function Button(label, w, tip, fn)
        local b = W.Button(ed, label, w, 22, fn)
        b.x = x
        x = x + w + 6
        W.Tooltip(b, tip)
        return b
    end
    ed.buttons = {
        Button("Back to ours", 96, "Forget your changes for this spec", function() X.ResetWeights(Shown()); page.Fill() end),
        Button("Import", 70, "Paste weights somebody shared, or a \"( Pawn: v1: ... )\" line", function()
            W.TextBox("Import stat weights", "Paste the text here. It replaces your weights for this spec.", "", function(text)
                local n, spec = X.ImportWeights(text, Shown())
                if not n then return spec end
                TurnOn()
                showing = spec
                CF.Print(("%d weights taken for %s."):format(n, X.SpecInfo(spec).name), "Stat weights")
                page.Fill()
            end)
        end),
        Button("Export", 70, "Your weights as text to share", function() W.TextBox("Stat weights", "Copy the text to share it.", X.ExportWeights(Shown())) end),
        Button("Export for Pawn", 116, "The same as a \"( Pawn: v1: ... )\" line", function() W.TextBox("Stat weights", "Copy the text to share it.", X.ExportWeights(Shown(), true)) end),
        Button("All stats", 80, "Show the stats that count for nothing too", function() all = not all; page.Fill() end),
    }

    function ed.Layout(width)
        ed:SetWidth(width)
        local y = 78 + math.max(12, ed.note:GetStringHeight()) + 8
        if ed.heal:IsShown() then
            W.Span(ed.heal, ed, 0, y, nil, 6)
            y = y + math.max(12, ed.heal:GetStringHeight()) + 8
        end
        for _, b in ipairs(ed.buttons) do b:ClearAllPoints(); b:SetPoint("TOPLEFT", b.x, -y) end
        y = y + 32
        local cols = math.max(1, math.floor(width / COL))
        local shown = 0
        for _, r in ipairs(ed.rows) do
            if r.stat then
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", (shown % cols) * COL, -(y + math.floor(shown / cols) * ROW))
                shown = shown + 1
            end
        end
        y = y + math.ceil(shown / cols) * ROW + 10
        ed:SetHeight(y)
        return y
    end

    function ed.Fill()
        local spec = Shown()
        local s, w = X.SpecInfo(spec), X.Weights(spec)
        local unit = s.role == "healer" and "healing" or s.role == "caster" and "spell damage" or s.role == "tank" and "stamina" or "attack power"
        local caps = X.Caps(spec)
        ed.note:SetText(("What one more point is worth, measured in %s. %s"):format(unit,
            caps.HIT and ("Hit counts in full up to %s%%, your talents included."):format(Text(caps.HIT[1])) or "") ..
            (X.IsOwn(spec) and not weights.active and " Your own changes don't count while \"My own stat weights\" is off." or ""))
        local heals = CF:Feature("best", "healer")
        ed.heal:SetShown(heals and heals.active or false)
        if ed.heal:IsShown() then ed.heal:SetText(X.HealWords()) end
        ed.pick.Refresh()
        ed.show.Refresh()
        local n = 0
        for _, stat in ipairs(X.STAT_ORDER) do
            if all or w[stat] and w[stat] ~= 0 or weights.active and X.IsOwn(spec, stat) then
                n = n + 1
                local r = ed.rows[n] or Row(ed, n)
                r.stat = stat
                r.name:SetText(X.STAT_NAMES[stat])
                if not r.box:HasFocus() then r.box:SetText(Text(w[stat])) end
                r.Mark()
                r:Show()
            end
        end
        for i = n + 1, #ed.rows do ed.rows[i].stat = nil; ed.rows[i]:Hide() end
        W.ApplySkin()
    end
    return ed
end

-- The page is one of cards; the editor goes under them.
for _, p in ipairs(M.pages) do
    if p.key == "weights" then
        local build, refresh = p.build, p.refresh
        function p.build(f)
            build(f)
            page = f
            f.editor = Editor(f.scroll.body)
            local cards = f.Layout
            function f.Layout()
                cards()
                local body = f.scroll.body
                local width = body:GetWidth()
                if not width or width <= 0 then return end
                local y = 0
                for _, c in ipairs(f.cards) do y = y + c:GetHeight() + 8 end
                y = y + (f.note and f.note:GetStringHeight() + 12 or 0) + 10
                f.editor:ClearAllPoints()
                f.editor:SetPoint("TOPLEFT", 0, -y)
                f.scroll:SetContentHeight(y + f.editor.Layout(width))
            end
            function f.Fill() if f:IsVisible() then f.editor.Fill(); f.Layout() end end
        end
        function p.refresh(f)
            f.editor.Fill()
            refresh(f)
        end
    end
end
X.OnChange(function()
    if not (page and page:IsVisible()) then return end
    -- Not while you're typing: the box you're in would jump
    for _, r in ipairs(page.editor.rows) do if r.box:HasFocus() then return end end
    page.Fill()
end)

X.Command("weights", function() CF.Open("best", "weights") end, "/cf weights: what each stat is worth to you")
