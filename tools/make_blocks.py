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
        for q in (1, -1): p.box(x * q, .03 + r * .25, .5 * q, w, .2, .03, "t" if (r + i) % 2 else "t-0.08"); p.box(.5 * q, .03 + r * .25, x * q, .03, .2, w, "t+0.05" if (r + i) % 2 else "t-0.05")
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
    ("menu_board", "Papan Menu", "decor", [1, 1], ["#b9804f", "#c8402f", "#3f8f5b"], "kecil")]
PLACES = []
for i, n, k, f, c, size in FOOD:
    e = {"id": i, "name": n, "category": k, "placement": "free", "layer": "structure" if f[0] > 4 else "prop", "model": i, "footprint": f, "colors": c, "style": "modern", "size": size}
    if i == "dining_set": e.update(activity="rest", fun="picnic")
    elif i != "menu_board": e.update(activity="market" if i == "food_court" else "shop", fun="eat")
    if i == "food_court": e.update(shelter=True)
    PLACES.append(e)
json.dump({"categories": [{"id": "blocks", "name": "Balok Bangunan"}],
    "items": [{"id": i, "name": n, "category": "blocks", "placement": "grid", "grid": 1, "grid_offset": [.5, .5], "layer": "prop", "stack": True, "paint": True,
        "model": i, "footprint": [1, 1], "colors": c, "style": "modern", "size": "kecil"} for i, n, c in ITEMS] + PLACES},
    open("data/architecture/blocks.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
print(len(ITEMS), "blocks,", len(PLACES), "places")
