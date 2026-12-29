-- Consumes module: a raid kit per character.
--   * Kit: the consumables your spec brings to a raid, copied from a default
--     list in Data.lua (CF.CONSUMES) and editable per character: how many to
--     carry, add or remove items. Each row shows bags, bank/alts and status:
--     buff up (with time left), weapon enchant on, or stock short.
--   * Raid extras: a short list per raid (Onyxia: fire protection...), picked
--     by the raid you're in or chosen by hand.
--   * Shopping: what's short after bags, bank and (optionally) alts, with
--     auction house prices fetched on a click while the auction house is open.
--   * Ready check: prints the buffs and weapon enchants you're missing.
--
-- Data is keyed by item ID; names always come from the client.
--
-- Secret values: buffs are read only out of combat and while no addon
-- restriction is active. Otherwise a buff's status is "unknown" (shown as ?),
-- never "missing". In combat events only queue a refresh. Item counts come
-- from C_Item.GetItemCount and, for alts, Stash's read-only exports; this
-- module never scans inventories itself.

local _, CF = ...
local W = CF.W
local D = CF.CONSUMES
local C, GREEN, YELLOW, RED, GREY = W.C, W.GREEN, W.YELLOW, W.RED, W.GREY

local M = CF:NewModule("consumes", {
    title = "Consumables",
    short = "A raid kit per spec, buffs and a shopping list",
    description = "A raid kit per spec: what to bring, what's in your bags and bank, which buffs are up, and a shopping list priced at the auction house.",
    defaults = {
        readyCheck = true,     -- print missing buffs on a ready check
        countAlts = false,     -- alts' bags and banks (from Stash) count toward the shopping list
        tooltip = true,        -- "Raid kit: carry N" line in item tooltips
        prices = {},           -- [itemID] = { unit = copper, t = time() }
    },
    charDefaults = {
        -- kit = { preset = key, items = { { ids = { itemID, ... }, want = n, slot = "mh"|"oh"? }, ... },
        --         version = D.VERSION it was copied at, edited = true once the player changes it,
        --         shared = true while it's as somebody shared it (Share.lua) }
        raidKits = {},         -- [raid key] = { items = { ... } } (copied from D.RAIDS on first use)
        raid = "auto",         -- "auto", "none" or a raid key
    },
})

local db, charDB
local playerClass

local function Print(msg) CF.Print(msg, "Consumables") end
local Secret = CF.IsSecret

local GetItemCount = (C_Item and C_Item.GetItemCount) or _G.GetItemCount

---------------------------------------------------------------------------
-- Catalogue helpers
---------------------------------------------------------------------------
local CAT_ORDER = {}
for i, c in ipairs(D.CATS) do CAT_ORDER[c.key] = i end
local CAT_LABEL = {}
for _, c in ipairs(D.CATS) do CAT_LABEL[c.key] = c.label end

local function Info(id) return D.ITEMS[id] or {} end

-- The category of an entry: its first item's.
local function EntryCat(e) return Info(e.ids[1]).cat or "other" end

-- "aura" if any item in the entry leaves a buff (food counts: its Well Fed
-- buff is found by name), "weapon" if any leaves a weapon enchant, else
-- "stock" (only counted).
local function EntryKind(e)
    for _, id in ipairs(e.ids) do
        local i = Info(id)
        if i.aura or i.wellFed then return "aura" end
        if i.enchant then return "weapon" end
    end
    return "stock"
end

local function EntryAuras(e)
    local t = {}
    for _, id in ipairs(e.ids) do
        for _, s in ipairs(Info(id).aura or {}) do t[#t + 1] = s end
    end
    return t
end

local function EntryEnchants(e)
    local t = {}
    for _, id in ipairs(e.ids) do
        for _, x in ipairs(Info(id).enchant or {}) do t[x] = true end
    end
    return t
end

local function CopyEntries(list)
    local out = {}
    for _, e in ipairs(list or {}) do
        local ids = {}
        for k, id in ipairs(e.ids) do ids[k] = id end
        out[#out + 1] = { ids = ids, want = e.want or 1, slot = e.slot }
    end
    return out
end

---------------------------------------------------------------------------
-- Item names (loaded on demand)
---------------------------------------------------------------------------
local requested = {}
local function LoadItem(id)
    if requested[id] then return end
    requested[id] = true
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
end

local function ItemLabel(id)
    if not (C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) then LoadItem(id) end
    return W.ItemName(id)
end

---------------------------------------------------------------------------
-- Spec, preset and raid
---------------------------------------------------------------------------
local function Presets() return D.PRESETS[playerClass] or {} end

local function PresetByKey(key)
    for _, p in ipairs(Presets()) do
        if p.key == key then return p end
    end
end

-- The player's spec as (index, name, role). Any part may be nil: the spec API
-- may be missing or say nothing for a low level character.
local function PlayerSpec()
    local getSpec = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or _G.GetSpecialization
    local getInfo = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) or _G.GetSpecializationInfo
    if not getSpec then return end
    local ok, index = pcall(getSpec)
    if not ok or type(index) ~= "number" or Secret(index) then return end
    if not getInfo then return index end
    local ok2, _, name, _, _, role = pcall(getInfo, index)
    if not ok2 or Secret(name) then return index end
    return index, name, role
end

-- Default preset: one that names the spec (with the same role first, so a
-- Feral tank gets the bear list), else one listing its tree index, else the
-- first with the same role, else the class's first.
local function DefaultPreset()
    local list = Presets()
    local index, name, role = PlayerSpec()
    if name then
        local byName
        for _, p in ipairs(list) do
            for _, n in ipairs(p.match or {}) do
                if n == name then
                    if not role or p.role == role then return p end
                    byName = byName or p
                end
            end
        end
        if byName then return byName end
    end
    if index then
        for _, p in ipairs(list) do
            for _, i in ipairs(p.specs or {}) do
                if i == index then return p end
            end
        end
    end
    if role then
        for _, p in ipairs(list) do
            if p.role == role then return p end
        end
    end
    return list[1]
end

local function UsePreset(p)
    if not p then return end
    charDB.kit = { preset = p.key, items = CopyEntries(p.items), version = D.VERSION }
end

-- The player changed this list: if it's the kit, later default updates leave it alone.
local function Edited(list)
    if charDB.kit and list == charDB.kit.items then charDB.kit.edited, charDB.kit.shared = true, nil end
end

-- The defaults changed since this kit was copied (see D.VERSION): an untouched
-- kit takes the new list, an edited one (or one from before kits had versions)
-- is kept and the player is told once.
local function UpdateKit()
    local kit = charDB.kit
    if not kit or (kit.version or 0) >= (D.VERSION or 0) then return end
    local p = PresetByKey(kit.preset)
    if not p then return end
    if kit.version and not kit.edited then
        UsePreset(p)
        Print("your " .. p.name .. " raid kit now has the latest guide picks.")
    else
        kit.version = D.VERSION
        Print("the default " .. p.name .. " raid kit was updated from the class guides. "
            .. "Your kit is unchanged: use Reset to default on the Consumables page (or /cf consumes reset) to take the new list.")
    end
end

local function Kit()
    if not charDB.kit then UsePreset(DefaultPreset()) end
    return charDB.kit
end

local RAID_BY_KEY = {}
for _, r in ipairs(D.RAIDS) do RAID_BY_KEY[r.key] = r end

-- The raid you're standing in, if it's one we know.
local function DetectRaid()
    local name, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    if instanceType ~= "raid" then return end
    for _, r in ipairs(D.RAIDS) do
        if (r.instanceID and r.instanceID == instanceID) then return r end
    end
    if name and not Secret(name) then
        for _, r in ipairs(D.RAIDS) do
            for _, n in ipairs(r.names or {}) do
                if n == name then return r end
            end
        end
    end
end

-- The raid whose extras to show: chosen by hand, or detected with "auto".
local function CurrentRaid()
    local choice = charDB.raid
    if choice == "none" then return end
    if choice and choice ~= "auto" then return RAID_BY_KEY[choice] end
    return DetectRaid()
end

local function RaidKit(r)
    if not r then return end
    local k = charDB.raidKits[r.key]
    if not k then
        k = { items = CopyEntries(r.items) }
        charDB.raidKits[r.key] = k
    end
    return k
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------
local AurasReadable = CF.AurasReadable   -- anything it says no to is "unknown", never "missing"

local function AuraResult(a)
    local exp = a.expirationTime
    if Secret(exp) then return "on" end
    if exp and exp > 0 then return "on", exp - GetTime() end
    return "on"
end

-- Forever's food buffs have new spell IDs per stat that aren't all known, so
-- food is matched by the buff's name. The name comes from a Classic Well Fed
-- spell so it follows the client's language.
local wellFedName
local function WellFedName()
    if not wellFedName then
        local get = C_Spell and C_Spell.GetSpellName
        wellFedName = (get and get(D.WELL_FED_SPELL)) or "Well Fed"
    end
    return wellFedName
end

local function WellFedStatus()
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not get then return "unknown" end
    local want = WellFedName()
    for i = 1, 40 do
        local ok, a = pcall(get, "player", i, "HELPFUL")
        if not ok then return "unknown" end
        if not a then break end
        local name = a.name
        if Secret(name) then return "unknown" end
        if name == want then return AuraResult(a) end
    end
    return "off"
end

-- Buff status for a list of aura spell IDs (or Well Fed when wellFed is set):
-- "on", remaining seconds (nil = no expiry) | "off" | "unknown".
local function AuraStatus(spells, wellFed)
    if not AurasReadable() then return "unknown" end
    local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if not get then return "unknown" end
    for _, sid in ipairs(spells) do
        local ok, a = pcall(get, sid)
        if not ok then return "unknown" end
        if a then return AuraResult(a) end
        if M.SecretAura and M.SecretAura(sid) then return "unknown" end      -- this one is hidden by itself
    end
    if wellFed then return WellFedStatus() end
    return "off"
end

local function EntryWellFed(e)
    for _, id in ipairs(e.ids) do
        if Info(id).wellFed then return true end
    end
end

-- Temporary weapon enchants: { mh = { [enchantID] = secondsLeft }, oh = {...} }
local function WeaponEnchants()
    local out = { mh = {}, oh = {} }
    local CI = C_Item
    if CI and CI.GetWeaponEnchantInfo and Enum.WeaponSlot then
        for key, slot in pairs({ mh = Enum.WeaponSlot.MainHand, oh = Enum.WeaponSlot.OffHand }) do
            if slot then
                local ok, list = pcall(CI.GetWeaponEnchantInfo, slot)
                if ok and type(list) == "table" then
                    for _, e in ipairs(list) do
                        if e.hasEnchant and e.enchantID and not Secret(e.enchantID) then
                            local left = e.timeLeft
                            out[key][e.enchantID] = (left and not Secret(left)) and left / 1000 or true
                        end
                    end
                end
            end
        end
        return out
    end
    if _G.GetWeaponEnchantInfo then
        local hasMH, mhLeft, _, mhID, hasOH, ohLeft, _, ohID = _G.GetWeaponEnchantInfo()
        if hasMH and mhID then out.mh[mhID] = (mhLeft or 0) / 1000 end
        if hasOH and ohID then out.oh[ohID] = (ohLeft or 0) / 1000 end
    end
    return out
end

-- Counts for an entry: bags, bank (this character), alts (Stash).
local function Counts(e)
    local bags, bank, alts = 0, 0, 0
    for _, id in ipairs(e.ids) do
        local b = GetItemCount(id) or 0
        local all = GetItemCount(id, true) or b
        bags = bags + b
        bank = bank + math.max(0, all - b)
    end
    local S = CF.modules.stash
    if S and S.running and S.ForEachChar then
        local me = S.Current and S.Current()
        S.ForEachChar(function(_, _, _, d)
            if d ~= me then
                for _, id in ipairs(e.ids) do
                    alts = alts + (d.bags and d.bags[id] or 0) + (d.bank and d.bank[id] or 0)
                end
            end
        end)
        local wb = S.Warband and S.Warband()
        if wb then
            for _, id in ipairs(e.ids) do alts = alts + (wb[id] or 0) end
        end
    end
    return bags, bank, alts
end

-- The item to show for an entry: the one you have most of, else the first.
local function ShownItem(e)
    local best, n = e.ids[1], 0
    for _, id in ipairs(e.ids) do
        local c = GetItemCount(id, true) or 0
        if c > n then best, n = id, c end
    end
    return best
end

---------------------------------------------------------------------------
-- State: computed out of combat, kept through combat
---------------------------------------------------------------------------
local state = { rows = {} }
local snap = setmetatable({}, { __mode = "k" })   -- [entry] = { aura, left, at }: last readable buff status

local function EntryState(e, enchants, readable)
    local s = { entry = e, kind = EntryKind(e), cat = EntryCat(e), item = ShownItem(e) }
    s.bags, s.bank, s.alts = Counts(e)
    if s.kind == "aura" then
        if readable then
            s.aura, s.left = AuraStatus(EntryAuras(e), EntryWellFed(e))
            snap[e] = { aura = s.aura, left = s.left, at = GetTime() }
        else
            -- Can't read buffs now: show the last snapshot, counted down.
            -- Past its time it may have been renewed unseen, so that's unknown too.
            local old = snap[e]
            if old and old.aura == "on" then
                s.aura, s.left, s.stale = "on", old.left and (old.left - (GetTime() - old.at)), true
                if s.left and s.left <= 0 then s.aura, s.left = "unknown", nil end
            else
                s.aura = "unknown"
            end
        end
    elseif s.kind == "weapon" then
        local want, slot = EntryEnchants(e), enchants[e.slot or "mh"]
        s.aura = "off"
        for id, left in pairs(slot) do
            if want[id] then
                s.aura = "on"
                s.left = type(left) == "number" and left or nil
                break
            end
        end
    end
    return s
end

local function Compute()
    local readable = AurasReadable()
    local enchants = WeaponEnchants()
    local rows = {}
    local function Add(list, tag)
        for _, e in ipairs(list) do
            local s = EntryState(e, enchants, readable)
            s.tag = tag
            rows[#rows + 1] = s
        end
    end
    Add(Kit().items, "kit")
    local r = CurrentRaid()
    if r then Add(RaidKit(r).items, "raid") end
    state.rows, state.raid = rows, r
    return true
end

---------------------------------------------------------------------------
-- Refresh scheduling
---------------------------------------------------------------------------
local page, shopPage
local timerQueued, pending = false, false

local function Redraw()
    if (page and page:IsVisible()) or (shopPage and shopPage:IsVisible()) then CF.RefreshCurrent() end
end

local watchers = {}
local function RefreshNow()
    timerQueued = false
    Compute()
    Redraw()
    for _, fn in ipairs(watchers) do CF.Try("raid kit", fn) end
end

local function QueueRefresh()
    if InCombatLockdown() then pending = true return end
    if timerQueued then return end
    timerQueued = true
    C_Timer.After(0.5, RefreshNow)
end
M.QueueRefresh = QueueRefresh

---------------------------------------------------------------------------
-- Status text
---------------------------------------------------------------------------
local function Duration(sec)
    if not sec then return "" end
    if sec >= 3600 then return ("%dh"):format(math.floor(sec / 3600)) end
    if sec >= 60 then return ("%dm"):format(math.floor(sec / 60)) end
    return ("%ds"):format(math.max(0, math.floor(sec)))
end

local function StatusText(s)
    local want = s.entry.want or 0
    if s.kind == "aura" or s.kind == "weapon" then
        if s.aura == "on" then
            return C(GREEN, s.kind == "weapon" and "On" or "Active") .. (s.left and C(GREY, " " .. Duration(s.left)) or "")
        elseif s.aura == "unknown" then
            return C(GREY, "?")
        end
        if s.bags == 0 then return C(RED, s.kind == "weapon" and "Off, none in bags" or "Missing, none in bags") end
        return C(YELLOW, s.kind == "weapon" and "Off" or "Missing")
    end
    if want > 0 and s.bags < want then
        return C(s.bags == 0 and RED or YELLOW, ("Short %d"):format(want - s.bags))
    end
    return C(GREEN, "OK")
end

local function Money(copper)
    if not copper then return C(GREY, "-") end
    if GetMoneyString then return GetMoneyString(copper, true) end
    return ("%dg"):format(math.floor(copper / 10000))
end

---------------------------------------------------------------------------
-- Ready check
---------------------------------------------------------------------------
local function OnReadyCheck()
    -- The event's payload can be secret on raid maps; nothing here uses it.
    if not db.readyCheck or InCombatLockdown() then return end
    Compute()
    local missing, short = {}, {}
    for _, s in ipairs(state.rows) do
        if (s.kind == "aura" or s.kind == "weapon") and s.aura == "off" then
            missing[#missing + 1] = ItemLabel(s.item)
        elseif s.kind == "stock" and (s.entry.want or 0) > 0 and s.bags == 0 then
            short[#short + 1] = ItemLabel(s.item)
        end
    end
    if #missing > 0 then Print("missing " .. table.concat(missing, ", ")) end
    if #short > 0 then Print("none in bags: " .. table.concat(short, ", ")) end
    if #missing == 0 and #short == 0 then Print(C(GREEN, "raid kit ready.")) end
end

---------------------------------------------------------------------------
-- Tooltip line
---------------------------------------------------------------------------
local function WantFor(id)
    local total = 0
    local function Scan(list)
        for _, e in ipairs(list or {}) do
            for _, x in ipairs(e.ids) do
                if x == id then total = total + (e.want or 0) break end
            end
        end
    end
    if charDB.kit then Scan(charDB.kit.items) end
    local r = state.raid
    if r and charDB.raidKits[r.key] then Scan(charDB.raidKits[r.key].items) end
    return total
end

local function TagTooltip(tt, id)
    if not db.tooltip or not id or Secret(id) then return end
    if not D.ITEMS[id] and WantFor(id) == 0 then return end
    local want = WantFor(id)
    if want > 0 then
        tt:AddLine(C(GREY, "Raid kit: carry ") .. want, 1, 1, 1)
    end
end

---------------------------------------------------------------------------
-- Auction house prices (one search at a time, only while the AH is open)
---------------------------------------------------------------------------
local ah = { open = false, queue = {}, current = nil, status = "" }

local function PriceDone(id, unit)
    if unit then db.prices[id] = { unit = unit, t = time() } end
    ah.current = nil
end

local function SendNext()
    if not ah.open or ah.current then return end
    local AH = C_AuctionHouse
    if AH.IsThrottledMessageSystemReady and not AH.IsThrottledMessageSystemReady() then return end
    local id = table.remove(ah.queue, 1)
    if not id then
        ah.status = "Prices updated."
        Redraw()
        return
    end
    ah.current = id
    ah.status = ("Pricing... %d left"):format(#ah.queue + 1)
    local key = AH.MakeItemKey(id)
    local sorts = { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } }
    AH.SendSearchQuery(key, sorts, false)
    -- Some items never answer (not on sale); move on after a few seconds.
    C_Timer.After(5, function()
        if ah.current == id then PriceDone(id, nil); SendNext() end
    end)
    Redraw()
end

local function OnCommodityResults(id)
    if id ~= ah.current then return end
    local AH = C_AuctionHouse
    local unit
    if (AH.GetNumCommoditySearchResults(id) or 0) > 0 then
        local r = AH.GetCommoditySearchResultInfo(id, 1)
        unit = r and r.unitPrice
    end
    PriceDone(id, unit)
    SendNext()
end

local function OnItemResults(itemKey)
    local id = itemKey and itemKey.itemID
    if not id or id ~= ah.current then return end
    local AH = C_AuctionHouse
    local unit
    for i = 1, (AH.GetNumItemSearchResults(itemKey) or 0) do
        local r = AH.GetItemSearchResultInfo(itemKey, i)
        local price = r and r.buyoutAmount
        if price and (not unit or price < unit) then unit = price end
    end
    PriceDone(id, unit)
    SendNext()
end

local function ShoppingList()
    Compute()
    local list, seen = {}, {}
    for _, s in ipairs(state.rows) do
        local want = s.entry.want or 0
        local have = s.bags + s.bank + (db.countAlts and s.alts or 0)
        local id = s.item
        if want > have and not seen[id] and not Info(id).noBuy then
            seen[id] = true
            list[#list + 1] = { s = s, id = id, need = want - have }
        end
    end
    table.sort(list, function(a, b)
        local ca, cb = CAT_ORDER[a.s.cat] or 99, CAT_ORDER[b.s.cat] or 99
        if ca ~= cb then return ca < cb end
        return a.id < b.id
    end)
    return list
end

local function PriceAll()
    if not ah.open then Print("open the auction house first.") return end
    wipe(ah.queue)
    for _, x in ipairs(ShoppingList()) do ah.queue[#ah.queue + 1] = x.id end
    if #ah.queue == 0 then ah.status = "Nothing to buy." Redraw() return end
    SendNext()
end

---------------------------------------------------------------------------
-- Kit page
---------------------------------------------------------------------------
local ROW_H = 22
local COL = { item = 190, bags = 40, bank = 56, want = 74, status = 140 }
local DEL_W = 24   -- the remove button at the right end of a row

-- Width of the item column in a row this wide (the header lines up with it).
local function ItemColWidth(rowWidth)
    local fixed = 8 + COL.bags + COL.bank + COL.want + COL.status + 6 * 5 + DEL_W
    return math.max(80, (rowWidth or 0) - fixed)
end

local function Place(w, parent, x, y)
    w:ClearAllPoints()
    w:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    w:Show()
end

local function RemoveEntry(list, e)
    for i, x in ipairs(list) do
        if x == e then table.remove(list, i) return end
    end
end

local function MakeRow(p, i)
    local c = p.c
    local row = CreateFrame("Button", nil, c)
    row:SetHeight(ROW_H)
    local stripe = row:CreateTexture(nil, "BACKGROUND")
    stripe:SetAllPoints()
    stripe:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.025 or 0)
    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.06)
    local function Col(justify)
        local fs = W.Text(row, 12)
        fs:SetJustifyH(justify or "LEFT")
        return fs
    end
    row.item = Col()
    row.bags = Col("RIGHT")
    row.bank = Col("RIGHT")
    row.minus = W.Button(row, "-", 18, 18, function() row.Bump(-1) end)
    row.want = W.Text(row, 12, 1, 1, 1)
    row.want:SetWidth(30)
    row.want:SetJustifyH("CENTER")
    row.plus = W.Button(row, "+", 18, 18, function() row.Bump(1) end)
    row.status = Col()
    -- The item column takes whatever width the fixed columns leave.
    row.Layout = function(width)
        local x = 8
        local function Put(fs, w)
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", x, 0)
            fs:SetWidth(w)
            x = x + w + 6
        end
        Put(row.item, ItemColWidth(width))
        Put(row.bags, COL.bags)
        Put(row.bank, COL.bank)
        row.minus:SetPoint("LEFT", x, 0)
        row.want:SetPoint("LEFT", x + 20, 0)
        row.plus:SetPoint("LEFT", x + 52, 0)
        x = x + COL.want + 6
        Put(row.status, COL.status)
    end
    row.del = W.Button(row, "x", 18, 18, function()
        if row.list and row.entry then RemoveEntry(row.list, row.entry) Edited(row.list) end
        RefreshNow()
    end)
    row.del:SetPoint("RIGHT", -6, 0)
    W.Tooltip(row.del, "Remove from this list.")
    W.Tooltip(row.minus, "Carry fewer. Shift-click for steps of 5.")
    W.Tooltip(row.plus, "Carry more. Shift-click for steps of 5.")
    row.Bump = function(dir)
        local e = row.entry
        if not e then return end
        e.want = math.max(0, math.min(200, (e.want or 0) + dir * (IsShiftKeyDown() and 5 or 1)))
        Edited(row.list)
        RefreshNow()
    end
    row:SetScript("OnEnter", function(self)
        if not self.s then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.s.item)
        if self.status:IsTruncated() then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(self.status:GetText(), 1, 1, 1, true)
        end
        local e = self.s.entry
        if #e.ids > 1 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Any of these counts:", 0.6, 0.6, 0.6)
            for _, id in ipairs(e.ids) do GameTooltip:AddLine("  " .. ItemLabel(id)) end
        end
        if self.s.alts > 0 then
            GameTooltip:AddLine(("On alts and Warband bank: %d"):format(self.s.alts), 0.6, 0.6, 0.6)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", GameTooltip_Hide)
    p.newWidgets = true
    return row
end

local function ParseItem(text)
    text = strtrim(text or "")
    local id = tonumber(text:match("item:(%d+)")) or tonumber(text)
    if id and id > 0 then return id end
end

local function BuildScroll(p)
    local sf = CreateFrame("ScrollFrame", nil, p)
    sf:SetPoint("TOPLEFT")
    sf:SetPoint("BOTTOMRIGHT", -10, 0)
    local c = CreateFrame("Frame", nil, sf)
    c:SetSize(math.max(sf:GetWidth(), 520), 10)
    sf:SetScrollChild(c)
    sf:SetScript("OnSizeChanged", function(_, w) if w and w > 0 then c:SetWidth(w) end end)
    p.sf, p.c = sf, c
    local track = p:CreateTexture(nil, "ARTWORK")
    track:SetPoint("TOPRIGHT")
    track:SetPoint("BOTTOMRIGHT")
    track:SetWidth(3)
    track:SetColorTexture(1, 1, 1, 0.05)
    local thumb = p:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    thumb:SetColorTexture(1, 1, 1, 0.45)
    p.UpdateThumb = function()
        local viewH, contentH = sf:GetHeight(), c:GetHeight()
        local maxOff = math.max(0, contentH - viewH)
        if maxOff <= 0 or viewH <= 0 then
            thumb:Hide(); track:Hide()
            sf:SetVerticalScroll(0)
            return
        end
        if sf:GetVerticalScroll() > maxOff then sf:SetVerticalScroll(maxOff) end
        local th = math.max(16, viewH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", 0, -(viewH - th) * sf:GetVerticalScroll() / maxOff)
        thumb:Show(); track:Show()
    end
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local maxOff = math.max(0, c:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxOff, self:GetVerticalScroll() - delta * 40)))
        p.UpdateThumb()
    end)
end

local addBox
local function BuildPage(p)
    page = p
    BuildScroll(p)
    local c = p.c
    local function changed() RefreshNow() end

    p.opts = {
        W.Check(c, "Ready check reminder", function() return db.readyCheck end,
            function(v) db.readyCheck = v end, "On a ready check, print the buffs and weapon enchants you're missing."),
        W.Check(c, "Item tooltip line", function() return db.tooltip end,
            function(v) db.tooltip = v end, "Item tooltips say how many of the item your kit carries."),
    }

    -- Spec list buttons, from this class's presets
    local options = {}
    for _, pr in ipairs(Presets()) do options[#options + 1] = { pr.key, pr.short or pr.name } end
    p.presetChoice = W.Choice(c, "List", options,
        function() return Kit().preset end,
        function(v) UsePreset(PresetByKey(v)) end, changed)
    W.Tooltip(p.presetChoice, "Switching resets your kit to that spec's default list.")

    local raids = { { "auto", "Auto" } }
    for _, r in ipairs(D.RAIDS) do raids[#raids + 1] = { r.key, r.short or r.name } end
    raids[#raids + 1] = { "none", "None" }
    p.raidChoice = W.Choice(c, "Raid", raids,
        function() return charDB.raid end, function(v) charDB.raid = v end, changed)
    W.Tooltip(p.raidChoice, "Auto shows the extras for the raid you're in.")

    p.hKit = W.Header(c, "Raid kit")
    p.kitSub = W.Text(c, 11, 0.55, 0.55, 0.55)
    p.hdr = W.ListHeader(c,
        { { COL.item }, { COL.bags, "RIGHT" }, { COL.bank, "RIGHT" }, { COL.want, "CENTER" }, { COL.status } },
        { "Item", "Bags", "Bank", "Carry", "Status" })
    p.hRaid = W.Header(c, "Raid extras")
    p.raidSub = W.Text(c, 11, 0.55, 0.55, 0.55)
    p.catLabels = {}
    p.rows = {}

    addBox = W.EditBox(c, 230, "Item link or ID to add")
    p.addBox = addBox
    local function AddTo(list)
        local id = ParseItem(addBox:GetText())
        if not id then Print("shift-click an item into the box, or type its item ID.") return end
        list[#list + 1] = { ids = { id }, want = 1 }
        Edited(list)
        LoadItem(id)
        addBox:SetText("")
        addBox:ClearFocus()
        RefreshNow()
    end
    p.addKit = W.Button(c, "Add to kit", 90, 22, function() AddTo(Kit().items) end)
    p.addRaid = W.Button(c, "Add to raid", 90, 22, function()
        local r = CurrentRaid()
        if not r then Print("pick a raid first.") return end
        AddTo(RaidKit(r).items)
    end)
    p.reset = W.Button(c, "Reset to default", 120, 22, function()
        local pr = PresetByKey(Kit().preset) or DefaultPreset()
        UsePreset(pr)
        local r = CurrentRaid()
        if r then charDB.raidKits[r.key] = nil end
        RefreshNow()
    end)
    W.Tooltip(p.reset, "Put back the default list for this spec (and this raid's extras).")
    p.share = W.Button(c, "Share", 80, 22, function() M.Share.Open() end)
    W.Tooltip(p.share, "Your kit as text for others, or take in one you were given.")

    p.note = W.Text(c, 11, 0.55, 0.55, 0.55)
    p.note:SetWordWrap(true)
    p.note:SetText("Buffs are read out of combat only; ? means the game isn't letting addons see them right now. "
        .. "Defaults follow the class guides and are re-checked every week; change anything that doesn't fit your raid.")
end

local function CatLabel(p, i)
    local t = p.catLabels[i]
    if not t then
        t = W.Text(p.c, 11, 0.55, 0.55, 0.55)
        p.catLabels[i] = t
    end
    return t
end

local function RefreshPage(p)
    -- Counts and weapon enchants are fine to read in combat; buffs fall back
    -- to the last out-of-combat snapshot (see EntryState).
    Compute()
    local c = p.c
    local width = c:GetWidth()
    local y = 0
    Place(p.opts[1], c, 0, y)
    Place(p.opts[2], c, 270, y)
    y = y + 26
    p.presetChoice.Refresh()
    Place(p.presetChoice, c, 0, y)
    y = y + 26
    p.raidChoice.Refresh()
    Place(p.raidChoice, c, 0, y)
    y = y + 34

    local kit = Kit()
    local pr = PresetByKey(kit.preset)
    Place(p.hKit, c, 0, y)
    p.kitSub:SetText(pr and pr.name or "")
    p.kitSub:ClearAllPoints()
    p.kitSub:SetPoint("LEFT", p.hKit, "RIGHT", 10, 0)
    y = y + 22
    -- The header is shorter by the remove button, so its stretching Item column
    -- comes out the same width as the rows' (see ItemColWidth).
    Place(p.hdr, c, 0, y)
    p.hdr:SetPoint("TOPRIGHT", c, "TOPRIGHT", -(DEL_W - 8), -y)
    y = y + 22

    for _, r in ipairs(p.rows) do r:Hide() end
    for _, t in ipairs(p.catLabels) do t:Hide() end
    local n, nCat = 0, 0
    local function Rows(tag, list)
        -- Group the rows by category, in catalogue order
        local sorted = {}
        for _, s in ipairs(state.rows) do
            if s.tag == tag then sorted[#sorted + 1] = s end
        end
        table.sort(sorted, function(a, b)
            local ca, cb = CAT_ORDER[a.cat] or 99, CAT_ORDER[b.cat] or 99
            if ca ~= cb then return ca < cb end
            return a.item < b.item
        end)
        local lastCat
        for _, s in ipairs(sorted) do
            if s.cat ~= lastCat then
                lastCat = s.cat
                nCat = nCat + 1
                local t = CatLabel(p, nCat)
                t:SetText(CAT_LABEL[s.cat] or s.cat)
                Place(t, c, 8, y + 4)
                y = y + 18
            end
            n = n + 1
            local row = p.rows[n] or MakeRow(p, n)
            p.rows[n] = row
            row.s, row.entry, row.list = s, s.entry, list
            local name = ItemLabel(s.item)
            if #s.entry.ids > 1 then name = name .. C(GREY, " +" .. (#s.entry.ids - 1)) end
            row.item:SetText(name)
            row.bags:SetText(tostring(s.bags))
            local bankText = s.bank > 0 and tostring(s.bank) or C(GREY, "-")
            if s.alts > 0 then bankText = bankText .. C(GREY, " +" .. s.alts) end
            row.bank:SetText(bankText)
            row.want:SetText(tostring(s.entry.want or 0))
            row.status:SetText(StatusText(s))
            Place(row, c, 0, y)
            row:SetPoint("TOPRIGHT", c, "TOPRIGHT", 0, -y)
            row.Layout(width)
            y = y + ROW_H
        end
        if #sorted == 0 then
            nCat = nCat + 1
            local t = CatLabel(p, nCat)
            t:SetText(tag == "kit" and "Empty. Add items below or reset to the default list." or "No extras for this raid.")
            Place(t, c, 8, y + 4)
            y = y + 20
        end
    end
    Rows("kit", kit.items)

    local raid = state.raid
    if raid then
        y = y + 12
        Place(p.hRaid, c, 0, y)
        p.raidSub:SetText(raid.name .. (charDB.raid == "auto" and C(GREY, " (you're here)") or ""))
        p.raidSub:ClearAllPoints()
        p.raidSub:SetPoint("LEFT", p.hRaid, "RIGHT", 10, 0)
        y = y + 22
        Rows("raid", RaidKit(raid).items)
        if raid.note then
            nCat = nCat + 1
            local t = CatLabel(p, nCat)
            t:SetWordWrap(true)
            t:SetWidth(math.max(200, width - 20))
            t:SetText(raid.note)
            Place(t, c, 8, y + 4)
            y = y + 36
        end
    else
        p.hRaid:Hide()
        p.raidSub:Hide()
    end

    y = y + 14
    Place(p.addBox, c, 0, y)
    Place(p.addKit, c, 238, y)
    Place(p.addRaid, c, 334, y)
    p.addRaid:SetShown(raid ~= nil)
    Place(p.reset, c, 0, y + 30)
    Place(p.share, c, 128, y + 30)
    y = y + 64
    p.note:SetWidth(math.max(200, width - 10))
    Place(p.note, c, 0, y)
    y = y + 40

    c:SetHeight(y + 10)
    p.UpdateThumb()
    if p.newWidgets then
        p.newWidgets = false
        W.ApplySkin()
    end
end

---------------------------------------------------------------------------
-- Shopping page
---------------------------------------------------------------------------
local SHOP_COLS = { { 190 }, { 40, "RIGHT" }, { 50, "RIGHT" }, { 50, "RIGHT" }, { 110, "RIGHT" } }

local function BuildShop(p)
    shopPage = p
    p.sub = W.Text(p, 11, 0.55, 0.55, 0.55)
    W.Span(p.sub, p, 0, 0, nil, 10)
    p.alts = W.Check(p, "Count alts and Warband bank", function() return db.countAlts end,
        function(v) db.countAlts = v end, "Items on your other characters (from Stash) count as owned.",
        function() CF.RefreshCurrent() end)
    p.alts:SetPoint("TOPLEFT", 0, -34)
    p.hdr = W.ListHeader(p, SHOP_COLS, { "Item", "Carry", "Owned", "Buy", "Cost" })
    p.hdr:SetPoint("TOPLEFT", 0, -62)
    p.hdr:SetPoint("TOPRIGHT", 0, -62)
    p.list = W.List(p, SHOP_COLS, 20, 14)
    p.list:SetPoint("TOPLEFT", 0, -82)
    p.list:SetPoint("BOTTOMRIGHT", 0, 64)
    p.total = W.Text(p, 12, 1, 1, 1)
    p.total:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 8, -8)
    p.price = W.Button(p, "Price at auction house", 170, 22, PriceAll)
    p.price:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 0, -32)
    p.status = W.Text(p, 11, 0.55, 0.55, 0.55)
    p.status:SetPoint("LEFT", p.price, "RIGHT", 10, 0)
end

local function RefreshShop(p)
    local data, total, unknown = {}, 0, 0
    for _, x in ipairs(ShoppingList()) do
        local s = x.s
        local owned = s.bags + s.bank + (db.countAlts and s.alts or 0)
        local pr = db.prices[x.id]
        local cost = pr and pr.unit * x.need
        if cost then total = total + cost else unknown = unknown + 1 end
        data[#data + 1] = { itemID = x.id,
            cols = { ItemLabel(x.id), tostring(s.entry.want or 0), tostring(owned), C(YELLOW, x.need), Money(cost) } }
    end
    p.sub:SetText("Everything in your kit and raid extras you don't have enough of, after bags and bank. "
        .. "Prices are the cheapest listing, saved from your last search.")
    p.alts.Refresh()
    p.list:SetData(data, "You have everything on your list.")
    local totalText = ""
    if #data > 0 and unknown == #data then
        totalText = C(GREY, "Not priced yet.")
    elseif #data > 0 then
        totalText = ("Total: %s%s"):format(Money(total), unknown > 0 and C(GREY, (" (%d not priced)"):format(unknown)) or "")
    end
    p.total:SetText(totalText)
    p.price:SetEnabled(ah.open)
    p.price:SetAlpha(ah.open and 1 or 0.5)
    p.status:SetText(ah.open and ah.status or "Open the auction house to update prices.")
end

M.pages = {
    { key = "kit", label = "Raid kit", build = BuildPage, refresh = RefreshPage, live = true },
    { key = "shop", label = "Shopping", build = BuildShop, refresh = RefreshShop },
}

---------------------------------------------------------------------------
-- Slash
---------------------------------------------------------------------------
function M:slash(args)
    local cmd = (args or ""):lower():match("^(%S*)")
    if cmd == "check" then
        local old = db.readyCheck
        db.readyCheck = true
        OnReadyCheck()
        db.readyCheck = old
    elseif cmd == "reset" then
        UsePreset(DefaultPreset())
        wipe(charDB.raidKits)
        Print("kit reset to the default list.")
        RefreshNow()
    elseif cmd == "" then
        CF.Open("consumes")
    else
        Print("commands:")
        print("   /cf consumes        - open the raid kit")
        print("   /cf consumes check  - list missing buffs now")
        print("   /cf consumes reset  - reset to your spec's default list")
    end
end

---------------------------------------------------------------------------
-- For Bar.lua, Reminders.lua, Ready.lua and Share.lua
---------------------------------------------------------------------------
M.AuraStatus = AuraStatus            -- (spell IDs, Well Fed too): "on", seconds left | "off" | "unknown"
M.WeaponEnchants = WeaponEnchants    -- { mh = { [enchantID] = seconds left or true }, oh = ... }
M.ItemLabel = ItemLabel

-- The kit's and raid extras' rows as they are now (see EntryState). Out of combat only.
function M.KitRows()
    Compute()
    return state.rows
end
function M.LastRows() return state.rows end                      -- as of the last look, without another
function M.OnRefresh(fn) watchers[#watchers + 1] = fn end        -- fn() after each look, so nobody reads it all again

M.Kits = { Mine = Kit, Raid = CurrentRaid, RaidKit = RaidKit, RAIDS = RAID_BY_KEY, Preset = PresetByKey, Copy = CopyEntries, Refresh = RefreshNow }

---------------------------------------------------------------------------
-- Start
---------------------------------------------------------------------------
function M:OnLogin()
    db, charDB = self.db, self.char
    playerClass = select(2, UnitClass("player"))
    UpdateKit()

    -- Shift-clicking an item while the add box has focus puts its link there.
    if _G.ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", function(link)
            if addBox and addBox:HasFocus() and link then addBox:Insert(link) end
        end)
    end

    if TooltipDataProcessor and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
            if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
            TagTooltip(tooltip, data and data.id)
        end)
    end

    local f = CreateFrame("Frame")
    local function Reg(ev, unit)
        if unit then pcall(f.RegisterUnitEvent, f, ev, unit) else pcall(f.RegisterEvent, f, ev) end
    end
    Reg("PLAYER_ENTERING_WORLD")
    Reg("ZONE_CHANGED_NEW_AREA")
    Reg("BAG_UPDATE_DELAYED")
    Reg("UNIT_AURA", "player")
    Reg("UNIT_INVENTORY_CHANGED", "player")
    Reg("WEAPON_ENCHANT_CHANGED")
    Reg("PLAYER_REGEN_ENABLED")
    Reg("PLAYER_SPECIALIZATION_CHANGED")
    Reg("ADDON_RESTRICTION_STATE_CHANGED")
    Reg("READY_CHECK")
    Reg("GET_ITEM_INFO_RECEIVED")
    Reg("AUCTION_HOUSE_SHOW")
    Reg("AUCTION_HOUSE_CLOSED")
    Reg("COMMODITY_SEARCH_RESULTS_UPDATED")
    Reg("ITEM_SEARCH_RESULTS_UPDATED")
    Reg("AUCTION_HOUSE_THROTTLED_SYSTEM_READY")

    f:SetScript("OnEvent", function(_, ev, a1)
        if ev == "READY_CHECK" then
            OnReadyCheck()
        elseif ev == "PLAYER_REGEN_ENABLED" then
            if pending then pending = false end
            QueueRefresh()
        elseif ev == "GET_ITEM_INFO_RECEIVED" then
            if a1 and requested[a1] then QueueRefresh() end
        elseif ev == "AUCTION_HOUSE_SHOW" then
            ah.open, ah.status = true, ""
            Redraw()
        elseif ev == "AUCTION_HOUSE_CLOSED" then
            ah.open, ah.current = false, nil
            wipe(ah.queue)
            Redraw()
        elseif ev == "COMMODITY_SEARCH_RESULTS_UPDATED" then
            OnCommodityResults(a1)
        elseif ev == "ITEM_SEARCH_RESULTS_UPDATED" then
            OnItemResults(a1)
        elseif ev == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
            SendNext()
        else
            QueueRefresh()
        end
    end)
    QueueRefresh()
end
