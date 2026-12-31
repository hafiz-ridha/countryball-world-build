"""Draws the buttons of a Switch controller as a small font (assets/fonts/buttons.ttf).
Letters are cut out of the game's own font.   python tools/make_button_font.py"""
import struct, math
src = open('assets/fonts/OpenSans_SemiBold.ttf', 'rb').read()
n = struct.unpack_from('>H', src, 4)[0]
T = {src[12+i*16:16+i*16]: struct.unpack_from('>II', src, 20+i*16) for i in range(n)}
off = lambda t: T[t][0]
UPM = struct.unpack_from('>H', src, off(b'head')+18)[0]
long_loca = struct.unpack_from('>h', src, off(b'head')+50)[0]
def gid(ch):
    c = off(b'cmap')
    for i in range(struct.unpack_from('>H', src, c+2)[0]):
        s = c + struct.unpack_from('>I', src, c+8+i*8)[0]
        if struct.unpack_from('>H', src, s)[0] == 4:
            seg = struct.unpack_from('>H', src, s+6)[0]//2
            for k in range(seg):
                end = struct.unpack_from('>H', src, s+14+k*2)[0]
                if ch <= end:
                    a = s+16+seg*2
                    start, delta = (struct.unpack_from('>H', src, a+j*seg*2+k*2)[0] for j in (0, 1))
                    ro_at = a+seg*4+k*2; ro = struct.unpack_from('>H', src, ro_at)[0]
                    if ch < start: return 0
                    return (ch+delta) & 0xffff if ro == 0 else (struct.unpack_from('>H', src, ro_at+ro+(ch-start)*2)[0]+delta) & 0xffff
def outline(ch):
    g = gid(ord(ch)); l = off(b'loca')
    a = struct.unpack_from('>I', src, l+g*4)[0] if long_loca else struct.unpack_from('>H', src, l+g*2)[0]*2
    p = off(b'glyf')+a; nc = struct.unpack_from('>h', src, p)[0]; assert nc > 0
    ends = struct.unpack_from('>%dH' % nc, src, p+10); q = p+10+nc*2; q += 2+struct.unpack_from('>H', src, q)[0]
    N = ends[-1]+1; fl = []
    while len(fl) < N:
        f = src[q]; q += 1; fl.append(f)
        if f & 8: fl += [f]*src[q]; q += 1
    co = []
    for short, same in ((2, 16), (4, 32)):
        v = 0; r = []
        for f in fl:
            if f & short: v += src[q] if f & same else -src[q]; q += 1
            elif not f & same: v += struct.unpack_from('>h', src, q)[0]; q += 2
            r.append(v)
        co.append(r)
    out = []; s = 0
    for e in ends:
        pts = [(co[0][i], co[1][i], fl[i] & 1) for i in range(s, e+1)]; s = e+1
        full = []
        for i, a in enumerate(pts):
            b = pts[(i+1) % len(pts)]; full.append(a)
            if not a[2] and not b[2]: full.append(((a[0]+b[0])/2, (a[1]+b[1])/2, 1))
        k = next(i for i, a in enumerate(full) if a[2]); full = full[k:]+full[:k]+[full[k]]
        flat = []; i = 0
        while i < len(full)-1:
            if full[i+1][2]: flat.append(full[i][:2]); i += 1
            else:
                a, c, b = full[i], full[i+1], full[i+2]
                for t in range(6):
                    t /= 6; flat.append(tuple((1-t)**2*a[j]+2*t*(1-t)*c[j]+t*t*b[j] for j in (0, 1)))
                i += 2
        out.append(flat)
    return out
K = 1000.0/UPM
CX, CY = 480, 330
def circle(r, cx=CX, cy=CY, m=40): return [(cx+r*math.sin(2*math.pi*i/m), cy+r*math.cos(2*math.pi*i/m)) for i in range(m)]
def pill(w, h, r):
    p = []
    for sx, sy, a0 in ((1, 1, 0), (1, -1, 90), (-1, -1, 180), (-1, 1, 270)):
        for i in range(7):
            a = math.radians(a0+15*i); p.append((CX+sx*(w-r)+r*math.sin(a), CY+sy*(h-r)+r*math.cos(a)))
    return p
def poly(p): return [(CX+x, CY+y) for x, y in p]
def text(s, size, dy=0):
    x = 0; cs = []
    for ch in s:
        o = [[(a*K*size, b*K*size) for a, b in c] for c in outline(ch)]
        lo = min(a for c in o for a, b in c); hi = max(a for c in o for a, b in c)
        cs += [[(a-lo+x, b) for a, b in c] for c in o]; x += hi-lo+50*size
    x -= 50*size; top = max(b for c in cs for a, b in c); low = min(b for c in cs for a, b in c)
    return [[(a-x/2+CX, b-(top+low)/2+CY+dy) for a, b in c][::-1] for c in cs]
def cross(a, w): return [(-w, a), (w, a), (w, w), (a, w), (a, -w), (w, -w), (w, -a), (-w, -a), (-w, -w), (-a, -w), (-a, w), (-w, w)]
def bar(w, h): return [(-w, -h), (w, -h), (w, h), (-w, h)]           # a hole
def pad(d=None):
    g = [poly(cross(430, 155))]
    if d is None: return g+[poly(cross(120, 45)[::-1])]
    g.append(poly(cross(375, 100)[::-1]))
    arm = [(-100, 60), (-100, 375), (100, 375), (100, 60)]
    for _ in range({'up': 0, 'right': 1, 'down': 2, 'left': 3}[d]): arm = [(y, -x) for x, y in arm]
    return g+[poly(arm)]
def stick(s, press):
    g = [circle(450), circle(385)[::-1], circle(300)]+text(s, .55)
    if press: g = [circle(330, cy=CY-90), ]+text(s, .55, -90)+[poly([(-150, 470), (150, 470), (0, 290)])]
    return g
G = [circle(440)+[], ]
glyphs = [[circle(440)]+text(c, .82) for c in 'ABXY']
glyphs += [[pill(430, 330, 170)]+text(c, .72) for c in ('L', 'R', 'ZL', 'ZR')]
glyphs += [[circle(440), poly([p for p in cross(260, 62)[::-1]])], [circle(440), poly(bar(260, 62))]]
glyphs += [stick('L', 0), stick('R', 0), stick('L', 1), stick('R', 1), pad(), pad('up'), pad('down'), pad('left'), pad('right')]
glyphs = [[]]+glyphs
ADV = 960
glyf = b''; loca = [0]; boxes = []
mp = mc = 0
for g in glyphs:
    d = b''
    if g:
        pts = [(round(x), round(y)) for c in g for x, y in c]; xs, ys = zip(*pts)
        mp = max(mp, len(pts)); mc = max(mc, len(g)); e = []; t = -1
        for c in g: t += len(c); e.append(t)
        d = struct.pack('>5h', len(g), min(xs), min(ys), max(xs), max(ys))+struct.pack('>%dH' % len(e), *e)+b'\0\0'+b'\1'*len(pts)
        for v in (xs, ys):
            last = 0
            for a in v: d += struct.pack('>h', a-last); last = a
        d += b'\0'*(-len(d) % 4)
    glyf += d; loca.append(len(glyf))
N = len(glyphs); first = 0xE100; last = first+N-2
cm = struct.pack('>HHHI', 0, 1, 3, 1)[:4]+struct.pack('>HHI', 3, 1, 12)
sub = struct.pack('>HHHHHHH', 4, 32, 0, 4, 4, 1, 0)+struct.pack('>HHHHH', last, 0xffff, 0, first, 0xffff)+struct.pack('>HHHH', (1-first) & 0xffff, 1, 0, 0)
name = 'CountryballButtons'.encode('utf-16-be')
nm = struct.pack('>HHH', 0, 4, 6+48)+b''.join(struct.pack('>6H', 3, 1, 0x409, i, len(name), 0) for i in (1, 3, 4, 6))+name
tab = {
 b'head': struct.pack('>IIIIHHQQhhhhHHhhh', 0x10000, 0x10000, 0, 0x5F0F3CF5, 3, 1000, 0, 0, 0, -200, ADV, 800, 0, 8, 2, 1, 0),
 b'hhea': struct.pack('>IhhhHhhhhhhhhhhhH', 0x10000, 800, -200, 0, ADV, 0, 0, ADV, 1, 0, 0, 0, 0, 0, 0, 0, N),
 b'maxp': struct.pack('>IHHHHHHHHHHHHHH', 0x10000, N, mp, mc, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
 b'hmtx': struct.pack('>Hh', ADV, 0)*N, b'loca': struct.pack('>%dI' % len(loca), *loca), b'glyf': glyf, b'cmap': cm+sub, b'name': nm,
 b'post': struct.pack('>IIhhIIIII', 0x30000, 0, 0, 0, 0, 0, 0, 0, 0),
 b'OS/2': struct.pack('>HhHHH', 0, ADV, 400, 5, 0)+bytes(22)+bytes(10)+bytes(16)+b'CBWB'+struct.pack('>HHH', 64, first, last)+struct.pack('>hhhHH', 800, -200, 0, 800, 200),
}
k = len(tab); body = b''; dirs = b''; at = 12+16*k
for t in sorted(tab):
    d = tab[t]; pd = d+b'\0'*(-len(d) % 4)
    dirs += t+struct.pack('>III', sum(struct.unpack('>%dI' % (len(pd)//4), pd)) & 0xffffffff, at+len(body), len(d)); body += pd
open('assets/fonts/buttons.ttf', 'wb').write(struct.pack('>IHHHH', 0x10000, k, 128, 3, k*16-128)+dirs+body)
print(N-1, 'buttons')
