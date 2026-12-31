"""Writes every data file of the 22 new countries from the tables beside it:
python tools/world/make.py (from the project folder)."""
import copy, json, math, os, random, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import local, nature, animals, styles
from asia import C as A
from west import C as B
from americas import C as D
ALL = {**A, **B, **D}
# The tables of the first countries; their scripts stop before they write.
CAT = {}; exec(open("tools/make_catalog.py", encoding="utf-8").read().split("\nfor country, short in")[0], CAT)
TOWNS = {}; exec(open("tools/make_towns.py", encoding="utf-8").read().split("\ndef indonesia(t)")[0], TOWNS)
Town = TOWNS["Town"]
LEFT = {"jp", "gb", "za", "au", "nz", "sg", "th"}
EN = {}


def write(path, data, indent=1):
    open(path, "w", encoding="utf-8", newline="\n").write(json.dumps(data, ensure_ascii=False, indent=indent) + "\n")


# --- What can be built --------------------------------------------------------
SOURCE = {c: {i["id"]: i for i in json.load(open("tools/source/%s.json" % c, encoding="utf-8"))["items"]} for c in ("indonesia", "malaysia", "saudi_arabia")}
BASE = [("indonesia", "avenue avenue_cross road road_cross sidewalk parking bus_stop station rail street_lamp rock bench flower_bed flagpole fountain stage market_stall coconut_palm water_jar".split()),
        ("malaysia", "raised_station guideway guideway_span rain_tree jungle_tree hibiscus banana".split()), ("saudi_arabia", "date_palm acacia desert_shrub lavender sandstone".split())]
PLANTS = {"rain_tree", "jungle_tree", "hibiscus", "banana", "date_palm", "acacia", "desert_shrub", "lavender", "sandstone", "coconut_palm"}
CROSSING = {"id": "rail_crossing", "name": "Perlintasan Kereta", "category": "road", "placement": "grid", "layer": "road", "model": "rail_crossing", "footprint": [4, 4],
            "colors": ["#55585d", "#6b6259"], "grid": 4, "grid_offset": [0, 2], "tile": "railway", "rail": True, "style": "umum"}
CAR, PAINT = [1.7, 3.2], CAT["PAINT"]
DRIVE = {"taxi": ("Taksi", CAR, 11, [-.02, .95, .1], [0, 0, .85]), "car": ("Mobil", CAR, 11, [-.02, .95, .1], [0, 0, .85]), "motorcycle": ("Sepeda Motor", [.9, 2.1], 12, [0, .72, .1], [0, .05, .6]), "bicycle": ("Sepeda", [.7, 1.9], 8, [0, .88, .24], [0, .1, .55]),
         "bus": ("Bus", [1.9, 5.6], 9, [0, 2.2, -1.5], [0, 0, 1.3]), "minibus": ("Minibus", [1.7, 3.8], 10, [0, 1.72, -.5], [0, 0, 1.2]), "bubble": ("Mobil Mungil", [1.5, 3.0], 10, [0, 1.2, 0], [0, 0, .75]),
         "ape": ("Bemo Tiga Roda", [1.4, 3.0], 8, [0, 1.38, -.6], [0, -.65, 1.3]), "scooter": ("Skuter", [.8, 2.0], 11, [0, .8, .2], [0, .05, .55]), "tuktuk": ("Tuktuk", [1.5, 2.6], 9, [0, .75, -.15], [0, 0, .85]),
         "kei_truck": ("Truk Kecil", [1.6, 3.2], 9, [0, 1.42, -.95], [0, -.7, 1.5]), "camper": ("Mobil Kemah", [1.8, 3.6], 9, [0, 2.0, -.6], [0, 0, 1.0]), "suv": ("Mobil Gurun", CAR, 12, [0, 1.35, .1], [0, 0, .8]),
         "pickup": ("Pikap", CAR, 10, [0, 1.3, -.3], [0, -.4, 1.3])}


def catalog(k, c):
    out = []
    for source, names in BASE:
        for name in names:
            if source != "indonesia" or name in ("coconut_palm", "water_jar"):
                used = " ".join([c["trees"], c["yard"], c["wild"], c["woods"]]).split()
                if name in PLANTS and name not in used and not (name == "flower_bed"): continue
                if name in ("raised_station", "guideway", "guideway_span") and not c.get("raised"): continue
            i = copy.deepcopy(SOURCE[source][name])
            i["category"] = CAT["OLD"].get(name, CAT["OLD_BY"].get(i["category"], i["category"])); i["style"] = "umum"
            if name in CAT["OLD_FUN"]: i["fun"] = CAT["OLD_FUN"][name]
            if name in ("stage", "flagpole"): i["model"] = "%s_%s" % (name, k)
            if name == "stage": i["colors"] = ["#ffffff"]
            out.append(i)
    out.append(copy.deepcopy(CROSSING))
    have = {i["id"] for i in out}
    def add(id, category, w, d, colors, name, more, model, layer, style):
        assert id not in have, (k, id)
        have.add(id); more = dict(more); layer = more.pop("layer", layer)
        i = {"id": id, "name": name, "category": category, "placement": "grid" if layer == "structure" else "free", "layer": layer, "model": model, "footprint": [w, d],
             "colors": styles.ROOFS[k] if colors == "roof" else colors, "style": style}
        i.update(more); out.append(i)
    for id, cat, w, d, colors, name, en, more, pen in local.LOCAL[k]:
        EN[name] = en; more = {a: b for a, b in more.items() if a != "venue_like"}
        add(id, cat, w, d, colors, name, more, id, "structure" if w >= 6 or d >= 6 else "prop", "tradisional")
    for id, (pen, name, en, size, colors) in nature.NATURE.items():
        EN[name] = en
        if id in ("rail_crossing",) or id not in " ".join([c["trees"], c["yard"], c["wild"], c["woods"]]).split() + (["snowman", "snow_pine"] if c.get("snowy") else []): continue
        tall = id not in ("agave", "lavender_row", "tulips", "edelweiss_rock", "wheat", "snowman")
        add(id, "nature", size, .9 if id in ("lavender_row", "tulips") else size, colors, name, {"activity": "nap" if tall else "admire"}, id, "prop", "umum")
    for kind, cat, w, d, colors, name, more in CAT["TOWN"]: add(kind, cat, w, d, colors, name, more, "%s_%s" % (k, kind), "structure", "modern")
    for kind, cat, w, d, colors, name, more in CAT["PROPS"]: add(kind, cat, w, d, colors, name, more, kind, "prop", "umum")
    for kind, cat, w, d, colors, name, more in CAT["INFRA"]: add(kind, cat, w, d, colors, name, more, kind, more["layer"], "umum")
    for kind in c["drives"].split() + [x for x in ("bicycle", "bus", "taxi") if x not in c["drives"].split()]:
        name, size, speed, seat, second = DRIVE[kind]
        add("drive_" + kind, "transport", size[0], size[1], PAINT, name, {"drive": dict(speed=speed, width=round(size[0] - .2, 2), length=round(size[1] - .2, 2), seat=seat, second=second, **({"bell": True} if kind == "bicycle" else {}))}, "drive_" + kind, "prop", "umum")
    for i in out:
        area = i["footprint"][0] * i["footprint"][1]; i["size"] = "kecil" if area <= 24 else "sedang" if area <= 90 else "besar"
    order = {x[0]: n for n, x in enumerate(CAT["CATEGORIES"])}; out.sort(key=lambda i: order[i["category"]])
    write("data/architecture/%s.json" % c["key"], {"categories": [{"id": a, "name": b} for a, b in CAT["CATEGORIES"]], "items": out}, "\t")
    return out


# --- The town -----------------------------------------------------------------
class NewTown(Town):
    def __init__(self, k, c, items, mirror):
        self.k, self.c, self.country, self.mirror = k, c, c["key"], mirror
        self.cat = {i["id"]: i for i in items}; self.objects, self.boxes, self.missed = [], [], []; self.r = random.Random(k); self.keep = []

    def one(self, names, x, z, turn=0):
        """The first of these buildings that fits here."""
        for n in names:
            if n in self.cat and self.put(n, x, z, turn): return n
        self.missed.append((names, x, z)); return None

    def store(self, name):
        text = ",\n".join("\t\t" + json.dumps(o) for o in self.objects)
        open("data/countries/%s_%s.json" % (self.country, name), "w", newline="\n").write('{\n\t"objects": [\n%s\n\t]\n}\n' % text)


def size(t, i): return t.cat[i]["footprint"]
def small(t, names, w, d): return [n for n in names if size(t, n)[0] <= w and size(t, n)[1] <= d]


def village(t, homes, shops, sights):
    """The heart: a green with fountain and stage inside a ring of avenue."""
    c = t.c
    t.road(-36, 2, 36, 2); t.road(-36, 22, 36, 22)
    for x in (-36, 36): t.road(x, 6, x, 18)
    t.road(20, 6, 20, 18)
    for o in t.objects:
        if o["position"][0] == 0 and o["position"][2] == 2 or abs(o["position"][0]) == 8 and o["position"][2] == 22 and (o["position"][0] < 0) != t.mirror: o["item"] = "avenue_cross"
    for x in (-1, 1):
        for z in (-7, -5, -3, -1): t.put("sidewalk", x, z)
    rail(t, -40, 40); station(t, -10)
    order = sorted(homes, key=lambda n: -size(t, n)[0] * size(t, n)[1])
    big = small(t, order, 14, 12)[:1]; rest = [n for n in order if n not in big]
    t.one(big + ["mixed_use"], 0, -13)
    pool = small(t, rest, 12, 10) + ["family_house", "small_house"]; pool = pool * 3
    for n, (x, z, turn) in enumerate(((-19, -10, 0), (19, -10, 0), (-34, -14, 0), (34, -14, 0), (-28, 13, 180), (28, 13, 180))): t.one([pool[(n + j) % len(pool)] for j in range(len(pool))] + ["family_house", "small_house"], x, z, turn)
    t.one(small(t, shops, 8, 8) + ["cafe"], 12, 8, 180); t.one(small(t, shops, 8, 8)[1:] + ["bakery", "cafe"], -12, 8, 180)
    t.put("fountain", 0, 14, 0, must=True); t.put("stage", -12, 16, 90, must=True)
    t.put("market_stall", 11, 15, 270, must=True); t.put("market_stall", 15, 15, 90, must=True); t.put("parking", -20, 6); t.put("parking", 28, -2, 0, must=True)
    t.put("bus_stop", -28, -1, 0, must=True); t.put("bus_stop", 4, 25, 180, must=True)
    for x in (-15, -5, 5, 15): t.put("street_lamp", x, -.7); t.put("street_lamp", x, 19.2)
    for x in (-8, 8): t.put("bench", x, -1.2, 180)
    t.put("flagpole", 5.5, -5, 0, must=True)
    trees = c["trees"].split()
    props = [n for n in t.cat if t.cat[n]["style"] == "tradisional" and t.cat[n]["layer"] == "prop"]
    for n, (x, z) in enumerate(((-4.2, -4.6), (4.6, 10.2), (-5, 10.4), (5.4, 17.6), (-6.4, 17.8), (8.4, -5), (-8.6, -5), (17, 17.6), (-16.6, 18), (23.2, 6.2), (-23, 6.2), (12, 24.9))): t.put(props[n % len(props)], x, z, (0, 90, 270, 180)[n % 4] if z > 3 else 0)
    for n, (x, z) in enumerate(((-12, -1), (12, -1), (-26, -4), (25, -4.6), (-32.4, 6), (32.4, 6), (-32.4, 18.6), (32.4, 18.6), (-22, 25.4), (22, 25.4), (-12, 25.6), (14, 26), (-5, -21.6), (5, -21.6))): t.put(trees[n % len(trees)], x, z)
    t.put("flower_bed", -3.4, -1.3); t.put("flower_bed", 3.4, -1.3)


def rail(t, x0, x1):
    """Track along z = -25, on the ground or on piers."""
    raised = t.c.get("raised"); step = 4 if raised else 2; x = x0 + step / 2
    while x < x1:
        road = [o for o in t.objects if abs(o["position"][0] - (-x if t.mirror else x)) < 3 and abs(o["position"][2] + 26) < 2.5 and o["item"] in ("avenue", "rail_crossing")]
        if raised: t.put("guideway_span" if road else "guideway", x, -25, 90, must=True)
        elif not road: t.put("rail", x, -25, 90, must=True)
        x += step


def station(t, x): t.put("raised_station" if t.c.get("raised") else "station", x, -22, 180, must=True)


TOWN_SETS = [
    dict(ws=["terrace_row"], wl=["community_hall"], es=["bakery", "minimarket"], em="football_pitch", el=["cinema"], nw=["city_hall", "library", "office_mid"], ne=["school", "hospital"], fw=["farmhouse", "pharmacy"], fe=["factory"]),
    dict(ws=["walkup"], wl=["terrace_row"], es=["restaurant", "bookshop"], em="tennis_court", el=["theatre"], nw=["hotel", "bank", "office_glass"], ne=["university", "clinic"], fw=["greenhouse", "post_office"], fe=["fire_station"]),
    dict(ws=["courtyard_flats"], wl=["museum"], es=["cafe", "florist"], em="basket_court", el=["aquarium"], nw=["tower_flats", "city_hall", "bank"], ne=["school", "library", "clinic"], fw=["workshop", "ice_cream"], fe=["sports_hall"]),
    dict(ws=["mixed_use"], wl=["hostel"], es=["toyshop", "pharmacy"], em="pool", el=["supermarket"], nw=["museum", "hotel", "office_mid"], ne=["hospital", "kindergarten"], fw=["farm_field"], fe=["market_hall"])]


def town(t, number):
    c, k = t.c, t.k; plan = TOWN_SETS[number % 4]
    here = [i for i in t.cat.values() if i["style"] == "tradisional" and i["layer"] == "structure"]
    homes = [i["id"] for i in here if i["category"] in ("homes",)]; shops = [i["id"] for i in here if i["category"] in ("shops",)]; sights = [i["id"] for i in here if i["category"] not in ("homes", "shops")]
    village(t, homes, shops, sights)
    t.store("village")
    before = t.objects; t.objects = []
    for o in before:
        if o["item"] not in ("rail", "guideway", "guideway_span"): t.objects.append(o)
    t.boxes = [t.box(o) for o in t.objects]
    TOWNS["grid"](t)
    # The track needs the places of two parking lots.
    t.objects = [o for o in t.objects if not (o["item"] == "parking" and o["position"][2] == -26)]
    t.boxes = [t.box(o) for o in t.objects]
    for x in (-44, 44): t.put("parking", x, -10, 0, must=True)
    if not c.get("raised"):
        for o in t.objects:
            if o["item"] == "avenue" and o["position"][2] == -26: o["item"] = "rail_crossing"; o["color"] = 0
        t.boxes = [t.box(o) for o in t.objects]
    rail(t, -80, 80); station(t, -60); station(t, 60)
    drives = [i for i in t.cat if i.startswith("drive_")]; n = 0
    for x, z, turn in ((4.4, 18.3, 0), (-3, 25.8, 90), (41, 7, 0), (-41, 7, 0), (43.5, -20, 0), (-43.5, -20, 0), (-9, -31, 90), (17, -31, 90), (8, 8, 0), (10, 25.8, 90), (62, 19.1, 90), (-62, 19.1, 90)):
        for dx in (0, 1.5, -1.5, 3, -3, 5, -5, 7, -7):
            if t.put(drives[n % len(drives)], x + dx, z, turn, (n * 3) % 8): n += 1; break
    used = {o["item"] for o in t.objects}; left = [i for i in homes + shops + sights if i not in used]
    # West: homes round a park. The widest that are still missing come first.
    deep = [i for i in left if size(t, i)[0] <= 16 and size(t, i)[1] <= 16]
    first = sorted(deep, key=lambda i: -size(t, i)[0] * size(t, i)[1])[:1]
    t.row(-68, -52, -2, first or plan["ws"], 0); left = [i for i in left if i not in first]
    t.put("playground", -64, -16, 0) if not first or size(t, first[0])[1] <= 10 else None
    t.put("picnic_table", -56, -17.6); t.put("swing", -66.4, -18.6)
    t.row(-68, -54, 18, (left[:1] if left and size(t, left[0])[1] <= 12 and size(t, left[0])[0] <= 14 else plan["wl"]), 0); left = left[1:]
    # East: shops and sports.
    t.row(52, 68, -2, plan["es"], 0); t.put(plan["em"], 60, -15, 0, must=True)
    t.row(54, 68, 18, plan["el"] if not left else left[:1], 0); left = left[1:]
    # North: the city, on both sides of the middle avenue.
    t.row(-44, -6, -38, plan["nw"], 0); t.row(6, 44, -38, plan["ne"], 0); t.row(-68, -52, -38, plan["fw"] if len(left) < 1 else left[:1], 0); t.row(52, 68, -38, plan["fe"] if len(left) < 2 else left[1:2], 0)
    TOWNS["airport"](t)
    trees = c["trees"].split(); props = [n for n in t.cat if t.cat[n]["style"] == "tradisional" and t.cat[n]["layer"] == "prop"]
    TOWNS["dress"](t, trees, ["street_lamp", "twin_lamp"], props[:4] + ["post_clock", "bike_rack", "vending"])
    yard = c["yard"].split() + ["flower_bed", "bench", "flower_pots", "topiary", "planter", "food_cart", "bird_bath"] + props[:3]; wild = c["wild"].split()
    for x0, z0, x1, z1, m in ((-68, -23, -52, -2, 9), (52, -23, 68, -2, 7), (-68, 5, -52, 19, 6), (52, 5, 68, 19, 6), (-44, -50, 44, -37, 16)): t.scatter(yard, x0, z0, x1, z1, m)
    for x0, z0, x1, z1, m in ((-80, -60, -75, -28, 8), (75, -60, 80, -28, 8), (-80, -22, -75, 28, 9), (75, -22, 80, 28, 9), (-45, 4, -42, 28, 5), (42, 4, 45, 28, 5), (-78, -70, -34, -57, 14), (46, -70, 78, -57, 8)): t.scatter(wild, x0, z0, x1, z1, m, 3)
    t.put("wind_turbine", 78, -44, 0); t.put("fishing_pond", -76, -12, 90); t.put("solar_field", 76, -8, 90)
    if number % 2 == 0: t.put("lighthouse", 78, 23, 0)
    t.save()


# --- The land round it ---------------------------------------------------------
def land(k, c, number):
    fixed = "fixed" in c["landmark"]; side, style, paints, roofs, low, high = c["city"]; deep = c.get("deep", 0)
    s = {"seed": 40 + number * 7, "colors": {n: c[n] for n in ("grass", "high", "rock", "sand")}, "rolling": c["rolling"]}
    s["colors"]["bank"] = c["sand"]
    if deep: s["deep"] = deep
    if "snow" in c: s["snow"] = c["snow"]
    hills = [dict(zip(("kind", "x", "z", "r", "h"), h)) for h in c["hills"]]
    for h in hills:
        if h["kind"] == "ridge": h["rz"] = h["r"] * .55; h["r"] = h["r"] * 1.1
        if h["kind"] == "mesa": h["rz"] = h["r"] * .6
        if fixed and h["x"] < -90 and h["z"] > -95: h["x"], h["z"] = -118, min(h["z"], -112)
    flats, homes = [], []
    if side == "N": box = dict(x=-62, z=-129, w=124, d=26, columns=12, rows=3); flats.append([0, -116, 65, 16, .4, 13])
    else: box = dict(x=101, z=-76, w=31, d=78, columns=4, rows=9); flats.append([116.5, -37, 17, 41, .4, 12])
    s["city"] = dict(box, style=style, paints=paints.split(), roofs=roofs.split(), low=low, high=high)
    if fixed:
        x, z, turn = c["landmark"]["fixed"]
        if k == "br": s["ramp"] = {"x": -93, "half": 3, "from": 24, "to": -38, "low": .2, "high": 14}; flats += [[-112, -46, 17, 16, 14, 14], [-88, 24, 6, 3, .2, 6, "#cfc4ad"]]
        elif k == "cn": s["ramp"] = {"x": -110, "half": 5, "from": 4, "to": -128, "low": .2, "high": 21}; flats += [[-96, 8, 14, 3, .2, 8, "#cfc4ad"], [-110, 10, 9, 6, .2, 8, "#cfc4ad"]]
        else: flats += [[x, z, 24, 25, .1, 12, "#d6cab0" if k != "eg" else "#e2c48c"], [-84, z, 5, 3, .1, 6, "#cfc4ad"]]
    course = [[96, -122], [90, -92], [93, -60], [89, -28], [92, 4], [90, 34], [94, 60]]
    if c.get("river") == "W" and not fixed: s["river"] = [[-x, z] for x, z in course]
    elif c.get("river"): s["river"] = course
    old = [i[0] for i in local.LOCAL[k] if i[1] == "homes"]; paint = {i[0]: i[4][0] for i in local.LOCAL[k]}
    spots = [] if side == "N" else [(-30, -97, 0), (-6, -98, 0), (20, -97, 0)]
    if not fixed and c.get("river") != "W": spots += [(-98, -22, 90), (-100, 0, 90), (-98, 20, 90)]
    for n, (x, z, turn) in enumerate(spots):
        home = old[n % len(old)]; homes.append([home, paint[home], x, z, turn]); flats.append([x, z, 7, 7, .5, 9])
    s["hills"], s["flats"], s["homes"] = hills, flats, homes
    s["pier"] = [14.4, 31.5, 3.2, 24.5]
    kinds = c["woods"].split(); colour = {i["id"]: i["colors"] for i in ITEMS}
    s["woods"] = []
    for n, kind in enumerate(kinds):
        tones = colour[kind]; share = 3 / len(kinds)
        for x, z, w, d, m in ((-134, -138 - deep, 268, 50 + deep, 44), (84, -88, 50, 118, 20), (-134, -88, 50, 118, 26), (-132, 30, 264, 12, 14)):
            s["woods"].append([kind, tones[(n + (m == 26)) % len(tones)], x, z, w, d, int(m * share) + 1, .25, min(float(c.get("snow", 24)) - 3, 22), 1.15])
    return s


# --- Those who live and drive there --------------------------------------------
FACES = [("round", "soft", "none"), ("sparkle", "none", "blush"), ("sleepy", "thick", "none"), ("big", "curious", "freckles"), ("tall", "soft", "none"), ("wide", "soft", "blush"), ("glance", "brave", "none"), ("dot", "thick", "none"), ("round", "brave", "stripes"), ("big", "shy", "blush")]
SPAWNS = [[-6, 0, 7], [4, 0, 6.2], [-14, 0, -.6], [14.5, 0, -.6], [6, 0, 18], [-60, 0, -.9], [60, 0, -.9], [14, 0, -36.6]]
PACE = [.55, .6, .5, .75, .55, .6, .75, .5]
KIND_OF = {"car": (3, 1.4, 1.3, 5, 1, 0, "Tin tin!", "Mobil"), "black_cab": (3.1, 1.44, 1.5, 4.8, 1, 1, "Tin tin!", "Taksi"), "taxi": (3, 1.4, 1.5, 4.8, 1, 1, "Tin tin!", "Taksi"), "bubble": (2.7, 1.3, 1.3, 4.7, 1, 0, "Tin tin!", "Mobil Mungil"), "suv": (3, 1.4, 1.5, 5, 1, 0, "Tin tin!", "Mobil Besar"),
    "pickup": (3, 1.4, 1.5, 4.8, 1, 0, "Tin tin!", "Pikap"), "truck": (3.1, 1.56, 1.9, 3.8, 0, 0, "Tooot!", "Truk"), "bus": (5.4, 1.66, 2.3, 4.2, 0, 1, "Tooot!", "Bus"), "double_bus": (5.4, 1.7, 3.5, 4.0, 0, 1, "Tooot!", "Bus Tingkat"), "school_bus": (5.4, 1.66, 2.2, 4.0, 0, 1, "Tooot!", "Bus Sekolah"),
    "minibus": (3.7, 1.5, 1.8, 4.4, 1, 1, "Tooot!", "Minibus"), "camper": (3.4, 1.55, 2.2, 4.2, 1, 0, "Tooot!", "Mobil Kemah"), "food_truck": (3.3, 1.55, 2.3, 3.8, 1, 0, "Tooot!", "Truk Makanan"), "kei_truck": (3, 1.35, 1.5, 4.2, 1, 0, "Tin!", "Truk Kecil"), "songthaew": (3.3, 1.5, 1.8, 4.4, 1, 1, "Tin tin!", "Songthaew"),
    "tuktuk": (2.4, 1.3, 1.7, 4.4, 1, 1, "Tet tet!", "Tuktuk"), "ape": (2.6, 1.25, 1.5, 4.0, 1, 0, "Tin!", "Bemo"), "scooter": (1.9, .7, 1.6, 5, 1, 0, "Tin!", "Skuter"), "motorcycle": (1.9, .7, 1.5, 5.2, 1, 0, "Tin!", "Sepeda Motor"), "bicycle": (1.8, .7, 1.6, 3.4, 1, 0, "Kring!", "Sepeda")}
RIDERS = {"motorcycle": [[0, 1.08, .15, .38]], "scooter": [[0, 1.14, .38, .38]], "bicycle": [[0, 1.26, .24, .38]], "tuktuk": [[0, 1.0, -.35, .34], [-.25, 1.1, .6, .3], [.25, 1.1, .6, .3]], "ape": []}
BOATS = {"felucca": ([2, 2, 5.4], [[0, .9, 1.7, .38]]), "dhow": ([2.4, 2.4, 6.2], [[0, 1.0, .3, .38], [.4, 1.0, -1.4, .38]]), "junk": ([2.3, 2.4, 6.2], [[0, .95, .9, .38]]), "longtail": ([1.3, 1.6, 6], [[0, .75, .6, .36], [0, .75, 1.7, .36]]), "gondola": ([1.2, 1.6, 6], [[0, .95, .25, .34], [0, .75, 1.9, .38]]),
    "motorboat": ([2, 1.6, 5], [[-.3, 1.15, .5, .36], [.35, 1.15, 1.3, .36]]), "sailboat": ([2, 2, 5], [[0, .95, 1.7, .38]]), "fishing_boat": ([2.2, 2, 5.4], [[.2, .95, 2.0, .38]]), "trajinera": ([2, 2.4, 5], [[-.55, 1.2, -.6, .36], [.55, 1.2, .5, .36], [0, .95, 2.1, .38]]), "steamer": ([3, 2.6, 8.6], [[-.7, 2.1, -1.8, .38], [.7, 2.1, 2.4, .38]]),
    "canoe": ([1.1, 1.2, 4.5], [[0, .65, -.8, .36], [0, .65, .9, .36]]), "rowboat": ([1.5, 1.2, 3.5], [[0, .8, .55, .38]]), "ferry": ([2.9, 2.2, 9], []), "sampan": ([1.4, 1.4, 4.8], [[0, .75, 1.1, .38]]), "jukung": ([3.2, 1.4, 4.8], [[0, .55, .6, .38]])}
FAR = [[16, 58.6], [-8, 66], [-90, 76], [-122, 84], [-100, 98], [0, 96], [100, 92], [106, 74], [40, 62]]
NEAR = [[-22, 53], [-46, 54], [-62, 62], [-40, 64]]


def split(text): return re.split(r" (?=[a-z_]+:)", text)


def transport(c):
    road, seen = [], set()
    for n, entry in enumerate(split(c["road"])):
        if entry.count(":") == 1: model, color = entry.split(":"); id, name = model, ""
        else:
            parts = entry.split(":")
            if parts[1] == "": id = model = parts[0]; color = parts[2]; name = parts[3] if len(parts) > 3 else ""
            else: id, model, color, name = (parts + [""])[:4]
        length, width, height, speed, parks, stops, horn, plain = KIND_OF[model]
        assert id not in seen; seen.add(id)
        road.append(dict(id=id, name=name.replace("_", " ") or plain, model=model, color=color, length=length, width=width, height=height, speed=speed, parks=bool(parks), stops=bool(stops), horn=horn, riders=RIDERS.get(model, []), national=n < 4))
    rails = []
    for entry in split(c["rail"]):
        model, color, name = entry.split(":"); alone = model == "locomotive"
        car = {"locomotive": "coach"}.get(model, model + "_car"); cab = model if alone else model + "_cab"
        rails.append(dict(id=model + ("_train" if alone else ""), name=name.replace("_", " "), model=cab, car_model=car, both_ends=not alone, color=color, speed=7 if alone else 6.5 if model == "tram" else 8, riders=[]))
    water = []
    for n, entry in enumerate(split(c["water"])):
        parts = [x for x in entry.split(":") if x]; model, color = parts[0], parts[1]
        name = parts[2] if len(parts) > 2 else {"ferry": "Feri", "sampan": "Sampan", "sailboat": "Perahu Layar", "motorboat": "Perahu Motor", "gondola": "Gondola", "felucca": "Felucca", "dhow": "Dhow"}.get(model, model.title())
        box, riders = BOATS[model]
        water.append(dict(id=model + ("" if model not in [w["model"] for w in water] else "_2"), name=name.replace("_", " "), model=model, color=color, speed=2.8 if n == 0 else 1.8, dwell=14 if n == 0 else 18, size=box, riders=riders, points=FAR if n == 0 else NEAR, stops=[0] if n == 0 else [1, 2, 3]))
    air = [dict(id="plane", name="Pesawat", model="plane", color="#f7f7f4", speed=22, first=35, every=75, riders=[], **{"from": [250, 46, -197], "to": [-250, 54, -152]})]
    write("data/transportation/%s.json" % c["key"], dict(road=road, rail=rails, water=water, air=air), "\t")
    return road


def looks(text): return [{"type": a, "color": b} for a, b in (x.split(":") for x in text.split(","))]


def people(k, c):
    npcs = []
    for n, line in enumerate(c["npcs"].splitlines()):
        id, name, things, likes, lines = line.split("|")
        base = {"rest": 1, "chat": 2, "shop": 1, "visit": 1, "wander": 2, "nap": .5, "play": 1, "admire": 1, "wait": 1, "feed": 1, "sport": 1}
        base.update({a: float(b) for a, b in (x.split(":") for x in likes.split(","))})
        npcs.append(dict(id=id, name=name, spawn=SPAWNS[n], speed=PACE[n], accessories=looks(things), likes=base, lines=lines.split("/"), eyes=FACES[n][0], brows=FACES[n][1], cheeks=FACES[n][2]))
    hello = npcs[0]["lines"][0].split("!")[0].strip("¡ ") if "!" in npcs[0]["lines"][0] else "Halo"
    foods = c["foods"]
    data = dict(npcs=npcs, chat=[[hello + "!", hello + "! Apa kabar?"], ["Sudah makan?", "Sudah, %s tadi." % foods[0]], ["Cerah sekali hari ini.", "Ayo jalan-jalan!", "sunny"], ["Ada bangunan baru, lho!", "Wah, aku mau lihat!"], ["Sampai nanti, ya.", "Sampai nanti!"],
            ["Hujannya deras!", "Enaknya minum %s." % foods[4], "rain"], ["Bintangnya banyak malam ini.", "Tenang, ya.", "night"], ["Selamat pagi!", "Pagi! Ayo ke pasar.", "morning"], ["Kabutnya tebal.", "Hati-hati di jalan, ya.", "fog"], ["Kamu mau naik kereta?", "Mau! Kita lihat kota."]],
        comfort=["Jangan sedih, aku ada.", "Semangat, ya!", "Ayo, aku temani."], hush=["Ssst... jangan berisik."],
        moments=dict(rain=["Untung bawa payung!", "Tanaman pasti senang kena hujan."], night=["Belum tidur? Lampu kotanya cantik, ya.", "Dengar, jangkrik bernyanyi."], morning=["Selamat pagi! Udaranya segar.", c["market"] + " sudah buka, lho."],
            fog=["Aku hampir tidak melihat rumahku."], cloudy=["Mendung. Mungkin nanti hujan."], festival=["%s sudah mulai!" % c["festival"], "Musiknya merdu, ayo menari!"], parade=["%s lewat! Ayo ikut!" % c["parade"]],
            market=["Semuanya segar pagi ini!", "Aku mau %s." % foods[1]], night_market=["%s! Wangi %s sampai sini." % (c["night"], foods[2])], snow=["Salju turun! Ayo buat orang-orangan salju.", "Pakai syal, dingin!"]),
        cheers=["Hore!", "Ayo menari!", "Meriah sekali!", hello + "!"], shelter=["Berteduh dulu.", "Deras sekali!", "Tunggu reda, ya."], market=["Aku ambil %s satu." % foods[1], "Buahnya manis tidak?", "Yang ini segar!", "%s, tolong!" % foods[3].capitalize()],
        shop=["%s satu!" % foods[4].capitalize(), "Aku mau %s." % foods[0], "Ada %s?" % foods[2]], knock="Halo, ada orang?", wait_train=["Sebentar lagi sampai.", "Mau ke mana, ya?", "Dengar, palangnya berbunyi!" if not c.get("raised") else "Relnya tinggi sekali!"],
        wait_bus=["Busnya mana, ya?", "Naik %s saja, ah." % c["ride"]], pennant=c["pennants"].split()[0])
    write("data/characters/%s_npcs.json" % c["key"], data)


HOMES = [(-28.5, -20), (30, -20), (-7.5, 11), (-62, 10), (62, 10)]
def beasts(c):
    out = []
    for n, kind in enumerate(c["animals"].split()):
        e = animals.entry(kind, HOMES[n], "", c.get("animal_names", {}).get(kind)); e["call"] = CALLS[kind]
        if kind in ("cow", "holstein") and c["key"] == "argentina": e["name"] = "Sapi Pampas"
        out.append(e)
    write("data/characters/%s_animals.json" % c["key"], {"animals": out})
CALLS = {**{k: "Guk!" for k in "shiba corgi st_bernard jindo kangal xolo".split()}, **{k: "Mbeee!" for k in "sheep goat".split()}, **{k: "Moo!" for k in "holstein highland cow moose".split()}, "gazelle": "...", "springbok": "Hop!", "oryx": "Hmm?", "donkey": "Hii-haw!", "panda": "Nyam nyam.", "elephant": "Prooot!",
    "sika_deer": "Piii!", "rabbit": "...", "otter": "Kwik kwik!", "fox": "Yip!", "hedgehog": "Snif snif.", "squirrel": "Cik cik!", "marmot": "Fiiit!", "beaver": "Krik krik.", "llama": "Mmm~", "capybara": "Pruuut.", "koala": "Zzz...", "quokka": "Hihi!", "tiger_cub": "Raaw!", "kangaroo": "Boing!", "ibis": "Kwaa!", "penguin": "Honk!",
    "ostrich": "Bum bum!", "emu": "Dum dum!", "kiwi": "Kiiwi!", "crane": "Kruuu!", "magpie": "Kak kak!", "duck": "Kwek!", "swan": "Huuu.", "goose": "Honk honk!", "flamingo": "Grak!", "toucan": "Krok krok!", "pigeon": "Kukuruu.", "peacock": "Mee-ow!", "seagull": "Kiaa!", "kea": "Keee-aa!", "turkey": "Gobel gobel!", "cat": "Meong!", "chicken": "Kukuruyuk!", "monkey": "Uu-aa!", "camel": "Nggeeer!", "horse": "Hiihii!"}


def living(c):
    day = json.load(open("data/living/malaysia.json", encoding="utf-8")); s = day["schedule"]
    dry = c["key"] in ("uae", "egypt"); snowy = c.get("snowy", 0)
    weather = {"sunny": 8, "cloudy": 1, "rain": .3, "fog": .3, "dust": 1.6} if dry else {"sunny": 5, "cloudy": 3, "rain": 1.6 if snowy else 2.4, "fog": .8}
    if snowy: weather["snow"] = snowy
    elif c["key"] in ("japan", "south_korea", "united_kingdom", "united_states"): weather["snow"] = .8
    if c["key"] in ("palestine", "morocco", "mexico"): weather.update(sunny=6, rain=1)
    ev = [dict(id="market", name=c["market"], **{"from": 6, "to": 9.5}, every=1, venue="market", activity="market"), dict(id="parade", name=c["parade"], **{"from": 15.5, "to": 17.2}, every=2, venue="square", activity="parade", music=c["music"], festive=True),
          dict(id="festival", name=c["festival"], **{"from": 18.8, "to": 21}, every=2, venue="stage", activity="festival", music=c["music"], festive=True, fireworks=19.8), dict(id="night_market", name=c["night"], **{"from": 18.8, "to": 22}, every=2, offset=1, venue="market", activity="market", festive=True)]
    seasons = [dict(name="Tahun Baru", **{"from": [12, 31], "to": [1, 1]}, daily=["festival"])] + [dict(name=n, **{"from": [a, b], "to": [x, y]}, daily=d.split()) for n, a, b, x, y, d in c["seasons"]]
    write("data/living/%s.json" % c["key"], dict(weather=weather, schedule=s, events=ev, seasons=seasons, pennants=c["pennants"].split()), "\t")


def landmark(k, c):
    l = c["landmark"]; model = l.get("model", l["id"]); out = dict(id=l["id"], country_id=k.upper(), name=l["name"], title=l["title"], place=l["place"], about=l["about"])
    if "fixed" in l:
        x, z, turn = l["fixed"]; y = 14 if k == "br" else .1 if k != "cn" else 0
        out.update(fixed=True, position=[x, y, z], rotation=turn, parts=[dict(model=model, position=[x, y, z], rotation=turn)])
        if "quiet" in l:
            r = 15 if k == "br" else 24; out.update(quiet_zone=[x - r, z - r, r * 2, r * 2], quiet_text=l["quiet"])
        out["lights"] = [[x + a, z + b, 9] for a, b in ((0, 0), (16, 14), (16, -14))] if k not in ("cn", "br") else [[x, z, 9]]
    out["item"] = dict(model=model, footprint=list(l.get("foot", (20, 20))), colors=["#ffffff"], activity="admire", light=[0, min(l.get("foot", (0, 12))[1] / 2 - 1, 7), 8])
    write("data/landmarks/%s.json" % l["id"], out, 2)


FOODS = dict(ps="musakhan;knafeh;falafel;manakish;teh mint", jp="ramen;takoyaki;taiyaki;mochi;matcha hangat", kr="bibimbap;hotteok;tteokbokki;mandu;teh yuzu", sg="nasi ayam Hainan;kaya toast;satay;ice kachang;teh tarik", th="pad thai;ketan mangga;satay;som tam;teh Thailand", cn="pangsit;baozi;xiaolongbao;kue bulan;teh melati", tr="döner;simit;börek;baklava;teh Turki", ae="machboos;kurma;luqaimat;chebab;karak",
    eg="koshari;basbousa;taameya;roti Mesir;karkade", ma="tagine;msemen;briouat;chebakia;teh mint", za="bobotie;koeksister;boerewors;melktert;rooibos", gb="fish and chips;scone;pai Cornwall;Victoria sponge;teh Earl Grey", fr="ratatouille;croissant;crêpe;makaron;cokelat hangat", it="pasta;focaccia;gelato;tiramisu;cokelat hangat", ch="rösti;raclette;cokelat Swiss;roti Swiss;cokelat hangat",
    us="hamburger;pai apel;hot dog;donat;limun", ca="poutine;roti maple;BeaverTails;Nanaimo bar;cokelat hangat", mx="taco;churros;elote;tamales;horchata", br="feijoada;pão de queijo;coxinha;brigadeiro;guaraná", ar="empanada;alfajor;choripán;medialuna;mate", au="pai daging;lamington;sosis gulung;pavlova;flat white", nz="hāngī;es krim hokey pokey;fish and chips;pavlova;cokelat hangat")


if __name__ == "__main__":
    index = json.load(open("data/countries/index.json", encoding="utf-8")); index["countries"] = index["countries"][:3]; index["planned"] = []
    for e, r in zip(index["countries"], ("Asia",) * 3): e["region"] = r
    faces = json.load(open("data/characters/avatars.json", encoding="utf-8"))
    guide_all = {}; terrain_id = 'res://scripts/environment/world_terrain.gd'
    scene = open("scenes/countries/malaysia/malaysia_world.tscn", encoding="utf-8").read()
    pick = sys.argv[1:]
    for number, (k, c) in enumerate(ALL.items()):
        c["foods"] = FOODS[k].split(";"); key = c["key"]; EN[c["name"]] = c["en"]
        ITEMS = catalog(k, c); globals()["ITEMS"] = ITEMS
        t = NewTown(k, c, ITEMS, number % 2 == 1); town(t, number)
        roads = transport(c); c["ride"] = next((r["name"].lower() for r in roads if r["stops"] and r["length"] < 5), "kereta"); people(k, c); beasts(c); living(c); landmark(k, c)
        write("data/guide/%s.json" % key, {"facts": [dict(topic=a, text=b) for a, b in (x.split(": ", 1) for x in c["facts"].splitlines())]})
        faces[k.upper()] = [dict(id="%s_%d" % (k, n + 1), name=a.split("|")[0], eyes=FACES[(n * 3 + number) % 10][0], brows=FACES[(n * 3 + number) % 10][1], cheeks=FACES[(n * 3 + number) % 10][2], accessories=looks(a.split("|")[1])) for n, a in enumerate(c["avatars"].split(";"))]
        config = dict(id=k.upper(), world_id=key + "_world", name=c["name"], flag="res://assets/countryballs/flag_%s.svg" % k, flag_icon="res://assets/countryballs/flag_%s_icon.svg" % k, catalog="res://data/architecture/%s.json" % key, starter="res://data/countries/%s_starter.json" % key,
            landmark_id=c["landmark"]["id"], landmark="res://data/landmarks/%s.json" % c["landmark"]["id"], spawn=[0, .2, 9], water_level=-.7, build_area=[-80, -84, 160, 112], max_objects=1400, npcs="res://data/characters/%s_npcs.json" % key, transportation="res://data/transportation/%s.json" % key,
            animals="res://data/characters/%s_animals.json" % key, living="res://data/living/%s.json" % key, bird_height=11, terrain=land(k, c, number))
        if k not in LEFT: config["drives_on"] = "right"
        write("data/countries/%s.json" % key, config, "\t")
        os.makedirs("scenes/countries/" + key, exist_ok=True)
        title = "".join(w.title() for w in key.split("_")) + "World"
        open("scenes/countries/%s/%s_world.tscn" % (key, key), "w", newline="\n").write(scene.replace("MalaysiaWorld", title).replace("countries/malaysia.json", "countries/%s.json" % key).replace("res://scripts/environment/malaysia_terrain.gd", terrain_id))
        index["countries"].append(dict(id=k.upper(), name=c["name"], scene="res://scenes/countries/%s/%s_world.tscn" % (key, key), config="res://data/countries/%s.json" % key, longitude=c["lon"], latitude=c["lat"], about=c["about"], preview="res://assets/previews/%s_world.webp" % k, landmark_preview="res://assets/previews/%s_landmark.webp" % k, region=c["region"]))
    write("data/countries/index.json", index, "\t"); write("data/characters/avatars.json", faces)
    json.dump(EN, open("tools/world/names_en.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0)
