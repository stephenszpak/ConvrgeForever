-- EllesmereUI windows: hides Blizzard art still showing in windows EllesmereUI skins,
-- and skins some it leaves alone, through its public skinning calls
-- (EllesmereUI.RegisterSkin). Checked against EllesmereUI 10.2.3 and the 1.60.1
-- interface code. Everything here is looked up when it's needed: a window or a
-- texture that isn't there is skipped.

local _, CF = ...
if not EllesmereUI then return end
local EUI = EllesmereUI

local function Get(name) return rawget(_G, name) end
local function Usable(f) return type(f) == "table" and not (f.IsForbidden and f:IsForbidden()) end

-- Part(f, "Header", "Text") = f.Header.Text, or nil when any of it isn't there.
local function Part(f, ...)
    for i = 1, select("#", ...) do
        f = Usable(f) and f[select(i, ...)] or nil
    end
    return Usable(f) and f or nil
end

---------------------------------------------------------------------------
-- Leftover art
---------------------------------------------------------------------------
-- win = EllesmereUI's name for the window: nothing is touched while the player has it
-- on Blizzard's look. frame() must be there; art() lists textures (holes are fine).
local function Glow(bar)
    if not bar then return end
    for _, r in ipairs({ bar:GetRegions() }) do
        if r.GetAtlas and r:GetAtlas() == "UI-Character-Info-Honor-Bar-BG-Glow" then return r end
    end
end
local function Honor(f)
    local bar = Part(f, "MainInfoFrame", "RankProgressBarDisplay")
    return { Part(f, "MainInfoFrame", "Line"), Part(bar, "Background"), Glow(bar) }
end
local function Tree() return Part(Get("PlayerSpellsFrame"), "TalentsFrame") end
local function Book() return Part(Get("PlayerSpellsFrame"), "SpellBookFrame") end
local function Legacy(page) return function() return Part(Get("LegacySystemFrame"), page) end end
local function LegacyArt(f) return { f.Background, f.VerticalDivider } end

local ART = {
    { key = "honor", label = "Character: Honor tab", win = "charsheet", tip = "The panels behind your rank. The rank ring stays.",
      frame = function() return Get("PVPRankFrame") end, art = Honor },
    { key = "inspectHonor", label = "Inspect: Honor tab", win = "inspect",
      frame = function() return Get("InspectPVPFrame") end, art = Honor },
    { key = "inspectGuild", label = "Inspect: Guild tab", win = "inspect", tip = "The stone backdrop. The guild's banner stays.",
      frame = function() return Get("InspectGuildFrame") end, art = function() return { Get("InspectGuildFrameBG") } end },
    { key = "talents", label = "Talents: picture and frame behind the trees", win = "playerspells", frame = Tree,
      tip = "EllesmereUI dims these on purpose. Untick to keep them.",
      art = function(f)
          return { f.ClassBackground, f.OverlayBackgroundRight, f.OverlayBackgroundMid, f.BackgroundBorder,
              f.DividerHorizontalLeft, f.DividerHorizontalRight, f.DividerVerticalLeft, f.DividerVerticalRight }
      end },
    { key = "spellbook", label = "Spellbook: faint pages", win = "playerspells", frame = Book,
      art = function(f) return { f.BookBGLeft, f.BookBGRight, f.BookBGHalved } end },
    { key = "legacyTree", label = "Progress Legacy: tree backdrop", win = "legacysystem", frame = Legacy("TreePage"), art = LegacyArt },
    { key = "legacyChallenges", label = "Progress Legacy: challenges backdrop", win = "legacysystem",
      frame = Legacy("ChallengesPage"), art = LegacyArt },
}

local hidden, shown = {}, {}    -- [texture] = the opacity it had; [frame] = its OnShow is hooked

local function Skinned(win)
    local ok, style = pcall(function() return EUI.GetBlizzWindowStyle(win) end)
    return ok and style == "eui"
end

local function Bring(list)
    for _, t in pairs(list) do
        if hidden[t] then t:SetAlpha(hidden[t]); hidden[t] = nil end
    end
end

local function HideArt(f)
    for _, a in ipairs(ART) do
        local frame = a.frame()
        if Usable(frame) then
            local list = a.art(frame)
            if f.active and f:Opt(a.key) and Skinned(a.win) then
                for _, t in pairs(list) do
                    if Usable(t) and t.SetAlpha then
                        local now = CF.Plain(t:GetAlpha())
                        if type(now) == "number" and now > 0 then
                            hidden[t] = now     -- the latest: EllesmereUI may have dimmed it since
                            t:SetAlpha(0)
                        end
                    end
                end
                if not shown[frame] then
                    shown[frame] = true
                    -- EllesmereUI dresses its windows again as they open, a frame later.
                    frame:HookScript("OnShow", function()
                        if f.active then HideArt(f); f:After(0.1, HideArt) end
                    end)
                end
            else
                Bring(list)
            end
        end
    end
end

local art = {
    key = "art", page = "windows", group = "Windows EllesmereUI skins",
    label = "Hide leftover Blizzard art",
    tip = "Backdrops and borders of Blizzard's that still show in windows EllesmereUI skins. Untick one, or switch this off, and it's back at once.",
    options = {},
    events = { ADDON_LOADED = function(f) f:After(0.1, HideArt) end },
    Enable = HideArt, Disable = HideArt, Changed = HideArt,
}
for _, a in ipairs(ART) do
    art.options[#art.options + 1] = { key = a.key, label = a.label, tip = a.tip, kind = "check", default = true }
end
CF:NewFeature("eui", art)

---------------------------------------------------------------------------
-- Skinning windows it leaves alone
---------------------------------------------------------------------------
local S                 -- EllesmereUI's skinning calls, once it hands them over
local done = {}         -- [frame] = true: a control that has been dealt with
local feature

local function Do(name, frame, ...)
    if Usable(frame) and S[name] then S[name](frame, ...) end
end
local function White(...)
    for i = 1, select("#", ...) do
        local name = select(i, ...)
        local fs = type(name) == "string" and Get(name) or name
        if type(fs) == "table" then Do("White", fs) end
    end
end

-- Skins the standard controls inside a frame, told apart by what their templates have.
local function Sweep(frame, depth)
    depth = depth or 0
    if depth > 8 or not (Usable(frame) and frame.GetChildren) then return end
    for _, c in ipairs({ frame:GetChildren() }) do
        if Usable(c) and not done[c] and c.GetObjectType then
            local kind = c:GetObjectType()
            local inside = true
            if kind == "CheckButton" then
                Do("Checkbox", c); done[c], inside = true, false
            elseif kind == "EditBox" then
                Do("EditBox", c); done[c], inside = true, false
            elseif kind == "DropdownButton" then
                Do("Dropdown", c); done[c], inside = true, false
            elseif kind == "Button" then
                if Part(c, "Left") and Part(c, "Right") and (Part(c, "Middle") or Part(c, "Center")) then
                    Do("Button", c); Do("StateButtonLabel", c)
                    done[c] = true
                end
                inside = false
            elseif Part(c, "Track") and Part(c, "Back") and Part(c, "Forward") then
                Do("ScrollBar", c); done[c], inside = true, false
            elseif Part(c, "NineSlice") then
                Do("FadeNineSlice", c.NineSlice)
            end
            if inside then Sweep(c, depth + 1) end
        end
    end
end

-- A whole window: backdrop, title, close button, then everything standard in it.
local function Window(f, title)
    if not Usable(f) then return end
    Do("Shell", f)
    Do("FadeNineSlice", f.NineSlice)
    for _, k in ipairs({ "PortraitContainer", "Border", "BG", "Bg", "Header" }) do
        local part = f[k]
        if Usable(part) and part.GetRegions then
            Do("FadeRegions", part)
            Do("FadeNineSlice", part.NineSlice)
            done[part] = true
        end
    end
    for _, k in ipairs({ "Inset", "LeftInset", "RightInset" }) do Do("Inset", f[k]) end
    for _, k in ipairs({ "CloseButton", "ClosePanelButton" }) do
        if Usable(f[k]) then Do("CloseButton", f[k]); done[f[k]] = true end
    end
    title = title or Part(f, "TitleContainer", "TitleText") or Part(f, "TitleText") or Part(f, "Header", "Text")
    if title then White(title) end
    Sweep(f)
    return true
end

local function Tabs(...)
    for i = 1, select("#", ...) do
        local tab = select(i, ...)
        if Usable(tab) then Do("Tab", tab); done[tab] = true end
    end
end

-- Rows made later: swept again after the function that makes them.
local function Again(name, pick)
    feature:Hook(nil, name, function(_, ...)
        local f = pick(...)
        if S and Usable(f) then CF.AfterCombat("euiSkin" .. name, function() Sweep(f) end) end
    end)
end

local function GuildControl()
    local f = Get("GuildControlUI")
    if not Usable(f) then return end
    Do("FadeRegions", Get("GuildControlUIHbar"))
    Window(f, Get("GuildControlUITitle"))
    for _, name in ipairs({ "GuildControlUI_RankOrder_Update", "GuildControlUI_BankTabPermissions_Update", "GuildControlUI_Discord_Update" }) do
        Again(name, function() return f end)
    end
    return true
end

local function GuildBank()
    local f = Get("GuildBankFrame")
    if not Usable(f) then return end
    for _, column in ipairs(Part(f, "Columns") or {}) do
        Do("FadeRegions", column)
        for _, b in ipairs(Part(column, "Buttons") or {}) do
            if S.ItemButton then Do("ItemButton", b) else S.SquareIcon(b.icon, b, true) end
        end
        done[column] = true
    end
    for _, tab in ipairs(Part(f, "BankTabs") or {}) do
        Do("FadeRegions", tab)
        local b = Part(tab, "Button")
        if Part(b, "IconTexture") then
            if Part(b, "NormalTexture") then b.NormalTexture:SetAlpha(0) end
            S.SquareIcon(b.IconTexture, b)
        end
        done[tab] = true
    end
    Do("FadeRegions", f.Emblem)
    Do("FadeRegions", f.MoneyFrameBG)
    Tabs(Get("GuildBankFrameTab1"), Get("GuildBankFrameTab2"), Get("GuildBankFrameTab3"), Get("GuildBankFrameTab4"))
    -- The tab's own text is a page, not a box, and the icon picker is a window of its own.
    for _, name in ipairs({ "GuildBankTabInfoEditBox", "GuildBankPopupFrame" }) do
        if Get(name) then done[Get(name)] = true end
    end
    return Window(f)
end

local function Channels()
    if Usable(Get("CreateChannelPopup")) then Window(Get("CreateChannelPopup")) end
    return Window(Get("ChannelFrame"))
end

local function ChatSettings()
    for _, name in ipairs({ "ChatConfigCategoryFrame", "ChatConfigBackgroundFrame" }) do
        local box = Get(name)
        if Usable(box) then
            Do("FadeNineSlice", box.NineSlice)
            Do("Panel", box, { inset = true })
        end
    end
    for _, name in ipairs({ "ChatConfig_CreateCheckboxes", "ChatConfig_CreateTieredCheckboxes", "ChatConfig_CreateColorSwatches" }) do
        Again(name, function() return Get("ChatConfigFrame") end)
    end
    return Window(Get("ChatConfigFrame"))
end

local function Scoreboard(f, content, categories, group, tabs)
    if not Usable(f) then return end
    content = f[content]
    if Usable(content) then
        Do("FadeRegions", content)
        Do("FadeRegions", content[categories])
    end
    for _, key in ipairs(tabs) do Tabs(Part(f, group, key)) end
    return Window(f, Part(f, "HeaderContainer", "Text"))
end
local function Battleground()
    local live, over = Get("PVPMatchScoreboard"), Get("PVPMatchResults")
    local a = Scoreboard(live, "Content", "ScrollCategories", "TabGroup", { "Tab1", "Tab2", "Tab3" })
    local b = Scoreboard(over, "content", "scrollCategories", "tabGroup", { "tab1", "tab2", "tab3" })
    return a or b
end

local function Tabard()
    local f = Get("TabardFrame")
    if not Usable(f) then return end
    for _, name in ipairs({ "TabardFrameCustomizationFrame", "TabardFrameMoneyBg" }) do Do("FadeRegions", Get(name)) end
    Do("Inset", Get("TabardFrameMoneyInset"))
    for i = 1, 5 do
        local row = "TabardFrameCustomization" .. i
        Do("FadeRegions", Get(row))
        Do("PageButton", Get(row .. "LeftButton"), "<")
        Do("PageButton", Get(row .. "RightButton"), ">")
    end
    return Window(f, Get("TabardFrameNameText"))
end

-- Both are dark ink on parchment: with the parchment gone the ink has to be white.
local function Petition()
    local charter, registrar = Get("PetitionFrame"), Get("GuildRegistrarFrame")
    local any
    if Window(charter, Get("PetitionFrameNpcNameText")) then
        any = true
        White("PetitionFrameCharterTitle", "PetitionFrameCharterName", "PetitionFrameMasterTitle", "PetitionFrameMasterName",
            "PetitionFrameMemberTitle", "PetitionFrameInstructions")
        for i = 1, 9 do White("PetitionFrameMemberName" .. i) end
    end
    if Window(registrar, Get("GuildRegistrarFrameNpcNameText")) then
        any = true
        White("GuildRegistrarText", "AvailableServicesText", "GuildRegistrarPurchaseText")
        for i = 1, 2 do
            local b = Get("GuildRegistrarButton" .. i)
            local fs = b and b.GetFontString and b:GetFontString()
            if fs then White(fs) end
        end
    end
    return any
end

local function RaidInfo()
    local f = Get("RaidInfoFrame")
    if not Usable(f) then return end
    Do("FadeRegions", Get("RaidInfoInstanceLabel"))
    Do("FadeRegions", Get("RaidInfoIDLabel"))
    local close = Get("RaidInfoCloseButton")
    if Usable(close) then Do("CloseButton", close); done[close] = true end
    return Window(f)
end

local WINDOWS = {
    { key = "guildControl", label = "Guild control", addon = "Blizzard_GuildControlUI", skin = GuildControl },
    { key = "guildBank", label = "Guild bank", addon = "Blizzard_GuildBankUI", skin = GuildBank },
    { key = "channels", label = "Chat channels", skin = Channels },
    { key = "chatSettings", label = "Chat settings", skin = ChatSettings },
    { key = "battleground", label = "Battleground scores", skin = Battleground },
    { key = "tabard", label = "Tabard designer", skin = Tabard },
    { key = "petition", label = "Guild charter and registrar", skin = Petition },
    { key = "raidInfo", label = "Raid info", skin = RaidInfo },
}

local skinned = {}
local function SkinAll()
    if not (S and feature.active) then return end
    for _, w in ipairs(WINDOWS) do
        if not skinned[w.key] and feature:Opt(w.key) and (not w.addon or CF.AddOnLoaded(w.addon)) then
            local ok, there = CF.Try("skin " .. w.label, w.skin)
            -- One that failed isn't tried again: half of it is already done.
            if there or not ok then skinned[w.key] = true end
        end
    end
end
local function Go() CF.AfterCombat("euiSkins", SkinAll) end

local registered
local options = {}
for _, w in ipairs(WINDOWS) do options[#options + 1] = { key = w.key, label = w.label, kind = "check", default = true } end
options[#options + 1] = { kind = "note", label = "A skin can't be taken off while you play: untick a window, then reload to undo it. "
    .. "They follow EllesmereUI's window background, and its own switch for them is under Window Skins, Third-Party Addons." }

feature = CF:NewFeature("eui", {
    key = "skins", page = "windows", group = "Windows EllesmereUI leaves alone",
    label = "Skin more windows",
    tip = "Gives Blizzard windows EllesmereUI doesn't cover the same look as the rest. Reload to undo.",
    options = options,
    events = { ADDON_LOADED = function(f) f:After(0, Go) end },
    Enable = function()
        if S then return Go() end
        if registered or type(EUI.RegisterSkin) ~= "function" then return end
        registered = true
        EUI.RegisterSkin("ConvrgeForever game windows", function(calls)
            S = calls
            Go()
        end)
    end,
    Disable = function()
        if next(skinned) then CF.Print("the windows already skinned change back when you /reload.", "EllesmereUI") end
    end,
    Changed = function(f, key)
        if skinned[key] and not f:Opt(key) then
            CF.Print("that window changes back when you /reload.", "EllesmereUI")
        end
        Go()
    end,
})
