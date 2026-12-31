"""Writes the rooms one can go into: data/living/rooms.json (what stands where and
what it tells) and data/models/rooms.json (how it looks), and adds the English
words to tools/lang_en.txt.   python tools/make_rooms.py, then tools/make_lang.py"""
import json, math, sys
sys.path.insert(0, "tools/world")
from draw import Pen, save

M = {}
W, D, H = 14.0, 9.0, 4.8          # the room, open towards +z where the eye is
WOOD, DARK, STEEL, WHITE, INK = "#b9804f", "#7a4a2a", "#aeb6bc", "#f6f2e8", "#33363b"


def shell(name, wall, low, floor, floor2, trim, deco):
    p = Pen()
    for i in range(7):
        for j in range(5):
            p.box(-6 + i * 2, -.2, -3.6 + j * 1.8, 2, .2, 1.8, floor if (i + j) % 2 else floor2)
    p.box(0, 0, -D / 2 - .15, W + .6, H, .3, wall)
    p.box(0, 0, -D / 2 + .03, W, 1.0, .06, low).box(0, 1.0, -D / 2 + .05, W, .1, .1, trim)
    for s in (-1, 1):
        p.box(s * (W / 2 + .15), 0, 0, .3, H, D, wall).box(s * (W / 2 - .03), 0, 0, .06, 1.0, D, low).box(s * (W / 2 - .05), 1.0, 0, .1, .1, D, trim)
        # A window to the garden.
        p.box(s * (W / 2 - .04), 1.7, 1.9, .08, 1.9, 2.3, trim).box(s * (W / 2 - .07), 1.82, 1.9, .08, 1.66, 2.06, "#bfe3ef").box(s * (W / 2 - .1), 1.82, 1.9, .08, 1.66, .07, trim).box(s * (W / 2 - .1), 2.6, 1.9, .08, .07, 2.06, trim)
    p.box(0, 0, 3.75, 2.2, .03, 1.1, trim).box(0, .03, 3.75, 1.9, .02, .8, "#e8d49a")   # the mat at the way out
    for x in (-3.4, 3.4): p.cyl(x, 4.35, 0, .5, .32, .16, "#fff6d8", 12).cyl(x, 4.5, 0, .03, .03, .3, INK, 6)
    deco(p)
    M["room_" + name] = p


def books(p, x, y, z, w, seed=0, h=.42):
    c = ["#c8402f", "#2f6fae", "#3f8f5b", "#d9a441", "#7a4fa0", "#e36a8a", "#2f8f9a"]
    k = int(w / .15)
    for i in range(k): p.box(x - w / 2 + .08 + i * .15, y, z, .125, h * (.8 + .2 * ((i * 7 + seed) % 3) / 2), .3, c[(i * 3 + seed) % 7])


def shelf(p, x, z, w=2.2, rows=3, seed=0, c=WOOD):
    p.box(x, 0, z - .2, w, .62 * rows + .1, .06, DARK)
    for s in (-1, 1): p.box(x + s * w / 2, 0, z, .08, .62 * rows + .1, .46, c)
    for r in range(rows + 1): p.box(x, .62 * r, z, w, .08, .46, c)
    for r in range(rows): books(p, x, .62 * r + .08, z, w - .15, seed + r)


def table(p, w=1.5, d=.9, h=.75, c=WOOD, x=0, z=0):
    p.box(x, h - .08, z, w, .08, d, c)
    for a in (-1, 1):
        for b in (-1, 1): p.box(x + a * (w / 2 - .08), 0, z + b * (d / 2 - .08), .09, h - .08, .09, DARK)
    return p


def frame(p, x, y, w, h, c, inside, z=-D / 2 + .06): p.box(x, y, z, w, h, .08, c).box(x, y + .07, z + .03, w - .14, h - .14, .06, inside)


def pot(p, x, z, c="#c87a4a", leaf="#4f9a45"):
    p.cyl(x, 0, z, .24, .32, .45, c, 10)
    for i in range(5): p.blob(x + math.cos(i * 1.26) * .2, .8 + .12 * (i % 2), z + math.sin(i * 1.26) * .2, .2, .36, .2, leaf)


# --- School
def d(p):
    for i, c in enumerate(["#ffb3a7", "#ffe08a", "#bfe6b0", "#a8d4f0", "#e0c0f0"]): p.sheet([[-6.4 + i * .8, 4.4, -4.4], [-5.7 + i * .8, 4.4, -4.4], [-6.05 + i * .8, 3.8, -4.4]], c)
    for x in (-3.3,): table(p, 1.3, .7, .62, "#e0b880", x, -.3); p.box(x - .3, .62, -.3, .4, .05, .3, "#2f6fae").box(x + .3, .62, -.3, .35, .02, .28, WHITE)
    pot(p, 6.4, -4.0)
shell("school", "#fbeec6", "#8fc7c0", "#e0bd8c", "#d6b07c", "#b9804f", d)
p = Pen().cyl(0, 0, 0, .38, .3, .1, DARK, 12).cyl(0, .1, 0, .05, .05, .32, "#d9a441", 8).ring(0, 1.0, 0, .62, .05, "#d9a441", 16, "z").blob(0, 1.0, 0, .55, .55, .55, "#4f9fd0")
for a, h, s in [(.3, .1, .26), (1.2, .28, .2), (2.3, -.12, .28), (3.4, .16, .3), (4.6, -.2, .22), (5.5, .22, .24)]: p.blob(math.cos(a) * .4, 1.0 + h, math.sin(a) * .4, s, s * .9, s, "#6fae52", .1, int(a * 9))
M["show_globe"] = p
M["show_board"] = Pen().box(0, .75, 0, 3.0, 1.75, .1, WOOD).box(0, .85, .05, 2.8, 1.55, .06, "#2f5f4f").box(0, .7, .14, 2.6, .06, .2, DARK).box(-.6, .76, .16, .22, .05, .06, WHITE).box(.5, .76, .16, .2, .05, .06, "#ffe08a").box(-1.2, 0, 0, .1, .8, .4, WOOD).box(1.2, 0, 0, .1, .8, .4, WOOD)
p = Pen().cyl(0, 0, 0, .5, .42, .1, INK, 12).cyl(0, .1, 0, .05, .05, 1.0, STEEL, 8).blob(0, 1.3, 0, .32, .32, .32, "#ffc23c")
for r, s, c, a in [(.55, .09, "#c9a58a", .4), (.75, .12, "#4f9fd0", 2.2), (.98, .11, "#d8653a", 4.0), (1.25, .2, "#e0b080", 5.4)]: p.ring(0, 1.3, 0, r, .02, STEEL, 20).blob(math.cos(a) * r, 1.3, math.sin(a) * r, s, s, s, c)
M["show_planets"] = p
p = table(Pen(), 1.4, .8); p.box(0, .75, 0, .5, .08, .5, INK).beam(0, .8, -.16, 0, 1.45, -.16, .12, "#e4e8ea").beam(0, 1.5, -.12, 0, 1.15, .1, .14, "#2f6fae").cyl(0, 1.02, .1, .05, .07, .14, INK, 8).box(0, .98, .08, .4, .04, .3, INK).box(.5, .75, .1, .3, .02, .2, "#bfe3ef")
M["show_microscope"] = p
p = table(Pen(), 1.8, .7); p.box(0, .75, 0, 1.5, .08, .16, DARK).box(-.72, .75, 0, .08, 1.0, .16, DARK).box(.72, .75, 0, .08, 1.0, .16, DARK).box(0, 1.7, 0, 1.5, .08, .16, DARK)
for r, c in enumerate(["#c8402f", "#ffb02e", "#3f8f5b", "#2f6fae"]):
    y = .95 + r * .2; p.beam(-.7, y, 0, .7, y, 0, .025, STEEL)
    for i in range(8): p.blob(-.58 + i * .13 + (.2 if i > 3 + r % 2 else 0), y, 0, .06, .09, .09, c)
M["show_abacus"] = p
p = table(Pen(), 1.7, .9)
for i, c in enumerate(["#e0402f", "#ffd23c", "#2f6fce"]): p.cyl(-.5 + i * .5, .75, .1, .18, .2, .22, WHITE, 10).cyl(-.5 + i * .5, .95, .1, .17, .17, .03, c, 10)
p.box(0, .75, -.25, 1.4, .9, .06, WHITE)
for i, c in enumerate(["#ff8a2e", "#4fae4f", "#8a4fae"]): p.blob(-.42 + i * .42, 1.25, -.2, .16, .16, .03, c)
M["show_paint"] = p

# --- Hospital
def d(p):
    p.box(0, 2.6, -4.42, .3, 1.1, .08, "#e0402f").box(0, 3.0, -4.42, 1.1, .3, .08, "#e0402f")
    for x in (-5.6, 5.6): p.box(x, 0, 2.7, 1.8, .4, .5, "#8fc7e0").box(x, .4, 2.95, 1.8, .45, .1, "#8fc7e0")
    pot(p, 6.4, -4.0, WHITE)
shell("hospital", "#f2f7f8", "#a8dcd6", "#e4ecee", "#d8e4e8", "#6fb7c0", d)
p = Pen()
p.box(0, .3, 0, 1.5, .12, 2.3, STEEL).box(0, .42, 0, 1.4, .22, 2.2, WHITE).box(0, .5, .45, 1.46, .2, 1.4, "#8fc7e0").box(0, .64, -.8, 1.0, .16, .42, "#ffffff").box(0, .3, -1.15, 1.5, .85, .08, "#6fb7c0").box(0, .3, 1.15, 1.5, .5, .08, "#6fb7c0")
for a in (-.65, .65):
    for b in (-1.0, 1.0): p.cyl(a, 0, b, .07, .07, .3, INK, 8)
M["show_bed"] = p
p = table(Pen(), 1.3, .8); p.ring(0, 1.2, 0, .32, .06, INK, 14, "z", math.pi, math.tau).beam(-.32, 1.2, 0, -.26, 1.75, 0, .05, STEEL).beam(.32, 1.2, 0, .26, 1.75, 0, .05, STEEL).beam(0, .88, 0, 0, .8, .2, .06, INK).cyl(0, .76, .26, .16, .16, .07, "#d9dfe2", 12).cyl(0, .83, .26, .1, .1, .03, "#e0402f", 12)
M["show_stethoscope"] = p
p = Pen().box(0, .0, 0, 1.5, .1, .5, INK).box(0, .1, -.1, 1.5, 2.1, .14, STEEL).box(0, .22, 0, 1.3, 1.86, .05, "#1f3a52")
p.blob(0, 1.72, .04, .2, .24, .04, "#e8f4fa").box(0, .8, .05, .08, .75, .03, "#e8f4fa")
for i in range(4): p.beam(-.36, .98 + i * .13, .05, .36, .98 + i * .13, .05, .045, "#e8f4fa")
p.box(0, .62, .05, .5, .16, .03, "#e8f4fa").beam(-.2, .62, .05, -.24, .28, .05, .07, "#e8f4fa").beam(.2, .62, .05, .24, .28, .05, .07, "#e8f4fa")
M["show_xray"] = p
p = Pen().box(0, 0, 0, .8, .14, .8, "#e4e8ea").box(0, .14, .1, .62, .03, .5, INK).box(0, .14, -.32, .12, 2.1, .1, STEEL).cyl(0, 1.35, -.24, .24, .24, .06, WHITE, 12)
for i in range(9): p.box(.1, .55 + i * .17, -.27, .1 if i % 2 else .18, .025, .04, "#e0402f" if i % 2 else INK)
p.box(0, 1.9, -.1, .5, .06, .5, "#6fb7c0"); M["show_scale"] = p
p = Pen().box(0, 0, 0, 1.3, .85, .7, "#e4e8ea").box(0, .85, 0, 1.4, .12, .8, WHITE).cyl(0, .9, .05, .34, .34, .08, "#8fd0ea", 14).beam(0, .95, -.28, 0, 1.4, -.28, .08, STEEL).beam(0, 1.4, -.28, 0, 1.34, .02, .08, STEEL).cyl(.48, .97, 0, .1, .1, .3, "#ff9fb0", 10).cyl(.48, 1.27, 0, .03, .03, .12, WHITE, 6).box(0, 1.6, -.36, 1.2, .9, .06, "#cfe8f0")
for x, y, r in [(-.3, 1.15, .1), (-.12, 1.3, .07), (.2, 1.12, .08), (-.42, 1.35, .06)]: p.blob(x, y, .12, r, r, r, "#e8f8ff")
M["show_sink"] = p
p = table(Pen(), 1.4, .8); p.box(0, .75, 0, 1.0, .6, .5, "#e0402f").box(0, 1.35, 0, .4, .1, .12, INK).box(0, .9, .26, .1, .32, .03, WHITE).box(0, 1.01, .26, .32, .1, .03, WHITE).cyl(.58, .75, .15, .11, .11, .16, WHITE, 10)
M["show_firstaid"] = p

# --- Fire station
def d(p):
    for i in range(4): p.box(3.0 + i * .8, 1.6, -4.4, .6, .9, .2, "#e8b02e" if i % 2 else "#d9912e").blob(3.0 + i * .8, 2.75, -4.3, .24, .18, .24, "#e0402f")
    for x in (-6.2, -2.0): p.box(x, .005, -.9, .14, .02, 5.4, "#ffd23c")
shell("fire_station", "#f4e4d4", "#c8402f", "#b9bcbd", "#adb1b3", "#8a2f26", d)
p = Pen().cyl(0, 0, 0, .7, .7, .1, "#ffd23c", 14).cyl(0, .1, 0, .09, .09, 4.4, "#d9a441", 10).ring(0, 4.3, 0, .75, .1, INK, 14); M["show_pole"] = p
p = Pen().cyl(0, 0, 0, .3, .34, .15, DARK, 10).box(0, .15, 0, .1, 1.1, .1, DARK).box(0, .5, 0, .8, .85, .4, "#d9912e").box(0, .72, .21, .82, .1, .02, "#f4f1c0").box(0, 1.0, .21, .82, .1, .02, "#f4f1c0").beam(-.42, 1.25, 0, -.6, .7, .05, .2, "#d9912e").beam(.42, 1.25, 0, .6, .7, .05, .2, "#d9912e").blob(0, 1.6, 0, .34, .28, .34, "#e0402f").cyl(0, 1.5, 0, .46, .4, .07, "#c8301f", 12).box(0, 1.55, .32, .2, .24, .06, "#ffd23c"); M["show_suit"] = p
p = Pen().box(0, 0, 0, 1.0, .1, .7, INK).box(-.4, .1, 0, .08, 1.0, .1, "#e0402f").box(.4, .1, 0, .08, 1.0, .1, "#e0402f")
for i in range(4): p.ring(0, .95, -.12 + i * .08, .42 - .03 * (i % 2), .1, "#e8d9b0", 14, "z")
p.beam(.3, .6, .25, .75, .25, .6, .1, "#e8d9b0").cyl(.78, .12, .64, .07, .11, .3, "#d9a441", 8); M["show_hose"] = p
p = Pen().box(0, 0, 0, .1, 1.3, .1, INK).box(0, 1.1, 0, .9, .9, .16, "#e0402f").cyl(0, 1.5, .1, .28, .28, .05, "#ffd23c", 14).push(0, 1.55, .12, 0, 90).cyl(0, 0, 0, .3, .24, .12, "#d9a441", 14).pop().blob(0, 2.15, 0, .16, .14, .16, "#ff6a4a"); M["show_alarm"] = p
p = table(Pen(), 1.1, .7, .5); p.cyl(0, .5, 0, .2, .2, .75, "#e0402f", 12).blob(0, 1.25, 0, .2, .12, .2, "#e0402f").box(0, 1.33, 0, .1, .12, .1, INK).beam(-.05, 1.45, 0, .24, 1.5, 0, .05, INK).beam(-.08, 1.38, 0, -.3, .9, .05, .05, INK).cyl(-.31, .72, .05, .08, .04, .2, INK, 8).box(0, .8, .2, .22, .26, .02, WHITE); M["show_extinguisher"] = p

# --- Police station
def d(p):
    frame(p, 0, 2.2, 3.4, 1.9, DARK, "#e8dfc0")
    p.box(0, 2.35, -4.32, .16, 1.6, .02, "#fbf6e6").box(0, 3.1, -4.32, 3.1, .16, .02, "#fbf6e6").box(-1.0, 2.35, -4.32, .1, 1.6, .02, "#fbf6e6").box(1.0, 2.35, -4.32, .1, 1.6, .02, "#fbf6e6")
    for x, y, c in [(-.5, 2.6, "#c8402f"), (.5, 3.5, "#2f6fae"), (1.3, 2.7, "#3f8f5b"), (-1.3, 3.5, "#d9a441")]: p.box(x, y, -4.31, .5, .3, .03, c)
    pot(p, 6.4, -4.0, "#2f6fae")
shell("police_station", "#e6edf4", "#2f5f9a", "#cfd6dc", "#c3ccd4", "#24456e", d)
p = Pen().cyl(0, 0, 0, .35, .3, .12, INK, 10).cyl(0, .12, 0, .06, .06, 1.0, STEEL, 8).box(0, 1.05, 0, .6, 1.5, .4, INK)
for i, c in enumerate(["#4fce5f", "#ffd23c", "#ff4a3a"]): p.cyl(0, 0, 0, 0, 0, 0, c, 3) if False else p.blob(0, 1.3 + i * .48, .2, .18, .18, .08, c)
M["show_trafficlight"] = p
p = Pen().box(0, 0, .2, 2.3, .03, 1.6, "#4a4f55")
for i in range(5): p.box(-.9 + i * .45, .03, .2, .24, .015, 1.4, WHITE)
p.cyl(-1.0, 0, -.6, .05, .05, 1.5, STEEL, 8).box(-1.0, 1.4, -.6, .8, .8, .06, "#2f6fce").blob(-1.0, 1.98, -.56, .1, .1, .03, WHITE).box(-1.0, 1.55, -.56, .2, .32, .03, WHITE); M["show_crossing"] = p
p = table(Pen(), 1.6, .8); p.box(0, .75, -.05, .9, .5, .4, INK).box(-.2, .85, .16, .4, .28, .02, "#5a6066").cyl(.25, .92, .14, .07, .07, .05, "#d9a441", 8).box(.25, 1.1, .16, .24, .08, .02, "#6fe07a").beam(.35, 1.25, -.1, .35, 1.9, -.1, .03, STEEL).cyl(-.6, .75, .1, .09, .09, .06, INK, 8).beam(-.6, .8, .1, -.6, 1.05, .16, .03, INK).blob(-.6, 1.1, .18, .08, .1, .08, STEEL); M["show_radio"] = p
p = Pen()
for x in (-.55, .25): p.box(x, 0, 0, .6, .06, .6, INK).cyl(x, .06, 0, .24, .06, .85, "#ff7a2e", 12).cyl(x, .34, 0, .175, .13, .18, WHITE, 12)
p.box(.9, 0, 0, .08, 1.0, .3, WHITE); M["show_cones"] = p
p = Pen().box(0, 0, 0, .1, 1.0, .1, DARK).box(0, .9, 0, 1.3, 1.3, .12, "#2f5f9a").blob(0, 1.55, .08, .42, .46, .06, "#d9a441").blob(0, 1.55, .12, .28, .3, .06, "#f4e0a0").box(0, 1.35, .17, .08, .4, .02, "#2f5f9a").box(0, 1.5, .17, .36, .08, .02, "#2f5f9a").box(0, 0, 0, .9, .08, .5, DARK); M["show_badge"] = p

# --- Library
def d(p):
    shelf(p, -5.9, -4.2, 1.7, 4, 5); shelf(p, 5.9, -4.2, 1.7, 4, 2)
    for x, c in ((-2.6, "#e8674f"), (-4.5, "#6fb04c")): p.blob(x, .2, 2.6, .6, .28, .6, c)
    p.cyl(0, .0, 1.6, 1.7, 1.7, .02, "#c8a0d8", 20)
shell("library", "#f6e8d0", "#a8744a", "#c99a68", "#bf8f5c", "#7a4a2a", d)
p = Pen(); shelf(p, 0, 0, 2.2, 3, 1, "#e36a8a"); p.box(0, 1.95, 0, .5, .6, .4, "#a8b8d8").box(-.15, 2.55, 0, .14, .16, .3, "#8fa0c8").box(.15, 2.55, 0, .14, .16, .3, "#8fa0c8").fru(0, 2.71, 0, .3, .3, .02, .02, .35, "#e0402f"); M["show_tales"] = p
p = Pen(); shelf(p, 0, 0, 2.2, 3, 4, "#3f8f9a"); p.blob(-.6, 2.25, 0, .28, .28, .28, "#4f9fd0").ring(-.6, 2.25, 0, .4, .05, "#ffc23c", 14).cyl(.5, 1.95, 0, .14, .14, .5, WHITE, 10).fru(.5, 2.45, 0, .28, .28, .02, .02, .3, "#e0402f"); M["show_science"] = p
p = Pen().cyl(0, 0, 0, .6, .5, .3, DARK, 10).box(0, .3, 0, .3, .5, .3, DARK)
p.face([[-1.2, 1.15, -.35], [0, .85, -.45], [0, .75, .55], [-1.2, 1.05, .55]], [-.6, 0, 0], WHITE).face([[1.2, 1.15, -.35], [0, .85, -.45], [0, .75, .55], [1.2, 1.05, .55]], [.6, 0, 0], WHITE)
p.box(-.5, 1.0, .0, .3, .5, .24, "#e8c06a").fru(-.5, 1.5, 0, .4, .34, .02, .02, .3, "#e0402f").cyl(.55, .95, 0, .06, .05, .3, DARK, 6).blob(.55, 1.45, 0, .28, .3, .28, "#5fae52").blob(0, 1.75, -.1, .18, .18, .18, "#ffd23c"); M["show_popup"] = p
p = table(Pen(), 1.5, .8); p.box(0, .75, -.1, .9, .06, .3, INK).box(0, .85, -.12, .1, .2, .06, INK).box(0, 1.0, -.1, 1.0, .65, .08, INK).box(0, 1.05, -.05, .9, .55, .03, "#8fd0ea").box(0, .75, .22, .7, .04, .2, "#dfe4e8").box(-.2, 1.2, -.03, .3, .06, .02, WHITE).box(.05, 1.35, -.03, .5, .06, .02, "#ffe08a"); M["show_computer"] = p
p = table(Pen(), 1.7, .8); p.box(-.4, .75, .0, .5, .08, .4, "#c8402f").box(-.4, .83, .0, .46, .07, .38, "#2f6fae").cyl(.3, .75, .05, .1, .1, .06, DARK, 8).cyl(.3, .81, .05, .05, .05, .16, DARK, 8).blob(.3, 1.0, .05, .08, .08, .08, "#d9a441").box(.62, .75, .0, .3, .02, .4, WHITE); p.box(.62, .77, -.1, .18, .01, .08, "#e0402f"); M["show_stamp"] = p
p = Pen().blob(0, .32, 0, .85, .4, .7, "#ffb02e").blob(0, .75, -.42, .75, .45, .25, "#ffb02e").cyl(1.15, 0, -.3, .2, .16, .06, INK, 10).cyl(1.15, .06, -.3, .03, .03, 1.7, INK, 6).cyl(1.15, 1.7, -.3, .36, .2, .34, "#fff0c0", 12).box(.1, .66, .15, .5, .06, .34, "#2f6fae"); M["show_reading"] = p

# --- Museum
def d(p):
    for x in (-6.5, 6.5): p.cyl(x, 0, -3.9, .3, .24, 4.4, "#efe6d2", 12)
shell("museum", "#efe4e0", "#8a3f4a", "#e4dccb", "#d2c7b2", "#d9a441", d)
p = Pen().box(0, 0, 0, 3.8, .2, 1.7, "#8a7a62"); B = "#f0e6cc"
p.beam(-1.5, 1.35, 0, .4, 1.5, 0, .12, B).beam(-1.5, 1.35, 0, -2.0, .8, 0, .09, B)
for i in range(6): p.ring(-1.0 + i * .26, 1.15, 0, .3, .05, B, 8, "x", math.pi * -.05, math.pi * 1.05) if False else p.beam(-1.0 + i * .26, 1.42, 0, -1.0 + i * .26, .95, .3, .05, B).beam(-1.0 + i * .26, 1.42, 0, -1.0 + i * .26, .95, -.3, .05, B)
p.beam(.4, 1.5, 0, .95, 2.1, 0, .11, B).fru(1.25, 1.95, 0, .8, .34, .5, .26, .34, B).box(1.35, 1.8, 0, .6, .08, .26, B).blob(1.25, 2.12, .16, .06, .06, .03, INK).blob(1.25, 2.12, -.16, .06, .06, .03, INK)
for i in range(4): p.box(1.15 + i * .13, 1.88, .13, .05, .08, .04, WHITE)
for z in (-.28, .28): p.beam(-.95, 1.3, z, -.7, .75, z, .11, B).beam(-.7, .75, z, -.95, .25, z, .09, B).box(-.85, .2, z, .34, .06, .16, B).beam(.3, 1.3, z, .55, 1.05, z, .05, B)
M["show_dinosaur"] = p
p = Pen().box(0, 0, 0, .9, .8, .9, "#e8dfd0").cyl(0, .8, 0, .16, .34, .3, "#c4633f", 14).cyl(0, 1.1, 0, .34, .4, .22, "#e8b06a", 14).cyl(0, 1.32, 0, .4, .16, .32, "#c4633f", 14).cyl(0, 1.64, 0, .14, .22, .16, "#c4633f", 14).ring(0, 1.22, 0, .39, .04, "#7a3a24", 14); M["show_vase"] = p
p = table(Pen(), 1.6, .9, .85, "#8a3f4a")
for i in range(7): p.cyl(-.55 + (i % 4) * .36 + (.18 if i > 3 else 0), .85, -.18 + .36 * (i // 4), .13, .13, .05, ["#d9a441", "#c0c6ca", "#b5713a"][i % 3], 12)
p.box(0, .85, -.4, 1.6, .4, .03, "#d8ecf2"); M["show_coins"] = p
p = Pen().box(0, 0, 0, 1.2, .7, 1.0, "#e8dfd0").blob(0, 1.15, 0, .55, .46, .45, "#4a4642", .22, 5)
for x, y, z in [(.2, 1.3, .36), (-.25, 1.1, .4), (.05, 1.0, .42)]: p.blob(x, y, z, .1, .09, .05, "#2e2b29")
M["show_meteorite"] = p
M["show_flag"] = Pen().box(0, 0, 0, 1.9, .3, .5, "#8a3f4a").box(0, .3, 0, .12, .8, .12, "#d9a441").box(0, 1.05, 0, 2.3, 1.6, .1, "#d9a441").box(0, 1.13, .03, 2.14, 1.44, .08, WHITE)
M["show_picture"] = Pen().box(0, 0, 0, 1.9, .3, .5, "#8a3f4a").box(0, .3, 0, .12, .8, .12, "#d9a441").box(0, 1.05, 0, 2.3, 1.6, .1, DARK).box(0, 1.13, .03, 2.14, 1.44, .08, WHITE)

# --- Greenhouse
def d(p):
    for x in (-4.6, -1.55, 1.55, 4.6): p.box(x, 1.5, -4.36, 2.6, 2.7, .06, "#cdeef4").box(x, 2.8, -4.31, 2.6, .08, .06, "#5f9f7a")
    for i in (0, 1, 5): p.box(-6 + i * 2.4, 0, 2.9, 1.6, .3, .5, "#8a5a36").blob(-6 + i * 2.4, .45, 2.9, .7, .26, .26, ["#6fb04c", "#4f9a45", "#8fc25a"][i % 3], .15, i)
shell("greenhouse", "#d8efe4", "#5f9f7a", "#c4b48c", "#b8a77e", "#3f7f5b", d)
p = table(Pen(), 2.0, .8)
for i in range(4): p.box(-.72 + i * .48, .75, 0, .4, .2, .5, "#8a5a36").box(-.72 + i * .48, .93, 0, .34, .04, .44, "#4a3222")
p.blob(-.72, .99, 0, .06, .05, .06, "#e8c98a").beam(-.24, .95, 0, -.24, 1.1, 0, .03, "#8fc25a").blob(-.24, 1.13, 0, .08, .04, .05, "#8fc25a").beam(.24, .95, 0, .24, 1.35, 0, .04, "#6fb04c").blob(.14, 1.25, 0, .12, .05, .08, "#6fb04c").blob(.36, 1.32, 0, .12, .05, .08, "#6fb04c").beam(.72, .95, 0, .72, 1.6, 0, .05, "#4f9a45")
for i in range(8): p.blob(.72 + math.cos(i * .785) * .17, 1.72 + math.sin(i * .785) * .17, 0, .1, .1, .04, "#ffd23c")
p.blob(.72, 1.72, .03, .11, .11, .05, DARK); M["show_seeds"] = p
p = Pen().cyl(0, 0, 0, .5, .5, .1, STEEL, 12).cyl(-.1, .1, 0, .38, .32, .75, "#4f9fd0", 14).beam(.2, .35, 0, .8, .95, 0, .1, "#4f9fd0").cyl(.86, .9, 0, .08, .17, .12, "#3f7fae", 10).ring(-.2, .95, 0, .3, .06, "#3f7fae", 10, "z", 0, math.pi)
for i in range(5): p.blob(1.05 + .08 * (i % 2), .85 - i * .15, -.1 + .05 * i, .035, .06, .035, "#8fd8f8")
M["show_can"] = p
p = Pen().cyl(-.3, 0, 0, .4, .3, .5, "#c87a4a", 10).beam(-.3, .45, 0, -.3, 1.3, 0, .07, "#4f9a45").blob(-.1, .85, 0, .24, .07, .14, "#5fae52")
for i in range(7): p.blob(-.3 + math.cos(i * .9) * .3, 1.45 + math.sin(i * .9) * .3, 0, .19, .19, .07, "#ff8fb8")
p.blob(-.3, 1.45, .05, .19, .19, .1, "#ffd23c").blob(.65, 1.7, .1, .24, .17, .17, "#ffc23c").box(.6, 1.56, .1, .08, .3, .32, INK).box(.76, 1.58, .1, .06, .26, .28, INK).blob(.6, 1.95, -.05, .13, .18, .05, "#e8f4fa").blob(.6, 1.95, .25, .13, .18, .05, "#e8f4fa").blob(.42, 1.74, .22, .04, .05, .03, INK); M["show_bee"] = p
p = Pen().box(0, 0, 0, 1.8, .4, .8, "#8a5a36").box(0, .38, 0, 1.7, .05, .7, "#4a3222")
for x in (-.55, 0, .55):
    p.beam(x, .4, 0, x, 1.7, 0, .05, WOOD).blob(x, 1.0, 0, .26, .3, .2, "#4f9a45", .2, 3).blob(x, 1.5, 0, .22, .26, .18, "#5fae52", .2, 4)
    for a, b in ((-.16, .85), (.17, 1.1), (-.1, 1.4)): p.blob(x + a, b, .2, .1, .1, .1, "#e0402f")
M["show_tomatoes"] = p
p = Pen().cyl(0, 0, 0, .5, .6, .4, "#d8a768", 12).cyl(0, .36, 0, .54, .54, .05, "#e8d49a", 12).cyl(0, .4, 0, .24, .24, 1.1, "#4f8f5a", 10).blob(0, 1.5, 0, .24, .2, .24, "#4f8f5a").beam(.2, .8, 0, .55, .85, 0, .2, "#4f8f5a").beam(.55, .8, 0, .55, 1.25, 0, .2, "#4f8f5a").beam(-.2, 1.0, 0, -.5, 1.05, 0, .18, "#4f8f5a").beam(-.5, 1.0, 0, -.5, 1.35, 0, .18, "#4f8f5a").blob(0, 1.72, 0, .13, .08, .13, "#ff8fb8")
for i in range(9): p.box(-.1 + .1 * (i % 3), .6 + .1 * i, .25, .03, .03, .06, WHITE)
M["show_cactus"] = p
p = Pen().box(0, 0, 0, 1.7, .12, 1.0, DARK).box(0, .12, -.45, 1.7, .8, .1, WOOD).box(-.8, .12, 0, .1, .8, 1.0, WOOD).box(.8, .12, 0, .1, .8, 1.0, WOOD).box(0, .12, .45, 1.7, .4, .1, WOOD).blob(0, .5, 0, .72, .36, .42, "#4a3222", .15, 7).blob(-.35, .8, .12, .14, .08, .1, "#7fae4a").blob(.3, .82, .1, .12, .08, .1, "#e8903a").blob(.02, .86, .2, .1, .06, .1, "#ffd23c")
for i in range(5): p.blob(-.3 + i * .13, .66 + .05 * math.sin(i * 1.7), .46, .09, .07, .07, "#e8909a")
M["show_compost"] = p

# --- Laboratory, planetarium, market, and the desk of the Academy
p = table(Pen(), 1.8, .9, .8, "#8fd0ea"); p.box(-.35, .8, -.1, .9, .05, .55, INK).box(-.35, .86, -.32, .95, .66, .06, INK).box(-.35, .91, -.28, .85, .55, .03, "#fff3c0")
for i in range(5): p.beam(-.35, 1.18, -.25, -.35 + math.cos(i * 1.257 + 1.571) * .22, 1.18 + math.sin(i * 1.257 + 1.571) * .22, -.25, .09, "#f39a3e")
p.box(.45, .8, .0, .5, .09, .4, "#e8574a").box(.45, .89, .0, .46, .08, .38, "#6fb84a").box(.45, .97, .0, .5, .08, .4, "#4f9fd0").cyl(.45, 1.05, 0, .2, .2, .07, "#1d1d22", 12).box(.45, 1.12, 0, .5, .04, .5, "#1d1d22").beam(.68, 1.13, .22, .72, .92, .26, .03, "#ffc23c")
M["show_desk"] = p
def d(p):
    frame(p, -3.3, 2.5, 1.7, 1.3, WHITE, "#2f5f7f"); frame(p, 3.3, 2.5, 1.7, 1.3, WHITE, "#fff3c0")
    for x, y in ((-3.7, 3.1), (-3.0, 3.4), (-3.1, 2.8)): p.blob(x, y, -4.3, .13, .13, .04, "#8fd0ea")
    p.beam(-3.7, 3.1, -4.3, -3.0, 3.4, -4.3, .04, WHITE).beam(-3.7, 3.1, -4.3, -3.1, 2.8, -4.3, .04, WHITE)
    for i, c in enumerate(("#e8574a", "#ffc23c", "#6fb84a", "#4f9fd0")): p.box(2.8 + i * .33, 2.75, -4.3, .2, .3 + .18 * i, .04, c)
    pot(p, -6.2, 3.3); pot(p, 6.2, 3.3)
shell("university", "#e4f0f6", "#5f9fb8", "#dfe6ea", "#cfdae0", "#3f6f8a", d)
p = table(Pen(), 1.6, 1.0, .7).fru(0, .7, 0, 1.3, .95, .34, .3, .8, "#9a6a4a").cyl(0, 1.45, 0, .16, .2, .08, "#e8573a", 10)
for x, z in ((-.2, .32), (.16, .36), (.02, .4)): p.beam(x * .5, 1.46, .14, x * 1.6, .85, z + .06, .1, "#f58a1f")
for i in range(5): p.blob(-.12 + .06 * i, 1.6 + .13 * (i % 3), .02 * i, .1, .1, .1, "#fff3e0")
M["show_volcano"] = p
p = table(Pen(), 1.6, .8)
for s in (-1, 1): p.box(s * .3, .95, 0, .2, .55, .2, "#e8574a").box(s * .3, 1.5, 0, .2, .2, .2, "#dfe4e8")
p.box(0, .8, 0, .8, .2, .2, "#e8574a").cyl(-.2, 1.72, 0, .05, .05, .22, STEEL, 6).cyl(.1, 1.78, .02, .05, .05, .2, STEEL, 6).ring(.35, 1.85, 0, .1, .04, STEEL, 8, "z").cyl(-.6, .75, .15, .1, .1, .06, "#d9a441", 10); M["show_magnet"] = p
p = table(Pen(), 1.8, .8)
for x, c, r in ((-.6, "#e8574a", .2), (0, "#ffc23c", .26), (.6, "#4f9fd0", .2)): p.cyl(x, .75, 0, r, r * .35, .42, c, 12).cyl(x, 1.17, 0, r * .35, r * .35, .26, "#dff0f6", 10).ring(x, 1.43, 0, r * .4, .04, WHITE, 10)
for i in range(3): p.blob(.02 * i, 1.6 + i * .16, 0, .06 + .02 * i, .06 + .02 * i, .06, "#ffe79a")
M["show_flasks"] = p
p = Pen().box(0, 0, 0, .9, .14, .7, INK).box(-.22, .14, 0, .2, .3, .26, STEEL).box(.22, .14, 0, .2, .3, .26, STEEL).box(0, .44, 0, .85, .8, .55, "#6fb7e6").box(0, .62, .29, .5, .4, .03, "#fff3c0").beam(-.45, 1.1, 0, -.75, .75, .15, .13, STEEL).beam(.45, 1.1, 0, .8, 1.45, .1, .13, STEEL).box(0, 1.32, 0, .7, .52, .5, "#ffc23c").blob(-.17, 1.6, .26, .1, .12, .05, WHITE).blob(.17, 1.6, .26, .1, .12, .05, WHITE).blob(-.17, 1.6, .31, .045, .05, .02, INK).blob(.17, 1.6, .31, .045, .05, .02, INK).box(0, 1.4, .26, .3, .05, .03, INK).beam(0, 1.84, 0, 0, 2.1, 0, .05, INK).blob(0, 2.15, 0, .1, .1, .1, "#e8574a")
p.box(-.14, .85, .31, .13, .1, .02, "#e8574a").box(.02, .85, .31, .13, .1, .02, "#6fb84a").box(-.06, .7, .31, .13, .1, .02, "#4f9fd0"); M["show_robot"] = p
p = table(Pen(), 1.8, .9); p.box(-.6, .75, .1, .4, .24, .24, "#e8574a").box(-.38, .8, .1, .06, .14, .14, "#d9a441").beam(-.36, .87, .1, .1, .87, .3, .04, "#e8574a").beam(.1, .87, .3, .55, .87, 0, .04, "#e8574a").beam(-.8, .87, .1, -.5, .8, -.3, .04, INK).beam(-.5, .8, -.3, .55, .8, -.2, .04, INK).cyl(.55, .75, -.05, .16, .14, .2, INK, 10).blob(.55, 1.2, -.05, .24, .28, .24, "#ffe04a").box(.1, .75, .3, .24, .08, .16, WHITE); M["show_circuit"] = p
p = table(Pen(), 1.9, .9); p.face([[-.2, .8, .25], [.2, .8, .25], [0, 1.2, .25]], [0, .9, 0], "#cfeef8").face([[-.2, .8, .25], [0, 1.2, .25], [0, 1.2, -.2], [-.2, .8, -.2]], [0, .9, 0], "#b4dcec").face([[.2, .8, .25], [0, 1.2, .25], [0, 1.2, -.2], [.2, .8, -.2]], [0, .9, 0], "#e4f6fc").beam(-.95, 1.25, .1, -.1, 1.0, .1, .05, WHITE)
for i, c in enumerate(("#e8372a", "#f58a1f", "#ffd21f", "#4fae4f", "#2f6fd0", "#8a4fae")): p.beam(.1, 1.0, .1, .95, 1.35 - i * .1, .1, .06, c)
M["show_prism"] = p

def d(p):
    for i in range(34):
        a, b = (i * 2.399) % 13 - 6.5, 1.5 + (i * 1.31) % 3
        p.blob(a, b, -4.33, .05 + .03 * (i % 3), .05 + .03 * (i % 3), .02, "#fff3c0" if i % 4 else "#bfe0ff")
    p.blob(3.3, 3.5, -4.3, .5, .5, .06, "#f2ead0").blob(3.48, 3.6, -4.24, .42, .42, .06, "#27305e").ring(-3.3, 3.4, -4.2, .62, .07, "#e8c06a", 18, "z").blob(-3.3, 3.4, -4.25, .4, .4, .08, "#e8a85a")
shell("observatory", "#27305e", "#3f4a86", "#3a4478", "#333c6c", "#8f9ad8", d)
p = Pen().cyl(0, 0, 0, .5, .4, .12, INK, 12).beam(0, .1, 0, 0, .7, 0, .08, STEEL).blob(0, 1.35, 0, .68, .68, .68, "#ffb82e")
for i in range(10): p.beam(math.cos(i * .628) * .72, 1.35 + math.sin(i * .628) * .72, 0, math.cos(i * .628) * .95, 1.35 + math.sin(i * .628) * .95, 0, .1, "#f58a1f")
M["show_sun"] = p
p = Pen()
for a in (0, 2.09, 4.19): p.beam(0, 1.0, 0, math.cos(a) * .55, 0, math.sin(a) * .55, .08, DARK)
p.beam(-.45, 1.0, .35, .5, 1.75, -.35, .28, "#4f7fd0").beam(.42, 1.69, -.3, .62, 1.84, -.44, .36, "#2f4fa0").beam(-.45, 1.0, .35, -.6, .88, .46, .14, INK); M["show_telescope"] = p
p = Pen().cyl(0, 0, 0, .8, .8, .12, STEEL, 14).cyl(0, .4, 0, .34, .4, .5, WHITE, 14).cyl(0, .9, 0, .4, .34, .7, WHITE, 14).cyl(0, 1.6, 0, .34, .03, .55, "#e8574a", 14).cyl(0, .22, 0, .3, .2, .2, INK, 12).blob(0, 1.25, .36, .15, .15, .06, "#8fd0ea")
for a in (0, 2.09, 4.19): p.beam(math.sin(a) * .36, .75, math.cos(a) * .36, math.sin(a) * .72, .15, math.cos(a) * .72, .13, "#e8574a")
M["show_rocket"] = p
p = table(Pen(), 2.1, .7)
for i in range(5):
    x = -.8 + i * .4; p.blob(x, 1.0, 0, .17, .17, .1, "#f2ead0")
    if i != 2: p.blob(x + (.11 if i < 2 else -.11) * (1 if i in (1, 3) else .4), 1.0, .04, .15, .175, .1, "#2a2f4a")
M["show_moon"] = p
p = Pen().box(0, 0, 0, 1.6, .2, .5, INK).box(0, .2, 0, .12, .7, .12, STEEL).box(0, .8, 0, 2.2, 1.6, .1, "#1c2450"); q = [(-.8, 1.9), (-.35, 1.95), (.0, 1.7), (.3, 1.5), (.35, 1.1), (.85, 1.05), (.85, 1.5)]
for i, (x, y) in enumerate(q):
    p.blob(x, y, .08, .07, .07, .03, "#fff3c0")
    if i: p.beam(q[i - 1][0], q[i - 1][1], .07, x, y, .07, .025, "#8f9ad8")
p.beam(.85, 1.5, .07, .3, 1.5, .07, .025, "#8f9ad8"); M["show_stars"] = p
p = Pen().cyl(0, 0, 0, .95, .95, .08, "#c8653a", 16).box(0, .42, 0, .9, .2, .6, WHITE).box(0, .64, -.05, 1.1, .04, .7, "#2f4fa0").beam(.3, .6, .2, .3, 1.15, .2, .06, STEEL).box(.3, 1.12, .2, .28, .18, .16, STEEL).blob(.24, 1.21, .29, .05, .05, .03, INK).blob(.37, 1.21, .29, .05, .05, .03, INK)
for x in (-.38, 0, .38):
    for z in (-.36, .36): p.blob(x, .25, z, .17, .17, .08, INK)
M["show_rover"] = p

def d(p):
    for i in range(14): p.box(-6.5 + i, 3.9, -4.2, 1.0, .5, .3, "#e8574a" if i % 2 else WHITE)
    for x in (-5.8, 5.8): p.box(x, 0, 3.0, .8, .5, .6, WOOD).blob(x, .6, 3.0, .36, .2, .26, "#f39a3e" if x < 0 else "#6fb84a")
shell("market_hall", "#fbeccb", "#c98a4a", "#d8c4a0", "#cdb78f", "#8a5a36", d)
def stall(c):
    p = Pen().box(0, 0, 0, 2.0, .7, .8, WOOD).box(0, .7, .1, 1.9, .08, .7, DARK)
    for x in (-.95, .95): p.beam(x, 0, -.4, x, 2.1, -.4, .08, DARK).beam(x, .7, .4, x, 1.95, .4, .06, DARK)
    for i in range(6): p.face([[-1.05 + i * .35, 2.2, -.5], [-.7 + i * .35, 2.2, -.5], [-.7 + i * .35, 1.95, .55], [-1.05 + i * .35, 1.95, .55]], [0, 1, 0], c if i % 2 else WHITE)
    return p
p = stall("#e8574a")
for i, c in enumerate(("#e8372a", "#ffd21f", "#f58a1f", "#8f4fae")):
    for k in range(5): p.blob(-.7 + i * .46 + (k % 2) * .16 - .06, .86 + .1 * (k == 4), -.05 + (k // 2) * .17, .1, .1, .1, c)
M["show_fruits"] = p
p = stall("#6fb84a")
for k in range(4): p.beam(-.8 + k * .11, .86, .35, -.8 + k * .11, .86, -.05, .09, "#f58a1f").blob(-.8 + k * .11, .87, -.12, .05, .05, .09, "#4f9a45")
for k in range(3): p.blob(-.1 + k * .24, .94, .1, .14, .14, .16, "#8fc25a", .15, k).blob(.62 + (k % 2) * .18, .88, -.05 + k * .15, .1, .09, .1, "#e8372a")
M["show_greens"] = p
p = stall("#4f9fd0").box(0, .76, .1, 1.7, .06, .6, "#e4f6fc")
for k in range(4): p.blob(-.6 + k * .4, .9, .1, .1, .07, .24, "#8fb0c4" if k % 2 else "#f0a090").box(-.6 + k * .4, .86, -.2, .14, .1, .08, "#6f8fa4" if k % 2 else "#d88070").blob(-.55 + k * .4, .93, .26, .02, .02, .02, INK)
M["show_fishes"] = p
p = table(Pen(), 1.5, .8); p.cyl(0, .75, 0, .3, .2, .14, "#e8574a", 12).cyl(0, .89, 0, .05, .05, .5, STEEL, 8).beam(-.55, 1.45, 0, .55, 1.35, 0, .07, "#d9a441").cyl(-.55, 1.0, 0, .1, .24, .08, "#d9a441", 12).cyl(.55, .9, 0, .1, .24, .08, "#d9a441", 12).beam(-.55, 1.45, 0, -.55, 1.08, 0, .02, INK).beam(.55, 1.35, 0, .55, .98, 0, .02, INK).blob(-.55, 1.16, 0, .13, .12, .13, "#e8372a").blob(.5, 1.06, 0, .12, .12, .12, "#f58a1f").blob(.62, 1.05, .06, .11, .11, .11, "#f58a1f"); M["show_balance"] = p
p = Pen().box(0, 0, 0, 1.6, .85, .8, "#c98a4a").box(-.2, .85, 0, .8, .32, .6, "#e8574a").face([[-.6, 1.17, .3], [.2, 1.17, .3], [.2, 1.6, -.2], [-.6, 1.6, -.2]], [-.2, 1.0, -.2], "#dfe4e8").box(-.2, 1.55, -.22, .7, .3, .1, INK).box(-.2, 1.6, -.16, .6, .2, .03, "#8fd070")
for i in range(6): p.cyl(.6, .85 + i * .05, 0, .13, .13, .045, "#ffc23c", 12)
for i in range(3): p.cyl(.6, .85 + i * .05, .28, .13, .13, .045, "#c0c6ca", 12)
M["show_till"] = p
p = stall("#ffc23c"); p.cyl(-.55, .78, .1, .26, .32, .3, INK, 12).cyl(-.55, 1.06, .1, .28, .28, .03, "#f39a3e", 12).cyl(.15, .78, .15, .12, .24, .1, WHITE, 12).blob(.15, .9, .15, .2, .08, .2, "#fff3d8").cyl(.65, .78, .15, .12, .24, .1, "#4f9fd0", 12).blob(.65, .9, .15, .2, .07, .2, "#e8903a"); M["show_eatery"] = p

B3 = [[-4.9, -3.0], [-1.65, -3.2], [1.65, -3.2], [4.9, -3.0], [-5.7, .3], [5.7, .3]]
# id: name, greeter (name, hat, colour, more), [model, title, words, [English title, words], sound, radius, place?]
ROOMS = {
 "school": ("Sekolah", ["Bu Guru", "Teacher", "graduate", "#1d1d22", ["glasses", "#22242a"]], [
  ["show_planets", "Tata Surya", "Matahari ada di tengah. Bumi dan tujuh planet lain mengelilinginya. Bumi butuh satu tahun untuk satu putaran.", "Solar System", "The Sun is in the middle. Earth and seven other planets travel around it. Earth takes one year to go around once.", "ding", 1.0],
  ["show_board", "Papan Tulis", "Dua apel ditambah tiga apel jadi berapa? Ayo hitung: satu, dua, tiga, empat, lima!", "Blackboard", "Two apples and three more apples: how many is that? Let's count: one, two, three, four, five!", "ding", 1.3],
  ["show_globe", "Globe", "Bumi itu bulat seperti Countryball! Warna biru adalah laut, dan laut lebih luas daripada daratan.", "Globe", "The Earth is round, just like a Countryball! Blue is the sea, and there is more sea than land.", "pop", .8],
  ["show_microscope", "Mikroskop", "Mikroskop membuat benda yang sangat kecil terlihat besar, misalnya bagian-bagian daun.", "Microscope", "A microscope makes very small things look big, such as the tiny parts of a leaf.", "pop", .9],
  ["show_abacus", "Sempoa", "Sempoa adalah alat hitung kuno. Geser maniknya untuk menambah dan mengurangi.", "Abacus", "An abacus is a very old counting tool. Slide the beads to add and take away.", "pop", 1.0],
  ["show_paint", "Mencampur Warna", "Merah dan kuning jadi jingga. Kuning dan biru jadi hijau. Merah dan biru jadi ungu.", "Mixing Colours", "Red and yellow make orange. Yellow and blue make green. Red and blue make purple.", "splash", 1.0]]),
 "hospital": ("Rumah Sakit", ["Dokter", "Doctor", "headband", "#f4f1ea", ["necktie", "#2f8f9a"]], [
  ["show_xray", "Foto Rontgen", "Foto rontgen memperlihatkan tulang di dalam tubuh. Difotonya sebentar dan tidak sakit.", "X-ray", "An X-ray picture shows the bones inside the body. Taking it is quick and does not hurt.", "shutter", .9],
  ["show_stethoscope", "Stetoskop", "Dengan stetoskop, dokter mendengar detak jantung. Dug-dug, dug-dug!", "Stethoscope", "With a stethoscope the doctor hears your heartbeat. Thump-thump, thump-thump!", "drum", .9],
  ["show_scale", "Timbangan dan Pengukur Tinggi", "Alat ini mengukur berat dan tinggi. Anak-anak terus bertumbuh, jadi angkanya berubah.", "Scale and Height Chart", "This measures weight and height. Children keep growing, so the numbers change.", "ding", .8],
  ["show_sink", "Cuci Tangan", "Pakai sabun, gosok sela jari sekitar 20 detik, lalu bilas. Kuman pun pergi!", "Washing Hands", "Use soap, rub between your fingers for about 20 seconds, then rinse. Away go the germs!", "splash", .9],
  ["show_bed", "Tempat Tidur Pasien", "Orang sakit beristirahat di sini. Banyak istirahat dan minum air membantu tubuh pulih.", "Patient's Bed", "People who are ill rest here. Plenty of rest and water helps the body get better.", "pop", 1.2],
  ["show_firstaid", "Kotak P3K", "Isinya perban dan plester untuk luka kecil. Kalau terluka, beri tahu orang dewasa, ya.", "First Aid Kit", "Inside are bandages and plasters for small cuts. If you get hurt, tell a grown-up.", "ding", .9]]),
 "fire_station": ("Kantor Pemadam Kebakaran", ["Petugas Pemadam", "Firefighter", "helmet", "#e0402f", ["vest", "#e4872e"]], [
  ["drive_fire_truck", "Mobil Pemadam", "Mobil ini membawa air, selang, dan tangga. Kalau sirenenya berbunyi, mobil lain memberi jalan.", "Fire Engine", "It carries water, hoses and a ladder. When the siren sounds, other cars make way.", "siren", 1.9, [-4.1, -1.9, 30]],
  ["show_pole", "Tiang Luncur", "Petugas meluncur lewat tiang supaya cepat sampai di mobil. Wuss!", "Fire Pole", "Firefighters slide down the pole to reach the engine quickly. Whoosh!", "pop", .8, [.3, -3.2, 0]],
  ["show_suit", "Baju Tahan Panas", "Baju tebal dan helm melindungi petugas dari panas. Garis terangnya terlihat saat gelap.", "Fireproof Suit", "The thick suit and helmet protect against heat. The bright stripes can be seen in the dark.", "ding", .8, [2.5, -3.2, 0]],
  ["show_hose", "Selang Air", "Air menyembur kuat dari selang untuk memadamkan api dari jauh.", "Fire Hose", "Water shoots out of the hose, so the fire can be put out from far away.", "splash", .9],
  ["show_alarm", "Alarm Kebakaran", "Kalau alarm berbunyi, tetap tenang, keluar lewat pintu, lalu berkumpul di luar.", "Fire Alarm", "If the alarm rings, stay calm, walk out through the door and meet outside.", "bell", .8, [-5.9, 2.0, 60]],
  ["show_extinguisher", "Alat Pemadam Api", "Tabung merah ini dipakai orang dewasa untuk memadamkan api kecil. Jangan bermain api, ya.", "Fire Extinguisher", "Grown-ups use this red bottle to put out small fires. Never play with fire.", "splash", .8]]),
 "police_station": ("Kantor Polisi", ["Pak Polisi", "Police Officer", "cap", "#2f5f9a", ["necktie", "#1d1d22"]], [
  ["drive_police_car", "Mobil Polisi", "Polisi berkeliling supaya semua orang aman. Lampunya menyala saat harus cepat datang menolong.", "Police Car", "The police drive around to keep everyone safe. The lights flash when they must hurry to help.", "siren", 1.5, [-4.5, -2.2, 35]],
  ["show_trafficlight", "Lampu Lalu Lintas", "Merah berhenti, kuning bersiap, hijau boleh jalan. Lihat kiri dan kanan dulu, ya!", "Traffic Light", "Red means stop, yellow means get ready, green means go. Look left and right first!", "ding", .7, [-1.0, -3.4, 0]],
  ["show_crossing", "Zebra Cross", "Menyeberang jalan di garis putih ini. Gandeng tangan orang dewasa dan tunggu mobil berhenti.", "Zebra Crossing", "Cross the road on these white stripes. Hold a grown-up's hand and wait for the cars to stop.", "horn", 1.3, [2.0, -3.1, 0]],
  ["show_radio", "Radio Polisi", "Lewat radio, polisi bicara dengan temannya yang jauh. Kresek... siap, segera ke sana!", "Police Radio", "Over the radio, officers talk to colleagues far away. Crackle... on our way!", "bell", .9],
  ["show_cones", "Kerucut Jalan", "Kerucut oranye memberi tahu: hati-hati, ada pekerjaan di jalan. Lewat sampingnya, ya.", "Traffic Cones", "Orange cones say: be careful, there is work on the road. Go around them.", "pop", 1.0],
  ["show_badge", "Lencana", "Lencana menunjukkan bahwa seseorang adalah polisi. Kalau tersesat, kamu bisa minta tolong polisi.", "Badge", "The badge shows that someone is a police officer. If you are lost, you can ask the police for help.", "ding", .8]]),
 "library": ("Perpustakaan", ["Pustakawan", "Librarian", "beret", "#7a4fa0", ["glasses", "#22242a"]], [
  ["show_tales", "Rak Dongeng", "Di sini ada cerita tentang raja, hewan, dan petualangan dari seluruh dunia.", "Story Shelf", "Here are tales of kings, animals and adventures from all over the world.", "ding", 1.2, [-3.2, -3.9, 0]],
  ["show_popup", "Buku Raksasa", "Dibuka halamannya, muncullah rumah dan pohon! Buku seperti ini disebut buku pop-up.", "Giant Book", "Open the page and up come a house and a tree! This is called a pop-up book.", "pop", 1.2, [0, -3.0, 0]],
  ["show_science", "Rak Sains", "Mengapa langit biru? Bagaimana roket terbang? Buku di rak ini membantu menjawabnya.", "Science Shelf", "Why is the sky blue? How do rockets fly? The books on this shelf help you find out.", "ding", 1.2, [3.2, -3.9, 0]],
  ["show_computer", "Komputer Pencari", "Ketik judul buku, lalu komputer menunjukkan di rak mana buku itu berada.", "Search Computer", "Type the title of a book and the computer shows which shelf it is on.", "pop", .9],
  ["show_stamp", "Meja Pinjam", "Buku boleh dibawa pulang, lalu dikembalikan tepat waktu supaya teman lain bisa membaca.", "Lending Desk", "You may take a book home. Bring it back on time so that others can read it too.", "drum", 1.0],
  ["show_reading", "Sudut Baca", "Duduk yang nyaman, nyalakan lampu, dan baca dengan tenang. Satu buku, satu petualangan!", "Reading Corner", "Sit down comfortably, turn on the lamp and read quietly. One book, one adventure!", "ding", 1.1]]),
 "museum": ("Museum", ["Pemandu Museum", "Museum Guide", "explorer", "#8a6a42", ["bowtie", "#c8402f"]], [
  ["show_flag", "Bendera Negara", "*flag", "National Flag", "", "ding", 1.2, [-5.2, -3.5, 25]],
  ["show_dinosaur", "Kerangka Dinosaurus", "Dinosaurus hidup jutaan tahun lalu. Kita mengenalnya dari tulang yang sudah menjadi batu, namanya fosil.", "Dinosaur Skeleton", "Dinosaurs lived millions of years ago. We know them from bones that turned to stone, called fossils.", "drum", 1.9, [0, -3.1, 0]],
  ["show_picture", "Landmark Negara", "*landmark", "National Landmark", "", "ding", 1.2, [5.2, -3.5, -25]],
  ["show_vase", "Guci Kuno", "Guci tanah liat dipakai orang zaman dulu untuk menyimpan air dan biji-bijian.", "Ancient Vase", "Long ago, people used clay jars to keep water and grain.", "pop", .8, [5.7, 0.3, -60]],
  ["show_coins", "Koin Kuno", "Sebelum ada uang kertas, orang membayar dengan koin dari emas, perak, atau tembaga.", "Ancient Coins", "Before paper money, people paid with coins of gold, silver or copper.", "ding", 1.0],
  ["show_meteorite", "Meteorit", "Batu ini datang dari luar angkasa! Saat jatuh, ia menyala dan terlihat seperti bintang jatuh.", "Meteorite", "This rock came from space! As it fell it glowed and looked like a shooting star.", "firework", .9, [-2.9, 1.0, 0]]]),
 "greenhouse": ("Rumah Kaca", ["Pak Tani", "Farmer", "straw_hat", "#e2c27a", ["overalls", "#2f6fae"]], [
  ["show_seeds", "Dari Biji Jadi Bunga", "Biji tumbuh jadi tunas, lalu berdaun, lalu berbunga. Semuanya butuh tanah, air, dan cahaya.", "From Seed to Flower", "A seed becomes a sprout, then grows leaves, then a flower. It needs soil, water and light.", "pop", 1.2],
  ["show_bee", "Lebah dan Bunga", "Lebah mengambil nektar untuk membuat madu. Lebah juga membawa serbuk sari dari bunga ke bunga.", "Bee and Flower", "Bees collect nectar to make honey. They also carry pollen from flower to flower.", "ding", .9],
  ["show_tomatoes", "Kebun Tomat", "Tomat berwarna hijau dulu, lalu merah saat matang. Dimakan segar enak, dimasak juga enak!", "Tomato Bed", "Tomatoes are green at first and turn red when ripe. Tasty fresh, and tasty cooked!", "munch", 1.1],
  ["show_cactus", "Kaktus", "Kaktus hidup di gurun. Batangnya menyimpan air, dan durinya melindungi dari hewan.", "Cactus", "Cactuses live in the desert. The stem stores water, and the spines keep animals away.", "pop", .8],
  ["show_can", "Penyiram Tanaman", "Siram tanaman pada pagi atau sore hari, saat tidak terlalu panas. Secukupnya saja.", "Watering Can", "Water plants in the morning or late afternoon, when it is not too hot. Not too much!", "splash", .9],
  ["show_compost", "Kompos dan Cacing", "Kulit buah dan daun kering berubah jadi pupuk. Cacing membantu menggemburkan tanah.", "Compost and Worms", "Fruit peel and dry leaves turn into plant food. Worms help to loosen the soil.", "munch", 1.0]]),
}
ROOMS.update({
 "university": ("Laboratorium", ["Ilmuwan", "Scientist", "headband", "#f4f1ea", ["glasses", "#22242a"]], [
  ["show_volcano", "Gunung Berapi Mini", "Soda kue dan cuka bertemu, lalu berbuih seperti lava! Buih itu berisi gas. Coba bersama orang dewasa, ya.", "Mini Volcano", "Baking soda and vinegar meet and foam like lava! The foam is full of gas. Try it together with a grown-up.", "firework", 1.0],
  ["show_magnet", "Magnet", "Magnet menarik besi, seperti paku dan klip kertas. Kayu dan plastik tidak tertarik.", "Magnet", "A magnet pulls iron, such as nails and paper clips. It does not pull wood or plastic.", "ding", .9],
  ["show_flasks", "Labu Percobaan", "Ilmuwan menebak, mencoba, lalu mencatat hasilnya. Tebakan yang salah juga membuat kita belajar!", "Lab Flasks", "Scientists make a guess, try it out and write down what happens. A wrong guess teaches us something too!", "splash", 1.0],
  ["show_robot", "Robot", "Robot mengikuti perintah satu per satu. Daftar perintahnya disebut program, dan kamu bisa membuatnya di Meja Belajar.", "Robot", "A robot follows commands one by one. The list of commands is called a program, and you can make one at the Learning Desk.", "pop", .9],
  ["show_circuit", "Rangkaian Listrik", "Listrik mengalir dari baterai lewat kabel ke lampu, lalu kembali lagi. Kalau kabelnya putus, lampunya mati.", "Electric Circuit", "Electricity flows from the battery through the wire to the lamp and back again. If the wire is cut, the lamp goes out.", "ding", 1.0],
  ["show_prism", "Prisma", "Cahaya putih ternyata berisi banyak warna. Prisma memisahkannya, seperti tetes hujan membuat pelangi.", "Prism", "White light is really made of many colours. A prism splits them, just as raindrops make a rainbow.", "ding", 1.0]]),
 "observatory": ("Planetarium", ["Astronom", "Astronomer", "explorer", "#4a5a9a", ["glasses", "#22242a"]], [
  ["show_sun", "Matahari", "Matahari adalah bintang yang paling dekat dengan kita. Jangan pernah melihat Matahari langsung, ya, nanti matamu sakit.", "The Sun", "The Sun is the star closest to us. Never look straight at it, because that hurts your eyes.", "ding", 1.0],
  ["show_telescope", "Teleskop", "Teleskop membuat benda yang jauh terlihat dekat, seperti kawah di Bulan dan cincin Saturnus.", "Telescope", "A telescope makes faraway things look near, such as the craters of the Moon and the rings of Saturn.", "pop", .8],
  ["show_rocket", "Roket", "Roket mendorong gas ke bawah dengan sangat kuat, maka ia melesat ke atas. Tiga, dua, satu, meluncur!", "Rocket", "A rocket pushes gas down very hard, and so it shoots up. Three, two, one, lift-off!", "firework", .9],
  ["show_planets", "Tata Surya", "Matahari ada di tengah. Bumi dan tujuh planet lain mengelilinginya. Bumi butuh satu tahun untuk satu putaran.", "Solar System", "", "ding", 1.0],
  ["show_moon", "Wajah Bulan", "Bulan tidak berubah bentuk. Yang berubah adalah bagian terang yang terlihat dari Bumi: sabit, separuh, lalu purnama.", "Faces of the Moon", "The Moon does not change its shape. What changes is the bright part we see from Earth: crescent, half, then full.", "ding", 1.1],
  ["show_rover", "Penjelajah Mars", "Robot beroda ini menjelajahi Mars, planet merah. Ia memotret batu dan mencari tanda-tanda air.", "Mars Rover", "This robot on wheels explores Mars, the red planet. It takes pictures of rocks and looks for signs of water.", "pop", 1.0]]),
 "market_hall": ("Pasar", ["Pedagang", "Trader", "straw_hat", "#e2c27a", ["overalls", "#c8402f"]], [
  ["show_fruits", "Kios Buah", "Buah warna-warni penuh vitamin. Apel, pisang, jeruk, anggur: hari ini kamu mau yang mana?", "Fruit Stall", "Colourful fruit is full of vitamins. Apples, bananas, oranges, grapes: which one would you like today?", "munch", 1.15],
  ["show_greens", "Kios Sayur", "Wortel tumbuh di dalam tanah, selada di atas tanah, dan tomat di batangnya. Semuanya bikin badan kuat!", "Vegetable Stall", "Carrots grow in the ground, lettuce on top of it, and tomatoes on a stem. They all make you strong!", "munch", 1.15],
  ["show_fishes", "Kios Ikan", "Ikan disimpan di atas es supaya tetap segar. Nelayan berangkat sangat pagi untuk menangkapnya.", "Fish Stall", "Fish is kept on ice so that it stays fresh. Fishers set out very early to catch it.", "splash", 1.15],
  ["show_eatery", "Kios Makanan", "Harum sekali! Tekan sekali lagi untuk memilih makanan negara ini.", "Food Stall", "That smells great! Press once more to choose food of this country.", "sizzle", 1.15],
  ["show_balance", "Timbangan Pasar", "Sisi yang turun lebih berat. Kalau kedua sisi sama tinggi, beratnya sama.", "Market Scales", "The side that goes down is heavier. When both sides are level, they weigh the same.", "ding", .9],
  ["show_till", "Kasir", "Hitung harganya, bayar dengan koin, lalu periksa kembaliannya. Jangan lupa bilang terima kasih!", "Till", "Add up the prices, pay with coins and check your change. And remember to say thank you!", "ding", 1.0]]),
})
# Where the desk of the Academy stands.
DESKS = {"school": [0, -.3, 0], "hospital": [0, .2, 0], "fire_station": [.6, .3, 0], "police_station": [0, .4, 0], "library": [0, .2, 0], "museum": [.2, .5, 0], "greenhouse": [0, .2, 0], "university": [0, .2, 0], "observatory": [0, .2, 0], "market_hall": [0, .3, 0]}
# What stands in the way besides: x, z, how wide.
PROPS = {"university": [[-6.2, 3.3, .3], [6.2, 3.3, .3]], "market_hall": [[-5.8, 3.0, .45], [5.8, 3.0, .45]], "school": [[-3.3, -.3, .75]], "hospital": [[-5.6, 2.7, .95], [5.6, 2.7, .95]], "library": [[-2.6, 2.6, .55], [-4.5, 2.6, .55]],
    "greenhouse": [[-6, 2.9, .85], [-3.6, 2.9, .85], [6, 2.9, .85]]}
data, words = {}, [("Lihat ke dalam", "Go inside"), ("Selamat datang di %s!", "Welcome to the %s!"), ("%s: dekati benda yang berkilau, lalu tekan %s.", "%s: go to something that sparkles, then press %s."),
    ("Hebat! Kamu sudah mengenal semua yang ada di sini.", "Great! You have got to know everything in here."), ("Ruangan yang sudah kamu kenal: %d dari %d", "Rooms you have got to know: %d of %d"),
    ("%s lihat   %s keluar", "%s look   %s leave"), ("%s lagi   %s tutup", "%s again   %s close"), ("Jalan ke benda yang berkilau   %s keluar", "Walk to something that sparkles   %s leave"), ("Sudah dilihat: %d dari %d", "Seen: %d of %d"),
    ("Tunggu temanmu selesai dulu, lalu masuk bersama.", "Wait until your friend is done, then go in together."), ("Ini bendera %s.", "This is the flag of %s."), ("Ini %s, %s.", "This is %s, %s.")]
for k, (name, who, shows) in ROOMS.items():
    out = []
    for i, s in enumerate(shows):
        model, title, text, en, ten, sound, r = s[:7]
        at = s[7] if len(s) > 7 else B3[i] + [{4: 60, 5: -60}.get(i, 0)]
        out.append(dict({"model": model, "name": title, "text": text, "sound": sound, "radius": r, "at": at}, **({"food": True} if model == "show_eatery" else {})))
        words.append((title, en))
        if ten: words.append((text, ten))
    data[k] = {"name": name, "host": who[0], "hat": who[2:4], "more": who[4], "shows": out, "props": PROPS.get(k, []), "desk": DESKS[k]}
    words.append((who[0], who[1]))
json.dump(data, open("data/living/rooms.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
save("data/models/rooms.json", M)
have = open("tools/lang_en.txt", encoding="utf-8").read(); keys = {l.split("=", 1)[0] for l in have.split("\n")}
known = json.load(open("data/lang/en.json", encoding="utf-8")); known = known.get("words", known)
new = []
for a, b in words:
    assert "=" not in a, a
    if a not in keys and a not in known: new.append(a + "=" + b); keys.add(a)
if new: open("tools/lang_en.txt", "a", encoding="utf-8", newline="\n").write("\n".join(new) + "\n")
print(len(M), "models,", len(data), "rooms,", len(new), "new words")
