"""Rebuild Modules/Journal/DungeonData.lua: what Best's list of dungeons and raids doesn't say about them.

    NODES_CACHE=<folder> python3 tools/dungeons.py [build]

The folder is the one tools/map_nodes.py keeps, whose reading code this uses. Names, sizes, levels and the order
of the bosses stay in Modules/Best/SourceData.lua (tools/best_sources.py: run that one first); loot too. Facts only:
  * the game's own tables on this build: encounter IDs (DungeonEncounter), the level it takes to go in and how
    often a raid starts anew (MapDifficulty);
  * CMaNGOS' public Classic database: the bosses' NPC IDs, which reputations killing there earns, and who sells
    for them (placed by Modules/Map/PlacesData.lua where it has them). The addon marks reputations and keys as known from Classic;
  * NEEDS by hand: keys and attunements. The Classic ones are the areatrigger_teleport and door locks of that
    database, their names checked against WoW Forever's tooltips; the Dalaran key is the game's item 277507 and
    what Method's page of the dungeon says about it.
  * pictures: the loading screen of each instance map (Map, LoadingScreens), and what each boss looks like: the Classic
    database's model, if this build still has it (CreatureDisplayInfo). Only IDs: the pictures are the client's;
  * ZONES by hand: the zone a new dungeon lies in, as public guides (Method's) say. Nobody publishes where exactly,
    so the addon learns that when somebody walks in.
"""
import collections, os, re, sys

from map_nodes import BUILD, classic, table, tip

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "Modules", "Journal", "DungeonData.lua")
PINS = os.path.join(ROOT, "Modules", "Map", "PlacesData.lua")
PLACES = os.path.join(ROOT, "Modules", "Best", "SourceData.lua")

# Bosses the game's list of encounters spells another way than Best's list, or several creatures for one fight.
SAME = {"Emperor Vek'nilash": "Twin Emperors", "Emperor Vek'lor": "Twin Emperors", "Lord Kri": "Silithid Royalty", "Vem": "Silithid Royalty",
        "Princess Yauj": "Silithid Royalty", "C'Thun": "C'thun", "Rhahk'zor": "Rhahk'Zor", "Geilhast": "Gelihast"}
# what kind, its ID, and how it matters: "enter" to get in at all, "door" one of the group opens the way in,
# "window" a shorter way in, "back" a second way in, "inside" doors on the way, "new" as enter, from WoW Forever
NEEDS = {
    "Onyxia's Lair": [("item", 16309, "enter")],
    "Molten Core": [("quest", 7848, "window")],
    "Blackwing Lair": [("quest", 7761, "enter")],
    "Naxxramas": [("quest", 9121, "enter")],
    "Upper Blackrock Spire": [("item", 12344, "door")],
    "Scholomance": [("item", 13704, "door")],
    "Stratholme (Service Gate)": [("item", 12382, "door")],
    "Stratholme (Main Gate)": [("item", 7146, "inside")],
    "Scarlet Monastery - Armory": [("item", 7146, "door")],
    "Scarlet Monastery - Cathedral": [("item", 7146, "door")],
    "Dire Maul (West)": [("item", 18249, "door")],
    "Dire Maul (North)": [("item", 18249, "door")],
    "Blackrock Depths": [("item", 11000, "inside")],
    "Gnomeregan": [("item", 6893, "back")],
    "City of Dalaran": [("item", 277507, "new")],
}
NAMES = {16309: "Drakefire Amulet", 7848: "Attunement to the Core", 7761: "Blackhand's Command", 9121: "The Dread Citadel - Naxxramas",
         12344: "Seal of Ascension", 13704: "Skeleton Key", 12382: "Key to the City", 7146: "The Scarlet Key", 18249: "Crescent Key",
         11000: "Shadowforge Key", 6893: "Workshop Key", 277507: "Dalaran Sewer Key"}
ZONES = {"City of Dalaran": "Alterac Mountains", "The Drowned City": "Stranglethorn Vale", "Blackmaw Hold": "Azshara", "Alcaz Prison": "Dustwallow Marsh",
         "Excavation Site: Wetlands": "Wetlands", "Ruins of Lordaeron": "Tirisfal Glades", "The Shaper's Terrace": "Un'Goro Crater",
         "Krol'dok Stronghold": "Riverglades", "Hall of Thanes": "Ironforge", "Hyjal Summit": "Mount Hyjal", "The Barrow Deeps": "Mount Hyjal",
         "Naxxramas": "Eastern Plaguelands"}
# Who to go to for the ones that have nobody selling for their reputation.
KEEPERS = {"Hydraxian Waterlords": "Duke Hydraxis", "Brood of Nozdormu": "Anachronos"}
DAYS = {"2": 7, "3": 3, "5": 5}         # MapDifficulty's ResetInterval of the raids


def places():
    """Best's list: name, map, is it a raid, bosses."""
    with open(PLACES, encoding="utf-8") as f:
        text = f.read()
    block = text[text.index("D.PLACES = {"):]
    for line in re.findall(r'^    "([^"]+)",$', block[:block.index("\n}")], re.M):
        p = line.split("~")
        yield p[0], p[1], p[2] == "r", p[7].split("+")


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    db = classic(("creature", "creature_template", "creature_onkill_reputation", "instance_dungeon_encounters", "instance_encounters",
                  "item_template", "npc_vendor", "npc_vendor_template"))
    for need in {n[:2] for rows in NEEDS.values() for n in rows}:
        if need[1] == 277507:
            assert any(r["ID"] == "277507" and r["Display_lang"] == NAMES[277507] for r in table("ItemSparse", build))
        else:
            assert tip(*need).get("name") == NAMES[need[1]], (need, tip(*need).get("name"))
    mobs = {t["Entry"]: t for t in db["creature_template"]}
    at = collections.defaultdict(list)
    for c in db["creature"]:
        at[c["id"]].append(c)

    # Encounters, and who has to die for them.
    fights = {r["Id"]: (r["MapId"], r["EncounterName"]) for r in db["instance_dungeon_encounters"]}
    npc = {}
    for r in db["instance_encounters"]:
        m, name = fights.get(r["entry"], (None, None))
        if m and r["creditType"] == "0":
            npc.setdefault((m, SAME.get(name, name).lower()), r["creditEntry"])
    for e, t in mobs.items():
        for m in {c["map"] for c in at[e]} - {"0", "1"}:
            npc.setdefault((m, SAME.get(t["Name"], t["Name"]).lower()), e)
    by_name = collections.defaultdict(list)
    for e, t in mobs.items():
        by_name[t["Name"].lower()].append(e)
    enc = {}
    for r in table("DungeonEncounter", build):
        if r["DifficultyID"] in ("0", "1"):
            enc[r["MapID"], SAME.get(r["Name_lang"], r["Name_lang"]).lower()] = r["ID"]

    # Going in, and starting anew.
    level, days = {}, {}
    order = {"1": 0, "9": 0, "148": 0, "242": 0, "243": 0}      # the difficulties WoW Forever's own list of raids uses
    for r in table("MapDifficulty", build):
        if r["DifficultyID"] not in order:
            continue
        low = re.search(r"at least level (\d+)", r["Message_lang"])
        if low:
            level[r["MapID"]] = low.group(1)
        if r["ResetInterval"] in DAYS:
            days[r["MapID"]] = DAYS[r["ResetInterval"]]

    zones = {r["Name_lang"]: r["ID"] for r in table("UiMap", build) if r["Type"] == "3" and r["ID"] != "2665"}
    rects = []
    for r in table("UiMapAssignment", build):
        if r["UiMin_0"] == "0" and r["UiMax_0"] == "1" and r["AreaID"] != "0" and r["MapID"] in ("0", "1") and r["UiMapID"] in zones.values():
            top, left, bottom, right = (float(r[f"Region_{i}"]) for i in (3, 4, 0, 1))
            rects.append((r["MapID"], top, left, bottom, right, r["UiMapID"]))

    # Map & travel's list of who stands where has most of them, on the right map where two overlap.
    known = {}
    with open(PINS, encoding="utf-8") as f:
        for m, body in re.findall(r"^    \[(\d+)\] = \[\[(.+?)\]\]", f.read(), re.M):
            for line in body.split(";"):
                p = line.split("~")
                if len(p) > 5 and p[5]:
                    known[p[5]] = "~".join([m, p[2], p[3]])

    def spot(c):
        """"map~x~y" of a creature outdoors, else on the map it's most in the middle of."""
        if mobs[c["id"]]["Name"] in known:
            return known[mobs[c["id"]]["Name"]]
        best, n, w = None, float(c["position_x"]), float(c["position_y"])
        for m, t, l, b, r, ui in rects:
            if m == c["map"] and b < n < t and r < w < l:
                far = max(abs((n - (t + b) / 2) / (t - b)), abs((w - (l + r) / 2) / (l - r)))
                if not best or far < best[0]:
                    best = (far, "%s~%d~%d" % (ui, round((l - w) / (l - r) * 1000), round((t - n) / (t - b) * 1000)))
        return best and best[1] or ""

    # Reputation for killing there: the highest standing it still counts at.
    names = {r["ID"]: r["Name_lang"] for r in table("Faction", build)}
    earns = collections.defaultdict(dict)       # map -> faction -> [standing, { names of who gives it }]
    for r in db["creature_onkill_reputation"]:
        for i in "12":
            f = names.get(r["RewOnKillRepFaction" + i])
            if f and int(r["RewOnKillRepValue" + i]) > 0:
                for m in {c["map"] for c in at[r["creature_id"]]}:
                    e = earns[m].setdefault(f, [0, set()])
                    e[0] = max(e[0], int(r["MaxStanding" + i]))
                    e[1].add(mobs[r["creature_id"]]["Name"])
    sells = collections.defaultdict(collections.Counter)
    wants = {i["entry"]: names.get(i["RequiredReputationFaction"]) for i in db["item_template"] if i["RequiredReputationFaction"] != "0"}
    template = collections.defaultdict(list)
    for r in db["npc_vendor_template"]:
        template[r["entry"]].append(r["item"])
    for r in db["npc_vendor"]:
        if r["item"] in wants:
            sells[wants[r["item"]]][r["entry"]] += 1
    for e, t in mobs.items():
        for item in template.get(t["VendorTemplateId"], ()) if t["VendorTemplateId"] != "0" else ():
            if item in wants:
                sells[wants[item]][e] += 1

    factions, rows, bosses = [], [], collections.OrderedDict()

    def faction(name):
        """Its number in the list, with up to two who sell for it."""
        for i, line in enumerate(factions):
            if line.split("~")[0] == name:
                return i + 1
        who = [e for e, _ in sells[name].most_common(6) if at[e] and at[e][0]["map"] in "01"][:3 if name == "Argent Dawn" else 1]
        if name in KEEPERS:
            who = by_name[KEEPERS[name].lower()][:1]
        factions.append("~".join([name] + ["%s~%s" % (mobs[e]["Name"], spot(at[e][0])) for e in who if at[e]]))
        return len(factions)

    missing = []
    for name, m, raid, list_ in places():
        reps = []
        for f, (standing, who) in sorted(earns.get(m, {}).items()):
            # A single boss gives it: only the wing that boss is in
            if len(who) == 1 and sum(p[1] == m for p in places()) > 1 and not who & set(list_):
                continue
            reps.append("%d:%d" % (faction(f), standing))
        needs = ",".join("%s%d:%s" % (k[0], i, how) for k, i, how in NEEDS.get(name, ()))
        rows.append("~".join([name, level.get(m, ""), str(days.get(m, "")), zones[ZONES[name]] if name in ZONES else "", ",".join(reps), needs]).rstrip("~"))
        out = bosses.setdefault(m, [])
        for b in list_:
            e, n = enc.get((m, b.lower()), ""), npc.get((m, b.lower()), "")
            if not n and int(m) < 2900 and len(by_name[b.lower()]) == 1:
                n = by_name[b.lower()][0]
            if not e:
                missing.append(b)
            out.append("%s:%s:%s" % (b, e, n))

    # Pictures
    screens = {r["ID"]: r["MainImageFileDataID"] if r["MainImageFileDataID"] != "0" else r["NarrowScreenFileDataID"] for r in table("LoadingScreens", build)}
    art = {r["ID"]: screens.get(r["LoadingScreenID"], "0") for r in table("Map", build)}
    models = {r["ID"] for r in table("CreatureDisplayInfo", build)}
    looks = {}
    for m, line in bosses.items():
        for b in line:
            n = b.split(":")[2]
            shown = n and mobs.get(n, {}).get("ModelId1", "0")
            if shown and shown != "0" and shown in models:
                looks[int(n)] = shown

    out = ["-- Dungeons and raids: encounter and NPC IDs, reputations, keys and resets. Written by tools/dungeons.py, which says",
           "-- where it's all from: change that, not this. Names, levels, bosses and loot are Best's (SourceData.lua).",
           "local _, CF = ...", "local D = {}", "CF.DUNGEONS = D", "",
           "-- name~lowest level to go in~days a raid lasts~zone when no map knows the entrance~faction:standing it counts up to,...",
           "-- ~what it takes: i(tem) or q(uest), ID:how,...", "D.PLACES = {"]
    out += ['    "%s",' % r for r in rows]
    out += ["}", "", "-- [instance map] = boss:encounter ID:NPC ID;... (as far as they're known)", "D.BOSSES = {"]
    out += ['    [%s] = [[%s]],' % (m, ";".join(b)) for m, b in bosses.items()]
    out += ["}", "", "-- [instance map] = file ID of the loading screen", "D.ART = { %s }" % ", ".join("[%s] = %s" % (m, art[m]) for m in bosses if art.get(m, "0") != "0"),
            "", "-- NPC ID:what it looks like (creature display ID)", "D.LOOKS = [[%s]]" % ";".join("%d:%s" % x for x in sorted(looks.items()))]
    out += ["", "-- Reputations: name~who has things for it~map~x~y (tenths of a percent)~the next one...", "D.FACTIONS = {"]
    out += ['    "%s",' % f for f in factions]
    out += ["}", "", "-- What keys and quests are called, until the client says it", "D.NAMES = { %s }" % ", ".join('[%d] = "%s"' % x for x in sorted(NAMES.items()))]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(TARGET, os.path.getsize(TARGET), "bytes,", len(rows), "places;", len(looks), "bosses with a face; no encounter for", missing)


if __name__ == "__main__":
    main()
