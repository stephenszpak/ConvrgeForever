"""Write Modules/Map/FlightData.lua and Modules/Map/BoatData.lua from the game's own tables.

    python3 tools/map_travel.py [--build 1.60.1.71619] [--cache <folder>]

Flights: TaxiNodes (who can use which flight master, and where) and the length of every TaxiPath along its
TaxiPathNodes, as the curve the client flies through them.

Boats: ships and zeppelins follow TaxiPaths too, stopping at the nodes with a Delay. The tables don't say how
fast they go. 30 yards a second, reached at 1 yard a second per second, gives the round trips of the old
routes as they're published in public databases (350.8 s Ratchet - Booty Bay, 356.3 s Orgrimmar - Undercity,
303.5 s Orgrimmar - Grom'gol, ...) within 0.2 s: KNOWN below, checked on every run. The new routes are taken to
do the same, marked `new` until somebody has timed them. The first and last node of a path only shape the
curve, and the pieces of the curve on both sides of a change of continent aren't travelled. The tram is in
TransportAnimation, as a loop with its stops in it.
"""
import argparse, collections, csv, io, math, os, sys, time, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Modules", "Map")
SPEED, ACCEL = 30.0, 1.0
EARLY = (12, 18, 24, 30)     # seconds after leaving
KNOWN = {241: 350.818, 285: 303.463, 292: 329.313, 293: 316.251, 295: 295.579, 301: 335.297, 302: 356.284, 303: 317.044}

# Path: kind, then the docks in the order of its stops as { name, uiMapID }. The names are ours, the places
# checked against UiMapAssignment. 295 is the direct Menethil - Auberdine boat: the tables still have it next to
# 11167, which goes by Southshore, so it's marked as maybe gone.
ROUTES = {
    241: ("boat", [("Ratchet", 1413), ("Booty Bay", 1434)]),
    285: ("zeppelin", [("Grom'gol", 1434), ("Orgrimmar", 1411)]),
    292: ("boat", [("Menethil Harbor", 1437), ("Theramore", 1445)]),
    293: ("boat", [("Rut'theran Village", 1438), ("Auberdine", 1439)]),
    295: ("boat", [("Menethil Harbor", 1437), ("Auberdine", 1439)]),
    301: ("zeppelin", [("Grom'gol", 1434), ("Undercity", 1420)]),
    302: ("zeppelin", [("Orgrimmar", 1411), ("Undercity", 1420)]),
    303: ("boat", [("Feathermoon Stronghold", 1444), ("Feralas coast", 1444)]),
    11167: ("boat", [("Menethil Harbor", 1437), ("Southshore", 1424), ("Auberdine", 1439)]),
    11391: ("boat", [("Steamwheedle Port", 1446), ("Powderfuse Port", 2548)]),
    11398: ("skyship", [("Dalaran", 1416), ("Zephras Isle", 2521)]),
    11457: ("skyship", [("Thunder Bluff", 1412), ("Zephras Isle", 2521)]),
    11616: ("boat", [("Auberdine", 1439), ("Stormwind Harbor", 1453)]),
}
OLD = {295}
TRAM = 176080


def table(name, args):
    path = os.path.join(args.cache, f"{name}.csv") if args.cache else None
    if path and os.path.exists(path):
        text = open(path, encoding="utf-8").read()
    else:
        url = f"https://wago.tools/db2/{name}/csv?build={args.build}"
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (addon data script)"})
        with urllib.request.urlopen(req, timeout=60) as r:
            text = r.read().decode("utf-8")
        time.sleep(1)
        if path:
            open(path, "w", encoding="utf-8").write(text)
    return list(csv.DictReader(io.StringIO(text)))


def curve(p0, p1, p2, p3, n=20):
    """Length of the Catmull-Rom curve from p1 to p2."""
    total, last = 0, p1
    for i in range(1, n + 1):
        t = i / n
        q = [0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
             for a, b, c, d in zip(p0, p1, p2, p3)]
        total += math.dist(last, q)
        last = q
    return total


class Node:
    def __init__(self, r):
        self.pos = [float(r[f"Loc_{i}"]) for i in range(3)]
        self.map, self.jump, self.delay = int(r["ContinentID"]), int(r["Flags"]) & 1, int(r["Delay"])


def lengths(nodes):
    """Length of each piece between nodes; None where the path jumps."""
    def cut(i):
        return nodes[i].map != nodes[i + 1].map or nodes[i].jump
    out = []
    for i in range(len(nodes) - 1):
        if cut(i):
            out.append(None)
            continue
        before = nodes[i - 1] if i > 0 and not cut(i - 1) else nodes[i]
        after = nodes[i + 2] if i + 2 < len(nodes) and not cut(i + 1) else nodes[i + 1]
        out.append(curve(before.pos, nodes[i].pos, nodes[i + 1].pos, after.pos))
    return out


def travel(s, whole):
    """Seconds after leaving until s yards of a leg of `whole` yards are behind it."""
    ramp = min(SPEED * SPEED / 2 / ACCEL, whole / 2)
    top = math.sqrt(2 * ramp * ACCEL)
    if s <= ramp:
        return math.sqrt(2 * s / ACCEL)
    if s <= whole - ramp:
        return top / ACCEL + (s - ramp) / top
    return 2 * top / ACCEL + (whole - 2 * ramp) / top - math.sqrt(max(0, 2 * (whole - s) / ACCEL))


def timetable(nodes):
    """cycle, [(arrives, leaves, node)] and the track once it's well under way: [(continent, [(t, north, west)])].
    Time 0 is when it leaves its first stop."""
    pieces = lengths(nodes)
    nodes, pieces = nodes[1:-1], pieces[1:-1]
    for i, p in enumerate(pieces[:]):
        if p is None:
            if i + 1 < len(pieces):
                pieces[i + 1] = 0
            if not nodes[i].jump:
                pieces[i - 1] = 0
    pieces = [p or 0 for p in pieces] + [0]
    n = len(nodes)
    stops = [i for i in range(n) if nodes[i].delay]
    now, out, runs = 0.0, [], []
    for x, start in enumerate(stops):
        end = stops[(x + 1) % len(stops)]
        order = [(start + k) % n for k in range((end - start) % n or n)]
        whole, s = sum(pieces[i] for i in order), 0
        # Points at the nodes, and a few more while it speeds up and slows down: in between, a straight line will do.
        start_at = [ACCEL * t * t / 2 for t in EARLY]
        cuts = [c for c in start_at + [whole - c for c in start_at]]
        run = None
        for i in order:
            a, b, d = nodes[i], nodes[(i + 1) % n], pieces[i]
            lo, hi = max(s, start_at[0]), min(s + d, whole - start_at[0])
            if d and hi > lo:
                for at in sorted({lo, hi} | {c for c in cuts if lo < c < hi}):
                    if at == lo and run:
                        continue
                    if not run:
                        run = (a.map, [])
                        runs.append(run)
                    f = (at - s) / d
                    run[1].append((now + travel(at, whole), a.pos[0] + (b.pos[0] - a.pos[0]) * f, a.pos[1] + (b.pos[1] - a.pos[1]) * f))
            else:
                run = None
            s += d
        now += travel(whole, whole) if whole else 0
        out.append([now, now + nodes[end].delay, end])
        now += nodes[end].delay
    # The first stop comes round last. Two stops at one place with nothing between are one.
    merged = []
    for a, l, i in out:
        if merged and abs(merged[-1][1] - a) < 0.01:
            merged[-1][1] = l
        else:
            merged.append([a, l, i])
    if merged[0][0] < 0.01:     # the wait at the start belongs to the stop at the end
        extra = merged.pop(0)
        merged[-1][1] += extra[1] - extra[0]
        shift = extra[1]
        merged = [[a - shift, l - shift, i] for a, l, i in merged]
        merged[-1][1] = now
        runs = [(c, [(t - shift, y, x) for t, y, x in pts]) for c, pts in runs]
        merged[-1][1] = now
    return now, merged, runs, nodes


def flights(args, paths, nodes):
    masters, rows = {}, []
    for r in table("TaxiNodes", args):
        i, flags = int(r["ID"]), int(r["Flags"])
        if r["CharacterBitNumber"] == "0" or r["Name_lang"].startswith("zz") or "Generic" in r["Name_lang"]:
            continue
        masters[i] = r
        x, y = float(r["Pos_0"]), float(r["Pos_1"])
        rows.append(f'{i}:{flags & 3}:{r["ContinentID"]}:{x:.0f}:{y:.0f}:{r["Name_lang"]}')
    legs = collections.defaultdict(list)
    for p in paths:
        a, b, i = int(p["FromTaxiNode"]), int(p["ToTaxiNode"]), int(p["ID"])
        if a in masters and b in masters and a != b and nodes.get(i):
            legs[a].append(f"{b}={sum(x or 0 for x in lengths(nodes[i])):.0f}")
    lines = [f'    "{a}>{",".join(legs[a])};" ..' for a in sorted(legs)]
    text = f"""-- Flight masters and how long each flight is, written by tools/map_travel.py from the game's tables
-- (TaxiNodes, TaxiPath, TaxiPathNode of {args.build}). Read on first use by Flights.lua.
local _, CF = ...
CF.Map.FlightData = {{
    -- id : 1 Alliance, 2 Horde, 3 both, 0 nobody yet : continent : north : west : name
    nodes = [[
{chr(10).join(rows)}
]],
    -- from > to = yards, ...
    paths =
{chr(10).join(lines)}
    "",
}}
"""
    write("FlightData.lua", text)
    print(f"{len(rows)} flight masters, {sum(map(len, legs.values()))} flights")


def boats(args, nodes):
    maps = table("UiMapAssignment", args)
    rows = []
    for i, (kind, docks) in ROUTES.items():
        cycle, stops, runs, ns = timetable(nodes[i])
        if i in KNOWN and abs(cycle - KNOWN[i]) > 0.2:
            sys.exit(f"path {i}: a round trip of {cycle:.1f} s, known to be {KNOWN[i]}: the tables or the rules changed")
        stops = [stops[-1]] + stops[:-1]
        if len(stops) != len(docks):
            sys.exit(f"path {i}: {len(stops)} stops, {len(docks)} names")
        out = []
        for (arrive, leave, n), (name, ui) in zip(stops, docks):
            node = ns[n]
            if not any(int(m["UiMapID"]) == ui and int(m["MapID"]) == node.map and
                       float(m["Region_0"]) <= node.pos[0] <= float(m["Region_3"]) and
                       float(m["Region_1"]) <= node.pos[1] <= float(m["Region_4"]) for m in maps):
                sys.exit(f"path {i}: {name} isn't on map {ui}")
            out.append(f'{{ "{name}", {ui}, {node.map}, {node.pos[0]:.0f}, {node.pos[1]:.0f}, {arrive:.1f}, {leave % cycle:.1f} }}')
        track = "|".join(f"{c}@" + " ".join(f"{t:.1f},{y:.0f},{x:.0f}" for t, y, x in pts) for c, pts in runs)
        flag = " old = true," if i in OLD else " new = true," if i not in KNOWN else ""
        rows.append(f'    {{ id = {i}, kind = "{kind}", cycle = {cycle:.3f},{flag}\n      docks = {{ {", ".join(out)} }},\n'
                    f'      track = "{track}" }},')
        print(f"{i} {kind}: {cycle:.1f} s, " + ", ".join(f"{d[0]} {a:.0f}-{l:.0f}" for d, (a, l, _) in zip(docks, stops)))
    # The tram: both trains run the same loop from opposite ends, so each station gets one twice a loop.
    pts = sorted((int(r["TimeIndex"]), [float(r[f"Pos_{k}"]) for k in range(3)])
                 for r in table("TransportAnimation", args) if int(r["TransportID"]) == TRAM)
    still = [(a[0], b[0]) for a, b in zip(pts, pts[1:]) if math.dist(a[1], b[1]) < 0.5]
    (a1, l1), (a2, l2) = still[0], still[-1]
    if len(still) != 2 or abs(l2 / 2 - l1) > 100 or pts[-1][0] != l2:
        sys.exit("the tram's loop isn't two equal halves any more")
    print(f"tram: {l1 / 1000:.1f} s, arrives {a1 / 1000:.1f}")
    text = f"""-- Boats, zeppelins, skyships and the tram, written by tools/map_travel.py from the game's tables (TaxiPathNode
-- and TransportAnimation of {args.build}). See the script for how the times are worked out.
local _, CF = ...
-- Seconds count from when it leaves the first dock. docks = {{ name, uiMapID, continent, north, west, arrives, leaves }}.
-- track = where it is once it's well under way: continent@seconds,north,west ...|...
-- new: its speed is taken to be like the others'. old: the game's tables have it, but it may not sail any more.
CF.Map.BoatData = {{
{chr(10).join(rows)}
    -- A train at each end at the same time, every {l1 / 1000:.1f} seconds. Map 369 is the tram's own.
    {{ id = {TRAM}, kind = "tram", cycle = {l1 / 1000:.3f}, continent = 369,
      docks = {{ {{ "Deeprun Tram", 0, 369, 0, 0, {a1 / 1000:.1f}, 0 }} }}, track = "" }},
}}
"""
    write("BoatData.lua", text)


def write(name, text):
    with open(os.path.join(OUT, name), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--build", default="1.60.1.71619")
    ap.add_argument("--cache", help="folder to keep the tables in")
    args = ap.parse_args()
    if args.cache:
        os.makedirs(args.cache, exist_ok=True)
    nodes = collections.defaultdict(list)
    for r in sorted(table("TaxiPathNode", args), key=lambda r: (int(r["PathID"]), int(r["NodeIndex"]))):
        nodes[int(r["PathID"])].append(Node(r))
    flights(args, table("TaxiPath", args), nodes)
    boats(args, nodes)


if __name__ == "__main__":
    main()
