"""Rebuild Modules/Journal/CollectionData.lua: library books, the sleeping bag's trail, and fish.

    NODES_CACHE=<folder> python3 tools/journal_extras.py [build]

(Not called collections.py: that would hide Python's own module of that name from every script in this folder.)
The folder is the one tools/map_nodes.py keeps, whose reading code this uses.

  * Quest and item names: Wowhead's WoW Forever tooltips and the client's own tables. A quest the client doesn't
    know, or a book whose quest doesn't ask for that very item, stops the script.
  * Fish by zone: CMaNGOS' public Classic database, as far as the client still has the fish.
  * Where the books, the librarians and the stops of the sleeping bag's trail are: the coordinates two of Method's
    WoW Forever guides give (method.gg, read December 2026). Facts only; the hints are ours.
"""
import collections, html, os, re, sys

from map_nodes import BUILD, classic, table
from map_places import Maps
from rares import tip

TARGET = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "Journal", "CollectionData.lua")

# Item, quest, lowest level somebody should be there (roughly), map, x, y, hint. A book in two places is there twice.
BOOKS = [
    (203755, 79092, 10, 1429, 65.4, 70.1, "Tower of Azora, third floor"),
    (209845, 78142, 15, 1436, 45.4, 70.5, "Moonbrook, first house from the east"),
    (208860, 79093, 10, 1436, 52.7, 53.8, "Sentinel Hill inn, behind the innkeeper"),
    (208860, 79093, 10, 1432, 35.6, 48.9, "Thelsamar inn, upper floor"),
    (209849, 78147, 25, 1431, 16.7, 28.5, "Raven Hill crypt, the bottom of the west stairs"),
    (209850, 78148, 18, 1432, 77.5, 14.1, "Ogre cave, left path"),
    (209848, 78146, 25, 1437, 33.6, 47.9, "Whelgar's Excavation, lower level, at the end"),
    (203754, 79091, 1, 1455, 75.7, 10.5, "Hall of Explorers, on the big table"),
    (208185, 79095, 5, 1420, 59.4, 52.3, "Brill, the alchemist's shelf"),
    (209844, 78127, 15, 1421, 63.5, 63.1, "Ambermill, the shelf in the main hall"),
    (209847, 78145, 20, 1413, 56.3, 8.8, "Top of the oil rig"),
    (208800, 79097, 10, 1413, 62.7, 36.3, "Ratchet, the workshop behind the flight master"),
    (209846, 78143, 18, 1413, 46.0, 36.5, "Last cave before Wailing Caverns, outside the dungeon"),
    (209843, 78124, 15, 1439, 59.6, 22.2, "Down the stairs of the ruins, before the water"),
    (209851, 78149, 15, 1442, 74.4, 85.7, "East of the camp, on a barrel in the tent by the totem"),
    (207972, 79094, 1, 1454, 38.6, 78.4, "Darkbriar Lodge, the large tablet"),
    (213165, 79535, 35, 1434, 41.3, 50.9, "The table outside the basilisk cave; the path starts at 37.1, 48.8"),
    (215683, 79947, 28, 1441, 34.4, 40.0, "Big hut on the Grimtotem mesa; the way up starts at 31.9, 38.5"),
    (215815, 79948, 35, 1416, 48.4, 57.5, "Ogre tower at the crossroads"),
    (215822, 79952, 35, 1445, 57.1, 20.8, "The furnace in the murloc camp"),
    (215816, 79949, 35, 1417, 73.6, 65.2, "Witherbark Village, the east hut"),
    (215817, 79950, 35, 1443, 55.1, 26.2, "Thunder Axe Fortress, the big building"),
    (215820, 79951, 40, 1418, 56.7, 39.7, "Up the hill past the two dwarves, inside the crypt"),
    (228141, 84402, 55, 1422, 69.2, 72.3, "Upper floor of the ruin around Scholomance's door"),
    (228132, 84395, 52, 1422, 38.3, 54.6, "Second floor of the house by the barn"),
    (228135, 84398, 55, 1423, 71.8, 48.2, "Light's Hope Chapel"),
    (228138, 84400, 55, 1423, 47.3, 42.3, "Burnt house by the lake"),
    (228140, 84401, 55, 1423, 26.6, 14.5, "The near side of the bridge to Stratholme"),
    (220345, 81947, 45, 1435, 70.2, 51.9, "Top level of the Sunken Temple, at the back, outside the dungeon"),
    (220350, 81954, 45, 1425, 35.8, 72.5, "Inside the half round wall by the first pyramid"),
    (228134, 84397, 50, 1448, 65.1, 3.2, "Timbermaw Hold's tunnel, left of the bridge halfway"),
    (228136, 84399, 55, 1452, 60.4, 37.4, "Everlook"),
    (220349, 81953, 50, 1428, 31.1, 30.1, "Inside Blackrock Mountain, by Franclorn's tomb"),
    (228133, 84396, 50, 1428, 31.1, 30.1, "Inside Blackrock Mountain, past Lothos Riftwaker"),
    (220352, 81955, 45, 1427, 38.1, 49.8, "A tent with a Dark Iron dwarf"),
    (220348, 81952, 48, 1447, 20.4, 62.3, "North of the flight master, before the ruins"),
    (220346, 81949, 45, 1446, 72.6, 47.5, "Lost Rigger Cove, a bookshelf in the middle building"),
    (220353, 81956, 45, 0, 0, 0, ""),       # a quest asks for it, and no guide says where it is
]
# Quests for enough books handed in: quest, books, level.
REWARDS = [(78150, 10, 0), (79536, 20, 20), (82208, 25, 30), (84394, 0, 0)]       # 0: nobody agrees
LIBRARIANS = [("A", "Garion Wendell", 1453, 49.0, 86.3), ("H", "Owen Thadd", 1458, 74.0, 32.5)]

# The sleeping bag's trail: quest, and where each is handed in.
CAMP = [79008, 79192, 79980, 79974, 79975, 79976]
SPOTS = {"W": (1436, 37.1, 50.1), "B": (1413, 46.1, 74.3), 79192: (1442, 54.6, 52.4), 79980: (1442, 39.6, 49.9), 79974: (1432, 49.5, 12.9),
         79975: (1424, 87.4, 49.6), 79976: (1424, 87.4, 49.6)}

# Attune.lua's quests: the script only makes sure WoW Forever has them all.
QUESTS = [4182, 4183, 4184, 4185, 4186, 4223, 4224, 4241, 4242, 4264, 4282, 4322, 6402, 6403, 6501, 6502,
          4903, 4941, 4974, 6566, 6567, 6568, 6569, 6570, 6582, 6583, 6584, 6585, 6601, 6602,
          4742, 4743, 7848, 7487, 7761, 3801, 3802, 7044, 7046, 9121, 9122, 9123, 96265, 96266,
          5092, 5097, 5533, 5537, 5538, 5801, 5803, 5505, 5096, 5098, 838, 964, 5514, 5802, 5804, 5511]
NOT_FISH = re.compile(r"Potion$|^Coal$")


def lines(d):
    return [html.unescape(x) for x in re.findall(r"<br /> - ([^<]*)", d.get("tooltip", ""))]


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    maps = Maps(build)
    here = {int(r["ID"]) for r in table("QuestV2", build)}
    names = {int(r["ID"]): r["Display_lang"] for r in table("ItemSparse", build)}
    db = classic(("quest_template", "item_template", "fishing_loot_template", "reference_loot_template"))
    old = {int(r["entry"]) for r in db["quest_template"]}

    out = ["-- Library books, the sleeping bag's trail, names of new quests, and fish. Written by tools/journal_extras.py,",
           "-- which says where it's all from: change that, not this.",
           "local _, CF = ...", "local D = {}", "CF.JOURNAL_EXTRAS = D", "",
           "-- Quests that are new in WoW Forever, by ID; the rest are in QuestData.lua.", "D.NAMES = {"]
    for i in QUESTS + CAMP:
        d = tip("quest", i)
        assert i in here and d.get("name"), f"quest {i} isn't in WoW Forever"
        if i not in old:
            out.append(f'    [{i}] = "{html.unescape(d["name"])}",')
    out.append("}")
    out += ["", "-- item~name~quest~level~map~x~y~hint; one line for each place", "D.BOOKS = [["]
    for item, quest, level, ui, x, y, hint in BOOKS:
        name = names[item]
        assert not ui or str(ui) in maps.rect, ui
        assert lines(tip("quest", quest)) == [name], (name, quest)
        assert not re.search("[~\n]", name + hint)
        out.append(f"{item}~{name}~{quest}~{level}~{ui}~{x:g}~{y:g}~{hint}")
    out += ["]]", "D.REWARDS = {        -- quest, books handed in, level"]
    for quest, count, level in REWARDS:
        out.append(f'    {{ {quest}, {count}, {level} }},     -- {tip("quest", quest)["name"]}')
    out += ["}", "D.LIBRARIANS = {"]
    out += ['    %s = { "%s", %d, %g, %g },' % row for row in LIBRARIANS]
    out += ["}", "", "-- Where the sleeping bag's quests are handed in, by quest; the first in the other side's zone.", "D.CAMP = {"]
    out += ["    [%s] = { %d, %g, %g }," % (k if isinstance(k, int) else f'"{k}"', *v) for k, v in SPOTS.items()]
    out.append("}")

    # Fish by zone, as Classic's fishing tables have them. Several areas share a list, and lists point at lists.
    lists = collections.defaultdict(list)
    for r in db["reference_loot_template"]:
        lists[r["entry"]].append(r)
    kinds = {r["entry"]: r for r in db["item_template"]}
    def fish(row):
        if int(row["mincountOrRef"]) < 0:
            return {i for r in lists[row["mincountOrRef"][1:]] for i in fish(r)}
        item = kinds[row["item"]]
        ok = item["class"] in ("0", "5", "7") and not NOT_FISH.search(item["name"]) and names.get(int(row["item"])) == item["name"]
        return {int(row["item"])} if ok else set()
    zones = collections.defaultdict(set)
    for r in db["fishing_loot_template"]:
        ui = maps.zone(r["entry"])
        if ui:
            zones[int(ui)] |= fish(r)
    out += ["", "-- What can be fished in a zone, by its map: item IDs, from Classic.", "D.FISH = {"]
    out += [f'    [{ui}] = "{",".join(map(str, sorted(ids)))}",     -- {maps.name[str(ui)]}' for ui, ids in sorted(zones.items()) if ids]
    out.append("}")
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(len(QUESTS) + len(CAMP), "quests checked,", len({b[0] for b in BOOKS}), "books,", len(zones), "zones with fish,", os.path.getsize(TARGET), "bytes")


if __name__ == "__main__":
    main()
