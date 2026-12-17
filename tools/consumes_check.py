#!/usr/bin/env python3
"""Weekly check of the raid consumables each spec is told to bring in WoW Forever.

Compares the guides and item data behind Modules/Consumes/Data.lua with what
they said last time, and with the kits we ship:

  1. Method's per-spec "Enchants & Consumables" pages: the Consumables tables
     (best option and alternatives, by item ID) and the page's "Last Updated".
  2. RankedBoost's "raid consumables by role" section (text).
  3. Every item in D.ITEMS, plus every item a guide names: its name and
     tooltip text on Wowhead's Forever database (dataEnv=16), so renames and
     changed effects or durations show up.
  4. Drift: items a guide recommends for a spec that the spec's default kit
     doesn't carry (minus tools/consumes_accepted.json, where a deliberate
     "no" is written down with its reason).

Usage (from the repository root):
  python3 tools/consumes_check.py            report only
  python3 tools/consumes_check.py --write    report, then save the new snapshot

The snapshot is tools/consumes_snapshot.json. The report (markdown) goes to
stdout. Exit code: 0 nothing changed and no drift, 1 something to look at,
2 a source couldn't be read (the report says which).

Needs: pip install lupa (to read Data.lua's tables).
"""

import argparse
import difflib
import html
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_LUA = os.path.join(ROOT, "Modules", "Consumes", "Data.lua")
SNAPSHOT = os.path.join(ROOT, "tools", "consumes_snapshot.json")
ACCEPTED = os.path.join(ROOT, "tools", "consumes_accepted.json")

METHOD = "https://www.method.gg/wow-forever/class-guides/%s/enchants-and-consumables"
RANKEDBOOST = "https://rankedboost.com/world-of-warcraft/forever/buffs/consumables/"
TOOLTIP = "https://nether.wowhead.com/tooltip/item/%d?dataEnv=16&locale=0"
UA = "Mozilla/5.0 (compatible; ConvrgeForever consumables check)"

# Method guide slug -> (class, preset key in D.PRESETS)
SPECS = {
    "arms-warrior": ("WARRIOR", "arms"),
    "fury-warrior": ("WARRIOR", "fury"),
    "protection-warrior": ("WARRIOR", "prot"),
    "assassination-rogue": ("ROGUE", "rogue"),
    "combat-rogue": ("ROGUE", "rogue"),
    "subtlety-rogue": ("ROGUE", "rogue"),
    "beast-mastery-hunter": ("HUNTER", "hunter"),
    "marksmanship-hunter": ("HUNTER", "hunter"),
    "survival-hunter": ("HUNTER", "hunter"),
    "balance-druid": ("DRUID", "balance"),
    "feral-dps-druid": ("DRUID", "cat"),
    "feral-tank-druid": ("DRUID", "bear"),
    "restoration-druid": ("DRUID", "resto"),
    "arcane-mage": ("MAGE", "arcane"),
    "fire-mage": ("MAGE", "fire"),
    "frost-mage": ("MAGE", "frost"),
    "affliction-warlock": ("WARLOCK", "warlock"),
    "demonology-warlock": ("WARLOCK", "warlock"),
    "destruction-warlock": ("WARLOCK", "warlock"),
    "discipline-priest": ("PRIEST", "healer"),
    "holy-priest": ("PRIEST", "healer"),
    "shadow-priest": ("PRIEST", "shadow"),
    "elemental-shaman": ("SHAMAN", "ele"),
    "enhancement-shaman": ("SHAMAN", "enh"),
    "restoration-shaman": ("SHAMAN", "resto"),
    "holy-paladin": ("PALADIN", "holy"),
    "protection-paladin": ("PALADIN", "prot"),
    "retribution-paladin": ("PALADIN", "ret"),
}


# ---------------------------------------------------------------------------
# Fetching
# ---------------------------------------------------------------------------
def fetch(url, tries=4):
    """Returns (status, text). status is the HTTP code, or 0 on a network error."""
    last = 0
    for attempt in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=40) as r:
                return r.status, r.read().decode("utf-8", "replace")
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return 404, ""
            last = e.code
        except Exception:
            last = 0
        time.sleep(2 * (attempt + 1))
    return last, ""


def text_of(fragment):
    t = re.sub(r"<br\s*/?>", " ", fragment)
    t = re.sub(r"<[^>]+>", " ", t)
    return re.sub(r"\s+", " ", html.unescape(t)).strip()


# ---------------------------------------------------------------------------
# Method
# ---------------------------------------------------------------------------
def parse_method(page):
    """{ updated, rows: [ { section, type, best: [ids], alt: [ids], text } ], names: {id: name} }"""
    m = re.search(r"Last Updated:\s*</strong>\s*([^<]+)<", page)
    updated = m.group(1).strip() if m else None
    start = page.find('id="consumables"')
    if start < 0:
        return None
    end = page.find("</article>", start)
    body = page[start:end if end > 0 else len(page)]
    rows, names = [], {}
    # Some pages split the tables under h3 headings (type | best | alternative),
    # others have one table (type | effect) right under the h2.
    parts = re.split(r"<h3[^>]*>(.*?)</h3>", body, flags=re.S)
    for i in range(0, len(parts), 2):
        section = text_of(parts[i - 1]) if i else ""
        for tr in re.findall(r"<tr[^>]*>(.*?)</tr>", parts[i], re.S):
            cells = re.findall(r"<td[^>]*>(.*?)</td>", tr, re.S)
            if len(cells) < 2:
                continue
            kind = text_of(cells[0])
            if kind.lower() in ("consumable type", "type", "consumable") or not re.search(r"item=\d", tr):
                continue  # header row

            def ids(cell):
                out = []
                for iid, nm in re.findall(r"item=(\d+)[^\"]*\"[^>]*>(.*?)</a>", cell, re.S):
                    iid = int(iid)
                    names.setdefault(iid, text_of(nm))
                    if iid not in out:
                        out.append(iid)
                return out

            rows.append({
                "section": section,
                "type": kind,
                "best": ids(cells[1]),
                "alt": [x for c in cells[2:] for x in ids(c)],
                "text": " | ".join(text_of(c) for c in cells[1:]),
            })
    if not rows:
        rows = parse_method_blocks(body, names)
    return {"updated": updated, "rows": rows, "names": {str(k): v for k, v in names.items()}}


def parse_method_blocks(body, names):
    """Pages without tables: a heading (h3, or a short paragraph ending in ':')
    over a list or prose. One row per heading; every linked item counts as a pick
    (these pages don't split best from alternative; the text keeps their notes)."""
    rows, cur = [], None
    for tag, inner in re.findall(r"<(h3|p|li)[^>]*>(.*?)</\1>", body, re.S):
        t = text_of(inner)
        links = re.findall(r"item=(\d+)[^\"]*\"[^>]*>(.*?)</a>", inner, re.S)
        if tag == "h3" or (not links and t.endswith(":") and len(t) < 60):
            cur = {"section": "", "type": t.rstrip(":").strip(), "best": [], "alt": [], "text": ""}
            rows.append(cur)
            continue
        if not links:
            continue
        if cur is None:
            cur = {"section": "", "type": "", "best": [], "alt": [], "text": ""}
            rows.append(cur)
        for iid, nm in links:
            iid = int(iid)
            names.setdefault(iid, text_of(nm))
            if iid not in cur["best"]:
                cur["best"].append(iid)
        cur["text"] = (cur["text"] + " | " + t) if cur["text"] else t
    return [r for r in rows if r["best"]]


# ---------------------------------------------------------------------------
# RankedBoost
# ---------------------------------------------------------------------------
def parse_rankedboost(page):
    """The "raid consumables by role" section as a list of text lines (one per block)."""
    a = page.find("raid consumables by role")
    if a < 0:
        return None
    a = page.rfind("<h", 0, a)
    b = page.find("leveling consumables", a)
    b = page.rfind("<h", a, b) if b > 0 else len(page)
    blocks = re.split(r"</?(?:h[1-6]|p|li|tr|div)[^>]*>", page[a:b])
    lines = [text_of(x) for x in blocks]
    return [ln for ln in lines if ln]


# ---------------------------------------------------------------------------
# Data.lua
# ---------------------------------------------------------------------------
def load_data():
    from lupa import LuaRuntime

    lua = LuaRuntime(unpack_returned_tuples=True)
    src = open(DATA_LUA, encoding="utf-8").read()
    cf = lua.table()
    lua.execute("function __load(src, cf) local f = assert(loadstring and loadstring(src) or load(src)); f('ConvrgeForever', cf) end")
    lua.globals().__load(src, cf)
    D = cf.CONSUMES
    items = {int(k) for k in D.ITEMS.keys()}
    # Item names from the comments in D.ITEMS (what we think each ID is)
    comment = {}
    for iid, nm in re.findall(r"^\s*\[(\d+)\]\s*=\s*\{[^\n]*?\},?\s*--\s*([^\n(]+)", src, re.M):
        comment[int(iid)] = nm.strip()
    presets = {}   # (class, key) -> [ [itemID, ...] per kit entry, alternatives in order ]
    for cls, lst in D.PRESETS.items():
        for _, p in lst.items():
            presets[(cls, p["key"])] = [[int(i) for _, i in e["ids"].items()] for _, e in p["items"].items()]
    return items, comment, presets


# ---------------------------------------------------------------------------
# Item tooltips
# ---------------------------------------------------------------------------
def tooltip(iid):
    status, body = fetch(TOOLTIP % iid)
    if status == 404:
        return {"missing": True}
    if status != 200:
        return None
    try:
        d = json.loads(body)
    except ValueError:
        return None
    tip = text_of(d.get("tooltip", ""))
    tip = re.sub(r"Sell Price:.*$", "", tip).strip()  # vendor price isn't interesting
    return {"name": d.get("name"), "tip": tip}


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", action="store_true", help="save the new snapshot")
    ap.add_argument("--no-items", action="store_true", help="skip the item tooltip check (faster)")
    args = ap.parse_args()

    old = {}
    if os.path.exists(SNAPSHOT):
        old = json.load(open(SNAPSHOT, encoding="utf-8"))
    accepted = {}
    if os.path.exists(ACCEPTED):
        accepted = json.load(open(ACCEPTED, encoding="utf-8"))

    items, comment, presets = load_data()
    new = {"method": {}, "rankedboost": None, "items": {}}
    failed = []
    out = []
    changed = False

    # 1. Method
    for slug in SPECS:
        status, page = fetch(METHOD % slug)
        parsed = parse_method(page) if status == 200 else None
        if not parsed:
            failed.append("Method %s (HTTP %s)" % (slug, status))
            if slug in old.get("method", {}):
                new["method"][slug] = old["method"][slug]  # keep last good copy
            continue
        new["method"][slug] = parsed
        time.sleep(0.5)

    # 2. RankedBoost
    status, page = fetch(RANKEDBOOST)
    rb = parse_rankedboost(page) if status == 200 else None
    if rb is None:
        failed.append("RankedBoost (HTTP %s)" % status)
        rb = old.get("rankedboost")
    new["rankedboost"] = rb

    # 3. Items: ours plus every one a guide names
    guide_ids = set()
    names = {}
    for g in new["method"].values():
        for r in g["rows"]:
            guide_ids.update(r["best"] + r["alt"])
        names.update({int(k): v for k, v in g["names"].items()})
    if not args.no_items:
        for iid in sorted(items | guide_ids):
            t = tooltip(iid)
            if t is None:
                failed.append("Wowhead tooltip for item %d" % iid)
                if str(iid) in old.get("items", {}):
                    new["items"][str(iid)] = old["items"][str(iid)]
                continue
            new["items"][str(iid)] = t
            time.sleep(0.2)
    else:
        new["items"] = old.get("items", {})

    def nm(iid):
        t = new["items"].get(str(iid)) or {}
        return t.get("name") or names.get(iid) or comment.get(iid) or "?"

    out.append("# Raid consumables weekly check\n")
    if failed:
        out.append("## Sources that couldn't be read\n")
        out += ["- %s" % f for f in failed]
        out.append("")

    # Guide changes since the last snapshot
    sec = []
    for slug, g in new["method"].items():
        o = old.get("method", {}).get(slug)
        if not o:
            if old:
                sec.append("### %s (new page)\n" % slug)
            continue
        if o["rows"] == g["rows"]:
            continue
        sec.append("### [%s](%s) (updated %s, was %s)\n" % (slug, METHOD % slug, g["updated"], o["updated"]))
        ok = {(r["section"], r["type"]): r for r in o["rows"]}
        nk = {(r["section"], r["type"]): r for r in g["rows"]}
        for k in list(ok) + [k for k in nk if k not in ok]:
            a, b = ok.get(k), nk.get(k)
            if a == b:
                continue
            if not b:
                sec.append("- **%s / %s** removed (was: %s)" % (k[0], k[1], a["text"]))
            elif not a:
                sec.append("- **%s / %s** added: %s" % (k[0], k[1], b["text"]))
            else:
                sec.append("- **%s / %s**: %s → %s" % (k[0], k[1], a["text"], b["text"]))
        sec.append("")
    if sec:
        changed = True
        out.append("## Method guides changed\n")
        out += sec

    if old and old.get("rankedboost") and rb and old["rankedboost"] != rb:
        changed = True
        out.append("## RankedBoost role lists changed ([page](%s))\n" % RANKEDBOOST)
        out.append("```diff")
        out += [ln for ln in difflib.unified_diff(old["rankedboost"], rb, lineterm="", n=1)][2:]
        out.append("```\n")

    # Item renames and changed tooltips
    sec = []
    for iid in sorted(items):
        t = new["items"].get(str(iid))
        if not t:
            continue
        if t.get("missing"):
            sec.append("- **%d** (%s): no longer on Wowhead's Forever database" % (iid, comment.get(iid, "?")))
            continue
        want = comment.get(iid)
        if want and t["name"] and want.lower() not in t["name"].lower() and t["name"].lower() not in want.lower():
            sec.append("- **%d**: Data.lua says *%s*, Forever's name is *%s*" % (iid, want, t["name"]))
    for iid in sorted(int(k) for k in new["items"]):
        a, b = old.get("items", {}).get(str(iid)), new["items"][str(iid)]
        if a and a != b and not a.get("missing") and not b.get("missing"):
            sec.append("- **%d** %s tooltip changed:\n  - was: %s\n  - now: %s" % (iid, nm(iid), a["tip"], b["tip"]))
    if sec:
        changed = True
        out.append("## Item data\n")
        out += sec
        out.append("")

    # Drift: guide picks a kit doesn't carry
    sec = []
    for slug, g in new["method"].items():
        cls, key = SPECS[slug]
        entries = presets.get((cls, key), [])
        have = {i for e in entries for i in e}
        ok = {int(x) for x in accepted.get("%s/%s" % (cls, key), {})}
        best = [i for r in g["rows"] for i in r["best"] if i not in have and i not in ok]
        alt = [i for r in g["rows"] for i in r["alt"] if i not in have and i not in ok]
        # A table that splits best from alternative, where the kit's first
        # choice is one of the alternatives (Method swapped its picks around)
        order = []
        for r in g["rows"]:
            if not r["alt"] or not r["best"]:
                continue
            for e in entries:
                if e[0] in r["alt"] and e[0] not in r["best"] and any(b in e for b in r["best"]) \
                        and str(e[0]) not in accepted.get("%s/%s" % (cls, key), {}):
                    order.append("%s: kit's first pick is %s, Method's best is %s" % (
                        r["type"], nm(e[0]), " or ".join(nm(b) for b in r["best"])))
        if not best and not alt and not order:
            continue
        line = "- **%s/%s** ([%s](%s))" % (cls, key, slug, METHOD % slug)
        for o in dict.fromkeys(order):
            line += "\n  - order: " + o
        if best:
            line += "\n  - best pick not in the kit: " + ", ".join(
                "%s (%d%s)" % (nm(i), i, "" if i in items else ", not in D.ITEMS") for i in dict.fromkeys(best))
        if alt:
            line += "\n  - alternative not in the kit: " + ", ".join(
                "%s (%d%s)" % (nm(i), i, "" if i in items else ", not in D.ITEMS") for i in dict.fromkeys(alt))
        sec.append(line)
    if sec:
        out.append("## Kits that differ from Method\n")
        out.append("Not every difference is a mistake: when a kit leaves a pick out on purpose, add it to "
                   "`tools/consumes_accepted.json` (`\"CLASS/key\": { \"itemID\": \"reason\" }`).\n")
        out += sec
        out.append("")
        changed = changed or any("best pick" in s or "order:" in s for s in sec)

    if not changed and not failed:
        out.append("Nothing changed since the last check, and every kit carries Method's best picks.")
    print("\n".join(out))

    if args.write:
        with open(SNAPSHOT, "w", encoding="utf-8") as f:
            json.dump(new, f, indent=1, sort_keys=True, ensure_ascii=False)
            f.write("\n")

    if failed and not new["method"]:
        return 2
    return 1 if (changed or failed) else 0


if __name__ == "__main__":
    sys.exit(main())
