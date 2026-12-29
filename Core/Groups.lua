-- The options of features with many of them, sorted into groups with a heading on their card (Cards.lua).
--
--   GROUPS["module/feature"] = "Heading: key key key; Heading: key ..."
--       in the order they show. "key+color" puts a color on the line of the switch or choice it belongs to;
--       "key*" is every option whose key starts like that. Options with a `chip` (where it shows) come first
--       in their group, as chips.
--   CF.OptionGroups.Of(f)       { { title or nil, chips = { option }, items = { { o = option, with = color } } }, ... }
--   CF.OptionGroups.Check(f)    what's wrong with a feature's groups, or nil (tools/tests asks for every feature)
--
-- Buttons and notes have no key: a button stays with the option before it, a note with the one after it. Those
-- before all options come first on the card, those after them last. An option nobody sorted lands under "More".

local _, CF = ...
local G = {}
CF.OptionGroups = G

local MANY = 9          -- from this many options on, a feature has to be in here

local TRACKING = "; Tracking: yield yieldRange"
local GROUPS = {
    ["bg/nearbyEnemies"] = "The List: title icons guild forget; Alerts: alert sound who least again; Where: quiet battlegrounds; Size: rows width height opacity",
    ["bg/enemyTeam"] = "Rows: sort icons race firstOnly classRow target; Above and Below: title counts; Size: rows columns width height opacity",
    ["raid/markerBar"] = "Show It In: world dungeons raids battlegrounds; What's On It: target ground split ready pull seconds; "
        .. "Bar: direction perRow size gap opacity tips",
    ["gear/swapExclusions"] = "Wait While: windows mounted; Leave Alone: weapons ranged top bottom rings neck armor",
    ["qol/combatAlert"] = "Entering: enter enterColor enterSound; Leaving: leave leaveColor leaveSound; On Screen: size seconds float",
    ["ui/manaValue"] = "Numbers: perMana perSecond perBoth style decimals; Spells: healing damage mine; On the Tooltip: show hint",
    ["ui/creatureInfo"] = "What It Says: abilities armor resist immune family; On the Tooltip: show hint",
    ["ui/rankAlert"] = "Which Creatures: elite rare boss above; When and How: mouse instances sound",
    ["ui/spamFilter"] = "What to Hide: ports guilds boosts repeats minutes; Where: general lfg; Your Own Words: words never",
    ["ui/overheadNames"] = "Players: own friends enemies titles guild; Others: npcs pets",
    ["ui/topbar"] = "What's On It: friends guild professions addons clock speed gold bags durability xp; "
        .. "Place and Size: edge full wide height group; Look: style size opacity hideCombat; Clock: time h24",
    ["ui/hdr"] = "Highlights: factor; Brightness: ownBrightness brightness ownPeak peak",
    ["progress/xpBar"] = "With the Top Bar: join joinMarks; What It Shows: quests+readyColor open+openColor rested+restedColor pet+petColor effects; Color: theme color; "
        .. "Text: text size left middle right; Shape: length thick ticks vertical; Hide: hideCombat hideGame",
    ["progress/repBar"] = "Faction: follow back; Color: standing color effects; "
        .. "Text: text size left middle right; Shape: length thick ticks vertical; Hide: hideCombat hideGame",
    ["progress/xpRate"] = "What It Shows: window perHour toLevel clock xp length sources levelTime played now; "
        .. "Counting: over skipAway; Hide: hideRest hideCombat hideTop; Look: size opacity",
    ["progress/groupXP"] = "Rows: self raids bars hideTop; Window: width size lock",
    ["progress/watchList"] = "What It Shows: numbers count bars hideDone tell; Window: width size lock solid hideCombat",
    ["loot/feed"] = "What It Lists: items money quests other rep xp; Items: quality count owned price tooltip; "
        .. "Lines: lines seconds grow through hideWindow; Look: style width height size small",
    ["loot/alert"] = "Items: q0 q1 q2 q3 q4; Money: coins least; How It Tells You: screen seconds sound chat",
    ["loot/farmRate"] = "Counting: start price quality quests skipAway keep; Box: width size split hide lock solid",
    ["loot/rollBars"] = "What It Shows: counts wanted level bind time; Look: grow icon buttons color; After a Roll: after result; "
        .. "Size: width height size button",
    ["loot/bagSpace"] = "What It Shows: text when below hideCombat stacks; Cheapest Items: items quality greyFirst foodFirst auction; Icons: dir size big",
    ["loot/destroyItem"] = "When It Offers: auto loot row; What May Be Offered: q0 q1 q2 q3 consumables noValue boundGear; Order and Safety: rank limit",
    ["loot/junkMarks"] = "Selling: how most buyback; Marking: click scope icon tooltip; Marked by Themselves: grey cantWear old levels ruleMax",
    ["loot/bankMarks"] = "Banking: how where; Marking: click scope icon tooltip; Marked by Themselves: goods consumables recipes gems",
    ["loot/restock"] = "Reminders: city vendor chat minutes; Buying: buy kit",
    ["loot/gearCheck"] = "What It Checks: pole weapon broken dawnMissing dawnWorn; Ammo: ammo ammoBelow; Reminders: minutes",
    ["loot/foodBar"] = "What's On It: food water bandage health mana stone buffs hideEmpty; Bar: combat direction size",
    ["loot/taskList"] = "Items: stop where bars hideDone; Window: width size lock solid showEmpty hideCombat",
    ["hud/threat"] = "Show It In: world dungeons raids battlegrounds solo; Rows: title pets icons rank grow focus; "
        .. "Threat: percent amount status line; Color: mark mineOn+mineColor tankOn+tankColor; Size: width max height opacity",
    ["hud/swing"] = "Weapons: main off ranged show; Bars: time label spark deplete; Out of Range: range farAlpha; "
        .. "Color: colorBy mainColor offColor rangedColor; Size: width height spacing; The Game's Own: parry hideGame",
    ["hud/gcd"] = "Show It In: world dungeons raids battlegrounds combat; Icons: icons size stack direction; Timeline: window width fade hidden; "
        .. "Activity: bar barHeight summary",
    ["hud/focusCast"] = "What It Shows: icon name target time shield who fade; Your Interrupt: mark kick; Hide: hideFriendly hideShielded hideNotReady; "
        .. "Color: color waitColor shieldColor markColor; Size: width height; Sound: sound soundReady speech volume",
    ["hud/mouseRing"] = "Show It In: world dungeons raids battlegrounds combat; Ring: ring thick point trail; Sweeps: gcd cast; Look: size opacity colorBy+color",
    ["hud/crosshair"] = "Show It In: world dungeons raids battlegrounds combat hideMounted; Arms: top right bottom left length thickness gap outline; "
        .. "Middle: dot dotSize circle circleSize; Look: opacity colorBy+color; Out of Reach: recolor+farColor onlyFar spell",
    ["hud/coTank"] = "Show It In: world dungeons raids battlegrounds; Who: onlyTank name; Health Bar: showName classBar classText width height; "
        .. "Debuffs: debuffs filter maxIcons iconSize side stacks time tips",
    ["hud/healerMana"] = "Show It In: world dungeons raids battlegrounds; Rows: who self icons classText grow; Size: width max height opacity",
    ["hud/lowHealth"] = "Warning: below percent warning text textSize color edges sound; Buttons: stone health bandage out idle size combat",
    ["hud/campfire"] = "Show It In: world dungeons raids battlegrounds; What It Shows: show under bonuses fire size; Reminders: glow sound bag sit",
    ["bars/barSets"] = "What a Set Does: ranks macros binds clear; By Itself: fill logout",
    ["training/learned"] = "When: trainer passive seconds; What It Does: glow ranks",
    ["training/weaponSkills"] = "Show It In: world dungeons raids battlegrounds; Rows: show defense hideFull grow; Size: width max height opacity",
    ["crafts/recipeInfo"] = "What It Shows: skill reagents money history sources; Profit: cut low good; Place and Size: side gap width",
    ["crafts/queue"] = "Materials: own bank; Window: show dock lock width size",
    ["market/priceTips"] = "What It Shows: stack usual vendor age unknown rate; Numbers: style round leave",
    ["market/sell"] = "Price: mode percent amount matchOwn skipLone gap askBad badPercent; Auction: duration remember bid bidPercent; "
        .. "Picking and Posting: sort shiftClick postKey",
    ["best/slotMarks"] = "Where: character inspect; Item Level: itemLevel levelColor star; Enchants and Gaps: enchant missing empty from; "
        .. "Durability: durability durabilityBelow; Size: size",
    ["best/upgradeTips"] = "When: show hint; What It Says: why specs alts rank wanted",
    ["best/upgradeMarks"] = "Where: bags quests vendors loot rolls market; What It Marks: percent least star sets; Look: corner size",
    ["best/gearScore"] = "On Tooltips: tooltip itemLevel enchants against; Reading and Sharing: group nearby tellGroup tellGuild",
    ["best/characterPanel"] = "Place: place bisButton; What It Shows: score stats many caps against sets enchants gains manyGains",
    ["best/bisList"] = "Which Gear: phase ahead solo; Also Show: pvp crafts unknown",
    ["best/dropAlert"] = "What Counts: rank gain; When: rolls loot links; How It Tells You: bars sound chat",
    ["bags/bagWindow"] = "Slots: byType pack foldEmpty bottom special glow; Around the Window: keyring bagRow dock; "
        .. "Open by Itself: atVendor atMail atBank atAuction atTrade; Look: theme columns size gap scale alpha",
    ["bags/bankWindow"] = "Slots: sections foldEmpty columns size; Look: theme scale alpha",
    ["map/highlight"] = "What to Look For: herb ore chest quest crate other low instances; How It Shows: where size sound outline; Range: game range around",
    ["map/gatherLog"] = "What to Remember: herb ore pool chest crate other; What It Shows: mine shared world mini size miniSize" .. TRACKING,
    ["map/nodeSpots"] = "Which Spots: herb ore mine skilled classic; Where: world mini size miniSize" .. TRACKING,
    ["map/chestSpots"] = "Chests: crate alert sound; Where: world mini size miniSize" .. TRACKING,
    ["map/farm"] = "What to Gather: herb ore pool chest known shared; The Loop: reach stops minutes learned size" .. TRACKING,
    ["map/gatherShare"] = "Share With: guild group; What to Share: herb ore pool chest crate",
    ["map/townPins"] = "Services: mail inn bank auction repair stable flight vendor; Trainers: class myClass craft weapon riding; "
        .. "Others: battle guild spirit; Size: size mini miniSize",
    ["map/zoneInfo"] = "Where: panel map corner size combat; What It Says: levels places fishing nodes mine travel",
    ["map/waypoint"] = "Arrow: size width back time colors color hideCombat; Arriving: near sound alert; Pins: minimap mapPin game adopt",
    ["map/worldMarker"] = "Marker: size color name distance edge nearest; Fade and Hide: near mouse middle hideCombat",
    ["journal/questPins"] = "Which Quests: givers enders areas hideGrey hideRepeat; Size: size mini miniSize",
    ["journal/runLog"] = "A Run: start ends away; What It Keeps: quality who say",
    ["journal/runPanel"] = "What It Shows: compact loot hour bosses left deaths quests; Hide: hideTracker hideCombat hideEnd; Window: width size lock solid",
    ["journal/splits"] = "Compare: against ideal ahead; Open by Itself: auto raids dungeons; Window: width size lock solid",
    ["journal/rarePins"] = "Which Ones: mine classic killed hours; Pins: size mini",
    ["journal/rareAlert"] = "Alert: sound button mark minutes; Also: again dungeons dungeonSound",
    ["journal/libraryBooks"] = "On the Map: size mini; Nearby: near yards sound",
    ["consumes/bar"] = "Buttons: hideEmpty count time numbers textPlace textSize; Bar: combat size gap perRow direction",
    ["consumes/buffRemind"] = "Show It In: world dungeons raids battlegrounds group resting mounted; Your Buffs: food flask elixir weapon scroll carried own*; "
        .. "Your Group: others raid shared_*; When: when before readyCheck entering seconds; Icons: labels size textSize",
    ["consumes/raidReady"] = "What It Lists: show buffs prices alts gear durability; Opens by Itself: raids dungeons check seconds closeDone; "
        .. "Window: width size most thereColor lock",
    ["consumes/professionCooldowns"] = "Which Ones: craft_* alts; When One Is Ready: alert sound; List: show hideReady bars lock width size",
    ["class/tracking"] = "Which Tracking: world* dungeons* battlegrounds*; Any Tracking: gather fish; Button: size resting",
    ["class/blessings"] = "Show It In: party solo combat; Buttons: classes next hideDone listButton; Aura and Seal: aura aura1 aura2 seal seal1 seal2 rf; "
        .. "Blessings: greater many wait roles soon groups; Sharing: share accept; Look: time labels tips size gap perRow",
    ["class/raidDebuffs"] = "Show It In: world dungeons raids battlegrounds solo elites; "
        .. "Debuffs: armor faerie elements recklessness weakness tongues wisdom light crusader justice clap demo mark hit own; "
        .. "Marks: highlight stacks time under blink; Icons: size direction",
    ["class/stealth"] = "When: cat group resting stealthed; Look: icon size; Words: outText inText",
    ["class/druidMana"] = "Forms: cat bear travel aquatic moonkin caster; Bar: combat format color width height",
    ["class/petTracker"] = "Warnings: unhappy passive low lowAt; When: combat instances mounted; Look: icon size; Words: missingText passiveText lowText unhappyText",
}
G.LIST = GROUPS

-- { { title, tokens = { { key, color key or nil }, ... } }, ... }, read once
local parsed = {}
local function Parse(id)
    if parsed[id] == nil and GROUPS[id] then
        local list = {}
        for part in GROUPS[id]:gmatch("[^;]+") do
            local title, keys = part:match("^%s*(.-):%s*(.*)$")
            local g = { title = title, tokens = {} }
            for word in keys:gmatch("%S+") do
                local key, color = word:match("^([^+]+)%+(.+)$")
                g.tokens[#g.tokens + 1] = { key or word, color }
            end
            list[#list + 1] = g
        end
        parsed[id] = list
    end
    return parsed[id]
end

local function Id(f) return f.module.key .. "/" .. f.key end
local function Loose(o) return o.kind == "button" or o.kind == "note" or o.kind == "head" or not o.key end

-- The headings of a feature, for the search.
function G.Titles(f)
    local out = {}
    for _, g in ipairs(Parse(Id(f)) or {}) do out[#out + 1] = g.title end
    return out
end

local function Block(title) return { title = title, chips = {}, items = {} } end
local function Full(b) return #b.chips > 0 or #b.items > 0 end

local function Few(options)
    local places, rest = Block("Show It In"), Block()
    for _, o in ipairs(options) do
        if o.chip then places.chips[#places.chips + 1] = o else rest.items[#rest.items + 1] = { o = o } end
    end
    local out = {}
    if Full(places) then out[1] = places end
    if Full(rest) then out[#out + 1] = rest end
    return out
end

function G.Of(f)
    local options, groups = f.options or {}, Parse(Id(f))
    if not groups then return Few(options) end
    local first, last
    for i, o in ipairs(options) do if not Loose(o) then first, last = first or i, i end end
    local before, after = {}, {}        -- option -> the notes above it, the buttons after it
    local top, foot, more = Block(), Block(), Block("More")
    local prev
    for i, o in ipairs(options) do
        if not Loose(o) then prev = o
        elseif not first or i < first then top.items[#top.items + 1] = { o = o }
        elseif i > last then foot.items[#foot.items + 1] = { o = o }
        elseif o.kind == "button" then
            after[prev] = after[prev] or {}
            table.insert(after[prev], o)
        else
            for k = i + 1, last do
                if not Loose(options[k]) then
                    before[options[k]] = before[options[k]] or {}
                    table.insert(before[options[k]], o)
                    break
                end
            end
        end
    end

    local used, out = {}, { top }
    local function Add(b, o, color)
        used[o] = true
        if o.chip then b.chips[#b.chips + 1] = o return end
        for _, n in ipairs(before[o] or {}) do b.items[#b.items + 1] = { o = n } end
        if color then used[color] = true end
        b.items[#b.items + 1] = { o = o, with = color }
        for _, n in ipairs(after[o] or {}) do b.items[#b.items + 1] = { o = n } end
    end
    local function Each(key, fn)
        local start = key:match("^(.*)%*$")
        for _, o in ipairs(options) do
            if not Loose(o) and not used[o] and (o.key == key or start and o.key:sub(1, #start) == start) then fn(o) end
        end
    end
    for _, g in ipairs(groups) do
        local b = Block(g.title)
        for _, t in ipairs(g.tokens) do
            local color
            if t[2] then Each(t[2], function(o) color = o end) end
            Each(t[1], function(o) Add(b, o, color) end)
        end
        out[#out + 1] = b
    end
    for _, o in ipairs(options) do if not Loose(o) and not used[o] then Add(more, o) end end
    out[#out + 1] = more
    out[#out + 1] = foot
    for i = #out, 1, -1 do if not Full(out[i]) then table.remove(out, i) end end
    return out
end

function G.Check(f)
    local id, n, seen, many = Id(f), 0, {}, 0
    for _, b in ipairs(G.Of(f)) do
        if b.title == "More" then return id .. ": not in a group: " .. (b.items[1] or { o = b.chips[1] }).o.key end
        local function See(o)
            if seen[o] then return id .. ": twice: " .. tostring(o.key or o.label) end
            seen[o] = true; n = n + 1
        end
        for _, o in ipairs(b.chips) do local bad = See(o); if bad then return bad end end
        for _, e in ipairs(b.items) do
            local bad = See(e.o) or e.with and See(e.with)
            if bad then return bad end
            if e.with and e.with.kind ~= "color" then return id .. ": not a color: " .. e.with.key end
        end
    end
    for _, o in ipairs(f.options or {}) do if not Loose(o) then many = many + 1 end end
    if n ~= #(f.options or {}) then return ("%s: %d of %d options"):format(id, n, #f.options) end
    if many >= MANY and not GROUPS[id] then return ("%s has %d options: sort them into groups"):format(id, many) end
end
