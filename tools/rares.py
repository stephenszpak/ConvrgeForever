"""Rebuild Modules/Journal/RareData.lua: rare creatures, where they are and what they may drop.

    NODES_CACHE=<folder> python3 tools/rares.py [build]

The folder is the one tools/map_nodes.py keeps, whose reading code this uses. The first run asks for about 420
tooltips, one after another; the folder keeps them. If the site refuses, the asking ends there (after one wait when
it only says "too many") and nothing is written.

  * Which creatures to ask about: those CMaNGOS' public Classic database calls rare, and the rare beasts of
    Modules/Class/HunterData.lua, which were found in WoW Forever's own list.
  * Name, level, rare or rare elite, and places: Wowhead's WoW Forever tooltips. One that isn't rare there is left out.
  * Only from Classic: places where the tooltip has none (marked *), how long one takes to come back, which dungeon
    one is in, and its loot: uncommon or better things of its own, not what many creatures share, and
    only items WoW Forever's own tables or tooltips still have under that name.
Rares that are new in WoW Forever aren't in either list. The addon learns those when it meets them.
"""
import collections, html, json, math, os, re, sys, time, urllib.error

from map_nodes import BUILD, CACHE, TIP, classic, get, table
from map_places import Maps, nearest_map

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "Modules", "Journal", "RareData.lua")
SPOTS, LOOT = 6, 6          # kept for each
SHARED = 4                  # an item more loot tables than this have isn't a rare's own
waited = False


def tip(kind, ident):
    global waited
    path = os.path.join(CACHE, f"{kind}_{ident}.json")
    while not os.path.exists(path):
        try:
            body = get(TIP % (kind, ident))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                body = b"{}"
            elif e.code == 429 and not waited:
                waited = True
                wait = e.headers.get("Retry-After") or ""
                time.sleep(max(60, int(wait) if wait.isdigit() else 0))
                continue
            else:
                sys.exit(f"the site answered {e.code} for {kind} {ident}: nothing written")
        with open(path, "wb") as f:
            f.write(body)
        time.sleep(0.3)
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def spread(pts, most, apart):
    """A few points that stand for many: each one is the middle of those around it, the busiest places first."""
    left, out = list(pts), []
    while left and len(out) < most:
        best = max(left, key=lambda p: sum(abs(p[0] - q[0]) <= apart and abs(p[1] - q[1]) <= apart for q in left))
        near = [q for q in left if abs(best[0] - q[0]) <= apart and abs(best[1] - q[1]) <= apart]
        cx, cy = sum(q[0] for q in near) / len(near), sum(q[1] for q in near) / len(near)
        out.append(min(near, key=lambda q: (q[0] - cx) ** 2 + (q[1] - cy) ** 2))
        left = [q for q in left if q not in near]
    return out


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    maps = Maps(build)
    db = classic(("creature_template", "creature", "creature_spawn_entry", "creature_loot_template", "item_template"))
    old = {int(c["Entry"]): c for c in db["creature_template"]}
    with open(os.path.join(ROOT, "Modules", "Class", "HunterData.lua"), encoding="utf-8") as f:
        beasts = {int(i) for i in re.findall(r'\[(\d+)\] = \{ [^}]*"re?"[^}]*\}', f.read())}
    ids = sorted({i for i, c in old.items() if c["Rank"] in "24"} | beasts)

    spawn = collections.defaultdict(list)
    for r in db["creature_spawn_entry"]:
        spawn[r["guid"]].append(int(r["entry"]))
    born = collections.defaultdict(list)
    for r in db["creature"]:
        for i in [int(r["id"])] if r["id"] != "0" else spawn[r["guid"]]:
            born[i].append((r["map"], float(r["position_x"]), float(r["position_y"]), int(r["spawntimesecsmin"]), int(r["spawntimesecsmax"])))

    says, left, known = {}, collections.Counter(), []
    for i in ids:
        d = tip("npc", i)
        m = re.search(r"Level (\d+)(?: ?- ?(\d+))?[^<]*\((Rare(?: Elite)?)\)", d.get("tooltip", ""))
        if not m:
            left["not there" if not d.get("name") else "not rare in WoW Forever"] += 1
            continue
        at = d.get("map") or {}
        ui = maps.zone(str(at.get("zone") or ""))
        pts = [tuple(p) for floor in (at.get("coords") or {}).values() for p in floor if p != [0, 0]] if ui else []
        # Placed nowhere near where it stands in Classic: a mistake on one side or the other. It keeps Classic's place.
        was = [b for b in born[i] if b[0] in ("0", "1")]
        if pts and was and all(b[0] != maps.rect[ui][0] or math.dist(maps.world(ui, *p)[1:], b[1:3]) > 2500 for p in pts for b in was):
            print("somewhere else than in Classic:", i, d["name"], maps.name[ui], pts[0], was[0][:3])
            pts = []
        says[i] = (html.unescape(d["name"]), int(m[1]), int(m[2] or m[1]), "e" if "Elite" in m[3] else "r", ui, pts)
        known += [(*maps.world(ui, *p), ui) for p in pts]

    # What the client still has, by ID and name.
    here = {int(r["ID"]): r["Display_lang"] for r in table("ItemSparse", build)}
    def has(i, name):
        if i not in here:
            path = os.path.join(CACHE, f"item_{i}.json")
            if not os.path.exists(path):
                return False
            with open(path, encoding="utf-8") as f:
                here[i] = html.unescape(json.load(f).get("name") or "")
        return here[i] == name
    items = {int(r["entry"]): (r["name"], int(r["Quality"]), int(r["ItemLevel"])) for r in db["item_template"]}
    drops = collections.defaultdict(list)
    for r in db["creature_loot_template"]:
        i = int(r["item"])
        if int(r["mincountOrRef"]) > 0 and i in items and items[i][1] >= 2 and float(r["ChanceOrQuestChance"]) >= 0 and has(i, items[i][0]):
            drops[r["entry"]].append(i)
    shared = collections.Counter(i for entry in drops.values() for i in set(entry))

    zones, dungeons = collections.defaultdict(list), collections.defaultdict(list)
    for i, (name, low, high, rank, ui, pts) in says.items():
        spots, mark = collections.defaultdict(list), ""
        instance = next((b[0] for b in born[i] if b[0] not in ("0", "1")), None)
        if pts:
            spots[ui] = pts
        elif not instance:
            mark = "*"
            for c, n, w, _, _ in born[i]:
                m = nearest_map(maps, known, c, n, w)
                if m:
                    spots[m].append(maps.on(m, c, n, w))
        times = [(b[3], b[4]) for b in born[i] if b[4] >= 600]
        back = "%d-%d" % (min(t[0] for t in times) // 60, max(t[1] for t in times) // 60) if times else ""
        loot = sorted({x for x in drops[old[i]["LootId"]] if shared[x] <= SHARED} if i in old and old[i]["LootId"] != "0" else (), key=lambda x: (-items[x][1], -items[x][2], x))[:LOOT]
        def row(pts):
            text = "".join("%03d%03d" % (min(999, round(x * 10)), min(999, round(y * 10))) for x, y in spread(pts, SPOTS, 3))
            return "~".join((str(i), name, str(low), "" if high == low else str(high), rank + mark, text, back, ",".join(map(str, loot))))
        if spots:
            for m, p in spots.items():
                zones[int(m)].append((low, row(p)))
        elif instance:
            dungeons[int(instance)].append((low, row([])))
        else:
            left["no place"] += 1
            print("no place known for", i, name)

    out = ["-- Rare creatures. Written by tools/rares.py, which says where it's all from: change that, not this.",
           "-- NPC~name~level~highest level~r(are) or (rare) e(lite), * when the places are Classic's~places (three digits across, three down, in",
           "-- tenths of a percent)~minutes until it's back in Classic~loot known from Classic, with ; between rares.",
           "local _, CF = ...", "local D = {}", "CF.RARES = D", "", "D.ZONES = {       -- by the zone's map"]
    for m, rows in sorted(zones.items()):
        out.append(f"    [{m}] = [[{';'.join(r for _, r in sorted(rows))}]],     -- {maps.name[str(m)]}")
    out += ["}", "", "D.DUNGEONS = {    -- by the instance's map; where in Classic"]
    names = {int(r["ID"]): r["MapName_lang"] for r in table("Map", build)}
    for m, rows in sorted(dungeons.items()):
        out.append(f"    [{m}] = [[{';'.join(r for _, r in sorted(rows))}]],     -- {names.get(m)}")
    out.append("}")
    text = "\n".join(out) + "\n"
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(len(says), "rares,", sum(map(len, zones.values())), "in", len(zones), "zones,", sum(map(len, dungeons.values())), "in dungeons, left out:",
          dict(left), len(text), "bytes")


if __name__ == "__main__":
    main()
