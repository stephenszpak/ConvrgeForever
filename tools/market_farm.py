"""Rebuild Modules/Market/FarmData.lua: materials to gather, and where they're common.

    NODES_CACHE=<folder> python3 tools/market_farm.py [build]

The folder is the one tools/map_nodes.py keeps, whose reading code this uses. Every item is
checked against Wowhead's WoW Forever tooltips (about 60 short answers, cached), and left out
when the name there differs. Which vein or herb gives what goes by its name; where those grow is
in Modules/Map/GatherData.lua already.

Cloth, leather and fish come from CMaNGOS' public Classic database, so the addon marks them as
known from Classic. For each zone: how many you'd get, on average, from everything that lives
there once (ordinary creatures, no elites), rounded to two digits, and the levels of those
creatures; for fish, how many of 100 casts on open water. The maps' rectangles overlap at the
borders: a creature counts for the zone whose middle it's nearest to, for its size.
"""
import collections, os, re, sys

from map_nodes import BUILD, ORES, classic, table, tip

TARGET = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "Market", "FarmData.lua")
CLOTH = (2589, 2592, 4306, 4338, 14047, 14256)
LEATHER = (2934, 2318, 2319, 4234, 4304, 8170, 783, 4232, 4235, 8169, 8171)
MOST, LEAST = 6, 3          # zones kept for an item; fewer than this many only counts for the best one


def load(build):
    db = classic(("creature", "creature_template", "creature_spawn_entry", "skinning_loot_template", "creature_loot_template",
                  "fishing_loot_template", "reference_loot_template", "item_template"))
    areas = {r["ID"]: r for r in table("AreaTable", build)}
    kinds = {r["ID"]: (r["Type"], r["Name_lang"]) for r in table("UiMap", build)}
    return db, areas, kinds


def loot(rows):
    out = collections.defaultdict(list)
    for r in rows:
        out[r["entry"]].append(r)
    return out


def yields(entry, tables, refs, times=1.0, depth=0):
    """{ item: how many on average } from one loot table. Items of a group share what's left of 100%."""
    out, groups = collections.Counter(), collections.defaultdict(list)
    for r in tables.get(entry, ()):
        if float(r["ChanceOrQuestChance"]) < 0:      # only with a quest
            continue
        groups[r["groupid"]].append(r)
    for g, rows in groups.items():
        left = max(0.0, 100 - sum(float(r["ChanceOrQuestChance"]) for r in rows))
        even = [r for r in rows if float(r["ChanceOrQuestChance"]) == 0]
        for r in rows:
            c = float(r["ChanceOrQuestChance"]) or (left / len(even) if g != "0" else 0)
            low = int(r["mincountOrRef"])
            if low < 0:
                if depth < 4:
                    out.update(yields(str(-low), refs, refs, times * c / 100 * int(r["maxcount"]), depth + 1))
            else:
                out[int(r["item"])] += times * c / 100 * (low + int(r["maxcount"])) / 2
    return out


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    db, areas, kinds = load(build)
    refs = loot(db["reference_loot_template"])

    rects, of = [], {}
    for r in table("UiMapAssignment", build):
        if r["UiMin_0"] == "0" and r["UiMax_0"] == "1" and r["AreaID"] != "0" and r["MapID"] in ("0", "1") and kinds.get(r["UiMapID"], "")[0] == "3":
            top, left, bottom, right = (float(r[f"Region_{i}"]) for i in (3, 4, 0, 1))
            rects.append((r["MapID"], top, left, bottom, right, int(r["UiMapID"])))
            of[r["AreaID"]] = int(r["UiMapID"])

    def zone(c, n, w):
        best = None
        for m, t, l, b, r, ui in rects:
            if m == c and b < n < t and r < w < l:
                far = max(abs((n - (t + b) / 2) / (t - b)), abs((w - (l + r) / 2) / (l - r)))
                if not best or far < best[0]:
                    best = (far, ui)
        return best and best[1]

    spawns = collections.defaultdict(list)
    for r in db["creature_spawn_entry"]:
        spawns[r["guid"]].append(r["entry"])
    mobs = {t["Entry"]: t for t in db["creature_template"]}
    drops, skins = loot(db["creature_loot_template"]), loot(db["skinning_loot_template"])
    gives = {}

    def given(entry):
        if entry not in gives:
            t = mobs.get(entry)
            got = collections.Counter()
            if t and t["Rank"] == "0":
                kill = yields(t["LootId"], drops, refs)
                skin = yields(t["SkinningLootId"], skins, refs)
                got.update({i: kill[i] for i in CLOTH if kill[i]})
                got.update({i: skin[i] for i in LEATHER if skin[i]})
            gives[entry] = got
        return gives[entry]

    much, levels = collections.defaultdict(collections.Counter), {}
    for r in db["creature"]:
        if r["map"] not in ("0", "1"):
            continue
        ids = [r["id"]] if r["id"] != "0" else spawns[r["guid"]]
        ui = None
        for e in ids:
            for item, n in given(e).items():
                ui = ui or zone(r["map"], float(r["position_x"]), float(r["position_y"]))
                if not ui:
                    continue
                much[item][ui] += n / len(ids)
                lo, hi = int(mobs[e]["MinLevel"]), int(mobs[e]["MaxLevel"])
                old = levels.get((item, ui), (lo, hi))
                levels[item, ui] = (min(old[0], lo), max(old[1], hi))

    items = {int(i["entry"]): i for i in db["item_template"]}
    byname = {}
    for i in db["item_template"]:
        if i["class"] == "7":
            byname[i["name"]] = int(i["entry"])

    water = loot(db["fishing_loot_template"])
    fish = collections.defaultdict(dict)
    for area, ui in of.items():
        for item, n in yields(area, water, refs).items():
            t = items.get(item)
            if t and n >= 0.03 and t["Quality"] == "1" and t["class"] in ("0", "7") and re.search(r"^(Raw|Oily|Deviate|Firefin|Stonescale|Large Raw|Winter|Night|Sunscale|Whitescale)", t["name"]):
                fish[item][ui] = max(fish[item].get(ui, 0), round(n * 100))

    out = []

    def add(item, kind, rest):
        t = items.get(item)
        name = tip("item", item).get("name")
        if not t or name != t["name"]:
            print("left out, not the same in WoW Forever:", item, t and t["name"], name)
            return
        out.append('    { %d, "%s", "%s", "%s" },' % (item, name, kind, rest))

    gather = open(os.path.join(os.path.dirname(TARGET), "..", "Map", "GatherData.lua"), encoding="utf-8").read()
    nodes = re.findall(r'^    \{ "([^"]+)", "(herb|ore)", (\d+)', gather, re.M)
    given_by = collections.OrderedDict()
    for name, kind, _ in nodes:
        item = byname.get(name) if kind == "herb" else next((ORES[o] for o in sorted(ORES, key=len, reverse=True) if o in name), None)
        if item:
            given_by.setdefault((item, kind), []).append(name)
        else:
            print("no item known for", name)
    for (item, kind), names in given_by.items():
        add(item, kind, ",".join(names))

    def two(n):
        return int(float("%.2g" % n))

    for kind, ids in (("cloth", CLOTH), ("leather", LEATHER)):
        for item in ids:
            best = [(ui, n) for i, (ui, n) in enumerate(much[item].most_common(MOST)) if n >= (LEAST if i else 1)]
            add(item, kind, ",".join("%d:%d:%d-%d" % (ui, two(n), *levels[item, ui]) for ui, n in best))
            print("  ", items[item]["name"], [(kinds[str(ui)][1], two(n), levels[item, ui]) for ui, n in best][:3])
    for item, at in sorted(fish.items()):
        best = sorted(at.items(), key=lambda x: (-x[1], x[0]))
        add(item, "fish", ",".join("%d:%d" % x for x in best))
        print("  ", items[item]["name"], [(kinds[str(ui)][1], n) for ui, n in best][:3])

    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join([
            "-- Materials worth gathering. Written by tools/market_farm.py, which says where it's from: change that.",
            "-- { itemID, name, kind, where }",
            "--   herb, ore      the names of what gives it, as in Modules/Map/GatherData.lua",
            "--   cloth, leather map:how many from everything there once:levels of those creatures (Classic)",
            "--   fish           map:how many of 100 casts on open water (Classic)",
            "local _, CF = ...", "CF.MARKET_FARM = {", *out, "}"]) + "\n")
    print(TARGET, os.path.getsize(TARGET), "bytes,", len(out), "items")


if __name__ == "__main__":
    main()
