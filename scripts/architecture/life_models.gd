class_name LifeModels
extends Reference
## Places to spend time together: mosques, a clothes shop, a camping ground, a
## night market, a festival ground, and small things to play with.

const T = preload("res://scripts/architecture/town_kit.gd")
const CANVAS = Color("f6e7c8")

## How a mosque is built where it stands: roof, minaret, number of minarets.
const MOSQUES = {"tr": ["ottoman", "pencil", 2], "eg": ["ribbed", "tiers", 1], "ma": ["hips", "square", 1], "ae": ["onion", "slim", 2], "ps": ["stone", "square", 1],
		"cn": ["pagoda", "pavilion", 1], "sg": ["onion", "slim", 2], "th": ["onion", "slim", 1], "za": ["onion", "slim", 1]}


## Buildings in the manner of a country.
static func build(kind: String, k, s: Dictionary, tint: Color):
	match kind:
		"mosque": _mosque(k, s, tint)
		"clothing_shop": _clothing_shop(k, s, tint)
		_: return false
	return true


## Things that look the same everywhere.
static func prop(model_id: String, k, tint: Color):
	match model_id:
		"rail_curve": _rail_curve(k)
		"camping": _camping(k, tint)
		"night_market": _night_market(k, tint)
		"festival_ground": _festival_ground(k, tint)
		"trampoline": _trampoline(k, tint)
		"kite_stand": _kite_stand(k, tint)
		"garden_plot": _garden_plot(k)
		"race_gate": _race_gate(k, tint)
		"clean_kit": _clean_kit(k, tint)
		"firework_box": _firework_box(k, tint)
		"kite_model": _kite(k, tint)
		"race_flag": _race_flag(k, tint)
		"litter": _litter(k, tint)
		"beat_ring": _beat_ring(k, tint)
		"helicopter_body": _helicopter_body(k, tint)
		"helicopter_rotor": _helicopter_rotor(k)
		"cabin_heli", "cabin_plane", "cabin_train", "cabin_boat": _cabin(k, model_id.substr(6))
		"cabin_needle":
			k.box(Vector3(0, 0, 0.012), Vector3(0.012, 0.085, 0.006), tint)
		"roadwork_barrier", "roadwork_sign", "roadwork_arrow", "roadwork_hole": _roadwork(k, model_id.substr(9), tint)
		"garden_sprout": _sprout(k, 0)
		"garden_leaf": _sprout(k, 1)
		"garden_ripe": _sprout(k, 2)
		_: return false
	return true


# --- Mosques -----------------------------------------------------------------

static func _mosque(k, s, tint):
	var how = MOSQUES.get(s["id"], ["plain", "slim", 1])
	var wall = T.WHITE
	match how[0]:
		"ottoman": wall = Color("e2ddd0")
		"ribbed", "stone": wall = Color("e0cda4")
		"pagoda": wall = Color("e9e2d4")
	k.box(Vector3(0, 0, 0), Vector3(13.4, 0.4, 13.4), T.STONE, true)
	T.stairs(k, 0, 6.6, 4.0, 3, T.STONE)
	T.wing(k, Vector3(0, 0.4, -1.6), Vector3(9.6, 4.6, 8.0), wall, 1, "arch")
	T.arcade(k, 0, 3.8, 9.6, 3.5, 5, wall, 0.4)
	k.box(Vector3(0, 4.0, 3.1), Vector3(10.0, 0.3, 2.0), wall.darkened(0.08))
	# The tall doorway.
	k.box(Vector3(0, 0.4, 2.44), Vector3(2.0, 2.8, 0.12), tint.darkened(0.2))
	k.box(Vector3(0, 0.4, 2.52), Vector3(1.4, 2.4, 0.1), T.WOOD)
	var top = Vector3(0, 5.0, -1.6)
	match how[0]:
		"ottoman":
			k.box(top, Vector3(10.0, 0.3, 8.4), wall.darkened(0.1))
			for side in [-1.0, 1.0]:
				T.dome(k, top + Vector3(side * 3.1, 0.2, 0), 1.7, tint)
				T.dome(k, top + Vector3(side * 3.6, 0.2, 2.9), 0.9, tint)
			T.dome(k, top + Vector3(0, 0.2, 2.6), 1.6, tint)
			k.cylinder(top + Vector3(0, 0.3, -0.2), 2.8, 2.7, 1.5, 16, wall)
			for i in 8:
				var a = TAU * i / 8.0
				k.box(top + Vector3(cos(a) * 2.75, 0.7, sin(a) * 2.75 - 0.2), Vector3(0.4, 0.8, 0.4), MeshKit.window(T.GLASS))
			T.dome(k, top + Vector3(0, 1.8, -0.2), 2.6, tint)
		"ribbed":
			T.parapet(k, top, 9.6, 8.0, wall.darkened(0.06))
			k.cylinder(top + Vector3(0, 0, -0.4), 2.3, 2.2, 1.3, 14, wall)
			T.dome(k, top + Vector3(0, 1.3, -0.4), 2.15, tint)
			for i in 12:
				var a = TAU * i / 12.0
				var dir = Vector3(cos(a), 0, sin(a))
				k.beam(top + Vector3(0, 1.4, -0.4) + dir * 2.2, top + Vector3(0, 3.2, -0.4) + dir * 1.35, 0.14, tint.lightened(0.16))
		"hips":
			for i in 3:
				k.roof_tier(top + Vector3(0, 0, -2.6 + i * 2.6), Vector2(10.2, 2.7), Vector2(8.6, 0.1), 1.2, tint, 4)
		"pagoda":
			k.roof_tier(top, Vector2(11.4, 9.8), Vector2(6.4, 4.8), 1.3, tint, 4)
			k.box(top + Vector3.UP * 1.3, Vector3(5.8, 1.3, 4.2), wall)
			k.roof_tier(top + Vector3.UP * 2.6, Vector2(7.4, 5.8), Vector2(3.0, 0.2), 1.7, tint, 5)
			k.cylinder(top + Vector3.UP * 4.2, 0.12, 0.04, 0.8, 6, T.GOLD)
		"stone", "plain":
			T.parapet(k, top, 9.6, 8.0, wall.darkened(0.08))
			k.cylinder(top + Vector3(0, 0, -0.2), 2.4, 2.3, 0.9, 14, wall)
			T.dome(k, top + Vector3(0, 0.9, -0.2), 2.2, tint)
		_:
			k.box(top, Vector3(10.0, 0.35, 8.4), tint)
			k.cylinder(top + Vector3(0, 0.3, -0.2), 2.5, 2.4, 1.0, 16, wall)
			T.dome(k, top + Vector3(0, 1.3, -0.2), 2.5, tint)
			for x in [-3.7, 3.7]:
				T.dome(k, top + Vector3(x, 0.3, 2.9), 0.85, tint)
	for i in how[2]:
		_minaret(k, how[1], Vector3(-5.6 if i == 0 else 5.6, 0.4, 5.3), wall, tint)


static func _minaret(k, kind: String, at: Vector3, wall: Color, tint: Color):
	match kind:
		"pencil":
			k.box(at, Vector3(1.5, 2.4, 1.5), wall)
			k.cylinder(at + Vector3.UP * 2.4, 0.55, 0.46, 8.6, 12, wall)
			for y in [6.0, 8.8]:
				k.cylinder(at + Vector3.UP * y, 0.5, 0.85, 0.35, 12, wall.darkened(0.08))
				k.cylinder(at + Vector3.UP * (y + 0.35), 0.85, 0.85, 0.3, 12, wall)
			k.cylinder(at + Vector3.UP * 11.0, 0.55, 0.02, 2.6, 12, tint)
		"square":
			k.box(at, Vector3(1.9, 8.2, 1.9), wall)
			for y in [2.6, 5.2]:
				for side in 4:
					T.quad(k, side, at, Vector2(0.95, 0.95), 0, y, 0.6, 1.2, tint)
			k.box(at + Vector3.UP * 8.2, Vector3(2.2, 0.35, 2.2), tint)
			k.box(at + Vector3.UP * 8.55, Vector3(1.0, 1.7, 1.0), wall)
			T.dome(k, at + Vector3.UP * 10.25, 0.5, tint)
		"tiers":
			k.box(at, Vector3(1.8, 4.6, 1.8), wall)
			k.box(at + Vector3.UP * 4.6, Vector3(2.2, 0.35, 2.2), wall.darkened(0.1))
			k.cylinder(at + Vector3.UP * 4.95, 0.75, 0.7, 2.9, 8, wall)
			k.cylinder(at + Vector3.UP * 7.85, 1.0, 1.0, 0.3, 8, wall.darkened(0.1))
			k.cylinder(at + Vector3.UP * 8.15, 0.5, 0.45, 1.8, 8, wall)
			T.dome(k, at + Vector3.UP * 9.95, 0.55, tint)
		"pavilion":
			k.box(at, Vector3(1.9, 3.4, 1.9), wall)
			k.roof_tier(at + Vector3.UP * 3.4, Vector2(3.2, 3.2), Vector2(1.5, 1.5), 0.8, tint, 3)
			k.box(at + Vector3.UP * 4.2, Vector3(1.4, 1.9, 1.4), wall)
			k.roof_tier(at + Vector3.UP * 6.1, Vector2(2.7, 2.7), Vector2(0.2, 0.2), 1.6, tint, 4)
			k.cylinder(at + Vector3.UP * 7.6, 0.08, 0.03, 0.7, 6, T.GOLD)
		_:
			k.cylinder(at, 0.62, 0.5, 8.8, 10, wall)
			k.cylinder(at + Vector3.UP * 7.4, 0.88, 0.88, 0.3, 10, tint)
			k.cylinder(at + Vector3.UP * 8.8, 0.55, 0.5, 1.3, 10, wall)
			T.dome(k, at + Vector3.UP * 10.1, 0.58, tint)
	k.solids.append(AABB(at - Vector3(0.8, 0.4, 0.8), Vector3(1.6, 9.0, 1.6)))


# --- Shops and grounds ---------------------------------------------------------

static func _clothing_shop(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.7), Vector3(7.4, 3.6, 4.4), s["wall"], 1, "none")
	T.shopfront(k, 0, 1.56, 6.8, tint.darkened(0.25), 2.7)
	T.awning(k, 0, 3.0, 1.6, 7.2, tint)
	T.roof(k, s, Vector3(0, 3.6, -0.7), 8.0, 5.2, 1.5, tint)
	# A shirt on the sign.
	var c = Vector3(0, 4.0, 1.95)
	k.box(Vector3(0, 3.35, 1.8), Vector3(2.4, 1.3, 0.14), T.WHITE)
	T._flat(k, c + Vector3(0, 0, -0.06), [[-0.45, 0.4], [-0.95, 0.05], [-0.7, -0.25], [-0.48, -0.08], [-0.48, -0.75], [0.48, -0.75], [0.48, -0.08], [0.7, -0.25], [0.95, 0.05], [0.45, 0.4], [0.0, 0.2]], 0.62, tint)
	# Round stands in the window, dressed like Countryballs.
	for i in 2:
		var x = -2.1 + i * 4.2
		k.cylinder(Vector3(x, 0, 2.3), 0.3, 0.34, 0.45, 10, T.WOOD)
		k.blob(Vector3(x, 0.92, 2.3), Vector3(0.44, 0.44, 0.44), [T.GOLD, T.BLUE][i])
		k.cylinder(Vector3(x, 1.2, 2.3), 0.5, 0.5, 0.05, 12, [T.RED, T.GREEN][i])
		k.cylinder(Vector3(x, 1.25, 2.3), 0.28, 0.24, 0.26, 10, [T.RED, T.GREEN][i])
	k.solids.append(AABB(Vector3(-2.5, 0, 2.0), Vector3(0.8, 1.2, 0.6)))
	k.solids.append(AABB(Vector3(1.7, 0, 2.0), Vector3(0.8, 1.2, 0.6)))


static func _tent(k, at: Vector3, turn: float, color: Color):
	var was = k.xf
	k.xf = was * Transform(Basis(Vector3.UP, turn), at)
	var a = [Vector3(-1.5, 0, 1.5), Vector3(-1.5, 0, -1.5), Vector3(0, 2.1, -1.5), Vector3(0, 2.1, 1.5)]
	for side in [1.0, -1.0]:
		var p = []
		for v in a:
			p.append(Vector3(v.x * side, v.y, v.z))
		k.face(p, Vector3.ZERO, color if side > 0 else color.lightened(0.1))
		k.face(p, Vector3(side * -20, 9, 0), color.darkened(0.3))
		# Flaps folded open.
		k.face([Vector3(side * 1.5, 0, 1.5), Vector3(side * 0.6, 0, 1.75), Vector3(0, 2.1, 1.5)], Vector3(0, 0.5, 0), color.darkened(0.1))
	k.face([Vector3(-1.5, 0, -1.5), Vector3(1.5, 0, -1.5), Vector3(0, 2.1, -1.5)], Vector3.ZERO, color.darkened(0.12))
	k.box(Vector3(0, 0, 0), Vector3(2.8, 0.06, 2.9), Color("8a6b48"))
	k.box(Vector3(0, 0.06, -0.3), Vector3(1.1, 0.14, 1.9), T.BLUE.lightened(0.2))
	k.solids.append(k.xf.xform(AABB(Vector3(-1.5, 0, -1.5), Vector3(3.0, 1.7, 0.3))))
	for side in [-1.4, 1.1]:
		k.solids.append(k.xf.xform(AABB(Vector3(side, 0, -1.5), Vector3(0.3, 0.9, 3.0))))
	k.xf = was


static func _camping(k, tint):
	k.box(Vector3.ZERO, Vector3(11.6, 0.05, 9.6), Color("86a85a"))
	_tent(k, Vector3(-3.5, 0.03, -2.6), 0.35, tint)
	_tent(k, Vector3(3.5, 0.03, -2.6), -0.35, T.GOLD if tint != T.GOLD else T.BLUE)
	# The fire, with logs to sit on.
	for i in 9:
		var a = TAU * i / 9.0
		k.blob(Vector3(cos(a) * 0.62, 0.12, 1.2 + sin(a) * 0.62), Vector3(0.18, 0.15, 0.18), T.STONE.darkened(0.1 * (i % 2)))
	for i in 3:
		var a = PI * i / 3.0
		var way = Vector3(cos(a), 0, sin(a)) * 0.5
		k.beam(Vector3(0, 0.16, 1.2) - way, Vector3(0, 0.3, 1.2) + way, 0.16, T.WOOD.darkened(0.2))
	k.cylinder(Vector3(0, 0.2, 1.2), 0.3, 0.02, 0.85, 7, MeshKit.lamp(Color("ff9a2e")))
	k.cylinder(Vector3(0.05, 0.2, 1.2), 0.17, 0.02, 0.55, 6, MeshKit.lamp(Color("ffe07a")))
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 2.2, 0.24, 0.2), Vector3(side * 2.2, 0.24, 2.2), 0.42, T.WOOD)
		k.solids.append(AABB(Vector3(side * 2.2 - 0.2, 0, 0.2), Vector3(0.4, 0.42, 2.0)))
	k.beam(Vector3(-1.0, 0.24, 3.5), Vector3(1.0, 0.24, 3.5), 0.42, T.WOOD)
	k.solids.append(AABB(Vector3(-0.6, 0, 0.6), Vector3(1.2, 0.5, 1.2)))
	# A lantern on a pole and a cool box.
	k.cylinder(Vector3(-5.2, 0, 3.6), 0.06, 0.06, 2.0, 6, T.WOOD)
	k.beam(Vector3(-5.2, 1.95, 3.6), Vector3(-4.7, 1.95, 3.6), 0.06, T.WOOD)
	k.box(Vector3(-4.7, 1.5, 3.6), Vector3(0.24, 0.36, 0.24), MeshKit.lamp(Color("ffd27a")))
	k.box(Vector3(4.6, 0, 1.2), Vector3(0.9, 0.55, 0.6), T.BLUE, true)
	k.box(Vector3(4.6, 0.55, 1.2), Vector3(0.94, 0.12, 0.64), T.WHITE)


## Strings of little lamps between two places.
static func _lamps(k, from: Vector3, to: Vector3, n: int):
	var last = from
	for i in range(1, n + 1):
		var t = float(i) / n
		var at = from.linear_interpolate(to, t) - Vector3.UP * sin(t * PI) * 0.6
		k.beam(last, at, 0.03, T.DARK)
		if i < n:
			k.blob(at - Vector3.UP * 0.1, Vector3(0.11, 0.13, 0.11), MeshKit.lamp([Color("ffd27a"), Color("ff9a7a"), Color("ffe9b0")][i % 3]))
		last = at


static func _stall(k, x: float, z: float, back: float, color: Color, icon: String):
	k.box(Vector3(x, 0.05, z), Vector3(2.5, 0.95, 0.8), T.WOOD, true)
	k.box(Vector3(x, 1.0, z), Vector3(2.6, 0.07, 1.0), T.WOOD.lightened(0.2))
	for side in [-1.2, 1.2]:
		for d in [0.0, -back * 1.6]:
			k.box(Vector3(x + side, 0.05, z + d), Vector3(0.09, 2.4, 0.09), T.DARK)
	for i in 5:
		var a = x - 1.4 + i * 0.56
		var strip = [Vector3(a, 2.35, z + back * 0.8), Vector3(a + 0.56, 2.35, z + back * 0.8), Vector3(a + 0.56, 2.75, z - back * 1.7), Vector3(a, 2.75, z - back * 1.7)]
		k.face(strip, Vector3(a, 0, z), (color if i % 2 == 0 else T.WHITE).darkened(0.25))
		k.face(strip, Vector3(a, 9, z), color if i % 2 == 0 else T.WHITE)
	for i in 5:
		k.blob(Vector3(x - 0.9 + i * 0.45, 1.2, z), Vector3(0.17, 0.15, 0.2), [T.RED, T.GOLD, T.GREEN, Color("e8762d"), Color("f6d468")][(i + int(abs(x))) % 5])
	k.blob(Vector3(x, 2.15, z), Vector3(0.14, 0.16, 0.14), MeshKit.lamp(Color("ffd27a")))
	if back > 0.0:
		k.box(Vector3(x, 2.0, z - 1.55), Vector3(1.2, 0.7, 0.08), color.darkened(0.15))
		T.picture(k, icon, Vector3(x, 2.35, z - 1.48), 0.26, T.WHITE)


static func _night_market(k, tint):
	k.box(Vector3.ZERO, Vector3(13.6, 0.05, 9.6), Color("b9ab92"))
	var colors = [tint, T.GOLD, T.GREEN, T.BLUE]
	for i in 4:
		var x = -4.9 + i * 3.27
		_stall(k, x, -2.4, 1.0, colors[i], ["fork", "cup", "bread", "cone"][i])
	for i in 2:
		_stall(k, [-4.9, 4.9][i], 2.6, -1.0, colors[(i + 2) % 4], "fork")
	for x in [-6.4, 6.4]:
		for z in [-4.4, 4.4]:
			k.box(Vector3(x, 0, z), Vector3(0.14, 3.9, 0.14), T.WOOD, true)
	_lamps(k, Vector3(-6.4, 3.85, 4.4), Vector3(6.4, 3.85, 4.4), 12)
	_lamps(k, Vector3(-6.4, 3.85, 4.4), Vector3(6.4, 3.85, -4.4), 13)
	_lamps(k, Vector3(6.4, 3.85, 4.4), Vector3(-6.4, 3.85, -4.4), 13)
	for x in [-1.2, 1.2]:
		k.cylinder(Vector3(x, 0.05, 2.4), 0.5, 0.5, 0.66, 10, T.WOOD)
		k.cylinder(Vector3(x, 0.7, 2.4), 0.6, 0.6, 0.06, 10, tint)


static func _festival_ground(k, tint):
	k.box(Vector3.ZERO, Vector3(15.6, 0.05, 11.6), Color("cdbb95"))
	# A stage with a curtain and lights.
	k.box(Vector3(0, 0, -3.8), Vector3(8.0, 0.8, 3.4), T.WOOD, true)
	k.box(Vector3(0, 0.8, -5.3), Vector3(8.0, 3.4, 0.16), tint, true)
	for i in 8:
		k.box(Vector3(-3.5 + i, 0.8, -5.2), Vector3(0.5, 3.4, 0.14), tint.lightened(0.14))
	for x in [-4.0, 4.0]:
		k.box(Vector3(x, 0, -2.3), Vector3(0.22, 4.6, 0.22), T.DARK, true)
		k.box(Vector3(x, 0, -5.3), Vector3(0.22, 4.6, 0.22), T.DARK)
		k.box(Vector3(x * 1.32, 0, -3.0), Vector3(1.0, 1.6, 0.9), T.DARK, true)
		k.cylinder(Vector3(x * 1.32, 0.95, -2.52), 0.3, 0.3, 0.02, 10, T.STONE)
	k.box(Vector3(0, 4.6, -3.8), Vector3(8.8, 0.24, 3.6), T.WHITE)
	for i in 5:
		k.cylinder(Vector3(-3.2 + i * 1.6, 4.3, -2.2), 0.2, 0.13, 0.3, 8, MeshKit.lamp([Color("ffd27a"), Color("9ad8ff"), Color("ffa0b4")][i % 3]))
	# Flags across the ground, in many colours, for any celebration.
	var points = [Vector3(-7.4, 4.0, 5.4), Vector3(0, 4.6, -2.3), Vector3(7.4, 4.0, 5.4)]
	for x in [-7.4, 7.4]:
		k.cylinder(Vector3(x, 0, 5.4), 0.09, 0.07, 4.1, 6, T.WHITE)
		k.solids.append(AABB(Vector3(x - 0.1, 0, 5.3), Vector3(0.2, 4.0, 0.2)))
	for j in 3:
		var from = points[j]
		var to = points[(j + 1) % 3]
		for i in 14:
			var at = from.linear_interpolate(to, i / 14.0) - Vector3.UP * sin(PI * i / 14.0) * 0.5
			var next = from.linear_interpolate(to, (i + 1) / 14.0) - Vector3.UP * sin(PI * (i + 1) / 14.0) * 0.5
			var tone = [tint, T.GOLD, T.BLUE, T.GREEN, T.WHITE][i % 5]
			for side in [-9.0, 9.0]:
				k.face([at, next, (at + next) * 0.5 - Vector3.UP * 0.5], at + (next - at).cross(Vector3.UP).normalized() * side, tone)
	for x in [-5.4, 5.4]:
		k.cylinder(Vector3(x, 0.05, 1.8), 0.08, 0.08, 2.2, 6, T.WOOD)
		k.cylinder(Vector3(x, 2.0, 1.8), 1.3, 0.05, 0.6, 10, tint if x < 0 else T.GOLD)
		k.cylinder(Vector3(x, 0.05, 1.8), 0.7, 0.7, 0.8, 10, T.WOOD)
		k.solids.append(AABB(Vector3(x - 0.6, 0, 1.2), Vector3(1.2, 0.85, 1.2)))


# --- Small things ----------------------------------------------------------------

static func _trampoline(k, tint):
	for i in 8:
		var a = TAU * (i + 0.5) / 8.0
		k.beam(Vector3(cos(a) * 1.35, 0, sin(a) * 1.35), Vector3(cos(a) * 1.35, 0.55, sin(a) * 1.35), 0.09, T.STONE)
	k.cylinder(Vector3(0, 0.5, 0), 1.45, 1.45, 0.12, 18, tint)
	k.cylinder(Vector3(0, 0.6, 0), 1.18, 1.18, 0.03, 18, T.DARK)
	k.cylinder(Vector3(0, 0.625, 0), 0.4, 0.4, 0.015, 12, T.WHITE)
	k.solids.append(AABB(Vector3(-1.3, 0, -1.3), Vector3(2.6, 0.6, 2.6)))


static func _kite(k, tint):
	var p = [Vector3(0, 0.75, 0), Vector3(0.55, 0.15, 0), Vector3(0, -0.75, 0), Vector3(-0.55, 0.15, 0)]
	for side in [-9.0, 9.0]:
		k.face([p[0], p[1], Vector3(0, 0.15, 0)], Vector3(0, 0, side), tint)
		k.face([p[3], p[0], Vector3(0, 0.15, 0)], Vector3(0, 0, side), T.GOLD)
		k.face([p[1], p[2], Vector3(0, 0.15, 0)], Vector3(0, 0, side), T.GOLD)
		k.face([p[2], p[3], Vector3(0, 0.15, 0)], Vector3(0, 0, side), tint)
	for i in 4:
		var y = -0.95 - i * 0.32
		k.beam(Vector3(sin(i) * 0.1, y + 0.32, 0), Vector3(sin(i + 1.0) * 0.1, y, 0), 0.03, T.WHITE)
		k.box(Vector3(sin(i + 1.0) * 0.1, y, 0), Vector3(0.24, 0.1, 0.03), tint if i % 2 else T.BLUE)


static func _kite_stand(k, tint):
	k.box(Vector3(0, 0, 0), Vector3(1.9, 0.12, 1.1), T.WOOD, true)
	for x in [-0.85, 0.85]:
		k.box(Vector3(x, 0.1, -0.3), Vector3(0.1, 2.3, 0.1), T.WOOD, true)
	k.box(Vector3(0, 2.3, -0.3), Vector3(1.9, 0.1, 0.12), T.WOOD)
	var was = k.xf
	for i in 2:
		k.xf = was * Transform(Basis(Vector3.BACK, -0.25 + i * 0.5).scaled(Vector3.ONE * 0.8), Vector3(-0.42 + i * 0.86, 1.6, -0.2 + i * 0.05))
		_kite(k, tint if i == 0 else T.GREEN)
	k.xf = was
	for i in 3:
		k.cylinder(Vector3(-0.5 + i * 0.5, 0.12, 0.3), 0.13, 0.13, 0.2, 8, [T.WHITE, tint, T.GOLD][i])


static func _garden_plot(k):
	k.box(Vector3.ZERO, Vector3(3.7, 0.12, 3.7), Color("7a5236"))
	for side in [-1.0, 1.0]:
		k.box(Vector3(0, 0, side * 1.85), Vector3(3.8, 0.26, 0.12), T.WOOD)
		k.box(Vector3(side * 1.85, 0, 0), Vector3(0.12, 0.26, 3.8), T.WOOD)
	for i in 3:
		k.frustum(Vector3(0, 0.1, -1.1 + i * 1.1), Vector2(3.4, 0.7), Vector2(3.2, 0.36), 0.14, Color("8f6240"))
	# Watering can.
	k.cylinder(Vector3(1.45, 0.2, 1.5), 0.17, 0.14, 0.3, 9, T.BLUE)
	k.beam(Vector3(1.3, 0.3, 1.5), Vector3(0.98, 0.54, 1.5), 0.06, T.BLUE)


## A row of three plants for the garden: sprouts, leaves, ripe.
static func _sprout(k, stage: int):
	var leaf = MeshKit.foliage(Color("5faa4a"))
	for i in 3:
		var at = Vector3(-1.05 + i * 1.05, 0, 0)
		if stage == 0:
			k.blob(at + Vector3(-0.07, 0.1, 0), Vector3(0.1, 0.04, 0.05), leaf)
			k.blob(at + Vector3(0.07, 0.13, 0), Vector3(0.1, 0.04, 0.05), leaf.lightened(0.12))
			continue
		var h = 0.5 if stage == 1 else 0.8
		k.beam(at, at + Vector3.UP * h, 0.05, leaf)
		for j in 4:
			var a = TAU * j / 4.0 + i
			k.blob(at + Vector3(cos(a) * 0.2, h * (0.45 + 0.12 * j), sin(a) * 0.2), Vector3(0.18, 0.06, 0.14), leaf.lightened(0.08 * (j % 2)))
		if stage == 2:
			for j in 3:
				var a = TAU * j / 3.0 + 0.5
				k.blob(at + Vector3(cos(a) * 0.17, 0.32 + j * 0.16, sin(a) * 0.17), Vector3(0.12, 0.12, 0.12), [T.RED, T.GOLD, Color("e8762d")][i])


static func _race_gate(k, tint):
	for x in [-2.4, 2.4]:
		k.box(Vector3(x, 0, 0), Vector3(0.5, 0.2, 0.9), T.DARK)
		k.box(Vector3(x, 0.2, 0), Vector3(0.24, 3.0, 0.24), tint, true)
	k.box(Vector3(0, 3.1, 0), Vector3(5.1, 0.8, 0.16), T.WHITE)
	for i in 12:
		for j in 2:
			if (i + j) % 2 == 0:
				for side in [-1.0, 1.0]:
					k.box(Vector3(-2.33 + i * 0.424, 3.1 + j * 0.4, side * 0.09), Vector3(0.424, 0.4, 0.02), T.DARK)


# --- Road works ---------------------------------------------------------------

static func _roadwork(k, which: String, tint):
	match which:
		"barrier":
			for x in [-1.15, 1.15]:
				k.box(Vector3(x, 0, 0), Vector3(0.14, 0.12, 0.66), T.DARK)
				k.box(Vector3(x, 0.1, 0), Vector3(0.1, 1.1, 0.1), T.WHITE)
				k.cylinder(Vector3(x, 1.2, 0), 0.1, 0.1, 0.05, 8, T.DARK)
				k.blob(Vector3(x, 1.32, 0), Vector3(0.1, 0.11, 0.1), MeshKit.lamp(Color("ffb02e")))
			for y in [0.42, 0.82]:
				k.box(Vector3(0, y, 0), Vector3(2.8, 0.27, 0.07), T.WHITE)
				# Slanting stripes, the same from both sides.
				for i in 6:
					var x = -1.2 + i * 0.46
					T._flat(k, Vector3(x, y, 0.037), [[-0.05, 0], [0.13, 0], [0.27, 0.27], [0.09, 0.27]], 1.0, tint)
					T._flat(k, Vector3(x, y, -0.05), [[-0.05, 0], [0.13, 0], [0.27, 0.27], [0.09, 0.27]], 1.0, tint)
			k.solids.append(AABB(Vector3(-1.4, 0, -0.12), Vector3(2.8, 1.15, 0.24)))
		"sign":
			for z in [-0.26, 0.26]:
				k.beam(Vector3(-0.3, 0, z), Vector3(-0.3, 0.7, 0), 0.06, T.DARK)
				k.beam(Vector3(0.3, 0, z), Vector3(0.3, 0.7, 0), 0.06, T.DARK)
			for face in [[0.0, 1.0], [PI, 1.0]]:
				var was = k.xf
				k.xf = was * Transform(Basis(Vector3.UP, face[0]), Vector3.ZERO)
				T._flat(k, Vector3(0, 0.55, 0.03), [[0, -0.02], [0.52, 0.5], [0, 1.02], [-0.52, 0.5]], 1.0, T.DARK)
				T._flat(k, Vector3(0, 0.55, 0.05), [[0, 0.05], [0.45, 0.5], [0, 0.95], [-0.45, 0.5]], 1.0, tint)
				# A ball with a shovel beside a heap of sand.
				k.blob(Vector3(-0.1, 1.12, 0.1), Vector3(0.1, 0.1, 0.02), T.DARK)
				k.beam(Vector3(0.0, 1.2, 0.11), Vector3(0.17, 0.93, 0.11), 0.035, T.DARK)
				T._flat(k, Vector3(0.12, 0.86, 0.11), [[-0.1, 0], [0.16, 0], [0.05, 0.12]], 1.0, T.DARK)
				k.xf = was
			k.solids.append(AABB(Vector3(-0.4, 0, -0.2), Vector3(0.8, 1.5, 0.4)))
		"arrow":
			k.box(Vector3(0, 0, 0), Vector3(1.5, 0.16, 0.8), T.DARK)
			for x in [-0.6, 0.6]:
				k.box(Vector3(x, 0.14, 0), Vector3(0.09, 0.8, 0.09), T.STONE)
			k.box(Vector3(0, 0.8, 0), Vector3(1.8, 1.0, 0.1), T.DARK)
			for side in [1.0, -1.0]:
				for i in 5:
					k.box(Vector3(-0.6 + i * 0.24, 1.25, side * 0.06), Vector3(0.12, 0.12, 0.04), MeshKit.lamp(tint))
				for at in [[0.42, 1.43], [0.42, 1.07], [0.24, 1.6], [0.24, 0.9], [0.6, 1.25]]:
					k.box(Vector3(at[0], at[1], side * 0.06), Vector3(0.12, 0.12, 0.04), MeshKit.lamp(tint))
			k.solids.append(AABB(Vector3(-0.9, 0, -0.4), Vector3(1.8, 1.8, 0.8)))
		"hole":
			k.box(Vector3.ZERO, Vector3(1.5, 0.075, 1.5), Color("3b2f26"))
			for i in 7:
				var a = TAU * i / 7.0
				k.blob(Vector3(cos(a) * 0.74, 0.08, sin(a) * 0.74), Vector3(0.26, 0.12, 0.22), Color("8a6a48"), 0.2, i)
			k.blob(Vector3(0.55, 0.1, -0.5), Vector3(0.42, 0.42, 0.38), Color("a07c52"), 0.15, 3)
			k.beam(Vector3(0.5, 0.35, -0.45), Vector3(0.1, 1.15, -0.2), 0.05, T.WOOD)
			for x in [-1.05, 1.05]:
				for z in [-1.05, 1.05]:
					k.box(Vector3(x, 0, z), Vector3(0.22, 0.09, 0.22), T.DARK)
					k.cylinder(Vector3(x, 0.09, z), 0.06, 0.05, 0.75, 8, tint)
			for y in [0.45, 0.72]:
				for side in [-1.05, 1.05]:
					k.beam(Vector3(-1.05, y, side), Vector3(1.05, y, side), 0.045, T.WHITE if y < 0.6 else tint)
					k.beam(Vector3(side, y, -1.05), Vector3(side, y, 1.05), 0.045, T.WHITE if y < 0.6 else tint)
			k.solids.append(AABB(Vector3(-1.1, 0, -1.1), Vector3(2.2, 0.85, 2.2)))


# --- Helicopter and cabins ---------------------------------------------------

static func helicopter(k, at: Vector3, tint):
	k.xf = Transform(Basis.IDENTITY, at)
	_helicopter_body(k, tint)
	k.xf = Transform(Basis.IDENTITY, at + Vector3(0, 2.62, 0))
	_helicopter_rotor(k)
	k.xf = Transform.IDENTITY
	k.solids.append(AABB(at + Vector3(-0.8, 0, -1.7), Vector3(1.6, 2.2, 3.2)))


## The nose points to -Z; the skids stand on the ground.
static func _helicopter_body(k, tint):
	k.blob(Vector3(0, 1.3, 0), Vector3(0.95, 0.85, 1.45), tint)
	k.blob(Vector3(0, 1.45, -0.62), Vector3(0.84, 0.7, 1.02), MeshKit.window(Color("8fc7dc")))
	k.box(Vector3(0, 1.0, -0.1), Vector3(1.86, 0.16, 1.7), T.WHITE)
	k.beam(Vector3(0, 1.55, 1.0), Vector3(0, 1.85, 3.6), 0.34, tint)
	k.frustum(Vector3(0, 1.7, 3.55), Vector2(0.12, 0.7), Vector2(0.08, 0.36), 0.95, T.WHITE)
	k.box(Vector3(0, 1.72, 3.1), Vector3(1.3, 0.07, 0.34), T.WHITE)
	# Tail rotor, standing still enough to be seen.
	k.box(Vector3(0.16, 1.55, 3.62), Vector3(0.04, 1.0, 0.1), T.DARK)
	k.box(Vector3(0.16, 2.0, 3.62), Vector3(0.04, 0.1, 1.0), T.DARK)
	k.cylinder(Vector3(0, 2.05, 0), 0.32, 0.18, 0.34, 8, T.WHITE)
	k.cylinder(Vector3(0, 2.36, 0), 0.07, 0.07, 0.28, 6, T.DARK)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 0.85, 0.08, -1.5), Vector3(side * 0.85, 0.08, 1.2), 0.1, T.DARK)
		k.beam(Vector3(side * 0.85, 0.08, -1.5), Vector3(side * 0.85, 0.24, -1.72), 0.1, T.DARK)
		for z in [-0.7, 0.6]:
			k.beam(Vector3(side * 0.85, 0.1, z), Vector3(side * 0.45, 0.7, z), 0.08, T.DARK)
	k.box(Vector3(0, 0.62, -1.28), Vector3(0.2, 0.14, 0.14), MeshKit.lamp(Color("fff2c0")))


static func _helicopter_rotor(k):
	k.cylinder(Vector3(0, -0.08, 0), 0.16, 0.16, 0.14, 8, T.STONE)
	for turn in 2:
		k.xf = k.xf * Transform(Basis(Vector3.UP, PI * 0.5 * turn), Vector3.ZERO)
		k.box(Vector3(0, 0, 0), Vector3(5.2, 0.04, 0.26), T.DARK)
		for side in [-1.0, 1.0]:
			k.box(Vector3(side * 2.45, 0.004, 0), Vector3(0.32, 0.045, 0.27), T.GOLD)


## What the driver sees round the window. The eye is in the middle, looking
## to -Z; everything stays below and at the rim, so that the view stays wide.
static func _cabin(k, which: String):
	var dark = Color("2f3640")
	var rim = Color("4c5664")
	k.box(Vector3(0, -0.72, -0.78), Vector3(2.3, 0.3, 0.42), dark)
	k.beam(Vector3(-1.1, -0.42, -0.86), Vector3(1.1, -0.42, -0.86), 0.12, rim)
	# Two dials with marks.
	for x in [-0.2, 0.2]:
		var was = k.xf
		k.xf = was * Transform(Basis(Vector3.RIGHT, -0.5), Vector3(x, -0.3, -0.73))
		k.box(Vector3(0, -0.13, -0.02), Vector3(0.28, 0.26, 0.03), rim)
		for i in 9:
			var a = lerp(-2.1, 2.1, i / 8.0)
			k.box(Vector3(sin(a) * 0.095, cos(a) * 0.095 - 0.007, 0.0), Vector3(0.014, 0.014, 0.012), T.WHITE if i < 6 else T.GOLD)
		k.xf = was
	for i in 5:
		k.box(Vector3(0.5 + (i % 3) * 0.1, -0.41, -0.72 + (i / 3) * 0.09), Vector3(0.05, 0.03, 0.05), [T.RED, T.GREEN, T.GOLD, T.BLUE, T.WHITE][i])
	match which:
		"train":
			for x in [-1.05, 1.05]:
				k.beam(Vector3(x, -0.6, -0.95), Vector3(x * 0.96, 0.75, -0.8), 0.12, rim)
			k.beam(Vector3(-1.0, 0.72, -0.82), Vector3(1.0, 0.72, -0.82), 0.14, rim)
			# The lever for power and brake.
			k.beam(Vector3(-0.55, -0.44, -0.62), Vector3(-0.55, -0.24, -0.7), 0.035, T.STONE)
			k.blob(Vector3(-0.55, -0.22, -0.7), Vector3(0.05, 0.05, 0.05), T.RED)
		"plane", "heli":
			for x in [-1.0, 1.0]:
				k.beam(Vector3(x * 1.05, -0.5, -0.9), Vector3(x * 0.55, 0.72, -0.72), 0.09, rim)
			k.beam(Vector3(-0.56, 0.7, -0.74), Vector3(0.56, 0.7, -0.74), 0.09, rim)
			if which == "plane":
				k.beam(Vector3(-0.16, -0.47, -0.55), Vector3(0.16, -0.47, -0.55), 0.04, T.DARK)
				for x in [-0.17, 0.17]:
					k.beam(Vector3(x, -0.48, -0.55), Vector3(x, -0.36, -0.56), 0.04, T.DARK)
			else:
				k.beam(Vector3(0, -0.62, -0.5), Vector3(0, -0.44, -0.55), 0.035, T.DARK)
				k.blob(Vector3(0, -0.42, -0.55), Vector3(0.035, 0.05, 0.035), T.RED)
		"boat":
			# A wheel with six spokes.
			for i in 12:
				var a = TAU * i / 12.0
				var b = TAU * (i + 1) / 12.0
				k.beam(Vector3(cos(a) * 0.2, -0.5 + sin(a) * 0.2, -0.56), Vector3(cos(b) * 0.2, -0.5 + sin(b) * 0.2, -0.56), 0.035, T.WOOD)
				if i % 2 == 0:
					k.beam(Vector3(0, -0.5, -0.56), Vector3(cos(a) * 0.27, -0.5 + sin(a) * 0.27, -0.56), 0.022, T.WOOD)


## A flat ring on the ground that shrinks with the beat.
static func _beat_ring(k, tint):
	for i in 28:
		var a = TAU * i / 28.0
		var b = TAU * (i + 1) / 28.0
		k.face([Vector3(cos(a), 0, sin(a)) * 1.0, Vector3(cos(b), 0, sin(b)) * 1.0, Vector3(cos(b), 0, sin(b)) * 1.16, Vector3(cos(a), 0, sin(a)) * 1.16], Vector3(0, -9, 0), MeshKit.lamp(tint))


static func _race_flag(k, tint):
	k.cylinder(Vector3(0, 0, 0), 0.22, 0.05, 0.3, 8, T.DARK)
	k.cylinder(Vector3(0, 0, 0), 0.035, 0.03, 2.6, 6, T.WHITE)
	for side in [-9.0, 9.0]:
		k.face([Vector3(0, 2.55, 0), Vector3(0.95, 2.2, 0), Vector3(0, 1.8, 0)], Vector3(0, 0, side), tint)


static func _clean_kit(k, tint):
	for i in 3:
		var x = -0.7 + i * 0.7
		k.frustum(Vector3(x, 0, -0.1), Vector2(0.5, 0.5), Vector2(0.62, 0.62), 0.95, [T.GREEN, T.GOLD, T.BLUE][i])
		k.box(Vector3(x, 0.95, -0.1), Vector3(0.66, 0.1, 0.66), [T.GREEN, T.GOLD, T.BLUE][i].darkened(0.2))
	k.solids.append(AABB(Vector3(-1.0, 0, -0.4), Vector3(2.0, 1.0, 0.6)))
	k.box(Vector3(0, 0, -0.5), Vector3(0.1, 2.1, 0.1), T.WOOD)
	k.box(Vector3(0, 1.4, -0.45), Vector3(1.6, 0.75, 0.08), tint)
	T._flat(k, Vector3(0, 1.77, -0.38), [[-0.7, -0.3], [0, 0.8], [0.7, -0.3]], 0.36, T.WHITE)


static func _litter(k, tint):
	# A crumpled paper, a cup and a peel: what lies on a beach and should not.
	k.blob(Vector3(-0.16, 0.12, 0), Vector3(0.16, 0.12, 0.14), T.WHITE)
	k.cylinder(Vector3(0.14, 0, 0.1), 0.08, 0.11, 0.26, 8, tint)
	k.blob(Vector3(0.08, 0.05, -0.18), Vector3(0.16, 0.05, 0.08), T.GOLD)


static func _firework_box(k, tint):
	k.box(Vector3.ZERO, Vector3(1.4, 0.5, 0.9), tint, true)
	k.box(Vector3(0, 0.16, 0), Vector3(1.44, 0.14, 0.94), T.GOLD)
	for i in 6:
		k.cylinder(Vector3(-0.45 + (i % 3) * 0.45, 0.5, -0.2 + (i / 3) * 0.4), 0.1, 0.1, 0.42, 7, [T.BLUE, T.GREEN, T.WHITE][i % 3])
		k.cylinder(Vector3(-0.45 + (i % 3) * 0.45, 0.92, -0.2 + (i / 3) * 0.4), 0.13, 0.02, 0.2, 7, T.GOLD)


## A quarter circle of track. Its ends meet straight pieces: one at the front
## left, one at the right; the middle of the bend is the corner (3, 3).
static func _rail_curve(k):
	var middle = Vector3(3, 0, 3)
	var steps = 12
	var bed = Color("8d867b")
	var steel = Color("9aa3ab")
	for i in steps:
		var a = PI + PI * 0.5 * i / steps
		var b = PI + PI * 0.5 * (i + 1) / steps
		var p = Vector3(cos(a), 0, sin(a))
		var q = Vector3(cos(b), 0, sin(b))
		var up = Vector3.UP * 0.1
		k.face([middle + p * 4.1 + up, middle + q * 4.1 + up, middle + q * 5.9 + up, middle + p * 5.9 + up], middle + (p + q) * 2.5 + Vector3.DOWN, bed)
		k.face([middle + p * 4.0, middle + q * 4.0, middle + q * 4.1 + up, middle + p * 4.1 + up], middle + (p + q) * 2.5, bed.darkened(0.12))
		k.face([middle + p * 6.0, middle + q * 6.0, middle + q * 5.9 + up, middle + p * 5.9 + up], middle + (p + q) * 2.5, bed.darkened(0.12))
		for r in [4.47, 5.53]:
			k.beam(middle + p * r + Vector3.UP * 0.21, middle + q * r + Vector3.UP * 0.21, 0.1, steel)
	var was = k.xf
	for i in 11:
		var a = PI + PI * 0.5 * (i + 0.5) / 11.0
		k.xf = was * Transform(Basis(Vector3.UP, -a), middle + Vector3(cos(a), 0, sin(a)) * 5.0)
		k.box(Vector3(0, 0.1, 0), Vector3(1.6, 0.06, 0.24), Color("4f2f1c"))
	k.xf = was
	for i in 6:
		var a = PI + PI * 0.5 * (i + 0.5) / 6.0
		var at = middle + Vector3(cos(a), 0, sin(a)) * 5.0
		k.solids.append(AABB(at - Vector3(0.7, 0, 0.7), Vector3(1.4, 0.1, 1.4)))
