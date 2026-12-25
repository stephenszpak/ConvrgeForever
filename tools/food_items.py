"""Rebuild the item list inside Modules/Loot/FoodBar.lua from the game's own data.

    python3 tools/food_items.py [build] [-v]      (default: BUILD below; -v lists what's left out)

Which items are food, drinks, bandages, potions and healthstones comes from the
client's tables (wago.tools: Item, ItemSparse, ItemXItemEffect, ItemEffect,
SpellEffect, once each). How much each one restores and what it needs is read from its
tooltip in Wowhead's Forever database, one item at a time and with a pause, so a run
takes a few minutes. Tooltips are kept in the folder $FOOD_CACHE when that's set.

A row is id:needs:amount[flags]. needs is a level (First Aid skill for bandages),
flags are c (conjured) and w (gives Well Fed). Items for one class, one place or one
holiday, items that restore a percentage and ones marked as Season of Discovery only
are left out.
"""
import collections, csv, html, io, json, os, re, sys, time, urllib.request

BUILD = "1.60.1.71619"
HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = os.path.join(os.path.dirname(HERE), "Modules", "Loot", "FoodBar.lua")
CACHE = os.environ.get("FOOD_CACHE")
TOOLTIP = "https://nether.wowhead.com/tooltip/item/%s?dataEnv=16&locale=0"
KINDS = ("food", "water", "bandage", "health", "mana", "stone")
# Item subclasses of consumables worth asking about: other, potion, food and drink, bandage, other.
SUBCLASSES = {"0", "1", "5", "7", "8"}
HEAL, ENERGIZE, AURA, TRIGGER = "10", "30", "6", "64"
AURAS = {"8", "84", "85", "227"}        # heals over time, health and mana regeneration, triggers


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (addon data script)"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read().decode("utf-8")


def table(name, build):
    return csv.DictReader(io.StringIO(get(f"https://wago.tools/db2/{name}/csv?build={build}")))


def candidates(build):
    kinds = {r["ID"] for r in table("Item", build) if r["ClassID"] == "0" and r["SubclassID"] in SUBCLASSES}
    named = {}
    for r in table("ItemSparse", build):
        if r["ID"] in kinds and r["ZoneBound_0"] == "0" and r["RequiredHoliday"] == "0":
            if not re.search(r"deprecated|depricated|\btest\b|^monster|\(old\)", r["Display_lang"], re.I):
                named[r["ID"]] = r["Display_lang"]
    link = collections.defaultdict(list)
    for r in table("ItemXItemEffect", build):
        if r["ItemID"] in named:
            link[r["ItemEffectID"]].append(r["ItemID"])
    spells = collections.defaultdict(set)
    for r in table("ItemEffect", build):
        if r["TriggerType"] == "0":
            for item in link.get(r["ID"], ()):
                spells[r["SpellID"]].add(item)
    out = set()
    for r in table("SpellEffect", build):
        if r["SpellID"] in spells and (r["Effect"] in (HEAL, ENERGIZE, TRIGGER)
                                       or r["Effect"] == AURA and r["EffectAura"] in AURAS):
            out |= spells[r["SpellID"]]
    return {i: named[i] for i in out}


def tooltip(item):
    path = CACHE and os.path.join(CACHE, item + ".json")
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            text = f.read()
    else:
        try:
            text = get(TOOLTIP % item)
        except OSError:
            text = "{}"         # not in that database
        time.sleep(0.15)
        if path:
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)
    text = html.unescape(re.sub(r"<[^>]+>", " ", json.loads(text).get("tooltip", "")))
    return re.sub(r"\s+", " ", text)


def number(low, high=None):
    low = float(low.replace(",", ""))
    return round((low + float(high.replace(",", ""))) / 2) if high else round(low)


N = r"([\d,.]+)(?: to ([\d,.]+))?"


def read(text):
    """{ kind: amount } for a tooltip, empty when it isn't something for the bar."""
    if re.search(r"Classes:|Races:|[Oo]nly (?:be )?us|[Uu]sable only|\bper second\b|Added in Season of Discovery", text):
        return {}
    out = {}
    m = re.search(rf"Restores {N} (health|mana)(?: and {N} mana)? over", text)
    if m and re.search(r"remain seated", text):
        if m[3] == "health":
            out["food"] = number(m[1], m[2])
            if m[4]:
                out["water"] = number(m[4], m[5])
        else:
            out["water"] = number(m[1], m[2])
        return out
    m = re.search(rf"Heals {N} damage over", text)
    if m and "First Aid" in text:
        return {"bandage": number(m[1], m[2])}
    m = re.search(rf"(?:Instantly )?[Rr]estores {N} (health|life|mana)\.", text)
    if m:
        if m[3] == "mana":
            return {"mana": number(m[1], m[2])}
        return {"stone" if "Conjured Item" in text else "health": number(m[1], m[2])}
    return {}


def main():
    args = [a for a in sys.argv[1:] if a != "-v"]
    build = args[0] if args else BUILD
    rows, names = {k: [] for k in KINDS}, candidates(build)
    for item in sorted(names, key=int):
        text = tooltip(item)
        found = read(text)
        if not found and "-v" in sys.argv:
            print("left out", item, text[:220])
        level = re.search(r"Requires Level (\d+)", text)
        skill = re.search(r"Requires First Aid \((\d+)\)", text)
        flags = ("c" if "Conjured Item" in text else "") + ("w" if "well fed" in text.lower() else "")
        for kind, amount in found.items():
            needs = skill if kind == "bandage" else level
            rows[kind].append((amount, int(item), "%s:%s:%d%s" % (item, needs[1] if needs else 0, amount, flags)))
    lines = ["-- BEGIN FOOD (build %s)" % build, "local ROWS = {"]
    for kind in KINDS:
        lines.append("    %s = [[" % kind)
        line = ""
        for _, _, row in sorted(rows[kind]):
            if len(line) + len(row) > 118:
                lines.append(line)
                line = ""
            line += (" " if line else "") + row
        lines += [line + "]],"]
        print(kind, len(rows[kind]))
    block = "\n".join(lines + ["}", "-- END FOOD"])
    with open(TARGET, encoding="utf-8") as f:
        src = f.read()
    new, n = re.subn(r"-- BEGIN FOOD.*?-- END FOOD", lambda _: block, src, flags=re.S)
    if n != 1:
        sys.exit("no BEGIN FOOD / END FOOD in " + TARGET)
    with open(TARGET, "w", encoding="utf-8") as f:
        f.write(new)


if __name__ == "__main__":
    main()
