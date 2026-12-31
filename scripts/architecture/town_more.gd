class_name TownMore
extends Reference
## More buildings of the kind in TownModels, for airports, travellers and play.

const T = preload("res://scripts/architecture/town_kit.gd")
const LEAF = Color("4f9a4c")


static func build(kind: String, k, s: Dictionary, tint: Color):
	match kind:
		"airport_terminal": _airport_terminal(k, s, tint)
		"supermarket": _supermarket(k, s, tint)
		"pharmacy": _pharmacy(k, s, tint)
		"petrol": _petrol(k, s, tint)
		"florist": _florist(k, s, tint)
		"hostel": _hostel(k, s, tint)
		"resort": _resort(k, s, tint)
		"aquarium": _aquarium(k, s, tint)
		"zoo_gate": _zoo_gate(k, s, tint)
		"carousel": _carousel(k, tint)
		"coaster": _coaster(k, tint)
		"theatre": _theatre(k, s, tint)
		"greenhouse": _greenhouse(k, tint)
		"farm_field": _farm_field(k, tint)
		"power_station": _power_station(k, s, tint)
		"train_depot": _train_depot(k, s, tint)
		"skate_park": _skate_park(k, tint)
		"tennis_court": _tennis_court(k, tint)
		"mixed_use": _mixed_use(k, s, tint)
		"courtyard_flats": _courtyard_flats(k, s, tint)
		_: return load("res://scripts/architecture/life_models.gd").build(kind, k, s, tint)
	return true


static func _airport_terminal(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.6), Vector3(19.0, 5.0, 7.0), s["wall"], 1, "none", [])
	for i in 9:
		T.quad(k, 0, Vector3(0, 0, -1.6), Vector2(9.5, 3.5), -8.0 + i * 2.0, 0.4, 1.8, 4.0, MeshKit.window(Color("8fc3cc")))
		T.quad(k, 2, Vector3(0, 0, -1.6), Vector2(9.5, 3.5), -8.0 + i * 2.0, 0.4, 1.8, 4.0, MeshKit.window(Color("8fc3cc")))
	# A roof like a wave.
	var n = 14
	for i in n:
		var x0 = -10.0 + 20.0 * i / n
		var x1 = -10.0 + 20.0 * (i + 1) / n
		var y0 = 5.3 + sin(i * PI * 2.0 / n) * 0.8
		var y1 = 5.3 + sin((i + 1) * PI * 2.0 / n) * 0.8
		var strip = [Vector3(x0, y0, -5.8), Vector3(x1, y1, -5.8), Vector3(x1, y1 + 0.5, 4.4), Vector3(x0, y0 + 0.5, 4.4)]
		k.face(strip, Vector3(0, -30, 0), tint if i % 2 else tint.lightened(0.1))
		k.face(strip, Vector3(0, 60, 0), tint.darkened(0.4))
	T.columns(k, 3.8, -8.4, 8.4, 6, 0, 5.4, T.WHITE, 0.16)
	T.sign_board(k, 0, 3.7, 2.1, 5.0, 1.1, T.BLUE, "star")
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 5.0, 0, 2.6), Vector3(1.2, 0.5, 0.7), tint.lightened(0.2), true)
	k.box(Vector3(0, 0, 3.0), Vector3(19.4, 0.08, 4.6), Color("cfc8b8"))


static func _supermarket(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.4), Vector3(15.0, 4.4, 8.6), s["wall"], 1, "none")
	T.shopfront(k, 0, 2.94, 13.4, T.DARK, 2.9)
	k.box(Vector3(0, 3.2, 3.1), Vector3(15.4, 1.3, 0.5), tint)
	T.sign_board(k, 0, 3.35, 3.4, 2.4, 1.6, tint.darkened(0.25), "bag")
	T.deck(k, Vector3(0, 4.4, -1.4), 15.0, 8.6, tint)
	for i in 5:
		k.box(Vector3(5.2 + i * 0.3, 0, 4.2), Vector3(0.1, 0.8, 0.8), T.STONE)
	for i in 4:
		k.blob(Vector3(-6.0 + i * 0.7, 0.75, 3.8), Vector3(0.3, 0.24, 0.3), [T.RED, T.GOLD, T.GREEN, Color("e8762d")][i])
	k.box(Vector3(-4.95, 0, 3.8), Vector3(3.0, 0.55, 0.8), T.WOOD, true)


static func _pharmacy(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(5.2, 3.2, 4.0), T.WHITE, 1, "sash")
	T.shopfront(k, 0, 1.44, 4.8, T.GREEN.darkened(0.2))
	T.awning(k, 0, 3.0, 1.5, 5.0, T.GREEN)
	T.roof(k, s, Vector3(0, 3.2, -0.6), 5.9, 4.8, 1.4, tint)
	for size in [Vector3(1.3, 0.42, 0.2), Vector3(0.42, 1.3, 0.2)]:
		k.box(Vector3(0, 4.9 - size.y * 0.5, 1.75), size, MeshKit.lamp(Color("59c06a")))
	k.box(Vector3(0, 3.2, 1.75), Vector3(0.12, 1.2, 0.12), T.DARK)


static func _petrol(k, s, tint):
	k.box(Vector3.ZERO, Vector3(11.6, 0.08, 9.6), Color("8f9294"))
	T.wing(k, Vector3(0, 0, -3.2), Vector3(8.0, 3.0, 2.8), s["wall"], 1, "none")
	T.shopfront(k, 0, -1.76, 7.2, tint)
	k.box(Vector3(0, 4.0, 1.6), Vector3(10.4, 0.6, 5.6), T.WHITE)
	k.box(Vector3(0, 4.12, 1.6), Vector3(10.5, 0.3, 5.7), tint)
	for x in [-3.0, 3.0]:
		k.box(Vector3(x, 0, 1.6), Vector3(1.2, 0.2, 3.2), T.STONE, true)
		k.box(Vector3(x, 0.2, 1.6), Vector3(0.3, 3.8, 0.3), T.WHITE, true)
		for z in [0.7, 2.5]:
			k.box(Vector3(x, 0.2, z), Vector3(0.7, 1.4, 0.5), tint)
			k.box(Vector3(x, 1.0, z + 0.27), Vector3(0.5, 0.4, 0.04), T.WHITE)
	T.sign_board(k, 0, 3.0, -1.7, 1.6, 0.9, tint, "leaf")


static func _florist(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(4.8, 3.0, 3.6), s["second"], 1)
	T.shopfront(k, 0, 1.04, 4.4, T.GREEN.darkened(0.3))
	T.roof(k, s, Vector3(0, 3.0, -0.8), 5.6, 4.4, 1.6, tint)
	T.awning(k, 0, 2.9, 1.1, 4.6, Color("e36a8a"))
	var blooms = [Color("e36a8a"), Color("f2c230"), Color("f4f1ea"), Color("7a4fa0"), T.RED]
	for i in 10:
		var at = Vector3(-2.1 + (i % 5) * 1.05, 0, 1.9 + (i / 5) * 0.6)
		k.cylinder(at, 0.2, 0.26, 0.34, 7, Color("a9654a"))
		k.blob(at + Vector3.UP * 0.58, Vector3(0.3, 0.28, 0.3), blooms[i % 5], 0.14, i)


static func _hostel(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(8.8, 8.4, 5.6), s["second"], 3, "sash")
	T.roof(k, s, Vector3(0, 8.4, -0.6), 9.8, 6.6, 2.0, tint)
	T.shopfront(k, -1.6, 2.24, 4.6, T.WOOD)
	T.sign_board(k, 2.8, 1.8, 2.3, 1.8, 1.2, tint.darkened(0.2), "bed")
	for f in [1, 2]:
		for i in 4:
			k.box(Vector3(-3.3 + i * 2.2, f * 2.8 + 0.5, 2.3), Vector3(1.1, 0.24, 0.3), [T.RED, T.GOLD][i % 2])
	for i in 3:
		k.beam(Vector3(2.0 + i * 0.6, 0.35, 3.2), Vector3(2.4 + i * 0.6, 0.7, 3.2), 0.07, T.BLUE)
	T.table(k, -2.6, 3.4, tint)


## Holiday bungalows round a pool.
static func _resort(k, s, tint):
	k.box(Vector3.ZERO, Vector3(17.4, 0.08, 13.4), Color("e3d3ac"))
	T.wing(k, Vector3(0, 0, -4.4), Vector3(10.0, 6.0, 4.0), s["wall"], 2, "arch" if s["arch"] else "tall")
	T.roof(k, s, Vector3(0, 6.0, -4.4), 11.4, 5.4, 2.2, tint)
	T.shopfront(k, 0, -2.36, 5.0, s["trim"])
	for f in [-3.2, 3.2]:
		T.balcony(k, f, 3.0, -2.4, 2.4, T.WHITE)
	for side in [-1.0, 1.0]:
		for z in [-0.4, 4.0]:
			T.wing(k, Vector3(side * 6.8, 0, z), Vector3(2.8, 2.6, 2.8), s["second"], 1)
			T.roof(k, s, Vector3(side * 6.8, 2.6, z), 3.6, 3.6, 1.4, tint)
	k.box(Vector3(0, 0.02, 2.2), Vector3(7.8, 0.12, 5.0), T.WHITE)
	k.box(Vector3(0, 0.05, 2.2), Vector3(7.0, 0.12, 4.2), Color("58b9c9"))
	for x in [-3.0, 0.0, 3.0]:
		k.beam(Vector3(x, 0, 5.6), Vector3(x, 2.1, 5.6), 0.07, T.WOOD)
		k.cylinder(Vector3(x, 1.9, 5.6), 1.0, 0.05, 0.5, 8, [T.RED, T.GOLD, T.BLUE][int(x / 3.0) + 1])
		k.box(Vector3(x + 0.8, 0.2, 5.6), Vector3(0.6, 0.1, 1.6), T.WHITE)
	T.tree(k, -4.7, 1.0, 4.2, s)
	T.tree(k, 4.7, 1.0, 4.2, s)


## Glass dome with fish swimming behind the front window.
static func _aquarium(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.4), Vector3(13.0, 4.6, 7.0), T.WHITE, 1, "none")
	k.box(Vector3(0, 4.6, -1.4), Vector3(13.4, 0.3, 7.4), tint)
	k.cylinder(Vector3(0, 4.9, -1.4), 3.4, 3.4, 0.9, 16, tint.lightened(0.2))
	T.dome(k, Vector3(0, 5.8, -1.4), 3.2, MeshKit.window(Color("7cc7d8")), T.WHITE)
	for side in [-1.0, 1.0]:
		var c = Vector3(side * 4.0, 0, 2.1)
		k.box(c + Vector3.UP * 0.5, Vector3(4.2, 3.2, 0.14), MeshKit.window(Color("3f8fb5")))
		for i in 5:
			var at = c + Vector3(-1.4 + i * 0.7, 1.1 + (i * 7 % 5) * 0.45, 0.12)
			var color = [Color("f2893a"), T.GOLD, T.RED, T.WHITE, Color("e36a8a")][i]
			k.blob(at, Vector3(0.28, 0.17, 0.06), color)
			k.face([at + Vector3(0.2, 0, 0.02), at + Vector3(0.46, 0.16, 0.02), at + Vector3(0.46, -0.16, 0.02)], at - Vector3(0, 0, 1), color)
	T.shopfront(k, 0, 2.14, 3.0, tint)
	# A whale over the door.
	k.blob(Vector3(-0.2, 4.4, 2.7), Vector3(1.4, 0.65, 0.5), Color("3f6fa0"), 0.02, 3)
	k.blob(Vector3(-0.35, 4.2, 2.85), Vector3(1.1, 0.42, 0.42), T.WHITE)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(1.0, 4.5, 2.7), Vector3(1.8, 5.1, 2.7 + side * 0.4), 0.2, Color("3f6fa0"))


static func _zoo_gate(k, s, tint):
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 3.6, 0, 0), Vector3(1.6, 3.6, 1.6), s["wall"], true)
		T.roof(k, s, Vector3(side * 3.6, 3.6, 0), 2.4, 2.4, 1.2, tint)
		T.hedge(k, side * 5.2, 0, 1.4, 0.6)
	k.box(Vector3(0, 3.2, 0), Vector3(5.8, 0.9, 0.3), T.WOOD)
	for i in 3:
		T.picture(k, ["leaf", "star", "leaf"][i], Vector3(-1.8 + i * 1.8, 3.65, 0.2), 0.34, T.WHITE)
	# An elephant and a giraffe look over the wall.
	k.blob(Vector3(-1.5, 4.7, 0), Vector3(0.7, 0.6, 0.6), Color("8f98a3"), 0.02, 2)
	k.beam(Vector3(-1.5, 4.7, 0.5), Vector3(-1.5, 3.9, 0.9), 0.24, Color("8f98a3"))
	for side in [-1.0, 1.0]:
		k.blob(Vector3(-1.5 + side * 0.65, 4.8, -0.05), Vector3(0.4, 0.45, 0.1), Color("7d8691"))
		k.blob(Vector3(-1.5 + side * 0.25, 4.85, 0.52), Vector3(0.06, 0.08, 0.05), T.DARK)
	k.beam(Vector3(1.5, 4.1, 0), Vector3(1.6, 6.0, 0), 0.4, Color("e2b04e"))
	k.blob(Vector3(1.6, 6.2, 0.2), Vector3(0.3, 0.28, 0.5), Color("e2b04e"))
	for i in 5:
		k.box(Vector3(1.5, 4.3 + i * 0.35, 0.2), Vector3(0.24, 0.16, 0.05), Color("8a5a30"))


static func _carousel(k, tint):
	k.cylinder(Vector3.ZERO, 3.6, 3.6, 0.35, 16, tint)
	k.solids.append(AABB(Vector3(-2.6, 0, -2.6), Vector3(5.2, 0.36, 5.2)))
	k.cylinder(Vector3(0, 0.35, 0), 0.6, 0.6, 3.4, 10, T.GOLD)
	k.solids.append(AABB(Vector3(-0.6, 0, -0.6), Vector3(1.2, 3.6, 1.2)))
	var n = 12
	for i in n:
		var a = TAU * i / n
		var b = TAU * (i + 1) / n
		var p = Vector3(cos(a) * 3.8, 3.6, sin(a) * 3.8)
		var q = Vector3(cos(b) * 3.8, 3.6, sin(b) * 3.8)
		k.face([p, q, Vector3(0, 5.6, 0)], Vector3(0, 3, 0), tint if i % 2 else T.WHITE)
		k.face([p, q, Vector3(0, 3.7, 0)], Vector3(0, 9, 0), T.GOLD.lightened(0.3))
		k.box((p + q) * 0.5 - Vector3.UP * 0.4, Vector3(0.4, 0.4, 0.4), MeshKit.lamp(Color("ffe08a")))
	for i in 6:
		var a = TAU * i / 6.0
		var at = Vector3(cos(a) * 2.6, 0.35, sin(a) * 2.6)
		k.beam(at, at + Vector3.UP * 3.3, 0.07, T.GOLD)
		k.xf = Transform(Basis(Vector3.UP, -a), at + Vector3.UP * (0.8 + 0.3 * (i % 2)))
		var coat = [T.WHITE, Color("8a5a36"), Color("e36a8a"), T.BLUE.lightened(0.3), T.GOLD, Color("5a5f66")][i]
		k.blob(Vector3.ZERO, Vector3(0.24, 0.26, 0.55), coat)
		k.beam(Vector3(0, 0.1, 0.42), Vector3(0, 0.62, 0.68), 0.2, coat)
		k.beam(Vector3(0, 0.6, 0.62), Vector3(0, 0.48, 0.95), 0.17, coat)
		for z in [-0.34, 0.34]:
			k.beam(Vector3(0, -0.1, z), Vector3(0, -0.6, z * 1.5), 0.1, coat.darkened(0.15))
		k.box(Vector3(0, 0.2, 0), Vector3(0.36, 0.1, 0.4), T.RED)
	k.xf = Transform.IDENTITY
	k.cylinder(Vector3(0, 5.5, 0), 0.1, 0.03, 0.8, 5, T.GOLD)


## A small roller coaster: one loop of track over a garden.
static func _coaster(k, tint):
	k.box(Vector3.ZERO, Vector3(17.6, 0.05, 11.6), Color("8dbf63"))
	var points = []
	for i in 41:
		var a = TAU * i / 40.0
		points.append(Vector3(cos(a) * 7.4, 3.4 + sin(a * 2.0 + 0.5) * 2.0 + cos(a * 3.0) * 0.7, sin(a) * 4.4))
	for i in 40:
		var p = points[i]
		var q = points[i + 1]
		var out = Vector3(p.x / 7.4, 0, p.z / 4.4).normalized() * 0.42
		k.beam(p + out, q + out, 0.13, tint)
		k.beam(p - out, q - out, 0.13, tint)
		k.beam(p + out, p - out, 0.09, T.WHITE)
		if i % 4 == 0:
			k.beam(Vector3(p.x, 0, p.z), p, 0.18, T.WHITE)
			k.solids.append(AABB(Vector3(p.x - 0.15, 0, p.z - 0.15), Vector3(0.3, p.y, 0.3)))
	for i in 3:
		var p = points[9 + i]
		k.box(p + Vector3.UP * 0.1, Vector3(1.0, 0.5, 0.7), [T.RED, T.GOLD, T.BLUE][i])
		k.blob(p + Vector3.UP * 0.75, Vector3(0.28, 0.28, 0.28), T.WHITE)
	k.box(Vector3(0, 0, 0), Vector3(3.4, 0.4, 2.0), T.STONE, true)
	T.awning(k, 0, 2.6, -0.6, 3.4, tint)
	for x in [-1.6, 1.6]:
		k.box(Vector3(x, 0, -0.6), Vector3(0.12, 2.6, 0.12), T.WHITE)


static func _theatre(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.6), Vector3(12.0, 7.4, 8.0), s["wall"], 2, "arch" if s["arch"] else "tall")
	T.columns(k, 3.4, -4.6, 4.6, 6, 0.4, 5.6, T.WHITE, 0.28)
	k.box(Vector3(0, 0, 3.0), Vector3(11.0, 0.4, 1.8), T.STONE, true)
	T.stairs(k, 0, 3.9, 6.0, 3, T.STONE)
	k.box(Vector3(0, 6.0, 3.0), Vector3(11.0, 0.8, 1.6), T.WHITE)
	T.roof(k, s, Vector3(0, 7.4, -1.6), 13.0, 9.0, 2.6, tint)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 3.0, 2.0, 2.44), Vector3(1.5, 3.4, 0.08), tint)
	T.sign_board(k, 0, 6.1, 3.8, 2.2, 0.8, T.RED.darkened(0.2), "film")


static func _greenhouse(k, tint):
	var glass = Color("b7dfe0")
	k.box(Vector3.ZERO, Vector3(9.0, 0.5, 5.0), T.STONE, true)
	T.wing(k, Vector3(0, 0.5, 0), Vector3(8.8, 2.0, 4.8), glass, 1, "grid", [], glass.lightened(0.2))
	T.gable(k, Vector3(0, 2.5, 0), 9.0, 5.0, 1.6, glass.lightened(0.15), glass)
	for i in 5:
		k.box(Vector3(-4.4 + i * 2.2, 0.5, 2.43), Vector3(0.1, 2.0, 0.1), tint)
		k.beam(Vector3(-4.4 + i * 2.2, 2.5, 2.5), Vector3(-4.4 + i * 2.2, 4.12, 0), 0.1, tint)
	T.door(k, 0, 2.5, tint)
	for i in 6:
		k.blob(Vector3(-3.8 + i * 1.5, 0.35, 3.2), Vector3(0.4, 0.4, 0.35), MeshKit.foliage(LEAF), 0.15, i)


static func _farm_field(k, tint):
	k.box(Vector3.ZERO, Vector3(11.8, 0.1, 9.8), Color("8a6440"))
	for row in 8:
		var z = -4.2 + row * 1.2
		k.box(Vector3(0, 0.1, z), Vector3(11.2, 0.12, 0.5), Color("77522f"))
		for i in 14:
			k.frustum(Vector3(-5.3 + i * 0.82, 0.2, z), Vector2(0.14, 0.14), Vector2(0.46, 0.4), 0.42 + 0.08 * (i % 3), MeshKit.foliage(tint if (row / 2) % 2 == 0 else LEAF), true)
	# Scarecrow in the shape of a Countryball.
	k.beam(Vector3(0, 0, 0.6), Vector3(0, 1.8, 0.6), 0.1, T.WOOD)
	k.blob(Vector3(0, 1.9, 0.6), Vector3(0.42, 0.42, 0.42), Color("e2bf5c"))
	k.cylinder(Vector3(0, 2.2, 0.6), 0.55, 0.05, 0.4, 8, T.WOOD)
	for side in [-0.15, 0.15]:
		k.blob(Vector3(side, 1.98, 1.0), Vector3(0.07, 0.09, 0.04), T.DARK)


static func _power_station(k, s, tint):
	T.wing(k, Vector3(-3.0, 0, 0), Vector3(6.4, 5.0, 7.0), s["wall"], 1, "band", [0])
	T.deck(k, Vector3(-3.0, 5.0, 0), 6.4, 7.0, tint)
	# Water wheel house: clean power.
	for i in 3:
		var at = Vector3(2.4 + (i % 2) * 2.4, 0, -2.6 + i * 2.6)
		k.box(at, Vector3(1.8, 1.6, 1.4), Color("7f8a8f"), true)
		for j in 3:
			k.cylinder(at + Vector3(-0.5 + j * 0.5, 1.6, 0), 0.12, 0.08, 0.7, 6, T.WHITE)
	for x in [1.2, 6.0]:
		k.beam(Vector3(x, 0, 3.6), Vector3(x, 5.6, 3.6), 0.2, T.STONE)
	k.beam(Vector3(1.2, 5.4, 3.6), Vector3(6.0, 5.4, 3.6), 0.18, T.STONE)
	for i in 3:
		k.beam(Vector3(2.0 + i * 1.6, 5.3, 3.6), Vector3(2.4 + (i % 2) * 2.4, 2.4, -2.6 + i * 2.6), 0.05, T.DARK)
	T.sign_board(k, -3.0, 2.8, 3.6, 1.6, 1.3, T.GOLD, "flame")


static func _train_depot(k, s, tint):
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 4.9, 0, 0), Vector3(0.4, 4.6, 13.0), s["wall"], true)
	k.box(Vector3(0, 0, -6.4), Vector3(9.8, 4.6, 0.4), s["wall"], true)
	for i in 3:
		var x = -3.2 + i * 3.2
		T.gable(k, Vector3(x, 4.6, 0), 3.3, 13.4, 1.4, tint, s["wall"])
	for x in [-2.2, 2.2]:
		for side in [-0.53, 0.53]:
			k.box(Vector3(x + side, 0, 0), Vector3(0.1, 0.16, 12.6), T.STONE)
		k.box(Vector3(x, 0.4, -1.2), Vector3(1.66, 2.0, 7.0), T.WHITE, true)
		k.box(Vector3(x, 0.8, -1.2), Vector3(1.7, 0.3, 7.02), tint)
		k.box(Vector3(x, 1.4, 2.32), Vector3(1.3, 0.7, 0.06), MeshKit.window(T.GLASS))


static func _skate_park(k, tint):
	k.box(Vector3.ZERO, Vector3(11.8, 0.12, 7.8), Color("c6c9cb"))
	for side in [-1.0, 1.0]:
		for i in 5:
			var a = PI * 0.5 * i / 5.0
			var b = PI * 0.5 * (i + 1) / 5.0
			var p = Vector3(side * (3.2 + sin(a) * 2.2), 0.12 + (1.0 - cos(a)) * 1.7, 0)
			var q = Vector3(side * (3.2 + sin(b) * 2.2), 0.12 + (1.0 - cos(b)) * 1.7, 0)
			k.face([p - Vector3(0, 0, 3.4), p + Vector3(0, 0, 3.4), q + Vector3(0, 0, 3.4), q - Vector3(0, 0, 3.4)], Vector3(side * 5.0, -9, 0), tint.lightened(0.05 * i))
		k.box(Vector3(side * 5.6, 0, 0), Vector3(0.5, 1.85, 6.8), tint.darkened(0.2), true)
	k.box(Vector3(0, 0.12, 0), Vector3(2.4, 0.5, 1.4), T.GOLD, true)
	k.beam(Vector3(-1.6, 0.6, 2.6), Vector3(1.6, 0.6, 2.6), 0.09, T.DARK)


static func _tennis_court(k, tint):
	k.box(Vector3.ZERO, Vector3(11.8, 0.06, 7.8), Color("3f8f5b"))
	k.box(Vector3.ZERO, Vector3(9.4, 0.07, 5.2), tint)
	for x in [-4.7, -2.3, 2.3, 4.7]:
		k.box(Vector3(x, 0, 0), Vector3(0.08, 0.08, 5.2 if abs(x) > 3 else 4.0), T.WHITE)
	for z in [-2.6, -2.0, 0.0, 2.0, 2.6]:
		k.box(Vector3(0, 0, z), Vector3(9.4 if z != 0 else 4.6, 0.08, 0.08), T.WHITE)
	for z in [-3.0, 3.0]:
		k.box(Vector3(0, 0, z), Vector3(0.1, 1.0, 0.1), T.DARK, true)
	k.box(Vector3(0, 0.15, 0), Vector3(0.04, 0.75, 5.9), Color("e9ecec"))
	k.box(Vector3(0, 0.88, 0), Vector3(0.07, 0.1, 5.9), T.WHITE)
	k.box(Vector3(0, 0, -3.6), Vector3(0.7, 1.6, 0.5), T.WOOD, true)


## Shops below, offices and homes above.
static func _mixed_use(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(11.0, 3.4, 8.0), s["wall"].darkened(0.06), 1, "none")
	T.wing(k, Vector3(-1.4, 3.4, -0.8), Vector3(8.0, 8.4, 7.2), s["wall"], 3, "tall", [])
	T.wing(k, Vector3(3.9, 3.4, -0.8), Vector3(3.0, 5.6, 6.4), s["second"], 2, "sash", [])
	T.shopfront(k, -2.8, 3.44, 5.0, T.DARK)
	T.shopfront(k, 2.8, 3.44, 5.0, tint.darkened(0.3))
	T.awning(k, -2.8, 3.2, 3.5, 5.0, tint)
	T.awning(k, 2.8, 3.2, 3.5, 5.0, T.GREEN)
	T.roof(k, s, Vector3(-1.4, 11.8, -0.8), 9.0, 8.2, 1.9, tint)
	T.roof(k, s, Vector3(3.9, 9.0, -0.8), 3.6, 7.0, 1.2, tint)
	for f in 3:
		T.balcony(k, -1.4, 3.4 + f * 2.8, 2.8, 2.4, s["second"])


static func _courtyard_flats(k, s, tint):
	T.wing(k, Vector3(0, 0, -4.0), Vector3(13.0, 8.4, 3.6), s["wall"], 3)
	for side in [-1.0, 1.0]:
		T.wing(k, Vector3(side * 4.9, 0, 1.4), Vector3(3.2, 8.4, 7.2), s["second"], 3, "sash", [])
		T.roof(k, s, Vector3(side * 4.9, 8.4, 1.4), 3.9, 7.8, 1.4, tint)
		T.hedge(k, side * 2.4, 4.6, 1.4, 0.4)
	T.roof(k, s, Vector3(0, 8.4, -4.0), 13.6, 4.4, 1.6, tint)
	T.door(k, 0, -2.16, s["trim"], true)
	T.tree(k, 0, 1.6, 4.6, s)
	k.cylinder(Vector3(0, 0, 1.6), 1.1, 1.1, 0.3, 12, T.STONE)
