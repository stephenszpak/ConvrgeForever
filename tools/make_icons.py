"""Draws Media/Icons.tga, the sheet of white line icons the windows tint (W.Icon), with Media/Pill.tga, Media/Knob.tga and
Media/Mask.tga for switches and round pictures, and writes where each icon is to Core/Icons.lua.

    pip install cairosvg pillow && python3 tools/make_icons.py

Every icon is ours, drawn by hand on a 24 by 24 grid: lines 1.8 wide, "f" for filled shapes. Add one at the end of
ICONS and run this again.
"""
import io, os, struct

import cairosvg
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CELL, COLS = 64, 8
P = lambda d: f'<path d="{d}"/>'
C = lambda x, y, r: f'<circle cx="{x}" cy="{y}" r="{r}"/>'
R = lambda x, y, w, h, r=1: f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}"/>'
F = lambda s: s.replace("/>", ' fill="#fff"/>')

ICONS = {
    # the sidebar
    "home": P("M3.5 11.5 12 4l8.5 7.5") + P("M6 10v9.5h12V10") + P("M10 19.5v-5h4v5"),
    "class": P("M12 3l2.2 6.8L21 12l-6.8 2.2L12 21l-2.2-6.8L3 12l6.800-2.2z"),
    "hud": P("M4 4l12.500 12.500") + P("M20 4 7.500 16.500") + P("M13.500 19.500l6-6") + P("M10.500 19.500l-6-6") + P("M17 17l3 3") + P("M7 17l-3 3"),
    "bars": R(3, 5, 5, 5) + R(9.5, 5, 5, 5) + R(16, 5, 5, 5) + R(3, 14, 5, 5) + R(9.5, 14, 5, 5) + R(16, 14, 5, 5),
    "training": P("M12 6.500C9.500 4.700 6.500 4.300 3.500 4.500v13.500c3-.2 6 .2 8.500 2 2.500-1.800 5.500-2.200 8.500-2V4.500c-3-.2-6 .2-8.500 2z") + P("M12 6.500V20"),
    "crafts": P("M13.500 9 4.500 18a1.800 1.800 0 0 0 2.500 2.500l9-9") + P("M10.500 6.500 14.500 3l6.500 6.500-3.500 4z"),
    "progress": P("M3.500 17.500l5.500-6 4 3.500 7-8.500") + P("M15 6.500h5v5"),
    "gear": P("M12 3l7.500 2.500v6c0 4.700-3.200 7.700-7.500 9.500-4.300-1.800-7.500-4.800-7.500-9.500v-6z"),
    "best": P("M7.500 4h9v5.500a4.500 4.500 0 0 1-9 0z") + P("M7.500 5.500H4c0 3.200 1.200 5 3.800 5.200") + P("M16.500 5.500H20c0 3.200-1.200 5-3.800 5.200") + P("M12 14v3.500") + P("M8 20h8") + P("M9.500 20c0-1.700 1-2.500 2.500-2.500s2.500.8 2.500 2.500"),
    "consumes": P("M9.500 3.500h5") + P("M10.500 3.500V9l-5 8.300A2.200 2.200 0 0 0 7.400 20.500h9.200a2.200 2.200 0 0 0 1.900-3.200L13.500 9V3.500") + P("M8 14.500h8"),
    "carrot": P("M5.500 7v5.500a6.500 6.500 0 0 0 13 0V7") + P("M9 7v5.500a3 3 0 0 0 6 0V7") + P("M5.500 7V4.500H9V7") + P("M15 7V4.500h3.500V7"),
    "controller": P("M7.500 7.500h9a4.500 4.500 0 0 1 4.400 3.600l.8 4.200a2.600 2.600 0 0 1-4.600 2.100L15.500 15.500h-7l-1.600 1.900a2.600 2.600 0 0 1-4.600-2.100l.8-4.200a4.500 4.500 0 0 1 4.400-3.600z") + P("M8 9.800v3.400") + P("M6.300 11.500h3.400") + F(C(16.500, 11.500, .7)),
    "played": C(12, 12, 8.5) + P("M12 7v5l3.500 2.500"),
    "gold": C(9, 9.500, 5.500) + P("M16.200 9.300a5.500 5.500 0 1 1-6.900 7.200") + P("M9 7.300v4.400"),
    "stash": P("M4 9.500C4 6.500 6 5 8.500 5h7C18 5 20 6.500 20 9.500V19H4z") + P("M4 11.500h16") + R(10.5, 10, 3, 4, .5),
    "loot": P("M9 7.500 7.500 4h9L15 7.500") + P("M9 7.500c-3 2-5 5-5 8.300C4 19 6 20.500 8.500 20.500h7c2.500 0 4.500-1.500 4.500-4.700 0-3.300-2-6.300-5-8.300z") + P("M8.500 7.500h7"),
    "bags": P("M5 11a5 5 0 0 1 5-5h4a5 5 0 0 1 5 5v9.500H5z") + P("M9 6V5a3 3 0 0 1 6 0v1") + P("M8.500 20.500V15h7v5.500") + P("M9 11h6"),
    "market": P("M12 4v16") + P("M8 20h8") + P("M5 6.500h14") + P("M5 6.500 2.500 13h5z") + P("M19 6.500 16.500 13h5z") + P("M2.500 13a2.500 2.500 0 0 0 5 0") + P("M16.500 13a2.500 2.500 0 0 0 5 0"),
    "qol": P("M4 7h9") + P("M17.500 7H20") + C(15.200, 7, 2.200) + P("M4 17h2.500") + P("M11 17h9") + C(8.800, 17, 2.200),
    "ui": R(3.500, 4.500, 17, 15, 1.500) + P("M3.500 9h17") + F(C(6.500, 6.800, .5)) + F(C(8.700, 6.800, .5)),
    "map": P("M3.500 6.500 9 4l6 2.500L20.500 4v13.500L15 20l-6-2.500L3.500 20z") + P("M9 4v13.500") + P("M15 6.500V20"),
    "journal": C(12, 12, 8.5) + P("M15.500 8.500l-2 5-5 2 2-5z"),
    "fishing": C(12, 5, 1.500) + P("M12 6.500V15a4 4 0 0 1-8 0v-2.500l2.500 2.500") + P("M12 11h5.500c2 1.500 2 4.500 0 6"),
    "lfg": C(9, 8.500, 3.200) + P("M3 19.500c0-3.500 2.500-5.500 6-5.500s6 2 6 5.500") + P("M15.500 5.500a3.200 3.200 0 0 1 0 6") + P("M17.500 14.300c2.200.7 3.500 2.500 3.500 5.200"),
    "bg": P("M5.500 3.500V21") + P("M5.500 4.500c4-2 7 2 13 0v9c-6 2-9-2-13 0"),
    "turnin": P("M6 3.500h9l4 4v13H6z") + P("M14.500 3.500V8H19") + P("M9 14.500l2.200 2.200 4.300-4.700"),
    "general": C(12, 12, 3) + P("M10.500 3.500h3l.5 2.600 1.900.8 2.200-1.500 2.100 2.100-1.500 2.200.8 1.900 2.500.4v3l-2.500.4-.8 1.900 1.500 2.200-2.100 2.100-2.200-1.500-1.900.8-.5 2.600h-3l-.5-2.600-1.900-.8-2.200 1.500-2.100-2.100 1.500-2.200-.8-1.900L2 13.500v-3l2.500-.4.8-1.900-1.500-2.200 2.100-2.100 2.200 1.500 1.900-.8z").replace("M10.500 3.500", "M10.500 2.200"),
    "eui": P("M12 3.500a8.500 8.500 0 1 0 0 17c1.500 0 2-1 1.500-2.200-.5-1.300.3-2.300 1.700-2.300h2.300c1.800 0 3-1.300 3-3.500 0-5-3.800-9-8.500-9z") + F(C(8, 10.500, 1)) + F(C(12, 7.500, 1)) + F(C(16, 10, 1)),
    "profiles": C(12, 8, 4) + P("M4.500 20.500c0-4 3-6.500 7.500-6.500s7.500 2.500 7.500 6.500"),
    "look": P("M20 4 10.500 13.500") + P("M10.500 13.500c-2-1-4.500 0-4.500 2.500 0 2-1 3-2.500 3.500 3.500 1.500 8 .5 8.500-3 .1-1.200-.5-2.400-1.500-3z"),
    "layout": P("M12 3v18") + P("M3 12h18") + P("M9.500 5.500 12 3l2.500 2.500") + P("M9.500 18.500 12 21l2.500-2.500") + P("M5.500 9.500 3 12l2.500 2.500") + P("M18.500 9.500 21 12l-2.500 2.500"),
    "modules": R(3.500, 6, 17, 5.500, 2.700) + F(C(17.700, 8.700, 1.500)) + R(3.500, 14, 17, 5.500, 2.700) + F(C(6.300, 16.700, 1.500)),
    # signs on the windows
    "search": C(10.500, 10.500, 6) + P("M15 15l5.500 5.500"),
    "close": P("M6 6l12 12") + P("M18 6 6 18"),
    "right": P("M9 5l7 7-7 7"),
    "down": P("M5 9l7 7 7-7"),
    "left": P("M15 5l-7 7 7 7"),
    "star": P("M12 3.500l2.600 5.600 6.100.7-4.500 4.200 1.200 6L12 17l-5.400 3 1.200-6-4.500-4.200 6.100-.7z"),
    "starred": F(P("M12 3.500l2.600 5.600 6.100.7-4.500 4.200 1.200 6L12 17l-5.400 3 1.200-6-4.500-4.200 6.100-.7z")),
    "plus": P("M12 5v14") + P("M5 12h14"),
    "check": P("M5 12.500l4.500 4.500L19 7"),
    "reload": P("M19.500 12a7.500 7.500 0 1 1-2.300-5.400") + P("M20 3.500V8h-4.500"),
    "skull": P("M5 11.500a7 7 0 0 1 14 0c0 2.500-1 4-2.500 5v3h-9v-3C6 15.500 5 14 5 11.500z") + F(C(9.300, 11.800, 1.300)) + F(C(14.700, 11.800, 1.300)) + P("M10.500 19.500v-2") + P("M13.500 19.500v-2"),
    "friends": C(10, 8, 3.500) + P("M3.500 20c0-4 2.500-6 6.500-6 2 0 3.500.5 4.600 1.400") + P("M18 14v6") + P("M15 17h6"),
    "guild": P("M6 3.500h12V20l-6-4-6 4z") + P("M9.500 8.500h5"),
    "puzzle": P("M4 8.500h4.500a2.200 2.200 0 1 1 4 0H17V13a2.200 2.200 0 1 1 0 4v3.500H4z"),
    "bang": P("M12 4v10") + F(C(12, 18.500, 1.200)),
    "key": C(8, 15.500, 4) + P("M11 12.500 19.500 4") + P("M16 7.500l3 3"),
    "lock": R(5, 10.500, 14, 10, 1.500) + P("M8 10.500V8a4 4 0 0 1 8 0v2.500"),
    "gate": P("M4 20.500V11a8 8 0 0 1 16 0v9.500") + P("M8 20.500V9") + P("M12 20.500V7.500") + P("M16 20.500V9") + P("M4 14h16"),
    "crown": P("M4 18.500 3 7.500l5 4L12 5l4 6.500 5-4-1 11z"),
    "up": P("M12 20V5") + P("M5.500 11.500 12 5l6.500 6.500"),
    "sword": P("M20 4l-1 4.500L10.500 17 7 13.500 15.500 5z") + P("M5 12l7 7") + P("M8.500 15.500 4 20"),
    "anvil": P("M7 7h13.500c-.5 3-2.500 4.500-5.500 5v3l2.500 2.500V19h-10v-1.500L10 15v-3C6.500 12 4 10.500 3.500 8H7z"),
    "speed": P("M4 17.500a8.500 8.500 0 1 1 16 0") + P("M12 14.500l4-5") + F(C(12, 14.500, 1.300)),
    "door": P("M6 20.500v-17h9v17") + P("M3.500 20.500h17") + P("M15 5.500h3v15") + F(C(12, 12.500, .9)),
    "target": C(12, 12, 7.500) + C(12, 12, 2.500) + P("M12 2.500v4") + P("M12 17.500v4") + P("M2.500 12h4") + P("M17.500 12h4"),
    "bell": P("M6 16.500V11a6 6 0 0 1 12 0v5.500l1.500 1.500h-15z") + P("M10 20.500h4"),
    "filter": P("M4 5h16l-6 7.500V19l-4 1.500v-8z"),
    "list": P("M9 6.500h11") + P("M9 12h11") + P("M9 17.500h11") + F(C(5, 6.500, 1)) + F(C(5, 12, 1)) + F(C(5, 17.500, 1)),
    "info": C(12, 12, 8.5) + P("M12 11v5.500") + F(C(12, 7.700, .6)),
    "diamond": F(P("M12 1.500 22.500 12 12 22.500 1.500 12z")),
    "fold": P("M5 15l7-7 7 7"),
    "raid": P("M4 20.500 12 3.500l8 17z") + P("M12 9.500v5") + F(C(12, 17.300, .9)),
}


def tga(im, path):
    """32-bit, run-length packed, white with the picture's opacity."""
    a, (w, h), out = im.load(), im.size, bytearray()
    for y in range(h):
        row, i = [a[x, y] for x in range(w)], 0
        while i < w:
            n = 1
            while n < 128 and i + n < w and row[i + n] == row[i]:
                n += 1
            if n > 1:
                out += bytes([127 + n, 255, 255, 255, row[i]])
            else:
                while n < 128 and i + n < w and (i + n + 1 >= w or row[i + n] != row[i + n + 1]):
                    n += 1
                out.append(n - 1)
                for v in row[i:i + n]:
                    out += bytes([255, 255, 255, v])
            i += n
    with open(path, "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 10, 0, 0, 0, 0, 0, w, h, 32, 0x28) + out)


def shape(w, h, draw, times=8):
    im = Image.new("L", (w * times, h * times))
    draw(ImageDraw.Draw(im), times)
    return im.resize((w, h), Image.LANCZOS)


def main():
    media = os.path.join(ROOT, "Media")
    size = CELL * COLS
    assert len(ICONS) <= COLS * COLS
    sheet = Image.new("L", (size, size))
    for n, body in enumerate(ICONS.values()):
        svg = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1.500 -1.500 27 27"><g fill="none" stroke="#fff" stroke-width="1.8" '
               f'stroke-linecap="round" stroke-linejoin="round">{body}</g></svg>')
        im = Image.open(io.BytesIO(cairosvg.svg2png(svg.encode(), output_width=CELL, output_height=CELL)))
        sheet.paste(im.getchannel("A"), (n % COLS * CELL, n // COLS * CELL))
    tga(sheet, os.path.join(media, "Icons.tga"))
    tga(shape(64, 32, lambda d, k: d.rounded_rectangle((k, k, 63 * k, 31 * k), 15 * k, fill=255)), os.path.join(media, "Pill.tga"))
    tga(shape(32, 32, lambda d, k: d.ellipse((k, k, 31 * k, 31 * k), fill=255)), os.path.join(media, "Knob.tga"))
    tga(shape(128, 128, lambda d, k: d.ellipse((2 * k, 2 * k, 126 * k, 126 * k), fill=255), 4), os.path.join(media, "Mask.tga"))
    with open(os.path.join(ROOT, "Core", "Icons.lua"), "w", encoding="utf-8") as f:
        f.write("-- Where each icon is on Media/Icons.tga, counted from the top left. Written by tools/make_icons.py: change that, not this.\n"
                "local _, CF = ...\n\nCF.ICONS = {\n")
        for n, key in enumerate(ICONS):
            f.write(f"    {key} = {n},\n")
        f.write("}\n")
    print(len(ICONS), "icons,", os.path.getsize(os.path.join(media, "Icons.tga")) // 1024, "KB")


if __name__ == "__main__":
    main()
