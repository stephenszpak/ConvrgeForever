"""What players saw drop recipes in WoW Forever: MetaBot.gg's counts, which its item and NPC pages show as "Player reports"
(items looted out of corpses looted, from at least two players). tools/recipe_drops.py uses it; by itself it only fills
the cache:

    RECIPES_CACHE=<folder> python3 tools/recipe_reports.py

Its boxes of Classic's drops aren't read. Three pages at a time; the folder keeps what they said.
"""
import concurrent.futures, html, json, os, re, sys, time, urllib.error

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import recipes as R

SITE = "https://metabot.gg/en/wow-forever/"
DATA = os.path.join(R.ROOT, "Modules", "Journal", "DungeonData.lua")


def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower().replace("'", "")).strip("-")


def page(kind, name):
    """What we need of a page, as text with | between its pieces and a link before what it's on; "" when there's none."""
    path = os.path.join(R.CACHE, "metabot", f"{kind}_{name}.txt")
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            return f.read()
    for attempt in range(4):
        try:
            text = R.get(SITE + kind + "/" + name).decode("utf-8", "replace")
            break
        except urllib.error.HTTPError as e:
            if e.code in (404, 410):
                text = ""
                break
            if e.code in (401, 403):
                sys.exit(f"the site refused ({e.code}): stopping")
        except Exception:
            pass
        time.sleep(3 + 5 * attempt)
    else:
        sys.exit(f"no answer for {name}: stopping, run it again later")
    text = re.sub(r"<(script|style)\b.*?</\1>", " ", text, flags=re.S)
    text = re.sub(r'<a\b[^>]*href="/en/wow-forever/((?:items|npcs)/[^"#?]+)"[^>]*>', r"|@\1|", text)
    text = re.sub(r"(\|\s*)+", "|", re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "|", text))))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    return text


def pages(kind, names):
    names = list(dict.fromkeys(names))
    with concurrent.futures.ThreadPoolExecutor(3) as ex:
        return dict(zip(names, ex.map(lambda n: page(kind, n), names)))


def new_recipes():
    """{ slug: item } of the recipes that are new in WoW Forever."""
    out = {}
    for r in R.table("Item"):
        if r["ClassID"] == "9" and int(r["ID"]) > 200000:
            d = R.tip("item", r["ID"])
            if d.get("name") and re.search(r"Requires [A-Z][\w ]+ \(\d+\)", R.plain(d)):
                out[slug(html.unescape(d["name"]))] = r["ID"]
    return out


ROW = re.compile(r"\|(?:@npcs/[^|]+\|)?([^|@]+)(?:\|(?:Elite|Boss|Rare[^|]*))*\|level [^|]+\|([^|]+)\|([\d.]+)%\|Players: (\d+)")


def seen():
    """{ (who, where): { item, ... } }: who dropped which new recipes. An item's page names ten at most, so the pages of
    those it leads to and of every boss whose ID is known are read too."""
    new = new_recipes()
    out, links = {}, {}
    for name, text in pages("items", new).items():
        at = text.find("|Dropped by|NPC|")
        if at < 0 or "Player reports" not in text:
            continue
        for who, where, _, _ in ROW.findall(text, at):
            out.setdefault((who, where), set()).add(new[name])
        for link, who in re.findall(r"@npcs/([^|]+)\|([^|]+)\|", text[at:]):
            links[who] = link
    with open(DATA, encoding="utf-8") as f:
        for name, npc in re.findall(r"[\[;]([^\[\]:;]+):\d*:(\d+)", f.read()):
            links.setdefault(name, slug(name) + "-" + npc)
    of = {}
    for (who, where) in out:
        of.setdefault(who, where)
    texts = pages("npcs", [links[w] for w in links if w in of])
    for who, where in of.items():
        for item in re.findall(r"@items/([^|]+)\|[^|]+\|[\d.]+%", texts.get(links.get(who), "")):
            if item in new:
                out[who, where].add(new[item])
    return out


if __name__ == "__main__":
    items = pages("items", new_recipes())
    print(len(items), "items,", sum(not t for t in items.values()), "without a page,", sum("Player reports" in t for t in items.values()), "reported")
