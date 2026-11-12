#!/usr/bin/env python3
"""Procedural SilverSliver textures. Pillow only. No third-party art.

Writes silversliver_saucer.png and silversliver_glint.png next to this file.
"""
from PIL import Image, ImageFilter
import math
import os

SIZE = 512
HERE = os.path.dirname(os.path.abspath(__file__))


def clamp(v):
    return 0 if v < 0 else 255 if v > 255 else int(round(v))


def main() -> None:
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    px = img.load()

    def over(x, y, r, g, b, a):
        if a <= 0.4 or x < 0 or y < 0 or x >= SIZE or y >= SIZE:
            return
        dr, dg, db, da = px[x, y]
        sa = max(0.0, min(1.0, a / 255.0))
        dn = da / 255.0
        out_a = sa + dn * (1.0 - sa)
        if out_a <= 0.001:
            return
        px[x, y] = (
            clamp((r * sa + dr * dn * (1.0 - sa)) / out_a),
            clamp((g * sa + dg * dn * (1.0 - sa)) / out_a),
            clamp((b * sa + db * dn * (1.0 - sa)) / out_a),
            clamp(out_a * 255.0),
        )

    cx, cy = 256.0, 300.0
    rx, ry = 200.0, 46.0
    for y in range(int(cy - ry - 4), int(cy + ry + 6)):
        for x in range(int(cx - rx - 4), int(cx + rx + 4)):
            dx = (x - cx) / rx
            dy = (y - cy) / ry
            e = dx * dx + dy * dy
            if e > 1.0:
                continue
            span = ry * math.sqrt(max(0.0, 1.0 - dx * dx))
            if span < 0.6:
                continue
            v = (y - cy) / span
            edge = max(0.0, min(1.0, (1.0 - e) / 0.045))
            light = max(0.0, 1.0 - math.hypot((x - (cx - 36)) / (rx * 1.05), (y - (cy - 10)) / (ry * 2.2)))
            if v < 0.02:
                t = (v + 1.0) / 1.02
                # moonlit pearl, not a white sticker: grey-blue silver
                r = 142 + 22 * (1 - t) + 16 * light - max(0.0, dx) * 20
                g = 148 + 18 * (1 - t) + 14 * light - max(0.0, dx) * 12
                b = 156 + 10 * (1 - t) + 8 * light - max(0.0, dx) * 4
            else:
                t = min(1.0, (v - 0.02) / 0.98)
                r = 108 - 40 * t + 8 * (1 - abs(dx))
                g = 102 - 36 * t
                b = 98 - 30 * t + 6 * abs(dx)
            seam = math.exp(-((v - 0.0) ** 2) / 0.006)
            r = r * (1 - 0.35 * seam) + 78 * 0.35 * seam
            g = g * (1 - 0.35 * seam) + 80 * 0.35 * seam
            b = b * (1 - 0.35 * seam) + 84 * 0.35 * seam
            over(x, y, r, g, b, 242 * edge)

    dcy, drx, dry = 252.0, 72.0, 58.0
    for y in range(int(dcy - dry - 4), int(cy - 6)):
        for x in range(int(cx - drx - 4), int(cx + drx + 4)):
            dx = (x - cx) / drx
            dy = (y - dcy) / dry
            e = dx * dx + dy * dy
            if e > 1.0 or y > cy - 14:
                continue
            light = max(0.0, 1.0 - math.hypot((x - (cx - 16)) / (drx * 0.85), (y - (dcy - 24)) / (dry * 0.7)))
            shade = max(0.0, dx * 0.65)
            r = 158 + 22 * light - 40 * shade
            g = 164 + 18 * light - 30 * shade
            b = 172 + 10 * light - 12 * shade
            edge = 1.0 if e < 0.86 else max(0.0, (1.0 - e) / 0.14)
            over(x, y, r, g, b, 236 * edge)

    for y in range(int(cy - 28), int(cy - 12)):
        for x in range(int(cx - 84), int(cx + 84)):
            dx = (x - cx) / 80.0
            if abs(dx) > 1:
                continue
            band = math.exp(-((y - (cy - 20)) ** 2) / 14.0)
            over(x, y, 132, 130, 126, 70 * band * (1 - dx * dx))

    # Few, uneven, dim warm pearls. Not a lamp row.
    lamps = [(-0.72, 2.2, 58), (-0.41, 2.8, 78), (-0.08, 2.0, 46), (0.22, 3.0, 70), (0.55, 2.3, 52), (0.78, 1.8, 36)]
    for ang, rad, intensity in lamps:
        lx = cx + math.sin(ang * 1.1) * (rx * 0.82)
        ly = cy + 10 + abs(ang) * 4
        for y in range(int(ly - 8), int(ly + 9)):
            for x in range(int(lx - 8), int(lx + 9)):
                d = math.hypot(x - lx, (y - ly) * 1.15)
                if d > rad + 2.2:
                    continue
                a = intensity * max(0.0, 1.0 - d / (rad + 2.0)) ** 1.3
                over(x, y, 198, 188, 168, a)

    cloud = Image.new("L", (SIZE, SIZE), 0)
    cp = cloud.load()
    wisps = [
        (168, 286, 130, 22, -0.35, 200),
        (300, 318, 120, 18, 0.25, 170),
        (220, 268, 90, 16, -0.55, 140),
        (360, 292, 70, 14, 0.4, 90),
        # a bank across the dome and the near rim, so the craft is partly veiled
        (250, 250, 160, 26, -0.18, 210),
        (230, 312, 150, 16, 0.08, 160),
    ]
    for wcx, wcy, wrx, wry, rot, amp in wisps:
        c, s = math.cos(rot), math.sin(rot)
        for y in range(int(wcy - 80), int(wcy + 80)):
            for x in range(int(wcx - 160), int(wcx + 160)):
                if not (0 <= x < SIZE and 0 <= y < SIZE):
                    continue
                dx, dy = x - wcx, y - wcy
                lx = dx * c + dy * s
                ly = -dx * s + dy * c
                e = (lx / wrx) ** 2 + (ly / wry) ** 2
                if e > 1.15:
                    continue
                cp[x, y] = clamp(cp[x, y] + amp * max(0.0, 1.0 - e) ** 1.5)
    cloud = cloud.filter(ImageFilter.GaussianBlur(radius=5))
    cp = cloud.load()
    for y in range(SIZE):
        for x in range(SIZE):
            a = cp[x, y]
            if a < 6:
                continue
            over(x, y, 148, 146, 140, min(120, a * 0.55))
            if a < 40:
                continue
            r, g, b, al = px[x, y]
            if al < 8:
                continue
            keep = 1.0 - min(0.42, (a - 40) / 420.0)
            px[x, y] = (r, g, b, clamp(al * keep))

    img.save(os.path.join(HERE, "silversliver_saucer.png"))

    gl = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gp = gl.load()
    gx, gy = 236.0, 228.0
    for y in range(int(gy - 36), int(gy + 36)):
        for x in range(int(gx - 40), int(gx + 40)):
            d = math.hypot((x - gx) / 18.0, (y - gy) / 12.0)
            if d > 1.35:
                continue
            a = 150 * max(0.0, 1.0 - d) ** 1.8
            gp[x, y] = (220, 218, 208, clamp(a))
    gl = gl.filter(ImageFilter.GaussianBlur(radius=2.0))
    gl.save(os.path.join(HERE, "silversliver_glint.png"))
    print("wrote silversliver_saucer.png and silversliver_glint.png")


if __name__ == "__main__":
    main()
