"""Check the macro library's spell IDs and rebuild the list of levels in Modules/Bars/LibraryData.lua.

    python3 tools/macro_spells.py

Asks Wowhead's WoW Forever database (dataEnv=16) for every spell ID a library macro uses, a few at a
time, and rewrites what's between "BEGIN SPELLS" and "END SPELLS": the level each is learned at (0 for
talents without one). Prints a line for each macro with its spells' names, to read through, and stops
without writing when a spell doesn't exist or belongs to another class than the macro.
"""
import html, json, os, re, sys, time, urllib.request

FILE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "Bars", "LibraryData.lua")
ANY_CLASS = {5019}      # Shoot


def spell(i):
    url = f"https://nether.wowhead.com/tooltip/spell/{i}?dataEnv=16&locale=0"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (addon data script)"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            d = json.load(r)
    except (OSError, ValueError):
        return None
    finally:
        time.sleep(0.15)
    text = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", re.sub(r"<!--.*?-->", "", d.get("tooltip") or ""))))
    if not text.strip():
        return None
    level = re.search(r"Requires level (\d+)", text)
    level = int(level[1]) if level else 0
    talent = re.search(r"\bTalent\b", text[:120]) is not None
    return {"name": d["name"], "level": 0 if talent and level <= 1 else level, "talent": talent, "text": text}


def main():
    src = open(FILE, encoding="utf-8").read()
    data = src[src.index("D.MACROS"):src.index("-- BEGIN SPELLS")]
    uses, order = {}, []
    for key, who, body in re.findall(r'\{ "(\w+)", "([A-Z ]+)", "[^"]+", "((?:[^"\\]|\\.)*)"', data):
        ids = [int(i) for t in re.findall(r"\{(?:form:|pet:)?(\d+(?:\|\d+)*)\}", body) for i in t.split("|")]
        order.append((key, who, list(dict.fromkeys(ids))))
        for i in ids:
            uses.setdefault(i, []).append(who)
    info, bad = {i: spell(i) for i in sorted(uses)}, []
    for key, who, ids in order:
        print(f"{who:16} {key:14} " + ", ".join(f"{info[i]['name']} ({info[i]['level']})" if info[i] else f"?{i}" for i in ids))
    for i, whos in uses.items():
        if not info[i]:
            bad.append(f"{i}: no such spell")
        elif i not in ANY_CLASS:
            owner = re.search(r"Requires (Warrior|Rogue|Priest|Mage|Warlock|Hunter|Paladin|Shaman|Druid)\b", info[i]["text"])
            for who in whos:
                if owner and owner[1].upper() not in who:
                    bad.append(f"{i} {info[i]['name']}: for a {owner[1]}, used by {who}")
    if bad:
        sys.exit("\n".join(bad))
    rows, line = [], "   "
    for i in sorted(info):
        entry = f" [{i}] = {info[i]['level']},"
        if len(line) + len(entry) > 118:
            rows.append(line)
            line = "   "
        line += entry
    rows.append(line)
    block = "-- BEGIN SPELLS (tools/macro_spells.py)\nD.SPELLS = {\n" + "\n".join(rows) + "\n}\n"
    open(FILE, "w", encoding="utf-8").write(src[:src.index("-- BEGIN SPELLS")] + block + src[src.index("-- END SPELLS"):])


main()
