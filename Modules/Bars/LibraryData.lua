-- The macro library: every ready-made macro, and the spells they use.
--
-- MACROS: { key, who, name, text, tip, pet = true }
--   who    class file names it's for ("HUNTER WARLOCK"), or "ALL"
--   text   {139}           a spell by ID, as the client calls it; every one has to be known
--          {5487|9634}     the last of these you know
--          {form:768}      that form's or stance's number on your bar
--          {pet:19244}     a spell of your pet's
--          {mount}         a mount you have
--          {HEAL} {HURT} {FOCUS}   the targets in SETS
--          A line that starts with "?" may be left out when the text gets too long (last one first).
--          "#showtooltip" goes on top by itself.
--   tip    what it does
-- SPELLS[id] = the level it's learned at, 0 for a talent without one. The list is written, and every ID
-- checked against this client's spells, by tools/macro_spells.py. Ranks don't matter: a macro
-- names the spell, which casts the highest one you know.

local _, CF = ...
local D = {}
CF.MacroLibrary = D

D.SETS = {
    HEAL = "[@mouseover,help,nodead][help,nodead][@player]",
    HURT = "[@mouseover,harm,nodead][]",
    FOCUS = "[@focus,harm,nodead][]",
}

local HEAL = " on your mouseover, then your target, then yourself."
local FOCUS = " your focus, or your target if you have no hostile focus."

D.MACROS = {
    -- Everyone
    { "attack", "ALL", "Attack", "/startattack [harm,nodead]", "Starts attacking your target. Won't toggle off if you "
        .. "press it twice." },
    { "next", "ALL", "Next Enemy", "/cleartarget [dead][help]\n/targetenemy [noexists]\n/startattack [harm,nodead]",
        "Keeps your target while it's alive, otherwise attacks the nearest enemy." },
    { "assist", "ALL", "Assist", "/assist [@focus,help,nodead][@target]", "Assists your focus, or your target if you have "
        .. "no friendly focus." },
    { "focus", "ALL", "Set Focus", "/clearfocus [mod:shift]\n/stopmacro [mod:shift]\n/focus [@mouseover,exists][@target]",
        "Focuses your mouseover, or your target. Shift clears your focus." },
    { "skull", "ALL", "Skull", "/tm [@mouseover,harm,nodead][] !8", "Marks your mouseover or target with a skull. Raids "
        .. "require lead or assist." },
    { "stop", "ALL", "Stop", "/stopcasting\n/stopattack", "Stops casting and attacking." },
    { "trinkets", "ALL", "Trinkets", "/use [mod:shift] 14; 13", "Uses your top trinket, or the bottom one with Shift." },
    { "mount", "ALL", "Mount", "/cast [nomounted,nocombat] {mount}\n/dismount [mounted]", "Mounts or dismounts, using your "
        .. "first favorite." },
    { "leave", "ALL", "Leave Form", "/cancelform\n/dismount", "Cancels your form and dismounts." },

    -- Warrior
    { "charge", "WARRIOR", "Charge", "/startattack [harm,nodead]\n/cast [nostance:{form:2457}] {2457}; {100}",
        "Switches to Battle Stance if needed, then Charges on the next press. Out of combat only." },
    { "intercept", "WARRIOR", "Charge In", "/startattack [harm,nodead]\n/cast [nocombat,nostance:{form:2457}] {2457}; [nocombat] {100}; [nostance:{form:2458}] {2458}; {20252}",
        "Charges out of combat or Intercepts in combat, switching stance if needed." },
    { "pummel", "WARRIOR", "Interrupt", "/cast [stance:{form:2458},@focus,harm,nodead][stance:{form:2458}] {6552}; {FOCUS} {72}",
        "Pummel in Berserker Stance, Shield Bash in the others, at" .. FOCUS },
    { "shieldbash", "WARRIOR", "Shield Bash", "/cast {FOCUS} {72}", "Shield Bash at" .. FOCUS },
    { "taunt", "WARRIOR", "Taunt", "/cast [nostance:{form:71}] {71}; {HURT} {355}",
        "Switches to Defensive Stance if needed, then Taunts your mouseover or target." },
    { "overpower", "WARRIOR", "Overpower", "/cast [nostance:{form:2457}] {2457}; {7384}", "Switches to Battle Stance if "
        .. "needed, then casts Overpower." },
    { "whirlwind", "WARRIOR", "Whirlwind", "/startattack [harm,nodead]\n/cast [nostance:{form:2458}] {2458}; {1680}", "Switches "
        .. "to Berserker Stance if needed, then casts Whirlwind." },
    { "hamstring", "WARRIOR", "Hamstring", "/startattack [harm,nodead]\n/cast [stance:{form:71}] {2457}; {1715}", "Leaves "
        .. "Defensive Stance if needed, then Hamstring." },
    { "block", "WARRIOR", "Shield Block", "/cast [nostance:{form:71}] {71}; {2565}", "Switches to Defensive Stance if "
        .. "needed, then casts Shield Block." },
    { "wall", "WARRIOR", "Shield Wall", "/cast [nostance:{form:71}] {71}; {871}", "Switches to Defensive Stance if needed, "
        .. "then casts Shield Wall." },
    { "berserk", "WARRIOR", "Berserker Rage", "/cast [nostance:{form:2458}] {2458}; {18499}", "Switches to Berserker "
        .. "Stance if needed, then casts Berserker Rage." },
    { "reckless", "WARRIOR", "Recklessness", "?/use 13\n?/use 14\n/cast [nostance:{form:2458}] {2458}; {1719}", "Both "
        .. "trinkets and Recklessness, switching to Berserker Stance if needed." },
    { "sunder", "WARRIOR", "Sunder", "/startattack [harm,nodead]\n/cast {7386}", "Starts your attack along with Sunder Armor." },

    -- Rogue
    { "kick", "ROGUE", "Kick", "/cast {FOCUS} {1766}", "Kick at" .. FOCUS },
    { "opener", "ROGUE", "Opener", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {1833}; {1752}", "Cheap Shot "
        .. "from stealth, Sinister Strike otherwise." },
    { "ambush", "ROGUE", "Ambush", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {8676}; {53}", "Ambush from "
        .. "stealth, Backstab otherwise. Both need a dagger." },
    { "sap", "ROGUE", "Sap", "/cast [nostealth,nocombat] {1784}; {6770}", "Enters stealth if needed, then Saps." },
    { "stealth", "ROGUE", "Stealth", "/cast [nostealth,nocombat] {1784}", "Enters stealth. Won't toggle it off if you "
        .. "press it twice." },
    { "vanish", "ROGUE", "Vanish", "/stopattack\n/cast {1856}", "Stops attacking first, so a swing doesn't break Vanish." },
    { "gouge", "ROGUE", "Gouge", "/stopattack\n/cast {1776}", "Stops attacking first, so a swing doesn't break Gouge." },
    { "blind", "ROGUE", "Blind", "/cast {FOCUS} {2094}", "Blind on" .. FOCUS },
    { "finish", "ROGUE", "Finish", "/cast [mod:shift] {5171}; {2098}", "Eviscerate, or Slice and Dice with Shift." },
    { "coldblood", "ROGUE", "Cold Blood", "/cast {14177}\n/cast {2098}", "Cold Blood, then Eviscerate. Press again if only "
        .. "the first fires." },
    { "pickpocket", "ROGUE", "Pick Pocket", "/cast [stealth] {921}; [nocombat] {1784}", "Enters stealth if needed, then "
        .. "Pick Pocket." },

    -- Priest
    { "flashheal", "PRIEST", "Flash Heal", "/cast {HEAL} {2061}", "Flash Heal" .. HEAL },
    { "greaterheal", "PRIEST", "Greater Heal", "/cast {HEAL} {2060}", "Greater Heal" .. HEAL },
    { "renew", "PRIEST", "Renew", "/cast {HEAL} {139}", "Renew" .. HEAL },
    { "shield", "PRIEST", "Shield", "/cast {HEAL} {17}", "Power Word: Shield" .. HEAL },
    { "dispel", "PRIEST", "Dispel", "/cast [@mouseover,exists,nodead][exists,nodead][@player] {527}",
        "Dispels your mouseover, then your target, then yourself. On enemies, removes a buff." },
    { "disease", "PRIEST", "Cure Disease", "/cast {HEAL} {528|552}", "Your best disease cure" .. HEAL },
    { "fearward", "PRIEST", "Fear Ward", "/cast {HEAL} {6346}", "Fear Ward" .. HEAL },
    { "infusion", "PRIEST", "Power Infusion", "/cast {HEAL} {10060}", "Power Infusion" .. HEAL },
    { "innerfocus", "PRIEST", "Inner Focus", "/cast {14751}\n/cast {HEAL} {2060}", "Inner Focus, then a free Greater Heal" .. HEAL .. " "
        .. "Press again if only the first fires." },
    { "silence", "PRIEST", "Silence", "/stopcasting\n/cast {FOCUS} {15487}", "Cancels your cast and silences" .. FOCUS },
    { "shackle", "PRIEST", "Shackle", "/cast {FOCUS} {9484}", "Shackle Undead on" .. FOCUS },
    { "scream", "PRIEST", "Scream", "/stopcasting\n/cast {8122}", "Cancels your cast to scream right away." },
    { "pain", "PRIEST", "Pain", "/cast {HURT} {589}", "Shadow Word: Pain on your mouseover or target." },
    { "mindflay", "PRIEST", "Mind Flay", "/cast [nochanneling:{15407}] {15407}", "Mind Flay that you can spam without "
        .. "clipping the channel." },
    { "wand", "PRIEST MAGE WARLOCK", "Wand", "/cast !{5019}", "Starts your wand. Won't toggle off if you press it twice." },
    { "resurrect", "PRIEST", "Resurrect", "/cast [@mouseover,help,dead][] {2006}", "Resurrection on your dead mouseover or "
        .. "target." },

    -- Mage
    { "counterspell", "MAGE", "Counterspell", "/stopcasting\n/cast {FOCUS} {2139}", "Cancels your cast and counters" .. FOCUS },
    { "polymorph", "MAGE", "Polymorph", "/cast {FOCUS} {118}", "Polymorph on" .. FOCUS },
    { "decurse", "MAGE", "Decurse", "/cast {HEAL} {475}", "Remove Lesser Curse" .. HEAL },
    { "iceblock", "MAGE", "Ice Block", "/cancelaura {11958}\n/stopcasting\n/cast {11958}", "Cancels your cast for Ice "
        .. "Block. Press again to cancel it early." },
    { "blink", "MAGE", "Blink", "/stopcasting\n/cast {1953}", "Cancels your cast to Blink right away." },
    { "nova", "MAGE", "Frost Nova", "/stopcasting\n/cast {122}", "Cancels your cast to freeze everything around you right "
        .. "away." },
    { "blizzard", "MAGE", "Blizzard", "/cast [@cursor] {10}", "Blizzard at your cursor, with no second click." },
    { "flamestrike", "MAGE", "Flamestrike", "/cast [@cursor] {2120}", "Flamestrike at your cursor, with no second click." },
    { "missiles", "MAGE", "Arcane Missiles", "/cast [nochanneling:{5143}] {5143}", "Arcane Missiles that you can spam "
        .. "without clipping the channel." },
    { "pompyro", "MAGE", "Instant Pyro", "?/use 13\n?/use 14\n/cast {12043}\n/cast {11366}", "Both trinkets, Presence of "
        .. "Mind and an instant Pyroblast. Press again if not everything fires." },
    { "arcanepower", "MAGE", "Arcane Power", "/use 13\n/use 14\n/cast {12042}", "Arcane Power with both trinkets." },
    { "conjure", "MAGE", "Conjure", "/cast [mod:shift] {587}; {5504}", "Conjures water, or food with Shift." },

    -- Warlock
    { "bolt", "WARLOCK", "Shadow Bolt", "/petattack [harm,nodead]\n/cast {686}", "Shadow Bolt, and sends your demon to attack." },
    { "spelllock", "WARLOCK", "Spell Lock", "/cast {FOCUS} {pet:19244}", "Your felhunter's Spell Lock at" .. FOCUS, pet = true },
    { "seduce", "WARLOCK", "Seduce", "/cast {FOCUS} {pet:6358}", "Your demon's Seduction on" .. FOCUS, pet = true },
    { "sacrifice", "WARLOCK", "Sacrifice", "/stopcasting\n/cast {pet:7812}", "Cancels your cast and sacrifices your "
        .. "voidwalker for its shield.", pet = true },
    { "fear", "WARLOCK", "Fear", "/cast {FOCUS} {5782}", "Fear on" .. FOCUS },
    { "banish", "WARLOCK", "Banish", "/cast {FOCUS} {710}", "Banish on" .. FOCUS },
    { "coil", "WARLOCK", "Death Coil", "/stopcasting\n/cast {FOCUS} {6789}", "Cancels your cast and uses Death Coil on" .. FOCUS },
    { "corruption", "WARLOCK", "Corruption", "/cast {HURT} {172}", "Corruption on your mouseover or target." },
    { "amplify", "WARLOCK", "Amplified Agony", "/cast {18288}\n/cast {980}", "Amplify Curse, then Bane of Agony. Press "
        .. "again if only the first fires." },
    { "rain", "WARLOCK", "Rain of Fire", "/cast [@cursor] {5740}", "Rain of Fire at your cursor, with no second click." },
    { "drainsoul", "WARLOCK", "Drain Soul", "/cast [nochanneling:{1120}] {1120}", "Drain Soul that you can spam without "
        .. "clipping the channel." },
    { "demons", "WARLOCK", "Demons", "#showtooltip\n/cast [mod:shift] {697}; [mod:ctrl] {712}; [mod:alt] {691}; {688}",
        "Summons your imp. Shift: voidwalker. Ctrl: succubus. Alt: felhunter." },
    { "newdemon", "WARLOCK", "Quick Voidwalker", "/cast {18708}\n/cast {697}", "Fel Domination, then a quick voidwalker." },

    -- Hunter
    { "pet", "HUNTER WARLOCK", "Pet", "/petattack [nomod,@mouseover,harm,nodead][nomod,harm,nodead]\n/petpassive [mod:shift]\n/petfollow [mod:shift]",
        "Sends your pet at your mouseover or target. Shift recalls it and sets it to Passive." },
    { "mark", "HUNTER", "Mark", "/petattack [harm,nodead]\n/cast {1130}", "Casts Hunter's Mark and sends your pet in." },
    { "arcaneshot", "HUNTER", "Arcane Shot", "/cast !{75}\n/cast {3044}", "Arcane Shot that also starts Auto Shot without "
        .. "toggling it off." },
    { "multishot", "HUNTER", "Multi-Shot", "/cast !{75}\n/cast {2643}", "Multi-Shot that also starts Auto Shot without "
        .. "toggling it off." },
    { "melee", "HUNTER", "Melee", "/startattack [harm,nodead]\n/cast {1495}\n/cast {2973}", "Mongoose Bite when available "
        .. "after a dodge, plus Raptor Strike." },
    { "petcare", "HUNTER", "Pet Care", "/cast [mod:shift][@pet,dead] {982}; [nopet] {883}; {136}",
        "Calls, mends or revives your pet as needed. Hold Shift to revive one that despawned." },
    { "feign", "HUNTER", "Feign Death", "/stopattack\n/petfollow\n/cast {5384}", "Stops attacking, calls your pet back and "
        .. "Feigns Death." },
    { "scatter", "HUNTER", "Scatter Shot", "/cast {FOCUS} {19503}", "Scatter Shot at" .. FOCUS },
    { "concussive", "HUNTER", "Concussive Shot", "/cast {HURT} {5116}", "Concussive Shot at your mouseover or target." },
    { "flare", "HUNTER", "Flare", "/cast [@cursor] {1543}", "Flare at your cursor, with no second click." },
    { "aspects", "HUNTER", "Aspects", "/cast [mod:shift] {5118}; [mod:ctrl] {13163}; {13165}", "Aspect of the Hawk. Shift: "
        .. "Cheetah. Ctrl: Monkey." },
    { "wrath", "HUNTER", "Bestial Wrath", "/petattack [harm,nodead]\n/use 13\n/use 14\n/cast {19574}", "Bestial Wrath with both trinkets, and sends your pet in." },
    { "rapidfire", "HUNTER", "Rapid Fire", "/use 13\n/use 14\n/cast {3045}", "Rapid Fire with both trinkets." },
    { "growl", "HUNTER", "Pet Growl", "/petautocasttoggle {pet:2649}", "Toggles autocast on your pet's Growl, for groups "
        .. "with a tank.", pet = true },

    -- Paladin
    { "flash", "PALADIN", "Flash of Light", "/cast {HEAL} {19750}", "Flash of Light" .. HEAL },
    { "holylight", "PALADIN", "Holy Light", "/cast {HEAL} {635}", "Holy Light" .. HEAL },
    { "cleanse", "PALADIN", "Cleanse", "/cast {HEAL} {1152|4987}", "Cleanse, or Purify until you know it," .. HEAL },
    { "bop", "PALADIN", "Protection", "/cast {HEAL} {1022}", "Blessing of Protection" .. HEAL },
    { "freedom", "PALADIN", "Freedom", "/cast {HEAL} {1044}", "Blessing of Freedom" .. HEAL },
    { "layonhands", "PALADIN", "Lay on Hands", "/stopcasting\n/cast {HEAL} {633}", "Cancels your cast and uses Lay on Hands" .. HEAL },
    { "favor", "PALADIN", "Divine Favor", "/cast {20216}\n/cast {HEAL} {635}", "Divine Favor, then Holy Light" .. HEAL .. " "
        .. "Press again if only the first fires." },
    { "shock", "PALADIN", "Holy Shock", "/cast [@mouseover,exists,nodead][exists,nodead][@player] {20473}", "Holy Shock on "
        .. "your mouseover, then your target, then yourself. Heals friends, damages enemies." },
    { "hammer", "PALADIN", "Hammer", "/cast {FOCUS} {853}", "Hammer of Justice on" .. FOCUS },
    { "repentance", "PALADIN", "Repentance", "/cast {FOCUS} {20066}", "Repentance on" .. FOCUS },
    { "judge", "PALADIN", "Judgement", "/startattack [harm,nodead]\n/cast {20271}", "Judgement, and starts your attack." },
    { "bubble", "PALADIN", "Divine Shield", "/stopcasting\n/cast {642}", "Cancels your cast to bubble right away." },
    { "unbubble", "PALADIN", "Drop Shields", "/cancelaura {642}\n/cancelaura {498}\n/cancelaura {1022}", "Cancels Divine "
        .. "Shield, Divine Protection and Blessing of Protection so you can attack again." },
    { "redemption", "PALADIN", "Redemption", "/cast [@mouseover,help,dead][] {7328}", "Redemption on your dead mouseover "
        .. "or target." },

    -- Shaman
    { "wave", "SHAMAN", "Healing Wave", "/cast {HEAL} {331}", "Healing Wave" .. HEAL },
    { "lesserwave", "SHAMAN", "Lesser Wave", "/cast {HEAL} {8004}", "Lesser Healing Wave" .. HEAL },
    { "chainheal", "SHAMAN", "Chain Heal", "/cast {HEAL} {1064}", "Chain Heal" .. HEAL },
    { "curepoison", "SHAMAN", "Cure Poison", "/cast {HEAL} {526}", "Cure Poison" .. HEAL },
    { "curedisease", "SHAMAN", "Cure Disease", "/cast {HEAL} {2870}", "Cure Disease" .. HEAL },
    { "swift", "SHAMAN", "Instant Heal", "/stopcasting\n/cast {16188}\n/cast {HEAL} {331}", "Nature's Swiftness, then an instant Healing Wave" .. HEAL .. " "
        .. "Press again if only the first fires." },
    { "earthshock", "SHAMAN", "Earth Shock", "/stopcasting\n/cast {FOCUS} {8042}", "Cancels your cast and interrupts" .. FOCUS },
    { "purge", "SHAMAN", "Purge", "/cast {HURT} {370}", "Purge on your mouseover or target." },
    { "grounding", "SHAMAN", "Grounding", "/stopcasting\n/cast {8177}", "Cancels your cast to drop Grounding Totem right away." },
    { "tremor", "SHAMAN", "Tremor", "/stopcasting\n/cast {8143}", "Cancels your cast to drop Tremor Totem right away." },
    { "stormstrike", "SHAMAN", "Stormstrike", "/startattack [harm,nodead]\n/cast {17364}", "Stormstrike, and starts your attack." },
    { "totems", "SHAMAN", "Totems", "/castsequence reset=combat/10 {8075}, {3599}, {5675}, {8512}",
        "One totem per press: Strength of Earth, Searing, Mana Spring, Windfury. Resets after 10 seconds or combat." },
    { "shields", "SHAMAN", "Shields", "/cast [mod:shift] {408510}; {324}", "Lightning Shield, or Water Shield with Shift." },
    { "ancestral", "SHAMAN", "Ancestral Spirit", "/cast [@mouseover,help,dead][] {2008}", "Ancestral Spirit on your dead "
        .. "mouseover or target." },

    -- Druid
    { "touch", "DRUID", "Healing Touch", "/cast {HEAL} {5185}", "Healing Touch" .. HEAL },
    { "rejuvenation", "DRUID", "Rejuvenation", "/cast {HEAL} {774}", "Rejuvenation" .. HEAL },
    { "regrowth", "DRUID", "Regrowth", "/cast {HEAL} {8936}", "Regrowth" .. HEAL },
    { "swiftmend", "DRUID", "Swiftmend", "/cast {HEAL} {18562}", "Swiftmend" .. HEAL },
    { "removecurse", "DRUID", "Remove Curse", "/cast {HEAL} {2782}", "Remove Curse" .. HEAL },
    { "poison", "DRUID", "Cure Poison", "/cast {HEAL} {8946|2893}", "Your best poison cure" .. HEAL },
    { "innervate", "DRUID", "Innervate", "/cast {HEAL} {29166}", "Innervate" .. HEAL },
    { "rebirth", "DRUID", "Rebirth", "/cancelform\n/cast [@mouseover,help,dead][] {20484}", "Cancels your form and uses "
        .. "Rebirth on your dead mouseover or target." },
    { "formheal", "DRUID", "Rescue", "/cancelform\n/cast {17116}\n/cast {HEAL} {5185}", "Cancels your form, then Nature's "
        .. "Swiftness and an instant Healing Touch" .. HEAL .. " "
        .. "May take two or three presses." },
    { "moonfire", "DRUID", "Moonfire", "/cast {HURT} {8921}", "Moonfire on your mouseover or target." },
    { "bash", "DRUID", "Bash", "/cast [noform:{form:5487|9634}] {5487|9634}; {5211}", "Switches to Bear Form if needed, "
        .. "then casts Bash." },
    { "feralcharge", "DRUID", "Feral Charge", "/cast [noform:{form:5487|9634}] {5487|9634}; {FOCUS} {1238122}", "Switches "
        .. "to Bear Form if needed, then casts Feral Charge at" .. FOCUS },
    { "bearopen", "DRUID", "Growl", "/cast [noform:{form:5487|9634}] {5487|9634}; {HURT} {6795}", "Switches to Bear Form "
        .. "if needed, then casts Growl at your mouseover or target." },
    { "maul", "DRUID", "Maul", "/startattack [harm,nodead]\n/cast {6807}", "Maul, and starts your attack." },
    { "prowl", "DRUID", "Prowl", "/cast [noform:{form:768}] {768}; [nostealth] {5215}", "Switches to Cat Form if needed, "
        .. "then Prowls. Won't toggle Prowl off." },
    { "catopen", "DRUID", "Cat Opener", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {6785}; {1082}", "Ravage "
        .. "while prowling, Claw otherwise." },
    { "travel", "DRUID", "Travel", "/cast [swimming] {1066}; [indoors] {768}; {783}", "Best travel form: Aquatic in water, "
        .. "Cat indoors, Travel outdoors." },
}

-- BEGIN SPELLS (tools/macro_spells.py)
D.SPELLS = {
    [10] = 20, [17] = 6, [53] = 4, [71] = 10, [72] = 12, [75] = 1, [100] = 4, [118] = 8, [122] = 10, [136] = 12,
    [139] = 8, [172] = 4, [324] = 8, [331] = 1, [355] = 10, [370] = 12, [475] = 18, [498] = 6, [526] = 16, [527] = 18,
    [528] = 14, [552] = 32, [587] = 6, [589] = 4, [633] = 10, [635] = 1, [642] = 34, [686] = 1, [688] = 1, [691] = 30,
    [697] = 10, [710] = 28, [712] = 20, [768] = 20, [774] = 4, [783] = 30, [853] = 8, [871] = 28, [883] = 10,
    [921] = 4, [980] = 8, [982] = 10, [1022] = 10, [1044] = 18, [1064] = 40, [1066] = 16, [1082] = 20, [1120] = 10,
    [1130] = 6, [1152] = 8, [1495] = 16, [1543] = 32, [1680] = 36, [1715] = 8, [1719] = 50, [1752] = 1, [1766] = 12,
    [1776] = 6, [1784] = 1, [1833] = 26, [1856] = 22, [1953] = 20, [2006] = 10, [2008] = 12, [2060] = 40, [2061] = 20,
    [2094] = 34, [2098] = 1, [2120] = 16, [2139] = 24, [2457] = 1, [2458] = 30, [2565] = 16, [2643] = 18, [2649] = 1,
    [2782] = 24, [2870] = 22, [2893] = 26, [2973] = 1, [3044] = 6, [3045] = 26, [3599] = 10, [4987] = 42, [5019] = 1,
    [5116] = 8, [5118] = 20, [5143] = 8, [5171] = 10, [5185] = 1, [5211] = 14, [5215] = 20, [5384] = 30, [5487] = 10,
    [5504] = 4, [5675] = 26, [5740] = 20, [5782] = 8, [6346] = 20, [6358] = 26, [6552] = 38, [6770] = 10, [6785] = 32,
    [6789] = 42, [6795] = 10, [6807] = 10, [7328] = 12, [7384] = 12, [7386] = 10, [7812] = 16, [8004] = 20,
    [8042] = 4, [8075] = 10, [8122] = 14, [8143] = 18, [8177] = 30, [8512] = 32, [8676] = 18, [8921] = 4, [8936] = 12,
    [8946] = 14, [9484] = 20, [9634] = 40, [10060] = 40, [11366] = 20, [11958] = 4, [12042] = 0, [12043] = 0,
    [13163] = 4, [13165] = 10, [14177] = 0, [14751] = 0, [15407] = 20, [15487] = 0, [16188] = 0, [17116] = 0,
    [17364] = 40, [18288] = 0, [18499] = 30, [18562] = 0, [18708] = 0, [19244] = 36, [19503] = 30, [19574] = 40,
    [19750] = 20, [20066] = 20, [20216] = 0, [20252] = 30, [20271] = 4, [20473] = 40, [20484] = 20, [29166] = 40,
    [408510] = 20, [1238122] = 20,
}
-- END SPELLS
