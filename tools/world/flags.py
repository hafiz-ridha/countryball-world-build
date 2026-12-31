"""National flags from simple shapes, for the ball (texture round a sphere),
for icons and for the flag on a pole. Coordinates: x 0..w, y 0..1 from the top."""
import math

W, R = "#fbf8f1", "#c8102e"


def star(cx, cy, r, c, k=5, inner=.382, turn=0):
    pts = []
    for i in range(k * 2):
        a = -math.pi / 2 + turn + math.pi * i / k
        q = r if i % 2 == 0 else r * inner
        pts.append((cx + math.cos(a) * q, cy + math.sin(a) * q))
    return ("poly", pts, c)


def rect(x, y, w, h, c): return ("poly", [(x, y), (x + w, y), (x + w, y + h), (x, y + h)], c)
def disc(x, y, r, c): return ("disc", (x, y, r), c)


def bands(w, colors, vertical=False):
    k = sum(b for _, b in colors); at = 0; out = []
    for c, b in colors:
        out.append(rect(at / k * w, 0, b / k * w, 1, c) if vertical else rect(0, at / k, w, b / k, c)); at += b
    return out


def union(x, y, w, h):
    """The Union Flag inside a rectangle."""
    blue, red = "#012169", R
    out = [rect(x, y, w, h, blue)]
    def strip(a, b, half, c, shift=0):
        dx, dy = b[0] - a[0], b[1] - a[1]
        l = math.hypot(dx, dy); nx, ny = -dy / l, dx / l
        p = [(a[0] + nx * (half + shift), a[1] + ny * (half + shift)), (b[0] + nx * (half + shift), b[1] + ny * (half + shift)),
             (b[0] + nx * (shift - half), b[1] + ny * (shift - half)), (a[0] + nx * (shift - half), a[1] + ny * (shift - half))]
        return ("poly", clip(p, x, y, w, h), c)
    m = (x + w / 2, y + h / 2)
    corners = [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]
    for c in corners: out.append(strip(c, m, h * .1, W))
    for c in corners: out.append(strip(c, m, h * .033, red, -h * .034))
    out += [rect(x + w / 2 - h / 6, y, h / 3, h, W), rect(x, y + h / 3, w, h / 3, W), rect(x + w / 2 - h / 10, y, h / 5, h, red), rect(x, y + h * .4, w, h * .2, red)]
    return out


def clip(p, x, y, w, h):
    for axis, limit, sign in ((0, x, 1), (0, x + w, -1), (1, y, 1), (1, y + h, -1)):
        out = []
        for i, a in enumerate(p):
            b = p[(i + 1) % len(p)]
            ina, inb = (a[axis] - limit) * sign >= -1e-9, (b[axis] - limit) * sign >= -1e-9
            if ina: out.append(a)
            if ina != inb:
                t = (limit - a[axis]) / (b[axis] - a[axis])
                out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
        p = out
    return p


LEAF = [(0, -.5), (.09, -.33), (.2, -.38), (.16, -.12), (.3, -.27), (.33, -.19), (.48, -.21), (.43, -.06), (.5, -.01), (.24, .2), (.27, .3), (.03, .27), (.04, .5)]


def shapes(code, w):
    m = w / 2
    if code == "PS": return bands(w, [("#1d1d1f", 1), (W, 1), ("#14803c", 1)]) + [("poly", [(0, 0), (w / 3, .5), (0, 1)], "#d8232e")]
    if code == "JP": return [rect(0, 0, w, 1, W), disc(m, .5, .3, "#bc002d")]
    if code == "KR":
        out = [rect(0, 0, w, 1, W)]
        a = math.atan2(2, 3); r = .25
        half = [(m + math.cos(a + math.pi + math.pi * i / 16) * r, .5 + math.sin(a + math.pi + math.pi * i / 16) * r) for i in range(17)]
        out += [disc(m, .5, r, "#0f64cd"), ("poly", half, "#cd2e3a"),
                disc(m - math.cos(a) * r / 2, .5 - math.sin(a) * r / 2, r / 2, "#cd2e3a"), disc(m + math.cos(a) * r / 2, .5 + math.sin(a) * r / 2, r / 2, "#0f64cd")]
        for sx, sy, bars in ((-1, -1, (1, 1, 1)), (1, 1, (0, 0, 0)), (1, -1, (0, 1, 0)), (-1, 1, (1, 0, 1))):
            ux, uy = sx * math.cos(a) , sy * math.sin(a)      # outwards
            tx, ty = -uy, ux
            for i, whole in enumerate(bars):
                d = .4 + (i - 1) * .062
                cx, cy = m + ux * d, .5 + uy * d
                for s0, s1 in (((-.125, .125),) if whole else ((-.125, -.012), (.012, .125))):
                    out.append(("poly", [(cx + tx * s0 + ux * -.021, cy + ty * s0 + uy * -.021), (cx + tx * s1 + ux * -.021, cy + ty * s1 + uy * -.021),
                                         (cx + tx * s1 + ux * .021, cy + ty * s1 + uy * .021), (cx + tx * s0 + ux * .021, cy + ty * s0 + uy * .021)], "#1d1d1f"))
        return out
    if code == "SG":
        out = bands(w, [("#ee2536", 1), (W, 1)])
        x = w * .19
        out += [disc(x, .25, .185, W), disc(x + .065, .25, .185, "#ee2536")]
        for i in range(5):
            a = -math.pi / 2 + math.tau * i / 5
            out.append(star(x + .125 + math.cos(a) * .085, .25 + math.sin(a) * .085, .038, W))
        return out
    if code == "TH": return bands(w, [("#a51931", 1), (W, 1), ("#2d2a4a", 2), (W, 1), ("#a51931", 1)])
    if code == "CN":
        out = [rect(0, 0, w, 1, "#de2910"), star(w * .167, .25, .15, "#ffde00")]
        for x, y in ((.333, .1), (.4, .2), (.4, .35), (.333, .45)): out.append(star(w * x, y, .05, "#ffde00", turn=math.atan2(.25 - y, (.167 - x) * w) + math.pi / 2))
        return out
    if code == "TR": return [rect(0, 0, w, 1, "#e30a17"), disc(w * .33, .5, .25, W), disc(w * .33 + .0625, .5, .2, "#e30a17"), star(w * .33 + .33, .5, .125, W, turn=-math.pi / 10 + math.radians(-72))]
    if code == "AE": return bands(w, [("#00843d", 1), (W, 1), ("#1d1d1f", 1)]) + [rect(0, 0, w / 4, 1, "#c8102e")]
    if code == "EG":
        g = "#c09300"
        out = bands(w, [("#ce1126", 1), (W, 1), ("#1d1d1f", 1)])
        out += [("poly", [(m - .035, .37), (m + .035, .37), (m + .06, .62), (m - .06, .62)], g), disc(m + .012, .37, .028, g)]
        for s in (-1, 1): out.append(("poly", [(m + s * .02, .42), (m + s * .115, .37), (m + s * .125, .59), (m + s * .085, .6), (m + s * .05, .53)], g))
        out += [rect(m - .075, .62, .15, .028, g), ("poly", [(m - .03, .44), (m + .03, .44), (m + .024, .54), (m, .57), (m - .024, .54)], W)]
        return out
    if code == "MA":
        out = [rect(0, 0, w, 1, "#c1272d")]
        p = [(m + math.cos(-math.pi / 2 + math.tau * i / 5) * .27, .5 + math.sin(-math.pi / 2 + math.tau * i / 5) * .27) for i in range(5)]
        for i in range(5):
            a, b = p[i], p[(i + 2) % 5]; l = math.hypot(b[0] - a[0], b[1] - a[1]); nx, ny = -(b[1] - a[1]) / l * .019, (b[0] - a[0]) / l * .019
            out.append(("poly", [(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], "#006233"))
        return out
    if code == "ZA":
        k = w / 1.5
        def y(h, c, x0):   # the Y shape with half thickness h
            s = h * 1.2
            return [rect(m * .62, .5 - h, w - m * .62, 2 * h, c), ("poly", [(x0, -s * 1.0), (x0 + s * 1.0, 0), (m * .62 + h, .5 - h * .55), (m * .62 + h, .5 + h * .55), (x0 + s, 1), (x0, 1 + s), (-.001, 1), (-.001, 1 - s * 1.05), (m * .62 - h * 1.35, .5), (-.001, s * 1.05), (-.001, 0)], c)]
        clipd = lambda s: ("poly", clip(s[1], 0, 0, w, 1), s[2])
        out = [rect(0, 0, w, .5, "#e03c31"), rect(0, .5, w, .5, "#001489")]
        def band(h, c):
            out.append(rect(w * .36, .5 - h, w * .64, 2 * h, c))
            q = h * 1.22
            for s in (-1, 1):
                a, b = (0, .5 + s * .5), (w * .4, .5)
                dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy); nx, ny = -dy / l * h, dx / l * h
                e = .3
                out.append(("poly", clip([(a[0] - dx * e + nx, a[1] - dy * e + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - dx * e - nx, a[1] - dy * e - ny)], 0, 0, w, 1), c))
        band(.167, W)
        # Gold on the inner side of the Y, green on top, black in the wedge.
        out.append(("poly", [(0, .2), (w * .25, .5), (0, .8)], "#ffb81c"))
        band(.1, "#007749")
        out.append(("poly", [(0, .12), (w * .315, .5), (0, .88)], "#ffb81c"))
        out.append(("poly", [(0, .2), (w * .25, .5), (0, .8)], "#1d1d1f"))
        return out
    if code == "GB": return union(0, 0, w, 1)
    if code == "FR": return bands(w, [("#1f3f8f", 1), (W, 1), ("#e1343f", 1)], True)
    if code == "IT": return bands(w, [("#008c45", 1), (W, 1), ("#cd212a", 1)], True)
    if code == "CH": return [rect(0, 0, w, 1, "#da291c"), rect(m - .3, .4, .6, .2, W), rect(m - .1, .2, .2, .6, W)]
    if code == "US":
        out = [rect(0, i / 13, w, 1 / 13 + .001, "#b31942" if i % 2 == 0 else W) for i in range(13)]
        cw, ch = w * .4, 7 / 13
        out.append(rect(0, 0, cw, ch, "#0a3161"))
        for r in range(9):
            for c in range(6 - r % 2): out.append(star(cw * (c * 2 + 1 + r % 2) / 12, ch * (r + 1) / 10, .026, W))
        return out
    if code == "CA":
        s = .8
        leaf = [(m + x * s, .5 + y * s) for x, y in LEAF] + [(m - x * s, .5 + y * s) for x, y in reversed(LEAF[1:])]
        return bands(w, [("#d52b1e", 1), (W, 2), ("#d52b1e", 1)], True) + [("poly", leaf, "#d52b1e")]
    if code == "MX":
        out = bands(w, [("#006341", 1), (W, 1), ("#c8102e", 1)], True)
        b, g = "#8a5a2b", "#5f8f3f"
        out += [("poly", [(m - .03, .4), (m + .04, .37), (m + .1, .44), (m + .1, .55), (m + .02, .6), (m - .05, .55)], b), disc(m - .035, .39, .035, b), ("poly", [(m - .07, .39), (m - .1, .41), (m - .06, .415)], "#e2b23c")]
        out += [("poly", [(m + .02, .45), (m + .13, .38), (m + .14, .56), (m + .06, .57)], "#6b4220"), ("poly", [(m - .1, .6), (m + .1, .6), (m + .07, .64), (m - .07, .64)], g)]
        for i in range(9):
            a = math.pi * (.08 + .84 * i / 8); out.append(disc(m + math.cos(a) * .15, .53 + math.sin(a) * .14, .02, g))
        return out
    if code == "BR":
        out = [rect(0, 0, w, 1, "#009739"), ("poly", [(m, .085), (w - .1, .5), (m, .915), (.1, .5)], "#fedd00"), disc(m, .5, .25, "#012169")]
        top = [(m + math.cos(a) * .62 - .1, 1.05 + math.sin(a) * .62) for a in [math.radians(-125 + i * 6) for i in range(13)]]
        arc = lambda rr: [(m - .06 + math.cos(math.radians(-122 + i * 5.2)) * rr, .99 + math.sin(math.radians(-122 + i * 5.2)) * rr) for i in range(13)]
        up, low = arc(.545), arc(.495)
        inside = [(x, y) for x, y in up if math.hypot(x - m, y - .5) < .252]; inside2 = [(x, y) for x, y in low if math.hypot(x - m, y - .5) < .252]
        out.append(("poly", inside + inside2[::-1], W))
        for x, y in ((-.15, .06), (-.1, .12), (-.02, .1), (.05, .13), (.11, .08), (-.05, .17), (.02, .19), (.1, -.08), (-.13, .0), (.15, .02), (.06, .06), (-.03, .04)): out.append(star(m + x, .5 + y, .017, W))
        return out
    if code == "AR":
        g = "#f6b40e"
        return bands(w, [("#75aadb", 1), (W, 1), ("#75aadb", 1)]) + [star(m, .5, .135, g, 16, .62), disc(m, .5, .078, "#fccb3f"), star(m, .5, .1, g, 16, .72)]
    if code in ("AU", "NZ"):
        out = [rect(0, 0, w, 1, "#012169")] + union(0, 0, w / 2, .5)
        if code == "AU":
            out.append(star(w / 4, .75, .15, W, 7, .45))
            for x, y, r, k in ((.75, .167, .072, 7), (.625, .4375, .072, 7), (.75, .833, .072, 7), (.861, .37, .072, 7), (.8, .541, .042, 5)): out.append(star(w * x, y, r, W, k, .45))
        else:
            for x, y, r in ((.75, .2, .062), (.655, .43, .068), (.75, .81, .075), (.84, .38, .056)): out += [star(w * x, y, r * 1.35, W), star(w * x, y, r, "#c8102e")]
        return out
    raise KeyError(code)


def svg_part(list_, sx, sy, ox=0):
    out = []
    for kind, data, c in list_:
        if kind == "disc": out.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/>' % (data[0] * sx + ox, data[1] * sy, data[2] * sx, data[2] * sy, c))
        else: out.append('<polygon points="%s" fill="%s"/>' % (" ".join("%.1f,%.1f" % (x * sx + ox, y * sy) for x, y in data), c))
    return "".join(out)


def ball(code):
    """The flag fills the front of the ball, and again its back."""
    s = shapes(code, 1.0) if code not in ("GB", "BR") else shapes(code, 1.25)
    k = 1.0 if code not in ("GB", "BR") else .8
    body = svg_part(s, 512 * k, 512)
    clipd = '<defs><clipPath id="a"><rect width="512" height="512"/></clipPath></defs>'
    part = lambda ox: '<g transform="translate(%d 0)"><g clip-path="url(#a)">%s</g></g>' % (ox, body)
    # nanosvg, which draws this inside the game, knows no clip paths: the middle comes last.
    return '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="512" viewBox="0 0 1024 512">%s%s%s</svg>\n' % (part(-256), part(768), part(256)) if False else \
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="512" viewBox="0 0 1024 512"><g transform="translate(-256 0)">%s</g><g transform="translate(768 0)">%s</g><g transform="translate(256 0)">%s</g></svg>\n' % (body, body, body)


def icon(code):
    s = shapes(code, 1.5)
    return '<svg xmlns="http://www.w3.org/2000/svg" width="384" height="256" viewBox="0 0 384 256">%s</svg>\n' % svg_part(s, 256, 256)


def on_pole(pen, code, x=0, top=5.7, high=1.25):
    """The flag as thin faces beside a pole, seen from both sides."""
    w = 1.5
    for i, (kind, data, c) in enumerate(shapes(code, w)):
        if kind == "disc":
            k = 14
            pts = [(data[0] + math.cos(math.tau * j / k) * data[2], data[1] + math.sin(math.tau * j / k) * data[2]) for j in range(k)]
        else: pts = data
        for side in (-1, 1):
            z = side * (.006 + i * .0012)
            for tri in triangles(pts):
                pen.face([(x + a * high, top - b * high, z) for a, b in tri], (x, top - .6, -side * 9), c)


def triangles(p):
    """Ear clipping; convex shapes stay whole."""
    def area(a, b, c): return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    s = sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p)))
    if s < 0: p = p[::-1]
    p = [q for i, q in enumerate(p) if math.hypot(q[0] - p[i - 1][0], q[1] - p[i - 1][1]) > 1e-6]
    if all(area(p[i - 1], p[i], p[(i + 1) % len(p)]) > -1e-9 for i in range(len(p))): return [p]
    out, p = [], list(p)
    while len(p) > 3:
        for i in range(len(p)):
            a, b, c = p[i - 1], p[i], p[(i + 1) % len(p)]
            if area(a, b, c) > 1e-12 and not any(area(a, b, q) > 0 and area(b, c, q) > 0 and area(c, a, q) > 0 for q in p if q not in (a, b, c)):
                out.append([a, b, c]); p.pop(i); break
        else: break
    return out + [p]


CODES = ["PS", "JP", "KR", "SG", "TH", "CN", "TR", "AE", "EG", "MA", "ZA", "GB", "FR", "IT", "CH", "US", "CA", "MX", "BR", "AR", "AU", "NZ"]

if __name__ == "__main__":
    for c in CODES:
        open("assets/countryballs/flag_%s.svg" % c.lower(), "w", newline="\n").write(ball(c))
        open("assets/countryballs/flag_%s_icon.svg" % c.lower(), "w", newline="\n").write(icon(c))
