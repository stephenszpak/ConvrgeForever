"""Draws what the addon would put on the screen, as a picture: there's no game client here.

    pip install lupa pillow
    python3 tools/preview.py scene.lua out.png [--frame NAME] [--scale 2] [--class PALADIN] [--art FOLDER]

The scene is Lua that runs after login in the test client (tools/tests/stub.lua); CF is the addon. preview.lua
lays the frames out by their anchors like the game does. A first line `-- before: <lua>` sets saved variables.
--frame keeps only that global frame's surroundings. Our fonts are the real ones, the game's are stand-ins, and its textures are grey unless
--art has them as <file ID>.blp or .png. It shows layout, sizes and colors, not whether the client agrees.
"""
import argparse, functools, os, re, sys

import lupa.lua51 as lupa
from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
FONTS = [("/usr/share/fonts/opentype/inter/Inter-Medium.otf", "/usr/share/fonts/opentype/inter/Inter-Bold.otf"),
         ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf")]
FONT = next(f for f in FONTS if os.path.exists(f[0]))
SHRINK = 0.92      # about as wide as the game's fonts at the same size
CODE = re.compile(r"\|c(%s)|(\|r)|\|T([^|]*)\|t|\|A([^|]*)\|a|(\n)" % "[0-9a-fA-F]{8}")


@functools.lru_cache(None)
def font(px, bold):
    """bold: True, False, or one of our own files in Media, which is drawn as it is."""
    if isinstance(bold, str):
        return ImageFont.truetype(os.path.join(ROOT, "Media", bold), max(1, px))
    return ImageFont.truetype(FONT[1 if bold else 0], max(1, px))


def shrink(bold):
    return 1 if isinstance(bold, str) else SHRINK


def pieces(text):
    """(text, color) runs; "\n" and icons (None, size, file) come as they are."""
    color, at, out = None, 0, []
    for m in CODE.finditer(text):
        if m.start() > at:
            out.append((text[at:m.start()], color))
        if m.group(1):
            h = m.group(1)[2:]
            color = tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
        elif m.group(2):
            color = None
        elif m.group(3) is not None or m.group(4) is not None:
            p = (m.group(3) or m.group(4)).split(":")
            out.append((None, float(p[1]) if len(p) > 1 and p[1] and float(p[1]) > 0 else 0, p[0]))
        else:
            out.append(("\n", color))
        at = m.end()
    if at < len(text):
        out.append((text[at:], color))
    return out


@functools.lru_cache(None)
def length(text, size, bold):
    return font(100, bold).getlength(text) * size * shrink(bold) / 100


def measure(text, size, bold=False):
    best = w = 0
    for p in pieces(str(text)):
        if p[0] == "\n":
            w = 0
        else:
            w += (p[1] or size) if p[0] is None else length(p[0], size, bold)
        best = max(best, w)
    return best


def lines(text, size, width, bold=False):
    """The text broken into lines of (piece, color) as a wrapping font string would."""
    out, line, w = [], [], 0
    for p in pieces(text):
        if p[0] == "\n":
            out.append(line); line, w = [], 0
            continue
        if p[0] is None:
            line.append(p); w += p[1] or size
            continue
        for word in re.findall(r"\S+\s*|\s+", p[0]):
            n = length(word.rstrip(), size, bold)
            if w + n > width + 0.5 and line:
                out.append(line); line, w = [], 0
            line.append((word, p[1])); w += length(word, size, bold)
    return out + [line]


class Canvas:
    def __init__(self, box, scale, art, background=(74, 58, 46)):
        self.l, self.b, self.r, self.t = box
        self.k, self.art = scale, art
        self.im = Image.new("RGB", (round((self.r - self.l) * scale), round((self.t - self.b) * scale)), background)

    def box(self, d):
        return [round((d["l"] - self.l) * self.k), round((self.t - d["t"]) * self.k), round((d["r"] - self.l) * self.k), round((self.t - d["b"]) * self.k)]

    def paste(self, tile, x, y, clip):
        """An RGBA picture at x, y, cut off at the clip."""
        if clip:
            c = [round((clip[1] - self.l) * self.k), round((self.t - clip[4]) * self.k), round((clip[3] - self.l) * self.k), round((self.t - clip[2]) * self.k)]
            a, b, e, f = max(c[0] - x, 0), max(c[1] - y, 0), min(c[2] - x, tile.width), min(c[3] - y, tile.height)
            if e <= a or f <= b:
                return
            tile, x, y = tile.crop((a, b, e, f)), x + a, y + b
        self.im.paste(tile.convert("RGB"), (x, y), tile.getchannel("A"))

    @functools.lru_cache(None)
    def file(self, name):
        path = name.replace("\\", "/")
        if path.lower().startswith("interface/addons/convrgeforever/"):
            path = os.path.join(ROOT, path[len("interface/addons/convrgeforever/"):])
            for e in ("", ".tga", ".png", ".blp"):
                if os.path.isfile(path + e):
                    return Image.open(path + e).convert("RGBA")
        for e in (".png", ".blp"):
            if self.art and os.path.isfile(os.path.join(self.art, os.path.basename(path) + e)):
                return Image.open(os.path.join(self.art, os.path.basename(path) + e)).convert("RGBA")
        return None

    def texture(self, d, clip):
        x, y, x2, y2 = self.box(d)
        w, h = max(1, x2 - x), max(1, y2 - y)
        if w > 6000 or h > 6000:
            return
        col = lambda s: [float(v) for v in s.split(",")] if s else None
        c, v = col(d["color"]), col(d["vertex"]) or [1, 1, 1, 1]
        white = d["file"].lower().endswith("white8x8")
        if c or white:
            c = [a * b for a, b in zip(c or [1, 1, 1, 1], v)]
            tile = Image.new("RGBA", (w, h), tuple(round(255 * max(0, min(1, n))) for n in c))
        else:
            if not d["file"] and not d["atlas"]:
                return
            src = self.file(d["file"]) if d["file"] else None
            if src is None:
                tile = Image.new("RGBA", (w, h), (96, 96, 104, 255) if d["file"] else (0, 0, 0, 0))
                ImageDraw.Draw(tile).line((0, 0, w, h), fill=(130, 130, 140, 255))
            else:
                if d["coord"]:
                    a, b, t, u = [float(n) for n in d["coord"].split(",")]
                    part = src.crop((round(min(a, b) * src.width), round(min(t, u) * src.height), round(max(a, b) * src.width), round(max(t, u) * src.height)))
                    if a > b: part = part.transpose(Image.FLIP_LEFT_RIGHT)
                    if t > u: part = part.transpose(Image.FLIP_TOP_BOTTOM)
                    src = part
                tile = src.resize((w, h), Image.LANCZOS)
                if d["turn"]:
                    tile = tile.rotate(d["turn"] * 57.2958, Image.BICUBIC)
                if d["grey"]:
                    a = tile.getchannel("A"); tile = tile.convert("L").convert("RGBA"); tile.putalpha(a)
                tint = Image.new("RGBA", (w, h), tuple(round(255 * max(0, min(1, n))) for n in v))
                tile = ImageChops.multiply(tile, tint)
        if d["way"]:
            a, b = col(d["from"]), col(d["to"])
            across = d["way"] == "HORIZONTAL"
            n = w if across else h
            ramp = Image.new("RGBA", (n, 1) if across else (1, n))
            for i in range(n):
                k = i / max(1, n - 1)
                if not across: k = 1 - k
                ramp.putpixel((i, 0) if across else (0, i), tuple(round(255 * max(0, min(1, p + (q - p) * k))) for p, q in zip(a, b)))
            tile = ImageChops.multiply(tile, ramp.resize((w, h)))
        if d["mask"]:
            m = Image.new("L", (w * 4, h * 4)); ImageDraw.Draw(m).ellipse((0, 0, w * 4, h * 4), fill=255)
            tile.putalpha(ImageChops.multiply(tile.getchannel("A"), m.resize((w, h), Image.LANCZOS)))
        if d["alpha"] < 1:
            tile.putalpha(tile.getchannel("A").point(lambda n: round(n * d["alpha"])))
        self.paste(tile, x, y, clip)

    def line(self, d, clip):
        k, up = self.k, 4
        pad = d["thick"] * k + 2
        x0, y0 = (d["l"] - self.l) * k - pad, (self.t - d["t"]) * k - pad
        w, h = round((d["r"] - d["l"]) * k + 2 * pad), round((d["t"] - d["b"]) * k + 2 * pad)
        at = lambda x, y: (((x - self.l) * k - round(x0)) * up, ((self.t - y) * k - round(y0)) * up)
        big = Image.new("L", (w * up, h * up))
        c = [float(v) for v in d["color"].split(",")]
        ImageDraw.Draw(big).line((*at(d["x1"], d["y1"]), *at(d["x2"], d["y2"])), fill=round(255 * c[3] * d["alpha"]), width=max(1, round(d["thick"] * k * up)))
        tile = Image.new("RGBA", (w, h), tuple(round(255 * v) for v in c[:3]) + (255,))
        tile.putalpha(big.resize((w, h), Image.LANCZOS))
        self.paste(tile, round(x0), round(y0), clip)

    def backdrop(self, d, clip):
        x, y, x2, y2 = self.box(d)
        w, h = max(1, x2 - x), max(1, y2 - y)
        tile = Image.new("RGBA", (w, h))
        draw = ImageDraw.Draw(tile)
        px = lambda s: tuple(round(255 * max(0, min(1, float(n)))) for n in s.split(","))
        if d["bg"]:
            draw.rectangle((0, 0, w, h), fill=px(d["bg"]))
        if d["edge"]:
            for i in range(max(1, round(self.k))):
                draw.rectangle((i, i, w - 1 - i, h - 1 - i), outline=px(d["edge"]))
        if d["alpha"] < 1:
            tile.putalpha(tile.getchannel("A").point(lambda n: round(n * d["alpha"])))
        self.paste(tile, x, y, clip)

    def text(self, d, clip):
        size, bold, k = d["size"], d["bold"], self.k
        width = d["r"] - d["l"]
        rows = lines(d["text"], size, width, bold) if d["wrap"] else [[p for p in pieces(d["text"])]]
        high = size * 1.17
        total = high * len(rows)
        top = d["t"] if d["top"] else (d["t"] + d["b"]) / 2 + total / 2
        base = [float(v) for v in (d["color"] or "1,1,1,1").split(",")]
        f = font(round(size * shrink(bold) * k), bold)
        for n, row in enumerate(rows):
            w = sum((p[1] or size) if p[0] is None else length(p[0], size, bold) for p in row)
            if not d["wrap"] and w > width + 1:             # cut off with dots
                room, cut = width - length("...", size, bold), []
                for p in row:
                    if p[0] is None:
                        cut.append(p); room -= p[1] or size
                        continue
                    s = p[0]
                    while s and length(s, size, bold) > room: s = s[:-1]
                    cut.append((s + ("..." if s != p[0] else ""), p[1]))
                    room -= length(s, size, bold)
                    if s != p[0]: break
                row, w = cut, width
            x = d["l"] if d["justify"] == "LEFT" else d["r"] - w if d["justify"] == "RIGHT" else (d["l"] + d["r"] - w) / 2
            for p in row:
                if p[0] is None:
                    s = p[1] or size
                    t = {"l": x, "r": x + s, "t": top - n * high - (high - s) / 2, "b": top - n * high - (high + s) / 2, "color": "", "vertex": "", "file": p[2] or "x", "atlas": "", "coord": "", "turn": 0, "grey": False, "mask": False, "way": "", "alpha": d["alpha"]}
                    self.texture(t, clip)
                    x += s
                    continue
                wide = length(p[0], size, bold)
                tile = Image.new("RGBA", (round(max(wide * k, f.getlength(p[0]))) + 8, round(high * k) + 8))
                draw = ImageDraw.Draw(tile)
                col = p[1] or tuple(round(255 * max(0, min(1, c))) for c in base[:3])
                kw = {"stroke_width": max(1, round(k)), "stroke_fill": (0, 0, 0, 255)} if d["outline"] else {}
                draw.text((4, 4 + round(size * 0.98 * k)), p[0], font=f, fill=col + (255,), anchor="ls", **kw)
                a = base[3] * d["alpha"]
                if a < 1: tile.putalpha(tile.getchannel("A").point(lambda v: round(v * a)))
                self.paste(tile, round((x - self.l) * k) - 4, round((self.t - (top - n * high)) * k) - 4, clip)
                x += wide


def client(cls, before):
    read = lambda p: open(os.path.join(ROOT, p), encoding="utf-8").read()
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().MEASURE = measure
    lua.globals().WRAP = lambda t, s, w, b=False: len(lines(str(t), s, w, b))
    lua.execute(f'T_CLASS = "{cls}"')
    lua.execute(read("tools/tests/stub.lua"))
    lua.execute(read("tools/preview.lua"))
    lua.execute(before)
    lua.execute("CF_NS = {}")
    load = lua.eval('function(src, name) T.try("loading " .. name, assert(loadstring(src, "@" .. name)), "ConvrgeForever", CF_NS) end')
    for l in read("ConvrgeForever.toc").splitlines():
        if l.strip() and not l.startswith("#"):
            load(read(l.strip().replace("\\", "/")), l.strip())
    return lua


def main():
    p = argparse.ArgumentParser()
    p.add_argument("scene"); p.add_argument("out")
    p.add_argument("--frame"); p.add_argument("--scale", type=float, default=1); p.add_argument("--art")
    p.add_argument("--class", dest="cls", default="PALADIN"); p.add_argument("--pad", type=int, default=12)
    a = p.parse_args()
    scene = open(a.scene, encoding="utf-8").read()
    m = re.match(r"-- before: (.*)", scene)
    lua = client(a.cls, m.group(1) if m else "")
    lua.execute('T.fire("ADDON_LOADED", "ConvrgeForever"); T.fire("PLAYER_LOGIN"); T.fire("PLAYER_ENTERING_WORLD", true, false); T.run(5); CF = CF_NS')
    lua.eval("function(s, n) T.try(n, assert(loadstring(s, '@' .. n))) end")(scene, os.path.basename(a.scene))
    lua.execute("T.settle(); T.run(1); T.settle()")
    errors = list(lua.eval("T.errors").values())
    for e in dict.fromkeys(errors):
        print("error:", e)
    box = (0, 0, 1920, 1080)
    if a.frame:
        r = lua.eval(f"function() local l, b, r, t = T.Rect({a.frame}) return l, b, r, t end")()
        box = (r[0] - a.pad, r[1] - a.pad, r[2] + a.pad, r[3] + a.pad)
    items = [dict(d) for d in lua.eval("T.draw()").values()]
    items.sort(key=lambda d: (d["o1"], d["o2"], d["own"], d["o3"], d["o4"]))
    c = Canvas(box, a.scale, a.art)
    for d in items:
        if d["r"] < box[0] or d["l"] > box[2] or d["t"] < box[1] or d["b"] > box[3]:
            continue
        getattr(c, d["kind"])(d, d.get("clip"))
    c.im.save(a.out)
    print(a.out, c.im.size, len(items), "things drawn")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
