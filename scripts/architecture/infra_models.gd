class_name InfraModels
extends Reference
## Roads that are longer than one tile, water ways and the airport. Everything
## runs along Z. The heights of a bridge are also in its catalog entry ("rise").

const T = preload("res://scripts/architecture/town_kit.gd")
const PAINT = Color("f4f1e6")
const KERB = Color("c9c4b8")
const WATER = Color("4aa3bd")
## Height, half length of the level part and half length of the whole bridge.
const RISE = [3.4, 4.0, 14.0]


static func build(model_id: String, k, tint: Color, variant = ""):
	match model_id:
		"roundabout": _roundabout(k, tint)
		"road_bridge": _road_bridge(k, tint)
		"road_tunnel": _road_tunnel(k, tint)
		"canal": _canal(k, tint, variant.to_int())
		"footbridge": _footbridge(k, tint)
		"runway": _runway(k, tint)
		"helipad":
			_helipad(k, tint)
			LifeModels.helicopter(k, Vector3(0, 0.1, 0), tint)
		"helipad_ground": _helipad(k, tint)
		"control_tower": _control_tower(k, tint)
		"hangar": _hangar(k, tint)
		"parked_plane": _parked_plane(k, tint)
		"windsock": _windsock(k, tint)
		"zebra_lights": _zebra_lights(k)
		"toll_gate": _toll_gate(k, tint)
		"subway_entrance": _subway_entrance(k, tint)
		"jetty": _jetty(k, tint)
		_: return false
	return true


## Flat ring sector between two radii, seen from above.
static func band(k, c: Vector3, inner: float, outer: float, from: float, to: float, steps: int, color: Color):
	for i in steps:
		var a = lerp(from, to, float(i) / steps)
		var b = lerp(from, to, float(i + 1) / steps)
		var p = [c + Vector3(cos(a), 0, sin(a)) * outer, c + Vector3(cos(b), 0, sin(b)) * outer]
		if inner > 0.01:
			p += [c + Vector3(cos(b), 0, sin(b)) * inner, c + Vector3(cos(a), 0, sin(a)) * inner]
		else:
			p.append(c)
		k.face(p, c + Vector3.DOWN, color)


## Kerb along an arc: a top and the side towards the middle of the arc.
static func rim(k, c: Vector3, radius: float, width: float, from: float, to: float, steps: int, h: float, color: Color):
	band(k, c + Vector3.UP * h, radius - width * 0.5, radius + width * 0.5, from, to, steps, color)
	for i in steps:
		var a = lerp(from, to, float(i) / steps)
		var b = lerp(from, to, float(i + 1) / steps)
		for side in [-1.0, 1.0]:
			var r = radius + side * width * 0.5
			var p = c + Vector3(cos(a), 0, sin(a)) * r
			var q = c + Vector3(cos(b), 0, sin(b)) * r
			var middle = c + Vector3(cos((a + b) * 0.5), 0, sin((a + b) * 0.5)) * radius
			k.face([p, q, q + Vector3.UP * h, p + Vector3.UP * h], middle, color.darkened(0.15))


## Three tiles square: cars go one way round a garden with a small fountain.
static func _roundabout(k, tint):
	var road = tint
	band(k, Vector3(0, 0.055, 0), 0.0, 5.9, 0, TAU, 32, road)
	for i in 4:
		var side = [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)][i]
		var size = Vector3(4, 0.05, 2.2) if i % 2 == 0 else Vector3(2.2, 0.05, 4)
		k.box(side * 4.9, size, road)
		# Give way.
		for j in 5:
			var across = Vector3(side.z, 0, -side.x)
			k.box(side * 5.7 + across * (-1.6 + j * 0.8), Vector3(0.44, 0.066, 0.2) if i % 2 == 0 else Vector3(0.2, 0.066, 0.44), PAINT)
	for i in 4:
		var middle = PI * 0.25 + i * PI * 0.5
		rim(k, Vector3.ZERO, 5.9, 0.16, middle - 0.42, middle + 0.42, 6, 0.12, KERB)
	for i in 16:
		var a = TAU * i / 16.0
		band(k, Vector3(0, 0.07, 0), 4.02, 4.16, a, a + 0.16, 1, PAINT)
	rim(k, Vector3.ZERO, 2.0, 0.2, 0, TAU, 20, 0.2, KERB)
	k.cylinder(Vector3(0, 0.02, 0), 1.9, 1.9, 0.2, 20, Color("74b04f"))
	k.solids.append(AABB(Vector3(-1.5, 0, -1.5), Vector3(3.0, 0.7, 3.0)))
	k.cylinder(Vector3(0, 0.22, 0), 0.9, 0.9, 0.32, 14, KERB)
	k.cylinder(Vector3(0, 0.5, 0), 0.76, 0.76, 0.06, 14, Color("7cc7d8"))
	k.cylinder(Vector3(0, 0.5, 0), 0.12, 0.09, 0.9, 8, KERB)
	k.cylinder(Vector3(0, 1.36, 0), 0.2, 0.46, 0.14, 12, KERB)
	k.blob(Vector3(0, 1.62, 0), Vector3(0.14, 0.2, 0.14), Color("bfe6ee"))
	for i in 10:
		var a = TAU * i / 10.0
		k.blob(Vector3(cos(a) * 1.45, 0.32, sin(a) * 1.45), Vector3(0.24, 0.2, 0.24), [Color("e36a8a"), Color("f2c230"), Color("f4f1ea")][i % 3], 0.1, i)


static func _surface(z: float):
	return float(RISE[0]) * clamp((float(RISE[2]) - abs(z)) / (float(RISE[2]) - float(RISE[1])), 0.0, 1.0)


## Seven tiles long. Trains, boats and people pass below the level part.
static func _road_bridge(k, tint):
	var stone = Color("cfc8b8")
	var ends = [-14.0, -9.0, -4.0, 0.0, 4.0, 9.0, 14.0]
	for i in ends.size() - 1:
		var a: float = ends[i]
		var b: float = ends[i + 1]
		var ya = _surface(a)
		var yb = _surface(b)
		var top = [Vector3(-1.75, ya + 0.06, a), Vector3(1.75, ya + 0.06, a), Vector3(1.75, yb + 0.06, b), Vector3(-1.75, yb + 0.06, b)]
		k.face(top, Vector3(0, -20, 0), Color("55585d"))
		for side in [-1.0, 1.0]:
			# Walkway edge, then the wall below it.
			k.face([Vector3(side * 1.75, ya + 0.16, a), Vector3(side * 2.0, ya + 0.16, a), Vector3(side * 2.0, yb + 0.16, b), Vector3(side * 1.75, yb + 0.16, b)], Vector3(0, -20, 0), stone)
			k.face([Vector3(side * 1.75, ya + 0.05, a), Vector3(side * 1.75, ya + 0.16, a), Vector3(side * 1.75, yb + 0.16, b), Vector3(side * 1.75, yb + 0.05, b)], Vector3(side * 9.0, 2, 0), stone.darkened(0.1))
			var low_a = 0.0 if abs(a) > 4.0 or abs(b) > 4.0 else ya - 0.35
			var low_b = 0.0 if abs(a) > 4.0 or abs(b) > 4.0 else yb - 0.35
			k.face([Vector3(side * 2.0, low_a, a), Vector3(side * 2.0, ya + 0.16, a), Vector3(side * 2.0, yb + 0.16, b), Vector3(side * 2.0, low_b, b)], Vector3(0, 1, 0), stone)
			var steps = 5
			for j in steps:
				var t = (j + 0.5) / steps
				var z = lerp(a, b, t)
				var y = lerp(ya, yb, t) + 0.16
				k.box(Vector3(side * 1.88, y, z), Vector3(0.09, 0.62, 0.09), tint.darkened(0.2))
			k.beam(Vector3(side * 1.88, ya + 0.8, a), Vector3(side * 1.88, yb + 0.8, b), 0.12, tint)
			k.beam(Vector3(side * 1.88, ya + 0.46, a), Vector3(side * 1.88, yb + 0.46, b), 0.07, tint)
		for j in 2:
			var t = 0.25 + j * 0.5
			var z = lerp(a, b, t)
			var y = lerp(ya, yb, t) + 0.075
			var d = Vector3(0, yb - ya, b - a).normalized() * 0.55
			k.face([Vector3(-0.06, y, z) - d, Vector3(0.06, y, z) - d, Vector3(0.06, y, z) + d, Vector3(-0.06, y, z) + d], Vector3(0, -20, 0), PAINT)
	k.face([Vector3(-2, 3.05, -4), Vector3(2, 3.05, -4), Vector3(2, 3.05, 4), Vector3(-2, 3.05, 4)], Vector3(0, 20, 0), stone.darkened(0.35))
	for z in [-4.0, 4.0]:
		k.face([Vector3(-2, 0, z), Vector3(2, 0, z), Vector3(2, 3.3, z), Vector3(-2, 3.3, z)], Vector3(0, 1.5, z * 3.0), stone.darkened(0.12))
		for x in [-1.0, 1.0]:
			k.box(Vector3(x * 1.88, 3.4, z), Vector3(0.24, 1.0, 0.24), stone)
			k.box(Vector3(x * 1.88, 4.4, z), Vector3(0.2, 0.2, 0.2), MeshKit.lamp(Color("ffe9b8")))
	# An arch below the deck, seen from the side.
	for side in [-1.0, 1.0]:
		for i in 10:
			var a = PI * i / 10.0
			var b = PI * (i + 1) / 10.0
			var p = Vector3(side * 2.02, 1.9 + sin(a) * 1.1, cos(a) * 4.0)
			var q = Vector3(side * 2.02, 1.9 + sin(b) * 1.1, cos(b) * 4.0)
			k.face([p, q, Vector3(q.x, 3.1, q.z), Vector3(p.x, 3.1, p.z)], Vector3(0, 2, 0), tint.lightened(0.1))
			k.face([p, q, Vector3(q.x, 3.1, q.z), Vector3(p.x, 3.1, p.z)], Vector3(side * 9.0, 2, 0), tint.darkened(0.2))
	k.solids.append(AABB(Vector3(-2, 3.1, -4.05), Vector3(4, 0.3, 8.1)))
	k.solids.append(AABB(Vector3(-2, 0, -4.4), Vector3(4, 2.6, 0.5)))
	k.solids.append(AABB(Vector3(-2, 0, 3.9), Vector3(4, 2.6, 0.5)))
	for side in [-1.94, 1.94]:
		k.solids.append(AABB(Vector3(side - 0.08, 3.4, -4), Vector3(0.16, 0.8, 8)))


## Three tiles under a grassy hill, wide enough for two lanes.
static func _road_tunnel(k, tint):
	var rock = Color("8f897c")
	k.box(Vector3.ZERO, Vector3(4, 0.05, 12), Color("55585d"))
	for i in 6:
		k.box(Vector3(0, 0, -5 + i * 2.0), Vector3(0.12, 0.062, 1.1), PAINT)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 2.1, 0, 0), Vector3(0.3, 3.4, 11.6), rock, true)
		k.box(Vector3(side * 1.93, 2.5, 0), Vector3(0.06, 0.14, 11.0), MeshKit.lamp(Color("ffd98a")))
		# Slope of the hill.
		var hill = MeshKit.foliage(Color("6fae52"))
		k.face([Vector3(side * 2.2, 4.3, -5.4), Vector3(side * 2.2, 4.3, 5.4), Vector3(side * 4.0, 0, 5.9), Vector3(side * 4.0, 0, -5.9)], Vector3.ZERO, Color("6fae52"))
		k.solids.append(AABB(Vector3(-3.6 if side < 0 else 2.0, 0, -5.8), Vector3(1.6, 2.6, 11.6)))
		for i in 5:
			k.blob(Vector3(side * 2.9, 2.6, -4.2 + i * 2.1), Vector3(0.6, 0.5, 0.7), hill, 0.15, i + int(side) * 3 + 4)
	k.box(Vector3(0, 3.4, 0), Vector3(4.5, 0.9, 10.8), Color("74b456"), true)
	for i in 4:
		k.cylinder(Vector3(-1.4 + (i % 2) * 2.8, 4.3, -3.4 + i * 2.2), 0.1, 0.07, 0.7, 5, Color("7d5a3a"))
		k.blob(Vector3(-1.4 + (i % 2) * 2.8, 5.5, -3.4 + i * 2.2), Vector3(0.7, 0.8, 0.7), MeshKit.foliage(Color("4c9548")), 0.12, i)
	for z in [-1.0, 1.0]:
		var out = Vector3(0, 0, z * 5.95)
		for side in [-1.0, 1.0]:
			k.box(out + Vector3(side * 2.35, 0, 0), Vector3(0.7, 3.4, 0.4), tint)
			var wing = [out + Vector3(side * 2.7, 0, 0), out + Vector3(side * 4.0, 0, 0), out + Vector3(side * 2.7, 3.2, 0)]
			k.face(wing, out - Vector3(0, 0, z), rock)
		k.box(out + Vector3(0, 3.0, 0), Vector3(5.4, 1.4, 0.44), tint)
		k.box(out + Vector3(0, 3.4, z * 0.14), Vector3(1.6, 0.5, 0.3), Color("23456b"))
		k.box(out + Vector3(0, 3.6, z * 0.18), Vector3(0.9, 0.1, 0.3), PAINT)


## Water between stone banks, joined to the canals beside it.
static func _canal(k, tint, mask: int):
	if mask == 0:
		mask = 5
	k.face([Vector3(-2, 0.05, -2), Vector3(2, 0.05, -2), Vector3(2, 0.05, 2), Vector3(-2, 0.05, 2)], Vector3.DOWN, WATER)
	for i in 5:
		var x = -1.1 + (i * 37 % 23) * 0.1
		var z = -1.5 + i * 0.72
		var ripple = [Vector3(x - 0.35, 0.06, z), Vector3(x, 0.06, z - 0.07), Vector3(x + 0.35, 0.06, z), Vector3(x, 0.06, z + 0.07)]
		k.face(ripple, Vector3(x, -1, z), WATER.lightened(0.28))
	var sides = [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)]
	for i in 4:
		if (mask >> i) & 1 == 0:
			var side = sides[i]
			k.box(side * 1.8, Vector3(4, 0.3, 0.4) if i % 2 == 0 else Vector3(0.4, 0.3, 4), tint, true)
			k.box(side * 1.8 + Vector3.UP * 0.3, Vector3(4, 0.06, 0.5) if i % 2 == 0 else Vector3(0.5, 0.06, 4), tint.lightened(0.15))
	for x in [-1.8, 1.8]:
		for z in [-1.8, 1.8]:
			k.box(Vector3(x, 0, z), Vector3(0.4, 0.34, 0.4), tint.lightened(0.08), true)


## A little arched bridge for people, over a canal or a stream.
static func _footbridge(k, tint):
	var n = 12
	for i in n:
		var a = -4.0 + 8.0 * i / n
		var b = -4.0 + 8.0 * (i + 1) / n
		var ya = 1.15 * (1.0 - pow(a / 4.0, 2))
		var yb = 1.15 * (1.0 - pow(b / 4.0, 2))
		k.face([Vector3(-0.85, ya + 0.1, a), Vector3(0.85, ya + 0.1, a), Vector3(0.85, yb + 0.1, b), Vector3(-0.85, yb + 0.1, b)], Vector3(0, -9, 0), T.WOOD.lightened(0.1 if i % 2 else 0.2))
		k.face([Vector3(-0.85, ya - 0.1, a), Vector3(0.85, ya - 0.1, a), Vector3(0.85, yb - 0.1, b), Vector3(-0.85, yb - 0.1, b)], Vector3(0, 9, 0), T.WOOD.darkened(0.3))
		for side in [-0.9, 0.9]:
			k.beam(Vector3(side, ya, a), Vector3(side, yb, b), 0.22, tint)
			k.beam(Vector3(side, ya + 0.85, a), Vector3(side, yb + 0.85, b), 0.1, tint)
			if i % 2 == 0:
				k.box(Vector3(side, ya, a), Vector3(0.09, 0.85, 0.09), tint)
		k.solids.append(AABB(Vector3(-0.9, max(min(ya, yb) - 0.1, 0.0), a), Vector3(1.8, 0.2, b - a)))


# --- Airport -----------------------------------------------------------------

## Lies along Z, 16 m to a piece. Four in a row make a runway planes land on.
static func _runway(k, tint):
	k.box(Vector3.ZERO, Vector3(8, 0.05, 16), tint)
	for i in 4:
		k.box(Vector3(0, 0, -6 + i * 4.0), Vector3(0.24, 0.062, 2.2), PAINT)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 3.6, 0, 0), Vector3(0.14, 0.062, 16), PAINT)
		for i in 4:
			k.box(Vector3(side * 3.85, 0, -6 + i * 4.0), Vector3(0.14, 0.16, 0.14), MeshKit.lamp(Color("bfe3ff")))


static func _helipad(k, tint):
	k.cylinder(Vector3.ZERO, 2.9, 2.9, 0.08, 20, Color("5f646a"))
	band(k, Vector3(0, 0.09, 0), 2.35, 2.6, 0, TAU, 24, tint)
	for side in [-0.7, 0.7]:
		k.box(Vector3(side, 0.08, 0), Vector3(0.3, 0.02, 2.0), PAINT)
	k.box(Vector3(0, 0.08, 0), Vector3(1.4, 0.02, 0.3), PAINT)
	for i in 8:
		var a = TAU * i / 8.0
		k.box(Vector3(cos(a) * 2.75, 0.08, sin(a) * 2.75), Vector3(0.14, 0.12, 0.14), MeshKit.lamp(Color("ffd66b")))


static func _control_tower(k, tint):
	k.box(Vector3.ZERO, Vector3(3.8, 0.2, 3.8), T.STONE)
	k.frustum(Vector3(0, 0.2, 0), Vector2(2.4, 2.4), Vector2(1.8, 1.8), 11.0, T.WHITE, true)
	k.solids.append(AABB(Vector3(-1.2, 0, -1.2), Vector3(2.4, 11.0, 2.4)))
	for y in [3.0, 6.0, 9.0]:
		k.box(Vector3(0, y, 0), Vector3(2.5 - y * 0.05, 0.4, 2.5 - y * 0.05), tint)
	k.cylinder(Vector3(0, 11.0, 0), 1.4, 2.1, 0.8, 8, T.WHITE)
	k.cylinder(Vector3(0, 11.8, 0), 2.0, 2.4, 1.7, 8, MeshKit.window(Color("6fa3b8")))
	k.cylinder(Vector3(0, 13.5, 0), 2.6, 2.3, 0.35, 8, tint)
	k.beam(Vector3(0, 13.8, 0), Vector3(0, 16.0, 0), 0.1, T.DARK)
	k.box(Vector3(0, 16.0, 0), Vector3(0.2, 0.2, 0.2), MeshKit.lamp(T.RED))
	k.box(Vector3(0.8, 13.85, 0.4), Vector3(0.9, 0.5, 0.12), T.STONE)
	T.door(k, 0, 1.24, tint)


## Half barrel with its doors open and a plane's nose inside.
static func _hangar(k, tint):
	var n = 12
	for i in n:
		var a = PI * i / n
		var b = PI * (i + 1) / n
		var p = Vector3(cos(a) * 5.6, sin(a) * 5.0, 0)
		var q = Vector3(cos(b) * 5.6, sin(b) * 5.0, 0)
		var strip = [p + Vector3(0, 0, -4.6), q + Vector3(0, 0, -4.6), q + Vector3(0, 0, 4.6), p + Vector3(0, 0, 4.6)]
		k.face(strip, Vector3.ZERO, tint if i % 2 else tint.lightened(0.12))
		k.face(strip, p * 4.0, tint.darkened(0.45))
	var back = []
	for i in n + 1:
		back.append(Vector3(cos(PI * i / n) * 5.6, sin(PI * i / n) * 5.0, -4.6))
	k.face(back, Vector3(0, 1, 0), tint.darkened(0.1))
	k.face(back, Vector3(0, 1, -20), tint.darkened(0.5))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 5.4, 0, 0), Vector3(0.4, 1.2, 9.2), T.STONE, true)
		k.box(Vector3(side * 4.4, 0, 4.66), Vector3(2.0, 3.0, 0.14), T.WHITE, true)
	k.solids.append(AABB(Vector3(-5.4, 0, -4.7), Vector3(10.8, 4.0, 0.3)))
	k.box(Vector3(0, 0, 0), Vector3(10.6, 0.06, 9.0), Color("9a9c9e"))
	k.box(Vector3(0, 4.2, 4.7), Vector3(3.0, 0.7, 0.14), T.BLUE)
	k.xf = Transform(U.scale_basis(Vector3.ONE * 0.42), Vector3(0, 1.0, -0.4))
	VehicleLibrary._plane(k, T.WHITE)
	k.xf = Transform.IDENTITY


static func _parked_plane(k, tint):
	k.xf = Transform(Basis(Vector3.UP, PI) * U.scale_basis(Vector3.ONE * 0.62), Vector3(0, 1.0, 0))
	VehicleLibrary._plane(k, T.WHITE)
	k.xf = Transform.IDENTITY
	k.solids.append(AABB(Vector3(-0.6, 0, -5.6), Vector3(1.2, 1.7, 11.0)))
	k.box(Vector3(0, 0.44, 3.6), Vector3(0.12, 0.3, 0.12), T.DARK)
	for at in [Vector3(0, 0.22, 3.6), Vector3(-0.8, 0.22, -0.4), Vector3(0.8, 0.22, -0.4)]:
		k.cylinder(at - Vector3(0, 0.22, 0), 0.22, 0.22, 0.44, 8, T.DARK)
	# Stairs up to the door.
	for i in 5:
		k.box(Vector3(1.9 - i * 0.24, 0, 2.6), Vector3(0.26, 0.2 * (i + 1), 0.8), tint)


static func _windsock(k, tint):
	k.beam(Vector3.ZERO, Vector3(0, 3.4, 0), 0.1, T.WHITE)
	for i in 5:
		var a = 0.3 - i * 0.04
		k.xf = Transform(Basis(Vector3.BACK, -PI * 0.5), Vector3(0.05 + i * 0.34, 3.2 - i * 0.04, 0))
		k.cylinder(Vector3.ZERO, a, a - 0.04, 0.34, 8, tint if i % 2 == 0 else T.WHITE)
	k.xf = Transform.IDENTITY


# --- Streets -----------------------------------------------------------------

static func _zebra_lights(k):
	k.box(Vector3.ZERO, Vector3(0.1, 2.6, 0.1), T.WHITE)
	for i in 4:
		k.box(Vector3(0, 0.3 + i * 0.6, 0), Vector3(0.12, 0.3, 0.12), T.DARK)
	k.blob(Vector3(0, 2.75, 0), Vector3(0.24, 0.24, 0.24), MeshKit.lamp(Color("ffb52e")))


## Two booths and a roof across the road; the barriers are always up.
static func _toll_gate(k, tint):
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 2.8, 0, 0), Vector3(1.0, 0.25, 2.6), KERB, true)
		k.box(Vector3(side * 2.8, 0.25, 0), Vector3(0.9, 2.2, 1.4), tint.lightened(0.4), true)
		k.box(Vector3(side * 2.8, 1.0, 0), Vector3(0.94, 0.8, 1.44), MeshKit.window(T.GLASS))
		k.beam(Vector3(side * 2.2, 0.9, 1.0), Vector3(side * 1.9, 3.0, 1.0), 0.1, T.RED)
		k.box(Vector3(side * 2.8, 2.45, 0), Vector3(0.24, 1.2, 0.24), T.STONE)
	k.box(Vector3(0, 3.6, 0), Vector3(7.2, 0.4, 3.0), tint)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.0, 3.7, 1.52), Vector3(0.7, 0.24, 0.08), MeshKit.lamp(Color("57e07a")))


## Stairs that lead down under a glass roof.
static func _subway_entrance(k, tint):
	k.box(Vector3(0, 0, 0), Vector3(3.6, 0.12, 5.4), T.STONE)
	for i in 7:
		k.face([Vector3(-1.2, 0.14, 2.0 - i * 0.55), Vector3(1.2, 0.14, 2.0 - i * 0.55), Vector3(1.2, 0.14, 1.45 - i * 0.55), Vector3(-1.2, 0.14, 1.45 - i * 0.55)],
				Vector3.DOWN, T.STONE.darkened(0.08 + i * 0.12))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.4, 0.12, -0.2), Vector3(0.22, 0.95, 4.6), T.WHITE, true)
		for z in [-2.3, 2.0]:
			k.box(Vector3(side * 1.4, 0.12, z), Vector3(0.16, 2.9, 0.16), T.DARK)
	k.box(Vector3(0, 0.12, -2.4), Vector3(3.0, 2.8, 0.2), tint, true)
	for i in 5:
		var a = PI * i / 5.0
		var b = PI * (i + 1) / 5.0
		var strip = [Vector3(cos(a) * 1.7, 2.8 + sin(a) * 0.7, -2.6), Vector3(cos(b) * 1.7, 2.8 + sin(b) * 0.7, -2.6),
				Vector3(cos(b) * 1.7, 2.8 + sin(b) * 0.7, 2.4), Vector3(cos(a) * 1.7, 2.8 + sin(a) * 0.7, 2.4)]
		k.face(strip, Vector3(0, 2.6, 0), Color("9ccad0") if i % 2 else tint.lightened(0.3))
		k.face(strip, Vector3(0, 20, 0), Color("6f98a0"))
	k.cylinder(Vector3(2.0, 0, 2.3), 0.07, 0.07, 3.0, 6, T.DARK)
	k.box(Vector3(2.0, 3.0, 2.3), Vector3(0.95, 0.95, 0.16), tint)
	T.picture(k, "bus", Vector3(2.0, 3.48, 2.4), 0.36, T.WHITE)


static func _jetty(k, tint):
	for i in 11:
		k.box(Vector3(0, 0.3, -3.6 + i * 0.72), Vector3(2.2, 0.1, 0.62), T.WOOD.lightened(0.1 if i % 2 else 0.18))
	for z in [-3.4, 0.0, 3.4]:
		for side in [-1.0, 1.0]:
			k.cylinder(Vector3(side * 0.95, 0, z), 0.12, 0.12, 1.0, 6, T.WOOD.darkened(0.25))
	k.solids.append(AABB(Vector3(-1.1, 0, -3.9), Vector3(2.2, 0.4, 7.8)))
	k.box(Vector3(0.95, 1.0, 3.4), Vector3(0.22, 0.24, 0.22), MeshKit.lamp(Color("ffe9a8")))
	k.box(Vector3(-0.7, 0.4, -2.6), Vector3(0.6, 0.5, 0.6), tint)
