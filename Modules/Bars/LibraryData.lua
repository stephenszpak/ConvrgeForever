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

local HEAL = " on the friend under your mouse, else on your target, else on yourself."
local FOCUS = " your focus. Without an enemy as focus it goes at your target."

D.MACROS = {
    -- Everyone
    { "attack", "ALL", "Attack", "/startattack [harm,nodead]", "Starts hitting your target, and never stops by accident when you press it twice." },
    { "next", "ALL", "Next Enemy", "/cleartarget [dead][help]\n/targetenemy [noexists]\n/startattack [harm,nodead]",
        "Keeps your target while it's alive. Otherwise it picks the nearest enemy and starts hitting it." },
    { "assist", "ALL", "Assist", "/assist [@focus,help,nodead][@target]", "Targets what your focus is fighting, or your target if you have no friend as focus." },
    { "focus", "ALL", "Set Focus", "/clearfocus [mod:shift]\n/stopmacro [mod:shift]\n/focus [@mouseover,exists][@target]",
        "Makes whoever is under your mouse your focus, or else your target. With Shift held it clears your focus." },
    { "skull", "ALL", "Skull", "/tm [@mouseover,harm,nodead][] !8", "Puts a skull on the enemy under your mouse, or on your target. In a raid you have to be allowed to mark." },
    { "stop", "ALL", "Stop", "/stopcasting\n/stopattack", "Stops your cast and your attack." },
    { "trinkets", "ALL", "Trinkets", "/use [mod:shift] 14; 13", "Uses your top trinket, or the bottom one with Shift held." },
    { "mount", "ALL", "Mount", "/cast [nomounted,nocombat] {mount}\n/dismount [mounted]", "Gets on a mount you have, or off it. It uses the first of your favorites." },
    { "leave", "ALL", "Leave Form", "/cancelform\n/dismount", "Takes you out of a form and off your mount." },

    -- Warrior
    { "charge", "WARRIOR", "Charge", "/startattack [harm,nodead]\n/cast [nostance:{form:2457}] {2457}; {100}",
        "Battle Stance first if you're not in it, then Charge on the next press. Charge can't be used in combat." },
    { "intercept", "WARRIOR", "Charge In", "/startattack [harm,nodead]\n/cast [nocombat,nostance:{form:2457}] {2457}; [nocombat] {100}; [nostance:{form:2458}] {2458}; {20252}",
        "Charge out of combat and Intercept in combat, with the right stance first when you need one." },
    { "pummel", "WARRIOR", "Interrupt", "/cast [stance:{form:2458},@focus,harm,nodead][stance:{form:2458}] {6552}; {FOCUS} {72}",
        "Pummel in Berserker Stance, Shield Bash in the others, at" .. FOCUS },
    { "shieldbash", "WARRIOR", "Shield Bash", "/cast {FOCUS} {72}", "Shield Bash at" .. FOCUS },
    { "taunt", "WARRIOR", "Taunt", "/cast [nostance:{form:71}] {71}; {HURT} {355}",
        "Defensive Stance first if you're not in it, then Taunt on the enemy under your mouse or your target." },
    { "overpower", "WARRIOR", "Overpower", "/cast [nostance:{form:2457}] {2457}; {7384}", "Battle Stance first if you're not in it, then Overpower." },
    { "whirlwind", "WARRIOR", "Whirlwind", "/startattack [harm,nodead]\n/cast [nostance:{form:2458}] {2458}; {1680}", "Berserker Stance first if you're not in it, then Whirlwind." },
    { "hamstring", "WARRIOR", "Hamstring", "/startattack [harm,nodead]\n/cast [stance:{form:71}] {2457}; {1715}", "Leaves Defensive Stance first if you're in it, then Hamstring." },
    { "block", "WARRIOR", "Shield Block", "/cast [nostance:{form:71}] {71}; {2565}", "Defensive Stance first if you're not in it, then Shield Block." },
    { "wall", "WARRIOR", "Shield Wall", "/cast [nostance:{form:71}] {71}; {871}", "Defensive Stance first if you're not in it, then Shield Wall." },
    { "berserk", "WARRIOR", "Berserker Rage", "/cast [nostance:{form:2458}] {2458}; {18499}", "Berserker Stance first if you're not in it, then Berserker Rage." },
    { "reckless", "WARRIOR", "Recklessness", "?/use 13\n?/use 14\n/cast [nostance:{form:2458}] {2458}; {1719}", "Both trinkets and Recklessness, with Berserker Stance first if you're not in it." },
    { "sunder", "WARRIOR", "Sunder", "/startattack [harm,nodead]\n/cast {7386}", "Starts your attack along with Sunder Armor." },

    -- Rogue
    { "kick", "ROGUE", "Kick", "/cast {FOCUS} {1766}", "Kick at" .. FOCUS },
    { "opener", "ROGUE", "Opener", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {1833}; {1752}", "Cheap Shot from stealth, Sinister Strike the rest of the time." },
    { "ambush", "ROGUE", "Ambush", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {8676}; {53}", "Ambush from stealth, Backstab the rest of the time. Both need a dagger." },
    { "sap", "ROGUE", "Sap", "/cast [nostealth,nocombat] {1784}; {6770}", "Stealth first if you're not in it, then Sap." },
    { "stealth", "ROGUE", "Stealth", "/cast [nostealth,nocombat] {1784}", "Goes into stealth, and never out of it when you press it twice." },
    { "vanish", "ROGUE", "Vanish", "/stopattack\n/cast {1856}", "Stops your attack, so a swing doesn't bring you straight back out of Vanish." },
    { "gouge", "ROGUE", "Gouge", "/stopattack\n/cast {1776}", "Gouge with your attack stopped, so you don't wake the enemy with a swing." },
    { "blind", "ROGUE", "Blind", "/cast {FOCUS} {2094}", "Blind on" .. FOCUS },
    { "finish", "ROGUE", "Finish", "/cast [mod:shift] {5171}; {2098}", "Eviscerate, or Slice and Dice with Shift held." },
    { "coldblood", "ROGUE", "Cold Blood", "/cast {14177}\n/cast {2098}", "Cold Blood and Eviscerate together. Press it again if only the first goes off." },
    { "pickpocket", "ROGUE", "Pick Pocket", "/cast [stealth] {921}; [nocombat] {1784}", "Stealth first if you're not in it, then Pick Pocket." },

    -- Priest
    { "flashheal", "PRIEST", "Flash Heal", "/cast {HEAL} {2061}", "Flash Heal" .. HEAL },
    { "greaterheal", "PRIEST", "Greater Heal", "/cast {HEAL} {2060}", "Greater Heal" .. HEAL },
    { "renew", "PRIEST", "Renew", "/cast {HEAL} {139}", "Renew" .. HEAL },
    { "shield", "PRIEST", "Shield", "/cast {HEAL} {17}", "Power Word: Shield" .. HEAL },
    { "dispel", "PRIEST", "Dispel", "/cast [@mouseover,exists,nodead][exists,nodead][@player] {527}",
        "Dispel Magic on whoever is under your mouse, else on your target, else on yourself. On an enemy it takes something good away." },
    { "disease", "PRIEST", "Cure Disease", "/cast {HEAL} {528|552}", "Your best disease cure" .. HEAL },
    { "fearward", "PRIEST", "Fear Ward", "/cast {HEAL} {6346}", "Fear Ward" .. HEAL },
    { "infusion", "PRIEST", "Power Infusion", "/cast {HEAL} {10060}", "Power Infusion" .. HEAL },
    { "innerfocus", "PRIEST", "Inner Focus", "/cast {14751}\n/cast {HEAL} {2060}", "Inner Focus, then a free Greater Heal" .. HEAL .. " Press it again if only the first goes off." },
    { "silence", "PRIEST", "Silence", "/stopcasting\n/cast {FOCUS} {15487}", "Stops your own cast and silences" .. FOCUS },
    { "shackle", "PRIEST", "Shackle", "/cast {FOCUS} {9484}", "Shackle Undead on" .. FOCUS },
    { "scream", "PRIEST", "Scream", "/stopcasting\n/cast {8122}", "Stops your own cast to scream right away." },
    { "pain", "PRIEST", "Pain", "/cast {HURT} {589}", "Shadow Word: Pain on the enemy under your mouse, or on your target." },
    { "mindflay", "PRIEST", "Mind Flay", "/cast [nochanneling:{15407}] {15407}", "Mind Flay that you can press as often as you like: it doesn't cut off the one you're casting." },
    { "wand", "PRIEST MAGE WARLOCK", "Wand", "/cast !{5019}", "Starts your wand, and never stops it when you press it twice." },
    { "resurrect", "PRIEST", "Resurrect", "/cast [@mouseover,help,dead][] {2006}", "Resurrection on the dead friend under your mouse, or on your target." },

    -- Mage
    { "counterspell", "MAGE", "Counterspell", "/stopcasting\n/cast {FOCUS} {2139}", "Stops your own cast and counters" .. FOCUS },
    { "polymorph", "MAGE", "Polymorph", "/cast {FOCUS} {118}", "Polymorph on" .. FOCUS },
    { "decurse", "MAGE", "Decurse", "/cast {HEAL} {475}", "Remove Lesser Curse" .. HEAL },
    { "iceblock", "MAGE", "Ice Block", "/cancelaura {11958}\n/stopcasting\n/cast {11958}", "Stops your cast for Ice Block. Press it again to come out early." },
    { "blink", "MAGE", "Blink", "/stopcasting\n/cast {1953}", "Stops your own cast to blink right away." },
    { "nova", "MAGE", "Frost Nova", "/stopcasting\n/cast {122}", "Stops your own cast to freeze everything around you right away." },
    { "blizzard", "MAGE", "Blizzard", "/cast [@cursor] {10}", "Blizzard where your mouse points, with no second click." },
    { "flamestrike", "MAGE", "Flamestrike", "/cast [@cursor] {2120}", "Flamestrike where your mouse points, with no second click." },
    { "missiles", "MAGE", "Arcane Missiles", "/cast [nochanneling:{5143}] {5143}", "Arcane Missiles that you can press as often as you like: it doesn't cut off the one you're casting." },
    { "pompyro", "MAGE", "Instant Pyro", "?/use 13\n?/use 14\n/cast {12043}\n/cast {11366}", "Both trinkets, Presence of Mind and an instant Pyroblast. Press it again if not all of it goes off." },
    { "arcanepower", "MAGE", "Arcane Power", "/use 13\n/use 14\n/cast {12042}", "Arcane Power with both trinkets." },
    { "conjure", "MAGE", "Conjure", "/cast [mod:shift] {587}; {5504}", "Conjures water, or food with Shift held." },

    -- Warlock
    { "bolt", "WARLOCK", "Shadow Bolt", "/petattack [harm,nodead]\n/cast {686}", "Shadow Bolt, and sends your demon at the target too." },
    { "spelllock", "WARLOCK", "Spell Lock", "/cast {FOCUS} {pet:19244}", "Your felhunter's Spell Lock at" .. FOCUS, pet = true },
    { "seduce", "WARLOCK", "Seduce", "/cast {FOCUS} {pet:6358}", "Your demon's Seduction on" .. FOCUS, pet = true },
    { "sacrifice", "WARLOCK", "Sacrifice", "/stopcasting\n/cast {pet:7812}", "Stops your cast and trades your voidwalker for its shield.", pet = true },
    { "fear", "WARLOCK", "Fear", "/cast {FOCUS} {5782}", "Fear on" .. FOCUS },
    { "banish", "WARLOCK", "Banish", "/cast {FOCUS} {710}", "Banish on" .. FOCUS },
    { "coil", "WARLOCK", "Death Coil", "/stopcasting\n/cast {FOCUS} {6789}", "Stops your own cast and uses Death Coil on" .. FOCUS },
    { "corruption", "WARLOCK", "Corruption", "/cast {HURT} {172}", "Corruption on the enemy under your mouse, or on your target." },
    { "amplify", "WARLOCK", "Amplified Agony", "/cast {18288}\n/cast {980}", "Amplify Curse and Bane of Agony. Press it again if only the first goes off." },
    { "rain", "WARLOCK", "Rain of Fire", "/cast [@cursor] {5740}", "Rain of Fire where your mouse points, with no second click." },
    { "drainsoul", "WARLOCK", "Drain Soul", "/cast [nochanneling:{1120}] {1120}", "Drain Soul that you can press as often as you like: it doesn't cut off the one you're casting." },
    { "demons", "WARLOCK", "Demons", "#showtooltip\n/cast [mod:shift] {697}; [mod:ctrl] {712}; [mod:alt] {691}; {688}",
        "Summons your imp. With Shift it's the voidwalker, with Ctrl the succubus and with Alt the felhunter." },
    { "newdemon", "WARLOCK", "Quick Voidwalker", "/cast {18708}\n/cast {697}", "Fel Domination, then a quick voidwalker." },

    -- Hunter
    { "pet", "HUNTER WARLOCK", "Pet", "/petattack [nomod,@mouseover,harm,nodead][nomod,harm,nodead]\n/petpassive [mod:shift]\n/petfollow [mod:shift]",
        "Sends your pet at the enemy under your mouse or at your target. With Shift held it comes back and stays passive." },
    { "mark", "HUNTER", "Mark", "/petattack [harm,nodead]\n/cast {1130}", "Hunter's Mark, and sends your pet in." },
    { "arcaneshot", "HUNTER", "Arcane Shot", "/cast !{75}\n/cast {3044}", "Arcane Shot that also starts Auto Shot and never stops it." },
    { "multishot", "HUNTER", "Multi-Shot", "/cast !{75}\n/cast {2643}", "Multi-Shot that also starts Auto Shot and never stops it." },
    { "melee", "HUNTER", "Melee", "/startattack [harm,nodead]\n/cast {1495}\n/cast {2973}", "Mongoose Bite when it's there after a dodge, and Raptor Strike." },
    { "petcare", "HUNTER", "Pet Care", "/cast [mod:shift][@pet,dead] {982}; [nopet] {883}; {136}",
        "Calls your pet, mends it when it's out and revives it when it's dead. Hold Shift to revive one that's gone." },
    { "feign", "HUNTER", "Feign Death", "/stopattack\n/petfollow\n/cast {5384}", "Stops your attack, calls your pet back and plays dead." },
    { "scatter", "HUNTER", "Scatter Shot", "/cast {FOCUS} {19503}", "Scatter Shot at" .. FOCUS },
    { "concussive", "HUNTER", "Concussive Shot", "/cast {HURT} {5116}", "Concussive Shot at the enemy under your mouse, or at your target." },
    { "flare", "HUNTER", "Flare", "/cast [@cursor] {1543}", "Flare where your mouse points, with no second click." },
    { "aspects", "HUNTER", "Aspects", "/cast [mod:shift] {5118}; [mod:ctrl] {13163}; {13165}", "Aspect of the Hawk. With Shift it's the Cheetah, with Ctrl the Monkey." },
    { "wrath", "HUNTER", "Bestial Wrath", "/petattack [harm,nodead]\n/use 13\n/use 14\n/cast {19574}", "Bestial Wrath with both trinkets, and sends your pet in." },
    { "rapidfire", "HUNTER", "Rapid Fire", "/use 13\n/use 14\n/cast {3045}", "Rapid Fire with both trinkets." },
    { "growl", "HUNTER", "Pet Growl", "/petautocasttoggle {pet:2649}", "Switches your pet's Growl on or off, for groups with a tank.", pet = true },

    -- Paladin
    { "flash", "PALADIN", "Flash of Light", "/cast {HEAL} {19750}", "Flash of Light" .. HEAL },
    { "holylight", "PALADIN", "Holy Light", "/cast {HEAL} {635}", "Holy Light" .. HEAL },
    { "cleanse", "PALADIN", "Cleanse", "/cast {HEAL} {1152|4987}", "Cleanse, or Purify until you know it," .. HEAL },
    { "bop", "PALADIN", "Protection", "/cast {HEAL} {1022}", "Blessing of Protection" .. HEAL },
    { "freedom", "PALADIN", "Freedom", "/cast {HEAL} {1044}", "Blessing of Freedom" .. HEAL },
    { "layonhands", "PALADIN", "Lay on Hands", "/stopcasting\n/cast {HEAL} {633}", "Stops your cast and uses Lay on Hands" .. HEAL },
    { "favor", "PALADIN", "Divine Favor", "/cast {20216}\n/cast {HEAL} {635}", "Divine Favor, then Holy Light" .. HEAL .. " Press it again if only the first goes off." },
    { "shock", "PALADIN", "Holy Shock", "/cast [@mouseover,exists,nodead][exists,nodead][@player] {20473}", "Holy Shock on whoever is under your mouse, else on your target, else on yourself. It heals friends and hurts enemies." },
    { "hammer", "PALADIN", "Hammer", "/cast {FOCUS} {853}", "Hammer of Justice on" .. FOCUS },
    { "repentance", "PALADIN", "Repentance", "/cast {FOCUS} {20066}", "Repentance on" .. FOCUS },
    { "judge", "PALADIN", "Judgement", "/startattack [harm,nodead]\n/cast {20271}", "Judgement, and starts your attack." },
    { "bubble", "PALADIN", "Divine Shield", "/stopcasting\n/cast {642}", "Stops your own cast to shield yourself right away." },
    { "unbubble", "PALADIN", "Drop Shields", "/cancelaura {642}\n/cancelaura {498}\n/cancelaura {1022}", "Takes Divine Shield, Divine Protection and Blessing of Protection off you, so you can fight on." },
    { "redemption", "PALADIN", "Redemption", "/cast [@mouseover,help,dead][] {7328}", "Redemption on the dead friend under your mouse, or on your target." },

    -- Shaman
    { "wave", "SHAMAN", "Healing Wave", "/cast {HEAL} {331}", "Healing Wave" .. HEAL },
    { "lesserwave", "SHAMAN", "Lesser Wave", "/cast {HEAL} {8004}", "Lesser Healing Wave" .. HEAL },
    { "chainheal", "SHAMAN", "Chain Heal", "/cast {HEAL} {1064}", "Chain Heal" .. HEAL },
    { "curepoison", "SHAMAN", "Cure Poison", "/cast {HEAL} {526}", "Cure Poison" .. HEAL },
    { "curedisease", "SHAMAN", "Cure Disease", "/cast {HEAL} {2870}", "Cure Disease" .. HEAL },
    { "swift", "SHAMAN", "Instant Heal", "/stopcasting\n/cast {16188}\n/cast {HEAL} {331}", "Nature's Swiftness, then an instant Healing Wave" .. HEAL .. " Press it again if only the first goes off." },
    { "earthshock", "SHAMAN", "Earth Shock", "/stopcasting\n/cast {FOCUS} {8042}", "Stops your own cast and interrupts" .. FOCUS },
    { "purge", "SHAMAN", "Purge", "/cast {HURT} {370}", "Purge on the enemy under your mouse, or on your target." },
    { "grounding", "SHAMAN", "Grounding", "/stopcasting\n/cast {8177}", "Stops your own cast to drop Grounding Totem right away." },
    { "tremor", "SHAMAN", "Tremor", "/stopcasting\n/cast {8143}", "Stops your own cast to drop Tremor Totem right away." },
    { "stormstrike", "SHAMAN", "Stormstrike", "/startattack [harm,nodead]\n/cast {17364}", "Stormstrike, and starts your attack." },
    { "totems", "SHAMAN", "Totems", "/castsequence reset=combat/10 {8075}, {3599}, {5675}, {8512}",
        "One totem per press: Strength of Earth, Searing, Mana Spring, Windfury. It starts over after ten quiet seconds or when combat ends." },
    { "shields", "SHAMAN", "Shields", "/cast [mod:shift] {408510}; {324}", "Lightning Shield, or Water Shield with Shift held." },
    { "ancestral", "SHAMAN", "Ancestral Spirit", "/cast [@mouseover,help,dead][] {2008}", "Ancestral Spirit on the dead friend under your mouse, or on your target." },

    -- Druid
    { "touch", "DRUID", "Healing Touch", "/cast {HEAL} {5185}", "Healing Touch" .. HEAL },
    { "rejuvenation", "DRUID", "Rejuvenation", "/cast {HEAL} {774}", "Rejuvenation" .. HEAL },
    { "regrowth", "DRUID", "Regrowth", "/cast {HEAL} {8936}", "Regrowth" .. HEAL },
    { "swiftmend", "DRUID", "Swiftmend", "/cast {HEAL} {18562}", "Swiftmend" .. HEAL },
    { "removecurse", "DRUID", "Remove Curse", "/cast {HEAL} {2782}", "Remove Curse" .. HEAL },
    { "poison", "DRUID", "Cure Poison", "/cast {HEAL} {8946|2893}", "Your best poison cure" .. HEAL },
    { "innervate", "DRUID", "Innervate", "/cast {HEAL} {29166}", "Innervate" .. HEAL },
    { "rebirth", "DRUID", "Rebirth", "/cancelform\n/cast [@mouseover,help,dead][] {20484}", "Leaves your form and uses Rebirth on the dead friend under your mouse, or on your target." },
    { "formheal", "DRUID", "Rescue", "/cancelform\n/cast {17116}\n/cast {HEAL} {5185}", "Leaves your form, then Nature's Swiftness and an instant Healing Touch" .. HEAL .. " It can take two or three presses." },
    { "moonfire", "DRUID", "Moonfire", "/cast {HURT} {8921}", "Moonfire on the enemy under your mouse, or on your target." },
    { "bash", "DRUID", "Bash", "/cast [noform:{form:5487|9634}] {5487|9634}; {5211}", "Bear Form first if you're not in it, then Bash." },
    { "feralcharge", "DRUID", "Feral Charge", "/cast [noform:{form:5487|9634}] {5487|9634}; {FOCUS} {1238122}", "Bear Form first if you're not in it, then Feral Charge at" .. FOCUS },
    { "bearopen", "DRUID", "Growl", "/cast [noform:{form:5487|9634}] {5487|9634}; {HURT} {6795}", "Bear Form first if you're not in it, then Growl at the enemy under your mouse or your target." },
    { "maul", "DRUID", "Maul", "/startattack [harm,nodead]\n/cast {6807}", "Maul, and starts your attack." },
    { "prowl", "DRUID", "Prowl", "/cast [noform:{form:768}] {768}; [nostealth] {5215}", "Cat Form first if you're not in it, then Prowl. It never takes you out of Prowl by accident." },
    { "catopen", "DRUID", "Cat Opener", "/startattack [harm,nodead,nostealth]\n/cast [stealth] {6785}; {1082}", "Ravage while you prowl, Claw the rest of the time." },
    { "travel", "DRUID", "Travel", "/cast [swimming] {1066}; [indoors] {768}; {783}", "The right form for getting about: Aquatic Form in water, Cat Form indoors, Travel Form outside." },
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
