-- Loot & Bags: bars for loot rolls and who rolled what.
--
-- Roll bars: the game's roll windows (GroupLootFrame1-4) are never closed or stopped.
-- While one of our bars shows a roll, the game's window for that same roll is only made
-- see-through and deaf to the mouse, so it's there again the moment our bar isn't.
-- Rolling happens in one place, Click: a press on a button of a bar. Bind on pickup
-- questions are the game's own.
--
-- Who rolled what comes from the game's loot history (C_LootHistory). It has no roll ID,
-- so a bar finds its drop by the item's link.
--
--   L.Wanted(itemID)    for a wishlist to define: true, or a few words for the tooltip,
--                       when the player is after that item. Its bar glows.
--   L.OpenRolls()       the window with this session's rolls

local _, CF = ...
local L = CF.Loot
local W, D, Plain = CF.W, CF.Display, CF.Plain

---------------------------------------------------------------------------
-- The loot history
---------------------------------------------------------------------------
-- Enum.EncounterLootDropRollState: need, need for another spec, transmog, greed, not yet, pass
local STATES = { [0] = "need", [1] = "off", [2] = "transmog", [3] = "greed", [5] = "pass" }
local NAMES = {
    need = NEED or "Need", off = (NEED or "Need") .. " (off-spec)", greed = GREED or "Greed", pass = PASS or "Pass",
    transmog = TRANSMOGRIFICATION or "Transmog", disenchant = ROLL_DISENCHANT or "Disenchant",
}

local function ItemID(link)
    return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end

local function Person(p)
    if type(p) ~= "table" then return nil end
    return { name = Plain(p.playerName) or "Someone", class = Plain(p.playerClass), me = Plain(p.isSelf) or false,
        kind = STATES[Plain(p.state) or 4], roll = Plain(p.roll), winner = Plain(p.isWinner) or false }
end

-- One drop as { key, enc, link, id, start, rolls = { person }, winner = person, passed, mine = kind }, or nil.
local function ReadDrop(enc, key)
    local H = C_LootHistory
    enc, key = Plain(enc), Plain(key)
    if not (enc and key and H and H.GetSortedInfoForDrop) then return nil end
    local d = H.GetSortedInfoForDrop(enc, key)
    local link = d and Plain(d.itemHyperlink)
    if type(link) ~= "string" then return nil end
    local start = Plain(d.startTime) or 0
    local out = { key = enc .. ":" .. key .. ":" .. start, enc = enc, link = link, id = ItemID(link), start = start,
        rolls = {}, winner = Person(d.winner), passed = Plain(d.allPassed) or false, mine = STATES[Plain(d.playerRollState) or 4] }
    for i, p in ipairs(d.rollInfos or {}) do out.rolls[i] = Person(p) end
    return out
end

-- fn(drop) for every drop of one encounter, or of all the game remembers.
local function EachDrop(fn, only)
    local H = C_LootHistory
    if not (H and H.GetSortedDropsForEncounter) then return end
    local list = only and { { encounterID = only } } or H.GetAllEncounterInfos and H.GetAllEncounterInfos() or {}
    for _, e in ipairs(list) do
        local enc = Plain(e.encounterID)
        for _, d in ipairs(enc and H.GetSortedDropsForEncounter(enc) or {}) do
            local drop = ReadDrop(enc, d.lootListKey)
            if drop then fn(drop) end
        end
    end
end

local function Colored(p)
    local c = p.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[p.class]
    return c and c.colorStr and ("|c%s%s|r"):format(c.colorStr, p.name) or p.name
end

local function RollText(p)
    if not p.kind then return "not yet" end
    return p.roll and ("%s %s"):format(NAMES[p.kind], p.roll) or NAMES[p.kind]
end

local function TipRolls(drop)
    for _, p in ipairs(drop.rolls) do
        GameTooltip:AddDoubleLine(Colored(p), RollText(p), 1, 1, 1, p.winner and 0.4 or 0.75, p.winner and 0.9 or 0.75, p.winner and 0.4 or 0.75)
    end
    if drop.passed then GameTooltip:AddLine("Everyone passed", 0.7, 0.7, 0.7) end
end

---------------------------------------------------------------------------
-- Roll bars
---------------------------------------------------------------------------
local feature
local anchor
local bars = {}              -- [rollID] = bar; samples have IDs below 0
local pool = {}
local quiet = 0              -- clicks before this time are dropped: a bar just moved under the mouse
local dirty = false          -- the stack has to close up
local hidden = {}            -- [game frame] = { alpha, mouse = { frames } }
local Settle, Clear

local NEED_T, GREED_T, DE_T, TRANSMOG_T, PASS_T = 1, 2, 3, 4, 0      -- what RollOnLoot takes
local KIND = { [NEED_T] = "need", [GREED_T] = "greed", [DE_T] = "disenchant", [TRANSMOG_T] = "transmog", [PASS_T] = "pass" }
local ART = {
    need = "lootroll-toast-icon-need-up", greed = "lootroll-toast-icon-greed-up", transmog = "lootroll-toast-icon-transmog-up",
    pass = "lootroll-toast-icon-pass-up",
}
local ORDER = { "need", "greed", "transmog", "disenchant", "pass" }
local GAP = 4

-- With the Gamepad interface the game has its own list of rolls, made for the pad.
local function Pad() return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() and true or false end

-- What the game says about a roll, or nil when it can't be read: then its own window stays.
local function RollInfo(id)
    if not (GetLootRollItemInfo and RollOnLoot) then return nil end
    local v = { GetLootRollItemInfo(id) }
    for i = 1, 13 do if CF.IsSecret(v[i]) then return nil end end
    if type(v[2]) ~= "string" then return nil end
    local function Why(n) return type(n) == "number" and _G["LOOT_ROLL_INELIGIBLE_REASON" .. n] or "You can't pick this one." end
    local link = GetLootRollItemLink and Plain(GetLootRollItemLink(id))
    local why = Why(v[11])
    if v[11] == 4 then why = why:gsub("%%d", tostring(v[12] or "?")) end
    return {
        icon = v[1], name = v[2], count = v[3] or 1, quality = v[4], bop = v[5] and true or false,
        link = link, id = ItemID(link),
        can = { need = v[6] and true or false, greed = v[7] and true or false, disenchant = v[8] and true or false,
            transmog = v[13] and true or false, pass = true },
        why = { need = Why(v[9]), greed = Why(v[10]), disenchant = why },
    }
end

local function TimeLeft(id)
    local ms = GetLootRollTimeLeft and Plain(GetLootRollTimeLeft(id))
    return type(ms) == "number" and ms or nil
end

---------------------------------------------------------------------------
-- The game's windows
---------------------------------------------------------------------------
local function GameFrames()
    local list = {}
    for i = 1, 20 do
        local g = _G["GroupLootFrame" .. i]
        if not g then break end
        list[i] = g
    end
    return list
end

local function MouseParts(frame, list)
    if frame.IsMouseEnabled and frame:IsMouseEnabled() then list[#list + 1] = frame end
    for _, child in ipairs({ frame:GetChildren() }) do MouseParts(child, list) end
    return list
end

local function Restore(g)
    local was = hidden[g]
    if not was then return end
    hidden[g] = nil
    g:SetAlpha(was.alpha)
    for _, part in ipairs(was.mouse) do part:EnableMouse(true) end
end

-- Hides exactly those whose roll one of our bars shows right now.
local function SyncGame()
    for _, g in ipairs(GameFrames()) do
        local b = g:IsShown() and g.rollID and bars[g.rollID]
        if b and b:IsShown() then
            if not hidden[g] then
                hidden[g] = { alpha = g:GetAlpha(), mouse = MouseParts(g, {}) }
                for _, part in ipairs(hidden[g].mouse) do part:EnableMouse(false) end
            end
            g:SetAlpha(0)
        else
            Restore(g)
        end
    end
end

local function GameHas(id)
    for _, g in ipairs(GameFrames()) do if g:IsShown() and g.rollID == id then return true end end
    for _, r in ipairs(GroupLootContainer and GroupLootContainer.waitingRolls or {}) do if r.rollID == id then return true end end
    return false
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local function QualityColor(q)
    if q and C_Item.GetItemQualityColor then
        local r, g, b = C_Item.GetItemQualityColor(q)
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then return r, g, b end
    end
    return 1, 1, 1
end

-- "62", and whether it binds when picked up or put on. Item data may still be on its way.
local function Tags(b)
    local f, i, out = feature, b.info, {}
    local better = i.link and CF.Best and CF.Best.RollText and CF.Best.RollText(i.link)      -- "+3%", while Upgrades marked is on
    if better then out[1] = better end
    if f:Opt("level") and i.link then
        local slot = select(4, C_Item.GetItemInfoInstant(i.link))
        if i.level or (type(slot) == "string" and slot ~= "" and slot ~= "INVTYPE_NON_EQUIP_IGNORE") then
            local n = i.level or C_Item.GetDetailedItemLevelInfo and Plain((C_Item.GetDetailedItemLevelInfo(i.link)))
                or Plain((select(4, C_Item.GetItemInfo(i.link))))
            if type(n) == "number" and n > 1 then out[#out + 1] = tostring(n) end
        end
    end
    if f:Opt("bind") then
        if i.bop then out[#out + 1] = W.C(W.RED, "BoP")
        elseif i.boe or (i.link and Plain((select(14, C_Item.GetItemInfo(i.link)))) == 2) then out[#out + 1] = W.C(W.GREEN, "BoE") end
    end
    return out
end

local function Right(b)
    local drop = b.drop
    if b.shownUntil then
        if drop and drop.winner then return Colored(drop.winner) .. "  " .. RollText(drop.winner) end
        return drop and drop.passed and "Everyone passed" or ""
    end
    local out = Tags(b)
    if b.closed then
        local mine = drop and drop.mine or b.choice
        if mine then out[#out + 1] = ("You: %s%s"):format(NAMES[mine], b.myRoll and " " .. b.myRoll or "") end
    elseif b.myRoll then
        out[#out + 1] = "You: " .. b.myRoll
    end
    local left = math.max(0, b.ends - GetTime())
    if feature:Opt("time") and left > 0 then out[#out + 1] = left >= 60 and ("%d:%02d"):format(left / 60, left % 60) or ("%d"):format(left) end
    return table.concat(out, "  ")
end

local function People(b, kind)
    local list = {}
    for _, p in ipairs(b.drop and b.drop.rolls or {}) do
        if p.kind == kind or (kind == "need" and p.kind == "off") then list[#list + 1] = p end
    end
    return list
end

-- Everything on a bar that changes while it's up.
local function Fill(b)
    local f, i, open = feature, b.info, not b.closed
    local mine = b.closed and (b.drop and b.drop.mine or b.choice)
    if mine == "off" then mine = "need" end
    b.icon:SetIcon(i.icon)
    b.icon.count:SetText(i.count and i.count > 1 and i.count or "")
    b.name:SetText(i.name)
    b.name:SetTextColor(QualityColor(i.quality))
    b.right:SetText(Right(b))
    local x = 3
    local size, side = b.size, f:Opt("buttons")
    for n = #ORDER, 1, -1 do
        local kind = ORDER[side == "LEFT" and #ORDER + 1 - n or n]
        local btn = b.btn[kind]
        local can = i.can[kind]
        -- As in the game's window: transmog takes greed's place, and disenchant is only there when it can be picked.
        local show = not b.shownUntil
        if kind == "greed" and i.can.transmog then show = false end
        if (kind == "transmog" or kind == "disenchant") and not can then show = false end
        btn:SetShown(show)
        if show then
            btn:ClearAllPoints()
            btn:SetPoint(side, b.body, side, side == "LEFT" and x or -x, 0)
            x = x + size + 3
            btn.off = not (open and can)
            btn.why = open and not can and (i.why[kind] or "") or nil
            btn.tex:SetDesaturated(not can)
            btn:SetAlpha((open and can or mine == kind) and 1 or 0.35)
            local n2 = f:Opt("counts") and #People(b, kind) or 0
            btn.count:SetText(n2 > 0 and n2 or "")
        end
    end
    b.name:ClearAllPoints()
    b.right:ClearAllPoints()
    b.name:SetPoint("LEFT", side == "LEFT" and x + 2 or 6, 0)
    b.right:SetPoint("RIGHT", side == "RIGHT" and -x - 2 or -6, 0)
    b.name:SetPoint("RIGHT", b.right, "LEFT", -6, 0)
    b.glow:SetShown(b.wanted and f:Opt("wanted") and not b.shownUntil or false)
end

local function Style(b)
    local f, look = feature, D.Look()
    local w, h, text = f:Opt("width"), f:Opt("height"), f:Opt("size")
    b:SetSize(w, h)
    b.size = math.min(f:Opt("button"), h)
    local side = f:Opt("icon")
    b.icon:SetShown(side ~= "NONE")
    b.icon:Style(h)
    b.icon:ClearAllPoints()
    b.icon:SetPoint(side == "RIGHT" and "RIGHT" or "LEFT", b)
    b.body:ClearAllPoints()
    b.body:SetPoint("TOPLEFT", side == "LEFT" and h + 1 or 0, 0)
    b.body:SetPoint("BOTTOMRIGHT", side == "RIGHT" and -h - 1 or 0, 0)
    D.Paint(b.body, look)
    if look.style == "eui" and W.skin and W.skin.ApplyBarFill then
        pcall(W.skin.ApplyBarFill, b.fill, true)
    else
        b.fill:SetStatusBarTexture(look.texture)
    end
    local r, g, bl = look.accent[1], look.accent[2], look.accent[3]
    if f:Opt("color") == "QUALITY" then r, g, bl = QualityColor(b.info.quality) end
    b.fill:SetStatusBarColor(r, g, bl, 0.35)
    D.SetFont(b.name, look, text)
    D.SetFont(b.right, look, math.max(8, text - 1))
    b.right:SetTextColor(look.text[1], look.text[2], look.text[3])
    for _, btn in pairs(b.btn) do
        btn:SetSize(b.size, b.size)
        D.SetFont(btn.count, look, math.max(8, math.floor(b.size * 0.45)), "OUTLINE")
    end
    Fill(b)
end

-- The one place that rolls, and only from a press on a bar's button.
local function Click(btn)
    local b = btn:GetParent():GetParent()
    if btn.off or b.closed or GetTime() < quiet then return end
    if b.id > 0 then RollOnLoot(b.id, btn.roll) return end
    b.choice = KIND[btn.roll]                  -- a sample: play the rest
    b.closed = true
    local me = { name = "You", me = true, kind = b.choice, roll = b.choice ~= "pass" and math.random(1, 100) or nil }
    table.insert(b.drop.rolls, 1, me)
    b.drop.mine = b.choice
    b.sampleEnds = GetTime() + 2
    Fill(b)
end

local function ButtonTip(btn)
    local b = btn:GetParent():GetParent()
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:SetText(NAMES[btn.kind], 1, 1, 1)
    if btn.why then GameTooltip:AddLine(btn.why, 1, 0.3, 0.3, true) end
    for _, p in ipairs(People(b, btn.kind)) do GameTooltip:AddDoubleLine(Colored(p), p.roll or "", 1, 1, 1, 1, 1, 1) end
    GameTooltip:Show()
end

local function IconTip(icon)
    local b = icon:GetParent()
    GameTooltip:SetOwner(icon, "ANCHOR_RIGHT")
    if b.id > 0 and not b.closed and GameTooltip.SetLootRollItem then GameTooltip:SetLootRollItem(b.id)
    elseif b.info.link then GameTooltip:SetHyperlink(b.info.link)
    else GameTooltip:SetText(b.info.name, QualityColor(b.info.quality)) end
    if type(b.wanted) == "string" then GameTooltip:AddLine(b.wanted, 1, 0.82, 0, true) end
    GameTooltip:Show()
end

local function BodyTip(body)
    local b = body:GetParent()
    GameTooltip:SetOwner(body, "ANCHOR_RIGHT")
    GameTooltip:SetText(b.info.name, QualityColor(b.info.quality))
    if b.drop then TipRolls(b.drop) else GameTooltip:AddLine("Nobody's choice is known yet.", 0.7, 0.7, 0.7) end
    GameTooltip:Show()
end

local function NewBar()
    local b = CreateFrame("Frame", nil, anchor)
    b.icon = D.Icon(b)
    b.icon:EnableMouse(true)
    b.icon:SetScript("OnEnter", IconTip)
    b.icon:SetScript("OnLeave", GameTooltip_Hide)
    b.icon:SetScript("OnMouseUp", function()
        if b.info.link and HandleModifiedItemClick and IsModifiedClick and IsModifiedClick() then HandleModifiedItemClick(b.info.link) end
    end)
    b.body = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.body:EnableMouse(true)
    b.body:SetScript("OnEnter", BodyTip)
    b.body:SetScript("OnLeave", GameTooltip_Hide)
    b.fill = CreateFrame("StatusBar", nil, b.body)
    b.fill:SetPoint("TOPLEFT", 1, -1)
    b.fill:SetPoint("BOTTOMRIGHT", -1, 1)
    b.fill:SetMinMaxValues(0, 1)
    b.over = CreateFrame("Frame", nil, b.body)
    b.over:SetAllPoints()
    b.over:SetFrameLevel(b.fill:GetFrameLevel() + 2)
    b.btn = {}
    for roll, kind in pairs(KIND) do
        local btn = CreateFrame("Button", nil, b.body)
        btn.kind, btn.roll = kind, roll
        btn:SetFrameLevel(b.fill:GetFrameLevel() + 3)
        btn.tex = btn:CreateTexture(nil, "ARTWORK")
        btn.tex:SetAllPoints()
        if ART[kind] then btn.tex:SetAtlas(ART[kind]) else btn.tex:SetTexture("Interface\\Buttons\\UI-GroupLoot-DE-Up") end
        local hl = btn:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(1, 1, 1, 0.15)
        btn.count = btn:CreateFontString(nil, "OVERLAY")
        btn.count:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
        btn.count:SetPoint("BOTTOMRIGHT", 1, 0)
        btn:SetScript("OnClick", Click)
        btn:SetScript("OnEnter", ButtonTip)
        btn:SetScript("OnLeave", GameTooltip_Hide)
        b.btn[kind] = btn
    end
    for _, k in ipairs({ "right", "name" }) do
        b[k] = b.over:CreateFontString(nil, "OVERLAY")
        b[k]:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 12, "")
        b[k]:SetWordWrap(false)
        b[k]:SetShadowOffset(1, -1)
    end
    b.name:SetJustifyH("LEFT")
    b.right:SetJustifyH("RIGHT")
    b.glow = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.glow:SetPoint("TOPLEFT", -2, 2)
    b.glow:SetPoint("BOTTOMRIGHT", 2, -2)
    b.glow:SetBackdrop({ edgeFile = W.WHITE, edgeSize = 2 })
    b.glow:SetBackdropBorderColor(1, 0.82, 0.1, 1)
    local pulse = b.glow:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local a = pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(1)
    a:SetToAlpha(0.25)
    a:SetDuration(0.7)
    b.glow:SetScript("OnShow", function() pulse:Play() end)
    b.glow:SetScript("OnHide", function() pulse:Stop() end)
    b.glow:Hide()
    return b
end

---------------------------------------------------------------------------
-- The stack
---------------------------------------------------------------------------
-- The bars that are up, as a list that can be gone through while some go away.
local function Up()
    local list = {}
    for _, b in pairs(bars) do list[#list + 1] = b end
    table.sort(list, function(a, b) return a.slot < b.slot end)
    return list
end

local function MouseOnBars()
    for _, b in pairs(bars) do if b:IsMouseOver() then return true end end
    return false
end

local function Place(b)
    local step = (feature:Opt("height") + GAP) * (b.slot - 1)
    b:ClearAllPoints()
    if feature:Opt("grow") == "UP" then b:SetPoint("BOTTOMLEFT", anchor, 0, step) else b:SetPoint("TOPLEFT", anchor, 0, -step) end
end

-- Closes the holes. Waits while the mouse is on a bar, so nothing slides under it.
local function CloseUp()
    if not dirty or MouseOnBars() then return end
    dirty = false
    for i, b in ipairs(Up()) do
        if b.slot ~= i then
            b.slot = i
            Place(b)
            quiet = GetTime() + 0.4
        end
    end
end

local function Remove(b)
    if bars[b.id] ~= b then return end
    bars[b.id] = nil
    b:Hide()
    b.drop, b.wanted = nil, nil
    pool[#pool + 1] = b
    dirty = true
    if not next(bars) then dirty = false end
    anchor:SetShown(next(bars) ~= nil)
    SyncGame()
end

local function Put(id, info, left, total)
    local b = table.remove(pool) or NewBar()
    b.id, b.info = id, info
    b.closed, b.choice, b.myRoll, b.shownUntil, b.waitUntil, b.sampleEnds, b.drop = nil, nil, nil, nil, nil, nil, nil
    b.ends, b.total = GetTime() + left, math.max(total, left, 1)
    local slot = 0
    for _, x in pairs(bars) do slot = math.max(slot, x.slot) end
    b.slot = slot + 1
    b.wanted = nil
    if info.id and L.Wanted then
        local ok, want = CF.Try("wishlist", L.Wanted, info.id)
        b.wanted = ok and want or nil
    end
    local ok = CF.Try("roll bar", function()
        Style(b)
        Place(b)
        b.fill:SetValue(left / b.total)
        b:Show()
        anchor:Show()
    end)
    if not ok then b:Hide() return nil end       -- the game's own window is still up for it
    bars[id] = b
    return b
end

---------------------------------------------------------------------------
-- Rolls and their drops
---------------------------------------------------------------------------
local function Taken(key)
    for _, b in pairs(bars) do if b.drop and b.drop.key == key then return true end end
    return false
end

-- A drop belongs to the oldest bar still without one that has the same item. A decided
-- drop is never taken by an open roll: that's the same item from an earlier kill.
local function Match(drop)
    for _, b in pairs(bars) do
        if b.drop and b.drop.key == drop.key then return b end
    end
    if drop.winner or drop.passed or Taken(drop.key) then return nil end
    for _, exact in ipairs({ true, false }) do
        local best
        for id, b in pairs(bars) do
            if id > 0 and not b.drop and ((exact and b.info.link == drop.link) or (not exact and b.info.id and b.info.id == drop.id)) then
                if not best or id < best.id then best = b end
            end
        end
        if best then return best end
    end
end

local function Heard(drop)
    local b = Match(drop)
    if not b then return end
    b.drop = drop
    Settle(b)
    if bars[b.id] == b then Fill(b) end
end

local function Add(f, id, ms, tries)
    id = Plain(id)
    if type(id) ~= "number" or id <= 0 or bars[id] or not f.active or Pad() then return end
    local info = RollInfo(id)
    if not info then        -- the item may still be loading
        tries = (tries or 0) + 1
        if tries <= 10 then f:After(0.5, function() Add(f, id, ms, tries) end) end
        return
    end
    Clear(true)
    local total = Plain(ms) or C_Loot and C_Loot.GetLootRollDuration and Plain(C_Loot.GetLootRollDuration(id))
    local left = TimeLeft(id)
    if left and left <= 0 then return end
    if type(total) ~= "number" then total = left or 60000 end
    if not left or left > total * 1.5 then left = total end
    if not Put(id, info, left / 1000, total / 1000) then return end
    EachDrop(function(drop) if not (drop.winner or drop.passed) then Heard(drop) end end)
    SyncGame()
end

-- Rolls already running: after a reload, or when this is switched on halfway.
local function ReadRunning(f)
    for _, id in ipairs(GetActiveLootRollIDs and GetActiveLootRollIDs() or {}) do Add(f, id) end
end

-- Decides how long a bar whose roll is over for you stays.
function Settle(b)
    if not b.closed or b.shownUntil then return end
    if feature:Opt("after") == "GO" or not feature.active then return Remove(b) end
    if b.drop and (b.drop.winner or b.drop.passed) then
        b.shownUntil = GetTime() + feature:Opt("result")
        b.fill:SetValue(0)
    else
        -- With no drop to follow there's nothing to wait for.
        b.waitUntil = b.drop and math.max(b.ends, GetTime()) + 10 or GetTime() + 2
    end
end

local function Closed(id)
    local b = bars[Plain(id) or 0]
    if not b or b.closed then return end
    b.closed = true
    Settle(b)
    if bars[b.id] == b then Fill(b) end
    SyncGame()
end

function Clear(samples)
    for _, b in ipairs(Up()) do if not samples or b.id < 0 then Remove(b) end end
end

-- Whatever goes wrong here, the game's own windows have to come back.
local function Guard(fn, ...)
    if CF.Try("roll bars", fn, ...) then return true end
    if feature.active then
        feature.failed = true
        feature:Apply()
    end
    Clear()
    wipe(pool)          -- one of them may be what broke
    for _, g in ipairs(GameFrames()) do Restore(g) end
end

local function Tick()
    if Pad() then
        local real = false
        for id in pairs(bars) do real = real or id > 0 end
        if real then return Clear() end
    end
    local now = GetTime()
    for _, b in ipairs(Up()) do
        local over = b:IsMouseOver()
        if b.shownUntil then
            if now >= b.shownUntil and not over then Remove(b) end
        else
            if b.sampleEnds and now >= b.sampleEnds then
                local best
                for _, p in ipairs(b.drop.rolls) do
                    if p.roll and (not best or (p.kind == best.kind and p.roll > best.roll) or (p.kind == "need" and best.kind ~= "need")) then best = p end
                end
                if best then best.winner = true else b.drop.passed = true end
                b.drop.winner = best
                Settle(b)
                Fill(b)
            elseif b.id < 0 then
                if now >= b.ends then Remove(b) end
            elseif b.closed then
                if now >= (b.waitUntil or 0) then Remove(b) end
            elseif now >= b.ends + 3 then
                -- The game says when a roll ends. If it didn't, ask before letting go of the bar.
                local left = TimeLeft(b.id)
                if left and left > 0 then b.ends = now + left / 1000 else Closed(b.id) end
            end
            if bars[b.id] == b and not b.shownUntil then
                b.fill:SetValue(math.max(0, math.min(1, (b.ends - now) / b.total)))
                b.right:SetText(Right(b))
            end
        end
    end
    CloseUp()
    SyncGame()
end

---------------------------------------------------------------------------
-- Samples
---------------------------------------------------------------------------
local function Samples()
    Clear(true)
    local function P(name, class, kind, roll) return { name = name, class = class, kind = kind, roll = roll } end
    local can, no = { need = true, greed = true, pass = true }, { need = false, greed = true, disenchant = true, pass = true }
    local list = {
        { { icon = 135349, name = "Sword of samples", quality = 4, bop = true, level = 66, can = can, why = {} },
          { P("Anna Reed", "WARRIOR", "need", 71), P("Bram Stone", "PALADIN", "need", 34), P("Cora Vale", "MAGE", "pass") } },
        { { icon = 132624, name = "Gloves you can't need", quality = 3, boe = true, level = 58, can = no, why = { need = "Your class may not roll need on this item." } },
          { P("Cora Vale", "MAGE", "greed", 12) } },
        { { icon = 132903, name = "A bit of cloth", quality = 1, count = 3, can = can, why = {} }, {} },
    }
    for i, s in ipairs(list) do
        local b = Put(-i, s[1], 40 - i * 5, 45)
        if b then
            b.drop = { key = "sample" .. i, rolls = s[2] }
            if i == 1 then b.wanted = "On your wishlist" end
            Fill(b)
        end
    end
end

local function HaveReal()
    for id in pairs(bars) do if id > 0 then return true end end
    return false
end

---------------------------------------------------------------------------
-- The feature
---------------------------------------------------------------------------
local function MakeAnchor(f)
    anchor = CreateFrame("Frame", nil, UIParent)
    anchor:SetFrameStrata("HIGH")
    anchor:SetSize(f:Opt("width"), f:Opt("height"))
    anchor:SetPoint("TOP", UIParent, "TOP", 0, -180)     -- right away: in combat Layout places it later
    anchor:SetClampedToScreen(true)
    anchor:Hide()
    local wait = 0
    anchor:SetScript("OnUpdate", function(_, elapsed)
        wait = wait - elapsed
        if wait > 0 then return end
        wait = 0.1
        Guard(Tick)
    end)
    W.OnSkinChanged(function() for _, b in pairs(bars) do Style(b) end end)
    CF.Layout.Register("loot.rolls", {
        frame = anchor, label = "Roll bars", default = { "TOP", "TOP", 0, -180 }, place = true, fixedSize = true, edge = "TOP",
        active = function() return f.active end,
        preview = function(on)
            if not f.active or HaveReal() then return end
            if on then Samples() else Clear(true) end
        end,
    })
end

-- Rolls the game has no window for (it was switched on after a reload) keep their bar when
-- this is switched off: a roll must never be left without buttons.
local leftovers = false
local function LeftClosed(id) Guard(Closed, id) end
local function LeftAll() Guard(Clear) end
local function KeepLeftovers(on)
    if on == leftovers then return end
    leftovers = on
    local Do = on and CF.On or CF.Off
    Do("CANCEL_LOOT_ROLL", LeftClosed)
    Do("CANCEL_ALL_LOOT_ROLLS", LeftAll)
end

local function ItemData(_, id)
    id = Plain(id)
    for _, b in pairs(bars) do if id and b.info.id == id then Fill(b) end end
end

feature = CF:NewFeature("loot", {
    key = "rollBars", label = "Roll bars", page = "rolls",
    tip = "Slim bars instead of the game's roll windows, with the time left, who picked what and who won. "
        .. "They never roll for you, and the game's windows are back as soon as this is off.",
    options = {
        { label = "Test rolls", kind = "button", width = 110, when = function(f) return f.active end, click = function(f)
            if not f.active then return end
            if HaveReal() then CF.Print("there's a real roll up right now.", "Rolls") return end
            if bars[-1] or bars[-2] or bars[-3] then Clear(true) else Samples() end
        end, tip = "Shows three samples you can click. Click again to put them away. Move them with /cf move." },
        { key = "after", label = "After you roll", kind = "choice", default = "STAY",
          choices = { { "STAY", "Stay until it's won" }, { "GO", "Go at once" } } },
        { key = "result", label = "Show the winner for", kind = "stepper", min = 1, max = 30, step = 1, big = 5, default = 6,
          when = function(f) return f:Opt("after") == "STAY" end },
        { key = "counts", label = "Count who picked what on the buttons", default = true },
        { key = "wanted", label = "Glow for items on your wishlist", default = true, tip = "Once you have a wishlist here." },
        { key = "level", label = "Item level", default = true },
        { key = "bind", label = "Bind on pickup (BoP) or equip (BoE)", default = true },
        { key = "time", label = "Seconds left", default = true },
        { key = "grow", label = "New bars go", kind = "choice", choices = { { "DOWN", "Below" }, { "UP", "Above" } }, default = "DOWN" },
        { key = "icon", label = "Icon", kind = "choice", choices = { { "LEFT", "Left" }, { "RIGHT", "Right" }, { "NONE", "None" } }, default = "LEFT" },
        { key = "buttons", label = "Buttons", kind = "choice", choices = { { "LEFT", "Left" }, { "RIGHT", "Right" } }, default = "RIGHT" },
        { key = "color", label = "Bar color", kind = "choice", choices = { { "QUALITY", "Item quality" }, { "ACCENT", "Accent" } }, default = "QUALITY" },
        { key = "width", label = "Width", kind = "stepper", min = 220, max = 700, step = 10, big = 50, default = 380 },
        { key = "height", label = "Height", kind = "stepper", min = 18, max = 50, step = 1, big = 5, default = 28 },
        { key = "size", label = "Text size", kind = "stepper", min = 8, max = 20, step = 1, big = 4, default = 12 },
        { key = "button", label = "Button size", kind = "stepper", min = 14, max = 48, step = 1, big = 5, default = 24 },
    },
    events = {
        START_LOOT_ROLL = function(f, id, ms) Guard(Add, f, id, ms) end,
        CANCEL_LOOT_ROLL = function(_, id) Guard(Closed, id) end,
        CANCEL_ALL_LOOT_ROLLS = function() Guard(Clear) end,
        MAIN_SPEC_NEED_ROLL = function(_, id, roll)
            local b = bars[Plain(id) or 0]
            if b then b.myRoll = Plain(roll); Guard(Fill, b) end
        end,
        LOOT_HISTORY_UPDATE_DROP = function(_, enc, key)
            if not next(bars) then return end
            Guard(function() local drop = ReadDrop(enc, key); if drop then Heard(drop) end end)
        end,
        LOOT_HISTORY_UPDATE_ENCOUNTER = function(_, enc)
            enc = Plain(enc)
            if enc and next(bars) then Guard(EachDrop, Heard, enc) end
        end,
        PLAYER_ENTERING_WORLD = function(f) Guard(ReadRunning, f) end,
        GET_ITEM_INFO_RECEIVED = function(f, id) Guard(ItemData, f, id) end,
    },
    Enable = function(f)
        KeepLeftovers(false)
        if not anchor then MakeAnchor(f) end
        f:Hook(nil, "GroupLootContainer_AddRoll", function(_, id, ms) Guard(Add, f, id, ms) end)
        f:Hook(nil, "GroupLootContainer_AddFrame", function() Guard(SyncGame) end)
        -- Remembers what was picked, whoever's button it was. The game asks first when an item binds.
        local function Picked(_, id, roll)
            local b = bars[Plain(id) or 0]
            if b then b.choice = KIND[Plain(roll)] end
        end
        f:Hook(nil, "RollOnLoot", Picked)
        f:Hook(nil, "ConfirmLootRoll", Picked)
        ReadRunning(f)
        for _, b in pairs(bars) do Style(b) end
        SyncGame()
    end,
    Changed = function(f)
        anchor:SetSize(f:Opt("width"), f:Opt("height"))
        for _, b in pairs(bars) do Style(b); Place(b) end
    end,
    Disable = function()
        local keep = false
        for _, b in ipairs(Up()) do
            if b.id > 0 and not b.closed and not GameHas(b.id) and not Pad() then keep = true else Remove(b) end
        end
        for _, g in ipairs(GameFrames()) do Restore(g) end
        KeepLeftovers(keep)
    end,
})
L.RollBars = function() return bars end      -- for tests

---------------------------------------------------------------------------
-- Loot rolls: what was rolled this session
---------------------------------------------------------------------------
local log = {}               -- newest first: { drop, boss, at = when it was seen, nil if before this was on }
local byKey = {}
local win
local logFeature
local gone = {}              -- keys cleared or past the limit, so an update doesn't bring them back

local function Trim(f)
    while #log > f:Opt("limit") do
        local key = table.remove(log).drop.key
        byKey[key], gone[key] = nil, true
    end
end

local function Keep(f, drop, early)
    if gone[drop.key] then return end
    local e = byKey[drop.key]
    if not e then
        local info = C_LootHistory.GetInfoForEncounter and C_LootHistory.GetInfoForEncounter(drop.enc)
        e = { at = not early and time() or nil, boss = info and Plain(info.encounterName) or nil }
        byKey[drop.key] = e
        table.insert(log, 1, e)
    end
    e.drop = drop
    Trim(f)
end

local function LogRows(f)
    local rows, boss = {}, nil
    for i, e in ipairs(log) do
        local d = e.drop
        if i == 1 or e.boss ~= boss then
            boss = e.boss
            rows[#rows + 1] = { cols = { W.C(W.GREY, boss or "Rolls"), "", e.at and W.C(W.GREY, date("%H:%M", e.at)) or "" } }
        end
        local who = d.winner and Colored(d.winner) or d.passed and "Everyone passed" or W.C(W.YELLOW, "Still rolling")
        rows[#rows + 1] = {
            cols = { d.id and W.ItemName(d.id) or d.link, who, d.winner and RollText(d.winner) or "" }, mark = d.winner and d.winner.me or false,
            tip = function(tt)
                tt:SetHyperlink(d.link)
                tt:AddLine(" ")
                TipRolls(d)
            end,
            onClick = function()
                if HandleModifiedItemClick and IsModifiedClick and IsModifiedClick() then HandleModifiedItemClick(d.link) end
            end,
        }
        if f:Opt("show") == "ALL" then
            for _, p in ipairs(d.rolls) do
                rows[#rows + 1] = { cols = { "", (p.winner and "" or "  ") .. Colored(p), RollText(p) } }
            end
        end
    end
    return rows
end

local function RefreshLog()
    if win and win:IsShown() then
        win.show.Refresh()
        win.list:SetData(LogRows(logFeature), "Nothing has been rolled for yet.")
    end
end

local function LogSoon(f)
    if f.soon or not (win and win:IsShown()) then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; RefreshLog() end)
end

local function MakeLog(f)
    local w = CreateFrame("Frame", "ConvrgeForeverLootRolls", UIParent, "BackdropTemplate")
    w:SetSize(460, 380)
    w:SetPoint("CENTER")
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    w:SetScript("OnDragStart", w.StartMoving)
    w:SetScript("OnDragStop", w.StopMovingOrSizing)
    W.Flat(w, 0.067, 0.067, 0.067, 0.98, 0.25, 0.25, 0.25, 1)
    w:Hide()
    tinsert(UISpecialFrames, "ConvrgeForeverLootRolls")
    local title = W.Text(w, 14, 1, 1, 1)
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Loot rolls")
    w.close = W.Button(w, "x", 22, 20, function() w:Hide() end)
    w.close:SetPoint("TOPRIGHT", -8, -8)
    w.show = W.Choice(w, "Show", { { "RESULTS", "Winners" }, { "ALL", "Everyone's rolls" } },
        function() return f:Opt("show") end, function(v) f:SetOpt("show", v) end)
    w.show:SetPoint("TOPLEFT", 14, -36)
    w.clear = W.Button(w, "Clear", 60, 20, function()
        for key in pairs(byKey) do gone[key] = true end
        wipe(byKey)
        wipe(log)
        RefreshLog()
    end)
    w.clear:SetPoint("TOPRIGHT", -14, -36)
    local cols = { { 180, "LEFT", flex = true }, { 140, "LEFT" }, { 110, "RIGHT" } }
    w.head = W.ListHeader(w, cols, { "Item", "Who", "Roll" })
    w.head:SetPoint("TOPLEFT", 14, -64)
    w.head:SetPoint("TOPRIGHT", -14, -64)
    w.list = W.List(w, cols, 20, 13)
    w.list:SetPoint("TOPLEFT", 14, -84)
    w.list:SetPoint("BOTTOMRIGHT", -14, 12)
    w:SetScript("OnShow", RefreshLog)
    return w
end

function L.OpenRolls()
    if not logFeature.active then CF.Print("switch Loot rolls on first, in /cf > Loot & Bags > Rolls.") return end
    win = win or MakeLog(logFeature)
    win:SetShown(not win:IsShown())
    W.ApplySkin(win)
end

logFeature = CF:NewFeature("loot", {
    key = "rollLog", label = "Loot rolls", page = "rolls",
    tip = "Remembers this session's rolls: every item, who won it, and what everyone picked and rolled. Hover over an item for all of it.",
    options = {
        { label = "Open the list", kind = "button", width = 120, click = function() L.OpenRolls() end, when = function(f) return f.active end },
        { key = "show", label = "Show", kind = "choice", choices = { { "RESULTS", "Winners" }, { "ALL", "Everyone's rolls" } }, default = "RESULTS" },
        { key = "limit", label = "Items to remember", kind = "stepper", min = 10, max = 200, step = 10, big = 50, default = 60 },
    },
    events = {
        LOOT_HISTORY_UPDATE_DROP = function(f, enc, key)
            local drop = ReadDrop(enc, key)
            if drop then Keep(f, drop); LogSoon(f) end
        end,
        LOOT_HISTORY_UPDATE_ENCOUNTER = function(f, enc)
            enc = Plain(enc)
            if enc then EachDrop(function(drop) Keep(f, drop) end, enc); LogSoon(f) end
        end,
        GET_ITEM_INFO_RECEIVED = LogSoon,
    },
    Enable = function(f)
        f.soon = nil
        local found = {}         -- what the game still remembers, oldest first
        EachDrop(function(drop) found[#found + 1] = drop end)
        table.sort(found, function(a, b) return a.start < b.start end)
        for _, drop in ipairs(found) do Keep(f, drop, true) end
    end,
    Changed = function(f) Trim(f); RefreshLog() end,
    Disable = function() if win then win:Hide() end end,
})
