"""Rebuild Modules/Training/SkillData.lua: weapon skills and the books that teach demons.

    PLACES_CACHE=<folder> python3 tools/training_skills.py [build]

From WoW Forever's own tables (wago.tools): which class and race can use which weapon skill
(SkillRaceClassInfo), the spell that stands for it (SkillLineAbility), and every book that
teaches a demon something: its ability, rank, level and price (ItemSparse, the item's spell,
the spell it teaches, and the demon's skill line that spell is in).

The tables don't say who teaches or sells. Those IDs come from CMaNGOS' public Classic
database (npc_trainer, npc_vendor), with what a weapon master asks for it. Each one's name and
position is read from Wowhead's WoW Forever database; whoever it doesn't know there is left out.
So what a weapon master teaches and what it costs is Classic's: Skills.lua says so, and writes
down what each really teaches when you talk to one. $PLACES_CACHE is shared with map_places.py.
"""
import collections, html, os, sys
import map_places as P

BUILD = "1.60.1.71619"
TARGET = os.path.join(os.path.dirname(P.HERE), "Modules", "Training", "SkillData.lua")
DEFENSE, UNARMED, FERAL = "95", "162", "3014"
DUAL = "118"        # Dual Wield has no ranks and comes from class trainers, so it's left out
DEMONS = {"188": "Imp", "204": "Voidwalker", "205": "Succubus", "189": "Felhunter"}     # a demon's skill line, and how its books call it
LEARN, STARTS_WITH = "36", "2"      # a spell's effect; how a skill line's spell is got
RACE_BITS = 32


def person(npc, maps, side):
    d = P.tip("npc", npc[0])
    zone, pts = P.points(d)
    ui = maps.zone(zone)
    if not (d and pts and ui):
        print("left out, not in WoW Forever or no position:", npc[0], npc[1], file=sys.stderr)
        return None
    x, y = P.middle(pts)
    return [npc[0], side(npc[9]), ui, "%d" % round(x * 10), "%d" % round(y * 10), html.unescape(d["name"])]


def lines(rows):
    for r in rows:
        assert not any(c in "".join(r) for c in "~;]"), r
    return ";".join("~".join(r) for r in rows)


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else BUILD
    os.makedirs(P.CACHE, exist_ok=True)
    maps = P.Maps(build)
    enemy = {r["ID"]: int(r["EnemyGroup"]) for r in P.table("FactionTemplate", build)}
    side = lambda faction: {0: "B", 4: "A", 2: "H"}[enemy.get(faction, 0) & 6]
    old = P.classic({"creature_template", "npc_trainer", "npc_vendor", "spell_template"})
    people = {r[0]: r for r in old["creature_template"]}
    spell = {r["ID"]: r for r in P.table("Spell", build)}
    names = {r["ID"]: r["Name_lang"] for r in P.table("SpellName", build)}
    skill = {r["ID"]: r["DisplayName_lang"] for r in P.table("SkillLine", build) if r["CategoryID"] == "6"}
    abilities = P.table("SkillLineAbility", build)

    # Weapon skills. A skill's own spell is the one named most like it that isn't an attack.
    stands = {}
    taught = {r[1] for r in old["npc_trainer"]}
    teaches = {r[0]: r[109] for r in old["spell_template"] if r[0] in taught and r[61] == LEARN}
    for r in abilities:
        if r["SkillLine"] in skill and r["Spell"] in teaches.values() and r["SkillLine"] != DEFENSE:
            stands[r["SkillLine"]] = r["Spell"]
    stands["228"] = "5009"      # wands: nobody teaches them
    line = {v: k for k, v in stands.items()}
    masters, cost = [], {}
    for npc in people.values():
        if npc[2] != "Weapon Master":
            continue
        has = []
        for r in old["npc_trainer"]:
            if r[0] == npc[0] and teaches.get(r[1]) in line:
                k = line[teaches[r[1]]]
                has.append(k)
                assert cost.setdefault(k, (r[2], r[5])) == (r[2], r[5]), r
        who = has and person(npc, maps, side)
        if who:
            masters.append(who + [",".join(sorted(has, key=int))])
    order = sorted((k for k in skill if k != DUAL and k in stands or k in (DEFENSE, UNARMED, FERAL)), key=lambda k: skill[k])
    skills = [[k, stands.get(k, ""), *cost.get(k, ("", "")), skill[k]] for k in order]
    rules = []
    for r in P.table("SkillRaceClassInfo", build):
        if r["SkillID"] in order:
            mask = [str(int(r[c]) % 2 ** RACE_BITS) for c in ("ClassMask", "RaceMasks_0", "RaceMasks_1")]
            rules.append([r["SkillID"], *mask, r["Availability"], r["MinLevel"]])
    rules.sort(key=lambda r: [int(c) for c in r])
    # How a race's number becomes its place in those masks, where it isn't the number less one.
    bits = {int(r["ID"]): int(r["PlayableRaceBit"]) for r in P.table("ChrRaces", build)}
    odd = {k: v for k, v in bits.items() if v >= RACE_BITS}

    # Books for demons.
    owner = {r["Spell"]: r["SkillLine"] for r in abilities if r["SkillLine"] in DEMONS}
    starts = sorted({(r["SkillLine"], r["Spell"]) for r in abilities if r["SkillLine"] in DEMONS and r["AcquireMethod"] == STARTS_WITH
                     and "DND" not in names[r["Spell"]] and "Scaling" not in names[r["Spell"]]})
    effect = {r["ID"]: r["SpellID"] for r in P.table("ItemEffect", build)}
    use = collections.defaultdict(list)
    for r in P.table("ItemXItemEffect", build):
        if r["ItemEffectID"] in effect:
            use[r["ItemID"]].append(effect[r["ItemEffectID"]])
    learn = {r["SpellID"]: r["EffectTriggerSpell"] for r in P.table("SpellEffect", build) if r["Effect"] == LEARN}
    sells = collections.defaultdict(set)
    for r in old["npc_vendor"]:
        sells[r[1]].add(r[0])
    books = []
    for r in P.table("ItemSparse", build):
        for s in use[r["ID"]]:
            what = learn.get(s)
            if what in owner:
                demon = owner[what]
                assert ("Teaches " + DEMONS[demon]) in spell[s]["Description_lang"], spell[s]
                rank = spell[what]["NameSubtext_lang"] if what in spell else ""
                rank = rank or spell[s]["NameSubtext_lang"]
                books.append([r["ID"], what, demon, r["RequiredLevel"], r["BuyPrice"], names[what], rank.replace("Rank ", "")])
    sellers = {}
    for npc in sorted(set().union(*(sells[b[0]] for b in books)), key=int):
        who = person(people[npc], maps, side)
        if who:
            sellers[npc] = who
    index = {n: i for i, n in enumerate(sellers)}
    books = [b[:5] + [str(sum(1 << index[n] for n in sells[b[0]] if n in index))] + b[5:] for b in books]
    for b in books:
        if b[5] == "0":
            print("sold by nobody known:", b, file=sys.stderr)
    books.sort(key=lambda b: (list(DEMONS).index(b[2]), b[6], int(b[3])))

    out = ["-- Weapon skills and the books that teach demons. Written by tools/training_skills.py, which says where",
           f"-- it's all from (tables of build {build}); don't edit it by hand. Skills.lua takes it apart when it's first needed.",
           "-- Rows are split by ; and cells by ~. Positions are in tenths of a percent, side is A, H or B for both.", "",
           "local _, CF = ...", "local D = {}", "CF.SKILLDATA = D", "",
           "-- skill line~the spell that stands for it~what a weapon master asks~from level (both as in Classic)~name",
           "D.SKILLS = [[" + lines(skills) + "]]", "",
           "-- skill line~classes~races~more races (masks)~1 = known from the start, 0 = can be learned~from level",
           "D.RULES = [[" + lines(rules) + "]]",
           "D.RACE_BIT = { " + ", ".join(f"[{k}] = {v}" for k, v in sorted(odd.items())) + " }     -- others: the race's number less one", "",
           "-- NPC~side~map~x~y~name~skill lines taught in Classic", "D.MASTERS = [[" + lines(sorted(masters, key=lambda m: int(m[0]))) + "]]", "",
           "-- item~spell it teaches~demon's skill line~level~price~who sells it (a bit for each row of SELLERS, as in Classic)~ability~rank",
           "D.BOOKS = [[" + lines(books) + "]]", "", "-- NPC~side~map~x~y~name", "D.SELLERS = [[" + lines(sellers.values()) + "]]", "",
           "-- What each demon can do without a book: how we know which one is out.",
           "D.STARTS = { " + ", ".join(f"[{s}] = {d}" for d, s in starts) + " }", ""]
    with open(TARGET, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    print(len(skills), "skills,", len(rules), "rules,", len(masters), "weapon masters,", len(books), "books,", len(sellers), "sellers")


if __name__ == "__main__":
    main()
