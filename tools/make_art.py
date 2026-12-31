"""Draws the icon, the logo and the boot splash with many Countryballs.
Run in the project folder: python tools/make_art.py   (needs numpy and Pillow)
The Earth uses the outlines of the original project's tools/make_globe.py."""
import ast, math, re
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SS = 2                      # everything is drawn larger and scaled down
INK, CREAM, RED, GOLD = (59, 47, 42), (255, 248, 234), (228, 87, 46), (255, 198, 74)
W, H = 900, 600             # flags


def flag(draw, bg='#ffffff'):
    im = Image.new('RGB', (W, H), bg); draw(ImageDraw.Draw(im)); return im


def rows(*c): return flag(lambda d: [d.rectangle([0, H*i/len(c), W, H*(i+1)/len(c)], fill=x) for i, x in enumerate(c)])
def cols(*c): return flag(lambda d: [d.rectangle([W*i/len(c), 0, W*(i+1)/len(c), H], fill=x) for i, x in enumerate(c)])
def disc(d, x, y, r, c): d.ellipse([x-r, y-r, x+r, y+r], fill=c)


def star(d, x, y, r, c, n=5, inner=.382, turn=0):
    d.polygon([(x+(r if i % 2 == 0 else r*inner)*math.sin(math.pi*i/n+turn), y-(r if i % 2 == 0 else r*inner)*math.cos(math.pi*i/n+turn)) for i in range(2*n)], fill=c)


def uk(d):
    for w, c in ((120, '#ffffff'), ):
        d.line([0, 0, W, H], fill=c, width=w); d.line([0, H, W, 0], fill=c, width=w)
    for x0, y0, x1, y1, s in ((0, 0, W/2, H/2, 1), (W, H, W/2, H/2, -1), (0, H, W/2, H/2, -1), (W, 0, W/2, H/2, 1)):
        o = 20*s if (x0 == 0) == (y0 == 0) else 20*s
        d.line([x0, y0+o, x1, y1+o], fill='#c8102e', width=40)
    d.rectangle([0, H/2-100, W, H/2+100], fill='#ffffff'); d.rectangle([W/2-100, 0, W/2+100, H], fill='#ffffff')
    d.rectangle([0, H/2-60, W, H/2+60], fill='#c8102e'); d.rectangle([W/2-60, 0, W/2+60, H], fill='#c8102e')


def usa(d):
    for i in range(13): d.rectangle([0, H*i/13, W, H*(i+1)/13], fill='#b22234' if i % 2 == 0 else '#ffffff')
    d.rectangle([0, 0, W*.42, H*7/13], fill='#3c3b6e')
    for r in range(9):
        for c in range(6 - r % 2): star(d, W*.42*(1+2*c+r % 2)/12, H*7/13*(r+1)/10, 15, '#ffffff')


def brazil(d):
    d.polygon([(W/2, 50), (W-60, H/2), (W/2, H-50), (60, H/2)], fill='#fedd00'); disc(d, W/2, H/2, 140, '#012169')
    d.arc([W/2-330, H/2-30, W/2+230, H/2+530], 240, 312, fill='#ffffff', width=26)


def canada(d):
    d.rectangle([0, 0, W/4, H], fill='#d80621'); d.rectangle([W*.75, 0, W, H], fill='#d80621')
    half = [(0, -200), (38, -130), (76, -150), (56, -38), (112, -96), (126, -62), (190, -72), (168, -8), (200, 14), (108, 84), (120, 118), (10, 102), (14, 200)]
    d.polygon([(W/2+x, H/2+y) for x, y in half]+[(W/2-x, H/2+y) for x, y in half[::-1]], fill='#d80621')


def turkey(d):
    disc(d, 330, 300, 150, '#ffffff'); disc(d, 367, 300, 120, '#e30a17'); star(d, 520, 300, 78, '#ffffff', turn=-math.pi/2)


def singapore(d):
    d.rectangle([0, 0, W, H/2], fill='#ed2939'); disc(d, 200, 150, 110, '#ffffff'); disc(d, 245, 150, 110, '#ed2939')
    for i in range(5): star(d, 285+62*math.sin(2*math.pi*i/5), 152-62*math.cos(2*math.pi*i/5), 24, '#ffffff')


def india(d):
    d.rectangle([0, 0, W, 200], fill='#ff9933'); d.rectangle([0, 400, W, H], fill='#138808')
    d.ellipse([W/2-86, H/2-86, W/2+86, H/2+86], outline='#000080', width=13)
    for i in range(24): a = math.pi*i/12; d.line([W/2, H/2, W/2+80*math.cos(a), H/2+80*math.sin(a)], fill='#000080', width=5)


def palestine(d):
    d.rectangle([0, 0, W, 200], fill='#000000'); d.rectangle([0, 400, W, H], fill='#009736'); d.polygon([(0, 0), (300, 300), (0, 600)], fill='#ee2a35')


def sweden(d): d.rectangle([280, 0, 400, H], fill='#fecc02'); d.rectangle([0, 240, W, 360], fill='#fecc02')
def argentina(d):
    d.rectangle([0, 200, W, 400], fill='#ffffff'); star(d, W/2, H/2, 85, '#f6b40e', 16, .6); disc(d, W/2, H/2, 45, '#f6b40e')


def malaysia():
    im = Image.new('RGB', (1680, 1120)); d = ImageDraw.Draw(im); t = open('assets/countryballs/flag_my_icon.svg').read()
    for m in re.finditer(r'<(rect|circle|polygon) ([^>]*)/>', t):
        a = dict(re.findall(r'(\w+)="([^"]*)"', m.group(2))); f = lambda k: float(a[k])*10
        if m.group(1) == 'rect': d.rectangle([f('x'), f('y'), f('x')+f('width'), f('y')+f('height')], fill=a['fill'])
        elif m.group(1) == 'circle': disc(d, f('cx'), f('cy'), f('r'), a['fill'])
        else: d.polygon([tuple(float(v)*10 for v in p.split(',')) for p in a['points'].split()], fill=a['fill'])
    return im.resize((W, H), Image.LANCZOS)


def saudi():
    """The writing stands whole below the eyes, so nothing covers it."""
    im = Image.open('assets/countryballs/flag_sa_icon.png').convert('RGB'); out = Image.new('RGB', (W, H), im.getpixel((3, 3)))
    small = im.resize((510, 340), Image.LANCZOS); out.paste(small, (W//2-255, 262)); return out


F = {
    'ID': rows('#d8222f', '#fbf8f1'), 'MY': malaysia(), 'SA': saudi(),
    'JP': flag(lambda d: disc(d, W/2, H/2, 180, '#bc002d')), 'DE': rows('#1a1a1a', '#dd0000', '#ffce00'), 'FR': cols('#0055a4', '#ffffff', '#ef4135'),
    'IT': cols('#009246', '#ffffff', '#ce2b37'), 'GB': flag(uk, '#012169'), 'US': flag(usa), 'BR': flag(brazil, '#009c3b'), 'CA': flag(canada),
    'TR': flag(turkey, '#e30a17'), 'SG': flag(singapore), 'IN': flag(india), 'PS': flag(palestine), 'SE': flag(sweden, '#006aa7'),
    'AR': flag(argentina, '#74acdf'), 'TH': flag(lambda d: [d.rectangle([0, a, W, b], fill=c) for a, b, c in ((0, 100, '#a51931'), (200, 400, '#2d2a4a'), (500, 600, '#a51931'))]),
    'NG': cols('#008751', '#ffffff', '#008751'),
}


def earth():
    src = open('../CountryballWorld/tools/make_globe.py', encoding='utf8').read()
    grab = lambda n: ast.literal_eval(re.search(r'^%s = (\{.*?^\})' % n, src, re.S | re.M).group(1))
    im = Image.new('RGB', (2880, 1440), '#4aa8dc'); d = ImageDraw.Draw(im); at = lambda p: [((x+180)*8, (90-y)*8) for x, y in p]
    for p in grab('LAND').values(): d.polygon(at(p), fill='#86c765')
    for parts in grab('COUNTRIES').values():
        for p in parts: d.polygon(at(p), fill=GOLD)
    return im


class Art:
    def __init__(self, w, h):
        self.w, self.h = w, h; self.im = Image.new('RGBA', (w*SS, h*SS), (0, 0, 0, 0)); self.d = ImageDraw.Draw(self.im)

    def poly(self, p, c, line=0):
        p = [(x*SS, y*SS) for x, y in p]; self.d.polygon(p, fill=c)
        if line: self.stroke([(x/SS, y/SS) for x, y in p+p[:1]], INK, line)

    def ell(self, x, y, rx, ry, c): self.d.ellipse([(x-rx)*SS, (y-ry)*SS, (x+rx)*SS, (y+ry)*SS], fill=c)

    def stroke(self, p, c, w):
        p = [(x*SS, y*SS) for x, y in p]; self.d.line(p, fill=c, width=max(1, round(w*SS)), joint='curve'); r = w*SS/2
        for x, y in p: self.d.ellipse([x-r, y-r, x+r, y+r], fill=c)

    def soft(self, x, y, rx, ry, c, blur):
        l = Image.new('RGBA', self.im.size, tuple(c[:3])+(0,)); ImageDraw.Draw(l).ellipse([(x-rx)*SS, (y-ry)*SS, (x+rx)*SS, (y+ry)*SS], fill=c)
        self.im.alpha_composite(l.filter(ImageFilter.GaussianBlur(blur*SS)))

    def ball(self, cx, cy, r, skin, look=(0, 0), tilt=0, mood='open', lon=None):
        """A Countryball: a lit sphere with a flag, eyes and an ink outline."""
        R = r*SS; n = int(R*2+4); g = (np.arange(n)-n/2+.5)/R; x, y = np.meshgrid(g, g); q = x*x+y*y; z = np.sqrt(np.clip(1-q, 0, 1))
        a = math.radians(tilt); u, v = x*math.cos(a)+y*math.sin(a), -x*math.sin(a)+y*math.cos(a)
        tex = np.asarray(skin, float); th, tw = tex.shape[:2]
        if lon is None:
            lat = np.arcsin(np.clip(v, -1, 1)); lo = np.arctan2(u, z)
            px, py = (.5+lo/math.pi*.94)*tw, (.5+lat/math.pi*.94)*th
        else:
            c, s = math.cos(math.radians(lon[1])), math.sin(math.radians(lon[1])); vy, vz = -v*c+z*s, z*c+v*s
            px, py = (.5+lon[0]/360+np.arctan2(u, vz)/2/math.pi)*tw, (.5-np.arcsin(np.clip(vy, -1, 1))/math.pi)*th
        col = tex[np.clip(py, 0, th-1).astype(int), np.clip(px, 0, tw-1).astype(int)]
        lit = np.clip(-x*.42-y*.62+z*.66, -1, 1); shade = .62+.46*np.clip(lit*.5+.5, 0, 1)**.9
        col = col*shade[..., None]+np.array([20, 40, 80])*(1-np.clip(shade, 0, 1))[..., None]*.25
        glow = np.clip(-x*.45-y*.68+z*.58, 0, 1)**26*.55
        col = col*(1-glow[..., None])+255*glow[..., None]
        al = np.clip((1-np.sqrt(q))*R+.5, 0, 1)*255
        face = Image.fromarray(np.dstack([np.clip(col, 0, 255), al]).astype('uint8'), 'RGBA')
        self.ell(cx, cy, r*1.07, r*1.07, INK)
        self.im.alpha_composite(face, (int(cx*SS-n/2), int(cy*SS-n/2)))
        for side in (-1, 1):
            ex, ey = side*r*.34+look[0]*r*.1, -r*.08+look[1]*r*.1
            t = -a; ex, ey = cx+ex*math.cos(t)+ey*math.sin(t), cy-ex*math.sin(t)+ey*math.cos(t)
            if mood == 'happy':
                p = [(ex+r*.2*math.cos(b), ey+r*.08-r*.24*math.sin(b)) for b in (math.pi*i/14 for i in range(15))]
                self.stroke(p, (255, 255, 255), r*.2); self.stroke(p, INK, r*.1); continue
            self.ell(ex, ey, r*.265, r*.315, INK); self.ell(ex, ey, r*.215, r*.265, (255, 255, 255))
            qx, qy = ex+look[0]*r*.09-side*r*.02, ey+look[1]*r*.1+r*.02
            self.ell(qx, qy, r*.125, r*.145, INK); self.ell(qx+r*.045, qy-r*.055, r*.045, r*.045, (255, 255, 255))

    def house(self, x, y, u, wall=CREAM, roof=RED):
        l = u*.09
        self.poly([(x+u*.32, y-u), (x+u*.32, y-u*1.75), (x+u*.58, y-u*1.75), (x+u*.58, y-u)], (201, 181, 150), l)
        self.poly([(x-u*.62, y), (x-u*.62, y-u*.85), (x+u*.62, y-u*.85), (x+u*.62, y)], wall, l)
        self.poly([(x-u, y-u*.78), (x, y-u*1.65), (x+u, y-u*.78)], roof, l)
        self.poly([(x-u*.38, y), (x-u*.38, y-u*.5), (x-u*.02, y-u*.5), (x-u*.02, y)], (138, 90, 56)); self.poly([(x+u*.14, y-u*.58), (x+u*.46, y-u*.58), (x+u*.46, y-u*.28), (x+u*.14, y-u*.28)], GOLD)

    def tree(self, x, y, u):
        self.stroke([(x, y), (x, y-u*.8)], (120, 80, 52), u*.2); self.ell(x, y-u*1.15, u*.62, u*.66, INK); self.ell(x, y-u*1.15, u*.54, u*.58, (92, 170, 88)); self.ell(x-u*.15, y-u*1.3, u*.3, u*.28, (128, 200, 112))

    def cloud(self, x, y, u):
        for dx, dy, r in ((-1, .1, .5), (0, -.15, .75), (.95, .1, .55), (.4, .2, .5), (-.5, .2, .5)): self.ell(x+dx*u, y+dy*u, r*u, r*u*.8, (255, 255, 255, 235))

    def done(self): return self.im.resize((self.w, self.h), Image.LANCZOS)


# Letters in a cell one unit wide and high, y downwards.
GLYPHS = {
    "C": (.8, "M.8,.2A.42,.5 0 1 0 .8,.8"), "O": (.9, "M.45,0A.45,.5 0 1 0 .45,1A.45,.5 0 1 0 .45,0Z"), "I": (.12, "M.06,0V1"),
    "U": (.8, "M0,0V.58A.4,.42 0 0 0 .8,.58V0"), "N": (.78, "M0,1V0L.78,1V0"), "T": (.8, "M0,0H.8M.4,0V1"),
    "R": (.74, "M0,1V0H.4A.29,.29 0 0 1 .4,.58H0M.38,.58L.74,1"), "Y": (.8, "M0,0L.4,.5L.8,0M.4,.5V1"),
    "B": (.72, "M0,.48H.42A.24,.24 0 0 0 .42,0H0V1H.44A.26,.26 0 0 0 .44,.48"), "A": (.84, "M0,1L.42,0L.84,1M.17,.64H.67"),
    "L": (.62, "M0,0V1H.62"), "W": (1.14, "M0,0L.28,1L.57,.25L.86,1L1.14,0"), "D": (.8, "M0,0V1H.3A.5,.5 0 0 0 .3,0Z"), " ": (.3, ""),
}


def lines(path):
    out = []; x = y = 0
    for k, raw in re.findall(r'([MLHVAZ])([^MLHVAZ]*)', path):
        v = [float(t) for t in re.findall(r'-?\d*\.?\d+', raw)]
        if k == 'M': out.append([(v[0], v[1])])
        elif k == 'L': out[-1].append((v[0], v[1]))
        elif k == 'H': out[-1].append((v[0], y))
        elif k == 'V': out[-1].append((x, v[0]))
        elif k == 'Z': out[-1].append(out[-1][0])
        else:
            rx, ry, _, big, sweep, x2, y2 = v; dx, dy = (x-x2)/2/rx, (y-y2)/2/ry; l = dx*dx+dy*dy
            if l > 1: rx *= math.sqrt(l); ry *= math.sqrt(l); dx /= math.sqrt(l); dy /= math.sqrt(l); l = 1
            k2 = math.sqrt(max(0, 1/l-1))*(-1 if big == sweep else 1); cx, cy = k2*dy, -k2*dx
            a, b = math.atan2(dy-cy, dx-cx), math.atan2(-dy-cy, -dx-cx)
            if sweep and b < a: b += 2*math.pi
            if not sweep and b > a: b -= 2*math.pi
            mx, my = (x+x2)/2+cx*rx, (y+y2)/2+cy*ry
            out[-1] += [(mx+rx*math.cos(a+(b-a)*i/24), my+ry*math.sin(a+(b-a)*i/24)) for i in range(1, 25)]
        x, y = out[-1][-1]
    return out


def words(art, text, middle, y, u, gap, colors, skin):
    wide = [1.12 if c == '*' else GLYPHS[c][0] for c in text]; x = middle-(sum(wide)+gap*(len(text)-1))*u/2; todo = []; ball = None
    for c, w, col in zip(text, wide, colors):
        if c == '*': ball = (x+w*u/2, y+u/2, w*u*.54)
        else: todo += [([(x+a*u, y+b*u) for a, b in l], col) for l in lines(GLYPHS[c][1])]
        x += (w+gap)*u
    for l, _ in todo: art.stroke([(a, b+u*.09) for a, b in l], INK, u*.5)
    for l, _ in todo: art.stroke(l, INK, u*.5)
    for l, c in todo: art.stroke(l, c, u*.27)
    if ball: art.ball(*ball, skin, lon=(88, 12))


def title(art, x, y, k, globe):
    words(art, 'COUNTRYBALL', x, y, 74*k, .42, [CREAM]*11, globe)
    words(art, 'W*RLD BUILD', x, y+132*k, 86*k, .38, [GOLD]*6+[(120, 214, 130)]*5, globe)


def sky(w, h, top, low):
    t = np.linspace(0, 1, h)[:, None, None]; a = np.array(top)*(1-t)+np.array(low)*t
    return Image.fromarray(np.dstack([np.repeat(a, w, 1), np.full((h, w), 255)]).astype('uint8'), 'RGBA')


def icon(globe):
    a = Art(1024, 1024); a.im.paste(sky(2048, 2048, (92, 190, 245), (255, 226, 160))); a.d = ImageDraw.Draw(a.im)
    for i in range(14):
        b = 2*math.pi*i/14; c = b+math.pi/14
        l = Image.new('RGBA', a.im.size, (255, 255, 255, 0)); ImageDraw.Draw(l).polygon([(1024, 960), (1024+2200*math.cos(b), 960+2200*math.sin(b)), (1024+2200*math.cos(c), 960+2200*math.sin(c))], fill=(255, 255, 255, 46)); a.im.alpha_composite(l)
    for f, x, y, r, t, m in (('GB', 150, 420, 118, -10, 'open'), ('US', 874, 420, 118, 10, 'open'), ('PS', 262, 200, 112, -8, 'happy'), ('TR', 762, 200, 112, 8, 'open'), ('JP', 512, 128, 112, 0, 'open')):
        a.ball(x, y, r, F[f], (0, .5), t, m)
    a.ball(512, 500, 292, globe, lon=(88, 12))
    for f, x, y, r, t, m in (('BR', 128, 668, 118, -6, 'open'), ('DE', 896, 668, 118, 6, 'happy')): a.ball(x, y, r, F[f], (0, -.2), t, m)
    a.ball(238, 846, 158, F['MY'], (.3, -.3), -5); a.ball(786, 846, 158, F['SA'], (-.3, -.3)); a.ball(512, 852, 172, F['ID'], (0, -.3), 0, 'happy')
    return a.done()


def logo(globe):
    a = Art(1200, 430)
    names = 'BR JP GB MY ID SA PS DE US'.split()
    for i, f in enumerate(names):
        x = 600+(i-4)*112; a.ball(x, 84+abs(i-4)**1.6*2.2, 57, F[f], (0, -.1), 0 if f == 'SA' else (i-4)*2.5, 'happy' if i in (1, 4, 7) else 'open')
    title(a, 600, 140, 1.0, globe)
    return a.done()


def splash(globe):
    a = Art(1280, 720); a.im.paste(sky(2560, 1440, (70, 172, 238), (255, 232, 176))); a.d = ImageDraw.Draw(a.im)
    a.soft(640, 330, 520, 230, (255, 255, 255, 120), 60); a.d = ImageDraw.Draw(a.im)
    for x, y, u in ((130, 110, 46), (1140, 90, 52), (1010, 300, 30), (250, 330, 28)): a.cloud(x, y, u)
    a.ell(640, 1190, 1250, 660, INK); a.ell(640, 1196, 1250, 660, (126, 200, 104))
    for x, y, u, w, r in ((90, 598, 58, CREAM, RED), (238, 566, 52, (255, 224, 170), (70, 130, 190)), (400, 548, 46, CREAM, (110, 170, 90)), (880, 548, 46, (255, 224, 170), RED), (1042, 566, 52, CREAM, (232, 160, 60)), (1190, 598, 58, (214, 236, 250), (70, 130, 190))): a.house(x, y, u, w, r)
    for x, y, u in ((165, 588, 42), (320, 560, 38), (478, 545, 34), (802, 545, 34), (962, 558, 38), (1118, 586, 42)): a.tree(x, y, u)
    back = 'NG IT SE CA AR FR TH IN SG'.split(); front = 'BR GB JP MY ID SA PS TR DE US'.split()
    for i, f in enumerate(back): a.ball(640+(i-4)*132, 560+abs(i-4)*7, 47, F[f], (0, -.3), (i-4)*2, 'happy' if i % 3 == 1 else 'open')
    for i, f in enumerate(front):
        x = 640+(i-4.5)*129; y = 656-(8 if i in (4, 5) else 0); a.soft(x, y+58, 56, 10, (30, 70, 30, 120), 5); a.d = ImageDraw.Draw(a.im)
        a.ball(x, y, 60 if f in ('ID', 'MY', 'SA') else 56, F[f], (0, -.3), 0 if f == 'SA' else (i-4.5)*1.5, 'happy' if i in (2, 4, 8) else 'open')
    title(a, 640, 120, 1.16, globe)
    return a.done().convert('RGB')


if __name__ == '__main__':
    G = earth(); i = icon(G).convert('RGB'); s = i.resize((256, 256), Image.LANCZOS)
    i.save('assets/branding/icon_1024.png'); s.save('assets/branding/icon_256.png'); s.save('assets/icon.png'); s.save('assets/icon.jpg', quality=95, progressive=False, subsampling=0)
    logo(G).save('assets/branding/logo_1200.png'); splash(G).save('assets/branding/splash.png')
