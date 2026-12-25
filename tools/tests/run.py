"""Checks for ConvrgeForever, outside the game.

    pip install lupa && python3 tools/tests/run.py

Loads the whole addon in .toc order against stub.lua, logs in as a few classes,
opens every page, then runs each tools/tests/test_*.lua in a fresh client. Also
checks every .lua file compiles as Lua 5.1 and that the text rules hold. Exits 1
on any failure. This can't tell whether something works in the real game, only
that it loads, draws and does what its test says.
"""
import base64, glob, os, re, subprocess, sys

import lupa.lua51 as lupa

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
failures = []


def read(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()


def toc_files():
    return [l.strip().replace("\\", "/") for l in read("ConvrgeForever.toc").splitlines()
            if l.strip() and not l.startswith("#")]


def client(cls="SHAMAN", before=""):
    """A fresh stubbed client with the addon's files loaded (not logged in yet)."""
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    lua.execute(f'T_CLASS = "{cls}"')
    lua.execute(read("tools/tests/stub.lua"))
    lua.execute(before)
    lua.execute("CF_NS = {}")
    load = lua.eval("""function(src, name)
        local f, e = loadstring(src, "@" .. name)
        if not f then T.errors[#T.errors + 1] = e return end
        T.try("loading " .. name, f, "ConvrgeForever", CF_NS)
    end""")
    for f in toc_files():
        load(read(f), f)
    return lua


def problems(lua):
    return list(lua.eval("T.errors").values())


def check(name, errors):
    print(("ok    " if not errors else "FAIL  ") + name)
    for e in errors:
        print("      " + str(e).replace("\n", "\n      "))
    if errors:
        failures.append(name)


def syntax():
    lua, bad = lupa.LuaRuntime(), []
    comp = lua.eval("function(s, n) local f, e = loadstring(s, n) return e end")
    for f in subprocess.check_output(["git", "ls-files", "-co", "--exclude-standard", "*.lua"], cwd=ROOT, text=True).splitlines():
        if os.path.exists(os.path.join(ROOT, f)):
            e = comp(read(f), "@" + f)
            if e:
                bad.append(e)
    check("every .lua file compiles", bad)
    missing = [f for f in toc_files() if not os.path.exists(os.path.join(ROOT, f))]
    check("every file in the .toc exists", missing)


def words():
    """Names that must not appear anywhere in the repository (kept encoded here)."""
    banned = [base64.b64decode(w).decode() for w in ("bmFvd2g=",)]
    bad = []
    for f in subprocess.check_output(["git", "ls-files", "-co", "--exclude-standard"], cwd=ROOT, text=True).splitlines():
        path = os.path.join(ROOT, f)
        if not os.path.exists(path):
            continue
        with open(path, "rb") as h:
            text = h.read().decode("utf-8", "ignore").lower()
        for w in banned:
            if w in f.lower() or w in text:
                bad.append(f)
    check("no other all-in-one addon is named", bad)


OPEN_ALL = """
    T.fire("ADDON_LOADED", "ConvrgeForever")
    T.fire("PLAYER_LOGIN")
    T.fire("PLAYER_ENTERING_WORLD", true, false)
    T.run(12)
    T.try("open", CF_NS.ToggleUI)
    PAGES = 0
    local function page(key, p) PAGES = PAGES + 1; T.try("page " .. key .. "/" .. p, CF_NS.Open, key, p) end
    page("home", "home")
    for _, key in ipairs(CF_NS.moduleOrder) do
        for _, p in ipairs(CF_NS.modules[key].pages or {}) do page(key, p.key) end
    end
    for _, p in ipairs(CF_NS.generalPages or { { key = "general" } }) do page("general", p.key) end
    T.run(3)
"""


def smoke():
    for cls in ("SHAMAN", "HUNTER", "WARRIOR"):
        lua = client(cls)
        lua.execute(OPEN_ALL)
        check(f"{cls.lower()}: loads, logs in, opens {lua.eval('PAGES')} pages", problems(lua))
    lua = client(before="ConvrgeForeverDB = { modules = { controller = true } }")
    lua.execute(OPEN_ALL)
    lua.execute("""T.combat = true; T.fire("PLAYER_REGEN_DISABLED"); T.run(3)
        T.combat = false; T.fire("PLAYER_REGEN_ENABLED"); T.run(3); T.fire("PLAYER_LOGOUT")""")
    check("in and out of combat, logout", problems(lua))


def tests():
    for path in sorted(glob.glob(os.path.join(HERE, "test_*.lua"))):
        src = open(path, encoding="utf-8").read()
        m = re.search(r"^%-%- before: (.*)$".replace("%", ""), src, re.M)
        lua = client(before=m.group(1) if m else "")
        lua.eval("function(src, n) T.try(n, assert(loadstring(src, '@' .. n))) end")(src, os.path.basename(path))
        check(os.path.basename(path), problems(lua))


syntax()
words()
smoke()
tests()
print(f"\n{len(failures)} failed" if failures else "\nall passed")
sys.exit(1 if failures else 0)
