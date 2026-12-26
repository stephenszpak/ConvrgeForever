"""Rebuild Modules/Map/PlacesData.lua: who and what stands where in the world.

    PLACES_CACHE=<folder> python3 tools/map_places.py [build] [-v]      (-v lists who is left out)

Which IDs to ask about comes from CMaNGOS' public Classic database (one 13 MB file):
people who train, fly, bank, sell and so on, and the mailboxes. That's about 1,650, and
each one's name, title and position are then read from Wowhead's WoW Forever database,
three at a time (some five minutes; $PLACES_CACHE keeps the answers, so a second run asks
nothing). Whoever it doesn't know in WoW Forever, or knows no position for, is left out.
So are people new in WoW Forever: there is no list of them to ask from.

From the game's own tables (wago.tools): which side somebody serves (FactionTemplate, by
the faction in the Classic database), maps, towns and landmarks (AreaPOI), and dungeon
entrances (Map: where you go back in after dying inside. The new dungeons have none yet).
A * after the side means the position is the Classic database's, unchecked for WoW
Forever: spirit healers outside the one zone Wowhead's answer covers, mailboxes it knows
but has no position for, and Stratholme's back door.
A mailbox belongs to a side when everybody within 120 yards of it does.
"""
import collections, concurrent.futures, csv, gzip, html, io, json, os, re, sys, tempfile, time, urllib.error, urllib.request

BUILD = "1.60.1.71619"
HERE = os.path.dirname(os.path.abspath(__file__))
TARGET = os.path.join(os.path.dirname(HERE), "Modules", "Map", "PlacesData.lua")
CACHE = os.environ.get("PLACES_CACHE") or tempfile.mkdtemp()
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
TIP = "https://nether.wowhead.com/tooltip/%s/%s?dataEnv=16&locale=0"
CONTINENTS = {"0", "1"}
SPIRIT_HEALER, MAILBOX_TYPE = "6491", "19"

# What each flag in the Classic database says somebody does, the most telling first.
FLAGS = ((8, "flight"), (128, "inn"), (256, "bank"), (4096, "auction"), (8192, "stable"),
         (2048, "battle"), (512, "guild"), (1024, "guild"), (16384, "repair"), (4, "vendor"))
VENDOR, TRAINER = 4, 16
CLASSES = "Warrior|Paladin|Hunter|Rogue|Priest|Shaman|Mage|Warlock|Druid"
# Words in a trainer's title and the profession they stand for.
CRAFTS = (("Leather", "Leatherworking"), ("Alchem", "Alchemy"), ("Enchant", "Enchanting"), ("Engineer", "Engineering"),
          ("Tailor", "Tailoring"), ("Shadoweave", "Tailoring"), ("Blacksmith", "Blacksmithing"), ("Armorsmith", "Blacksmithing"),
          ("Weaponsmith", "Blacksmithing"), ("Weapon Crafter", "Blacksmithing"), ("Armor Crafter", "Blacksmithing"),
          ("Herbal", "Herbalism"), ("Skinn", "Skinning"), ("Mining", "Mining"), ("Miner", "Mining"), ("Fish", "Fishing"),
          ("Cook", "Cooking"), ("Butcher", "Cooking"), ("First Aid", "First Aid"), ("Physician", "First Aid"),
          ("Trauma Surgeon", "First Aid"))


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
    text = cached(f"{name}_{build}.csv", f"https://wago.tools/db2/{name}/csv?build={build}").decode("utf-8")
    return list(csv.DictReader(io.StringIO(text)))


def classic(names):
    """The rows of some tables of the Classic database, as lists of text."""
    row = re.compile(r"\(((?:'(?:[^'\\]|\\.|'')*'|[^()'])*)\)")
    cell = re.compile(r"'(?:[^'\\]|\\.|'')*'|[^,]+")
    out = {n: [] for n in names}
    for line in io.StringIO(gzip.decompress(cached("classic.sql.gz", CLASSIC)).decode("utf-8", "replace")):
        m = re.match(r"INSERT INTO `(\w+)` VALUES", line)
        if m and m.group(1) in out:
            out[m.group(1)] += [[c.strip("'").replace("\\'", "'") for c in cell.findall(t.group(1))] for t in row.finditer(line, m.end())]
    return out


def tip(kind, ident):
    """Wowhead's answer for an NPC or object, {} when it has none."""
    path = os.path.join(CACHE, f"{kind}_{ident}.json")
    if os.path.exists(path):
        with open(path) as f:
            return json.load(f)
    for attempt in range(4):
        try:
            d = json.loads(get(TIP % (kind, ident)))
            break
        except urllib.error.HTTPError as e:
            if e.code == 404:
                d = {}
                break
        except Exception:
            pass
        time.sleep(2 + 3 * attempt)
    else:
        sys.exit(f"no answer for {kind} {ident}: stopping, run it again later")
    with open(path, "w") as f:
        json.dump(d, f)
    time.sleep(0.2)
    return d


def title(d):
    cells = [html.unescape(re.sub(r"<[^>]+>", "", c)).strip() for c in re.findall(r"<td>(.*?)</td>", d.get("tooltip", ""), re.S)]
    if len(cells) > 1 and not re.match(r"Level |\w* ?\((Normal|Elite|Rare|Rare Elite|Boss)\)", cells[1]):
        return cells[1]
    return ""


def points(d):
    m = d.get("map") or {}
    return str(m.get("zone") or ""), [(p[0], p[1]) for lst in (m.get("coords") or {}).values() for p in lst if p != [0, 0]]


def middle(pts):
    """The point nearest the middle of all of them: somebody who walks about is somewhere on the way."""
    cx, cy = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
    return min(pts, key=lambda p: (p[0] - cx) ** 2 + (p[1] - cy) ** 2)


def groups(pts, apart=1.5):
    """Several of the same thing in one zone: one point for each place."""
    out = []
    for p in sorted(pts):
        near = next((g for g in out if any(abs(p[0] - q[0]) <= apart and abs(p[1] - q[1]) <= apart for q in g)), None)
        if near:
            near.append(p)
        else:
            out.append([p])
    return [middle(g) for g in out]


def kind_of(flags, text):
    """A kind and, for trainers, what they teach."""
    if flags & TRAINER or re.search(r"Trainer$", text):
        m = re.search(rf"\b({CLASSES})\b", text)
        if text == "Portal Trainer":
            return "portal", "Portals"
        if text == "Weapon Master":
            return "weapon", ""
        if "Riding" in text or "Mechanostrider Pilot" in text:
            return "riding", ""
        if text in ("Pet Trainer", "Demon Trainer"):
            return "pet", ""
        if m and "Horse" not in text:
            return "class", m.group(1).upper()
        if text in ("High Priest", "Master Mage"):
            return "class", text.split()[-1].upper()
        for word, craft in CRAFTS:
            if word in text:
                return "craft", craft
        if flags & TRAINER and not flags & ~(TRAINER | 3):
            return None, None
    for flag, kind in FLAGS:
        if flags & flag:
            return kind, ""
    return None, None


class Maps:
    """Between a map's own 0-100 and yards in the world."""
    def __init__(self, build):
        types = {r["ID"]: r for r in table("UiMap", build)}
        self.byArea, self.rect = {}, {}
        for r in table("UiMapAssignment", build):
            m = types.get(r["UiMapID"])
            if m and m["Type"] == "3" and m["System"] == "0" and r["AreaID"] != "0":
                self.byArea[r["AreaID"]] = r["UiMapID"]
                self.rect[r["UiMapID"]] = (r["MapID"], *(float(r[f"Region_{i}"]) for i in (0, 1, 3, 4)))
        self.name = {k: types[k]["Name_lang"] for k in self.rect}
        self.city = {k for k in self.rect if types[k]["Flags"] == "0"}
        self.parent = {r["ID"]: r["ParentAreaID"] for r in table("AreaTable", build)}

    def world(self, ui, x, y):
        c, south, east, north, west = self.rect[ui]
        return c, north - y / 100 * (north - south), west - x / 100 * (west - east)

    def on(self, ui, c, n, w):
        rc, south, east, north, west = self.rect[ui]
        if rc != c or not (south <= n <= north and east <= w <= west):
            return None
        return (west - w) / (west - east) * 100, (north - n) / (north - south) * 100

    def zone(self, area):
        while area and area != "0":
            if area in self.byArea:
                return self.byArea[area]
            area = self.parent.get(area)


def door_area(maps, name, build):
    """The part of a zone named after a dungeon, where there is one."""
    return next((r["ID"] for r in table("AreaTable", build) if r["AreaName_lang"] == name and r["ParentAreaID"] != "0" and maps.zone(r["ID"])), None)


def nearest_map(maps, known, c, n, w):
    """The zone a world position is in: that of the closest person we know, whose map also shows it."""
    best = None
    for kc, kn, kw, ui in known:
        if kc == c and maps.on(ui, c, n, w):
            d = (kn - n) ** 2 + (kw - w) ** 2
            if not best or d < best[0]:
                best = (d, ui)
    return best and best[1]


def main():
    args = [a for a in sys.argv[1:] if a != "-v"]
    build = args[0] if args else BUILD
    os.makedirs(CACHE, exist_ok=True)
    maps = Maps(build)
    old = classic({"creature_template", "creature", "gameobject_template", "gameobject", "areatrigger_teleport"})
    enemy = {r["ID"]: int(r["EnemyGroup"]) for r in table("FactionTemplate", build)}

    def side(faction):
        e = enemy.get(faction, 0)
        return {0: "B", 4: "A", 2: "H"}.get(e & 6)       # who they'd attack

    spawned = {r[1] for r in old["creature"] if r[2] in CONTINENTS}
    people = {r[0]: r for r in old["creature_template"] if r[0] in spawned and int(r[16]) & ~3 and r[0] != SPIRIT_HEALER}
    boxes = [r for r in old["gameobject_template"] if r[1] == MAILBOX_TYPE]
    with concurrent.futures.ThreadPoolExecutor(3) as ex:
        tips = dict(zip(people, ex.map(lambda i: tip("npc", i), people)))
        boxTips = [(r, d) for r, d in zip(boxes, ex.map(lambda r: tip("object", r[0]), boxes))]

    rows, left = [], collections.Counter()
    for ident, r in people.items():
        d = tips[ident]
        zone, pts = points(d)
        ui, text = maps.zone(zone), title(d)
        kind, what = kind_of(int(r[16]), text)
        who = side(r[9])
        why = not d and "not in WoW Forever" or not pts and "no position" or not ui and "not on a zone's map" \
            or not kind and "no job" or not who and "attacks both sides" or None
        if why:
            left[why] += 1
            if "-v" in sys.argv: print(why, ident, r[1], r[2])
            continue
        x, y = middle(pts)
        rows.append({"map": ui, "kind": kind, "side": who, "x": x, "y": y, "name": html.unescape(d["name"]), "title": text, "what": what,
                     "repair": bool(int(r[16]) & 16384)})
    for i, row in enumerate(rows):
        row["world"] = maps.world(row["map"], row["x"], row["y"])

    for r, d in boxTips:
        zone, pts = points(d)
        ui = maps.zone(zone)
        spots = [(ui, *p, "") for p in groups(pts)] if ui else []
        if d and not spots:
            for q in old["gameobject"]:
                if q[1] == r[0] and q[2] in CONTINENTS:
                    at = [(u, p) for u in maps.rect for p in [maps.on(u, q[2], float(q[4]), float(q[5]))] if p]
                    at.sort(key=lambda a: a[0] not in maps.city)        # a city's own map first
                    if at:
                        spots.append((at[0][0], *at[0][1], "*"))
        if not spots:
            left["mailbox without a position"] += 1
        for ui, x, y, mark in spots:
            c, n, w = maps.world(ui, x, y)
            near = {o["side"] for o in rows if o["kind"] != "mail" and o["world"][0] == c
                    and (o["world"][1] - n) ** 2 + (o["world"][2] - w) ** 2 < 120 ** 2} - {"B"}
            rows.append({"map": ui, "kind": "mail", "side": (near.pop() if len(near) == 1 else "B") + mark, "x": x, "y": y,
                         "name": "", "title": "", "what": "", "world": (c, n, w)})

    known = [(*o["world"], o["map"]) for o in rows if o["map"] not in maps.city]
    inCity = [(*o["world"], o["map"]) for o in rows if o["map"] in maps.city]
    for r in table("AreaPOI", build):       # so towns help tell zones apart too
        ui = maps.zone(r["AreaID"])
        if ui and r["ContinentID"] in CONTINENTS and maps.on(ui, r["ContinentID"], float(r["Pos_0"]), float(r["Pos_1"])):
            known.append((r["ContinentID"], float(r["Pos_0"]), float(r["Pos_1"]), ui))

    def add(kind, name, c, n, w, area=None, side="B"):
        ui = maps.zone(area) if area else nearest_map(maps, known, c, n, w) or next((m for m in maps.city if maps.on(m, c, n, w)), None)
        at = ui and maps.on(ui, c, n, w)
        if at:
            rows.append({"map": ui, "kind": kind, "side": side, "x": at[0], "y": at[1], "name": name, "title": "", "what": "", "world": (c, n, w)})
        else:
            print("no map for", kind, name, c, n, w, file=sys.stderr)

    seen = []
    def spirit(c, n, w, side):
        if abs(n) < 15000 and not any(s[0] == c and abs(s[1] - n) < 100 and abs(s[2] - w) < 100 for s in seen):
            seen.append((c, n, w))
            add("spirit", "", c, n, w, side=side)
    zone, pts = points(tip("npc", SPIRIT_HEALER))
    for p in groups(pts):
        spirit(*maps.world(maps.zone(zone), *p), "B")
    for r in old["creature"]:
        if r[1] == SPIRIT_HEALER and r[2] in CONTINENTS:
            spirit(r[2], float(r[4]), float(r[5]), "B*")

    for r in table("Map", build):
        if r["InstanceType"] in ("1", "2") and float(r["Corpse_0"]) != 0 and "unused" not in r["MapName_lang"]:
            c, n, w = r["CorpseMapID"], float(r["Corpse_0"]), float(r["Corpse_1"])
            town = next((m for kc, kn, kw, m in inCity if kc == c and abs(kn - n) < 100 and abs(kw - w) < 100), None)
            add("dungeon", r["MapName_lang"], c, n, w,
                next((a for a, m in maps.byArea.items() if m == town), None) or door_area(maps, r["MapName_lang"], build))
    back = next(r for r in old["areatrigger_teleport"] if r[1] == "Stratholme - Exiting Back Door")
    add("dungeon", "Stratholme (service entrance)", back[6], float(back[7]), float(back[8]), side="B*")

    places = set()
    for r in table("AreaPOI", build):
        if r["ContinentID"] not in CONTINENTS or r["PlayerConditionID"] != "0" or r["WorldStateID"] != "0" or not r["Name_lang"]:
            continue
        if r["Importance"] == "0" and r["Flags"] == "0":        # shops of a city that isn't there
            continue
        c, n, w = r["ContinentID"], float(r["Pos_0"]), float(r["Pos_1"])
        if (r["Name_lang"], c) not in places:
            places.add((r["Name_lang"], c))
            add("place", r["Name_lang"], c, n, w, r["AreaID"] if maps.zone(r["AreaID"]) else None)

    write(rows, maps, build)
    print(len(rows), "places,", collections.Counter(o["kind"] for o in rows).most_common(), "left out:", dict(left))


def write(rows, maps, build):
    titles = collections.Counter(o["title"] for o in rows if o["title"])
    index = {t: i + 1 for i, (t, _) in enumerate(sorted(titles.items(), key=lambda t: (-t[1], t[0])))}
    byMap = collections.defaultdict(list)
    for o in rows:
        cells = [o["kind"] + ("+" if o.get("repair") and o["kind"] != "repair" else ""), o["side"], "%d" % round(o["x"] * 10), "%d" % round(o["y"] * 10),
                 str(index.get(o["title"], "")), o["name"], o["what"]]
        assert not any(c in "".join(cells) for c in "~;]"), cells
        byMap[int(o["map"])].append("~".join(cells).rstrip("~"))
    out = ["-- Who and what stands where. Written by tools/map_places.py, which says where it's all from",
           f"-- (tables of build {build}); don't edit it by hand. Places.lua takes it apart when it's first needed.",
           "-- ROWS[map] = kind (+ also repairs)~side (A, H or B for both; * a Classic position)~x~y (in tenths of a percent)~number in",
           "-- TITLES~name~what's taught, with ; between rows.", "", "local _, CF = ...", "local D = {}", "CF.PLACES = D", "",
           "D.TITLES = [[" + ";".join(sorted(index, key=index.get)) + "]]", "", "D.ROWS = {"]
    for ui in sorted(byMap):
        out.append(f"    [{ui}] = [[" + ";".join(sorted(set(byMap[ui]))) + "]],     -- " + maps.name[str(ui)])
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out + ["}", ""]))


if __name__ == "__main__":
    main()
