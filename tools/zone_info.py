"""Rebuild Modules/Map/ZoneData.lua: levels, dungeons and ships by zone.

    python3 tools/zone_info.py [build] [cache folder]

Where each kind comes from:
  levels     Wowhead's Forever tooltip of the zone, kept within the levels the game's own
             group finder has for it (GroupFinderActivity). A zone in only one of the two
             uses that one; a city or a zone in neither has none.
  dungeons   levels from GroupFinderActivity. ENTRANCES, below, is the zone each is in:
             "Location" in Wowhead's Forever tooltips; for the new ones Blizzard's own overviews
             (worldofwarcraft.blizzard.com/en-us/news/24301455 and /24303009). Where neither says,
             where the Map table puts your ghost (Corpse_0, Corpse_1); Naxxramas is where its
             TaxiNodes row stands. Instances whose entrance none of these give are left out.
  ships      SHIPS, below: which routes run and for whom is from method.gg's list of
             Forever travel routes. Each stop is checked against the game's own path
             (TaxiPathNode, the nodes with a wait).

Herbs and ore are in GatherData.lua (tools/map_nodes.py).
"""
import collections, csv, io, json, os, re, sys, time, urllib.error, urllib.request

BUILD = "1.60.1.71619"
TABLE = "https://wago.tools/db2/%s/csv?build=%s"
TOOLTIP = "https://nether.wowhead.com/tooltip/%s/%s?dataEnv=16&locale=0"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "Modules", "Map", "ZoneData.lua")

# [instance map] = zones with a way in
ENTRANCES = {
    389: [1454], 36: [1436], 43: [1413], 33: [1421], 48: [1440], 34: [1453], 90: [1426], 47: [1413], 129: [1413, 1441],
    189: [1420], 70: [1418], 209: [1446], 349: [1443], 109: [1435], 230: [1427, 1428], 229: [1427, 1428], 429: [1444],
    329: [1423], 289: [1422], 309: [1434], 249: [1445], 409: [1427, 1428], 469: [1427, 1428], 533: [1423], 509: [1451],
    531: [1451],
    3065: [1426, 1455], 2999: [1420], 2998: [1437], 2959: [1416], 2970: [1434], 3039: [2548], 2994: [1445], 2974: [1447],
    3001: [1449], 2981: [2482], 3052: [2482, 1452, 1447],
}

# (path, kind, side, stops): side A Alliance, H Horde, N both. A stop is (map, place).
SHIPS = [
    (241, "Boat", "N", [(1413, "Ratchet"), (1434, "Booty Bay")]),
    (285, "Zeppelin", "H", [(1434, "Grom'gol"), (1411, "Orgrimmar")]),
    (302, "Zeppelin", "H", [(1411, "Orgrimmar"), (1420, "Undercity")]),
    (301, "Zeppelin", "H", [(1434, "Grom'gol"), (1420, "Undercity")]),
    (292, "Boat", "A", [(1437, "Menethil Harbor"), (1445, "Theramore")]),
    (293, "Boat", "A", [(1438, "Rut'theran Village"), (1439, "Auberdine")]),
    (303, "Boat", "A", [(1444, "Feathermoon Stronghold"), (1444, "the Forgotten Coast")]),
    (11167, "Boat", "A", [(1437, "Menethil Harbor"), (1439, "Auberdine"), (1424, "Southshore")]),
    (11616, "Boat", "A", [(1439, "Auberdine"), (1453, "Stormwind Harbor")]),
    (11391, "Boat", "N", [(2548, "Powderfuse Port"), (1446, "Steamwheedle Port")]),
    (11398, "Boat", "A", [(2521, "Valanaar"), (1416, "Dalaran")]),
    (11457, "Boat", "H", [(2521, "Valanaar"), (1412, "Skywatcher Plateau")]),
    (None, "Tram", "A", [(1453, "Stormwind City"), (1455, "Ironforge")]),
]


def cached(cache, name, url):
    path = cache and os.path.join(cache, name)
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            return f.read()
    try:
        with urllib.request.urlopen(url, timeout=60) as r:
            text = r.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        if e.code != 404:
            raise
        text = "{}"
    time.sleep(0.15)
    if path:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    return text


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    cache = sys.argv[2] if len(sys.argv) > 2 else None

    def table(name):
        return list(csv.DictReader(io.StringIO(cached(cache, "db_%s.csv" % name, TABLE % (name, build)))))

    def tooltip(kind, n):
        d = json.loads(cached(cache, "tt_%s_%s.json" % (kind, n), TOOLTIP % (kind, n)))
        return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", d.get("tooltip", "")))

    names = {int(r["ID"]): r["Name_lang"] for r in table("UiMap")}
    types = {int(r["ID"]): r["Type"] for r in table("UiMap")}
    zones, rects = {}, {}       # area ID -> map, map -> where it is
    for r in table("UiMapAssignment"):
        if r["AreaID"] != "0" and types[int(r["UiMapID"])] == "3":
            zones[int(r["AreaID"])] = int(r["UiMapID"])
            rects[int(r["UiMapID"])] = (r["MapID"], *(float(r["Region_%d" % i]) for i in (0, 1, 3, 4)))
    byname = {names[m]: m for m in zones.values()}
    activities = table("GroupFinderActivity")

    # Levels
    finder = {}
    for r in activities:
        if r["GroupFinderCategoryID"] == "116":
            m = byname.get(r["FullName_lang"]) or byname.get("The " + r["FullName_lang"])
            if not m:
                sys.exit("the group finder's %s isn't a zone we know" % r["FullName_lang"])
            finder[m] = (int(r["MinLevel"]), int(r["MaxLevelSuggestion"]))
    levels = {}
    for area, m in zones.items():
        text = tooltip("zone", area)
        if "Type: City" in text:
            continue
        found, own = re.search(r"Level (\d+)-(\d+)", text), finder.get(m)
        if found:
            lo, hi = int(found[1]), int(found[2])
            if own:
                lo, hi = max(lo, own[0]), min(hi, own[1])
            assert lo <= hi, (names[m], text, own)
            levels[m] = (lo, hi)
        elif own:
            levels[m] = own

    # Dungeons and raids
    maps = {int(r["ID"]): r["MapName_lang"] for r in table("Map")}
    instances = {}
    for r in activities:
        i, raid = int(r["MapID"]), r["GroupFinderCategoryID"] == "114"
        if r["GroupFinderCategoryID"] not in ("2", "114"):
            continue
        if i not in ENTRANCES:
            print("left out, no source for the entrance:", r["FullName_lang"])
            continue
        lo, hi, was = int(r["MinLevel"]), int(r["MaxLevelSuggestion"]), instances.get(i)
        if was and was[2] != raid:
            continue            # a dungeon that's also listed as a raid
        instances[i] = (min(lo, was[0]), max(hi, was[1]), raid) if was else (lo, hi, raid)

    # Ships
    waits = collections.defaultdict(list)
    for r in table("TaxiPathNode"):
        if int(r["Delay"]) > 0:
            waits[r["PathID"]].append((r["ContinentID"], float(r["Loc_0"]), float(r["Loc_1"])))
    ships = []
    for path, kind, side, stops in SHIPS:
        for m, place in stops if path else []:
            c, s, e, n, w = rects[m]
            if not any(q[0] == c and s <= q[1] <= n and e <= q[2] <= w for q in waits[str(path)]):
                sys.exit("path %s doesn't stop at %s in %s" % (path, place, names[m]))
        ships.append("|".join([kind, side] + ["%d:%s" % s for s in stops]))

    lines = ["-- What Zone info knows of each zone. Written by tools/zone_info.py (build %s), which says" % build,
             "-- where each kind comes from: don't edit it here. Fishing skill is in Fishing's own Data.lua,",
             "-- herbs and ore in GatherData.lua.",
             "", "local _, CF = ...", "local T = CF.Map", "",
             "-- [map] = { from, to }", "T.ZONE_LEVELS = {"]
    lines += ["    [%d] = { %d, %d }, -- %s" % (m, *levels[m], names[m]) for m in sorted(levels)]
    lines += ["}", "", '-- "name|from|to|r for a raid|maps with a way in"', "T.INSTANCES = {"]
    for i in sorted(instances, key=lambda i: (instances[i][2], instances[i][:2], maps[i])):
        lo, hi, raid = instances[i]
        lines.append('    "%s|%d|%d|%s|%s",' % (maps[i], lo, hi, "r" if raid else "", ",".join(map(str, ENTRANCES[i]))))
    lines += ["}", "", '-- "kind|side|map:place|map:place", side A, H or N for both', "T.SHIPS = {"]
    lines += ['    "%s",' % s for s in ships]
    lines.append("}")
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(len(levels), "zones with levels,", len(instances), "instances,", len(ships), "ships")


if __name__ == "__main__":
    main()
