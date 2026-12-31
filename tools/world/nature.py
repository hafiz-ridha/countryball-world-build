"""Trees and plants the 22 countries need, their stages and vehicles, the
bicycle, the cruise ship and the level crossing."""
import math, random
from draw import Pen as _Pen, save


class Pen(_Pen):
    def add(self, *a): super().add(*a)


NATURE, STAGE, VEHICLE = {}, {}, {}
WD, K, WH, ST, GD = "#6b4a32", "#2a2c32", "#f4f1ea", "#b8b2a6", "#d9a441"


def into(box, id, *more):
    def wrap(fn):
        p = Pen(); fn(p); box[id] = (p, *more)
        return fn
    return wrap


def crown(p, y, spread, size, c, n=5, seed=1, flat=.8):
    r = random.Random(seed)
    p.blob(0, y, 0, size * 1.15, size * flat, size * 1.15, "F" + c, .12, seed)
    for i in range(n):
        a = math.tau * i / n + .4; s = size * r.uniform(.7, .95)
        p.blob(math.cos(a) * spread, y + r.uniform(-.25, .3), math.sin(a) * spread, s, s * flat, s, "F" + c + ("+0.05" if i % 2 else "-0.04"), .12, seed + i)


# id, name id, name en, size, colours, more
@into(NATURE, "cherry_tree", "Pohon Sakura", "Cherry Tree", 1.4, ["#f2a9c0", "#f7c9d6", "#f4f1ea"])
def _(p): p.cyl(0, 0, 0, .2, .13, 1.5, "#5f4334", 7); [p.beam(0, 1.2, 0, math.cos(a) * .9, 2.2, math.sin(a) * .9, .12, "#5f4334") for a in (0, 2.1, 4.2)]; crown(p, 2.6, .95, .85, "t", 6, 3, .7); [p.blob(math.cos(i * 1.3) * (.5 + i * .1), .03, math.sin(i * 1.3) * (.5 + i * .1), .1, .02, .08, "t") for i in range(8)]
@into(NATURE, "pine", "Pohon Pinus", "Pine Tree", 1.2, ["#2f6b46", "#3f7f5a", "#4a7a4a"])
def _(p): p.cyl(0, 0, 0, .2, .13, 1, WD, 7); [p.cyl(0, .7 + i * .85, 0, 1.25 - i * .27, .06, 1.35, "Ft" + ("+%.2f" % (i * .04) if i else ""), 9) for i in range(4)]
@into(NATURE, "snow_pine", "Pinus Bersalju", "Snowy Pine", 1.2, ["#2f6b46", "#3f6f6a"])
def _(p): p.cyl(0, 0, 0, .2, .13, 1, WD, 7); [(p.cyl(0, .7 + i * .85, 0, 1.25 - i * .27, .06, 1.3, "Ft", 9), p.cyl(0, 1.28 + i * .85, 0, .74 - i * .17, .03, .8, "F#eef4f6", 9)) for i in range(4)]
@into(NATURE, "cypress", "Pohon Sipres", "Cypress", 1, ["#3f6b3c", "#2f5f3f"])
def _(p): p.cyl(0, 0, 0, .14, .1, .6, WD, 6); p.blob(0, 2.5, 0, .55, 2.1, .55, "Ft", .07, 4); p.blob(0, 1.5, 0, .6, 1.1, .6, "Ft-0.04", .08, 7)
@into(NATURE, "olive_tree", "Pohon Zaitun", "Olive Tree", 1.4, ["#8a9f72", "#7f9a62"])
def _(p): p.beam(0, 0, 0, .15, .8, .05, .4, "#7d6a55"); p.beam(.15, .7, .05, -.35, 1.5, 0, .22, "#7d6a55"); p.beam(.15, .7, .05, .5, 1.5, -.1, .2, "#7d6a55"); crown(p, 2.0, .7, .6, "t", 5, 8, .75); [p.blob(math.cos(i * 2.4) * .95, 1.7 + (i % 3) * .3, math.sin(i * 2.4) * .95, .06, .08, .06, "#4a4a2a") for i in range(9)]
@into(NATURE, "maple_tree", "Pohon Maple", "Maple Tree", 1.4, ["#d9562f", "#e8903a", "#f2b632", "#5f9f4a"])
def _(p): p.cyl(0, 0, 0, .22, .15, 1.5, WD, 7); crown(p, 2.6, .85, .95, "t", 5, 12, .9); p.blob(0, 3.5, 0, .7, .6, .7, "Ft+0.08", .12, 2)
@into(NATURE, "oak", "Pohon Ek", "Oak Tree", 1.6, ["#4f8f45", "#5f9a4a", "#c98a3a"])
def _(p): p.cyl(0, 0, 0, .32, .22, 1.3, WD, 8); [p.beam(0, 1.0, 0, math.cos(a), 2.0, math.sin(a), .16, WD) for a in (.4, 2.5, 4.6)]; crown(p, 2.5, 1.15, 1.0, "t", 6, 21, .75)
@into(NATURE, "plane_tree", "Pohon Platan", "Plane Tree", 1.2, ["#6fa84f", "#7fae5a"])
def _(p): p.cyl(0, 0, 0, .2, .15, 2, "#b5a78c", 8); [p.blob(math.cos(i * 2) * .17, .4 + i * .32, math.sin(i * 2) * .17, .08, .12, .08, "#d8cdb2") for i in range(5)]; p.blob(0, 2.9, 0, 1.15, 1.05, 1.15, "Ft", .08, 6); p.blob(0, 3.6, 0, .8, .6, .8, "Ft+0.05", .1, 3)
@into(NATURE, "bamboo", "Rumpun Bambu", "Bamboo", 1.4, ["#7fae4a", "#9ab84a", "#4f8f5a"])
def _(p):
    r = random.Random(4)
    for i in range(8):
        x, z, h = r.uniform(-.5, .5), r.uniform(-.5, .5), r.uniform(2.6, 3.8); lx, lz = x * 1.5, z * 1.5
        p.beam(x, 0, z, lx, h, lz, .09, "t"); [p.beam(x + (lx - x) * t, h * t, z + (lz - z) * t, x + (lx - x) * (t + .015), h * (t + .015), z + (lz - z) * (t + .015), .12, "t-0.15") for t in (.25, .5, .75)]
        for j in range(5): a = r.uniform(0, 6.3); y = h * r.uniform(.6, 1); p.sheet([(lx, y, lz), (lx + math.cos(a) * .3, y + .12, lz + math.sin(a) * .3), (lx + math.cos(a + .25) * .6, y - .12, lz + math.sin(a + .25) * .6)], "Ft+0.08")
@into(NATURE, "ginkgo", "Pohon Ginkgo", "Ginkgo Tree", 1.2, ["#f2c230", "#d8c83a", "#8fb84a"])
def _(p): p.cyl(0, 0, 0, .18, .12, 1.5, WD, 7); p.blob(0, 2.3, 0, .95, .8, .95, "Ft", .12, 2); p.blob(0, 3.2, 0, .75, .75, .75, "Ft+0.06", .12, 5); p.blob(0, 4.0, 0, .42, .5, .42, "Ft+0.1", .12, 8)
@into(NATURE, "acacia_tree", "Pohon Akasia Payung", "Umbrella Acacia", 1.6, ["#7f9a42", "#8fa84a"])
def _(p): p.beam(0, 0, 0, .1, 1.4, 0, .28, "#7a5a3f"); [p.beam(.1, 1.3, 0, .1 + math.cos(a) * 1.1, 2.6, math.sin(a) * 1.1, .13, "#7a5a3f") for a in (0, 1.6, 3.1, 4.7)]; p.blob(.1, 2.8, 0, 1.7, .32, 1.6, "Ft", .1, 3); p.blob(.4, 3.05, .2, 1.1, .3, 1.0, "Ft+0.07", .12, 6)
@into(NATURE, "baobab", "Pohon Baobab", "Baobab", 2, ["#7f9f4a"])
def _(p): p.cyl(0, 0, 0, .75, .6, 2.2, "#9a7f66", 10); [(p.beam(0, 2.0, 0, math.cos(a) * 1.1, 3.1, math.sin(a) * 1.1, .24, "#9a7f66"), p.blob(math.cos(a) * 1.3, 3.3, math.sin(a) * 1.3, .6, .32, .6, "Ft", .12, int(a * 9))) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.25)]
@into(NATURE, "saguaro", "Kaktus Saguaro", "Saguaro Cactus", 1.2, ["#4f8f5a", "#5f9a62"])
def _(p): p.cyl(0, 0, 0, .26, .22, 2.8, "t", 9); p.blob(0, 2.8, 0, .22, .22, .22, "t"); [(p.beam(0, y, 0, s * .6, y + .05, 0, .24, "t"), p.cyl(s * .62, y - .06, 0, .15, .14, h, "t", 8), p.blob(s * .62, y - .06 + h, 0, .14, .14, .14, "t")) for s, y, h in ((-1, 1.0, 1.0), (1, 1.4, .9))]; p.blob(0, 3.02, 0, .1, .08, .1, "#f4a8c0")
@into(NATURE, "agave", "Agave", "Agave", 1.2, ["#6f9f8a", "#7fae7a"])
def _(p): [p.sheet([(math.cos(a - .5) * .12, 0, math.sin(a - .5) * .12), (math.cos(a) * q * .62, h * .6, math.sin(a) * q * .62), (math.cos(a) * q, h, math.sin(a) * q), (math.cos(a + .5) * .2, 0, math.sin(a + .5) * .2)], "t", "t+0.12") for q, h, k, o in ((.75, .45, 9, 0), (.45, .85, 6, .3)) for a in [o + math.tau * i / k for i in range(k)]]
@into(NATURE, "eucalyptus", "Pohon Eukaliptus", "Eucalyptus", 1.4, ["#7f9f7a", "#8fa884"])
def _(p): p.beam(0, 0, 0, .15, 2.0, .05, .26, "#dcd3c2"); p.beam(.15, 1.9, .05, -.5, 3.1, .1, .15, "#dcd3c2"); p.beam(.15, 1.9, .05, .75, 3.0, -.2, .14, "#dcd3c2"); [p.blob(x, y, z, s, s * .6, s, "Ft" + q, .15, i) for i, (x, y, z, s, q) in enumerate(((-.6, 3.3, .1, .75, ""), (.8, 3.2, -.2, .7, "+0.06"), (.1, 3.7, .2, .7, "+0.03"), (.2, 2.6, .6, .45, "-0.05")))]
@into(NATURE, "tree_fern", "Pakis Pohon", "Tree Fern", 1.4, ["#4f9a52", "#5fa85a"])
def _(p): p.cyl(0, 0, 0, .18, .13, 2.0, "#5a4230", 8); [p.sheet([(0, 2.0, 0), (math.cos(a) * .8 - math.sin(a) * .22, 2.5, math.sin(a) * .8 + math.cos(a) * .22), (math.cos(a) * 1.6, 2.0, math.sin(a) * 1.6), (math.cos(a) * .8 + math.sin(a) * .22, 2.5, math.sin(a) * .8 - math.cos(a) * .22)], "Ft" + ("+0.06" if i % 2 else "")) for i, a in enumerate([math.tau * i / 11 for i in range(11)])]
@into(NATURE, "jacaranda", "Pohon Jakaranda", "Jacaranda", 1.4, ["#9a7fd0", "#b08fe0"])
def _(p): p.cyl(0, 0, 0, .2, .13, 1.4, "#6b4f42", 7); [p.beam(0, 1.2, 0, math.cos(a) * .9, 2.3, math.sin(a) * .9, .13, "#6b4f42") for a in (.5, 2.6, 4.7)]; crown(p, 2.7, 1.0, .85, "t", 6, 30, .65)
@into(NATURE, "yellow_ipe", "Pohon Ipe Kuning", "Yellow Ipê", 1.4, ["#f2c230", "#e88fc0"])
def _(p): p.cyl(0, 0, 0, .19, .12, 1.6, "#6b5a4a", 7); crown(p, 2.7, .9, .8, "t", 6, 40, .8)
@into(NATURE, "birch", "Pohon Birch", "Birch", 1.2, ["#9ab84a", "#e8c24a"])
def _(p): p.cyl(0, 0, 0, .14, .09, 2.2, "#efece4", 7); [p.box(.02, .4 + i * .4, 0, .2, .05, .2, K) for i in range(4)]; p.blob(0, 2.7, 0, .75, .95, .75, "Ft", .12, 3); p.blob(.15, 3.5, 0, .5, .6, .5, "Ft+0.06", .12, 6)
@into(NATURE, "lavender_row", "Lavender", "Lavender", 1.6, ["#8f6fc4", "#a98ad8"])
def _(p): [(p.blob(-.6 + i * .4, .2, (i % 2) * .2 - .1, .26, .2, .26, "F#7f9a72", .1, i), [p.beam(-.6 + i * .4 + dx, .3, (i % 2) * .2 - .1 + dz, -.6 + i * .4 + dx * 1.6, .75, (i % 2) * .2 - .1 + dz * 1.6, .07, "Ft") for dx, dz in ((0, 0), (.1, .06), (-.1, .06), (.05, -.1), (-.07, -.08))]) for i in range(4)]
@into(NATURE, "tulips", "Petak Tulip", "Tulip Bed", 1.8, ["#c8402f", "#f2c230", "#e36a8a"])
def _(p): p.box(0, 0, 0, 1.7, .08, .8, "#6b4f35"); [(p.beam(-.7 + i * .2, .05, -.25 + j * .25, -.7 + i * .2, .45, -.25 + j * .25, .035, "#4f8f4a"), p.cyl(-.7 + i * .2, .42, -.25 + j * .25, .04, .09, .16, "t" if (i + j) % 3 else "t+0.2", 6)) for i in range(8) for j in range(3)]
@into(NATURE, "edelweiss_rock", "Batu Edelweis", "Edelweiss Rock", 1.6, ["#a9a8a2"])
def _(p): p.blob(0, .2, 0, .75, .5, .55, "t", .12, 5); [p.sheet([(x, y, z), (x + math.cos(a) * .16, y + .04, z + math.sin(a) * .16), (x + math.cos(a + .5) * .09, y + .02, z + math.sin(a + .5) * .09)], WH) for x, y, z in ((-.2, .7, .2), (.25, .66, .1), (.05, .62, .4)) for a in [math.tau * i / 6 for i in range(6)]]; [p.blob(x, y + .03, z, .05, .04, .05, "#e8d24a") for x, y, z in ((-.2, .7, .2), (.25, .66, .1), (.05, .62, .4))]
@into(NATURE, "wheat", "Rumpun Gandum", "Wheat", 1.6, ["#d9b84a"])
def _(p): r = random.Random(6); [(p.beam(x, 0, z, x * 1.15, h, z * 1.15, .03, "#c9a84a"), p.blob(x * 1.15, h + .08, z * 1.15, .045, .13, .045, "Ft")) for x, z, h in [(r.uniform(-.65, .65), r.uniform(-.3, .3), r.uniform(.7, 1.0)) for _ in range(18)]]
@into(NATURE, "snowman", "Orang-orangan Salju", "Snowman", 1.2, ["#c8402f", "#2f6fae"])
def _(p): p.blob(0, .4, 0, .5, .45, .5, "#f6f9fb"); p.blob(0, 1.05, 0, .37, .36, .37, "#f6f9fb"); p.blob(0, 1.55, 0, .27, .27, .27, "#f6f9fb"); p.beam(0, 1.55, .24, 0, 1.52, .55, .08, "#e8742f"); [p.blob(s * .1, 1.65, .24, .04, .04, .03, K) for s in (-1, 1)]; p.cyl(0, 1.24, 0, .3, .3, .12, "t", 10); p.cyl(0, 1.76, 0, .32, .32, .05, K, 10); p.cyl(0, 1.8, 0, .2, .2, .28, K, 10); [p.beam(s * .3, 1.1, 0, s * .8, 1.35, .05, .05, WD) for s in (-1, 1)]


# --- Stages: roof and backdrop of the country -------------------------------
def stage(p, deck, back, roof, kind, trim, post="#f4f1ea"):
    p.box(0, 0, 0, 5.8, .6, 3.8, deck, True); p.box(0, .6, 0, 5.7, .05, 3.7, deck + "+0.12")
    [p.box(-2.56 + i * .64, .06, 1.92, .52, .46, .05, trim if i % 2 else "#f3ead6") for i in range(9)]
    p.box(0, .65, -1.65, 5.2, 2.4, .12, back, True)
    [p.cyl(x, .65, z, .12, .1, 2.5, post, 8, True) for x in (-2.6, 2.6) for z in (-1.6, 1.6)]
    if kind == "arch":
        for i in range(8): a, b = math.pi * i / 8, math.pi * (i + 1) / 8; p.sheet([(math.cos(a) * 2.9, 2.6 + math.sin(a) * 1.5, 1.9), (math.cos(b) * 2.9, 2.6 + math.sin(b) * 1.5, 1.9), (math.cos(b) * 2.7, 2.6 + math.sin(b) * 1.0, -1.8), (math.cos(a) * 2.7, 2.6 + math.sin(a) * 1.0, -1.8)], roof if i % 2 else "#f3ead6")
    elif kind in ("merlon", "rim"): p.box(0, 3.1, 0, 5.9, .4, 3.8, roof); p.roof(kind, 0, 3.5, 0, 5.9, 3.8, .5, roof)
    else: p.roof(kind, 0, 3.1, 0, 6.0, 4.0, 1.6, roof, trim)
    [p.blob(-2.2 + i * 1.1, 2.75, 1.7, .15, .17, .15, "L#ffd070" if i % 2 else "L#ff9a5a") for i in range(5)]
def drums(p, c, x=1.7): p.cyl(x, .65, -.8, .35, .42, .7, c, 12); p.cyl(x, 1.35, -.8, .42, .42, .04, "#f3e6cc", 12); p.cyl(x - .75, .65, -.9, .25, .3, .5, c + "+0.1", 10); p.cyl(x - .75, 1.15, -.9, .3, .3, .04, "#f3e6cc", 10)
def disc(p, x, y, r, c, z=-1.56): p.push(x, y, z, 0, 90); p.cyl(0, 0, 0, r, r, .05, c, 14); p.pop()
def guitar(p, x, c): p.push(x, .65, -1.0, 0, -12); p.blob(0, .3, 0, .25, .28, .1, c); p.blob(0, .62, 0, .18, .2, .1, c); p.box(0, .7, 0, .07, .8, .06, "#5a3a24"); p.pop()
for code, args, extra in (
    ("ps", ("#d8c49a", "#8a1f2f", "#e4d6b6", "merlon", "#3f7f5a"), lambda p: (drums(p, "#a86a3f"), [p.box(-2 + i * .8, 1.6, -1.55, .5, .5, .04, ("#f3ead6", GD)[i % 2]) for i in range(6)])),
    ("jp", ("#6b4a32", "#e8dcc0", "#4a525a", "temple", "#c8402f", "#5a4030"), lambda p: (disc(p, 0, 1.9, .8, "#c8322a"), drums(p, "#8a2a22"))),
    ("kr", ("#8a5a3a", "#e8dcc0", "#4a5056", "temple", "#3f7f6b", "#a8402f"), lambda p: (disc(p, 0, 1.9, .75, "#2f5fa8"), disc(p, .22, 1.9, .4, "#c8402f", -1.5), drums(p, "#c8402f"))),
    ("sg", ("#5a5f66", "#c8322a", "#f4f1ea", "arch", "#c8322a"), lambda p: (disc(p, -1.2, 2, .5, "#f4f1ea"), disc(p, -1.0, 2, .45, "#c8322a", -1.5), drums(p, "#c8402f"))),
    ("th", ("#8a3f2a", "#d9a441", "#c8642f", "thai", "#8a1f2f", "#d9a441"), lambda p: ([p.box(-1.6 + i * .3, .95, -.7, .24, .08, .6, "#a86a3a") for i in range(9)], p.fru(-.4, .65, -.7, 2.4, .5, 2.9, .7, .28, "#c98a3a"), drums(p, "#8a4a2a", 2.1))),
    ("cn", ("#8a2a22", "#d9a441", "#3f7f6b", "temple", "#c8322a", "#c8322a"), lambda p: (disc(p, 0, 1.9, .8, "#c8322a"), drums(p, "#c8322a"), [lant(p, x) for x in (-2, 2)])),
    ("tr", ("#8a6a4a", "#a8232f", "#c4633f", "hip", "#2f7f8a"), lambda p: (disc(p, 0, 1.9, .7, "#2f7f8a"), disc(p, 0, 1.9, .5, "#f4f1ea", -1.52), disc(p, 0, 1.9, .28, "#c8402f", -1.48), drums(p, "#c8402f"))),
    ("ae", ("#c9a86a", "#8a1f2f", "#dcc49a", "merlon", "#3f7f5a"), lambda p: ([p.box(-2.2 + i * .55, .7, -1.55, .3, 2.2, .04, (GD, "#f3ead6")[i % 2]) for i in range(9)], drums(p, "#8a5a36"))),
    ("eg", ("#d3b27a", "#2f6f8a", "#e0c48a", "rim", "#c8402f", "#d3b27a"), lambda p: (disc(p, 0, 2.2, .45, GD), [p.sheet([(s * .4, 2.3, -1.5), (s * 2.0, 2.5, -1.5), (s * 1.8, 2.0, -1.5), (s * .4, 2.05, -1.5)], GD) for s in (-1, 1)], drums(p, "#2f7f8a"))),
    ("ma", ("#c97a52", "#2f7f6a", "#d98f6a", "merlon", "#2f7f8a"), lambda p: ([disc(p, -1.8 + i * .9, 1.9, .34, ("#d9a441", "#f3ead6")[i % 2]) for i in range(5)], drums(p, "#8a4a2a"))),
    ("za", ("#8a5a36", "#3f8f5a", "#b8935a", "hip", "#f2c230", WD), lambda p: ([p.sheet([(-2.4 + i * .8, .8, -1.55), (-1.6 + i * .8, .8, -1.55), (-2.0 + i * .8, 2.4, -1.55)], ("#c8402f", "#2f6fae", "#f2c230")[i % 3]) for i in range(6)], drums(p, "#a8502f"), [p.box(-1.8 + i * .22, 1.1, -.7, .18, .06, .7 - i * .05, "#c98a4a") for i in range(8)])),
    ("gb", ("#5a4a3f", "#2f4f7a", "#5a5f66", "gable", "#c8402f"), lambda p: ([p.sheet([(-2.5 + i * .5, 2.95, -1.5), (-2.1 + i * .5, 2.95, -1.5), (-2.3 + i * .5, 2.5, -1.5)], ("#c8402f", "#f4f1ea", "#2f6fae")[i % 3]) for i in range(10)], drums(p, "#c8402f"))),
    ("fr", ("#5a5f6a", "#7a1f2b", "#4f5a66", "mansard", "#d9a441"), lambda p: ([p.box(-2.3 + i * .35, .7, -1.55, .16, 2.3, .05, "#8a2a38") for i in range(14)], accordion(p))),
    ("it", ("#c98f6a", "#2f7f5a", "#c4633f", "hip", "#c8402f", "#f0dcb4"), lambda p: ([p.box(x, .7, -1.55, 1.2, 2.2, .04, c) for x, c in ((-1.5, "#3f8f5b"), (0, "#f4f1ea"), (1.5, "#c8402f"))], guitar(p, 1.7, "#c98a4a"))),
    ("ch", ("#a8683a", "#7fb0d0", "#6a4a38", "front", "#c8322a", "#a8683a"), lambda p: ([p.sheet([(x - .9, .7, -1.55), (x + .9, .7, -1.55), (x, 2.5 - abs(x) * .3, -1.55)], "#8fa4b4") for x in (-1.6, .2, 1.8)], [p.sheet([(x - .28, 2.0 - abs(x) * .3, -1.5), (x + .28, 2.0 - abs(x) * .3, -1.5), (x, 2.5 - abs(x) * .3, -1.5)], WH) for x in (-1.6, .2, 1.8)], p.beam(1.8, 1.7, -.9, .2, .8, .6, .1, "#d9a86a"))),
    ("us", ("#7a4a2a", "#2f4f7a", "#c8402f", "arch", "#c8402f"), lambda p: ([p.icon("star", -2 + i, 2.2, -1.5, .22) for i in range(5)], guitar(p, 1.7, "#b5713a"), drums(p, "#c8402f", -1.2))),
    ("ca", ("#8a5a36", "#f4f1ea", "#3f6a5a", "gable", "#c8402f", "#a8743f"), lambda p: (p.icon("maple", 0, 1.9, -1.5, .7), guitar(p, 1.8, "#b5713a"))),
    ("mx", ("#c98f5a", "#e36a8a", "#c4633f", "hip", "#2f7f8a", "#f2b63a"), lambda p: ([p.box(-2.2 + i * .75, 2.2, -1.5, .6, .6, .03, ("#2f7f8a", "#f2c230", "#3f8f5b", "#7a4fa0")[i % 4]) for i in range(7)], guitar(p, 1.7, "#c98a4a"), guitar(p, .9, "#8a4a2a"))),
    ("br", ("#3f7f6a", "#f2c230", "#3f9f5a", "arch", "#2f6fae"), lambda p: (disc(p, 0, 1.9, .7, "#2f6fae"), drums(p, "#2f6fae"), drums(p, "#c8402f", -1.1))),
    ("ar", ("#7a4a32", "#75aadb", "#5f6d7a", "mansard", "#d9a441"), lambda p: (disc(p, 0, 1.95, .45, "#f2c230"), accordion(p), guitar(p, -1.8, "#b5713a"))),
    ("au", ("#a8743f", "#c8683f", "#8a959c", "arch", "#f2c230", "#a8743f"), lambda p: (disc(p, 0, 1.6, .7, "#f2c230"), p.beam(1.8, .75, .2, 1.3, 1.6, -1.1, .14, "#8a4a2a"), guitar(p, -1.7, "#c98a4a"))),
    ("nz", ("#8a3f3a", "#2f5f4a", "#8a3f3a", "front", "#f4f1ea", "#8a3f3a"), lambda p: ([p.ring(x, 1.8, -1.5, r, .07, WH, 14, "z", 0, 5) for x, r in ((-1.4, .5), (0, .65), (1.4, .5))], guitar(p, 1.8, "#c98a4a")))):
    def lant(p, x): p.cyl(x, 1.9, 1.2, .2, .2, .3, "L#ff5a3a", 8)
    def accordion(p): p.box(1.6, 1.2, -.9, .2, .5, .35, "#7a1f2b"); [p.box(1.3 + i * .06, 1.22, -.9, .04, .45, .32, WH) for i in range(4)]; p.box(1.2, 1.2, -.9, .16, .5, .35, "#7a1f2b"); p.box(1.4, .65, -.9, .6, .55, .4, WD)
    q = Pen(); stage(q, *args); extra(q); STAGE["stage_" + code] = (q,)


# --- Vehicles: facing -Z, on y = 0 ------------------------------------------
G2, TY, ME, LI, RE = "#2f4a5c", "#25262b", "#aab2b8", "L#fff3c4", "L#c7352b"
def lights(p, x, y, f, b): [(p.box(s * x, y, f, .22, .16, .06, LI), p.box(s * x, y, b, .2, .14, .06, RE)) for s in (-1, 1)]
def cabin(p, y, z, w, d, h, tw, td, c, roof=None): p.fru(0, y, z, w, d, tw, td, h, G2); p.box(0, y + h - .02, z, tw + .04, .07, td + .06, roof or c); [p.beam(s * w * .48, y, z + e * d * .48, s * tw * .49, y + h, z + e * td * .49, .08, c) for s in (-1, 1) for e in (-1, 1)]; [p.box(s * (w + tw) * .25, y, z, .07, h, .08, c) for s in (-1, 1)]
@into(VEHICLE, "double_bus")
def _(p): p.box(0, .3, 0, 1.66, 3.1, 5.3, "t"); [(p.box(0, y, 0, 1.7, .7, 4.9, "W" + G2), [p.box(0, y, -2.45 + i * .82, 1.72, .7, .1, "t") for i in range(7)]) for y in (1.15, 2.35)]; [p.box(0, y, -2.66, 1.4, .72, .06, G2) for y in (1.1, 2.35)]; p.box(0, 2.0, -2.67, 1.1, .22, .05, "L#ffb52e"); p.box(0, 3.4, 0, 1.5, .08, 5.1, "t+0.15"); lights(p, .58, .5, -2.67, 2.67); p.wheels(.76, .36, [-1.75, 1.65])
@into(VEHICLE, "minibus")
def _(p): p.box(0, .28, 0, 1.46, .7, 3.6, "t"); p.box(0, .98, .1, 1.4, .66, 3.3, "W" + G2); [p.box(0, .98, -1.4 + i * .77, 1.43, .66, .09, "t") for i in range(5)]; p.box(0, 1.62, .1, 1.44, .14, 3.4, "t+0.1"); p.box(0, .78, 0, 1.49, .1, 3.62, WH); p.fru(0, .98, -1.62, 1.3, .3, 1.3, .1, .6, G2); lights(p, .52, .48, -1.81, 1.81); p.wheels(.66, .31, [-1.15, 1.15])
@into(VEHICLE, "bubble")
def _(p): p.blob(0, .62, -.75, .62, .34, .62, "t"); p.blob(0, .66, .75, .64, .4, .62, "t"); p.box(0, .28, 0, 1.24, .42, 2.3, "t"); cabin(p, .66, .1, 1.16, 1.6, .58, .92, 1.0, "t"); [p.blob(s * .56, .42, z, .2, .26, .36, "t-0.08") for s in (-1, 1) for z in (-.8, .8)]; [p.blob(s * .42, .66, -1.2, .12, .12, .08, LI) for s in (-1, 1)]; [p.box(s * .45, .5, 1.32, .14, .1, .05, RE) for s in (-1, 1)]; p.box(0, .28, -1.32, 1.1, .1, .08, ME); p.wheels(.58, .28, [-.8, .8])
@into(VEHICLE, "black_cab")
def _(p): p.box(0, .28, 0, 1.42, .5, 3.0, "t"); p.box(0, .7, -.95, 1.0, .16, 1.0, "t+0.06"); cabin(p, .78, .3, 1.32, 1.9, .62, 1.16, 1.5, "t"); p.box(0, 1.44, -.3, .5, .16, .18, "L#ffb52e"); p.box(0, .4, -1.52, .5, .32, .05, ME); lights(p, .52, .52, -1.52, 1.52); p.wheels(.66, .3, [-.95, .95])
@into(VEHICLE, "ape")
def _(p): p.box(0, .3, -.6, 1.0, .5, 1.0, "t"); cabin(p, .8, -.6, .96, .95, .62, .84, .75, "t"); p.box(0, .42, .65, 1.2, .14, 1.5, "t-0.1"); [p.box(s * .58, .56, .65, .06, .34, 1.5, "t") for s in (-1, 1)]; p.box(0, .56, 1.38, 1.2, .34, .06, "t"); [p.blob(-.3 + (i % 3) * .3, .72, .3 + i // 3 * .4, .17, .16, .17, ("#c8402f", "#f2c230", "#5f9f4a")[i % 3]) for i in range(6)]; lights(p, .32, .5, -1.11, 1.42); p.wheels(.55, .24, [.75]); p.wheels(.001, .24, [-.75], .14)
@into(VEHICLE, "scooter")
def _(p): p.wheels(.0001, .24, [-.6, .58], .12); p.box(0, .24, 0, .34, .1, .8, "t"); p.blob(0, .5, .45, .2, .24, .38, "t"); p.box(0, .72, .38, .26, .08, .62, "#5a3a2a"); p.fru(0, .26, -.48, .42, .12, .34, .08, .6, "t"); p.beam(0, .3, -.6, 0, .98, -.42, .07, ME); p.box(0, .98, -.42, .6, .05, .05, TY); p.blob(0, .9, -.52, .09, .09, .07, LI); p.box(0, .52, .84, .12, .08, .05, RE)
@into(VEHICLE, "tuktuk")
def _(p): p.box(0, .3, .15, 1.2, .36, 1.9, "t"); p.fru(0, .3, -.95, .9, .5, .6, .25, .62, "t"); p.box(0, .92, -.86, .84, .55, .05, "W" + G2); [p.beam(s * .55, .6, z, s * .52, 1.6, z, .05, ME) for s in (-1, 1) for z in (-.75, .3, 1.02)]; p.box(0, 1.58, .12, 1.26, .1, 2.0, "t+0.12"); p.box(0, 1.5, .12, 1.3, .1, 2.04, "#f2c230"); p.box(0, .66, .7, 1.05, .14, .5, "#c8402f"); p.box(0, .8, .96, 1.05, .42, .1, "#c8402f"); p.blob(0, .72, -1.14, .11, .11, .06, LI); p.wheels(.54, .25, [.75]); p.wheels(.001, .25, [-.9], .13)
@into(VEHICLE, "songthaew")
def _(p): p.box(0, .28, 0, 1.44, .45, 3.2, "t"); p.box(0, .72, -1.15, 1.2, .14, .7, "t"); cabin(p, .73, -.55, 1.34, .9, .62, 1.2, .7, "t"); [p.box(s * .66, .73, .75, .06, .3, 1.6, "t") for s in (-1, 1)]; [p.beam(s * .64, .9, z, s * .64, 1.62, z, .05, ME) for s in (-1, 1) for z in (0, .75, 1.5)]; p.box(0, 1.6, .75, 1.44, .1, 1.7, "t+0.1"); [p.box(s * .45, .73, .75, .3, .22, 1.5, "#8a5a36") for s in (-1, 1)]; lights(p, .5, .5, -1.61, 1.61); p.wheels(.64, .29, [-1.0, .95])
@into(VEHICLE, "food_truck")
def _(p): p.box(0, .3, 0, 1.5, 1.75, 3.2, "t"); p.box(0, .3, 0, 1.53, .4, 3.22, WH); p.box(0, 1.15, -1.61, 1.2, .6, .05, G2); [(p.box(s * .77, 1.0, .3, .04, .65, 1.6, "L#fff0c8"), p.sheet([(s * .76, 1.75, -.5), (s * .76, 1.75, 1.1), (s * 1.0, 1.5, 1.1), (s * 1.0, 1.5, -.5)], WH)) for s in (-1, 1)]; p.box(0, 2.05, .3, .5, .24, .6, ME); lights(p, .52, .5, -1.62, 1.62); p.wheels(.68, .31, [-1.0, 1.0])
@into(VEHICLE, "camper")
def _(p): p.box(0, .28, 0, 1.5, .5, 3.3, WH); p.box(0, .62, 0, 1.53, .16, 3.32, "t"); p.box(0, .78, .35, 1.48, 1.2, 2.5, WH); p.box(0, 1.55, -.95, 1.44, .5, .9, WH); p.fru(0, .78, -1.25, 1.34, .7, 1.3, .2, .75, G2); [p.box(s * .75, 1.05, .5, .03, .5, .9, "W#6f97ab") for s in (-1, 1)]; p.box(0, 1.98, .7, .6, .14, .8, ME); lights(p, .54, .5, -1.66, 1.66); p.wheels(.68, .31, [-1.05, 1.05])
@into(VEHICLE, "kei_truck")
def _(p): p.box(0, .26, 0, 1.3, .16, 2.9, ME); p.box(0, .4, -1.0, 1.34, .45, .85, "t"); cabin(p, .85, -.98, 1.32, .82, .6, 1.22, .66, "t"); [p.box(s * .64, .42, .5, .05, .34, 1.9, "t") for s in (-1, 1)]; p.box(0, .42, 1.43, 1.3, .34, .05, "t"); [p.box(-.3 + (i % 2) * .6, .44, 0 + i // 2 * .55, .5, .35, .45, ("#d9b86a", "#c98f5a")[i % 2]) for i in range(5)]; lights(p, .5, .5, -1.44, 1.46); p.wheels(.6, .26, [-.95, .9])
@into(VEHICLE, "school_bus")
def _(p): p.box(0, .32, .35, 1.6, 1.0, 4.4, "t"); p.box(0, 1.3, .35, 1.56, .62, 4.3, "W" + G2); [p.box(0, 1.3, -1.8 + i * .72, 1.6, .62, .09, "t") for i in range(7)]; p.box(0, 1.92, .35, 1.56, .2, 4.3, "t+0.1"); p.box(0, .32, -2.25, 1.3, .62, .9, "t"); [p.box(0, y, .35, 1.63, .06, 4.42, K) for y in (.62, .95)]; p.box(-.83, .8, -1.2, .06, .3, .3, "#c8322a"); p.box(0, 1.3, -1.87, 1.4, .6, .05, G2); lights(p, .5, .5, -2.71, 2.56); p.wheels(.72, .35, [-1.9, 1.65])
def train(front):
    def f(p, cab=True):
        p.box(0, .12, 0, 1.3, .3, 4.6, "#3b3e44"); p.wheels(.53, .24, [-1.9, -1.2, 1.2, 1.9])
        if front == "bullet":
            p.box(0, .42, .5 if cab else 0, 1.64, .75, 4.3 if cab else 5.3, WH); p.box(0, 1.17, .5 if cab else 0, 1.6, .5, 4.3 if cab else 5.3, "W" + G2); p.box(0, 1.6, .5 if cab else 0, 1.5, .3, 4.3 if cab else 5.3, WH); p.box(0, .98, .5 if cab else 0, 1.67, .14, 4.3 if cab else 5.3, "t")
            [p.box(0, 1.17, -1.4 + i * .8 + (.3 if cab else -.2), 1.63, .5, .3, WH) for i in range(5)]
            if cab:
                a = [(-.82, .42), (.82, .42), (.82, 1.15), (.6, 1.88), (-.6, 1.88), (-.82, 1.15)]; b = [(-.5, .42), (.5, .42), (.48, .6), (.3, .78), (-.3, .78), (-.48, .6)]
                for i in range(6): j = (i + 1) % 6; p.face([(*a[i], -1.64), (*a[j], -1.64), (*b[j], -2.72), (*b[i], -2.72)], (0, .9, -1.8), "t" if i == 0 else WH)
                p.face([(x, y, -2.72) for x, y in b], (0, .6, 0), "t"); p.sheet([(-.42, 1.62, -1.98), (.42, 1.62, -1.98), (.36, 1.2, -2.36), (-.36, 1.2, -2.36)], G2); [p.box(s * .36, .56, -2.74, .16, .1, .05, LI) for s in (-1, 1)]
        elif front == "tram":
            p.box(0, .35, 0, 1.6, .8, 5.0, "t"); p.box(0, 1.15, 0, 1.55, .75, 4.9, "W" + G2); [p.box(0, 1.15, -2.4 + i * .8, 1.58, .75, .12, "t+0.25") for i in range(7)]; p.box(0, 1.9, 0, 1.62, .18, 5.1, WH); p.box(0, 2.08, 0, .9, .2, 3.4, "t-0.05"); p.box(0, .95, 0, 1.64, .1, 5.05, GD); p.beam(0, 2.2, .3, 0, 2.95, -.7, .05, K); p.box(0, 2.93, -.7, .9, .05, .08, K)
            if cab: p.box(0, .5, -2.52, 1.1, .5, .06, "t+0.1"); p.blob(0, .8, -2.56, .14, .14, .06, LI); p.box(0, 1.2, -2.48, 1.3, .62, .06, G2); p.box(0, 1.9, -2.55, .8, .2, .06, "L#ffb52e")
        else:
            p.box(0, .4, 0, 1.64, .8, 5.25, "t"); p.box(0, 1.2, 0, 1.6, .6, 5.15, "W" + G2); [p.box(0, 1.2, -2.45 + i * .82, 1.63, .6, .26, WH) for i in range(7)]; p.box(0, 1.8, 0, 1.6, .28, 5.2, WH); p.box(0, 2.08, 0, 1.2, .12, 4.8, ME); p.box(0, .72, 0, 1.67, .12, 5.27, WH); p.box(0, .42, 1.4, 1.68, 1.4, .06, "#2a3038") 
            if cab: p.fru(0, .4, -2.66, 1.6, .1, 1.5, .02, 1.7, "t"); p.box(0, 1.15, -2.68, 1.25, .6, .06, G2); [p.box(s * .55, .6, -2.72, .24, .16, .05, LI) for s in (-1, 1)]; p.box(0, 1.84, -2.68, .8, .18, .05, "L#ffb52e")
    return f
for kind in ("bullet", "tram", "train"):
    for part, cab in (("cab", True), ("car", False)): q = Pen(); train(kind)(q, cab); VEHICLE[kind + "_" + part] = (q,)
def hull(p, w, l, h, c, deck="#a8743f", y=-.35, bow=.5):
    n = [(-w, l), (w, l), (w * 1.05, 0), (w * .75, -l * .62), (0, -l), (-w * .75, -l * .62), (-w * 1.05, 0)]
    lo = [(x * .7, z * .9) for x, z in n]
    rise = lambda z: h + (bow * max(-z / l, 0) ** 2)
    for i in range(7): j = (i + 1) % 7; p.face([(lo[i][0], y, lo[i][1]), (lo[j][0], y, lo[j][1]), (n[j][0], rise(n[j][1]), n[j][1]), (n[i][0], rise(n[i][1]), n[i][1])], (0, h, 0), c)
    p.face([(x * .93, h * .72, z * .93) for x, z in n], (0, -9, 0), deck)
    for i in range(7): j = (i + 1) % 7; p.beam(n[i][0], rise(n[i][1]), n[i][1], n[j][0], rise(n[j][1]), n[j][1], .1, WH)
@into(VEHICLE, "felucca")
def _(p): hull(p, .95, 2.6, .55, "t"); p.cyl(0, .4, -.6, .07, .05, 2.6, WD, 6); p.beam(.02, .9, -1.9, .02, 5.2, 1.3, .08, WD); p.sheet([(.04, .95, -1.85), (.04, 5.15, 1.25), (.3, .95, 1.7)], WH); p.box(0, .4, 1.6, 1.4, .3, .4, WD)
@into(VEHICLE, "dhow")
def _(p): hull(p, 1.15, 3.0, .75, "t", bow=.9); p.box(0, .55, 1.9, 1.7, .9, 1.2, "t+0.12"); p.box(0, 1.45, 1.9, 1.9, .1, 1.5, "t-0.1"); p.cyl(0, .5, -.5, .08, .05, 3.2, WD, 6); p.beam(.02, 1.5, -2.2, .02, 5.0, 1.0, .09, WD); p.sheet([(.04, 1.55, -2.1), (.04, 4.95, .95), (.4, 1.6, 1.0)], "#f3e6cc")
@into(VEHICLE, "junk")
def _(p):
    hull(p, 1.1, 3.0, .7, "t", bow=.7); p.box(0, .5, 1.9, 1.7, .8, 1.4, "t+0.1"); p.roof("gable", 0, 1.3, 1.9, 1.9, 1.7, .5, "#8a3a2a")
    for z, h, w in ((-1.6, 2.6, .8), (.2, 3.6, 1.05)):
        p.cyl(0, .5, z, .07, .05, h, WD, 6)
        for i in range(5): y = .9 + h * .17 * i; p.sheet([(.04, y, z - w * .5), (.04, y + h * .16, z - w * .5 + .05), (.04, y + h * .16 + .15, z + w - i * .08), (.04, y + .1, z + w - i * .06)], "#c8502f" if i % 2 else "#d8683f"); p.beam(.05, y, z - w * .55, .05, y + .12, z + w, .05, WD)
@into(VEHICLE, "longtail")
def _(p): hull(p, .62, 3.0, .42, "t", bow=1.1); [p.beam(s * .5, .4, z, s * .5, 1.5, z, .05, WD) for s in (-1, 1) for z in (-.8, 1.2)]; p.box(0, 1.5, .2, 1.2, .08, 2.3, "#2f6fae"); [p.ring(0, 1.1, -2.72, .16, .06, c, 8, "z") for c in ("#f2c230",)]; [p.box(-.1 + i * .1, .75, -2.8, .06, .5, .04, ("#e36a8a", "#f2c230", "#3f8f5b")[i]) for i in range(3)]; p.box(0, .55, 2.3, .35, .35, .5, K); p.beam(0, .7, 2.4, 0, .0, 4.0, .06, ME)
@into(VEHICLE, "gondola")
def _(p): hull(p, .55, 3.0, .4, "#26282e", "#3a3030", bow=1.0); p.box(0, .3, .2, .7, .35, .9, "t"); p.box(0, .65, .6, .7, .35, .12, "t+0.1"); p.box(0, 1.2, -2.95, .06, .5, .3, ME); p.beam(.35, .3, 1.8, 1.0, 2.4, 1.2, .05, WD); [p.blob(s * .3, .72, -.6, .1, .1, .1, GD) for s in (-1, 1)]
@into(VEHICLE, "motorboat")
def _(p): hull(p, .95, 2.4, .6, "t", WH, bow=.35); p.fru(0, .6, -.4, 1.4, .9, 1.2, .35, .5, G2); p.box(0, .5, .5, 1.3, .3, .5, "#c8402f"); p.box(0, .5, 1.3, 1.3, .3, .4, "#c8402f"); p.box(0, .3, 2.3, .4, .7, .4, K)
@into(VEHICLE, "sailboat")
def _(p): hull(p, .95, 2.4, .6, "t", bow=.3); p.box(0, .5, .2, 1.0, .4, 1.2, WH); p.cyl(0, .6, -.3, .06, .04, 4.4, ME, 6); p.beam(0, 1.3, -.3, 0, 1.3, 1.9, .06, ME); p.sheet([(.03, 1.4, -.25), (.03, 4.9, -.25), (.25, 1.4, 1.85)], WH); p.sheet([(-.03, .95, -2.2), (-.03, 4.5, -.4), (-.2, 1.2, -.4)], "t+0.2")
@into(VEHICLE, "fishing_boat")
def _(p): hull(p, 1.05, 2.6, .7, "t", bow=.6); p.box(0, .55, .7, 1.2, 1.1, 1.2, WH); p.box(0, 1.1, .08, 1.0, .4, .05, G2); p.box(0, 1.65, .7, 1.4, .1, 1.5, "t"); p.beam(0, .5, 1.8, 0, 2.8, 1.9, .08, WD); p.beam(0, 2.6, 1.9, 0, 1.6, 2.6, .05, WD); [p.cyl(-.4 + i * .4, .5, -1.0, .2, .2, .3, ("#e8742f", "#f2c230", "#e8742f")[i], 8) for i in range(3)]
@into(VEHICLE, "trajinera")
def _(p): p.fru(0, -.3, 0, 1.6, 4.4, 1.9, 5.0, .8, "t"); p.box(0, .5, 0, 1.8, .06, 4.8, "#e8c060"); [p.beam(s * .85, .5, z, s * .85, 2.2, z, .07, "#2f7f8a") for s in (-1, 1) for z in (-1.8, 0, 1.8)]; p.roof("gable", 0, 2.2, 0, 2.2, 4.4, .5, "#f2c230", "#e36a8a"); [p.blob(-.9 + i * .3, 2.35 + math.sin(math.pi * i / 6) * .35, -2.22, .17, .17, .1, ("#e36a8a", "#c8402f", "#f4f1ea", "#7a4fa0")[i % 4]) for i in range(7)]; p.box(0, .56, 0, .6, .5, 2.6, "#2f7f8a"); [p.box(s * .6, .56, 0, .25, .32, 2.6, "#c8402f") for s in (-1, 1)]
@into(VEHICLE, "steamer")
def _(p): hull(p, 1.35, 4.2, .8, WH, bow=.4); p.box(0, .6, .3, 2.1, 1.0, 5.2, WH); p.box(0, .95, .3, 2.14, .45, 4.8, "W" + G2); p.box(0, 1.6, .3, 2.5, .1, 5.8, "#a8743f"); p.box(0, 1.7, .2, 1.4, .8, 2.6, WH); p.box(0, 1.95, .2, 1.44, .4, 2.3, "W" + G2); p.box(0, 2.5, .2, 1.8, .08, 3.1, WH); p.cyl(0, 2.5, .6, .26, .24, 1.2, "t", 10); p.cyl(0, 3.4, .6, .27, .27, .16, K, 10); [(p.push(s * 1.45, .55, .4, 0, 0, 90), p.cyl(0, -.16, 0, .85, .85, .32, "t", 14), p.cyl(0, -.18, 0, .5, .5, .36, GD, 12), p.pop()) for s in (-1, 1)]; p.beam(0, .8, 3.8, 0, 2.2, 4.0, .05, WD)
@into(VEHICLE, "canoe")
def _(p): hull(p, .5, 2.2, .35, "t", bow=.35); [p.box(0, .25, z, .8, .06, .24, WD) for z in (-.8, .9)]; p.beam(.6, .9, .9, -.2, -.1, .6, .05, WD)
@into(VEHICLE, "rowboat")
def _(p): hull(p, .7, 1.7, .5, "t", bow=.25); [p.box(0, .34, z, 1.15, .07, .3, WD) for z in (-.5, .6)]; [p.beam(s * .7, .55, .1, s * 1.7, .0, .5, .06, "#d9b86a") for s in (-1, 1)]
def liner(p, city=True):
    n = [(-3.2, 14), (3.2, 14), (3.4, 4), (3.2, -7), (0, -15), (-3.2, -7), (-3.4, 4)]
    for i in range(7): j = (i + 1) % 7; a, b = n[i], n[j]; p.face([(a[0] * .7, -1, a[1] * .93), (b[0] * .7, -1, b[1] * .93), (b[0], 2.6, b[1]), (a[0], 2.6, a[1])], (0, 1, 0), "#23405f"); p.face([(a[0], 2.6, a[1]), (b[0], 2.6, b[1]), (b[0], 3.2, b[1]), (a[0], 3.2, a[1])], (0, 2.6, 0), WH); p.face([(a[0] * .72, -.1, a[1] * .935), (b[0] * .72, -.1, b[1] * .935), (b[0] * .75, .3, b[1] * .942), (a[0] * .75, .3, a[1] * .942)], (0, 0, 0), "t")
    p.face([(x * .98, 3.1, z * .98) for x, z in n], (0, -9, 0), "#c99a62")
    for i, (w, l, z) in enumerate(((5.8, 19, 2.6), (5.4, 17, 2.8), (5.0, 15, 3.0), (4.2, 11, 2.6))): y = 3.1 + i * 1.3; p.box(0, y, z, w, 1.3, l, WH, True); p.box(0, y + .35, z, w + .06, .55, l - .6, "W" + G2); [p.box(0, y + .35, z - l / 2 + .8 + k * 1.2, w + .1, .55, .22, WH) for k in range(int((l - 1) / 1.2) + 1)]; p.box(0, y + 1.22, z, w + .5, .1, l + .5, WH)
    p.box(0, 8.3, -2.2, 5.4, 1.1, 1.8, WH); p.box(0, 8.6, -3.12, 5.2, .55, .06, G2); p.box(0, 8.35, 6.4, 3, .08, 3.6, "#5fc8e0"); p.beam(1.6, 8.3, 7, 1.6, 9.8, 4.4, .3, "#f2c230"); p.fru(0, 8.3, 2.2, 2.2, 3, 1.7, 2.2, 2.6, "t"); p.box(0, 10.4, 2.1, 1.9, .4, 2.4, K); p.cyl(0, 9.4, -2.2, .08, .04, 2.4, ME, 6)
    [(p.blob(s * 3.25, 4.1, -2 + k * 2.6, .3, .32, .95, "#e8742f"), p.box(s * 3.1, 4.4, -2 + k * 2.6, .2, .1, 1.4, WH)) for s in (-1, 1) for k in range(5)]
q = Pen(); liner(q); VEHICLE["cruise_ship"] = (q,)
@into(VEHICLE, "bicycle")
def _(p):
    for z in (-.55, .55): p.ring(0, .34, z, .32, .05, TY, 12, "x"); [p.beam(0, .34, z, 0, .34 + math.cos(a) * .3, z + math.sin(a) * .3, .015, ME) for a in [math.tau * i / 8 for i in range(8)]]; p.blob(0, .34, z, .05, .05, .05, ME)
    p.beam(0, .34, .55, 0, .36, .05, .05, "t"); p.beam(0, .36, .05, 0, .82, .22, .06, "t"); p.beam(0, .36, .05, 0, .78, -.36, .07, "t"); p.beam(0, .76, .2, 0, .8, -.36, .06, "t"); p.beam(0, .34, .55, 0, .76, .2, .045, "t"); p.beam(0, .34, -.55, 0, .98, -.36, .06, ME); p.box(0, .98, -.36, .56, .05, .05, TY); p.box(0, .82, .24, .2, .08, .32, "#5a3a2a"); p.box(0, .7, -.62, .36, .24, .26, "#c98f5a"); p.blob(.16, 1.03, -.36, .05, .05, .05, GD); p.blob(0, .62, -.72, .05, .05, .04, LI); p.box(0, .6, .74, .1, .08, .04, RE); [p.box(s * .12, .3 + s * .1, .05, .12, .04, .1, TY) for s in (-1, 1)]

# The level crossing: track in the road, and the gate that swings separately.
@into(NATURE, "rail_crossing", "Perlintasan Kereta", "Level Crossing", 4, ["#55585d", "#6b6259"])
def _(p):
    p.box(0, 0, 0, 4, .06, 4, "t"); [p.box(x, .06, 0, .1, .02, 4, "#e9e5da") for x in ()]
    p.box(0, .06, 1, 4, .05, 1.9, "#7d6f5c"); [p.box(-1.8 + i * .4, .1, 1, .34, .02, 1.8, "#8f7f68") for i in range(10)]; [p.box(0, .1, 1 + s * .53, 4, .07, .08, "#aab2b8") for s in (-1, 1)]
    [p.box(x, .062, z, 1.7, .012, .22, WH) for x, z in ((-1, 1.9 - .0), ) if False]; [p.box(s * .95, .062, -.35 if s < 0 else -.35, 1.6, .012, .16, WH) for s in (-1, 1)]; [p.box(0, .062, z, .12, .012, .5, WH) for z in (-1.6, -.9)]
@into(VEHICLE, "gate_post")
def _(p): p.box(0, 0, 0, .34, .9, .34, ME); p.box(0, .9, 0, .1, 1.7, .1, "#5a5f66"); [(p.push(0, 2.35, .08, 0, 0, a), p.box(0, -.06, 0, .95, .14, .03, WH), p.box(-.3, -.06, .005, .2, .14, .03, "#c8322a"), p.box(.3, -.06, .005, .2, .14, .03, "#c8322a"), p.pop()) for a in (45, -45)]; p.box(0, 1.62, .06, .7, .26, .08, K)
@into(VEHICLE, "gate_arm")
def _(p): p.box(1.75, -.06, 0, 3.6, .13, .08, WH); [p.box(.5 + i * .8, -.065, 0, .4, .14, .09, "#c8322a") for i in range(4)]; p.box(-.3, -.12, 0, .5, .26, .16, "#5a5f66"); p.blob(3.5, 0, 0, .07, .07, .07, "L#ff4a3a")

def flagpoles():
    import flags
    out = {}
    for code in flags.CODES:
        q = Pen(); q.box(0, 0, 0, 1.4, .2, 1.4, "#a9a59b", True); q.box(0, .2, 0, .9, .2, .9, WH, True); q.cyl(0, .4, 0, .06, .04, 5.4, "#e8e8e8", 6); q.blob(0, 5.85, 0, .1, .1, .1, "#d9a441"); q.solid(0, .4, 0, .2, 5.4, .2)
        flags.on_pole(q, code, .05); out["flagpole_" + code.lower()] = q
    return out


if __name__ == "__main__":
    save("data/models/flagpoles.json", flagpoles())
    save("data/models/nature.json", {k: v[0] for k, v in NATURE.items()}); save("data/models/stages.json", {k: v[0] for k, v in STAGE.items()}); save("data/models/vehicles.json", {k: v[0] for k, v in VEHICLE.items()})
    print(len(NATURE), len(STAGE), len(VEHICLE))
