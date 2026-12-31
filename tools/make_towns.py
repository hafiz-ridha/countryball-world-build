"""Writes data/countries/<country>_starter.json: the first village of version 1
(kept in tools/source) and new districts to the west, east and north of it.
Every placement is checked against the same rules as in the game."""
import json, math, random, sys

AREA = (-80, -84, 80, 28)


class Town:
    def __init__(self, country, mirror):
        self.country, self.mirror = country, mirror
        self.cat = {i["id"]: i for i in json.load(open("data/architecture/%s.json" % country, encoding="utf-8"))["items"]}
        self.objects, self.boxes, self.missed = [], [], []
        self.r = random.Random(country)
        self.keep = []
        for s in json.load(open("tools/source/%s_starter.json" % country, encoding="utf-8"))["objects"]:
            self.objects.append(s)
            self.boxes.append(self.box(s))

    def box(self, s):
        w, d = self.cat[s["item"]]["footprint"]
        a = math.radians(s["rotation"])
        c, n = abs(math.cos(a)), abs(math.sin(a))
        x, _, z = s["position"]
        hw, hd = (w * c + d * n) / 2, (w * n + d * c) / 2
        return x - hw, z - hd, x + hw, z + hd, self.cat[s["item"]]["layer"]

    @staticmethod
    def clash(a, b):
        if "overhead" in (a, b):
            return not (a in ("road", "pavement") or b in ("road", "pavement"))
        return {a, b} != {"prop", "pavement"}

    def put(self, item, x, z, turn=0, color=None, must=False):
        """`x` and `turn` are given for the unmirrored town."""
        if item not in self.cat:
            return False
        if self.mirror:
            x, turn = -x, -turn
        turn %= 360
        c = self.cat[item]
        if c.get("placement") == "grid" and "grid" not in c:
            # The same grid of 2 m as in the game.
            w, d = c["footprint"] if turn % 180 == 0 else c["footprint"][::-1]
            fit = lambda v, size: round((v - size / 2) / 2 + 1e-6) * 2 + size / 2
            x, z = fit(x, w), fit(z, d)
        if color is None:
            color = self.r.randrange(len(c["colors"])) if c["layer"] in ("structure",) and c["category"] != "transport" else 0
        s = {"item": item, "position": [round(x, 2), 0, round(z, 2)], "rotation": turn, "color": color % len(c["colors"])}
        b = self.box(s)
        ok = b[0] >= AREA[0] and b[1] >= AREA[1] and b[2] <= AREA[2] and b[3] <= AREA[3]
        for o in self.boxes:
            if ok and b[0] < o[2] - .01 and o[0] < b[2] - .01 and b[1] < o[3] - .01 and o[1] < b[3] - .01 and self.clash(b[4], o[4]):
                ok = False
        if ok and b[4] != "road" and b[4] != "pavement":
            for k in self.keep:
                if b[0] < k[2] and k[0] < b[2] and b[1] < k[3] and k[1] < b[3]:
                    ok = False
        if ok:
            self.objects.append(s)
            self.boxes.append(b)
        elif must:
            self.missed.append((item, x, z))
        return ok

    def road(self, x0, z0, x1, z1, item="avenue"):
        """Avenue from tile to tile; x are multiples of 4, z are 2 more."""
        x, z = x0, z0
        while True:
            self.put(item, x, z)
            if (x, z) == (x1, z1):
                break
            x += 4 * ((x1 > x) - (x1 < x))
            z += 4 * ((z1 > z) - (z1 < z))

    def row(self, x0, x1, front, items, facing=0, gap=2):
        """Buildings side by side whose fronts stand on one line. Facing 0 looks
        south, 180 north; for 90 and 270 (east, west) the row runs along z."""
        items = [i for i in items if i in self.cat]
        if sum(self.cat[i]["footprint"][0] for i in items) + gap * (len(items) - 1) > x1 - x0:
            gap = 0
        while items and sum(self.cat[i]["footprint"][0] for i in items) + gap * (len(items) - 1) > x1 - x0:
            self.missed.append((items.pop(), "row", front))
        free = (x1 - x0) - sum(self.cat[i]["footprint"][0] for i in items)
        step = max(gap, int(free / max(len(items), 1) / 2) * 2)
        at = x0 + int((free - step * (len(items) - 1)) / 4) * 2
        for i in items:
            w, d = self.cat[i]["footprint"]
            u = at + w / 2
            if facing == 0:
                self.put(i, u, front - d / 2, 0, must=True)
            elif facing == 180:
                self.put(i, u, front + d / 2, 180, must=True)
            elif facing == 90:
                self.put(i, front - d / 2, u, 90, must=True)
            else:
                self.put(i, front + d / 2, u, 270, must=True)
            at += w + step

    def line(self, items, x0, z0, x1, z1, step, turn=0):
        n = int(max(abs(x1 - x0), abs(z1 - z0)) / step)
        for i in range(n + 1):
            t = i / max(n, 1)
            self.put(items[i % len(items)], x0 + (x1 - x0) * t, z0 + (z1 - z0) * t, turn)

    def scatter(self, items, x0, z0, x1, z1, n, room=2.2):
        for _ in range(n * 6):
            x, z = self.r.uniform(x0, x1), self.r.uniform(z0, z1)
            mx = -x if self.mirror else x
            if all(math.hypot(mx - (b[0] + b[2]) / 2, z - (b[1] + b[3]) / 2) > room for b in self.boxes if b[4] == "prop"):
                if self.put(self.r.choice(items), x, z, self.r.randrange(24) * 15):
                    n -= 1
                    if n == 0:
                        return

    def save(self):
        if self.missed:
            print("  missed", self.missed)
        text = ",\n".join("\t\t" + json.dumps(o) for o in self.objects)
        open("data/countries/%s_starter.json" % self.country, "w", newline="\n").write('{\n\t"objects": [\n%s\n\t]\n}\n' % text)
        structures = [o for o in self.objects if self.cat[o["item"]]["layer"] == "structure"]
        print(self.country, len(self.objects), "objects,", len(structures), "structures of", len({o["item"] for o in structures}), "kinds")


def grid(t):
    """The ring of avenues round the village, and the two district squares."""
    t.road(-72, 2, -40, 2); t.road(40, 2, 72, 2)
    t.road(-72, 22, -40, 22); t.road(40, 22, 72, 22)
    for x in (-48, 48):
        t.road(x, 6, x, 18); t.road(x, -2, x, -50)
    for x in (-72, 72):
        t.road(x, 6, x, 18); t.road(x, -2, x, -50)
    t.road(-72, -54, 72, -54); t.road(-68, -34, 68, -34)
    t.road(0, -38, 0, -50); t.road(0, -58, 0, -66)
    # One way round a garden where the middle avenue meets the ring.
    cut = lambda o: not (o["item"] == "avenue" and abs(o["position"][0]) < 5 and abs(o["position"][2] + 34) < 5)
    t.objects = [o for o in t.objects if cut(o)]
    t.boxes = [t.box(o) for o in t.objects]
    t.put("roundabout", 0, -34, 0, must=True)
    # Crossings where people walk from one district to the next.
    for x, z in ((-60, 2), (60, 2), (-60, 22), (60, 22), (-24, -34), (24, -34), (-48, -18), (48, -18), (-60, -34), (60, -34), (-24, -54), (24, -54), (-72, 10), (72, 10)):
        turn = 0
        for k, o in enumerate(t.objects):
            mx = -x if t.mirror else x
            if o["item"] == "avenue" and o["position"][0] == mx and o["position"][2] == z:
                o["item"] = "avenue_cross"
    for x, z, turn in ((-56, -1, 0), (56, -1, 0), (-14, -37, 180), (32, -37, 180), (-56, 25, 180), (56, 25, 180), (-30, -51, 0), (30, -51, 0)):
        t.put("bus_stop", x, z, turn, must=True)
    for x, z in ((-44, 14), (44, 14), (-44, -26), (44, -26), (-12, -30), (12, -30)):
        t.put("parking", x, z, 0, must=True)


def dress(t, trees, lamps, extra):
    """Lamps, trees and small things along the new streets."""
    for z in (-0.7, 4.7, 19.3, 24.7):
        for x in range(-68, 69, 12):
            if abs(x) > 42:
                t.put(lamps[0], x, z)
                t.put(trees[0], x + 6 * (1 if x > 0 else -1), z)
    for z in (-31.2, -36.7, -51.3, -56.8):
        for i, x in enumerate(range(-66, 67, 11)):
            t.put(lamps[i % 2], x, z)
            t.put(trees[i % len(trees)], x + 5.5, z)
    for x in (-74.8, -69.2, -50.8, -45.2, 45.2, 50.8, 69.2, 74.8):
        for i, z in enumerate(range(-46, 20, 11)):
            t.put(trees[(i + 1) % len(trees)] if i % 2 else lamps[0], x, z)
    small = ["trash_bins", "hydrant", "signpost", "mailbox", "flower_pots", "bench", "planter", "bollards"] + extra
    k = 0
    for z in (-0.8, -31.4, -36.8, -51.4):
        for x in range(-65, 66, 13):
            if abs(x) > 44 or z < -30:
                t.put(small[k % len(small)], x, z, 0 if z in (-0.8, -31.4, -51.4) else 180); k += 1


def paths(t, plan):
    for item, x0, z0, x1, z1 in plan:
        w, d = t.cat[item]["footprint"]
        z = z0
        while z < z1:
            x = x0
            while x < x1:
                t.put(item, x + w / 2, z + d / 2, 0, 0)
                x += w
            z += d


def airport(t):
    """North of the city: five pieces of runway and what belongs to it."""
    for x in (-32, -16, 0, 16, 32):
        t.put("runway", x, -76, 90, must=True)
    t.put("airport_terminal", -13, -64, 0, must=True)
    t.put("control_tower", 6, -66, 0, must=True)
    t.put("parked_plane", 16, -65, 180)
    t.put("hangar", 30, -64, 180, must=True)
    t.put("helipad", 42, -64, 0)
    t.put("parking", 4, -58, 0); t.put("parking", 4, -62, 0)
    t.put("windsock", -44, -70, 0); t.put("windsock", 44, -70, 0)


def railway(t):
    """The line from the west to the east, over or across the avenues, with a
    station in each quarter."""
    raised = "guideway" in t.cat and any(o["item"] == "guideway" for o in t.objects)
    t.objects = [o for o in t.objects if not (o["item"] == "parking" and o["position"][2] == -26)]
    if not raised:
        for o in t.objects:
            if o["item"] == "avenue" and o["position"][2] == -26: o["item"] = "rail_crossing"; o["color"] = 0
    t.boxes = [t.box(o) for o in t.objects]
    for x in (-44, 44): t.put("parking", x, -10, 0, must=True)
    for side in (-1, 1):
        x = 42 if raised else 41
        while x < 80:
            road = min(abs(x - 48), abs(x - 72)) < 3
            if raised: t.put("guideway_span" if road else "guideway", side * x, -25, 90, must=True)
            elif not road: t.put("rail", side * x, -25, 90, must=True)
            x += 4 if raised else 2
        t.put("raised_station" if raised else "station", side * 60, -22, 180, must=True)
    # The line through the village gets its second station at the other end.
    for o in t.objects:
        if o["item"] == "qasr": o["position"][0] += 2  # room for the platform
    t.boxes = [t.box(o) for o in t.objects]
    keep, t.keep = t.keep, []
    if raised and not any(t.put("raised_station", x, z, turn) for x, turn in ((-6, 270), (-12, 90)) for z in (-14, -12, -16, -10, -8, -18, -6)): t.missed.append(("second station",))
    t.keep = keep


def build(country, mirror, plan):
    t = Town(country, mirror)
    # The way into the village and its open squares stay free.
    grid(t)
    railway(t)
    # Something to drive, right where the game begins and in every district.
    drives = [i for i in t.cat if i.startswith("drive_")]
    k = 0
    for x, z, turn in ((4.4, 18.6, 0), (-5.6, 18.6, 0), (41, 6.5, 0), (-41, 6.5, 0), (43.5, -22, 0), (-43.5, -22, 0), (-9, -31, 90), (17, -31, 90), (9, 18.6, 0), (-3, 25.8, 90), (8, 25.8, 90)):
        for dx in (0, 1.5, -1.5, 3, -3, 5, -5, 7, -7):
            if t.put(drives[k % len(drives)], x + dx, z, turn, (k * 3) % 8):
                k += 1
                break
    print("  vehicles", k)
    plan(t)
    t.save()
    return t


def common(t, p):
    """The same street plan everywhere; `p` says what stands where."""
    # West: homes round a park.
    t.row(-68, -52, -2, p["w_south"], 0)
    t.row(-72, -48, -58, p["w_north"], 0)
    paths(t, [("plaza", -62, -18, -58, -14)])
    t.put(p["w_middle"][0], -60, -16, 0)
    for item, x, z, turn in p["w_park"]:
        t.put(item, x, z, turn)
    t.row(-68, -56, 18, p["w_low"], 0)
    t.row(-32, 0, -76, p["w_edge"], 90)
    # East: shops and sports.
    t.row(52, 68, -2, p["e_south"], 0)
    t.row(50, 72, -58, p["e_north"], 0)
    for item, x, z, turn in p["e_middle"]:
        t.put(item, x, z, turn, must=True)
    t.row(56, 68, 18, p["e_low"], 0)
    # North: the city, on both sides of the middle avenue.
    t.row(-44, -6, -38, p["n_west"], 0)
    t.row(6, 44, -38, p["n_east"], 0)
    t.row(-68, -52, -38, p["n_far_west"], 0)
    t.row(52, 68, -38, p["n_far_east"], 0)
    airport(t)
    dress(t, p["trees"], p["lamps"], p["extra"])
    # Odds and ends where there is room left.
    t.scatter(p["yard"], -68, -30, -52, -2, 14)
    t.scatter(p["yard"], 52, -30, 68, -2, 10)
    t.scatter(p["yard"], -68, 5, -52, 19, 6)
    t.scatter(p["yard"], 52, 5, 68, 19, 6)
    t.scatter(p["wild"], -80, -60, -75, 28, 16, 3)
    t.scatter(p["wild"], 75, -60, 80, 28, 16, 3)
    t.scatter(p["wild"], -45, -30, -42, 28, 9, 3)
    t.scatter(p["wild"], 42, -30, 45, 28, 9, 3)
    t.scatter(p["wild"], -78, -70, -34, -57, 14, 3)
    t.scatter(p["wild"], 40, -58, 78, -57, 6, 3)
    t.scatter(p["yard"], -44, -50, 44, -37, 16)


def indonesia(t):
    common(t, dict(
        w_south=["family_house", "small_house"], w_north=["rumah_panggung", "small_house"], w_middle=["fountain"],
        w_park=[("playground", -65, -14.5, 0), ("rumah_betawi", -54, -15, 270), ("swing", -57, -19.5, 0), ("picnic_table", -66, -14.6, 0)],
        w_low=["terrace_row"], w_edge=[],
        e_south=["bakery", "minimarket"], e_north=["hotel"], e_middle=[("football_pitch", 60, -13, 0)],
        e_low=["rumah_makan"],
        n_west=["city_hall", "library", "office_mid"], n_east=["school", "hospital"],
        n_far_west=["honai", "ice_cream"], n_far_east=["factory"],
        trees=["banyan", "coconut_palm", "flower_pots"], lamps=["street_lamp", "twin_lamp"],
        extra=["penjor", "kain_batik", "post_clock", "bike_rack", "vending"],
        yard=["flower_bed", "bench", "flower_pots", "topiary", "banana", "planter", "food_cart", "bird_bath"],
        wild=["coconut_palm", "banyan", "banana", "rock", "coconut_palm"]))
    t.put("gapura", -40 - 2, 25, 90)
    t.put("bedug", 20, -36.9, 0)
    t.put("wind_turbine", 78, -44, 0); t.put("wind_turbine", 78, -36, 0); t.put("lighthouse", 78, 23, 0)
    t.put("fishing_pond", -76, -10, 90); t.put("solar_field", 76, -8, 90)


def malaysia(t):
    common(t, dict(
        w_south=["rumah_melaka", "ice_cream"], w_north=["banglo", "small_house"], w_middle=["fountain"],
        w_park=[("playground", -65, -14.5, 0), ("wakaf", -54, -16, 270), ("swing", -57, -19.5, 0), ("gasing", -66, -14.4, 0)],
        w_low=["terrace_row"], w_edge=[],
        e_south=["restaurant", "bakery"], e_north=["hawker"], e_middle=[("badminton_court", 64, -15, 0), ("toyshop", 55, -15, 90)],
        e_low=["cinema"],
        n_west=["hotel", "bank", "office_glass"], n_east=["school", "clinic", "library"],
        n_far_west=["farmhouse"], n_far_east=["fire_station"],
        trees=["rain_tree", "coconut_palm", "hibiscus"], lamps=["street_lamp", "twin_lamp"],
        extra=["pelita", "gong", "post_clock", "bike_rack", "vending"],
        yard=["flower_bed", "bench", "hibiscus", "topiary", "planter", "food_cart", "bunga_manggar", "bird_bath"],
        wild=["jungle_tree", "rain_tree", "banana", "rock", "coconut_palm"]))
    t.put("wind_turbine", 78, -44, 0); t.put("lighthouse", 78, 23, 0)
    t.put("fishing_pond", -76, -10, 90); t.put("solar_field", 76, -8, 90)


def saudi_arabia(t):
    common(t, dict(
        w_south=["rumah_taif", "ice_cream"], w_north=["rumah_asir", "small_house"], w_middle=["fountain"],
        w_park=[("playground", -65, -14.5, 0), ("majlis", -54, -16, 270), ("unta", -57, -20, 0), ("well", -66, -14, 0)],
        w_low=["terrace_row"], w_edge=[],
        e_south=["restaurant", "toko_parfum"], e_north=["souq_beratap"], e_middle=[("football_pitch", 60, -15, 0)],
        e_low=["observatory"],
        n_west=["hotel", "museum", "walkup"], n_east=["university", "clinic"],
        n_far_west=["farmhouse"], n_far_east=["charging", "water_tower"],
        trees=["date_palm", "acacia", "lavender"], lamps=["street_lamp", "twin_lamp"],
        extra=["fanous", "post_clock", "vending", "tempat_elang"],
        yard=["flower_bed", "bench", "lavender", "date_palm", "planter", "food_cart", "mabkhara", "date_palm"],
        wild=["date_palm", "acacia", "desert_shrub", "sandstone", "desert_shrub", "rock"]))
    t.put("solar_field", 76, -8, 90); t.put("solar_field", 76, -20, 90); t.put("wind_turbine", 78, -44, 0)
    t.put("gerbang_najdi", 42, 25, 90); t.put("fishing_pond", -76, -10, 90)


for name, mirror, plan in (("indonesia", False, indonesia), ("malaysia", True, malaysia), ("saudi_arabia", False, saudi_arabia)):
    build(name, mirror, plan)
