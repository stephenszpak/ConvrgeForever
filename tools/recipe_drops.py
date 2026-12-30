"""Rebuild Modules/Best/RecipeDrops.lua: which recipes drop in dungeons and raids, and from whom.

    RECIPES_CACHE=<folder> python3 tools/recipe_drops.py [-v]      (-v lists what drops outside, and names without a place)

The folder is the one tools/recipes.py keeps. The first run asks for the tooltip of every recipe the client has, some
3,000 (half an hour). Run it after tools/best_sources.py, whose list of places and bosses it reads. Facts only:
  * Wowhead's WoW Forever tooltips: "Dropped by" and the chance. They name one creature, the likeliest;
  * CMaNGOS' Classic database, through tools/recipes.py's own file: what else drops a recipe there (marked as Classic's),
    and which instance a creature stands in;
  * what players saw (tools/recipe_reports.py). Most dungeon bosses draw from one pool of blue patterns, all of the same item
    level: a pool is every blue recipe of a level that players saw bosses drop, and a boss has the pool most of what it was
    seen to drop is from. A single boss was rarely seen to drop all 17 or 20 of them, at about 1% each (87 of 9,672 on
    Wowhead for Chief Ukorz Sandscalp, 29 Dec 2026), but no blue recipe of another kind ever was;
  * REPORTED below, by hand: what guides say players saw drop, where the tooltips don't name anybody yet.
Bosses always count; others only when they stand in one place and drop it often enough to go there for (LEAST percent).
"""
import collections, html, math, os, re, sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import recipes as R
import recipe_reports
from best_sources import ALSO, WINGS

BEST = os.path.join(R.ROOT, "Modules", "Best")
OUT = os.path.join(BEST, "RecipeDrops.lua")
LEAST = 2.0
# item: (who, percent), from wowforeverguides.com's page of camp blueprints (29 Dec 2026)
REPORTED = {
    273103: [("Shade of the Archmage", 6.7), ("Charlga Razorflank", 6.6)], 273109: [("The Beast", 4.3), ("Houndmaster Loksey", 3.8)],
}
SAME = {"Grand Crusader Dathrohan": "Balnazzar"}        # one fight
SKILLS = {name: line for line, name in {**R.LINES, **R.GATHER}.items()}
# Chests and the like, by the names the Classic database has for them
OBJECTS = {"Knot Thimblejack's Cache": "Dire Maul (North)", "Gordok Tribute": "Dire Maul (North)"}
# Creatures new in WoW Forever, or in new places: by wowforeverguides.com's page of Blackmaw Hold
NEW = {"Blackmaw Druid": "Blackmaw Hold", "Legashi Summoner": "Blackmaw Hold"}
ENOUGH = 15         # recipes a pool has at least


def places():
    """{ name: (map, [bosses]) } as the addon has them."""
    with open(os.path.join(BEST, "SourceData.lua"), encoding="utf-8") as f:
        block = f.read().split("D.PLACES = {")[1].split("\n}")[0]
    out = {}
    for line in re.findall(r'^    "(.*)",$', block, re.M):
        p = line.split("~")
        out[p[0]] = (int(p[1]), p[7].split("+") if len(p) > 7 and p[7] else [])
    return out


def main():
    os.makedirs(R.CACHE, exist_ok=True)
    where = places()
    on_map = collections.defaultdict(list)
    for name, (m, _) in where.items():
        on_map[m].append(name)
    head = {}                                   # boss -> place
    for name, (m, bosses) in where.items():
        for b in bosses + [b for b in WINGS.get(m, {}).get(name, "").split(",") if b]:
            head.setdefault(b, name)
    for m, names in ALSO.items():
        for b in names.split(","):
            head.setdefault(b, on_map[m][0])

    db = R.classic(("creature", "creature_template", "creature_spawn_entry"))
    names = {t["Entry"]: t["Name"].replace('\\"', '"') for t in db["creature_template"]}
    entries = collections.defaultdict(list)
    for r in db["creature_spawn_entry"]:
        entries[r["guid"]].append(r["entry"])
    spots = collections.defaultdict(list)
    for r in db["creature"]:
        for e in [r["id"]] if r["id"] != "0" else entries[r["guid"]]:
            if e in names:
                spots[names[e]].append((int(r["map"]), float(r["position_x"]), float(r["position_y"])))
    anchors = collections.defaultdict(list)     # where the bosses of a dungeon with wings stand
    for b, place in head.items():
        for m, x, y in spots.get(b, ()):
            if m in WINGS and m == where[place][0]:
                anchors[m].append((x, y, place))

    def place_of(name):
        """(place, is it a boss); None for somebody who stands outside, in several places or nowhere known."""
        if name in head:
            return head[name], True
        if name in OBJECTS:
            return OBJECTS[name], True
        if name in NEW:
            return NEW[name], False
        found = collections.Counter()
        for m, x, y in spots.get(name, ()):
            if m not in on_map:
                return None, False
            found[on_map[m][0] if len(on_map[m]) == 1 else min(anchors[m], key=lambda a: math.dist(a[:2], (x, y)))[2]] += 1
        # wings are told apart by the nearest boss, which is a little off at their borders
        most = found.most_common(1)
        return (most[0][0], False) if most and most[0][1] >= 0.75 * sum(found.values()) else (None, False)

    ids = sorted((r["ID"] for r in R.table("Item") if r["ClassID"] == "9"), key=int)
    tips = R.ask("item", ids)
    with open(R.OUT, encoding="utf-8") as f:
        text = f.read()
    classic = collections.defaultdict(list)     # what recipes.py found: { item: [who] }
    for item, who in re.findall(r"[~/]d(\d+)=([^/;\]]+)", text):
        classic[item].append(who)

    # The pools
    sparse = {r["ID"]: r for r in R.table("ItemSparse")}
    level = {i: int(sparse[i]["ItemLevel"]) for i in ids if i in sparse and tips[i].get("quality") == 3}
    drawn, members = {}, collections.defaultdict(set)
    for (who, zone), got in recipe_reports.seen().items():
        # who is summoned stands nowhere in the Classic database: then by the zone the report names
        place = who not in ("Alliance", "Horde") and (place_of(who)[0] or zone in where and zone) or None
        for i in got if place else ():
            if i in level:
                drawn.setdefault((place, who), collections.Counter())[level[i]] += 1
                members[level[i]].add(i)
    members = {l: m for l, m in members.items() if len(m) >= ENOUGH}
    pooled = {i for m in members.values() for i in m}
    draws = collections.defaultdict(list)
    for (place, who), n in drawn.items():
        n = [(c, l) for l, c in n.items() if l in members]
        if n:
            draws[max(n)[1]].append((list(where).index(place), place, who))

    def about(item):
        d = tips[item]
        need = re.search(r"Requires (%s) \((\d+)\)" % "|".join(SKILLS), R.plain(d))
        return SKILLS[need.group(1)], need.group(2), str(d["quality"])

    rows, outside = collections.defaultdict(list), []
    for item in ids:
        d = tips[item]
        if not d.get("name"):           # not in WoW Forever
            continue
        tip = html.unescape(d["tooltip"])
        need = re.search(r"Requires (%s) \((\d+)\)" % "|".join(SKILLS), R.plain(d))
        if not need or item in pooled:  # a book of spells
            continue
        by, chance = re.search(r"Dropped by: ([^<]+)", tip), re.search(r"Drop Chance: ([\d.]+)%", tip)
        found = []
        if by:
            found.append((by.group(1).strip(), float(chance.group(1)) if chance else None, ""))
        for who, pct in REPORTED.get(int(item), ()):
            found.append((who, pct, "r"))
        for who in classic[item]:
            if not any(SAME.get(who, who) == SAME.get(f[0], f[0]) for f in found) and place_of(who)[1]:
                found.append((who, None, "c"))
        for who, pct, mark in found:
            place, boss = place_of(who)
            if not place or not boss and (pct or 0) < LEAST:
                outside.append((d["name"], who, pct, place))
                continue
            name = html.unescape(d["name"])
            assert not re.search(r"[~;\]]", name + who), name
            rows[place].append((int(item), "~".join((item, who, "%.2g" % pct if pct else "", SKILLS[need.group(1)], need.group(2), str(d["quality"]), mark, name))))

    lines = ["-- Recipes that drop in dungeons and raids. Written by tools/recipe_drops.py, which says where it's all from: change that,",
             f"-- not this (build {R.BUILD}). Sources.lua takes it apart.",
             "-- [place] = recipe's item~who drops it~percent~profession (skill line)~skill~quality~c: only WoW Classic's data says so,",
             "-- r: reported by players~name; ...", "local _, CF = ...", "CF.RECIPE_DROPS = {"]
    for place in where:
        if rows[place]:
            lines.append("    [%s] = [[%s]]," % ('"' + place + '"', ";".join(t for _, t in sorted(rows[place]))))
    lines += ["}", "-- Pools most dungeon bosses draw from, about 1% for each recipe: { items = recipe's item~profession~skill~quality~name;...,",
              "-- bosses = place=who drops them,...;... }", "CF.RECIPE_POOLS = {"]
    for l in sorted(members):
        names = [(int(i), "~".join((i, *about(i), html.unescape(tips[i]["name"])))) for i in members[l]]
        by = {}
        for _, place, who in sorted(draws[l], key=lambda d: (d[0], where[d[1]][1].index(d[2]) if d[2] in where[d[1]][1] else 99, d[2])):
            by.setdefault(place, []).append(who)
        lines.append("    { items = [[%s]],\n        bosses = [[%s]] }," % (";".join(t for _, t in sorted(names)), ";".join(p + "=" + ",".join(w) for p, w in by.items())))
        print("pool of level", l, len(names), "recipes,", sum(map(len, by.values())), "bosses")
    lines.append("}")
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print(sum(map(len, rows.values())), "drops in", sum(1 for r in rows.values() if r), "places,", os.path.getsize(OUT), "bytes")
    if "-v" in sys.argv:
        for o in outside:
            print("left out:", *o)


if __name__ == "__main__":
    main()
