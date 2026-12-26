"""Rebuild Modules/Market/OrdersData.lua: crates to fill, crafting writs and hand-ins that take
crafted or gathered goods, and what repeatable quests gave in Classic.

    ORDERS_CACHE=<folder> python3 tools/market_orders.py [-v]      (-v lists names with several items)

Crates and writs are found by name in the game's own item table (ItemSparse, wago.tools). What a
crate takes is read from its tooltip and what a writ or quest asks for from the quest's, on
Wowhead's WoW Forever tooltip service ($ORDERS_CACHE keeps every answer; a first run asks about
230, one at a time). The "Waylaid Supplies" items are Season of Discovery leftovers in the table
("May not be in WoW: Forever") and are left out; WoW Forever has "Waylaid Crate: ..." instead.

What hand-ins give comes from CMaNGOS' public Classic database: reputation and items per quest,
for ours and for those in Modules/TurnIn/Data.lua. That's Classic's answer, unchecked for WoW
Forever, and the page says so. Crates and new writs aren't in any list: the addon learns those
from the reward window.
"""
import csv, gzip, html, io, json, os, re, sys, tempfile, time, urllib.request

BUILD = "1.60.1.71619"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "Modules", "Market", "OrdersData.lua")
CACHE = os.environ.get("ORDERS_CACHE") or tempfile.mkdtemp()
CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
TIP = "https://nether.wowhead.com/tooltip/%s/%s?dataEnv=16&locale=0"
TIERS = {"14480": "Journeyman", "14481": "Expert", "14482": "Artisan"}
GRADES = ("Apprentice", "Journeyman", "Expert", "Artisan")
UNUSED = {11099}      # a second Dark Iron Ore nobody can get
# Repeatable Classic quests that take crafted or gathered goods, by group. Which side gets one
# is only written where a side can't do it.
QUESTS = (
    ("Cloth", ((7796, "A"), (7801, "A"), (7806, "A"), (7812, "A"), (7819, "H"), (7825, "H"), (7832, "H"), (7837, "H"))),
    ("Darkmoon Faire", ((7889, ""), (7890, ""), (7893, ""), (7885, ""), (7894, ""), (7895, ""), (7896, ""), (7897, ""), (7898, ""))),
    ("Thorium Brotherhood", ((6642, ""), (6643, ""), (6644, ""), (6645, ""), (6646, ""))),
)


def cached(name, url, pause=0.0):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        req = urllib.request.Request(url, headers={"User-Agent": "addon data script"})
        with urllib.request.urlopen(req, timeout=300) as r:
            body = r.read()
        with open(path, "wb") as f:
            f.write(body)
        time.sleep(pause)
    with open(path, "rb") as f:
        return f.read()


def table(name):
    body = cached(f"{name}_{BUILD}.csv", f"https://wago.tools/db2/{name}/csv?build={BUILD}")
    return list(csv.DictReader(io.StringIO(body.decode("utf-8-sig"))))


def tooltip(kind, i):
    """The lines of a tooltip as text."""
    d = json.loads(cached(f"{kind}_{i}.json", TIP % (kind, i), 0.2))
    text = re.sub(r"<[^>]+>", "\n", d.get("tooltip") or "")
    return [html.unescape(x).strip() for x in text.split("\n") if x.strip()]


def classic_quests():
    sql = gzip.decompress(cached("classic.sql.gz", CLASSIC)).decode("utf-8", "replace")
    at = sql.index("CREATE TABLE `quest_template`")
    cols = re.findall(r"^\s+`(\w+)`", sql[at:sql.index(";\n", at)], re.M)
    out = {}
    value = re.compile(r"'((?:[^'\\]|\\.)*)'|([^,()']+)")
    for m in re.finditer(r"INSERT INTO `quest_template`[^\n]*VALUES\s*(.*?);\n", sql, re.S):
        s, p = m.group(1), 0
        while True:
            p = s.find("(", p)
            if p < 0:
                break
            p, row = p + 1, []
            while True:
                v = value.match(s, p)
                row.append(v.group(1) if v.group(1) is not None else v.group(2))
                p = v.end()
                if s[p] == ")":
                    break
                p += 1
            out[int(row[0])] = dict(zip(cols, row))
    return out


def main():
    verbose = "-v" in sys.argv
    items = table("ItemSparse")
    byid = {r["ID"]: r for r in items}
    names = {}
    for r in items:
        names.setdefault(r["Display_lang"].lower(), []).append(int(r["ID"]))
    factions = {r["ID"]: r["Name_lang"] for r in table("Faction")}
    classic = classic_quests()

    def find(name, prefer=()):
        ids = sorted(i for i in names.get(name.lower(), []) if i not in UNUSED)
        assert ids, "no item called " + name
        if len(ids) > 1 and verbose:
            print("several:", name, ids)
        for i in ids:
            if i in prefer:
                return i
        return ids[0]

    def needs(quest, skip=""):
        """[(item, count)] a quest's tooltip asks for, without the writ itself."""
        lines = tooltip("quest", quest)
        assert "Requirements:" in lines, f"quest {quest} isn't known"
        c = classic.get(quest, {})
        prefer = {int(c.get(f"ReqItemId{i}", 0)) for i in range(1, 5)}
        out = []
        for line in lines[lines.index("Requirements:") + 1:]:
            m = re.match(r"- (.+?)(?: x (\d+))?$", line)
            if m and m.group(1) != skip:
                out.append((find(m.group(1), prefer), int(m.group(2) or 1)))
        assert out, f"quest {quest} asks for nothing"
        return out

    text = lambda need: ",".join(f"{i}:{n}" for i, n in need)
    crates, writs, quests, sealed = [], [], [], []
    for r in items:
        name = r["Display_lang"]
        if name.startswith("Waylaid Crate:"):
            need = []
            for line in tooltip("item", r["ID"]):
                m = re.match(r"- (\d+) (.+)$", line)
                if m:
                    need.append((find(m.group(2)), int(m.group(1))))
            assert need, name
            crates.append((int(r["ID"]), f"{r['ID']}={re.search('|'.join(GRADES), name).group()}={text(need)}"))
        elif re.match(r"Sealed \w+ Crate$", name) and name.split()[1] in GRADES:
            sealed.append(f"{r['ID']}={name.split()[1]}")
        elif name.startswith("Craftsman's Writ") and r["StartQuestID"] != "0":
            q = int(r["StartQuestID"])
            tier = "Argent Dawn" if " - " in name else TIERS[r["ItemNameDescriptionID"]]
            writs.append((tier, int(r["ID"]), f"{r['ID']}={q}={text(needs(q, name))}"))
    for group, list_ in QUESTS:
        for q, side in list_:
            quests.append((group, f"{q}={side}={text(needs(q))}={classic[q]['Title']}"))

    # What Classic gave for them, and for the ones Turn-ins knows
    src = open(os.path.join(ROOT, "Modules", "TurnIn", "Data.lua"), encoding="utf-8").read()
    want = {int(x) for ids in re.findall(r"ids = \{([^}]*)\}", src) for x in re.findall(r"\d+", ids)}
    want |= {q for _, l in QUESTS for q, _ in l}
    want |= {int(w[2].split("=")[1]) for w in writs}
    rewards, used = [], set()
    for q in sorted(want):
        c = classic.get(q)
        if not c:
            continue
        rep = [(c[f"RewRepFaction{i}"], c[f"RewRepValue{i}"]) for i in range(1, 6) if c[f"RewRepFaction{i}"] != "0"]
        rep = [(f, v) for f, v in rep if f in factions and int(v) > 0]
        give = [(c[f"RewItemId{i}"], c[f"RewItemCount{i}"]) for i in range(1, 5) if c[f"RewItemId{i}"] in byid]
        money = max(0, int(c["RewOrReqMoney"]))
        if rep or give or money:
            used |= {f for f, _ in rep}
            rewards.append(f"{q}=" + ",".join(f"{f}:{v}" for f, v in rep) + "=" + ",".join(f"{i}:{n}" for i, n in give) + f"={money or ''}")

    def block(values, per):
        return "\n".join(" ".join(values[i:i + per]) for i in range(0, len(values), per))

    out = ["-- Crates to fill, crafting writs and hand-ins for crafted or gathered goods. Written by",
           "-- tools/market_orders.py; don't edit by hand. Items and what's asked: WoW Forever's own item table and",
           "-- Wowhead's tooltips for it. Rewards: CMaNGOS' Classic database (unchecked for WoW Forever).", "",
           "local _, CF = ...", "local D = {}", "CF.ORDERS = D", "",
           "-- crate item = its grade = what fills it, any one of them (item:count)",
           "D.CRATES = [[", "\n".join(c[1] for c in sorted(crates)), "]]", "",
           "-- a filled crate, as it's handed in = its grade", 'D.SEALED = "' + " ".join(sealed) + '"', "",
           "-- writ item = its quest = what it asks for, by who can make it", "D.WRITS = {"]
    for tier in ("Journeyman", "Expert", "Artisan", "Argent Dawn"):
        out.append(f'    {{ "{tier}", [[\n' + block([w[2] for w in writs if w[0] == tier], 5) + "\n]] },")
    out += ["}", "", "-- quest = side (A, H or both) = what it asks for = title", "D.QUESTS = {"]
    for group, _ in QUESTS:
        out.append(f'    {{ "{group}", [[\n' + "\n".join(t for g, t in quests if g == group) + "\n]] },")
    out += ["}", "", "-- quest = faction:reputation = item:count = copper, as in Classic", "D.REWARDS = [[", block(rewards, 5), "]]", "",
            "D.FACTIONS = { " + ", ".join(f'[{f}] = "{factions[f]}"' for f in sorted(used, key=int)) + " }", ""]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    print(f"{len(crates)} crates, {len(writs)} writs, {len(quests)} other hand-ins, {len(rewards)} rewards")


main()
