"""The signature landmark of each of the 22 countries, drawn part by part."""
import math, random
from draw import Pen
S, SD, W, G = "D#cfc8b8", "D#a9a294", "D#f4f1ea", "D#d9a441"
GLASS = "W#6f97ab"


def plaza(p, w, d, c="#cfc4ad", h=.16):
    p.box(0, 0, 0, w, h, d, c, True)
    p.box(0, h, 0, w - .8, .02, d - .8, c + "-0.08")


def lamps(p, *at):
    for x, z in at:
        p.cyl(x, .16, z, .07, .05, 2.4, "#33363b", 6); p.blob(x, 2.7, z, .2, .22, .2, "L#ffe9b0")


def disc(p, x, y, z, r, c, side=1, k=16, out=0):
    p.face([(x + math.cos(math.tau * i / k) * r, y + math.sin(math.tau * i / k) * r, z + side * out) for i in range(k)], (x, y, z - side), c)


# --- Asia --------------------------------------------------------------------

def dome_of_the_rock():
    """Octagon with blue tiles and arches, a drum and the golden dome. On its
    own raised court; solids reach high, so nobody can climb it."""
    p = Pen()
    p.box(0, 0, 0, 40, .5, 40, "#dcd2bb", True); p.box(0, .5, 0, 34, .5, 34, "#e6ddc8", True)
    for a in range(4):
        p.push(0, 0, 0, a * 90)
        for i in range(4): p.box(0, 0, 20.2 + i * .4 - .2, 9, .5 - i * .12, .42, "#d3c8b0", True)
        for i in range(3): p.box(0, .5, 17.2 + i * .35, 8, .38 - i * .12, .36, "#d3c8b0", True)
        # The arcade that stands free at the top of every stair.
        for i in range(5): p.cyl(-3.6 + i * 1.8, 1.0, 16.2, .16, .14, 2.3, "D#d8cbb2", 7, True)
        for i in range(4):
            x = -2.7 + i * 1.8
            for s in (-1, 1): p.face([(x + s * .9, 3.3, 16.35), (x + s * .9, 4.4, 16.35), (x, 4.4, 16.35), (x, 4.05, 16.35), (x + s * .5, 3.85, 16.35)], (x, 3, 10), "D#d8cbb2")
            for s in (-1, 1): p.face([(x + s * .9, 3.3, 16.05), (x + s * .9, 4.4, 16.05), (x, 4.4, 16.05), (x, 4.05, 16.05), (x + s * .5, 3.85, 16.05)], (x, 3, 20), "D#d8cbb2")
        p.box(0, 4.4, 16.2, 7.8, .3, .5, "D#e6dcc6")
        p.pop()
    R = 9.0; ap = R * math.cos(math.pi / 8); side = 2 * R * math.sin(math.pi / 8)
    tile, deep, cream, marble = "D#2f7fae", "D#1f4f8f", "D#e9dfc4", "D#ece6d8"
    for i in range(8):
        p.push(0, 1.0, 0, i * 45)
        p.face([(-side / 2, 0, ap), (side / 2, 0, ap), (side / 2, 2.6, ap), (-side / 2, 2.6, ap)], (0, 1, 0), marble)
        p.face([(-side / 2, 2.6, ap), (side / 2, 2.6, ap), (side / 2, 6.4, ap), (-side / 2, 6.4, ap)], (0, 3, 0), tile)
        p.face([(-side / 2, 5.75, ap + .04), (side / 2, 5.75, ap + .04), (side / 2, 6.4, ap + .04), (-side / 2, 6.4, ap + .04)], (0, 6, 0), deep)
        for j in range(13):
            x = -side / 2 + (j + .5) * side / 13
            p.face([(x - .16, 5.9, ap + .06), (x + .16, 5.9, ap + .06), (x + .16, 6.0, ap + .06), (x - .16, 6.0, ap + .06)], (x, 6, 0), cream)
        p.box(0, 2.5, ap + .02, side + .06, .16, .12, cream)
        for j in range(7):
            x = (j - 3) * side / 7.4
            w = .36
            glass = "W#2b4f74" if 0 < j < 6 else "D#cfe0e2"
            p.face([(x - w - .09, 2.9, ap + .05), (x + w + .09, 2.9, ap + .05), (x + w + .09, 4.7, ap + .05), (x, 5.35, ap + .05), (x - w - .09, 4.7, ap + .05)], (x, 4, 0), cream)
            p.face([(x - w, 3.0, ap + .08), (x + w, 3.0, ap + .08), (x + w, 4.6, ap + .08), (x, 5.15, ap + .08), (x - w, 4.6, ap + .08)], (x, 4, 0), glass)
            p.face([(x - w, .3, ap + .05), (x + w, .3, ap + .05), (x + w, 2.2, ap + .05), (x - w, 2.2, ap + .05)], (x, 1, 0), "D#d5cbb8")
        if i % 2 == 0:
            p.box(0, 0, ap + .5, 2.3, 3.1, 1.0, marble); p.box(0, 0, ap + 1.02, 1.3, 2.4, .06, "#4a3a2a"); p.roof("rim", 0, 3.1, ap + .5, 2.4, 1.1, .5, marble)
        p.beam(-side / 2, 0, ap, -side / 2, 6.6, ap, .22, cream)
        p.box(0, 6.4, ap - .05, side + .2, .4, .3, cream)
        p.face([(-side / 2, 6.6, ap), (side / 2, 6.6, ap), (side * .27, 7.4, ap * .54), (-side * .27, 7.4, ap * .54)], (0, 0, 0), "D#8f9698")
        p.pop()
    p.cyl(0, 7.8, 0, 4.75, 4.75, 2.9, tile, 16)
    p.cyl(0, 10.3, 0, 4.9, 4.9, .4, deep, 16)
    for i in range(16):
        a = math.tau * (i + .5) / 16
        p.push(math.sin(a) * 4.68, 8.3, math.cos(a) * 4.68, math.degrees(a))
        p.box(0, 0, 0, .74, 1.6, .06, cream); p.box(0, .1, .02, .52, 1.36, .06, "W#2b4f74")
        p.pop()
    rows = [(4.85, 0), (5.05, 1.2), (4.9, 2.5), (4.2, 4.0), (3.0, 5.2), (1.4, 6.0), (.1, 6.4)]
    for i in range(len(rows) - 1):
        (a, y), (b, z) = rows[i], rows[i + 1]
        p.cyl(0, 10.7 + y, 0, a, b, z - y, "D#e0a92e" if i % 2 == 0 else "D#e6b341", 20)
    p.cyl(0, 17.0, 0, .12, .06, 1.6, G, 6); p.ring(0, 18.9, 0, .38, .1, G, 10, "z", -1.1, 4.2)
    p.solid(0, 1, 0, 17.4, 60, 17.4)
    for a in range(4):
        x, z = math.cos(a * math.pi / 2 + math.pi / 4) * 21.5, math.sin(a * math.pi / 2 + math.pi / 4) * 21.5
        p.tree(x * .82, z * .82, 5.5, "cypress")
    return p


def n_seoul_tower():
    p = Pen()
    p.fru(0, 0, 0, 17.6, 17.6, 12, 12, 2.2, "#6f9a57"); p.solid(0, 0, 0, 13.6, 2.2, 13.6)
    p.box(0, 2.2, 0, 11.6, .2, 11.6, "#cfc4ad", True)
    for i in range(8): p.box(0, 0, 8.7 - i * .42, 3.0, .28 * (i + 1), .44, "#b8b2a6", True)
    p.cyl(0, 2.4, 0, 4.2, 4.0, 3.2, W, 18, True); p.cyl(0, 3.1, 0, 4.24, 4.1, 1.6, GLASS, 18); p.cyl(0, 5.6, 0, 4.5, 4.3, .4, "D#9aa3a8", 18)
    p.cyl(0, 6.0, 0, 1.15, .95, 15, W, 12, True)
    for y in (9, 12, 15, 18): p.cyl(0, y, 0, 1.2, 1.18, .25, "D#b9c0c4", 12)
    p.cyl(0, 20.4, 0, 1.0, 2.9, 1.6, "D#dfe3e4", 18); p.cyl(0, 22.0, 0, 3.0, 3.0, 1.1, GLASS, 18); p.cyl(0, 23.1, 0, 3.15, 3.15, .3, W, 18)
    p.cyl(0, 23.4, 0, 2.7, 2.7, 1.1, GLASS, 18); p.cyl(0, 24.5, 0, 3.0, 2.0, .7, "D#dfe3e4", 18); p.cyl(0, 25.2, 0, 1.7, 1.6, 1.3, "L#4fb3e8", 14)
    p.cyl(0, 26.5, 0, 1.9, 1.2, .5, W, 14)
    for i, (r, h) in enumerate(((.7, 3.2), (.5, 3.2), (.32, 3.4), (.16, 3.4))):
        y = 27 + sum((3.2, 3.2, 3.4)[:i]); p.cyl(0, y, 0, r, r * .9, h, "D#d8462f" if i % 2 else W, 8)
        p.cyl(0, y + h - .2, 0, r * 1.4, r * 1.4, .2, "#8a9298", 8)
    p.blob(0, 40.3, 0, .2, .2, .2, "L#ff5040")
    # Love locks on the rail.
    r = random.Random(4)
    for s in (-1, 1):
        for i in range(8): p.box(s * 5.4, 2.4, -4 + i * 1.1, .08, 1.0, .08, "#5f676c")
        p.beam(s * 5.4, 3.3, -4.2, s * 5.4, 3.3, 4.2, .09, "#5f676c")
        for i in range(26): p.box(s * 5.4 + r.uniform(-.1, .1), 2.6 + r.random() * .65, -4 + i * .3, .14, .16, .16, r.choice(["#c8402f", "#e36a8a", "#d9a441", "#2f6fae", "#5a9e58"]))
    for x, z in ((-7.2, -7), (7.2, -7), (-7.4, 6.6), (7.4, 6.6), (-7.2, 0), (7.2, 0)): p.tree(x, z, 4.6, "cherry" if z > 0 else "pine")
    return p


def merlion():
    p = Pen()
    plaza(p, 15.6, 15.6); p.box(0, .16, 4.4, 14.4, .06, 6.2, "#4fb0c8")
    for z in (1.2, 7.5): p.box(0, .16, z, 14.8, .4, .3, "#d8cfba")
    for x in (-7.3, 7.3): p.box(x, .16, 4.4, .3, .4, 6.4, "#d8cfba")
    # Waves of stone under the tail.
    for i, r in enumerate((2.6, 2.1, 1.6)): p.cyl(0, .16 + i * .5, -.6, r, r * .92, .55, "D#dfe6e6" if i % 2 else W, 14, True)
    rows = [(1.5, .5), (1.75, 1.6), (1.6, 3.0), (1.35, 4.4), (1.3, 5.4)]
    for i in range(4):
        (a, y), (b, z) = rows[i], rows[i + 1]
        p.cyl(0, 1.2 + y, -.6 + i * .06, a, b, z - y, W, 12)
    for row in range(6):
        k = 9
        for i in range(k):
            a = math.tau * (i + row % 2 * .5) / k
            y = 2.1 + row * .56; r = (1.66, 1.78, 1.76, 1.68, 1.56, 1.44)[row]
            p.push(math.sin(a) * r, y, -.6 + math.cos(a) * r, math.degrees(a), 12); p.fru(0, 0, 0, .15, .12, .95, .14, .5, "D#e3ded2"); p.pop()
    for s in (-1, 1): p.sheet([(s * .5, 2.0, -2.0), (s * 2.0, 3.6, -3.0), (s * 1.2, 2.0, -3.3)], W)
    p.sheet([(0, 1.8, -2.1), (-.9, 3.9, -3.4), (0, 3.2, -3.0), (.9, 3.9, -3.4)], "D#e9e5da")
    # Head and mane.
    y = 7.6
    for i in range(12):
        a = math.tau * i / 12
        p.blob(math.cos(a) * 1.25, y + math.sin(a) * 1.3, -.7, .58, .58, .8, "D#e9e5da" if i % 2 else W, .08, i)
    p.blob(0, y, -.2, 1.35, 1.35, 1.2, W); p.blob(0, y - .35, .95, .78, .62, .6, W); p.blob(0, y - .05, 1.42, .26, .18, .16, "#8f8a80")
    for s in (-1, 1):
        p.blob(s * .5, y + .4, .82, .2, .22, .14, "#33363b"); p.blob(s * .5, y + .72, .8, .32, .12, .16, "D#d8d3c6"); p.blob(s * 1.0, y + 1.25, -.3, .34, .38, .26, W)
    p.box(0, y - .92, 1.05, .8, .34, .5, "#5a4a44")
    # The water that springs from its mouth.
    pts = [(1.3 + i * .62, y - .8 + i * .12 - i * i * .165) for i in range(8)]
    for i in range(7): p.beam(0, pts[i][1], pts[i][0], 0, pts[i + 1][1], pts[i + 1][0], .34 + i * .03, "#cfeef4" if i % 2 else "#e8f8fa")
    for i in range(6): p.blob(math.cos(i) * .7, .4, 5.6 + math.sin(i * 1.7) * .6, .3, .16, .3, "#eaf8fa")
    p.solid(0, .1, -.6, 3.2, 9, 3.2)
    lamps(p, (-6.8, -6.8), (6.8, -6.8), (-6.8, 0), (6.8, 0))
    for x in (-4.6, 4.6): p.tree(x, -5.8, 5, "palm"); p.box(x, .16, -5.8, 1.6, .5, 1.6, "#b8b2a6", True)
    return p


def wat_arun():
    """The great prang with its four small ones, stairs and guardians."""
    p = Pen(); c1, c2, c3 = "D#e8e2d2", "D#cfd8d0", "D#c9b9a8"
    p.box(0, 0, 0, 36, .5, 36, "#d8cdb6", True)
    r = random.Random(9)
    def prang(x, z, s, base):
        y = .5; w = base
        for i in range(4):
            h = 1.5 * s; p.box(x, y, z, w, h, w, (c1, c2)[i % 2]); p.box(x, y + h - .18 * s, z, w + .35 * s, .22 * s, w + .35 * s, c3)
            for a in range(4):
                p.push(x, y, z, a * 90)
                for j in range(max(int(w / (1.1 * s)), 2)):
                    k = max(int(w / (1.1 * s)), 2); u = (j - (k - 1) / 2) * w / k
                    p.box(u, .25 * s, w / 2 + .03, .42 * s, h * .55, .1, ("D#c98f8a", "D#7fa3a0", "D#d9b86a", "D#8f9fc0")[(j + i) % 4])
                p.pop()
            y += h; w *= .8
        p.solid(x, .5, z, base, 60, base)
        n_ = 9; body = w * .92; tall = 8.2 * s
        for i in range(n_):
            a, b = i / n_, (i + 1) / n_
            q = lambda t: body * (1 - t ** 2.2 * .72) * (.92 + .1 * math.sin(t * 3))
            p.fru(x, y + tall * a, z, q(a), q(a), q(b), q(b), tall / n_, c1 if i % 2 else c2)
            p.push(x, 0, z, 45); p.fru(0, y + tall * a, 0, q(a) * .82, q(a) * .82, q(b) * .82, q(b) * .82, tall / n_, c3 if i % 3 == 0 else c1); p.pop()
            p.box(x, y + tall * a, z, q(a) + .14 * s, .14 * s, q(a) + .14 * s, "D#b9a894")
        p.cyl(x, y + tall, z, .16 * s, .04 * s, 2.0 * s, G, 6)
        for k in range(3): p.ring(x, y + tall + (.5 + k * .45) * s, z, (.36 - k * .09) * s, .07 * s, G, 7)
    prang(0, 0, 1.55, 12.5)
    for sx in (-1, 1):
        for sz in (-1, 1): prang(sx * 11.5, sz * 11.5, .62, 4.4)
    for a in range(4):
        p.push(0, .5, 0, a * 90)
        for i in range(9): p.box(0, 0, 9.0 - i * .32, 2.2, .3 * (i + 1), .34, "D#ddd5c3")
        for s in (-1, 1): p.box(s * 1.25, 0, 7.8, .24, 1.3, 2.9, c1)
        # A pavilion between the small prangs.
        for x in (-1, 1):
            for z in (-1, 1): p.cyl(x * 1.1, 0, 13.5 + z * 1.1, .12, .1, 2.4, W, 6)
        p.roof("thai", 0, 2.4, 13.5, 3.6, 3.2, 2.2, "D#a8522f", "D#d9a441"); p.solid(0, 0, 13.5, 2.6, 60, 2.6)
        p.pop()
    for x in (-3.4, 3.4):
        # Guardians in green and white at the river side.
        c = "D#5f8f6a" if x < 0 else W
        p.cyl(x, .5, 16.6, .45, .4, .3, SD, 8); p.cyl(x, .8, 16.6, .36, .3, 1.5, c, 8); p.blob(x, 2.6, 16.6, .32, .34, .3, c); p.cyl(x, 2.8, 16.6, .3, .02, .9, G, 7); p.solid(x, .5, 16.6, .9, 60, .9)
    return p


def great_wall():
    """One segment along z, in world metres; see `ramp` in the terrain of China."""
    p = Pen(); brick, dark, top = "D#b5a88f", "D#978a72", "#c4b89f"
    z0, z1, y0, y1 = 4.0, -128.0, .2, 21.0
    level = lambda z: y0 + (y1 - y0) * min(max((z0 - z) / (z0 - z1), 0), 1)
    z = z0; k = 0
    while z > z1 + .1:
        y = level(z - 1); base = 2.6
        p.box(0, y - 1.6, z - 1, 4.6, base + 1.6, 2.0, brick if k % 2 else brick + "+0.03", True)
        p.box(0, y + base, z - 1, 4.0, .04, 2.0, top)
        for s in (-1, 1):
            p.box(s * 2.15, y + base, z - 1, .3, .75, 2.0, dark, True)
            p.box(s * 2.15, y + base + .75, z - 1.5, .3, .5, 1.0, brick)
        z -= 2; k += 1
    # Stairs from the ground to the walk.
    for i in range(11): p.box(0, 0, z0 + 3.9 - i * .36, 3.0, .24 * (i + 1) + .06, .38, "#bdb199", True)
    for zt in (-20, -62, -104, -128):
        y = level(zt)
        p.box(0, y - 2, zt, 7.4, 4.6, 7.4, brick); p.solid(0, y - 2, zt, 7.4, 4.55 + .05, 7.4)
        for s in (-1, 1):
            p.box(s * 3.1, y + 2.6, zt, 1.1, 3.4, 7.4, brick, True)
            for e in (-1, 1): p.box(s * 2.0, y + 2.6, zt + e * 3.3, 1.2, 3.4, .8, brick, True)
            for j in (-1, 0, 1): p.pane(1 if s > 0 else 3, s * 3.1, y + 2.6, zt, .55, 3.7, j * 2, 1.1, .7, 1.2, "W#4a4038")
        p.box(0, y + 5.4, zt, 7.4, .6, 7.4, brick)
        for a in range(4):
            p.push(0, y + 6.0, zt, a * 90)
            for j in range(5): p.box(-3.1 + j * 1.55, 0, 3.55, .8, .7, .3, brick)
            p.pop()
        p.box(0, y + 6.0, zt, 3.8, 1.7, 3.0, "D#a85a42"); p.roof("temple", 0, y + 7.7, zt, 5.4, 4.6, 1.7, "D#5f6468", "D#a85a42")
        p.solid(0, y + 5.4, zt, 7.4, 3, 7.4)
    return p


def hagia_sophia():
    p = Pen(); wall, buff, lead = "D#d9a68a", "D#e3bfa3", "D#8a959c"
    p.box(0, 0, 0, 40, .3, 38, "#cfc8b6", True)
    p.box(0, .3, 0, 19, 8.2, 18, wall); p.solid(0, .3, 0, 26, 60, 24)
    for s in (-1, 1):
        p.box(s * 11, .3, 0, 4, 5.0, 19, buff); p.roof("shed", s * 11, 5.3, 0, 4, 19, .5, lead, buff)
        # Buttresses at the four corners.
        for e in (-1, 1): p.box(s * 8.4, .3, e * 7.6, 3.2, 11.2, 3.4, wall + "-0.05"); p.box(s * 8.4, 11.5, e * 7.6, 3.6, .3, 3.8, lead)
    p.box(0, 8.5, 0, 14.5, 3.0, 14.5, buff)
    for s in (-1, 1):
        # Half domes before and behind.
        rows = [(6.6, 0), (6.4, 1.5), (5.2, 3.0), (3.0, 4.2), (.2, 4.7)]
        for i in range(4): p.cyl(0, 7.4 + rows[i][1], s * 6.2, rows[i][0], rows[i + 1][0], rows[i + 1][1] - rows[i][1], lead + ("+0.05" if i % 2 else ""), 18)
        for x in (-1, 1): p.dome(x * 6.3, 6.2, s * 9.6, 2.3, lead, G)
        p.arcade(0, s * 11.6, 15, 4.2, 7, buff, .3); p.roof("shed" if s > 0 else "shed", 0, 4.6, s * 10.6, 16, 2.6, .5, lead, buff)
        p.push(s * 7.3, 8.6, 0, 90 * s)
        for row in range(2):
            for j in range(5 + (1 - row) * 2): p.pane(0, 0, 0, 0, 1, 0, (j - (4 + (1 - row) * 2) / 2) * 1.5, .3 + row * 1.35, .8, 1.0, "W#5a7488", .05)
        p.pop()
    p.cyl(0, 11.3, 0, 7.0, 6.9, 1.9, buff, 24)
    for i in range(24):
        a = math.tau * (i + .5) / 24
        p.push(math.sin(a) * 6.95, 11.5, math.cos(a) * 6.95, math.degrees(a)); p.box(0, 0, 0, .8, 1.3, .1, "W#5a7488"); p.box(.9, -.2, .1, .5, 1.7, .5, wall); p.pop()
    rows = [(7.1, 0), (6.8, 1.6), (5.6, 3.2), (3.6, 4.5), (1.5, 5.1), (.1, 5.3)]
    for i in range(5): p.cyl(0, 13.2 + rows[i][1], 0, rows[i][0], rows[i + 1][0], rows[i + 1][1] - rows[i][1], lead + ("+0.06" if i % 2 else ""), 24)
    p.cyl(0, 18.5, 0, .1, .05, 1.8, G, 6); p.ring(0, 20.6, 0, .42, .11, G, 10, "z", -1.1, 4.2)
    for i, (x, z) in enumerate(((-15.5, 14), (15.5, 14), (-15.5, -14), (15.5, -14))):
        c = "D#c98a6a" if i == 1 else "D#ece4d4"
        p.box(x, .3, z, 3.0, 4.2, 3.0, c); p.cyl(x, 4.5, z, 1.25, 1.0, 13, c, 12)
        for y in (11, 15.5): p.cyl(x, y, z, 1.1, 1.65, .5, c, 12); p.cyl(x, y + .5, z, 1.65, 1.65, .5, "D#f4eee0", 12)
        p.cyl(x, 17.5, z, .85, .8, 1.6, c, 12); p.cyl(x, 19.1, z, 1.0, .05, 4.2, lead, 12); p.cyl(x, 23.2, z, .07, .03, 1.0, G, 5); p.solid(x, .3, z, 3, 60, 3)
    for x in (-18, -9, 9, 18): p.tree(x, 17.6, 4.4, "cypress")
    p.cyl(0, .3, 16.2, 2.4, 2.3, .5, "#d8cfba", 14); p.cyl(0, .62, 16.2, 2.1, 2.1, .2, "#5fb3c8", 14); p.solid(0, .3, 16.2, 4.4, .7, 4.4)
    return p


def burj_khalifa():
    p = Pen(); g1, g2, steel = "D#a9c0cc", "D#8fabba", "D#dfe7ea"
    plaza(p, 19.4, 17.4, "#d8d0c0")
    p.box(0, .16, 6.4, 17, .1, 3.8, "#48a8c4")
    for z in (4.4, 8.4): p.box(0, .16, z, 17.4, .35, .25, "#e6e0d2")
    for i in range(9): p.beam(-7.6 + i * 1.9, .2, 6.4, -7.6 + i * 1.9, 2.0 + 1.6 * math.sin(math.pi * (i + .5) / 9), 6.4, .12, "#e6f7fb")
    # Three wings that step back in a spiral, tier by tier.
    tiers = 15
    for w in range(3):
        a = math.radians(90 + w * 120)
        reach = 6.2
        y = .16; h = 2.5
        k = 0
        for t in range(5):
            top = 5.5 + (t * 3 + w) * 2.75
            r0 = reach - t * 1.12
            x, z = math.cos(a) * r0 * .5, -math.sin(a) * r0 * .5
            p.push(x, .16, z - 1.6, math.degrees(a) - 90)
            p.box(0, 0, 0, 2.4 - t * .16, top, r0, g1 if t % 2 else g2)
            for j in range(int(top / 2.2)): p.box(0, 1.0 + j * 2.2, 0, 2.46 - t * .16, .16, r0 + .06, steel)
            for s in (-.7, 0, .7): p.box(s * (1 - t * .06), 0, 0, .08, top, r0 + .1, steel)
            p.pop()
            ex, ez = math.cos(a) * r0, -math.sin(a) * r0 - 1.6
            p.cyl(ex, .16, ez, 1.16 - t * .08, 1.16 - t * .08, top, g2 if t % 2 else g1, 10)
            for j in range(int(top / 4.4)): p.cyl(ex, 2 + j * 4.4, ez, 1.2 - t * .08, 1.2 - t * .08, .16, steel, 10)
    p.cyl(0, .16, -1.6, 1.7, 1.5, 44, g1, 12); p.cyl(0, 44, -1.6, 1.2, 1.0, 5.5, g2, 10); p.cyl(0, 49.5, -1.6, .75, .55, 5, g1, 8)
    p.cyl(0, 54.5, -1.6, .36, .22, 5, steel, 8); p.cyl(0, 59.5, -1.6, .15, .04, 5, steel, 6); p.blob(0, 64.5, -1.6, .16, .16, .16, "L#ff5040")
    for y in (12, 22, 32, 41): p.cyl(0, y, -1.6, 1.78, 1.78, .5, "W#6f8f9f", 12)
    p.solid(0, 0, -1.6, 9.5, 60, 9.5)
    lamps(p, (-9, 4), (9, 4), (-9, -7.8), (9, -7.8))
    for x, z in ((-8, 0), (8, 0), (-8, -5), (8, -5)): p.tree(x, z, 4.6, "palm")
    return p


def fuji_view():
    """The terrace that looks at the mountain; the mountain itself is land."""
    p = Pen(); wood = "#8a5a36"
    p.box(0, 0, 0, 15, .3, 10, "#cfc4ad", True); p.box(0, .3, -2.4, 9, .3, 4.6, wood, True)
    red = "D#c8402f"
    for s in (-1, 1):
        p.cyl(s * 2.6, .3, 3.2, .3, .24, 5.0, red, 10, True); p.cyl(s * 2.6, .3, 3.2, .42, .42, .5, "#33363b", 10)
        p.box(s * 5.6, .3, 3.9, 1.0, .6, 1.0, S, True); p.cyl(s * 5.6, .9, 3.9, .24, .2, 1.0, S, 6); p.box(s * 5.6, 1.9, 3.9, .8, .6, .8, "L#ffe9b0"); p.fru(s * 5.6, 2.5, 3.9, 1.3, 1.3, .2, .2, .5, SD)
    p.box(0, 4.2, 3.2, 6.0, .34, .3, red); p.box(0, 5.2, 3.2, 7.4, .36, .42, red); p.box(0, 5.56, 3.2, 7.9, .16, .56, "#33363b"); p.box(0, 4.5, 3.2, .4, .7, .24, red)
    for x in (-3, 0, 3): p.box(x, .6, -3.6, 2.0, .42, .5, wood + "+0.1", True)
    p.cyl(3.8, .6, -1.0, .06, .06, 1.1, "#33363b", 6); p.beam(3.8, 1.75, -.7, 3.8, 1.95, -1.4, .22, "#2f6fae")
    for x in (-6.5, 6.5): p.tree(x, -3.4, 5, "cherry"); p.tree(x, 1, 4.4, "cherry")
    return p


# --- Africa ------------------------------------------------------------------

def pyramids():
    p = Pen()
    def one(x, z, w, h, cap):
        k = int(h / .9)
        for i in range(k):
            a = 1 - i / k; s = w * a
            p.fru(x, i * h / k, z, s, s, s - w / k * .55, s - w / k * .55, h / k, ("D#d9b878", "D#cfab68", "D#e0c38a")[i % 3] if i < k * cap else "D#ece2c8")
        for i in range(6): p.solid(x, i * h / 6, z, w * (1 - i / 6) * .96, h / 6, w * (1 - i / 6) * .96)
    one(-2, -11, 26, 17, 1); one(10, 12, 18, 12.5, .8); one(-10.5, 17, 9.5, 6.4, 1)
    for i, (x, z) in enumerate(((-15, 10), (-15, 14.5), (-15, 19))): one(x - 1.2, z, 3.2, 2.1, 1)
    # The Sphinx, looking east to the town.
    c, d = "D#d2ac6c", "D#b98f52"
    x, z = 16.5, -4
    p.box(x - 2.5, 0, z, 7, 2.2, 2.6, c, True); p.blob(x - 5.4, 1.4, z, 1.4, 1.5, 1.6, c, .05, 3)
    for s in (-1, 1): p.box(x + 2.4, 0, z + s * .85, 4.2, .8, .8, d, True)
    p.box(x + .4, 0, z, 1.6, 3.4, 2.2, c)
    p.fru(x + .6, 3.0, z, 1.5, 2.5, 1.2, 1.6, 2.0, d); p.blob(x + 1.0, 4.0, z, .8, 1.0, .8, c); p.box(x + 1.68, 3.9, z, .16, .4, .24, d)
    for s in (-1, 1): p.blob(x + 1.68, 4.3, z + s * .3, .1, .1, .14, "#4a3a2a")
    return p


def hassan_ii_mosque():
    p = Pen(); wall, green, trim = "D#efe6d2", "D#2f7f6a", "D#d8c49a"
    p.box(0, 0, 2, 40, .4, 36, "#ddd3bf", True)
    for i in range(6):
        for j in range(5): p.box(-14 + i * 5.6, .4, 7.5 + j * 2.6, .18 + 4.4, .02, 1.4, "#c9b893" if (i + j) % 2 else "#a9c0b8")
    p.box(0, .4, -4, 26, 7.4, 14, wall); p.box(0, 7.8, -4, 26.6, .4, 14.6, trim)
    p.box(0, 8.2, -4, 17, 2.2, 9.4, wall); p.roof("hip", 0, 10.4, -4, 18, 10.4, 2.4, green)
    for s in (-1, 1):
        p.roof("shed" if s > 0 else "hip", s * 10.8, 8.2, -4, 5, 13.6, 1.1, green)
        p.box(s * 13.6, .4, 3.2, 3.6, 5.0, 5.0, wall); p.roof("hip", s * 13.6, 5.4, 3.2, 4.2, 5.6, 1.5, green)
    for j in range(7):
        x = (j - 3) * 3.5; w = 1.3 if j == 3 else .95
        p.face([(x - w - .3, .4, 3.06), (x + w + .3, .4, 3.06), (x + w + .3, 5.9, 3.06), (x - w - .3, 5.9, 3.06)], (x, 3, 0), "D#cdb98c")
        pts = [(x - w, .4, 3.1), (x + w, .4, 3.1), (x + w, 3.8, 3.1)] + [(x + math.cos(a) * w * 1.06, 3.9 + math.sin(a) * w * 1.1, 3.1) for a in (0, .6, 1.2, 1.57, 1.94, 2.54, 3.14)] + [(x - w, 3.8, 3.1)]
        p.face(pts, (x, 3, 0), "D#6a8f86" if j % 2 else "W#5f7f8a")
        p.box(x, 6.3, 3.08, 2.6, .8, .08, green)
    # The minaret, square and very tall.
    x, z = 0, -13
    p.box(x, .4, z, 6.4, 27, 6.4, wall); p.box(x, .4, z, 6.8, 1.2, 6.8, trim)
    for a in range(4):
        p.push(x, 0, z, a * 90)
        for y, h in ((4, 5), (11, 5.4), (18.4, 6)):
            p.box(0, y, 3.24, 4.6, h, .06, "D#d3bf92")
            for i in range(3):
                for j in range(int(h / 1.2)): p.push(-1.45 + i * 1.45, y + .75 + j * 1.15, 3.3, 0, 0, 45); p.box(0, -.36, 0, .72, .72, .05, green if (i + j) % 2 else "D#efe6d2"); p.pop()
        p.box(0, 25, 3.24, 6.0, 1.5, .08, green)
        for i in range(6): p.box(-2.75 + i * 1.1, 27.7, 3.0, .6, .8, .3, wall)
        p.pop()
    p.box(x, 27.4, z, 6.8, .3, 6.8, trim); p.box(x, 27.7, z, 3.4, 5.4, 3.4, wall); p.box(x, 31.4, z, 3.5, 1.0, 3.5, green); p.box(x, 33.1, z, 3.7, .3, 3.7, trim)
    p.dome(x, 33.4, z, 1.5, green)
    for i in range(3): p.blob(x, 35.8 + i * .8, z, .34 - i * .08, .34 - i * .08, .34 - i * .08, G)
    p.solid(0, .4, -5, 31, 60, 17)
    # Arcade round the square.
    for s in (-1, 1): p.push(s * 18.6, .4, 9, 90); p.arcade(0, 0, 17, 3.4, 7, wall); p.box(0, 3.7, 0, 17.6, .3, 1.2, green); p.pop()
    p.cyl(0, .4, 13.5, 1.9, 1.8, .5, "D#cfe0d8", 12, True); p.cyl(0, .7, 13.5, 1.6, 1.6, .22, "#5fb3c8", 12)
    return p


def table_view():
    p = Pen()
    p.box(0, 0, 0, 14, .3, 10, "#c9bfa8", True); p.box(-3.6, .3, -1.2, 5.4, 3.0, 4.6, W, True); p.box(-3.6, 3.3, -1.2, 6.2, .3, 5.4, "#c8402f")
    p.shop(-3.6, 1.14, 4.4, "#2f6fae")
    # Cable and its round car, on the way up to the flat top.
    p.box(3.6, .3, -3.6, 1.4, 5.2, 1.4, "#8a9298", True); p.beam(3.0, 5.4, -3.6, 3.0, 24, -50, .1, "#33363b"); p.beam(4.2, 5.4, -3.6, 4.2, 24, -50, .1, "#33363b")
    p.cyl(3.0, 7.6, -16.5, 1.3, 1.3, 1.9, "D#d8473b", 14); p.cyl(3.0, 8.3, -16.5, 1.34, 1.34, .7, "W#8fc3cc", 14); p.beam(3.0, 9.5, -16.5, 3.0, 10.6, -16.5, .16, "#33363b")
    p.box(4.6, .3, 2.6, 3.6, 2.9, .24, "#d9a441", True); p.box(4.6, .7, 2.6, 2.9, 2.1, .3, "#8fc3dc")
    for x in (-5.6, 1.6): p.box(x, .3, 3.6, 1.8, .45, .5, "#8a5a36", True)
    for i in range(5): p.blob(-6 + i * .8, .6, 4.5, .4, .4, .3, "F#7f9a5a", .1, i); p.blob(-6 + i * .8, 1.0, 4.5, .18, .2, .18, "#e36a8a")
    return p


# --- Europe ------------------------------------------------------------------

def elizabeth_tower():
    p = Pen(); st, gold, roof = "D#dccb9c", "D#cfa349", "D#4f6a66"
    plaza(p, 11.6, 11.6, "#b8b2a6")
    p.box(0, .16, 0, 5.4, 1.0, 5.4, st + "-0.1"); p.box(0, 1.16, 0, 4.6, 18, 4.6, st); p.solid(0, .16, 0, 5.2, 28, 5.2)
    for a in range(4):
        p.push(0, 0, 0, a * 90)
        for x in (-2.15, 2.15): p.box(x, .5, 2.15, .62, 19.4, .62, st + "+0.06")
        for i in range(5):
            x = -1.32 + i * .66
            p.box(x, 1.6, 2.33, .14, 17, .12, st + "+0.08")
        for y in range(6):
            p.box(0, 4 + y * 2.7, 2.34, 3.9, .22, .14, st + "-0.12")
            for i in range(4): p.box(-.99 + i * .66, 4.6 + y * 2.7, 2.32, .26, 1.5, .06, "W#4a5f68")
        p.pane(0, 0, 0, 0, 1, 2.3, 0, .2, 1.4, 2.4, "#4a3a2a", .06)
        # The clock face.
        p.box(0, 19.0, 2.4, 5.0, 4.9, .3, st + "+0.04"); p.box(0, 19.3, 2.52, 4.3, 4.3, .12, gold)
        disc(p, 0, 21.45, 2.66, 2.0, "#26323f"); disc(p, 0, 21.45, 2.69, 1.8, "L#fbf4dc")
        for i in range(12):
            t = math.tau * i / 12; p.beam(math.cos(t) * 1.45, 21.45 + math.sin(t) * 1.45, 2.72, math.cos(t) * 1.7, 21.45 + math.sin(t) * 1.7, 2.72, .09, "#26323f")
        p.beam(0, 21.45, 2.76, .62, 22.3, 2.76, .15, "#26323f"); p.beam(0, 21.45, 2.76, -.2, 20.0, 2.76, .1, "#26323f"); disc(p, 0, 21.45, 2.8, .16, gold)
        # Belfry.
        for i in range(6): p.box(-1.9 + i * .76, 24.2, 2.1, .24, 2.2, .3, st)
        p.box(0, 24.2, 1.8, 4.2, 2.2, .1, "W#5a4a34"); p.pop()
    p.box(0, 23.9, 0, 5.4, .3, 5.4, gold); p.box(0, 26.4, 0, 5.0, .3, 5.0, gold)
    p.fru(0, 26.7, 0, 4.7, 4.7, 2.5, 2.5, 3.2, roof)
    for a in range(4): p.push(0, 0, 0, a * 90); p.box(0, 27.3, 2.0, .8, 1.0, .5, gold); p.pop()
    p.box(0, 29.9, 0, 2.7, .2, 2.7, gold); p.box(0, 30.1, 0, 2.2, 1.3, 2.2, "L#ffe6a0"); p.box(0, 31.4, 0, 2.7, .2, 2.7, gold)
    p.fru(0, 31.6, 0, 2.5, 2.5, .2, .2, 4.4, roof); p.cyl(0, 36, 0, .09, .03, 1.5, gold, 6); p.blob(0, 36.6, 0, .2, .2, .2, gold)
    lamps(p, (-5, -5), (5, -5), (-5, 5), (5, 5))
    for x in (-4.4, 4.4): p.box(x, .16, 0, 1.0, .7, 5, "F#4c8f47", True)
    return p


def eiffel_tower():
    p = Pen(); i1, i2 = "D#8a6a48", "D#75583b"
    plaza(p, 17.6, 17.6, "#d3c8b2")
    p.box(0, .16, 0, 5.4, .05, 17.2, "F#6fae55")
    def leg(y): # half distance of the leg's middle and its width
        t = y / 44
        return 6.1 * math.exp(-3.1 * t) + .12, max(2.5 * math.exp(-2.6 * t), .3)
    ys = [0, 2.6, 5.2, 8.0, 10.6, 13.2, 16.0]
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.box(sx * 6.1, .16, sz * 6.1, 3.2, .7, 3.2, "D#b8ab95", True); p.solid(sx * 5.6, 0, sz * 5.6, 2.6, 8, 2.6)
            for a, b in zip(ys, ys[1:]):
                (ca, wa), (cb, wb) = leg(a), leg(b)
                q = lambda c, w, y: [(sx * (c + u * w / 2), y + .6, sz * (c + v * w / 2)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                lo, hi = q(ca, wa, a), q(cb, wb, b)
                for j in range(4):
                    p.beam(*lo[j], *hi[j], .26, i1); k = (j + 1) % 4
                    p.beam(*lo[j], *hi[k], .11, i2); p.beam(*lo[k], *hi[j], .11, i2); p.beam(*hi[j], *hi[k], .14, i1)
    # Arches between the feet.
    for a in range(4):
        p.push(0, 0, 0, a * 90)
        for r, t in ((4.7, .3), (4.2, .16)): 
            for i in range(10):
                u, v = math.pi * i / 10, math.pi * (i + 1) / 10
                p.beam(math.cos(u) * r, 2.6 + math.sin(u) * r * .98, 4.6, math.cos(v) * r, 2.6 + math.sin(v) * r * .98, 4.6, t, i1)
        p.pop()
    for y, w, h in ((8.4, 9.6, .9), (16.2, 5.2, .8)):
        p.box(0, y, 0, w, h, w, i1); p.box(0, y + h, 0, w + .7, .18, w + .7, i2); p.solid(0, y, 0, w, h, w)
        for a in range(4):
            p.push(0, 0, 0, a * 90); p.box(0, y + .15, w / 2 + .02, w - .6, h - .35, .06, "W#a98a5c")
            for i in range(int(w)): p.box(-w / 2 + .5 + i, y + h + .18, w / 2 + .3, .07, .5, .07, i2)
            p.pop()
    # The slender upper part.
    ys = [17.2 + i * 2.55 for i in range(10)]
    for a, b in zip(ys, ys[1:]):
        wa, wb = [4.2 * math.exp(-(y - 17.2) / 13.5) + .25 for y in (a, b)]
        q = lambda w, y: [(u * w / 2, y, v * w / 2) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        lo, hi = q(wa, a), q(wb, b)
        for j in range(4):
            k = (j + 1) % 4; p.beam(*lo[j], *hi[j], .22, i1); p.beam(*lo[j], *hi[k], .1, i2); p.beam(*lo[k], *hi[j], .1, i2); p.beam(*hi[j], *hi[k], .12, i1)
    y = ys[-1]
    p.box(0, y, 0, 2.0, .7, 2.0, i1); p.box(0, y + .1, 0, 2.06, .4, 2.06, "W#a98a5c"); p.dome(0, y + .7, 0, .62, i2, i1); p.cyl(0, y + 1.4, 0, .12, .04, 4.2, i1, 6); p.blob(0, y + 1.6, 0, .32, .3, .32, "L#fff0b8")
    lamps(p, (-8.2, 0), (8.2, 0), (-3.4, 8.2), (3.4, 8.2))
    for x in (-3.6, 3.6):
        for z in (-7.4, 7.0): p.box(x, .16, z, 1.0, .5, 1.6, "F#4c8f47")
    return p


def colosseum():
    p = Pen(); st, sh, dk = "D#dcc7a0", "D#c9b189", "#5a4a3a"
    RX, RZ = 9.6, 7.7; k = 28
    p.cyl(0, 0, 0, 1, 1, .01, "#cfc0a0", 6)
    pt = lambda i, q, y: (math.cos(math.tau * i / k) * RX * q, y, math.sin(math.tau * i / k) * RZ * q)
    p.face([pt(i, .99, .06) for i in range(k)], (0, -9, 0), "#d9c8a4")
    for i in range(k):
        high = 4 if 9 <= i <= 23 else 3 if i in (7, 8, 24, 25) else 2 if i in (4, 5, 6, 26, 27) else 2
        m = i + .5
        for f in range(high):
            y0, h = f * 2.6, 2.6
            a, b = pt(i, 1, y0), pt(i + 1, 1, y0); A, B = pt(i, 1, y0 + h), pt(i + 1, 1, y0 + h)
            p.face([a, b, B, A], (0, y0 + 1, 0), st if (i + f) % 2 else sh)
            # Openings: arches below, small windows on top.
            mix = lambda s, t, u: (s[0] + (t[0] - s[0]) * u, s[1], s[2] + (t[2] - s[2]) * u)
            o = 1.006
            def at(u, y): x, _, z = mix(pt(i, o, 0), pt(i + 1, o, 0), u); return (x, y, z)
            if f < 3: p.face([at(.26, y0 + .2), at(.74, y0 + .2), at(.74, y0 + 1.5), at(.66, y0 + 1.9), at(.5, y0 + 2.05), at(.34, y0 + 1.9), at(.26, y0 + 1.5)], (0, y0 + 1, 0), "W#6a543c" if (i + f) % 3 else dk)
            else: p.face([at(.4, y0 + .9), at(.6, y0 + .9), at(.6, y0 + 1.5), at(.4, y0 + 1.5)], (0, y0 + 1, 0), dk)
            p.beam(*pt(i, 1.012, y0 + h), *pt(i + 1, 1.012, y0 + h), .26, st + "+0.1")
            p.beam(*pt(i, 1.012, y0), *pt(i, 1.012, y0 + h), .3, st + "+0.06")
            ia, ib = pt(i, .86, y0), pt(i + 1, .86, y0)
            p.face([ia, ib, pt(i + 1, .86, y0 + h), pt(i, .86, y0 + h)], pt(m, 1.3, y0), sh + "-0.1")
        y = high * 2.6
        p.face([pt(i, 1, y), pt(i + 1, 1, y), pt(i + 1, .86, y), pt(i, .86, y)], (0, -20, 0), st + "+0.08")
        # Broken ends of the outer wall show their thickness.
        for j in (i, i + 1):
            p.sheet([pt(j, 1, 0), pt(j, 1, y), pt(j, .86, y), pt(j, .86, 0)], sh + "-0.05")
        # Seats step down to the arena.
        for s in range(4):
            q0, q1, ys = .86 - s * .1, .76 - s * .1, 4.4 - s * 1.05
            p.face([pt(i, q0, ys), pt(i + 1, q0, ys), pt(i + 1, q1, ys), pt(i, q1, ys)], (0, -20, 0), sh if (i + s) % 2 else sh + "+0.07")
            p.face([pt(i, q1, ys), pt(i + 1, q1, ys), pt(i + 1, q1, ys - 1.05), pt(i, q1, ys - 1.05)], pt(m, 2, ys), sh + "-0.15")
        if i % 2 == 0:
            x, _, z = pt(m, .93, 0); p.solid(x, 0, z, 2.3, high * 2.6, 2.3)
    for i in range(7): p.box(-3 + i, .06, 0, .22, 1.0, 5.6 - abs(i - 3) * .9, "D#a8906a")
    p.box(0, .06, 0, 7.2, .8, .22, "D#a8906a")
    return p


def matterhorn_view():
    p = Pen(); wood = "#7a4a2a"
    p.box(0, 0, 0, 15, .3, 10, "#b8b2a6", True)
    p.box(-3.8, .3, -1.6, 5.6, 1.4, 4.6, "#c9c2b2", True); p.box(-3.8, 1.7, -1.6, 5.6, 2.4, 4.6, wood, True)
    p.roof("front", -3.8, 4.1, -1.6, 7.4, 6.4, 2.0, "#5f5a55", wood)
    for x in (-5.4, -3.8, -2.2):
        p.pane(0, x, 1.7, -1.6, 1, 2.3, 0, .8, .9, 1.0, "W#8fb3bf", .05); p.box(x, 2.2, .8, 1.2, .24, .3, "#8a5a36"); p.blob(x, 2.55, .85, .55, .16, .16, "#d8303f", .1, int(x * 9))
    p.beam(2, 1.4, -1, 6.8, 1.4, -1, .1, "#33363b")
    # Cog railway carriage at rest below the mountain.
    p.box(3.8, .3, -2.4, 6.2, .12, 2.4, "#8a8580"); p.box(3.8, .7, -2.4, 5.6, 1.9, 1.9, "D#c8402f", True); p.box(3.8, 1.4, -2.4, 5.66, .7, 1.94, "W#8fc3cc"); p.box(3.8, 2.6, -2.4, 5.8, .16, 2.1, "#e9e5da")
    for x in (2, 5.6): p.push(x, 0, -2.4, 90); p.wheels(.8, .32, (-.4, .4)); p.pop()
    p.cyl(5.6, .3, 3.0, .06, .06, 1.1, "#33363b", 6); p.beam(5.6, 1.5, 3.3, 5.6, 1.7, 2.6, .22, "#c8402f")
    for x in (-5.6, 0, 3): p.box(x, .3, 3.6, 1.8, .45, .5, wood, True)
    for x in (-7, 7): p.tree(x, -4, 6, "pine")
    return p


# --- The Americas ------------------------------------------------------------

def statue_of_liberty():
    p = Pen(); st, cu, cd = "D#cdbfa6", "D#7fb5a0", "D#6da38f"
    p.box(0, 0, 0, 15.6, .3, 15.6, "#8fb36a", True)
    pts = [(math.cos(math.tau * i / 22 - math.pi / 2) * (7.4 if i % 2 == 0 else 5.4), math.sin(math.tau * i / 22 - math.pi / 2) * (7.4 if i % 2 == 0 else 5.4)) for i in range(22)]
    for i in range(22):
        a, b = pts[i], pts[(i + 1) % 22]
        p.face([(a[0], .3, a[1]), (b[0], .3, b[1]), (b[0] * .94, 2.2, b[1] * .94), (a[0] * .94, 2.2, a[1] * .94)], (0, 1, 0), st + "-0.08")
        p.face([(a[0] * .94, 2.2, a[1] * .94), (b[0] * .94, 2.2, b[1] * .94), (0, 2.2, 0)], (0, -5, 0), "#c9bda4")
    p.solid(0, .3, 0, 11, 1.9, 11)
    p.fru(0, 2.2, 0, 6.4, 6.4, 5.4, 5.4, 2.6, st); p.box(0, 4.8, 0, 5.8, .3, 5.8, st + "+0.1"); p.fru(0, 5.1, 0, 4.8, 4.8, 3.9, 3.9, 6.6, st)
    for a in range(4):
        p.push(0, 0, 0, a * 90)
        for x in (-1.0, 0, 1.0): p.box(x, 7.2, 2.1, .55, 2.6, .5, "W#6a6050")
        p.box(0, 2.2, 3.15, 1.2, 1.9, .2, "#5a4a3a"); p.pop()
    p.box(0, 11.7, 0, 4.8, .5, 4.8, st + "+0.1"); p.solid(0, 2.2, 0, 5.4, 26, 5.4)
    # Robe with folds.
    y = 12.2
    rows = [(1.55, 0), (1.45, 2.4), (1.3, 4.6), (1.2, 6.6), (1.1, 7.8), (.62, 8.8)]
    for i in range(5):
        (a, h0), (b, h1) = rows[i], rows[i + 1]
        p.cyl(0, y + h0, 0, a, b, h1 - h0, cu if i % 2 else cd, 14)
    for i in range(12):
        a = math.tau * i / 12
        p.beam(math.cos(a) * 1.55, y, math.sin(a) * 1.55, math.cos(a + .18) * 1.18, y + 6.8, math.sin(a + .18) * 1.18, .24, cd if i % 2 else cu + "+0.08")
    p.beam(-1.1, y + 7.6, .5, 1.3, y + 3.4, 1.15, .4, cu + "+0.06"); p.beam(-1.0, y + 7.2, .7, 1.2, y + 2.6, 1.3, .3, cd)
    # The torch arm.
    p.beam(-.75, y + 8.0, 0, -1.5, y + 10.6, .1, .7, cu); p.beam(-1.5, y + 10.6, .1, -1.62, y + 13.4, .2, .52, cu)
    p.cyl(-1.65, y + 13.3, .2, .2, .62, .7, cd, 10); p.cyl(-1.65, y + 14.0, .2, .66, .66, .18, cu, 10); p.cyl(-1.65, y + 14.2, .2, .3, .4, .4, cd, 8); p.blob(-1.65, y + 15.1, .2, .42, .72, .42, "L#ffc94f")
    # The other arm holds the tablet.
    p.beam(.8, y + 8.0, .1, 1.5, y + 6.0, .5, .62, cu); p.beam(1.5, y + 6.0, .5, .9, y + 5.6, 1.2, .5, cu)
    p.push(1.0, y + 5.4, 1.35, -14, -12, -12); p.box(0, 0, 0, 1.3, 2.0, .28, cd); p.pop()
    p.cyl(0, y + 8.7, 0, .42, .38, .6, cu, 9); p.blob(0, y + 9.85, 0, .66, .82, .7, cu); p.blob(0, y + 9.9, -.28, .74, .78, .62, cd)
    p.box(0, y + 9.72, .66, .14, .34, .16, cd)
    for s in (-1, 1): p.blob(s * .26, y + 10.0, .6, .09, .07, .06, "#3f6558")
    p.cyl(0, y + 10.3, 0, .8, .84, .34, cu + "+0.05", 14)
    for i in range(7):
        a = math.pi * (i + .5) / 7; p.beam(math.cos(a) * .7, y + 10.6, .3 * math.sin(a), math.cos(a) * 1.75, y + 10.6 + math.sin(a) * 1.2, .35, .15, cu + "+0.05")
    for x, z in ((-6.6, 6.6), (6.6, 6.6), (-6.6, -6.6), (6.6, -6.6)): p.tree(x, z, 3.4)
    return p


def cn_tower():
    p = Pen(); c, d = "D#d3d3cc", "D#bfc0ba"
    plaza(p, 15.6, 15.6, "#c4bfb2")
    p.cyl(0, .16, 0, 6.2, 6.0, 2.4, "D#dfe3e4", 20, True); p.cyl(0, .7, 0, 6.24, 6.1, 1.2, GLASS, 20); p.cyl(0, 2.56, 0, 6.5, 6.3, .3, "#9aa3a8", 20)
    for w in range(3):
        p.push(0, 0, 0, 30 + w * 120)
        p.face([(-.6, 2.8, 4.4), (.6, 2.8, 4.4), (.45, 30, 1.2), (-.45, 30, 1.2)], (0, 10, -9), c)
        for s in (-1, 1): p.face([(s * .6, 2.8, 4.4), (s * .75, 2.8, 0), (s * .6, 30, 0), (s * .45, 30, 1.2)], (0, 10, 0), d)
        p.pop()
    p.cyl(0, 2.8, 0, 1.6, 1.0, 27.4, c, 6); p.solid(0, 2.8, 0, 3.6, 40, 3.6)
    p.cyl(0, 29.4, 0, 1.4, 3.5, 1.0, "D#e9ecec", 20); p.cyl(0, 30.4, 0, 3.9, 3.9, .7, "D#f4f4f0", 20); p.cyl(0, 31.1, 0, 3.6, 3.6, .8, GLASS, 20); p.cyl(0, 31.9, 0, 3.75, 3.6, .3, "D#c8402f", 20)
    p.cyl(0, 32.2, 0, 3.3, 3.2, .8, GLASS, 20); p.cyl(0, 33.0, 0, 3.4, 2.0, .7, "D#dfe3e4", 20); p.cyl(0, 33.7, 0, 1.3, .8, 1.4, d, 10)
    p.cyl(0, 35.1, 0, .85, .75, 8.4, c, 10); p.cyl(0, 43.5, 0, .9, 1.35, .5, "D#e9ecec", 14); p.cyl(0, 44.0, 0, 1.35, 1.35, .7, GLASS, 14); p.cyl(0, 44.7, 0, 1.4, .7, .5, d, 14)
    for i in range(5): p.cyl(0, 45.2 + i * 2.2, 0, .42 - i * .075, .4 - i * .075, 2.2, "D#f4f4f0" if i % 2 else "D#d8473b", 8)
    p.blob(0, 56.4, 0, .16, .16, .16, "L#ff5040")
    lamps(p, (-7, -7), (7, -7), (-7, 7), (7, 7))
    for x, z in ((-6.8, -3), (6.8, -3), (-6.8, 3), (6.8, 3)): p.tree(x, z, 3.8, "maple")
    return p


def chichen_itza():
    p = Pen(); st = ["D#cfc4a6", "D#c2b694", "D#d8ceb2"]
    p.box(0, 0, 0, 17.6, .12, 17.6, "#8fb36a")
    y = .12; w = 16.0; h = 1.12
    for i in range(9):
        p.fru(0, y, 0, w, w, w - .5, w - .5, h, st[i % 3]); p.box(0, y + h - .16, 0, w - .3, .16, w - .3, st[2]); p.solid(0, y, 0, w - .2, h, w - .2)
        for a in range(4):
            p.push(0, 0, 0, a * 90)
            for s in (-1, 1):
                for j in range(3): p.box(s * (2.1 + j * (w / 2 - 2.6) / 3), y + .22, w / 2 - .12, .8, .5, .1, st[1] + "-0.1")
            p.pop()
        y += h; w -= 1.32
    top = y
    for a in range(4):
        p.push(0, 0, 0, a * 90); k = 19
        for i in range(k): p.box(0, .12, 8.7 - i * .262, 2.4, (i + 1) * (top - .12) / k, .28, st[2] if i % 2 else st[0], True)
        for s in (-1, 1):
            p.face([(s * 1.2, .12, 8.75), (s * 1.6, .12, 8.75), (s * 1.6, top + .15, 3.7), (s * 1.2, top + .15, 3.7)], (0, 0, 0), st[1])
            p.face([(s * 1.6, .12, 8.75), (s * 1.6, .12, 3.7), (s * 1.6, top + .15, 3.7)], (0, 1, 5), st[1] + "-0.1")
            if a == 0: p.blob(s * 1.4, .45, 8.5, .36, .34, .5, st[0]); p.blob(s * 1.4, .5, 8.72, .2, .12, .2, "#8f5a4a")
        p.pop()
    p.box(0, top, 0, 4.0, 2.5, 4.0, st[2]); p.box(0, top + 2.5, 0, 4.3, .4, 4.3, st[1]); p.box(0, top + 2.9, 0, 3.6, .5, 3.6, st[0]); p.solid(0, top, 0, 4, 3, 4)
    for a in range(4):
        p.push(0, 0, 0, a * 90); p.box(0, top, 2.0, 1.2, 1.9, .06, "#4a4034")
        if a == 0:
            for x in (-.3, .3): p.cyl(x, top, 2.06, .12, .12, 1.9, st[1], 7)
        p.pop()
    return p


def christ_the_redeemer():
    """On its hill west of the town; kept out of reach, and quiet."""
    p = Pen(); s1, s2, bk = "D#dcd9cd", "D#cfccbf", "D#6d6a66"
    p.box(0, 0, 0, 26, .4, 26, "#cfc4ad", True); p.box(0, .4, 0, 15, .5, 15, "#d8cfba", True)
    for a in range(4):
        p.push(0, .4, 0, a * 90)
        for i in range(3): p.box(0, 0, 7.7 + i * .35, 6, .4 - i * .13, .36, "#cfc4ad", True)
        for i in range(11):
            if abs(i - 5) > 2: p.box(-10 + i * 2, 0, 12.6, .3, .9, .3, "#b8b2a6", True)
        for s in (-1, 1): p.box(s * 8.6, .9, 12.6, 7.6, .14, .36, "#cfc8b6")
        p.pop()
    p.fru(0, .9, 0, 4.4, 4.4, 3.4, 3.4, 4.6, bk); p.box(0, 5.5, 0, 3.8, .3, 3.8, bk + "+0.15"); p.solid(0, .9, 0, 5, 60, 5)
    p.pane(0, 0, .9, 0, 2, 2.05, 0, .2, 1.2, 2.2, "#4a4440", .05)
    y = 5.8
    rows = [(1.5, 0), (1.42, 2.6), (1.3, 5.2), (1.22, 7.4), (1.3, 9.4), (1.0, 10.4), (.5, 10.9)]
    for i in range(6):
        (a, h0), (b, h1) = rows[i], rows[i + 1]
        p.push(0, y + h0, 0, 0, 0, 0, 1, 1, .78); p.cyl(0, 0, 0, a, b, h1 - h0, s1 if i % 2 else s2, 14); p.pop()
    for i in range(7):
        x = -1.0 + i * .333; p.beam(x * 1.25, y, 1.05 - abs(x) * .35, x * .8, y + 7.2, .92 - abs(x) * .25, .2, s2 if i % 2 else s1 + "+0.06")
    p.beam(-.9, y + 9.6, .7, .7, y + 4.6, 1.02, .26, s2)
    for s in (-1, 1):
        p.push(s * 3.5, y + 9.0, 0); p.fru(0, -.5, 0, 5.6, 1.1, 5.4, .8, 1.15, s1); p.pop()
        # Sleeves hang from the arms.
        p.face([(s * 1.0, y + 8.7, .5), (s * 5.7, y + 8.6, .45), (s * 5.4, y + 7.6, .35), (s * 1.2, y + 5.6, .5)], (0, y + 8, -5), s2)
        p.face([(s * 1.0, y + 8.7, -.5), (s * 5.7, y + 8.6, -.45), (s * 5.4, y + 7.6, -.35), (s * 1.2, y + 5.6, -.5)], (0, y + 8, 5), s2)
        p.face([(s * 1.2, y + 5.6, .5), (s * 5.4, y + 7.6, .35), (s * 5.4, y + 7.6, -.35), (s * 1.2, y + 5.6, -.5)], (0, y + 20, 0), s2 + "-0.1")
        p.box(s * 6.7, y + 8.75, 0, 1.0, .28, .6, s1)
    p.cyl(0, y + 10.7, 0, .42, .4, .7, s1, 9); p.blob(0, y + 12.1, .08, .68, .9, .74, s1); p.blob(0, y + 12.0, -.22, .82, 1.0, .72, s2); p.blob(0, y + 11.45, .5, .4, .4, .3, s2)
    for x, z in ((-11, -11), (11, -11)): p.tree(x, z, 6)
    lamps(p, (-11, 11), (11, 11))
    return p


def obelisk():
    p = Pen(); w, d = W, "D#dcd8cc"
    plaza(p, 13.6, 13.6, "#c9c2b2")
    p.box(0, .16, 0, 13, .04, 13, "F#6fae55"); p.box(0, .2, 0, 3.6, .02, 13, "#cfc4ad"); p.box(0, .21, 0, 13, .02, 3.6, "#cfc4ad")
    p.box(0, .16, 0, 5.4, .5, 5.4, d, True); p.box(0, .66, 0, 4.4, .5, 4.4, w, True)
    p.fru(0, 1.16, 0, 3.4, 3.4, 2.7, 2.7, 27, w); p.solid(0, 1.1, 0, 3.4, 31, 3.4); p.fru(0, 28.16, 0, 2.7, 2.7, 1.9, 1.9, 1.6, d); p.fru(0, 29.76, 0, 1.9, 1.9, .3, .3, 1.7, w)
    for i in range(9): p.box(0, 3.5 + i * 2.9, 0, 3.38 - (2.4 + i * 2.9) * .026 + .02, .06, 3.38 - (2.4 + i * 2.9) * .026 + .02, d)
    for a in range(4):
        p.push(0, 0, 0, a * 90)
        for x in (-.4, .4): p.pane(0, 0, 0, 0, 1, 1.36, x, 26.4, .44, .9, "W#4a5f68", .04)
        p.pane(0, 0, 0, 0, 1, 1.72, 0, 1.4, 1.0, 2.0, "#8a6a42" if a == 0 else d, .03)
        for x in (-4.4, 4.4):
            for j in range(4): p.blob(x + (j - 1.5) * .7, .4, 5.6, .34, .3, .3, ("#e36a8a", "#f4f1ea", "#f2c230", "#75aadb")[j], .1, j)
        p.pop()
    lamps(p, (-6, -6), (6, -6), (-6, 6), (6, 6))
    for x, z in ((-4.6, -4.2), (4.6, -4.2), (-4.6, 3.6), (4.6, 3.6)): p.tree(x, z, 3.8, "jacaranda")
    return p


# --- Oceania -----------------------------------------------------------------

def sydney_opera_house():
    p = Pen(); shell, rib, base = "D#f6f3ea", "D#e6e1d3", "D#c9a58c"
    p.box(0, 0, 0, 19.6, 1.1, 13.6, base); p.box(0, 1.1, -.4, 18.4, 1.0, 11.6, base + "+0.06")
    p.solid(0, 0, -.6, 19.6, 1.1, 12.2); p.solid(0, 1.1, -.6, 18.4, 1.0, 11.2)
    for i in range(7): p.box(-6.2, 0, 6.75 - i * .28, 6.4, .3 * (i + 1), .3, "#d3b39c", True)
    def sail(x, z, length, h, half, face):
        """Two spherical flanks that meet in a ridge; the mouth looks to `face`."""
        k, m = 7, 4
        def q(i, j, s):
            t = i / k; u = j / m
            ridge_x = length * (1 - (1 - t) ** 1.6)          # along the ridge from foot to tip
            ridge_y = h * math.sin(t * math.pi * .5) ** .9
            side = half * math.sin(math.pi * .5 * min(t * 1.35, 1)) * (1 - .12 * t)
            y = ridge_y * math.cos(u * math.pi * .5) ** .85 if u < 1 else 0
            zz = side * math.sin(u * math.pi * .5) ** 1.1
            back = ridge_x * (1 - u * .30)
            return (x + face * (back - length * .5), 2.1 + y, z + s * zz)
        for s in (-1, 1):
            for i in range(k):
                for j in range(m):
                    pts = [q(i, j, s), q(i + 1, j, s), q(i + 1, j + 1, s), q(i, j + 1, s)]
                    p.sheet(pts, shell if (i + j) % 2 else rib, "D#d6cdb9")
            for j in range(m): p.beam(*q(k, j, s), *q(k, j + 1, s), .16, rib)
        # Glass in the open mouth, set back a little.
        rim = [q(k - 1, j, 1) for j in range(m + 1)][::-1] + [q(k - 1, j, -1) for j in range(1, m + 1)]
        p.sheet([(a - face * .1, b * .97 + .05, c * 1.0) for a, b, c in rim], "W#6a7f7a")
    for z, s in ((-3.1, 1.0), (2.6, .82)):
        sail(-1.6, z, 5.6 * s, 8.8 * s, 2.7 * s, 1); sail(2.3, z, 5.2 * s, 11.2 * s, 2.9 * s, 1); sail(6.1, z, 4.4 * s, 7.0 * s, 2.4 * s, 1); sail(-4.7, z, 4.6 * s, 7.0 * s, 2.5 * s, -1)
        p.solid(1, 2.1, z, 13.5 * s, 5, 4.6 * s)
    sail(-7.4, 3.4, 2.4, 3.2, 1.2, 1); sail(-8.6, 3.4, 2.0, 2.6, 1.0, -1)
    lamps(p, (-9.2, 6.2), (9.2, 6.2))
    return p


def sky_tower():
    p = Pen(); c, d = "D#d8dbd8", "D#b9bfc0"
    plaza(p, 13.6, 13.6, "#c4bfb2")
    p.cyl(0, .16, 0, 4.6, 4.4, 2.6, W, 16, True); p.cyl(0, .9, 0, 4.64, 4.5, 1.2, GLASS, 16); p.cyl(0, 2.76, 0, 4.9, 4.7, .3, "#5f8f7a", 16)
    p.cyl(0, 3.0, 0, 1.35, 1.2, 23, c, 14, True)
    for i in range(8):
        a = math.tau * i / 8; p.beam(math.cos(a) * 3.4, 2.9, math.sin(a) * 3.4, math.cos(a) * 1.2, 7.4, math.sin(a) * 1.2, .5, d)
    for y in (11, 15, 19, 23): p.cyl(0, y, 0, 1.32, 1.3, .2, d, 14)
    p.cyl(0, 25.6, 0, 1.3, 2.7, 1.2, d, 18); p.cyl(0, 26.8, 0, 3.0, 3.0, .9, GLASS, 18); p.cyl(0, 27.7, 0, 3.15, 3.15, .25, c, 18); p.cyl(0, 27.95, 0, 2.9, 2.9, .9, GLASS, 18)
    p.cyl(0, 28.85, 0, 3.4, 3.4, .2, c, 18); p.ring(0, 29.5, 0, 3.3, .08, d, 18); p.cyl(0, 29.05, 0, 2.5, 2.2, 1.0, GLASS, 18); p.cyl(0, 30.05, 0, 2.6, 1.2, .7, d, 18)
    p.cyl(0, 30.7, 0, 1.0, .8, 3.6, c, 10); p.cyl(0, 34.3, 0, 1.25, 1.25, .8, GLASS, 12); p.cyl(0, 35.1, 0, 1.3, .7, .4, d, 12)
    for i in range(6): p.cyl(0, 35.5 + i * 2.3, 0, .5 - i * .075, .46 - i * .075, 2.3, "D#d8473b" if i % 2 else W, 8)
    p.blob(0, 49.4, 0, .15, .15, .15, "L#ff5040")
    for a in range(4):
        p.push(0, 0, 0, a * 90); p.tree(5.6, 5.6, 3.6); p.box(0, .16, 6.0, 3.4, .5, .8, "F#4c8f47", True); p.pop()
    lamps(p, (-5.8, 0), (5.8, 0))
    return p


MODELS = {f.__name__: f for f in (dome_of_the_rock, n_seoul_tower, merlion, wat_arun, great_wall, hagia_sophia, burj_khalifa, fuji_view, pyramids, hassan_ii_mosque,
    table_view, elizabeth_tower, eiffel_tower, colosseum, matterhorn_view, statue_of_liberty, cn_tower, chichen_itza, christ_the_redeemer, obelisk, sydney_opera_house, sky_tower)}

if __name__ == "__main__":
    import draw
    draw.save("data/models/landmarks.json", {k: f() for k, f in MODELS.items()})
    print({k: len(f().p) for k, f in MODELS.items()})
