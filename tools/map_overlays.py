"""Rebuild Modules/Map/WorldData.lua: the pieces of zone maps you uncover by exploring.

    python3 tools/map_overlays.py [build] [cache folder]

From the game's own tables on wago.tools: UiMapXMapArt says which art a map has,
WorldMapOverlay where each piece goes and how big it is, WorldMapOverlayTile the
image files it's made of. Only art a map uses now is kept.
"""
import collections, csv, io, math, os, sys, urllib.request

BUILD = "1.60.1.71619"
URL = "https://wago.tools/db2/%s/csv?build=%s"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Modules", "Map", "WorldData.lua")


def table(name, build, cache):
    path = cache and os.path.join(cache, "db_%s.csv" % name)
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            text = f.read()
    else:
        with urllib.request.urlopen(URL % (name, build), timeout=60) as r:
            text = r.read().decode("utf-8")
        if path:
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)
    return list(csv.DictReader(io.StringIO(text)))


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    cache = sys.argv[2] if len(sys.argv) > 2 else None
    art = {r["UiMapArtID"]: r["UiMapID"] for r in table("UiMapXMapArt", build, cache)}
    names = {r["ID"]: r["Name_lang"] for r in table("UiMap", build, cache)}
    tiles = collections.defaultdict(list)
    for r in table("WorldMapOverlayTile", build, cache):
        tiles[r["WorldMapOverlayID"]].append((int(r["LayerIndex"]), int(r["RowIndex"]), int(r["ColIndex"]), r["FileDataID"]))
    rows = collections.defaultdict(list)
    for o in table("WorldMapOverlay", build, cache):
        w, h = int(o["TextureWidth"]), int(o["TextureHeight"])
        if o["UiMapArtID"] not in art or not w or not h or not tiles[o["ID"]] or o["PlayerConditionID"] != "0":
            continue
        mine = sorted(tiles[o["ID"]])
        if len(mine) != math.ceil(w / 256) * math.ceil(h / 256):
            sys.exit("overlay %s: %d tiles don't fit %dx%d; the tiles may have another size now" % (o["ID"], len(mine), w, h))
        rows[o["UiMapArtID"]].append(",".join(map(str, [w, h, o["OffsetX"], o["OffsetY"]] + [t[3] for t in mine])))
    lines = ["-- The pieces of zone maps you uncover by exploring. Written by tools/map_overlays.py from the",
             "-- game's tables (build %s): don't edit it here." % build,
             "-- [map art ID] = \"width,height,x,y,file,file...;...\", files row by row.",
             "", "local _, CF = ...", "CF.Map.OVERLAYS = {"]
    for a in sorted(rows, key=lambda a: int(art[a])):
        lines.append('    [%s] = "%s", -- %s' % (a, ";".join(rows[a]), names[art[a]]))
    lines.append("}")
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(len(rows), "maps,", sum(map(len, rows.values())), "pieces")


if __name__ == "__main__":
    main()
