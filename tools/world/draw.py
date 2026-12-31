"""Pen for the models in data/models: every call adds one part. What the parts
mean is told in scripts/architecture/drawn_models.gd. Fronts face +z, metres."""
import json, math


def n(v):
    v = round(float(v), 3)
    return int(v) if v == int(v) else v


class Pen:
    def __init__(self):
        self.p = []

    def add(self, *a):
        self.p.append([n(v) if isinstance(v, (int, float)) and not isinstance(v, bool) else v for v in a])
        return self

    # Simple bodies. y is always the underside.
    def box(self, x, y, z, w, h, d, c, solid=False): return self.add(*(["b", x, y, z, w, h, d, c] + ([1] if solid else [])))
    def fru(self, x, y, z, bw, bd, tw, td, h, c): return self.add("f", x, y, z, bw, bd, tw, td, h, c)
    def cyl(self, x, y, z, r, tr, h, c, s=8, solid=False): return self.add(*(["c", x, y, z, r, tr, h, s, c] + ([1] if solid else [])))
    def blob(self, x, y, z, rx, ry, rz, c, wob=0, seed=1): return self.add("o", x, y, z, rx, ry, rz, c, wob, seed)
    def beam(self, x0, y0, z0, x1, y1, z1, t, c): return self.add("l", x0, y0, z0, x1, y1, z1, t, c)
    def face(self, pts, inside, c): return self.add("p", [[n(v) for v in q] for q in pts], [n(v) for v in inside], c)
    def sheet(self, pts, c, back=None): return self.add(*(["pp", [[n(v) for v in q] for q in pts], c] + ([back] if back else [])))
    def solid(self, x, y, z, w, h, d): return self.add("S", x, y, z, w, h, d)
    # Parts of buildings.
    def wing(self, x, y, z, w, h, d, c, floors=1, kind="sash", free=(0,)): return self.add("g", x, y, z, w, h, d, c, floors, kind, list(free))
    def roof(self, kind, x, y, z, w, d, h, c="t", wall="#f6f2e8"): return self.add("r", kind, x, y, z, w, d, h, c, wall)
    def door(self, x, z, c, double=False, y=0): return self.add("d", x, z, c, bool(double), y)
    def shop(self, x, z, w, c): return self.add("s", x, z, w, c)
    def awning(self, x, y, z, w, c, deep=1.2): return self.add("a", x, y, z, w, c, deep)
    def arcade(self, x, z, w, h, k, c, y=0): return self.add("k", x, z, w, h, k, c, y)
    def dome(self, x, y, z, r, c, tip="#d9a441"): return self.add("m", x, y, z, r, c, tip)
    def sign(self, x, y, z, w, h, c, icon): return self.add("n", x, y, z, w, h, c, icon)
    def icon(self, name, x, y, z, r, c="#f6f2e8"): return self.add("i", name, x, y, z, r, c)
    def balcony(self, x, y, z, w, c): return self.add("y", x, y, z, w, c)
    def columns(self, z, x0, x1, k, y, h, c, r=.16): return self.add("u", z, x0, x1, k, y, h, c, r)
    def stairs(self, x, z, w, k, c="#a9a59b"): return self.add("e", x, z, w, k, c)
    def pane(self, side, x, y, z, hw, hd, u, up, w, h, c, out=.03): return self.add("q", side, x, y, z, hw, hd, u, up, w, h, c, out)
    def table(self, x, z, c): return self.add("t", x, z, c)
    def tree(self, x, z, h, kind="round"): return self.add("v", x, z, h, kind)
    def wheels(self, x, r, zs, thick=.16): return self.add("w", x, r, [n(z) for z in zs], thick)
    def style(self, code): return self.add("Y", code)
    def push(self, x=0, y=0, z=0, yaw=0, pitch=0, roll=0, sx=1, sy=None, sz=None):
        return self.add("x", x, y, z, yaw, pitch, roll, sx, sx if sy is None else sy, sx if sz is None else sz)
    def pop(self): return self.add("z")

    def ring(self, x, y, z, r, thick, c, k=10, axis="y", a0=0., a1=math.tau):
        """A hoop of beams; axis is where it looks."""
        for i in range(k):
            a, b = a0 + (a1 - a0) * i / k, a0 + (a1 - a0) * (i + 1) / k
            if axis == "y": self.beam(x + math.cos(a) * r, y, z + math.sin(a) * r, x + math.cos(b) * r, y, z + math.sin(b) * r, thick, c)
            elif axis == "z": self.beam(x + math.cos(a) * r, y + math.sin(a) * r, z, x + math.cos(b) * r, y + math.sin(b) * r, z, thick, c)
            else: self.beam(x, y + math.sin(a) * r, z + math.cos(a) * r, x, y + math.sin(b) * r, z + math.cos(b) * r, thick, c)
        return self

    def reach(self):
        """Rough bounds of the simple parts, to compare with a footprint."""
        x = z = 0
        depth = 0
        for p in self.p:
            depth += (p[0] == "x") - (p[0] == "z")
            if depth == 0 and p[0] == "b":
                x, z = max(x, abs(p[1]) + p[4] / 2), max(z, abs(p[3]) + p[6] / 2)
            if depth == 0 and p[0] in ("g",):
                x, z = max(x, abs(p[1]) + p[4] / 2), max(z, abs(p[3]) + p[6] / 2)
        return x, z


def save(path, models):
    text = ",\n".join(json.dumps(k) + ":" + json.dumps(v.p if isinstance(v, Pen) else v, separators=(",", ":"), ensure_ascii=False) for k, v in models.items())
    open(path, "w", encoding="utf-8", newline="\n").write("{\n" + text + "\n}\n")
