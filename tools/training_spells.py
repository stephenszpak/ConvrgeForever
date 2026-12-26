"""Rebuild Modules/Training/SpellData.lua: every spell rank a class trainer teaches on WoW Forever.

    python3 tools/training_spells.py [cache folder] [-v]    (-v lists every row with a flag)

The first run asks for some 1,400 tooltips, a few each second (ten minutes); the cache folder keeps them.

Three sources, facts only:
  * the game's own tables on this build (wago.tools): which spells a class's skill lines hold, their level,
    rank and races, which are talents (TraitDefinition) and which are read from a book (ItemEffect);
  * the CMaNGOS Classic database: what a class trainer teaches there and the price. Forever's own prices
    aren't in any table, so these are a first guess the addon marks as Classic's until a trainer was seen;
  * Wowhead's Forever tooltips: each spell is there, for that class, and does something (the tables also
    hold the hidden halves of spells). What a tooltip and a table disagree on is printed.

A row is "id,level,cost,flags"; rows of one spell are joined by "+" from its first rank to its last, and
spells by ";". The cost is empty when nobody knows it. Flags:
  t  a talent (it's here because its later ranks are trained)   q  from a quest   b  from a book
  u  unsure: not on a Classic trainer's list, only in the game's tables   p  taught by a portal trainer
  A, H  that side only   r<race ID>  that race only
"""
import collections, csv, gzip, html, io, json, os, re, sys, tempfile, time, urllib.error, urllib.request

BUILD = "1.60.1.71619"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Modules", "Training", "SpellData.lua")
CACHE = sys.argv[1] if sys.argv[1:] and sys.argv[1] != "-v" else os.path.join(tempfile.gettempdir(), "convrge_training")
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
TIP = "https://nether.wowhead.com/tooltip/spell/%s?dataEnv=16&locale=0"

CLASSES = {1: "WARRIOR", 2: "PALADIN", 3: "HUNTER", 4: "ROGUE", 5: "PRIEST", 7: "SHAMAN", 8: "MAGE", 9: "WARLOCK", 11: "DRUID"}
# Skill lines that aren't the class's own spells: beast training, pets and what's left of runes.
OTHER_LINES = {"261", "270", "2851", "2853", "2885", "2898"}
# Hidden halves of other spells and other things no player learns, whose tooltip still reads like a spell's.
LEAVE_OUT = {
    "12355": "Impact, the talent's stun",
    "12536": "Clearcasting, the talent's proc",
    "24530": "Felfire, never given to players",
    "7001": "Lightwell Renew, what the Lightwell casts", "27873": "the same", "27874": "the same",
}


def cached(name, url):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (addon data script)"})
        with urllib.request.urlopen(req, timeout=180) as r:
            body = r.read()
        with open(path, "wb") as f:
            f.write(body)
    with open(path, "rb") as f:
        return f.read()


def table(name):
    return list(csv.DictReader(io.StringIO(cached(f"{name}_{BUILD}.csv", f"https://wago.tools/db2/{name}/csv?build={BUILD}").decode("utf-8"))))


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
            out[m[1]] += [dict(zip(cols[m[1]], [c.strip("'") for c in cell.findall(t[1])])) for t in row.finditer(line, m.end())]
    return out


def tip(i):
    """A spell's tooltip on Forever as plain text, "" when it isn't there."""
    path = os.path.join(CACHE, f"spell_{i}.json")
    if not os.path.exists(path):
        for attempt in range(4):
            try:
                body = cached(f"spell_{i}.json", TIP % i)
                json.loads(body)
                time.sleep(0.15)
                break
            except urllib.error.HTTPError as e:
                if e.code == 404:
                    with open(path, "w") as f:
                        f.write("{}")
                    break
            except (OSError, ValueError):
                if os.path.exists(path):
                    os.remove(path)
            time.sleep(2 + 3 * attempt)
        else:
            sys.exit(f"no answer for spell {i}: run it again later")
    with open(path, encoding="utf-8") as f:
        text = json.load(f).get("tooltip") or ""
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", re.sub(r"<!--.*?-->", "", text)))).strip()


def says_something(text):
    """Does the tooltip say what the spell does? The hidden halves stop after what they require."""
    rest = re.split(r"Requires level \d+", text)[-1]
    rest = re.sub(r"Requires [A-Z]\w*( \w+ Form| Weapon| Form)?|Reagents:.*", "", rest)
    return len(rest.strip()) > 20 and "100 yd range" not in text


def lessons():
    """{ (class, spell) = (cost, level, trainers) } as Classic's class trainers teach them, and what quests teach."""
    db = classic({"npc_trainer", "npc_trainer_template", "creature_template", "spell_template", "quest_template"})
    spells = {s["Id"]: s for s in db["spell_template"]}

    def taught(i):
        s = spells.get(i)
        return s and [s[f"EffectTriggerSpell{n}"] for n in (1, 2, 3) if s[f"Effect{n}"] == "36"] or [i]

    own, shared = {}, {}
    for c in db["creature_template"]:
        if c["TrainerType"] == "0" and c["TrainerClass"] != "0":
            own[c["Entry"]] = int(c["TrainerClass"])
            shared[c["TrainerTemplateId"]] = int(c["TrainerClass"])
    shared.pop("0", None)
    seen = collections.defaultdict(collections.Counter)
    for rows, who in ((db["npc_trainer"], own), (db["npc_trainer_template"], shared)):
        for t in rows:
            if t["entry"] in who:
                for i in taught(t["spell"]):
                    seen[who[t["entry"]], i][int(t["spellcost"]), int(t["reqlevel"])] += 1
    out = {}
    for key, prices in seen.items():
        (cost, level), n = prices.most_common(1)[0]
        out[key] = (cost, level, n)
    quests = {i for q in db["quest_template"] for c in ("RewSpell", "RewSpellCast") if q[c] != "0" for i in taught(q[c])}
    return out, quests


def main():
    os.makedirs(CACHE, exist_ok=True)
    old, quests = lessons()
    name = {x["ID"]: x["Name_lang"] for x in table("SpellName")}
    sub = {x["ID"]: x["NameSubtext_lang"] for x in table("Spell")}
    level = {x["SpellID"]: int(x["SpellLevel"]) for x in table("SpellLevels")}
    talents = {x["SpellID"] for x in table("TraitDefinition")}
    books = {x["SpellID"] for x in table("ItemEffect") if x["TriggerType"] == "6"}
    teachers = {x["EffectTriggerSpell"] for x in table("SpellEffect") if x["Effect"] == "36"}
    lines = {x["ID"] for x in table("SkillLine") if x["CategoryID"] == "7"} - OTHER_LINES
    single = {1 << (c - 1): c for c in CLASSES}
    everything = table("SkillLineAbility")
    taught = {x["Spell"] for x in everything}       # an old ID can be a different spell by now, one nobody learns
    abilities = [x for x in everything if x["SkillLine"] in lines]

    # Some rows name no class: then it's the class the rest of the skill line is for.
    votes = collections.defaultdict(collections.Counter)
    for x in abilities:
        if int(x["ClassMask"]) in single:
            votes[x["SkillLine"]][single[int(x["ClassMask"])]] += 1
    mine, known, races = {}, set(), {}
    for x in abilities:
        mask, i = int(x["ClassMask"]), x["Spell"]
        c = single.get(mask) or (mask == 0 and votes[x["SkillLine"]] and votes[x["SkillLine"]].most_common(1)[0][0])
        if not c or i not in name:
            continue
        if x["AcquireMethod"] == "2":       # every character of the class starts with it
            known.add((c, name[i], sub.get(i, "")))
        elif x["AcquireMethod"] == "0" or (c, i) in old:
            mine.setdefault((c, i), x)
            races[i] = int(x["RaceMasks_0"]) & 0xFFFFFFFF

    rows, report = {}, []
    keep = set(mine) | {k for k in old if k[1] in name and k[1] in taught}
    for c, i in sorted(keep, key=lambda k: (k[0], (k[0], k[1]) not in old, int(k[1]))):
        n, rank, lv = name[i], sub.get(i, ""), level.get(i, 0)
        cost, was, _ = old.get((c, i), (None, 0, 0))
        if lv <= 1 and was > 1:
            lv = was
        if (c, n, rank) in known or i in LEAVE_OUT or lv <= 1 or (c, i) not in old and (n.endswith(("Passive", "(Passive)")) or rank == "Passive"):
            continue
        twin = next((r for r in rows.values() if r["class"] == c and r["name"] == n and (r["rank"] == rank or not rank or not r["rank"])), None)
        if twin and i not in talents:
            continue        # a hidden half, or the same rank twice
        text = tip(i)
        if not text:
            report.append(f"{CLASSES[c]} {i} {n}: no tooltip, left out")
            continue
        who = re.search(r"Requires (Warrior|Paladin|Hunter|Rogue|Priest|Shaman|Mage|Warlock|Druid)\b", text)
        if who and who[1].upper() != CLASSES[c]:
            report.append(f"{CLASSES[c]} {i} {n}: for a {who[1]}, left out")
            continue
        if (c, i) not in old and i not in talents and not says_something(text):
            continue
        need = re.search(r"Requires level (\d+)", text)
        if need and int(need[1]) not in (lv, 1):
            report.append(f"{CLASSES[c]} {i} {n}: level {lv} in the tables, {need[1]} in the tooltip")
        first = rank in ("", "Rank 1") or not rank.startswith("Rank")
        flags = ""
        if i in talents:
            flags, cost = "t", None
        elif (c, i) not in old:
            if i in books:
                flags = "b"
            elif i in quests or i in teachers and first:
                flags = "q"
            else:
                flags = "u"
        elif (c, i) not in mine:
            flags = "u"
        if re.match(r"(Teleport|Portal): ", n):
            flags += "p"
        mask = races.get(i, 0)
        if mask not in (0, 0xFFFFFFFF):
            if bin(mask).count("1") > 4:
                flags += "A" if mask & 1 else "H"
            else:
                flags += "".join(f"r{b + 1}" for b in range(8) if mask >> b & 1)
        rows[c, i] = {"class": c, "name": n, "rank": rank, "level": lv, "cost": cost, "flags": flags, "id": i}

    out, counts = [], collections.Counter()
    for c in sorted(CLASSES):
        families = collections.defaultdict(list)
        for (k, _), r in rows.items():
            if k == c:
                # A name can be shared by things with no rank in common (Summon Warhorse).
                families[r["name"] if r["rank"].startswith("Rank") or not r["rank"] else r["name"] + r["id"]].append(r)
        parts = []
        for fam in families.values():
            fam.sort(key=lambda r: (r["level"], int(re.search(r"\d+", r["rank"] or "0")[0]) if re.search(r"\d", r["rank"]) else 0))
            if all(r["flags"][:1] in ("t", "q", "b") for r in fam):
                continue        # nothing a trainer teaches
            parts.append((fam[0]["level"], fam[0]["name"], fam))
            for r in fam:
                kind = r["flags"][:1] if r["flags"][:1] in ("t", "q", "b", "u") else "sure"
                counts[CLASSES[c], kind] += 1
        body = []
        for _, _, fam in sorted(parts, key=lambda p: (p[0], p[1])):
            body.append("+".join(f"{r['id']},{r['level']},{'' if r['cost'] is None else r['cost']},{r['flags']}".rstrip(",") if r["flags"] or r["cost"] is None else f"{r['id']},{r['level']},{r['cost']}" for r in fam))
        text, line = [], ""
        for b in body:
            if line and len(line) + len(b) > 150:
                text.append(line)
                line = ""
            line += b + ";"
        text.append(line)
        out.append(f'    {CLASSES[c]} = "' + '"\n        .. "'.join(text) + '",')

    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- Every spell rank a class trainer teaches, written by tools/training_spells.py (what the letters mean is\n"
                "-- there and in Spells.lua). Spells, levels and races are the game's own tables, build " + BUILD + "; the\n"
                "-- costs are Classic's, used until a trainer's own price has been seen.\n"
                "local _, CF = ...\nCF.TRAINING_SPELLS = {\n" + "\n".join(out) + "\n}\n")
    print("\n".join(report))
    for k in sorted(counts):
        print(*k, counts[k])
    if "-v" in sys.argv:
        for r in rows.values():
            if r["flags"]:
                print(CLASSES[r["class"]], r["id"], r["name"], r["rank"], r["level"], r["cost"], r["flags"])


main()
