"""Rebuild Modules/Map/GatherData.lua: herbs, ore, fishing pools and chests, and where they are.

    NODES_CACHE=<folder> python3 tools/map_nodes.py [build]

Which object IDs to ask about comes from CMaNGOS' public Classic database (one 13 MB file).
Each one's name, kind and the skill it needs are then read from Wowhead's WoW Forever
database, one after another (about 200 short answers, a few minutes; $NODES_CACHE keeps
them, so a second run asks nothing). What it doesn't know in WoW Forever is left out.

Where they are, in world yards:
  SEEN     Wowhead's WoW Forever positions. Its answers only cover one zone per object ID.
  CLASSIC  the Classic database's, for everywhere else. Where the two can be compared, about
           four in ten are also on Wowhead's Forever map (the script prints how many), which
           only has what its visitors came across. So the addon says which kind a spot is.
Spots of one kind within 15 yards of each other are one spot with several names, since
different veins share a place. Only Azeroth's open world: dungeons have no map to draw on.
Maps come from the game's own table (UiMapAssignment on wago.tools), and so does how hard a
locked chest is to pick (Lock).
"""
import collections, csv, gzip, io, json, math, os, re, sys, tempfile, time, urllib.error, urllib.request

BUILD = "1.60.1.71619"
HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = os.path.join(os.path.dirname(HERE), "Modules", "Map", "GatherData.lua")
CACHE = os.environ.get("NODES_CACHE") or tempfile.mkdtemp()
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
TIP = "https://nether.wowhead.com/tooltip/%s/%s?dataEnv=16&locale=0"
CONTINENTS = {0, 1}
APART = 15
PICKLOCK, HERBS, ORE = 1, 2, 3      # LockType

# Things to open that are worth walking to, whoever you are: no quest objects.
CHESTS = re.compile(r"^((Large )?(Battered|Solid) Chest|Large (Iron|Mithril) Bound Chest|(Battered|Dented|Mossy|Waterlogged|Scarlet) Footlocker"
                    r"|Hidden Strongbox|Buccaneer's Strongbox|Small Lockbox|Duskwood Chest|(Alliance|Horde|Troll) Chest|(Armor|Weapon) Crate"
                    r"|Box of Assorted Parts|(Large )?Scarab Coffer|Giant Clam)$")
CRATES = re.compile(r"^(Food Crate|Water Barrel|Barrel of (Milk|Melon Juice|Sweet Nectar)|Sack of Oats)$")
# The ore in a vein, for its icon. Herbs are named like what they give.
ORES = {"Copper": 2770, "Tin": 2771, "Silver": 2775, "Iron": 2772, "Gold": 2776, "Mithril": 3858, "Truesilver": 7911,
        "Thorium": 10620, "Dark Iron": 11370, "Incendicite": 3340, "Bloodstone": 4278, "Indurium": 5833,
        "Small Obsidian": 22202, "Large Obsidian": 22203}


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "addon data script"})
    with urllib.request.urlopen(req, timeout=300) as r:
        return r.read()


def cached(name, url):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        body = get(url)
        with open(path, "wb") as f:
            f.write(body)
    with open(path, "rb") as f:
        return f.read()


def table(name, build):
    return list(csv.DictReader(io.StringIO(cached(f"{name}_{build}.csv", f"https://wago.tools/db2/{name}/csv?build={build}").decode("utf-8"))))


def classic(names):
    """The rows of some tables of the Classic database, as { column = text }."""
    row = re.compile(r"\(((?:'(?:[^'\\]|\\.|'')*'|[^()'])*)\)")
    cell = re.compile(r"'(?:[^'\\]|\\.|'')*'|[^,]+")
    out, cols, cur = {n: [] for n in names}, {}, None
    for line in io.StringIO(gzip.decompress(cached("classic.sql.gz", CLASSIC)).decode("utf-8", "replace")):
        m = re.match(r"CREATE TABLE `(\w+)`", line)
        if m:
            cur = cols[m.group(1)] = []
            continue
        m = re.match(r"  `(\w+)` ", line)
        if m:
            cur.append(m.group(1))
            continue
        m = re.match(r"INSERT INTO `(\w+)` VALUES", line)
        if m and m.group(1) in out:
            for t in row.finditer(line, m.end()):
                cells = [re.sub(r"\\(.)", r"\1", c[1:-1]) if c[:1] == "'" else c for c in cell.findall(t.group(1))]
                assert len(cells) == len(cols[m.group(1)]), (m.group(1), cells)
                out[m.group(1)].append(dict(zip(cols[m.group(1)], cells)))
    return out


def tip(kind, ident):
    """Wowhead's answer for an object or item, {} when it has none."""
    path = os.path.join(CACHE, f"{kind}_{ident}.json")
    if not os.path.exists(path):
        for attempt in range(4):
            try:
                body = get(TIP % (kind, ident))
                break
            except urllib.error.HTTPError as e:
                if e.code == 404:
                    body = b"{}"
                    break
                if attempt == 3:
                    raise
            time.sleep(2 + 3 * attempt)
        with open(path, "wb") as f:
            f.write(body)
        time.sleep(0.4)
    with open(path) as f:
        return json.load(f)


class Spots:
    """Places of one kind on one continent; a place near one already there joins it."""

    def __init__(self):
        self.cells, self.list = collections.defaultdict(list), []

    def near(self, n, w):
        best = None
        for i in range(int(n // APART) - 1, int(n // APART) + 2):
            for j in range(int(w // APART) - 1, int(w // APART) + 2):
                for s in self.cells[i, j]:
                    d = math.dist((n, w), s[:2])
                    if d < APART and (not best or d < best[0]):
                        best = (d, s)
        return best and best[1]

    def add(self, n, w, node, seen):
        s = self.near(n, w)
        if not s:
            s = (n, w, set(), seen)
            self.cells[int(n // APART), int(w // APART)].append(s)
            self.list.append(s)
        s[2].add(node)


def code(v):
    """A coordinate as two characters: 5 yard steps from -20000."""
    v = int((v + 20000) / 5 + 0.5)
    assert 0 <= v < 8100, v
    return "".join(chr(c + 35 + (c + 35 >= 92)) for c in divmod(v, 90))


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    db = classic(("gameobject", "gameobject_template", "gameobject_spawn_entry", "item_template"))
    locks = {}
    for r in table("Lock", build):
        for i in range(8):
            if r[f"Type_{i}"] == "2":
                locks.setdefault(r["ID"], {}).setdefault(int(r[f"_Index_{i}"]), int(r[f"Skill_{i}"]))

    kinds = {}
    for t in db["gameobject_template"]:
        lock, ident = locks.get(t["data0"], {}), int(t["entry"])
        if t["type"] == "25":
            kinds[ident] = "pool"
        elif t["type"] == "3":
            for ix, kind in ((HERBS, "herb"), (ORE, "ore")):
                if lock.get(ix):
                    kinds[ident] = kind
            if CHESTS.match(t["name"]):
                kinds[ident] = "chest"
            elif CRATES.match(t["name"]):
                kinds[ident] = "crate"
    picks = {int(t["entry"]): locks.get(t["data0"], {}).get(PICKLOCK, 0) for t in db["gameobject_template"]}

    nodes = {}      # (name, kind) -> { ids, skill }
    of = {}         # object ID -> (name, kind)
    SAYS = {"Herb": "herb", "Mining Node": "ore", "Fishing Pool": "pool", "Container": "box", "Chest": "box"}
    for ident, kind in sorted(kinds.items()):
        d = tip("object", ident)
        if not d.get("name"):
            continue
        lines = re.findall(r"<td>(?:<b[^>]*>)?([^<]+)", d["tooltip"])
        says = next((SAYS[x] for x in lines if x in SAYS), None)
        if says != kind and not (says == "box" and kind in ("chest", "crate")):
            print("left out, Wowhead says it's something else:", ident, d["name"], lines)
            continue
        need = re.search(r"Requires (Herbalism|Mining) \((\d+)\)", d["tooltip"])
        skill = int(need.group(2)) if need else kind == "chest" and picks[ident] or 0
        key = (d["name"], kind)
        n = nodes.setdefault(key, {"ids": [], "skill": skill})
        n["skill"] = min(n["skill"], skill)
        n["ids"].append(ident)
        of[ident] = key

    # Icons: the herb or ore itself.
    herbs = {i["name"]: int(i["entry"]) for i in db["item_template"] if i["class"] in ("7", "15", "0", "12")}
    for (name, kind), n in nodes.items():
        item = None
        if kind == "herb":
            item = herbs.get(name)
        elif kind == "ore":
            item = next((ORES[o] for o in sorted(ORES, key=len, reverse=True) if o in name), None)
        d = tip("item", item) if item else {}
        n["icon"] = d.get("icon")
        if kind in ("herb", "ore"):
            print(f"  {name} ({n['skill']}): {d.get('name')}, {n['icon']}")

    order = ["herb", "ore", "pool", "chest", "crate"]
    keys = sorted(nodes, key=lambda k: (order.index(k[1]), nodes[k]["skill"], k[0]))
    number = {k: i + 1 for i, k in enumerate(keys)}

    zones = {}
    for r in table("UiMapAssignment", build):
        if r["UiMin_0"] == "0" and r["UiMax_0"] == "1" and r["AreaID"] != "0":
            zones.setdefault(int(r["AreaID"]), (int(r["MapID"]), *(float(r[f"Region_{i}"]) for i in (3, 4, 0, 1))))

    places = collections.defaultdict(Spots)     # (continent, kind)
    compared = {}
    for ident, key in of.items():
        m = tip("object", ident).get("map") or {}
        if not m.get("coords") or m["zone"] not in zones:
            continue
        cont, top, left, bottom, right = zones[m["zone"]]
        compared.setdefault(key, []).append((cont, top, left, bottom, right))
        for floor in m["coords"].values():
            for x, y in floor:
                places[cont, key[1]].add(top - y / 100 * (top - bottom), left - x / 100 * (left - right), number[key], True)

    spawn = collections.defaultdict(list)
    for r in db["gameobject_spawn_entry"]:
        spawn[r["guid"]].append(int(r["entry"]))
    same = total = 0
    for r in db["gameobject"]:
        cont = int(r["map"])
        if cont not in CONTINENTS:
            continue
        for ident in [int(r["id"])] if r["id"] != "0" else spawn[r["guid"]]:
            key = of.get(ident)
            if key:
                n, w = float(r["position_x"]), float(r["position_y"])
                p = places[cont, key[1]]
                if any(c == cont and b < n < t and x < w < l for c, t, l, b, x in compared.get(key, [])):
                    s = p.near(n, w)
                    total, same = total + 1, same + bool(s and s[3])
                p.add(n, w, number[key], False)
    print(f"{same} of {total} Classic spots that can be compared are on Wowhead's Forever map")

    groups = {True: collections.defaultdict(lambda: collections.defaultdict(list)), False: collections.defaultdict(lambda: collections.defaultdict(list))}
    for (cont, kind), p in places.items():
        for n, w, names, seen in p.list:
            groups[seen][cont][",".join(map(str, sorted(names)))].append((n, w))

    out = ["-- Herbs, ore, fishing pools and chests: names, skills, object IDs and where they are.",
           "-- Written by tools/map_nodes.py, which says where it's all from: change that, not this.",
           "-- NODES[i] = { name, kind, skill it needs (Lockpicking for a chest), icon, { object IDs } }",
           "-- SEEN and CLASSIC [continent][\"numbers of the nodes there\"] = spots, four characters each:",
           "-- north and west in yards, in steps of 5 from -20000, base 90 from \"#\" without the backslash.",
           "local _, CF = ...", "local G = {}", "CF.GatherData = G", "", "G.NODES = {"]
    for k in keys:
        n = nodes[k]
        out.append('    { "%s", "%s", %d, %s, { %s } },' % (k[0], k[1], n["skill"], '"%s"' % n["icon"] if n["icon"] else "false", ", ".join(map(str, n["ids"]))))
    out.append("}")
    for name, seen in (("SEEN", True), ("CLASSIC", False)):
        out += ["", f"G.{name} = {{"]
        count = 0
        for cont, sets in sorted(groups[seen].items()):
            out.append(f"    [{cont}] = {{")
            for names, pts in sorted(sets.items(), key=lambda s: [int(x) for x in s[0].split(",")]):
                count += len(pts)
                out.append('        ["%s"] = "%s",' % (names, "".join(code(n) + code(w) for n, w in sorted(pts))))
            out.append("    },")
        out.append("}")
        print(name, count, "spots")
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(TARGET, os.path.getsize(TARGET), "bytes")


if __name__ == "__main__":
    main()
