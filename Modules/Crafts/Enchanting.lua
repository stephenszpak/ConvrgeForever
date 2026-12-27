-- Professions: enchanting. Disenchanting out of a list, enchanting in the trade window, and what
-- an item would give on its tooltip.
--
--   K.Disenchant (E):
--     E.Of(itemID, link)   { quality, level, skill, gives = { { itemID, chance, from, to }, ... } or nil }, or
--                          nil and why it can't be. gives is what WoW Classic gave: the client doesn't say.
--     E.Worth(of)          copper one gives on average, how many of its materials have no price; nil when none has
--     E.Fits(spellID, itemID)   does that enchant go on that item, going by the game's tables
--
-- Which qualities and item levels can be disenchanted comes from the game's own table, and so does the skill
-- it takes: none on this client.
--
-- The buttons that disenchant and enchant are secure. What they'd do is worked out in the click itself, before
-- the game acts on it, from what's then really in that slot; between clicks they do nothing. One click, one item.
--
-- Saved: db.disenchantIgnore[itemID] = true

local _, CF = ...
local K, L = CF.Crafts, CF.Loot
local M = CF.modules.crafts
local W, Plain = CF.W, CF.Plain
local DATA = CF.EnchantData
local E = {}
K.Disenchant = E

local PAGE = "enchanting"
local ENCHANTING, DISENCHANT = 333, 13262
local WEAPON, ARMOR = 2, 4
local QUALITY = { [2] = "Green", [3] = "Blue", [4] = "Purple" }

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function Say(msg) CF.Print(msg, M.title) end

---------------------------------------------------------------------------
-- What an item gives
---------------------------------------------------------------------------
local never
local function Never(id)
    if not never then
        never = {}
        local at = 0
        for d in DATA.NEVER:gmatch("%w+") do at = at + tonumber(d, 36); never[at] = true end
        DATA.NEVER = nil
    end
    return never[id] == true
end

local gives = {}
local function Gives(text)
    if not text then return nil end
    if not gives[text] then
        local list = {}
        for id, chance, from, to in text:gmatch("(%d+):([%d%.]+):(%d+):(%d+)") do
            list[#list + 1] = { tonumber(id), tonumber(chance), tonumber(from), tonumber(to) }
        end
        gives[text] = list
    end
    return gives[text]
end

function E.Of(id, link)
    local known, _, _, equip, _, class = C_Item.GetItemInfoInstant(id)
    if not known then return nil, "not known to the game yet" end
    if class ~= WEAPON and class ~= ARMOR then return nil, "not a weapon or armor" end
    local _, _, quality, level = C_Item.GetItemInfo(link or id)
    quality, level = Num(quality), Num(level)
    if not (quality and level) then return nil, "still loading" end
    if Never(id) then return nil, "can't be disenchanted" end
    for _, r in ipairs(DATA.GIVES[quality] or {}) do
        if level >= r[1] and level <= r[2] then
            local weapon = class == WEAPON or equip == "INVTYPE_SHIELD" or equip == "INVTYPE_HOLDABLE"
            return { quality = quality, level = level, skill = r[3], gives = Gives(weapon and r[5] or r[4] or nil) }
        end
    end
    return nil, "can't be disenchanted"
end

function E.Worth(of)
    local sum, unknown, any = 0, 0, false
    for _, g in ipairs(of.gives or {}) do
        local price = CF.Items.Price(g[1])
        if price then sum, any = sum + price * g[2] / 100 * (g[3] + g[4]) / 2, true else unknown = unknown + 1 end
    end
    if not any then return nil, unknown end
    return math.floor(sum + 0.5), unknown
end

local function Amount(g) return g[3] == g[4] and tostring(g[3]) or g[3] .. "-" .. g[4] end
local function GivesText(of)
    if not of.gives then return "not known" end
    local parts = {}
    for _, g in ipairs(of.gives) do
        parts[#parts + 1] = ("%s %s%s"):format(Amount(g), W.ItemName(g[1]), g[2] < 100 and (" (%d%%)"):format(g[2]) or "")
    end
    return table.concat(parts, ", ")
end

---------------------------------------------------------------------------
-- The disenchanting window
---------------------------------------------------------------------------
local feature, win
local list, left = {}, 0        -- what can go, in order; how many stay for being worth more
local picked                    -- the player's choice for the next one: { bag, slot, id }
local note

local function Ignored()
    M.db.disenchantIgnore = M.db.disenchantIgnore or {}
    return M.db.disenchantIgnore
end

local function Skill()
    local rank, _, bonus = K.Rank(ENCHANTING)
    return rank and rank + (bonus or 0) or nil
end

-- What the stack is worth unharmed: the better of a vendor and, if it can be sold there, the auction house.
local function Whole(s)
    local vendor = s.noValue and 0 or CF.Items.Vendor(s.id) or 0
    local market = not s.bound and CF.Items.Price(s.id) or 0
    return math.max(vendor, market)
end

-- Why this stack stays, or nil. The second value is what it would give.
local function Stays(f, s)
    local of, why = E.Of(s.id, s.link)
    if not of then return why end
    if not QUALITY[s.quality] or not f:Opt("q" .. s.quality) then return "you didn't tick its quality" end
    if of.skill > (Skill() or 0) then return "it takes Enchanting " .. of.skill end
    if f:Opt("bound") and not s.bound then return "not soulbound" end
    if Ignored()[s.id] then return "on your ignore list" end
    for _, kind in ipairs({ "bank", "mail" }) do
        if L.Marks.Get(kind, s.id) then return "marked for the " .. kind end
    end
    if L.Refundable(s.bag, s.slot) then return "a vendor would still take it back" end
    why = CF.Protect.Why(s.id, s.bag, s.slot)
    if why then return why end
    local worth, whole = E.Worth(of), Whole(s)
    if f:Opt("worth") and worth and whole > worth then return "worth more whole", of end
    return nil, of
end

local function Read(f)
    list, left = {}, 0
    if not (f.active and Skill()) then return end
    L.EachStack(function(_, bag, slot)
        local s = L.Stack(bag, slot)
        if not s then return end
        local why, of = Stays(f, s)
        if why then
            if of then left = left + 1 end
            return
        end
        s.of, s.worth, s.whole = of, E.Worth(of), Whole(s)
        list[#list + 1] = s
    end)
    table.sort(list, function(a, b)
        if a.quality ~= b.quality then return a.quality < b.quality end
        if a.of.level ~= b.of.level then return a.of.level < b.of.level end
        if a.bag ~= b.bag then return a.bag < b.bag end
        return a.slot < b.slot
    end)
end

local function IsPicked(s) return picked and s.bag == picked.bag and s.slot == picked.slot and s.id == picked.id end

local Fill
-- The first of the list, or the one that was clicked.
local function SetNext()
    local s = list[1]
    for _, x in ipairs(list) do if IsPicked(x) then s = x end end
    local old = win.next
    if not (old and s and old.bag == s.bag and old.slot == s.slot and old.id == s.id) then
        win.ready = GetTime() + 0.4         -- a click meant for the last one doesn't hit this one
    end
    win.next = s
    win.icon:SetTexture(s and s.icon or 134400)
    win.icon:SetDesaturated(not s)
    win.name:SetText(s and L.Name(s.id, s.link) or W.C(W.GREY, "Nothing to disenchant"))
    win.what:SetText(s and "In WoW Classic: " .. GivesText(s.of) or "")
    win.go:SetAlpha(s and 1 or 0.4)
end

function Fill(f)
    if not (win and win:IsShown()) or InCombatLockdown() then return end
    Read(f)
    SetNext()
    local rows = {}
    for i, s in ipairs(list) do
        rows[i] = { itemID = s.id, mark = s == win.next, cols = { L.Name(s.id, s.link), tostring(s.of.level),
            s.worth and L.Money(s.worth) or W.C(W.GREY, "?"), s.whole > 0 and L.Money(s.whole) or W.C(W.GREY, "-") },
            onClick = function() picked = { bag = s.bag, slot = s.slot, id = s.id }; Fill(f) end }
    end
    win.list:SetData(rows, not Skill() and "This character isn't an enchanter." or "Nothing in your bags fits the options.")
    win.note:SetText(note and W.C(W.YELLOW, note) or left > 0 and ("%d left out: worth more as they are."):format(left)
        or "Click a line to do that one next. Gear in your sets and on your keep list isn't here.")
end

-- Is the item shown still the one in that slot, and fine to go? Asked in the click itself.
local function Check(f)
    local s = win.next
    if not (f.active and win:IsShown() and s) then return nil end
    if GetTime() < (win.ready or 0) then return nil end
    if Plain((UnitCastingInfo("player"))) or CursorHasItem() or (SpellIsTargeting and SpellIsTargeting()) then return nil, "Finish what you're doing first." end
    local now = L.Still(s.bag, s.slot, s.id, s.n) and L.Stack(s.bag, s.slot)
    if not now or now.link ~= s.link or now.quality ~= s.quality then return nil, "Your bags changed. Look again before you click." end
    local why = Stays(f, now)
    if why then return nil, "That one stays: " .. why .. "." end
    return s
end

local function Shut() if win and win:IsShown() then win:Hide() end end

-- Nothing to click on any more. Not in combat, when it's done before the fight begins.
local function Disarm()
    if not win or InCombatLockdown() then return end
    win.go:SetAttribute("type1", nil)
    win.go:SetAttribute("target-bag", nil)
    win.go:SetAttribute("target-slot", nil)
end

local function Window(f)
    if win then return win end
    win = K.NewWindow("ConvrgeForeverDisenchantWindow", "Disenchant", 480, 420)
    local spot = CreateFrame("Frame", nil, win)
    spot:SetSize(36, 36)
    spot:SetPoint("TOPLEFT", 14, -40)
    spot:EnableMouse(true)
    spot:SetScript("OnEnter", function(self)
        if not win.next then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetBagItem(win.next.bag, win.next.slot)
        GameTooltip:Show()
    end)
    spot:SetScript("OnLeave", GameTooltip_Hide)
    win.icon = spot:CreateTexture(nil, "ARTWORK")
    win.icon:SetAllPoints()
    win.name, win.what = W.Text(win, 13, 1, 1, 1), W.Text(win, 11, 0.6, 0.6, 0.6)
    win.name:SetPoint("TOPLEFT", 60, -40)
    win.name:SetPoint("TOPRIGHT", -14, -40)
    W.Span(win.what, win, 60, 58, nil, 14)

    local go = CreateFrame("Button", "ConvrgeForeverDisenchant", win, "SecureActionButtonTemplate, BackdropTemplate")
    win.go = go
    go:SetSize(200, 26)
    go:SetPoint("TOPLEFT", 14, -90)
    W.Flat(go, 0.12, 0.12, 0.12, 1, 0.24, 0.24, 0.24, 1)
    go.text = W.Text(go, 12, 1, 1, 1)
    go.text:SetPoint("CENTER")
    go.text:SetText("Disenchant this one")
    go:RegisterForClicks("AnyUp")               -- once per click, whatever the game's setting for keys says
    go:SetAttribute("useOnKeyDown", false)
    go:SetAttribute("spell", DISENCHANT)
    go:SetScript("PreClick", function(_, button)
        if InCombatLockdown() then return end
        Disarm()
        if button ~= "LeftButton" then return end
        -- The key with the window shut only opens it: nothing goes that wasn't seen.
        if not win:IsShown() then E.Open() return end
        local s, why = Check(f)
        if s then
            note = nil
            go:SetAttribute("target-bag", s.bag)
            go:SetAttribute("target-slot", s.slot)
            go:SetAttribute("type1", "spell")
        elseif why then
            note = why
            Fill(f)
        end
    end)
    go:SetScript("PostClick", Disarm)
    W.Tooltip(go, "Disenchants the item shown above, and only that. One click, one item.")
    win.keep = W.Button(win, "Ignore it", 100, 26, function()
        if win.next then Ignored()[win.next.id] = true; Fill(f) end
    end)
    win.keep:SetPoint("LEFT", go, "RIGHT", 8, 0)
    W.Tooltip(win.keep, "Never offers this item again. The list of these is behind the button on the right.")
    win.ignored = W.Button(win, "Ignore list", 100, 26, function() E.IgnoreList() end)
    win.ignored:SetPoint("LEFT", win.keep, "RIGHT", 8, 0)

    local columns = { { 200, "LEFT", flex = true }, { 40, "RIGHT" }, { 90, "RIGHT" }, { 90, "RIGHT" } }
    local head = W.ListHeader(win, columns, { "Item", "Level", "Gives about", "Worth whole" })
    head:SetPoint("TOPLEFT", 14, -126)
    head:SetPoint("TOPRIGHT", -14, -126)
    win.list = W.List(win, columns, 20, 12)
    win.list:SetPoint("TOPLEFT", 14, -146)
    win.list:SetPoint("BOTTOMRIGHT", -14, 34)
    win.note = W.Text(win, 11, 0.6, 0.6, 0.6)
    W.Span(win.note, win, 14, 12, "BOTTOM", 14)
    win:HookScript("OnHide", function() picked, note = nil, nil; Disarm() end)
    return win
end

function E.IgnoreList()
    L.ItemWindow("Disenchant", {
        title = "Never disenchant", items = Ignored,
        add = function(id) Ignored()[id] = true; Fill(feature) end,
        remove = function(id) Ignored()[id] = nil; Fill(feature) end,
    }):Open()
end

function E.Open()
    if not feature.active then
        Say("switch on Disenchanting first.")
        return CF.Open("crafts", PAGE)
    end
    if InCombatLockdown() then return Say("not in combat.") end
    if not Skill() then return Say("this character isn't an enchanter.") end
    Window(feature)
    win:Show()
    Fill(feature)
    W.ApplySkin(win)
end
K.Command("disenchant", function() E.Open() end, "/cf disenchant")

local function Soon(f)
    if f.soon or not (win and win:IsShown()) then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Fill(f) end)
end

feature = CF:NewFeature("crafts", {
    key = "disenchant", label = "Disenchanting", page = PAGE, group = "Disenchanting",
    tip = "A window with what can be disenchanted in your bags, and a button that does the one shown, one click each. Never touches gear in "
        .. "your sets, your keep list, or what's marked for the bank or the mail. Open it with /cf disenchant or a key.",
    options = {
        { label = "Open the window", kind = "button", width = 130, click = function() E.Open() end, when = function(f) return f.active end },
        { key = "q2", label = "Green items", default = true },
        { key = "q3", label = "Blue items", default = false },
        { key = "q4", label = "Purple items", default = false },
        { key = "bound", label = "Only soulbound ones", default = false },
        { key = "worth", label = "Leave out what's worth more whole", default = true,
          tip = "Compares the vendor's price, and the auction one if it isn't soulbound, with what the materials bring on average. "
              .. "Without a price for the materials it's still offered." },
        { label = "Ignore list", kind = "button", width = 110, click = function() E.IgnoreList() end },
        { kind = "note", label = "What an item gives is WoW Classic's. The key is in the game's key bindings, under AddOns." },
    },
    events = {
        BAG_UPDATE_DELAYED = Soon, SKILL_LINES_CHANGED = Soon, GET_ITEM_INFO_RECEIVED = Soon, EQUIPMENT_SETS_CHANGED = Soon,
        PLAYER_REGEN_DISABLED = Shut,       -- comes just before the lockdown: the window holds a secure button
        UNIT_SPELLCAST_SUCCEEDED = function(f, unit, _, spell)
            if Plain(unit) == "player" and Plain(spell) == DISENCHANT then Soon(f) end
        end,
    },
    Enable = function(f)
        f.soon = nil
        -- The key has to have something to press from the start.
        CF.AfterCombat("crafts.disenchant", function() if f.active then Window(f) end end)
    end,
    Changed = Soon,
    Disable = function() CF.AfterCombat("crafts.disenchant", Shut) end,
})
_G["BINDING_NAME_CLICK ConvrgeForeverDisenchant:LeftButton"] = "Disenchant the item shown"

---------------------------------------------------------------------------
-- Enchanting what's in the trade window
---------------------------------------------------------------------------
local SLOT = 7          -- "Will not be traded"
local fits
local SLOTS = {
    INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_BODY = 4, INVTYPE_CHEST = 5, INVTYPE_WAIST = 6, INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8, INVTYPE_WRIST = 9, INVTYPE_HAND = 10, INVTYPE_FINGER = 11, INVTYPE_TRINKET = 12, INVTYPE_WEAPON = 13,
    INVTYPE_SHIELD = 14, INVTYPE_RANGED = 15, INVTYPE_CLOAK = 16, INVTYPE_2HWEAPON = 17, INVTYPE_ROBE = 20, INVTYPE_WEAPONMAINHAND = 21,
    INVTYPE_WEAPONOFFHAND = 22, INVTYPE_HOLDABLE = 23, INVTYPE_THROWN = 25, INVTYPE_RANGEDRIGHT = 26,
}

local function Bit(mask, n) return math.floor(mask / 2 ^ n) % 2 == 1 end

function E.Fits(spell, item)
    if not fits then
        fits = {}
        for key, spells in pairs(DATA.FITS) do
            local class, slots, subs = strsplit(":", key)
            local what = { tonumber(class), tonumber(slots), tonumber(subs) }
            for id in spells:gmatch("%d+") do fits[tonumber(id)] = what end
        end
    end
    local what = fits[spell]
    if not what then return false end
    local known, _, _, equip, _, class, sub = C_Item.GetItemInfoInstant(item)
    if not known or class ~= what[1] then return false end
    if what[2] ~= 0 and not (SLOTS[equip] and Bit(what[2], SLOTS[equip])) then return false end
    return what[3] == 0 or Bit(what[3], sub)
end

local trade, panel, chosen
local target            -- the item in that slot, as shown

local function Target()
    if not (GetTradeTargetItemInfo and TradeFrame and TradeFrame:IsShown()) then return nil end
    local name, _, _, _, _, enchant, id = GetTradeTargetItemInfo(SLOT)
    id = Num(id)
    if not Text(name) or not id or id == 0 then return nil end
    return { id = id, enchant = Text(enchant), link = GetTradeTargetItemLink and Text(GetTradeTargetItemLink(SLOT)) }
end

-- Is our own Enchanting window open? The game only makes what's in the open one.
local function BookOpen()
    local U = C_TradeSkillUI
    for _, other in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild", "IsNPCCrafting" }) do
        if U and U[other] and Plain((U[other]())) then return false end
    end
    local info = U and U.GetBaseProfessionInfo and U.GetBaseProfessionInfo()
    local line = type(info) == "table" and Num(info.professionID)
    return line ~= nil and K.Base(line) == ENCHANTING
end

local function Makes(r)
    local n
    for _, g in ipairs(r.reagents) do n = math.min(n or 999, math.floor((K.Have(g[1])) / g[2])) end
    return n or 0
end

local function Need(r)
    local parts = {}
    for _, g in ipairs(r.reagents) do
        local have = K.Have(g[1])
        parts[#parts + 1] = W.C(have >= g[2] and W.GREEN or W.RED, ("%d/%d"):format(have, g[2])) .. " " .. W.ItemName(g[1])
    end
    return table.concat(parts, ", ")
end

local function Draw()
    if not panel or InCombatLockdown() then return end
    target = trade.active and Skill() and Target() or nil
    panel:SetShown(target ~= nil)
    if not target then return end
    local found = {}
    for _, r in ipairs(K.List(ENCHANTING)) do
        if K.Known(r.id) == true and E.Fits(r.id, target.id) then found[#found + 1] = { r = r, n = Makes(r) } end
    end
    table.sort(found, function(a, b)
        if (a.n > 0) ~= (b.n > 0) then return a.n > 0 end
        if a.r.learn ~= b.r.learn then return (a.r.learn or 0) > (b.r.learn or 0) end
        return a.r.id < b.r.id
    end)
    local pick
    for _, e in ipairs(found) do if e.r.id == chosen then pick = e end end
    pick = pick or (found[1] and found[1].n > 0 and found[1]) or nil
    panel.pick = pick
    panel.item:SetText((target.link or W.ItemName(target.id)) .. (target.enchant and W.C(W.YELLOW, "  has " .. target.enchant) or ""))
    local rows = {}
    for i, e in ipairs(found) do
        rows[i] = { mark = e == pick, cols = { e.n > 0 and e.r.name or W.C(W.GREY, e.r.name), Need(e.r) },
            tip = function(tt)
                tt:SetText(e.r.name)
                for _, g in ipairs(e.r.reagents) do tt:AddDoubleLine(W.ItemName(g[1]), ("%d / %d"):format((K.Have(g[1])), g[2]), 0.9, 0.9, 0.9, 1, 1, 1) end
            end,
            onClick = function() chosen = e.r.id; Draw() end }
    end
    panel.list:SetData(rows, K.Seen(ENCHANTING) and "None of your enchants go on this." or "Open your Enchanting window once, so we know your enchants.")
    local open = BookOpen()
    panel.go.text:SetText(open and "Enchant it" or "Open Enchanting")
    panel.go:SetAlpha((not open or (pick and pick.n > 0)) and 1 or 0.4)
    panel.note:SetText(not open and "The game only enchants with your Enchanting window open." or pick and pick.n == 0 and "You lack materials for that one."
        or pick and "One click puts " .. pick.r.name .. " on it." or "Pick an enchant.")
end

local function MakePanel()
    if panel then return end
    panel = CreateFrame("Frame", "ConvrgeForeverTradeEnchant", UIParent, "BackdropTemplate")
    panel:SetSize(400, 330)
    panel:SetFrameStrata("HIGH")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:Hide()
    W.Flat(panel, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    local title = W.Text(panel, 13, 1, 1, 1)
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("Your Enchants For It")
    panel.item = W.Text(panel, 12)
    panel.item:SetPoint("TOPLEFT", 12, -30)
    panel.item:SetPoint("TOPRIGHT", -12, -30)
    panel.list = W.List(panel, { { 170, "LEFT" }, { 180, "LEFT", flex = true } }, 20, 10)
    panel.list:SetPoint("TOPLEFT", 12, -52)
    panel.list:SetPoint("BOTTOMRIGHT", -12, 62)
    panel.note = W.Text(panel, 11, 0.6, 0.6, 0.6)
    W.Span(panel.note, panel, 12, 42, "BOTTOM", 12)
    local go = CreateFrame("Button", "ConvrgeForeverTradeEnchantButton", panel, "SecureActionButtonTemplate, BackdropTemplate")
    panel.go = go
    go:SetSize(150, 24)
    go:SetPoint("BOTTOMLEFT", 12, 10)
    W.Flat(go, 0.12, 0.12, 0.12, 1, 0.24, 0.24, 0.24, 1)
    go.text = W.Text(go, 12, 1, 1, 1)
    go.text:SetPoint("CENTER")
    go:RegisterForClicks("LeftButtonUp")
    go:SetAttribute("useOnKeyDown", false)
    go:SetScript("PreClick", function()
        if InCombatLockdown() then return end
        go:SetAttribute("type1", nil)
        local now, pick = Target(), panel.pick
        if not (trade.active and now and target) then return end
        if not BookOpen() then
            if C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then C_TradeSkillUI.OpenTradeSkill(ENCHANTING) end
            return
        end
        -- Still the item that's shown, and still enough for it?
        if now.id ~= target.id or now.link ~= target.link or now.enchant ~= target.enchant then return Draw() end
        if not pick or Makes(pick.r) == 0 or not E.Fits(pick.r.id, now.id) or Plain((UnitCastingInfo("player"))) or CursorHasItem() then return Draw() end
        local slot = _G["TradeRecipientItem" .. SLOT .. "ItemButton"]
        if not slot or (SpellIsTargeting and SpellIsTargeting()) then return end
        -- The enchant now waits for an item, and the click that follows is the game's own button for that slot.
        C_TradeSkillUI.CraftRecipe(pick.r.id, 1)
        if SpellIsTargeting and SpellIsTargeting() then
            go:SetAttribute("clickbutton", slot)
            go:SetAttribute("type1", "click")
        else
            panel.note:SetText("Click the item in their slot to put it on.")
        end
    end)
    go:SetScript("PostClick", function() if not InCombatLockdown() then go:SetAttribute("type1", nil) end end)
    panel.recipe = W.Button(panel, "Open recipe", 110, 24, function()
        if panel.pick and C_TradeSkillUI and C_TradeSkillUI.OpenRecipe then C_TradeSkillUI.OpenRecipe(panel.pick.r.id) end
    end)
    panel.recipe:SetPoint("LEFT", go, "RIGHT", 8, 0)
    W.ApplySkin(panel)
end

-- Beside the trade window, but not anchored to it: that would lock the game's own frame in a fight.
local function Place()
    local right, top = Num(TradeFrame:GetRight()), Num(TradeFrame:GetTop())
    panel:ClearAllPoints()
    if not (right and top) then return panel:SetPoint("CENTER") end
    local s = TradeFrame:GetEffectiveScale() / panel:GetEffectiveScale()
    panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", right * s + 6, top * s)
end

local function DrawSoon(f)
    if f.soon or InCombatLockdown() then return end
    f.soon = true
    f:After(0.1, function()
        f.soon = nil
        if InCombatLockdown() then return end
        if Target() and Skill() then MakePanel(); Place() end
        Draw()
    end)
end

trade = CF:NewFeature("crafts", {
    key = "tradeEnchants", label = "Enchants for the trade window", page = PAGE, group = "Trade window",
    tip = "When somebody puts an item in the slot that isn't traded, a list beside the trade window shows which of your enchants go on it and "
        .. "the materials you have. A click puts the picked one on it, with your Enchanting window open.",
    options = { { kind = "note", label = "Accept the trade afterwards as always: that part stays yours." } },
    events = {
        TRADE_SHOW = function(f) chosen = nil; DrawSoon(f) end,
        TRADE_UPDATE = DrawSoon, TRADE_TARGET_ITEM_CHANGED = DrawSoon, TRADE_CLOSED = DrawSoon, BAG_UPDATE_DELAYED = DrawSoon,
        TRADE_SKILL_SHOW = DrawSoon, TRADE_SKILL_CLOSE = DrawSoon, TRADE_SKILL_LIST_UPDATE = DrawSoon,
        PLAYER_REGEN_DISABLED = function() if panel then panel:Hide() end end, PLAYER_REGEN_ENABLED = DrawSoon,
    },
    Enable = function(f) f.soon = nil; DrawSoon(f) end,
    Disable = function() CF.AfterCombat("crafts.trade", function() if panel and not trade.active then panel:Hide() end end) end,
})

---------------------------------------------------------------------------
-- What it would give, on tooltips
---------------------------------------------------------------------------
local function AtAuction()
    local AH = _G.AuctionHouseFrame
    return AH and AH.IsShown and AH:IsShown() and true or false
end

local function Deal(f, tt, data)
    local id = Num(data.id)
    if not id or (f:Opt("where") == "AH" and not AtAuction()) then return end
    local who = f:Opt("who")
    if who == "ME" and not Skill() or who == "MINE" and not K.Crafters.Has(ENCHANTING) then return end
    local of = E.Of(id, Text(data.hyperlink))
    if not of or not of.gives then return end
    local worth, unknown = E.Worth(of)
    local market, vendor = CF.Items.Price(id), CF.Items.Vendor(id) or 0
    local good = worth and worth > math.max(market or 0, vendor)
    if f:Opt("deals") and not good then return end
    if worth then
        tt:AddDoubleLine("Disenchants for about", L.Money(worth) .. (unknown > 0 and " or more" or ""), 0.6, 0.6, 0.9, good and 0.4 or 1, good and 0.87 or 1, good and 0.4 or 1)
    end
    if worth and f:Opt("compare") then
        tt:AddLine(("  auction %s, vendor %s"):format(market and L.Money(market) or "unknown", vendor > 0 and L.Money(vendor) or "nothing"), 0.6, 0.6, 0.6)
    end
    if f:Opt("what") then tt:AddLine("Disenchants into, in WoW Classic: " .. GivesText(of), 0.6, 0.6, 0.9, true) end
end

local hooked
CF:NewFeature("crafts", {
    key = "disenchantDeals", label = "Disenchant value on tooltips", page = PAGE, group = "Disenchanting",
    tip = "What a green, blue or purple item brings on average when disenchanted, beside its auction and vendor price. Needs prices for the "
        .. "materials, and goes by what items gave in WoW Classic.",
    options = {
        { key = "where", label = "Show it", kind = "choice", default = "ALL", choices = { { "ALL", "Everywhere" }, { "AH", "At the auction house" } } },
        { key = "who", label = "For", kind = "choice", default = "MINE",
          choices = { { "ME", "This character, if it enchants" }, { "MINE", "Everyone, if one of mine enchants" }, { "ALL", "Everyone" } } },
        { key = "deals", label = "Only when it brings more than selling", default = false },
        { key = "compare", label = "With the auction and vendor price", default = true },
        { key = "what", label = "With what comes out", default = false },
    },
    Enable = function(f)
        if hooked or not CF.Tips then return end
        hooked = true
        CF.Tips.On("Item", function(tt, data) if f.active then Deal(f, tt, data) end end)
    end,
})
