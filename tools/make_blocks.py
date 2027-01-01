"""Writes the building blocks that every country has: data/architecture/blocks.json
and data/models/blocks.json. Run in the project folder: python tools/make_blocks.py"""
import json, math, sys
sys.path.insert(0, "tools/world")
from draw import Pen, save


def cube(c="t"): return Pen().box(0, 0, 0, 1, 1, 1, c, True)


def rim(p, c, t=.012):
    """Thin edges, so that every block can be told from its neighbour."""
    for y in (0, 1 - .05):
        p.box(0, y, 0, 1 + t, .05, 1 + t, c)
    return p


M = {}
p = cube("#8a6240")
p.box(0, .8, 0, 1.012, .205, 1.012, "t")
for i, (x, w) in enumerate([(-.36, .2), (-.08, .16), (.2, .24), (.42, .12)]):
    for a, b in ((x, .507), (-x, -.507)): p.box(a, .66 - .05 * (i % 2), b, w, .16, .012, "t-0.06"); p.box(b, .66 - .05 * (i % 2), a, .012, .16, w, "t-0.06")
M["block_grass"] = p
p = cube()
for x, y, s in [(-.3, .2, .12), (.22, .35, .1), (-.05, .62, .14), (.34, .74, .09), (-.36, .78, .08)]:
    for q in (1, -1): p.box(x * q, y, .5 * q, s * 1.4, s, .02, "t-0.14"); p.box(.5 * q, y, -x * q, .02, s, s * 1.4, "t+0.12")
M["block_dirt"] = p
p = cube()
for i, (x, y, w, h) in enumerate([(-.25, .06, .42, .4), (.26, .06, .4, .28), (.26, .4, .4, .52), (-.25, .52, .42, .4)]):
    for q in (1, -1): p.box(x * q, y, .5 * q, w, h, .03, "t+0.%d" % (8 + i * 4) if i else "t+0.05"); p.box(.5 * q, y, x * q, .03, h, w, "t+0.%d" % (8 + i * 3) if i else "t+0.05")
M["block_stone"] = p
p = cube()
for y in (.16, .4, .64, .88):
    p.box(0, y, 0, 1.01, .035, 1.01, "t-0.08")
M["block_sand"] = p
p = cube("t-0.22")
for i in range(4):
    for q in (1, -1): p.box(0, .02 + i * .25, .5 * q, .98, .21, .03, "t" if i % 2 else "t+0.08"); p.box(.5 * q, .02 + i * .25, 0, .03, .21, .98, "t+0.06" if i % 2 else "t")
for i in range(4): p.box(-.375 + i * .25, .99, 0, .22, .02, .98, "t+0.05" if i % 2 else "t")
M["block_wood"] = p
p = rim(cube(), "t-0.07")
for x in (-.32, .32):
    for y in (.22, .74):
        for q in (1, -1): p.box(x, y, .5 * q, .05, .05, .02, "t-0.25"); p.box(.5 * q, y, x, .02, .05, .05, "t-0.25")
M["block_concrete"] = p
p = cube("#e4d9c8")
for r in range(4):
    for i in range(3):
        x = -.33 + i * .34 + (.17 if r % 2 else 0)
        w = .3
        if x > .4: x, w = .43, .13
        # Only the fronts: a wall has many of these, and nobody sees the rest.
        a, b, h = x - w / 2, x + w / 2, .03 + r * .25
        for q in (1, -1):
            p.face([[a * q, h, .505 * q], [b * q, h, .505 * q], [b * q, h + .2, .505 * q], [a * q, h + .2, .505 * q]], [0, .5, 0], "t" if (r + i) % 2 else "t-0.08")
            p.face([[.505 * q, h, a * q], [.505 * q, h, b * q], [.505 * q, h + .2, b * q], [.505 * q, h + .2, a * q]], [0, .5, 0], "t+0.05" if (r + i) % 2 else "t-0.05")
M["block_brick"] = p
p = Pen().box(0, .04, 0, .94, .92, .94, "Wt", True)
for x in (-.46, .46):
    for z in (-.46, .46): p.box(x, 0, z, .08, 1, .08, "#f6f2e8")
for y in (0, .92):
    for q in (-.46, .46): p.box(0, y, q, 1, .08, .08, "#f6f2e8"); p.box(q, y, 0, .08, .08, 1, "#f6f2e8")
for q in (1, -1): p.beam(-.25, .3, .475 * q, .1, .7, .475 * q, .03, "#ffffff"); p.beam(.475 * q, .3, .1, .475 * q, .7, -.25, .03, "#ffffff")
M["block_glass"] = p
p = cube("#ded7ca")
for i in range(2):
    for j in range(2):
        c = "t" if (i + j) % 2 else "t+0.35"
        x, z = -.25 + i * .5, -.25 + j * .5
        p.box(x, .99, z, .46, .025, .46, c)
        for q in (1, -1): p.box(x, .02 + j * .5, .5 * q, .46, .46, .02, c); p.box(.5 * q, .02 + j * .5, x, .02, .46, .46, c)
M["block_tile"] = p
# A roof that climbs from the front to the back.
p = Pen().solid(0, 0, -.25, 1, .7, .5)
s = [[-.5, 0, .5], [.5, 0, .5], [.5, 1, -.5], [-.5, 1, -.5]]
p.face(s, [0, 0, -.4], "t").face([[-.5, 0, .5], [-.5, 1, -.5], [-.5, 0, -.5]], [0, .3, 0], "#efe4cf").face([[.5, 0, .5], [.5, 1, -.5], [.5, 0, -.5]], [0, .3, 0], "#efe4cf")
p.face([[-.5, 0, -.5], [.5, 0, -.5], [.5, 1, -.5], [-.5, 1, -.5]], [0, .5, 0], "#efe4cf")
for i in range(4): p.push(0, .125 + i * .25, .375 - i * .25, pitch=45); p.box(0, -.01, .1, 1.03, .06, .22, "t-0.1" if i % 2 else "t+0.06"); p.pop()
M["block_roof"] = p
p = Pen().box(0, 0, 0, 1, .5, 1, "t", True).box(0, .46, 0, 1.012, .05, 1.012, "t+0.1")
M["block_slab"] = p
p = Pen()
for i in range(4): p.box(0, 0, .375 - i * .25, 1, .25 * (i + 1), .25, "t" if i % 2 else "t+0.07", True)
M["block_stairs"] = p
p = Pen().box(0, 0, 0, .7, .14, .7, "t-0.08").cyl(0, .14, 0, .25, .22, .72, "t", 8).box(0, .86, 0, .7, .14, .7, "t-0.08").solid(0, 0, 0, .6, 1, .6)
M["block_pillar"] = p
p = Pen().box(0, 0, 0, 1, .12, .24, "t-0.1").box(0, .86, 0, 1, .14, .24, "t-0.1").solid(0, 0, 0, 1, 1, .24)
for x in (-.38, -.13, .13, .38): p.cyl(x, .12, 0, .07, .05, .74, "t", 6)
M["block_rail"] = p
# --- Places to eat that every country has -------------------------------------
sys.path.insert(0, "tools/world")
WHITE, STEEL, WOOD = "#f6f2e8", "#aeb4b8", "#b9804f"


def stripes(p, y, z, w, deep, a, b="#ffffff", drop=.35, k=8):
    for i in range(k):
        x = -w / 2 + (i + .5) * w / k
        p.sheet([[x - w / k / 2, y, z], [x + w / k / 2, y, z], [x + w / k / 2, y - drop, z + deep], [x - w / k / 2, y - drop, z + deep]], a if i % 2 == 0 else b)
        p.box(x, y - drop - .14, z + deep, w / k, .15, .03, a if i % 2 == 0 else b)


def chair(p, x, z, yaw, c):
    p.push(x, 0, z, yaw=yaw).box(0, .42, 0, .46, .06, .46, c).box(0, .48, -.2, .46, .46, .06, c)
    for a in (-.19, .19):
        for b in (-.19, .19): p.box(a, 0, b, .05, .42, .05, "#5b4636")
    p.pop()


def dishes(p, x, y, z, k=0):
    p.cyl(x, y, z, .13, .16, .025, WHITE, 9).blob(x, y + .05, z, .1, .05, .1, ["#d89a3a", "#c8502a", "#6fb04c", "#a8602c"][k % 4]).cyl(x + .24, y, z - .05, .05, .06, .15, ["#ffb03a", "#a8d4e8", "#ff9ab4", "#8c5a34"][k % 4], 7)


p = Pen()  # food truck, 5 x 3
p.box(0, .45, -.2, 4.4, 1.95, 1.9, "t", True).box(0, 2.4, -.2, 4.5, .1, 2., "t+0.25").box(0, .45, -.2, 4.42, .35, 1.92, WHITE)
p.box(-2.35, .45, -.2, .5, 1.1, 1.8, "t").box(-2.3, 1.45, -.2, .36, .7, 1.6, "W#8fc6dc")
for x in (-1.5, 1.5):
    for z in (.7, -1.1): p.push(x, .38, z, pitch=90).cyl(0, -.1, 0, .38, .38, .2, "#2b2d31", 12).cyl(0, -.12, 0, .2, .2, .24, STEEL, 8).pop()
p.box(.3, 1.15, .76, 2.6, .95, .04, "L#ffe9b0").box(.3, 1.05, .95, 2.8, .07, .45, STEEL)
stripes(p, 2.35, .76, 2.9, .9, "t")
for i, x in enumerate((-.6, .1, .8)): dishes(p, x, 1.12, .98, i)
p.box(-.6, 1.3, .7, .3, .5, .1, "#c8502a").box(.9, 1.3, .7, .5, .35, .1, STEEL)
p.box(-1.55, 1.4, .77, .8, .7, .05, "#ffffff").cyl(-1.55, 1.62, .8, .1, .24, .2, "#c8502a", 9)
p.cyl(1.2, 2.5, -.5, .2, .2, .3, STEEL, 8).box(2.0, 0, 1.25, .5, .9, .06, "#33363b").box(2.0, .12, 1.29, .4, .68, .02, "#4a6a5a")
M["food_truck"] = p
p = Pen()  # coffee stand, 3 x 3
p.box(0, 0, .2, 2.4, 1.02, .8, "t", True).box(0, 1.02, .2, 2.6, .08, .95, WOOD)
for x in (-1.15, 1.15):
    for z in (.55, -.85): p.box(x, 0, z, .09, 2.45, .09, WOOD)
stripes(p, 2.75, -.95, 2.7, 1.8, "t", "#fff6e0", .3)
p.box(-.6, 1.1, .1, .62, .42, .42, STEEL).box(-.6, 1.5, .1, .66, .07, .46, "#33363b").box(-.6, 1.15, .36, .3, .04, .14, "#33363b")
for i in range(4): p.cyl(.2 + i * .2, 1.1, .3, .05, .07, .13, WHITE, 8).cyl(.2 + i * .2, 1.22, .3, .06, .06, .012, "#6b3a22", 8)
p.box(.55, 1.1, -.05, .9, .5, .06, "#33363b").cyl(0, .35, .62, .17, .28, .3, WHITE, 10).ring(.3, .5, .62, .1, .05, WHITE, 8, "z")
M["coffee_stand"] = p
p = Pen()  # juice bar, 3 x 3
p.cyl(0, 0, 0, 1.15, 1.15, .95, "t", 14, True).cyl(0, .95, 0, 1.28, 1.28, .08, WHITE, 14).cyl(0, 1., 0, .07, .07, 1.7, WOOD, 6)
p.cyl(0, 2.4, 0, 1.55, .1, .6, "t+0.1", 12)
for i in range(6):
    a = i * math.tau / 6; c = ["#ff8a1e", "#e0402c", "#ffd84a", "#6fb04c", "#7a3a8a", "#ffb02e"][i]
    p.blob(math.cos(a) * .75, 1.16, math.sin(a) * .75, .13, .13, .13, c).cyl(math.cos(a + .5) * 1.02, 1.03, math.sin(a + .5) * 1.02, .06, .075, .24, c, 8)
    p.blob(math.cos(a) * 1.16, .5, math.sin(a) * 1.16, .14, .14, .14, c)
M["juice_bar"] = p
p = Pen()  # food court, 12 x 10: four stalls and tables under one airy roof
p.box(0, 0, 0, 11.8, .06, 9.8, "#d8cdb8")
for i, c in enumerate(["#c8402f", "#3f8f5b", "#2f6fae", "#e8a030"]):
    x = -4.2 + i * 2.8
    p.box(x, .06, -3.9, 2.5, 2.7, 1.4, WHITE, True).box(x, .06, -3.05, 2.4, 1., .35, c).box(x, 1.05, -2.95, 2.5, .07, .55, STEEL).box(x, 1.2, -3.19, 2.1, 1., .03, "L#ffe9b0").box(x, 2.35, -3.1, 2.4, .5, .1, c)
    p.cyl(x, 2.5, -3.02, .08, .2, .16, WHITE, 9); dishes(p, x - .5, 1.12, -2.95, i); dishes(p, x + .3, 1.12, -2.95, i + 1)
for x in (-5.6, 0, 5.6):
    for z in (-1.9, 4.5): p.box(x, .06, z, .2, 3.5, .2, WOOD, True)
p.fru(0, 3.55, .2, 12, 9.9, 9, 6.5, .9, "t").box(0, 3.45, .2, 12.1, .12, 10, "#fff6e0")
for x in (-4, 0, 4):
    for z in (.2, 3.1):
        p.cyl(x, .06, z, .3, .06, .7, STEEL, 6).box(x, .76, z, 1.4, .06, 1.1, WOOD, True); dishes(p, x - .3, .82, z, int(x + z))
        for s in (-1, 1): p.box(x + s * 1.05, .4, z, .42, .07, 1., "t").box(x + s * 1.05, .06, z, .08, .36, .5, "#5b4636")
M["food_court"] = p
p = Pen()  # table with four chairs, 3 x 3
p.cyl(0, 0, 0, .3, .07, .7, STEEL, 8).cyl(0, .7, 0, .72, .72, .06, "t", 12).solid(0, 0, 0, 1.2, .76, 1.2)
for i in range(4): a = i * math.pi / 2; chair(p, math.sin(a) * 1.02, math.cos(a) * 1.02, 180 + i * 90, "t+0.15"); dishes(p, math.sin(a) * .42 - .08, .76, math.cos(a) * .42, i)
M["dining_set"] = p
p = Pen()  # long table that waits for dishes, 3 x 1.4
p.box(0, .74, 0, 2.8, .07, 1.2, "#b9804f", True).box(0, .81, 0, 2.86, .015, 1.26, "t")
for s in (-1, 1): p.box(0, .6, .625 * s, 2.86, .215, .015, "t").box(1.425 * s, .6, 0, .015, .215, 1.26, "t").box(0, .6, .634 * s, 2.86, .04, .01, "#fff8ea").box(1.434 * s, .6, 0, .01, .04, 1.26, "#fff8ea")
for x in (-1.25, 1.25):
    for z in (-.48, .48): p.box(x, 0, z, .1, .74, .1, "#8c5a34")
M["food_table"] = p
p = Pen()  # small round table, 1.4 x 1.4
p.cyl(0, 0, 0, .34, .08, .7, "#8c5a34", 10).cyl(0, .7, 0, .64, .64, .06, "#b9804f", 16).cyl(0, .76, 0, .6, .6, .015, "t", 16).solid(0, 0, 0, 1.1, .76, 1.1)
M["round_table"] = p
p = Pen()  # counter with trays, 4 x 1
p.box(0, 0, 0, 3.8, .95, .8, "t", True).box(0, .95, 0, 3.96, .07, .95, WHITE)
for i in range(4): p.box(-1.4 + i * .93, 1.02, .1, .75, .03, .5, ["#c8402f", "#3f8f5b", "#2f6fae", "#e8a030"][i]); dishes(p, -1.5 + i * .93, 1.05, .1, i)
for x in (-1.85, 1.85): p.box(x, 1.02, -.35, .05, .6, .05, STEEL)
p.box(0, 1.6, -.2, 3.8, .04, .45, "W#c8e4f0")
M["serving_counter"] = p
p = Pen()  # menu board, 1 x 1
p.push(0, 0, .16, pitch=12).box(0, .1, 0, .8, 1.15, .05, "t").box(0, .2, .035, .66, .92, .03, "#2f3b36").pop().push(0, 0, -.16, pitch=-12).box(0, .1, 0, .8, 1.15, .05, "t").pop()
for i, c in enumerate(["#ffd84a", "#ff8a6a", "#a8dc70"]): p.push(0, 0, .16, pitch=12).cyl(-.18, .85 - i * .26, .06, .03, .08, .07, c, 8).box(.12, .88 - i * .26, .045, .3, .03, .01, "#f6f2e8").pop()
p.solid(0, 0, 0, .8, 1.2, .5)
M["menu_board"] = p
p = Pen()  # barbecue, 2 x 2
p.cyl(0, .62, 0, .34, .52, .26, "t", 12).cyl(0, .865, 0, .47, .47, .02, "#33231c", 12)
for i in range(9): p.blob(((i * 5) % 9 - 4) * .085, .89, ((i * 7) % 9 - 4) * .08, .06, .035, .055, "#ff7a2e" if i % 3 else "#4a4340")
for i in range(-5, 6): p.box(i * .085, .93, 0, .018, .015, 1.0 * (1 - (i / 6.2) ** 2) ** .5, "#aeb4b8")
for x, z in ((-.3, .22), (.3, .22), (0, -.34)): p.beam(x * .8, .66, z * .8, x * 1.35, 0, z * 1.35, .05, "#33363b")
p.blob(-.16, .97, .08, .13, .045, .07, "#c8783a").beam(-.04, .97, .08, .08, .965, .1, .03, "#f7ecd2").blob(.16, .965, -.14, .15, .04, .065, "#9a5a2e").push(-.24, .975, -.18, yaw=24).box(0, 0, 0, .28, .05, .06, "#f0b83a").pop()
p.box(.74, .8, 0, .42, .04, .6, "#b9804f").beam(.6, .8, .22, .5, .68, .1, .035, "#33363b").beam(.6, .8, -.22, .5, .68, -.1, .035, "#33363b").beam(.9, .8, .24, .9, 0, .24, .045, "#7a4a2a").beam(.9, .8, -.24, .9, 0, -.24, .045, "#7a4a2a")
p.cyl(.72, .84, -.12, .05, .05, .16, "#c8402f", 8).cyl(.86, .84, -.1, .045, .045, .14, "#f6c84a", 8).beam(.66, .85, .16, .94, .86, .1, .02, "#aeb4b8")
p.solid(-.5, 0, -.5, 1.45, .95, 1.0)
M["cook_grill"] = p
p = Pen()  # stove with a big pot and a pan, 2 x 1
p.box(0, 0, 0, 1.8, .82, .8, "t", True).box(0, .82, 0, 1.9, .06, .88, "#c4c6c4").box(-.42, .14, .405, .7, .5, .02, "#33363b").box(-.42, .24, .42, .5, .26, .01, "#f0a04a").box(-.42, .56, .43, .5, .03, .03, "#f6f2e8")
for i in range(4): p.push(.2 + i * .19, .66, .41, pitch=90).cyl(0, 0, 0, .05, .05, .04, "#f6f2e8", 8).pop()
p.box(.48, .14, .405, .72, .4, .02, "#e8e0d0").box(.48, .36, .425, .2, .03, .03, "#33363b")
for x in (-.42, .44): p.cyl(x, .88, 0, .3, .3, .02, "#33363b", 12).ring(x, .905, 0, .2, .03, "#6fb7e6", 10)
p.cyl(-.42, .92, 0, .28, .3, .34, "#e8674f", 14).cyl(-.42, 1.26, 0, .31, .31, .03, "#c9cfd4", 14).cyl(-.42, 1.285, 0, .27, .27, .012, "#f0c860", 14).box(-.76, 1.12, 0, .1, .05, .14, "#33363b").box(-.08, 1.12, 0, .1, .05, .14, "#33363b")
for x, z, c in ((-.5, .06, "#ff8a2e"), (-.34, -.08, "#6fb04c"), (-.4, .12, "#f6e8c8"), (-.54, -.09, "#e0402c")): p.box(x, 1.29, z, .08, .04, .07, c)
p.cyl(.44, .92, 0, .24, .3, .08, "#33363b", 14).cyl(.44, .985, 0, .26, .26, .012, "#e8b050", 14).beam(.72, .97, .1, 1.02, 1.03, .26, .05, "#7a4a2a").blob(.4, 1.01, .04, .1, .03, .09, "#ffffff").blob(.4, 1.03, .04, .045, .03, .045, "#ffb52e")
M["cook_stove"] = p
p = Pen()  # clay oven with a fire inside, 2 x 2
p.box(0, 0, 0, 1.7, .62, 1.6, "#a8644a", True).box(0, .62, 0, 1.8, .07, 1.7, "#d8c8b0")
for y in (.1, .3, .5):
    for s in (1, -1): p.box(0, y, .805 * s, 1.72, .025, .01, "#d8a088").box(.855 * s, y, 0, .01, .025, 1.62, "#d8a088")
p.box(0, .1, .81, .72, .4, .02, "#33231c")
for i in range(4): p.push(-.22 + i * .145, .17 + .09 * (i % 2), .8, pitch=90).cyl(0, 0, 0, .065, .065, .06, "#b9804f", 8).pop()
p.blob(0, .7, -.08, .78, .72, .72, "t").box(0, .69, .5, .86, .62, .3, "t-0.08").box(0, .69, .64, .6, .44, .03, "#33231c").box(0, .69, .655, .5, .16, .02, "L#ff9a3a")
for x, h in ((-.15, .2), (.02, .28), (.16, .17)): p.cyl(x, .72, .66, .05, .01, h, "L#ffc84a", 6)
p.cyl(0, 1.3, -.2, .13, .11, .55, "#8c5a44", 9).cyl(0, 1.83, -.2, .16, .16, .06, "#6b4434", 9)
p.beam(.74, .72, .62, .95, 1.5, .5, .04, "#b9804f").box(.74, .69, .66, .24, .03, .2, "#d8b07a")
p.solid(-.8, .6, -.75, 1.6, 1.1, 1.4)
M["cook_oven"] = p
p = Pen()  # stall with fruit, vegetables and fish on ice, 4 x 2
for x in (-1.75, 1.75):
    for z in (-.75, .75): p.box(x, 0, z, .1, 2.3 if z < 0 else 2.0, .1, "#b9804f")
for i in range(8): p.face([[-2 + i * .5, 2.36, -.95], [-1.5 + i * .5, 2.36, -.95], [-1.5 + i * .5, 1.96, 1.05], [-2 + i * .5, 1.96, 1.05]], [0, 0, 0], "t" if i % 2 else "#f6f2e8")
for i in range(8): p.box(-1.75 + i * .5, 1.8, 1.04, .5, .18, .03, "t" if i % 2 else "#f6f2e8")
p.box(0, 0, .1, 3.6, .62, 1.1, "#d8b07a", True).box(0, .62, -.35, 3.6, .3, .5, "#c89a60")
WARES = [["#d8301e", "#ff8a1e", "#ffd84a", "#6fb04c", "#5b3370"], ["#ff8a2e", "#e0402c", "#a8d070", "#ffc83a", None]]
for row, (y, z) in enumerate(((.66, .33), (.96, -.33))):
    for i, c in enumerate(WARES[row]):
        x = -1.42 + i * .71
        p.box(x, y - .02, z, .64, .12, .5, "#8c5a34" if c else "#dff4fc")
        if c:
            for j in range(9): p.blob(x - .2 + (j % 3) * .2, y + .13 + (.03 if j == 4 else 0), z - .15 + (j // 3) * .15, .095, .085, .08, c)
        else:
            for j in range(3): p.blob(x, y + .13, z - .15 + j * .15, .2, .04, .06, "#6fa8c8").face([[x + .17, y + .13, z - .15 + j * .15], [x + .29, y + .15, z - .21 + j * .15], [x + .29, y + .15, z - .09 + j * .15]], [x, 0, z], "#4f8fb0")
p.solid(-1.9, 0, -.8, 3.8, 1.1, 1.5)
M["produce_stall"] = p
# The tools on the cooking stage (cook_stage.gd): what goes in lies on their top. Radius about 1.
def tool(*rings):
    q = Pen()
    for y, r0, r1, h, c in rings: q.cyl(0, y, 0, r0, r1, h, c, 20)
    return q
rim = lambda q, y, r, c, n=20: [q.beam(math.cos(a) * r, y, math.sin(a) * r, math.cos(a + math.tau / n) * r, y, math.sin(a + math.tau / n) * r, .09, c) for a in (math.tau * i / n for i in range(n))]
p = tool((0, .92, 1.0, .62, "#e8674f"), (.62, .95, .95, .012, "#f0c860")); rim(p, .66, .99, "#c9cfd4")
p.box(-1.18, .42, 0, .34, .1, .42, "#3b3f46").box(1.18, .42, 0, .34, .1, .42, "#3b3f46"); M["tool_pot"] = p
p = tool((.0, .86, 1.06, .34, "#3b3f46"), (.34, 1.0, 1.0, .012, "#5b626b")); rim(p, .38, 1.05, "#2b2e33")
p.beam(.95, .36, .3, 2.1, .52, .75, .2, "#8c5a34"); M["tool_pan"] = p
p = tool((0, .6, 1.08, .5, "#c8402f"), (.5, 1.0, 1.0, .012, "#3a2a24")); rim(p, .54, 1.07, "#33363b")
for i in range(12): p.blob(math.cos(i * 2.4) * .26 * (i ** .5), .52, math.sin(i * 2.4) * .26 * (i ** .5), .13, .05, .12, "#ff7a2e" if i % 3 else "#ffb03a")
for i in range(-5, 6): p.box(i * .18, .58, 0, .035, .03, 2.0 * (1 - (i / 5.9) ** 2) ** .5, "#aeb4b8")
M["tool_grill"] = p
p = Pen()  # oven: a warm front below, the tray with everything on top
p.box(0, 0, 0, 2.16, .5, 1.5, "#e8674f").box(0, .5, 0, 2.2, .05, 1.54, "#c9cfd4").box(0, .09, .755, 1.5, .32, .02, "#33363b").box(0, .13, .77, 1.34, .24, .01, "L#ffae4a")
for x in (-.9, .9): p.push(x, .25, .76, pitch=90).cyl(0, 0, 0, .09, .09, .05, "#fff8ea", 12).pop()
p.box(0, .55, 0, 1.96, .03, 1.34, "#8f979e").box(0, .55, .67, 1.96, .07, .05, "#6b737a").box(0, .55, -.67, 1.96, .07, .05, "#6b737a").box(.98, .55, 0, .05, .07, 1.34, "#6b737a").box(-.98, .55, 0, .05, .07, 1.34, "#6b737a")
M["tool_oven"] = p
p = Pen()  # what closes over the tray: the hood with its window
p.box(0, 0, 0, 2.16, .8, 1.5, "#e8674f").box(0, .8, 0, 2.0, .06, 1.36, "#d8503a").box(0, .14, .755, 1.66, .5, .02, "#33363b").box(0, .18, .77, 1.5, .42, .01, "L#ffb85a").box(0, .68, .81, 1.3, .05, .05, "#eef1f3")
for x in (-.6, .6): p.box(x, .67, .78, .05, .07, .07, "#c9cfd4")
M["tool_hood"] = p
p = tool((0, .5, .55, .08, "#4f93c4"), (.08, .62, 1.06, .5, "#6fb7e6"), (.58, 1.0, 1.0, .012, "#fff8ea")); rim(p, .6, 1.05, "#ffffff"); M["tool_bowl"] = p
q = tool((0, .8, .7, .34, "#e8674f"), (.34, .62, .62, .05, "#3b3f46")); q.blob(0, .17, .76, .14, .12, .08, "#ffd84a"); rim(q, 1.42, .74, "#ffffff"); q.beam(.74, 1.25, 0, 1.05, 1.15, 0, .1, "#3b3f46").beam(1.05, 1.15, 0, 1.0, .6, 0, .1, "#3b3f46").beam(1.0, .6, 0, .66, .5, 0, .1, "#3b3f46"); M["tool_blender"] = q
p = tool((0, 1.04, 1.0, .06, "#c9cfd4"), (.06, 1.0, .6, .16, "#dfe4e8"), (.22, .6, .2, .07, "#eef1f3")); p.cyl(0, .28, 0, .07, .07, .08, "#3b3f46", 10).blob(0, .42, 0, .15, .1, .15, "#e8674f"); M["tool_lid"] = p
save("data/models/blocks.json", M)

ITEMS = [("block_grass", "Balok Rumput", ["#6fb04c", "#8bc34a", "#4f9a45", "#f4f7fa"]), ("block_dirt", "Balok Tanah", ["#8a6240", "#a87850", "#6b4a30"]),
    ("block_stone", "Balok Batu", ["#8f949a", "#b8ad98", "#5f646c", "#c9b08a"]), ("block_sand", "Balok Pasir", ["#e8d49a", "#d8a768", "#c87a4a"]),
    ("block_wood", "Balok Kayu", ["#b9804f", "#7a4a2a", "#e0b880", "#c8402f", "#2f6fae"]), ("block_concrete", "Balok Beton", ["#c4c6c4", "#f4f1ea", "#7c8086", "#f2b8c6", "#a8d4e8", "#f6dc8c"]),
    ("block_brick", "Balok Bata", ["#b5532f", "#8c3f2a", "#d9a06a", "#e8e0d0"]), ("block_glass", "Balok Kaca", ["#9fd6ea", "#a8e0c0", "#f6c8a0", "#d0b8ec"]),
    ("block_tile", "Balok Ubin", ["#2f6fae", "#3f8f5b", "#c8402f", "#33363b"]), ("block_roof", "Balok Atap", ["#b5532f", "#3f6f8c", "#5b4636", "#3f8f5b"]),
    ("block_slab", "Balok Setengah", ["#b9804f", "#c4c6c4", "#b5532f", "#f4f1ea"]), ("block_stairs", "Balok Tangga", ["#b9804f", "#c4c6c4", "#b5532f", "#f4f1ea"]),
    ("block_pillar", "Balok Tiang", ["#f4f1ea", "#b9804f", "#d9a441", "#8f949a"]), ("block_rail", "Balok Pagar", ["#f4f1ea", "#b9804f", "#33363b", "#d9a441"])]
FOOD = [("food_truck", "Truk Makanan", "shops", [5, 3], ["#e0502e", "#2f8f9a", "#ffb02e", "#ff8fae"], "sedang"), ("coffee_stand", "Kedai Kopi", "shops", [3, 3], ["#8c5a34", "#3f8f5b", "#c8402f"], "kecil"),
    ("juice_bar", "Kedai Jus", "shops", [3, 3], ["#ff9a3e", "#6fb04c", "#ff7f9a"], "kecil"), ("food_court", "Pujasera", "shops", [12, 10], ["#b5532f", "#3f6f8c", "#5b8a4a"], "besar"),
    ("serving_counter", "Meja Saji", "shops", [4, 1], ["#b9804f", "#c8402f", "#3f8f5b"], "kecil"), ("dining_set", "Meja Makan", "decor", [3, 3], ["#b9804f", "#f4f1ea", "#c8402f", "#2f8f9a"], "kecil"),
    ("food_table", "Meja Hidangan", "decor", [3, 1.4], ["#c8402f", "#f4f1ea", "#2f6fae", "#3f8f5b", "#f2b8c6"], "kecil"), ("round_table", "Meja Bundar", "decor", [1.4, 1.4], ["#c8402f", "#f4f1ea", "#2f6fae", "#3f8f5b"], "kecil"),
    ("cook_grill", "Alat Bakar", "decor", [2, 2], ["#c8402f", "#33363b", "#2f6fae", "#3f8f5b"], "kecil"), ("cook_stove", "Kompor dan Panci", "decor", [2, 1], ["#f4f1ea", "#6fb7e6", "#f2b8c6", "#a8dc70"], "kecil"),
    ("cook_oven", "Oven Roti", "decor", [2, 2], ["#d89a6a", "#e8674f", "#f4f1ea", "#6fb7e6"], "kecil"),
    ("produce_stall", "Lapak Buah dan Sayur", "shops", [4, 2], ["#4f9a45", "#e0502e", "#ffb02e", "#2f8f9a"], "kecil"),
    ("menu_board", "Papan Menu", "decor", [1, 1], ["#b9804f", "#c8402f", "#3f8f5b"], "kecil")]
PLACES = []
for i, n, k, f, c, size in FOOD:
    e = {"id": i, "name": n, "category": k, "placement": "free", "layer": "structure" if f[0] > 4 else "prop", "model": i, "footprint": f, "colors": c, "style": "modern", "size": size}
    if i == "dining_set": e.update(activity="rest", fun="picnic")
    elif i.startswith("cook_"): e.update(fun="cook")
    elif i == "food_table": e.update(places=[[x, .825, z] for z in (.3, -.3) for x in (-1.05, -.35, .35, 1.05)])
    elif i == "round_table": e.update(places=[[0, .775, .3], [.3, .775, 0], [0, .775, -.3], [-.3, .775, 0]])
    elif i != "menu_board": e.update(activity="market" if i == "food_court" else "shop", fun="eat")
    if i == "food_court": e.update(shelter=True)
    PLACES.append(e)
json.dump({"categories": [{"id": "blocks", "name": "Balok Bangunan"}],
    "items": [{"id": i, "name": n, "category": "blocks", "placement": "grid", "grid": 1, "grid_offset": [.5, .5], "layer": "prop", "stack": True, "paint": True,
        "model": i, "footprint": [1, 1], "colors": c, "style": "modern", "size": "kecil"} for i, n, c in ITEMS] + PLACES},
    open("data/architecture/blocks.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
print(len(ITEMS), "blocks,", len(PLACES), "places")
