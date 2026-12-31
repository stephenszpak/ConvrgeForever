"""Rebuild Modules/Journal/PvPData.lua: what PvP gear there is, what it costs and who may have it.

    NODES_CACHE=<folder> python3 tools/pvp_gear.py [build]

The folder is the one tools/map_nodes.py keeps. Run it after best_items.py: the gear itself is
that one's (ItemData.lua), this only sorts it.

  * Honor gear is everything called "Premier ...", and the two Greater Insignias. WoW Classic's own Marshal's and
    Warlord's gear is still in the game's files, but no vendor has it: it's left out.
  * Prices are the game's own (ItemExtendedCost). Which price is for which slot, and the rank each seal wants, isn't
    in the game's files: COST, SEAL and RANK go by Blizzard's article on PvP progression and rankedboost.com's list of
    the vendors (Dec 2026).
  * A set's side isn't in the files either. The epic pieces have it in their rank ("Warlord's Magus Cowl" is Horde), and
    the blue ones share a word with them ("Magus Hood").
  * Battleground gear is what wants a standing with a battleground's faction.
"""
import collections, os, re, sys

from map_nodes import BUILD, table

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "Modules", "Journal", "PvPData.lua")
# What it's for: the row of ItemExtendedCost
COST = {"1": 11575, "3": 11576, "15": 11577, "5": 11578, "9": 11579, "10": 11580, "6": 11581, "7": 11582, "8": 11583, "2": 11595, "13": 11596,
        "one": 11593, "two": 11594, "off": 11706}
SEAL = {"9": (11586, 8), "6": (11590, 8), "8": (11592, 9), "10": (11585, 10), "3": (11589, 12), "7": (11584, 12), "1": (11587, 13), "5": (11591, 13)}
RANK = {"13": 2, "15": 3, "2": 4}
HONOR = "1792"
MARKS = {"20558": "W", "20559": "B", "20560": "V", "274895": "D"}
HORDE = ("Legionnaire", "Centurion", "Champion", "General", "Warlord", "High Warlord")
ALLIANCE = ("Knight-Captain", "Knight-Champion", "Lieutenant Commander", "Marshal", "Field Marshal", "Grand Marshal")
FACTIONS = {"Silverwing Sentinels": "WA", "Warsong Outriders": "WH", "The League of Arathor": "BA", "The Defilers": "BH", "Stormpike Guard": "VA",
            "Frostwolf Clan": "VH", "Theramore Expeditionary Force": "DA", "Darkspear Raiders": "DH"}
STANDING = {"Friendly": 4, "Honored": 5, "Revered": 6, "Exalted": 7}
# Not in those lists; both sides have the cloaks
OTHERS = {"Senior Sergeant's": "H", "Master Sergeant's": "A", "Sergeant's": ""}


def gear():
    """{ id: (slot, name, quality, how it's held, level, what it asks for) } from ItemData.lua"""
    with open(os.path.join(ROOT, "Modules", "Best", "ItemData.lua"), encoding="utf-8") as f:
        text = f.read()
    out = {}
    for slot, block in re.findall(r"\[(\d+)\] = \[==\[\n(.*?)\]==\]", text, re.S):
        for line in block.splitlines():
            c = line.split(";") + [""] * 11
            if c[0].isdigit():
                out[int(c[0])] = (slot, c[1], c[2], c[5], int(c[4] or 0), c[10])
    return out


def main(build):
    items = gear()
    costs = {int(r["ID"]): r for r in table("ItemExtendedCost", build)}

    def price(n):
        r = costs[n]
        honor = [r[f"CurrencyCount_{k}"] for k in range(5) if r[f"CurrencyID_{k}"] == HONOR]
        marks = [MARKS[r[f"ItemID_{k}"]] + r[f"ItemCount_{k}"] for k in range(5) if r[f"ItemID_{k}"] != "0"]
        assert len(honor) == 1 and len(marks) < 2, f"price {n} isn't Honor and marks any more"
        return honor[0], marks[0] if marks else ""

    premier = {i: v for i, v in items.items() if v[1].startswith("Premier ")}
    side_of, rows, names = {}, collections.defaultdict(list), {}
    for name in (v[1] for v in premier.values()):
        m = re.match(r"Premier (.+?)'s (\S+)", name)
        if m and m[1] in HORDE + ALLIANCE:
            side_of.setdefault(m[2], set()).add("H" if m[1] in HORDE else "A")
    twins = []
    for i, (slot, name, quality, held, *_) in sorted(premier.items()):
        words = name[8:]
        rank = re.match(r"(.+?)'s ", words)
        rank = rank and rank[1]
        if slot in RANK:
            kind, side, key = "o", OTHERS[rank + "'s"], slot
        elif rank:
            side = "H" if rank in HORDE else "A"
            assert rank in HORDE + ALLIANCE and quality == "4", name
            if slot in SEAL:
                kind, key = "e", slot
            else:
                kind, key = "w", "two" if held[:1] == "2" else "off" if slot == "17" and held[:1] in ("s", "h") else "one"
        else:
            side = side_of[words.split()[0]]
            assert len(side) == 1 and quality == "3", name
            kind, side, key = "b", next(iter(side)), slot
        if kind == "o" and (name, key) in names:          # the same thing under two IDs
            twins.append(f"[{names[name, key]}] = {i}")
            continue
        names[name, key] = i
        rows[kind, side, key].append(i)
    for i, (slot, name, *_) in items.items():
        if name.startswith("Greater Insignia of the "):
            rows["o", "H" if name.endswith("Horde") else "A", slot].append(i)

    for i, (*_, needs) in items.items():
        where = {FACTIONS[n]: s for n, s in re.findall(r"([^,]+?) - (\w+)", needs.replace(", ", ",")) if n in FACTIONS}
        if where:
            assert len({w[0] for w in where}) == 1 and len(set(where.values())) == 1, (i, where)
            who, standing = next(iter(where.items()))
            rows[who[0], "" if len(where) == 2 else who[1], str(STANDING[standing])].append(i)

    # The same thing for a higher level: from then on nobody wants this one
    versions = collections.defaultdict(set)
    for (kind, side, _), ids in rows.items():
        for i in ids:
            versions[kind, side, items[i][1]].add(items[i][4])

    def entry(kind, side, i):
        later = [n for n in versions[kind, side, items[i][1]] if n > items[i][4]] if kind in "WBVD" else ()
        return f"{i}>{min(later)}" if later else str(i)

    order = "bewoWBVD"
    lines = sorted(rows.items(), key=lambda r: (order.index(r[0][0]), r[0][1], r[0][2].zfill(2)))
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"""-- PvP gear for the dungeon journal. Written by tools/pvp_gear.py, which says where it's from: change that, not this.
-- Build {build}. PvPGear.lua takes it apart.
local _, CF = ...
local D = {{}}
CF.PVP_GEAR = D

-- [slot, or "one", "two" and "off" for weapons and what goes in the off hand] = Honor~marks: W Warsong Gulch,
-- B Arathi Basin, V Alterac Valley, D Darkspear Islands
D.COST = {{ {", ".join(f'["{k}"] = "{"~".join(price(n))}"' for k, n in COST.items())} }}
-- [slot] = Honor~rank of the seal that makes the blue piece an epic
D.SEAL = {{ {", ".join(f'["{k}"] = "{price(n)[0]}~{rank}"' for k, (n, rank) in SEAL.items())} }}
D.RANK = {{ {", ".join(f'["{k}"] = {v}' for k, v in RANK.items())}, one = 14, two = 14, off = 14 }}
-- The same thing under a second ID
D.TWIN = {{ {", ".join(twins)} }}

-- What it is (b blue set, e epic set, w weapons, o the rest; W, B, V, D a battleground's reputation)~side, empty for both
-- ~as in COST, or the standing it wants (4 friendly to 7 exalted)~item IDs, with >N when there's a better version at level N
D.ITEMS = {{
""")
        for (kind, side, key), ids in lines:
            f.write(f'    "{kind}~{side}~{key}~{",".join(entry(kind, side, i) for i in sorted(ids))}",\n')
        f.write("}\n")
    count = collections.Counter()
    for (kind, side, _), ids in rows.items():
        count[kind + side] += len(ids)
    print(TARGET, os.path.getsize(TARGET), "bytes", dict(count))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else BUILD)
