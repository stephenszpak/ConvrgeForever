"""Rebuild Modules/Journal/QuestData.lua: the quests of the game.

    NODES_CACHE=<folder> python3 tools/quests.py [build]

The folder is the one tools/map_nodes.py keeps, whose reading code this uses. The first run asks for the
tooltip of every Classic quest the client still has (about 3,500 short answers, three at a time); the folder keeps
them. If the site refuses, the asking ends there (after one wait when it only says "too many") and the file is
written from what's known by then.

Names and numbers only, never a quest's text:
  * which quests exist: the client's own QuestV2 on this build;
  * names, and what a quest asks for: Wowhead's WoW Forever tooltips. A quest whose name or needs differ from
    Classic's keeps WoW Forever's and is marked (y); one there's no answer for keeps Classic's and isn't confirmed (-);
  * levels, sides, classes, chains, who gives and takes it, where they stand, and which creatures and objects
    carry the items: CMaNGOS' public Classic database. The addon says so.
The quests that are new in WoW Forever aren't here: the addon learns them from the quest log and the windows of NPCs.

Where somebody belongs when the maps of two zones cover the spot goes by the nearest person or town in
Modules/Map/PlacesData.lua, which has the zone from WoW Forever.
"""
import collections, concurrent.futures, html, json, math, os, re, sys, threading, time, urllib.error

from map_nodes import BUILD, CACHE, TIP, classic, get, table

TARGET = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "Journal", "QuestData.lua")
AT_ONCE = 3
refused = {"slow": False, "stop": None}
gate = threading.Lock()


def ask(ident, kind="quest"):
    """A tooltip, {} when there's none, None when the site wouldn't say. Doesn't push against a refusal."""
    path = os.path.join(CACHE, f"{kind}_{ident}.json")
    if not os.path.exists(path):
        with gate:          # everyone waits while one of us was told to
            if refused["stop"]:
                return None
        try:
            body = get(TIP % (kind, ident))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                body = b"{}"
            else:
                with gate:
                    if e.code == 429 and not refused["slow"]:
                        refused["slow"] = True
                        wait = e.headers.get("Retry-After") or ""
                        time.sleep(max(300, int(wait) if wait.isdigit() else 0))
                    elif not refused["stop"]:
                        refused["stop"] = e.code
                        print("the site answered", e.code, "for", kind, ident, "- no more is asked")
                return None
        except (urllib.error.URLError, OSError):
            return None
        with open(path + ".new", "wb") as f:
            f.write(body)
        os.replace(path + ".new", path)
        time.sleep(0.4)
    with open(path, encoding="utf-8") as f:
        return json.load(f)


ALLIANCE, HORDE, CLASSES = 77, 178, 1503
MOBS, SPOTS, APART = 3, 3, 160      # creatures kept for an item, places kept for a creature, yards that make one place
BAD = re.compile(r"<(NYI|TXT|TEST|UNUSED|DEP|OLD|CHANGE)|\bDND\b|\bDEPRECATED\b|\bUNUSED\b|\[(PH|DEP|NYI|TEST)|^(OLD|TEST|REUSE|zzOLD)\b|\bNYI\b", re.I)
CONTINENTS = {"0", "1"}


def clean(s):
    return re.sub(r"[~;|\n\]]", " ", html.unescape(s)).replace("\xa0", " ").strip()


def two(v, step):
    """A number as two characters, base 90 from "#" without the backslash."""
    v = int(v / step + 0.5)
    assert 0 <= v < 8100, v
    return "".join(chr(c + 35 + (c + 35 >= 92)) for c in divmod(v, 90))


def one(v):
    return chr(v + 35 + (v + 35 >= 92))


class Zones:
    """Which zone's map a place in the world belongs to."""

    def __init__(self, build):
        types = {r["ID"]: r for r in table("UiMap", build)}
        self.rect, self.of_area = {}, {}
        for r in table("UiMapAssignment", build):
            m = types.get(r["UiMapID"])
            if m and m["Type"] == "3" and m["System"] == "0" and r["AreaID"] != "0" and r["MapID"] in CONTINENTS:
                self.of_area[r["AreaID"]] = int(r["UiMapID"])
                self.rect[int(r["UiMapID"])] = (r["MapID"], *(float(r[f"Region_{i}"]) for i in (0, 1, 3, 4)))
        self.name = {m: types[str(m)]["Name_lang"] for m in self.rect}
        self.areas = {r["ID"]: r for r in table("AreaTable", build)}
        self.dungeons = {r["ID"] for r in table("Map", build) if r["InstanceType"] in ("1", "2", "3")}
        self.known = []
        with open(os.path.join(os.path.dirname(TARGET), "..", "Map", "PlacesData.lua"), encoding="utf-8") as f:
            for m, rows in re.findall(r"^    \[(\d+)\] = \[\[(.*?)\]\]", f.read(), re.M):
                if int(m) in self.rect:
                    c, south, east, north, west = self.rect[int(m)]
                    for row in rows.split(";"):
                        x, y = (int(v) / 1000 for v in row.split("~")[2:4])
                        self.known.append((c, north - y * (north - south), west - x * (west - east), int(m)))

    def zone(self, area):
        """The map of an area, or "i<map>" when it's in a dungeon."""
        while area in self.areas:
            if area in self.of_area:
                return self.of_area[area]
            if self.areas[area]["ContinentID"] in self.dungeons:
                return "i" + self.areas[area]["ContinentID"]
            area = self.areas[area]["ParentAreaID"]

    def at(self, c, n, w):
        if c not in CONTINENTS:
            return "i" + c if c in self.dungeons else None
        on = {m for m, (rc, south, east, north, west) in self.rect.items() if rc == c and south <= n <= north and east <= w <= west}
        if len(on) < 2:
            return next(iter(on), None)
        return min(((kn - n) ** 2 + (kw - w) ** 2, m) for kc, kn, kw, m in self.known if kc == c and m in on)[1]


def places(points):
    """The few places most of these stand in: [(map, north, west, yards across)], the fullest first."""
    left, out = list(points), []
    while left and len(out) < SPOTS:
        cells = collections.Counter((c, n // APART, w // APART) for c, n, w in left)
        (c, i, j), _ = max(cells.items(), key=lambda x: (x[1], x[0]))
        at = [p for p in left if p[0] == c and p[1] // APART == i and p[2] // APART == j]
        for _ in range(2):
            n, w = sum(p[1] for p in at) / len(at), sum(p[2] for p in at) / len(at)
            at = [p for p in left if p[0] == c and math.dist(p[1:], (n, w)) <= APART] or at
        out.append((c, n, w, max(math.dist(p[1:], (n, w)) for p in at), len(at)))
        left = [p for p in left if p not in at]
    # A lone straggler next to a crowd says nothing.
    most = max((o[4] for o in out), default=0)
    return [o for o in out if o[4] * 6 >= most]


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    db = classic(("quest_template", "creature_questrelation", "creature_involvedrelation", "gameobject_questrelation", "gameobject_involvedrelation",
                  "creature", "creature_template", "creature_spawn_entry", "gameobject", "gameobject_template", "gameobject_spawn_entry", "item_template",
                  "creature_loot_template", "gameobject_loot_template", "reference_loot_template", "game_event_quest", "conditions",
                  "spawn_group_spawn", "spawn_group_entry", "spawn_group"))
    now = {int(r["ID"]) for r in table("QuestV2", build)}
    Q = {int(r["entry"]): r for r in db["quest_template"] if int(r["entry"]) in now}
    with concurrent.futures.ThreadPoolExecutor(AT_ONCE) as pool:
        says = dict(zip(Q, pool.map(ask, Q)))
    zones = Zones(build)
    npc = {int(r["Entry"]): r for r in db["creature_template"]}
    obj = {int(r["entry"]): r for r in db["gameobject_template"]}
    item = {int(r["entry"]): r for r in db["item_template"]}
    called = {int(i): r["name"] for i, r in item.items()}
    called.update((int(r["ID"]), r["Display_lang"]) for r in table("ItemSparse", build) if r["Display_lang"])
    by_name = collections.defaultdict(set)
    for i, label in called.items():
        by_name[clean(label).lower()].add(i)
    enemy = {r["ID"]: int(r["EnemyGroup"]) for r in table("FactionTemplate", build)}

    # Where everybody stands.
    spawns = collections.defaultdict(list)
    kind_of = {r["Id"]: r["Type"] for r in db["spawn_group"]}
    group_entry, in_group = collections.defaultdict(list), collections.defaultdict(list)
    for r in db["spawn_group_entry"]:
        group_entry[r["Id"]].append(int(r["Entry"]))
    for r in db["spawn_group_spawn"]:
        in_group[kind_of.get(r["Id"]), r["Guid"]] += group_entry[r["Id"]]
    for kind, t, entries, number in (("n", "creature", "creature_spawn_entry", "0"), ("o", "gameobject", "gameobject_spawn_entry", "1")):
        several = collections.defaultdict(list)
        for r in db[entries]:
            several[r["guid"]].append(int(r["entry"]))
        for r in db[t]:
            for ident in [int(r["id"])] if r["id"] != "0" else several[r["guid"]] or in_group[number, r["guid"]]:
                spawns[kind, ident].append((r["map"], float(r["position_x"]), float(r["position_y"])))

    # Who carries an item.
    refs = collections.defaultdict(list)
    for r in db["reference_loot_template"]:
        refs[r["entry"]].append(r)
    loots = {"n": collections.defaultdict(list), "o": collections.defaultdict(list)}
    for ident, r in npc.items():
        if r["LootId"] != "0":
            loots["n"][r["LootId"]].append(ident)
    for ident, r in obj.items():
        if r["type"] == "3" and r["data1"] != "0":
            loots["o"][r["data1"]].append(ident)
    wanted = {int(q[f"ReqItemId{i}"]) for q in Q.values() for i in range(1, 5)} | {int(q[f"ReqSourceId{i}"]) for q in Q.values() for i in range(1, 5)}
    carry = collections.defaultdict(dict)

    def hand(kind, who, rows, share, depth=0):
        for r in rows:
            chance = abs(float(r["ChanceOrQuestChance"]))
            if int(r["mincountOrRef"]) < 0:
                if depth < 3:
                    hand(kind, who, refs[str(-int(r["mincountOrRef"]))], share * (chance or 100) / 100, depth + 1)
            elif int(r["item"]) in wanted:
                for w in who:
                    carry[int(r["item"])][kind, w] = max(carry[int(r["item"])].get((kind, w), 0), share * (chance or 5))
    for kind, t in (("n", "creature_loot_template"), ("o", "gameobject_loot_template")):
        rows = collections.defaultdict(list)
        for r in db[t]:
            rows[r["entry"]].append(r)
        for entry, who in loots[kind].items():
            hand(kind, [w for w in who if spawns[kind, w]], rows[entry], 1.0)

    gives, takes = collections.defaultdict(list), collections.defaultdict(list)
    for t, kind, to in (("creature_questrelation", "n", gives), ("gameobject_questrelation", "o", gives),
                        ("creature_involvedrelation", "n", takes), ("gameobject_involvedrelation", "o", takes)):
        for r in db[t]:
            to[int(r["quest"])].append((kind, int(r["id"])))
    from_item = {}
    for i, r in item.items():
        if r["startquest"] != "0":
            from_item.setdefault(int(r["startquest"]), i)
    events = {int(r["quest"]) for r in db["game_event_quest"]}

    # What has to be done first: any one of these, each of them quests that all have to be done.
    group = collections.defaultdict(list)
    for i, q in Q.items():
        if q["ExclusiveGroup"] != "0":
            group[int(q["ExclusiveGroup"])].append(i)
    paths = collections.defaultdict(list)

    def first(q, p, active=False):
        g = p in Q and int(Q[p]["ExclusiveGroup"]) or 0
        path = ["-%d" % p] if active else sorted(group[g]) if g < 0 else [p]
        if p in Q and path not in paths[q]:
            paths[q].append(path)
    for i, q in Q.items():
        p, n = int(q["PrevQuestId"]), int(q["NextQuestId"])
        if p:
            first(i, abs(p), p < 0)
        if n > 0 and n in Q:
            first(n, i)
    cond = {r["condition_entry"]: r for r in db["conditions"]}

    def needs_first(c):
        """A condition as such paths, None when it's about something else."""
        r = cond.get(c)
        kids = [needs_first(r[f"value{i}"]) for i in range(1, 5) if r[f"value{i}"] != "0"] if r and r["type"] in ("-1", "-2") else None
        if not r or kids and None in kids:
            return None
        if r["type"] == "8":
            return [[int(r["value1"])]]
        if r["type"] == "-2":
            return sum(kids, [])
        if r["type"] == "-1":
            out = [[]]
            for k in kids:
                out = [a + b for a in out for b in k]
            return out
    odd = set()
    for i, q in Q.items():
        if q["RequiredCondition"] != "0":
            p = needs_first(q["RequiredCondition"])
            if p and all(x in Q for path in p for x in path):
                paths[i] = [sorted(set(a + b)) for a in paths[i] or [[]] for b in p]
            else:
                odd.add(i)

    who, bags, lines, count = {}, set(), collections.defaultdict(list), collections.Counter()

    def person(p):
        who[p] = who.get(p, 0) + 1
        return "%s%d" % (p[0] if p[0] == "o" else "", p[1])

    def side_of(people):
        """Whose side the people are on: the letter when it's one side's only."""
        out = set()
        for kind, i in people:
            e = enemy.get(npc[i]["Faction"], 0) & 6 if kind == "n" and i in npc else 0
            out.add({4: "A", 2: "H"}.get(e, ""))
        return out.pop() if len(out) == 1 else ""

    for i, q in sorted(Q.items()):
        tip = says[i]
        name, title = clean(q["Title"]), clean((tip or {}).get("name") or "")
        givers, enders = [g for g in gives[i] if g[1] in (npc if g[0] == "n" else obj)], [g for g in takes[i] if g[1] in (npc if g[0] == "n" else obj)]
        if tip == {}:
            count["the site doesn't know"] += 1
        if BAD.search(title or name) or not title and BAD.search(name) or not (givers or i in from_item) and not enders:
            count["left out: a test, or nobody gives or takes it"] += 1
            continue
        extra, changed = [], bool(title) and title.lower().rstrip("!.?") != name.lower().rstrip("!.?")

        # What it asks for, as Classic has it.
        needs = []          # (letter, id, count, name)
        for k in range(1, 5):
            t, n = int(q[f"ReqCreatureOrGOId{k}"]), int(q[f"ReqCreatureOrGOCount{k}"])
            if t:
                needs.append(("k" if t > 0 else "o", abs(t), n or 1, clean(npc[t]["Name"] if t in npc else obj[-t]["name"] if -t in obj else "?")))
        for k in range(1, 5):
            t, n = int(q[f"ReqItemId{k}"]), int(q[f"ReqItemCount{k}"])
            if t:
                needs.append(("i", t, n or 1, clean(called.get(t, "?"))))
        # And as WoW Forever's tooltip does.
        if title and "Requirements:" in tip["tooltip"]:
            asked = []
            for line in re.findall(r"<br />\s*- (.*?)(?=<br|</td|$)", tip["tooltip"].split("Requirements:", 1)[1]):
                line = clean(re.sub(r"<[^>]+>", "", line))
                m = re.match(r"(.*?) x ([\d,]+)$", line)
                asked.append((m.group(1), int(m.group(2).replace(",", "")) if len(m.group(2)) < 5 else 1) if m else (line, 1))
            classic_needs, needs = needs, []
            texts = {clean(q[f"ObjectiveText{k}"]).lower(): (("k" if int(q[f"ReqCreatureOrGOId{k}"]) > 0 else "o"), abs(int(q[f"ReqCreatureOrGOId{k}"])))
                     for k in range(1, 5) if q[f"ObjectiveText{k}"]}
            # It also lists what you're given on the way, standings, money, and items that only share their number with
            # an object the quest is about.
            along = {clean(called.get(int(q[f]), "?")).lower() for f in ["SrcItemId"] + [f"ReqSourceId{k}" for k in range(1, 5)]} \
                | {clean(called.get(o[1], "?")).lower() for o in classic_needs if o[0] != "i"}
            objects = any(o[0] == "o" for o in classic_needs)
            for label, n in asked:
                old = next((o for o in classic_needs if o[3].lower() == label.lower() or texts.get(label.lower()) == o[:2]), None)
                if old:
                    changed = changed or old[2] != n
                    needs.append((old[0], old[1], n, label))
                    classic_needs.remove(old)
                elif label.lower() not in along and not re.search(r":$|^Money:", label):
                    needs.append((None, 0, n, label))
            # Creatures and objects often count under a label of their own, and items can have a new name.
            for x, need in enumerate(needs):
                if not need[0]:
                    ids = by_name.get(need[3].lower(), ())
                    old = next((o for o in classic_needs if o[2] == need[2] and (o[0] == "i") == bool(ids)), None) \
                        or next((o for o in classic_needs if o[2] == need[2]), None)
                    if old:
                        classic_needs.remove(old)
                        needs[x] = (old[0], old[1], need[2], need[3])
                        changed = changed or old[0] == "i"
                    elif not ids and need[2] == 1 and (q["SpecialFlags"] in ("2", "3") or len(need[3].split()) > 5 or "." in need[3]):
                        needs[x] = ("e", 0, 1, "")
                    elif objects and not classic_needs:
                        needs[x] = None         # an object's number again, of an item we've never heard of
                    else:
                        needs[x] = ("i", min(ids), need[2], need[3]) if len(ids) == 1 else ("t", 0, need[2], need[3])
                        changed = True
            needs = [n for x, n in enumerate(needs) if n and n not in needs[:x]]
            if classic_needs:
                changed = True
        elif title and needs:
            pass        # it lists nothing: left as Classic has it
        elif q["SpecialFlags"] in ("2", "3"):
            needs.append(("e", 0, 1, ""))
        asks = []
        for letter, t, n, label in needs:
            text = letter + (str(t) if t else "") + (":%d" % n if n != 1 else "")
            if letter in "ko":
                key = ("n" if letter == "k" else "o", t)
                own = clean(npc[t]["Name"] if letter == "k" and t in npc else obj[t]["name"] if t in obj else "")
                person(key)
                if own.lower() != label.lower():
                    text += "=" + label
            elif letter == "i":
                bags.add(t)
            elif letter == "t":
                text += "=" + label
            asks.append(text)

        races = int(q["RequiredRaces"]) & 255
        side = "A" if races & ALLIANCE and not races & HORDE else "H" if races & HORDE and not races & ALLIANCE else side_of(givers) if givers else side_of(enders)
        if side:
            extra.append(side)
        if races and races not in (ALLIANCE, HORDE, 255):
            extra.append("m%d" % races)
        sort = int(q["ZoneOrSort"])
        cls = int(q["RequiredClasses"]) & CLASSES
        if cls and cls != CLASSES:
            extra.append("c%d" % cls)
        if q["Type"] in ("1", "41", "62", "81"):
            extra.append({"1": "g", "41": "v", "62": "j", "81": "d"}[q["Type"]])
        if int(q["SpecialFlags"]) & 1:
            extra.append("r")
        if int(q["RequiredSkill"]) and int(q["RequiredSkillValue"]):
            extra.append("s%s:%s" % (q["RequiredSkill"], q["RequiredSkillValue"]))
        if q["RequiredMinRepFaction"] != "0" and int(q["RequiredMinRepValue"]) > 0:
            extra.append("f%s:%s" % (q["RequiredMinRepFaction"], q["RequiredMinRepValue"]))
        if int(q["BreadcrumbForQuestId"]) in Q:
            extra.append("b" + q["BreadcrumbForQuestId"])
        x = int(q["ExclusiveGroup"])
        if x > 0 and len(group[x]) > 1:
            extra.append("x" + ",".join(str(o) for o in group[x] if o != i))
        if i in events or sort in (-22, -364, -366, -369, -368, -365):
            extra.append("e")
        if i in odd:
            extra.append("u")
        if not givers and i in from_item:
            extra.append("i%d" % from_item[i])
            bags.add(from_item[i])
        if paths[i]:
            extra.append("p" + ",".join("+".join(map(str, p)) for p in paths[i]))
        prizes = [q[f"RewItemId{k}"] for k in range(1, 5)] + [q[f"RewChoiceItemId{k}"] for k in range(1, 7)]
        prizes = [p for p in prizes if p != "0"]
        if prizes:
            extra.append("w" + ",".join(prizes))
        n = int(q["NextQuestInChain"])
        if n in Q and not any(i in p for p in paths[n]):
            extra.append("n%d" % n)
        if changed:
            extra.append("y")
            count["changed in WoW Forever"] += 1
        if not title:
            extra.append("z")
            count["not confirmed"] += 1

        first_at = next((s for p in givers + enders for s in places(spawns[p])[:1]), None)
        zone = zones.zone(str(sort)) if sort > 0 else None
        zone = zone or first_at and zones.at(*first_at[:3]) or 0
        level = int(q["QuestLevel"])
        lines[zone].append("~".join((str(i), title or name, str(level if level > 0 else 0), q["MinLevel"], ",".join(person(p) for p in givers[:3]),
                                     "=" if enders[:3] == givers[:3] and enders else ",".join(person(p) for p in enders[:3]), ",".join(asks), " ".join(extra))).rstrip("~"))
        count["quests"] += 1

    named = set(who)
    # Items asked for, and the few that carry them best.
    items = []
    for i in sorted(bags):
        best = sorted(carry[i].items(), key=lambda x: (-x[1], x[0]))
        best = [b for b in best if b[1] >= best[0][1] / 2][:MOBS]
        if best:
            items.append("%d~%s" % (i, ",".join(person(b[0]) for b in best)))

    # The people, with their places.
    maps = sorted({m for p in who for s in places(spawns[p]) for m in [zones.at(*s[:3])] if m}, key=str)
    assert len(maps) < 90, len(maps)
    people = {"n": [], "o": []}
    seen, only_carry = collections.Counter(), {p for c in carry.values() for p in c} - named
    for (kind, i) in sorted(who):
        rows = npc if kind == "n" else obj
        if i not in rows:
            continue
        text = ""
        for c, n, w, r, _ in places(spawns[kind, i])[:2 if (kind, i) in only_carry else SPOTS]:
            m = zones.at(c, n, w)
            if m:
                text += one(maps.index(m)) + (two(n + 20000, 5) + two(w + 20000, 5) if c in CONTINENTS else "####") + one(min(89, int(r / 4)))
        seen[bool(text)] += 1
        people[kind].append("%d~%s~%s" % (i, clean(rows[i]["Name" if kind == "n" else "name"]), text))

    out = ["-- Quests, who gives and takes them, and who carries what they ask for. Written by tools/quests.py, which says",
           f"-- where it's all from (tables of build {build}): change that, not this. Quests.lua takes it apart when it's needed.",
           '-- QUESTS[map, or "i<instance map>"] = id~name~level~needed level~givers~enders (= the same)~what it asks for~the rest, a line each.',
           "--   people: a creature's ID, or o and an object's. asks: k creature, o object, i item, t only a name, e something to do; :count =label.",
           "--   the rest: A H side, m races, c classes, g group, d dungeon, j raid, v PvP, r repeatable, s skill:value, f faction:standing,",
           "--   b leads to, x instead of, e in an event, u not always, i started by item, p done before (+ all of them, a comma for either),",
           "--   w rewards, n next, y changed since Classic, z not confirmed for WoW Forever.",
           "-- ITEMS: id~who carries it (their names are the client's). NPCS, OBJECTS: id~name~places, each a map in MAPS (one character), north and west in steps of",
           '-- 5 yards from -20000 (two each) and how far around in steps of 4 (one), base 90 from "#" without the backslash.',
           "local _, CF = ...", "local D = {}", "CF.QuestData = D", "",
           "D.MAPS = { %s }" % ", ".join(str(m) if isinstance(m, int) else '"%s"' % m for m in maps), "D.QUESTS = {"]
    for zone in sorted(lines, key=str):
        out.append('[%s] = [[\n%s\n]],' % (zone if isinstance(zone, int) else '"%s"' % zone, "\n".join(lines[zone])))
    out.append("}")
    out.append("D.ITEMS = [[\n%s\n]]" % "\n".join(items))
    # A place's text may hold brackets, so these are quoted.
    for name, kind in (("NPCS", "n"), ("OBJECTS", "o")):
        text = "\n".join(people[kind])
        assert "]=]" not in text
        out.append("D.%s = [=[\n%s\n]=]" % (name, text))
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(dict(count), len(items), "items,", len(people["n"]), "creatures,", len(people["o"]), "objects,", dict(seen))
    print(TARGET, os.path.getsize(TARGET), "bytes")


if __name__ == "__main__":
    main()
