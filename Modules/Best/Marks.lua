-- Upgrades & best in slot: small arrows on items that are better than what you wear, wherever they show.
--
-- The marks are frames of ours on the game's and EllesmereUI's buttons, kept in our own table: nothing is written into
-- a button. They're made when first needed and used again; switched off, all are hidden and nothing is looked at.
-- In a fight only what was worked out before shows.
--
--   X.MarkText(link)     "+3%" in green for lists of ours (loot rolls, the auction house), nil when it's no upgrade or this
--                        is off
--   X.RollText(link), X.BuyText(link)    the same, nil when loot rolls, or the auction house, are left out here

local _, CF = ...
local X = CF.Best
local W, D, Plain = CF.W, CF.Display, CF.Plain

local GREEN = "66dd66"
local STAR = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"
local OVERLAY = "ConvrgeForeverUpgrades"

local feature
local marks = setmetatable({}, { __mode = "k" })        -- [button] = { place, link, big, mark = our frame }
local hooked = {}
local Later

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Link(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end
local function ID(link) return tonumber(link:match("item:(%d+)")) end
local function Off(place) return not feature.active or not feature:Opt(place) end

---------------------------------------------------------------------------
-- What to say about an item
---------------------------------------------------------------------------
local inSet, setsAt             -- item IDs in a gear set, the game's and ours
local function InSet(id)
    if not inSet or GetTime() - setsAt > 5 then
        inSet, setsAt = {}, GetTime()
        local E = C_EquipmentSet
        for _, set in ipairs(E and E.GetItemIDs and E.GetEquipmentSetIDs and E.GetEquipmentSetIDs() or {}) do
            for _, item in pairs(E.GetItemIDs(set) or {}) do if Num(item) then inSet[item] = true end end
        end
        local gear = CF.modules.gear
        for _, set in ipairs(gear and gear.running and gear.char and gear.char.sets or {}) do
            for _, item in pairs(set.slots or {}) do inSet[item] = true end
        end
    end
    return inSet[id] or false
end

-- The percentage when it's enough to mark, else nil. The second value: true while it can't be told yet.
local function Gain(link)
    local j = X.Judge(link, nil, InCombatLockdown())
    if j == nil then return nil, true end
    if not j or j.why or j.level or j.worn then return nil end
    if j.percent then return j.percent >= feature:Opt("least") and j.percent > 0 and j.percent or nil end
    return j.gain > 0 and 100 or nil            -- nothing on that counts yet: anything is better
end

local function Star(id)
    local j = X.Wanted and X.Wanted(id)
    if j then return true end
    j = X.Judge("item:" .. id, nil, InCombatLockdown())
    if not (j and X.Place) or j.why then return false end
    if j.place == nil then
        if InCombatLockdown() then return false end
        local ok, n = CF.Try("best in slot", X.Place, id, X.Spec())
        j.place = ok and Num(n) or false
    end
    return j.place == 1
end

local function Percent(n) return n < 10 and ("+%.1f%%"):format(n) or ("+%d%%"):format(n) end

function X.MarkText(link)
    if not feature.active or not X.SlotsOf(link) then return nil end
    local n = Gain(link)
    return n and W.C(GREEN, Percent(n)) or nil
end
function X.RollText(link) if Off("rolls") or not link then return nil end return X.MarkText(link) end
function X.BuyText(link) if Off("market") or not link then return nil end return X.MarkText(link) end

---------------------------------------------------------------------------
-- The marks
---------------------------------------------------------------------------
local function NewMark(over)
    local m = CreateFrame("Frame", nil, over)
    m:SetAllPoints(over)
    m:EnableMouse(false)
    m.arrow = m:CreateTexture(nil, "OVERLAY")
    m.arrow:SetAtlas("bags-greenarrow")
    m.text = m:CreateFontString(nil, "OVERLAY")
    m.text:SetTextColor(0.4, 1, 0.4)
    m.star = m:CreateTexture(nil, "OVERLAY")
    m.star:SetTexture(STAR)
    m.star:SetSize(12, 12)
    m.set = m:CreateFontString(nil, "OVERLAY")
    m.set:SetTextColor(0.5, 0.75, 1)
    return m
end

-- At the top right of an icon, or its bottom left on quest rewards: the coin of the one that sells best is at the top
-- left there. The star and the set letter take the other top corner.
local function Place(m, e, icon)
    local size = feature:Opt("size") * (e.big and 1.4 or 1)
    local look = D.Look()
    D.SetFont(m.text, look, math.max(8, feature:Opt("size") - 2), "OUTLINE")
    D.SetFont(m.set, look, 10, "OUTLINE")
    m.arrow:SetSize(size, size)
    for _, k in ipairs({ "arrow", "text", "star", "set" }) do m[k]:ClearAllPoints() end
    if e.place == "quests" then
        m.arrow:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT", -1, 0)
        m.text:SetPoint("LEFT", m.arrow, "RIGHT", -1, 0)
        m.star:SetPoint("TOPRIGHT", icon, "TOPRIGHT", 1, 1)
        m.set:SetPoint("RIGHT", icon, "RIGHT", -1, 0)
    else
        local right = feature:Opt("corner") == "RIGHT"
        local at, far, sign = right and "TOPRIGHT" or "TOPLEFT", right and "TOPLEFT" or "TOPRIGHT", right and 1 or -1
        m.arrow:SetPoint(at, icon, at, sign, 1)
        m.text:SetPoint(right and "RIGHT" or "LEFT", m.arrow, right and "LEFT" or "RIGHT", sign, 0)
        m.star:SetPoint(far, icon, far, -sign, 1)
        m.set:SetPoint(right and "LEFT" or "RIGHT", icon, right and "LEFT" or "RIGHT", sign * 2, 0)
    end
end

-- link nil: nothing of ours belongs there. icon: what it's laid on, over: the frame it's a child of.
local function Paint(button, link, place, icon, over, big)
    local e = marks[button]
    local id = link and ID(link)
    if not id or Off(place) or not X.SlotsOf(link) then
        if e then e.link = nil; if e.mark then e.mark:Hide() end end
        return
    end
    if not e then e = {}; marks[button] = e end
    e.link, e.place, e.big, e.icon, e.over = link, place, big, icon or button, over or button
    local gain, unknown = Gain(link)
    if unknown and not InCombatLockdown() then Later() end
    local star, set = feature:Opt("star") and Star(id), feature:Opt("sets") and InSet(id)
    if not (gain or star or set) then if e.mark then e.mark:Hide() end return end
    if not e.mark then e.mark = NewMark(e.over); e.fresh = true end
    local m, style = e.mark, feature.style
    if e.fresh or e.style ~= style or e.was ~= (big or false) then
        e.fresh, e.style, e.was = nil, style, big or false
        Place(m, e, e.icon)
    end
    m:SetFrameLevel(e.over:GetFrameLevel() + 4)
    m.arrow:SetShown(gain ~= nil)
    m.text:SetShown(gain ~= nil and feature:Opt("percent"))
    if gain then m.text:SetText(gain >= 100 and "" or (Percent(gain):gsub("%%$", ""))) end
    m.star:SetShown(star and true or false)
    m.set:SetShown(set and true or false)
    if set then m.set:SetText("S") end
    m:Show()
end

local function HideAll(place)
    for _, e in pairs(marks) do if e.mark and (not place or e.place == place) then e.mark:Hide() end end
end

---------------------------------------------------------------------------
-- Bags
---------------------------------------------------------------------------
local function PaintBag(frame)
    if not (frame.IsShown and frame:IsShown() and frame.EnumerateValidItems) then return end
    for _, button in frame:EnumerateValidItems() do
        Paint(button, Link(C_Container.GetContainerItemLink(button:GetBagID(), button:GetID())), "bags")
    end
end
local function PaintOurs()
    CF.Bags.EachButton(function(button, bag, slot)
        Paint(button, Link(C_Container.GetContainerItemLink(bag, slot)), "bags")
    end)
end
local function Bags(f)
    local list = { ContainerFrameCombinedBags }
    for i = 1, NUM_CONTAINER_FRAMES or 13 do list[#list + 1] = _G["ContainerFrame" .. i] end
    for _, frame in pairs(list) do
        if f:Opt("bags") then f:Hook(frame, "UpdateItems", function(_, self) if f:Opt("bags") then PaintBag(self) end end) end
        PaintBag(frame)
    end
    -- Our own bag windows
    local ours = CF.Bags
    if ours and ours.EachButton then
        if not hooked.ours then
            hooked.ours = true
            ours.OnDraw(function() if not Off("bags") then CF.Try("upgrade marks", PaintOurs) end end)
        end
        PaintOurs()
    end
    -- EllesmereUI's bags and bank call us for each button they draw.
    local eui = _G.EUI_Bags
    if type(eui) ~= "table" or not (eui.RegisterItemOverlayIcon and eui.UnregisterItemOverlayIcon) then return end
    local on = f.active and f:Opt("bags")
    if on and not hooked.eui then
        hooked.eui = true
        eui.RegisterItemOverlayIcon(OVERLAY, function(button, data)
            local link = data.slot and data.slot ~= 0 and (Link(data.itemLink) or Link(C_Container.GetContainerItemLink(data.bag, data.slot))) or nil
            Paint(button, link, "bags", nil, button._textOverlay or button)
        end)
        if eui.RefreshInventory and eui.IsVisible and eui:IsVisible() and not InCombatLockdown() then eui:RefreshInventory() end
    elseif not on and hooked.eui then
        hooked.eui = nil
        eui.UnregisterItemOverlayIcon(OVERLAY)
    end
end

---------------------------------------------------------------------------
-- Quest rewards, vendors, loot and the game's roll windows
---------------------------------------------------------------------------
local function Rewards()
    local log = QuestInfoFrame and QuestInfoFrame.questLog
    local ask = log and GetQuestLogItemLink or GetQuestItemLink
    if not ask then return end
    for _, frame in pairs({ QuestInfoRewardsFrame, MapQuestInfoRewardsFrame }) do
        local best, most, links = nil, 0, {}
        for _, b in ipairs(frame:IsShown() and frame.RewardButtons or {}) do
            local kind = Plain(b.type)
            if b:IsShown() and b.objectType == "item" and (kind == "choice" or kind == "reward") then
                links[b] = Link(ask(kind, b:GetID()))
                local gain = kind == "choice" and links[b] and X.SlotsOf(links[b]) and Gain(links[b])
                if gain and gain > most then best, most = b, gain end
            end
        end
        for _, b in ipairs(frame.RewardButtons or {}) do Paint(b, links[b], "quests", b.Icon, nil, b == best) end
    end
end

local function Merchant()
    if not (MerchantFrame and MerchantFrame:IsShown()) then return end
    local selling = (MerchantFrame.selectedTab or 1) == 1
    local per = MERCHANT_ITEMS_PER_PAGE or 10
    for i = 1, math.max(per, BUYBACK_ITEMS_PER_PAGE or 12) do
        local b = _G["MerchantItem" .. i .. "ItemButton"]
        if b then
            Paint(b, selling and i <= per and b:IsVisible() and Link(GetMerchantItemLink(((MerchantFrame.page or 1) - 1) * per + i)) or nil, "vendors")
        end
    end
end

local function LootWindow()
    local box = LootFrame and LootFrame:IsShown() and LootFrame.ScrollBox
    if not (box and box.ForEachFrame and GetLootSlotLink) then return end
    box:ForEachFrame(function(row)
        local slot = row.Item and row.GetSlotIndex and Num(row:GetSlotIndex())
        if slot then Paint(row.Item, Link(GetLootSlotLink(slot)), "loot") end
    end)
end

local function RollWindows()
    for i = 1, 4 do
        local g = _G["GroupLootFrame" .. i]
        if g and g.IconFrame then
            Paint(g.IconFrame, g:IsShown() and Num(g.rollID) and GetLootRollItemLink and Link(GetLootRollItemLink(g.rollID)) or nil, "rolls")
        end
    end
end

---------------------------------------------------------------------------
-- Keeping up
---------------------------------------------------------------------------
local function All()
    local f = feature
    CF.Try("upgrade marks", Bags, f)
    for _, fn in ipairs({ Rewards, Merchant, LootWindow, RollWindows }) do CF.Try("upgrade marks", fn) end
    -- EllesmereUI's bags don't have to be drawn again for this.
    for button, e in pairs(marks) do
        if e.link and e.place == "bags" and button:IsVisible() then CF.Try("upgrade marks", Paint, button, e.link, e.place, e.icon, e.over) end
    end
end

-- Several things can ask for it at once, and an item the game is still loading asks again, a few times.
local tries = 0
function Later()
    local f = feature
    if f.soon or tries > 8 then return end
    f.soon, tries = true, tries + 1
    f:After(0.7, function() f.soon = nil; All() end)
end
local function Again(f)
    tries = 0
    if f.again then return end
    f.again = true
    f:After(0.2, function() f.again = nil; All() end)
end
local function After(fn) return function(f) f:After(0, function() tries = 0; fn() end) end end

feature = CF:NewFeature("best", {
    key = "upgradeMarks", page = "upgrades", label = "Upgrades marked",
    tip = "A green arrow on gear that's better for your spec than what you have on, with how much it adds to all you wear. Only what you can use right now. "
        .. "On quest rewards the best choice has the biggest arrow; nothing is ever picked for you.",
    options = {
        { key = "bags", label = "In your bags", default = true },
        { key = "quests", label = "On quest rewards", default = true },
        { key = "vendors", label = "At vendors", default = true },
        { key = "loot", label = "In the loot window", default = true },
        { key = "rolls", label = "On loot rolls", default = true },
        { key = "market", label = "In the Buy tab at the auction house", default = true, tip = "The one of The market." },
        { key = "percent", label = "With the percentage", default = true },
        { key = "least", label = "Only from (%)", kind = "stepper", min = 0, max = 20, step = 1, big = 5, default = 0 },
        { key = "star", label = "A star on what's best in slot or on your list", default = false },
        { key = "sets", label = "An S on what's in a gear set", default = false },
        { key = "corner", label = "Arrow in the", kind = "choice", default = "RIGHT", choices = { { "RIGHT", "Top right" }, { "LEFT", "Top left" } } },
        { key = "size", label = "Size", kind = "stepper", min = 8, max = 24, step = 1, big = 4, default = 12 },
    },
    events = {
        EQUIPMENT_SETS_CHANGED = function(f) inSet = nil; if f:Opt("sets") then Again(f) end end,
        QUEST_COMPLETE = After(Rewards), QUEST_DETAIL = After(Rewards),
        MERCHANT_SHOW = After(Merchant),
        START_LOOT_ROLL = function(f) f:After(0.1, RollWindows) end,
        CANCEL_LOOT_ROLL = function(f) f:After(0.1, RollWindows) end,
        LOOT_OPENED = function(f)
            tries = 0
            if f.looting then return end
            f.looting = true
            -- Its rows change with every scroll, so it's gone over a few times a second while it's open.
            local ticker
            ticker = f:Every(0.25, function()
                if not (LootFrame and LootFrame:IsShown()) then f.looting = nil; ticker:Cancel() return end
                LootWindow()
            end)
            LootWindow()
        end,
        PLAYER_REGEN_ENABLED = Again,
        PLAYER_ENTERING_WORLD = Again,
    },
    Enable = function(f)
        f.soon, f.again, f.looting, f.style = nil, nil, nil, (f.style or 0) + 1
        inSet = nil
        f:Hook(nil, "QuestInfo_Display", function() if f:Opt("quests") then f:After(0, Rewards) end end)
        f:Hook(nil, "MerchantFrame_Update", function() if f:Opt("vendors") then Merchant() end end)
        if not hooked.judge then
            hooked.judge = true
            X.OnJudge(function() if f.active then Again(f) end end)
            W.OnSkinChanged(function() f.style = (f.style or 0) + 1; if f.active then Again(f) end end)
        end
        Again(f)
    end,
    Changed = function(f)
        f.style = f.style + 1
        for _, e in pairs(marks) do if e.mark and Off(e.place) then e.mark:Hide() end end
        Again(f)
        if CF.Market and CF.Market.PanelChanged then CF.Market.PanelChanged() end
    end,
    Disable = function(f)
        f.looting = nil
        Bags(f)
        HideAll()
    end,
})
