-- Journal: where an item drops, on its tooltip, and what a boss has for you, in a small panel at the cursor.
-- What drops where is Best's (X.Sources), turned round by J.Loot in Dungeons.lua.
--
--   J.ShowBossLoot(boss, instance)   the panel; false when there's nothing to show
--   J.BossLootPanel()                for tests

local _, CF = ...
local J, X, W, Plain = CF.Journal, CF.Best, CF.W, CF.Plain
local M = CF.modules.journal

local function Num(v) v = Plain(v); return type(v) == "number" and v or nil end
local function Text(v) v = Plain(v); return type(v) == "string" and v ~= "" and v or nil end

---------------------------------------------------------------------------
-- On an item's tooltip
---------------------------------------------------------------------------
local sources
function J.DropText(s)
    if s.kind ~= "boss" then return X.SourceText(s) end
    local where = s.where and s.where ~= "" and (" (%s)"):format(s.where) or ""
    return ("Drops from %s%s%s%s"):format(s.name, where, s.chance and (", %s%%"):format(s.chance) or s.seen and (", seen %d time%s"):format(s.seen, s.seen == 1 and "" or "s") or "",
        s.classic and " *" or "")
end

local drawn = setmetatable({}, { __mode = "k" })
local function OnItem(tt, data)
    local f = sources
    if not f.active or tt == ShoppingTooltip1 or tt == ShoppingTooltip2 or tt == ItemRefShoppingTooltip1 or tt == ItemRefShoppingTooltip2 then return end
    local id = Num(data.id)
    if not id or drawn[tt] == id or not X.SlotsOf(id) then return end       -- some tooltips are run twice for one item
    if drawn[tt] == nil then tt:HookScript("OnTooltipCleared", function(self) drawn[self] = 0 end) end
    drawn[tt] = id
    local list = {}
    for _, s in ipairs(X.Sources(id)) do
        if s.kind == "boss" or s.kind == "trash" or f:Opt("all") then list[#list + 1] = s end
    end
    if #list == 0 then return end
    CF.Tips.Details(f, tt, "where it's from", function(to)
        local most = f:Opt("most")
        for n = 1, math.min(#list, most) do to:AddLine(J.DropText(list[n]), 0.6, 0.8, 1, true) end
        if #list > most then to:AddLine(("and %d more"):format(#list - most), 0.6, 0.6, 0.6) end
    end)
end

local hooked
sources = CF:NewFeature("journal", {
    key = "itemSources", label = "Where it drops, on tooltips", page = "dungeons", group = "On tooltips and at bosses",
    tip = "A line on a piece of gear's tooltip with the boss, the dungeon and the chance. * is only known from WoW Classic.",
    options = {
        { key = "show", label = "Show", kind = "choice", default = "ALWAYS", choices = CF.Tips.SHOW },
        { key = "hint", label = "Mention the key on tooltips", default = false, when = function(f) return f:Opt("show") ~= "ALWAYS" end },
        { key = "all", label = "Quests, vendors, reputations and crafts too", default = true },
        { key = "most", label = "Places at most", kind = "stepper", min = 1, max = 4, step = 1, default = 2 },
    },
    Enable = function()
        if not hooked then hooked = true; CF.Tips.On("Item", OnItem) end
    end,
})

---------------------------------------------------------------------------
-- What a boss has for you
---------------------------------------------------------------------------
local feature
local panel
local ROW, WIDE = 20, 330

local function BossOf(unit)
    if not Plain(UnitExists(unit)) or Plain(UnitIsPlayer(unit)) or UnitIsDead and Plain(UnitIsDead(unit)) then return nil end
    local id = CF.Tips.NpcID(UnitGUID(unit))
    if id then
        local boss, i = J.Boss("npc:" .. id)
        if boss then return boss, i end
    end
    local name = Text((UnitName(unit)))
    if name then return J.Boss(name) end
end

local function Row(n)
    local r = panel.rows[n]
    if r then return r end
    r = CreateFrame("Button", nil, panel)
    r:SetHeight(ROW)
    r:SetPoint("TOPLEFT", 6, -26 - (n - 1) * ROW)
    r:SetPoint("TOPRIGHT", -6, -26 - (n - 1) * ROW)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(ROW - 4, ROW - 4)
    r.icon:SetPoint("LEFT")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.worth = W.Text(r, 11)
    r.worth:SetPoint("RIGHT")
    r.worth:SetJustifyH("RIGHT")
    r.name = W.Text(r, 12)
    r.name:SetPoint("LEFT", ROW, 0)
    r.name:SetWidth(WIDE - 120)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if not self.id then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.id)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", GameTooltip_Hide)
    r:SetScript("OnClick", function() panel:Hide() end)
    panel.rows[n] = r
    return r
end

local function Make()
    panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetSize(WIDE, 60)
    panel:Hide()
    W.Flat(panel, 0.067, 0.067, 0.067, 0.95, 0.25, 0.25, 0.25, 1)
    panel.rows = {}
    panel.title = W.AccentText(panel, 12)
    panel.title:SetPoint("TOPLEFT", 6, -7)
    panel.note = W.Text(panel, 10, 0.6, 0.6, 0.6)
    panel.note:SetPoint("BOTTOMLEFT", 6, 6)
    panel:SetScript("OnMouseUp", panel.Hide)
    -- Shown by the mouse: gone when the mouse is
    panel:SetScript("OnUpdate", function(self, elapsed)
        if not self.hover then return end
        self.wait = (self.wait or 0) - elapsed
        if self.wait > 0 then return end
        self.wait = 0.2
        if BossOf("mouseover") ~= self.boss then self:Hide() end
    end)
end

local function Items(boss, i)
    local loot = J.Loot(i)
    local out = {}
    for _, row in ipairs(loot and loot[boss.name] or {}) do
        local g = J.LootWorth(row.id)
        if not feature:Opt("mine") or not g or not g.own and (not g.why or g.late) then
            out[#out + 1] = { id = row.id, chance = row.chance, want = g and g.want and 1 or 0, p = g and g.percent or -1000 }
        end
    end
    table.sort(out, function(a, b)
        if a.want ~= b.want then return a.want > b.want end
        if a.p ~= b.p then return a.p > b.p end
        return a.id < b.id
    end)
    return out, loot
end

local function Fill()
    local boss, i = panel.boss, panel.place
    local list, loot = Items(boss, i)
    local n = math.min(#list, feature:Opt("most"))
    for k = 1, n do
        local r, e = Row(k), list[k]
        local it = X.Describe(e.id)
        local c = it and it.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[it.quality]
        local name = it and it.name or Text(C_Item.GetItemNameByID(e.id)) or "Item " .. e.id
        r.id = e.id
        r.icon:SetTexture(Plain(C_Item.GetItemIconByID(e.id)) or 134400)
        r.name:SetText(c and c.hex and c.hex .. name .. "|r" or name)
        r.worth:SetText(J.WorthText(e.id) .. (e.chance and W.C(W.GREY, "  " .. e.chance .. "%") or ""))
        r:EnableMouse(not panel.hover)
        r:Show()
    end
    for k = n + 1, #panel.rows do panel.rows[k]:Hide() end
    local _, all = J.Kills(boss.name)
    panel.title:SetText(boss.name .. (all > 0 and W.C(W.GREY, ("  killed %d"):format(all)) or ""))
    panel.note:SetText(not loot and "One moment..." or #list > n and ("and %d more"):format(#list - n)
        or n == 0 and (loot[boss.name] and "Nothing for you that you don't have" or "Nobody has told us what it drops yet") or i.name)
    panel:SetHeight(46 + n * ROW)
end

function J.ShowBossLoot(boss, i, hover)
    if not (feature.active and boss and i) then return false end
    if not panel then Make() end
    local fresh = panel.boss ~= boss or not panel:IsShown()
    panel.boss, panel.place, panel.hover, panel.wait = boss, i, hover, 0.2
    panel:EnableMouse(not hover)
    if fresh then
        local x, y = GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        panel:ClearAllPoints()
        panel:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", (Num(x) or 0) / s + 18, (Num(y) or 0) / s + 12)
    end
    Fill()
    panel:Show()
    local function Again() if panel.boss == boss and panel:IsShown() then Fill() end end
    J.WarmLoot(function()
        local ids = {}
        local loot = J.Loot(i)
        for _, row in ipairs(loot and loot[boss.name] or {}) do ids[#ids + 1] = row.id end
        if not J.JudgeLoot("journal.boss", ids, Again) then Again() end
    end)
    return true
end
function J.BossLootPanel() return panel end

local engaged           -- the encounter you were last in
local function Look(f, unit, hover)
    if f:Opt("when") ~= (hover and "HOVER" or "TARGET") then return end
    local boss, i = BossOf(unit)
    if boss and not InCombatLockdown() then J.ShowBossLoot(boss, i, hover)
    elseif panel and not panel.byKey and not hover then panel:Hide() end
end
local function ByKey()
    if not feature.active then return end
    if panel and panel:IsShown() then panel:Hide() return end
    local boss, i = BossOf("target")
    if not boss then boss, i = BossOf("mouseover") end
    if not boss and engaged and Plain((IsInInstance())) then boss, i = J.Boss(engaged) end
    if boss then
        J.ShowBossLoot(boss, i)
        panel.byKey = true
    else CF.Print("target a dungeon or raid boss first, or put the mouse on one.", "Boss loot") end
end

local key = CreateFrame("Button", "ConvrgeForeverBossLoot", UIParent)
key:SetSize(1, 1)
key:EnableMouse(false)
key:SetScript("OnClick", ByKey)
_G["BINDING_NAME_CLICK ConvrgeForeverBossLoot:LeftButton"] = "Show what a boss has for you"

feature = CF:NewFeature("journal", {
    key = "bossLoot", label = "What a boss has for you", page = "dungeons", group = "On tooltips and at bosses",
    tip = "A small panel at the cursor with a boss's loot, what would help you most first. It never opens by itself in combat; the key binding "
        .. "(for your target, the boss under the mouse, or the one you last fought) always works. A click closes it. "
        .. "Where the game hides who a creature is, only the key can do something.",
    options = {
        { key = "when", label = "Show", kind = "choice", default = "TARGET", choices = { { "TARGET", "When targeted" }, { "HOVER", "Under the mouse" }, { "KEY", "Only by the key" } } },
        { key = "mine", label = "Only what I can use and don't have", default = true },
        { key = "most", label = "Items at most", kind = "stepper", min = 3, max = 20, step = 1, big = 5, default = 8 },
    },
    events = {
        PLAYER_TARGET_CHANGED = function(f)
            if panel then panel.byKey = nil end
            Look(f, "target")
        end,
        UPDATE_MOUSEOVER_UNIT = function(f) Look(f, "mouseover", true) end,
        PLAYER_REGEN_DISABLED = function() if panel then panel:Hide() end end,
        ENCOUNTER_START = function(_, id) engaged = Num(id) end,
        PLAYER_ENTERING_WORLD = function() engaged = nil end,
    },
    Enable = function(f) f:After(5, function() J.WarmLoot() end) end,
    Changed = function() if panel and panel:IsShown() then Fill() end end,
    Disable = function() if panel then panel:Hide() end end,
})
