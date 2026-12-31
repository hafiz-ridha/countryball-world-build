"""Homes, shops and small things that belong to one country. `LOCAL[code]` is a
list of (id, category, w, d, colours, Indonesian, English, more, drawing)."""
import math, random
from draw import Pen as _Pen


class Pen(_Pen):
    """Its strokes give nothing back, so that "a or b" draws both."""
    def add(self, *a): super().add(*a)
LOCAL = {}
V = {"activity": "visit"}; VS = {"activity": "visit", "shelter": True}; SH = {"activity": "shop", "light": [0, 2.6, 2.6]}
A = {"activity": "admire"}; RS = {"activity": "rest", "shelter": True}; AG = dict(A, layer="structure")
PIC = {"activity": "rest", "fun": "picnic"}; DR = dict(A, fun="drum")
K, WH, GD, WD, ST = "#33363b", "#f6f2e8", "#d9a441", "#8a5a36", "#b8b2a6"
code = None


def item(id, cat, w, d, colors, idn, eng, more):
    def wrap(fn):
        p = Pen(); fn(p)
        LOCAL.setdefault(code, []).append((id, cat, w, d, colors, idn, eng, more, p))
        return fn
    return wrap


def posts(p, pts, y, h, c, r=.12, solid=True):
    for x, z in pts: p.cyl(x, y, z, r, r * .9, h, c, 7, solid)
def corners(x, z): return [(-x, -z), (x, -z), (-x, z), (x, z)]
def lantern(p, x, y, z, c, r=.26): p.cyl(x, y, z, r * .6, r, r * .5, "L" + c, 8); p.cyl(x, y + r * .5, z, r, r, r * .9, "L" + c, 8); p.cyl(x, y + r * 1.4, z, r, r * .6, r * .5, "L" + c, 8); p.cyl(x, y + r * 1.9, z, r * .4, r * .4, r * .2, GD, 6)
def flowers(p, x, y, z, w, cols, n=6, seed=1):
    r = random.Random(seed)
    for i in range(n):
        u = x - w / 2 + w * (i + .5) / n; p.blob(u, y, z + r.uniform(-.12, .12), .16, .15, .16, cols[i % len(cols)], .1, i)
def fence(p, x0, z0, x1, z1, c, h=.9):
    n = max(int(math.hypot(x1 - x0, z1 - z0) / 1.2), 1)
    for i in range(n + 1): p.box(x0 + (x1 - x0) * i / n, 0, z0 + (z1 - z0) * i / n, .1, h, .1, c)
    for y in (.35, h - .15): p.beam(x0, y, z0, x1, y, z1, .08, c)
def sunk(p, w, d, c): p.box(0, 0, 0, w, .12, d, c, True)


# --------------------------------------------------------------- Palestine
code = "ps"
STONE = "#e4d6b6"
@item("rumah_batu_ps", "homes", 8, 8, ["#e4d6b6", "#d8c49a", "#efe4ca"], "Rumah Batu Berkubah", "Domed Stone House", VS)
def _(p):
    p.wing(0, 0, -.6, 7, 3.2, 6, "t", 1, "arch"); p.roof("rim", 0, 3.2, -.6, 7, 6, .5, "t+0.05"); p.dome(-1.6, 3.2, -.8, 1.5, "t+0.1", "t"); p.dome(1.7, 3.2, -.8, 1.3, "t+0.1", "t")
    p.arcade(0, 3.2, 6.6, 3.0, 3, "t+0.05"); p.roof("shed", 0, 3.0, 2.9, 7, 1.6, .3, "t-0.08"); p.door(0, 2.4, "#4f7f5a"); p.pane(0, -2, 0, -.6, 1, 3, 0, 1, .8, 1.2, "W#5f8f8a"); p.pane(0, 2, 0, -.6, 1, 3, 0, 1, .8, 1.2, "W#5f8f8a"); p.tree(-3.2, 3.2, 2.6, "cypress")
@item("rumah_hosh", "homes", 12, 10, ["#e4d6b6", "#d8c49a"], "Rumah Hosh", "Courtyard Hosh", V)
def _(p):
    p.wing(0, 0, -3, 11.4, 5.6, 3.6, "t", 2, "arch"); p.roof("rim", 0, 5.6, -3, 11.4, 3.6, .5, "t+0.06")
    for s in (-1, 1): p.wing(s * 4.4, 0, 1.4, 2.6, 3, 5.2, "t-0.04", 1, "arch"); p.roof("rim", s * 4.4, 3, 1.4, 2.6, 5.2, .5, "t+0.06")
    p.box(0, 0, 3.9, 6.2, 2.2, .3, "t"); p.box(0, 0, 3.9, 1.8, 2.8, .5, "t+0.08"); p.door(0, 4.17, "#6f8a5a", True)
    p.cyl(0, 0, .8, .9, .8, .5, "t+0.1", 10, True); p.cyl(0, .4, .8, .7, .7, .14, "#5fb3c8", 10); p.blob(-2, 1.9, .4, 1, .8, 1, "F#7f9a62", .1, 4); p.cyl(-2, 0, .4, .16, .1, 1.5, WD, 6)
@item("manatir", "homes", 6, 6, ["#d8c49a", "#c9b48a"], "Rumah Ladang Zaitun", "Olive Grove Watch House", V)
def _(p):
    p.cyl(0, 0, 0, 2.8, 2.4, 2.4, "t", 14, True); p.cyl(0, 2.4, 0, 2.5, 2.5, .2, "t+0.08", 14); p.cyl(0, 2.6, 0, 1.9, 1.7, 1.9, "t+0.03", 12); p.cyl(0, 4.5, 0, 1.9, 1.6, .3, "t-0.06", 12)
    p.box(0, 0, 2.5, 1.2, 2.2, .5, "t+0.1"); p.door(0, 2.78, WD); p.blob(-2.2, 1.7, 2.1, .7, .6, .7, "F#7f9a62", .1, 2); p.cyl(-2.2, 0, 2.1, .1, .08, 1.3, WD, 6)
@item("pabrik_sabun", "industry", 10, 8, ["#e4d6b6", "#d8c49a"], "Pabrik Sabun Zaitun", "Olive Soap Works", {})
def _(p):
    p.wing(0, 0, -.8, 9.4, 4, 5.8, "t", 1, "arch"); p.roof("rim", 0, 4, -.8, 9.4, 5.8, .5, "t+0.06"); p.door(0, 2.15, "#6f8a5a", True); p.box(3.4, 4, -2, 1, 2.4, 1, "t-0.12")
    for x in (-3.2, 3.2):
        for i in range(6): p.cyl(x, i * .28, 2.9, .75 - i * .1, .7 - i * .1, .28, "#e9e3c4" if i % 2 else "#d8d3a4", 10)
    p.sign(0, 3.1, 2.2, 3, .7, "#6f8a5a", "leaf")
@item("souq_lengkung", "shops", 14, 8, ["#c8402f", "#3f7f5a", "#2f6fae"], "Souq Kota Tua", "Old City Souq", {"activity": "market", "shelter": True, "light": [0, 3, 2.4]})
def _(p):
    p.box(0, 0, -2.6, 13.4, 3.6, 2.4, STONE, True)
    for i in range(4):
        x = -4.95 + i * 3.3; p.shop(x, -1.4, 2.8, ("t", "#d9a441", "#7a4fa0", "t")[i]); p.dome(x, 3.6, -2.6, 1.15, STONE + "+0.08", STONE)
    p.arcade(0, 3.2, 13.4, 3.4, 4, STONE); p.box(0, 3.4, 1.0, 13.4, .3, 5.2, STONE + "+0.06")
    for i in range(4): p.box(-4.95 + i * 3.3, 0, .4, 1.6, .7, .9, WD, True); flowers(p, -4.95 + i * 3.3, .8, .4, 1.4, ["#d9a441", "#c8402f", "#7f9a52", "#e8d59a"], 5, i)
@item("oven_taboon", "decor", 1.8, 1.8, ["#c98f5a", "#b5794a"], "Oven Taboon", "Taboon Oven", A)
def _(p): p.cyl(0, 0, 0, .85, .8, .4, ST, 10, True); p.blob(0, .75, 0, .7, .6, .7, "t", .03, 3); p.box(0, .55, .62, .5, .4, .2, "L#f28a2f"); p.cyl(0, 1.25, 0, .13, .12, .4, "t-0.1", 7)
@item("tatreez_bingkai", "decor", 2.2, .4, ["#a8232f", "#2f4f7a", "#3f6f4a"], "Sulaman Tatreez", "Tatreez Embroidery", A)
def _(p):
    for x in (-1, 1): p.box(x, 0, 0, .1, 2, .1, WD)
    p.box(0, 1.85, 0, 2.1, .1, .1, WD); p.box(0, .5, 0, 1.8, 1.3, .06, K)
    for i in range(5):
        for j in range(4):
            if (i + j) % 2 == 0: p.push(-.7 + i * .35, .68 + j * .3, .04, 0, 0, 45); p.box(0, -.09, 0, .19, .19, .02, "t"); p.box(0, -.04, .005, .08, .08, .02, "#e9e0c4"); p.pop()
@item("guci_hebron", "decor", 1.6, .9, ["#2f6fae", "#3f8f9a"], "Keramik Hebron", "Hebron Ceramics", A)
def _(p):
    for x, s in ((-.4, 1), (.4, .75)):
        p.cyl(x, 0, 0, .2 * s, .36 * s, .5 * s, WH, 10); p.cyl(x, .5 * s, 0, .36 * s, .16 * s, .4 * s, WH, 10); p.cyl(x, .9 * s, 0, .16 * s, .22 * s, .2 * s, "t", 10); p.cyl(x, .4 * s, 0, .37 * s, .375 * s, .16 * s, "t", 10)
@item("batu_zaitun", "decor", 2, 2, ["#c9b48a", "#b5afa2"], "Penggiling Zaitun", "Olive Press", A)
def _(p): p.cyl(0, 0, 0, .95, .95, .5, "t", 14, True); p.cyl(0, .5, 0, .8, .8, .05, "#6f7a42", 14); p.push(.4, 1.0, 0, 0, 0, 90); p.cyl(0, -.14, 0, .5, .5, .28, "t+0.08", 14); p.pop(); p.cyl(0, .5, 0, .08, .08, .9, WD, 6); p.beam(-.9, 1.05, 0, .9, 1.0, 0, .1, WD)

# --------------------------------------------------------------- Japan
code = "jp"
@item("machiya", "homes", 6, 10, ["#4f5a63", "#5a4a40"], "Machiya", "Machiya Townhouse", VS)
def _(p):
    p.style("jp"); p.wing(0, 0, -.8, 5.4, 5.4, 7.4, "#efe6d2", 2); p.style("")
    p.roof("temple", 0, 5.4, -.8, 6.6, 8.8, 2, "t", "#efe6d2"); p.roof("shed", 0, 2.7, 3.6, 5.9, 1.8, .6, "t")
    for i in range(12): p.box(-2.4 + i * .4, .4, 2.98, .1, 2, .08, "#5a4030")
    p.door(1.5, 3.05, "#7a5a3a"); p.box(1.5, 1.9, 3.3, 1.6, .7, .04, "#2f4f7a"); lantern(p, -1.9, 1.9, 3.5, "#ffd9a0"); posts(p, [(-2.6, 4.2), (2.6, 4.2)], 0, 2.7, "#5a4030", .09)
@item("minka", "homes", 10, 8, ["#a08a5a", "#8f7a50"], "Rumah Gassho", "Gassho Farmhouse", VS)
def _(p):
    p.wing(0, 0, 0, 8, 2.8, 5.8, "#d9c7a0", 1); p.door(0, 2.95, "#5a4030", True)
    p.roof("gable", 0, 2.6, 0, 9.6, 7.8, 5.6, "t", "#e6d8b4")
    for s in (-1, 1): 
        for y in (3.4, 5): p.box(s * 4.46, y, 0, .1, .8, 1.2, "W#7f9a94")
    for i in range(7): p.beam(-4.2 + i * 1.4, 7.9, -.5, -4.2 + i * 1.4, 7.9, .5, .16, "#5a4030")
    posts(p, [(-3.6, 3.4), (3.6, 3.4)], 0, 2.6, "#5a4030")
@item("rumah_dango", "homes", 10, 8, ["#4f5a63", "#3f5f6a", "#6a4a3a"], "Rumah Engawa", "Engawa House", VS)
def _(p):
    p.box(0, 0, 0, 9.4, .4, 7.2, "#9a7a54", True); p.box(0, .4, -.6, 8, 2.6, 5, "#efe6d2", True)
    for i in range(4): p.box(-2.9 + i * 1.95, .5, 1.94, 1.75, 2.2, .06, "L#f7efd8"); p.box(-2.9 + i * 1.95, 1.5, 1.99, 1.75, .07, .04, "#5a4030"); p.box(-2.9 + i * 1.95, .5, 1.99, .07, 2.2, .04, "#5a4030")
    p.roof("temple", 0, 3, -.4, 9.8, 7.4, 2.6, "t", "#efe6d2"); posts(p, [(-4.2, 3), (-1.4, 3), (1.4, 3), (4.2, 3)], .4, 2.7, "#5a4030", .09)
    p.blob(-3.9, .7, 3.7, .5, .4, .3, "F#4f8f4a", .1, 1)
@item("ryokan", "hotels", 14, 10, ["#4f5a63", "#6a4a3a"], "Ryokan Onsen", "Onsen Ryokan", {"activity": "visit", "light": [0, 3, 4.6]})
def _(p):
    p.style("jp"); p.wing(0, 0, -1.6, 13, 5.6, 5.6, "#efe6d2", 2); p.wing(-2, 5.6, -1.6, 7, 2.6, 4.6, "#efe6d2", 1); p.style("")
    p.roof("temple", 0, 5.4, -1.6, 14, 7, 1.2, "t", "#efe6d2"); p.roof("temple", -2, 8.2, -1.6, 8.6, 6.2, 2, "t", "#efe6d2")
    p.roof("temple", 0, 2.9, 2.4, 5, 3, 1.4, "t"); posts(p, [(-1.9, 3.5), (1.9, 3.5)], 0, 2.9, "#5a4030"); p.door(0, 1.25, "#5a4030", True)
    p.box(4.6, 0, 3.2, 4, .5, 2.8, "#8f8a80", True); p.box(4.6, .5, 3.2, 3.3, .04, 2.1, "#8fd0d8")
    for i in range(4): p.blob(3.6 + i * .7, 1.0 + i * .18, 3.1, .3, .2, .3, "#eef6f6")
    lantern(p, -2.7, 2, 3.4, "#ffb090"); lantern(p, 2.7, 2, 3.4, "#ffb090")
@item("kedai_ramen", "shops", 4, 6, ["#c8402f", "#2f4f7a"], "Kedai Ramen", "Ramen Shop", SH)
def _(p):
    p.box(0, 0, -.9, 3.8, 3, 3.8, "#8a5a36", True); p.box(0, 1, 1.04, 3.2, 1.4, .06, "L#ffe6b0"); p.box(0, 0, 1.4, 3.4, .95, .7, "#c98f5a", True); p.roof("shed", 0, 2.9, .5, 4, 4.6, .8, "#4f5a63")
    for i in range(4): p.box(-1.2 + i * .8, 2.0, 1.9, .74, .75, .04, "t")
    for i in (-1.3, 1.3): lantern(p, i, 1.7, 2.3, "#ff6a4a", .3)
    for i in range(3): p.cyl(-1 + i, 0, 2.3, .24, .24, .55, WD, 8)
@item("torii", "decor", 3.4, .8, ["#c8402f", "#8a8f94"], "Gerbang Torii", "Torii Gate", dict(A, layer="overhead"))
def _(p):
    for s in (-1, 1): p.cyl(s * 1.2, 0, 0, .15, .13, 2.9, "t", 9, True); p.cyl(s * 1.2, 0, 0, .22, .22, .25, K, 9)
    p.box(0, 2.4, 0, 2.9, .18, .16, "t"); p.box(0, 2.95, 0, 3.4, .22, .26, "t"); p.box(0, 3.17, 0, 3.6, .1, .34, K); p.box(0, 2.58, 0, .2, .37, .14, "t")
@item("ishidoro", "utility", 1, 1, ["#a9a59b", "#8f9a8a"], "Lentera Batu", "Stone Lantern", dict(A, light=[0, 0, 1.4]))
def _(p): p.cyl(0, 0, 0, .42, .36, .2, "t", 6); p.cyl(0, .2, 0, .14, .13, .8, "t", 8); p.cyl(0, 1.0, 0, .2, .36, .16, "t", 6); p.box(0, 1.16, 0, .4, .36, .4, "L#ffe0a0"); p.cyl(0, 1.52, 0, .55, .1, .3, "t", 6); p.blob(0, 1.9, 0, .1, .13, .1, "t")
@item("koinobori", "decor", 2.4, .6, ["#2f6fae", "#c8402f"], "Koinobori", "Carp Streamers", A)
def _(p):
    p.cyl(-.9, 0, 0, .06, .04, 4.4, WH, 6); p.blob(-.9, 4.5, 0, .13, .13, .13, GD)
    for i, c in enumerate((K, "t", "#e36a8a")):
        y = 3.9 - i * .72; L = 1.7 - i * .25
        p.push(-.85, y, 0, 0, 0, -90 - 6); p.cyl(0, 0, 0, .17, .22, L * .5, c, 8); p.cyl(0, L * .5, 0, .22, .1, L * .4, c + "+0.12", 8); p.pop(); p.sheet([(-.85 + L * .86, y - .12, 0), (-.85 + L * 1.05, y + .16, 0), (-.85 + L * 1.05, y - .4, 0)], c)
        for s in (-1, 1): p.blob(-.68, y + .05, s * .17, .06, .06, .03, WH)
@item("maneki_neko", "decor", 1.2, 1.1, ["#f6f2e8", "#d9a441", "#2b2a2e"], "Kucing Keberuntungan", "Lucky Cat", A)
def _(p):
    p.cyl(0, 0, 0, .52, .48, .16, "#c8402f", 12); p.blob(0, .66, 0, .44, .52, .4, "t"); p.blob(0, 1.32, .04, .4, .36, .36, "t")
    for s in (-1, 1): p.fru(s * .24, 1.55, .02, .2, .12, .03, .03, .22, "t"); p.blob(s * .14, 1.36, .37, .05, .06, .03, K)
    p.blob(0, 1.26, .39, .04, .03, .03, "#e36a8a"); p.beam(.36, .8, .1, .52, 1.55, .16, .17, "t"); p.box(0, .98, .02, .66, .09, .6, "#c8402f"); p.blob(0, .94, .36, .08, .08, .06, GD); p.blob(-.1, .6, .4, .2, .26, .06, GD)

# --------------------------------------------------------------- South Korea
code = "kr"
def hanok(p, x, z, w, d, c, wall="#f3eee2", h=2.7, roof=2.2):
    p.box(x, 0, z, w + .6, .4, d + .6, ST, True); p.box(x, .4, z, w, h - .2, d, wall, True)
    n = int(w / 1.6)
    for i in range(n + 1): p.box(x - w / 2 + w * i / n, .4, z + d / 2 + .03, .18, h, .14, "#6b4a32")
    for i in range(n): p.box(x - w / 2 + w * (i + .5) / n, .7, z + d / 2 + .03, w / n - .4, h - .9, .06, "L#f7efd8"); p.box(x - w / 2 + w * (i + .5) / n, .7, z + d / 2 + .07, .05, h - .9, .03, "#6b4a32"); p.box(x - w / 2 + w * (i + .5) / n, 1.6, z + d / 2 + .07, w / n - .4, .05, .03, "#6b4a32")
    p.roof("temple", x, h + .3, z, w + 1.6, d + 1.6, roof, c, wall)
@item("hanok_giwa", "homes", 12, 10, ["#4a5056", "#3f4f5a"], "Hanok Genting", "Tiled Hanok", VS)
def _(p):
    hanok(p, 0, -2.8, 9.4, 3.2, "t"); hanok(p, -4.2, 1.6, 2.4, 4.4, "t", roof=1.7)
    p.box(1.8, 0, 4.4, 7, 1.4, .3, ST, True); p.box(1.8, 1.4, 4.4, 7.2, .18, .6, "t"); p.box(4.6, 0, 1, .3, 1.4, 6.6, ST, True)
    for i in range(4): p.blob(2.4 + i % 2 * .8, .45, 1 + i // 2 * .8, .34, .42, .34, "#5a3f30"); p.cyl(2.4 + i % 2 * .8, .8, 1 + i // 2 * .8, .24, .16, .12, "#43302a", 8)
@item("hanok_choga", "homes", 8, 8, ["#c9a860", "#b8935a"], "Rumah Choga", "Thatched Choga", VS)
def _(p):
    p.box(0, 0, 0, 7.2, .3, 5, ST, True); p.box(0, .3, 0, 6.4, 2.1, 4, "#e6cf9f", True)
    for x in (-2, 0, 2): p.box(x, .4, 2.03, 1.1, 1.7, .06, "L#f7efd8"); p.box(x, .4, 2.07, .06, 1.7, .04, "#6b4a32")
    p.blob(0, 2.55, 0, 4.1, 1.25, 3.1, "t", .04, 6); p.beam(-3.4, 3.4, 0, 3.4, 3.4, 0, .3, "t-0.12")
    for x in (-2.6, 2.6): p.blob(x, .45, 3.1, .4, .45, .4, "#5a3f30"); p.cyl(x, .85, 3.1, .28, .18, .12, "#43302a", 8)
@item("hanok_kafe", "shops", 8, 8, ["#4a5056", "#3f6f6a"], "Kafe Hanok", "Hanok Café", SH)
def _(p):
    p.wing(0, 0, -.8, 7, 2.9, 5, "#d8c3a0", 1, "grid", (0,)); p.shop(0, 1.72, 6, "#3f7f6b"); hanok_top = 2.9
    p.box(0, 2.9, -.8, 6.2, 2.4, 4.2, "#f3eee2", True)
    for i in range(4): p.box(-2.2 + i * 1.47, 3.3, 1.33, 1.1, 1.5, .06, "L#f7efd8"); p.box(-2.2 + i * 1.47, 3.3, 1.37, .06, 1.5, .03, "#6b4a32")
    p.roof("temple", 0, 5.2, -.8, 7.9, 6, 2.1, "t", "#f3eee2"); p.table(-2.2, 3, WD); p.table(2.2, 3, WD); lantern(p, 3.2, 2, 2.2, "#ff9a7a")
@item("pasar_pocha", "shops", 12, 8, ["#e8742f", "#c8402f", "#2f6fae"], "Pasar Pojangmacha", "Pojangmacha Market", {"activity": "market", "shelter": True, "light": [0, 2.6, 2]})
def _(p):
    for i in range(3):
        x = -4 + i * 4
        posts(p, [(x + a * 1.6, b * 1.6 - .6) for a in (-1, 1) for b in (-1, 1)], 0, 2.3, "#8a8f94", .06); p.roof("gable", x, 2.3, -.6, 3.8, 3.8, .9, ("t", "#f2c230", "t+0.15")[i], "t")
        p.box(x, 0, .4, 3, .9, .8, WD, True); flowers(p, x, 1.05, .4, 2.6, ["#d8402f", "#e8c890", "#f2a33c", "#7fae4a"], 6, i); lantern(p, x, 1.5, 1.3, "#ffd070")
        for u in (-.9, 0, .9): p.cyl(x + u, 0, 1.7, .2, .2, .5, "#c8402f", 8)
    p.table(-2, 3, "#c8402f"); p.table(2, 3, "#c8402f")
@item("jeongja", "tourism", 6, 6, ["#4a5056", "#3f6f6a"], "Paviliun Jeongja", "Jeongja Pavilion", RS)
def _(p):
    p.box(0, 0, 0, 5, .5, 5, ST, True); posts(p, corners(1.9, 1.9) + [(0, -1.9)], .5, 2.6, "#a8402f", .14); p.box(0, 3.0, 0, 4.4, .25, 4.4, "#3f7f6b"); p.roof("temple", 0, 3.2, 0, 5.8, 5.7, 2, "t")
    for s in (-1, 1): p.box(s * 1.9, .9, 0, .12, .5, 3.8, "#3f7f6b")
@item("jangdokdae", "decor", 2.2, 1.6, ["#5a3f30", "#6b4a3a"], "Guci Jangdok", "Jangdok Jars", A)
def _(p):
    p.box(0, 0, 0, 2.1, .18, 1.5, ST)
    for x, z, s in ((-.65, -.3, 1), (.05, -.3, 1.15), (.72, -.3, .9), (-.35, .38, .7), (.35, .38, .75)): p.blob(x, .18 + .42 * s, z, .34 * s, .44 * s, .34 * s, "t"); p.cyl(x, .18 + .8 * s, z, .26 * s, .16 * s, .13 * s, "t-0.2", 9)
@item("cheongsachorong", "utility", .8, .8, ["#c8402f", "#2f6fae"], "Lentera Cheongsa", "Cheongsa Lantern", dict(A, light=[0, .4, 1.6]))
def _(p): p.cyl(-.2, 0, 0, .06, .05, 2.6, "#6b4a32", 6); p.beam(-.2, 2.5, 0, .35, 2.6, 0, .06, "#6b4a32"); p.cyl(.35, 1.5, 0, .2, .22, .42, "L#c8402f", 8); p.cyl(.35, 1.92, 0, .22, .2, .42, "L#3f7fd0", 8); p.cyl(.35, 2.34, 0, .24, .1, .1, GD, 8)
@item("buk", "decor", 1.6, 1.2, ["#c8402f", "#3f7f6b"], "Genderang Buk", "Buk Drum", DR)
def _(p):
    p.box(0, 0, 0, 1.4, .12, .8, WD); 
    for s in (-1, 1): p.beam(s * .6, .1, -.3, s * .5, .8, 0, .1, WD); p.beam(s * .6, .1, .3, s * .5, .8, 0, .1, WD)
    p.push(0, 1.05, -.35, 0, 90); p.cyl(0, 0, 0, .62, .62, .7, "t", 14); p.cyl(0, -.02, 0, .56, .56, .74, "#efe0c0", 14); p.pop()
    for i in range(3): p.push(0, 1.05, .4, 0, 0, i * 120); p.blob(0, .18, 0, .13, .16, .02, ("#c8402f", "#2f6fae", "#f2c230")[i]); p.pop()
@item("layang_bangpae", "decor", 1.6, .4, ["#c8402f", "#2f6fae"], "Layang-layang Bangpae", "Bangpae Kite", A)
def _(p): p.cyl(0, 0, 0, .05, .04, 1.4, WD, 6); p.box(0, 1.0, .05, 1.2, 1.6, .05, WH); p.box(0, 2.1, .08, 1.2, .5, .02, "t"); p.push(0, 1.8, .1, 0, 90); p.cyl(0, 0, 0, .24, .24, .02, "#3f7f6b", 12); p.pop()

# --------------------------------------------------------------- Singapore
code = "sg"
@item("hdb", "homes", 14, 8, ["#e8742f", "#3f8f9a", "#c8402f"], "Rusun HDB", "HDB Flats", V)
def _(p):
    for i in range(6): p.box(-5.6 + i * 2.24, 0, 0, .6, 2.8, 5.6, "#e6e2d8", True)
    p.wing(0, 2.8, 0, 12.6, 15, 6, WH, 5, "band", ()); p.box(-6, 0, 0, 1.6, 19, 6.4, "t", True); p.box(6, 2.8, 0, .9, 15.6, 6.3, "t+0.2")
    for f in range(5): p.box(0, 2.8 + f * 3, 3.2, 11, .9, .3, "t+0.3" if f % 2 else WH)
    p.box(2, 17.8, 0, 3, 1.6, 3, "t+0.15"); p.table(-2, 1.6, GD); p.table(2, 1.6, GD)
@item("rumah_peranakan", "homes", 4, 8, ["#e8a0a8", "#8fc8bc", "#f2d27a", "#a9c1de"], "Rumah Peranakan", "Peranakan House", VS)
def _(p):
    p.style("sg"); p.wing(0, 0, -.6, 3.8, 6, 6.2, "t", 2, "tall"); p.style(""); p.roof("hip", 0, 6, -.6, 4.2, 6.8, 1.3, "#c4633f")
    p.box(0, 2.7, 2.6, 3.9, .35, .5, WH)
    for i in range(6): p.box(-1.5 + i * .6, 2.3, 2.56, .5, .4, .03, ("#3f8f7a", "#e36a8a", "#f2c230")[i % 3])
    p.door(0, 2.55, "#3f7f6a", True); p.arcade(0, 3.5, 3.8, 2.8, 2, WH); p.box(0, 2.7, 3.2, 3.9, .25, 1.2, "t+0.12"); p.box(0, 6, 2.6, 3.9, .5, .25, WH)
@item("bungalo_hitam_putih", "homes", 12, 10, ["#8a4a3a", "#5a5f66"], "Bungalo Hitam Putih", "Black-and-White Bungalow", VS)
def _(p):
    for x, z in [(a, b) for a in (-4.6, -1.5, 1.5, 4.6) for b in (-3, 0, 3)]: p.box(x, 0, z, .5, 1.0, .5, K, True)
    p.box(0, 1.0, 0, 10.6, .25, 7.6, "#8a7a6a", True); p.wing(0, 1.25, -.5, 8.6, 3, 5.4, WH, 1, "tall", ())
    for i in range(6): p.box(-4.9 + i * 1.96, 1.25, 3.6, .16, 2.9, .16, K); p.box(-4.9 + i * 1.96, 1.3, 2.23, .1, 2.9, .05, K)
    for i in range(5): p.box(-3.92 + i * 1.96, 2.9, 3.6, 1.7, 1.0, .06, K if i % 2 else WH)
    p.box(0, 1.6, 3.6, 9.8, .08, .1, K); p.roof("hip", 0, 4.15, 0, 11.8, 9, 2.5, "t"); p.stairs(0, 4.5, 2, 4, "#a9a59b")
@item("hawker_sg", "shops", 14, 10, ["#e8742f", "#3f8f9a", "#c8402f"], "Pusat Jajan", "Hawker Centre", {"activity": "market", "shelter": True, "light": [0, 3.2, 3]})
def _(p):
    p.box(0, 0, -3.6, 13, 3, 2, "#d8d3c6", True)
    for i in range(6): x = -5.4 + i * 2.16; p.box(x, .9, -2.58, 1.8, 1.2, .06, "L#ffe9b8"); p.box(x, 2.2, -2.5, 1.9, .5, .12, ("#c8402f", "#f2c230", "#3f8f5b", "#2f6fae")[i % 4]); p.box(x, 0, -2.4, 1.9, .9, .5, WH)
    posts(p, [(x, z) for x in (-6, 0, 6) for z in (3.8,)], 0, 3.6, "#8a8f94", .14); p.roof("gable", 0, 3.4, 0, 13.6, 9.6, 1.6, "t", WH); p.box(0, 5, 0, 7, .7, 2.2, "t+0.15")
    for i in range(6): p.table(-4.4 + i % 3 * 4.4, .2 + i // 3 * 2.8, ("#f2c230", "#c8402f", "#3f8f5b")[i % 3])
@item("pohon_taman", "tourism", 8, 8, ["#8a4f8f", "#c8508a", "#3f8f9a"], "Pohon Taman Vertikal", "Vertical Garden Tree", dict(A, light=[0, 0, 5]))
def _(p):
    p.cyl(0, 0, 0, 2.4, 2.2, .5, ST, 14, True); p.cyl(0, .5, 0, .95, .6, 8, "F#4f8f4a", 12, True)
    for i in range(14):
        a = math.tau * i / 14; q = [(.75, 5.2), (.95, 7), (2, 8.8), (3.8, 9.8)]
        for (r0, y0), (r1, y1) in zip(q, q[1:]): p.beam(math.cos(a) * r0, y0, math.sin(a) * r0, math.cos(a + .12) * r1, y1, math.sin(a + .12) * r1, .1, "t")
    p.ring(0, 9.75, 0, 3.75, .1, "L#e8a0ff", 14); p.ring(0, 8.75, 0, 1.95, .08, "t+0.1", 12)
    for i in range(22): a = i * 2.4; y = 1 + i * .32; p.blob(math.cos(a) * (.95 - y * .035), y, math.sin(a) * (.95 - y * .035), .26, .24, .26, "F" + ("#e36a8a", "#7fae4a", "#d9a441", "#5f9f5a")[i % 4], .1, i)
@item("naga_mosaik", "sports", 6, 3, ["#c8402f", "#3f8f9a", "#e8742f"], "Naga Taman Main", "Dragon Playground", {"activity": "sport", "fun": "slide", "layer": "structure"})
def _(p):
    p.box(0, 0, 0, 5.8, .12, 2.8, "#e0cc9a")
    pts = [(-2.6, .3), (-1.8, 1.1), (-.9, .7), (0, 1.3), (.9, 1.0), (1.5, 1.9)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])): p.beam(a[0], a[1], 0, b[0], b[1], 0, .55, "t" if i % 2 else "t+0.18")
    p.blob(1.9, 2.3, 0, .62, .5, .5, "t"); p.box(2.45, 1.95, 0, .6, .3, .5, "t+0.15")
    for s in (-1, 1): p.blob(2.1, 2.6, s * .32, .16, .18, .12, WH); p.blob(2.2, 2.62, s * .4, .08, .09, .06, K); p.beam(1.7, 2.7, s * .2, 1.4, 3.1, s * .3, .1, GD)
    for x, y in ((-1.8, 1.4), (-.9, 1.0), (0, 1.6), (.9, 1.3)): p.sheet([(x - .25, y, 0), (x + .25, y, 0), (x, y + .4, 0)], GD)
    p.solid(0, 0, 0, 4.4, 1.6, .7)
@item("petak_anggrek", "nature", 2, .9, ["#c86ad0", "#e36a8a", "#f4f1ea"], "Petak Anggrek", "Orchid Bed", A)
def _(p):
    p.box(0, 0, 0, 1.9, .3, .8, "#8a5a36"); p.box(0, .28, 0, 1.7, .06, .6, "#4a3a2a")
    for i in range(6):
        x = -.75 + i * .3; p.beam(x, .3, 0, x + .08, .95, .05, .035, "#4f8f4a"); p.sheet([(x - .16, .4, .1), (x, .34, .14), (x + .2, .5, .1)], "F#4f8f4a")
        for j in range(3): p.blob(x + .06 + j * .05, .98 - j * .15, .06, .1, .08, .06, "t"); p.blob(x + .06 + j * .05, .98 - j * .15, .12, .03, .03, .02, GD)
@item("tanglung", "decor", 2.2, .5, ["#c8402f", "#e8742f"], "Untai Tanglung", "Lantern String", dict(A, light=[0, 0, 1.8]))
def _(p):
    for x in (-1, 1): p.cyl(x, 0, 0, .05, .05, 2.6, WD, 6)
    p.beam(-1, 2.55, 0, 1, 2.55, 0, .05, WD)
    for i in range(4): lantern(p, -.72 + i * .48, 1.85 - (i % 2) * .12, 0, ("#ff5a3a", "#ffc94f")[i % 2], .2)
@item("gerobak_es_potong", "shops", 2, 1.2, ["#f2c230", "#e36a8a"], "Gerobak Es Potong", "Ice Cream Sandwich Cart", {"activity": "shop", "fun": "treat"})
def _(p): p.box(0, .4, 0, 1.6, .7, .9, "t"); p.box(0, 1.1, 0, 1.4, .1, .8, "#c9ccd0"); p.push(0, 0, 0, 90); p.wheels(.62, .3, (-.4, .4), .08); p.pop(); p.cyl(0, 1.1, 0, .04, .04, 1.2, "#8a8f94", 6); p.cyl(0, 2.2, 0, 1.0, .05, .45, "#c8402f", 10); p.icon("ice", 0, .75, .47, .22)

# --------------------------------------------------------------- Thailand
code = "th"
@item("ruean_thai", "homes", 10, 10, ["#a8522f", "#8a3f2a", "#b5703a"], "Ruean Thai", "Thai Stilt House", VS)
def _(p):
    posts(p, [(x, z) for x in (-3.8, -1.2, 1.2, 3.8) for z in (-3, 0, 3)], 0, 1.8, "#7a4a2a", .16); p.box(0, 1.8, 0, 9, .2, 7.4, "#9a6a3f", True)
    for s in (-1, 1): p.fru(s * 2.3, 2, -1.4, 3.6, 3.9, 3.3, 3.6, 2.6, "#a8683a"); p.solid(s * 2.3, 2, -1.4, 3.4, 2.6, 3.7); p.roof("thai", s * 2.3, 4.5, -1.4, 4.6, 5, 3, "t", "#a8683a"); p.pane(0, s * 2.3, 2, -1.4, 1, 1.85, 0, .8, 1, 1.2, "W#7f9a94", .02)
    fence(p, -4.4, 3.6, -1.2, 3.6, "#7a4a2a"); 
    for s in (-1, 1): p.push(0, 2, 0); fence(p, s * 1.3, 3.6, s * 4.4, 3.6, "#7a4a2a", .8); p.pop()
    for i in range(6): p.box(0, i * .32, 4.85 - i * .24, 1.8, .14, .3, "#9a6a3f", True)
@item("ruean_isan", "homes", 8, 8, ["#8a5a36", "#6d6a66"], "Rumah Isan", "Isan House", VS)
def _(p):
    posts(p, [(x, z) for x in (-3, 0, 3) for z in (-2.6, 2.6)], 0, 1.7, "#7a4a2a", .16); p.box(0, 1.7, 0, 7.2, .2, 6.4, "#9a6a3f", True); p.wing(-.8, 1.9, -.6, 5, 2.5, 4.4, "#b98a55", 1, "sash", ()); p.roof("gable", 0, 4.3, 0, 7.8, 7.2, 2, "t", "#c9a06a")
    for i in range(6): p.box(2.4, i * .3, 3.9 - i * .24, 1.2, .14, .3, "#9a6a3f", True)
    p.box(-1.6, .1, 0, 1.8, .6, 1.4, "#c98f5a"); p.beam(1, 1.3, -1, 1, .9, 1.2, .5, "#c8402f")
@item("ruko_thai", "homes", 4, 8, ["#f2c98a", "#8fc8bc", "#e8a0a8"], "Ruko Bangkok", "Bangkok Shophouse", dict(VS, activity="shop"))
def _(p):
    p.wing(0, 0, -.6, 3.8, 9, 6, "t", 3, "tall"); p.shop(0, 2.42, 3.2, "#3f7f52"); p.awning(0, 2.6, 2.4, 3.6, "#c8402f"); p.roof("rim", 0, 9, -.6, 3.8, 6, .5, "t+0.1"); p.sheet([(-1.2, 9.6, 2.5), (1.2, 9.6, 2.5), (0, 10.7, 2.5)], WH); p.balcony(0, 3.1, 2.4, 3, WH); p.balcony(0, 6.1, 2.4, 3, WH)
@item("pasar_apung", "shops", 12, 8, ["#c8402f", "#2f7f6a", "#e8a03a"], "Pasar Apung", "Floating Market", {"activity": "market", "light": [0, 2.4, 3]})
def _(p):
    p.box(0, 0, .6, 11.6, .3, 6, "#8f8a80", True); p.box(0, .3, .6, 11, .04, 5.4, "#5fb0b8"); p.box(0, 0, -3.1, 11.6, .5, 1.6, "#9a6a3f", True)
    posts(p, [(-5.4, -3.6), (-1.8, -3.6), (1.8, -3.6), (5.4, -3.6)], .5, 2.3, "#7a4a2a"); p.roof("shed", 0, 2.7, -2.9, 11.6, 2.4, .7, "t")
    for i in range(4):
        x, z = -4 + i * 2.7, .1 + (i % 2) * 2
        p.fru(x, .3, z, .7, 2.6, 1.1, 3.2, .4, "#7a4a2a"); p.box(x, .6, z, .8, .08, 2.6, "#c98f5a"); 
        for j in range(5): p.blob(x, .82, z - 1 + j * .45, .28, .18, .2, ("#f2c230", "#c8402f", "#7fae4a", "#e8742f")[(i + j) % 4], .1, j)
        p.cyl(x, .7, z + 1.1, .04, .04, 1.2, WD, 6); p.cyl(x, 1.8, z + 1.1, .8, .05, .35, ("#e8c84a", "t", "#e36a8a", "#3f8f9a")[i], 10)
@item("sala", "tourism", 6, 6, ["#c8642f", "#3f7f52"], "Sala", "Sala Pavilion", RS)
def _(p): p.box(0, 0, 0, 5, .4, 5, "#d8cdb6", True); posts(p, corners(1.9, 1.9), .4, 2.5, WH, .15); p.box(0, 2.8, 0, 4.4, .25, 4.4, "#8a3f2a"); p.roof("thai", 0, 3, 0, 5.4, 5.3, 2.8, "t", GD); p.box(0, .4, -1.5, 3, .45, .6, WD, True)
@item("patung_gajah", "decor", 2.4, 1.6, ["#9aa3a8", "#d9a441"], "Patung Gajah", "Elephant Statue", A)
def _(p):
    p.box(0, 0, 0, 2.2, .25, 1.3, ST); p.blob(-.1, 1.25, 0, .85, .6, .5, "t"); p.blob(.85, 1.5, 0, .42, .42, .38, "t")
    for x in (-.6, .4): 
        for z in (-.28, .28): p.cyl(x, .25, z, .17, .19, .75, "t", 8)
    for s in (-1, 1): p.blob(.7, 1.5, s * .42, .1, .36, .26, "t-0.1"); p.blob(1.15, 1.6, s * .24, .05, .06, .05, K); p.beam(1.1, 1.3, s * .18, 1.45, 1.15, s * .2, .07, WH)
    p.beam(1.2, 1.4, 0, 1.4, .8, 0, .18, "t"); p.beam(1.4, .8, 0, 1.6, .7, 0, .14, "t"); p.box(-.1, 1.7, 0, .9, .18, .9, "#c8402f"); p.box(-.1, 1.88, 0, .6, .08, .6, GD)
@item("payung_borsang", "decor", 2, 2, ["#e36a8a", "#f2c230", "#3f8f9a"], "Payung Bo Sang", "Bo Sang Umbrella", A)
def _(p):
    p.cyl(0, 0, 0, .35, .3, .15, ST, 8); p.cyl(0, 0, 0, .05, .04, 2.2, WD, 6); p.cyl(0, 1.75, 0, 1.0, .06, .5, "t", 14)
    for i in range(7): a = math.tau * i / 7; p.blob(math.cos(a) * .6, 1.98, math.sin(a) * .6, .12, .05, .12, WH)
@item("krathong", "decor", 1.4, 1.4, ["#5f9f4a"], "Krathong", "Krathong", dict(A, light=[0, 0, 1]))
def _(p):
    p.cyl(0, 0, 0, .65, .65, .12, "#5fb0b8", 14); p.cyl(0, .12, 0, .42, .46, .14, "#d8c88a", 12)
    for i in range(10): a = math.tau * i / 10; p.sheet([(math.cos(a - .28) * .42, .2, math.sin(a - .28) * .42), (math.cos(a) * .66, .52, math.sin(a) * .66), (math.cos(a + .28) * .42, .2, math.sin(a + .28) * .42)], "F#5f9f4a")
    for i in range(6): a = math.tau * i / 6; p.blob(math.cos(a) * .25, .34, math.sin(a) * .25, .13, .1, .13, "#e36a8a" if i % 2 else "#f2c230")
    p.cyl(0, .26, 0, .05, .05, .35, "#f6e2a0", 6); p.blob(0, .7, 0, .05, .1, .05, "L#ffc94f")
@item("lampion_yipeng", "decor", 2, .6, ["#f2c98a"], "Lampion Yi Peng", "Yi Peng Lanterns", dict(A, light=[0, 0, 2]))
def _(p):
    for i, (x, y) in enumerate(((-.65, 1.2), (0, 1.8), (.65, 1.4))): p.cyl(x, 0, 0, .03, .03, y, WD, 5); p.cyl(x, y, 0, .18, .28, .5, "L#ffd890", 10); p.cyl(x, y + .5, 0, .28, .14, .2, "L#ffe6b0", 10)

# --------------------------------------------------------------- China
code = "cn"
@item("siheyuan", "homes", 14, 12, ["#5f6468", "#4f5a56"], "Siheyuan", "Siheyuan Courtyard", V)
def _(p):
    p.style("cn"); p.wing(0, .3, -4.2, 9, 2.9, 3, "#b8a894", 1); p.wing(-5, .3, .3, 2.8, 2.6, 5.4, "#b8a894", 1); p.wing(5, .3, .3, 2.8, 2.6, 5.4, "#b8a894", 1); p.wing(-1.6, 0, 4.7, 9, 2.6, 2, "#a99a88", 1, "none"); p.style("")
    p.box(0, 0, -.2, 13.4, .3, 11, ST, True); p.roof("temple", 0, 3.2, -4.2, 10.4, 4.4, 1.9, "t"); p.roof("temple", -5, 2.9, .3, 3.9, 6.4, 1.5, "t"); p.roof("temple", 5, 2.9, .3, 3.9, 6.4, 1.5, "t"); p.roof("temple", -1.6, 2.6, 4.7, 9.8, 3, 1.2, "t")
    p.box(4.4, 0, 5, 2.6, 2.9, 1, "#b8322a", True); p.roof("temple", 4.4, 2.9, 5, 3.4, 2, 1.1, "t"); p.door(4.4, 5.55, "#8a1f1f", True); lantern(p, 2.8, 1.9, 5.8, "#ff5a3a"); p.tree(-1.6, .2, 3.4, "cherry"); p.door(0, -2.65, "#8a1f1f", True, .3)
@item("tulou", "homes", 16, 16, ["#6a5a4a", "#5f6468"], "Tulou", "Tulou Roundhouse", V)
def _(p):
    k = 20
    q = lambda i, r, y: (math.cos(math.tau * (i + .5) / k) * r, y, math.sin(math.tau * (i + .5) / k) * r)
    for i in range(k):
        o = i in (4,)
        for r, c, inward in ((7.4, "#d9b87a", 0), (5.2, "#8a5a36", 1)):
            pts = [q(i, r, 0), q(i + 1, r, 0), q(i + 1, r, 7), q(i, r, 7)]; m = q(i + .5, r * (.7 if not inward else 1.4), 3)
            p.face(pts, m, c)
        a = math.tau * (i + 1) / k
        p.push(math.cos(a) * 7.36, 0, math.sin(a) * 7.36, 90 - math.degrees(a))
        if o: p.box(0, 0, .05, 1.7, 2.6, .1, ST); p.box(0, 0, .1, 1.3, 2.3, .1, "#8a1f1f")
        for y in (3.6, 5.4): p.box(0, y, .02, .5, .7, .08, "W#5a4a38")
        p.pop()
        p.push(math.cos(a) * 5.16, 0, math.sin(a) * 5.16, 270 - math.degrees(a)); 
        for y in (.6, 2.9, 5): p.box(0, y, .02, 1.0, 1.1, .06, "L#f0c070"); 
        for y in (2.5, 4.6): p.box(0, y, .35, 1.8, .12, .7, WD); p.box(0, y + .6, .68, 1.8, .06, .06, WD)
        p.pop()
        p.sheet([q(i, 8.0, 6.7), q(i + 1, 8.0, 6.7), q(i + 1, 6.3, 8.1), q(i, 6.3, 8.1)], "t" if i % 2 else "t+0.05"); p.sheet([q(i, 6.3, 8.1), q(i + 1, 6.3, 8.1), q(i + 1, 4.5, 6.6), q(i, 4.5, 6.6)], "t-0.06")
        x, _, z = q(i + .5, 6.3, 0); p.solid(x, 0, z, 2.2, 7, 2.2)
    p.cyl(0, 0, 0, 2.0, 1.9, 2.2, "#d8c3a0", 12, True); p.cyl(0, 2.2, 0, 2.7, .1, 1.3, "t", 12)
@item("rumah_jiangnan", "homes", 8, 10, ["#4a5056", "#5f6468"], "Rumah Jiangnan", "Jiangnan House", VS)
def _(p):
    p.wing(0, 0, -.4, 6.8, 5.6, 7.6, WH, 2, "sash"); p.roof("gable", 0, 5.6, -.4, 7, 8, 1.7, "t", WH)
    for s in (-1, 1):
        for i, (z, d, h) in enumerate(((-.4, 2.4, 7.9), (-2.6, 2.2, 7.1), (1.8, 2.2, 7.1), (-4.1, 1, 6.3), (3.3, 1, 6.3))): p.box(s * 3.5, 0, z, .3, h, d, WH); p.box(s * 3.5, h, z, .56, .2, d + .3, "t")
    p.roof("shed", 0, 2.7, 4, 6, 1.3, .5, "t"); p.door(0, 3.45, "#6b4a32", True); lantern(p, -1.8, 1.8, 3.9, "#ff5a3a"); lantern(p, 1.8, 1.8, 3.9, "#ff5a3a")
@item("rumah_teh", "shops", 10, 10, ["#3f7f6b", "#d9a441"], "Rumah Teh", "Tea House", dict(SH, shelter=True))
def _(p):
    p.box(0, 0, 0, 9.4, .4, 9.4, ST, True); p.style("cn"); p.wing(0, .4, -.6, 6.6, 3, 6, "#c98f6a", 1, "tall"); p.style(""); posts(p, corners(4, 4) + [(-1.4, 4), (1.4, 4)], .4, 3, "#b8322a", .15); p.roof("temple", 0, 3.4, 0, 9.9, 9.8, 1.5, "t")
    p.wing(0, 4.4, -.2, 4.6, 2.2, 4.4, "#e6d2a8", 1, "tall", ()); p.roof("temple", 0, 6.6, -.2, 6.4, 6, 2.2, "t"); p.door(0, 2.45, "#8a1f1f", True, .4); p.table(-2.9, 3.4, WD); p.table(2.9, 3.4, WD)
    for x in (-1.4, 1.4): lantern(p, x, 2.4, 4.2, "#ff5a3a")
@item("paifang", "tourism", 8, 2, ["#3f7f6b", "#d9a441"], "Gerbang Paifang", "Paifang Gate", dict(A, layer="overhead"))
def _(p):
    for x in (-3.3, -1.5, 1.5, 3.3): p.box(x, 0, 0, .42, 4.6 if abs(x) < 2 else 3.6, .42, "#b8322a", True); p.box(x, 0, 0, .7, .6, 1.2, ST)
    p.box(0, 3.7, 0, 3.4, .8, .3, "#2f6fae"); p.box(0, 3.85, .17, 2, .5, .04, GD); p.roof("temple", 0, 4.6, 0, 4.4, 1.7, 1.2, "t")
    for s in (-1, 1): p.box(s * 2.4, 2.9, 0, 1.9, .6, .3, "#3f8f6b"); p.roof("temple", s * 2.6, 3.6, 0, 2.6, 1.5, .9, "t")
@item("singa_batu", "decor", 1.1, 1.4, ["#b5afa2", "#d8cdb6"], "Singa Batu", "Stone Lion", A)
def _(p):
    p.box(0, 0, 0, 1, .55, 1.3, ST); p.blob(0, .95, -.15, .36, .42, .46, "t"); p.blob(0, 1.4, .22, .4, .4, .36, "t")
    for i in range(9): a = math.tau * i / 9; p.blob(math.cos(a) * .36, 1.42 + math.sin(a) * .36, .08, .15, .15, .15, "t-0.08")
    for s in (-1, 1): p.cyl(s * .2, .55, .35, .12, .12, .5, "t", 7); p.blob(s * .14, 1.5, .54, .06, .07, .04, K)
    p.blob(0, 1.32, .55, .18, .12, .1, "t+0.1"); p.blob(.2, .68, .5, .15, .15, .15, "t+0.1"); p.beam(0, .8, -.55, 0, 1.4, -.65, .16, "t-0.08")
@item("tambur_cn", "decor", 1.6, 1.4, ["#c8322a"], "Tambur Besar", "Festival Drum", DR)
def _(p):
    for a in range(4): p.push(0, 0, 0, a * 90 + 45); p.beam(.75, 0, 0, .45, .8, 0, .1, K); p.pop()
    p.cyl(0, .5, 0, .5, .68, .35, "t", 14); p.cyl(0, .85, 0, .68, .55, .35, "t", 14); p.cyl(0, 1.2, 0, .55, .55, .05, "#efe0c0", 14); p.ring(0, 1.15, 0, .6, .05, GD, 14); p.beam(-.3, 1.3, 0, .4, 1.5, .3, .05, WD)
@item("pintu_bulan", "decor", 3, .6, ["#f6f2e8", "#e6d2a8"], "Pintu Bulan", "Moon Gate", dict(A, layer="overhead"))
def _(p):
    k = 16
    for i in range(k):
        a, b = math.tau * i / k, math.tau * (i + 1) / k
        if i in (11, 12): continue
        f = lambda t: (math.cos(t) * 1.05, 1.25 + math.sin(t) * 1.05); e = lambda t: (max(min(math.cos(t) * 2.2, 1.45), -1.45), max(min(1.25 + math.sin(t) * 2.2, 2.7), 0))
        for z in (-.15, .15): p.face([(*f(a), z), (*f(b), z), (*e(b), z), (*e(a), z)], (0, 1.2, -z * 9), "t")
        p.beam(*f(a), 0, *f(b), 0, .34, "t-0.06")
    p.box(0, 2.7, 0, 3.1, .16, .6, "#5f6468"); p.roof("temple", 0, 2.86, 0, 3.1, .7, .4, "#5f6468"); 
    for s in (-1, 1): p.solid(s * 1.3, 0, 0, .4, 2.6, .4)
@item("lampion_tiang", "utility", 1.4, .5, ["#c8322a"], "Tiang Lampion", "Lantern Post", dict(A, light=[0, 0, 2.2]))
def _(p):
    p.cyl(0, 0, 0, .08, .06, 3.2, "#8a1f1f", 7); p.beam(-.6, 3, 0, .6, 3, 0, .08, "#8a1f1f")
    for x in (-.5, .5): lantern(p, x, 2.35, 0, "#ff5a3a", .27); lantern(p, x, 1.75, 0, "#ff5a3a", .22)

# --------------------------------------------------------------- Turkey
code = "tr"
@item("rumah_safranbolu", "homes", 8, 8, ["#c4633f", "#a8503a"], "Rumah Safranbolu", "Safranbolu House", VS)
def _(p):
    p.box(0, 0, -.4, 6, 2.7, 6, "#b8ab95", True); p.door(0, 2.65, "#6b4226", True); p.style("tr"); p.wing(0, 2.7, -.1, 7.2, 5, 6.8, "#faf4e4", 2, "sash", ()); p.style("")
    for x in (-2.8, 0, 2.8): p.beam(x, 2.0, 2.6, x, 2.75, 3.2, .16, "#7a4f30")
    p.roof("hip", 0, 7.7, -.1, 8, 7.9, 1.6, "t"); p.box(2, 8, -1.5, .7, 1.6, .7, "#e8d2b0")
@item("yali", "homes", 12, 8, ["#c4633f", "#8a5a48"], "Yalı Tepi Air", "Waterside Yalı", V)
def _(p):
    p.box(0, 0, 0, 11.6, .4, 7.6, ST, True); p.wing(0, .4, -.5, 9.6, 5.6, 5.4, "#c86a5a", 2, "tall"); p.wing(0, 3.2, 2.7, 4, 2.8, 1.4, "#c86a5a", 1, "tall", ()); posts(p, [(-1.7, 3.2), (1.7, 3.2)], .4, 2.8, WH); p.door(0, 2.25, WH, True, .4); p.roof("hip", 0, 6, -.2, 10.6, 7, 1.7, "t")
    for x in (-5, 5): p.tree(x, 3, 3, "cypress")
@item("rumah_gua", "homes", 8, 8, ["#e0c4a0", "#d3ae88"], "Rumah Gua Kapadokia", "Cappadocia Cave House", VS)
def _(p):
    p.cyl(-1.4, 0, -1, 2.4, 1.0, 6.2, "t", 10, True); p.cyl(-1.4, 6.2, -1, 1.25, .1, 1.8, "#8a7460", 9); p.cyl(1.8, 0, -1.2, 2.0, .7, 4.4, "t+0.05", 10, True); p.cyl(1.8, 4.4, -1.2, 1.0, .1, 1.3, "#8a7460", 9)
    p.box(0, 0, 1, 6.4, 2.9, 2.6, "t-0.04", True); p.arcade(0, 2.5, 6.2, 2.6, 3, "t+0.08"); p.door(0, 2.32, "#6b4226"); p.roof("rim", 0, 2.9, 1, 6.4, 2.6, .5, "t")
    for x, y in ((-1.4, 4.2), (1.7, 3.2)): p.box(x, y, .15, .6, .8, .5, "W#5a4a38")
    p.box(2, .02, 3.3, 1.6, .05, 1, "#a8232f")
@item("bazar_kubah", "shops", 14, 10, ["#c4633f", "#2f7f8a"], "Bazar Berkubah", "Domed Bazaar", {"activity": "market", "shelter": True, "light": [0, 3, 4]})
def _(p):
    p.box(0, 0, -2, 13.4, 4, 5.4, "#e3d3b0", True)
    for i in range(4):
        for z in (-3.3, -.7): p.dome(-4.95 + i * 3.3, 4, z, 1.35, "#8a959c", GD)
    p.arcade(0, 3.6, 13.4, 3.2, 5, "#e3d3b0"); p.box(0, 3.2, 2.2, 13.4, .3, 3.4, "t")
    for i in range(5): x = -5.2 + i * 2.6; p.shop(x, .74, 2.2, ("#a8232f", "#2f7f8a", GD)[i % 3]); p.box(x, 0, 2, 1.5, .6, .8, WD, True); flowers(p, x, .72, 2, 1.3, ["#c8402f", "#d9a441", "#8a5a2a", "#6f8a42"], 5, i)
@item("cay_bahcesi", "shops", 8, 8, ["#c8402f", "#2f7f8a"], "Kebun Teh", "Tea Garden", dict(RS, fun="picnic"))
def _(p):
    p.box(0, 0, 0, 7.6, .1, 7.6, "#cfc4ad"); p.box(-2.4, .1, -2.4, 2.4, 2.4, 2.4, "#efe0c4", True); p.shop(-2.4, -1.17, 2, "t"); p.roof("hip", -2.4, 2.5, -2.4, 3, 3, .9, "#c4633f")
    for x, z in ((1.9, -1.9), (-2, 2.2), (2, 2.2)): p.table(x, z, "t")
    p.cyl(.4, .1, .2, .25, .16, 2.6, WD, 8, True); p.blob(.4, 3.4, .2, 1.9, 1.1, 1.9, "F#5f9f4a", .1, 3)
@item("balon_udara", "tourism", 4, 4, ["#c8402f", "#f2a33c", "#7a4fa0"], "Balon Udara", "Hot-Air Balloon", dict(A, fun="look"))
def _(p):
    p.box(0, 0, 0, 1.3, .9, 1.3, "#a8743a", True); 
    for x, z in corners(.55, .55): p.beam(x, .9, z, x * 1.6, 3.2, z * 1.6, .04, K)
    rows = [(.7, 3.1), (1.6, 4.2), (2.0, 5.5), (1.75, 6.8), (1.0, 7.6), (.1, 7.9)]
    for i in range(5): (a, y), (b, z) = rows[i], rows[i + 1]; p.cyl(0, y, 0, a, b, z - y, "t" if i % 2 == 0 else "#f6e2a0", 14)
    p.cyl(0, 1.5, 0, .14, .14, .4, "L#ffb040", 6)
    for s in (-1, 1): p.beam(s * .6, .5, 0, s * 1.8, 0, 0, .04, WD)
@item("semaver", "decor", 1.3, 1.3, ["#c98a3a", "#c9ccd0"], "Semaver Raksasa", "Giant Samovar", A)
def _(p): p.cyl(0, 0, 0, .5, .4, .2, "t-0.1", 12); p.cyl(0, .2, 0, .3, .5, .4, "t", 12); p.cyl(0, .6, 0, .5, .46, .6, "t", 12); p.cyl(0, 1.2, 0, .5, .25, .2, "t-0.08", 12); p.cyl(0, 1.4, 0, .24, .32, .3, "#2f6fae", 10); p.blob(0, 1.78, 0, .1, .1, .1, GD); p.beam(0, .75, .45, 0, .7, .72, .08, "t-0.1"); p.ring(-.52, .9, 0, .14, .05, K, 8, "z"); p.ring(.52, .9, 0, .14, .05, K, 8, "z")
@item("pohon_nazar", "decor", 1.6, 1.6, ["#2f6fae"], "Pohon Nazar", "Nazar Bead Tree", A)
def _(p):
    p.cyl(0, 0, 0, .12, .07, 1.6, WD, 7); r = random.Random(3)
    for i in range(9):
        a = math.tau * i / 9; h = 1.2 + r.random() * .9; x, z = math.cos(a) * .7, math.sin(a) * .7; p.beam(0, 1.2, 0, x, h + .5, z, .05, WD); p.beam(x, h + .5, z, x, h + .15, z, .02, K); p.blob(x, h, z, .15, .15, .07, "t"); p.blob(x, h, z + .05, .09, .09, .04, WH); p.blob(x, h, z + .08, .045, .045, .03, "#17181d")
@item("kilim", "decor", 2.4, .4, ["#a8232f", "#2f4f7a", "#c97a3a"], "Kilim Gantung", "Hanging Kilim", A)
def _(p):
    for x in (-1.1, 1.1): p.box(x, 0, 0, .1, 2.1, .1, WD)
    p.box(0, 2, 0, 2.4, .1, .12, WD); p.box(0, .35, 0, 2, 1.65, .05, "t")
    for i in range(3): p.push(-.62 + i * .62, 1.18, .035, 0, 0, 45); p.box(0, -.2, 0, .4, .4, .02, "#f0e0c0"); p.box(0, -.1, .012, .2, .2, .02, "t-0.1"); p.pop()
    for y in (.45, 1.82): p.box(0, y, .035, 1.9, .1, .02, "#f0e0c0")
    for i in range(12): p.box(-.92 + i * .167, .2, 0, .05, .16, .03, "#f0e0c0")

# --------------------------------------------------------------- UAE
code = "ae"
@item("barjeel", "homes", 10, 10, ["#dcc49a", "#cdb185"], "Rumah Barjeel", "Wind-Tower House", VS)
def _(p):
    p.wing(0, 0, -1, 9, 3.4, 6.6, "t", 1, "arch"); p.roof("rim", 0, 3.4, -1, 9, 6.6, .5, "t+0.05"); p.box(-2.6, 3.4, -2.2, 2.4, 5.4, 2.4, "t+0.03", True)
    for a in range(4):
        p.push(-2.6, 0, -2.2, a * 90)
        for i in range(3): p.box(-.7 + i * .7, 6, 1.2, .42, 2.3, .06, "#6a5236")
        p.box(0, 7.1, 1.22, 2.2, .14, .08, "t"); p.pop()
    p.roof("merlon", -2.6, 8.8, -2.2, 2.6, 2.6, .5, "t"); p.arcade(1.6, 3.2, 5.4, 2.9, 3, "t+0.05"); p.box(1.6, 2.9, 2.8, 5.6, .25, 1.3, "t+0.08"); p.door(1.6, 2.35, "#7a4a2a", True); p.tree(-3.4, 3.8, 3.6, "palm")
@item("areesh", "homes", 8, 6, ["#c9a860", "#b8935a"], "Rumah Areesh", "Palm-Frond Areesh", VS)
def _(p):
    p.box(0, 0, -.4, 6.6, 2.4, 4, "t", True); p.roof("gable", 0, 2.4, -.4, 7.6, 5.4, 1.5, "t-0.12", "t")
    for i in range(14): p.box(-3.2 + i * .49, 0, 1.63, .07, 2.4, .06, "t-0.2")
    for y in (.8, 1.7): p.box(0, y, 1.65, 6.6, .08, .06, "t-0.25")
    p.box(0, 0, 1.66, 1.4, 2, .08, "#6a4a2a"); p.box(0, .02, 2.4, 2, .05, 1.1, "#a8232f")
@item("vila_pantai_ae", "homes", 12, 10, ["#f0e6d0", "#dfe8e6"], "Vila Pantai", "Beach Villa", V)
def _(p):
    p.wing(-1.6, 0, -1.4, 8, 3, 6, "t", 1, "grid"); p.wing(.6, 3, -1.8, 8, 2.8, 5, WH, 1, "grid", ()); p.box(.6, 5.8, -1.8, 8.6, .3, 5.8, "#b8925a"); p.box(-1.6, 3, 2.2, 8, .25, 1.6, WH); posts(p, [(-5, 2.8), (1.8, 2.8)], 0, 3, WH)
    p.box(3.6, 0, 3, 4, .35, 2.6, "#d8cfba", True); p.box(3.6, .35, 3, 3.5, .04, 2.1, "#5fc0d8"); p.door(-1.6, 1.65, "#b8925a", True); p.tree(-4.8, 4, 4, "palm")
@item("souk_emas", "shops", 14, 8, ["#d9a441", "#8a5a36"], "Souk Emas", "Gold Souk", {"activity": "market", "shelter": True, "light": [0, 3, 2]})
def _(p):
    for s in (-1, 1):
        p.box(s * 4.8, 0, -.6, 3.6, 3.4, 6, "#dcc49a", True); p.roof("rim", s * 4.8, 3.4, -.6, 3.6, 6, .5, "#dcc49a")
        p.push(s * 4.8, 0, 0); p.shop(0, 2.45, 3, "t"); p.pop()
        for i in range(5): p.blob(s * 4.8 - 1.1 + i * .55, 1.3, 2.55, .16, .2, .05, "L#ffd86a")
    p.box(0, 0, -3.2, 6, 3.4, .8, "#dcc49a", True)
    for i in range(6): p.beam(-3, 3.4, -3 + i * 1.1, 0, 4.7, -3 + i * 1.1, .14, WD); p.beam(3, 3.4, -3 + i * 1.1, 0, 4.7, -3 + i * 1.1, .14, WD)
    for s in (-1, 1): p.sheet([(s * 3.1, 3.4, -3.4), (s * 3.1, 3.4, 2.9), (0, 4.8, 2.9), (0, 4.8, -3.4)], "#a8784a")
    p.box(0, 0, -1, 2, .7, 1.2, WD, True); flowers(p, 0, .82, -1, 1.7, ["#ffd86a", "#c8402f", "#d9a441"], 6)
@item("menara_benteng", "tourism", 6, 6, ["#dcc49a", "#cdb185"], "Menara Benteng", "Fort Watchtower", A)
def _(p): p.cyl(0, 0, 0, 2.8, 2.2, 6, "t", 16, True); p.cyl(0, 6, 0, 2.4, 2.4, .6, "t+0.05", 16); p.door(0, 2.75, "#7a4a2a"); [p.box(math.cos(math.tau * i / 10) * 2.25, 6.6, math.sin(math.tau * i / 10) * 2.25, .7, .7, .7, "t") for i in range(10)]; [p.box(math.cos(a) * 2.35, 3.8, math.sin(a) * 2.35, .4, .8, .4, "#6a5236") for a in (0, 1.57, 3.14, 4.71)]
@item("dhow_hias", "decor", 3.2, 1.2, ["#8a5a36", "#6b4226"], "Miniatur Dhow", "Dhow Model", A)
def _(p):
    p.box(0, 0, 0, 1.6, .35, .7, ST); p.fru(0, .35, 0, 1.8, .4, 2.9, 1, .6, "t"); p.beam(1.3, .9, 0, 1.6, 1.35, 0, .12, "t"); p.box(-1.1, .95, 0, .7, .3, .9, "t+0.1"); p.cyl(0, .95, 0, .05, .04, 2, WD, 6); p.beam(-1, 1.5, 0, 1.1, 2.9, 0, .06, WD); p.sheet([(-1, 1.5, .03), (1.1, 2.9, .03), (.9, 1.2, .3)], WH)
@item("majlis_tenda", "decor", 4, 4, ["#a8232f", "#8a5a36"], "Majlis Tenda", "Majlis Tent", dict(RS, layer="structure"))
def _(p): p.box(0, 0, 0, 3.8, .08, 3.8, "#a8232f"); posts(p, corners(1.7, 1.7), 0, 2, WD, .07); p.cyl(0, 2, 0, 2.6, .1, 1.1, "t", 4) if False else p.roof("hip", 0, 2, 0, 3.9, 3.8, 1.1, WH); p.box(0, .08, -1.4, 3.2, .4, .6, "t", True); p.box(-1.4, .08, .1, .6, .4, 2.4, "t", True); p.cyl(.2, .08, .2, .5, .5, .3, WD, 10); p.cyl(.2, .38, .2, .1, .14, .35, GD, 8)
@item("kincir_barjeel", "decor", 1.6, 1.6, ["#dcc49a"], "Miniatur Barjeel", "Little Wind Tower", A)
def _(p):
    p.box(0, 0, 0, 1.3, 2.2, 1.3, "t")
    for a in range(4): p.push(0, 0, 0, a * 90); [p.box(-.35 + i * .35, 1.1, .65, .2, .85, .04, "#6a5236") for i in range(3)]; p.pop()
    p.box(0, 2.2, 0, 1.5, .15, 1.5, "t+0.08")

# --------------------------------------------------------------- Egypt
code = "eg"
@item("rumah_nubia", "homes", 10, 8, ["#3f8fc0", "#e8742f", "#3f9f7a"], "Rumah Nubia", "Nubian House", VS)
def _(p):
    p.box(0, 0, -.8, 9, 3, 5.6, "#f2e0b8", True); p.dome(-2.6, 3, -1, 1.7, "t+0.1", "t"); p.dome(1.4, 3, -1, 1.4, "#f2e0b8+0.1", "t"); p.roof("rim", 0, 3, -.8, 9, 5.6, .5, "t"); p.box(0, 0, 2.04, 9.05, .7, .05, "t")
    p.box(0, 0, 2.2, 2.4, 3.6, .5, "t"); p.door(0, 2.48, "#8a4a2a", True)
    for i in range(3): p.box(-.6 + i * .6, 2.6, 2.48, .3, .3, .04, "#f2c230")
    for x in (-3, 3): p.box(x, 1.2, 2.05, .9, 1.1, .05, "#8a4a2a"); p.box(x, 1.3, 2.08, .7, .9, .04, "W#6fa0a8"); 
    for i in range(6): p.push(-4 + i * 1.6, 2.6, 2.06, 0, 0, 45); p.box(0, -.15, 0, .3, .3, .03, "#e8742f"); p.pop()
@item("rumah_fellah", "homes", 10, 8, ["#c49a62", "#d3ae78"], "Rumah Fellah", "Fellah Farmhouse", VS)
def _(p):
    p.wing(-1.4, 0, -.6, 6.4, 3, 5.6, "t", 1, "sash"); p.roof("rim", -1.4, 3, -.6, 6.4, 5.6, .5, "t"); p.door(-1.4, 2.25, "#4f7f6a"); p.cyl(3.4, 0, -1.4, 1.35, .95, 5, "t+0.06", 12, True); p.cyl(3.4, 5, -1.4, .95, .3, .9, "t", 12)
    for i in range(14): a = i * 1.1; y = 2 + i * .2; r = 1.35 - y * .08; p.blob(3.4 + math.cos(a) * r, y, -1.4 + math.sin(a) * r, .1, .1, .1, "#5a4226")
    for i in range(5): p.beam(-4 + i * 1.3, 3.5, -2.8, -4 + i * 1.3, 3.7, 1.8, .2, "#c9b05c")
    p.box(3.4, 0, 2, 2.4, .8, 1.4, "t-0.05", True); p.tree(-4.2, 3.2, 3.4, "palm")
@item("rumah_mashrabiya", "homes", 6, 8, ["#e6d3ac", "#dcc090"], "Rumah Mashrabiya", "Mashrabiya House", V)
def _(p):
    p.wing(0, 0, -.6, 5.4, 8.6, 6, "t", 3, "arch"); p.roof("rim", 0, 8.6, -.6, 5.4, 6, .5, "t"); p.door(0, 2.45, "#6b4226", True)
    for y in (3.2, 6.1):
        p.box(0, y, 2.75, 2.8, 1.9, .9, "#7a4a2a"); 
        for i in range(8): p.box(-1.2 + i * .34, y + .2, 3.22, .06, 1.5, .03, "#d9a86a")
        for j in range(4): p.box(0, y + .3 + j * .42, 3.22, 2.6, .05, .03, "#d9a86a")
        p.roof("shed", 0, y + 1.9, 2.75, 3, 1.1, .3, "#5a3420")
@item("khan_bazar", "shops", 14, 10, ["#c8402f", "#2f7f8a", "#d9a441"], "Bazar Khan", "Khan Bazaar", {"activity": "market", "shelter": True, "light": [0, 3, 3.4]})
def _(p):
    p.wing(0, 0, -2.6, 13.4, 6, 4.4, "#dcc090", 2, "arch"); p.roof("merlon", 0, 6, -2.6, 13.4, 4.4, .5, "#dcc090"); p.box(0, 0, -.3, 3.4, 5.4, .5, "#c9a86a"); p.pane(0, 0, 0, -.3, 1, .3, 0, 0, 2.2, 3.6, "#6a4a2a")
    for s in (-1, 1):
        for i in range(2):
            x = s * (3 + i * 2.6); p.shop(x, -.36, 2.2, "t"); p.awning(x, 2.6, -.3, 2.4, ("t", "#f0e0c0")[i], 1.6); p.box(x, 0, 1.6, 1.7, .7, .9, WD, True); flowers(p, x, .82, 1.6, 1.5, ["#c8402f", "#f2c230", "#8a4a2a", "#6f8a42"], 5, i)
            p.cyl(x - .5, 1.7, 1.6, .16, .1, .3, "L#ffc060", 6)
    p.table(-2, 3.6, GD); p.table(2, 3.6, GD)
@item("menara_merpati", "tourism", 4, 4, ["#d3ae78", "#c49a62"], "Menara Merpati", "Pigeon Tower", A)
def _(p):
    p.box(0, 0, 0, 3.4, 1, 3.4, "t", True); p.cyl(0, 1, 0, 1.5, .7, 5.2, "t+0.06", 12, True); p.cyl(0, 6.2, 0, .8, .1, .9, "t", 12); p.door(0, 1.75, "#6b4226")
    for i in range(24): a = i * 1.3; y = 1.8 + i * .17; r = 1.5 - (y - 1) * .154; p.blob(math.cos(a) * r, y, math.sin(a) * r, .1, .11, .1, "#5a4226"); 
    for i in range(5): a = i * 1.26; p.beam(math.cos(a) * .9, 4.6, math.sin(a) * .9, math.cos(a) * 1.5, 4.7, math.sin(a) * 1.5, .06, WD); p.blob(math.cos(a) * 1.45, 4.85, math.sin(a) * 1.45, .14, .12, .14, WH)
@item("papirus", "nature", 1.8, 1.2, ["#6f9f4a", "#7fae52"], "Rumpun Papirus", "Papyrus Clump", A)
def _(p):
    r = random.Random(5); p.blob(0, .05, 0, .85, .1, .5, "#5fa8b8")
    for i in range(9):
        x, z, h = r.uniform(-.6, .6), r.uniform(-.35, .35), r.uniform(1.2, 2); p.beam(x * .6, 0, z * .6, x, h, z, .045, "t")
        for j in range(7): a = math.tau * j / 7; p.beam(x, h, z, x + math.cos(a) * .3, h + .16, z + math.sin(a) * .3, .03, "Ft+0.1".replace("Ft", "t"))
@item("felucca_hias", "decor", 2.8, 1, ["#f6f2e8"], "Miniatur Felucca", "Felucca Model", A)
def _(p): p.box(0, 0, 0, 2.6, .12, .9, "#5fa8b8"); p.fru(0, .12, 0, 1.6, .35, 2.4, .8, .42, WH); p.box(0, .5, 0, 2.2, .06, .6, WD); p.cyl(.3, .5, 0, .05, .04, 1.2, WD, 6); p.beam(-.9, .9, 0, 1.0, 3.0, 0, .06, WD); p.sheet([(-.9, .9, .02), (1.0, 3.0, .02), (1.0, .8, .25)], "t")
@item("tabla", "decor", 1.4, .9, ["#2f7f8a", "#c8402f"], "Tabla", "Tabla Drums", DR)
def _(p):
    for x, s in ((-.35, 1), (.35, .8)): p.cyl(x, 0, 0, .22 * s, .16 * s, .45 * s, "t", 10); p.cyl(x, .45 * s, 0, .16 * s, .34 * s, .4 * s, "t+0.08", 10); p.cyl(x, .85 * s, 0, .34 * s, .34 * s, .05, "#f0e2c4", 10); p.ring(x, .8 * s, 0, .35 * s, .04, GD, 10)
@item("fanous_ramadan", "decor", 1, 1, ["#c8402f", "#2f6fae", "#3f8f5b"], "Fanous", "Fanous Lantern", dict(A, light=[0, 0, 1.2]))
def _(p): p.cyl(0, 0, 0, .42, .36, .2, GD, 6); p.cyl(0, .2, 0, .3, .42, .5, "Lt".replace("Lt", "L#ffb050"), 6); p.cyl(0, .7, 0, .42, .3, .4, "L#ffd070", 6); p.cyl(0, 1.1, 0, .44, .1, .4, "t", 6); p.ring(0, 1.65, 0, .14, .05, GD, 8, "z"); [p.beam(math.cos(math.tau * i / 6) * .31, .2, math.sin(math.tau * i / 6) * .31, math.cos(math.tau * i / 6) * .43, .7, math.sin(math.tau * i / 6) * .43, .05, "t") for i in range(6)]

# --------------------------------------------------------------- Morocco
code = "ma"
@item("riad", "homes", 12, 12, ["#d98f6a", "#e0b48a"], "Riad", "Riad", V)
def _(p):
    p.wing(0, 0, -4.4, 11.4, 5.8, 2.8, "t", 2, "arch"); [p.wing(s * 4.6, 0, 1, 2.2, 5.8, 8, "t", 2, "arch") for s in (-1, 1)]; p.wing(0, 0, 4.6, 7, 3, 1.6, "t", 1, "none"); p.roof("merlon", 0, 5.8, -4.4, 11.4, 2.8, .5, "t+0.05"); [p.roof("merlon", s * 4.6, 5.8, 1, 2.2, 8, .5, "t+0.05") for s in (-1, 1)]; p.roof("merlon", 0, 3, 4.6, 7, 1.6, .5, "t+0.05")
    p.box(0, 0, 5.3, 2.4, 3.3, .3, "#efe0c4"); p.door(0, 5.47, "#2f7f6a", True); p.arcade(0, -2.6, 6.8, 2.8, 3, "#efe0c4"); p.cyl(0, 0, .6, 1.2, 1.1, .45, "#2f7f8a", 8, True); p.cyl(0, .4, .6, .95, .95, .1, "#6fc8d8", 8); [p.blob(x, 1.8, z, .7, .6, .7, "F#4f8f4a", .1, 2) for x, z in ((-2.4, -.8), (2.4, 2.2))]; [p.cyl(x, 0, z, .1, .1, 1.4, WD, 6) for x, z in ((-2.4, -.8), (2.4, 2.2))]
@item("kasbah", "homes", 10, 10, ["#c97a52", "#b8683f"], "Rumah Kasbah", "Kasbah House", V)
def _(p):
    p.fru(0, 0, 0, 8, 8, 7.4, 7.4, 5.6, "t"); p.solid(0, 0, 0, 7.8, 5.6, 7.8); p.roof("merlon", 0, 5.6, 0, 7.5, 7.5, .5, "t")
    for x, z in corners(3.6, 3.6):
        p.fru(x, 0, z, 2.4, 2.4, 1.8, 1.8, 7.6, "t+0.04"); p.solid(x, 0, z, 2.2, 7.6, 2.2); [p.box(x + a * .65, 7.6, z + b * .65, .5, .7, .5, "t") for a in (-1, 1) for b in (-1, 1)]
        for a in range(4): p.push(x, 0, z, a * 90); [p.box(-.4 + i * .4, 5.6 + (i % 2) * .4, .96, .2, .5, .1, "t-0.3") for i in range(3)]; p.pop()
    p.box(0, 0, 4, 2, 3, .4, "t+0.12"); p.door(0, 4.23, "#6b4226", True); [p.box(x, 3.6, 3.83, .5, .8, .08, "W#5a4030") for x in (-1.5, 0, 1.5)]
@item("rumah_biru", "homes", 8, 8, ["#5f9fd8", "#7fb8e8", "#4f8fc8"], "Rumah Biru Chefchaouen", "Blue House", VS)
def _(p):
    p.wing(-1, 0, -.8, 5.4, 5.6, 5.8, "t", 2, "arch"); p.wing(2.6, 0, .2, 2.2, 3, 4.4, "t+0.12", 1, "arch"); p.box(-1, 0, 2.13, 5.45, 1, .05, "t-0.12"); p.roof("hip", -1, 5.6, -.8, 6.2, 6.6, 1.1, "#c4633f"); p.roof("rim", 2.6, 3, .2, 2.2, 4.4, .5, WH); p.door(-1, 2.2, "#2f5f9f"); 
    for i in range(5): p.box(2.6, i * .3, 3.9 - i * .28, 1.6, .3, .3, "t+0.2", True)
    for i in range(5): p.cyl(-3.2 + i * .9, 0, 2.6, .16, .2, .3, "#c96f45", 8); p.blob(-3.2 + i * .9, .45, 2.6, .22, .2, .22, ("F#5f9f4a", "#e36a8a")[i % 2], .1, i)
@item("souk_rempah", "shops", 12, 8, ["#c97a52", "#d9a441"], "Souk Rempah", "Spice Souk", {"activity": "market", "shelter": True, "light": [0, 2.8, 2]})
def _(p):
    p.box(0, 0, -2.6, 11.4, 3.4, 2.4, "#c97a52", True); p.roof("merlon", 0, 3.4, -2.6, 11.4, 2.4, .5, "#c97a52"); [p.shop(-3.8 + i * 3.8, -1.36, 3, "#2f7f6a") for i in range(3)]
    posts(p, [(x, 2.6) for x in (-5.4, -1.8, 1.8, 5.4)], 0, 2.6, WD, .08)
    for i in range(12): p.box(-5.3 + i * .96, 2.7, .7, .55, .06, 4.2, "#d9b86a" if i % 2 else "#b8935a")
    cols = ["#e0a02a", "#c8402f", "#8a4a22", "#7f9a42", "#d86a2f", "#a8323a"]
    for i in range(6): x = -4.4 + i * 1.76; p.cyl(x, 0, .8, .6, .66, .5, "#c9b08a", 10, True); p.cyl(x, .5, .8, .58, .04, .75, cols[i], 12)
@item("bab", "tourism", 6, 2, ["#2f7f8a", "#c97a52"], "Gerbang Bab", "Bab Gate", dict(A, layer="overhead"))
def _(p):
    [p.box(s * 2.2, 0, 0, 1.5, 4.4, 1.4, "#e0b48a", True) for s in (-1, 1)]; p.box(0, 3.4, 0, 5.9, 1.5, 1.4, "#e0b48a"); p.roof("merlon", 0, 4.9, 0, 5.9, 1.4, .5, "#e0b48a")
    for z in (-.72, .72):
        for i in range(8): a, b = math.pi * i / 8, math.pi * (i + 1) / 8; p.beam(math.cos(a) * 1.5, 2 + math.sin(a) * 1.35, z, math.cos(b) * 1.5, 2 + math.sin(b) * 1.35, z, .2, "t")
        p.box(0, 3.9, z, 5, .6, .06, "t"); [p.box(-2.2 + i * .63, 4.0, z * 1.05, .3, .4, .04, "#efe0c4") for i in range(8)]
@item("tagine_raksasa", "decor", 1.6, 1.6, ["#c96f45", "#2f7f8a"], "Tagine Raksasa", "Giant Tagine", A)
def _(p): p.cyl(0, 0, 0, .55, .78, .32, "t", 16); p.cyl(0, .32, 0, .78, .78, .08, "#efe0c4", 16); p.cyl(0, .4, 0, .7, .14, 1.0, "t", 16); p.cyl(0, 1.4, 0, .2, .12, .16, "#efe0c4", 10); p.ring(0, .7, 0, .56, .06, "#efe0c4", 14); p.ring(0, 1.0, 0, .36, .05, GD, 12)
@item("lentera_maroko", "decor", 1.2, 1.2, ["#d9a441", "#8a959c"], "Lentera Maroko", "Moroccan Lantern", dict(A, light=[0, 0, 1.2]))
def _(p): p.cyl(0, 0, 0, .5, .42, .14, "t-0.15", 8); p.cyl(0, .14, 0, .28, .5, .45, "L#ff9a50", 8); p.cyl(0, .59, 0, .5, .5, .3, "L#ffd070", 8); p.cyl(0, .89, 0, .5, .12, .5, "t", 8); p.blob(0, 1.48, 0, .11, .13, .11, "t"); [p.beam(math.cos(math.tau * i / 8) * .5, .59, math.sin(math.tau * i / 8) * .5, math.cos(math.tau * i / 8) * .5, .89, math.sin(math.tau * i / 8) * .5, .06, "t") for i in range(8)]
@item("zellige", "decor", 2.4, .8, ["#2f7f8a", "#3f8f5b"], "Pancuran Zellige", "Zellige Fountain", A)
def _(p):
    p.box(0, 0, -.2, 2.3, 2.2, .3, "#efe0c4", True); p.roof("shed", 0, 2.2, -.1, 2.5, .6, .3, "#3f7f5a"); p.box(0, 0, .15, 1.8, .55, .5, "t"); p.box(0, .5, .15, 1.6, .06, .34, "#6fc8d8")
    for i in range(5):
        for j in range(4): p.push(-.76 + i * .38, .86 + j * .33, -.04, 0, 0, 45); p.box(0, -.11, 0, .22, .22, .03, ("t", GD, "#c8402f")[(i + j) % 3]); p.pop()
    p.beam(0, 1.0, 0, 0, .95, .2, .08, GD); p.beam(0, .95, .2, 0, .5, .24, .05, "#cfeef4")
@item("puf_karpet", "decor", 2.4, 1.8, ["#a8323a", "#2f4f7a", "#d9a441"], "Puf dan Karpet", "Poufs and Rug", {"activity": "rest"})
def _(p): p.box(0, 0, 0, 2.3, .05, 1.7, "t"); p.box(0, .05, 0, 1.9, .02, 1.3, "#efe0c4"); p.box(0, .07, 0, 1.4, .02, .8, "t"); [p.cyl(x, .05, z, .3, .34, .18, c, 12) or p.cyl(x, .23, z, .34, .22, .14, c + "+0.1", 12) for x, z, c in ((-.7, -.35, "#c97a52"), (.7, -.3, "#8a4a2a"), (-.6, .4, GD))]; p.cyl(.35, .07, .3, .3, .3, .22, GD, 12)

# --------------------------------------------------------------- South Africa
code = "za"
@item("cape_dutch", "homes", 12, 8, ["#6a5a4a", "#8a7a5a"], "Rumah Cape Dutch", "Cape Dutch House", VS)
def _(p):
    p.style("za"); p.wing(0, 0, -.6, 11, 3.2, 5.6, WH, 1); p.style(""); p.roof("gable", 0, 3.2, -.6, 11.6, 6.6, 2.7, "t", WH)
    g = [(-1.7, 0), (1.7, 0), (1.7, 3.3), (1.3, 3.5), (1.5, 4.2), (.9, 4.7), (.9, 5.3), (0, 5.8), (-.9, 5.3), (-.9, 4.7), (-1.5, 4.2), (-1.3, 3.5), (-1.7, 3.3)]
    for z, i in ((2.5, 0), (2.2, 5)):
        for a in range(len(g) // 2): 
            q = [g[a], g[(a + 1) % 13], g[(-a - 1) % 13], g[(-a) % 13]] if a else [g[0], g[1], g[2], g[12]]
        for t in ([g[0], g[1], g[2], g[12]], [g[12], g[2], g[3], g[11]], [g[11], g[3], g[4], g[10]], [g[10], g[4], g[5], g[9]], [g[9], g[5], g[6], g[8]], [g[8], g[6], g[7]]): p.face([(x, y, z) for x, y in t], (0, 3, i), WH)
    for a, b in zip(g[2:8] + g[8:], g[3:8] + g[8:]): p.beam(a[0], a[1], 2.36, b[0], b[1], 2.36, .3, WH) if a != b else None
    p.door(0, 2.55, "#3f6f4a", True); p.pane(0, 0, 0, 2.5, 1, 0, 0, 3.6, .8, .9, "W#6f8f94", .04); p.box(0, 0, 3.1, 4, .2, 1.2, ST, True)
@item("rondavel", "homes", 6, 6, ["#b8935a", "#a08a5a"], "Rondavel", "Rondavel", VS)
def _(p): p.cyl(0, 0, 0, 2.3, 2.3, 2.2, "#e0b48a", 16, True); p.cyl(0, 0, 0, 2.34, 2.34, .5, "#a8683f", 16); p.cyl(0, 2.0, 0, 3.0, .15, 2.6, "t", 16); p.cyl(0, 4.4, 0, .35, .1, .4, "t-0.2", 8); p.box(0, 0, 2.2, 1.3, 2.1, .4, WH); p.door(0, 2.42, "#3f6f4a"); [p.box(math.sin(a) * 2.25, .9, math.cos(a) * 2.25, .7, .8, .3, "W#6f8f94") for a in (-1, 1)]
@item("rumah_ndebele", "homes", 8, 8, ["#c8a060", "#8a959c"], "Rumah Ndebele", "Ndebele House", V)
def _(p):
    p.box(0, 0, -1, 6.6, 3, 5, WH, True); p.roof("hip", 0, 3, -1, 7.4, 5.8, 1.8, "t"); p.door(0, 1.55, "#2f6fae"); cols = ["#c8402f", "#2f6fae", "#f2c230", "#3f8f5b", "#e36a8a"]
    def art(x, y, z, s):
        for i in range(3): p.push(x, y + .75, z, 0, 0, 45); w = s * (1 - i * .3); p.box(0, -w / 2, i * .012, w, w, .03, (cols[(int(x * 3) + i) % 5], WH, cols[(int(x * 2) + i + 2) % 5])[i]); p.pop()
        p.box(x, y - .25, z, s * 1.7, .16, .04, K); p.box(x, y + 1.6, z, s * 1.7, .16, .04, K)
    for x in (-2.1, 2.1): art(x, .6, 1.53, .85)
    p.box(0, 0, 3.6, 7.6, 1.3, .3, WH, True); p.box(0, 0, 3.6, 1.6, 1.4, .34, "#c9b08a"); [(p.push(x, .65, 3.78, 0, 0, 45), p.box(0, -.35, 0, .7, .7, .03, cols[i % 5]), p.box(0, -.18, .012, .36, .36, .03, K), p.pop()) for i, x in enumerate((-3, -1.9, 1.9, 3))]; [p.box(s * 3.7, 1.3, 3.6, .5, .4, .36, cols[1 + s]) for s in (-1, 1)]
@item("lapa_braai", "shops", 10, 8, ["#a08a5a", "#8a6a3a"], "Lapa Braai", "Braai Lapa", dict(RS, fun="picnic"))
def _(p):
    p.box(0, 0, 0, 9.4, .15, 7.4, "#c9b08a"); posts(p, [(x, z) for x in (-4, 0, 4) for z in (-3, 3)], 0, 2.6, WD, .16); p.roof("hip", 0, 2.5, 0, 9.8, 7.8, 2.6, "t"); p.box(-2.6, .15, -2.4, 3, .9, 1, "#a8684a", True); p.box(-2.6, 1.05, -2.4, 2.6, .1, .8, K); [p.box(-3.6 + i * .5, 1.15, -2.4, .36, .12, .5, "#a8502f") for i in range(5)]; p.box(-1, .15, -2.6, .8, 3.6, .8, "#a8684a"); [p.table(x, z, "#c8402f") for x, z in ((2.4, -1.4), (-2, 1.4), (2.4, 1.8))]
@item("rumah_bokaap", "homes", 6, 8, ["#e36a8a", "#3fb0a0", "#f2c230", "#7a5fc0"], "Rumah Bo-Kaap", "Bo-Kaap House", VS)
def _(p): p.wing(0, 0, -.8, 5.6, 3.4, 5.8, "t", 1, "tall"); p.roof("rim", 0, 3.4, -.8, 5.6, 5.8, .6, WH); p.box(0, 0, 2.7, 5.6, .5, 1.2, WH, True); p.door(0, 2.15, WH, False, .5); p.box(0, .5, 3.2, 5.6, .5, .15, "t+0.15"); p.stairs(0, 3.4, 1.4, 2); p.box(0, 3.1, 2.15, 5.7, .25, .12, WH)
@item("protea", "nature", 1.8, .9, ["#e36a8a", "#e8a03a"], "Petak Protea", "Protea Bed", A)
def _(p):
    p.blob(0, .15, 0, .9, .22, .42, "F#6f9a5a", .1, 2)
    for i, x in enumerate((-.6, 0, .6)): p.beam(x, 0, 0, x, .6, 0, .06, "#5f8a4a"); p.cyl(x, .58, 0, .1, .3, .26, "t", 9); p.cyl(x, .84, 0, .2, .06, .16, "#f6dfe0", 9); [p.sheet([(x + math.cos(a) * .08, .55, math.sin(a) * .08), (x + math.cos(a + .3) * .36, .95, math.sin(a + .3) * .36), (x + math.cos(a + .7) * .1, .6, math.sin(a + .7) * .1)], "t+0.1") for a in [math.tau * j / 7 for j in range(7)]]
@item("patung_penguin", "decor", 1.6, 1, ["#2b2d33"], "Patung Penguin", "Penguin Statue", A)
def _(p):
    p.blob(0, .1, 0, .8, .18, .48, ST, .1, 3)
    for x, s in ((-.32, 1), (.35, .75)): p.blob(x, .25 + .45 * s, 0, .26 * s, .46 * s, .24 * s, "t"); p.blob(x, .22 + .42 * s, .07 * s, .2 * s, .36 * s, .2 * s, WH); p.blob(x, .25 + 1.0 * s, 0, .2 * s, .2 * s, .2 * s, "t"); p.beam(x, .25 + .98 * s, .18 * s, x, .25 + .95 * s, .36 * s, .07 * s, "#e8a03a"); [p.blob(x + a * .09 * s, .25 + 1.05 * s, .17 * s, .035, .04, .03, WH) for a in (-1, 1)]; [p.box(x + a * .1 * s, .2, .1, .14 * s, .07, .2 * s, "#e8a03a") for a in (-1, 1)]
@item("drum_manik", "decor", 1.6, 1.1, ["#a8502f", "#2f6fae"], "Drum Manik", "Beaded Drums", DR)
def _(p):
    for x, s in ((-.38, 1), (.38, .8)): p.cyl(x, 0, 0, .24 * s, .36 * s, .95 * s, "t", 12); p.cyl(x, .95 * s, 0, .36 * s, .36 * s, .05, "#efe0c0", 12); [p.ring(x, (.25 + i * .25) * s, 0, (.27 + i * .04) * s, .06, ("#f2c230", WH, "#c8402f")[i], 12) for i in range(3)]
@item("tungku_braai", "decor", 1.4, 1, ["#33363b"], "Tungku Braai", "Braai Stand", PIC)
def _(p): [p.beam(x * .5, 0, z * .3, x * .35, .7, z * .2, .07, "t") for x, z in corners(1, 1)]; p.cyl(0, .65, 0, .3, .55, .25, "t", 12); p.cyl(0, .86, 0, .48, .48, .06, "L#ff7a3a", 12); [p.box(-.3 + i * .2, .95, 0, .05, .04, .8, "#8a8f94") for i in range(4)]; [p.beam(-.25 + i * .22, 1.02, -.25, -.2 + i * .22, 1.02, .25, .1, "#8a4a2a") for i in range(3)]

# --------------------------------------------------------------- United Kingdom
code = "gb"
@item("cottage_jerami", "homes", 8, 8, ["#b8935a", "#a08a5a"], "Cottage Beratap Jerami", "Thatched Cottage", VS)
def _(p):
    p.wing(0, 0, -.4, 6.8, 2.8, 5, "#f3ead0", 1); p.roof("gable", 0, 2.6, -.4, 7.8, 6.4, 3, "t", "#f3ead0"); p.box(2.4, 2.6, -.8, .9, 4, .8, "#a8604a"); [(p.box(x, 3.2, 2.0, 1.3, 1.1, 1, "#f3ead0"), p.box(x, 3.4, 2.52, .8, .7, .05, "W#7f9a94"), p.roof("front", x, 4.2, 1.9, 1.8, 1.8, .8, "t", "#f3ead0")) for x in (-1.6, 1.4)]
    p.door(0, 2.15, "#3f6f8a"); p.box(0, 2.2, 2.6, 1.6, .14, .9, WD); fence(p, -3.6, 3.6, -.8, 3.6, WH, .8); fence(p, .8, 3.6, 3.6, 3.6, WH, .8); flowers(p, -2.2, .4, 2.6, 2.6, ["#e36a8a", "#7a4fa0", "#f4f1ea", "#c8402f"], 8); flowers(p, 2.2, .4, 2.6, 2.6, ["#f2c230", "#e36a8a", "#7a4fa0"], 8, 2)
@item("terrace_georgia", "homes", 12, 8, ["#c9b08a", "#a85a42", "#f1ead9"], "Deret Georgia", "Georgian Terrace", VS)
def _(p):
    p.wing(0, 0, -.6, 11.6, 9, 6, "t", 3, "tall"); p.roof("rim", 0, 9, -.6, 11.6, 6, .6, WH); [p.box(x, 9, -1.6, .8, 1.6, 1.4, "#a85a42") for x in (-5.4, -1.9, 1.9, 5.4)]
    for i, c in enumerate(("#c8402f", "#2f4f7a", "#3f6f4a")): x = -4.6 + i * 3.8; p.door(x, 2.45, c); p.box(x, 2.5, 2.7, 1.8, .2, .8, WH); posts(p, [(x - .7, 2.95), (x + .7, 2.95)], 0, 2.5, WH, .1); p.box(x, 0, 3, 1.8, .15, 1, ST, True)
    [fence(p, -5.8 + i * 3.8, 3.6, -3.3 + i * 3.8 - .3 + .0, 3.6, K, .9) for i in range(3)]; p.box(0, 3.0, 2.44, 11.6, .16, .1, WH)
@item("rumah_tudor", "homes", 10, 8, ["#7a4a3a", "#5a5f66"], "Rumah Tudor", "Tudor House", VS)
def _(p):
    p.box(0, 0, -.6, 9, 2.8, 5.6, "#a85a42", True); p.box(0, 2.8, -.5, 9.4, 2.6, 6, "#f3ead0", True); D = "#3a2c24"
    for z in (2.52,):
        for i in range(8): p.box(-4.6 + i * 1.31, 2.8, z, .18, 2.6, .06, D)
        for y in (2.75, 4, 5.25): p.box(0, y, z, 9.4, .18, .07, D)
        for i in (0, 2, 4, 6): p.beam(-4.5 + i * 1.31, 2.9, z, -3.4 + i * 1.31, 4, z, .13, D)
        for i in (1, 3, 5): p.box(-3.95 + i * 1.31, 4.2, z, .95, .95, .08, "W#7f9a94")
    p.roof("gable", 0, 5.4, -.5, 10, 7, 2.6, "t", "#f3ead0"); p.box(-2.4, 2.8, 2.9, 3, 2.6, 1, "#f3ead0"); p.box(-2.4, 3.6, 3.42, 1.8, 1.1, .05, "W#7f9a94"); p.roof("front", -2.4, 5.4, 2.4, 3.6, 3, 1.9, "t", "#f3ead0"); p.door(2, 2.25, "#3a2c24"); p.box(3.4, 5.4, -1.6, 1, 3.6, .9, "#a85a42")
    for x in (-3.2, 0): p.box(x, .9, 2.23, 1.3, 1.2, .06, "W#7f9a94")
@item("pub", "shops", 8, 8, ["#2f4f3f", "#7a1f2b", "#2f4f7a"], "Pub Keluarga", "Family Pub", dict(SH, shelter=True))
def _(p):
    p.wing(0, 0, -.8, 7.4, 6, 5.8, "#a85a42", 2, "sash"); p.box(0, 0, 2.2, 7.4, 2.9, .3, "t"); [p.box(x, .8, 2.38, 1.7, 1.5, .05, "L#ffe0a0") for x in (-2.3, 2.3)]; p.door(0, 2.4, "t+0.15"); p.box(0, 2.45, 2.4, 6.8, .5, .08, GD); p.style("gb"); p.roof("gable", 0, 6, -.8, 8, 6.8, 2.6, "#5a5f66", "#a85a42"); p.style("")
    p.beam(3.4, 4.2, 2.1, 3.4, 4.2, 3.3, .08, K); p.box(3.4, 3.1, 2.9, .08, 1, .8, "t"); p.table(-2.2, 3.2, WD); p.table(2.2, 3.2, WD); [flowers(p, x, 2.9, 2.5, 1.4, ["#e36a8a", "#c8402f", "#7a4fa0"], 5) for x in (-2.3, 2.3)]
@item("ruang_teh", "shops", 6, 6, ["#e8a0b8", "#8fc8bc"], "Ruang Teh", "Tea Room", SH)
def _(p): p.wing(0, 0, -.6, 5.4, 3, 4.4, "t", 1); p.shop(0, 1.62, 4.6, WH); p.awning(0, 2.5, 1.6, 5, "t"); p.style("gb"); p.roof("gable", 0, 3, -.6, 5.8, 5.2, 2, "#5a5f66", "t"); p.style(""); p.table(-1.6, 2.6, WH); p.table(1.6, 2.6, WH); p.cyl(0, 4.6, 1.4, .3, .4, .4, WH, 10); p.ring(.45, 4.8, 1.4, .15, .06, WH, 8, "z")
@item("telepon_merah", "decor", 1, 1, ["#c8202f"], "Bilik Telepon Merah", "Red Telephone Box", A)
def _(p):
    p.box(0, 0, 0, .95, .2, .95, "t-0.1"); p.box(0, .2, 0, .86, 2.0, .86, "t")
    for a in range(4):
        p.push(0, 0, 0, a * 90); p.box(0, .5, .44, .62, 1.45, .02, "W#9fc0c8"); [p.box(0, .5 + j * .29, .455, .62, .04, .02, "t") for j in range(6)]; [p.box(x, .5, .455, .04, 1.45, .02, "t") for x in (-.15, .15)]; p.box(0, 2.02, .45, .6, .14, .03, "L#fff6e0"); p.pop()
    p.box(0, 2.2, 0, .98, .12, .98, "t"); p.fru(0, 2.32, 0, .9, .9, .3, .3, .16, "t")
@item("kotak_pos_gb", "decor", .8, .8, ["#c8202f"], "Kotak Pos Pilar", "Pillar Box", A)
def _(p): p.cyl(0, 0, 0, .36, .36, .16, K, 14); p.cyl(0, .16, 0, .32, .32, 1.15, "t", 14); p.cyl(0, 1.31, 0, .38, .38, .1, "t", 14); p.cyl(0, 1.41, 0, .36, .1, .14, "t", 14); p.box(0, 1.08, .31, .3, .06, .04, K); p.box(0, .7, .32, .2, .24, .02, WH)
@item("jam_matahari", "decor", 1.2, 1.2, ["#b5afa2", "#c9b08a"], "Jam Matahari", "Sundial", A)
def _(p): p.cyl(0, 0, 0, .55, .5, .15, "t", 8); p.cyl(0, .15, 0, .18, .14, .8, "t", 8); p.cyl(0, .95, 0, .45, .45, .1, "t+0.08", 14); p.sheet([(0, 1.05, -.3), (0, 1.05, .25), (0, 1.45, -.3)], "#a8743a")
@item("taman_mawar", "nature", 2.6, 1, ["#c8402f", "#e36a8a", "#f4f1ea"], "Taman Mawar", "Rose Border", A)
def _(p): p.blob(0, .35, 0, 1.25, .45, .42, "F#4f8a45", .12, 6); r = random.Random(8); [p.blob(r.uniform(-1.05, 1.05), .45 + r.random() * .32, .25 + r.random() * .2, .13, .12, .13, "t" if i % 3 else "t+0.2", .05, i) for i in range(12)]

# --------------------------------------------------------------- France
code = "fr"
@item("haussmann", "homes", 12, 10, ["#5f6d7a", "#4f5a66"], "Apartemen Haussmann", "Haussmann Apartments", V)
def _(p):
    p.wing(0, 0, -.6, 11.4, 12, 8, "#efe4cc", 4, "tall"); [p.shop(-3.7 + i * 3.7, 3.42, 3, ("#c8402f", "#2f4f7a", "#3f6f4a")[i]) for i in range(3)]; [p.awning(-3.7 + i * 3.7, 2.6, 3.4, 3, ("#c8402f", "#2f4f7a", "#3f6f4a")[i], .8) for i in range(3)]
    for y in (3.1, 9.1): p.box(0, y, 3.7, 11.2, .14, .7, "#efe4cc"); [p.box(-5.4 + i * .45, y + .1, 4.0, .05, .8, .05, K) for i in range(25)]; p.box(0, y + .9, 4.0, 11, .06, .07, K)
    p.roof("mansard", 0, 12, -.6, 11.8, 8.4, 2.8, "t"); [p.box(x, 13, -2.4, .6, 2.6, 1.6, "#c98f6a") for x in (-5, 5)]
@item("colombage", "homes", 8, 8, ["#a8503a", "#7a4a3a"], "Rumah Alsace", "Alsatian House", VS)
def _(p):
    W2 = "#f2cf8a"; D = "#6b3f2a"; p.box(0, 0, -.4, 6.6, 2.8, 5.8, "#d8b89a", True); p.box(0, 2.8, -.3, 7, 2.7, 6.2, W2, True); p.roof("front", 0, 5.5, -.3, 8, 7.2, 4.2, "t", W2)
    for y in (2.8, 4.1, 5.4): p.box(0, y, 2.83, 7, .16, .06, D)
    for i in range(7): p.box(-3.4 + i * 1.13, 2.8, 2.83, .16, 2.7, .06, D)
    for s in (-1, 1): p.beam(s * 3.3, 2.9, 2.84, s * 2.3, 4.1, 2.84, .13, D); p.box(s * 1.7, 4.25, 2.84, .85, 1, .06, "W#7f9a94"); flowers(p, s * 1.7, 4.2, 3.0, 1, ["#c8402f", "#e36a8a"], 4); p.box(s * 2, .9, 2.53, 1, 1.2, .06, "W#7f9a94")
    p.box(0, 6.1, 2.9, 1, 1, .1, "W#7f9a94"); p.door(0, 2.55, "#3f6f4a")
@item("mas_provence", "homes", 12, 8, ["#d08a5a", "#c4633f"], "Rumah Provence", "Provençal Farmhouse", VS)
def _(p):
    p.style("fr"); p.wing(-1.6, 0, -.6, 7.4, 5.4, 5.8, "#e8c890", 2); p.wing(3.8, 0, -.2, 3.6, 3, 4.6, "#e0bc80", 1); p.style(""); p.roof("hip", -1.6, 5.4, -.6, 8.2, 6.6, 1.3, "t"); p.roof("hip", 3.8, 3, -.2, 4.2, 5.2, 1, "t"); p.door(-1.6, 2.35, "#7f9aa8", True)
    [(p.box(x, 0, 3.5, 2.2, .1, .6, "#7a6a4a"), [p.blob(x - .9 + j * .36, .35, 3.5, .16, .3, .2, "#8f6fc4", .1, j) for j in range(6)]) for x in (-4.4, 1.6, 4.4)]; p.tree(5.4, 2.6, 3.4, "cypress")
@item("bistro", "shops", 8, 8, ["#7a1f2b", "#2f4f3f", "#2f4f7a"], "Bistro", "Bistro", dict(SH, shelter=True))
def _(p): p.wing(0, 0, -1.2, 7.4, 5.8, 5, "#efe4cc", 2, "tall"); p.box(0, 0, 1.4, 7.4, 2.9, .3, "t"); [p.box(x, .7, 1.58, 1.9, 1.7, .05, "L#ffe0a0") for x in (-2.3, 2.3)]; p.door(0, 1.6, "t+0.12"); p.awning(0, 2.7, 1.5, 7.2, "t", 1.6); p.roof("mansard", 0, 5.8, -1.2, 7.8, 5.4, 2.2, "#5f6d7a"); [p.table(x, 3, "t") for x in (-2.6, 0, 2.6)]
@item("puri_kecil", "tourism", 14, 10, ["#4f5a66", "#5f6d7a"], "Puri Kecil", "Petit Château", V)
def _(p):
    p.wing(0, 0, -1, 10, 6, 6, "#efe4cc", 2, "tall"); p.roof("mansard", 0, 6, -1, 10.4, 6.4, 3, "t"); p.box(0, 0, 2.3, 3.4, 7, 1, "#f4ecd8", True); p.roof("mansard", 0, 7, 2.2, 3.8, 1.6, 1.6, "t")
    for s in (-1, 1): p.cyl(s * 5.2, 0, 1.6, 1.5, 1.45, 7, "#efe4cc", 12, True); p.cyl(s * 5.2, 7, 1.6, 1.8, .05, 3.8, "t", 12); [p.box(s * 5.2, y, 3.08, .6, 1.2, .1, "W#6f8f94") for y in (1.4, 4.4)]
    p.door(0, 2.85, "#7f9aa8", True); p.box(0, 4.2, 2.83, 1.2, 1.6, .05, "W#6f8f94"); p.stairs(0, 3.4, 3.4, 3); [p.tree(x, 4.2, 1.8, "cypress") for x in (-3, 3)]
@item("kolom_morris", "decor", 1.4, 1.4, ["#2f4f3f"], "Kolom Poster Morris", "Morris Column", A)
def _(p): p.cyl(0, 0, 0, .6, .55, .4, "t", 12); p.cyl(0, .4, 0, .5, .5, 1.9, "#e6dcc4", 12); [(p.push(0, 0, 0, a), p.box(0, .6, .49, .55, 1.4, .05, c), p.box(0, 1.3, .52, .34, .34, .03, WH), p.pop()) for a, c in ((0, "#c8402f"), (72, GD), (144, "#2f6fae"), (216, "#e36a8a"), (288, "#3f8f5b"))]; p.cyl(0, 2.3, 0, .66, .66, .15, "t", 12); p.dome(0, 2.45, 0, .5, "t", GD)
@item("kios_koran", "shops", 2.4, 1.8, ["#2f4f3f", "#2f4f7a"], "Kios Koran", "News Kiosk", {"activity": "shop"})
def _(p): p.box(0, 0, 0, 2.1, 2.2, 1.4, "t", True); p.box(0, .9, .72, 1.7, 1, .04, "L#fff0c8"); [p.box(-.65 + i * .32, .95 + j * .42, .75, .24, .34, .02, ("#c8402f", "#2f6fae", GD, "#e36a8a")[(i + j) % 4]) for i in range(5) for j in range(2)]; p.box(0, 2.2, 0, 2.4, .12, 1.8, "t+0.1"); p.dome(0, 2.32, 0, .6, "t", GD)
@item("petanque", "sports", 3.6, 1.8, ["#d9bd8a"], "Lapangan Petanque", "Pétanque Court", {"activity": "sport", "fun": "ball"})
def _(p): p.box(0, 0, 0, 3.5, .06, 1.7, "t"); [p.box(0, 0, z, 3.6, .14, .1, WD) for z in (-.85, .85)]; [p.box(x, 0, 0, .1, .14, 1.7, WD) for x in (-1.75, 1.75)]; p.blob(.9, .11, .1, .06, .06, .06, "#e8742f"); [p.blob(x, .15, z, .11, .11, .11, "#9aa3a8") for x, z in ((.6, .3), (1.1, -.25), (.3, -.1), (1.3, .35))]
@item("kuda_lukis", "decor", 1.2, 1.2, ["#8fc3dc", "#f2c98a"], "Kuda-kuda Lukis", "Artist's Easel", A)
def _(p): p.beam(-.45, 0, .3, 0, 1.9, -.1, .06, WD); p.beam(.45, 0, .3, 0, 1.9, -.1, .06, WD); p.beam(0, 0, -.5, 0, 1.8, -.1, .06, WD); p.push(0, .8, .13, 0, -11); p.box(0, 0, 0, 1, .8, .05, WH); p.box(0, .06, .03, .88, .68, .02, "t"); p.box(0, .06, .042, .88, .26, .02, "#7fae4a"); p.blob(.22, .58, .05, .09, .09, .02, "#f2c230"); p.pop()

# --------------------------------------------------------------- Italy
code = "it"
@item("vila_toscana", "homes", 12, 10, ["#c4633f", "#b0523a"], "Vila Toscana", "Tuscan Villa", VS)
def _(p):
    p.style("it"); p.wing(-1, 0, -1, 8, 5.6, 6, "#e8b87a", 2); p.wing(3.6, 0, -1.4, 3, 7.8, 3, "#e0ac6a", 2, "arch"); p.style(""); p.roof("hip", -1, 5.6, -1, 8.8, 6.8, 1.4, "t"); p.roof("hip", 3.6, 7.8, -1.4, 3.8, 3.8, 1, "t"); p.arcade(-1, 3.3, 7.6, 2.9, 4, "#f0d4a0"); p.roof("shed", -1, 2.9, 2.8, 8, 1.6, .5, "t"); p.door(-1, 2.05, "#5f7f4a", True); [p.tree(x, 3.8, 4, "cypress") for x in (-5.4, 5.2)]
@item("trullo", "homes", 10, 8, ["#8a8478", "#9a9488"], "Trulli Alberobello", "Trulli House", VS)
def _(p):
    for x, z, r in ((-2.6, -.6, 2.1), (1.6, -.8, 2.3), (-.6, 1.4, 1.5)):
        p.cyl(x, 0, z, r, r * .97, 2, WH, 14, True)
        for i in range(5): p.cyl(x, 2 + i * .55, z, (r + .25) * (1 - i * .19), (r + .25) * (1 - i * .19 - .17), .55, "t" if i % 2 else "t+0.06", 14)
        p.blob(x, 4.95, z, .2, .22, .2, WH)
    p.box(-.6, 0, 2.7, 1.5, 2.2, .5, WH); p.roof("front", -.6, 2.2, 2.7, 1.8, .9, .8, "t", WH); p.door(-.6, 2.98, "#5f7f4a"); flowers(p, 2, .4, 2.6, 2, ["#c8402f", "#e36a8a"], 5); p.box(2, 0, 2.6, 2.2, .3, .5, "#c96f45")
@item("rumah_venesia", "homes", 8, 8, ["#c86a4a", "#e0b060", "#d88a8a"], "Rumah Venesia", "Venetian House", V)
def _(p): p.wing(0, 0, -.4, 7, 8.6, 6, "t", 3, "arch"); p.box(0, 3.2, 2.65, 3.4, 2.4, .2, WH); p.arcade(0, 2.8, 3.2, 2.2, 4, WH, 3.4); p.balcony(0, 3.1, 2.6, 3.6, WH); p.roof("hip", 0, 8.6, -.4, 7.6, 6.6, 1, "#c4633f"); p.door(0, 2.65, "#3f5f4a", True); [(p.cyl(s * 3, 0, 3.5, .1, .1, 2.6, "#2f6fae", 7), [p.ring(s * 3, .4 + i * .45, 3.5, .1, .06, WH, 7) for i in range(5)], p.blob(s * 3, 2.7, 3.5, .14, .14, .14, GD)) for s in (-1, 1)]
@item("pizzeria", "shops", 8, 8, ["#c8402f", "#3f8f5b"], "Pizzeria", "Pizzeria", dict(SH, shelter=True))
def _(p): p.wing(0, 0, -1, 7.4, 3.2, 5.4, "#f2d9ae", 1, "arch"); p.shop(0, 1.72, 6, "t"); p.awning(0, 2.5, 1.7, 6.6, "#3f8f5b", 1.3); p.roof("hip", 0, 3.2, -1, 8, 6, 1.5, "#c4633f"); p.push(0, 5, 1.2, 0, 90); p.cyl(0, 0, 0, .9, .9, .14, "#d9a04a", 14); p.cyl(0, .13, 0, .75, .75, .03, "#e8c84a", 14); [p.cyl(math.cos(a) * .42, .15, math.sin(a) * .42, .15, .15, .03, "#c8402f", 8) for a in (0, 1.3, 2.5, 3.8, 5)]; p.pop(); p.table(-2.2, 3, "#c8402f"); p.table(2.2, 3, "#c8402f"); p.dome(3, 3.4, -2.6, .7, "#b0523a", "#b0523a")
@item("loggia", "tourism", 12, 6, ["#c4633f", "#e0c090"], "Loggia", "Loggia", RS)
def _(p): p.box(0, 0, 0, 11.6, .4, 5.4, ST, True); p.arcade(0, 2.3, 11, 4, 4, "#ecd8b0", .4); p.box(0, .4, -2.2, 11, 4, .5, "#ecd8b0", True); p.box(0, 4.4, 0, 11.4, .5, 5.2, "#f4e6c8"); p.roof("hip", 0, 4.9, 0, 11.8, 5.6, 1.1, "t"); [p.box(x, .4, -1.5, 2, .45, .6, WD, True) for x in (-3.4, 0, 3.4)]
@item("gondola_hias", "decor", 3.6, 1, ["#26282e"], "Gondola", "Gondola", A)
def _(p): p.box(0, 0, 0, 3.4, .08, .9, "#5fb0c8"); p.fru(0, .08, 0, 2, .4, 3, .8, .35, "t"); p.beam(1.4, .4, 0, 1.75, 1.15, 0, .12, "t"); p.beam(-1.4, .4, 0, -1.7, .85, 0, .12, "t"); p.box(1.78, .8, 0, .1, .4, .06, "#c9ccd0"); p.box(-.1, .42, 0, .8, .25, .55, "#c8402f"); p.beam(-1, .5, .2, -.6, 1.7, .5, .05, WD)
@item("skuter_hias", "decor", 1.5, .8, ["#8fc8bc", "#c8402f", "#f2e0b0"], "Skuter Klasik", "Classic Scooter", A)
def _(p): p.push(0, 0, 0, 90); p.wheels(.0001, .2, (-.45, .45), .12); p.box(0, .2, 0, .34, .1, .8, "t"); p.blob(0, .48, .35, .22, .25, .34, "t"); p.box(0, .72, .32, .24, .08, .5, "#5a3a2a"); p.box(0, .2, -.42, .4, .7, .08, "t"); p.beam(0, .7, -.45, 0, 1.0, -.38, .08, "t"); p.box(0, 1.0, -.38, .6, .05, .05, K); p.blob(0, .95, -.46, .1, .1, .06, "L#fff3c4"); p.pop()
@item("amfora", "decor", 1.6, .9, ["#c96f45", "#b5794a"], "Amfora", "Amphorae", A)
def _(p):
    for x, s in ((-.4, 1), (.4, .8)): p.cyl(x, 0, 0, .12 * s, .34 * s, .7 * s, "t", 10); p.cyl(x, .7 * s, 0, .34 * s, .1 * s, .4 * s, "t", 10); p.cyl(x, 1.1 * s, 0, .1 * s, .16 * s, .2 * s, "t", 10); [p.beam(x + a * .14 * s, 1.2 * s, 0, x + a * .33 * s, .85 * s, 0, .05, "t-0.1") for a in (-1, 1)]; p.ring(x, .62 * s, 0, .33 * s, .05, K, 10)
@item("pot_lemon", "nature", 1.2, 1.2, ["#c96f45"], "Pohon Lemon Pot", "Potted Lemon Tree", A)
def _(p): p.cyl(0, 0, 0, .3, .42, .5, "t", 10); p.cyl(0, .5, 0, .46, .46, .08, "t+0.08", 10); p.cyl(0, .5, 0, .07, .05, .8, WD, 6); p.blob(0, 1.6, 0, .55, .5, .55, "F#4f8f45", .12, 4); [p.blob(math.cos(a) * .5, 1.5 + math.sin(a * 2.3) * .25, math.sin(a) * .5, .09, .11, .09, "#f2d230") for a in range(8)]

# --------------------------------------------------------------- Switzerland
code = "ch"
@item("chalet", "homes", 10, 10, ["#6a4a38", "#5a4030"], "Chalet", "Chalet", VS)
def _(p):
    w = "#b5783f"; p.box(0, 0, -.4, 7.8, 2.7, 6.6, WH, True); p.box(0, 2.7, -.4, 8.2, 2.8, 7, w, True); p.roof("front", 0, 5.5, -.2, 10, 9.4, 2.7, "t", w)
    for i in range(5): p.box(0, 3.1 + i * .5, 3.12, 8.2, .06, .04, w + "-0.15")
    p.box(0, 2.6, 3.7, 8.6, .16, 1.2, w + "-0.1"); [p.box(-4.1 + i * .41, 2.76, 4.2, .24, .8, .06, w + "+0.1") for i in range(21)]; p.box(0, 3.5, 4.2, 8.5, .1, .12, w + "-0.2"); flowers(p, 0, 3.72, 4.25, 8, ["#d8303f", "#e36a8a", "#f4f1ea"], 16)
    for x in (-2.4, 0, 2.4): p.box(x, 3.7, 3.14, .9, 1.1, .06, "W#8fb3bf"); [p.box(x + s * .62, 3.7, 3.15, .28, 1.1, .06, "#b8322a") for s in (-1, 1)]
    p.box(0, 6.2, 3.14, 1, .9, .06, "W#8fb3bf"); p.door(0, 2.95, "#6a3f24"); [p.box(x, .9, 2.94, 1, 1, .06, "W#8fb3bf") for x in (-2.5, 2.5)]; p.box(2.6, 6.2, -1.6, .8, 2.4, .8, ST)
@item("rumah_engadin", "homes", 8, 8, ["#8a7a6a", "#6a4a38"], "Rumah Engadin", "Engadine House", V)
def _(p):
    p.box(0, 0, -.4, 7, 5.8, 6.2, "#f0dcb4", True); p.roof("front", 0, 5.8, -.4, 8, 7, 2, "t", "#f0dcb4"); p.box(0, 0, 2.72, 2.4, 2.8, .05, "#c98a5a"); p.door(0, 2.77, "#6a3f24", True)
    for x in (-2.2, 0, 2.2):
        for y in ((3.6,) if x == 0 else (1.1, 3.6)): p.face([(x - .8, y - .35, 2.73), (x + .8, y - .35, 2.73), (x + .6, y + 1.2, 2.73), (x - .6, y + 1.2, 2.73)], (x, y, 0), WH); p.box(x, y, 2.75, .7, .9, .04, "W#7f9aa8"); p.box(x, y - .33, 2.76, 1.5, .1, .05, "#c98a5a")
    [(p.push(-3 + i * 1.2, 5.3, 2.74, 0, 0, 45), p.box(0, -.2, 0, .4, .4, .03, "#c98a5a"), p.pop()) for i in range(6)]
@item("rumah_emmental", "homes", 12, 10, ["#8a4a3a", "#6a4a38"], "Rumah Tani Emmental", "Emmental Farmhouse", VS)
def _(p): p.wing(0, 0, 0, 9.6, 3, 6.6, WH, 1); p.style("ch"); p.wing(0, 3, 0, 10, 2.8, 7, "#b5783f", 1, "sash", ()); p.style(""); p.roof("hip", 0, 5.2, 0, 11.8, 9.6, 4.2, "t"); p.door(-1.5, 3.35, "#6a3f24"); p.box(3, 0, 3.35, 2.4, 2.4, .1, "#6a3f24"); [p.box(x, 2.75, 3.7, 1.6, .3, .4, WD) or flowers(p, x, 3.1, 3.7, 1.4, ["#d8303f", "#e36a8a"], 5) for x in (-3.2, 0, 3.2)]; [p.cyl(-4.2 + i * .5, .25 + (i % 2) * .45, 4.4, .22, .22, .01, WD, 7) for i in range(4)]
@item("fonduestube", "shops", 8, 8, ["#b8322a", "#3f6f4a"], "Kedai Fondue", "Fondue Stübli", dict(SH, shelter=True))
def _(p): w = "#a8683a"; p.box(0, 0, -.8, 7, 3, 5.4, w, True); [p.box(0, .4 + i * .5, 1.92, 7, .06, .04, w + "-0.15") for i in range(5)]; p.roof("front", 0, 3, -.6, 8, 7, 2.4, "#6a4a38", w); p.shop(0, 1.93, 5, "t"); p.box(0, 3.3, 2.5, 2.6, .7, .1, "t"); p.box(-.55, 3.55, 2.57, .5, .16, .03, WH); p.box(-.55, 3.38, 2.57, .16, .5, .03, WH); p.cyl(.5, 3.4, 2.62, .2, .28, .3, "#d9a441", 8); p.table(-2, 3, "t"); p.table(2, 3, "t")
@item("pabrik_keju", "industry", 10, 8, ["#6a4a38", "#8a4a3a"], "Rumah Keju Alpen", "Alpine Dairy", V)
def _(p): w = "#b5783f"; p.box(0, 0, -.6, 9, 3.2, 5.6, WH, True); p.box(0, 2, -.6, 9.1, 1.2, 5.7, w); p.roof("gable", 0, 3.2, -.6, 10, 7.4, 2.4, "t", w); p.door(-2.6, 2.25, "#6a3f24", True); p.box(1.8, .9, 2.23, 3.6, 1.6, .05, "L#ffe9b0"); [(p.box(1.8, 1.1 + j * .7, 2.45, 3.4, .08, .5, WD), [p.cyl(.5 + i * .85, 1.18 + j * .7, 2.45, .34, .34, .26, "#f2c84a" if (i + j) % 2 else "#e0a83a", 12) for i in range(4)]) for j in range(2)]; [p.cyl(x, 0, 3.2, .3, .36, .8, "#c9ccd0", 10) for x in (-.4, .4)]
@item("alphorn", "decor", 3.2, .8, ["#c98f5a"], "Alphorn", "Alphorn", dict(A, fun="drum"))
def _(p): p.beam(-1.4, 1.35, 0, 1.0, .3, 0, .12, "t"); p.beam(1.0, .3, 0, 1.35, .28, 0, .2, "t"); p.push(1.35, .28, 0, 0, 0, -50); p.cyl(0, 0, 0, .12, .28, .4, "t", 10); p.pop(); p.beam(-1.0, 0, -.25, -1.0, 1.25, 0, .07, WD); p.beam(-1.0, 0, .25, -1.0, 1.25, 0, .07, WD); p.box(-1.2, 1.27, 0, .16, .1, .1, "#c8402f")
@item("lonceng_sapi", "decor", 2, .6, ["#d9a441", "#8a959c"], "Lonceng Sapi", "Cowbells", DR)
def _(p): [p.box(x, 0, 0, .1, 1.7, .1, WD) for x in (-.9, .9)]; p.box(0, 1.65, 0, 2, .12, .14, WD); [(p.box(x, 1.25, 0, .12 * s, .42, .1, "#8a4a2a"), p.fru(x, 1.3 - .62 * s, 0, .56 * s, .4 * s, .32 * s, .22 * s, .6 * s, "t"), p.blob(x, 1.28 - .64 * s, 0, .07, .08, .07, K), p.box(x, 1.0, .19 * s, .12, .12, .02, "#c8402f")) for x, s in ((-.52, .8), (.05, 1.0), (.6, .75))]
@item("kayu_bakar", "decor", 2, .8, ["#b5783f"], "Tumpukan Kayu Bakar", "Log Pile", {})
def _(p): [(p.push(-.8 + i * .27 + (j % 2) * .13, .14 + j * .24, -.3, 0, 90), p.cyl(0, 0, 0, .13, .13, .6, "#7a4a2a", 7), p.cyl(0, -.01, 0, .1, .1, .62, "t+0.15", 7), p.pop()) for j in range(4) for i in range(7 - j % 2)]; p.roof("shed", 0, 1.15, 0, 2.1, .9, .2, "#6a4a38")
@item("jam_bunga", "nature", 2.4, 2.4, ["#e36a8a", "#f2c230"], "Jam Bunga", "Flower Clock", A)
def _(p): p.push(0, .25, 0, 0, -20); p.cyl(0, 0, 0, 1.15, 1.1, .16, "F#5f9f4a", 16); [p.blob(math.cos(a) * .92, .2, math.sin(a) * .92, .13, .1, .13, "t" if i % 3 else WH) for i, a in enumerate([math.tau * i / 12 for i in range(12)])]; p.beam(0, .24, 0, .45, .24, -.35, .07, K); p.beam(0, .24, 0, -.1, .24, -.75, .05, K); p.pop(); p.box(0, 0, 0, 1.9, .25, 1.8, ST)

# --------------------------------------------------------------- United States
code = "us"
@item("craftsman", "homes", 10, 8, ["#5a5f4a", "#6a4a3a"], "Rumah Craftsman", "Craftsman Bungalow", VS)
def _(p): p.wing(0, 0, -1, 8.6, 3.2, 5.6, "#8fa89a", 1); p.roof("gable", 0, 3.2, -.4, 9.8, 7.8, 2.6, "t", "#8fa89a"); p.box(0, 0, 2.7, 8.6, .4, 1.8, ST, True); [p.fru(x, .4, 3.3, .9, .7, .5, .5, 2.7, "#a8604a" if abs(x) > 3 else WH) for x in (-3.8, -1.3, 1.3, 3.8)]; p.box(0, 4.0, 1.5, 3, 1.3, 1.6, "#8fa89a"); [p.box(x, 4.3, 2.33, .7, .8, .04, "W#7f9aa8") for x in (-.8, 0, .8)]; p.roof("front", 0, 5.3, 1.3, 3.8, 2.4, 1, "t", "#8fa89a"); p.door(0, 1.85, "#a8402f", False, .4); p.stairs(0, 3.9, 1.6, 2)
@item("brownstone", "homes", 6, 10, ["#8a4a3a", "#a8604a", "#7a5a4a"], "Brownstone", "Brownstone", VS)
def _(p):
    p.wing(0, 0, -.8, 5.4, 10.4, 7.6, "t", 3, "tall"); p.box(0, 10.4, 2.9, 5.7, .6, .6, "t-0.2"); [p.box(-2.4 + i * .8, 10.0, 3.0, .2, .5, .4, "t-0.25") for i in range(7)]; [p.box(-1.4, i * .28, 4.7 - i * .3, 1.5, .28, .32, "t+0.1", True) for i in range(5)]; p.door(-1.4, 3.06, "#3a2c24", False, 1.4); p.box(-1.4, 3.6, 3.2, 1.7, .25, .5, "t+0.12")
    p.cyl(1.7, 10.5, -2.4, .9, .9, 1.6, "#9a6a3f", 12); p.cyl(1.7, 12.1, -2.4, 1.0, .05, .7, "#5a5f66", 12); [p.beam(1.7 + a * .6, 10.3, -2.4 + b * .6, 1.7 + a * .6, 10.7, -2.4 + b * .6, .12, K) for a in (-1, 1) for b in (-1, 1)]
@item("rumah_ranch", "homes", 14, 8, ["#6a6f76", "#8a5a4a"], "Rumah Ranch", "Ranch House", VS)
def _(p): p.style("us"); p.wing(-2, 0, -.8, 8.6, 3, 5.6, "#e8dcc4", 1); p.style(""); p.box(4.6, 0, -.4, 4.4, 3, 6.4, "#b8604a", True); p.roof("gable", -2, 3, -.8, 9.4, 6.8, 1.6, "t", "#e8dcc4"); p.roof("front", 4.6, 3, -.4, 5, 7, 1.7, "t", "#b8604a"); p.box(4.6, 0, 2.83, 3.4, 2.4, .06, WH); [p.box(4.6, .5 + i * .5, 2.87, 3.3, .05, .03, ST) for i in range(4)]; p.door(-2, 2.05, "#2f4f7a"); p.box(4.6, .02, 3.5, 3.4, .04, 1, "#a9a59b"); p.beam(-6.2, 0, 3.4, -6.2, 1, 3.4, .09, WD); p.box(-6.2, 1, 3.4, .3, .3, .5, "#2f6fae")
@item("diner", "shops", 12, 6, ["#c8402f", "#3f8f9a"], "Diner", "Diner", dict(SH, shelter=True))
def _(p): p.box(0, 0, -.3, 11, 3, 4.4, "#d3d8da", True); p.box(0, .9, -.3, 11.05, 1.3, 4.45, "W#8fc3cc"); [p.box(-5.4 + i * 1.35, .9, -.3, .12, 1.3, 4.5, "#d3d8da") for i in range(9)]; [p.box(0, y, -.3, 11.1, .16, 4.5, "t") for y in (.6, 2.35)]; p.box(0, 3, -.3, 11.4, .25, 4.8, "t"); p.door(0, 1.95, "t"); p.box(0, 3.25, 1.6, 5, 1.1, .25, "L#ff7a5a"); p.box(0, 3.4, 1.75, 4.4, .8, .06, WH); p.icon("cup", 0, 3.8, 1.8, .34, "#c8402f"); [p.table(x, 2.5, "t") for x in (-4, 4)]
@item("lumbung_merah", "industry", 10, 10, ["#a8322a", "#8a4a3a"], "Lumbung Merah", "Red Barn", {})
def _(p): p.box(0, 0, 0, 7.6, 3.4, 9, "t", True); p.roof("barn", 0, 3.4, 0, 8.4, 9.6, 3.8, "#6a6f76", "t"); p.box(0, 0, 4.53, 3.2, 2.8, .08, WH); p.box(0, .1, 4.57, 2.9, 2.6, .06, "t"); p.beam(-1.4, .15, 4.63, 1.4, 2.65, 4.63, .13, WH); p.beam(1.4, .15, 4.63, -1.4, 2.65, 4.63, .13, WH); p.box(0, 4.3, 4.3, 1.3, 1.3, .5, WH); p.box(0, 4.4, 4.53, 1.0, 1.1, .06, "#5a3a2a"); 
@item("ring_basket", "sports", 1.6, 1.4, ["#e8742f"], "Ring Basket", "Basketball Hoop", {"activity": "sport", "fun": "ball"})
def _(p): p.box(0, 0, -.4, .9, .25, .5, K); p.cyl(0, .2, -.4, .08, .07, 2.9, "#5a5f66", 7); p.beam(0, 3, -.4, 0, 3, 0, .08, "#5a5f66"); p.box(0, 2.6, .05, 1.4, .95, .06, WH); p.box(0, 2.75, .09, .5, .4, .02, "t"); p.ring(0, 2.7, .38, .24, .05, "t", 10); [p.beam(math.cos(a) * .23, 2.68, .38 + math.sin(a) * .23, math.cos(a + .4) * .14, 2.3, .38 + math.sin(a + .4) * .14, .02, WH) for a in range(6)]
@item("jukebox", "decor", 1.1, .8, ["#c8402f", "#7a4fa0"], "Jukebox", "Jukebox", dict(A, fun="drum"))
def _(p): p.box(0, 0, 0, 1, 1.1, .6, "t"); p.push(0, 1.1, -.3, 0, 90); p.cyl(0, 0, 0, .5, .5, .6, "t", 16); p.pop(); [p.beam(math.cos(math.pi * i / 8) * .42, 1.1 + math.sin(math.pi * i / 8) * .42, .32, math.cos(math.pi * (i + 1) / 8) * .42, 1.1 + math.sin(math.pi * (i + 1) / 8) * .42, .32, .1, ("L#ffd050", "L#50e0d0", "L#ff80a0")[i % 3]) for i in range(8)]; p.box(0, .85, .31, .7, .3, .03, "L#fff0c0"); [p.box(-.3 + i * .15, .15, .31, .08, .55, .03, GD) for i in range(5)]
@item("kebun_labu", "nature", 2.4, 1.6, ["#e8742f"], "Kebun Labu", "Pumpkin Patch", A)
def _(p): p.blob(0, .04, 0, 1.15, .1, .75, "#7a5a3a"); r = random.Random(4); [(p.blob(x, .18 + s * .2, z, .3 * s + .1, .24 * s + .06, .3 * s + .1, "t" if i % 2 else "t+0.08", .06, i), p.cyl(x, .34 + s * .38, z, .05, .03, .14, "#5f7f3a", 5)) for i, (x, z, s) in enumerate(((-.7, -.2, 1), (.1, .25, .8), (.7, -.25, 1.1), (-.3, .5, .5), (.75, .45, .6)))]; [p.blob(r.uniform(-1, 1), .16, r.uniform(-.6, .6), .2, .08, .16, "F#5f8f45", .1, i) for i in range(7)]
@item("jemuran_bintang", "decor", 2.6, .5, ["#2f4f7a"], "Untaian Bendera Kecil", "Star Bunting", A)
def _(p): [p.cyl(x, 0, 0, .05, .05, 2.4, WH, 6) for x in (-1.2, 1.2)]; [(p.beam(-1.2 + i * .4, 2.3 - math.sin(math.pi * i / 6) * .35, 0, -.8 + i * .4, 2.3 - math.sin(math.pi * (i + 1) / 6) * .35, 0, .03, K), p.sheet([(-1.15 + i * .4, 2.28 - math.sin(math.pi * (i + .5) / 6) * .35, 0), (-.85 + i * .4, 2.28 - math.sin(math.pi * (i + .5) / 6) * .35, 0), (-1.0 + i * .4, 1.85 - math.sin(math.pi * (i + .5) / 6) * .35, 0)], ("#c8402f", WH, "t")[i % 3])) for i in range(6)]

# --------------------------------------------------------------- Canada
code = "ca"
def logs(p, x, z, w, d, h, c):
    n = int(h / .36)
    for i in range(n): p.box(x, i * .36, z, w + (.5 if i % 2 else .06), .34, d + (.06 if i % 2 else .5), c if i % 2 else c + "-0.08")
    p.solid(x, 0, z, w, h, d)
@item("kabin_kayu", "homes", 8, 8, ["#3f6a5a", "#4a5560"], "Kabin Kayu", "Log Cabin", VS)
def _(p): logs(p, 0, -.6, 6.6, 5, 2.9, "#a8743f"); p.roof("gable", 0, 2.9, 0, 7.8, 7.6, 2.6, "t", "#a8743f"); p.box(0, 0, 2.8, 6.8, .25, 1.6, WD, True); posts(p, [(-3.1, 3.4), (-1.1, 3.4), (1.1, 3.4), (3.1, 3.4)], .25, 2.8, "#a8743f"); p.door(0, 2.2, "#a8322a", False, .2); [p.box(x, 1.1, 2.2, 1.1, 1, .08, WH) or p.box(x, 1.18, 2.25, .94, .84, .05, "W#8fb3bf") for x in (-2.1, 2.1)]; p.box(2.4, 1, -2.6, 1.1, 5.4, 1, "#8f8a80")
@item("rumah_pesisir_ca", "homes", 12, 8, ["#c8402f", "#2f6fae", "#f2c230"], "Deret Warna Pesisir", "Jellybean Row", VS)
def _(p):
    for i, c in enumerate(("t", "#f2c230", "#3f8f7a")): x = -3.9 + i * 3.9; p.wing(x, 0, -.8, 3.8, 6 + (i % 2) * .5, 5.8, c, 2, "sash"); p.box(x, 6 + (i % 2) * .5, 2.0, 4, .35, .5, WH); p.roof("shed", x, 6 + (i % 2) * .5, -.8, 3.9, 6, .5, "#4a5560", c); p.door(x - .9, 2.15, WH); [p.box(x + s * 1.85, 0, 2.12, .16, 6, .05, WH) for s in (-1, 1)]; p.box(x - .9, 0, 2.7, 1.4, .3, 1, WD, True)
@item("rumah_victoria", "homes", 8, 8, ["#4a5560", "#7a4030"], "Rumah Victoria", "Victorian House", VS)
def _(p): p.style("ca"); p.wing(-.6, 0, -.6, 5.6, 5.8, 6, "#b8604a", 2); p.roof("gable", -.6, 5.8, -.6, 6.4, 6.8, 2.4, "t", "#b8604a"); p.style(""); p.cyl(2.5, 0, 1.6, 1.4, 1.4, 6.6, "#b8604a", 8, True); p.cyl(2.5, 6.6, 1.6, 1.75, .05, 3, "t", 8); [p.box(2.5 + math.sin(a) * 1.3, y, 1.6 + math.cos(a) * 1.3, .7, 1.2, .4, "W#8fb3bf") for a in (0, .8, -.8) for y in (1.1, 4)]; p.box(-1.6, 0, 3, 3.8, .3, 1.4, WD, True); posts(p, [(-3.3, 3.5), (.1, 3.5)], .3, 2.4, WH, .09); p.roof("shed", -1.6, 2.7, 3, 4, 1.5, .5, "t"); p.door(-1.6, 2.45, "#3f6a5a", False, .3)
@item("pondok_maple", "shops", 8, 8, ["#7a4030", "#3f6a5a"], "Pondok Sirup Maple", "Sugar Shack", dict(SH, shelter=True))
def _(p): logs(p, 0, -1, 6.6, 4.6, 2.9, "#9a6a3f"); p.roof("gable", 0, 2.9, -.6, 7.8, 6.6, 2.2, "t", "#9a6a3f"); p.box(0, 4.6, -.6, 2, 1.2, 1.4, "#9a6a3f"); p.roof("gable", 0, 5.8, -.6, 2.6, 2, .7, "t", "#9a6a3f"); p.shop(0, 1.6, 4.4, "#c8402f"); [p.cyl(-2.8 + i * .6, 0, 3, .22, .26, .5, "#c9ccd0", 10) for i in range(3)]; p.table(1.8, 3, "#c8402f"); p.tree(-3.2, 2.6, 0.01, "maple") if False else None
@item("rink_hoki", "sports", 16, 10, ["#c8402f", "#2f6fae"], "Gelanggang Es Hoki", "Ice Hockey Rink", {"activity": "sport", "fun": "ball"})
def _(p):
    p.box(0, 0, 0, 15.4, .1, 9.4, "#e6f2f6"); [p.box(x, .1, 0, .16, .01, 9, c) for x, c in ((0, "#c8402f"), (-2.6, "#2f6fae"), (2.6, "#2f6fae"), (-6, "#c8402f"), (6, "#c8402f"))]; [p.cyl(x, .1, z, 1, 1, .012, "#c8402f", 16) or p.cyl(x, .1, z, .9, .9, .016, "#e6f2f6", 16) for x in (-4.3, 4.3) for z in (-2.4, 2.4)]
    [p.box(0, 0, z, 15.4, .9, .16, WH, True) or p.box(0, .9, z, 15.4, .1, .2, "t") for z in (-4.7, )]; [p.box(s * 4.7, 0, 4.7, 6, .9, .16, WH, True) or p.box(s * 4.7, .9, 4.7, 6, .1, .2, "t") for s in (-1, 1)]; [p.box(x, 0, 0, .16, .9, 9.4, WH, True) for x in (-7.7, 7.7)]
    for s in (-1, 1): [p.beam(s * 6.2, .1, z, s * 6.2, 1.2, z, .08, "#c8402f") for z in (-.8, .8)]; p.beam(s * 6.2, 1.2, -.8, s * 6.2, 1.2, .8, .08, "#c8402f"); p.sheet([(s * 6.2, 1.2, -.8), (s * 6.2, 1.2, .8), (s * 6.8, .1, .8), (s * 6.8, .1, -.8)], WH)
@item("kano", "decor", 3, 1, ["#c8402f", "#3f6a5a"], "Kano", "Canoe", A)
def _(p): [p.beam(x, 0, -.35, x, .5, 0, .08, WD) or p.beam(x, 0, .35, x, .5, 0, .08, WD) for x in (-.9, .9)]; p.fru(0, .45, 0, 1.6, .3, 2.6, .75, .4, "t"); [p.beam(s * 1.2, .7, 0, s * 1.45, 1.0, 0, .14, "t") for s in (-1, 1)]; p.box(0, .84, 0, 2.3, .03, .5, WD); p.beam(-.8, .95, .1, .9, .95, -.1, .05, "#d9b86a"); p.box(1.0, .92, -.1, .4, .05, .16, "#d9b86a")
@item("patung_rusa", "decor", 2, 1.2, ["#7a4a2a"], "Patung Moose", "Moose Statue", A)
def _(p):
    p.box(0, 0, 0, 1.8, .2, .9, ST); p.blob(-.1, 1.15, 0, .7, .4, .32, "t"); p.blob(.35, 1.35, 0, .32, .34, .26, "t"); p.beam(.5, 1.4, 0, .9, 1.7, 0, .28, "t"); p.blob(1.0, 1.65, 0, .3, .18, .16, "t+0.05"); [p.beam(x, .2, z, x, .95, z, .13, "t-0.1") for x in (-.5, .3) for z in (-.17, .17)]
    for s in (-1, 1): p.beam(.8, 1.85, s * .1, .7, 2.05, s * .4, .08, "#d9c09a"); p.sheet([(.7, 2.0, s * .35), (.45, 2.35, s * .55), (.6, 2.3, s * .85), (.95, 2.3, s * .85), (1.0, 2.1, s * .5)], "#d9c09a"); p.blob(.98, 1.75, s * .14, .04, .04, .03, K)
@item("api_unggun", "decor", 1.8, 1.8, ["#8a8f94"], "Api Unggun", "Campfire", dict(PIC, light=[0, 0, .8]))
def _(p): [p.blob(math.cos(a) * .6, .1, math.sin(a) * .6, .18, .14, .18, "t", .1, i) for i, a in enumerate([math.tau * i / 9 for i in range(9)])]; [p.beam(math.cos(a) * .4, .08, math.sin(a) * .4, 0, .45, 0, .12, WD) for a in (0, 1.25, 2.5, 3.8, 5)]; p.blob(0, .45, 0, .24, .4, .24, "L#ff8a30", .2, 2); p.blob(.05, .6, 0, .13, .35, .13, "L#ffd860", .2, 3)
@item("ember_sirup", "decor", 1.6, .9, ["#c8402f"], "Sirup Maple", "Maple Syrup Stand", A)
def _(p): p.box(0, 0, 0, 1.5, .7, .7, WD); [p.cyl(-.5 + i * .33, .7, .05, .11, .11, .3, "L#c8702a", 8) or p.cyl(-.5 + i * .33, 1.0, .05, .05, .05, .12, WH, 7) for i in range(4)]; p.box(0, .15, .37, 1, .4, .03, WH); p.icon("maple", 0, .35, .4, .16)

# --------------------------------------------------------------- Mexico
code = "mx"
@item("hacienda", "homes", 14, 12, ["#e8a04a", "#d86a5a"], "Hacienda", "Hacienda", VS)
def _(p): p.wing(0, 0, -4, 13, 3.6, 3.4, "t", 1, "arch"); [p.wing(s * 5, 0, 1.2, 3, 3.4, 7, "t", 1, "arch") for s in (-1, 1)]; p.roof("hip", 0, 3.6, -4, 13.6, 4, 1.2, "#c4633f"); [p.roof("hip", s * 5, 3.4, 1.2, 3.6, 7.6, 1.1, "#c4633f") for s in (-1, 1)]; p.arcade(0, -1.7, 6.8, 2.9, 3, WH); p.box(0, 2.9, -1.9, 7, .3, 1, WH); p.box(0, 0, 4.8, 7, 2, .3, "t", True); p.box(0, 0, 4.8, 2.4, 3.2, .5, WH); p.box(0, 3.2, 4.8, 1.2, 1.2, .5, WH); p.blob(0, 3.7, 4.8, .3, .3, .3, GD); p.door(0, 5.07, "#6b3f24", True); p.cyl(0, 0, 1.4, 1.1, 1, .5, "#2f7f8a", 8, True); p.cyl(0, .45, 1.4, .85, .85, .1, "#6fc8d8", 8)
@item("rumah_guanajuato", "homes", 8, 8, ["#e36a8a", "#3fa0a8", "#f2b63a", "#7a5fc0"], "Rumah Warna-warni", "Colourful Colonial House", VS)
def _(p): p.wing(-1.7, 0, -.6, 3.8, 6.4, 6, "t", 2, "tall"); p.wing(2, 0, -.8, 3.4, 5.4, 5.6, "t+0.22", 2, "tall"); p.roof("rim", -1.7, 6.4, -.6, 3.8, 6, .5, WH); p.roof("rim", 2, 5.4, -.8, 3.4, 5.6, .5, WH); p.door(-1.7, 2.45, "#6b3f24"); p.door(2, 2.05, "#2f7f8a"); p.balcony(-1.7, 3.2, 2.4, 2.4, K); p.balcony(2, 2.8, 2, 2, K); [p.box(-3.2 + i * 1.6, 0, 3, .5, .35, .4, "#c96f45") or p.blob(-3.2 + i * 1.6, .55, 3, .3, .26, .26, ("F#5f9f4a", "#e36a8a")[i % 2], .1, i) for i in range(5)]
@item("palapa", "homes", 8, 8, ["#c9a860", "#b8935a"], "Rumah Palapa", "Palapa House", VS)
def _(p): p.box(0, 0, 0, 7, .3, 6.4, "#d9c49a", True); p.box(0, .3, -1, 5.2, 2.3, 3.6, WH, True); posts(p, corners(3, 2.7), .3, 2.3, WD, .13); p.roof("hip", 0, 2.4, 0, 8, 7.4, 3, "t"); p.door(0, .85, "#2f7f8a", False, .3); [p.box(x, 1.1, .83, .9, .9, .05, "W#7fb0b0") for x in (-1.7, 1.7)]; p.beam(-3, 1.5, 2.6, -1, 1.0, 2.5, .3, "#c8402f"); p.beam(-1, 1.0, 2.5, 1, 1.5, 2.6, .3, "#f2c230")
@item("taqueria", "shops", 6, 6, ["#c8402f", "#3f8f5b", "#e36a8a"], "Taqueria", "Taquería", SH)
def _(p): p.box(0, 0, -.8, 5.4, 3.2, 4, "#f2b63a", True); p.shop(0, 1.23, 4.6, "t"); p.awning(0, 2.5, 1.2, 5.2, "t"); p.roof("rim", 0, 3.2, -.8, 5.4, 4, .5, "#2f7f8a"); p.push(0, 4.5, .8); p.push(0, 0, 0, 0, 90); p.cyl(0, -.12, 0, .7, .7, .24, "#e8c060", 14); p.pop(); p.box(0, .35, 0, 1.5, .5, .5, "#f2b63a") if False else None; [p.blob(-.45 + i * .3, .42, .05, .18, .16, .2, ("#5f9f4a", "#c8402f", "#8a4a2a", "#5f9f4a")[i]) for i in range(4)]; p.pop(); p.table(-1.4, 2.4, "#2f7f8a"); p.table(1.4, 2.4, "#e36a8a")
@item("mercado", "shops", 14, 10, ["#c8402f", "#2f7f8a"], "Mercado", "Mercado", {"activity": "market", "shelter": True, "light": [0, 3, 3]})
def _(p): p.box(0, 0, -3.4, 13.4, 4.6, 2.6, "#e8a04a", True); p.arcade(0, 4.2, 13.4, 3.6, 5, "#e8a04a"); p.box(0, 3.6, .8, 13.4, .3, 7, "#f2d9ae"); p.roof("rim", 0, 3.9, .8, 13.4, 7, .5, "t"); [(p.box(-4.8 + i * 3.2, 0, z, 2.4, .8, 1.2, ("#2f7f8a", "#e36a8a", "#3f8f5b")[(i + j) % 3], True), flowers(p, -4.8 + i * 3.2, .95, z, 2.1, ["#c8402f", "#7fae4a", "#f2c230", "#e8742f"], 7, i + j)) for i in range(4) for j, z in enumerate((-.6, 2.2))]; [p.sheet([(-6 + i * 1.0, 3.5, 4.35), (-5.1 + i * 1.0, 3.5, 4.35), (-5.1 + i * 1.0, 2.9, 4.35), (-6 + i * 1.0, 2.9, 4.35)], ("#e36a8a", "#2f7f8a", "#f2c230", "#7a4fa0")[i % 4]) for i in range(12)]
@item("papel_picado", "decor", 3, .4, ["#e36a8a"], "Papel Picado", "Papel Picado", dict(A, layer="overhead"))
def _(p): [p.cyl(x, 0, 0, .06, .05, 3, WD, 6, True) for x in (-1.4, 1.4)]; p.beam(-1.4, 2.9, 0, 1.4, 2.9, 0, .03, K); [(p.box(-1.12 + i * .45, 2.4, 0, .4, .48, .02, ("t", "#2f7f8a", "#f2c230", "#3f8f5b", "#7a4fa0", "#e8742f")[i]), p.box(-1.12 + i * .45, 2.6, .012, .14, .14, .02, WH)) for i in range(6)]
@item("pinata", "decor", 1.8, 1.2, ["#e36a8a", "#2f8f9a"], "Piñata Bintang", "Star Piñata", A)
def _(p): p.beam(-.7, 0, 0, -.7, 2.6, 0, .09, WD); p.beam(-.7, 2.55, 0, .1, 2.55, 0, .08, WD); p.beam(.1, 2.55, 0, .1, 2.0, 0, .03, K); p.blob(.1, 1.5, 0, .32, .32, .32, "t"); [(p.push(.1, 1.5, 0, 0, 0, i * 60), p.cyl(0, .26, 0, .17, .02, .45, ("#f2c230", "#3f8f5b", "#c8402f", "#2f6fae", "#e8742f", "#7a4fa0")[i], 8), p.pop()) for i in range(6)]
@item("kebun_kaktus", "nature", 2.4, 1.4, ["#4f8f5a", "#5f9f5a"], "Kebun Kaktus", "Cactus Garden", A)
def _(p): p.blob(0, .05, 0, 1.15, .14, .65, "#d9bd8a"); p.cyl(-.6, .1, 0, .2, .17, 1.6, "t", 9); p.blob(-.6, 1.7, 0, .17, .16, .17, "t"); p.beam(-.6, .9, 0, -1.0, .95, 0, .18, "t"); p.beam(-1.0, .9, 0, -1.0, 1.4, 0, .18, "t"); p.beam(-.6, 1.15, 0, -.25, 1.15, 0, .16, "t"); p.beam(-.25, 1.1, 0, -.25, 1.5, 0, .16, "t"); p.blob(.3, .36, .2, .32, .3, .32, "t+0.05"); p.blob(.3, .68, .2, .09, .08, .09, "#e36a8a"); [p.push(.85 + dx, .1 + y, -.1, r) or p.blob(0, .24, 0, .22, .28, .08, "t+0.08") or p.pop() for dx, y, r in ((0, 0, 0), (-.15, .42, 20), (.18, .4, -25))]
@item("guci_talavera", "decor", 1.4, .8, ["#2f5fa8"], "Guci Talavera", "Talavera Pots", A)
def _(p): [(p.cyl(x, 0, 0, .2 * s, .34 * s, .5 * s, WH, 12), p.cyl(x, .5 * s, 0, .34 * s, .22 * s, .3 * s, WH, 12), p.cyl(x, .8 * s, 0, .26 * s, .26 * s, .06, "t", 12), p.ring(x, .5 * s, 0, .34 * s, .07, "t", 12), [p.blob(x + math.cos(a) * .3 * s, .32 * s, math.sin(a) * .3 * s, .07, .07, .07, GD) for a in range(6)], p.blob(x, 1.0 * s, 0, .3 * s, .22 * s, .3 * s, "F#5f9f4a", .15, 3)) for x, s in ((-.32, 1), (.36, .75))]

# --------------------------------------------------------------- Brazil
code = "br"
@item("casa_colonial", "homes", 8, 8, ["#c9683f", "#a8583a"], "Rumah Kolonial Paraty", "Paraty Colonial House", VS)
def _(p): p.wing(0, 0, -.6, 7.2, 3.6, 6, WH, 1, "none"); p.roof("hip", 0, 3.6, -.6, 8, 6.9, 1.7, "t"); [p.box(x, h0, 2.43, 1.3, h, .06, "#f2c230") or p.box(x, h0 + .05, 2.47, 1.05, h - .2, .06, c) for x, h0, h, c in ((-2.4, 1, 1.7, "#2f6fae"), (0, 0, 2.7, "#2f6fae"), (2.4, 1, 1.7, "#2f6fae"))]; p.box(0, 0, 2.42, 7.2, .5, .05, "#d9b86a"); [p.pane(s, 0, 0, -.6, 3.6, 3, u, 1, 1.1, 1.5, "W#6f8f94", .04) for s in (1, 3) for u in (-1.4, 1.4)]
@item("sobrado", "homes", 6, 8, ["#e8889a", "#8fc8bc", "#f2cf7a", "#a9c1de"], "Sobrado Bahia", "Bahia Sobrado", V)
def _(p): p.wing(0, 0, -.6, 5.4, 6.6, 6, "t", 2, "none"); p.roof("hip", 0, 6.6, -.6, 6, 6.6, 1.2, "#c9683f"); [p.box(x, 3.5, 2.43, 1.0, 2.2, .05, WH) or p.box(x, 3.6, 2.46, .8, 1.9, .05, "#3f7f6a") for x in (-1.7, 0, 1.7)]; [p.box(x, 0, 2.43, 1.2, 2.5, .05, WH) or p.box(x, 0, 2.46, .95, 2.3, .05, c) for x, c in ((-1.6, "#3f7f6a"), (1.6, "#3f7f6a"))]; p.box(0, .9, 2.43, 1.1, 1.4, .05, WH); p.box(0, 1, 2.46, .9, 1.2, .05, "W#6f8f94"); p.balcony(0, 3.3, 2.4, 5, K); p.box(0, 6.3, 2.5, 5.6, .3, .2, WH); [p.box(s * 2.6, 0, 2.45, .24, 6.4, .06, WH) for s in (-1, 1)]
@item("palafita", "homes", 8, 8, ["#8a5a36", "#5f7f6a"], "Rumah Panggung Sungai", "River Stilt House", VS)
def _(p): p.box(0, 0, 0, 7.6, .06, 7.6, "#6fa8a0"); posts(p, [(x, z) for x in (-3, 0, 3) for z in (-2.8, 0, 2.8)], 0, 2, WD); p.box(0, 2, 0, 7, .2, 6.6, "#a8743f", True); p.wing(0, 2.2, -.8, 5.8, 2.6, 4.2, "#3f9fb0", 1, "sash", ()); p.roof("gable", 0, 4.8, -.2, 7.4, 6.8, 1.7, "t", "#3f9fb0"); p.push(0, 2.2, 0); fence(p, -3.4, 3.2, -.8, 3.2, WH, .8); fence(p, .8, 3.2, 3.4, 3.2, WH, .8); p.pop(); [p.box(0, i * .3, 3.95 - i * .13, 1.3, .12, .3, WD, True) for i in range(7)]; p.fru(-2.4, .06, 3, .5, 1.4, .8, 1.8, .3, "#c8402f")
@item("lanchonete", "shops", 6, 6, ["#f2c230", "#3f9f5a"], "Lanchonete", "Juice Bar", SH)
def _(p): p.box(0, 0, -.8, 5.4, 3.2, 4, "#3f9f5a", True); p.shop(0, 1.23, 4.6, "t"); p.awning(0, 2.5, 1.2, 5.2, "t"); p.roof("rim", 0, 3.2, -.8, 5.4, 4, .5, WH); p.blob(-.9, 4.4, .6, .55, .55, .55, "#f28a2f"); p.blob(.3, 4.3, .7, .42, .5, .42, "#7a3f8a"); p.cyl(1.2, 3.7, .6, .28, .4, 1, "L#ffd850", 10); p.beam(1.3, 4.5, .6, 1.5, 5.3, .6, .07, "#c8402f"); p.table(-1.4, 2.4, "#2f6fae"); p.table(1.4, 2.4, "#2f6fae")
@item("coreto", "tourism", 6, 6, ["#c9683f", "#3f7f6a"], "Coreto", "Bandstand", dict(RS, light=[0, 0, 2.8]))
def _(p): p.cyl(0, 0, 0, 2.7, 2.7, .7, WH, 8, True); [p.cyl(math.cos(a) * 2.3, .7, math.sin(a) * 2.3, .09, .08, 2.6, "#3f7f6a", 7, True) for a in [math.tau * (i + .5) / 8 for i in range(8)]]; p.cyl(0, 3.3, 0, 2.9, .5, 1.5, "t", 8); p.cyl(0, 4.8, 0, .5, .05, .8, "t", 8); p.stairs(0, 2.9, 1.6, 3); [p.ring(0, y, 0, 2.3, .06, "#3f7f6a", 8, "y", math.pi / 8 + math.pi * .5 + .4, math.pi / 8 + math.pi * 2.5 - .4) for y in (1.1, 1.5)]
@item("surdo", "decor", 1.8, 1.1, ["#2f6fae", "#c8402f", "#3f9f5a"], "Drum Samba", "Samba Drums", DR)
def _(p): [(p.cyl(x, 0, z, r, r, h, c, 14), p.cyl(x, h, z, r * .95, r * .95, .03, "#f6f0e0", 14), p.ring(x, h, z, r, .05, "#c9ccd0", 14), p.ring(x, .05, z, r, .05, "#c9ccd0", 14)) for x, z, r, h, c in ((-.45, 0, .42, .85, "t"), (.35, -.12, .3, .65, "#f2c230"), (.55, .32, .2, .4, "t+0.1"))]
@item("papan_selancar", "decor", 2, .8, ["#f2c230", "#e36a8a"], "Rak Papan Selancar", "Surfboard Rack", A)
def _(p): p.box(0, 0, 0, 1.9, .12, .6, WD); p.box(0, 1, -.1, 1.9, .1, .1, WD); [p.box(x, 0, -.1, .1, 1.1, .1, WD) for x in (-.9, .9)]; [(p.push(x, .1, .05, 0, -6), p.blob(0, 1.1, 0, .24, 1.1, .05, c), p.box(0, .3, .045, .05, 1.6, .02, WH), p.pop()) for x, c in ((-.6, "t"), (0, "#3f9fb0"), (.6, "#c8402f"))]
@item("tenggeran_tukan", "decor", 1.3, .9, ["#1f2126"], "Tenggeran Tukan", "Toucan Perch", A)
def _(p): p.cyl(0, 0, 0, .3, .2, .15, WD, 8); p.cyl(0, 0, 0, .08, .06, 1.3, WD, 7); p.beam(-.5, 1.3, 0, .5, 1.35, 0, .09, WD); [(p.blob(x, 1.68, 0, .17, .26, .19, "t"), p.blob(x, 1.75, .1, .13, .16, .12, WH), p.blob(x, 1.98, .02, .15, .15, .15, "t"), p.beam(x, 1.98, .12, x, 1.9, .5, .13, "#f28a2f"), [p.blob(x + s * .1, 2.02, .1, .035, .04, .03, "#5fb0e8") for s in (-1, 1)], p.beam(x, 1.5, -.1, x, 1.2, -.25, .1, "t")) for x in (-.28, .28)]
@item("vitoria_regia", "nature", 2.6, 2.2, ["#5f9f4a"], "Kolam Teratai Raksasa", "Giant Lily Pond", A)
def _(p): p.cyl(0, 0, 0, 1.2, 1.2, .1, ST, 14); p.cyl(0, .08, 0, 1.08, 1.08, .06, "#4f9fb0", 14); [p.cyl(x, .14, z, r, r * 1.05, .07, "t", 12) or p.cyl(x, .17, z, r * .9, r * .9, .05, "t+0.1", 12) for x, z, r in ((-.45, -.2, .42), (.4, .3, .38), (.45, -.5, .3))]; [p.sheet([(-.1, .16, .6), (-.1 + math.cos(a) * .22, .36, .6 + math.sin(a) * .22), (-.1 + math.cos(a + .7) * .1, .18, .6 + math.sin(a + .7) * .1)], "#f2a8c0") for a in [math.tau * i / 8 for i in range(8)]]

# --------------------------------------------------------------- Argentina
code = "ar"
@item("conventillo", "homes", 10, 8, ["#2f6fae", "#c8402f", "#3f9f5a"], "Rumah La Boca", "La Boca House", VS)
def _(p):
    for i, (x, w, h, c) in enumerate(((-3.2, 3, 6, "t"), (0, 3.2, 5.6, "#f2c230"), (3.2, 3, 6.2, "#c8402f"))):
        p.box(x, 0, -.8, w, h, 5.6, c, True); [p.box(x - w / 2 + .15 + j * .3, .1, 2.02, .05, h - .2, .03, c + "-0.1") for j in range(int(w / .3))]; p.roof("shed", x, h, -.8, w + .2, 6, .5, "#8a959c", c); p.box(x, 3.6, 2.04, 1.0, 1.3, .06, WH); p.box(x, 3.7, 2.07, .8, 1.1, .05, "W#7f9aa8"); [p.box(x + s * .72, 3.6, 2.06, .4, 1.3, .05, ("#3f9f5a", "#c8402f", "#2f6fae")[i]) for s in (-1, 1)]; p.door(x, 2.03, ("#f2c230", "#2f6fae", "#3f9f5a")[i])
    p.balcony(0, 3.2, 2, 3, "#3f9f5a"); [p.box(-4 + i * 2, 0, 3, .5, .4, .4, "#c96f45") or p.blob(-4 + i * 2, .6, 3, .28, .26, .26, "#e36a8a" if i % 2 else "F#5f9f4a", .1, i) for i in range(5)]
@item("estancia", "homes", 14, 8, ["#b8683f", "#8a5a4a"], "Estancia", "Estancia", VS)
def _(p): p.style("ar"); p.wing(0, 0, -1, 12, 3.4, 5, "#f0dcc0", 1, "tall"); p.style(""); p.roof("hip", 0, 3.4, -.4, 13.4, 7.4, 1.8, "t"); posts(p, [(-6 + i * 2.4, 2.9) for i in range(6)], 0, 3.4, WH, .12); p.box(0, 0, 2.2, 12.6, .2, 1.8, "#b88a5a", True); p.door(0, 1.55, "#5f7f6a", True); p.box(-3.6, .2, 2, 1.6, .5, .5, WD, True); p.box(3.6, .2, 2, 1.6, .5, .5, WD, True); p.fru(4.4, 4.4, -1, 1.6, 1.6, 1.4, 1.4, 1.8, "#f0dcc0"); p.roof("hip", 4.4, 6.2, -1, 1.9, 1.9, .7, "t")
@item("casa_chorizo", "homes", 6, 12, ["#e8b08a", "#d8c08a"], "Casa Chorizo", "Casa Chorizo", V)
def _(p): p.wing(-1.2, 0, -.6, 3, 4, 10, "t", 1, "tall"); p.box(0, 0, 4.8, 5.4, 4.4, .6, "t", True); p.box(0, 4.4, 4.8, 5.6, .5, .8, WH); [p.box(x, 4.9, 4.8, .3, .5, .3, WH) for x in (-2.4, -.8, .8, 2.4)]; p.door(1.5, 5.13, "#5f7f6a", True); p.box(-1.2, .8, 5.12, 1.2, 2.2, .05, WH); p.box(-1.2, .9, 5.15, 1, 2, .05, "W#7f9aa8"); [p.box(-1.7 + i * .25, .9, 5.22, .04, 2, .04, K) for i in range(5)]; [p.cyl(1.0, 0, -4 + i * 2.6, .08, .08, 2.9, "#5f7f6a", 7) for i in range(4)]; p.roof("shed", 1.1, 2.9, -.4, 1.8, 9.4, .1, "#b8683f"); [p.cyl(2.4, 0, -3 + i * 2, .25, .3, .5, "#c96f45", 8) or p.blob(2.4, .75, -3 + i * 2, .35, .35, .35, "F#4f8f45", .1, i) for i in range(4)]
@item("parrilla", "shops", 8, 8, ["#8a3a2a", "#2f4f3f"], "Parrilla", "Parrilla Grill", dict(SH, shelter=True))
def _(p): p.wing(0, 0, -1.2, 7.4, 3.2, 5, "#b8603f", 1, "tall"); p.shop(0, 1.32, 5.6, "t"); p.awning(0, 2.5, 1.3, 6.4, "t"); p.roof("rim", 0, 3.2, -1.2, 7.4, 5, .5, WH); p.box(-2.6, 3.2, -2, 1.2, 2, 1, "#8a4a36"); p.box(2.6, 0, 3, 1.7, .8, .9, "#8a4a36", True); p.box(2.6, .8, 3, 1.5, .06, .7, "L#ff7a3a"); [p.box(2 + i * .4, .88, 3, .3, .1, .5, "#7a3a22") for i in range(4)]; p.table(-2.4, 3, "t"); p.table(0, 3, "t")
@item("kafe_tango", "tourism", 10, 8, ["#7a1f2b", "#2f4f7a"], "Kafe Tango", "Tango Café", dict(SH, venue_like=1))
def _(p): p.style("ar"); p.wing(0, 0, -1, 9.2, 6, 5.4, "#f0e4cc", 2, "tall"); p.roof("mansard", 0, 6, -1, 9.6, 5.8, 2.2, "#5f6d7a"); p.style(""); p.box(0, 0, 1.8, 9.2, 2.9, .3, "t"); [p.box(x, .6, 1.98, 2.2, 1.8, .05, "L#ffd8a0") for x in (-3, 3)]; p.door(0, 2, "t+0.15", True); p.box(0, 2.9, 2.1, 4.4, 1, .2, "t"); p.icon("note", 0, 3.4, 2.22, .4, GD); p.table(-3, 3.1, "t"); p.table(3, 3.1, "t")
@item("mate_raksasa", "decor", 1.4, 1.3, ["#8a4a2a", "#5f3a22"], "Mate Raksasa", "Giant Mate", A)
def _(p): p.cyl(0, 0, 0, .3, .55, .4, "t", 14); p.cyl(0, .4, 0, .55, .48, .6, "t", 14); p.cyl(0, 1.0, 0, .5, .5, .12, "#d3d8da", 14); p.cyl(0, 1.1, 0, .42, .42, .05, "#6f9a42", 14); p.beam(.1, 1.0, 0, .5, 1.9, .1, .07, "#d3d8da"); p.beam(.5, 1.9, .1, .68, 1.95, .12, .06, GD)
@item("bandoneon", "decor", 1.6, .8, ["#7a1f2b", "#26282e"], "Bandoneon", "Bandoneon", dict(A, fun="drum"))
def _(p): p.box(0, 0, 0, 1.5, .5, .6, WD); p.box(-.5, .5, 0, .22, .55, .5, "t"); p.box(.5, .5, 0, .22, .55, .5, "t"); [p.box(-.36 + i * .09, .54, 0, .05, .47 + (i % 2) * .05, .46 + (i % 2) * .05, WH if i % 2 else "#c9b48a") for i in range(9)]; [p.blob(s * .62, .62 + i * .12, .1 - (i % 2) * .16, .025, .035, .035, WH) for s in (-1, 1) for i in range(4)]
@item("roda_gerobak", "decor", 1.8, .6, ["#8a5a36"], "Roda Gerobak", "Wagon Wheel", A)
def _(p): p.ring(0, .82, 0, .72, .12, "t", 14, "z"); [p.beam(0, .82, 0, math.cos(math.tau * i / 10) * .7, .82 + math.sin(math.tau * i / 10) * .7, 0, .07, "t+0.08") for i in range(10)]; p.push(0, .82, -.12, 0, 90); p.cyl(0, 0, 0, .14, .14, .24, "t-0.1", 9); p.pop(); flowers(p, 0, .16, .2, 1.6, ["#e36a8a", "#f2c230", "#75aadb"], 7)
@item("gerobak_alfajor", "shops", 2.2, 1.6, ["#75aadb", "#f2c98a"], "Gerobak Alfajor", "Alfajor Cart", {"activity": "shop", "fun": "treat"})
def _(p): p.box(0, .45, 0, 1.9, .7, 1, "t"); p.push(0, 0, 0, 90); p.wheels(.62, .34, (-.5, .5), .08); p.pop(); [p.cyl(x, 1.15, z, .04, .04, 1.1, WH, 6) for x, z in corners(.85, .42)]; [p.box(-.8 + i * .4, 2.2, 0, .4, .12, 1.3, "t" if i % 2 else WH) for i in range(5)]; [(p.cyl(-.6 + i * .4, 1.15, .1, .16, .16, .07, "#d9a86a", 10), p.cyl(-.6 + i * .4, 1.22, .1, .15, .15, .05, "#8a4a22", 10), p.cyl(-.6 + i * .4, 1.27, .1, .16, .16, .07, "#d9a86a", 10)) for i in range(4)]

# --------------------------------------------------------------- Australia
code = "au"
@item("queenslander", "homes", 12, 10, ["#8a4f3f", "#7a8f94"], "Rumah Queensland", "Queenslander", VS)
def _(p): posts(p, [(x, z) for x in (-4.6, -1.5, 1.5, 4.6) for z in (-3, 0, 3)], 0, 1.8, WH, .16); p.box(0, 1.8, 0, 10.6, .2, 8, "#a8743f", True); p.wing(0, 2, -.8, 7.8, 3, 5.4, "#cfe0d8", 1, "tall", ()); p.roof("hip", 0, 4.9, 0, 11.6, 9, 2.4, "t"); posts(p, [(-5 + i * 2.5, 3.7) for i in range(5)], 2, 2.9, WH, .08); p.push(0, 2, 0); fence(p, -5, 3.7, -1, 3.7, WH, .8); fence(p, 1, 3.7, 5, 3.7, WH, .8); [fence(p, s * 5, -3.6, s * 5, 3.7, WH, .8) for s in (-1, 1)]; p.pop(); [p.box(0, i * .33, 4.95 - i * .2, 1.7, .33, .24, WH, True) for i in range(6)]; [p.box(-3.75 + i * 2.5, 4.55, 3.7, 2.4, .3, .05, WH) for i in range(4)]; p.door(0, 1.95, "#8a4f3f", False, 2)
@item("terrace_paddington", "homes", 8, 8, ["#c98a6a", "#e8dcc4", "#8fb0b8"], "Rumah Teras Paddington", "Paddington Terrace", VS)
def _(p):
    for s in (-1, 1): x = s * 1.9; p.wing(x, 0, -1, 3.7, 6.2, 5.4, "t" if s < 0 else "t+0.12", 2, "tall"); p.box(x, 6.2, 1.6, 3.8, .7, .4, WH); p.roof("shed", x, 6.2, -1, 3.8, 5.4, .5, "#7a7f84"); p.door(x - .9, 1.75, "#2f4f3f"); p.box(x, 2.9, 2.5, 3.6, .14, 1.6, WH); p.roof("shed", x, 5.4, 2.5, 3.7, 1.7, .4, "#5f7f7a"); [p.cyl(x + a * 1.7, 0, 3.2, .06, .06, 5.4, "#2f4f3f", 6) for a in (-1, 1)]; [p.box(x - 1.5 + i * .3, 3.04, 3.2, .16, .7, .04, "#2f4f3f") for i in range(11)]; p.box(x, 5.15, 3.2, 3.5, .28, .04, "#2f4f3f"); p.box(x, 2.6, 3.2, 3.5, .28, .04, "#2f4f3f")
@item("homestead", "homes", 12, 8, ["#a8b0b4", "#8a4f3f"], "Homestead Outback", "Outback Homestead", VS)
def _(p): p.wing(0, 0, -.6, 8.4, 2.9, 4.6, "#e0c49a", 1); p.roof("hip", 0, 2.7, 0, 11.4, 7.6, 1.9, "t"); posts(p, [(-5 + i * 2.5, 3.3) for i in range(5)], 0, 2.7, WD, .1); p.box(0, 0, 2.6, 10.6, .15, 1.8, "#a8743f", True); p.door(0, 1.75, "#5f7f6a"); p.cyl(-5, 0, -2, 1, 1, 2.2, "#a8b0b4", 14, True); [p.ring(-5, .5 + i * .6, -2, 1.0, .06, "#8a959c", 14) for i in range(3)]; p.cyl(-5, 2.2, -2, 1.05, .1, .3, "#8a959c", 14); p.box(3, .15, 2.6, 1.6, .5, .5, WD, True)
@item("klub_selancar", "tourism", 10, 8, ["#c8402f", "#2f6fae"], "Klub Selancar", "Surf Club", RS)
def _(p): p.wing(0, 0, -1, 9, 3, 5, WH, 1, "grid"); p.wing(-1.6, 3, -1, 5.6, 2.8, 4.6, "#f2e0b0", 1, "grid", ()); p.box(-1.6, 5.8, -1, 6.4, .3, 5.6, "t"); p.box(3, 3, -1, 3, .14, 5, "#a8743f"); p.push(0, 3.1, 0); fence(p, 1.4, 1.4, 4.4, 1.4, WH, .8); p.pop(); p.door(0, 1.55, "#2f6fae", True); p.awning(0, 2.6, 1.5, 4, "#f2c230"); [(p.push(-3.6 + i * .8, 0, 2.2, 0, -8), p.blob(0, 1.15, 0, .27, 1.15, .06, ("#f2c230", "#3f9fb0", "#e36a8a")[i]), p.pop()) for i in range(3)]; p.cyl(3.6, 0, 2.6, .05, .05, 3.4, WH, 6); p.box(4.0, 2.8, 2.6, .8, .3, .04, "#f2c230"); p.box(4.0, 2.5, 2.6, .8, .3, .04, "#c8402f")
@item("gudang_wol", "industry", 12, 8, ["#a8b0b4", "#b5683f"], "Gudang Wol", "Shearing Shed", {})
def _(p): p.box(0, 0, -.4, 11, 3, 6, "t", True); [p.box(-5.3 + i * .55, 0, 2.63, .08, 3, .05, "t-0.1") for i in range(20)]; p.roof("gable", 0, 3, -.4, 11.8, 7, 2, "t+0.05", "t"); p.box(0, 4.4, -.4, 7, .9, 1.4, "t"); p.roof("gable", 0, 5.3, -.4, 7.4, 2, .6, "t+0.05", "t"); p.box(-2.4, 0, 2.66, 3, 2.5, .06, "#7a4a2a"); [p.blob(1.6 + i * .9, .5, 3.1, .5, .48, .42, "#efe9da", .08, i) for i in range(3)]
@item("panggangan_au", "decor", 1.8, 1, ["#8a959c"], "Panggangan Taman", "Park Barbecue", PIC)
def _(p): p.box(0, 0, 0, 1.4, .85, .7, "#a8604a"); p.box(0, .85, 0, 1.6, .08, .85, "t"); [p.beam(-.5 + i * .2, .98, -.2, -.5 + i * .2, .98, .2, .09, "#8a4a2a") for i in range(4)]; [p.cyl(.35 + (i % 2) * .22, .93, -.12 + i // 2 * .25, .1, .1, .05, "#7a3a22", 8) for i in range(4)]
@item("rambu_kanguru", "decor", 1, .4, ["#f2c230"], "Rambu Kanguru", "Kangaroo Sign", A)
def _(p): p.cyl(0, 0, 0, .05, .05, 2.1, "#8a8f94", 6); p.push(0, 1.7, .05, 0, 0, 45); p.box(0, -.4, 0, .8, .8, .05, "t"); p.pop(); p.blob(-.03, 1.62, .09, .12, .16, .02, K); p.beam(.02, 1.72, .09, .1, 1.95, .09, .07, K); p.blob(.15, 1.97, .09, .08, .05, .02, K); p.beam(-.1, 1.55, .09, -.3, 1.42, .09, .05, K); p.beam(0, 1.5, .09, .06, 1.38, .09, .05, K)
@item("rak_topi", "decor", 1.6, .6, ["#a8743f"], "Rak Topi dan Bumerang", "Hat and Boomerang Rack", A)
def _(p): [p.box(x, 0, 0, .08, 1.8, .08, WD) for x in (-.7, .7)]; p.box(0, 1.7, 0, 1.5, .1, .1, WD); p.box(0, .9, 0, 1.5, .1, .1, WD); [p.cyl(x, 1.3, .1, .26, .26, .04, "t", 12) or p.cyl(x, 1.34, .1, .15, .13, .16, "t-0.08", 10) for x in (-.4, .4)]; [p.beam(x - .18, .75, .08, x, .55, .08, .08, c) or p.beam(x, .55, .08, x + .18, .75, .08, .08, c) for x, c in ((-.4, "#c8402f"), (.1, GD), (.5, "#8a4a2a"))]
@item("batu_merah", "nature", 2.4, 1.6, ["#b5552f", "#c8683f"], "Batu Merah Outback", "Red Outback Rock", A)
def _(p): p.blob(0, .3, 0, 1.1, .75, .7, "t", .1, 9); p.blob(.6, .25, .3, .55, .5, .45, "t+0.08", .12, 4); [p.beam(-.9 + a * .1, 0, .6, -1.0 + a * .22, .5, .62, .03, "#c9b86a") for a in range(6)]

# --------------------------------------------------------------- New Zealand
code = "nz"
@item("villa_nz", "homes", 10, 8, ["#8a3f3a", "#4f6a6f"], "Vila Selandia Baru", "Kiwi Villa", VS)
def _(p): p.wing(0, 0, -.8, 8.6, 3.2, 5.4, "#eef0ea", 1, "tall"); p.roof("hip", 0, 3.2, -.6, 9.6, 7, 2.3, "t"); p.box(-2.8, 0, 2.2, 2.6, 3.2, 1.2, "#eef0ea", True); p.box(-2.8, .9, 2.83, 1.9, 1.7, .05, "W#8fb3bf"); p.roof("front", -2.8, 3.2, 1.8, 3.2, 2.6, 1.6, "t", "#eef0ea"); p.box(1.5, 0, 2.6, 5.8, .25, 1.4, "#a8743f", True); posts(p, [(-1, 3.1), (1.5, 3.1), (4, 3.1)], .25, 2.7, WH, .08); p.roof("shed", 1.5, 2.9, 2.6, 6, 1.5, .4, "t"); [p.box(x, 2.6, 3.1, 2.3, .28, .04, WH) for x in (.25, 2.75)]; p.door(1, 1.95, "#4f6f5a", False, .2); p.box(2.6, 4.2, -1.4, .8, 2.2, .7, "#a85a42")
@item("bach", "homes", 8, 6, ["#3f8fa8", "#e8a03a", "#e36a5a"], "Bach Tepi Pantai", "Beach Bach", VS)
def _(p): p.box(0, 0, -.4, 6.6, 2.7, 4, "t", True); [p.box(-3.2 + i * .4, 0, 1.62, .05, 2.7, .03, "t-0.08") for i in range(17)]; p.roof("shed", 0, 2.7, 0, 7.6, 5.6, .8, "#eef0ea", "t"); p.box(1, .3, 1.63, 3, 2.1, .06, WH); p.box(1, .4, 1.66, 2.8, 1.9, .05, "W#8fc3cc"); p.door(-2, 1.66, WH); p.box(0, 0, 2.3, 7, .2, 1.3, "#a8743f", True); p.box(-3.1, .2, 2.3, .5, .4, .9, "#f2c230"); p.push(3.2, .1, 2.1, 0, -8); p.blob(0, 1.1, 0, .25, 1.1, .05, "#f2c230"); p.pop()
@item("rumah_bukit", "homes", 10, 8, ["#6f9f4a", "#7fae55"], "Rumah Bukit Rumput", "Turf-Roof House", VS)
def _(p):
    p.blob(0, .2, -.8, 4.8, 3.6, 3.4, "F#6f9f4a", .03, 5); p.solid(0, 0, -.8, 8, 3.2, 5); p.box(0, 0, 1.9, 6.4, 2.9, .5, "#d9c49a", True); p.push(0, 1.15, 2.18, 0, 90); p.cyl(0, 0, 0, 1.1, 1.1, .1, "#a8743f", 18); p.cyl(0, .08, 0, .95, .95, .06, "#3f7f52", 18); p.pop(); p.blob(0, 1.2, 2.35, .08, .08, .06, GD); [(p.push(x, 1.4, 2.18, 0, 90), p.cyl(0, 0, 0, .55, .55, .08, "#a8743f", 14), p.cyl(0, .06, 0, .43, .43, .05, "W#9fc3b8", 14), p.pop()) for x in (-2.2, 2.2)]; p.box(2.6, 3, -1.2, .7, 1.3, .7, "#8f8a80"); flowers(p, -2.2, .3, 2.7, 2, ["#e36a8a", "#f2c230", "#f4f1ea"], 6); flowers(p, 2.2, .3, 2.7, 2, ["#7a4fa0", "#f2c230"], 6, 3); p.box(0, .02, 3.1, 1.4, .05, 1.6, "#cfc4ad")
@item("toko_dairy", "shops", 6, 6, ["#2f6fae", "#c8402f"], "Toko Dairy", "Corner Dairy", SH)
def _(p): p.wing(0, 0, -.8, 5.4, 3.2, 4, "#eef0ea", 1); p.shop(0, 1.22, 4.6, "t"); p.box(0, 2.7, 2, 5.6, .16, 1.7, "t"); [p.beam(x, 2.8, 2.7, x, 3.6, 1.3, .05, K) for x in (-2.4, 2.4)]; p.box(0, 3.2, 1.1, 5.4, 1, .3, "t"); p.icon("ice", 0, 3.7, 1.28, .36, WH); p.table(1.6, 2.5, WD); p.box(-1.8, 0, 2, .8, 1.1, .6, WH, True); p.cyl(-1.8, 1.1, 2, .1, .24, .3, "#d9a86a", 8); p.blob(-1.8, 1.55, 2, .22, .2, .22, "#f6e2a0")
@item("rumah_domba", "industry", 12, 8, ["#4f6a6f", "#8a3f3a"], "Gudang Domba", "Woolshed", {})
def _(p): p.box(0, 0, -.6, 10, 3.2, 5.6, "#a8322a", True); [p.box(-4.8 + i * .6, 0, 2.23, .06, 3.2, .04, "#8a2a24") for i in range(17)]; p.roof("gable", 0, 3.2, -.6, 10.8, 6.6, 2.4, "t", "#a8322a"); p.box(-2, 0, 2.25, 2.8, 2.5, .06, WH); p.box(-2, .1, 2.28, 2.5, 2.3, .05, "#8a2a24"); fence(p, 1, 3.6, 5.6, 3.6, WD, 1); fence(p, 5.6, 2.4, 5.6, 3.6, WD, 1); [p.blob(2 + i * 1.4, .55, 3, .4, .34, .26, "#f4f0e4", .08, i) or p.blob(2.42 + i * 1.4, .72, 3, .15, .15, .13, "#3a3530") for i in range(2)]
@item("petak_pakis", "nature", 1.8, 1.2, ["#4f8f52", "#8fb0a0"], "Pakis Perak", "Silver Ferns", A)
def _(p): [(lambda a, l: [p.sheet([(math.cos(a) * l * t, .1 + math.sin(t * 2.6) * .75, math.sin(a) * l * t * .7), (math.cos(a) * l * (t + .22) - math.sin(a) * .22 * (1 - t), .05 + math.sin((t + .22) * 2.6) * .75, math.sin(a) * l * (t + .22) * .7 + math.cos(a) * .22 * (1 - t)), (math.cos(a) * l * (t + .22) + math.sin(a) * .22 * (1 - t), .05 + math.sin((t + .22) * 2.6) * .75, math.sin(a) * l * (t + .22) * .7 - math.cos(a) * .22 * (1 - t))], "t", "#d8e6dc") for t in (.05, .28, .5, .72)])(math.tau * i / 9 + .2, .85) for i in range(9)]
@item("patung_kiwi", "decor", 1.4, 1, ["#7a5238"], "Patung Kiwi", "Kiwi Statue", A)
def _(p): p.box(0, 0, 0, 1.3, .2, .8, ST); p.blob(-.1, .72, 0, .44, .36, .34, "t", .05, 3); p.blob(.32, 1.0, 0, .2, .2, .18, "t+0.05"); p.beam(.46, .98, 0, .85, .72, 0, .06, "#e0cfa0"); [p.beam(-.05, .45, s * .14, .02, .2, s * .16, .07, "#c9a86a") or p.box(.08, .2, s * .16, .22, .05, .12, "#c9a86a") or p.blob(.42, 1.06, s * .13, .03, .035, .025, K) for s in (-1, 1)]
@item("kebun_kiwi", "nature", 3, 1.4, ["#6f9f4a"], "Kebun Buah Kiwi", "Kiwifruit Trellis", A)
def _(p): [p.box(x, 0, z, .12, 1.8, .12, WD) for x in (-1.3, 0, 1.3) for z in (-.5, .5)]; [p.beam(-1.4, 1.8, z, 1.4, 1.8, z, .08, WD) for z in (-.5, .5)]; [p.blob(-1.1 + i * .55, 1.95, (i % 2) * .4 - .2, .42, .2, .5, "F#6f9f4a", .15, i) for i in range(5)]; [p.blob(-1.2 + i * .27, 1.55 - (i % 3) * .08, (i % 2) * .5 - .25, .1, .12, .1, "#8a6a42") for i in range(10)]
@item("perahu_layar_hias", "decor", 2.2, 1.2, ["#f4f1ea", "#3f8fa8"], "Perahu Layar Kecil", "Little Sailboat", A)
def _(p): p.box(0, 0, 0, 1.4, .2, .5, WD); p.fru(0, .2, 0, 1.2, .3, 2, .8, .4, "#2f5f8a"); p.box(0, .6, 0, 1.7, .05, .6, WD); p.cyl(0, .6, 0, .04, .03, 2.4, WD, 6); p.sheet([(.06, .8, 0), (.95, .8, .1), (.06, 2.9, 0)], "t"); p.sheet([(-.06, .8, 0), (-.8, .75, .06), (-.06, 2.6, 0)], WH)

if __name__ == "__main__":
    import draw
    draw.save("data/models/local.json", {i[0]: i[8] for c in LOCAL.values() for i in c})
    bad = [(i[0], [round(v * 2, 1) for v in i[8].reach()], i[2:4]) for c in LOCAL.values() for i in c if i[8].reach()[0] * 2 > i[2] + .45 or i[8].reach()[1] * 2 > i[3] + .45]
    print(sum(len(v) for v in LOCAL.values()), {k: len(v) for k, v in LOCAL.items()}); print("outside:", bad)
    ids = [i[0] for c in LOCAL.values() for i in c]; assert len(ids) == len(set(ids))
