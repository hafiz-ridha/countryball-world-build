"""Police, ambulance and fire brigade for every country, and oil palms for the tropical ones.
Run after make_catalog.py, world/make.py, make_people.py and make_lots.py; running it again changes
nothing.   python tools/make_rescue.py      The English words go to tools/world/rescue_en.json."""
import json, math

idx = json.load(open("data/countries/index.json", encoding="utf8"))["countries"]
R = lambda p: json.load(open(p.replace("res://", ""), encoding="utf8"))
RED, BLUE, GREEN, ORANGE = "#c8402f", "#2f5fb0", "#2f8f5b", "#e4742e"
# Country: greeting, police / medic / fire names, paint of the police car, of the ambulance ("*" = all over), colour of the police shirt.
T = {
 "ID": ("Halo", "Pak Bambang", "Dokter Ratna", "Bang Dedi", "#2f4f8a", RED, "#8a7350"), "MY": ("Salam sejahtera", "Sarjan Azman", "Doktor Hui Min", "Abang Kumar", "#1f4fa0", RED, "#2b3a5a"),
 "SG": ("Hello", "Sersan Goh", "Dokter Anjali", "Farid", "#1f3f7f", RED, "#23395d"), "PS": ("Marhaba", "Ziad", "Dokter Rania", "Fadi", BLUE, RED, "#2f4f8a"),
 "JP": ("Konnichiwa", "Pak Sato", "Dokter Emi", "Daichi", "*#26272c", RED, "#2f4f7a"), "KR": ("Annyeong", "Dong-hyun", "Dokter Ye-jin", "Woo-jin", "#1f5fb8", GREEN, "#5f86b0"),
 "TH": ("Sawasdee", "Anan", "Dokter Suda", "Niran", "#8a2436", GREEN, "#6b5a45"), "CN": ("Ni hao", "Wu Jun", "Dokter Liu", "Zhao Peng", "#1f3f8a", BLUE, "#6f93bf"),
 "TR": ("Merhaba", "Murat", "Dokter Selin", "Burak", BLUE, ORANGE, "#2f4f8a"), "AE": ("Marhaban", "Khalifa", "Dokter Latifa", "Majid", "#2f7d4f", GREEN, "#6f7f5a"),
 "SA": ("Ahlan", "Majed", "Dokter Reem", "Turki", BLUE, RED, "#8a7a55"), "EG": ("Ahlan", "Tarek", "Dokter Yasmin", "Sherif", "#26324a", ORANGE, "#f4f1ea"),
 "MA": ("Salam", "Hamza", "Dokter Salma", "Anas", RED, RED, "#2f4f7a"), "ZA": ("Sawubona", "Bongani", "Dokter Thandi", "Pieter", "#1f4fa0", RED, "#2f4f8a"),
 "GB": ("Hello", "Harry", "Dokter Amelia", "Callum", "#2f6fd0", "*#e8d23a", "#26272c"), "FR": ("Bonjour", "Julien", "Dokter Inès", "Mathieu", "#2f4fa0", BLUE, "#23395d"),
 "IT": ("Ciao", "Paolo", "Dokter Elena", "Stefano", "*#3f7fc0", ORANGE, "#6f93bf"), "CH": ("Grüezi", "Beat", "Dokter Lea", "Marco", ORANGE, RED, "#2f4f8a"),
 "US": ("Hi", "Mike", "Dokter Grace", "Carlos", "*#26272c", RED, "#23395d"), "CA": ("Hello", "Connor", "Dokter Émilie", "Jordan", "#1f3f7f", ORANGE, "#2b3a5a"),
 "MX": ("Hola", "Javier", "Dokter Lucía", "Emilio", BLUE, RED, "#2f4f7a"), "BR": ("Olá", "Rafael", "Dokter Ana", "Thiago", BLUE, RED, "#6d7f96"),
 "AR": ("Hola", "Federico", "Dokter Camila", "Nicolás", "#3f9fd0", GREEN, "#2f4f8a"), "AU": ("G'day", "Liam", "Dokter Chloe", "Hamish", "#2f5fc0", RED, "#2f4f8a"),
 "NZ": ("Kia ora", "Tane", "Dokter Mere", "Finn", "#2f6fd0", "*#e8d23a", "#2f4f8a")}
EN = {}
def say(text, english): EN[text] = english; return text
LINES = {
 "polisi": [("Kalau tersesat, bilang saja padaku. Aku antar pulang.", "If you get lost, just tell me. I will walk you home."),
    ("Menyeberang di zebra cross, ya. Lihat kanan dan kiri dulu.", "Cross at the zebra crossing. Look both ways first."),
    ("Mobilku punya lampu biru. Coba bunyikan sirenenya!", "My car has blue lights. Try the siren!"),
    ("Tugasku menjaga supaya semua orang merasa aman.", "My job is to help everyone feel safe."),
    ("Helm dulu, baru naik sepeda!", "Helmet first, then ride your bike!"),
    ("Hafalkan nama orang tuamu dan alamat rumahmu, ya.", "Learn your parents' names and your home address by heart.")],
 "medis": [("Cuci tangan sebelum makan, supaya kuman pergi.", "Wash your hands before eating, so the germs go away."),
    ("Lututmu lecet? Sini, aku bersihkan pelan-pelan.", "A scraped knee? Come here, I will clean it gently."),
    ("Ambulans mengantar orang sakit dengan cepat dan nyaman.", "An ambulance takes sick people along quickly and comfortably."),
    ("Minum air yang banyak dan tidur yang cukup, ya!", "Drink plenty of water and get enough sleep!"),
    ("Di rumah sakit, semua orang saling menolong.", "At the hospital, everybody helps each other."),
    ("Kalau ambulans lewat, kita beri jalan dulu.", "When an ambulance comes by, we make way first.")],
 "damkar": [("Truk kami membawa tangga panjang dan selang air.", "Our engine carries a long ladder and water hoses."),
    ("Kami juga menolong kucing yang tidak bisa turun dari pohon.", "We also help cats that cannot get down from a tree."),
    ("Jangan bermain api, ya. Panggil orang dewasa.", "Never play with fire. Call a grown-up."),
    ("Setiap pagi kami mencuci truk sampai mengilap.", "Every morning we wash the engine until it shines."),
    ("Helmku kuat dan jaketku tahan panas.", "My helmet is strong and my coat keeps out the heat."),
    ("Kalau ada asap, merunduk dan keluar pelan-pelan.", "If there is smoke, stay low and walk outside calmly.")]}
JOBS = {"polisi": ("polisi", "a police officer"), "medis": ("dokter ambulans", "the ambulance doctor"), "damkar": ("pemadam kebakaran", "a firefighter")}
FACES = [("round", "brave", "none"), ("sparkle", "soft", "blush"), ("big", "thick", "freckles"), ("tall", "soft", "none"), ("wide", "curious", "none"), ("dot", "thick", "stripes")]
LIKES = {"rest": 1, "chat": 3, "shop": 1, "visit": 2, "wander": 4, "nap": 0, "play": 1, "admire": 1, "wait": 1, "feed": 1, "sport": 0.6}
TROPICAL = ["ID", "MY", "SG", "TH", "BR", "MX"]
MORE = [BLUE, RED, GREEN, "#e8c832"]
for a, b in {"Kantor Polisi": "Police Station", "Balai Polis Daerah": "District Police Station", "Kantor Pemadam Kebakaran": "Fire Station", "Mobil Polisi": "Police Car", "Kereta Polis": "Police Car", "Ambulans": "Ambulance",
    "Mobil Pemadam Kebakaran": "Fire Engine", "Kereta Bomba": "Fire Engine", "Pohon Sawit": "Oil Palm", "Seragam Polisi": "Police Uniform", "Jaket Pemadam": "Firefighter Coat", "Seragam Medis": "Medic Uniform",
    "Topi Polisi": "Police Cap", "Helm Pemadam": "Fire Helmet", "Topi Medis": "Medic Cap", "Stetoskop": "Stethoscope", "Kotak P3K": "First Aid Box", "Ninu ninu!": "Nee-naw!", "sirene": "siren"}.items(): EN[a] = b


def write(path, data):
    path = path.replace("res://", ""); text = open(path, encoding="utf8").read()
    if json.loads(text) == data: return False
    if path.endswith("_starter.json") and text.startswith('{\n\t"objects": ['):
        body = ",\n".join("\t\t" + json.dumps(o) for o in data["objects"]); out = '{\n\t"objects": [\n%s\n\t]\n}\n' % body
    elif path.endswith("_starter.json"): out = json.dumps(data, ensure_ascii=False, separators=(",", ":") if ": " not in text[:200] else None)
    else: out = json.dumps(data, ensure_ascii=False, indent="\t" if "\n\t" in text[:40] else 1 if "\n \"" in text[:40] else 2) + ("\n" if text.endswith("\n") else "")
    open(path, "w", encoding="utf8", newline="\n").write(out); return True


def model(name, paint): return (name + "_full", paint[1:]) if paint[0] == "*" else (name, paint)


for number, e in enumerate(idx):
    k = e["id"]; config = R(e["config"]); hello, officer, doctor, fighter, police, van, shirt = T[k]; pre = k.lower()
    cars = [("police_car", *model("police_car", police), [1.7, 3.2], 12, [-0.02, 0.95, 0.1], [0, 0, 0.85], [[-0.29, 1.52, 0.2], [0.29, 1.52, 0.2]], (3.0, 1.4, 1.45, 5.0)),
            ("ambulance", *model("ambulance", van), [1.8, 3.6], 11, [-0.34, 1.32, -0.98], [0.68, 0, 0], [[-0.3, 1.74, -0.98], [0.3, 1.74, -0.98]], (3.5, 1.5, 2.1, 4.8)),
            ("fire_truck", "fire_truck", RED, [1.9, 4.2], 10, [-0.36, 1.5, -1.28], [0.72, 0, 0], [[-0.52, 1.96, -1.28], [0.52, 1.96, -1.28]], (3.9, 1.6, 2.0, 4.4))]
    names = ("Kereta Polis", "Ambulans", "Kereta Bomba") if k == "MY" else ("Mobil Polisi", "Ambulans", "Mobil Pemadam Kebakaran")
    # --- What can be built
    cat = R(config["catalog"]); items = cat["items"]; have = {i["id"]: i for i in items}
    def add(item, after):
        if item["id"] in have: have[item["id"]].clear(); have[item["id"]].update(item); return
        at = max(n for n, i in enumerate(items) if i["id"] == after or i["category"] == item["category"] and not after); items.insert(at + 1, item); have[item["id"]] = item
    if k != "MY": have["fire_station"]["name"] = "Kantor Pemadam Kebakaran"
    have["fire_station"]["activity"] = "visit"
    add({"id": "police_station", "name": "Balai Polis Daerah" if k == "MY" else "Kantor Polisi", "category": "public", "placement": "grid", "layer": "structure", "model": pre + "_police_station", "footprint": [12, 10],
         "colors": have["police_post"]["colors"], "style": "modern", "activity": "visit", "light": [-1.6, 2.6, 3.0], "size": "besar"}, "police_post")
    for (kind, shape, paint, size, speed, seat, second, lamps, _), name in zip(cars, names):
        add({"id": "drive_" + kind, "name": name, "category": "transport", "placement": "free", "layer": "prop", "model": "drive_" + shape, "footprint": size, "colors": [paint] + [c for c in MORE if c != paint][:3], "style": "umum",
             "drive": {"speed": speed, "width": round(size[0] - .2, 2), "length": round(size[1] - .2, 2), "seat": seat, "second": second, "flash": lamps, "flash_colors": ["#4f9fff", "#ff5a4a"]}, "size": "kecil"}, None)
    if k in TROPICAL:
        add({"id": "oil_palm", "name": "Pohon Sawit", "category": "nature", "placement": "free", "layer": "prop", "model": "oil_palm", "footprint": [1.4, 1.4], "colors": ["#3f8f45", "#5fa83f", "#34764a"], "activity": "nap", "style": "umum", "size": "kecil"}, "coconut_palm" if "coconut_palm" in have else None)
    write(config["catalog"], cat)
    # --- What drives about
    roads = R(config["transportation"]); roads["road"] = [t for t in roads["road"] if "flash" not in t]
    for (kind, shape, paint, size, speed, seat, second, lamps, (length, width, height, pace)), name in zip(cars, names):
        roads["road"].append({"id": kind, "name": name, "model": shape, "color": paint, "length": length, "width": width, "height": height, "speed": pace, "parks": False, "stops": False, "horn": "Ninu ninu!", "riders": [], "flash": lamps, "flash_colors": ["#4f9fff", "#ff5a4a"]})
    write(config["transportation"], roads)
    # --- Those who help
    people = R(config["npcs"]); others = [n for n in people["npcs"] if n["id"] not in ("polisi", "medis", "damkar")]
    taken = {n["name"] for n in others}; new = []
    LOOK = {"polisi": [("police_cap", "#23395d" if shirt not in ("#26272c",) else "#26272c"), ("police_uniform", shirt)], "medis": [("medic_uniform", "#3f9a94") if number % 2 else ("lab_coat", "#f4f1ea"), ("stethoscope", "#26272c"), ("first_aid", "#f4f1ea")] + ([("medic_cap", "#f4f1ea")] if number % 2 else []),
            "damkar": [("fire_helmet", ("#c8402f", "#e8c832", "#f4f1ea")[number % 3]), ("fire_coat", ("#c8402f", "#3a3f4a", "#c9a45a")[number % 3])]}
    for n, (job, name) in enumerate((("polisi", officer), ("medis", doctor), ("damkar", fighter))):
        assert name not in taken, (k, name)
        english = name.replace("Dokter ", "Doctor ").replace("Doktor ", "Doctor ").replace("Sersan", "Sergeant").replace("Sarjan", "Sergeant").replace("Pak ", "Mr. ").replace("Abang ", "Brother ").replace("Bang ", "Brother ")
        say(name, english); pool = LINES[job]
        lines = [say("%s! Aku %s, %s di sini." % (hello, name, JOBS[job][0]), "%s! I am %s, %s here." % (hello, english, JOBS[job][1]))] + [say(*pool[(number + n + j * 2) % 6]) for j in range(3)]
        face = FACES[(number + n * 2) % 6]
        new.append({"id": job, "name": name, "spawn": None, "speed": (.7, .65, .75)[n], "accessories": [{"type": t, "color": c} for t, c in LOOK[job]], "likes": dict(LIKES), "lines": lines, "eyes": face[0], "brows": face[1], "cheeks": face[2]})
    # --- Their places in the town that a new world begins with
    town = R(config["starter"]); objects = town["objects"]
    def box(o, less=0.0):
        w, d = have[o["item"]]["footprint"]; a = math.radians(o["rotation"]); c, s = abs(math.cos(a)), abs(math.sin(a)); w, d = w * c + d * s, w * s + d * c
        x, _, z = o["position"]; return x - w / 2 + less, z - d / 2 + less, x + w / 2 - less, z + d / 2 - less
    hit = lambda a, b, gap=.01: a[0] < b[2] - gap and b[0] < a[2] - gap and a[1] < b[3] - gap and b[1] < a[3] - gap
    lm = R(config["landmark"]); keep = [(n["spawn"][0] - 1, n["spawn"][2] - 1, n["spawn"][0] + 1, n["spawn"][2] + 1) for n in others + [config]]
    keep += [(a["home"][0] - 2.5, a["home"][2] - 2.5, a["home"][0] + 2.5, a["home"][2] + 2.5) for a in R(config["animals"])["animals"] if "home" in a]
    count = {}
    for o in objects: count[o["item"]] = count.get(o["item"], 0) + 1
    PLAIN = {"warehouse", "workshop", "factory", "greenhouse", "farm_field", "office_mid", "clinic", "terrace_row", "family_house", "small_house", "walkup", "hostel", "mixed_use", "recycling", "supermarket", "inn", "bank", "office_glass", "courtyard_flats", "tower_flats", "farmhouse", "post_office", "tennis_court", "cinema", "theatre", "museum", "basket_court", "sports_hall", "camping", "aquarium", "market_hall", "power_station"}
    is_road = lambda o: have[o["item"]]["layer"] == "road" and have[o["item"]].get("tile") in ("avenue", "ring", "crossing", "parking") or o["item"] in ("avenue", "avenue_cross", "parking", "road", "road_cross")
    def lots():
        """Every place where the landmark would fit now, the one nearest the middle first."""
        if lm.get("fixed"): return []
        w, h = lm["item"]["footprint"]; solid = [box(o) for o in objects]; found = []
        for x in range(-64, 65):
            for z in range(-64, 29):
                if (x - w / 2) % 2 or (z - h / 2) % 2: continue
                b = (x - w / 2, z - h / 2, x + w / 2, z + h / 2)
                if b[3] <= 28 and not any(hit(b, s) for s in solid): found.append((abs(x) + abs(z + 12), b))
        return [b for _, b in sorted(found)]
    free = lots()
    if free: b = free[0]; keep.append((b[0] - .5, b[1] - .5, b[2] + .5, b[3] + .5))
    elif not lm.get("fixed"): print(k, "had no open lot")
    for item, car in (("hospital", "drive_ambulance"), ("police_station", "drive_police_car"), ("fire_station", "drive_fire_truck")):
        there = [o for o in objects if o["item"] == item]
        if not there:
            best = None; boxes = [(o, box(o)) for o in objects]; streets = [b for o, b in boxes if is_road(o)]
            for turn in (0, 90, 180, 270):
                w, d = have[item]["footprint"]; w, d = (w, d) if turn % 180 == 0 else (d, w); fx, fz = ((0, 1), (1, 0), (0, -1), (-1, 0))[turn // 90]
                for x2 in range(-79, 80):
                    for z2 in range(-83, 28):
                        if (x2 - w / 2) % 2 or (z2 - d / 2) % 2: continue
                        b = (x2 - w / 2, z2 - d / 2, x2 + w / 2, z2 + d / 2)
                        if b[0] < -79 or b[2] > 79 or b[1] < -83 or b[3] > 27: continue
                        cost = (abs(x2) + abs(z2 + 8)) * .12
                        if best and cost >= best[0]: continue
                        # The door looks at a street that is near.
                        f = (b[0] + 1, b[3], b[2] - 1, b[3] + 4) if fz > 0 else (b[0] + 1, b[1] - 4, b[2] - 1, b[1]) if fz < 0 else (b[2], b[1] + 1, b[2] + 4, b[3] - 1) if fx > 0 else (b[0] - 4, b[1] + 1, b[0], b[3] - 1)
                        if not any(hit(f, s) for s in streets) or any(hit(b, q) for q in keep): continue
                        gone = []; ok = True
                        for o, q in boxes:
                            if not hit(b, q): continue
                            i = have[o["item"]]
                            if i["layer"] == "prop" and i["category"] in ("nature", "decor") and not i.get("fun") and i["style"] != "tradisional": gone.append(o); cost += 1.2
                            elif o["item"] in PLAIN: gone.append(o); cost += 14 + i["footprint"][0] * i["footprint"][1] * .06 + (0 if count[o["item"]] > 1 else 6) - (8 if o["item"] == "clinic" and item == "hospital" else 0)
                            else: ok = False; break
                            if best and cost >= best[0]: ok = False; break
                        if ok: best = (cost, x2, z2, turn, gone)
            assert best, (k, item)
            objects[:] = [o for o in objects if not any(o is g for g in best[4])]
            o = {"item": item, "position": [best[1], 0, best[2]], "rotation": best[3], "color": 0}; objects.append(o); there = [o]
            print(k, "+", item, best[1:4], "instead of", [g["item"] for g in best[4]])
        # The car of the house beside its door, and whoever works there in front.
        o = there[0]; turn = o["rotation"]; w, d = have[item]["footprint"]; a = math.radians(turn); boxes = [box(q) for q in objects if have[q["item"]]["layer"] not in ("pavement",)]
        put = lambda u, v: (o["position"][0] + u * math.cos(a) + v * math.sin(a), o["position"][2] - u * math.sin(a) + v * math.cos(a))
        if not any(q["item"] == car for q in objects):
            done = False
            for v in (d / 2 + 1.1, d / 2 + 1.6, d / 2 + 2.4, d / 2 + 3.2):
                for u in sorted((x / 2 for x in range(-24, 25)), key=lambda u: abs(abs(u) - w / 4)):
                    x, z = put(u, v); q = {"item": car, "position": [round(x, 2), 0, round(z, 2)], "rotation": (turn + 90) % 360, "color": 0}; b = box(q)
                    if b[3] < 27.5 and abs(b[0]) < 79 and abs(b[2]) < 79 and not any(hit(b, s) for s in boxes) and not any(hit(b, s) for s in keep): objects.append(q); done = True; break
                if done: break
            if not done:
                for reach in range(2, 26):
                    for deg in range(0, 360, 10):
                        for t2 in (0, 90):
                            x = round(o["position"][0] + (w / 2 + reach / 2) * math.cos(math.radians(deg)), 1); z = round(o["position"][2] + (d / 2 + reach / 2) * math.sin(math.radians(deg)), 1)
                            q = {"item": car, "position": [x, 0, z], "rotation": t2, "color": 0}; b = box(q)
                            if not done and b[3] < 27.5 and b[1] > -83 and abs(b[0]) < 79 and abs(b[2]) < 79 and not any(hit(b, s) for s in boxes) and not any(hit(b, s) for s in keep): objects.append(q); done = True
                    if done: break
            if not done: print(k, "no room for", car)
        helper = {"hospital": new[1], "police_station": new[0], "fire_station": new[2]}[item]; boxes = [box(q) for q in objects if have[q["item"]]["layer"] not in ("pavement", "road")]
        for reach in range(2, 40):
            for u in (0, 1, -1, 2, -2, 4, -4, 6, -6, 8, -8):
                x, z = put(u, d / 2 + reach / 4); b = (x - .9, z - .9, x + .9, z + .9)
                if helper["spawn"] is None and z < 27 and abs(x) < 78 and not any(hit(b, s) for s in boxes) and not any(is_road(q) and hit(b, box(q)) for q in objects): helper["spawn"] = [round(x, 1), 0, round(z, 1)]
        if helper["spawn"] is None: helper["spawn"] = [round(put(0, d / 2 + 1)[0], 1), 0, round(put(0, d / 2 + 1)[1], 1)]; print(k, "narrow", item)
    # --- A small oil palm garden at the edge of town
    if k in ("ID", "MY", "TH", "BR", "MX", "SG") and not any(o["item"] == "oil_palm" for o in objects):
        boxes = [box(o) for o in objects]; best = None
        for x in range(-76, 73):
            for z in range(-80, 24):
                b = (x - 1, z - 1, x + 8.4, z + 5.2)
                if b[2] > 79 or any(hit(b, s) for s in boxes) or any(hit(b, s) for s in keep): continue
                cost = abs(abs(x + 3.7) - 48) + abs(z + 40) * .3
                if best is None or cost < best[0]: best = (cost, x, z)
        if best:
            for i in range(6): objects.append({"item": "oil_palm", "position": [best[1] + (i % 3) * 3.7, 0, best[2] + (i // 3) * 4.2], "rotation": i * 60, "color": i % 2})
            print(k, "oil palms", best[1:])
        else: print(k, "no room for oil palms")
    assert lm.get("fixed") or not free or lots(), k
    write(config["starter"], town)
    old = {n["id"]: n["spawn"] for n in people["npcs"]}
    people["npcs"] = others + new
    write(config["npcs"], people)
json.dump(EN, open("tools/world/rescue_en.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=0)
print(len(EN), "words")
