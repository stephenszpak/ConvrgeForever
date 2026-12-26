"""Rebuild Modules/Best/EnchantData.lua: what can be put on gear for good, and what it gives.

    NODES_CACHE=<folder> python3 tools/best_enchants.py [build]

The game's own tables: the enchants Enchanting makes (the list in Modules/Crafts/EnchantData.lua, what each goes on
from SpellEquippedItems), and items that do the same (armor kits, scopes, arcanums, shoulder pieces of factions).
What they give comes from SpellItemEnchantment and the spells it names (SpellEffect). What isn't a stat is marked,
so the addon says it can't weigh it. Items are asked for on Wowhead's WoW Forever tooltips (some 40 short answers)
for their name, level and reputation, and left out when it has none.
"""
import collections, html, os, re, sys

import best_sources
from map_nodes import BUILD, table

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "Modules", "Best", "EnchantData.lua")
SCHOOLS = {1: None, 2: "HOLY", 4: "FIRE", 8: "NATURE", 16: "FROST", 32: "SHADOW", 64: "ARCANE"}
STATS = {"0": ["STR"], "1": ["AGI"], "2": ["STA"], "3": ["INT"], "4": ["SPI"], "-1": ["STR", "AGI", "STA", "INT", "SPI"]}
MODS = {"3": ["AGI"], "4": ["STR"], "5": ["INT"], "6": ["SPI"], "7": ["STA"], "12": ["DEF"], "38": ["AP"], "41": ["HEAL"], "42": ["DMG"], "45": ["DMG", "HEAL"],
        "51": ["RFIRE"], "84": ["HOLY"], "86": ["NATURE"], "89": ["ARCANE"]}
PLAIN = {"99": "AP", "124": "RAP", "85": "MP5", "161": "HP5", "49": "DODGE", "47": "PARRY", "51": "BLOCK", "52": "CRIT", "57": "CRIT", "54": "HIT", "55": "HIT",
         "230": "HEALTH", "34": "HEALTH", "35": "MANA", "158": "BLOCKVALUE", "274": "BLOCKVALUE", "319": "HASTE", "342": "HASTE", "65": "HASTE", "290": "CRIT", "138": "HASTE", "140": "HASTE"}


def schools(mask):
    return [s for bit, s in SCHOOLS.items() if mask & bit]


def aura(x):
    """{ stat: value } of one aura, or None when it isn't a stat."""
    kind, v, misc = x["EffectAura"], float(x["EffectBasePointsF"]), x["EffectMiscValue_0"]
    if kind == "29":
        return {s: v for s in STATS.get(misc, [])} or None
    if kind == "30" and misc == "95":
        return {"DEF": v}
    if kind in ("22", "674"):
        m = int(misc)
        if m == 1:
            return {"armor": v}
        return {"RALL": v} if m == 126 else {"R" + s: v for s in schools(m)}
    if kind == "13":
        m = int(misc)
        return {"DMG": v} if m & 126 == 126 else {s: v for s in schools(m) if s}
    if kind == "135":
        return {"HEAL": v}
    if kind == "85" and misc != "0":
        return None
    return {PLAIN[kind]: v} if kind in PLAIN else None


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    enchants = {r["ID"]: r for r in table("SpellItemEnchantment", build)}
    effects = collections.defaultdict(list)
    for r in table("SpellEffect", build):
        effects[r["SpellID"]].append(r)
    puts = {s: x["EffectMiscValue_0"] for s, rows in effects.items() for x in rows if x["Effect"] == "53"}
    names = {r["ID"]: r["Name_lang"] for r in table("SpellName", build)}
    fits = {r["SpellID"]: "%s:%s:%s" % (r["EquippedItemClass"], r["EquippedItemInvTypes"], r["EquippedItemSubclass"]) for r in table("SpellEquippedItems", build)}

    def gives(e):
        """Its stats, and whether that isn't all of it."""
        out, rest = collections.Counter(), False
        for k in range(3):
            kind, n, arg = e[f"Effect_{k}"], float(e[f"EffectPointsMin_{k}"]), e[f"EffectArg_{k}"]
            if kind == "0":
                continue
            if kind == "2":
                out["WDMG"] += n
            elif kind == "4" and arg == "0":
                out["armor"] += n
            elif kind == "4":
                out["RALL" if arg == "7" else "R" + ["HOLY", "FIRE", "NATURE", "FROST", "SHADOW", "ARCANE"][int(arg) - 1]] += n
            elif kind == "5" and arg in MODS and n:
                out.update({s: n for s in MODS[arg]})
            elif kind == "3":
                got = {}
                for x in effects.get(arg, ()):
                    a = aura(x)
                    if a is None:
                        rest = rest or x["EffectAura"] not in ("4",) or not got
                    for s, v in (a or {}).items():
                        got[s] = max(got.get(s, 0), v)      # melee and spell halves of one thing
                out.update(got)
                rest = rest or not effects.get(arg)
            else:
                rest = True
        return " ".join("%s:%s" % (s, ("%.3f" % v).rstrip("0").rstrip(".")) for s, v in out.items()) + ("!" if rest else "")

    text = open(os.path.join(ROOT, "Modules", "Crafts", "EnchantData.lua"), encoding="utf-8").read()
    rows, seen = [], collections.Counter()
    for spell in sorted(set(re.findall(r"\b\d+\b", text[text.index("FITS = {"):])), key=int):
        e = enchants.get(puts.get(spell, ""))
        if e and spell in fits:
            rows.append(";".join((spell, puts[spell], fits[spell], "", "", "", gives(e), names[spell].replace(";", ","))))
            seen["enchants"] += 1

    effect = {r["ID"]: r["SpellID"] for r in table("ItemEffect", build)}
    sparse = {r["ID"]: r for r in table("ItemSparse", build)}
    for x in sorted(table("ItemXItemEffect", build), key=lambda r: int(r["ItemID"])):
        item, spell = x["ItemID"], effect.get(x["ItemEffectID"])
        e = enchants.get(puts.get(spell, ""))
        if not e or e["Duration"] not in ("0", "") or spell not in fits or 25000 < int(item) < 245000 or fits[spell][0] not in "24":
            continue
        name = sparse[item]["Display_lang"] if item in sparse else ""
        if re.match(r"QA|\[|Enchant |Formula|Pattern|Plans|Schematic", name) or fits[spell] == "2:0:1048576":
            continue
        d = best_sources.ask(int(item))
        if not d.get("name") or "whtt-seasonal" in d["tooltip"] or re.match(r"QA|\[|Enchant ", d["name"]):
            continue
        plain = re.sub(r"<[^>]+>", "|", html.unescape(d["tooltip"]))
        need = re.search(r"Requires Level \|*(\d+)", plain)
        rep = re.search(r"Requires \|*([^|]+? - (?:Friendly|Honored|Revered|Exalted))", plain)
        only = re.search(r"Classes: ([^|]*(?:\|+(?:, )?(?:Warrior|Paladin|Hunter|Rogue|Priest|Shaman|Mage|Warlock|Druid)\b)+)", plain)
        only = " ".join(re.findall(r"[A-Z]\w+", only.group(1))).upper() if only else ""
        rows.append(";".join((spell, puts[spell], fits[spell], item, need.group(1) if need else "", rep.group(1) if rep else "", gives(e), html.unescape(d["name"]), only)))
        seen["items"] += 1

    out = ["-- Enchants, armor kits and the like, and what they give. Written by tools/best_enchants.py, which says where it's from:",
           "-- change that, not this. Enchants.lua takes it apart when it's first asked.",
           "-- spell;enchant;item class:slot types:subclasses (bit masks) it goes on;item that does it;level;reputation;stats, ! when that isn't all;name;classes",
           "local _, CF = ...", "CF.BEST_ENCHANTS = [[", *rows, "]]"]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(TARGET, os.path.getsize(TARGET), "bytes", dict(seen))


if __name__ == "__main__":
    main()
