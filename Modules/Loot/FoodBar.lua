-- Loot & Bags: the food and drink bar, and what it and restocking know about food,
-- drinks, bandages, potions and healthstones.
--
--   L.FoodFacts(itemID)       { needs, food|water|bandage|health|mana|stone = how much it restores,
--                             conjured, buff } or nil when it isn't one of those
--   L.FoodBest(kind, level)   what the best plain one (bought or cooked) for that level restores
--
-- The list below is made by tools/food_items.py: id:needs:amount and c (conjured), w (gives
-- Well Fed). needs is a level, First Aid skill for bandages.

local _, CF = ...
local L = CF.Loot
local D, Plain = CF.Display, CF.Plain

-- BEGIN FOOD (build 1.60.1.71619)
local ROWS = {
    food = [[
6299:0:38 11109:0:38 278265:0:38 117:0:73 961:0:73 2070:0:73 2679:0:73 2680:0:73w 2681:0:73w 2682:0:73w 2888:0:73w
4536:0:73 4540:0:73 4604:0:73 4656:0:73 5057:0:73 5095:5:73w 5349:0:73c 5472:0:73w 5474:0:73w 5477:0:73w 5525:0:73w
6290:0:73w 6316:5:73w 6458:5:73 6888:0:73w 6890:0:73w 7097:0:73 7806:0:73w 7807:0:73w 7808:0:73w 11584:0:73w
12224:0:73w 16166:0:73 17197:0:73w 17198:0:73w 17344:0:73 19223:0:73 206177:0:73w 250079:0:73w 251917:0:73 252022:0:73
252023:0:73 252028:0:73 263509:5:73w 263512:5:73w 267474:0:73 278119:0:73 278569:0:73 3448:0:283 414:5:295 724:5:295w
733:5:295w 787:0:295w 1082:5:295w 1113:5:295c 1326:0:295 2287:5:295 2683:5:295w 2684:5:295w 2687:5:295w 3220:5:295w
3662:5:295w 3663:0:295w 3726:5:295w 4537:5:295 4541:5:295 4605:5:295 5066:5:295 5476:5:295w 5479:5:295w 5526:5:295w
12213:5:295w 12238:5:295 16167:5:295 17119:5:295 17406:5:295 18633:5:295 19304:5:295 21072:10:295w 250077:5:295w
250080:5:295w 252026:5:295 252029:5:295 252030:5:295 252032:5:295 268912:5:295cw 268913:5:295cw 278117:5:295 422:15:665
1017:15:665w 1114:15:665c 1119:0:665 2685:15:665w 3664:15:665w 3665:15:665w 3666:15:665w 3727:15:665w 3729:15:665w
3770:15:665 4538:15:665 4542:15:665 4592:5:665w 4593:15:665w 4606:15:665 5478:15:665 5480:15:665w 5527:15:665w
5845:15:665 7228:15:665 12209:15:665w 12210:15:665w 12214:15:665w 16170:15:665 19305:15:665 21217:30:665w 248613:15:665
278121:15:665 23176:0:808 1487:25:1054c 1707:25:1054 3728:25:1054w 3771:25:1054 4457:25:1054w 4539:25:1054 4544:25:1054
4594:25:1054w 4607:25:1054 6038:25:1054w 6807:0:1054 8364:25:1054w 8543:25:1054 12215:25:1054w 12216:25:1054w
13755:35:1054 13851:25:1054w 16169:25:1054 17407:25:1054 18632:25:1054 19224:25:1054 20074:25:1054w 250073:25:1054w
250074:25:1054w 250078:25:1054w 260623:25:1054 274971:25:1054w 274976:25:1054w 278118:25:1054 278120:25:1054
232438:35:1338 3927:35:1673 4599:35:1673 4601:35:1673 4602:35:1673 4608:35:1673 6887:35:1673w 8075:35:1673c
8957:45:1673w 9681:35:1673 12212:35:1673w 13546:25:1673 13893:45:1673 13927:35:1673w 13930:35:1673w 13931:35:1673w
16168:35:1673 16766:35:1673w 16971:40:1673w 17222:35:1673w 17408:35:1673 18045:35:1673w 18254:35:1673w 18255:45:1673
18635:35:1673 19306:35:1673 21030:35:1673 21552:35:1673 249796:45:1673 250065:35:1673w 250076:35:1673w 260624:35:1673
260625:35:1673 286152:35:1673w 287973:0:1673w 232436:45:2065 11950:45:2326 13810:45:2326 238637:55:2452w
238638:55:2452w 238639:55:2452w 8076:45:2585c 8932:45:2585 8948:45:2585 8950:45:2585 8952:45:2585 8953:45:2585
11415:45:2585 11444:45:2585 12763:45:2585 13724:45:2585 13928:35:2585w 13929:35:2585w 13932:35:2585w 13933:45:2585w
13934:45:2585w 13935:45:2585w 16171:45:2585 19225:45:2585 20452:45:2585w 21031:45:2585 21033:45:2585 22324:45:2585
23160:45:2585 250066:45:2585w 250067:45:2585w 250068:45:2585w 250069:45:2585w 250070:45:2585w 250071:45:2585w
250072:45:2585w 250075:45:2585w 250081:45:2585w 260627:45:2585 260628:45:2585 267341:55:2585w 278122:45:2585
287963:0:2585 287974:0:2585w 20031:55:3063 21023:45:3063w 22895:55:3825c 19301:51:5302 262433:0:5302]],
    water = [[
159:0:191 5350:0:191c 249865:0:191w 249871:0:191w 252031:0:191 3448:0:283 1179:5:546 2288:5:546c 17404:5:546
249866:5:546w 249872:5:546w 252027:5:546 1205:15:1046 2136:15:1046c 9451:15:1046 19299:15:1046 249867:15:1046w
249873:15:1046w 23176:0:1514 1708:25:1679 3772:25:1679c 4791:25:1679 10841:25:1679w 249868:25:1679w 249874:25:1679w
1645:35:2394 8077:35:2394c 19300:35:2394 249869:35:2394w 249875:35:2394w 8078:45:3525c 8766:45:3525 23161:45:3525
249870:45:3525w 249876:45:3525w 287964:0:3525 8079:55:5048c 18300:55:5048 13724:45:5302 13813:45:5302 19301:51:5302
19318:55:5302 20031:55:5302 262433:0:5302 231778:55:6133c]],
    bandage = [[
1251:1:84 2581:20:144 3530:50:203 3531:75:378 6450:100:504 6451:125:800 8544:150:1000 8545:175:1384 14529:200:1704
14530:225:2504 23684:225:3130 232433:300:3400]],
    health = [[
118:0:100 287966:0:100 858:3:200 287967:0:200 929:12:400 1710:21:650 287977:0:650 3928:35:1000 11951:45:1000
18839:35:1000 288896:0:1000 13446:45:1750 23579:45:1750]],
    mana = [[
2455:5:160 3087:0:160 287968:0:160 1072:0:320 3385:14:320 287969:0:320 3827:22:520 5513:38:600c 6149:31:800
8007:48:850c 8008:58:1100c 13443:41:1200 18841:41:1200 288897:0:1200 13444:49:1800 23578:49:1800]],
    stone = [[
268881:0:100c 19004:0:138c 5512:0:150c 19005:0:150c 268882:3:200c 19006:12:344c 5511:12:375c 19007:12:375c
268883:12:400c 19008:24:688c 5509:24:750c 19009:24:750c 19010:36:1100c 5510:36:1200c 19011:36:1200c 19012:48:1650c
9421:48:1800c 19013:48:1800c]],
}
-- END FOOD

local facts
local function Facts()
    if facts then return facts end
    facts = {}
    for kind, rows in pairs(ROWS) do
        for id, needs, amount, flags in rows:gmatch("(%d+):(%d+):(%d+)(%a*)") do
            id = tonumber(id)
            local x = facts[id] or { needs = tonumber(needs), conjured = flags:find("c") ~= nil, buff = flags:find("w") ~= nil }
            x[kind] = tonumber(amount)
            facts[id] = x
        end
    end
    return facts
end

function L.FoodFacts(id) return Facts()[id] end

-- 0 below the first level that has one. Things that are food and drink at once, and the few strong ones
-- that need no level, restore far more than is usual, so they don't set the bar.
function L.FoodBest(kind, level)
    local best = 0
    for _, x in pairs(Facts()) do
        if x[kind] and x.needs > 0 and x.needs <= level and not x.conjured and not x.buff and not (x.food and x.water) then best = math.max(best, x[kind]) end
    end
    return best
end

---------------------------------------------------------------------------
-- What each button uses
---------------------------------------------------------------------------
local FIRST_AID = { [129] = true, [2942] = true }
local KINDS = {
    { "food", "Food", "INV_Misc_Food_11" }, { "water", "Drink", "INV_Drink_07" }, { "bandage", "Bandage", "INV_Misc_Bandage_12" },
    { "health", "Healing potion", "INV_Potion_54" }, { "mana", "Mana potion", "INV_Potion_76" }, { "stone", "Healthstone", "INV_Stone_04" },
}

local function FirstAid()
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local ids = { GetProfessions() }
    for i = 1, 6 do
        if ids[i] then
            local _, _, rank, _, _, _, line = GetProfessionInfo(ids[i])
            if FIRST_AID[Plain(line) or 0] then return Plain(rank) end
        end
    end
end

L.FirstAid = FirstAid        -- your skill, or nil when it isn't known

-- The one to use from your bags: conjured before the rest, as long as it's at least half as
-- good, then whatever restores the most.
local function PickItems(f)
    local level, skill = Plain(UnitLevel("player")) or 1, FirstAid()
    local best, conjured = {}, {}
    L.EachStack(function(info)
        local id = info.itemID
        local x = L.FoodFacts(id)
        if not x or (x.buff and not f:Opt("buffs")) then return end
        if x.bandage then
            if skill and x.needs > skill then return end
        elseif x.needs > level then
            return
        end
        if C_PlayerInfo and C_PlayerInfo.CanUseItem and Plain(C_PlayerInfo.CanUseItem(id)) == false then return end
        for _, k in ipairs(KINDS) do
            local kind = k[1]
            local amount = x[kind]
            if amount then
                local list = x.conjured and conjured or best
                local old = list[kind]
                if not old or amount > old.amount or (amount == old.amount and id < old.id) then list[kind] = { id = id, amount = amount } end
            end
        end
    end)
    local out = {}
    for _, k in ipairs(KINDS) do
        local c, b = conjured[k[1]], best[k[1]]
        local x = c and (not b or c.amount * 2 >= b.amount) and c or b
        out[k[1]] = x and x.id or nil
    end
    return out
end

---------------------------------------------------------------------------
-- The bar. Its buttons are secure: what they use, and which of them there are, is only
-- changed out of combat. In a fight just the counts and cooldowns move.
---------------------------------------------------------------------------
local GAP = 3
local bar, feature
local buttons = {}
local previewing = false

local function Tip(b)
    if not GameTooltip then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP")
    if b.item and GameTooltip.SetItemByID then GameTooltip:SetItemByID(b.item) else GameTooltip:SetText(b.label, 1, 1, 1) end
    if not b.item then
        GameTooltip:AddLine("Nothing for this in your bags.", 0.7, 0.7, 0.7)
    elseif b.kind == "bandage" then
        GameTooltip:AddLine("Click: on yourself. Right-click: on your target.", 0.4, 0.8, 1)
    end
    GameTooltip:Show()
end

local function MakeBar()
    bar = CreateFrame("Frame", "ConvrgeForeverFoodBar", UIParent)
    bar:SetFrameStrata("LOW")
    bar:SetClampedToScreen(true)
    bar:SetSize(32, 32)
    bar:Hide()
    for i, k in ipairs(KINDS) do
        local b = CreateFrame("Button", "ConvrgeForeverFoodBar" .. k[1], bar, "SecureActionButtonTemplate")
        b.kind, b.label, b.fallback = k[1], k[2], "Interface\\Icons\\" .. k[3]
        b:RegisterForClicks("AnyUp", "AnyDown")
        b:SetAttribute("type", "item")
        if b.kind == "bandage" then b:SetAttribute("unit1", "player") end
        b.icon = D.Icon(b)
        b.icon:SetPoint("CENTER")
        b:SetScript("OnEnter", Tip)
        b:SetScript("OnLeave", GameTooltip_Hide)
        b:Hide()
        buttons[i] = b
    end
end

-- Counts and cooldowns: fine at any time.
local function Update()
    for _, b in ipairs(buttons) do
        if b.item then
            local n = Plain(C_Item.GetItemCount(b.item))
            b.icon.count:SetText(n and (n > 0 and tostring(n) or "0") or "")
            b.icon.tex:SetDesaturated(n == 0)
            local start, duration = 0, 0
            if C_Container.GetItemCooldown then start, duration = C_Container.GetItemCooldown(b.item)
            elseif C_Item.GetItemCooldown then start, duration = C_Item.GetItemCooldown(b.item) end
            if start and duration then b.icon:SetCooldown(start, duration) end
        else
            b.icon.count:SetText("")
            b.icon.tex:SetDesaturated(true)
            b.icon:SetCooldown(0, 0)
        end
    end
end

-- Everything else. Only runs out of combat.
local function Apply()
    if not bar then return end
    local f, picks = feature, feature.active and PickItems(feature) or {}
    local size, down, n = f:Opt("size") or 32, f:Opt("direction") == "DOWN", 0
    for _, b in ipairs(buttons) do
        local on = f.active and f:Opt(b.kind)
        local item = on and picks[b.kind] or nil
        b.item = item
        b:SetAttribute("item", item and "item:" .. item or nil)
        b.icon:SetIcon(item and Plain(C_Item.GetItemIconByID(item)) or b.fallback)
        local show = on and (item or previewing or not f:Opt("hideEmpty"))
        b:SetShown(show and true or false)
        if show then
            b:SetSize(size, size)
            b.icon:Style(size)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", bar, "TOPLEFT", down and 0 or n * (size + GAP), down and -n * (size + GAP) or 0)
            n = n + 1
        end
    end
    local long = math.max(size, n * (size + GAP) - GAP)
    bar:SetSize(down and size or long, down and long or size)
    if n > 0 and f:Opt("combat") == "OUT" and not previewing then
        RegisterStateDriver(bar, "visibility", "[combat] hide; show")
        bar:Show()
    else
        UnregisterStateDriver(bar, "visibility")
        bar:SetShown(n > 0)
    end
    Update()
end
local function Refresh() CF.AfterCombat("loot.foodbar", Apply) end

local function Soon(f)
    if f.soon then return end
    f.soon = true
    f:After(0.3, function() f.soon = nil; Update(); Refresh() end)
end

local options = {}
for _, k in ipairs(KINDS) do options[#options + 1] = { key = k[1], label = k[2], default = true } end
for _, o in ipairs({
    { key = "buffs", label = "Use food that gives Well Fed too", default = false, tip = "Off, your buff food is left for when you want it." },
    { key = "hideEmpty", label = "Leave out what you don't have", default = true },
    { key = "direction", label = "Direction", kind = "choice", choices = { { "RIGHT", "Across" }, { "DOWN", "Down" } }, default = "RIGHT" },
    { key = "size", label = "Size", kind = "stepper", min = 18, max = 64, step = 1, big = 4, default = 32 },
    { key = "combat", label = "Show it", kind = "choice", choices = { { "ALWAYS", "Always" }, { "OUT", "Out of combat" } }, default = "ALWAYS" },
    { kind = "note", label = "Keys: the game's key bindings, under AddOns. Move the bar with /cf move." },
}) do options[#options + 1] = o end

feature = CF:NewFeature("loot", {
    key = "foodBar", label = "Food and drink bar", page = "reminders",
    tip = "Buttons for the best food, drink, bandage, potions and healthstone in your bags, conjured ones first. What a button uses never "
        .. "changes during a fight.",
    options = options,
    events = {
        BAG_UPDATE_DELAYED = Soon, PLAYER_LEVEL_UP = Soon, SKILL_LINES_CHANGED = Soon, PLAYER_ENTERING_WORLD = Soon,
        BAG_UPDATE_COOLDOWN = Update,
    },
    Enable = function(f)
        f.soon = nil
        CF.AfterCombat("loot.foodbar", function()
            if not f.active then return end
            if not bar then
                MakeBar()
                CF.Layout.Register("loot.foodbar", {
                    frame = bar, label = "Food and drink bar", default = { "BOTTOM", "BOTTOM", 0, 190 }, place = true, fixedSize = true,
                    active = function() return f.active end,
                    preview = function(on) previewing = on; Refresh() end,
                })
            end
            Apply()
        end)
    end,
    Changed = Refresh,
    Disable = Refresh,
})

for _, k in ipairs(KINDS) do
    _G["BINDING_NAME_CLICK ConvrgeForeverFoodBar" .. k[1] .. ":LeftButton"] = "Food bar: " .. k[2]:lower()
end
