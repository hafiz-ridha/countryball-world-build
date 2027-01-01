"""Home cooking, the same in every country: what comes out of a pot, a pan, an oven, off the grill, out of
a bowl or a blender. H(tool, id, name, English, about, English, what goes in - the first is a must, drawing).
And what the fruit and vegetables are, to eat as they are."""
from food_kit import F, WHITE, WOOD, LEAF, STEEL
from food_a import FOOD, D, P, B
HOME, ABOUT = {}, {}
G, GG, PAN = "#6fb04c", "#4f9a45", "#33363b"


def H(tool, i, name, en, about, about_en, needs, pen, drink=False):
    assert i not in FOOD, i
    D(i, name, en, about, needs, pen, drink); FOOD[i]["tool"] = tool; ABOUT[about] = about_en; HOME[i] = tool


def cubes(f, *c, n=12, r=.17, s=.05, seed=2): return f.bits(list(c), n, r, s, .02, seed)
def soup(broth, bowl=WHITE, band=None): return B(broth, bowl, band)
def grate(c="#4a4d52"):
    """A small rack, so that one sees it comes off the grill."""
    f = F().box(0, 0, 0, .6, .03, .4, "#33363b")
    for i in range(-4, 5): f.box(i * .062, .03, 0, .014, .012, .38, "#8f949a")
    f.y = .045; return f
def juice(c, top, garnish=None):
    f = F().glass(c, .3, .1, top=top, straw="#ff7f9a")
    return garnish(f) if garnish else f


# Pot
H("pot", "sup_ayam", "Sup Ayam", "Chicken soup", "Sup hangat dengan ayam, wortel, dan kentang.", "Warm soup with chicken, carrot and potato.", "chicken carrot potato water herb", cubes(soup("#f0c860", band="#c8402f"), "#ff8a2e", "#f6dc8c").leg("#e0a868", .02, .02, 20, .9).herb(-.12, .1, .02).herb(.13, -.1, .02))
H("pot", "sup_sayur", "Sup Sayur", "Vegetable soup", "Banyak sayur berwarna dalam satu mangkuk.", "Lots of colourful vegetables in one bowl.", "carrot cabbage broccoli potato water", cubes(soup("#d8c860", band=GG), "#ff8a2e", "#a8d070", "#f6dc8c", n=16).blob(-.08, .24, .06, .06, .05, .06, "#3f8f3a", .2).blob(.1, .24, -.05, .06, .05, .06, "#4f9a45", .2))
H("pot", "sup_ikan", "Sup Ikan", "Fish soup", "Ikan dan tomat dalam kuah segar.", "Fish and tomato in a fresh broth.", "fish tomato ginger lemon water", soup("#f0a860", band="#2f6fae").fish("#8fb8cc", 0, 0, .95, 15, "#eaf4f8").tomato(-.12, .12).lime(.12, .12))
H("pot", "sup_jagung", "Sup Jagung", "Corn soup", "Lembut dan manis, dengan telur.", "Smooth and sweet, with egg.", "corn egg cream water", cubes(soup("#ffd860"), "#ffb82a", "#ffc83a", n=20, s=.03).swirl("#fff6d8", 0, 0, .12, 14, 1.8, .02, .02).herb(.02, .02, .03))
H("pot", "sup_tomat", "Sup Tomat", "Tomato soup", "Merah, hangat, dan enak dengan roti.", "Red, warm and good with bread.", "tomato cream onion", soup("#e0482a", "#f6dc8c").swirl("#fff0dc", 0, 0, .12, 14, 1.7, .02).herb(0, 0, .03).herb(.04, .03, .03))
H("pot", "sup_jamur", "Sup Jamur", "Mushroom soup", "Krim jamur yang wangi.", "Creamy soup that smells of the forest.", "mushroom cream onion butter", soup("#d8bc98", "#8c5a34").blob(-.07, .21, .02, .06, .035, .06, "#a87a50").blob(.08, .21, .05, .055, .035, .055, "#c89a70").blob(.02, .21, -.09, .055, .035, .055, "#a87a50").herb(.02, .02, .05))
H("pot", "sup_labu", "Sup Labu", "Pumpkin soup", "Labu dimasak sampai sangat lembut.", "Pumpkin cooked until it is very soft.", "pumpkin cream garlic", soup("#f0902a", "#33563c").swirl("#fff0c8", 0, 0, .1, 12, 1.5, .02).bits(["#a8c050", "#8ca044"], 7, .11, .03, .03))
H("pot", "sup_kacang", "Sup Kacang Merah", "Red bean soup", "Kacang merah empuk dengan wortel.", "Tender red beans with carrot.", "bean carrot beef water", cubes(soup("#b8582c", band="#ffd84a"), "#8c2a22", "#a83a2c", "#ff8a2e", n=22, s=.045))
H("pot", "bubur_ayam", "Bubur Ayam", "Chicken porridge", "Bubur nasi hangat dengan ayam suwir.", "Warm rice porridge with shredded chicken.", "rice chicken water soy", soup("#fbf4e0", "#2f6fae").mound("#fffaf0", .16, .04).bits(["#d8a868", "#c88a4a"], 12, .1, .035, .05).herb(.1, .05, .02).herb(-.1, -.04, .02))
H("pot", "mi_kuah", "Mi Kuah", "Noodle soup", "Mi hangat dengan telur dan sayur.", "Warm noodles with egg and greens.", "noodle egg spinach water", soup("#e8b050", "#c8402f").noodles("#f6dc80", .15, 3).halfegg(.09, .06, .05).greens(-.09, -.05, 4, G))
H("pot", "telur_rebus", "Telur Rebus", "Boiled eggs", "Direbus sebentar, lalu dikupas.", "Boiled for a while, then peeled.", "egg water", P().halfegg(-.1, .03).halfegg(.1, .05).halfegg(.0, -.09).herb(.0, .05))
H("pot", "jagung_rebus", "Jagung Rebus", "Boiled corn", "Jagung manis yang masih mengepul.", "Sweet corn, still steaming.", "corn water", P("#6fb7e6").push(-.19, .1, -.05).push(0, 0, 0, roll=-90).cyl(0, 0, 0, .055, .045, .36, "#ffd24a", 9).pop().pop().push(-.17, .1, .09).push(0, 0, 0, roll=-90).cyl(0, 0, 0, .055, .045, .36, "#ffc83a", 9).pop().pop())
H("pot", "kolak", "Kolak Pisang", "Banana in coconut milk", "Pisang dan ubi dalam santan manis.", "Banana in sweet coconut milk.", "banana coconut sugar pumpkin", cubes(soup("#e8c898", "#8c5a34"), "#ffd84a", "#f6c84a", "#f0902a", n=14, s=.07))
H("pot", "kentang_tumbuk", "Kentang Tumbuk", "Mashed potato", "Kentang halus dengan mentega leleh.", "Smooth potato with melting butter.", "potato butter milk", P().mound("#f6e4a8", .19, .13).box(0, .19, 0, .07, .03, .07, "#ffd84a").herb(.09, .08, .1))
H("pot", "sup_campur", "Sup Campur", "Everything soup", "Apa pun masuk panci. Hasilnya selalu enak!", "Anything goes in the pot. It always tastes good!", "water carrot potato", cubes(soup("#e0a850", "#f08a3e"), "#ff8a2e", G, "#e0402c", "#ffd84a", "#f6e8c8", n=20))
# Pan
H("pan", "ayam_goreng", "Ayam Goreng", "Fried chicken", "Renyah di luar, empuk di dalam.", "Crispy outside, tender inside.", "chicken flour oil garlic", F().paper().leg("#c87a2e", -.05, -.07, 10).leg("#d8862e", .0, .08, -15).leg("#b86a24", .02, .0, 190, .9).herb(.16, -.1))
H("pan", "ikan_goreng", "Ikan Goreng", "Fried fish", "Ikan garing dengan perasan lemon.", "Crisp fish with a squeeze of lemon.", "fish flour oil lemon", F().oval("#6fb7e6").fish("#d8963e", 0, 0, 1.25, 8, "#e8b058").lime(.2, .1, "#ffd84a").cucumber(-.2, .11))
H("pan", "udang_goreng", "Udang Goreng", "Fried prawns", "Udang bertepung yang gurih.", "Prawns in a tasty crust.", "shrimp flour oil", P("#2f6fae").prawn(-.1, .06, 1.6).prawn(.09, .07, 1.6, 120).prawn(.0, -.09, 1.6, 230).dip(.0, .01, "#e0402c", .05))
H("pan", "cumi_goreng", "Cumi Goreng", "Fried squid", "Cincin cumi yang renyah.", "Crispy squid rings.", "squid flour oil", P().ring(-.08, .07, .04, .055, .035, "#e8b860", 9).ring(.09, .07, .05, .055, .035, "#e0a84a", 9).ring(.0, .07, -.09, .055, .035, "#e8b860", 9).ring(.01, .11, .02, .055, .035, "#f0c878", 9).lime(.18, -.08, "#ffd84a"))
H("pan", "telur_dadar", "Telur Dadar", "Omelette", "Telur dadar kuning dengan daun bawang.", "A yellow omelette with green herbs.", "egg onion herb oil", F().pan().flat("#ffd050", .21, 1, .03, spots="#5faa4a"))
H("pan", "telur_mata_sapi", "Telur Mata Sapi", "Fried egg", "Kuningnya bulat seperti matahari.", "The yolk is round like the sun.", "egg oil butter", F().pan().egg(-.07, .03, .01, 1.1).egg(.1, -.03, .02, .95))
H("pan", "kentang_goreng", "Kentang Goreng", "French fries", "Panjang, renyah, dan sedikit asin.", "Long, crisp and a little salty.", "potato oil", F().paper("#c8402f", "#f6f2e8").fries(0, 0, 18, "#ffd050", .13).dip(.19, .0, "#e0301e", .05))
H("pan", "tumis_sayur", "Tumis Sayur", "Stir-fried vegetables", "Sayur dimasak cepat supaya tetap renyah.", "Vegetables cooked quickly, so they stay crunchy.", "broccoli carrot garlic pepper oil", F().pan().bits(["#ff8a2e", G, "#e0402c", "#ffd84a"], 18, .18, .05, .03).blob(-.08, .11, .05, .06, .05, .06, "#3f8f3a", .2).blob(.09, .11, -.04, .06, .05, .06, "#4f9a45", .2))
H("pan", "tumis_bayam", "Tumis Bayam", "Garlic spinach", "Bayam hijau dengan bawang putih.", "Green spinach with garlic.", "spinach garlic chili oil", P().greens(0, 0, 9, "#3f8a34", .12).greens(0, 0, 5, "#5f9a44", .06).bits(["#fbf0d8", "#e0301e"], 9, .13, .025, .06))
H("pan", "tumis_buncis", "Tumis Buncis", "Green bean stir-fry", "Buncis hijau dengan wortel manis.", "Green beans with sweet carrot.", "green_bean carrot garlic oil", P().beam(-.16, .07, -.06, .14, .07, -.03, .03, GG).beam(-.13, .07, .06, .16, .07, .03, .03, G).beam(-.1, .1, .0, .13, .1, .07, .03, GG).beam(-.12, .1, -.01, .12, .1, -.08, .03, G).bits(["#ff8a2e", "#fbf0d8"], 9, .15, .04, .05))
H("pan", "bakwan_jagung", "Bakwan Jagung", "Corn fritters", "Gorengan jagung yang manis dan gurih.", "Sweet and savoury corn cakes.", "corn flour egg oil", F().leaf().flat("#e8a83a", .11, 1, .03, -.13, .03, "#ffd84a").flat("#e8a83a", .11, 1, .03, .12, .06, "#ffd84a").flat("#e0a030", .11, 1, .03, .0, -.1, "#ffd84a"))
H("pan", "pisang_goreng", "Pisang Goreng", "Fried banana", "Pisang manis berbalut tepung.", "Sweet banana in a crisp coat.", "banana flour oil", F().leaf().loaf("#d8983e", .34, .05, None, 0, -.1, 8).loaf("#e0a84a", .34, .05, None, .02, .02, -6).loaf("#d8983e", .32, .05, None, -.01, .13, 4))
H("pan", "tahu_goreng", "Tahu Goreng", "Fried tofu", "Kotak tahu keemasan.", "Golden cubes of tofu.", "tofu oil chili", F().leaf().slab([("#d8983e", .09)], .13, .12, -.14, .03, 12).slab([("#e0a84a", .09)], .13, .12, .04, -.06, -8).slab([("#d8983e", .09)], .13, .12, .12, .09, 20).beam(-.05, .05, .14, .06, .05, .16, .025, "#e0301e"))
H("pan", "burger_ikan", "Roti Isi Ikan", "Fish sandwich", "Ikan goreng, selada, dan tomat di dalam roti.", "Fried fish, lettuce and tomato in a bun.", "bread fish lettuce tomato", P().cyl(0, .045, 0, .16, .17, .05, "#d8983e", 12).cyl(0, .095, 0, .185, .185, .02, G, 9).cyl(0, .115, 0, .16, .16, .04, "#e0a84a", 10).cyl(0, .155, 0, .15, .15, .02, "#e0402c", 10).blob(0, .185, 0, .17, .09, .17, "#e0a04a"))
H("pan", "tumis_campur", "Tumis Campur", "Everything stir-fry", "Semua masuk wajan, lalu dibalik-balik.", "Everything goes in the pan and is tossed around.", "oil garlic onion", F().pan().bits(["#ff8a2e", G, "#e0402c", "#ffd84a", "#d8a868", "#f6e8c8"], 26, .2, .055, .05))
# Grill
H("grill", "ayam_bakar", "Ayam Bakar", "Grilled chicken", "Ayam berbumbu manis dari atas bara.", "Chicken in a sweet glaze, straight from the coals.", "chicken soy honey garlic", F().leaf().leg("#9a4a1e", -.08, -.05, 12, 1.25).leg("#a8561e", .0, .09, -12, 1.25).cucumber(.18, -.09).tomato(.2, .1))
H("grill", "ikan_bakar", "Ikan Bakar", "Grilled fish", "Ikan bakar harum dengan jeruk nipis.", "Fragrant grilled fish with lime.", "fish chili lemon garlic", F().leaf().fish("#9a5a2e", 0, 0, 1.35, 5, "#b87038").box(-.07, .11, 0, .014, .01, .1, "#4a2618").box(0, .115, 0, .014, .01, .11, "#4a2618").box(.07, .11, 0, .014, .01, .1, "#4a2618").lime(.21, .13).dip(-.22, .14, "#c8261a", .055))
H("grill", "udang_bakar", "Udang Bakar", "Grilled prawns", "Udang bertusuk dengan madu.", "Prawns on sticks with honey.", "shrimp honey garlic", grate().prawn(-.15, .02, 1.5).prawn(.02, .04, 1.5, 40).prawn(.18, .02, 1.5, 80).beam(-.28, .07, .02, .3, .07, .03, .012, "#e0c088"))
H("grill", "cumi_bakar", "Cumi Bakar", "Grilled squid", "Cumi bakar dengan saus kecap.", "Grilled squid with soy sauce.", "squid soy chili", grate().loaf("#d8805a", .34, .06, "#8c3a24", -.02, -.02).beam(.15, .08, -.02, .26, .06, -.08, .03, "#d8805a").beam(.15, .08, 0, .28, .06, 0, .03, "#e0906a").beam(.15, .08, .02, .26, .06, .07, .03, "#d8805a"))
H("grill", "jagung_bakar", "Jagung Bakar", "Grilled corn", "Diolesi mentega sampai wangi.", "Brushed with butter until it smells great.", "corn butter chili", grate().push(-.2, .1, -.07).push(0, 0, 0, roll=-90).cyl(0, 0, 0, .055, .045, .36, "#e8a82a", 9).pop().pop().push(-.18, .1, .08).push(0, 0, 0, roll=-90).cyl(0, 0, 0, .055, .045, .36, "#f0b83a", 9).pop().pop().bits(["#6b3a1a", "#8c4e22"], 12, .15, .025, .11))
H("grill", "sate_sayur", "Sate Sayur", "Vegetable skewers", "Paprika, jamur, dan zukini berwarna-warni.", "Colourful pepper, mushroom and zucchini.", "pepper mushroom zucchini onion", grate().skewers("#e0402c", 4, 5, .2, alt="#5f9a3a", r=.034))
H("grill", "sate_buah", "Sate Buah", "Fruit skewers", "Buah hangat bertusuk, manis sekali.", "Warm fruit on sticks, very sweet.", "pineapple strawberry banana honey", P().skewers("#ffc83a", 4, 5, .2, alt="#e0304a", r=.036))
H("grill", "sosis_bakar", "Sosis Sapi Bakar", "Grilled beef sausages", "Sosis sapi dengan garis bakaran.", "Beef sausages with grill marks.", "sausage mustard bread", grate().sausage("#b8482a", 0, -.1, .36, .045, 8).sausage("#a83f24", .02, .0, .36, .045, -4).sausage("#b8482a", 0, .1, .36, .045, 5))
H("grill", "daging_bakar", "Daging Sapi Bakar", "Grilled beef", "Daging sapi empuk dengan kentang.", "Tender beef with potatoes.", "beef potato spice", F().board().steak("#7a4028", -.08, 0, .17).balls("#e0b050", [(.15, .07), (.2, -.03), (.13, -.08)], .05).herb(.02, .13))
H("grill", "kentang_bakar", "Kentang Bakar", "Baked potato", "Kentang utuh dengan krim di atasnya.", "A whole potato with cream on top.", "potato cream butter", P("#c4c6c4").blob(0, .12, 0, .2, .1, .13, "#b8843e", .04).blob(0, .19, 0, .14, .035, .07, "#f6e4a8").blob(0, .225, 0, .06, .035, .05, "#ffffff").bits([GG], 6, .06, .025, .19))
H("grill", "terong_bakar", "Terong Bakar", "Grilled eggplant", "Terong lembut dengan bawang putih.", "Soft eggplant with garlic.", "eggplant garlic oil", grate().blob(-.02, .09, -.08, .2, .05, .065, "#5b3370").blob(-.02, .12, -.08, .17, .03, .045, "#e8cc98").blob(.0, .09, .09, .2, .05, .065, "#5b3370").blob(.0, .12, .09, .17, .03, .045, "#e8cc98").bits([GG, "#fbf0d8"], 10, .15, .022, .1))
H("grill", "pisang_bakar", "Pisang Bakar", "Grilled banana", "Pisang hangat dengan cokelat dan keju.", "Warm banana with chocolate and cheese.", "banana chocolate cheese", P().loaf("#e0a83a", .34, .05, None, 0, -.09, 4).loaf("#e8b84a", .34, .05, None, .0, .02, -4).loaf("#e0a83a", .34, .05, None, 0, .12, 3).squiggle("#5b3020", .3, .24, 7, .022, .09).bits(["#ffd84a"], 10, .14, .02, .1))
H("grill", "bakar_campur", "Bakaran Campur", "Mixed grill", "Pesta bakar-bakar: semua boleh ikut!", "A barbecue party: everything may join in!", "spice onion pepper", grate().skewers("#a8602c", 2, 4, .2, alt=G).sausage("#b8482a", 0, .13, .3, .035).balls("#e0402c", [(-.17, -.13), (.17, -.13)], .04))
# Oven
def sheet(): return F().tray("#5a6066", .6, .42)
def slices(f, c, crumb): return f.loaf(c, .36, .1, None, -.06, 0).slab([(crumb, .05)], .15, .15, .2, .02, 12)
H("oven", "roti_manis", "Roti Manis", "Sweet bread", "Roti empuk yang baru keluar dari oven.", "Soft bread, fresh from the oven.", "flour milk butter sugar", slices(F().board(), "#d8903a", "#fbeec8"))
H("oven", "roti_keju", "Roti Keju", "Cheese buns", "Roti bulat dengan keju leleh di atasnya.", "Round buns with melted cheese on top.", "flour cheese butter egg", sheet().balls(["#d8903a", "#e0a048"], [(-.16, -.08), (.0, -.09), (.16, -.08), (-.16, .08), (.0, .09), (.16, .08)], .085, .8).bits(["#ffd24a", "#ffc02e"], 20, .2, .035, .11))
H("oven", "pizza_sayur", "Pizza Sayur", "Vegetable pizza", "Pizza warna-warni dengan jamur dan paprika.", "A colourful pizza with mushroom and pepper.", "flour cheese tomato mushroom pepper", F().board(.66, .6).cyl(0, .037, 0, .27, .28, .025, "#d8a050", 14).ring(0, .06, 0, .26, .045, "#e0a848", 14).cyl(0, .06, 0, .245, .245, .01, "#f6c84a", 14).push(0, .035, 0).bits(["#e0402c", "#4f9a45", "#e8d4b0", "#ffd84a"], 26, .2, .05, .0, 4).pop())
H("oven", "kue_cokelat", "Kue Cokelat", "Chocolate cake", "Kue cokelat lembut untuk dibagi bersama.", "A soft chocolate cake to share.", "flour chocolate egg butter sugar", P().wedge([("#5b3020", .07), ("#f6e0c8", .018), ("#5b3020", .07), ("#3f2016", .02)], .36, .8, -.18, 0).push(.1, .2, 0).blob(0, .02, 0, .032, .035, .032, "#e0203a").pop())
H("oven", "kue_ulang_tahun", "Kue Ulang Tahun", "Birthday cake", "Ada krim, stroberi, dan lilinnya. Selamat!", "With cream, strawberries and candles. Hooray!", "flour egg cream strawberry sugar", P("#ffd8e4").cyl(0, .03, 0, .24, .24, .15, "#fff6ea", 16).cyl(0, .09, 0, .246, .246, .03, "#ff9fb8", 16).ring(0, .185, 0, .2, .04, "#ffb8cc", 14).push(0, .15, 0).balls("#e0203a", [(-.12, .08), (.12, .08), (0, -.14)], .035).pop().beam(-.07, .18, 0, -.07, .3, 0, .022, "#6fb7e6").beam(.07, .18, 0, .07, .3, 0, .022, "#ffd24a").beam(0, .18, .05, 0, .3, .05, .022, "#8bd04a").blob(-.07, .32, 0, .016, .028, .016, "#ff9a2e").blob(.07, .32, 0, .016, .028, .016, "#ff9a2e").blob(0, .32, .05, .016, .028, .016, "#ff9a2e"))
H("oven", "kue_kering", "Kue Kering", "Cookies", "Kue renyah dengan butiran cokelat.", "Crunchy cookies with bits of chocolate.", "flour butter chocolate", sheet().flat("#d8a050", .085, 1, .03, -.17, -.08, "#5b3020").flat("#e0a858", .085, 1, .03, .02, -.09, "#5b3020").flat("#d8a050", .085, 1, .03, .19, -.07, "#5b3020").flat("#e0a858", .085, 1, .03, -.09, .1, "#5b3020").flat("#d8a050", .085, 1, .03, .11, .1, "#5b3020"))
H("oven", "muffin", "Muffin Beri", "Berry muffins", "Kue kecil dengan beri di dalamnya.", "Little cakes with berries inside.", "flour berry egg milk sugar", P("#6fb7e6").cyl(-.11, .03, .05, .06, .085, .1, "#f6e8c8", 10).blob(-.11, .15, .05, .1, .06, .1, "#d8983e", .08).cyl(.11, .03, .03, .06, .085, .1, "#f6e8c8", 10).blob(.11, .15, .03, .1, .06, .1, "#e0a84a", .08).cyl(0, .03, -.12, .06, .085, .1, "#f6e8c8", 10).blob(0, .15, -.12, .1, .06, .1, "#d8983e", .08).push(0, .15, 0).balls(["#3a4a9a", "#7a2a7a"], [(-.14, .07), (-.08, .03), (.13, .05), (.08, .0), (.03, -.12), (-.04, -.14)], .022).pop())
H("oven", "pai_stroberi", "Pai Stroberi", "Strawberry pie", "Kulit renyah berisi stroberi manis.", "A crisp crust full of sweet strawberries.", "strawberry flour butter sugar", F().pie("#e0a84a", "#d8203a", .25, .1, "#f0c060", STEEL))
H("oven", "bolu_pisang", "Bolu Pisang", "Banana bread", "Bolu harum dari pisang yang matang.", "A fragrant cake made of ripe bananas.", "banana flour egg sugar", F().board().loaf("#a8642c", .38, .1, "#f0d080", -.05, 0).slab([("#f0d49a", .05)], .14, .15, .22, .02, -10).cyl(.22, .09, .02, .04, .04, .012, "#ffe88a", 9))
H("oven", "ayam_panggang", "Ayam Panggang", "Roast chicken", "Ayam utuh keemasan dengan kentang.", "A whole golden chicken with potatoes.", "chicken potato herb butter", F().oval("#f6f2e8").blob(0, .15, 0, .19, .12, .13, "#c87a30", .06).leg("#b86a26", .15, .1, 30, .8).leg("#b86a26", .15, -.1, -30, .8).balls("#e8c060", [(-.22, .08), (-.24, -.04), (-.16, .13), (-.15, -.13)], .045).herb(0, .0, .22).herb(-.06, .05, .2))
H("oven", "ikan_panggang", "Ikan Panggang", "Baked fish", "Ikan lembut dengan lemon dan daun segar.", "Tender fish with lemon and fresh herbs.", "fish lemon herb butter", sheet().fish("#c89a5a", 0, 0, 1.3, 5, "#e8c890").lime(.16, .12, "#ffd84a").lime(-.14, .13, "#ffd84a").herb(-.02, .02, .09).herb(.07, -.02, .09))
H("oven", "makaroni_panggang", "Makaroni Panggang", "Baked macaroni", "Makaroni keju dengan bagian atas yang renyah.", "Macaroni cheese with a crunchy top.", "pasta cheese milk egg", F().slab([("#e8f0f4", .12)], .5, .36).slab([("#f0b840", .135)], .45, .31).push(0, .13, 0).bits(["#ffd860", "#e09a2e", "#ffe48a", "#c87a26"], 30, .19, .05, .0, 5).pop())
H("oven", "sayur_panggang", "Sayur Panggang", "Roast vegetables", "Labu dan wortel menjadi manis di dalam oven.", "Pumpkin and carrot turn sweet in the oven.", "pumpkin carrot broccoli oil", sheet().bits(["#f0902a", "#ff8a2e", "#e0701e", "#4f9a45"], 24, .2, .065, .02, 6).blob(-.13, .09, .07, .06, .05, .06, "#3f8f3a", .2).blob(.13, .09, -.06, .06, .05, .06, "#4f9a45", .2))
H("oven", "buah_panggang", "Buah Panggang", "Baked fruit", "Apel dan pir... eh, pisang! Hangat dan manis.", "Apple and, guess what, banana! Warm and sweet.", "apple banana honey", F().bowl("#c8402f", "#e8a83a", .26, .13).push(0, .13, 0).balls(["#d8503a", "#e8b04a", "#c8402a"], [(-.1, .05), (.1, .04), (0, -.1)], .075, .8).loaf("#f0c050", .2, .04, None, .02, .08, 20).pop())
H("oven", "panggang_campur", "Panggangan Campur", "Everything bake", "Semua masuk oven. Tunggu sampai wangi!", "Everything goes in the oven. Wait until it smells good!", "onion tomato garlic", sheet().bits(["#e0402c", "#f6e8c8", "#d8a868", G, "#ff8a2e", "#c87a30"], 28, .21, .06, .02, 9))

# Bowl
H("bowl", "salad_buah", "Salad Buah", "Fruit salad", "Potongan buah segar dengan yogurt madu.", "Fresh pieces of fruit with honey yoghurt.", "strawberry mango kiwi grape honey", cubes(soup("#fffaf0", "#9fd6ea"), "#ff4a4a", "#ffb02e", "#8bd04a", "#7a3a8a", "#ffd84a", n=24, s=.06).blob(.0, .25, .0, .04, .035, .04, "#e0304a"))
H("bowl", "salad_sayur", "Salad Sayur", "Garden salad", "Selada renyah, tomat, dan mentimun.", "Crunchy lettuce, tomato and cucumber.", "lettuce tomato cucumber oil lemon", soup("#a8dc70", WOOD).greens(0, 0, 8, G, .13).greens(0, 0, 5, "#a8dc70", .07).tomato(-.09, .07, 2).cucumber(.06, .08, 3).tomato(.03, -.08, 2))
H("bowl", "rujak_buah", "Rujak Buah", "Fruit with peanut sauce", "Buah segar dengan saus kacang manis pedas.", "Fresh fruit with a sweet and spicy peanut sauce.", "mango pineapple cucumber peanut sugar", F().leaf().bits(["#ffa83a", "#ffd84a", "#d4ecb0", "#ff8a6a"], 22, .17, .07, .05).dip(.2, .13, "#7a3a1a", .065))
H("bowl", "salad_campur", "Salad Campur", "Everything salad", "Diaduk pelan, semua warna jadi satu.", "Stirred gently until all the colours are together.", "lettuce carrot apple", cubes(soup("#c8e890", "#ffd84a"), "#ff8a2e", "#e0402c", G, "#ffd84a", "#fbf0d8", "#7a3a8a", n=26, s=.055))
# Blender
SL = lambda a, b: (lambda f: f.slice(a, b))
for i, name, en, about, about_en, needs, c, top, a, b in [
    ("jus_semangka", "Jus Semangka", "Watermelon juice", "Merah segar, cocok saat panas.", "Fresh and red, perfect on a hot day.", "watermelon ice", "#ff4a4a", "#ff8a8a", "#3f8f3a", "#ff5a5a"),
    ("jus_alpukat", "Jus Alpukat", "Avocado shake", "Kental dan lembut dengan cokelat.", "Thick and smooth, with chocolate.", "avocado milk chocolate", "#a8c860", "#6b3a22", "#3f5a2a", "#d8e88a"),
    ("jus_nanas", "Jus Nanas", "Pineapple juice", "Kuning, manis, dan sedikit asam.", "Yellow, sweet and a little sour.", "pineapple ice", "#ffd020", "#ffe470", "#d8982e", "#ffe060"),
    ("jus_stroberi", "Jus Stroberi", "Strawberry milkshake", "Stroberi dan susu dikocok berbusa.", "Strawberries and milk, whisked to a foam.", "strawberry milk ice", "#ff8fa8", "#ffd0dc", "#e0304a", "#ff8fa8"),
    ("jus_pisang", "Smoothie Pisang", "Banana smoothie", "Pisang, susu, dan madu.", "Banana, milk and honey.", "banana milk honey", "#ffe48a", "#fff4c8", "#ffd84a", "#fff4c8"),
    ("jus_wortel", "Jus Wortel", "Carrot juice", "Wortel manis yang baik untuk mata.", "Sweet carrots that are good for your eyes.", "carrot orange", "#ff8a1e", "#ffb050", "#ff8a2e", "#ffc070"),
    ("jus_tomat", "Jus Tomat", "Tomato juice", "Tomat matang dengan perasan lemon.", "Ripe tomatoes with a squeeze of lemon.", "tomato lemon", "#e0402c", "#f06a4a", "#e0402c", "#ff8f6a"),
    ("jus_naga", "Jus Buah Naga", "Dragon fruit juice", "Warnanya ungu menyala!", "What a bright purple!", "dragonfruit ice", "#c82a8a", "#e86ab0", "#e0407a", "#fdf0f8"),
    ("jus_jambu", "Jus Jambu", "Guava juice", "Jambu biji merah yang wangi.", "Pink guava that smells wonderful.", "guava water ice", "#f07a7a", "#f8a8a0", "#a8c860", "#f07a7a"),
    ("jus_melon", "Jus Melon", "Melon juice", "Hijau muda, dingin, dan manis.", "Pale green, cold and sweet.", "melon ice", "#b8e08a", "#d8f0b0", "#8bc060", "#d8f0b0"),
    ("jus_hijau", "Jus Hijau", "Green smoothie", "Bayam dan apel. Rasanya manis, lho!", "Spinach and apple. It really is sweet!", "spinach apple kiwi", "#6fb84a", "#a8dc70", "#6fb04c", "#c8ec90")]:
    H("blender", i, name, en, about, about_en, needs, juice(c, top, SL(a, b)), True)

H("pot", "teh_hangat", "Teh Hangat", "Hot tea", "Daun teh diseduh air panas sampai wangi.", "Tea leaves in hot water, and what a lovely smell.", "tea water", F().cup("#f6f2e8", "#b8662a", True, .1, .11).ring(0, .125, 0, .1, .014, "#6fb04c", 10).steam(.0), True)
H("pot", "teh_manis", "Teh Manis", "Sweet tea", "Teh hangat dengan gula. Diaduk dulu, ya!", "Warm tea with sugar. Stir it first!", "tea sugar water", F().mug("#6fb7e6", "#b8662a", None, None).steam(.0), True)

# Dishes that were there already and that this tool makes as well.
ALSO = {"fruit_juice": "blender", "orange_juice": "blender", "apple_juice": "blender", "mango_juice": "blender", "pomegranate_juice": "blender", "pancakes": "pan", "satay": "grill", "guacamole": "bowl"}
# Dishes of the countries: the tool, and what must be in for it to be that dish.
# Without a second part the first thing on its list is enough.
KEY = {"bubur_ayam": ["rice", "chicken"], "satay": ["chicken", "peanut"]}
for tool, dishes in {
    "pan": """mie_goreng, nasi_goreng, chow_mein:noodle carrot, hokkien_mee:noodle shrimp, pad_thai:noodle peanut, char_kway_teow:noodle shrimp egg, japchae:noodle spinach, yangzhou_rice:rice shrimp,
        thai_fried_rice:rice pineapple, martabak:flour chocolate, okonomiyaki:cabbage flour, spring_rolls:flour cabbage carrot, roti_prata:flour butter, crepes:flour milk, quesadillas:flour cheese, churros:flour sugar,
        donuts:flour sugar milk, menemen:egg tomato, mapo_tofu:tofu beef, bulgogi, geschnetzeltes:beef cream, milanesa:beef egg, hamburger:bread beef, croque_monsieur:bread cheese, kaya_toast, tempura:shrimp pumpkin,
        korean_chicken:chicken honey, chicken_parma:chicken tomato, fried_chicken:chicken flour spice, fish_and_chips:fish potato, rosti:potato butter, coxinha:chicken potato, bangers_mash, english_breakfast:egg sausage,
        ratatouille:eggplant, pastel:flour cheese beef, whitebait_fritters:fish egg, brigadeiro:chocolate,
        roti_canai:flour lentil, pecel_lele:fish chili, falafel, takoyaki:octopus flour, taiyaki:flour bean, hotteok:flour nut, chilli_crab, regag:flour cheese egg, luqaimat:flour date honey, taameya:bean herb, msemen:flour honey, baghrir:flour wheat, briouat:flour nut, chebakia:flour honey sesame,
        vetkoek:flour beef oil, koeksisters:flour sugar oil, chakalaka:bean carrot, corn_dog:sausage corn, beavertails:flour sugar spice, poutine:potato cheese, burritos:flour beef rice, chilaquiles:corn tomato, acaraje:bean shrimp, farofa:flour butter egg, balaleet:noodle sugar""",
    "pot": """mie_ayam:noodle chicken, soto:chicken noodle spice, bakso:beef noodle, ramen:noodle soy, udon:noodle fish, laksa:noodle coconut, rendang:beef coconut, massaman:beef potato coconut, rawon, gudeg, nasi_lemak:rice coconut,
        kabsa:rice chicken spice, chicken_rice:rice chicken ginger, ketupat, risotto:rice cheese, tteokbokki:rice chili, mango_sticky_rice:mango rice, green_curry:chicken coconut, tom_yum, hot_pot:beef mushroom, feijoada:bean beef,
        moqueca:fish coconut, onion_soup, fondue, hot_chocolate, dulce_de_leche, jiaozi:flour cabbage, baozi, boil_up:beef potato spinach,
        mandi:rice lamb, jareesh:wheat milk, maqluba:rice eggplant, qidreh:rice lamb chickpea, warak_dawali:leaf rice, soba:noodle seaweed, mochi:rice bean, mandu:flour beef cabbage, songpyeon:rice sesame, tangyuan:rice sesame, xiaolongbao:flour chicken ginger, boat_noodles:noodle beef bean, manti:flour beef milk,
        turkish_delight:sugar rose, machboos:rice fish, harees:wheat chicken, madrooba:rice chicken milk, koshari:pasta rice, ful:bean lemon, molokhia:leaf chicken, mahshi:pepper rice, fattah:rice bread, om_ali:bread milk, tagine, couscous:wheat carrot, harira:lentil, rfissa:chicken lentil,
        bobotie:beef leaf, bunny_chow:bread beef potato, pap:corn, cape_malay_curry:lamb apricot, spaghetti, gnocchi:potato flour, ravioli:pasta spinach, alplermagronen:pasta potato, swiss_chocolate:chocolate sugar, mac_and_cheese:pasta cheese, tamales:corn chicken leaf, locro:corn beef,
        mint_tea:tea herb, arabic_coffee:coffee spice, teh_tarik:tea milk, kopi, kopi_tarik:coffee milk, matcha, green_tea, sujeonggwa:ginger spice, yuzu_tea:tea honey, yuzu_drink:lemon honey, barley_tea, kopi_o, chinese_tea, jasmine_tea:tea flower, oolong_tea:tea honey, soy_milk, turkish_tea, turkish_coffee,
        karak:tea milk spice, karkade:flower sugar, sahlab:milk coconut, rooibos:tea honey, breakfast_tea:tea milk, earl_grey:tea orange, cafe_au_lait:coffee milk, espresso, cappuccino:coffee milk, swiss_hot_chocolate:chocolate cream, herbal_tea:flower herb, apple_cider:apple spice,
        mexican_chocolate:chocolate chili, mate:herb water, submarino:milk chocolate, flat_white:coffee milk, milo:chocolate milk, es_teh:tea ice, iced_tea:tea ice, thai_tea:tea milk ice, thai_coffee:coffee ice, iced_coffee:coffee ice cream, mageu:corn sugar""",
    "grill": """yakitori:chicken onion, hot_dog:sausage bread tomato, choripan:sausage bread herb, bbq_ribs:beef honey, elote:corn cheese, bruschetta:bread tomato, provoleta, doner:beef bread, onigiri,
        hangi:chicken potato pumpkin, barramundi:fish herb, kofte:beef bread onion, boerewors:beef spice, biltong:beef herb, raclette:cheese potato, peameal:bread beef mustard, tacos:corn beef,
        churrasco:beef oil, asado:beef spice, vegemite_toast:bread butter""",
    "oven": """pizza, manakish:flour herb, maamoul:flour date, musakhan:chicken bread, knafeh:cheese sugar, peking_duck, mooncake:flour bean, pide:flour cheese egg beef, lahmacun:flour beef tomato,
        borek:flour cheese spinach, simit:flour sesame, baklava:flour nut, chebab:flour date egg, aish_baladi:wheat flour, khobz:flour wheat, hawawshi:bread beef pepper, basbousa:flour coconut,
        pastilla:flour chicken nut, melktert:milk flour egg, cornish_pasty:flour beef potato, croissant:flour butter milk, baguette:flour water, quiche:egg cheese flour, scones:flour berry butter,
        victoria_sponge:flour berry egg, yorkshire_pudding:flour egg milk, roast_dinner:beef potato carrot, shepherds_pie:lamb potato, cottage_pie:beef potato cheese, macarons:nut egg,
        eclair:flour chocolate egg, tarte_tatin:apple flour sugar, focaccia:flour oil herb, lasagna:pasta beef, zopf:flour butter egg milk, nusstorte:nut flour, apple_pie:apple flour,
        cheesecake:cheese berry, butter_tarts:butter egg, tourtiere:beef flour onion, montreal_bagel:flour sesame honey, maple_cookies:maple flour, bannock:flour berry butter,
        enchiladas:corn chicken, tres_leches:milk egg flour cream, pao_de_queijo:cheese flour, empanadas:flour beef egg, alfajores:flour coconut milk, medialunas:flour butter sugar,
        meat_pie:beef flour tomato, sausage_roll:flour beef egg, lamington:flour chocolate coconut, anzac_biscuits:oat coconut, rewena:potato flour, taboon, pavlova:egg berry""",
    "bowl": """gado_gado:cabbage peanut, som_tam:papaya tomato, kimchi:cabbage chili, ice_kachang, cendol:ice coconut, acai_bowl:berry banana,
        shawarma:bread chicken, kurma, hummus:chickpea sesame, fatteh:chickpea bread, sushi:rice fish, bibimbap:rice egg spinach, kimbap:rice seaweed carrot, tiramisu:coffee cream, birchermuesli:oat, nanaimo_bars:chocolate coconut, fairy_bread:bread sugar, gelato:milk berry, hokey_pokey:milk honey sugar""",
    "blender": """milo_dino:chocolate ice, lemonade:lemon ice, coconut_water, ayran, tamarind_juice, sugarcane, es_jeruk:orange ice, air_mineral, sirap_bandung, lemon_mint:lemon herb, mugicha, ramune:lemon sugar, sikhye:rice sugar, bandung, butterfly_pea:flower ice, plum_juice, salgam:carrot ice,
        jallab:date grape, laban:milk ice, date_drink:date milk, almond_milk:nut milk, avocado_smoothie, ginger_beer:ginger lemon, orangina:orange water, limonata, rivella:milk sugar, milk, milkshake:milk berry, root_beer:sugar spice, maple_water, berry_juice, horchata:rice milk, agua_fresca, jamaica:flower ice,
        tamarindo:tamarind chili, guarana:berry sugar, acai_smoothie:berry banana, lemon_squash:lemon sugar, lemon_paeroa:lemon sugar, feijoa_juice, fruit_smoothie:kiwi banana""",
}.items():
    for d in dishes.split(","):
        d, _, key = d.strip().partition(":")
        ALSO[d] = tool
        if key: KEY[d] = key.split()
# Known everywhere: these come before a dish of another country that fits as well.
COMMON = ["mie_goreng", "nasi_goreng", "pancakes", "hamburger", "pizza", "spaghetti", "hot_chocolate", "kopi", "kopi_tarik", "es_teh", "es_jeruk", "lemonade", "orange_juice", "apple_juice", "mango_juice", "croissant", "donuts", "milk", "soy_milk"]
# What it becomes when nothing on any list fits: by what most of it is.
MOSTLY = {"pot": {"greens": "sup_sayur"}, "pan": {"greens": "tumis_sayur"}, "grill": {"greens": "sate_sayur", "fruit": "sate_buah"}, "oven": {"greens": "sayur_panggang", "fruit": "buah_panggang"}, "bowl": {"greens": "salad_sayur", "fruit": "salad_buah"}, "blender": {"greens": "jus_hijau", "fruit": "fruit_juice"}}
ANY = {"pot": "sup_campur", "pan": "tumis_campur", "grill": "bakar_campur", "oven": "panggang_campur", "bowl": "salad_campur", "blender": "fruit_juice"}
FRESH = {
 "apple": ("Renyah dan manis. Ada yang merah, hijau, dan kuning.", "Crunchy and sweet. There are red, green and yellow ones."), "banana": ("Kupas kulitnya, lalu makan. Penuh tenaga!", "Peel it and eat it. Full of energy!"),
 "orange": ("Banyak vitamin C di dalamnya.", "There is a lot of vitamin C inside."), "mango": ("Buah tropis yang harum dan berair.", "A juicy tropical fruit that smells lovely."),
 "strawberry": ("Biji kecilnya ada di luar!", "Its tiny seeds are on the outside!"), "watermelon": ("Isinya hampir semuanya air.", "It is made almost entirely of water."),
 "pineapple": ("Berduri di luar, manis di dalam.", "Prickly outside, sweet inside."), "papaya": ("Lembut, dengan banyak biji hitam.", "Soft, with many black seeds."),
 "grape": ("Tumbuh bergerombol di pohon yang merambat.", "They grow in bunches on a climbing plant."), "melon": ("Harum dan dingin, enak saat panas.", "Fragrant and cool on a hot day."),
 "dragonfruit": ("Kulitnya merah muda, tumbuh di pohon kaktus.", "Pink outside, and it grows on a cactus."), "guava": ("Dalamnya merah muda dan wangi.", "Pink inside and very fragrant."),
 "durian": ("Berduri dan baunya kuat, tapi banyak yang suka.", "Spiky with a strong smell, yet many people love it."), "jackfruit": ("Buah pohon yang paling besar di dunia.", "The largest fruit that grows on a tree."),
 "avocado": ("Lembut seperti mentega.", "As soft as butter."), "kiwi": ("Berbulu di luar, hijau di dalam.", "Fuzzy outside, green inside."), "berry": ("Kecil, berwarna, dan manis asam.", "Small, colourful, sweet and sour."),
 "pomegranate": ("Di dalamnya ada ratusan butir merah.", "Hundreds of red beads are inside."), "lemon": ("Asam sekali! Coba lihat wajahmu.", "So sour! Look at your face."), "coconut": ("Ada air segar di dalam batoknya.", "There is fresh water inside the shell."),
 "carrot": ("Akar oranye yang tumbuh di dalam tanah.", "An orange root that grows under the ground."), "tomato": ("Sebenarnya tomat itu buah!", "A tomato is really a fruit!"),
 "cucumber": ("Segar dan renyah.", "Fresh and crunchy."), "corn": ("Bijinya berbaris rapi di tongkolnya.", "Its kernels stand in neat rows."),
 "potato": ("Tumbuh di bawah tanah. Enak setelah dimasak.", "Grows under the ground. Good when cooked."), "broccoli": ("Bentuknya seperti pohon kecil.", "It looks like a little tree."),
 "cabbage": ("Daunnya berlapis-lapis seperti bola.", "Its leaves are wrapped into a ball."), "lettuce": ("Daun renyah untuk salad.", "Crisp leaves for a salad."), "spinach": ("Daun hijau yang membuat tubuh kuat.", "Green leaves that help you grow strong."),
 "pumpkin": ("Besar, oranye, dan manis setelah dimasak.", "Big, orange and sweet when cooked."), "eggplant": ("Ungu mengilap di luar, putih di dalam.", "Shiny purple outside, white inside."),
 "pepper": ("Manis dan tidak pedas.", "Sweet, and not hot at all."), "mushroom": ("Bukan tumbuhan dan bukan hewan, tapi jamur!", "Not a plant and not an animal, but a fungus!"), "green_bean": ("Polong hijau yang renyah.", "Crunchy green pods."),
 "radish": ("Putih, renyah, dan sedikit pedas.", "White, crunchy and a little sharp."), "zucchini": ("Saudara dekat labu.", "A close cousin of the pumpkin.")}
MORE = ["chicken", "fish", "shrimp", "squid", "beef", "sausage", "egg", "tofu", "bean", "rice", "noodle", "bread", "flour", "garlic", "onion", "ginger", "chili", "herb", "spice", "soy", "oil", "butter", "cheese", "milk", "cream", "water", "ice", "honey", "sugar", "chocolate", "peanut", "mustard"]
DRINKS = ["tea", "coffee", "matcha", "barley", "flower", "rose", "tamarind", "cane", "milk", "water", "ice", "sugar"]
EXTRA = {"fruit": ["plum", "date", "apricot", "feijoa"], "greens": ["pea", "sprout"], "main": ["pasta", "lamb", "duck", "crab", "octopus", "chickpea", "lentil"], "taste": ["nut", "sesame", "seaweed", "leaf", "wheat", "maple", "oat"]}
SWEET = ["milk", "ice", "honey", "sugar", "chocolate", "water"]
MAIN = ["chicken", "fish", "shrimp", "squid", "beef", "sausage", "egg", "tofu", "rice", "noodle", "bread", "bean", "cheese"]
