"""Writes data/food/menus.json and data/models/food.json from food_a .. food_e.
Run in the project folder: python tools/world/food.py"""
import json, sys
sys.path.insert(0, "tools/world")
import food_a, food_b, food_c, food_d, food_e
from food_kit import F, LEAF, WHITE, STEEL
from draw import save

# What goes in. Drawn as simply as possible: a child has to know it at a glance.
def grains(c): return F().bowl("#d9b06a", c, .24, .12).mound(c, .17, .06)
def fruit(c, leaf=True, s=.15, sq=.95): f = F().blob(0, s * sq, 0, s, s * sq, s, c); return f.beam(0, s * 1.8, 0, .02, s * 2.3, 0, .02, "#5b4636").blob(.06, s * 2.1, 0, .06, .012, .03, LEAF) if leaf else f
def jar(c, lid="#c8402f", label=WHITE): return F().cyl(0, 0, 0, .13, .13, .24, c, 12).cyl(0, .24, 0, .12, .12, .05, lid, 12).cyl(0, .06, 0, .133, .133, .11, label, 12)
def jug(c): return F().cyl(0, 0, 0, .12, .14, .26, c, 12).ring(0, .265, 0, .14, .016, "#eef7fa", 12).ring(.18, .15, 0, .07, .026, "#dcecf2", 8, "z")
def heap(c, n=16, s=.06): f = F().plate("#f6f2e8", .26); return f.bits(c, n, .15, s, .07)
def berry(): return F().balls(["#e0203a", "#3a4a9a", "#e0203a", "#7a2a7a", "#3a4a9a"], [(-.09, 0), (.08, .03), (0, .1), (0, -.09), (.0, .01)], .06)
def root(c, top=LEAF): f = F(); f.push(0, .06, 0).push(-.2, 0, 0, roll=-90).cyl(0, 0, 0, .015, .06, .36, c, 8).pop().pop(); return f.beam(.16, .06, 0, .3, .13, .05, .03, top).beam(.16, .06, 0, .3, .1, -.05, .03, top)

ING = {
 "rice": ("Beras", grains("#fbf7ea")), "wheat": ("Gandum", grains("#d8a858")), "oat": ("Oat", grains("#e8d0a0")), "barley": ("Jelai", grains("#c8a060")), "corn": ("Jagung", F().push(-.2, .07, 0).push(0, 0, 0, roll=-90).cyl(0, 0, 0, .065, .05, .36, "#ffc83a", 9).pop().pop().blob(-.17, .06, .05, .13, .03, .05, LEAF).blob(-.17, .06, -.05, .13, .03, .05, "#6fb04c")),
 "noodle": ("Mi", F().noodles("#f6dc80", .2, 4)), "pasta": ("Pasta", F().push(0, 0, 0).beam(-.24, .03, -.05, .24, .03, -.04, .03, "#f0cc60").beam(-.24, .03, 0, .24, .03, .0, .03, "#f6d870").beam(-.24, .03, .05, .24, .03, .04, .03, "#f0cc60").beam(-.24, .06, .02, .24, .06, .02, .03, "#f6d870").beam(-.24, .06, -.03, .24, .06, -.02, .03, "#f0cc60").box(0, 0, 0, .07, .09, .16, "#c8402f").pop()),
 "flour": ("Tepung", F().fru(0, 0, 0, .26, .18, .22, .14, .3, "#fdf6e4").box(0, .1, .085, .14, .1, .01, "#d8a858").fru(0, .3, 0, .22, .1, .24, .03, .05, "#f0e4c8")), "bread": ("Roti", F().loaf("#d8983e", .44, .11, "#f6dca0")), "egg": ("Telur", F().blob(-.08, .1, 0, .08, .1, .08, "#f0d0a8").blob(.09, .1, .03, .08, .1, .08, "#fbeedd")),
 "milk": ("Susu", F().slab([("#ffffff", .24)], .17, .17).push(0, .24, 0).fru(0, 0, 0, .17, .17, .17, .02, .08, "#6fb7e6").pop().box(0, .06, .087, .13, .09, .006, "#6fb7e6")), "butter": ("Mentega", F().plate("#dce8f0", .26).slab([("#ffe070", .09)], .26, .13)), "cream": ("Krim", F().bowl("#6fb7e6", "#fffaf0", .22, .12).cream(0, 0, .13)),
 "cheese": ("Keju", F().wedge([("#ffcc3a", .16)], .36, .9, -.18, 0).push(0, 0, 0).blob(.05, .16, 0, .03, .01, .03, "#d89a1e").blob(.1, .16, .06, .025, .01, .025, "#d89a1e").pop()),
 "chicken": ("Ayam", F().leg("#f0b890", 0, 0, 0, 1.6)), "duck": ("Bebek", F().leg("#c87a5a", 0, 0, 0, 1.6)), "beef": ("Daging Sapi", F().steak("#c8403a", 0, 0, .2, False).blob(.02, .055, 0, .06, .01, .05, "#fbe8dc")), "lamb": ("Daging Domba", F().steak("#d8605a", -.05, 0, .13, False).beam(.05, .03, 0, .24, .04, .06, .045, "#f7ecd2")), "meat": ("Daging", F().steak("#e07a6a", 0, 0, .18, False)),
 "sausage": ("Sosis", F().sausage("#b8482a", 0, -.06, .4, .05).sausage("#c85a34", 0, .06, .4, .05)), "fish": ("Ikan", F().fish("#6fa8c8", 0, 0, 1.4, 0, "#dcecf4")), "shrimp": ("Udang", F().prawn(0, 0, 2.4)), "crab": ("Kepiting", F().blob(0, .08, 0, .16, .07, .12, "#e0482a").blob(-.2, .09, .1, .07, .04, .05, "#f05a34").blob(.2, .09, .1, .07, .04, .05, "#f05a34").beam(-.12, .07, .05, -.18, .08, .1, .03, "#e0482a").beam(.12, .07, .05, .18, .08, .1, .03, "#e0482a").blob(-.05, .15, .08, .015, .02, .015, "#33201a").blob(.05, .15, .08, .015, .02, .015, "#33201a")),
 "octopus": ("Gurita", F().blob(0, .16, 0, .1, .12, .1, "#d86a7a").beam(0, .06, 0, .2, .02, .06, .04, "#d86a7a").beam(0, .06, 0, -.2, .02, .06, .04, "#d86a7a").beam(0, .06, 0, .1, .02, .2, .04, "#d86a7a").beam(0, .06, 0, -.1, .02, .2, .04, "#d86a7a").blob(-.04, .16, .09, .015, .02, .01, "#33201a").blob(.04, .16, .09, .015, .02, .01, "#33201a")),
 "tofu": ("Tahu", F().slab([("#fdf6e4", .12)], .26, .2)), "soy": ("Kedelai", heap(["#e8cc88", "#f0d89a"], 18, .05)), "bean": ("Kacang Merah", heap(["#8c2a22", "#a83a2c"], 18, .055)), "pea": ("Kacang Polong", F().blob(0, .05, 0, .24, .045, .07, "#6fb04c").balls("#8bd04a", [(-.13, .02), (-.045, .02), (.045, .02), (.13, .02)], .045)), "lentil": ("Lentil", heap(["#c8702a", "#d8863a"], 26, .035)), "chickpea": ("Buncis Arab", heap(["#e8c078", "#d8ac60"], 15, .06)), "sprout": ("Taoge", heap(["#fdfaf0", "#d8ecb0"], 16, .07)),
 "peanut": ("Kacang Tanah", F().blob(-.07, .06, 0, .08, .06, .065, "#d8a858").blob(.06, .055, 0, .07, .055, .06, "#d8a858").blob(.14, .04, .12, .05, .035, .04, "#a8562a")), "nut": ("Kacang", F().balls(["#a8622c", "#c8803c"], [(-.09, 0), (.07, .05), (.02, -.09)], .075, .8)), "sesame": ("Wijen", heap(["#fbeec0", "#f0dca0"], 34, .022)),
 "coconut": ("Kelapa", F().blob(0, .15, 0, .17, .15, .17, "#7a4a2a").cyl(0, .16, 0, .165, .165, .02, "#fffaf0", 12).cyl(0, .18, 0, .13, .13, .008, "#e8f4f8", 12)), "chili": ("Cabai", F().beam(-.18, .05, .05, .06, .07, 0, .05, "#e0301e").beam(.06, .07, 0, .16, .1, -.02, .03, "#4f9a45").beam(-.14, .04, .15, .1, .06, .1, .05, "#c8261a").beam(.1, .06, .1, .19, .09, .09, .03, "#4f9a45")),
 "tomato": ("Tomat", fruit("#e0402c", True, .15, .85)), "onion": ("Bawang", F().blob(0, .12, 0, .14, .11, .14, "#c8804a").cyl(0, .2, 0, .05, .015, .1, "#e8c088", 7)), "garlic": ("Bawang Putih", F().blob(-.03, .1, 0, .12, .09, .12, "#fdf6ec", .1).cyl(-.03, .17, 0, .04, .012, .1, "#f0e4d0", 7)), "ginger": ("Jahe", F().blob(0, .06, 0, .16, .055, .07, "#d8b070", .1).blob(.1, .09, .06, .07, .05, .05, "#d8b070").blob(-.09, .08, -.06, .06, .05, .05, "#d8b070")),
 "carrot": ("Wortel", root("#ff8a2e")), "potato": ("Kentang", F().blob(-.07, .09, 0, .13, .09, .1, "#d8ac60", .06).blob(.12, .07, .08, .1, .07, .08, "#c89a50", .06)), "cabbage": ("Kol", F().blob(0, .14, 0, .17, .14, .17, "#a8d070", .1).greens(0, .1, 5, "#8bc060", .13)), "lettuce": ("Selada", F().greens(0, 0, 8, "#6fc04a", .15).greens(0, 0, 4, "#a8dc70", .08)), "spinach": ("Bayam", F().greens(0, .03, 7, "#3f8a34", .13)), "broccoli": ("Brokoli", F().cyl(0, 0, 0, .05, .07, .12, "#a8cc70", 8).blob(0, .19, 0, .15, .09, .15, "#3f8f3a", .2)),
 "cucumber": ("Mentimun", F().push(0, 0, 0).sausage("#4f9a45", -.05, 0, .38, .06).pop().cucumber(.14, .13)), "eggplant": ("Terong", F().blob(-.05, .09, 0, .18, .085, .09, "#5b3370").blob(.13, .1, 0, .04, .05, .05, "#4f9a45")), "zucchini": ("Zukini", F().sausage("#5f9a3a", 0, 0, .42, .06)), "pepper": ("Paprika", F().cyl(0, 0, 0, .1, .15, .15, "#e0402c", 8).cyl(0, .15, 0, .15, .08, .05, "#e0402c", 8).cyl(0, .19, 0, .025, .02, .06, "#4f9a45", 6)), "pumpkin": ("Labu", F().blob(0, .13, 0, .2, .13, .2, "#f08a1e", .06).cyl(0, .24, 0, .03, .025, .07, "#6b7a34", 6)), "mushroom": ("Jamur", F().cyl(0, 0, 0, .055, .05, .12, "#fbeedd", 8).blob(0, .15, 0, .14, .08, .14, "#c89a70")),
 "herb": ("Daun Segar", F().beam(-.12, .02, 0, .14, .06, 0, .018, "#4f8a3a").herb(-.05, .04, .02).herb(.04, -.05, .03).herb(.08, .05, .04).herb(.14, 0, .05).herb(-.02, -.02, .03)), "leaf": ("Daun", F().leaf(.5, .26)), "seaweed": ("Rumput Laut", F().push(0, 0, 0, yaw=10).box(0, 0, 0, .34, .02, .26, "#2c4a34").pop().push(.03, .02, .02, yaw=-6).box(0, 0, 0, .34, .02, .26, "#33563c").pop()), "jackfruit": ("Nangka", F().blob(0, .14, 0, .22, .14, .15, "#a8b04a", .1)), "papaya": ("Pepaya", F().blob(-.03, .1, 0, .2, .1, .1, "#ff9a3a").blob(-.03, .12, .06, .14, .07, .05, "#ffb860").bits(["#33201a"], 7, .05, .03, .12, 1, -.03, .1)),
 "lemon": ("Lemon", F().blob(0, .1, 0, .15, .1, .1, "#ffd84a").blob(.14, .1, 0, .035, .03, .03, "#ffd84a")), "orange": ("Jeruk", fruit("#ff8a1e")), "apple": ("Apel", fruit("#d8301e", True, .15, .9)), "banana": ("Pisang", F().beam(-.18, .12, 0, -.08, .05, 0, .065, "#ffd84a").beam(-.08, .05, 0, .06, .04, 0, .07, "#ffd84a").beam(.06, .04, 0, .18, .11, 0, .06, "#ffd84a").beam(.18, .11, 0, .22, .16, 0, .03, "#7a5a34")), "mango": ("Mangga", F().blob(0, .11, 0, .17, .11, .12, "#ffa83a").blob(-.09, .12, .02, .08, .08, .09, "#e8603a")), "grape": ("Anggur", F().heap("#7a3a8a", .06)), "berry": ("Beri", berry()), "plum": ("Plum", fruit("#6b2a4a", True, .13)), "apricot": ("Aprikot", fruit("#ffa84a", True, .13)), "kiwi": ("Kiwi", F().blob(0, .1, 0, .14, .1, .11, "#8c6a3a").blob(.0, .1, .09, .1, .085, .04, "#8bd04a").blob(0, .1, .125, .035, .03, .01, "#fdf6e4")), "feijoa": ("Feijoa", F().blob(-.06, .08, 0, .12, .075, .08, "#4f8a3a").blob(.13, .07, .08, .1, .065, .07, "#5f9a44")),
 "pineapple": ("Nanas", F().cyl(0, 0, 0, .11, .14, .12, "#d8982e", 9).cyl(0, .12, 0, .14, .1, .13, "#e0a43a", 9).push(0, .24, 0).face([[-.03, 0, 0], [.03, 0, 0], [-.08, .18, .03]], [0, 0, -1], "#4f9a45").face([[-.03, 0, 0], [.03, 0, 0], [.09, .16, .03]], [0, 0, -1], "#6fb04c").face([[-.04, 0, .01], [.04, 0, .01], [0, .2, .02]], [0, 0, -1], "#5faa4a").pop()), "watermelon": ("Semangka", F().wedge([("#3f8f3a", .03), ("#eaf6d0", .02), ("#ff4a4a", .12)], .36, 1.1, -.18, 0)), "avocado": ("Alpukat", F().blob(0, .08, 0, .13, .075, .17, "#3f5a2a").blob(0, .12, 0, .1, .04, .14, "#d8e88a").blob(0, .15, .04, .045, .03, .045, "#8c5a34")), "pomegranate": ("Delima", F().blob(0, .14, 0, .16, .14, .16, "#c8304a").cyl(0, .26, 0, .035, .06, .06, "#c8304a", 6)), "date": ("Kurma", F().balls(["#6b3a1a", "#8c4e22"], [(-.1, 0), (.09, .03), (0, .11), (0, -.09)], .075, .65)), "tamarind": ("Asam Jawa", F().loaf("#7a4a22", .34, .05, None, 0, -.05, 15).loaf("#8c5a2c", .3, .05, None, .02, .08, -10)),
 "honey": ("Madu", jar("#f0a020", "#d9a441", "#fff3c0")), "sugar": ("Gula", F().bowl("#ffb8c8", "#ffffff", .2, .13).mound("#ffffff", .15, .07)), "maple": ("Sirup Mapel", F().bottle("#a8541a", "#fdf6e4", "#c8402f", .34, .09, "#c8402f")), "chocolate": ("Cokelat", F().slab([("#6b3a22", .04)], .34, .22).push(0, .04, 0).box(-.1, 0, 0, .08, .02, .18, "#7a4a2e").box(0, 0, 0, .08, .02, .18, "#7a4a2e").box(.1, 0, 0, .08, .02, .18, "#7a4a2e").pop()), "coffee": ("Biji Kopi", F().balls(["#4a2616", "#5b3020"], [(-.1, .02), (.08, .05), (.02, -.09), (-.03, .12)], .07, .6)), "tea": ("Daun Teh", F().bowl("#d9b06a", "#4a6a34", .2, .09).bits(["#3f5a2a", "#5f8a3a"], 18, .13, .05, .04)), "matcha": ("Bubuk Matcha", F().bowl("#33363b", "#8bb83a", .2, .1).mound("#8bc040", .14, .08)),
 "water": ("Air", jug("#a8dcf4")), "ice": ("Es Batu", F().push(-.08, 0, 0, yaw=15).box(0, 0, 0, .15, .14, .15, "#dff4fc").pop().push(.1, 0, .05, yaw=-20).box(0, 0, 0, .14, .13, .14, "#c8ecfa").pop().push(0, .13, .02, yaw=40).box(0, 0, 0, .13, .12, .13, "#f0fafe").pop()), "oil": ("Minyak", F().bottle("#e8c83a", "#ffffff", "#4f9a45", .38, .08, "#8bc34a")), "spice": ("Rempah", F().bowl("#b8743a", "#e08a1e", .16, .08).mound("#e8941e", .11, .08).push(.2, 0, .05).beam(-.05, .03, .06, .06, .04, -.06, .035, "#8c4a22").pop()), "mustard": ("Mustar", F().bottle("#ffd020", "#ffffff", "#e0b010", .34, .08)), "rose": ("Sirup Mawar", F().bottle("#e0305a", "#ffd8e0", "#ffffff", .34, .075)), "flower": ("Bunga", F()), "cane": ("Tebu", F().beam(-.22, .04, -.05, .22, .05, -.03, .065, "#a8bc5a").beam(-.22, .04, .05, .22, .05, .06, .065, "#8ca044").beam(-.2, .1, 0, .2, .1, .02, .06, "#b8cc6a"))}
import math
ING.update({
 "strawberry": ("Stroberi", F().blob(-.07, .08, 0, .085, .09, .085, "#e0203a").blob(.09, .07, .05, .075, .08, .075, "#f0304a").greens(-.07, 0, 4, "#4f9a45", .04).bits(["#ffe48a"], 12, .13, .014, .1)),
 "dragonfruit": ("Buah Naga", F().blob(-.05, .12, 0, .16, .12, .12, "#e0407a").blob(-.05, .13, .06, .12, .09, .07, "#fdf6fa").bits(["#33201a"], 9, .06, .018, .1, 1, -.05, .1).beam(.06, .18, 0, .2, .26, 0, .04, "#8bc34a").beam(.08, .12, .02, .22, .14, .05, .035, "#8bc34a").beam(-.08, .22, 0, -.02, .3, 0, .035, "#8bc34a")),
 "durian": ("Durian", F().blob(0, .15, 0, .19, .15, .15, "#8ca044", .35, 4).cyl(0, .28, 0, .025, .025, .08, "#6b5a34", 6)),
 "guava": ("Jambu Biji", F().blob(-.07, .1, 0, .12, .1, .12, "#a8c860").blob(.12, .08, .05, .1, .07, .1, "#a8c860").blob(.12, .11, .06, .085, .05, .085, "#f07a7a").bits(["#fbeec0"], 7, .05, .016, .14, 1, .12, .06)),
 "melon": ("Melon", F().blob(-.03, .15, 0, .18, .15, .18, "#a8cc78", .03).wedge([("#8bc060", .03), ("#d8f0b0", .1)], .26, .9, .02, .12)),
 "green_bean": ("Buncis", F().beam(-.2, .04, -.07, .18, .05, -.04, .04, "#4f9a45").beam(-.18, .04, .05, .2, .04, .06, .04, "#6fb04c").beam(-.16, .08, -.01, .17, .08, .02, .04, "#5faa4a").beam(-.12, .1, .06, .13, .11, -.06, .035, "#4f9a45")),
 "radish": ("Lobak", root("#fbf7f0")),
 "squid": ("Cumi", F().loaf("#f0b8b0", .28, .07, None, -.05, 0).beam(.08, .05, 0, .24, .03, -.09, .03, "#e8a098").beam(.08, .05, 0, .27, .03, 0, .03, "#f0b8b0").beam(.08, .05, 0, .24, .03, .09, .03, "#e8a098").box(.06, .07, .05, .02, .02, .012, "#33201a"))})
f = ING["flower"][1]
for i in range(6): a = i * math.tau / 6; f.blob(math.cos(a) * .1, .05, math.sin(a) * .1, .075, .025, .05, "#e0305a" if i % 2 else "#f05a7a")
f.blob(0, .07, 0, .045, .035, .045, "#ffd84a")

models, foods, bad = {}, {}, []
for i, d in food_a.FOOD.items():
    models["food_" + i] = d["pen"]
    bad += [(i, n) for n in d["needs"] if n not in ING]
    foods[i] = {"name": d["name"], "about": d["about"], "needs": d["needs"], "drink": d["drink"]}
    if "tool" in d: foods[i]["tool"] = d["tool"]
used = {n for d in foods.values() for n in d["needs"]} | set(food_e.FRESH) | set(food_e.MORE)
for n, (about, _) in food_e.FRESH.items(): foods["need_" + n] = {"name": ING[n][0], "about": about, "needs": [], "drink": False}
soft = list(food_e.FRESH) + food_e.SWEET
fresh = list(food_e.FRESH)
X = food_e.EXTRA
shelves = {"fruit": fresh[:20] + X["fruit"], "greens": fresh[20:] + X["greens"], "main": food_e.MAIN + X["main"], "taste": [n for n in food_e.MORE if n not in food_e.MAIN and n not in ("milk", "water", "ice")] + X["taste"], "drink": food_e.DRINKS}
every = list(dict.fromkeys(sum(shelves.values(), [])))
def goes_in(tool, those):
    """What belongs there anyway, and whatever a dish of this tool asks for."""
    those = set(those) | {n for d, t in {**food_e.HOME, **food_e.ALSO}.items() if t == tool for n in foods[d]["needs"]}
    return [n for n in every if n in those]
cook = {"shelves": shelves, "home": list(food_e.HOME), "fresh": ["need_" + n for n in food_e.FRESH], "also": food_e.ALSO, "any": food_e.ANY, "key": food_e.KEY, "common": food_e.COMMON, "mostly": food_e.MOSTLY,
        "goes_in": {t: every for t in ("pot", "pan", "grill", "oven")} | {"bowl": goes_in("bowl", soft + ["peanut", "oil", "cheese", "egg", "onion"]), "blender": goes_in("blender", [n for n in soft if n not in ("potato", "corn", "cabbage", "broccoli", "eggplant", "mushroom", "green_bean", "radish", "zucchini", "pepper", "durian")] + food_e.DRINKS)}}
none = [d for d in foods if d not in food_e.HOME and d not in food_e.ALSO and not d.startswith("need_")]
assert not none, none
assert used <= set(every), used - set(every)
for n in sorted(used):
    if n in ING: models["need_" + n] = ING[n][1]
assert not bad, bad
assert all(set(k) <= set(foods[d]["needs"]) for d, k in food_e.KEY.items()), [d for d, k in food_e.KEY.items() if not set(k) <= set(foods[d]["needs"])]
assert all(d in foods for d in food_e.ALSO), [d for d in food_e.ALSO if d not in foods]
save("data/models/food.json", models)
json.dump({"foods": foods, "needs": {n: ING[n][0] for n in sorted(used)}, "menus": food_a.MENU, "cook": cook}, open("data/food/menus.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, separators=(",", ":"))
json.dump({**{d["name"]: d["en"] for d in food_a.FOOD.values()}, **food_e.ABOUT, **dict(food_e.FRESH.values()), **{ING[n][0]: e for n, e in {"strawberry": "Strawberry", "dragonfruit": "Dragon fruit", "durian": "Durian", "guava": "Guava", "melon": "Melon", "green_bean": "Green beans", "radish": "Radish", "squid": "Squid"}.items()}}, open("tools/world/food_en.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0)
for c, l in food_a.MENU.items():
    miss = [i for i in l if i not in foods]
    if miss or len(l) != len(set(l)): print("MISSING", c, miss)
print(len(foods), "foods,", len(used), "ingredients,", len(food_a.MENU), "countries; depth ok:", [k for k, p in models.items() if sum((q[0] == "x") - (q[0] == "z") for q in p.p)])
