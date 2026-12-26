#!/usr/bin/env python3
"""Builds Modules/Best/ItemData.lua: every piece of gear of WoW Forever worth listing.

    python3 tools/best_items.py [cache folder] [--offline] [--check]

Which items there are, their slot and type come from the game's own tables (wago.tools: Item,
ItemSparse). Their stats and effects, sets and limits are read from Wowhead's Forever tooltips
(nether.wowhead.com, dataEnv=16), one file per item in the cache: the tables hold stats only
as shares of a budget, and ItemSparse lacks thousands of items the servers send on request
(all of dungeon set 1 and most boss loot), which only the tooltips have. Tooltips not in the
cache folder are fetched, three at a time; a refusal ends it. --check works the shares out as well (RandPropPoints) and
says how many agree. --offline fetches nothing.

Left out: what those tooltips don't have (not in the data we have: it may still be in the game), test and creature-only items, Season of
Discovery leftovers, tabards and shirts, gear with neither stats nor an effect (random "of
the ..." gear among it: its stats are on the item that drops, and the game is asked for
those), and of the uncommon gear what never comes near the best of its slot and level.
"""
import collections, csv, gzip, html, json, os, re, sys, time, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor

BUILD = "1.60.1.71619"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Modules", "Best", "ItemData.lua")
args = [a for a in sys.argv[1:] if not a.startswith("--")]
CACHE = args[0] if args else os.path.join(ROOT, ".cache")
OFFLINE = "--offline" in sys.argv

CLASSIC = "https://raw.githubusercontent.com/cmangos/classic-db/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
# Season of Discovery and other Classic seasons used this range; Forever's own start after it.
LEFTOVERS = range(190000, 242000)
NOT_REAL = re.compile(r"\btest\b|\bunused\b|\bdeprecated\b|\[tmp\]|\[ph\]|^monster\b|^zz|^old\b.*\(old|\bdnd\b|\bnyi\b|\(old\)|\bph\b|^npc |shawarma|animation|^test|\bplaceholder\b|martin fury|^leafre's ring|^\[|\bqa|\bgm\b|^\d+ (?:green|blue|epic|rare)\b| DEP$", re.I)

# One letter per stat in the data: letter, name in the addon
CODES = {
    "STR": "S", "AGI": "A", "STA": "T", "INT": "I", "SPI": "P", "AP": "a", "RAP": "r", "FAP": "f",
    "DMG": "d", "HEAL": "h", "FIRE": "F", "FROST": "O", "ARCANE": "C", "SHADOW": "W", "NATURE": "N", "HOLY": "L",
    "HIT": "H", "CRIT": "K", "HASTE": "q", "EXP": "e", "MP5": "m", "HP5": "p", "DEF": "D", "DODGE": "g", "PARRY": "y",
    "BLOCK": "b", "BLOCKVALUE": "B", "PIERCE": "i", "ARP": "j", "WDMG": "w", "armor": "R", "dps": "x", "speed": "s",
    "RFIRE": "X", "RFROST": "Y", "RARCANE": "Z", "RSHADOW": "G", "RNATURE": "J", "RHOLY": "V", "RALL": "U",
    "HEALTH": "E", "MANA": "M",
}
N = r"(\d[\d.,]*)"
SCHOOL = {"Fire": "FIRE", "Frost": "FROST", "Arcane": "ARCANE", "Shadow": "SHADOW", "Nature": "NATURE", "Holy": "HOLY"}
LINES = [
    (r"\+N Strength\.?", ["STR"]), (r"\+N Agility\.?", ["AGI"]), (r"\+N Stamina\.?", ["STA"]), (r"\+N Intellect\.?", ["INT"]),
    (r"\+N Spirit\.?", ["SPI"]), (r"\+?N Armor\.?", ["armor"]), (r"\+?N Block", ["BLOCKVALUE"]),
    (r"\+N (?:to )?All Resistances\.?", ["RALL"]), (r"\+N Health\.?", ["HEALTH"]), (r"\+N Mana\.?", ["MANA"]),
    (r"Restores \+?N mana per 5 sec\.", ["MP5"]), (r"Restores \+?N health per 5 sec\.", ["HP5"]),
    (r"\+N Attack Power\.", ["AP"]), (r"\+N ranged Attack Power\.?", ["RAP"]),
    (r"\+N Attack Power in Cat, Bear,? and Dire Bear forms only\.", ["FAP"]),
    (r"Increases damage and healing done by magical spells and effects by up to N\.", ["DMG+HEAL"]),
    (r"Increases healing done by up to N and damage done by up to N for all magical spells and effects\.", ["HEAL", "DMG"]),
    (r"Increases healing done by magical spells and effects by up to N\.", ["HEAL"]),
    (r"Increases damage done by magical spells and effects by up to N\.", ["DMG"]),
    (r"Improves your chance to hit by N%\.", ["HIT"]), (r"Improves your chance to get a critical strike by N%\.", ["CRIT"]),
    (r"Increased Defense \+N\.", ["DEF"]), (r"Increases your chance to dodge an attack by N%\.", ["DODGE"]),
    (r"Increases your chance to parry an attack by N%\.", ["PARRY"]),
    (r"Increases your chance to block attacks with a shield by N%\.", ["BLOCK"]),
    (r"Increases the block value of your shield by N\.", ["BLOCKVALUE"]),
    (r"Your spells pierce N Magical Resistance\.", ["PIERCE"]), (r"Your attacks pierce up to N Armor\.", ["ARP"]),
    (r"\+N Weapon Damage\.", ["WDMG"]), (r"Reduces chance to be Dodged or Parried by N%\.", ["EXP"]),
    (r"Increases your attack speed and casting speed by N%\.", ["HASTE"]),
    (r"Improves your chance to get a critical strike with (?:spells|melee attacks) by N%\.", ["CRIT"]),
    (r"Improves your chance to hit with (?:spells|melee attacks) by N%\.", ["HIT"]),
    (r"\(N damage per second\)", ["dps"]), (r"Speed N", ["speed"]),
]
for name, key in SCHOOL.items():
    LINES.append((r"\+N %s Resistance\.?" % name, ["R" + key]))
    LINES.append((r"Increases damage done by %s spells and effects by up to N\." % name, [key]))
LINES = [(re.compile("(?:Equip: )?" + p.replace("N", N, 9).replace(N + "ature", "Nature") + "$", re.I), k) for p, k in LINES]

SLOT = {1: 1, 2: 2, 3: 3, 5: 5, 20: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 11: 11, 12: 13, 16: 15,
        13: 16, 17: 16, 21: 16, 14: 17, 22: 17, 23: 17, 15: 18, 25: 18, 26: 18, 28: 18}
# How it's held: two hands, main hand, either hand, off hand, shield, held in the off hand
HAND = {17: "2", 21: "m", 13: "1", 22: "o", 14: "s", 23: "h"}
ARMOR = {1: "c", 2: "l", 3: "m", 4: "p", 7: "b", 8: "i", 9: "t"}      # b libram, i idol, t totem
CLASSES = ["Warrior", "Paladin", "Hunter", "Rogue", "Priest", "", "Shaman", "Mage", "Warlock", "", "Druid"]


def get(url, path):
    if os.path.exists(path) and os.path.getsize(path):
        with open(path, "rb") as f:
            return f.read()
    if OFFLINE:
        return None
    for tries in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (item data check)"})
            data = urllib.request.urlopen(req, timeout=60).read()
        except urllib.error.HTTPError as e:
            if e.code in (403, 429):
                print("refused, stopped:", url, flush=True)
                os._exit(3)
            if e.code != 404:
                time.sleep(5 * (tries + 1))
                continue
            data = e.read() or b"{}"
        except OSError:
            time.sleep(3 * (tries + 1))
            continue
        tmp = "%s.%d" % (path, os.getpid())
        with open(tmp, "wb") as f:
            f.write(data)
        os.replace(tmp, path)
        return data


def table(name):
    data = get(f"https://wago.tools/db2/{name}/csv?build={BUILD}", os.path.join(CACHE, f"db_{name}.csv"))
    return list(csv.DictReader(data.decode("utf-8-sig").splitlines()))


def tooltip(i):
    data = get(f"https://nether.wowhead.com/tooltip/item/{i}?dataEnv=16&locale=0", os.path.join(CACHE, "tips_cache", f"item_{i}.json"))
    return json.loads(data) if data else None


def classic():
    return gzip.decompress(get(CLASSIC, os.path.join(CACHE, "classic.sql.gz"))).decode("utf-8", "replace")


def poor_in_classic(sql):
    """Items of poor and common quality in WoW Classic: not worth a tooltip each."""
    return {int(m[1]) for m in re.finditer(r"\((\d+),\d+,\d+,(?:\d+,)?'(?:[^'\\]|\\.|'')*',\d+,[01],", sql[sql.index("INSERT INTO `item_template`"):])}


def given_in_classic(sql):
    """Item IDs somebody or something gave in WoW Classic (CMaNGOS), or a spell makes in Forever."""
    ids = {int(r["EffectItemType"]) for r in table("SpellEffect") if r["EffectItemType"] != "0"}
    for m in re.finditer(r"INSERT INTO `(\w+)`[^\n]*? VALUES\s*(.*?);\n", sql, re.S):
        if m[1] in ("npc_vendor", "npc_vendor_template") or m[1].endswith("_loot_template"):
            ids.update(int(x) for x in re.findall(r"\(\d+,\s*(\d+),", m[2]))
        elif m[1] == "quest_template":
            ids.update(int(x) for x in re.findall(r"(?<=,)\d{2,5}(?=,)", m[2]))
    return ids


def lines(tip):
    """The tooltip's lines as the game would show them; the ones about the set apart."""
    tip = re.sub(r'<div class="whtt[^"]*">.*?</div>', "", tip, flags=re.S)
    out = []
    for s in re.split(r"<br ?/?>|</t[dhr]>|</table>|</?div|<table", tip):
        s = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]*>|^[^<]*>", "", s)).replace("\xa0", " ")).strip()
        if s:
            out.append(s)
    return out


def number(s):
    return float(s.rstrip(".,").replace(",", ""))


def show(v):
    return ("%.2f" % v).rstrip("0").rstrip(".")


def read(text, stats):
    """Adds a line's stats; False when it isn't one."""
    for pat, keys in LINES:
        m = pat.match(text)
        if m:
            for k, v in zip(keys, m.groups()):
                for key in k.split("+"):
                    stats[key] = stats.get(key, 0) + number(v)
            return True
    return False


def shorten(text):
    text = re.sub(r"\s*\(Proc chance: ([\d.]+%)(?:, ([\d.]+)s cooldown)?\)", lambda m: " (%s chance%s)" % (m[1], m[2] and ", at most every %s sec" % m[2] or ""), text)
    text = re.sub(r"^(Use|Equip): \1: ", r"\1: ", text)
    # The end of a long one can be read on the item. Not what's used: Stats.lua works its average out
    m = not text.startswith("Use:") and re.match(r"(.{100,115}) .{20,}?( \([^()]* (?:Cooldown|chance)\))?$", text)
    return m[1].rstrip(",. ") + "..." + (m[2] or "") if m else text


def from_tooltip(tip):
    """The columns of ItemSparse that matter, for an item the table doesn't have."""
    t = tip["tooltip"]
    n = lambda pat: (re.search(pat, t) or [0, "0"])[1]
    return {"Display_lang": tip["name"], "OverallQualityID": tip["quality"], "ItemLevel": n(r"<!--ilvl-->(\d+)"),
            "RequiredLevel": n(r"<!--rlvl-->(\d+)"), "ItemSet": n(r"item-set=(\d+)")}


class Item:
    pass


def parse(row, inv, cls, sub, tip):
    it = Item()
    it.id, it.name = int(row["ID"]), row["Display_lang"]
    it.quality, it.level, it.need = int(row["OverallQualityID"]), int(row["ItemLevel"]), int(row["RequiredLevel"])
    it.slot, it.hand = SLOT.get(inv), HAND.get(inv, "")
    it.kind = str(sub) if cls == 2 else ARMOR.get(sub, "") if inv != 16 else ""
    it.stats, it.effects, it.req, it.flags = {}, [], [], ""
    it.set, it.setlines, it.setname = int(row["ItemSet"]), [], None
    it.classes, it.races, it.random = 0, "", False
    for s in lines(tip["tooltip"]):
        m = re.match(r"\((\d+)\) Set ?: (.*)", s)
        if m:
            it.setlines.append((int(m[1]), m[2]))
        elif re.match(r"(Equip|Use|Chance on hit): ", s):
            if not read(s, it.stats):
                it.effects.append(shorten(s))
        elif s.startswith("Classes: "):
            for c in s[9:].split(", "):
                it.classes |= 1 << CLASSES.index(c)
        elif s.startswith("Races: "):
            it.races = "A" if "Human" in s or "Dwarf" in s else "H"
        elif s.startswith("Requires ") and not s.startswith("Requires Level"):
            it.req.append(s[9:])
        elif s.startswith("Unique"):
            it.flags += "u" if "u" not in it.flags else ""
            read(s, it.stats)
        elif s.startswith("<Random"):
            it.random = True
        elif s.startswith("Binds when picked up"):
            it.flags += "p"
        elif re.match(r"(.*) \(\d+/\d+\)$", s):
            it.setname = it.setname or re.match(r"(.*) \(\d+/\d+\)$", s)[1]
        else:
            read(s, it.stats)
    return it


def worth(it):
    """How good an uncommon piece is for each of a few rough kinds of player, to tell which to keep."""
    s = it.stats
    g = lambda *k: sum(s.get(x, 0) for x in k)
    dps = s.get("dps", 0)
    common = g("STA") * 0.3
    return (
        common + g("STR") * 2 + g("AGI") + g("AP") + g("CRIT", "HIT") * 14 + dps * 4,
        common + g("AGI") * 2 + g("AP", "RAP") + g("CRIT", "HIT") * 14 + dps * 4,
        common + g("INT") * 0.7 + g("DMG") * 2 + max([0] + [s.get(x, 0) for x in SCHOOL.values()]) * 1.8 + g("CRIT", "HIT") * 10 + g("SPI") * 0.3 + (dps if it.slot == 18 else 0),
        g("INT") + g("SPI") * 0.8 + g("HEAL") * 1.1 + g("MP5") * 4 + common,
        g("STA") * 2 + g("STR", "AGI") + g("DEF") * 2 + g("armor") * 0.1 + g("BLOCKVALUE") * 0.3 + g("DODGE", "PARRY", "BLOCK") * 12,
    )


def main():
    os.makedirs(os.path.join(CACHE, "tips_cache"), exist_ok=True)
    sql = classic()
    base = {r["ID"]: r for r in table("Item")}
    rows, why = [], collections.Counter()
    for r in table("ItemSparse"):
        b = base.get(r["ID"])
        if not b or b["ClassID"] not in ("2", "4") or int(r["OverallQualityID"]) not in (2, 3, 4, 5) or int(r["InventoryType"]) not in SLOT:
            continue
        if int(r["ID"]) in LEFTOVERS:
            why["season leftovers"] += 1
        elif NOT_REAL.search(r["Display_lang"]):
            why["test or creature only"] += 1
        elif int(r["RequiredLevel"]) > 60 or int(r["ItemLevel"]) > 100:
            why["above level 60"] += 1
        else:
            rows.append((r, int(r["InventoryType"]), int(b["ClassID"]), int(b["SubclassID"])))
    had, poor = {r["ID"] for r in table("ItemSparse")}, poor_in_classic(sql)
    for i, b in base.items():
        if i in had or b["ClassID"] not in ("2", "4") or int(b["InventoryType"]) not in SLOT or int(i) in LEFTOVERS or int(i) in poor:
            continue
        rows.append(({"ID": i}, int(b["InventoryType"]), int(b["ClassID"]), int(b["SubclassID"])))
    with ThreadPoolExecutor(3) as pool:
        tips = list(pool.map(lambda x: tooltip(x[0]["ID"]), rows))
    items, given = [], given_in_classic(sql)
    for (r, inv, cls, sub), tip in zip(rows, tips):
        if not tip or "tooltip" not in tip:
            why["not in the data we have" if tip is not None else "not fetched"] += 1
            continue
        if "Display_lang" not in r:
            if tip["quality"] not in (2, 3, 4, 5) or NOT_REAL.search(tip["name"]):
                why["poor or common" if tip["quality"] < 2 else "test or creature only"] += 1
                continue
            r.update(from_tooltip(tip))
        it = parse(r, inv, cls, sub, tip)
        it.row = r
        # Molten Core's loot again at item level 30, binding when equipped: nothing says where it's from
        copy = 288000 <= it.id < 290000 and it.level == 30 and it.quality >= 4
        if (copy or it.id < 24300 and it.id not in given) and "Dropped by" not in tip["tooltip"]:
            it.flags += "n"
            why["(kept, no source known: %d)" % it.quality] += 1
        if it.random:
            why["random stats"] += 1
        elif not (set(it.stats) - {"armor", "speed", "dps"} or it.effects or it.quality > 2 and "dps" in it.stats):
            why["no stats"] += 1
        else:
            items.append(it)
    if "--check" in sys.argv:
        check(items)

    # Uncommon gear: within a tenth of the best of the same slot, type and five levels, for somebody
    best = {}
    for it in items:
        k = (it.slot, it.hand, it.kind, it.need // 5)
        w = worth(it)
        best[k] = [max(a, b) for a, b in zip(best.get(k, (0,) * 5), w)]
    kept = []
    for it in items:
        if it.quality == 2:
            if "n" in it.flags:
                why["uncommon, no source known"] += 1
                continue
            top = best[(it.slot, it.hand, it.kind, it.need // 5)]
            if not it.effects and not any(w > 0 and w >= 0.9 * t for w, t in zip(worth(it), top)):
                why["uncommon, far from the best"] += 1
                continue
        kept.append(it)
    write(kept, why)


STATS = {3: "AGI", 4: "STR", 5: "INT", 6: "SPI", 7: "STA"}


def check(items):
    """Works the five main stats out from the tables and compares them with the tooltips."""
    points = {int(r["ID"]): r for r in table("RandPropPoints")}
    group = {1: 0, 5: 0, 20: 0, 7: 0, 17: 0, 15: 4, 25: 4, 26: 4, 3: 1, 6: 1, 8: 1, 10: 1, 12: 1, 28: 4,
             2: 2, 9: 2, 11: 2, 16: 2, 14: 2, 23: 2, 13: 3, 21: 3, 22: 3}
    good = bad = 0
    for it in items:
        r = it.row
        if "InventoryType" not in r:
            continue
        p = points[it.level][("Epic", "Superior", "Good")[max(0, min(2, 4 - it.quality))] + "F_%d" % group[int(r["InventoryType"])]]
        want = collections.Counter()
        for k in range(10):
            s = STATS.get(int(r[f"StatModifier_bonusStat_{k}"]))
            if s:
                want[s] += float(p) * int(r[f"StatPercentEditor_{k}"]) / 10000
        for s, v in want.items():
            if abs(v - it.stats.get(s, 0)) <= 1:
                good += 1
            else:
                bad += 1
    print(f"main stats worked out from the tables: {good} of {good + bad} within a point of the tooltip")


def write(items, why):
    sets, effects, order = {}, {}, []

    def effect(text):
        if text not in effects:
            effects[text] = len(order) + 1
            order.append(text)
        return effects[text]

    def pack(stats, texts):
        out = "".join(CODES[k] + show(v) for k, v in sorted(stats.items(), key=lambda x: list(CODES).index(x[0])))
        return out + "".join("!%d" % effect(t) for t in texts)

    by, pieces = collections.defaultdict(list), collections.defaultdict(list)
    for it in sorted(items, key=lambda i: i.id):
        if it.set and it.setlines and it.set not in sets:
            bonus = collections.OrderedDict()
            for n, text in it.setlines:
                stats, texts = bonus.setdefault(n, ({}, []))
                if not read(text, stats):
                    texts.append(shorten(text))
            sets[it.set] = (it.setname or "", bonus)
        if it.set in sets:
            pieces[it.set].append(str(it.id))
        limits = "".join((("%x" % it.classes) if it.classes else "", it.races))
        by[it.slot].append(";".join((str(it.id), it.name.replace(";", ","), "%d" % it.quality, str(it.level), str(it.need or ""), it.hand + it.kind,
                                     limits, it.flags, str(it.set or "") if it.set in sets else "", pack(it.stats, it.effects), ", ".join(it.req).replace(";", ","))).rstrip(";"))
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- Gear of WoW Forever, written by tools/best_items.py: don't edit by hand.\n"
                f"-- Which items there are: the game's tables, build {BUILD} (wago.tools). Stats and effects:\n"
                "-- Wowhead's Forever tooltips. Text that Items.lua takes apart a slot at a time.\n"
                + ("" if not why["not fetched"] else "-- NOT COMPLETE: %d items the tables only name haven't been looked up yet.\n" % why["not fetched"]) +
                "--   items[slot]   ID;name;quality;item level;level needed;how it's held and type;class limits (hex)\n"
                "--                 and side;u unique p soulbound n no source known;set;stats (letter and number, !n an effect);needs\n"
                "--   sets          ID;name;the items;pieces=stats;...\n"
                "local _, CF = ...\nCF.Best.data = {\ncodes = { ")
        f.write(", ".join('["%s"] = "%s"' % (c, k) for k, c in CODES.items()) + " },\nitems = {\n")
        for slot in sorted(by):
            f.write("[%d] = [==[\n%s\n]==],\n" % (slot, "\n".join(by[slot])))
        f.write("},\nsets = [==[\n")
        for i, (name, bonus) in sorted(sets.items()):
            f.write(";".join([str(i), name.replace(";", ","), ",".join(pieces[i])] + ["%d=%s" % (n, pack(s, t)) for n, (s, t) in bonus.items()]) + "\n")
        f.write("]==],\neffects = [==[\n" + "\n".join(order) + "\n]==],\n}\n")
    print(f"{len(items)} items, {len(sets)} sets, {len(order)} effects, {os.path.getsize(OUT) // 1024} KB")
    print("left out:", ", ".join(f"{n} {w}" for w, n in why.most_common()))


if __name__ == "__main__":
    main()
