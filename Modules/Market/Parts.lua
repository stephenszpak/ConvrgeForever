-- Market: what the Sell and Buy tabs are both made of, so they look and work alike.
--
--   A.Split(p, formHeight)   places p.form (the item) and p.side (what's next) beside each other, or one under the
--                            other in a narrow panel, with room for p.bar below. p.side has p.head, p.upNext and
--                            p.list. Returns where the list may start and whether they're side by side
--   A.Wide(p)                are they side by side
--   A.NextUp(p)               makes p.side with its heading and the line under it (p.head, p.upNext)
--   A.Bar(p)                 makes p.bar: :Say(text, part), part = 0 to 1
--   A.Listings(p, f, y, columns, key, again, tip)   makes the box with what's on sale: p.offers (the list),
--                            p.offersTitle, p.star (watch list), p.again, p.foldOffers. key() = the item it's about
--                            (and the most to pay, for the watch list),
--                            again() asks once more. p.star:Update() after the item changed
--   A.Rule(rows, text)       adds the line across that says where your price or limit is

local _, CF = ...
local M, A = CF.modules.market, CF.Market
local W = CF.W

local WIDE, LEAST, MOST, BAR = 500, 304, 360, 24

function A.Wide(p) return p:GetWidth() >= WIDE end

function A.Split(p, formHeight)
    local width, wide = p:GetWidth(), A.Wide(p)
    p.form:ClearAllPoints()
    p.side:ClearAllPoints()
    p.form:SetPoint("TOPLEFT")
    if wide then
        local w = math.max(LEAST, math.min(MOST, math.floor(width * 0.55)))
        p.form:SetPoint("BOTTOMLEFT", 0, BAR)
        p.form:SetWidth(w)
        p.side:SetPoint("TOPLEFT", w + 10, 0)
    else
        p.form:SetPoint("TOPRIGHT")
        p.form:SetHeight(formHeight)
        p.side:SetPoint("TOPLEFT", 0, -formHeight - 8)
    end
    p.side:SetPoint("BOTTOMRIGHT", 0, BAR)
    -- Below the form there's room for one line of heading only.
    p.upNext:ClearAllPoints()
    if wide then p.upNext:SetPoint("TOPLEFT", 10, -25) else p.upNext:SetPoint("LEFT", p.head, "RIGHT", 10, 0) end
    p.upNext:SetWidth(math.max(60, p.side:GetWidth() - (wide and 16 or 200)))
    p.bar:Fit()
    return wide and 42 or 26, wide
end

function A.NextUp(p)
    local side = CreateFrame("Frame", nil, p, "BackdropTemplate")
    p.side = side
    W.Flat(side, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    p.head = W.Text(side, 13, 1, 1, 1)
    p.head:SetPoint("TOPLEFT", 10, -8)
    p.head:SetText("Up Next")
    p.upNext = W.Text(side, 11, 0.6, 0.63, 0.67)
    return side
end

function A.Bar(p)
    local bar = CreateFrame("Frame", nil, p)
    p.bar = bar
    bar:SetPoint("BOTTOMLEFT")
    bar:SetPoint("BOTTOMRIGHT")
    bar:SetHeight(BAR - 8)
    bar.text = W.Text(bar, 11, 0.9, 0.9, 0.9)
    bar.text:SetPoint("LEFT")
    bar.track = bar:CreateTexture(nil, "ARTWORK")
    bar.track:SetColorTexture(1, 1, 1, 0.12)
    bar.track:SetHeight(4)
    bar.track:SetPoint("LEFT", bar.text, "RIGHT", 8, 0)
    bar.track:SetPoint("RIGHT")
    bar.fill = W.AccentTexture(bar, "OVERLAY")
    bar.fill:SetHeight(4)
    bar.fill:SetPoint("LEFT", bar.track, "LEFT")
    function bar:Fit()
        local room = self:GetWidth() - self.text:GetStringWidth() - 8
        self.fill:SetShown((self.part or 0) > 0 and room > 0)
        self.fill:SetWidth(math.max(1, room * math.min(1, self.part or 0)))
    end
    function bar:Say(text, part)
        self.text:SetText(text)
        self.part = part
        self:Fit()
    end
    return bar
end

function A.Listings(p, f, y, columns, key, again, tip)
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    W.Flat(box, 0.05, 0.05, 0.05, 1, 0.17, 0.17, 0.17, 1)
    p.offersTitle = W.Text(box, 12, 0.75, 0.78, 0.82)
    p.offersTitle:SetPoint("TOPLEFT", 8, -5)
    p.star = W.IconButton(box, "star", 20, function(self)
        local k, most = key()
        if not k or not A.Watch then return end
        if A.Watch.Has(k) then A.Watch.Remove(k) else A.Watch.Add(k, most) end
        self:Update()
    end, "Puts it on your watch list, or takes it off")
    p.star:SetPoint("LEFT", p.offersTitle, "RIGHT", 4, 0)
    function p.star:Update()
        local on = A.Watch ~= nil and A.Watch.On()
        self:SetShown(on)
        local k = on and key()
        local watched = k and A.Watch.Has(k)
        W.SetIcon(self.icon, watched and "starred" or "star")
        if watched then self:Tint(1, 0.76, 0.3) else self:Tint(0.6, 0.63, 0.67) end
    end
    p.again = W.IconButton(box, "reload", 22, again, tip)
    p.again:SetPoint("RIGHT", box, "TOPRIGHT", -25, -12)
    p.offers = W.List(box, columns, 17, 4)
    p.offers:SetPoint("TOPLEFT", 1, -24)
    p.offers:SetPoint("BOTTOMRIGHT", -1, 1)
    -- Folded on one tab is folded on the other.
    local function Fold()
        local folded = M.db.panel and M.db.panel.noListings
        W.SetIcon(p.foldOffers.icon, folded and "right" or "down")
        p.offers:SetShown(not folded)
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", 0, -y)
        box:SetPoint("TOPRIGHT", 0, -y)
        if folded then box:SetHeight(24) else box:SetPoint("BOTTOMRIGHT") end
    end
    p.foldOffers = W.IconButton(box, "down", 20, function()
        M.db.panel = M.db.panel or {}
        M.db.panel.noListings = not M.db.panel.noListings or nil
        Fold()
    end, "Folds the listings away, or back")
    p.foldOffers:SetPoint("TOPRIGHT", -3, -2)
    box:SetScript("OnShow", Fold)
    Fold()
    return box
end

function A.Rule(rows, text) rows[#rows + 1] = { cols = {}, rule = text } end
