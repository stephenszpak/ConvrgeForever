"""Draws the small white shapes the cursor features tint: Media/Ring.tga,
Media/RingThick.tga and Media/Dot.tga.

    python3 tools/make_rings.py

Only these need drawing: the game can't sweep a cooldown around a ring without
a ring-shaped texture. Written as run-length packed 32-bit TGA.
"""
import os, struct

MEDIA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media")


def pack(row):
    out, i = bytearray(), 0
    while i < len(row):
        run = 1
        while run < 128 and i + run < len(row) and row[i + run] == row[i]:
            run += 1
        if run > 1:
            out += bytes([127 + run]) + bytes([255, 255, 255, row[i]])
            i += run
            continue
        end = i + 1
        while end < len(row) and end - i < 128 and (end + 1 >= len(row) or row[end] != row[end + 1]):
            end += 1
        out.append(end - i - 1)
        for a in row[i:end]:
            out += bytes([255, 255, 255, a])
        i = end
    return out


def draw(name, size, alpha):
    mid, data = (size - 1) / 2, bytearray()
    for y in range(size):
        data += pack([round(255 * max(0, min(1, alpha(((x - mid) ** 2 + (y - mid) ** 2) ** 0.5)))) for x in range(size)])
    head = struct.pack("<BBBHHBHHHHBB", 0, 0, 10, 0, 0, 0, 0, 0, size, size, 32, 0x28)
    with open(os.path.join(MEDIA, name), "wb") as f:
        f.write(head + data)


def ring(outer, inner):
    return lambda r: min(outer - r, r - inner) + 0.5


draw("Ring.tga", 128, ring(62, 56))
draw("RingThick.tga", 128, ring(62, 48))
draw("Dot.tga", 32, lambda r: (1 - r / 15) * 1.6)
