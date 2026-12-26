"""Draws the waypoint arrow (Media/Arrow.tga). Run again after changing it:

    python3 tools/make_arrow.py

White and greys only, pointing up, so the game can turn it and give it a color.
Written as run-length packed 32-bit TGA.
"""
import os, struct

MEDIA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Media")
SIZE, FINE = 128, 4                              # FINE x FINE samples a pixel, for smooth edges
TIP, WING, NOTCH = (64, 6), (108, 118), (64, 92)  # the right half; the left one mirrors it


def inside(x, y):
    """In the right half: right of the middle, below the outer edge, above the notch."""
    def side(a, b):
        return (b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0])
    return x >= TIP[0] and side(TIP, WING) >= 0 and side(WING, NOTCH) >= 0


def pixel(px, py):
    left = right = 0
    for i in range(FINE * FINE):
        x, y = px + (i % FINE + 0.5) / FINE, py + (i // FINE + 0.5) / FINE
        if inside(x, y):
            right += 1
        elif inside(2 * TIP[0] - x, y):
            left += 1
    n = left + right
    if not n:
        return bytes(4)
    grey = round((left * 255 + right * 170) / n)     # the right side lies in shadow
    return bytes([grey, grey, grey, round(255 * n / FINE ** 2)])


def pack(row):
    out, i = bytearray(), 0
    while i < len(row):
        run = 1
        while i + run < len(row) and run < 128 and row[i + run] == row[i]:
            run += 1
        out += bytes([127 + run if run > 1 else 0]) + row[i]
        i += run
    return out


data = b"".join(bytes(pack([pixel(x, y) for x in range(SIZE)])) for y in range(SIZE))
with open(os.path.join(MEDIA, "Arrow.tga"), "wb") as f:
    f.write(struct.pack("<BBBHHBHHHHBB", 0, 0, 10, 0, 0, 0, 0, 0, SIZE, SIZE, 32, 0x28) + data)
