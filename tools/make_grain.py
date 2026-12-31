"""Writes assets/textures/grain.png, the one texture of the landscape. It tiles.
Red: large soft patches. Green: fine strokes. Blue: cells, for foam and sparkle."""
import numpy as np
from PIL import Image

N = 256; r = np.random.default_rng(7)


def soft(cells_x, cells_y):
    grid = r.random((cells_y, cells_x)); y, x = np.mgrid[0:N, 0:N]
    u, v = x * cells_x / N, y * cells_y / N; i, j = u.astype(int), v.astype(int); a, b = u - i, v - j
    a, b = a * a * (3 - 2 * a), b * b * (3 - 2 * b); g = lambda q, p: grid[q % cells_y, p % cells_x]
    return (g(j, i) * (1 - a) + g(j, i + 1) * a) * (1 - b) + (g(j + 1, i) * (1 - a) + g(j + 1, i + 1) * a) * b


def level(a): return (a - a.min()) / (a.max() - a.min())


red = level(soft(4, 4) + soft(8, 8) * .5 + soft(16, 16) * .22)
green = level(soft(24, 40) * .7 + soft(64, 96) * .6 + soft(8, 8) * .3)
points = r.random((44, 2)) * N; y, x = np.mgrid[0:N, 0:N]; near = np.full((N, N, 2), 1e9)
for px, py in points:
    dx, dy = np.abs(x - px), np.abs(y - py); d = np.hypot(np.minimum(dx, N - dx), np.minimum(dy, N - dy))
    near[..., 1] = np.where(d < near[..., 0], near[..., 0], np.minimum(near[..., 1], d)); near[..., 0] = np.minimum(near[..., 0], d)
blue = 1 - np.clip((near[..., 1] - near[..., 0]) / 16, 0, 1)
Image.fromarray((np.dstack([red, green, blue]) * 255).astype("uint8")).save("assets/textures/grain.png")
