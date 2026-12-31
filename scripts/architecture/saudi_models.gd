class_name SaudiModels
extends Reference
## Models of the Saudi collection, built like those in ModelLibrary.
## Fronts face +Z. Nothing here carries writing or a flag.

const MUD = Color("c39a6b")
const GYPSUM = Color("f3ead8")
const CORAL = Color("efe3cb")
const PALM_WOOD = Color("7d5c3a")
const PALM_DARK = Color("553d27")
const WHITE = Color("f7f4ec")
const GLASS = Color("4c7f92")
const DARK_GLASS = Color("35566b")
const CONCRETE = Color("cfc8ba")
const STEEL = Color("a5adb0")
const RED = Color("a33327")
const GREEN = Color("2f6b4a")
const GOLD = Color("d9a441")


## False when the id is not part of this collection.
static func build(model_id: String, k, tint: Color):
	match model_id:
		"rumah_najdi": _rumah_najdi(k, tint)
		"rumah_tani": _rumah_tani(k, tint)
		"qasr": _qasr(k, tint)
		"mud_tower": _mud_tower(k, tint)
		"masjid_najdi": _masjid_najdi(k, tint)
		"rumah_hijazi": _rumah_hijazi(k, tint)
		"villa": _villa(k, tint)
		"office_sa": _office(k, tint)
		"dukkan": _dukkan(k, tint)
		"bait_shaar": _bait_shaar(k, tint)
		"arena": _arena(k, tint)
		"majlis": _majlis(k, tint)
		"well": _well(k, tint)
		"date_palm": _date_palm(k, tint)
		"acacia": _acacia(k, tint)
		"desert_shrub": _shrub(k, tint)
		"lavender": _lavender(k, tint)
		"sandstone": _sandstone(k, tint)
		"dallah": _dallah(k, tint)
		"mabkhara": _mabkhara(k, tint)
		"palm_fence": _palm_fence(k, tint)
		_: return false
	return true


## Mud-brick block with slightly leaning walls, `size` measured at the foot.
static func _mud(k, base: Vector3, size: Vector3, color: Color):
	k.frustum(base, Vector2(size.x, size.z), Vector2(size.x - 0.16, size.z - 0.16), size.y, color, true)
	# Courses of plaster laid by hand.
	for i in int(size.y / 0.9):
		var y = 0.9 * (i + 1)
		var in_by = 0.16 * y / size.y
		if y < size.y - 0.2:
			k.box(base + Vector3.UP * y, Vector3(size.x - in_by + 0.03, 0.04, size.z - in_by + 0.03), color.darkened(0.09))
	k.solids.append(AABB(base - Vector3(size.x, 0, size.z) * 0.5, size))


## Shurfat: the stepped, white-tipped crenellations of Najd.
static func _shurfat(k, middle: Vector3, size: Vector2, color: Color, step: float = 0.62):
	for turn in 4:
		var wide = size.x if turn % 2 == 0 else size.y
		var out = (size.y if turn % 2 == 0 else size.x) * 0.5
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), middle)
		var count = U.maxi(int(wide / step), 2)
		k.box(Vector3(0, 0, out - 0.09), Vector3(wide, 0.16, 0.18), color)
		for i in count:
			var x = -wide * 0.5 + (i + 0.5) * wide / count
			k.box(Vector3(x, 0.16, out - 0.09), Vector3(0.4, 0.15, 0.17), color)
			k.box(Vector3(x, 0.31, out - 0.09), Vector3(0.25, 0.14, 0.17), GYPSUM)
			k.frustum(Vector3(x, 0.45, out - 0.09), Vector2(0.17, 0.17), Vector2(0.02, 0.17), 0.16, GYPSUM)
	k.xf = Transform.IDENTITY


## Furjat: small triangular openings that let the air through.
static func _furjat(k, from: Vector3, count: int, step: float):
	for i in count:
		var at = from + Vector3(i * step, 0, 0)
		var hole: Array = [at + Vector3(-0.12, 0, 0), at + Vector3(0.12, 0, 0), at + Vector3(0, 0.24, 0)]
		k.face(hole, at + Vector3.BACK * -5.0, MeshKit.window(Color("4a3524")))


## Row of raised plaster triangles under the roof line.
static func _teeth(k, middle: Vector3, width: float):
	k.box(middle + Vector3(0, 0.22, 0), Vector3(width, 0.06, 0.05), GYPSUM)
	var count = int(width / 0.34)
	for i in count:
		var at = middle + Vector3(-width * 0.5 + (i + 0.5) * width / count, 0, 0.02)
		var tooth: Array = [at + Vector3(-0.13, 0.22, 0), at + Vector3(0.13, 0.22, 0), at]
		k.face(tooth, at + Vector3.BACK * -5.0, GYPSUM)


## Palm-wood door with the painted and burnt patterns of Najd.
static func _najdi_door(k, base: Vector3, width: float, height: float):
	k.box(base, Vector3(width + 0.3, height + 0.2, 0.08), GYPSUM)
	k.box(base + Vector3(0, 0, 0.03), Vector3(width, height, 0.08), PALM_WOOD)
	for row in 4:
		var y = height * (0.1 + row * 0.225)
		k.box(base + Vector3(0, y, 0.05), Vector3(width * 0.94, 0.05, 0.08), PALM_DARK)
		for i in 5:
			var at = base + Vector3((i - 2) * width * 0.18, y + height * 0.12, 0.1)
			var paint: Color = [RED, GOLD, GREEN][(row + i) % 3]
			var diamond: Array = [at + Vector3(-0.08, 0, 0), at + Vector3(0, 0.1, 0), at + Vector3(0.08, 0, 0), at + Vector3(0, -0.1, 0)]
			k.face(diamond, at + Vector3.BACK * -5.0, paint)
	k.box(base + Vector3(width * 0.36, height * 0.48, 0.08), Vector3(0.12, 0.08, 0.1), PALM_DARK)


## Wooden shutter with painted frames.
static func _shutter(k, base: Vector3, width: float, height: float):
	k.box(base, Vector3(width + 0.14, height + 0.14, 0.06), GYPSUM)
	k.box(base + Vector3(0, 0.07, 0.03), Vector3(width, height, 0.06), MeshKit.window(PALM_WOOD))
	k.box(base + Vector3(0, 0.07, 0.05), Vector3(0.05, height, 0.06), PALM_DARK)
	for side in [-1.0, 1.0]:
		k.box(base + Vector3(side * width * 0.25, 0.07 + height * 0.42, 0.05), Vector3(width * 0.26, width * 0.26, 0.06), RED if side < 0.0 else GREEN)


## Mizab: wooden spouts that throw rain clear of the wall.
static func _spouts(k, from: Vector3, count: int, step: float):
	for i in count:
		var at = from + Vector3(i * step, 0, 0)
		k.beam(at, at + Vector3(0, -0.1, 0.5), 0.12, PALM_WOOD)


## Najdi courtyard house: mud walls, a two-storey corner and a painted door.
static func _rumah_najdi(k, wall: Color):
	k.box(Vector3(0, 0, -0.3), Vector3(9.4, 0.08, 7.2), wall.darkened(0.18))
	# Rooms around an open court.
	_mud(k, Vector3(-2.7, 0, -0.4), Vector3(3.8, 5.2, 6.8), wall)
	_shurfat(k, Vector3(-2.7, 5.2, -0.4), Vector2(3.68, 6.68), wall)
	_mud(k, Vector3(1.9, 0, -2.4), Vector3(5.4, 3.0, 2.8), wall)
	_shurfat(k, Vector3(1.9, 3.0, -2.4), Vector2(5.28, 2.68), wall)
	_mud(k, Vector3(4.3, 0, 0.9), Vector3(0.6, 2.7, 3.8), wall)
	_mud(k, Vector3(1.9, 0, 2.6), Vector3(5.4, 2.7, 0.8), wall)
	_shurfat(k, Vector3(1.9, 2.7, 2.6), Vector2(5.28, 0.68), wall)
	# Court: a shaded arcade and a palm rising over the wall.
	for x in [0.2, 1.9, 3.6]:
		k.cylinder(Vector3(x, 0, -0.6), 0.17, 0.14, 2.2, 8, GYPSUM)
	k.box(Vector3(1.9, 2.2, -0.75), Vector3(4.6, 0.16, 0.9), PALM_WOOD)
	k.xf = Transform(U.scale_basis(Vector3.ONE * 0.62), Vector3(3.0, 0, 1.1))
	_date_palm(k, Color("4f9a45"), false)
	k.xf = Transform.IDENTITY
	# Street side.
	_najdi_door(k, Vector3(1.6, 0, 3.0), 1.4, 1.95)
	_furjat(k, Vector3(-0.2, 2.25, 3.0), 3, 0.34)
	_furjat(k, Vector3(2.9, 2.25, 3.0), 4, 0.34)
	_teeth(k, Vector3(-2.7, 4.7, 2.94), 3.4)
	_teeth(k, Vector3(-2.7, 2.6, 2.98), 3.5)
	for x in [-3.6, -1.8]:
		_shutter(k, Vector3(x, 3.2, 2.95), 0.66, 1.0)
		_shutter(k, Vector3(x, 1.0, 2.99), 0.6, 0.9)
	_furjat(k, Vector3(-3.35, 4.35, 2.96), 5, 0.33)
	_spouts(k, Vector3(-3.7, 5.1, 2.9), 2, 2.0)
	k.blob(Vector3(0.55, 1.9, 3.2), Vector3(0.13, 0.2, 0.13), MeshKit.lamp(Color("ffdf9a")))


## Small mud-brick farmhouse of the oasis.
static func _rumah_tani(k, wall: Color):
	_mud(k, Vector3(-0.5, 0, -0.5), Vector3(4.8, 2.9, 4.4), wall)
	_shurfat(k, Vector3(-0.5, 2.9, -0.5), Vector2(4.68, 4.28), wall, 0.75)
	# Shade of palm trunks and fronds in front.
	for x in [-2.6, -0.5, 1.6]:
		k.cylinder(Vector3(x, 0, 2.6), 0.14, 0.11, 2.15, 7, PALM_WOOD)
	for i in 9:
		k.box(Vector3(-2.7 + i * 0.55, 2.15 + 0.02 * (i % 2), 2.15), Vector3(0.5, 0.1, 1.4), Color("a89458") if i % 2 else Color("b8a468"))
	_najdi_door(k, Vector3(-0.5, 0, 1.68), 1.1, 1.8)
	_shutter(k, Vector3(-2.0, 0.95, 1.68), 0.6, 0.8)
	_shutter(k, Vector3(1.0, 0.95, 1.68), 0.6, 0.8)
	_furjat(k, Vector3(-1.9, 2.3, 1.66), 9, 0.35)
	# Outside stair to the roof, where families sleep in summer.
	for i in 6:
		k.box(Vector3(2.4, 0, 1.4 - i * 0.62), Vector3(0.9, 0.48 * (i + 1), 0.62), wall.darkened(0.05), true)
	k.blob(Vector3(1.35, 0.32, 2.2), Vector3(0.28, 0.34, 0.28), Color("a7653f"))


## Qasr: a mud-brick fort with four round towers. A type of building, not a
## copy of one particular fort.
static func _qasr(k, wall: Color):
	_mud(k, Vector3(0, 0, -0.3), Vector3(11.4, 4.4, 6.0), wall)
	_shurfat(k, Vector3(0, 4.4, -0.3), Vector2(11.28, 5.88), wall, 0.7)
	_mud(k, Vector3(1.4, 4.4, -1.4), Vector3(4.6, 1.9, 2.8), wall)
	_shurfat(k, Vector3(1.4, 6.3, -1.4), Vector2(4.48, 2.68), wall, 0.7)
	for x in [-5.5, 5.5]:
		for z in [-2.8, 2.4]:
			_round_tower(k, Vector3(x, 0, z), 1.35, 6.4, wall)
	# Gate with a small wicket door, as in old city forts.
	k.box(Vector3(0, 0, 2.72), Vector3(3.2, 3.5, 0.3), wall.lightened(0.08))
	_najdi_door(k, Vector3(0, 0, 2.88), 2.2, 2.7)
	k.box(Vector3(0, 0.25, 2.98), Vector3(0.6, 1.1, 0.06), PALM_DARK)
	_teeth(k, Vector3(0, 3.1, 2.9), 3.0)
	for side in [-1.0, 1.0]:
		_furjat(k, Vector3(side * 3.0 - 0.75, 3.2, 2.66), 5, 0.36)
		_shutter(k, Vector3(side * 3.0, 1.7, 2.68), 0.6, 0.8)
		k.blob(Vector3(side * 1.75, 2.2, 3.0), Vector3(0.14, 0.22, 0.14), MeshKit.lamp(Color("ffdf9a")))
	_furjat(k, Vector3(0.1, 5.5, 0.02), 8, 0.36)
	_spouts(k, Vector3(-3.9, 4.3, 2.6), 2, 7.8)


static func _round_tower(k, base: Vector3, radius: float, height: float, wall: Color):
	k.cylinder(base, radius, radius * 0.78, height, 14, wall)
	for i in 4:
		var y = height * (0.2 + i * 0.2)
		k.cylinder(base + Vector3.UP * y, radius * (1.0 - 0.22 * y / height) + 0.02, radius * (1.0 - 0.22 * y / height) + 0.02, 0.05, 14, wall.darkened(0.09))
	var top = radius * 0.78
	k.cylinder(base + Vector3.UP * (height - 0.75), top + 0.1, top + 0.1, 0.12, 14, GYPSUM)
	for i in 9:
		var a = TAU * i / 9.0
		k.xf = Transform(Basis(Vector3.UP, -a), base + Vector3(sin(-a), 0, cos(-a)) * (top - 0.1) + Vector3.UP * height)
		k.box(Vector3.ZERO, Vector3(0.42, 0.2, 0.18), wall)
		k.box(Vector3(0, 0.2, 0), Vector3(0.26, 0.17, 0.18), GYPSUM)
		k.frustum(Vector3(0, 0.37, 0), Vector2(0.17, 0.18), Vector2(0.02, 0.18), 0.17, GYPSUM)
	k.xf = Transform.IDENTITY
	k.solids.append(AABB(base - Vector3(radius, 0, radius) * 0.9, Vector3(radius * 1.8, height, radius * 1.8)))


## Marqab: a tapering round watchtower.
static func _mud_tower(k, wall: Color):
	k.cylinder(Vector3.ZERO, 1.95, 1.8, 0.35, 14, wall.darkened(0.12))
	_round_tower(k, Vector3(0, 0.3, 0), 1.75, 8.2, wall)
	_najdi_door(k, Vector3(0, 0.35, 1.68), 0.8, 1.5)
	for y in [3.2, 5.0, 6.6]:
		var out = 1.75 * (1.0 - 0.22 * y / 8.2) + 0.02
		var slit: Array = [Vector3(-0.13, y, out), Vector3(0.13, y, out), Vector3(0, y + 0.34, out - 0.02)]
		k.face(slit, Vector3(0, y, 0), MeshKit.window(Color("4a3524")))


## Neighbourhood mosque in the plain Najdi manner: a colonnaded prayer hall,
## a walled court and a square tapering minaret.
static func _masjid_najdi(k, wall: Color):
	k.box(Vector3(0, 0, 0), Vector3(9.8, 0.14, 7.8), CONCRETE)
	_mud(k, Vector3(0.9, 0.14, -2.0), Vector3(7.6, 3.2, 3.4), wall)
	_shurfat(k, Vector3(0.9, 3.34, -2.0), Vector2(7.48, 3.28), wall)
	# Arcade of keel arches along the court.
	for i in 6:
		var x = -2.55 + i * 1.38
		k.cylinder(Vector3(x, 0.14, 0.55), 0.17, 0.15, 1.75, 8, GYPSUM)
		k.box(Vector3(x, 1.89, 0.55), Vector3(0.4, 0.1, 0.4), GYPSUM)
		if i < 5:
			var left = Vector3(x + 0.18, 1.99, 0.78)
			for side in [0.0, 1.0]:
				var edge = left + Vector3(side * 1.02, 0, 0)
				var peak = left + Vector3(0.51, 0.7, 0)
				var spandrel: Array = [edge, peak, Vector3(peak.x, 2.95, 0.78), Vector3(edge.x, 2.95, 0.78)]
				k.face(spandrel, edge + Vector3.BACK * -5.0, wall.lightened(0.06))
	k.box(Vector3(0.9, 2.7, 0.24), Vector3(7.5, 0.3, 1.06), wall.lightened(0.06))
	_teeth(k, Vector3(0.9, 2.72, 0.8), 7.3)
	k.box(Vector3(0.9, 0.14, -0.27), Vector3(1.2, 1.8, 0.06), PALM_WOOD)
	for x in [-1.6, 3.4]:
		k.box(Vector3(x, 0.9, -0.27), Vector3(0.7, 0.9, 0.06), MeshKit.window(PALM_WOOD))
	# Low court wall with an open entrance.
	for part in [[Vector3(-1.5, 0.14, 3.5), Vector3(5.4, 1.1, 0.4)], [Vector3(3.6, 0.14, 3.5), Vector3(2.2, 1.1, 0.4)],
			[Vector3(4.6, 0.14, 1.6), Vector3(0.36, 1.1, 3.6)]]:
		k.box(part[0], part[1], wall, true)
		k.box(part[0] + Vector3.UP * (part[1]).y, part[1] * Vector3(1, 0, 1) + Vector3(0.06, 0.1, 0.06), GYPSUM)
	# Minaret.
	var foot = Vector3(-3.85, 0.14, -2.4)
	k.frustum(foot, Vector2(1.7, 1.7), Vector2(1.1, 1.1), 7.2, wall, true)
	k.solids.append(AABB(foot - Vector3(0.85, 0, 0.85), Vector3(1.7, 7.2, 1.7)))
	for i in 4:
		var y = 1.4 + i * 1.5
		var half = lerp(0.85, 0.55, y / 7.2) + 0.01
		k.box(foot + Vector3.UP * y, Vector3(half * 2.0 + 0.04, 0.08, half * 2.0 + 0.04), GYPSUM)
		_furjat(k, foot + Vector3(-0.2, y + 0.4, half - 0.03), 2, 0.4)
	_shurfat(k, foot + Vector3.UP * 7.2, Vector2(1.16, 1.16), wall, 0.55)
	k.box(foot + Vector3.UP * 7.2, Vector3(0.55, 0.9, 0.55), GYPSUM)
	k.blob(Vector3(0.9, 2.3, 0.3), Vector3(0.14, 0.2, 0.14), MeshKit.lamp(Color("ffe9b8")))


## Hijazi town house of the Red Sea coast: white coral stone behind roshan,
## the carved timber bays that shade the windows.
static func _rumah_hijazi(k, wood: Color):
	k.box(Vector3(0, 0, -0.35), Vector3(5.8, 0.24, 7.0), CONCRETE)
	k.box(Vector3(0, 0.24, -0.6), Vector3(5.5, 8.2, 6.2), CORAL, true)
	for y in [2.75, 5.35]:
		k.box(Vector3(0, y, -0.6), Vector3(5.6, 0.1, 6.3), wood.lightened(0.1))
	# Entrance with a carved double door under a fanlight.
	k.box(Vector3(0, 0.24, 2.5), Vector3(1.6, 2.2, 0.1), GYPSUM)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.32, 0.24, 2.55), Vector3(0.6, 1.6, 0.1), wood)
		for i in 3:
			k.box(Vector3(side * 0.32, 0.36 + i * 0.5, 2.58), Vector3(0.4, 0.34, 0.1), wood.darkened(0.2))
		k.box(Vector3(side * 1.95, 0.8, 2.5), Vector3(0.9, 1.3, 0.1), MeshKit.window(wood.darkened(0.25)))
	k.box(Vector3(0, 1.9, 2.55), Vector3(1.2, 0.4, 0.1), MeshKit.window(Color("d9b26a")))
	# Roshan: stacked over two floors in the middle, single bays beside it.
	for y in [2.95, 5.5]:
		_roshan(k, Vector3(0, y, 2.5), 2.1, 2.0, wood)
		for side in [-1.0, 1.0]:
			_roshan(k, Vector3(side * 1.95, y + 0.25, 2.5), 1.1, 1.5, wood)
	for side in [-1.0, 1.0]:
		k.xf = Transform(Basis(Vector3.UP, side * PI * 0.5), Vector3.ZERO)
		for y in [3.2, 5.75]:
			for x in [-1.0, 1.8]:
				k.box(Vector3(side * x, y, 2.76), Vector3(0.9, 1.3, 0.08), MeshKit.window(wood))
	k.xf = Transform.IDENTITY
	# Roof terrace screened by open brickwork.
	for i in 11:
		k.box(Vector3(-2.6 + i * 0.52, 8.44, 2.4), Vector3(0.3, 0.6, 0.12), CORAL)
	k.box(Vector3(0, 9.04, 2.4), Vector3(5.5, 0.1, 0.16), wood)
	k.box(Vector3(-1.2, 8.44, -1.6), Vector3(2.4, 1.6, 2.6), CORAL)


static func _roshan(k, base: Vector3, width: float, height: float, wood: Color):
	k.frustum(base + Vector3(0, -0.22, 0.2), Vector2(width * 0.7, 0.3), Vector2(width, 0.62), 0.22, wood.darkened(0.15), true)
	k.box(base + Vector3(0, 0, 0.26), Vector3(width, height, 0.6), wood)
	var columns = U.maxi(int(width / 0.42), 2)
	for i in columns:
		var x = -width * 0.5 + (i + 0.5) * width / columns
		k.box(base + Vector3(x, 0.12, 0.545), Vector3(width / columns - 0.1, height * 0.26, 0.06), wood.darkened(0.22))
		k.box(base + Vector3(x, height * 0.4, 0.545), Vector3(width / columns - 0.1, height * 0.42, 0.06), MeshKit.window(wood.lightened(0.18)))
		for bar in 3:
			k.box(base + Vector3(x, height * (0.5 + bar * 0.1), 0.56), Vector3(width / columns - 0.1, 0.035, 0.07), wood.darkened(0.2))
	k.frustum(base + Vector3(0, height, 0.28), Vector2(width + 0.16, 0.8), Vector2(width * 0.9, 0.4), 0.2, wood.lightened(0.08), true, true)
	for i in columns * 2:
		k.box(base + Vector3(-width * 0.5 + (i + 0.5) * width / columns * 0.5, height - 0.12, 0.66), Vector3(0.09, 0.14, 0.03), wood.lightened(0.08))


## Modern Riyadh villa: plain volumes, patterned screens, a high garden wall.
static func _villa(k, stone: Color):
	k.box(Vector3.ZERO, Vector3(7.8, 0.1, 7.8), CONCRETE)
	k.box(Vector3(-0.7, 0.1, -1.2), Vector3(6.0, 2.9, 5.0), stone, true)
	k.box(Vector3(0.4, 3.0, -1.0), Vector3(5.4, 2.6, 5.0), WHITE, true)
	k.box(Vector3(0.4, 5.6, -1.0), Vector3(5.7, 0.2, 5.3), stone.darkened(0.12))
	k.box(Vector3(-1.9, 0.1, 1.32), Vector3(1.3, 2.3, 0.1), PALM_WOOD)
	k.box(Vector3(0.6, 0.6, 1.32), Vector3(2.4, 1.7, 0.08), MeshKit.window(GLASS))
	k.box(Vector3(-1.9, 2.6, 1.8), Vector3(2.0, 0.14, 1.1), STEEL)
	k.box(Vector3(-1.1, 3.4, 1.52), Vector3(1.5, 1.7, 0.08), MeshKit.window(GLASS))
	# Screen of eight-pointed stars in front of the upstairs hall.
	k.box(Vector3(1.6, 3.2, 1.56), Vector3(2.4, 2.1, 0.06), MeshKit.window(DARK_GLASS))
	for row in 4:
		for column in 5:
			var at = Vector3(0.68 + column * 0.46, 3.48 + row * 0.5, 1.63)
			for turn in 2:
				var star: Array = []
				for i in 4:
					var a = PI * 0.5 * i + PI * 0.25 * turn
					star.append(at + Vector3(cos(a), sin(a), 0) * 0.2)
				k.face(star, at + Vector3.BACK * -5.0, GOLD.lightened(0.25))
	# Garden wall, gate and carport.
	for part in [[Vector3(-2.9, 0.1, 3.7), Vector3(1.9, 1.3, 0.25)], [Vector3(3.0, 0.1, 3.7), Vector3(1.7, 1.3, 0.25)],
			[Vector3(-3.75, 0.1, 2.3), Vector3(0.25, 1.3, 2.8)], [Vector3(3.75, 0.1, 0.0), Vector3(0.25, 1.3, 7.4)]]:
		k.box(part[0], part[1], stone.lightened(0.08), true)
	for i in 5:
		k.blob(Vector3(-3.5 + i * 0.42, 1.5, 3.7), Vector3(0.28, 0.2, 0.2), Color("d3437a") if i % 2 else Color("4f8f45"), 0.1, i)


## Office tower whose glass is folded behind sun screens.
static func _office(k, screen: Color):
	k.box(Vector3.ZERO, Vector3(7.8, 0.3, 7.8), CONCRETE, true)
	k.box(Vector3(0, 0.3, 0), Vector3(6.4, 3.0, 6.4), MeshKit.window(DARK_GLASS), true)
	k.box(Vector3(0, 0.3, 3.24), Vector3(2.0, 2.3, 0.1), GLASS)
	k.box(Vector3(0, 2.7, 3.55), Vector3(3.0, 0.16, 0.7), STEEL)
	k.box(Vector3(0, 3.3, 0), Vector3(6.9, 15.0, 6.9), DARK_GLASS, true)
	for turn in 4:
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), Vector3.ZERO)
		for floor_index in 10:
			var y = 3.4 + floor_index * 1.5
			k.box(Vector3(0, y, 3.46), Vector3(6.96, 0.14, 0.1), screen.darkened(0.12))
			for i in 7:
				var x = -2.97 + i * 0.99
				var up = (i + floor_index) % 2 == 0
				var low = y + 0.18
				var high = y + 1.45
				var tip = high if up else low
				var foot = low if up else high
				var fold: Array = [Vector3(x - 0.46, foot, 3.5), Vector3(x + 0.46, foot, 3.5), Vector3(x, tip, 3.62)]
				k.face(fold, Vector3(x, y, 0), screen if up else screen.lightened(0.12))
				if (i * 3 + floor_index * 5 + turn) % 4 == 0:
					var pane: Array = [Vector3(x - 0.46, tip, 3.47), Vector3(x - 0.02, tip, 3.47), Vector3(x - 0.46, foot, 3.47)]
					k.face(pane, Vector3(x, y, 0), MeshKit.window(GLASS))
	k.xf = Transform.IDENTITY
	k.frustum(Vector3(0, 18.3, 0), Vector2(6.9, 6.9), Vector2(4.4, 4.4), 1.8, screen, true)
	k.box(Vector3(0, 20.1, 0), Vector3(3.2, 0.5, 3.2), STEEL)
	k.box(Vector3(0, 20.6, 0), Vector3(0.3, 0.3, 0.3), MeshKit.lamp(Color("ff6a4a")))


## Dukkan: a one-room shop of the old market street.
static func _dukkan(k, cloth: Color):
	k.box(Vector3.ZERO, Vector3(4, 0.12, 5.8), CONCRETE)
	_mud(k, Vector3(0, 0.12, -0.9), Vector3(3.9, 3.0, 3.8), MUD)
	_shurfat(k, Vector3(0, 3.12, -0.9), Vector2(3.78, 3.68), MUD, 0.65)
	k.box(Vector3(0, 0.12, 0.97), Vector3(2.7, 2.1, 0.08), MeshKit.window(Color("6d4c30")))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.55, 0.12, 1.1), Vector3(0.5, 2.0, 0.1), PALM_WOOD)
		for i in 3:
			k.box(Vector3(side * 1.55, 0.3 + i * 0.6, 1.13), Vector3(0.3, 0.3, 0.1), [RED, GOLD, GREEN][i])
	# Goods: sacks of spice, baskets of dates, folded cloth.
	k.box(Vector3(0, 0.12, 1.55), Vector3(2.9, 0.42, 0.8), PALM_WOOD, true)
	for i in 6:
		var at = Vector3(-1.2 + i * 0.48, 0.54, 1.55)
		k.cylinder(at, 0.2, 0.22, 0.2, 9, Color("c9ad7a"))
		k.frustum(at + Vector3.UP * 0.2, Vector2(0.34, 0.34), Vector2(0.04, 0.04), 0.2, [Color("d9952b"), Color("a83a24"), Color("5a2f1c"), Color("c9b23a"), Color("6d7a3a"), Color("7a4326")][i])
	for i in 4:
		k.box(Vector3(-1.0 + i * 0.66, 1.35, 1.04), Vector3(0.44, 0.8, 0.06), [RED, Color("2f5f7f"), GOLD, GREEN][i])
	for i in 8:
		var x = -1.75 + i * 0.5
		var strip: Array = [Vector3(x - 0.25, 2.5, 1.0), Vector3(x + 0.25, 2.5, 1.0), Vector3(x + 0.25, 2.1, 2.75), Vector3(x - 0.25, 2.1, 2.75)]
		var color = cloth if i % 2 else GYPSUM
		k.face(strip, Vector3(x, 0, 0), color)
		k.face(strip, Vector3(x, 9, 0), color.darkened(0.3))
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 1.85, 0.12, 2.7), Vector3(side * 1.85, 2.15, 2.7), 0.09, PALM_WOOD)
	_furjat(k, Vector3(-1.05, 2.72, 0.98), 7, 0.35)
	k.blob(Vector3(0, 1.95, 1.7), Vector3(0.12, 0.17, 0.12), MeshKit.lamp(Color("ffdf9a")))


## Bait al-sha'ar: the woven goat-hair tent of the Bedouin, open to one side.
static func _bait_shaar(k, cloth: Color):
	var stripe = GYPSUM
	k.box(Vector3(0, 0, 0), Vector3(5.6, 0.05, 3.4), RED)
	for i in 5:
		k.box(Vector3(0, 0.05, -1.3 + i * 0.65), Vector3(5.4, 0.015, 0.1), [GOLD, Color("2b2523"), GYPSUM][i % 3])
	for x in [-1.8, 0.0, 1.8]:
		k.box(Vector3(x, 0, 0), Vector3(0.1, 2.45, 0.1), PALM_WOOD, true)
	var PROFILE: Array = [Vector2(-1.95, 1.05), Vector2(-1.1, 1.75), Vector2(0, 2.45), Vector2(1.1, 2.1), Vector2(1.95, 1.75)]
	for i in 12:
		var x0 = -2.95 + i * 5.9 / 12.0
		var x1 = x0 + 5.9 / 12.0
		var dip0 = 0.16 * abs(sin(x0 * PI / 1.8))
		var dip1 = 0.16 * abs(sin(x1 * PI / 1.8))
		for j in PROFILE.size() - 1:
			var a = PROFILE[j]
			var b = PROFILE[j + 1]
			var panel: Array = [Vector3(x0, a.y - dip0, a.x), Vector3(x1, a.y - dip1, a.x), Vector3(x1, b.y - dip1, b.x), Vector3(x0, b.y - dip0, b.x)]
			var color = stripe if i in [1, 10] else cloth
			k.face(panel, Vector3((x0 + x1) * 0.5, -3, 0), color)
			k.face(panel, Vector3((x0 + x1) * 0.5, 9, 0), color.darkened(0.25))
	k.box(Vector3(0, 0, -1.9), Vector3(5.7, 1.05, 0.06), cloth.lightened(0.06), true)
	for i in 9:
		k.box(Vector3(-2.5 + i * 0.62, 0.3, -1.86), Vector3(0.3, 0.3, 0.05), RED if i % 2 else GYPSUM)
	# Cushions along the back and a coffee hearth.
	for i in 5:
		k.box(Vector3(-2.2 + i * 1.1, 0.05, -1.45), Vector3(0.95, 0.3, 0.55), RED if i % 2 else Color("3b2a24"))
		k.box(Vector3(-2.2 + i * 1.1, 0.35, -1.65), Vector3(0.9, 0.35, 0.18), GOLD if i % 2 else RED)
	k.cylinder(Vector3(0.9, 0.05, 0.7), 0.32, 0.36, 0.12, 9, Color("6d6258"))
	k.blob(Vector3(0.9, 0.2, 0.7), Vector3(0.16, 0.12, 0.16), MeshKit.lamp(Color("ff8a3a")))
	_coffee_pot(k, Vector3(0.6, 0.14, 0.95), 0.5, GOLD)
	for x in [-2.9, 2.9]:
		for z in [-1.9, 1.9]:
			k.beam(Vector3(x, 1.0 if z < 0.0 else 1.7, z), Vector3(x, 0, z), 0.04, PALM_WOOD)


## Raised square for the ardah and samri, with carpets and frame drums.
static func _arena(k, carpet: Color):
	k.box(Vector3.ZERO, Vector3(5.9, 0.36, 3.9), MUD, true)
	k.box(Vector3(0, 0.36, 0), Vector3(5.7, 0.04, 3.7), CONCRETE)
	k.box(Vector3(0, 0.4, 0.2), Vector3(4.8, 0.03, 2.7), carpet)
	k.box(Vector3(0, 0.43, 0.2), Vector3(4.4, 0.015, 2.3), GYPSUM)
	k.box(Vector3(0, 0.445, 0.2), Vector3(4.2, 0.015, 2.1), carpet)
	for i in 6:
		var at = Vector3(-1.75 + i * 0.7, 0.465, 0.2)
		var diamond: Array = [at + Vector3(-0.28, 0, 0), at + Vector3(0, 0, 0.7), at + Vector3(0.28, 0, 0), at + Vector3(0, 0, -0.7)]
		k.face(diamond, at + Vector3.DOWN, GOLD if i % 2 else GYPSUM)
	# Backdrop: a mud wall with painted niches.
	k.box(Vector3(0, 0.36, -1.7), Vector3(5.6, 2.3, 0.4), MUD, true)
	_shurfat(k, Vector3(0, 2.66, -1.7), Vector2(5.6, 0.4), MUD)
	_teeth(k, Vector3(0, 2.2, -1.48), 5.3)
	for i in 5:
		k.box(Vector3(-2.1 + i * 1.05, 1.1, -1.5), Vector3(0.55, 0.8, 0.05), [RED, GREEN, GOLD, GREEN, RED][i])
		k.box(Vector3(-2.1 + i * 1.05, 1.2, -1.48), Vector3(0.36, 0.6, 0.05), GYPSUM)
	for side in [-1.0, 1.0]:
		for i in 2:
			k.xf = Transform(Basis(Vector3.RIGHT, -0.35), Vector3(side * (1.5 + i * 0.7), 0.75, -1.25)) * Transform(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
			k.cylinder(Vector3.ZERO, 0.32, 0.32, 0.14, 14, PALM_DARK)
			k.cylinder(Vector3(0, 0.1, 0), 0.29, 0.29, 0.05, 14, Color("ead9b5"))
			k.xf = Transform.IDENTITY
		k.box(Vector3(side * 2.7, 0.4, 1.7), Vector3(0.12, 1.9, 0.12), PALM_WOOD)
		k.blob(Vector3(side * 2.7, 2.45, 1.7), Vector3(0.16, 0.22, 0.16), MeshKit.lamp(Color("ffdf9a")))


## Outdoor majlis: a carpet, cushions on three sides and coffee in the middle.
static func _majlis(k, carpet: Color):
	k.box(Vector3.ZERO, Vector3(3.8, 0.05, 3.8), carpet)
	k.box(Vector3(0, 0.05, 0), Vector3(3.4, 0.012, 3.4), GYPSUM)
	k.box(Vector3(0, 0.062, 0), Vector3(3.2, 0.012, 3.2), carpet.darkened(0.12))
	for turn in 3:
		k.xf = Transform(Basis(Vector3.UP, (turn - 1) * PI * 0.5), Vector3.ZERO)
		k.box(Vector3(0, 0.05, -1.55), Vector3(2.4, 0.26, 0.6), carpet.lightened(0.08), true)
		for i in 3:
			k.box(Vector3(-0.8 + i * 0.8, 0.3, -1.72), Vector3(0.7, 0.4, 0.2), GOLD if i == 1 else GYPSUM)
	k.xf = Transform.IDENTITY
	k.cylinder(Vector3(0, 0.07, 0.1), 0.5, 0.5, 0.2, 12, PALM_WOOD)
	k.cylinder(Vector3(0, 0.27, 0.1), 0.56, 0.56, 0.04, 12, GOLD)
	_coffee_pot(k, Vector3(-0.15, 0.31, 0.05), 0.55, GOLD)
	for i in 3:
		k.cylinder(Vector3(0.14 + (i % 2) * 0.16, 0.31, 0.0 + i * 0.14), 0.045, 0.06, 0.08, 8, WHITE)
	k.blob(Vector3(0.05, 0.36, 0.42), Vector3(0.17, 0.09, 0.13), Color("6a3a20"), 0.1, 4)


## Dallah: the Arabic coffee pot with its long beak.
static func _coffee_pot(k, base: Vector3, s: float, metal: Color):
	k.cylinder(base, 0.24 * s, 0.32 * s, 0.22 * s, 12, metal)
	k.cylinder(base + Vector3.UP * 0.22 * s, 0.32 * s, 0.13 * s, 0.32 * s, 12, metal.lightened(0.08))
	k.cylinder(base + Vector3.UP * 0.54 * s, 0.13 * s, 0.2 * s, 0.14 * s, 12, metal)
	k.cylinder(base + Vector3.UP * 0.68 * s, 0.2 * s, 0.02 * s, 0.24 * s, 12, metal.darkened(0.08))
	k.blob(base + Vector3.UP * 0.95 * s, Vector3.ONE * 0.05 * s, metal)
	k.beam(base + Vector3(0.12, 0.5, 0) * s, base + Vector3(0.46, 0.74, 0) * s, 0.09 * s, metal)
	k.beam(base + Vector3(0.46, 0.74, 0) * s, base + Vector3(0.56, 0.6, 0) * s, 0.06 * s, metal)
	k.beam(base + Vector3(-0.16, 0.62, 0) * s, base + Vector3(-0.46, 0.5, 0) * s, 0.07 * s, metal.darkened(0.12))
	k.beam(base + Vector3(-0.46, 0.5, 0) * s, base + Vector3(-0.32, 0.16, 0) * s, 0.07 * s, metal.darkened(0.12))


## Giant coffee pot on a plinth, a familiar sign of welcome on roundabouts.
static func _dallah(k, metal: Color):
	k.cylinder(Vector3.ZERO, 0.85, 0.8, 0.3, 14, MUD)
	k.cylinder(Vector3(0, 0.3, 0), 0.62, 0.62, 0.08, 14, GYPSUM)
	_coffee_pot(k, Vector3(0, 0.38, 0), 1.55, metal)
	k.solids.append(AABB(Vector3(-0.6, 0, -0.6), Vector3(1.2, 1.6, 1.2)))


## Mabkhara: incense burner.
static func _mabkhara(k, paint: Color):
	k.frustum(Vector3.ZERO, Vector2(0.7, 0.7), Vector2(0.36, 0.36), 0.5, PALM_WOOD, true)
	k.frustum(Vector3(0, 0.5, 0), Vector2(0.36, 0.36), Vector2(0.84, 0.84), 0.55, PALM_WOOD.lightened(0.05), true)
	for x in [-0.34, 0.34]:
		for z in [-0.34, 0.34]:
			k.frustum(Vector3(x, 1.05, z), Vector2(0.17, 0.17), Vector2(0.03, 0.03), 0.3, GOLD)
	for turn in 4:
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), Vector3.ZERO)
		k.box(Vector3(0, 0.74, 0.345), Vector3(0.22, 0.22, 0.04), paint)
	k.xf = Transform.IDENTITY
	k.blob(Vector3(0, 1.08, 0), Vector3(0.2, 0.09, 0.2), MeshKit.lamp(Color("ff8a4a")))
	k.solids.append(AABB(Vector3(-0.4, 0, -0.4), Vector3(0.8, 1.1, 0.8)))


## Well with a wooden pulley frame, as used in oasis gardens.
static func _well(k, stone: Color):
	k.cylinder(Vector3.ZERO, 1.25, 1.2, 0.7, 14, stone)
	k.cylinder(Vector3(0, 0.7, 0), 1.3, 1.3, 0.1, 14, stone.lightened(0.12))
	k.cylinder(Vector3(0, 0.79, 0), 0.95, 0.95, 0.03, 14, Color("3f8f9a"))
	k.solids.append(AABB(Vector3(-1.1, 0, -1.1), Vector3(2.2, 0.8, 2.2)))
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 1.35, 0, 0.5), Vector3(side * 0.8, 2.6, 0), 0.16, PALM_WOOD)
		k.beam(Vector3(side * 1.35, 0, -0.5), Vector3(side * 0.8, 2.6, 0), 0.16, PALM_WOOD)
	k.beam(Vector3(-1.1, 2.55, 0), Vector3(1.1, 2.55, 0), 0.17, PALM_WOOD)
	k.xf = Transform(Basis(Vector3.BACK, PI * 0.5), Vector3(0.08, 2.25, 0))
	k.cylinder(Vector3.ZERO, 0.32, 0.32, 0.16, 12, PALM_DARK)
	k.xf = Transform.IDENTITY
	k.beam(Vector3(0, 2.25, 0.32), Vector3(0, 1.45, 0.32), 0.04, GYPSUM)
	k.cylinder(Vector3(0, 1.1, 0.32), 0.17, 0.22, 0.36, 9, Color("8a5a35"))


static func _date_palm(k, leaf: Color, solid = true):
	var TALL: float = 4.7
	for i in 4:
		var y = TALL * i / 4.0
		k.cylinder(Vector3(0, y, 0), 0.25 - i * 0.018, 0.3 - i * 0.018, TALL / 4.0, 6, Color("8a6a46") if i % 2 else Color("7a5b3a"))
	var top = Vector3(0, TALL, 0)
	k.blob(top, Vector3(0.36, 0.4, 0.36), Color("8f7a48"))
	for ring in 3:
		var count: int = [7, 6, 4][ring]
		var rise: float = [-0.15, 0.6, 1.25][ring]
		for i in count:
			var a = TAU * (i + 0.5 * ring) / count
			var out = Vector3(cos(a), 0, sin(a))
			var across = out.cross(Vector3.UP)
			var previous = top
			var previous_width: float = 0.12
			var parts: int = 3 if ring == 0 else 2
			for part in range(1, parts + 1):
				var t = part / float(parts)
				var reach: float = [2.3, 2.1, 1.5][ring] * t
				var point = top + out * reach + Vector3.UP * (rise * t * 1.6 - (1.5 - ring * 0.25) * t * t)
				var width: float = 0.05 if part == parts else 0.48
				var shade = leaf.darkened(0.12 - ring * 0.08 if ring < 2 else 0.0)
				for side in [-1.0, 1.0]:
					var droop = Vector3.DOWN * 0.16
					var blade: Array = [previous, point, point + across * side * width + droop, previous + across * side * previous_width + droop * min(part - 1, 1)]
					k.face(blade, top + Vector3.DOWN * 6.0, MeshKit.foliage(shade if side < 0.0 else shade.lightened(0.07)))
					k.face(blade, top + Vector3.UP * 9.0, MeshKit.foliage(shade.darkened(0.25)))
				previous = point
				previous_width = width
	# Hanging bunches of dates.
	for i in 3:
		var a = TAU * i / 3.0 + 0.3
		var at = top + Vector3(cos(a) * 0.55, -0.55, sin(a) * 0.55)
		k.beam(top, at + Vector3.UP * 0.3, 0.05, GOLD)
		k.blob(at, Vector3(0.17, 0.34, 0.17), Color("b5622a") if i % 2 else Color("8a3f1f"), 0.12, i)
	if solid:
		k.solids.append(AABB(Vector3(-0.28, 0, -0.28), Vector3(0.56, TALL, 0.56)))


## Umbrella-shaped acacia of the wadis.
static func _acacia(k, leaf: Color):
	var bark = Color("6f5a43")
	k.beam(Vector3(0, 0, 0), Vector3(0.12, 1.3, 0.05), 0.34, bark)
	for branch in [Vector3(1.3, 2.7, 0.3), Vector3(-1.1, 2.6, 0.6), Vector3(0.2, 2.9, -1.2), Vector3(0.1, 3.0, 0.8)]:
		k.beam(Vector3(0.12, 1.25, 0.05), branch, 0.15, bark)
	var green = MeshKit.foliage(leaf)
	k.blob(Vector3(0, 3.1, 0), Vector3(1.9, 0.42, 1.7), green, 0.1, 5)
	k.blob(Vector3(1.4, 2.85, 0.4), Vector3(1.1, 0.32, 1.0), green, 0.12, 6)
	k.blob(Vector3(-1.3, 2.8, 0.6), Vector3(1.0, 0.3, 0.9), green, 0.12, 7)
	k.blob(Vector3(0.2, 3.0, -1.3), Vector3(1.0, 0.32, 0.9), green, 0.12, 8)
	k.solids.append(AABB(Vector3(-0.3, 0, -0.3), Vector3(0.6, 1.6, 0.6)))


static func _shrub(k, leaf: Color):
	for i in 9:
		var a = TAU * i / 9.0
		var tip = Vector3(cos(a) * 0.45, 0.42 + 0.14 * (i % 3), sin(a) * 0.45)
		k.beam(Vector3.ZERO, tip, 0.045, Color("8f7a58"))
		k.blob(tip, Vector3(0.17, 0.12, 0.17), MeshKit.foliage(leaf), 0.2, i)


## Khuzama: wild lavender that colours the desert after rain.
static func _lavender(k, bloom: Color):
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	for i in 18:
		var at = Vector3(rng.randf_range(-0.75, 0.75), 0, rng.randf_range(-0.4, 0.4))
		var tip = at + Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.3, 0.52), rng.randf_range(-0.08, 0.08))
		k.beam(at, tip, 0.03, MeshKit.foliage(Color("7f9a5a")))
		k.blob(tip, Vector3(0.05, 0.1, 0.05), MeshKit.foliage(bloom if i % 3 else bloom.lightened(0.2)))


## Wind-carved sandstone in layers.
static func _sandstone(k, stone: Color):
	k.blob(Vector3(0, 0.25, 0), Vector3(0.75, 0.5, 0.55), stone, 0.14, 3)
	k.blob(Vector3(0.1, 0.62, 0), Vector3(0.45, 0.35, 0.4), stone.lightened(0.09), 0.12, 4)
	k.blob(Vector3(-0.02, 1.0, 0.03), Vector3(0.62, 0.24, 0.48), stone.darkened(0.07), 0.12, 5)
	k.solids.append(AABB(Vector3(-0.6, 0, -0.45), Vector3(1.2, 1.1, 0.9)))


static func _palm_fence(k, wood: Color):
	for i in 13:
		k.box(Vector3(-0.92 + i * 0.153, 0, 0), Vector3(0.09, 0.85 + 0.09 * ((i * 5) % 3), 0.05), wood if i % 2 else wood.darkened(0.12))
	for y in [0.25, 0.65]:
		k.box(Vector3(0, y, 0.04), Vector3(1.96, 0.06, 0.05), PALM_DARK)
	k.solids.append(AABB(Vector3(-0.98, 0, -0.08), Vector3(1.96, 0.9, 0.16)))


## Ordinary modern towers for a distant skyline, in three shapes.
static func skyline_tower(k, at: Vector3, half: Vector2, tall: float, paint: Color, kind: int):
	match kind % 3:
		0:
			MalaysiaModels.tower(k, at, half, tall, paint, kind)
		1:  # leaning crown
			k.box(at, Vector3(half.x * 2.0, tall, half.y * 2.0), paint)
			var peak: Array = [at + Vector3(-half.x, tall, half.y), at + Vector3(half.x, tall, half.y), at + Vector3(half.x, tall + half.x * 1.6, half.y)]
			var back: Array = []
			for point in peak:
				back.append(point + Vector3(0, 0, -half.y * 2.0))
			k.face(peak, at, GLASS)
			k.face(back, at, GLASS)
			var slope: Array = [peak[0], peak[2], back[2], back[0]]
			k.face(slope, at, paint.lightened(0.1))
			var side: Array = [peak[1], peak[2], back[2], back[1]]
			k.face(side, at, paint)
			for i in int(tall / 1.7):
				for face_z in [-1.0, 1.0]:
					k.box(at + Vector3(0, 0.8 + i * 1.7, face_z * half.y), Vector3(half.x * 1.8, 1.1, 0.06), MeshKit.window(GLASS) if (i + kind) % 3 else DARK_GLASS)
		2:  # tapering
			k.frustum(at, half * 2.0, half * 1.1, tall, paint, true)
			for i in int(tall / 2.0):
				var t = (0.7 + i * 2.0) / tall
				var size = half * 2.0 * lerp(1.0, 0.55, t) + Vector2(0.06, 0.06)
				k.box(at + Vector3.UP * t * tall, Vector3(size.x, 1.1, size.y), MeshKit.window(GLASS) if i % 3 else DARK_GLASS)
