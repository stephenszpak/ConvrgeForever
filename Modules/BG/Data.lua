-- BG Timers data: battleground IDs, map icon meanings, timings and strings.
-- Instance IDs are the 8th return of GetInstanceInfo().

local _, CF = ...
local D = {}
CF.BG = D

D.TEXT = {
    finalScore   = "Final %d - %d",      -- Alliance - Horde
    flagRespawn  = "Flags respawn",
    npcBuffs     = "NPC buffs x%d",
    allianceFlag = "Alliance flag",
    hordeFlag    = "Horde flag",
    atBase       = "at base",
    battleBegins = "Battle begins",
    enter        = "%s: enter",
    random       = "Random battleground",
}

-- Queue bars. The game has no icon for some WoW Forever battlegrounds, so these fill in.
D.QUEUE_ICONS = {
    [489]  = 134420,   -- Warsong Gulch (inv_misc_rune_07)
    [529]  = 133282,   -- Arathi Basin (inv_jewelry_amulet_07)
    [30]   = 133308,   -- Alterac Valley (inv_jewelry_necklace_21)
    [2997] = 237427,   -- Darkspear Islands (inv_misc_rune_14)
}
D.QUEUE_ICON_DEFAULT = 134400   -- question mark
D.PORT_ICON = 132327            -- Ability_TownWatch: the queue popped
D.START_ICON = 618859           -- achievement_challengemode_platinum
D.PVP_START_TIMER = 0           -- Enum.StartTimerType.PvPBeginTimer

-- Battlegrounds by instance ID.
D.AV  = { [30] = true, [2197] = true }                         -- Alterac Valley, Korrak's Revenge
D.WSG = { [489] = true, [2106] = true, [726] = true }          -- Warsong Gulch (both versions), Twin Peaks
D.AB  = { [529] = true, [2107] = true, [1681] = true, [2177] = true }   -- Arathi Basin variants

-- Seconds a node takes to change hands once assaulted. Anything not listed uses DEFAULT_CAPTURE.
D.CAPTURE = {
    [30]   = 300,   -- Alterac Valley (5 minutes on WoW Forever)
    [2197] = 241,   -- Korrak's Revenge
}
D.DEFAULT_CAPTURE = 60

-- Flag battlegrounds: seconds until the flags come back after a capture.
D.FLAG_RESPAWN = {
    [489] = 12, [2106] = 12, [726] = 12,   -- Warsong Gulch, Twin Peaks
    [2997] = 23,                           -- Darkspear Islands
}

-- Map icons (POI texture index) shown while a node is being taken, and who is taking it.
-- Pairs are Alliance assault / Horde assault.
D.POI_TEXTURE = 136441   -- Interface\Minimap\POIIcons
D.CONTESTED = {
    [4]   = "alliance", [14]  = "horde",   -- graveyard
    [9]   = "alliance", [12]  = "horde",   -- tower / bunker
    [17]  = "alliance", [19]  = "horde",   -- mine
    [22]  = "alliance", [24]  = "horde",   -- lumber mill
    [27]  = "alliance", [29]  = "horde",   -- blacksmith
    [32]  = "alliance", [34]  = "horde",   -- farm
    [37]  = "alliance", [39]  = "horde",   -- stables
    [137] = "alliance", [139] = "horde",   -- workshop
    [142] = "alliance", [144] = "horde",   -- hangar
    [147] = "alliance", [149] = "horde",   -- docks
    [152] = "alliance", [154] = "horde",   -- refinery
    [208] = "alliance", [209] = "horde",   -- market
    [213] = "alliance", [214] = "horde",   -- ruins
    [218] = "alliance", [219] = "horde",   -- shrine
}
D.FLAG_POI = 45   -- white flag icon

-- Score widgets (double status bar: left = Alliance, right = Horde).
D.SCORE_WIDGETS = {
    [1671] = true,   -- most node battlegrounds
    [2074] = true,   -- Deepwind Gorge
    [5153] = true,   -- Deephaul Ravine
    [1689] = true,   -- Temple of Kotmogu
    [7467] = true,   -- WoW Forever (Arathi Basin, Darkspear Islands)
}
-- Arathi Basin on WoW Forever ticks each team on its own: points per second by bases held.
D.AB_SCORE_WIDGET = 7467
D.AB_BASES_WIDGET = 1645   -- icon row: iconState 2 = held
D.AB_RATE = { 10 / 12, 10 / 9, 10 / 6, 10 / 3, 30 }
D.AB_STEP = 10             -- score moves in steps of 10
D.FLAG_CAP_JUMP = 65       -- a jump bigger than this is a flag/cart capture, not a tick

-- Alterac Valley NPC buffs (WoW Forever): 20 minutes after the gates open, each side's
-- NPCs get a buff stack for every tower/bunker it still has.
D.AV_BUFF_TIME = 1200
D.AV_TOWERS = {   -- destroyed-tower map icons, by the side that owned them
    alliance = { [1352] = true, [1355] = true, [1380] = true, [1389] = true },   -- Dun Baldar N/S, Icewing, Stonehearth bunkers
    horde    = { [1362] = true, [1377] = true, [1405] = true, [1528] = true },   -- East/West Frostwolf, Iceblood towers, Tower Point
}
D.AV_BUFF_SPELL = { alliance = 1334174, horde = 1334175 }   -- Might of the Alliance / Horde (for the icon)

-- Alterac Valley bosses and lieutenants, by NPC ID (as a string, the way it appears in a GUID).
D.AV_BOSSES = {
    ["11946"] = { name = "Drek'Thar",  side = "horde",    icon = 236452 },
    ["11948"] = { name = "Vanndar",    side = "alliance", icon = 236444 },
    ["11947"] = { name = "Galvangar",  side = "horde",    icon = 236452 },
    ["11949"] = { name = "Balinda",    side = "alliance", icon = 236447 },
    ["13419"] = { name = "Ivus",       side = "alliance", icon = 874581 },
    ["13256"] = { name = "Lokholar",   side = "horde",    icon = 1373132 },
}
D.BOSS_PREFIX = "CFBG"     -- addon message prefix for sharing boss health
D.BOSS_TIMEOUT = 20        -- seconds without news before a boss bar goes away
