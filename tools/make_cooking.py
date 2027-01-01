"""Puts a fruit and vegetable stall, a barbecue and a stove near the square of every new town.
Run after make_blocks.py and make_rescue.py; running it again changes nothing.   python tools/make_cooking.py"""
import json, math
R = lambda p: json.load(open(p.replace("res://", ""), encoding="utf8"))
hit = lambda a, b, gap=.01: a[0] < b[2] - gap and b[0] < a[2] - gap and a[1] < b[3] - gap and b[1] < a[3] - gap
for e in R("data/countries/index.json")["countries"]:
    k = e["id"]; config = R(e["config"]); have = {i["id"]: i for i in R(config["catalog"])["items"] + R("data/architecture/blocks.json")["items"]}
    path = config["starter"].replace("res://", ""); text = open(path, encoding="utf8").read(); town = json.loads(text); objects = town["objects"]; new = []

    def box(o, more=0.0):
        w, d = have[o["item"]]["footprint"]; a = math.radians(o["rotation"]); c, s = abs(math.cos(a)), abs(math.sin(a)); w, d = w * c + d * s, w * s + d * c
        x, _, z = o["position"]; return x - w / 2 - more, z - d / 2 - more, x + w / 2 + more, z + d / 2 + more
    solid = [box(o) for o in objects if o["item"] in have]; lm = R(config["landmark"]); sx, _, sz = config["spawn"]
    people = [n["spawn"] for n in R(config["npcs"])["npcs"]]
    keep = [(p[0] - 1, p[2] - 1, p[0] + 1, p[2] + 1) for p in people] + [(sx - 2, sz - 7, sx + 2, sz + 7)]
    if not lm.get("fixed"):
        w, h = lm["item"]["footprint"]; spots = []
        for x in range(-64, 65):
            for z in range(-64, 29):
                b = (x - w / 2, z - h / 2, x + w / 2, z + h / 2)
                if (x - w / 2) % 2 or (z - h / 2) % 2 or b[3] > 28 or any(hit(b, s) for s in solid): continue
                spots.append((abs(x) + abs(z + 12), b))
        b = min(spots)[1]; keep.append((b[0] - .5, b[1] - .5, b[2] + .5, b[3] + .5))
    for item in ("produce_stall", "cook_grill", "cook_stove", "food_table", "cook_oven"):
        if any(o["item"] == item for o in objects): continue
        best = None
        for x2 in range(-60, 61):
            for z2 in range(-60, 53):
                for turn in (0, 90, 270, 180):
                    x, z = x2 / 1, z2 / 2; o = {"item": item, "position": [x, 0, z], "rotation": turn, "color": 0}; b = box(o, .5)
                    # Room in front of it to stand, and for the camera behind the player.
                    f = (math.sin(math.radians(turn)), math.cos(math.radians(turn))); near, far = have[item]["footprint"][1] / 2 + .3, have[item]["footprint"][1] / 2 + 6; ends = [(x + f[0] * d + s * f[1], z + f[1] * d + s * f[0]) for d in (near, far) for s in (-1.1, 1.1)]
                    q = (min(p[0] for p in ends), min(p[1] for p in ends), max(p[0] for p in ends), max(p[1] for p in ends))
                    cost = abs(math.hypot(x - sx, z - sz) - 9) + (0 if turn == 0 else 3)
                    if b[3] > 27 or best and cost >= best[0] or any(hit(b, s) or hit(q, s) for s in solid + keep): continue
                    best = (cost, o, q)
        assert best, (k, item)
        objects.append(best[1]); solid.append(box(best[1])); keep.append(best[2]); new.append("%s %.0f m" % (item, best[0]))
    if not new: continue
    if text.startswith('{\n\t"objects": ['): out = '{\n\t"objects": [\n%s\n\t]\n}\n' % ",\n".join("\t\t" + json.dumps(o) for o in objects)
    else: out = json.dumps(town, ensure_ascii=False, separators=(",", ":") if ": " not in text[:200] else None)
    open(path, "w", encoding="utf8", newline="\n").write(out); print(k, ", ".join(new))
