"""Draws Media/Scene.tga, the small landscape behind the previews on settings pages (Core/Preview.lua): sky, far hills,
a plain and a near hill, so that light and dark, see-through and solid can be judged.

    pip install pillow && python3 tools/make_scene.py
"""
import math, os, struct

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, BIG = 128, 256, 4


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def main():
    w, h = W * BIG, H * BIG
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        t = y / h
        c = mix((84, 124, 140), (142, 142, 126), min(1, t / 0.52)) if t < 0.52 else mix((106, 98, 56), (62, 66, 38), (t - 0.52) / 0.48)
        d.line((0, y, w, y), fill=c)
    far = [(0, .40), (.14, .30), (.24, .33), (.42, .20), (.52, .27), (.66, .22), (.80, .34), (.90, .31), (1, .37)]
    d.polygon([(x * w, y * h) for x, y in far] + [(w, .53 * h), (0, .53 * h)], fill=(124, 112, 96))
    near = [(0, .47), (.2, .41), (.38, .45), (.6, .39), (.78, .43), (1, .42)]
    d.polygon([(x * w, y * h) for x, y in near] + [(w, .53 * h), (0, .53 * h)], fill=(98, 96, 72))
    hill = [(x, (.70 - .055 * math.sin(math.pi * (x / w * .9 + .12))) * h) for x in range(0, w + 1, 4)]
    d.polygon(hill + [(w, h), (0, h)], fill=(48, 54, 34))
    im = im.resize((W, H), Image.LANCZOS)
    path = os.path.join(ROOT, "Media", "Scene.tga")
    data = b"".join(bytes((b, g, r, 255)) for r, g, b in im.getdata())
    with open(path, "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, W, H, 32, 0x28) + data)
    print(os.path.getsize(path) // 1024, "KB")


if __name__ == "__main__":
    main()
