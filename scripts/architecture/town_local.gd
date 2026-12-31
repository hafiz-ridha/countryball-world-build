class_name TownLocal
extends Reference
## Buildings that only one of the countries has. Fronts face +Z.

const T = preload("res://scripts/architecture/town_kit.gd")


static func build(model_id: String, k, tint: Color):
	match model_id:
		"rumah_panggung": _rumah_panggung(k, tint)
		"honai": _honai(k, tint)
		"rumah_betawi": _rumah_betawi(k, tint)
		"masjid_tumpang": _masjid_tumpang(k, tint)
		"rumah_makan": _rumah_makan(k, tint)
		"rumah_panjang": _rumah_panjang(k, tint)
		"rumah_melaka": _rumah_melaka(k, tint)
		"banglo": _banglo(k, tint)
		"masjid_kubah": _masjid_kubah(k, tint)
		"hawker": _hawker(k, tint)
		"rumah_asir": _rumah_asir(k, tint)
		"rumah_halaman": _rumah_halaman(k, tint)
		"rumah_taif": _rumah_taif(k, tint)
		"souq_beratap": _souq_beratap(k, tint)
		"toko_parfum": _toko_parfum(k, tint)
		_: return false
	return true


## Bugis stilt house with crossed gable ends.
static func _rumah_panggung(k, tint):
	for x in [-3.2, -1.1, 1.1, 3.2]:
		for z in [-2.6, -0.6, 1.4]:
			k.box(Vector3(x, 0, z), Vector3(0.26, 2.0, 0.26), T.WOOD.darkened(0.3), true)
	k.box(Vector3(0, 1.9, -0.6), Vector3(7.4, 0.2, 5.2), T.WOOD.darkened(0.2))
	T.wing(k, Vector3(0, 2.1, -1.0), Vector3(6.8, 2.5, 4.0), T.WOOD.lightened(0.12), 1, "tall", [])
	for i in 14:
		k.box(Vector3(-3.3 + i * 0.5, 2.1, 1.03), Vector3(0.05, 2.5, 0.05), T.WOOD.darkened(0.2))
	T.gable(k, Vector3(0, 4.6, -0.6), 8.4, 6.2, 2.6, tint, T.WOOD)
	for side in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			k.beam(Vector3(side * 4.2, 7.0, -0.6), Vector3(side * 4.3, 8.0, -0.6 + z * 0.7), 0.12, T.GOLD)
		k.box(Vector3(side * 1.2, 2.1, 1.9), Vector3(1.4, 0.7, 0.08), T.WOOD.darkened(0.15))
	for i in 7:
		k.box(Vector3(0, i * 0.3, 3.9 - i * 0.28), Vector3(1.2, 0.08, 0.34), T.WOOD, i % 2 == 0)


## Round huts of the Papuan highlands with deep thatch.
static func _honai(k, tint):
	for hut in [[Vector3(-1.0, 0, -0.6), 2.2], [Vector3(2.4, 0, 1.2), 1.35]]:
		var c: Vector3 = hut[0]
		var r: float = hut[1]
		k.cylinder(c, r, r, 1.5, 16, T.WOOD)
		for i in 16:
			var a = TAU * i / 16.0
			k.box(c + Vector3(cos(a) * r, 0, sin(a) * r), Vector3(0.1, 1.5, 0.1), T.WOOD.darkened(0.25))
		k.cylinder(c + Vector3.UP * 1.3, r * 1.35, r * 1.1, r * 0.35, 16, tint.darkened(0.12))
		k.cylinder(c + Vector3.UP * (1.3 + r * 0.35), r * 1.1, r * 0.6, r * 0.5, 16, tint)
		k.cylinder(c + Vector3.UP * (1.3 + r * 0.85), r * 0.6, 0.06, r * 0.35, 16, tint.lightened(0.08))
		k.solids.append(AABB(c - Vector3(r, 0, r) * 0.85, Vector3(r * 1.7, 2.6, r * 1.7)))
		k.box(c + Vector3(0, 0, r - 0.02), Vector3(0.9, 1.25, 0.14), T.DARK)
	for i in 5:
		k.box(Vector3(-3.2 + i * 0.3, 0, 2.8), Vector3(0.12, 0.8 + 0.1 * (i % 2), 0.12), T.WOOD)


## Betawi house: a wide veranda under a folded roof with saw-tooth trim.
static func _rumah_betawi(k, tint):
	k.box(Vector3.ZERO, Vector3(8.6, 0.3, 7.4), Color("b5603f"), true)
	T.wing(k, Vector3(0, 0.3, -1.4), Vector3(7.8, 2.9, 3.8), Color("e9f0d0"), 1, "tall")
	T.door(k, 0, 0.56, T.GREEN.darkened(0.2), true, 0.3)
	for x in [-2.6, 2.6]:
		T.quad(k, 0, Vector3(0, 0.3, -1.4), Vector2(3.9, 1.9), x, 0.7, 1.5, 1.5, T.GREEN.darkened(0.2))
		T.quad(k, 0, Vector3(0, 0.3, -1.4), Vector2(3.9, 1.9), x, 0.85, 1.2, 1.2, MeshKit.window(T.GLASS), 0.05)
	T.gable(k, Vector3(0, 3.2, -1.4), 9.0, 5.0, 2.4, tint, Color("e9f0d0"))
	var eave = [Vector3(-4.5, 3.25, 1.0), Vector3(4.5, 3.25, 1.0), Vector3(4.5, 2.6, 3.8), Vector3(-4.5, 2.6, 3.8)]
	k.face(eave, Vector3(0, -9, 0), tint.lightened(0.06))
	k.face(eave, Vector3(0, 30, 0), tint.darkened(0.4))
	T.columns(k, 3.3, -3.9, 3.9, 4, 0.3, 2.35, T.GREEN.darkened(0.2), 0.1)
	for i in 18:
		var x = -4.25 + i * 0.5
		k.face([Vector3(x - 0.25, 2.62, 3.82), Vector3(x + 0.25, 2.62, 3.82), Vector3(x, 2.2, 3.82)], Vector3(x, 2.5, 3), T.GOLD)
		k.face([Vector3(x - 0.25, 2.62, 3.82), Vector3(x + 0.25, 2.62, 3.82), Vector3(x, 2.2, 3.82)], Vector3(x, 2.5, 9), T.GOLD.darkened(0.2))
	for i in 16:
		if abs(i - 7.5) > 1.6:
			k.box(Vector3(-3.8 + i * 0.507, 0.3, 3.3), Vector3(0.1, 0.75, 0.1), T.GREEN.lightened(0.1))
	k.box(Vector3(-2.6, 0.3, 1.6), Vector3(1.6, 0.42, 0.6), T.WOOD, true)


## Mosque with a tiered roof, as the oldest ones of Java have.
static func _masjid_tumpang(k, tint):
	k.box(Vector3.ZERO, Vector3(11.4, 0.4, 11.4), T.STONE, true)
	T.stairs(k, 0, 5.6, 3.0, 3, T.STONE)
	T.wing(k, Vector3(0, 0.4, -0.8), Vector3(8.4, 3.2, 8.0), T.WHITE, 1, "arch")
	for x in [-1.9, 0.0, 1.9]:
		k.box(Vector3(x, 0.4, 3.22), Vector3(1.2, 2.4, 0.08), T.GREEN.darkened(0.25))
	T.columns(k, 4.8, -4.6, 4.6, 5, 0.4, 2.9, T.WHITE, 0.16)
	k.roof_tier(Vector3(0, 3.4, 0), Vector2(11.6, 11.4), Vector2(7.6, 7.4), 1.5, tint, 3)
	k.box(Vector3(0, 4.9, 0), Vector3(6.4, 0.7, 6.2), T.WHITE)
	k.roof_tier(Vector3(0, 5.6, 0), Vector2(7.6, 7.4), Vector2(4.6, 4.4), 1.3, tint, 3)
	k.box(Vector3(0, 6.9, 0), Vector3(3.8, 0.6, 3.6), T.WHITE)
	k.roof_tier(Vector3(0, 7.5, 0), Vector2(4.8, 4.6), Vector2(0.16, 0.16), 2.6, tint, 4)
	k.cylinder(Vector3(0, 10.0, 0), 0.16, 0.03, 1.1, 6, T.GOLD)
	k.blob(Vector3(0, 10.5, 0), Vector3(0.22, 0.22, 0.22), T.GOLD)


## Eating house with the horned roof of Minang and dishes in the window.
static func _rumah_makan(k, tint):
	T.wing(k, Vector3(0, 0, -0.9), Vector3(7.2, 3.3, 5.0), Color("f3e6cc"), 1, "sash")
	T.shopfront(k, 0, 1.64, 6.4, T.RED.darkened(0.3))
	for i in 5:
		for j in 3:
			k.cylinder(Vector3(-2.5 + i * 0.32, 0.55 + j * 0.42, 1.74), 0.14, 0.14, 0.05, 8, [T.RED, T.GOLD, T.GREEN][(i + j) % 3])
	load("res://scripts/architecture/indonesia_models.gd")._saddle(k, Vector3(0, 0, -0.7), 3.0, Vector3(4.0, 3.2, 0.5), Vector3(4.4, 5.2, 1.8), tint, 10, T.RED.darkened(0.2))
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 4.3, 6.8, -0.7), Vector3(side * 4.6, 7.9, -0.7), 0.13, T.GOLD)
	T.sign_board(k, 0, 2.6, 2.2, 2.6, 0.9, T.RED.darkened(0.15), "fork")
	T.table(k, -2.2, 3.1, tint)
	T.table(k, 2.2, 3.1, tint)


## Longhouse of Sarawak: many doors along one gallery, on stilts.
static func _rumah_panjang(k, tint):
	for i in 8:
		for z in [-2.4, 0.0, 2.4]:
			k.box(Vector3(-7.0 + i * 2.0, 0, z), Vector3(0.2, 1.6, 0.2), T.WOOD.darkened(0.3), z > 0)
	k.solids.append(AABB(Vector3(-7.4, 0, -2.8), Vector3(14.8, 4.0, 3.2)))
	k.box(Vector3(0, 1.5, 0), Vector3(15.2, 0.2, 6.2), T.WOOD)
	k.box(Vector3(0, 1.7, -1.2), Vector3(14.6, 2.3, 3.2), T.WOOD.lightened(0.15))
	for i in 7:
		var x = -6.0 + i * 2.0
		T.door(k, x, 0.44, [T.RED, T.BLUE, T.GREEN, T.GOLD][i % 4], false, 1.7)
		T.quad(k, 2, Vector3(0, 1.7, -1.2), Vector2(7.3, 1.6), x, 0.8, 0.9, 0.9, MeshKit.window(T.GLASS))
	T.columns(k, 2.8, -7.2, 7.2, 8, 1.7, 2.2, T.WOOD.darkened(0.1), 0.09)
	k.box(Vector3(0, 2.3, 2.9), Vector3(15.0, 0.1, 0.1), T.WOOD.darkened(0.1))
	T.gable(k, Vector3(0, 3.9, 0), 16.0, 7.4, 2.4, tint, T.WOOD.lightened(0.15))
	for i in 5:
		k.box(Vector3(0, i * 0.33, 4.6 - i * 0.32), Vector3(1.3, 0.1, 0.36), T.WOOD, i % 2 == 0)


## Melaka house, known by its curved stairs of painted tiles.
static func _rumah_melaka(k, tint):
	for x in [-3.6, -1.2, 1.2, 3.6]:
		for z in [-2.8, -0.8, 1.2]:
			k.box(Vector3(x, 0, z), Vector3(0.36, 1.5, 0.36), T.STONE)
	k.solids.append(AABB(Vector3(-4.2, 0, -3.2), Vector3(8.4, 4.2, 4.8)))
	k.box(Vector3(0, 1.4, -0.8), Vector3(8.6, 0.2, 5.0), T.WOOD.darkened(0.2))
	T.wing(k, Vector3(0, 1.6, -1.2), Vector3(8.0, 2.6, 4.0), Color("7fa88f"), 1, "tall", [0])
	T.door(k, 0, 0.86, T.WOOD, true, 1.6)
	for x in [-2.6, 2.6]:
		T.quad(k, 0, Vector3(0, 1.6, -1.2), Vector2(4, 2), x, 0.3, 1.4, 1.9, T.WHITE)
		T.quad(k, 0, Vector3(0, 1.6, -1.2), Vector2(4, 2), x, 0.4, 1.2, 1.7, MeshKit.window(T.GLASS), 0.05)
	T.gable(k, Vector3(0, 4.2, -1.2), 9.4, 5.4, 2.7, tint, Color("7fa88f"))
	T.gable(k, Vector3(0, 3.7, 1.6), 3.6, 4.2, 1.6, tint.lightened(0.06), Color("7fa88f"))
	T.columns(k, 3.2, -1.4, 1.4, 2, 1.6, 2.1, T.WHITE, 0.1)
	k.box(Vector3(0, 1.4, 2.2), Vector3(3.2, 0.2, 2.4), T.WOOD)
	var tiles = [Color("e8776a"), Color("5fb3a8"), Color("f2b33d"), Color("2f6fae")]
	for i in 5:
		var w = 2.0 + 0.36 * (4 - i)
		k.box(Vector3(0, 0, 3.5 + (4 - i) * 0.3 - 0.1), Vector3(w, 0.29 * (i + 1), 0.32), T.WHITE, true)
		for j in 5:
			k.box(Vector3((j - 2) * w / 5.0, 0.29 * i + 0.04, 3.5 + (4 - i) * 0.3 + 0.07), Vector3(w / 5.0 - 0.06, 0.22, 0.02), tiles[(i + j) % 4])


## Bungalow of a hill station: timber frame, bay window, tall chimney.
static func _banglo(k, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(8.4, 5.6, 5.4), T.WHITE, 2)
	for x in [-4.0, -2.0, 0.0, 2.0, 4.0]:
		k.box(Vector3(x, 3.0, 1.93), Vector3(0.16, 2.6, 0.06), T.DARK)
	for x in [-3.0, 3.0]:
		k.beam(Vector3(x - 0.9, 3.1, 1.95), Vector3(x + 0.9, 5.4, 1.95), 0.12, T.DARK)
	T.gable(k, Vector3(0, 5.6, -0.8), 9.4, 6.4, 3.2, tint, T.WHITE)
	T.gable(k, Vector3(-2.2, 5.4, 1.2), 3.4, 4.2, 2.3, tint, T.WHITE)
	k.box(Vector3(-2.2, 0, 2.3), Vector3(2.6, 5.4, 1.2), T.WHITE, true)
	for y in [0.7, 3.5]:
		T.quad(k, 0, Vector3(-2.2, 0, 2.3), Vector2(1.3, 0.6), 0, y, 2.0, 1.5, MeshKit.window(T.GLASS))
	k.box(Vector3(3.0, 5.6, -1.6), Vector3(0.9, 4.0, 0.9), Color("b5654a"))
	T.door(k, 1.2, 1.96, T.GREEN.darkened(0.3))
	k.box(Vector3(1.2, 2.6, 2.6), Vector3(2.2, 0.18, 1.4), tint)
	T.hedge(k, 3.2, 3.2, 1.8, 0.5)
	for i in 6:
		k.blob(Vector3(-3.4 + i * 0.5, 0.3, 3.5), Vector3(0.26, 0.3, 0.24), MeshKit.foliage(Color("e36a8a") if i % 2 else Color("f2c230")))


static func _masjid_kubah(k, tint):
	k.box(Vector3.ZERO, Vector3(11.4, 0.4, 11.4), T.STONE, true)
	T.stairs(k, 0, 5.6, 3.6, 3, T.STONE)
	T.wing(k, Vector3(0, 0.4, -1.2), Vector3(8.6, 4.4, 7.4), T.WHITE, 1, "arch")
	T.arcade(k, 0, 3.6, 8.6, 3.4, 5, T.WHITE, 0.4)
	k.box(Vector3(0, 3.8, 3.0), Vector3(9.0, 0.3, 1.6), tint)
	k.box(Vector3(0, 4.8, -1.2), Vector3(9.0, 0.35, 7.8), tint)
	k.cylinder(Vector3(0, 5.1, -1.2), 2.7, 2.6, 0.9, 16, T.WHITE)
	T.dome(k, Vector3(0, 6.0, -1.2), 2.5, tint)
	for x in [-3.4, 3.4]:
		T.dome(k, Vector3(x, 5.1, 1.6), 0.8, tint)
	k.cylinder(Vector3(-4.9, 0.4, 4.2), 0.62, 0.5, 9.6, 10, T.WHITE)
	k.cylinder(Vector3(-4.9, 8.0, 4.2), 0.85, 0.85, 0.3, 10, tint)
	k.cylinder(Vector3(-4.9, 10.0, 4.2), 0.55, 0.5, 1.4, 10, T.WHITE)
	T.dome(k, Vector3(-4.9, 11.4, 4.2), 0.6, tint)
	k.solids.append(AABB(Vector3(-5.5, 0, 3.6), Vector3(1.2, 11.0, 1.2)))


## Hawker centre: an open roof over stalls and shared tables.
static func _hawker(k, tint):
	k.box(Vector3.ZERO, Vector3(11.6, 0.1, 9.6), Color("d8cdb4"))
	for x in [-5.2, 0.0, 5.2]:
		for z in [-4.2, 4.2]:
			k.box(Vector3(x, 0.1, z), Vector3(0.26, 3.4, 0.26), T.WHITE, true)
	T.gable(k, Vector3(0, 3.5, 0), 12.0, 10.2, 1.8, tint, T.WHITE)
	T.gable(k, Vector3(0, 4.9, 0), 12.2, 3.4, 1.0, tint.lightened(0.1), T.WHITE)
	var signs = [T.RED, T.GOLD, T.GREEN, T.BLUE, Color("e8762d")]
	for i in 5:
		var x = -4.4 + i * 2.2
		k.box(Vector3(x, 0.1, -3.3), Vector3(2.0, 1.0, 0.8), Color("cfd6d8"), true)
		k.box(Vector3(x, 2.2, -3.2), Vector3(2.0, 0.6, 0.12), signs[i])
		T.picture(k, ["fork", "cup", "bread", "cone", "fork"][i], Vector3(x, 2.5, -3.12), 0.22, T.WHITE)
		k.cylinder(Vector3(x - 0.4, 1.1, -3.3), 0.28, 0.32, 0.3, 9, T.DARK)
		k.blob(Vector3(x + 0.4, 1.2, -3.3), Vector3(0.3, 0.16, 0.24), signs[(i + 2) % 5])
	k.box(Vector3(0, 0.1, -3.9), Vector3(11.0, 2.6, 0.14), T.WHITE, true)
	for x in [-3.4, 0.0, 3.4]:
		for z in [-0.6, 2.4]:
			k.cylinder(Vector3(x, 0.1, z), 0.62, 0.62, 0.72, 10, T.WHITE)
			k.cylinder(Vector3(x, 0.78, z), 0.7, 0.7, 0.06, 10, tint)
			for i in 4:
				var a = TAU * i / 4.0 + 0.4
				k.cylinder(Vector3(x + cos(a) * 1.05, 0.1, z + sin(a) * 1.05), 0.2, 0.22, 0.42, 7, signs[i])


## Asir house of stone and mud, with rows of slate and painted window frames.
static func _rumah_asir(k, tint):
	var mud = Color("b98a5e")
	for i in 3:
		var w = 6.4 - i * 0.5
		k.frustum(Vector3(0, i * 2.7, -0.4), Vector2(w, w - 0.6), Vector2(w - 0.5, w - 1.1), 2.7, mud.lightened(0.05 * i))
		for r in 3:
			var ww = w - 0.17 * r
			for j in 5:
				for side in [-1.0, 1.0]:
					k.box(Vector3((j - 2) * ww / 5.0, i * 2.7 + 0.7 + r * 0.75, -0.4 + side * (ww * 0.5 - 0.3)), Vector3(0.95, 0.06, 0.3), T.STONE.darkened(0.2))
					k.box(Vector3(side * ww * 0.5, i * 2.7 + 0.7 + r * 0.75, -0.4 + (j - 2) * (ww - 0.6) / 5.0), Vector3(0.3, 0.06, 0.85), T.STONE.darkened(0.2))
	k.solids.append(AABB(Vector3(-3.1, 0, -3.2), Vector3(6.2, 8.1, 5.6)))
	for f in 3:
		var z = 2.5 - f * 0.25
		for x in ([-1.6, 1.6] if f == 0 else [-1.5, 0.0, 1.5]):
			k.box(Vector3(x, f * 2.7 + 1.0, z - 0.08), Vector3(0.9, 1.0, 0.14), [T.WHITE, tint, T.BLUE][f])
			k.box(Vector3(x, f * 2.7 + 1.14, z - 0.03), Vector3(0.6, 0.72, 0.14), MeshKit.window(T.DARK))
	k.box(Vector3(0, 0, 2.42), Vector3(1.4, 2.4, 0.3), tint)
	k.box(Vector3(0, 0, 2.5), Vector3(1.0, 2.1, 0.3), T.WOOD)
	k.box(Vector3(0, 8.1, -0.4), Vector3(5.2, 0.4, 4.6), T.WHITE)
	for x in [-2.4, 2.4]:
		for z in [-2.5, 1.7]:
			k.frustum(Vector3(x, 8.5, z), Vector2(0.5, 0.5), Vector2(0.08, 0.08), 0.8, T.WHITE)


## House that turns inward: rooms on every side of a garden with a pool.
static func _rumah_halaman(k, tint):
	var wall = Color("dcc092")
	T.wing(k, Vector3(0, 0, -4.2), Vector3(11.0, 5.4, 2.8), wall, 2, "arch", [0])
	T.parapet(k, Vector3(0, 5.4, -4.2), 11.0, 2.8, wall)
	for side in [-1.0, 1.0]:
		T.wing(k, Vector3(side * 4.4, 0, 0.6), Vector3(2.2, 3.2, 6.8), wall.lightened(0.06), 1, "arch", [0, 1, 3])
		T.parapet(k, Vector3(side * 4.4, 3.2, 0.6), 2.2, 6.8, wall)
		k.box(Vector3(side * 2.9, 0, 4.4), Vector3(3.4, 2.4, 0.5), wall, true)
		T.quad(k, 0, Vector3(side * 4.4, 0, 0.6), Vector2(1.1, 3.4), 0, 1.0, 0.8, 1.2, MeshKit.window(tint))
	T.arcade(k, 0, -2.5, 6.6, 2.9, 3, wall.lightened(0.1))
	k.box(Vector3(0, 2.4, 4.4), Vector3(3.0, 1.2, 0.6), wall)
	for side in [-1.0, 1.0]:
		k.frustum(Vector3(side * 1.3, 3.6, 4.4), Vector2(0.4, 0.4), Vector2(0.06, 0.06), 0.6, T.WHITE)
	k.box(Vector3(0, 3.0, 4.72), Vector3(2.2, 0.2, 0.05), tint)
	k.box(Vector3(0, 0, 0.8), Vector3(6.4, 0.06, 6.0), Color("c9b48c"))
	k.box(Vector3(0, 0, 0.6), Vector3(2.0, 0.34, 2.0), T.WHITE, true)
	k.box(Vector3(0, 0.3, 0.6), Vector3(1.6, 0.08, 1.6), Color("4fb3c4"))
	T.tree(k, -2.2, 2.4, 3.4, T.style("sa"))
	T.tree(k, 2.2, -0.8, 3.8, T.style("sa"))


## Rose-coloured mansion of Taif with carved wooden bays.
static func _rumah_taif(k, tint):
	var wall = Color("f0d9cc")
	T.wing(k, Vector3(0, 0, -0.8), Vector3(8.8, 9.6, 5.8), wall, 3, "arch")
	for x in [-2.8, 2.8]:
		k.box(Vector3(x, 2.6, 2.5), Vector3(1.9, 6.4, 0.9), tint)
		for f in 2:
			for i in 4:
				k.box(Vector3(x, 3.1 + f * 3.1 + i * 0.5, 2.96), Vector3(1.6, 0.34, 0.06), MeshKit.window(tint.lightened(0.25)) if i % 2 else tint.darkened(0.25))
		k.frustum(Vector3(x, 9.0, 2.5), Vector2(2.1, 1.1), Vector2(1.2, 0.4), 0.5, tint.darkened(0.2), true)
	T.door(k, 0, 2.14, tint.darkened(0.2), true)
	k.box(Vector3(0, 9.6, -0.8), Vector3(9.3, 0.35, 6.3), T.WHITE)
	T.parapet(k, Vector3(0, 9.9, -0.8), 9.0, 6.0, wall)
	T.arcade(k, 0, 0.6, 4.4, 1.9, 3, T.WHITE, 9.9)
	for i in 7:
		k.blob(Vector3(-1.8 + i * 0.6, 0.35, 3.4), Vector3(0.3, 0.32, 0.26), MeshKit.foliage(Color("e36a8a") if i % 2 else Color("5f8f4a")))


## Covered lane of the souq: shops on both sides under wooden beams.
static func _souq_beratap(k, tint):
	var wall = Color("cfa873")
	for side in [-1.0, 1.0]:
		k.box(Vector3(0, 0, side * 3.0), Vector3(13.4, 4.0, 1.4), wall, true)
		T.parapet(k, Vector3(0, 4.0, side * 3.0), 13.4, 1.4, wall)
		for i in 5:
			var x = -5.2 + i * 2.6
			for face in [-1.0, 1.0]:
				k.box(Vector3(x, 0, side * 3.0 + face * 0.7), Vector3(1.9, 2.5, 0.08), T.WOOD.darkened(0.2))
				k.box(Vector3(x, 0.7, side * 3.0 + face * 0.75), Vector3(1.6, 1.6, 0.06), MeshKit.window(Color("e8c98a")))
				for j in 3:
					k.box(Vector3(x - 0.5 + j * 0.5, 0.75, side * 3.0 + face * 0.86), Vector3(0.36, 0.5 + 0.2 * (j % 2), 0.16), [T.RED, T.BLUE, T.GOLD, T.GREEN, tint][(i + j) % 5])
	for i in 9:
		k.box(Vector3(-6.0 + i * 1.5, 3.7, 0), Vector3(0.24, 0.24, 5.2), T.WOOD)
	for i in 4:
		var x = -4.6 + i * 3.0
		var cloth = [Vector3(x - 1.1, 3.98, -2.2), Vector3(x + 1.1, 3.98, -2.2), Vector3(x + 1.1, 3.98, 2.2), Vector3(x - 1.1, 3.98, 2.2)]
		k.face(cloth, Vector3(x, 0, 0), tint if i % 2 else T.WHITE)
		k.face(cloth, Vector3(x, 9, 0), (tint if i % 2 else T.WHITE).darkened(0.2))
		k.blob(Vector3(x + 1.5, 3.2, 0), Vector3(0.2, 0.28, 0.2), MeshKit.lamp(Color("ffdf9a")))


## Perfume and oud shop with a giant bottle over the door.
static func _toko_parfum(k, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(5.2, 3.6, 4.2), Color("ead9b8"), 1, "arch")
	T.parapet(k, Vector3(0, 3.6, -0.6), 5.2, 4.2, Color("ead9b8"))
	T.shopfront(k, 0, 1.54, 4.6, tint.darkened(0.4))
	T.awning(k, 0, 3.1, 1.6, 4.8, tint, 0.9)
	k.box(Vector3(0, 3.6, 0.2), Vector3(1.7, 0.3, 1.1), T.GOLD)
	k.frustum(Vector3(0, 3.9, 0.2), Vector2(1.5, 0.9), Vector2(1.1, 0.7), 1.6, MeshKit.window(tint.lightened(0.35)), true)
	k.box(Vector3(0, 5.5, 0.2), Vector3(0.5, 0.35, 0.5), T.GOLD)
	k.blob(Vector3(0, 6.2, 0.2), Vector3(0.42, 0.42, 0.42), T.GOLD)
	for i in 4:
		k.cylinder(Vector3(-1.7 + i * 0.3, 0.6, 1.66), 0.1, 0.08, 0.35, 7, [T.GOLD, tint, T.RED, T.GREEN][i])
