"""Cuts the cover picture of the owner (tools/source/cover.webp) into the boot
splash, the start screen, the logo and the icons. Run: python tools/make_brand.py"""
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SRC = Image.open("tools/source/cover.webp").convert("RGB")
W, H = 1600, 900

# ---- the picture without its button, which the game draws itself
art = np.asarray(SRC.crop((0, 0, 1364, 941))).astype(float)
x0, x1, y0, y1 = 412, 1036, 788, 892
strip = art[y1:941, 430:1010]; n = y1 - y0; hole = art[y0:y1, x0:x1].copy()
for top, shift in [(-20, 90), (18, 310), (56, 200)]:
    patch = np.tile(np.hstack([strip, strip[:, ::-1]]), (1, 2, 1))[:, shift:shift + x1 - x0]
    for r in range(len(patch)):
        if 0 <= top + r < n:
            t = min(1, (r + 1) / 11) if top > -20 else 1
            hole[top + r] = hole[top + r] * (1 - t) + patch[r] * t
fade = np.minimum(1, np.minimum(np.arange(n) + 1, np.arange(n)[::-1] + 1) / 9)[:, None, None]
hole = hole * fade + art[y0:y1, x0:x1] * (1 - fade)
edge = np.minimum(np.arange(x1 - x0), np.arange(x1 - x0)[::-1]) / 14
art[y0:y1, x0:x1] = art[y0:y1, x0:x1] * (1 - np.clip(edge, 0, 1))[None, :, None] + hole * np.clip(edge, 0, 1)[None, :, None]
art = art[0:920]
# ---- widened to 16:9: a little everywhere, more towards the sides
xs = np.arange(1364); mid = 745.0
rate = 1.04 + np.where(xs < mid, .30 * np.clip((mid - xs - 300) / 445, 0, 1), .62 * np.clip((xs - mid - 330) / 289, 0, 1))
place = np.cumsum(rate); place = (place - place[0]) / (place[-1] - place[0]) * (920 * 16 / 9 - 1)
cols = np.interp(np.arange(round(920 * 16 / 9)), place, xs); a = np.floor(cols).astype(int); b = np.minimum(a + 1, 1363); f = (cols - a)[None, :, None]
wide = Image.fromarray(np.clip(art[:, a] * (1 - f) + art[:, b] * f, 0, 255).astype("uint8"))
wide.resize((W, H), Image.LANCZOS).save("assets/branding/splash.png", optimize=True)

# ---- the logo, cut out along its white edge
box = (425, 4, 1115, 446); logo = SRC.crop(box); p = np.asarray(logo).astype(int); h, w = p.shape[:2]
white = (p.min(2) > 226)
seen = np.zeros((h, w), bool); todo = deque([(0, x) for x in range(w)] + [(h - 1, x) for x in range(w)] + [(y, 0) for y in range(h)] + [(y, w - 1) for y in range(h)])
while todo:
    y, x = todo.popleft()
    if 0 <= y < h and 0 <= x < w and not seen[y, x] and not white[y, x]:
        seen[y, x] = True; todo.extend([(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)])
# Only the largest piece is the logo, the rest are clouds.
left = ~seen; best = None
for y, x in zip(*np.nonzero(left)):
    if left[y, x]:
        piece = []; left[y, x] = False; todo = deque([(y, x)])
        while todo:
            y, x = todo.popleft(); piece.append((y, x))
            for v, u in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= v < h and 0 <= u < w and left[v, u]:
                    left[v, u] = False; todo.append((v, u))
        if best is None or len(piece) > len(best): best = piece
keep = np.zeros((h, w), "uint8"); keep[tuple(np.array(best).T)] = 255
mask = Image.fromarray(keep).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.GaussianBlur(.8))
logo.putalpha(mask); logo = logo.crop(mask.getbbox()); print("logo", logo.size); logo.save("assets/branding/logo_1200.png")

# ---- the icon: rounded for computers, a full square for the console
card = SRC.crop((1387, 583, 1664, 868)); N = 1024; R = 48; cw, ch = card.size; c = np.asarray(card)
Y, X = np.mgrid[0:ch, 0:cw].astype(float)
cx, cy = np.clip(X, R, cw - 1 - R), np.clip(Y, R, ch - 1 - R); d = np.hypot(X - cx, Y - cy); k = np.where(d > R - 3, (R - 3) / np.maximum(d, 1), 1)
full = Image.fromarray(c[np.round(cy + (Y - cy) * k).astype(int), np.round(cx + (X - cx) * k).astype(int)]).resize((N, N), Image.LANCZOS)
full.save("assets/branding/icon_1024.png"); small = full.resize((256, 256), Image.LANCZOS).filter(ImageFilter.UnsharpMask(1, 60, 2)); small.save("assets/icon.jpg", quality=95, progressive=False, subsampling=0)
hide = Image.new("L", (N, N), 0); ImageDraw.Draw(hide).rounded_rectangle((8, 8, N - 9, N - 9), 170, fill=255)
full.putalpha(hide); full = full.resize((256, 256), Image.LANCZOS); full.save("assets/branding/icon_256.png"); full.save("assets/icon.png")
