"""Rebuild Modules/Crafts/EnchantData.lua: what can be disenchanted, what it gives, and what an enchant goes on.

    ENCHANT_CACHE=<folder> python3 tools/disenchant.py [build]

From the game's own tables (wago.tools):
  ItemDisenchantLoot    which qualities and item levels can be disenchanted, and the Enchanting it takes
                        (0 for every row of 1.60.1, so the addon asks for no skill)
  ItemSparse, Item      the items flagged as impossible to disenchant
  SkillLineAbility, SpellEquippedItems   the kind of item and slot each enchant is for
What comes out isn't in the client: it's CMaNGOS' public Classic database (one 13 MB file), so the addon
calls it Classic's. Each row of the game's table takes the loot that most Classic items of that quality and
level have. Shields, and what's held in the off hand, drop like weapons there; the script prints how sure that is.
Rows no Classic item falls in keep no loot, and the addon says it isn't known.
"""
import collections, csv, gzip, io, os, re, sys, tempfile, urllib.request

BUILD = "1.60.1.71619"
HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = os.path.join(os.path.dirname(HERE), "Modules", "Crafts", "EnchantData.lua")
CACHE = os.environ.get("ENCHANT_CACHE") or tempfile.mkdtemp()
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
NO_DISENCHANT = 0x8000      # ItemSparse.Flags_0
ENCHANTING, WEAPON, ARMOR = "333", "2", "4"
SHIELD, HELD = 14, 23       # inventory types


def cached(name, url):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "addon data script"}), timeout=300) as r:
            body = r.read()
        with open(path, "wb") as f:
            f.write(body)
    with open(path, "rb") as f:
        return f.read()


def table(name, build):
    text = cached(f"{name}_{build}.csv", f"https://wago.tools/db2/{name}/csv?build={build}").decode("utf-8")
    return list(csv.DictReader(io.StringIO(text)))


def classic(sql, name):
    start = sql.index(f"CREATE TABLE `{name}`")
    cols = re.findall(r"^\s+`(\w+)`", sql[start:sql.index("ENGINE", start)], re.M)
    for block in re.finditer(rf"INSERT INTO `{name}` VALUES\s*(.*?);\n", sql, re.S):
        lines = re.sub(r"\),\s*\(", ")\n(", block[1]).replace("\\'", "’").replace(")\n(", "\n")
        for row in csv.reader(io.StringIO(lines.strip().strip("()")), quotechar="'"):
            if len(row) == len(cols):
                yield dict(zip(cols, row))


def number(n):
    out = ""
    while n or not out:
        n, d = divmod(n, 36)
        out = "0123456789abcdefghijklmnopqrstuvwxyz"[d] + out
    return out


def main(build):
    sql = gzip.decompress(cached("classic.sql.gz", CLASSIC)).decode("utf-8", "replace")
    ranges, sparse = table("ItemDisenchantLoot", build), {r["ID"]: r for r in table("ItemSparse", build)}
    kinds = {r["ID"]: r["ClassID"] for r in table("Item", build)}
    assert all(r["Subclass"] == "-1" for r in ranges), "some rows are for one kind of item only now"

    # What each group of Classic items gives. A chance of 0 there means an equal share of what the rest leave.
    loot = collections.defaultdict(list)
    for r in classic(sql, "disenchant_loot_template"):
        loot[r["entry"]].append([int(r["item"]), float(r["ChanceOrQuestChance"]), int(r["mincountOrRef"]), int(r["maxcount"])])
    for rows in loot.values():
        rest, none = 100 - sum(r[1] for r in rows), [r for r in rows if r[1] == 0]
        for r in none:
            r[1] = rest / len(none)
        rows.sort(key=lambda r: -r[1])

    votes, spots = collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter)
    for it in classic(sql, "item_template"):
        if it["DisenchantID"] == "0" or it["class"] not in (WEAPON, ARMOR):
            continue
        slot, level = int(it["InventoryType"]), int(it["ItemLevel"])
        if it["class"] == ARMOR and it["Quality"] == "2":
            spots[slot][int(it["DisenchantID"]) > 20] += 1
        like = WEAPON if it["class"] == WEAPON or slot in (SHIELD, HELD) else ARMOR
        for r in ranges:
            if r["Quality"] == it["Quality"] and r["Class"] == it["class"] and int(r["MinLevel"]) <= level <= int(r["MaxLevel"]):
                votes[r["Quality"], int(r["MinLevel"]), int(r["MaxLevel"]), like][it["DisenchantID"]] += 1
    print("green armor by inventory type, dropping like weapons / like armor:",
          {k: (v[True], v[False]) for k, v in sorted(spots.items())})

    out = ["-- What can be disenchanted, what that gives, and what each enchant is for.",
           "-- Written by tools/disenchant.py, which says where it's all from: change that, not this.",
           "-- GIVES[quality] = { { from item level, to, Enchanting needed, armor's, weapons' }, ... }; what it gives",
           "--   is Classic's: \"itemID:chance:from:to ...\", false where Classic had no such item.",
           "-- NEVER: items that can't be disenchanted, each as the difference from the one before, base 36.",
           "-- FITS[\"item class:slot types:subclasses\"] = the enchants for those, by spell ID; the last two are bit masks.",
           "local _, CF = ...", "CF.EnchantData = {", "    GIVES = {"]
    seen = {}
    for r in ranges:
        key = (r["Quality"], int(r["MinLevel"]), int(r["MaxLevel"]))
        seen[key] = max(seen.get(key, 0), int(r["SkillRequired"]))
    for quality in sorted({k[0] for k in seen}):
        out.append(f"        [{quality}] = {{")
        for key in sorted(k for k in seen if k[0] == quality):
            cells = []
            for like in (ARMOR, WEAPON):
                v = votes[(*key, like)].most_common(1)
                if v:
                    total = sum(votes[(*key, like)].values())
                    if v[0][1] / total < 0.8:
                        print("not so sure:", key, like, dict(votes[(*key, like)]))
                    cells.append('"%s"' % " ".join("%d:%g:%d:%d" % (i, round(c, 1), a, b) for i, c, a, b in loot[v[0][0]]))
                else:
                    cells.append("false")
            out.append("            { %d, %d, %d, %s }," % (key[1], key[2], seen[key], ", ".join(cells)))
        out.append("        },")
    out.append("    },")

    never = sorted(int(i) for i, r in sparse.items() if kinds.get(i) in (WEAPON, ARMOR) and r["OverallQualityID"] in ("2", "3", "4")
                   and int(r["ItemLevel"]) >= 5 and int(r["Flags_0"]) & NO_DISENCHANT)
    out.append("    NEVER = [[")
    line, last = "", 0
    for i in never:
        d = number(i - last)
        last = i
        if len(line) + len(d) + 1 > 150:
            out.append(line)
            line = ""
        line += (" " if line else "") + d
    out += [line + "]],", "    FITS = {"]

    equip = {r["SpellID"]: r for r in table("SpellEquippedItems", build)}
    fits = collections.defaultdict(set)
    for r in table("SkillLineAbility", build):
        e = equip.get(r["Spell"])
        if r["SkillLine"] == ENCHANTING and e and e["EquippedItemClass"] in (WEAPON, ARMOR):
            fits[f'{e["EquippedItemClass"]}:{e["EquippedItemInvTypes"]}:{e["EquippedItemSubclass"]}'].add(int(r["Spell"]))
    for key in sorted(fits):
        out.append('        ["%s"] = "%s",' % (key, " ".join(map(str, sorted(fits[key])))))
    out += ["    },", "}"]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(len(never), "items never,", sum(map(len, fits.values())), "enchants,", os.path.getsize(TARGET), "bytes")


main(sys.argv[1] if len(sys.argv) > 1 else BUILD)
