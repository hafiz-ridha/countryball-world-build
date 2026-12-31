"""The animals of the new countries: body, head and one leg, drawn apart so
that they can move, and how each one behaves."""
import json, math
from draw import Pen as _Pen
K, WH = "#2b2523", "#f6f1e6"


class Pen(_Pen):
    def add(self, *a): super().add(*a)


MODELS, NATURE = {}, {}


def beast(id, coat, belly, leg, r, neck, head, *, legw=.16, foot=None, ears="up", horns=None, tail="short", snout=None, mask=None, spots=None, body=None, face=None, extra=None):
    """r: half width, height and length of the body; neck: rise and reach;
    head: half width, height, length."""
    b, h, l = Pen(), Pen(), Pen()
    rx, ry, rz = r; y = leg + ry * .72; b.blob(0, y, 0, rx, ry, rz, coat, .03, 2); b.blob(0, y - ry * .3, -rz * .1, rx * .86, ry * .72, rz * .82, belly, .02, 3)
    if tail == "short": b.beam(0, y + ry * .3, rz * .92, 0, y - ry * .1, rz * 1.18, rx * .24, coat)
    elif tail == "long": b.beam(0, y + ry * .4, rz * .9, 0, y - ry * .2, rz * 1.25, rx * .2, coat); b.beam(0, y - ry * .2, rz * 1.25, 0, y - ry * 1.1, rz * 1.3, rx * .16, coat); b.blob(0, y - ry * 1.2, rz * 1.3, rx * .2, ry * .28, rx * .2, foot or K)
    elif tail == "curl": b.blob(0, y + ry * .95, rz * .85, rx * .45, ry * .5, rz * .28, coat); b.blob(0, y + ry * .95, rz * .74, rx * .3, ry * .3, rz * .2, belly)
    elif tail == "bush": b.blob(0, y + ry * .6, rz * 1.35, rx * .5, ry * .5, rz * .5, coat, .06, 3); b.blob(0, y + ry * .75, rz * 1.75, rx * .34, ry * .34, rz * .2, belly)
    elif tail == "puff": b.blob(0, y + ry * .2, rz * 1.02, rx * .4, ry * .35, rx * .35, belly)
    elif tail == "flat": b.box(0, y - ry * .5, rz * 1.35, rx * 1.1, ry * .22, rz * .9, foot or K)
    elif tail == "thick": b.beam(0, y - ry * .2, rz * .8, 0, .1, rz * 2.1, rx * .5, coat); b.beam(0, .12, rz * 2.0, 0, .06, rz * 2.9, rx * .3, coat)
    for i, (sx, sy, sz, ss) in enumerate(spots or ()): b.blob(sx * rx, y + sy * ry, sz * rz, ss * rx, ss * ry * .8, ss * rz * .6, body or belly, .05, i)
    nu, nf = neck; hw, hh, hl = head
    if nu > .12: h.beam(0, -ry * .4, rz * .12, 0, nu, -nf, hw * 1.35, coat)
    c = (0, nu + hh * .3, -nf - hl * .35); h.blob(*c, hw, hh, hl, coat, .02, 4)
    sw, sh, sl = snout or (hw * .6, hh * .5, hl * .55); f = c[2] - hl * .82; h.blob(0, c[1] - hh * .3, f - sl * .2, sw, sh, sl, mask or belly); h.blob(0, c[1] - hh * .12, f - sl * 1.12, sw * .4, sh * .34, sl * .16, K)
    for s in (-1, 1):
        ex, ey, ez = s * hw * .72, c[1] + hh * .28, c[2] - hl * .55
        if face: h.blob(ex * .95, ey, ez + hl * .05, hw * .36, hh * .36, hl * .3, face)
        h.blob(ex, ey, ez - hl * .1, hw * .17, hh * .22, hl * .14, K); h.blob(ex * 1.02, ey + hh * .07, ez - hl * .2, hw * .06, hh * .07, hl * .05, "#ffffff")
        ax, ay, az = s * hw * .62, c[1] + hh * .78, c[2] + hl * .2
        if ears == "up": h.fru(ax, ay, az, hw * .55, hl * .3, .02, .02, hh * .9, coat)
        elif ears == "round": h.blob(ax * 1.15, ay + hh * .1, az, hw * .36, hh * .36, hl * .16, face or coat)
        elif ears == "side": h.blob(ax * 1.75, ay - hh * .1, az, hw * .55, hh * .2, hl * .24, coat)
        elif ears == "long": h.blob(ax * .7, ay + hh * .9, az, hw * .2, hh * 1.0, hl * .16, coat); h.blob(ax * .7, ay + hh * .9, az - hl * .12, hw * .1, hh * .8, hl * .06, "#e8b4a8")
        elif ears == "flop": h.blob(ax * 1.5, ay - hh * .7, az, hw * .2, hh * .7, hl * .3, foot or coat)
        elif ears == "big": h.blob(s * hw * 1.7, c[1] + hh * .05, az, hw * .95, hh * 1.15, hl * .14, coat, .05, 3); h.blob(s * hw * 1.65, c[1] + hh * .05, az - hl * .1, hw * .7, hh * .9, hl * .08, "#d9a9a0" if coat != "#a89f98" else "#c4b8b0")
        elif ears == "fluff": h.blob(ax * 1.7, ay - hh * .05, az, hw * .55, hh * .55, hl * .3, coat, .12, 3); h.blob(ax * 1.75, ay - hh * .05, az - hl * .2, hw * .3, hh * .32, hl * .14, belly)
        if horns: horns(h, s, ax, ay, az, hw, hh)
    if extra: extra(b, h, y)
    l.box(0, -leg * .62, 0, legw, leg * .66, legw * 1.1, coat); l.box(0, -leg + .0, 0, legw * .85, leg * .42, legw * .95, foot or coat)
    if foot: l.box(0, -leg, -legw * .12, legw * 1.1, leg * .12, legw * 1.3, K if foot == coat else foot)
    hx, hz = rx * .6, rz * .62
    MODELS[id] = {"body": b, "head": h, "neck": [0, y + ry * .35, -rz * .82], "leg": l, "hips": [[-hx, leg, -hz], [hx, leg, -hz], [-hx, leg, hz], [hx, leg, hz]]}


def bird(id, coat, belly, leg, r, neck, head, beak, *, legc="#d98a3a", wing=None, tail=.5, cap=None, beakc="#e0a03a", neckc=None, thick=None, extra=None):
    b, h, l = Pen(), Pen(), Pen(); rx, ry, rz = r; y = leg + ry * .8
    b.blob(0, y, 0, rx, ry, rz, coat, .03, 2); b.blob(0, y - ry * .15, -rz * .2, rx * .86, ry * .8, rz * .84, belly, .02, 3)
    for s in (-1, 1): b.blob(s * rx * .86, y + ry * .12, rz * .1, rx * .24, ry * .62, rz * .8, wing or coat, .03, 4)
    if tail: b.fru(0, y - ry * .1, rz * 1.0, rx * .9, rz * .5, rx * 1.2, rz * tail, ry * .5, wing or coat)
    nu, nf = neck; hr = head
    if nu > .1: h.beam(0, -ry * .3, rz * .2, 0, nu * .55, -nf * .3, thick or hr * .8, neckc or coat); h.beam(0, nu * .5, -nf * .3, 0, nu, -nf, thick or hr * .75, neckc or coat)
    h.blob(0, nu + hr * .3, -nf, hr, hr, hr * 1.05, neckc or coat); L, w, drop = beak
    h.beam(0, nu + hr * .25, -nf - hr * .8, 0, nu + hr * .25 - drop, -nf - hr * .8 - L, w, beakc)
    for s in (-1, 1): h.blob(s * hr * .72, nu + hr * .5, -nf - hr * .6, hr * .24, hr * .28, hr * .2, "#ffffff"); h.blob(s * hr * .8, nu + hr * .5, -nf - hr * .74, hr * .15, hr * .18, hr * .14, K)
    if cap: h.blob(0, nu + hr * .95, -nf + hr * .1, hr * .66, hr * .42, hr * .7, cap)
    if extra: extra(b, h, y)
    t = min(max(leg * .14, .035), .06); f = min(max(leg * .5, .09), rx * .75, .16); l.box(0, -leg, 0, t, leg, t, legc); l.box(0, -leg, -.05, f, .03, f * 1.4, legc)
    MODELS[id] = {"body": b, "head": h, "neck": [0, y + ry * .45, -rz * .72], "leg": l, "hips": [[-rx * .45, leg, 0], [rx * .45, leg, 0]]}


def curved(c, up=.5, back=.25, out=.12, t=.05): return lambda h, s, x, y, z, w, hh: (h.beam(x * .6, y, z, x * .6 + s * out, y + up * .5, z + back * .3, t * 1.2, c), h.beam(x * .6 + s * out, y + up * .5, z + back * .3, x * .6 + s * out * 1.3, y + up, z + back, t, c))
def antler(c, up=.5): return lambda h, s, x, y, z, w, hh: (h.beam(x * .6, y, z, x + s * .16, y + up * .55, z + .1, .05, c), h.beam(x + s * .16, y + up * .55, z + .1, x + s * .1, y + up, z, .04, c), h.beam(x + s * .12, y + up * .35, z + .05, x + s * .3, y + up * .75, z - .05, .035, c))


beast("gazelle", "#c98f5a", WH, .62, (.2, .22, .44), (.42, .2), (.1, .12, .17), legw=.07, ears="side", horns=curved(K, .36, .14, .03, .035), foot="#e0c09a")
beast("springbok", "#b8703a", WH, .6, (.2, .23, .46), (.38, .2), (.1, .12, .17), legw=.075, ears="side", horns=curved(K, .26, .08, .05, .04), foot=WH, mask=WH, extra=lambda b, h, y: [b.box(s * .185, y - .1, 0, .04, .09, .6, "#6b3f22") for s in (-1, 1)])
beast("oryx", "#f1ece2", "#ffffff", .72, (.29, .32, .62), (.4, .26), (.14, .16, .24), legw=.11, ears="side", horns=curved(K, .95, .4, .03, .045), foot="#4a3a32", mask="#4a3a32", tail="long")
beast("donkey", "#9a8f86", "#d8d0c4", .62, (.27, .28, .58), (.36, .26), (.13, .15, .24), legw=.11, ears="long", foot="#6b625a", mask=WH, face=WH, tail="long", extra=lambda b, h, y: (b.box(0, y + .22, 0, .07, .06, .9, "#4a4038"), h.box(0, .16, .02, .06, .3, .16, "#4a4038")))
beast("goat", "#efe8da", "#ffffff", .5, (.24, .27, .46), (.3, .2), (.11, .13, .19), legw=.09, ears="side", horns=curved("#a8977a", .3, .22, .04, .05), foot="#8a7a68", extra=lambda b, h, y: h.beam(0, .24, -.4, 0, .05, -.38, .06, "#d8cfc0"))
beast("sheep", "#f4efe2", "#f4efe2", .36, (.36, .36, .52), (.14, .16), (.12, .14, .2), legw=.09, ears="side", foot="#3a3530", mask="#3a3530", face="#3a3530", tail="puff", extra=lambda b, h, y: ([b.blob(math.cos(a) * .22, y + .1 + math.sin(a * 2) * .12, math.sin(a) * .38, .2, .2, .2, "#fbf7ec", .1, i) for i, a in enumerate([math.tau * i / 9 for i in range(9)])], h.blob(0, .33, -.12, .13, .1, .12, "#fbf7ec", .1, 3)))
beast("shiba", "#d98f4a", WH, .3, (.17, .18, .32), (.12, .08), (.15, .14, .15), legw=.08, ears="up", foot=WH, tail="curl", mask=WH)
beast("corgi", "#d98a4a", WH, .17, (.18, .18, .38), (.12, .1), (.15, .14, .16), legw=.09, ears="up", foot=WH, tail="puff", mask=WH)
beast("st_bernard", "#b8683a", WH, .42, (.27, .28, .5), (.2, .14), (.2, .19, .2), legw=.13, ears="flop", foot=WH, tail="bush", mask=WH, face="#5a3a28", extra=lambda b, h, y: (h.box(0, -.12, -.06, .34, .08, .24, "#c8322a"), h.blob(0, -.16, -.22, .1, .08, .08, "#8a5a36")))
beast("jindo", "#f1e4cc", "#ffffff", .34, (.17, .19, .34), (.16, .1), (.14, .13, .16), legw=.08, ears="up", tail="curl", mask="#ffffff")
beast("kangal", "#dcc08a", "#efe0c0", .46, (.23, .25, .46), (.2, .14), (.17, .16, .2), legw=.11, ears="flop", foot="#4a3a30", tail="curl", mask="#3a302a")
beast("xolo", "#5a5058", "#6b6068", .36, (.15, .17, .32), (.22, .12), (.11, .11, .16), legw=.065, ears="up", tail="short", mask="#4a4048")
beast("panda", "#f7f4ec", "#f7f4ec", .3, (.36, .36, .46), (.1, .12), (.26, .24, .22), legw=.18, foot=K, ears="round", face=K, tail="puff", mask="#ffffff", extra=lambda b, h, y: b.blob(0, y + .04, -.24, .37, .34, .17, K))
beast("elephant", "#9aa3a8", "#a9b2b6", .72, (.5, .52, .78), (.16, .22), (.32, .34, .32), legw=.28, ears="big", tail="long", mask="#9aa3a8", snout=(.12, .14, .12), extra=lambda b, h, y: (h.beam(0, .12, -.62, 0, -.35, -.78, .2, "#9aa3a8"), h.beam(0, -.35, -.78, 0, -.78, -.72, .15, "#9aa3a8"), h.beam(0, -.78, -.72, 0, -.88, -.9, .12, "#9aa3a8"), [h.beam(s * .17, .08, -.6, s * .2, -.05, -.85, .06, WH) for s in (-1, 1)], b.box(0, y + .44, 0, .6, .12, .7, "#c8322a"), b.box(0, y + .55, 0, .4, .05, .5, "#d9a441")))
beast("sika_deer", "#b8713f", WH, .62, (.21, .24, .46), (.42, .22), (.11, .13, .18), legw=.075, ears="side", horns=antler("#8a6a4a", .45), foot="#8a5230", tail="puff", spots=[(.8, .3, z, .16) for z in (-.5, -.1, .3)] + [(-.8, .3, z, .16) for z in (-.5, -.1, .3)] + [(.6, .65, z, .13) for z in (-.3, .1)] + [(-.6, .65, z, .13) for z in (-.3, .1)])
beast("rabbit", "#c9b8a4", WH, .12, (.13, .15, .2), (.08, .06), (.1, .1, .11), legw=.06, ears="long", tail="puff")
beast("otter", "#7a5a42", "#d8c4a8", .14, (.14, .15, .38), (.1, .1), (.13, .11, .13), legw=.07, ears="round", tail="thick", mask="#d8c4a8")
beast("fox", "#d9702f", WH, .3, (.15, .16, .32), (.14, .1), (.13, .12, .16), legw=.065, ears="up", foot=K, tail="bush", mask=WH)
beast("hedgehog", "#7a5f48", "#dcc8a4", .07, (.15, .16, .21), (.0, .04), (.09, .09, .11), legw=.045, ears="round", tail=None, mask="#dcc8a4", extra=lambda b, h, y: [b.beam(math.cos(a) * .11, y + .04 + e * .06, -.05 + e * .1, math.cos(a) * .19, y + .13 + e * .07 + abs(math.sin(a)) * .05, .02 + e * .13, .025, "#4f3b2c") for a in (0, .6, 1.2, 1.9, 2.5, 3.14) for e in (-1, 0, 1)])
beast("squirrel", "#a8683a", WH, .1, (.09, .11, .15), (.07, .04), (.08, .08, .09), legw=.045, ears="up", tail=None, extra=lambda b, h, y: (b.blob(0, y + .12, .2, .07, .2, .08, "#b8784a"), b.blob(0, y + .32, .25, .08, .1, .1, "#c98f62")))
beast("marmot", "#a8875a", "#d8bf90", .12, (.17, .18, .28), (.08, .08), (.13, .12, .13), legw=.075, ears="round", tail="short", mask="#e8dcc4")
beast("beaver", "#7a4f32", "#a87850", .13, (.2, .2, .32), (.08, .08), (.15, .13, .14), legw=.09, ears="round", tail="flat", foot="#3f3028", mask="#a87850", extra=lambda b, h, y: h.box(0, .0, -.35, .07, .08, .03, "#f2d9a0"))
beast("moose", "#6b4a36", "#7f5a42", .85, (.34, .38, .7), (.34, .3), (.17, .19, .3), legw=.14, ears="side", foot="#a8937a", mask="#8a6a50", horns=lambda h, s, x, y, z, w, hh: (h.beam(x * .6, y, z, s * .42, y + .16, z, .08, "#d9c09a"), h.sheet([(s * .38, y + .08, z + .1), (s * .8, y + .5, z + .18), (s * .62, y + .62, z), (s * .36, y + .32, z - .08)], "#d9c09a"), h.sheet([(s * .4, y + .1, z), (s * .72, y + .34, z - .25), (s * .5, y + .34, z - .3)], "#d9c09a")))
beast("llama", "#efe4d0", "#fbf6ea", .6, (.28, .3, .5), (.72, .16), (.13, .14, .19), legw=.11, ears="up", foot="#c9a878", tail="puff", extra=lambda b, h, y: (b.box(0, y + .24, .02, .62, .08, .55, "#c8322a"), b.box(0, y + .31, .02, .4, .03, .56, "#f2c230"), h.box(0, .5, -.12, .3, .07, .28, "#2f7f8a")))
beast("capybara", "#a8743f", "#b8884f", .28, (.28, .29, .5), (.08, .14), (.18, .19, .24), legw=.12, ears="round", foot="#5f4028", tail=None, mask="#8a5f38", snout=(.15, .15, .1))
beast("koala", "#a89f98", WH, .16, (.21, .24, .24), (.1, .06), (.19, .17, .16), legw=.1, ears="fluff", tail=None, snout=(.06, .1, .05), mask=K)
beast("quokka", "#a87a52", "#d9bd94", .14, (.15, .18, .2), (.1, .06), (.13, .12, .13), legw=.075, ears="round", tail="thick")
beast("holstein", "#f7f4ec", "#f7f4ec", .62, (.4, .4, .82), (.18, .26), (.19, .2, .27), legw=.17, ears="side", foot="#8a8078", mask="#e8b4a8", tail="long", horns=curved("#e4d8bd", .18, -.05, .12, .06), body="#6b4630", spots=[(.75, .2, -.4, .5), (-.7, .3, .3, .55), (.6, .4, .5, .4), (-.72, .1, -.55, .4)], extra=lambda b, h, y: (h.box(0, -.18, -.12, .46, .08, .34, "#c8322a"), h.fru(0, -.42, -.3, .2, .16, .12, .1, .22, "#d9a441")))
beast("highland", "#b8642f", "#c97a42", .5, (.42, .42, .76), (.12, .26), (.21, .22, .24), legw=.18, ears="side", foot="#6b4a30", mask="#e0b498", tail="long", horns=curved("#e8dcc0", .3, .0, .4, .06), extra=lambda b, h, y: (h.blob(0, .3, -.42, .2, .14, .12, "#c97a42", .15, 3), [b.blob(s * .3, y - .3, z, .14, .2, .3, "#a85a2a", .1, 3) for s in (-1, 1) for z in (-.35, .3)]))
beast("tiger_cub", "#e8a04a", WH, .26, (.19, .2, .34), (.12, .08), (.19, .17, .17), legw=.1, ears="round", foot=WH, tail="long", mask=WH, extra=lambda b, h, y: [b.box(0, y + .1, z, .36, .08, .05, K) for z in (-.18, 0, .18)])
def roo():
    b, h, l = Pen(), Pen(), Pen(); c, w = "#b8804f", "#e8d0a8"
    b.blob(0, .62, .05, .26, .38, .3, c, .03, 2); b.blob(0, .95, -.12, .18, .26, .19, c, .03, 3); b.blob(0, .68, -.16, .18, .3, .16, w); b.beam(0, .45, .25, 0, .12, .75, .2, c); b.beam(0, .12, .7, 0, .08, 1.25, .13, c); b.blob(0, .5, -.24, .15, .15, .08, "#d9bc90")
    for s in (-1, 1): b.beam(s * .15, .98, -.18, s * .14, .74, -.4, .07, c); b.blob(s * .19, .46, .1, .13, .24, .22, c)
    h.beam(0, -.1, .05, 0, .14, -.04, .15, c); h.blob(0, .2, -.1, .11, .12, .15, c); h.blob(0, .15, -.25, .07, .07, .08, w); h.blob(0, .18, -.33, .03, .025, .02, K)
    for s in (-1, 1): h.blob(s * .08, .25, -.17, .024, .03, .024, K); h.blob(s * .07, .42, -.04, .045, .13, .03, c); h.blob(s * .07, .42, -.06, .024, .1, .02, "#e8b4a8")
    l.box(0, -.2, .02, .09, .22, .1, c); l.box(0, -.26, -.12, .11, .07, .42, "#8a5a36")
    MODELS["kangaroo"] = {"body": b, "head": h, "neck": [0, 1.14, -.16], "leg": l, "hips": [[-.17, .26, .08], [.17, .26, .08]]}
roo()
bird("ibis", WH, WH, .42, (.17, .18, .3), (.34, .12), .09, (.34, .035, .14), legc=K, neckc=K, beakc=K, wing="#efeae0", tail=.4)
bird("penguin", "#2b2d33", WH, .06, (.2, .32, .19), (.16, .02), .14, (.13, .045, .02), legc="#3a3a3f", tail=.2, beakc=K, extra=lambda b, h, y: [b.beam(-.14 + i * .09, y + .06, -.2, -.14 + (i + 1) * .09, y + .05, -.2, .035, K) for i in range(3)])
bird("ostrich", "#2f2b2a", "#3a3533", .75, (.33, .3, .42), (.85, .14), .11, (.13, .07, .02), legc="#d8b09a", neckc="#d8b09a", wing=WH, tail=.7, thick=.1, beakc="#c98f6a")
bird("emu", "#6b5545", "#7a6352", .68, (.32, .29, .44), (.62, .16), .11, (.12, .06, .02), legc="#5a4a40", neckc="#5f6a78", tail=.5, thick=.11, beakc=K)
bird("kiwi", "#7a5238", "#8a6248", .17, (.2, .2, .26), (.1, .08), .1, (.32, .03, .12), legc="#c9a06a", tail=0, beakc="#e8dcb8")
bird("crane", WH, WH, .62, (.19, .2, .34), (.5, .12), .085, (.26, .035, .03), legc=K, neckc=WH, wing=WH, cap="#c8322a", tail=0, beakc="#8a8f7a", extra=lambda b, h, y: (b.blob(0, y + .02, .32, .14, .15, .18, K), h.beam(0, .14, -.03, 0, .32, -.07, .08, K)))
bird("magpie", "#22252e", WH, .12, (.1, .1, .16), (.05, .04), .08, (.09, .035, .01), legc=K, wing="#2f5f8f", tail=1.6, beakc=K)
bird("duck", "#efe4c8", WH, .1, (.15, .14, .22), (.16, .06), .09, (.1, .08, .01), neckc="#2f7f52", wing="#a89078", tail=.4, beakc="#e8b83a", legc="#e8742f")
bird("swan", "#ffffff", "#ffffff", .12, (.22, .2, .34), (.48, .16), .09, (.12, .06, .03), wing="#fbf9f2", tail=.5, beakc="#e8742f", legc=K, thick=.08)
bird("goose", "#8a7560", "#d8c8ae", .16, (.2, .19, .32), (.4, .1), .095, (.11, .06, .02), neckc=K, wing="#7a6550", tail=.4, beakc=K, legc=K, extra=lambda b, h, y: h.blob(0, .39, -.1, .1, .06, .06, WH))
bird("flamingo", "#f2a0b0", "#f6b8c4", .66, (.18, .18, .28), (.56, .12), .085, (.14, .06, .1), neckc="#f2a0b0", wing="#e88098", tail=.3, beakc=K, legc="#e88098", thick=.065)
bird("toucan", "#1f2126", WH, .1, (.13, .15, .18), (.08, .04), .11, (.36, .1, .03), wing="#1f2126", tail=1.0, beakc="#f28a2f", legc="#4f7fb0")
bird("pigeon", "#8a95a5", "#9aa5b5", .09, (.1, .11, .17), (.08, .05), .07, (.07, .03, .01), neckc="#5f7f7a", wing="#a5b0be", tail=.8, beakc=K, legc="#d86a5a")
bird("peacock", "#2f6fae", "#2f7fae", .32, (.16, .17, .26), (.36, .1), .08, (.08, .04, .02), wing="#a8875a", tail=0, beakc="#c9b48a", legc="#8a8078", thick=.08, extra=lambda b, h, y: ([b.sheet([(0, y, .24), (math.cos(a) * .7 - math.sin(a) * .08, y + .12 + math.sin(a) * .75, .34), (math.cos(a) * .82, y + .12 + math.sin(a) * .88, .36), (math.cos(a) * .7 + math.sin(a) * .08, y + .12 + math.sin(a) * .75, .34)], "#3f8f5a" if i % 2 else "#4fa06a") for i, a in enumerate([.15 + 2.84 * i / 14 for i in range(15)])], [b.blob(math.cos(a) * .72, y + .12 + math.sin(a) * .77, .31, .05, .05, .02, "#2f5fae") for a in [.15 + 2.84 * i / 14 for i in range(15)]], [h.beam(0, .44, -.1, s * .05, .55, -.08, .015, "#2f6fae") for s in (-1, 0, 1)]))
bird("seagull", WH, WH, .12, (.12, .12, .2), (.1, .06), .08, (.1, .035, .02), wing="#a9b2ba", tail=.7, beakc="#f2b63a", legc="#e8a03a")
bird("kea", "#6f8f4a", "#7f9f55", .12, (.13, .14, .2), (.09, .05), .1, (.12, .06, .08), wing="#5f7f42", tail=.9, beakc="#5a5550", legc="#6a655f")
bird("turkey", "#5a3f30", "#6b4a38", .2, (.22, .23, .28), (.26, .1), .08, (.07, .04, .04), neckc="#a8b8c8", wing="#7a5a42", tail=0, beakc="#d8b86a", legc="#c98f6a", extra=lambda b, h, y: ([b.sheet([(0, y, .24), (math.cos(a) * .5 - math.sin(a) * .08, y + .05 + math.sin(a) * .5, .3), (math.cos(a) * .5 + math.sin(a) * .08, y + .05 + math.sin(a) * .5, .3)], ("#8a5a36", "#c98f5a")[i % 2]) for i, a in enumerate([.1 + 2.94 * i / 10 for i in range(11)])], h.blob(0, .18, -.2, .03, .08, .03, "#c8322a")))

# name id, en, scale, roam, speed, radius, height, sound, solid, more
S = dict(naps=True)
KIND = {
    "gazelle": ("Gazel", "Gazelle", 1.0, 9, 1.8, .5, 1.5, "", [.5, 1.1, 1.1], dict(shy=3, naps=True)), "springbok": ("Springbok", "Springbok", 1.0, 9, 1.9, .5, 1.5, "", [.5, 1.1, 1.1], dict(shy=3, naps=True)),
    "oryx": ("Oriks Arab", "Arabian Oryx", 1.0, 8, 1.2, .8, 1.9, "", [.7, 1.4, 1.6], S), "donkey": ("Keledai", "Donkey", 1.0, 7, 1.2, .75, 1.6, "horse", [.6, 1.3, 1.5], S), "goat": ("Kambing", "Goat", 1.0, 8, 1.5, .6, 1.3, "sheep", [.5, 1.0, 1.2], S),
    "sheep": ("Domba", "Sheep", 1.0, 7, 1.0, .6, 1.2, "sheep", [.7, 1.0, 1.2], S), "shiba": ("Shiba", "Shiba", 1.1, 9, 2.0, .4, 1.0, "dog", None, dict(naps=True, curious=True)), "corgi": ("Corgi", "Corgi", 1.15, 9, 1.8, .4, .85, "dog", None, dict(naps=True, curious=True)),
    "st_bernard": ("Santo Bernard", "Saint Bernard", 1.05, 8, 1.4, .6, 1.3, "dog", None, dict(naps=True, curious=True)), "jindo": ("Jindo", "Jindo", 1.1, 9, 2.0, .4, 1.0, "dog", None, dict(naps=True, curious=True)), "kangal": ("Kangal", "Kangal", 1.05, 8, 1.6, .55, 1.3, "dog", None, dict(naps=True, curious=True)),
    "xolo": ("Xolo", "Xolo", 1.05, 9, 2.0, .4, 1.05, "dog", None, dict(naps=True, curious=True)), "panda": ("Panda", "Panda", 1.15, 6, .8, .7, 1.3, "", [.8, 1.1, 1.1], S), "elephant": ("Gajah", "Elephant", 1.15, 8, .9, 1.2, 2.2, "elephant", [1.2, 1.9, 2.0], S),
    "sika_deer": ("Rusa Sika", "Sika Deer", 1.0, 9, 1.6, .55, 1.6, "", [.5, 1.2, 1.2], dict(naps=True, curious=True)), "rabbit": ("Kelinci", "Rabbit", 1.2, 8, 1.8, .3, .75, "", None, dict(shy=2.5, naps=True)), "otter": ("Berang-berang", "Otter", 1.15, 8, 1.7, .4, .75, "bird", None, dict(curious=True, naps=True)),
    "fox": ("Rubah", "Fox", 1.1, 10, 2.0, .4, 1.0, "dog", None, dict(shy=3, naps=True)), "hedgehog": ("Landak Susu", "Hedgehog", 1.4, 6, .9, .3, .7, "", None, dict(shy=2, naps=True)), "squirrel": ("Tupai", "Squirrel", 1.5, 10, 2.4, .25, .85, "bird", None, dict(shy=2.5)),
    "marmot": ("Marmot Alpen", "Alpine Marmot", 1.2, 7, 1.3, .35, .85, "bird", None, dict(shy=2.5, naps=True)), "beaver": ("Berang Kanada", "Beaver", 1.2, 7, 1.0, .45, .85, "", None, S), "moose": ("Moose", "Moose", 1.0, 8, 1.1, .9, 2.3, "cow", [.8, 1.7, 1.8], S),
    "llama": ("Llama", "Llama", 1.0, 8, 1.3, .7, 2.0, "", [.7, 1.4, 1.3], dict(naps=True, curious=True)), "capybara": ("Kapibara", "Capybara", 1.1, 6, .9, .6, 1.1, "", [.7, .9, 1.3], S), "koala": ("Koala", "Koala", 1.2, 5, .6, .4, 1.0, "", None, S), "quokka": ("Quokka", "Quokka", 1.25, 8, 1.6, .35, .9, "", None, dict(curious=True, naps=True)),
    "holstein": ("Sapi Simmental", "Simmental Cow", 1.0, 7, .8, 1.05, 1.7, "cow", [.9, 1.4, 2.0], S), "highland": ("Sapi Highland", "Highland Cow", 1.0, 7, .8, 1.05, 1.6, "cow", [.9, 1.3, 1.9], S), "tiger_cub": ("Anak Harimau Korea", "Korean Tiger Cub", 1.1, 8, 1.7, .4, .95, "cat", None, dict(curious=True, naps=True)),
    "kangaroo": ("Kanguru", "Kangaroo", 1.05, 10, 2.2, .5, 1.75, "", None, dict(shy=2.5, naps=True)), "ibis": ("Ibis", "Ibis", 1.0, 9, 1.2, .35, 1.2, "bird", None, dict(shy=2.5)), "penguin": ("Penguin Afrika", "African Penguin", 1.15, 7, .8, .3, 1.1, "seal", None, dict(curious=True)),
    "ostrich": ("Burung Unta", "Ostrich", 1.0, 11, 2.2, .7, 2.4, "", [.7, 1.4, .9], dict(shy=2.5)), "emu": ("Emu", "Emu", 1.0, 11, 2.2, .65, 2.1, "", [.7, 1.2, .9], dict(curious=True)), "kiwi": ("Kiwi", "Kiwi", 1.3, 7, 1.2, .3, .9, "bird", None, dict(shy=2.5, naps=True)),
    "crane": ("Bangau Mahkota Merah", "Red-crowned Crane", 1.05, 8, 1.0, .45, 1.6, "bird", None, dict(shy=2.5)), "magpie": ("Magpie", "Magpie", 1.5, 10, 1.8, .25, .7, "bird", None, dict(shy=2.5)), "duck": ("Bebek", "Duck", 1.2, 7, 1.0, .3, .8, "bird", None, S), "swan": ("Angsa Putih", "Swan", 1.0, 7, .9, .4, 1.2, "bird", None, S),
    "goose": ("Angsa Kanada", "Canada Goose", 1.0, 8, 1.1, .4, 1.15, "bird", None, dict(curious=True)), "flamingo": ("Flamingo", "Flamingo", 1.0, 7, .9, .4, 1.7, "bird", None, dict(shy=2.5)), "toucan": ("Tukan", "Toucan", 1.35, 9, 1.5, .3, .8, "bird", None, dict(curious=True)), "pigeon": ("Merpati", "Pigeon", 1.4, 10, 1.4, .25, .65, "bird", None, dict(shy=2)),
    "peacock": ("Merak", "Peacock", 1.0, 8, 1.0, .5, 1.5, "bird", None, S), "seagull": ("Camar", "Seagull", 1.4, 10, 1.6, .28, .7, "bird", None, dict(shy=2)), "kea": ("Kea", "Kea", 1.35, 9, 1.5, .3, .7, "bird", None, dict(curious=True)), "turkey": ("Kalkun", "Turkey", 1.1, 8, 1.1, .4, 1.1, "bird", None, S),
    "cat": ("Kucing", "Cat", 1.15, 8, 1.7, .35, .75, "cat", None, dict(naps=True, curious=True)), "chicken": ("Ayam Jago", "Rooster", 1.0, 8, 1.3, .3, .8, "chicken", None, S), "monkey": ("Kera Barbary", "Barbary Macaque", 1.15, 8, 1.8, .4, 1.05, "monkey", None, dict(shy=3, naps=True)),
    "camel": ("Unta", "Camel", .95, 7, 1.0, 1.1, 2.3, "camel", [.9, 1.9, 2.1], S), "horse": ("Kuda", "Horse", .95, 7, 1.3, 1.05, 1.9, "horse", [.8, 1.7, 2.0], S), "cow": ("Sapi", "Cow", .95, 7, .8, 1.05, 1.7, "cow", [.9, 1.4, 2.0], S),
}


def entry(kind, home, call, name=None):
    n, e, scale, roam, speed, radius, height, sound, solid, more = KIND[kind]
    big = radius > .6; m = MODELS.get(kind); leg = m["hips"][0][1] if m else {"cat": .2, "chicken": .2, "monkey": .37, "camel": 1.0, "horse": 1.0, "cow": .74}[kind]
    out = {"id": kind, "name": name or n, "model": kind, "scale": scale, "home": [home[0], 0, home[1]], "roam": roam, "speed": speed, "radius": radius, "height": height, "legs": round(leg, 2),
           "bow": 1.0 if big else .6, "peck": .004 if big else .006, "stride": round(min(max(4.2 / max(leg, .1) ** .8, 4.5), 14), 1), "call": call}
    if sound: out["sound"] = sound
    if solid: out["solid"] = solid
    out.update(more); return out


def write():
    out = {"animal " + k: {"body": m["body"].p, "head": m["head"].p, "leg": m["leg"].p, "neck": [round(v, 3) for v in m["neck"]], "hips": [[round(v, 3) for v in h] for h in m["hips"]]} for k, m in MODELS.items()}
    json.dump(out, open("data/models/animals.json", "w", encoding="utf-8", newline="\n"), separators=(",", ":")); print(len(out), "animals")


def preview():
    """All of them in one piece, for a look only."""
    out = {}
    for k, m in MODELS.items():
        list_ = list(m["body"].p) + [["x", *m["neck"], 0, 0, 0, 1, 1, 1]] + m["head"].p + [["z"]]
        for h in m["hips"]: list_ += [["x", *h, 0, 0, 0, 1, 1, 1]] + m["leg"].p + [["z"]]
        out["look_" + k] = [["x", 0, 0, 0, 200, 0, 0, 1, 1, 1]] + list_ + [["z"]]
    json.dump(out, open("data/models/preview.json", "w"))
    return ";".join("look_%s:#ffffff" % k for k in MODELS)


if __name__ == "__main__":
    import sys
    write()
    if "preview" in sys.argv: open(sys.argv[2], "w", newline="").write(preview())
