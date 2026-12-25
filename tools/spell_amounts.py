"""Rebuild the spell list inside Modules/UI/Tooltips.lua from the game's own tables.

    python3 tools/spell_amounts.py [build]      (default: BUILD below)

Takes about a dozen files from wago.tools, once each, and rewrites what's between
the "BEGIN SPELLS" and "END SPELLS" lines. It lists every class spell that costs
mana and heals, does damage or absorbs it, and says where in the spell's
description the amount is. The amount itself is read in the game, since the
description there counts the player's spell power, talents and rank. The base
amount is kept to check what was read, and for "the spell alone".

Row: id=kind,slot,base,perLevel,times,overSlot,overTotal,level,maxLevel,channel,own
  kind      h heals, d does damage, a absorbs
  slot      which number in the description is the direct amount ("10 to 20" is one
            number), 0 = none; base at `level`, growing perLevel up to maxLevel
            (0 = no end); times = how often it lands (once a second, for example)
  overSlot  the same for a total over time
  channel   seconds spent channeling, 0 = not channeled
  own       1 = the text works the number out by itself, so it leaves out spell power

Left out on purpose: spells that both heal and hurt with one cast, amounts from
weapon damage or attack power, texts whose amount depends on a rune formula, and
those that give the amount of one hit when a cast is good for any number (NOT_A_CAST).
"""
import collections, csv, io, os, re, sys, time, urllib.request

BUILD = "1.60.1.71619"
FILE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Modules", "UI", "Tooltips.lua")
DIRECT = {"2": "d", "9": "d", "10": "h"}                      # Effect
OVER = {"3": "d", "53": "d", "8": "h"}                        # EffectAura, every EffectAuraPeriod
ABSORB = "69"
TRIGGER = {"23", "226"}                                       # auras that cast something every period
CHANNELED = 0x4 | 0x40                                        # Attributes_1
NOT_A_CAST = {"Create Healthstone", "Frostbrand Weapon", "Inferno", "Light's Vigil", "Lightning Shield", "Lightwell",
              "Magma Totem", "Mana Shield", "Searing Totem", "Seal of Fury", "Seal of Light", "Seal of Righteousness",
              "Shadowguard", "Touch of Weakness"}
NUMBER = re.compile(r"\$\{|\$<\w+>|\$\?|\$(\d*)([a-zA-Z]+)(\d?)|\d+(?:\.\d+)?")


def table(name, build):
    url = f"https://wago.tools/db2/{name}/csv?build={build}"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (addon data script)"})
    with urllib.request.urlopen(req, timeout=120) as r:
        text = r.read().decode("utf-8")
    time.sleep(1)
    return list(csv.DictReader(io.StringIO(text)))


def brace(s, i, a, b):
    """The end of the bracket that opens at s[i]."""
    depth = 0
    for j in range(i, len(s)):
        depth += (s[j] == a) - (s[j] == b)
        if depth == 0:
            return j + 1
    return len(s)


def tokens(text):
    """The numbers in a description, in order: ("ref", spell, letter, index), ("expr", text) or ("n",)."""
    out, i = [], 0
    while True:
        m = NUMBER.search(text, i)
        if not m:
            return out
        i = m.end()
        got = m.group(0)
        if got == "${":
            i = brace(text, m.start() + 1, "{", "}")
            out.append(("expr", text[m.start() + 2:i - 1]))
        elif got == "$?":
            # A choice: [then][else]. What's written in it depends on the character, so only
            # one without numbers, or with an amount either way, leaves the count intact.
            parts, j = [], text.find("[", i)
            while j != -1 and j < len(text) and text[j] == "[":
                end = brace(text, j, "[", "]")
                parts.append(text[j + 1:end - 1])
                j = end
            i = j if j > 0 else i
            kinds = [tokens(p) for p in parts]
            if any(kinds):
                if all(len(k) == 1 for k in kinds):
                    out.append(kinds[-1][0])
                else:
                    out.append(("unsure",))
        elif got.startswith("$<"):
            out.append(("expr", got))
        elif got[0] == "$":
            if m.group(2)[0] in "lgLGzZ":          # plurals, he/she, place names: words, not numbers
                i = text.find(";", i) + 1 or i
                continue
            i = m.start() + 1 + len(m.group(1)) + 1 + len(re.match(r"\d*", text[m.start() + 2 + len(m.group(1)):]).group(0))
            index = re.match(r"\d*", text[m.start() + 2 + len(m.group(1)):]).group(0) or "1"
            out.append(("ref", m.group(1), m.group(2)[0], int(index)))
        else:
            out.append(("n",))


def ranges(text, toks):
    """Written ranges ("$m1 to $M1") count as one number, as they do in the addon."""
    out = []
    for t in toks:
        if out and t[0] == out[-1][0] == "expr" and t[1] == re.sub(r"\$(\d*)m", r"$\1M", out[-1][1]):
            continue
        out.append(t)
    return out


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    T = lambda name: table(name, build)
    text = {r["ID"]: r["Description_lang"] for r in T("Spell")}
    names = {r["ID"]: r["Name_lang"] for r in T("SpellName")}
    levels = {r["SpellID"]: r for r in T("SpellLevels")}
    seconds = {r["ID"]: float(r["Duration"]) / 1000 for r in T("SpellDuration")}
    misc = {r["SpellID"]: r for r in T("SpellMisc")}
    mana = {r["SpellID"] for r in T("SpellPower")
            if r["PowerType"] == "0" and (float(r["ManaCost"]) > 0 or float(r["PowerCostPct"]) > 0)}
    effects = collections.defaultdict(dict)
    for e in T("SpellEffect"):
        effects[e["SpellID"]][int(e["EffectIndex"]) + 1] = e
    spells = sorted({r["Spell"] for r in T("SkillLineAbility") if int(r["ClassMask"]) > 0} & mana, key=int)

    def length(spell):
        return seconds.get(misc.get(spell, {}).get("DurationIndex"), 0)

    def amount(spell, ref):
        """(kind, "s"|"o", base, perLevel, times) for a reference, or None when it isn't an amount."""
        _, other, letter, index = ref
        e = effects[other or spell].get(index)
        if not e or letter not in "smo":
            return None
        base, per, period = float(e["EffectBasePointsF"]), float(e["EffectRealPointsPerLevel"]), float(e["EffectAuraPeriod"]) / 1000
        if base <= 0:
            return None
        ticks = round(length(other or spell) / period) if period else 0
        if e["EffectAura"] == ABSORB:
            return "a", "s", base, per, 1
        if e["EffectAura"] in OVER and ticks:
            kind = OVER[e["EffectAura"]]
            return (kind, "o", base * ticks, 0, 1) if letter == "o" else (kind, "s", base, per, ticks)
        if e["Effect"] in DIRECT and letter != "o":
            times = 1
            if other:
                # Cast by an aura of ours every so often, or by an area on the ground.
                own = [x for x in effects[spell].values() if x["EffectAura"] in TRIGGER and float(x["EffectAuraPeriod"]) > 0]
                if own:
                    times = round(length(spell) / (float(own[0]["EffectAuraPeriod"]) / 1000))
            return DIRECT[e["Effect"]], "s", base, per, times
        return None

    rows, skipped = {}, collections.Counter()
    for s in spells:
        toks = ranges(text[s], tokens(text.get(s) or ""))
        found, bad = {}, None
        for i, t in enumerate(toks, 1):
            if t[0] == "unsure" and not found:
                break
            if t[0] == "ref":
                a = amount(s, t)
                if a:
                    found.setdefault(a[1], (a[0], i, a[2], a[3], a[4], 0))
                    if a[0] != next(iter(found.values()))[0]:
                        bad = "heals and hurts"
            elif t[0] == "expr":
                refs = re.findall(r"\$(\d*)([mMs])(\d)", t[1])
                hit = [a for a in (amount(s, ("ref", r[0], r[1].lower(), int(r[2]))) for r in refs) if a]
                if hit and not found.get("s" if "*" not in t[1] else "?"):
                    # Only plain sums: a number of hits, or a talent's factor.
                    plain = re.sub(r"\$<(frostdamage|mult)>|\$\d*[mMs]\d\$?|\$d|[\d.*]|\s", "", t[1])
                    if plain or len(refs) != 1 or "/" in t[1]:
                        bad = "a formula of its own"
                        break
                    hits = re.search(r"(?:^|\*)(\d+)(?:\*|$)", re.sub(r"\$\d*[mMs]\d", "", t[1]).replace(" ", ""))
                    if hits or "$d" in t[1]:
                        n = int(hits.group(1)) if hits else round(length(s))
                        found.setdefault("o", (hit[0][0], i, hit[0][2] * n, 0, 1, 1))
                    else:
                        found.setdefault("s", (hit[0][0], i, hit[0][2], hit[0][3], 1, 1))
        if any(e["Effect"] in ("17", "31", "58", "121") for e in effects[s].values()):
            bad = "weapon damage"
        if names.get(s) in NOT_A_CAST:
            bad = "one hit, not one cast"
        if bad or not found:
            skipped[(names.get(s), bad or "no amount in its text")] += 1
            continue
        d, o = found.get("s"), found.get("o")
        lv = levels.get(s, {})
        channel = length(s) if int(misc[s]["Attributes_1"]) & CHANNELED else 0
        num = lambda v: re.sub(r"\.?0+$", "", "%.2f" % v) or "0"
        rows[int(s)] = "%s=%s" % (s, ",".join([
            (d or o)[0], str(d[1] if d else 0), num(d[2] if d else 0), num(d[3] if d else 0), str(d[4] if d else 1),
            str(o[1] if o else 0), num(o[2] if o else 0), lv.get("BaseLevel", "1"), lv.get("MaxLevel", "0"), num(channel),
            str(max(x[5] for x in (d, o) if x))]))

    lines, line = [], ""
    for i in sorted(rows):
        if len(line) + len(rows[i]) > 118:
            lines.append(line)
            line = ""
        line += rows[i] + ";"
    lines.append(line)
    with open(FILE, encoding="utf-8") as f:
        src = f.read()
    block = "-- BEGIN SPELLS (build %s)\nSPELL_ROWS = [[\n%s\n]]\n-- END SPELLS" % (build, "\n".join(lines))
    new, n = re.subn(r"-- BEGIN SPELLS.*?-- END SPELLS", lambda _: block, src, flags=re.S)
    if n != 1:
        sys.exit("no BEGIN SPELLS / END SPELLS lines in " + FILE)
    with open(FILE, "w", encoding="utf-8") as f:
        f.write(new)
    print(len(rows), "spells written. Left out:")
    for (name, why), n in sorted(skipped.items(), key=lambda x: (x[0][1], str(x[0][0]))):
        print("  %-28s %2d  %s" % (name, n, why))


if __name__ == "__main__":
    main()
