-- Sidebar search: words people might type for each page, and the matcher.
--
-- The window makes one entry per page (Window.lua, SearchEntries): the
-- section's title, the page's label, the module's description, the keywords
-- below and, once a page has been opened, the labels of its checkboxes and
-- headers (W.capture). Every word typed has to be found somewhere in an entry.
-- KEYWORDS is keyed "section/page"; list the settings a page holds by name,
-- plus words someone would use who doesn't know what we called it.

local _, CF = ...
local S = {}
CF.Search = S

S.KEYWORDS = {
    ["home/home"] = { "start", "overview", "shortcuts", "dashboard" },
    ["general/general"] = { "modules", "features", "turn on", "turn off", "enable", "disable", "reload",
        "switch everything off", "reset", "set up", "first time" },
    ["general/look"] = { "minimap button", "game menu", "escape menu", "ESC", "accent color", "class color", "colour", "red", "blue", "border color", "Horde", "theme", "font", "gradient", "bar style", "bar texture", "dark mode", "appearance", "EllesmereUI", "about", "version",
        "report", "errors" },
    ["general/layout"] = { "move", "unlock", "position", "scale", "size", "resize", "anchor", "saved layouts", "reset positions",
        "drag", "HUD", "on screen" },
    ["general/profiles"] = { "profile", "copy settings", "export", "import", "share", "per character", "backup", "alts" },

    ["stash/search"] = { "find item", "item counts", "where is", "bags", "bank", "inventory", "alts" },
    ["stash/chars"] = { "characters", "forget character", "delete character", "alts", "bank scanned" },
    ["stash/settings"] = { "tooltips", "show item counts in tooltips", "include equipped items",
        "show Warband bank", "other rulesets", "other factions", "account bank" },

    ["qol/vendors"] = { "repair", "auto repair", "auto sell", "sell junk", "greys", "vendor", "merchant", "buy stack", "bulk buy" },
    ["qol/loot"] = { "auto loot", "delete", "bind on pickup", "lockbox", "lockpicking" },
    ["qol/quests"] = { "accept quests", "hand in", "turn in", "gossip", "NPC", "quest links", "share quest", "party chat", "progress", "who" },
    ["qol/group"] = { "summon", "resurrect", "release", "duel", "invite", "disband", "layer", "free for all", "whisper" },
    ["qol/interface"] = { "errors", "cinematics", "movies", "mute", "sounds", "tooltips", "IDs", "zone text", "hide", "bag bar", "tutorials", "achievement pop-ups", "drunk", "blur", "screenshot" },
    ["qol/alerts"] = { "durability", "talent points", "combat timer", "combat alert", "reminder" },

    ["ui/tooltips"] = { "tooltip", "IDs", "copy", "link", "Wowhead", "mana efficiency", "heal per mana", "spell ranks" },
    ["ui/creatures"] = { "mob", "NPC", "abilities", "armor", "immune", "resistance", "pet family", "elite", "rare", "alert" },
    ["ui/chat"] = { "spam", "filter", "trade", "gold sellers", "boosts", "zones", "thank you", "names" },
    ["ui/topbar"] = { "bar", "clock", "FPS", "latency", "friends", "guild", "info bar" },
    ["ui/windows"] = { "minimap", "button bag", "button drawer", "move windows", "resize", "CVar", "console", "HDR" },
    ["eui/colors"] = { "palette", "recolor", "theme", "gradient", "restore" },
    ["eui/windows"] = { "skin", "art", "guild bank", "tabard", "channels" },

    ["progress/bars"] = { "XP bar", "experience", "rested", "quest XP", "reputation bar", "faction", "pet" },
    ["progress/rate"] = { "XP per hour", "time to level", "leveling", "ding", "level history", "compare characters", "session" },
    ["progress/group"] = { "party XP", "group XP", "levels", "raid" },
    ["progress/watch"] = { "reputation", "currency", "items", "track", "goal", "farm" },

    ["hud/threat"] = { "threat meter", "aggro", "warning", "tank" },
    ["hud/swing"] = { "swing timer", "auto attack", "main hand", "off hand", "auto shot", "seal", "heroic strike", "queued attack", "parry", "clip", "enemy swing" },
    ["hud/casts"] = { "global cooldown", "GCD", "focus cast bar", "interrupt", "spell queue window", "latency", "recent casts", "downtime", "activity", "kick", "lag" },
    ["hud/cursor"] = { "crosshair", "mouse ring", "cursor", "cooldown", "out of range", "mouse trail", "lock cursor", "window", "second screen" },
    ["hud/group"] = { "co-tank", "healer mana", "drinking", "damage meter" },
    ["hud/health"] = { "low health", "healthstone", "campfire", "camp", "sleeping bag", "bonfire", "healing potion", "bandage", "Camp Benefits", "Well-Rested", "sit" },
    ["raid/markers"] = { "raid markers", "target marker", "world marker", "skull", "raid icons", "ready check", "pull timer", "countdown", "raid leader", "assistant", "flare" },
    ["raid/probe"] = { "recorder", "record a fight", "boss", "hidden values", "secret", "what addons can see", "raid night", "test" },
    ["raid/probeLog"] = { "fight probe", "copy recordings", "recorded fights", "export", "paste", "clear" },
    ["training/planner"] = { "trainer", "training cost", "next level", "level up", "new spells", "spellbook", "mini bar" },
    ["training/learned"] = { "just learned", "trainer popup", "new abilities", "lower ranks", "replace" },
    ["training/skills"] = { "weapon skill", "weapon master", "defense", "grimoire", "demon book" },
    ["training/talents"] = { "talent build", "talent tree", "respec", "import talents", "next talent", "talent planner", "share build", "follow build" },
    ["crafts/recipes"] = { "profession", "recipe", "skill up", "leveling a profession", "recipe finder", "unlearned", "thresholds" },
    ["crafts/window"] = { "crafting", "crafting window", "profession window", "profit", "craft cost", "craft queue", "materials", "reagents", "favorites", "craft timer", "shopping list" },
    ["crafts/crafters"] = { "alts' professions", "guild crafters", "who can make", "craft order", "tip" },
    ["crafts/gathering"] = { "tracking", "find herbs", "find minerals", "node tooltip", "herbs", "ore" },
    ["crafts/enchanting"] = { "disenchant", "enchant", "trade window" },
    ["market/prices"] = { "auction house", "auction price", "scan", "price", "Auctionator", "guild prices", "TSM" },
    ["market/tooltips"] = { "bag worth", "stack price", "tooltip price", "materials cost", "profit", "vendor price", "crate", "cheapest", "hand in" },
    ["market/selling"] = { "sell", "post", "undercut", "cancel auctions", "my auctions", "duration", "deposit" },
    ["market/buying"] = { "watch list", "sniper", "deals", "upgrades", "crates", "writs", "buy", "keep gold", "vendor finds", "waylaid crate", "hand-ins" },
    ["market/ledger"] = { "ledger", "sales", "purchases", "profit", "price chart", "mail", "farm" },
    ["best/weights"] = { "stat weights", "spec", "healer mana", "hit cap", "spell power", "attack power", "Pawn", "import weights" },
    ["best/upgrades"] = { "upgrade", "upgrade arrow", "percent", "quest reward", "tooltip" },
    ["best/lists"] = { "best in slot", "BiS", "upgrade route", "enchant planner", "wishlist", "where it drops", "drop alert", "pre-raid", "route", "planned enchants" },
    ["best/score"] = { "gear score", "group gear", "item level" },
    ["best/character"] = { "character panel", "inspect", "missing enchants", "item level", "paperdoll", "caps", "set bonus", "inspected players" },
    ["bags/window"] = { "bag window", "one bag", "bank", "guild bank", "reagent bag", "keyring", "columns", "slot size", "bank away", "guild log" },
    ["bags/sections"] = { "sort bags", "bag sections", "categories", "sort" },
    ["bags/marks"] = { "item level", "bind on equip", "junk coin", "padlock", "lock item", "keep list" },
    ["journal/quests"] = { "quest list", "quest history", "quest chain", "quest giver", "quest pins", "nameplate", "party progress" },
    ["journal/dungeons"] = { "dungeon journal", "boss loot", "recipe drops", "blueprints", "raid", "bosses", "drops", "kill count", "quartermaster", "pvp gear", "honor gear", "battleground rewards" },
    ["journal/runs"] = { "run panel", "speedrun", "splits", "best time", "dungeon timer", "boss kills" },
    ["journal/rares"] = { "rare", "rare alert", "rare spawn" },
    ["journal/collections"] = { "attunement", "key", "library book", "sleeping bag", "collections", "fish", "dishes" },
    ["map/world"] = { "world map", "unexplored", "fog", "reveal", "zone levels", "coordinates", "fishing skill", "quest area", "map fade" },
    ["map/places"] = { "map pins", "trainer", "mailbox", "innkeeper", "bank", "flight master", "find an NPC", "vendor", "dungeon entrance", "raid entrance", "spirit healer", "/cf find" },
    ["map/zone"] = { "zone info", "zone levels", "dungeons", "fishing skill", "herbs", "mining", "neighbouring zones", "boats" },
    ["map/waypoint"] = { "marker", "diamond", "quest marker", "waypoint", "arrow", "coordinates", "/way", "route", "RestedXP", "Zygor", "Polestar" },
    ["map/travel"] = { "flight timer", "flight path", "land early", "boat", "zeppelin", "lava", "flight point", "tram" },
    ["map/objects"] = { "share", "gathering log", "gathering route", "live sharing", "minimap", "tracking", "/cf gather", "herbs", "ore", "mining", "herbalism", "chest", "gathering", "nodes", "highlight", "sparkle", "quest objects" },
    ["bars/sets"] = { "action bars", "save bars", "load bars", "backup", "undo", "share", "import", "export", "keybinds", "dungeon", "battleground", "new character", "log out" },
    ["bars/spells"] = { "spells on no bar", "rank", "new ranks", "downrank", "missing spells", "new spells", "auto push" },
    ["bars/macros"] = { "macro", "health macro", "mana", "food macro", "bandage", "trinket", "focus macro", "healthstone", "drink", "potion", "mana gem", "extra lines" },
    ["bars/library"] = { "macro library", "macro builder", "share macro", "import macro", "my macros", "focus interrupt", "click casting", "click cast", "mouse buttons", "mouseover" },
    ["gear/bars"] = { "trinket bar", "trinket queue", "trinket ready", "set bar", "cooldown" },
    ["gear/swaps"] = { "automatic swaps", "resting", "form", "stance", "exclusions", "equip" },
    ["consumes/bar"] = { "consumable bar", "buttons", "potions", "flask", "item bar", "hotkey", "key binding" },
    ["consumes/remind"] = { "buff reminders", "missing buffs", "food", "flask", "weapon enchant", "profession cooldown",
        "elixir", "scroll", "class buffs", "raid buffs", "poison", "imbue", "transmute", "mooncloth", "salt shaker" },
    ["consumes/ready"] = { "raid ready", "checklist", "what is missing", "durability", "repair", "bank", "mail", "ready check", "share kit", "import kit",
        "export kit", "send to group" },
    ["class/shared"] = { "pet", "passive", "unhappy", "tracking", "stealth" },
    ["class/druid"] = { "druid mana", "five second rule", "powershift" },
    ["class/blessings"] = { "blessing", "aura", "seal", "righteous fury", "greater blessing", "might", "wisdom", "kings", "buff bar" },
    ["class/debuffs"] = { "raid debuffs", "sunder", "faerie fire", "curse", "judgement", "expose armor", "demoralizing shout", "scorch" },

    ["loot/feed"] = { "loot feed", "loot window", "gold per hour", "farm zones", "loot alert", "farming" },
    ["loot/rolls"] = { "need", "greed", "roll bars", "who rolled", "winner", "bind on equip" },
    ["loot/bags"] = { "bag space", "free slots", "cheapest item", "destroy", "delete", "junk", "keep list", "protect" },
    ["loot/bank"] = { "bank", "mail", "alts", "send", "mark", "mail expiry" },
    ["loot/reminders"] = { "restock", "Undermine Real", "healthstone", "bandage", "food", "drink", "quest items", "weapon missing", "fishing pole", "Argent Dawn Commission" },
    ["loot/tasks"] = { "to do", "shopping list", "notes" },

    ["fishing/overview"] = { "where you are", "fishing skill", "fishing gear", "pole", "lure", "catches" },
    ["fishing/zones"] = { "zone skill guide", "fishing level", "where to fish", "fish by zone" },
    ["fishing/spots"] = { "pools", "schools", "fishing spots", "nodes" },
    ["fishing/session"] = { "catch log", "top catches", "fish per hour", "session stats" },
    ["fishing/extras"] = { "splash", "bobber", "volume", "sound", "auto loot", "fishing gear", "swap back", "louder" },
    ["fishing/settings"] = { "double-click cast", "double right-click", "auto lure", "casting", "swapping",
        "pole swap", "one key", "one button", "cast key", "catch", "fishing gear swap", "keybind", "display" },

    ["carrot/carrot"] = { "Carrot on a Stick", "mount", "mounted", "dismount", "trinket swap", "riding speed",
        "chat message on each swap" },

    ["controller/controller"] = { "gamepad", "pad", "Xbox", "PlayStation", "DualSense", "Steam Deck", "ConsolePort",
        "face buttons", "A B X Y", "trigger", "modifier", "without holding", "keybind", "cast", "jump", "interact",
        "paddles", "stick press", "L3", "R3", "soft target" },

    ["gear/sets"] = { "your sets", "equipment sets", "on-use trinket", "big pull", "swap gear", "take off",
        "after combat", "kind", "outfit" },
    ["gear/slayer"] = { "slayer sets", "beast slaying", "demon slaying", "undead", "mob type", "teach mob",
        "bar glows", "loot slayer item" },
    ["gear/extras"] = { "item tooltips", "which sets an item is in", "group roles", "tank", "healer", "dps",
        "role offer", "weapon imbues", "shaman imbue", "windfury", "flametongue", "auto slayer" },
    ["gear/options"] = { "gear bar", "show the gear bar", "lock the bar", "menus open", "chat message", "sound",
        "on-screen message", "only in dungeons and raids", "ready alerts", "on-use items", "keybind" },

    ["gold/session"] = { "money", "gold per hour", "earned", "spent", "by source", "session" },
    ["gold/daily"] = { "money", "net gold per day", "daily", "chart", "range", "income", "expenses", "alts" },
    ["gold/zones"] = { "farming zones", "best zones", "gold per hour by zone", "where to farm" },
    ["gold/history"] = { "past sessions", "session history", "farming runs" },
    ["gold/settings"] = { "gold widget", "show gold widget", "lock position", "current zone line",
        "show total gold held", "total for", "per hour", "vendor value", "daily totals", "mail", "leave out gold sent by mail" },

    ["played/characters"] = { "alts", "dashboard", "professions", "item level", "durability", "raid lockouts", "rested", "bag space" },
    ["played/played"] = { "/played", "played time", "time played", "total time", "hours played", "days played",
        "playtime", "characters", "alts", "all rulesets", "hide /played message", "ask at login",
        "remove character", "set time", "leave out of total" },

    ["lfg/lfg"] = { "group finder", "looking for group", "find group", "elite quests", "dungeon quests",
        "group quests", "quest log", "eye button", "whisper", "party" },

    ["bg/bg"] = { "battleground", "pvp", "timers", "capture timers", "node timers", "final score", "Warsong Gulch",
        "flag carriers", "Arathi Basin", "Alterac Valley", "AV bosses", "queue timer", "bars", "bar width",
        "bar height", "grow upward", "show icons", "colors", "style", "countdown" },

    ["bg/battles"] = { "battleground", "pvp", "enemy team", "enemy players", "enemy classes", "scoreboard", "click to target", "results" },
    ["bg/history"] = { "battleground", "pvp", "history", "results", "wins", "losses", "win rate", "honor", "killing blows", "damage", "healing",
        "matches", "statistics", "clear history" },
    ["bg/world"] = { "pvp flag", "world pvp", "flagged", "/pvp", "pvp timer", "enemy players", "nearby enemies", "enemy alert", "nameplates",
        "kill on sight", "KOS", "class icons", "guild names", "ganked" },
    ["bg/kos"] = { "kill on sight", "KOS", "kill list", "hit list", "enemy player", "note", "last seen", "alert" },
    ["turnin/turnin"] = { "turn in", "hand in", "repeatable quests", "auto turn in", "scourgestones", "Argent Dawn",
        "Alterac Valley", "storm crystals", "armor scraps", "supplies", "Timbermaw", "feathers", "coins", "Zandalar",
        "twilight texts", "Darkmoon Faire", "junkboxes", "reputation", "rep grind", "quest items" },

    ["consumes/kit"] = { "raid kit", "consumables", "flasks", "elixirs", "potions", "food", "buff food", "well fed",
        "weapon oil", "sharpening stone", "protection potions", "reagents", "ready check reminder",
        "item tooltip line", "raid extras", "missing buffs", "spec" },
    ["consumes/shop"] = { "shopping list", "auction house", "prices", "buy", "cost", "count alts and Warband bank" },

    -- Class tabs (only your class's appear)
    ["class/totems"] = { "shaman", "totem range", "totem timers", "how far from totems", "arrow", "out of range sound",
        "buff totem" },
    ["class/maelstrom"] = { "shaman", "Maelstrom Weapon", "proc alert", "spell alert", "overlay", "lightning",
        "stacks", "pulse", "sound", "size", "opacity", "tint" },
    ["class/pet"] = { "hunter", "pet abilities", "pet ranks", "pet training", "beast training", "your pet",
        "teachers tooltip", "chat alert" },
    ["class/taming"] = { "hunter", "tame beast", "taming", "which beast teaches", "learn ability", "ranks",
        "beasts to check", "only my zone" },
    ["class/rares"] = { "hunter", "rare pets", "rare beasts", "rare spawns", "hide tamed", "map pins", "waypoint", "TomTom" },
    ["class/hawks"] = { "hunter", "Summon Hawk", "hawk timer", "hawks", "18 seconds", "totem slot", "bar color",
        "tenths", "sound when a hawk ends" },
}

local function Has(text, word)
    return text and text:lower():find(word, 1, true) ~= nil
end

local function Words(query)
    local words = {}
    for w in strtrim(query or ""):lower():gmatch("%S+") do words[#words + 1] = w end
    return words
end
S.Words = Words

-- entries = { { title, label, desc, phrases = { ... }, order, ... } }
-- Returns the entries that match every word, best first, each with .score and .hit
-- (the phrase to show as the reason it matched).
function S.Find(entries, query)
    local words = Words(query)
    if #words == 0 then return {} end
    local out = {}
    for _, e in ipairs(entries) do
        local score, hit, ok = 0, nil, true
        for wi, w in ipairs(words) do
            local best = 0
            if Has(e.title, w) then best = 10 end
            if Has(e.label, w) then best = math.max(best, 8) end
            for _, ph in ipairs(e.phrases) do
                if Has(ph, w) then
                    best = math.max(best, 4)
                    if wi == 1 and not hit then hit = ph end
                end
            end
            if best == 0 and Has(e.desc, w) then best = 1 end
            if best == 0 then ok = false; break end
            score = score + best
        end
        if ok then
            e.score, e.hit = score, hit
            out[#out + 1] = e
        end
    end
    table.sort(out, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.order < b.order
    end)
    return out
end
