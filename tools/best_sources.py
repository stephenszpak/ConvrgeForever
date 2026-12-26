"""Rebuild Modules/Best/SourceData.lua: where gear comes from.

    NODES_CACHE=<folder> python3 tools/best_sources.py [build]

The folder is the one tools/map_nodes.py keeps, whose reading code this uses. The first run asks for thousands
of tooltips, one after another (hours); the folder keeps them. If the site refuses, the asking ends there (after
one long wait when it only says "too many"), and the file is written from what's known by then and says so.

Facts only, and what WoW Forever itself says goes first:
  * Wowhead's WoW Forever tooltips: "Dropped by" and the chance, and the reputation or rank an item wants;
  * the game's own tables on this build: dungeons and raids, their bosses in order (DungeonEncounter), and
    their levels and size (GroupFinderActivity);
  * CMaNGOS' public Classic database for everything else: what bosses, rare creatures and chests hold,
    quest rewards, and who sells what. An item only counts when the client has one of that ID and name, and
    a quest when the client knows its ID. The addon marks all of it as known from Classic.
Crafted gear isn't here: the addon asks Modules/Crafts for it. An item nobody can place is left out.

The raids are in the order of the item level of what's known to drop there, since nobody knows in what order
they open. Which wing a creature is in goes by the boss standing nearest to it.

An item is "id=source/source"; a source is a letter, "!" when WoW Forever itself says so, and what
Sources.lua reads for that letter.
"""
import collections, html, json, math, os, re, statistics, sys, time, urllib.error

from map_nodes import BUILD, CACHE, TIP, classic, get, table

TARGET = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "Best", "SourceData.lua")
SKIP = {"0", "4", "18", "19", "24", "27"}       # inventory types that aren't gear: shirts, tabards, bags, ammunition
MOST = 4                                        # sources kept for an item
# Parts of a dungeon, by the names of their bosses; the game's group finder lists them as places of their own.
WINGS = {
    189: {"Scarlet Monastery - Graveyard": "Interrogator Vishas,Bloodmage Thalnos,Azshir the Sleepless,Fallen Champion,Ironspine",
          "Scarlet Monastery - Library": "Houndmaster Loksey,Arcanist Doan",
          "Scarlet Monastery - Armory": "Herod",
          "Scarlet Monastery - Cathedral": "High Inquisitor Fairbanks,High Inquisitor Whitemane,Scarlet Commander Mograine"},
    229: {"Lower Blackrock Spire": "Highlord Omokk,Shadow Hunter Vosh'gajin,War Master Voone,Mother Smolderweb,Urok Doomhowl,Quartermaster Zigris,"
                                   "Halycon,Gizrul the Slavener,Overlord Wyrmthalak,Mor Grayhoof,Spirestone Butcher,Spirestone Battle Lord,Spirestone Lord Magus,"
                                   "Bannok Grimaxe,Ghok Bashguud,Crystal Fang,Burning Felguard",
          "Upper Blackrock Spire": "Pyroguard Emberseer,Warchief Rend Blackhand,Gyth,The Beast,General Drakkisath,Lord Valthalak,Goraluk Anvilcrack,"
                                   "Solakar Flamewreath,Jed Runewatcher"},
    329: {"Stratholme (Main Gate)": "Hearthsinger Forresten,Timmy the Cruel,Malor the Zealous,Cannon Master Willey,Archivist Galford,Balnazzar,"
                                    "Grand Crusader Dathrohan,The Unforgiven,Crimson Hammersmith,Ezra Grimm,Postmaster Malown,Skul,Jarien and Sothos,Jarien,Sothos",
          "Stratholme (Service Gate)": "Baroness Anastari,Nerub'enkan,Maleki the Pallid,Magistrate Barthilas,Ramstein the Gorger,Baron Rivendare,"
                                       "Black Guard Swordsmith,Stonespine"},
    429: {"Dire Maul (East)": "Zevrim Thornhoof,Hydrospawn,Lethtendris,Pusillin,Alzzin the Wildshaper,Isalien,Pimgib",
          "Dire Maul (West)": "Tendris Warpwood,Illyanna Ravenoak,Magister Kalendris,Immol'thar,Prince Tortheldrin,Lord Hel'nurath,Tsu'zee",
          "Dire Maul (North)": "Guard Mol'dar,Stomper Kreeg,Guard Fengus,Guard Slip'kik,Captain Kromcrush,Cho'Rush the Observer,King Gordok,Mizzle the Crafty"},
}
# Spelled differently in the two databases.
SAME = {"Rhahk'zor": "Rhahk'Zor", "Emperor Vek'nilash": "Twin Emperors", "Emperor Vek'lor": "Twin Emperors", "Lord Kri": "Silithid Royalty",
        "Vem": "Silithid Royalty", "Princess Yauj": "Silithid Royalty", "C'Thun": "C'thun", "Azuregos": "", "Lord Kazzak": "", "Emeriss": "",
        "Lethon": "", "Taerar": "", "Ysondre": ""}
# Bosses WoW Forever's tooltips name that neither database places: the Ring of Law's, summoned ones, and new ones spelled
# another way in the game's list of encounters. Hyjal Summit's and The Barrow Deeps' go by Method's pages of their fights.
ALSO = {230: "Anub'shiah,Eviscerator,Gorosh the Dervish,Grizzle,Hedrum the Creeper,Ok'thor the Breaker", 289: "Death Knight Darkreaver",
        109: "Shade of Hakkar", 3039: "Overlord Mugg,War Handler Ashka", 2981: "Kathris,Sylvestris Dusksong,Anara Chillwind,Elder Minderel,Valdrus Blackthorne,Vaelorian,Basaltus,"
        "Lady Starsong,Mave Whisperwind", 3052: "Ravus,Darlissa"}
GATE = {"8745"}         # the reward for opening Ahn'Qiraj, once for everybody
STANDING = {"Neutral": 3, "Friendly": 4, "Honored": 5, "Revered": 6, "Exalted": 7}
PVP_FACTIONS = {"The Defilers", "The League of Arathor", "Silverwing Sentinels", "Warsong Outriders", "Stormpike Guard", "Frostwolf Clan",
                "Darkspear Raiders", "Theramore Expeditionary Force"}
ALLIANCE, HORDE = 77, 178


refused = {"slow": False, "stop": None, "missing": 0}


def ask(ident):
    """An item's tooltip, {} when there's none. Doesn't push against a refusal."""
    path = os.path.join(CACHE, f"item_{ident}.json")
    if not os.path.exists(path):
        if refused["stop"]:
            refused["missing"] += 1
            return {}
        try:
            body = get(TIP % ("item", ident))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                body = b"{}"
            elif e.code == 429 and not refused["slow"]:
                refused["slow"] = True
                wait = e.headers.get("Retry-After") or ""
                time.sleep(max(300, int(wait) if wait.isdigit() else 0))
                return ask(ident)
            else:
                refused["stop"] = e.code
                refused["missing"] += 1
                print("the site answered", e.code, "for item", ident, "- no more is asked")
                return {}
        with open(path, "wb") as f:
            f.write(body)
        time.sleep(0.4)
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def clean(s):
    return re.sub(r"[;~|^@\\]", " ", s).replace("\r", "").replace("\n", " ").strip()


def side(races):
    races = int(races)
    a, h = races & ALLIANCE, races & HORDE
    return "A" if a and not h else "H" if h and not a else ""


class Names:
    """Numbered lines of text."""

    def __init__(self):
        self.list, self.at = [], {}

    def __call__(self, text):
        if text not in self.at:
            self.list.append(text)
            self.at[text] = len(self.list)
        return self.at[text]


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    db = classic(("creature", "creature_template", "creature_spawn_entry", "creature_loot_template", "reference_loot_template",
                  "gameobject_loot_template", "gameobject", "gameobject_template", "gameobject_spawn_entry", "quest_template",
                  "creature_questrelation", "creature_involvedrelation", "gameobject_questrelation", "item_template", "npc_vendor",
                  "npc_vendor_template", "instance_dungeon_encounters", "instance_encounters"))
    kinds = {r["ID"]: r for r in table("Item", build)}
    sparse = {int(r["ID"]): r for r in table("ItemSparse", build)}
    old = {int(r["entry"]): r for r in db["item_template"]}
    maps = {int(r["ID"]): r for r in table("Map", build)}
    quests_now = {r["ID"] for r in table("QuestV2", build)}

    # The gear the client has, and what its tooltip says. The published ItemSparse lacks some 5,000 pieces the game
    # does have (most of Classic's boss loot): those are only known from Item and their tooltip.
    BAD = re.compile(r"\btest\b|deprecated|^\[|\bdnt\b|\bunused\b|^(monster|old|zzold) ?-|\(old\)|^ph ", re.I)
    gear, says = {}, {}
    for ident, k in sorted((int(i), k) for i, k in kinds.items()):
        r, o = sparse.get(ident), old.get(ident)
        if k["ClassID"] not in ("2", "4") or k["InventoryType"] in SKIP:
            continue
        quality = int(r["OverallQualityID"] if r else o["Quality"] if o else 2)
        if not 2 <= quality <= 5 or BAD.search(r["Display_lang"] if r else o["name"] if o else ""):
            continue
        if r and quality < 3 and ident < 25000:
            gear[ident] = r         # Classic's greens: the client's own table is enough to know they're there
            continue
        d = ask(ident)
        if not d.get("name") or "whtt-seasonal" in d["tooltip"] or not 2 <= d["quality"] <= 5:
            continue
        text = d["tooltip"]
        level = re.search(r"<!--ilvl-->(\d+)", text)
        gear[ident] = r or {"Display_lang": html.unescape(d["name"]), "OverallQualityID": str(d["quality"]), "ItemLevel": level and level.group(1) or "0",
                            "MinFactionID": "0", "RequiredPVPRank": "0", "BuyPrice": o["BuyPrice"] if o else "0",
                            "AllowableRace_0": o["AllowableRace"] if o else "-1", "MinReputation": "0"}
        text = html.unescape(text)
        drop = re.search(r"Dropped by: ([^<]+)", text)
        chance = re.search(r"Drop Chance: ([\d.]+)%", text)
        plain = re.sub(r"<[^>]+>", "|", text)
        rep = re.search(r"Requires \|*([^|]+?) - (Neutral|Friendly|Honored|Revered|Exalted)", plain)
        rank = re.search(r"\(Rank (\d+)\)", plain)
        says[ident] = {"name": html.unescape(d["name"]), "by": drop and drop.group(1), "chance": chance and float(chance.group(1)),
                       "rep": rep and (rep.group(1), STANDING.get(rep.group(2))), "rank": rank and int(rank.group(1))}

    def same(ident):
        """Is Classic's item still this one?"""
        return ident in gear and ident in old and old[ident]["name"].lower() == gear[ident]["Display_lang"].lower() \
            and (ident in says or int(gear[ident]["OverallQualityID"]) < 3)

    # Dungeons and raids.
    finder = {}
    for r in table("GroupFinderActivity", build):
        if r["GroupFinderCategoryID"] in ("2", "114") and r["MapID"] != "0":
            finder.setdefault((int(r["MapID"]), r["GroupFinderCategoryID"] == "114"), []).append(r)
    order = collections.defaultdict(list)
    for r in table("DungeonEncounter", build):
        if r["DifficultyID"] in ("0", "1") and int(r["ID"]) != 3018:
            order[int(r["MapID"])].append((int(r["OrderIndex"]), r["Name_lang"]))
    places, place_at = [], {}       # { name, map, raid, size, min, max, bosses }

    # What only stood in the seasonal game: its maps are still in the client, the places aren't in WoW Forever's own list.
    known = {int(r["ID"]): r["Name_lang"] for r in table("LFGDungeons", build) if r["TypeID"] == "0"}
    newer = {r["Name_lang"] for r in table("LFGDungeons", build) if r["TypeID"] == "0"}
    old_maps = {int(c["map"]) for c in db["creature"]}
    for (m, raid), rows in sorted(finder.items()):
        if m in (2784, 2875, 2856) or (raid and m in (48, 90, 109)) or m in (2789, 2791, 2804, 2832):
            continue
        assert m in old_maps or m > 2900, rows
        names = {}
        for r in rows:
            names.setdefault(r["FullName_lang"], r)
        for name, r in names.items():
            wing = WINGS.get(m, {}).get(name)
            assert m not in WINGS or wing, name
            bosses = [b for _, b in sorted(order[m]) if not wing or b in wing.split(",")]
            if m == 48:
                bosses = [b.replace("Geilhast", "Gelihast") for b in bosses]
            places.append({"name": name.replace("Ahn'Qiraj Ruins", "Ruins of Ahn'Qiraj").replace("Ahn'Qiraj Temple", "Temple of Ahn'Qiraj"), "map": m, "raid": raid,
                           "size": int(r["MaxPlayers"]), "min": int(r["MinLevel"]), "max": int(r["MaxLevelSuggestion"]), "bosses": bosses})
            place_at.setdefault(m, []).append(len(places) - 1)
    by_name = collections.defaultdict(list)
    for t in db["creature_template"]:
        by_name[t["Name"]].append(int(t["Entry"]))
    boss_place = {}
    for i, p in enumerate(places):
        for b in p["bosses"]:
            boss_place.setdefault((p["map"], b), i)
        for b in WINGS.get(p["map"], {}).get(p["name"], "").split(","):
            boss_place.setdefault((p["map"], b), i)
    for m, names in ALSO.items():
        for b in names.split(","):
            boss_place.setdefault((m, b), place_at[m][0])

    # Where creatures stand.
    mobs = {int(t["Entry"]): t for t in db["creature_template"]}
    entries = collections.defaultdict(list)
    for r in db["creature_spawn_entry"]:
        entries[r["guid"]].append(int(r["entry"]))
    spawn = collections.defaultdict(list)
    for r in db["creature"]:
        for e in [int(r["id"])] if r["id"] != "0" else entries[r["guid"]]:
            spawn[e].append((int(r["map"]), float(r["position_x"]), float(r["position_y"])))
    entries = collections.defaultdict(list)
    for r in db["gameobject_spawn_entry"]:
        entries[r["guid"]].append(int(r["entry"]))
    stands = collections.defaultdict(list)
    for r in db["gameobject"]:
        for e in [int(r["id"])] if r["id"] != "0" else entries[r["guid"]]:
            stands[e].append((int(r["map"]), float(r["position_x"]), float(r["position_y"])))

    credit, fights = {}, {int(r["Id"]): (int(r["MapId"]), r["EncounterName"]) for r in db["instance_dungeon_encounters"]}
    for r in db["instance_encounters"]:
        if r["creditType"] == "0" and int(r["entry"]) in fights:
            credit[int(r["creditEntry"])] = fights[int(r["entry"])]
    boss_names = collections.defaultdict(set)
    for (m, b), _ in boss_place.items():
        boss_names[b].add(m)

    anchors = collections.defaultdict(list)     # where the bosses of a dungeon with wings stand
    for e, t in mobs.items():
        for m, x, y in spawn[e]:
            if m in WINGS and (m, t["Name"]) in boss_place:
                anchors[m].append((x, y, boss_place[m, t["Name"]]))

    def inside(m, at=None, name=None):
        """The place a creature on an instance's map belongs to."""
        if name and (m, name) in boss_place:
            return boss_place[m, name]
        if m not in place_at:
            return None
        if len(place_at[m]) == 1 or not at or not anchors[m]:
            return place_at[m][0] if len(place_at[m]) == 1 else None
        return min(anchors[m], key=lambda a: math.dist(a[:2], at))[2]

    rects = []
    kind_of = {r["ID"]: r["Type"] for r in table("UiMap", build)}
    for r in table("UiMapAssignment", build):
        if r["UiMin_0"] == "0" and r["UiMax_0"] == "1" and r["AreaID"] != "0" and r["MapID"] in ("0", "1") and kind_of.get(r["UiMapID"]) == "3":
            top, left, bottom, right = (float(r[f"Region_{i}"]) for i in (3, 4, 0, 1))
            rects.append((int(r["MapID"]), top, left, bottom, right, int(r["UiMapID"])))

    def zone(c, n, w):
        best = None
        for m, t, l, b, r, ui in rects:
            if m == c and b < n < t and r < w < l:
                # a city's map is small and lies inside a zone's: the smaller wins when it's well inside
                far = max(abs((n - (t + b) / 2) / (t - b)), abs((w - (l + r) / 2) / (l - r)))
                if not best or far < best[0]:
                    best = (far, ui, round((l - w) / (l - r) * 1000), round((t - n) / (t - b) * 1000))
        return best and "%d~%d~%d" % best[1:] or ""

    def whereabouts(spots, name=None):
        """(place, "map~x~y") of something that stands somewhere."""
        for m, x, y in spots:
            if m in place_at:
                return inside(m, (x, y), name), ""
        for m, x, y in spots:
            z = zone(m, x, y)
            if z:
                return None, z
        return None, ""

    # Loot.
    def group(rows):
        out = collections.defaultdict(list)
        for r in rows:
            out[int(r["entry"])].append(r)
        return out

    refs = group(db["reference_loot_template"])

    def yields(entry, tables, times=1.0, depth=0):
        """{ item: chance from 0 to 1 } of one loot table; items of a group share what's left of 100%."""
        out, groups = collections.Counter(), collections.defaultdict(list)
        for r in tables.get(entry, ()):
            if float(r["ChanceOrQuestChance"]) >= 0:
                groups[r["groupid"]].append(r)
        for g, rows in groups.items():
            left = max(0.0, 100 - sum(float(r["ChanceOrQuestChance"]) for r in rows))
            even = [r for r in rows if float(r["ChanceOrQuestChance"]) == 0]
            for r in rows:
                c = float(r["ChanceOrQuestChance"]) or (left / len(even) if g != "0" else 0)
                low = int(r["mincountOrRef"])
                if low < 0:
                    if depth < 4:
                        out.update(yields(-low, refs, times * c / 100 * int(r["maxcount"]), depth + 1))
                else:
                    out[int(r["item"])] += times * c / 100
        return out

    people, folk = Names(), collections.defaultdict(list)       # "name~place~map~x~y"
    found = collections.defaultdict(list)                        # item -> (kind, forever, place, name, chance, ...)

    def person(name, spots, place=None):
        p, at = whereabouts(spots, name)
        p = place if place is not None else p
        lord = p is None and any(mobs[e]["Rank"] == "3" for e in by_name.get(name, ()))
        return people("~".join((clean(name), str(p + 1) if p is not None else "W" if lord else "", at)).rstrip("~")), p

    drops = group(db["creature_loot_template"])
    world, named = collections.defaultdict(list), {}
    any_from = collections.defaultdict(set)     # every item (quest items too) -> places it drops in, or None for outside
    hits = collections.defaultdict(list)
    for e, t in mobs.items():
        if t["Name"].startswith("Colossus of "):
            continue            # only stood there while Ahn'Qiraj was opened
        got = yields(int(t["LootId"]), drops) if t["LootId"] != "0" else {}
        # what only drops with its quest, to know where the quest is
        wants = [int(r["item"]) for r in drops.get(int(t["LootId"]), ()) if float(r["ChanceOrQuestChance"]) < 0]
        if not got and not wants:
            continue
        spots = spawn[e]
        m, boss = credit.get(e, (None, None))
        name = SAME.get(t["Name"], t["Name"]) or t["Name"]
        if m is None and not spots and len(boss_names.get(name, ())) == 1:
            m = next(iter(boss_names[name]))
        if m is not None and m in place_at:
            place, at = inside(m, spots[0][1:] if spots else None, name), ""
        else:
            place, at = whereabouts(spots, name)
        if not spots and place is None and m is None:
            continue            # nobody knows where it is
        head = e in credit or t["Rank"] in ("2", "3", "4") or name in boss_names
        info = {"name": t["Name"], "place": place, "head": head, "few": len(spots) <= 2, "in": place is not None or m is not None,
                "at": at, "lord": t["Rank"] == "3" and place is None, "lo": int(t["MinLevel"]), "hi": int(t["MaxLevel"]), "e": e}
        for item in list(got) + wants:
            any_from[item].add(place if info["in"] else None)
        for item, c in got.items():
            if same(item):
                hits[item].append((min(c, 1.0), info))
    for item, rows in hits.items():
        heads = [(c, i) for c, i in rows if (i["head"] and c >= 0.01) or (i["few"] and c >= 0.05)]
        for c, i in sorted(heads, key=lambda x: -x[0]):
            who = people("~".join((clean(i["name"]), str(i["place"] + 1) if i["place"] is not None else "W" if i["lord"] else "", i["at"])).rstrip("~"))
            found[item].append(("b", False, i["place"], i["name"], c, who))
        rest = [(c, i) for c, i in rows if (c, i) not in heads]
        at = {i["place"] if i["in"] else None for _, i in rest}
        if rest and len(at) == 1 and None not in at:
            found[item].append(("t", False, next(iter(at)), "", max(c for c, _ in rest), rest[0][1]["name"] if len({i["name"] for _, i in rest}) == 1 else ""))
        elif rest and len(rest) >= 8 and int(gear[item]["OverallQualityID"]) >= 3 and not heads:
            found[item].append(("w", False, None, "", max(c for c, _ in rest), (min(i["lo"] for _, i in rest), max(i["hi"] for _, i in rest))))

    # Chests with a name of their own inside dungeons.
    chests = group(db["gameobject_loot_template"])
    for t in db["gameobject_template"]:
        if t["type"] != "3" or t["data1"] == "0":
            continue
        e = int(t["entry"])
        spots = stands[e]
        place, at = whereabouts(spots)
        m = next((m for m, _, _ in spots if m in place_at), None)
        for item in [int(r["item"]) for r in chests.get(int(t["data1"]), ())]:
            any_from[item].add(place if m else None)
        if not spots:
            continue
        for item, c in yields(int(t["data1"]), chests).items():
            if same(item) and c >= 0.01 and m:
                found[item].append(("b", False, place, t["name"], min(c, 1.0), people("~".join((clean(t["name"]), str(place + 1) if place is not None else "", at)).rstrip("~"))))

    # What WoW Forever's tooltips say comes first.
    for item, d in says.items():
        if not d["by"]:
            continue
        name, twin = d["by"], next((s for s in found[item] if s[0] == "b" and s[3] == d["by"]), None)
        chance = d["chance"] and d["chance"] / 100
        alias = SAME.get(name, name) or name
        if twin:
            found[item].remove(twin)
            found[item].insert(0, ("b", True, twin[2], name, chance or twin[4], twin[5]))
            continue
        if len(boss_names.get(alias, ())) == 1:
            m = next(iter(boss_names[alias]))
            who, place = person(name, [], inside(m, None, alias))
        else:
            e = by_name.get(name, [])
            who, place = person(name, [s for x in e for s in spawn[x]])
        found[item].insert(0, ("b", True, place, name, chance or 0, who))

    # Quests.
    givers, at_object = collections.defaultdict(list), collections.defaultdict(list)
    for r in db["creature_questrelation"]:
        givers[r["quest"]].append(int(r["id"]))
    for r in db["gameobject_questrelation"]:
        at_object[r["quest"]].append(int(r["id"]))
    starts = {}
    for i in old.values():
        if i["startquest"] != "0":
            starts[i["startquest"]] = int(i["entry"])
    objects = {int(t["entry"]): t for t in db["gameobject_template"]}
    quest_list, rewards = Names(), collections.defaultdict(list)

    def about(q, deep=0):
        """The dungeons and raids where what a quest wants is found; of those before it in a chain, only raids."""
        need, ident = set(), q["entry"]
        for item in [int(q[f"ReqItemId{i}"]) for i in range(1, 5)] + ([starts[ident]] if ident in starts else []):
            at = any_from.get(item)
            if item and at and None not in at:
                need |= at if len(at) == 1 else {max(at, key=lambda p: (places[p]["raid"], places[p]["min"]))}
        for i in range(1, 5):
            e = int(q[f"ReqCreatureOrGOId{i}"])
            t = mobs.get(e)
            if t and e > 0:
                p = inside(credit[e][0], None, t["Name"]) if e in credit and credit[e][0] in place_at else whereabouts(spawn[e], t["Name"])[0]
                if p is not None:
                    need.add(p)
        before = by_id.get(str(abs(int(q["PrevQuestId"]))))
        if before and deep < 12:
            need |= {p for p in about(before, deep + 1) if places[p]["raid"]}
        return need

    by_id = {q["entry"]: q for q in db["quest_template"]}
    skipped = 0
    for q in db["quest_template"]:
        gives = [int(q[f"RewChoiceItemId{i}"]) for i in range(1, 7)] + [int(q[f"RewItemId{i}"]) for i in range(1, 5)]
        gives = [i for i in gives if i and same(i)]
        if not gives:
            continue
        ident = q["entry"]
        if ident in GATE or ident not in quests_now or q["Title"].startswith(("<", "[", "BETA", "TEST")):
            skipped += 1
            continue
        who, place = None, None
        if givers[ident]:
            e = givers[ident][0]
            who, place = person(mobs[e]["Name"], spawn[e]) if e in mobs else (None, None)
        elif at_object[ident] and at_object[ident][0] in objects:
            e = at_object[ident][0]
            who, place = person(objects[e]["name"], stands[e])
        elif ident not in starts:
            skipped += 1        # nobody gives it
            continue
        # The dungeon or raid it's about: where what it wants is found.
        need = about(q)
        if place is not None:
            need.add(place)
        if q["Title"].startswith("Atiesh"):
            need.add(place_at[533][0])      # its pieces go through many quests, all of them Naxxramas'
        where = max(need, key=lambda p: (places[p]["raid"], places[p]["min"])) if need else None
        s = side(q["RequiredRaces"])
        level = int(q["QuestLevel"]) if int(q["QuestLevel"]) > 0 else int(q["MinLevel"])
        group_size = "g" if q["Type"] in ("1", "62", "81") else ""
        n = quest_list("~".join((clean(q["Title"]), ident, s, str(level), q["MinLevel"], str(who or ""), str(where + 1) if where is not None else "", group_size)).rstrip("~"))
        for item in set(gives):
            rewards[item].append((n, where, s, clean(q["Title"])))
    for item, rows in rewards.items():
        seen = set()
        for n, where, s, title in rows:
            if (title, s) not in seen:
                seen.add((title, s))
                found[item].append(("q", False, where, title, None, n))

    # Vendors, reputation, and PvP ranks.
    sellers = collections.defaultdict(list)
    template = collections.defaultdict(list)
    for r in db["npc_vendor_template"]:
        template[r["entry"]].append(int(r["item"]))
    for r in db["npc_vendor"]:
        sellers[int(r["item"])].append(int(r["entry"]))
    for e, t in mobs.items():
        for item in template.get(t["VendorTemplateId"], ()) if t["VendorTemplateId"] != "0" else ():
            sellers[item].append(e)
    factions = Names()

    def seller(item):
        """Up to two who sell it, one with a place first."""
        out = []
        for e in sellers.get(item, ()):
            t = mobs.get(e)
            if t and spawn[e]:
                out.append(person(t["Name"], spawn[e])[0])
        return "@" + ",".join(map(str, sorted(set(out))[:2])) if out else ""

    fnames = {r["ID"]: r["Name_lang"] for r in table("Faction", build)}
    for item, r in gear.items():
        d = says.get(item, {})
        who = seller(item) if same(item) else ""
        races = int(r["AllowableRace_0"])
        s = side(races) if races > 0 else ""
        rep = d.get("rep")
        if not rep and r["MinFactionID"] != "0" and r["MinFactionID"] in fnames:
            rep = (fnames[r["MinFactionID"]], int(r["MinReputation"]))
        rank = d.get("rank") or (int(r["RequiredPVPRank"]) - 4 if int(r["RequiredPVPRank"]) > 4 else None)
        if rank:
            found[item].insert(0, ("p", True, None, "", None, (rank, s, who)))
        elif rep and rep[1]:
            found[item].insert(0, ("r", True, None, rep[0], None, (factions(clean(rep[0]) + ("~p" if rep[0] in PVP_FACTIONS else "")), rep[1], s, who)))
        elif who and int(r["BuyPrice"]) and same(item):
            found[item].append(("v", False, None, "", None, (int(old[item]["BuyPrice"]), who)))
        elif r["Display_lang"].startswith("Premier ") and item in says and not found[item]:
            found[item].append(("p", True, None, "", None, (0, s, "")))

    # Raids by what they drop.
    levels = collections.defaultdict(list)
    for item, rows in found.items():
        for s in rows:
            if s[0] == "b" and s[2] is not None and places[s[2]]["raid"] and int(gear[item]["OverallQualityID"]) >= 3:
                levels[s[2]].append(int(gear[item]["ItemLevel"]))
    raids = sorted((i for i, p in enumerate(places) if p["raid"]), key=lambda i: (statistics.mean(levels[i]) if levels[i] else 999, places[i]["name"]))
    for n, i in enumerate(raids):
        places[i]["order"] = n + 1
        print("  raid", n + 1, places[i]["name"], len(levels[i]), levels[i] and round(statistics.mean(levels[i]), 1))

    def pct(c):
        return ("%.2g" % (c * 100)) if c and c < 0.9995 else "100" if c else ""

    def write(s):
        kind, new, place, name, chance, rest = s
        head = kind + ("!" if new else "")
        if kind == "b":
            return head + "%d:%s" % (rest, pct(chance))
        if kind == "t":
            return head + "%d:%s%s" % (place + 1, pct(chance), ":" + clean(rest).replace("/", " ") if rest else "")
        if kind == "w":
            return head + "%d-%d" % rest
        if kind == "q":
            return head + str(rest)
        if kind == "v":
            return head + "%d%s" % rest
        if kind == "r":
            return head + "%d:%d:%s%s" % rest
        return head + "%d:%s%s" % rest

    rows, counts = collections.defaultdict(list), collections.Counter()
    for item, sources in sorted(found.items()):
        sources = [s for s in sources if s]
        first = [s for s in sources if s[1]]
        rest = sorted((s for s in sources if not s[1]), key=lambda s: ("bqvtw".index(s[0]), -(s[4] or 0)))
        keep = (first + rest)[:MOST]
        if not keep:
            continue
        rows[item // 1000].append("%d=%s" % (item % 1000, "/".join(write(s) for s in keep)))
        counts[keep[0][0]] += 1
    text = {k: ";".join(v) for k, v in rows.items()}

    def lua(s):
        return '"%s"' % s.replace('"', "'")

    out = ["-- Where gear comes from. Written by tools/best_sources.py, which says where it's all from: change that, not this.",
           "-- Sources.lua takes it apart, a thousand item IDs at a time.",
           *(["-- Not all of it: the site with the tooltips refused (%s), and %d items weren't asked for." % (refused["stop"], refused["missing"])] if refused["stop"] else []),
           "local _, CF = ...", "local D = {}", "CF.BEST_SOURCES = D", "",
           "-- name~map~d(ungeon) or r(aid)~players~lowest and highest level~a raid's place in the order~bosses in order, with + between",
           "D.PLACES = {"]
    for p in places:
        out.append("    %s," % lua("~".join([p["name"], str(p["map"]), "r" if p["raid"] else "d", str(p["size"]), str(p["min"]), str(p["max"]), str(p.get("order", "")), "+".join(p["bosses"])])))
    out += ["}", "", "-- Who drops, sells or gives: name~place, or W for a world boss~map~x~y (in tenths of a percent)", "D.PEOPLE = [[%s]]" % ";".join(people.list), "",
            "-- Quests: name~ID~side~level~lowest level~giver~place~g for a group", "D.QUESTS = [[%s]]" % ";".join(quest_list.list), "",
            "-- Factions; p for one of the battlegrounds'", "D.FACTIONS = [[%s]]" % ";".join(factions.list), "",
            "-- [item ID / 1000] = rest of the ID=source/source;...", "D.ITEMS = {"]
    for k, t in sorted(text.items()):
        out.append("    [%d] = [[%s]]," % (k, t))
    out.append("}")
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print(TARGET, os.path.getsize(TARGET), "bytes,", sum(counts.values()), "items", dict(counts), len(people.list), "people", len(quest_list.list), "quests;",
          len(factions.list), "factions; quests left out", skipped)
    unknown = [d["by"] for i, d in says.items() if d["by"] and people.list[found[i][0][5] - 1].endswith(clean(d["by"]))]
    print("no place known for", sorted(set(unknown)))


if __name__ == "__main__":
    main()
