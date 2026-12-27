"""Draws the marker in the world (Media/Diamond.tga), what points from it to
where it is out of sight (Media/Pointer.tga) and the dots of the trail to it
(Media/Trail.tga). Run again after changing them:

    python3 tools/make_diamond.py

White and greys only with a dark edge, so the game can give them a color.
Written as run-length packed 32-bit TGA.
"""
import os, struct

MEDIA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media")
FINE = 6                                        # FINE x FINE samples a pixel, for smooth edges
EDGE = 30                                       # the grey of the edge

WIDE, TALL, RIM, SPARK = 39, 57, 0.15, 0.36     # half the diamond's width and height; its edge and the bright middle, as parts of it
FACES = {(-1, -1): 255, (1, -1): 215, (-1, 1): 190, (1, 1): 140}    # light from the top left


def diamond(x, y):
    x, y = x - 64, y - 64
    far = abs(x) / WIDE + abs(y) / TALL
    if far > 1:
        return None
    if far > 1 - RIM:
        return EDGE
    grey = FACES[(1 if x > 0 else -1, 1 if y > 0 else -1)]
    return min(255, grey + 45) if far < SPARK else grey


def pointer(x, y):
    """A wide arrowhead pointing up, on 64 x 64."""
    def head(top, wide, base, notch):
        half = (y - top) / (base - top) * wide
        return abs(x - 32) <= half and y <= notch + (base - notch) * abs(x - 32) / wide
    if head(20, 19, 47, 39):
        return 255 if x < 32 else 200
    return EDGE if head(11, 28, 53, 43) else None


def dot(x, y):
    far = ((x - 8) ** 2 + (y - 8) ** 2) ** 0.5
    return None if far > 7.5 else EDGE if far > 5.7 else 255


def pixel(shape, px, py):
    n = total = 0
    for i in range(FINE * FINE):
        grey = shape(px + (i % FINE + 0.5) / FINE, py + (i // FINE + 0.5) / FINE)
        if grey is not None:
            n, total = n + 1, total + grey
    if not n:
        return bytes([EDGE, EDGE, EDGE, 0])
    return bytes([round(total / n)] * 3 + [round(255 * n / FINE ** 2)])


def pack(row):
    out, i = bytearray(), 0
    while i < len(row):
        run = 1
        while i + run < len(row) and run < 128 and row[i + run] == row[i]:
            run += 1
        out += bytes([127 + run if run > 1 else 0]) + row[i]
        i += run
    return out


def draw(name, size, shape):
    data = b"".join(bytes(pack([pixel(shape, x, y) for x in range(size)])) for y in range(size))
    with open(os.path.join(MEDIA, name), "wb") as f:
        f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 10, 0, 0, 0, 0, 0, size, size, 32, 0x28) + data)


draw("Diamond.tga", 128, diamond)
draw("Pointer.tga", 64, pointer)
draw("Trail.tga", 16, dot)
