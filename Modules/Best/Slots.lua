-- Upgrades & best in slot: marks on the slots of the character and inspect windows, and what
-- the panels beside them need to know about worn gear (all of it works with no feature on).
--
--   X.GEAR                       the 17 slots that count, in the order they're listed
--   X.SlotName(slot)             in the player's language
--   X.SlotButton(prefix, slot)   the name of the game's button: "Character" or "Inspect", then the slot
--   X.Worn(unit)                 { [slot] = link }, and true when an item's link isn't loaded yet;
--                                without a unit your own gear, kept (Stats.lua)
--   X.LinkID(link)               item ID, enchant ID (nil: none)
--   X.Level(link), X.Quality(link)
--   X.Average(items)             average item level; a two-handed weapon counts for both hands
--   X.EnchantText(link)          what its enchant says, or nil
--   X.CanEnchant(slot, link)     can this item have an enchant that lasts
--   X.Unenchanted(items, level)  { slot, ... } that could have one and don't
--   X.RedrawMarks()              when something the marks show has changed
--   X.WornSets(items)            { { id, name, have, size, on = bonuses in effect, next = pieces for the next, link }, ... }
--
-- The marks are frames of ours over the game's buttons: nothing is written into those, so they
-- can go in combat too, and EllesmereUI's version of both windows is left as it is (its text is
-- beside the slots, ours is on them).

local _, CF = ...
local X, W, D, Plain = CF.Best, CF.W, CF.Display, CF.Plain
local floor, max, min = math.floor, math.max, math.min

local function Num(v)
    v = Plain(v)
    return type(v) == "number" and v or nil
end

---------------------------------------------------------------------------
-- Slots
---------------------------------------------------------------------------
X.GEAR = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
-- What the game calls its buttons, after "Character" or "Inspect". Its word for the slot is the
-- same in capitals.
local BUTTON = { "HeadSlot", "NeckSlot", "ShoulderSlot", nil, "ChestSlot", "WaistSlot", "LegsSlot", "FeetSlot", "WristSlot",
    "HandsSlot", "Finger0Slot", "Finger1Slot", "Trinket0Slot", "Trinket1Slot", "BackSlot", "MainHandSlot", "SecondaryHandSlot", "RangedSlot" }
local ENGLISH = { "Head", "Neck", "Shoulders", nil, "Chest", "Waist", "Legs", "Feet", "Wrists", "Hands", "Ring 1", "Ring 2",
    "Trinket 1", "Trinket 2", "Back", "Main hand", "Off hand", "Ranged" }
function X.SlotButton(prefix, slot) return prefix .. BUTTON[slot] end
function X.SlotName(slot)
    local b = BUTTON[slot]
    local two = slot >= 11 and slot <= 14
    local name = b and _G[b:upper()]
    if type(name) ~= "string" or two then return ENGLISH[slot] or "?" end
    return name
end

function X.LinkID(link)
    if type(link) ~= "string" then return nil end
    local id, enchant = link:match("item:(%d+):?(%-?%d*)")
    enchant = tonumber(enchant)
    return tonumber(id), enchant ~= 0 and enchant or nil
end

local Mine = X.Worn
function X.Worn(unit)
    if not unit and Mine then return Mine() end
    unit = unit or "player"
    local items, waiting = {}, false
    for _, slot in ipairs(X.GEAR) do
        local link = Plain(GetInventoryItemLink(unit, slot))
        if X.LinkID(link) then items[slot] = link
        elseif Num(GetInventoryItemID(unit, slot)) then waiting = true end
    end
    return items, waiting
end

function X.Level(link)
    local get = C_Item.GetDetailedItemLevelInfo
    local n = get and Num((get(link)))
    if n and n > 0 then return n end
    local _, _, _, level = C_Item.GetItemInfo(link)
    return Num(level)
end
function X.Quality(link)
    local _, _, q = C_Item.GetItemInfo(link)
    return Num(q)
end
local function EquipLoc(link)
    local _, _, _, loc, _, class, sub = C_Item.GetItemInfoInstant(link)
    return Plain(loc), Num(class), Num(sub)
end
local function TwoHander(link) return link ~= nil and EquipLoc(link) == "INVTYPE_2HWEAPON" end

function X.Average(items)
    local sum, twoHands = 0, not items[17] and TwoHander(items[16])
    for _, slot in ipairs(X.GEAR) do
        local link = items[slot] or slot == 17 and twoHands and items[16]
        sum = sum + (link and X.Level(link) or 0)
    end
    return sum / #X.GEAR
end

---------------------------------------------------------------------------
-- Enchants
---------------------------------------------------------------------------
local texts = {}        -- [link] = words, false: none to be found
function X.EnchantText(link)
    local _, enchant = X.LinkID(link)
    if not enchant then return nil end
    if texts[link] == nil then
        local get = C_TooltipInfo and C_TooltipInfo.GetHyperlink
        local data = get and get(link:match("item:[%-%d:]+") or link)
        if not data then return nil end
        local kind = Enum.TooltipDataLineType and Enum.TooltipDataLineType.ItemEnchantmentPermanent or 15
        local before = (ENCHANTED_TOOLTIP_LINE or "Enchanted: %s"):match("^(.-)%%s") or ""
        texts[link] = false
        for _, line in ipairs(data.lines or {}) do
            local text = Plain(line.leftText)
            if Num(line.type) == kind and type(text) == "string" then
                text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                if before ~= "" and text:sub(1, #before) == before then text = text:sub(#before + 1) end
                texts[link] = text
                break
            end
        end
    end
    return texts[link] or nil
end

-- What there are lasting enchants for on WoW Forever, from what each enchanting spell fits (the
-- game's SpellEquippedItems): necks and things held in the off hand too, rings, trinkets and
-- waists not (a waist only takes an engineer's gadgets). From which level it's worth saying so is
-- ours: the head and shoulder ones come from quests and reputations at the end, and a neck's from
-- late recipes.
local FROM = { [1] = 50, [2] = 60, [3] = 60, [5] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1, [15] = 1, [16] = 1, [17] = 1, [18] = 1 }
local HELD, HELD_FROM = "INVTYPE_HOLDABLE", 60
local SCOPED = { [2] = true, [3] = true, [18] = true }     -- bows, guns, crossbows
local function Fits(slot, link)
    if not FROM[slot] or not link then return nil end
    local loc, class, sub = EquipLoc(link)
    if slot == 18 then return class == 2 and SCOPED[sub] and FROM[18] or nil end
    if slot == 16 and class == 2 and sub == 20 then return nil end      -- a fishing pole
    if loc == HELD then return HELD_FROM end
    return FROM[slot]
end
function X.CanEnchant(slot, link) return Fits(slot, link) ~= nil end
function X.Unenchanted(items, level)
    local out = {}
    for _, slot in ipairs(X.GEAR) do
        local link = items[slot]
        local from = link and Fits(slot, link)
        local _, enchant = X.LinkID(link)
        if from and not enchant and (level or 60) >= from then out[#out + 1] = slot end
    end
    return out
end

---------------------------------------------------------------------------
-- Sets
---------------------------------------------------------------------------
function X.WornSets(items)
    local out, byID, counted = {}, {}, {}
    for _, slot in ipairs(X.GEAR) do
        local link = items[slot]
        local item = X.LinkID(link)
        local id = item and not counted[item] and Num((select(16, C_Item.GetItemInfo(link))))
        local info = id and id > 0 and X.Set and X.Set(id)
        if info then
            counted[item] = true        -- two of the same ring are one piece
            local s = byID[id]
            if not s then
                -- Not every piece is in our list: a set has at least as many as its last bonus takes.
                local last = info.bonus[#info.bonus]
                s = { id = id, size = max(#info.pieces, last and last.n or 0), have = 0, on = 0, link = link,
                    name = C_Item.GetItemSetInfo and Plain(C_Item.GetItemSetInfo(id)) or info.name, bonus = info.bonus }
                byID[id], out[#out + 1] = s, s
            end
            s.have = s.have + 1
        end
    end
    for _, s in ipairs(out) do
        for _, b in ipairs(s.bonus) do
            if b.n <= s.have then s.on = s.on + 1 elseif not s.next then s.next = b.n end
        end
    end
    table.sort(out, function(a, b) if a.have ~= b.have then return a.have > b.have end return a.id < b.id end)
    return out
end

---------------------------------------------------------------------------
-- The marks
---------------------------------------------------------------------------
local feature
local marks = {}        -- [the game's button] = our frame over it
-- Text beside a slot goes to the side the model is on. The weapons are close together: the first one's to its
-- left, the second one's over it, the last one's to its right.
local RIGHT = { [18] = true, [1] = true, [2] = true, [3] = true, [15] = true, [5] = true, [9] = true }
local WINDOWS = {
    character = { prefix = "Character", items = "PaperDollItemsFrame", unit = function() return "player" end },
    inspect = { prefix = "Inspect", items = "InspectPaperDollItemsFrame", unit = function() return InspectFrame and InspectFrame.unit end },
}
local STAR = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"

local function Mark(host, button, slot)
    local m = marks[button]
    if m then return m end
    m = CreateFrame("Frame", nil, host)
    m:SetAllPoints(button)
    m:EnableMouse(false)
    m:SetFrameLevel(button:GetFrameLevel() + 8)
    m.empty = m:CreateTexture(nil, "BACKGROUND")
    m.empty:SetAllPoints()
    m.empty:SetColorTexture(0.8, 0.1, 0.1, 0.25)
    m.star = m:CreateTexture(nil, "OVERLAY")
    m.star:SetTexture(STAR)
    m.star:SetPoint("TOPRIGHT", 3, 3)
    m.dot = m:CreateTexture(nil, "ARTWORK")
    m.dot:SetPoint("BOTTOMLEFT", 2, 2)
    m.level = m:CreateFontString(nil, "OVERLAY")
    m.level:SetPoint("BOTTOMRIGHT", -1, 2)
    m.worn = m:CreateFontString(nil, "OVERLAY")
    m.worn:SetPoint("TOPLEFT", 1, -2)
    m.text = m:CreateFontString(nil, "OVERLAY")
    m.text:SetWordWrap(false)
    m.text:SetWidth(128)
    if slot == 17 then
        m.text:SetPoint("BOTTOM", m, "TOP", 0, 3)
        m.text:SetJustifyH("CENTER")
    elseif RIGHT[slot] then
        m.text:SetPoint("LEFT", m, "RIGHT", 8, 0)
        m.text:SetJustifyH("LEFT")
    else
        m.text:SetPoint("RIGHT", m, "LEFT", -8, 0)
        m.text:SetJustifyH("RIGHT")
    end
    marks[button] = m
    return m
end

local function LevelColor(f, link, average)
    local how = f:Opt("levelColor")
    if how == "quality" then
        local q = X.Quality(link)
        if q then
            local r, g, b = C_Item.GetItemQualityColor(q)
            if Num(r) then return r, g, b end
        end
    elseif how == "average" and average > 0 then
        local off = ((X.Level(link) or average) - average) / average
        if off >= 0.05 then return 0.4, 0.87, 0.4 elseif off <= -0.05 then return 1, 0.45, 0.4 end
    end
    return 1, 1, 1
end

local function StarColor(link, w)
    local id = X.LinkID(link)
    if X.Place and w.spec and X.Place(id, w.spec) == 1 then return 1, 1, 1 end
    if w.mine and X.Wanted and X.Wanted(id) then return 0.5, 0.8, 1 end
end

local function DrawSlot(f, m, slot, link, w)
    local size, look = f:Opt("size"), D.Look()
    D.SetFont(m.level, look, size, "OUTLINE")
    D.SetFont(m.worn, look, max(8, size - 1), "OUTLINE")
    D.SetFont(m.text, look, max(8, size - 2), "OUTLINE")
    local level = f:Opt("itemLevel") and link and X.Level(link)
    m.level:SetText(level or "")
    if level then m.level:SetTextColor(LevelColor(f, link, w.average)) end

    local r, g, b
    if f:Opt("star") and link then r, g, b = StarColor(link, w) end
    m.star:SetShown(r ~= nil)
    if r then
        m.star:SetVertexColor(r, g, b)
        m.star:SetSize(size + 3, size + 3)
    end

    local how, lacks = f:Opt("enchant"), w.lacks[slot] and f:Opt("missing")
    local _, enchant = X.LinkID(link)
    local dot = lacks and how ~= "text" or how == "dot" and enchant
    m.dot:SetShown(dot and true or false)
    if dot then
        m.dot:SetSize(lacks and 7 or 5, lacks and 7 or 5)
        if lacks then m.dot:SetColorTexture(1, 0.2, 0.15, 1) else m.dot:SetColorTexture(0.3, 0.9, 0.4, 1) end
    end
    local text = how == "text" and (enchant and X.EnchantText(link) or lacks and "No enchant") or ""
    m.text:SetText(text)
    if enchant then m.text:SetTextColor(0.4, 0.9, 0.5) else m.text:SetTextColor(1, 0.4, 0.35) end

    local percent
    if f:Opt("durability") and w.mine and link then
        local now, most = GetInventoryItemDurability(slot)
        now, most = Num(now), Num(most)
        if now and most and most > 0 then percent = now / most * 100 end
        if percent and percent > f:Opt("durabilityBelow") then percent = nil end
    end
    m.worn:SetText(percent and floor(percent) .. "%" or "")
    if percent then
        local k = min(1, percent / 50)
        m.worn:SetTextColor(1, 0.25 + 0.6 * k, 0.2)
    end
    m.empty:SetShown(w.empty[slot] and f:Opt("empty") or false)
end

local function Draw(f, name)
    local win = WINDOWS[name]
    local host = win.host
    if not host then return end
    host:SetShown(f.active and f:Opt(name) or false)
    local unit = f.active and f:Opt(name) and host:IsVisible() and win.unit()
    if not unit then return end
    local items, waiting = X.Worn(unit)
    local level = Num(UnitLevel(unit)) or 0
    local w = { mine = name == "character", average = X.Average(items), lacks = {}, empty = {} }
    if w.mine then w.spec = X.Spec and X.Spec() or nil
    elseif X.InspectSpec then w.spec = X.InspectSpec(unit) end
    if level >= f:Opt("from") then
        for _, slot in ipairs(X.Unenchanted(items, level)) do w.lacks[slot] = true end
        if next(items) and not waiting then
            for _, slot in ipairs(X.GEAR) do
                w.empty[slot] = not items[slot] and not (slot == 17 and TwoHander(items[16])) or nil
            end
        end
    end
    for _, slot in ipairs(X.GEAR) do
        local button = _G[win.prefix .. BUTTON[slot]]
        if button then DrawSlot(f, Mark(host, button, slot), slot, items[slot], w) end
    end
end

local function DrawAll(f) for name in pairs(WINDOWS) do Draw(f, name) end end
-- Bursts of events (a set being put on, items loading) are one drawing.
local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.1, function() f.soon = nil; DrawAll(f) end)
end
function X.RedrawMarks() if feature.active then Soon(feature) end end

-- Our host is a child of the game's frame, so it comes and goes with it. The inspect window is
-- loaded the first time it's used.
local function Attach(f)
    for name, win in pairs(WINDOWS) do
        local parent = _G[win.items]
        if parent and not win.host then
            win.host = CreateFrame("Frame", nil, parent)
            win.host:SetAllPoints()
            win.host:SetScript("OnShow", function() if feature.active then Draw(feature, name) end end)
        end
    end
    DrawAll(f)
end

feature = CF:NewFeature("best", {
    key = "slotMarks", version = 2, label = "Marks on gear slots", page = "character", group = "On the slots",
    tip = "Item level, best in slot, enchants and wear, on the slots of the character and inspect windows.",
    options = {
        { key = "character", label = "In the character window", default = true },
        { key = "inspect", label = "In the inspect window", default = true },
        { key = "itemLevel", label = "Item level", default = true },
        { key = "levelColor", label = "Its color", kind = "choice", default = "quality",
            choices = { { "quality", "Item quality" }, { "average", "Above or below average" }, { "white", "White" } },
            when = function(f) return f:Opt("itemLevel") end },
        { key = "star", label = "Star on the best for its slot", default = true,
            tip = "Gold: first in our list for the spec. Blue: on your own list." },
        { key = "enchant", label = "Enchants", kind = "choice", default = "text", was = "dot",
            choices = { { "text", "In words, beside the slot" }, { "dot", "A green dot" }, { "off", "Nothing" } },
            tip = "EllesmereUI can write enchants beside the slots too; use the dot with that." },
        { key = "missing", label = "Say where an enchant is missing", default = true },
        { key = "empty", label = "Red shade on empty slots", default = true },
        { key = "from", label = "Missing and empty from level", kind = "stepper", min = 1, max = 60, step = 1, big = 10, default = 40 },
        { key = "durability", label = "Low durability", default = true, tip = "Only on your own gear." },
        { key = "durabilityBelow", label = "Low is (percent)", kind = "stepper", min = 5, max = 100, step = 5, big = 20, default = 50,
            when = function(f) return f:Opt("durability") end },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 18, step = 1, big = 2, default = 13, was = 11 },
    },
    events = {
        ADDON_LOADED = function(f, name) if name == "Blizzard_InspectUI" then f:After(0, Attach) end end,
        PLAYER_EQUIPMENT_CHANGED = Soon, UPDATE_INVENTORY_DURABILITY = Soon, GET_ITEM_INFO_RECEIVED = Soon,
        INSPECT_READY = Soon, UNIT_INVENTORY_CHANGED = Soon,
        PLAYER_ENTERING_WORLD = Attach,
    },
    Enable = function(f)
        f.soon = nil
        if X.OnChange and not f.listens then
            f.listens = true
            X.OnChange(function() if feature.active then Soon(feature) end end)
        end
        Attach(f)
    end,
    Changed = DrawAll, Disable = DrawAll,
})
X.SlotWindows, X.SlotMarks = WINDOWS, marks     -- for the tests
