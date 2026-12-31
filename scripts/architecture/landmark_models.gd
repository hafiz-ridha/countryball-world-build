class_name LandmarkModels
extends Reference
## The national landmarks, one per country. Proportions follow the real
## buildings; sizes are scaled to the town. None of them can be recoloured.

const MARBLE = Color("eeebe3")
const MARBLE_DARK = Color("d3cfc4")
const GOLD = Color("e3b23c")
const STEEL = Color("c9d0d5")
const GLASS = Color("56788c")
const LAWN = Color("6fae52")
const PAVING = Color("d9d2c2")
const KISWA = Color("17161a")
## Nobody climbs on a holy place: its solids go up far beyond any jump.
const OUT_OF_REACH = 60.0


## False when the id is not a landmark.
static func build(model_id: String, k):
	match model_id:
		"monas": _monas(k)
		"petronas_twin_towers": _petronas(k)
		"kaaba": _kaaba(k)
		"masjid_al_haram": _masjid_al_haram(k)
		_: return false
	return true


static func _lit(color: Color):
	return MeshKit.floodlit(color)


static func _garden_lamp(k, at: Vector3):
	k.box(at, Vector3(0.09, 0.95, 0.09), Color("5b5f62"))
	k.box(at + Vector3.UP * 0.95, Vector3(0.22, 0.22, 0.22), MeshKit.lamp(Color("ffe9b8")))


static func _tree(k, at: Vector3, size: float, seed_value: int):
	k.cylinder(at, 0.09 * size, 0.06 * size, 0.9 * size, 5, Color("77583b"))
	k.blob(at + Vector3.UP * 1.35 * size, Vector3(0.75, 0.7, 0.75) * size, MeshKit.foliage(Color("4f9a45")), 0.14, seed_value)


# --- Indonesia ---------------------------------------------------------------

## Monumen Nasional, 132 m: a marble obelisk rising from a goblet, together
## lingga and yoni, with a gilded flame above the look-out.
static func _monas(k):
	k.box(Vector3.ZERO, Vector3(16, 0.08, 16), PAVING)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			k.box(Vector3(x * 5.3, 0.08, z * 5.3), Vector3(4.6, 0.06, 4.6), LAWN)
			for turn in 2:
				var long = Vector3(4.6, 0.26, 0.22) if turn == 0 else Vector3(0.22, 0.26, 4.6)
				k.box(Vector3(x * (5.3 if turn == 0 else 7.6), 0.1, z * (7.6 if turn == 0 else 5.3)), long, MeshKit.foliage(Color("4a8c42")))
			_tree(k, Vector3(x * 6.5, 0.1, z * 6.5), 1.1, 3 + int(x * 2 + z))
			_tree(k, Vector3(x * 6.8, 0.1, z * 3.9), 0.8, 8 + int(x * 2 + z))
			_tree(k, Vector3(x * 3.9, 0.1, z * 6.8), 0.8, 13 + int(x * 2 + z))
			_garden_lamp(k, Vector3(x * 2.6, 0.08, z * 7.2))
			_garden_lamp(k, Vector3(x * 7.2, 0.08, z * 2.6))

	# Terrace with stairs on all four sides.
	k.box(Vector3(0, 0.08, 0), Vector3(9.4, 0.22, 9.4), MARBLE_DARK)
	k.box(Vector3(0, 0.3, 0), Vector3(8.4, 0.3, 8.4), MARBLE)
	for turn in 4:
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), Vector3.ZERO)
		for i in 3:
			k.box(Vector3(0, 0.08, 4.95 - i * 0.22), Vector3(2.4, 0.13 * (i + 1), 0.5), MARBLE_DARK if i % 2 else MARBLE)
	k.xf = Transform.IDENTITY
	k.solids.append(AABB(Vector3(-4.7, 0, -4.7), Vector3(9.4, 0.6, 9.4)))

	# The goblet: a square stem that sweeps outwards.
	var CUP: int = 8
	for i in CUP:
		var a = 1.35 + 3.0 * pow(float(i) / CUP, 2.0)
		var b = 1.35 + 3.0 * pow(float(i + 1) / CUP, 2.0)
		k.frustum(Vector3(0, 0.6 + 2.7 * i / CUP, 0), Vector2(a, a) * 2.0, Vector2(b, b) * 2.0, 2.7 / CUP, _lit(MARBLE_DARK if i < 2 else MARBLE), true, true)
	k.box(Vector3(0, 3.3, 0), Vector3(8.9, 0.16, 8.9), _lit(MARBLE))
	for side in [-1.0, 1.0]:
		k.box(Vector3(0, 3.46, side * 4.38), Vector3(8.9, 0.3, 0.12), _lit(MARBLE_DARK))
		k.box(Vector3(side * 4.38, 3.46, 0), Vector3(0.12, 0.3, 8.9), _lit(MARBLE_DARK))
	k.solids.append(AABB(Vector3(-1.8, 0.6, -1.8), Vector3(3.6, 2.7, 3.6)))
	k.solids.append(AABB(Vector3(-4.45, 2.7, -4.45), Vector3(8.9, 0.76, 8.9)))

	# The obelisk: broad at the foot, then nearly straight.
	var PARTS: int = 14
	for i in PARTS:
		var a = _obelisk(float(i) / PARTS)
		var b = _obelisk(float(i + 1) / PARTS)
		var from = 3.46 + 18.9 * i / PARTS
		k.frustum(Vector3(0, from, 0), Vector2(a, a) * 2.0, Vector2(b, b) * 2.0, 18.9 / PARTS, _lit(MARBLE))
		# Raised edges leave a shallow channel down each face.
		for x in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				k.beam(Vector3(x * a * 0.93, from, z * a * 0.93), Vector3(x * b * 0.93, from + 18.9 / PARTS, z * b * 0.93), 0.2 * a + 0.09, _lit(MARBLE_DARK))
	k.solids.append(AABB(Vector3(-1.2, 3.4, -1.2), Vector3(2.4, 19.0, 2.4)))

	# Look-out and flame.
	k.frustum(Vector3(0, 22.2, 0), Vector2(0.75, 0.75), Vector2(2.15, 2.15), 0.55, _lit(MARBLE_DARK), true, true)
	k.box(Vector3(0, 22.75, 0), Vector3(2.15, 0.14, 2.15), _lit(MARBLE))
	for side in [-1.0, 1.0]:
		k.box(Vector3(0, 22.89, side * 1.03), Vector3(2.15, 0.2, 0.07), _lit(MARBLE_DARK))
		k.box(Vector3(side * 1.03, 22.89, 0), Vector3(0.07, 0.2, 2.15), _lit(MARBLE_DARK))
	k.cylinder(Vector3(0, 22.89, 0), 0.42, 0.62, 0.35, 10, Color("8a6a34"))
	var flame: Array = [Vector3(0.5, 0, 0), Vector3(0.66, 0.45, 0.02), Vector3(0.6, 0.95, 0.08), Vector3(0.44, 1.5, 0.0),
			Vector3(0.27, 2.0, -0.08), Vector3(0.12, 2.45, 0.0), Vector3(0.0, 2.85, 0.1)]
	var TONGUES: int = 9
	for i in flame.size() - 1:
		for s in TONGUES:
			var quad: Array = [_flame(flame[i], s, TONGUES), _flame(flame[i], s + 1, TONGUES),
					_flame(flame[i + 1], s + 1, TONGUES), _flame(flame[i + 1], s, TONGUES)]
			if i == flame.size() - 2:
				quad.pop_back()
			k.face(quad,
					Vector3(flame[i].z, 23.24 + flame[i].y + 0.2, 0), MeshKit.lamp(GOLD if s % 2 else GOLD.lightened(0.15)))


## Half width of the obelisk at height t, 0..1.
static func _obelisk(t: float):
	return 0.36 + 0.75 * pow(1.0 - t, 4.0) + 0.1 * (1.0 - t)


static func _flame(ring: Vector3, step: int, steps: int):
	var a = TAU * step / steps + ring.y * 0.5
	var out = ring.x * (1.0 if step % 2 else 0.86)
	return Vector3(ring.z + cos(a) * out, 23.24 + ring.y, sin(a) * out)


# --- Malaysia ----------------------------------------------------------------

## Petronas Twin Towers, 452 m: two eight-pointed towers of 88 floors with
## their annexes, joined by the skybridge at floors 41 and 42.
static func _petronas(k):
	var APART: float = 4.6
	var BACK: float = -2.7
	k.box(Vector3.ZERO, Vector3(20, 0.08, 12), PAVING)
	for i in 9:
		k.box(Vector3(-8.0 + i * 2.0, 0.08, 3.3), Vector3(0.1, 0.02, 5.2), PAVING.darkened(0.12))

	# Podium.
	k.box(Vector3(0, 0.08, BACK), Vector3(18.4, 1.7, 5.8), Color("cfc6b8"), true)
	k.box(Vector3(0, 0.45, BACK), Vector3(18.46, 0.5, 5.86), MeshKit.window(GLASS))
	k.box(Vector3(0, 1.15, BACK), Vector3(18.46, 0.35, 5.86), GLASS.lightened(0.1))
	k.box(Vector3(0, 1.78, BACK), Vector3(18.6, 0.12, 6.0), _lit(STEEL))
	k.box(Vector3(0, 1.1, 0.7), Vector3(4.2, 0.1, 1.2), _lit(STEEL))
	for x in [-1.9, 1.9]:
		k.cylinder(Vector3(x, 0.08, 1.15), 0.06, 0.06, 1.02, 6, STEEL)

	for side in [-1.0, 1.0]:
		var foot = Vector3(side * APART, 1.78, BACK)
		_tower(k, foot, 2.05, 20.2, side)
		_tower(k, foot + Vector3.UP * 20.2, 1.82, 3.7, side)
		_tower(k, foot + Vector3.UP * 23.9, 1.52, 3.1, side)
		_tower(k, foot + Vector3.UP * 27.0, 1.16, 2.4, side)
		_tower(k, foot + Vector3.UP * 29.4, 0.76, 1.8, side)
		# Pinnacle: rings, mast and ball.
		var top = foot + Vector3.UP * 31.2
		k.cylinder(top, 0.55, 0.2, 1.7, 10, _lit(STEEL))
		k.cylinder(top + Vector3.UP * 1.7, 0.13, 0.03, 4.9, 6, _lit(STEEL.lightened(0.2)))
		for i in 5:
			k.cylinder(top + Vector3.UP * (1.9 + i * 0.36), 0.24 - i * 0.025, 0.24 - i * 0.025, 0.09, 8, _lit(STEEL))
		k.blob(top + Vector3.UP * 4.3, Vector3(0.21, 0.21, 0.21), MeshKit.lamp(Color("f4f7ff")))
		k.solids.append(AABB(foot - Vector3(2.05, 0, 2.05), Vector3(4.1, 31.0, 4.1)))
		# The lower round annex.
		var annex = foot + Vector3(side * 2.45, 0, -0.55)
		for i in 26:
			k.cylinder(annex + Vector3.UP * (i * 0.6), 1.08, 1.08, 0.34, 12, GLASS if i % 3 else MeshKit.window(GLASS))
			k.cylinder(annex + Vector3.UP * (i * 0.6 + 0.34), 1.13, 1.13, 0.26, 12, _lit(STEEL))
		k.solids.append(AABB(annex - Vector3(1.0, 0, 1.0), Vector3(2.0, 15.6, 2.0)))

	# Skybridge on its two-legged arch.
	var BRIDGE: float = 15.0
	k.box(Vector3(0, BRIDGE, BACK), Vector3(5.6, 0.16, 0.8), _lit(STEEL))
	k.box(Vector3(0, BRIDGE + 0.16, BACK), Vector3(5.6, 0.3, 0.7), MeshKit.window(GLASS))
	k.box(Vector3(0, BRIDGE + 0.46, BACK), Vector3(5.6, 0.12, 0.8), _lit(STEEL))
	k.box(Vector3(0, BRIDGE + 0.58, BACK), Vector3(5.6, 0.3, 0.7), GLASS)
	k.box(Vector3(0, BRIDGE + 0.88, BACK), Vector3(5.6, 0.14, 0.8), _lit(STEEL))
	for side in [-1.0, 1.0]:
		for z in [-0.22, 0.22]:
			k.beam(Vector3(side * 0.12, BRIDGE, BACK + z), Vector3(side * 2.75, BRIDGE - 4.7, BACK + z), 0.17, _lit(STEEL))
	k.solids.append(AABB(Vector3(-2.6, BRIDGE, BACK - 0.4), Vector3(5.2, 1.0, 0.8)))

	# Park in front: pool, palms, lawns and lamps.
	k.box(Vector3(0, 0.08, 3.9), Vector3(6.6, 0.24, 2.6), MARBLE_DARK)
	k.solids.append(AABB(Vector3(-3.3, 0, 2.6), Vector3(6.6, 0.32, 2.6)))
	k.box(Vector3(0, 0.3, 3.9), Vector3(6.2, 0.04, 2.2), Color("58b4c4"))
	for i in 7:
		var tall = 0.6 + 0.5 * sin(PI * (i + 1) / 8.0)
		k.frustum(Vector3(-2.4 + i * 0.8, 0.34, 3.9), Vector2(0.05, 0.05), Vector2(0.13, 0.13), tall, _lit(Color("dff6fa")), true)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 7.0, 0.08, 3.9), Vector3(4.6, 0.07, 3.2), LAWN)
		for i in 3:
			_tree(k, Vector3(side * (5.4 + i * 1.6), 0.12, 4.7 - (i % 2) * 1.3), 0.95, 20 + i + int(side))
		for z in [2.0, 5.7]:
			_garden_lamp(k, Vector3(side * 4.1, 0.08, z))
			_garden_lamp(k, Vector3(side * 9.5, 0.08, z))


## One tier of a tower: floors of glass under steel sunshades, on a plan of
## two crossed squares.
static func _tower(k, base: Vector3, radius: float, height: float, seed_side: float):
	var floors = U.maxi(U.roundi(height / 0.6), 2)
	var step = height / floors
	for i in floors:
		var y = base + Vector3.UP * step * i
		_star(k, y, radius * 0.97, step * 0.58, GLASS, i + int(seed_side) * 3)
		_star(k, y + Vector3.UP * step * 0.58, radius, step * 0.42, _lit(STEEL), -1)
	# Roof of the tier.
	var middle = base + Vector3.UP * height
	for i in 16:
		var tri: Array = [middle, _star_point(middle, radius, i), _star_point(middle, radius, i + 1)]
		k.face(tri, middle + Vector3.DOWN, _lit(STEEL.darkened(0.1)))


static func _star(k, base: Vector3, radius: float, height: float, color: Color, windows: int):
	var up = Vector3.UP * height
	for i in 16:
		var a = _star_point(base, radius, i)
		var b = _star_point(base, radius, i + 1)
		var paint = color
		if windows >= 0 and (windows * 7 + i * 5) % 11 < 3:
			paint = MeshKit.window(color)
		k.face([a, b, b + up, a + up] , base + up * 0.5, paint)


static func _star_point(middle: Vector3, radius: float, i: int):
	var a = TAU * i / 16.0
	return middle + Vector3(cos(a), 0, sin(a)) * radius * (1.0 if i % 2 == 0 else 0.83)


# --- Saudi Arabia ------------------------------------------------------------

## The Kaaba, 13.1 m high on a plan of about 12 by 10.5 m, at a little over
## half size. Local +Z is the north-eastern wall with the door, +X the
## north-western wall with the Hijr. The woven inscriptions of the kiswa are not
## imitated: its belt is plain gold, because made-up lettering would be wrong.
static func _kaaba(k):
	var WIDE: float = 7.0
	var DEEP: float = 6.0
	var TALL: float = 7.1
	k.frustum(Vector3.ZERO, Vector2(WIDE + 0.7, DEEP + 0.7), Vector2(WIDE + 0.08, DEEP + 0.08), 0.42, MARBLE_DARK)
	k.box(Vector3(0, 0.1, 0), Vector3(WIDE, TALL - 0.1, DEEP), KISWA)
	# Belt (hizam) with its narrow borders.
	k.box(Vector3(0, 4.72, 0), Vector3(WIDE + 0.05, 0.52, DEEP + 0.05), GOLD.darkened(0.12))
	for y in [4.64, 5.24]:
		k.box(Vector3(0, y, 0), Vector3(WIDE + 0.06, 0.05, DEEP + 0.06), GOLD)
	k.box(Vector3(0, TALL, 0), Vector3(WIDE + 0.1, 0.1, DEEP + 0.1), MARBLE)
	# Seams of the kiswa.
	for i in 6:
		k.box(Vector3(-2.9 + i * 1.16, 0.42, 0), Vector3(0.03, 4.2, DEEP + 0.03), KISWA.lightened(0.07))
	for i in 5:
		k.box(Vector3(0, 0.42, -2.4 + i * 1.2), Vector3(WIDE + 0.03, 4.2, 0.03), KISWA.lightened(0.07))
	# The golden door, above the ground and near the eastern corner.
	var door = Vector3(-1.7, 1.17, DEEP * 0.5)
	k.box(door + Vector3(0, -0.12, 0.02), Vector3(1.4, 2.05, 0.09), GOLD.darkened(0.2))
	k.box(door + Vector3(0, 0, 0.05), Vector3(1.06, 1.72, 0.09), GOLD)
	k.box(door + Vector3(0, 0, 0.1), Vector3(0.04, 1.72, 0.02), GOLD.darkened(0.35))
	for x in [-0.26, 0.26]:
		for y in [0.16, 0.68, 1.2]:
			k.box(door + Vector3(x, y, 0.1), Vector3(0.36, 0.36, 0.02), GOLD.darkened(0.12))
	# The Black Stone in its silver mount, in the eastern corner.
	k.blob(Vector3(-WIDE * 0.5, 0.82, DEEP * 0.5), Vector3(0.2, 0.26, 0.2), Color("cfd3d6"))
	k.blob(Vector3(-WIDE * 0.5 - 0.09, 0.82, DEEP * 0.5 + 0.09), Vector3(0.12, 0.15, 0.12), Color("1d1a1c"))
	# The golden spout (Mizab) over the Hijr.
	k.box(Vector3(WIDE * 0.5 + 0.35, TALL - 0.3, 0), Vector3(1.0, 0.14, 0.2), GOLD)
	k.solids.append(AABB(Vector3(-WIDE * 0.5 - 0.9, 0, -DEEP * 0.5 - 0.9), Vector3(WIDE + 1.8, OUT_OF_REACH, DEEP + 1.8)))

	# The Hijr: a low half-round wall of white marble.
	var PARTS: int = 14
	for i in PARTS:
		var a = -PI * 0.5 + PI * (i + 0.5) / PARTS
		k.xf = Transform(Basis(Vector3.UP, -a), Vector3(WIDE * 0.5 + 1.15, 0, 0))
		k.box(Vector3(2.75, 0, 0), Vector3(0.6, 0.66, 0.64), MARBLE)
		k.box(Vector3(2.75, 0.66, 0), Vector3(0.68, 0.07, 0.68), MARBLE_DARK)
	k.xf = Transform.IDENTITY
	for a in [-1.2, 0.0, 1.2]:
		k.box(Vector3(WIDE * 0.5 + 1.15 + cos(a) * 2.75, 0.73, sin(a) * 2.75), Vector3(0.16, 0.34, 0.16), MeshKit.lamp(Color("fff1cf")))
	k.solids.append(AABB(Vector3(WIDE * 0.5, 0, -3.3), Vector3(4.6, OUT_OF_REACH, 6.6)))

	# Maqam Ibrahim in its glass and gold enclosure.
	var maqam = Vector3(0.6, 0, DEEP * 0.5 + 4.6)
	k.cylinder(maqam, 0.52, 0.52, 0.3, 8, MARBLE_DARK)
	k.cylinder(maqam + Vector3.UP * 0.3, 0.34, 0.34, 0.85, 8, Color("cfe0dd"))
	for i in 8:
		var a = TAU * i / 8.0
		k.beam(maqam + Vector3(cos(a) * 0.36, 0.3, sin(a) * 0.36), maqam + Vector3(cos(a) * 0.36, 1.15, sin(a) * 0.36), 0.05, GOLD)
	k.cylinder(maqam + Vector3.UP * 1.15, 0.42, 0.36, 0.1, 8, GOLD)
	k.cylinder(maqam + Vector3.UP * 1.25, 0.34, 0.06, 0.34, 8, GOLD)
	k.solids.append(AABB(maqam - Vector3(0.8, 0, 0.8), Vector3(1.6, OUT_OF_REACH, 1.6)))


## The mosque round the Kaaba: open court of white marble, two storeys of
## arches, small domes, a gate to the north and paired minarets.
static func _masjid_al_haram(k):
	var HALF = Vector2(21, 17)
	var DEPTH: float = 4.4
	k.box(Vector3.ZERO, Vector3(HALF.x * 2.0, 0.03, HALF.y * 2.0), Color("c9c5ba"))
	# Rings in the paving follow the way people walk round.
	for ring in [9.2, 11.2]:
		for i in 48:
			var a = TAU * (i + 0.5) / 48.0
			var at = Vector3(cos(a), 0, sin(a)) * ring
			if abs(at.x) < HALF.x - DEPTH and abs(at.z) < HALF.y - DEPTH:
				k.xf = Transform(Basis(Vector3.UP, -a), at)
				k.box(Vector3(0, 0.03, 0), Vector3(0.14, 0.01, TAU * ring / 48.0), MARBLE_DARK.darkened(0.1))
	k.xf = Transform.IDENTITY

	# Way from the town to the gate.
	k.box(Vector3(0, 0, -HALF.y - 6.2), Vector3(7.0, 0.03, 12.4), Color("cbc3b1"))
	for side in [-1.0, 1.0]:
		for i in 4:
			_garden_lamp(k, Vector3(side * 3.8, 0, -HALF.y - 1.6 - i * 3.0))

	# Arcades. Each run is given from its middle, facing the court.
	_arcade(k, Vector3(0, 0, HALF.y), PI, HALF.x * 2.0, DEPTH)
	_arcade(k, Vector3(-HALF.x, 0, 0), PI * 0.5, (HALF.y - DEPTH) * 2.0, DEPTH)
	_arcade(k, Vector3(HALF.x, 0, 0), -PI * 0.5, (HALF.y - DEPTH) * 2.0, DEPTH)
	for side in [-1.0, 1.0]:
		_arcade(k, Vector3(side * (HALF.x + 4.4) * 0.5, 0, -HALF.y), 0.0, HALF.x - 4.4, DEPTH)

		# Outer walls of the four corners, between the runs.
		for z in [-1.0, 1.0]:
			k.box(Vector3(side * (HALF.x - 0.25), 0, z * (HALF.y - DEPTH * 0.5)), Vector3(0.5, 7.0, DEPTH), _lit(MARBLE))

	# The gate.
	for z in [-HALF.y + 0.35, -HALF.y + DEPTH - 0.35]:
		z = float(z)
		k.xf = Transform(Basis.IDENTITY, Vector3(0, 0, z))
		_arch(k, 8.8, 8.4, 5.6, 4.2, 0.7, _lit(MARBLE))
		k.box(Vector3(0, 8.4, 0), Vector3(9.0, 0.3, 0.9), _lit(MARBLE_DARK))
		for i in 9:
			k.frustum(Vector3(-4.0 + i, 8.7, 0), Vector2(0.6, 0.3), Vector2(0.1, 0.3), 0.5, _lit(MARBLE))
	k.xf = Transform.IDENTITY
	k.box(Vector3(0, 7.6, -HALF.y + DEPTH * 0.5), Vector3(8.8, 0.3, DEPTH), MARBLE_DARK)
	for side in [-1.0, 1.0]:
		k.solids.append(AABB(Vector3(side * 3.65 - 0.85, 0, -HALF.y), Vector3(1.7, OUT_OF_REACH, DEPTH)))

	for at in [Vector2(-6.2, -14.8), Vector2(6.2, -14.8), Vector2(-18.8, -14.8), Vector2(18.8, -14.8), Vector2(-18.8, 14.8), Vector2(18.8, 14.8)]:
		_minaret(k, Vector3(at.x, 0, at.y))


## Two storeys of arches in front of a wall; local +Z faces the court.
static func _arcade(k, at: Vector3, turn: float, length: float, depth: float):
	var place = Transform(Basis(Vector3.UP, turn), at)
	k.xf = place
	k.box(Vector3(0, 0, 0.25), Vector3(length, 7.0, 0.5), _lit(MARBLE))
	k.box(Vector3(0, 3.7, depth * 0.5), Vector3(length, 0.3, depth), MARBLE_DARK)
	k.box(Vector3(0, 6.7, depth * 0.5), Vector3(length, 0.3, depth), MARBLE_DARK)
	var bays = U.roundi(length / 2.8)
	var wide = length / bays
	for i in bays:
		var x = -length * 0.5 + (i + 0.5) * wide
		k.xf = place * Transform(Basis.IDENTITY, Vector3(x, 0, depth - 0.25))
		_arch(k, wide, 3.7, wide - 0.6, 2.1, 0.5, _lit(MARBLE))
		k.xf = place * Transform(Basis.IDENTITY, Vector3(x, 4.0, depth - 0.25))
		_arch(k, wide, 2.7, wide - 0.7, 1.4, 0.5, _lit(MARBLE))
		k.xf = place * Transform(Basis.IDENTITY, Vector3(x, 0, 0))
		# Lanterns glow inside the arches; outside, blind windows.
		k.box(Vector3(0, 2.7, depth * 0.55), Vector3(0.26, 0.34, 0.26), MeshKit.lamp(Color("fff0c8")))
		for y in [1.2, 4.6]:
			k.box(Vector3(0, y, -0.01), Vector3(0.8, 1.5, 0.1), MeshKit.window(Color("8b9aa0")))
		k.box(Vector3(0, 7.0, depth - 0.25), Vector3(wide, 0.22, 0.6), _lit(MARBLE_DARK))
		if i % 2 == 0:
			k.cylinder(Vector3(0, 7.0, depth * 0.45), 1.0, 1.0, 0.3, 10, _lit(MARBLE_DARK))
			k.cylinder(Vector3(0, 7.3, depth * 0.45), 0.95, 0.7, 0.5, 10, _lit(MARBLE))
			k.cylinder(Vector3(0, 7.8, depth * 0.45), 0.7, 0.1, 0.35, 10, _lit(MARBLE))
			k.box(Vector3(0, 8.1, depth * 0.45), Vector3(0.07, 0.35, 0.07), GOLD)
	k.xf = place
	k.solids.append(place.xform(AABB(Vector3(-length * 0.5, 0, 0), Vector3(length, OUT_OF_REACH, depth))))
	k.xf = Transform.IDENTITY


## Wall with one arched opening, centred on the origin, facing both ways.
static func _arch(k, width: float, height: float, opening: float, spring: float, depth: float, color: Color):
	var pier = (width - opening) * 0.5
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * (width - pier) * 0.5, 0, 0), Vector3(pier, height, depth), color)
	var STEPS: int = 8
	var rise = min(opening * 0.56, height - spring - 0.25)
	for i in STEPS:
		var a = _arch_point(float(i) / STEPS, opening, spring, rise)
		var b = _arch_point(float(i + 1) / STEPS, opening, spring, rise)
		for side in [-1.0, 1.0]:
			var z = Vector3(0, 0, side * depth * 0.5)
			k.face([a + z, b + z, Vector3(b.x, height, 0) + z, Vector3(a.x, height, 0) + z] , Vector3(a.x, height, 0), color)
		var half = Vector3(0, 0, depth * 0.5)
		k.face([a - half, b - half, b + half, a + half] , (a + b) * 0.5 + Vector3.UP * 3.0, color.darkened(0.12))


static func _arch_point(t: float, opening: float, spring: float, rise: float):
	var x = t * 2.0 - 1.0
	return Vector3(x * opening * 0.5, spring + rise * pow(1.0 - pow(abs(x), 1.8), 0.6), 0)


static func _minaret(k, at: Vector3):
	k.box(at, Vector3(2.0, 9.4, 2.0), _lit(MARBLE))
	k.box(at + Vector3.UP * 9.4, Vector3(2.4, 0.3, 2.4), _lit(MARBLE_DARK))
	k.cylinder(at + Vector3.UP * 9.7, 0.78, 0.7, 4.8, 8, _lit(MARBLE))
	k.cylinder(at + Vector3.UP * 14.5, 0.75, 1.1, 0.35, 8, _lit(MARBLE_DARK))
	k.cylinder(at + Vector3.UP * 14.85, 0.55, 0.5, 3.2, 8, _lit(MARBLE))
	k.cylinder(at + Vector3.UP * 18.05, 0.55, 0.85, 0.3, 8, _lit(MARBLE_DARK))
	k.cylinder(at + Vector3.UP * 18.35, 0.36, 0.34, 1.5, 8, MeshKit.lamp(Color("e9f4e4")))
	k.cylinder(at + Vector3.UP * 19.85, 0.42, 0.04, 1.3, 8, _lit(MARBLE))
	# Crescent.
	for i in 7:
		var a = -PI * 0.3 + PI * 1.6 * i / 7.0
		var b = -PI * 0.3 + PI * 1.6 * (i + 1) / 7.0
		var middle = at + Vector3.UP * 21.5
		k.beam(middle + Vector3(sin(a + PI * 0.5), -cos(a + PI * 0.5), 0) * -0.3, middle + Vector3(sin(b + PI * 0.5), -cos(b + PI * 0.5), 0) * -0.3, 0.07, GOLD)
	k.solids.append(AABB(at - Vector3(1.2, 0, 1.2), Vector3(2.4, OUT_OF_REACH, 2.4)))
