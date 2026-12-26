"""Rebuild Modules/Crafts/RecipeData.lua: every recipe of WoW Forever's professions.

    RECIPES_CACHE=<folder> python3 tools/recipes.py [-v]      (-v lists what is left out, and why)

The first run asks for some 2,600 tooltips, a few each second (ten minutes); the cache folder keeps them.
$PLACES_CACHE may name the folder of tools/map_places.py, whose people are then not asked for again.

Facts only, from three sources:
  * the game's own tables on this build (wago.tools): which spells the profession lines hold, where they
    turn yellow and grey, reagents, what's made and how many, which recipe item teaches a spell and from
    which skill, what vendors ask. Rows left from other versions of the game are recognised by their
    category, by "how it's learned" 3 (withdrawn), and by reagents or products the client doesn't have;
  * Wowhead's Forever tooltips: a recipe is only kept when it has one, and people when they stand somewhere;
  * the CMaNGOS Classic database: who trains and sells what, what drops recipes and which quest gives one,
    and the ranks of each profession. Forever's own tables don't say, so all that is marked as Classic's.
Recipes new in WoW Forever therefore have a recipe item at best, and else no source: the addon learns
those from the trainers and vendors that are visited.

A recipe is "spell~item~makes~learn~yellow~grey~ups~cooldown~reagents~sources", with ; between them; Recipes.lua
says what the letters of a source mean.
"""
import collections, concurrent.futures, csv, gzip, html, io, json, os, re, sys, tempfile, time, urllib.error, urllib.request

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from map_places import Maps, middle

BUILD = "1.60.1.71619"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Modules", "Crafts", "RecipeData.lua")
CACHE = os.environ.get("RECIPES_CACHE") or os.path.join(tempfile.gettempdir(), "convrge_recipes")
PLACES = os.environ.get("PLACES_CACHE")
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
TIP = "https://nether.wowhead.com/tooltip/%s/%s?dataEnv=16&locale=0"
LINES = {"171": "Alchemy", "164": "Blacksmithing", "185": "Cooking", "333": "Enchanting", "202": "Engineering", "129": "First Aid",
         "165": "Leatherworking", "186": "Mining", "197": "Tailoring"}
# Items can ask for the line under the main one.
MAIN = {"2937": "171", "2938": "164", "2939": "185", "2940": "333", "2941": "202", "2942": "129", "2945": "165", "2946": "186", "2948": "197"}
GATHER = {"182": "Herbalism", "393": "Skinning", "356": "Fishing"}
CREATE, ENCHANT = "24", {"53", "54"}
ALLIANCE, HORDE = 1 | 4 | 8 | 64, 2 | 16 | 32 | 128
VERBOSE = "-v" in sys.argv


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "addon data script"})
    with urllib.request.urlopen(req, timeout=300) as r:
        return r.read()


def cached(name, url):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        body = get(url)
        with open(path, "wb") as f:
            f.write(body)
    with open(path, "rb") as f:
        return f.read()


def table(name, build=BUILD):
    return list(csv.DictReader(io.StringIO(cached(f"{name}_{build}.csv", f"https://wago.tools/db2/{name}/csv?build={build}").decode("utf-8"))))


def classic(names):
    """The rows of some tables of the Classic database, as { column = text }."""
    row = re.compile(r"\(((?:'(?:[^'\\]|\\.|'')*'|[^()'])*)\)")
    cell = re.compile(r"'(?:[^'\\]|\\.|'')*'|[^,]+")
    out, cols, now = {n: [] for n in names}, collections.defaultdict(list), None
    for line in io.StringIO(gzip.decompress(cached("classic.sql.gz", CLASSIC)).decode("utf-8", "replace")):
        m = re.match(r"CREATE TABLE `(\w+)`", line)
        now = m[1] if m else now
        m = re.match(r"\s+`(\w+)`", line)
        if m:
            cols[now].append(m[1])
        m = re.match(r"INSERT INTO `(\w+)` VALUES", line)
        if m and m[1] in out:
            out[m[1]] += [dict(zip(cols[m[1]], [c.strip("'").replace("\\'", "'").replace("''", "'") for c in cell.findall(t[1])]))
                          for t in row.finditer(line, m.end())]
    return out


def tip(kind, ident):
    """Wowhead's answer on WoW Forever, {} when it has none."""
    paths = [os.path.join(CACHE, "tips", f"{kind}_{ident}.json")]
    if PLACES:
        paths += [os.path.join(PLACES, f"{kind}_{ident}.json"), os.path.join(PLACES, "tips", f"{kind}_{ident}.json")]
    for path in paths:
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                return json.load(f)
    for attempt in range(4):
        try:
            d = json.loads(get(TIP % (kind, ident)))
            break
        except urllib.error.HTTPError as e:
            if e.code == 404:
                d = {}
                break
        except Exception:
            pass
        time.sleep(2 + 3 * attempt)
    else:
        sys.exit(f"no answer for {kind} {ident}: stopping, run it again later")
    os.makedirs(os.path.dirname(paths[0]), exist_ok=True)
    with open(paths[0], "w", encoding="utf-8") as f:
        json.dump(d, f)
    time.sleep(0.25)
    return d


def ask(kind, ids):
    with concurrent.futures.ThreadPoolExecutor(3) as ex:
        return dict(zip(ids, ex.map(lambda i: tip(kind, i), ids)))


def plain(d):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", re.sub(r"<!--.*?-->", "", d.get("tooltip") or "")))).strip()


def number(text):
    v = float(text)
    return str(int(v)) if v == int(v) else "%.3g" % v


left = collections.Counter()


def leave(why, *what):
    left[why] += 1
    if VERBOSE:
        print("left out,", why + ":", *what)


def recipes():
    """The recipes of this build, before anybody is asked where they come from."""
    names = {r["ID"]: r["Name_lang"] for r in table("SpellName")}
    items = {r["ID"]: r for r in table("ItemSparse")}
    cats = {r["ID"]: r["Name_lang"] for r in table("TradeSkillCategory")}
    reagents = {}
    for r in table("SpellReagents"):
        reagents[r["SpellID"]] = [(r[f"Reagent_{i}"], int(r[f"ReagentCount_{i}"])) for i in range(8) if r[f"Reagent_{i}"] not in ("0", "")]
    effects = collections.defaultdict(list)
    for r in table("SpellEffect"):
        effects[r["SpellID"]].append(r)
    cool = {r["SpellID"]: max(int(r["CategoryRecoveryTime"]), int(r["RecoveryTime"])) // 1000 for r in table("SpellCooldowns")}
    out = {}
    for r in table("SkillLineAbility"):
        spell, line = r["Spell"], r["SkillLine"]
        need = reagents.get(spell)
        if line not in LINES or not need:
            continue
        what = LINES[line], spell, names.get(spell)
        made = next((e for e in effects[spell] if e["Effect"] == CREATE), None)
        why = (spell not in names and "no such spell") or (cats.get(r["TradeSkillCategoryID"]) == "SEASON OF DISCOVERY" and "another game's") \
            or (r["AcquireMethod"] == "3" and "withdrawn") or (any(i not in items for i, _ in need) and "a reagent isn't in the client") \
            or (made and made["EffectItemType"] not in items and "what it makes isn't in the client") \
            or (not made and not any(e["Effect"] in ENCHANT for e in effects[spell]) and "makes nothing") \
            or (r["TrivialSkillLineRankHigh"] == "0" and "no skill points") or None
        if why:
            leave(why, *what)
            continue
        out[spell] = {
            "spell": spell, "line": line, "name": names[spell], "item": made and made["EffectItemType"] or "",
            "makes": made and number(made["EffectBasePointsF"]) or "1", "yellow": int(r["TrivialSkillLineRankLow"]), "grey": int(r["TrivialSkillLineRankHigh"]),
            "ups": int(r["NumSkillUps"]), "cool": cool.get(spell, 0), "reagents": need, "learn": int(r["MinSkillLineRank"]) if r["MinSkillLineRank"] != "1" else None,
            "start": r["AcquireMethod"] == "1", "sources": [],
        }
        if made and float(made["EffectBasePointsF"]) < 1:
            out[spell]["makes"] = "1"
    texts = ask("spell", list(out))
    for spell, r in list(out.items()):
        text = plain(texts[spell])
        why = not text and "not in WoW Forever" or re.search(r"Item #\d+|DEPRECATED|\bzzOLD|\(OLD\)|\bTest\b", text) and "a reagent nobody has" or None
        if why:
            leave(why, LINES[r["line"]], spell, r["name"])
            del out[spell]
    return out, items, effects


def side_of(races):
    a, h = races & ALLIANCE, races & HORDE
    return "A" if a and not h else "H" if h and not a else ""


def main():
    os.makedirs(CACHE, exist_ok=True)
    out, items, effects = recipes()
    print(len(out), "recipes", collections.Counter(LINES[r["line"]] for r in out.values()).most_common(), flush=True)

    # Recipe items: the game's tables say which spell each teaches.
    onItem = {r["ItemEffectID"]: r["ItemID"] for r in table("ItemXItemEffect")}
    teaches, lesson = {}, {}
    for r in table("ItemEffect"):
        item = onItem.get(r["ID"])
        if item not in items or r["TriggerType"] not in ("0", "6"):
            continue
        for spell in [r["SpellID"]] if r["TriggerType"] == "6" else [e["EffectTriggerSpell"] for e in effects[r["SpellID"]] if e["Effect"] == "36"]:
            lesson[item] = spell
            if spell in out:
                teaches[item] = spell

    db = classic({"npc_trainer", "npc_trainer_template", "creature_template", "spell_template", "npc_vendor", "npc_vendor_template", "creature",
                  "creature_loot_template", "reference_loot_template", "gameobject_loot_template", "gameobject_template", "quest_template",
                  "skinning_loot_template", "pickpocketing_loot_template", "item_loot_template", "fishing_loot_template", "game_event_creature"})
    old = {s["Id"]: s for s in db["spell_template"]}
    beasts = {c["Entry"]: c for c in db["creature_template"]}

    def taught(i):
        s = old.get(i)
        return s and [s[f"EffectTriggerSpell{n}"] for n in (1, 2, 3) if s[f"Effect{n}"] == "36"] or [i]

    # Who teaches: { spell = { entry = (cost, skill, level) } }
    byTemplate, teachers = collections.defaultdict(list), collections.defaultdict(dict)
    for c in db["creature_template"]:
        if c["TrainerTemplateId"] != "0":
            byTemplate[c["TrainerTemplateId"]].append(c["Entry"])
    rows = [(e, t) for t in db["npc_trainer"] for e in [t["entry"]]] + [(e, t) for t in db["npc_trainer_template"] for e in byTemplate[t["entry"]]]
    for entry, t in rows:
        if beasts.get(entry, {}).get("TrainerType") == "2":
            for spell in taught(t["spell"]):
                teachers[spell][entry] = (int(t["spellcost"]), int(t["reqskillvalue"]), int(t["reqlevel"]))
    # Who sells: { item = { entry = limited } }
    sellers = collections.defaultdict(dict)
    byTemplate = collections.defaultdict(list)
    for c in db["creature_template"]:
        if c["VendorTemplateId"] != "0":
            byTemplate[c["VendorTemplateId"]].append(c["Entry"])
    for v in db["npc_vendor"]:
        sellers[v["item"]][v["entry"]] = v["maxcount"] != "0"
    for v in db["npc_vendor_template"]:
        for e in byTemplate[v["entry"]]:
            sellers[v["item"]][e] = v["maxcount"] != "0"

    # The ranks of each profession: { (line, cap) = spell }, from the spells that raise the cap.
    byQuest = collections.defaultdict(list)
    for q in db["quest_template"]:
        for spell in {s for f in ("RewSpell", "RewSpellCast") if q[f] != "0" for s in taught(q[f])}:
            byQuest[spell].append(q)
    ranks, books = {}, {spell: item for item, spell in lesson.items()}
    for s in db["spell_template"]:
        for n in (1, 2, 3):
            if s[f"Effect{n}"] in ("44", "118") and s[f"EffectMiscValue{n}"] in {**LINES, **GATHER} and (s["Id"] in teachers or s["Id"] in books or s["Id"] in byQuest):
                ranks[(s[f"EffectMiscValue{n}"], (int(s[f"EffectBasePoints{n}"]) + 1) * 75)] = s["Id"]

    # Everybody who matters, and where Wowhead says they are in WoW Forever.
    maps = Maps(BUILD)
    enemy = {r["ID"]: int(r["EnemyGroup"]) for r in table("FactionTemplate")}
    who = {e for s in list(out) + list(ranks.values()) for e in teachers.get(s, ())} | {e for i in [*teaches, *(books[s] for s in ranks.values() if s in books)] for e in sellers.get(i, ())}
    who = {e for e in who if e in beasts}
    tips, people = ask("npc", sorted(who)), {}
    for e, d in tips.items():
        m = d.get("map") or {}
        ui = maps.zone(str(m.get("zone") or ""))
        pts = [(p[0], p[1]) for lst in (m.get("coords") or {}).values() for p in lst if p != [0, 0]]
        side = {0: "B", 4: "A", 2: "H"}.get(enemy.get(beasts[e]["Faction"], 0) & 6)
        if d and ui and pts and side:
            x, y = middle(pts)
            people[e] = f"{html.unescape(d['name'])}~{side}~{ui}~{round(x * 10)}~{round(y * 10)}"
        else:
            leave("a trainer or vendor " + ("not in WoW Forever" if not d else "without a place on a map"), e, beasts[e]["Name"])
    index, groups = {}, {}

    def group(entries):
        ids = []
        for e in sorted((e for e in entries if e in people), key=lambda e: people[e]):
            ids.append(index.setdefault(people[e], len(index) + 1))
        if not ids:
            return ""
        return "@" + str(groups.setdefault(",".join(map(str, sorted(set(ids)))), len(groups) + 1))

    # Loot: a recipe off one or two kinds of creatures has a name to give, else it's from all over.
    refs = collections.defaultdict(set)
    for r in db["reference_loot_template"]:
        if int(r["mincountOrRef"]) >= 0:
            refs[r["item"]].add(r["entry"])
    looted, chests, usedBy = collections.defaultdict(set), collections.defaultdict(set), collections.defaultdict(set)
    onLoot = collections.defaultdict(list)
    for c in db["creature_template"]:
        onLoot[c["LootId"]].append(c["Name"])
    for r in db["creature_loot_template"]:
        if int(r["mincountOrRef"]) < 0:
            usedBy[str(-int(r["mincountOrRef"]))].update(onLoot[r["entry"]])
        else:
            looted[r["item"]].update(onLoot[r["entry"]])
    inBox = collections.defaultdict(list)
    for g in db["gameobject_template"]:
        if g["type"] == "3":
            inBox[g["data1"]].append(g["name"])
    for r in db["gameobject_loot_template"]:
        if int(r["mincountOrRef"]) >= 0:
            chests[r["item"]].update(inBox[r["entry"]])
        else:
            usedBy[str(-int(r["mincountOrRef"]))].update(inBox[r["entry"]])
    quests, spellQuests = collections.defaultdict(list), collections.defaultdict(list)
    for q in db["quest_template"]:
        for f in [f"RewItemId{i}" for i in range(1, 5)] + [f"RewChoiceItemId{i}" for i in range(1, 7)]:
            if q[f] in teaches:
                quests[q[f]].append(q)
        for f in ("RewSpell", "RewSpellCast"):
            for spell in taught(q[f]):
                if spell in out and q[f] != "0":
                    spellQuests[spell].append(q)

    clean = lambda t: re.sub(r"[~;/=^@\]]", " ", t).strip()

    def quest(q, item):
        s = side_of(int(q["RequiredRaces"]))
        return f"q{item}={clean(q['Title'])}" + (f"^{s}" if s else "")

    itemsOf = collections.defaultdict(list)
    for item, spell in teaches.items():
        itemsOf[spell].append(item)
    for spell, r in out.items():
        src = []
        if r["start"]:
            src.append("s!")
        mine = teachers.get(spell, {})
        if mine and not r["start"]:
            cost, skill, _ = collections.Counter(mine.values()).most_common(1)[0][0]
            src.append(f"t:{cost}{group(mine)}")
            if skill > 1 or r["learn"] is None:
                r["learn"] = max(skill, 1)
        for item in sorted(itemsOf[spell], key=int):
            row, n = items[item], len(src)
            if MAIN.get(row["RequiredSkill"], row["RequiredSkill"]) == r["line"] and int(row["RequiredSkillRank"]) > 0 and not mine:
                r["learn"] = int(row["RequiredSkillRank"])
            if any(e in people for e in sellers.get(item, ())):
                src.append(f"v{item}:{row['BuyPrice']}{group(sellers[item])}" + ("#" if row["MinFactionID"] != "0" else ""))
            for q in quests[item]:
                src.append(quest(q, item))
            found = looted[item] | chests[item]
            for ref in refs[item]:
                found |= usedBy[ref]
            if 0 < len(found) <= 2:
                src += [f"d{item}={clean(name)}" for name in sorted(found)]
            elif found:
                src.append(f"d{item}")
            if len(src) == n:
                src.append(f"i!{item}")
        src += [quest(q, "") for q in spellQuests[spell]]
        r["sources"] = list(dict.fromkeys(src))
        if r["start"]:
            r["learn"] = 1

    # What vendors always have, of the things recipes need.
    sold = {}
    for r in out.values():
        for item, _ in r["reagents"]:
            row = items[item]
            if any(not limited and e in beasts for e, limited in sellers.get(item, {}).items()) and int(row["BuyPrice"]) > 0:
                sold[int(item)] = number(int(row["BuyPrice"]) / max(1, int(row["VendorStackCount"])))

    rankRows = collections.defaultdict(list)
    for (line, cap), spell in sorted(ranks.items(), key=lambda k: (int(k[0][0]), k[0][1])):
        if spell in teachers:
            cost, skill, level = collections.Counter(teachers[spell].values()).most_common(1)[0][0]
            source = f"t:{cost}{group(teachers[spell])}"
        elif spell in books:
            row = items[books[spell]]
            skill, level = int(row["RequiredSkillRank"]), int(row["RequiredLevel"])
            source = f"v{row['ID']}:{row['BuyPrice']}{group(sellers[row['ID']])}"
        else:
            q = byQuest[spell][0]
            skill, level = int(q["RequiredSkillValue"]), int(q["MinLevel"])
            source = quest(q, "") if len(byQuest[spell]) == 1 else "q=" + clean(q["Title"])
        rankRows[int(line)].append(f"{cap}~{skill}~{level}~{source}")
    write(out, index, groups, sold, rankRows)
    kinds = collections.Counter(s[0] for r in out.values() for s in r["sources"] or ["-"])
    print("sources:", dict(kinds), "\nno known skill to learn it at:", sum(r["learn"] is None for r in out.values()),
          "\npeople:", len(index), "groups:", len(groups), "\nleft out:", dict(left), "\nranks:", dict(rankRows))


def write(out, index, groups, sold, rankRows):
    lines = ["-- The professions' recipes. Written by tools/recipes.py, which says where it's all from (tables of build",
             f"-- {BUILD}); don't edit it by hand. Recipes.lua takes it apart, one profession at a time, when it's first asked.",
             "-- [skill line] = spell~item~makes~learn~yellow~grey~ups~cooldown~reagent:count+...~sources, with ; between recipes.", "",
             "local _, CF = ...", "local D = {}", "CF.RECIPES = D", "",
             "-- name~side~map~x~y (in tenths of a percent), and groups of them by number",
             "D.PEOPLE = [[" + ";".join(sorted(index, key=index.get)) + "]]",
             "D.GROUPS = [[" + ";".join(sorted(groups, key=groups.get)) + "]]",
             "-- item:copper for one, of the reagents vendors always have",
             "D.SOLD = [[" + ";".join(f"{i}:{p}" for i, p in sorted(sold.items())) + "]]",
             "-- [skill line] = the ranks above the first: new cap~skill~level~source", "D.RANKS = {"]
    for line in sorted(rankRows):
        lines.append(f"    [{line}] = \"{';'.join(rankRows[line])}\",")
    lines.append("}")
    for line, name in LINES.items():
        rows = []
        for r in sorted((r for r in out.values() if r["line"] == line), key=lambda r: (r["learn"] or r["yellow"], int(r["spell"]))):
            cells = [r["spell"], r["item"], "" if r["makes"] == "1" else r["makes"], str(r["learn"] or ""), str(r["yellow"]), str(r["grey"]),
                     str(r["ups"]) if r["ups"] != 1 else "", str(r["cool"]) if r["cool"] >= 3600 else "", "+".join(i if n == 1 else f"{i}:{n}" for i, n in r["reagents"]), "/".join(r["sources"])]
            text = "~".join(cells).rstrip("~")
            assert ";" not in text and "]]" not in text, text
            rows.append(text)
        lines += ["", f"-- {name}: {len(rows)}", f"D[{line}] = [[" + ";".join(rows) + "]]"]
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print(os.path.getsize(OUT) // 1024, "KB")


if __name__ == "__main__":
    main()
