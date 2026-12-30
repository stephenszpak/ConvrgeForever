"""Rebuild Modules/Journal/DungeonQuests.lua: which quests send you into which dungeon.

    NODES_CACHE=<folder> python3 tools/dungeon_quests.py [build] [-v]      (-v lists what was found, and what wasn't)

The folder is the one tools/quests.py keeps. Run it after that script and tools/best_sources.py, whose files it reads.
The first run asks for the tooltip of every quest the client has that Classic hadn't, some 3,200 short answers.
Names and numbers only, never a quest's text:
  * quests of the list (QuestData.lua): a quest is for a dungeon when what it asks for, or who gives or takes it, is
    only found in there. Where everybody stands, and who carries what, is CMaNGOS' public Classic database's. Quests the
    game calls dungeon quests also count when WoW Forever's tooltip names the dungeon;
  * quests new in WoW Forever (from FIRST_NEW on; what's between Classic and there is of other seasons): Wowhead's
    WoW Forever tooltips, when they name a dungeon or a boss of one. They say no giver, and seldom a level.
"""
import collections, html, math, os, re, sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import concurrent.futures

import quests
from best_sources import WINGS
from map_nodes import BUILD, classic, table
from recipe_drops import places

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(HERE, "Modules", "Journal", "DungeonQuests.lua")
FIRST_NEW = 92000
# Other names the tooltips have for a place: { words: map }
CALLED = {"Stockade": 34, "Temple of Atal'Hakkar": 109, "Sunken Temple": 109, "Blackrock Spire": 229, "Scarlet Monastery": 189, "Stratholme": 329,
          "Dire Maul": 429, "Barrow Deeps": 3052, "Shaper's Terrace": 3001, "Excavation Sites": 2998, "Hyjal Summit": 2981}
# Named, but the quest doesn't send you in there (looked at by hand)
NOT = {94946, 95798, 96609, 96812, 97270, 99233, 99234}
# By hand, on top of what was found (for a new one: instead of it): the game calls them dungeon quests but what they're about stands at the door or is
# only said in words, or the tooltip has a name of its own for the place.
ALSO = {"Uldaman": [17, 704, 709, 2198, 2199, 2202, 2338, 2340, 2341, 2361, 2418], "Zul'Farrak": [2936], "Blackfathom Deeps": [6922],
        "Gnomeregan": [2842, 2843, 2922, 2923, 2926, 2927, 2928, 2930, 2931], "Blackrock Depths": [3801, 3906, 4002, 4121, 4122, 4262],
        "Lower Blackrock Spire": [4743], "Upper Blackrock Spire": [4734, 4735, 5047], "Dire Maul (West)": [7631, 98830],
        "Razorfen Kraul": [1701, 1838], "Stratholme (Main Gate)": [96087], "Stratholme (Service Gate)": [96087], "Scholomance": [96087], "City of Dalaran": [92434, 93680, 96603, 97287]}
# Who these name isn't who they're for
NOBODY = {95454, 97185}
SIDES = {"A": "Stormwind|Ironforge|Darnassus|Teldrassil|Elwynn|Dun Morogh|Southshore|Auberdine|Menethil|Darkshire|Sentinel Hill",
         "H": "Orgrimmar|Undercity|Thunder Bluff|Durotar|Mulgore|Tirisfal|Brill|Tarren Mill|Sepulcher|Sen'jin|Crossroads|Razor Hill|Kargath"}


def main():
    args = [a for a in sys.argv[1:] if a != "-v"]
    build, loud = args[0] if args else BUILD, "-v" in sys.argv
    where = places()
    on_map, head = collections.defaultdict(list), {}
    for name, (m, bosses) in where.items():
        on_map[m].append(name)
        for b in bosses + [b for b in WINGS.get(m, {}).get(name, "").split(",") if b]:
            head.setdefault(b, name)
    on_map = dict(on_map)

    db = classic(("quest_template", "creature", "creature_template", "creature_spawn_entry", "gameobject", "gameobject_template", "gameobject_spawn_entry",
                  "creature_loot_template", "gameobject_loot_template", "reference_loot_template", "item_template", "spawn_group_spawn", "spawn_group_entry",
                  "spawn_group", "creature_questrelation", "creature_involvedrelation"))
    npc = {int(r["Entry"]): r for r in db["creature_template"]}
    kind_of = {r["Id"]: r["Type"] for r in db["spawn_group"]}
    entry_of, in_group = collections.defaultdict(list), collections.defaultdict(list)
    for r in db["spawn_group_entry"]:
        entry_of[r["Id"]].append(int(r["Entry"]))
    for r in db["spawn_group_spawn"]:
        in_group[kind_of.get(r["Id"]), r["Guid"]] += entry_of[r["Id"]]
    spawns = collections.defaultdict(list)
    for kind, t, entries, number in (("", "creature", "creature_spawn_entry", "0"), ("o", "gameobject", "gameobject_spawn_entry", "1")):
        several = collections.defaultdict(list)
        for r in db[entries]:
            several[r["guid"]].append(int(r["entry"]))
        for r in db[t]:
            for i in [int(r["id"])] if r["id"] != "0" else several[r["guid"]] or in_group[number, r["guid"]]:
                spawns[f"{kind}{i}"].append((int(r["map"]), float(r["position_x"]), float(r["position_y"])))
    anchors = collections.defaultdict(list)         # where the bosses of a dungeon with wings stand
    boss_of = {}
    for i, r in npc.items():
        place = head.get(r["Name"].replace("\\", ""))
        if place:
            boss_of[str(i)] = place
            for m, x, y in spawns[str(i)]:
                if len(on_map.get(m, ())) > 1 and m == where[place][0]:
                    anchors[m].append((x, y, place))

    def of(key):
        """The places somebody or something is in: a set, empty when most of them are outside or nowhere known."""
        if key in boss_of:
            return {boss_of[key]}
        found, out = collections.Counter(), 0
        for m, x, y in spawns[key]:
            if m not in on_map:
                out += 1
            elif len(on_map[m]) == 1 or not anchors[m]:
                found[on_map[m][0]] += 1
            else:
                found[min(anchors[m], key=lambda a: math.dist(a[:2], (x, y)))[2]] += 1
        total = sum(found.values())
        return {p for p, n in found.items() if n >= 0.25 * total} if total and out <= 0.1 * (total + out) else set()

    # Who carries an item, and how often
    refs = collections.defaultdict(list)
    for r in db["reference_loot_template"]:
        refs[r["entry"]].append(r)
    carry = collections.defaultdict(dict)

    def hand(who, rows, share, depth=0):
        for r in rows:
            chance = abs(float(r["ChanceOrQuestChance"]))
            if int(r["mincountOrRef"]) < 0:
                if depth < 3:
                    hand(who, refs[str(-int(r["mincountOrRef"]))], share * (chance or 100) / 100, depth + 1)
            else:
                bag = carry[int(r["item"])]
                for w in who:
                    bag[w] = max(bag.get(w, 0), share * (chance or 5))
    loots = {"": collections.defaultdict(list), "o": collections.defaultdict(list)}
    for i, r in npc.items():
        if r["LootId"] != "0":
            loots[""][r["LootId"]].append(str(i))
    for r in db["gameobject_template"]:
        if r["type"] == "3" and r["data1"] != "0":
            loots["o"][r["data1"]].append("o" + r["entry"])
    for kind, t in (("", "creature_loot_template"), ("o", "gameobject_loot_template")):
        rows = collections.defaultdict(list)
        for r in db[t]:
            rows[r["entry"]].append(r)
        for entry, who in loots[kind].items():
            hand([w for w in who if spawns[w] or w in boss_of], rows[entry], 1.0)
    worn = {int(r["entry"]) for r in db["item_template"] if r["class"] in ("2", "4") and r["InventoryType"] != "0" and int(r["Quality"]) > 1}

    goods = {int(r["entry"]) for r in db["item_template"] if r["class"] in ("0", "7")}

    def from_item(i, sure=True):
        """Where an item drops, when it's nowhere else. Not sure: crafting materials say nothing."""
        best = carry.get(i)
        if not best or i in worn or not sure and i in goods:       # gear to trade in for better isn't what you go there for
            return set()
        top = max(best.values())
        out, some = set(), [w for w, c in best.items() if c >= top / 4]
        for w in some:
            at = of(w)
            if not at:
                return set()
            out |= at
        return out if len(out) <= 3 else set()

    def said(ident):
        """What the tooltip has to say, without its needs; its needs; its level."""
        tip = quests.ask(ident) or {}
        if not tip.get("name"):
            return "", "", [], 0
        t = tip["tooltip"]
        level = re.search(r"Level (\d+)", t.split("</table><table>")[0])
        body, _, needs = t.rsplit("<table><tr><td>", 1)[1].partition("Requirements:")
        plain = lambda s: re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s))).strip()
        return plain(tip["name"]), plain(body), [plain(n) for n in re.findall(r"<br />\s*- (.*?)(?=<br|</td|$)", needs)], int(level.group(1)) if level else 0

    words = {re.sub(r" [-(].*|^The |:.*", "", n): m for n, (m, _) in where.items()}
    words.update(CALLED)
    words = {w: m for w, m in words.items() if m in on_map}
    named = re.compile(r"\b(%s)\b" % "|".join(map(re.escape, sorted(words, key=len, reverse=True))))
    # A boss whose name is a word of its own ("Cinder") says nothing.
    bosses = re.compile(r"\b(%s)\b" % "|".join(map(re.escape, sorted((b for b in head if " " in b or "'" in b), key=len, reverse=True))))

    def mentioned(text):
        out = {head[b] for b in bosses.findall(text)}
        maps = {where[p][0] for p in out}
        for w in named.findall(text):
            if words[w] not in maps:
                out |= set(on_map[words[w]])
        return out

    inside, unsure, old = collections.defaultdict(set), [], {}
    with open(quests.TARGET, encoding="utf-8") as f:
        text = f.read().split("D.QUESTS = {")[1].split("\n}\n")[0]
    for zone, rows in re.findall(r'^\["?(\w+)"?\] = \[\[\n(.*?)\n\]\]', text, re.M | re.S):
        for line in rows.split("\n"):
            old[int(line.split("~")[0])] = (zone, (line.split("~") + [""] * 8)[:8])
    flagged = {}
    for i, (zone, f) in old.items():
        rest = f[7].split()
        flagged[i] = "d" in rest or "j" in rest
        at, drops = set(), set()
        for key in (f[4] + "," + ("" if f[5] == "=" else f[5])).split(","):
            if key:
                at |= of(key)
        for ask in f[6].split(","):
            m = re.match(r"([koi])(\d+)", ask)
            if m:
                if m[1] == "i":
                    drops |= from_item(int(m[2]), flagged[i])
                else:
                    at |= of(("o" if m[1] == "o" else "") + m[2])
        if len(drops) == 1 or not at:       # else who to kill says it better
            at |= drops
        for w in rest:
            if re.match(r"i\d", w):
                at |= from_item(int(w[1:]))
        inside[i] = at
    ask_for = [i for i in old if flagged[i] and not inside[i]]
    fresh = [int(r["ID"]) for r in table("QuestV2", build) if int(r["ID"]) >= FIRST_NEW and int(r["ID"]) not in old]
    with concurrent.futures.ThreadPoolExecutor(quests.AT_ONCE) as pool:
        list(pool.map(quests.ask, ask_for + fresh))
    for i in ask_for:
        inside[i] = mentioned(" ".join(said(i)[1:2]))
    for i, (zone, f) in old.items():        # what only leads to one of these goes with it
        m = re.search(r"(?:^| )b(\d+)", f[7])
        if m and flagged[i] and not inside[i]:
            inside[i] = set(inside.get(int(m[1]), ()))
        if flagged[i] and not inside[i] and zone[0] != "i":
            unsure.append(i)

    for place, ids in ALSO.items():
        for i in ids:
            inside[i].add(place)
    unsure = [i for i in unsure if not inside[i]]
    by_name = collections.defaultdict(list)
    for i, r in npc.items():
        by_name[r["Name"].replace("\\", "")].append(i)
    called = collections.defaultdict(list)
    for r in db["item_template"]:
        called[r["name"].replace("\\", "")].append(int(r["entry"]))
    with open(quests.TARGET, encoding="utf-8") as f:
        people = set(re.findall(r"^(\d+)~", f.read().split("D.NPCS = [=[")[1].split("]=]")[0], re.M))
    enemy = {r["ID"]: int(r["EnemyGroup"]) for r in table("FactionTemplate", build)}
    new, whom = collections.defaultdict(list), {}
    for i in fresh:
        name, body, needs, level = said(i)
        if not name or quests.BAD.search(re.sub(r"^Old ", "", name)) or i in NOT:
            continue
        at = inside.get(i) or mentioned(" ".join([body] + needs))
        if not at:
            for n in needs:
                n = re.sub(r" x [\d,]+$", "", n)
                for key in by_name.get(n, ()):
                    at |= of(str(key))
                if len(called.get(n, ())) == 1:
                    at |= from_item(called[n][0], False)
        if not at:
            continue
        inside[i] = set(at)
        # Who it's for, when it says so
        m = None
        for m in re.finditer(r"(?:for|to|with|meet up with) (?:the )?((?:[A-Z][\w'’]+)(?: (?:of |the )?[A-Z][\w'’]+)*)(?:,? (?:in|at|near|outside of|outside) (?:the )?((?:[A-Z][\w'’]+)(?: (?:of |the )?[A-Z][\w'’]+)*))?", body):
            pass
        who, place = (m[1], m[2] or "") if m and i not in NOBODY else ("", "")
        who = re.sub(r"'s$", "", who)
        if named.fullmatch(who) or who in head or re.match(r"City of|Hall of", who):
            who, place = "", ""
        side, ident = next((s for s, w in SIDES.items() if re.search(w, place)), ""), ""
        ids = [n for n in by_name.get(who, ()) if spawns[str(n)]]
        if len(ids) == 1:
            side = side or {4: "A", 2: "H"}.get(enemy.get(npc[ids[0]]["Faction"], 0) & 6, "")
            ident = str(ids[0]) if str(ids[0]) in people else ""
        if who and not ident:
            whom[i] = (who, place)
        asks = []
        for n in needs:
            if n.endswith(":") or n.startswith("Money:"):
                continue
            m = re.match(r"(.*?) x ([\d,]+)$", n)
            label, count = (m[1], int(m[2].replace(",", ""))) if m else (n, 1)
            asks.append("t%s=%s" % (":%d" % count if count > 1 else "", re.sub(r"[~,|\]]", " ", label)))
        zone = "i%d" % sorted(where[p][0] for p in at)[0]
        new[zone].append("~".join((str(i), quests.clean(name), str(level), "0", "", ident, ",".join(asks), (side + " d N").strip())))

    lists = collections.defaultdict(list)
    for i, at in inside.items():
        maps = {where[p][0] for p in at}
        for m in maps:
            wings = [p for p in on_map[m] if p in at]
            for p in wings:
                lists[p].append(i)
    out = ["-- Which quests send you into which dungeon, and quests new in WoW Forever that do. Written by tools/dungeon_quests.py,",
           "-- which says where it's all from: change that, not this.",
           "-- IN[place (Best's name)] = quest IDs. NEW is as QUESTS in QuestData.lua and goes in there; N: new in WoW Forever, so",
           "-- its giver, and mostly its level, aren't known. WHO: id~who it's for~where, when it's nobody QuestData knows.",
           "local _, CF = ...", "local D = {}", "CF.DUNGEON_QUESTS = D", "", "D.IN = {"]
    for p in where:
        if lists[p]:
            out.append('    ["%s"] = "%s",' % (p, ",".join(map(str, sorted(lists[p])))))
    out += ["}", "D.NEW = {"]
    for zone in sorted(new, key=lambda z: int(z[1:])):
        out.append('["%s"] = [[\n%s\n]],' % (zone, "\n".join(new[zone])))
    out += ["}", "D.WHO = [[", *("%d~%s~%s" % (i, *w) for i, w in sorted(whom.items())), "]]"]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    if loud:
        for p in where:
            print("==", p)
            for i in sorted(lists[p]):
                print("  ", i, old[i][1][1] + (" [%s]" % old[i][0]) if i in old else "NEW " + said(i)[0], "" if i not in old or flagged[i] else "(not flagged)")
        print("dungeon quests without a dungeon:", [(i, old[i][1][1]) for i in unsure])
    print({p: len(lists[p]) for p in where if lists[p]}, sum(map(len, new.values())), "new,", len(unsure), "unsure,", os.path.getsize(TARGET), "bytes")
    if quests.refused["stop"]:
        print("the site refused, so some are missing")


if __name__ == "__main__":
    main()
