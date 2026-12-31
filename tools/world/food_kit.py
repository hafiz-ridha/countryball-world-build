"""Pen strokes for food: crockery and what lies on it. A plate is about 0.6 m
wide, as large as a Countryball likes it. Every dish is put together from these
in food.py, so no two dishes are the same model in another colour."""
import math, random
from draw import Pen

WHITE, WOOD, LEAF, STEEL = "#f6f2e8", "#b9804f", "#4f9a45", "#aeb4b8"
R = random.Random


class F(Pen):
    def blob(self, x, y, z, rx, ry, rz, c, wob=0, seed=1):
        """Large round things get more faces than the small ones."""
        if max(rx, rz) < .085: return super().blob(x, y, z, rx, ry, rz, c, wob, seed)
        k = 12 if max(rx, rz) > .13 else 9
        self.push(x, y, z, sx=rx, sy=ry, sz=rz)
        if ry > .03: self.cyl(0, -1, 0, .3, .78, .37, c, k)
        self.cyl(0, -.63, 0, .78, 1, .5, c, k).cyl(0, -.13, 0, 1, .86, .6, c, k).cyl(0, .47, 0, .86, .52, .36, c, k).cyl(0, .83, 0, .52, .12, .17, c, k)
        return self.pop()

    # ---- crockery; self.y is where the food begins
    y = 0.

    def plate(self, c=WHITE, r=.3, rim=None):
        self.cyl(0, 0, 0, r * .7, r, .04, c, 12).cyl(0, .036, 0, r * .8, r * .8, .012, rim or "#ffffff", 12); self.y = .045; return self

    def oval(self, c=WHITE):
        self.blob(0, .03, 0, .34, .03, .23, c).blob(0, .045, 0, .29, .02, .185, "#ffffff"); self.y = .055; return self

    def leaf(self, w=.62, d=.42):
        self.box(0, 0, 0, w, .015, d, LEAF).box(0, .015, 0, w, .008, .025, "#8bc34a")
        for i in range(-3, 4): self.box(i * w / 7.4, .014, 0, .008, .006, d * .94, "#3f7f3a")
        self.y = .022; return self

    def board(self, w=.62, d=.36, c=WOOD): self.box(0, 0, 0, w, .035, d, c).box(w * .5 + .06, .004, 0, .13, .025, .07, c); self.y = .037; return self

    def paper(self, c="#f3e3c6", check="#c8402f"):
        self.fru(0, 0, 0, .42, .3, .56, .4, .08, c)
        for i in range(-2, 3): self.box(i * .11, .081, 0, .04, .004, .38, check)
        self.y = .085; return self

    def bowl(self, c=WHITE, fill="#e0a050", r=.27, h=.17, band=None):
        self.cyl(0, 0, 0, r * .45, r * .5, .025, c, 12).cyl(0, .02, 0, r * .5, r, h, c, 12)
        if band: self.cyl(0, h * .72, 0, r * .885, r * .955, .025, band, 12)
        self.cyl(0, h + .008, 0, r * .9, r * .9, .014, fill, 12); self.y = h + .02; return self

    def pot(self, c="#8c4a30", fill="#c86a3a", r=.26):
        self.cyl(0, 0, 0, r * .8, r, .1, c, 12).cyl(0, .1, 0, r, r * .94, .08, c, 12).cyl(0, .172, 0, r * .86, r * .86, .014, fill, 12)
        for s in (-1, 1): self.box(s * (r + .03), .1, 0, .08, .035, .1, c)
        self.y = .184; return self

    def pan(self, c="#33363b", fill=None):
        self.cyl(0, 0, 0, .26, .3, .06, c, 12).beam(.28, .04, 0, .56, .07, 0, .04, c)
        if fill: self.cyl(0, .05, 0, .27, .27, .015, fill, 12)
        self.y = .064; return self

    def steamer(self, c="#d9b06a"):
        self.cyl(0, 0, 0, .29, .29, .12, c, 14).cyl(0, .1, 0, .3, .3, .035, "#b9884a", 14).cyl(0, .132, 0, .265, .265, .006, "#f0dcae", 14); self.y = .137; return self

    def tray(self, c="#c8402f", w=.6, d=.4): self.box(0, 0, 0, w, .02, d, c).box(0, .02, d / 2, w, .025, .02, c).box(0, .02, -d / 2, w, .025, .02, c); self.y = .022; return self

    # ---- heaps and scraps
    def mound(self, c, r=.18, h=.13, x=0, z=0, seed=3): return self.blob(x, self.y + h * .3, z, r, h, r, c, .12, seed)

    def bits(self, colors, n=10, r=.16, s=.035, up=.0, seed=1, x=0, z=0):
        q = R(seed * 31 + n)
        for i in range(n):
            a, d = q.random() * math.tau, math.sqrt(q.random()) * r
            e = s * (.7 + q.random() * .6)
            self.push(x + math.cos(a) * d, self.y + up * (1 - (d / max(r, .01)) ** 2), z + math.sin(a) * d, yaw=q.randrange(0, 180)); self.box(0, 0, 0, e * 1.3, e * .7, e, colors[i % len(colors)]); self.pop()
        return self

    def rice(self, c="#fbf7ea", x=0, z=0, r=.13): return self.cyl(x, self.y, z, r, r * .72, .085, c, 9).blob(x, self.y + .085, z, r * .72, .03, r * .72, c)

    def egg(self, x=0, z=0, up=0., s=1.): return self.blob(x, self.y + up, z, .1 * s, .018, .085 * s, "#ffffff", .1, 5).blob(x + .01, self.y + up + .015, z, .042 * s, .03, .042 * s, "#ffb52e")

    def halfegg(self, x, z, up=0.): return self.blob(x, self.y + up, z, .062, .035, .05, "#ffffff").blob(x, self.y + up + .024, z, .03, .018, .03, "#ff9f2e")

    def noodles(self, c="#f0c860", r=.17, k=3, up=.02, thick=.024):
        for i in range(k): self.ring((i % 2) * .03 - .015, self.y + up + i * .018, (i % 3) * .02 - .02, r * (1 - i * .24), thick, c if i % 2 else c, 9, a0=i, a1=i + math.tau * .93)
        for i in range(4):
            a = i * 1.7
            self.beam(math.cos(a) * r, self.y + up + .01, math.sin(a) * r, -math.cos(a + .7) * r * .7, self.y + up + .05, -math.sin(a + .7) * r * .7, thick, c)
        return self

    def skewers(self, c, n=4, bits=4, along=.2, stick="#e0c088", alt=None, r=.036):
        for i in range(n):
            z = (i - (n - 1) / 2) * .085
            self.beam(-along - .06, self.y + .035, z, along + .13, self.y + .035, z, .012, stick)
            for j in range(bits): self.blob(-along + .03 + j * (2 * along - .06) / max(bits - 1, 1), self.y + .037, z, .047, r, r, (alt if alt and j % 2 else c))
        return self

    def greens(self, x=0, z=0, n=4, c="#6fb04c", s=.07):
        for i in range(n): a = i * 2.4; self.blob(x + math.cos(a) * s * .8, self.y + .02 + (i % 2) * .02, z + math.sin(a) * s * .8, s, .02, s * .6, c if i % 2 else "#8bc34a", .2, i)
        return self

    def cucumber(self, x, z, n=3):
        for i in range(n): self.cyl(x + i * .035, self.y + i * .01, z, .042, .042, .014, "#4f9a45", 8).cyl(x + i * .035, self.y + i * .01 + .012, z, .035, .035, .006, "#d4ecb0", 8)
        return self

    def tomato(self, x, z, n=2):
        for i in range(n): self.cyl(x + i * .05, self.y + i * .012, z, .045, .045, .018, "#e0402c", 8).cyl(x + i * .05, self.y + i * .012 + .016, z, .026, .026, .005, "#ff8f6a", 6)
        return self

    def lime(self, x, z, c="#8bc34a"): return self.blob(x, self.y + .02, z, .045, .028, .028, c).box(x, self.y + .015, z + .02, .07, .03, .01, "#eaf6c0")

    def dip(self, x, z, c, r=.07, pot=WHITE): return self.cyl(x, self.y, z, r * .75, r, .045, pot, 9).cyl(x, self.y + .04, z, r * .86, r * .86, .008, c, 9)

    def balls(self, c, places, r=.06, squash=.9):
        for i, (x, z) in enumerate(places): self.blob(x, self.y + r * squash + (.08 if len((x, z)) > 2 else 0), z, r, r * squash, r, c[i % len(c)] if isinstance(c, list) else c)
        return self

    def heap(self, c, r=.055, top=True, squash=.9):
        """A small pyramid of round things."""
        a = [(math.cos(i * math.tau / 5) * r * 1.9, math.sin(i * math.tau / 5) * r * 1.9) for i in range(5)] + [(0, 0)]
        self.balls(c, a, r, squash)
        if top: self.y += r * 1.5; self.balls(c, [(r * .9, 0), (-r * .6, r * .8), (-r * .5, -r * .8)], r, squash); self.y -= r * 1.5
        return self

    def flat(self, c, r=.22, n=1, h=.022, x=0, z=0, spots=None, wob=.05):
        for i in range(n): self.blob(x + (i % 2) * .012, self.y + h * (.8 + i * 1.5), z, r, h, r * .96, c if i % 2 == 0 or not spots else c, wob, i + 2)
        if spots:
            y = self.y; self.y += h * (1.65 + (n - 1) * 1.5); self.bits([spots], 7, r * .75, .03, 0, 4, x, z); self.y = y
        return self

    def fold(self, c, fill, x=0, z=0, yaw=0, s=1.):
        """A round bread folded over, with what is inside showing."""
        self.push(x, self.y, z, yaw=yaw, sx=s)
        n = 6
        arc = [[math.cos(math.pi * i / n) * .19, .0 + math.sin(math.pi * i / n) * .15, 0] for i in range(n + 1)]
        for q in (-1, 1): self.sheet([[p[0], p[1] + .01, q * (.03 + p[1] * .28)] for p in arc], c, c)
        self.pop()
        q = R(9)
        for i in range(8):
            a = math.pi * (i + .5) / 8; e = .03
            self.box(x + math.cos(math.radians(yaw)) * math.cos(a) * .15 * s, self.y + math.sin(a) * .125 * s, z - math.sin(math.radians(yaw)) * math.cos(a) * .15 * s + (q.random() - .5) * .03, .05 * s, .04 * s, .05 * s, fill[i % len(fill)])
        return self

    def roll(self, c, x=0, z=0, l=.36, r=.055, yaw=0, end=None, up=0.):
        a = math.radians(yaw); dx, dz = math.cos(a) * l / 2, -math.sin(a) * l / 2; y = self.y + r + up
        self.push(x, y, z, yaw=yaw); self.push(-l / 2, 0, 0, roll=-90); self.cyl(0, 0, 0, r, r, l, c, 8); self.pop()
        if end:
            for s in (-1, 1): self.box(s * (l / 2 + .003), -r * .5, 0, .012, r, r, end)
        self.pop(); return self

    def maki(self, fill, x, z, c="#2c3a30", s=1.): return self.cyl(x, self.y, z, .05 * s, .05 * s, .06, c, 8).cyl(x, self.y + .058, z, .042 * s, .042 * s, .008, "#fbf7ea", 8).cyl(x, self.y + .064, z, .018 * s, .018 * s, .008, fill, 6)

    def nigiri(self, c, x, z, band=False):
        self.blob(x, self.y + .03, z, .075, .035, .042, "#fbf7ea").blob(x, self.y + .064, z, .085, .02, .045, c)
        if band: self.box(x, self.y + .01, z, .025, .075, .095, "#2c3a30")
        return self

    def dumplings(self, c="#f7ecd2", n=5, r=.07, pinch=True, seam="#e6d2a8", ring=.15):
        for i in range(n):
            a = i * math.tau / n; x, z = (math.cos(a) * ring, math.sin(a) * ring) if n > 1 else (0, 0)
            self.blob(x, self.y + r * .55, z, r, r * .75, r, c, .06, i)
            if pinch: self.cyl(x, self.y + r * 1.05, z, r * .42, r * .12, r * .4, seam, 6)
        return self

    def gyoza(self, c="#f0dcae", n=5, base="#c88a3f"):
        for i in range(n):
            x = (i - (n - 1) / 2) * .095
            self.blob(x, self.y + .035, 0, .042, .045, .12, c, .04, i).blob(x, self.y + .012, 0, .044, .018, .118, base).box(x, self.y + .07, 0, .014, .022, .17, "#e0c088")
        return self

    def slab(self, layers, w=.26, d=.18, x=0, z=0, yaw=0):
        """Layers from below to above: (colour, height)."""
        self.push(x, self.y, z, yaw=yaw); y = 0
        for i, (c, h) in enumerate(layers): self.box(0, y, 0, w - (i % 2) * .006, h, d - (i % 2) * .006, c); y += h
        self.pop(); return self

    def wedge(self, layers, r=.3, a=.62, x=-.12, z=0):
        """A piece of a round cake or pie, point to the left."""
        y = self.y
        for i, (c, h) in enumerate(layers):
            e = .004 * (i % 2); pts = [(x + e, z)] + [(x + (r - e) * math.cos(t), z + (r - e) * math.sin(t)) for t in (-a / 2, 0, a / 2)]
            m = [x + r * .6, y + h / 2, z]
            self.face([[p[0], y + h, p[1]] for p in pts], m, c)
            for j in range(4): p, q = pts[j], pts[(j + 1) % 4]; self.face([[p[0], y, p[1]], [q[0], y, q[1]], [q[0], y + h, q[1]], [p[0], y + h, p[1]]], m, c)
            y += h
        return self

    def pie(self, crust, top, r=.24, h=.09, lattice=None, tin=None):
        self.cyl(0, self.y, 0, r * .85, r, h, tin or crust, 14).cyl(0, self.y + h - .004, 0, r * .9, r * .9, .012, top, 14).ring(0, self.y + h, 0, r * .95, .045, crust, 14)
        if lattice:
            for i in (-1, 0, 1):
                w = math.sqrt(max(r * r * .8 - (i * r * .45) ** 2, .001)); self.box(i * r * .45, self.y + h + .004, 0, .03, .014, w * 2, lattice).box(0, self.y + h + .01, i * r * .45, w * 2, .014, .03, lattice)
        return self

    def loaf(self, c, l=.4, r=.09, cuts=None, x=0, z=0, yaw=0):
        self.push(x, self.y, z, yaw=yaw); self.blob(0, r * .7, 0, l / 2, r, r, c)
        if cuts:
            k = max(2, int(l / .1))
            for i in range(k): self.push((i - (k - 1) / 2) * l / (k + .6), r * 1.52, 0, yaw=35); self.box(0, 0, 0, .02, .02, r * 1.1, cuts); self.pop()
        self.pop(); return self

    def fish(self, c, x=0, z=0, s=1., yaw=0, belly=None):
        self.push(x, self.y, z, yaw=yaw, sx=s); self.blob(0, .045, 0, .17, .045, .075, c).blob(-.04, .05, 0, .12, .034, .05, belly or c)
        self.fru(.2, .03, 0, .02, .04, .02, .04, .03, c).face([[.15, .05, 0], [.27, .055, -.09], [.24, .05, 0], [.27, .055, .09]], [.2, -1, 0], c).box(-.13, .08, .03, .02, .012, .02, "#33363b"); self.pop(); return self

    def prawn(self, x, z, s=1., yaw=0):
        self.push(x, self.y, z, yaw=yaw, sx=s)
        for i in range(5): a = i * .55; self.blob(math.cos(a) * .055, .03, math.sin(a) * .055, .032 - i * .003, .028, .03, "#ff9a6a" if i % 2 else "#ffb890")
        self.box(-.055, .02, .05, .035, .015, .05, "#e0603a"); self.pop(); return self

    def leg(self, c="#b86a30", x=0, z=0, yaw=0, s=1.):
        self.push(x, self.y, z, yaw=yaw, sx=s); self.blob(-.04, .06, 0, .1, .06, .07, c, .05, 2).beam(.03, .055, 0, .17, .045, 0, .035, "#f7ecd2").blob(.175, .045, 0, .025, .022, .03, "#f7ecd2"); self.pop(); return self

    def steak(self, c="#7a4028", x=0, z=0, r=.13, marks=True):
        self.blob(x, self.y + .025, z, r, .03, r * .75, c, .08, 3)
        if marks:
            for i in (-1, 0, 1): self.push(x + i * r * .45, self.y + .05, z, yaw=20); self.box(0, 0, 0, .014, .008, r * 1.05, "#4a2618"); self.pop()
        return self

    def sausage(self, c, x=0, z=0, l=.3, r=.04, yaw=0): self.push(x, self.y + r, z, yaw=yaw); self.blob(0, 0, 0, l / 2, r, r, c); self.pop(); return self

    def fries(self, x=0, z=0, n=12, c="#f6c84a", r=.1):
        q = R(4)
        for i in range(n): self.push(x + (q.random() - .5) * r * 2, self.y + .012 + (i % 4) * .02, z + (q.random() - .5) * r * 1.6, yaw=q.randrange(0, 180), roll=q.randrange(-14, 15)); self.box(0, 0, 0, .13, .022, .022, c); self.pop()
        return self

    def donut(self, dough, ice, x=0, z=0, r=.085, t=.055, sprinkle=None):
        self.ring(x, self.y + t * .5, z, r, t, dough, 10).ring(x, self.y + t * .82, z, r, t * .72, ice, 10)
        if sprinkle:
            for i in range(7): a = i * .9; self.box(x + math.cos(a) * r, self.y + t * 1.15, z + math.sin(a) * r, .02, .01, .012, sprinkle[i % len(sprinkle)])
        return self

    def scoop(self, c, x=0, z=0, r=.08, up=0.): return self.blob(x, self.y + up + r * .7, z, r, r * .9, r, c, .06, 2)

    def cone(self, c, x=0, z=0, up=.0, colors=("#ffd0dc",)):
        self.cyl(x, up, z, .015, .09, .24, c, 8)
        for i, k in enumerate(colors): self.blob(x + (i % 2) * .02, up + .28 + i * .1, z, .1 - i * .012, .085, .1 - i * .012, k, .05, i)
        return self

    def tri(self, c, x, z, s=.13, h=.06, yaw=0, up=0.):
        self.push(x, self.y + up, z, yaw=yaw); a = [[0, 0, -s * .62], [s * .58, 0, s * .4], [-s * .58, 0, s * .4]]; b = [[p[0], h, p[2]] for p in a]
        self.face(b, [0, 0, 0], c).face(a, [0, h, 0], c)
        for i in range(3): j = (i + 1) % 3; self.face([a[i], a[j], b[j], b[i]], [0, h / 2, 0], c)
        self.pop(); return self

    def swirl(self, c, x=0, z=0, r=.12, k=16, turns=2.2, thick=.03, up=0.):
        for i in range(k):
            a, b = i / k, (i + 1) / k; f = lambda t: (x + math.cos(t * turns * math.tau) * r * (.15 + .85 * t), z + math.sin(t * turns * math.tau) * r * (.15 + .85 * t))
            p, q = f(a), f(b); self.beam(p[0], self.y + thick * .5 + up, p[1], q[0], self.y + thick * .5 + up, q[1], thick, c)
        return self

    def squiggle(self, c, w=.3, d=.16, k=5, thick=.018, up=.0):
        for i in range(k): x = -w / 2 + i * w / k; s = 1 if i % 2 else -1; self.beam(x, self.y + up, -s * d / 2, x + w / k, self.y + up, s * d / 2, thick, c)
        return self

    def steam(self, up=.12):
        for i, x in enumerate((-.06, .05)): self.beam(x, self.y + up, 0, x + .03, self.y + up + .06, 0, .012, "#ffffff").beam(x + .03, self.y + up + .06, 0, x, self.y + up + .12, 0, .01, "#ffffff")
        return self

    def herb(self, x=0, z=0, up=.0): return self.blob(x - .02, self.y + up + .01, z, .03, .008, .016, "#4f9a45").blob(x + .02, self.y + up + .012, z + .008, .028, .008, .014, "#6fb04c")

    def sticks(self, x=.24): return self.beam(x, self.y + .02, -.24, x + .03, self.y + .03, .26, .014, "#7a4a2a").beam(x + .035, self.y + .02, -.24, x + .06, self.y + .03, .26, .014, "#7a4a2a")

    # ---- things to drink from
    def glass(self, c, h=.3, r=.1, top=None, straw=None, ice=False, layers=None, thin=.82):
        """Clear glass is shown by a pale rim and foot round the drink."""
        self.cyl(0, 0, 0, r * thin, r * thin, .02, "#dcecf2", 10); y = .02
        for col, part in (layers or [(c, 1.)]): self.cyl(0, y, 0, r * (thin + (1 - thin) * (y / h)), r * (thin + (1 - thin) * min((y + part * h * .84) / h, 1)), part * h * .84, col, 10); y += part * h * .84
        if top: self.cyl(0, y, 0, r * .97, r * .97, .025, top, 10); y += .02
        self.ring(0, h, 0, r * 1.0, .012, "#eef7fa", 10); self.y = y
        if ice: self.push(.03, y - .02, .02, yaw=20, roll=12); self.box(0, 0, 0, .05, .05, .05, "#eaf7fd"); self.pop(); self.push(-.035, y - .025, -.02, yaw=50, roll=-10); self.box(0, 0, 0, .05, .05, .05, "#f6fcff"); self.pop()
        if straw: self.beam(.02, y - .1, 0, .1, h + .14, .0, .018, straw)
        return self

    def cup(self, c, drink, saucer=True, r=.105, h=.12, foam=None):
        if saucer: self.cyl(0, 0, 0, .1, .17, .02, c, 12)
        self.cyl(0, .02, 0, r * .6, r, h, c, 10).cyl(0, h + .012, 0, r * .88, r * .88, .012, foam or drink, 10).ring(r + .035, .02 + h * .5, 0, .038, .02, c, 7, "z"); self.y = h + .025
        if foam: self.swirl(drink, 0, 0, .06, 8, 1.2, .014)
        return self

    def mug(self, c, drink, band=None, foam=None, h=.19, r=.105):
        self.cyl(0, 0, 0, r, r, h, c, 10).cyl(0, h - .01, 0, r * .87, r * .87, .014, foam or drink, 10).ring(r + .045, h * .5, 0, .055, .024, c, 8, "z"); self.y = h + .004
        if band: self.cyl(0, h * .38, 0, r * 1.02, r * 1.02, .045, band, 10)
        return self

    def tulip(self, c, saucer="#c8402f"):
        self.cyl(0, 0, 0, .1, .15, .018, WHITE, 12).cyl(0, .016, 0, .11, .11, .006, saucer, 12).cyl(0, .02, 0, .062, .046, .07, c, 10).cyl(0, .09, 0, .046, .07, .07, c, 10).ring(0, .165, 0, .07, .01, "#eef7fa", 10).box(.11, .02, .03, .035, .03, .035, "#ffffff"); self.y = .165; return self

    def finjan(self, c="#c88a3f", band="#d9a441"):
        self.cyl(0, 0, 0, .12, .16, .018, "#d9a441", 12).cyl(-.03, .018, 0, .035, .065, .08, WHITE, 9).cyl(-.03, .055, 0, .055, .062, .012, band, 9).cyl(-.03, .092, 0, .056, .056, .008, c, 9); self.y = .1; return self

    def dallah(self, x=.14, c="#d9a441"):
        self.push(x, 0, 0); self.cyl(0, 0, 0, .075, .085, .08, c, 9).cyl(0, .08, 0, .085, .04, .09, c, 9).cyl(0, .17, 0, .05, .015, .06, c, 9).blob(0, .24, 0, .016, .02, .016, c).beam(-.05, .12, 0, -.14, .19, 0, .024, c).ring(.075, .12, 0, .05, .016, c, 7, "z"); self.pop(); return self

    def bottle(self, c, label="#ffffff", cap="#c8402f", h=.34, r=.07, stripe=None):
        self.cyl(0, 0, 0, r, r, h * .58, c, 10).cyl(0, h * .58, 0, r, r * .38, h * .18, c, 10).cyl(0, h * .76, 0, r * .38, r * .38, h * .14, c, 8).cyl(0, h * .9, 0, r * .46, r * .46, h * .07, cap, 8).cyl(0, h * .2, 0, r * 1.03, r * 1.03, h * .26, label, 10)
        if stripe: self.cyl(0, h * .3, 0, r * 1.05, r * 1.05, h * .06, stripe, 10)
        return self

    def coconut(self, c="#6fb04c", straw="#ff7f9a"):
        self.cyl(0, 0, 0, .1, .17, .12, c, 9).cyl(0, .12, 0, .17, .13, .1, c, 9).cyl(0, .215, 0, .12, .12, .014, "#fffaf0", 9).cyl(0, .222, 0, .075, .075, .012, "#d8eef2", 9).beam(.02, .15, 0, .1, .4, 0, .018, straw).face([[0, .23, .06], [.02, .32, .14], [.1, .3, .12]], [0, 0, 0], "#ff9fb8"); self.y = .23; return self

    def teapot(self, c, x=-.14, s=1.):
        self.push(x, 0, 0, sx=s); self.blob(0, .09, 0, .11, .09, .11, c).cyl(0, .16, 0, .05, .02, .025, c, 8).blob(0, .195, 0, .016, .016, .016, c).beam(-.09, .08, 0, -.18, .15, 0, .03, c).ring(.12, .09, 0, .05, .02, c, 7, "z"); self.pop(); return self

    def slice(self, c, pith="#fff0c0", x=.09, z=0, y=None):
        """A slice of fruit on the rim of a glass."""
        self.push(x, self.y if y is None else y, z, pitch=90, yaw=90); self.cyl(0, -.01, 0, .05, .05, .02, c, 9).cyl(0, -.013, 0, .036, .036, .026, pith, 9); self.pop(); return self

    def cream(self, x=0, z=0, r=.07, c="#fffaf0", cherry=None):
        self.blob(x, self.y + .02, z, r, .03, r, c).blob(x, self.y + .05, z, r * .65, .028, r * .65, c).blob(x, self.y + .078, z, r * .3, .022, r * .3, c)
        if cherry: self.blob(x, self.y + .1, z, .022, .022, .022, cherry)
        return self
