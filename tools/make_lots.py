"""Last step after make_harbours.py: every starter town keeps an open lot near its middle for the
signature landmark, and nothing stands in anything else.   python tools/make_lots.py"""
import json, os
idx = json.load(open("data/countries/index.json", encoding="utf8"))["countries"]
MUSLIM = {"PS", "TR", "AE", "EG", "MA"}
PLAY = [("trampoline", 24, 10, .6), ("garden_plot", -24, 12, .6), ("kite_stand", 10, 26, .6), ("race_gate", 26, 24, .8), ("clean_kit", -14, 26, .5), ("firework_box", -8, 24, .5), ("helipad", 34, -20, 1),
    ("mosque", 50, -14, .5), ("festival_ground", -50, -8, .5), ("camping", 60, -30, .5), ("clothing_shop", 50, 4, .5), ("night_market", -60, 6, .5)]
KEEP = {"stage", "plaza", "fountain", "flagpole", "school", "police_station", "fire_station", "hospital"}

for e in idx:
    d = json.load(open(e["config"][6:], encoding="utf8")); path = d["starter"][6:]
    cat = {i["id"]: i for i in json.load(open(d["catalog"][6:], encoding="utf8"))["items"]}
    l = json.load(open(d["landmark"][6:], encoding="utf8")); town = json.load(open(path, encoding="utf8")); objects = town["objects"]

    def box(o, less=0.0):
        w, h = cat[o["item"]]["footprint"]
        if o["rotation"] % 180 == 90: w, h = h, w
        x, _, z = o["position"]; return x - w / 2 + less, z - h / 2 + less, x + w / 2 - less, z + h / 2 - less
    hit = lambda a, b, gap=.01: a[0] < b[2] - gap and b[0] < a[2] - gap and a[1] < b[3] - gap and b[1] < a[3] - gap
    gone = []
    # Small things that ended up inside a building.
    solid = [o for o in objects if cat[o["item"]]["layer"] == "structure" and cat[o["item"]]["category"] not in ("roads", "transport") and o["rotation"] % 90 == 0]
    for o in objects:
        if cat[o["item"]]["layer"] == "prop" and cat[o["item"]]["placement"] == "free" and o["rotation"] % 90 == 0 and any(hit(box(o), box(s), .001) for s in solid): gone.append(o)
    objects = [o for o in objects if o not in gone]
    lot = None
    if not l.get("fixed"):
        w, h = l["item"]["footprint"]; best = None
        free = [(x, z) for x in range(-40, 41) for z in range(-28, 29) if z + h / 2 <= 28 and not any(hit((x - w / 2, z - h / 2, x + w / 2, z + h / 2), box(o)) for o in objects)]
        if free: best = (0, *min(free, key=lambda p: abs(p[0]) + abs(p[1] + 12)), [])
        for x in range(-38, 39) if not free else ():
            for z in range(-26, 23):
                b = (x - w / 2 - .5, z - h / 2 - .5, x + w / 2 + .5, z + h / 2 + .5)
                if b[3] > 28 or (x + w / 2) % 1: continue
                hits = [o for o in objects if hit(b, box(o))]
                if any(cat[o["item"]]["category"] in ("roads", "transport", "utility") or cat[o["item"]].get("venue") or o["item"] in KEEP or "avenue" in o["item"] or "rail" in o["item"] for o in hits): continue
                big = [o for o in hits if cat[o["item"]]["layer"] == "structure"]
                cost = (sum(box(o)[2] - box(o)[0] for o in big) * 4 + len(hits) * 2 + (abs(x) + abs(z + 12)) * .15, x, z, hits)
                if best is None or cost[0] < best[0]: best = cost
        assert best, e["id"]
        lot = best[1:3]; objects = [o for o in objects if o not in best[3]]; gone += best[3]
    # Places to play, each on the open ground nearest to where it belongs.
    have = {o["item"] for o in objects}; added = []; taken = [box(o) for o in objects]
    if lot:
        w, h = l["item"]["footprint"]; taken.append((lot[0] - w / 2, lot[1] - h / 2, lot[0] + w / 2, lot[1] + h / 2))
    taken += [(p[0] - 1.5, p[2] - 1.5, p[0] + 1.5, p[2] + 1.5) for p in [n["spawn"] for n in json.load(open(d["npcs"][6:], encoding="utf8"))["npcs"]] + [d["spawn"]]]
    for item, x0, z0, margin in PLAY:
        if item == "helipad":
            if any(o["item"] == item and abs(o["position"][2]) < 34 for o in objects): continue
        elif item in have or item not in cat: continue
        if item == "mosque" and e["id"] not in MUSLIM: continue
        w, h = cat[item]["footprint"]; best = None; grid = cat[item]["placement"] == "grid"
        for x in range(-74, 75):
            for z in range(-80, 26):
                if grid and ((x - w / 2) % 2 or (z - h / 2) % 2): continue
                b = (x - w / 2 - margin, z - h / 2 - margin, x + w / 2 + margin, z + h / 2 + margin + 1)
                if b[0] < -79 or b[2] > 79 or b[1] < -83 or b[3] > 28: continue
                cost = abs(x - x0) + abs(z - z0)
                if (best is None or cost < best[0]) and not any(hit(b, t) for t in taken): best = (cost, x, z)
        if best is None: print("  no room for", item, "in", e["id"]); continue
        o = {"item": item, "position": [best[1], 0, best[2]], "rotation": 0, "color": 0}
        objects.append(o); taken.append(box(o)); added.append("%s %d %d" % (item, best[1], best[2]))
    town["objects"] = objects
    if added: print(e["id"], "+", ", ".join(added))
    if gone or added:
        text = open(path, encoding="utf8").read(); tight = "\n" not in text.strip()
        json.dump(town, open(path, "w", encoding="utf8", newline="\n"), ensure_ascii=False, separators=(",", ":") if tight else None)
    print(e["id"], lot, [o["item"] for o in gone])

# Animals whose first home was hemmed in by the town, moved to open ground as
# measured by tests/pasture.tscn.
HOMES = {"CH": {"duck": (40.5, -3.5)}, "GB": {"highland": (-35.5, -19.5)}, "ID": {"cow": (-23.5, -19.5)}, "IT": {"donkey": (-23.5, -11.5)}, "MA": {"donkey": (-19.5, -19.5), "camel": (-39.5, -7.5)},
    "MX": {"flamingo": (-55.5, -15.5)}, "NZ": {"penguin": (-55.5, -3.5)}, "TR": {"goat": (56.5, -11.5)}, "US": {"horse": (-23.5, -15.5)}}
# Horses to ride in countries that had no animal for it.
RIDES = {k: (30.5, -9.5) for k in "ID PS FR TR CA AU".split()}
RIDES.update({"GB": (20.5, -19.5), "MX": (20.5, -19.5), "IT": (8.5, -7.5), "MY": (-11.5, -19.5)})
for k, at in RIDES.items(): HOMES.setdefault(k, {}).setdefault("horse", at)
import glob, re
horse = next(a for a in json.load(open("data/characters/argentina_animals.json", encoding="utf8"))["animals"] if a["id"] == "horse")
for f in glob.glob("data/countries/*.json"):
    c = json.load(open(f, encoding="utf8"))
    if not isinstance(c, dict) or c.get("id") not in HOMES or "animals" not in c: continue
    path = c["animals"].replace("res://", ""); text = open(path, encoding="utf8").read(); beasts = json.loads(text)
    if c["id"] in RIDES and not any(a["id"] == "horse" for a in beasts["animals"]): beasts["animals"].append(dict(horse))
    for a in beasts["animals"]:
        if a["id"] in HOMES[c["id"]]: x, z = HOMES[c["id"]][a["id"]]; a["home"] = [x, 0, z]; print(c["id"], a["id"], x, z)
    json.dump(beasts, open(path, "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent="\t" if "\n\t" in text else 2 if "\n " in text else None)
