"""Rebuild HunterData.lua's BEASTS table from Wowhead's WoW Forever database.

Reads every NPC tooltip from ID 1 to 25000 (nether.wowhead.com, dataEnv=16)
and keeps the beasts whose tooltip names a pet family. Prints the Lua lines;
paste them between `H.BEASTS = {` and the closing `}`.

    python3 tools/hunter_beasts.py > beasts.lua

Each line: [npcID] = { name, family, minLevel, maxLevel, rank, zoneID, x, y }.
rank is "", "r" (rare), "e" (elite) or "re"; x, y is the spawn point closest to
the middle of all of them (left out when the beast only spawns in a dungeon).
"""
import concurrent.futures, json, re, sys, time, urllib.error, urllib.request

FIRST, LAST = 1, 25000
FAMILIES = {"Bat", "Bear", "Boar", "Carrion Bird", "Cat", "Crab", "Crocolisk", "Gorilla", "Hyena", "Owl",
            "Bird of Prey", "Raptor", "Scorpid", "Spider", "Tallstrider", "Turtle", "Wind Serpent", "Wolf", "Fox"}
RANK = {"Normal": "", "Rare": "r", "Elite": "e", "Rare Elite": "re"}


def fetch(npc):
    url = f"https://nether.wowhead.com/tooltip/npc/{npc}?dataEnv=16&locale=0"
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=20) as r:
                return npc, json.loads(r.read())
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return npc, None
        except Exception:
            pass
        time.sleep(1 + attempt)
    print(f"-- failed: {npc}", file=sys.stderr)
    return npc, None


def parse(npc, d):
    cells = [re.sub(r"<[^>]+>", "", c).strip() for c in re.findall(r"<td>(.*?)</td>", d.get("tooltip", ""), re.S)]
    for i, c in enumerate(cells):
        m = re.match(r"Level (\?\?|\d+)(?: - (\d+))? (.*?) \((.*?)\)", c)
        if not m:
            continue
        family = cells[i + 1] if i + 1 < len(cells) else None
        if not m.group(3).startswith("Beast") or family not in FAMILIES:
            return None
        lo = m.group(1) if m.group(1) != "??" else "0"
        hi = m.group(2) or lo
        mp = d.get("map") or {}
        pts = [p for lst in (mp.get("coords") or {}).values() for p in lst if p != [0, 0]]
        line = '    [%d] = { "%s", "%s", %s, %s, "%s", %s' % (
            npc, d["name"].replace("\\", "\\\\").replace('"', '\\"'), family, lo, hi,
            RANK.get(m.group(4), ""), mp.get("zone") or "nil")
        if pts:
            cx = sum(p[0] for p in pts) / len(pts)
            cy = sum(p[1] for p in pts) / len(pts)
            x, y = min(pts, key=lambda p: (p[0] - cx) ** 2 + (p[1] - cy) ** 2)
            line += ", %s, %s" % (x, y)
        return line + " },"
    return None


def main():
    with concurrent.futures.ThreadPoolExecutor(6) as ex:
        for npc, d in ex.map(fetch, range(FIRST, LAST + 1)):
            line = d and parse(npc, d)
            if line:
                print(line)


if __name__ == "__main__":
    main()
